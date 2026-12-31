extends Node3D
## A place to reach: a circle on the ground showing where to stop, with a low see-through wall of
## light on its edge that fades out at about a person's height (F, 2026-12-22, instead of the ring
## and the 170 m column; docs/research/2026-12-22-place-markers.md), and a tiny person (waving for
## help, or standing and waiting at the hospital). The far view is the edge arrow's, the route's and
## the maps' job. Behind the car and inside it the shader sinks the wall as the place comes near, so
## that it doesn't stand in front of the door and the client.
##
## Every circle in the city is a `Circle`: the beacon's own, and the places a job shows while nothing
## runs (the kebab stands, the jar stations, the round-up's depots). One mesh and one shared material
## (shaders/place_circle.gdshader), so one draw call each; it breathes in the shader, not in a script.
##
## Colour-safe (access.gd, Settings → DOSTĘP) gives the marker a second cue besides its hue: the
## colour passes through `Access.tint` (a success green turns blue), and the circle's shape says what
## the marker is, so a race and a rescue no longer differ by colour alone:
##   SOLID    the place to stop (drop-off, hospital, a job's door): a full circle, as always.
##   DASHED   someone or something to pick up (a rescue call, a kebab stand): 16 pieces of ring and
##            wall with gaps between.
##   CHEQUER  a race's finish or checkpoint: blocks about 1.2 m long in the marker's colour and
##            white, like a finish line.
## With colour-safe off every circle is solid. The beacon notices the setting changing on its own
## (no restart), and rebuilds only its circle (a few hundred triangles), never per frame.

const Access := preload("res://scripts/access.gd")
const CIRCLE_SHADER := preload("res://shaders/place_circle.gdshader")

## The wall's height (m): everything, and the main mission (`tall`), which must stand out.
const WALL := 2.2
const WALL_TALL := 3.4
## The line on the ground at the circle's edge (m wide), and wider under colour-safe, where its
## blocks carry the shape.
const LINE := 0.2
const LINE_SAFE := 0.6
const SEGMENTS := 48
const DASHES := 16
const CHEQUER_BLOCK := 1.2
const CHEQUER_WHITE := Color("#f4f1ea")
const TINT_ALPHA := 0.16
const LINE_ALPHA := 0.9
const WALL_ALPHA := 0.62

enum Pattern { SOLID, DASHED, CHEQUER }


## The circle itself, without a person: `draw` it once, `refresh` it when colour-safe may have changed.
class Circle:
	extends MeshInstance3D
	## No circle is drawn, nor the person waiting in it (`--no-circles`: stills and reels of the plain street).
	static var off := false
	static var _material: ShaderMaterial
	var colour := Color.WHITE
	var radius := 0.0
	var pattern := Pattern.SOLID
	var tall := false
	var _safe := false

	func _init() -> void:
		if off:
			layers = 0  # never drawn, whoever shows it
		material_override = shared_material()
		cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	## Ground marks share the warmed circle material and its transparent pass.
	static func shared_material() -> ShaderMaterial:
		if _material == null:
			_material = ShaderMaterial.new()
			_material.shader = CIRCLE_SHADER
			# After the post-process quad, which repaints the screen from a copy taken before the
			# transparent pass (see heli.gd).
			_material.render_priority = 1
		return _material

	func draw(tint: Color, r: float, shape := Pattern.SOLID, high := false) -> void:
		colour = tint
		radius = r
		pattern = shape
		tall = high
		redraw()

	## Rebuilds the mesh only if the player switched colour-safe since it was drawn.
	func refresh() -> void:
		if _safe != Access.color_safe:
			redraw()

	func redraw() -> void:
		_safe = Access.color_safe
		if radius > 0.0:
			mesh = _circle_mesh(Access.tint(colour), radius, pattern if _safe else Pattern.SOLID,
					LINE_SAFE if _safe else LINE, WALL_TALL if tall else WALL)

	## The circle's one mesh, in `colour`: a light tint on the ground, the line at its edge and the wall
	## standing on it. UV.x: 1 on the wall, which adds its light at night instead of covering the street;
	## UV.y: the wall's height at that point (m), by which the shader sinks it. `shape` is what
	## colour-safe asks for; its gaps and white blocks go up the wall too.
	static func _circle_mesh(colour: Color, radius: float, shape: Pattern, line: float, wall: float) -> ArrayMesh:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var n := SEGMENTS
		if shape == Pattern.DASHED:
			n = DASHES * 2
		elif shape == Pattern.CHEQUER:
			n = clampi(roundi(TAU * radius / CHEQUER_BLOCK / 2.0) * 2, 12, 96)  # even: blocks pair up
		var inner := radius - line
		var y := Vector3(0, 0.25, 0)
		var up := Vector3(0, wall, 0)
		for i in n:
			var a0 := TAU * i / n
			var a1 := TAU * (i + 1) / n
			var o0 := Vector3(cos(a0), 0.0, sin(a0))
			var o1 := Vector3(cos(a1), 0.0, sin(a1))
			var tint := Color(colour, TINT_ALPHA)
			_tri(st, y, o1 * inner + y, o0 * inner + y, tint, tint, tint, 0.0)
			if shape == Pattern.DASHED and i % 2 == 1:
				continue  # the gap between two dashes
			var c := CHEQUER_WHITE if shape == Pattern.CHEQUER and i % 2 == 1 else colour
			var edge := Color(c, LINE_ALPHA)
			_tri(st, o0 * radius + y, o1 * radius + y, o0 * inner + y, edge, edge, edge, 0.0)
			_tri(st, o1 * radius + y, o1 * inner + y, o0 * inner + y, edge, edge, edge, 0.0)
			var low := Color(c, WALL_ALPHA)
			var high := Color(c, 0.0)
			_tri(st, o0 * radius + y, o1 * radius + y, o1 * radius + y + up, low, low, high, 1.0, Vector3(0.0, 0.0, wall))
			_tri(st, o0 * radius + y, o1 * radius + y + up, o0 * radius + y + up, low, high, high, 1.0, Vector3(0.0, wall, wall))
		return st.commit()

	static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, ca: Color, cb: Color, cc: Color, wall: float, rise := Vector3.ZERO) -> void:
		st.set_uv(Vector2(wall, rise.x))
		st.set_color(ca)
		st.add_vertex(a)
		st.set_uv(Vector2(wall, rise.y))
		st.set_color(cb)
		st.add_vertex(b)
		st.set_uv(Vector2(wall, rise.z))
		st.set_color(cc)
		st.add_vertex(c)


var waving := true
## The circle's shape under colour-safe (see above); set it before or after `setup`.
var pattern := Pattern.SOLID:
	set(v):
		pattern = v
		if _ring != null:
			_refresh()
## The main mission's circle: a higher wall.
var tall := false:
	set(v):
		if v == tall:
			return
		tall = v
		if _ring != null:
			_refresh()
var _ring: Circle
var _ring_radius := 0.0
var _person: Node3D
var _arm: Node3D
var _colour := Color.WHITE
var _shown := Color.WHITE  # _colour as the player sees it (Access.tint)
var _safe := false  # Access.color_safe the circle was last built for
var _t := 0.0


## Builds the parts once; `shirt` colours the person.
func setup(colour: Color, shirt: Color) -> void:
	_colour = colour
	_ring = Circle.new()
	add_child(_ring)

	_person = _make_person(shirt)
	add_child(_person)
	visible = false
	_refresh()


## Changes the circle's colour (one beacon serves both side jobs).
func recolour(colour: Color) -> void:
	if colour == _colour:
		return
	_colour = colour
	_refresh()


## The colour the player sees now (after colour-safe's tint).
func shown_colour() -> Color:
	return _shown


## The circle's mesh now (checks read its vertex colours and size).
func ring_mesh() -> ArrayMesh:
	return _ring.mesh


## Re-reads colour-safe and the colour, and rebuilds the circle if it is placed.
func _refresh() -> void:
	_safe = Access.color_safe
	_shown = Access.tint(_colour)
	_ring.draw(_colour, _ring_radius, pattern, tall)


## Shows the marker at a spot; `radius` is the circle the vehicle has to stop in.
func place(at: Vector3, radius: float, circle := true, person := true) -> void:
	global_position = at
	if radius != _ring_radius or _safe != Access.color_safe:
		_ring_radius = radius
		_refresh()
	_ring.visible = circle
	_person.visible = person and not Circle.off
	visible = true


func _process(dt: float) -> void:
	if not visible:
		return
	if _safe != Access.color_safe:
		_refresh()  # the player switched colour-safe in Settings
	_t += dt
	if waving:
		_arm.rotation.z = -0.25 + 0.55 * sin(_t * 9.0)
	else:
		_arm.rotation.z = -2.95  # hanging down at the side


## A person about 2.5 m tall (a little over life size so it reads at pixel scale),
## with one arm on a shoulder pivot for waving.
func _make_person(shirt: Color) -> Node3D:
	var root := Node3D.new()
	var skin := Color("#e7b98f")
	var trousers := Color("#2d3442")
	for x in [-0.12, 0.12]:
		_box(root, Vector3(0.18, 0.95, 0.24), Vector3(x, 0.48, 0), trousers)
	_box(root, Vector3(0.5, 0.7, 0.3), Vector3(0, 1.3, 0), shirt)
	_box(root, Vector3(0.3, 0.32, 0.3), Vector3(0, 1.84, 0), skin)
	_box(root, Vector3(0.13, 0.66, 0.14), Vector3(-0.32, 1.28, 0), shirt)
	_arm = Node3D.new()
	_arm.position = Vector3(0.3, 1.58, 0)
	root.add_child(_arm)
	_box(_arm, Vector3(0.13, 0.66, 0.14), Vector3(0.0, 0.3, 0), shirt)
	_box(_arm, Vector3(0.13, 0.13, 0.14), Vector3(0.0, 0.66, 0), skin)
	root.scale = Vector3.ONE * 1.35
	return root


func _box(parent: Node3D, size: Vector3, pos: Vector3, colour: Color) -> void:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = colour
	mat.roughness = 0.9
	mesh.material = mat
	mi.mesh = mesh
	mi.position = pos
	parent.add_child(mi)
