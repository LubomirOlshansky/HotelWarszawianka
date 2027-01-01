extends SceneTree
## The gamepad loop (2026-11-01): Xbox, PlayStation and MFi controllers (gamepad.gd), with
## synthetic joypad events (no controller and no map needed; CI too).
##   P1 install() adds the stick, gas and brake actions once (a second call adds nothing);
##   P2 the left stick: a push reads in screen space (y down), a rest inside the dead zone is zero;
##   P3 RT is gas, LT or B is brake, the helicopter's climb is RT - LT (B never sinks it);
##   P4 the pad drives through drive_controls.gd: POINT points up the screen with full gas,
##      CLASSIC steers right and RT gives gas, LT brakes;
##   P5 every button in gamepad.gd BUTTONS has a job in main.gd `_pad_command`, a release or an
##      axis is no command; B, Start and Back close a card, A doesn't;
##   P6 the title: A / Start continue, Y is NOWA GRA, B does nothing; on the question A is TAK and
##      B is NIE;
##   P7 the pad used last hides the touch pedals (in_use), a touch takes over again, a stick at
##      rest doesn't count;
##   P8 the menus' ui_accept / ui_cancel / ui_up..ui_right carry the pad (A, B, the D-pad);
## The follow-ups (2026-11-01), on a real HUD in the root window, events through Input:
##   P9 Settings opened by the pad focuses the open tab with the ring; RB moves to the next tab and walks all six round;
##      a focused volume bar steps 0.1 on the D-pad's right and left; DEV (a scrolling page) scrolls each focused control into view; B closes; opened after a
##      touch nothing takes focus;
##   P10 the notebook page's cursor moves to the nearest target each way, A opens a card, B (and
##       WRÓĆ) comes back to the card it left, nothing that way gives the focus back;
##   P11 the garage card opened by the pad focuses the paint worn; B closes it;
##   P12 the full map: the pad's note on opening, the stick pans east, RT zooms in, A held on the cross
##       teleports there, a pan cancels the hold.
##   P13 (G13 leftovers) LB or RB held is the nitro and fed to the car in main.gd, no shoulder is a
##       press-command; the right stick turns the view once per flick (either way), not while held,
##       again after it comes back; a flick on the left stick turns nothing.
##   P14 (glyphs, 2026-11-02) a pad's name sorts into its family (Sony, Nintendo, else Xbox), every
##       family prints every button token, `fmt` fills the hints per family and language, every
##       {token} in a Gamepad.fmt line in scripts/ is known, and no string names RT / LT / LB / RB
##       by hand (a hint says {rt} / {lt}).
##   P15 (2026-11-03) A presses the context button (KASETA, START KURS, POMOC DROGOWA, WEZWANIE)
##       when it is up and nothing when it is not; with the pad in use the button reads "A · ...",
##       a finger takes the "A" off again; main.gd answers a card before the context button.
##   P16 (2026-11-03) with the pad in use and the nitro bought its disc stays as the tank's gauge
##       (one pedal rect, at the disc), none without the nitro, the pedals again after a touch.
##   godot --headless --path game --script res://tools/check_gamepad.gd

const Gamepad := preload("res://scripts/gamepad.gd")
const Controls := preload("res://scripts/drive_controls.gd")
const Title := preload("res://scripts/title.gd")
const Hud := preload("res://scripts/hud.gd")
const NotebookPage := preload("res://scripts/notebook_page.gd")
const Garage := preload("res://scripts/garage.gd")
const Wallet := preload("res://scripts/wallet.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
const Lang := preload("res://scripts/lang.gd")
const Main := preload("res://scripts/main.gd")
const Missions := preload("res://scripts/missions.gd")
const Activity := preload("res://scripts/activity.gd")
const ChairLobby := preload("res://scripts/chair_lobby.gd")
const ChairMatch := preload("res://scripts/chair_match.gd")
const Lounge := preload("res://scripts/lounge.gd")
const Club := preload("res://scripts/club.gd")
const Rave := preload("res://scripts/rave.gd")
const Fakes := preload("res://tools/fakes.gd")


class PadGame extends Main:
	var drive_commands: Array[String] = []

	func _ready() -> void:
		set_process(false)

	func _pad_command(what: String) -> void:
		if what in ["zoom_in", "zoom_out", "flash", "radio"]:
			drive_commands.append(what)
		else:
			super(what)


class ResultActivity extends Activity:
	var picked := -1

	func _card_pressed(index: int) -> void:
		picked = index


class PadPhoto extends Main.Fotka:
	var shots := 0
	func shoot() -> String:
		shots += 1
		return ""

var fails: Array[String] = []


func _initialize() -> void:
	# P1
	Gamepad.install()
	var counts := {}
	for a: String in Gamepad.STICK_ACTIONS.keys() + [Gamepad.GAS, Gamepad.BRAKE, Gamepad.NITRO]:
		if not InputMap.has_action(a):
			fails.append("P1 no action %s" % a)
		else:
			counts[a] = InputMap.action_get_events(a).size()
	Gamepad.install()
	for a: String in counts:
		if InputMap.action_get_events(a).size() != counts[a]:
			fails.append("P1 a second install() added events to %s" % a)

	_glyphs()

	# P2
	_axis(JOY_AXIS_LEFT_X, 1.0)
	_axis(JOY_AXIS_LEFT_Y, 0.0)
	var s := Gamepad.stick()
	if s.distance_to(Vector2(1, 0)) > 0.05:
		fails.append("P2 the stick pushed right read %s" % s)
	_axis(JOY_AXIS_LEFT_X, 0.0)
	_axis(JOY_AXIS_LEFT_Y, -1.0)
	s = Gamepad.stick()
	if s.distance_to(Vector2(0, -1)) > 0.05:
		fails.append("P2 the stick pushed up read %s (screen space: y down)" % s)
	_axis(JOY_AXIS_LEFT_X, 0.12)
	_axis(JOY_AXIS_LEFT_Y, -0.1)
	if Gamepad.stick() != Vector2.ZERO:
		fails.append("P2 a stick resting at (0.12, -0.1) read %s, not zero" % Gamepad.stick())
	_axis(JOY_AXIS_LEFT_X, 0.0)
	_axis(JOY_AXIS_LEFT_Y, 0.0)

	# P3
	_axis(JOY_AXIS_TRIGGER_RIGHT, 0.8)
	if not Gamepad.gas() or Gamepad.brake():
		fails.append("P3 RT at 0.8: gas %s, brake %s" % [Gamepad.gas(), Gamepad.brake()])
	if absf(Gamepad.climb() - 0.8) > 0.25:
		fails.append("P3 RT at 0.8 climbs %.2f" % Gamepad.climb())
	_axis(JOY_AXIS_TRIGGER_RIGHT, 0.1)
	if Gamepad.gas():
		fails.append("P3 RT resting at 0.1 is gas")
	_axis(JOY_AXIS_TRIGGER_RIGHT, 0.0)
	_axis(JOY_AXIS_TRIGGER_LEFT, 1.0)
	if not Gamepad.brake() or Gamepad.climb() > -0.9:
		fails.append("P3 LT full: brake %s, climb %.2f" % [Gamepad.brake(), Gamepad.climb()])
	_axis(JOY_AXIS_TRIGGER_LEFT, 0.0)
	_button(JOY_BUTTON_B, true)
	if not Gamepad.brake():
		fails.append("P3 B is not brake")
	if Gamepad.climb() != 0.0:
		fails.append("P3 B moves the helicopter's height (climb %.2f; only LT sinks)" % Gamepad.climb())
	_button(JOY_BUTTON_B, false)
	if Gamepad.brake():
		fails.append("P3 brake held after B was let go")

	# P4
	var car := _fake_car()
	var c := Controls.new()
	c.scheme = Controls.POINT
	_axis(JOY_AXIS_LEFT_Y, -1.0)
	c.drive(car, Gamepad.stick(), Gamepad.stick() != Vector2.ZERO, {}, Gamepad.gas(), Gamepad.brake(), 0.0, 1.0 / 60.0)
	var ahead := Controls.screen_to_world(Vector2(0, -1), 0.0)
	if car.target_dir.distance_to(ahead) > 0.05 or car.throttle < 0.99 or not c.held:
		fails.append("P4 POINT, stick up: dir %s (want %s), throttle %.2f, held %s" % [car.target_dir, ahead, car.throttle, c.held])
	_axis(JOY_AXIS_LEFT_Y, 0.0)
	c.scheme = Controls.CLASSIC
	_axis(JOY_AXIS_LEFT_X, 1.0)
	_axis(JOY_AXIS_TRIGGER_RIGHT, 1.0)
	c.drive(car, Gamepad.stick(), Gamepad.stick() != Vector2.ZERO, {}, Gamepad.gas(), Gamepad.brake(), 0.0, 1.0 / 60.0)
	if car.steer > -0.9 or car.throttle < 0.99 or car.braking:
		fails.append("P4 CLASSIC, stick right + RT: steer %.2f, throttle %.2f, braking %s" % [car.steer, car.throttle, car.braking])
	_axis(JOY_AXIS_LEFT_X, 0.0)
	_axis(JOY_AXIS_TRIGGER_RIGHT, 0.0)
	_axis(JOY_AXIS_TRIGGER_LEFT, 1.0)
	c.drive(car, Gamepad.stick(), Gamepad.stick() != Vector2.ZERO, {}, Gamepad.gas(), Gamepad.brake(), 0.0, 1.0 / 60.0)
	if not car.braking or car.throttle > 0.0 or car.steer != 0.0:
		fails.append("P4 CLASSIC, LT: braking %s, throttle %.2f, steer %.2f" % [car.braking, car.throttle, car.steer])
	_axis(JOY_AXIS_TRIGGER_LEFT, 0.0)
	car.free()

	if not Gamepad.change_view(_motion(JOY_AXIS_RIGHT_Y, -1.0)) or Gamepad.change_view(_motion(JOY_AXIS_RIGHT_Y, -0.8)):
		fails.append("one switch per upward camera flick")
	Gamepad.change_view(_motion(JOY_AXIS_RIGHT_Y, 0.0))
	# P5
	var main_text := FileAccess.get_file_as_string("res://scripts/main.gd")
	var body := main_text.substr(main_text.find("func _pad_command("))
	body = body.substr(0, body.find("\nfunc ", 10))
	for button: int in Gamepad.BUTTONS:
		var what: String = Gamepad.BUTTONS[button]
		if Gamepad.command(_press(button, true)) != what:
			fails.append("P5 button %d is not '%s'" % [button, what])
		if not body.contains('"%s":' % what):
			fails.append("P5 main.gd _pad_command has no '%s'" % what)
		if Gamepad.command(_press(button, false)) != "":
			fails.append("P5 releasing button %d is a command" % button)
	var motion := InputEventJoypadMotion.new()
	motion.axis = JOY_AXIS_RIGHT_X
	motion.axis_value = 1.0
	if Gamepad.command(motion) != "" or Gamepad.command(InputEventKey.new()) != "":
		fails.append("P5 an axis or a key is a command")
	for button: int in [JOY_BUTTON_B, JOY_BUTTON_START, JOY_BUTTON_BACK]:
		if not Gamepad.closes(_press(button, true)):
			fails.append("P5 button %d doesn't close a card" % button)
	if Gamepad.closes(_press(JOY_BUTTON_A, true)) or Gamepad.closes(_press(JOY_BUTTON_B, false)):
		fails.append("P5 A, or letting go of B, closes a card")

	# P6
	var picks := [
		[JOY_BUTTON_A, false, KEY_ENTER], [JOY_BUTTON_START, false, KEY_ENTER], [JOY_BUTTON_Y, false, KEY_N],
		[JOY_BUTTON_B, false, KEY_NONE], [JOY_BUTTON_X, false, KEY_NONE],
		[JOY_BUTTON_A, true, KEY_Y], [JOY_BUTTON_B, true, KEY_ESCAPE], [JOY_BUTTON_Y, true, KEY_NONE],
	]
	for p: Array in picks:
		var got := Title.pad_key(p[0], p[1])
		if got != p[2]:
			fails.append("P6 title: button %d (question %s) is key %d, want %d" % [p[0], p[1], got, p[2]])

	# P7
	Gamepad.note(_press(JOY_BUTTON_A, true))
	if not Gamepad.in_use():
		fails.append("P7 a pad button doesn't put the pad in use")
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	Gamepad.note(touch)
	if Gamepad.in_use():
		fails.append("P7 a touch after the pad leaves the pad in use")
	var rest := InputEventJoypadMotion.new()
	rest.axis = JOY_AXIS_LEFT_X
	rest.axis_value = 0.05
	Gamepad.note(rest)
	if Gamepad.in_use():
		fails.append("P7 a stick at rest (0.05) put the pad in use")
	var hud_text := FileAccess.get_file_as_string("res://scripts/hud.gd")
	if not hud_text.contains("if pad_mode and event is InputEventScreenTouch"):
		fails.append("P7 hud.gd _input no longer gives the pedals back on a touch")

	# P8
	var want := {"ui_accept": JOY_BUTTON_A, "ui_cancel": JOY_BUTTON_B, "ui_up": JOY_BUTTON_DPAD_UP,
			"ui_down": JOY_BUTTON_DPAD_DOWN, "ui_left": JOY_BUTTON_DPAD_LEFT, "ui_right": JOY_BUTTON_DPAD_RIGHT}
	for action: String in want:
		var found := false
		for e in InputMap.action_get_events(action):
			if e is InputEventJoypadButton and (e as InputEventJoypadButton).button_index == want[action]:
				found = true
		if not found:
			fails.append("P8 %s has no pad button %d" % [action, want[action]])

	# P13
	for sh: int in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]:
		_button(sh as JoyButton, true)
		if not Gamepad.nitro():
			fails.append("P13 shoulder %d held is not the nitro" % sh)
		if Gamepad.command(_press(sh, true)) != "":
			fails.append("P13 shoulder %d is also a press-command" % sh)
		_button(sh as JoyButton, false)
		if Gamepad.nitro():
			fails.append("P13 the nitro held after shoulder %d was let go" % sh)
	if not main_text.contains("Gamepad.nitro()") or not main_text.contains("Gamepad.view_flick(event)"):
		fails.append("P13 main.gd doesn't read Gamepad.nitro() or Gamepad.view_flick()")
	var turns: Array[int] = []
	for v: float in [0.0, 0.4, 0.8, 1.0, 0.9, 0.5, 0.1, -0.7, -1.0, 0.0]:
		turns.append(Gamepad.view_flick(_motion(JOY_AXIS_RIGHT_X, v)))
	if turns != [0, 0, 1, 0, 0, 0, 0, -1, 0, 0]:
		fails.append("P13 right-stick flicks turned %s (want one right, then one left)" % [turns])
	if Gamepad.view_flick(_motion(JOY_AXIS_LEFT_X, 1.0)) != 0 or Gamepad.view_flick(_press(JOY_BUTTON_A, true)) != 0:
		fails.append("P13 the left stick or a button turns the view")

	_ui()


func _ui() -> void:
	await process_frame
	var hud: CanvasLayer = Hud.new()
	root.add_child(hud)
	hud.setup_minimap({"areas": [], "roads": [{"p": [-200.0, 0.0, 200.0, 0.0], "k": "primary", "w": 12.0}],
			"bounds": [-900.0, -600.0, 900.0, 600.0], "landmarks": []})
	await process_frame
	var state := {"controls": 0, "follow": true, "traffic": 2, "quality": 0, "auto": "Medium", "master": 1.0, "music": 0.5,
			"effects": 1.0, "perf": 0, "fps": 0, "style": 0, "weather": 0, "time": 0}

	hud.process_mode = Node.PROCESS_MODE_ALWAYS
	Gamepad.change_view(_motion(JOY_AXIS_RIGHT_Y, -1.0))
	paused = true
	_axis(JOY_AXIS_RIGHT_Y, 0.0)
	paused = false
	if not Gamepad.change_view(_motion(JOY_AXIS_RIGHT_Y, -1.0)):
		fails.append("centering in Pause swallowed the next driving view flick")
	Gamepad.change_view(_motion(JOY_AXIS_RIGHT_Y, 0.0))
	# P9
	var panel: Control = hud.settings_panel
	Gamepad.note(_press(JOY_BUTTON_START, true))
	hud.open_settings(state)
	await process_frame
	var tabs: Array = panel.get("_tabs")
	var owner := root.gui_get_focus_owner()
	if owner != tabs[panel.get("_tab")] or not (owner as Button).has_theme_stylebox_override("focus"):
		fails.append("P9 Settings by the pad: the focus is on %s, not the open tab" % owner)
	var tab0: int = panel.get("_tab")
	_button(JOY_BUTTON_RIGHT_SHOULDER, true)
	_button(JOY_BUTTON_RIGHT_SHOULDER, false)
	await process_frame
	if panel.get("_tab") != wrapi(tab0 + 1, 0, panel.TABS.size()) or root.gui_get_focus_owner() != tabs[panel.get("_tab")]:
		fails.append("P9 RB: tab %d -> %d, focus %s" % [tab0, panel.get("_tab"), root.gui_get_focus_owner()])
	panel.set_page("picture")  # OBRAZ · DŹWIĘK, the volumes
	await process_frame
	var bar: Control = (panel.get("_bars") as Dictionary)["music"]
	var got := []
	var on_change := func(key: String, v: Variant) -> void: got.append([key, v])
	panel.changed.connect(on_change)
	bar.grab_focus()
	_button(JOY_BUTTON_DPAD_RIGHT, true)
	_button(JOY_BUTTON_DPAD_RIGHT, false)
	await process_frame
	if got.is_empty() or not is_equal_approx(float(got[-1][1]), 0.6) or root.gui_get_focus_owner() != bar:
		fails.append("P9 the music bar at 0.5, D-pad right: %s, focus %s" % [got, root.gui_get_focus_owner()])
	_button(JOY_BUTTON_DPAD_LEFT, true)
	_button(JOY_BUTTON_DPAD_LEFT, false)
	await process_frame
	if got.size() < 2 or not is_equal_approx(float(got[-1][1]), 0.5):
		fails.append("P9 the music bar, D-pad left: %s" % [got])
	panel.changed.disconnect(on_change)
	panel.set_page("game")
	await process_frame
	panel.changed.connect(on_change)
	for key: String in ["traffic", "rivals"]:
		var slider: Control = panel._stepbars[key]
		var before: int = panel._values[key]
		got.clear()
		if slider.focus_mode == Control.FOCUS_ALL:
			slider.grab_focus()
		_button(JOY_BUTTON_DPAD_RIGHT, true)
		_button(JOY_BUTTON_DPAD_RIGHT, false)
		await process_frame
		if root.gui_get_focus_owner() != slider or got != [[key, before + 1]]:
			fails.append("C22: %s could not take focus and advance one notch with D-pad right" % key)
	panel.changed.disconnect(on_change)

	# Settings redesign step 3: RB walks all six tabs and comes round; in DEV (a scrolling page) the
	# pad's focus brings every control into view (follow_focus).
	var seen := []
	panel.set_page(String(panel.TABS[0][1]))
	await process_frame
	for i in panel.TABS.size():
		seen.append(panel.page())
		_button(JOY_BUTTON_RIGHT_SHOULDER, true)
		_button(JOY_BUTTON_RIGHT_SHOULDER, false)
		await process_frame
	var tab_keys := []
	for t: Array in panel.TABS:
		tab_keys.append(String(t[1]))
	if seen != tab_keys or panel.page() != tab_keys[0]:
		fails.append("P9 RB round the tabs: %s, back on %s" % [seen, panel.page()])
	panel.set_page("dev")
	await process_frame
	var dev_scroll := panel.find_child("dev_page", true, false) as ScrollContainer
	var hidden := []
	for b in dev_scroll.find_children("*", "Button", true, false):
		if not (b as Control).is_visible_in_tree():
			continue
		(b as Control).grab_focus()
		await process_frame
		await process_frame
		if not dev_scroll.get_global_rect().grow(1.0).encloses((b as Control).get_global_rect()):
			hidden.append(String(b.name))
	if not hidden.is_empty():
		fails.append("P9 DEV: the pad's focus left %s out of view" % [hidden])
	_button(JOY_BUTTON_B, true)
	_button(JOY_BUTTON_B, false)
	await process_frame
	if panel.visible or root.gui_get_focus_owner() != null:
		fails.append("P9 B left Settings open (%s) or the focus on %s" % [panel.visible, root.gui_get_focus_owner()])
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	Gamepad.note(touch)
	hud.open_settings(state)
	await process_frame
	if root.gui_get_focus_owner() != null or (tabs[0] as Button).focus_mode != Control.FOCUS_NONE or bar.focus_mode != Control.FOCUS_NONE:
		fails.append("P9 Settings by a touch after the pad: focus %s, tab focus mode %d" % [root.gui_get_focus_owner(), (tabs[0] as Button).focus_mode])
	panel.close()

	# P10 (the cursor's rules on a page with synthetic targets: two chapters, a card under them)
	var nb: Control = NotebookPage.new()
	nb.set("_hits", [[Rect2(0, 0, 40, 40), "chapter", 0], [Rect2(50, 0, 40, 40), "chapter", 1],
			[Rect2(0, 60, 90, 40), "card", "lusterko"]])
	if NotebookPage.hit_key(nb.cursor_hit()) != "chapter:0":
		fails.append("P10 the cursor doesn't start on the first target")
	if not nb.move_cursor(Vector2.RIGHT) or nb.cursor != "chapter:1":
		fails.append("P10 right: cursor %s" % nb.cursor)
	if not nb.move_cursor(Vector2.DOWN) or nb.cursor != "card:lusterko":
		fails.append("P10 down: cursor %s" % nb.cursor)
	if nb.move_cursor(Vector2.DOWN):
		fails.append("P10 down from the bottom took the press (the focus should move on)")
	nb.activate(nb.cursor_hit())
	if nb.card != "lusterko":
		fails.append("P10 A on a card left card '%s'" % nb.card)
	nb.set("_hits", [[Rect2(0, 0, 40, 40), "chapter", 0], [Rect2(0, 60, 76, 44), "back", ""]])
	if str(nb.cursor_hit()[1]) != "back":
		fails.append("P10 on an open card the cursor isn't on WRÓĆ")
	var cancel := InputEventAction.new()
	cancel.action = "ui_cancel"
	cancel.pressed = true
	if not nb.call("_pad_input", cancel) or nb.card != "" or nb.cursor != "card:lusterko":
		fails.append("P10 B on a card: card '%s', cursor %s" % [nb.card, nb.cursor])
	if nb.call("_pad_input", cancel):
		fails.append("P10 B on the grid was taken (Settings should close)")
	nb.free()

	# P11
	var w: Node = Wallet.new()
	w.persistent = false
	w.zl = 500
	root.add_child(w)
	var d: Node = Dialogue.new()
	root.add_child(d)
	var g: Node = Garage.new()
	g.wallet = w
	g.hud = hud
	g.dialogue = d
	g.eggs_found = func() -> int: return 0
	root.add_child(g)
	Gamepad.note(_press(JOY_BUTTON_A, true))
	g.open_card()
	await process_frame
	var cars: Button = g.card._signs["cars"]
	if root.gui_get_focus_owner() != cars:
		fails.append("P11 the garage by the pad: focus %s, expected AUTA" % root.gui_get_focus_owner())
	cars.pressed.emit()
	await process_frame
	await process_frame
	if root.gui_get_focus_owner() != g.card._items[g.shop_state()["car"]]:
		fails.append("P11 opening a section by the pad should focus the driven car")
	var next_car: Button = g.card._items["bolonez"]
	next_car.grab_focus()
	next_car.pressed.emit()
	if root.gui_get_focus_owner() != next_car:
		fails.append("P11 a pad selection lost focus after refreshing the tray")
	var shut := [0]
	g.card.closed.connect(func() -> void: shut[0] += 1)
	_button(JOY_BUTTON_B, true)
	_button(JOY_BUTTON_B, false)
	await process_frame
	if shut[0] != 0 or root.gui_get_focus_owner() != cars:
		fails.append("P11 B from a section should return to its sign in the room")
	_button(JOY_BUTTON_B, true)
	_button(JOY_BUTTON_B, false)
	await process_frame
	if shut[0] != 1:
		fails.append("P11 B closed the garage card %d times" % shut[0])
	Gamepad.note(touch)
	hud.set_pad_mode(false, false)
	g.open_card()
	await process_frame
	_button(JOY_BUTTON_DPAD_DOWN, true)
	_button(JOY_BUTTON_DPAD_DOWN, false)
	var recovered := root.gui_get_focus_owner()
	if recovered == null or not g.card.is_ancestor_of(recovered):
		fails.append("IN-02 picking up a pad inside the garage must focus its card")
	g.card._go_back()
	var game := PadGame.new()
	game.hud = hud
	Gamepad.note(_press(JOY_BUTTON_DPAD_DOWN, true))
	game._note_pad(_press(JOY_BUTTON_DPAD_DOWN, true))
	if not hud.pad_mode:
		fails.append("IN-02 the street HUD must catch up with pad use noted by the garage")
	game.free()
	await _pad_photo()

	# P12
	Gamepad.note(_press(JOY_BUTTON_BACK, true))
	hud.open_full_map(Vector2(10.0, 20.0), 0.0, PackedVector2Array())
	await process_frame
	var fm: Control = hud.full_map
	var note: PanelContainer = fm.get("_note")
	# One line in the player's language, for a few seconds (2026-11-17: no hint stays on the map);
	# it names the triggers and QUESTS' button.
	var said := (note.get_child(0).get_child(0) as Label).text
	if not note.visible or not said.contains("RT / LT") or not said.contains("Y"):
		fails.append("P12 the full map's note doesn't speak of the pad (%s)" % said)
	var c0: Vector2 = fm.centre
	_axis(JOY_AXIS_LEFT_X, 1.0)
	fm._process(0.5)
	_axis(JOY_AXIS_LEFT_X, 0.0)
	if fm.centre.x <= c0.x + 1.0 or absf(fm.centre.y - c0.y) > 0.5:
		fails.append("P12 the stick right panned %s -> %s" % [c0, fm.centre])
	var ppm0: float = fm.ppm
	_axis(JOY_AXIS_TRIGGER_RIGHT, 1.0)
	fm._process(0.3)
	_axis(JOY_AXIS_TRIGGER_RIGHT, 0.0)
	if fm.ppm <= ppm0:
		fails.append("P12 RT didn't zoom in (%.3f -> %.3f px/m)" % [ppm0, fm.ppm])
	fm._input(_press(JOY_BUTTON_A, true))
	if fm.get("_hold_index") != fm.PAD_HOLD:
		fails.append("P12 A didn't start the hold")
	_axis(JOY_AXIS_LEFT_Y, 1.0)
	fm._process(0.05)
	_axis(JOY_AXIS_LEFT_Y, 0.0)
	if fm.get("_hold_index") >= 0:
		fails.append("P12 a pan didn't cancel A's hold")
	fm._input(_press(JOY_BUTTON_A, false))
	var jumped := []
	fm.teleport.connect(func(p: Vector2) -> void: jumped.append(p))
	fm._input(_press(JOY_BUTTON_A, true))
	fm.notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT)
	fm._process(fm.HOLD_S + 0.1)
	if not jumped.is_empty() or not fm.visible:
		fails.append("MAC-5: a controller hold teleported after window focus loss")
		hud.open_full_map(Vector2(10.0, 20.0), 0.0, PackedVector2Array())
	jumped.clear()
	fm._input(_press(JOY_BUTTON_A, true))
	fm._input(_press(JOY_BUTTON_Y, true))
	fm._input(_press(JOY_BUTTON_A, false))
	fm._input(_press(JOY_BUTTON_B, true))
	fm._process(fm.HOLD_S + 0.1)
	if not jumped.is_empty() or not fm.visible:
		fails.append("C06: A released in QUESTS still teleported after B")
		hud.open_full_map(Vector2(10.0, 20.0), 0.0, PackedVector2Array())
	jumped.clear()

	fm.open_screen()
	fm.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	if not fm.visible or fm._screen.visible:
		fails.append("C21: Android Back in QUESTS closed the map")
		hud.open_full_map(Vector2(10.0, 20.0), 0.0, PackedVector2Array())
	var want: Vector2 = fm.to_map(fm.get_viewport().get_visible_rect().size * 0.5)
	fm._input(_press(JOY_BUTTON_A, true))
	for i in 8:
		fm._process(0.1)
	if jumped.size() != 1 or jumped[0].distance_to(want) > 1.0 or fm.visible:
		fails.append("P12 A held: teleports %s (want one at %s), map open %s" % [jumped, want, fm.visible])
	fm._input(_press(JOY_BUTTON_A, false))
	fm.visible = false

	# PLAY NOW on the map (F 2026-12-25): the cross picks a card and folds the panel, X starts, RB does nothing.
	hud.open_full_map(Vector2(10.0, 20.0), 0.0, PackedVector2Array())
	var story := func(id: String, x: float) -> Dictionary: return {"id": id, "pl": id, "en": id, "who": ["Mati", "Mati"], "at": Vector2(x, 0.0)}
	var facts := {"car": Vector2(10.0, 20.0), "play_now": true, "stories": [story.call("kawa", 60.0), story.call("boat", 90.0)]}
	fm.set_book(facts)
	said = (note.get_child(0).get_child(0) as Label).text
	if not note.visible or not said.contains("START") or said.contains("{") or said.contains("RB"):
		fails.append("PLAY NOW: the note doesn't name the pad's START alone (%s)" % said)
	var begun := []
	fm.play_started.connect(func(o: Dictionary) -> void: begun.append(o["id"]))
	fm._input(_press(JOY_BUTTON_DPAD_RIGHT, true))
	fm._input(_press(JOY_BUTTON_DPAD_UP, true))
	if fm._play.pick != 1 or fm._play.open_up():
		fails.append("PLAY NOW: the cross picked card %d, folded %s" % [fm._play.pick, not fm._play.open_up()])
	fm._input(_press(JOY_BUTTON_DPAD_DOWN, true))
	fm._input(_press(JOY_BUTTON_X, true))
	if begun != [fm._play.offers[1]["id"]] or fm.visible:
		fails.append("PLAY NOW: X started %s, the map open %s" % [begun, fm.visible])
	hud.open_full_map(Vector2(10.0, 20.0), 0.0, PackedVector2Array())
	fm.set_book(facts)
	var pinned := []
	fm.quest_picked.connect(func(e: Dictionary) -> void: pinned.append(e.get("id", "")))
	fm._input(_press(JOY_BUTTON_RIGHT_SHOULDER, true))
	if not pinned.is_empty() or not fm.visible:
		fails.append("PLAY NOW: RB still pins %s, the map open %s" % [pinned, fm.visible])
	var car_call: Dictionary = fm._play.chosen_offer().merged({"place": {}, "kind": "car"}, true)
	fm.flying = true
	fm._play_start(car_call)
	if begun.size() != 1 or not fm.visible or not note.visible:
		fails.append("PLAY NOW: a car request in the air must keep the map open and ask for a landing")
	fm.flying = false
	fm.visible = false

	# P15
	_context(hud)
	await _canceled_finger(hud)

	# Keep the closed card from a previous visit, without needing a virtual keyboard in headless mode.
	hud.open_settings(state)
	panel._feedback = panel.Feedback.new()
	panel._feedback.hide()
	panel.add_child(panel._feedback)
	panel.rebuild(state)
	await process_frame
	await process_frame
	if is_instance_valid(panel._feedback) or panel._feedback != null:
		fails.append("C-x1: feedback's null guard retained a card after a language rebuild")
	else:
		print("C-x1: the old feedback card was freed and compares equal to null")
	panel.close()
	await _venue_cards(hud)
	_chairs()
	await _lounge(hud)
	await _club(hud)
	_finish()


## Gamepad events through Main to the showing card, and from there to its real owner.
func _pad_photo() -> void:
	var photo := PadPhoto.new()
	root.add_child(photo)
	_button(JOY_BUTTON_A, true)
	photo.open(Vector3.ZERO, 45.0, 30.0, 110.0)
	photo._unhandled_input(_press(JOY_BUTTON_A, true))
	if photo.shots != 0:
		fails.append("IN-03 the A that opened Photo must not also shoot")
	_button(JOY_BUTTON_A, false)
	photo._unhandled_input(_press(JOY_BUTTON_A, false))
	photo._unhandled_input(_press(JOY_BUTTON_A, true))
	if photo.shots != 1:
		fails.append("IN-03 A after release must take one photo")
	var zoom: float = photo.zoom
	photo._unhandled_input(_press(JOY_BUTTON_DPAD_UP, true))
	if photo.zoom >= zoom:
		fails.append("IN-03 D-pad up must zoom in on Photo")
	var yaw: float = photo.yaw
	_axis(JOY_AXIS_LEFT_X, 0.8)
	photo._process(0.1)
	_axis(JOY_AXIS_LEFT_X, 0.0)
	if is_equal_approx(yaw, photo.yaw):
		fails.append("IN-03 the left stick must orbit Photo")
	photo.close()
	photo.free()
	await process_frame


func _venue_cards(hud: CanvasLayer) -> void:
	var game := PadGame.new()
	game._started = true
	game.hud = hud
	root.add_child(game)
	var activity := ResultActivity.new()
	game.add_child(activity)
	activity.hud = hud
	activity.phase = Activity.Phase.RUN
	game.activities.list.append(activity)
	activity.show_card(["META", "FINISH"], ["", ""], PackedStringArray(["REMATCH", "QUIT"]))
	await process_frame
	_button(JOY_BUTTON_X, true)
	_button(JOY_BUTTON_X, false)
	if activity.picked != 1 or hud.card_showing():
		fails.append("S2-8 X must choose QUIT on a visible two-button result card")
	activity.picked = -1
	activity.show_card(["OK", "OK"], ["", ""], PackedStringArray(["OK"]))
	await process_frame
	_button(JOY_BUTTON_X, true)
	_button(JOY_BUTTON_X, false)
	if activity.picked >= 0 or not hud.card_is(activity):
		fails.append("S2-8 X must leave a single-button card alone")
	activity.close_card()
	activity.show_side_card(["META", "FINISH"], ["", ""], PackedStringArray(["AGAIN", "FLY", "OK"]))
	await process_frame
	for i in 2:
		_button(JOY_BUTTON_DPAD_DOWN, true)
		_button(JOY_BUTTON_DPAD_DOWN, false)
	_button(JOY_BUTTON_A, true)
	_button(JOY_BUTTON_A, false)
	if activity.picked != 2:
		fails.append("CH-02 D-pad twice and A must choose the third button on a side card")
	activity.close_card()
	game.drive_commands.clear()
	var rave := Rave.new()
	game.add_child(rave)
	rave.set_process(false)
	rave.hud = hud
	rave.phase = Activity.Phase.RUN
	rave.stage = Rave.Stage.DOOR
	var question := [["Kto gra?", "Who is playing?"], [["Jeden", "One"], ["Dwa", "Two"], ["Trzy", "Three"]], 2]
	rave.quiz = [question, question]
	rave._ask()
	await process_frame
	_button(JOY_BUTTON_DPAD_DOWN, true)
	_button(JOY_BUTTON_DPAD_DOWN, false)
	_button(JOY_BUTTON_DPAD_DOWN, true)
	_button(JOY_BUTTON_DPAD_DOWN, false)
	if hud._card_pad_index != 2 or not game.drive_commands.is_empty():
		fails.append("S3-48 the bouncer's modal must use two D-pad presses to select the third choice")
	_button(JOY_BUTTON_A, true)
	_button(JOY_BUTTON_A, false)
	if rave.quiz_right != 1 or rave.quiz_i != 1 or hud._card_pad_index != -1:
		fails.append("S3-48 A must answer the highlighted choice and the new question must reset selection")
	hud._card_pad_input(_press(JOY_BUTTON_DPAD_DOWN, true))
	hud.show_call("Check", "", Color.WHITE, "", "", PackedStringArray(["ANSWER"]))
	hud.own_card(activity)
	await process_frame
	if hud.press_card_selection() or hud._card_pad_input(_press(JOY_BUTTON_DPAD_DOWN, true)) or hud.press_card_secondary():
		fails.append("S3-48 a call replacing the bouncer card must take input only for its own button")
	hud.hide_card()
	rave.close_card()
	var rescue := Missions.new()
	game.add_child(rescue)
	rescue.set_process(false)
	rescue.hud = hud
	rescue.calls_held = func() -> bool: return false
	rescue.map = Fakes.FlatMap.new()
	rescue.add_child(rescue.map)
	rescue._beacon = Node3D.new()
	rescue.add_child(rescue._beacon)
	rescue._pickup = Missions.Beacon.new()
	rescue._dropoff = Missions.Beacon.new()
	for beacon: Node3D in [rescue._pickup, rescue._dropoff]:
		rescue.add_child(beacon)
		beacon.setup(Color.WHITE, Color.BLACK)
	rescue._mission = {"short": "Check", "pos": Vector3.ZERO, "heli": false,
			"hospital": {"name": "Hospital", "pos": Vector3.RIGHT}}
	game.activities.list.append(rescue)
	rescue._finish("done")
	await process_frame
	_button(JOY_BUTTON_X, true)
	_button(JOY_BUTTON_X, false)
	if rescue.state != Missions.State.CLOSED or hud.card_showing():
		fails.append("S3-49 X on rescue success must return to FREE ROAM")
	rescue.accept()
	rescue._time_left = 0.01
	rescue.tick(0.02, Vector3.ZERO, 30.0, false)
	await process_frame
	if rescue.state != Missions.State.RESULT or not hud.card_is(rescue):
		fails.append("S3-48 the moving rescue must time out with its result card up")
	for button: JoyButton in [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT]:
		_button(button, true)
		_button(button, false)
	if game.drive_commands != ["zoom_in", "zoom_out", "flash", "radio"] or hud._card_pad_index != -1:
		fails.append("S3-48 the rescue result must leave D-pad driving commands available")
	_axis(JOY_AXIS_LEFT_X, -1.0)
	_button(JOY_BUTTON_A, true)
	_button(JOY_BUTTON_A, false)
	_axis(JOY_AXIS_LEFT_X, 0.0)
	if rescue.state != Missions.State.PICKUP or hud.card_showing():
		fails.append("S3-48 a steering flick while moving must leave A on TRY AGAIN")
	game.free()


## A starts the chair race, the stick steers, X kicks and B leaves.
func _chairs() -> void:
	var lobby := ChairLobby.new()
	var race := ChairMatch.new()
	root.add_child(lobby)
	root.add_child(race)
	lobby.race_pressed.connect(func(league: String) -> void:
		lobby.hide_all()
		race.league = league
		race.start(1))
	lobby.show_lobby({"league": "staz", "open": PackedStringArray(["staz", "etat"])})
	_button(JOY_BUTTON_DPAD_RIGHT, true)
	_button(JOY_BUTTON_DPAD_RIGHT, false)
	_button(JOY_BUTTON_A, true)
	_button(JOY_BUTTON_A, false)
	if not race.inside or race.league != "etat":
		fails.append("S2-9 the pad must select an open league and start its race")
	else:
		_axis(JOY_AXIS_LEFT_X, 0.8)
		_button(JOY_BUTTON_X, true)
		race._feed()
		if race.sim.in_steer[0] <= 0.0 or not race.sim.in_kick[0]:
			fails.append("S2-9 the chair must read the stick and X during the race")
		_button(JOY_BUTTON_X, false)
		race._feed()
		if race.sim.in_kick[0]:
			fails.append("S2-9 releasing X must release the kick")
		_axis(JOY_AXIS_LEFT_X, 0.0)
		_button(JOY_BUTTON_B, true)
		_button(JOY_BUTTON_B, false)
		if race.inside:
			fails.append("S2-9 B must leave the chair race")
	lobby.free()
	race.free()


## The lounge uses the same buttons for pad focus, timing the coal and holding a draw.
func _lounge(hud: CanvasLayer) -> void:
	var lounge := Lounge.new()
	lounge.hud = hud
	root.add_child(lounge)
	lounge.enter(lounge, {})
	lounge.set_process(false)
	lounge._ask_door(0)
	await process_frame
	_button(JOY_BUTTON_A, true)
	_button(JOY_BUTTON_A, false)
	if lounge.door_q != 1:
		fails.append("S3-50 A must answer the lounge's door question")
	lounge._set_step(Lounge.Step.COAL)
	await process_frame
	_button(JOY_BUTTON_A, true)
	_button(JOY_BUTTON_A, false)
	if lounge.step_now != Lounge.Step.DRAW:
		fails.append("S3-50 A must tap the lounge's coal button")
	_button(JOY_BUTTON_A, true)
	if not lounge._holding:
		fails.append("S3-50 holding A must start drawing smoke")
	_button(JOY_BUTTON_A, false)
	if lounge._holding or lounge.step_now != Lounge.Step.RESULT:
		fails.append("S3-50 releasing A must finish the draw and show the result")
	await process_frame
	_button(JOY_BUTTON_B, true)
	_button(JOY_BUTTON_B, false)
	if lounge.inside:
		fails.append("S3-50 B must leave the lounge")
	lounge.free()


## Back leaves each club layer in turn, and the room can also be left via its focused button.
func _club(hud: CanvasLayer) -> void:
	var club := Club.new()
	club.hud = hud
	root.add_child(club)
	club.set_process(false)
	for by_button: bool in [false, true]:
		club.enter(club, "Smoła", "Smoła", -1)
		await process_frame
		_button(JOY_BUTTON_B, true)
		_button(JOY_BUTTON_B, false)
		if not club.inside or club._night_on:
			fails.append("ACT-01: the first B must close Do świtu and leave the room open")
		if by_button:
			_button(JOY_BUTTON_DPAD_RIGHT, true)
			_button(JOY_BUTTON_DPAD_RIGHT, false)
			var focused := root.gui_get_focus_owner()
			if not focused is Button or not club._ui.is_ancestor_of(focused):
				fails.append("ACT-01: the D-pad must focus a club button")
		var leave_button := JOY_BUTTON_A if by_button else JOY_BUTTON_B
		_button(leave_button, true)
		_button(leave_button, false)
		await process_frame
		if club.inside:
			fails.append("ACT-01: the pad must leave the club room via %s" % ("WYJDŹ" if by_button else "B"))
			club.leave()
	club.free()


## P15: the pad's A presses the context button (hud.gd `press_pill`, main.gd `_primary`).
func _context(hud: CanvasLayer) -> void:
	Gamepad.family = Gamepad.XBOX
	var got: Array[String] = []
	var calls := [0]
	hud.context_pressed.connect(func(o: String) -> void: got.append(o))
	hud.pill_pressed.connect(func() -> void: calls[0] += 1)
	var pill: Button = hud.get("_pill")
	var top := pill.get_child(0).get_child(0) as Label
	hud.hide_pill()
	if hud.press_pill() or not got.is_empty():
		fails.append("P15 A pressed a context button that was not up (%s)" % [got])
	hud.set_pad_mode(false, false)
	hud.show_pill("KASETA", "time tape", "tape")
	if top.text.begins_with("A · "):
		fails.append("P15 the pill names the pad's A without a pad: \"%s\"" % top.text)
	hud.set_pad_mode(true, false)
	if not top.text.begins_with("A · "):
		fails.append("P15 the pad took over and the pill doesn't name A: \"%s\"" % top.text)
	if not hud.press_pill() or got != ["tape"] or calls[0] != 0:
		fails.append("P15 A on KASETA: presses %s, rescue presses %d" % [got, calls[0]])
	hud.show_pill("WEZWANIE", "rescue call", "call")
	if not top.text.begins_with("A · "):
		fails.append("P15 a new pill in pad mode doesn't name A: \"%s\"" % top.text)
	hud.press_pill()
	if got != ["tape", "call"] or calls[0] != 1:
		fails.append("P15 A on WEZWANIE: presses %s, rescue presses %d" % [got, calls[0]])
	hud.set_pad_mode(false, false)
	if top.text.begins_with("A · "):
		fails.append("P15 a finger took over and the pill still names A: \"%s\"" % top.text)
	hud.hide_pill()
	# P16: the nitro's tank stays on screen while the pad hides the pedals.
	hud.set_nitro(true, 0.5)
	hud.set_pad_mode(true, false)
	var rects: Array = hud._pedal_rects()
	var nc: Vector2 = hud._nitro_centre()
	if rects.size() != 1 or not (rects[0] as Rect2).has_point(nc):
		fails.append("P16 pad mode with the nitro: pedal rects %s, the disc at %s" % [rects, nc])
	hud.set_nitro(false, 1.0)
	if not hud._pedal_rects().is_empty():
		fails.append("P16 pad mode without the nitro keeps %s" % [hud._pedal_rects()])
	hud.set_pad_mode(false, false)
	hud.set_nitro(true, 1.0)
	if hud._pedal_rects().size() < 2:  # BRAKE and the nitro (the touch horn is gone, F 2026-11-10)
		fails.append("P16 a finger back: only %d pedal rects" % hud._pedal_rects().size())
	hud.set_nitro(false, 1.0)
	# P17, Mac step 1 (mac_mode.gd): a key hides the touch pads like the pad does, names M on the
	# pill and Shift under the nitro's tank; a click brings them back; the pad takes over from it.
	hud.set_keys_mode(true, false)
	hud.show_pill("KASETA", "time tape", "tape")
	if not hud.touch_off or not top.text.begins_with("M · "):
		fails.append("P17 keys mode: touch_off %s, pill \"%s\"" % [hud.touch_off, top.text])
	hud.set_nitro(true, 0.5)
	if hud._pedal_rects().size() != 1:
		fails.append("P17 keys mode with the nitro: pedal rects %s" % [hud._pedal_rects()])
	var click := InputEventMouseButton.new()
	click.pressed = true
	click.button_index = MOUSE_BUTTON_LEFT
	for control: Control in [hud._gear, hud._phone_button, hud._vehicle_button, hud._minimap]:
		var was_visible := control.visible
		control.show()
		click.position = control.get_global_rect().get_center()
		hud.set_keys_mode(true, false)
		hud._input(click)
		if not hud.keys_mode or not hud.touch_off:
			fails.append("MAC: a click on %s brought the touch pads back" % control.name)
		control.visible = was_visible
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	touch.position = hud._gear.get_global_rect().get_center()
	hud.set_keys_mode(true, false)
	hud._input(touch)
	if not hud.keys_mode:
		fails.append("MAC: a tap on Settings brought the touch pads back")
	touch.pressed = false
	hud._input(touch)
	var container := Control.new()
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(container)
	var extra := Button.new()
	extra.position = hud._safe.get_center()
	extra.size = Vector2(24.0, 24.0)
	container.add_child(extra)
	click.position = extra.get_global_rect().get_center()
	hud.set_keys_mode(true, false)
	hud._input(click)
	if not hud.keys_mode:
		fails.append("MAC: a click on a nested HUD button brought the touch pads back")
	container.free()
	hud.set_keys_mode(true, false)
	click.position = hud._safe.get_center()
	hud._input(click)
	if hud.keys_mode or hud.touch_off or top.text.begins_with("M · "):
		fails.append("P17 a click did not bring the pads back: keys %s, touch_off %s, pill \"%s\"" % [hud.keys_mode, hud.touch_off, top.text])
	hud.set_keys_mode(true, false)
	hud.set_pad_mode(true, false)
	if hud.keys_mode or not top.text.begins_with("A · "):
		fails.append("P17 the pad did not take over from the keys: \"%s\"" % top.text)
	hud.set_pad_mode(false, false)
	hud.set_nitro(false, 1.0)
	hud.hide_pill()
	if not FileAccess.get_file_as_string("res://scripts/main.gd").contains("hud.set_keys_mode(true, flags.no_touch)"):
		fails.append("P17 main.gd _note_pad no longer turns keys mode on")
	# main.gd: A answers a card first, then the context button, then the rescue line's own A.
	var main_text := FileAccess.get_file_as_string("res://scripts/main.gd")
	var body := main_text.substr(main_text.find("func _primary("), 700)
	var cards := body.find("activities.primary()")
	var pill_at := body.find("hud.press_pill()")
	if cards < 0 or pill_at < cards:
		fails.append("P15 main.gd _primary doesn't press the context button after the cards")


## A canceled finger releases the HUD's stick without becoming a tap.
func _canceled_finger(hud: CanvasLayer) -> void:
	hud.show()
	await process_frame
	var taps: Array[Vector2] = []
	var count := func(p: Vector2) -> void: taps.append(p)
	hud.tapped.connect(count)
	for canceled: bool in [true, false]:
		for down: bool in [true, false]:
			var e := InputEventScreenTouch.new()
			e.index = 3
			e.position = hud._screen * Vector2(0.2, 0.62)
			e.pressed = down
			e.canceled = canceled and not down
			Input.parse_input_event(e)
			Input.flush_buffered_events()
			if hud._stick_index != (3 if down else -1):
				fails.append("the HUD stick did not follow the finger (down %s, canceled %s)" % [down, canceled])
		if taps.size() != (0 if canceled else 1):
			fails.append("a HUD touch with canceled = %s gave %d taps" % [canceled, taps.size()])
	hud.tapped.disconnect(count)


## P14: the button faces per pad family.
func _glyphs() -> void:
	var names := {
		"DualSense Wireless Controller": Gamepad.PLAYSTATION, "DUALSHOCK 4 Wireless Controller": Gamepad.PLAYSTATION,
		"PS4 Controller": Gamepad.PLAYSTATION, "Sony Interactive Entertainment Wireless Controller": Gamepad.PLAYSTATION,
		"Pro Controller": Gamepad.NINTENDO, "Nintendo Switch Pro Controller": Gamepad.NINTENDO, "Joy-Con (L/R)": Gamepad.NINTENDO,
		"Xbox Wireless Controller": Gamepad.XBOX, "Backbone One": Gamepad.XBOX, "": Gamepad.XBOX,
	}
	for n: String in names:
		if Gamepad.family_of(n) != names[n]:
			fails.append("P14 \"%s\" read as %s, not %s" % [n, Gamepad.family_of(n), names[n]])
	for fam: String in Gamepad.FACES:
		for token: String in Gamepad.FACES[Gamepad.XBOX]:
			if not (Gamepad.FACES[fam] as Dictionary).has(token):
				fails.append("P14 %s has no face for {%s}" % [fam, token])
	var lang0 := Lang.code
	var want := [
		[Gamepad.XBOX, Lang.EN, "Hold {a} · {rt} / {lt} · {y}", "Hold A · RT / LT · Y"],
		[Gamepad.PLAYSTATION, Lang.EN, "Hold {a} · {rt} / {lt} · {y}", "Hold × · R2 / L2 · Triangle"],
		[Gamepad.PLAYSTATION, Lang.PL, "{x}: AUTO · {y}: bierz", "kwadrat: AUTO · trójkąt: bierz"],
		[Gamepad.NINTENDO, Lang.EN, "{a} {b} {x} {y} {lb} / {rb}", "B A Y X L / R"],
	]
	for w: Array in want:
		Gamepad.family = w[0]
		Lang.code = w[1]
		if Gamepad.fmt(w[2]) != w[3]:
			fails.append("P14 %s/%s: \"%s\" -> \"%s\", want \"%s\"" % [w[0], w[1], w[2], Gamepad.fmt(w[2]), w[3]])
	Lang.code = lang0
	Gamepad.family = Gamepad.XBOX
	# The source: every token known, no bare trigger / shoulder names in a hint.
	var token_re := RegEx.create_from_string("\\{([a-z0-9]+)\\}")
	var bare_re := RegEx.create_from_string("\"[^\"]*\\b(RT|LT|LB|RB) / (RT|LT|LB|RB)\\b[^\"]*\"")
	for f in DirAccess.get_files_at("res://scripts/"):
		if not f.ends_with(".gd") or f == "gamepad.gd":
			continue
		var text := FileAccess.get_file_as_string("res://scripts/" + f)
		for line in text.split("\n"):
			if line.strip_edges().begins_with("#"):
				continue
			if line.contains("Gamepad.fmt("):
				for m in token_re.search_all(line):
					if not (Gamepad.FACES[Gamepad.XBOX] as Dictionary).has(m.get_string(1)):
						fails.append("P14 %s: unknown token {%s}" % [f, m.get_string(1)])
			if bare_re.search(line) != null:
				fails.append("P14 %s names pad buttons outside Gamepad.fmt: %s" % [f, line.strip_edges().left(80)])


func _finish() -> void:
	print("gamepad: %d buttons, stick dead zone %.2f, trigger %.2f" % [Gamepad.BUTTONS.size(), Gamepad.DEAD, Gamepad.TRIGGER])
	for f in fails:
		print("  FAIL ", f)
	print("check_gamepad: %s" % ("OK" if fails.is_empty() else "FAIL (%d)" % fails.size()))
	quit(0 if fails.is_empty() else 1)


func _axis(axis: JoyAxis, value: float) -> void:
	var m := InputEventJoypadMotion.new()
	m.device = 0
	m.axis = axis
	m.axis_value = value
	Input.parse_input_event(m)
	Input.flush_buffered_events()


func _motion(axis: JoyAxis, value: float) -> InputEventJoypadMotion:
	var m := InputEventJoypadMotion.new()
	m.device = 0
	m.axis = axis
	m.axis_value = value
	return m


func _button(button: JoyButton, pressed: bool) -> void:
	Input.parse_input_event(_press(button, pressed))
	Input.flush_buffered_events()


func _press(button: int, pressed: bool) -> InputEventJoypadButton:
	var b := InputEventJoypadButton.new()
	b.device = 0
	b.button_index = button as JoyButton
	b.pressed = pressed
	return b


## Only what drive_controls.gd sets.
func _fake_car() -> Node:
	var src := GDScript.new()
	src.source_code = "extends Node\nvar target_dir := Vector3.ZERO\nvar steer := 0.0\nvar throttle := 0.0\nvar braking := false\n"
	src.reload()
	var n := Node.new()
	n.set_script(src)
	return n
