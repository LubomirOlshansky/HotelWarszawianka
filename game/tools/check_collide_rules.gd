extends SceneTree
## The city objects plan, step 6 (docs/design/drivable-city-build.md "Item 2. Collision answer v2"):
## the collision answer's table (collide_rules.gd) and the car that applies it (car.gd).
##   table    every v2 preset keeps no more along a wall the harder it is met (monotonic in the
##            angle), soft >= mid >= firm, a graze (GRAZE_DEG) keeps 97 / 90 / 80 %; no answer of
##            any preset sends more speed out than went in; the traffic shares (car_keep,
##            shove_side) stay in 0..1 and order as the spec says; the ghosting time
##   numbers  collide_rules.gd's v1 numbers and profile ids are car.gd's own
##   v1       the 12 wall cases (10, 30, 60, 85 deg at 8, 14, 22 m/s): the real car with the
##            default preset (car.gd's own block, untouched) leaves the first contact frame with
##            exactly the velocity the v1 table says (keep_along x exp(-scrape / 60) along the wall,
##            bounce off it), within 0.01 m/s
##   hits     mid2 followed for 2.5 s, the gas held: straight on into a wall, and into a 0.4 m post at the
##            car's middle and near its edge, at 8, 14 and 22 m/s. The nose never jumps; head-on it springs
##            back and is under way again; the post at the edge is glanced off, never stopped at
##   mid      the same 12 cases with --collide=mid's answer: the velocity out is the table's
##            (keep_along along the wall, bounce off it), never more than went in, and the head-on
##            case's nose kicked off the wall
## No map. Exits 1 on a problem.
##
##   godot --headless --path game --fixed-fps 60 --script res://tools/check_collide_rules.gd

const Car := preload("res://scripts/car.gd")
const CollideRules := preload("res://scripts/collide_rules.gd")

const ANGLES: Array[float] = [10.0, 30.0, 60.0, 85.0]
const SPEEDS: Array[float] = [8.0, 14.0, 22.0]
## The wall's face toward the car (z), and how far from it the car's nearest corner starts (m).
const FACE := -9.5
const GAP := 0.3
const TOL := 0.01
## Mid2: the most the nose may turn in one step (deg). More is a jump that the camera behind the car shows.
const SNAP_MOST := 6.0

var _problems: Array[String] = []
var _cases: Array[Dictionary] = []
var _i := -1
var _world: Node3D
var _car: Car
var _prev := Vector3.ZERO
var _yaw0 := 0.0
var _frames := 0
var _measuring_contacts := true


func _initialize() -> void:
	preload("res://tools/fakes.gd").require_fixed_fps(self, "check_collide_rules")
	_measure()
	_table()
	_mid2()
	_numbers()
	for mover: Script in [preload("res://scripts/trams.gd"), preload("res://scripts/trains.gd")]:
		if mover.get_script_constant_map().get("CONTACT_VELOCITY") != CollideRules.CONTACT_VELOCITY:
			_problems.append("%s: its CONTACT_VELOCITY meta name is not collide_rules.gd's" % mover.resource_path)
	for preset: StringName in [CollideRules.V1, CollideRules.MID, CollideRules.MID2]:
		for a in ANGLES:
			for s in SPEEDS:
				_cases.append({"preset": preset, "angle": a, "speed": s})
	_check_multiple_contacts()


## Mid2 cases for player velocity, class limits and the yaw envelope.
func _mid2() -> void:
	var rules := CollideRules
	var axis := Vector3.FORWARD
	var n := Vector3.BACK
	var player := axis * 20.0
	var follow := rules.mover_velocity(player, axis * 19.0, n, axis, 1.2)
	var stopped := rules.mover_velocity(player, Vector3.ZERO, n, axis, rules.stopped_mover_push(true, 20.0))
	var mid := 20.0 * rules.car_keep(rules.MID, 90.0, 0.0) - 1.2
	if not follow.is_equal_approx(axis * 19.75) or not stopped.is_equal_approx(axis * mid):
		_problems.append("Mid2 follow %s or stopped %s differs from 19.75 / %.2f m/s" % [follow, stopped, mid])
	var cap := rules.mover_velocity(axis * 12.0, -axis * 100.0, n, axis, 0.0)
	var shove := rules.mover_velocity(axis, -axis * 100.0, n, axis, 0.0)
	var swipe := rules.mover_velocity(Vector3(3.0, 0.0, -20.0), axis * 19.0, Vector3.LEFT, axis, 0.0)
	if not cap.is_equal_approx(-axis * 2.0) or not shove.is_equal_approx(-axis) or not is_equal_approx(swipe.z, -20.0):
		_problems.append("Mid2 reversal, total speed or tangent cap failed")
	var size := Vector3(1.8, 1.5, 4.2)
	var side := Vector3.RIGHT * 20.0
	var off_centre := Vector3.FORWARD
	var hit := rules.traffic_hit(20.0, rules.Vehicle.CAR, side, Vector3.LEFT, off_centre, Basis.IDENTITY, size)
	var heavy := rules.traffic_hit(20.0, rules.Vehicle.HEAVY, side, Vector3.LEFT, off_centre, Basis.IDENTITY, size)
	var centre := rules.traffic_hit(20.0, rules.Vehicle.CAR, side, Vector3.LEFT, Vector3.ZERO, Basis.IDENTITY, size)
	var mirror := rules.traffic_hit(20.0, rules.Vehicle.CAR, side, Vector3.LEFT, -off_centre, Basis.IDENTITY, size)
	if heavy != Vector4.ZERO or centre.z != 0.0 or hit.z == 0.0 or hit.z != -mirror.z or absf(hit.y) != 4.0:
		_problems.append("Mid2 heavy, centred hit, signed lever or 4 m/s shove limit failed")
	for trial: Vector2 in [Vector2(1.99, 0.0), Vector2(2.0, 0.20), Vector2(5.0, 0.45),
			Vector2(10.5, 0.85), Vector2(18.0, 1.4), Vector2(40.0, 2.0)]:
		var got := rules.traffic_hit(trial.x, rules.Vehicle.CAR, side, Vector3.LEFT, off_centre, Basis.IDENTITY, size)
		if not is_equal_approx(got.w, trial.y):
			_problems.append("Mid2 daze at %.2f m/s: %.2f s, expected %.2f s" % [trial.x, got.w, trial.y])
	var police := rules.traffic_hit(40.0, rules.Vehicle.POLICE, side, Vector3.LEFT, off_centre, Basis.IDENTITY, size)
	var racer := rules.traffic_hit(40.0, rules.Vehicle.RACER, side, Vector3.LEFT, off_centre, Basis.IDENTITY, size)
	if not is_equal_approx(police.w, 1.0) or not is_equal_approx(racer.w, 0.9) \
			or not is_equal_approx(rules.hit_offset_cap(40.0, rules.Vehicle.VAN), 1.4) \
			or not is_equal_approx(rules.hit_offset_cap(40.0, rules.Vehicle.POLICE), 1.3) \
			or not is_equal_approx(rules.hit_offset_cap(40.0, rules.Vehicle.RACER), 1.6):
		_problems.append("Mid2 police/racer daze caps or class displacement limits failed")
	var yaw := Vector2.ZERO
	for tick in 180:
		if tick < 60:
			yaw.y = rules.HIT_YAW_SPEED
		yaw = rules.hit_yaw_step(yaw.x, yaw.y, 1.0 / 60.0, tick < 60)
		if absf(yaw.x) > deg_to_rad(30.001):
			_problems.append("Mid2 yaw exceeded 30 degrees")
			break
	if absf(yaw.x) > rules.HIT_SETTLED:
		_problems.append("Mid2 yaw failed to settle")
	print("  Mid2 table: follow %.2f m/s, stopped %.2f m/s, head-on %.2f m/s reverse" % [
		follow.length(), stopped.length(), cap.length()])


## Relative closing, own approach and incidence, including a strong hit with no player fault.
func _measure() -> void:
	var cases := {
		"follow 20 into 19": [20.0, 19.0, 1.0, 1.0],
		"20 into stopped": [20.0, 0.0, 20.0, 20.0],
		"head-on 12/-12": [12.0, -12.0, 24.0, 12.0],
		"rear-ended while stopped": [0.0, -12.0, 12.0, 0.0],
		"pulling away": [19.0, 20.0, 0.0, 0.0],
	}
	for label: String in cases:
		var c: Array = cases[label]
		var got := CollideRules.measure(Vector3(0.0, 5.0, -c[0]), Vector3(0.0, -3.0, -c[1]), Vector3.BACK)
		var want := Vector3(c[2], c[3], PI * 0.5 if c[2] > 0.0 else 0.0)
		if not got.is_equal_approx(want):
			_problems.append("%s: measured %s, expected %s" % [label, got, want])
	var wall := CollideRules.measure(Vector3(12.0, 0.0, -9.0), Vector3.ZERO, Vector3.BACK)
	if not wall.is_equal_approx(Vector3(9.0, 9.0, atan2(9.0, 12.0))):
		_problems.append("wall: expected the same 9 m/s normal approach and a glancing angle")
	if CollideRules.measure(Vector3.FORWARD, Vector3.ZERO, Vector3.UP) != Vector3.ZERO:
		_problems.append("vertical contact should have no horizontal impact")
	print("  measure: following, stopped, head-on, rear-ended, separating, wall and vertical normal")


## Mid2 step by step: what a player sees from behind the car.
func _check_hits() -> void:
	for s in SPEEDS:
		await _hit("wall", INF, s)
		await _hit("post, middle", 0.0, s)
		await _hit("post, edge", 0.75, s)
		# PT-44: the end of a low wall or a stop's shelter, hard to see from the car, is no dead stop.
		await _hit("wall's end", 0.2, s, false, &"struct_wall")
	await _hit("two posts", 0.75, 14.0, true)
	await _bus_corners()
	_check_let_go()


## A thin post inboard of the bus's corner needs the wider static slip. At the actual
## front corner the outside turn can pivot, even though the hatch's nose is 2 m back.
func _bus_corners() -> void:
	var world := Node3D.new()
	root.add_child(world)
	var car := Car.new()
	car.set_model("ogorek")
	car.collide = CollideRules.MID
	world.add_child(car)
	car.set_physics_process(false)
	var post := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.1, 2.0, 0.1)
	shape.shape = box
	post.add_child(shape)
	world.add_child(post)
	for pivot: bool in [false, true]:
		car.position = Vector3.ZERO
		post.position = Vector3(car.half.x - 0.1 if pivot else 0.43, 1.0, -car.half.y - 0.25)
		await physics_frame
		car.velocity = Vector3.FORWARD * 20.0
		car.move_and_slide()
		if car.get_slide_collision_count() != 1:
			_problems.append("bus corner fixture: expected one nose contact")
			continue
		if pivot:
			car._n_hist.assign([Vector3.BACK, Vector3.BACK, Vector3.BACK])
			car._corner_pivot(Vector3.FORWARD * 20.0, Vector3.BACK.rotated(Vector3.UP, -PI / 3.0),
					Vector3.FORWARD, 20.0)
			if car.pivots == 0:
				_problems.append("bus pivot did not recognise its own front corner")
		else:
			car._slide_hits.assign([car.get_slide_collision(0)])
			if not car._corner_slip(20.0, 1.0 / 60.0, 1):
				_problems.append("bus slip did not clear the post inboard of its front corner")
	world.free()


## The player's own word ends the turn that a hit still owes, and so do the brake, parking and another preset.
func _check_let_go() -> void:
	var cases := {
		"nothing": [func(_c: Car) -> void: pass, true],
		"stick held into the wall": [func(c: Car) -> void: c.target_dir = Vector3(0.3, 0.0, -1.0).normalized(), true],
		"stick off the wall, the other way": [func(c: Car) -> void: c.target_dir = Vector3(1.0, 0.0, 0.5).normalized(), false],
		"strip the other way": [func(c: Car) -> void: c.steer = -1.0, false],
		"brake": [func(c: Car) -> void: c.braking = true, false],
		"parked": [func(c: Car) -> void: c.parked = true, false],
		"old medium picked": [func(c: Car) -> void: c.collide = CollideRules.MID, false],
	}
	for label: String in cases:
		var car := Car.new()
		car.collide = CollideRules.MID2
		root.add_child(car)
		car.set_physics_process(false)
		car._wall_normal = Vector3.BACK
		car._contact = 0.2
		car._hit_turn = 0.6
		(cases[label][0] as Callable).call(car)
		car._step(1.0 / 60.0)
		if (car._hit_turn != 0.0) != bool(cases[label][1]):
			_problems.append("let go: with %s the hit %s turning the nose" % [label, "went on" if car._hit_turn != 0.0 else "stopped"])
		car.free()
	print("  let go: %d ways" % cases.size())


func _hit(what: String, off: float, s: float, second := false, cls := &"") -> void:
	var world := Node3D.new()
	root.add_child(world)
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	if off == INF:
		var box := BoxShape3D.new()
		box.size = Vector3(400.0, 4.0, 0.4)
		shape.shape = box
	else:
		var post := CylinderShape3D.new()
		post.radius = 0.2
		post.height = 4.0
		shape.shape = post
	body.add_child(shape)
	body.set_meta(&"solid", cls)
	body.position = Vector3(0.0 if off == INF else off, 2.0, -3.0)
	world.add_child(body)
	if second:
		# Right behind the first, where the slip past it leads: met squarely it is a hit of its own.
		var next := body.duplicate() as StaticBody3D
		next.position = Vector3(-0.35, 2.0, -5.0)
		world.add_child(next)
	var car := Car.new()
	car.collide = CollideRules.MID2
	world.add_child(car)
	car.set_physics_process(false)
	car.vel = Vector3(0.0, 0.0, -s)
	car.forward_speed = s
	car.throttle = 0.6
	var snap := 0.0
	var backed := false  # thrown back is not reversing: the pedal and the steering must not say so
	var back := 0.0
	var least := s
	var sideways := 0.0
	for i in 150:
		await physics_frame
		var yaw := car.rotation.y
		car._step(1.0 / 60.0)
		backed = backed or car.backing()
		snap = maxf(snap, absf(rad_to_deg(angle_difference(yaw, car.rotation.y))))
		back = maxf(back, car.vel.z)
		least = minf(least, car.vel.length())
		if i < 30:
			sideways = maxf(sideways, absf(car.vel.x))
	var end := car.vel.length()
	var ok := snap <= SNAP_MOST and not backed and car.unsticks == 0 and end >= 4.0
	if off == INF or off == 0.0 or second:
		ok = ok and back >= 1.0 and sideways <= s * 0.5
	else:
		ok = ok and back <= 0.0 and least >= s * 0.55
	if off != INF:
		ok = ok and car.global_position.z < -5.0
	if not ok:
		_problems.append("hits: %s at %.0f m/s failed" % [what, s])
	print("  hits %-12s %4.1f m/s: nose %.1f deg a step at most, back %.1f m/s, slowest %.1f, sideways %.1f, after 2.5 s %.1f m/s at z %.1f %s" % [
			what, s, snap, back, least, sideways, end, car.global_position.z, "ok" if ok else "FAIL"])
	world.free()


## Two movers on different normals, one pressure and bump each, one impact for the stronger hit.
func _check_multiple_contacts() -> void:
	await physics_frame
	var world := Node3D.new()
	root.add_child(world)
	var car := Car.new()
	world.add_child(car)
	car.set_physics_process(false)
	var front := _moving_box(world, Vector3(0, 0.75, -4.03), Vector3(1.8, 1.5, 4.0), Vector3(0.0, 0.0, -6.0))
	var side := _moving_box(world, Vector3(1.94, 0.75, 0), Vector3(2.0, 1.5, 4.0), Vector3(-3.0, 0.0, 0.0))
	var pressure: Dictionary[Object, float] = {}
	var bumps: Array[Object] = []
	var impacts: Array[Object] = []
	var feedback: Array[Object] = []
	car.bump_pressure.connect(func(body: Object, closing: float) -> void:
		if pressure.has(body):
			_problems.append("C05: duplicate pressure for one collider in the same step")
		pressure[body] = closing)
	car.bumped.connect(func(body: Object, _closing: float) -> void: bumps.append(body))
	car.impact.connect(func(body: Object, _closing: float) -> void: impacts.append(body))
	car.collision_feedback.connect(func(body: Object, _tier: CollideRules.Feedback, _point: Vector3,
			_normal: Vector3, _incoming: Vector3) -> void: feedback.append(body))
	await physics_frame
	car.vel = Vector3(8.0, 0.0, -12.0)
	car._step(1.0 / 60.0)
	if pressure.size() != 2 or bumps.size() != 2 or not pressure.has_all([front, side]) or impacts != [side]:
		_problems.append("C05: expected two movers with one stronger impact, got %d pressure, %d bumps, %d impacts" % [
				pressure.size(), bumps.size(), impacts.size()])
	else:
		print("  C05: two movers in one tick, closing %.2f / %.2f m/s, strongest side" % [pressure[front], pressure[side]])
	if feedback != [side]:
		_problems.append("C05: simultaneous episodes should play one burst for the strongest hit, got %d" % feedback.size())
	world.free()
	await _check_hits()
	_measuring_contacts = false


func _moving_box(world: Node3D, at: Vector3, size: Vector3, v: Vector3) -> AnimatableBody3D:
	var body := AnimatableBody3D.new()
	body.sync_to_physics = false
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	body.position = at
	body.set_meta(CollideRules.CONTACT_VELOCITY, func() -> Vector3: return v)
	world.add_child(body)
	return body


func _table() -> void:
	var graze := {CollideRules.SOFT: 0.97, CollideRules.MID: 0.90, CollideRules.FIRM: 0.80}
	for p: StringName in graze:
		var k := CollideRules.keep_along(p, CollideRules.GRAZE_DEG)
		if absf(k - float(graze[p])) > 0.0001:
			_problems.append("%s keeps %.3f at a graze (%.0f deg), not %.2f" % [p, k, CollideRules.GRAZE_DEG, graze[p]])
	for p: StringName in CollideRules.PRESETS:
		for prof in [CollideRules.CRUISE, CollideRules.SPORT, CollideRules.GROUNDED]:
			var last := INF
			for a in range(0, 91):
				for s: float in [0.5, 2.0, 5.0, 12.0, 30.0]:
					var ans := CollideRules.answer(p, prof, s, float(a), &"building")
					var out := sqrt(pow(float(ans["keep_along"]), 2.0) + pow(float(ans["bounce"]), 2.0))
					if out > 1.0 + 0.0001:
						_problems.append("%s at %d deg, %.1f m/s sends %.3f of the speed out" % [p, a, s, out])
					if float(ans["keep_along"]) < 0.0 or float(ans["bounce"]) < 0.0 or float(ans["kick_deg"]) < 0.0:
						_problems.append("%s at %d deg: a negative share %s" % [p, a, ans])
				var keep := float(CollideRules.answer(p, prof, 10.0, float(a))["keep_along"])
				if keep > last + 0.00001:
					_problems.append("%s keeps more at %d deg (%.3f) than at %d (%.3f)" % [p, a, keep, a - 1, last])
				last = keep
	for a in range(0, 91, 5):
		var soft := CollideRules.keep_along(CollideRules.SOFT, float(a))
		var mid := CollideRules.keep_along(CollideRules.MID, float(a))
		var firm := CollideRules.keep_along(CollideRules.FIRM, float(a))
		if not (soft >= mid and mid >= firm):
			_problems.append("at %d deg soft %.2f, mid %.2f, firm %.2f are out of order" % [a, soft, mid, firm])
	# The head-on kick: only over HEADON_DEG and HEADON_SPEED, 15-25 deg; v1 never kicks.
	var kick_hi := float(CollideRules.answer(CollideRules.MID, 0, 14.0, 90.0)["kick_deg"])
	var kick_lo := float(CollideRules.answer(CollideRules.MID, 0, 14.0, 76.0)["kick_deg"])
	if not (kick_hi <= 25.0 and kick_lo >= 15.0 and kick_hi >= kick_lo):
		_problems.append("the head-on kick is %.0f-%.0f deg, not 15-25" % [kick_lo, kick_hi])
	if float(CollideRules.answer(CollideRules.MID, 0, 3.0, 90.0)["kick_deg"]) != 0.0 \
			or float(CollideRules.answer(CollideRules.MID, 0, 14.0, 60.0)["kick_deg"]) != 0.0 \
			or float(CollideRules.answer(CollideRules.V1, 0, 14.0, 90.0)["kick_deg"]) != 0.0:
		_problems.append("a kick where there should be none (slow, glancing, or v1)")
	if float(CollideRules.answer(CollideRules.MID, CollideRules.CRUISE, 10.0, 30.0)["yaw_rate"]) != 3.5:
		_problems.append("the nose does not turn at 3.5 rad/s in Cruise")
	# Traffic: v1 keeps CAR_KEEP whatever the hit; v2 by angle (rear-end 0.75, side 0.85, T-bone 0.4).
	for p: StringName in CollideRules.PRESETS:
		for a in range(0, 91, 10):
			for c in range(0, 91, 10):
				var k := CollideRules.car_keep(p, float(a), float(c))
				if k < 0.0 or k > 1.0:
					_problems.append("%s car_keep %.2f at %d / %d deg" % [p, k, a, c])
				if p == CollideRules.V1 and k != Car.CAR_KEEP:
					_problems.append("v1 car_keep is %.2f, not car.gd's %.2f" % [k, Car.CAR_KEEP])
			var sh := CollideRules.shove_side(p, float(a))
			if sh < CollideRules.V1_SHOVE_SIDE - 0.0001 or sh > CollideRules.SHOVE_TBONE + 0.0001:
				_problems.append("%s shove_side %.2f at %d deg" % [p, sh, a])
	var m := CollideRules.MID
	var rear := CollideRules.car_keep(m, 90.0, 0.0)
	var side := CollideRules.car_keep(m, 5.0, 10.0)
	var tbone := CollideRules.car_keep(m, 90.0, 90.0)
	if not (is_equal_approx(rear, 0.75) and side > 0.8 and is_equal_approx(tbone, 0.4)):
		_problems.append("mid traffic shares: rear-end %.2f, side swipe %.2f, T-bone %.2f" % [rear, side, tbone])
	if not is_equal_approx(CollideRules.shove_side(m, 90.0), 0.8) or not is_equal_approx(CollideRules.shove_side(m, 0.0), 0.4) \
			or CollideRules.shove_side(CollideRules.V1, 90.0) != 0.4:
		_problems.append("shove_side is not 0.4 in line, 0.8 for a T-bone (v1 0.4)")
	if CollideRules.ghost_push_time(m, CollideRules.CRUISE) != 0.8 or CollideRules.ghost_push_time(m, CollideRules.SPORT) != Car.GHOST_PUSH_TIME \
			or CollideRules.ghost_push_time(CollideRules.V1, CollideRules.CRUISE) != Car.GHOST_PUSH_TIME:
		_problems.append("the ghosting time is not 0.8 s in Cruise with v2 and car.gd's otherwise")
	if CollideRules.parse("MID") != m or CollideRules.parse("nonsense") != CollideRules.V1 or CollideRules.parse("") != CollideRules.V1:
		_problems.append("parse does not read the presets (unknown words: v1)")
	print("  table: %d presets, keep at 10/45/75/90 deg: %s" % [CollideRules.PRESETS.size(), _keeps()])


func _keeps() -> String:
	var parts := PackedStringArray()
	for p: StringName in CollideRules.PRESETS:
		var ks := PackedStringArray()
		for a: float in [10.0, 45.0, 75.0, 90.0]:
			ks.append("%.2f" % CollideRules.keep_along(p, a))
		parts.append("%s %s" % [p, "/".join(ks)])
	return ", ".join(parts)


func _numbers() -> void:
	var pairs := [
		[CollideRules.V1_SCRAPE, Car.SCRAPE, "SCRAPE"], [CollideRules.V1_SCRAPE_PRESS, Car.SCRAPE_PRESS, "SCRAPE_PRESS"],
		[CollideRules.V1_SCRAPE_MIN, Car.SCRAPE_MIN, "SCRAPE_MIN"], [CollideRules.V1_WALL_TURN, Car.WALL_TURN, "WALL_TURN"],
		[CollideRules.V1_WALL_PUSH, Car.WALL_PUSH, "WALL_PUSH"], [CollideRules.V1_CAR_KEEP, Car.CAR_KEEP, "CAR_KEEP"],
		[CollideRules.V1_GHOST_PUSH, Car.GHOST_PUSH_TIME, "GHOST_PUSH_TIME"],
		[float(CollideRules.CRUISE), float(Car.Handling.CRUISE), "CRUISE"], [float(CollideRules.SPORT), float(Car.Handling.SPORT), "SPORT"],
		[float(CollideRules.GROUNDED), float(Car.Handling.GROUNDED), "GROUNDED"],
	]
	for p: Array in pairs:
		if float(p[0]) != float(p[1]):
			_problems.append("collide_rules.gd's %s is %s, car.gd's %s" % [p[2], p[0], p[1]])
	var fresh := Car.new()
	if fresh.collide != CollideRules.V1:
		_problems.append("a new car's preset is %s, not v1" % fresh.collide)
	fresh.free()


func _physics_process(dt: float) -> bool:
	if _measuring_contacts:
		return false
	if _i < 0:
		_next()
		return false
	_frames += 1
	if _car.get_slide_collision_count() > 0:
		_judge(dt)
		var c := _cases[_i]
		if c["preset"] == CollideRules.MID and c["angle"] == 30.0 and c["speed"] == 22.0:
			_contact_reset(dt)
		if not _next():
			return _finish()
		return false
	if _frames > 900:
		_problems.append("%s %.0f deg %.0f m/s: never touched the wall" % [_cases[_i]["preset"], _cases[_i]["angle"], _cases[_i]["speed"]])
		if not _next():
			return _finish()
		return false
	_prev = _car.vel
	return false


## A Medium graze must not lend speed to a reset, a relocation or a later soft cost.
func _contact_reset(dt: float) -> void:
	var floor_speed := _car._slide_floor
	if floor_speed <= 0.0 or _car._n_hist.is_empty() or _car._bump_episodes.is_empty():
		_problems.append("C03 graze fixture did not set the floor, history and bump episode")
		return
	_car.apply_soft_cost(0.5, Vector3.ZERO)
	var reduced := _car.vel.length()
	_car.position.z += 10.0
	_car._step(dt)
	if _car.vel.length() > reduced + 0.01:
		_problems.append("C03 the graze floor restored speed after a soft cost")
	for move in [false, true]:
		_car._slide_floor = floor_speed
		_car._n_hist.append(Vector3.BACK)
		_car._contact = CollideRules.BUMP_EPISODE_GAP
		_car._kicked = true
		_car._bump_episodes[_world.get_instance_id()] = _car._clock + CollideRules.BUMP_EPISODE_GAP
		if move:
			_car.relocate(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, 100.0)))
		else:
			_car.reset_motion()
		if _car._slide_floor != 0.0 or not _car._n_hist.is_empty() or not _car._bump_episodes.is_empty() \
				or _car._contact != 0.0 or _car._kicked:
			_problems.append("C03 %s left old contact state" % ("relocate" if move else "reset_motion"))


func _next() -> bool:
	if _world != null:
		_world.free()
		_world = null
	_i += 1
	if _i >= _cases.size():
		return false
	var c := _cases[_i]
	_world = Node3D.new()
	root.add_child(_world)
	var wall := StaticBody3D.new()
	wall.set_meta(&"solid", &"wall")
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(400.0, 4.0, 1.0)
	shape.shape = box
	wall.add_child(shape)
	wall.position = Vector3(0.0, 2.0, FACE - 0.5)
	_world.add_child(wall)
	_car = Car.new()
	_car.collide = c["preset"]
	_world.add_child(_car)
	var a := deg_to_rad(float(c["angle"]))
	var d := Vector3(cos(a), 0.0, -sin(a))
	# The car's corner nearest the wall GAP m from it: the touch comes within a few frames, near the speed set.
	_car.global_position = Vector3(0.0, 0.0, FACE + 2.0 * sin(a) + 0.9 * cos(a) + GAP)
	_car.rotation.y = atan2(-d.x, -d.z)
	_yaw0 = _car.rotation.y
	_car.vel = d * float(c["speed"])
	_car.forward_speed = float(c["speed"])
	_prev = _car.vel
	_frames = 0
	return true


## The first contact frame: what went in (the frame before, less the coast of the car's own step)
## against what came out.
func _judge(dt: float) -> void:
	var c := _cases[_i]
	var preset: StringName = c["preset"]
	var s0 := Vector3(_prev.x, 0.0, _prev.z).length()
	var v_in := Vector3(_prev.x, 0.0, _prev.z).normalized() * (s0 - 5.0 * dt)
	var s := v_in.length()
	var n := Vector3(0.0, 0.0, 1.0)
	var t := Vector3(1.0, 0.0, 0.0)
	var angle := rad_to_deg(asin(clampf(-v_in.normalized().dot(n), 0.0, 1.0)))
	var ans := CollideRules.answer(preset, _car.handling, s, angle, &"wall")
	var out := Vector3(_car.vel.x, 0.0, _car.vel.z)
	var along := out.dot(t)
	var off := out.dot(n)
	var want_along := s * float(ans["keep_along"])
	if preset == CollideRules.V1:
		want_along *= exp(-float(ans["scrape"]) * dt)
	var want_off := s * float(ans["bounce"])
	var ok := absf(absf(along) - want_along) <= TOL and absf(off - want_off) <= TOL and out.length() <= s + TOL
	var note := ""
	if CollideRules.is_v2(preset) and float(ans["kick_deg"]) > 0.0:
		var turned := rad_to_deg(absf(angle_difference(_yaw0, _car.rotation.y)))
		note = ", the nose turned %.0f deg" % turned
		# (Mid2 gives the turn over the next steps: `_check_hits`.)
		ok = ok and (turned <= SNAP_MOST if preset == CollideRules.MID2 else turned >= float(ans["kick_deg"]) - 0.5)
	if not ok:
		_problems.append("%s %.0f deg %.0f m/s: out %.3f along, %.3f off; the table says %.3f, %.3f" % [preset, c["angle"], c["speed"],
				absf(along), off, want_along, want_off])
	print("  %-4s %2.0f deg %4.1f m/s in: out %6.3f along, %5.3f off (table %6.3f, %5.3f)%s %s" % [preset, angle, s, absf(along), off,
			want_along, want_off, note, "ok" if ok else "FAIL"])


func _finish() -> bool:
	if _world != null:
		_world.free()
		_world = null
	if _problems.is_empty():
		print("check_collide_rules: OK (%d wall cases, v1, mid and mid2)" % _cases.size())
		quit(0)
	else:
		for p in _problems:
			printerr("check_collide_rules: " + p)
		print("check_collide_rules: %d PROBLEM(S)" % _problems.size())
		quit(1)
	return true
