extends RefCounted
## Camera loop: the follow camera's laws, shared by the game (main.gd) and the replay test
## (tools/check_steering.gd), so the test measures the camera the player sees. main.gd keeps the
## camera's yaw (cam_yaw) and centre (cam_focus); this keeps what moves them smoothly: the turn
## rate, the look-ahead, the dead zone and the speed zoom.
##
## - Turning: the camera turns towards the vehicle's heading at a rate set by the error (a gain
##   per second), the rate itself easing in and out (critically damped: no overshoot), never
##   faster than its turn cap. Classic and the helicopter turn with the vehicle's heading.
##   Point's wait path holds still while the finger (or a key) is down and HOLD_DELAY after
##   it lifts, then come round, easing in over RETURN_EASE: a held direction must not turn with the
##   view (loop 2a's steering fix, tools/check_steering.gd). A standing car's camera holds still
##   (the hovering helicopter's comes round); heading wiggles under YAW_DEAD don't turn it.
## - Look-ahead: the view's centre leads the car along the way it goes (Classic: along the
##   camera's forward, which keeps the car still on screen while the camera turns) by LEAD_TIME
##   of its speed (LEAD_TIME_FAST more at top speed), at most LEAD_MAX of the view, turning and
##   growing smoothly (LEAD_TAU) and never faster than LEAD_RATE of the view a second (the car
##   drifts across the screen at most that fast when the way it goes turns); braking, it shrinks
##   by at most LEAD_KEEP of the car's own speed, so the view never slides back past the car: it
##   glides to rest ahead of it, and stays there while the car stands (it moves again when the
##   car does).
## - Dead zone: the centre follows a window DEAD_ZONE of the view wide (on screen), so wiggles
##   inside it don't move the view (FOCUS_RATE then smooths it, as in loop 2a).
## - Speed zoom: the rising chase widens by the sight rule, the fixed view a little and only when fast
##   (`pull_back`; the boats and the benches widen by SPEED_ZOOM at top speed, `widens`), out at ZOOM_OUT_RATE and back in
##   more slowly (ZOOM_IN_RATE), so braking doesn't snap the view in; the zoom's own changes (−,
##   +, a pinch) follow at ZOOM_OUT_RATE both ways. The shadow's sphere doesn't change with the
##   speed zoom (main.gd _camera_far).
## Before the camera loop the turn was a first-order lerp (up to 108°/s in Classic, 135°/s from
## the helicopter 0.6 s after a release), the lead shrank with the speed (the view slid 8 m back
## after a hard stop from 90 km/h) and the speed zoom came back in at once.


## The default view height in metres while driving (was 110 before loop 2a): the car is
## ~58 px long side-on on an iPhone's 1170 lines; still ~3 s of road ahead at 90 km/h.
const DEFAULT_SIZE := 80.0
## The follow-camera loop (2026-10-30): the player's zoom, view heights in metres (pinch, the
## mouse wheel, − and +; saved in Settings), from close to wide; DEFAULT_SIZE is the last.
## 40 m (F, 2026-11-07: "+ a little bit closer"): the car ~115 px long on 1170 lines.
## Build 20 (F 2026-12-08, B20-13: players zoom all the way in at once, it steers easier; the widest
## steps made little sense): a new player starts at START_VIEW with one closer step and three wider;
## the old 100 and 125 m steps are gone (a save there loads as 80).
## F 2026-12-23 (a tester: "the car is so small"): two closer steps, 28 and 20 m, the car twice as big at
## the closest as at the start.
## F 2026-12-25 ("the standard zoom closer, and closer still"): the start is the 28 m step (was 40) and a
## 15 m step joins; 15 m was left out on 23 December for showing 0.6 s of road at top speed, so the close
## steps now look further ahead (`lead_share`).
const VIEWS: Array[float] = [15.0, 20.0, 28.0, 35.0, 40.0, 50.0, 65.0, 80.0]
const START_VIEW := 28.0
## The start before (builds 20 to 23): a save still on it moves to START_VIEW once (settings.gd VIEW_DEFAULT).
const OLD_START_VIEW := 40.0
## What takes a share of the player's zoom (the coffee run's bike, a quest's close shot) or must show
## more than the car (the boat race's rings) counts from this at the closest: the steps under it are
## for driving.
const SHARED_LEAST := 35.0
## Minimum distance to the orthographic follow camera, in metres.
const CAMERA_DISTANCE := 500.0
## The helicopter's own zoom (build 20 plan, F's B20-13 with Astra's warning): it was the car's zoom
## × 1.79, so a 40 m start would have flown a 71 m view and shown even less city from the air. Now
## it starts at HELI_START (65 m × 1.79: what a new player flew before build 20) and the zoom
## buttons and pinch step HELI_VIEWS while flying (`heli_step`, kept for the session, not saved).
## F 2026-12-20 playtest ("it zoomed me super far out, the helicopter is tiny, why can't I zoom"):
## the start is the closest step (90 m, was 116) and the − / + buttons stay up in flight (hud.gd).
const HELI_VIEWS: Array[float] = [90.0, 116.0, 150.0]
const HELI_START := 90.0
## The helicopter's view widens by this share at its top speed (was 0.2), and its look-ahead may lead
## by HELI_LEAD of the view (the car's LEAD_MAX 0.2): flying straight showed the helicopter and its
## shadow and little of where it went (F 2026-12-08, B20-22: "flying ahead you see nothing").
## F 2026-12-20: 0.2 (was 0.3), with the smaller widening by height (main.gd `heli_widen`).
const HELI_SPEED_ZOOM := 0.2
const HELI_LEAD := 0.3
## The camera's angle over the ground in degrees (main.gd camera_pitch is minus this), Settings →
## Obraz "Kąt kamery" (F, 2026-11-07). 30 is the game's look and the default; steeper ones show
## less of the street ahead (ground depth = view height / sin angle) and more of the roofs.
const PITCHES: Array[float] = [30.0, 40.0, 50.0]
const DEFAULT_PITCH := 30.0
## Starting diagonal of the overhead view, also the reference for street dressing and shots.
const DEFAULT_YAW := 45.0
## DEV → "Kąt kamery (test)" (F 2026-12-03: "a slider from almost 0 degrees to the top view, to try
## the options"): the angles the DEV slider offers; one more step past the last is the top-down
## view. Saved in settings.gd `pitch` like Obraz's three (an angle Obraz lacks lights none there).
## A low angle shows far more ground (main.gd `_camera_far`), so it draws more: a test, not a choice.
const TEST_PITCHES: Array[float] = [10.0, 15.0, 20.0, 25.0, 30.0, 35.0, 40.0, 45.0, 50.0, 55.0, 60.0, 65.0, 70.0, 75.0, 80.0, 85.0]
## DEV → "Okno przez budynki (test)" (F 2026-12-03, the car hidden behind a wall): the size of the
## see-through window round the car (main.gd `_update_ghost`) as a share of the game's; 1 the default.
const GHOST_SCALES: Array[float] = [0.6, 0.8, 1.0, 1.25, 1.5, 1.75, 2.0, 2.5]
## The see-through gate (F 2026-12-03, a big dithered circle round the car in a street the car
## was plainly seen in): the occlusion ghost (main.gd `_update_ghost`) opens only while a building
## stands between the camera and the vehicle (`covered`), and grows and shrinks instead of popping
## (`gate_step`). Before, it ghosted every roof on the camera's side of the car whenever the view
## had one near it, so a seen car drove in a round screen-door of half-drawn roofs.
## The walk from the vehicle back to the camera stops above the tallest roof (the Palace's spire).
const GATE_TOP := 240.0
## Its step along the view ray, m (2.6 m over the ground: under a roof-grid cell, map_builder.gd
## ROOF_CELL 4 m, so no cell on the line is stepped over).
const GATE_STEP := 3.0
## Crowns within this of a street-level camera are cleared out of its way (m, as far as the car: lens_clear.gdshaderinc).
const EYE_CLEARS := 13.0
## It starts this far along the ray (about 5 m out over the ground): the 4 m cells beside the
## vehicle may hold the wall it drives along, which doesn't hide it (a car in plain sight beside
## a 33 m block opened the window with 2.5 m); a block standing in front still holds the ray here.
const GATE_NEAR := 6.0
## How often the walk runs, s: one of the four points (the vehicle's three and the forward peek's)
## each GATE_EVERY / 4 s, so a frame pays for one point's walk at most (the cloud's CPU, a car in an
## open street, the longest walk: with all three points every 0.1 s it was 0.04 ms a frame on
## average and 0.46 ms on the walk's frame).
const GATE_EVERY := 0.15
## The window opens over GATE_OPEN s, stays open GATE_HOLD s after the vehicle shows again (a gap
## between two houses doesn't flicker it) and then closes over GATE_CLOSE s.
const GATE_OPEN := 0.2
const GATE_CLOSE := 0.35
const GATE_HOLD := 0.6
## The forward peek (F 2026-12-07, "the windows when the car is behind a building"; the camera
## critique of 5 Dec, Astra S1: at 30 degrees a 20 m front hides ~35 m of street behind it, so the
## window showed the car and still hid the corner it must turn into). The gate walks a fourth point
## this far ahead along the car's travel (PEEK_TIME s of it, PEEK_MIN..PEEK_MAX m; none under
## PEEK_SPEED m/s or for the helicopter), and the window (ghost.gdshaderinc) stretches from the car to
## it, so the street the car is driving into shows through the block that hides it.
const PEEK_TIME := 0.45
const PEEK_MIN := 6.0
const PEEK_MAX := 12.0
const PEEK_SPEED := 3.0
## How fast the peek point follows the travel, 1/s (a skid's wobble doesn't swing the window).
const PEEK_EASE := 3.0
## The window's size: this share of the view's height, within MIN..MAX m (main.gd `_update_ghost`), and its
## shape (ghost.gdshaderinc: how far it is lifted and stretched up, and the middle of its rim).
const WINDOW_SHARE := 0.22
const WINDOW_MIN := 14.0
const WINDOW_MAX := 50.0
## ... and at most this share of a close view, so it stays a window (the same from the 35 m step up).
const WINDOW_MOST := 0.4
const WINDOW_LIFT := 0.2
const WINDOW_UP := 1.35
const WINDOW_RIM := 0.79
## Tree crowns (F 2026-12-19, a build 20 tester: "driving through the Powiśle park the big crowns hide
## the car; make them see-through like the buildings"). The same walk asks the map's crown grid
## (map_builder.gd `crown_covers`) for the vehicle's three points, from CROWN_NEAR m along the ray (a
## crown right over the car hides it; GATE_NEAR's 6 m is for walls beside it) up to CROWN_CEIL m (the
## grid's top). A crown opens only the crowns' own hole (`crown_shown`), never the buildings' ghost: a
## roof the car is plainly seen past stays whole under a park's trees (F's complaint of 3 Dec).
const CROWN_NEAR := 1.5
const CROWN_CEIL := 88.0
## A pinch takes a step each time the fingers' span changes by this ratio.
const PINCH_STEP := 1.2
## The view widens by this share at top speed, only where `widens` is on.
const SPEED_ZOOM := 0.25
## Whether the fixed view widens by SPEED_ZOOM, in step with the speed from a standstill. Off for the car
## since F 2026-12-23 ("turn the camera's pulling away off by default"). main.gd turns it on for the boats
## (their race is framed with it) and the benches (their numbers stay comparable).
var widens := false
## The fixed view's own, small pull-back (F 2026-12-27, after a day without any: "at high speed the camera
## should still move away a little, by default"): nothing up to PULL_FROM km/h, so town driving keeps the
## car's size, then easing to PULL_SHARE of the player's zoom at PULL_TO, just under the stock car's 108;
## faster cars and the nitro get no more. The camera's angle never changes. It counts from the felt speed,
## so a dab of the brake hardly moves it. The 28 m start goes to 33 m flat out.
const PULL_SHARE := 0.18
const PULL_FROM := 60.0
const PULL_TO := 105.0
## Whether the pull-back is on this frame (`start_from`): the plain drive, not a bike, a boat, a picture an
## activity frames, or a bench.
var pulls := false
## The top-down camera (F 2026-11-17, main.gd `top_down`): the view widens by this share at top
## speed instead, the classic overhead feel of the city pulling away as the car speeds up. Straight
## down the view shows `size` m of ground front to back (the 30° view shows twice that), so even
## at top speed it shows less ground, and draws less, than the 30° view.
const TOP_DOWN_ZOOM := 0.5
## DEV → "Widok kamery · Camera view" (settings.gd `camera_view`, F 2026-11-17): 0 the game's view,
## 1 top-down (main.gd `top_down`), 2 aerial: the 30° view AERIAL_VIEW m tall, high over the city
## like the website's Stadion Narodowy shots (docs/store/screenshots: --size=260). The streamer
## loads by the view's frustum, so the wide view fills in; it draws far more than the 80 m view.
const VIEW_NORMAL := 0
const VIEW_TOP_DOWN := 1
const VIEW_AERIAL := 2
## Camera rework (F 2026-12-05, players found the 30° view hard to drive: what is ahead comes too
## late): the rising chase (Obraz → Kamera "Wznosząca") sits at RISE_LOW over the ground at a crawl
## and rises to RISE_HIGH as the car speeds up, widening the view by the sight rule (`sight_size`),
## heading-up like the classic view. VIEW_TOP_FOLLOW (DEV only): a near-top view that turns with
## the car (the north-up top kept losing where the car points: 0 of 7 players who tried it kept it).
const VIEW_RISING := 3
const VIEW_TOP_FOLLOW := 4
## DEV → "Widok z ulicy (test)" (F 2026-12-22): the low chase behind the car and the driver's own view,
## perspective lenses that eye_view.gd puts on after this camera's step (the saved overhead view keeps tracking the car).
const VIEW_CHASE := 5
const VIEW_CABIN := 6
## The same row's third choice (F 2026-12-23, after the game #DRIVE): high behind the car, looking down
## the road, the car large in the lower middle.
const VIEW_HIGH := 7
## The public Camera row, in the order recorded by the `angle` setting event.
const CAMERA_CHOICES := [VIEW_NORMAL, VIEW_RISING, VIEW_HIGH, VIEW_CABIN]
## RISE_LOW 30 (F 2026-12-10: "standing we had 30, why 35?"): the classic angle at a crawl; was 35.
const RISE_LOW := 30.0
const RISE_HIGH := 50.0
## The felt speed (km/h) where the rise starts and where it is whole (build 20, B20-12, F: it should
## rise with speed and felt fixed: from 30 to 80 km/h, was 40 to 90, so the stock car's 108 km/h
## top sits well inside the whole rise).
const RISE_FROM := 30.0
const RISE_TO := 80.0
## The helicopter's angle in the rising chase (build 20 plan, Astra B-11: a take-off kept whatever
## angle the car had, 35 from a standstill and 50 from a fast straight, for the whole flight): the
## rise eases here once in the air, at RISE_RATE, and back down to the car's as it lands.
const RISE_FLY := 40.0
## How fast the angle may change, degrees a second: up as the car speeds up, down as it settles.
const RISE_RATE := 9.0
const SETTLE_RATE := 4.0
## The felt speed follows the real one over SPEED_TAU_UP s speeding up and SPEED_TAU_DOWN s slowing
## down, so a dab of the brake (a corner, a tram) doesn't drop the view and lift it again.
const SPEED_TAU_UP := 0.5
const SPEED_TAU_DOWN := 1.6
## The sight rule: the road shown ahead of the car is SIGHT_TIME s of its speed (easing to
## SIGHT_FLOOR s from SIGHT_FAST km/h, nitro), with the car SIGHT_SHARE of the screen from its top
## edge; the speed zoom gives the view what that needs, at most SIGHT_CAP of the player's zoom
## (`sight_cap`). Build 20 (F 2026-12-10, after the clips): a 104 m reach (2.6x a 40 m zoom) was "too
## aggressive"; F chose the small one, so a 40 m start widens to 64 m flat out (~1.7 s of road at
## 108 km/h, Astra B-03's warning taken knowingly). Past FAST_FROM km/h (a garage car's top, the
## nitro) the cap grows to SIGHT_CAP_FAST at FAST_TO, so a stage-3 car in nitro still sees the road it
## needs to stop (check_car_balance); the stock car (108 km/h) never gets there.
const SIGHT_TIME := 2.8
const SIGHT_FLOOR := 2.2
const SIGHT_FAST := 120.0
const SIGHT_SHARE := 0.6
const SIGHT_CAP := 0.6
const SIGHT_CAP_FAST := 1.2
const FAST_FROM := 110.0
const FAST_TO := 180.0
const TOP_FOLLOW_PITCH := 72.0
const AERIAL_VIEW := 260.0
## Turn caps in degrees per second. The flight camera can catch up to an 80°/s heading turn.
const MAX_TURN := 64.0
const HELI_MAX_TURN := 100.0
## A race seen from behind the car (`look_to`): the camera knows the way and turns quicker, or it is still
## looking down the last street when the car is out of a hairpin.
const RACE_MAX_TURN := 120.0
const RACE_GAIN := 4.0
## Classic: the turn rate per degree of error (1/s), at FULL_SPEED and over (loop 2a's 2.2).
const TURN_GAIN := 2.2
## Point: the turn rate per degree of error (1/s).
const RETURN_GAIN := 1.1
## When waiting, hold still this long after the finger lifts, then ease in over
## RETURN_EASE.
const HOLD_DELAY := 0.6
const RETURN_EASE := 0.8
## The speed (m/s) from which the camera turns in full: Classic at 8 m/s, Point down to a crawl
## (3 m/s: off the gas the car soon slows down).
const FULL_SPEED := 8.0
const FULL_SPEED_POINT := 3.0
## Heading wiggles under this (degrees) don't turn the camera.
const YAW_DEAD := 1.0
## The look-ahead: LEAD_TIME s of the speed, LEAD_TIME_FAST s more at top speed, at most LEAD_MAX
## of the view height, eased over LEAD_TAU s; braking it gives back at most LEAD_KEEP of the car's
## speed.
const LEAD_TIME := 0.4
const LEAD_TIME_FAST := 0.25
const LEAD_MAX := 0.2
## A close view looks further ahead: from LEAD_FAR_VIEW m down to LEAD_NEAR_VIEW m the most grows from
## LEAD_MAX to LEAD_NEAR of the view (the car then sits three quarters down the screen), so 28 m shows
## about 1.3 s of road at 108 km/h, not 1.1, and 15 m 0.75 s, not 0.6.
const LEAD_NEAR := 0.5
const LEAD_NEAR_VIEW := 20.0
const LEAD_FAR_VIEW := 40.0
const LEAD_TAU := 0.7
const LEAD_RATE := 0.035
## DEV „Czucie jazdy" ahead (feel_tune.gd TRIAL, F 2026-12-13): the Classic car's lead may grow this
## fast instead (the launch outran LEAD_RATE: at 70-90 km/h 3-4 m more road ahead); main.gd sets
## `lead_rate` each frame, LEAD_RATE for the helicopter and the other schemes.
const TRIAL_LEAD_RATE := 0.065
var lead_rate := LEAD_RATE
const LEAD_KEEP := 0.5
## The dead zone's radius, a share of the view height (0.4 m at 80 m: ~7 px of 1320 lines).
const DEAD_ZONE := 0.005
## How quickly the view's centre follows the dead zone's window (1/s, loop 2a's).
const FOCUS_RATE := 6.0
## The speed zoom's rates (1/s): out as the car speeds up, in as it slows.
const ZOOM_OUT_RATE := 2.5
const ZOOM_IN_RATE := 0.8

## The camera's turn rate now, degrees a second.
var turn := 0.0
## The look-ahead now (metres, on the ground).
var lead := Vector3.ZERO
var _window := Vector3.INF
var _base := -1.0
var _extra := 0.0
## The helicopter's zoom now (HELI_VIEWS).
var heli_view := HELI_START
## The camera view (VIEW_*), set by main.gd through `set_mode`.
var mode := VIEW_NORMAL
var _overhead := VIEW_NORMAL
## The rising chase's felt speed (km/h) and angle now (degrees over the ground).
var felt := 0.0
var rise := RISE_LOW

## Apply an offset in the camera plane, shared by driving and boating.
static func translate_view(cam: Camera3D, offset: Vector2) -> void:
	var basis := cam.global_transform.basis
	cam.global_translate(basis.x * offset.x + basis.y * offset.y)


## main.gd's camera view changed (Settings, DEV, the bench): keeps the mode and answers whether it
## is the north-up top-down view (main.gd `top_down`). A new mode starts without the old turn rate.
func set_mode(view: int, overhead := VIEW_NORMAL) -> bool:
	if view != mode:
		stop_turning()
	mode = view
	# Keep the underlying overhead pose running through either street view.
	# Resetting its pitch on a tap would jump on frame one at speed.
	var next := above(overhead) if view in [VIEW_CABIN, VIEW_HIGH] else view
	if next != _overhead:
		felt = 0.0
		rise = RISE_LOW
	_overhead = next
	return view == VIEW_TOP_DOWN


func overhead_view() -> int:
	return VIEW_NORMAL if _overhead == VIEW_CHASE else _overhead


## Whether the speed zoom follows the sight rule (the rising chase and DEV's top that follows).
func sighted() -> bool:
	return _overhead == VIEW_RISING or mode == VIEW_TOP_FOLLOW


## Whether the view is one of eye_view.gd's street-level ones.
func eyed() -> bool:
	return mode == VIEW_CHASE or mode == VIEW_CABIN or mode == VIEW_HIGH


## The driver's view stands behind the car in the street.
func behind() -> bool:
	return mode == VIEW_CHASE or mode == VIEW_HIGH


## The camera's pitch this frame (main.gd's sign: minus degrees over the ground): the rising
## chase's angle, DEV's top that follows, or `classic` (the player's Obraz/DEV angle).
func pitch_now(classic: float) -> float:
	if _overhead == VIEW_RISING:
		return -rise
	if mode == VIEW_TOP_FOLLOW:
		return -TOP_FOLLOW_PITCH
	return classic


## The size (m) this frame's car view counts from: the player's zoom `size`, at least SHARED_LEAST when it is
## `shared` with the bike, a boat or a close shot; `wide` says whether the fixed view widens by SPEED_ZOOM.
## A plain drive (neither) has the small pull-back instead.
func start_from(size: float, shared: bool, wide: bool) -> float:
	widens = wide
	pulls = not shared and not wide
	return maxf(size, SHARED_LEAST) if shared else size


## Whether the car's view counts from SHARED_LEAST: on the bike or a boat (`ride`), and in any picture an activity
## frames itself, closer or wider (`share` of the view; 1 = none). The sightseeing bus works its wide view out from
## that size, so a player zoomed in further lost the bus off the screen.
static func is_shared(ride: bool, share: float) -> bool:
	return ride or not is_equal_approx(share, 1.0)


## The see-through window's radius (m) for a view `size` m tall.
static func window(size: float) -> float:
	return clampf(size * WINDOW_SHARE, minf(WINDOW_MIN, size * WINDOW_MOST), WINDOW_MAX)


## The rising chase's angle for a felt speed (km/h): RISE_LOW to RISE_HIGH, eased.
static func rise_target(kmh: float) -> float:
	return lerpf(RISE_LOW, RISE_HIGH, smoothstep(RISE_FROM, RISE_TO, kmh))


## The view height (m) that shows SIGHT_TIME s of road ahead at `kmh` with the camera `pitch`
## degrees over the ground: the ground ahead of the car is SIGHT_SHARE × size / sin(pitch).
static func sight_size(kmh: float, pitch: float) -> float:
	var t := lerpf(SIGHT_TIME, SIGHT_FLOOR, smoothstep(SIGHT_FAST, SIGHT_FAST + 40.0, kmh))
	return t * kmh / 3.6 * sin(deg_to_rad(pitch)) / SIGHT_SHARE


## The speed zoom (metres more than `view`, the player's zoom) for a car going `speed` m/s with a
## top speed of `top`; steps the rising chase's angle too. The top-down view widens by its share of the
## top speed (TOP_DOWN_ZOOM), the fixed view by its small pull-back or, where `widens` is on, SPEED_ZOOM.
func speed_zoom(view: float, speed: float, top: float, top_down: bool, dt: float) -> float:
	var kmh := absf(speed) * 3.6
	felt = lerpf(felt, kmh, 1.0 - exp(-dt / (SPEED_TAU_UP if kmh > felt else SPEED_TAU_DOWN)))
	var want := rise_target(felt)
	rise = clampf(want, rise - SETTLE_RATE * dt, rise + RISE_RATE * dt)
	if sighted() and not top_down:
		var pitch := rise if _overhead == VIEW_RISING else TOP_FOLLOW_PITCH
		return clampf(sight_size(kmh, pitch) - view, 0.0, sight_cap(view, kmh))
	if not top_down and not widens:
		return view * pull_back(felt) if _pulling() else 0.0
	return view * (TOP_DOWN_ZOOM if top_down else SPEED_ZOOM) * clampf(speed / top, 0.0, 1.0)


## The share of the player's zoom the fixed view pulls back by at a felt speed (km/h).
static func pull_back(kmh: float) -> float:
	return PULL_SHARE * smoothstep(PULL_FROM, PULL_TO, kmh)


## Only the game's own view pulls back: the aerial one is wide already, the street-level ones have a lens.
func _pulling() -> bool:
	return pulls and (mode == VIEW_NORMAL or switching and _overhead == VIEW_NORMAL)


## The most the fixed view's speed zoom adds, a share of the player's zoom.
func _share() -> float:
	return SPEED_ZOOM if widens else PULL_SHARE if _pulling() else 0.0


## The most the sight rule's speed zoom adds to a `view` m tall at `kmh` (SIGHT_CAP of it, growing to
## SIGHT_CAP_FAST between FAST_FROM and FAST_TO km/h).
static func sight_cap(view: float, kmh := 0.0) -> float:
	return view * lerpf(SIGHT_CAP, SIGHT_CAP_FAST, smoothstep(FAST_FROM, FAST_TO, kmh))


## The helicopter in the rising chase: the angle eases to RISE_FLY (see there). The car's felt speed
## starts again from the air's, so a landing settles the view back down by SETTLE_RATE.
func fly_step(dt: float) -> void:
	felt = 0.0
	if _overhead == VIEW_RISING:
		rise = move_toward(rise, RISE_FLY, RISE_RATE * dt)


## The widest view (m) the speed zoom gives a player's `view` in this mode (main.gd `_camera_far`).
func widest(view: float, top_down: bool) -> float:
	if top_down:
		return view * (1.0 + TOP_DOWN_ZOOM)
	return view + (sight_cap(view, FAST_TO) if sighted() else _share() * view)


## Godot fits the whole orthographic box to the directional shadow map.
## Quantize its diagonal, keeping a spare slice before shrinking so a view near a boundary
## can grow and shrink without changing the shadow grid. The far plane compensates for changes
## in view height and still reaches the ground.
const SHADOW_SPAN_STEP := 8.0
var _shadow_span := 0.0


func shadow_depth(height: float, widest_height: float, aspect: float, pitch: float,
		distance: float, base_distance: float, clearance: float, driving: bool) -> float:
	var slope := 1.0 / tan(deg_to_rad(maxf(absf(pitch), 5.0)))
	var envelope := 1.0 / tan(deg_to_rad(RISE_LOW)) if driving and _overhead == VIEW_RISING else slope
	var reach := maxf(base_distance, widest_height * 1.6) + 0.5 * widest_height * envelope + clearance
	var need := distance + 0.5 * height * slope + clearance
	var cross_section := aspect * aspect + 1.0
	var height_sq := height * height * cross_section
	var span_sq := maxf(reach * reach + widest_height * widest_height * cross_section, need * need + height_sq)
	# Flight too (F 2026-12-20, the helicopter's shadows crawled: the span changed with every metre of
	# height or zoom, so the shadow map's texels changed size under a held sun). Only the pitch
	# envelope above is the chase's own.
	var span := sqrt(span_sq)
	if span > _shadow_span or span <= _shadow_span - 2.0 * SHADOW_SPAN_STEP:
		_shadow_span = ceilf(span / SHADOW_SPAN_STEP) * SHADOW_SPAN_STEP
	span_sq = _shadow_span * _shadow_span
	return sqrt(maxf(span_sq - height_sq, need * need))


## The follow camera's next yaw (degrees, main.gd's cam_yaw) for a vehicle with `heading`
## (degrees, its rotation.y) going `speed` m/s. With `waits` it holds still
## while `held` and HOLD_DELAY after `since_release`, then comes round; otherwise (Classic) it turns
## with the vehicle, at `gain` (Classic's TURN_GAIN; Point's RETURN_GAIN since the follow-camera
## loop). `full`: the speed from which it turns in full (0: at any speed).
func follow_yaw(yaw: float, heading: float, speed: float, waits: bool, held: bool, since_release: float,
		full: float, dt: float, gain := TURN_GAIN, race_look := true) -> float:
	var share := 1.0 if full <= 0.0 else clampf(speed / full, 0.0, 1.0)
	if race_look and look_to != INF and eyed():
		return turn_towards(yaw, look_to, RACE_GAIN, 1.0, dt, 0.0, RACE_MAX_TURN)
	if waits:
		if held or since_release < HOLD_DELAY:
			turn = 0.0
			return yaw
		var ease := smoothstep(HOLD_DELAY, HOLD_DELAY + RETURN_EASE, since_release)
		return turn_towards(yaw, heading, RETURN_GAIN, ease * share, dt)
	return turn_towards(yaw, heading, gain, share, dt)


## The camera behind the car, low in the street (eye_view.gd; 2027-01-01). The view from above shows the side
## street before the car turns, so its slow turn is calm there; from behind the same turn hung 27 to 36 degrees
## back in a street corner, and the road after the corner was past the edge of the picture. This one goes with
## the turn the driver steers (STREET_FOLLOW of `spin`, the car's yaw rate in degrees/s), looks STREET_LOOK s of
## it into the bend (STREET_LOOK_MOST degrees at most), and pulls harder the further behind it is (STREET_PULL
## per degree, up to STREET_GAIN_MOST). Turning slower than STREET_CALM degrees/s is a correction in the lane: that
## part doesn't count, so the picture stays calm on a straight.
## It turns faster than MAX_TURN only as far as the car itself steers: a hit that throws the car round doesn't whip it.
const STREET_GAIN := 2.4
const STREET_PULL := 0.05
const STREET_GAIN_MOST := 6.0
const STREET_FOLLOW := 0.25
const STREET_LOOK := 0.05
const STREET_CALM := 25.0
const STREET_LOOK_MOST := 15.0
const STREET_MAX_TURN := 130.0


func follow_street(yaw: float, heading: float, spin: float, dt: float) -> float:
	if look_to != INF and eyed():
		return turn_towards(yaw, look_to, RACE_GAIN, 1.0, dt, 0.0, RACE_MAX_TURN)
	var bend := signf(spin) * maxf(absf(spin) - STREET_CALM, 0.0)
	var aim := heading + clampf(bend * STREET_LOOK, -STREET_LOOK_MOST, STREET_LOOK_MOST)
	var gain := minf(STREET_GAIN * (1.0 + STREET_PULL * absf(wrapf(aim - yaw, -180.0, 180.0))), STREET_GAIN_MOST)
	return turn_towards(yaw, aim, gain, 1.0, dt, bend * STREET_FOLLOW, clampf(absf(spin) * 1.25, MAX_TURN, STREET_MAX_TURN))


## Where a race's camera behind the car looks (degrees, as a heading), set by the race each frame; INF:
## the follow camera's own rule.
var look_to := INF


## Follow the helicopter even at a hover. Its yaw rate (degrees/s) keeps the camera with a long turn.
func follow_heli(yaw: float, heading: float, yaw_rate: float, dt: float) -> float:
	return turn_towards(yaw, heading, TURN_GAIN, 1.0, dt, yaw_rate, HELI_MAX_TURN)


## The helicopter's framing (GAMEPLAY_PLAN 3.1, 2026-11-03). The camera aims this share of the
## height down from the helicopter: half way to the shadow up to AIM_LOW_TOP, AIM_HIGH from
## AIM_HIGH_FROM up. At the 30° pitch the helicopter and its shadow are h·cos 30° apart on screen,
## so the old fixed half put it at the top edge from ~250 m (12 % from the top at 330 m).
## Build 20: 40 m (was 50): the helicopter's own 116 m start view, narrower than the 143 m this
## was set at, put it 30 % from the top at 65-70 m up.
## F 2026-12-20: 10 and 120 (were 40 and 140) with the closer 90 m start, which put the helicopter
## 25 % from the top at 60-80 m up (check_heli_view.gd keeps it in 30-50 % at every zoom step).
const AIM_LOW_TOP := 10.0
const AIM_HIGH_FROM := 120.0
const AIM_HIGH := 0.1


static func heli_aim_share(above_ground: float) -> float:
	return lerpf(0.5, AIM_HIGH, smoothstep(AIM_LOW_TOP, AIM_HIGH_FROM, above_ground))


## The helicopter's zoom `steps` HELI_VIEWS steps wider (+) or closer (-) from `size`.
static func heli_step(size: float, steps: int) -> float:
	var k := 0
	for i in HELI_VIEWS.size():
		if absf(HELI_VIEWS[i] - size) < absf(HELI_VIEWS[k] - size):
			k = i
	return HELI_VIEWS[clampi(k + steps, 0, HELI_VIEWS.size() - 1)]


## Ease towards the heading's turn rate plus the yaw correction (`gain` × error beyond YAW_DEAD).
## `share` scales the capped rate, which eases in over 1 / (4 gain) s.
func turn_towards(yaw: float, heading: float, gain: float, share: float, dt: float,
		heading_rate := 0.0, max_turn := MAX_TURN) -> float:
	var err := wrapf(heading - yaw, -180.0, 180.0)
	err = signf(err) * maxf(absf(err) - YAW_DEAD, 0.0)
	var want := clampf(heading_rate + gain * err, -max_turn, max_turn) * share
	turn += (want - turn) * (1.0 - exp(-4.0 * gain * dt))
	return yaw + turn * dt


## A camera that doesn't follow (Fixed, the rotate buttons): it isn't turning by itself.
func stop_turning() -> void:
	turn = 0.0


## The look-ahead for a car going `vel` (m/s) with a top speed of `top`, for a view `size` m tall.
## With `forward` (the camera's forward on the ground: Classic, where the camera turns with the
## car) it lies along the camera's forward, so the car keeps its place on screen while the camera
## turns (along the car's way, it would sweep the car round the screen's middle as the camera
## lags behind the car in a turn); otherwise (Point, Fixed, the helicopter: any way across the
## screen) along the way the car goes.
func lead_step(vel: Vector3, top: float, size: float, dt: float, forward := Vector3.ZERO, most_share := LEAD_MAX,
		distance := -1.0) -> Vector3:
	var v := Vector3(vel.x, 0.0, vel.z)
	var speed := v.length()
	if distance >= 0.0:
		var want := v.normalized() * distance * smoothstep(0.0, 0.15, speed / top)
		lead = lead.lerp(want, 1.0 - exp(-dt / 0.25))
		return lead
	var most := size * most_share
	if speed < 0.05:
		if forward != Vector3.ZERO:
			lead = forward * clampf(lead.dot(forward), -most, most)
		lead = lead.limit_length(most)
		return lead
	var t := LEAD_TIME + LEAD_TIME_FAST * clampf(speed / top, 0.0, 1.0)
	var want := (v * t).limit_length(most)
	var dir := v / speed
	if forward != Vector3.ZERO:
		# One length along the camera's forward (behind when reversing).
		var now := lead.dot(forward)
		var goal := want.dot(forward)
		var step := clampf((goal - now) * (1.0 - exp(-dt / LEAD_TAU)), -lead_rate * size * dt, lead_rate * size * dt)
		var keep_back := LEAD_KEEP * speed * dt * absf(dir.dot(forward))
		if signf(now) == signf(dir.dot(forward)) and absf(now + step) < absf(now) - keep_back:
			step = signf(now) * (absf(now) - keep_back) - now
		lead = forward * clampf(now + step, -most, most)
		return lead
	var step := (want - lead) * (1.0 - exp(-dt / LEAD_TAU))
	var next := lead + step.limit_length(lead_rate * size * dt)
	# Braking: along the way the car goes, give back at most LEAD_KEEP of its speed.
	var floor_along := lead.dot(dir) - LEAD_KEEP * speed * dt
	var along := next.dot(dir)
	if along < floor_along:
		next += dir * (floor_along - along)
	lead = next.limit_length(most)
	return lead


## The most the Classic car's look-ahead may be, a share of a view `size` m tall (see LEAD_NEAR).
static func lead_share(size: float) -> float:
	return remap(clampf(size, LEAD_NEAR_VIEW, LEAD_FAR_VIEW), LEAD_FAR_VIEW, LEAD_NEAR_VIEW, LEAD_MAX, LEAD_NEAR)


## How fast that look-ahead may grow, a share of the view a second: `rate`, quickened in a close view as
## much as the look-ahead is longer, so it is out by the time the car is fast.
static func lead_pace(rate: float, size: float) -> float:
	return rate * lead_share(size) / LEAD_MAX


## The road (m) the fixed view `size` m tall shows ahead of the Classic car, the look-ahead fully out.
static func road_ahead(size: float) -> float:
	return size * 0.5 / sin(deg_to_rad(DEFAULT_PITCH)) + size * lead_share(size)


## A placed or towed car: no look-ahead.
func reset_lead() -> void:
	lead = Vector3.ZERO


## Drop the boat's lead, tracking window and speed zoom when the race releases the camera.
func reset_boat_frame() -> void:
	reset_lead()
	_window = Vector3.INF
	felt = 0.0
	rise = RISE_LOW


## The view's next centre: `focus` (main.gd's cam_focus) follows a window DEAD_ZONE × `size`
## wide on screen (the camera's `basis`) that `target` (the vehicle plus its lead) drags along.
func focus_step(focus: Vector3, target: Vector3, basis: Basis, size: float, rate: float, dt: float) -> Vector3:
	if _window == Vector3.INF:
		_window = focus
	var off := target - _window
	var r := off.dot(basis.x)
	var u := off.dot(basis.y)
	var d := sqrt(r * r + u * u)
	var radius := DEAD_ZONE * size
	if d > radius:
		_window += (basis.x * r + basis.y * u) * ((d - radius) / d)
	# Along the view (into the screen) nothing shows: no dead zone.
	_window += basis.z * off.dot(basis.z)
	return focus.lerp(_window, 1.0 - exp(-rate * dt))


## F 2026-12-03: the DEV test slider's step for a camera angle (degrees over the ground): the
## nearest of TEST_PITCHES.
static func test_pitch_step(angle: float) -> int:
	var best := 0
	for i in TEST_PITCHES.size():
		if absf(TEST_PITCHES[i] - angle) < absf(TEST_PITCHES[best] - angle):
			best = i
	return best


## DEV's test pitch in degrees, or -1 for the top-down step.
static func test_angle(step: int) -> float:
	return -1.0 if step >= TEST_PITCHES.size() else TEST_PITCHES[clampi(step, 0, TEST_PITCHES.size() - 1)]


static func above(view: Variant) -> int:
	return VIEW_RISING if view is int and view == VIEW_RISING else VIEW_NORMAL


static func cycle(view: int, overhead: int) -> int:
	return VIEW_CABIN if view == VIEW_HIGH else above(overhead) if view == VIEW_CABIN else VIEW_HIGH


## A single reversible path, measured in seconds. A new tap changes only the target,
## so even a reversal at the projection boundary starts at the displayed framing.
const BEHIND := 0.55
const INSIDE := BEHIND + 0.45
const ENTRY_ALIGN := 0.34
const ENTRY_DESCENT := 0.64
const ENTRY_REACH_EASE := 1.6
const ENTRY_CLEAR := 0.35
const ENTRY_NEAR := 0.06
const ENTRY_SEAT := 0.2  ## how far behind the eye (m) the cabin is first seen
const HANDOFF := 0.24
const HANDOFF_CLEAR := 11.0  ## how near the car (m) the picture starts at the handoff: past the next house, short of the street under the frame
## A failed sector may keep returning to the worker queue. Bound the
## flight without treating a proxy as a safe destination.
const MAX_VIEW_WAIT := 3.0
var wait_seconds := 0.0
var at_once := false  ## the switch was asked for without a flight (calm motion)
var held := false  ## a switch that waits for scenery before its flight has begun
var switching := false
var travel := 0.0
var destination := 0.0
var cut := false
var street_yaw := INF
var origin_view := VIEW_NORMAL
var origin_model := ""
var _arc := INF


static func stop_at(view: int) -> float:
	return INSIDE if view == VIEW_CABIN else BEHIND if view == VIEW_HIGH else 0.0


## Include a held intermediate frame, but let the normal city run while
## waiting at the starting view for a late sector.
func travelling() -> bool:
	return switching and (not cut or travel != stop_at(origin_view))


func cancel() -> void:
	switching = false
	street_yaw = INF


func request(view: int, instant: bool, model: String) -> void:
	wait_seconds = 0.0
	held = false
	at_once = instant
	origin_model = model
	if not switching:
		_arc = INF
		origin_view = mode
		travel = stop_at(mode)
	destination = stop_at(view)
	switching = destination != travel
	cut = instant


## A cinematic moment has just brought the camera home, which is the view from above. A driver who
## plays at street level then swings down behind the car on the button's own path, in place of a jump.
## The view the flight may fall back to is that street view, so a late sector never leaves them above.
func land(model: String) -> void:
	request(mode, false, model)
	travel = 0.0
	switching = destination > 0.0


## Both ends move with the driver. Ease to a compact orthographic shot around the car,
## then match its picture height at the car before widening the lens on approach.
## The street section travels only the final few metres, never the 500 m ortho offset.
func approach(cam: Camera3D, car: Vector3, high: Transform3D, high_fov: float, near: float) -> void:
	var t := smoothstep(0.0, BEHIND, travel)
	var a := smoothstep(0.0, HANDOFF, travel)
	var b := smoothstep(HANDOFF, BEHIND, travel)
	var top := cam.global_transform
	var angles := top.basis.get_euler()
	var end := high.basis.get_euler()
	# A moving endpoint can cross the opposite heading. Unwrap against the
	# last arc so the camera does not change sides halfway through a turn.
	var delta := angle_difference(angles.y, end.y)
	_arc = delta if _arc == INF else _arc + angle_difference(_arc, delta)
	var axes := Basis.from_euler(Vector3(lerpf(angles.x, end.x, t), angles.y + _arc * t, 0.0))
	var aim := car + Vector3.UP
	var offset := high.basis.inverse() * (high.origin - aim)
	var distance := maxf(CAMERA_DISTANCE, cam.size * 1.6)
	var height := lerpf(cam.size, minf(cam.size, 16.0), a)
	var centre := (top.origin - top.basis.z * distance).lerp(aim, a) + axes.y * offset.y * t
	if travel < HANDOFF:
		cam.size = height
		# The lens takes over close to the car, in front of every house this far camera looks past. They went in one frame:
		# the near plane comes down with the flight, so the same houses have left the picture before the change.
		cam.near = maxf(1.0, distance - distance * pow(HANDOFF_CLEAR / distance, travel / HANDOFF))
		cam.global_transform = Transform3D(axes, centre + axes.z * distance)
		return
	var depth := lerpf(21.0, offset.z, b)
	var span := lerpf(height, 2.0 * offset.z * tan(deg_to_rad(high_fov) * 0.5), b)
	cam.fov = rad_to_deg(2.0 * atan(span / (2.0 * depth)))
	cam.near = lerpf(near + 2.0, near, b)
	cam.global_transform = Transform3D(axes, centre + axes.z * depth)


## Reach the space behind the tail before descending. At eye height the
## lens goes straight through the rear glass and hands the picture to the cabin.
## Both directions sample the same path in the moving body's own space.
func enter(cam: Camera3D, high: Transform3D, seat: Transform3D, body: Transform3D,
		eye: Vector3, entry: Vector3, fov: float, near: float) -> bool:
	var t := inverse_lerp(BEHIND, INSIDE, travel)
	var local := body.affine_inverse()
	var start := local * high.origin
	var rear := Vector3(eye.x, maxf(start.y, entry.x + ENTRY_CLEAR), entry.y + ENTRY_CLEAR)
	var low := Vector3(rear.x, eye.y, rear.z)
	var at := start.lerp(low, smoothstep(0.0, ENTRY_DESCENT, t))
	if start.z < rear.z:
		at = start.lerp(rear, smoothstep(0.0, ENTRY_ALIGN, t))
		at = at.lerp(low, smoothstep(ENTRY_ALIGN, ENTRY_DESCENT, t))
	# Settle the final centimetres into the eye after crossing the glass.
	var slide := smoothstep(ENTRY_DESCENT, 1.0, t)
	at = at.lerp(eye, 1.0 - (1.0 - slide) ** ENTRY_REACH_EASE)
	var inside := at.z <= entry.z and t >= ENTRY_DESCENT
	var blend := 1.0 - smoothstep(eye.z, entry.z, at.z) if inside else 0.0
	if inside:
		# The pane fills the picture at the swap, so go on from close behind the seat. A cabin has no floor and
		# no rear seats: drawn from the glass it hung in the street for three frames.
		at.z = eye.z + (at.z - eye.z) * minf(ENTRY_SEAT / maxf(entry.z - eye.z, ENTRY_SEAT), 1.0)
		at += (local * seat.origin - eye) * blend
	var ease := smoothstep(0.0, 1.0, t)
	# Between two physics ticks a car thrown off a wall has a basis that is not quite a rotation: slerp gives up on it.
	cam.global_transform = Transform3D(high.basis.orthonormalized().slerp(seat.basis.orthonormalized(), ease), body * at)
	cam.fov = lerpf(50.0, fov, smoothstep(0.0, ENTRY_DESCENT, t))
	cam.near = lerpf(near, ENTRY_NEAR, smoothstep(0.0, ENTRY_ALIGN, t))
	return inside


## Keep the driver's overhead heading separate from the lens, including Fixed and race loans.
func drive_yaw(yaw: float, target: float, heading: float, speed: float, follow: bool,
		controls: Object, classic: bool, dt: float) -> Vector2:
	if not follow:
		stop_turning()
		return Vector2(lerpf(yaw, target, 1.0 - exp(-8.0 * dt)), target)
	yaw = follow_yaw(yaw, heading, speed, controls.camera_waits(), controls.held, controls.since_release,
			FULL_SPEED if classic else FULL_SPEED_POINT, dt, TURN_GAIN if classic else RETURN_GAIN, false)
	return Vector2(yaw, yaw)


static func camera_choice(step: int) -> int:
	return CAMERA_CHOICES[step] if step >= 0 and step < CAMERA_CHOICES.size() else VIEW_NORMAL


## Obraz's lit camera choice, or -1 for a DEV view or test angle.
static func camera_row(view: int, pitch: float) -> int:
	if view == VIEW_NORMAL and not is_equal_approx(pitch, DEFAULT_PITCH):
		return -1
	return CAMERA_CHOICES.find(view)


static func valid_view(view: Variant) -> int:
	return view if view is int and view >= VIEW_NORMAL and view <= VIEW_HIGH else VIEW_NORMAL


## The view's next height: `size` towards `base` (the zoom: at ZOOM_OUT_RATE both ways) plus
## `extra` (the speed zoom, in metres: out at ZOOM_OUT_RATE, in at ZOOM_IN_RATE).
## The player asked for the car's zoom `steps` away from `size` (`_zoom_view`): the size it is now. A press
## that found no closer step left is said too, for play_stats.gd (F 2026-12-23: do players want closer still?).
signal zoomed(from: float, to: float, steps: int)


func ask_zoom(size: float, steps: int) -> float:
	var to := view_step(size, steps)
	zoomed.emit(size, to, steps)
	return to


## The follow-camera loop: the zoom step `steps` away from `size` (+1 wider, -1 closer), from the
## VIEWS step nearest to `size`; it stays at either end.
static func view_step(size: float, steps: int) -> float:
	var k := 0
	for i in VIEWS.size():
		if absf(VIEWS[i] - size) < absf(VIEWS[k] - size):
			k = i
	return VIEWS[clampi(k + steps, 0, VIEWS.size() - 1)]


func zoom_step(size: float, base: float, extra: float, dt: float) -> float:
	if _base < 0.0:
		_base = size
		_extra = 0.0
	_base = lerpf(_base, base, 1.0 - exp(-ZOOM_OUT_RATE * dt))
	_extra = lerpf(_extra, extra, 1.0 - exp(-(ZOOM_OUT_RATE if extra > _extra else ZOOM_IN_RATE) * dt))
	return _base + _extra


## The free camera (--cam=X,Y,Z, a test and screenshot flag, hidden from players): the point it
## looks at, from "X,Z" or "X,Y,Z" (Y in metres; left out it is the ground under X,Z, which main.gd
## looks up). [] when the text is not numbers. Returns [x, y, z], y NAN for "ground".
static func parse_free(text: String) -> Array:
	var p := text.split(",")
	if p.size() < 2 or p.size() > 3:
		return []
	for s in p:
		if not s.strip_edges().is_valid_float():
			return []
	return _free_xyz(p)


## Several free cameras for one run (--cams=, shots.sh's turntables: a run costs ~40 s, a shot
## ~1 s more): "NAME:X,Y,Z,YAW,PITCH,SIZE" joined with "+", Y empty for the ground, YAW, PITCH and
## SIZE optional (the run's own --yaw, --pitch and --size when left out). Returns a list of
## {name, at (Vector3, y NAN for the ground), yaw, pitch, size (NAN when left out)}, [] when any
## camera is not in that form.
static func parse_cams(text: String) -> Array:
	var out: Array = []
	for item in text.split("+", false):
		var ns := item.split(":")
		if ns.size() != 2 or ns[0].strip_edges() == "" or not ns[0].is_valid_filename():
			return []
		var f := ns[1].split(",")
		if f.size() < 3 or f.size() > 6:
			return []
		for i in f.size():
			if not (f[i].strip_edges().is_valid_float() or (i == 1 and f[i].strip_edges() == "")):
				return []
		out.append({"name": ns[0], "at": Vector3(float(f[0]), float(f[1]) if f[1].strip_edges() != "" else NAN, float(f[2])),
				"yaw": float(f[3]) if f.size() > 3 else NAN, "pitch": float(f[4]) if f.size() > 4 else NAN,
				"size": float(f[5]) if f.size() > 5 else NAN})
	return out


static func _free_xyz(p: PackedStringArray) -> Array:
	# "X,Z" is the ground point; "X,Y,Z" has the height in the middle, like a world position.
	if p.size() == 2:
		return [float(p[0]), NAN, float(p[1])]
	return [float(p[0]), float(p[1]), float(p[2])]


## The free camera's view: looking at `focus` with the orbit's yaw and pitch (degrees, as
## main.gd's cam_yaw and camera_pitch), as far back as the follow camera sits for a view `size` m tall.
static func free_view(focus: Vector3, yaw: float, pitch: float, size: float, distance_min: float) -> Transform3D:
	var basis := Basis.from_euler(Vector3(deg_to_rad(pitch), deg_to_rad(yaw), 0.0))
	return Transform3D(basis, focus + basis.z * maxf(distance_min, size * 1.6))


## The see-through gate: whether a roof stands between the camera and any of `points` (the
## vehicle's middle and ends). `roofs` answers `roof_height(x, z)` (map_builder.gd: the top of the
## buildings in a 4 m cell, NO_ROOF where none); `back` is the unit vector from the scene to the
## orthographic camera (its basis.z), the same for every point.
static func covered(roofs: Object, points: Array[Vector3], back: Vector3) -> bool:
	if back.y <= 0.01:
		return false
	for p in points:
		var t := GATE_NEAR
		var q := p + back * t
		while q.y < GATE_TOP:
			if float(roofs.roof_height(q.x, q.z)) >= q.y:
				return true
			t += GATE_STEP
			q = p + back * t
	return false


## Whether a tree crown stands between the camera and any of `points` (`back`: towards the camera):
## the walk of `covered` on the map's crown grid (map_builder.gd `crown_covers`), from CROWN_NEAR m.
## A map without the grid (the checks' fakes before 19 Dec) has no crowns.
static func crowned(roofs: Object, points: Array[Vector3], back: Vector3) -> bool:
	if back.y <= 0.01 or not roofs.has_method(&"crown_covers"):
		return false
	for p in points:
		var t := CROWN_NEAR
		var q := p + back * t
		while q.y < CROWN_CEIL:
			if roofs.crown_covers(q.x, q.y, q.z):
				return true
			t += GATE_STEP
			q = p + back * t
	return false


## Whether the driver sees the ground point `at` now: nothing hides it, or it is a roof that does and the
## see-through window round the vehicle (`pos`, with the forward peek) reaches it. The window here is
## ghost.gdshaderinc's `ghost_region` with a plain rim; `scale` is the setting's (settings.gd ghost_scale).
## A tree crown's own hole is a car wide, so a crown over the point hides it. The frame's edge is the
## caller's test; `basis` and `size` are the camera's. A pavement scene waits for it (pavement_scenes.gd): on a side street most of the way ahead
## is behind the roofs. Behind the car or inside it (a perspective lens, eye_view.gd) the way to the eye is walked
## instead, there is no window, and a point asked from itself (`pos` = `at`: "could anybody see it?") is seen.
func shows(roofs: Object, cam: Camera3D, pos: Vector3, at: Vector3, scale: float) -> bool:
	if travelling():
		return false  # Delay pavement placement and scene sightings until the picture settles.
	if cam.projection == Camera3D.PROJECTION_PERSPECTIVE:
		return pos == at or not screened(roofs, at + Vector3.UP, cam.global_position, true)
	var basis := cam.global_transform.basis
	var size := cam.size
	var points: Array[Vector3] = [at + Vector3.UP]
	if crowned(roofs, points, basis.z):
		return false
	return not covered(roofs, points, basis.z) or in_window(basis, size, pos, pos + peek_off, points[0], scale)


## Whether a house (or, with `leaves`, a tree crown) stands between `at` and a street-level camera at `eye`. The
## crowns nearest to the camera don't count: the view clears them.
static func screened(roofs: Object, at: Vector3, eye: Vector3, leaves := false) -> bool:
	var way := eye - at
	var far := way.length()
	if far <= GATE_NEAR:
		return false
	way /= far
	var crowns := leaves and roofs.has_method(&"crown_covers")
	var t := GATE_NEAR
	while t < far:
		var q := at + way * t
		if float(roofs.roof_height(q.x, q.z)) >= q.y:
			return true
		if crowns and far - t > EYE_CLEARS and roofs.crown_covers(q.x, q.y, q.z):
			return true
		t += GATE_STEP
	return false


## Whether `at` lies in the see-through window's ellipse, swept from the vehicle to the peek's point.
static func in_window(basis: Basis, size: float, pos: Vector3, peek: Vector3, at: Vector3, scale: float) -> bool:
	var r := clampf(size * WINDOW_SHARE, WINDOW_MIN, WINDOW_MAX) * scale
	if r <= 0.0:
		return false
	var a := _on_screen(basis, at - pos - Vector3.UP)
	var seg := _on_screen(basis, peek - pos)
	var u := clampf(a.dot(seg) / maxf(seg.length_squared(), 0.01), 0.0, 1.0)
	var d := (a - seg * u) / r - Vector2(0.0, WINDOW_LIFT)
	return Vector2(d.x * 0.78, d.y / WINDOW_UP if d.y > 0.0 else d.y).length() < WINDOW_RIM


static func _on_screen(basis: Basis, v: Vector3) -> Vector2:
	return Vector2(v.dot(basis.x), v.dot(basis.y))


## The see-through gate's next opening (0 shut .. 1 open) and the time since the vehicle was last
## covered, from this frame's answer (`covered`) and `dt`: [open, since].
static func gate_step(open: float, since: float, is_covered: bool, dt: float) -> Array:
	since = 0.0 if is_covered else since + dt
	if since <= GATE_HOLD:
		open = minf(1.0, open + dt / GATE_OPEN)
	else:
		open = maxf(0.0, open - dt / GATE_CLOSE)
	return [open, since]


## The see-through gate's state (main.gd asks it each frame): how open the window is, 0 shut ..
## 1 open, the time since the vehicle was last covered, the walk's clock and its last answer.
var gate_open := 0.0
var gate_since := GATE_HOLD + 1.0
var gate_clock := 0.0
var gate_covered := false
var gate_hits: Array[bool] = [false, false, false, false]
var gate_next := 0
## The crowns' share of the gate (`crowned`, F 2026-12-19): eased like the roofs', from the vehicle's
## three points (the peek's street ahead under trees isn't hidden by more than leaves).
var crown_open := 0.0
var crown_since := GATE_HOLD + 1.0
var crown_hits: Array[bool] = [false, false, false]
## The forward peek's offset from the vehicle (map metres, on the ground), eased (`peek_step`).
var peek_off := Vector3.ZERO


## The forward peek's target offset for a vehicle moving at `vel`: PEEK_TIME s of travel on the
## ground, PEEK_MIN..PEEK_MAX m, nothing when slow or flying.
static func peek_target(vel: Vector3, flying: bool) -> Vector3:
	var flat := Vector3(vel.x, 0.0, vel.z)
	var speed := flat.length()
	if flying or speed < PEEK_SPEED:
		return Vector3.ZERO
	return flat / speed * clampf(speed * PEEK_TIME, PEEK_MIN, PEEK_MAX)


## Eases the forward peek towards `vel`'s target and returns the point the window reaches to.
func peek_point(pos: Vector3, vel: Vector3, flying: bool, dt: float) -> Vector3:
	peek_off = peek_off.lerp(peek_target(vel, flying), 1.0 - exp(-PEEK_EASE * dt))
	return pos + peek_off


## Start roof and crown sampling at the current position when the view returns from street level.
func reset_ghost() -> void:
	gate_open = 0.0
	crown_open = 0.0
	gate_since = GATE_HOLD + 1.0
	crown_since = GATE_HOLD + 1.0
	gate_clock = 0.0
	gate_next = 0
	gate_covered = false
	gate_hits.fill(false)
	crown_hits.fill(false)
	peek_off = Vector3.ZERO


var ghost_suspended := false
var ghost_px := Vector4.ZERO
var _neon_mats: Array[ShaderMaterial] = []
var _neon_found := false

## The ghosted footprint gets back more sunlight the higher the sun is.
const GHOST_SUN_LOW := 15.0
const GHOST_SUN_HIGH := 40.0
const GHOST_SUN_SCALE := 1.9


## Shut the overhead hole once when a street lens or Fotka takes the picture.
func clear_ghost(map: Node3D, post: ShaderMaterial) -> void:
	if map == null or map.get("fade_materials") == null:
		return  # checks run on stand-in maps with no ghost materials
	if ghost_suspended:
		return
	ghost_suspended = true
	ghost_px = Vector4.ZERO
	var walls := _ghost_walls(map)
	for m: ShaderMaterial in walls + map.fade_materials:
		m.set_shader_parameter("fade_radius", 0.0)
	for m: ShaderMaterial in _ghost_materials(map, post, walls):
		m.set_shader_parameter("occlusion_radius", 0.0)


## Apply the overhead hole and ghost from the same focus. `scale` is zero when the view disables them.
func draw_ghost(map: Node3D, cam: Camera3D, sun: DirectionalLight3D, post: ShaderMaterial, seen: Vector3,
		vel: Vector3, flying: bool, deck: bool, scale: float, debug: int, dt: float) -> void:
	if ghost_suspended:
		reset_ghost()
		ghost_suspended = false
		if switching and not flying and not cut:
			_open_at_once(map, cam.global_basis, seen)
	var lift := Vector3(0.0, 3.5 if flying else 1.0, 0.0)
	var car_view := cam.to_local(seen + lift)
	var peek := peek_point(seen, Vector3.ZERO if flying else vel, flying, dt)
	var basis := cam.global_basis
	var gate := ghost_gate(map, basis, seen, flying, debug > 0, dt, deck, peek)
	var hole_size := clampf(cam.size * 0.11, minf(7.0, cam.size * 0.2), 20.0) * (0.55 if flying else 1.0)
	var hole := hole_size * gate if scale > 0.0 else 0.0
	var leaf_hole := hole_size * crown_shown() if scale > 0.0 else 0.0
	var walls := _ghost_walls(map)
	for m: ShaderMaterial in walls:
		m.set_shader_parameter("fade_radius", hole)
	for m: ShaderMaterial in map.fade_materials:
		m.set_shader_parameter("car_view", car_view)
		m.set_shader_parameter("fade_radius", (leaf_hole if m == map.leaf_material else hole) * 0.8)
	var ahead := Vector2(-basis.z.x, -basis.z.z).normalized()
	var occ := Vector4(seen.x, seen.z, ahead.x, ahead.y)
	var pv := cam.to_local(peek + lift)
	var peek_view := Vector4(pv.x, pv.y, peek.x, peek.z)
	var ghost_r := window(cam.size) * (0.6 if flying else 1.0) * scale * gate
	for m: ShaderMaterial in _ghost_materials(map, post, walls):
		m.set_shader_parameter("car_view", car_view)
		m.set_shader_parameter("occluder", occ)
		m.set_shader_parameter("peek_view", peek_view)
		m.set_shader_parameter("occlusion_radius", ghost_r)
	var to_sun := sun.global_basis.z
	var elevation := rad_to_deg(asin(clampf(to_sun.y, -1.0, 1.0)))
	var give := sun.shadow_opacity * smoothstep(GHOST_SUN_LOW, GHOST_SUN_HIGH, elevation) if sun.visible and sun.shadow_enabled else 0.0
	var lc := sun.light_color.srgb_to_linear()
	map.flat_material.set_shader_parameter("ghost_sun", Vector3(lc.r, lc.g, lc.b) * sun.light_energy * give * GHOST_SUN_SCALE)
	map.flat_material.set_shader_parameter("ghost_sun_dir", to_sun)
	map.flat_material.set_shader_parameter("ghost_car_y", -10000.0 if flying else seen.y)
	if debug > 0:
		map.building_material.set_shader_parameter("ghost_debug", debug)
		var ppm := cam.get_viewport().get_visible_rect().size.y / cam.size
		var c := cam.unproject_position(seen + lift)
		ghost_px = Vector4(c.x, c.y - 0.2 * ghost_r * ppm, ghost_r / 0.78 * ppm, ghost_r * ppm)


## A flight back up meets houses between the far camera and the car from its first frame: open the window already full
## where one stands there. Eased in, it left the car behind a wall for three frames.
func _open_at_once(roofs: Object, basis: Basis, pos: Vector3) -> void:
	var middle: Array[Vector3] = [pos + Vector3.UP]
	gate_hits[0] = covered(roofs, middle, basis.z)
	crown_hits[0] = crowned(roofs, middle, basis.z)
	gate_covered = gate_hits[0]
	gate_open = 1.0 if gate_covered else 0.0
	crown_open = 1.0 if crown_hits[0] else 0.0


## The panels painted on a wall use the same hole as the wall underneath them.
func _ghost_walls(map: Node3D) -> Array[ShaderMaterial]:
	var walls: Array[ShaderMaterial] = [map.building_material]
	if map.marks_material != null:
		walls.append(map.marks_material)
	return walls


func _ghost_materials(map: Node3D, post: ShaderMaterial, walls: Array[ShaderMaterial]) -> Array:
	if not _neon_found:
		_neon_found = true
		add_ghost_neon(map)
	return walls + [map.flat_material, post] + _neon_mats + map.ghost_extras()


## Give the sector's neon and Sawa panes the same cutaway as the wall when their nodes arrive.
func add_ghost_neon(root: Node3D) -> void:
	var glazing := root.get_node_or_null("SawaGlazing") as MeshInstance3D
	if glazing != null:
		if glazing.material_override == null and glazing.has_meta(&"sawa_material"):
			glazing.material_override = load(str(glazing.get_meta(&"sawa_material"))) as ShaderMaterial
		_register_ghost_material(glazing.material_override as ShaderMaterial)
	var holder := root.get_node_or_null("Neon")
	if holder == null:
		return
	for child in holder.get_children():
		var geometry := child as GeometryInstance3D
		if geometry != null:
			_register_ghost_material(geometry.material_override as ShaderMaterial)


## Runtime and prebuilt sectors share the file-backed material for each of these surfaces.
func _register_ghost_material(m: ShaderMaterial) -> void:
	if m != null and not _neon_mats.has(m):
		_neon_mats.append(m)
		if ghost_suspended:
			m.set_shader_parameter("occlusion_radius", 0.0)


## The see-through gate for this frame: walks the roof grid every GATE_EVERY s from the vehicle's
## middle, its two ends on screen (`basis`: the camera's) and the forward peek's point (`peek`, the
## vehicle's own position when there is none), eases the opening between the walks and returns the
## share (0..1) the see-through hole and the ghost take. `deck` (main.gd `_deck_hid`, map_builder.gd
## `deck_hides`): a bridge or viaduct deck hides the vehicle, which the roof grid doesn't hold (the
## gate of 3 Dec kept the window shut under Trasa Łazienkowska, so the deck ghost of 7 Nov never
## opened). `always` (--ghost-debug) keeps it open, as before the gate.
func ghost_gate(roofs: Object, basis: Basis, pos: Vector3, flying: bool, always: bool, dt: float, deck := false, peek := Vector3.INF) -> float:
	if always:
		gate_open = 1.0
		crown_open = 1.0
		return 1.0
	gate_clock -= dt
	if gate_clock <= 0.0:
		gate_clock = GATE_EVERY / float(gate_hits.size())
		if gate_next == 3:
			# the forward peek: nothing to walk when the vehicle stands, flies or has none
			var far := peek != Vector3.INF and Vector2(peek.x - pos.x, peek.z - pos.z).length() > 1.0
			gate_hits[3] = far and covered(roofs, [peek + Vector3(0.0, 1.0, 0.0)] as Array[Vector3], basis.z)
		else:
			var right := Vector3(basis.x.x, 0.0, basis.x.z).normalized() * (1.2 if flying else 1.8)
			var low := pos + Vector3(0.0, 3.0 if flying else 0.6, 0.0)
			var point: Vector3 = [pos + Vector3(0.0, 3.5 if flying else 1.0, 0.0), low + right, low - right][gate_next]
			gate_hits[gate_next] = covered(roofs, [point] as Array[Vector3], basis.z)
			crown_hits[gate_next] = crowned(roofs, [point] as Array[Vector3], basis.z)
		gate_next = (gate_next + 1) % gate_hits.size()
		gate_covered = gate_hits.has(true)
	var step := gate_step(gate_open, gate_since, gate_covered or deck, dt)
	gate_open = step[0]
	gate_since = step[1]
	var leaves := gate_step(crown_open, crown_since, crown_hits.has(true), dt)
	crown_open = leaves[0]
	crown_since = leaves[1]
	return gate_shown()


## The tree crowns' see-through hole for this frame (0 shut .. 1 open): open where a crown hides the
## vehicle (`crowned`) or wherever the buildings' window is (a car behind a block and its trees).
## main.gd gives it to the leaves (map_builder.gd `fade_materials`) after `ghost_gate`.
func crown_shown() -> float:
	return maxf(gate_shown(), smoothstep(0.0, 1.0, crown_open))


## The see-through gate's opening, eased (0 shut .. 1 open).
func gate_shown() -> float:
	return smoothstep(0.0, 1.0, gate_open)

