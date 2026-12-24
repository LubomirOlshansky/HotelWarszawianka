extends RefCounted
## Graph-only race simulations for check_race_bench. One Car and one live Traffic world at a time.
## Both are stepped once per engine physics frame. RaceSession owns rivals, their plans and pace.

const RaceBench := preload("res://tools/race_bench.gd")
const LaneDriver := preload("res://tools/lane_driver.gd")
const Car := preload("res://scripts/car.gd")
const Traffic := preload("res://scripts/traffic.gd")
const Rivals := preload("res://scripts/rivals.gd")
const Ladder := preload("res://scripts/ladder.gd")
const RaceSession := preload("res://scripts/race_session.gd")
const RaceCuts := preload("res://scripts/race_cuts.gd")
const RacePlanner := preload("res://scripts/race_planner.gd")
const TrzyMosty := preload("res://scripts/trzy_mosty.gd")
const TajnyKlient := preload("res://scripts/tajny_klient.gd")
const KebabCheck := preload("res://tools/check_kebabulo_race.gd")
const StreetMeet := preload("res://scripts/street_meet.gd")
const Settings := preload("res://scripts/settings.gd")
const Upgrades := preload("res://scripts/upgrades.gd")
const FollowCamera := preload("res://scripts/follow_camera.gd")

const COHORTS := ["pro", "avg", "novice"]
const DT := RaceBench.DT
const RANK_FRAMES := 12
const PACK_SAMPLE_FRAMES := roundi(1.0 / DT)
const FINAL_LIMIT := 900.0
const COLLISION_PRESET := Car.CollideRules.MID
## Frozen representatives of the starts and finishes the ladder can offer, in rung order.
const RUNG_COURSES := [
	[Vector2(-911.6, 278.6), "Plac Trzech Krzyży"],
	[Vector2(-1161.8, -456.9), "Złote Tarasy"],
	[Vector2(200.0, -400.0), "Plac Trzech Krzyży"],
	[Vector2(1000.0, -153.0), "Stadion Narodowy"],
	[Vector2(-300.0, -415.0), "Centrum Nauki Kopernik"],
	[Vector2(-2314.0, -60.0), "Rondo ONZ"],
]
const GUIDED_START := Vector2(-911.6, 278.6)
const BUILDS := [
	["hatch", {"tyres": 1}],
	["mjata", {"tyres": 1}],
	["kadilak", {"engine": 1, "tyres": 2}],
	["mruczelago", {"tyres": 2}],
]
const SCENARIOS := ["halina", "sloik", "bartek", "seba", "zbyszek", "mike", "guided", "final", "kebabulo", "meet"]

var _bench: RaceBench
var _tree: SceneTree
var _proved := {}


## Only proof-backed RaceCuts shapes. The pro does not plan through inferred shortcuts or portals.
func _init(bench: RaceBench, tree: SceneTree) -> void:
	_bench = bench
	_tree = tree
	var known: Dictionary = bench.cuts.links(0.0, 0, 1.0, 0.0, 1.0)[0]
	for from: int in known:
		var links: PackedFloat32Array = known[from]
		var proved := PackedFloat32Array()
		for k in range(0, links.size(), 2):
			var edge := int(links[k])
			if RaceCuts._shapes.has(Vector2i(from, bench.graph.e_a[edge])):
				proved.append_array(links.slice(k, k + 2))
		if not proved.is_empty():
			_proved[from] = proved


## Frozen courses use the production finish definitions and scenario-specific placement.
func _build_course(id: String) -> Dictionary:
	var graph := _bench.graph
	if id == "final":
		var final := TrzyMosty.new()
		if not final.build(graph, _bench._data):
			return {}
		return {"legs": final.legs, "goal": final.finish["pos"], "finish": "Trzy mosty",
				"car": final.start_lane, "rival": final.seba_lane, "final": final, "class": Ladder.FINAL_CLASS}
	if id == "kebabulo":
		var kerb := KebabCheck.race_kerb(graph, _bench._data["origin"])
		if kerb.is_empty():
			return {}
		var e: int = kerb["edge"]
		var s: float = kerb["s"]
		var at := TajnyKlient.race_finish(graph, kerb["ring"], e, s)
		var way := TajnyKlient.way_home(graph, _bench.planner, e, s, at)
		if not way["via"]:
			return {}
		var via: int = way["node"]
		var rival := KebabCheck._grid_to(graph, _bench.roads_to(via))
		if rival.is_empty():
			return {}
		var car := rival.duplicate()
		if car[1] > 0:
			car[1] -= 1
		else:
			car[2] = maxf(0.0, float(car[2]) - TajnyKlient.GRID_BEHIND)
		var p: Vector2 = graph.node_pos[via]
		return {"legs": PackedInt32Array([via, graph.e_b[e]]), "goal": _point(at),
				"finish": "Kebab U Kemala", "via": _point(p), "car": car, "rival": rival, "class": Ladder.race_class(0)}
	if id == "meet":
		var pack := _bench.pack_course()
		if pack.is_empty():
			return {}
		var e: int = pack["door"]["e"]
		var back: PackedFloat32Array = pack["scatter"][0]
		var s := INF
		for spot: float in back:
			s = minf(s, spot)
		if graph.e_lanes[e] == 1:
			s = maxf(s - StreetMeet.GRID, graph.e_s0[e])
		return {"legs": PackedInt32Array([pack["gate"], pack["node"]]), "goal": pack["goal"], "finish": StreetMeet.FINISH["name"][0],
				"car": [e, 0, s], "pack": pack, "class": Ladder.club_class(1)}
	var guided := id == "guided"
	var rung := 0 if guided else SCENARIOS.find(id)
	var start: Vector2 = GUIDED_START if guided else RUNG_COURSES[rung][0]
	var finish := _bench.finish(Rivals.FIRST_FINISH if guided else String(RUNG_COURSES[rung][1]))
	if finish.is_empty():
		return {}
	var grid := _bench.grid(start, _bench.roads_to(finish["node"]), guided)
	if grid.is_empty():
		return {}
	grid.merge({"legs": PackedInt32Array([finish["node"]]), "goal": _point(finish["at"]),
			"finish": finish["name"], "start_xz": [start.x, start.y], "rung": rung, "class": Ladder.race_class(rung)})
	return grid


## One paired draw. Catch OFF changes only each racer's private copy of stats.
func run(spec: Dictionary, trace: bool) -> Dictionary:
	var id: String = spec["scenario"]
	var cohort: String = spec["cohort"]
	var draw: int = spec["seed"]
	var course := _build_course(id)
	var row := spec.duplicate()
	if course.is_empty():
		row["error"] = "cannot build the course"
		return row
	var graph := _bench.graph
	var race_class: int = course["class"]
	var stock: bool = spec["build"] == "stock"
	var build: Array = [Upgrades.DEFAULT_CAR, {}] if stock or id in ["guided", "kebabulo"] else BUILDS[race_class]
	var model: String = build[0]
	var tune: Dictionary = build[1]
	var stats := Upgrades.stats(model, tune)
	var player_class := Ladder.car_class(stats["top_mult"], stats["pull"])
	var goal: Vector3 = course["goal"]
	var grid: Array = course["car"]
	var edge: int = grid[0]
	var lane: int = grid[1]
	var start_s: float = grid[2]
	var p := graph.point_at(edge, start_s, graph.lane_offset(edge, lane))
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = FollowCamera.DEFAULT_SIZE
	_tree.root.add_child(camera)
	_bench._look(camera, _point(p))

	graph.clock = 0.0
	var traffic := Traffic.new()
	traffic.active_recovery = OS.get_environment("NW_ACTIVE_RECOVERY") != "off"
	traffic.collide = COLLISION_PRESET
	_tree.root.add_child(traffic)
	traffic.set_process(false)
	traffic.set_physics_process(false)
	await traffic.setup(graph, _bench._map, camera, {})
	traffic.density = Settings.TRAFFIC[int(spec.get("traffic_level", Settings.DEFAULT_TRAFFIC))]
	traffic._rng.seed = 2026 + draw

	var session: RaceSession = StreetMeet.PackRace.new() if id == "meet" else RaceSession.new()
	session.trace_enabled = true
	session.setup(graph, traffic, _bench.planner, _bench.cuts, _bench._roads)
	var legs: PackedInt32Array = course["legs"]
	if session is StreetMeet.PackRace:
		session.stadium_course(legs[-1], goal, legs[0] if legs.size() > 1 else -1)
	else:
		session.course(legs, Vector2(goal.x, goal.z), RaceSession.FINISH_RADIUS)
	session.home_circle = id != "final"
	var go_frames := _add_racers(session, id, course, player_class, draw)
	session.prepare()
	traffic.turned_back.connect(func(d: Traffic.Driver) -> void: session.turned_back(d))
	traffic.hop_refused.connect(func(d: Traffic.Driver) -> void: session.hop_refused(d))
	for racer: RaceSession.Racer in session.racers:
		if spec["catch"] == "off":
			racer.stats = racer.stats.duplicate()
			racer.stats["catch"] = 1.0

	var car := Car.new()
	car.collide = COLLISION_PRESET
	car.set_model(model)
	car.set_feel(Upgrades.feel(model))
	car.set_tuning(stats["top_mult"], stats["pull"], stats["grip"], stats["high"], stats["turn"])
	car.set_character(Settings.CHARACTER_DEFAULT)
	car.ground_height = _ground
	_tree.root.add_child(car)
	car.set_process(false)
	car.set_physics_process(false)
	car.bumped.connect(traffic.on_player_bump)
	car.bump_pressure.connect(traffic.on_player_bump_pressure)
	traffic.body_released.connect(car.release_traffic_body)
	var direction := graph.direction(edge, start_s)
	car.global_position = _point(p)
	car.rotation.y = atan2(-direction.x, -direction.y)
	car.reset_physics_interpolation()
	var route := _route(course, session, car, cohort == "pro", traffic.density)
	if route.error != "" or route.points.size() < 4:
		row["error"] = route.error if route.error != "" else "player route has fewer than four points"
	else:
		row["finish"] = course["finish"]
		row["start"] = [p.x, p.y]
		row["start_xz"] = course.get("start_xz", row["start"])
		row["finish_xz"] = [goal.x, goal.z]
		row["course_legs"] = Array(legs)
		row["car_model"] = model
		row["car_tune"] = tune
		row["car_stats"] = stats
		row["player_top_mps"] = car.top_speed()
		row["player_collision_preset"] = String(car.collide)
		row["traffic_collision_preset"] = String(traffic.collide)
		row["car_class"] = Ladder.CLASS_NAMES[player_class]
		row["race_class"] = Ladder.CLASS_NAMES[race_class]
		row["proved_links"] = route.links
		await _drive(row, course, route, session, traffic, car, camera, go_frames, trace)
	car.free()
	traffic.free()
	camera.free()
	return row


## Rivals use the same profiles, class tops, cut knowledge and zero-loss ease as the game.
func _add_racers(session: RaceSession, id: String, course: Dictionary, pc: int, draw: int) -> PackedInt32Array:
	if id == "meet":
		return _add_pack(session, course["pack"], pc, draw)
	var final := id == "final"
	var guided := id == "guided"
	var rung: int = Ladder.FINAL if final else int(course.get("rung", 0))
	var name: String = RaceBench.FINAL_RIVAL if final else Ladder.RUNGS[rung]["rival"]
	var size: Vector3 = Rivals.RIVALS[RaceBench.rival_index(name)]["size"]
	if id == "kebabulo":
		name = "Kebabulo"
		size = KebabCheck.PORSZA
	var grid: Array = course["rival"]
	var traffic: Traffic = session.traffic
	var d := _driver(traffic, size, grid)
	d.held = true
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%s/%d" % [name, draw])
	var dice := rng.randi()
	if id == "kebabulo":
		TajnyKlient.add_kebabulo(session, d, pc, dice)
	else:
		var profile := Ladder.racer(rung)
		# A fresh ladder also gives Janusz her gentle day until the player beats her.
		var gentle := rung == 0
		session.add(d, name, Ladder.at_level(Ladder.FIRST_RACER if gentle else profile, Ladder.NORMAL, gentle, guided),
				Ladder.pace(rung), {"top": Ladder.class_top(Ladder.race_class(rung), pc),
					"ease": Ladder.race_ease(Ladder.NORMAL, 0, guided), "cuts_of": profile, "dice": dice})
	return PackedInt32Array([0])


## The eight meet racers join at the same scatter slots and stagger as RaceBench._pack_race.
func _add_pack(session: RaceSession, pack: Dictionary, pc: int, draw: int) -> PackedInt32Array:
	var go := PackedInt32Array()
	var e: int = pack["door"]["e"]
	var scatter: Array = pack["scatter"]
	var traffic: Traffic = session.traffic
	for k in Ladder.CLUB.size():
		var s: float = scatter[0][k]
		var from: Vector3 = pack["froms"][k]
		var d: Traffic.Driver
		if k < StreetMeet.RING_CARS:
			d = traffic.add_parked_car(e, s, from, 0.0, 0, k % 4, Color("#c9c9c9"))
			traffic.park(d, e, s, from, 0.0, -1)
		var profile := Ladder.club(k)
		var name := "racer %d" % k if k < StreetMeet.RING_CARS else String(StreetMeet.FRIEND if k == 6 else StreetMeet.DRIFTER)
		session.add(d, name, Ladder.at_level(profile, Ladder.NORMAL), Ladder.CLUB_PACE,
				{"top": Ladder.class_top(Ladder.club_class(1), pc), "from": e, "cuts_of": profile,
					"ease": Ladder.race_ease(Ladder.NORMAL, 0), "dice": hash("%s/%d" % [name, draw])})
		go.append(maxi(0, ceili((-StreetMeet.PIN_AFTER + float(scatter[1][k]) + float(scatter[2][k])) / DT)))
	return go


func _driver(traffic: Traffic, size: Vector3, grid: Array) -> Traffic.Driver:
	var body := Node3D.new()
	traffic.add_child(body)
	var d := traffic.add_node_driver(body, size, grid[0], grid[1], grid[2])
	d.persistent = true
	return d


## Plot the player line once using the sampled lanes. Each leg ends on the required junction,
## except the final leg may end where the road enters the arrival circle.
func _route(course: Dictionary, session: RaceSession, car: Car, pro: bool, density: float) -> LaneDriver.Route:
	var graph := _bench.graph
	var route := LaneDriver.Route.new()
	var grid: Array = course["car"]
	var edge: int = grid[0]
	var lane: int = grid[1]
	var s: float = grid[2]
	var goal: Vector2 = session.at
	for leg in session.legs.size():
		var target := session.legs[leg]
		var last := leg == session.legs.size() - 1
		var radius := session.radius
		var ends := _bench.planner.ends(target, goal, radius) if last else {}
		var dist := graph.distances_to(target, INF, false, _bench.planner.links(target, ends))
		var plan: RacePlanner.Plan
		if pro:
			plan = _bench.planner.plan(target, RaceBench.pro_skill(), car.top_speed(), _proved, density, PackedInt32Array(),
					goal, radius if last else 0.0)
		for step in 5000:
			var end := graph.e_s1[edge]
			var crossing: Vector2 = ends.get(edge, Vector2.INF)
			var through := last and s <= crossing.y and crossing.x < INF
			route.road(graph, edge, lane, s, minf(end, crossing.y + 8.0) if through else end)
			if through or graph.e_b[edge] == target:
				s = end
				break
			var next := -1
			var cut := false
			if plan != null:
				# Build the bot route before the race clock starts.
				while not plan.step(edge, Traffic.PLAN_SLICE):
					pass
				next = plan.choose(edge, s, car.top_speed())
				cut = plan.chosen_cut
			else:
				next = LaneDriver.road_next(graph, graph.e_b[edge], dist)
				var best_cost: float = graph.e_len[next] + dist[graph.e_b[next]] if next >= 0 else INF
				for out: int in graph.node_out[graph.e_b[edge]]:
					if ends.has(out) and float(ends[out].x) <= best_cost:
						next = out
						best_cost = ends[out].x
			if next < 0 or step == 4999:
				route.error = "no player route to leg %d (edge %d, node %d)" % [leg + 1, edge, target]
				return route
			var next_lane := mini(lane, graph.e_lanes[next] - 1) if cut else graph.next_lane(edge, lane, next)
			var curve := RaceCuts.curve(graph, edge, lane, next) if cut else graph.connector(edge, lane, next, next_lane)
			route.connector(graph, edge, next, curve)
			route.links += int(cut)
			edge = next
			lane = next_lane
			s = graph.e_s0[edge]
	var finish: Vector3 = course["goal"]
	var tail: Vector3 = route.points[-1] if not route.points.is_empty() else car.global_position
	# Some finishes are in a plaza. Extend the line to the arrival circle from the last road.
	if Vector2(tail.x - finish.x, tail.z - finish.z).length() > RaceSession.FINISH_RADIUS - 2.0:
		var length := tail.distance_to(finish)
		var n := maxi(1, ceili(length / LaneDriver.STEP))
		for k in range(1, n + 1):
			route.points.append(tail.lerp(finish, float(k) / n))
	return route


## Each frame runs traffic logic, its collision pool and then the real car, in a fixed order.
## Keep timing the second car after the first crosses. A player already home coasts through.
func _drive(row: Dictionary, course: Dictionary, route: LaneDriver.Route, session: RaceSession,
		traffic: Traffic, car: Car, camera: Camera3D, go: PackedInt32Array, trace: bool) -> void:
	var id: String = row["scenario"]
	var cohort: String = row["cohort"]
	var driver := LaneDriver.new(route.points, cohort, hash("%s/%s/%d" % [id, cohort, row["seed"]]))
	var limit := FINAL_LIMIT if id == "final" else RaceBench.TIME_LIMIT
	var cruise := car.top_speed() * float([1.0, 0.9, 0.78][COHORTS.find(cohort)])
	driver.prepare(_bench.graph, car, cruise)
	var goal: Vector3 = course["goal"]
	var pack: Dictionary = course.get("pack", {})
	var pack_session := session as StreetMeet.PackRace
	var final: TrzyMosty = course.get("final")
	var via: Vector3 = course.get("via", Vector3.INF)
	var checkpoints := PackedFloat64Array()
	var player_t := -1.0
	var first_rival_t := -1.0
	var place := 0
	var rival_home := 0
	var reversals := 0
	var lead := 0
	var visible := 0
	var stalls := 0
	var traffic_stalls := 0
	var brakes := 0
	var peak := 0.0
	var distance := 0.0
	var section_frames := [0, 0] # Straight and corner, while moving.
	var section_metres := [0.0, 0.0]
	var jumped := 0
	var rival_jumps := 0
	var previous := PackedVector3Array()
	previous.resize(go.size())
	previous.fill(Vector3.INF)
	var rival_peaks := PackedFloat32Array()
	rival_peaks.resize(go.size())
	var rival_stall_frames := PackedInt32Array()
	rival_stall_frames.resize(go.size())
	var rival_episodes := PackedInt32Array()
	rival_episodes.resize(go.size())
	var longest_rival_stall := 0
	## The game ends the race when the player finishes, so a rival stall only matters before that.
	var longest_racing_stall := 0
	var pack_gaps: Array[Dictionary] = []
	var pack_finish_gaps: Array = []
	var pack_start_left := PackedFloat64Array()
	var pack_probes: Array[RaceBench.Probe] = []
	if not pack.is_empty():
		for k in go.size():
			var probe := RaceBench.Probe.new()
			probe.graph = _bench.graph
			pack_probes.append(probe)
			var e: int = pack["door"]["e"]
			var s: float = pack["scatter"][0][k]
			pack_start_left.append(RaceSession._metres_on(_bench.graph, pack_session.rank_dist, e, s, session.ends) if pack_session.gate < 0
					else RaceSession._metres_on(_bench.graph, pack_session.gate_dist, e, s, {}) + pack_session.gate_after)
	var finite := true
	var max_step := 0.0
	var phone_t := -1.0
	var phone_at := INF
	var first := session.racers[0]
	if bool(first.stats.get("phone", false)):
		var rng := RandomNumberGenerator.new()
		rng.seed = hash("%s/%d" % [first.name, row["seed"]])
		rng.randi()
		phone_at = rng.randf_range(0.3, 0.6)
	var warmup := TajnyKlient.COUNT_S if id == "kebabulo" else (StreetMeet.PIN_AFTER if id == "meet" else 0.0)
	for frame in range(-roundi(warmup / DT), roundi(limit / DT)):
		await _tree.physics_frame
		var p := car.global_position
		traffic.player_pos = p
		traffic.player_vel = car.vel
		_bench._look(camera, p)
		var t := (frame + 1) * DT
		for k in go.size():
			if frame != go[k]:
				continue
			var r := session.racers[k]
			if not pack.is_empty():
				var edge: int = pack["door"]["e"]
				var lane: int = _bench.graph.e_lanes[edge] - 1
				var s: float = pack["scatter"][0][k]
				if r.d == null:
					r.d = _driver(traffic, Vector3(1.85, 1.35, 4.5), [edge, lane, s])
				else:
					traffic.unpark(r.d, edge, lane, s)
					r.d.persistent = true
			r.d.held = false
			session.start(r)
		session.plan_tick(false)
		traffic._process(DT)
		traffic._physics_process(DT)
		if frame < 0:
			continue
		driver.track(p)
		if player_t < 0.0:
			driver.drive(car, _speed(car.vel), cruise, RaceBench.VIEW_YAW, DT)
		else:
			car.throttle = 0.0
			car.target_dir = Vector3.ZERO
			car.braking = false
		car._physics_process(DT)
		var at := car.global_position
		var step := Vector2(at.x - p.x, at.z - p.z).length()
		var speed := _speed(car.vel)
		max_step = maxf(max_step, step)
		# More than twice the car's top-speed step plus space for collision separation is a jump.
		jumped += int(step > 2.0 * car.top_speed() * DT + 0.5)
		finite = finite and car.global_transform.is_finite() and car.vel.is_finite() and car.nan_recoveries == 0
		if not finite:
			break
		var live_visible := false
		for k in go.size():
			var r := session.racers[k]
			if r.started and not r.home:
				if not pack.is_empty():
					pack_probes[k].d = r.d
					pack_probes[k].sample(t, traffic, null, false, player_t < 0.0)
				var pos: Vector3 = r.d.pos
				rival_peaks[k] = maxf(rival_peaks[k], r.d.v)
				rival_stall_frames[k] = rival_stall_frames[k] + 1 if maxf(r.d.v, r.d.back_v) < 0.5 else 0
				longest_rival_stall = maxi(longest_rival_stall, rival_stall_frames[k])
				if player_t < 0.0:
					longest_racing_stall = maxi(longest_racing_stall, rival_stall_frames[k])
				if r.d.recovery != null:
					rival_episodes[k] = r.d.recovery.episodes
				live_visible = live_visible or traffic.on_screen(pos, r.d.size.y)
				finite = finite and pos.is_finite() and is_finite(r.d.v) and is_finite(r.d.yaw)
				if previous[k].is_finite():
					# Traffic can step an offscreen pooled driver every second frame.
					rival_jumps += int(pos.distance_to(previous[k]) > 2.0 * r.top * DT * 1.6 + 1.0)
				previous[k] = pos
		if not finite:
			break
		visible += int(live_visible)
		var rank_tick := frame % RANK_FRAMES == 0
		var finish_place := _advance_finishes(session, course, at, checkpoints, t, player_t < 0.0)
		if finish_place > 0:
			player_t = t
			place = finish_place
		for r: RaceSession.Racer in session.racers:
			if not r.home or r.home_t != t:
				continue
			rival_home += 1
			if first_rival_t < 0.0:
				first_rival_t = t
			traffic.stop_racing(r.d)
		if player_t < 0.0 or player_t == t:
			peak = maxf(peak, speed)
			distance += step
			brakes += int(car.brakes_on)
			if speed >= 2.0:
				var section := int(driver.in_corner())
				section_frames[section] += 1
				section_metres[section] += step
			elif t > 2.0:
				stalls += 1
				traffic_stalls += int(car._contact > 0.0 and car._fixed_contact <= 0.0)
		if not pack.is_empty() and (player_t < 0.0 or player_t == t):
			var sample_tick := (frame + 1) % PACK_SAMPLE_FRAMES == 0
			if sample_tick or player_t == t:
				var pack_left := 0.0 if player_t == t else pack_session.left_at(at)
				var gaps := _pack_gaps(session, pack_left, t, pack_start_left, go)
				if sample_tick:
					pack_gaps.append({"t_s": t, "gaps_s": gaps})
				if player_t == t:
					pack_finish_gaps = gaps
		var left := INF
		if rank_tick:
			left = _player_left(at, goal, final, via, checkpoints.size(), session) if player_t < 0.0 else 0.0
			session.rank(left)
			var rival_left := INF
			for r: RaceSession.Racer in session.racers:
				if r.started and not r.home:
					rival_left = minf(rival_left, r.left)
			if first_rival_t < 0.0 and player_t < 0.0:
				var margin := rival_left - left
				if is_finite(margin) and absf(margin) > Rivals.LEAD_MARGIN:
					var now := 1 if margin > 0 else -1
					reversals += int(lead != 0 and now != lead)
					lead = now
			if not first.home and phone_at < INF and first.effort.route_total > 0.0 and 1.0 - first.left / first.effort.route_total >= phone_at:
				phone_t = t
				phone_at = INF
				first.d.daze = 1.2
				first.sig.weave(1.2)
		session.observe_trace(t, left, player_t >= 0.0)
		session.signals(DT, not pack.is_empty())
		if trace and frame % 120 == 0:
			print("  %6.1f s · at %s · %.1f m/s · sample %d/%d · offset %.1f m · checkpoints %d · rivals %d/%d" %
					[t, at, speed, driver.index, route.points.size(), driver.offset, checkpoints.size(), rival_home, go.size()])
		if player_t >= 0.0 and rival_home == go.size():
			break

	var rival_rows: Array[Dictionary] = []
	var boost := 1.0
	var recovery_episodes := 0
	for k in session.racers.size():
		var r := session.racers[k]
		recovery_episodes += rival_episodes[k]
		boost = maxf(boost, r.effort.boost_hi)
		var player_ahead := player_t >= 0.0 and (player_t < r.home_t or (player_t == r.home_t and _player_first(course)))
		rival_rows.append({"name": r.name, "time_s": r.home_t if r.home else null,
				"place": r.place + int(player_ahead) if r.home else null, "max_boost": r.effort.boost_hi,
				"top_mps": r.top, "peak_mps": rival_peaks[k], "cuts": r.d.cuts_taken if r.d != null else 0,
				"catch_cap": RaceSession.catch_of(r.stats, r.ease)})
	row.merge({"trace": session.trace_summary(),
			"player_s": player_t if player_t >= 0.0 else null, "rival_s": first_rival_t if first_rival_t >= 0.0 else null,
			"gap_s": first_rival_t - player_t if player_t >= 0.0 and first_rival_t >= 0.0 else null,
			"place": place if place > 0 else null, "opponents": rival_rows, "lead_reversals": reversals,
			"visible_s": visible * DT, "stall_s": stalls * DT, "traffic_contact_stall_s": traffic_stalls * DT,
			"player_peak_mps": peak, "player_braking_s": brakes * DT, "player_route_m": driver.route_length(),
			"player_driven_m": distance, "player_straight_s": section_frames[0] * DT,
			"player_corner_s": section_frames[1] * DT, "player_straight_m": section_metres[0],
			"player_corner_m": section_metres[1], "player_dnf": player_t < 0.0,
			"rival_finishes": rival_home, "rival_dnfs": go.size() - rival_home,
			"longest_rival_stall_s": longest_rival_stall * DT,
			"longest_racing_stall_s": longest_racing_stall * DT, "recovery_episodes": recovery_episodes,
			"checkpoints_s": Array(checkpoints), "phone_s": phone_t if phone_t >= 0.0 else null,
			"max_boost": boost, "finite": finite, "player_jumps": jumped, "rival_jumps": rival_jumps,
			"unsticks": car.unsticks, "max_player_step_m": max_step})
	if not pack.is_empty():
		_pack_result(row, pack_gaps, pack_finish_gaps, pack_probes, session, first_rival_t, rival_home == go.size())


## Rival minus player in seconds, in opponents order. A finisher is already across by home_t - t.
## Before a rival joins the road, use its grid position and include its remaining start delay.
static func _pack_gaps(session: RaceSession, left: float, t: float, start_left: PackedFloat64Array,
		go: PackedInt32Array) -> Array:
	var gaps: Array = []
	for k in session.racers.size():
		var r := session.racers[k]
		if r.home:
			gaps.append(r.home_t - t)
			continue
		var metres := session.metres_left(r) if r.started else start_left[k]
		if r.started and not is_finite(metres):
			# A connector can be outside the shared ranking graph. The driver still knows its way.
			metres = session.traffic.remaining(r.d)
		var delay := 0.0 if r.started else maxf(0.0, go[k] * DT - t)
		var pace := RaceSession.own_pace(r.top, float(r.stats["share"]))
		gaps.append((metres - left) / pace + delay if is_finite(metres) and is_finite(left) else null)
	return gaps


## Finish spread is between the first and last pack racer, including any still racing after the player.
static func _pack_result(row: Dictionary, samples: Array[Dictionary], finish_gaps: Array,
		probes: Array[RaceBench.Probe], session: RaceSession, first_time: float, all_home: bool) -> void:
	var absolute: Array[float] = []
	var close := 0
	for sample in samples:
		var nearby := 0
		for gap in sample["gaps_s"]:
			if gap != null:
				absolute.append(absf(gap))
				nearby += int(absf(gap) <= 10.0)
		close += int(nearby >= 3)
	absolute.sort()
	var n := absolute.size()
	var farthest: Variant = null
	if not finish_gaps.is_empty() and null not in finish_gaps:
		farthest = 0.0
		for gap in finish_gaps:
			farthest = maxf(farthest, absf(gap))
	var last_time := first_time
	for r in session.racers:
		last_time = maxf(last_time, r.home_t)
	var overlaps := 0
	var slips_seen := 0
	for k in probes.size():
		var probe := probes[k]
		overlaps += probe.overlaps
		slips_seen += probe.slips_seen
		row["opponents"][k]["overlap_log"] = probe.overlap_log
	row.merge({"pack_gap_samples": samples, "pack_finish_gaps_s": finish_gaps,
			"pack_abs_gap_median_s": (absolute[(n - 1) / 2] + absolute[n / 2]) * 0.5 if n > 0 else null,
			"pack_close_share": float(close) / samples.size() if not samples.is_empty() else null,
			"pack_farthest_at_finish_s": farthest, "pack_finish_spread_s": last_time - first_time if all_home else null,
			"overlaps": overlaps, "slips_seen": slips_seen})


## Advance both sides on the same frame and return the player's place if they cross here.
func _advance_finishes(session: RaceSession, course: Dictionary, at: Vector3, checkpoints: PackedFloat64Array,
		t: float, player_live: bool) -> int:
	var goal: Vector3 = course["goal"]
	var final: TrzyMosty = course.get("final")
	var via: Vector3 = course.get("via", Vector3.INF)
	var player_first := _player_first(course)
	var place := 0
	if player_first and player_live and _player_home(at, goal, final, via, checkpoints, session, t):
		place = session.place_of(0.0)
	session.advance(t)
	if not player_first and player_live and _player_home(at, goal, final, via, checkpoints, session, t):
		place = session.place_of(0.0)
	return place


static func _player_first(course: Dictionary) -> bool:
	return not course.has("via") and not course.has("pack")


## Ordered checkpoints and the same player arrival predicates used by the three activities.
func _player_home(at: Vector3, goal: Vector3, final: TrzyMosty, via: Vector3, checkpoints: PackedFloat64Array,
		session: RaceSession, t: float) -> bool:
	if final != null and checkpoints.size() < final.checkpoints.size():
		if final.passed(checkpoints.size(), at):
			checkpoints.append(t)
		return false
	if via != Vector3.INF and checkpoints.is_empty():
		if Vector2(at.x - via.x, at.z - via.z).length() >= TajnyKlient.VIA_R or absf(at.y - via.y) >= 6.0:
			return false
		checkpoints.append(t)
	if session is StreetMeet.PackRace:
		if not session.gate_passed and session.player_gate(at):
			checkpoints.append(t)
		return session.gate_passed and session.at_finish(at)
	return RaceSession.home_at(_bench.graph, at, goal, session.ends)


func _player_left(at: Vector3, goal: Vector3, final: TrzyMosty, via: Vector3, cp: int, session: RaceSession) -> float:
	var p := Vector2(at.x, at.z)
	var r := session.racers[0]
	if session is StreetMeet.PackRace:
		return session.left_at(at)
	if via != Vector3.INF:
		return TajnyKlient.left_by_road(_bench.graph, session, r, p, goal, via, cp > 0)
	var last := session.legs.size() - 1
	if final != null:
		var j := mini(2 * cp + 1, last)
		var target: Vector3 = goal if j == last else final.checkpoints[cp]["pos"]
		return RaceSession.remaining_from(_bench.graph, session.distances(r, j), p, target,
				session.ends if j == last else {}) + r.after[j]
	return RaceSession.remaining_from(_bench.graph, session.distances(r, last), p, goal, session.ends)


static func _point(p: Vector2) -> Vector3:
	return Vector3(p.x, 0.0, p.y)


static func _speed(v: Vector3) -> float:
	return Vector2(v.x, v.z).length()


static func _ground(_x: float, _z: float, _y: float) -> float:
	return 0.0
