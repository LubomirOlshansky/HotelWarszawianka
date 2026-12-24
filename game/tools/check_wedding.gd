extends SceneTree
## The wedding quest's check (docs/design/wedding-quest.md; phase 1: the convoy, wedding_convoy.gd).
## Headless, on the committed lane graph with the race bench's map and the game's own traffic; a ghost
## driver that knows the way stands in for the player. Skipped without map/centrum.json.
## - W1 `pace`: never rises with the gap, whole when close, nothing past FAR;
## - W2 each leg of data/wedding.json lies on this map: its streets in order, its length, a grid of five;
## - W3 the convoy: with a slow, an average, a stopping, a lost and a vanished driver, and one who is at the stop
##   first, on the other carriageway, it gets to its stop
##   within the time marks, waits, never leaves a present driver behind, keeps its guests, and gives the
##   traffic back as it was.
##   godot --headless --path game --script res://tools/check_wedding.gd
## Prints "check_wedding: OK (...)" or the problems (exit 1). The bench: `-- --bench` prints a row a run
## (`--legs= --levels=1,3 --kinds= --seeds=1,2` pick rows, to run them side by side).

const RaceBench := preload("res://tools/race_bench.gd")
const Convoy := preload("res://scripts/wedding_convoy.gd")
const Traffic := preload("res://scripts/traffic.gd")
const Settings := preload("res://scripts/settings.gd")
const FollowCamera := preload("res://scripts/follow_camera.gd")

const DATA := "res://data/wedding.json"
const DT := 1.0 / 60.0
const LIMIT := 600.0
## The ghost's speed factor by driver (the race bench's: 1.0 keeps to the town's pace, 1.8 an average player).
const KINDS := {"slow": 1.0, "average": 1.8, "stops": 1.8, "lost": 1.8, "gone": 1.8, "back": 1.8}
const LENGTH := 0.03
## W3's drives: leg, driver, traffic level, the longest it may take (s). Busy is the hard one: the convoy
## thins it, and without that the first leg took up to six minutes.
const DRIVES := [
	["convoy1", "average", 3, 270.0],
	["convoy2", "slow", 3, 240.0],
	["convoy2", "stops", 1, 220.0],
	["convoy2", "lost", 1, 360.0],
	["convoy2", "gone", 1, 200.0],
	["convoy2", "back", 1, 160.0],
]
## The share of the way a driver who keeps up is with the leader, and the longest the leader is off screen.
const TOGETHER_LEAST := 0.85
const UNSEEN_MOST := 40.0
## A new player's view (m tall), closer than the camera's own default.
const VIEW := 40.0

var _bench: RaceBench
var _legs := {}
var _view := VIEW
var _yaw := 0.0
var _problems := 0
var _notes := PackedStringArray()


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_problems += 1
		print("  WRONG: %s" % what)


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	_bench = RaceBench.new()
	if not _bench.open(root):
		print("check_wedding: OK (skipped: %s)" % _bench.error)
		quit(0)
		return
	_legs = (JSON.parse_string(FileAccess.get_file_as_string(DATA)) as Dictionary)["legs"]
	if "--bench" in OS.get_cmdline_user_args():
		_rows()
		_bench.close()
		quit(0)
		return
	_pace()
	for id: String in _legs:
		_lies(id)
	_drives()
	_bench.close()
	if _problems == 0:
		print("check_wedding: OK (%s)" % " · ".join(_notes))
	else:
		print("check_wedding: %d problem(s)" % _problems)
	quit(0 if _problems == 0 else 1)


func _pace() -> void:
	var was := Convoy.pace(-50.0)
	_expect(was == 1.0 and Convoy.pace(Convoy.CLOSE - 0.1) == 1.0, "W1 the leader holds back from a player who keeps up")
	for m in range(-50, 200):
		var p := Convoy.pace(float(m))
		_expect(p <= was and p >= 0.0, "W1 the leader speeds up as the player falls behind, at %d m" % m)
		was = p
	_expect(Convoy.pace(Convoy.FAR + 0.1) == 0.0, "W1 the leader does not wait past FAR")


func _new_traffic(draw: int, level: int) -> Array:
	var graph := _bench.graph
	graph.clock = 0.0
	seed(draw)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = FollowCamera.DEFAULT_SIZE
	root.add_child(cam)
	var traffic := Traffic.new()
	root.add_child(traffic)
	traffic.setup(graph, _bench._map, cam, {})
	traffic._rng.seed = 2026 + draw
	traffic.set_process(false)
	traffic.set_physics_process(false)
	traffic.spawning = true
	traffic.density = Settings.TRAFFIC[level]
	return [traffic, cam]


func _lies(id: String) -> void:
	var leg: Dictionary = _legs[id]
	var world := _new_traffic(1, 0)
	var convoy := Convoy.new()
	convoy.setup(_bench.graph, world[0])
	_expect(convoy.lay(leg), "W2 %s does not lie on this map" % id)
	var said := float(leg["length"])
	_expect(absf(convoy.length - said) < said * LENGTH, "W2 %s: %.0f m, %.0f written down" % [id, convoy.length, said])
	var want: Array = leg["streets"]
	var at := 0
	for e in convoy.way():
		if at < want.size() and _bench.graph.e_name[e] == want[at]:
			at += 1
	_expect(at == want.size(), "W2 %s misses %s" % [id, want[at] if at < want.size() else ""])
	_expect(convoy.start(1) and convoy.guests.size() == Convoy.GUESTS, "W2 %s: no room for the convoy at the start" % id)
	var cars: Array = [convoy.lead] + convoy.guests
	for i in cars.size():
		for j in i:
			_expect(cars[i].pos.distance_to(cars[j].pos) > 5.0, "W2 %s: cars %d and %d stand in one another" % [id, j, i])
	for d: Traffic.Driver in [convoy.lead, convoy.guests[0]]:
		convoy._put(d, convoy.stop)
		_expect(d.dress == Traffic.DRESS_WEDDING and d.slips_lights, "W2 %s: a car put back in line loses its ribbons" % id)
	convoy.end()
	world[0].free()
	world[1].free()
	_notes.append("%s %.0f m" % [id, convoy.length])


## One drive of a leg: what happened.
func _drive(id: String, kind: String, level: int, draw: int) -> Dictionary:
	var graph := _bench.graph
	var leg: Dictionary = _legs[id]
	var world := _new_traffic(draw, level)
	var traffic: Traffic = world[0]
	var cam: Camera3D = world[1]
	var most := traffic.density_most
	var density := traffic.density
	var convoy := Convoy.new()
	convoy.setup(graph, traffic)
	convoy.lay(leg)
	# The town drives before the couple gets there.
	var ghost := convoy.test_driver(KINDS[kind])
	ghost.held = true
	_look(traffic, cam, ghost)
	for i in 300:
		traffic._process(DT)
	var there := traffic.drivers().size()
	convoy.start(draw)
	var said: Array[StringName] = []
	convoy.said = func(what: StringName) -> void: said.append(what)
	ghost.held = false
	var end := graph.nearest_node(Vector2(leg["to"][0], leg["to"][1]))
	var home: PackedFloat32Array = convoy._dist
	var other := graph.nearest_node(Vector2(-1100.0, 250.0))
	var away := graph.distances_to(other) if kind in ["lost", "gone"] else PackedFloat32Array()
	var r := {"t": 0.0, "max": 0.0, "still": 0.0, "unseen": 0.0, "guest": 0.0, "together": 0.0, "top": 0.0, "company": 0.0, "teleports": 0}
	var t := 0.0
	var off := false
	while t < LIMIT:
		ghost.held = kind == "stops" and t > 60.0 and t < 80.0
		if kind in ["lost", "gone"] and not off and t > 40.0 and (kind == "gone" or t < 65.0):
			off = true
			traffic.race_to(ghost, other, away)
		elif kind == "lost" and off and t > 65.0:
			off = false
			traffic.race_to(ghost, end, home)
		if kind == "back" and t > 40.0:
			if not off:
				off = true
				var at_stop := Vector2(convoy.stop_at.x, convoy.stop_at.z)
				var across := graph.snap(at_stop, 25.0, -graph.direction(convoy.stop[0], convoy.stop[2]), true, false, false, false, convoy.stop_at.y)
				_expect(not across.is_empty(), "W3 %s: no road back past the stop" % id)
				if not across.is_empty():
					traffic.teleport(ghost, across[0], across[1], across[2])
			ghost.held = true
		ghost.v_cap = convoy.manners(ghost)
		_look(traffic, cam, ghost)
		traffic._process(DT)
		var fwd := Vector2(-sin(ghost.yaw), -cos(ghost.yaw))
		convoy.tick(DT, ghost.pos, fwd)
		t += DT
		r["max"] = maxf(r["max"], convoy.gap)
		r["top"] = maxf(r["top"], convoy.lead.v)
		if convoy.state != Convoy.State.THERE:
			if convoy.lead.v < 0.5:
				r["still"] += DT
			if convoy.gap < Convoy.TOGETHER:
				r["together"] += DT
			if not convoy.lead.visible:
				r["unseen"] += DT
		var with := 0
		for d in convoy.guests:
			with += int(d.visible)
			r["guest"] = maxf(r["guest"], traffic.remaining(d) - convoy._my_left if convoy._my_left < INF else 0.0)
		r["company"] += with * DT
		if convoy.state == Convoy.State.THERE and not r.has("there"):
			r["there"] = t
		if convoy.state == Convoy.State.THERE and (kind == "gone" or convoy.gap < 30.0):
			break
	r["t"] = t
	r["length"] = convoy.length
	r["ribbon"] = convoy.ribbon
	r["hops"] = convoy.hops
	r["reseats"] = convoy.reseats
	r["said"] = said
	r["done"] = convoy.state == Convoy.State.THERE and t < LIMIT
	r["last"] = [convoy.lead.pos, convoy.lead.v, convoy.gap, convoy.state]
	convoy.end()
	r["cars"] = there
	r["given_back"] = traffic.density_most == most and traffic.density == density
	traffic.free()
	cam.free()
	return r


## The player's camera: turned with the car, a little ahead of it, at a new player's zoom (`--view=`).
func _look(traffic: Traffic, cam: Camera3D, ghost: Traffic.Driver) -> void:
	traffic.player_on_road = true
	traffic.player_pos = ghost.pos
	var fwd := Vector3(-sin(ghost.yaw), 0.0, -cos(ghost.yaw))
	traffic.player_vel = fwd * ghost.v
	cam.size = _view * (1.0 + FollowCamera.SPEED_ZOOM * ghost.v / 30.0)
	_yaw = lerp_angle(_yaw, ghost.yaw, 1.0 - exp(-2.0 * DT))
	var basis := Basis(Vector3.UP, _yaw) * Basis(Vector3.RIGHT, deg_to_rad(-FollowCamera.DEFAULT_PITCH))
	cam.global_transform = Transform3D(basis, ghost.pos + fwd * FollowCamera.LEAD_MAX * _view * ghost.v / 30.0 + basis.z * 150.0)


func _rows() -> void:
	_view = float(_picked("--view=", [VIEW])[0])
	var legs := _picked("--legs=", _legs.keys())
	for id: String in legs:
		for level: String in _picked("--levels=", ["1", "3"]):
			for kind: String in _picked("--kinds=", KINDS.keys()):
				for draw: String in _picked("--seeds=", ["1", "2", "3"]):
					var r := _drive(id, kind, int(level), int(draw))
					print("%-8s lvl%s %-8s s%s %s %5.1f s  %3.0f m  there %5.1f  together %3.0f%% ribbon %.2f  gap max %4.0f  still %4.1f unseen %4.1f  guest %4.0f seen %.1f  top %3.0f  hops %d reseats %d cars %d  %s%s" % [
							id, level, kind, draw, "ok  " if r["done"] else "LOST", r["t"], r["length"], r.get("there", -1.0), 100.0 * r["together"] / r["t"], r["ribbon"], r["max"],
							r["still"], r["unseen"], r["guest"], r["company"] / r["t"], r["top"] * 3.6, r["hops"], r["reseats"], r["cars"], " ".join(r["said"]), "" if r["done"] else str(r["last"])])


func _picked(flag: String, all: Array) -> Array:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(flag):
			return Array(a.trim_prefix(flag).split(","))
	return all


func _drives() -> void:
	for row: Array in DRIVES:
		var id: String = row[0]
		var kind: String = row[1]
		var r := _drive(id, kind, row[2], 1)
		var what := "W3 %s, %s driver" % [id, kind]
		_expect(r["done"] and r["t"] < row[3], "%s: %.0f s to the stop, %.0f allowed" % [what, r["t"], row[3]])
		_expect(r["given_back"], "%s: the traffic is not given back" % what)
		_expect(r["ribbon"] <= 1.0 and (kind == "gone" or r["ribbon"] > 0.4), "%s: ribbon %.2f" % [what, r["ribbon"]])
		_expect(Array(r["said"]).count(&"amber") <= 1, "%s: the amber joke more than once" % what)
		if kind in ["average", "slow"]:
			_expect(r["max"] < Convoy.FAR, "%s: left %.0f m behind" % [what, r["max"]])
			_expect(r["together"] > r["there"] * TOGETHER_LEAST, "%s: with the leader %.0f s of %.0f" % [what, r["together"], r["there"]])
			_expect(r["unseen"] < UNSEEN_MOST, "%s: the leader off screen %.0f s" % [what, r["unseen"]])
			_expect(not &"gone_on" in r["said"], "%s: the convoy drove on without a player who was there" % what)
		elif kind == "gone":
			_expect(&"wait" in r["said"] and &"gone_on" in r["said"], "%s: the convoy neither waited nor drove on" % what)
		elif kind == "stops":
			_expect(r["max"] < Convoy.FAR + 10.0, "%s: the leader went %.0f m on" % [what, r["max"]])
		_notes.append("%s %s %.0f s" % [id, kind, r["t"]])
