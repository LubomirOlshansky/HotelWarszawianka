extends Node3D
## The free drift game inside the National Stadium (F 2026-12-26, docs/plans/2026-12-26-drift-rebuild.md): the player
## really drives the car, seen from behind. drift_stadium.gd lends the place (bowl, smoke, marks, crowd, flames,
## light, the visit's start and end) and hands a `free` visit to this node: the body (drift_body.gd), what it can
## touch (drift_yard.gd), the points (drift_points.gd), the car on the screen (drift_free_car.gd), the controls and
## numbers (drift_pad.gd) and the camera. Part 1: the practice; the quest still runs on the old rail
## (drift_model.gd) until part 2 moves it here.
##
## The camera stands high behind the car and turns with where the car TRAVELS, not with its nose, so a slide is seen
## from the side. It is a lens on the game's one camera; `give_back` returns the camera and the sun's shadow range
## exactly as they were, on the way out and whenever the stadium finds the player gone.

const Body := preload("res://scripts/drift_body.gd")
const Points := preload("res://scripts/drift_points.gd")
const Pilot := preload("res://scripts/drift_pilot.gd")
const Yard := preload("res://scripts/drift_yard.gd")
const FreeCar := preload("res://scripts/drift_free_car.gd")
const Pad := preload("res://scripts/drift_pad.gd")
const DriftUi := preload("res://scripts/drift_ui.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const Models := preload("res://scripts/models.gd")
const TyreSmoke := preload("res://scripts/tyre_smoke.gd")
const Access := preload("res://scripts/access.gd")

## The car lent for the drift: Darek's, rear-wheel drive, as his call promises.
const MODEL := "bawarka"
const PAINT := Color("#c9ccd1")
const STRIPE := Color("#2b4fa8")
## The camera (m, degrees): behind, above, how far down it looks, the lens at a crawl and at FAST m/s.
const BACK := 11.5
const UP := 6.2
const DOWN := 20.0
const FOV := Vector2(52.0, 60.0)
const FAST := 26.0
const FAR := 520.0
const NEAR := 0.5
const SHADOW := 90.0
## It turns after the travel at this rate (1/s), never faster than TURN °/s; under CRAWL m/s it keeps its way for a
## moment, then eases round behind the nose.
const FOLLOW := 5.0
const TURN := 170.0
const CRAWL := 4.0
const EASE := 1.4
## A run ends after this long (s).
const LIMIT := 90.0
## Still for this long with a pedal down (s): the car is put back on the track.
const STUCK := 2.0
## It smokes from this angle (deg), or when the wheels spin this much faster than the car (m/s); the puffs' size grows with it.
const SMOKE_DEG := 9.0
const SMOKE_SPIN := 4.0
const SMOKE_BIG := Vector2(1.0, 1.9)
const BOT_AGAIN := 6.0

var stadium: Node
var line: RefCounted
var body := Body.new()
var ground: Body.Ground
var points := Points.new()
var car: FreeCar
var pad: Pad
var props: Yard.Props
var best := 0
var over := false
var clock := 0.0
var lens := false
var bot: Pilot
var _floor: MeshInstance3D
var _was := {}
var _cam: Camera3D
var _sun: DirectionalLight3D
var _yaw := 0.0
var _slow := 0.0
var _shake := 0.0
var _stuck := 0.0
var _smoke: TyreSmoke
var _hit_gap := 0.0
var _over_t := 0.0


func build(at: Node, track: RefCounted, floor_mesh: ArrayMesh, layer: CanvasLayer, pt: float) -> void:
	name = "Free"
	stadium = at
	line = track
	ground = Yard.ground(line)
	_floor = MeshInstance3D.new()
	_floor.name = "FreeFloor"
	_floor.mesh = floor_mesh
	_floor.material_override = Models.material()
	_floor.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_floor)
	props = Yard.Props.new()
	props.build(line)
	add_child(props)
	_smoke = TyreSmoke.new()
	_smoke.always = true
	_smoke.top_level = true  # its puffs are in the world's metres
	add_child(_smoke)
	_smoke.global_transform = Transform3D.IDENTITY
	_smoke.custom_aabb = AABB(at.PLACE + Vector3(-90.0, -5.0, -60.0), Vector3(180.0, 25.0, 120.0))
	car = FreeCar.new()
	car.name = "FreeCar"
	car.body = body
	add_child(car)
	car.dress(MODEL)
	car.set_paint(PAINT, STRIPE)
	pad = Pad.new()
	pad.name = "DriftPad"
	layer.add_child(pad)
	pad.build(pt)
	pad.retry_pressed.connect(start)
	pad.leave_pressed.connect(func() -> void: stadium._leave())
	visible = false
	pad.visible = false


## In: the player's hand and steering choice, the best so far, a first run.
func enter(hud: Node, sun: DirectionalLight3D, best_run: int, drives: bool) -> void:
	_sun = sun
	best = best_run
	visible = true
	pad.visible = true
	pad.left_handed = hud.get("left_handed") == true
	pad.arrows = hud.get("arrows_layout") == true
	var s: Variant = hud.get("_safe")
	pad.safe = s if s is Rect2 else Rect2()
	car.origin = stadium.PLACE
	bot = Pilot.new() if drives else null
	if bot != null:
		bot.want = 42.0
		bot.late = 0.1
	pad.driven = drives
	start()
	pad._tip.text = DriftUi.w("free_tip")
	pad._tip_t = 9.0


## Out: hidden, asleep with the stadium, the camera given back.
func leave() -> void:
	give_back()
	visible = false
	if _smoke != null:
		_smoke.clear()
	if pad != null:
		pad.visible = false
		pad.let_go()


func start() -> void:
	points = Points.new()
	body.place(line.at(0.0), line.yaw_at(0.0))
	body.gas = 0.0
	clock = 0.0
	over = false
	_stuck = 0.0
	_shake = 0.0
	_over_t = 0.0
	_yaw = body.yaw
	props.reset()
	pad.hide_result()
	car._step(1.0 / 60.0)
	car.reset_physics_interpolation()
	stadium._apply_tiers()
	stadium.hud.cue("go")


## One physics frame of a visit.
func tick(dt: float) -> void:
	if over:
		body.steer = 0.0
		body.gas = 0.0
		body.hand = false
		body.brake = 1.0 if body.u > 0.5 else 0.0
		body.step(dt, ground)
		_over_t += dt
		if bot != null and _over_t > BOT_AGAIN:
			start()
		return
	if bot != null:
		bot.drive(body, line, ground, points.s, dt)
	else:
		body.steer = pad.steer()
		body.gas = pad.gas()
		body.brake = pad.brake()
		body.hand = pad.hand()
	body.step(dt, ground)
	if props.touch(body):
		Access.buzz(12, 0.3)
	if clock > 0.0 or body.speed() > 0.5:
		clock += dt
	points.tick(body, line, dt)
	_hit_gap -= dt
	for said in points.said:
		_say(said)
	_put_back(dt)
	if points.finished or clock > LIMIT:
		_finish()


func _say(said: String) -> void:
	var what := said.get_slice(":", 0)
	var n := int(said.get_slice(":", 1)) if ":" in said else 0
	match what:
		"bank":
			if n >= 100:
				pad.flash("bank", "+" + DriftUi.num(n), UiKit.GO)
				stadium.hud.cue("checkpoint")
				Access.buzz(20, 0.5)
				if n >= 800:
					stadium._wave()
		"lost", "spin":
			pad.flash("spin", DriftUi.num(n) if n < 0 else "", UiKit.ALERT)
			stadium.hud.cue("fail")
			Access.buzz(60, 1.0)
		"hit":
			_shake = 1.0
			if _hit_gap <= 0.0:
				pad.flash("wall", DriftUi.num(-n) if n > 0 else "", UiKit.ALERT)
				Access.buzz(50, 0.9)
			_hit_gap = 0.6
		"swing":
			pad.flash("flick")
			stadium.hud.cue("step")
		"zona", "klip":
			pad.flash(what)
			stadium.hud.cue("ping")
			Access.buzz(30, 0.6)
			if what == "zona":
				stadium._fire_flames()
				stadium._wave()
		"away":
			pad.flash("away", "", UiKit.ALERT)
	stadium._log("free: %s at %.0f m, %.0f km/h, %.0f°" % [said, points.s, body.speed() * 3.6, rad_to_deg(body.angle())])


## A car that can't get out by itself goes back on the track, facing along it.
func _put_back(dt: float) -> void:
	_stuck = _stuck + dt if body.speed() < 1.0 and (body.gas > 0.0 or body.brake > 0.0) and clock > 1.0 else 0.0
	if _stuck < STUCK:
		return
	_stuck = 0.0
	body.place(line.at(points.s), line.yaw_at(points.s))
	_yaw = body.yaw
	car._step(1.0 / 60.0)
	car.reset_physics_interpolation()
	pad.flash("back")


func _finish() -> void:
	points.bank()
	for said in points.said:
		if said.begins_with("bank"):
			_say(said)
	over = true
	var sum := roundi(points.total)
	var fresh := sum > best and points.finished
	best = maxi(best, sum) if points.finished else best
	stadium.free_done(sum, points.finished)
	var text := "%s · %s\n\n%s  %d°\n%s  %d m\n%s  %d\n\n%s  %s" % [DriftUi.w("run"), DriftUi.num(sum), DriftUi.w("top_angle"), roundi(points.best_angle),
			DriftUi.w("longest"), roundi(points.longest), DriftUi.w("swings"), points.swings, DriftUi.w("record" if fresh else "best"), DriftUi.num(best)]
	pad.show_card(text, [["retry", "retry"], ["leave", "leave"]])
	stadium._confetti()
	stadium.hud.cue("win")
	stadium._log("free run: %d points, %.1f s, finished %s, %d spins, %d walls, %d swings, %d boards down, top %.0f°, longest %.0f m" % [
			sum, clock, points.finished, points.spins, points.hits, points.swings, props.knocked, points.best_angle, points.longest])


## One drawn frame: the smoke, the numbers, what flies.
func frame(dt: float) -> void:
	props.move(dt)
	var deg := absf(rad_to_deg(body.angle()))
	var v := body.speed()
	if (deg > SMOKE_DEG and v > 4.0) or (body.spin > v + SMOKE_SPIN and body.throttle > 0.5):
		_smoke.slide(car.get_global_transform_interpolated(), maxf(v, 6.0), dt, lerpf(SMOKE_BIG.x, SMOKE_BIG.y, clampf(deg / 45.0, 0.0, 1.0)))
	pad.deg = deg if v > 2.0 else 0.0
	pad.kmh = v * 3.6
	pad.points = roundi(points.total)
	pad.waiting = roundi(points.pile)
	pad.mult = points.mult
	pad.best = best
	pad.clock = clock
	_shake = maxf(0.0, _shake - dt * 3.0)


## The camera for this frame.
func view(c: Camera3D, dt: float) -> bool:
	if not lens:
		_take(c)
	var vel := body.velocity()
	var want := _yaw
	if vel.length() > CRAWL and vel.dot(body.ahead()) > -0.6 * vel.length():
		want = atan2(-vel.x, -vel.y)
		_slow = 0.0
	else:
		_slow += dt
		if _slow > 0.6:
			want = body.yaw
	var rate := FOLLOW if _slow == 0.0 else EASE
	_yaw = wrapf(_yaw + clampf(wrapf(want - _yaw, -PI, PI) * (1.0 - exp(-rate * dt)), -deg_to_rad(TURN) * dt, deg_to_rad(TURN) * dt), -PI, PI)
	var at := car.get_global_transform_interpolated().origin
	var b := Basis.from_euler(Vector3(deg_to_rad(-DOWN), _yaw, 0.0))
	var away := Vector3(b.z.x, 0.0, b.z.z).normalized()
	var jolt := Vector3.ZERO if Access.calm else Vector3(sin(clock * 71.0), cos(clock * 83.0), 0.0) * 0.16 * _shake * _shake
	c.fov = lerpf(FOV.x, FOV.y, clampf(body.speed() / FAST, 0.0, 1.0))
	c.global_transform = Transform3D(b, at + away * BACK + Vector3.UP * UP + jolt)
	return true


func _take(c: Camera3D) -> void:
	lens = true
	_cam = c
	_was = {"projection": c.projection, "near": c.near, "far": c.far, "fov": c.fov, "size": c.size}
	c.projection = Camera3D.PROJECTION_PERSPECTIVE
	c.near = NEAR
	c.far = FAR
	if _sun != null:
		_was["shadow"] = _sun.directional_shadow_max_distance
		_sun.directional_shadow_max_distance = SHADOW


## The camera and the sun's shadows exactly as they were.
func give_back() -> void:
	if not lens:
		return
	lens = false
	if is_instance_valid(_cam):
		for k: String in ["projection", "near", "far", "fov", "size"]:
			_cam.set(k, _was[k])
	if _was.has("shadow") and is_instance_valid(_sun):
		_sun.directional_shadow_max_distance = _was["shadow"]
