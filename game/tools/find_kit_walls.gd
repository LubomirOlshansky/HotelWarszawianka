extends SceneTree
## Survey built façades and their pavement for the street kit. Reads packed sectors only.
## godot --headless --path game --script res://tools/find_kit_walls.gd --quit-after 3600 -- --nosave --out=build/kit_walls.json
## The output is relative to the checkout, then passed to bake_street_kit.py --walls=FILE.

const Survey := preload("res://tools/blank_wall_survey.gd")
const Entrances := preload("res://scripts/house_entrances.gd")
const SCOPE := [
	[Vector2(-1337, -615), Vector2(-1166, -465), Vector2(-1091, -256), Vector2(-977, 53),
		Vector2(-872, 411), Vector2(-750, 669), Vector2(-594, 1095)],
	[Vector2(-1700, 700), Vector2(-1300, 560), Vector2(-872, 411), Vector2(-711, 426), Vector2(-433, 330), Vector2(-195, 253)],
	[Vector2(-195, 253), Vector2(-300, 0), Vector2(-430, -330)],
	[Vector2(-1181, -94), Vector2(-1060, -230), Vector2(-700, -300), Vector2(-430, -330)],
]
const HOUSE := ["apartments", "residential", "house", "terrace", "yes"]
const LEAVE := ["sawa", "wars", "junior", "mercure"]
const WALL_KINDS := ["pipe", "ac", "number"]
const OFFSET := 0.023
const RULES := "res://data/street_kit_rules.json"
const MAX_PIPE := 45.0
const EAVE_CLEARANCE := 0.16


class Face:
	var pos: PackedVector3Array
	var uv: PackedVector2Array
	var colour: PackedColorArray
	var style: float
	var normal: Vector3
	var tag: bool
	var box: AABB

	func _init(points: PackedVector3Array, tex: PackedVector2Array, col: PackedColorArray, mode: float, building: bool) -> void:
		pos = points
		uv = tex
		colour = col
		style = mode
		tag = building
		normal = (pos[2] - pos[0]).cross(pos[1] - pos[0]).normalized()
		box = Survey.triangle_box(pos[0], pos[1], pos[2]).grow(0.001)

	func planar(p: Vector2, n: Vector2) -> PackedVector3Array:
		return PackedVector3Array([Survey.local(pos[0], p, n), Survey.local(pos[1], p, n), Survey.local(pos[2], p, n)])


class Evidence:
	var walls := Survey.Grid.new()
	var ground := Survey.Grid.new()
	var fixtures := Survey.Grid.new()
	var houses := Survey.Grid.new()
	var protected := Survey.Grid.new()
	var streets := Survey.Grid.new()
	var seen: Array[Face] = []
	var addresses: Array = []
	var loaded := PackedStringArray()
	var rejected := {}

	func open() -> bool:
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
		if not data is Dictionary or not read_rules():
			return false
		var surveyed_eras := PackedVector2Array()
		for poi: Dictionary in data.get("pois", []):
			var era: Dictionary = _historic_addresses.get(str(poi.get("name", "")), {})
			var year := int(era.get("year", 0))
			if poi.get("k") == "address" and year > 0 and year <= 1959 and not str(era.get("source", "")).is_empty():
				surveyed_eras.append(Vector2(float(poi.x), float(poi.z)))
		for road: Dictionary in data.get("roads", []):
			if str(road.get("name", "")).is_empty() or road.has("dk") or road.has("tn") or bool(road.get("bridge", false)):
				continue
			var line := _poly(road.p)
			for i in range(1, line.size()):
				var a := line[i - 1]
				var b := line[i]
				if route_offset((a + b) * 0.5).length() <= 58.0 + a.distance_to(b) * 0.5:
					streets.insert(Rect2(a, Vector2.ZERO).expand(b).grow(28.0), PackedVector2Array([a, b]))
		for b: Dictionary in data.get("buildings", []):
			var outline := _poly(b.p)
			if outline.size() < 3:
				continue
			var bounds := _bounds(outline)
			if bounds.size.length() * 0.5 + 34.0 < route_offset(bounds.get_center()).length():
				continue
			var named := str(b.get("name", "")).to_lower()
			var house := {"poly": outline, "box": bounds, "seed": _house_seed(bounds.get_center())}
			for at: Vector2 in surveyed_eras:
				if bounds.has_point(at) and Geometry2D.is_point_in_polygon(at, outline):
					house["documented_era"] = true
					break
			if str(b.get("kind")) in HOUSE and not b.has("u") and float(b.get("mh", 0)) <= 1.0 and named not in LEAVE and "mercure" not in named:
				houses.insert(bounds.grow(3.0), house)
			else:
				protected.insert(bounds.grow(0.4), house)
		for b: Dictionary in data.get("landmarks", []):
			var poly := _poly(b.p)
			if poly.size() >= 3:
				var bounds := _bounds(poly)
				protected.insert(bounds.grow(0.5), {"poly": poly, "box": bounds})
		var number := RegEx.create_from_string(" (\\d+[A-Za-z]?)$")
		for p: Dictionary in data.get("pois", []):
			if p.get("k") != "address" or not p.has("door"):
				continue
			var at := Vector2(float(p.x), float(p.z))
			var door := Vector2(float(p.door[0]), float(p.door[1]))
			var match_number := number.search(str(p.name))
			if match_number != null and minf(route_offset(at).length(), route_offset(door).length()) < 42.0:
				addresses.append([at, door, match_number.get_string(1).to_upper()])
		return true

	func load_sectors(points := PackedVector2Array()) -> bool:
		var available := Survey.files()
		var requested := {}
		if points.is_empty():
			for file: String in available:
				var tokens := file.get_basename().split("_")
				var centre := (Vector2(float(tokens[1]), float(tokens[2])) + Vector2(0.5, 0.5)) * Survey.SECTOR_SIZE
				if route_offset(centre).length() <= Survey.SECTOR_SIZE * 0.71 + 34.0:
					requested[file] = true
		else:
			for p: Vector2 in points:
				for corner: Vector2 in [p, p + Vector2(4, 4), p + Vector2(-4, 4), p + Vector2(4, -4), p - Vector2(4, 4)]:
					requested[Survey.sector_file(Survey.sector(corner))] = true
		var files: Array = requested.keys()
		files.sort()
		for file: String in files:
			if file not in available:
				return false
			var scene := ResourceLoader.load(Survey.SECTORS + file, "PackedScene", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
			if scene == null:
				return false
			var node := scene.instantiate()
			_floor_walk(node, Transform3D.IDENTITY)
			Survey._walk(node, Transform3D.IDENTITY, _walls, _instances, _label, false)
			node.free()
			loaded.append(file)
		return not loaded.is_empty()

	func _floor_walk(node: Node, parent: Transform3D) -> void:
		var world := parent * (node as Node3D).transform if node is Node3D else parent
		if node is MeshInstance3D and node.mesh is ArrayMesh:
			var m: ArrayMesh = node.mesh
			for i in m.get_surface_count():
				var shader := Survey._shader(node.get_active_material(i)).get_file()
				if shader.begins_with("ground") and m.surface_get_primitive_type(i) == Mesh.PRIMITIVE_TRIANGLES:
					_collect(m.surface_get_arrays(i), world, false, true)
		for child: Node in node.get_children():
			_floor_walk(child, world)

	func _walls(mesh: Mesh, i: int, world: Transform3D, box: AABB, building: bool) -> void:
		var plan := Survey.plan(box)
		if route_offset(plan.get_center()).length() <= 34.0 + plan.size.length() * 0.5:
			_collect(mesh.surface_get_arrays(i), world, building, false)

	func _label(box: AABB) -> void:
		# Survey also reports whole signed mesh bounds. Their per-triangle cover is collected above.
		# Labels are the unit bounds generated by the survey's Label3D callback.
		if box.size.is_equal_approx(Vector3.ONE * 2.0):
			fixtures.insert(Survey.plan(box), box)

	func _instances(batch: MultiMesh, world: Transform3D) -> void:
		var bounds := batch.mesh.get_aabb()
		var buffer := batch.buffer
		var stride := buffer.size() / maxi(1, batch.instance_count)
		if stride < 12:
			return
		var visible := batch.visible_instance_count if batch.visible_instance_count >= 0 else batch.instance_count
		for i in visible:
			var xf := world * Survey.instance_transform(buffer, i * stride)
			if route_offset(Survey.xz(xf.origin)).length() < 35.0 and not xf.basis.x.is_zero_approx():
				var box := xf * bounds
				fixtures.insert(Survey.plan(box), box)

	func _collect(arr: Array, xf: Transform3D, building: bool, floor_surface: bool) -> void:
		var pos: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var tex := PackedVector2Array() if arr[Mesh.ARRAY_TEX_UV] == null else arr[Mesh.ARRAY_TEX_UV] as PackedVector2Array
		var style := PackedVector2Array() if arr[Mesh.ARRAY_TEX_UV2] == null else arr[Mesh.ARRAY_TEX_UV2] as PackedVector2Array
		var colours := PackedColorArray() if arr[Mesh.ARRAY_COLOR] == null else arr[Mesh.ARRAY_COLOR] as PackedColorArray
		var idx := PackedInt32Array() if arr[Mesh.ARRAY_INDEX] == null else arr[Mesh.ARRAY_INDEX] as PackedInt32Array
		var tagged := building and not (tex.is_empty() or style.is_empty() or colours.is_empty())
		for i in pos.size():
			pos[i] = xf * pos[i]
		for i in range(0, idx.size() if not idx.is_empty() else pos.size(), 3):
			var a := idx[i] if not idx.is_empty() else i
			var b := idx[i + 1] if not idx.is_empty() else i + 1
			var c := idx[i + 2] if not idx.is_empty() else i + 2
			if floor_surface and (tex.is_empty() or not int(roundf(tex[a].y)) in [0, 2, 4]):
				continue
			if tagged and Survey.is_dress(tex[a], style[a]):
				tagged = false  # modeled hoods and awnings cover a patch just like other meshes
				_store(pos[a], pos[b], pos[c], PackedVector2Array(), PackedColorArray(), -10.0, false, floor_surface)
				tagged = true
				continue
			var uv := PackedVector2Array([tex[a], tex[b], tex[c]]) if tagged else PackedVector2Array()
			var col := PackedColorArray([colours[a], colours[b], colours[c]]) if tagged else PackedColorArray()
			var mode := style[a].x if tagged and is_equal_approx(style[a].x, style[b].x) and is_equal_approx(style[a].x, style[c].x) else -10.0
			_store(pos[a], pos[b], pos[c], uv, col, mode, tagged, floor_surface)

	func _store(a: Vector3, b: Vector3, c: Vector3, uv: PackedVector2Array,
			col: PackedColorArray, mode: float, tagged: bool, floor_surface: bool) -> void:
		var bounds := Survey.plan(Survey.triangle_box(a, b, c))
		if route_offset(bounds.get_center()).length() > bounds.size.length() * 0.5 + 34.0:
			return
		var face := Face.new(PackedVector3Array([a, b, c]), uv, col, mode, tagged)
		if face.normal.is_zero_approx():
			return
		if floor_surface:
			if face.normal.y > 0.75:
				ground.insert(Survey.plan(face.box), face)
		else:
			walls.insert(Survey.plan(face.box), face)
			if tagged and mode >= -1.0 and absf(face.normal.y) < 0.005 and face.box.size.y >= 2.0:
				seen.append(face)

	func _pavement(p: Vector2) -> float:
		var height := -INF
		for face: Face in ground.query(Rect2(p, Vector2.ZERO)):
			var a := face.pos[0]
			var v := _weights(p, Survey.xz(a), Survey.xz(face.pos[1]), Survey.xz(face.pos[2]))
			if minf(v.x, minf(v.y, v.z)) >= -0.001:
				height = maxf(height, v.x * a.y + v.y * face.pos[1].y + v.z * face.pos[2].y)
		return height

	func _house(p: Vector2, n: Vector2) -> Dictionary:
		var inward := p - n * 0.42
		for blocked: Dictionary in protected.query(Rect2(inward, Vector2.ZERO)):
			if Geometry2D.is_point_in_polygon(inward, blocked.poly):
				return {}
		for house: Dictionary in houses.query(Rect2(inward, Vector2.ZERO)):
			if Geometry2D.is_point_in_polygon(inward, house.poly):
				return house
		return {}

	static var _zones: Array = []
	static var _wall_zones: Array = []
	static var _cells: Array = []
	static var _historic_addresses: Dictionary = {}

	static func read_rules() -> bool:
		if not _zones.is_empty():
			return true
		var values: Variant = JSON.parse_string(FileAccess.get_file_as_string(RULES))
		if not values is Dictionary or not values.get("zones") is Array or not values.get("cells") is Array:
			return false
		_zones = _make_zones(values.zones)
		_wall_zones = _make_zones(values.get("wall_omit", []))
		_historic_addresses = values.get("historic_addresses", {})
		for pair: Array in values.cells:
			_cells.append(Vector2i(int(pair[0]), int(pair[1])))
		return not _zones.is_empty()

	static func _make_zones(records: Array) -> Array:
		var zones := []
		for record: Dictionary in records:
			var ring: PackedVector2Array
			var closed := not record.has("line")
			if record.has("rect"):
				var r: Array = record.rect
				ring = PackedVector2Array([Vector2(r[0], r[1]), Vector2(r[2], r[1]), Vector2(r[2], r[3]), Vector2(r[0], r[3])])
			else:
				ring = _poly(record.get("polygon", record.get("line", [])))
			var buffer := float(record.get("buffer", 0))
			zones.append([str(record.name), ring, closed, buffer, _bounds(ring).grow(buffer + 0.002)])
		return zones

	static func exclusion(p: Vector2, wall := false) -> String:
		for zone: Array in (_zones + _wall_zones if wall else _zones):
			if not (zone[4] as Rect2).has_point(p):
				continue
			var line: PackedVector2Array = zone[1]
			if bool(zone[2]) and (Geometry2D.is_point_in_polygon(p, line)
					or p.distance_to(Geometry2D.get_closest_point_to_segment(p, line[-1], line[0])) <= float(zone[3]) + 0.001):
				return zone[0]
			if _gap(p, line) <= float(zone[3]) + 0.001:
				return zone[0]
		return ""

	static func kit_cells() -> Array:
		return _cells

	func _party_or_corner(p: Vector2, house: Dictionary) -> bool:
		var poly: PackedVector2Array = house.poly
		for i in poly.size():
			var v := poly[i]
			if p.distance_to(v) > 1.27:
				continue
			var a := poly[(i - 1 + poly.size()) % poly.size()] - v
			var b := poly[(i + 1) % poly.size()] - v
			if a.length() > 0.4 and b.length() > 0.4 and absf(a.normalized().dot(b.normalized())) < 0.94:
				return true
		for other: Dictionary in houses.query(Rect2(p - Vector2.ONE * 1.25, Vector2.ONE * 2.5)):
			if other.seed != house.seed:
				var ring: PackedVector2Array = other.poly
				if minf(_gap(p, ring), p.distance_to(Geometry2D.get_closest_point_to_segment(p, ring[-1], ring[0]))) <= 1.24:
					return true
		return false

	func front_key(p: Vector2, yaw: float) -> String:
		var n := Vector2(sin(yaw), cos(yaw))
		var house := _house(p, n)
		return "%d:%d:%d" % [int(house.get("seed", 0)), roundi(yaw * 15.0), roundi(p.dot(n) * 0.4)]

	func _street_facing(p: Vector2, n: Vector2) -> bool:
		for road: PackedVector2Array in streets.query(Rect2(p, Vector2.ZERO)):
			var kerb := Geometry2D.get_closest_point_to_segment(p, road[0], road[1])
			var to_street := kerb - p
			if to_street.length() <= 27.0 and n.dot(to_street.normalized()) >= 0.45:
				var blocked := false
				for i in range(1, 10):
					var at := p.lerp(kerb, float(i) * 0.1)
					for group: Survey.Grid in [houses, protected]:
						for mass: Dictionary in group.query(Rect2(at, Vector2.ZERO)):
							if Geometry2D.is_point_in_polygon(at, mass.poly):
								blocked = true
								break
					if blocked:
						break
				if not blocked:
					return true
		return false

	func prove(row: Array) -> String:
		var p := Vector2(float(row[1]), float(row[2]))
		var yaw: float = row[3]
		var n := Vector2(sin(yaw), cos(yaw))
		var y: float = row[5]
		var house := _house(p, n)
		if route_offset(p).length() > 30.0 or house.is_empty():
			return "wall site"
		var reserved := exclusion(p, true)
		if not reserved.is_empty():
			return "excluded: " + reserved
		var level := _pavement(p + n * 0.36)
		if not is_finite(level):
			return "seated pavement"
		var kind: String = row[0]
		var patch: Rect2
		var depth: float
		match kind:
			"pipe":
				var height := float(row[4][0])
				if absf(y - level) > 0.025 or height > MAX_PIPE or height < 2.5 or not _party_or_corner(p, house):
					return "pipe height/party line"
				if not _street_facing(p, n):
					return "pipe faces away from street"
				patch = Rect2(-0.078, y + 0.025, 0.156, height - 0.029)
				depth = 0.29
			"ac":
				if y - level < 2.999 or y - level > 25.001:
					return "AC height"
				patch = Rect2(-0.404, y - 0.194, 0.808, 0.80)
				depth = 0.31
			"number":
				if absf(y - level - 2.6) > 0.025:
					return "number height"
				patch = Rect2(-0.227, y - 0.152, 0.454, 0.304)
				depth = 0.04
		var around := Rect2(p - Vector2.ONE * 1.5, Vector2.ONE * 3.0)
		var support: Array[PackedVector2Array] = []
		var covered := false
		var top := -INF
		var prewar := false
		var newer := false
		var has_door := false
		for face: Face in walls.query(around):
			var local := face.planar(p, n)
			var face_n := Vector3(n.x, 0, n.y)
			var on_plane := face.tag and face.normal.dot(face_n) > 0.999 and _plane(local)
			if on_plane and _x_contains(local, 0.0):
				top = maxf(top, _face_top(local, 0.0))
				var mode := HouseTypes.decode(face.style)
				prewar = prewar or mode in [1, 2, 3, 4, 5, 6, 7]
				newer = newer or mode >= 8 or face.style < 0.0
				if kind == "number":
					has_door = has_door or _address_door(face, local, p, n, str(row[4]))
			var cover := Survey.front_box(local[0], local[1], local[2], -0.060, depth + 0.03)
			if not cover.intersects(patch):
				continue
			if on_plane and _blank(face, local, patch.intersection(cover)):
				support.append(PackedVector2Array([Vector2(local[0].x, local[0].y), Vector2(local[1].x, local[1].y),
						Vector2(local[2].x, local[2].y)]))
			elif on_plane or _projection_hits(local, patch, depth):
				covered = true
		if covered:
			return "wall opening or projection"
		for box: AABB in fixtures.query(around):
			if _box_covers(box, p, n, patch, depth):
				return "wall fixture"
		if not Survey.backed(patch, support):
			return "wall backing"
		if kind == "pipe":
			if absf(top - y - float(row[4][0]) - EAVE_CLEARANCE) > 0.075 or not _has_eave(walls.query(around), p, n, top):
				return "pipe eaves"
			# Some surveyed masonry carries no individual façade type. Its
			# ordinary footprint and a documented historic district supply
			# the era only when the wall has no evidence of a newer type.
			var district := HouseTypes.zone_at((house.box as Rect2).get_center())
			var historic_district := district >= 0 and HouseTypes.zone_family(district) == "prewar"
			if not bool(house.get("documented_era", false)) and not prewar and (newer or not historic_district):
				return "pipe house era"
		if kind == "number" and not has_door:
			return "number lacks matching address door"
		return ""

	func _address_door(face: Face, local: PackedVector3Array, p: Vector2, n: Vector2, label: String) -> bool:
		var styled := HouseTypes.typed_style(face.style)
		var row := HouseTypes.facade_row(styled)
		var grid := HouseTypes.facade_grid(styled)
		if row.is_empty() or grid.z <= 0.0:
			return false
		var t := Vector2(-n.y, n.x)
		var sample_y := face.box.position.y + face.box.size.y * 0.5
		var at := _uv(face, local, Vector2(0, sample_y)).x
		var slope := _uv(face, local, Vector2(1, sample_y)).x - at
		if absf(slope) < 0.1:
			return false
		for address: Array in addresses:
			if address[2] != label:
				continue
			var anchor: Vector2 = address[0]
			var approach: Vector2 = address[1]
			if p.distance_to(anchor) > 18.0 or approach.distance_to(anchor) > 65.0:
				continue
			var d := (approach - anchor).dot(n)
			if d < 0.1:
				continue
			var along := (p - anchor).dot(n) / d
			if along < -0.15 or along > 1.0:
				continue
			var projected := anchor.lerp(approach, along)
			var bay := floorf((at + (projected - p).dot(t) * slope) / grid.z)
			var door_u := ((bay + 0.5) * grid.z - at) / slope
			if absf(door_u) >= 1.18 and absf(door_u) <= 2.25 and _x_contains(local, door_u) \
					and Entrances.is_door(bay, Entrances.axis_seed(styled), row):
				return true
		return false

	func rows(pipes_only := false) -> Array:
		var rows_out := []
		var accepted := {}
		var per_front := {}
		for face: Face in seen:
			var n := Survey.xz(face.normal).normalized()
			var first := Survey.xz(face.pos[0])
			var t := Vector2(-n.y, n.x)
			var positions := [0.0, (Survey.xz(face.pos[1]) - first).dot(t), (Survey.xz(face.pos[2]) - first).dot(t)]
			var lo: float = positions.min()
			var hi: float = positions.max()
			if hi - lo < 1.2:
				continue
			var count := maxi(1, int((hi - lo) / 0.55))
			var tested := {}
			for i in range(count + 1):
				var p := first + t * lerpf(lo + 0.21, hi - 0.21, float(i) / count) + n * OFFSET
				var ground_y := _pavement(p + n * 0.36)
				var house := _house(p, n)
				if not is_finite(ground_y) or house.is_empty() or not exclusion(p, true).is_empty() or route_offset(p).length() > 30.0:
					continue
				var yaw := snappedf(atan2(n.x, n.y), 0.00001)
				var base := [snappedf(p.x, 0.001), snappedf(p.y, 0.001), yaw]
				var front := front_key(Vector2(base[0], base[1]), yaw)
				if not pipes_only and i % 2 == 0 and int(per_front.get(front, 0)) < 2:
					for lift: float in [3.2, 3.9, 4.8, 5.6, 6.8, 8.2, 10.4, 12.4, 15.5, 19.0, 23.0]:
						if ground_y + lift + 0.61 >= face.box.end.y:
							break
						var ac := ["ac"] + base + ["", snappedf(ground_y + lift, 0.001)]
						if _take(ac, accepted, rows_out):
							per_front[front] = int(per_front.get(front, 0)) + 1
							break
				if _party_or_corner(p, house) and _street_facing(p, n):
					for shift: float in [0.0, -0.14, 0.14, -0.28, 0.28]:
						var trial := p + t * shift
						var pipe_key := Vector2i((trial * 20.0).round())
						if tested.has(pipe_key):
							continue
						tested[pipe_key] = true
						var pipe := _pipe_row(trial, n, yaw, house)
						if not pipe.is_empty() and _take(pipe, accepted, rows_out):
							break
				if pipes_only:
					continue
				for addr: Array in addresses:
					var home: Vector2 = addr[0]
					if home.distance_squared_to(p) < 18.0 * 18.0:
						var candidate := ["number"] + base + [addr[2], snappedf(ground_y + 2.6, 0.001)]
						if _take(candidate, accepted, rows_out):
							break
		rows_out.sort_custom(func(a: Array, b: Array) -> bool: return str(a) < str(b))
		return rows_out

	func _pipe_row(p: Vector2, n: Vector2, yaw: float, house: Dictionary) -> Array:
		if not _party_or_corner(p, house):
			return []
		var ground_y := _pavement(p + n * 0.36)
		if not is_finite(ground_y):
			return []
		var top := -INF
		for panel: Face in walls.query(Rect2(p - Vector2.ONE, Vector2.ONE * 2.0)):
			if panel.tag and panel.normal.dot(Vector3(n.x, 0, n.y)) > 0.999:
				var local := panel.planar(p, n)
				if _plane(local):
					top = maxf(top, _face_top(local, 0.0))
		var height := snappedf(top - ground_y - EAVE_CLEARANCE, 0.001)
		if not is_finite(height) or height < 2.5 or height > MAX_PIPE:
			return []
		return ["pipe", snappedf(p.x, 0.001), snappedf(p.y, 0.001), yaw,
				[height, (int(house.seed) % 2) == 0], snappedf(ground_y, 0.001)]


	func _take(row: Array, accepted: Dictionary, out: Array) -> bool:
		var p := Vector2(float(row[1]), float(row[2]))
		var key := "%s:%s:%s" % [row[0], roundi(p.x * 10.0), roundi(p.y * 10.0)]
		if accepted.has(key):
			return false
		for other: Array in out:
			var at := Vector2(float(other[1]), float(other[2]))
			var gap := 2.1 if row[0] == other[0] else 0.58
			if p.distance_to(at) < gap:
				return false
			if row[0] == "number" and other[0] == "number" and row[4] == other[4] and p.distance_to(at) < 18.0:
				return false
		var why := prove(row)
		if not why.is_empty():
			var cause := "%s · %s" % [row[0], why]
			rejected[cause] = int(rejected.get(cause, 0)) + 1
			if why in ["pipe house era", "pipe eaves"] and int(rejected[cause]) <= 4:
				print("find_kit_walls example: %s at %s" % [why, p])
			return false
		accepted[key] = true
		out.append(row)
		return true


	static func _poly(flat: Array) -> PackedVector2Array:
		var p := PackedVector2Array()
		for i in range(0, flat.size() - 1, 2):
			p.append(Vector2(float(flat[i]), float(flat[i + 1])))
		return p


	static func _bounds(poly: PackedVector2Array) -> Rect2:
		var out := Rect2(poly[0], Vector2.ZERO)
		for p: Vector2 in poly:
			out = out.expand(p)
		return out


	static func _gap(p: Vector2, line: PackedVector2Array) -> float:
		var d := INF
		for i in range(1, line.size()):
			d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, line[i - 1], line[i])))
		return d


	## Vector from a wall to the closest road in the brief.
	static func route_offset(p: Vector2) -> Vector2:
		var best := Vector2(INF, INF)
		for route: Array in SCOPE:
			for i in range(1, route.size()):
				var q := Geometry2D.get_closest_point_to_segment(p, route[i - 1], route[i]) - p
				if q.length_squared() < best.length_squared():
					best = q
		return best


	static func _house_seed(p: Vector2) -> int:
		return absi(roundi(p.x * 10.0) * 73856093 ^ roundi(p.y * 10.0) * 19349663)


	static func _weights(p: Vector2, a: Vector2, b: Vector2, c: Vector2) -> Vector3:
		var area := (b - a).cross(c - a)
		if absf(area) < 0.00001:
			return Vector3(-INF, -INF, -INF)
		var u := (p - a).cross(c - a) / area
		var v := (b - a).cross(p - a) / area
		return Vector3(1.0 - u - v, u, v)


	static func _uv(face: Face, local: PackedVector3Array, p: Vector2) -> Vector2:
		var w := _weights(p, Vector2(local[0].x, local[0].y), Vector2(local[1].x, local[1].y), Vector2(local[2].x, local[2].y))
		return face.uv[0] * w.x + face.uv[1] * w.y + face.uv[2] * w.z


	static func _plane(local: PackedVector3Array) -> bool:
		for v: Vector3 in local:
			if v.z > -0.002 or v.z < -0.060:
				return false
		return true


	static func _x_contains(local: PackedVector3Array, x: float) -> bool:
		return minf(local[0].x, minf(local[1].x, local[2].x)) <= x and maxf(local[0].x, maxf(local[1].x, local[2].x)) >= x


	## Use the cropped patch's UV range, then reuse the wall survey's conservative upper-floor
	## rule and reserve the shader's ground-floor name band, window/shop bays and portals.
	static func _blank(face: Face, local: PackedVector3Array, patch: Rect2) -> bool:
		if face.uv.is_empty() or face.style < -1.0:
			return false
		var style := PackedVector2Array([Vector2(face.style, 0), Vector2(face.style, 0), Vector2(face.style, 0)])
		if Survey.blank_triangle(face.uv, style, face.colour, 0, 1, 2):
			return true
		var uv := _uv_rect(face, local, patch)
		if _blank_uv(uv, style, face.colour):
			return true
		var typed := HouseTypes.typed_style(face.style)
		var row := HouseTypes.facade_row(typed)
		var grid := HouseTypes.facade_grid(typed)
		if face.style >= 2.0 or row.is_empty() or grid.z <= 0.0 \
				or minf(face.colour[0].a, minf(face.colour[1].a, face.colour[2].a)) < 0.98:
			return false
		if uv.end.y > grid.x and not _upper_blank(uv, row, grid, Entrances.axis_seed(typed)):
			return false
		if uv.position.y >= grid.x:
			return true
		uv.size.y = minf(uv.size.y, grid.x - uv.position.y)
		return _ground_blank(uv, row, grid, Entrances.axis_seed(typed))

	## Pane, frame and sill intervals repeat on each floor. Window bands that
	## span whole bays are kept wide. A stair axis has a separate pane.
	static func _upper_blank(uv: Rect2, row: Array, grid: Vector3, seed: float) -> bool:
		var half := lerpf(minf(float(row[4]), grid.z * 0.45), grid.z * 0.5, float(row[9]))
		var width := maxf(half + maxf(float(row[7]), 0.15), grid.z * 0.48 if float(row[11]) > 0.001 else 0.0)
		var begin := float(row[6]) - maxf(float(row[7]), 0.18)
		var end := float(row[6]) + float(row[5]) + maxf(float(row[7]), 0.10)
		for bay in range(floori(uv.position.x / grid.z) - 1, floori(uv.end.x / grid.z) + 2):
			var centre := (bay + 0.5) * grid.z
			for floor_index in range(maxi(0, floori((uv.position.y - grid.x) / grid.y) - 1),
					floori((uv.end.y - grid.x) / grid.y) + 1):
				var floor_y := grid.x + floor_index * grid.y
				if _opening(uv, centre, width, floor_y + begin, floor_y + end):
					return false
				if absf(float(row[15]) - 1.0) < 0.5 and Entrances.is_door(bay, seed, row) \
						and _opening(uv, centre, 0.38, floor_y + grid.y * 0.5 - 0.55, floor_y + grid.y * 0.5 + 0.55):
					return false
		return true


	static func _blank_uv(uv: Rect2, style: PackedVector2Array, colours: PackedColorArray) -> bool:
		var cropped := PackedVector2Array([uv.position, uv.end, Vector2(uv.position.x, uv.end.y)])
		return Survey.blank_triangle(cropped, style, colours, 0, 1, 2)


	static func _opening(uv: Rect2, centre: float, half: float, bottom: float, top: float) -> bool:
		return uv.position.x < centre + half and uv.end.x > centre - half \
				and uv.position.y < top and uv.end.y > bottom


	## Reserve the actual ground-floor bay classes from house_facade(). A near-threshold
	## decision also reserves its alternate opening to cover shader rounding.
	static func _ground_blank(uv: Rect2, row: Array, grid: Vector3, seed: float) -> bool:
		for bay in range(floori(uv.position.x / grid.z) - 1, floori(uv.end.x / grid.z) + 2):
			var centre := (bay + 0.5) * grid.z
			var door := Entrances.is_door(float(bay), seed, row)
			var postwar := absf(float(row[15]) - 1.0) < 0.5
			var run_n := 6.0 if postwar else 4.0
			var run := floorf(bay / run_n)
			var pick := Entrances._axis_pick(run, seed * 53.0) * run_n
			var door_edge := absf(pick - roundf(pick)) <= Entrances.EDGE * run_n \
					and absf(bay - run * run_n - pick) < 1.02
			if door or door_edge:
				var old := float(row[3]) > 0.5
				if _opening(uv, centre, 1.04 if old else 0.91, -INF, 3.06 if old else 2.66):
					return false
				if door:
					continue
			if Entrances._axis_pick(float(bay), seed * 77.0) <= float(row[8]) + Entrances.EDGE:
				if _opening(uv, centre, grid.z * 0.46 + 0.04, -INF, grid.x - 0.16):
					return false
			var half := lerpf(minf(float(row[4]), grid.z * 0.45), grid.z * 0.5, float(row[9]))
			var bottom := maxf(float(row[6]), 0.90) - 0.16
			var top := minf(float(row[6]) + float(row[5]), grid.x - 0.40) + 0.16
			if _opening(uv, centre, half + 0.16, bottom, top):
				return false
		return true


	static func _uv_rect(face: Face, local: PackedVector3Array, patch: Rect2) -> Rect2:
		var rect := Rect2(_uv(face, local, patch.position), Vector2.ZERO)
		for corner: Vector2 in [patch.end, Vector2(patch.position.x, patch.end.y), Vector2(patch.end.x, patch.position.y)]:
			rect = rect.expand(_uv(face, local, corner))
		return rect


	static func _face_top(local: PackedVector3Array, x: float) -> float:
		var top := -INF
		for i in 3:
			var a := local[i]
			var b := local[(i + 1) % 3]
			if x >= minf(a.x, b.x) and x <= maxf(a.x, b.x):
				if absf(b.x - a.x) < 0.0001:
					top = maxf(top, maxf(a.y, b.y))
				else:
					top = maxf(top, lerpf(a.y, b.y, (x - a.x) / (b.x - a.x)))
		return top

	## Clip the triangle to the wall's depth interval before testing its actual
	## projection. A long balcony's bounding box alone cannot cover a pier.
	static func _projection_hits(local: PackedVector3Array, patch: Rect2, depth: float) -> bool:
		var clipped := Survey._depth_clip(local, -0.060, 1.0)
		clipped = Survey._depth_clip(clipped, depth + 0.03, -1.0)
		var flat := PackedVector2Array()
		for v: Vector3 in clipped:
			flat.append(Vector2(v.x, v.y))
		if flat.size() < 2:
			return false
		var corners := PackedVector2Array([patch.position, Vector2(patch.end.x, patch.position.y),
			patch.end, Vector2(patch.position.x, patch.end.y)])
		for i in flat.size():
			if patch.has_point(flat[i]):
				return true
			for j in 4:
				if Geometry2D.segment_intersects_segment(flat[i], flat[(i + 1) % flat.size()],
						corners[j], corners[(j + 1) % 4]) != null:
					return true
		return flat.size() >= 3 and Geometry2D.is_point_in_polygon(patch.get_center(), flat)


	static func _has_eave(faces: Array, p: Vector2, n: Vector2, top: float) -> bool:
		for face: Face in faces:
			if face.normal.y <= 0.18:
				continue
			var local := face.planar(p, n)
			var rect := Survey.front_box(local[0], local[1], local[2], -0.55, 0.32)
			if rect.intersects(Rect2(-0.15, top - 0.08, 0.30, 0.30)):
				return true
		return false


	static func _box_covers(box: AABB, p: Vector2, n: Vector2, patch: Rect2, depth: float) -> bool:
		var lo := Vector3(INF, INF, INF)
		var hi := -lo
		for i in 8:
			var v := Survey.local(box.get_endpoint(i), p, n)
			lo = lo.min(v)
			hi = hi.max(v)
		return hi.z >= -0.060 and lo.z <= depth and Rect2(Vector2(lo.x, lo.y), Vector2(hi.x - lo.x, hi.y - lo.y)).intersects(patch)


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var output := ""
	var pipes_only := false
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			output = a.trim_prefix("--out=")
		elif a == "--pipes-only":
			pipes_only = true
	if output.is_empty() or output.is_absolute_path() or ".." in output.split("/"):
		push_error("find_kit_walls: use --out=build/kit_walls.json inside the checkout")
		quit(1)
		return
	var survey := Evidence.new()
	if not survey.open() or not survey.load_sectors():
		push_error("find_kit_walls: no readable rendered sectors for the corridor survey")
		quit(1)
		return
	print("find_kit_walls: loaded %d sectors and %d wall triangles" % [survey.loaded.size(), survey.seen.size()])
	var rows := survey.rows(pipes_only)
	var path := ProjectSettings.globalize_path("res://").path_join("..").path_join(output).simplify_path()
	var out := FileAccess.open(path, FileAccess.WRITE)
	if out == null:
		push_error("find_kit_walls: cannot open the output (create its folder first)")
		quit(1)
		return
	out.store_string(JSON.stringify(rows, "\t") + "\n")
	out.close()
	print("find_kit_walls: %d proved items in %d sectors (%d surveyed wall triangles)" % [rows.size(), survey.loaded.size(), survey.seen.size()])
	print("find_kit_walls rejected: ", survey.rejected)
	quit(0)
