extends SceneTree
## Builds actual kit geometry and tests the shared Places path with the override both ways.
## python3 -I's map pass tests the same emitted footprints against the placement evidence.
## godot --headless --path game --script res://tools/check_street_kit.gd --quit-after 3600 -- --nosave

const Kit := preload("res://scripts/street_kit.gd")
const Details := preload("res://scripts/street_details.gd")
const Finder := preload("res://tools/find_kit_walls.gd")
const Places := preload("res://scripts/places.gd")
const Tiers := preload("res://scripts/tiers.gd")
const Models := preload("res://scripts/models.gd")
const Fakes := preload("res://tools/fakes.gd")
const Map := preload("res://scripts/map_builder.gd")
const RoadPosts := preload("res://scripts/road_posts.gd")
const KINDS := ["sign", "locker", "bike", "cafe", "post", "pipe", "ac", "number"]
const MAX_TOTAL := 30000
const MAX_CELL := 5000
const MAX_BYTES := 2000000
## Free air between a piece on the pavement and a trunk or a post, over the trunk's own girth.
const POST_AIR := 0.2

var _errors := 0


func _initialize() -> void:
	_run.call_deferred()


func _need(ok: bool, reason: String) -> void:
	if not ok:
		_errors += 1
		print("FAIL: ", reason)


static func _number(value: Variant) -> bool:
	return (value is float or value is int) and is_finite(float(value))


static func _schema(row: Variant) -> bool:
	if not row is Array or row.size() < 5 or row[0] not in KINDS \
			or not _number(row[1]) or not _number(row[2]) or not _number(row[3]):
		return false
	var kind: String = row[0]
	var wall := kind in Finder.WALL_KINDS
	if row.size() != (6 if wall else 5) or (wall and not _number(row[5])):
		return false
	var arg: Variant = row[4]
	match kind:
		"sign":
			if not arg is Array or arg.is_empty() or arg.size() > 4:
				return false
			for plate: Variant in arg:
				if not plate is Array or plate.size() != 2 or plate[0] not in Kit.SIGN_CODES or not _number(plate[1]) or absf(plate[1]) > PI + 0.001:
					return false
			return true
		"bike":
			return _number(arg) and float(arg) == floorf(arg) and int(arg) in range(Kit.BIKE_PAINTS.size())
		"cafe":
			return arg in ["open", "closed"]
		"pipe":
			return arg is Array and arg.size() == 2 and _number(arg[0]) and float(arg[0]) >= 2.5 and float(arg[0]) <= Finder.MAX_PIPE and arg[1] is bool
		"number":
			return arg is String and RegEx.create_from_string("^\\d+[A-Z]?$").search(arg) != null
		"post":
			return arg == ""
	return arg is String


static func _budget(tris: int, peak: int, bytes: int) -> String:
	if tris > MAX_TOTAL:
		return "total triangles"
	if peak > MAX_CELL:
		return "cell triangles"
	if bytes >= MAX_BYTES:
		return "mesh bytes"
	return ""


static func _piece_budget(kind: String, arg: Variant, tris: int) -> bool:
	return (kind != "bike" or tris <= 70) and (kind != "sign" or arg.size() != 1 or tris <= 60)


static func _tool() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


static func _bytes(mesh: ArrayMesh) -> int:
	var used := 0
	for surface: Dictionary in mesh.get("_surfaces"):
		for key: String in ["vertex_data", "attribute_data", "skin_data", "index_data"]:
			used += (surface.get(key, PackedByteArray()) as PackedByteArray).size()
	return used


static func _broken_placement_rows() -> Array:
	return [
		["sign", -1000, 0, 0, [["D-6", NAN]]],
		["bike", -1000, 0, 0, 4],
		["cafe", -1000, 0, 0, "broken"],
		["pipe", -1000, 0, 0, [Finder.MAX_PIPE + 0.1, false], 2.0],
		["ac", -1000, 0, 0, ""],
		["number", -1000, 0, 0, "X41", 2.6],
		["post", -1000, 0, 0, "platform"],
		["locker", -1000, 0, 0, {}, 1.2],
	]


func _selftest() -> void:
	var broken := _broken_placement_rows()
	for row: Array in broken:
		_need(not _schema(row), "schema accepted broken %s row" % row[0])
	_need(_budget(MAX_TOTAL + 1, 1, 1) == "total triangles", "total triangle guard")
	_need(_budget(1, MAX_CELL + 1, 1) == "cell triangles", "cell triangle guard")
	_need(_budget(1, 1, MAX_BYTES) == "mesh bytes", "mesh memory guard")
	var sign_arg := [["D-6", 0.0]]
	_need(not _piece_budget("sign", sign_arg, 61) and not _piece_budget("bike", 0, 71), "individual triangle guards")
	for code: String in Kit.SIGN_CODES:
		var st := _tool()
		Kit.add_item(st, "sign", Transform3D.IDENTITY, [[code, 0.0]])
		var arrays := st.commit_to_arrays()
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var lo := INF
		var hi := -INF
		var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		for i in vertices.size():
			# The plate and pole have distinct colours. Only the plate has a vertex at Z = 0.
			if colours[i] != Kit.STEEL or absf(vertices[i].z) < 0.001:
				lo = minf(lo, vertices[i].y)
				hi = maxf(hi, vertices[i].y)
		_need(Models.arrays_triangles(arrays) in range(1, 61) and absf(lo - 2.2) < 0.002
				and hi - lo >= 0.6 and hi - lo <= 0.7, "%s pole budget and lowest plate" % code)
	var turned := ["bike", -1000.0, 0.0, PI * 0.5, 0]  # its length lies along x
	_need(_post_gap(turned, [-0.24, -0.89, 0.24, 0.89], Vector2(-999.2, 0.0)) < 0.001
			and absf(_post_gap(turned, [-0.24, -0.89, 0.24, 0.89], Vector2(-1000.0, 0.8)) - 0.56) < 0.001, "post gap of a turned piece")
	_need(Finder.Evidence.read_rules(), "shared exclusion table")
	_wall_fixture()
	for spot: Vector2 in [Vector2(-930, 200), Vector2(-1094.3, -350.9),
			Vector2(-1148, 542), Vector2(-1079, 518), Vector2(-398, 747)]:
		_need(not Finder.Evidence.exclusion(spot).is_empty(), "ground exclusion fixture " + str(spot))
		_need(not Finder.Evidence.exclusion(spot, true).is_empty(), "wall exclusion fixture " + str(spot))
	_need(Finder.Evidence.exclusion(Vector2(-1000, 0)).is_empty(), "outside exclusion fixture")
	print("check_street_kit: exercised %d broken schemas, mesh limits, wall backing and wall cover" % broken.size())


func _wall_fixture() -> void:
	var e := Finder.Evidence.new()
	var p := Vector2(-1000, 0)
	var wall := p - Vector2(0, 0.025)
	var house := PackedVector2Array([wall + Vector2(-3, 0), wall + Vector2(3, 0), wall + Vector2(3, -4), wall + Vector2(-3, -4)])
	e.houses.insert(Rect2(wall - Vector2(3, 4), Vector2(6, 4)), {"poly": house, "seed": 5})
	var a := Vector3(wall.x - 3, 0, wall.y)
	var b := Vector3(wall.x + 3, 0, wall.y)
	var c := b + Vector3.UP * 6
	var d := a + Vector3.UP * 6
	var uv := PackedVector2Array([Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1)])
	var col := PackedColorArray([Color.WHITE, Color.WHITE, Color.WHITE])
	# The AC faces across its closest road axis here. The synthetic floor and wall are real triangles.
	var row := ["ac", p.x, p.y, 0.0, "", 3.6]
	_need(e.prove(row) == "seated pavement", "missing pavement guard")
	e._store(a, b, a + Vector3.BACK * 5, PackedVector2Array(), PackedColorArray(), 0.0, false, true)
	_need(e.prove(row) == "wall backing", "missing backing guard")
	e._store(a, c, b, uv, col, 3.0, true, false)
	e._store(a, d, c, uv, col, 3.0, true, false)
	_need(e.prove(row).is_empty(), "proved mock wall")
	var sign := AABB(Vector3(p.x - 0.1, 3.55, p.y - 0.002), Vector3(0.2, 0.2, 0.08))
	e.fixtures.insert(Finder.Survey.plan(sign), sign)
	_need(e.prove(row) == "wall fixture", "cover guard")
	var outside := row.duplicate()
	outside[1] = 0
	_need(e.prove(outside) == "wall site", "wall corridor guard")


func _build(map: Node3D, enabled: bool) -> Dictionary:
	Tiers.overrides = Tiers.parse_overrides("street_kit=%d" % int(enabled))
	var hub := Places.new()
	var details := Details.new()
	hub.add_child(details)
	details.hub = hub
	details.map = map
	details.build()
	hub._merge()
	var cells := {}
	var bytes := 0
	for mi: MeshInstance3D in hub.sector_meshes:
		_need(mi.mesh.get_surface_count() == 1, "one surface in " + str(mi.name))
		_need(mi.material_override == Models.material(), "actors' material in " + str(mi.name))
		_need(mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "shadowless street detail")
		var used := _bytes(mi.mesh)
		cells[mi.name] = used
		bytes += used
	var body := details.get_node("StreetDetailSolids")
	var result := {"cells": cells, "bytes": bytes, "body": body.get_child_count(), "tris": hub.merged_tris, "pours": details.meshes}
	hub.free()
	return result


## How far `post` (x, z) stands from a piece's box ([x0, z0, x1, z1] in its own axes), 0 inside it.
static func _post_gap(row: Array, box: Array, post: Vector2) -> float:
	var d := post - Vector2(row[1], row[2])
	var local := Basis(Vector3.UP, float(row[3])).inverse() * Vector3(d.x, 0.0, d.y)
	return Vector2(local.x - clampf(local.x, box[0], box[2]), local.z - clampf(local.z, box[1], box[3])).length()


## No piece stands in a trunk, a lamp or a mast of the built city. The map file isn't enough: the sector bake moves trees and
## adds lamps after it, and tree_room.gd moves trees again. [row, box] each; the posts are the sectors' own.
func _clear_of_posts(pieces: Array) -> void:
	var by_sector := {}
	for piece: Array in pieces:
		for dx in [-1.0, 1.0]:
			for dz in [-1.0, 1.0]:
				var key := Vector2i(((Vector2(piece[0][1], piece[0][2]) + Vector2(dx, dz) * 3.0) / Map.SECTOR).floor())
				var list: Array = by_sector.get_or_add(key, [])
				if not piece in list:
					list.append(piece)
	var posts := 0
	var least := INF
	for key: Vector2i in by_sector:
		var path := Map.SECTOR_DIR + "s_%d_%d.scn" % [key.x, key.y]
		if not ResourceLoader.exists(path):
			_need(false, "no built sector " + path + " (tools/bake_city.gd)")
			continue
		var built := (load(path) as PackedScene).instantiate()
		var rows: PackedFloat32Array = (built.get_meta(RoadPosts.META, {}) as Dictionary).get("rows", PackedFloat32Array())
		built.free()
		for r in range(0, rows.size() - RoadPosts.STRIDE + 1, RoadPosts.STRIDE):
			if int(rows[r + 5]) == RoadPosts.FALL_LOW:
				continue  # bollards: a sign may stand in their row
			posts += 1
			for piece: Array in by_sector[key]:
				var gap := _post_gap(piece[0], piece[1], Vector2(rows[r], rows[r + 2])) - rows[r + 3]
				least = minf(least, gap)
				_need(gap >= POST_AIR, "%s at %.1f, %.1f has %.2f m to a %s at %.1f, %.1f" % [piece[0][0], piece[0][1], piece[0][2], gap,
						"tree" if int(rows[r + 5]) in [RoadPosts.FALL_TREE, RoadPosts.HOLD_TREE] else "post", rows[r], rows[r + 2]])
	_need(posts > 0, "the built sectors list no trees or posts")
	print("check_street_kit posts: %d pieces clear of %d trunks and posts, nearest %.2f m" % [pieces.size(), posts, least])


func _run() -> void:
	_selftest()
	var rows := Details.load_kit()
	_need(not rows.is_empty(), "no street kit rows")
	var mesh_bounds := []
	var standing := []
	var walls := []
	var wall_points := PackedVector2Array()
	var counts := {}
	var triangles := {}
	var cells := {}
	var by_cell := {}
	var total := 0
	var bytes := 0
	for row: Variant in rows:
		if not _schema(row):
			_need(false, "invalid row " + str(row))
			continue
		var kind: String = row[0]
		var key := Details.cell_of(row)
		var st := _tool()
		Kit.add_item(st, kind, Transform3D.IDENTITY, row[4])
		var box := st.get_aabb()
		mesh_bounds.append([box.position.x, box.position.z, box.end.x, box.end.z])
		if kind not in Finder.WALL_KINDS:
			standing.append([row, mesh_bounds[-1]])
		var at := Vector2(row[1], row[2])
		var xf := Basis(Vector3.UP, float(row[3]))
		for vertex: Vector3 in st.commit_to_arrays()[Mesh.ARRAY_VERTEX]:
			var v := xf * vertex
			var zone := Finder.Evidence.exclusion(at + Vector2(v.x, v.z), kind in Finder.WALL_KINDS)
			if not zone.is_empty():
				_need(false, "%s mesh enters %s at %s" % [kind, zone, at])
				break
		st.index()
		var mesh := st.commit()
		if mesh == null:
			_need(false, "empty model for " + str(row))
			continue
		var n := Models.arrays_triangles(mesh.surface_get_arrays(0))
		_need(n > 0 and _piece_budget(kind, row[4], n), "triangle limit for " + str(row))
		_need(Finder.Evidence.route_offset(Vector2(row[1], row[2])).length() <= 30.001, "corridor for " + str(row))
		total += n
		bytes += _bytes(mesh)
		counts[kind] = int(counts.get(kind, 0)) + 1
		triangles[kind] = int(triangles.get(kind, 0)) + n
		cells[key] = int(cells.get(key, 0)) + n
		var kind_count: Dictionary = by_cell.get_or_add(key, {})
		var figures: Array = kind_count.get_or_add(kind, [0, 0])
		figures[0] += 1
		figures[1] += n
		if kind in Finder.WALL_KINDS:
			walls.append(row)
			wall_points.append(Vector2(row[1], row[2]))
	_need(_budget(total, int(cells.values().max()) if not cells.is_empty() else 0, bytes).is_empty(), "kit geometry budget")
	_need(bytes > 0, "nonzero measured mesh bytes")
	var cell_keys := cells.keys()
	cell_keys.sort()
	var original_keys := Finder.Evidence.kit_cells().duplicate()
	original_keys.sort()
	_need(cell_keys == original_keys, "kit uses the same 16 cell meshes")
	for key: Vector2i in cell_keys:
		print("check_street_kit cell: %d,%d %d triangles %s" % [key.x, key.y, cells[key], str(by_cell[key])])
	for kind: String in KINDS:
		print("check_street_kit kind: %s %d items %d triangles" % [kind, counts.get(kind, 0), triangles.get(kind, 0)])
	print("check_street_kit mesh: %d cells, %d triangles, largest cell %s triangles, %d bytes" %
			[cells.size(), total, str(cells.values().max()), bytes])

	_clear_of_posts(standing)
	if not walls.is_empty():
		var survey := Finder.Evidence.new()
		if survey.open() and survey.load_sectors(wall_points):
			var by_front := {}
			for row: Array in walls:
				var why := survey.prove(row)
				_need(why.is_empty(), "%s %s wall failed: %s" % [row[0], str(row.slice(1, 3)), why])
				if row[0] == "ac":
					var front := survey.front_key(Vector2(row[1], row[2]), float(row[3]))
					by_front[front] = int(by_front.get(front, 0)) + 1
					_need(int(by_front[front]) <= 2, "at most two AC units per front at " + str(row.slice(1, 3)))
		else:
			_need(false, "wall kit rows need their rendered sectors for reproof")
	else:
		print("check_street_kit walls: no wall rows to reprove")

	var before := {}
	var after := {}
	for city in [Fakes.BuilderMap.new(), Fakes.PhoneMap.new()]:
		before = _build(city, false)
		after = _build(city, true)
		_need(before.cells.keys() == after.cells.keys(), "zero added Places draws")
		_need(before.body == after.body, "drive-through kit added a collision shape")
		_need(int(after.tris) - int(before.tris) == total, "all kit geometry reached the cell meshes")
		city.free()
	for entry: Dictionary in Places.TABLE:
		if entry.key == "street_details":
			_need(int(before.tris) <= int(entry.tris) - MAX_TOTAL, "original street-detail triangle budget")
			_need(int(after.tris) <= int(entry.tris), "shared Places budget")
	print("check_street_kit batches: %d -> %d cells and draws, %d new cells, %d -> %d bytes" %
			[before.pours, after.pours, int(after.pours) - int(before.pours), before.bytes, after.bytes])

	if mesh_bounds.size() == rows.size():
		var output := []
		var python := ProjectSettings.globalize_path("res://../tools/bake_street_kit.py").simplify_path()
		var status := OS.execute("python3", ["-I", python, "--check", "--mesh-bounds=" + JSON.stringify(mesh_bounds)], output, true)
		for line: String in output:
			print(line.strip_edges())
		_need(status == 0, "ground geometry and evidence validation")
	print("check_street_kit: %s" % ("OK" if _errors == 0 else "FAIL"))
	quit(0 if _errors == 0 else 1)
