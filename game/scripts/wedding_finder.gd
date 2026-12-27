extends CanvasLayer
## The wedding quest's viewfinder (wedding.gd; docs/design/wedding-quest.md "The photo: one tap"): the picture's
## frame over the darkened screen, one gold shutter, the words in the frame, the print that comes out with its
## verdict stamped on it, and the prints taken so far down the left side. A tap anywhere is the shutter: only
## DALEJ / NEXT is a target of its own. It draws and passes taps on; what a tap means is wedding.gd's business.
## The HUD is hidden while it is up. Built at the first picture, freed with the run; no cost otherwise.

signal tapped
signal next_pressed
## The game stands still (true) or goes on: the pause screen is the HUD's, which is hidden under the viewfinder.
signal paused(on: bool)

const UiKit := preload("res://scripts/ui_kit.gd")
const ScreenPoints := preload("res://scripts/screen_points.gd")
const Access := preload("res://scripts/access.gd")
const Lang := preload("res://scripts/lang.gd")
const Portraits := preload("res://scripts/portraits.gd")

const LAYER := 20
## The picture's shape and its size in the album (px).
const ASPECT := 1.5
const PRINT := Vector2i(720, 480)
## The frame's share of the screen's height, and the room its two sides keep for the prints and the shutter (pt).
const TALL := 0.84
const SIDE := 108.0
const SHUTTER := 84.0
const THUMB := Vector2(84, 56)
const CORNER := 26.0
const FLASH := 0.28
## The paper round a print, and under it for the words (pt).
const EDGE := 9.0
const FOOT := 62.0
## The face beside a spoken line (pt).
const FACE := 34.0
## The stamp's ink by verdict (wedding_shoot.gd `Verdict`).
const INKS := [UiKit.STAMPS[0], UiKit.STAMPS[1], UiKit.STAMPS[2]]

var pt := 1.0
var safe := Rect2()
var _shade: Control
var _pad: Control
var _shutter: Button
var _next: Button
var _call: Label
var _line: Label
var _line_box: PanelContainer
var _face: Control
var _left: Label
var _thumbs: Array[Control] = []
var _print: Control
var _flash: ColorRect
var _flash_t := 0.0
var _print_t := 0.0
var _paused := false


func _init() -> void:
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	_shade = Control.new()
	_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shade.draw.connect(_draw_shade)
	add_child(_shade)
	_pad = Control.new()
	_pad.name = "wedding_pad"
	_pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pad.gui_input.connect(_on_pad)
	add_child(_pad)
	# Not the pixel title font: its Z reads as a 2, and the shout is all Z.
	_call = _label(UiKit.font_for(700), UiKit.GOLD)
	_call.visible = false
	_line_box = PanelContainer.new()
	_line_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_line_box.visible = false
	add_child(_line_box)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_line_box.add_child(row)
	_face = Portraits.badge(FACE)
	row.add_child(_face)
	_line = _label(UiKit.font_for(600), UiKit.INK, row)
	_line.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_left = _label(UiKit.font_for(600), UiKit.INK)
	_shutter = _button("wedding_shutter")
	_shutter.text = Lang.pick("FOTKA", "PHOTO")
	_shutter.pressed.connect(func() -> void: tapped.emit())
	_next = _button("wedding_next")
	_next.text = Lang.pick("DALEJ", "NEXT")
	_next.pressed.connect(func() -> void: next_pressed.emit())
	_flash = ColorRect.new()
	_flash.color = UiKit.INK
	_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash.visible = false
	add_child(_flash)
	_lay_out()
	get_viewport().size_changed.connect(_lay_out)


func _label(font: Font, ink: Color, parent: Node = self) -> Label:
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", font)
	l.add_theme_color_override("font_color", ink)
	l.add_theme_color_override("font_outline_color", UiKit.OUTLINE)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func _button(id: String) -> Button:
	var b := Button.new()
	b.name = id
	b.focus_mode = Control.FOCUS_NONE
	b.visible = false
	add_child(b)
	return b


## The picture's rectangle on the screen (px).
func frame() -> Rect2:
	var screen := get_viewport().get_visible_rect().size
	var h := minf(screen.y * TALL, (safe.size.x - SIDE * 2.0 * pt) / ASPECT)
	var size := Vector2(h * ASPECT, h).round()
	return Rect2(((screen - size) * 0.5).round(), size)


func _lay_out() -> void:
	var at := ScreenPoints.measure(get_viewport().get_visible_rect().size)
	pt = at["pt"]
	safe = at["safe"]
	var f := frame()
	_call.add_theme_font_size_override("font_size", roundi(38.0 * pt))
	_call.add_theme_constant_override("outline_size", roundi(8.0 * pt))
	_call.size = Vector2(f.size.x, 0.0)
	_call.position = f.position + Vector2(0.0, 6.0 * pt)
	var box := UiKit.card(pt, 6.0)
	box.content_margin_left = UiKit.px(14.0, pt)
	box.content_margin_right = box.content_margin_left
	_line_box.add_theme_stylebox_override("panel", box)
	_line.add_theme_font_size_override("font_size", roundi(UiKit.T_HINT * pt))
	_face.custom_minimum_size = Vector2.ONE * FACE * pt
	_line_box.get_child(0).add_theme_constant_override("separation", roundi(8.0 * pt))
	_place_line()
	UiKit.style_button(_shutter, UiKit.Kind.PRIMARY, pt, UiKit.T_BODY, UiKit.R_PILL)
	_shutter.size = Vector2.ONE * SHUTTER * pt
	var column := (f.end.x + safe.end.x) * 0.5
	_shutter.position = Vector2(column - _shutter.size.x * 0.5, f.get_center().y - _shutter.size.y * 0.5)
	UiKit.style_button(_next, UiKit.Kind.SECONDARY, pt, UiKit.T_BODY)
	_next.size = Vector2(SHUTTER + 8.0, UiKit.BUTTON_H) * pt
	_next.position = Vector2(column - _next.size.x * 0.5, f.end.y - _next.size.y)
	_left.add_theme_font_size_override("font_size", roundi(UiKit.T_BODY * pt))
	_left.add_theme_constant_override("outline_size", roundi(4.0 * pt))
	_left.size = Vector2(SHUTTER * pt, 0.0)
	_left.position = Vector2(_shutter.position.x, _shutter.position.y - 26.0 * pt)
	for i in _thumbs.size():
		_thumbs[i].position = _thumb_at(i)
	_shade.queue_redraw()


func _place_line() -> void:
	var f := frame()
	_line_box.reset_size()
	_line_box.position = Vector2(f.get_center().x - _line_box.size.x * 0.5, get_viewport().get_visible_rect().size.y - _line_box.size.y - 3.0 * pt)


func _thumb_at(i: int) -> Vector2:
	var f := frame()
	return Vector2((safe.position.x + f.position.x - THUMB.x * pt) * 0.5, f.position.y + i * (THUMB.y + 12.0) * pt)


## The dark round the frame and the frame's four corners.
func _draw_shade() -> void:
	var f := frame()
	var all := _shade.size
	for r: Rect2 in [Rect2(0, 0, all.x, f.position.y), Rect2(0, f.end.y, all.x, all.y - f.end.y),
			Rect2(0, f.position.y, f.position.x, f.size.y), Rect2(f.end.x, f.position.y, all.x - f.end.x, f.size.y)]:
		_shade.draw_rect(r, UiKit.SCRIM)
	var w := 3.0 * pt
	var c := CORNER * pt
	for corner: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
		var p := f.position + f.size * corner
		var into := Vector2.ONE - corner * 2.0
		_shade.draw_rect(Rect2(p, Vector2(c * into.x, w * into.y)).abs(), UiKit.INK)
		_shade.draw_rect(Rect2(p, Vector2(w * into.x, c * into.y)).abs(), UiKit.INK)


func _on_pad(e: InputEvent) -> void:
	# The engine also makes a mouse press of the first finger, so the mouse alone would do; a second finger is a touch.
	if (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT or e is InputEventScreenTouch) and e.is_pressed():
		tapped.emit()


# --- what wedding.gd says -------------------------------------------------------------------------

## The shutter is live: `left` pictures to go; NEXT once there is one.
func live(on: bool, left := 0, can_leave := false) -> void:
	_shutter.visible = on
	_left.visible = on
	_left.text = "%d ×" % left
	_next.visible = on and can_leave


## A line under the picture, half over the frame's edge: nobody's feet are behind it ("" for none). `who` says it: their
## face stands beside it ("" for the game's own hint).
func say(words: String, who := "") -> void:
	_line_box.visible = words != ""
	_line.text = words
	Portraits.set_badge(_face, who, UiKit.GOLD)
	_place_line()


## The guests' shout over the picture ("" for none).
func call_out(words: String) -> void:
	_call.visible = words != ""
	_call.text = words


## The print comes out over the frame: the picture (null: none could be taken), its word stamped, what is said of it.
func show_print(picture: Texture2D, verdict: int, word: String, joke: String) -> void:
	drop_print()
	var f := frame()
	var size := Vector2(f.size.x, f.size.y) * 0.86 + Vector2(EDGE * 2.0, EDGE + FOOT) * pt
	size *= minf(1.0, (get_viewport().get_visible_rect().size.y - 12.0 * pt) / size.y)
	_print = Panel.new()
	_print.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_print.add_theme_stylebox_override("panel", UiKit.box(UiKit.PAPER, UiKit.PAPER_SUB, pt, 3.0))
	_print.size = size
	_print.pivot_offset = size * 0.5
	_print.position = f.get_center() - size * 0.5
	add_child(_print)
	move_child(_flash, -1)
	var inner := Rect2(Vector2.ONE * EDGE * pt, size - Vector2(EDGE * 2.0, EDGE + FOOT) * pt)
	_print.add_child(_picture(picture, inner))
	var stamp := _label(UiKit.title_font(), INKS[verdict], _print)
	stamp.text = word
	stamp.add_theme_font_size_override("font_size", roundi(30.0 * pt))
	stamp.size = Vector2(size.x, 0.0)
	stamp.position = Vector2(0.0, inner.end.y - 1.0 * pt)
	var said := _label(UiKit.font_for(500), UiKit.PAPER_INK, _print)
	said.text = joke
	said.add_theme_font_size_override("font_size", roundi(UiKit.T_BODY * pt))
	said.size = Vector2(size.x, 0.0)
	said.position = Vector2(0.0, inner.end.y + 35.0 * pt)
	_print_t = 0.0


func _picture(tex: Texture2D, at: Rect2) -> TextureRect:
	var t := TextureRect.new()
	t.texture = tex
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.position = at.position
	t.size = at.size
	return t


func drop_print() -> void:
	if _print != null:
		_print.queue_free()
		_print = null


## The print goes down the left side with the others.
func keep_print(picture: Texture2D, verdict: int) -> void:
	drop_print()
	var p := Panel.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", UiKit.box(UiKit.PAPER, INKS[verdict], pt, 2.0, 2.0))
	p.size = THUMB * pt
	p.position = _thumb_at(_thumbs.size())
	p.add_child(_picture(picture, Rect2(Vector2.ONE * 4.0 * pt, (THUMB - Vector2.ONE * 8.0) * pt)))
	add_child(p)
	move_child(_flash, -1)
	_thumbs.append(p)


func flash() -> void:
	_flash_t = 0.0 if Access.calm else FLASH


func _process(dt: float) -> void:
	if get_tree().paused != _paused:
		_paused = not _paused
		paused.emit(_paused)
	if _paused:
		return
	_flash_t = maxf(0.0, _flash_t - dt)
	_flash.visible = _flash_t > 0.0
	_flash.modulate.a = _flash_t / FLASH
	if _print != null:
		_print_t += dt
		var u := smoothstep(0.0, 0.22, _print_t)
		_print.scale = Vector2.ONE * lerpf(1.12, 1.0, u)
		_print.rotation = deg_to_rad(lerpf(0.0, -2.0, u))


# --- the album ------------------------------------------------------------------------------------

## The album's four pictures beside the words of its card: a tap makes one the cover.
class Album extends Control:
	signal chosen(index: int)

	const CELL := Vector2(144, 96)
	const GAP := 8.0
	var cover := 0
	var _cells: Array[Button] = []
	var _pt := 1.0
	var _tag: Label

	func _init(pictures: Array, points: float) -> void:
		_pt = points
		var rows := ceili(pictures.size() / 2.0)
		custom_minimum_size = Vector2(CELL.x * 2.0 + GAP, CELL.y * rows + GAP * (rows - 1)) * points
		for i in pictures.size():
			var b := Button.new()
			b.name = "wedding_cover_%d" % (i + 1)
			b.focus_mode = Control.FOCUS_NONE
			b.position = Vector2((i % 2) * (CELL.x + GAP), floori(i / 2.0) * (CELL.y + GAP)) * points
			b.size = CELL * points
			b.pressed.connect(func() -> void: choose(i))
			add_child(b)
			var t := TextureRect.new()
			t.texture = pictures[i]
			t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			t.mouse_filter = Control.MOUSE_FILTER_IGNORE
			t.position = Vector2.ONE * 4.0 * points
			t.size = b.size - Vector2.ONE * 8.0 * points
			b.add_child(t)
			_cells.append(b)
		_tag = Label.new()
		_tag.text = Lang.pick("OKŁADKA", "COVER")
		_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_tag.add_theme_font_override("font", UiKit.font_for(600))
		_tag.add_theme_font_size_override("font_size", UiKit.px(UiKit.T_LABEL, points))
		_tag.add_theme_color_override("font_color", UiKit.ON_GOLD)
		_tag.add_theme_stylebox_override("normal", UiKit.box(UiKit.GOLD, UiKit.GOLD, points, UiKit.R_SMALL))
		add_child(_tag)
		choose(0)

	func choose(i: int) -> void:
		cover = i
		for k in _cells.size():
			var edge := UiKit.box(UiKit.PAPER, UiKit.GOLD if k == i else UiKit.PAPER_SUB, _pt, 3.0, 3.0 if k == i else 0.5)
			for state in ["normal", "hover", "pressed", "hover_pressed"]:
				_cells[k].add_theme_stylebox_override(state, edge)
		_tag.position = _cells[i].position + Vector2.ONE * 7.0 * _pt
		chosen.emit(i)
