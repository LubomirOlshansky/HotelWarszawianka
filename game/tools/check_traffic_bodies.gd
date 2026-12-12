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
