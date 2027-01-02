extends Node
## Camera loop: the cinematic moments, on Phantom Camera (game/addons/phantom_camera; Ramokz,
## MIT, v0.11.0.3): a fly-in from over the city down to the car when the title screen goes, and
## a short look at a new rescue or delivery target and back. Any touch, click or key skips a
## moment (a 0.3 s blend back to the car). main.gd starts them, never in test runs.
##
## How Phantom Camera is used: main.gd's Camera3D gets a PhantomCameraHost in MANUAL mode (it
## moves the camera only when main.gd calls frame(), so the pixel-grid snap and the far plane can
## follow it in the same frame), and three PhantomCamera3D nodes: FOLLOW (priority 10), which
## main.gd puts where its follow camera wants to be every frame of a moment; SHOT (the target's
## view) and MID (a wider view halfway, so a long look travels over the city instead of whipping
## through it). Raising a node's priority makes the host tween the camera to it (position, turn,
## and the orthographic size from its Camera3DResource) with that node's tween (duration,
## transition, ease); lowering it tweens back to the next highest. The shots keep the follow
## camera's turn, so the stick means the same direction on screen during a moment.
## Between moments the host isn't run at all (main.gd moves the camera itself): no cost.

const FarPalace := preload("res://scripts/far_palace.gd")
const PCamHost := preload("res://addons/phantom_camera/scripts/phantom_camera_host/phantom_camera_host.gd")
const PCam := preload("res://addons/phantom_camera/scripts/phantom_camera/phantom_camera_3d.gd")
const PCamTween := preload("res://addons/phantom_camera/scripts/resources/tween_resource.gd")
const PCamCamera := preload("res://addons/phantom_camera/scripts/resources/camera_3d_resource.gd")

## The fly-in: from FLY_SIZE m tall, its centre FLY_AHEAD m along the car's way (looking down
## the street), down to the follow view in FLY_TIME s (eased in and out).
const FLY_TIME := 2.6
const FLY_SIZE := 200.0
const FLY_AHEAD := 90.0
## The look at a target: OUT_TIME s there (split over MID when it is far), HOLD_TIME s on it,
## BACK_TIME s back; the target's view is TARGET_SIZE m tall (or as tall as framing the car and
## the target together needs, when they fit within MAX_SIZE); MID is at most MAX_SIZE.
const OUT_TIME := 1.2
const HOLD_TIME := 0.7
const BACK_TIME := 1.0
const TARGET_SIZE := 110.0
const MAX_SIZE := 220.0
## A target nearer than this (m) gets no look; the margin round a framing (m on screen).
const NEAR := 40.0
const MARGIN := 18.0
## A touch skips: back to the car in SKIP_TIME s. Not in the first SKIP_GRACE s: the tap that
## dismissed the title screen comes again as the click Godot makes from it.
const SKIP_TIME := 0.3
const SKIP_GRACE := 0.25
## The opening (first launch only, docs/design/opening-flyover.md): OPEN_TIME s close to the car, after the film of who
## drives it, then home to the driver's own view in one eased move, with no cut at the hand-off. It took the place of a
## 12 s flight over the city (F, 2026-12-31): the player sees his car and has it, and nothing far away has to load.
## Two ways home: `street_view` for a driver behind the car (a perspective lens that goes round it), `open_view` for
## one who drives from above.
const OPEN_TIME := 2.8
## The first picture from above: the view's size in m, the turn from the follow camera's in degrees, the pitch.
const OPEN_SIZE := 17.0
const OPEN_TURN := 40.0
const OPEN_PITCH := -20.0
## The first picture from the street: how far the lens stands from the car, how high, how far round from right behind it
## (degrees, to the driver's right), and the height on the car it looks at.
const STREET_BACK := 6.0
const STREET_UP := 1.3
const STREET_TURN := 62.0
const STREET_AIM := 0.9
const STREET_NEAR := 0.3
## Where the Palace shows over the street (far_palace.gd: a new player's start) the opening begins with it: the lens stands
## on the car's other side, low, with the Palace in its true size over it at the end of the street.
const PALACE_TURN := -18.0
const PALACE_LOOK := 2.6

## The 11 listopada video (--cinematic=event, docs/design/event-11-listopad-15s.md): one take of
## EVENT_TIME s, no cuts, through EVENT_KEYS. Each key: t (s), a ground point x/z, its height above
## the ground there, the view's size in m, the camera's yaw (absolute, degrees: the camera sits on
## the side the yaw points to and looks back at the focus) and the pitch. The march road is the line
## from the rondo along (0.947, -0.320): the bridge starts 1863 m along it. The title card fades in
## at CARD_IN s. event_day.gd runs its beats by the same clock (scene_t).
const EVENT_TIME := 15.0
const CARD_IN := 13.5
const CARD_FADE := 0.7
const EVENT_KEYS: Array[Dictionary] = [
	{"t": 0.0, "at": Vector2(-1214.0, 247.0), "up": 110.0, "size": 430.0, "yaw": 135.0, "pitch": -30.0},
	{"t": 1.0, "at": Vector2(-1214.0, 247.0), "up": 110.0, "size": 425.0, "yaw": 135.0, "pitch": -30.0},
	{"t": 4.5, "at": Vector2(-1190.0, 260.0), "up": 120.0, "size": 300.0, "yaw": 132.0, "pitch": -28.0},
	{"t": 7.0, "at": Vector2(-990.0, 380.0), "up": 30.0, "size": 120.0, "yaw": 150.0, "pitch": -26.0},
	{"t": 9.5, "at": Vector2(-836.0, 461.0), "up": 4.0, "size": 60.0, "yaw": 168.0, "pitch": -22.0},
	{"t": 11.0, "at": Vector2(-173.0, 237.0), "up": 60.0, "size": 190.0, "yaw": 285.0, "pitch": -26.0},
	{"t": 12.0, "at": Vector2(584.0, -19.0), "up": 50.0, "size": 150.0, "yaw": 289.0, "pitch": -25.0},
	{"t": 13.0, "at": Vector2(1173.0, -218.0), "up": 14.0, "size": 90.0, "yaw": 289.0, "pitch": -24.0},
	{"t": 14.0, "at": Vector2(200.0, 50.0), "up": 150.0, "size": 300.0, "yaw": 200.0, "pitch": -24.0},
	{"t": 15.0, "at": Vector2(-1000.0, 250.0), "up": 120.0, "size": 640.0, "yaw": 105.0, "pitch": -20.0},
]

enum { IDLE, FLY, OUT_MID, OUT, HOLD, BACK_MID, HOME, OPEN, EVENT }

## A moment ended: its name, with a reason for an interrupted opening.
signal ended(what: String)

var host: Node
## Told the take's second and the view's focus each frame (event_day.gd's scene_t, the streamer).
var event_tick: Callable
## The ground's height at x, z (map.ground_height) for the event keys.
var event_ground: Callable
## -1 plays the take; >= 0 freezes it at that second (stills for checking the path).
var _event_freeze := -1.0
var follow_pcam: Node3D
var shot_pcam: Node3D
var mid_pcam: Node3D
var state := IDLE
## What is playing, for the log: "fly-in", "look".
var moment := ""
var _leg := 0.0
var _leg_time := 0.0
## Skipped already (a touch comes as a touch and as the mouse click Godot makes from it).
var _skipped := false
## Seconds since the moment was asked for.
var _age := 0.0
var _frames := 0
var _pending: Callable
var _target := Vector3.ZERO
var _car := Vector3.ZERO
var _yaw := 0.0
var _pitch := -30.0
var _aspect := 2.0
var _follow_size := 80.0
## The opening ends behind the car, on the driver's own camera.
var street := false
## The Palace beyond the lens's far end, and whether this opening begins with it.
var palace: FarPalace
var _from_palace := false


## The host under `cam` (main.gd's camera) and the three views in `world`.
func setup(cam: Camera3D, world: Node3D) -> void:
	host = PCamHost.new()
	host.interpolation_mode = PCamHost.InterpolationMode.MANUAL
	cam.add_child(host)
	follow_pcam = _make_pcam("CameraFollow", 10, world)
	shot_pcam = _make_pcam("CameraShot", 0, world)
	mid_pcam = _make_pcam("CameraMid", 0, world)
	palace = FarPalace.new()
	palace.add_to_group("far_palace")
	world.add_child(palace)


func _make_pcam(node_name: String, priority: int, world: Node3D) -> Node3D:
	var p: Node3D = PCam.new()
	p.name = node_name
	var res: Resource = PCamCamera.new()
	res.projection = PCamCamera.ProjectionType.ORTHOGONAL
	res.size = 80.0
	res.near = 1.0
	res.far = 1400.0
	p.camera_3d_resource = res
	p.tween_resource = PCamTween.new()
	p.tween_resource.duration = 0.0
	p.tween_on_load = false
	p.priority = priority
	p.inactive_update_mode = PCam.InactiveUpdateMode.NEVER
	world.add_child(p)
	# The host runs the active node's logic itself (MANUAL); nothing else needs their frames.
	p.set_process(false)
	p.set_physics_process(false)
	return p


## True while a moment moves the camera (main.gd then lets frame() place it).
func playing() -> bool:
	return state != IDLE or _pending.is_valid()


## The fly-in, from over the city down to the follow view. `focus` is the car, `ahead` the way it
## faces (on the ground), `yaw` / `pitch` the follow camera's (degrees), `size` its view.
func fly_in(focus: Vector3, ahead: Vector3, yaw: float, pitch: float, size: float) -> void:
	_age = 0.0
	_pending = func() -> void:
		_yaw = yaw
		_pitch = pitch
		moment = "fly-in"
		_follow_size = size
		# The camera starts up there (the title screen still covers it), then tweens home.
		var cam: Camera3D = host.get_parent()
		_place(shot_pcam, focus + Vector3(ahead.x, 0.0, ahead.z).normalized() * FLY_AHEAD, FLY_SIZE)
		cam.global_transform = shot_pcam.global_transform
		cam.size = FLY_SIZE
		_jump_to_shot()
		_go_home(FLY_TIME, PCamTween.TransitionType.CUBIC, PCamTween.EaseType.EASE_IN_OUT)
		state = FLY
		print("camera: fly-in, %.0f m → %.0f m in %.1f s" % [FLY_SIZE, size, FLY_TIME])


## The opening of the car at `car`. `yaw` and `pitch` are the follow camera's (degrees). `behind`: the driver's own view
## stands behind the car, so `frame` leaves the camera to it and `street_frame` moves it. The camera starts close at once
## (the film or the title still covers it); `seen`: the player tapped the film away, so the car is his at once.
func opening(car: Vector3, yaw: float, pitch: float, behind := false, seen := false) -> void:
	_age = 0.0
	_car = car
	_yaw = yaw
	_pitch = pitch
	street = behind
	_pending = func() -> void:
		moment = "opening"
		state = OPEN
		_leg = OPEN_TIME if seen else 0.0
		_leg_time = OPEN_TIME
		print("camera: opening, the car in %.1f s%s" % [OPEN_TIME - _leg, " (behind)" if street else ""])


## The 11 listopada video: the take from t = 0 (or frozen at `freeze` s for a still). The HUD
## and the car are hidden by main.gd. `card` (PL, EN) is the title card shown at the end.
func event(ground: Callable, tick: Callable, card: PackedStringArray, freeze := -1.0) -> void:
	_age = 0.0
	event_ground = ground
	event_tick = tick
	_event_freeze = freeze
	_pending = func() -> void:
		moment = "event"
		state = EVENT
		_leg = maxf(freeze, 0.0)
		_make_event_card(card)
		print("camera: event take, %.0f s%s" % [EVENT_TIME, " (frozen at %.1f s)" % freeze if freeze >= 0.0 else ""])


## A look at a new target and back: `car` and `target` on the ground, the follow camera's `yaw`,
## `pitch` and view `size`, the screen's `aspect` (width / height).
func look_at_target(car: Vector3, target: Vector3, yaw: float, pitch: float, size: float, aspect: float) -> void:
	if playing():
		return
	_car = car
	_target = target
	_yaw = yaw
	_pitch = pitch
	_aspect = aspect
	_follow_size = size
	_age = 0.0
	_pending = func() -> void:
		moment = "look"
		var b := _basis()
		var off := _target - _car
		var r := absf(off.dot(b.x))
		var u := absf(off.dot(b.y))
		# Both in one view if they fit, else the target alone, reached over a wider view halfway.
		var both := maxf(maxf(u + 2.0 * MARGIN, (r + 2.0 * MARGIN) / _aspect), _follow_size)
		if both <= MAX_SIZE:
			_place(shot_pcam, (_car + _target) * 0.5, both)
			_go(shot_pcam, OUT_TIME, PCamTween.TransitionType.SINE, PCamTween.EaseType.EASE_IN_OUT)
			state = OUT
			_leg_time = OUT_TIME
			print("camera: look at the target %.0f m away, both in a %.0f m view" % [off.length(), both])
		else:
			_place(mid_pcam, (_car + _target) * 0.5, MAX_SIZE)
			_place(shot_pcam, _target, TARGET_SIZE)
			_go(mid_pcam, OUT_TIME * 0.5, PCamTween.TransitionType.SINE, PCamTween.EaseType.EASE_IN)
			state = OUT_MID
			_leg_time = OUT_TIME * 0.5
			print("camera: look at the target %.0f m away, over a %.0f m view halfway" % [off.length(), MAX_SIZE])
		_leg = 0.0


## The west-sectors fix (2026-11-01): the views look_at_target will pass through, [centre, size
## (m tall)] from the car's to the target's (the car's, MID's when it goes over one, the shot's),
## by the same rule, so the streamer can load what each will show before the look starts.
static func look_keys(car: Vector3, target: Vector3, yaw: float, pitch: float, size: float, aspect: float) -> Array:
	var b := Basis.from_euler(Vector3(deg_to_rad(pitch), deg_to_rad(yaw), 0.0))
	var off := target - car
	var r := absf(off.dot(b.x))
	var u := absf(off.dot(b.y))
	var both := maxf(maxf(u + 2.0 * MARGIN, (r + 2.0 * MARGIN) / aspect), size)
	if both <= MAX_SIZE:
		return [[car, size], [(car + target) * 0.5, both]]
	return [[car, size], [(car + target) * 0.5, MAX_SIZE], [target, TARGET_SIZE]]


## Any touch, click or key: back to the car at once (a SKIP_TIME blend).
func skip() -> void:
	if _age < SKIP_GRACE:
		return
	if _pending.is_valid():
		_pending = Callable()
		ended.emit("skipped before it began")
		return
	if state == IDLE or _skipped or state == EVENT:
		return
	_skipped = true
	print("camera: %s skipped" % moment)
	if state == OPEN:
		return  # `_open_frame` hurries home
	# Whatever was tweening, a fresh tween from where the camera is now: SHOT is put exactly
	# there and made the view at once, then FOLLOW is tweened to.
	var cam: Camera3D = host.get_parent()
	shot_pcam.global_transform = cam.global_transform
	shot_pcam.set_size(cam.size)
	_jump_to_shot()
	_go_home(SKIP_TIME, PCamTween.TransitionType.SINE, PCamTween.EaseType.EASE_OUT)


## Stop a moment at once (a cut back to the car): the BENCH button's run.
func stop() -> void:
	if _pending.is_valid():
		_pending = Callable()
		ended.emit("stopped before it began")
	if state == IDLE:
		return
	_go_home(0.0, PCamTween.TransitionType.LINEAR, PCamTween.EaseType.EASE_IN_OUT)
	state = IDLE
	print("camera: %s stopped" % moment)
	_caption_free()
	var what := "opening stopped" if moment == "opening" else moment
	moment = ""
	_skipped = false
	ended.emit(what)


## One frame of a moment: FOLLOW goes where the follow camera wants to be (`follow_xf`, view
## `follow_size`), then the host moves the camera. False when no moment is playing (main.gd
## places the camera itself).
func frame(follow_xf: Transform3D, follow_size: float, dt: float) -> bool:
	_frames += 1
	_age += dt
	if _pending.is_valid():
		# The host finds its views after its first frame: start then.
		if _frames < 3:
			return false
		var start := _pending
		_pending = Callable()
		follow_pcam.global_transform = follow_xf
		follow_pcam.set_size(follow_size)
		start.call()
	if state == IDLE:
		return false
	_follow_size = follow_size
	follow_pcam.global_transform = follow_xf
	follow_pcam.set_size(follow_size)
	if state == OPEN:
		return _open_frame(follow_xf, follow_size, dt)
	if state == EVENT:
		_event_frame(dt)
		return true
	host.process(dt)
	_leg += dt
	if _leg >= _leg_time:
		_next()
	return true


## The next leg when one ends.
func _next() -> void:
	_leg = 0.0
	match state:
		FLY, HOME:
			state = IDLE
			print("camera: %s done" % moment)
			_caption_free()
			var what := moment
			moment = ""
			_skipped = false
			ended.emit(what)
		OUT_MID:
			_go(shot_pcam, OUT_TIME * 0.5, PCamTween.TransitionType.SINE, PCamTween.EaseType.EASE_OUT)
			state = OUT
			_leg_time = OUT_TIME * 0.5
		OUT:
			state = HOLD
			_leg_time = HOLD_TIME
		HOLD:
			if mid_pcam.priority > 0:
				# Back over the wider view, halfway to wherever the car is now: lowering SHOT
				# makes MID (the highest left) the view, with MID's tween.
				_place(mid_pcam, (_car_now() + _target) * 0.5, MAX_SIZE)
				mid_pcam.tween_resource.duration = BACK_TIME * 0.5
				mid_pcam.tween_resource.transition = PCamTween.TransitionType.SINE
				mid_pcam.tween_resource.ease = PCamTween.EaseType.EASE_IN
				shot_pcam.priority = 0
				state = BACK_MID
				_leg_time = BACK_TIME * 0.5
			else:
				_go_home(BACK_TIME, PCamTween.TransitionType.SINE, PCamTween.EaseType.EASE_IN_OUT)
		BACK_MID:
			_go_home(BACK_TIME * 0.5, PCamTween.TransitionType.SINE, PCamTween.EaseType.EASE_OUT)


## Where the car is now (FOLLOW's view centre on the ground is close enough: it leads the car a
## little).
func _car_now() -> Vector3:
	var b := _basis()
	return follow_pcam.global_position - b.z * _distance(_follow_size)


## Make `pcam` the view, tweened over `time` s.
func _go(pcam: Node3D, time: float, transition: int, ease: int) -> void:
	pcam.tween_resource.duration = time
	pcam.tween_resource.transition = transition
	pcam.tween_resource.ease = ease
	var top := 30 if pcam == shot_pcam else 20
	_raise(pcam, top)


func _raise(pcam: Node3D, priority: int) -> void:
	if pcam.priority == priority:
		# Already the view: drop and raise it again to start its tween afresh.
		pcam.priority = 0
	pcam.priority = priority


## SHOT, wherever it is, becomes the view at once (no tween): the camera is already there.
func _jump_to_shot() -> void:
	mid_pcam.priority = 0
	_go(shot_pcam, 0.0, PCamTween.TransitionType.LINEAR, PCamTween.EaseType.EASE_IN_OUT)


## Back to FOLLOW (the car), tweened over `time` s.
func _go_home(time: float, transition: int, ease: int) -> void:
	follow_pcam.tween_resource.duration = time
	follow_pcam.tween_resource.transition = transition
	follow_pcam.tween_resource.ease = ease
	mid_pcam.priority = 0
	shot_pcam.priority = 0
	state = HOME
	_leg = 0.0
	_leg_time = time


## Put a view with its centre at `focus` (on the ground), `size` m tall, turned like the follow
## camera.
func _place(pcam: Node3D, focus: Vector3, size: float) -> void:
	var b := _basis()
	pcam.global_transform = Transform3D(b, focus + b.z * _distance(size))
	pcam.set_size(size)


func _basis() -> Basis:
	return Basis.from_euler(Vector3(deg_to_rad(_pitch), deg_to_rad(_yaw), 0.0))


## The camera's distance from its centre for a view `size` m tall (main.gd's rule).
static func _distance(size: float) -> float:
	return maxf(500.0, size * 1.6)


# --- the opening flyover -----------------------------------------------------------------------

## The opening's share done at `t` s: still for a moment, so the first picture is seen, then one eased move.
static func open_share(t: float) -> float:
	var e := clampf((t / OPEN_TIME - 0.15) / 0.85, 0.0, 1.0)
	return e * e * e * (e * (e * 6.0 - 15.0) + 10.0)


## The opening from above at `u` (0..1, `open_share`) for a car at `car`: from OPEN_SIZE round it to the follow view now
## (`follow_xf`, `follow_size`), the size eased in log space (a zoom that feels even). At u = 1 it is the follow view.
static func open_view(u: float, car: Vector3, follow_xf: Transform3D, follow_size: float) -> Dictionary:
	var euler := follow_xf.basis.get_euler()
	var home := follow_xf.origin - follow_xf.basis.z * _distance(follow_size)
	var size := exp(lerpf(log(OPEN_SIZE), log(follow_size), u))
	return {"xf": _view((car + Vector3.UP).lerp(home, u), size, rad_to_deg(euler.y) + OPEN_TURN * (1.0 - u),
			lerpf(OPEN_PITCH, rad_to_deg(euler.x), u)), "size": size}


## The opening from the street at `u`: the lens goes round the car from its side to `behind`, the driver's own pose, and
## looks at the car all the way. At u = 1 it is `behind`. `from_palace`: from the other side, with the Palace over the car.
static func street_view(u: float, car: Vector3, behind: Transform3D, from_palace := false) -> Transform3D:
	var flat := Vector2(behind.origin.x - car.x, behind.origin.z - car.z)
	var yaw := atan2(flat.x, flat.y) + deg_to_rad(PALACE_TURN if from_palace else STREET_TURN) * (1.0 - u)
	var back := lerpf(STREET_BACK, flat.length(), u)
	var from := Vector3(car.x + sin(yaw) * back, lerpf(car.y + STREET_UP, behind.origin.y, u), car.z + cos(yaw) * back)
	var home := behind.origin - behind.basis.z * flat.length()
	return Transform3D(Basis.looking_at((car + Vector3.UP * (PALACE_LOOK if from_palace else STREET_AIM)).lerp(home, u) - from), from)


## Moves the driver's own camera, just placed behind the car, along the opening's way there. `driving`: the
## view behind the car, at rest: the far Palace shows in no other.
func street_frame(cam: Camera3D, car: Vector3, driving := true, lamps := 0.0) -> void:
	var u := 1.0
	if state == OPEN and street:
		u = open_share(_leg)
		if _leg == 0.0 or not _from_palace:
			_from_palace = FarPalace.share(Vector2(car.x, car.z), cam.far) > 0.9
		cam.near = STREET_NEAR
		cam.global_transform = street_view(u, car, cam.global_transform, _from_palace)
	if palace != null:
		palace.lamps(lamps)
		palace.follow(cam, FarPalace.share(Vector2(car.x, car.z), cam.far) if driving else 0.0, car.y, 1.0 - u)


## The opening's picture is the driver's own camera (behind the car), not a cinematic one.
func on_street() -> bool:
	return street and (state == OPEN or state == IDLE)


## One frame of the opening. False when the driver's own camera makes it (`street_frame`).
func _open_frame(follow_xf: Transform3D, follow_size: float, dt: float) -> bool:
	# A skip goes the rest of the way in SKIP_TIME s.
	_leg += dt * (OPEN_TIME / SKIP_TIME if _skipped else 1.0)
	var cam: Camera3D = host.get_parent()
	if not street:
		var v := open_view(open_share(_leg), _car, follow_xf, follow_size)
		cam.size = v["size"]
		cam.global_transform = v["xf"]
	if _leg < OPEN_TIME:
		return not street
	if not street:  # home: the follow view itself; FOLLOW is the host's view already (nothing else raised)
		cam.global_transform = follow_xf
		cam.size = follow_size
	state = IDLE
	print("camera: opening done")
	var what := "opening skipped" if _skipped else "opening"
	moment = ""
	_skipped = false
	ended.emit(what)
	return not street


static func _view(focus: Vector3, size: float, yaw: float, pitch: float) -> Transform3D:
	var b := Basis.from_euler(Vector3(deg_to_rad(pitch), deg_to_rad(yaw), 0.0))
	return Transform3D(b, focus + b.z * _distance(size))


static func _cr(p0: float, p1: float, p2: float, p3: float, t: float) -> float:
	return 0.5 * (2.0 * p1 + (p2 - p0) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t * t
			+ (3.0 * p1 - p0 - 3.0 * p2 + p3) * t * t * t)


static func _cr3(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, t: float) -> Vector3:
	return Vector3(_cr(p0.x, p1.x, p2.x, p3.x, t), _cr(p0.y, p1.y, p2.y, p3.y, t), _cr(p0.z, p1.z, p2.z, p3.z, t))


# --- the 11 listopada take -------------------------------------------------------------------

## The take's view at second `t`: a Catmull-Rom curve through EVENT_KEYS by their times (the size in
## log space), the focus's height from `ground` (a Callable x, z -> m). Static and pure.
static func event_view(t: float, ground: Callable) -> Dictionary:
	t = clampf(t, 0.0, EVENT_TIME)
	var n := EVENT_KEYS.size() - 1
	var seg := 0
	while seg < n - 1 and t >= float(EVENT_KEYS[seg + 1]["t"]):
		seg += 1
	var k1: Dictionary = EVENT_KEYS[seg]
	var k2: Dictionary = EVENT_KEYS[seg + 1]
	var k0: Dictionary = EVENT_KEYS[maxi(seg - 1, 0)]
	var k3: Dictionary = EVENT_KEYS[mini(seg + 2, n)]
	var u := clampf((t - float(k1["t"])) / (float(k2["t"]) - float(k1["t"])), 0.0, 1.0)
	var ks := [k0, k1, k2, k3]
	var fx := _cr(_k(ks[0], "at").x, _k(ks[1], "at").x, _k(ks[2], "at").x, _k(ks[3], "at").x, u)
	var fz := _cr(_k(ks[0], "at").y, _k(ks[1], "at").y, _k(ks[2], "at").y, _k(ks[3], "at").y, u)
	var up := _cr(ks[0]["up"], ks[1]["up"], ks[2]["up"], ks[3]["up"], u)
	var size := exp(_cr(log(ks[0]["size"]), log(ks[1]["size"]), log(ks[2]["size"]), log(ks[3]["size"]), u))
	var yaw := _cr(ks[0]["yaw"], ks[1]["yaw"], ks[2]["yaw"], ks[3]["yaw"], u)
	var pitch := _cr(ks[0]["pitch"], ks[1]["pitch"], ks[2]["pitch"], ks[3]["pitch"], u)
	var g := float(ground.call(fx, fz)) if ground.is_valid() else 0.0
	var focus := Vector3(fx, g + up, fz)
	return {"xf": _view(focus, size, yaw, pitch), "size": size, "focus": focus}


static func _k(k: Dictionary, key: String) -> Vector2:
	return k[key]


func _event_frame(dt: float) -> void:
	if _event_freeze < 0.0:
		_leg = minf(_leg + dt, EVENT_TIME)
	var v := event_view(_leg, event_ground)
	var cam: Camera3D = host.get_parent()
	cam.size = v["size"]
	cam.global_transform = v["xf"]
	if event_tick.is_valid():
		event_tick.call(_leg, v["focus"])
	if _caption_box != null:
		_caption_box.modulate.a = clampf((_leg - CARD_IN) / CARD_FADE, 0.0, 1.0)


## The title card, centred: "11 LISTOPADA" big, the game's name and "za darmo" under it. Drawn by the
## game so every take has it (the font is the caption's).
func _make_event_card(lines: PackedStringArray) -> void:
	_caption_free()
	_caption = CanvasLayer.new()
	_caption.layer = 5
	add_child(_caption)
	var h := get_viewport().get_visible_rect().size.y
	var centre := CenterContainer.new()
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	_caption.add_child(centre)
	_caption_box = VBoxContainer.new()
	_caption_box.add_theme_constant_override("separation", int(h * 0.012))
	_caption_box.modulate.a = 0.0
	centre.add_child(_caption_box)
	var big := FontVariation.new()
	big.base_font = ThemeDB.fallback_font
	big.variation_embolden = 1.1
	big.variation_transform = Transform2D(Vector2(1.0, 0.0), Vector2(-0.2, 1.0), Vector2.ZERO)
	big.spacing_glyph = int(h * 0.012)
	var title := _caption_label(lines[0] if lines.size() > 0 else "11 LISTOPADA", big, h * 0.13, Color.WHITE)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption_box.add_child(title)
	var sub := _caption_label(lines[1] if lines.size() > 1 else "Around Warsaw · za darmo", ThemeDB.fallback_font, h * 0.045, Color("#ffd2d2"))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption_box.add_child(sub)


# --- the title card -------------------------------------------------------------------------------

var _caption: CanvasLayer
var _caption_box: VBoxContainer


func _caption_label(text: String, font: Font, px: float, colour: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", int(px))
	l.add_theme_color_override("font_color", colour)
	l.add_theme_color_override("font_outline_color", Color("#1a0626"))
	l.add_theme_constant_override("outline_size", maxi(int(px * 0.22), 3))
	return l


func _caption_free() -> void:
	if _caption != null:
		_caption.queue_free()
	_caption = null
	_caption_box = null
