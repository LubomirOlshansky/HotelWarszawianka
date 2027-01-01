extends RefCounted
## NIEDŹWIEDŹ 330, the snow-clearing loaner. The tall glass cab, long bonnet and deep rear
## tyres give it the outline of an old Polish farm tractor. Built into the car's three meshes.

const NAME := "NIEDŹWIEDŹ 330"
## The low cutting edge is the source of truth for the visible blade and the snow sweep.
const BLADE_RIGHT := Vector3(1.5, 0.08, -2.64)
const BLADE_LEFT := Vector3(-BLADE_RIGHT.x, BLADE_RIGHT.y, BLADE_RIGHT.z)
const HALF := Vector2(BLADE_RIGHT.x, -BLADE_RIGHT.z)

## Part codes from models.gd. The actor material handles the amber flash without another mesh or light node.
const FIXED := 1.0
const BLINK := 7.0
const HERO := 8.0
const ORANGE := Color("#c65122")
const ROOF := Color("#df803f")
const INK := Color("#282725")
const TYRE := Color("#25262a")
const TREAD := Color("#363638")
const WHEEL_RIM := Color("#cfb994")
const GLASS := Color("#40545c")
const STEEL := Color("#727d7f")
const BLADE := Color("#e3a83b")
const LETTERS := Color("#ffeac2")


static func _fin(colour: Color, part := FIXED, glow := 0.0) -> Array:
	return [colour, Vector2(part, glow)]


## Shapes come from models.gd, which owns their material and caches the finished meshes.
static func build(body: RefCounted, heads: RefCounted, tails: RefCounted, word: Array[Rect2i], width: int) -> void:
	var orange := _fin(ORANGE, HERO, 0.55)
	var dark := _fin(INK)
	body.box(Vector3(0, 0.62, 0.34), Vector3(0.88, 0.45, 3.04), dark, true)
	body.box(Vector3(0, 0.44, -1.22), Vector3(1.65, 0.19, 0.21), _fin(STEEL), true)
	body.box(Vector3(0, 0.86, 1.36), Vector3(2.48, 0.34, 0.36), dark, true)
	_bonnet(body, orange, dark)
	_cab(body, orange, dark, word, width)
	for side: float in [-1.0, 1.0]:
		_wheel(body, Vector3(side * 0.82, 0, -1.22), 0.43, 0.28, 10, side, false)
		_wheel(body, Vector3(side * 1.06, 0, 1.26), 0.89, 0.54, 12, side, true)
		# Folded mudguard with its downturned rear edge, and a short step beneath the cab door.
		var fender := PackedVector2Array([Vector2(0.39, 1.41), Vector2(0.72, 1.81), Vector2(1.79, 1.81), Vector2(2.14, 1.40)])
		for i in fender.size() - 1:
			var a := fender[i]
			var b := fender[i + 1]
			body.quad(Vector3(side * 0.73, a.y, a.x), Vector3(side * 1.39, a.y, a.x),
					Vector3(side * 1.39, b.y, b.x), Vector3(side * 0.73, b.y, b.x), orange, Vector3.UP)
			body.quad(Vector3(side * 1.39, a.y, a.x), Vector3(side * 1.39, b.y, b.x),
					Vector3(side * 1.39, b.y - 0.09, b.x), Vector3(side * 1.39, a.y - 0.09, a.x), orange, Vector3(side, 0, 0))
		body.box(Vector3(side * 0.79, 0.54, 0.20), Vector3(0.33, 0.09, 0.38), dark, true)
		body.box(Vector3(side * 0.75, 0.75, 0.23), Vector3(0.09, 0.42, 0.09), dark, true)
		body.box(Vector3(side * 0.57, 1.17, -1.60), Vector3(0.25, 0.24, 0.19), dark, true)
		_lens(heads, Vector3(side * 0.57, 1.17, -1.707), Vector2(0.10, 0.09), Vector3.FORWARD)
		body.box(Vector3(side * 1.11, 1.49, 2.06), Vector3(0.29, 0.16, 0.13), dark, true)
		_lens(tails, Vector3(side * 1.11, 1.49, 2.128), Vector2(0.105, 0.055), Vector3.BACK)
	# Cast hitch and drawbar underneath the rear window.
	body.box(Vector3(0, 0.67, 1.89), Vector3(0.55, 0.44, 0.58), _fin(STEEL), true)
	body.box(Vector3(0, 0.45, 2.21), Vector3(0.25, 0.13, 0.37), dark, true)
	_blade(body, dark)


## The lamp surfaces sit in opaque housings in the main mesh.
static func _lens(s: RefCounted, centre: Vector3, half: Vector2, normal: Vector3) -> void:
	var across := Vector3.RIGHT * half.x
	var up := Vector3.UP * half.y
	s.quad(centre - across - up, centre + across - up, centre + across + up, centre - across + up, _fin(Color.WHITE), normal)


## The square grille, bonnet vents and upright exhaust sit ahead of the cab.
static func _bonnet(s: RefCounted, orange: Array, dark: Array) -> void:
	var profile := PackedVector2Array([Vector2(-1.72, 0.79), Vector2(-1.72, 1.28),
			Vector2(-1.57, 1.43), Vector2(0.16, 1.44), Vector2(0.19, 0.79)])
	var widths := PackedFloat32Array([0.43, 0.43, 0.37, 0.43, 0.43])
	s.loft(profile, widths, [orange, orange, orange, orange, null], orange)
	var front: Array = s.edge_face(profile, widths, 0)
	s.pane(front, 0.10, 0.90, 0.09, 0.95, dark)
	for i in 5:
		var x := 0.17 + 0.14 * i
		s.pane(front, x, x + 0.047, 0.15, 0.89, _fin(STEEL), 0.019)
	for side: float in [-1.0, 1.0]:
		for i in 5:
			var z := -1.41 + 0.085 * i
			s.side_rect(side * 0.425, side, 0.99, 1.15, z, z + 0.035, dark)
	s.box(Vector3(-0.31, 1.68, -0.59), Vector3(0.13, 0.58, 0.14), dark)
	s.box(Vector3(-0.31, 2.05, -0.59), Vector3(0.087, 0.24, 0.09), _fin(STEEL))
	s.box(Vector3(-0.31, 2.18, -0.61), Vector3(0.115, 0.035, 0.14), dark)


## A bevelled roof, rubber window seals, rear wiper and the slow vehicle triangle read from behind.
static func _cab(s: RefCounted, orange: Array, dark: Array, word: Array[Rect2i], width: int) -> void:
	var cab := PackedVector2Array([Vector2(-0.02, 1.07), Vector2(0.15, 2.40),
			Vector2(1.45, 2.40), Vector2(1.63, 1.07)])
	var widths := PackedFloat32Array([0.72, 0.68, 0.68, 0.72])
	s.loft(cab, widths, [orange, null, orange, orange], orange)
	var roof := PackedVector2Array([Vector2(0.03, 2.38), Vector2(0.19, 2.54),
			Vector2(1.44, 2.54), Vector2(1.59, 2.38)])
	s.loft(roof, PackedFloat32Array([0.82, 0.75, 0.75, 0.82]),
			[orange, _fin(ROOF, HERO, 0.65), orange, null], orange)
	var glass := _fin(GLASS, HERO, 0.18)
	for side: float in [-1.0, 1.0]:
		var door: Array = s.side_face(cab, widths, side)
		s.pane(door, 0.06, 0.94, 0.29, 0.95, dark)
		s.pane(door, 0.08, 0.63, 0.32, 0.92, glass, 0.018)
		s.pane(door, 0.67, 0.92, 0.32, 0.92, glass, 0.018)
		s.pane(door, 0.42, 0.55, 0.21, 0.24, dark)
		# Period rectangular mirrors on stalks standing clear of the glass.
		s.box(Vector3(side * 0.81, 1.99, 0.14), Vector3(0.31, 0.055, 0.07), dark, true)
		s.box(Vector3(side * 0.96, 1.99, 0.13), Vector3(0.17, 0.30, 0.10), dark, true)
	var front: Array = s.edge_face(cab, widths, 0)
	s.pane(front, 0.06, 0.94, 0.40, 0.95, dark)
	s.pane(front, 0.09, 0.91, 0.43, 0.92, glass, 0.018)
	# On the rear face v = 0 at the roof and 1 at the sill.
	var rear: Array = s.edge_face(cab, widths, 2)
	s.pane(rear, 0.05, 0.95, 0.055, 0.65, dark)
	s.pane(rear, 0.08, 0.92, 0.084, 0.62, glass, 0.018)
	s.pane_quad(rear, Vector2(0.47, 0.60), Vector2(0.49, 0.61), Vector2(0.79, 0.22), Vector2(0.78, 0.20), dark, 0.025)
	s.tri(s.face_point(rear, Vector2(0.34, 0.89), 0.013), s.face_point(rear, Vector2(0.66, 0.89), 0.013),
			s.face_point(rear, Vector2(0.5, 0.64), 0.013), _fin(Color("#ad2b21"), HERO, 0.65), Vector3.BACK)
	s.tri(s.face_point(rear, Vector2(0.39, 0.86), 0.019), s.face_point(rear, Vector2(0.61, 0.86), 0.019),
			s.face_point(rear, Vector2(0.5, 0.69), 0.019), _fin(BLADE, HERO, 0.65), Vector3.BACK)
	var px := 1.37 / width
	var letter := _fin(LETTERS, HERO, 0.6)
	for rect: Rect2i in word:
		var x0 := (rect.position.x - width * 0.5) * px
		var x1 := x0 + rect.size.x * px
		var z0 := 0.57 + rect.position.y * 0.063
		var z1 := z0 + rect.size.y * 0.063
		s.quad(Vector3(x0, 2.546, z0), Vector3(x1, 2.546, z0), Vector3(x1, 2.546, z1), Vector3(x0, 2.546, z1), letter, Vector3.UP)
	s.box(Vector3(0.56, 2.58, 1.26), Vector3(0.29, 0.08, 0.26), dark)
	s.box(Vector3(0.56, 2.71, 1.26), Vector3(0.24, 0.19, 0.22), _fin(Color("#ffab26"), BLINK))


## The rear tyres carry raised chevrons on their tread, visible above and straight behind.
static func _wheel(s: RefCounted, centre: Vector3, radius: float, width: float, sides: int, side: float, driven: bool) -> void:
	var hub := _fin(WHEEL_RIM)
	centre.y = radius * cos(PI / sides)
	s.wheel(centre, radius, width, sides, side, _fin(TYRE), hub, 0, false, 0.60)
	var face := centre + Vector3(side * width * 0.5, 0, 0)
	s.box(face + Vector3(side * 0.03, 0, 0), Vector3(0.07, radius * 0.33, radius * 0.33), _fin(STEEL), true)
	var inside := centre - Vector3(side * width * 0.5, 0, 0)
	var lug := _fin(TREAD)
	for i in sides:
		var a := TAU * i / sides
		var r0 := Vector3(0, -cos(a - PI / sides), sin(a - PI / sides))
		var r1 := Vector3(0, -cos(a + PI / sides), sin(a + PI / sides))
		s.tri(inside, inside + r0 * radius, inside + r1 * radius, _fin(TYRE), Vector3(-side, 0, 0))
		if not driven or i == 0:
			continue
		var normal := (r0 + r1).normalized()
		var base := centre + normal * (centre.y + 0.016)
		var along := (r1 - r0).normalized() * 0.10
		var ridge := Vector3.RIGHT * width * 0.45
		for hand: float in [-1.0, 1.0]:
			var tip := base + ridge * hand + along
			s.quad(base - along, tip - along, tip, base, lug, normal)


## A rolled mouldboard over a dark cutting strip, with a boxed push frame and two visible end cheeks.
static func _blade(s: RefCounted, dark: Array) -> void:
	var edge := Vector3(0, BLADE_LEFT.y, BLADE_LEFT.z)
	var break_line := Vector3(0, 0.24, -2.57)
	var waist := Vector3(0, 0.65, -2.42)
	var lip := Vector3(0, 1.02, -2.55)
	var profile: Array[Vector3] = [edge, break_line, waist, lip]
	var colours: Array[Array] = [_fin(STEEL), _fin(BLADE, HERO, 0.48), _fin(BLADE.lightened(0.15), HERO, 0.5)]
	var span := Vector3.RIGHT * BLADE_RIGHT.x
	var depth := Vector3.BACK * 0.065
	for i in profile.size() - 1:
		var a := profile[i]
		var b := profile[i + 1]
		s.quad(a - span, a + span, b + span, b - span, colours[i], Vector3.FORWARD)
		s.quad(a - span + depth, a + span + depth, b + span + depth, b - span + depth, colours[i], Vector3.BACK)
		for side: float in [-1.0, 1.0]:
			var end := span * side
			s.quad(a + end, a + end + depth, b + end + depth, b + end, dark, Vector3(side, 0, 0))
	s.quad(lip - span, lip + span, lip + span + depth, lip - span + depth, colours[2], Vector3.UP)
	for side: float in [-1.0, 1.0]:
		s.box(Vector3(side * 0.42, 0.55, -1.81), Vector3(0.16, 0.17, 1.28), dark, true)
		s.box(Vector3(side * 0.75, 0.61, -2.34), Vector3(0.12, 0.43, 0.13), dark, true)
		var end := side * 1.34
		s.box(Vector3(end, 0.72, -2.24), Vector3(0.27, 0.22, 0.09), dark, true)
		var z := -2.188
		var yellow := _fin(BLADE.lightened(0.2), HERO, 0.65)
		for x: float in [end - 0.12, end - 0.005]:
			s.quad(Vector3(x, 0.63, z), Vector3(x + 0.054, 0.63, z),
					Vector3(x + 0.12, 0.81, z), Vector3(x + 0.066, 0.81, z), yellow, Vector3.BACK)
		# The end plates tie the striped markers into the wing.
		var x := side * 1.44
		s.tri(Vector3(x, 0.38, -2.48), Vector3(x, 0.62, -2.20),
				Vector3(x, 0.87, -2.48), _fin(BLADE, HERO, 0.5), Vector3(side, 0, 0))
