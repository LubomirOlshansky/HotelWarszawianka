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
## - three calm sessions take a step back, as before.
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
## Prints `check_quality_keep: OK` and exits 0, else the problems and exits 1. No map, ~1 s.

const QualityKeep := preload("res://scripts/quality_keep.gd")
const Settings := preload("res://scripts/settings.gd")
const Tiers := preload("res://scripts/tiers.gd")
const Main := preload("res://scripts/main.gd")
const Thermal := preload("res://scripts/thermal.gd")

const PATH := "user://check_quality_keep.cfg"

var problems: PackedStringArray = []


## The parts of main.gd that quality_keep.gd reads and calls.
class FakeMain:
	extends RefCounted
	var settings: Object
	var quality := Tiers.MEDIUM
	var quality_choice := Tiers.AUTO
	var auto_quality := Tiers.MEDIUM
	var governor := {"late_share": 0.0, "held": false, "gpu": 2, "cpu": 2}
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
		applied += 1


## Main's real viewport and New Game handlers, with no city to load.
class TestGame extends Main:
	func _ready() -> void:
		set_process(false)
		_pause = PauseReasons.new(get_tree())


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
	var keep: RefCounted = QualityKeep.new()
	m.auto_quality = keep.auto_level(m, base)
	m.quality_choice = choice
	m.quality = m.auto_quality if choice == Tiers.AUTO else choice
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
	main.flags.m = main
	main.flags.parse_with(PackedStringArray(["--governor=on"]))
	main.quality_choice = Tiers.AUTO
	main.quality = main._keep.auto_level(main, Tiers.MEDIUM)
	main.add_child(main.view)
	main.view.add_child(main.sv)
	main.sv.add_child(main.cam)
	root.add_child(main)
	await process_frame
	main._govern()
	var sampled: float = main._keep._auto_s
	var live_sampled: float = main._keep._sec_t
	var refreshes: int = main.governor._n
	_expect(sampled > 0.0 and live_sampled > 0.0, "S3-61 a drawn city supplies Auto's samples")
	main.set_city_drawn(false)
	main._govern()
	_expect(main.governor.held and main.governor._n == refreshes and main._keep._auto_s == sampled
			and main._keep._sec_t == live_sampled, "S3-61 an undrawn city supplies no governor or Auto samples")
	main.set_city_drawn(true)
	main._govern()
	_expect(not main.governor.held and main._keep._auto_s > sampled, "S3-61 drawing the city resumes sampling")
	main.free()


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
	_play(c, cold[1], 200.0, 0.5)
	_expect(int(c.settings.auto_calm) == 0 and int(c.settings.auto_drop) == 1,
			"resets the calm count, no deeper than Low (calm %d, drop %d)" % [c.settings.auto_calm, c.settings.auto_drop])

	print("calm sessions:")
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
	_live_steps()
	_verdict_samples()
	_choice_changes()
	_live_steps_kept()
	_auto_edges()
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
	_live(r[0], r[1], 120.0, 12.0)
	_expect((r[0] as FakeMain).quality == Tiers.MEDIUM, "a held governor (bench, probe) holds the live steps")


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
	_live(m, keep, 20.0, 12.0, 0.83)
	_expect(m.quality == Tiers.MEDIUM and keep._live_fps.is_empty() and keep._auto_s < QualityKeep.LIVE_SETTLE,
			"S4-18 choosing Auto again gets a fresh settle period and tally")


func LIVE_SETTLE() -> float:
	return QualityKeep.LIVE_SETTLE
