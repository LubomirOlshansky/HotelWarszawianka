extends MeshInstance3D
## What the ball leaves behind on the 3D padel court: its trail, sparks off the racket, dust where it
## lands, a ripple on the glass. Everything is one mesh with one unshaded material, rebuilt only while
## something is alive, so all of it together costs one draw call and an idle court none.
## match3d.gd says what happened; nothing here is read back by the match.

const GOLD := Color("#ffd23f")
const HOT := Color("#ff7a2e")
const COLD := Color("#7fd6ff")
const CHALK := Color("#f3ead6")
## The trail: how long a point of it lives, how wide it starts, and the jump that starts a new one.
const TRAIL_LIFE := 0.17
const TRAIL_WIDTH := 0.075
const HOT_LIFE := 0.34
const HOT_WIDTH := 0.17
const TRAIL_JUMP := 1.6
const SLOWEST := 5.0
const MOST_SPARKS := 72
const RING_SIDES := 20
const GRAVITY := 7.0

## Fewer and smaller when the player asked the game to keep calm (access.gd).
var calm := false
var _mesh := ImmediateMesh.new()
## [position, age] newest last.
var _trail: Array[Array] = []
var _hot := false
## The mesh has been begun for this frame (begun and ended empty, it is an engine error).
var _open := false
var _trail_colour := CHALK
## [position, velocity, age, life, size, colour]
var _sparks: Array[Array] = []
## [centre, normal, age, life, radius, colour]
var _rings: Array[Array] = []
var _seed := 7


func _init() -> void:
	mesh = _mesh
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	# The mesh moves with the ball: a box round the whole hall keeps it from being culled late.
	custom_aabb = AABB(Vector3(-15.0, -1.0, -20.0), Vector3(30.0, 20.0, 40.0))
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	paint.disable_receive_shadows = true
	material_override = paint
	visible = false


## Everything gone at once: a new match, a new point, a cut to another view.
func clear() -> void:
	_trail.clear()
	_sparks.clear()
	_rings.clear()
	_hot = false
	if visible:
		_mesh.clear_surfaces()
		visible = false


## Something small to draw while the opening card still covers the court, so that the phone builds the
## material then and not at the first hit.
func prewarm() -> void:
	_rings.append([Vector3(0.0, 0.03, 0.0), Vector3.UP, 0.0, 0.4, 0.05, Color(CHALK, 0.02)])


## The ball is struck: a few sparks, more for a hard one, a crown for a sweet one, a blast for a PETARDA.
func strike(at: Vector3, way: Vector3, sweet: bool, blast: bool) -> void:
	_hot = blast
	_trail_colour = HOT if blast else (GOLD if sweet else CHALK)
	var speed := way.length()
	if blast:
		_spray(at, way * 0.10, 26, 5.2, 0.075, HOT, 0.42)
		_spray(at, way * 0.05, 10, 3.0, 0.09, GOLD, 0.5)
		_ring(at, way.normalized(), 0.28, 1.0, GOLD)
	elif sweet:
		_spray(at, way * 0.06, 9, 3.0, 0.05, GOLD, 0.3)
		_ring(at, way.normalized(), 0.2, 0.42, GOLD)
	elif speed > 9.0:
		_spray(at, way * 0.05, 4, 2.0, 0.038, CHALK, 0.22)


func floor_hit(at: Vector3, speed: float) -> void:
	var on := Vector3(at.x, 0.02, at.z)
	var hard := clampf(speed / 24.0, 0.25, 1.0)
	_ring(on, Vector3.UP, 0.26, 0.22 + 0.34 * hard, HOT if _hot else CHALK)
	_spray(on, Vector3.UP * 0.9, 3 + roundi(4.0 * hard), 1.1, 0.05, HOT if _hot else CHALK, 0.34)


## `out` points from the glass into the court.
func glass_hit(at: Vector3, out: Vector3, speed: float) -> void:
	var hard := clampf(speed / 24.0, 0.25, 1.0)
	var on := at + out * 0.05
	_ring(on, out, 0.36, 0.35 + 0.5 * hard, COLD)
	if hard > 0.5:
		_ring(on, out, 0.5, 0.75 * hard, COLD)
	if _hot:
		_spray(on, out * 1.4, 10, 2.4, 0.06, GOLD, 0.36)


## The end of a point somebody won with a shot: gold where it was won.
func burst(at: Vector3) -> void:
	_spray(Vector3(at.x, maxf(at.y, 0.1), at.z), Vector3.UP * 3.0, 22, 2.6, 0.07, GOLD, 0.7)


## The ball's place in this frame, blended between two ticks as it is drawn. `flying` false ends the trail.
func follow(ball: Vector3, speed: float, flying: bool) -> void:
	if not flying or (not _trail.is_empty() and (_trail[-1][0] as Vector3).distance_to(ball) > TRAIL_JUMP):
		_trail.clear()
		if not flying:
			_hot = false
			return
	if speed > SLOWEST or _hot:
		_trail.append([ball, 0.0])


## Ages everything by `dt` and draws it towards the camera. Nothing alive, nothing drawn.
func step(dt: float, eye: Vector3) -> void:
	var life := HOT_LIFE if _hot else TRAIL_LIFE
	for point in _trail:
		point[1] += dt
	while not _trail.is_empty() and float(_trail[0][1]) > life:
		_trail.pop_front()
	for i in range(_sparks.size() - 1, -1, -1):
		var s := _sparks[i]
		s[2] += dt
		if s[2] >= s[3]:
			_sparks.remove_at(i)
			continue
		var v: Vector3 = s[1]
		v.y -= GRAVITY * dt
		v *= 1.0 - minf(1.0, 2.2 * dt)
		var p: Vector3 = s[0] + v * dt
		if p.y < 0.02:
			p.y = 0.02
			v.y = 0.0
		s[0] = p
		s[1] = v
	for i in range(_rings.size() - 1, -1, -1):
		_rings[i][2] += dt
		if _rings[i][2] >= _rings[i][3]:
			_rings.remove_at(i)
	var any := _trail.size() > 1 or not _sparks.is_empty() or not _rings.is_empty()
	if not any:
		if visible:
			_mesh.clear_surfaces()
			visible = false
		return
	_mesh.clear_surfaces()
	_open = false
	_draw_trail(life, eye)
	for s in _sparks:
		_draw_spark(s, eye)
	for r in _rings:
		_draw_ring(r)
	if _open:
		_mesh.surface_end()
	visible = _open


func _roll() -> float:
	_seed = (1103515245 * _seed + 12345) & 0x7fffffff
	return float(_seed) / 2147483648.0


func _spray(at: Vector3, push: Vector3, count: int, speed: float, size: float, colour: Color, life: float) -> void:
	for i in (count / 2 if calm else count):
		if _sparks.size() >= MOST_SPARKS:
			_sparks.pop_front()
		var turn := _roll() * TAU
		var up := _roll() * 1.6 - 0.6
		var way := Vector3(cos(turn), up, sin(turn)) * speed * (0.4 + 0.6 * _roll())
		_sparks.append([at, push + way, 0.0, life * (0.6 + 0.4 * _roll()), size * (0.7 + 0.5 * _roll()), colour])


func _ring(at: Vector3, normal: Vector3, life: float, radius: float, colour: Color) -> void:
	_rings.append([at, normal, 0.0, life, radius, colour])


func _tri(a: Vector3, b: Vector3, c: Vector3, ca: Color, cb: Color, cc: Color) -> void:
	if not _open:
		_open = true
		_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	_mesh.surface_set_color(ca)
	_mesh.surface_add_vertex(a)
	_mesh.surface_set_color(cb)
	_mesh.surface_add_vertex(b)
	_mesh.surface_set_color(cc)
	_mesh.surface_add_vertex(c)


## A ribbon that turns its flat side to the camera, thin and clear at the tail.
func _draw_trail(life: float, eye: Vector3) -> void:
	var wide := HOT_WIDTH if _hot else TRAIL_WIDTH
	var strong := 0.85 if _hot else 0.5
	var was_l := Vector3.ZERO
	var was_r := Vector3.ZERO
	var was_c := Color()
	for i in _trail.size():
		var at: Vector3 = _trail[i][0]
		var next: Vector3 = _trail[mini(i + 1, _trail.size() - 1)][0]
		var before: Vector3 = _trail[maxi(i - 1, 0)][0]
		var side := (next - before).cross(at - eye)
		if side.length_squared() < 1e-9:
			continue
		var k := 1.0 - float(_trail[i][1]) / life
		side = side.normalized() * wide * 0.5 * k
		var c := Color(_trail_colour if not _hot else HOT.lerp(GOLD, k), strong * k)
		var l := at + side
		var r := at - side
		if was_l != was_r:
			_tri(was_l, was_r, l, was_c, was_c, c)
			_tri(l, was_r, r, c, was_c, c)
		was_l = l
		was_r = r
		was_c = c


## A small square standing on its corner, facing the camera, shrinking as it dies.
func _draw_spark(s: Array, eye: Vector3) -> void:
	var at: Vector3 = s[0]
	var k := 1.0 - float(s[2]) / float(s[3])
	var to := (eye - at).normalized()
	var right := Vector3.UP.cross(to).normalized() * float(s[4]) * 0.5 * (0.35 + 0.65 * k)
	var up := to.cross(right)
	var c := Color(s[5] as Color, minf(1.0, k * 2.0))
	_tri(at + up, at + right, at - up, c, c, c)
	_tri(at + up, at - up, at - right, c, c, c)


func _draw_ring(r: Array) -> void:
	var k := float(r[2]) / float(r[3])
	var normal: Vector3 = r[1]
	var x := normal.cross(Vector3.UP if absf(normal.y) < 0.9 else Vector3.RIGHT).normalized()
	var y := normal.cross(x)
	var outer := float(r[4]) * (0.25 + 0.75 * sqrt(k))
	var inner := outer * lerpf(0.72, 0.94, k)
	var full: Color = r[5]
	var c := Color(full, full.a * (1.0 - k) * 0.55)
	var at: Vector3 = r[0]
	var was := x
	for i in range(1, RING_SIDES + 1):
		var turn := TAU * i / RING_SIDES
		var way := x * cos(turn) + y * sin(turn)
		_tri(at + was * outer, at + was * inner, at + way * outer, c, c, c)
		_tri(at + way * outer, at + was * inner, at + way * inner, c, c, c)
		was = way
