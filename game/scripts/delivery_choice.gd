extends Control
## The first receipt's full-screen choice. The guide owns its lifetime and the mission handoffs.

signal picked(index: int)

const UiKit := preload("res://scripts/ui_kit.gd")
const Lang := preload("res://scripts/lang.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
const Gamepad := preload("res://scripts/gamepad.gd")
const ART := ["res://art/delivery_choice/kebabulo.png", "res://art/delivery_choice/boars.png"]
const BOARD := Vector2(1000, 450)
const DISMISS := 2
## The screen can open over the driving, with GAS under "JADĘ" (2027-01-01: a tapped pedal started the boars). A press
## counts only if it began after this many seconds without one, so a thumb still tapping the pedal picks nothing.
const GRACE := 1.0
const WAITING_ALPHA := 0.5

var safe_area: Callable
var _board: Control
var buttons: Array[Button] = []
## Seconds since the screen opened, or since the last press that came too soon.
var _quiet := 0.0


static func words(key: String) -> Array:
	return Dialogue.words("delivery_choice", key)


static func pay_text(zl: int) -> Array:
	var line := words("pay")
	return [str(line[0]) % zl, str(line[1]) % zl]


func open(zl: int) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var shade := ColorRect.new()
	shade.color = Color("#100d19", 0.79)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_board = Control.new()
	_board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_board)
	_board.size = BOARD
	_label(_board, Rect2(270, 3, 460, 53), "title", 36, 800, UiKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	_panel(Rect2(10, 62, 510, 378), 0, "")
	_panel(Rect2(548, 73, 442, 356), 1, _pick(pay_text(zl)))
	_button(_board, Rect2(796, 6, 194, 44), _pick(words("drive")), DISMISS, false)
	for i in buttons.size():
		buttons[i].focus_neighbor_left = buttons[posmod(i - 1, buttons.size())].get_path()
		buttons[i].focus_neighbor_right = buttons[(i + 1) % buttons.size()].get_path()
		buttons[i].focus_neighbor_top = buttons[DISMISS if i < DISMISS else 0].get_path()
		buttons[i].focus_neighbor_bottom = buttons[0 if i == DISMISS else DISMISS].get_path()
	_wait()
	resized.connect(_layout)
	_layout()
	buttons[0].grab_focus()


func _process(dt: float) -> void:
	if _quiet < GRACE:
		_quiet += minf(dt, 0.1)  # a stalled frame is no time to look
		if _quiet >= GRACE:
			_show_ready(1.0)


## Android Back uses the same dismissal and grace period as the on-screen button.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_visible_in_tree():
		_press(DISMISS)


## Drop early presses before the GUI can arm a button for their eventual release.
func _input(event: InputEvent) -> void:
	if _quiet >= GRACE or not (event is InputEventScreenTouch or event is InputEventMouseButton
			or event is InputEventJoypadButton or event is InputEventKey):
		return
	if event.is_pressed() and not event.is_echo():
		_wait()
	get_viewport().set_input_as_handled()


func _wait() -> void:
	_quiet = 0.0
	_show_ready(WAITING_ALPHA)


func _show_ready(alpha: float) -> void:
	for b in buttons:
		b.modulate.a = alpha


func _press(index: int) -> void:
	if _quiet >= GRACE:
		picked.emit(index)


func _layout() -> void:
	var safe: Rect2 = safe_area.call() if safe_area.is_valid() else Rect2(Vector2.ZERO, size)
	if not safe.has_area():
		safe = Rect2(Vector2.ZERO, size)
	var k := minf(safe.size.x / BOARD.x, safe.size.y / BOARD.y)
	_board.scale = Vector2(k, k)
	_board.position = (safe.get_center() - BOARD * (k * 0.5)).round()


func _panel(rect: Rect2, index: int, pay: String) -> void:
	var story := index == 0
	var edge := UiKit.GOLD if story else UiKit.INK
	var panel := Panel.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", UiKit.box(UiKit.SOLID, edge, 1.0, 16.0, 3.0))
	_board.add_child(panel)
	panel.position = rect.position
	panel.size = rect.size
	var w := rect.size.x
	var h := rect.size.y
	var art := TextureRect.new()
	art.texture = load(ART[index]) as Texture2D
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(art)
	art.position = Vector2(7, 7)
	art.size = Vector2(w - 14, h - 129)
	if story:
		var badge := Panel.new()
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.add_theme_stylebox_override("panel", UiKit.box(UiKit.GOLD, UiKit.GOLD, 1.0, 13.0))
		panel.add_child(badge)
		badge.position = Vector2(w - 188, 18)
		badge.size = Vector2(168, 28)
		_label(badge, Rect2(0, 0, 168, 28), "main", 16, 750, UiKit.ON_GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	var id := "story" if story else "boars"
	_label(panel, Rect2(19, h - 119, w - 38, 34), id + "_title", 28, 800, edge)
	_label(panel, Rect2(19, h - 86, w - 38, 24), id + "_line", 18, 550, UiKit.INK)
	var action := _pick(words(id + "_go"))
	_button(panel, Rect2(16, h - 56, w - 32, 43), action if pay.is_empty() else action + "   ·   " + pay, index, true)


func _label(parent: Control, rect: Rect2, key: String, points: float, weight: int, ink: Color,
		align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	var label := UiKit.line(parent, rect, 1.0, points, weight, ink, align)
	label.text = _pick(words(key))


func _button(parent: Control, rect: Rect2, title: String, index: int, primary: bool) -> void:
	var b := Button.new()
	parent.add_child(b)
	b.text = title
	b.add_theme_font_override("font", UiKit.font_for(750))
	UiKit.style_button(b, UiKit.Kind.PRIMARY if primary else UiKit.Kind.SECONDARY, 1.0, 20.0 if primary else 16.0, 12.0, true)
	b.text = title
	b.position = rect.position
	b.size = rect.size
	b.pressed.connect(_press.bind(index))
	buttons.append(b)


static func _pick(line: Array) -> String:
	return Lang.pick(str(line[0]), str(line[1]))


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("ui_cancel") or Gamepad.closes(event)):
		get_viewport().set_input_as_handled()
		_press(DISMISS)
