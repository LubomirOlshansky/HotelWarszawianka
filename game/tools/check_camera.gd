extends SceneTree
## The rising chase (follow_camera.gd VIEW_RISING, camera rework F 2026-12-05): players said the 30°
## view made driving hard because what is ahead comes too late, and the top-down view lost where the
## car points (0 of 7 players who tried it kept it). The rising chase sits at 35° at a crawl and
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


class LookGame extends Main:
	func _ready() -> void:
		pass


class LookHud extends CanvasLayer:
	var gas := false

	func stick_active() -> bool:
		return false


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
	# The angle: 35° at a crawl, 50° flat out, never falling as the speed grows.
	_expect(is_equal_approx(FollowCamera.rise_target(0.0), FollowCamera.RISE_LOW), "35 degrees at a standstill")
	_expect(is_equal_approx(FollowCamera.rise_target(30.0), FollowCamera.RISE_LOW), "35 degrees in town traffic (30 km/h)")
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
	_expect(is_equal_approx(cam.pitch_now(-30.0), -FollowCamera.RISE_LOW), "the rising chase starts at 35 degrees")
	cam.set_mode(FollowCamera.VIEW_NORMAL)
	_expect(is_equal_approx(cam.pitch_now(-40.0), -40.0), "classic keeps the player's angle")

	# Classic's speed zoom is the old one: a quarter of the view at top speed, the share of it below.
	cam.set_mode(FollowCamera.VIEW_NORMAL)
	_expect(is_equal_approx(_drive(cam, 108.0, 0.1), 65.0 * FollowCamera.SPEED_ZOOM), "classic: +25 % at top speed")
	_expect(is_equal_approx(_drive(cam, 54.0, 0.1), 65.0 * FollowCamera.SPEED_ZOOM * 0.5), "classic: +12.5 % at half speed")
	_expect(is_equal_approx(_drive(cam, 108.0, 0.1, true), 65.0 * FollowCamera.TOP_DOWN_ZOOM), "top-down: +50 % at top speed")
	_expect(is_equal_approx(cam.zoom_share(false), FollowCamera.SPEED_ZOOM), "classic's widest view for the shadow")

	# The rising chase at speed: steep, wide, ~2.8 s of road ahead, within the cap.
	cam.set_mode(FollowCamera.VIEW_RISING)
	var z := _drive(cam, 100.0, 6.0)
	_expect(absf(cam.rise - FollowCamera.RISE_HIGH) < 0.5, "50 degrees after 6 s at 100 km/h (%.1f)" % cam.rise)
	var size := 65.0 + z
	var ahead := size * FollowCamera.SIGHT_SHARE / sin(deg_to_rad(cam.rise))
	_expect(ahead >= 100.0 / 3.6 * 2.7, "about 2.8 s of road ahead at 100 km/h (%.0f m)" % ahead)
	_expect(z <= 65.0 * FollowCamera.SIGHT_CAP + 0.001, "the speed zoom stays within the cap (%.0f m)" % z)
	_expect(z > 65.0 * FollowCamera.SPEED_ZOOM, "wider than classic at speed (%.0f m)" % z)
	_expect(is_equal_approx(_drive(cam, 250.0, 0.1), 65.0 * FollowCamera.SIGHT_CAP), "capped at +60 % however fast")
	_expect(is_equal_approx(cam.zoom_share(false), FollowCamera.SIGHT_CAP), "the shadow's widest view knows the cap")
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
	_expect(absf(cam.rise - FollowCamera.RISE_LOW) < 0.1, "a stop settles back to 35 degrees (%.1f)" % cam.rise)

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

	_saves()
	_wiring()
	_finish.call_deferred(size)


func _finish(size: float) -> void:
	_cancel_look()
	if _problems == 0:
		print("check_camera: OK (35-50 degrees, %.0f m wide at 100 km/h, sight rule, rates, Obraz row, saves)" % size)
	quit(0 if _problems == 0 else 1)


## A pedal pressed during a queued look releases the sector priorities that look requested.
func _cancel_look() -> void:
	var game := LookGame.new()
	game.process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(game)
	game.hud = LookHud.new()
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
	game._queue_look(Vector3.ZERO, Vector3(1720, 0, 200))
	_expect(game.streamer.expected_keys().has(key), "D12 the queued look requested its target sector")
	game.hud.gas = true
	game._look_frame()
	_expect(game._look_queued.is_empty() and not game.streamer.expected_keys().has(key),
			"D12 pressing gas cancelled the look but kept its sector requests alive")
	_expect(game.streamer.expected_keys().has(other), "D12 cancelling a look preserves unrelated requests")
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
	_expect(fresh.camera_view == FollowCamera.VIEW_NORMAL, "a fresh install starts on the classic view")


## main.gd asks follow_camera.gd for the pitch, the speed zoom and the shadow's widest view, and the
## phone bench measures the classic view.
func _wiring() -> void:
	var main := FileAccess.get_file_as_string("res://scripts/main.gd")
	_expect(main.contains("fcam.pitch_now(camera_pitch)"), "main.gd _view_pitch asks fcam.pitch_now")
	_expect(main.contains("fcam.speed_zoom(view, speed,"), "main.gd's speed zoom is fcam.speed_zoom")
	_expect(main.contains("fcam.zoom_share(top_down)"), "main.gd _camera_far knows the rising chase's widest view")
	_expect(main.contains("top_down = fcam.set_mode(FollowCamera.VIEW_NORMAL)"), "the phone bench measures the classic view")
	_expect(not main.contains("top_down = mode == FollowCamera.VIEW_TOP_DOWN"), "_set_view goes through fcam.set_mode")
