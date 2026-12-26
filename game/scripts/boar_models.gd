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
		# Loaded here, not preloaded: a const shader leaves engine objects at exit (TD-22).
		_material.shader = load("res://shaders/boar.gdshader")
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

## In boar.gd's measures: +z forward, the body LIFT higher; the builder turns it to face -z. Few long joined
## forms, each with rounded edges, not a pile of blocks (F 2026-12-23).
static func _boar(b: Builder) -> void:
	b.up = LIFT
	# [z, bottom, top, half width, edge]: from the small rump over the belly to the high shoulder; the head
	# starts inside it at the same width, so the two are one shape.
	b.loft([[-0.47, 0.42, 0.66, 0.12, 0.08], [-0.40, 0.33, 0.755, 0.215, 0.12], [-0.17, 0.27, 0.85, 0.275, 0.14],
			[0.1, 0.25, 0.97, 0.325, 0.16], [0.3, 0.29, 1.0, 0.33, 0.17], [0.42, 0.36, 0.95, 0.28, 0.16]], [COAT, COAT, COAT, COAT, COAT], BELLY, true)
	b.kind = ALL
	_mohawk(b)

	b.bone = HEAD
	b.kind = FUR
	b.loft([[0.22, 0.36, 0.95, 0.29, 0.16], [0.36, 0.345, 0.985, 0.322, 0.16], [0.54, 0.375, 0.945, 0.3, 0.13], [0.67, 0.4, 0.86, 0.262, 0.1],
			[0.75, 0.425, 0.71, 0.18, 0.07], [0.98, 0.44, 0.655, 0.148, 0.055], [1.06, 0.445, 0.65, 0.145, 0.055]], [COAT, COAT, COAT, FACE, SNOUT, SNOUT])
	b.kind = ALL
	b.loft([[1.05, 0.425, 0.67, 0.155, 0.06], [1.09, 0.425, 0.67, 0.155, 0.06], [1.105, 0.445, 0.65, 0.135, 0.05]], [NOSE, NOSE])
	for s: float in [-1.0, 1.0]:
		b.box(Vector3(0.058 * s, 0.55, 1.105), Vector3(0.05, 0.09, 0.012), NOSTRIL)
		# The eye wraps round the corner of the head, under one heavy brow.
		b.block(Vector3(0.215 * s, 0.735, 0.655), Vector2(0.17, 0.15), Vector2(0.14, 0.15), 0.15, Color.WHITE, 0.025)
		b.block(Vector3(0.232 * s, 0.725, 0.683), Vector2(0.155, 0.09), Vector2(0.125, 0.09), 0.115, EYE, 0.02)
		b.block(Vector3(0.21 * s, 0.835, 0.64), Vector2(0.22, 0.075), Vector2(0.2, 0.06), 0.21, MANE, 0.022, Basis(Vector3.BACK, 0.22 * s))
		b.kind = TUSK
		# One curved tusk, from the lip out and up to a point.
		b.tube([Vector3(0.12 * s, 0.47, 0.93), Vector3(0.205 * s, 0.485, 0.955), Vector3(0.245 * s, 0.60, 0.965), Vector3(0.235 * s, 0.76, 0.94)],
				[0.05, 0.058, 0.05, 0.016], IVORY)
		b.kind = ALL
		b.bone = EAR
		var e := Basis(Vector3.BACK, -0.38 * s) * Basis(Vector3.RIGHT, -PI * 0.5)
		var ear := Vector3(0.2 * s, 0.9, 0.42)
		# [up along the ear, back, front, half width, edge]
		b.loft([[0.0, -0.05, 0.04, 0.085, 0.03], [0.1, -0.045, 0.04, 0.1, 0.03], [0.2, -0.03, 0.03, 0.07, 0.025], [0.27, -0.012, 0.012, 0.02, 0.01]],
				[MANE, MANE, MANE], Color.TRANSPARENT, false, ear, e)
		b.box(ear + Basis(Vector3.BACK, -0.38 * s) * Vector3(0, 0.12, 0.04), Vector3(0.09, 0.12, 0.012), EAR_IN, Basis(Vector3.BACK, -0.38 * s))
		b.bone = HEAD

	b.bone = TAIL
	b.tube([Vector3(0, 0.63, -0.42), Vector3(0, 0.52, -0.48), Vector3(0, 0.43, -0.49)], [0.032, 0.026, 0.026], COAT_DARK)
	b.tube([Vector3(0, 0.45, -0.49), Vector3(0, 0.39, -0.495), Vector3(0, 0.29, -0.49)], [0.03, 0.05, 0.012], MANE)

	b.up = 0.0
	var down := Basis(Vector3.RIGHT, PI * 0.5)
	for limb in 4:
		b.bone = LEG + limb
		b.kind = FUR
		var side := 1.0 if limb < 2 else -1.0
		# A leg grows out of the ham or the shoulder and narrows to the hoof: [down from its top, front, back, half width, edge].
		if limb % 2 == 1:
			b.loft([[0.0, -0.09, 0.09, 0.1, 0.06], [0.1, -0.145, 0.145, 0.155, 0.08], [0.24, -0.135, 0.135, 0.155, 0.075], [0.4, -0.095, 0.095, 0.105, 0.05], [0.56, -0.085, 0.085, 0.09, 0.04]],
					[COAT, COAT, COAT, COAT_DARK], Color.TRANSPARENT, false, Vector3(0.19 * side, 0.64, 0.17), down)
		else:
			b.loft([[0.0, -0.1, 0.1, 0.09, 0.06], [0.1, -0.16, 0.15, 0.14, 0.08], [0.24, -0.15, 0.135, 0.145, 0.075], [0.4, -0.1, 0.09, 0.1, 0.05], [0.56, -0.085, 0.085, 0.09, 0.04]],
					[COAT, COAT, COAT, COAT_DARK], Color.TRANSPARENT, false, Vector3(0.165 * side, 0.64, -0.26), down)
		b.kind = ALL
		b.loft([[0.0, -0.09, 0.09, 0.095, 0.04], [0.09, -0.095, 0.115, 0.105, 0.045]], [HOOF], Color.TRANSPARENT, false,
				Vector3(0.19 * side, 0.09, 0.17) if limb % 2 == 1 else Vector3(0.165 * side, 0.09, -0.26), down)


## The mohawk: one comb from the brow to the rump, notched along the top, its edge blond.
static func _mohawk(b: Builder) -> void:
	# [z, where it stands on the back, how tall]
	var line := [[0.42, 0.9, 0.1], [0.37, 0.93, 0.26], [0.25, 0.94, 0.22], [0.19, 0.93, 0.35], [0.07, 0.9, 0.25], [0.01, 0.88, 0.33],
			[-0.11, 0.83, 0.19], [-0.17, 0.8, 0.25], [-0.29, 0.75, 0.1], [-0.4, 0.68, 0.05]]
	var low: Array = []
	var top: Array = []
	for p: Array in line:
		var y: float = p[1] + p[2]
		low.append([p[0] - 0.2 * float(p[2]), p[1], y - 0.05, 0.07, 0.02])
		top.append([p[0] - 0.2 * float(p[2]), y - 0.06, y + 0.015, 0.062, 0.025])
	low.reverse()
	top.reverse()
	var dark: Array = []
	dark.resize(line.size() - 1)
	dark.fill(MANE)
	var blond := dark.duplicate()
	blond.fill(MANE_TIP)
	b.loft(low, dark)
	b.loft(top, blond)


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

	## One form along z through `rows` [z, bottom, top, half width, edge]: a rounded square in section, a colour
	## for each stretch, its underside `under`; `striped` marks two bands along the sides as a piglet's.
	func loft(rows: Array, cols: Array, under := Color.TRANSPARENT, striped := false, at := Vector3.ZERO, b := Basis()) -> void:
		var own := kind
		var rings: Array = []
		var mids: Array[Vector3] = []
		for r: Array in rows:
			var ring := _round(float(r[1]), float(r[2]), float(r[3]), float(r[4]), float(r[0]), striped)
			for i in ring.size():
				ring[i] = at + b * (ring[i] as Vector3)
			rings.append(ring)
			mids.append(at + b * Vector3(0, (float(r[1]) + float(r[2])) * 0.5, r[0]))
		var n: int = rings[0].size()
		var half := n / 2
		for i in rings.size() - 1:
			for k in n:
				var j := (k + 1) % n
				# Down one side k runs 0.. half - 1, up the other the same places come in reverse.
				var place := k if k < half else n - 2 - k
				var c: Color = under if under.a > 0.0 and (place == half - 1 or k == half - 1) else cols[i]
				kind = STRIPE if striped and place in [3, 5] else own
				var q := [rings[i][k], rings[i][j], rings[i + 1][j], rings[i + 1][k]]
				var mid := (mids[i] + mids[i + 1]) * 0.5
				facet([q[0], q[1], q[2]], mid, c)
				facet([q[0], q[2], q[3]], mid, c)
		kind = own
		facet(rings[0], (mids[0] + mids[1]) * 0.5, cols[0])
		facet(rings[rings.size() - 1], (mids[mids.size() - 1] + mids[mids.size() - 2]) * 0.5, cols[cols.size() - 1])

	## Down the +x side from the top, then up the -x side: two points a corner, and one between, for a soft edge.
	func _round(lo: float, hi: float, w: float, cut: float, z: float, striped: bool) -> Array:
		var c := minf(cut, minf(w, (hi - lo) * 0.5) * 0.95)
		var m := c * 0.3
		var side: Array[Vector2] = [Vector2(w - c, hi), Vector2(w - m, hi - m), Vector2(w, hi - c)]
		if striped:
			for f: float in [0.17, 0.36, 0.56]:
				side.append(Vector2(w, lerpf(hi - c, lo + c, f)))
		side.append_array([Vector2(w, lo + c), Vector2(w - m, lo + m), Vector2(w - c, lo)])
		var out: Array = []
		for p in side:
			out.append(Vector3(p.x, p.y, z))
		side.reverse()
		for p in side:
			out.append(Vector3(-p.x, p.y, z))
		return out

	## A six-sided horn along `path`, `r` thick at each point.
	func tube(path: Array, r: Array, col: Color) -> void:
		var rings: Array = []
		for i in path.size():
			var dir: Vector3 = ((path[mini(i + 1, path.size() - 1)] as Vector3) - (path[maxi(i - 1, 0)] as Vector3)).normalized()
			var u := dir.cross(Vector3.BACK if absf(dir.z) < 0.8 else Vector3.UP).normalized()
			var v := dir.cross(u)
			var ring: Array = []
			for k in 6:
				ring.append((path[i] as Vector3) + (u * cos(TAU * k / 6.0) + v * sin(TAU * k / 6.0)) * float(r[i]))
			rings.append(ring)
		for i in path.size() - 1:
			var mid: Vector3 = ((path[i] as Vector3) + (path[i + 1] as Vector3)) * 0.5
			for k in 6:
				facet([rings[i][k], rings[i][(k + 1) % 6], rings[i + 1][(k + 1) % 6], rings[i + 1][k]], mid, col)
		facet(rings[0], path[1], col)
		facet(rings[path.size() - 1], path[path.size() - 2], col)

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
