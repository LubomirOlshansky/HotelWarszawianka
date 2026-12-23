extends Control
## KOLEKCJA as one open page of the city notebook (UX critique step 6, F's go 2026-12-22): paper with
## ruled lines, a rubber stamp for each of the notebook's places, the Syrenki as shapes that turn gold
## when found, the radio's tapes, and the districts with how much of each is known. What is missing is
## there to see, so the page says what is left to look for.
##
## A child of quests_screen.gd (its `_grid`), which hands it quest_book.gd's collection items and the
## room it has. Each part is one Button (`tile_<id>`, in the items' order) and opens that item's sheet.
## Drawn once a fill, never per frame. An item: `marks` one int a thing to find (-1 not yet, else the
## chapter that inks the stamp), `facts` the districts' names and per cents, `progress` 0 to 1.

signal opened(index: int)

const UiKit := preload("res://scripts/ui_kit.gd")
const Lang := preload("res://scripts/lang.gd")
const Gamepad := preload("res://scripts/gamepad.gd")
## Loaded when the page is first drawn, not with `preload`: the boot scene loads the game on a thread, and a
## picture preloaded by a script there leaves an engine object behind at exit (tech-debt TD-22).
const SYRENKA := "res://art/ui/syrenka.png"
const TAPE := "res://art/ui/tape.png"

## Points: the page's edge, a part's title row, the notebook's ruled lines, the fold's width.
const EDGE := 12.0
const TITLE_H := 24.0
const RULE := 18.0
const FOLD := 16.0
## The places' page's share of the width.
const LEFT := 0.5

var pt := 1.0
## The part the pad stands on (-1 none).
var lit := -1
var _parts: Array[Button] = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## The page for these items (quest_book.gd `_collection`).
func fill(items: Array, density: float) -> void:
	pt = density
	for c in get_children():
		remove_child(c)
		c.queue_free()
	_parts.clear()
	for i in items.size():
		var b := _part(items[i])
		b.pressed.connect(func() -> void: opened.emit(i))
		add_child(b)
		_parts.append(b)


## Lays the page out in `box` (px): the places on the left page, the rest one under another on the right.
func fit(box: Rect2) -> void:
	position = box.position
	size = box.size
	var inner := Rect2(Vector2.ZERO, size).grow(-EDGE * pt)
	var fold := inner.position.x + inner.size.x * LEFT
	var right: Array[Button] = []
	var weights := 0.0
	for b in _parts:
		if str(b.name) == "tile_col_places":
			b.position = inner.position
			b.size = Vector2(fold - FOLD * 0.5 * pt - inner.position.x, inner.size.y)
		else:
			right.append(b)
			weights += _weight(b)
	# The pages without the notebook's places (a check, a map without them): the rest takes the whole width.
	var x := fold + FOLD * 0.5 * pt if right.size() < _parts.size() else inner.position.x
	var y := inner.position.y
	var gap := 6.0 * pt
	for b in right:
		var h := (inner.size.y - gap * (right.size() - 1)) * _weight(b) / weights
		b.position = Vector2(x, y)
		b.size = Vector2(inner.end.x - x, h)
		y += h + gap
	for b in _parts:
		b.queue_redraw()
	queue_redraw()


## How much of the right page's height a part takes: a list of names, two rows of Syrenki, one of tapes.
static func _weight(b: Button) -> float:
	return {"tile_col_districts": 1.35, "tile_col_syrenki": 1.0, "tile_col_tapes": 0.75}.get(str(b.name), 1.0)


func _draw() -> void:
	var page := Rect2(Vector2.ZERO, size)
	draw_style_box(UiKit.box(UiKit.PAPER, UiKit.PAPER_SUB, pt, UiKit.R_CARD, 1.0, 0.0), page)
	var lines := PackedVector2Array()
	var y := (EDGE + TITLE_H) * pt
	while y < size.y - EDGE * pt:
		lines.append_array([Vector2(EDGE * 0.5 * pt, y), Vector2(size.x - EDGE * 0.5 * pt, y)])
		y += RULE * pt
	draw_multiline(lines, UiKit.PAPER_LINE, maxf(1.0, 0.75 * pt))
	# The fold, and the wire that holds the pages.
	var x := EDGE * pt + (size.x - 2.0 * EDGE * pt) * LEFT
	draw_rect(Rect2(x - 0.5 * pt, 0.0, pt, size.y), Color(UiKit.PAPER_INK, 0.18))
	y = 16.0 * pt
	while y < size.y - 10.0 * pt:
		draw_circle(Vector2(x - 5.0 * pt, y), 2.0 * pt, UiKit.PAPER_INK)
		draw_circle(Vector2(x + 5.0 * pt, y), 2.0 * pt, UiKit.PAPER_INK)
		draw_line(Vector2(x - 5.0 * pt, y), Vector2(x + 5.0 * pt, y), UiKit.PAPER_SUB, 1.5 * pt)
		y += RULE * 1.5 * pt


func _part(it: Dictionary) -> Button:
	var b := Button.new()
	b.name = "tile_" + str(it["id"])
	b.focus_mode = Control.FOCUS_NONE
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var title := _words(Lang.pick(str(it["title"][0]), str(it["title"][1])).to_upper(), UiKit.T_SUB, UiKit.PAPER_INK)
	title.name = "title"
	title.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	title.offset_left = 4.0 * pt
	b.add_child(title)
	var n := _words(Lang.pick(str(it["sub"][0]), str(it["sub"][1])) + "  ›", UiKit.T_SUB, UiKit.PAPER_INK)
	n.name = "value"
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	n.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	n.offset_right = -4.0 * pt
	b.add_child(n)
	var kind := str(it["id"])
	if kind == "col_districts":
		_districts(b, it.get("facts", []))
	var marks: Array = it.get("marks", [])
	b.draw.connect(_paint.bind(b, kind, marks))
	return b


func _paint(b: Button, kind: String, marks: Array) -> void:
	if b.button_pressed or (lit >= 0 and lit == _parts.find(b)):
		b.draw_style_box(UiKit.box(Color(UiKit.PAPER_INK, 0.08), UiKit.PAPER_INK, pt, UiKit.R_SMALL, 1.5, 0.0), Rect2(Vector2.ZERO, b.size))
	var room := Rect2(4.0 * pt, TITLE_H * pt, b.size.x - 8.0 * pt, b.size.y - (TITLE_H + 2.0) * pt)
	match kind:
		"col_places":
			_stamps(b, room, marks)
		"col_syrenki":
			_shapes(b, room, marks, load(SYRENKA) as Texture2D, false)
		"col_tapes":
			_shapes(b, room, marks, load(TAPE) as Texture2D, true)


func _words(text: String, points: float, ink: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("font", UiKit.font_for(600))
	l.add_theme_font_size_override("font_size", maxi(1, roundi(points * pt)))
	l.add_theme_color_override("font_color", ink)
	l.custom_minimum_size.y = TITLE_H * pt
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l


## The districts in two columns: the name and its per cent, one not found yet still a "?".
func _districts(b: Button, facts: Array) -> void:
	var grid := GridContainer.new()
	grid.name = "names"
	grid.columns = 2
	grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grid.add_theme_constant_override("h_separation", roundi(14.0 * pt))
	grid.add_theme_constant_override("v_separation", 0)
	grid.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	grid.offset_left = 4.0 * pt
	grid.offset_right = -4.0 * pt
	grid.offset_top = TITLE_H * pt
	b.add_child(grid)
	for f: Array in facts:
		var known := str(f[1][0]) != "?"
		var row := HBoxContainer.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(row)
		var name_ := _words(Lang.pick(str(f[0][0]), str(f[0][1])), UiKit.T_SUB, UiKit.PAPER_INK if known else UiKit.PAPER_SUB)
		name_.add_theme_font_override("font", UiKit.font_for(500))
		name_.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_.clip_text = true
		name_.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		name_.custom_minimum_size.y = RULE * pt
		row.add_child(name_)
		var v := _words(str(f[1][0]), UiKit.T_SUB, UiKit.PAPER_INK if known else UiKit.PAPER_SUB)
		v.custom_minimum_size.y = RULE * pt
		row.add_child(v)


## The most square cells for `n` things in `room`: [columns, cell size].
static func _cells(n: int, room: Vector2, shape := 1.0) -> Array:
	var best := [1, 0.0]
	for cols in range(1, n + 1):
		var side := minf(room.x / cols / shape, room.y / ceilf(float(n) / cols))
		if side > float(best[1]):
			best = [cols, side]
	return best


## A ring for every place not found; a star stamp, pressed on a little askew, for each one found.
func _stamps(b: Button, room: Rect2, marks: Array) -> void:
	if marks.is_empty():
		return
	var c := _cells(marks.size(), room.size)
	var cols := int(c[0])
	var cell := Vector2(room.size.x / cols, room.size.y / ceilf(float(marks.size()) / cols))
	var r := float(c[1]) * 0.40
	var rings := PackedVector2Array()
	for i in marks.size():
		var at := room.position + Vector2(i % cols + 0.5, i / cols + 0.5) * cell
		var ink := int(marks[i])
		if ink < 0:
			for k in 12:  # a dashed ring
				var a := TAU * k / 12.0
				rings.append_array([at + Vector2.from_angle(a) * r, at + Vector2.from_angle(a + TAU / 24.0) * r])
			continue
		var colour: Color = UiKit.STAMPS[ink % UiKit.STAMPS.size()]
		var turn := sin(i * 12.9898) * 0.35
		b.draw_circle(at, r * 1.08, colour, true, -1.0, true)
		b.draw_arc(at, r * 0.84, 0.0, TAU, 24, UiKit.PAPER, maxf(1.0, r * 0.09), true)
		var star := PackedVector2Array()
		for k in 10:
			star.append(at + Vector2.from_angle(turn - PI * 0.5 + PI * k / 5.0) * r * (0.64 if k % 2 == 0 else 0.28))
		b.draw_colored_polygon(star, UiKit.PAPER)
	if not rings.is_empty():
		b.draw_multiline(rings, Color(UiKit.PAPER_INK, 0.42), maxf(1.0, 1.1 * pt))


## Each thing as its picture once found, as its dark shape until then (a tape's with its two reels).
func _shapes(b: Button, room: Rect2, marks: Array, art: Texture2D, reels: bool) -> void:
	if marks.is_empty():
		return
	var shape := art.get_size().x / art.get_size().y
	var c := _cells(marks.size(), room.size, shape)
	var cols := int(c[0])
	var cell := Vector2(room.size.x / cols, room.size.y / ceilf(float(marks.size()) / cols))
	var h := float(c[1]) * 0.9
	for i in marks.size():
		var at := room.position + Vector2(i % cols + 0.5, i / cols + 0.5) * cell
		var box := Rect2(at - Vector2(h * shape, h) * 0.5, Vector2(h * shape, h))
		if int(marks[i]) >= 0:
			b.draw_texture_rect(art, box, false)
			continue
		b.draw_texture_rect(art, box, false, Color(0.0, 0.0, 0.0, 0.26))
		if reels:
			for side: float in [-0.17, 0.17]:
				b.draw_circle(at + Vector2(side * h * shape, -side * h * 0.2 - h * 0.05), h * 0.09, UiKit.PAPER, true, -1.0, true)
