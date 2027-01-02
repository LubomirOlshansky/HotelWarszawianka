extends SceneTree
## Quality audit (F 2026-12-04): Auto's step down between sessions (quality_keep.gd), driven through
## the real QualityKeep and Settings on a stand-in for main.gd with scripted fps. PostHog showed a
## Redmi 13C at 10 fps for 12.7 minutes come back from the background still at Medium: the step it
## earned waited for a cold launch. Asserts:
## - 3 minutes at 10 fps on Auto Medium step down one (auto_drop 1), saved, and a cold launch with
##   that settings file starts at Low;
## - back from the background (`resumed`) Auto takes Low at once, choice still Auto, nothing saved as
##   the player's;
## - a manual Medium at 10 fps is kept (no drop, no change on resume) and named heavy once;
## - a manual Low is never named heavy (nothing is lower), also after a fresh pick, and does not
##   hold the governor (QualityKeep.holds_governor: only a manual level above Low does; fix 3d);
## - a struggle at Low resets the calm count (it can't climb back on the calm sessions around it);
## - three calm sessions take a step back, as before; from the Blocks level the way up is Low first.
## Build 20 T5 (F 2026-12-10), Auto's live steps (quality_keep.gd `_live_frame`), on real frame counts:
## - a steady 12 fps on Auto Medium steps down to Low in the session, choice still Auto, nothing saved
##   as the player's and no auto_drop from the live step itself;
## - dips (3 s at 8 fps in every 10 s, the rest 40 fps) and a slow start inside LIVE_SETTLE never step;
## - two calm minutes at the lower level with the governor at its top step back up, never above the
##   device's level; a second drop after that locks the steps up for the session;
## - heat (thermal.gd, forced): hot = no step up, and a struggling session is not held against the
##   next launch; severe = the floor is LIVE_HOT_FPS (24 fps steps down, at no heat it doesn't);
##   headroom maps onto Android's levels;
## - a manual level and a held governor never step;
## - the session verdict remembers a live drop to Low and uses only cool city frames;
## - switching between Auto and manual starts fresh, and New Game preserves Experimental.
## Graphics settings review (2026-12-24):
## - Medium at 34-50 fps is kept (Low caps at 30) but earns no calm session; under 33 it still drops;
## - steps down measured on another level of the phone's are forgotten, a new build needs one calm session;
## - three smooth sessions rise one level at the next launch, never past Ultra; too slow there, driving or in
##   the air, steps back live and stays back; so does a session that died, however late; no Ultra under 5 GiB; a heavy flight or a
##   slow session starts the count again.
## The Blocks level (2026-12-25): earned by a cool struggle at Low, left through Low, saved as Low for older builds;
## and the switch to it in play (block_swap.gd) keeps the record, the story and the car's place.
## Prints `check_quality_keep: OK` and exits 0, else the problems and exits 1. No map, ~1 s.

const QualityKeep := preload("res://scripts/quality_keep.gd")
const Settings := preload("res://scripts/settings.gd")
const Tiers := preload("res://scripts/tiers.gd")
const Main := preload("res://scripts/main.gd")
const Rivals := preload("res://scripts/rivals.gd")
const SectorStreamer := preload("res://scripts/sector_streamer.gd")
const Thermal := preload("res://scripts/thermal.gd")
const Fakes := preload("res://tools/fakes.gd")
const BlockSwap := preload("res://scripts/block_swap.gd")
const Wallet := preload("res://scripts/wallet.gd")

const PATH := "user://check_quality_keep.cfg"
const SAVE := "user://check_quality_keep_save.cfg"
const SCENE := "user://check_quality_keep.tscn"

var problems: PackedStringArray = []


## The parts of main.gd that quality_keep.gd reads and calls.
class FakeMain:
	extends RefCounted
	var keep: QualityKeep
	var settings: Object
	var quality := Tiers.MEDIUM
	var quality_choice := Tiers.AUTO
	var auto_quality := Tiers.MEDIUM
	var governor := {"late_share": 0.0, "held": false, "gpu": 2, "cpu": 2, "interval_ms": 1000.0 / 60.0}
	var _wide := false
	var flying := false
	var title: Object = null
	var _opening_on := false
	var hud: Object = null
	var applied := 0
	var t := 0.0

	func _clock_s() -> float:
		return t

	func _set_quality(choice: int) -> void:
		quality_choice = choice
		quality = auto_quality if choice == Tiers.AUTO else choice
		keep.applied(quality)
		applied += 1


## Drive the real street trial with a scripted wall clock, cap and thermometer.
class StreetDrive:
	extends RefCounted
	var _keep := QualityKeep.new()
	var quality := Tiers.LOW
	var quality_choice := Tiers.LOW
	var settings := Settings.new()
	var flags := {"bench": false, "probe": false, "view_bench": ""}
	var _phone_bench := false
	var _cap := 60
	var title: Object
	var _opening_on := false
	var car := {"vel": Vector3.FORWARD * 5.0}
	var cap_updates := 0
	var style_updates := 0

	func _apply_fps(_keep_window: bool) -> void:
		cap_updates += 1
		_cap = Tiers.frame_cap(quality, settings.fps, _keep.enhanced_street(quality_choice, quality), -1, false)

	func _apply_style() -> void:
		style_updates += 1

	func drive(fps: int, seconds: int, own_street := true) -> void:
		_keep.heat = Thermal.status()
		for i in fps * seconds:
			_keep.street_frame(self, 1.0 / fps, own_street)


## What block_swap.gd reads and calls of main.gd, with the real wallet, settings and QualityKeep on scratch files.
class SwapMain:
	extends Node
	var flags := {"_flag_model": ""}
	var settings: Object
	var wallet: Node
	var _keep := QualityKeep.new()
	var _pause: Object
	var play_stats: Object = null
	var missions: Object = null
	var _phone_bench := false
	var quality := Tiers.LOW
	var quality_choice := Tiers.AUTO
	var auto_quality := Tiers.LOW
	var flying := false
	var on_quest := false
	var held := false
	var short := false
	var jobs: Object = self
	var car := Node3D.new()
	var hud := Fakes.Hud.new()
	var map := Fakes.FlatMap.new()
	var activities: Object = self
	var start_at := Vector3.ZERO
	var _resume_yaw := 0.0
	var start_in_tunnel := false

	func _quest_running() -> bool:
		return on_quest

	func focus(running: bool, _missions: Object) -> bool:
		return running

	func automatic_offers_held() -> bool:
		return held

	func short_on() -> bool:
		return short

	func _remember_frame(_dt: float, _now: bool) -> void:
		wallet.remember_spot(car.global_position, car.rotation.y, false, 1000, 1.0)


## Main's real viewport and New Game handlers, with no city to load.
class TestGame extends Main:
	func _ready() -> void:
		set_process(false)
		_pause = PauseReasons.new(get_tree())
		_pause.city_drawn_changed.connect(_draw_city)


class LoadFixture extends SectorStreamer:
	func _make(_key: Vector2i) -> void:
		_task_root = Node3D.new()


func _expect(ok: bool, what: String) -> void:
	print("  %s %s" % ["ok  " if ok else "FAIL", what])
	if not ok:
		problems.append(what)


func _settings() -> Object:
	var s: Object = Settings.new()
	s.path = PATH
	s.persistent = true
	s.load_file()
	return s


## A launch: settings from the file, Auto's level from `base` less the saved steps.
func _launch(base: int, choice := Tiers.AUTO) -> Array:
	var m := FakeMain.new()
	m.settings = _settings()
	m.settings.quality = choice
	var keep := QualityKeep.new()
	m.keep = keep
	m.auto_quality = keep.auto_level(m, base)
	m.quality_choice = choice
	m.quality = m.auto_quality if choice == Tiers.AUTO else choice
	Tiers.blocks = Tiers.wants_blocks(choice, m.auto_quality, "", int(m.settings.auto_blocks) > 0)  # block_swap.gd launch
	keep.applied(m.quality)
	return [m, keep]


## `seconds` of play with `late` of the refreshes missed (10 fps at a 60 cap: 0.83). The session
## verdict reads `late`; the frames come at 60 a second so the live steps (which count frames) stay
## out of these cases (`_live` drives them).
func _play(m: FakeMain, keep: RefCounted, seconds: float, late: float) -> void:
	m.governor["late_share"] = late
	var dt := 1.0 / 60.0
	var n := int(seconds / dt)
	for i in n:
		m.t += dt
		keep.frame(m, dt)


func _fresh() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH + ".bak"))


## A load stall earns no play time, and backgrounding cleanly preserves the chosen tier on disk.
func _experimental_guard() -> void:
	_fresh()
	var r := _launch(Tiers.HIGH, Tiers.EXPERIMENTAL)
	var m: FakeMain = r[0]
	var keep: QualityKeep = r[1]
	keep.launch(m)
	m.t += QualityKeep.PENDING_CLEAR_S + 1.0
	keep.frame(m, m.t)
	_expect(bool(m.settings.quality_pending), "D06 a slow load cleared the Experimental guard on its first frame")
	_play(m, keep, QualityKeep.PENDING_CLEAR_S + 1.0, 0.0)
	_expect(not m.settings.quality_pending, "D06 sustained play clears the Experimental guard")

	await process_frame
	var main := TestGame.new()
	root.add_child(main)
	main.settings = _settings()
	main.settings.quality = Tiers.EXPERIMENTAL
	main.quality_choice = Tiers.EXPERIMENTAL
	main._keep.launch(main)
	_expect(bool(_settings().quality_guarded), "D06 an interrupted Experimental launch still falls back to Ultra")
	main._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	_expect(_settings().quality == Tiers.EXPERIMENTAL, "D06 an orderly background before 10 seconds made the next launch drop to Ultra")
	main._keep.resumed(main)
	_expect(bool(_settings().quality_guarded), "D06 resuming an unfinished Experimental trial re-arms the guard")

	# Reload an empty scene through the real SceneTree call, without loading the city.
	var blank := Node.new()
	var scene := PackedScene.new()
	scene.pack(blank)
	blank.free()
	scene.take_over_path("res://tools/check_quality_keep_reload.tscn")
	main.scene_file_path = scene.resource_path
	current_scene = main
	main.wallet = Main.Wallet.new()
	main.wallet.persistent = false
	main.add_child(main.wallet)
	main._on_new_game()
	_expect(main._new_game_pending and _settings().quality == Tiers.EXPERIMENTAL and not _settings().quality_guarded,
			"S3-17 New Game disarms Experimental before the reload")
	await scene_changed
	current_scene.free()


func _city_sampling() -> void:
	var main := TestGame.new()
	main.settings = Settings.new()
	main.settings.persistent = false
	main.view = SubViewportContainer.new()
	main.sv = SubViewport.new()
	main.sv.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	main.cam = Camera3D.new()
	main.cam.size = 20.0
	main._stats = Main.BenchStats.new()
	main._stats.last_ms = 80.0
	main.flags.m = main
	main.flags.parse_with(PackedStringArray(["--governor=on"]))
	main.quality_choice = Tiers.AUTO
	main.quality = main._keep.auto_level(main, Tiers.MEDIUM)
	main.add_child(main.view)
	main.view.add_child(main.sv)
	main.sv.add_child(main.cam)
	root.add_child(main)
	await process_frame
	main.governor.reset(main._clock_s())
	main._govern()
	var sampled: float = main._keep._auto_s
	var live_sampled: float = main._keep._sec_t
	var settle: float = main._keep._live_settle
	var refreshes: int = main.governor._n
	_expect(is_equal_approx(sampled, 0.08) and live_sampled == 0.0
			and is_equal_approx(settle, QualityKeep.LIVE_SETTLE - 0.08),
			"a drawn city supplies the measured wall interval to both Auto windows")
	var old_mode := main.sv.render_target_update_mode
	main.set_city_drawn(false)
	main._pause.hold(Main.PauseReasons.MAP)
	main.set_city_drawn(true)
	_expect(not main.view.visible and main.sv.render_target_update_mode == SubViewport.UPDATE_DISABLED,
			"the map still covers the city after a pixel game closes")
	main._govern()
	_expect(main.governor.held and main.governor._n == refreshes and main._keep._auto_s == sampled
			and main._keep._live_settle == settle, "S3-61 an undrawn city supplies no governor or Auto samples")
	main._pause.hold(Main.PauseReasons.SETTINGS)
	main._pause.release(Main.PauseReasons.MAP)
	_expect(main.view.visible and main.sv.render_target_update_mode == old_mode and paused,
			"closing the opaque map restores the viewport under translucent settings")
	main._pause.release_all()
	main._stats.last_ms = 200.0
	main._govern()
	_expect(not main.governor.held and main._keep._auto_s == sampled and main._keep._sec_t == 0.0
			and main.governor._n == 0, "discard the paused frame and break the live window")
	main._stats.last_ms = 50.0
	main._govern()
	main._govern()
	_expect(is_equal_approx(main._keep._auto_s, sampled + 0.05), "S3-61 a fresh draw resumes sampling exactly once")
	main.governor._last_tick = main._clock_s() - 2.0
	main._stats.last_ms = 80.0
	main._govern()
	_expect(is_equal_approx(main._keep._auto_s, sampled + 0.05) and main._keep._sec_t == 0.0,
			"a short stale sample across a long tick gap earns no verdict time")
	_live_bench_pause(main)
	_blocking_load(main)
	await _population_drop(main)
	main.free()


func _live_bench_pause(main: TestGame) -> void:
	var previous_flags := main.flags
	var previous_stats := main._stats
	main.flags = Main.DevFlags.new()
	main.flags.m = main
	main.flags.parse_with(PackedStringArray(["--view-bench=live"]))
	var stats := Main.BenchStats.new()
	main._stats = stats
	stats.view_rid = main.sv.get_viewport_rid()
	stats.screen_rid = root.get_viewport_rid()
	stats.profile = true
	stats.start()
	var speed := Main.BenchStats.LIVE_SPEED + 1.0
	var cap := Main.BenchStats.LIVE_CAP
	for interruption in ["map pause", "background"]:
		stats._last_usec -= 600_000_000
		stats._ticks_at -= 1200
		if interruption == "map pause":
			main._pause.hold(Main.PauseReasons.MAP)
			main._pause.release(Main.PauseReasons.MAP)
		else:
			var choice := main.quality_choice
			main.quality_choice = Tiers.LOW
			main.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
			main.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
			main.quality_choice = choice
		var ticks_before := stats._ticks
		var frames_before := stats.frames.size()
		var moving := stats.sample_live(cap, speed)
		_expect(moving == 0.0 and stats.frames.size() == frames_before and stats._ticks == ticks_before
				and stats._ticks_at == Engine.get_physics_frames(), "%s: live view bench discards the gap while the car keeps its speed" % interruption)
		frames_before = stats.frames.size()
		stats._last_usec -= 33_333
		_expect(stats.sample_live(cap, speed) > 0.0 and stats.frames.size() == frames_before + 1,
				"%s: the next moving frame is scored" % interruption)
	main.flags = previous_flags
	main._stats = previous_stats


func _blocking_load(main: TestGame) -> void:
	var streamer := LoadFixture.new()
	var key := Vector2i.ZERO
	streamer.keys.append(key)
	streamer._state[key] = {"s": SectorStreamer.QUEUED}
	streamer.map = Main.MapBuilder.new()
	streamer._sectors = Node3D.new()
	streamer.map.add_child(streamer._sectors)
	streamer.add_child(streamer.map)
	root.add_child(streamer)
	streamer.map.open_maps(streamer.keys, 1)
	main.streamer = streamer
	main._stats = main._make_stats()
	var stats := main._stats
	main.governor.reset(main._clock_s())
	var played: float = main._keep._auto_s
	var settle: float = main._keep._live_settle
	stats.profile = true
	stats.start()
	stats._last_post = 1000000
	stats._phys0 = 1005000
	stats._proc0 = 1012000
	stats._pre = 1014000
	stats._record_post_draw(1016000)
	_expect(stats.last_ms == 16.0, "a previous draw is waiting when the forced sector load starts")
	streamer._load_now(key)
	main._govern()
	_expect(streamer.loads == 1 and main.governor.sample_ms == 0.0 and main._keep._auto_s == played
			and main._keep._sec_t == 0.0, "the load tick breaks continuity before that frame draws")
	stats._proc0 = 1028000
	stats._pre = 1412000
	stats._record_post_draw(1416000)
	_expect(stats.take_live()["worst"] == 400.0, "the overlay still measures the 400 ms blocking load")
	main._govern()
	_expect(main.governor.sample_ms == 0.0 and main.governor._n == 0 and main._keep._auto_s == played
			and main._keep._live_settle == settle,
			"the next tick discards the stalled draw interval from the governor and saved Auto verdict")
	stats._proc0 = 1428000
	stats._pre = 1430000
	stats._record_post_draw(1432000)
	main._govern()
	_expect(main.governor.sample_ms == 16.0 and is_equal_approx(main._keep._auto_s, played + 0.016)
			and is_equal_approx(main._keep._live_settle, settle - 0.016),
			"the next clean draw resumes Auto sampling")
	var samples := stats._samples
	_expect(samples.physics_ms[0] == 7.0 and samples.submit_ms[0] == 2.0
			and Main.BenchStats.distribution(samples.process_ms).p95 == 384.0,
			"the moving diagnostic still records the process spike and separates physics and submission")
	var old_mode := main.fcam.mode
	main.fcam.set_mode(Main.FollowCamera.VIEW_HIGH)
	main._camera_source = "vehicle"
	stats.last_ms = 50.0
	main._govern()
	_expect(is_equal_approx(main._keep._auto_s, played + 0.016), "a temporary tunnel camera earns no Auto verdict time")
	main.settings.quality_pending = true
	main._keep._pending_s = QualityKeep.PENDING_CLEAR_S - 0.04
	var air := main._keep._air_s
	main.flying = true
	main._wide = true
	main.governor.tick(main._clock_s(), true)  # the take-off boundary discards one sample
	stats.last_ms = 50.0
	main._govern()
	_expect(is_equal_approx(main._keep._air_s, air + 0.05) and not main.settings.quality_pending,
			"flight with Behind selected still counts air time and clears pending quality")
	main.flying = false
	main._wide = false
	main.governor.tick(main._clock_s(), false)
	main.fcam.set_mode(old_mode)
	main._camera_source = "player"
	# The fixture has no city owners (sky, traffic, etc.) to profile.
	stats = Main.BenchStats.new()
	stats.view_rid = main.sv.get_viewport_rid()
	stats.screen_rid = root.get_viewport_rid()
	stats.profile = true
	stats.start()
	stats._last_usec -= 600000000
	_expect(stats.sample_live(30, 0.0) == 0.0 and stats.frames.is_empty(),
			"ten minutes parked cannot complete a live drive")
	_expect(stats.sample_live(30, 8.0) == 0.0 and stats.frames.is_empty(),
			"moving again starts a fresh interval")
	stats._last_usec -= 33000
	_expect(stats.sample_live(30, 8.0) >= 0.033 and stats.frames.size() == 1,
			"live time counts the moving wall interval")
	_expect(stats.sample_live(60, 8.0) < 0 and stats.frames.size() == 1,
			"a changed cap invalidates live scoring before the next sample")
	main.streamer = null
	streamer.free()


## Exercise the real quality wiring on both sides of a live step. Resetting the governor
## here used to increase both populations even as Auto was asking for less work.
func _population_drop(main: TestGame) -> void:
	main._started = true
	main.post_mat = ShaderMaterial.new()
	main.post_mat.shader = load("res://shaders/post.gdshader")
	main.sun = DirectionalLight3D.new()
	main.tod = Main.TimeOfDay.new()
	main.tod.setup(Environment.new(), main.sun, main.post_mat, -45.0)
	main.weather = Main.Weather.new()
	main.traffic = Main.Traffic.new()
	main.walkers = Main.Pedestrians.new()
	main.auto_quality = Tiers.MEDIUM
	main._set_quality(Tiers.AUTO, false)
	for i in 600:
		main.governor.frame(50.0, 30.0)
		main.governor.tick(main.governor._start + (i + 1) * 0.05, false, false)
	main._apply_traffic()
	var density := main.traffic.density
	var people := main.walkers.limit
	main.auto_quality = Tiers.LOW
	main._set_quality(Tiers.AUTO, false)
	_expect(main.governor.cpu == 0 and main.traffic.density < density and main.walkers.limit < people,
			"trimmed Medium to Low decreases both actual populations")
	main._set_quality(Tiers.LOW, false)
	_expect(main.governor.cpu == 0, "switching to manual Low keeps the active governor trims")
	var platform := Tiers.blocks_platform_override
	Tiers.blocks_platform_override = "iOS"
	main._set_quality(Tiers.BLOCKS, false)
	Tiers.blocks_platform_override = platform
	_expect(main.quality_choice == Tiers.LOW and main.quality == Tiers.LOW,
			"an in-session Blocks choice on iOS applies and keeps Low")
	main._set_quality(Tiers.HIGH, false)
	_expect(main.governor.cpu == Main.Governor.TOP and main.governor.gpu == Main.Governor.TOP,
			"a manual High choice restores its own extras")
	await _road_body_swaps(main)
	for node: Node in [main.weather, main.tod, main.sun, main.traffic, main.walkers, main.wet_streaks]:
		node.free()


func _road_body_swaps(main: TestGame) -> void:
	var map := Fakes.FlatMap.new()
	root.add_child(map)
	var graph := Main.LaneGraph.new({"nodes": [0.0, 0.0, 1200.0, 0.0], "scc": [1, 1],
			"ctrl": [], "poles": [], "portals": [],
			"edges": [{"a": 0, "b": 1, "p": [0.0, 0.0, 1200.0, 0.0], "k": "primary",
					"n": 2, "lw": 3.25, "o": 1.6, "v": 13.9, "s0": 1.0, "s1": 1199.0}]}, map)
	var traffic := main.traffic
	traffic.spawning = false
	traffic.set_process(false)
	traffic.set_physics_process(false)
	map.add_child(traffic)
	await traffic.setup(graph, map, main.cam, {})
	main.car = Main.Car.new()
	main.car.process_mode = Node.PROCESS_MODE_DISABLED
	map.add_child(main.car)
	main.trams = Main.Trams.new()
	main.rivals = Rivals.new()
	var car := traffic.add_car(0, 0, 30.0, 1, Color.SLATE_GRAY, Main.Traffic.DRESS_WEDDING)
	var taxi := traffic.add_crazy(0, 0, 55.0, 3)
	var patrol := traffic.add_police(0, 1, 40.0)
	patrol.lights = true
	var bus_driver := traffic.add_bus(0, 0, 80.0)
	var van_driver := traffic.add_crazy(0, 0, 104.0, 2)
	van_driver.hazard = true
	var clock := [22.49]
	var buses := Main.Buses.new()
	buses.traffic = traffic
	buses.clock = func() -> Dictionary: return {"hour": clock[0], "weekday": 1}
	buses.vehicle = func() -> Array: return [Vector3.ZERO, 0.0, false]
	buses.focus = func() -> Vector3: return Vector3.ZERO
	var bodies := traffic._mm.duplicate()
	var bus := bodies[Main.Traffic.Kind.BUS] as MultiMesh
	var day_mesh := bus.mesh
	var van_mm := bodies[Main.Traffic.Kind.VAN] as MultiMesh
	var rich_van := van_mm.mesh
	var car_mm := bodies[Main.Traffic.Kind.CAR] as MultiMesh
	var taxi_mm := bodies[Main.Traffic.Kind.TAXI] as MultiMesh
	var patrol_mm := bodies[Main.Traffic.Kind.POLICE] as MultiMesh
	var rich_car := car_mm.mesh
	var rich_taxi := taxi_mm.mesh
	var rich_patrol := patrol_mm.mesh
	var layout := _pool_layout(traffic)
	_expect(traffic._rich_bodies and Main.Models._car_bodies.has(false) and Main.Models._taxi_bodies.has(false)
			and Main.Models._police_bodies.has(false) and Main.Models._van_bodies.has(false)
			and Main.Models._bus_bodies.has(false) and Main.Traffic._bus_night.has(false)
			and Main.Traffic._bus_night.has(true), "a rich launch prewarms all lean fallbacks and both night signs")
	var lean_van := Main.Models.traffic_mesh(Main.Traffic.Kind.VAN, false)
	for choice in [Tiers.MEDIUM, Tiers.AUTO]:
		var upgrade: int = Tiers.HIGH if choice != Tiers.AUTO else Tiers.AUTO
		main.car.forward_speed = -5.0
		main.auto_quality = Tiers.MEDIUM
		main._set_quality(choice, false)
		var lean_car := car_mm.mesh
		var lean_taxi := taxi_mm.mesh
		var lean_patrol := patrol_mm.mesh
		_expect(lean_car != rich_car and lean_taxi != rich_taxi and lean_patrol != rich_patrol
				and lean_taxi == Main.Models.traffic_mesh(Main.Traffic.Kind.TAXI, false) and not traffic._rich_bodies
				and van_mm.mesh == lean_van and van_mm.mesh != rich_van
				and bus.mesh == Main.Models.bus_mesh(false) and bus.mesh != day_mesh,
				"%s drops all five body meshes immediately" % Tiers.NAMES[main.quality])
		main.auto_quality = Tiers.HIGH
		main._set_quality(upgrade, false)
		car.v = 8.0
		taxi.v = 8.0
		var start := car.pos
		var taxi_start := taxi.pos
		# The offscreen driver may skip an alternate tick.
		for i in 4:
			main._feed_life(main.car.global_position)
			traffic._process(1.0 / 60.0)
		_expect(car.pos.distance_to(start) > 0.02 and taxi.pos.distance_to(taxi_start) > 0.02,
				"the fixture's CAR and TAXI move during the queued upgrade")
		_expect(traffic.body_upgrade_pending and car_mm.mesh == lean_car and taxi_mm.mesh == lean_taxi and patrol_mm.mesh == lean_patrol,
				"a queued upgrade waits while the player reverses")
		var before := (traffic._buf[Main.Traffic.Kind.BUS] as PackedFloat32Array).duplicate()
		clock[0] = 22.5
		buses.tick(0.0)
		main._feed_life(main.car.global_position)
		_expect(traffic.body_upgrade_pending and bus.mesh == Main.Traffic.night_bus_mesh(false)
				and bus.visible_instance_count == 1 and bus_driver.active and van_driver.active and van_mm.mesh == lean_van
				and traffic._buf[Main.Traffic.Kind.BUS] == before, "at 22:30 the occupied BUS takes its lean night sign during the pending upgrade")
		main.auto_quality = Tiers.MEDIUM
		main._set_quality(choice, false)
		main.car.forward_speed = 0.0
		main._feed_life(main.car.global_position)
		_expect(not traffic.body_upgrade_pending and car_mm.mesh == lean_car and taxi_mm.mesh == lean_taxi and patrol_mm.mesh == lean_patrol,
				"a newer downgrade cancels the queued upgrade")
		main.auto_quality = Tiers.HIGH
		main._set_quality(upgrade, false)
		main.car.forward_speed = Main.Car.DETAIL_SWAP_SPEED
		main._feed_life(main.car.global_position)
		_expect(traffic.body_upgrade_pending and car_mm.mesh == lean_car and taxi_mm.mesh == lean_taxi,
				"the upgrade waits at the speed threshold")
		var counts: Array[int] = []
		for kind in bodies.size():
			var expected := 0 if kind == Main.Traffic.Kind.BIKE else 1
			_expect(bodies[kind].visible_instance_count == expected, "body swap fixture holds %d of kind %d" % [expected, kind])
			counts.append(expected)
		var before_car := [car.pos, car.paint, car.shape, car.dress]
		var before_taxi := [taxi.pos, taxi.paint, taxi.shape, taxi.slot]
		var before_patrol := [patrol.pos, patrol.paint, patrol.shape, patrol.lights]
		var before_van := [van_driver.pos, van_driver.paint, van_driver.shape, van_driver.slot, van_driver.hazard]
		var buffers: Array[PackedFloat32Array] = []
		for buffer in traffic._buf:
			buffers.append(buffer.duplicate())
		main.car.forward_speed = Main.Car.DETAIL_SWAP_SPEED - 0.01
		main._feed_life(main.car.global_position)
		_expect(not traffic.body_upgrade_pending and car_mm.mesh == rich_car and taxi_mm.mesh == rich_taxi
				and patrol_mm.mesh == rich_patrol and van_mm.mesh == rich_van and bus.mesh == Main.Traffic.night_bus_mesh(true),
				"dropping below the speed threshold restores all cached rich meshes")
		_expect(traffic._mm == bodies and traffic._buf == buffers and _pool_layout(traffic) == layout
				and _visible_counts(bodies) == counts
				and before_car == [car.pos, car.paint, car.shape, car.dress]
				and taxi.active and before_taxi == [taxi.pos, taxi.paint, taxi.shape, taxi.slot]
				and before_patrol == [patrol.pos, patrol.paint, patrol.shape, patrol.lights]
				and before_van == [van_driver.pos, van_driver.paint, van_driver.shape, van_driver.slot, van_driver.hazard]
				and traffic.night_sign,
				"manual and Auto swaps keep the drivers, buffers, bounds, counts, materials, shadows and night bus sign")
		clock[0] = 5.0
		buses.tick(0.0)
		_expect(bus.mesh == day_mesh, "at 05:00 the bus returns to its rich day mesh")
	buses.free()
	main.trams.free()
	main.rivals.free()
	map.remove_child(traffic)
	map.free()


func _visible_counts(bodies: Array) -> Array[int]:
	var counts: Array[int] = []
	for mm: MultiMesh in bodies:
		counts.append(mm.visible_instance_count)
	return counts


func _pool_layout(traffic: Main.Traffic) -> Array:
	var layout := [traffic.get_child_count()]
	for child in traffic.get_children():
		if child is MultiMeshInstance3D:
			var mm: MultiMesh = child.multimesh
			layout.append([mm, mm.instance_count, mm.custom_aabb, child.material_override, child.cast_shadow])
	return layout


func _initialize() -> void:
	_fresh()
	print("a phone at 10 fps on Auto Medium:")
	var r := _launch(Tiers.MEDIUM)
	var m: FakeMain = r[0]
	_play(m, r[1], 200.0, 0.83)
	_expect(int(m.settings.auto_drop) == 1, "3 minutes at 10 fps earn one step down (auto_drop %d)" % m.settings.auto_drop)
	_expect(bool(m.settings.last_save_ok), "the step is on disk (last_save_ok)")
	_expect(m.quality == Tiers.MEDIUM, "the session itself stays Medium until it leaves (%s)" % Tiers.NAMES[m.quality])
	r[1].resumed(m)
	_expect(m.quality == Tiers.LOW and m.quality_choice == Tiers.AUTO and m.applied == 1,
			"back from the background: Auto at Low, choice Auto, applied once (%s, %d, %d)" % [Tiers.NAMES[m.quality], m.quality_choice, m.applied])
	_expect(int(m.settings.quality) == Tiers.AUTO, "the settings still say Auto (%d)" % m.settings.quality)
	r[1].resumed(m)
	_expect(m.applied == 1, "a second resume with nothing new changes nothing (%d)" % m.applied)
	var cold := _launch(Tiers.MEDIUM)
	_expect((cold[0] as FakeMain).quality == Tiers.LOW, "a cold launch reads the step: Low (%s)" % Tiers.NAMES[(cold[0] as FakeMain).quality])

	print("a struggle at Low:")
	var c: FakeMain = cold[0]
	c.settings.auto_calm = 2
	c.settings.save()
	_play(c, cold[1], 200.0, 0.83)
	_expect(int(c.settings.auto_calm) == 0 and int(c.settings.auto_drop) == 1,
			"resets the calm count, no deeper than Low (calm %d, drop %d)" % [c.settings.auto_calm, c.settings.auto_drop])

	print("calm sessions:")
	for i in 3:
		var b := _launch(Tiers.MEDIUM)
		_play(b[0], b[1], 200.0, 0.0)
	_expect(int(_settings().auto_drop) == 1, "that struggle earned blocks: calm there leads to Low, not past it (drop %d)" % _settings().auto_drop)
	for i in 3:
		var k := _launch(Tiers.MEDIUM)
		_play(k[0], k[1], 200.0, 0.0)
	_expect(int(_settings().auto_drop) == 0, "three calm sessions take the step back (drop %d)" % _settings().auto_drop)

	_fresh()
	var warm := _launch(Tiers.HIGH)
	var wm: FakeMain = warm[0]
	_play(wm, warm[1], 200.0, 0.83)
	warm[1].resumed(wm)
	_play(wm, warm[1], 20.0, 0.83)
	_expect(int(wm.settings.auto_drop) == 1, "D07 a resumed session needs a fresh three-minute sample")
	_play(wm, warm[1], 180.0, 0.83)
	warm[1].resumed(wm)
	_expect(wm.quality == Tiers.LOW, "D07 Auto after two struggling sessions in one process: %s (want Low)" % Tiers.NAMES[wm.quality])
	for i in 2:
		_play(wm, warm[1], 200.0, 0.0)
		warm[1].resumed(wm)
	_expect(int(wm.settings.auto_calm) == 2, "D07 unchanged resumes each count a fresh calm session")
	_play(wm, warm[1], 200.0, 0.0)
	warm[1].resumed(wm)
	_expect(wm.quality == Tiers.MEDIUM, "D07 unchanged resumes still count calm sessions towards recovery")

	print("a level the player picked:")
	_fresh()
	var p := _launch(Tiers.HIGH, Tiers.MEDIUM)
	var pm: FakeMain = p[0]
	_play(pm, p[1], 200.0, 0.83)
	_expect(int(pm.settings.auto_drop) == 0, "manual Medium at 10 fps earns no Auto step (drop %d)" % pm.settings.auto_drop)
	p[1].resumed(pm)
	_expect(pm.quality == Tiers.MEDIUM and pm.applied == 0, "resume keeps the player's Medium (%s)" % Tiers.NAMES[pm.quality])
	_expect(bool(p[1]._heavy_said), "a heavy manual Medium is named once (the note above Low)")

	# Fix 3d (2026-12-10): at a manual Low there is nothing lower, so no "heavy" note, and the governor's
	# cuts run there (held only on a manual level above Low; never at Auto).
	print("a manual Low:")
	_fresh()
	var lo := _launch(Tiers.HIGH, Tiers.LOW)
	var lm: FakeMain = lo[0]
	_play(lm, lo[1], 200.0, 0.83)
	_expect(not bool(lo[1]._heavy_said), "a heavy manual Low says nothing (Settings has nothing lower)")
	lm.quality_choice = Tiers.MEDIUM
	lm.quality = Tiers.MEDIUM
	lo[1].chosen(lm, false)
	lm.quality_choice = Tiers.LOW
	lm.quality = Tiers.LOW
	lo[1].chosen(lm, false)
	_play(lm, lo[1], 200.0, 0.83)
	_expect(not bool(lo[1]._heavy_said), "picking Low again (chosen re-arms) still says nothing at Low")
	_expect(not QualityKeep.holds_governor(Tiers.LOW, Tiers.LOW), "a manual Low leaves the governor's cuts on")
	_expect(QualityKeep.holds_governor(Tiers.MEDIUM, Tiers.MEDIUM) and QualityKeep.holds_governor(Tiers.EXPERIMENTAL, Tiers.EXPERIMENTAL),
			"a manual Medium or Max holds the governor")
	_expect(not QualityKeep.holds_governor(Tiers.AUTO, Tiers.LOW) and not QualityKeep.holds_governor(Tiers.AUTO, Tiers.HIGH),
			"Auto never holds the governor")
	var src := FileAccess.get_file_as_string("res://scripts/main.gd")
	_expect(src.contains("QualityKeep.holds_governor(quality_choice, quality)") and not src.contains("or quality_choice != Tiers.AUTO) and flags._flag_governor"),
			"main.gd _govern holds the governor by holds_governor, not by any manual level")

	await _experimental_guard()
	_wall_windows()
	_street_trial()
	_live_boundaries()
	_live_steps()
	_race_view()
	_verdict_samples()
	_photo_samples()
	_choice_changes()
	_live_steps_kept()
	_auto_edges()
	_medium_floor()
	_old_steps()
	_rises()
	await _block_switch()
	await _city_sampling()
	Thermal.forced = -2
	_fresh()
	if problems.is_empty():
		print("check_quality_keep: OK (live and saved Auto steps, cool city samples, fresh choices, Experimental guard)")
		quit(0)
	else:
		for line in problems:
			print("check_quality_keep: FAIL %s" % line)
		quit(1)


## The fallback changes only the rendering trial, once per launch. Seven slow
## seconds in a complete window are fine. The eighth must come from moving play.
func _street_trial() -> void:
	QualityKeep._session_street_fallback = ""
	var drive := StreetDrive.new()
	var keep := drive._keep
	keep.strong = true
	Thermal.forced = Thermal.NONE
	drive.settings.fps = 60
	drive.settings.quality = Tiers.LOW
	drive.drive(40, 5)
	_expect(keep._street_slow.is_empty(), "the first five seconds are settle and never counted")
	drive.drive(40, 7)
	drive.drive(50, 3)
	_expect(keep.street_fallback.is_empty() and keep._street_slow.count(true) == 7,
			"only rates strictly below 50 count, and seven slow moving seconds are allowed")
	drive.drive(40, 10, false)
	keep.borrowed = true
	drive.drive(40, 10)
	keep.borrowed = false
	drive.car.vel = Vector3.ZERO
	drive.drive(40, 10)
	_expect(keep.street_fallback.is_empty() and keep._street_slow.count(true) == 7,
			"flight, borrowed and stopped seconds do not enter the moving window")
	drive.car.vel = Vector3.FORWARD * 5.0
	drive.drive(60, 7)
	drive.drive(45, 7)
	_expect(keep.street_fallback.is_empty(), "seven slow seconds among the latest ten still qualify")
	drive.drive(45, 1)
	_expect(not keep.enhanced_street(Tiers.LOW, Tiers.LOW) and not keep.enhanced_street(Tiers.MEDIUM, Tiers.MEDIUM)
			and drive._cap == 30 and drive.cap_updates == 1 and drive.style_updates == 1
			and drive.settings.quality == Tiers.LOW and drive.quality == Tiers.LOW,
			"eight of ten restores the ordinary cap and image together, leaving the tier saved")
	drive.drive(60, 20)
	_expect(drive.cap_updates == 1 and drive.style_updates == 1 and not keep.street_fallback.is_empty(),
			"a cool fast stretch cannot restart the trial in the same session")

	var hot := StreetDrive.new()
	hot._keep.strong = true
	_expect(not hot._keep.enhanced_street(Tiers.LOW, Tiers.LOW), "the fallback survives a city scene reload")
	QualityKeep._session_street_fallback = ""
	hot.quality = Tiers.MEDIUM
	hot.quality_choice = Tiers.MEDIUM
	hot.settings.fps = 30
	hot._cap = 30
	Thermal.forced = Thermal.MODERATE
	hot.drive(30, 20)
	_expect(hot._keep.enhanced_street(Tiers.MEDIUM, Tiers.MEDIUM) and hot.style_updates == 0,
			"the player's 30 fps choice keeps the enhanced image even in heat")
	hot.settings.fps = 60
	hot._cap = 60
	hot.drive(60, 1)
	_expect(hot._keep.street_fallback.begins_with("heat") and hot.style_updates == 1 and hot._cap == 60,
			"moderate heat falls back immediately on Medium without lowering its cap")
	QualityKeep._session_street_fallback = ""
	hot.quality = Tiers.LOW
	hot.quality_choice = Tiers.LOW
	hot._cap = 60
	hot.drive(60, 1, false)
	_expect(hot._keep.street_fallback.begins_with("heat") and hot._cap == 30, "heat in Classic brings hand-picked Low's own cap back")
	QualityKeep._session_street_fallback = ""
	Thermal.forced = Thermal.NONE


## `seconds` of frames at `fps` (each frame dt = 1/fps), `late` of the refreshes missed.
func _live(m: FakeMain, keep: RefCounted, seconds: float, fps: float, late := 0.0) -> void:
	m.governor["late_share"] = late
	var dt := 1.0 / fps
	for i in int(seconds * fps):
		m.t += dt
		keep.frame(m, dt)


func _live_steps() -> void:
	print("Auto's live steps:")
	Thermal.forced = Thermal.NONE
	_fresh()
	var r := _launch(Tiers.MEDIUM)
	var m: FakeMain = r[0]
	var keep: RefCounted = r[1]
	_live(m, keep, 20.0, 12.0)
	_expect(m.quality == Tiers.MEDIUM, "no step inside LIVE_SETTLE (%s)" % Tiers.NAMES[m.quality])
	_live(m, keep, 40.0, 12.0)
	_expect(m.quality == Tiers.LOW and m.quality_choice == Tiers.AUTO, "a steady 12 fps steps Auto Medium down to Low live (%s)" % Tiers.NAMES[m.quality])
	_expect(int(m.settings.auto_drop) == 0 and int(m.settings.quality) == Tiers.AUTO, "the live step saves no drop and no player's level")
	_live(m, keep, 60.0, 12.0)
	_expect(m.quality == Tiers.LOW and m.applied == 1, "nothing below Low (applied %d)" % m.applied)
	_live(m, keep, LIVE_SETTLE() + 130.0, 60.0)
	_expect(m.quality == Tiers.MEDIUM, "two calm minutes step back up to Medium (%s)" % Tiers.NAMES[m.quality])
	_live(m, keep, 300.0, 60.0)
	_expect(m.quality == Tiers.MEDIUM, "never above the device's level (%s)" % Tiers.NAMES[m.quality])
	_live(m, keep, 60.0, 12.0)
	_expect(m.quality == Tiers.LOW, "a second struggle steps down again (%s)" % Tiers.NAMES[m.quality])
	_live(m, keep, 400.0, 60.0)
	_expect(m.quality == Tiers.LOW, "after it could not hold Medium, no more steps up this session (%s)" % Tiers.NAMES[m.quality])

	print("dips:")
	_fresh()
	r = _launch(Tiers.HIGH)
	m = r[0]
	keep = r[1]
	_live(m, keep, 31.0, 60.0)
	for i in 12:
		_live(m, keep, 3.0, 8.0)
		_live(m, keep, 7.0, 40.0)
	_expect(m.quality == Tiers.HIGH and m.applied == 0, "3 s dips in every 10 s never step (%s)" % Tiers.NAMES[m.quality])

	print("a busy governor holds the step up:")
	_fresh()
	r = _launch(Tiers.MEDIUM)
	m = r[0]
	keep = r[1]
	_live(m, keep, 60.0, 12.0)
	m.governor["gpu"] = 1
	_live(m, keep, LIVE_SETTLE() + 200.0, 60.0)
	_expect(m.quality == Tiers.LOW, "no step up while the governor has extras trimmed (%s)" % Tiers.NAMES[m.quality])

	print("heat:")
	_fresh()
	Thermal.forced = Thermal.MODERATE
	r = _launch(Tiers.MEDIUM)
	m = r[0]
	keep = r[1]
	_live(m, keep, 60.0, 12.0)
	_live(m, keep, LIVE_SETTLE() + 300.0, 60.0)
	_expect(m.quality == Tiers.LOW, "a hot phone never steps up (%s)" % Tiers.NAMES[m.quality])
	_fresh()
	var h := _launch(Tiers.MEDIUM)
	_play(h[0], h[1], 200.0, 0.83)
	_expect(int((h[0] as FakeMain).settings.auto_drop) == 0, "a struggle while hot is not held against the next launch (drop %d)" % (h[0] as FakeMain).settings.auto_drop)
	Thermal.forced = Thermal.NONE
	_fresh()
	r = _launch(Tiers.HIGH)
	_live(r[0], r[1], 60.0, 24.0)
	_expect((r[0] as FakeMain).quality == Tiers.HIGH, "24 fps at no heat is kept (steady 30-ish is fine)")
	Thermal.forced = Thermal.SEVERE
	_fresh()
	r = _launch(Tiers.HIGH)
	_live(r[0], r[1], 60.0, 24.0)
	_expect((r[0] as FakeMain).quality == Tiers.MEDIUM, "24 fps on a severely hot phone steps down (%s)" % Tiers.NAMES[(r[0] as FakeMain).quality])
	_expect(Thermal.from_headroom(0.5) == Thermal.NONE and Thermal.from_headroom(0.9) == Thermal.LIGHT
			and Thermal.from_headroom(0.96) == Thermal.MODERATE and Thermal.from_headroom(1.2) == Thermal.SEVERE,
			"headroom maps onto Android's levels (ADPF: 0.85 light, 0.95 act, 1.0 severe)")
	Thermal.forced = Thermal.NONE

	print("never for a picked level or a held governor:")
	_fresh()
	r = _launch(Tiers.HIGH, Tiers.MEDIUM)
	_live(r[0], r[1], 120.0, 12.0)
	_expect((r[0] as FakeMain).quality == Tiers.MEDIUM, "a manual Medium at 12 fps is kept")
	_fresh()
	r = _launch(Tiers.MEDIUM)
	(r[0] as FakeMain).governor["held"] = true
	_live(r[0], r[1], 200.0, 12.0, 0.83)
	_expect((r[0] as FakeMain).quality == Tiers.MEDIUM, "a held governor (bench, probe) holds the live steps")
	_expect(r[1]._auto_s == 0.0 and not r[1]._auto_done and _settings().auto_drop == 0,
			"held pressure earns no saved step")
	(r[0] as FakeMain).governor["held"] = false
	_play(r[0], r[1], 100.0, 0.0)
	_expect(not r[1]._auto_done, "released Auto needs its own full sample")


## F 2026-12-26, an iPhone 16 Pro Max at Medium: a slow race seen from behind took Auto's level down for the city too.
func _race_view() -> void:
	print("a race with a camera of its own:")
	Thermal.forced = Thermal.NONE
	_fresh()
	var r := _launch(Tiers.ULTRA)
	var m: FakeMain = r[0]
	var keep: RefCounted = r[1]
	keep.borrowed = true
	_live(m, keep, 120.0, 12.0, 0.8)
	_expect(m.quality <= Tiers.HIGH, "a slow race still steps down (%s)" % Tiers.NAMES[m.quality])
	_live(m, keep, 240.0, 12.0, 0.8)
	_expect(keep._auto_s == 0.0 and not keep._auto_done and int(m.settings.auto_drop) == 0,
			"the race's slow minutes count for no verdict (%.0f s, drop %d)" % [keep._auto_s, m.settings.auto_drop])
	keep.borrowed = false
	_live(m, keep, 1.0, 60.0)
	_expect(m.quality == Tiers.ULTRA and keep.live_steps == 0 and not keep._up_locked,
			"with the race over the phone's level is back at once (%s)" % Tiers.NAMES[m.quality])
	_live(m, keep, 90.0, 12.0, 0.8)
	_expect(m.quality < Tiers.ULTRA and keep.live_steps > 0, "a slow city steps down as before (%s)" % Tiers.NAMES[m.quality])
	_live(m, keep, 1.0, 60.0)
	var city := m.quality
	keep.borrowed = true
	_live(m, keep, 5.0, 60.0)
	keep.borrowed = false
	_live(m, keep, 5.0, 60.0)
	_expect(m.quality == city, "a race gives back only its own steps (%s, was %s)" % [Tiers.NAMES[m.quality], Tiers.NAMES[city]])

	_fresh()
	r = _launch(Tiers.HIGH)
	m = r[0]
	keep = r[1]
	keep.borrowed = true
	_live(m, keep, 60.0, 12.0, 0.8)
	Thermal.forced = Thermal.SEVERE
	keep.heat = Thermal.SEVERE
	keep.borrowed = false
	_live(m, keep, 5.0, 60.0)
	_expect(m.quality == Tiers.MEDIUM and keep.live_steps == 1, "a hot phone keeps the step (%s)" % Tiers.NAMES[m.quality])
	Thermal.forced = Thermal.NONE

	var src := FileAccess.get_file_as_string("res://scripts/main.gd")
	_expect(src.contains("_keep.borrowed = _view_lent and fcam.eyed()"), "main.gd says when a race has a camera of its own")


func _live_boundaries() -> void:
	Thermal.forced = Thermal.NONE
	_fresh()
	var run := _launch(Tiers.MEDIUM)
	var m: FakeMain = run[0]
	var keep: QualityKeep = run[1]
	_live(m, keep, 45.0, 12.0)
	_expect(m.quality == Tiers.MEDIUM and not keep._live_fps.is_empty(), "the first 45 s includes too few slow buckets to drop")
	keep.frame(m, 0.0)
	_expect(keep._live_fps.is_empty() and keep._sec_t == 0.0 and keep._live_settle == 0.0,
			"opening the map clears the partial FPS window and preserves completed settle")
	for i in 45:
		_live(m, keep, 1.0, 12.0)
		if m.quality == Tiers.LOW:
			break
	var initial_settle := keep._live_settle
	_expect(m.quality == Tiers.LOW and initial_settle > 29.0, "the next 45 s at 12 fps drops to Low and starts its settle")
	_live(m, keep, 10.5, 60.0)
	var remaining := keep._live_settle
	m.governor["held"] = true
	_live(m, keep, 5.0, 60.0)
	m.governor["held"] = false
	_expect(is_equal_approx(remaining, initial_settle - 10.5) and remaining == keep._live_settle,
			"a held governor freezes the partial settle at the new tier")
	_live(m, keep, remaining + 75.0, 60.0)
	_expect(keep._calm_up > 70.0, "calm play after settling starts a recovery streak")
	keep.frame(m, 0.0)
	_live(m, keep, 50.0, 60.0)
	_expect(m.quality == Tiers.LOW, "calm segments separated by the map cannot combine into a raise")


## A slow Photo session contributes neither driving nor flight samples to Auto.
func _photo_samples() -> void:
	for flying: bool in [false, true]:
		_fresh()
		var r := _launch(Tiers.MEDIUM)
		var m: FakeMain = r[0]
		var keep: QualityKeep = r[1]
		m.flying = flying
		m.settings.auto_rise = 1
		m.governor["late_share"] = 0.83
		var before := Vector2(keep._auto_s, keep._air_s)
		for i in 60 * 12:
			var dt := 1.0 / 12.0
			m.t += dt
			keep.frame(m, dt, false, true)
		_expect(m.quality == Tiers.MEDIUM and before == Vector2(keep._auto_s, keep._air_s) and m.settings.auto_rise == 1,
				"Photo taught Auto to step down (flying %s)" % flying)
		_live(m, keep, 60.0, 12.0, 0.83)
		_expect((m.settings.auto_rise == 0 if flying else m.quality == Tiers.LOW),
				"slow play after Photo did not reach Auto (flying %s)" % flying)


func _verdict_samples() -> void:
	_fresh()
	var r := _launch(Tiers.MEDIUM)
	var m: FakeMain = r[0]
	var keep: QualityKeep = r[1]
	_live(m, keep, 60.0, 12.0, 0.83)
	_expect(m.quality == Tiers.LOW and int(m.settings.auto_drop) == 0, "S2-11 Auto steps to Low before the session verdict")
	_play(m, keep, QualityKeep.AUTO_TALLY, 0.83)
	_expect(int(m.settings.auto_drop) > 0 and (_launch(Tiers.MEDIUM)[0] as FakeMain).quality == Tiers.LOW,
			"S2-11 a struggle after a live step to Low starts the next launch at Low")

	_fresh()
	r = _launch(Tiers.MEDIUM)
	m = r[0]
	keep = r[1]
	Thermal.forced = Thermal.MODERATE
	_play(m, keep, 100.0, 0.83)
	Thermal.forced = Thermal.NONE
	_play(m, keep, 100.0, 0.0)
	Thermal.forced = Thermal.MODERATE
	_play(m, keep, 100.0, 0.0)
	_expect(not keep._auto_done and m.settings.auto_drop == 0 and m.settings.auto_calm == 0,
			"S3-60 hot seconds do not fill the verdict's time window")
	Thermal.forced = Thermal.NONE
	_play(m, keep, 100.0, 0.0)
	_expect(keep._auto_done and m.settings.auto_drop == 0 and m.settings.auto_calm > 0,
			"S3-60 hot struggles do not spoil a cool, calm verdict")


## Code review 13 Dec: two live steps (High, Medium, Low) are remembered whole, and a mode switch starts a clean stretch.
func _live_steps_kept() -> void:
	_fresh()
	var r := _launch(Tiers.HIGH)
	var m: FakeMain = r[0]
	var keep: QualityKeep = r[1]
	_live(m, keep, 120.0, 12.0, 0.83)
	_play(m, keep, QualityKeep.AUTO_TALLY, 0.83)
	_expect(m.quality == Tiers.LOW and int(m.settings.auto_drop) >= 2 and (_launch(Tiers.HIGH)[0] as FakeMain).quality == Tiers.LOW,
			"review 13 Dec: High to Low live, a struggle, and the next launch starts at Low (drop %d)" % int(m.settings.auto_drop))
	_fresh()
	r = _launch(Tiers.MEDIUM)
	m = r[0]
	keep = r[1]
	_live(m, keep, 60.0, 12.0, 0.83)
	_expect(keep.live_steps > 0, "review 13 Dec: the live step is counted before the switch")
	m._set_quality(Tiers.MEDIUM)
	keep.chosen(m, false)
	m._set_quality(Tiers.AUTO)
	keep.chosen(m, false)
	_expect(keep.live_steps == 0 and not keep._up_locked and not keep._stepped_up,
			"review 13 Dec: a switch to manual and back clears the steps and the step-up lock")


## Code review 13 Dec (final range): back to Auto starts from the saved level; a cool drop after the verdict is saved;
## a drop taken while hot earns no saved step.
func _auto_edges() -> void:
	_fresh()
	var r := _launch(Tiers.MEDIUM)
	var m: FakeMain = r[0]
	var keep: QualityKeep = r[1]
	_live(m, keep, 60.0, 12.0, 0.83)
	_expect(m.quality == Tiers.LOW, "edges: the live drop reached Low")
	m._set_quality(Tiers.MEDIUM)
	keep.chosen(m)
	keep.rejoin(m)
	m._set_quality(Tiers.AUTO)
	keep.chosen(m)
	_expect(m.quality == Tiers.MEDIUM, "edges: choosing Auto again applies the saved level (Medium), not the old live Low (%s)" % Tiers.NAMES[m.quality])
	# A drop after the verdict.
	_fresh()
	r = _launch(Tiers.HIGH)
	m = r[0]
	keep = r[1]
	_live(m, keep, 35.0, 12.0, 0.83)
	var first := m.quality
	_play(m, keep, QualityKeep.AUTO_TALLY, 0.83)
	var after_verdict := int(m.settings.auto_drop)
	_live(m, keep, 60.0, 12.0, 0.83)
	_expect(int(m.settings.auto_drop) > after_verdict,
			"edges: a cool drop after the verdict is saved (first %s, drop %d then %d)" % [Tiers.NAMES[first], after_verdict, int(m.settings.auto_drop)])
	_expect((_launch(Tiers.HIGH)[0] as FakeMain).quality == Tiers.LOW, "edges: the next launch starts at Low")
	# Drops taken while hot earn no saved step.
	_fresh()
	r = _launch(Tiers.HIGH)
	m = r[0]
	keep = r[1]
	Thermal.forced = Thermal.SEVERE
	_live(m, keep, 120.0, 12.0, 0.83)
	Thermal.forced = Thermal.NONE
	_play(m, keep, QualityKeep.AUTO_TALLY, 0.83)
	_expect(int(m.settings.auto_drop) <= 1, "edges: hot drops are not credited to the saved depth (drop %d)" % int(m.settings.auto_drop))
	# Steps counted before the background are not credited after it.
	_fresh()
	r = _launch(Tiers.HIGH)
	m = r[0]
	keep = r[1]
	_live(m, keep, 60.0, 12.0, 0.83)
	_expect(keep._cool_steps > 0, "edges: the live drop counted a cool step")
	keep.resumed(m)
	_expect(keep._cool_steps == 0 and not keep._struggled, "edges: resumed clears the counted cool steps")


func _choice_changes() -> void:
	_fresh()
	var r := _launch(Tiers.MEDIUM)
	var m: FakeMain = r[0]
	var keep: QualityKeep = r[1]
	_live(m, keep, 45.0, 12.0, 0.83)
	_expect(not keep._live_fps.is_empty() and keep._auto_s > 0.0, "S4-18 Auto has a partial window before the switch")
	m._set_quality(Tiers.MEDIUM)
	keep.chosen(m, false)
	_expect(keep._live_fps.is_empty() and is_zero_approx(keep._auto_s), "S4-18 choosing manual clears both Auto histories")
	m._set_quality(Tiers.AUTO)
	keep.chosen(m, false)
	_live(m, keep, 10.0, 12.0, 0.83)
	_expect(m.quality == Tiers.MEDIUM and not keep._live_fps.is_empty() and keep._live_settle == 0.0
			and is_equal_approx(keep._auto_s, 10.0),
			"S4-18 rejoining Auto at the same tier starts a fresh window and tally without settling again")


func _medium_floor() -> void:
	print("Medium above Low's cap:")
	Thermal.forced = Thermal.NONE
	_fresh()
	var r := _launch(Tiers.MEDIUM)
	(r[0] as FakeMain).settings.auto_calm = 2
	_play(r[0], r[1], 200.0, 0.35)
	_expect(int(r[0].settings.auto_drop) == 0 and int(r[0].settings.auto_calm) == 0, "39 fps on Medium is kept, and is not calm")
	_play(r[0], _launch(Tiers.MEDIUM)[1], 200.0, 0.5)
	_expect(int(r[0].settings.auto_drop) == 1, "30 fps on Medium steps down")
	_expect(QualityKeep.struggle_late(Tiers.MEDIUM, 1000.0 / 30.0) == QualityKeep.HEAVY_SHARE
			and QualityKeep.struggle_late(Tiers.HIGH, 1000.0 / 60.0) == QualityKeep.HEAVY_SHARE, "the player's 30 cap and High keep the old limit")


func _old_steps() -> void:
	print("steps from another level or build:")
	_fresh()
	var r := _launch(Tiers.HIGH)
	_play(r[0], r[1], 200.0, 0.5)
	_expect((_launch(Tiers.HIGH)[0] as FakeMain).quality == Tiers.MEDIUM, "a struggle at High starts the next launch at Medium")
	_expect((_launch(Tiers.MEDIUM)[0] as FakeMain).quality == Tiers.MEDIUM, "the phone's own level now Medium: not one lower again")
	_fresh()
	r = _launch(Tiers.HIGH)
	r[0].settings.auto_drop = 1
	r[0].settings.auto_build = "an older build"
	r[0].settings.save()
	r = _launch(Tiers.HIGH)
	_expect((r[0] as FakeMain).quality == Tiers.MEDIUM, "a new build keeps the step at first")
	_play(r[0], r[1], 200.0, 0.0)
	_expect((_launch(Tiers.HIGH)[0] as FakeMain).quality == Tiers.HIGH, "one calm session on the new build takes it back")
	# The Blocks level (F 2026-12-25): nothing is lower than Low but the blocks, and only an unplayable session there earns them.
	_fresh()
	r = _launch(Tiers.LOW)
	_play(r[0], r[1], 200.0, 0.0)
	_expect(int(_settings().auto_blocks) == 0, "a calm session at Low keeps the usual city")
	r = _launch(Tiers.LOW)
	_play(r[0], r[1], 200.0, 0.83)
	_launch(Tiers.LOW)
	_expect(Tiers.blocks, "a struggle at Low is saved: the next launch draws blocks")
	r = _launch(Tiers.MEDIUM)
	_expect(int(r[0].settings.auto_blocks) == 0, "another level of the phone's own forgets it")
	_fresh()
	# Slow but playable keeps the usual city (F 2026-12-25): only a phone under BLOCKS_FLOOR gets blocks.
	for fps: float in [20.0, 16.0, 12.0]:
		r = _launch(Tiers.LOW)
		r[0].governor["interval_ms"] = 1000.0 / 30.0  # Low's cap
		_play(r[0], r[1], 200.0, 1.0 - fps / 30.0)
		_launch(Tiers.LOW)
		_expect(Tiers.blocks == (fps < QualityKeep.BLOCKS_FLOOR), "%d fps at Low draws blocks: %s" % [fps, Tiers.blocks])
	_fresh()
	Thermal.forced = Thermal.MODERATE
	r = _launch(Tiers.LOW)
	_play(r[0], r[1], 400.0, 0.83)
	_launch(Tiers.LOW)
	_expect(not Tiers.blocks, "a hot phone's struggle at Low earns no blocks")
	Thermal.forced = Thermal.NONE
	_blocks_way_back()
	Tiers.blocks = false
	_fresh()


func _swap_main() -> SwapMain:
	var m := SwapMain.new()
	m.settings = _settings()
	m.wallet = Wallet.new()
	m.wallet.path = SAVE
	m.add_child(m.wallet)
	m.add_child(m.car)
	m.add_child(m.hud)
	m.add_child(m.map)
	m._pause = Main.PauseReasons.new(self)
	m.quality_choice = m.settings.quality
	root.add_child(m)
	BlockSwap.launch(m)
	return m


## To the blocks and back in the middle of play: the record, the story and the car's place come through the load,
## and it waits while a run is on, before the first delivery and in the air.
func _block_switch() -> void:
	_fresh()
	for f: String in [SAVE, SAVE.replace(".cfg", ".bak.cfg")]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	var pack := PackedScene.new()
	var blank := Node.new()
	pack.pack(blank)
	blank.free()
	ResourceSaver.save(pack, SCENE)
	change_scene_to_file(SCENE)
	await process_frame
	await process_frame
	var m := _swap_main()
	m.quality_choice = Tiers.BLOCKS
	_expect(not BlockSwap.picked(m, true) and m.hud.toasts.size() == 1, "before the first delivery the blocks wait for the next launch")
	m.wallet.zl = 1234
	m.wallet.respect = 56
	m.wallet.jobs["courier"] = 7
	m.wallet.intro[Wallet.StoryArc.TAJNY_KEY] = 1
	m.wallet.keep["smash_fence"] = 9  # one of those that only wait for the next save
	m.on_quest = true
	_expect(not BlockSwap.picked(m, true) and m.hud.toasts.size() == 2, "so they do with a run on")
	m.on_quest = false
	m.flying = true
	_expect(not BlockSwap.picked(m, true) and m.hud.toasts.size() == 3, "and in the air")
	m.flying = false
	m.activities.held = true
	_expect(not BlockSwap.picked(m, true) and m.hud.toasts.size() == 4, "and with an order taken on its way to the stand")
	m.activities.held = false
	m.jobs.short = true
	_expect(not BlockSwap.picked(m, true) and m.hud.toasts.size() == 5, "a short one too")
	m.jobs.short = false
	var file: String = m.wallet.path
	m.wallet.path = "user://no_such_folder/wallet.cfg"
	_expect(not BlockSwap.picked(m, true) and m.hud.toasts.size() == 6 and int(m.settings.quality) != Tiers.BLOCKS, "and when the career can't be written")
	m.wallet.path = file
	m.car.position = Vector3(-882.0, 1.0, 363.0)
	m.car.rotation.y = 1.25
	for to: int in [Tiers.BLOCKS, Tiers.LOW, Tiers.AUTO]:
		if to == Tiers.AUTO:
			_expect(not BlockSwap.picked(m, true), "Low to Auto at Low is no load")
			break
		var was := current_scene
		m.quality_choice = to
		_expect(BlockSwap.picked(m, true), "free on the ground: the city loads again")
		await process_frame
		await process_frame
		_expect(current_scene != was, "the scene was loaded again")
		m.free()
		m = _swap_main()
		_expect(Tiers.blocks == (to == Tiers.BLOCKS) and m.quality_choice == to and int(m.settings.quality) == to,
				"the choice came through (%d, blocks %s)" % [m.quality_choice, Tiers.blocks])
		_expect(m.wallet.zl == 1234 and m.wallet.respect == 56 and int(m.wallet.jobs.get("courier", 0)) == 7
				and m.wallet.intro.has(Wallet.StoryArc.TAJNY_KEY) and int(m.wallet.keep.get("smash_fence", 0)) == 9,
				"money, respect, jobs, story and what waited for a save came through")
		_expect(BlockSwap.resume(m) and m.start_at.is_equal_approx(Vector3(-882.0, 1.0, 363.0)) and is_equal_approx(m._resume_yaw, 1.25),
				"the car starts where it stood")
		_expect(BlockSwap.auto_go() and not BlockSwap.auto_go(), "past the title, once")
		m.car.position = m.start_at
		m.car.rotation.y = m._resume_yaw
	m.free()
	Tiers.blocks = false
	for f: String in [SAVE, SAVE.replace(".cfg", ".bak.cfg"), SCENE]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	_fresh()


## The way up from the blocks is Low, never past it, and one second try a build.
func _blocks_way_back() -> void:
	_fresh()
	var r := _launch(Tiers.MEDIUM)
	r[0].settings.auto_drop = 1
	r[0].settings.save()
	r = _launch(Tiers.MEDIUM)
	_play(r[0], r[1], 200.0, 0.83)
	for i in 3:
		r = _launch(Tiers.MEDIUM)
		_expect(Tiers.blocks, "blocks for calm session %d" % (i + 1))
		_play(r[0], r[1], 200.0, 0.0)
	r = _launch(Tiers.MEDIUM)
	_expect(not Tiers.blocks and (r[0] as FakeMain).quality == Tiers.LOW, "three calm sessions on blocks try Low, not Medium (%s)" % Tiers.NAMES[r[0].quality])
	_expect(int(r[0].settings.auto_rise) == 0 and int(r[0].settings.auto_smooth) == 0, "nor count towards the level above")
	_play(r[0], r[1], 200.0, 0.83)
	for i in 5:
		r = _launch(Tiers.MEDIUM)
		_play(r[0], r[1], 200.0, 0.0)
	_launch(Tiers.MEDIUM)
	_expect(Tiers.blocks, "Low struggled again: blocks for the rest of this build")
	r[0].settings.auto_build = "an older build"
	r[0].settings.save()
	r = _launch(Tiers.MEDIUM)
	_expect(Tiers.blocks, "a new build keeps the blocks at first")
	_play(r[0], r[1], 200.0, 0.0)
	r = _launch(Tiers.MEDIUM)
	_expect(not Tiers.blocks and (r[0] as FakeMain).quality == Tiers.LOW, "one calm session on it tries Low again")
	_play(r[0], r[1], 200.0, 0.83)
	_launch(Tiers.MEDIUM)
	_expect(Tiers.blocks, "and a struggle there brings the blocks back")
	# A build without the level reads the choice as Low.
	_fresh()
	var s := _settings()
	s.quality = Settings.BLOCKS
	s.save()
	var cfg := ConfigFile.new()
	cfg.load(PATH)
	_expect(int(cfg.get_value("world", "quality")) == Tiers.LOW, "Blocks picked by hand is Low to an older build")
	_expect(int(_settings().quality) == Settings.BLOCKS, "and Blocks to this one")
	s.quality = Tiers.LOW
	s.save()
	_expect(int(_settings().quality) == Tiers.LOW, "Low picked after it is Low")


## Three smooth sessions from `base`; returns the fourth launch.
func _risen(base: int) -> Array:
	_fresh()
	for i in 3:
		var r := _launch(base)
		_play(r[0], r[1], 200.0, 0.04)
	var up := _launch(base)
	up[1].launch(up[0])
	return up


func _rises() -> void:
	print("the level above:")
	Thermal.forced = Thermal.NONE
	var r := _risen(Tiers.HIGH)
	var m: FakeMain = r[0]
	_expect(m.quality == Tiers.ULTRA and int(m.settings.quality) == Tiers.AUTO, "three smooth sessions on High launch at Ultra (%s)" % Tiers.NAMES[m.quality])
	_expect(bool(_settings().auto_rise_pending), "the launch is guarded")
	_play(m, r[1], 600.0, 0.04)
	_expect(m.quality == Tiers.ULTRA and _settings().auto_rise_pending, "it holds Ultra while it is smooth, still guarded after ten minutes")
	Thermal.forced = Thermal.MODERATE
	_play(m, r[1], 60.0, 0.3)
	_expect(m.quality == Tiers.HIGH and int(m.settings.auto_drop) == 0, "too slow later, also when hot: back to High at once, no step below it")
	Thermal.forced = Thermal.NONE
	for i in 4:
		r = _launch(Tiers.HIGH)
		_play(r[0], r[1], 200.0, 0.0)
	_expect((_launch(Tiers.HIGH)[0] as FakeMain).quality == Tiers.HIGH, "it doesn't try again on this build")

	r = _risen(Tiers.HIGH)
	m = r[0]
	m.flying = true
	_play(m, r[1], 40.0, 0.4)
	_expect(m.quality == Tiers.HIGH, "slow in the air: back to High")
	r = _risen(Tiers.HIGH)
	m = r[0]
	_live(m, r[1], 70.0, 12.0, 0.0)
	_expect(m.quality == Tiers.HIGH and int(m.settings.auto_drop) == 0, "a collapse steps back one level, with no saved step (%s)" % Tiers.NAMES[m.quality])
	r = _risen(Tiers.HIGH)
	_play(r[0], r[1], 300.0, 0.0)
	_expect((_launch(Tiers.HIGH)[0] as FakeMain).quality == Tiers.HIGH, "a session at Ultra killed after five minutes isn't repeated")
	r = _risen(Tiers.HIGH)
	r[1].paused(r[0])
	r[1].resumed(r[0])
	_expect((r[0] as FakeMain).quality == Tiers.ULTRA and (_launch(Tiers.HIGH)[0] as FakeMain).quality == Tiers.HIGH,
			"back from the background it stays at Ultra and is guarded again")
	for row: Array in [["iOS", 3.7, false], ["iOS", 5.5, true], ["iOS", 0.0, false], ["Android", 3.6, false],
			["Android", 7.3, true], ["Android", 0.0, false], ["Linux", 0.0, true]]:
		_expect(QualityKeep.has_ultra_memory(row[0], row[1]) == row[2], "Ultra on %s with %.1f GiB: %s" % row)
	r = _risen(Tiers.HIGH)
	r[1].paused(r[0])
	_expect((_launch(Tiers.HIGH)[0] as FakeMain).quality == Tiers.ULTRA, "leaving early is no crash")
	_expect((_risen(Tiers.ULTRA)[0] as FakeMain).quality == Tiers.ULTRA, "never past Ultra")
	r = _risen(Tiers.LOW)
	_play(r[0], r[1], 400.0, 0.35)
	_expect((r[0] as FakeMain).quality == Tiers.MEDIUM, "Low to Medium holds at 39 fps, over Low's 30")

	_fresh()
	for i in 6:
		r = _launch(Tiers.HIGH)
		_play(r[0], r[1], 200.0, 0.15 if i % 3 == 2 else 0.0)
	_expect((_launch(Tiers.HIGH)[0] as FakeMain).quality == Tiers.HIGH, "sessions that aren't smooth in a row earn nothing")
	_fresh()
	for i in 3:
		r = _launch(Tiers.HIGH)
		_play(r[0], r[1], 200.0, 0.0)
	r[0].flying = true
	_play(r[0], r[1], 40.0, 0.4)
	_expect((_launch(Tiers.HIGH)[0] as FakeMain).quality == Tiers.HIGH, "a heavy flight takes the earned step back")


func LIVE_SETTLE() -> float:
	return QualityKeep.LIVE_SETTLE


## Long slow flights, a single hitch and background time cannot earn ground decisions.
func _wall_windows() -> void:
	Thermal.forced = Thermal.NONE
	for fps: int in [10, 19, 24, 28, 45, 57]:
		_fresh()
		var r := _launch(Tiers.MEDIUM)
		var m: FakeMain = r[0]
		var keep: QualityKeep = r[1]
		_live(m, keep, 60.0, fps)
		_expect(m.quality == (Tiers.LOW if fps < QualityKeep.LIVE_LOW_FPS else Tiers.MEDIUM),
				"Auto at %d fps uses the sustained low threshold" % fps)
	_fresh()
	var run := _launch(Tiers.MEDIUM)
	var game: FakeMain = run[0]
	var k: QualityKeep = run[1]
	game.flying = true
	_live(game, k, 200.0, 10.0, 0.8)
	game.flying = false
	game._wide = true
	_live(game, k, 60.0, 10.0, 0.8)
	game._wide = false
	_expect(game.applied == 0 and k._auto_s == 0.0 and k._live_fps.is_empty(), "flight and wide play earn no Auto verdict or live step")
	_live(game, k, 42.0, 57.0)
	k.frame(game, 0.2)
	_live(game, k, 22.0, 57.0)
	_expect(game.applied == 0, "one 200 ms hitch cannot step down")
	_live(game, k, 26.0, 24.0)
	_expect(game.applied == 0, "24 fps stays Medium while cool")
	Thermal.forced = Thermal.SEVERE
	_live(game, k, 25.0, 24.0)
	_expect(game.quality == Tiers.LOW and k._cool_steps == 0, "late heat raises the floor without earning a saved drop")
	Thermal.forced = Thermal.NONE
	var before := k._auto_s
	k.frame(game, 90.0)
	_expect(k._auto_s == before and k._live_fps.is_empty(), "a background gap resets the window and earns no play time")
