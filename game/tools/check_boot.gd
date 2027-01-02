extends SceneTree
## The boot scene (tech-debt TD-15, boot.gd), with a stand-in for the game's scene (an empty
## scene saved to a scratch file) and scratch files for the settings and the session log:
## - which launch is a player's: no flag at all, or --boot among them;
## - a player's launch: the title is in the tree, under the root, within two frames, in the
##   settings' language, with its bar's first share; the trap is running and has opened the
##   session file; a language picked on the title while the scripts load is saved; when the
##   scene has loaded it takes the boot scene's place as the current scene in one step, the boot
##   scene is gone, and the title is still on screen for main.gd to take (once);
## - a run with flags: no title, the scene at once (it is the current scene one frame on), the
##   trap running in memory only (--nosave), nothing written;
## - a release build (testers' builds): no trap at all, no session file, the scene as before;
## - the scripts the first frame waits for: boot.gd, what it preloads and what those preload
##   are exactly BOOT_SCRIPTS (a preload added to any of them would bring its whole tree in
##   before the title shows); the sound engine is not among them, the title loads it when it goes;
## - a frame spent waiting for a thread under the title (`Boot.wait_frame`): with no display it
##   takes HEADLESS_WAIT_MS, and main.gd's two waits there (the map's big files, the start's
##   sectors) call it, so a headless run counts those waits in frames as a screen would (without
##   it `boot-run` spent its 8000 frames before the map's files were in).
## - the loading bar (build 20 T5, B20-2: it sat at 0-3 % and at 60-65 %, then snapped): the title
##   starts in its "scripts" phase; each phase's span is its share of the kept times; along a phase
##   the clock moves it at the last launch's speed and slows near the end, never reaching it; with
##   phases at their kept times no step at a phase change is over 3 % of the bar, and with every
##   phase 0.5x to 2x its kept time the bar moves at least 0.2 % every second; the times are kept half and half; a --nosave title keeps
##   none; main.gd follows the sectors' count from 0 (hunt B-02) and names a phase for every step.
## Not here: a scene that fails to load (the engine's own error lines would fail this step).
## Deletes its scratch files.
##   godot --headless --path game --script res://tools/check_boot.gd

const Boot := preload("res://scripts/boot.gd")
const Lang := preload("res://scripts/lang.gd")
const Settings := preload("res://scripts/settings.gd")
const STUB := "user://check_boot_stub.tscn"
const SETTINGS := "user://check_boot_settings.cfg"
const SESSION := "user://check_boot_session.log"
const SESSION_PREV := "user://check_boot_session.prev.log"
const SFX := "res://scripts/sfx.gd"
const Title := preload("res://scripts/title.gd")
const PLAN := "user://check_boot_load_bar_settings.cfg"
## Every script loaded before the first frame (22 ms together in a release build, 2026-11-12).
## Adding one here is a decision: it and everything it preloads delay the title. ui_kit.gd (2026-11-20,
## UI kit step 4): the title's buttons are kit buttons; it preloads nothing, only constants and builders.
const BOOT_SCRIPTS: Array[String] = ["boot.gd", "error_trap.gd", "follow_camera.gd", "lang.gd", "launch_mark.gd",
		"loading_pictures.gd", "release.gd", "safe_file.gd", "settings.gd", "tiers.gd", "title.gd", "ui_kit.gd"]

var _problems := 0


func _initialize() -> void:
	var lang_before := Lang.code
	await process_frame  # the tree runs: a node added from here on is ready at once
	_clean()
	_make_stub()
	_which_launch()
	_first_frame_scripts()
	_waits()
	_loading_bar()
	await _title_header()
	_failed_title_language()
	await _player_launch()
	_prompt(true)
	_prompt(false)
	await _run_with_flags()
	await _bench_launch()
	await _bench_launch("")
	await _release_build()
	Lang.set_code(lang_before)
	_clean()
	if _problems == 0:
		print("check_boot: OK")
		quit(0)
	else:
		print("check_boot: %d problem(s)" % _problems)
		quit(1)


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_problems += 1
		print("  WRONG: %s" % what)


func _title_header() -> void:
	var vp := SubViewport.new()
	vp.disable_3d = true
	root.add_child(vp)
	# Twice: the drawn sunset with its centred logo, and a loading picture with the logo in the corner.
	for pictured: bool in [false, true]:
		var title := Title.new()
		if not pictured:
			title.tips = []
		vp.add_child(title)
		_expect((title.picture != "") == pictured, "the loading picture is up only when a tip has one")
		for size: Vector2i in [Vector2i(2048, 1536), Vector2i(1512, 982), Vector2i(1500, 1000),
				Vector2i(1920, 1080), Vector2i(2535, 1170), Vector2i(2520, 1080), Vector2i(2360, 1640)]:
			vp.size = size
			await process_frame
			var logo := title._logo.get_rect()
			var tagline := title._tag_pl.get_rect()
			var gap := 8.0 * title._pt
			var language := title._lang_btns[0].get_rect().merge(title._lang_btns[1].get_rect())
			_expect(not logo.grow(gap - 0.01).intersects(language), "%s title logo %s is too close to languages %s" % [size, logo, language])
			_expect(not tagline.intersects(language), "%s title tagline overlaps the languages" % size)
			_expect(title._safe.encloses(logo) and title._safe.encloses(language) and tagline.end.y <= title._card.position.y,
					"%s title header fits above the tip and inside the safe area" % size)
			if size == Vector2i(2535, 1170) and not pictured:
				_expect(logo == Rect2(Vector2(874.5, 18.0), Vector2(786.0, 786.0 / 2.285))
						and language == Rect2(size.x - 648.0 - Title.SIDE_MARGIN * title._pt, 30.0, 648.0, 132.0), "19.5:9 keeps the iPhone header geometry")
			_expect(language.end.x <= size.x - Title.SIDE_MARGIN * title._pt + 0.5, "%s the languages touch the side of the screen" % size)
		await _resume_words_fit(vp, title)
		title.free()
	var change := Title.new()
	change.tips = change.tips.filter(func(tip: Dictionary) -> bool: return tip.get("tag") in ["chairs", "flown"])
	vp.add_child(change)
	change._process(0.8)
	_expect(change.picture == "chairs" and not change._backdrop.visible, "the chair photo covers the plain backdrop")
	change.next_tip()
	_expect(change.picture.is_empty() and not change._pictures._shade.visible and change._pictures._shots.get_child_count() == 0
			and change._backdrop.visible and change._palm.visible and change._tip.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER,
			"an unillustrated tip restores the plain backdrop and layout after a covered photo")
	change.next_tip()
	_expect(change.picture == "chairs" and change._tip.horizontal_alignment == HORIZONTAL_ALIGNMENT_LEFT,
			"the following illustrated tip restores the caption layout")
	change.free()
	# A later start, in boot.gd's order (the first phase, then into the tree): the picture up is the
	# first tip's after the shuffle, and starts differ.
	var opened := {}
	for i in 24:
		var later := Title.new()
		var st := Settings.new()
		st.load_bar = {"scripts": 1000}
		later.plan_settings = st
		later.phase("scripts")
		vp.add_child(later)
		_expect(later.picture == str((later.tips[0] as Dictionary).get("img", "")), "a later start shows the first tip's picture (%s)" % later.picture)
		opened[later.picture] = true
		later.free()
	_expect(opened.size() > 1, "later starts open on different pictures (%s)" % [opened.keys()])
	_expect(Title.SIDE_MARGIN == load("res://scripts/screen_points.gd").MENU_MARGIN, "the title's side margin is the menus' (MENU_MARGIN)")
	vp.free()


## The action and the save summary each fit on one line, even at tablet widths.
func _resume_words_fit(vp: SubViewport, title: Title) -> void:
	var before := Lang.code
	title.can_resume = true
	title.auto_go = false
	title.set_ready()
	for size: Vector2i in [Vector2i(2048, 1536), Vector2i(1512, 982), Vector2i(1500, 1000),
			Vector2i(1920, 1080), Vector2i(2535, 1170), Vector2i(2520, 1080), Vector2i(2360, 1640)]:
		vp.size = size
		await process_frame
		for line: String in ["1 495 zł · respekt 180", "1 234 567 zł · respekt 12 800"]:
			title.resume_line = line
			for code: String in Lang.CODES:
				title.choose_language(code)
				title._layout()
				var bar := title._go.get_rect().grow(1.0)
				for label: Label in [title._prompt, title._line]:
					var width := label.get_theme_font("font").get_string_size(label.text,
							HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x
					_expect(width <= label.size.x + 0.1 and bar.encloses(label.get_rect()),
							"%s %s title bar fits %s on one line" % [size, code, label.text])
				_expect(not title._prompt.get_rect().intersects(title._line.get_rect()), "%s %s title bar rows do not overlap" % [size, code])
	Lang.set_code(before)


func _clean() -> void:
	for f in [STUB, SETTINGS, SESSION, SESSION_PREV]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(f))


## The game's stand-in: a scene of one node.
func _make_stub() -> void:
	var node := Node.new()
	node.name = "Stub"
	var packed := PackedScene.new()
	packed.pack(node)
	ResourceSaver.save(packed, STUB)
	node.free()


func _which_launch() -> void:
	_expect(Boot.player_launch(PackedStringArray()), "no flag at all is a player's launch")
	_expect(Boot.player_launch(PackedStringArray(["--nosave", "--boot"])), "--boot among the flags is a player's launch")
	_expect(not Boot.player_launch(PackedStringArray(["--nosave"])), "any other flag is a run with flags")
	_expect(not Boot.player_launch(PackedStringArray(["--headless", "--path", "."])), "the engine's own flags are a run with flags")


## A capped wait and an idle streamer both produce one prompt before auto-go dismisses it.
func _prompt(capped: bool) -> void:
	var t := Title.new()
	root.add_child(t)
	var stamps: Array = []
	t.prompt_ready.connect(func(ms: int, hit: bool) -> void: stamps.append([ms, hit]))
	t.dismissed.connect(func() -> void: stamps.append(t.dismissed_ms))
	t.auto_go = true
	var start := Time.get_ticks_msec()
	t.set_ready(capped)
	t.set_ready(not capped)
	t.dismiss()
	_expect(stamps.size() == 2 and stamps[0][1] == capped and stamps[0][0] >= start
			and stamps[1] >= stamps[0][0] and stamps[1] <= Time.get_ticks_msec(),
			"one ordered prompt and dismissal, capped=%s: %s" % [capped, stamps])
	t.free()


## boot.gd's preloads, and theirs, read from the sources.
func _first_frame_scripts() -> void:
	var found: Array[String] = []
	var todo: Array[String] = ["boot.gd"]
	var find := RegEx.create_from_string("preload\\(\"res://scripts/([^\"]+\\.gd)\"\\)")
	while not todo.is_empty():
		var f: String = todo.pop_back()
		if f in found:
			continue
		found.append(f)
		for m in find.search_all(FileAccess.get_file_as_string("res://scripts/" + f)):
			todo.append(m.get_string(1))
	found.sort()
	for f in found:
		_expect(f in BOOT_SCRIPTS, "%s is now loaded before the first frame (boot.gd's preloads reach it): load it later, or add it to BOOT_SCRIPTS on purpose" % f)
	for f in BOOT_SCRIPTS:
		_expect(f in found, "%s is in BOOT_SCRIPTS but boot.gd no longer reaches it: take it off the list" % f)


## The paced wait: this check has no display, so each call takes HEADLESS_WAIT_MS; and the two
## waits under the title in main.gd use it (read from the source: they need the whole game to run).
func _waits() -> void:
	var t0 := Time.get_ticks_usec()
	for i in 5:
		Boot.wait_frame()
	var ms := (Time.get_ticks_usec() - t0) / 1000.0
	if DisplayServer.get_name() == "headless":
		_expect(ms >= 5.0 * Boot.HEADLESS_WAIT_MS, "5 waited frames with no display took %.1f ms, under 5 x %d ms: a headless run under the title would spend thousands of frames on one load" % [ms, Boot.HEADLESS_WAIT_MS])
	else:
		_expect(ms < Boot.HEADLESS_WAIT_MS, "5 waited frames on a display took %.1f ms: the display paces them, the game must not wait as well" % ms)
	var main := FileAccess.get_file_as_string("res://scripts/main.gd")
	for fn in ["_wait_preloads", "_title_frame"]:
		var from := main.find("\nfunc %s(" % fn)
		var body := main.substr(from, main.find("\nfunc ", from + 1) - from) if from >= 0 else ""
		_expect(body.contains("Boot.wait_frame()"), "main.gd's %s no longer calls Boot.wait_frame(): with no display its wait for the threads is not paced" % fn)


func _boot(args: Array, debug := true) -> Boot:
	var boot := Boot.new()
	boot.name = "Boot"
	boot.game = STUB
	boot.args = PackedStringArray(args)
	boot.debug = debug
	boot.settings_path = SETTINGS
	boot.session_path = SESSION
	root.add_child(boot)
	current_scene = boot
	return boot


## A failed launch stays on the title and its message follows both language choices.
func _failed_title_language() -> void:
	var before := Lang.code
	var boot := Boot.new()
	boot._settings = Settings.new()
	boot._settings.persistent = false
	boot._failed = true
	var title := Title.new()
	root.add_child(title)
	Boot.title = title
	title.problem = "Nie udało się wczytać gry. Zainstaluj ją ponownie."
	title.language_chosen.connect(boot._on_language_chosen)
	Lang.set_code(Lang.PL)
	title.choose_language(Lang.EN)
	_expect(title._prompt.text == "The game could not be loaded. Please install it again.", "LANG-05: the failed title switches to English")
	title.choose_language(Lang.PL)
	_expect(title._prompt.text == "Nie udało się wczytać gry. Zainstaluj ją ponownie.", "LANG-05: the failed title switches back to Polish")
	Boot.title = null
	title.free()
	boot.free()
	Lang.set_code(before)


func _player_launch() -> void:
	# The settings say Polish; the default is English.
	var kept := Settings.new()
	kept.path = SETTINGS
	kept.lang = Lang.PL
	kept.save()
	Lang.set_code(Lang.EN)
	var start := Time.get_ticks_msec()
	var boot := _boot(["--boot"])
	var ready := Time.get_ticks_msec()
	boot.set_process(false)  # the load goes on; the scene change waits for this check
	await process_frame
	await process_frame
	var title := Boot.title
	_expect(title != null and title.is_inside_tree() and title.get_parent() == root, "the title is in the tree, under the root, within two frames")
	_expect(Lang.code == Lang.PL, "in the settings' language (got %s)" % Lang.code)
	_expect(Boot.trap != null and Boot.trap.path == SESSION and FileAccess.file_exists(SESSION), "the trap is running and has opened the session file")
	_expect(Boot.title_ms >= start and Boot.title_ms <= ready, "the boot stamp is from _ready before the threaded load")
	if title == null:
		return
	_expect(title.phase_name == "scripts" and title.process_mode == Node.PROCESS_MODE_ALWAYS, "the title's bar has its first share and the title runs while the tree is paused")
	# A language picked while the scripts load.
	title.choose_language(Lang.EN)
	var read := Settings.new()
	read.path = SETTINGS
	read.load_file()
	_expect(read.lang == Lang.EN and Lang.code == Lang.EN, "a language picked on the title while the scripts load is saved (got %s)" % read.lang)
	# The scene has loaded: it takes the boot scene's place.
	boot.set_process(true)
	for i in 600:
		if current_scene != boot:
			break
		await process_frame
	_expect(current_scene != null and current_scene.name == "Stub" and current_scene.get_parent() == root, "the game's scene is the current scene (got %s)" % current_scene)
	await process_frame
	_expect(not is_instance_valid(boot), "the boot scene is gone")
	_expect(Boot.load_ms >= 0, "the load's time is kept for the log")
	_expect(is_instance_valid(title) and title.is_inside_tree(), "the title is still on screen")
	_expect(title.language_chosen.get_connections().is_empty(), "and no longer tells the boot scene about a language")
	# The title's own sound (the start sound when it goes) comes from the sound engine, which is
	# not one of the boot scene's scripts: title.gd loads it when the title goes. A wrong name
	# or a missing function there is an error line, which fails this step.
	_expect(not ResourceLoader.has_cached(SFX), "the sound engine is not loaded while the title is up and the game loads")
	title.dismiss()
	_expect(ResourceLoader.has_cached(SFX), "the title going loads the sound engine for its start sound")
	_expect(Boot.take_title() == title and Boot.take_title() == null, "main.gd takes the title once")
	var trap := Boot.take_trap()
	_expect(trap != null and Boot.take_trap() == null, "and the trap once")
	if trap != null:
		trap.stop()
		OS.remove_logger(trap)
	title.free()
	current_scene.free()


func _bench_launch(mode := "behind") -> void:
	_clean_session()
	var boot := _boot(["--boot", "--view-bench=" + mode])
	_expect(not boot._settings.persistent and not Boot.LaunchMark.on and Boot.trap.path == "" and not FileAccess.file_exists(SESSION),
			"the view bench implies no-save before the title and debug log")
	var game: Node = load("res://scripts/main.gd").new()
	game.flags.m = game
	game.flags.parse_with(boot.args)
	_expect(game.flags.no_save == not boot._settings.persistent,
			"--view-bench=%s must keep the same no-save policy when Boot hands off to Main" % mode)
	game.free()
	for i in 600:
		if current_scene != boot:
			break
		await process_frame
	_expect(current_scene != boot, "the bench title reached the game")
	var title := Boot.take_title()
	if title != null:
		title.free()
	var trap := Boot.take_trap()
	if trap != null:
		OS.remove_logger(trap)
	if current_scene != null:
		current_scene.free()


func _run_with_flags() -> void:
	_clean_session()
	Lang.set_code(Lang.PL)
	var boot := _boot(["--nosave", "--at=0,0"])
	await process_frame
	await process_frame
	_expect(Boot.title == null, "a run with flags has no boot title")
	_expect(current_scene != null and current_scene.name == "Stub", "and the game's scene at once (got %s)" % current_scene)
	_expect(not is_instance_valid(boot), "the boot scene is gone")
	_expect(Lang.code == Lang.PL, "the language is left to main.gd")
	var trap := Boot.take_trap()
	_expect(trap != null and trap.path == "" and not FileAccess.file_exists(SESSION), "the trap runs in memory only under --nosave")
	if trap != null:
		OS.remove_logger(trap)
	if current_scene != null:
		current_scene.free()


## A release build (F, 2026-11-12: testers' builds run none of the trap): the boot scene makes
## no trap and no session file, with flags and in a player's launch, and the scene still comes.
func _release_build() -> void:
	_clean_session()
	var boot := _boot(["--at=0,0"], false)
	await process_frame
	await process_frame
	_expect(Boot.trap == null and Boot.take_trap() == null, "a release build's boot scene starts no trap (with flags)")
	_expect(not FileAccess.file_exists(SESSION), "and writes no session file")
	_expect(current_scene != null and current_scene.name == "Stub" and not is_instance_valid(boot), "and the game's scene comes as before (got %s)" % current_scene)
	if current_scene != null:
		current_scene.free()
	boot = _boot([], false)
	for i in 600:
		if current_scene != boot:
			break
		await process_frame
	_expect(Boot.trap == null and not FileAccess.file_exists(SESSION), "nor in a player's launch")
	_expect(current_scene != null and current_scene.name == "Stub", "where the game's scene comes too (got %s)" % current_scene)
	var title := Boot.take_title()
	_expect(title != null, "behind the title")
	if title != null:
		title.free()
	if current_scene != null:
		current_scene.free()


func _clean_session() -> void:
	for f in [SESSION, SESSION_PREV]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(f))


## The loading bar's phases (title.gd), by its own functions on a stand-in clock.
func _loading_bar() -> void:
	var plan := Title.load_plan("")
	var spans := Title.bar_shares(plan)
	var last := 0.0
	var ordered := true
	for k: String in Title.PHASES:
		var span: Array = spans[k]
		ordered = ordered and is_equal_approx(float(span[0]), last) and float(span[1]) > float(span[0])
		last = float(span[1])
	_expect(ordered and is_equal_approx(last, 1.0), "the phases tile the bar in order, 0 to 1")
	var ease_ok := true
	var prev := -1.0
	for i in 400:
		var e := Title.bar_ease(i * 0.01)
		ease_ok = ease_ok and e > prev and e < 0.99
		prev = e
	_expect(ease_ok and is_equal_approx(Title.bar_ease(0.5), 0.5), "along a phase: the clock's speed, then slower, never its end")
	# A launch whose phases take 0.5x to 2x the kept times: the bar shown every 0.1 s.
	var worst_jump := 0.0
	var worst_still := 0.0
	for factor: float in [0.5, 1.0, 2.0]:
		var shown := 0.0
		var mark := 0.0
		var since := 0.0
		for k: String in Title.PHASES:
			var span: Array = spans[k]
			var ms := float(plan[k])
			var took := ms * factor
			var t := 0.0
			while t < took:
				shown = maxf(shown, Title.timed_at(float(span[0]), float(span[1]), ms, t))
				since += 100.0
				if since >= 1000.0:
					if shown - mark < 0.002:
						worst_still = maxf(worst_still, since)
					mark = shown
					since = 0.0
				t += 100.0
			if factor == 1.0:
				worst_jump = maxf(worst_jump, float(span[1]) - shown)
			shown = maxf(shown, float(span[1]))
	_expect(worst_jump < 0.03, "at the kept times no phase change jumps 3 %% of the bar (worst %.1f %%)" % (worst_jump * 100.0))
	_expect(worst_still == 0.0, "at 0.5x-2x the kept times the bar moves at least 0.2 %% every second (a still second: %.0f ms)" % worst_still)
	# The times kept, half and half, in the settings (settings.gd load_bar), and read back from the file.
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PLAN))
	var st := Settings.new()
	st.path = PLAN
	st.persistent = true
	var t1 := Title.new()
	t1.plan_settings = st
	t1.took = {"scripts": 1000, "files": 2000}
	t1._keep_plan()
	var back := Settings.new()
	back.path = PLAN
	back.persistent = true
	back.load_file()
	var kept := Title.load_plan(back.load_bar)
	_expect(int(kept["scripts"]) == 1000 and int(kept["build1"]) == int(Title.BAR_DEFAULT_MS["build1"]), "the first launch's times are kept as they were, in the settings file (%s)" % [back.load_bar])
	t1.took = {"scripts": 3000}
	t1._keep_plan()
	_expect(int(st.load_bar["scripts"]) == 2000 and int(st.load_bar["files"]) == 2000, "the next launch's are kept half and half (%s)" % [st.load_bar])
	# The first launch (no kept times) opens with the tip that says why it is slow; a later one doesn't.
	for later: bool in [false, true]:
		var t3 := Title.new()
		var st3 := Settings.new()
		st3.load_bar = {"scripts": 1000} if later else {}
		t3.plan_settings = st3
		t3.phase("scripts")  # as boot.gd does: before the title is in the tree
		var slow: Variant = t3._bar_words.get("first")
		_expect(slow is Dictionary and (t3.tips[0] == slow) != later and t3.tips.count(slow) == (0 if later else 1),
				"the slow-start tip opens the first launch only (later %s: %s)" % [later, t3.tips[0]])
		t3.free()
	t1.phase("files")
	var span_files: Array = Title.bar_shares(Title.load_plan(st.load_bar))["files"]
	_expect(t1.phase_name == "files" and is_equal_approx(t1.progress, float(span_files[0])), "a phase starts the bar at its share")
	t1.within(0.5)
	_expect(is_equal_approx(t1.progress, lerpf(float(span_files[0]), float(span_files[1]), 0.5)), "a report inside a phase moves it within the phase")
	t1.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PLAN))
	var t2 := Title.new()
	t2.took = {"scripts": 1000}
	t2._keep_plan()
	_expect(not FileAccess.file_exists(PLAN), "a title with no settings keeps nothing")
	t2.free()
	# main.gd's side: the sectors' count followed from 0, a phase named for every build step.
	var src := FileAccess.get_file_as_string("res://scripts/main.gd")
	_expect(src.contains("_title_pending = maxi(_title_pending, left)") and not src.contains("if streamer != null and _title_pending > 0:"),
			"hunt B-02: the sectors' count is followed from 0")
	_expect(src.contains('title.phase("build1")') and src.contains('title.phase("files")') and src.contains('"build%d" % (i + 2)'),
			"main.gd names the files, the build's steps and the sectors as phases")
	var boot_src := FileAccess.get_file_as_string("res://scripts/boot.gd")
	_expect(boot_src.contains('title.phase("scripts")') and boot_src.contains("title.within("), "boot.gd starts the scripts phase and reports the scripts' load")
