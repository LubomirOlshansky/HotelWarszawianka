extends SceneTree
## Police get through the town's traffic (F 2026-12-22, package A item 1): a chaser with its lights
## on is let past, on the real map's lane graph with the real traffic (traffic.gd, siren_way.gd) and
## the chase's own route rule (police/chase_route.gd), without the city.
##   godot --headless --path game --script res://tools/check_siren_way.gd [-- --trace] [--only=NAME]
## What must stay true:
## - W1 (Hoża, one lane one way) and W2 (Wybrzeże Kościuszkowskie, one lane each way): with town
##   cars in front the chaser passes them all, no slower than PACE_LEAST on average, and never
##   drives through one.
## - W3: with the oncoming lane busy as well it still gets on, and touches nobody.
## - W4 (three lanes, a car in each): it goes through between them.
## - W6 (Hoża, a standing queue): it gets past that too.
## - W7 (Hoża): so does a police car that searches, or any other siren, on the town's own driver.
## - W8 (Wybrzeże, one lane each way): its lights go off beside the car it passes, on the oncoming
##   side: it goes back to its own lane and stays there, and touches nobody.
## - OFF (the switch, traffic.gd SIREN_WAY false): town cars slow down but none pulls over, and the
##   chaser takes no way between them.
## - In all of them the town's cars stay on their road while they make way, and are back in their
##   lane after.
## - T1, T2 (two avenues with a strip between the carriageways) and T3 (one lane each way): the
##   player goes back on the other side: the chaser turns round before it is TURN_GAP behind.

const RaceBench := preload("res://tools/race_bench.gd")
const Traffic := preload("res://scripts/traffic.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const ChaseRoute := preload("res://scripts/police/chase_route.gd")
const PoliceUnit := preload("res://scripts/police/police_unit.gd")

const DT := 1.0 / 60.0
## The chaser's mean speed past the cars (m/s): behind them it did 4.7 to 5 (17-18 km/h).
const PACE_LEAST := 9.0
## The most a chaser falls behind while it turns round (m; the chase becomes a search at 100).
const TURN_GAP := 100.0

var _bench
var _bad := PackedStringArray()
var _trace := false


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a == "--trace":
			_trace = true
		elif a.begins_with("--only="):
			only = a.trim_prefix("--only=")
	_bench = RaceBench.new()
	if not _bench.open(root):
		print("check_siren_way: %s" % _bench.error)
		quit(1)
		return
	for name in ["W1", "W2", "W3", "W4", "W6", "W7", "W8", "OFF", "T1", "T2", "T3"]:
		if only == "" or only == name:
			call("_" + name.to_lower())
	_bench.close()
	for b in _bad:
		print("  FAIL %s" % b)
	print("check_siren_way: %s" % ("OK" if _bad.is_empty() else "%d problems" % _bad.size()))
	quit(0 if _bad.is_empty() else 1)


func _expect(ok: bool, what: String) -> void:
	print("  %s %s" % ["ok  " if ok else "BAD ", what])
	if not ok:
		_bad.append(what)


## The street through `at` heading `way`: [edge, lane, s].
func _street(at: Vector2, way: Vector2) -> Array:
	return _bench.graph.snap(at, 12.0, way.normalized())


func _town() -> Array:
	_bench.graph.clock = 0.0
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 60.0
	root.add_child(cam)
	var traffic: Node3D = Traffic.new()
	root.add_child(traffic)
	traffic.setup(_bench.graph, _bench._map, cam, {})
	traffic.set_process(false)
	traffic.set_physics_process(false)
	traffic.spawning = false
	traffic.crazy_target = 0
	return [traffic, cam]


## A chaser at `s` of edge e, armed as the game arms it, sent to the end of the street with the
## player's car standing in for a car far down it.
func _chaser(traffic: Node3D, e: int, s: float) -> Array:
	var graph: LaneGraph = _bench.graph
	var d = traffic.add_police(e, 0, s)
	d.v = 12.0
	var route := ChaseRoute.new()
	route.setup(graph, traffic, _bench.planner)
	traffic.turned_back.connect(func(who) -> void: route.turned_back(who))
	traffic.hop_refused.connect(func(who) -> void: route.hop_refused(who))
	PoliceUnit.arm_chase(d, traffic, route, RaceBench.PLAYER_TOP * PoliceUnit.CHASE_SHARE)
	route.send(d, graph.e_b[e])
	return [d, route]


func _look(cam: Camera3D, at: Vector3) -> void:
	_bench._look(cam, at)


func _touch(a, b) -> bool:
	return Traffic._sat(Vector2(-sin(a.yaw), -cos(a.yaw)), a.length, a.size.x, Vector2(-sin(b.yaw), -cos(b.yaw)), b.length, b.size.x,
			Vector2(b.pos.x - a.pos.x, b.pos.z - a.pos.z), -0.05)


## Drives one chaser past `cars` ([lane, metres ahead of it] each; `oncoming` the same on the
## road the other way, by metres ahead) on street `st` until it is past them all or `limit` s.
func _pass(name: String, at: Vector2, way: Vector2, cars: Array, oncoming: Array, limit: float, held := false, searching := false) -> void:
	var graph: LaneGraph = _bench.graph
	var st := _street(at, way)
	if st.is_empty():
		_expect(false, "%s: no street at %s" % [name, at])
		return
	var e: int = st[0]
	var t := _town()
	var traffic: Node3D = t[0]
	var s0 := graph.e_s0[e] + 2.0
	var town: Array = []
	for c: Array in cars:
		var o = traffic.add_car(e, c[0], s0 + c[1], 0, Color.WHITE)
		o.v = 0.0 if held else 8.0
		o.held = held
		town.append(o)
	var rev := graph.e_reverse[e]
	var other: Array = []
	for m: float in oncoming:
		var o = traffic.add_car(rev, 0, graph.e_len[e] - s0 - m, 0, Color.WHITE)
		o.v = 8.0
		other.append(o)
	var c := _chaser(traffic, e, s0)
	var d = c[0]
	var route = c[1]
	if searching:
		# (police_unit.gd `_racer(false)`: out of the chase's session, its lights still on.)
		route.leave(d)
		PoliceUnit.racer_mode(d, false)
		d.chase = false
	traffic.player_on_road = false
	var time := 0.0
	var passed_at := -1.0
	var touched := 0
	var widest := -INF
	var from: Vector3 = d.pos
	var way_m := 0.0
	while time < limit and passed_at < 0.0 and d.edge == e:
		_look(t[1], d.pos)
		route.frame()
		var was: Vector3 = d.pos
		traffic._process(DT)
		time += DT
		way_m += was.distance_to(d.pos)
		for o in town + other:
			if o.active and _touch(d, o):
				touched += 1
				if _trace:
					print("    %s touch t %.2f chaser s %.1f lat %.2f yaw %.2f | car s %.1f off %.2f yaw %.2f" % [name, time, d.s, traffic._lat_of(d, e), d.yaw, o.ls, o.off, o.yaw])
			if o.active and not o.in_conn:
				var oe: int = o.edge
				var edge := maxf(absf(graph.lane_offset(oe, 0) - graph.e_lw[oe] * 0.5), absf(graph.lane_offset(oe, graph.e_lanes[oe] - 1) + graph.e_lw[oe] * 0.5))
				widest = maxf(widest, absf(o.off) + o.size.x * 0.5 - edge)
		var ahead := false
		for o in town:
			if o.active and o.edge == e and o.ls > d.ls:
				ahead = true
		if not ahead:
			passed_at = time
		if _trace and fmod(time, 0.5) < DT:
			var line := "    %s t %.1f chaser s %.0f v %.1f off %.2f swerve %.2f pass %.1f |" % [name, time, d.s, d.v, d.off, d.swerve, d.pass_t]
			for o in town + other:
				line += " %.0f/%.1f/%.2f" % [o.ls if o.edge == e else graph.e_len[e] - o.ls, o.v, o.off]
			print(line)
	var pace := way_m / maxf(time, 0.01)
	_expect(passed_at >= 0.0 and d.edge == e, "%s: %s lw %.1f x%d, past %d cars in %.1f s" % [name, graph.e_name[e], graph.e_lw[e], graph.e_lanes[e], town.size(), passed_at])
	_expect(pace >= PACE_LEAST, "%s: at %.0f km/h on average" % [name, pace * 3.6])
	_expect(touched == 0, "%s: %d frames into another car" % [name, touched])
	_expect(widest <= 0.05, "%s: a car making way reached %.2f m over its road's edge" % [name, widest])
	# ... and back in their lanes once it is gone.
	traffic.remove(d)
	for i in 480:
		traffic._process(DT)
	var out := 0
	for o in town + other:
		if o.active and not o.in_conn and absf(o.off - graph.lane_offset(o.edge, o.lane)) > 0.05:
			out += 1
	_expect(out == 0, "%s: %d cars still out of their lane 8 s later" % [name, out])
	traffic.free()
	t[1].free()


func _w1() -> void:
	_pass("W1", Vector2(-1126.5, 1021.3).lerp(Vector2(-844.8, 920.0), 0.3), Vector2(281.7, -101.3), [[0, 25.0], [0, 38.0], [0, 60.0]], [], 25.0)


func _w2() -> void:
	_pass("W2", Vector2(71.0, -1078.2).lerp(Vector2(170.8, -955.7), 0.3), Vector2(99.8, 122.5), [[0, 20.0], [0, 33.0]], [], 20.0)


func _w3() -> void:
	_pass("W3", Vector2(71.0, -1078.2).lerp(Vector2(170.8, -955.7), 0.3), Vector2(99.8, 122.5), [[0, 20.0], [0, 33.0]], [60.0, 80.0, 105.0, 130.0], 20.0)


func _w4() -> void:
	_pass("W4", Vector2(161.9, -1057.4).lerp(Vector2(-44.2, -1244.9), 0.3), Vector2(-206.1, -187.5), [[0, 25.0], [1, 25.0], [2, 26.0], [0, 40.0], [1, 39.0], [2, 41.0]], [], 25.0)


## A queue standing in a street of one lane (`held`: it cannot roll on): it edges over, and the
## chaser goes by it.
func _w6() -> void:
	_pass("W6", Vector2(-1126.5, 1021.3).lerp(Vector2(-844.8, 920.0), 0.3), Vector2(281.7, -101.3), [[0, 60.0], [0, 67.0], [0, 74.0], [0, 81.0]], [], 25.0, true)


## The player's car has crossed to the other carriageway and drives back the way it came: the
## chaser, on the first one, comes round after it. `at` and `way`: the chaser's street and its way;
## `over`: a point of the other carriageway.
func _w7() -> void:
	_pass("W7", Vector2(-1126.5, 1021.3).lerp(Vector2(-844.8, 920.0), 0.3), Vector2(281.7, -101.3), [[0, 25.0], [0, 38.0], [0, 60.0]], [], 25.0, false, true)


func _w8() -> void:
	var graph: LaneGraph = _bench.graph
	var st := _street(Vector2(71.0, -1078.2).lerp(Vector2(170.8, -955.7), 0.3), Vector2(99.8, 122.5))
	var e: int = st[0]
	var t := _town()
	var traffic: Node3D = t[0]
	var s0 := graph.e_s0[e] + 2.0
	var o = traffic.add_car(e, 0, s0 + 20.0, 0, Color.WHITE)
	o.v = 8.0
	var c := _chaser(traffic, e, s0)
	var d = c[0]
	traffic.player_on_road = false
	c[1].leave(d)
	PoliceUnit.racer_mode(d, false)
	d.chase = false
	var time := 0.0
	var off_at := -1.0
	var aside := 0.0
	var back_at := -1.0
	var touched := 0
	while time < 15.0 and d.edge == e and not d.in_conn:
		_look(t[1], d.pos)
		traffic._process(DT)
		time += DT
		var out: float = absf(d.off - graph.lane_offset(e, d.lane))
		if off_at < 0.0 and d.way_t > 0.0 and out > 0.5 and absf(o.ls - d.ls) < 2.0:
			off_at = time
			aside = out
			traffic.set_lights(d, false)
		if off_at >= 0.0:
			if out < 0.05 and back_at < 0.0:
				back_at = time - off_at
			elif out > 0.3 and back_at >= 0.0:
				back_at = INF  # (out again with no siren)
		if o.active and _touch(d, o):
			touched += 1
	_expect(off_at >= 0.0, "W8: its lights went off %.1f m out of its lane, beside the car" % aside)
	_expect(back_at >= 0.0 and back_at < 5.0, "W8: back in its lane %.1f s later, to stay" % back_at)
	_expect(touched == 0, "W8: %d frames into the other car" % touched)
	traffic.free()
	t[1].free()


func _off() -> void:
	var st := _street(Vector2(-1126.5, 1021.3).lerp(Vector2(-844.8, 920.0), 0.3), Vector2(281.7, -101.3))
	var t := _town()
	var traffic: Node3D = t[0]
	traffic.siren_way = false
	var s0: float = _bench.graph.e_s0[st[0]] + 2.0
	var o = traffic.add_car(st[0], 0, s0 + 20.0, 0, Color.WHITE)
	o.v = 8.0
	var d = _chaser(traffic, st[0], s0)[0]
	traffic.player_on_road = false
	var gave_way := false
	var smart := false
	for i in 600:
		_look(t[1], d.pos)
		traffic._process(DT)
		gave_way = gave_way or o.yield_t > 0.0
		smart = smart or o.aside != 0.0 or d.way_t > 0.0
	_expect(gave_way and not smart, "OFF: the car slows down for the siren (%s), nobody pulls over or drives between (%s)" % [gave_way, not smart])
	traffic.free()
	t[1].free()


func _turn(name: String, at: Vector2, way: Vector2, over: Vector2, to: Vector2, limit: float) -> void:
	var graph: LaneGraph = _bench.graph
	var st := _street(at, way)
	var ot := _street(over, -way)
	if st.is_empty() or ot.is_empty() or st[0] == ot[0]:
		_expect(false, "%s: no two carriageways at %s" % [name, at])
		return
	var t := _town()
	var traffic: Node3D = t[0]
	var ghost = traffic.add_ghost(ot[0], 0, ot[2])
	ghost.speed_factor = 1.2
	traffic.race_to(ghost, graph.nearest_node(to), graph.distances_to(graph.nearest_node(to)))
	var d = traffic.add_police(st[0], 0, st[2])
	d.v = 14.0
	var route := ChaseRoute.new()
	route.setup(graph, traffic, _bench.planner)
	traffic.turned_back.connect(func(who) -> void: route.turned_back(who))
	traffic.hop_refused.connect(func(who) -> void: route.hop_refused(who))
	PoliceUnit.arm_chase(d, traffic, route, RaceBench.PLAYER_TOP * PoliceUnit.CHASE_SHARE)
	route.ask(d)
	var time := 0.0
	var turned := -1.0
	var most := 0.0
	var street := -1
	while time < limit and turned < 0.0:
		_look(t[1], ghost.pos)
		traffic.player_on_road = true
		traffic.player_pos = ghost.pos
		traffic.player_vel = Vector3(-sin(ghost.yaw), 0.0, -cos(ghost.yaw)) * ghost.v
		var p := Vector2(ghost.pos.x, ghost.pos.z)
		if fmod(time, 0.2) < DT:
			var hit := ChaseRoute.player_street(graph, p, Vector2(-sin(ghost.yaw), -cos(ghost.yaw)), ghost.v)
			street = int(hit[0]) if not hit.is_empty() else -1
			route.perceive(street, p)
		var who = route.next([d], time)
		if who != null:
			route.routed(who, time)
			var node := ChaseRoute.goal_of(graph, street, p)
			if node >= 0:
				route.send(who, node)
		route.frame()
		traffic._process(DT)
		time += DT
		var gap: float = d.pos.distance_to(ghost.pos)
		most = maxf(most, gap)
		if _trace and fmod(time, 1.0) < DT:
			print("    %s t %.0f chaser e%d %s s %.0f/%.0f v %.1f back %d conn %s next e%d | player e%d s %.0f v %.1f gap %.0f" % [name, time, d.edge, graph.e_name[d.edge],
					d.s, graph.e_len[d.edge], d.v, d.back, d.in_conn, d.next_edge, ghost.edge, ghost.s, ghost.v, gap])
		if not d.in_conn and d.back == 0 and graph.direction(d.edge, d.s).dot(-way.normalized()) > 0.5 and time > 1.0:
			turned = time
	_expect(turned >= 0.0 and most < TURN_GAP, "%s: %s, turned round after %.1f s, at most %.0f m behind" % [name, graph.e_name[st[0]], turned, most])
	traffic.free()
	t[1].free()


func _t1() -> void:
	_turn("T1", Vector2(161.9, -1057.4).lerp(Vector2(-44.2, -1244.9), 0.2), Vector2(-206.1, -187.5), Vector2(18.3, -1154.2).lerp(Vector2(152.9, -1046.5), 0.4), Vector2(822.8, -319.8), 30.0)


func _t2() -> void:
	_turn("T2", Vector2(-1182.0, -449.0), Vector2(69.4, 187.2), Vector2(-1133.0, -371.0), Vector2(-1313.2, -785.6), 30.0)


## One lane each way: a turn in the street.
func _t3() -> void:
	_turn("T3", Vector2(71.0, -1078.2).lerp(Vector2(170.8, -955.7), 0.3), Vector2(99.8, 122.5), Vector2(170.8, -955.7).lerp(Vector2(71.0, -1078.2), 0.5), Vector2(-44.2, -1244.9), 30.0)
