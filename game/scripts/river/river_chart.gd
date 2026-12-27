extends Control
## The lane ahead in the round map's place: its bends, jumps and golden sprats, and where the rivals are. The city's
## map shows water and nothing else here. The way the boat points is up.

const UiKit := preload("res://scripts/ui_kit.gd")
const AHEAD := 175.0
const BEHIND := 34.0
const STEP := 7.0
const LANE := Color("#2f8fa3")
const EDGE := Color("#fff4dc")
const RIVALS := [Color.WHITE, Color("#4fd8ff"), Color("#b6f23c"), Color("#ff9d3b")]

var _sim: RefCounted
var _map: Control  ## the round map this stands in for
var _heading := NAN


func setup(sim: RefCounted, map: Control) -> void:
	_sim = sim
	_map = map
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _map != null:
		_map.hide()


## Gives the city's map back.
func _exit_tree() -> void:
	if is_instance_valid(_map):
		_map.show()


func step(dt: float) -> void:
	if not is_instance_valid(_map):
		hide()
		return
	position = _map.position
	size = _map.size
	var hull: RefCounted = _sim.boats[0]
	var way: Vector2 = _sim.direction(minf(hull.s + 30.0, _sim.length - 5.0))
	var to := atan2(way.x, way.y)
	_heading = to if is_nan(_heading) else lerp_angle(_heading, to, 1.0 - exp(-3.0 * dt))
	queue_redraw()


func _draw() -> void:
	if _sim == null or is_nan(_heading):
		return
	var r := size.x * 0.5
	var middle := Vector2(r, r)
	draw_circle(middle, r, Color(UiKit.NAV_OUTLINE, 0.82))
	var hull: RefCounted = _sim.boats[0]
	var here: Vector2 = hull.pos
	var scale_to := r * 1.62 / (AHEAD * 0.92)
	var c := cos(_heading)
	var s := sin(_heading)
	var foot := Vector2(r, r * 1.62)
	# World to chart: the heading is up, the river's side (right of it) is right.
	var put := func(p: Vector2) -> Vector2:
		var d := p - here
		return foot + Vector2(-d.x * c + d.y * s, -(d.x * s + d.y * c)) * scale_to
	var inside := func(p: Vector2) -> bool: return p.distance_squared_to(middle) < r * r * 0.86
	var row := PackedVector2Array()
	var at := maxf(1.0, hull.s - BEHIND)
	while at < minf(hull.s + AHEAD, _sim.length - 2.0):
		var p: Vector2 = put.call(_sim.point(at))
		if inside.call(p):
			row.append(p)
		at += STEP
	if row.size() > 1:
		draw_polyline(row, EDGE, scale_to * 21.0)
		draw_polyline(row, LANE, scale_to * 16.0)
	for ramp: PackedFloat32Array in _sim.ramps:
		var p: Vector2 = put.call(Vector2(ramp[0], ramp[1]))
		if inside.call(p):
			draw_circle(p, r * 0.085, UiKit.NEON_PINK)
	for i in range(3, -1, -1):
		var p: Vector2 = put.call(_sim.boats[i].pos)
		if inside.call(p):
			draw_circle(p, r * (0.13 if i == 0 else 0.11), UiKit.NAV_OUTLINE)
			draw_circle(p, r * (0.095 if i == 0 else 0.075), UiKit.GOLD if i == 0 else RIVALS[i])
