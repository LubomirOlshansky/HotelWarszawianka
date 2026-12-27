extends "res://scripts/river/river_life.gd"
## The floating grandstand. Boats point up the course, fans look across it.
const Life := preload("res://scripts/river/river_life.gd")
const HOT := Color("#ff186b")
const SUN := Color("#ffdf06")
const POOL := Color("#00e2d5")
const BLUE := Color("#154ef3")
const LIME := Color("#b3f617")
const ORANGE := Color("#ff6812")
const PLUM := Color("#8422dc")
const PEACH := Color("#ffb77e")
const TAN := Color("#bb7048")


static func craft(kind: int) -> ArrayMesh:
	var m := Life.new()
	match kind:
		0: _melon(m)
		1: _swan(m)
		2: _bath(m)
		3: _boards(m)
		4: _kayak(m)
		5: _pierog(m)
		6: _sofa(m)
	return m.finish()


## A big open mouth and wraparound shades give even the seated fans a readable face.
## Keep the head on the body's beat when jumping so the chin follows the collar.
static func _fan(m: Life, shirt: Color, skin: Color, hair: Color, rate: float, phase: float, hop := 0.0) -> void:
	m.move(Vector3.ZERO, Y, 0, rate, phase, hop)
	m.b(Y * 0.27, Vector3(0.49, 0.58, 0.34), shirt)
	m.move(Y * 0.56, Y, 0.56 * signf(m.xform.basis.z.x), rate, phase, hop, 0.52)
	m.b(Vector3(0, 0.72, 0.03), Vector3(0.35, 0.36, 0.33), skin)
	m.b(Vector3(0, 0.89, -0.006), Vector3(0.394, 0.127, 0.39), hair)
	m.panel(Vector3(0, 0.637, 0.199), X * 0.05, Y * 0.042, INK, Z)
	m.panel(Vector3(0, 0.763, 0.199), X * 0.174, Y * 0.047, INK, Z)
	for s: float in SIDES:
		m.panel(Vector3(s * 0.105, 0.765, 0.202), X * 0.021, Vector3(0.024, 0.036, 0), POOL, Z)


## The fist and sleeve swing together. A jumper uses the same phase on both shoulders.
static func _wave(m: Life, side: float, ink: Color, skin: Color, rate: float, phase: float, hop := 0.0) -> void:
	var arm := Vector3(side * 0.223, 0.47, 0)
	var fist := arm + Vector3(side * 0.31, 0.54, 0.12)
	m.move(arm, Z, side * 0.61, rate, phase, hop, 0.55)
	m._limb(arm, fist, 0.15, ink)
	m.b(fist, Vector3.ONE * 0.205, skin)


## The cut face is a semicircle with a rolled green edge. Big black pips follow the curve.
static func _melon(m: Life) -> void:
	var red := Color("#ff2242")
	var centre := Vector3(0, 0.51, 1.03)
	var last: Array[Vector3] = []
	m.move(Vector3.ZERO, Y, 0, 0.91, 0.34, 0.09)
	for i in 11:
		var a := PI * i / 10.0
		var ray := Vector3(cos(a) * 1.89, 0, -sin(a) * 2.06)
		var row: Array[Vector3] = [centre + ray * 0.92 - Y * 0.73, centre + ray - Y * 0.28,
				centre + ray * 0.952 - Y * 0.09, centre + ray * 0.87]
		if i > 0:
			m.q(last[0], row[0], row[1], last[1], Color("#00954c") if i % 2 else Color("#00cb55"), ray)
			m.q(last[1], row[1], row[2], last[2], LIME, ray)
			m.q(last[2], row[2], row[3], last[3], Color("#fff7ad"), Y)
			m.t(centre, last[3], row[3], red, Y)
			m.t(centre - Y * 0.73, last[0], row[0], INK, -Y)
		if i == 0 or i == 10:
			m.t(centre, row[3], row[2], red, Z)
			m.q(centre, row[2], row[1], centre - Y * 0.28, red, Z)
			m.q(centre - Y * 0.28, row[1], row[0], centre - Y * 0.73, LIME, Z)
		if i > 0 and i < 10:
			var seed := centre + ray * (0.75 if i % 2 else 0.45) + Y * 0.008
			var across := Y.cross(ray) * 0.047
			m.t(seed - across, seed + across, seed - ray * 0.098, INK, Y)
			m.q(seed - across, seed + across, seed + across * 0.55 + ray * 0.044,
					seed - across * 0.55 + ray * 0.044, INK, Y)
		last = row
	for s: float in SIDES:
		var rate := 1.74 + s * 0.21
		var phase := 0.42 + s * 0.24
		var shirt := SUN if s > 0 else POOL
		var skin := TAN if s > 0 else PEACH
		m.xform = Transform3D(Basis(Y, s * PI / 2), Vector3(0.72 * s, 1.31, 0.24 + s * 0.23))
		_fan(m, shirt, skin, BLUE if s > 0 else PLUM, rate, phase, 0.62)
		m.b(Vector3(0, 0.845, 0.262), Vector3(0.37, 0.05, 0.19), shirt)
		for d: float in SIDES:
			m.move(Vector3.ZERO, Y, 0, rate, phase, 0.62)
			var foot := Vector3(d * 0.224, -0.763, 0)
			m.beam(X * d * 0.12, foot, 0.18, INK)
			m.b(foot + Z * 0.062, Vector3(0.216, 0.138, 0.324), WHITE)
			_wave(m, d, shirt, skin, rate, phase, 0.62)


## Knees chase one another under the riders' sideways salute. The long S nods from the bow.
static func _swan(m: Life) -> void:
	m.move(Vector3.ZERO, Y, 0, 0.93, 0.19, 0.07)
	m.stack(Vector3.ZERO, [[-0.21, 0.83, 1.32, 0], [0.22, 1.07, 1.64, 0],
			[0.33, 1, 1.51, 0]], [BLUE, WHITE])
	m.b(Vector3(0, 0.51, -0.49), Vector3(1.74, 0.38, 0.56), BLUE)
	for s: float in SIDES:
		for i in 3:
			var tail := Vector3(s * (0.83 + 0.08 * i), 0.82 - 0.14 * i, -1.72)
			for face: float in SIDES:
				m.t(tail, Vector3(s * 0.78, 0.29, -1.49), Vector3(s, 0.27, -0.34 + i * 0.26), WHITE, X * face)
	m.move(Vector3(0, 0.29, 1.03), X, 0.255, 1.38, 0.69, 0.07)
	m.stack(Vector3.ZERO, [[0.18, 0.31, 0.35, 1], [0.89, 0.205, 0.23, 1.26],
			[1.57, 0.177, 0.174, 0.92], [1.98, 0.23, 0.22, 1.11]], [WHITE])
	var head := Vector3(0, 2.05, 1.23)
	m.b(head, Vector3(0.58, 0.51, 0.62), WHITE)
	m.beam(head + Z * 0.27, head + Vector3(0, -0.155, 0.76), 0.38, ORANGE, 0.186)
	for s: float in SIDES:
		var eye := head + Vector3(s * 0.294, 0.045, 0.137)
		var mask := head + Vector3(s * 0.293, 0.011, 0.309)
		m.t(eye - X * s * 0.002, mask + Y * 0.156, mask - Y * 0.115, INK, X * s)
		m.disk(eye, X * s, 0.12, INK, 7)
		m.panel(eye + Vector3(s * 0.005, 0.027, 0.03), Z * 0.035, Y * 0.035, WHITE, X * s)
		var hip := Vector3(0.47 * s, 0.75, -0.43)
		var rate := 1.65 + s * 0.18
		for d: float in SIDES:
			var root := hip + X * d * 0.122
			var knee := root + Vector3(0, 0.155, 0.426)
			m.move(root, X, 0.46, rate, 0.42 + d * 0.25 + s * 0.14, 0.05)
			m._limb(root, knee, 0.173, INK)
			m._limb(knee, knee + Vector3(0, -0.337, 0.27), 0.143, PEACH)
		m.xform = Transform3D(Basis(Y, s * PI / 2), hip)
		var shirt := HOT if s > 0 else SUN
		_fan(m, shirt, PEACH, INK, 0.93, 0.19, 0.07)
		_wave(m, s, shirt, PEACH, 1.86 + s * 0.31, 0.54 + s * 0.27, 0.06)
		m.move(Vector3.ZERO, Y, 0, 0.93, 0.19, 0.07)
		m.beam(Vector3(-s * 0.21, 0.49, 0), Vector3(-s * 0.39, 0.18, 0.18), 0.15, PEACH)
		m.xform = Transform3D.IDENTITY


## A roll-top bath still has its brass tap. One needle clicks against the other while
## granny holds the finished end high enough for the whole river to see.
static func _bath(m: Life) -> void:
	m.move(Vector3.ZERO, Y, 0, 1.13, 0.43, 0.085)
	m.stack(Vector3.ZERO, [[-0.22, 0.43, 0.87, 0], [0.55, 0.716, 1.36, 0],
			[0.6, 0.79, 1.41, 0], [0.714, 0.77, 1.39, 0]], [POOL, BLUE, WHITE])
	m.stack(Vector3.ZERO, [[0.7, 0.662, 1.267, 0], [0.732, 0.645, 1.26, 0]], [Color("#78bcfd")])
	var tap := Vector3(0, 0.66, 1.3)
	m.beam(tap, tap + Y * 0.48, 0.105, GOLD)
	m.beam(tap + Y * 0.43, tap + Y * 0.43 - Z * 0.362, 0.107, GOLD)
	m.beam(tap + Vector3(0, 0.45, -0.32), tap + Vector3(0, 0.269, -0.32), 0.093, GOLD)
	m.b(tap + Y * 0.23, Vector3(0.55, 0.09, 0.09), GOLD)
	for s: float in SIDES:
		m.b(tap + Vector3(s * 0.26, 0.246, 0), Vector3(0.14, 0.16, 0.15), HOT if s > 0 else BLUE)
	m.xform = Transform3D(Basis(Y, -PI / 2), Vector3(0.09, 0.575, -0.28))
	m.pipe(-Y * 0.055, Y * 0.61, 0.43, PLUM, 7, 0.263)
	m.move(Y * 0.59, Y, 0.54, 1.13, 0.43, 0.085)
	m.b(Y * 0.79, Vector3(0.43, 0.43, 0.414), PEACH)
	m.b(Vector3(0, 0.967, -0.045), Vector3(0.49, 0.19, 0.49), WHITE)
	m.pipe(Vector3(0, 1, -0.132), Vector3(0, 1.255, -0.132), 0.211, WHITE, 6, 0.134)
	m.b(Vector3(0, 0.771, 0.234), Vector3(0.094, 0.085, 0.088), PEACH)
	for s: float in SIDES:
		var lens := Vector3(0.122 * s, 0.833, 0.223)
		m.disk(lens, Z, 0.115, INK, 8)
		m.disk(lens + Z * 0.005, Z, 0.079, WHITE, 7)
		m.disk(lens + Z * 0.01, Z, 0.041, INK, 5)
	## The two crossed needles and a loose stitch in her lap.
	var lap := Vector3(-0.135, 0.376, 0.472)
	m.move(lap, Z, 0.18, 3.46, 0.62, 0.034)
	m.beam(Vector3(-0.239, 0.489, 0), lap, 0.178, PLUM)
	m.b(lap, Vector3.ONE * 0.18, PEACH)
	for s: float in SIDES:
		var tip := lap + Vector3(s * 0.296, 0.326, s * 0.037)
		m.move(lap, Z, s * 0.24, 3.46, 0.62, 0.034)
		m.beam(lap.lerp(tip, -0.56), tip, 0.041, SUN)
	m.b(lap - Y * 0.11, Vector3(0.28, 0.194, 0.09), HOT)
	var arm := Vector3(0.224, 0.507, 0)
	var hand := arm + Vector3(0.316, 0.501, 0.19)
	m.move(arm, Z, 0.51, 1.54, 0.27, 0.077)
	m.beam(arm, hand, 0.172, PLUM)
	m.b(hand, Vector3.ONE * 0.195, PEACH)
	var edge := hand
	for i in 8:
		var end := edge + Vector3(0.163, 0.114 if i < 3 else -0.099, 0.177 if i % 4 < 2 else -0.022)
		for s: float in SIDES:
			m.q(edge, end, end - Y * 0.37, edge - Y * 0.37, HOT if i % 3 else SUN, Z * s)
		edge = end
	for i in 3:
		var knot := edge - Y * (0.056 + i * 0.13)
		for s: float in SIDES:
			m.t(knot + Y * 0.059, knot - Y * 0.059, knot + Vector3(0.19, -0.16, 0.12), SUN, Z * s)


## Three pointed boards with bright noses. The outside pair hold their paddles aloft.
static func _boards(m: Life) -> void:
	for i in 3:
		var s := float(i - 1)
		var ink: Color = [POOL, LIME, HOT][i]
		var p := Vector3(1.26 * s, 0, -0.31 * s)
		var rate := 1.09 + 0.21 * s
		var phase := 0.39 + 0.28 * s
		m.xform = Transform3D(Basis.IDENTITY, p)
		m.move(Vector3.ZERO, Y, 0, rate, phase, 0.069)
		var rim: Array[Vector3] = [Vector3(-0.34, 0.15, -1.53), Vector3(-0.44, 0.15, -0.9),
				Vector3(-0.42, 0.15, 0.91), Vector3(0, 0.226, 1.59), Vector3(0.42, 0.15, 0.91),
				Vector3(0.44, 0.15, -0.9), Vector3(0.34, 0.15, -1.53)]
		for j in rim.size():
			var a := rim[j - 1]
			var b := rim[j]
			m.t(Y * 0.15, a, b, WHITE if j == 3 or j == 4 else ink, Y)
			m.q(a, b, b - Y * 0.32, a - Y * 0.32, ink, a + b)
		m.panel(Y * 0.157, X * 0.305, Z * 0.707, BLUE, Y)
		m.xform = Transform3D(Basis(Y, PI / 2 if i == 2 else -PI / 2), p + Y * 0.91)
		for d: float in SIDES:
			m._limb(X * d * 0.108, Vector3(d * 0.35, -0.74, 0), 0.17, INK)
		if i == 1:
			_tumble(m)
			continue
		var shirt := SUN if i == 0 else PLUM
		_fan(m, shirt, PEACH, INK, rate, phase, 0.069)
		_wave(m, s, shirt, PEACH, 1.94 + s * 0.27, phase, 0.057)
		var grip := Vector3(-s * 0.52, 0.66, 0.34)
		m.move(Vector3(-s * 0.21, 0.44, 0), Z, 0.44 * s, 1.26 + s * 0.16, 0.7 - phase, 0.06)
		m.beam(Vector3(-s * 0.21, 0.44, 0), grip, 0.15, PEACH)
		m.beam(grip - Y * 1.14, grip + Y * 0.51, 0.064, INK)
		m.b(grip + Y * 0.65, Vector3(0.28, 0.49, 0.09), ORANGE)


## Feet planted wide, folded double at the belt. The arms windmill past the vest
## on opposite faces so neither hand disappears inside it on the way down.
static func _tumble(m: Life) -> void:
	m.move(Vector3.ZERO, Z, 1.49, 0.68, 0.13, 0.069, 0.64)
	var seat := m.xform
	m.xform *= Transform3D(Basis(Z, 0.67), Vector3.ZERO)
	m.b(Y * 0.246, Vector3(0.53, 0.66, 0.374), ORANGE)
	m.b(Y * 0.747, Vector3(0.36, 0.36, 0.36), TAN)
	m.b(Y * 0.908, Vector3(0.401, 0.13, 0.4), HOT)
	m.panel(Vector3(0, 0.782, 0.184), X * 0.165, Y * 0.054, INK, Z)
	m.xform = seat
	for s: float in SIDES:
		var root := Vector3(s * 0.091, 0.018, s * 0.17)
		m.move(root, Z, s * 3.56, 1.37 + s * 0.115, 0.5 + s * 0.27, 0.065, 0.64)
		m._limb(root, root + X * s * 0.72, 0.142, PEACH)
		m.b(root + X * s * 0.72, Vector3.ONE * 0.182, BLUE)


## A double-ended orange dart. The two paddles sweep outside opposite gunwales
## so they can pass each other overhead without clashing.
static func _kayak(m: Life) -> void:
	m.move(Vector3.ZERO, Y, 0, 1.17, 0.36, 0.081)
	var last: Array[Vector3] = []
	for section: Vector3 in [Vector3(-1.96, 0.046, 0.434), Vector3(-1.19, 0.414, 0.32),
			Vector3(0, 0.529, 0.304), Vector3(1.21, 0.41, 0.32), Vector3(1.96, 0.031, 0.497)]:
		var edge: Array[Vector3] = []
		for s: float in SIDES:
			var lip := Vector3(s * section.y, section.z, section.x)
			edge.append(Vector3(lip.x * 0.53, -0.175, lip.z))
			edge.append(lip - Y * 0.076)
			edge.append(lip)
		if not last.is_empty():
			for j in 2:
				var k := j * 3
				var side := X * (j * 2 - 1)
				m.q(last[k], last[k + 1], edge[k + 1], edge[k], ORANGE, side)
				m.q(last[k + 1], last[k + 2], edge[k + 2], edge[k + 1], SUN, side)
			m.q(last[2], last[5], edge[5], edge[2], ORANGE, Y)
			m.q(last[0], last[3], edge[3], edge[0], INK, -Y)
		if absf(section.x) > 1.9:
			m.q(edge[0], edge[3], edge[4], edge[1], ORANGE, Z * section.x)
			m.q(edge[1], edge[4], edge[5], edge[2], SUN, Z * section.x)
		last = edge
	for s: float in SIDES:
		var hip := Vector3(0, 0.377, s * 0.693)
		m.move(Vector3.ZERO, Y, 0, 1.17, 0.36, 0.081)
		m.b(hip - Y * 0.053, Vector3(0.695, 0.096, 0.875), INK)
		for d: float in SIDES:
			m._limb(hip + X * d * 0.126, hip + Vector3(d * 0.134, 0.111, 0.363), 0.176, BLUE)
		m.xform = Transform3D(Basis(Y, s * PI / 2), hip)
		var shirt := POOL if s > 0 else LIME
		var skin := TAN if s > 0 else PEACH
		_fan(m, shirt, skin, HOT, 1.17, 0.36, 0.081)
		_wave(m, -1, shirt, skin, 1.91 + s * 0.235, 0.5 + s * 0.231, 0.069)
		var arm := Vector3(0.204, 0.454, 0)
		var grip := arm + Vector3(0.08, 0.6, 0.51)
		m.move(arm, Z, s * 0.78, 1.04 + s * 0.135, 0.47 - s * 0.16, 0.073)
		m.beam(arm, grip, 0.16, shirt)
		m.b(grip, Vector3.ONE * 0.196, skin)
		m.xform *= Transform3D(Basis(Z, -0.29), grip)
		m.beam(-X * 0.972, X * 0.972, 0.069, INK)
		for d: float in SIDES:
			var tip := X * d * 1.042
			m.b(tip, Vector3(0.521, 0.321, 0.079), BLUE, Basis(X, -0.34))
			m.b(tip + X * d * 0.147, Vector3(0.102, 0.33, 0.088), SUN, Basis(X, -0.34))
		m.xform = Transform3D.IDENTITY


## A swollen golden half-moon. Pinch the seam into scallops and toast the folds.
static func _pierog(m: Life) -> void:
	var dough := Color("#ffcf52")
	var toast := Color("#dc7220")
	var last: Array[Vector3] = []
	m.move(Vector3.ZERO, Y, 0, 0.89, 0.22, 0.082)
	for i in 13:
		var a := PI * i / 12.0
		var puff := sin(a)
		var z := cos(a) * 1.81
		var seam := Vector3(0.38 - puff * 1.13, 0.31 + 0.127 * (i % 2), z)
		var pinch := Vector3(-0.065 - puff * (0.184 if i % 2 else 0.012), 0.071, 0.065 * cos(a))
		var row: Array[Vector3] = [Vector3(0.82, -0.145, z), Vector3(0.71, 0.379 + 0.162 * puff, z),
				Vector3(0.522 - 0.822 * puff, 0.412 + 0.379 * puff, z), seam, seam + pinch,
				seam + pinch - Y * 0.196, Vector3(0.43 - 1.038 * puff, -0.192, z)]
		if i > 0:
			m.q(last[0], last[1], row[1], row[0], GOLD, X)
			m.q(last[1], last[2], row[2], row[1], dough, Y)
			m.q(last[2], last[3], row[3], row[2], GOLD, -X)
			m.q(last[3], last[4], row[4], row[3], dough if i % 2 else GOLD, Y)
			m.q(last[4], last[5], row[5], row[4], toast, -X + Z * cos(a))
			m.q(last[5], last[6], row[6], row[5], GOLD, -X - Y)
			m.q(last[6], last[0], row[0], row[6], toast, -Y)
		if i == 0 or i == 12:
			for j in range(1, 6):
				m.t(row[0], row[j], row[j + 1], dough, Z * z)
		last = row
	m.xform = Transform3D(Basis(Y, -PI / 2), Vector3(-0.069, 1.503, 0))
	for s: float in SIDES:
		m.beam(X * s * 0.135, Vector3(s * 0.29, -0.79, 0), 0.206, INK)
	_fan(m, WHITE, PEACH, WHITE, 0.89, 0.22, 0.082)
	m.b(Vector3(0, 0.692, 0.214), Vector3(0.235, 0.047, 0.049), INK)
	m.pipe(Y * 0.91, Y * 1.24, 0.191, WHITE, 6, 0.263, false)
	m.b(Y * 1.268, Vector3(0.679, 0.23, 0.502), WHITE)
	m.b(Y * 1.384, Vector3(0.342, 0.189, 0.475), WHITE)
	m.move(Vector3.ZERO, Y, 0, 0.89, 0.22, 0.082)
	m.b(Y * 0.49, Vector3(0.51, 0.11, 0.36), HOT)
	_wave(m, -1, WHITE, PEACH, 1.79, 0.72, 0.072)
	var arm := Vector3(0.218, 0.463, 0)
	var grip := arm + Vector3(0.55, 0.286, 0.32)
	m.move(arm, Z, 0.49, 1.27, 0.39, 0.07)
	m.beam(arm, grip, 0.176, PEACH)
	m.b(grip, Vector3.ONE * 0.233, PEACH)
	## Turn the fork across the approach so the tines don't hide behind each other.
	m.xform *= Transform3D(Basis(Y, 0.78), grip)
	m.beam(-Y * 0.465, Y * 0.858, 0.119, STEEL)
	m.b(Y * 0.84, Vector3(0.638, 0.146, 0.122), METAL)
	for i in 3:
		var base := Vector3(0.263 * (i - 1), 0.891, 0)
		m.beam(base, base + Y * 0.53, 0.113, METAL)


## A tufted sofa broadside to the race. The dog gets the view over the backrest.
static func _sofa(m: Life) -> void:
	m.xform = Transform3D(Basis(Y, PI / 2), Vector3.ZERO)
	m.move(Vector3.ZERO, Y, 0, 1.01, 0.72, 0.068)
	m.b(Y * 0.135, Vector3(2.84, 0.66, 1.28), PLUM)
	m.b(Y * 0.342, Vector3(2.86, 0.084, 1.31), HOT)
	m.b(Vector3(0, 0.783, -0.515), Vector3(2.73, 0.94, 0.344), PLUM, Basis(X, -0.13))
	for s: float in SIDES:
		m.b(Vector3(1.237 * s, 0.612, 0.017), Vector3(0.416, 0.558, 1.287), PLUM)
		m.b(Vector3(0.516 * s, 0.516, 0.113), Vector3(0.999, 0.231, 1.019), Color("#b64fff"))
		for i in 5:
			var button := Vector3(0.46 * (i - 2), 0.956, -0.538 + 0.179 * s)
			m.panel(button, Vector3(0.061, 0.062, -0.008), Vector3(-0.061, 0.062, -0.008), SUN, Z * s)
	## Shade and pole sway as one, right down to the socket on the armrest.
	var foot := Vector3(-1.21, 0.821, -0.2)
	m.move(foot, Z, 0.304, 0.82, 0.33, 0.061)
	m.beam(foot, foot + Y * 1.247, 0.078, GOLD)
	var rim := foot + Y * 1.134
	m.pipe(rim, rim + Y * 0.518, 0.452, SUN, 8, 0.262)
	m.pipe(rim, rim + Y * 0.107, 0.461, HOT, 8, 0.426, false)
	var cushion := m.xform
	m.xform = cushion.translated_local(Vector3(0.503, 0.705, 0.086))
	m.move(Vector3.ZERO, Y, 0, 1.01, 0.72, 0.068)
	for s: float in SIDES:
		var knee := Vector3(s * 0.183, 0.014, 0.621)
		m._limb(X * s * 0.131, knee, 0.191, INK)
		m._limb(knee, knee - Y * 0.425, 0.177, INK)
	_fan(m, LIME, TAN, BLUE, 1.01, 0.72, 0.068)
	_wave(m, 1, LIME, TAN, 1.72, 0.24, 0.073)
	_wave(m, -1, LIME, TAN, 2.06, 0.61, 0.061)
	m.xform = cushion * Transform3D(Basis(Y, PI), Vector3(-0.432, 0.628, 0.068))
	_bark(m)


## A short-legged, big-eared alarm. The pink tongue bounces with the whole dog.
static func _bark(m: Life) -> void:
	m.move(Vector3.ZERO, X, 0.107, 3.06, 0.19, 0.292)
	m.beam(Vector3(0, 0.174, -0.222), Vector3(0, 0.699, 0.432), 0.422, ORANGE, 0.393)
	m.b(Vector3(0, 0.851, 0.589), Vector3(0.55, 0.483, 0.471), GOLD)
	m.b(Vector3(0, 0.778, 0.892), Vector3(0.366, 0.198, 0.193), WHITE)
	m.b(Vector3(0, 0.836, 0.991), Vector3(0.173, 0.118, 0.099), INK)
	m.b(Vector3(0, 0.636, 0.953), Vector3(0.145, 0.222, 0.069), HOT, Basis(X, -0.29))
	for s: float in SIDES:
		m.panel(Vector3(0.146 * s, 0.945, 0.829), X * 0.052, Y * 0.058, INK, Z)
		var ear := Vector3(s * 0.196, 1.031, 0.537)
		var tip := ear + Vector3(s * 0.124, 0.346, 0.029)
		var back := ear - Z * 0.172
		m.t(ear - X * 0.126, ear + X * 0.126, tip, HOT, Z)
		for d: float in SIDES:
			m.t(ear + X * d * 0.126, back, tip, ORANGE, X * d)
		m.b(Vector3(s * 0.211, 0.694, 0.731), Vector3(0.143, 0.178, 0.258), WHITE)
		m.b(Vector3(s * 0.143, 0.081, -0.21), Vector3(0.18, 0.197, 0.31), WHITE)
	m._limb(Vector3(0, 0.172, -0.18), Vector3(0, 0.579, -0.443), 0.137, GOLD)
