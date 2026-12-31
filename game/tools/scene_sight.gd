extends SceneTree
## Can a driver see it? For every spot of a list: from how many metres of street a scene there is on the
## screen and clear of roofs and tree crowns, as the driving camera shows it (docs/design/place-scenes.md,
## step 0), and where within reach the best spot off the footways is. A tool, not a check: it prints a table.
##
## A drive is a car on the lane graph that takes the straightest way on for DRIVE m; a spot's number is the
## metres of its best drive on which `follow_camera.gd` `shows` it (roofs, crowns, the see-through window)
## inside the picture's middle MIDDLE. "40" is the view a new player starts with, "80" the widest one.
##   godot --headless --path game --script res://tools/scene_sight.gd -- --spots=FILE [--place=NAME] [--out=FILE]
## FILE: {"place": {"cam": [x, y, z, yaw, pitch, size] (a reel frame, for "px"), "spots": [{"id", "at": [x, z] or
## "px": [u, v] (0..1 of the 9:16 frame), "up": metres over the ground, "y": or a map height, "r": metres to search}]}}

const MapBuilder := preload("res://scripts/map_builder.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Pedestrians := preload("res://scripts/pedestrians.gd")
const FollowCamera := preload("res://scripts/follow_camera.gd")
const SectorStreamer := preload("res://scripts/sector_streamer.gd")

const VIEWS: Array[float] = [40.0, 80.0]
const ASPECT := 2532.0 / 1170.0
## The part of the picture that counts: the HUD and the thumbs hold the rest.
const MIDDLE := 0.86
const STEP := 4.0
const DRIVE := 320.0
## A town drive (m/s): it sets how far ahead of the car the camera looks.
const SPEED := 12.0
const FAR := 130.0
## A scene's people stand within this of its middle, and this far off a footway (m).
const ROOM := 2.0
const OFF_FOOTWAY := 1.1

var map: Node3D
var graph: LaneGraph
var people: Node3D
var fcam := FollowCamera.new()
var lens := Camera3D.new()
var near := {}  ## the edges within FAR of the spot


func _initialize() -> void:
	lens.projection = Camera3D.PROJECTION_ORTHOGONAL
	root.add_child(lens)
	await process_frame  # in the tree only from here
	var file := ""
	var place := ""
	var to := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--spots="):
			file = a.trim_prefix("--spots=")
		elif a.begins_with("--place="):
			place = a.trim_prefix("--place=")
		elif a.begins_with("--out="):
			to = a.trim_prefix("--out=")
	await process_frame
	var spec: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(file))
	map = MapBuilder.new()
	root.add_child(map)
	map.setup_streamed(JSON.parse_string(FileAccess.get_file_as_string(SectorStreamer.INDEX_JSON)), ShaderMaterial.new(), ShaderMaterial.new())
	map.data = map.index_data
	graph = LaneGraph.new(map.data["graph"], map)
	people = Pedestrians.new()
	await people.setup(map, null, null, map.data)
	var loaded := {}
	var out := {}
	for name: String in spec:
		if place != "" and name != place:
			continue
		var p: Dictionary = spec[name]
		out[name] = []
		for d: Dictionary in p["spots"]:
			var at := _spot(d, p)
			for i in range(floori((at.x - 260.0) / MapBuilder.SECTOR), floori((at.x + 260.0) / MapBuilder.SECTOR) + 1):
				for j in range(floori((at.z - 260.0) / MapBuilder.SECTOR), floori((at.z + 260.0) / MapBuilder.SECTOR) + 1):
					var key := Vector2i(i, j)
					if not loaded.has(key) and FileAccess.file_exists("res://map/sectors/%d_%d.json" % [i, j]):
						loaded[key] = true
						map.build_sector(key, true).free()
			out[name].append(_judge(name, d, at))
	if to != "":
		FileAccess.open(to, FileAccess.WRITE).store_string(JSON.stringify(out, " "))
	quit(0)


func _height(d: Dictionary, x: float, z: float) -> float:
	if d.has("y"):
		return float(d["y"])
	return float(map.call("ground_height" if d.get("deck", false) else "terrain_height", x, z)) + float(d.get("up", 1.0))


func _spot(d: Dictionary, p: Dictionary) -> Vector3:
	if d.has("at"):
		return Vector3(d["at"][0], _height(d, d["at"][0], d["at"][1]), d["at"][1])
	var c: Array = p["cam"]
	var b := Basis.from_euler(Vector3(deg_to_rad(c[4]), deg_to_rad(c[3]), 0.0))
	var q := Vector3(c[0], c[1], c[2]) + b.x * (float(d["px"][0]) - 0.5) * float(c[5]) * 0.5625 + b.y * (0.5 - float(d["px"][1])) * float(c[5])
	for i in 12:  # down the view ray to the height it stands at there
		q -= b.z * (q.y - _height(d, q.x, q.z)) / b.z.y
	return q


func _judge(name: String, d: Dictionary, at: Vector3) -> Dictionary:
	var deck: bool = d.get("deck", false)
	_near_edges(at)
	var drives := _drives()
	var here := _seen(at, drives)
	var row := {"id": d["id"], "at": [snappedf(at.x, 0.1), snappedf(at.y, 0.1), snappedf(at.z, 0.1)], "seen": here, "free": _free(at, deck)}
	var r := float(d.get("r", 0.0))
	var best := {}
	var top := -1.0
	var step := maxf(2.0, r / 7.0)
	var n := int(r / step)
	for i in range(-n, n + 1):
		for j in range(-n, n + 1):
			if Vector2(i, j).length() * step > r + 0.1:
				continue
			var q := Vector3(at.x + i * step, 0.0, at.z + j * step)
			q.y = _height(d, q.x, q.z)
			if (d.has("y") or float(d.get("up", 1.0)) > 3.0 or _free(q, deck)):
				var s := _seen(q, drives)
				var score := minf(s[0], 60.0) * 2.0 + minf(s[2], 120.0) - Vector2(i, j).length() * 0.2
				if score > top:
					top = score
					best = {"at": [snappedf(q.x, 0.1), snappedf(q.y, 0.1), snappedf(q.z, 0.1)], "seen": s}
	row["best"] = best
	if d.has("grid"):  # the whole neighbourhood, for a plot: [x, z, free, best drive at 40, at 80]
		var g := int(d["grid"])
		row["cells"] = []
		for i in range(-g, g + 1, 2):
			for j in range(-g, g + 1, 2):
				var q := Vector3(at.x + i, 0.0, at.z + j)
				q.y = _height(d, q.x, q.z)
				var s := _seen(q, drives)
				row["cells"].append([q.x, q.z, int(_free(q, deck)), s[0], s[2]])
	print("%-14s %-16s (%.0f, %.0f) 40: %3.0f of %4.0f m  80: %3.0f of %4.0f m %-12s| best %s" % [name, d["id"], at.x, at.z,
			here[0], here[1], here[2], here[3], "free" if row["free"] else "in the way", best])
	return row


## Room for a small scene: off the footways, the lanes, the rails' graph, the water and the houses.
func _free(p: Vector3, deck: bool) -> bool:
	var q := Vector2(p.x, p.z)
	if people.on_footway(q, ROOM + OFF_FOOTWAY):
		return false
	var level := func(x: float, z: float) -> float: return float(map.call("ground_height" if deck else "terrain_height", x, z))
	var ground: float = level.call(q.x, q.y)
	for k in 8:
		var c := q + Vector2.from_angle(k * TAU / 8.0) * ROOM
		if map.roof_height(c.x, c.y) > ground + 1.0 or absf(float(level.call(c.x, c.y)) - ground) > 0.8:
			return false
	for e: int in near:
		var s := graph.project(e, q)
		var lanes := graph.e_lanes[e]
		var middle := graph.point_at(e, s, graph.lane_offset(e, 0) + graph.e_lw[e] * (lanes - 1) * 0.5)
		if middle.distance_to(q) < graph.e_lw[e] * lanes * 0.5 + ROOM + 0.6:
			return false
	return not map.in_water(q.x, q.y, ground)


func _near_edges(at: Vector3) -> void:
	near.clear()
	for e in graph.e_a.size():
		var q := Vector2(at.x, at.z)
		if graph.pts[graph.e_first[e]].distance_to(q) < graph.e_len[e] + FAR and graph.e_tn[e] < 0 \
				and graph.point_at(e, graph.project(e, q)).distance_to(q) < FAR:
			near[e] = true


## Every drive that comes near the spot: rows of [car, heading] every STEP m.
func _drives() -> Array:
	var out := []
	var started := {}
	for e: int in near:
		var fresh := true
		for f in graph.node_in[graph.e_a[e]]:
			fresh = fresh and (not near.has(f) or f == graph.e_reverse[e])
		if fresh:
			started[e] = true
			out.append(_drive(e))
	for e: int in near:  # and one from every edge near by, for the turns the straightest way leaves out
		if not started.has(e):
			out.append(_drive(e))
	return out


func _drive(e: int) -> Array:
	var rows := []
	var gone := 0.0
	var used := {}
	while gone < DRIVE and e >= 0 and not used.has(e):
		used[e] = true
		var s := 0.0
		while s < graph.e_len[e]:
			var dir := graph.direction(e, s)
			var p := graph.point_at(e, s, graph.lane_offset(e, graph.e_lanes[e] - 1))
			rows.append([Vector3(p.x, graph.height(e, s), p.y), dir])
			s += STEP
		gone += graph.e_len[e]
		var last := graph.direction(e, graph.e_len[e] - 0.01)
		var next := -1
		var straight := -0.2
		for f in graph.node_out[graph.e_b[e]]:
			var turn := last.dot(graph.direction(f, 0.0))
			if f != graph.e_reverse[e] and turn > straight:
				straight = turn
				next = f
		e = next
	return rows


## [metres of the best drive, metres of all street] at each of VIEWS.
func _seen(at: Vector3, drives: Array) -> Array:
	var out := []
	for view in VIEWS:
		var best := 0.0
		var street := {}
		for rows: Array in drives:
			var m := 0.0
			for r: Array in rows:
				if _shown(r[0], r[1], at, view):
					m += STEP
					street[Vector3i((r[0] as Vector3).snapped(Vector3.ONE * 3.0)) + Vector3i(0, 0, int((r[1] as Vector2).angle() * 1.3) * 100000)] = true
			best = maxf(best, m)
		out.append_array([best, street.size() * STEP])
	return out


func _shown(car: Vector3, dir: Vector2, at: Vector3, view: float) -> bool:
	var ahead := Vector3(dir.x, 0.0, dir.y)
	if at.distance_squared_to(car) > 160.0 * 160.0:
		return false
	var b := Basis.from_euler(Vector3(deg_to_rad(-FollowCamera.DEFAULT_PITCH), atan2(-dir.x, -dir.y), 0.0))
	var size := view * 1.07
	var lead := minf(SPEED * FollowCamera.LEAD_TIME, size * FollowCamera.LEAD_MAX)
	var v := at - car - ahead * lead
	if absf(v.dot(b.x)) > size * ASPECT * 0.5 * MIDDLE or absf(v.dot(b.y)) > size * 0.5 * MIDDLE:
		return false
	fcam.peek_off = FollowCamera.peek_target(ahead * SPEED, false)
	lens.global_basis = b
	lens.size = size
	return fcam.shows(map, lens, car, at - Vector3.UP, 1.0)
