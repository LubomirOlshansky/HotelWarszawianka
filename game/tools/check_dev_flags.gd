extends SceneTree
## The command-line flags' one owner (TD-4 a): scripts/dev_flags.gd parses every flag of a debug
## run, and main.gd reads each value as `flags.NAME`. Checks that:
## - no script but dev_flags.gd (in scripts/ and tools/, their sub-folders too) assigns a field of the
##   flags (`flags.NAME = ...`, `+=`, `[...] =`, `.append(...)`), so a value is set in one place, when
##   the command line is read;
## - every value of main's own that dev_flags.gd writes (`m.NAME`) is declared in main.gd under a
##   `##` doc comment that names dev_flags.gd, so whoever changes it later sees the flag;
## - main.gd reads no flag itself (no `arg == "--` or `arg.begins_with("--`): a new flag goes in
##   dev_flags.gd;
## - no script in scripts/ but release.gd reads the command line (`OS.get_cmdline_args()`,
##   `OS.get_cmdline_user_args()`): both parsers, and so the harness's load, read
##   `Release.game_args()`, which is empty in a release build;
## - an empty flag list (a release build) leaves every value at its default except the run's own
##   decisions, and costs next to nothing (the time is printed);
## - the test harness (TD-4 a2, scripts/dev_harness.gd) loads in one place only: in main.gd,
##   right under `if flags.wants_harness():`, after both parsers (`flags.parse()` and
##   `flags.parse_stream()`) in the same function. `wants_harness()` is false for an empty list,
##   for --nosave alone and for the flags of a whole-game run, and true for each test flag that
##   runs the harness's code. No script preloads it or names its path and it has no class_name
##   (either would load it in every build);
## - main.gd uses `harness` only in its declaration, that load, `harness.m = self` after it and
##   `harness != null` tests, and every line with `harness.` is one statement that begins
##   `if harness != null: ` (no `;`). In a release build, and in any run without a test flag, the
##   harness is null and a call on it would end the app (TD-21); this way none is made. main.gd
##   never reaches it as a member (`self.harness`) or by name (`get("harness")`), no other script
##   reaches it at all, and dev_harness.gd compiles;
## - every harness call sits under a test of a value `wants_harness()` reads (so a test flag that
##   needs the harness also loads it), or tests its flag itself (TESTS_ITSELF), or reads a value
##   only the harness sets (HARNESS_SETS); a negated test (`not flags.X`, `X.is_empty()`) does not
##   count. No script but dev_flags.gd and dev_harness.gd writes a value `wants_harness()` reads
##   (sub-folders too), so nothing turns a harness path on after the load;
## - main.gd and dev_flags.gd have no triple-quoted string (the rules read them line by line).
##   godot --headless --path game --script res://tools/check_dev_flags.gd

const MapBuilder := preload("res://scripts/map_builder.gd")
const DevFlags := preload("res://scripts/dev_flags.gd")
const Fakes := preload("res://tools/fakes.gd")
const EggBook := preload("res://scripts/egg_book.gd")
const DEV := "res://scripts/dev_flags.gd"
const MAIN := "res://scripts/main.gd"
const Exposure := preload("res://scripts/street_exposure.gd")
const FollowCamera := preload("res://scripts/follow_camera.gd")
const HARNESS := "res://scripts/dev_harness.gd"
## This check, which names the harness in its own messages.
const SELF := "res://tools/check_dev_flags.gd"
## The values the parser's tail decides for every run (the governor, the timers of a normal
## launch, the cinematic moments): not flags, so an empty list may set them.
const RUN_DECISIONS := ["_governor_on", "_crash_auto", "_rave_auto", "_shisha_auto", "_meet_auto",
		"_ev_auto", "_crawl_auto", "cinematic_flyin", "cinematic_look", "start_station", "game_clock"]
## The lists that must play with no harness: a tester's launch and the whole-game runs of the
## proofs and of Autopilot (their flags without a test flag).
const NO_HARNESS_LISTS := [
	["--nosave", "--prebuilt", "--tram-look=old"],
	["--nosave"], ["--nosave", "--street-records=off"], ["--nosave", "--street-records=log"], ["--nosave", "--record-drive=unknown"], ["--nosave", "--place-clock-hold", "--place-seed=17"],
	["--nosave", "--notitle", "--prebuilt", "--gps-in=100000", "--parody-log", "--crawl-log", "--rave-log",
		"--shisha-log", "--padel-log", "--trend-log", "--meet-log", "--boat-log", "--dekalog-log", "--kino-log",
		"--ev-log", "--stories-log", "--clock=20:30", "--date=20261114", "--call-in=100000"],
	["--nosave", "--notitle", "--autopilot", "--clock=12:00", "--date=20261114"],
	["--nosave", "--free", "--nohud", "--prebuilt", "--no-police", "--no-traffic"],
	["--nosave", "--fleet=bogus", "--bar-test=bogus", "--fleet-access=bogus", "--fleet-motion=bogus"],
]
## One list per test flag that runs the harness's code (parse_with's; the three of
## `parse_stream()` are set directly). {STOPS} and {EGG} are filled in.
const HARNESS_LISTS := [
	["--nosave", "--bench"], ["--nosave", "--probe"], ["--nosave", "--cam-log"],
	["--nosave", "--cam-test=classic_turn"], ["--nosave", "--lineup"], ["--nosave", "--teleport-test"],
	["--nosave", "--quest-quit=10"], ["--nosave", "--contacts=x.tsv"], ["--nosave", "--tram-watch=0"],
	["--nosave", "--drive-into-water=1015,-85"], ["--nosave", "--clicks=640:360:200"],
	["--nosave", "--drag=600:300:300:100:0:320"], ["--nosave", "--stops={STOPS}"],
	["--nosave", "--shots=300"], ["--nosave", "--ram-test"], ["--nosave", "--egg={EGG}"],
	["--nosave", "--street-report"], ["--nosave", "--street-report=x.json"],
	["--nosave", "--traffic-census"],
	["--nosave", "--traffic-lamps"], ["--nosave", "--traffic-lamps=steady"],
	["--nosave", "--street-sample"], ["--nosave", "--street-route=hoza"],
	["--nosave", "--opening-drive"], ["--nosave", "--record-drive=tamka"],
	["--nosave", "--fleet=emergency"], ["--nosave", "--bar-test=blue"],
	["--nosave", "--fleet-access=calm"], ["--nosave", "--fleet-motion=hold"],
	["--nosave", "--place-pass=03a"],
]
## The harness calls with no test of a value `wants_harness()` reads above them: each reads its
## flags itself and does nothing when they are empty (callee -> those flag values, read as
## `m.flags.NAME` in its body in dev_harness.gd).
const TESTS_ITSELF := {"_before_camera": ["view_bench"], "_inject_clicks": ["clicks", "drags"], "_stop_step": ["stops"], "_frame": ["street_report", "traffic_census", "record_drive"],
		"seed_street_traffic": ["street_report"], "street_geometry_only": ["street_report"],
		"_place_start_callback": ["place_pass"], "_place_start": ["place_pass"], "_place_environment": ["place_pass"], "_build_furniture_specimen": ["solo_site"],
		"_build_traffic_lamps": ["traffic_lamps"]}
## main.gd's values that only the harness sets to what a call's test looks for (value -> those
## values): water_test is 1 or 2 only after `harness._start_water_test()`, which runs under
## `flags._water_test_at`.
const HARNESS_SETS := {"water_test": [1, 2]}

var _fails: PackedStringArray = []


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	var dev := _code(FileAccess.get_file_as_string(DEV))
	var main_src := FileAccess.get_file_as_string(MAIN)
	for path in [MAIN, DEV]:
		var raw := FileAccess.get_file_as_string(path)
		if raw.contains("\"\"\"") or raw.contains("'''"):
			_fails.append("%s has a triple-quoted string: these rules read it line by line" % path)
	var fields := _fields(dev)
	var owned := _owned(dev)
	_no_outside_writes(fields)
	_owned_documented(owned, main_src)
	_main_reads_no_flag(main_src)
	_one_source()
	var look := DevFlags.new()
	var look_game: Node = load(MAIN).new()
	if ResourceLoader.has_cached("res://scripts/tram_look.gd"):
		_fails.append("loading the main scene also loaded the runtime tram planner")
	look.m = look_game
	look.parse_with(PackedStringArray(["--tram-look=old"]))
	if not MapBuilder.tram_look_old:
		_fails.append("--tram-look=old must select the old drawing and road height")
	look.parse_with(PackedStringArray(["--tram-look=old", "--tram-look=new"]))
	if MapBuilder.tram_look_old:
		_fails.append("--tram-look=new must restore the new drawing and slab height")
	look.parse_with(PackedStringArray(["--tram-look=old"]))
	look.parse_with(PackedStringArray())
	if MapBuilder.tram_look_old:
		_fails.append("the default tram look must be new")
	look_game.free()
	var usec := _empty_list(fields)
	var wants := _wants_names(dev, fields, owned)
	var lists := _wants_runs()
	var calls := _harness(main_src, wants)
	_street_sample()
	_view_bench_config()
	_phone_test_app()
	_live_switch(main_src)
	_opening_drive()
	_rain_looks()
	var street_game: Node = load("res://scripts/main.gd").new()
	var street_flags := DevFlags.new()
	street_flags.m = street_game
	street_flags.parse_with(PackedStringArray(["--street-records=log"]))
	if not street_flags.street_records or not street_flags.street_records_log or street_flags.wants_harness():
		_fails.append("street-records=log must log placement with the feature on, without a drive harness")
	street_game.free()
	_barrier_flags()
	_race_flags_skip_title()
	_reel_builds_at_runtime()
	_emergency_fleet()
	_road_moment_flags()
	if _fails.is_empty():
		print("check_dev_flags: OK (%d flag values in dev_flags.gd, written there only; %d of main's own, each documented; an empty list parses in %d µs; the harness loads in one place, after both parsers and only when `wants_harness()` (%d values) is true: false for an empty list and %d lists without a test flag (--nosave alone first), true for %d test flags; %d harness calls, each behind `harness != null`: %d under a test of a value that loads the harness, %d reading their own flags)" % [fields.size(), owned.size(), usec, wants.size(), lists[0], lists[1], calls[0], calls[1], calls[0] - calls[1]])
		quit(0)
	else:
		for f in _fails:
			print("check_dev_flags: FAIL " + f)
		quit(1)


func _road_moment_flags() -> void:
	var game: Node = load(MAIN).new()
	for values: Array in [["now", "now"], ["0", "0"], ["show", "loop"]]:
		var f := DevFlags.new()
		f.m = game
		f.parse_with(PackedStringArray(["--boars=" + values[0], "--motorcade=" + values[1], "--nosave"]))
		var expected_crossing: String = "" if values[0] == "show" else values[0]
		var expected_park := 3 if values[0] == "show" else 0
		if f.boar_crossing_flag != expected_crossing or f.boars_flag != expected_park \
				or f.motorcade_flag != values[1] or f.wants_harness():
			_fails.append("road-moment flags lost a mode or confused the park boars with the crossing")
	game.free()


## The rain A/B flags are ordinary play runs and need no harness.
func _rain_looks() -> void:
	var game: Node = load(MAIN).new()
	var f: DevFlags = game.get("flags")
	f.m = game
	for look: String in ["nospray", "flat"]:
		f.parse_with(PackedStringArray(["--rain-look=" + look]))
		if f.rain_look != look or f.wants_harness():
			_fails.append("--rain-look=%s must select its rain look without a harness" % look)
	game.free()


func _emergency_fleet() -> void:
	var game: Node = load(MAIN).new()
	var f: DevFlags = game.get("flags")
	f.m = game
	f.parse_with(PackedStringArray(["--lineup", "--fleet=emergency"]))
	if f.bar_test != 0 or f.fleet_motion != "pass" or not f.no_traffic or f.show_title:
		_fails.append("emergency fleet defaults to a Legacy pass with no traffic or title")
	f.parse_with(PackedStringArray(["--bar-test=group", "--fleet-access=both", "--fleet-motion=swap"]))
	if f.bar_test != 2 or f.fleet_access != "both" or f.fleet_motion != "swap":
		_fails.append("emergency fleet did not select Group, both access options, and reverse pass")
	var rows: Array = load(HARNESS)._fleet_rows(f.fleet)
	var roles := {}
	var moving := 0
	for row: Dictionary in rows:
		roles[Vector2i(row.kind, row.shape)] = row.mode
		moving += int(row.speed > 0.0)
	var want := {Vector2i(4, 0): 2, Vector2i(4, 1): 2, Vector2i(4, 2): 2, Vector2i(4, 3): 2, Vector2i(3, 2): 2}
	if roles != want or rows.size() != roles.size() or moving != 2:
		_fails.append("emergency fleet needs its five active roles and two moving vehicles")
	_fleet_driving_level(game, f)
	game.get("wet_streaks").free()
	game.free()


## fakes.gd's flat map raised to the fleet deck (8 m), with a lower road under it.
class FleetLevelMap extends Fakes.FlatMap:
	func ground_height(_x: float, _z: float) -> float:
		return 8.0

	func drive_height(_x: float, z: float, near_y: float) -> float:
		if near_y >= 0.0:
			return 8.0
		return -5.0 if z > -7.0 or near_y < -4.5 else -4.0


func _fleet_driving_level(game: Node, f: DevFlags) -> void:
	var models := preload("res://scripts/models.gd")
	var access := preload("res://scripts/access.gd")
	var world := Node3D.new()
	root.add_child(world)
	game.car = CharacterBody3D.new()
	world.add_child(game.car)
	game.car.position.y = -4.0
	game.map = FleetLevelMap.new()
	world.add_child(game.map)
	game.tod = preload("res://scripts/time_of_day.gd").new()
	game.tod.lights_on = 1.0
	f.parse_with(PackedStringArray(["--fleet=emergency", "--fleet-motion=swap", "--fleet-access=normal"]))
	var harness: RefCounted = load(HARNESS).new()
	harness.m = game
	var saved_access := Vector2i(int(access.calm), int(access.color_safe))
	var saved_pattern := models.emergency_pattern
	var saved_sample: Vector4 = models.emergency_lights
	models.set_emergency_sample(Vector4(0.5, 0.5, 0.5, 0.65))
	harness._build_fleet(world)
	var patrol: Dictionary = harness._fleet[0]
	var began_below := is_equal_approx(patrol.drive_y, -4.0)
	harness._fleet_frame(1.0)
	var dropped := is_equal_approx(patrol.drive_y, -5.0)
	# Return across the same position and verify the lookup carries the lowered driving level.
	harness._fleet_elapsed = 0.0
	harness._fleet_frame(0.0)
	if not began_below or not dropped or not is_equal_approx(patrol.drive_y, -5.0) \
			or not is_equal_approx(harness._fleet_halos._halo_buf[7], -4.8):
		_fails.append("emergency fixture driving height did not carry through to the road pool")
	access.calm = bool(saved_access.x)
	access.color_safe = bool(saved_access.y)
	access.push_lights()
	models.set_emergency_pattern(saved_pattern)
	models.set_emergency_sample(saved_sample)
	game.tod.free()
	world.free()


## The production opening harness takes control from its own driver and starts with a fresh save.
func _opening_drive() -> void:
	var game: Node = load(MAIN).new()
	var f: DevFlags = game.get("flags")
	f.m = game
	f.parse_with(PackedStringArray(["--opening-drive", "--autopilot", "--title"]))
	if not f.opening_drive or f.autopilot or f.show_title or not f.no_save:
		_fails.append("opening-drive starts a title-free drive without autopilot or saves")
	game.free()


## Split a live frame across the real snapshot and switch arming calls.
func _live_switch(main_src: String) -> void:
	var before := main_src.find("harness._before_camera()")
	var update := main_src.find("_update_camera(dt)", main_src.find("func _process("))
	if before < 0 or before > update or before < main_src.find("func _process("):
		_fails.append("live switch must snapshot before camera and sector work")
	var game: Node = load(MAIN).new()
	game.flags.m = game
	game.flags.parse_with(PackedStringArray(["--view-bench=live"]))
	var run: RefCounted = load(HARNESS).new()
	run.m = game
	game.streamer = preload("res://scripts/sector_streamer.gd").new()
	run._street_started = true
	game.streamer.forced = 2
	run._before_camera()
	var start: int = run._before_at
	if start <= 0 or run._before_pipes.is_empty():
		_fails.append("live switch did not capture the start of the frame")
	else:
		game.streamer.forced += 1
		run._before_pipes[0] -= 1  # stand in for a pipeline compiled on the cut
		run._watch_switch(true)
		if run._switch_at != start or run._switch_forced != 2 or run._pipe_growth(run._switch_pipes).mesh < 1:
			_fails.append("live switch lost the first frame's work")
		run._live_camera = game._camera_name
		run._live_owner = game._camera_source
		run._before_at = start + 125000
		run._live_switch()
		if run._switch_ms != 125.0:
			_fails.append("live switch missed a first-frame hitch")
	game.streamer.free()
	game.free()


## The preset goes through the same parsers, including the switches needed by a test run.
func _street_sample() -> void:
	var game: Node = load(MAIN).new()
	var f: DevFlags = game.get("flags")
	f.m = game
	f.parse_with(PackedStringArray(["--street-sample", "--street-route=hoza", "--street-seed=17", "--street-report=x.json"]))
	if not f.street_report or f.street_report_file != "x.json" or f.street_seed != 17 or f.street_seconds != 120:
		_fails.append("street sample does not preserve the report destination and seed")
	if f._crash_auto or f.show_title or not f.free_roam:
		_fails.append("street route does not start a title-free test drive")
	if not f.game_clock or f.live_date != 20261211 or f.live_clock != "11:00" or f.start_time != f.TimeOfDay.DAY:
		_fails.append("street sample does not start in daylight at 11:00 on 2026-12-11")
	if f._flag_traffic != 1 or f._flag_quality != f.Tiers.HIGH:
		_fails.append("street sample should use Low traffic and High quality")
	if f.crash_flag != "on" or f.ambulance_flag != "on" or f.wedding_flag != "on" or f.pursuit_flag != "on" or not is_equal_approx(f.elka_flag, 0.025):
		_fails.append("street sample does not restore the street timers and Elka share")
	if f.barrier_day != 20261211:
		_fails.append("street sample does not pin the speed trap and roadworks day")
	if not f._flag_soft or f._flag_collide != &"mid2":
		_fails.append("street sample does not use soft scenery and the players' collisions")
	f.parse_with(PackedStringArray(["--street-clubs", "--clock=14:00"]))
	if not f.street_clubs or not f.street_report or f.live_clock != "14:00" or f.street_seconds != 300:
		_fails.append("five-minute club report does not keep its requested clock")
	f.parse_with(PackedStringArray(["--street-sample", "--street-route=aleje", "--street-seconds=300", "--traffic=busy"]))
	if f.street_seconds != 300 or f.street_route != "aleje" or f._flag_traffic != 3:
		_fails.append("street sample lost the long Busy Aleje override")
	for mode: String in ["switch", "behind", "inside", "live"]:
		var drive := DevFlags.new()
		drive.m = game
		drive.parse_with(PackedStringArray(["--view-bench=" + mode]))
		if not drive.show_title or not drive.no_save or drive.title_choice != "continue" or drive.street_report or not drive.wants_harness():
			_fails.append("view bench missed title or started exposure sampling")
		if (mode == "live") != drive.street_route.is_empty() or (mode != "live" and (drive.street_seed != 17 or drive.cinematic_flyin)):
			_fails.append("view bench mixed the controlled route with live driving")
		if drive.camera_view != {"switch": 0, "behind": 7, "inside": 6, "live": 7}[mode]:
			_fails.append("view bench lost the requested initial camera")
	var empty := DevFlags.new()
	empty.m = game
	empty.parse_with(PackedStringArray(["--view-bench="]))
	if not empty.no_save or empty.view_bench != "missing":
		_fails.append("empty --view-bench= must disable saves and reach the harness's rejection")
	var place := DevFlags.new()
	place.m = game
	place.parse_with(PackedStringArray(["--street-sample", "--place-pass=03a", "--title", "--place-clock-hold",
			"--street-seed=43", "--place-seed=17", "--date=20260717", "--barriers=20260717"]))
	if not place.street_report or not place.free_roam or place.show_title or not place.place_clock_hold \
			or place.place_pass != "03a" or place.live_date != 20260717 or place.barrier_day != 20260717:
		_fails.append("place pass lost its title-free setup or recipe overrides")
	if place.street_seed != 43 or place.place_seed != 17 or f.place_clock_hold or f.place_pass != "":
		_fails.append("place seed or hold leaked into the street sample flags")
	var sample := Exposure.new()
	Exposure.active = sample
	sample.place_seed = place.place_seed
	if Exposure.place_owner_seed(1611, 11) != 1611:
		_fails.append("a seed without place mode changed the production owner seed")
	sample.place_mode = true
	if Exposure.place_owner_seed(1611, 11) != 28 or Exposure.place_owner_seed(1703, 23) != 40 \
			or Exposure.place_owner_seed(4404, 37) != 54 or Exposure.place_owner_seed(2611, 53) != 70:
		_fails.append("place seed failed to isolate the four owner streams")
	Exposure.active = null
	var harness: Object = load(HARNESS).new()
	var graph_script := preload("res://scripts/lane_graph.gd")
	var graph := graph_script.new({"nodes": [0, 0, 0, 10], "scc": [1, 1], "ctrl": [],
			"edges": [{"a": 0, "b": 1, "p": [0, 0, 0, 10], "s0": 0, "s1": 10,
					"n": 1, "o": 0, "lw": 3, "v": 30, "k": "residential"}]}, null)
	if harness._place_track_from(graph, 0, 5.0, Vector2(0, 5)) != null or harness._place_edge_ok(graph, graph.e_reverse[0]):
		_fails.append("short or reversed one-way place route did not fail closed")
	game.free()


class ViewGame extends "res://scripts/main.gd":
	func _ready() -> void:
		set_process(false)
		set_physics_process(false)


func _view_bench_config() -> void:
	var game := ViewGame.new()
	game.flags.m = game
	var previous := DevFlags.Tiers.overrides
	game.flags.parse_with(PackedStringArray(["--view-bench=behind", "--gfx= shadows =ON,msaa=4"]))
	game.car = ViewGame.Car.new()
	game.traffic = ViewGame.Traffic.new()
	game.weather = ViewGame.Weather.new()
	game.tod = ViewGame.TimeOfDay.new()
	game.view = SubViewportContainer.new()
	game.sv = SubViewport.new()
	for child: Node in [game.car, game.traffic, game.weather, game.tod, game.view, game.sv]:
		game.add_child(child)
	root.add_child(game)
	var run: RefCounted = load(HARNESS).new()
	run.m = game
	var start: Dictionary = run._view_config()
	if start.get("gfx") != {"shadows": true, "msaa": Viewport.MSAA_4X}:
		_fails.append("view benchmark config must report normalized --gfx overrides")
	game.flags.parse_with(PackedStringArray(["--gfx=msaa=4,shadows=false"]))
	var end: Dictionary = run._view_config()
	if start.get("gfx", {}).get("shadows") != true or end.get("gfx", {}).get("shadows") != false:
		_fails.append("view benchmark config must capture the overrides at each snapshot")
	DevFlags.Tiers.overrides = previous
	# T in the middle of a measured drive changes the camera and the setting together.
	run._view_start = {"mode": FollowCamera.VIEW_NORMAL}
	game._camera_source = "player"
	game.settings.camera_view = FollowCamera.VIEW_HIGH
	game._camera_name = game.PlayStats.camera_name(FollowCamera.VIEW_HIGH)
	if run._view_owned():
		_fails.append("view benchmark must count frames of a camera picked after the start as another view")
	game.free()


## Run the code injected by phone_app.py with a test folder in place of Android's files folder.
func _phone_test_app() -> void:
	var prefix := "user://check-phone-app-%d-" % Time.get_ticks_usec()
	var tools := ProjectSettings.globalize_path("res://").path_join("../tools")
	var code := ("import json, sys; sys.path.insert(0, sys.argv[1]); import phone_app as p; "
			+ "print(json.dumps([p.reader_source(sys.argv[2], True), p.result_source(sys.argv[2])]))")
	var out: Array = []
	if OS.execute("python3", ["-I", "-B", "-c", code, tools, prefix], out, true) != 0:
		_fails.append("phone test app injection could not be generated: %s" % str(out))
		return
	var snippets: Array = JSON.parse_string(out[0])
	var reader := GDScript.new()
	reader.source_code = FileAccess.get_file_as_string("res://scripts/release.gd")
	var start := reader.source_code.find("static func game_args(")
	var end := reader.source_code.find("\n\n", start)
	var android := (snippets[0] as String).replace('OS.get_name() != "Android"', "false")
	reader.source_code = (reader.source_code.left(start) + android + reader.source_code.substr(end)
			+ "\nfunc read() -> PackedStringArray:\n\treturn game_args()\n")
	var writer := GDScript.new()
	writer.source_code = "extends RefCounted\nfunc publish(report: Dictionary, m: Node) -> void:\n" + snippets[1]
	if reader.reload() != OK or writer.reload() != OK:
		_fails.append("the phone test app injections must compile")
		return
	var args_path := prefix + "args.txt"
	var result := prefix + "result.json"
	var read: RefCounted = reader.new()
	var game := ViewGame.new()
	game._stats = game.BenchStats.new()
	var publish: RefCounted = writer.new()
	# Skip node installation here. check_collision_bench runs the frame logger itself.
	Engine.set_meta("framelog", true)
	_phone_args(args_path, "--view-bench=behind\r\n--frame-log\r\n")
	var flags := DevFlags.new()
	flags.m = game
	var args: PackedStringArray = read.read()
	flags.parse_with(args)
	if "--frame-log" not in args or flags.view_bench != "behind" or not flags.no_save or not flags.wants_harness():
		_fails.append("phone args.txt with CRLF must start the view benchmark and enable the frame log")
	_phone_args(args_path, "--view-bench=behind\n")
	read.read()
	publish.publish({"completed": true, "distance_m": 50}, game)
	var report: Variant = JSON.parse_string(FileAccess.get_file_as_string(result))
	if not report is Dictionary or report.get("distance_m") != 50 or FileAccess.file_exists(result + ".tmp"):
		_fails.append("a completed phone benchmark must publish its full report")
	read.read()
	if not FileAccess.file_exists(result):
		_fails.append("repeated flag reads in one launch must preserve the completed phone benchmark")
	if Engine.has_meta("phone_bench_started"):
		Engine.remove_meta("phone_bench_started")
	read.read()
	if FileAccess.file_exists(result):
		_fails.append("an interrupted new phone benchmark must leave no previous result")
	for path: String in [args_path, result, result + ".tmp"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	for key: String in ["framelog", "phone_bench_started"]:
		if Engine.has_meta(key):
			Engine.remove_meta(key)
	game.free()


func _phone_args(path: String, contents: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string(contents)
		file.close()


## The date and barrier style use distinct values under the same flag, in either order.
func _barrier_flags() -> void:
	var game: Node = load(MAIN).new()
	for args: Array in [["--barriers=typed", "--barriers=20261111"], ["--barriers=20261111", "--barriers=typed"]]:
		var f := DevFlags.new()
		f.m = game
		f.parse_with(PackedStringArray(args))
		if f.barrier_day != 20261111 or f._flag_barriers != &"typed":
			_fails.append("barrier day and style did not survive %s" % [args])
	var fence := DevFlags.new()
	fence.m = game
	if fence.fence_v2:
		_fails.append("fence v2 should be off by default")
	var previous_answers := DevFlags.FenceAnswers._override
	fence.parse_with(PackedStringArray(["--fence-v2", "--barriers=20261111", "--barriers=typed", "--fence-answers=off"]))
	if not fence.fence_v2 or fence.barrier_day != 20261111 or fence._flag_barriers != &"typed" or DevFlags.FenceAnswers.enabled():
		_fails.append("fence v2 and fence answers off must coexist with the barrier day and look")
	fence.parse_with(PackedStringArray(["--fence-answers=on"]))
	if not DevFlags.FenceAnswers.enabled():
		_fails.append("--fence-answers=on must override off")
	DevFlags.FenceAnswers._override = previous_answers
	var cull := DevFlags.new()
	cull.m = game
	if cull.no_barrier_cull:
		_fails.append("barrier culling should be enabled by default")
	cull.parse_with(PackedStringArray(["--no-barrier-cull"]))
	if not cull.no_barrier_cull:
		_fails.append("--no-barrier-cull should disable the visibility trial")
	game.free()


## PT-71 (Autopilot 2026-12-01): --chairs= and --drift= start their race at once, so the run skips
## the title; with the title on, the race ran behind TAP TO DRIVE and leaving landed on a paused title.
func _race_flags_skip_title() -> void:
	var game: Node = load(MAIN).new()
	for args: PackedStringArray in [PackedStringArray(["--chairs=gp"]), PackedStringArray(["--drift=cup"]), PackedStringArray([])]:
		var f := DevFlags.new()
		f.m = game
		f.parse_with(args)
		if f.show_title == not args.is_empty():
			_fails.append("PT-71: %s leaves show_title %s" % [" ".join(args) if not args.is_empty() else "an empty list", f.show_title])
	game.free()


## Codex review of PR #1520: the Powiśle reel's terrace exists only on the runtime path, so
## --reel=powisle with --prebuilt (tools/clip.sh adds it) still builds the city at runtime.
func _reel_builds_at_runtime() -> void:
	var game: Node = load(MAIN).new()
	var f := DevFlags.new()
	f.m = game
	f.parse_with(PackedStringArray(["--prebuilt", "--reel=powisle,8", "--nohud"]))
	if f.prebuilt:
		_fails.append("--reel=powisle --prebuilt keeps the prebuilt city (its saved terrace has no reel seats)")
	if not f.game_clock or f.start_time != preload("res://scripts/time_of_day.gd").DAY or f.live_clock != "13:25" or f.live_date != 20261204:
		_fails.append("--reel=powisle is not on the game clock at F's 13:25, 4 Dec (his frame's golden light)")
	if f.season != "summer":
		_fails.append("--reel=powisle does not take the summer-green trees (F, take 4)")
	preload("res://scripts/landmarks.gd").powisle_reel_terrace = false
	game.free()


## The string literals of a script's code (not of its comments), their contents.
func _literals(text: String) -> PackedStringArray:
	var out := PackedStringArray()
	var lit := RegEx.create_from_string("\"((?:[^\"\\\\]|\\\\.)*)\"|'((?:[^'\\\\]|\\\\.)*)'")
	for line in text.split("\n"):
		var spans := lit.search_all(line)
		var hash := -1
		var from := 0
		while true:
			var h := line.find("#", from)
			if h < 0:
				break
			var inside := false
			for s in spans:
				if h > s.get_start() and h < s.get_end():
					inside = true
			if not inside:
				hash = h
				break
			from = h + 1
		for s in spans:
			if hash < 0 or s.get_start() < hash:
				out.append(s.get_string(1) if s.get_string(1) != "" or s.get_string(0).begins_with("\"") else s.get_string(2))
	return out


## A script's text with its comments and strings blanked, so names in them do not count.
func _code(text: String) -> String:
	var out := PackedStringArray()
	for line in text.split("\n"):
		var s := RegEx.create_from_string("\"(?:[^\"\\\\]|\\\\.)*\"|'(?:[^'\\\\]|\\\\.)*'").sub(line, "\"\"", true)
		var h := s.find("#")
		out.append(s.substr(0, h) if h >= 0 else s)
	return "\n".join(out)


## dev_flags.gd's own fields (its top-level vars, but `m`).
func _fields(dev: String) -> Dictionary:
	var out := {}
	for m in RegEx.create_from_string("(?m)^var (\\w+)").search_all(dev):
		if m.get_string(1) != "m":
			out[m.get_string(1)] = true
	return out


## The values of main's own that dev_flags.gd writes.
func _owned(dev: String) -> Dictionary:
	var out := {}
	var w := RegEx.create_from_string("(?<![\\w.])m\\.(\\w+)\\s*(\\[[^\\]]*\\]\\s*)*(\\+|-|\\*|/)?=(?!=)|(?<![\\w.])m\\.(\\w+)\\.(append|clear|erase|merge|push_back|assign)\\(")
	for m in w.search_all(dev):
		var name := m.get_string(1) if m.get_string(1) != "" else m.get_string(4)
		out[name] = true
	return out


func _no_outside_writes(fields: Dictionary) -> void:
	var w := RegEx.create_from_string("\\bflags\\.(\\w+)\\s*(\\[[^\\]]*\\]\\s*)*(\\+|-|\\*|/)?=(?!=)|\\bflags\\.(\\w+)\\.(append|append_array|clear|erase|merge|push_back|assign|resize|fill|sort|remove_at|insert|pop_back|pop_front)\\(")
	for path in _scripts("res://scripts") + _scripts("res://tools"):
		if path == DEV:
			continue
		var code := _code(FileAccess.get_file_as_string(path))
		for m in w.search_all(code):
			var name := m.get_string(1) if m.get_string(1) != "" else m.get_string(4)
			if fields.has(name):
				var line := code.substr(0, m.get_start()).count("\n") + 1
				_fails.append("%s:%d writes flags.%s: a flag's value is set in dev_flags.gd only, when the command line is read" % [path, line, name])


func _owned_documented(owned: Dictionary, main_src: String) -> void:
	var lines := main_src.split("\n")
	for name: String in owned:
		var at := -1
		for i in lines.size():
			if RegEx.create_from_string("^(@\\w+\\s+)*(static\\s+)?var %s\\b" % name).search(lines[i]) != null:
				at = i
				break
		if at < 0:
			_fails.append("dev_flags.gd writes m.%s, which main.gd does not declare" % name)
			continue
		var doc := ""
		var k := at - 1
		while k >= 0 and lines[k].begins_with("##"):
			doc = lines[k] + "\n" + doc
			k -= 1
		if not doc.contains("dev_flags.gd"):
			_fails.append("main.gd's %s (line %d) is written by dev_flags.gd but its doc comment does not say so" % [name, at + 1])


func _main_reads_no_flag(main_src: String) -> void:
	var code := _code(main_src)
	var r := RegEx.create_from_string("\\barg\\s*==\\s*\"\"|\\barg\\.begins_with\\(\"\"\\)")
	# _code blanked the strings; look at the raw text for the flag's dashes on the same lines.
	var raw := main_src.split("\n")
	var cl := code.split("\n")
	var n := 0
	for i in cl.size():
		if r.search(cl[i]) != null and (raw[i].contains("== \"--") or raw[i].contains("begins_with(\"--")):
			n += 1
			if n <= 3:
				_fails.append("main.gd:%d reads a flag itself: parse it in dev_flags.gd" % (i + 1))


## The command line has one reader, release.gd (`Release.game_args()`: nothing in a release build).
func _one_source() -> void:
	var r := RegEx.create_from_string("\\bOS\\.get_cmdline_(user_)?args\\(")
	for path in _scripts("res://scripts"):
		if path == "res://scripts/release.gd":
			continue
		var code := _code(FileAccess.get_file_as_string(path))
		var mm := r.search(code)
		if mm != null:
			_fails.append("%s:%d reads the command line itself: flags come through Release.game_args(), empty in a release build" % [path, code.substr(0, mm.get_start()).count("\n") + 1])


## The release build's case: an empty list keeps every flag at its default.
func _empty_list(fields: Dictionary) -> int:
	var game: Node = load(MAIN).new()
	var fresh := DevFlags.new()
	var f: DevFlags = game.get("flags")
	f.m = game
	var t0 := Time.get_ticks_usec()
	f.parse_with(PackedStringArray())
	var usec := Time.get_ticks_usec() - t0
	for name: String in fields:
		if name in RUN_DECISIONS:
			continue
		if typeof(f.get(name)) != typeof(fresh.get(name)) or f.get(name) != fresh.get(name):
			_fails.append("an empty flag list changed %s (%s, default %s)" % [name, str(f.get(name)), str(fresh.get(name))])
	if f.wants_harness():
		_fails.append("after an empty list wants_harness() is true: a release build would load the harness")
	game.free()
	return usec


## The values `wants_harness()` reads (name -> "flags" for a field of dev_flags.gd, "main" for
## `m.NAME`, a value of main's that a flag sets).
func _wants_names(dev: String, fields: Dictionary, owned: Dictionary) -> Dictionary:
	var lines := dev.split("\n")
	var at := -1
	for i in lines.size():
		if lines[i].begins_with("func wants_harness() -> bool:"):
			at = i
	var out := {}
	if at < 0:
		_fails.append("dev_flags.gd has no `func wants_harness() -> bool:`")
		return out
	var body := ""
	for k in range(at + 1, lines.size()):
		if lines[k].strip_edges() != "" and not lines[k].begins_with("\t"):
			break
		body += lines[k] + "\n"
	for mm in RegEx.create_from_string("(?<![\\w.])m\\.(\\w+)").search_all(body):
		var name := mm.get_string(1)
		if not owned.has(name):
			_fails.append("wants_harness() reads m.%s, which no flag sets" % name)
		out[name] = "main"
	for mm in RegEx.create_from_string("(?<![\\w.])([A-Za-z_]\\w*)").search_all(body):
		var name := mm.get_string(1)
		if name in ["return", "or", "and", "not", "m", "Vector2", "true", "false"]:
			continue
		if fields.has(name):
			out[name] = "flags"
		else:
			_fails.append("wants_harness() reads %s, which is not a flag value" % name)
	if out.is_empty():
		_fails.append("wants_harness() reads no flag value")
	return out


## One fresh game and flags, `parse_with(list)`: does it want the harness?
func _wants_after(list: Array) -> bool:
	var game: Node = load(MAIN).new()
	var f: DevFlags = game.get("flags")
	f.m = game
	f.parse_with(PackedStringArray(list))
	var on := f.wants_harness()
	game.free()
	return on


## wants_harness() after each list. Returns [lists checked false, lists checked true].
func _wants_runs() -> Array:
	var off := 0
	var on := 0
	for list: Array in NO_HARNESS_LISTS:
		off += 1
		if _wants_after(list):
			_fails.append("wants_harness() is true after %s: that run would load the harness" % " ".join(list))
	var stops_file := "user://check_dev_flags_stops_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	var fa := FileAccess.open(stops_file, FileAccess.WRITE)
	if fa == null:
		_fails.append("could not create the --stops fixture")
	else:
		fa.store_string("[[0, 0, 0, -30, 60, \"a\"]]")
		fa.close()
	var book := EggBook.new()
	var egg := ""
	if book.load_eggs() and not book.by_id.is_empty():
		egg = str(book.by_id.keys()[0])
	book.free()
	if egg == "":
		_fails.append("no egg in eggs.json for the --egg= sample")
	for list: Array in HARNESS_LISTS:
		var l := []
		for a: String in list:
			l.append(a.replace("{STOPS}", stops_file).replace("{EGG}", egg))
		on += 1
		if not _wants_after(l):
			_fails.append("wants_harness() is false after %s: its test would run with no harness" % " ".join(l))
	# parse_stream()'s three (it reads the run's own list, so they are set as it sets them)
	for name in ["_spots", "_pass_kind", "_soak_minutes"]:
		var game: Node = load(MAIN).new()
		var f: DevFlags = game.get("flags")
		f.m = game
		match name:
			"_spots": f._spots.append(Vector3(-110, -85, 90))
			"_pass_kind": f._pass_kind = "look"
			"_soak_minutes": game.set("_soak_minutes", 1.0)
		on += 1
		if not f.wants_harness():
			_fails.append("wants_harness() is false with %s set (--spots=, --stream-pass=, --stream-soak=)" % name)
		game.free()
	if fa != null and DirAccess.remove_absolute(ProjectSettings.globalize_path(stops_file)) != OK:
		_fails.append("could not remove the --stops fixture")
	return [off, on]


## The harness (TD-4 a2): its one load, every use in main.gd, and every call's test.
## Returns [calls, of them under a test of a value wants_harness() reads].
func _harness(main_src: String, wants: Dictionary) -> Array:
	if not FileAccess.file_exists(HARNESS):
		_fails.append("there is no %s" % HARNESS)
		return [0, 0]
	var code := _code(main_src).split("\n")
	var raw := main_src.split("\n")
	# the one load
	var loads := []
	for i in code.size():
		if code[i].contains("load(DEV_HARNESS)"):
			loads.append(i)
	var load_at := -1
	if loads.size() != 1 or code[loads[0]].strip_edges() != "harness = load(DEV_HARNESS).new()":
		_fails.append("main.gd loads the harness %d times (one `harness = load(DEV_HARNESS).new()` expected)" % loads.size())
	else:
		load_at = loads[0]
		var k := _prev_code_at(code, load_at)
		if k < 0 or code[k].strip_edges() != "if flags.wants_harness():" or _indent(code[k]) != _indent(code[load_at]) - 1:
			_fails.append("main.gd:%d loads the harness without `if flags.wants_harness():` right above" % (load_at + 1))
		var parsed := {"flags.parse()": -1, "flags.parse_stream()": -1}
		for j in range(load_at - 1, -1, -1):
			var t := code[j].strip_edges()
			if t.begins_with("func ") or t.begins_with("static func "):
				break
			if parsed.has(t) and parsed[t] < 0:
				parsed[t] = j
		for p: String in parsed:
			if parsed[p] < 0:
				_fails.append("main.gd:%d loads the harness before `%s` in the same function: the test flags are not all read yet" % [load_at + 1, p])
	if not main_src.contains("const DEV_HARNESS := \"%s\"" % HARNESS):
		_fails.append("main.gd's DEV_HARNESS is not %s" % HARNESS)
	# nothing else loads it, reaches main's harness, or names it
	var member := RegEx.create_from_string("\\.harness\\b")
	for path in _scripts("res://scripts") + _scripts("res://tools") + _scripts("res://addons"):
		var text := FileAccess.get_file_as_string(path)
		if path != HARNESS and text.contains("preload(\"%s\")" % HARNESS):
			_fails.append("%s preloads dev_harness.gd: it would load in every build" % path)
		if not path.begins_with("res://tools/") and path != MAIN and text.contains("\"%s\"" % HARNESS):
			_fails.append("%s names dev_harness.gd's path: only main.gd loads it" % path)
		if member.search(_code(text)) != null:
			_fails.append("%s reaches main's harness as a member (`self.harness`, `main.harness`): only main.gd calls it, as `harness`, behind `if harness != null:`" % path)
		if path != SELF and "harness" in _literals(text):
			_fails.append("%s names `harness` as a string (`get(\"harness\")`, ...): a call on what it returns is not checked" % path)
	var hs: Variant = load(HARNESS)
	if not (hs is GDScript) or not (hs as GDScript).can_instantiate():
		_fails.append("dev_harness.gd does not compile")
	if RegEx.create_from_string("(?m)^class_name\\b").search(_code(FileAccess.get_file_as_string(HARNESS))) != null:
		_fails.append("dev_harness.gd has a class_name: any script naming it would load it in every build")
	var h_code := _code(FileAccess.get_file_as_string(HARNESS))
	# every use of `harness`
	var calls := 0
	var tested := 0
	var use := RegEx.create_from_string("(?<![\\w.])harness\\b")
	var test_use := RegEx.create_from_string("^harness\\s*!=\\s*null\\b")
	var call_use := RegEx.create_from_string("^harness\\s*\\.\\s*(\\w+)")
	for i in code.size():
		var t := code[i].strip_edges()
		for mm in use.search_all(code[i]):
			var rest := code[i].substr(mm.get_start())
			if t == "var harness: Object = null" and _indent(code[i]) == 0:
				continue
			if i == load_at:
				continue
			if test_use.search(rest) != null:
				continue
			var cm := call_use.search(rest)
			if cm == null:
				_fails.append("main.gd:%d uses `harness` other than in a call or a `harness != null` test" % (i + 1))
				continue
			var callee := cm.get_string(1)
			if callee == "m" and t == "harness.m = self" and load_at >= 0 and i == _next_code_at(code, load_at):
				continue
			calls += 1
			var heads := _enclosing(code, i)
			if not t.begins_with("if harness != null: ") or t.contains(";"):
				_fails.append("main.gd:%d uses harness.%s in a line that is not one statement behind `if harness != null: `: a release build would end there (TD-21)" % [i + 1, callee])
				continue
			# the test above reads a value that loads the harness
			if TESTS_ITSELF.has(callee):
				var body := _body(h_code, callee)
				for v: String in TESTS_ITSELF[callee]:
					if not wants.has(v):
						_fails.append("TESTS_ITSELF: harness.%s reads %s, which wants_harness() does not read" % [callee, v])
					if not body.contains("m.flags.%s" % v):
						_fails.append("TESTS_ITSELF: harness.%s does not read m.flags.%s" % [callee, v])
				continue
			if _reads_wanted(heads, wants):
				tested += 1
			else:
				_fails.append("main.gd:%d calls harness.%s under no test of a value wants_harness() reads: with its flag on the harness may be missing (add the flag to wants_harness(), or list the call in TESTS_ITSELF)" % [i + 1, callee])
	# main's own values that wants_harness() reads: written by the flags and the harness only
	for name: String in wants:
		if wants[name] != "main":
			continue
		var w := RegEx.create_from_string("(?<![\\w.])(self\\.)?%s\\s*(\\[[^\\]]*\\]\\s*)*(\\+|-|\\*|/)?=(?!=)|(?<![\\w.])(self\\.)?%s\\.(append|append_array|clear|erase|merge|push_back|assign|resize|fill|remove_at|insert|pop_back|pop_front)\\(" % [name, name])
		for i in code.size():
			if w.search(code[i]) != null and not code[i].begins_with("var "):
				_fails.append("main.gd:%d writes %s, which wants_harness() reads: only a flag may turn it on" % [i + 1, name])
		var ow := RegEx.create_from_string("\\.%s\\s*(\\[[^\\]]*\\]\\s*)*(\\+|-|\\*|/)?=(?!=)|\\.%s\\.(append|append_array|clear|erase|merge|push_back|assign|resize|fill|remove_at|insert|pop_back|pop_front)\\(" % [name, name])
		for path in _scripts("res://scripts") + _scripts("res://tools") + _scripts("res://addons"):
			if path in [MAIN, DEV, HARNESS]:
				continue
			var oc := _code(FileAccess.get_file_as_string(path))
			var om := ow.search(oc)
			if om != null:
				_fails.append("%s:%d writes .%s, which wants_harness() reads: only a flag may turn it on" % [path, oc.substr(0, om.get_start()).count("\n") + 1, name])
	for name: String in HARNESS_SETS:
		var w := RegEx.create_from_string("(?<![\\w.])%s\\s*=\\s*(\\d+)\\b" % name)
		for i in code.size():
			var mm := w.search(code[i])
			if mm != null and int(mm.get_string(1)) in HARNESS_SETS[name]:
				_fails.append("main.gd:%d sets %s to %s: HARNESS_SETS says only the harness does" % [i + 1, name, mm.get_string(1)])
	return [calls, tested]


## The block headers above line i, innermost first, up to its function's own.
func _enclosing(code: PackedStringArray, i: int) -> PackedStringArray:
	var out := PackedStringArray()
	var ind := _indent(code[i])
	for k in range(i - 1, -1, -1):
		var t := code[k].strip_edges()
		if t == "":
			continue
		var ik := _indent(code[k])
		if ik < ind:
			out.append(t)
			if t.begins_with("func ") or t.begins_with("static func "):
				break
			ind = ik
	return out


## True when a header above reads a value of wants_harness() (flags.NAME, or main's own NAME) or
## one of HARNESS_SETS.
func _reads_wanted(heads: PackedStringArray, wants: Dictionary) -> bool:
	for h in heads:
		if h.begins_with("func ") or h.begins_with("static func "):
			break
		for mm in RegEx.create_from_string("(?<![\\w])flags\\.(\\w+)").search_all(h):
			if wants.get(mm.get_string(1), "") == "flags" and not _negated(h, mm.get_start(), mm.get_end()):
				return true
		for mm in RegEx.create_from_string("(?<![\\w.])(\\w+)").search_all(h):
			if (wants.get(mm.get_string(1), "") == "main" or HARNESS_SETS.has(mm.get_string(1))) and not _negated(h, mm.get_start(), mm.get_end()):
				return true
	return false


## True when the value at [a, b) in a test is read as off: `not X`, `!X`, `X.is_empty()`, `X == ""`,
## `X == 0`, `X < 0`, `X == Vector2.INF`, `X == null` (two of them cancel: `not X.is_empty()` is on).
func _negated(h: String, a: int, b: int) -> bool:
	var before := h.substr(0, a).strip_edges(false, true)
	var neg := before.ends_with(" not") or before == "not" or before.ends_with("(not") or before.ends_with("!")
	var off := RegEx.create_from_string("^(\\.is_empty\\(\\)|\\s*==\\s*(\"\"|0(\\.0)?\\b|Vector2\\.INF|null)|\\s*<=?\\s*0(\\.0)?\\b)").search(h.substr(b)) != null
	return neg != off


## The body of dev_harness.gd's function `name` (its indented lines).
func _body(h_code: String, name: String) -> String:
	var lines := h_code.split("\n")
	var out := ""
	for i in lines.size():
		if lines[i].begins_with("func %s(" % name):
			for k in range(i + 1, lines.size()):
				if lines[k].strip_edges() != "" and not lines[k].begins_with("\t"):
					break
				out += lines[k] + "\n"
	return out


## Every .gd file under dir, its folders too.
func _scripts(dir: String) -> PackedStringArray:
	var out := PackedStringArray()
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			out.append("%s/%s" % [dir, f])
	for d in DirAccess.get_directories_at(dir):
		out.append_array(_scripts("%s/%s" % [dir, d]))
	return out


## The nearest line above i with code (comments are blanked already), or -1.
func _prev_code_at(code: PackedStringArray, i: int) -> int:
	for k in range(i - 1, -1, -1):
		if code[k].strip_edges() != "":
			return k
	return -1


## The nearest line below i with code, or -1.
func _next_code_at(code: PackedStringArray, i: int) -> int:
	for k in range(i + 1, code.size()):
		if code[k].strip_edges() != "":
			return k
	return -1


func _indent(line: String) -> int:
	return line.length() - line.lstrip("\t").length()
