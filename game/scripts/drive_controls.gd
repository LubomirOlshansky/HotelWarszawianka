extends RefCounted
## Loop 2a: the driving controls, shared by the game (main.gd) and the replay test
## (tools/check_steering.gd), so the test drives exactly what the player drives.
##
## Three schemes (Settings → Controls, `--controls=`):
## - POINT (the default until 2026-11-04): point where you want to go. The stick points in screen space. Since
##   the follow-camera loop (FOLLOW_HELD) the camera turns with the car while the finger is down
##   too; a held direction keeps the world direction it meant when it was set (the screen as it
##   was then), and pointing somewhere new (REAIM° or more from it) means the screen as it is now.
##   Before, the camera held still while the finger was down and eased round behind the car 0.6 s
##   after it lifted (follow_camera.gd): the view only swung round once you let go. Gas comes
##   from how far the stick is pushed (full from three quarters out). Pointing well behind
##   brakes, then turns (car.gd).
## - CLASSIC (the default since 2026-11-04, F's call; settings.gd DEFAULT_CONTROLS): steer + pedals. The stick's left / right steers (car-relative), GAS and
##   BRAKE / REVERSE are buttons on the right; the camera turns with the car.
## - FIXED: point where you want to go with the camera never turning (the v0.4 scheme).
## Keys follow the scheme: in POINT and FIXED, W A S D / arrows point in screen directions
## (like the helicopter); in CLASSIC, A / D steer (ramped like the HUD's arrows), W is the gas and S the brake. Space
## brakes in every scheme.
##
## Before loop 2a the stick pointed in screen space while the follow camera kept turning
## towards the car's heading, so the world direction a held stick meant kept rotating
## with the car: holding the stick to one side made the car circle (check_steering.gd
## --legacy: 3.8 full circles in 10 s with the stick held right).

enum { POINT, CLASSIC, FIXED }
const NAMES := ["Point", "Classic", "Fixed"]
const FeelTune := preload("res://scripts/feel_tune.gd")
const KEYS := ["point", "classic", "fixed"]

## The stick, as a share of its radius: the dead zone, and where the gas is full (POINT).
const DEAD := 0.15
const FULL := 0.75
## CLASSIC: the left / right dead zone.
const STEER_DEAD := 0.08
## CLASSIC: the slider's curve: the share of lock per share of travel at the start (u (c + (1 - c) u)).
const STRIP_CURVE := 0.55
## The follow-camera loop (2026-10-30, the user's call from the phone): POINT's camera turns with
## the car while the finger is down (false: loop 2a's camera, which waited for the finger to lift).
const FOLLOW_HELD := true
## POINT with FOLLOW_HELD: a held direction is read against the camera's yaw when it was set, so
## the camera coming round doesn't turn it (which made a held stick circle the car, loop 2a);
## moving the finger this many degrees or more sets it again, against the screen as it is now.
const REAIM := 20.0

var scheme := CLASSIC
## True while the stick's finger is down or a direction key is held (POINT: the camera waits).
var held := false
## Seconds since `held` last was true (the camera loop's follow_camera.gd reads it).
var since_release := 99.0
## POINT with FOLLOW_HELD: the held direction (screen) and the camera's yaw when it was set.
var _set_aim := Vector2.ZERO
var _set_yaw := 0.0
## CLASSIC, F 2026-11-13: the HUD's fixed arrow buttons (hud.gd `arrows`: +1 left, -1 right, 0
## none), set by the game before `drive`. An arrow is all or nothing, so the steering it gives
## ramps: ARROW_START of full lock at once (a tap is a small correction), full lock after
## ARROW_RAMP s held. The car's own limits (car.gd max_turn) make full lock gentler at speed.
const ARROW_START := 0.35
const ARROW_RAMP := 0.3
var arrows := 0
var _arrow_dir := 0
var _arrow_t := 0.0
## DEV „Czucie jazdy" arrows (feel_tune.gd TRIAL, F 2026-12-13): the share of lock over the hold,
## [s held, share] corners, straight between (a 100 ms tap ~2-3° at 50 km/h with the quick release);
## a reversal within ARROW_FLIP_GAP s of a hold longer than ARROW_FLIP_HOLD s runs it in ARROW_FLIP s.
const ARROW_TRIAL := [[0.0, 0.26], [0.08, 0.35], [0.16, 0.7], [0.25, 1.0]]
const ARROW_FLIP_HOLD := 0.15
const ARROW_FLIP_GAP := 0.2
const ARROW_FLIP := 0.17
## DEV „Czucie jazdy" bend (feel_tune.gd TRIAL, 2027-01-01): GAS held all through a street corner drove the
## hatch from 30 to 75 km/h and 32 m wide, so every corner asked the thumb to let go in time. With this the
## gas eases as the wheel turns: from BEND_FROM of full lock down to BEND_KMH at BEND_FULL, and it is whole
## again as the wheel comes back. A tap of GAS, the brake and the nitro stay the player's.
const BEND_FROM := 0.5
const BEND_FULL := 0.9
const BEND_KMH := 34.0
var _arrow_flip := false
var _held_dir := 0
var _held_t := 0.0
var _off_t := 99.0


## The share of lock an arrow (or A / D) held `t` s gives: today's smooth ramp, or the DEV trial's
## (`trial`; `flip`: a quick reversal after a hold runs ARROW_TRIAL in ARROW_FLIP s).
static func arrow_share(t: float, trial := false, flip := false) -> float:
	if not trial:
		var u := clampf(t / ARROW_RAMP, 0.0, 1.0)
		return ARROW_START + (1.0 - ARROW_START) * u * u * (3.0 - 2.0 * u)
	var at := t * (float(ARROW_TRIAL[-1][0]) / ARROW_FLIP if flip else 1.0)
	for i in range(1, ARROW_TRIAL.size()):
		var a: Array = ARROW_TRIAL[i - 1]
		var b: Array = ARROW_TRIAL[i]
		if at < float(b[0]):
			return lerpf(float(a[1]), float(b[1]), (at - float(a[0])) / (float(b[0]) - float(a[0])))
	return 1.0


## The gas a held pedal gives with the wheel at `s` of full lock, for a car of top speed `top` m/s (BEND_FROM).
static func bend_gas(s: float, top: float) -> float:
	return lerpf(1.0, minf(BEND_KMH / 3.6 / maxf(top, 0.1), 1.0), smoothstep(BEND_FROM, BEND_FULL, absf(s)))


## Sets the car's controls from the stick (screen space, -1..1, y down; `stick_on` while its
## finger is down), the keys {left, right, up, down, brake}, the on-screen GAS and BRAKE
## pedals, and the camera's yaw in degrees (main.gd's _view_yaw).
func drive(car: Node, stick: Vector2, stick_on: bool, keys: Dictionary, gas: bool, brake: bool, cam_yaw: float,
		dt: float) -> void:
	var left: bool = keys.get("left", false)
	var right: bool = keys.get("right", false)
	var up: bool = keys.get("up", false)
	var down: bool = keys.get("down", false)
	var brake_key: bool = keys.get("brake", false)
	if scheme == CLASSIC:
		_set_aim = Vector2.ZERO
		# The on-screen arrows and the keyboard's A / D (or ← / →) are both all or nothing, so both
		# ramp the same way. Before 2026-12-03 a key gave full lock in the first frame: on the Mac
		# (the iPhone app on a MacBook, mac_mode.gd) every tap of A or D threw the car across the lane.
		var digital: int = arrows if arrows != 0 else int(left) - int(right)
		var s := 0.0
		if digital != 0:
			if digital != _arrow_dir:
				if _arrow_dir != 0:
					_held_dir = _arrow_dir
					_held_t = _arrow_t
					_off_t = 0.0
				_arrow_flip = digital == -_held_dir and _held_t > ARROW_FLIP_HOLD and _off_t < ARROW_FLIP_GAP
				_arrow_dir = digital
				_arrow_t = 0.0
			_arrow_t += dt
			s = float(digital) * arrow_share(_arrow_t, FeelTune.trial.has("arrows"), _arrow_flip)
		else:
			if _arrow_dir != 0:
				_held_dir = _arrow_dir
				_held_t = _arrow_t
				_off_t = 0.0
			_off_t += dt
			_arrow_dir = 0
			_arrow_t = 0.0
		if stick_on and absf(stick.x) > STEER_DEAD:
			var u := clampf((absf(stick.x) - STEER_DEAD) / (1.0 - STEER_DEAD), 0.0, 1.0)
			# A gentle curve: fine corrections near the middle, full lock at the edge. The controls
			# plan PR 2 (Astra 2026-12-05): STRIP_CURVE 0.4 -> 0.55, so the last quarter of the
			# slider no longer gives 39 % of the lock in one bite (half travel 31 % -> 35 %).
			s = -signf(stick.x) * u * (STRIP_CURVE + (1.0 - STRIP_CURVE) * u)
		car.target_dir = Vector3.ZERO
		car.steer = s
		if "quick_release" in car:
			car.quick_release = true  # car.gd RELEASE_LET: Classic only, Point and Fixed keep their own
		car.throttle = (bend_gas(s, car.top_speed()) if FeelTune.trial.has("bend") and car.get("rally") == null else 1.0) if gas or up else 0.0
		car.braking = brake or down or brake_key
		held = false
	else:
		var aim := Vector2.ZERO
		var amount := 0.0
		var length := stick.length()
		if stick_on and length > DEAD:
			aim = stick / length
			amount = clampf((length - DEAD) / (FULL - DEAD), 0.0, 1.0)
		else:
			var k := Vector2(float(right) - float(left), float(down) - float(up))
			if k != Vector2.ZERO:
				aim = k.normalized()
				amount = 1.0
		var yaw := cam_yaw
		if scheme == FIXED or (scheme == POINT and FOLLOW_HELD):
			if aim == Vector2.ZERO:
				_set_aim = Vector2.ZERO
			else:
				if _set_aim == Vector2.ZERO or absf(rad_to_deg(aim.angle_to(_set_aim))) >= REAIM:
					_set_aim = aim
					_set_yaw = cam_yaw
				yaw = _set_yaw
		car.target_dir = screen_to_world(aim, yaw) if aim != Vector2.ZERO else Vector3.ZERO
		car.throttle = amount
		car.steer = 0.0
		if car.get("rally") != null:
			# A slide is steered, not aimed: how far to the side the stick leans is the wheel, how far at all the gas.
			car.target_dir = Vector3.ZERO
			car.steer = -aim.x * amount
		if "quick_release" in car:
			car.quick_release = false
		car.braking = brake or brake_key
		held = stick_on or aim != Vector2.ZERO
	since_release = 0.0 if held else since_release + dt


## Nothing held (the title screen, the helicopter, an autopilot): the camera may follow.
func release() -> void:
	held = false
	arrows = 0
	_arrow_dir = 0
	_arrow_t = 0.0
	_set_aim = Vector2.ZERO


## Whether the follow camera waits for the finger to lift before it comes round (follow_camera.gd
## follow_yaw's `waits`): FIXED never turns, POINT waits only without FOLLOW_HELD, CLASSIC never.
func camera_waits() -> bool:
	return scheme == FIXED or (scheme == POINT and not FOLLOW_HELD)


## A screen direction (x right, y down) as a world direction on the ground for a camera
## turned `yaw` degrees (main.gd's camera: pitch about x, then yaw about y).
static func screen_to_world(s: Vector2, yaw: float) -> Vector3:
	var y := deg_to_rad(yaw)
	var right := Vector3(cos(y), 0.0, -sin(y))
	var ahead := Vector3(-sin(y), 0.0, -cos(y))
	return right * s.x + ahead * -s.y


static func parse(v: String) -> int:
	var k := KEYS.find(v.to_lower())
	return k if k >= 0 else clampi(int(v), 0, NAMES.size() - 1)
