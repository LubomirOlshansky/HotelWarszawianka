extends SceneTree
## Build only the sectors that meet surveyed rows. Verify the actual wall mesh triangles
## and their PackedScene round-trip, or the written sector scenes with --prebuilt. Two sectors, or every one with --all.
## godot --headless --path game --script res://tools/check_street_rows.gd --quit-after 1200 -- --nosave

const MapBuilder := preload("res://scripts/map_builder.gd")
const StreetRows := preload("res://scripts/street_rows.gd")
const GroundKit := preload("res://scripts/ground_kit.gd")
const Chunked := preload("res://scripts/chunked_surface.gd")
const INDEX := "res://map/index.json"
## Each sector takes 10 to 30 s to build, so a run looks at a few; `--all` looks at every one (after a bake).
const SAMPLE := 2
const EPS := 0.001
const PAVEMENT_TOL := 0.1
## The same fitted-wall fixture emitted 61,493 triangles at de7bdfba.
const CATALOGUE_TRIANGLE_LIMIT := 76866

var _problems: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_fixture()
	_catalogue()
	var source: Variant = JSON.parse_string(FileAccess.get_file_as_string(INDEX)) if FileAccess.file_exists(INDEX) else null
	if not source is Dictionary:
		for issue in _problems:
			print("FAIL: ", issue)
		print("check_street_rows: FAIL (sector check needs the split map)")
		quit(1)
		return
	var map := MapBuilder.new()
	root.add_child(map)
	map.setup_streamed(source, ShaderMaterial.new(), ShaderMaterial.new())
	var rows := map._street_rows as StreetRows
	if rows == null or rows.rows.is_empty():
		map.free()
		print("check_street_rows: FAIL (no surveyed rows)")
		quit(1)
		return
	var sectors: Dictionary[Vector2i, Array] = {}
	for row in rows.rows:
		var a := MapBuilder.sector_of(row.a.x, row.a.y)
		var b := MapBuilder.sector_of(row.b.x, row.b.y)
		for x in range(mini(a.x, b.x), maxi(a.x, b.x) + 1):
			for z in range(mini(a.y, b.y), maxi(a.y, b.y) + 1):
				sectors.get_or_add(Vector2i(x, z), [])
		(sectors.get_or_add(row.sector, []) as Array).append(row)
	var prebuilt := "--prebuilt" in OS.get_cmdline_user_args()
	var keys := sectors.keys()
	if not "--all" in OS.get_cmdline_user_args():
		keys = keys.filter(func(key: Vector2i) -> bool: return (sectors[key] as Array).size() >= 3)
		keys.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return [(sectors[a] as Array).size(), a] < [(sectors[b] as Array).size(), b])
		keys.resize(mini(SAMPLE, keys.size()))
	for key: Vector2i in keys:
		_sector(map, key, sectors[key], prebuilt)
	map.free()
	for issue in _problems:
		print("FAIL: ", issue)
	print("check_street_rows: %s (%d rows, %d sectors, %s)" % [
			"OK" if _problems.is_empty() else "FAIL", rows.rows.size(), keys.size(),
			"prebuilt scenes" if prebuilt else "PackedScene round-trip"])
	quit(0 if _problems.is_empty() else 1)


## A short drawn wall on an 8% slope scales the authored centres and widths together.
## Check facing, plane distance and overlap independently, then let a chain take precedence.
func _fixture() -> void:
	var registry := StreetRows.new()
	var row := StreetRows.Row.new()
	row.a = Vector2(2.0, 0.1)
	row.b = Vector2(12.0, 0.1)
	row.out = Vector2.DOWN
	row.spec = {"id": "fixture", "kit": "kamienica", "seed": 5, "units": [
			{"k": "door", "at": 2.0, "w": 1.4}, {"k": "gate", "at": 7.0, "w": 2.0, "arch": true}]}
	registry.rows = [row]
	registry.begin(Rect2(), [], [])
	registry.offer(Vector2(2, 0), Vector2.RIGHT, Vector2.UP, 10.0, 4.8, 0.0, "wrong facing")
	registry.offer(Vector2(2, 2), Vector2.RIGHT, Vector2.DOWN, 10.0, 4.8, 0.0, "wrong line")
	registry.offer(Vector2(2, 0), Vector2.RIGHT, Vector2.DOWN, 8.9, 4.8, 0.0, "too short")
	if row.host != null:
		_problems.append("fixture matched a wall across the street, facing away or too short")
	registry.offer(Vector2(2, 0), Vector2.RIGHT, Vector2.DOWN, 9.1, 4.8, 0.0, "short wall")
	if row.host == null:
		_problems.append("fixture could not fit a row to a wall 9% shorter")
		return
	var ground := func(x: float, _z: float) -> float: return x * 0.08
	var fit := registry._mesh(row, Vector2(2, 0), row.span.y - row.span.x, ground)
	_geometry(ground, "8% slope fixture", fit, 2)
	var spans := registry.replaced_spans(Vector2(12.0, -0.9), Vector2.LEFT, 12.0, Vector2.DOWN)
	if spans.size() != 1 or spans[0].distance_to(Vector2(0.9, 10.0)) > EPS:
		_problems.append("fixture did not clear old trim on a recessed wall with reversed axes")
	registry.begin(Rect2(), [{"a": [5.0, 0.0], "b": [7.0, 0.0]}], [])
	registry.offer(Vector2(2, 0), Vector2.RIGHT, Vector2.DOWN, 9.1, 4.8, 0.0, "chain wall")
	if row.host != null or row.status.is_empty():
		_problems.append("fixture dressed a wall owned by a chain")
	_seam_fixture(registry, row)


## Check the whole catalogue even on a checkout without the split map. Use a shorter
## host so spacing is tested in fitted metres, and give it two finishes and first-floor lines.
func _catalogue() -> void:
	var registry := StreetRows.new()
	registry.read()
	var total := 0
	for row in registry.rows:
		var id: String = row.spec.id
		var full := row.a.distance_to(row.b)
		var width := full * 0.91
		var host := StreetRows.Host.new()
		host.axis = Vector2.RIGHT
		host.out = Vector2.DOWN
		host.top = 4.2
		host.paints = [[0.0, width * 0.55, Color("#9c9284"), 0.0], [width * 0.55, width, Color("#606557"), 0.2]]
		row.host = host
		row.span = Vector2(0.0, width)
		var ground := func(x: float, _z: float) -> float: return 0.015 * x
		var fit := registry._mesh(row, Vector2.ZERO, width, ground)
		var vertices: PackedVector3Array = fit.arrays[Mesh.ARRAY_VERTEX]
		total += vertices.size() / 3
		_geometry(ground, id, fit, (row.spec.units as Array).size())
		_details(id, fit.records)
	if total > CATALOGUE_TRIANGLE_LIMIT:
		_problems.append("all-row triangle budget exceeded")
	print("street row catalogue: %d walls, %d fitted triangles (limit %d)" % [
			registry.rows.size(), total, CATALOGUE_TRIANGLE_LIMIT])



func _details(id: String, records: Array) -> void:
	var previous_end := -INF
	var previous_paint := Color.TRANSPARENT
	var previous_interior := Vector2i(-1, -1)
	for rec: Dictionary in records:
		if rec.kind == "shop" and not rec.has("board"):
			_problems.append("%s shop at %s has no board" % [id, rec.u])
		if rec.has("interior"):
			var interior: Vector2i = rec.interior
			if interior == previous_interior:
				_problems.append("%s repeats a window interior at %s" % [id, rec.u])
			previous_interior = interior
		if not rec.has("board"):
			continue
		var board: Dictionary = rec.board
		if board.u.x < rec.u.x or board.u.y > rec.u.y or board.u.x - previous_end < 0.5 - EPS:
			_problems.append("%s board extends past its bay or crowds its neighbour at %s" % [id, rec.u])
		if GroundKit._shop_contrast(GroundKit._shop_luminance(board.paint), GroundKit._shop_luminance(board.ink)) < 4.5 - EPS:
			_problems.append("%s board lettering has low contrast at %s" % [id, rec.u])
		if previous_paint.a > 0.0 and GroundKit._gf_paints_close(previous_paint, board.paint):
			_problems.append("%s repeats a board colour at %s" % [id, rec.u])
		previous_end = board.u.y
		previous_paint = board.paint


## This wall crosses a sector edge. Both builders can see it, but only the sector
## with the surveyed midpoint can append the whole row to its existing wall batch.
func _seam_fixture(registry: StreetRows, row: StreetRows.Row) -> void:
	row.a += Vector2(506, 0)
	row.b += Vector2(506, 0)
	row.sector = MapBuilder.sector_of((row.a.x + row.b.x) * 0.5, 0.0)
	var flat := func(_x: float, _z: float) -> float: return 0.0
	for x in [0, 1]:
		var key := Vector2i(x, 0)
		var walls := Chunked.new()
		walls.only = Rect2i(key * Chunked.PER_SECTOR, Vector2i.ONE * Chunked.PER_SECTOR)
		for v: Vector3 in [Vector3(508, 0, 0), Vector3(518, 4.8, 0), Vector3(508 if x == 0 else 518, 4.8 if x == 0 else 0.0, 0)]:
			walls.add_vertex(v)
		registry.begin(Rect2(), [], [])
		registry.offer(row.a, Vector2.RIGHT, Vector2.DOWN, 10.0, 4.8, 0.0, "fixture")
		var sector := Node3D.new()
		registry.emit(walls, flat, sector, true, key, {}, false)
		if (walls.vertex_count > 3) != (key == row.sector):
			_problems.append("the seam fixture put row triangles in the wrong sector")
		sector.free()


## Metadata describes placement. Count by finding the emitted triangles themselves in
## the indexed wall mesh. This also detects a second copy in either sector at a seam.
func _sector(map: MapBuilder, key: Vector2i, owned: Array, prebuilt: bool) -> void:
	map.street_row_audit = {&"enabled": true}
	var sector := map.build_sector(key, false, false)
	var records: Dictionary = sector.get_meta(&"street_rows", {})
	var expected := {}
	var by_row := {}
	for row: StreetRows.Row in owned:
		var id: String = row.spec.id
		if not records.has(id):
			_problems.append("%s has no drawn wall in %s" % [id, key])
			continue
		if not map.street_row_audit.has(id):
			if int(records[id][1]) != 0 or row.status.is_empty():
				_problems.append("%s is missing its mesh" % id)
			else:
				print("  %s reserved by %s" % [id, records[id][0]])
			continue
		var fit: Dictionary = map.street_row_audit[id]
		_geometry(map.terrain_height, id, fit, (row.spec.units as Array).size())
		_details(id, fit.records)
		var vertices: PackedVector3Array = fit.arrays[Mesh.ARRAY_VERTEX]
		var tris := {}
		for i in range(0, vertices.size(), 3):
			var tri := [vertices[i], vertices[i + 1], vertices[i + 2]]
			tris[tri] = int(tris.get(tri, 0)) + 1
			expected[tri] = int(expected.get(tri, 0)) + 1
		by_row[id] = tris
	for id: String in records:
		if not owned.any(func(row: StreetRows.Row) -> bool: return row.spec.id == id):
			_problems.append("%s drawn in a second sector %s" % [id, key])
	_entrances(map, key)
	var foreign := {}
	for id: String in map.street_row_audit.get(&"foreign", {}):
		var fit: Dictionary = map.street_row_audit[&"foreign"][id]
		var vertices: PackedVector3Array = fit.arrays[Mesh.ARRAY_VERTEX]
		for i in range(0, vertices.size(), 3):
			var tri := [vertices[i], vertices[i + 1], vertices[i + 2]]
			foreign[tri] = id
			expected[tri] = 0
	var runtime := _count(sector, map.building_material, expected)
	var packed: PackedScene
	if prebuilt:
		var path := "res://map/sectors/%s.scn" % MapBuilder.sector_name(key)
		if ResourceLoader.exists(path):
			packed = load(path)
	else:
		for node: Node in sector.find_children("*", "", true, false):
			node.owner = sector
		packed = PackedScene.new()
		if packed.pack(sector) != OK:
			_problems.append("%s could not be packed" % key)
	if packed == null:
		_problems.append("%s has no packed scene" % key)
		sector.free()
		return
	var copy := packed.instantiate()
	if copy == null:
		_problems.append("%s could not be instantiated" % key)
		sector.free()
		return
	var saved := _count(copy, map.building_material if not prebuilt else null, expected)
	for tri: Array in foreign:
		if runtime.has(tri) or saved.has(tri):
			_problems.append("%s found in a neighbouring wall mesh in %s" % [foreign[tri], key])
			break
	if copy.get_meta(&"street_rows", {}) != records:
		_problems.append("%s has different packed row metadata" % key)
	for id: String in by_row:
		var total := 0
		for tri: Array in by_row[id]:
			var drawn := int(runtime.get(tri, 0))
			if drawn != int(by_row[id][tri]) or int(saved.get(tri, 0)) != drawn:
				_problems.append("%s row triangle missing or repeated in a wall mesh" % id)
				break
			total += drawn
		if total == int(records[id][1]):
			print("  %s (%s): %d triangles" % [id, records[id][0], total])
	copy.free()
	sector.free()


func _count(sector: Node, material: Material, expected: Dictionary) -> Dictionary:
	var counted := {}
	for node: MeshInstance3D in sector.find_children("*", "MeshInstance3D", true, false):
		if material != null and node.material_override != material:
			continue
		var mesh := node.mesh as ArrayMesh
		if mesh == null:
			continue
		for s in mesh.get_surface_count():
			if mesh.surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES:
				continue
			var arrays := mesh.surface_get_arrays(s)
			var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var indices := PackedInt32Array() if arrays[Mesh.ARRAY_INDEX] == null else arrays[Mesh.ARRAY_INDEX] as PackedInt32Array
			for i in range(0, vertices.size() if indices.is_empty() else indices.size(), 3):
				var tri := [vertices[i], vertices[i + 1], vertices[i + 2]] if indices.is_empty() else [
						vertices[indices[i]], vertices[indices[i + 1]], vertices[indices[i + 2]]]
				if expected.has(tri):
					counted[tri] = int(counted.get(tri, 0)) + 1
	return counted


## Thresholds must meet their own pavement. The skirts reach between them down the
## slope, and the returns and openings must stay under the house's first floor.
func _geometry(ground: Callable, id: String, fit: Dictionary, units: int) -> void:
	var start: Vector2 = fit.start
	var axis: Vector2 = fit.axis
	var out: Vector2 = fit.out
	var top: float = fit.top
	var records: Array = fit.records
	if records.size() != units:
		_problems.append("%s drew %d of %d openings" % [id, records.size(), units])
	for rec: Dictionary in records:
		var point: Vector2 = start + axis * (rec.u.x + rec.u.y) * 0.5 + out * StreetRows.PROUD
		if absf(float(rec.threshold) - float(ground.call(point.x, point.y))) > EPS:
			_problems.append("%s has a displaced threshold" % id)
	var vertices: PackedVector3Array = fit.arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = fit.arrays[Mesh.ARRAY_NORMAL]
	var grounded := {}
	for i in range(0, vertices.size(), 3):
		var a := vertices[i]
		var b := vertices[i + 1]
		var c := vertices[i + 2]
		if not a.is_finite() or not b.is_finite() or not c.is_finite() or not normals[i].is_finite() \
				or (b - a).cross(c - a).length_squared() <= 1.0e-12:
			_problems.append("%s has a non-finite or degenerate triangle" % id)
			return
		for p: Vector3 in [a, b, c, (a + b + c) / 3.0]:
			var at := Vector2(p.x, p.z)
			var along := (at - start).dot(axis)
			var foot := start + axis * along + out * StreetRows.PROUD
			var g: float = ground.call(foot.x, foot.y)
			if absf(p.y - g) <= PAVEMENT_TOL:
				grounded[floori(along)] = true
			if p.y < g - PAVEMENT_TOL or p.y > top + EPS:
				_problems.append("%s leaves the pavement or top at %s (%.3f above pavement, top %.3f)" % [id, p, p.y - g, top])
				return
			if p.y <= g + StreetRows.BUMPER and (at - start).dot(out) > StreetRows.MAX_BUMPER_REACH + EPS:
				_problems.append("%s reaches into bumper space at %s" % [id, p])
				return
	for i in range(1, floori(fit.width) - 1):
		if not grounded.has(i):
			_problems.append("%s floats over the pavement at metre %d" % [id, i])
			return


## Check the retained generic door and awning triangles before batching; MultiMesh
## transform readback is unavailable with the headless renderer.
func _entrances(map: MapBuilder, sector: Vector2i) -> void:
	var rows: StreetRows = map._street_rows
	for batch: Array in map.street_row_audit.get(&"entrances", []):
		var vertices: Array = batch[1]
		for i in range(0, vertices.size(), 3):
			var p: Vector3 = (vertices[i] + vertices[i + 1] + vertices[i + 2]) / 3.0
			var at := Vector2(p.x, p.z)
			if rows.overlaps(at, at, batch[0], 1.15):
				_problems.append("%s retained a generic entrance at %s" % [sector, p])
				return
