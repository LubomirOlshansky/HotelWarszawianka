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
## Prints "check_traffic_bodies: OK (...)" or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_traffic_bodies.gd [-- --verbose]

const Traffic := preload("res://scripts/traffic.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Trams := preload("res://scripts/trams.gd")
const Fakes := preload("res://tools/fakes.gd")
const Main := preload("res://scripts/main.gd")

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
	# Code review 13 Dec: a stopped player across the rails, centre 2.8 m off the track but the 4 m box reaching
	# 0.8 m from it (inside the tram's half width), stops the tram like a road car does.
	trams.player_on_road = true
	trams.player_yaw = PI * 0.5
	var stops := {}
	for off: float in [2.8, 4.5]:  # 4.5 m: the box clears the tram, nothing to stop for
		tram.s = 998.2  # the nose ~3.4 m short of the crossing, going towards it
		tram.v = 8.0
		tram.sweep.clear()
		trams._pose(tram)
		trams.player_pos = Vector3(194.25 + off, 0.0, 1.6)
		trams._move(tram, 1.0 / 60.0)
		stops[off] = tram.v
	if float(stops[2.8]) > 0.01 or float(stops[4.5]) < 0.5:
		problems.append("review 13 Dec: tram vs a player across the rails (2.8 m off: v %.2f, 4.5 m off: v %.2f)" % [stops[2.8], stops[4.5]])
	# A distant player leaves the sweep empty (no box test far from the tram).
	tram.s = 998.2
	tram.v = 8.0
	tram.sweep.clear()
	trams._pose(tram)
	trams.player_pos = Vector3(194.25 + 300.0, 0.0, 1.6)
	trams._move(tram, 1.0 / 60.0)
	if not tram.sweep.is_empty() or tram.v < 7.0:
		problems.append("review 13 Dec: a player 300 m away sweeps or slows the tram (v %.2f)" % tram.v)
	# A heli landing box on the tram's body overlaps; one 30 m off does not.
	tram.s = 1005.25
	trams._pose(tram)
	var on_tram: Vector3 = tram.crossing_at[0]
	var landing := Vector3(2.2, 1.0, 4.4)
	if not trams.overlaps_car_box(Transform3D(Basis.IDENTITY, on_tram + Vector3(0, 0.9, 0)), landing) \
			or trams.overlaps_car_box(Transform3D(Basis.IDENTITY, on_tram + Vector3(30.0, 0.9, 30.0)), landing):
		problems.append("review 13 Dec: tram footprint vs a landing box (on it must overlap, 30 m off must not)")
	# A shorter set than its built cars (n_cars < cars.size()): the footprint has n_cars entries; reading
	# past them was an out-of-bounds error on the teleport run (14 Dec).
	var built := tram.n_cars
	tram.n_cars = maxi(1, tram.cars.size() - 1)
	tram.footprint_current = false
	var short_ok: bool = not trams.overlaps_car_box(Transform3D(Basis.IDENTITY, on_tram + Vector3(30.0, 0.9, 30.0)), landing)
	if tram.crossing_half.size() != tram.n_cars or not short_ok:
		problems.append("trams: a set shorter than its built cars must keep its footprint to n_cars")
	tram.n_cars = built
	tram.footprint_current = false
	trams.player_on_road = false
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
