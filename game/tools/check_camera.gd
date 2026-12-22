extends SceneTree
## The rising chase (follow_camera.gd VIEW_RISING, camera rework F 2026-12-05): players said the 30°
## view made driving hard because what is ahead comes too late, and the top-down view lost where the
## car points (0 of 7 players who tried it kept it). The rising chase sits at 30° at a crawl and
## rises to 50° with speed, the view widening by the sight rule so ~2.8 s of road shows ahead.
## Cases: the angle's curve, the sight rule at speed, the rate limits (no snap), a dab of the brake
## not dropping the view, the cap, classic's old speed zoom unchanged, the Obraz row's mapping, the
## old 40°/50° saves moving to the rising chase once, and main.gd's wiring.
##   godot --headless --path game --script res://tools/check_camera.gd

const FollowCamera := preload("res://scripts/follow_camera.gd")
const Settings := preload("res://scripts/settings.gd")
const Main := preload("res://scripts/main.gd")
const SectorStreamer := preload("res://scripts/sector_streamer.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const Hud := preload("res://scripts/hud.gd")


class LookGame extends Main:
	func _ready() -> void:
		pass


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
	cam.set_mode(FollowCamera.VIEW_NORMAL)
	_expect(is_equal_approx(cam.pitch_now(-40.0), -40.0), "classic keeps the player's angle")

	# Classic's speed zoom is the old one: a quarter of the view at top speed, the share of it below.
	cam.set_mode(FollowCamera.VIEW_NORMAL)
	_expect(is_equal_approx(_drive(cam, 108.0, 0.1), 65.0 * FollowCamera.SPEED_ZOOM), "classic: +25 % at top speed")
	_expect(is_equal_approx(_drive(cam, 54.0, 0.1), 65.0 * FollowCamera.SPEED_ZOOM * 0.5), "classic: +12.5 % at half speed")
	_expect(is_equal_approx(_drive(cam, 108.0, 0.1, true), 65.0 * FollowCamera.TOP_DOWN_ZOOM), "top-down: +50 % at top speed")
	_expect(is_equal_approx(cam.widest(65.0, false), 65.0 * (1.0 + FollowCamera.SPEED_ZOOM)), "classic's widest view for the shadow")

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
	for start: float in [FollowCamera.VIEWS[0], FollowCamera.START_VIEW]:
		cam.set_mode(FollowCamera.VIEW_RISING)
		var zs := 0.0
		for i in 600:
			zs = cam.speed_zoom(start, 108.0 / 3.6, 30.0, false, 1.0 / 60.0)
		var seen := (start + zs) * FollowCamera.SIGHT_SHARE / sin(deg_to_rad(cam.rise)) / (108.0 / 3.6)
		_expect(seen >= 1.4, "a %.0f m start shows %.2f s of road at 108 km/h (want 1.4)" % [start, seen])
		_expect(start + zs <= start * (1.0 + FollowCamera.SIGHT_CAP) + 0.001, "a %.0f m start widens to %.0f m at most" % [start, start + zs])
		_expect(is_equal_approx(cam.widest(start, false), start * (1.0 + FollowCamera.SIGHT_CAP_FAST)), "the shadow knows a %.0f m start's widest" % start)
	_expect(FollowCamera.VIEWS.has(FollowCamera.START_VIEW) and FollowCamera.VIEWS.find(FollowCamera.START_VIEW) == 1,
			"the start view has one closer step and the rest wider")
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

	# Obraz's row: 0 Klasyczna (30°), 1 Wznosząca; DEV views and test angles light none.
	_expect(is_equal_approx(FollowCamera.angle_of(false, 0), FollowCamera.DEFAULT_PITCH), "Klasyczna is the 30 degree view")
	_expect(FollowCamera.view_of(FollowCamera.angle_of(false, 1)) == FollowCamera.VIEW_RISING, "Wznosząca is the rising chase")
	_expect(FollowCamera.view_of(FollowCamera.angle_of(true, FollowCamera.TEST_PITCHES.size())) == FollowCamera.VIEW_TOP_DOWN,
			"DEV's step past the last angle is still the top-down view")
	_expect(FollowCamera.camera_row(FollowCamera.VIEW_NORMAL, 30.0) == 0, "Klasyczna lit at 30 degrees")
	_expect(FollowCamera.camera_row(FollowCamera.VIEW_RISING, 30.0) == 1, "Wznosząca lit")
	_expect(FollowCamera.camera_row(FollowCamera.VIEW_NORMAL, 45.0) == -1, "a DEV test angle lights none")
	_expect(FollowCamera.camera_row(FollowCamera.VIEW_TOP_DOWN, 30.0) == -1, "the top-down lights none")

	_shadow_coverage()
	_saves()
	_wiring()
	_lead_trial()
	_finish.call_deferred(size)


func _shadow_coverage() -> void:
	var cam := FollowCamera.new()
	cam.set_mode(FollowCamera.VIEW_RISING)
	var distance := Main.CAMERA_DISTANCE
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
	var distance := Main.CAMERA_DISTANCE
	var depth := cam.shadow_depth(height, widest, aspect, pitch, distance, distance, clearance, true)
	return Vector3(height * aspect, height, depth).length()


## DEV „Czucie jazdy" ahead (F 2026-12-13, FollowCamera.TRIAL_LEAD_RATE): the stock hatch's launch on
## the 6 s curve at the start view; the trial's look-ahead is ahead of today's from 70 km/h (Astra's
## 3-4 m), never past LEAD_MAX, and braking hard from 90 km/h the view never slides back (focus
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
		cam.lead_rate = rate
		var v := 0.0
		var marks := {}
		var most := 0.0
		for k in 600:
			v += float(PullCurve.pull(float(PullCurve.A0), float(PullCurve.P), v, top)) * dt
			var lead: Vector3 = cam.lead_step(fwd * v, top, size, dt, fwd)
			most = maxf(most, lead.length())
			for kmh: int in [50, 70, 90]:
				if not marks.has(kmh) and v * 3.6 >= kmh:
					marks[kmh] = lead.dot(fwd)
		_expect(most <= FollowCamera.LEAD_MAX * size + 0.001, "lead trial %.3f: look-ahead %.1f m stays inside LEAD_MAX" % [rate, most])
		var pos := 0.0
		var focus := pos + cam.lead.dot(fwd)
		var back := 0.0
		while v > 0.0:
			v = maxf(v - 9.0 * dt, 0.0)
			pos += v * dt
			var lead2: Vector3 = cam.lead_step(fwd * v, top, size, dt, fwd)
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


func _finish(size: float) -> void:
	await _cancel_look()
	if _problems == 0:
		print("check_camera: OK (30-50 degrees, %.0f m wide at 100 km/h, sight rule, rates, Obraz row, saves)" % size)
	quit(0 if _problems == 0 else 1)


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


## Saves: Obraz's old 40° and 50° (players who wanted more road ahead) start on the rising chase once;
## 30° and a new save stay classic; a choice saved since stays.
func _saves() -> void:
	var dir := OS.get_user_data_dir().path_join("check_camera")
	DirAccess.make_dir_recursive_absolute(dir)
	for c: Array in [[40.0, false, FollowCamera.VIEW_RISING, 30.0], [50.0, false, FollowCamera.VIEW_RISING, 30.0],
			[30.0, false, FollowCamera.VIEW_NORMAL, 30.0], [45.0, false, FollowCamera.VIEW_NORMAL, 45.0],
			[40.0, true, FollowCamera.VIEW_NORMAL, 40.0]]:
		var path := dir.path_join("settings.cfg")
		var cfg := ConfigFile.new()
		cfg.set_value("display", "pitch", c[0])
		cfg.set_value("display", "camera_view", FollowCamera.VIEW_NORMAL)
		if c[1]:
			cfg.set_value("display", "camera_default", 1)
		cfg.save(path)
		var s := Settings.new()
		s.path = path
		s.load_file()
		_expect(s.camera_view == c[2] and is_equal_approx(s.pitch, c[3]),
				"a save at %.0f degrees%s loads as view %d at %.0f (got %d at %.0f)" % [c[0], " (since the rework)" if c[1] else "", c[2], c[3], s.camera_view, s.pitch])
		DirAccess.remove_absolute(path)
	var fresh := Settings.new()
	_expect(fresh.camera_view == FollowCamera.VIEW_RISING, "a fresh install starts on the rising chase (build 20)")
	_expect(is_equal_approx(fresh.view, FollowCamera.START_VIEW), "a fresh install starts at the 40 m view (build 20)")
	# A save from before the views had a key keeps the classic view, and its zoom.
	var path0 := dir.path_join("settings.cfg")
	var cfg0 := ConfigFile.new()
	cfg0.set_value("display", "pitch", 30.0)
	cfg0.set_value("display", "view", 65.0)
	cfg0.save(path0)
	var old := Settings.new()
	old.path = path0
	old.load_file()
	_expect(old.camera_view == FollowCamera.VIEW_NORMAL and is_equal_approx(old.view, 65.0), "an old save keeps classic at 65 m (got %d at %.0f)" % [old.camera_view, old.view])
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
	_expect(not main.contains("top_down = mode == FollowCamera.VIEW_TOP_DOWN"), "_set_view goes through fcam.set_mode")
