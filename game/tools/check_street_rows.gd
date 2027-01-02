extends SceneTree
## Build only the sectors that meet surveyed rows. Verify the actual wall mesh triangles
## and their PackedScene round-trip, or the written sector scenes with --prebuilt.
## Sample busy sectors and both sides of one real crossing, or check every sector with --all.
## godot --headless --path game --script res://tools/check_street_rows.gd --quit-after 1200 -- --nosave
## `--in-memory` runs the fixtures and fitted catalogue without a split map.

const MapBuilder := preload("res://scripts/map_builder.gd")
const StreetRows := preload("res://scripts/street_rows.gd")
const GroundKit := preload("res://scripts/ground_kit.gd")
const Chunked := preload("res://scripts/chunked_surface.gd")
const Storefronts := preload("res://scripts/storefronts.gd")
const StreetRowMeta := preload("res://scripts/street_row_meta.gd")
const Fakes := preload("res://tools/fakes.gd")
const INDEX := "res://map/index.json"
## Rows whose house leaves less than a door's height under its first-floor line where the ground is highest
## (street_rows.gd `_mesh`): the house keeps its ordinary ground floor there. Looked at on 2027-01-02.
const TOO_LOW: Array[String] = ["zelazna_14", "zelazna_16", "kopernika_12"]
## Each sector takes 10 to 30 s to build, so a run looks at a few; `--all` looks at every one (after a bake).
const SAMPLE := 2
const EPS := 0.001
const PAVEMENT_TOL := 0.1
## The same fitted-wall fixture emitted 61,493 triangles at de7bdfba.
const CATALOGUE_TRIANGLE_LIMIT := 76866

var _problems: Array[String] = []
var _dropped := 0
var _bare_drops := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_fixture()
	_catalogue()
	if "--in-memory" in OS.get_cmdline_user_args():
		for issue in _problems:
			print("FAIL: ", issue)
		print("check_street_rows: %s (fixtures and fitted catalogue)" % ["OK" if _problems.is_empty() else "FAIL"])
		quit(0 if _problems.is_empty() else 1)
		return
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
	var crossing: Array[Vector2i] = []
	var crossing_id := ""
	# Choose a crossing the survey actually owns. Grzybowska 11, for example,
	# crosses the seam on paper but a fitted chain owns its frontage.
	rows.begin(Rect2(), map._chain_stores, map._marks.sites)
	for row in rows.rows:
		var a := MapBuilder.sector_of(row.a.x, row.a.y)
		var b := MapBuilder.sector_of(row.b.x, row.b.y)
		if crossing_id.is_empty() and a != b and row.status.is_empty():
			crossing.assign([a, b])
			crossing_id = row.spec.id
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
		for key in crossing:
			if not keys.has(key):
				keys.append(key)
	if crossing.is_empty():
		_problems.append("the survey has no unreserved row crossing a sector seam")
	else:
		print("survey crossing %s: %s and %s" % [crossing_id, crossing[0], crossing[1]])
	for key: Vector2i in keys:
		_sector(map, key, sectors[key], prebuilt, crossing_id if key in crossing else "")
	map.free()
	for issue in _problems:
		print("FAIL: ", issue)
	print("ordinary shops left out for a row: %d, %d with more than 1 m of bare frontage" % [_dropped, _bare_drops])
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
	_shop_fixture(registry)
	registry.begin(Rect2(), [{"a": [5.0, 0.0], "b": [7.0, 0.0]}], [])
	registry.offer(Vector2(2, 0), Vector2.RIGHT, Vector2.DOWN, 9.1, 4.8, 0.0, "chain wall")
	if row.host != null or row.status.is_empty():
		_problems.append("fixture dressed a wall owned by a chain")
	var paints := [[0.0, 2.4, Color.WHITE, 0.0], [2.4, 12.0, Color.WHITE, 0.55]]
	if StreetRows._rise(paints, Vector2(2.0, 12.0)) != 0.0:
		_problems.append("a row over 0.4 m of a lower section exceeds its first-floor line")
	_seam_fixture(registry, row)


## On the fitted fixture wall, a blade straddles metre 2 while its own piers
## are clear. A second opening crosses metre 2 and has 2 m left to paint.
func _shop_fixture(registry: StreetRows) -> void:
	var map := MapBuilder.new()
	map._street_rows = registry
	map._shop_dress = preload("res://scripts/ordinary_shop_dress.gd")
	map.street_row_audit = {&"enabled": true}
	var front := MapBuilder.FacadeFront.new()
	var shop := {"mid": Vector2(1.0, 0.0), "dir": Vector2.RIGHT, "normal": Vector2.DOWN,
			"piers": Vector2(-1.0, 1.0), "front": front, "section": null, "wall_at": 1.0,
			"storey": 3.4, "level": 0.0, "plaster": Color.WHEAT}
	var cut := shop.duplicate()
	cut.mid = Vector2(2.0, 0.0)
	cut.piers = Vector2(-2.0, 2.0)
	cut.wall_at = 2.0
	map._sign_lines.assign([shop, cut])
	var walls := Chunked.new()
	for p: Vector3 in [Vector3.ZERO, Vector3.UP * 5.0, Vector3.RIGHT * 12.0]:
		walls.add_vertex(p)
	map._resolve_row_shops(walls, Rect2i())
	if map._sign_lines != [shop] or not map._row_blocks_blade(shop, Vector2(1.0, 3.0)):
		_problems.append("fixture dropped an opening whose blade alone overlaps the row")
	if map.street_row_audit.get(&"dropped", []).size() != 1:
		_problems.append("fixture kept an opening crossing the row")
	_ordinary_shops(map, Vector2i.ZERO)
	_dropped = 0
	_bare_drops = 0
	map.free()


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
		_survey_details(row, fit)
	_venue_fixture(registry)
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


## Both builders see this wall. Its shorter fit moves the centre across the seam.
func _seam_fixture(registry: StreetRows, row: StreetRows.Row) -> void:
	row.a = Vector2(500.0, 0.1)
	row.b = Vector2(524.2, 0.1)
	row.sector = MapBuilder.sector_of((row.a.x + row.b.x) * 0.5, 0.0)
	var flat := func(_x: float, _z: float) -> float: return 0.0
	for x in [0, 1]:
		var key := Vector2i(x, 0)
		var walls := Chunked.new()
		walls.only = Rect2i(key * Chunked.PER_SECTOR, Vector2i.ONE * Chunked.PER_SECTOR)
		for v: Vector3 in [Vector3(500, 0, 0), Vector3(523.7, 4.8, 0), Vector3(500 if x == 0 else 523.7, 4.8 if x == 0 else 0.0, 0)]:
			walls.add_vertex(v)
		registry.begin(Rect2(), [], [])
		registry.offer(Vector2(500, 0), Vector2.RIGHT, Vector2.DOWN, 23.7, 4.8, 0.0, "fixture")
		var sector := Node3D.new()
		registry.emit(walls, flat, sector, true, key, {}, false)
		if (walls.vertex_count > 3) != (key == row.sector):
			_problems.append("the seam fixture put row triangles in the wrong sector")
		sector.free()


## These finishes should survive the fit, down to the material and pigment on the assembled bay.
func _survey_details(row: StreetRows.Row, fit: Dictionary) -> void:
	var records: Array = fit.records
	var units: Array = row.spec.units
	if records.size() != units.size():
		return
	var pos: PackedVector3Array = fit.arrays[Mesh.ARRAY_VERTEX]
	var codes: PackedVector2Array = fit.arrays[Mesh.ARRAY_TEX_UV2]
	var colours: PackedColorArray = fit.arrays[Mesh.ARRAY_COLOR]
	for i in records.size():
		var unit: Dictionary = units[i]
		var rec: Dictionary = records[i]
		var closed: Variant = unit.get("closed", false)
		if row.spec.id == "wilcza_14" or (row.spec.id == "emilii_01" and unit.get("trade") == "spozywczy"):
			if row.spec.id == "emilii_01":
				if rec.has("board") or rec.get("interior", Vector2i.ZERO).x != 1:
					_problems.append("emilii_01 must keep the grocer's display without a second name")
			else:
				var canopy := false
				for v in pos.size():
					var p := pos[v]
					if p.x >= rec.u.x - EPS and p.x <= rec.u.y + EPS and p.z > StreetRows.PROUD + 0.5:
						canopy = true
						break
				if not canopy:
					_problems.append("wilcza_14 is missing the surveyed awning at %s" % rec.u)
		if rec.kind not in ["shop", "window"] or (not closed and not unit.get("dark", false)):
			continue
		var finish := Color(closed) if closed is String else Color("#1c191e")
		var mode := GroundKit.M_STONE if closed else GroundKit.GF_DARK
		var present := false
		for v in pos.size():
			var p := pos[v]
			if p.x >= rec.u.x - EPS and p.x <= rec.u.y + EPS and p.y >= rec.sill - EPS and p.y <= rec.head + EPS:
				if colours[v].is_equal_approx(finish) and is_equal_approx(codes[v].x, mode):
					present = true
					break
		if not present:
			_problems.append("%s lost the dark or shuttered finish at %s" % [row.spec.id, rec.u])


## The runtime actor uses the fascia position that survives packing the fitted row.
func _venue_fixture(registry: StreetRows) -> void:
	for row in registry.rows:
		if row.spec.id != "wilcza_34":
			continue
		var axis := row.a.direction_to(row.b)
		var start := row.a - row.out * 0.25
		var width := row.a.distance_to(row.b) * 0.94
		registry.begin(Rect2(), [], [])
		registry.offer(start, axis, row.out, width, 4.2, 0.0, "fixture")
		var walls := Chunked.new()
		for v: Vector3 in [Vector3(start.x, 0, start.y), Vector3(start.x, 4.2, start.y),
				Vector3(start.x + axis.x * width, 0, start.y + axis.y * width)]:
			walls.add_vertex(v)
		var sector := Node3D.new()
		var flat := func(_x: float, _z: float) -> float: return 0.0
		registry.emit(walls, flat, sector, true, row.sector, {}, false)
		var packed := PackedScene.new()
		packed.pack(sector)
		sector.free()
		var copy := packed.instantiate()
		var signs: Dictionary = copy.get_meta(StreetRowMeta.VENUE_SIGNS, {})
		if copy.has_meta(&"street_rows"):
			_problems.append("a sector packed without row audit has audit counts")
		copy.free()
		if not signs.has("shisha_chmurka"):
			_problems.append("wilcza_34 lost the fitted CHMURKA sign position")
			return
		var sign: Transform3D = signs.shisha_chmurka
		var storefronts := Storefronts.new()
		storefronts.map = Fakes.FlatMap.new()
		storefronts.venues = [{"id": "shisha_chmurka", "facade_sign": {}, "lines": ["CHMURKA"], "up": 2.8}]
		storefronts._place_venue(0, null, sign)
		var neon: Transform3D = storefronts.venues[0].xfs[0]
		storefronts.map.free()
		storefronts.free()
		var depth := (Vector2(neon.origin.x, neon.origin.z) - start).dot(row.out)
		var in_fascia := (is_equal_approx(neon.origin.y, sign.origin.y)
				and neon.basis.x.length() <= sign.basis.x.length() + EPS
				and neon.basis.y.length() <= sign.basis.y.length() + EPS)
		if depth <= StreetRows.PROUD or depth > StreetRows.PROUD + 0.1 or not in_fascia:
			_problems.append("CHMURKA does not fit in front of the row's fascia")
		return


## Metadata describes placement. Count by finding the emitted triangles themselves in
## the indexed wall mesh. This also detects a second copy in either sector at a seam.
func _sector(map: MapBuilder, key: Vector2i, owned: Array, prebuilt: bool, crossing: String) -> void:
	map.street_row_audit = {&"enabled": true}
	var sector := map.build_sector(key, false, false)
	var records: Dictionary = sector.get_meta(&"street_rows", {})
	var expected := {}
	var by_row := {}
	for row: StreetRows.Row in owned:
		var id: String = row.spec.id
		if id in TOO_LOW:
			if records.has(id):
				_problems.append("%s stands now: take it off TOO_LOW" % id)
			continue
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
	var blank_faces := _ordinary_shops(map, key)
	expected.merge(blank_faces)
	var foreign := {}
	for id: String in map.street_row_audit.get(&"foreign", {}):
		var fit: Dictionary = map.street_row_audit[&"foreign"][id]
		var vertices: PackedVector3Array = fit.arrays[Mesh.ARRAY_VERTEX]
		for i in range(0, vertices.size(), 3):
			var tri := [vertices[i], vertices[i + 1], vertices[i + 2]]
			foreign[tri] = id
			expected[tri] = 0
	if not crossing.is_empty() and not by_row.has(crossing) and crossing not in foreign.values():
		_problems.append("%s was not fitted in crossing sector %s" % [crossing, key])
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
	if prebuilt and copy.has_meta(&"street_rows"):
		_problems.append("%s stores audit-only counts in a baked sector" % key)
	if copy.get_meta(StreetRowMeta.VENUE_SIGNS, {}) != sector.get_meta(StreetRowMeta.VENUE_SIGNS, {}):
		_problems.append("%s has different packed venue sign transforms" % key)
	for tri: Array in blank_faces:
		if runtime.get(tri, 0) != 1 or saved.get(tri, 0) != 1:
			_problems.append("%s lacks a plain wall beside a surveyed row" % key)
			break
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


## Retained openings and drawn blades must each clear the rows. A partial drop
## must cover its bare stretch with opaque wall triangles up to the first floor.
func _ordinary_shops(map: MapBuilder, sector: Vector2i) -> Dictionary:
	var rows := map._street_rows as StreetRows
	var blade_half: float = map._shop_dress.BLADE_WIDTH * 0.5
	for shop: Dictionary in map.street_row_audit.get(&"shops", []):
		var mid: Vector2 = shop.mid
		var dir: Vector2 = shop.dir
		var piers: Vector2 = shop.piers
		var start := mid + dir * piers.x
		var length := piers.y - piers.x
		if not rows.replaced_spans(start, dir, length, shop.normal).is_empty():
			_problems.append("%s retained an ordinary shop overlapping a street row at %s" % [sector, mid])
		if shop.has("drawn_blade"):
			var blade := mid + dir * (float(shop.drawn_blade) - blade_half)
			if not rows.replaced_spans(blade, dir, blade_half * 2.0, shop.normal).is_empty():
				_problems.append("%s retained a blade overlapping a street row at %s" % [sector, mid])
	var faces := {}
	for shop: Dictionary in map.street_row_audit.get(&"dropped", []):
		_dropped += 1
		var mid: Vector2 = shop.mid
		var dir: Vector2 = shop.dir
		var piers: Vector2 = shop.piers
		var start := mid + dir * piers.x
		var width := piers.y - piers.x
		var covered := rows.replaced_spans(start, dir, width, shop.normal)
		if covered.is_empty():
			_problems.append("%s dropped a row-clear ordinary opening at %s" % [sector, mid])
		covered.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
		covered.append(Vector2(width, width))
		var gaps: Array[Vector2] = []
		var bare := 0.0
		var at := 0.0
		for span in covered:
			if span.x - at > EPS:
				gaps.append(Vector2(at, span.x))
				bare += span.x - at
			at = maxf(at, span.y)
		if bare > 1.0:
			_bare_drops += 1
			var high: float = map._shop_dress.wall_height(shop, shop.storey)
			var low: float = shop.level
			var arrays: Array = shop.get("blank_wall", [])
			var vertices := PackedVector3Array() if arrays.is_empty() else arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array
			var panels: Array[PackedVector2Array] = []
			for i in range(0, vertices.size(), 3):
				if arrays[Mesh.ARRAY_TEX_UV2][i].x != MapBuilder.Landmarks.M_STONE:
					continue
				var tri := [vertices[i], vertices[i + 1], vertices[i + 2]]
				var projected := PackedVector2Array()
				for p: Vector3 in tri:
					projected.append(Vector2((Vector2(p.x, p.z) - start).dot(dir), p.y))
				panels.append(projected)
				faces[tri] = 1
			for gap in gaps:
				if not _blank_panel_covers(gap, low, high, panels):
					_problems.append("%s left a cut painted opening at %s across %.1f bare metres" % [sector, mid, bare])
					break
	return faces


func _blank_panel_covers(gap: Vector2, low: float, high: float, panels: Array[PackedVector2Array]) -> bool:
	var cols := maxi(1, ceili((gap.y - gap.x) / 0.25))
	for i in cols:
		var x := lerpf(gap.x, gap.y, (i + 0.5) / cols)
		for y: float in [low, lerpf(low, high, 0.25), lerpf(low, high, 0.75), high - EPS]:
			if not panels.any(func(tri: PackedVector2Array) -> bool: return Geometry2D.is_point_in_polygon(Vector2(x, y), tri)):
				return false
	return true
