extends SceneTree
## Hold the backing plane and the dimensions of every surveyed rectangle against the baked city.
## --fixtures runs without sectors. --data=FILE checks a finder's shard with the same invariants.

const Survey := preload("res://tools/blank_wall_survey.gd")
const Art := preload("res://scripts/blank_wall_murals.gd")
const Dress := preload("res://scripts/blank_walls.gd")
const Chunked := preload("res://scripts/chunked_surface.gd")
const EPS := 0.002

class CheckWall:
	var row: Array
	var point: Vector2
	var normal: Vector2
	var plains: Array[Rect2]
	var box: AABB
	var backing: Array[PackedVector2Array] = []
	var paint := Rect2()
	var paint_blocked := false

	func _init(record: Array) -> void:
		row = record
		point = Dress.point(row)
		normal = Dress.normal(row)
		plains = Dress.plains(row)
		for band: Array in Dress.finish(row).get("base", []):
			plains.append(Dress.plank(band))
		box = AABB(Survey.world(plains[0].position, 0.0, point, normal), Vector3.ZERO)
		for rect: Rect2 in plains:
			box = box.expand(Survey.world(rect.position, 0.0, point, normal))
			box = box.expand(Survey.world(rect.end, 0.0, point, normal))
		box = box.grow(Survey.BACKING + EPS)
		var info := Dress.finish(row)
		if info.has("paint"):
			paint = Dress.plank(info["paint"])
			box = box.expand(Survey.world(paint.position, 0.75, point, normal))
			box = box.expand(Survey.world(paint.end, 0.75, point, normal))



var _failures := 0
var _search := Survey.Grid.new()


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_fixtures()
	await _first_hit()
	var fixtures := false
	var path := Dress.DATA
	var excluded := PackedStringArray()
	for arg: String in OS.get_cmdline_user_args():
		if arg == "--fixtures":
			fixtures = true
		elif arg.begins_with("--data="):
			path = arg.trim_prefix("--data=")
		elif arg.begins_with("--exclude="):
			excluded = arg.trim_prefix("--exclude=").split(",", false)
	if not fixtures:
		_city(path, excluded)
	print("check_blank_walls: %s" % ("OK" if _failures == 0 else "%d failures" % _failures))
	quit(0 if _failures == 0 else 1)


func _fixtures() -> void:
	for kind: String in Dress.KINDS:
		for size: Vector2 in [Vector2(12.0, 11.0), Vector2(42.0, 17.0), Vector2(9.0, 54.0), Vector2(100.0, 5.0)]:
			for seed in 8:
				var row := [[510.0, -12.0], [0.6, 0.8], size.x, -1.0, size.y - 1.0,
						[-size.x * 0.5 + 0.1, -0.9, size.x * 0.5 - 0.1, size.y - 1.1],
						["9c887b", "aea093"], 7.0, kind, seed, [508.0, 2.0, 65.0], "%s %s seed %d fixture" % [kind, size, seed]]
				var wall := CheckWall.new(row)
				var arrays := Dress.mesh_arrays(row)
				_check_geometry(wall, arrays)
				if arrays != Dress.mesh_arrays(row):
					_fail(wall, "fixture geometry changes on repeat")

		var split := [[510.0, -12.0], [0.6, 0.8], 22.0, 0.0, 11.0,
				[[-10.9, 0.1, -3.1, 5.8], [1.1, 0.1, 10.9, 5.8], [-10.9, 6.1, 10.9, 10.9]],
				["b0a295", "c7bdaf"], 30, kind, 22, [508.0, 2.0, 65.0], "split fixture", true]
		_check_geometry(CheckWall.new(split), Dress.mesh_arrays(split))

	## Diagonal backing, a missing half, and a gap smaller than the finder's raster cell.
	var rect := Rect2(-2.0, -2.0, 4.0, 4.0)
	var a := Vector2(-2.0, -2.0)
	var b := Vector2(2.0, -2.0)
	var c := Vector2(2.0, 2.0)
	var d := Vector2(-2.0, 2.0)
	var backing: Array[PackedVector2Array] = [PackedVector2Array([a, b, c]), PackedVector2Array([a, c, d])]
	if not Survey.backed(rect, backing):
		_error("fixture: diagonal wall lost its backing")
	backing[1] = PackedVector2Array([a + Vector2.UP * 0.07, c + Vector2.UP * 0.07, d])
	if Survey.backed(rect, backing):
		_error("fixture: a thin hole counted as backing")
	if not Survey.support(Vector3(-2, -2, 0.06), Vector3(2, -2, 0.06), Vector3(2, 2, 0.06), Survey.BACKING).is_empty():
		_error("fixture: accepted a wall moved by more than 5 cm")
	var buffer := PackedFloat32Array([0.0, 0.0, -2.0, 24.0, 0.0, 1.0, 0.0, 6.0, 2.0, 0.0, 0.0, -15.0])
	var placed := Survey.instance_transform(buffer, 0)
	if placed * Vector3(1.0, 2.0, 3.0) != Vector3(18.0, 8.0, -13.0):
		_error("fixture: baked instance was read at the wrong position")
	_typed_blank_fixture()
	_finish_fixtures()
	_bays_fixture()
	_tiles()


## A light gable and hall should both have a visible row of dark openings across all three storeys.
func _bays_fixture() -> void:
	for kind: String in ["block", "hall"]:
		var row := [[510.0, -12.0], [0.6, 0.8], 60.0, 0.0, 12.0, [[-29.9, 0.10, 29.9, 11.9]],
				["eff0ec", "eff0ec"], 200, kind, 11, [508.0, 2.0, 65.0], "white long wall fixture", true,
				{"base": [[-29.96, 0.03, 29.96, 0.93]], "base_full": true}]
		var wall := CheckWall.new(row)
		var arrays := Dress.mesh_arrays(row)
		_check_geometry(wall, arrays)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var tints: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var bevel := false
		var n := Vector3(wall.normal.x, 0.0, wall.normal.y)
		for storey in 3:
			var y := 3.0 + storey * Dress.STOREY
			var columns: Array[float] = []
			for i in range(0, vertices.size(), 3):
				var p := Survey.local(vertices[i], wall.point, wall.normal)
				if p.y > y and p.y < y + 1.3 and p.z > Dress.TRIM_DEPTH and normals[i].dot(n) < 0.99:
					bevel = true
				if absf(p.y - y) < EPS and absf(p.z - Dress.STRIP_DEPTH) < EPS:
					columns.append(p.x)
					if tints[i].r > Color.html(row[Dress.COLOURS][0]).r * 0.91:
						_fail(wall, "window frame needs contrast on light plaster")
			columns.sort()
			var prior := -30.0
			for x: float in columns:
				if x - prior > 12.0 + EPS:
					_fail(wall, "opening rhythm leaves a gap wider than 12 m")
				prior = x
			if 30.0 - prior > 12.0 + EPS:
				_fail(wall, "opening rhythm leaves a gap at the far corner")
		if not bevel:
			_fail(wall, "window openings have no upper or side bevel")


## A material code alone cannot tell a windowed triangle from an otherwise
## identical triangle whose UVs only cover the pier or the plaster over a sill.
func _typed_blank_fixture() -> void:
	var code := HouseTypes.encode(1, 0.35)
	var grid := HouseTypes.facade_grid(code)
	var style := PackedVector2Array([Vector2(code, 16.0), Vector2(code, 16.0), Vector2(code, 16.0)])
	var colours := PackedColorArray([Color.WHITE, Color.WHITE, Color.WHITE])
	var uv := PackedVector2Array([Vector2(-0.06, grid.x + 0.05), Vector2(0.06, 10.0), Vector2(0.06, grid.x + 0.05)])
	if not Survey.blank_triangle(uv, style, colours, 0, 1, 2):
		_error("fixture: a typed pier has no windows")
	for i in uv.size():
		uv[i].x += grid.z * 0.5
	if Survey.blank_triangle(uv, style, colours, 0, 1, 2):
		_error("fixture: a typed window axis was marked blank")
	for i in style.size():
		style[i].x = 3.125
	if Survey.blank_triangle(uv, style, colours, 0, 1, 2):
		_error("fixture: the drawn courtyard window grid was marked blank")


func _finish_fixtures() -> void:
	for motif: String in Art.MOTIFS:
		var row := [[510.0, -12.0], [0.6, 0.8], 22.0, 0.0, 14.0, [[-10.4, 0.9, 10.4, 11.0]],
				["d6d3cc", "ece8e0"], 200, "block", 11, [508.0, 2.0, 65.0], "mural fixture", true,
				{"base": [[-10.96, 0.03, 10.96, 0.93]], "base_full": true, "motif": motif, "paint": [-8.0, 2.5, 8.0, 10.5]}]
		var wall := CheckWall.new(row)
		_check_geometry(wall, Dress.mesh_arrays(row))
		var shapes := Art.paint(motif, 11)
		for i in shapes.size():
			for j in i:
				if shapes[i][0] != shapes[j][0]:
					continue
				for intersection: PackedVector2Array in Geometry2D.intersect_polygons(shapes[i][2], shapes[j][2]):
					if absf(_area(intersection)) > 0.00005:
						_fail(wall, "%s has coplanar overlapping paint (%d and %d)" % [motif, i, j])


static func _area(poly: PackedVector2Array) -> float:
	var area := 0.0
	for k in range(1, poly.size() - 1):
		area += (poly[k] - poly[0]).cross(poly[k + 1] - poly[0])
	return area * 0.5


## Physics must report the nearer face index even when the query sees its reverse side.
func _first_hit() -> void:
	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(PackedVector3Array([Vector3(-2, -2, 0), Vector3(2, -2, 0), Vector3(0, 2, 0),
			Vector3(-2, -2, 1), Vector3(2, -2, 1), Vector3(0, 2, 1)]))
	var body := StaticBody3D.new()
	var child := CollisionShape3D.new()
	child.shape = shape
	body.add_child(child)
	root.add_child(body)
	await physics_frame
	await physics_frame
	var query := PhysicsRayQueryParameters3D.create(Vector3(0, 0, 2), Vector3(0, 0, -2))
	query.hit_back_faces = true
	var hit := root.world_3d.direct_space_state.intersect_ray(query)
	if hit.is_empty() or hit.face_index != 1:
		_error("fixture: front did not occlude the blank face behind it")
	body.free()


## Dressing may straddle a sector line, and may push a light block beyond LIGHT. Neither case
## may create a second mesh. Empty tiles must also stay empty.
func _tiles() -> void:
	var st := Chunked.new()
	var row := [[511.0, 511.0], [0.0, 1.0], 14.0, 0.0, 10.0,
			[-6.9, 0.1, 6.9, 9.9], ["9c887b", "aea093"], 7.0, "party", 3, [490.0, 520.0, 65.0], "fixture"]
	var arrays := Dress.mesh_arrays(row)
	var key := Vector2i(3, 3)
	st.only = Rect2i(0, 0, 4, 4)
	if st.add_overlay(key, arrays):
		_error("fixture: dressing created a tile by itself")
	var base: Array = arrays.duplicate()
	var count := Chunked.LIGHT * 3
	for slot: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2]:
		var expanded: Variant = arrays[slot].duplicate()
		expanded.resize(count / 2)
		base[slot] = expanded
	st.add_arrays(Vector2i(2, 3), base)
	st.add_arrays(key, base)
	if not st.add_overlay(key, arrays) or st.add_overlay(Vector2i(4, 3), arrays):
		_error("fixture: dressing escaped wall midpoint's sector")
	var meshes := st.meshes()
	if meshes.size() != 1 or meshes[0].surface_get_array_len(0) != count + (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size():
		_error("fixture: dressing changed the base tile's draw count")
	# A cover (Sawa's granite) goes before the ground it hides, or the phone shades those pixels twice.
	var ground := Chunked.new()
	var slab := Chunked.new()
	for part: Array in [[ground, 0.0], [slab, 0.1]]:
		for corner: Vector2 in [Vector2(1, 1), Vector2(9, 1), Vector2(1, 9)]:
			part[0].add_vertex(Vector3(corner.x, part[1], corner.y))
	ground.add_tile_covers(slab)
	var order: PackedVector3Array = ground.meshes()[0].surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	if order.size() != 6 or order[0].y < 0.05 or order[3].y > 0.05:
		_error("fixture: a cover is not drawn before the ground under it")


func _city(path: String, excluded: PackedStringArray) -> void:
	var data := Dress.read_data(path)
	var walls: Array[CheckWall] = []
	var used := {}
	var owners := PackedStringArray()
	var murals: Array[Vector2] = []
	var reviewed := {}
	for place: String in data["overrides"]:
		var edit: Dictionary = data["overrides"][place]
		if edit.has("mural"):
			reviewed[place] = edit["mural"]
	var files := Survey.files(excluded)
	var total := 0
	var counts := {"party": 0, "block": 0, "hall": 0}
	var triangles := counts.duplicate()
	for row: Variant in data["walls"]:
		if not _valid(row):
			_error("invalid row " + str(row))
			continue
		var wall := CheckWall.new(row)
		var key := "%.2f,%.2f" % [wall.point.x, wall.point.y]
		if used.has(key):
			_fail(wall, "duplicate place")
		used[key] = true
		var owner := Survey.sector_file(Survey.sector(wall.point))
		if owner not in files:
			_fail(wall, "no baked sector %s; re-run the finder after baking" % owner)
		elif owner not in owners:
			owners.append(owner)
		var motif: String = Dress.finish(row).get("motif", "")
		if path == Dress.DATA and motif != reviewed.get(key, ""):
			_fail(wall, "mural differs from the reviewed site; re-run the finish survey")
		if not motif.is_empty():
			for prior: Vector2 in murals:
				if prior.distance_to(wall.point) < 120.0 - EPS:
					_fail(wall, "murals less than 120 m apart")
			murals.append(wall.point)
		walls.append(wall)
		_search.insert(Survey.plan(wall.box), wall)
		var cost := _check_geometry(wall, Dress.mesh_arrays(row))
		total += cost
		var kind: String = row[Dress.KIND]
		counts[kind] += 1
		triangles[kind] += cost
	if walls.is_empty():
		_error("no city rows to check")
	if path == Dress.DATA and (murals.size() != reviewed.size() or murals.size() < 14 or murals.size() > 18):
		_error("expected 14–18 reviewed mural sites; re-run the finish survey")
	if total > Dress.CITY_BUDGET:
		_error("city triangle budget exceeded (%d > %d)" % [total, Dress.CITY_BUDGET])
	for file: String in Survey.neighbors(owners, files):
		if not Survey.read(file, _scan):
			_error("cannot read " + file)
	for wall: CheckWall in walls:
		if wall.paint_blocked:
			_fail(wall, "baked trim covers the mural; re-run the finish survey")
		for rect: Rect2 in wall.plains:
			if not Survey.backed(rect, wall.backing):
				_fail(wall, "backing wall missing within 5 cm; re-run the finder")
				break
	print("blank walls: %d walls %s, %d triangles %s, %d murals" % [walls.size(), counts, total, triangles, murals.size()])


static func _valid(row: Variant) -> bool:
	if not row is Array or row.size() < Dress.ACCESS or row.size() > Dress.ROW_SIZE or row[Dress.KIND] not in Dress.KINDS:
		return false
	if row.size() > Dress.ACCESS and not row[Dress.ACCESS] is bool:
		return false
	for slot: int in [Dress.PLACE, Dress.NORMAL, Dress.VIEW]:
		var size := 3 if slot == Dress.VIEW else 2
		if not row[slot] is Array or row[slot].size() != size:
			return false
		for value: Variant in row[slot]:
			if not _number(value):
				return false
	for slot: int in [Dress.SPAN, Dress.BOTTOM, Dress.TOP, Dress.EXPOSURE, Dress.SEED]:
		if not _number(row[slot]):
			return false
	var colours: Variant = row[Dress.COLOURS]
	if not colours is Array or colours.size() != 2 or not Color.html_is_valid(str(colours[0])) or not Color.html_is_valid(str(colours[1])):
		return false
	var raw: Variant = row[Dress.PLAIN]
	if not raw is Array or raw.is_empty():
		return false
	var patches: Array = raw if raw[0] is Array else [raw]
	if patches.size() > 3:
		return false
	for patch: Variant in patches:
		if not patch is Array or patch.size() != 4:
			return false
		for v: Variant in patch:
			if not _number(v):
				return false
	var rects := Dress.plains(row)
	var total := 0.0
	var half := float(row[Dress.SPAN]) * 0.5
	for i in rects.size():
		var rect := rects[i]
		if rect.size.x < 3.0 - EPS or rect.size.y < 3.0 - EPS or rect.position.x < -half - EPS or rect.end.x > half + EPS \
				or rect.position.y < float(row[Dress.BOTTOM]) - EPS or rect.end.y > float(row[Dress.TOP]) + EPS:
			return false
		for j in i:
			if rect.intersects(rects[j]):
				return false
		total += rect.get_area()
	if row.size() > Dress.FINISH and not row[Dress.FINISH] is Dictionary:
		return false
	var detail := Dress.finish(row)
	for base: Array in detail.get("base", []):
		var band := Dress.plank(base)
		var backed_span := band.position.x >= -half - EPS and band.end.x <= half + EPS
		var above_ground := band.position.y >= float(row[Dress.BOTTOM]) - EPS and band.end.y <= float(row[Dress.TOP]) + EPS
		if not backed_span or not above_ground or absf(band.size.y - Dress.PLINTH) > 0.021:
			return false
	if detail.get("base_full", false):
		var bases: Array = detail.get("base", [])
		if bases.size() != 1 or float(bases[0][0]) > -half + 0.06 or float(bases[0][2]) < half - 0.06:
			return false
	if detail.has("motif"):
		if detail["motif"] not in Art.MOTIFS or row[Dress.KIND] == "hall":
			return false
		var mural := Dress.plank(detail["paint"])
		if mural.position.y < float(row[Dress.BOTTOM]) + 2.5 - EPS or mural.end.y > float(row[Dress.TOP]) - 1.0 + EPS:
			return false
		var inside := false
		for rect: Rect2 in rects:
			inside = inside or rect.encloses(mural)
		if not inside:
			return false
	var n: Array = row[Dress.NORMAL]
	return absf(Vector2(n[0], n[1]).length() - 1.0) < EPS and total >= 40.0 - EPS and total <= 1200.0 + EPS \
			and float(row[Dress.EXPOSURE]) >= 3.0



static func _number(value: Variant) -> bool:
	return (value is float or value is int) and is_finite(float(value))


func _check_geometry(wall: CheckWall, arrays: Array) -> int:
	var pos: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var nrm: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var count := pos.size() / 3
	if count < 2 or count > Dress.budget(wall.row):
		_fail(wall, "dressing triangle count %d outside budget %d" % [count, Dress.budget(wall.row)])
	var n := Vector3(wall.normal.x, 0.0, wall.normal.y)
	var info := Dress.finish(wall.row)
	var painted := Dress.plank(info["paint"]) if info.has("motif") else Rect2()
	var backdrop := PackedVector2Array([painted.position, Vector2(painted.end.x, painted.position.y),
			painted.end, Vector2(painted.position.x, painted.end.y)])
	var art_count := 0
	var plinths: Array[PackedVector2Array] = []
	var bands: Array = info.get("base", [])
	for i in range(0, pos.size(), 3):
		var face := (pos[i + 2] - pos[i]).cross(pos[i + 1] - pos[i])
		if face.length_squared() < 0.00000001 or face.dot(n) <= 0.0:
			_fail(wall, "degenerate or inward-facing triangle")
			break
		if not bands.is_empty():
			var points := PackedVector2Array()
			var planar := true
			for k in range(i, i + 3):
				var p := Survey.local(pos[k], wall.point, wall.normal)
				planar = planar and absf(p.z - Dress.STRIP_DEPTH) < 0.0008
				points.append(Vector2(p.x, p.y))
			if planar:
				plinths.append(points)
		if painted.has_area():
			var poly := PackedVector2Array()
			var depth := PackedFloat32Array()
			for k in range(i, i + 3):
				var p := Survey.local(pos[k], wall.point, wall.normal)
				poly.append(Vector2(p.x, p.y))
				depth.append(p.z)
			var overlap := false
			for intersection: PackedVector2Array in Geometry2D.intersect_polygons(poly, backdrop):
				overlap = overlap or absf(_area(intersection)) > 0.002
			if overlap:
				var art := false
				for level: float in Art.DEPTH:
					art = art or (absf(depth[0] - level) < 0.0008 and absf(depth[1] - level) < 0.0008 and absf(depth[2] - level) < 0.0008)
				if not art or not painted.grow(EPS).has_point(poly[0]) or not painted.grow(EPS).has_point(poly[1]) \
						or not painted.grow(EPS).has_point(poly[2]):
					_fail(wall, "window or trim overlaps the mural, or paint leaves its patch")
				art_count += 1
		var inside := false
		for rect: Rect2 in wall.plains:
			# Plinths and gates reach a little under the falling pavement.
			var bounds := rect.grow(EPS).grow_side(SIDE_TOP, Dress.FOOT)
			var fits := true
			for k in range(i, i + 3):
				var p := Survey.local(pos[k], wall.point, wall.normal)
				fits = fits and bounds.has_point(Vector2(p.x, p.y)) and p.z >= 0.02 - EPS and p.z <= Dress.RELIEF_DEPTH + EPS
				if nrm[k].dot(face.normalized()) < 0.999:
					_fail(wall, "normal disagrees with face")
					return count
			inside = inside or fits
		if not inside:
			_fail(wall, "dressing outside its plain rectangles or depth range")
			return count
	for band: Array in bands:
		if not Survey.backed(Dress.plank(band).grow(-EPS), plinths):
			_fail(wall, "drawn plinth falls short of its backed run")
			break
	if painted.has_area() and (art_count < 40 or art_count > 140):
		_fail(wall, "mural has %d triangles outside its 40–140 budget" % art_count)
	return count


func _scan(mesh: Mesh, surface: int, world: Transform3D, box: AABB, buildings: bool) -> void:
	if not buildings:
		return
	var near: Array[CheckWall] = []
	for wall: CheckWall in _search.query(Survey.plan(box)):
		if box.intersects(wall.box):
			near.append(wall)
	if near.is_empty():
		return
	var arrays := mesh.surface_get_arrays(surface)
	var pos: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var style: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV2]
	var nrm: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	if uv.is_empty() or style.is_empty() or nrm.is_empty() or colours.is_empty():
		return
	var ix: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	var indexed := not ix.is_empty()
	var up := world.basis.inverse() * Vector3.UP
	for i in range(0, ix.size() if indexed else pos.size(), 3):
		var k := ix[i] if indexed else i
		if absf(nrm[k].dot(up)) > 0.04 or Survey.is_dress(uv[k], style[k]):
			continue
		var next := ix[i + 1] if indexed else i + 1
		var last := ix[i + 2] if indexed else i + 2
		var plain := Survey.blank_triangle(uv, style, colours, k, next, last)
		var a := world * pos[k]
		var b := world * pos[ix[i + 1] if indexed else i + 1]
		var c := world * pos[ix[i + 2] if indexed else i + 2]
		var tri := Survey.triangle_box(a, b, c)
		for wall: CheckWall in near:
			if not tri.grow(Survey.EPS).intersects(wall.box):
				continue
			var pa := Survey.local(a, wall.point, wall.normal)
			var pb := Survey.local(b, wall.point, wall.normal)
			var pc := Survey.local(c, wall.point, wall.normal)
			if not plain:
				var faces_wall := absf((pb - pa).cross(pc - pa).normalized().z) > 0.60
				if wall.paint.has_area() and not wall.paint_blocked and faces_wall:
					var cover := Survey.front_box(pa, pb, pc, 0.01, 0.75)
					wall.paint_blocked = cover.get_area() > 0.025 and cover.grow(0.18).intersects(wall.paint)
				continue
			var projection := Survey.support(pa, pb, pc, Survey.BACKING)
			if not projection.is_empty():
				wall.backing.append(projection)


func _fail(wall: CheckWall, problem: String) -> void:
	_error("%s (%.2f, %.2f) %s" % [wall.row[Dress.LABEL], wall.point.x, wall.point.y, problem])


func _error(problem: String) -> void:
	_failures += 1
	printerr("blank walls: " + problem)
