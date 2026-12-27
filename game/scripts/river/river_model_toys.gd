extends "res://scripts/river/river_life.gd"
## Lane toys. The camera sees the fronts of the signs and the broad side of the prize.
const Life := preload("res://scripts/river/river_life.gd")
const SUN := Color("#ffdc0a")
const HOT := Color("#ff256e")
const POP := Color("#ff7bad")
const POOL := Color("#00dcd7")
const BLUE := Color("#125ad7")
const TANGERINE := Color("#ff7210")


## A folded pennant keeps a visible edge even as it swings past the pole.
static func _pennant(m: Life, p: Vector3, span: float, rate: float, phase: float, ink: Color, hop := 0.0) -> void:
	var drop := Y * absf(span) * 0.62
	var fold := p + X * span * 0.46 + Z * span * 0.15 - drop * 0.1
	m.move(p, Y, 0.88, rate, phase, hop)
	for s: float in SIDES:
		m.q(p, fold, fold - drop * 0.59, p - drop, ink, Z * s)
		m.t(fold, fold - drop * 0.59, p + X * span - drop * 0.58, SUN, Z * s)
	m.still()


## Paint follows the launch plane. All the thickness and flotation sit below or outside it.
static func ramp(width: float, long: float, high: float) -> ArrayMesh:
	var m := Life.new()
	var foot := -Z * long * 0.5
	var run := Vector3(0, high, long)
	var up := run.cross(X).normalized()
	var half := width * 0.5
	m.b(foot + run * 0.5 - up * 0.16, Vector3(width, 0.32, run.length()), BLUE, m.axes(run.normalized()))
	for s: float in SIDES:
		# The rails thin out towards the lip and the flags stand at the foot: nothing hides a boat that flies.
		var rail := foot + X * (half + 0.4) * s
		m.pipe(rail, rail + run * 0.66, 0.41, HOT, 8)
		m.pipe(rail + run * 0.66, rail + run - up * 0.1, 0.17, HOT, 6)
		for i in 3:
			var band := rail + run * (0.1 + i * 0.22)
			m.pipe(band, band + run * 0.055, 0.43, WHITE, 8, -1, false)
		var pole := foot + X * (half + 1.4) * s
		m.beam(pole - Y * 0.4, pole + Y * 2.4, 0.105, INK)
		_pennant(m, pole + Y * 2.38, s * 1.3, 2.3 + s * 0.22, 0.5 + s * 0.16, HOT)
		for i in 3:
			var tip := foot + run * (0.31 + i * 0.255) + up * 0.012
			var wing := tip + X * half * 0.89 * s - run * 0.14
			m.q(tip, wing, wing - run * 0.107, tip - run * 0.107, SUN, up)
		for i in 2:
			var barrel := foot + run * (0.53 + i * 0.34) + X * half * s * 0.71
			var base := Vector3(barrel.x, -0.32, barrel.z)
			var top := barrel - Y * (0.16 + 0.59 * high / long)
			if top.y > base.y:
				m.pipe(base, top, 0.57, TANGERINE, 8)
				m.pipe(base.lerp(top, 0.53), base.lerp(top, 0.72), 0.59, INK, 8, -1, false)
	for i in 12:
		var p := foot + run * 0.946 + X * width * ((i + 0.5) / 12.0 - 0.5)
		m.panel(p + up * 0.014, X * width / 24.0, run * 0.054, WHITE if i % 2 else INK, up)
	return m.finish()


## An arrow on two floats for the outside of a bend. It points along +X on both faces.
static func arrow() -> ArrayMesh:
	var m := Life.new()
	m.b(Y * 1.0, Vector3(2.5, 1.15, 0.12), SUN)
	for z: float in SIDES:
		for i in 2:
			var tip := Vector3(0.05 + i * 0.95, 1.0, z * 0.075)
			for s: float in SIDES:
				var wing := tip + Vector3(-0.55, 0.5 * s, 0.0)
				m.q(tip, wing, wing - X * 0.42, tip - X * 0.42, INK, Z * z)
	for s: float in SIDES:
		m.pipe(Vector3(s * 0.8, -0.2, -0.5), Vector3(s * 0.8, -0.2, 0.5), 0.34, HOT, 6)
		m.beam(Vector3(s * 0.8, 0.0, 0.0), Vector3(s * 0.8, 0.5, 0.0), 0.1, INK)
	return m.finish()


## A creased triangular fin has a bright ridge and a shaded underside from either bank.
static func _fin(m: Life, a: Vector3, b: Vector3, c: Vector3, rise: Vector3, ink: Color, edge: Color) -> void:
	var mid := (a + b + c) / 3.0
	for s: float in SIDES:
		var ridge := mid + rise * s
		m.t(a, b, ridge, ink, rise * s)
		m.t(b, c, ridge, edge, rise * s)
		m.t(c, a, ridge, ink, rise * s)


## Wide minted cheeks leave room for the grin on both faces of the spinning pickup.
static func sprat() -> ArrayMesh:
	var m := Life.new()
	m.xform = Transform3D(Basis(X, PI / 2), X * 0.135)
	m.stack(Vector3.ZERO, [[-0.19, 0.287, 0.176, 0], [0, 0.415, 0.27, 0],
			[0.19, 0.287, 0.176, 0]], [GOLD, SUN])
	m.xform = Transform3D.IDENTITY
	for s: float in SIDES:
		var eye := Vector3(0.268, 0.057, s * 0.193)
		m.disk(eye, Z * s, 0.104, WHITE)
		m.disk(eye + X * 0.016 + Z * s * 0.003, Z * s, 0.071, INK, 7)
		m.panel(eye + Vector3(-0.01, 0.031, s * 0.006), X * 0.018, Y * 0.018, WHITE, Z * s)
		var grin := Vector3(0.262, -0.134, s * 0.194)
		for d: float in SIDES:
			var end := grin + X * d * 0.108 + Y * (0.056 + d * 0.018)
			m.q(grin, end, end + Y * 0.022, grin + Y * 0.037, INK, Z * s)
		_fin(m, Vector3(0.08, 0, s * 0.185), Vector3(-0.12, -0.09, s * 0.26),
				Vector3(0.042, -0.115, s * 0.18), Z * 0.046, TANGERINE, GOLD)
	_fin(m, X * -0.12 + Y * 0.16, X * -0.096 + Y * 0.34, X * 0.19 + Y * 0.24, Z * 0.065, GOLD, SUN)
	m.move(-X * 0.19, Y, 0.74, 3.6, 0.27)
	for s: float in SIDES:
		_fin(m, -X * 0.15, -X * 0.55 + Y * s * 0.245, -X * 0.47, Z * 0.093, SUN, TANGERINE)
	return m.finish()


## The entire S bend nods from the ring so the shades and hooked bill stay together.
static func flamingo() -> ArrayMesh:
	var m := Life.new()
	m.ring(Y * 0.22, Y, 1.52, 0.55, HOT, 16, 0.49)
	for s: float in SIDES:
		var wing := Vector3(s * 1.13, 0.47, 0)
		m.move(wing, Z, 0.45, 1.75 + 0.15 * s, 0.45 + s * 0.13)
		_fin(m, wing - Z * 0.64, wing + Z * 0.87 + Y * 0.54, wing - Y * 0.32, X * 0.32, POP, HOT)
	m.move(Vector3(0, 0.42, -1), X, 0.235, 1.32, 0.2)
	m.stack(Vector3.ZERO, [[0.31, 0.32, 0.35, -1], [1.02, 0.24, 0.26, -1.21],
			[1.73, 0.206, 0.22, -0.87], [2.13, 0.26, 0.26, -1.03]], [HOT, POP, HOT])
	m.stack(Vector3(0, 2.22, -1.16), [[-0.36, 0.28, 0.27, 0], [-0.16, 0.47, 0.43, 0],
			[0.23, 0.47, 0.43, 0], [0.41, 0.29, 0.29, 0]], [HOT, POP, HOT])
	m.pipe(Vector3(0, 2.13, -1.5), Vector3(0, 2.02, -1.96), 0.211, GOLD, 7, 0.16)
	m.pipe(Vector3(0, 2.06, -1.93), Vector3(0, 1.73, -2.04), 0.17, INK, 6, 0.058)
	m.b(Vector3(0, 2.39, -1.615), Vector3(1.17, 0.071, 0.1), INK)
	for s: float in SIDES:
		var lens := Vector3(0.283 * s, 2.29, -1.64)
		m.b(lens, Vector3(0.46, 0.257, 0.108), INK, Basis(Z, s * 0.11))
		m.panel(lens - Z * 0.057, X * 0.036, Vector3(0.07, 0.096, 0), POOL, -Z)
		m.beam(lens + X * s * 0.211, Vector3(s * 0.47, 2.32, -1.11), 0.06, INK)
	return m.finish()


## A squeaky double bill, flapping wings and a pompom big enough to spot over the wake.
static func duck() -> ArrayMesh:
	var m := Life.new()
	m.stack(Vector3.ZERO, [[-0.18, 0.54, 0.59, 0], [0.29, 0.74, 0.91, -0.1],
			[0.74, 0.51, 0.64, -0.02]], [GOLD, SUN])
	_fin(m, Vector3(0, 0.16, -0.9), Vector3(0, 0.81, -1.1), Y * 0.58, X * 0.31, SUN, GOLD)
	for s: float in SIDES:
		var wing := Vector3(0.56 * s, 0.44, 0.29)
		m.move(wing, Z, 0.52, 2.7 + s * 0.21, 0.39 + s * 0.19)
		_fin(m, wing, Vector3(s * 0.83, 0.68, -0.64), Vector3(s * 0.67, 0.16, -0.2), X * 0.19, GOLD, TANGERINE)
	m.move(Y * 0.62 + Z * 0.38, Y, 0.53, 1.04, 0.71)
	m.stack(Z * 0.38, [[0.56, 0.3, 0.32, 0], [0.79, 0.46, 0.43, 0],
			[1.18, 0.46, 0.43, 0], [1.27, 0.5, 0.46, 0], [1.56, 0.25, 0.24, 0]], [GOLD, SUN, HOT, POOL])
	for s: float in SIDES:
		var eye := Vector3(0.219 * s, 1.037, 0.818)
		m.disk(eye, Z, 0.091, INK)
		m.disk(eye + Vector3(0.02, 0.033, 0.004), Z, 0.031, WHITE, 5)
	m.b(Vector3(0, 0.857, 0.925), Vector3(0.58, 0.122, 0.35), TANGERINE)
	m.b(Vector3(0, 0.762, 0.887), Vector3(0.47, 0.074, 0.31), RED)
	m.pipe(Y * 1.52 + Z * 0.38, Y * 1.73 + Z * 0.38, 0.157, HOT, 5, 0.1)
	return m.finish()


## The piglet has cream racing stripes. Mum insists on water wings even in the shallows.
static func boar(young: bool) -> ArrayMesh:
	var m := Life.new()
	var coat := Color("#be6428") if young else Color("#703923")
	var mane := Color("#402031")
	if young:
		m.xform = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.59), Vector3.ZERO)
	m.stack(-Z * 0.24, [[-0.21, 0.32, 0.49, 0], [0.19, 0.43, 0.61, 0],
			[0.47, 0.235, 0.42, 0]], [coat, coat])
	m.stack(Z * 0.39, [[-0.08, 0.24, 0.24, 0], [0.38, 0.37, 0.31, 0],
			[0.66, 0.24, 0.22, -0.05]], [coat, coat])
	m.pipe(Vector3(0, 0.256, 0.56), Vector3(0, 0.242, 0.85), 0.225, POP, 6, 0.17)
	for i in 3:
		var root := Vector3(0, 0.43, 0.21 - 0.22 * i)
		_fin(m, root, root + Vector3(0, 0.23 - 0.033 * i, -0.23), root - Z * 0.28, X * 0.106, mane, coat)
	for s: float in SIDES:
		if young:
			m.panel(Vector3(s * 0.151, 0.474, -0.24), X * 0.043, Z * 0.32, ROPE, Y)
			m.panel(Vector3(s * 0.34, 0.339, -0.24), Vector3(s * 0.029, -0.042, 0), Z * 0.29, ROPE, X * s)
		m.disk(Vector3(s * 0.071, 0.247, 0.855), Z, 0.042, mane, 5)
		var eye := Vector3(s * 0.181, 0.477, 0.659)
		m.disk(eye, Z, 0.072, WHITE, 6)
		m.disk(eye + Vector3(-s * 0.01, 0, 0.006), Z, 0.048, INK, 5)
		var ear := Vector3(s * 0.216, 0.551, 0.31)
		_fin(m, ear - X * s * 0.11, ear + Vector3(s * 0.21, 0.316, -0.09), ear + X * s * 0.1, Z * 0.107, mane, POP)
		var jaw := Vector3(s * 0.176, 0.149, 0.655)
		_fin(m, jaw, jaw + Vector3(s * 0.169, 0.235, 0.101), jaw + Z * 0.156, X * 0.066, WHITE, ROPE)
		for face: float in SIDES:
			m.t(Vector3(0.25 * s, 0.046, 0.57), Vector3(0.79 * s, 0.046, -0.99),
					Vector3(0.608 * s, 0.046, -0.79), WHITE, Y * face)
		var joint := Vector3(s * 0.29, 0.158, 0.259)
		m.move(joint, X, 0.87, 2.91 if young else 2.12, 0.31 + s * 0.25)
		var hoof := joint + Vector3(s * 0.302, -0.116, 0.216)
		m.beam(joint, hoof, 0.177, coat if young else POOL)
		m.b(hoof, Vector3(0.155, 0.16, 0.161), mane)
		m.still()
	return m.finish()


## Half sections run from the water to the crown. The inner contour stays fixed all the way
## through, while the outer skin swells like a bouncy castle and tapers towards the tail.
static func _arch(m: Life, s: float) -> void:
	var inner: Array[Vector3] = [Vector3(10.9, -0.7, 0), Vector3(10.9, 4, 0),
			Vector3(9.6, 7.7, 0), Vector3(7.3, 10.4, 0), Vector3(3.6, 11.45, 0), Y * 11.7]
	var outer: Array[Vector3] = [Vector3(15, -0.7, 0), Vector3(15.3, 4.4, 0),
			Vector3(14, 9.4, 0), Vector3(10.4, 13.5, 0), Vector3(5, 15.2, 0), Y * 15.5]
	var skin: Array[Color] = [SUN, GOLD, Color("#9ceafa"), POOL, BLUE]
	var last: Array[Vector3] = []
	m.xform = Transform3D(Basis.IDENTITY.scaled(Vector3(s, 1, 1)), Vector3.ZERO)
	## Wrap from the throat around a rolled coral lip and back along the belly.
	for section: Vector2 in [Vector2(5, 0), Vector2(-4.3, 0), Vector2(-5, 0.16),
			Vector2(-5, 0.38), Vector2(-4.35, 0.56), Vector2(-3.4, 0.87),
			Vector2(-0.9, 1), Vector2(3.6, 0.79), Vector2(5, 0.48), Vector2(5, 0)]:
		var row: Array[Vector3] = []
		for i in inner.size():
			row.append(inner[i].lerp(outer[i], section.y) + Z * section.x)
			if i == 0 or last.is_empty():
				continue
			var outward := (inner[i] - inner[i - 1]).cross(Z).normalized()
			var facing := outward
			var ink := skin[i - 1]
			if is_equal_approx(section.x, -4.3):
				facing = -outward
				ink = Color("#63235c")
			elif section.x < -4.34:
				facing = -Z
				ink = POP if section.y == 0.38 else HOT
			elif section.x == 5:
				facing = Z
			m.q(last[i - 1], last[i], row[i], row[i - 1], ink, facing)
		last = row
	m.xform = Transform3D.IDENTITY


## Cross-eyed on approach, buck teeth overhead, forked tail waving above the exit.
static func mouth() -> ArrayMesh:
	var m := Life.new()
	for s: float in SIDES:
		_arch(m, s)
		for i in 4:
			var x := 0.93 + 1.8 * i
			var gum := Vector3(s * x, 12.1 - i * 0.32, -4.69)
			var length := 2.46 if i == 0 else 1.44 + 0.28 * (i % 2)
			m.b(gum - Y * length * 0.5, Vector3(1.53, length, 0.74), WHITE, Basis(Z, 0.06 * s))
		var eye := Vector3(s * 3.28, 15.16, -2.97)
		m.pipe(eye + Z * 1.7, eye - Z * 1.26, 2.54, BLUE, 14, 3.04)
		m.pipe(eye - Z * 1.24, eye - Z * 2.36, 2.92, WHITE, 14, 2.45)
		m.move(eye, Z, 1.46, 0.74 + s * 0.127, 0.36 + s * 0.27)
		var pupil := eye + Vector3(-s * 0.76, -0.76, -2.39)
		m.disk(pupil, -Z, 1.29, INK, 12)
		m.disk(pupil + Vector3(0.42, 0.43, -0.034), -Z, 0.41, WHITE)
		m.disk(pupil + Vector3(-0.51, -0.48, -0.034), -Z, 0.18, POOL, 6)
		var root := Vector3(s * 13.36, 6.41, -0.44)
		m.move(root, Z, 0.51, 1.38 + s * 0.12, 0.53 + s * 0.21)
		for i in 3:
			_fin(m, root, root + Vector3(s * (6.7 - i), 5.4 - 3 * i, 1.2),
					root + Vector3(s * (4.6 - i), 1.6 - 3 * i, 3), Z * 1.16, GOLD if i % 2 else SUN, TANGERINE)
		var tail := Vector3(0, 13.28, 4.03)
		m.move(tail, Z, 0.27, 0.89, 0.12)
		_fin(m, tail, tail + Vector3(6.9 * s, 9.7, 0), tail + Y * 6.1, Z * 1.28, POOL, BLUE)
		_fin(m, tail + Y * 1.2, tail + Vector3(5.3 * s, 8.43, -0.1), tail + Vector3(s * 4.23, 5.93, 0), Z * 1.51, BLUE, SUN)
		m.still()
	return m.finish()


## The judges face into the lane. Reverse the reading axis on the approach face.
static func gantry(word: String, width: float) -> ArrayMesh:
	var m := Life.new()
	var span := width + 4.2
	var unit := minf(0.47, (span - 1.8) / maxf(Letters.width(word), 1))
	m.b(Y * 10.87, Vector3(span, 5.34, 1.24), INK)
	m.b(Y * 13.56, Vector3(span + 0.25, 0.31, 1.44), HOT)
	var cells := clampi(roundi(span / 0.66), 12, 64)
	for s: float in SIDES:
		m.lettering(word, Vector3(0, 11.4, 0.65 * s), X * s, Y, unit, SUN)
		for i in cells:
			var x := span * ((i + 0.5) / cells - 0.5)
			m.panel(Vector3(x, 8.53 + 0.66 * (i % 2), s * 0.636), X * span / (2 * cells), Y * 0.33, WHITE, Z * s)
		var foot := X * s * (width * 0.5 + 1.13)
		m.pipe(foot - Y * 0.31, foot + Y * 8.3, 0.79, POOL)
		m.pipe(foot - Y * 0.38, foot + Y * 1.14, 1.12, HOT)
		for i in 3:
			m.pipe(foot + Y * (5.7 + 0.83 * i), foot + Y * (6.14 + 0.83 * i), 0.814, BLUE, 8, -1, false)
		m.b(foot + Y * 3.39, Vector3(2.2, 0.37, 4.6), SUN)
		m.person(Transform3D(Basis(Y, PI + s * 0.49), foot + Vector3(0, 3.59, -1.56)),
				6 if s < 0 else 8, "wave", false, "#ff4124" if s < 0 else "#ffd334")
	return m.finish()


## The top two facets carry arrows, pickle bumps or diagonal grill marks.
static func roller(kind: int) -> ArrayMesh:
	var m := Life.new()
	var a := -Z * 2.3
	var end := Z * 2.3
	var inks: Array[Color] = [RED, SUN, Color("#76be16"), Color("#d84816")]
	var ink := inks[kind]
	m.move(Vector3.ZERO, Z, 0.18, 0.81 + kind * 0.13, kind * 0.23, 0.055)
	if kind == 0:
		for i in 4:
			m.pipe(a + Z * i * 1.15, a + Z * (i + 1) * 1.15, 0.275, WHITE if i % 2 else RED, 8, -1, false)
		m.disk(a, -Z, 0.275, RED)
		m.disk(end, Z, 0.275, WHITE)
		return m.finish()
	if kind == 1:
		m.pipe(a, end, 0.275, SUN)
	else:
		m.pipe(a + Z * 0.24, end - Z * 0.24, 0.275, ink, 8, -1, false)
		for s: float in SIDES:
			m.pipe(Z * s * 2.06, end * s, 0.275, ink, 8, 0.105, false)
			m.disk(end * s, Z * s, 0.105, ink)
	for s: float in SIDES:
		var across := Vector3(0.19445 * s, -0.08055, 0)
		for i in (3 if kind == 2 else 5):
			var p := Vector3(0, 0.277, -1.74 + 0.87 * i)
			if kind == 2:
				var bump := Vector3(0, 0.275, -1.32 + 1.32 * i + s * 0.31) + across * 0.69
				var tip := bump + Y * 0.055
				var left := bump - across * 0.29
				var right := bump + across * 0.29
				m.t(left - Z * 0.14, right, tip, SUN, -Z)
				m.t(left + Z * 0.14, right, tip, SUN, Z)
				m.t(left - Z * 0.14, left + Z * 0.14, tip, SUN, -X * s)
			else:
				var slant := across + Z * (-0.24 if kind == 1 else s * 0.11)
				m.panel(p + slant * 0.5, slant * 0.5, Z * (0.129 if kind == 1 else 0.079),
						INK if kind == 1 else Color("#55201c"), Y)
	return m.finish()


## Two marker colours and a deep skirt so the buoy can spring up out of the water.
static func buoy(near: bool) -> ArrayMesh:
	var m := Life.new()
	var ink := HOT if near else POOL
	var phase := 0.13 if near else 0.68
	m.move(Vector3.ZERO, Y, 0.0, 1.43 + phase, phase, 0.36)
	m.pipe(-Y * 0.43, Y * 0.36, 0.37, ink, 8, 0.57, false)
	m.pipe(Y * 0.36, Y * 0.58, 0.57, WHITE, 8, 0.51, false)
	m.pipe(Y * 0.58, Y * 1.02, 0.51, ink, 8, 0.19)
	m.beam(Y * 0.95, Y * 2, 0.085, INK)
	_pennant(m, Y * 2, 0.94 if near else -0.94, 1.43 + phase, phase, ink, 0.36)
	return m.finish()
