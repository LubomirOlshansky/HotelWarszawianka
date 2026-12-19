extends CanvasLayer
## "How do we play?" at a padel court: the pixel match or the 3D one, each with its picture, over the
## waiting city (F's spec, 2026-12-17). padel_door.gd shows it before every fresh match. Touch, keys and
## the pad all work; ✕, Esc and B go back without starting anything.

signal picked(mode: StringName)
signal cancelled

const Lang := preload("res://scripts/lang.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const ScreenPoints := preload("res://scripts/screen_points.gd")
const MODES: Array[StringName] = [&"pixel", &"3d"]
const PICTURE := "res://art/padel3d/pick_%s_%s.jpg"
const CARD_W := 270.0

var venue: StringName = &"deska"
## The mode played last: its card has the gold edge and the focus.
var last: StringName = &"pixel"
var cards: Array[Button] = []
var close: Button
var _root: Control
var _wait: Label
var _done := false
## The choice is made and the court is loading: only Back still answers.
var _waiting := false


func _ready() -> void:
	layer = 29
	_build()
	get_viewport().size_changed.connect(_build)


func _build() -> void:
	if _root != null:
		remove_child(_root)
		_root.queue_free()
	cards.clear()
	var size := get_viewport().get_visible_rect().size
	var at := ScreenPoints.measure(size)
	var safe: Rect2 = at["safe"]
	# Both cards, the gap and the sheet's padding fit the narrowest phone; a short screen shrinks them too.
	var pt: float = minf(float(at["pt"]), minf(safe.size.x / (2.0 * CARD_W + 60.0), safe.size.y / 314.0))
	_root = ColorRect.new()
	(_root as ColorRect).color = UiKit.GAME_SCRIM
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.theme = UiKit.theme(pt)
	add_child(_root)
	var sheet := PanelContainer.new()
	sheet.add_theme_stylebox_override("panel", _padding(pt))
	sheet.draw.connect(func() -> void: UiKit.draw_sheet(sheet, sheet.size, pt))
	_root.add_child(sheet)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", UiKit.px(UiKit.PAD, pt))
	sheet.add_child(rows)
	var top := HBoxContainer.new()
	rows.add_child(top)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_theme_constant_override("separation", 0)
	top.add_child(words)
	var kicker := _label("WTS DESKA" if venue == &"deska" else "PALETY PADEL", "label", pt)
	kicker.add_theme_color_override("font_color", UiKit.SUB)
	kicker.add_theme_font_override("font", UiKit.caps_font(700, UiKit.TRACKING, pt))
	words.add_child(kicker)
	# The screen's title: ink, T_SCREEN, capitals with the title tracking (docs/design/ui-kit.md, 6).
	var headline := _label(Lang.pick("Jak gramy?", "How do we play?"), "body", pt)
	headline.uppercase = true
	headline.add_theme_font_override("font", UiKit.caps_font(600, UiKit.TITLE_TRACKING, pt))
	headline.add_theme_font_size_override("font_size", UiKit.px(UiKit.T_SCREEN, pt))
	words.add_child(headline)
	close = UiKit.icon_button("close", pt)
	close.focus_mode = Control.FOCUS_ALL
	close.pressed.connect(_back)
	top.add_child(close)
	var pair := HBoxContainer.new()
	pair.add_theme_constant_override("separation", UiKit.px(UiKit.PAD, pt))
	rows.add_child(pair)
	for mode in MODES:
		pair.add_child(_card(mode, pt))
	_wait = _label(Lang.pick("Otwieramy kort...", "Opening the court..."), "body", pt)
	_wait.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_wait.set_anchors_preset(Control.PRESET_FULL_RECT)
	_wait.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_wait.visible = false
	_root.add_child(_wait)
	var want := sheet.get_combined_minimum_size()
	sheet.position = (safe.position + (safe.size - want) * 0.5).round()
	sheet.size = want
	for i in 2:
		cards[i].focus_neighbor_left = cards[0].get_path()
		cards[i].focus_neighbor_right = cards[1].get_path()
		cards[i].focus_neighbor_top = close.get_path()
	close.focus_neighbor_bottom = cards[1].get_path()
	cards[maxi(MODES.find(last), 0)].grab_focus.call_deferred()


func _padding(pt: float) -> StyleBoxEmpty:
	var s := StyleBoxEmpty.new()
	s.set_content_margin_all(UiKit.R_SHEET * pt)
	return s


func _label(text: String, role: String, pt: float) -> Label:
	var l := Label.new()
	l.text = text
	UiKit.style_label(l, role, pt)
	return l


func _card(mode: StringName, pt: float) -> Button:
	var b := Button.new()
	b.name = "pick_%s" % mode
	UiKit.style_button(b, UiKit.Kind.SELECTED if mode == last else UiKit.Kind.SECONDARY, pt, UiKit.T_BODY, UiKit.R_CARD, true)
	b.custom_minimum_size = Vector2(CARD_W, CARD_W * 9.0 / 16.0 + 46.0) * pt
	b.pressed.connect(_take.bind(mode))
	cards.append(b)
	var inside := VBoxContainer.new()
	inside.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, UiKit.px(UiKit.INSET, pt))
	inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inside.add_theme_constant_override("separation", 0)
	b.add_child(inside)
	var picture := TextureRect.new()
	picture.texture = load(PICTURE % [venue, mode])
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	picture.size_flags_vertical = Control.SIZE_EXPAND_FILL
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inside.add_child(picture)
	var name_l := _label(Lang.pick("PIKSEL", "PIXEL") if mode == &"pixel" else "3D", "body", pt)
	UiKit.style_label(name_l, "body", pt, UiKit.T_NAME)
	name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_l.custom_minimum_size.y = 38.0 * pt
	inside.add_child(name_l)
	return b


## The picture of the court that is loading stays a moment: the choice is made, nothing else answers.
func wait_for_court() -> void:
	_done = true
	_waiting = true
	for c in _root.get_children():
		(c as CanvasItem).visible = c == _wait
	(_root as ColorRect).color = UiKit.SOLID


func _take(mode: StringName) -> void:
	if _done:
		return
	_done = true
	picked.emit(mode)


## Back before a choice, or while the court loads (the door stops waiting and nothing is played).
func _back() -> void:
	if _done and not _waiting:
		return
	_done = true
	_waiting = false
	cancelled.emit()


func _input(event: InputEvent) -> void:
	if (not _done or _waiting) and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_back()


## The city under the sheet gets no key, button or drag while the choice is open.
func _unhandled_input(_event: InputEvent) -> void:
	get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_back()
