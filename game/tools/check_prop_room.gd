extends SceneTree
## Street furniture stands in nothing (F 2026-12-31: "провірь де ще таке може бути і поправ"): in the built city no
## bench, bike rack, bin or lit ad case overlaps another one, a trunk, a lamp, a mast or a bollard, or a fence, a wall, a stop or a
## parked car, and no bollard stands in a trunk, a pole or a lane. The rule is prop_room.gd; what is measured here is
## what the prebuilt sectors draw, so a source that goes round the rule is found too.
##   godot --headless --path game --script res://tools/check_prop_room.gd -- --nosave [--sector=0_-1,1_0] [--all]
## `--all` lists every find.

const Map := preload("res://scripts/map_builder.gd")
const PropRoom := preload("res://scripts/prop_room.gd")
const RoadPosts := preload("res://scripts/road_posts.gd")
const StreetAds := preload("res://scripts/street_ads.gd")
const KINDS := {&"ordinary_benches": &"bench", &"bike_racks": &"rack", &"bins": &"bin"}
## The solid classes a piece must not stand in: the walls of houses are left to the shop fronts' own checks.
const SOLIDS := ["fence", "hedge", "wall", "struct_wall", "shelter", "parked"]
## How deep into its neighbour a piece may be: the drawn legs stand this far in from the outline.
const SLACK := 0.06
const LANE := 0.6  # inside a lane's edge by more than this is on the road

## By a landmark's own wall, which no map line shows.
const LEFT := 2

var _baked_lamps := PackedFloat32Array()  # lights.bin's
var _cars := PackedFloat64Array()  # this sector's parked cars
var _found := {}  # what in what -> how many
var _rows := PackedStringArray()


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var problems := _rule()
	var args := OS.get_cmdline_user_args()
	var only := ""
	for a in args:
		if a.begins_with("--sector="):
			only = a.trim_prefix("--sector=")
	var pieces := 0
	var lit := Map.new()
	lit._load_lights()
	_baked_lamps = lit._extra_lamps
	lit.free()
	for file in DirAccess.get_files_at(Map.SECTOR_DIR):
		var key := file.trim_suffix(".json")
		if not file.ends_with(".json") or not "_" in key or (only != "" and not key in only.split(",")):
			continue
		var scene := Map.SECTOR_DIR + "s_%s.scn" % key
		if not ResourceLoader.exists(scene):
			problems.append("no built sector " + scene + " (tools/bake_city.gd)")
			continue
		var built := (load(scene) as PackedScene).instantiate() as Node3D
		root.add_child(built)
		await physics_frame
		await physics_frame
		pieces += _sector(built, JSON.parse_string(FileAccess.get_file_as_string(Map.SECTOR_DIR + file)))
		built.free()
	print("check_prop_room: %d benches, racks, bins and bollards; %d stand in something %s" % [pieces, _rows.size(), _found])
	if _rows.size() > LEFT:
		problems.append_array(_rows)
	else:
		for row in _rows:
			print("  left: " + row)
	for p in problems if "--all" in args else problems.slice(0, 40):
		print("check_prop_room: PROBLEM " + p)
	if problems.is_empty():
		print("check_prop_room: OK")
	quit(0 if problems.is_empty() else 1)


func _sector(built: Node3D, data: Dictionary) -> int:
	_cars = (built.get_meta(&"soft_cars", {}) as Dictionary).get("cars", PackedFloat64Array())
	var space := root.world_3d.direct_space_state
	var room := PropRoom.new()
	var posts: Array[Array] = []  # [spot, radius, is a bollard]
	var rows: PackedFloat32Array = (built.get_meta(RoadPosts.META, {}) as Dictionary).get("rows", PackedFloat32Array())
	for r in range(0, rows.size() - RoadPosts.STRIDE + 1, RoadPosts.STRIDE):
		posts.append([Vector2(rows[r], rows[r + 2]), rows[r + 3], int(rows[r + 5]) == RoadPosts.FALL_LOW])
	var count := 0
	for post: Array in posts:
		if not post[2]:
			room.post(post[0], post[1])
	for post: Array in posts:
		if not post[2]:
			continue
		count += 1
		if room.taken(PropRoom.corners(post[0], 0.0, Vector2.ONE * 0.05)):
			_add("bollard", "a trunk or a pole", post[0])
		if _in_lane(post[0], data.get("roads", [])):
			_add("bollard", "a lane", post[0])
	for post: Array in posts:
		if post[2]:
			room.post(post[0], post[1])
	var own := Rect2(Vector2(int(data["sector"][0]), int(data["sector"][1])) * Map.SECTOR, Vector2.ONE * Map.SECTOR)
	var plates: Array[Vector2] = []
	for pole in RoadPosts.plate_poles():
		var at := Vector2(pole.x, pole.y)
		if not own.has_point(at):
			continue
		count += 1
		plates.append(at)
		if room.taken(PropRoom.corners(at, 0.0, Vector2.ONE * 0.05)):
			_add("plate", "a trunk, a pole or a bollard", at)
		if _in_lane(at, data.get("roads", [])):
			_add("plate", "a lane", at)
		var pole_box := BoxShape3D.new()
		pole_box.size = Vector3(0.1, 200.0, 0.1)  # whatever height the street is at
		var ask := PhysicsShapeQueryParameters3D.new()
		ask.shape = pole_box
		ask.transform.origin = Vector3(at.x, 0.0, at.y)
		for hit in space.intersect_shape(ask, 8):
			if str((hit["collider"] as Node).get_meta("solid", "")) in SOLIDS:
				_add("plate", "a " + str((hit["collider"] as Node).get_meta("solid", "")), at)
				break
	for at in plates:
		room.post(at, 0.06)
	var seats := PropRoom.new()
	var box := BoxShape3D.new()
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = box
	for node in built.find_children("StreetAds*", "MeshInstance3D", true, false):
		var spots: PackedFloat32Array = node.get_meta(StreetAds.CASES_META, PackedFloat32Array())
		for i in range(0, spots.size() - 2, 3):
			var at := Vector2(spots[i], spots[i + 1])
			var shape := PropRoom.corners(at, spots[i + 2], PropRoom.HALF[&"ad"])
			count += 1
			if room.taken(shape):
				_add("ad", "a trunk, a pole or a bollard", at)
			box.size = Vector3(PropRoom.HALF[&"ad"].x * 2.0, 200.0, PropRoom.HALF[&"ad"].y * 2.0)
			query.transform = Transform3D(Basis(Vector3.UP, spots[i + 2]), Vector3(at.x, 0.0, at.y))
			for hit in space.intersect_shape(query, 8):
				if str((hit["collider"] as Node).get_meta("solid", "")) in SOLIDS:
					_add("ad", "a " + str((hit["collider"] as Node).get_meta("solid", "")), at)
					break
			seats._shape(shape)
	for group: StringName in KINDS:
		var kind: StringName = KINDS[group]
		var half: Vector2 = PropRoom.HALF[kind] - Vector2.ONE * SLACK
		for node in built.find_children("*", "MultiMeshInstance3D", true, false):
			if not node.is_in_group(group):
				continue
			var mm := (node as MultiMeshInstance3D).multimesh
			var wide := mm.buffer.size() / maxi(mm.instance_count, 1)
			for i in mm.instance_count:
				var b := mm.buffer.slice(i * wide, i * wide + 12)
				var at := Vector2(b[3], b[11]) + Vector2(node.position.x, node.position.z)
				var yaw := atan2(b[2], b[0])
				var shape := PropRoom.corners(at, yaw, half)
				count += 1
				if room.taken(shape):
					_add(kind, "a trunk, a pole or a bollard", at)
				if seats.taken(shape):
					_add(kind, "another piece", at)
				seats._shape(shape)
				box.size = Vector3(half.x * 2.0, 0.4, half.y * 2.0)
				query.transform = Transform3D(Basis(Vector3.UP, yaw), Vector3(at.x, b[7] + 0.45, at.y))
				for hit in space.intersect_shape(query, 8):
					var cls := str((hit["collider"] as Node).get_meta("solid", ""))
					if cls in SOLIDS:
						_add(kind, "a " + cls, at)
						break
	return count + _dressing(data)


## Nowy Świat's own dressing (nowy_swiat_street.gd) is placed by hand and drawn by a place, not by the sector: in
## 2026-12 five bins, three racks and four tree grates stood in the lanes and nine tubs round a lamp's foot.
func _dressing(data: Dictionary) -> int:
	var own := Rect2(Vector2(int(data["sector"][0]), int(data["sector"][1])) * Map.SECTOR, Vector2.ONE * Map.SECTOR)
	var poles := PropRoom.new()
	var lamps: Array = data.get("lamps", [])
	for i in range(0, lamps.size() - 1, 2):
		poles.post(Vector2(lamps[i], lamps[i + 1]), 0.1)
	for i in range(0, _baked_lamps.size() - 2, 3):
		poles.post(Vector2(_baked_lamps[i], _baked_lamps[i + 1]), 0.1)
	var streets: Array = data.get("roads", []).filter(func(road: Dictionary) -> bool: return road["k"] != "service")
	var count := 0
	var cars: Array[PackedVector2Array] = []
	for i in range(0, _cars.size() - 7, 8):  # map_builder.gd _soft_cars: x, z, yaw first
		cars.append(PropRoom.corners(Vector2(_cars[i], _cars[i + 1]), _cars[i + 2], Vector2(0.75, 1.9)))
	for kind: String in Map.DRESSING_ROOM:
		for piece in Map.dressing([kind]):
			var at := Vector2(piece.x, piece.y)
			if not own.has_point(at):
				continue
			count += 1
			var shape := PropRoom.corners(at, 0.0, Vector2.ONE * piece.z * 0.7)
			if kind != "cafe" and _in_lane(at, streets):
				_add(kind, "a lane", at)
			if kind != "lamp" and kind != "cafe" and poles.taken(shape):
				_add(kind, "a lamp", at)
			if cars.any(func(car: PackedVector2Array) -> bool: return PropRoom.crossed(car, shape)):
				_add(kind, "a parked car", at)
	return count


func _add(kind: String, what: String, at: Vector2) -> void:
	var pair := "%s in %s" % [kind, what]
	_found[pair] = int(_found.get(pair, 0)) + 1
	_rows.append("%s at %.1f, %.1f" % [pair, at.x, at.y])


func _in_lane(at: Vector2, roads: Array) -> bool:
	for road: Dictionary in roads:
		var half := float(road["w"]) * 0.5 - LANE
		if road["bridge"]:
			continue
		var p: Array = road["p"]
		for i in range(0, p.size() - 3, 2):
			if Geometry2D.get_closest_point_to_segment(at, Vector2(p[i], p[i + 1]), Vector2(p[i + 2], p[i + 3])).distance_to(at) < half:
				return true
	return false


## The rule on its own.
func _rule() -> PackedStringArray:
	var bad := PackedStringArray()
	var anywhere := func(_from: Vector2, _to: Vector2) -> bool: return true
	var nowhere := func(_from: Vector2, _to: Vector2) -> bool: return false
	var room := PropRoom.new()
	room.post(Vector2(0, 0), 0.2)
	room.line(PackedVector2Array([Vector2(10, -5), Vector2(10, 5)]), "fence")
	room.box(&"shelter", Vector2(20, 0), 0.0)
	if room.settle(&"bench", [5.0, 0.0, 0.0], nowhere) != [5.0, 0.0, 0.0]:
		bad.append("a bench in the open moved")
	if room.settle(&"bin", [30.0, 0.0, 0.0, 30.6, 0.0, 0.0], nowhere).size() != 6:
		bad.append("two bins side by side don't both stay")
	for spot: Array in [[0.1, 0.0, "a trunk"], [10.0, 1.0, "a fence"], [20.0, 0.9, "a stop"], [5.0, 0.2, "a bench"]]:
		var row := [spot[0], spot[1], 0.4]
		var out := room.settle(&"bin", row, anywhere)
		if out.is_empty() or Vector2(out[0], out[1]).distance_to(Vector2(row[0], row[1])) > PropRoom.STEP + 0.01 or out == row:
			bad.append("a bin in %s doesn't step out of it: %s" % [spot[2], out])
		if not room.settle(&"bin", row, nowhere).is_empty():
			bad.append("a bin in %s with nowhere to go stays" % spot[2])
	var turned := PropRoom.corners(Vector2.ZERO, PI * 0.5, Vector2(2, 1))
	if not PropRoom.crossed(turned, PropRoom.corners(Vector2(0, 1.8), 0.0, Vector2(0.1, 0.1))) \
			or PropRoom.crossed(turned, PropRoom.corners(Vector2(1.8, 0), 0.0, Vector2(0.1, 0.1))):
		bad.append("a turned piece isn't turned")
	return bad
