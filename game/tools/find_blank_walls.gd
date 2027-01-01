extends SceneTree
## Survey read-only baked sectors. Without selectors, replace the survey and keep its hand overrides.
## --sectors=s_-2_-3,s_1_-5 --out=FILE writes an independent shard. Use --merge=FILE,FILE to
## combine disjoint shards into one survey with the city budget applied to their union.
## godot --headless --path game --script res://tools/find_blank_walls.gd -- --nosave

const Survey := preload("res://tools/blank_wall_survey.gd")
const Dress := preload("res://scripts/blank_walls.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const MIN_AREA := 40.0
const MAX_AREA := 1200.0
const MIN_HEIGHT := 4.0
const COVER := 2.0
const CLEARANCE := 0.18
const MIN_FACE_AREA2 := 4.0
const REACH := 60.0
const MIN_EXPOSURE := 10
## Publish planes with repeated screen coverage. Shards retain weaker measurements until merge.
const PUBLISH_EXPOSURE := 150
const MIN_PATCH := 18.0
const LOW_WALL := 10.0
const SAMPLE := 0.5
const INSET := 0.08
const ROAD_STEP := 10.0
const CHASE_HEIGHT := 5.5
const CHASE_BACK := 8.0
const CHASE_PITCH := 12.0
const RAY_WIDTH := 24
const RAY_HEIGHT := 10
const PARTY_WIDTH := 30.0
const HALL_KINDS := ["garage", "garages", "hall", "industrial", "parking", "service", "sports_hall", "supermarket", "warehouse"]
const PROTECTED_KINDS := ["bridge", "bunker", "castle", "cathedral", "chapel", "church", "city_wall",
		"colonnade", "column", "convent", "gatehouse", "monastery", "monument", "mosque", "palace",
		"presbytery", "religious", "retaining_wall", "ruins", "synagogue", "temple", "tunnel", "wall"]
const PROTECTED_WORDS := ["bazylik", "basilica", "castle", "cathedral", "cerkiew", "chapel", "church",
		"city wall", "fortyfik", "kaplic", "katedr", "klasztor", "kościół", "kościoł", "monument",
		"most ", "mur obronny", "mury ", "pałac", "palace", "pomnik", "synagog", "tunnel", "tunel", "zamek"]
const DRIVE_KINDS := ["motorway", "motorway_link", "trunk", "trunk_link", "primary", "primary_link",
		"secondary", "secondary_link", "tertiary", "tertiary_link", "unclassified", "residential", "living_street", "road", "service"]

class Face:
	var pos: PackedVector3Array
	var colours: PackedColorArray
	var normal: Vector2
	var parent: int
	var hits := PackedVector3Array()
	var views := PackedInt32Array()

	func _init(points: PackedVector3Array, col: PackedColorArray, n: Vector2, id: int) -> void:
		pos = points
		colours = col
		normal = n
		parent = id


class Footprint:
	var poly: PackedVector2Array
	var box: Rect2
	var label: String
	var kind: String
	var protected: bool


class Wall:
	var point: Vector2
	var normal: Vector2
	var span: float
	var bottom: float
	var top: float
	var face_box: Rect2
	var support: Array[PackedVector2Array] = []
	var cover: Array[Rect2] = []
	var colour_samples: Array[Vector4] = []
	var hits := PackedVector3Array()
	var views := PackedInt32Array()
	var near_box: AABB
	var level := false
	var label: String
	var kind: String
	var file: String


var _map: MapBuilder
var _faces: Array[Face] = []
var _edges: Dictionary[String, Array] = {}
var _walls := Survey.Grid.new()
var _footprints := Survey.Grid.new()
var _roads: Array[Vector4] = []
var _ray_faces := PackedVector3Array()
var _ray_ids := PackedInt32Array()
var _body_faces: Dictionary[RID, PackedInt32Array] = {}
var _bodies: Array[StaticBody3D] = []
var _drops: Dictionary[String, int] = {}
var _overrides: Dictionary


func _initialize() -> void:
	_finish.call_deferred()


func _finish() -> void:
	quit(await _run())


func _run() -> int:
	var output := Dress.DATA
	var selected := PackedStringArray()
	var merge := PackedStringArray()
	var excluded := PackedStringArray()
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			output = arg.trim_prefix("--out=")
		elif arg.begins_with("--sectors="):
			selected = arg.trim_prefix("--sectors=").split(",", false)
		elif arg.begins_with("--merge="):
			merge = arg.trim_prefix("--merge=").split(",", false)
		elif arg.begins_with("--exclude="):
			excluded = arg.trim_prefix("--exclude=").split(",", false)
	if not selected.is_empty() and (output == Dress.DATA or not merge.is_empty()):
		push_error("find_blank_walls: --sectors needs a distinct --out=FILE for each shard")
		return 1
	var overrides: Dictionary = Dress.read_data()["overrides"]
	if output != Dress.DATA and FileAccess.file_exists(output):
		overrides.merge(Dress.read_data(output)["overrides"], true)
	_overrides = overrides
	for key: String in overrides:
		var edit: Variant = overrides[key]
		if not edit is Dictionary or (edit.has("skip") and not edit.skip is bool) \
				or (edit.has("include") and not edit.include is bool) or (edit.has("kind") and edit.kind not in Dress.KINDS):
			push_error("find_blank_walls: invalid override at " + key)
			return 1
	if not merge.is_empty():
		var joined: Array[Array] = []
		var used := {}
		for source: String in merge:
			if not FileAccess.file_exists(source):
				push_error("find_blank_walls: missing shard " + source)
				return 1
			var shard := Dress.read_data(source)
			overrides.merge(shard["overrides"])
			for row: Array in shard["walls"]:
				var key := place_key(Dress.point(row))
				if used.has(key):
					push_error("find_blank_walls: overlapping shards at " + key)
					return 1
				used[key] = true
				joined.append(row)
		return _write(output, joined, overrides, true)

	var files := Survey.files(excluded)
	if not excluded.is_empty():
		print("find_blank_walls: explicitly excluded sectors ", excluded)
	if files.is_empty():
		push_error("find_blank_walls: no baked sectors")
		return 1
	if selected.is_empty():
		selected = files
	else:
		for i in selected.size():
			if not selected[i].ends_with(".scn"):
				selected[i] += ".scn"
			if selected[i] not in files:
				push_error("find_blank_walls: missing sector " + selected[i])
				return 1
	var start := Time.get_ticks_msec()
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var index: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/index.json"))
	if not data is Dictionary or not index is Dictionary:
		push_error("find_blank_walls: missing centrum/index data")
		return 1
	_map = MapBuilder.new()
	root.add_child(_map)
	## Survey the height rules without preparing the streamer's meshes, seams or shared materials.
	_map._setup(index, ShaderMaterial.new(), ShaderMaterial.new())
	_index_data(data)
	var sources := Survey.neighbors(selected, files)
	for file: String in sources:
		if not Survey.read(file, _collect):
			return 1
		_add_collider()
	print("find_blank_walls: %d collision sectors, %d blank triangles (%.1fs)" % [
			sources.size(), _faces.size(), (Time.get_ticks_msec() - start) / 1000.0])
	## Give the physics server a tick to index the read-only soup before querying its direct state.
	await physics_frame
	await physics_frame
	_cast_fans(selected)
	for body: StaticBody3D in _bodies:
		body.free()
	_bodies.clear()
	_body_faces.clear()

	_edges.clear()
	var groups: Dictionary[int, Array] = {}
	for i in _faces.size():
		if not _faces[i].hits.is_empty():
			groups.get_or_add(_find(i), [])
	for i in _faces.size():
		var id := _find(i)
		if groups.has(id):
			groups[id].append(_faces[i])
	var walls: Array[Wall] = []
	for group: Array in groups.values():
		var wall := _wall(group, selected)
		if wall != null:
			walls.append(wall)
			_walls.insert(Survey.plan(wall.near_box), wall)
	_faces.clear()
	groups.clear()
	print("find_blank_walls: %d sectors, %d candidate planes before clearance (%.1fs)" % [
			sources.size(), walls.size(), (Time.get_ticks_msec() - start) / 1000.0])
	for file: String in sources:
		if not Survey.read(file, _cover_surface, _cover_instances):
			return 1

	var rows: Array[Array] = []
	for wall: Wall in walls:
		var row := _row(wall)
		if not row.is_empty():
			rows.append(row)
	print("find_blank_walls: %d results from %d selected sectors (%.1fs), rejected %s" % [
			rows.size(), selected.size(), (Time.get_ticks_msec() - start) / 1000.0, _drops])
	return _write(output, rows, overrides, selected == files)


## Connected triangles retain their real geometry. Shared edges also join the split across a sector
## boundary, without joining a different wall merely because it falls in the same angle bin.
func _collect(mesh: Mesh, surface: int, world: Transform3D, _bounds: AABB, buildings: bool) -> void:
	var arrays := mesh.surface_get_arrays(surface)
	var pos: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV] if arrays[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
	var style: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV2] if arrays[Mesh.ARRAY_TEX_UV2] != null else PackedVector2Array()
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR] if arrays[Mesh.ARRAY_COLOR] != null else PackedColorArray()
	var ix: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	var tagged := buildings and not uv.is_empty() and not style.is_empty() and not colours.is_empty()
	var indexed := not ix.is_empty()
	for i in pos.size():
		pos[i] = world * pos[i]
	for i in range(0, ix.size() if indexed else pos.size(), 3):
		var a := ix[i] if indexed else i
		if tagged and Survey.is_dress(uv[a], style[a]):
			continue
		var b := ix[i + 1] if indexed else i + 1
		var c := ix[i + 2] if indexed else i + 2
		var pa := pos[a]
		var pb := pos[b]
		var pc := pos[c]
		var cross := (pc - pa).cross(pb - pa)
		var area2 := cross.length()
		if area2 < 0.00001:
			continue
		var id := -1
		if tagged and area2 >= MIN_FACE_AREA2 and absf(cross.y) <= area2 * 0.003 \
				and Survey.blank_triangle(uv, style, colours, a, b, c):
			id = _faces.size()
			_link_face(Face.new(PackedVector3Array([pa, pb, pc]), PackedColorArray([colours[a], colours[b], colours[c]]),
					Survey.xz(cross).normalized(), id), id)
		_ray_faces.append(pa)
		_ray_faces.append(pb)
		_ray_faces.append(pc)
		_ray_ids.append(id)


func _link_face(face: Face, id: int) -> void:
	_faces.append(face)
	for k in 3:
		var a := _vertex_key(face.pos[k])
		var b := _vertex_key(face.pos[(k + 1) % 3])
		var key := a + "/" + b if a < b else b + "/" + a
		var edge: Array = _edges.get_or_add(key, [])
		for other: int in edge:
			var existing := _faces[other]
			if existing.normal.dot(face.normal) > 0.999999 and _tones_near(face, existing) \
					and absf((Survey.xz(existing.pos[0]) - Survey.xz(face.pos[0])).dot(face.normal)) < Survey.FIT:
				_faces[_find(other)].parent = _find(id)
		edge.append(id)


func _add_collider() -> void:
	if _ray_ids.is_empty():
		return
	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(_ray_faces)
	var child := CollisionShape3D.new()
	child.shape = shape
	var body := StaticBody3D.new()
	body.add_child(child)
	root.add_child(body)
	_bodies.append(body)
	_body_faces[body.get_rid()] = _ray_ids
	_ray_faces = PackedVector3Array()
	_ray_ids = PackedInt32Array()


## Each direction uses equal screen cells. A nonblank first hit keeps any wall behind it out
## of the count, including a modeled shop front or glazed wall laid over a blank shell.
func _cast_fans(selected: PackedStringArray) -> void:
	var reach := REACH + CHASE_BACK + 150.0
	var source_set := {}
	for file: String in selected:
		var parts := file.get_basename().split("_")
		source_set[Vector2i(int(parts[1]), int(parts[2]))] = true
	var space := root.world_3d.direct_space_state
	var query := PhysicsRayQueryParameters3D.new()
	query.hit_back_faces = true
	var fan := PackedVector3Array()
	var horizontal := tan(deg_to_rad(50.0))
	var vertical := tan(deg_to_rad(30.0))
	for y in RAY_HEIGHT:
		for x in RAY_WIDTH:
			fan.append(Vector3((2.0 * (x + 0.5) / RAY_WIDTH - 1.0) * horizontal,
					(2.0 * (y + 0.5) / RAY_HEIGHT - 1.0) * vertical, -1.0).normalized() * REACH)
	var hit_count := 0
	for i in _roads.size():
		var view := _roads[i]
		var car := Vector2(view.x, view.y)
		var lo := Survey.sector(car - Vector2.ONE * reach)
		var hi := Survey.sector(car + Vector2.ONE * reach)
		var near := false
		for x in range(lo.x, hi.x + 1):
			for z in range(lo.y, hi.y + 1):
				near = near or source_set.has(Vector2i(x, z))
		if not near:
			continue
		var heading := Vector3(view.z, 0.0, view.w)
		var p := Vector3(car.x, _map.terrain_height(car.x, car.y) + CHASE_HEIGHT, car.y) - heading * CHASE_BACK
		var basis := Basis.looking_at(heading.rotated(Vector3(-heading.z, 0.0, heading.x), -deg_to_rad(CHASE_PITCH)))
		query.from = p
		for ray: Vector3 in fan:
			query.to = p + basis * ray
			var hit := space.intersect_ray(query)
			if hit.is_empty():
				continue
			var ids: PackedInt32Array = _body_faces[hit.rid]
			var index := int(hit.face_index)
			if index < 0 or index >= ids.size() or ids[index] < 0:
				continue
			var face := _faces[ids[index]]
			var pos: Vector3 = hit.position
			if face.normal.dot(Survey.xz(p - pos)) <= 0.0:
				continue
			face.hits.append(pos)
			face.views.append(i)
			hit_count += 1
	print("find_blank_walls: %d first hits on blank faces" % hit_count)


static func _vertex_key(p: Vector3) -> String:
	return "%d,%d,%d" % [roundi(p.x * 100.0), roundi(p.y * 100.0), roundi(p.z * 100.0)]


static func _tones_near(a: Face, b: Face) -> bool:
	var ca := (a.colours[0] + a.colours[1] + a.colours[2]) / 3.0
	var cb := (b.colours[0] + b.colours[1] + b.colours[2]) / 3.0
	return maxf(absf(ca.r - cb.r), maxf(absf(ca.g - cb.g), absf(ca.b - cb.b))) < 0.16


func _find(id: int) -> int:
	while _faces[id].parent != id:
		_faces[id].parent = _faces[_faces[id].parent].parent
		id = _faces[id].parent
	return id


func _index_data(data: Dictionary) -> void:
	for b: Dictionary in data["buildings"]:
		var p: Array = b["p"]
		if p.size() < 6:
			continue
		var foot := Footprint.new()
		foot.poly.resize(p.size() / 2)
		foot.box = Rect2(Vector2(p[0], p[1]), Vector2.ZERO)
		for i in foot.poly.size():
			var q := Vector2(p[i * 2], p[i * 2 + 1])
			foot.poly[i] = q
			foot.box = foot.box.expand(q)
		foot.kind = str(b["kind"])
		foot.label = str(b["name"])
		foot.protected = foot.kind in PROTECTED_KINDS
		for word: String in PROTECTED_WORDS:
			foot.protected = foot.protected or word in foot.label.to_lower()
		_footprints.insert(foot.box, foot)

	for r: Dictionary in data["roads"]:
		if r["k"] not in DRIVE_KINDS or r.get("bridge", false) or r.has("dk") or r.has("hide"):
			continue
		var p: Array = r["p"]
		var next := ROAD_STEP * 0.5
		for i in range(0, p.size() - 2, 2):
			var a := Vector2(p[i], p[i + 1])
			var b := Vector2(p[i + 2], p[i + 3])
			var length := a.distance_to(b)
			var d := a.direction_to(b)
			while next < length:
				var q := a + d * next
				_roads.append(Vector4(q.x, q.y, d.x, d.y))
				_roads.append(Vector4(q.x, q.y, -d.x, -d.y))
				next += ROAD_STEP
			next -= length


func _wall(group: Array, selected: PackedStringArray) -> Wall:
	var first: Face = group[0]
	var wall := Wall.new()
	wall.normal = _normal(first.normal)
	var origin := Survey.xz(first.pos[0])
	var bounds := Rect2(Vector2(0.0, first.pos[0].y), Vector2.ZERO)
	for face: Face in group:
		for p: Vector3 in face.pos:
			var q := Survey.local(p, origin, wall.normal)
			bounds = bounds.expand(Vector2(q.x, q.y))
	if bounds.size.x < 3.0 or bounds.size.y < MIN_HEIGHT or bounds.get_area() < MIN_AREA:
		return null
	wall.point = _round_pos(Survey.xz(Survey.world(Vector2(bounds.get_center().x, 0.0), 0.0, origin, wall.normal)))
	wall.file = Survey.sector_file(Survey.sector(wall.point))
	if wall.file not in selected:
		return null
	var shift := Survey.local(Vector3(wall.point.x, 0.0, wall.point.y), origin, wall.normal).x
	bounds.position.x -= shift
	wall.span = _cm(bounds.size.x)
	wall.top = _cm(bounds.end.y)
	var base := _pavement(wall, bounds)
	if base < bounds.position.y - 3.0 or wall.top - base < MIN_HEIGHT:
		_drop("off pavement")
		return null
	wall.bottom = _cm(base)
	bounds.position.y = _cm(maxf(bounds.position.y, base))
	bounds.size.y = wall.top - bounds.position.y
	bounds.size.y = minf(bounds.size.y, maxf(LOW_WALL + 4.0, MAX_AREA / wall.span))
	wall.face_box = bounds
	var foot := _owner(wall)
	if foot != null:
		if foot.protected and not _included(wall.point):
			_drop("protected building")
			return null
		wall.label = foot.label
		wall.kind = foot.kind
	else:
		_drop("no building")
		return null
	for face: Face in group:
		var q := PackedVector3Array()
		for i in 3:
			q.append(Survey.local(face.pos[i], wall.point, wall.normal))
			var colour := face.colours[i]
			wall.colour_samples.append(Vector4(colour.r, colour.g, colour.b, q[i].y))
		var support := Survey.support(q[0], q[1], q[2], Survey.FIT)
		if not support.is_empty():
			wall.support.append(support)
			wall.hits.append_array(face.hits)
			wall.views.append_array(face.views)
	if wall.support.is_empty():
		return null
	if wall.hits.size() < MIN_EXPOSURE:
		return null
	wall.near_box = _wall_box(wall, bounds, -Survey.FIT, COVER)

	return wall


func _pavement(wall: Wall, bounds: Rect2) -> float:
	var y := -INF
	var low := INF
	var samples := maxi(2, ceili(bounds.size.x / 4.0))
	for i in samples:
		var s := lerpf(bounds.position.x, bounds.end.x, (i + 0.5) / samples)
		var p := Survey.world(Vector2(s, 0.0), 0.55, wall.point, wall.normal)
		var height := _map.terrain_height(p.x, p.z)
		y = maxf(y, height)
		low = minf(low, height)
	wall.level = y - low <= 0.45
	return y


## A matched footprint keeps railway structures and retaining walls out even when the material is
## plain stone. A protected building or name on any of the wall probes vetoes a nearby OSM match.
func _owner(wall: Wall) -> Footprint:
	var best: Footprint
	var closest := 4.0
	for fraction: float in [0.0, -0.32, 0.32]:
		var probe := Survey.xz(Survey.world(Vector2(wall.span * fraction, 0.0), -1.2, wall.point, wall.normal))
		for foot: Footprint in _footprints.query(Rect2(probe, Vector2.ZERO).grow(4.0)):
			if not foot.box.grow(4.0).has_point(probe):
				continue
			var d := INF
			if Geometry2D.is_point_in_polygon(probe, foot.poly):
				d = -1.0
			else:
				for i in foot.poly.size():
					var a := foot.poly[i]
					var b := foot.poly[(i + 1) % foot.poly.size()]
					d = minf(d, probe.distance_to(Geometry2D.get_closest_point_to_segment(probe, a, b)))
			if foot.protected and d < 2.0:
				return foot
			if d < closest:
				closest = d
				best = foot
	return best


static func _wall_box(wall: Wall, bounds: Rect2, near: float, far: float) -> AABB:
	var box := AABB(Survey.world(bounds.position, near, wall.point, wall.normal), Vector3.ZERO)
	for depth: float in [near, far]:
		box = box.expand(Survey.world(Vector2(bounds.end.x, bounds.position.y), depth, wall.point, wall.normal))
		box = box.expand(Survey.world(Vector2(bounds.position.x, bounds.end.y), depth, wall.point, wall.normal))
		box = box.expand(Survey.world(bounds.end, depth, wall.point, wall.normal))
	return box.grow(Survey.EPS)


func _cover_surface(mesh: Mesh, surface: int, world: Transform3D, box: AABB, buildings: bool) -> void:
	var candidates: Array[Wall] = []
	for wall: Wall in _walls.query(Survey.plan(box)):
		if wall.near_box.intersects(box):
			candidates.append(wall)
	if candidates.is_empty():
		return
	var arrays := mesh.surface_get_arrays(surface)
	var pos: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV] if arrays[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
	var style: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV2] if arrays[Mesh.ARRAY_TEX_UV2] != null else PackedVector2Array()
	var ix: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR] if arrays[Mesh.ARRAY_COLOR] != null else PackedColorArray()
	var indexed := not ix.is_empty()
	var tagged := buildings and not uv.is_empty() and not colours.is_empty() and not style.is_empty()
	var moved := PackedVector3Array()
	moved.resize(pos.size())
	for i in pos.size():
		moved[i] = world * pos[i]
	for i in range(0, ix.size() if indexed else pos.size(), 3):
		var index := ix[i] if indexed else i
		var next := ix[i + 1] if indexed else i + 1
		var last := ix[i + 2] if indexed else i + 2
		if tagged and Survey.is_dress(uv[index], style[index]):
			continue
		var a := moved[index]
		var b := moved[ix[i + 1] if indexed else i + 1]
		var c := moved[ix[i + 2] if indexed else i + 2]
		var tri := Survey.triangle_box(a, b, c).grow(Survey.EPS)
		var lo := Survey.Grid.cell(Survey.xz(tri.position))
		var hi := Survey.Grid.cell(Survey.xz(tri.end))
		var nearby: Array = _walls.cells.get(lo, []) if lo == hi else _walls.query(Survey.plan(tri))
		for wall: Wall in nearby:
			if not wall.near_box.intersects(tri):
				continue
			var pa := Survey.local(a, wall.point, wall.normal)
			var pb := Survey.local(b, wall.point, wall.normal)
			var pc := Survey.local(c, wall.point, wall.normal)
			var depth := maxf(pa.z, maxf(pb.z, pc.z))
			if depth < -Survey.FIT:
				continue
			if buildings and depth < Survey.FIT and minf(pa.z, minf(pb.z, pc.z)) > -Survey.FIT 					and tagged and (Survey.blank_triangle(uv, style, colours, index, next, last) or (b - a).cross(c - a).dot(Vector3(wall.normal.x, 0.0, wall.normal.y)) > 0.0):
				continue
			var cover := Survey.front_box(pa, pb, pc, -Survey.FIT, COVER)
			if cover.has_area():
				wall.cover.append(cover.grow(CLEARANCE))


## Batches can have their own signs and furniture. Instance bounds are conservative keep-outs.
func _cover_instances(batch: MultiMesh, world: Transform3D) -> void:
	var local_box := batch.mesh.get_aabb()
	var buffer := batch.buffer
	var stride := buffer.size() / maxi(1, batch.instance_count)
	if stride < 12:
		return
	var visible := batch.visible_instance_count if batch.visible_instance_count >= 0 else batch.instance_count
	for i in visible:
		var at := world * Survey.instance_transform(buffer, i * stride)
		if at.basis.x.is_zero_approx() and at.basis.y.is_zero_approx() and at.basis.z.is_zero_approx():
			continue
		var box := at * local_box
		for wall: Wall in _walls.query(Survey.plan(box)):
			if not wall.near_box.intersects(box.grow(Survey.EPS)):
				continue
			var lo := Vector3(INF, INF, INF)
			var hi := -lo
			for k in 8:
				var p := Survey.local(box.get_endpoint(k), wall.point, wall.normal)
				lo = lo.min(p)
				hi = hi.max(p)
			if hi.z >= -Survey.FIT and lo.z <= COVER:
				wall.cover.append(Rect2(Vector2(lo.x, lo.y), Vector2(hi.x - lo.x, hi.y - lo.y)).grow(CLEARANCE))


func _row(wall: Wall) -> Array:
	var rects: Array[Rect2] = []
	var area := 0.0
	var bounds := wall.face_box.grow(-INSET)
	bounds.size.y = minf(bounds.size.y, LOW_WALL + 2.0 - (bounds.position.y - wall.bottom))
	var size := Vector2i((bounds.size / SAMPLE).floor())
	if size.x < 1 or size.y < 1:
		return []
	var mask := _raster(wall, bounds.position, size)
	for i in 3:
		var rect := _rectangle(wall, bounds.position, size, mask)
		if not rect.has_area() or area + rect.get_area() > MAX_AREA:
			break
		_block_cells(mask, bounds.position, size, rect.grow(CLEARANCE))
		rects.append(rect)
		area += rect.get_area()
	if area < MIN_AREA:
		_drop("no plain rectangle")
		return []
	var per_view: Dictionary[int, int] = {}
	var exposure := 0
	for i in wall.hits.size():
		var hit := Survey.local(wall.hits[i], wall.point, wall.normal)
		if hit.y > wall.bottom + LOW_WALL:
			continue
		for rect: Rect2 in rects:
			if rect.has_point(Vector2(hit.x, hit.y)):
				var view := wall.views[i]
				per_view[view] = per_view.get(view, 0) + 1
				exposure += 1
				break
	if exposure < MIN_EXPOSURE:
		_drop("low exposure")
		return []
	var best := -1
	var best_view := -1
	var road_gap := INF
	for id: int in per_view:
		if per_view[id] > best or (per_view[id] == best and id < best_view):
			best = per_view[id]
			best_view = id
		var road := _roads[id]
		var local := Survey.local(Vector3(road.x, 0.0, road.y), wall.point, wall.normal)
		if absf(local.x) <= wall.span * 0.5 + 2.0 and local.z > 0.0:
			road_gap = minf(road_gap, local.z)
	var view := _roads[best_view]
	var shot := [_cm(view.x), _cm(view.y), _cm(rad_to_deg(atan2(-view.z, -view.w)))]
	var lo := _colour_at(wall, wall.bottom)
	var hi := _colour_at(wall, wall.top)
	var seed := absi(place_key(wall.point).hash())
	var kind := _kind(wall, lo.lerp(hi, 0.5), seed)
	var patches: Array[Array] = []
	for rect: Rect2 in rects:
		patches.append([_cm(rect.position.x), _cm(rect.position.y), _cm(rect.end.x), _cm(rect.end.y)])
	return [[_cm(wall.point.x), _cm(wall.point.y)], [snappedf(wall.normal.x, 0.000001), snappedf(wall.normal.y, 0.000001)],
			wall.span, wall.bottom, wall.top, patches, [lo.to_html(false), hi.to_html(false)], exposure, kind, seed, shot, wall.label,
			wall.level and road_gap <= 12.0]


## Rasterize support and exclusions once, then reuse the cells when pulling a second or third patch.
static func _raster(wall: Wall, start: Vector2, size: Vector2i) -> PackedByteArray:
	var mask := PackedByteArray()
	mask.resize(size.x * size.y)
	for tri: PackedVector2Array in wall.support:
		var box := Rect2(tri[0], Vector2.ZERO).expand(tri[1]).expand(tri[2])
		var lo := Vector2i(((box.position - start) / SAMPLE).floor()).clamp(Vector2i.ZERO, size - Vector2i.ONE)
		var hi := Vector2i(((box.end - start) / SAMPLE).floor()).clamp(Vector2i.ZERO, size - Vector2i.ONE)
		for y in range(lo.y, hi.y + 1):
			for x in range(lo.x, hi.x + 1):
				var at := start + Vector2(x + 0.5, y + 0.5) * SAMPLE
				if Geometry2D.point_is_inside_triangle(at, tri[0], tri[1], tri[2]):
					mask[y * size.x + x] = 1
	for cover: Rect2 in wall.cover:
		_block_cells(mask, start, size, cover)
	return mask


static func _block_cells(mask: PackedByteArray, start: Vector2, size: Vector2i, box: Rect2) -> void:
	var lo := Vector2i(((box.position - start) / SAMPLE).floor()).max(Vector2i.ZERO)
	var hi := Vector2i(((box.end - start) / SAMPLE).floor()).min(size - Vector2i.ONE)
	for y in range(lo.y, hi.y + 1):
		for x in range(lo.x, hi.x + 1):
			mask[y * size.x + x] = 0


## Histogram rectangles of the half-metre cells, rather than the bounding box of all free cells.
## Sampling proposes a shape. The subsequent polygon subtraction rejects even a sub-cell gap.
static func _rectangle(wall: Wall, origin: Vector2, size: Vector2i, mask: PackedByteArray) -> Rect2:
	var width := size.x
	var heights := PackedInt32Array()
	heights.resize(width)
	var best := Rect2()
	for y in size.y:
		for x in width:
			heights[x] = heights[x] + 1 if mask[y * width + x] else 0
		var stack := PackedInt32Array()
		for x in width + 1:
			var run := heights[x] if x < width else 0
			while not stack.is_empty() and heights[stack[-1]] > run:
				var h := heights[stack[-1]]
				stack.resize(stack.size() - 1)
				var start := stack[-1] + 1 if not stack.is_empty() else 0
				if (x - start) * SAMPLE < 3.0 or h * SAMPLE < 3.0:
					continue
				var low := origin + Vector2(start, y + 1 - h) * SAMPLE
				var high := origin + Vector2(x, y + 1) * SAMPLE
				var snapped_low := Vector2(ceilf(low.x * 100.0), ceilf(low.y * 100.0)) / 100.0
				var snapped_high := Vector2(floorf(high.x * 100.0), floorf(high.y * 100.0)) / 100.0
				var candidate := Rect2(snapped_low, snapped_high - snapped_low)
				if candidate.size.x >= 3.0 and candidate.size.y >= 3.0 and candidate.get_area() > maxf(best.get_area(), MIN_PATCH) 						and Survey.backed(candidate, wall.support):
					best = candidate
			stack.append(x)
	return best


static func _colour_at(wall: Wall, y: float) -> Color:
	var low := Vector4.ZERO
	var high := Vector4.ZERO
	var lows := 0
	var highs := 0
	var y0 := INF
	var y1 := -INF
	for sample: Vector4 in wall.colour_samples:
		y0 = minf(y0, sample.w)
		y1 = maxf(y1, sample.w)
	for sample: Vector4 in wall.colour_samples:
		if sample.w <= y0 + 0.05:
			low += sample
			lows += 1
		if sample.w >= y1 - 0.05:
			high += sample
			highs += 1
	var mix_y := clampf(inverse_lerp(y0, y1, y), 0.0, 1.0)
	var rgb := (low / lows).lerp(high / highs, mix_y)
	return Color(rgb.x, rgb.y, rgb.z)


static func _kind(wall: Wall, colour: Color, seed: int) -> String:
	var h := wall.top - wall.bottom
	if wall.span > PARTY_WIDTH or h < 8.0 or wall.kind in HALL_KINDS:
		return "hall"
	var warmth := colour.r - colour.b
	var block_chance := 0.55 if warmth < 0.085 else 0.18
	if h >= 19.0:
		block_chance += 0.25
	return "block" if float(seed % 100) < block_chance * 100.0 else "party"


## An owner-reviewed reference can allow a protected site or a low score. It still needs
## first hits, unobstructed patches and the same physical backing as any other row.
func _included(point: Vector2) -> bool:
	return (_overrides.get(place_key(point), {}) as Dictionary).get("include", false)


func _drop(reason: String) -> void:
	_drops[reason] = _drops.get(reason, 0) + 1


static func _cm(value: float) -> float:
	return roundf(value * 100.0) / 100.0


static func _round_pos(p: Vector2) -> Vector2:
	return Vector2(_cm(p.x), _cm(p.y))


static func _normal(n: Vector2) -> Vector2:
	return n.snapped(Vector2.ONE * 0.000001).normalized()


static func place_key(p: Vector2) -> String:
	return "%.2f,%.2f" % [p.x, p.y]


static func _rank(a: Array, b: Array) -> bool:
	if a[Dress.EXPOSURE] != b[Dress.EXPOSURE]:
		return float(a[Dress.EXPOSURE]) > float(b[Dress.EXPOSURE])
	return place_key(Dress.point(a)) < place_key(Dress.point(b))


static func _write(output: String, rows: Array[Array], overrides: Dictionary, capped: bool) -> int:
	rows.sort_custom(func(a: Array, b: Array) -> bool:
		var edit_a: Dictionary = overrides.get(place_key(Dress.point(a)), {})
		var edit_b: Dictionary = overrides.get(place_key(Dress.point(b)), {})
		var pinned_a := bool(edit_a.get("include", false)) or edit_a.has("mural")
		var pinned_b := bool(edit_b.get("include", false)) or edit_b.has("mural")
		return pinned_a if pinned_a != pinned_b else _rank(a, b))
	var count := {"party": 0, "block": 0, "hall": 0}
	var total := 0
	var keep: Array[Array] = []
	var places := {}
	for row: Array in rows:
		var key := place_key(Dress.point(row))
		var edit: Dictionary = overrides.get(key, {})
		if edit.get("skip", false) or places.has(key):
			continue
		if capped and row[Dress.EXPOSURE] < PUBLISH_EXPOSURE and not edit.get("include", false):
			continue
		row[Dress.KIND] = edit.get("kind", row[Dress.KIND])
		var vertices: PackedVector3Array = Dress.mesh_arrays(row)[Mesh.ARRAY_VERTEX]
		var cost := vertices.size() / 3
		if cost > Dress.budget(row):
			push_error("find_blank_walls: dressing exceeds its wall budget at " + key)
			return 1
		if capped and total + cost > Dress.CITY_BUDGET:
			continue
		places[key] = true
		total += cost
		count[row[Dress.KIND]] += 1
		keep.append(row)
	keep.sort_custom(func(a: Array, b: Array) -> bool:
		var x := Dress.point(a)
		var y := Dress.point(b)
		return x.x < y.x if x.x != y.x else x.y < y.y)
	if not Survey.write_rows(output, keep, overrides):
		return 1
	print("find_blank_walls: OK, %s, %d triangles" % [count, total])
	return 0
