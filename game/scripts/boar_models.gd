extends RefCounted
## The wild boar family: boar.gd's toy boar (big head, pink nose disc, white tusks, mohawk, googly eyes) as
## one mesh for a MultiMesh, with boar.gdshader to walk it. F 2026-12-23: the funny boars stay, they only
## looked flat. boar.gd's colours went to the renderer unconverted, so the dark coat came out pale, and its
## faces took no light from the right side; here the blocks have cut edges, true colours and real light, and
## the eyes wrap round the corner of the head, so a boar has a face from the side too.
##
## Everything faces -z with the ground at y 0, at life size (the sow 1.0 m to the mohawk's foot; a piglet is
## the same boar at half size with a bigger head, stripes and no tusks); callers scale it. The walk takes the
## metres covered, not a clock, so the hooves don't slide:
##   phase = BoarModels.step(phase, metres_moved, speed, scale, kind)
##   custom = BoarModels.custom(kind, phase, BoarModels.gait(speed, scale, kind), graze, extra, tone)

const SHADER := preload("res://shaders/boar.gdshader")

enum { SOW, PIGLET }

## Hip height by kind: the shader has the same numbers.
const HIP := [0.4, 0.2]
## How far a hoof travels on the ground, against the hip's height.
const REACH := 1.0
## How much the body stands over boar.gd's: longer legs, for a walk that isn't a shuffle.
const LIFT := 0.07

## What a vertex moves with (UV.y); the legs in the order hind left, front left, hind right, front right.
enum { BODY, HEAD, EAR, TAIL, LEG }
## Whose a facet is (UV.x): everybody's; coat, which a piglet has in its own colour; a grown boar's alone
## (the beard); a tusk; a piglet's stripe.
enum { ALL, FUR, GROWN, TUSK, STRIPE }

const COAT := Color("#7d5a43")
const COAT_LIGHT := Color("#8d694f")
const COAT_DARK := Color("#644634")
const BELLY := Color("#523a2c")
const MANE := Color("#33231b")
const MANE_TIP := Color("#d3ab70")
const FACE := Color("#a07c60")
const CHEEK := Color("#c4a789")
const SNOUT := Color("#b08d70")
const NOSE := Color("#d99590")
const NOSTRIL := Color("#3a1f1c")
const BLUSH := Color("#e58583")
const EAR_IN := Color("#b0705f")
const HOOF := Color("#2a1c16")
const IVORY := Color("#fbf4e4")
const EYE := Color("#141014")
const CREAM := Color("#e2c394")

static var _mesh: ArrayMesh
static var _material: ShaderMaterial


static func material() -> ShaderMaterial:
	if _material == null:
		_material = ShaderMaterial.new()
		_material.shader = SHADER
	return _material


static func mesh() -> ArrayMesh:
	if _mesh == null:
		var b := Builder.new()
		_boar(b)
		_mesh = b.done()
	return _mesh


## Where an animal of `kind` at `scale` is between standing (0), a walk (1), a trot (2) and a run (3) at
## `speed` m/s: a small one breaks into a trot sooner.
static func gait(speed: float, scale: float, kind: int) -> float:
	var v := speed / sqrt(9.81 * float(HIP[kind]) * scale)
	if v < 0.45:
		return clampf(v / 0.12, 0.0, 1.0)
	return 1.0 + smoothstep(0.45, 0.75, v) + smoothstep(1.3, 1.8, v)


## The ground one stride covers (m). A hoof goes back by REACH while it is down, so what is on the ground
## stays put.
static func stride(g: float, scale: float, kind: int) -> float:
	var down := lerpf(lerpf(0.62, 0.46, clampf(g - 1.0, 0.0, 1.0)), 0.32, clampf(g - 2.0, 0.0, 1.0))
	return REACH * float(HIP[kind]) * scale / down


## The phase after `metres` more at `speed`.
static func step(phase: float, metres: float, speed: float, scale: float, kind: int) -> float:
	return fposmod(phase + metres / stride(gait(speed, scale, kind), scale, kind), 1.0)


## The phase of one that stands or roots, `dt` seconds on: its nose and tail keep moving, its legs don't.
static func idle(phase: float, dt: float) -> float:
	return fposmod(phase + dt * 0.6, 1.0)


## `extra`: a boar's tusks, a young one's stripes. `graze` 0..1 the nose down. `tone` 0..1 dark to light.
static func custom(kind: int, phase: float, g: float, graze := 0.0, extra := false, tone := 0.5) -> Color:
	return Color(phase, g, graze, float(kind) + (2.0 if extra else 0.0) + clampf(tone, 0.0, 0.99))


# --- the shape -------------------------------------------------------------------------------------

## In boar.gd's measures: +z forward, the body LIFT higher; the builder turns it to face -z.
static func _boar(b: Builder) -> void:
	b.up = LIFT
	# The wedge: a small low rump, a deep belly, a high broad shoulder.
	b.block(Vector3(0, 0.51, -0.22), Vector2(0.44, 0.40), Vector2(0.56, 0.54), 0.42, COAT, 0.08)
	b.block(Vector3(0, 0.58, 0.14), Vector2(0.6, 0.6), Vector2(0.68, 0.66), 0.42, COAT, 0.1)
	b.block(Vector3(0, 0.87, 0.1), Vector2(0.34, 0.12), Vector2(0.46, 0.24), 0.44, COAT_LIGHT, 0.05)
	b.block(Vector3(0, 0.33, -0.02), Vector2(0.4, 0.14), Vector2(0.5, 0.14), 0.56, BELLY, 0.04)
	for s: float in [-1.0, 1.0]:
		# The ham and the shoulder blade stand proud of the side: the light breaks on them.
		b.block(Vector3(0.235 * s, 0.45, -0.27), Vector2(0.14, 0.3), Vector2(0.14, 0.36), 0.26, COAT_LIGHT, 0.045)
		b.block(Vector3(0.315 * s, 0.5, 0.17), Vector2(0.12, 0.38), Vector2(0.12, 0.44), 0.26, COAT_LIGHT, 0.045)
	b.kind = STRIPE
	# Two broad stripes a side, laid on the ham and on the shoulder: more of them flicker from far away.
	for s: float in [-1.0, 1.0]:
		b.box(Vector3(0.297 * s, 0.49, -0.27), Vector3(0.04, 0.075, 0.27), CREAM)
		b.box(Vector3(0.363 * s, 0.51, 0.17), Vector3(0.04, 0.075, 0.27), CREAM)
		b.box(Vector3(0.25 * s, 0.67, -0.22), Vector3(0.06, 0.075, 0.38), CREAM, Basis(Vector3.UP, 0.1 * s))
		b.box(Vector3(0.335 * s, 0.7, 0.15), Vector3(0.04, 0.075, 0.33), CREAM)
	b.kind = FUR
	# The mohawk: tallest at the hump, blond tips, leaning back.
	var crest := [[0.34, 0.27], [0.21, 0.33], [0.08, 0.3], [-0.05, 0.23], [-0.18, 0.17], [-0.31, 0.11]]
	for i in crest.size():
		var z: float = crest[i][0]
		var h: float = crest[i][1]
		var top := 0.98 - maxf(0.0, 0.1 - z) * 0.6
		var lean := Basis(Vector3.RIGHT, -0.32)
		b.kind = ALL
		b.box(Vector3(0, top + h * 0.42, z), Vector3(0.13, h, 0.145), MANE, lean)
		b.box(Vector3(0, top + h * 0.92, z - 0.13 * h), Vector3(0.12, 0.07, 0.13), MANE_TIP, lean)

	b.bone = HEAD
	b.kind = FUR
	var at := Vector3(0, 0.64, 0.33)
	b.block(at + Vector3(0, 0.06, 0.17), Vector2(0.6, 0.58), Vector2(0.5, 0.44), 0.38, COAT, 0.075, Basis(), -0.05)
	b.block(at + Vector3(0, 0.0, 0.355), Vector2(0.45, 0.37), Vector2(0.38, 0.31), 0.07, FACE, 0.05)
	b.block(at + Vector3(0, -0.1, 0.55), Vector2(0.34, 0.29), Vector2(0.28, 0.25), 0.36, SNOUT, 0.05)
	b.kind = ALL
	b.block(at + Vector3(0, -0.095, 0.745), Vector2(0.27, 0.24), Vector2(0.24, 0.21), 0.05, NOSE, 0.03)
	b.box(at + Vector3(0, -0.238, 0.6), Vector3(0.2, 0.03, 0.2), NOSTRIL)  # the grin
	for s: float in [-1.0, 1.0]:
		b.box(at + Vector3(0.055 * s, -0.09, 0.772), Vector3(0.055, 0.08, 0.012), NOSTRIL)
		# The eye sits on the corner: a white block, its pupil round the same corner, a heavy brow.
		b.box(at + Vector3(0.185 * s, 0.1, 0.35), Vector3(0.15, 0.13, 0.12), Color.WHITE)
		b.box(at + Vector3(0.198 * s, 0.09, 0.372), Vector3(0.14, 0.08, 0.09), EYE)
		b.box(at + Vector3(0.19 * s, 0.195, 0.345), Vector3(0.2, 0.055, 0.17), MANE, Basis(Vector3.BACK, 0.2 * s))
		b.box(at + Vector3(0.19 * s, -0.05, 0.375), Vector3(0.09, 0.055, 0.04), BLUSH)
		b.kind = GROWN
		b.block(at + Vector3(0.235 * s, -0.16, 0.3), Vector2(0.16, 0.2), Vector2(0.12, 0.16), 0.2, CHEEK, 0.03)
		b.kind = TUSK
		b.box(at + Vector3(0.18 * s, -0.19, 0.62), Vector3(0.1, 0.1, 0.13), IVORY)
		b.box(at + Vector3(0.215 * s, -0.07, 0.65), Vector3(0.095, 0.22, 0.095), IVORY, Basis(Vector3.BACK, -0.3 * s))
		b.box(at + Vector3(0.265 * s, 0.05, 0.64), Vector3(0.07, 0.11, 0.07), IVORY, Basis(Vector3.BACK, -0.6 * s))
		b.kind = ALL
		b.bone = EAR
		var e := Basis(Vector3.BACK, -0.35 * s)
		var ear := at + Vector3(0.2 * s, 0.3, 0.1)
		b.block(ear + e * Vector3(0, 0.06, 0), Vector2(0.15, 0.17), Vector2(0.14, 0.16), 0.08, MANE, 0.03, e)
		b.box(ear + e * Vector3(0, 0.17, 0), Vector3(0.09, 0.1, 0.065), MANE, e)
		b.box(ear + e * Vector3(0, 0.08, 0.042), Vector3(0.075, 0.1, 0.012), EAR_IN, e)
		b.bone = HEAD

	b.bone = TAIL
	b.box(Vector3(0, 0.53, -0.45), Vector3(0.05, 0.22, 0.05), COAT_DARK, Basis(Vector3.RIGHT, -0.2))
	b.box(Vector3(0, 0.40, -0.475), Vector3(0.095, 0.11, 0.085), MANE)

	b.up = 0.0
	for limb in 4:
		b.bone = LEG + limb
		var x := 0.185 * (1.0 if limb < 2 else -1.0)
		var z := 0.2 if limb % 2 == 1 else -0.28
		b.kind = FUR
		b.block(Vector3(x, 0.24, z), Vector2(0.17, 0.32), Vector2(0.17, 0.32), 0.18, COAT_DARK, 0.03)
		b.kind = ALL
		b.block(Vector3(x, 0.05, z + 0.012), Vector2(0.185, 0.1), Vector2(0.185, 0.1), 0.21, HOOF, 0.025)


class Builder:
	extends RefCounted
	var st := SurfaceTool.new()
	var bone := 0
	var kind := FUR
	var up := 0.0

	func _init() -> void:
		st.begin(Mesh.PRIMITIVE_TRIANGLES)

	func done() -> ArrayMesh:
		st.index()
		var m := st.commit()
		# Every pose of either animal.
		m.custom_aabb = AABB(Vector3(-0.6, -0.1, -1.3), Vector3(1.2, 1.65, 2.0))
		return m

	## A flat facet of a convex block round `mid`, whatever the corners' order.
	func facet(p: Array, mid: Vector3, col: Color) -> void:
		var n := ((p[1] as Vector3) - (p[0] as Vector3)).cross((p[2] as Vector3) - (p[0] as Vector3))
		if n.length_squared() < 1e-14:
			return
		n = n.normalized()
		var out := n.dot((p[0] as Vector3) - mid) > 0.0
		if not out:
			n = -n
		# Tops a touch lighter, undersides darker (the low-poly look's free shade).
		var c := col * (0.93 + 0.1 * n.y)
		c.a = 1.0
		for i in p.size() - 2:
			for k: int in ([0, i + 2, i + 1] if out else [0, i + 1, i + 2]):
				var v: Vector3 = p[k]
				st.set_color(c)
				st.set_normal(Vector3(-n.x, n.y, -n.z))
				st.set_uv(Vector2(float(kind), float(bone)))
				st.add_vertex(Vector3(-v.x, v.y + up, -v.z))

	func box(c: Vector3, s: Vector3, col: Color, b := Basis()) -> void:
		block(c, Vector2(s.x, s.y), Vector2(s.x, s.y), s.z, col, 0.0, b)

	## A block along z, `back` and `front` its end faces (the front `dy` higher), every edge cut by `cut`.
	func block(c: Vector3, back: Vector2, front: Vector2, l: float, col: Color, cut := 0.0, b := Basis(), dy := 0.0) -> void:
		var rings: Array = []
		if cut <= 0.0:
			rings = [_ring(back, 0.0, -l * 0.5, 0.0), _ring(front, 0.0, l * 0.5, dy)]
		else:
			var k := cut / l
			rings = [_ring(back - Vector2.ONE * cut * 1.4, cut * 0.7, -l * 0.5, 0.0), _ring(back.lerp(front, k), cut, -l * 0.5 + cut, dy * k),
					_ring(front.lerp(back, k), cut, l * 0.5 - cut, dy * (1.0 - k)), _ring(front - Vector2.ONE * cut * 1.4, cut * 0.7, l * 0.5, dy)]
		for r: Array in rings:
			for i in r.size():
				r[i] = c + b * (r[i] as Vector3)
		var n: int = rings[0].size()
		var mid := c + b * Vector3(0, dy * 0.5, 0)
		for i in rings.size() - 1:
			for k in n:
				var j := (k + 1) % n
				facet([rings[i][k], rings[i][j], rings[i + 1][j], rings[i + 1][k]], mid, col)
		facet(rings[0], mid, col)
		facet(rings[rings.size() - 1], mid, col)

	func _ring(s: Vector2, cut: float, z: float, dy: float) -> Array:
		var h := s * 0.5
		if cut <= 0.0:
			return [Vector3(h.x, h.y + dy, z), Vector3(-h.x, h.y + dy, z), Vector3(-h.x, -h.y + dy, z), Vector3(h.x, -h.y + dy, z)]
		return [Vector3(h.x - cut, h.y + dy, z), Vector3(-h.x + cut, h.y + dy, z), Vector3(-h.x, h.y - cut + dy, z), Vector3(-h.x, -h.y + cut + dy, z),
				Vector3(-h.x + cut, -h.y + dy, z), Vector3(h.x - cut, -h.y + dy, z), Vector3(h.x, -h.y + cut + dy, z), Vector3(h.x, h.y - cut + dy, z)]
