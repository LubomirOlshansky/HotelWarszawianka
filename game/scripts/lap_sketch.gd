extends Control
## The lap as the offer card draws it: the way round, the line, and the way it is driven.
## A file of its own, not a class inside the script that uses it: script memory, tools/check_load_memory.gd.

const GOLD := Color("#d4ff1f")
const SIZE := Vector2(96.0, 72.0)
const PAD := 9.0
var way := PackedVector2Array()
var points := 1.0
## A lap; else a way from a start to a finish.
var closed := true
var spots: Array[Array] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	if way.size() < 3:
		return
	var box := Rect2(way[0], Vector2.ZERO)
	for p in way:
		box = box.expand(p)
	var room := size - Vector2.ONE * PAD * 2.0 * points
	var zoom := minf(room.x / box.size.x, room.y / box.size.y)
	var line := PackedVector2Array()
	for p in way:
		line.append(size * 0.5 + (p - box.get_center()) * zoom)
	if closed:
		line.append(line[0])
	draw_polyline(line, Color("#141418"), 7.0 * points, true)
	draw_polyline(line, GOLD, 3.4 * points, true)
	for s: Array in spots:
		var at := size * 0.5 + ((s[0] as Vector2) - box.get_center()) * zoom
		draw_circle(at, 6.5 * points, Color("#141418"), true, -1.0, true)
		draw_circle(at, 4.6 * points, s[1], true, -1.0, true)
	# The line, a chequered tile, and an arrow a little way on.
	var q := 2.6 * points
	for k in 9:
		draw_rect(Rect2(line[0] + (Vector2(k % 3, k / 3) - Vector2.ONE * 1.5) * q, Vector2.ONE * q),
				Color.WHITE if k % 2 == 0 else Color("#141418"))
	var i := line.size() / 2
	var d := (line[i + 1] - line[i]).normalized()
	var n := Vector2(-d.y, d.x)
	draw_colored_polygon(PackedVector2Array([line[i] + d * 7.0 * points, line[i] - d * 4.0 * points + n * 6.0 * points,
			line[i] - d * 4.0 * points - n * 6.0 * points]), Color.WHITE)
