extends RefCounted
## Mućka, the cow of the flying cow mission (F 2026-12-23, docs/design/heli-carry.md): a toy Holstein in
## the city's chunky style, drawn SIZE times over so she reads from the helicopter (as long as a car): black patches,
## pink muzzle and udder, big sunglasses, a yellow tag in each ear, and a padded orange harness whose
## straps meet in a ring over her back (the rope ties on there: TALL).
## A rig of rigid parts in the city's one actor material: body, head, jaw, four legs, tail = 8 draw calls,
## drawn only on a run. Facing local +z, hooves on y = 0.
##
## Cow.build() -> rig {root, body, head, jaw, legs[4], tail}; Cow.pose(rig, t, mood) poses it, the caller
## moves rig.root. Cow.beach_mesh() is her spot on the sand: towel, parasol, cool box.

const Models := preload("res://scripts/models.gd")

## How much bigger than life she is.
const SIZE := 2.0
## Hooves to the harness ring, as modelled and as drawn.
const TIE := 2.75
const TALL := TIE * SIZE
## How far she sinks lying down (as modelled).
const LIE := 0.78
const LIE_TALL := TALL - LIE * SIZE
const TOWEL_TOP := 0.06 * SIZE

const WHITE := Color("#f3eee4")
const BLACK := Color("#2b282d")
const PINK := Color("#eda09a")
const PINK_DARK := Color("#c9736f")
const HORN := Color("#d8c49a")
const HOOF := Color("#3b3230")
const HARNESS := Color("#ff7a2a")
const HARNESS_DARK := Color("#c9541a")
const STEEL := Color("#c3c9cf")
const TAG := Color("#ffd23f")
const SHADES := Color("#15161c")
const GLINT := Color("#8fd6ff")

## The harness's two bands along her (z): narrow, and the back one clear of the udder.
const BAND_BACK := -0.25
const BAND_FRONT := 0.55

enum Mood { LIE, HANG, STAND }

## The patches: [centre, radius] on the torso (z along her, x to her left).
## Few and big, one over the spine: from the helicopter small ones break into specks.
const PATCHES: Array[Array] = [[Vector3(0.6, 1.7, 0.92), 0.5], [Vector3(-0.6, 1.5, 0.3), 0.52],
		[Vector3(0.15, 2.1, 0.0), 0.48], [Vector3(-0.3, 1.95, -1.1), 0.56], [Vector3(0.62, 1.45, -0.75), 0.42]]

static var _parts := {}


static func build() -> Dictionary:
	if _parts.is_empty():
		_parts = {"body": _body(), "head": _head(), "jaw": _jaw(), "front": _leg(0.0), "back": _leg(1.0), "tail": _tail()}
	var root := Node3D.new()
	root.name = "Mucka"
	root.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var body := _add(root, "body", Vector3.ZERO)
	body.scale = Vector3.ONE * SIZE
	var head := _add(body, "head", Vector3(0, 2.02, 1.72))
	var jaw := _add(head, "jaw", Vector3(0, -0.2, 0.2))
	var legs: Array[MeshInstance3D] = []
	for at: Vector3 in [Vector3(0.36, 1.05, 0.95), Vector3(-0.36, 1.05, 0.95), Vector3(0.36, 1.05, -1.0), Vector3(-0.36, 1.05, -1.0)]:
		legs.append(_add(body, "front" if at.z > 0.0 else "back", at))
	var tail := _add(body, "tail", Vector3(0, 1.95, -1.5))
	return {"root": root, "body": body, "head": head, "jaw": jaw, "legs": legs, "tail": tail}


static func _add(parent: Node3D, part: String, at: Vector3) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = _parts[part]
	m.material_override = Models.material()
	m.position = at
	parent.add_child(m)
	return m


## The harness ring rises with the body while her legs unfold on the towel.
static func tie_height(rise: float) -> float:
	return lerpf(LIE_TALL, TALL, rise)


## The rig at time `t` (s). Blend STAND from the towel and HANG from standing. She always chews.
static func pose(rig: Dictionary, t: float, mood: Mood, blend := 1.0, wild := 0.0) -> void:
	var body: Node3D = rig["body"]
	var head: Node3D = rig["head"]
	var legs: Array[MeshInstance3D] = rig["legs"]
	# Two chews and a swallow, side to side as cows do.
	var chew := maxf(0.0, sin(t * 7.0)) if fmod(t, 4.0) < 3.0 else 0.0
	(rig["jaw"] as Node3D).rotation = Vector3(0.22 * chew, 0.18 * sin(t * 3.5), 0.0)
	(rig["tail"] as Node3D).rotation = Vector3(0.12, 0.0, 0.5 * sin(t * 2.1))
	var rise := 0.0 if mood == Mood.LIE else blend if mood == Mood.STAND else 1.0
	body.position.y = tie_height(rise) - TALL
	head.rotation = Vector3(-0.05 + 0.05 * sin(t * 0.9), 0.3 * sin(t * 0.5), 0.0)
	if mood == Mood.STAND and rise >= 1.0:
		for leg: MeshInstance3D in legs:
			leg.rotation = Vector3.ZERO
		return
	var fold := 1.0
	if mood == Mood.STAND:
		head.rotation.x -= 0.55 * sin(PI * rise)  # she looks up as the harness takes her weight
		fold = sqrt(1.0 - rise)  # her chest rises ahead of hooves unfolding
	for i in 4:
		var front := i < 2
		var side := 1.0 if i % 2 == 0 else -1.0
		if mood == Mood.HANG:
			var swing := sin(t * lerpf(2.6, 7.0, wild) + (PI if (i == 0 or i == 3) else 0.0))
			legs[i].rotation = Vector3(0.42 * swing + (-0.12 if front else 0.12), 0.0, 0.06 * side) * blend
		else:
			var folded := Vector3(-1.45, 0.0, 0.0) if front else Vector3(-1.2, 0.35 * side, 0.55 * side)
			legs[i].rotation = folded * fold


# --- the parts ----------------------------------------------------------------------------------

## A smooth tube along z through `rings` [z, y, half width, half height], `n` sides; `paint` gives a face's
## colour from its middle.
static func _tube(s: Models.Shape, rings: Array, n: int, paint: Callable, caps := true) -> void:
	var first := s.pos.size()
	var at := func(i: int, k: int) -> Vector3:
		var r: Array = rings[i]
		var a := TAU * (float(k) + 0.5) / n
		# A squarer round: broad back, full sides.
		var c := Vector2(cos(a), sin(a))
		c *= 1.0 / pow(pow(absf(c.x), 3.0) + pow(absf(c.y), 3.0), 1.0 / 3.0)
		return Vector3(c.x * r[2], r[1] + c.y * r[3], r[0])
	for i in rings.size() - 1:
		for k in n:
			var q: Array[Vector3] = [at.call(i, k), at.call(i, k + 1), at.call(i + 1, k + 1), at.call(i + 1, k)]
			var mid := (q[0] + q[1] + q[2] + q[3]) * 0.25
			var axis := Vector3(0, (float(rings[i][1]) + float(rings[i + 1][1])) * 0.5, mid.z)
			s.quad(q[0], q[1], q[2], q[3], Models.fin(paint.call(mid)), mid - axis)
	if caps:
		for i: int in [0, rings.size() - 1]:
			var c := Vector3(0, rings[i][1], rings[i][0])
			for k in n:
				s.tri(c, at.call(i, k), at.call(i, k + 1), Models.fin(paint.call(c)), Vector3(0, 0, -1.0 if i == 0 else 1.0))
	s.smooth_from(first)


static func _coat(at: Vector3) -> Color:
	for p: Array in PATCHES:
		if at.distance_to(p[0]) < float(p[1]):
			return BLACK
	return WHITE


static func _body() -> ArrayMesh:
	var s := Models.Shape.new()
	var rings: Array = []
	var shape := [[-1.56, 1.72, 0.3, 0.3], [-1.46, 1.66, 0.5, 0.46], [-1.2, 1.6, 0.6, 0.55], [-0.85, 1.55, 0.64, 0.6],
			[-0.4, 1.5, 0.68, 0.64], [0.0, 1.49, 0.69, 0.65], [0.4, 1.51, 0.67, 0.63], [0.8, 1.56, 0.62, 0.58],
			[1.12, 1.62, 0.52, 0.5], [1.32, 1.72, 0.36, 0.38], [1.46, 1.82, 0.27, 0.3]]
	# Twice as many rings as the outline names, so the patches have finer edges.
	for i in shape.size() - 1:
		rings.append(shape[i])
		var mid: Array = []
		for k in 4:
			mid.append((float(shape[i][k]) + float(shape[i + 1][k])) * 0.5)
		rings.append(mid)
	rings.append(shape[-1])
	_tube(s, rings, 18, _coat)
	# The neck, up to the head's joint.
	_tube(s, [[1.2, 1.76, 0.33, 0.36], [1.45, 1.9, 0.27, 0.3], [1.7, 2.02, 0.22, 0.25]], 10, func(_p: Vector3) -> Color: return WHITE)
	# The udder: what the whole flight is about.
	_tube(s, [[-1.0, 0.88, 0.2, 0.14], [-0.88, 0.81, 0.35, 0.27], [-0.6, 0.79, 0.39, 0.3], [-0.38, 0.88, 0.24, 0.17]], 10,
			func(_p: Vector3) -> Color: return PINK)
	for x: float in [-0.14, 0.14]:
		for z: float in [-0.8, -0.55]:
			s.box(Vector3(x, 0.47, z), Vector3(0.09, 0.18, 0.09), Models.fin(PINK_DARK), true)
	# The harness: two padded bands and the belly pad between them, straps up to the ring.
	for z: float in [BAND_BACK, BAND_FRONT]:
		var y := 1.5 + 0.02 * signf(z)
		_tube(s, [[z - 0.1, y, 0.69, 0.65], [z - 0.07, y, 0.75, 0.71], [z + 0.07, y, 0.75, 0.71], [z + 0.1, y, 0.69, 0.65]], 18,
				func(_p: Vector3) -> Color: return HARNESS, false)
		_tube(s, [[z - 0.025, y, 0.77, 0.73], [z + 0.025, y, 0.77, 0.73]], 18, func(_p: Vector3) -> Color: return HARNESS_DARK, false)
	s.box(Vector3(0, 0.83, 0.15), Vector3(0.5, 0.1, 0.8), Models.fin(HARNESS), true)
	for z: float in [BAND_BACK, BAND_FRONT]:
		for x: float in [-0.5, 0.5]:
			_strap(s, Vector3(x, 2.05, z), Vector3(0, TIE - 0.14, 0), 0.07, HARNESS_DARK)
	s.box(Vector3(0, TIE - 0.08, 0), Vector3(0.24, 0.24, 0.1), Models.fin(STEEL), true)
	return s.mesh()


## A flat strap from `a` to `b`, `w` wide.
static func _strap(s: Models.Shape, a: Vector3, b: Vector3, w: float, c: Color) -> void:
	var y := (b - a).normalized()
	var x := y.cross(Vector3.RIGHT if absf(y.x) < 0.9 else Vector3.FORWARD).normalized()
	var frame := s.xform
	s.xform = frame * Transform3D(Basis(x, y, x.cross(y)), (a + b) * 0.5)
	s.box(Vector3.ZERO, Vector3(w, a.distance_to(b), w), Models.fin(c), true)
	s.xform = frame


## Origin at the neck's joint, the muzzle towards +z.
static func _head() -> ArrayMesh:
	var s := Models.Shape.new()
	# A white face, so the sunglasses read from above, with one black cheek (her portrait has it too).
	_tube(s, [[-0.2, 0.1, 0.24, 0.24], [-0.1, 0.13, 0.33, 0.34], [0.15, 0.1, 0.34, 0.34], [0.4, 0.03, 0.28, 0.27], [0.58, -0.02, 0.25, 0.21]],
			12, func(p: Vector3) -> Color: return BLACK if p.z < 0.3 and p.x > 0.12 else WHITE)
	_tube(s, [[0.55, -0.03, 0.27, 0.2], [0.62, -0.04, 0.32, 0.23], [0.82, -0.05, 0.31, 0.21], [0.9, -0.05, 0.22, 0.14]], 12,
			func(_p: Vector3) -> Color: return PINK)
	for x: float in [-0.12, 0.12]:
		s.box(Vector3(x, 0.03, 0.885), Vector3(0.09, 0.08, 0.05), Models.fin(PINK_DARK), true)
	# Horns, forelock, ears with their tags.
	for sgn: float in [-1.0, 1.0]:
		_strap(s, Vector3(0.2 * sgn, 0.4, 0.02), Vector3(0.36 * sgn, 0.56, 0.02), 0.11, HORN)
		_strap(s, Vector3(0.35 * sgn, 0.54, 0.02), Vector3(0.35 * sgn, 0.72, 0.05), 0.08, HORN)
		s.xform = Transform3D(Basis(Vector3.BACK, -0.25 * sgn), Vector3(0.52 * sgn, 0.24, -0.04))
		s.box(Vector3.ZERO, Vector3(0.42, 0.2, 0.08), Models.fin(BLACK), true)
		s.box(Vector3(0, -0.01, 0.045), Vector3(0.34, 0.15, 0.02), Models.fin(PINK), true)
		s.box(Vector3(0.1 * sgn, -0.13, 0.04), Vector3(0.14, 0.16, 0.05), Models.fin(TAG), true)
		s.xform = Transform3D.IDENTITY
	for x: float in [-0.12, 0.0, 0.12]:
		s.box(Vector3(x, 0.46, 0.06), Vector3(0.13, 0.12, 0.2), Models.fin(WHITE), true)
	# The sunglasses: two big lenses on the front of the face, a bridge, the arms back to the ears.
	s.xform = Transform3D(Basis(Vector3.RIGHT, -0.75), Vector3(0, 0.33, 0.36))
	for sgn: float in [-1.0, 1.0]:
		s.box(Vector3(0.23 * sgn, 0.0, 0.02), Vector3(0.4, 0.34, 0.1), Models.fin(SHADES), true)
		_strap(s, Vector3(0.23 * sgn - 0.1, -0.06, 0.08), Vector3(0.23 * sgn + 0.06, 0.1, 0.08), 0.05, GLINT)
	s.box(Vector3(0, 0.08, 0.02), Vector3(0.12, 0.09, 0.1), Models.fin(SHADES), true)
	s.xform = Transform3D.IDENTITY
	for sgn: float in [-1.0, 1.0]:
		_strap(s, Vector3(0.41 * sgn, 0.36, 0.3), Vector3(0.38 * sgn, 0.3, -0.06), 0.07, SHADES)
	s.xform = Transform3D.IDENTITY
	return s.mesh()


static func _jaw() -> ArrayMesh:
	var s := Models.Shape.new()
	_tube(s, [[0.0, 0.0, 0.2, 0.08], [0.3, -0.02, 0.22, 0.1], [0.6, -0.03, 0.2, 0.08]], 8, func(p: Vector3) -> Color: return PINK if p.z > 0.35 else WHITE)
	# A stalk of grass she never puts down.
	_strap(s, Vector3(0.12, 0.02, 0.52), Vector3(0.46, 0.0, 0.72), 0.035, Color("#7fbf4d"))
	_strap(s, Vector3(0.46, 0.0, 0.72), Vector3(0.62, 0.12, 0.74), 0.06, Color("#e6d36a"))
	return s.mesh()


## Origin at the hip, the hoof on y -1.05.
static func _leg(back: float) -> ArrayMesh:
	var s := Models.Shape.new()
	s.xform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO)  # the tube's +z is down
	_tube(s, [[-0.25, -0.05 * back, 0.17, 0.2 + 0.08 * back], [0.1, 0.0, 0.17, 0.19 + 0.06 * back], [0.45, 0.02, 0.115, 0.12],
			[0.6, 0.02, 0.125, 0.13], [0.9, 0.0, 0.1, 0.105]], 8, func(p: Vector3) -> Color: return BLACK if back > 0.5 and p.z < 0.3 else WHITE)
	_tube(s, [[0.88, 0.0, 0.12, 0.13], [1.05, 0.0, 0.15, 0.17]], 8, func(_p: Vector3) -> Color: return HOOF)
	return s.mesh()


static func _tail() -> ArrayMesh:
	var s := Models.Shape.new()
	_strap(s, Vector3.ZERO, Vector3(0, -0.12, -0.16), 0.1, WHITE)
	_strap(s, Vector3(0, -0.1, -0.15), Vector3(0, -0.85, -0.22), 0.075, WHITE)
	s.box(Vector3(0, -0.98, -0.22), Vector3(0.17, 0.32, 0.17), Models.fin(BLACK), true)
	return s.mesh()


## Her spot on the beach: a striped towel, a parasol behind her and a cool box. One mesh, origin on the sand,
## as modelled (the caller scales it by SIZE).
static func beach_mesh() -> ArrayMesh:
	var s := Models.Shape.new()
	for i in 9:
		s.box(Vector3(0, 0.03, -2.2 + i * 0.55), Vector3(2.5, 0.06, 0.55), Models.fin(Color("#2fa8c9") if i % 2 == 0 else WHITE))
	# The parasol stands off the hook's way, leaning towards her head.
	var top := Vector3(2.5, 3.1, 1.6)
	_strap(s, Vector3(3.1, 0.0, 1.9), top, 0.09, STEEL)
	for k in 10:
		var a := TAU * k / 10.0
		var b := TAU * (k + 1) / 10.0
		var rim := top + Vector3(0, -0.55, 0)
		var f := Models.fin(Color("#e2483d") if k % 2 == 0 else WHITE)
		var p := rim + Vector3(cos(a), 0, sin(a)) * 1.5
		var q := rim + Vector3(cos(b), 0, sin(b)) * 1.5
		s.tri(top + Vector3(0, 0.1, 0), p, q, f, Vector3(cos(a), 1.5, sin(a)))
		s.tri(top + Vector3(0, 0.02, 0), p, q, Models.fin(Color("#b9b2a6")), Vector3.DOWN)
	s.box(Vector3(-2.0, 0.3, 0.4), Vector3(0.6, 0.6, 0.9), Models.fin(Color("#3a6fd1")))
	s.box(Vector3(-2.0, 0.65, 0.4), Vector3(0.66, 0.12, 0.96), Models.fin(WHITE), true)
	return s.mesh()


## Low sand streaks picked up by the rotor over Mućka's towel. One surface in the actor material.
static func wash_mesh() -> ArrayMesh:
	var s := Models.Shape.new()
	for i in 18:
		var dir := Vector3.FORWARD.rotated(Vector3.UP, i * TAU / 18.0)
		var across := dir.cross(Vector3.UP)
		var a := dir * (3.0 + float(i % 5) * 1.4) + Vector3.UP * (0.22 + 0.06 * (i % 3))
		var b := a + dir * (1.1 + 0.3 * (i % 4)) + across * 0.42
		var paint := Models.fin(Color("#f3d5a0") if i % 2 == 0 else Color("#c5a077"))
		s.tri(a, b, a + across * 0.28, paint, Vector3.UP)
	return s.mesh()


## The steel hook at the end of the approaching line. Its throat is at the harness ring.
static func hook_mesh() -> ArrayMesh:
	var s := Models.Shape.new()
	_strap(s, Vector3(0, 0.65, 0), Vector3(0, 0.05, 0), 0.21, STEEL)
	_strap(s, Vector3(0, 0.05, 0), Vector3(0.23, -0.19, 0), 0.21, STEEL)
	_strap(s, Vector3(0.23, -0.19, 0), Vector3(0.43, 0.08, 0), 0.18, STEEL)
	return s.mesh()
