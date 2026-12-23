extends RefCounted
## The low-poly wild boar family (F 2026-12-23: "good boars, not flat ones"): a sow, a tusked boar and a
## striped piglet in one mesh, drawn by one MultiMesh with boar.gdshader, which walks them. High narrow
## shoulders, a back that falls to a small rump, a third of the length in a wedge of a head, a dark
## crest: what tells a boar from a pig at the driving zoom. Big flat facets, no bristles or faces.
##
## Everything faces -z with the ground at y 0, at life size (the sow 0.9 m tall, 1.5 m long; the piglet
## 0.46 m); callers scale it. The walk takes the metres covered, not a clock, so the hooves don't slide:
##   phase = BoarModels.step(phase, metres_moved, speed, scale, kind)
##   custom = BoarModels.custom(kind, phase, BoarModels.gait(speed, scale, kind), graze, extra, tone)

const SHADER := preload("res://shaders/boar.gdshader")

enum { SOW, PIGLET }

## [hip height, upper leg, lower leg, front hip z, hind hip z, neck y, neck z, tail y, tail z]: the shader
## has the same numbers.
const RIG := [
	[0.47, 0.25, 0.27, -0.27, 0.35, 0.66, -0.36, 0.62, 0.53],
	[0.25, 0.135, 0.145, -0.13, 0.17, 0.345, -0.17, 0.33, 0.255],
]
const REACH := 0.8

enum { BODY, HEAD, EAR, TAIL, UPPER, LOWER = 8, HOOF = 12, TUSK = 16 }

const BACK := Color("#67574a")
const FLANK := Color("#99836c")
const LOW := Color("#6f5d4e")
const BELLY := Color("#4c4037")
const CREST := Color("#2a2320")
const FACE := Color("#8a745f")
const CHEEK := Color("#b8a48b")
const DISC := Color("#6e5650")
const EARS := Color("#54463b")
const SOCK := Color("#332a26")
const NAIL := Color("#15110f")
const IVORY := Color("#f3ead6")
const P_COAT := Color("#946c49")
const P_SPINE := Color("#54351f")
## Between the stripes, darker than the coat so that they read from far away.
const P_DARK := Color("#5e4029")
const P_STRIPE := Color("#efd4a4")
const P_BELLY := Color("#b8966e")
const P_LEG := Color("#6a4c35")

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
		_sow(b)
		b.off = 10.0
		_piglet(b)
		_mesh = b.done()
	return _mesh


## Where an animal of `kind` at `scale` is between standing (0), a walk (1), a trot (2) and a run (3) at
## `speed` m/s: a small one breaks into a trot sooner.
static func gait(speed: float, scale: float, kind: int) -> float:
	var v := speed / sqrt(9.81 * float(RIG[kind][0]) * scale)
	if v < 0.45:
		return clampf(v / 0.12, 0.0, 1.0)
	return 1.0 + smoothstep(0.45, 0.75, v) + smoothstep(1.3, 1.8, v)


## The ground one stride covers (m). A hoof goes back by REACH while it is down, so what is on the ground
## stays put.
static func stride(g: float, scale: float, kind: int) -> float:
	var down := lerpf(lerpf(0.66, 0.46, clampf(g - 1.0, 0.0, 1.0)), 0.32, clampf(g - 2.0, 0.0, 1.0))
	return REACH * float(RIG[kind][0]) * scale / down


## The phase after `metres` more at `speed`.
static func step(phase: float, metres: float, speed: float, scale: float, kind: int) -> float:
	return fposmod(phase + metres / stride(gait(speed, scale, kind), scale, kind), 1.0)


## The phase of one that stands or roots, `dt` seconds on: its nose and tail keep moving, its legs don't.
static func idle(phase: float, dt: float) -> float:
	return fposmod(phase + dt * 0.6, 1.0)


## `extra`: a boar's tusks, a young one's stripes. `graze` 0..1 the nose down. `tone` 0..1 dark to light.
static func custom(kind: int, phase: float, g: float, graze := 0.0, extra := false, tone := 0.5) -> Color:
	return Color(phase, g, graze, float(kind) + (2.0 if extra else 0.0) + clampf(tone, 0.0, 0.99))


# --- the shapes ------------------------------------------------------------------------------------

static func _sow(b: Builder) -> void:
	# [z, bottom, top, half width]
	var flank := [CREST, BACK, FLANK, LOW, BELLY]
	b.trunk([[-0.45, 0.40, 0.80, 0.12], [-0.29, 0.33, 0.90, 0.185], [-0.05, 0.285, 0.875, 0.215],
			[0.2, 0.3, 0.8, 0.21], [0.42, 0.35, 0.73, 0.18], [0.55, 0.45, 0.65, 0.1]], flank, BODY)
	# The head: a ruff at the neck, the brow, then a long straight wedge to the disc.
	b.trunk([[-0.30, 0.40, 0.87, 0.165], [-0.50, 0.365, 0.83, 0.165], [-0.65, 0.37, 0.71, 0.128]],
			[CREST, BACK, FLANK, CHEEK, LOW], HEAD)
	b.trunk([[-0.65, 0.37, 0.71, 0.128], [-0.79, 0.375, 0.605, 0.086], [-0.93, 0.39, 0.55, 0.068]],
			[BACK, FACE, FACE, CHEEK, LOW], HEAD, DISC)
	_crest(b, [[-0.52, 0.80, 0.0], [-0.40, 0.85, 0.075], [-0.24, 0.89, 0.085], [0.0, 0.855, 0.06], [0.24, 0.77, 0.0]], 0.05)
	for s: float in [-1.0, 1.0]:
		b.spike([Vector3(0.03 * s, 0.8, -0.54), Vector3(0.17 * s, 0.69, -0.5), Vector3(0.1 * s, 0.75, -0.41)],
				Vector3(0.19 * s, 0.905, -0.43), EARS, EAR)
		b.spike([Vector3(0.05 * s, 0.44, -0.87), Vector3(0.095 * s, 0.44, -0.83), Vector3(0.06 * s, 0.44, -0.78)],
				Vector3(0.125 * s, 0.55, -0.85), IVORY, TUSK)
		b.box(Vector3(0.087 * s, 0.615, -0.675), Vector3(0.03, 0.035, 0.04), NAIL, HEAD)
	_tail(b, 0.62, 0.53, 0.3, 0.022, LOW, CREST)
	for limb in 4:
		_leg(b, SOW, limb, 0.115, Vector2(0.06, 0.1) if limb % 2 == 1 else Vector2(0.07, 0.12), Vector2(0.056, 0.068), 0.044, FLANK, SOCK)


static func _piglet(b: Builder) -> void:
	# Short and round, the head big for the body, the snout short.
	var coat := [P_SPINE, P_STRIPE, P_DARK, P_STRIPE, P_COAT, P_BELLY]
	b.trunk([[-0.2, 0.2, 0.40, 0.065], [-0.12, 0.165, 0.435, 0.1], [0.03, 0.155, 0.44, 0.112],
			[0.17, 0.175, 0.41, 0.102], [0.265, 0.235, 0.35, 0.05]], coat, BODY)
	b.trunk([[-0.12, 0.2, 0.43, 0.09], [-0.2, 0.2, 0.425, 0.092]], coat, HEAD)
	b.trunk([[-0.2, 0.2, 0.425, 0.092], [-0.325, 0.205, 0.345, 0.062], [-0.405, 0.212, 0.293, 0.038]],
			[P_SPINE, P_COAT, P_COAT, P_COAT, P_BELLY, P_BELLY], HEAD, DISC)
	for s: float in [-1.0, 1.0]:
		b.spike([Vector3(0.018 * s, 0.415, -0.25), Vector3(0.095 * s, 0.36, -0.23), Vector3(0.055 * s, 0.39, -0.175)],
				Vector3(0.112 * s, 0.48, -0.19), P_SPINE, EAR)
		b.box(Vector3(0.056 * s, 0.315, -0.295), Vector3(0.02, 0.024, 0.026), NAIL, HEAD)
	_tail(b, 0.33, 0.255, 0.13, 0.012, P_COAT, P_SPINE)
	for limb in 4:
		_leg(b, PIGLET, limb, 0.06, Vector2(0.036, 0.055) if limb % 2 == 1 else Vector2(0.042, 0.072), Vector2(0.03, 0.036), 0.0235, P_COAT, P_LEG)


## A leg hanging straight down from its hip: the thigh, the shin (its top ring moves with the thigh, so
## the knee never gapes) and the hoof.
static func _leg(b: Builder, kind: int, limb: int, x: float, top: Vector2, knee: Vector2, ankle: float, thigh: Color, sock: Color) -> void:
	var rig: Array = RIG[kind]
	var hip: float = rig[0]
	var z: float = rig[3] if limb % 2 == 1 else rig[4]
	var k := float(hip) - float(rig[1])
	x *= -1.0 if limb < 2 else 1.0
	var rows: Array = [b.ring(x, hip + top.y * 0.3, z, top), b.ring(x, k, z, knee), b.ring(x, k - float(rig[2]) + ankle * 1.2, z, Vector2(ankle, ankle))]
	b.tube(rows[0], rows[1], thigh, UPPER + limb, UPPER + limb)
	b.tube(rows[1], rows[2], sock, UPPER + limb, LOWER + limb)
	var h := ankle * 1.9
	b.tube(b.ring(x, h, z, Vector2(ankle, ankle) * 1.02), b.ring(x, 0.0, z - ankle * 0.4, Vector2(ankle * 1.25, ankle * 1.6)), NAIL, HOOF + limb, HOOF + limb)


static func _tail(b: Builder, y: float, z: float, l: float, r: float, c: Color, tuft: Color) -> void:
	b.tube(b.ring(0, y, z, Vector2(r, r)), b.ring(0, y - l * 0.7, z, Vector2(r, r) * 0.7), c, TAIL, TAIL)
	b.tube(b.ring(0, y - l * 0.65, z, Vector2(r, r) * 1.5), b.ring(0, y - l, z, Vector2(r, r) * 0.3), tuft, TAIL, TAIL)


## The bristles along the spine as one ridge: [z, the back's height there, how far it stands up]. In front
## of the shoulders it belongs to the head, so it bends with the neck.
static func _crest(b: Builder, line: Array, w: float) -> void:
	for i in line.size() - 1:
		var p: Array = line[i]
		var q: Array = line[i + 1]
		var bp := HEAD if i < 1 else BODY
		var bq := HEAD if i + 1 < 1 else BODY
		for s: float in [-1.0, 1.0]:
			var a := Vector3(w * s, float(p[1]) - 0.03, p[0])
			var c := Vector3(w * s, float(q[1]) - 0.03, q[0])
			var a2 := Vector3(0, float(p[1]) + float(p[2]), p[0])
			var c2 := Vector3(0, float(q[1]) + float(q[2]), q[0])
			b.quad(a, c, c2, a2, CREST, Vector3(s, 0.6, 0), [bp, bq, bq, bp])


class Builder:
	extends RefCounted
	var st := SurfaceTool.new()
	## Added to UV.x: whose vertices these are.
	var off := 0.0

	func _init() -> void:
		st.begin(Mesh.PRIMITIVE_TRIANGLES)

	func done() -> ArrayMesh:
		st.index()
		var m := st.commit()
		# Every pose of either animal.
		m.custom_aabb = AABB(Vector3(-0.45, -0.1, -1.15), Vector3(0.9, 1.25, 2.0))
		return m

	## A flat facet that faces `out`; `bones` one a corner.
	func tri(p: Array[Vector3], c: Color, out: Vector3, bones: Array, part := 0.0) -> void:
		var n := (p[1] - p[0]).cross(p[2] - p[0])
		if n.length_squared() < 1e-14:
			return
		n = n.normalized()
		var order := [0, 2, 1]
		if n.dot(out) < 0.0:
			n = -n
			order = [0, 1, 2]
		for k: int in order:
			st.set_color(c)
			st.set_normal(n)
			st.set_uv(Vector2(part + off, float(bones[k])))
			st.add_vertex(p[k])

	func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, out: Vector3, bones: Array, part := 0.0) -> void:
		tri([a, b, c], col, out, [bones[0], bones[1], bones[2]], part)
		tri([a, c, d], col, out, [bones[0], bones[2], bones[3]], part)

	## Sections across z, [z, bottom, top, half width], coloured from the spine down to the belly by `bands`
	## (the first straddles the spine, the last the belly). Both ends are closed, the front one in `tip`.
	func trunk(rows: Array, bands: Array, bone: int, tip := Color.TRANSPARENT) -> void:
		var n := bands.size()
		var m := (n - 1) * 2
		var pts: Array = []
		for r: Array in rows:
			var ring: Array[Vector3] = []
			for k in m:
				var a := PI * (float(k) + 0.5) / float(n - 1)
				var y := (float(r[1]) + float(r[2])) * 0.5
				# Fuller below than above: the widest line sits under the middle.
				ring.append(Vector3(sin(a) * float(r[3]) * (0.86 if cos(a) > 0.5 else 1.0), y + cos(a) / cos(PI * 0.5 / float(n - 1)) * (float(r[2]) - y), r[0]))
			pts.append(ring)
		var bones := [bone, bone, bone, bone]
		for i in rows.size() - 1:
			for k in m:
				var j := (k + 1) % m
				var band := k + 1 if k + 1 < n else m - k - 1
				var c: Color = bands[band]
				var part := 1.0 if c == P_STRIPE or c == P_DARK else 0.0
				var out: Vector3 = pts[i][k] + pts[i][j] + pts[i + 1][k] + pts[i + 1][j]
				var mid := (float(rows[i][1]) + float(rows[i][2]) + float(rows[i + 1][1]) + float(rows[i + 1][2]))
				quad(pts[i][k], pts[i][j], pts[i + 1][j], pts[i + 1][k], c, Vector3(out.x, out.y - mid, 0), bones, part)
		for end: int in [0, rows.size() - 1]:
			var ring: Array = pts[end]
			var front := float(rows[end][0]) < float(rows[rows.size() - 1 - end][0])
			var c: Color = tip if front and tip.a > 0.0 else bands[n - 2]
			for k in range(1, m - 1):
				tri([ring[0], ring[k], ring[k + 1]], c, Vector3(0, 0, -1 if front else 1), bones)

	func ring(x: float, y: float, z: float, r: Vector2) -> Array[Vector3]:
		var out: Array[Vector3] = []
		for q: Vector2 in [Vector2(1, 0.45), Vector2(0, 1), Vector2(-1, 0.45), Vector2(-1, -0.45), Vector2(0, -1), Vector2(1, -0.45)]:
			out.append(Vector3(x + q.x * r.x, y, z + q.y * r.y))
		return out

	func tube(a: Array[Vector3], b: Array[Vector3], c: Color, bone_a: int, bone_b: int) -> void:
		var mid := (a[0] + a[3] + b[0] + b[3]) * 0.25
		for k in a.size():
			var j := (k + 1) % a.size()
			quad(a[k], a[j], b[j], b[k], c, (a[k] + a[j] + b[k] + b[j]) * 0.25 - mid, [bone_a, bone_a, bone_b, bone_b])

	func spike(base: Array, top: Vector3, c: Color, bone: int) -> void:
		var mid: Vector3 = (base[0] + base[1] + base[2] + top) * 0.25
		for k in 3:
			var p: Array[Vector3] = [base[k], base[(k + 1) % 3], top]
			tri(p, c, (p[0] + p[1] + p[2]) / 3.0 - mid, [bone, bone, bone])

	func box(at: Vector3, size: Vector3, c: Color, bone: int) -> void:
		for axis in 3:
			for s: float in [-1.0, 1.0]:
				var n := Vector3.ZERO
				n[axis] = s
				var u := Vector3.ZERO
				u[(axis + 1) % 3] = size[(axis + 1) % 3] * 0.5
				var v := Vector3.ZERO
				v[(axis + 2) % 3] = size[(axis + 2) % 3] * 0.5
				var o := at + n * size * 0.5
				quad(o - u - v, o + u - v, o + u + v, o - u + v, c, n, [bone, bone, bone, bone])
