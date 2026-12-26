extends Control
## What a rally's co-driver says, as a picture (rally.gd; docs/plans/2026-12-25-rally-stage.md "Signs"): before a bend one
## large arrow bent the way the bend goes, in the colour of how sharp it is, with its number (1 a hairpin .. 5 fast), as on a
## pace note; before a barrel a circle; round the barrel the circle fills as it is driven, with an arrow out once it is done.
## Drawn, no picture file; it is drawn anew only when what it shows changes.

const DARK := Color("#141418")
## How sharp: the arrow's colour by the bend's number.
const TINTS: Array[Color] = [Color("#ff3b30"), Color("#ff3b30"), Color("#ff9d1c"), Color("#ffd84a"), Color("#59d15c")]
const RING := Color("#ffd84a")
const OUT := Color("#59d15c")
const BRAKE := Color("#ff6a4d")
## The plate's side (pt), and how far its middle is from the top of the screen, as a share of its height.
const SIDE := 56.0
const TOP := 0.15

var pt := 1.0:
	set(v):
		if v != pt:
			pt = v
			queue_redraw()
var _what := ""
var _turn := 1.0
var _number := 0
var _angle := 0.0
var _share := 0.0
var _word := ""
var _font: Font


func setup(font: Font) -> void:
	_font = font
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false


func hide_sign() -> void:
	if _what != "":
		_what = ""
		visible = false


## The bend `note` of rally_stage.gd is next.
func bend(note: Dictionary) -> void:
	_show("bend", float(note["turn"]), int(note["number"]), float(note["angle"]), 0.0, "")


## A barrel is next; `brake`: the word is the order to slow down.
func barrel(word: String, brake := false) -> void:
	_show("barrel", 1.0, int(brake), 0.0, 0.0, word)


## `share` of the circle is driven.
func circle(share: float) -> void:
	_show("circle", 1.0, 0, 0.0, snappedf(clampf(share, 0.0, 1.0), 0.02), "")


## Out of the circle.
func leave() -> void:
	_show("leave", 1.0, 0, 0.0, 1.0, "")


func _show(what: String, turn: float, number: int, angle: float, share: float, word: String) -> void:
	if what == _what and turn == _turn and number == _number and share == _share and word == _word:
		return
	_what = what
	_turn = turn
	_number = number
	_angle = angle
	_share = share
	_word = word
	visible = true
	queue_redraw()


func _draw() -> void:
	if _what == "":
		return
	var s := SIDE * pt
	var mid := Vector2(size.x * 0.5, size.y * TOP)
	draw_circle(mid, s * 0.6, Color(DARK, 0.9), true, -1.0, true)
	if _what == "bend":
		_draw_bend(mid, s)
	else:
		_draw_circle(mid, s)


## Up, and round to the side by as much as the bend turns (a hairpin comes back down).
func _draw_bend(mid: Vector2, s: float) -> void:
	var tint := TINTS[clampi(_number - 1, 0, 4)]
	var turn := clampf(_angle, 0.6, 2.9)
	var r := s * lerpf(0.3, 0.17, clampf((turn - 0.6) / 2.2, 0.0, 1.0))
	var line := PackedVector2Array([Vector2(0, s * 0.34), Vector2(0, 0)])
	for k in range(1, 13):
		var a := turn * k / 12.0
		line.append(Vector2(-_turn * r * (1.0 - cos(a)), -r * sin(a)))
	var way := Vector2(-_turn * sin(turn), -cos(turn))
	line.append(line[-1] + way * s * 0.06)
	# In the middle of the plate, whichever way it goes.
	var box := Rect2(line[0], Vector2.ZERO)
	for p in line:
		box = box.expand(p)
	var shift := mid - box.get_center() + Vector2(0, s * 0.02)
	for i in line.size():
		line[i] += shift
	_arrow(line, way, tint, s)
	var at := mid + Vector2(_turn * s * 0.31, s * 0.36)
	_say(str(_number), at, s * 0.3, Color.WHITE)


func _draw_circle(mid: Vector2, s: float) -> void:
	var r := s * 0.29
	if _what == "leave":
		_arrow(PackedVector2Array([mid + Vector2(0, s * 0.3), mid + Vector2(0, -s * 0.1)]), Vector2.UP, OUT, s)
		return
	var c := mid - Vector2(0, s * (0.1 if _what == "barrel" else 0.0))
	r *= 0.8 if _what == "barrel" else 1.0
	draw_arc(c, r, 0.0, TAU, 40, Color(Color.WHITE, 0.25), 0.097 * s, true)
	draw_circle(c, s * 0.07, Color("#ff3b30"))
	# From the bottom round to the left, as it is driven.
	var from := PI * 0.0
	var share := maxf(_share, 0.12) if _what == "circle" else 0.8
	if share > 0.02:
		draw_arc(c, r, from, from - TAU * share, 40, RING, 0.097 * s, true)
		var a := from - TAU * share
		var way := Vector2(sin(a), -cos(a))
		_head(c + Vector2.from_angle(a) * r, way, RING, s * 0.8)
	if _what == "barrel":
		_say(_word, mid + Vector2(0, s * 0.44), s * (0.21 if _number > 0 else 0.26), BRAKE if _number > 0 else Color.WHITE)


func _arrow(line: PackedVector2Array, way: Vector2, tint: Color, s: float) -> void:
	draw_polyline(line, tint, 0.14 * s, true)
	draw_circle(line[0], 0.07 * s, tint)
	_head(line[-1], way, tint, s)


func _head(at: Vector2, way: Vector2, tint: Color, s: float) -> void:
	var n := Vector2(-way.y, way.x)
	draw_colored_polygon(PackedVector2Array([at + way * s * 0.2, at - way * s * 0.02 + n * s * 0.17, at - way * s * 0.02 - n * s * 0.17]), tint)


func _say(text: String, at: Vector2, high: float, tint: Color) -> void:
	var px := roundi(high)
	var wide := _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	draw_string(_font, at - Vector2(wide * 0.5, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, tint)
