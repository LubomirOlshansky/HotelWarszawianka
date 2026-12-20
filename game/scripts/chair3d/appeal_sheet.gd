extends Control
## Circle Back's Form 38A (index.html `appealDialog`, main.js `appeal`, ref 41370c6): over the menu, your
## nickname and a colleague's CB1 code, then APPEAL NOW (or SET MY TIME with no code); over an Appeal's card,
## the code of your lap to copy and send to whoever you choose (nothing is sent by the game). From the menu
## it also switches the cup's rivals between Standard and Two challengers (sim `duel`). Drawn like the menu's
## HR file; the two fields are LineEdits (the phone's keyboard). Presses go to `view` (floor.gd):
## `appeal_go(name, goal)`, `set_duel(on)`, `sheet_closed()`.

const Words := preload("res://scripts/chair3d/words.gd")
const ScreenPoints := preload("res://scripts/screen_points.gd")
const Appeal := preload("res://scripts/chair3d/appeal.gd")
const INK := Color("#07392f")
const DEEP := Color("#062c25")
const MUTED := Color("#48665b")
const PAPER := Color("#fff9e8")
const RED := Color("#b1382d")
const REF_H := 390.0

var view: Node
## "menu" (enter a code, set a time) or "review" (an Appeal's card: the code to send).
var from := "menu"
## The finished Appeal: {time, splits, goal}; {} from the menu.
var lap := {}
var alias := "Applicant"
var duel := false
var _name: LineEdit
var _code: LineEdit
var _notice := ""
var _hits := {}
var _k := 1.0
var _serif: SystemFont
var _sans: Font
var _bold: Font


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_serif = SystemFont.new()
	_serif.font_names = PackedStringArray(["Georgia", "Noto Serif", "Times New Roman", "serif"])
	_serif.font_weight = 700
	_sans = load("res://fonts/ui/IBMPlexSans-Medium.ttf")
	_bold = load("res://fonts/ui/IBMPlexSans-SemiBold.ttf")
	_name = _field(36)
	_code = _field(240)
	_code.placeholder_text = "CB1-…"
	_name.text_changed.connect(func(_t: String) -> void: queue_redraw())
	_code.text_changed.connect(func(_t: String) -> void: queue_redraw())
	resized.connect(queue_redraw)


func _field(max_len: int) -> LineEdit:
	var e := LineEdit.new()
	e.max_length = max_len
	e.context_menu_enabled = true
	e.virtual_keyboard_enabled = true
	var box := StyleBoxFlat.new()
	box.bg_color = Color.WHITE
	box.border_color = Color(INK, .5)
	box.set_border_width_all(1)
	box.set_content_margin_all(6)
	e.add_theme_stylebox_override("normal", box)
	e.add_theme_stylebox_override("focus", box)
	e.add_theme_color_override("font_color", INK)
	e.add_theme_color_override("font_placeholder_color", Color(MUTED, .7))
	add_child(e)
	return e


## Opens over the menu (`lap` empty) or an Appeal's card (`lap` = its time, splits and goal).
func show_for(name: String, with_lap: Dictionary, alias_name: String, duel_on: bool) -> void:
	lap = with_lap
	from = "review" if not lap.is_empty() else "menu"
	alias = alias_name
	duel = duel_on
	_name.text = name
	_name.placeholder_text = alias
	_code.editable = from == "menu"
	_code.text = Appeal.code_for(name if name != "" else alias, float(lap.get("time", 0.0)), lap.get("splits", [])) if from == "review" else ""
	_notice = ""
	visible = true
	queue_redraw()


func _rival() -> Dictionary:
	return lap.get("goal", {}) if from == "review" else Appeal.read_code(_code.text)


func _draw() -> void:
	var safe: Rect2 = ScreenPoints.measure(size)["safe"]
	_k = minf(safe.size.y / REF_H, safe.size.x / 400.0)
	_hits.clear()
	if _k <= 0.0:
		return
	var k := _k
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.13, 0.11, .55))
	var sheet := Rect2(safe.get_center().x - 190 * k, safe.position.y + 16 * k, 380 * k, 340 * k)
	draw_rect(sheet, PAPER)
	draw_rect(Rect2(sheet.position, Vector2(sheet.size.x, 4 * k)), DEEP)
	var x := sheet.position.x + 18 * k
	var right := sheet.end.x - 18 * k
	var w := right - x
	var y := sheet.position.y + 22 * k
	_text("GOLDMEN SNACKS  /  " + Words.w("form_38a"), Vector2(x, y), 8, MUTED, _bold)
	var close := Rect2(right - 22 * k, sheet.position.y + 8 * k, 22 * k, 22 * k)
	_text("×", close.position + Vector2(5, 17) * k, 18, INK, _bold)
	_hits["close"] = close
	var rival := _rival()
	var review := from == "review"
	var bad := not review and _code.text.strip_edges() != "" and rival.is_empty()
	var invalid := not review and _name.text.strip_edges() != "" and Appeal.nickname(_name.text) == ""
	y += 30 * k
	var head := (Words.w("appeal_reviewed") if not rival.is_empty() else Words.w("benchmark_filed")) if review \
		else (Words.w("s_got_your_promotion") % str(rival["name"]) if not rival.is_empty() else Words.w("one_lap_to_appeal"))
	_text(head, Vector2(x, y), 19, INK, _serif, w)
	y += 20 * k
	var reason := Appeal.verdict(roundi(float(lap.get("time", 0.0)) * 1000.0), rival) if review \
		else Words.w("beat_the_benchmark" if not rival.is_empty() else "set_a_time_and_challenge")
	_text(reason, Vector2(x, y), 10, INK, _sans, w)
	y += 34 * k
	var bench := _clock(float(lap.get("time", 0.0))) if review else (_clock(int(rival["ms"]) / 1000.0) if not rival.is_empty() else "WARSZAWA  /  396 M")
	_text(bench, Vector2(x, y), 24, DEEP, _bold, w)
	y += 16 * k
	draw_multiline_string(_sans, Vector2(x, y), Words.w("appeal_rules"), HORIZONTAL_ALIGNMENT_LEFT, w, int(8 * k), 2, MUTED)
	y += 26 * k
	if not review:
		_text(Words.w("your_nickname"), Vector2(x, y), 8, INK, _bold)
		_place(_name, Rect2(x, y + 4 * k, w, 24 * k))
		y += 40 * k
	else:
		_name.visible = false
	_text(Words.w("code_for_a_colleague") if review else Words.w("have_a_challenge_code"), Vector2(x, y), 8, INK, _bold)
	_place(_code, Rect2(x, y + 4 * k, w, 24 * k))
	y += 40 * k
	var notice := _notice
	if notice == "":
		notice = Words.w("use_a_nickname") if invalid else (Words.w("code_does_not_match") if bad else (Words.w("share_only_with") if review else ""))
	_text(notice, Vector2(x, y), 9, RED, _bold, w)
	y += 10 * k
	var go := Rect2(x, y, w * (.5 if review else 1.0) - (3 * k if review else 0.0), 34 * k)
	var label := Words.w("race_again") if review else (Words.w("appeal_now") if not rival.is_empty() else Words.w("set_my_time"))
	_button(go, label + "  ›", DEEP if not (bad or invalid) else Color(DEEP, .35), PAPER, "go" if not (bad or invalid) else "")
	if review:
		_button(Rect2(x + w * .5 + 3 * k, y, w * .5 - 3 * k, 34 * k), Words.w("copy_challenge_code"), PAPER, INK, "copy", true)
	else:
		var rules := Rect2(x, y + 40 * k, w, 22 * k)
		_text(Words.w("cup_rivals") + "   ·   " + Words.w("two_challengers" if duel else "standard") + "   ↔",
				Vector2(rules.position.x, rules.position.y + 15 * k), 9, INK, _bold, w)
		_hits["duel"] = rules


func _place(e: LineEdit, r: Rect2) -> void:
	e.visible = true
	e.position = r.position
	e.size = r.size
	e.add_theme_font_size_override("font_size", int(11 * _k))


func _button(r: Rect2, label: String, bg: Color, fg: Color, action: String, line := false) -> void:
	draw_rect(r, bg)
	if line:
		draw_rect(r, Color(INK, .45), false, maxf(1.0, _k))
	draw_string(_bold, Vector2(r.position.x, r.get_center().y + 5 * _k), label, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, int(12 * _k), fg)
	if action != "":
		_hits[action] = r


func _text(t: String, at: Vector2, px: int, c: Color, f: Font, width := -1.0) -> void:
	draw_string(f, at, t, HORIZONTAL_ALIGNMENT_LEFT, width, int(px * _k), c)


static func _clock(t: float) -> String:
	var ms := int(round(t * 1000.0))
	return "%d:%02d.%03d" % [ms / 60000, (ms / 1000) % 60, ms % 1000]


func _gui_input(ev: InputEvent) -> void:
	var at := Vector2.INF
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		at = ev.position
	elif ev is InputEventScreenTouch and ev.pressed and not ProjectSettings.get_setting("input_devices/pointing/emulate_mouse_from_touch", true):
		at = ev.position
	if at == Vector2.INF:
		return
	for action: String in _hits:
		if (_hits[action] as Rect2).has_point(at):
			accept_event()
			press(action)
			return


## A press by name (also the tests'): close, go, copy, duel.
func press(action: String) -> void:
	match action:
		"close":
			visible = false
			if view != null:
				view.sheet_closed()
		"duel":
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
