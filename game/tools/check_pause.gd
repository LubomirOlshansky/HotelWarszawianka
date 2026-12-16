extends SceneTree
## The game's pause has one owner (tech-debt TD-20, pause_reasons.gd).
##
## Without game flags (verify step `pause`; no map needed, CI's quick job):
##   A1 the reasons on a real tree: the tree is paused while any reason is held; of two held, the
##      one let go first does not start the game, in either order; a reason held twice is one hold;
##      letting go of one that is not held changes nothing; `release_all` ends every hold; `still`
##      names what is left for the log;
##   A2 the scripts: nothing under res://scripts writes the tree's pause but pause_reasons.gd (one
##      line of it); main.gd holds and lets go of each of the five reasons; the loading bar's hold
##      is before the city's build and its release after it; a new game lets go of everything
##      before the scene reloads.
##
## With game flags (verify step `pause-run`; the real game on the prebuilt city, the car in the
## garage's ring), the case found on 2026-11-13 and the cards one by one, through the real input:
##   B1 the garage card opens: paused, for the garage;
##   B2 a tap on the minimap opens the full map over the card: paused, for both;
##   B3 the map's ✕: the map is gone and the game is STILL paused under the garage card (before
##      TD-20 the city ran on here), and half a second later too;
##   B4 the same with Esc closing the map;
##   B5 Esc closes the garage card: the game runs;
##   B6 the map alone: paused while it is up, running after Esc;
##   B7 the pause screen (Esc opens it, Esc or Android Back resumes) and its USTAWIENIA route to the settings card: paused while up, running after;
##   B8 the HUD hidden (Kemal's counter, padel): Esc and Android Back open nothing, the game runs.
##
##   godot --headless --path game --script res://tools/check_pause.gd
##   godot --headless --path game --fixed-fps 60 --script res://tools/check_pause.gd -- --nosave --notitle --prebuilt --garage

const SettingsPanel := preload("res://scripts/settings_panel.gd")
const Lang := preload("res://scripts/lang.gd")
const Gamepad := preload("res://scripts/gamepad.gd")
const Main := preload("res://scripts/main.gd")
const PauseReasons := preload("res://scripts/pause_reasons.gd")
const PauseMenu := preload("res://scripts/pause_menu.gd")
const OWNER := "res://scripts/pause_reasons.gd"
const MAIN := "res://scripts/main.gd"
## Frames the game gets to build the prebuilt city and open the garage card.
const START_FRAMES := 6000

var _facts := 0
var _problems := 0
var _game: Node


func _initialize() -> void:
	if "--garage" in OS.get_cmdline_user_args():
		# The garage play (verify `pause-run`) loads the prebuilt city.
		preload("res://tools/fakes.gd").require_fixed_fps(self, "check_pause")
		_play.call_deferred()
		return
	_reasons()
	_scripts()
	await process_frame
	await _direct_help()
	_map_hint()
	_finish("pause owners, direct help, the scripts' pause writers and the map hint")


func _ok(fact: bool, what: String) -> void:
	_facts += 1
	if not fact:
		_problems += 1
		print("problem: %s" % what)


func _finish(what: String) -> void:
	if _problems == 0:
		print("check_pause: OK (%d facts: %s)" % [_facts, what])
		quit(0)
	else:
		print("check_pause: FAILED (%d of %d facts)" % [_problems, _facts])
		quit(1)


# --- A1: the reasons -------------------------------------------------------------------------

func _reasons() -> void:
	var names: Array[StringName] = [PauseReasons.LOAD, PauseReasons.SETTINGS, PauseReasons.MAP, PauseReasons.GARAGE, PauseReasons.TITLE]
	var seen := {}
	for n in names:
		seen[n] = true
	_ok(seen.size() == 5, "the five reasons are not five different names: %s" % [names])
	var p := PauseReasons.new(self)
	_ok(not paused and p.still() == "" and not p.held(PauseReasons.LOAD), "a new owner: something is held, or the tree is paused")
	# Two reasons, the first let go first (the garage card, then the map over it, the card closed first).
	p.hold(PauseReasons.GARAGE)
	_ok(paused and p.held(PauseReasons.GARAGE) and not p.held(PauseReasons.MAP), "one reason held: the tree is not paused, or the wrong reason is held")
	p.hold(PauseReasons.MAP)
	_ok(paused and p.held(PauseReasons.MAP), "two reasons held: the tree is not paused")
	p.release(PauseReasons.GARAGE)
	_ok(paused and not p.held(PauseReasons.GARAGE) and p.held(PauseReasons.MAP), "the first of two let go: the game started under the second")
	_ok(p.still() == ", the game stays paused (map)", "the log's note with the map left: '%s'" % p.still())
	p.release(PauseReasons.MAP)
	_ok(not paused and p.still() == "", "both let go: the tree is still paused")
	# The other order (the map over the garage card, the map closed first: the case found).
	p.hold(PauseReasons.GARAGE)
	p.hold(PauseReasons.MAP)
	_ok(p.still() == ", the game stays paused (garage, map)", "the log's note with two held: '%s'" % p.still())
	p.release(PauseReasons.MAP)
	_ok(paused and p.held(PauseReasons.GARAGE) and not p.held(PauseReasons.MAP), "the second of two let go: the game started under the first")
	p.release(PauseReasons.GARAGE)
	_ok(not paused, "both let go, the other order: the tree is still paused")
	# Held twice is one hold.
	p.hold(PauseReasons.SETTINGS)
	p.hold(PauseReasons.SETTINGS)
	p.release(PauseReasons.SETTINGS)
	_ok(not paused and not p.held(PauseReasons.SETTINGS), "a reason held twice needed two releases")
	# Letting go of what is not held.
	p.release(PauseReasons.MAP)
	_ok(not paused and p.still() == "", "letting go of a reason not held paused the tree")
	p.hold(PauseReasons.LOAD)
	p.release(PauseReasons.MAP)
	_ok(paused and p.held(PauseReasons.LOAD), "letting go of a reason not held started the game under another")
	# A new game.
	p.hold(PauseReasons.SETTINGS)
	p.release_all()
	_ok(not paused and p.still() == "" and not p.held(PauseReasons.LOAD) and not p.held(PauseReasons.SETTINGS), "release_all left something held, or the tree paused")
	p.hold(PauseReasons.MAP)
	_ok(paused, "a hold after release_all does not pause")
	p.release(PauseReasons.MAP)
	_ok(not paused, "the tree is left paused by this check")


# --- A2: the scripts -------------------------------------------------------------------------

func _scripts() -> void:
	# A write of the tree's pause: `get_tree().paused = ...`, `tree.paused = ...`, `set_pause(...)`.
	# (The rescue calls' holds are another thing: the director's `hold_calls`, tech-debt TD-3.)
	var write := RegEx.create_from_string("(?i)tree\\w*(\\(\\))?\\.paused\\s*=(?!=)|\\.set_pause\\s*\\(")
	var files: Array[String] = []
	_gather("res://scripts", files)
	_ok(files.size() > 100 and OWNER in files and MAIN in files, "the scripts were not found (%d files)" % files.size())
	var owner_writes := 0
	for path in files:
		var n := 0
		for line: String in FileAccess.get_file_as_string(path).split("\n"):
			var code := line.split("#")[0]
			if write.search(code) != null:
				n += 1
				if path != OWNER:
					print("   %s: %s" % [path, line.strip_edges()])
		if path == OWNER:
			owner_writes = n
		else:
			_ok(n == 0, "%s writes the tree's pause itself (%d lines): hold a reason of main.gd's `_pause` instead" % [path, n])
	_ok(owner_writes == 1, "pause_reasons.gd writes the tree's pause in %d lines, not in its one `_apply`" % owner_writes)
	var main := FileAccess.get_file_as_string(MAIN)
	for reason: String in ["LOAD", "SETTINGS", "MAP", "GARAGE", "TITLE"]:
		var holds := main.count("_pause.hold(PauseReasons.%s)" % reason)
		var lets := main.count("_pause.release(PauseReasons.%s)" % reason)
		_ok(holds == 1 and lets == 1, "main.gd holds %s %d times and lets it go %d times (one each)" % [reason, holds, lets])
	_ok(main.count("_pause = PauseReasons.new(get_tree())") == 1, "main.gd does not make its one `_pause` on its tree")
	# The loading bar: held before the city is built, let go after.
	var ready := _body(main, "func _ready() -> void:")
	var hold_at := ready.find("_pause.hold(PauseReasons.LOAD)")
	var build_at := ready.find("await _build_world()")
	var free_at := ready.find("_pause.release(PauseReasons.LOAD)")
	_ok(hold_at >= 0 and build_at > hold_at and free_at > build_at, "_ready: the loading bar's hold, the build and the release are not in that order (%d, %d, %d)" % [hold_at, build_at, free_at])
	# A new game: everything let go, then the scene reloads.
	var again := _body(main, "func _on_new_game() -> void:")
	var all_at := again.find("_pause.release_all()")
	var reload_at := again.find("reload_current_scene")
	_ok(all_at >= 0 and reload_at > all_at and main.count("_pause.release_all()") == 1, "_on_new_game does not let go of every reason before the scene reloads")
	# The cards' own functions.
	var open_settings := _body(main, "func _open_settings(menu := false) -> void:")
	_ok(open_settings.contains("_pause.hold(PauseReasons.SETTINGS)") \
			and _body(main, "func _close_settings() -> void:").contains("_pause.release(PauseReasons.SETTINGS)"), "the settings card's hold and release are not in _open_settings and _close_settings")
	_ok(open_settings.contains("if not hud.visible:"), "_open_settings opens the card behind a hidden HUD (S1-2)")
	# Screens v3: the pause screen holds its own reason, behind the same guards, and every row of it
	# lets go of that reason before it opens the next card (pause_menu.gd `bind`).
	_ok(open_settings.contains("_pause.hold(PauseReasons.MENU)") and open_settings.contains("hud.pause_open()")
			and main.contains("_pause.release(PauseReasons.MENU)"), "the pause screen's hold and release are not in main.gd")
	var pm := FileAccess.get_file_as_string("res://scripts/pause_menu.gd")
	var bind := _body(pm, "func bind(host: Node, release: Callable) -> void:")
	_ok(bind.contains("release.call()") and bind.contains("resumed.connect(leave)") and bind.count("leave.call()") == 4, "a pause screen row opens a card without letting go of the pause screen's reason")
	_ok(_body(main, "func _open_full_map() -> void:").contains("_pause.hold(PauseReasons.MAP)") \
			and _body(main, "func _close_full_map() -> void:").contains("_pause.release(PauseReasons.MAP)"), "the full map's hold and release are not in _open_full_map and _close_full_map")


## Use Main's guarded Settings entry without loading city data or sound.
class HelpHost extends Main:
	func _settings_state() -> Dictionary:
		return {"controls": 1, "pads": 1, "follow": true}

	func _blip_sound() -> void:
		pass


func _direct_help() -> void:
	var host := HelpHost.new()
	host._started = true
	host._pause = PauseReasons.new(self)
	var view := SubViewport.new()
	view.size = Vector2i(2868, 1320)
	view.disable_3d = true
	root.add_child(view)
	host.hud = Main.Hud.new()
	host.hud.process_mode = Node.PROCESS_MODE_ALWAYS  # as Main installs the HUD
	view.add_child(host.hud)
	host.hud.settings_panel.closed.connect(host._pause.release.bind(PauseReasons.SETTINGS))
	host.hud.pause_menu.bind(host, host._pause.release.bind(PauseReasons.MENU))
	host._pause.hold(PauseReasons.MENU)
	host.hud.open_pause({})
	await _frames(4)
	await _help_page(host.hud, host._pause)
	host._pause.release_all()
	view.free()
	host.free()


## Direct entry from a fresh Pause must build a usable guide and return to play.
func _help_page(hud: CanvasLayer, p: PauseReasons) -> void:
	var help := hud.pause_menu.find_child("howto", true, false) as Button
	_ok(help != null and help.is_visible_in_tree(), "B7 missing How to Play action")
	if help != null:
		await _click(help.get_global_rect().get_center(), hud.get_viewport())
	var panel := hud.settings_panel as SettingsPanel
	_ok(hud.settings_open() and not hud.pause_open() and paused and p.held(PauseReasons.SETTINGS) and p._held.size() == 1,
			"B7 help should hold only SETTINGS%s" % p.still())
	if panel != null and panel.page() == "howto":
		var scroll := panel._howto.get_parent() as ScrollContainer
		var section: Array = SettingsPanel.howto_sections(int(panel._state.get("controls", 1)), true, true,
				Gamepad.in_use(), not DisplayServer.is_touchscreen_available())[0]
		var words: Array[String] = []
		for l: Label in panel._howto.find_children("*", "Label", true, false):
			if l.is_visible_in_tree():
				words.append(l.text)
		for pair: Array in [section[0], section[1]]:
			_ok(Lang.pick(pair[0], pair[1]) in words, "B7 missing driving heading or scheme instructions")
		_ok(scroll.scroll_vertical == 0 and scroll.get_v_scroll_bar().max_value > scroll.get_v_scroll_bar().page, "B7 help scroll")
		for action: String in ["tips_toggle", "tips_replay"]:
			_ok(panel._howto.find_child(action, true, false) != null, "B7 missing " + action)
		panel.pad_focus()
		_ok(panel.focus_target().has_focus(), "B7 help focus")
	else:
		_ok(false, "B7 direct help failed to select the page")
	for down: bool in [true, false]:
		var back := InputEventJoypadButton.new()
		back.button_index = JOY_BUTTON_B
		back.pressed = down
		hud.get_viewport().push_input(back, true)
		await _frames(2)
	_ok(not hud.settings_open() and not paused and p.still() == "", "B7 Back from help failed to resume play")


## The map pauses Main, so opening it must count before any normal hint tick.
func _map_hint() -> void:
	var main := Main.new()
	main._started = true
	main._pause = PauseReasons.new(self)
	main.hints = Main.Hints.new()
	main.tod = Main.TimeOfDay.new()
	main.car = Main.Car.new()
	root.add_child(main.car)
	main.hud = Main.Hud.new()
	root.add_child(main.hud)
	main.hud.setup_minimap({"areas": [], "roads": [], "landmarks": [], "bounds": [-900.0, -600.0, 900.0, 600.0]})
	main._open_full_map()
	_ok(paused and main.hud.full_map_open(), "C23 setup: opening the full map paused the tree")
	_ok(main.hints.did.has("map") and main.hints.dirty,
			"C23: opening the paused map did not mark the minimap hint done")
	main.hud.full_map.close()
	main.hud.free()
	main.car.free()
	main.tod.free()
	main.free()


## The text of the function that starts with `head`, up to the next top-level `func`.
func _body(src: String, head: String) -> String:
	var at := src.find("\n" + head)
	if at < 0:
		return ""
	var end := src.find("\nfunc ", at + 1)
	return src.substr(at, (end if end > 0 else src.length()) - at)


func _gather(dir: String, out: Array[String]) -> void:
	for d in DirAccess.get_directories_at(dir):
		_gather(dir.path_join(d), out)
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			out.append(dir.path_join(f))


# --- B: the real game ------------------------------------------------------------------------

func _play() -> void:
	var scene: PackedScene = load("res://main.tscn")
	_game = scene.instantiate()
	root.add_child(_game)
	current_scene = _game
	# B1
	var n := 0
	while n < START_FRAMES and not _garage_open():
		await process_frame
		n += 1
	_ok(_garage_open(), "B1 the garage card did not open in %d frames (--garage)" % START_FRAMES)
	if not _garage_open():
		_finish("")
		return
	await _frames(20)
	var p: PauseReasons = _game._pause
	var hud: CanvasLayer = _game.hud
	_ok(paused and p.held(PauseReasons.GARAGE) and not p.held(PauseReasons.MAP), "B1 the garage card is open and the game is not paused for it")
	# B2, B3: the map over the card (screens v3: the card stands alone, no minimap under it, so the
	# map comes by M or the pad's map button: main._open_full_map), closed by its ✕.
	await _tap_minimap()
	_ok(not hud.full_map_open() and _garage_open(), "B2 a tap where the hidden minimap sits opened the map under the garage card")
	_game.call("_open_full_map")
	await _frames(3)
	_ok(hud.full_map_open() and _garage_open(), "B2 the map button under the garage card did not open the full map over it")
	_ok(paused and p.held(PauseReasons.GARAGE) and p.held(PauseReasons.MAP), "B2 the map over the garage card: not paused for both")
	if hud.full_map_open():
		var cross: Rect2 = hud.full_map.rects()["close"]
		await _click(cross.get_center())
	_ok(not hud.full_map_open() and _garage_open(), "B3 the ✕ did not close the map, or the garage card went with it")
	_ok(paused and p.held(PauseReasons.GARAGE) and not p.held(PauseReasons.MAP), "B3 the map closed and the game runs on under the open garage card")
	_ok(p.still() == ", the game stays paused (garage)", "B3 the log's note after the map closed: '%s'" % p.still())
	await _frames(30)
	_ok(paused and _garage_open(), "B3 half a second later the game runs under the open garage card")
	# B4: the same, the map closed with Esc.
	_game.call("_open_full_map")
	await _frames(3)
	_ok(hud.full_map_open() and paused, "B4 the map button did not open the map a second time")
	await _key(KEY_ESCAPE)
	_ok(not hud.full_map_open() and _garage_open(), "B4 Esc did not close the map alone (the map takes it first)")
	_ok(paused and p.held(PauseReasons.GARAGE) and not p.held(PauseReasons.MAP), "B4 the map closed with Esc and the game runs on under the open garage card")
	# B5: the garage card goes.
	await _key(KEY_ESCAPE)
	_ok(not _garage_open(), "B5 Esc did not close the garage card")
	_ok(not paused and p.still() == "", "B5 the garage card closed and the game does not run%s" % p.still())
	await _frames(30)
	_ok(not paused and not _garage_open(), "B5 half a second after the card closed: paused again, or the card came back")
	# B6: the map alone.
	await _tap_minimap()
	_ok(hud.full_map_open() and paused and p.held(PauseReasons.MAP) and not p.held(PauseReasons.GARAGE), "B6 the map alone: not open, or not paused for it")
	await _key(KEY_ESCAPE)
	_ok(not hud.full_map_open() and not paused and p.still() == "", "B6 the map closed and the game does not run%s" % p.still())
	# B7: screens v3: Esc opens the pause screen (paused for the menu); Esc again resumes.
	await _key(KEY_ESCAPE)
	_ok(hud.pause_open() and paused and p.held(PauseReasons.MENU), "B7 Esc did not open the pause screen, or the game is not paused for it")
	await _key(KEY_ESCAPE)
	_ok(not hud.pause_open() and not paused and p.still() == "", "B7 the pause screen closed and the game does not run%s" % p.still())
	# B7c (Autopilot 14 Dec, #1617 + #1620): the pause screen's model reads the real systems; a
	# changed signature (stories.star_facts) left it empty ("Free drive", 0/0) with no merge conflict.
	var model: Variant = PauseMenu.model_of(_game)
	_ok(model is Dictionary and (model as Dictionary).has("chapter") and int((model as Dictionary)["lines"][1]) > 0,
			"B7c the pause screen's model is empty or lacks the chapter: %s" % [model])
	# B7: direct help must work before Settings has ever been opened.
	await _key(KEY_ESCAPE)
	await _help_page(hud, p)
	# B7a: the settings route: pause, USTAWIENIA (the settings card alone, paused for it), Esc closes it.
	await _key(KEY_ESCAPE)
	hud.pause_menu.settings_pressed.emit()
	await _frames(3)
	_ok(not hud.pause_open() and hud.settings_open() and paused and p.held(PauseReasons.SETTINGS) and not p.held(PauseReasons.MENU),
			"B7a the pause screen's USTAWIENIA did not hand over to the settings card%s" % p.still())
	await _key(KEY_ESCAPE)
	_ok(not hud.settings_open() and not paused and p.still() == "", "B7a the settings card closed and the game does not run%s" % p.still())
	# B7b (audit #1620): Android Back on the pause screen resumes, as Escape and the pad's B do.
	await _key(KEY_ESCAPE)
	var pause_up: bool = hud.pause_open() and paused
	_game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await _frames(5)
	_ok(pause_up and not hud.pause_open() and not paused and p.still() == "", "B7b Back on the pause screen did not resume (opened %s)%s" % [pause_up, p.still()])
	# B8: a screen that hides the HUD (Kemal's counter, padel): Esc and Android Back open nothing and
	# the game runs on (Astra bug hunt 2026-12-07, S1-2: before, an invisible settings card paused it).
	hud.visible = false
	await _key(KEY_ESCAPE)
	_game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await _frames(5)
	_ok(not hud.settings_open() and not paused and p.still() == "", "B8 with the HUD hidden, Esc or Back opened the settings card or paused the game%s" % p.still())
	# B9: the same screen, a tap where the minimap sits and the map button: no invisible map pauses the
	# game (Astra 6.3 bug hunt 2026-12-12, D01/C-01; hud._input took touches while hidden).
	await _tap_minimap()
	_game.call("_open_full_map")  # the map button's other ways in (the pad's map button, QUESTS)
	await _frames(5)
	_ok(not hud.full_map_open() and not paused and p.still() == "", "B9 with the HUD hidden, a minimap tap or the map button opened the map or paused the game%s" % p.still())
	hud.visible = true
	_finish("the garage card with the map over it, closed by the ✕ and by Esc; the map and the settings card alone; no card or map behind a hidden HUD")


func _garage_open() -> bool:
	return _game != null and bool(_game.get("_started")) and _game.garage != null and _game.garage.is_open()


func _frames(n: int) -> void:
	for i in n:
		await process_frame


## A finger down and up on the minimap's middle (hud.gd `_track_tap`), then a few frames.
func _tap_minimap() -> void:
	var mini: Control = _game.hud._minimap
	await _click(mini.get_global_rect().get_center())


## A click as a real one comes (the project turns it into a touch too): down, two frames, up.
func _click(at: Vector2, view: Viewport = null) -> void:
	for down: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = at
		e.global_position = at
		e.pressed = down
		e.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
		if view != null:
			view.push_input(e, true)
		else:
			Input.parse_input_event(e)
		await _frames(2)
	await _frames(4)


func _key(code: Key) -> void:
	for down: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = down
		Input.parse_input_event(e)
		await _frames(2)
	await _frames(4)
