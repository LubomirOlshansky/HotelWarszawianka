extends SceneTree
## No tree stands in a house, a lamp or a mast (F 2026-12-31: "а чом дерево в стіні"): in the built city no crown reaches more than
## SLACK into a solid wall and no trunk stands in one. `map_builder.gd` `_real_crown` says what is
## drawn (tree_room.gd narrows and moves it by the houses' outlines); rays against the sectors'
## own colliders say what is there, landmark models included.
##   godot --headless --path game --script res://tools/check_tree_room.gd -- --nosave [--write] [--sector=0_-1]
## `--write` puts the trees that only the built city shows (a model wider than its outline) into
## data/tree_room.json with the reach they have room for, 0 for none; then bake the sectors again.

const Map := preload("res://scripts/map_builder.gd")
const TreeRoom := preload("res://scripts/tree_room.gd")
const Streamer := preload("res://scripts/sector_streamer.gd")
const SLACK := 0.35
const RAYS := 16
const RoadPosts := preload("res://scripts/road_posts.gd")
const POLE_NEAR := TreeRoom.POLE - 0.05
## The solid classes a crown must keep out of. A house with no room beside it loses the tree; by a
## free-standing wall the narrowest crown may lean over the top.
const HOUSES := ["lod2", "building", "small_building", "landmark"]
const WALLS := ["wall", "struct_wall", "pocket"]

var _space: PhysicsDirectSpaceState3D


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var problems := _rule()
	var args := OS.get_cmdline_user_args()
	var only := ""
	for a in args:
		if a.begins_with("--sector="):
			only = a.trim_prefix("--sector=")
	var map := Map.new()
	var plain := ShaderMaterial.new()
	map.setup_streamed(JSON.parse_string(FileAccess.get_file_as_string(Streamer.INDEX_JSON)), plain, plain)
	root.add_child(map)
	map._load_lights()  # its lamps are poles too
	var trees := 0
	var fitted := 0
	var in_pole := 0
	var rows: Array = []
	for file in DirAccess.get_files_at(Map.SECTOR_DIR):
		var key := file.trim_suffix(".json")
		if not file.ends_with(".json") or (only != "" and only != key):
			continue
		var scene := Map.SECTOR_DIR + "s_%s.scn" % key
		if not ResourceLoader.exists(scene):
			problems.append("no built sector " + scene + " (tools/bake_city.gd)")
			continue
		var built := (load(scene) as PackedScene).instantiate() as Node3D
		root.add_child(built)
		await physics_frame
		await physics_frame
		_space = root.world_3d.direct_space_state
		map.data = JSON.parse_string(FileAccess.get_file_as_string(Map.SECTOR_DIR + file))
		map._lod2_footprints = map.data.get("lod2_footprints", [])
		var part := key.split("_")
		var own := Rect2(Vector2(int(part[0]), int(part[1])) * Map.SECTOR, Vector2.ONE * Map.SECTOR)
		var poles := _poles(built)
		var real: Array = map.data.get("trees3d", [])
		for i in range(0, real.size() - 5, 6):
			if not own.has_point(Vector2(real[i], real[i + 1])):
				continue
			var one: Array = map._real_crown(real, map.data.get("trees3d_crown", []), map.data.get("trees3d_kind", []), i)
			if one.is_empty():
				continue
			trees += 1
			if poles.any(func(p: Vector2) -> bool: return p.distance_to(Vector2(one[0], one[1])) < POLE_NEAR):
				in_pole += 1
				rows.append([snappedf(real[i], 0.01), snappedf(real[i + 1], 0.01), 0.0])
				problems.append("tree at %.1f, %.1f stands in a lamp or a mast" % [one[0], one[1]])
				continue
			if absf(float(one[5]) - _raw(map, i)) > 0.02 or absf(float(one[0]) - float(real[i])) > 0.02 or absf(float(one[1]) - float(real[i + 1])) > 0.02:
				fitted += 1
			var room := _room(map, one)
			var reach := maxf(one[5], TreeRoom.LEAST)
			var house: bool = room[1] in HOUSES
			if reach - float(room[0]) > SLACK and (house or reach > TreeRoom.LEAST + 0.05):
				var fits: float = room[0]
				if fits < TreeRoom.LEAST:
					fits = 0.0 if house else TreeRoom.LEAST
				rows.append([snappedf(real[i], 0.01), snappedf(real[i + 1], 0.01), snappedf(fits, 0.1)])
				problems.append("tree at %.1f, %.1f: its crown of %.1f m has %.1f m to a %s" % [one[0], one[1], reach, room[0], room[1]])
		built.free()
	print("check_tree_room: %d trees, %d of them fitted to a wall, %d in a wall, %d in a pole" % [trees, fitted, rows.size() - in_pole, in_pole])
	if "--write" in args:
		_write(rows)
		problems = _rule()
	map.free()
	for p in problems.slice(0, 40):
		print("check_tree_room: PROBLEM " + p)
	if problems.is_empty():
		print("check_tree_room: OK")
	quit(0 if problems.is_empty() else 1)


## The built sector's lamps and masts (road_posts.gd's rows), whichever builder put them there.
func _poles(built: Node3D) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var rows: PackedFloat32Array = (built.get_meta(RoadPosts.META, {}) as Dictionary).get("rows", PackedFloat32Array())
	for r in range(0, rows.size() - RoadPosts.STRIDE + 1, RoadPosts.STRIDE):
		if int(rows[r + 5]) in [RoadPosts.FALL_METAL, RoadPosts.HOLD_MAST]:
			out.append(Vector2(rows[r], rows[r + 2]))
	return out


## [metres from the crown's middle to the nearest solid wall within its reach, that wall's class].
func _room(map: Map, one: Array) -> Array:
	var reach := maxf(one[5], TreeRoom.LEAST)
	var foot := Vector3(one[0], one[2], one[1])
	var lean: Basis = Basis.IDENTITY if one[6] == Map.TreeKind.POPLAR or one[6] == Map.TreeKind.SPRUCE else map._tree_lean(one[7])
	var best := [INF, ""]
	for part: float in [0.3, 0.5, 0.7]:
		# The ball is widest in the middle: a wall by its shoulders has more room.
		var give := reach * (0.0 if part == 0.5 else 0.15)
		_look(foot + lean * Vector3(0, lerpf(one[3], one[4], part), 0), reach - give, give, best)
	# The trunk at a driver's eye: a wall this near is round it.
	var stem := [INF, ""]
	_look(foot + Vector3.UP * 1.7, 0.25, 0.0, stem)
	return [0.0, stem[1]] if stem[1] in HOUSES else best


func _look(from: Vector3, reach: float, give: float, best: Array) -> void:
	for k in RAYS:
		var way := Vector3.RIGHT.rotated(Vector3.UP, k * TAU / RAYS)
		var hit := _space.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + way * reach, 1))
		if hit.is_empty() or absf(hit.normal.y) > 0.5:
			continue
		var kind := str((hit.collider as Node).get_meta("solid", ""))
		if kind in HOUSES or kind in WALLS:
			var d := from.distance_to(hit.position) + give
			if d < best[0]:
				best[0] = d
				best[1] = kind


## The rule on its own, with one house: x 0 to 10, z 0 to 10, 12 m tall.
func _rule() -> PackedStringArray:
	var bad := PackedStringArray()
	var room := TreeRoom.new()
	room.use([{"p": [0, 0, 10, 0, 10, 10, 0, 10], "h": 12.0, "mh": 0.0}], [], [30.0, 5.0], PackedFloat32Array([40.0, 5.0, 0.0]),
			[30.5, 5.0, 8.0, 2.0, 3.0, 0, 40.6, 5.0, 8.0, 2.0, 3.0, 0, 50.0, 5.0, 8.0, 2.0, 3.0, 0, 50.6, 5.0, 12.0, 3.0, 4.0, 0,
			50.6, 5.0, 12.0, 3.0, 4.0, 0])
	for row: Array in [[30.5, true], [40.6, true], [50.0, true], [50.6, false]]:
		if room.fit(Vector2(row[0], 5), 3, 8, 2, Vector2.ZERO).is_empty() != row[1]:
			bad.append("the tree at x %.1f by a lamp or a taller tree is wrong" % row[0])
	if room.twin(18) or not room.twin(24):
		bad.append("a tree listed twice doesn't grow once")
	var far := room.fit(Vector2(20, 5), 4, 10, 3, Vector2.ZERO)
	if far != [20.0, 5.0, 10.0, 3.0]:
		bad.append("a tree in the open changed: %s" % [far])
	var side := room.fit(Vector2(13.0, 5), 4, 18, 4, Vector2.ZERO)
	if side.is_empty() or absf(side[3] - 1.9) > 0.01 or absf(side[0] - 13.0) > 0.01 or side[2] > 4 + 1.9 * TreeRoom.DEPTH + 0.01:
		bad.append("a crown 3 m from a wall isn't 1.9 m: %s" % [side])
	var tight := room.fit(Vector2(10.6, 5), 4, 10, 4, Vector2.ZERO)
	if tight.is_empty() or tight[0] < 11.9 or tight[3] > tight[0] - 10.0:
		bad.append("a tree 0.6 m from a wall doesn't step away: %s" % [tight])
	if not room.fit(Vector2(8.0, 5), 4, 10, 4, Vector2.ZERO).is_empty():
		bad.append("a tree 2 m inside a house stays")
	var over := room.fit(Vector2(10.9, 5), 13, 20, 4, Vector2.ZERO)
	if over.is_empty() or absf(over[0] - 10.9) > 0.01 or over[2] != 20.0 or over[3] != 4.0:
		bad.append("a crown over the roof changed")
	return bad


## Adds to the rows already there: a tree fixed once is no longer found.
func _write(rows: Array) -> void:
	var held: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TreeRoom.ROWS))
	var by := {}
	for row: Array in (held["trees"] as Array) + rows:
		by[Vector2(row[0], row[1])] = row
	var keys := by.keys()
	keys.sort()
	var lines := PackedStringArray()
	for k: Vector2 in keys:
		lines.append("\t\t" + JSON.stringify(by[k]))
	var file := FileAccess.open(TreeRoom.ROWS, FileAccess.WRITE)
	file.store_string("{\n\t\"about\": %s,\n\t\"trees\": [\n%s\n\t]\n}\n" % [JSON.stringify(held["about"]), ",\n".join(lines)])


## The reach the map data gives the tree at `i`, before the walls.
func _raw(map: Map, i: int) -> float:
	var x := float(map.data["trees3d"][i])
	var z := float(map.data["trees3d"][i + 1])
	var leafy := map._leafy_tree_at(x, z)
	if leafy.size() > 1:
		return leafy[2]
	var set_one := map._tree_set_at(x, z)
	if not set_one.is_empty():
		return set_one[3]
	var crowns: Array = map.data.get("trees3d_crown", [])
	return float(map.data["trees3d"][i + 3]) * (float(crowns[i / 6]) / 100.0 if i / 6 < crowns.size() else 1.0)
