extends SceneTree
## Kebabulo's race back from the Palm to KEBAB U KEMALA (tajny_klient.gd chapter 3; F's playtest
## 2026-12-03: "Kebabulo on the race is too slow, waits at the roundabout for other cars, and
## instead of going straight to the kebab he takes the turns properly"). Headless, from the
## committed map (map/centrum.json), with the race bench's world (tools/race_bench.gd: the real
## traffic.gd and race_session.gd, no city), and Kebabulo added exactly as the game adds him
## (tajny_klient.gd `add_kebabulo`, `race_finish`):
##   1. the finish: Kemal's door is on the south carriageway of Aleje Jerozolimskie and Kebabulo
##      comes west on the north one; the finish circle (`race_finish`) reaches the north
##      carriageway, so the race's `ends` hold a westbound road and a car level with the shop
##      there is home (RaceSession.home_at), the player's car as much as his;
##   2. his profile is a racer's, not Janusz's gentle day: KEBABULO_RACER knows every shortcut, his
##      share of the class top is at least RACER_SHARE, and his nerve in a queue (`knot`,
##      `cross_wait`) is far under the town's RACE_KNOT_LAST and RACE_CROSS_WAIT;
##   3. the race on clear roads: home in under CLEAR_MOST s, never through Żelazna (the U-turn
##      280 m past the shop; before the fix 96.8 s with it);
##   4. the race in the game's own traffic (Settings Low and Busy): home in under LOW_MOST /
##      BUSY_MOST s, no stand longer than STAND_MOST outside a red, tram or walker yield
##      (a yield pauses that count, it does not clear it), no single yield longer than any red
##      (EXCUSE_MOST),
##      and no drive-through by the race bench's measure. The view follows him through the town's real cars.
##   5. a different road home (fun-drives lane A, F 2026-12-10): `way_home` sends the race through
##      Plac Trzech Krzyży, whose road is at most HOME_LONGER times the direct one and repeats fewer
##      metres of the drive there; Kebabulo really drives through the checkpoint and home, the
##      metres he drives within REPEAT_R m of the drive there fall against the direct race, his
##      clear-road time is at most VIA_TIME_MOST times the direct race's (the limits of 3 and 4 are
##      the direct race's times VIA_TIME_MOST), and the race's metres left (`left_by_road`: through
##      the checkpoint, then to the finish) run on across the checkpoint and end at the finish.
## About 40 s. Prints "check_kebabulo_race: OK (...)" or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_kebabulo_race.gd [-- --trace]

const RaceBench := preload("res://tools/race_bench.gd")
const Traffic := preload("res://scripts/traffic.gd")
const Ladder := preload("res://scripts/ladder.gd")
const RaceSession := preload("res://scripts/race_session.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const TajnyKlient := preload("res://scripts/tajny_klient.gd")
const Storefronts := preload("res://scripts/storefronts.gd")
const Notebook := preload("res://scripts/notebook.gd")
const Settings := preload("res://scripts/settings.gd")
const FollowCamera := preload("res://scripts/follow_camera.gd")

const DT := 1.0 / 60.0
const PORSZA := Vector3(1.85, 1.3, 4.4)
## The race's limits (see the header); before the fix: clear 96.8 s, Low 100.6 s with an 18.7 s stand.
const CLEAR_MOST := 75.0
const LOW_MOST := 100.0
const BUSY_MOST := 190.0
const STAND_MOST := 8.0
## The longest red a two-group light shows (amber + all red + the other axis's green and
## amber), plus a second: a yield that lasts longer is not a traffic control.
const EXCUSE_MOST := LaneGraph.CYCLE - LaneGraph.GREEN_TIME + 1.0
const RACER_SHARE := 0.85
const TIME_LIMIT := 300.0
## The U-turn's street.
const UTURN := "Żelazna"
## The road home through the checkpoint against the direct race, on clear roads (time).
const VIA_TIME_MOST := 1.6
## The race's metres left (`left_by_road`: the places and "the last stretch") may change this much
## as the checkpoint is passed (the first leg's road plus the course after it, against the last leg's).
const LEFT_JUMP := 40.0

var _problems: Array[String] = []
var _trace := false


## Hunt 14 Dec B02: the stop assist must not brake the race car towards the finish.
func _no_assist_in_race() -> void:
	var tk: Object = TajnyKlient.new()
	tk._target = Vector3(10.0, 0.0, 10.0)
	tk.stage = TajnyKlient.Stage.TO_PALM
	if tk.stop_spot() != Vector3(10.0, 0.0, 10.0):
		_problems.append("the stop assist keeps its ring on the way to the Palm")
	tk.stage = TajnyKlient.Stage.RACE
	if tk.stop_spot() != Vector3.INF:
		_problems.append("the stop assist brakes the race car towards the finish (hunt 14 Dec B02)")
	tk.free()


func _initialize() -> void:
	_no_assist_in_race()
	await process_frame
	_trace = "--trace" in OS.get_cmdline_user_args()
	var b := RaceBench.new()
	if not b.open(root):
		print("check_kebabulo_race: SKIP (%s)" % b.error)
		quit(0)
		return
	var g := b.graph
	var finish := race_kerb(g, b._data["origin"])
	if finish.is_empty():
		_fail("no road at Kemal's door")
		_end(b, "")
		return
	var fe: int = finish["edge"]
	var fs: float = finish["s"]
	var ring: Vector2 = finish["ring"]
	var node: int = g.e_b[fe]
	var at := TajnyKlient.race_finish(g, ring, fe, fs)

	# 1. The finish reaches the other carriageway.
	var probe := RaceSession.new()
	probe.setup(g, null, b.planner, b.cuts)
	probe.course(PackedInt32Array([node]), at, RaceSession.FINISH_RADIUS)
	var across := -1
	for e: int in probe.ends:
		if g.direction(e, probe.ends[e].x).dot(g.direction(fe, fs)) < -0.7:
			across = e
	if at.distance_to(ring) < 1.0 or across < 0:
		_fail("the finish does not reach Aleje Jerozolimskie's north carriageway (centre %.1f m from the kerb ring, roads through it: %s)" % [at.distance_to(ring), probe.ends.keys()])
	else:
		var mid: float = (probe.ends[across].x + probe.ends[across].y) * 0.5
		for lane in g.e_lanes[across]:
			var p := g.point_at(across, mid, g.lane_offset(across, lane))
			if not RaceSession.home_at(g, Vector3(p.x, g.height(across, mid), p.y), Vector3(at.x, 0.0, at.y), probe.ends):
				_fail("a car level with the shop in lane %d of the north carriageway is not home" % lane)

	# 2. A racer's profile.
	var k: Dictionary = Ladder.KEBABULO_RACER
	if float(k["cuts"]) < 1.0 or float(k["yards"]) < 1.0:
		_fail("Kebabulo knows only part of the shortcuts (cuts %s, yards %s)" % [k["cuts"], k["yards"]])
	if float(k["share"]) < RACER_SHARE:
		_fail("Kebabulo's share %.2f is under a racer's %.2f" % [k["share"], RACER_SHARE])
	if float(k.get("knot", Traffic.RACE_KNOT_LAST)) > Traffic.RACE_KNOT_LAST * 0.25 or float(k.get("cross_wait", Traffic.RACE_CROSS_WAIT)) > Traffic.RACE_CROSS_WAIT * 0.5:
		_fail("Kebabulo waits in a queue like a town driver (knot %s s, cross_wait %s s)" % [k.get("knot"), k.get("cross_wait")])

	# The grid: the Palm's kerb as tajny_klient.gd `_find_palm_kerb` picks it (two lanes first,
	# then the way to the race's first leg by road plus the reach).
	var way := TajnyKlient.way_home(g, b.planner, fe, fs, at)
	var via: int = way["node"] if bool(way["via"]) else -1
	if via < 0:
		_fail("the race home is not through the checkpoint HOME_VIA (direct %.0f m, %.0f repeated; through %.0f m, %.0f repeated)" % [way["direct"], way["direct_rep"], way["through"], way["through_rep"]])
	elif float(way["through"]) > float(way["direct"]) * TajnyKlient.HOME_LONGER or float(way["through_rep"]) >= float(way["direct_rep"]):
		_fail("the way through the checkpoint is no better: %s" % way)
	var dist := g.distances_to(via if via >= 0 else node)
	var direct_grid := _grid_to(g, g.distances_to(node))
	var grid := _grid_to(g, dist)
	if grid.is_empty():
		_fail("no kerb by the Palm")
		_end(b, "")
		return

	# The drive there (Kemal's kerb to the Palm), for the repeated metres.
	var there := TajnyKlient.road_points(g, g.distances_to(g.nearest_node(TajnyKlient.PALM), INF, false), g.e_b[fe])
	var legs := PackedInt32Array([via, node]) if via >= 0 else PackedInt32Array([node])
	# 5. The direct race for comparison, then the races home.
	var plain := _race(b, direct_grid, PackedInt32Array([node]), at, -1, there)
	var notes := PackedStringArray(["direct %.1f s, %.0f m repeated" % [plain["time"], plain["rep"]]])
	# (Other draw, traffic seed 4: he stood 9.9 s in a junction while a swerve kept him braking.)
	for run: Array in [["clear", -1, CLEAR_MOST], ["low", 1, LOW_MOST], ["low, other draw", 1, LOW_MOST, 4], ["busy", 3, BUSY_MOST]]:
		var r := _race(b, grid, legs, at, int(run[1]), there, int(run[3]) if run.size() > 3 else -1)
		if via >= 0 and not r["via"]:
			_fail("%s: Kebabulo missed the checkpoint" % run[0])
		if run[0] == "clear":
			notes.append("via %.0f m repeated" % r["rep"])
			if float(r["rep"]) >= float(plain["rep"]):
				_fail("the road home repeats %.0f m of the drive there, the direct race %.0f m" % [r["rep"], plain["rep"]])
			if float(r["time"]) > float(plain["time"]) * VIA_TIME_MOST:
				_fail("the road home takes %.1f s, over %.1f x the direct race's %.1f s" % [r["time"], VIA_TIME_MOST, plain["time"]])
			if float(r["jump"]) > LEFT_JUMP:
				_fail("the metres left jump %.0f m at the checkpoint" % r["jump"])
			if float(r["left_end"]) > RaceSession.FINISH_RADIUS + 20.0:
				_fail("the metres left are still %.0f m at the finish" % r["left_end"])
		notes.append("%s %.1f s, longest stand %.1f s (%.1f s outside traffic controls, longest yield %.1f s)" %
				[run[0], r["time"], r["stand"], r["uncontrolled"], r["excused"]])
		if not r["home"]:
			_fail("%s: not home in %.0f s" % [run[0], TIME_LIMIT])
		elif float(r["time"]) > float(run[2]) * (VIA_TIME_MOST if legs.size() > 1 else 1.0):
			_fail("%s: home in %.1f s, over %.0f s" % [run[0], r["time"], float(run[2]) * (VIA_TIME_MOST if legs.size() > 1 else 1.0)])
		if float(r["uncontrolled"]) > STAND_MOST:
			_fail("%s: stood %.1f s outside traffic controls at (%.0f, %.0f), over %.0f s" %
					[run[0], r["uncontrolled"], r["stand_at"].x, r["stand_at"].y, STAND_MOST])
		if float(r["excused"]) > EXCUSE_MOST:
			_fail("%s: waited %.1f s for one traffic control, longer than any red (%.0f s)" %
					[run[0], r["excused"], EXCUSE_MOST])
		if int(r["overlaps"]) > 0 or int(r["slips_seen"]) > 0 or r["recovery_failed"]:
			_fail("%s: drove through %d cars (%s), %d visible slips, gridlock release %s" %
					[run[0], r["overlaps"], r["overlap_log"], r["slips_seen"], r["recovery_failed"]])
		if UTURN in r["streets"]:
			_fail("%s: drove past the shop to turn round in %s (%s)" % [run[0], UTURN, " > ".join(r["streets"])])
	_end(b, "; ".join(notes))


## Kemal's kerb as jobs.gd places it, for the Kebabulo check and the real-car bench.
static func race_kerb(g: LaneGraph, origin: Array) -> Dictionary:
	var ll: Array = Storefronts.HYPE[TajnyKlient.SITE]
	var door := Notebook.project(origin, float(ll[0]), float(ll[1]))
	# Kemal's kerb (jobs.gd `_kerb` on the door's carriageway): the kerb lane's outer side, 2 m on.
	var hit: Array = g.snap(door, 30.0, Vector2.ZERO, true, true)
	if hit.is_empty():
		return {}
	var fe: int = hit[0]
	var fs: float = hit[2]
	var ring := g.point_at(fe, fs, g.lane_offset(fe, g.e_lanes[fe] - 1) + g.e_lw[fe] * 0.5 + 2.0)
	if ring.distance_to(door) > door.distance_to(g.point_at(fe, fs, 0.0)) + 1.0:
		ring = g.point_at(fe, fs, g.lane_offset(fe, 0) - g.e_lw[fe] * 0.5 - 2.0)  # the kerb is on the left
	return {"edge": fe, "s": fs, "ring": ring}


## The Palm's kerb as tajny_klient.gd `_find_palm_kerb` picks it toward the race's first leg (`dist`).
static func _grid_to(g: LaneGraph, dist: PackedFloat32Array) -> Array:
	var grid := []
	var best := INF
	for reach: float in TajnyKlient.PALM_REACH:
		for d: Vector2 in TajnyKlient.PALM_DIRS:
			var h: Array = g.snap(TajnyKlient.PALM + d * reach, 12.0, Vector2.ZERO, true, true)
			if h.is_empty() or g.point_at(h[0], h[2], 0.0).distance_to(TajnyKlient.PALM) <= TajnyKlient.PALM_CLEAR:
				continue
			var key: float = (0.0 if g.e_lanes[h[0]] >= 2 else 1.0e7) + minf(g.remaining(dist, h[0], h[2]), 1.0e6) + reach
			if key < best:
				best = key
				grid = [h[0], maxi(g.e_lanes[h[0]] - 1, 0), h[2]]
	return grid


## One race back, as tajny_klient.gd `_start_race` and `_race_tick` run it (no player: the view
## follows Kebabulo): {home, time, stand (the longest stand, s), stand_at, streets}.
func _race(b: RaceBench, grid: Array, legs: PackedInt32Array, at: Vector2, level: int, there: PackedVector2Array, draw := -1) -> Dictionary:
	var g := b.graph
	g.clock = 0.0
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = FollowCamera.DEFAULT_SIZE
	root.add_child(cam)
	var traffic: Node3D = Traffic.new()
	root.add_child(traffic)
	traffic.setup(g, b._map, cam, {})
	if draw >= 0:
		traffic._rng.seed = draw
	traffic.set_process(false)
	traffic.set_physics_process(false)
	traffic.spawning = level >= 0
	if level >= 0:
		traffic.density = float(Settings.TRAFFIC[level])
	var body := Node3D.new()
	traffic.add_child(body)
	var d = traffic.add_node_driver(body, PORSZA, grid[0], grid[1], grid[2])
	d.persistent = true
	var race := RaceSession.new()
	race.setup(g, traffic, b.planner, b.cuts)
	race.course(legs, at, RaceSession.FINISH_RADIUS)
	var r := TajnyKlient.add_kebabulo(race, d, 0, 7)
	race.prepare()
	var probe := RaceBench.Probe.new()
	probe.graph = g
	probe.d = d
	var goal := Vector3(at.x, 0.0, at.y)
	var out := {"home": false, "time": TIME_LIMIT, "stand": 0.0, "uncontrolled": 0.0, "excused": 0.0, "stand_at": Vector2.ZERO,
			"streets": PackedStringArray(),
			"rep": 0.0, "via": legs.size() == 1, "jump": 0.0, "left_end": INF}
	var via_at := Vector3.INF
	if legs.size() > 1:
		var vp: Vector2 = g.node_pos[legs[0]]
		via_at = Vector3(vp.x, 0.0, vp.y)
	var last := Vector2(d.pos.x, d.pos.z)
	var t := -TajnyKlient.COUNT_S
	d.stun = TajnyKlient.COUNT_S + 0.5
	var started := false
	var still := 0.0
	var uncontrolled := 0.0
	var excused := 0.0
	var next_trace := 0.0
	while t < TIME_LIMIT:
		traffic.player_on_road = false
		traffic.player_pos = d.pos + Vector3(5000.0, 0.0, 0.0)
		traffic.player_vel = Vector3.ZERO
		b._look(cam, d.pos)
		if not started and t >= 0.0:
			started = true
			t = 0.0
			d.stun = 0.0
			race.start(r)
		race.plan_tick(false)
		if started:
			race.advance(t)
		traffic._process(DT)
		t += DT
		if not started:
			continue
		probe.sample(t, traffic, null, false, false)
		var here := Vector2(d.pos.x, d.pos.z)
		var step := here.distance_to(last)
		last = here
		for q in there:
			if q.distance_squared_to(here) < TajnyKlient.REPEAT_R * TajnyKlient.REPEAT_R:
				out["rep"] += step
				break
		if not out["via"] and here.distance_to(Vector2(via_at.x, via_at.z)) < TajnyKlient.VIA_R:
			# The player's car here would pass the checkpoint (tajny_klient.gd `_race_tick`).
			out["via"] = true
			out["jump"] = absf(TajnyKlient.left_by_road(g, race, r, here, goal, via_at, true) - TajnyKlient.left_by_road(g, race, r, here, goal, via_at, false))
		still = still + DT if d.v < 1.0 else 0.0
		var yielding: bool = d.recovery != null and d.recovery.waiting_for_control
		# One stand is one stand: a red in the middle pauses the uncontrolled count, it doesn't
		# clear it. An excuse can't outlast a red (the lights run on graph.clock every tick).
		if d.v >= 1.0:
			uncontrolled = 0.0
		elif not yielding:
			uncontrolled += DT
		excused = excused + DT if d.v < 1.0 and yielding else 0.0
		out["excused"] = maxf(excused, float(out["excused"]))
		if uncontrolled > float(out["uncontrolled"]):
			out["uncontrolled"] = uncontrolled
			out["stand_at"] = here
		out["stand"] = maxf(still, float(out["stand"]))
		var n: String = g.e_name[d.edge]
		var streets: PackedStringArray = out["streets"]
		if n != "" and (streets.is_empty() or streets[streets.size() - 1] != n):
			streets.append(n)
		if _trace and t >= next_trace:
			next_trace += 1.0
			print("  trace L%d t %.0f s: %.1f m/s at (%.0f, %.0f) %s, still %.1f s, control %s" % [level, t, d.v, d.pos.x, d.pos.z, n, still, yielding])
		if r.home or (r.leg == legs.size() - 1 and (race.arrived(r) or RaceSession.home_at(g, d.pos, goal, race.ends))):
			out["home"] = true
			out["time"] = t
			out["left_end"] = TajnyKlient.left_by_road(g, race, r, Vector2(d.pos.x, d.pos.z), goal, via_at, true)
			break
	out["overlaps"] = probe.overlaps
	out["overlap_log"] = probe.overlap_log
	out["slips_seen"] = probe.slips_seen
	out["recovery_failed"] = RaceSession.recovery_failed(r)
	traffic.free()
	cam.free()
	return out


func _fail(msg: String) -> void:
	_problems.append(msg)


func _end(b: RaceBench, notes: String) -> void:
	b.close()
	if _problems.is_empty():
		print("check_kebabulo_race: OK (%s)" % notes)
		quit(0)
	else:
		for p in _problems:
			print("check_kebabulo_race: FAIL %s" % p)
		quit(1)
