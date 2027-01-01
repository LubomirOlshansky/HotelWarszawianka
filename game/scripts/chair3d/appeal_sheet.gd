extends Control
## Circle Back's Form 38A (index.html `appealDialog`, main.js `appeal`, ref 41370c6): over the menu, your
## nickname and a colleague's CB1 code, then APPEAL NOW (or SET MY TIME with no code); over an Appeal's card,
## the code of your lap to copy and send to whoever you choose (nothing is sent by the game). From the menu
## it also switches the cup's rivals between Standard and Two challengers (sim `duel`). Drawn like the menu's
## HR file; the two fields are LineEdits (the phone's keyboard). Presses go to `view` (floor.gd):
## `appeal_go(name, goal)`, `set_duel(on)`, `sheet_closed()`.

const Words := preload("res://scripts/chair3d/words.gd")
const Appeal := preload("res://scripts/chair3d/appeal.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const Motion := preload("res://scripts/chair3d/motion.gd")
const Layout := preload("res://scripts/chair3d/layout.gd")

var view: Node
## "menu" (enter a code, set a time) or "review" (an Appeal's card: the code to send).
var from := "menu"
## The finished Appeal: {time, splits, goal}; {} from the menu.
var lap := {}
var alias := ""
var duel := false
var cup_controls := true
var layout := Layout.new()
var _name: LineEdit
var _code: LineEdit
var _notice := ""
var motion := Motion.new()
var focused := ""
var _hits: Dictionary[String, Rect2] = {}
var _field_pt := 0.0
var _field_scale := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_name = _field(36)
	_code = _field(240)
	_name.text_changed.connect(func(_t: String) -> void: queue_redraw())
	_code.text_changed.connect(func(_t: String) -> void: queue_redraw())
	_name.focus_entered.connect(func() -> void: focused = "name")
	_code.focus_entered.connect(func() -> void: focused = "code")
	resized.connect(queue_redraw)
	visibility_changed.connect(cancel_motion)


func _ready() -> void:
	UiKit.warm_fonts(self, [500, 600])


func _field(max_len: int) -> LineEdit:
	var e := LineEdit.new()
	e.max_length = max_len
	e.context_menu_enabled = true
	e.virtual_keyboard_enabled = true
	add_child(e)
	return e


## Opens over the menu (`lap` empty) or an Appeal's card (`lap` = its time, splits and goal).
func show_for(name: String, with_lap: Dictionary, alias_name: String, duel_on: bool, show_cup_controls := true) -> void:
	lap = with_lap
	from = "review" if not lap.is_empty() else "menu"
	alias = alias_name
	duel = duel_on
	cup_controls = show_cup_controls
	_name.text = name
	_name.placeholder_text = alias
	_name.visible = from != "review"
	_code.editable = from == "menu"
	_code.text = Appeal.code_for(name if name != "" else alias, float(lap.get("time", 0.0)), lap.get("splits", [])) if from == "review" else ""
	_notice = ""
	visible = true
	queue_redraw()


## Tab visits the text fields before the sheet's drawn buttons.
func focus_order() -> Array:
	var order: Array = []
	if _name.is_visible_in_tree():
		order.append("name")
	if _code.is_visible_in_tree():
		order.append("code")
	order.append_array(_hits.keys())
	return order


## A drawn button takes over the sheet's cursor and lets the text field go.
func focus_field(id: String) -> bool:
	if id == "name":
		_name.grab_focus()
		return true
	if id == "code":
		_code.grab_focus()
		return true
	_name.release_focus()
	_code.release_focus()
	return false


func _rival() -> Dictionary:
	return lap.get("goal", {}) if from == "review" else Appeal.read_code(_code.text)


func _draw() -> void:
	layout.update(size)
	var review := from == "review"
	var g := layout.appeal(review)
	var sheet := g["sheet"]
	var summary := g["summary"]
	var pt := layout.pt
	layout.menu_sheet(self, sheet)
	_hits.clear()
	var heading := Rect2(summary.position.x, sheet.position.y + 10 * pt,
		g["close"].position.x - summary.position.x - 8 * pt, 48 * pt)
	layout.label(self, heading, _bank().to_upper() + " / " + Words.w("form_38a"),
		UiKit.T_FINE, UiKit.SUB)
	_button(g, "close", "×")
	var rival := _rival()
	var bad := not review and _code.text.strip_edges() != "" and rival.is_empty()
	var invalid := not review and _name.text.strip_edges() != "" and Appeal.nickname(_name.text) == ""
	var head := Words.w("one_lap_to_appeal")
	if review:
		head = Words.w("benchmark_filed" if rival.is_empty() else "appeal_reviewed")
	elif not rival.is_empty():
		head = Words.w("s_got_your_promotion") % str(rival["name"])
	var reason := Appeal.verdict(roundi(float(lap.get("time", 0.0)) * 1000.0), rival) if review \
		else Words.w("beat_the_benchmark" if not rival.is_empty() else "set_a_time_and_challenge")
	var bench := Words.w("form_benchmark")
	if review or not rival.is_empty():
		bench = _clock(float(lap["time"]) if review else int(rival["ms"]) / 1000.0)
	_summary_line(summary, 0, 52, head, UiKit.T_SCREEN, 2)
	_summary_line(summary, 52, 45, reason, UiKit.T_META, 2)
	_summary_line(summary, 96, 26, bench, UiKit.T_SCREEN, 1)
	_summary_line(summary, 122, 73, Words.w("appeal_rules"), UiKit.T_META, 4, UiKit.SUB)

	_style_fields()
	_name.visible = not review
	if not review:
		_place(_name, g["name"], Words.w("your_nickname"))
	_code.placeholder_text = Words.w("form_code_placeholder")
	_place(_code, g["code"], Words.w("code_for_a_colleague" if review else "have_a_challenge_code"))
	var notice := _notice
	if notice.is_empty():
		notice = Words.w("use_a_nickname") if invalid else (Words.w("code_does_not_match") if bad else (Words.w("share_only_with") if review else ""))
	layout.label(self, g["notice"], notice, UiKit.T_META, UiKit.ALERT_TEXT, HORIZONTAL_ALIGNMENT_LEFT, 2)
	var label := Words.w("race_again") if review else Words.w("set_my_time" if rival.is_empty() else "appeal_now")
	_button(g, "go", label, true, not (bad or invalid))
	if review:
		_button(g, "copy", Words.w("copy_challenge_code"))
	elif cup_controls:
		_button(g, "duel", Words.w("cup_rivals") + " · " + Words.w("two_challengers" if duel else "standard"))


func _summary_line(r: Rect2, y: float, h: float, t: String, role: float, lines: int, ink := UiKit.INK) -> void:
	var pt := layout.pt
	layout.label(self, Rect2(r.position + Vector2(0, y * pt), Vector2(r.size.x, h * pt)),
		t, role, ink, HORIZONTAL_ALIGNMENT_LEFT, lines)


func _style_fields() -> void:
	if _field_pt == layout.pt and _field_scale == layout.text_scale:
		return
	_field_pt = layout.pt
	_field_scale = layout.text_scale
	for e: LineEdit in [_name, _code]:
		var box := UiKit.box(UiKit.RAISED, UiKit.EDGE, layout.pt, UiKit.R_SMALL)
		var focus := UiKit.box(UiKit.RAISED, UiKit.GOLD, layout.pt, UiKit.R_SMALL)
		focus.draw_center = false
		e.add_theme_stylebox_override("normal", box)
		e.add_theme_stylebox_override("read_only", box)
		e.add_theme_stylebox_override("focus", focus)
		e.add_theme_color_override("font_color", UiKit.INK)
		e.add_theme_color_override("font_uneditable_color", UiKit.SUB)
		e.add_theme_color_override("font_placeholder_color", UiKit.SUB)
		e.add_theme_font_override("font", UiKit.font_for())
		e.add_theme_font_size_override("font_size", UiKit.px(UiKit.T_META, layout.pt * layout.text_scale))


func _place(e: LineEdit, r: Rect2, title: String) -> void:
	var pt := layout.pt
	layout.label(self, Rect2(r.position - Vector2(0, 23 * pt), Vector2(r.size.x, 21 * pt)),
		title, UiKit.T_META, UiKit.SUB)
	e.position = r.position
	e.size = r.size


func _button(g: Dictionary[String, Rect2], action: String, label: String, primary := false, enabled := true) -> void:
	layout.button(self, g[action], label, primary, enabled, focused == action,
		motion.inset(action, view != null and view.motion_reduced()))
	if enabled:
		_hits[action] = g[action]


static func _clock(t: float) -> String:
	return Words.clock(t)


func cancel_motion() -> void:
	motion.clear()
	focused = ""
	queue_redraw()


func _process(dt: float) -> void:
	if visible and not motion.button.is_empty():
		motion.step(dt, view != null and view.motion_reduced())
		queue_redraw()


func _gui_input(ev: InputEvent) -> void:
	var was := motion.source
	var action := motion.pointer(ev, _hits)
	if not action.is_empty():
		activate(action)
	if not was.is_empty() or not motion.source.is_empty():
		accept_event()
		queue_redraw()


func activate(action: String) -> void:
	press(action)
	queue_redraw()


## A press by name (also the tests'): close, go, copy, duel.
func press(action: String) -> void:
	match action:
		"close":
			visible = false
			if view != null:
				view.sheet_closed()
		"duel":
			if from != "menu" or not cup_controls:
				return
			duel = not duel
			if view != null:
				view.set_duel(duel)
			queue_redraw()
		"copy":
			DisplayServer.clipboard_set(_code.text)
			_notice = Words.w("copied_choose_who")
			queue_redraw()
		"go":
			var name := Appeal.nickname(_name.text) if _name.text.strip_edges() != "" else Appeal.nickname(alias)
			var goal := _rival()
			visible = false
			if view != null:
				view.appeal_go(name, goal)


## The parody bank's name from chair_race.json `bank` (C9: the one place it is written).
func _bank() -> String:
	var pair: Array = preload("res://scripts/chair_sim.gd").table().get("bank", ["", ""])
	return preload("res://scripts/lang.gd").pick(str(pair[0]), str(pair[1]))
