extends SceneTree
## The rising chase (follow_camera.gd VIEW_RISING, camera rework F 2026-12-05): players said the 30°
## view made driving hard because what is ahead comes too late, and the top-down view lost where the
## car points (0 of 7 players who tried it kept it). The rising chase sits at 30° at a crawl and
## rises to 50° with speed, the view widening by the sight rule so ~2.8 s of road shows ahead.
## Cases: the angle's curve, the sight rule at speed, the rate limits (no snap), a dab of the brake
## not dropping the view, the cap, classic's small pull-back at high speed (F 2026-12-27, `_pull_back`), the Obraz row's mapping, only
## the player's own choice turning the rising chase on (F 2026-12-22), and main.gd's wiring.
##   godot --headless --path game --script res://tools/check_camera.gd

const Fakes := preload("res://tools/fakes.gd")
const ViewGraphics := preload("res://scripts/view_graphics.gd")
const FollowCamera := preload("res://scripts/follow_camera.gd")
const Settings := preload("res://scripts/settings.gd")
const Main := preload("res://scripts/main.gd")
const SectorStreamer := preload("res://scripts/sector_streamer.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const Hud := preload("res://scripts/hud.gd")
const EyeView := preload("res://scripts/eye_view.gd")
const GpuQuirks := preload("res://scripts/gpu_quirks.gd")
const Car := preload("res://scripts/car.gd")
const Models := preload("res://scripts/models.gd")
const Tiers := preload("res://scripts/tiers.gd")
const BusTour := preload("res://scripts/bus_tour.gd")


## Hold the worker so the asynchronous request spans two jump-window frames.
class WaitingStream extends SectorStreamer:
	var delay := false

	func prepare_switch(planes: Array[Plane]) -> bool:
		return super.prepare_switch(planes) and not delay

	func _poll_worker(_focus: Vector3) -> bool:
		return true


class LookGame extends Main:
	func _ready() -> void:
		pass

	func _settings_state() -> Dictionary:
		return {}


## The map's decks: one everywhere, its top at `top`.
class Decks extends Fakes.FlatMap:
	var top: float
	var tunnel_z := -INF  ## a tunnel under everything north of it
	var building_material := ShaderMaterial.new()
	var leaf_material: ShaderMaterial
	var cut_materials: Array[ShaderMaterial] = []
	var fade_materials: Array[ShaderMaterial] = []
	var marks_material: ShaderMaterial
	func _init(at: float) -> void:
		top = at
	func _decks_at(_x: float, _z: float, _feet = null, _skip_rail := false) -> PackedFloat32Array:
		return PackedFloat32Array([top])
	func in_tunnel(_x: float, z: float, _y: float) -> bool:
		return z < tunnel_z
	func ghost_extras() -> Array:
		return []


class MissionPicture extends "res://scripts/activity.gd":
	var offset := Vector3.ZERO
	var zoom := 1.0
	var yaw := INF
	var pitch := 0.0
	func close_shot(focus: Vector3) -> Vector4:
		var at := focus + offset
		return Vector4(at.x, at.y, at.z, zoom)
	func turn_view(heading: float, _from_above := false) -> float:
		return yaw if yaw != INF else heading
	func tilt() -> Vector3:
		return Vector3(pitch, 1.0, 1.0) if pitch > 0.0 else Vector3.ZERO


## The map's paints, as far as the view from behind changes them.
class Paints extends RefCounted:
	var building_material := ShaderMaterial.new()
	var flat_material := ShaderMaterial.new()
	var leaf_material: ShaderMaterial
	var cut_materials: Array[ShaderMaterial] = []
	var fade_materials: Array[ShaderMaterial] = []


## Decks with their top at `at`, freed together with `world`.
func _decks(world: Node, at: float) -> Decks:
	var decks := Decks.new(at)
	world.add_child(decks)
	return decks


var _problems := 0


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_problems += 1
		print("check_camera: FAIL · %s" % what)


## Drives `cam` at `kmh` for `secs` (60 steps a second) with a 65 m view and a 30 m/s top; the last zoom.
func _drive(cam: FollowCamera, kmh: float, secs: float, top_down := false) -> float:
	var zoom := 0.0
	for i in roundi(secs * 60.0):
		zoom = cam.speed_zoom(65.0, kmh / 3.6, 30.0, top_down, 1.0 / 60.0)
	return zoom


func _init() -> void:
	# The angle: 30° at a crawl, 50° flat out, never falling as the speed grows.
	_expect(is_equal_approx(FollowCamera.rise_target(0.0), FollowCamera.RISE_LOW), "30 degrees at a standstill")
	_expect(is_equal_approx(FollowCamera.rise_target(30.0), FollowCamera.RISE_LOW), "30 degrees in town traffic (30 km/h)")
	_expect(is_equal_approx(FollowCamera.rise_target(100.0), FollowCamera.RISE_HIGH), "50 degrees at 100 km/h")
	var last := 0.0
	for k in range(0, 160, 5):
		var a := FollowCamera.rise_target(float(k))
		_expect(a >= last - 0.001, "the angle never drops as the speed grows (%d km/h)" % k)
		last = a

	# The mode: only the top-down is north-up; the rising chase reports its own pitch.
	var cam := FollowCamera.new()
	_expect(cam.set_mode(FollowCamera.VIEW_TOP_DOWN), "VIEW_TOP_DOWN is main.gd's top_down")
	_expect(not cam.set_mode(FollowCamera.VIEW_RISING), "the rising chase is not top_down")
	_expect(is_equal_approx(cam.pitch_now(-30.0), -FollowCamera.RISE_LOW), "the rising chase starts at 30 degrees")
	cam.turn_towards(0.0, 90.0, FollowCamera.TURN_GAIN, 1.0, 1.0 / 30.0)
	cam.set_mode(FollowCamera.VIEW_NORMAL)
	_expect(is_equal_approx(cam.pitch_now(-40.0), -40.0), "classic keeps the player's angle")
	var stopped_yaw := cam.follow_yaw(45.0, 90.0, 0.0, false, false, 0.0, FollowCamera.FULL_SPEED, 1.0 / 30.0)
	_expect(is_equal_approx(stopped_yaw, 45.0), "switching to classic at a stop releases the old mode's turn")

	# The boats and the benches (`widens`) keep the old zoom: a quarter of the view at top speed, the
	# share of it below. The plain drive's own small one is `_pull_back`.
	cam.set_mode(FollowCamera.VIEW_NORMAL)
	cam.widens = true
	_expect(is_equal_approx(_drive(cam, 108.0, 0.1), 65.0 * FollowCamera.SPEED_ZOOM), "classic: +25 % at top speed")
	_expect(is_equal_approx(_drive(cam, 54.0, 0.1), 65.0 * FollowCamera.SPEED_ZOOM * 0.5), "classic: +12.5 % at half speed")
	_expect(is_equal_approx(_drive(cam, 108.0, 0.1, true), 65.0 * FollowCamera.TOP_DOWN_ZOOM), "top-down: +50 % at top speed")
	_expect(is_equal_approx(cam.widest(65.0, false), 65.0 * (1.0 + FollowCamera.SPEED_ZOOM)), "classic's widest view for the shadow")

	cam.widens = false

	# The rising chase at speed: steep, wide, ~2.8 s of road ahead, within the cap.
	cam.set_mode(FollowCamera.VIEW_RISING)
	var z := _drive(cam, 100.0, 6.0)
	_expect(absf(cam.rise - FollowCamera.RISE_HIGH) < 0.5, "50 degrees after 6 s at 100 km/h (%.1f)" % cam.rise)
	var size := 65.0 + z
	var ahead := size * FollowCamera.SIGHT_SHARE / sin(deg_to_rad(cam.rise))
	_expect(ahead >= 100.0 / 3.6 * 2.7, "about 2.8 s of road ahead at 100 km/h (%.0f m)" % ahead)
	_expect(z <= 65.0 * FollowCamera.SIGHT_CAP + 0.001, "the speed zoom stays within the cap (%.0f m)" % z)
	_expect(z > 65.0 * FollowCamera.SPEED_ZOOM, "wider than classic at speed (%.0f m)" % z)
	_expect(is_equal_approx(_drive(cam, 250.0, 0.1), 65.0 * FollowCamera.SIGHT_CAP_FAST), "capped at +120 % however fast (nitro)")
	_expect(_drive(cam, 108.0, 6.0) <= 65.0 * FollowCamera.SIGHT_CAP + 0.001, "the stock car's top speed keeps the small cap")
	_expect(is_equal_approx(cam.widest(65.0, false), 65.0 * (1.0 + FollowCamera.SIGHT_CAP_FAST)), "the shadow's widest view knows the cap")
	# Build 20 (B20-13; F 2026-12-10 chose the small zoom-out): a close start widens by SIGHT_CAP at
	# most, and still shows more road flat out than standing still.
	# (The steps under SHARED_LEAST are a big car's, chosen knowingly: they show less road.)
	for start: float in [FollowCamera.SHARED_LEAST, FollowCamera.OLD_START_VIEW]:
		cam.set_mode(FollowCamera.VIEW_RISING)
		var zs := 0.0
		for i in 600:
			zs = cam.speed_zoom(start, 108.0 / 3.6, 30.0, false, 1.0 / 60.0)
		var seen := (start + zs) * FollowCamera.SIGHT_SHARE / sin(deg_to_rad(cam.rise)) / (108.0 / 3.6)
		_expect(seen >= 1.4, "a %.0f m start shows %.2f s of road at 108 km/h (want 1.4)" % [start, seen])
		_expect(start + zs <= start * (1.0 + FollowCamera.SIGHT_CAP) + 0.001, "a %.0f m start widens to %.0f m at most" % [start, start + zs])
		_expect(is_equal_approx(cam.widest(start, false), start * (1.0 + FollowCamera.SIGHT_CAP_FAST)), "the shadow knows a %.0f m start's widest" % start)
	_expect(FollowCamera.VIEWS.has(FollowCamera.START_VIEW) and FollowCamera.VIEWS[0] <= FollowCamera.START_VIEW * 0.6,
			"the closest step shows the car clearly bigger than the start view")
	for v in FollowCamera.VIEWS:
		_expect(FollowCamera.window(v) <= v * FollowCamera.WINDOW_MOST + 0.001, "the see-through window stays a window at %.0f m (%.0f m)" % [v, FollowCamera.window(v)])
	_expect(is_equal_approx(FollowCamera.window(35.0), FollowCamera.WINDOW_MIN), "the window is as it was from 35 m up")
	_expect(FollowCamera.VIEWS[-1] <= FollowCamera.DEFAULT_SIZE, "no zoom wider than the bench's 80 m view")
	# The helicopter flies its own angle (Astra B-11): the same in the air after a standstill and after
	# a fast straight.
	for kmh: float in [0.0, 108.0]:
		cam.set_mode(FollowCamera.VIEW_RISING)
		_drive(cam, kmh, 6.0)
		for i in 360:
			cam.fly_step(1.0 / 60.0)
		_expect(is_equal_approx(cam.rise, FollowCamera.RISE_FLY), "after %.0f km/h the flight's angle is %.1f (want %.0f)" % [kmh, cam.rise, FollowCamera.RISE_FLY])
	# Slow: the player's own zoom, no extra.
	cam.set_mode(FollowCamera.VIEW_RISING)
	_expect(_drive(cam, 30.0, 3.0) == 0.0, "no speed zoom in town traffic")

	# No snap: the angle moves at most RISE_RATE up and SETTLE_RATE down a second.
	cam.set_mode(FollowCamera.VIEW_RISING)
	var before := cam.rise
	_drive(cam, 120.0, 1.0)
	_expect(cam.rise - before <= FollowCamera.RISE_RATE + 0.01, "rises at most 7 degrees a second (%.1f)" % (cam.rise - before))
	_drive(cam, 120.0, 5.0)
	before = cam.rise
	_drive(cam, 0.0, 1.0)
	_expect(before - cam.rise <= FollowCamera.SETTLE_RATE + 0.01, "settles at most 4 degrees a second (%.1f)" % (before - cam.rise))
	# A dab of the brake (1 s at 40 km/h) doesn't drop the view much; a stop brings it home.
	_drive(cam, 100.0, 6.0)
	_drive(cam, 40.0, 1.0)
	_expect(cam.rise > FollowCamera.RISE_HIGH - 3.0, "a dab of the brake keeps the view up (%.1f)" % cam.rise)
	_drive(cam, 0.0, 10.0)
	_expect(absf(cam.rise - FollowCamera.RISE_LOW) < 0.1, "a stop settles back to 30 degrees (%.1f)" % cam.rise)

	# DEV's top that follows: steep, turns with the car (not top_down), sighted.
	_expect(not cam.set_mode(FollowCamera.VIEW_TOP_FOLLOW), "the top that follows is not the north-up top")
	_expect(is_equal_approx(cam.pitch_now(-30.0), -FollowCamera.TOP_FOLLOW_PITCH), "the top that follows looks at 72 degrees")

	var choices := [FollowCamera.VIEW_NORMAL, FollowCamera.VIEW_RISING, FollowCamera.VIEW_HIGH, FollowCamera.VIEW_CABIN]
	for i in choices.size():
		_expect(FollowCamera.camera_choice(i) == choices[i] and FollowCamera.camera_row(choices[i], 30.0) == i,
				"Camera choice %d maps both ways to view %d" % [i, choices[i]])
	_expect(FollowCamera.test_angle(FollowCamera.TEST_PITCHES.size()) < 0.0, "DEV's step past the last angle is still top-down")
	_expect(FollowCamera.camera_row(FollowCamera.VIEW_NORMAL, 45.0) == -1, "a DEV test angle lights none")
	_expect(FollowCamera.camera_row(FollowCamera.VIEW_TOP_DOWN, 30.0) == -1, "the top-down lights none")
	_expect(FollowCamera.camera_row(FollowCamera.VIEW_CHASE, 30.0) == -1, "the low chase stays in DEV")

	_shadow_coverage()
	_saves()
	_wiring()
	_lead_trial()
	_classic_sight()
	_pull_back()
	_finish.call_deferred(size)


func _shadow_coverage() -> void:
	var cam := FollowCamera.new()
	cam.set_mode(FollowCamera.VIEW_RISING)
	var distance := FollowCamera.CAMERA_DISTANCE
	var margin := Main.FAR_MARGIN
	for view in FollowCamera.VIEWS:
		var widest := cam.widest(view, false)
		for aspect: float in [16.0 / 9.0, 2400.0 / 1080.0]:
			var fitted := _shadow_span(cam, view, widest, aspect, -FollowCamera.RISE_LOW, margin)
			for pitch: float in [30.0, 35.0, 40.0, 45.0, 50.0]:
				for height: float in [view, 0.5 * (view + widest), widest]:
					var depth := cam.shadow_depth(height, widest, aspect, -pitch, distance, distance, margin, true)
					var span := Vector3(height * aspect, height, depth).length()
					_expect(is_equal_approx(span, fitted),
							"shadow coverage changed at %.0f m and %.0f degrees" % [height, pitch])
					_expect(depth + 0.001 >= distance + margin + 0.5 * height / tan(deg_to_rad(pitch)),
							"far plane clipped the ground")
	# A changing required fit crosses the next boundary once. A small reversal must keep it there.
	var fitted := _shadow_span(cam, 80.0, 80.0, 2.0, -30.0, margin)
	var grown := fitted
	var clearance := margin
	while is_equal_approx(grown, fitted) and clearance < margin + 50.0:
		clearance += 0.25
		grown = _shadow_span(cam, 80.0, 80.0, 2.0, -30.0, clearance)
	_expect(grown > fitted, "shadow coverage did not grow with the view's needs")
	_expect(is_equal_approx(grown, _shadow_span(cam, 80.0, 80.0, 2.0, -30.0, clearance - 0.25)),
			"shadow coverage oscillates across a fit boundary")
	_expect(_shadow_span(cam, 80.0, 80.0, 2.0, -30.0, margin - 50.0) < grown,
			"shadow coverage did not release after the view shrank")
	var independent := cam.shadow_depth(80.0, 80.0, 2.0, -50.0, distance, distance, margin, false)
	var steep_need := distance + margin + 40.0 / tan(deg_to_rad(50.0))
	_expect(independent + 0.001 >= steep_need,
			"flight or cinematic depth lost its own pitch")
	# Flight (driving false) holds its fitted span too: a helicopter climbing metre by metre (height,
	# zoom and clearance all change) changes it only at the 8 m boundaries, never every frame.
	var flight := FollowCamera.new()
	var changes := 0
	var last_span := -1.0
	var first_span := 0.0
	for i in 200:
		var h := 70.0 + i * 0.25
		var d := flight.shadow_depth(h, h, 2.0, -30.0, distance, distance, margin + i * 0.2, false)
		var sp := Vector3(h * 2.0, h, d).length()
		if i == 0:
			first_span = sp
		if not is_equal_approx(sp, last_span):
			changes += 1
		last_span = sp
	var boundaries := int(ceilf((last_span - first_span) / FollowCamera.SHADOW_SPAN_STEP)) + 2
	_expect(changes <= boundaries,
			"the helicopter's shadow span changed %d times in a climb with %d boundaries: the shadows crawl (hold it like driving)" % [changes, boundaries])
	cam.set_mode(FollowCamera.VIEW_NORMAL)
	var steep := _shadow_span(cam, 80.0, 80.0, 2.0, -50.0, margin)
	_expect(steep < _shadow_span(cam, 80.0, 80.0, 2.0, -30.0, margin), "Classic lost its own pitch")


func _shadow_span(cam: FollowCamera, height: float, widest: float, aspect: float, pitch: float, clearance: float) -> float:
	var distance := FollowCamera.CAMERA_DISTANCE
	var depth := cam.shadow_depth(height, widest, aspect, pitch, distance, distance, clearance, true)
	return Vector3(height * aspect, height, depth).length()


## DEV „Czucie jazdy" ahead (F 2026-12-13, FollowCamera.TRIAL_LEAD_RATE): the stock hatch's launch on
## the 6 s curve at the start view; the trial's look-ahead is ahead of today's from 70 km/h (Astra's
## 3-4 m), never past `lead_share`, and braking hard from 90 km/h the view never slides back (focus
## along the road never falls).
func _lead_trial() -> void:
	var PullCurve: GDScript = load("res://scripts/pull_curve.gd")
	var size := float(FollowCamera.START_VIEW)
	var top := 30.0 * float(PullCurve.TOP)
	var fwd := Vector3(0, 0, -1)
	var dt := 1.0 / 60.0
	var at := {}
	for rate: float in [FollowCamera.LEAD_RATE, FollowCamera.TRIAL_LEAD_RATE]:
		var cam := FollowCamera.new()
		cam.lead_rate = FollowCamera.lead_pace(rate, size)
		var v := 0.0
		var marks := {}
		var most := 0.0
		for k in 600:
			v += float(PullCurve.pull(float(PullCurve.A0), float(PullCurve.P), v, top)) * dt
			var lead: Vector3 = cam.lead_step(fwd * v, top, size, dt, fwd, FollowCamera.lead_share(size))
			most = maxf(most, lead.length())
			for kmh: int in [50, 70, 90]:
				if not marks.has(kmh) and v * 3.6 >= kmh:
					marks[kmh] = lead.dot(fwd)
		_expect(most <= FollowCamera.lead_share(size) * size + 0.001, "lead trial %.3f: look-ahead %.1f m stays inside its share" % [rate, most])
		var pos := 0.0
		var focus := pos + cam.lead.dot(fwd)
		var back := 0.0
		while v > 0.0:
			v = maxf(v - 9.0 * dt, 0.0)
			pos += v * dt
			var lead2: Vector3 = cam.lead_step(fwd * v, top, size, dt, fwd, FollowCamera.lead_share(size))
			var f2 := pos + lead2.dot(fwd)
			back = maxf(back, focus - f2)
			focus = maxf(focus, f2)
		_expect(back <= 0.5, "lead trial %.3f: braking from top the view slides back %.2f m (at most 0.5)" % [rate, back])
		at[rate] = marks
	var game: Dictionary = at[FollowCamera.LEAD_RATE]
	var trial: Dictionary = at[FollowCamera.TRIAL_LEAD_RATE]
	print("check_camera: launch look-ahead at 50/70/90 km/h: game %.1f/%.1f/%.1f m, trial %.1f/%.1f/%.1f m" % [
			game[50], game[70], game[90], trial[50], trial[70], trial[90]])
	_expect(trial[70] >= game[70] + 1.0 and trial[90] >= game[90] + 1.0, "lead trial: more road ahead at 70 and 90 km/h than today")


## The fixed view's road ahead (F 2026-12-25, "the standard zoom closer, and closer still"): the start zoom
## shows 1.25 s of road at 108 km/h and more, the closest 0.7 s (0.6 s had it left out on 23 December),
## every closer step a bigger car and never more road, and the car stays in the picture's lower half.
func _classic_sight() -> void:
	var top := 108.0 / 3.6
	var last := 0.0
	for v: float in FollowCamera.VIEWS:
		var ahead := FollowCamera.road_ahead(v)
		_expect(ahead > last, "a wider view shows more road (%.0f m: %.0f m)" % [v, ahead])
		last = ahead
		_expect(0.5 + 0.5 * FollowCamera.lead_share(v) <= 0.76, "the car is %.0f %% down the screen at %.0f m" % [50.0 + 50.0 * FollowCamera.lead_share(v), v])
	_expect(is_equal_approx(FollowCamera.lead_share(40.0), FollowCamera.LEAD_MAX) and is_equal_approx(FollowCamera.lead_share(80.0), FollowCamera.LEAD_MAX), "from 40 m up the look-ahead is as it was")
	_expect(FollowCamera.road_ahead(FollowCamera.START_VIEW) / top >= 1.25, "the start zoom shows %.2f s of road at 108 km/h" % (FollowCamera.road_ahead(FollowCamera.START_VIEW) / top))
	_expect(FollowCamera.road_ahead(FollowCamera.VIEWS[0]) / top >= 0.7, "the closest zoom shows %.2f s of road at 108 km/h" % (FollowCamera.road_ahead(FollowCamera.VIEWS[0]) / top))


## The fixed view as main.gd steps it for a plain drive: `kmh` for `secs` from the player's zoom `view`; the
## picture's height each frame.
func _plain(cam: FollowCamera, view: float, kmh: float, secs: float, size: float) -> PackedFloat32Array:
	var sizes := PackedFloat32Array()
	for i in roundi(secs * 60.0):
		var base := cam.start_from(view, false, false)
		size = cam.zoom_step(size, base, cam.speed_zoom(base, kmh / 3.6, 30.0, false, 1.0 / 60.0), 1.0 / 60.0)
		sizes.append(size)
	return sizes


## The fixed view's small pull-back (F 2026-12-27, "at high speed the camera should still move away a little,
## by default"; on the 23rd the strong one had been asked off): on without any setting, nothing in town, never
## more than PULL_SHARE, no jump, back home after a stop, the angle untouched.
func _pull_back() -> void:
	for k in range(0, 260, 5):
		var share := FollowCamera.pull_back(float(k))
		_expect(share >= FollowCamera.pull_back(maxf(k - 5.0, 0.0)), "the pull-back never shrinks as the speed grows (%d km/h)" % k)
		_expect(share == 0.0 if k <= 60 else share <= 0.2, "a little, and only when fast (%d km/h: %.0f %%)" % [k, share * 100.0])
	for view: float in FollowCamera.VIEWS:
		var cam := FollowCamera.new()
		var town := _plain(cam, view, 55.0, 4.0, view)
		_expect(is_equal_approx(town[-1], view), "the car keeps its size in town at the %.0f m zoom" % view)
		var fast := _plain(cam, view, 108.0, 8.0, view)
		_expect(fast[-1] > view * 1.1, "the %.0f m zoom pulls back flat out (%.1f m)" % [view, fast[-1]])
		_expect(fast[-1] <= cam.widest(view, false) + 0.001, "the shadow knows the %.0f m zoom's widest" % view)
		_expect(is_equal_approx(cam.pitch_now(-30.0), -30.0), "the pull-back leaves the angle alone")
		_expect(FollowCamera.road_ahead(fast[-1]) > FollowCamera.road_ahead(view), "pulled back it shows more road")
		var nitro := _plain(cam, view, 200.0, 4.0, fast[-1])
		_expect(nitro[-1] <= view * (1.0 + FollowCamera.PULL_SHARE) + 0.001, "nitro pulls back no further (%.1f m)" % nitro[-1])
		var dab := _plain(cam, view, 70.0, 0.5, nitro[-1])
		_expect(dab[-1] > view * (1.0 + 0.7 * FollowCamera.PULL_SHARE), "a dab of the brake hardly moves the view (%.1f m)" % dab[-1])
		# A dead stop from full speed, the hardest case: no frame changes the picture by more than 0.5 %.
		var stop := _plain(cam, view, 0.0, 10.0, dab[-1])
		_expect(absf(stop[-1] - view) < 0.01 * view, "a stop brings the player's zoom back (%.1f m)" % stop[-1])
		var all := town.duplicate()
		for part: PackedFloat32Array in [fast, nitro, dab, stop]:
			all.append_array(part)
		var jump := 0.0
		for k in range(1, all.size()):
			jump = maxf(jump, absf(all[k] - all[k - 1]) / view)
		_expect(jump <= 0.005, "the picture never jumps at the %.0f m zoom (%.2f %% in a frame)" % [view, jump * 100.0])
	# Not for a picture an activity frames, the aerial view or the street-level lenses.
	var other := FollowCamera.new()
	other.start_from(28.0, true, false)
	_expect(_drive(other, 108.0, 4.0) == 0.0 and is_equal_approx(other.widest(65.0, false), 65.0), "a framed picture keeps its size")
	for mode: int in [FollowCamera.VIEW_AERIAL, FollowCamera.VIEW_CHASE, FollowCamera.VIEW_CABIN, FollowCamera.VIEW_HIGH]:
		other.set_mode(mode)
		other.start_from(28.0, false, false)
		_expect(_drive(other, 108.0, 4.0) == 0.0 and is_equal_approx(other.widest(65.0, false), 65.0), "view %d has no pull-back" % mode)


## The sightseeing bus frames a sight wider than the player's zoom: worked out and drawn from one size, so the view is
## as tall as it asked for at every step and the bus stays in it.
func _shared_shot() -> void:
	var cam := FollowCamera.new()
	for v: float in FollowCamera.VIEWS:
		var share := 66.0 / cam.start_from(v, true, false)
		if share > 1.0:
			var tall := cam.start_from(v, FollowCamera.is_shared(false, share), false) * share
			_expect(absf(tall - 66.0) < 0.1, "a 66 m picture asked for at the %.0f m zoom is %.0f m tall" % [v, tall])
	_expect(not FollowCamera.is_shared(false, 1.0) and FollowCamera.is_shared(true, 1.0), "the plain drive keeps the player's zoom, the bike doesn't")


## Drive the real springs at physics rate, including a brake, a bend and one kerb.
class MountCar extends Car:
	var ticks := 0

	func _physics_process(dt: float) -> void:
		ticks += 1
		forward_speed = 18.0
		yaw_rate = 0.7 if ticks >= 30 and ticks < 75 else 0.0
		rotate_y(yaw_rate * dt)
		position -= basis.z * forward_speed * dt
		position.y = 0.12 * sin(ticks * 0.1)
		nose_load = 0.8 if ticks >= 50 and ticks < 70 else 0.0
		_body_spring(forward_speed, dt)
		if ticks == 90:
			_bounce = KERB_BOUNCE
		_feel_kerbs(dt)


func _check_mount() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(640, 360)
	vp.own_world_3d = true
	root.add_child(vp)
	var car := MountCar.new()
	car.collision_mask = 0
	var cam := Camera3D.new()
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var sun := DirectionalLight3D.new()
	for n: Node in [car, cam, sun]:
		vp.add_child(n)
	var eyes := EyeView.new()
	var chase := EyeView.new()
	var trail := FollowCamera.new()
	trail.set_mode(trail.VIEW_HIGH, trail.VIEW_NORMAL)
	var f := FollowCamera.new()
	f.set_mode(f.VIEW_CABIN, f.VIEW_NORMAL)
	var error := 0.0
	var lean := 0.0
	var pixels := 0.0
	var body_error := 0.0
	var lag := 0.0
	var behind := 0.0
	var count := 0
	var yaw_step := 0.0
	var last_yaw := 0.0
	var eye_body := 0.0
	while car.ticks < 125:
		await process_frame
		var dt := cam.get_process_delta_time()
		var chassis := car.get_global_transform_interpolated()
		var body := car.inside().get_global_transform_interpolated()
		eyes.release(cam, sun, true)
		eyes.drive(f, cam, sun, car, Tiers.LOW, dt, null, null)
		# The interpolation getter starts its own history even on a render-driven
		# node. Only sample that history when interpolation is actually enabled.
		var mesh := eyes._cabin._shell
		var shell := mesh.get_global_transform_interpolated() if mesh.is_physics_interpolated_and_enabled() else mesh.global_transform
		if car.ticks < 12:
			continue
		var seat := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-EyeView.CABIN_DOWN)), eyes._cabin.eye)
		var target := shell * seat
		var picture := cam.global_transform
		error = maxf(error, target.origin.distance_to(picture.origin))
		lean = maxf(lean, rad_to_deg(target.basis.y.angle_to(picture.basis.y)))
		body_error = maxf(body_error, body.origin.distance_to(shell.origin))
		lean = maxf(lean, rad_to_deg(target.basis.z.angle_to(picture.basis.z)))
		# A point fixed to the shell half a metre straight ahead must stay centred,
		# even at low internal resolution and while the field of view changes.
		var marker := target * Vector3(0, 0, -0.5)
		pixels = maxf(pixels, cam.unproject_position(marker).distance_to(Vector2(vp.size) * 0.5))
		lag = maxf(lag, car.global_position.distance_to(chassis.origin))
		eye_body = maxf(eye_body, picture.origin.distance_to(body * eyes._cabin.eye))
		eyes.release(cam, sun, true)
		chase.drive(trail, cam, sun, car, Tiers.LOW, dt, null, null)
		var high := cam.global_transform
		var away := Vector3(high.basis.z.x, 0, high.basis.z.z).normalized()
		var offset := high.origin - chassis.origin - away * EyeView.HIGH_BACK
		behind = maxf(behind, Vector2(offset.x, offset.z).length())
		yaw_step = maxf(yaw_step, absf(trail.street_yaw - last_yaw))
		last_yaw = trail.street_yaw
		chase.release(cam, sun)
		count += 1
	print("mount %d frames: eye-shell %.4f mm %.4f deg %.4f px, shell-body %.4f mm, eye-body %.4f mm, raw-car %.4f mm, Behind XZ %.4f mm yaw step %.4f deg" % [
			count, error * 1000, lean, pixels, body_error * 1000, eye_body * 1000, lag * 1000, behind * 1000, yaw_step])
	_expect(count > 0 and lag > 0.001, "mount: test needs physics interpolation and a moving car")
	_expect(body_error < 0.0005 and eye_body < 0.0005, "mount: cabin and eyes must follow the sprung body")
	_expect(error < 0.0005 and lean < 0.01 and pixels < 0.5, "mount: camera moved relative to cabin")
	_expect(behind < 0.0005, "mount: chase fell behind interpolated car")
	vp.free()


func _finish(size: float) -> void:
	await _check_mount()
	if "--mount-only" in OS.get_cmdline_user_args():
		quit(0 if _problems == 0 else 1)
		return
	_shared_shot()
	await _cancel_look()
	await _street_views()
	_camera_handoffs()
	if _problems == 0:
		print("check_camera: OK (30-50 degrees, %.0f m wide at 100 km/h, sight rule, rates, Obraz row, saves, street views)" % size)
	quit(0 if _problems == 0 else 1)


## Exercise the live camera owner with the same saved preference through temporary pictures.
func _camera_handoffs() -> void:
	var game := LookGame.new()
	game.process_mode = Node.PROCESS_MODE_DISABLED
	var window_size := root.size
	root.size = Vector2i(2400, 1080)
	root.add_child(game)
	game.view = SubViewportContainer.new()
	game.view.stretch = true
	game.view.size = Vector2(root.size)
	game.add_child(game.view)
	game.sv = SubViewport.new()
	game.view.add_child(game.sv)
	game.quality = Main.Tiers.LOW
	game.quality_choice = Main.Tiers.LOW
	var world := Node3D.new()
	game.sv.add_child(world)
	game.cam = Camera3D.new()
	game.sun = DirectionalLight3D.new()
	game.car = Car.new()
	game.hud = Hud.new()
	game.tod = Main.TimeOfDay.new()
	for node: Node in [game.cam, game.sun, game.car, game.hud, game.tod]:
		world.add_child(node)
	var town := _decks(game.sv, 0.0)
	game.map = town
	town.flat_material = ShaderMaterial.new()
	game.building_mat = town.building_material
	game.post_mat = ShaderMaterial.new()
	game.post_mat.shader = load("res://shaders/post.gdshader")
	game.settings = Settings.new()
	game.settings.persistent = false
	game.settings.camera_view = FollowCamera.VIEW_CABIN
	game.fcam.set_mode(game.settings.camera_view)
	game._started = true
	game._apply_style()
	game._update_camera(0.016)
	_expect(game._camera_for_stats() == ["cabin", "player", false], "the saved Inside choice drives the live camera")
	game._camera_effects(game.car.global_position, 0.016)
	_expect(game.eyes._sheltered and game.car._body_mesh.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY,
			"Inside shelters the cockpit and keeps the exterior shadow")
	game._update_camera(0.016)
	_expect(game.eyes._cabin.visible and game.eyes._sheltered, "staying Inside keeps the cabin active")
	_expect(game.fcam.ghost_suspended, "Inside suspends overhead ghost work")
	var saved_zoom: float = game.settings.view
	game._zoom_view(1)
	game._on_pinch(2.0)
	_expect(game.settings.view == saved_zoom and game._pinch_run == 1.0, "zoom buttons and pinch leave the overhead zoom alone in Inside")
	for model: String in ["bike", "ogorek", "toilet_truck"]:
		game.car.set_model(model)
		game._update_camera(0.016)
		_expect(not game.eyes._sheltered and not game.eyes._cabin.visible and game.car._body_mesh.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON,
				"the borrowed vehicle restores the body and weather")
		_expect(not game.eyes.on and game._camera_for_stats() == ["classic", "vehicle", false], "Inside gives %s an overhead view" % model)
	game.car.set_model("hatch")
	var shot := MissionPicture.new()
	game.add_child(shot)
	game.activities.list.append(shot)
	game.eyes.reset_tunnel()
	game._update_camera(0.016)
	shot.zoom = 1.2
	game._update_camera(0.016)
	town.tunnel_z = 1.0
	shot.zoom = 1.0
	game._update_camera(0.016)
	_expect(not game.eyes.on and game._camera_source == "vehicle", "first frame after a mission inside a tunnel uses the cutaway")
	town.tunnel_z = -INF
	game._update_camera(EyeView.TUNNEL_EXIT_S)
	_expect(game.eyes.inside(), "the cabin returns after the tunnel exit hold")
	for edit: Dictionary in [{"zoom": 1.2}, {"offset": Vector3(4.0, 0.0, 0.0)}, {"yaw": 25.0}, {"pitch": 45.0}]:
		var key: String = edit.keys()[0]
		var original: Variant = shot.get(key)
		shot.set(key, edit[key])
		for i in 3:
			game._update_camera(0.016)
			_expect(not game.eyes.on and game._camera_for_stats() == ["classic", "mission", false], "the mission keeps a changed %s" % key)
		shot.set(key, original)
	game.follow = false
	game.cam_yaw = 43.0
	game.cam_yaw_target = 45.0
	game._lend_view(FollowCamera.VIEW_HIGH)
	game._update_camera(0.016)
	_expect(game._camera_for_stats() == ["high", "race", false], "a race's Behind picture is separate from the choice")
	town.tunnel_z = 1.0
	game.eyes.reset_tunnel()
	game._update_camera(0.016)
	_expect(game._camera_for_stats()[1] == "race" and not game.eyes.on, "a race also cuts overhead in tunnels and retains ownership")
	town.tunnel_z = -INF
	game._lend_view(FollowCamera.VIEW_NORMAL)
	game._update_camera(EyeView.TUNNEL_EXIT_S)
	_expect(game._camera_for_stats() == ["classic", "race", false], "the race's Above picture is borrowed too")
	game._camera_effects(game.car.global_position, 0.016)
	_expect(not game.fcam.ghost_suspended, "Above restores the overhead ghost after a lens")
	game._lend_view(-1)
	_expect(game.cam_yaw == 43.0 and game.cam_yaw_target == 45.0 and game.fcam.mode == game.settings.camera_view,
			"leaving a race after a camera rematch restores Fixed's original heading and the saved mode")
	town.tunnel_z = 1.0
	game.eyes.reset_tunnel()
	game._update_camera(0.016)
	_expect(not game.eyes.on and game._camera_for_stats() == ["classic", "vehicle", false], "Inside gives a covered tunnel the overhead cutaway camera")
	_expect(game.view.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST and game.view.material == null,
			"the tunnel cut returns the overhead filter in the same camera update")
	town.tunnel_z = -INF
	game._update_camera(EyeView.TUNNEL_EXIT_S)
	_expect(game.eyes.on and game.car._body_mesh.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY,
			"Inside returns after the covered tunnel and the race")
	game.fotka = Main.Fotka.new()
	game.fotka.world = world
	game.fotka.main_cam = game.cam
	game.fotka.closed.connect(game._on_fotka_closed)
	game.add_child(game.fotka)
	game._open_fotka()
	_expect(game.fotka.is_open() and game.sv.get_camera_3d() == game.fotka.cam and not game.eyes.on
			and game.car._body_mesh.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON,
			"opening Fotka restores the exterior before it takes the picture")
	game._update_camera(0.016)
	_expect(game._camera_for_stats() == ["photo", "venue", false] and not game.eyes.on, "Fotka keeps ownership while open")
	_expect(game.view.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST and game.view.material == null,
			"the photo camera keeps the overhead filter")
	game.fotka.close()
	game._update_camera(0.016)
	_expect(game._camera_for_stats() == ["cabin", "player", false] and game.settings.camera_view == FollowCamera.VIEW_CABIN,
			"the saved Inside choice returns after Fotka")
	_flights(game, town)
	_upscale_vhs(game)
	_bus_stop_yaw(game, town)
	game.free()
	root.size = window_size


## VHS borrows the container material without losing the sharpened street
## filter, and all three settings are restored after it releases the view.
func _upscale_vhs(game: LookGame) -> void:
	var kept := Main.Tiers.overrides
	Main.Tiers.overrides = Main.Tiers.parse_overrides("lens_upscale=2")
	game._set_view(FollowCamera.VIEW_HIGH, false)
	game._update_camera(0.016)
	game._apply_style()
	var sharp := game.view.material as ShaderMaterial
	_expect(sharp != null and sharp.shader.resource_path.ends_with("upscale.gdshader") and game.view.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR,
			"sharp-bilinear uses the container's linear sampler and upscale material")
	game._set_vhs(true)
	_expect(game.view.material != sharp and game.view.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST,
			"VHS keeps its own material and nearest samples")
	game._set_view(FollowCamera.VIEW_CABIN, false)
	game._update_camera(0.016)
	game._set_vhs(false)
	_expect(game.view.material == sharp and game.view.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR,
			"ending VHS reuses the prepared upscale material on the current lens")
	game._set_view(FollowCamera.VIEW_NORMAL, false)
	game._update_camera(0.016)
	_expect(game.view.material == null and game.view.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST,
			"Classic restores its nearest draw despite the lens override")
	Main.Tiers.overrides = kept


## Follow the moving car through both projections at low and high refresh.
## A missing destination in a jump window may queue work but cannot force it.
func _flights(game: LookGame, town: Decks) -> void:
	var f := game.fcam
	var cam := game.cam
	var saved := Main.Access.calm
	Main.Access.calm = false
	game.follow = false
	game.cam_yaw = 45.0
	game.cam_yaw_target = 45.0
	game.settings.pitch = 40.0
	game.camera_pitch = -40.0
	for fps: int in [15, 20, 30, 60]:
		var dt := 1.0 / fps
		game._set_view(f.VIEW_RISING, false)
		game._update_camera(dt)
		var classic_scale := game.view.stretch_shrink
		var classic_outline: float = game.post_mat.get_shader_parameter("outline_strength")
		for dest: int in [f.VIEW_HIGH, f.VIEW_CABIN, f.VIEW_RISING]:
			var next := f.cycle(game.settings.camera_view, game.settings.camera_above)
			_expect(dest == next, "cycle returns to Rising")
			var original_scale := game.view.stretch_shrink
			game._set_view(next, false, true, "hud")
			var frames := 0
			var last_yaw := game._view_yaw
			while f.switching and frames < fps * 2:
				game.car.position.z -= 4.0 * dt
				game.car.rotation.y += 0.4 * dt
				game._update_camera(dt)
				frames += 1
				_expect(absf(wrapf(game._view_yaw - last_yaw, -180, 180)) < 45.0, "shortest turn at %d FPS" % fps)
				last_yaw = game._view_yaw
				_expect(cam.global_position.is_finite() and cam.far > cam.near and cam.near > 0.0,
						"finite clipping planes during travel")
				_expect(game.eyes.on == (cam.projection == Camera3D.PROJECTION_PERSPECTIVE), "one lens owner")
				if f.switching:
					_expect(game.view.stretch_shrink == original_scale, "the image size holds until travel finishes")
				_expect(game.view.texture_filter == (CanvasItem.TEXTURE_FILTER_LINEAR if game.eyes.on else CanvasItem.TEXTURE_FILTER_NEAREST)
						and bool(game.post_mat.get_shader_parameter("lens_weather")) == game.eyes.on,
						"the filter and weather follow the projection, including during travel")
			if dest == f.VIEW_RISING:
				_expect(game.view.stretch_shrink == classic_scale and game.view.material == null
						and game.post_mat.get_shader_parameter("outline_strength") == classic_outline,
						"Classic restores its exact scale, material and outline after travel")
			else:
				_expect(game._view_graphics._profile.view == (ViewGraphics.View.INSIDE if dest == f.VIEW_CABIN else ViewGraphics.View.BEHIND)
						and game.view.stretch_shrink > classic_scale,
						"each settled Low lens has its own key and commits the smaller image")
			_expect(frames >= fps * 0.3 and not f.switching and game.eyes.inside() == (dest == f.VIEW_CABIN),
					"flight to %d at %d FPS took %d frames" % [dest, fps, frames])
		_expect(game.cam_yaw_target == 45.0 and game.settings.pitch == 40.0, "Fixed and custom pitch survive the cycle")
		game.car.rotation.y = 0.0
	# Interrupt a real save before the lens reached the cabin.
	var path := "user://check_camera_flight.cfg"
	game.settings.path = path
	game.settings.persistent = true
	game._set_view(f.VIEW_HIGH, true, true, "hud")
	game._update_camera(0.06)
	var was := f.travel
	game._set_view(f.VIEW_CABIN, true, true, "hud")
	var reload := Settings.new()
	reload.path = path
	reload.load_file()
	_expect(reload.camera_view == f.VIEW_CABIN and f.cycle(reload.camera_view, reload.camera_above) == f.VIEW_RISING
			and reload.pitch == 40.0, "resume the last tap and keep the Rising return and custom pitch")
	game.settings.persistent = false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	_expect(f.travel == was and game.settings.camera_view == f.VIEW_CABIN, "a retarget starts from the displayed frame")
	town.tunnel_z = 1.0
	game._update_camera(0.06)
	_expect(not f.switching and not game.eyes.on and game.settings.camera_view == f.VIEW_CABIN, "reverse portal interrupts travel")
	town.tunnel_z = -INF
	game._update_camera(EyeView.TUNNEL_EXIT_S)
	_expect(game.eyes.inside(), "preferred cabin resumes after the portal")
	game._set_view(f.VIEW_NORMAL, false, true, "hud")
	game._update_camera(0.06)
	game._open_fotka()
	_expect(not f.switching and not game.eyes.on and not game.eyes._cabin.visible, "Fotka takes a clean camera during a flight")
	game.fotka.close()
	game._update_camera(0.06)
	game.car.position = Vector3(100, 0, 100)
	game.car.reset_physics_interpolation()
	game._cut_camera()
	game._update_camera(1.0 / 15.0)
	var stream := WaitingStream.new()
	game.add_child(stream)
	stream.map = MapBuilder.new()
	stream.add_child(stream.map)
	var key := Vector2i(0, -1)
	stream.keys.append(Vector2i.ZERO)
	stream._state[Vector2i.ZERO] = {"s": SectorStreamer.IN}
	stream.keys.append(key)
	stream._state[key] = {"s": SectorStreamer.QUEUED}
	stream._jump_left = 5
	game.streamer = stream
	game._set_view(f.VIEW_HIGH, false, true, "hud")
	game._update_camera(1.0 / 15.0)
	_expect(f.switching and f.cut and not game.eyes.on and stream._switch_keys.has(key), "wait on Above until Behind is resident")
	for i in 2:
		stream.update(game.cam_focus, game.car.global_position, cam)
		_expect(stream._state[key]["s"] == SectorStreamer.WANTED and stream._state[key]["prio"] == SectorStreamer.FIRST_EXPECTED,
				"late destination requests worker priority through jump window")
		game._update_camera(1.0 / 15.0)
	# The worker can keep requeuing a failed load instead of ever returning IN.
	for i in ceili(f.MAX_VIEW_WAIT * 15.0):
		stream.update(game.cam_focus, game.car.global_position, cam)
		game._update_camera(1.0 / 15.0)
	var before_zoom := game.settings.view
	game._zoom_view(1)
	_expect(not f.switching and not game.eyes.on and f.mode == f.VIEW_NORMAL and game.settings.view != before_zoom
			and game.settings.camera_view == f.VIEW_HIGH and stream.forced == 0, "failed load releases zoom on Above and retains the saved choice")
	game.hud.setup_minimap({"areas": [], "roads": [], "bounds": [-900.0, -600.0, 900.0, 600.0], "landmarks": []})
	game.hud._relayout()
	game.hud.view_pressed.connect(game.eyes.cycle.bind(game))
	game.hints = Main.Hints.new()
	game.wallet = Main.Wallet.new()
	game.wallet.persistent = false
	game.add_child(game.wallet)
	game.hud.press_view()
	game._update_camera(1.0 / 15.0)
	_expect(f.switching and f.mode == f.VIEW_HIGH and f.wait_seconds < 0.1, "the next button tap retries from Above with a fresh wait budget")
	_expect(game.wallet.keep.has(Main.Hints.VIEW_KEY), "using the driving button acknowledges the introduction")
	stream._state[key]["s"] = SectorStreamer.IN
	game._update_camera(1.0 / 15.0)
	stream.update(game.cam_focus, game.car.global_position, cam)
	_expect(not f.switching and game.eyes.on and stream.forced == 0, "late scenery cuts to the resident lens")
	# Turn through a junction at 15 FPS. A portal takes over during the next
	# switch and neither event may synchronously load a sector.
	game._set_view(f.VIEW_NORMAL, false, true, "hud")
	for i in 10:
		game.car.rotation.y += PI / 20.0
		game.car.position -= game.car.basis.z * 0.8
		game._update_camera(1.0 / 15.0)
		stream.update(game.cam_focus, game.car.global_position, cam)
	_expect(not f.switching and not game.eyes.on and stream.forced == 0, "90-degree turn through the return to Above")
	game._set_view(f.VIEW_HIGH, false, true, "hud")
	for i in 5:
		game._update_camera(1.0 / 15.0)
		stream.update(game.cam_focus, game.car.global_position, cam)
	_expect(f.switching and game.eyes.on, "approaching the portal during the perspective leg")
	var before_wait := f.travel
	stream.delay = true
	game._update_camera(1.0 / 15.0)
	stream.update(game.cam_focus, game.car.global_position, cam)
	_expect(f.cut and f.travelling() and game.eyes.on and f.travel == before_wait, "a turn that needs more scenery holds safe framing")
	stream.delay = false
	town.tunnel_z = game.car.position.z + 1.0
	game._update_camera(1.0 / 15.0)
	stream.update(game.cam_focus, game.car.global_position, cam)
	_expect(not f.switching and not game.eyes.on and stream.forced == 0, "portal cuts to Above without a jump load")
	town.tunnel_z = -INF
	game._update_camera(EyeView.TUNNEL_EXIT_S)
	game._set_view(f.VIEW_CABIN, false, true, "hud")
	game._notification(Node.NOTIFICATION_PAUSED)
	game._update_camera(0.016)
	_expect(not f.switching and game.eyes.inside(), "resume at the safe endpoint after pause")
	game.streamer = null
	stream.free()
	Main.Access.calm = saved


## The same elapsed time into the Presidential Palace stop gives the same angle in Follow.
func _bus_stop_yaw(game: LookGame, town: Decks) -> void:
	var bus := BusTour.new()
	game.add_child(bus)
	game.activities.list.append(bus)
	bus.phase = BusTour.Phase.RUN
	bus.stage = BusTour.Stage.ASK
	bus.car = game.car
	bus.map = town
	var tours: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(BusTour.TOURS))
	for stop: Dictionary in tours["tours"][0]["stops"]:
		if stop["id"] == "prezydencki":
			bus._posed = stop
	game.car.set_model("ogorek")
	game.fcam.set_mode(FollowCamera.VIEW_NORMAL)
	game.follow = true
	var start := 45.0
	var angles: Array[float] = []
	for fps: int in [30, 60]:
		bus._pose = 0.0
		bus._pose_t = 0.0
		game.cam_yaw = start
		game.cam_yaw_target = start
		for i in roundi(0.8 * fps):
			bus._camera(1.0 / fps)
			game._update_camera(1.0 / fps)
		var yaw := rad_to_deg(game.cam.global_basis.get_euler().y)
		var expected := bus.turn_view(start)
		_expect(absf(wrapf(yaw - expected, -180.0, 180.0)) < 0.05,
				"J: %.0f FPS stop yaw %.2f, expected %.2f" % [fps, yaw, expected])
		_expect(is_equal_approx(game.cam_yaw, start), "J: the stop changes the next frame's Follow yaw")
		angles.append(yaw)
	_expect(absf(wrapf(angles[0] - angles[1], -180.0, 180.0)) < 0.05,
			"J: stop yaw differs at 30 and 60 FPS: %s" % [angles])


## A held pedal prevents a new look, cancels a queued look, and skips only a playing look.
func _cancel_look() -> void:
	var game := LookGame.new()
	game.process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(game)
	game.hud = Hud.new()
	game.add_child(game.hud)
	game.streamer = SectorStreamer.new()
	game.add_child(game.streamer)
	game.streamer.map = MapBuilder.new()
	game.streamer.add_child(game.streamer.map)
	var key := Vector2i(3, 0)
	game.streamer.keys.append(key)
	game.streamer._state[key] = {"s": SectorStreamer.QUEUED}
	var other := Vector2i(-5, -5)
	game.streamer._add_expect({other: 0.0}, 10.0, 0)
	Main.Gamepad.install()
	var rt := InputEventJoypadMotion.new()
	rt.axis = JOY_AXIS_TRIGGER_RIGHT
	for use_pad in [false, true]:
		game._queue_look(Vector3.ZERO, Vector3(1720, 0, 200))
		_expect(game.streamer.expected_keys().has(key), "D12 the queued look requested its target sector")
		if use_pad:
			rt.axis_value = 1.0
			Input.parse_input_event(rt)
			Input.flush_buffered_events()
		else:
			game.hud.gas = true
		game._look_frame()
		_expect(game._look_queued.is_empty() and not game.streamer.expected_keys().has(key),
				"D12 / S3-51 pressing gas cancels the queued look and releases its sector requests")
		_expect(game.streamer.expected_keys().has(other), "D12 cancelling a look preserves unrelated requests")
		game.hud.gas = false
	game.moments = Main.CameraShots.new()
	game.add_child(game.moments)
	game.car = Main.Car.new()
	game.add_child(game.car)
	game.cam = Camera3D.new()
	game.add_child(game.cam)
	var world := Node3D.new()
	game.add_child(world)
	game.moments.setup(game.cam, world)
	await process_frame
	game.flags.m = game
	game.flags.parse_with(PackedStringArray(["--cinematic=look"]))
	var target := Vector3(1720, 0, 200)
	game._new_target("job", target)
	_expect(game._look_queued.is_empty() and not game.streamer.expected_keys().has(key),
			"S3-51 held pad gas prevents scheduling the look and its sector requests")
	game.moments.opening(Vector3.ZERO, 0.0, -30.0)
	for frame in 3:
		game.moments.frame(Transform3D.IDENTITY, 100.0, 0.1)
	game._look_frame()
	_expect(game.moments.moment == "opening" and not game.moments._skipped,
			"held pad gas leaves the opening flyover playing past the skip grace")
	game.moments.stop()
	game.moments.fly_in(Vector3.ZERO, Vector3.FORWARD, 0.0, -30.0, 100.0)
	game.moments.frame(Transform3D.IDENTITY, 100.0, 0.3)
	game._look_frame()
	_expect(game.moments.moment == "fly-in" and not game.moments._skipped,
			"held pad gas leaves the post-title fly-in playing past the skip grace")
	game.moments.stop()
	game.moments.look_at_target(Vector3.ZERO, target, 0.0, -30.0, 100.0, 1.0)
	game.moments.frame(Transform3D.IDENTITY, 100.0, 0.3)
	game._look_frame()
	_expect(game.moments._skipped, "S3-51 pad gas skips a look that has entered the camera")
	var release := rt.duplicate() as InputEventJoypadMotion
	release.axis_value = 0.0
	Input.parse_input_event(release)
	Input.flush_buffered_events()
	game.free()


## DEV's street-level views (eye_view.gd): the lens goes on and comes off whole (the next picture is the
## orthographic one again), the car stands in the chase view and not in a wall's inside, the driver sits
## inside every car, what lies behind the lens points off the picture, and off gives the old view back.
func _street_views() -> void:
	var world := SubViewport.new()
	world.size = Vector2i(1266, 585)
	world.own_world_3d = true
	root.add_child(world)
	var cam := Camera3D.new()
	var sun := DirectionalLight3D.new()
	var car := Car.new()
	for n: Node in [cam, sun, car]:
		world.add_child(n)
	car.set_physics_process(false)
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF  # as main.gd's
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.near = 1.0
	sun.directional_shadow_max_distance = 900.0
	var eyes := EyeView.new()
	var size := Vector2(world.size)

	var saved_level := Tiers.level
	Tiers.level = Tiers.LOW
	LoadYield.warm_view = world
	var old_camera := cam.global_transform
	var garage := Main.Garage.new()
	root.add_child(garage)
	await eyes.prepare_cabin(cam, car, garage)
	LoadYield.warm_view = null
	_expect(world.get_camera_3d() == cam and cam.global_transform == old_camera and not eyes.on,
			"the covered cabin draw kept the driving camera")
	_expect(not eyes._cabin.visible and eyes._cabin.fitted(car.model, car.paint, car.stripe), "the equipped cabin is ready under the title")
	var shell := eyes._cabin._shell.mesh
	eyes.place(cam, sun, car, FollowCamera.VIEW_CABIN, 0.0, Tiers.LOW, 0.0)
	_expect(eyes.street() and eyes._cabin._shell.mesh == shell, "the first Inside frame reused its prepared mesh")
	eyes.release(cam, sun)
	car.set_paint(Color.BLUE, Color.WHITE)
	await eyes._draw_cabin(cam, car, false)
	_expect(not eyes.street() and eyes._cabin._shell.mesh != shell and not eyes._cabin.visible, "new paint replaces the cabin under cover")

	garage._open = true
	car.set_paint(Color.RED, Color.WHITE)
	garage.painted.emit("red")
	_expect(world.get_camera_3d() != cam and eyes._cabin.visible, "the garage preview owns the covered viewport")
	car.set_paint(Color.GREEN, Color.WHITE)
	garage.painted.emit("green")
	car.set_dashboard_boar(true)
	garage.upgraded.emit("dashboard_boar")
	var warmed := eyes._cabin._head.mesh
	garage.mode = "mine"
	garage.close_card()
	_expect(garage.is_open() and garage.cabin_pending, "a fast exit keeps the garage cover through the draw")
	await process_frame
	await process_frame
	_expect(not garage.is_open() and not garage.cabin_pending, "closing resumes after the newest draw")
	_expect(world.get_camera_3d() == cam and not eyes._cabin.visible
			and car._body_mesh.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON,
			"garage close restores the driving camera and car after the covered draw")
	eyes.place(cam, sun, car, FollowCamera.VIEW_CABIN, 0.0, Tiers.LOW, 0.0)
	await process_frame
	_expect(warmed != null and warmed == eyes._cabin._head.mesh, "Inside reuses the head drawn in the garage")
	_motion(eyes._cabin, car)
	Tiers.level = Tiers.MEDIUM
	eyes.refit_detail()
	_expect(eyes._cabin._head.mesh != warmed, "a tier change replaces the Low geometry")
	Tiers.level = saved_level
	_expect(eyes._cabin.visible and world.get_camera_3d() == cam, "a stale garage draw cannot hide Inside")
	eyes.release(cam, sun)
	garage.free()

	eyes.place(cam, sun, car, FollowCamera.VIEW_CHASE, 0.0, 2, 1.0)
	_expect(eyes.on and cam.projection == Camera3D.PROJECTION_PERSPECTIVE, "the chase view is a lens")
	var at := cam.unproject_position(car.global_position + Vector3.UP * 0.7) / size
	_expect(absf(at.x - 0.5) < 0.02 and at.y > 0.5 and at.y < 0.8, "the car stands low in the middle of the chase view (%s)" % at)
	var ahead := cam.unproject_position(Vector3(0.0, 0.0, -80.0)) / size
	_expect(ahead.y > 0.15 and ahead.y < 0.5, "80 m of road ahead stand in the chase view (%s)" % ahead)
	# The high view: the car at least 1/8 of the picture's height wide, in the lower middle, the same size
	# flat out, the horizon in the picture; under a deck it comes down to the low one's height.
	eyes.release(cam, sun)
	for speed: float in [0.0, car.max_speed]:
		car.forward_speed = speed
		eyes.place(cam, sun, car, FollowCamera.VIEW_HIGH, 0.0, 2, 1.0)
		var mid := cam.unproject_position(car.global_position + Vector3.UP * 0.7) / size
		var wide := (cam.unproject_position(car.global_position + Vector3.RIGHT * 0.85).x - cam.unproject_position(car.global_position + Vector3.LEFT * 0.85).x) / size.y
		_expect(absf(mid.x - 0.5) < 0.02 and mid.y > 0.55 and mid.y < 0.8, "the car stands low in the middle of the high view (%s)" % mid)
		_expect(wide > 0.125, "the car is large in the high view at %.0f m/s (%.3f of the height)" % [speed, wide])
		_expect(cam.unproject_position(Vector3(0.0, 0.0, -200.0)).y > size.y * 0.05, "200 m of road ahead stand in the high view")
		eyes.release(cam, sun)
	car.forward_speed = 0.0
	eyes.place(cam, sun, car, FollowCamera.VIEW_HIGH, 0.0, 2, 5.0, _decks(world, 5.5))
	_expect(cam.global_position.y - car.global_position.y < EyeView.UP + 0.1, "under a low deck the high view comes down (%.1f m)" % (cam.global_position.y - car.global_position.y))
	eyes.release(cam, sun)
	for top: float in [0.3, 14.0]:
		var over := EyeView.new()
		over.place(cam, sun, car, FollowCamera.VIEW_HIGH, 0.0, 2, 5.0, _decks(world, top))
		_expect(absf(cam.global_position.y - car.global_position.y - EyeView.HIGH_UP) < 0.1, "a deck %.1f m over the car leaves the high view up (%.1f m)" % [top, cam.global_position.y - car.global_position.y])
		over.release(cam, sun)
	# A tunnel's lid is the ground: take the overhead cutaway before entering and keep it through the exit.
	for lid: Array in [[-EyeView.HIGH_BACK + 1.0, true], [1.0, true], [-EyeView.HIGH_BACK - 1.0, false]]:
		var under := EyeView.new()
		var town := _decks(world, 0.3)
		town.tunnel_z = lid[0]
		_expect(under.tunnel_fallback(town, car.global_position, 0.0, 0.016) == lid[1], "tunnel cutaway on approach at z %.1f" % lid[0])
		if lid[1]:
			town.tunnel_z = -INF
			_expect(under.tunnel_fallback(town, car.global_position, 0.0, 0.1), "cutaway holds through a short gap at the portal")
			_expect(not under.tunnel_fallback(town, car.global_position, 0.0, EyeView.TUNNEL_EXIT_S), "the street lens returns after the portal clears")
	for tier in range(Tiers.LOW, Tiers.EXPERIMENTAL + 1):
		for mode: int in [FollowCamera.VIEW_HIGH, FollowCamera.VIEW_CABIN]:
			eyes.place(cam, sun, car, mode, 0.0, tier, 1.0)
			_expect(is_equal_approx(cam.far, float(Tiers.value(tier, "lens_sight"))), "view %d uses the tier %d sight" % [mode, tier])
			eyes.release(cam, sun)
	_expect(EyeView.supports(FollowCamera.VIEW_CABIN, "hatch") and EyeView.supports(FollowCamera.VIEW_HIGH, "rajdowka")
			and not EyeView.supports(FollowCamera.VIEW_CABIN, "rajdowka"), "the rally car has a Behind view and player cars have cabins")
	for model: String in ["bike", "ogorek", "toilet_truck"]:
		_expect(not EyeView.supports(FollowCamera.VIEW_HIGH, model) and not EyeView.supports(FollowCamera.VIEW_CABIN, model),
				"a borrowed %s uses the overhead camera" % model)
	eyes.place(cam, sun, car, FollowCamera.VIEW_CHASE, 0.0, 2, 5.0)
	var open := cam.global_position.distance_to(car.global_position)
	var right := eyes.spot(cam, Vector3(40.0, 0.0, 60.0))
	_expect(right.x > size.x, "a target behind on the right points off the right edge (%s)" % right)
	_same_lamps(cam, sun, car)
	eyes.release(cam, sun)
	_expect(not eyes.on and cam.projection == Camera3D.PROJECTION_ORTHOGONAL and is_equal_approx(cam.near, 1.0)
			and is_equal_approx(sun.directional_shadow_max_distance, 900.0), "the orthographic camera comes back whole")

	# Between the car and the camera: a fence only passes by, a house pushes the camera in.
	for c: Array in [["fence", false], ["building", true]]:
		var body := StaticBody3D.new()
		body.set_meta("solid", StringName(c[0]))
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(20.0, 10.0, 1.0)
		shape.shape = box
		body.add_child(shape)
		body.position = Vector3(0.0, 0.0, 5.0)
		world.add_child(body)
		await physics_frame
		await physics_frame
		eyes.place(cam, sun, car, FollowCamera.VIEW_CHASE, 0.0, 2, 1.0)
		var near := cam.global_position.distance_to(car.global_position)
		_expect((near < open - 1.0 and cam.global_position.z < 4.5) if c[1] else is_equal_approx(near, open),
				"a %s behind the car %s (%.1f m, %.1f in the open)" % [c[0], "pushes the camera in" if c[1] else "leaves the camera", near, open])
		eyes.release(cam, sun)
		body.free()

	for id: String in Models.PLAYER_BODIES:
		car.set_model(id)
		eyes.place(cam, sun, car, FollowCamera.VIEW_CABIN, 0.0, 2, 1.0)
		var eye := car.to_local(cam.global_position)
		_expect(eye.x < 0.0 and eye.y > 0.9 and eye.z > 0 and eye.z < 0.8, "%s: the driver sits inside (%s)" % [id, eye])
		_sightlines(eyes._cabin, id)
		_expect(cam.unproject_position(Vector3(eye.x, 0.0, -30.0)).y < size.y * 0.75, "%s: the road 30 m ahead shows over the dashboard" % id)
		eyes.release(cam, sun)
	# An actual vehicle replacement can happen without an intervening overhead frame.
	eyes.place(cam, sun, car, FollowCamera.VIEW_CABIN, 0, 2, 0.016)
	var replacement := Car.new()
	world.add_child(replacement)
	eyes.release(cam, sun, true)
	eyes.place(cam, sun, replacement, FollowCamera.VIEW_CABIN, 0, 2, 0.016)
	_expect(car._body_mesh.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			and replacement._body_mesh.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY,
			"only the current vehicle is shadow-only")
	eyes.release(cam, sun)
	replacement.free()
	_expect(is_equal_approx(eyes.yaw_now(FollowCamera.VIEW_CHASE, 10.0, 80.0), 80.0) and is_equal_approx(eyes.yaw_now(FollowCamera.VIEW_CHASE, 10.0, 80.0), 10.0)
			and is_equal_approx(eyes.yaw_now(FollowCamera.VIEW_CABIN, 10.0, 80.0), 80.0), "the chase view starts behind the car and then follows it, the driver's is locked to its heading")
	_expect(EyeView.new().pick(0, FollowCamera.VIEW_CHASE) == FollowCamera.VIEW_NORMAL, "a street-level view kept from the last launch goes off to the fixed view, not the rising one")
	_expect(eyes.pick(1, FollowCamera.VIEW_NORMAL) == FollowCamera.VIEW_CHASE and eyes.pick(2, FollowCamera.VIEW_CHASE) == FollowCamera.VIEW_CABIN
			and eyes.pick(3, FollowCamera.VIEW_CABIN) == FollowCamera.VIEW_HIGH and eyes.pick(0, FollowCamera.VIEW_HIGH) == FollowCamera.VIEW_NORMAL, "the DEV row switches, and off gives the old view back")
	await _street_shaders(eyes, cam, sun, car)
	_cabin_weather(eyes, cam, sun, car)
	_clean_hole()
	await _no_stop(cam, sun, car)
	world.free()


## Use the fast Mjata lens to project a dashboard point and the road beside the bonnet.
## Headless uses the uniforms supplied to the real shader and evaluates its depth/bounds test.
func _cabin_weather(eyes: EyeView, cam: Camera3D, sun: DirectionalLight3D, car: Car) -> void:
	cam.get_viewport().size = Vector2i(1280, 720)
	car.set_model("mjata")
	car.forward_speed = car.max_speed * car.top_mult
	eyes.place(cam, sun, car, FollowCamera.VIEW_CABIN, 0.0, Tiers.LOW, 0.0)
	var post := ShaderMaterial.new()
	post.shader = load("res://shaders/post.gdshader")
	eyes.finish_frame(post)
	var screen := Vector2(cam.get_viewport().size)
	var road: Vector3 = Plane(Vector3.UP, 0.0).intersects_ray(cam.global_position, cam.project_ray_normal(screen * Vector2(0.015, 0.985)))
	var dash := eyes._cabin.to_global(eyes._cabin.gauge_face.get_center())
	var view := cam.global_transform.affine_inverse()
	var road_view := view * road
	var dash_view := view * dash
	_expect(is_equal_approx(cam.fov, 64.0) and -road_view.z < 1.7, "Inside sees adjacent road at %.2f m depth" % -road_view.z)
	_expect(Rect2(Vector2.ZERO, screen).has_point(cam.unproject_position(dash)), "Inside sees the sampled dashboard")
	_expect(_weather_sheltered(post, dash_view), "Inside shelters the dashboard from rain and snow")
	_expect(not _weather_sheltered(post, road_view), "Inside shelters adjacent road at %.2f m depth from rain and snow" % -road_view.z)
	eyes.release(cam, sun)
	_expect(not _weather_sheltered(post, dash_view), "Leaving Inside removes the precipitation shelter")


func _weather_sheltered(post: ShaderMaterial, point: Vector3) -> bool:
	if not post.get_shader_parameter("cabin_active") or -point.z >= 1.7:
		return false
	if not post.shader.code.contains("lessThanEqual(abs((view_to_cabin * vec4(vc, 1.0)).xyz), cabin_half_size)"):
		return true  # Depth alone, the original shelter test.
	var to_cabin: Transform3D = post.get_shader_parameter("view_to_cabin")
	var half_size: Vector3 = post.get_shader_parameter("cabin_half_size")
	return AABB(-half_size, half_size * 2.0).has_point(to_cabin * point)


## Actual mesh intersections catch a hand hidden behind a wheel even when
## the whole instrument projects well inside the screen.
func _blocked(mesh: MeshInstance3D, from: Vector3, to: Vector3) -> bool:
	var faces := mesh.mesh.get_faces()
	var local := mesh.transform.affine_inverse()
	for i in range(0, faces.size(), 3):
		if Geometry3D.segment_intersects_triangle(local * from, local * to, faces[i], faces[i + 1], faces[i + 2]) != null:
			return true
	return false


func _sightlines(c: EyeView.Cabin, id: String) -> void:
	for rich in [false, true]:
		c.fit(id, Color.RED, Color.WHITE, true, rich)
		var eye := c.eye
		_expect(_blocked(c._shell, eye, eye + Vector3.UP) == (id != "mjata"), id + ": roof over the seat")
		for point: Vector3 in [Vector3(0, 3, -12), Vector3(1.4, 0, -9), Vector3(eye.x, 0, -15)]:
			for part: MeshInstance3D in c.get_children():
				if part is EyeView.Windscreen:
					continue  # clear glass: check_windscreen.gd holds its place
				_expect(not _blocked(part, eye, point), "%s: cabin blocks road, kerb or signal %s" % [id, point])
		# The projected mascot can be inside the screen yet behind a
		# binnacle. Test its eyes and snout through the full wheel sweep.
		for side: int in [-1, 0, 1]:
			var face := c._head.transform * (Vector3(0, 0.022, 0.056) if side == 0 else Vector3(0.023 * side, 0.047, 0.038))
			_expect(not _blocked(c._shell, eye, face), id + ": dashboard hides boar face")
			for step in range(-4, 5):
				c.drive(step * 0.25, 0, false, 0)
				_expect(not _blocked(c._wheel, eye, face), id + ": wheel hides boar face")
		var start := c._needle.transform
		var length := c._needle.mesh.get_aabb().end.y
		for k in 13:
			# A clear tip with the wheel straight missed a spoke covering the
			# entire Bolonez needle at 60 km/h with steer_now = -0.5.
			for step in range(-4, 5):
				var steer := step * 0.25
				c.drive(steer, 50.0 * k / 12, false, 0.016)
				for sample in range(1, 6):
					var point := c._needle.transform * (Vector3.UP * (length * sample / 5.0))
					if _blocked(c._wheel, eye, point) or (step == 0 and _blocked(c._shell, eye, point)):
						_expect(false, "%s: hand hidden at %d km/h, steer %.2f, shaft %d/5" % [id, k * 15, steer, sample])
						break
		_expect(c._needle.transform != start, id + ": hand follows speed")


func _motion(c: EyeView.Cabin, car: Car) -> void:
	var calm := Main.Access.calm
	_expect(c._velocity.x != 0 or not c._swing.is_zero_approx(), "equipping starts a small bounce")
	Main.Access.calm = false
	for hz: int in [15, 30, 60]:
		c.reset_motion()
		for i in ceili(hz * 0.25):
			c.drive(0.5, 15.0, true, 1.0 / hz)
			_expect(c._swing.length() <= 8.001, "boar travel exceeds eight degrees")
		_expect(c._swing.x < -4.0 and c._swing.y < -1.0, "boar nods and leans at %d FPS" % hz)
		for i in 2 * hz:
			c.drive(0.0, 0.0, false, 1.0 / hz)
		_expect(c._swing.length() < 0.02, "boar settles after the stop")
	c.drive(1.0, 15, true, 0.1)
	car.relocated.emit()
	_expect(c._swing == Vector2.ZERO and c._velocity == Vector2.ZERO, "relocating resets the spring")
	Main.Access.calm = true
	c.drive(1.0, 15, true, 0.1)
	_expect(c._swing == Vector2.ZERO, "Calm keeps the boar still")
	Main.Access.calm = calm


## The mesh of the car's light on the road is built when the view changes, not in every frame of it.
func _same_lamps(cam: Camera3D, sun: DirectionalLight3D, car: Car) -> void:
	var eyes := EyeView.new()
	var town := Paints.new()
	town.building_material.shader = load(GpuQuirks.BUILDING)
	town.flat_material.shader = load(GpuQuirks.GROUND)
	car.lift_beams(false)
	var from_above := car._night_beams.mesh
	var low: Mesh = null
	for i in 4:
		eyes.release(cam, sun)
		eyes.yaw_now(FollowCamera.VIEW_HIGH, 0.0, 0.0)
		eyes.place(cam, sun, car, FollowCamera.VIEW_HIGH, 0.0, 2, 1.0)
		eyes.clear_trees(town, Vector3.ZERO)
		if i == 0:
			low = car._night_beams.mesh
		_expect(car._low_lens and car._night_beams.mesh == low, "behind the car the light on the road is built anew in frame %d" % i)
	for i in 2:
		eyes.release(cam, sun)
		eyes.clear_trees(town, Vector3.ZERO)
		_expect(not car._low_lens, "from above the light on the road keeps the low view's shape")
	_expect(low != from_above, "the low view's light on the road is the one from above")


## Behind the car the ground and the houses draw with the see-through tests left out (GpuQuirks.street_shader:
## the ghost, the deck ghost and the tunnel cut never open there, but every pixel paid for them), for today's GPUs and the
## old Adreno's copies; with the lens off they have their own shaders back, holes and all.
func _street_shaders(eyes: EyeView, cam: Camera3D, sun: DirectionalLight3D, car: Car) -> void:
	var hidden := SubViewport.new()
	root.add_child(hidden)
	LoadYield.warm_view = hidden
	for pair: Array in [[GpuQuirks.BUILDING, GpuQuirks.GROUND], [GpuQuirks.OLD_BUILDING, GpuQuirks.OLD_GROUND]]:
		var town := Paints.new()
		town.building_material.shader = load(pair[0])
		town.flat_material.shader = load(pair[1])
		await eyes.prepare(town, true)
		eyes.place(cam, sun, car, FollowCamera.VIEW_HIGH, 0.0, 2, 1.0)
		eyes.clear_trees(town, Vector3.ZERO)
		for m: ShaderMaterial in [town.building_material, town.flat_material]:
			var left := _without_guarded(m.shader.code)
			_expect(m.shader.code.contains("#define STREET_LENS\n"), "behind the car %s draws its street version" % [pair])
			for test: String in ["ghost_fade(", "tunnel_test("]:
				_expect(m.shader.code.contains(test) and not left.contains(test), "the street version of %s leaves %s out" % [pair, test])
		eyes.release(cam, sun)
		eyes.clear_trees(town, Vector3.ZERO)
		_expect(town.building_material.shader == load(pair[0]) and town.flat_material.shader == load(pair[1]), "from above %s have their holes back" % [pair])
	LoadYield.warm_view = null
	hidden.free()


## The middle of the see-through hole is clean (F, 2026-12-27): no shader the ghost cuts keeps a share of its pixels
## there. A kept share (it was 0.19, 3 pixels of each 4 x 4) read as stripes and dots over the street, and one
## shader keeping its own would hang specks of a sign or a deck in the hole of its house.
func _clean_hole() -> void:
	var kept := RegEx.create_from_string("(?i)\\b\\w*ghost_keep\\s*=\\s*([0-9.]+)")
	var found := 0
	for dir: String in ["res://shaders", "res://shaders/old_adreno", "res://shaders/blocks"]:
		for file in DirAccess.get_files_at(dir):
			if file.get_extension() not in ["gdshader", "gdshaderinc"]:
				continue
			for hit in kept.search_all(FileAccess.get_file_as_string(dir.path_join(file))):
				found += 1
				_expect(hit.get_string(1).to_float() == 0.0, "%s/%s keeps %s of the pixels in the see-through hole" % [dir, file, hit.get_string(1)])
	_expect(found > 0, "the see-through hole's kept share is found in the shaders")


## The switch to the view from behind never compiles its shaders on the spot (it stopped the Galaxy A56 for
## 7.7 s, 2026-12-25): a launch that starts in the view from above does nothing for them and a switch keeps the
## shaders from above; one that starts behind the car draws each once at the loading bar, and the view takes them.
func _no_stop(cam: Camera3D, sun: DirectionalLight3D, car: Car) -> void:
	var town := Paints.new()
	town.building_material.shader = load(GpuQuirks.BUILDING)
	town.flat_material.shader = load(GpuQuirks.GROUND)
	var drawn: Array[String] = []
	for m: ShaderMaterial in [town.building_material, town.flat_material]:
		m.changed.connect(_note_shader.bind(weakref(m), drawn))
	var hidden := SubViewport.new()
	hidden.render_target_update_mode = SubViewport.UPDATE_DISABLED
	root.add_child(hidden)
	LoadYield.warm_view = hidden
	for low: bool in [false, true]:
		var eyes := EyeView.new()
		await eyes.prepare(town, low)
		_expect(drawn == ([] as Array[String]) if not low else drawn == (["lean", "own", "lean", "own"] as Array[String]),
				"the launch %s the shaders of the view from behind (%s)" % ["gets ready" if low else "leaves alone", drawn])
		_expect((hidden.render_target_update_mode == SubViewport.UPDATE_ONCE) == low, "the hidden city is drawn in them: %s" % low)
		eyes.place(cam, sun, car, FollowCamera.VIEW_HIGH, 0.0, 2, 1.0)
		eyes.clear_trees(town, Vector3.ZERO)
		for m: ShaderMaterial in [town.building_material, town.flat_material]:
			_expect(m.shader.code.contains("#define STREET_LENS") == low, "the switch draws with shaders that are ready (started in the view: %s)" % low)
		eyes.release(cam, sun)
		eyes.clear_trees(town, Vector3.ZERO)
		drawn.clear()
	LoadYield.warm_view = null
	hidden.free()


func _note_shader(material: WeakRef, drawn: Array[String]) -> void:
	drawn.append("lean" if (material.get_ref() as ShaderMaterial).shader.code.contains("#define STREET_LENS") else "own")


## A shader's code as a pass with STREET_LENS defined reads it.
func _without_guarded(code: String) -> String:
	var out := PackedStringArray()
	var stack: Array[bool] = []
	for line in code.split("\n"):
		if line.begins_with("#if"):
			stack.append(line.strip_edges() != "#ifndef STREET_LENS")
		elif line.begins_with("#else"):
			if not stack.is_empty():
				stack[-1] = not stack[-1]
		elif line.begins_with("#endif"):
			stack.pop_back()
		elif not stack.has(false):
			out.append(line)
	return "\n".join(out)


## A fresh install starts Behind. Loading an existing file preserves its view, pitch and bytes.
func _saves() -> void:
	var dir := OS.get_user_data_dir().path_join("check_camera")
	DirAccess.make_dir_recursive_absolute(dir)
	var cases: Array = [[40.0, FollowCamera.VIEW_NORMAL], [50.0, FollowCamera.VIEW_NORMAL], [45.0, FollowCamera.VIEW_NORMAL]]
	for mode: int in range(FollowCamera.VIEW_NORMAL, FollowCamera.VIEW_HIGH + 1):
		cases.append([FollowCamera.DEFAULT_PITCH, mode])
	for c: Array in cases:
		var path := dir.path_join("settings.cfg")
		var cfg := ConfigFile.new()
		cfg.set_value("display", "pitch", c[0])
		cfg.set_value("display", "camera_view", c[1])
		cfg.set_value("display", "camera_above", FollowCamera.VIEW_RISING)
		cfg.save(path)
		var before := FileAccess.get_file_as_bytes(path)
		var s := Settings.new()
		s.path = path
		s.load_file()
		var above: int = FollowCamera.VIEW_NORMAL if c[1] == FollowCamera.VIEW_NORMAL else FollowCamera.VIEW_RISING
		_expect(s.camera_view == c[1] and s.camera_above == above and is_equal_approx(s.pitch, c[0]),
				"a save with view %d at %.0f degrees keeps it (got %d at %.0f)" % [c[1], c[0], s.camera_view, s.pitch])
		_expect(s.camera_offer_pending == (c[1] == FollowCamera.VIEW_NORMAL and c[0] == FollowCamera.DEFAULT_PITCH)
				and FileAccess.get_file_as_bytes(path) == before, "only a file at standard Classic is asked, and load writes nothing")
		DirAccess.remove_absolute(path)
	var fresh := Settings.new()
	_expect(fresh.camera_view == FollowCamera.VIEW_HIGH and FollowCamera.camera_row(fresh.camera_view, fresh.pitch) == 2
			and not fresh.camera_offer_pending, "a fresh install starts Behind without the migration question")
	_expect(is_equal_approx(fresh.view, FollowCamera.START_VIEW), "a fresh install starts at the start zoom")
	# A save still on the old 40 m start moves to the new one once; a zoom picked since then stays.
	for c: Array in [[40.0, 0, FollowCamera.START_VIEW], [40.0, Settings.VIEW_DEFAULT, 40.0], [35.0, 0, 35.0], [20.0, 0, 20.0]]:
		var pathv := dir.path_join("settings.cfg")
		var cfgv := ConfigFile.new()
		cfgv.set_value("display", "view", c[0])
		if int(c[1]) > 0:
			cfgv.set_value("display", "view_default", c[1])
		cfgv.save(pathv)
		var sv := Settings.new()
		sv.path = pathv
		sv.load_file()
		_expect(is_equal_approx(sv.view, c[2]), "a save at %.0f m (view_default %d) loads at %.0f, want %.0f" % [c[0], c[1], sv.view, c[2]])
		DirAccess.remove_absolute(pathv)
	# A save from before the views had a key keeps the classic view, and its zoom.
	var path0 := dir.path_join("settings.cfg")
	var cfg0 := ConfigFile.new()
	cfg0.set_value("display", "pitch", 30.0)
	cfg0.set_value("display", "view", 65.0)
	cfg0.save(path0)
	var old := Settings.new()
	old.path = path0
	old.load_file()
	_expect(old.camera_view == FollowCamera.VIEW_NORMAL and is_equal_approx(old.view, 65.0) and old.camera_offer_pending,
			"an old save with no camera key keeps Classic at 65 m until answered")
	cfg0.set_value("display", "view", 125.0)
	cfg0.save(path0)
	old.load_file()
	_expect(is_equal_approx(old.view, FollowCamera.VIEWS[-1]), "a save at the old 125 m loads at the widest step")
	DirAccess.remove_absolute(path0)


## main.gd asks follow_camera.gd for the pitch, the speed zoom and the shadow's widest view, and the
## phone bench measures the classic view.
func _wiring() -> void:
	var main := FileAccess.get_file_as_string("res://scripts/main.gd")
	_expect(main.contains("fcam.pitch_now(camera_pitch)"), "main.gd _view_pitch asks fcam.pitch_now")
	_expect(main.contains("fcam.speed_zoom(view, speed,"), "main.gd's speed zoom is fcam.speed_zoom")
	_expect(main.contains("fcam.widest(base_size, top_down)"), "main.gd _camera_far knows the rising chase's widest view")
	_expect(main.contains("fcam.fly_step(dt)"), "main.gd flies the rising chase's own angle")
	_expect(main.contains("top_down = fcam.set_mode(FollowCamera.VIEW_NORMAL)"), "the phone bench measures the classic view")
	_expect(main.contains("func _update_camera(dt: float) -> void:\n\teyes.release(cam, sun, true)"),
			"main.gd releases the street lens before any other camera places its picture")
	_expect(not main.contains("top_down = mode == FollowCamera.VIEW_TOP_DOWN"), "_set_view goes through fcam.set_mode")
