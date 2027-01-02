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
##   B5 Esc and Android Back each close the garage card: the game runs;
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
const StoryQuests := preload("res://scripts/story_quests.gd")
const Hud := preload("res://scripts/hud.gd")
const PauseReasons := preload("res://scripts/pause_reasons.gd")
const ScreenPoints := preload("res://scripts/screen_points.gd")
const PauseMenu := preload("res://scripts/pause_menu.gd")
const TargetRoute := preload("res://scripts/target_route.gd")
const ChairRace := preload("res://scripts/chair_race.gd")
const Floor := preload("res://scripts/chair3d/floor.gd")
const PlayAsPlayer := preload("res://tools/play_as_player.gd")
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
	_settings_back()
	_input_routes()
	_map_hint()
	await _menu_snapshot()
	await _menu_words_fit()
	_finish("pause owners, command routing, direct help, map hint, menu geometry and read-only task and chapter snapshots")


func _ok(fact: bool, what: String) -> void:
	_facts += 1
	if not fact:
		_problems += 1
		print("FAIL: " + what)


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
	var changes: Array[bool] = []
	p.city_drawn_changed.connect(func(on: bool) -> void: changes.append(on))
	for reason: StringName in [PauseReasons.TITLE, PauseReasons.LOAD, PauseReasons.PHONE, PauseReasons.MENU, PauseReasons.SETTINGS]:
		p.hold(reason)
		p.release(reason)
	_ok(changes.is_empty(), "a translucent screen or warm-up stopped the city")
	p.hold(PauseReasons.GARAGE)
	p.hold(PauseReasons.MAP)
	p.release(PauseReasons.GARAGE)
	p.set_pixel_cover(true)
	p.release_all()
	_ok(changes == [false], "an overlapping cover released the pixel game's viewport")
	p.set_pixel_cover(false)
	_ok(changes == [false, true], "the last cover did not restore the city exactly once")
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
	# The tree's own signal reaches main.gd once more after a reload took it out of the tree (played 2026-12-22).
	_ok(main.get_slice("\nfunc _paused_frame()", 1).get_slice("\nfunc ", 0).contains("if not is_inside_tree() or not get_tree()"),
			"main.gd _paused_frame asks its tree before it knows it is in one: NEW GAME's reload ends in a script error")
	# The loading bar: held before the city is built, let go after.
	var ready := _body(main, "func _ready() -> void:")
	var hold_at := ready.find("_pause.hold(PauseReasons.LOAD)")
	var build_at := ready.find("await _build_world()")
	var free_at := ready.find("_pause.release(PauseReasons.LOAD)")
	_ok(hold_at >= 0 and build_at > hold_at and free_at > build_at, "_ready: the loading bar's hold, the build and the release are not in that order (%d, %d, %d)" % [hold_at, build_at, free_at])
	# A new game: everything let go, then the scene reloads.
	var again := _body(main, "func _on_new_game(back := false) -> void:")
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
	_ok(bind.contains("release.call()") and bind.contains("resumed.connect(leave)") and bind.count("leave.call()") == 6, "a pause screen row opens a card without letting go of the pause screen's reason")
	_ok(bind.contains("feedback_pressed.connect") and bind.contains("settings_panel.open_feedback()")
			and FileAccess.get_file_as_string("res://scripts/settings_panel.gd").contains("func open_feedback()"),
			"the pause screen's NAPISZ DO AUTORA row (F 21 Dec) does not open the feedback card")
	_ok(_body(main, "func _open_full_map() -> void:").contains("_pause.hold(PauseReasons.MAP)") \
			and _body(main, "func _close_full_map() -> void:").contains("_pause.release(PauseReasons.MAP)"), "the full map's hold and release are not in _open_full_map and _close_full_map")


## Use Main's guarded Settings entry without loading city data or sound.
class HelpHost extends Main:
	var primary_presses := 0

	func _ready() -> void:
		set_process(false)

	func _settings_state() -> Dictionary:
		return {"controls": 1, "pads": 1, "follow": true}

	func _blip_sound() -> void:
		pass

	func _set_perf(on: bool) -> void:
		show_perf = on

	func _primary() -> void:
		primary_presses += 1


class Foreground extends Node:
	var received: Array[int] = []

	func _unhandled_input(event: InputEvent) -> void:
		if event is InputEventKey and event.pressed:
			received.append(event.physical_keycode)
		elif event is InputEventJoypadButton and event.pressed:
			received.append(event.button_index)


func _input_routes() -> void:
	var view := SubViewport.new()
	view.size = Vector2i(1280, 720)
	view.disable_3d = true
	root.add_child(view)
	var foreground := Foreground.new()
	view.add_child(foreground)
	var floor := Floor.new()
	view.add_child(floor)
	var host := HelpHost.new()
	host._started = true
	host.settings.persistent = false
	host._pause = PauseReasons.new(self)
	view.add_child(host)
	host.hud = Hud.new()
	host.hud.process_mode = Node.PROCESS_MODE_ALWAYS
	view.add_child(host.hud)
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.physical_keycode = KEY_ESCAPE
	escape.pressed = true
	var perf := InputEventKey.new()
	perf.physical_keycode = KEY_P
	perf.pressed = true
	var a := InputEventJoypadButton.new()
	a.button_index = JOY_BUTTON_A
	a.pressed = true
	host.hud.visible = false
	view.push_input(escape, true)
	_ok(foreground.received == [KEY_ESCAPE] and not paused, "MAC-2 Escape with a hidden HUD must reach the foreground")
	foreground.received.clear()
	host.hud.visible = true
	host.padel = Main.PadelDoor.new()
	host.add_child(host.padel)
	host.padel.inside = true
	view.push_input(perf, true)
	view.push_input(a, true)
	_ok(not host.show_perf and not host.settings.perf and host.primary_presses == 0 and foreground.received == [KEY_P, JOY_BUTTON_A],
			"MAC-2 the padel foreground must receive P and A without changing city performance or triggering its primary command")
	host.padel.inside = false
	var chairs := ChairRace.new()
	host.add_child(chairs)
	host.venues.join("chairs", chairs)
	chairs.phase = ChairRace.Phase.RUN
	chairs.floor3d = floor
	floor.inside = true
	floor.phase = Floor.Phase.MENU
	floor.set_process_input(false)  # floor 38's own Escape is check_chair3d_flow's; here only the city's gate
	foreground.received.clear()
	view.push_input(escape, true)
	_ok(not paused and not host.hud.pause_open() and foreground.received == [KEY_ESCAPE],
			"MAC-2 Escape inside floor 38 must reach the floor without pausing the city")
	floor.inside = false
	chairs.phase = ChairRace.Phase.IDLE
	foreground.received.clear()
	view.push_input(escape, true)
	_ok(host.hud.pause_open() and host._pause.held(PauseReasons.MENU) and foreground.received.is_empty(),
			"MAC-2 city Escape opens Pause and consumes the press")
	view.push_input(escape, true)
	_ok(not host.hud.pause_open() and not paused, "MAC-2 the next Escape resumes from Pause")
	for what: int in [Node.NOTIFICATION_APPLICATION_FOCUS_OUT, Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT, Node.NOTIFICATION_APPLICATION_PAUSED]:
		host.hud.gas = true
		host.hud.brake = true
		host.hud.stick = Vector2.RIGHT
		host.notification(what)
		_ok(not host.hud.gas and not host.hud.brake and host.hud.stick == Vector2.ZERO, "MAC-5 city holds survived notification %d" % what)
	view.free()


func _direct_help() -> void:
	var host := HelpHost.new()
	host._started = true
	host._pause = PauseReasons.new(self)
	var view := SubViewport.new()
	view.size = Vector2i(2868, 1320)
	view.disable_3d = true
	root.add_child(view)
	host.hud = Hud.new()
	host.hud.process_mode = Node.PROCESS_MODE_ALWAYS  # as Main installs the HUD
	view.add_child(host.hud)
	host.hud.settings_panel.closed.connect(host._pause.release.bind(PauseReasons.SETTINGS))
	host.hud.pause_menu.bind(host, host._pause.release.bind(PauseReasons.MENU))
	_ok(host.hud.coach("pause_check", "Lift off the gas", "car") and not paused and host._pause.still() == "",
			"the coach appears while driving without holding a pause reason")
	host._pause.hold(PauseReasons.MENU)
	host.hud.open_pause({})
	await _frames(4)
	await _help_page(host.hud, host._pause)
	_ok(host.hud.coach_up() == "pause_check" and not paused, "the coach survives Help without keeping play paused")
	host.hud.skip_tips()
	_ok(host.hud.coach_up().is_empty() and not paused and host._pause.still() == "", "skipping the coach leaves play running")
	host._pause.release_all()
	view.free()
	host.free()


## Use the real Back routing with a HUD fixture that needs no city.
func _settings_back() -> void:
	var host := HelpHost.new()
	host._started = true
	host._pause = PauseReasons.new(self)
	var view := SubViewport.new()
	view.size = Vector2i(1280, 720)
	view.disable_3d = true
	root.add_child(view)
	host.settings.persistent = false
	view.add_child(host)
	host.hud = Hud.new()
	host.hud.process_mode = Node.PROCESS_MODE_ALWAYS
	view.add_child(host.hud)
	var panel: SettingsPanel = host.hud.settings_panel
	panel.closed.connect(host._pause.release.bind(PauseReasons.SETTINGS))
	for with_feedback: bool in [false, true]:
		host._pause.hold(PauseReasons.SETTINGS)
		panel.open({})
		if with_feedback:
			panel.open_feedback()
			host.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
			_ok(not panel._feedback.visible and panel.visible and paused, "Back dismisses Feedback alone")
			if panel._feedback.visible:
				panel._feedback.close()
		host.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		_ok(not panel.visible and not paused, "Back dismisses Settings and resumes play")
		panel.close()
	host._pause.release_all()
	view.free()


## Direct entry from a fresh Pause must build a usable guide and return to play.
func _help_page(hud: CanvasLayer, p: PauseReasons) -> void:
	hud.pause_menu.settings_pressed.emit()
	await process_frame
	hud.settings_panel.set_page("general")
	await process_frame
	var help := hud.settings_panel.find_child("howto", true, false) as Button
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
	main.hud = Hud.new()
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


class LabelStatusHud extends CanvasLayer:
	var _status_hint := Label.new()
	var _status_title: Label
	var _status_clock: Label
	var _status_distance: Label

	func _init(hud: CanvasLayer) -> void:
		add_child(_status_hint)
		_status_hint.text = hud._status_hint
		_status_title = hud._status_title
		_status_clock = hud._status_clock
		_status_distance = hud._status_distance

	func status_now() -> Dictionary:
		return {}


## Pause's buttons in both languages on the narrowest phone, which has no notch: every caption is whole
## (WRITE TO THE AUTHOR was cut) and nothing touches the glass (UI critique 2026-12-21).
func _menu_words_fit() -> void:
	var lang := Lang.code
	for size: Vector2i in [Vector2i(1334, 750), Vector2i(2868, 1320)]:
		var m := ScreenPoints.measure(Vector2(size))
		for code: String in [Lang.PL, Lang.EN]:
			Lang.set_code(code)
			var view := SubViewport.new()
			view.size = size
			view.disable_3d = true
			root.add_child(view)
			var menu := PauseMenu.new()
			menu.pt = m["pt"]
			menu.safe = ScreenPoints.menu_area(m["safe"], Vector2(size), menu.pt)
			view.add_child(menu)
			menu.open({})
			await process_frame
			for b: Button in menu.get_node("Menu/Rows").get_children():
				var cap := b.get_node("caption") as Label
				var need := cap.get_theme_font("font").get_string_size(cap.text, HORIZONTAL_ALIGNMENT_LEFT, -1, cap.get_theme_font_size("font_size")).x
				_ok(need <= cap.size.x + 0.5, "%s %s: Pause's '%s' needs %.0f px of %.0f" % [size, code, cap.text, need, cap.size.x])
				_ok(b.get_global_rect().position.x >= ScreenPoints.MENU_MARGIN * menu.pt - 0.5, "%s: Pause's %s touches the left edge" % [size, b.name])
			_ok((menu.get_node("Now") as Control).get_global_rect().end.x <= size.x - ScreenPoints.MENU_MARGIN * menu.pt + 0.5, "%s: Pause's card touches the right edge" % size)
			view.queue_free()
	Lang.set_code(lang)


## The pause mock's live facts and layout, using the real story, phone, jobs and route readers.
func _menu_snapshot() -> void:
	var lang := Lang.code
	Lang.set_code(Lang.EN)
	var main := Main.new()
	main.hud = Hud.new()
	root.add_child(main.hud)
	# K17-4: a window resize reaches the open Pause (it rebuilds from its own `safe`).
	main.hud.pause_menu.safe = Rect2(0, 0, 1, 1)
	main.hud._on_resize()
	_ok(main.hud.pause_menu.safe == ScreenPoints.menu_area(main.hud._safe, main.hud._screen, main.hud.pt), "a resize left Pause on its old safe area")
	main.car = Main.Car.new()
	root.add_child(main.car)
	main.wallet = Main.Wallet.new()
	main.wallet.persistent = false
	main.wallet.zl = 120
	main.wallet.respect = 15
	main.wallet.intro = {"tajny": 3, "qdone_tesla": 1}
	main.stories = StoryQuests.new()
	main.stories.wallet = main.wallet
	var lesson_visible := [true]
	main.stories.add({"id": "padel", "at": Vector2(900, 200), "shown": func() -> bool: return lesson_visible[0]})
	main.phone = Main.Phone.new(main)
	main.phone.hud = main.hud
	var route := TargetRoute.new(main.hud)
	main.add_child(route)
	main.hud.markers.destination = Vector2(265, 0)
	main.hud.markers.target_generation = 1
	route._measured_leg = 1
	route._measured_goal = main.hud.markers.destination
	route.road_m = 343.0
	main.jobs = Main.Jobs.new()
	main.jobs.is_job = true
	main.jobs.phase = PauseMenu.Activity.Phase.RUN
	main.jobs.stage = Main.Jobs.Stage.DELIVER
	main.jobs.job = Main.Jobs.Job.KEBAB
	main.jobs._order = {"customer": "Krzysiek", "name": "Marszałkowska 136", "fair": 120.0, "ring": Vector3(265, 0, 0)}
	main.jobs._heat = 0.53
	main.activities.list.append(main.jobs)
	main.phone._suggestion = {"shown": true}
	var original_intro := main.wallet.intro.duplicate(true)
	var model := PauseMenu.model_of(main)
	_ok(main.hud.status_now().is_empty() and main.phone.busy() and model.now.get("title") == "Deliver to Krzysiek",
			"busy Pause reads the full job with its HUD status absent")
	_ok(model.now.get("distance") == "343 m" and model.now.get("metric") == "Warm 53%"
			and model.now.get("consequence") == "26 s left to earn a tip", "delivery distance and live heat window: %s" % [model.now])
	_ok(model.lines == [2, 7] and model.zl == 120 and model.stars == 15, "live wallet and seven-chapter progress")
	_ok(model.next.get("title", [])[1] == "Meet Kuba at the DESKA gate" and main.phone.story_guidance().action == "blocked",
			"busy preview names the visible chapter even with the start blocked")
	_ok(main.phone._suggestion == {"shown": true} and main.quest_pin.is_empty() and main.wallet.intro == original_intro
			and main.wallet.zl == 120 and main.wallet.respect == 15 and route.road_m == 343.0,
			"reading Pause changed the shown Phone action, route or wallet")
	var menu := PauseMenu.new()
	menu.pt = 3.0
	menu.safe = Rect2(186, 0, 2496, 1257)
	var view := SubViewport.new()
	view.size = Vector2i(2868, 1320)
	view.disable_3d = true
	root.add_child(view)
	view.add_child(menu)
	menu.open(model)
	await process_frame
	var rows: VBoxContainer = menu.get_node("Menu/Rows")
	var actions: Array[String] = []
	for b: Button in rows.get_children():
		actions.append(String(b.name))
	_ok(actions == ["resume", "map", "quests", "settings", "tow", "feedback"], "the five original Pause actions and the author button: %s" % [actions])
	for i in rows.get_child_count():
		_box(menu, NodePath("Menu/Rows/" + actions[i]), Rect2(62, 60 + 48 * i, 300, 44))  # six 44 pt rows: the squeezed stack (chapter line out)
	_box(menu, ^"Now", Rect2(564, 22, 330, 292))
	_box(menu, ^"Now/Summary/kicker", Rect2(582, 38, 188, 16))
	_box(menu, ^"Now/Summary/distance", Rect2(786, 34, 90, 24))
	_box(menu, ^"Now/Summary/now_title", Rect2(582, 59, 294, 27))
	_box(menu, ^"Now/Summary/destination", Rect2(582, 87, 294, 21))
	_box(menu, ^"Now/Summary/consequence", Rect2(672, 116, 204, 20))
	_box(menu, ^"Now/Summary/heat_fill", Rect2(582, 142, 155.82, 3))
	_box(menu, ^"Now/Summary/zl", Rect2(582, 162, 94, 29))
	_box(menu, ^"Now/Summary/stars", Rect2(682, 162, 94, 29))
	_box(menu, ^"Now/Summary/lines", Rect2(782, 162, 94, 29))
	_box(menu, ^"Now/Summary/next_rule", Rect2(582, 222, 294, 1))
	_box(menu, ^"Now/Summary/face", Rect2(582, 245, 44, 44))
	_box(menu, ^"Now/Summary/next_title", Rect2(638, 254, 238, 22))
	var pressed: Array[String] = []
	menu.resumed.connect(func() -> void: pressed.append("resume"))
	menu.map_pressed.connect(func() -> void: pressed.append("map"))
	menu.quests_pressed.connect(func() -> void: pressed.append("quests"))
	menu.settings_pressed.connect(func() -> void: pressed.append("settings"))
	menu.tow_pressed.connect(func() -> void: pressed.append("tow"))
	menu.feedback_pressed.connect(func() -> void: pressed.append("feedback"))
	for row: Button in rows.get_children():
		_menu_tap(view, row.get_global_rect().get_center())
	_menu_tap(view, Vector2(730, 265) * menu.pt)
	_ok(pressed == actions and main.quest_pin.is_empty() and main.wallet.intro == original_intro,
			"real taps reach the five actions and the preview stays passive")
	var shown_timer := menu.find_child("consequence", true, false) as Label
	main.jobs._heat = 0.79
	await process_frame
	_ok(shown_timer.text == "26 s left to earn a tip" and PauseMenu.model_of(main).now.consequence == "18 s left for the top tip",
			"open Pause freezes the original timer while a fresh model uses the current heat")
	main.jobs._heat = 0.25
	_ok(PauseMenu.model_of(main).now.consequence == "No tip. The fare still counts.", "cold delivery explains the fare")
	main.jobs._order["first"] = true
	main.jobs._heat = 1.0
	_ok(main.jobs.keeps_hot() and PauseMenu.model_of(main).now.consequence == main.jobs.heat_hint()[1], "the first kebab, which stays hot, is told to have no tip")
	main.jobs._order.erase("first")
	main.hud.markers.destination = Vector2(500, 0)
	_ok(PauseMenu.model_of(main).now.distance == "265 m", "an unrelated route cannot supply the delivery distance")
	main.stories.defs[0].at = Vector2(265, 0)
	_ok(PauseMenu.model_of(main).next.is_empty(), "Pause does not repeat the current destination as a chapter preview")
	main.stories.defs[0].at = Vector2(900, 200)
	main.stories.greeting = 0
	_ok(PauseMenu.model_of(main).next.is_empty(), "Pause does not preview a chapter the player is already in")
	main.stories.greeting = -1
	lesson_visible[0] = false
	_ok(PauseMenu.model_of(main).next.is_empty(), "an unseen chapter stays hidden")
	lesson_visible[0] = true
	main.jobs.phase = PauseMenu.Activity.Phase.IDLE
	main.jobs.stage = Main.Jobs.Stage.NONE
	main.hud.show_status("Active task", "0:25", "8 m", "Pull up", 0.0, Color.WHITE)
	main.hud._status_facts.clear()
	main.hud._status.hide()
	main.jobs._status_up = true
	_ok(PauseMenu._current_task(main, main.hud, main.jobs, {}, false).is_empty(), "Pause requires a Label-backed hint for the fallback")
	var label_hud := LabelStatusHud.new(main.hud)
	var legacy := PauseMenu._current_task(main, label_hud, main.jobs, {}, false)
	_ok(legacy.get("title") == "Active task" and legacy.get("sub") == "Pull up · 0:25 · 8 m",
			"Pause reads covered labels from an active publisher without structured facts")
	main.jobs._status_up = false
	_ok(PauseMenu._current_task(main, label_hud, main.jobs, {}, false).is_empty(), "Pause ignores labels after the publisher ends")
	label_hud.free()
	main.hud.hide_status()
	var idle := PauseMenu.model_of(main)
	_ok(idle.now.is_empty() and idle.next.get("face") == "Kuba", "idle Pause keeps the Phone's chapter recommendation")
	var rally := preload("res://scripts/rally.gd").new()
	rally.word_group = "rally"
	rally._course_id = "karowa"
	rally.phase = PauseMenu.Activity.Phase.RUN
	main.activities.list.append(rally)
	for stage in [rally.Stage.FADE_OUT, rally.Stage.COUNT, rally.Stage.HOME, rally.Stage.RESULT]:
		rally.stage = stage
		for code in [Lang.PL, Lang.EN]:
			Lang.set_code(code)
			_ok(PauseMenu.model_of(main).now.get("title") == Lang.pick("Rajd · Karowa", "Rally · Karowa"), "Pause names Karowa in stage %d (%s)" % [stage, code])
		_ok(main._quest_quit_name().is_empty() == (stage in [rally.Stage.HOME, rally.Stage.RESULT]), "QUESTS only offers QUIT while the race can be left")
	main._started = true
	main.hud.race_view = true
	main.phone.open()
	_ok(not main.hud.phone_open(), "the phone shortcut stays closed when the race HUD owns the screen")
	main._started = false
	main.hud.race_view = false
	main.activities.list.erase(rally)
	rally.free()
	main.quest_pin = {"id": "chosen", "at": Vector2(1500, 100), "pl": "Wybrana ulica", "en": "Chosen street", "colour": Color.RED}
	idle = PauseMenu.model_of(main)
	_ok(idle.now.get("title") == "Chosen street" and idle.next.get("face") == "Kuba", "a chosen pin is NOW, and the chapter is still what comes next")
	main.quest_pin = {}
	await _check_next_button(main, view)
	main.wallet.intro["qdone_padel"] = 1
	_ok(PauseMenu.model_of(main).next.is_empty(), "a completed chapter is omitted when no next chapter is available")
	menu.open(PauseMenu.model_of(main))
	_ok(menu.find_child("next_rule", true, false) == null and menu.find_child("next_title", true, false) == null,
			"no preview means no second rule or preview text")
	var longer := model.duplicate(true)
	longer.now.sub = "Aleja Komisji Edukacji Narodowej, wejście od ulicy Marszałkowskiej 136"
	longer.next.face = "Someone without portrait art"
	menu.safe.size.y = 339.0 * menu.pt
	menu.open(longer)
	await process_frame
	var wrapped := menu.find_child("destination", true, false) as Label
	_ok(wrapped.get_line_count() == 2 and wrapped.size.y == 42.0 * menu.pt,
			"a two-line address grows by 21 pt while preserving both lines (%d lines, %.1f pt)" % [wrapped.get_line_count(), wrapped.size.y / menu.pt])
	_box(menu, ^"Now", Rect2(564, 8, 330, 313))
	_box(menu, ^"Menu/Rows/tow", Rect2(62, 232, 300, 44))
	_ok(menu.find_child("face", true, false) == null and menu.find_child("next_title", true, false) != null,
			"unavailable portrait art leaves the chapter text visible")
	longer.now.sub = (str(longer.now.sub) + " ").repeat(10)
	menu.open(longer)
	await process_frame
	var scroll := menu.find_child("SummaryScroll", true, false) as ScrollContainer
	_ok(scroll != null and scroll.is_visible_in_tree() and scroll.get_v_scroll_bar().max_value > scroll.size.y
			and menu.safe.encloses(menu.get_node("Now").get_global_rect()), "long content scrolls within the safe ticket")
	view.free()
	main.jobs.free()
	main.stories.free()
	main.wallet.free()
	main.car.free()
	main.hud.free()
	main.free()
	Lang.set_code(lang)


func _box(menu: Control, path: NodePath, expected: Rect2) -> void:
	var control := menu.get_node_or_null(path) as Control
	var rect := Rect2(control.get_global_rect().position / menu.pt, control.size / menu.pt) if control != null else Rect2()
	_ok(rect.is_equal_approx(expected), "%s is at %s, expected %s" % [path, rect, expected])


func _menu_tap(view: Viewport, at: Vector2) -> void:
	for down: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = at
		view.push_input(e, true)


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
	var city: SubViewport = _game.sv
	var stage: SubViewport = _game.garage.card.stage._vp
	_ok(city.render_target_update_mode == SubViewport.UPDATE_DISABLED and stage.render_target_update_mode != SubViewport.UPDATE_DISABLED,
			"garage must draw the car stage alone")
	_ok(PlayAsPlayer.viewed_camera(_game) == ["covered", "covered"], "garage reply does not report a street camera")
	_ok(paused and p.held(PauseReasons.GARAGE) and not p.held(PauseReasons.MAP), "B1 the garage card is open and the game is not paused for it")
	# B2, B3: the map over the card (screens v3: the card stands alone, no minimap under it, so the
	# map comes by M or the pad's map button: main._open_full_map), closed by its ✕.
	await _tap_minimap()
	_ok(not hud.full_map_open() and _garage_open(), "B2 a tap where the hidden minimap sits opened the map under the garage card")
	_game.call("_open_full_map")
	await _frames(3)
	_ok(hud.full_map_open() and _garage_open(), "B2 the map button under the garage card did not open the full map over it")
	_ok(paused and p.held(PauseReasons.GARAGE) and p.held(PauseReasons.MAP), "B2 the map over the garage card: not paused for both")
	var close_in_view := false
	if hud.full_map_open():
		var cross: Rect2 = hud.full_map.rects()["close"]
		var at := cross.get_center()
		close_in_view = root.get_visible_rect().has_point(at)
		await _click(at)
	_ok(close_in_view and not hud.full_map_open() and _garage_open(),
			"B3 the ✕ did not close the map alone (button in viewport: %s)" % close_in_view)
	_ok(paused and p.held(PauseReasons.GARAGE) and not p.held(PauseReasons.MAP), "B3 the map closed and the game runs on under the open garage card")
	_ok(city.render_target_update_mode == SubViewport.UPDATE_DISABLED, "closing the map exposed the city under the garage")
	_ok(PlayAsPlayer.viewed_camera(_game) == ["covered", "covered"], "closing the map leaves the camera covered by the garage")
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
	_game.call("_open_full_map")
	await _frames(3)
	_game.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await _frames(3)
	_ok(not hud.full_map_open() and _garage_open(), "B4 Android Back closes only the map over the garage")
	# B5: the garage card goes, with Esc and with Android Back.
	await _key(KEY_ESCAPE)
	_ok(not _garage_open() and not paused and not p.held(PauseReasons.GARAGE), "B5 Esc did not close the garage card and resume")
	_game.garage.open_card()
	await _frames(3)
	_ok(_garage_open() and paused and p.held(PauseReasons.GARAGE), "B5 the garage card did not reopen for Android Back")
	_game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await _frames(3)
	_ok(not _garage_open(), "B5 Android Back did not close the garage card")
	_ok(not paused and p.still() == "", "B5 the garage card closed and the game does not run%s" % p.still())
	await _frames(30)
	_ok(not paused and not _garage_open(), "B5 half a second after the card closed: paused again, or the card came back")
	var driving_mode := city.render_target_update_mode
	_ok(driving_mode != SubViewport.UPDATE_DISABLED, "leaving the garage did not restore the city")
	# B6: the map alone.
	await _tap_minimap()
	_ok(hud.full_map_open() and paused and p.held(PauseReasons.MAP) and not p.held(PauseReasons.GARAGE), "B6 the map alone: not open, or not paused for it")
	_ok(city.render_target_update_mode == SubViewport.UPDATE_DISABLED, "the city draws behind the map")
	_ok(PlayAsPlayer.viewed_camera(_game) == ["covered", "covered"], "map reply does not report a street camera")
	if hud.full_map_open():
		hud.full_map.open_screen()
		_ok(city.render_target_update_mode == SubViewport.UPDATE_DISABLED, "quests exposed the city")
		hud.full_map.open_screen("collection")
		_ok(city.render_target_update_mode == SubViewport.UPDATE_DISABLED, "collection exposed the city")
		hud.full_map.close_screen()
	await _key(KEY_ESCAPE)
	_ok(not hud.full_map_open() and not paused and p.still() == "", "B6 the map closed and the game does not run%s" % p.still())
	_ok(city.render_target_update_mode == driving_mode, "the map did not restore the driving viewport")
	_ok(PlayAsPlayer.viewed_camera(_game) == [_game._camera_name, _game._camera_source],
			"closing the map restores the drawn camera and owner in the reply")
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
	# B7d: the map names the next step in the driving screen's words. Asked with the map already up, a call that
	# works read "Unavailable to call right now" (play-test 2026-12-22).
	var phone: RefCounted = _game.get("phone")
	var intro: Dictionary = _game.get("wallet").intro
	var kept := intro.duplicate(true)
	intro["tajny"] = 3  # the first chapter done: a friend's call is next
	var road: Dictionary = phone.next_step()
	_game.call("_open_full_map")
	var on_map: Dictionary = hud.full_map.next_step
	_ok(road.get("kind") == "story" and road.get("ready") == true, "B7d setup: no call is ready on the road: %s" % [road])
	_ok(on_map.get("line") == road.get("line") and on_map.get("ready") == road.get("ready"), "B7d the map says %s, the road %s" % [on_map.get("line"), road.get("line")])
	hud.full_map.close()
	await _frames(4)
	intro.clear()
	intro.merge(kept)
	# B7: direct help must work before Settings has ever been opened. Tapped on a phone-sized window:
	# the headless run's 64 px window has no room for the five 44 pt rows, so the tap would miss.
	var small := root.size
	root.size = Vector2i(1280, 720)
	await _frames(3)
	await _key(KEY_ESCAPE)
	await _help_page(hud, p)
	root.size = small
	await _frames(3)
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
	_finish("the map over the garage closed by ✕ and Esc, the garage closed by Esc and Android Back, the map and settings alone, no card or map behind a hidden HUD")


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


## UP NEXT starts the step it shows, the same one the map and the driving screen name; a step that
## cannot start has no button and says why.
func _check_next_button(main: Node, view: SubViewport) -> void:
	var step: Dictionary = main.phone.next_step()
	var shown := PauseMenu._idle_preview(main.phone.facts(false), true)
	_ok(not step.is_empty() and shown.get("title") == step.title, "Pause and the driving screen name one next step: %s" % [step])
	for ready: bool in [true, false]:
		var menu := PauseMenu.new()
		view.add_child(menu)
		menu.pt = 3.0
		menu.safe = Rect2(186, 0, 2496, 1257)
		var next := {"title": step.title, "sub": ["Wyląduj, żeby zadzwonić.", "Land to call."], "face": "Kuba"}
		if ready:
			next["step"] = step
		menu.open({"zl": 0, "stars": 0, "lines": [0, 7], "quests_new": 0, "next": next})
		await process_frame
		var got: Array = []
		menu.next_pressed.connect(func(s: Dictionary) -> void: got.append(s.id))
		var button := menu.find_child("next", true, false) as Button
		_ok((button != null) == ready, "UP NEXT is a button only when the step can start (%s)" % ready)
		if button != null:
			_ok(button.size.y >= 44.0 * menu.pt, "UP NEXT is a full touch target")
			_menu_tap(view, button.get_global_rect().get_center())
			_ok(got == [step.id], "a tap on UP NEXT starts its step: %s" % [got])
		menu.free()
