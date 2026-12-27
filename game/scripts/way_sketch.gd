extends Control
## A small drawing of a tour's way for its offer card (bus_tour.gd; hud.gd `set_card_art`): the line, a dot at every
## circle, a ring where it starts.

const SIZE := Vector2(104.0, 104.0)
const PAD := 11.0
const DARK := Color("#141418")

var dots := PackedVector2Array()
var _way := PackedVector2Array()
var _tint := Color.WHITE
var _pt := 1.0


func setup(way: PackedVector2Array, tint: Color, pt: float) -> void:
	for i in range(0, way.size(), 6):
		_way.append(way[i])
	_way.append(way[-1])
	_tint = tint
	_pt = pt
	custom_minimum_size = SIZE * pt
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var box := Rect2(_way[0], Vector2.ZERO)
	for p in _way:
		box = box.expand(p)
	var room := size - Vector2.ONE * PAD * 2.0 * _pt
	var zoom := minf(room.x / maxf(box.size.x, 1.0), room.y / maxf(box.size.y, 1.0))
	var line := PackedVector2Array()
	for p in _way:
		line.append(size * 0.5 + (p - box.get_center()) * zoom)
	draw_polyline(line, DARK, 7.0 * _pt, true)
	draw_polyline(line, _tint, 3.2 * _pt, true)
	for p in dots:
		var at := size * 0.5 + (p - box.get_center()) * zoom
		draw_circle(at, 5.4 * _pt, DARK)
		draw_circle(at, 3.8 * _pt, Color.WHITE)
	draw_circle(line[0], 6.4 * _pt, DARK)
	draw_circle(line[0], 4.8 * _pt, _tint)
