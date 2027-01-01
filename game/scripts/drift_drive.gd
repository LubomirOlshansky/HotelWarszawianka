extends Node3D
## The driving inside the National Stadium (F 2026-12-26, docs/plans/2026-12-26-drift-rebuild.md): the player really
## drives the car, seen from behind. drift_stadium.gd lends the place (bowl, marks, crowd, flames, light, the visit's
## start and end) and the practice, drift_event.gd the quest's stages; both start their runs here (`start`) and get
## them back (`run_over`). This node owns the body (drift_body.gd), what it can touch (drift_yard.gd), the points
## (drift_points.gd), the cars on the screen (drift_free_car.gd), the smoke, the controls and numbers (drift_pad.gd),
## the final's rival (drift_tandem.gd) and the camera.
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
const Tandem := preload("res://scripts/drift_tandem.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const Models := preload("res://scripts/models.gd")
const TyreSmoke := preload("res://scripts/tyre_smoke.gd")
const Access := preload("res://scripts/access.gd")

## The car lent for the drift: Darek's, rear-wheel drive, as his call promises.
const MODEL := "bawarka"
const PAINT := Color("#c9ccd1")
const STRIPE := Color("#2b4fa8")
## Hrabia's, the same car.
const HIS_COLOURS := {"a3abb6": Color("#15151a"), "d4d7dc": Color("#15151a"), "1d3f8f": Color("#d6a630"), "5aa8e6": Color("#f0d58a"), "f2f2ee": Color("#15151a")}
## The camera (m, degrees): behind, above, how far down it looks, the lens at a crawl and at FAST m/s.
const BACK := 11.5
const UP := 6.2
const DOWN := 22.0
## Further back in the final's second run, so the rival behind is in the picture.
const BACK_CHASED := 15.0
const UP_CHASED := 8.4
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
## Still for this long with a pedal down (s, tapping adds up): the car is put back on the track.
const STUCK := 2.0
## So is one that has been off the track this long (s): after a crash nobody finds the right end of it.
const LOST := 4.0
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
var over := false
## The final's run (drift_tandem.gd) and the rival's car; null outside it.
var duel: Tandem
var rival: FreeCar
## This run ends after this long (s).
var limit := LIMIT
var clock := 0.0
var lens := false
var bot: Pilot
var _was := {}
var _cam: Camera3D
var _sun: DirectionalLight3D
var _yaw := 0.0
var _slow := 0.0
var _shake := 0.0
var _stuck := 0.0
var _smoke: TyreSmoke
var _far := 0.0
var _hit_gap := 0.0
var _over_t := 0.0


func build(at: Node, track: RefCounted, layer: CanvasLayer, pt: float) -> void:
	name = "Drive"
	stadium = at
	props = Yard.Props.new()
	add_child(props)
	lay(track)
	_smoke = TyreSmoke.new()
	_smoke.always = true
	_smoke.room = TyreSmoke.CAP * 2  # the final's two cars
	_smoke.top_level = true  # its puffs are in the world's metres
	add_child(_smoke)
	_smoke.global_transform = Transform3D.IDENTITY
	_smoke.custom_aabb = AABB(stadium.PLACE + Vector3(-90.0, -5.0, -60.0), Vector3(180.0, 25.0, 120.0))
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
	visible = false
	pad.visible = false


## Another track: what is solid on it, its boards and cones.
func lay(track: RefCounted) -> void:
	line = track
	ground = Yard.ground(line)
	props.build(line)


## Hrabia's car, made for the first final. True: it is new (the stadium lights it).
func make_rival() -> bool:
	if rival != null:
		return false
	rival = FreeCar.new()
	rival.name = "HrabiaCar"
	rival.origin = stadium.PLACE
	add_child(rival)
	rival.dress(MODEL)
	rival.wear(HIS_COLOURS)
	return true


## In: the player's hand and steering choice; the visit starts the first run. `drives`: the test driver.
func enter(hud: Node, sun: DirectionalLight3D, drives: bool) -> void:
	_sun = sun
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
	pad.reword()
	wait_at(0.0)


## Out: hidden, asleep with the stadium, the camera given back.
func leave() -> void:
	give_back()
	visible = false
	duel = null
	if _smoke != null:
		_smoke.clear()
	if pad != null:
		pad.visible = false
		pad.quiet()
		pad.let_go()


## A run: from the line's start, or the final's (`with`: a fresh drift_tandem.gd run).
func start(with: Tandem = null, seconds := LIMIT) -> void:
	duel = with
	limit = seconds
	wait_at(duel.your_start() if duel != null else 0.0)
	over = false
	if duel != null:
		duel.ground = ground
	if bot != null:
		bot.rival = duel.him if duel != null else null
		bot.yanks = line.by_hand()
	props.reset()
	pad.hide_result()
	pad.let_go()  # a finger still down from the last run is not this one's


## The car stands on the line, `s` m along it, no run on.
func wait_at(s: float) -> void:
	points = Points.new()
	points.start_at(s)
	body.place(line.at(s), line.yaw_at(s))
	body.gas = 0.0
	clock = 0.0
	over = true
	_stuck = 0.0
	_shake = 0.0
	_over_t = 0.0
	_yaw = body.yaw
	_place(car)
	if rival == null:
		return
	rival.visible = duel != null
	rival.process_mode = Node.PROCESS_MODE_INHERIT if duel != null else Node.PROCESS_MODE_DISABLED
	if duel != null:
		rival.body = duel.him
		_place(rival)


func _place(c: FreeCar) -> void:
	c._step(1.0 / 60.0)
	c.reset_physics_interpolation()


## One physics frame of a visit.
func tick(dt: float) -> void:
	if over:
		body.steer = 0.0
		body.gas = 0.0
		body.hand = false
		body.brake = 1.0 if body.u > 0.5 else 0.0
		body.step(dt, ground)
		if duel != null and clock > 0.0:
			duel.step(dt, body, points)
		_over_t += dt
		if bot != null and _over_t > BOT_AGAIN and stadium.bot_again():
			stadium._new_run()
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
	if duel != null and clock > 0.0:  # he waits for your start
		duel.step(dt, body, points)
	_hit_gap -= dt
	var all: Array[String] = []
	all.append_array(points.said)
	if duel != null:
		all.append_array(duel.said)
	for said in all:
		_say(said)
	_put_back(dt)
	stadium._tick_more(dt, all)
	if not over and (points.finished or clock > limit):
		finish()


func _say(said: String) -> void:
	var what := said.get_slice(":", 0)
	var n := int(said.get_slice(":", 1)) if ":" in said else 0
	match what:
		"bank":
			if n >= 100:
				pad.flash("bank", "+" + DriftUi.num(n) if pad.scored else "", UiKit.GO)
				stadium.hud.cue("checkpoint")
				Access.buzz(20, 0.5)
				if n >= 800:
					stadium._wave()
		"lost", "spin":
			pad.flash("spin", DriftUi.num(n) if n < 0 and pad.scored else "", UiKit.ALERT)
			stadium.hud.cue("fail")
			Access.buzz(60, 1.0)
		"hit":
			_shake = 1.0
			if _hit_gap <= 0.0:
				pad.flash("wall", DriftUi.num(-n) if n > 0 and pad.scored else "", UiKit.ALERT)
				Access.buzz(50, 0.9)
			_hit_gap = 0.6
		"swing":
			pad.flash("flick")
			stadium.hud.cue("step")
		"yank":
			pad.flash("yank")
			stadium.hud.cue("step")
		"zona", "klip":
			pad.flash(what)
			stadium.hud.cue("ping")
			Access.buzz(30, 0.6)
			if what == "zona":
				stadium._fire_flames()
				stadium._wave()
		"parked":
			pad.flash("parked", "", UiKit.ALERT)
		"away":
			pad.flash("off_track", "", UiKit.ALERT)
		"contact":
			_shake = 1.0
			pad.flash("contact", DriftUi.num(-n) if n > 0 else "", UiKit.ALERT)
			Access.buzz(50, 0.9)
		"gift":
			pad.flash("gift", "", UiKit.ALERT)
		"close", "gap":
			pad.flash(what, "", UiKit.GO)
			Access.buzz(20, 0.4)
	stadium._log("drive: %s at %.0f m, %.0f km/h, %.0f°" % [said, points.s, body.speed() * 3.6, rad_to_deg(body.angle())])


## A car that can't get out by itself, or lost the track in a run that counts, goes back on it, facing along it.
func _put_back(dt: float) -> void:
	if body.speed() >= 1.0 or clock <= 1.0:
		_stuck = 0.0
	elif body.gas > 0.0 or body.brake > 0.0:  # letting go only pauses it: many tap the gas at a wall, never holding it for STUCK
		_stuck += dt
	if _stuck < STUCK and not (points.away > LOST and pad.scored):
		return
	_stuck = 0.0
	points.away = 0.0
	body.place(line.at(points.s), line.yaw_at(points.s))
	_yaw = body.yaw
	_place(car)
	pad.flash("back")


## The run is over: what waits is banked, the card is the stadium's.
func finish() -> void:
	if over:
		return
	points.said.clear()
	points.bank()
	for said in points.said:
		if duel == null:  # the final's card has the numbers
			_say(said)
	over = true
	_over_t = 0.0
	if duel != null:
		duel.finish()
	stadium._log("run: %d points, %.1f s, finished %s, %d spins, %d walls, %d swings, %d boards down, top %.0f°, longest %.0f m" % [
			roundi(points.total), clock, points.finished, points.spins, points.hits, points.swings, props.knocked, points.best_angle, points.longest])
	stadium.run_over(roundi(points.total), points.finished)


## The run's numbers on its card: the points, the best angle, the longest slide, the swings, the best run.
func report(sum: int, best: int, fresh: bool) -> String:
	return "%s · %s\n\n%s  %d°\n%s  %d m\n%s  %d\n\n%s  %s" % [DriftUi.w("run"), DriftUi.num(sum), DriftUi.w("top_angle"), roundi(points.best_angle),
			DriftUi.w("longest"), roundi(points.longest), DriftUi.w("swings"), points.swings, DriftUi.w("record" if fresh else "best"), DriftUi.num(best)]


## One drawn frame: the smoke, the numbers, what flies.
func frame(dt: float) -> void:
	props.move(dt)
	var deg := absf(rad_to_deg(body.angle()))
	var v := body.speed()
	_puff(0, car, body, dt)
	if duel != null:
		_puff(1, rival, duel.him, dt)
	pad.deg = deg if v > 2.0 else 0.0
	pad.kmh = v * 3.6
	pad.points = roundi(points.total)
	pad.waiting = roundi(points.pile)
	pad.mult = points.mult
	pad.fuse = points.fuse
	pad.near_him = duel != null and duel.close and duel.run == 1
	pad.clock = clock
	_shake = maxf(0.0, _shake - dt * 3.0)


func _puff(who: int, of: FreeCar, b: Body, dt: float) -> void:
	var deg := absf(rad_to_deg(b.angle()))
	var v := b.speed()
	if (deg > SMOKE_DEG and v > 4.0) or (b.spin > v + SMOKE_SPIN and b.throttle > 0.5):
		_smoke.slide(of.get_global_transform_interpolated(), maxf(v, 6.0), dt, lerpf(SMOKE_BIG.x, SMOKE_BIG.y, clampf(deg / 45.0, 0.0, 1.0)), who)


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
	_far = move_toward(_far, float(duel != null and duel.run == 2), dt)
	var at := car.get_global_transform_interpolated().origin
	var b := Basis.from_euler(Vector3(deg_to_rad(-DOWN), _yaw, 0.0))
	var away := Vector3(b.z.x, 0.0, b.z.z).normalized()
	var jolt := Vector3.ZERO if Access.calm else Vector3(sin(clock * 71.0), cos(clock * 83.0), 0.0) * 0.16 * _shake * _shake
	c.fov = lerpf(FOV.x, FOV.y, clampf(body.speed() / FAST, 0.0, 1.0))
	c.global_transform = Transform3D(b, at + away * lerpf(BACK, BACK_CHASED, _far) + Vector3.UP * lerpf(UP, UP_CHASED, _far) + jolt)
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
