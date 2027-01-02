extends SceneTree
## The rising chase (follow_camera.gd VIEW_RISING, camera rework F 2026-12-05): players said the 30°
## view made driving hard because what is ahead comes too late, and the top-down view lost where the
## car points (0 of 7 players who tried it kept it). The rising chase sits at 30° at a crawl and
## rises to 50° with speed, the view widening by the sight rule so ~2.8 s of road shows ahead.
## Cases: the angle's curve, the sight rule at speed, the rate limits (no snap), a dab of the brake
## not dropping the view, the cap, classic's small pull-back at high speed (F 2026-12-27, `_pull_back`), the Obraz row's mapping, only
## the player's own choice turning the rising chase on (F 2026-12-22), and main.gd's wiring.
##   godot --headless --path game --quit-after 6000 --script res://tools/check_camera.gd -- --nosave
##   Add --steady-only for the street-view regressions, or --mount-only for the live physics mount.

const Fakes := preload("res://tools/fakes.gd")
const ViewGraphics := preload("res://scripts/view_graphics.gd")
const FollowCamera := preload("res://scripts/follow_camera.gd")
const Settings := preload("res://scripts/settings.gd")
const Main := preload("res://scripts/main.gd")
const SectorStreamer := preload("res://scripts/sector_streamer.gd")
const BlockCity := preload("res://scripts/block_city.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const Hud := preload("res://scripts/hud.gd")
const Bubbles := preload("res://scripts/bubbles.gd")
const TargetRoute := preload("res://scripts/target_route.gd")
const Messages := preload("res://scripts/messages.gd")
const EyeView := preload("res://scripts/eye_view.gd")
const ViewSteady := preload("res://scripts/view_steady.gd")
const GpuQuirks := preload("res://scripts/gpu_quirks.gd")
const Car := preload("res://scripts/car.gd")
const Models := preload("res://scripts/models.gd")
const Tiers := preload("res://scripts/tiers.gd")
const BusTour := preload("res://scripts/bus_tour.gd")
const Weather := preload("res://scripts/weather.gd")
const PlayAsPlayer := preload("res://tools/play_as_player.gd")
const FrontStage := preload("res://tools/front_stage.gd")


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
	var deck_from := -INF
	var tunnel_z := -INF  ## a tunnel under everything north of it
	var building_material := ShaderMaterial.new()
	var leaf_material: ShaderMaterial
	var cut_materials: Array[ShaderMaterial] = []
	var fade_materials: Array[ShaderMaterial] = []
	var marks_material: ShaderMaterial
	func _init(at: float) -> void:
		top = at
	func _decks_at(_x: float, z: float, _feet = null, _skip_rail := false) -> PackedFloat32Array:
		return PackedFloat32Array([top]) if z >= deck_from else PackedFloat32Array()
	func in_tunnel(_x: float, z: float, _y: float) -> bool:
		return z < tunnel_z
	func ghost_extras() -> Array:
		return []
	func ghost_ads() -> ShaderMaterial:
		return null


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


## The camera behind the car (`follow_street`) keeps the road after a street corner in the picture, stays calm in a
## lane, and a hit that throws the car round doesn't whip it.
func _street_turns() -> void:
	var dt := 1.0 / 60.0
	for spin: float in [40.0, 70.0, 110.0]:
		var cam := FollowCamera.new()
		var yaw := 0.0
		var heading := 0.0
		var late := 0.0
		var past := 0.0
		for i in 240:
			var rate := spin if heading < 90.0 else 0.0
			heading = minf(heading + rate * dt, 90.0)
			yaw = cam.follow_street(yaw, heading, rate, dt)
			late = maxf(late, heading - yaw)
			past = maxf(past, yaw - 90.0)
		_expect(late < 15.0, "behind the car: a corner at %.0f degrees/s leaves the camera %.1f degrees back" % [spin, late])
		_expect(past < 3.0 and absf(yaw - 90.0) < 1.5, "behind the car: it stops behind the car, %.1f degrees past" % past)
	var calm := FollowCamera.new()
	var thrown := FollowCamera.new()
	var old := FollowCamera.new()
	var at := Vector3.ZERO
	var most := Vector3.ZERO
	for i in 180:
		var phase := TAU * 1.2 * i * dt
		var was := at
		at.x = calm.follow_street(at.x, 2.5 * sin(phase), 2.5 * TAU * 1.2 * cos(phase), dt)
		at.y = old.follow_yaw(at.y, 2.5 * sin(phase), 10.0, false, false, 0.0, 0.0, dt)
		at.z = thrown.follow_street(at.z, 120.0, 0.0, dt)
		most = most.max((at - was).abs() / dt)
	_expect(most.x < most.y * 1.5, "behind the car: a thumb's small corrections turn the picture at %.1f degrees/s (%.1f from above)" % [most.x, most.y])
	_expect(most.z <= FollowCamera.MAX_TURN + 0.1, "behind the car: a hit turns the picture at most %.0f degrees/s" % most.z)


func _init() -> void:
	Engine.physics_ticks_per_second = PHYSICS_FPS
	_front_stage_output()
	if "--steady-only" in OS.get_cmdline_user_args() or "--mount-only" in OS.get_cmdline_user_args():
		_finish.call_deferred(0.0)
		return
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

	_street_turns()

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


func _resume_cut() -> void:
	var game := LookGame.new()
	game.process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(game)
	game.car = Car.new()
	game.add_child(game.car)
	game.follow = true
	game.fcam.set_mode(FollowCamera.VIEW_TOP_FOLLOW)
	game._spawn = Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(10, 0, 20))
	game._resume_yaw = -PI / 2.0
	for mode: String in ["normal", "yaw", "shots", "bench", "probe"]:
		game.flags._flag_yaw = mode == "yaw"
		game.shots.assign([60] if mode == "shots" else [])
		game.flags.bench = mode == "bench"
		game.flags.probe = mode == "probe"
		game.cam_yaw = 45.0
		game.cam_yaw_target = 45.0
		game._put_at_resume()
		var yaw := rad_to_deg(game.car.rotation.y) if mode == "normal" else 45.0
		_expect(game.cam_focus.is_equal_approx(game.car.global_position) and is_equal_approx(game.cam_yaw, yaw)
				and is_equal_approx(game.cam_yaw_target, yaw), "resume aligns the overhead camera and preserves test views (%s)" % mode)
	game.shots.clear()
	game.free()


## Preview output can fail before rendering, or when a particular image is written.
func _front_stage_output() -> void:
	var path := "user://check_camera_front_stage_%d" % OS.get_process_id()
	var file := FileAccess.open(path, FileAccess.WRITE)
	_expect(file != null, "front preview output fixture can create its placeholder file")
	if file == null:
		return
	file.store_string("keep")
	file.close()
	var image := Image.create_empty(1, 1, false, Image.FORMAT_RGB8)
	_expect(FrontStage.prepare_output("") != OK, "front preview requires an output directory")
	_expect(FrontStage.prepare_output(path) != OK, "front preview refuses a file as its output directory")
	var print_errors := Engine.print_error_messages
	Engine.print_error_messages = false  # The PNG saver logs the expected error below.
	var refused := FrontStage.write_picture(image, path.path_join("day-fixture.png"))
	Engine.print_error_messages = print_errors
	_expect(refused != OK, "front preview propagates a failed PNG write")
	_expect(FileAccess.get_file_as_string(path) == "keep", "front preview preserves a refused destination")
	DirAccess.remove_absolute(path)
	var png := path + ".png"
	_expect(FrontStage.prepare_output("user://") == OK and FrontStage.write_picture(image, png) == OK
			and not Image.load_from_file(png).is_empty(), "front preview writes a decodable PNG to a valid destination")
	DirAccess.remove_absolute(png)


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


## A street with one house (30 m tall, z -60 to -40) and, with `tree`, a crown.
class Street extends Fakes.FlatMap:
	var tree := Vector2.INF

	func roof_height(x: float, z: float) -> float:
		return 30.0 if absf(x - 20.0) < 8.0 and z > -60.0 and z < -40.0 else 0.0

	func crown_covers(x: float, y: float, z: float) -> bool:
		return y > 2.0 and y < 9.0 and Vector2(x, z).distance_to(tree) < 3.0


## What the driver sees from behind the car: the way to the eye counts, not the roofs under an overhead ray. A house
## past the eye hides nothing, one between does, and so does a crown that isn't right before the lens.
func _street_sight() -> void:
	var fcam := FollowCamera.new()
	var lens := Camera3D.new()
	root.add_child(lens)
	lens.global_position = Vector3(0.0, 6.5, 11.5)
	var street := Street.new()
	var car := Vector3.ZERO
	var rows := [["down the open street", Vector3(0.0, 0.0, -100.0), Vector2.INF, true],
			["beside the house's front", Vector3(8.0, 0.0, -50.0), Vector2.INF, true],
			["behind the house", Vector3(24.0, 0.0, -66.0), Vector2.INF, false],
			["behind a crown", Vector3(0.0, 0.0, -60.0), Vector2(0.0, -40.0), false],
			["with a crown right before the lens", Vector3(0.0, 0.0, -60.0), Vector2(0.0, 0.0), true]]
	for row: Array in rows:
		street.tree = row[2]
		_expect(fcam.shows(street, lens, car, row[1], 1.0) == bool(row[3]), "seen from behind the car %s: want %s" % [row[0], row[3]])
	street.tree = Vector2.INF
	# From above the same place in front of the house stays behind its roof, as before.
	var above := Camera3D.new()
	above.projection = Camera3D.PROJECTION_ORTHOGONAL
	above.size = 60.0
	root.add_child(above)
	above.look_at_from_position(Vector3(20.0, 60.0, 20.0), Vector3(20.0, 0.0, -66.0), Vector3.UP)
	_expect(not fcam.shows(street, above, Vector3(0.0, 0.0, 200.0), Vector3(20.0, 0.0, -62.0), 1.0), "from above a roof still hides the street behind it")
	lens.queue_free()
	above.queue_free()
	street.free()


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


const PHYSICS_FPS := 60
const KICK_TICK := 100
const UNSTICK_TICK := 137
const UP_TICK := 181
const DOWN_TICK := 221
const BOUNCE_TICK := 261
const SLOPE_TICK := 300
const STEADY_RATES := [[1.0 / 30.0], [1.0 / 60.0], [1.0 / 120.0], [0.005, 0.034, 0.012, 0.065, 0.008, 0.027]]


## Use the real interpolation and sprung body, injecting repeatable single-tick
## responses where collisions, a kerb or a throttle change would set them.
class MountCar extends Car:
	var ticks := 0

	func _physics_process(dt: float) -> void:
		ticks += 1
		forward_speed = 18.0 if ticks < KICK_TICK else -0.73
		yaw_rate = 0.7 if ticks >= 30 and ticks < 75 else 0.0
		if ticks >= KICK_TICK - 4 and ticks < KICK_TICK + 14:
			yaw_rate = 0.12
		rotate_y(yaw_rate * dt)
		position -= basis.z * 18.0 * dt
		position.y = 0.12 * sin(ticks * 0.1) if ticks < 76 else 0.12 * sin(7.5)
		if ticks == KICK_TICK:
			rotate_y(deg_to_rad(21.0))
			kicks += 1
		if ticks == UNSTICK_TICK:
			rotate_y(deg_to_rad(-51.0))
			unsticks += 1
		if ticks >= UP_TICK and ticks < DOWN_TICK:
			position.y += 0.14
		if ticks in [UP_TICK, DOWN_TICK, BOUNCE_TICK]:
			_bounce = KERB_BOUNCE
		if ticks >= SLOPE_TICK:
			position.y += 0.039 * (ticks - SLOPE_TICK)
		nose_load = 0.8 if ticks >= 50 and ticks < 70 else 0.0
		_body_spring(forward_speed, dt)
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
	# A dynamic call can measure the legacy camera's control yaw from its pose.
	var eyes: Variant = EyeView.new()
	var chase := EyeView.new()
	var trail := FollowCamera.new()
	trail.set_mode(trail.VIEW_HIGH, trail.VIEW_NORMAL)
	var f := FollowCamera.new()
	f.set_mode(f.VIEW_CABIN, f.VIEW_NORMAL)
	var mount_error := Vector3.ZERO
	var clean_error := 0.0
	var slope_error := 0.0
	var height_error := 0.0
	var control_error := 0.0
	var clean_yaw := 0.0
	var lag := 0.0
	var behind := 0.0
	var count := 0
	var kick_rate := 0.0
	var unstick_rate := 0.0
	var kick_end := 0.0
	var unstick_end := 0.0
	var zoom_rate := 0.0
	var kerb_rates := Vector3.ZERO
	var before := Vector3.ZERO  # shown yaw, eye Y, FOV
	while car.ticks < SLOPE_TICK + 40:
		await process_frame
		var dt := cam.get_process_delta_time()
		var chassis := car.get_global_transform_interpolated()
		var body := car.inside().get_global_transform_interpolated()
		var raw := rad_to_deg(chassis.basis.get_euler().y)
		eyes.release(cam, sun, true)
		var control: Variant = eyes.drive(f, cam, sun, car, Tiers.LOW, dt, null, null)
		var picture := cam.global_transform
		var shown := rad_to_deg(picture.basis.get_euler().y)
		var now := Vector3(shown, picture.origin.y, cam.fov)
		if car.ticks < 12 or dt <= 0.0:
			before = now
			continue
		var mesh: MeshInstance3D = eyes._cabin._shell
		var eye: Vector3 = eyes._cabin.eye
		var shell := mesh.get_global_transform_interpolated() if mesh.is_physics_interpolated_and_enabled() else mesh.global_transform
		var target := shell * Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-EyeView.CABIN_DOWN)), eye)
		mount_error.x = maxf(mount_error.x, target.origin.distance_to(picture.origin))
		mount_error.y = maxf(mount_error.y, rad_to_deg(target.basis.y.angle_to(picture.basis.y)))
		mount_error.y = maxf(mount_error.y, rad_to_deg(target.basis.z.angle_to(picture.basis.z)))
		var marker := target * Vector3(0, 0, -0.5)
		mount_error.z = maxf(mount_error.z, cam.unproject_position(marker).distance_to(Vector2(vp.size) * 0.5))
		var turn_error := absf(wrapf(shown - raw, -180.0, 180.0))
		var body_yaw := rad_to_deg(shell.basis.get_euler().y)
		if car.ticks < KICK_TICK:
			clean_error = maxf(clean_error, body.origin.distance_to(shell.origin))
			clean_yaw = maxf(clean_yaw, absf(wrapf(body_yaw - rad_to_deg(body.basis.get_euler().y), -180.0, 180.0)))
		control_error = maxf(control_error, absf(wrapf(float(control if control != null else shown) - raw, -180.0, 180.0)))
		height_error = maxf(height_error, absf(shell.origin.y - chassis.origin.y))
		var yaw_rate := absf(wrapf(now.x - before.x, -180.0, 180.0)) / dt
		if car.ticks >= KICK_TICK and car.ticks < UNSTICK_TICK:
			kick_rate = maxf(kick_rate, yaw_rate)
			if car.ticks >= KICK_TICK + 24:
				kick_end = maxf(kick_end, turn_error)
		elif car.ticks >= UNSTICK_TICK and car.ticks < UP_TICK:
			unstick_rate = maxf(unstick_rate, yaw_rate)
			if car.ticks >= UNSTICK_TICK + 31:
				unstick_end = maxf(unstick_end, turn_error)
		var rise := absf(now.y - before.y) / dt
		if car.ticks >= UP_TICK and car.ticks < DOWN_TICK:
			kerb_rates.x = maxf(kerb_rates.x, rise)
		elif car.ticks >= DOWN_TICK and car.ticks < BOUNCE_TICK:
			kerb_rates.y = maxf(kerb_rates.y, rise)
		elif car.ticks >= BOUNCE_TICK and car.ticks < SLOPE_TICK:
			kerb_rates.z = maxf(kerb_rates.z, rise)
		if car.ticks >= SLOPE_TICK + 24:
			slope_error = maxf(slope_error, absf(shell.origin.y - body.origin.y))
		zoom_rate = maxf(zoom_rate, absf(now.z - before.z) / dt)
		before = now
		lag = maxf(lag, car.global_position.distance_to(chassis.origin))
		eyes.release(cam, sun, true)
		chase.drive(trail, cam, sun, car, Tiers.LOW, dt, null, null)
		var high := cam.global_transform
		var away := Vector3(high.basis.z.x, 0, high.basis.z.z).normalized()
		var offset := high.origin - chassis.origin - away * EyeView.HIGH_BACK
		behind = maxf(behind, Vector2(offset.x, offset.z).length())
		chase.release(cam, sun)
		count += 1
	print("mount %d frames: eye-shell %.4f mm %.4f deg %.4f px, clean %.4f mm %.4f deg, Behind XZ %.4f mm" % [
			count, mount_error.x * 1000, mount_error.y, mount_error.z, clean_error * 1000, clean_yaw, behind * 1000])
	print("Inside: kick %.2f deg/s, unstick %.2f deg/s, control error %.4f deg, kerb up/down/bounce %.3f/%.3f/%.3f m/s, slope %.3f mm, zoom %.2f deg/s" % [
			kick_rate, unstick_rate, control_error, kerb_rates.x, kerb_rates.y, kerb_rates.z, slope_error * 1000, zoom_rate])
	_expect(count > 0 and lag > 0.001, "mount: test needs physics interpolation and a moving car")
	_expect(clean_error < 0.0005 and clean_yaw < 0.01, "mount: clean cabin follows the sprung body")
	_expect(mount_error.x < 0.0005 and mount_error.y < 0.01 and mount_error.z < 0.5, "mount: camera moved relative to cabin")
	_expect(behind < 0.0005, "mount: chase fell behind interpolated car")
	_expect(kick_rate < 120.0 and kick_end < 0.5, "Inside kick: ease within 120 deg/s and settle within 0.4 s")
	_expect(unstick_rate < 160.0 and unstick_end < 0.5, "Inside unstick: ease the larger turn within 0.5 s")
	_expect(control_error < 0.001, "Inside control yaw is the interpolated chassis heading every frame")
	_expect(kerb_rates.x < 1.6 and kerb_rates.y < 1.6 and kerb_rates.z < 1.6, "Inside kerb: up, down and bounce stay within 1.6 m/s")
	_expect(slope_error < 0.02 and height_error < 0.16, "Inside height: bounded offset and no steady grade lag")
	_expect(zoom_rate <= 18.01, "Inside zoom: 18 deg/s or less")
	vp.free()


func _finish(size: float) -> void:
	_resume_cut()
	await _check_mount()
	if "--mount-only" in OS.get_cmdline_user_args():
		quit(0 if _problems == 0 else 1)
		return
	await _check_steady()
	if "--steady-only" in OS.get_cmdline_user_args():
		if _problems == 0:
			print("check_camera: OK (steady street views)")
		quit(0 if _problems == 0 else 1)
		return
	_shared_shot()
	await _cancel_look()
	await _street_views()
	_rain_motion()
	_camera_handoffs()
	if _problems == 0:
		print("check_camera: OK (30-50 degrees, %.0f m wide at 100 km/h, sight rule, rates, Obraz row, saves, street views)" % size)
	quit(0 if _problems == 0 else 1)


## Step the same sprung car with exact uneven render deltas. The mount test
## uses Godot's own interpolation, while this supplies the same tick fractions
## directly so a desktop timer or scheduler cannot change the uneven case.
func _uneven_seat(world: Node3D) -> void:
	var car := MountCar.new()
	car.collision_mask = 0
	world.add_child(car)
	car.set_physics_process(false)
	var period := 1.0 / PHYSICS_FPS
	var filter := ViewSteady.new()
	var previous := car.global_transform
	var body := car.inside().global_transform
	var previous_body := body
	var t := 0.0
	var frame := 0
	var steps: Array = STEADY_RATES[-1]
	var peaks := Vector3.ZERO
	filter.sample(0, previous, 0, 0, 0.0, 0.0, period)
	var last := Vector3(0.0, body.origin.y, filter.zoom(60.0, 0.0))
	while car.ticks < SLOPE_TICK + 40:
		var dt: float = steps[frame % steps.size()]
		frame += 1
		t += dt
		var tick := floori(t / period)
		while car.ticks < tick:
			previous = car.global_transform
			previous_body = body
			car._physics_process(period)
			body = car.inside().global_transform
			filter.sample(car.ticks, car.global_transform, car.kicks, car.unsticks, car._bounce, car.yaw_rate * period, period)
		var fraction := t / period - tick
		var chassis := previous.interpolate_with(car.global_transform, fraction)
		var sprung := previous_body.interpolate_with(body, fraction)
		var shown := filter.pose(sprung, chassis, sprung.origin.y - chassis.origin.y, fraction, period)
		var fov := filter.zoom(60.0 if tick < KICK_TICK else 56.0, dt)
		var sample := Vector3(rad_to_deg(shown.basis.get_euler().y), shown.origin.y, fov)
		if tick >= KICK_TICK and tick < UNSTICK_TICK:
			peaks.x = maxf(peaks.x, absf(sample.x - last.x) / dt)
		if tick >= UP_TICK and tick < SLOPE_TICK:
			peaks.y = maxf(peaks.y, absf(sample.y - last.y) / dt)
		peaks.z = maxf(peaks.z, absf(sample.z - last.z) / dt)
		last = sample
	print("Inside exact uneven steps: kick %.2f deg/s, kerb %.3f m/s, zoom %.2f deg/s" % [peaks.x, peaks.y, peaks.z])
	_expect(peaks.x < 120.0 and peaks.y < 1.6 and peaks.z <= 18.01, "Inside exact uneven kick, kerb and zoom rates")
	car.free()


## Count ray queries through the existing wall owner. A clear forward drive
## needs only the current pose, even when the car has nonzero speed.
class WallEyes extends EyeView:
	var queries := 0

	func _room(cam: Camera3D, car: Node3D, from: Vector3, reach: Vector3, back: float) -> float:
		queries += 1
		return super._room(cam, car, from, reach, back)


func _wall(parent: Node3D, x: float, z: float, height: float) -> void:
	var wall := StaticBody3D.new()
	wall.position = Vector3(x, height * 0.5, z + 0.25)
	wall.set_meta("solid", "building")
	var shape := BoxShape3D.new()
	shape.size = Vector3(12.0, height, 0.5)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	wall.add_child(collision)
	parent.add_child(wall)


func _check_steady() -> void:
	var vp := SubViewport.new()
	vp.own_world_3d = true
	root.add_child(vp)
	var world := Node3D.new()
	vp.add_child(world)
	var car := Car.new()
	car.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var cam := Camera3D.new()
	var sun := DirectionalLight3D.new()
	for node: Node3D in [car, cam, sun]:
		world.add_child(node)
	car.set_physics_process(false)
	var town := _decks(world, INF)
	_wall(world, 0.0, 15.4, 8.0)
	_wall(world, 0.0, 12.3, 5.1)
	_wall(world, 30.0, 18.0, 8.0)
	_wall(world, 90.0, 18.0, 8.0)
	await physics_frame
	await process_frame
	for steps: Array in STEADY_RATES:
		_steady_behind(car, cam, sun, town, steps)
	_uneven_seat(world)
	_steady_flights(car, cam, sun, town)
	_steady_cuts(car, cam, sun, town)
	vp.free()


## Run the same geometry at each picture cadence. The car is posed directly
## so the ray and deck measurements see exactly the supplied elapsed time.
func _steady_behind(car: Car, cam: Camera3D, sun: DirectionalLight3D, town: Decks, steps: Array) -> void:
	var eyes := WallEyes.new()
	var high := FollowCamera.VIEW_HIGH
	var label := "%d Hz" % roundi(1.0 / float(steps[0])) if steps.size() == 1 else "uneven"
	var index := 0
	var contraction := 0.0
	var early := 0.0
	var penetration := 0.0
	for lane: float in [0.0, 30.0]:
		eyes.release(cam, sun)
		eyes = WallEyes.new()
		var t := 0.0
		car.relocate(Transform3D(Basis.IDENTITY, Vector3(lane, 0.0, 0.0)))
		car.vel = Vector3.BACK * 5.0
		car.forward_speed = -5.0
		eyes.place(cam, sun, car, high, 0.0, Tiers.LOW, 0.0, town)
		var last := cam.global_position - car.position
		while t < (2.0 if lane == 0.0 else 3.36):
			var dt: float = steps[index % steps.size()]
			index += 1
			t += dt
			car.position += car.vel * dt
			eyes.release(cam, sun, true)
			eyes.place(cam, sun, car, high, 0.0, Tiers.LOW, dt, town)
			var offset := cam.global_position - car.position
			if lane == 0.0:
				contraction = maxf(contraction, last.distance_to(offset) / dt)
			else:
				var room := minf(EyeView.HIGH_BACK, 18.0 - car.position.z - EyeView.WALL_GAP)
				early = maxf(early, room - offset.z)
			last = offset
	eyes.release(cam, sun, true)
	car.position = Vector3(90.0, 0.0, 16.8)  # obstruction enters inside the lookahead in one frame
	eyes.place(cam, sun, car, high, 0.0, Tiers.LOW, float(steps[0]), town)
	penetration = maxf(0.0, cam.global_position.z - 18.0)
	eyes.release(cam, sun, true)
	car.relocate(Transform3D(Basis.IDENTITY, Vector3(60, 0, -5)))
	car.vel = Vector3.FORWARD * 7.0
	car.forward_speed = 7.0
	eyes.place(cam, sun, car, high, 0.0, Tiers.LOW, 0.0, town)
	eyes.queries = 0
	eyes.place(cam, sun, car, high, 0.0, Tiers.LOW, float(steps[0]), town)
	_expect(eyes.queries == 1, "%s straight forward casts only the current wall ray" % label)
	eyes.queries = 0
	eyes.place(cam, sun, car, high, 1.0, Tiers.LOW, float(steps[0]), town)
	_expect(eyes.queries == 4, "%s turning checks the three future wall poses" % label)
	car.relocate(Transform3D(Basis.IDENTITY, Vector3(60, 0, -5)))
	eyes.place(cam, sun, car, high, 0.0, Tiers.LOW, 0.0, town)

	town.top = 6.3
	town.deck_from = 14.0
	car.vel = Vector3.BACK * 7.0
	car.forward_speed = -7.0
	var first := Vector2.ZERO
	var above := 0.0
	var last_y := cam.global_position.y
	for leg in 2:
		var t := 0.0
		while t < 3.3:
			var dt: float = steps[index % steps.size()]
			index += 1
			t += dt
			car.position += car.vel * dt
			eyes.release(cam, sun, true)
			eyes.place(cam, sun, car, high, 0.0, Tiers.LOW, dt, town)
			var y := cam.global_position.y
			if first[leg] == 0.0 and absf(y - last_y) > 0.00001:
				first[leg] = absf(y - last_y)
			if cam.global_position.z >= town.deck_from:
				above = maxf(above, y - (town.top - EyeView.DECK_SLAB))
			last_y = y
		car.vel = -car.vel
		car.forward_speed = -car.forward_speed
	town.deck_from = -INF  # the slab is already directly over the lens
	eyes.release(cam, sun, true)
	eyes.place(cam, sun, car, high, 0.0, Tiers.LOW, float(steps[0]), town)
	above = maxf(above, cam.global_position.y - (town.top - EyeView.DECK_SLAB))
	eyes.release(cam, sun, true)
	town.top = INF
	car.relocate(Transform3D(Basis.IDENTITY, Vector3(60.0, 1.7, -5.0)))
	eyes.place(cam, sun, car, high, 0.0, Tiers.LOW, float(steps[0]), town)
	var reset := cam.global_position.distance_to(car.position + Vector3(0, EyeView.HIGH_UP, EyeView.HIGH_BACK))
	print("Behind %s: wall %.2f m/s, plain early %.3f m, sudden penetration %.3f mm, deck first %.1f/%.1f mm, above %.1f mm, relocate %.1f mm" % [
			label, contraction, early, penetration * 1000, first.x * 1000, first.y * 1000, above * 1000, reset * 1000])
	_expect(contraction < 12.0 and early < 1.0 and penetration < 0.001, "%s reversing wall speed and clearance" % label)
	var first_limit := 0.05 if steps.size() == 1 else 0.08
	_expect(first.x > 0.0 and first.x < first_limit and first.y > 0.0 and first.y < first_limit, "%s deck eases in both directions" % label)
	_expect(above <= 0.001, "%s lens stays under the slab" % label)
	_expect(reset < 0.001, "%s relocation seeds the chase on its first frame" % label)
	eyes.release(cam, sun)


## The rear glass straight behind the driver's eye, in the body's own space; none on an open car.
func _rear_pane(mesh: Mesh, eye: Vector3) -> Plane:
	var faces := mesh.get_faces()
	var best := INF
	var pane := Plane()
	for i in range(0, faces.size(), 3):
		var hit: Variant = Geometry3D.segment_intersects_triangle(eye, eye + Vector3.BACK * 4.0, faces[i], faces[i + 1], faces[i + 2])
		if hit != null and (hit as Vector3).z < best:
			best = (hit as Vector3).z
			pane = Plane(faces[i], faces[i + 1], faces[i + 2])
	return pane if pane.normal.z >= 0.0 else -pane


## An interpolated basis between two ticks of a kick is no clean rotation; the flight still has to look at the road.
func _entry_tilted(cam: Camera3D) -> void:
	var f := FollowCamera.new()
	f.travel = (f.BEHIND + f.INSIDE) * 0.5
	var turn := Basis(Vector3.UP, 0.4)
	var bent := Transform3D(Basis(turn.x * 0.98, turn.y, (turn.z + turn.x * 0.03) * 0.97), Vector3.ZERO)
	f.enter(cam, Transform3D(turn, Vector3(0.0, 6.5, 11.5)), bent, bent, Vector3(-0.3, 1.1, 0.3), Vector3(1.4, 2.1, 1.4), 60.0, 2.5)
	_expect(cam.global_basis.is_conformal() and cam.global_basis.z.angle_to(turn.z) < 0.1, "the flight keeps its aim on a car thrown by a hit")


class RoofRow extends Fakes.FlatMap:
	func roof_height(_x: float, z: float) -> float:
		return 20.0 if z > 8.0 and z < 30.0 else -1000.0


## Coming down through a house on a narrow street, the lens draws from that house's wall on and always shows the car.
func _narrow_street(cam: Camera3D) -> void:
	var at := Vector3(0.0, 12.0, 18.0)
	var row := RoofRow.new()
	cam.set_perspective(60.0, 2.5, 200.0)
	cam.look_at_from_position(at, Vector3.ZERO)
	EyeView.new()._past_houses(cam, row, at, 0.0, 1.0)
	var wall := at.length() * (at.z - 8.0) / at.z
	var drawn := at.length() - cam.global_position.length() + cam.near
	_expect(drawn > wall - 1.0 and drawn <= at.length() - EyeView.PAST_CAR + 1.0, "a house between the lens and the car is left out, drawn from %.1f m of %.1f" % [drawn, at.length()])
	var seen := tan(deg_to_rad(cam.fov * 0.5)) * cam.global_position.length()
	_expect(is_equal_approx(seen, tan(deg_to_rad(30.0)) * at.length()) and cam.fov <= EyeView.PAST_FOV + 0.01, "the car keeps its size past the house (%.2f m, %.0f degrees)" % [seen, cam.fov])
	cam.set_perspective(60.0, 2.5, 200.0)
	cam.near = 2.5
	cam.look_at_from_position(Vector3(0.0, 6.0, 7.0), Vector3.ZERO)
	EyeView.new()._past_houses(cam, row, Vector3(0.0, 6.0, 7.0), 0.0, 1.0)
	_expect(is_equal_approx(cam.near, 2.5) and is_equal_approx(cam.fov, 60.0), "an open street keeps its whole picture")
	row.free()


## The flight's far camera looks past houses that the lens behind the car never sees. They leave over several frames: at
## the last far frame nothing nearer the car than the lens is drawn, and back above the near plane is home again.
func _handoff_clears(cam: Camera3D, sun: DirectionalLight3D) -> void:
	var f := FollowCamera.new()
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF  # the driving camera projects this frame's pose
	var high := Transform3D(Basis(Vector3.RIGHT, -0.4), Vector3(0.0, 6.5, 11.5))
	var gone := 0.0
	var steepest := 0.0
	var frames := int(f.HANDOFF * 60.0)
	for i in range(1, frames + 1):
		cam.set_orthogonal(60.0, 1.0, 900.0)
		cam.global_transform = Transform3D(Basis(Vector3.RIGHT, -0.8), Vector3(0.0, 350.0, 350.0))
		f.travel = minf(i / 60.0, f.HANDOFF - 0.001)
		f.approach(cam, Vector3.ZERO, high, 60.0, 2.5)
		var left := (FollowCamera.CAMERA_DISTANCE - cam.near) / FollowCamera.CAMERA_DISTANCE
		_expect(left < 1.0 - gone, "the near plane only comes closer to the car on the way down")
		steepest = maxf(steepest, 1.0 - gone - left)
		gone = 1.0 - left
	_expect(cam.near > FollowCamera.CAMERA_DISTANCE - 15.0 and cam.near < FollowCamera.CAMERA_DISTANCE - 7.0, "the far camera's last frame starts past the next house and short of the car, near %.0f" % cam.near)
	_expect(steepest < 0.3, "no single frame drops more than a third of the houses' depth, %.2f" % steepest)
	var shallow := Basis(Vector3.RIGHT, deg_to_rad(-30.0))
	var bottom := cam.get_viewport().get_visible_rect().size * Vector2(0.5, 1.0)
	var lowest := INF
	for i in range(1, frames + 1):
		cam.set_orthogonal(60.0, 1.0, 900.0)
		cam.global_transform = Transform3D(shallow, shallow.z * FollowCamera.CAMERA_DISTANCE)
		f.travel = i / 60.0
		f.approach(cam, Vector3.ZERO, high, 60.0, 2.5)
		# The bottom ray points down, so the road must be at or beyond its near-plane origin.
		lowest = minf(lowest, cam.project_position(bottom, cam.near).y)
	_expect(lowest >= -0.001, "30-degree handoff keeps the road below the bottom near-plane ray (%.3f m)" % lowest)
	if lowest >= -0.001:
		print("camera handoff: bottom ray keeps flat road in view at every orthographic step")
	# On the way back up the window in a house is open from the first far frame, and stays shut in an open street.
	var back := Basis(Vector3.RIGHT, -0.8)
	var street := Street.new()
	f._open_at_once(street, back, Vector3(20.0, 0.0, -75.0))
	_expect(f.gate_shown() == 1.0, "a flight back up shows the car through the house at once")
	f._open_at_once(street, back, Vector3(-80.0, 0.0, 0.0))
	_expect(f.gate_shown() == 0.0, "and opens no window in an open street")
	street.free()
	EyeView.new().release(cam, sun)
	_expect(is_equal_approx(cam.near, 1.0), "back above, the near plane is home, %.1f" % cam.near)


## Whether an upper or lower edge of the lens's near plane is on the seats' side of the glass.
func _through(cam: Camera3D, body: Node3D, pane: Plane) -> bool:
	var local := body.global_transform.affine_inverse() * cam.global_transform
	var tall := tan(deg_to_rad(cam.fov * 0.5)) * cam.near
	for edge: float in [-tall, tall]:
		if pane.distance_to(local * Vector3(0.0, edge, -cam.near)) < 0.0:
			return true
	return false


## Check actual visibility and the path in the moving body's local frame,
## including short reversals outside and inside the glass.
func _steady_flights(car: Car, cam: Camera3D, sun: DirectionalLight3D, town: Decks) -> void:
	# A turn drawn on past the car's heading found walls the lens never meets, and the picture dipped after each crash.
	_expect(is_equal_approx(EyeView._turn_ahead(60.0, 10.0, 0.0, 0.6), 10.0) and is_equal_approx(EyeView._turn_ahead(-60.0, -50.0, 0.0, 0.6), -36.0)
			and is_equal_approx(EyeView._turn_ahead(40.0, 1.0, 40.0, 0.5), 20.0), "the chase looks ahead to the car's heading and no farther")
	var total := 0
	var outside := 0
	var hollow := 0
	var floating := 0
	var reverse_error := 0.0
	var repeats := 0
	var elapsed := 0.0
	for rich: bool in [false, true]:
		var old_rich := Models.rich_road
		Models.rich_road = rich
		for model: String in Models.PLAYER_BODIES:
			car.set_model(model)
			for fps: int in [30, 60, 120]:
				var eyes := EyeView.new()
				var f := FollowCamera.new()
				f.set_mode(f.VIEW_HIGH)
				car.relocate(Transform3D(Basis.from_euler(Vector3(0.0, 0.35, 0.0)), Vector3(60, 0, 0)))
				var dt := 1.0 / fps
				eyes.drive(f, cam, sun, car, Tiers.LOW, dt, town, null)
				var pane := Plane()
				for leg: Array in [[f.VIEW_CABIN, INF], [f.VIEW_HIGH, INF], [f.VIEW_CABIN, 0.20],
						[f.VIEW_CABIN, (f.INSIDE - f.BEHIND) * 0.85], [f.VIEW_CABIN, INF], [f.VIEW_HIGH, 0.10], [f.VIEW_HIGH, INF]]:
					var dest: int = leg[0]
					var reverse_at: float = leg[1]
					f.request(dest, false, model)
					f.set_mode(dest)
					var frames := 0
					var reversed := false
					var at_glass := false
					var in_window := false
					var poses: Dictionary[int, Vector3] = {}
					while f.switching and frames < fps:
						car.position.x += 2.0 * dt
						eyes.release(cam, sun, true)
						eyes.drive(f, cam, sun, car, Tiers.LOW, dt, town, null)
						eyes.finish_frame(null)
						if pane.normal == Vector3.ZERO and eyes._cabin != null:
							pane = _rear_pane(car._body_mesh.mesh, eyes._cabin.eye)
						var point := car.inside().global_transform.affine_inverse() * cam.global_position
						var inside := eyes._cabin != null and eyes._cabin.visible
						if f.switching and f.travel > f.BEHIND:
							# At handoff the camera is already below the roof and
							# inside the car's rear end in the body's own coordinates.
							var seat := eyes._cabin.eye
							var shape: Dictionary = Models.SCULPT.get(Models.PLAYER_BODIES[model], {})
							var tail: float = float(shape.lower[-1][0]) if not shape.is_empty() else 2.0
							if inside and (point.y > seat.y + 0.03 or point.z > tail):
								outside += 1
							at_glass = at_glass or (not inside and absf(point.y - seat.y) < 0.03)
							in_window = in_window or inside
							if inside and point.z > seat.z + FollowCamera.ENTRY_SEAT + 0.01:
								floating += 1
							var key := roundi(f.travel * fps * 100.0)
							if poses.has(key):
								repeats += 1
								reverse_error = maxf(reverse_error, poses[key].distance_to(point))
							else:
								poses[key] = point
						var exterior := car._body_mesh.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
						_expect(inside != exterior, "%s exterior and cabin hand off together" % model)
						if exterior and f.switching and f.travel > f.BEHIND and pane.normal != Vector3.ZERO and _through(cam, car.inside(), pane):
							hollow += 1
						total += 1
						frames += 1
						if not reversed and f.switching and frames * dt >= reverse_at:
							var reverse_to := f.VIEW_HIGH if dest == f.VIEW_CABIN else f.VIEW_CABIN
							f.request(reverse_to, false, model)
							f.set_mode(reverse_to)
							reversed = true
					_expect(not f.switching and frames < fps and (reverse_at == INF or reversed),
							"%s %d Hz flight reaches its endpoint, including a retarget" % [model, fps])
					if not reversed:
						elapsed = maxf(elapsed, frames * dt)
						_expect(at_glass and in_window, "%s %d Hz flight descends before swapping at the glass" % [model, fps])
					_expect(eyes._cabin.visible == (f.mode == f.VIEW_CABIN), "%s flight lands at the chosen view" % model)
				eyes.release(cam, sun)
		Models.rich_road = old_rich
	print("flight: %d frames, %d cabin outside frames, reversal error %.3f mm, full leg %.3f s" % [total, outside, reverse_error * 1000.0, elapsed])
	_expect(floating == 0, "the cabin is never seen from the rear seats, where its floor is missing (%d frames)" % floating)
	_entry_tilted(cam)
	_narrow_street(cam)
	_handoff_clears(cam, sun)
	_expect(hollow == 0, "the car is never drawn once the picture's edge is through its rear glass (%d frames)" % hollow)
	_expect(outside == 0 and repeats > 0 and reverse_error < 0.001 and elapsed <= 0.45 + 1.0 / 30.0,
			"flights stay below the roof and reverse on the same path")


## A cut seeds the complete picture, including zoom and the deck, even when
## the new height is too small to look like a teleport to the old filter.
func _steady_cuts(car: Car, cam: Camera3D, sun: DirectionalLight3D, town: Decks) -> void:
	var eyes := EyeView.new()
	var f := FollowCamera.new()
	f.set_mode(f.VIEW_CABIN)
	car.relocate(Transform3D(Basis.IDENTITY, Vector3(60, 0, 0)))
	eyes.drive(f, cam, sun, car, Tiers.LOW, 0.016, town, null)
	car.forward_speed = car.max_speed * car.top_mult
	eyes.release(cam, sun, true)
	eyes.drive(f, cam, sun, car, Tiers.LOW, 0.016, town, null)
	_expect(cam.fov < EyeView.CABIN_FOV.y - 1.0, "cut fixture has an unfinished zoom")
	eyes.release(cam, sun, true)
	car.relocate(Transform3D(Basis(Vector3.UP, PI / 3.0), Vector3(60, 1.7, 0)))
	eyes.drive(f, cam, sun, car, Tiers.LOW, 0.016, town, null)
	var target := car.inside().global_transform * eyes._cabin.eye
	_expect(cam.global_position.distance_to(target) < 0.0005 and is_equal_approx(cam.fov, EyeView.CABIN_FOV.x),
			"Inside relocate immediately reseeds the eye and zoom")
	eyes.release(cam, sun, true)
	car.forward_speed = car.max_speed * car.top_mult
	f.cut = true
	eyes.drive(f, cam, sun, car, Tiers.LOW, 0.016, town, null)
	_expect(is_equal_approx(cam.fov, EyeView.CABIN_FOV.y), "Inside cut starts at the target zoom")
	eyes.release(cam, sun)
	OS.delay_msec(220)
	car.forward_speed = 0.0
	eyes.drive(f, cam, sun, car, Tiers.LOW, 0.016, town, null)
	_expect(is_equal_approx(cam.fov, EyeView.CABIN_FOV.x), "Inside returns from a long lens loan at the target zoom")
	eyes.release(cam, sun)
	f.set_mode(f.VIEW_HIGH)
	town.top = 7.2
	eyes.drive(f, cam, sun, car, Tiers.LOW, 0.016, town, null)
	_expect(absf(cam.global_position.y - car.position.y - EyeView.UP) < 0.001, "Behind starts at the low lens height under a deck")
	eyes.release(cam, sun)
	town.top = INF
	_playtest_gap(car, cam, sun, town)


## The playtest's blocked clock and screenshot readbacks must not reset a camera mid-turn.
func _playtest_gap(car: Car, cam: Camera3D, sun: DirectionalLight3D, town: Decks) -> void:
	var continuous: Array[Transform3D] = []
	for interrupted: bool in [false, true]:
		var eyes := EyeView.new()
		car.relocate(Transform3D(Basis.IDENTITY, Vector3(60, 0, 0)))
		car.forward_speed = 7.0
		for i in 8:
			if interrupted and i == 4:
				var overhead := int(EyeView.LENS_GAP * 1000000.0) + 1000
				eyes._last_driver_us -= overhead  # Model time passing without a game frame.
				PlayAsPlayer.discount_pause(eyes, overhead)
			car.position += Vector3(0.03 * i, 0, -0.1)
			eyes.release(cam, sun, true)
			eyes.place(cam, sun, car, FollowCamera.VIEW_HIGH, 0.08 * i, Tiers.LOW, 1.0 / 60.0, town)
			if interrupted:
				_expect(cam.global_transform.is_equal_approx(continuous[i]),
						"paused playtest frame %d keeps the continuous chase pose" % i)
			else:
				continuous.append(cam.global_transform)
		eyes.release(cam, sun)


## Exercise the live camera owner with the same saved preference through temporary pictures.
## Street rain velocity is integrated from the last phase and cleared as the camera rises.
func _rain_motion() -> void:
	var weather := Weather.new()
	weather.post = ShaderMaterial.new()
	weather.post.shader = preload("res://shaders/post.gdshader")
	weather.amount = 1.0
	var dt := 1.0 / 120.0
	for i in 120:
		weather._step_lens_rain(dt, Basis.IDENTITY, Vector3.ZERO, true)
	var stopped := weather._lens_shift
	weather._step_lens_rain(dt, Basis.IDENTITY, Vector3.FORWARD * 28.0, true)
	var advance := weather._lens_shift.y - stopped.y
	_expect(advance >= Weather.LENS_FALL * dt and advance <= (Weather.LENS_FALL + Weather.LENS_DRIFT.y) * dt,
			"street streak phase advances by a single frame on acceleration")
	for i in 120:
		weather._step_lens_rain(dt, Basis.IDENTITY, Vector3.FORWARD * 28.0, true)
	var pace := weather._lens_shift.y
	weather._step_lens_rain(dt, Basis.IDENTITY, Vector3.FORWARD * 28.0, true)
	_expect(weather._lens_shift.y - pace > advance, "streaks move faster at road speed")
	var brake := weather._lens_shift.y
	weather._step_lens_rain(dt, Basis.IDENTITY, Vector3.ZERO, true)
	_expect(weather._lens_shift.y > brake, "releasing speed keeps the streaks moving forward from their old phase")
	for i in 120:
		weather._step_lens_rain(dt, Basis(Vector3.UP, PI / 2.0), Vector3.FORWARD * 28.0, true)
	_expect(weather._lens_flow.x < -0.9, "turning the lens rotates the streak flow into screen space")
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	weather.drive_view(dt, cam, Vector3.ZERO, false, false, null, null, null, false)
	_expect(weather.post.get_shader_parameter(&"rain_lens_shift") == Vector2.ZERO and
			weather.post.get_shader_parameter(&"rain_lens_flow") == Vector3.ZERO and
			weather.post.get_shader_parameter(&"rain_lens") == false, "no street-motion offset from above")
	cam.free()
	weather.free()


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
	_photo_interrupts_look(game, world)
	game._update_camera(0.016)
	_expect(game._camera_for_stats() == ["cabin", "player", false] and game.settings.camera_view == FollowCamera.VIEW_CABIN,
			"the saved Inside choice returns after Fotka")
	_camera_shortcuts(game)
	_flights(game, town)
	_upscale_vhs(game)
	_flight_budget(game)
	_landing(game, world)
	_bus_stop_yaw(game, town)
	game.free()
	root.size = window_size


## Only the overhead view takes camera shortcuts. Settings always takes an explicit choice.
func _camera_shortcuts(game: LookGame) -> void:
	var q := InputEventKey.new()
	q.physical_keycode = KEY_Q
	q.pressed = true
	var c := InputEventKey.new()
	c.physical_keycode = KEY_C
	c.pressed = true
	var flick := InputEventJoypadMotion.new()
	flick.axis = JOY_AXIS_RIGHT_X
	var old_scheme := game.controls.scheme
	var old_follow := game.follow
	var old_classic := game.settings.classic_follow
	var old_yaw := game.cam_yaw_target
	game.controls.scheme = Main.Controls.CLASSIC
	for mode: int in [FollowCamera.VIEW_CABIN, FollowCamera.VIEW_HIGH, FollowCamera.VIEW_NORMAL]:
		game._set_view(mode, false)
		game._update_camera(0.016)
		var street := mode != FollowCamera.VIEW_NORMAL
		_expect(game.eyes.on == street, "PC03 the requested camera must own the view for mode %d" % mode)
		game.follow = true
		game.settings.classic_follow = true
		var yaw := game.cam_yaw_target
		var toast: Dictionary = game.hud._toast_item.duplicate()
		game._unhandled_key_input(q)
		_expect(game.follow == street and game.settings.classic_follow == street and (not street or game.cam_yaw_target == yaw),
				"PC03 Q should turn the overhead camera only")
		game.follow = false
		game.settings.classic_follow = false
		game._unhandled_key_input(c)
		_expect(game.follow == not street and game.settings.classic_follow == not street,
				"PC03 C should toggle Follow only in the overhead view")
		game.follow = true
		game.settings.classic_follow = true
		flick.axis_value = 0.0
		game._unhandled_input(flick)
		flick.axis_value = 1.0
		game._unhandled_input(flick)
		_expect(game.follow == street and game.settings.classic_follow == street and (not street or toast == game.hud._toast_item),
				"PC03 the right stick should turn the overhead camera only, with no street-view toast")
		game._on_setting("camera", 1 if game.follow else 0)
		_expect(game.follow == not street and game.settings.classic_follow == not street,
				"PC03 Settings changes Follow explicitly in every view")
	game.follow = old_follow
	game.settings.classic_follow = old_classic
	game.cam_yaw_target = old_yaw
	game.controls.scheme = old_scheme
	game._set_view(FollowCamera.VIEW_CABIN, false)
	game._update_camera(0.016)


## Both a look requested by a new target in PHOTO and a look already playing must let Escape through.
func _photo_interrupts_look(game: LookGame, world: Node3D) -> void:
	game.moments = Main.CameraShots.new()
	game.add_child(game.moments)
	game.moments.setup(game.cam, world)
	game.streamer = SectorStreamer.new()
	game.add_child(game.streamer)
	game.streamer.map = MapBuilder.new()
	game.streamer.add_child(game.streamer.map)
	var target := Vector3(1720, 0, 200)
	var sector := Vector2i(3, 0)
	game.streamer.keys.append(sector)
	game.streamer._state[sector] = {"s": SectorStreamer.QUEUED}
	game._queue_look(Vector3.ZERO, target)
	_expect(game.streamer.expected_keys().has(sector), "the new target requests its sector in PHOTO")
	game._look_queued[2] = Time.get_ticks_msec() - Main.LOOK_WAIT_MS
	game._look_frame()
	_expect(not game.moments.playing() and game._look_queued.is_empty()
			and not game.streamer.expected_keys().has(sector), "PHOTO drops a newly queued look and its requests")
	var back := InputEventKey.new()
	back.keycode = KEY_ESCAPE
	back.pressed = true
	game.process_mode = Node.PROCESS_MODE_INHERIT
	root.push_input(back, true)
	_expect(not game.fotka.is_open(), "Escape leaves PHOTO after a new target")
	if game.fotka.is_open():
		game.fotka.close()
	game.moments.stop()
	game.moments.look_at_target(Vector3.ZERO, target, 0.0, -30.0, 100.0, 1.0)
	game.moments.frame(Transform3D.IDENTITY, 100.0, 0.3)
	game._open_fotka()
	_expect(not game.moments.playing(), "opening PHOTO stops a look in progress")
	root.push_input(back, true)
	_expect(not game.fotka.is_open(), "Escape leaves PHOTO after interrupting a look")
	if game.fotka.is_open():
		game.fotka.close()
	game.process_mode = Node.PROCESS_MODE_DISABLED
	game.streamer.free()
	game.streamer = null
	game.moments.free()
	game.moments = null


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


## The lens weather follows the projection on the very frame it changes (the image size follows
## view_graphics.gd's own rule during a flight).
func _flight_budget(game: LookGame) -> void:
	var saved := Main.Access.calm
	Main.Access.calm = false
	game.quality = Tiers.LOW
	game._set_view(FollowCamera.VIEW_RISING, false)
	game._update_camera(0.016)
	game._apply_style()
	for target: int in [FollowCamera.VIEW_HIGH, FollowCamera.VIEW_RISING]:
		game._set_view(target, false, true, "hud")
		var handed_off := false
		var before := game.cam.projection
		var saw_handoff := false
		for i in 120:
			game._update_camera(1.0 / 60.0)
			if not saw_handoff and game.cam.projection != before:
				saw_handoff = true
				handed_off = game.fcam.switching
				var street := game.cam.projection == Camera3D.PROJECTION_PERSPECTIVE
				_expect(game.post_mat.get_shader_parameter("lens_weather") == street,
						"Low updates lens weather on the first frame of the new projection")
			if not game.fcam.switching:
				break
		_expect(handed_off, "the projection changed before the Low camera flight ended")
	Main.Access.calm = saved


## A cinematic flight ends in the view from above. A street-level driver swings down from there on
## the button's path; Calm motion, and a driver who plays from above, see no second movement.
func _landing(game: LookGame, world: Node3D) -> void:
	var f := game.fcam
	var saved := Main.Access.calm
	game.moments = Main.CameraShots.new()
	game.add_child(game.moments)
	game.moments.setup(game.cam, world)
	for row: Array in [[f.VIEW_HIGH, false], [f.VIEW_CABIN, false], [f.VIEW_NORMAL, false], [f.VIEW_HIGH, true]]:
		var tag := "landing in view %d%s" % [row[0], ", calm" if row[1] else ""]
		Main.Access.calm = row[1]
		game._set_view(row[0], false)
		game._update_camera(0.016)
		game.moments.opening(game.car.position, game.cam_yaw, -40.0)
		var steps := 0
		while game.moments.playing() and steps < 400:
			game._update_camera(0.05)
			_expect(not game.moments.playing() or not game.eyes.on, tag + ": the flight keeps its own picture")
			steps += 1
		var swings: bool = row[0] != f.VIEW_NORMAL and not row[1]
		_expect(not game.moments.playing() and f.switching == swings, tag + ": the swing down follows the flight")
		steps = 0
		while f.switching and steps < 200:
			game._update_camera(0.016)
			steps += 1
		_expect((steps > 20) == swings, tag + ": took %d frames" % steps)
		game._update_camera(0.016)
		_expect(f.mode == row[0] and game.eyes.on == (row[0] != f.VIEW_NORMAL), tag + ": ends in the driver's own view")
	game.moments.free()
	game.moments = null
	Main.Access.calm = saved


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
	_expect(f.switching and not f.cut and f.travel < 0.1, "late scenery starts the flight when it is in, without a jump")
	for i in 9:
		game._update_camera(1.0 / 15.0)
		stream.update(game.cam_focus, game.car.global_position, cam)
	_expect(not f.switching and game.eyes.on and stream.forced == 0, "and the flight lands behind the car")
	# Calm motion asked for no flight: late scenery must still cut.
	var calm := Main.Access.calm
	game._set_view(f.VIEW_NORMAL, false, true, "hud")
	for i in 12:
		game._update_camera(1.0 / 15.0)
	Main.Access.calm = true
	stream._state[key]["s"] = SectorStreamer.WANTED
	game._set_view(f.VIEW_HIGH, false, true, "hud")
	game._update_camera(1.0 / 15.0)
	_expect(f.switching and f.held and not game.eyes.on, "a calm switch waits for late scenery too")
	stream._state[key]["s"] = SectorStreamer.IN
	game._update_camera(1.0 / 15.0)
	_expect(not f.switching and game.eyes.on, "a calm switch cuts when late scenery is in, it does not fly")
	Main.Access.calm = calm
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
	game._opening_on = true
	game.heli = Main.Heli.new()
	game.add_child(game.heli)
	game.car.lane_assist = false
	game._read_input(1.0 / 60.0)
	_expect(game.car.parked and game.car.throttle == 0.0,
			"held pad gas leaves the car parked throughout the opening handoff")
	game._opening_on = false
	game._read_input(1.0 / 60.0)
	_expect(not game.car.parked and game.car.throttle > 0.0, "the held trigger drives once the opening is over")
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
	_street_sight()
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
	# A car whose interior is still being read, then one that is ready, then Drive Off: the late one must not take the camera.
	var first: String = car.model
	var late := "mruczelago" if first != "mruczelago" else "tt"
	EyeView.Cabin._read.erase(late)  # an earlier test may have read it
	EyeView.Cabin._reading[late] = true  # its read goes on until after Drive Off
	garage._open = true
	car.set_model(late)
	garage.painted.emit("late")
	_expect(garage.cabin_pending, "the garage waits for the late car")
	car.set_model(first)
	car.set_paint(Color.YELLOW, Color.WHITE)
	garage.painted.emit("ready")
	garage.close_card()
	for i in 60:
		await process_frame
		if not garage.is_open():
			break
	_expect(not garage.is_open() and not garage.cabin_pending, "Drive Off waits only for the car that is chosen")
	EyeView.Cabin._reading.erase(late)
	for i in 600:
		await process_frame
		if EyeView.Cabin.ready(late):
			break
	_expect(EyeView.Cabin.ready(late), "the late read ended")
	_expect(world.get_camera_3d() == cam and eyes._preview == null and not eyes._cabin.visible,
			"a read that ends after Drive Off leaves the driving camera alone")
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
	await _reversing(eyes, cam, sun, car, world)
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
	_ad_hole(cam, sun)
	_clear_row()
	_thin_wires()
	await _no_stop(cam, sun, car)
	await _street_speakers(world, eyes, cam, sun, car)
	world.free()


## A camera projection is necessary but insufficient: the speaker also has
## to be ahead of the car, visible through the lens and still the same source.
func _street_speakers(world: SubViewport, eyes: EyeView, cam: Camera3D, sun: DirectionalLight3D, car: Car) -> void:
	var hud := Hud.new()
	world.add_child(hud)
	hud.messages.driven = Messages.NEW_PLAYER_S
	var b := Bubbles.new()
	b.pt = hud.pt
	b.project = func(p: Vector3) -> Vector2: return eyes.spot(cam, p)
	hud.add_speech(b)
	b.set_process(false)
	var route := TargetRoute.new(hud, null, func() -> Vector3: return car.global_position, b.project, cam, eyes)
	world.add_child(route)
	var origin := car.global_position
	car.forward_speed = 0.0
	var ahead := origin + Vector3(11.0, 2.0, -21.0)
	var rear := origin + Vector3(8.0, 2.0, 16.0)
	var high_horizon := INF
	var post := ShaderMaterial.new()
	post.shader = load("res://shaders/post.gdshader")
	for mode: int in [FollowCamera.VIEW_HIGH, FollowCamera.VIEW_CABIN]:
		eyes.place(cam, sun, car, mode, 0.0, Tiers.MEDIUM, 1.0)
		eyes.finish_frame(post)
		cam.force_update_transform()
		hud.set_street_zoom(eyes.on, eyes.boar_visible(), eyes.inside(), eyes.street())
		route._y_prev = origin.y
		route._to_hud(Vector2(origin.x, origin.z), Vector2.INF, 0.0)
		if mode == FollowCamera.VIEW_HIGH:
			_expect(hud.street_car_clear().has_area(), "Behind needs the projected roof and car with no route")
			var road := hud.street_road()
			if not road.is_empty():
				high_horizon = road[0].y
		_expect(not b.say_ambient(rear, "", "Hej!"), "view %d spoke from behind the car" % mode)
		_expect(not b.say_ambient(origin + Vector3(33.0, 2.0, -4.0), "", "Hej!"), "view %d spoke from outside the viewport" % mode)
		_expect(not b.say_ambient(origin + Vector3(7.0, 8.0, -15.0), "", "Hej!"), "view %d spoke from a flyover" % mode)
		var anchor := Node3D.new()
		world.add_child(anchor)
		anchor.global_position = ahead - Vector3.UP * 2.6
		b.chatter.clock += 30.0
		var spoken := b.say_ambient(anchor, "", "Hej!", "Hey!")
		_expect(spoken and not b.layout().is_empty(), "view %d refused a visible speaker (admitted %s, at %s, horizon %s, dash %s)" % [
				mode, spoken, hud.street_speaker_screen(ahead),
				cam.unproject_position(cam.get_camera_transform().origin + Vector3.FORWARD * 1000.0),
				hud._street_dash_y()])
		anchor.free()
		b._frame(0.0)
		_expect(b.count() == 0, "view %d kept a freed speaker" % mode)
		eyes.release(cam, sun)
	eyes.place(cam, sun, car, FollowCamera.VIEW_HIGH, 0.0, Tiers.MEDIUM, 5.0, _decks(world, 5.5))
	cam.force_update_transform()
	hud.set_street_zoom(true, false, false, true)
	route._to_hud(Vector2(origin.x, origin.z), Vector2.INF, 0.0)
	var lowered := hud.street_road()
	_expect(not lowered.is_empty() and high_horizon < INF and absf(lowered[0].y - high_horizon) > 1.0,
			"Behind corridor horizon did not follow the lens under a deck")
	eyes.release(cam, sun)
	eyes.place(cam, sun, car, FollowCamera.VIEW_CABIN, 0.0, Tiers.MEDIUM, 1.0)
	eyes.finish_frame(post)
	cam.force_update_transform()
	hud.set_street_zoom(true, false, true, true)
	route._to_hud(Vector2(origin.x, origin.z), Vector2.INF, 0.0)
	var occluder := Node3D.new()
	world.add_child(occluder)
	_wall(occluder, (cam.position.x + ahead.x) * 0.5, (cam.position.z + ahead.z) * 0.5, 7.0)
	await physics_frame
	await physics_frame
	b.chatter.clock += 30.0
	_expect(not b.say_ambient(ahead, "", "Hej!", "Hey!"), "a wall hid the speaker but not the bubble")
	occluder.free()
	await physics_frame
	await physics_frame
	_expect(b.say_ambient(ahead, "", "Hej!", "Hey!"), "occlusion spent the speaker's cooldown")
	eyes.release(cam, sun)
	hud.set_street_zoom(false)
	b._frame(0.0)
	_expect(b.count() == 0, "street bubble survived the cut to Classic")
	b.chatter.clock += 30.0
	_expect(b.say_ambient(rear, "", "Hej!", "Hey!") and not b._bubbles[0].has("paper"), "Classic lost its old rear-speaker treatment")
	route.free()
	hud.free()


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
				if part is EyeView.Windscreen or not part.visible:
					continue  # clear glass, or check_windscreen.gd holds its place; or a charm this car lacks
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


## A live ad material receives the same radius as the building material, even when it needs to close again.
func _ad_hole(cam: Camera3D, sun: DirectionalLight3D) -> void:
	var map := MapBuilder.new()
	map.building_material = ShaderMaterial.new()
	map.building_material.shader = load("res://shaders/building.gdshader")
	map.flat_material = ShaderMaterial.new()
	map.flat_material.shader = load("res://shaders/ground.gdshader")
	map.street_ads_material = ShaderMaterial.new()
	map.street_ads_material.shader = load("res://shaders/street_ads.gdshader")
	map.street_ads_material.set_shader_parameter("fade_radius", 7.5)
	var post := ShaderMaterial.new()
	post.shader = load("res://shaders/post.gdshader")
	var f := FollowCamera.new()
	cam.set_orthogonal(65.0, 1.0, 900.0)
	cam.look_at_from_position(Vector3(0.0, 250.0, 433.0), Vector3.ZERO)
	var before := _problems
	for deck: bool in [false, true, false]:
		f.draw_ghost(map, cam, sun, post, Vector3.ZERO, Vector3.ZERO, false, deck, 1.0, 0, 1.0)
		var wall: float = map.building_material.get_shader_parameter("fade_radius")
		var ad: float = map.street_ads_material.get_shader_parameter("fade_radius")
		_expect((wall > 0.0) == deck and is_equal_approx(ad, wall),
				"street ads follow the %s city hole (ad %.2f m, wall %.2f m)" % ["open" if deck else "closed", ad, wall])
	f.draw_ghost(map, cam, sun, post, Vector3.ZERO, Vector3.ZERO, false, true, 1.0, 0, 1.0)
	f.clear_ghost(map, post)
	_expect(is_zero_approx(map.street_ads_material.get_shader_parameter("fade_radius")), "switching to a street lens clears the ad hole")
	if _problems == before:
		print("camera ghost: street ads share the open and closed city hole and clear on a street lens")
	map.free()


## Behind the car a tree in the way goes whole, crown and trunk by the same rule (lens_clear.gdshaderinc), fading where
## it stands. Only a narrow strip from the lens to the car is cleared: a wider rule sank every tree beside the road into
## the pavement in full view, about 40 times a minute on an ordinary street.
func _clear_row() -> void:
	var rule := FileAccess.get_file_as_string("res://shaders/lens_clear.gdshaderinc")
	var number := func(key: String) -> float:
		var at := rule.find("const float %s = " % key)
		return rule.substr(at).get_slice("= ", 1).get_slice(";", 0).to_float() if at >= 0 else INF
	var side := maxf(number.call("LENS_SIDE"), number.call("LENS_SIDE_CAR"))
	_expect(side < 4.0, "a tree 4 m beside the lens's line stays whole (cleared to %.1f m)" % side)
	# The strip closes behind LENS_END of the way to the car: no tree further down the road goes.
	var shut: float = (float(number.call("LENS_END")) - 1.0) * EyeView.HIGH_BACK + side * float(number.call("LENS_CLOSE")) + float(number.call("LENS_FADE"))
	_expect(shut < 8.0, "no tree more than 8 m before the car is cleared (%.1f m)" % shut)
	# A drive carries a tree past at the same side distance: a fade measured to the side leaves it half see-through.
	_expect(rule.contains("return smoothstep(0.0, LENS_FADE, dot(foot, ahead) - gone);"), "a tree fades along the drive, so none hangs half see-through before the car")
	# Headless can read the shader's branch and evaluate the fade for a foot just outside the strip.
	var edge: float = number.call("LENS_SIDE")
	var side_car: float = number.call("LENS_SIDE_CAR")
	var way: float = 12.0 * number.call("LENS_END")
	var foot_side := edge + 0.05
	var gone := way * (edge - foot_side) / (edge - side_car)
	var before_fade := rule.substr(0, rule.find("float gone"))
	var outside := RegEx.create_from_string("if\\s*\\(side\\s*>\\s*LENS_SIDE\\)\\s*\\{\\s*return\\s+1\\.0;").search(before_fade)
	var keep := 1.0 if outside != null else smoothstep(0.0, number.call("LENS_FADE"), 0.2 - gone)
	_expect(is_equal_approx(keep, 1.0), "tree %.2f m off the sightline and 0.20 m ahead keeps its whole crown (%.0f%%)" % [foot_side, keep * 100.0])
	if is_equal_approx(keep, 1.0):
		print("camera trees: a tree just outside the clearing strip keeps its whole crown by the lens")
	for file: String in ["res://shaders/foliage.gdshader", "res://shaders/blocks/foliage.gdshader"]:
		var code := FileAccess.get_file_as_string(file)
		_expect(code.count("lens_keep(") == 1 and code.contains("lens_clear.gdshaderinc"), "%s clears the lens's trees by the shared rule" % file)
		var drawn := code.substr(code.find("void fragment()"))
		_expect(code.contains("lens_keep((VIEW_MATRIX * MODEL_MATRIX[3]).xyz, mat3(VIEW_MATRIX) * MODEL_MATRIX[1].xyz, car_view"), "%s clears crown and trunk from one foot" % file)
		_expect(not code.contains("*= lens_keep"), "%s never changes a tree's size" % file)
		_expect(drawn.count("lens_fade") == 1 and drawn.contains("PROJECTION_MATRIX[3][3] > 0.5 && lens_fade < 0.5 &&"), "%s draws no hole round the car through a lens" % file)
		_expect(code.count("PROJECTION_MATRIX[3][3] < 0.5") == 1, "%s keeps the shadow of a tree that is cleared" % file)


## Backing up moves the high camera so that the road behind the car shows (F, 2026-12-31). A bounce off a wall does not,
## a stop halfway keeps the view, going forward ends it, and the lens never jumps on its way.
func _reversing(eyes: EyeView, cam: Camera3D, sun: DirectionalLight3D, car: Car, world: Node) -> void:
	var start := car.global_transform
	car.braking = true
	for i in 120:
		car._physics_process(1.0 / 60.0)
		eyes.release(cam, sun, true)
		eyes.place(cam, sun, car, FollowCamera.VIEW_HIGH, 0.0, 2, 1.0 / 60.0)
	_expect(car.forward_speed < -EyeView.REVERSE_FROM and not car.brakes_on,
			"physics backed up with the pedal held and the brake lamps off")
	_expect(eyes._reverse > 0.9, "holding the brake to reverse engages the Behind reversing view")
	car.braking = false
	car.relocate(start)
	eyes.release(cam, sun)
	var seen := func() -> float:  # metres of road from the car's middle to the picture's lower edge
		var foot := Vector2(cam.get_viewport().get_visible_rect().size) * Vector2(0.5, 1.0)
		var from := cam.project_ray_origin(foot)
		var way := cam.project_ray_normal(foot)
		return (from + way * ((from.y - car.global_position.y) / -way.y)).z - car.global_position.z
	var most := [0.0, 0.0]  # the lens's fastest step and the hardest change of it, m/s and m/s2
	var last := [Vector3.INF, Vector3.ZERO]
	var drive := func(speed: float, braking: bool, time: float) -> void:
		car.forward_speed = speed
		car.braking = braking
		for i in roundi(time * 60.0):
			eyes.release(cam, sun, true)  # as every frame of the game does
			eyes.place(cam, sun, car, FollowCamera.VIEW_HIGH, 0.0, 2, 1.0 / 60.0)
			if last[0] != Vector3.INF:
				var pace: Vector3 = (cam.global_position - (last[0] as Vector3)) * 60.0
				most[0] = maxf(most[0], pace.length())
				most[1] = maxf(most[1], (pace - (last[1] as Vector3)).length() * 60.0)
				last[1] = pace
			last[0] = cam.global_position
	drive.call(0.0, false, 0.5)
	var usual: float = seen.call()
	drive.call(-5.0, false, 1.0)
	drive.call(-5.0, true, EyeView.REVERSE_AFTER - 0.1)
	drive.call(0.0, true, 0.5)
	_expect(is_equal_approx(seen.call(), usual), "a bounce or a short tap back leaves the high view where it is")
	drive.call(-5.0, true, EyeView.REVERSE_AFTER + 1.0)
	var back: float = seen.call()
	_expect(back > 7.5, "backing up shows the road behind the car (%.1f m from its middle, usually %.1f)" % [back, usual])
	_expect(cam.unproject_position(Vector3(0.0, 0.0, -80.0)).y > 0.0, "and the road 80 m ahead still stands in the picture")
	drive.call(0.0, false, 1.0)
	_expect(is_equal_approx(seen.call(), back) or seen.call() > back, "a stop halfway keeps that view")
	drive.call(3.0, false, EyeView.REVERSE_END - 0.05)
	drive.call(0.0, false, 0.5)
	_expect(is_equal_approx(seen.call(), back) or seen.call() > back, "a knock from behind keeps it too")
	drive.call(3.0, false, EyeView.REVERSE_END + 0.2)
	drive.call(-3.0, true, EyeView.REVERSE_AFTER + 0.2)
	drive.call(3.0, false, 1.5)
	_expect(absf(seen.call() - usual) < 0.05, "going forward brings the usual view back (%.2f m, usually %.2f)" % [seen.call(), usual])
	_expect(most[0] < 10.0 and most[1] < 140.0, "the lens eases there and back (%.1f m/s, %.0f m/s2)" % most)
	print("reversing: %.1f m of road behind the car's middle, usually %.1f; the lens moves at most %.1f m/s, %.0f m/s2" % [back, usual, most[0], most[1]])
	# Up to a wall: the lens stays before it, over the car, and the whole car and the road to the wall show.
	var body := StaticBody3D.new()
	body.set_meta("solid", &"building")
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(40.0, 60.0, 1.0)
	shape.shape = box
	body.add_child(shape)
	world.add_child(body)
	for gap: float in [12.0, 7.0, 3.5]:
		body.position = car.global_position + Vector3(0.0, 0.0, gap + 0.5)
		await physics_frame
		await physics_frame
		drive.call(-3.0, true, 2.5)
		var tail := cam.unproject_position(car.global_position + Vector3(0.0, 0.0, 2.0)).y / cam.get_viewport().get_visible_rect().size.y
		_expect(cam.global_position.z < body.position.z - 0.5 and tail > 0.4 and tail < 0.75 and seen.call() > minf(gap, 4.7),
				"%.1f m before a wall the view back shows the car and the road to it (tail at %.2f, %.1f m, lens %.1f m up)" % [gap, tail, seen.call(), cam.global_position.y - car.global_position.y])
	# Along a house's wall, slanting towards it: the lens stands off, or the house is a blank half of the picture.
	drive.call(3.0, false, 1.5)
	body.rotation.y = deg_to_rad(65.0)
	body.position = car.global_position + body.basis.z * 3.0
	await physics_frame
	await physics_frame
	drive.call(-3.0, true, 2.5)
	var clear := absf(body.basis.z.dot(cam.global_position - body.position)) - 0.5
	_expect(clear > 2.0, "backing up beside a house the lens stands off its wall (%.1f m)" % clear)
	world.remove_child(body)
	body.free()
	car.forward_speed = 0.0
	car.braking = false
	eyes.release(cam, sun)


## A tram wire near the lens behind the car stays a line (F's picture by Kino Femina, 2026-12-31: a black beam from
## the car to the horizon). The builder's strip tells each corner its way to the middle, the Blocks level keeps
## that, and every shader the houses are drawn with uses it.
func _thin_wires() -> void:
	var map := MapBuilder.new()
	for turn: float in [0.0, 0.7, 1.6, 2.5, 4.0]:
		var along := Vector2.from_angle(turn)
		var a := Vector3(40.0, 5.6, -30.0)
		var b := a + Vector3(along.x, 0.0, along.y) * 10.0
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		map._wire(tool, a, b, along.orthogonal() * [0.06, 0.05, 0.025][roundi(turn * 2.0) % 3])
		var drawn := tool.commit_to_arrays()
		_expect(_off_middle(drawn, a, b).x < 0.002, "a wire's corners know its middle (turned %.1f)" % turn)
		drawn[Mesh.ARRAY_INDEX] = PackedInt32Array(range((drawn[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()))
		var blocks := BlockCity.faces(drawn)
		_expect(not blocks.is_empty(), "the Blocks level keeps a wire (turned %.1f)" % turn)
		if not blocks.is_empty():
			var off := _off_middle(BlockCity.mesh_of(blocks).surface_get_arrays(0), a, b)
			_expect(off.x < 0.03 and off.y < 0.006, "and its two sides meet in the middle (turned %.1f: %.3f m off, %.3f m apart)" % [turn, off.x, off.y])
	map.free()
	for file: String in ["res://shaders/building.gdshader", "res://shaders/old_adreno/building.gdshader", "res://shaders/blocks/building.gdshader"]:
		var code := FileAccess.get_file_as_string(file)
		_expect(code.count("VERTEX = thin_wire(VERTEX, UV,") == 1, "%s thins the wires near a street lens" % file)
		var wire_guard := RegEx.create_from_string("void vertex\\(\\) \\{\\s*if \\(UV\\.y < -8000\\.0\\) \\{\\s*float away = distance[^;]+;\\s*VERTEX = thin_wire")
		_expect(wire_guard.search(code) != null, "%s does wire distance and width work only for tagged vertices" % file)
		_expect(code.count("clamp((away - THIN_NEAR.x)") == 1, "%s lets a wire fade out before the lens cuts it off in the air" % file)
		_expect(code.count("max(1.0, THIN_PIXELS * pixel") == 1, "%s never draws a wire thinner than a pixel, a row of dashes" % file)


## Where the corners of a drawn wire end when the shader takes them all the way in: x how far from the line a-b, y how
## far its two sides are from each other (what is left of it as a line that ends in the air).
func _off_middle(drawn: Array, a: Vector3, b: Vector3) -> Vector2:
	var points: PackedVector3Array = drawn[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = drawn[Mesh.ARRAY_TEX_UV]
	var line := Vector2(b.x - a.x, b.z - a.z).normalized()
	var least := Vector2(INF, INF)  # at a, at b
	var most := -least
	for i in points.size():
		var at := Vector2(points[i].x, points[i].z) - (uv[i] - MapBuilder.WIRE_UV) / MapBuilder.WIRE_UV_SCALE
		var off := (at - Vector2(a.x, a.z)).cross(line)
		var end := 0 if points[i].distance_to(a) < points[i].distance_to(b) else 1
		least[end] = minf(least[end], off)
		most[end] = maxf(most[end], off)
	return Vector2(maxf(maxf(absf(least.x), absf(least.y)), maxf(absf(most.x), absf(most.y))), maxf(most.x - least.x, most.y - least.y))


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
	_expect(main.contains("_view_yaw = eyes.drive("), "street steering reads the yaw returned by EyeView")
	_expect(main.contains("top_down = fcam.set_mode(FollowCamera.VIEW_NORMAL)"), "the phone bench measures the classic view")
	_expect(main.contains("func _update_camera(dt: float) -> void:\n\teyes.release(cam, sun, true)"),
			"main.gd releases the street lens before any other camera places its picture")
	_expect(not main.contains("top_down = mode == FollowCamera.VIEW_TOP_DOWN"), "_set_view goes through fcam.set_mode")
