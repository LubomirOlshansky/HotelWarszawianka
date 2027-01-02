extends SceneTree
## Nothing is lost where two sectors of the city meet.
##
## Players get the city sector by sector (map_builder.gd build_sector): a thing on a border is built whole
## by both sectors, and each keeps the triangles whose middle lies in it. A builder that asks "is its
## middle mine?" (`_owns`) breaks that in silence: its sector cuts off what hangs over the edge and the
## neighbour never builds it. Tram poles, portal legs over the tracks and pocket walls were missing that way
## along every border (2027-01-01); the whole-city build has them, and no other check compares a sector
## with its neighbour (check_sector_order.gd compares a sector with itself).
##
##   seams  neighbouring sectors, built with their drawing kept past the edge (`note_reach`,
##          `note_solids`): what one of them draws or makes solid up to STRIP m inside the other, the
##          other has too. Houses, things and colliders; the ground is cut from each sector's own rows.
##   posts  what the car hits at a tree, a lamp or a mast (road_posts.gd) is filed by one sector, the one
##          it stands in: a builder that runs past the edge would file it twice, or where nothing is drawn.
##   data   a landmark file reads from `data` only the keys `setup_streamed` hands over: any other is
##          an empty list in the game and full in the whole-city build (`_mapped` reads those).
##
## Needs the sector split (tools/bake_sectors.py), no renderer, about two minutes.
##   godot --headless --path game --script res://tools/check_sector_seams.gd -- --nosave [--sectors=0_0,1_0 --verbose]
##   --case-only tests the ad case with the normal sector and physics builders on flat ground.
## Prints `check_sector_seams: OK` (exit 0) or what is missing and where (exit 1).

const MapBuilder := preload("res://scripts/map_builder.gd")
const RoadPosts := preload("res://scripts/road_posts.gd")
const StreetAds := preload("res://scripts/street_ads.gd")
## Neighbours with something on their common border: tram poles and wires (0_-1 | 0_0 | 1_0), a railway
## portal and its signals (2_-4 | 3_-4).
const SECTORS := ["0_-1", "0_0", "1_0", "2_-4", "3_-4"]
const STRIP := 8.0
## Triangles are the same when their middles are in the same or the next cell of 1 / GRAIN m.
const GRAIN := 50.0
## Index keys that setup_streamed hands over under another name ("site_parts" is their `buildings`).
const RENAMED := ["site_parts"]
## How many missing triangles a border's line names (all with --verbose).
const SHOWN := 6

var problems := PackedStringArray()
var verbose := false


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	var names := SECTORS.duplicate()
	for a in OS.get_cmdline_user_args():
		if a == "--verbose":
			verbose = true
		elif a.begins_with("--sectors="):
			names = Array(a.trim_prefix("--sectors=").split(","))
	if "--case-only" in OS.get_cmdline_user_args():
		await _check_case()
		_finish(" (ad case)")
		return
	var index: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/index.json"))
	var city: Node3D = MapBuilder.new()
	root.add_child(city)
	city.setup_streamed(index, ShaderMaterial.new(), ShaderMaterial.new())
	_check_data(city)
	city.note_reach = 1
	city.note_solids = true
	var posts := {}   # foot -> sector
	var built := {}   # sector -> {"drawn": {triangle key: middle}, "solid": ...}
	for n: String in names:
		var p := n.split("_")
		var key := Vector2i(int(p[0]), int(p[1]))
		city.solid_notes.clear()
		var node: Node3D = city.build_sector(key)
		built[key] = {"drawn": _drawn(node, city.building_material), "solid": _solid(city.solid_notes)}
		_check_posts(key, node, posts)
		node.free()
	if posts.is_empty():
		problems.append("posts: no sector files one: the check saw nothing")
	var borders := 0
	var compared := 0
	for a: Vector2i in built:
		for step: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if built.has(a + step):
				borders += 1
				for what: String in ["drawn", "solid"]:
					compared += _check_border(a, a + step, what, built[a][what], built[a + step][what])
	if borders == 0 or compared < borders:
		problems.append("compared %d triangles on %d borders: the check saw nothing" % [compared, borders])
	await _check_case(city)
	city.free()
	_finish(" (%d sectors, %d borders, %d triangles over them)" % [built.size(), borders, compared])


func _finish(details: String) -> void:
	for p in problems:
		print("  " + p)
	print("check_sector_seams: " + ("OK" if problems.is_empty() else "FAIL") + details)
	quit(0 if problems.is_empty() else 1)


## The ad case on Jana Pawła II extends north into the next tile. Its only owning tile
## has to block the player on all sides, including when its neighbour is unloaded.
func _check_case(city: MapBuilder = null) -> void:
	var at := Vector2(-2176.50, -1023.83)
	var owner := StreetAds.sector_of(at.x, at.y)
	if city != null:
		city.note_reach = 0
		city.note_solids = false
		city.solid_notes.clear()
	for key: Vector2i in [owner, owner + Vector2i(0, -1)]:
		var tile := city.build_sector(key) if city != null else _build_case_tile(key)
		var mesh := tile.get_node_or_null("StreetAds")
		var cases: PackedFloat32Array = mesh.get_meta(StreetAds.CASES_META, PackedFloat32Array()) if mesh else PackedFloat32Array()
		var yaw := 0.492  # The record under test, also used to probe the neighbour with no drawing.
		var found := false
		for i in range(0, cases.size(), 3):
			if Vector2(cases[i], cases[i + 1]).distance_to(at) < 0.01:
				yaw = cases[i + 2]
				found = true
		if found != (key == owner):
			problems.append("ad case on Jana Pawła II must have one drawing in its centre sector")
		root.add_child(tile)
		await physics_frame
		await physics_frame
		var basis := Basis(Vector3.UP, yaw)
		var ground := city.terrain_height(at.x, at.y) if city != null else 0.0
		var mid := Vector3(at.x, ground + 1.0, at.y)
		for side: Vector3 in [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
			var n := basis * side
			var half := StreetAds.CASE_W * 0.5 + 0.08 if side.x != 0.0 else StreetAds.CASE_DEPTH * 0.5
			var edge := mid + n * half
			var ray := PhysicsRayQueryParameters3D.create(edge + n * 0.10, edge - n * 0.025, 1)
			var hit := root.world_3d.direct_space_state.intersect_ray(ray)
			var body: StaticBody3D = hit.get("collider") as StaticBody3D
			var blocked: bool = body != null and body.get_parent() == tile and body.get_meta(&"solid", &"") == &"prop"
			if blocked != (key == owner):
				problems.append("ad case on Jana Pawła II: side %s must block in its centre sector only, checked %s" % [side, key])
		tile.free()


## Exercise the same case selection, mesh and collider filing without unrelated map geometry.
func _build_case_tile(key: Vector2i) -> Node3D:
	var city := MapBuilder.new()
	var tile := Node3D.new()
	city._in_sector = true
	city._sector = key
	city._sector_rect = Rect2(Vector2(key) * MapBuilder.SECTOR, Vector2.ONE * MapBuilder.SECTOR)
	city._out = tile
	city._shared["street_ads"] = ShaderMaterial.new()
	city._ad_cases = StreetAds.settle(city)
	StreetAds.build(city, [])
	city._build_collision()
	city.free()
	return tile


## What `a` has up to STRIP m inside `b` and `b` has not. Returns how many triangles it looked at.
func _check_border(a: Vector2i, b: Vector2i, what: String, mine: Dictionary, theirs: Dictionary) -> int:
	var size: float = MapBuilder.SECTOR
	var strip := Rect2(Vector2(b) * size, Vector2(size, size)).intersection(
			Rect2(Vector2(a) * size, Vector2(size, size)).grow(STRIP))
	var seen := 0
	var lost: Array[Vector3] = []
	for k: Vector3i in mine:
		var c: Vector3 = mine[k]
		if not strip.has_point(Vector2(c.x, c.z)):
			continue
		seen += 1
		if not _has(theirs, k):
			lost.append(c)
	if not lost.is_empty():
		var at := PackedStringArray()
		for c in lost.slice(0, lost.size() if verbose else SHOWN):
			at.append("(%.1f, %.1f, %.1f)" % [c.x, c.y, c.z])
		problems.append("%s: %d %s triangles that %s cut off at the border are not in %s either: %s" % [
				what, lost.size(), what, a, b, ", ".join(at)])
	return seen


func _has(set: Dictionary, k: Vector3i) -> bool:
	for x in [0, -1, 1]:
		for y in [0, -1, 1]:
			for z in [0, -1, 1]:
				if set.has(k + Vector3i(x, y, z)):
					return true
	return false


## The building surface's triangles by their middle.
func _drawn(node: Node3D, mat: Material) -> Dictionary:
	var out := {}
	for mi: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		if mi.material_override == mat and mi.mesh is ArrayMesh:
			for s in mi.mesh.get_surface_count():
				_add(out, (mi.mesh as ArrayMesh).surface_get_arrays(s))
	return out


func _add(out: Dictionary, arrays: Array) -> void:
	var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	if arrays[Mesh.ARRAY_INDEX] == null:
		for i in range(0, v.size() - 2, 3):
			_put(out, v[i], v[i + 1], v[i + 2])
		return
	var ix: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	for i in range(0, ix.size() - 2, 3):
		_put(out, v[ix[i]], v[ix[i + 1]], v[ix[i + 2]])


func _solid(notes: Array) -> Dictionary:
	var out := {}
	for note: Array in notes:
		var drawn: Dictionary = note[2]
		if drawn.get("none", "") == "soft" or drawn.get("sector_owned", false):
			continue  # Soft props break; whole colliders travel with their instance.
		var faces: PackedVector3Array = note[1]
		for i in range(0, faces.size() - 2, 3):
			_put(out, faces[i], faces[i + 1], faces[i + 2])
	return out


func _put(out: Dictionary, a: Vector3, b: Vector3, c: Vector3) -> void:
	var m := (a + b + c) / 3.0
	out[Vector3i((m * GRAIN).round())] = m


func _check_posts(key: Vector2i, node: Node3D, posts: Dictionary) -> void:
	var size: float = MapBuilder.SECTOR
	var mine := Rect2(Vector2(key) * size, Vector2(size, size)).grow(0.01)
	var rows: PackedFloat32Array = (node.get_meta(RoadPosts.META, {}) as Dictionary).get("rows", PackedFloat32Array())
	for r in range(0, rows.size(), RoadPosts.STRIDE):
		var foot := Vector3(rows[r], rows[r + 1], rows[r + 2])
		if not mine.has_point(Vector2(foot.x, foot.z)):
			problems.append("posts: %s files the post at %s, which stands outside it" % [key, foot])
		elif posts.has(foot):
			problems.append("posts: %s and %s both file the post at %s" % [posts[foot], key, foot])
		posts[foot] = key


func _check_data(city: Node3D) -> void:
	var handed: Dictionary = city._marks.data
	var key := RegEx.create_from_string("(?<![\\w.])data\\.get\\(\"(\\w+)\", *[\\[{][\\]}]\\)")
	for file in DirAccess.get_files_at("res://scripts/landmarks"):
		if not file.ends_with(".gd"):
			continue
		var n := 0
		for line in FileAccess.get_file_as_string("res://scripts/landmarks/" + file).split("\n"):
			n += 1
			for m in key.search_all(line.get_slice("#", 0)):
				if not handed.has(m.get_string(1)) and not m.get_string(1) in RENAMED:
					problems.append("data: landmarks/%s:%d reads \"%s\" from data, which the streamed city does not hand to the landmarks: use _mapped" % [
							file, n, m.get_string(1)])
