extends SceneTree
## The beta's anonymous play stats (play_stats.gd, docs/STATS.md):
##   mode      the rule for a run: a debug build, `--nosave`, the setting off or no token send
##             nothing; `--stats=log` logs, `--stats=send` without a token only logs, `--stats=off`
##             wins over all; a release build with all four sends
##   list      the white list: an event not on it is dropped, a property not on it is dropped, every
##             value is cast to its type, a string that is not a short slug (a name, a sentence,
##             an e-mail) never leaves
##   key       the token file: none, a broken one or one without a "phc_" token is no token
##   log       a LOG run: `begin` says session_start, a setting change on the list is counted (one
##             off the list, a slider's step, is not), `pause` says session_end once, off says
##             nothing more: the queue is dropped at once
##   signals   the director passes each run's start and end on (activities.gd run_started,
##             run_ended) and an activity keeps how its run ended (activity.gd end_how); the
##             story funnel: `call` answers, `chapter_start`, `chapter_done` with silver or gold
##   crumbs    the crash and hang crumbs (architecture audit, 2026-11-30): the checkpoint holds where
##             the player was (activity, district, vehicle, sector, worker, venue), a lost session's
##             end carries them (a key off the list, a position, never does); a worker that holds
##             the main thread (sector_streamer.gd `_join_worker`, `stuck_ms` shortened here) writes
##             `hang` into the checkpoint at once, and a wait that ends says `stall` and clears it
##   build 20 T5: fps_sample carries the window's longest frame and its hitches (real frame times)
##             and the heat, and a level or vehicle change starts a new window; quality_change says
##             why (live_down / live_up / resume / player / auto); a level Auto took on the way back
##             from the background is a quality_change (hunt B-21); the heli's outings: takeoff,
##             landing with district, roof or ground and seconds, and a flight that ended without a
##             landing (hunt B-28, A4)
## No map, no network. Exits 1 on a problem.
##
##   godot --headless --path game --script res://tools/check_stats.gd

const PlayStats := preload("res://scripts/play_stats.gd")
const LaunchMark := preload("res://scripts/launch_mark.gd")
const ExitReason := preload("res://scripts/exit_reason.gd")
const Main := preload("res://scripts/main.gd")
const Settings := preload("res://scripts/settings.gd")
const Activities := preload("res://scripts/activities.gd")
const Activity := preload("res://scripts/activity.gd")
const Wallet := preload("res://scripts/wallet.gd")
const Fakes := preload("res://tools/fakes.gd")
const Hints := preload("res://scripts/hints.gd")
const Messages := preload("res://scripts/messages.gd")
const HudScript := preload("res://scripts/hud.gd")
const SectorStreamer := preload("res://scripts/sector_streamer.gd")

var _problems: Array[String] = []


func _initialize() -> void:
	if not (PlayStats as GDScript).can_instantiate():
		print("check_stats: FAIL play_stats.gd does not compile")
		quit(1)
		return
	_mode()
	_list()
	_key()
	await process_frame
	_consent()
	_enable_while_playing()
	_launch_state()
	_log()
	_driving()
	_zoom()
	_device()
	_signals()
	_garage_actions()
	_attempt_log()
	_crumbs()
	_heli()
	_opening()
	for path: String in ["none", "skip", "full"]:
		_handoff(path)
	_launches_lost()
	_documented()
	if _problems.is_empty():
		print("check_stats: OK")
		quit(0)
	else:
		for p in _problems:
			print("check_stats: FAIL ", p)
		quit(1)


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_problems.append(what)


func _mode() -> void:
	var OFF := PlayStats.Mode.OFF
	var LOG := PlayStats.Mode.LOG
	var SEND := PlayStats.Mode.SEND
	# debug, persistent, setting, flag, key
	_expect(PlayStats.mode_for(false, true, true, "", true) == SEND, "release + save + setting + key should send")
	_expect(PlayStats.mode_for(true, true, true, "", true) == OFF, "a debug build sent without a flag")
	_expect(PlayStats.mode_for(false, false, true, "", true) == OFF, "--nosave sent")
	_expect(PlayStats.mode_for(false, true, false, "", true) == OFF, "the setting off sent")
	_expect(PlayStats.mode_for(false, true, true, "", false) == OFF, "no token but not OFF")
	_expect(PlayStats.mode_for(true, false, true, "log", false) == LOG, "--stats=log did not log")
	for flag: String in ["log", "send"]:
		_expect(PlayStats.mode_for(true, true, false, flag, true) == OFF, "debug override ignored opt-out")
	_expect(PlayStats.mode_for(true, false, true, "send", false) == LOG, "--stats=send without a token did not fall back to log")
	_expect(PlayStats.mode_for(true, false, true, "send", true) == SEND, "--stats=send with a token did not send")
	_expect(PlayStats.mode_for(false, true, true, "off", true) == OFF, "--stats=off did not win")


func _list() -> void:
	for row: Array in [
			["offer_decision", {"phase": "order", "decision": "accepted", "deliberate": true, "source": "tap"}],
			["run_commit", {"chapter": "padel", "source": "restore", "deliberate": false, "origin_launch": 1, "origin_run": 2}],
			["run_bank", {"outcome": "lost", "zl": 0, "bonus": 0, "medal": "silver", "origin_launch": 1, "origin_run": 2}],
			["handoff", {"chapter": "chairs", "action": "started", "next_run": 5}],
			["stand_approach", {"distance_band": "7_11", "speed_band": "12_plus", "assist": true, "seen": false, "outcome": "passed"}],
			["first_drop", {"reason": "stuck"}]]:
		if row[0] != "stand_approach":
			row[1].merge({"activity": "probe", "run": 4})
		_expect(PlayStats.clean(row[0], row[1].merged({"position": Vector2.ZERO})).get("props") == row[1],
				"attempt schema " + row[0])
	_expect(PlayStats.clean("offer_decision", {"decision": "invented"}).is_empty(), "unknown decision escaped")
	# Codex review 13 Dec #12/#13: the guided flag survives the whitelist; an unanswered first ticket is "expired".
	for ev: String in PlayStats.ATTEMPT_ROWS:
		_expect(PlayStats.EVENTS[ev].get("guided") == TYPE_BOOL, "attempt row %s drops guided" % ev)
	_expect(not PlayStats.clean("first_drop", {"activity": "kebab", "run": 1, "reason": "expired"}).is_empty(), "first_drop expired dropped")
	_expect(PlayStats.clean("not_an_event", {"a": 1}).is_empty(), "an event off the list was kept")
	var e := PlayStats.clean("activity_end", {"activity": "Bar Crawl", "job": 1, "how": "done", "duration_s": 61.7,
			"t_play_s": 12.2, "name": "Jan Kowalski"})
	_expect(not e.is_empty(), "activity_end dropped")
	if e.is_empty():
		return
	var p: Dictionary = e["props"]
	_expect(not p.has("name"), "a property off the list was kept")
	_expect(p.get("activity") == "bar_crawl", "slug: 'Bar Crawl' gave %s" % p.get("activity"))
	_expect(p.get("job") is bool and p["job"] == true, "a bool was not cast")
	_expect(p.get("duration_s") is int and p["duration_s"] == 61, "an int was not cast: %s" % p.get("duration_s"))
	_expect(PlayStats.slug("Śródmieście") == "srodmiescie", "slug folds Polish letters: %s" % PlayStats.slug("Śródmieście"))
	for bad in ["ola@example.com", "a sentence that is far too long to be a slug ever", "nazwa/ścieżka", ""]:
		_expect(PlayStats.slug(bad) == "", "slug let '%s' through" % bad)
	for outcome in ["failed", "routed", "reached", "started", "exit", "expired"]:
		var data := {"beat": "janusz", "how": outcome, "t_play_s": 31}
		_expect(PlayStats.clean("guide_beat", data).get("props") == data, "guide outcome lost: %s" % outcome)
	var r := PlayStats.clean("radio", {"station": "who knows? (free text)"})
	_expect(not (r["props"] as Dictionary).has("station"), "free text left as a station")
	for row: Array in [["launch_stage", {"stage": "title_ready", "ms": 123, "cap_hit": true}],
			["control_ready", {"fresh_save": true}], ["first_input", {"ms": 8}]]:
		_expect(PlayStats.clean(row[0], row[1]).get("props") == row[1], "missing launch schema: %s" % [row])
	_expect(PlayStats.clean("launch_stage", {"stage": "unknown"}).is_empty(), "unlisted launch stage accepted")


func _key() -> void:
	var dir := OS.get_user_data_dir()
	_expect(PlayStats.read_key(dir.path_join("no_such_stats_key.json")).is_empty(), "a missing key file gave a key")
	var path := dir.path_join("check_stats_key.json")
	for text in ["{broken", "{\"api_key\": \"sk_live_x\"}", "[]"]:
		var f := FileAccess.open(path, FileAccess.WRITE)
		f.store_string(text)
		f.close()
		_expect(PlayStats.read_key(path).is_empty(), "a bad key file gave a key: %s" % text)
	var g := FileAccess.open(path, FileAccess.WRITE)
	g.store_string("{\"api_key\": \"phc_test\", \"host\": \"https://eu.i.posthog.com\"}")
	g.close()
	_expect(str(PlayStats.read_key(path).get("api_key", "")) == "phc_test", "a good key file was refused")
	DirAccess.remove_absolute(path)


## A stale ON setting must not undo the SDK's already persisted opt-out at startup.
func _consent() -> void:
	var key := {"api_key": "phc_check_stats_consent", "host": "http://127.0.0.1:1"}
	var dir := "user://posthog".path_join((str(key["host"]) + "|" + str(key["api_key"])).sha256_text())
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	var state := dir.path_join("state.json")
	var f := FileAccess.open(state, FileAccess.WRITE)
	f.store_string(JSON.stringify({"version": 1, "data": {"opted_out": true}}))
	f.close()
	var s := PlayStats.new()
	s._key = key
	s._setting_on = true
	s.mode = PlayStats.Mode.SEND
	root.add_child(s)
	s._start_sdk()
	var opted_out: bool = s._sdk != null and s._sdk.is_initialized and s._sdk.is_opted_out
	_expect(opted_out and s.mode == PlayStats.Mode.OFF and not s._setting_on,
			"a stale stats ON setting does not opt the SDK back in on launch")
	s.watch({"boot_ms": 1})
	s.begin(false, true)
	s.opening_ended()
	s._on_drive_input()
	_expect(s.tracked.is_empty() and s._launch.ordinal == 0, "SDK opt-out recorded a launch")
	if opted_out:
		var settings := Settings.new()
		settings.path = dir.path_join("settings.cfg")
		settings.save()
		var tmp := ProjectSettings.globalize_path(settings.path + ".tmp")
		DirAccess.make_dir_absolute(tmp)
		settings.stats = false
		settings.save()
		s._sdk.opt_in()
		s._setting_on = true
		s.mode = PlayStats.Mode.SEND
		s.set_enabled(false)
		var stale := Settings.new()
		stale.path = settings.path
		stale.load_file()
		var persisted: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(state))
		_expect(stale.stats and s.mode == PlayStats.Mode.OFF and persisted["data"]["opted_out"],
				"a failed settings write persists the SDK opt-out at once")
		DirAccess.remove_absolute(tmp)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings.path))
	s.free()
	for file: String in [state, dir.path_join("events"), dir]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(file))


func _device() -> void:
	# Perf thread (2026-11-23): app_build names the build when the export wrote its stamp.
	_expect(PlayStats.build_name("res://no/such/stamp.json").ends_with(" (dev)"), "no stamp: %s" % PlayStats.build_name("res://no/such/stamp.json"))
	# Fix 3a (2026-12-10): with a stamp, the whole name (feedback, PostHog) and Settings' number only.
	var stamp := "user://check_stats_stamp.json"
	var sf := FileAccess.open(stamp, FileAccess.WRITE)
	sf.store_string("{\"build\": \"20\", \"commit\": \"839dfd2\"}")
	sf.close()
	var ver := str(ProjectSettings.get_setting("application/config/version", ""))
	_expect(PlayStats.build_name(stamp) == "%s (20, 839dfd2)" % ver, "build_name with a stamp: %s" % PlayStats.build_name(stamp))
	_expect(PlayStats.build_name(stamp, false) == "%s (20)" % ver, "build_name without the commit: %s" % PlayStats.build_name(stamp, false))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(stamp))
	var panel_src := FileAccess.get_file_as_string("res://scripts/settings_panel.gd")
	var card_src := FileAccess.get_file_as_string("res://scripts/feedback.gd")
	_expect(panel_src.contains("PlayStats.build_name(PlayStats.BUILD_STAMP, false)"), "Settings' version is not the stamp's build number")
	_expect(card_src.contains("return PlayStats.build_name()"), "the feedback card does not send the whole build name")
	_expect(PlayStats.device_name("iPhone17,2") == "iphone_16_pro_max", "iPhone17,2 is not the 16 Pro Max")
	_expect(PlayStats.device_name("iPhone99,1") == "iphone99.1", "an unknown iPhone code: %s" % PlayStats.device_name("iPhone99,1"))
	_expect(PlayStats.device_name("SM-S918B") == "sm-s918b", "an Android model code: %s" % PlayStats.device_name("SM-S918B"))
	_expect(PlayStats.device_name("A phone with a very long name that is no slug at all") == "", "a long model was sent")
	_expect(PlayStats.platform_for("iOS", "iPhone99,10") == "mac_ios_app", "an iPhone app on a Mac is not mac_ios_app")
	_expect(PlayStats.platform_for("iOS", "iPhone17,2") == "ios" and PlayStats.platform_for("Android", "SM-S918B") == "android", "platform_for iOS/Android")
	_expect(PlayStats.platform_for("macOS", "MacBookPro18,1") == "macos", "a native Mac build is macos")
	_expect(PlayStats.is_mac_model("iPad99,2") and not PlayStats.is_mac_model("iPad13,1"), "is_mac_model")
	# Mac review 2026-12-20: F's Mac sent iPad8,6; the Mac GPU makes it a Mac, an A12X keeps it an iPad.
	_expect(PlayStats.platform_for("iOS", "iPad8,6", "Apple M4 Pro (Apple9)") == "mac_ios_app", "iPad8,6 on a Mac GPU is not mac_ios_app")
	_expect(PlayStats.platform_for("iOS", "iPad8,6", "Apple A12X GPU (Apple5)") == "ios", "a real iPad8,6 reads as a Mac")
	_expect(PlayStats.platform_for("iOS", "iPad16,3", "Apple M4 (Apple9)") == "ios", "an M4 iPad reads as a Mac")
	# Godot's Metal name has a "(AppleN)" suffix; the slug refused brackets, so iOS sent no gpu.
	_expect(PlayStats.gpu_slug("Apple A18 Pro GPU (Apple9)") == "apple_a18_pro_gpu", "iOS gpu slug: %s" % PlayStats.gpu_slug("Apple A18 Pro GPU (Apple9)"))
	_expect(PlayStats.gpu_slug("Apple M4 Pro (Apple9)") == "apple_m4_pro", "Mac gpu slug: %s" % PlayStats.gpu_slug("Apple M4 Pro (Apple9)"))
	_expect(not PlayStats.STRIPPED.has("$device_model") and PlayStats.STRIPPED.has("$locale"), "STRIPPED is not just the locale")
	# Quality audit 2026-12-04: the GPU super property, a short slug.
	for row: Array in [["Mali-G52 MC2", "mali_g52_mc2"], ["Adreno (TM) 610", "adreno_610"], ["Apple A18 Pro GPU", "apple_a18_pro_gpu"], ["", ""]]:
		_expect(PlayStats.gpu_slug(row[0]) == row[1], "gpu_slug(%s): %s, wanted %s" % [row[0], PlayStats.gpu_slug(row[0]), row[1]])


func _log() -> void:
	var s: PlayStats = PlayStats.new()
	root.add_child(s)
	s.setup(true, false, true, "", {})
	_expect(s.mode == PlayStats.Mode.OFF, "a debug run without --stats= is not OFF")
	s.begin()
	_expect(s.tracked.is_empty(), "an OFF run tracked")
	s.setup(true, false, true, "log", {"platform": "Linux"})
	s.load_ms = 4321
	# Quality audit 2026-12-04: a launch says what it plays on (settings_now), a resume doesn't.
	var st := Settings.new()
	st.pitch = 40.0
	s.settings = st
	s.begin()
	_expect(_names(s).has("session_start"), "no session_start")
	var snap: Array = s.tracked.filter(func(e: Dictionary) -> bool: return e["event"] == "settings_now")
	_expect(snap.size() == 1 and int(snap[0]["props"]["angle"]) == 40 and snap[0]["props"]["choice"] == "auto"
			and snap[0]["props"].has("fps") and snap[0]["props"].has("controls"), "settings_now: %s" % [snap])
	var sess: Dictionary = s.tracked.filter(func(e: Dictionary) -> bool: return e["event"] == "session_start")[0]
	_expect(int(sess["props"].get("load_ms", -1)) == 4321 and s.load_ms == 0, "session_start's load_ms: %s" % sess)
	# Perf thread: fps samples at FPS_AT (quality audit 2026-12-04: 0.5, 2, 5, 10 and 20 minutes of
	# play), with the level, the image's scale, the cap and Auto vs the player's pick.
	var level := ["High"]
	s.quality_now = func() -> String: return level[0]
	s.image_scale = func() -> int: return 2
	s.frame_cap = func() -> int: return 60
	var picture := ["high", "race", false]
	s.camera_now = func() -> Array: return picture
	# Fix 3e (2026-12-10): the governor's CPU ms per frame, its levels and the frame's triangles.
	var gov: RefCounted = load("res://scripts/governor.gd").new()
	gov.cpu_ms = 7.2
	gov.gpu = 1
	gov.held = true
	s.governor = gov
	for t: float in [31.0, 121.0, 301.0, 601.0, 1201.0, 1300.0]:
		s._play = t
		for i in PlayStats.FPS_WINDOW + 1:
			s._second()
	var samples := s.tracked.filter(func(e: Dictionary) -> bool: return e["event"] == "fps_sample")
	_expect(samples.size() == PlayStats.FPS_AT.size(), "fps samples: %d, wanted %d" % [samples.size(), PlayStats.FPS_AT.size()])
	if samples.size() == PlayStats.FPS_AT.size():
		var p0: Dictionary = samples[1]["props"]
		_expect(int(p0["minute"]) == 2 and int(samples[3]["props"]["minute"]) == 10 and p0["quality"] == "high"
				and int(p0["scale"]) == 2 and int(p0["frame_cap"]) == 60 and p0["choice"] == "auto", "fps_sample's props: %s" % p0)
		_expect(is_equal_approx(float(p0.get("cpu_ms", -1.0)), 7.2) and p0.get("governor") == "g1_c%d_held" % gov.cpu
				and p0.has("tris"), "fps_sample's cpu_ms, governor and tris: %s" % p0)
		_expect(p0.get("vehicle") == "car", "fps_sample's place: %s" % p0)
		_expect(p0.get("camera") == "high" and p0.get("camera_source") == "race" and p0.get("lens_lean") == false,
				"fps_sample's camera: %s" % p0)
		_expect(p0.has("worst_ms") and p0.has("hitches") and int(p0.get("heat", 99)) == -1, "fps_sample's worst_ms, hitches and heat (-1 off Android): %s" % p0)
	# Plan row 10 (2026-12-10): still_playing at 2, 5 and 10 minutes of play, once each.
	var playing := s.tracked.filter(func(e: Dictionary) -> bool: return e["event"] == "still_playing").map(
			func(e: Dictionary) -> int: return int(e["props"]["minute"]))
	_expect(playing == [2, 5, 10], "still_playing minutes: %s" % [playing])
	# The level drawn changes (Auto's step on resume): one quality_change, from → to, by Auto.
	s._fps_sent = 0  # the window runs again (it stops once every sample is sent)
	level[0] = "Low"
	s._second()
	s._second()
	var changes := s.tracked.filter(func(e: Dictionary) -> bool: return e["event"] == "quality_change")
	_expect(changes.size() == 1 and changes[0]["props"]["from"] == "high" and changes[0]["props"]["to"] == "low"
			and changes[0]["props"]["choice"] == "auto" and changes[0]["props"].get("why") == "auto", "quality_change: %s" % [changes])
	_expect(s._fps.size() == 2, "a new level starts a new fps window (two seconds since) (%d seconds in it)" % s._fps.size())
	for i in picture.size():
		picture[i] = ["cabin", "player", true][i]
		s._second()
		_expect(s._fps.size() == 1, "changing FPS camera field %d starts a new window" % i)
	s.camera_cut()
	s._second()
	_expect(s._fps.is_empty(), "a brief camera handoff between samples discards the mixed second")
	# Build 20 T5: a hitch in the window is named by its real frame time.
	s._process(0.25)
	s._tick = PlayStats.TICK
	s._process(0.0)
	_expect(s._worst.back() >= 249 and s._hitch.back() == 1, "a 250 ms frame is the second's worst and one hitch (%s, %s)" % [s._worst, s._hitch])
	s.change_why = "live_down"
	level[0] = "Medium"
	s._second()
	level[0] = "Low"
	s._second()
	changes = s.tracked.filter(func(e: Dictionary) -> bool: return e["event"] == "quality_change")
	_expect(changes.size() == 3 and changes[1]["props"].get("why") == "live_down" and changes[2]["props"].get("why") == "auto",
			"quality_change's why: the live step's once, then Auto's (%s)" % [changes])
	# Fix 3e: the quality_tier super property follows the level drawn (it was the launch's only).
	_expect(s._supers.get("quality_tier") == "low", "quality_tier after a change to Low: %s" % s._supers.get("quality_tier"))
	level[0] = "High"
	s._on_setting("traffic", 2)
	s._on_setting("master", 0.4)
	s._on_setting("traffic", 2)  # fix 3b: the same value again is not counted
	_expect(_names(s).count("setting") == 1, "settings counted: %d (traffic yes, a volume slider no)" % _names(s).count("setting"))
	_expect(FileAccess.file_exists(PlayStats.CHECKPOINT_PATH), "no session checkpoint while playing")
	s.pause()
	s.pause()
	_expect(not FileAccess.file_exists(PlayStats.CHECKPOINT_PATH), "the checkpoint stayed after an end in order")
	_expect(_names(s).count("session_end") == 1, "session_end %d times" % _names(s).count("session_end"))
	s.resume()
	_expect(_names(s).count("session_start") == 2, "resume did not start a new stretch")
	_expect(_names(s).count("settings_now") == 1, "a resume sent settings_now again (%d)" % _names(s).count("settings_now"))
	# A resumed stretch counts its own minutes (1300 s before the background, 180 s after it).
	s._play += 180.0
	s.pause()
	var ends := s.tracked.filter(func(e: Dictionary) -> bool: return e["event"] == "session_end")
	_expect(ends.size() == 2 and is_equal_approx(float(ends[1]["props"]["minutes_played"]), 3.0),
			"the resumed stretch's minutes_played: %s, wanted 3.0 (not the whole launch)" % [ends.back()["props"] if not ends.is_empty() else {}])
	# Hunt B-21: Auto takes a level on the way back from the background (quality_keep.gd `resumed`,
	# before play_stats.resume): it is a quality_change, not the new stretch's starting point.
	level[0] = "Medium"
	s.resume()
	s._second()
	changes = s.tracked.filter(func(e: Dictionary) -> bool: return e["event"] == "quality_change")
	_expect(changes.size() == 4 and changes[3]["props"]["from"] == "low" and changes[3]["props"]["to"] == "medium",
			"a level taken on the resume is a quality_change (%s)" % [changes.back() if not changes.is_empty() else {}])
	var n := s.tracked.size()
	s.set_enabled(false)
	s.track("radio", {"station": "nocna_fm"})
	s.pause()
	_expect(s.tracked.size() == n and s.mode == PlayStats.Mode.OFF, "events tracked after the setting went off")
	s.queue_free()
	# A killed session leaves its checkpoint: the next launch says session_end how=lost and crashed_before.
	var f := FileAccess.open(PlayStats.CHECKPOINT_PATH, FileAccess.WRITE)
	f.store_string("{\"play\": 600.0, \"km\": 2500.0, \"runs\": 2, \"zl\": 40, \"heli_pct\": 10}")
	f.close()
	var t: PlayStats = PlayStats.new()
	root.add_child(t)
	t.setup(true, false, true, "log", {})
	t.begin()
	var lost := t.tracked.filter(func(e: Dictionary) -> bool: return e["event"] == "session_end")
	_expect(lost.size() == 1 and lost[0]["props"].get("how") == "lost" and float(lost[0]["props"].get("minutes_played", 0)) == 10.0, "a lost session was not recovered: %s" % [lost])
	var starts := t.tracked.filter(func(e: Dictionary) -> bool: return e.event == "session_start")
	_expect(starts.size() == 1 and starts[0].props.crashed_before, "session_start did not carry crashed_before")
	_expect(lost.size() == 1 and not lost[0].props.has("launch"), "legacy checkpoint acquired the new launch ordinal")
	_expect(lost.size() == 1 and PlayStats.DRIVING.keys().all(func(k: String) -> bool: return not lost[0].props.has(k)),
			"a checkpoint from before the driving fields must not report this launch's: %s" % [lost])
	t.pause()
	t.queue_free()
	# The story funnel: the three new events pass the white list, with their props.
	for ev: Array in [["call", {"id": "padel", "activity": "trend job", "choice": "taken", "t_play_s": 40}],
			["chapter_start", {"id": "padel", "n": 2, "order": 1, "replay": false, "t_play_s": 50}],
			["chapter_done", {"id": "padel", "n": 2, "order": 1, "result": "gold", "replay": false, "duration_s": 200, "t_play_s": 250}]]:
		var c := PlayStats.clean(str(ev[0]), ev[1])
		_expect(not c.is_empty() and (c["props"] as Dictionary).size() == (ev[1] as Dictionary).size(), "%s is not on the list with all its props: %s" % [ev[0], c])
	_expect(PlayStats.result_name(0) == "none" and PlayStats.result_name(1) == "silver" and PlayStats.result_name(2) == "gold", "result_name")
	_expect(not PlayStats.clean("chapter_attempt_failed",
			{"id": "boat", "phase": "race", "reason": "eliminated", "failures": 3, "active_s": 98}).is_empty(),
			"the skip funnel accepts a completed unsuccessful attempt")
	_expect(not PlayStats.clean("chapter_skip_offered",
			{"id": "boat", "reason": "stalled", "failures": 0, "stalled_s": 180}).is_empty(),
			"the skip funnel accepts a stall threshold")
	_expect(PlayStats.clean("chapter_skip_decision",
			{"id": "boat", "decision": "timeout", "surface": "phone"}).is_empty(), "timeout is not a skip decision")
	_expect(not PlayStats.clean("chapter_skipped", {"id": "boat", "successor": "none", "cleared": 7}).is_empty()
			and PlayStats.clean("run_bank", {"outcome": "skipped"}).is_empty(),
			"the finale reports skip progression without a run bank event")
	var g := PlayStats.clean("first_job", {"stage": "start", "activity": "Bar Crawl", "t_play_s": 5})
	_expect(not g.is_empty() and g["props"].get("stage") == "start", "first_job is not on the list")


## The crash and hang crumbs: the white list, the checkpoint, the recovery and the streamer's hang.
func _crumbs() -> void:
	var e := PlayStats.clean("session_end", {"how": "lost", "activity": "Bar Crawl", "district": "Śródmieście",
			"vehicle": "heli", "sector": "s_-2_1", "worker": "s_-3_1", "venue": "drift", "hang": "jump",
			"x": 1780.6, "pos": "(-1780.6, 133.3)"})
	var p: Dictionary = e.get("props", {})
	_expect(p.get("activity") == "bar_crawl" and p.get("district") == "srodmiescie" and p.get("sector") == "s_-2_1"
			and p.get("worker") == "s_-3_1" and p.get("hang") == "jump" and p.get("vehicle") == "heli", "crumbs dropped from session_end: %s" % p)
	_expect(not p.has("x") and not p.has("pos"), "a position left with the crumbs: %s" % p)
	var st := PlayStats.clean("stall", {"why": "jump", "sector": "s_0_0", "seconds": 31.6, "t_play_s": 90})
	_expect(not st.is_empty() and int(st["props"].get("seconds", 0)) == 31, "stall is not on the list: %s" % st)
	# A session with the director, the districts and the streamer handed in.
	var acts := FakeActs.new()
	var dist := FakeDistricts.new()
	var streamer: SectorStreamer = SectorStreamer.new()
	streamer.stuck_ms = 100
	streamer.stuck_error = false
	var s: PlayStats = PlayStats.new()
	root.add_child(s)
	s.setup(true, false, true, "log", {})
	s.watch({"activities": acts, "districts": dist, "streamer": streamer})
	s.begin()
	var c := s.crumbs()
	_expect(c.get("activity") == "trend job" and c.get("district") == "powisle" and c.get("vehicle") == "car"
			and not c.has("sector") and not c.has("worker") and not c.has("venue"), "crumbs: %s" % c)
	# The worker holds the main thread past stuck_ms: the checkpoint says hang at once.
	var mid: Array = []
	streamer.worker_stuck.connect(func(_w: String, _s: String, _ms: int, done: bool) -> void:
		if not done:
			mid.append(_checkpoint()))
	streamer._task_key = Vector2i(-2, 1)
	streamer._thread = Thread.new()
	streamer._thread.start(func() -> void: OS.delay_msec(400))
	var waited: int = streamer._join_worker("jump", false)
	_expect(waited >= 300, "the fake worker was not waited for: %d ms" % waited)
	_expect(mid.size() == 1 and str(mid[0].get("hang", "")) == "jump" and str(mid[0].get("crumbs", {}).get("worker", "")) == "s_-2_1",
			"no hang in the checkpoint while the worker held the main thread: %s" % [mid])
	var stalls := s.tracked.filter(func(x: Dictionary) -> bool: return x["event"] == "stall")
	_expect(stalls.size() == 1 and stalls[0]["props"].get("sector") == "s_-2_1" and stalls[0]["props"].get("why") == "jump", "stall: %s" % [stalls])
	_expect(str(_checkpoint().get("hang", "x")) == "", "the hang stayed in the checkpoint after the wait ended")
	# Killed during a hang: the next launch's lost end carries the crumbs and the hang.
	acts.tag = "bar crawl"
	s._hang = "quit"
	s._write_checkpoint()
	s.set_process(false)
	s.queue_free()
	var t: PlayStats = PlayStats.new()
	root.add_child(t)
	t.setup(true, false, true, "log", {})
	t.begin()
	var lost := t.tracked.filter(func(x: Dictionary) -> bool: return x["event"] == "session_end")
	var lp: Dictionary = lost[0]["props"] if lost.size() == 1 else {}
	_expect(lp.get("how") == "lost" and lp.get("hang") == "quit" and lp.get("activity") == "bar_crawl"
			and lp.get("district") == "powisle" and lp.get("vehicle") == "car", "the lost end's crumbs: %s" % lp)
	t.pause()
	t.queue_free()
	streamer.free()
	acts.free()
	dist.free()


func _checkpoint() -> Dictionary:
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(PlayStats.CHECKPOINT_PATH)) == OK and json.data is Dictionary:
		return json.data
	return {}


class FakeActs extends Node:
	var tag := "trend job"
	func busy_tag() -> String:
		return tag


class FakeDistricts extends Node:
	signal discovered(id: String, card: bool)
	var current := "powisle"


func _names(s: PlayStats) -> Array:
	return s.tracked.map(func(e: Dictionary) -> String: return str(e["event"]))


class TestRace extends Activity:
	signal race_over(who: String, won: bool)


func _events(s: PlayStats, event: String) -> Array:
	return s.tracked.filter(func(e: Dictionary) -> bool: return e.event == event).map(func(e: Dictionary) -> Dictionary: return e.props)


func _attempt_log() -> void:
	var w := Wallet.new()
	w.persistent = false
	var hud := Fakes.Hud.new()
	var world := Node3D.new()
	root.add_child(world)
	var d := Activities.new()
	d.wallet = w
	var s := PlayStats.new()
	s.state_path = ""
	s.mode = PlayStats.Mode.LOG
	s.watch({"wallet": w, "activities": d})
	var directions := Activity.new()
	directions.hud = hud
	directions.wallet = w
	directions.setup(world)
	d.add(directions)
	directions.ring()
	hud.press(0)
	directions.finish()
	_expect(_events(s, "run_commit").is_empty() and _events(s, "run_bank").is_empty(),
			"picking up garage directions never starts or banks an attempt")
	var a := Activity.new()
	a.hud = hud
	a.wallet = w
	a.setup(world)
	d.add(a)
	a.offer_step("pin", "shown", "phone")
	a.offer_step("pin", "accepted", "phone")
	_expect(_events(s, "run_commit").is_empty() and _events(s, "run_bank").is_empty(), "a food pin is only a decision")
	a.start()
	w.pay(50)
	w.pay(10, 1, "courier")
	w.pay(0, 1, "meet_race")
	w.pay(20, 0, "roundup")
	a.result = Activity.Result.NONE
	a.pay_and_bank(0, 0, "meet_drag", false, false)
	_expect(_events(s, "run_bank").is_empty(), "unrelated payments never bank")
	w.job_paid.connect(func(_kind: String) -> void: w.add_job_bonus(12, 0))
	w.hold_save()
	a.pay_result(70, 5, "kebab")
	_expect(_events(s, "run_bank").is_empty(), "a held write is not yet a receipt")
	w.release_save()
	a._receipt(12, 70, "done", 0)
	a.finish()
	var banks := _events(s, "run_bank")
	_expect(banks.size() == 1 and banks[0].zl == 70 and banks[0].bonus == 12, "one confirmed payment, separate bonus")
	a.start()
	w.persistent = true
	w.path = "user://check_stats_missing_directory/save.cfg"
	a.pay_result(20, 1, "kebab")
	_expect(w.save_error != OK, "failed-write fixture")
	w.persistent = false
	w.save()
	a.finish()
	_expect(_events(s, "run_bank") == banks, "a failed write cannot bank on a later save or dismissal")
	# Code review 13 Dec: a rematch (the drag's REWANŻ) banks its own result after the first loss.
	var s2 := PlayStats.new()
	s2.state_path = ""
	s2.mode = PlayStats.Mode.LOG
	var rm := Activity.new()
	rm.tag = "rematch fixture"
	s2._attempt("commit", {"source": "tap", "chapter": ""}, rm)
	var n0 := _events(s2, "run_bank").size()
	var res := {"zl": 0, "bonus": 0, "outcome": "lost", "medal": Activity.Result.NONE}
	s2._attempt("bank", res.duplicate(), rm)
	s2._attempt("bank", res.duplicate(), rm)
	_expect(_events(s2, "run_bank").size() == n0 + 1, "one bank per run without a rematch")
	s2._attempt("rebank", {}, rm)
	s2._attempt("bank", {"zl": 90, "bonus": 0, "outcome": "won", "medal": Activity.Result.GOLD}, rm)
	_expect(_events(s2, "run_bank").size() == n0 + 2 and _events(s2, "run_bank")[-1].outcome == "won", "a rematch's win banks after a rebank")
	rm.free()
	s2.free()
	var race := TestRace.new()
	race.hud = hud
	race.setup(world)
	d.add(race)
	var starts := _events(s, "run_commit").size()
	race.start()
	race.race_over.emit("test", false)
	race.finish("quit")
	_expect(_events(s, "run_commit").size() == starts and _events(s, "run_bank") == banks, "countdown and quit are not a race")
	race.start()
	race.race_over.emit("test", false)
	race.finish("lost")
	banks = _events(s, "run_bank")
	_expect(banks.size() == 2 and banks.back().outcome == "lost" and banks.back().zl == 0, "verified unpaid loss")
	race.start()
	w.pay(100, 10, "race")
	_expect(_events(s, "run_bank") == banks, "a payment alone is not a verified race")
	race.race_over.emit("test", true)
	_expect(_events(s, "run_bank").size() == 3, "race win before dismissal")
	race.finish("won")
	_expect(_events(s, "run_commit").size() == starts + 2 and _events(s, "run_bank").size() == 3,
			"each verified race joins once")
	a.start()
	a.handoff_step("ride", "shown")
	a.handoff_step("ride", "play")
	a.finish()
	a.intent = "handoff"
	a.offer_step("phone", "accepted", a.intent)
	a.start()
	var joined: Dictionary = _events(s, "handoff").back()
	var commit: Dictionary = _events(s, "run_commit").back()
	_expect(joined.action == "started" and joined.next_run == commit.run and commit.chapter == "none",
			"a ride handoff joins the new run without inventing a story chapter")
	a.handoff_step("kebab", "play")
	a.finish()
	a.offer_step("pin", "accepted", "handoff")
	_expect(s._handoff.is_empty() and _events(s, "run_commit").back() == commit, "route only ends the handoff without a run")
	s.free()
	directions.free()
	race.free()
	a.free()
	world.free()
	hud.free()
	w.free()


func _signals() -> void:
	var d := Activities.new()
	_expect(d.has_signal("run_started") and d.has_signal("run_ended"), "activities.gd has no run_started / run_ended")
	var a := Activity.new()
	_expect(a.end_how == "ended", "activity.gd end_how missing")
	var got: Array = []
	d.run_ended.connect(func(x: Object, how: String, secs: float) -> void: got.append([x, how, secs]))
	d._ended(a)
	_expect(got.size() == 1 and got[0][1] == "ended", "the director did not pass the end on")
	_expect(d.has_signal("call_answered"), "activities.gd has no call_answered")
	a.free()
	_chapters()
	_resumed_legs()
	_first_minutes()


## Build 21 first minutes: HUD presses (`ui_tap`, capped a button, a locked HELI press flagged,
## none after UI_TAP_S of play) and the hints going up and down (`hint`).
func _first_minutes() -> void:
	var s: PlayStats = PlayStats.new()
	root.add_child(s)
	s.setup(true, false, true, "log", {})
	var hud := HudScript.new()
	root.add_child(hud)
	var hints := Hints.new()
	s.watch({"hud": hud, "hints": hints})
	hud.map_pressed.emit()
	_expect(not _names(s).has("ui_tap"), "ui_tap before play began")
	s.begin()
	for i in PlayStats.UI_TAP_MAX + 2:
		hud.map_pressed.emit()
	hud.phone_pressed.emit()
	hud._vehicle_locked = true
	_expect(hud.refuse_locked(), "locked HELI did not refuse")
	var taps := s.tracked.filter(func(e: Dictionary) -> bool: return e.event == "ui_tap").map(
			func(e: Dictionary) -> Array: return [e.props.what, e.props.locked])
	_expect(taps.count(["map", false]) == PlayStats.UI_TAP_MAX and taps.has(["phone", false]) and taps.has(["heli", true]),
			"ui_tap rows %s" % [taps])
	s._play = PlayStats.UI_TAP_S
	hud.settings_pressed.emit()
	_expect(not _names(s).slice(-1).has("ui_tap") or s.tracked.back().props.what != "settings", "ui_tap after the first minutes")
	var f := {"context": Messages.FREE, "stalled": 2.0, "speed": 0.0}
	hints.current = "reverse"
	hints.changed.emit("reverse", "shown")
	hints.up_for = Hints.LIFE
	hints.tick(0.0, f, null)
	var rows := s.tracked.filter(func(e: Dictionary) -> bool: return e.event == "hint").map(
			func(e: Dictionary) -> String: return "%s:%s" % [e.props.id, e.props.how])
	s.play_now("start", {"id": "story_kino", "slot": "near", "place": {}})
	_expect(s.tracked.back().event == "play_now" and s.tracked.back().props.id == "story_kino" and s.tracked.back().props.slot == "near"
			and s.tracked.back().props.how == "start", "play_now row %s" % [s.tracked.back()])
	_expect(rows.slice(0, 2) == ["reverse:shown", "reverse:timeout"], "hint rows %s" % [rows])
	_expect(PlayStats.clean("ui_tap", {"what": "map", "locked": true, "t_play_s": 3, "x": 1}).get("props")
			== {"what": "map", "locked": true, "t_play_s": 3}, "ui_tap schema")
	s.pause()
	hud.free()
	s.free()


## chapter_start and chapter_done from a run of a chapter's questline (fake wallet with the save's facts).
func _chapters() -> void:
	var s: PlayStats = PlayStats.new()
	root.add_child(s)
	s.setup(true, false, true, "log", {})
	s.begin()
	var wallet := FakeWallet.new()
	s.wallet = wallet
	var a := Activity.new()
	a.tag = "trend job"
	a.run_story = "padel"
	s._on_run_started(a)
	var st := s.tracked.filter(func(e: Dictionary) -> bool: return e["event"] == "chapter_start")
	_expect(st.size() == 1 and int(st[0]["props"]["n"]) == 3 and not bool(st[0]["props"]["replay"]), "chapter_start: %s" % [st])
	wallet.intro["qdone_padel"] = 1  # what finish() writes before the director hears the end
	a.ended_story = "padel"
	a.ended_result = Activity.Result.GOLD
	s._on_run_ended(a, "done", 120.0)
	var dn := s.tracked.filter(func(e: Dictionary) -> bool: return e["event"] == "chapter_done")
	_expect(dn.size() == 1 and dn[0]["props"]["result"] == "gold" and int(dn[0]["props"]["order"]) == 0, "chapter_done: %s" % [dn])
	a.ended_result = Activity.Result.NONE
	s._on_run_ended(a, "done", 10.0)
	_expect(s.tracked.filter(func(e: Dictionary) -> bool: return e["event"] == "chapter_done").size() == 1, "a run with no result logged chapter_done")
	# leg_end: the drive between two activities (a short hop under 3 s is not a leg).
	s._leg_reset("trend job")
	s._leg_s = 95.0
	s._leg_m = 1800.0
	s._leg_fly = 20.0
	s._road_exposure("candidate", {})
	s._road_exposure("moving", {"dt":4.0, "eligible":true})
	s._raw_gap = 8.0
	s._road_exposure("shown", {})
	s._road_exposure("completed", {"kind":"street", "band":"short", "pb":true, "repeat":true})
	s._road_exposure("candidate", {})
	s._road_exposure("suppressed", {})
	s._road_exposure("moving", {"dt":6.0, "eligible":true})
	s._raw_gap = 7.0
	var b := Activity.new()
	b.tag = "next job"
	s._on_run_started(b)
	var lg := s.tracked.filter(func(e: Dictionary) -> bool: return e["event"] == "leg_end")
	_expect(lg.size() == 1 and lg[0]["props"]["from"] == "trend_job" and lg[0]["props"]["to"] == "next_job"
			and int(lg[0]["props"]["seconds"]) == 95 and absf(float(lg[0]["props"]["km"]) - 1.8) < 0.01
			and int(lg[0]["props"]["fly_s"]) == 20, "leg_end: %s" % [lg])
	var props: Dictionary = lg[0].props if not lg.is_empty() else {}
	_expect(props.get("eligible_s") == 10.0 and props.get("max_gap_s") == 6.0 and props.get("raw_max_gap_s") == 8.0,
			"exposure includes leading and trailing moving gaps")
	_expect(props.get("candidate_n") == 2 and props.get("shown_n") == 1 and props.get("completed_n") == 1
			and props.get("repeat_n") == 1 and props.get("suppressed_n") == 1, "leg exposure counters")
	s._road_exposure("completed", {"kind":"street", "band":"short"})
	_expect(_events(s, "street_result").size() == 1 and PlayStats.clean("street_result", {"kind":"Tamka", "band":"short"}).is_empty(),
			"closed legs stay closed and the result schema accepts only defined kinds and bands")
	s._on_run_started(b)
	_expect(s.tracked.filter(func(e: Dictionary) -> bool: return e["event"] == "leg_end").size() == 1, "a second start with no leg between logged leg_end")
	s._on_run_ended(b, "done", 5.0)
	s._leg_s = 1.0
	s._on_run_started(b)
	_expect(s.tracked.filter(func(e: Dictionary) -> bool: return e["event"] == "leg_end").size() == 1, "a 1 s hop logged leg_end")
	b.free()
	a.free()
	wallet.free()
	s.pause()
	s.queue_free()


func _garage_actions() -> void:
	var s := PlayStats.new()
	s.mode = PlayStats.Mode.LOG
	var w := Main.Wallet.new()
	w.persistent = false
	w.zl = 5000
	w.cars["tt"] = 1
	var hud := Main.Hud.new()
	root.add_child(hud)
	var garage := Main.Garage.new()
	garage.hud = hud
	garage.wallet = w
	s.watch({"garage": garage})
	garage.open_card("parts", "mine")
	var before := w.zl
	_expect(garage.choose_item("tt") == "switch" and w.zl == before, "MY CAR switches to the owned car for free")
	garage.close_card()
	garage.open_card("parts")
	_expect(garage.choose_item("nitro") == "buy" and w.zl < before, "the workshop sells an upgrade")
	garage.close_card()
	var events := _events(s, "garage")
	_expect(events.map(func(e: Dictionary) -> String: return e.action) == ["open", "switch", "visit", "upgrade"],
			"only the workshop open and paid purchase count as a visit and upgrade: %s" % [events])
	if events.size() == 4:
		_expect(events[0].mode == "mine" and events[1].mode == "mine" and events[1].id == "tt" and events[1].price == 0
				and events[2].mode == "garage" and events[3].mode == "garage" and events[3].price == before - w.zl,
				"garage stats carry the mode, chosen item and actual price: %s" % [events])
	garage.open_card("style", "mine")
	garage.choose_item("dashboard_boar")
	garage.choose_item("dashboard_boar")
	garage.close_card()
	var toy := _events(s, "garage").filter(func(e: Dictionary) -> bool: return e.get("id") == "dashboard_boar")
	_expect(toy.size() == 2 and toy[0].action == "switch" and toy[1].action == "take_off"
			and toy[0].price == 0 and toy[1].price == 0 and toy[0].mode == "mine", "one free dashboard event per accepted change")
	s.free()
	garage.free()
	hud.free()
	w.free()


func _resumed_legs() -> void:
	var s := PlayStats.new()
	root.add_child(s)
	s.setup(true, false, true, "log", {})
	s.begin()
	var a := Activity.new()
	a.tag = "rescue"
	for before: int in [2, 12]:
		s.tracked.clear()
		for second in before:
			s._process(1.0)
		s._road_exposure("moving", {"dt":3.0, "eligible":true})
		s.pause()
		s._road_exposure("candidate", {})
		s.pause()
		_expect(_names(s).count("leg_end") == (1 if before >= 10 else 0),
				"a %d s free drive only logs left when it reaches 10 s" % before)
		s.resume()
		_expect(s._exposure.eligible_s == 0.0 and s._exposure.candidate_n == 0, "a resumed leg resets its exposure counters")
		var old_mode := s.mode
		s.mode = PlayStats.Mode.OFF
		s._road_exposure("moving", {"dt":3.0, "eligible":true})
		s.mode = old_mode
		_expect(s._exposure.eligible_s == 0.0, "disabled stats ignore road exposure")
		for second in 30:
			s._process(1.0)
		s._on_run_started(a)
		var legs := s.tracked.filter(func(e: Dictionary) -> bool: return e["event"] == "leg_end")
		var resumed := legs.filter(func(e: Dictionary) -> bool: return e["props"]["from"] == "resume")
		_expect(resumed.size() == 1 and resumed[0]["props"]["how"] == "started"
				and resumed[0]["props"]["to"] == a.tag and int(resumed[0]["props"]["seconds"]) == 30,
				"30 s of driving after a %d s pre-pause leg: %s" % [before, legs])
		# A run already under way at pause cannot open a free-drive leg during the run.
		s.pause()
		s.resume()
		for second in 12:
			s._process(1.0)
		s.pause()
		_expect(_names(s).count("leg_end") == legs.size(), "a mid-run resume logged a free leg")
		s.resume()
		_expect(not s._leg_open, "a second mid-run resume opened a free leg")
		s._on_run_ended(a, "done", 30.0)
	s.pause()
	a.free()
	s.free()


class FakeWallet extends Node:
	var intro := {}
	var jobs := {}


## Quality audit 2026-12-04: nothing leaves the phone that docs/STATS.md and the privacy text don't
## name. Every white-listed event has a row in STATS.md that names each of its properties, every
## super property is named there, and the device facts are named in docs/privacy.md (and so on the
## site's /privacy/, which tools/site_build.py makes from it).
const PRIVACY_WORDS := {"gpu": "graphics chip", "ram_gb": "memory size", "device_model": "model", "os_version": "system version"}


func _documented() -> void:
	var docs := ProjectSettings.globalize_path("res://").path_join("../docs")
	var stats := FileAccess.get_file_as_string(docs.path_join("STATS.md"))
	var privacy := FileAccess.get_file_as_string(docs.path_join("privacy.md"))
	if stats.is_empty() or privacy.is_empty():
		_expect(false, "docs/STATS.md or docs/privacy.md not readable from %s" % docs)
		return
	var rows: PackedStringArray = []
	for line in stats.split("\n"):
		if line.begins_with("| `") or line.begins_with("| (every"):
			rows.append(line)
	for event: String in PlayStats.EVENTS:
		var row := ""
		for r in rows:
			if r.split("|")[1].contains("`%s`" % event):
				row = r
		if row == "":
			_expect(false, "docs/STATS.md has no row for the event %s" % event)
			continue
		var fields: Dictionary = PlayStats.EVENTS[event].duplicate()
		if event in PlayStats.DRIVE_ROWS:
			fields.merge(PlayStats.DRIVE)
		for prop: String in fields:
			_expect(row.contains(prop), "docs/STATS.md's %s row doesn't name %s" % [event, prop])
	for prop: String in PlayStats.CLOCK:
		_expect(stats.contains("`%s`" % prop), "undocumented clock field " + prop)
	var s: PlayStats = PlayStats.new()
	s.setup(true, false, true, "log", {"lang": "pl", "quality_tier": "low", "controls": "pads", "test_device": false})
	for k: String in s._supers:
		_expect(stats.contains("`%s`" % k), "docs/STATS.md doesn't name the super property %s" % k)
		if PRIVACY_WORDS.has(k):
			_expect(privacy.contains(PRIVACY_WORDS[k]), "docs/privacy.md doesn't say it sends the %s (%s)" % [PRIVACY_WORDS[k], k])
	s.free()


class FakeCar extends Node3D:
	signal bumped(collider: Object, speed: float)
	signal towed


class FakeWheel extends RefCounted:
	signal first_drive_input
	var scheme := 1
	var arrows_layout := false
	var pad_mode := false
	var touch_off := false
	var await_drive_input := false

	func call_showing() -> bool:
		return false


## How the stretch was driven, on session_end (F 2026-12-22): a scrape is one crash, a light knock none,
## a tow is no turn, the first real turn is kept once a launch, and a killed session says it all too.
func _driving() -> void:
	var s := PlayStats.new()
	s.state_path = ""
	s.setup(true, false, true, "log", {})
	var car := FakeCar.new()
	root.add_child(car)
	var wheel := FakeWheel.new()
	s.watch({"car": car, "hud": wheel})
	s.begin()
	car.bumped.emit(null, PlayStats.CRASH_MS - 1.0)
	for i in 5:
		s._play = i * 0.5
		car.bumped.emit(null, PlayStats.CRASH_MS + 3.0)
	s._play = 20.0
	car.bumped.emit(null, PlayStats.CRASH_MS)
	car.towed.emit()
	for i in 8:  # straight on, then a tow that turns the car round
		s._play += 1.0
		car.position.z -= 8.0
		s._second()
	car.position.x += 300.0
	car.rotation.y = PI * 0.5
	for i in 8:
		s._play += 1.0
		s._second()
	_expect(s._first_turn_s == -1, "a tow or a car standing still is not the first turn (%d)" % s._first_turn_s)
	for i in 6:
		s._play += 1.0
		car.rotation.y += deg_to_rad(20.0)
		car.position.x += 5.0
		s._second()
	var turned: int = s._first_turn_s
	_expect(turned > 35 and turned <= int(s._play), "the first turn's second: %d" % turned)
	wheel.arrows_layout = true
	s._write_checkpoint()
	var t := PlayStats.new()
	t.state_path = ""
	t.setup(true, false, true, "log", {})
	t.begin()
	s.pause()
	for e: Dictionary in [_events(t, "session_end").front(), _events(s, "session_end").front()]:
		var p: Dictionary = e.get("props", e)
		_expect(p.get("crashes") == 2 and p.get("tows") == 1 and p.get("steer") == "arrows" and p.get("first_turn_s") == turned
				and p.has("handling"), "session_end's driving: %s" % p)
	s.resume()
	s.pause()
	var again: Dictionary = _events(s, "session_end").back()
	again = again.get("props", again)
	_expect(again.get("crashes") == 0 and again.get("tows") == 0 and again.get("first_turn_s") == turned,
			"a new stretch counts its own crashes and keeps the launch's first turn: %s" % again)
	t.pause()
	s.free()
	t.free()
	car.free()


## The zoom players really drive at, on session_end (F 2026-12-23): only seconds the car moves, by the step in
## use; a wish for closer at the closest step is told from the end of a pinch; a new stretch counts afresh.
func _zoom() -> void:
	var fields: Array = PlayStats.EVENTS["session_end"].keys().filter(func(k: String) -> bool: return k.begins_with("zoom_") and k.ends_with("_s"))
	_expect(fields == PlayStats.FollowCamera.VIEWS.map(func(v: float) -> String: return "zoom_%d_s" % int(v)),
			"session_end's zoom fields are not the camera's steps: %s" % [fields])
	var s := PlayStats.new()
	s.state_path = ""
	s.setup(true, false, true, "log", {})
	var car := FakeCar.new()
	root.add_child(car)
	var fcam := PlayStats.FollowCamera.new()
	var choice := FakeZoom.new()
	var picture := ["classic", "player", false]
	s.watch({"car": car, "fcam": fcam, "settings": choice, "camera_now": func() -> Array: return picture})
	s.begin()
	var drive := func(seconds: int, metres: float) -> void:
		for i in seconds:
			s._play += 1.0
			car.position.z -= metres
			s._second()
	drive.call(5, 8.0)  # the first sample has no distance yet
	drive.call(3, 0.0)  # standing still
	while choice.view > PlayStats.FollowCamera.VIEWS[0]:
		choice.view = fcam.ask_zoom(choice.view, -1)
	fcam.ask_zoom(choice.view, -1)  # the same pinch runs on
	s._play += 5.0
	fcam.ask_zoom(choice.view, -1)
	drive.call(7, 8.0)
	choice.camera_view = PlayStats.FollowCamera.VIEW_HIGH
	picture[0] = "high"
	drive.call(2, 8.0)
	fcam.ask_zoom(choice.view, 1)  # an overhead input has no analytics in a lens
	picture[0] = "cabin"
	drive.call(3, 8.0)
	drive.call(1, 0.0)
	picture[0] = "classic"
	picture[1] = "race"  # a race's Above choice is borrowed too
	drive.call(4, 8.0)
	for i in 4:
		s._on_setting("angle", i)  # panel echo is ignored
		s.choose_view(PlayStats.FollowCamera.camera_choice(i), "settings" if i == 0 else "hud")
	s.choose_view(PlayStats.FollowCamera.VIEW_HIGH, "race")
	var angles := _events(s, "setting")
	_expect(angles.size() == 4 and angles[0].source == "settings" and angles[1].source == "hud"
			and angles[0].view_s > 0 and angles[1].view_s == 0, "only intentional selections, with voluntary elapsed time")
	_expect(angles.map(func(e: Dictionary) -> Variant: return e.get("value")) == ["0", "1", "2", "3"]
			and angles.map(func(e: Dictionary) -> Variant: return e.get("camera")) == ["classic", "rising", "high", "cabin"],
			"Camera choice event values and slugs: %s" % [angles])
	s._write_checkpoint()
	var recovered := PlayStats.new()
	recovered.state_path = ""
	recovered.setup(true, false, true, "log", {})
	recovered.begin()
	var lost: Dictionary = _events(recovered, "session_end").front()
	recovered.pause()
	recovered.free()
	s.pause()
	var p: Dictionary = _events(s, "session_end").front()
	p = p.get("props", p)
	var steps := PlayStats.FollowCamera.VIEWS.find(PlayStats.FollowCamera.START_VIEW)
	_expect(p.get("zoom_28_s") == 4 and p.get("zoom_15_s") == 7 and p.get("zoom_20_s") == 0, "the seconds by zoom: %s" % p)
	_expect(p.get("zoom_moves") == steps and p.get("zoom_wants") == 1, "the changes and the wishes for closer: %s" % p)
	for e: Dictionary in [lost, p]:
		_expect(e.get("camera_high_s") == 2 and e.get("camera_cabin_s") == 3 and e.get("camera_borrowed_s") == 4,
				"effective camera seconds survive session end and recovery: %s" % e)
	s.resume()
	s.pause()
	var again: Dictionary = _events(s, "session_end").back()
	again = again.get("props", again)
	_expect(again.get("zoom_15_s") == 0 and again.get("zoom_moves") == 0 and again.get("zoom_wants") == 0
			and again.get("camera_high_s") == 0 and again.get("camera_cabin_s") == 0 and again.get("camera_borrowed_s") == 0,
			"a new stretch kept the last one's camera or zoom: %s" % again)
	s.free()
	car.free()


## The settings the zoom is counted from.
class FakeZoom extends "res://scripts/settings.gd":
	func save() -> void:
		pass


## Run the real toggle in a debug check with a release eligibility check and an offline SDK stand-in.
func _enable_while_playing() -> void:
	var source := FileAccess.get_file_as_string("res://scripts/play_stats.gd")
	var toggle := source.get_slice("func set_enabled(", 1).get_slice("\n\n", 0)
	toggle = toggle.replace("OS.is_debug_build()", "false")
	var release_toggle := GDScript.new()
	release_toggle.source_code = 'extends "res://scripts/play_stats.gd"\nfunc set_enabled(' + toggle \
			+ "\nfunc _start_sdk(_explicit_opt_in := false) -> void:\n\tpass\n"
	if release_toggle.reload() != OK:
		_expect(false, "A25 the release stats toggle fixture did not compile")
		return
	var s: PlayStats = release_toggle.new()
	root.add_child(s)
	s.state_path = ""
	s.quality_now = func() -> String: return "High"
	s._key = {"api_key": "phc_check"}
	s._setting_on = false
	s.watch({"boot_ms": 1})
	s._on_prompt_ready(2, true)
	var guide := Opening.new()
	s._first10 = guide
	s.begin()
	guide.path = "none"
	_expect(s.tracked.is_empty(), "A25 stats OFF emitted a session event")
	s.set_enabled(true)
	s._on_drive_input()
	_expect(_names(s) == ["session_start"], "mid-drive opt-in replayed pre-consent milestones")
	_expect(s._supers.get("opening") == "first_win", "mid-drive opt-in lost the launch opening")
	for second in 120:
		s._process(1.0)
	s.pause()
	var ends := s.tracked.filter(func(e: Dictionary) -> bool: return e["event"] == "session_end")
	_expect(_names(s).count("session_start") == 1 and _names(s).has("fps_sample")
			and ends.size() == 1 and float(ends[0]["props"]["minutes_played"]) == 2.0,
			"A25 opting in after entering the city emits no session start or summary (%s)" % [_names(s)])
	s.resume()
	_expect(FileAccess.file_exists(PlayStats.CHECKPOINT_PATH), "the next stretch has a checkpoint")
	s.set_enabled(false)
	s.tracked.clear()
	s.set_enabled(true)
	var restarted := _events(s, "session_start")
	_expect(restarted.size() == 1 and not restarted[0].crashed_before and _events(s, "session_end").is_empty(),
			"opting back in never reports the discarded stretch as a crash")
	s.pause()
	s.free()


## Kill a resumed stretch, then recover it in a new process with the same analytics file.
func _launch_state() -> void:
	var path := "user://check_stats_launch.json"
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify({"job_start": true}))
	f.close()
	var s := PlayStats.new()
	s.state_path = path
	s.watch({"boot_ms": 1})
	s._on_drive_input()
	_expect(s.tracked.is_empty() and not s._state().has("launch"), "before setup a launch was counted")
	_expect(s._before_send({"event": "Application Opened"}) == null, "SDK lifecycle event before setup")
	s.setup(true, false, true, "log", {})
	var car := Node3D.new()
	root.add_child(car)
	s.watch({"boot_ms": 1, "car": car, "pinned": func() -> bool: return true})
	s._on_prompt_ready(9, true)
	_expect(s.tracked.size() == 2 and s.tracked[1].props.cap_hit and s.tracked[1].props.launch == 1,
			"the capped prompt and launch number must arrive even without dismissal")
	_expect(not s._first_time("job_start") and s._first_time("job_done"), "counter overwrote first-job marks")
	s.begin(false, true)
	s._second()
	car.position.x += 4
	s._second()
	car.position.x += 4
	s.opening_ended()
	s._second()
	_expect(s._launch.first_move_ms == -1, "pre-control movement attributed to the driver")
	s.pause()
	s.resume()
	s._second()
	car.position.x += 3
	s._second()
	car.position.x += 200
	s._second()
	s._write_checkpoint()
	var saved: Dictionary = _checkpoint().get("context", {})
	_expect(saved.get("launch") == 1 and saved.get("stretch") == 2 and saved.get("pin") == true
			and saved.get("moving_s") == 1 and saved.get("first_move_ms", -1) >= 0,
			"checkpoint clock, pin and movement: %s" % saved)
	s.free()
	car.free()
	var t := PlayStats.new()
	t.state_path = path
	t.setup(true, false, true, "log", {})
	t.watch({"boot_ms": 1})
	t.begin()
	var lost := t.tracked.filter(func(e: Dictionary) -> bool: return e.event == "session_end")
	_expect(lost.size() == 1 and lost[0].props.launch == 1 and lost[0].props.stretch == 2
			and lost[0].props.moving_s == 1 and lost[0].props.pin, "lost end attributed to the recovering launch")
	t.pause()
	var fresh := t.tracked.filter(func(e: Dictionary) -> bool: return e.props.get("how") != "lost")
	_expect(fresh.all(func(e: Dictionary) -> bool: return e.props.launch == 2) and t._state().get("job_done") == true,
			"counter did not advance once or lost a first-job mark")
	var reload := PlayStats.new(t._launch)
	reload.state_path = path
	reload.setup(true, false, true, "log", {})
	reload.watch({"boot_ms": 1})
	reload.begin(false, true)
	reload.opening_ended()
	_expect(_names(reload) == ["session_start"] and reload._state().launch == 2, "scene reload duplicated the launch")
	reload.pause()
	reload.resume()
	reload.set_enabled(false)
	_expect(reload._before_send({"event": "Application Backgrounded"}) == null, "SDK lifecycle event after opt-out")
	_expect(not FileAccess.file_exists(PlayStats.CHECKPOINT_PATH), "opt-out left a recoverable session")
	var n := reload.tracked.size()
	reload._on_drive_input()
	reload._on_prompt_ready(5, false)
	reload.opening_ended()
	_expect(reload.tracked.size() == n, "pending input or stage recorded after opt-out")
	reload.free()
	t.free()


## Real main.gd handoff with no city. Suppress only the delayed broadcast (it needs the world).
class LaunchGame extends Main:
	func _radio_greeting() -> void:
		pass


func _drive_key(key: Key) -> InputEventKey:
	var press := InputEventKey.new()
	press.physical_keycode = key
	press.pressed = true
	return press


func _handoff(path: String) -> void:
	var m := LaunchGame.new()
	var world := Node3D.new()
	root.add_child(world)
	m._pause = LaunchGame.PauseReasons.new(self)
	m.tod = LaunchGame.TimeOfDay.new()
	m.tod.mode = LaunchGame.TimeOfDay.NIGHT
	m.wallet = LaunchGame.Wallet.new()
	m.wallet.persistent = false
	m.wallet.zl = 1 if path == "none" else 0
	m.radio = LaunchGame.Radio.new()
	m.dialogue = LaunchGame.Dialogue.new()
	m.first10 = LaunchGame.First10.new()
	m.first10.opening = path != "none"
	# The command line decides the flyover (dev_flags.gd owns every flag): a normal launch flies in,
	# --notitle is a test run without it.
	m.flags.m = m
	m.flags.parse_with(PackedStringArray(["--stats=log"] + ([] if m.first10.opening else ["--notitle"])))
	_expect(m.flags.cinematic_flyin == m.first10.opening, path + ": the command line set the flyover")
	m.view = SubViewportContainer.new()
	for node: Node in [m.tod, m.wallet, m.radio, m.dialogue, m.first10, m.view]:
		m.add_child(node)
	m.hud = LaunchGame.Hud.new()
	m.hud.scheme = LaunchGame.Hud.CLASSIC
	m.title = LaunchGame.Title.new()
	m.car = LaunchGame.Car.new()
	m.cam = Camera3D.new()
	m.moments = LaunchGame.CameraShots.new()
	var title := m.title
	for node: Node in [m.hud, title, m.car, m.cam, m.moments]:
		world.add_child(node)
	m.moments.setup(m.cam, world)
	LaunchGame._stats_launch = PlayStats.Launch.new()
	LaunchGame.Boot.title_ms = Time.get_ticks_msec()
	m._build_play_stats()
	var s := m.play_stats
	title.dismissed.connect(m._on_title_dismissed)
	m._title_wait_t = Time.get_ticks_msec()
	m._title_frame()
	m.hud._input(_drive_key(KEY_W))
	_expect(_names(s) == ["launch_stage", "launch_stage"], path + ": no input or session while waiting on title")
	title.dismiss()
	title.dismiss()
	if path != "none":
		s._process(1.0)
		m.hud._input(_drive_key(KEY_A))
		_expect(m._opening_on and not m.first10._running and not _names(s).has("control_ready")
				and not _names(s).has("first_input") and s._foreground_ms() == 0, path + ": flyover is not control")
		if path == "skip":
			s.pause()
			s.resume()
			_expect(not _names(s).has("control_ready"), "background during opening granted control")
		# The film of who the player is, then the shot of the car: a tap on the film ends both.
		var film: PixelScene = m.get_children().filter(func(n: Node) -> bool: return n is PixelScene)[0]
		film._age = PixelScene.GRACE
		if path == "skip":
			film.skip()
		else:
			film._end()
		_expect(s.tracked.back().event == "film"
				and s.tracked.back().props.how == ("skipped" if path == "skip" else "done"), path + ": film row %s" % [s.tracked.back()])
		for frame in 3:
			m.moments.frame(Transform3D.IDENTITY, 80.0, 0.1)
		_expect(m.moments.playing() == (path == "full"), path + ": the shot of the car after the film")
		if path == "full":
			m.moments.skip()
			_expect(not _names(s).has("control_ready"), "skip tap granted control before the way home")
		m.moments.frame(Transform3D.IDENTITY, 80.0, LaunchGame.CameraShots.OPEN_TIME)
	var stages := s.tracked.filter(func(e: Dictionary) -> bool: return e.event == "launch_stage")
	var expected := ["boot_ready", "title_ready", "title_dismissed"]
	if path != "none":
		expected.append("opening_ended")
	_expect(stages.map(func(e: Dictionary) -> String: return e.props.stage) == expected, path + ": ordered stages %s" % [stages])
	var last := LaunchGame.Boot.title_ms
	for row: Dictionary in stages:
		_expect(row.props.ms >= last and row.props.ms <= Time.get_ticks_msec() and not row.props.cap_hit,
				path + ": bad process timestamp or cap " + str(row))
		last = row.props.ms
	var ready := s.tracked.filter(func(e: Dictionary) -> bool: return e.event == "control_ready")
	_expect(m.first10._running and ready.size() == 1 and ready[0].props.fresh_save == (path != "none")
			and _names(s).rfind("launch_stage") < _names(s).find("control_ready"), path + ": control and guide handoff")
	s.opening_ended()  # duplicate or unrelated camera notification
	_expect(_names(s).count("launch_stage") == expected.size(), path + ": duplicate camera end recorded")
	s.pause()
	var frozen := s._foreground_ms()
	OS.delay_msec(3)
	m.hud._input(_drive_key(KEY_W))
	_expect(s._foreground_ms() == frozen, "time spent in background counted")
	s.resume()
	m.hud._input(_drive_key(KEY_M))
	var pad := InputEventJoypadMotion.new()
	pad.axis = JOY_AXIS_LEFT_X
	pad.axis_value = 0.01
	m.hud._input(pad)
	_expect(not _names(s).has("first_input"), path + ": menu, stick noise or background input counted")
	OS.delay_msec(3)
	if path == "full":
		var touch := InputEventScreenTouch.new()
		touch.pressed = true
		touch.position = m.hud._gas_centre()
		m.hud._input(touch)
	elif path == "skip":
		pad.axis_value = 0.9
		m.hud._input(pad)
	else:
		m.hud._input(_drive_key(KEY_W))
	_expect(_names(s).back() == "first_input" and s.tracked.back().props.ms >= frozen + 3, path + ": first drive input")
	_expect(s.tracked.back().props.get("kind") == {"full": "touch", "skip": "pad"}.get(path, "key"),
			path + ": first input kind %s" % [s.tracked.back().props])
	m.hud._input(_drive_key(KEY_D))
	s.pause()
	s.resume()
	m.hud._input(_drive_key(KEY_W))
	_expect(_names(s).count("first_input") == 1 and _names(s).count("control_ready") == 1, path + ": duplicate input/control")
	s.pause()
	m.free()
	world.free()


class FakeHeli:
	extends Node3D
	signal landed
	var above_ground := 0.0


## Hunt B-28 / A4: takeoff, a landing with where and how long, and a flight that ended another way.
func _heli() -> void:
	var s: PlayStats = PlayStats.new()
	root.add_child(s)
	s.setup(true, false, true, "log", {})
	var heli := FakeHeli.new()
	root.add_child(heli)
	var flying := [false]
	s.watch({"heli": heli, "is_flying": func() -> bool: return flying[0]})
	s.begin()
	s._play = 100.0
	s._second()
	flying[0] = true
	s._second()
	s._play = 160.0
	heli.above_ground = 25.0
	heli.landed.emit()
	flying[0] = false
	s._second()
	flying[0] = true
	s._play = 200.0
	s._second()
	s._play = 230.0
	flying[0] = false
	s._second()
	var ups := s.tracked.filter(func(e: Dictionary) -> bool: return e["event"] == "heli_takeoff")
	var lands := s.tracked.filter(func(e: Dictionary) -> bool: return e["event"] == "heli_landed")
	var ends := s.tracked.filter(func(e: Dictionary) -> bool: return e["event"] == "heli_end")
	_expect(ups.size() == 2, "two takeoffs: %d" % ups.size())
	_expect(lands.size() == 1 and lands[0]["props"].get("spot") == "roof" and int(lands[0]["props"].get("seconds", -1)) == 60,
			"the landing: on a roof after 60 s (%s)" % [lands])
	_expect(ends.size() == 1 and ends[0]["props"].get("how") == "no_landing" and int(ends[0]["props"].get("seconds", -1)) == 30,
			"a flight that ended without a landing is heli_end, 30 s (%s)" % [ends])
	s.pause()  # ends in order: no checkpoint left for the next run to read as a lost session
	s.free()
	heli.free()


## Plan row 10: the launch's opening goes on every event (`opening`), read from the guide at the
## title's tap; a resume keeps it.
class Opening extends RefCounted:
	var path := "first_win"

	func opening_path() -> String:
		return path


func _opening() -> void:
	var s: PlayStats = PlayStats.new()
	root.add_child(s)
	s.setup(true, false, true, "log", {"platform": "Linux"})
	var g := Opening.new()
	s._first10 = g
	s.begin()
	_expect(s._supers.get("opening") == "first_win", "opening at a fresh launch: %s" % s._supers.get("opening"))
	g.path = "none"
	s.pause()
	s.begin(true)
	_expect(s._supers.get("opening") == "first_win", "a resume keeps the launch's opening: %s" % s._supers.get("opening"))
	s.pause()
	s.free()


## Android safety (2026-12-22): a launch that ends while it loads is told at the next one.
func _launches_lost() -> void:
	var real := LaunchMark.path
	LaunchMark.path = "user://check_stats_launch.json"
	var file := ProjectSettings.globalize_path(LaunchMark.path)
	DirAccess.remove_absolute(file)
	# A whole launch: begun, loaded, played. Nothing is left.
	LaunchMark.begin(true)
	LaunchMark.stage("scripts")
	_expect(FileAccess.file_exists(LaunchMark.path), "launch mark: nothing on the disk while loading")
	LaunchMark.stage("ready")
	LaunchMark.done()
	_expect(not FileAccess.file_exists(LaunchMark.path), "launch mark: left behind by a launch that got to the game")
	# One dies on screen in build3, the next is swiped away from the title, and one comes back from the background first.
	LaunchMark.begin(true)
	LaunchMark.stage("build3")
	LaunchMark.begin(true)
	LaunchMark.stage("ready")
	LaunchMark.away(true)
	LaunchMark.begin(true)
	LaunchMark.away(true)
	LaunchMark.away(false)
	LaunchMark.stage("files")
	LaunchMark.begin(true)
	var got := LaunchMark.owed.map(func(d: Dictionary) -> Array: return [d["stage"], d["how"]])
	_expect(got == [["build3", "lost"], ["ready", "left"], ["files", "lost"]], "launch mark: owed %s" % [got])
	var s: PlayStats = PlayStats.new()
	root.add_child(s)
	s.setup(true, false, true, "log", {})
	s.watch({})
	var told := s.tracked.filter(func(e: Dictionary) -> bool: return e["event"] == "launch_lost")
	_expect(told.size() == 3 and told[1]["props"].get("how") == "left" and told[0]["props"].get("stage") == "build3" and not told[2]["props"].has("exit"),
			"launch_lost: %s" % [told])
	_expect(LaunchMark.owed.is_empty() and FileAccess.file_exists(LaunchMark.path), "launch mark: sent twice, or this launch's own mark gone")
	s.free()
	# NEW GAME builds the city again after `done`: that load is marked too. Then the statistics go off.
	LaunchMark.done()
	LaunchMark.stage("build1")
	_expect(FileAccess.file_exists(LaunchMark.path), "launch mark: a new game's load is not marked")
	LaunchMark.stop()
	LaunchMark.stage("build2")
	_expect(not FileAccess.file_exists(LaunchMark.path), "launch mark: kept with the statistics off")
	# Many losses keep the newest; a cut or foreign file is nothing; --nosave writes nothing.
	for n in LaunchMark.OWED_MAX + 3:
		LaunchMark.begin(true)
	_expect(LaunchMark.owed.size() == LaunchMark.OWED_MAX, "launch mark: %d kept" % LaunchMark.owed.size())
	for text: String in ["{\"now\": {\"sta", "[1]", "{\"now\": 4, \"owed\": \"x\"}", "{\"now\": {\"stage\": [], \"seconds\": \"x\"}, \"owed\": [3]}"]:
		var f := FileAccess.open(LaunchMark.path, FileAccess.WRITE)
		f.store_string(text)
		f.close()
		LaunchMark.begin(true)
		_expect(LaunchMark.owed.size() <= 1, "launch mark: %s read as %s" % [text, LaunchMark.owed])
	LaunchMark.stop()
	LaunchMark.begin(false)
	LaunchMark.stage("scripts")
	LaunchMark.away(true)
	LaunchMark.done()
	_expect(not FileAccess.file_exists(LaunchMark.path), "launch mark: written with --nosave")
	DirAccess.remove_absolute(file)
	LaunchMark.path = real
	# Android's reason, from a stand-in: named, never an older process's, never made up.
	for row: Array in [[4, 100, 100, "crash"], [6, 105, 100, "anr"], [10, 99, 100, ""], [77, 100, 0, "other"], [-1, 0, 0, ""]]:
		var manager := FakeManager.new()
		manager.list.reason = row[0]
		manager.list.at = row[1]
		_expect(ExitReason.read(manager, "a.b", row[2]) == row[3], "exit reason %s: %s" % [row, ExitReason.read(manager, "a.b", row[2])])
	_expect(ExitReason.read(null, "a.b", 0) == "" and ExitReason.last() == "", "an exit reason without Android")


## Stands in for Android's ActivityManager, its list and the list's one entry.
class FakeManager extends RefCounted:
	var list := FakeExits.new()

	func getHistoricalProcessExitReasons(_package: String, _pid: int, _most: int) -> Object:
		return list


class FakeExits extends RefCounted:
	var reason := 0
	var at := 0

	func toArray() -> Array:
		return [] if reason < 0 else [FakeExit.new(reason, at)]


class FakeExit extends RefCounted:
	var reason: int
	var at: int

	func _init(r: int, seconds: int) -> void:
		reason = r
		at = seconds

	func getTimestamp() -> int:
		return at * 1000

	func getReason() -> int:
		return reason
