extends SceneTree
## PT-55 (Aura, 2026-11-16): the kinematic bodies traffic.gd gives the town's cars round the
## player (`_bodies_step`, BODIES of them within BODY_RANGE), headless, from the committed map
## (map/centrum.json); seeded. With the player's car standing in the eastbound lane of Książęca at
## Kruczkowskiego, where 17 cars come within BODY_RANGE, 90 s of real traffic:
##   1. every physics step the cars with a body are the BODIES nearest (all of them when fewer are
##      in range), each body where its car is, the rest parked out of reach with no layer;
##   2. a car keeps its body while it stays among the nearest (a body handed to another car jumps
##      metres in a step, which the physics reads as its speed against the player's car);
##   3. the stand is a crowded one (more cars in range than bodies), or 1 proves nothing;
##   4. with the player off the road, no body has a layer.
## PT-66: an unpaused traffic node stays idle when setup yields before the pools exist.
## CH-02/CH-10: ending a race and reusing a pooled driver clear its transient avoidance.
## R0b: walkers on a retained cut's footway span make planned and planless racers refuse it.
## A clear crossing is taken, with braking for late entrants and clearance by level and direction.
## Prints "check_traffic_bodies: OK (...)" or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_traffic_bodies.gd [-- --verbose]

const Traffic := preload("res://scripts/traffic.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Trams := preload("res://scripts/trams.gd")
const Fakes := preload("res://tools/fakes.gd")
const Main := preload("res://scripts/main.gd")
const RaceCuts := preload("res://scripts/race_cuts.gd")
const RacePlanner := preload("res://scripts/race_planner.gd")
const RaceSession := preload("res://scripts/race_session.gd")
const Ladder := preload("res://scripts/ladder.gd")
const WalkerIndex := preload("res://scripts/walker_index.gd")
const Pedestrians := preload("res://scripts/pedestrians.gd")
const Crowds := preload("res://scripts/crowds.gd")

## The player's car: Aura run B's stop (bug log PT-55), in the eastbound lane.
const AT := Vector2(419.0, 427.0)
const SECONDS := 90

var problems: Array[String] = []
var verbose := false


## Dry ground for the landing spot search, with no static obstacles.
class LandingMap extends Fakes.FlatMap:
	func drive_height(_x: float, _z: float, _near_y: float) -> float:
		return 0.0

	func in_water(_x: float, _z: float, _y: float) -> bool:
		return false

	## Metres into the water (0 on land): main.gd `_free_car_spot` keeps the car off the river (#1435).
	func shore_distance(_x: float, _z: float) -> float:
		return 0.0


	func nearest_dry(x: float, z: float) -> Vector2:
		return Vector2(x, z)


func _initialize() -> void:
	verbose = "--verbose" in OS.get_cmdline_user_args()
	_run()


func _run() -> void:
	await process_frame
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var map := Fakes.FlatMap.new()
	root.add_child(map)
	var g := LaneGraph.new(data["graph"], map)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 90.0
	root.add_child(cam)
	var traffic := Traffic.new()
	root.add_child(traffic)
	traffic.set_process(false)
	traffic.set_physics_process(false)
	await _check_startup(traffic, g, map, cam)
	_check_avoidance_reset(traffic)
	var focus := Vector3(AT.x, 0.0, AT.y)
	cam.global_transform = Transform3D(Basis.IDENTITY, focus + Vector3(0.0, 80.0, 60.0)).looking_at(focus, Vector3.UP)
	traffic.player_on_road = true
	traffic.player_pos = focus
	traffic.player_vel = Vector3.ZERO
	var most := 0
	var crowded := 0
	var wrong := 0
	var swaps := 0
	var misplaced := 0
	var usec := 0
	var bodies: Array = traffic._bodies
	var before: Array = []
	before.resize(Traffic.BODIES)
	for f in 60 * SECONDS:
		traffic.call("_process", 1.0 / 60.0)
		var near: Array = []
		for d in traffic.drivers():
			if d.ghost:
				continue
			var dist := Vector2(d.pos.x, d.pos.z).distance_to(AT)
			if dist <= Traffic.BODY_RANGE:
				near.append([dist, d])
		near.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		most = maxi(most, near.size())
		if near.size() > Traffic.BODIES:
			crowded += 1
		var want := {}
		for i in mini(near.size(), Traffic.BODIES):
			want[near[i][1]] = near[i][0]
		var still_near := want.duplicate()
		var t0 := Time.get_ticks_usec()
		traffic.call("_bodies_step", 1.0 / 60.0)
		usec += Time.get_ticks_usec() - t0
		var got := {}
		for k in Traffic.BODIES:
			var d = traffic._body_driver[k]
			var body: AnimatableBody3D = bodies[k]
			if d == null:
				if body.collision_layer != 0:
					misplaced += 1
				continue
			got[d] = true
			if body.collision_layer != 1 or Vector2(body.global_position.x, body.global_position.z).distance_to(Vector2(d.pos.x, d.pos.z)) > 0.01:
				misplaced += 1
			# 2: the car this body had is still among the nearest, but another one has it now.
			if before[k] != null and before[k] != d and still_near.has(before[k]):
				swaps += 1
			before[k] = d
		for k in Traffic.BODIES:
			if traffic._body_driver[k] == null:
				before[k] = null
		var bad := got.size() != want.size()
		for d in want:
			if not got.has(d):
				bad = true
				if verbose and wrong < 5:
					print("frame %d: the car %.1f m away has no body" % [f, want[d]])
		if bad:
			wrong += 1
	if wrong > 0:
		problems.append("1: %d of %d steps gave the bodies to other cars than the %d nearest" % [wrong, 60 * SECONDS, Traffic.BODIES])
	if misplaced > 0:
		problems.append("1: %d body-steps with a body not at its car, or a free body with a layer" % misplaced)
	if swaps > 0:
		problems.append("2: %d times a body went to another car while its own was still among the nearest" % swaps)
	if crowded == 0:
		problems.append("3: never more than %d cars within %.0f m at %s (most %d): the stand is not a crowded one" % [Traffic.BODIES, Traffic.BODY_RANGE, AT, most])
	traffic.player_on_road = false
	traffic.call("_bodies_step", 1.0 / 60.0)
	for body: AnimatableBody3D in bodies:
		if body.collision_layer != 0:
			problems.append("4: a body keeps its layer with the player off the road")
			break
	_landing_spot(traffic)
	await _blocked_tow()
	_stacked_roads(traffic)
	await _check_driver_clearance(map, cam)
	await _check_cut_clearance(g, map, cam)
	# The level cases need real ramp, deck and terrain heights: the sector split (verify step
	# trafficlevels, CI group smoke). The quick tier has only centrum.json.
	if ResourceLoader.exists("res://map/index.res"):
		await _check_map_clearance(data, cam)
	else:
		print("traffic bodies: level cases skipped (no game/map/index.res; step trafficlevels runs them)")
	if verbose:
		print("traffic bodies: %.1f µs a step" % (float(usec) / (60 * SECONDS)))
	for c in root.get_children():
		c.queue_free()
	await process_frame
	if problems.is_empty():
		print("check_traffic_bodies: OK (PT-66 setup stayed idle; %d s at %s: most %d cars in %.0f m, %d crowded steps, the %d nearest bodied every step, no body handed over; %.1f µs a step)" % [
				SECONDS, AT, most, Traffic.BODY_RANGE, crowded, Traffic.BODIES, float(usec) / (60 * SECONDS)])
		quit(0)
	else:
		for p in problems:
			print("  PROBLEM " + p)
		print("check_traffic_bodies: %d problems" % problems.size())
		quit(1)


## PT-66: force the first loading yield and call both callbacks before the coroutine resumes.
func _check_startup(traffic: Traffic, g: LaneGraph, map: Node3D, cam: Camera3D) -> void:
	LoadYield.begin()
	OS.delay_msec(LoadYield.GAP_MS)
	traffic.setup(g, map, cam, {})
	if not traffic._mm.is_empty():
		problems.append("PT-66: setup did not yield before building the pools")
	traffic._process(1.0 / 60.0)
	traffic._physics_process(1.0 / 60.0)
	if g.clock != 0.0 or traffic.spent_usec != 0:
		problems.append("PT-66: traffic ran while setup was still building the pools")
	if traffic.add_police(0, 0, 0.0) != null:
		problems.append("PT-66: a driver spawned while setup was still building the pools")
	traffic.night_sign = true
	LoadYield.finish()
	await process_frame
	if traffic._mm[Traffic.Kind.BUS].mesh != Traffic.night_bus_mesh():
		problems.append("PT-66: the bus sign requested during setup was not applied")
	traffic.night_sign = false


## Exercise stop_racing and the real pool's release and add paths with stale avoidance timers.
func _check_avoidance_reset(traffic: Traffic) -> void:
	var d := traffic.add_police(0, 0, traffic.graph.e_s0[0])
	d.route = PackedFloat32Array([1.0])
	d.squeeze = 2.0
	d.pass_t = 2.0
	d.cross_ignore = 2.0
	d.cross_wait = 2.0
	d.block_t = 1.0
	d.block_off = traffic.graph.lane_offset(d.edge, d.lane) + 1.0
	d.block_wait = 3.0
	traffic.stop_racing(d)
	if d.squeeze != 0.0 or d.pass_t != 0.0 or d.cross_ignore != 0.0 or d.cross_wait != 0.0:
		problems.append("CH-02: a stopped racer kept its avoidance timers")
	if d.block_t != 0.0 or d.block_off != 0.0 or d.block_wait != 0.0:
		problems.append("R11: a race ended mid-block but kept its blocking timer, offset or cooldown")
	d.squeeze = 2.0
	d.pass_t = 2.0
	d.cross_ignore = 2.0
	d.cross_wait = 2.0
	traffic.remove(d)
	var reused := traffic.add_police(0, 0, traffic.graph.e_s0[0])
	if reused != d or reused.squeeze != 0.0 or reused.pass_t != 0.0 or reused.cross_ignore != 0.0 or reused.cross_wait != 0.0:
		problems.append("CH-10: a reused driver kept its avoidance timers")
	traffic.remove(reused)


## Drive the same approach with and without a person. Use a retained central cut with an
## interior crossing the time planner actually prefers, and a road alternative.
func _check_cut_clearance(g: LaneGraph, map: Node3D, cam: Camera3D) -> void:
	var cuts := RaceCuts.new()
	cuts.load_cuts(g)
	var planner := RacePlanner.new(g)
	var profile := Ladder.racer(4)
	var table: Dictionary = cuts.links(1.0, 0)[0]
	var pair := Vector2i(-1, -1)
	var edges := Vector2i(-1, -1)
	var reverse_exit := -1
	var crossing := 0.0
	for i in cuts.first_link:
		var a := cuts.a[i]
		var b := cuts.b[i]
		if g.node_pos[a].length() > 1500.0 or cuts.exits_ba[i].is_empty() or RaceCuts.footways(Vector2i(b, a)).is_empty():
			continue
		var spans := RaceCuts.footways(Vector2i(a, b))
		for k in range(0, spans.size(), 2):
			var s := (spans[k] + spans[k + 1]) * 0.5
			if s >= 16.0 and s <= cuts.length[i] - 16.0:
				crossing = s
				break
		if crossing == 0.0:
			continue
		for e: int in g.node_in[a]:
			if g.e_s1[e] - g.e_s0[e] < 20.0 or g.e_tn[e] >= 0 or g.e_bridge[e] != 0:
				continue
			for f: int in cuts.exits_ab[i]:
				var plan := planner.plan(g.e_b[f], profile, 30.0, table, 0.0)
				if plan.choose(e, g.e_s1[e] - 6.0, 8.0) == f and plan.chosen_cut:
					edges = Vector2i(e, f)
					pair = Vector2i(a, b)
					reverse_exit = cuts.exits_ba[i][0]
					break
			if pair.x >= 0:
				break
		if pair.x >= 0:
			break
		crossing = 0.0
	if pair.x < 0:
		problems.append("R0b: no viable mapped cut with an interior crossing for the runtime fixture")
		return

	var traffic := Traffic.new()
	root.add_child(traffic)
	traffic.set_process(false)
	traffic.set_physics_process(false)
	await traffic.setup(g, map, cam, {})
	traffic.spawning = false
	await _check_walker_index(traffic, map, cam)
	var car := Node3D.new()
	traffic.add_child(car)
	var group := WalkerIndex.Layer.PAVEMENT
	for planned: bool in [true, false]:
		var race := RaceSession.new()
		race.setup(g, traffic, planner, cuts)
		race.course(PackedInt32Array([g.e_b[edges.y], g.e_b[edges.y]]))
		var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), edges.x, 0, g.e_s1[edges.x] - 6.0)
		d.v = 8.0
		var r := race.add(d, "Crossing fixture", profile, Vector2.ONE, {"cuts_of": {"cuts": 1.0}, "plan": planned})
		race.prepare()
		race.start(r)
		if not d.on_cut or d.next_edge != edges.y:
			problems.append("R0b: the fixture's open cut was not chosen (planned %s)" % planned)
			race.end()
			traffic.remove(d)
			continue
		var at := _walker_on_cut(traffic, d, pair, crossing)
		var before: PackedFloat32Array = d.route
		var old_future := race.distances(r, 1)
		var searches: int = d.plan.searches if planned else 0
		traffic.walker_index.add(group, Vector3(at.x, 0.0, at.y))
		traffic._drive(d, 1.0 / 60.0)
		if d.on_cut or d.in_conn or d.next_edge not in g.node_out[pair.x] or d.cuts_taken != 0 or d.cuts_refused != 1:
			problems.append("R0b: occupied cut was not refused for a road (planned %s)" % planned)
		if d.no_cut.size() != 1 or not d.no_cut.has(pair) or (planned and d.plan.searches != searches):
			problems.append("R0b: refusal did not record its exclusion immediately or restarted synchronously")
		if not d.cut_pending or d.route != r.safe_dists[0]:
			problems.append("R0b: refusal did not put the driver on the precomputed road route")
		d.held = true
		for frame in 360:
			traffic._process(1.0 / 60.0)
			if traffic._cut_refresh.is_empty():
				break
		if d.cut_pending or (planned and d.plan.searches != searches + 1):
			problems.append("R0b: sliced plan did not complete")
		var reverse_choices: PackedFloat32Array = d.cuts.get(pair.y, PackedFloat32Array())
		if not float(reverse_exit) in reverse_choices:
			problems.append("R0b: refusing the forward cut also removed its reverse direction")
		if d.route[pair.x] <= before[pair.x] or race.distances(r, 1)[pair.x] <= old_future[pair.x] \
				or d.cuts != r.table or not race.ready() or r.after.size() != race.legs.size():
			problems.append("R0b: refusal left stale driver or future-leg distances")
		race.end()
		traffic.remove(d)
		traffic.walker_index.clear(group)

	var clear_race := RaceSession.new()
	clear_race.setup(g, traffic, planner, cuts)
	clear_race.course(PackedInt32Array([g.e_b[edges.y]]))
	var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), edges.x, 0, g.e_s1[edges.x] - 6.0)
	d.v = 8.0
	clear_race.start(clear_race.add(d, "Clear crossing", profile, Vector2.ONE, {"cuts_of": {"cuts": 1.0}}))
	var at := _walker_on_cut(traffic, d, pair, crossing)
	var away := (g.node_pos[pair.y] - g.node_pos[pair.x]).normalized().orthogonal()
	traffic.walker_index.add(group, Vector3(at.x, 3.0, at.y))
	if not traffic._cut_clear(d, pair):
		problems.append("R0b: a walker 3 m above the cut blocked it")
	traffic.walker_index.clear(group)
	traffic.walker_index.add(group, Vector3(at.x + away.x * 3.0, 0.0, at.y + away.y * 3.0), Vector3(-away.x * 3.0, 0.0, -away.y * 3.0))
	if traffic._cut_clear(d, pair):
		problems.append("R0b: the next second of walker movement was missed")
	traffic.walker_index.clear(group)
	for f in 180:
		traffic._drive(d, 1.0 / 60.0)
		if d.in_conn and d.pos.distance_to(Vector3(at.x, 0.0, at.y)) < 8.0:
			break
	if not d.in_conn or not d.on_cut:
		problems.append("R0b: the racer did not enter the cleared cut")
	else:
		traffic.walker_index.add(group, Vector3(at.x, 0.0, at.y))
		var speed := d.v
		for f in 32:
			traffic._drive(d, 1.0 / 60.0)
		if not d.in_conn or d.v >= speed or d.pos.distance_to(Vector3(at.x, 0.0, at.y)) < d.length * 0.5 or d.cuts_refused != 0:
			problems.append("R0b: a late walker was driven through or caused a mid-cut replan")
		traffic.walker_index.clear(group)
		for f in 360:
			traffic._drive(d, 1.0 / 60.0)
			if d.edge == edges.y:
				break
		if d.edge != edges.y:
			problems.append("R0b: a late walker cleared the cut but the racer stayed stopped")
	clear_race.end()
	traffic.remove(d)

	_check_cut_retreat(traffic, planner, cuts, car, pair, edges)
	if "--cut-pack-profile" in OS.get_cmdline_user_args():
		_profile_cut_pack(traffic, planner, cuts, car, pair, edges, crossing)

	var reverse := Vector2i(pair.y, pair.x)
	var reverse_spans := RaceCuts.footways(reverse)
	var rev_in := int(g.node_in[pair.y][0])
	var rev := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), rev_in, 0, maxf(g.e_s0[rev_in], g.e_s1[rev_in] - 6.0))
	traffic._cut_to(rev, rev_in, reverse_exit)
	var rev_at := _walker_on_cut(traffic, rev, reverse, (reverse_spans[0] + reverse_spans[1]) * 0.5)
	traffic.walker_index.add(group, Vector3(rev_at.x, 0.0, rev_at.y))
	if traffic._cut_clear(rev, reverse):
		problems.append("R0b: a walker was missed on the reverse curve")
	traffic.walker_index.clear(group)
	traffic.remove(rev)
	traffic.queue_free()
	await process_frame


func _check_walker_index(traffic: Traffic, map: Node3D, cam: Camera3D) -> void:
	var people := Pedestrians.new()
	root.add_child(people)
	people.set_process(false)
	await people.setup(map, cam, traffic, {"paths": [{"k": "foot", "p": [0, 0, 20, 0], "w": 2.0}]})
	people.limit = 1
	people._alive[0] = 1
	people._alive_count = 1
	people._hi[0] = 20.0
	people._s[0] = 5.0
	people._pos[0] = Vector3(5.0, 0.0, 0.0)
	people._dir[0] = 1.0
	people._speed[0] = 1.0
	people._process(0.25)
	var index := traffic.walker_index
	var a := Vector2(6.0, -2.0)
	var b := Vector2(6.0, 2.0)
	var hit := index.first_hit(a, b, 0.0, 0.0, 0.2)
	var position := people._pos[0]
	people._process(0.0)
	if not is_finite(hit) or index.first_hit(a, b, 0.0, 0.0, 0.2) != hit or people._pos[0] != position:
		problems.append("R0b: a zero-delta pedestrian frame changed the walker or its indexed prediction")
	people.free()
	var layer := WalkerIndex.Layer.PAVEMENT
	for invalid: float in [NAN, INF]:
		index.add(layer, Vector3(0.0, invalid, 0.0))
		index.add(layer, Vector3.ZERO, Vector3(0.0, invalid, 0.0))
	if not index.is_empty():
		problems.append("R0b: the walker index accepted a non-finite position or velocity")
	index.clear(layer)


## Place a walker at the point of the driven curve whose chord projection is in the baked span.
func _walker_on_cut(traffic: Traffic, d: Traffic.Driver, cut: Vector2i, metres: float) -> Vector2:
	var g := traffic.graph
	var origin := g.node_pos[cut.x]
	var dir := origin.direction_to(g.node_pos[cut.y])
	var best := Vector2.INF
	var error := INF
	for j in ceili(d.conn_len * 2.0):
		var q := traffic._way_at(d, g.e_s1[d.edge] - d.s + j * 0.5)
		var miss := absf((q - origin).dot(dir) - metres)
		if miss < error:
			best = q
			error = miss
	return best


## A stationary occupant stays ahead. A second walker steps into the reverse path, then leaves.
func _check_cut_retreat(traffic: Traffic, planner: RacePlanner, cuts: RaceCuts, car: Node3D, pair: Vector2i, edges: Vector2i) -> void:
	var graph := traffic.graph
	var race := RaceSession.new()
	race.setup(graph, traffic, planner, cuts)
	race.course(PackedInt32Array([graph.e_b[edges.y]]))
	var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), edges.x, 0, graph.e_s1[edges.x] - 6.0)
	d.v = 8.0
	race.start(race.add(d, "Stationary crossing", Ladder.racer(4), Vector2.ONE, {"cuts_of": {"cuts": 1.0}}))
	for f in 180:
		traffic._drive(d, 1.0 / 60.0)
		if d.in_conn and d.cu >= 7.0:
			break
	if not d.on_cut or not d.in_conn or d.conn_len - d.cu < 8.0:
		problems.append("R0b: the retreat fixture did not reach the cut")
	else:
		var point := traffic._cut_point(d, -d.cu, d.cu + 6.0)
		var front := Vector3(point.x, 0.0, point.y)
		var crowds := Crowds.new()
		crowds._cut_corridor = traffic.cut_corridor_occupied
		crowds._cells[Vector2i.ZERO] = {}
		var site := {"n": 1, "kind": "chill", "id": "cut fixture", "cell": Vector2i.ZERO, "inst": [],
				"slots": [{"p": point, "y": 0.0, "yaw": 0.0, "shirt": Color.WHITE}]}
		crowds._place_site_figures(site, true)
		if not site["cut_held"] or not site["inst"].is_empty() or traffic.cut_corridor_occupied(front + Vector3.UP * 3.0):
			problems.append("R0b: static crowd placement ignored the committed corridor or its level")
		var index := traffic.walker_index
		index.add(WalkerIndex.Layer.CROWD_SITES, front)
		for f in 360:
			traffic._drive(d, 1.0 / 60.0)
			if d.cut_reversing:
				break
		if not d.cut_reversing or d.pos.distance_to(front) < d.length * 0.5:
			problems.append("R0b: the racer hit or failed to retreat from a stationary walker")
		else:
			var rear := traffic._reverse_point(d, 6.0)
			var initial_gap := d.pos.distance_to(rear)
			index.add(WalkerIndex.Layer.PAVEMENT, rear)
			for f in 120:
				traffic._drive(d, 1.0 / 60.0)
			if initial_gap <= d.length * 0.5 or not d.in_conn or not d.cut_reversing or d.back_v > 0.1 or d.pos.distance_to(rear) < d.length * 0.5:
				problems.append("R0b: reverse movement drove through a walker (conn %s, reversing %s, at %s rear %s, gap %.3f from %.3f, remaining %.3f)" % [d.in_conn, d.cut_reversing, d.pos, rear, d.pos.distance_to(rear), initial_gap, d.cu])
			index.clear(WalkerIndex.Layer.PAVEMENT)
			for f in 600:
				race._refresh_cut_step()
				traffic._drive(d, 1.0 / 60.0)
				if not d.cut_reversing:
					break
			if d.cut_reversing or d.on_cut or d.next_edge not in graph.node_out[pair.x] or not d.no_cut.has(pair):
				problems.append("R0b: the racer did not back onto the road with the cut excluded")
			crowds._place_site_figures(site, true)
			if site["cut_held"] or site["inst"].size() != 1:
				problems.append("R0b: an abandoned cut still reserved its crowd slots")
		index.clear(WalkerIndex.Layer.CROWD_SITES)
		crowds.free()
	race.end()
	traffic.remove(d)


## Eight Street Meet profiles on the same mapped crossing, with 60 Hz pavement, 15 Hz city life,
## 10 Hz crowd walkers and a stationary crowd publication every 0.5 s. Time only the index and
## approach clearance paths. Hold the approach positions fixed to keep the workload repeatable.
func _profile_cut_pack(traffic: Traffic, planner: RacePlanner, cuts: RaceCuts, car: Node3D, pair: Vector2i, edges: Vector2i, crossing: float) -> void:
	const FRAMES := 600
	var g := traffic.graph
	var race := RaceSession.new()
	race.setup(g, traffic, planner, cuts)
	race.course(PackedInt32Array([g.e_b[edges.y], g.e_b[edges.y]]))
	race.round_robin = true
	var pack: Array[Traffic.Driver] = []
	for i in 8:
		var lane := i % g.e_lanes[edges.x]
		var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), edges.x, lane, g.e_s1[edges.x] - 6.0)
		d.v = 8.0
		var profile := Ladder.club(i)
		race.start(race.add(d, "Meet %d" % i, profile, Ladder.CLUB_PACE, {"top": 30.0, "cuts_of": profile}))
		traffic._cut_to(d, edges.x, edges.y)
		traffic._line_sync(d)
		pack.append(d)
	var point := _walker_on_cut(traffic, pack[0], pair, crossing)
	var index := traffic.walker_index
	var periods := [1, 6, 30, 4]
	var counts := [60, 30, 32, 16]
	var samples := PackedInt32Array()
	var query_sum := 0
	var index_sum := 0
	var checks := 0
	for frame in FRAMES:
		g.clock += 1.0 / 60.0
		var start := Time.get_ticks_usec()
		for layer: int in periods.size():
			if frame % periods[layer] != 0:
				continue
			index.clear(layer)
			for i in counts[layer]:
				var at := Vector3(point.x + i % 8, 0.0, point.y + 90.0 + i / 8)
				index.add(layer, at, Vector3(1.0, 0.0, -1.0) if layer != WalkerIndex.Layer.CROWD_SITES else Vector3.ZERO)
			index.add(layer, Vector3(point.x, 3.0, point.y))
		var built := Time.get_ticks_usec()
		for d in pack:
			var previous := d.cut_check_slot
			if not traffic._cut_look(d):
				problems.append("R0b: the meet timing fixture refused a clear crossing")
			checks += int(d.cut_check_slot != previous)
		var done := Time.get_ticks_usec()
		index_sum += built - start
		query_sum += done - built
		samples.append(done - start)
	samples.sort()
	var commit := Time.get_ticks_usec()
	for d in pack:
		traffic._cut_look(d, true)
	var commit_cost := Time.get_ticks_usec() - commit
	print("traffic bodies: R0b 8-car meet, %d frames, %d approach checks, %.1f µs/frame clearance + %.1f µs/frame index, p95 %d µs, max %d µs, all 8 committing %.0f µs" % [
			FRAMES, checks, float(query_sum) / FRAMES, float(index_sum) / FRAMES, samples[ceili(FRAMES * 0.95) - 1], samples[-1], commit_cost])
	if checks < 790 or checks > 820:
		problems.append("R0b: the pack did not run its staggered 10 Hz checks")

	var at := Vector3(point.x, 0.0, point.y)
	index.add(WalkerIndex.Layer.PAVEMENT, at)
	var start := Time.get_ticks_usec()
	for d in pack:
		traffic._cut_look(d, true)
	var refusal_cost := Time.get_ticks_usec() - start
	for d in pack:
		if not d.cut_pending or d.on_cut or not d.plan.cut_restart_pending or d.next_edge not in g.node_out[pair.x]:
			problems.append("R0b: a simultaneous refusal did not choose the road and defer its search")
	var refresh_peak := 0
	for frame in 1000:
		start = Time.get_ticks_usec()
		var done := race._refresh_cut_step()
		refresh_peak = maxi(refresh_peak, Time.get_ticks_usec() - start)
		if done:
			break
	for d in pack:
		if d.cut_pending:
			problems.append("R0b: a pack replan remained pending")
	if race._filtered_distances.size() != 2:
		problems.append("R0b: equivalent pack exclusions did not share distance searches across two legs")
	print("traffic bodies: R0b 8 simultaneous refusals %d µs, most refresh work in one frame %d µs" % [refusal_cost, refresh_peak])
	race.end()
	for d in pack:
		traffic.remove(d)
	for layer: int in periods.size():
		index.clear(layer)


## The landing search runs while moving traffic still has its collision layers disabled.
func _landing_spot(traffic: Traffic) -> void:
	var game := Main.new()
	game.map = LandingMap.new()
	game.car = Main.Car.new()
	root.add_child(game.car)
	game.traffic = traffic
	game.flying = true
	var queued := Traffic.Driver.new()
	queued.pos = Vector3(AT.x, 0.0, AT.y)
	traffic.drivers().assign([queued])
	traffic._bodies_step(0.0)
	var landing := queued.pos
	var spot: Vector3 = game._free_car_spot(landing, 0.0)
	if not spot.is_equal_approx(landing + Vector3(4.0, 0.0, 0.0)):
		problems.append("B-08 landing with traffic bodies off picked %s beside a queued car at %s" % [spot, landing])
	game.car.free()
	game.map.free()
	game.free()


## Twelve closer cars under a viaduct must leave a collider for the car on the player's deck.
func _stacked_roads(traffic: Traffic) -> void:
	traffic.player_on_road = true
	traffic.player_pos = Vector3(AT.x, 6.0, AT.y)
	traffic.drivers().clear()
	for lane in 4:
		for row in 3:
			var below := Traffic.Driver.new()
			below.pos = Vector3(AT.x + (lane - 1.5) * 3.2, 0.0, AT.y + (row - 1) * 5.0)
			traffic.drivers().append(below)
	var beside := Traffic.Driver.new()
	beside.pos = traffic.player_pos + Vector3(0.0, 0.0, 8.0)
	traffic.drivers().append(beside)
	traffic._bodies_step(0.0)
	if not traffic._body_driver.has(beside):
		problems.append("D05 twelve cars below the viaduct took every collider from the car on the deck")


## Put isolated drivers on a straight approach so their braking and available room can be measured.
func _check_driver_clearance(map: Node3D, cam: Camera3D) -> void:
	var data := {"nodes": [0.0, 0.0, 200.0, 0.0, 400.0, 0.0], "scc": [1, 1, 1],
		"ctrl": [], "poles": [], "portals": [], "edges": [
			{"a": 0, "b": 1, "p": [0.0, 0.0, 200.0, 0.0], "k": "primary", "n": 2,
				"lw": 3.2, "o": 1.6, "v": 13.9, "s0": 1.0, "s1": 199.0},
			{"a": 1, "b": 2, "p": [200.0, 0.0, 400.0, 0.0], "k": "primary", "n": 2,
				"lw": 3.2, "o": 1.6, "v": 13.9, "s0": 1.0, "s1": 199.0},
		]}
	var g := LaneGraph.new(data, map)
	var traffic := Traffic.new()
	traffic.set_process(false)
	traffic.set_physics_process(false)
	root.add_child(traffic)
	traffic.setup(g, map, cam, {})
	traffic.player_on_road = false
	var car := Node3D.new()
	traffic.add_child(car)
	var to := Vector3(185.0, 0.0, 0.0)
	cam.global_transform = Transform3D(Basis.IDENTITY, to + Vector3(0.0, 80.0, 60.0)).looking_at(to, Vector3.UP)
	traffic._update_view()
	await process_frame
	_check_tram_crossing(traffic, car)
	_check_moving_tram(traffic, car)
	_check_player_level(traffic, car)
	traffic.queue_free()
	await process_frame


## A tram perpendicular to the road holds a racer even when the road-car look finds open space.
func _check_tram_crossing(traffic: Traffic, car: Node3D) -> void:
	var trams := _crossing_tram(traffic, Vector2(194.25, 1.6), Vector2.UP, 0.0)
	var tram := trams.trams[0]
	for mode: String in ["fresh look", "cached look", "ignore", "squeeze"]:
		var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), 0, 0, 190.0)
		d.race_accel = 4.0
		traffic.race_to(d, 2, traffic.graph.distances_to(2))
		d.v = 8.0
		var clearance := 0.16
		tram.s = 1005.25
		trams._pose(tram)
		if mode == "cached look":
			traffic._tick = 1 - (d.slot & 1)
			d.look_tick = traffic._tick - 1
			d.look_gap = INF
			d.look_seen = false
		elif mode == "ignore":
			d.cross_ignore = 3.0
		elif mode == "squeeze":
			d.squeeze = 3.0
		var start := d.s
		traffic._junction_conflicts()
		traffic._drive(d, 1.0 / 60.0)
		if d.s > start + clearance or d.v > 0.01:
			problems.append("CH-01 %s: racer drove %.2f m into the tram clearance at %.1f m/s" % [mode, d.s - start, d.v])
		tram.s = 1050.0
		trams._pose(tram)
		traffic._junction_conflicts()
		traffic._drive(d, 1.0 / 60.0)
		if d.v <= 0.01:
			problems.append("CH-01 %s: the racer still waited after the tram cleared" % mode)
		traffic.remove(d)
	traffic.trams = null
	trams.queue_free()


## Place the player on, above or below the same projected line and exercise each driving response.
func _check_player_level(traffic: Traffic, car: Node3D) -> void:
	traffic.player_on_road = true
	var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), 0, 0, 100.0)
	var at := d.pos
	var curve := PackedVector2Array()
	for k in 4:
		curve.append(Vector2(at.x + k, at.z))
	for y: float in [0.0, -6.0, 6.0]:
		var same := y == 0.0
		traffic.player_pos = at + Vector3(0.0, y, 0.0)
		var side := traffic._side_room(d, d.off, d.off + 0.5)
		if is_equal_approx(side, d.off + 0.5) == same or traffic._player_in(d, curve) != same:
			problems.append("CH-06 y=%+.0f: player affected sideways or turning room on the wrong level" % y)
		traffic.player_pos.x = at.x - 4.0
		if (traffic._room_behind(d).y == 2.0) != same:
			problems.append("CH-06 y=%+.0f: wrong player level for reversing room" % y)
		traffic.player_pos.x = at.x + 3.0
		if traffic._coming_out(d, -1) != same:
			problems.append("CH-06 y=%+.0f: wrong player level for waiting before reversing" % y)
		traffic._pass_cars(d, d.s)
		if (not traffic._pl_rear.is_empty()) != same:
			problems.append("CH-06 y=%+.0f: wrong player level for passing" % y)
		d.v = 4.0
		traffic._drive(d, 1.0 / 60.0)
		if (d.v < 4.0) != same:
			problems.append("CH-06 y=%+.0f: wrong player level for braking" % y)
		traffic.teleport(d, 0, 0, 100.0)
	traffic.remove(d)
	traffic.player_on_road = false


## Run the actual tram integrator on a long track through the road fixture.
func _crossing_tram(traffic: Traffic, at: Vector2, axis: Vector2, y: float) -> Trams:
	var trams := Trams.new()
	traffic.add_child(trams)
	trams.set_process(false)
	trams.traffic = traffic
	trams.player_on_road = false
	traffic.trams = trams
	trams._pts.append(PackedVector2Array([at - axis * 1000.0, at + axis * 1000.0]))
	trams._cum.append(PackedFloat32Array([0.0, 2000.0]))
	trams._len.append(2000.0)
	trams._pred.append(PackedInt32Array())
	trams._halts.append(PackedFloat32Array())
	var heights := PackedFloat32Array()
	heights.resize(252)
	heights.fill(y)
	trams._heights.append(heights)
	var tram := Trams.Tram.new()
	tram.trail.append(0)
	for k in 3:
		var body := AnimatableBody3D.new()
		body.sync_to_physics = false
		trams.add_child(body)
		body.add_child(Node3D.new())
		tram.cars.append(body)
	trams.trams.append(tram)
	return trams


func _check_moving_tram(traffic: Traffic, car: Node3D) -> void:
	var home := traffic.view_centre
	for mode: String in ["mutual wait", "inside sweep", "camera away", "nose past crossing"]:
		traffic.view_centre = home
		var offscreen := mode == "camera away"
		var nose_past := mode == "nose past crossing"
		var crossing := Vector2(189.05 if nose_past else 194.05, 1.6)
		var trams := _crossing_tram(traffic, crossing, Vector2.UP, 0.0)
		var tram := trams.trams[0]
		var start := 190.0
		tram.s = 999.0
		match mode:
			"nose past crossing":
				start = 184.8
				tram.s = 1000.2
				tram.v = 0.5
			"mutual wait":
				start = 186.0
			"inside sweep":
				start = 190.45
				tram.v = 0.5
			"camera away":
				tram.s = 1005.25
				tram.v = 5.0
		trams._pose(tram)
		var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), 0, 0, start)
		d.race_accel = 4.0
		traffic.race_to(d, 2, traffic.graph.distances_to(2))
		d.v = 12.0 if mode == "mutual wait" or nose_past else 0.0
		if offscreen:
			traffic.view_centre = home + Vector2(600.0, 0.0)
		var waited := false
		for k in 60 * 30:
			traffic._tick += 1
			traffic._junction_conflicts()
			traffic._drive(d, 1.0 / 60.0)
			trams._process(1.0 / 60.0)
			if k == 0 and mode == "inside sweep" and tram.v > 0.0:
				problems.append("CH-01a the tram did not wait for the racer inside its sweep")
			if k == 29:
				waited = d.s <= start + 0.1 and tram.s <= 999.1
				if nose_past and (tram.s <= 1000.3 or d.s + d.length * 0.5 > crossing.x - Trams.HALF_WIDTH - Trams.SWEEP):
					problems.append("CH-01d the tram nose arrived first but the racer did not yield")
			if offscreen and k == 59 and d.s > start + 0.1:
				problems.append("CH-01b camera away: racer entered while the simulated tram occupied the crossing")
			if d.edge == 1 and d.s > 3.0 and tram.s > 1035.0:
				break
		if d.edge != 1 or tram.s <= 1035.0:
			problems.append("CH-01 %s: crossing did not clear (racer edge %d at %.2f, tram at %.2f)" % [mode, d.edge, d.s, tram.s])
		if mode == "inside sweep" and waited:
			problems.append("CH-01a a racer already in the tram sweep waited instead of clearing")
		traffic.remove(d)
		traffic.trams = null
		trams.queue_free()
	traffic.view_centre = home


func _check_map_clearance(data: Dictionary, cam: Camera3D) -> void:
	var map: Node3D
	if ResourceLoader.exists("res://map/index.res"):
		map = (load("res://map/index.res") as PackedScene).instantiate()
		map.data = map.index_data
		map.hydrate_heights()
	else:
		map = Main.MapBuilder.new()
		map.setup_streamed(data, ShaderMaterial.new(), ShaderMaterial.new())
	root.add_child(map)
	var g := LaneGraph.new(map.data["graph"], map)
	var traffic := Traffic.new()
	root.add_child(traffic)
	traffic.setup(g, map, cam, {})
	traffic.set_process(false)
	traffic.set_physics_process(false)
	var car := Node3D.new()
	traffic.add_child(car)
	_check_ramp(traffic, car)
	_check_ramp_pass(traffic, car)
	_check_bridge_tram(traffic, car)
	traffic.queue_free()
	map.queue_free()
	await process_frame


## The car ahead is stopped on the same uphill lane of the real map.
func _check_ramp(traffic: Traffic, car: Node3D) -> void:
	var g := traffic.graph
	var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), 742, 0, 2.0)
	var q := g.point_at(742, 31.0, g.lane_offset(742, 0))
	traffic.player_pos = Vector3(q.x, g.height(742, 31.0), q.y)
	traffic.player_on_road = true
	d.v = 12.0
	traffic._drive(d, 1.0 / 60.0)
	var rise := traffic.player_pos.y - d.pos.y
	if rise < 3.0 or d.v >= 12.0:
		problems.append("CH-06a ramp 742: %.2f m uphill and 29 m ahead, driver went from 12 to %.3f m/s" % [rise, d.v])
	traffic.remove(d)
	traffic.player_on_road = false


## A stationary leader and a player further down the same lane leave no room to pass.
func _check_ramp_pass(traffic: Traffic, car: Node3D) -> void:
	const EDGE := 4027
	var g := traffic.graph
	var player := g.point_at(EDGE, 70.0, g.lane_offset(EDGE, 0))
	var lead := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), EDGE, 0, 55.0)
	lead.v = 0.0
	var finish := g.nearest_node(Vector2.ZERO)
	var route := g.distances_to(finish)
	for same_level: bool in [true, false]:
		var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), EDGE, 0, 25.0)
		d.v = 18.0
		d.race_top = 30.0
		d.race_accel = 7.0
		traffic.race_to(d, finish, route)
		var lane_y := g.height(EDGE, 70.0)
		traffic.player_pos = Vector3(player.x, lane_y if same_level else lane_y + 7.0, player.y)
		traffic.player_on_road = true
		if d.pos.y - lane_y <= LaneGraph.ROAD_LEVEL_GAP:
			problems.append("CH-06b edge 4027 fixture lacks the height drop")
		traffic._drive(d, 1.0 / 60.0)
		if (d.pass_t > 0.0) == same_level:
			problems.append("CH-06b edge 4027: wrong passing decision with same lane level = %s" % same_level)
		traffic.remove(d)
	traffic.remove(lead)
	traffic.player_on_road = false


## The rails cross the Andersa overpass in plan view, about 6.6 m below its deck.
func _check_bridge_tram(traffic: Traffic, car: Node3D) -> void:
	var g := traffic.graph
	var at := Vector2(-1936.0, -2674.8)
	var axis := Vector2(0.9096, -0.4155).normalized()
	var trams := _crossing_tram(traffic, at, axis, traffic.map.terrain_height(at.x, at.y))
	var tram := trams.trams[0]
	tram.s = 1005.25
	trams._pose(tram)
	var d := traffic.add_node_driver(car, Vector3(1.8, 1.5, 4.0), 2537, 0, g.project(2537, at) - 4.1)
	var finish := g.nearest_node(Vector2.ZERO)
	d.race_accel = 4.0
	traffic.race_to(d, finish, g.distances_to(finish))
	d.v = 8.0
	traffic._junction_conflicts()
	traffic._drive(d, 1.0 / 60.0)
	if d.tram_gap < INF or absf(d.pos.y - tram.pos.y) < 5.0:
		problems.append("CH-01c Andersa 2537: the bridge racer yielded to the tram below")
	# Give the tram a car right above the rails, where height is the only separation.
	tram.s = 998.0
	tram.v = 0.0
	trams._pose(tram)
	d.pos = Vector3(at.x, d.pos.y, at.y)
	trams._process(1.0 / 60.0)
	if tram.v <= 0.0:
		problems.append("CH-01c Andersa 2537: the tram yielded to a stationary racer on the deck")
	traffic.remove(d)
	traffic.trams = null
	trams.queue_free()


## A 2 m alley fits the 1.8 m car but none of the 2.2 m clearance boxes. The junction is open.
func _blocked_tow() -> void:
	var game := BlockedTow.new()
	game.car = Main.Car.new()
	game.car.process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(game.car)
	game.map = LandingMap.new()
	game.hud = Fakes.Hud.new()
	var obstacle := StaticBody3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(26.0, 2.0, 54.0)
	for x in [-14.0, 14.0]:
		var shape := CollisionShape3D.new()
		shape.shape = box
		shape.position.x = x
		obstacle.add_child(shape)
	root.add_child(obstacle)
	await physics_frame
	await physics_frame
	game._tow_to_lane("check")
	if game.car.global_position.distance_to(Vector3(40.0, 0.0, 0.0)) > 0.01:
		problems.append("B-22 roadside assistance reports success at the original blocked spot")
	for node: Node in [obstacle, game.car, game.hud, game.map, game]:
		node.free()


class BlockedTow extends Main:
	func _lane_spot(at: Vector3, yaw: float) -> Array:
		return [at, yaw]

	func _node_spot(_at: Vector3) -> Array:
		return [Vector3(40.0, 0.0, 0.0), 0.0]
