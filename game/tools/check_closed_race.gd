extends SceneTree
## The closed-city race's check (closed_course.gd, closed_race_session.gd; LaneGraph.close_streets and
## Traffic.refill; the overall plan of 2026-12-22, phase 0). Headless, on the committed lane graph with
## the race bench's map and the game's own traffic; skipped without map/centrum.json. For every course
## of data/closed_courses.json:
## - C1 it lies on this map: its points on junctions, the lap within LENGTH of the length written down;
## - C2 it is closed: with its streets shut nothing driven from the loop leaves it and nothing from
##   outside reaches it, by the graph's own searches; opened again the graph is as it was;
## - C3 every side street has its barrier line, clear of the loop's lanes, and the grid stands on them;
## - C4 the ruler: the metres left fall all the way round, never jump by a lap at a gate, a gate out of
##   order counts for nothing, and the race cannot be won by turning round over the line;
## - C5 races: every rival comes home on the loop alone, through every gate, in every lap; the town's
##   cars keep to the open streets; the order is one, and the times are the clock's.
##   godot --headless --path game --script res://tools/check_closed_race.gd
## Prints "check_closed_race: OK (...)" or the problems (exit 1). The bench: `-- --bench` races fields
## of 3, 5 and 7 against the race bench's test players over SEEDS draws and prints a row for each
## (`--levels=0,1,2 --fields=3,5,7 --kinds=average,pro` pick rows, to run them side by side).

const RaceBench := preload("res://tools/race_bench.gd")
const ClosedCourse := preload("res://scripts/closed_course.gd")
const Session := preload("res://scripts/closed_race_session.gd")
const Traffic := preload("res://scripts/traffic.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const RacePlanner := preload("res://scripts/race_planner.gd")
const Ladder := preload("res://scripts/ladder.gd")
const ClosedRace := preload("res://scripts/closed_race.gd")
const FollowCamera := preload("res://scripts/follow_camera.gd")

## The lap against the one written down (a share of it): more, and the course is another one, and its
## `version` must go up.
const LENGTH := 0.02
const DT := 1.0 / 60.0
const LIMIT := 420.0
const SEEDS := 6

var _bench: RaceBench
var _graph: LaneGraph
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
		print("check_closed_race: OK (skipped: %s)" % _bench.error)
		quit(0)
		return
	_graph = _bench.graph
	var bench := "--bench" in OS.get_cmdline_user_args()
	for row: Dictionary in ClosedCourse.table():
		var c: ClosedCourse = ClosedCourse.load_course(_graph, str(row["id"]))
		if bench:
			_rows(c)
			continue
		_lies(c, row)
		if c.error != "":
			continue
		_closed(c)
		_barred(c)
		_ruler(c)
		_races(c)
	_bench.close()
	if _problems == 0:
		print("check_closed_race: OK (%s)" % " · ".join(_notes))
	else:
		print("check_closed_race: %d problem(s)" % _problems)
	quit(0 if _problems == 0 else 1)


func _lies(c: ClosedCourse, row: Dictionary) -> void:
	_expect(c.error == "", "C1 %s" % c.error)
	var said := float(row["length"])
	_expect(absf(c.length - said) < said * LENGTH, "C1 %s: a lap of %.0f m, %.0f written down" % [c.id, c.length, said])
	_notes.append("%s %.0f m, %d streets shut" % [c.id, c.length, c.shut.size()])


func _closed(c: ClosedCourse) -> void:
	var was := _graph.e_shut.duplicate()
	var on: Dictionary[int, bool] = {}
	for e in c.edges:
		on[_graph.e_a[e]] = true
	_graph.close_streets(c.shut)
	for n in on:
		for e in _graph.node_out[n]:
			_expect(e in c.edges or _graph.closed.has(e), "C2 %s: %s (edge %d) leaves the course" % [c.id, _graph.e_name[e], e])
	# Off the course nothing finds a way to the line; on it everything does.
	var dist := _graph.distances_to(c.line_node, INF, false)
	var leaks := 0
	for n in dist.size():
		if dist[n] < INF and not on.has(n):
			leaks += 1
	_expect(leaks == 0, "C2 %s: %d junctions off the course reach it" % [c.id, leaks])
	for n in on:
		_expect(dist[n] < c.length, "C2 %s: junction %d of the course does not reach the line" % [c.id, n])
	_graph.open_streets()
	_expect(_graph.e_shut == was and _graph.closed.is_empty(), "C2 %s: the streets are not as they were once opened" % c.id)


func _barred(c: ClosedCourse) -> void:
	var barred: Dictionary[int, bool] = {}
	for b in c.barriers:
		barred[b["edge"]] = true
		if _graph.e_reverse[b["edge"]] >= 0:
			barred[_graph.e_reverse[b["edge"]]] = true
		_expect(c.from_loop(b["at"]) > 0.0, "C3 %s: the barrier on %s stands on the course" % [c.id, _graph.e_name[b["edge"]]])
	for e in c.shut:
		var r := _graph.e_reverse[e]
		_expect(barred.has(e) or (r >= 0 and r in c.edges), "C3 %s: no barrier on %s (edge %d)" % [c.id, _graph.e_name[e], e])
	for g: Array in c.grid(ClosedRace.FIELD.size() + 1):
		var p := c.pose(g).origin
		_expect(g[0] == c.edges[-1] and c.from_loop(Vector2(p.x, p.z)) < 0.0, "C3 %s: a grid place is off the start's street" % c.id)


func _ruler(c: ClosedCourse) -> void:
	var s := Session.new()
	s.lay(c, null, _bench.planner, _bench.cuts)
	var x := s.enter("walker")
	var before := x.left + 1.0
	var gates := 0
	var laps := 0
	var m := 0.0
	while m < c.length * c.laps + 20.0 and not x.home:
		s.clock = m
		var p := c.pose(c.spot(m)).origin
		var got := s.drive(x, p)
		gates += int(got == "gate")
		laps += int(got == "lap")
		_expect(x.left < before + 25.0, "C4 %s: %.0f m left after %.0f at %.0f m" % [c.id, x.left, before, m])
		before = x.left
		m += 4.0
	_expect(x.home and gates == c.gate_nodes.size() * c.laps and laps == c.laps - 1 and x.laps.size() == c.laps,
			"C4 %s: driven round: home %s, %d gates, %d laps" % [c.id, x.home, gates, x.laps.size()])
	# Round the wrong way a lap is worth the one gate that was next, and to and fro over the line nothing.
	var y := s.enter("cheat")
	for k in 3 * int(c.length / 4.0):
		s.drive(y, c.pose(c.spot(-4.0 * k)).origin)
	_expect(not y.home and y.leg <= 3, "C4 %s: the wrong way round took %d gates" % [c.id, y.leg])
	var z := s.enter("shuttle")
	for k in 200:
		s.drive(z, c.pose(c.spot(20.0 * sin(k * 0.3))).origin)
	_expect(not z.home and z.leg == 0 and z.laps.is_empty(), "C4 %s: to and fro over the line counted" % c.id)


func _races(c: ClosedCourse) -> void:
	for field: int in [3, 7]:
		var r := race(c, field, "average", 1, 1)
		_expect(r["home"] == field, "C5 %s: %d of %d rivals home" % [c.id, r["home"], field])
		_expect(r["strayed"] == 0, "C5 %s: a rival drove off the course %d times" % [c.id, r["strayed"]])
		_expect(r["town_shut"] == 0, "C5 %s: a town car turned into a shut street %d times" % [c.id, r["town_shut"]])
		_expect(r["town"] > 0, "C5 %s: no town car was on the course" % c.id)
		_expect(r["places"], "C5 %s: the places are not one to %d in the order of the times" % [c.id, field + 1])
		_notes.append("%d rivals home in %.0f to %.0f s, the test player %.0f m from home a minute later" % [field, r["first"], r["last"], r["player_left"]])


## One race headless: `field` rivals, test player `kind` (race_bench.gd; "none"), traffic level, draw.
func race(c: ClosedCourse, field: int, kind: String, level: int, draw: int) -> Dictionary:
	seed(draw)
	_graph.clock = 0.0
	_graph.close_streets(c.shut)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = FollowCamera.DEFAULT_SIZE
	root.add_child(cam)
	var traffic: Node3D = Traffic.new()
	traffic.active_recovery = true
	traffic.commit_preview = true
	root.add_child(traffic)
	traffic.setup(_graph, _bench._map, cam, {})
	traffic.set_process(false)
	traffic.set_physics_process(false)
	traffic.crazy_target = 0
	traffic.spawning = level > 0
	traffic.density = ClosedRace.Settings.TRAFFIC[level]
	traffic._rng.seed = 2026 + draw
	var s := Session.new()
	s.lay(c, traffic, _bench.planner, _bench.cuts)
	var spots := c.grid(field + 1)
	for k in field:
		var row: Dictionary = ClosedRace.FIELD[k]
		var d = traffic.add_car(spots[k][0], spots[k][1], spots[k][2], int(row["shape"]), row["paint"])
		d.held = true
		s.enter_racer(d, str(row["club"]), Ladder.club(row["club"]), Ladder.CLUB_PACE,
				{"top": Ladder.class_top(0, 0), "dice": hash("%d/%d" % [k, draw]), "from": spots[k][0]})
	var mine: Array = spots[field]
	var ghost = null
	var me: Session.Entrant = null
	if kind != "none":
		ghost = traffic.add_ghost(mine[0], mine[1], mine[2])
		ghost.held = true
		me = s.enter("player")
	s.prepare()
	traffic.turned_back.connect(func(d) -> void: s.turned_back(d))
	traffic.hop_refused.connect(func(d) -> void: s.hop_refused(d))
	var out := {"home": 0, "strayed": 0, "town_shut": 0, "town": 0, "leads": 0, "player": -1.0, "reset": 0}
	var t := -2.0
	var tick := 0.0
	var leader: Session.Entrant = null
	var most := 0
	var late := LIMIT
	while t < LIMIT:
		var focus: Vector3 = ghost.pos if ghost != null else s.order()[0].racer.d.pos
		traffic.player_on_road = ghost != null
		traffic.player_pos = focus if ghost != null else Vector3(9000, 0, 9000)
		traffic.player_vel = Vector3(-sin(ghost.yaw), 0.0, -cos(ghost.yaw)) * ghost.v if ghost != null else Vector3.ZERO
		_bench._look(cam, focus)
		if t < 0.0 and t + DT >= 0.0:
			for r in s.racers:
				r.d.held = false
				s.start(r)
			if ghost != null:
				ghost.held = false
				_arm(traffic, s, c, ghost, me, kind)
		var u0 := Time.get_ticks_usec()
		s.plan_tick(t < 0.0)
		if t >= 0.0:
			s.advance(t)
			if me != null and s.drive(me, ghost.pos) == "gate":
				_arm(traffic, s, c, ghost, me, kind)
			tick -= DT
			if tick <= 0.0:
				tick = 0.2
				s.rank(me.left if me != null else INF)
				var now := s.order()[0]
				if now != leader:
					out["leads"] += 1
					leader = now
			s.signals(DT, true)
		if t >= 0.0:
			most = maxi(most, Time.get_ticks_usec() - u0)
		traffic._process(DT)
		t += DT
		for r in s.racers:
			if r.started and not r.home and not r.d.edge in c.edges:
				out["strayed"] += 1
		for d in traffic.drivers():
			if not d.persistent and not d.ghost:
				if _graph.closed.has(d.edge):
					out["town_shut"] += 1
				elif d.edge in c.edges:
					out["town"] += 1
		if s.racers.all(func(r: Session.Racer) -> bool: return r.home):
			if me == null or me.home or t > late:
				break
			late = minf(late, t + ClosedRace.LATE)
	var times: Array[float] = []
	var list := s.order()
	out["places"] = true
	for i in list.size():
		out["places"] = out["places"] and (not list[i].home or list[i].place == i + 1) and (i == 0 or list[i].time >= list[i - 1].time or not list[i].home)
		if list[i].racer != null:
			out["home"] += int(list[i].home)
			times.append(list[i].time if list[i].home else INF)
	times.sort()
	out["first"] = times[0]
	out["last"] = times[-1]
	out["times"] = times
	out["most_usec"] = most
	if me != null:
		out["player_left"] = me.left
		out["player"] = me.time if me.home else INF
		out["place"] = me.place if me.home else field + 1
	for x in s.entrants:
		if not x.home and x.racer != null:
			var d = x.racer.d
			print("  not home: %s on edge %d %s at %.0f, %.0f m left, v %.1f, still %.0f s, next %d, commit %s, recovery failed %s" % [x.name, d.edge,
					_graph.e_name[d.edge], d.s, x.left, d.v, d.still, d.next_edge, d.commit != null, Session.recovery_failed(x.racer)])
	s.end()
	traffic.free()
	cam.free()
	_graph.open_streets()
	return out


func _arm(traffic: Node3D, s: Session, c: ClosedCourse, ghost, me: Session.Entrant, kind: String) -> void:
	var node := c.leg_node(me.leg)
	var dist := _graph.distances_to(node, INF, false)
	if kind == "pro":
		_bench._arm_pro(traffic, ghost, node, dist, {}, null)
	else:
		_bench._arm_player(traffic, ghost, kind, node, dist, dist, {})


func _arg(key: String, other: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--%s=" % key):
			return a.get_slice("=", 1)
	return other


func _rows(c: ClosedCourse) -> void:
	print("closed race bench: %s, %d laps of %.0f m, %d draws a row" % [c.id, c.laps, c.length, SEEDS])
	for level: int in Array(_arg("levels", "0,1,2").split(",")).map(func(t: String) -> int: return int(t)):
		for field: int in Array(_arg("fields", "3,5,7").split(",")).map(func(t: String) -> int: return int(t)):
			for kind: String in _arg("kinds", "average,pro").split(","):
				var wins := 0
				var places := 0.0
				var player := 0.0
				var first := 0.0
				var last := 0.0
				var leads := 0
				var home := 0
				var most := 0
				for draw in SEEDS:
					var r := race(c, field, kind, level, draw + 1)
					wins += int(r["place"] == 1)
					places += r["place"]
					player += r["player"]
					first += r["first"]
					last += r["last"]
					leads += r["leads"]
					home += r["home"]
					most = maxi(most, r["most_usec"])
				print("traffic %d · %d rivals · %-8s wins %d/%d, place %.1f, %.1f s; rivals %.1f to %.1f s, %d/%d home; %.1f leaders; session %.2f ms at most" % [
						level, field, kind, wins, SEEDS, places / SEEDS, player / SEEDS, first / SEEDS, last / SEEDS, home, field * SEEDS, leads / float(SEEDS), most / 1000.0])
