extends Node3D
## An authored way shown on the road (bus_tour.gd; docs/design/bus-tours.md): a thin line with arrowheads from just
## ahead of the player to a good hundred metres on, fading at both ends, a lit stretch with a camera painted at its
## start where the passengers want a photo, and the outline of the house the guide is talking about, glowing at its foot.
##
## Two meshes with the place circle's own material (beacon.gd `Circle`): the line, drawn again a few times a second from
## heights read once, and the outline, drawn again only while it fades. Nothing runs here per frame.

const Beacon := preload("res://scripts/beacon.gd")

const LINE_W := 0.9
const EDGE_W := 0.35
const AHEAD := Vector2(6.0, 120.0)
const FADE := Vector2(8.0, 45.0)
const ARROW_EVERY := 6         # points of the way (4 m each)
const ARROW := Vector2(2.7, 3.0)
const LIFT := 0.27
const PHOTO_W := 4.2
const CAMERA := 1.5            # the painted camera's size
const PHOTO := Color("#ffd23f")
const DARK := Color("#1f3a2c")
const GLOW := Color("#ffb01f")  # the house: apart from the cream of half the city's walls
const WALL := 6.0
const OUT := 1.4               # m: the outline stands this far off the walls

var colour := Color("#f2e2b0")
## The way: its points, their heights and the metres from its start.
var way := PackedVector2Array()
var heights := PackedFloat32Array()
var metres := PackedFloat32Array()
var _at := PackedVector3Array()     # its points on the road, and to the right of each (worked out once)
var _right := PackedVector3Array()

var _line := MeshInstance3D.new()
var _ring := MeshInstance3D.new()
var _ring_at := PackedVector2Array()
var _ring_out := PackedVector2Array()  # the same, OUT m off the walls
var _ring_y := PackedFloat32Array()
var _ring_alpha := -1.0
var _v := PackedVector3Array()
var _c := PackedColorArray()
var _u := PackedVector2Array()


func _init() -> void:
	var circle := Beacon.Circle.new()  # its material, one for every circle of the city
	for mi: MeshInstance3D in [_line, _ring]:
		mi.material_override = circle.material_override
		mi.layers = circle.layers
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.mesh = ArrayMesh.new()
		add_child(mi)
	circle.free()


## The way, once: `drive` is map_builder.gd `drive_height`, walked along it so that a bridge keeps its deck and a
## tunnel its floor.
func lay(points: PackedVector2Array, start_y: float, drive: Callable) -> void:
	way = points
	heights.resize(points.size())
	metres.resize(points.size())
	var y := start_y
	var m := 0.0
	for i in points.size():
		y = drive.call(points[i].x, points[i].y, y)
		heights[i] = y
		if i > 0:
			m += points[i].distance_to(points[i - 1])
		metres[i] = m
	_at.resize(points.size())
	_right.resize(points.size())
	for i in points.size():
		var d := (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]).normalized()
		_at[i] = Vector3(points[i].x, heights[i] + LIFT, points[i].y)
		_right[i] = Vector3(-d.y, 0.0, d.x)


## The place `m` metres along: [position, direction].
func spot(m: float) -> Array:
	var i := clampi(metres.bsearch(m) - 1, 0, way.size() - 2)
	var span := maxf(metres[i + 1] - metres[i], 0.001)
	var t := clampf((m - metres[i]) / span, 0.0, 1.0)
	var p := way[i].lerp(way[i + 1], t)
	return [Vector3(p.x, lerpf(heights[i], heights[i + 1], t), p.y), (way[i + 1] - way[i]).normalized()]


## The metre of the way nearest to `p` between `from` and `to`, and how far off it `p` is: Vector2(metre, off).
func nearest(p: Vector2, from: float, to: float) -> Vector2:
	var best := Vector2(from, INF)
	for i in range(clampi(metres.bsearch(from) - 1, 0, way.size() - 2), way.size() - 1):
		if metres[i] > to:
			break
		var q := Geometry2D.get_closest_point_to_segment(p, way[i], way[i + 1])
		var d := p.distance_to(q)
		if d < best.y:
			best = Vector2(metres[i] + way[i].distance_to(q), d)
	return best


## The line from the player at metre `at` up to `stop`, `share` of its strength. `photos`: Vector2(from, to) stretches.
func show_line(at: float, stop: float, share: float, photos: Array[Vector2] = []) -> void:
	_v.clear()
	_c.clear()
	_u.clear()
	var from := at + AHEAD.x
	var to := minf(at + AHEAD.y, stop)
	var full := 1.0 / maxf(share, 0.1)  # a photo stretch never dims: it asks for something now
	for i in range(maxi(metres.bsearch(from) - 1, 0), way.size() - 1):
		if metres[i] >= to:
			break
		var a0 := _alpha(metres[i], from, to, stop) * share
		var a1 := _alpha(metres[i + 1], from, to, stop) * share
		var half := LINE_W * 0.5
		_strip(i, -half, half, colour, a0 * 0.95, a1 * 0.95)
		_strip(i, -half - EDGE_W, -half, DARK, a0 * 0.7, a1 * 0.7)
		_strip(i, half, half + EDGE_W, DARK, a0 * 0.7, a1 * 0.7)
		if i % ARROW_EVERY == 0 and a0 > 0.05:
			_arrow(i, a0)
		for ph in photos:
			if metres[i] >= ph.x and metres[i] < ph.y:
				_strip(i, -PHOTO_W * 0.5, PHOTO_W * 0.5, PHOTO, a0 * 0.24 * full, a1 * 0.24 * full)
				for s: float in [-1.0, 1.0]:
					_strip(i, s * PHOTO_W * 0.5 - 0.12, s * PHOTO_W * 0.5 + 0.12, PHOTO, a0 * 0.95 * full, a1 * 0.95 * full)
				if i > 0 and metres[i - 1] < ph.x:
					_camera(i + 1, a0 * full)
	_write(_line)


func hide_line() -> void:
	(_line.mesh as ArrayMesh).clear_surfaces()


## The house `ring` glows with `alpha` (0: gone).
func show_ring(ring: PackedVector2Array, alpha: float, ground: Callable) -> void:
	if ring != _ring_at:
		_ring_at = ring
		_ring_y.clear()
		_ring_alpha = -1.0
		var turned: Array[PackedVector2Array] = []
		if ring.size() > 2:
			turned = Geometry2D.offset_polygon(ring, OUT, Geometry2D.JOIN_MITER)
		if not turned.is_empty():
			_ring_out = turned[0]
			for p in _ring_out:
				_ring_y.append(ground.call(p.x, p.y))
	if absf(alpha - _ring_alpha) < 0.04 and alpha > 0.0 or alpha == _ring_alpha:
		return
	_ring_alpha = alpha
	_v.clear()
	_c.clear()
	_u.clear()
	if alpha > 0.0 and not _ring_y.is_empty():
		var n := _ring_out.size()
		for i in n:
			var a := Vector3(_ring_out[i].x, _ring_y[i] + LIFT, _ring_out[i].y)
			var j := (i + 1) % n
			var b := Vector3(_ring_out[j].x, _ring_y[j] + LIFT, _ring_out[j].y)
			var out := Vector3(b.z - a.z, 0.0, a.x - b.x).normalized() * 0.5
			_quad(a - out, b - out, b + out, a + out, GLOW, alpha, alpha)
			_wall(a, b, alpha * 0.85)
	_write(_ring)


static func _alpha(m: float, from: float, to: float, stop: float) -> float:
	var near := clampf((m - from) / FADE.x, 0.0, 1.0)
	return near * (1.0 if to >= stop else clampf((to - m) / FADE.y, 0.0, 1.0))


## Point `i` of the way moved `off` m to the right of it.
func _side(i: int, off: float) -> Vector3:
	return _at[i] + _right[i] * off


func _strip(i: int, l: float, r: float, c: Color, a0: float, a1: float) -> void:
	_quad(_side(i, l), _side(i, r), _side(i + 1, r), _side(i + 1, l), c, a0, a1)


func _arrow(i: int, a: float) -> void:
	var tip := _side(i + 1, 0.0)
	var back := (_side(i, 0.0) - tip).normalized() * ARROW.y
	var across := Vector3(back.z, 0.0, -back.x).normalized() * ARROW.x * 0.5
	for k: Array in [[1.35, DARK, 0.7], [1.0, colour, 1.0]]:
		var s: float = k[0]
		_tri(tip - back * (s - 1.0), tip + back * s + across * s, tip + back * s - across * s, k[1], a * float(k[2]))


## A camera painted on the road, read by the driver: the body, the hump, the lens.
func _camera(i: int, a: float) -> void:
	var at := _side(i, 0.0)
	var up := (_side(mini(i + 1, way.size() - 1), 0.0) - at).normalized() * CAMERA
	var right := Vector3(-up.z, 0.0, up.x)
	for q: Array in [[Vector2(-1.35, -0.85), Vector2(1.35, 0.85), DARK], [Vector2(-0.55, 0.85), Vector2(0.55, 1.25), DARK],
			[Vector2(-1.2, -0.7), Vector2(1.2, 0.7), PHOTO], [Vector2(0.75, 0.35), Vector2(1.05, 0.58), Color.WHITE]]:
		var l: Vector2 = q[0]
		var h: Vector2 = q[1]
		_quad(at + right * l.x + up * l.y, at + right * h.x + up * l.y, at + right * h.x + up * h.y, at + right * l.x + up * h.y, q[2], a, a)
	for lens: Array in [[0.55, DARK], [0.36, Color.WHITE], [0.2, DARK]]:
		for k in 8:
			var p := Vector2.from_angle(TAU * k / 8.0) * float(lens[0])
			var r := Vector2.from_angle(TAU * (k + 1) / 8.0) * float(lens[0])
			_tri(at, at + right * p.x + up * p.y, at + right * r.x + up * r.y, lens[1], a)


func _wall(a: Vector3, b: Vector3, alpha: float) -> void:
	var up := Vector3(0.0, WALL, 0.0)
	for t: Array in [[a, b, b + up, alpha, 0.0], [a, b + up, a + up, 0.0, 0.0]]:
		for k in 3:
			_v.append(t[k])
			_c.append(Color(GLOW, alpha if k == 0 else float(t[2 + k])))
			_u.append(Vector2(1.0, 0.0))


func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, tint: Color, near: float, far: float) -> void:
	var here := Color(tint, near)
	var there := Color(tint, far)
	_v.append_array([a, b, c, a, c, d])
	_c.append_array([here, here, there, here, there, there])
	for k in 6:
		_u.append(Vector2.ZERO)


func _tri(a: Vector3, b: Vector3, c: Vector3, tint: Color, alpha: float) -> void:
	for p: Vector3 in [a, b, c]:
		_v.append(p)
		_c.append(Color(tint, alpha))
		_u.append(Vector2.ZERO)


func _write(mi: MeshInstance3D) -> void:
	var mesh := mi.mesh as ArrayMesh
	mesh.clear_surfaces()
	if _v.is_empty():
		return
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _v
	arrays[Mesh.ARRAY_COLOR] = _c
	arrays[Mesh.ARRAY_TEX_UV] = _u
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
