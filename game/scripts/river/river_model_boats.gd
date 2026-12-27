extends "res://scripts/river/river_model_parts.gd"
## Bow +Z. At the transom looking forward +X is screen left.
const Parts := preload("res://scripts/river/river_model_parts.gd")
const OAK := Color("#a65029")
const VARNISH := Color("#74351f")
const PIPING := Color("#f7cd86")
const TEAL := Color("#147e81")
const PETROL := Color("#09506a")
const LIME := Color("#b2e630")
const LODEN := Color("#486857")
const SKIN := Color("#d79065")
const RUBBER := Color("#161d25")
const SIDES := [-1.0, 1.0]

# z, half beam, sheer, keel, cockpit opening. A zero at an end closes the deck.
const LINES := {
	"player": [[-3.1, 0.89, 0.63, -0.34, 0], [-2.68, 1.0, 0.65, -0.42, 0], [-1.85, 1.09, 0.66, -0.47, 0],
		[-1.84, 1.09, 0.66, -0.47, 0.89], [-0.55, 1.14, 0.68, -0.5, 0.93], [0.93, 1.06, 0.73, -0.47, 0.87],
		[0.94, 1.06, 0.73, -0.47, 0], [1.78, 0.84, 0.78, -0.3, 0], [2.57, 0.48, 0.85, 0.02, 0], [3.1, 0.025, 0.93, 0.68, 0]],
	"szymek": [[-3.3, 1.04, 0.43, -0.31, 0], [-2.72, 1.18, 0.7, -0.44, 0], [-2.2, 1.23, 0.86, -0.5, 0],
		[-2.19, 1.23, 0.86, -0.5, 1.0], [-0.4, 1.27, 0.85, -0.5, 1.02], [1.22, 1.16, 0.93, -0.48, 0.92],
		[1.23, 1.16, 0.93, -0.48, 0], [2.3, 0.78, 1, -0.2, 0], [3.05, 0.34, 1.07, 0.3, 0], [3.3, 0.04, 1.14, 0.85, 0]],
	"kamil": [[-1.6, 0.49, 0.22, -0.26, 0], [-1.3, 0.59, 0.31, -0.4, 0], [-0.52, 0.65, 0.34, -0.5, 0],
		[0.22, 0.67, 0.36, -0.48, 0], [0.67, 0.66, 0.55, -0.34, 0], [1.22, 0.54, 0.66, 0.04, 0], [1.6, 0.2, 0.67, 0.43, 0]],
	"zdzisiek": [[-3.4, 0.61, 0.97, -0.08, 0], [-3.08, 0.99, 0.88, -0.27, 0], [-3.07, 0.99, 0.88, -0.27, 0.84],
		[-2.3, 1.23, 0.79, -0.43, 1.07], [-1, 1.34, 0.75, -0.5, 1.18], [0.9, 1.35, 0.79, -0.49, 1.19],
		[2, 1.21, 0.91, -0.41, 1.05], [2.58, 0.91, 1.02, -0.22, 0.75], [2.59, 0.91, 1.02, -0.22, 0],
		[3.17, 0.41, 1.13, 0.27, 0], [3.4, 0.07, 1.17, 0.79, 0]]
}
const HELM := {"player": Vector3(-0.43, 0.59, 0.01), "szymek": Vector3(-0.44, 1.04, 0.24),
	"kamil": Vector3(0, 0.83, -0.35), "zdzisiek": Vector3(0, 0.65, -0.7)}


func build(kind: String) -> Node3D:
	_hull(kind)
	var hip: Vector3 = HELM[kind]
	match kind:
		"player": _runabout()
		"szymek": _speedboat()
		"kamil": _ski()
		"zdzisiek": _tub()
	if kind != "kamil":
		_controls(hip, kind)
	var root := node(kind)
	var hull_end: Array = LINES[kind][0]
	var mount := Vector3(float(hull_end[1]) * 0.86, hull_end[2], float(hull_end[0]) + 0.14)
	var flag := Parts.new()
	var h := 0.44 if kind == "kamil" else 0.84
	flag.beam(Vector3.ZERO, Y * h, 0.031, METAL)
	for i in 2:
		var a := Y * h * (1.0 - i * 0.19)
		var tip := Vector3(0.26, 0.72, -0.61) * h
		var fold := (tip + a) * 0.5 + Vector3(0.076, 0.04, 0.0)
		for s: float in SIDES:
			var ink: Color = [WHITE, RED][i]
			flag.q(a, a - Y * h * 0.19, fold - Y * h * 0.095, fold, ink, X * s)
			flag.t(fold, fold - Y * h * 0.095, tip, ink, X * s)
	root.add_child(flag.node("flag", mount))
	root.add_child(_driver(kind))
	return root


func _hull(kind: String) -> void:
	var tub := kind == "zdzisiek"
	var jet := kind == "kamil"
	var paint: Array = {
		"player": [VARNISH, RED, WHITE, OAK, METAL, OAK, VARNISH, TEAL],
		"szymek": [INK, Color("#31e4d9"), PETROL, WHITE, PETROL, WHITE, STEEL, INK],
		"kamil": [RUBBER, STEEL, LIME, INK, LIME, RUBBER, INK, INK],
		"zdzisiek": [Color("#542b24"), ROPE, LODEN, Color("#709073"), INK, WOOD, Color("#7d745e"), WOOD]
	}[kind]
	for s: float in SIDES:
		var prev: Array[Vector3] = []
		var rows: Array = LINES[kind]
		for k in rows.size():
			var row: Array = rows[k]
			var z: float = row[0]
			var w: float = row[1] * s
			var y: float = row[2]
			var keel: float = row[3]
			var inner: float = row[4] * s
			var chine := lerpf(keel, y, 0.35 if tub else 0.24)
			var lip := lerpf(keel, y, 0.82 if not jet else 0.71)
			var line: Array[Vector3] = [Vector3(0, keel, z), Vector3(w * (0.69 if tub else 0.85), chine, z),
				Vector3(w * (0.78 if tub else 0.87), chine + (y - keel) * 0.055, z),
				Vector3(w if tub else w * 0.97, lip, z), Vector3(w, y - (y - keel) * 0.055, z),
				Vector3(w * 0.97, y, z), Vector3(inner, y, z)]
			var normals := [-Y, X * s, X * s, X * s, X * s, Y]
			if k > 0:
				for i in 6:
					q(prev[i], prev[i + 1], line[i + 1], line[i], paint[i], normals[i])
				var old := prev[6]
				var v := line[6]
				if inner != 0.0 or old.x != 0:
					var low := Vector3(old.x, 0.15, old.z)
					var base := Vector3(v.x, 0.15, v.z)
					var inward := Vector3((old.z - v.z) * s, 0, (v.x - old.x) * s)
					q(old, v, base, low, paint[6], inward)
					q(low, base, Vector3(0, 0.15, z), Vector3(0, 0.15, old.z), paint[7], Y)
				# Caulked planking follows the sheer and pinches together at the stem.
				if kind == "player" and inner == 0 and old.x == 0:
					for j in 6:
						var f := j / 6.0
						var a := old.lerp(prev[5], f) + Y * 0.006
						var e := v.lerp(line[5], f) + Y * 0.006
						q(a, e, e.lerp(line[5] + Y * 0.006, 1.0 / (6 - j)), a.lerp(prev[5] + Y * 0.006, 1.0 / (6 - j)),
							[OAK, Color("#bd6532"), Color("#9b4726")][j % 3], Y)
						q(a + Y * 0.004, e + Y * 0.004, e + Y * 0.004 + X * s * 0.012, a + Y * 0.004 + X * s * 0.012, PIPING, Y)
			if k == 0 or k == rows.size() - 1:
				var n := -Z if k == 0 else Z
				for i in 5:
					var a := line[i]
					var e := line[i + 1]
					q(a, e, Vector3(0, e.y, z), Vector3(0, a.y, z), paint[i], n)
			prev = line


func _controls(hip: Vector3, kind: String) -> void:
	var wheel := hip + Vector3(0, 0.37, 0.52)
	var axle := Vector3(0, 0.61, -0.79)
	var dash := wheel - axle * 0.24
	b(dash - Y * 0.15, Vector3(0.75, 0.43, 0.32), VARNISH if kind == "player" else INK)
	beam(dash - Y * 0.15, Vector3(dash.x, 0.14, dash.z), 0.23, STEEL)
	pipe(dash, wheel, 0.05, METAL, 6)
	ring(wheel, axle, 0.213, 0.173, WOOD if kind != "szymek" else INK, 12, 0.019)
	for i in 3:
		beam(wheel, wheel + radial(axes(axle), i, 3) * 0.195, 0.03, METAL)
	for i in 3:
		var gauge := dash + X * (0.19 * i - 0.19) - Z * 0.163
		disk(gauge, -Z, 0.068, METAL)
		disk(gauge - Z * 0.006, -Z, 0.054, INK)
		beam(gauge - Z * 0.012, gauge + Vector3(i * 0.03 - 0.03, 0.035, -0.012), 0.009, RED)


func _screen(w: float, z: float, base: float, height: float) -> void:
	var peak := Vector3(0, base + height, z - 0.2)
	for s: float in SIDES:
		var corner := Vector3(s * w, base, z - 0.21)
		var top := corner + Vector3(-s * 0.06, height * 0.87, -0.26)
		var aft := corner - Z * 0.65
		for face: float in SIDES:
			q(Vector3(0, base, z), corner, top, peak, GLASS, Z * face)
			t(corner, top, aft, Color("#628698"), X * s * face)
		beam(aft, top, 0.038, METAL)
		beam(top, peak, 0.041, METAL)
		beam(corner, top, 0.038, METAL)
	beam(Vector3(0, base, z), peak, 0.032, METAL)


func _runabout() -> void:
	_screen(0.96, 1.19, 0.74, 0.42)
	for s: float in SIDES:
		# Two seats with ivory welts, ribbed red vinyl and separate squabs.
		var p := Vector3(s * 0.43, 0.46, 0)
		b(p - Y * 0.16, Vector3(0.64, 0.3, 0.54), VARNISH)
		stack(p, [[-0.055, 0.376, 0.34, 0], [0.08, 0.38, 0.33, 0], [0.12, 0.34, 0.29, 0]], [RED, WHITE])
		stack(p, [[0, 0.37, 0.09, -0.27], [0.42, 0.39, 0.095, -0.38], [0.45, 0.39, 0.091, -0.39], [0.5, 0.32, 0.06, -0.41]], [RED, WHITE, RED])
		for i in 5:
			beam(p + Vector3(0.12 * i - 0.24, 0.08, -0.38), p + Vector3(0.12 * i - 0.24, 0.4, -0.475), 0.014, Color("#b9301e"))
		b(Vector3(s * 0.59, 0.66, -2.95), Vector3(0.26, 0.055, 0.1), METAL)
		beam(Vector3(s * 0.59, 0.68, -2.95), Vector3(s * 0.59, 0.73, -2.95), 0.05, STEEL)
		b(Vector3(s * 0.59, 0.74, -2.95), Vector3(0.24, 0.045, 0.06), METAL)
		b(Vector3(s * 0.82, 0.77, 1.59), Vector3(0.095, 0.09, 0.18), RED if s > 0 else TEAL)
	b(Vector3(0, 0.41, -1.58), Vector3(1.73, 0.18, 0.48), RED)
	b(Vector3(0, 0.61, -1.79), Vector3(1.69, 0.39, 0.1), WHITE)
	ring(Vector3(0.5, 0.745, -2.35), Y, 0.413, 0.235, RED, 16, 0.091, true)
	# The hand-painted, crossed seven on the transom. Slightly crooked.
	xform = Transform3D(Basis(Z, -0.066), Vector3(-0.52, 0.27, -3.112))
	b(Vector3.ZERO, Vector3(0.575, 0.487, 0.02), Color("#ffdd8c"))
	beam(Vector3(0.14, 0.152, -0.021), Vector3(-0.14, 0.152, -0.021), 0.062, INK)
	beam(Vector3(-0.115, 0.16, -0.022), Vector3(0.065, -0.184, -0.022), 0.07, INK)
	beam(Vector3(-0.125, 0, -0.025), Vector3(0.087, 0, -0.025), 0.037, INK)
	xform = Transform3D.IDENTITY
	# Follow the slope of the foredeck so the paint doesn't sink through the wood.
	xform = Transform3D(Basis(X, -atan(0.07 / 0.79)), Vector3(0, 0.848, 2.208))
	disk(Vector3.ZERO, Y, 0.322, WHITE, 16)
	lettering("7", Y * 0.007, -X, Z, 0.059, INK)
	xform = Transform3D.IDENTITY
	# A spare paddle tucked into the port coaming and a hold-down on the life ring.
	beam(Vector3(0.853, 0.601, -1.689), Vector3(0.882, 0.655, 0.341), 0.057, PIPING)
	beam(Vector3(0.853, 0.601, -1.695), Vector3(0.858, 0.617, -1.018), 0.133, WOOD, 0.042)
	for z: float in [-2.645, -2.053]:
		beam(Vector3(0.364, 0.667, z), Vector3(0.382, 0.838, z), 0.035, ROPE)
		beam(Vector3(0.382, 0.838, z), Vector3(0.633, 0.838, z), 0.035, ROPE)
		beam(Vector3(0.633, 0.838, z), Vector3(0.675, 0.667, z), 0.035, ROPE)
	_motor()


func _motor() -> void:
	# Exposed flywheel, twin plug leads, cooling fins, clamp and a kicked-back leg.
	var p := Vector3(0, 0, -3.38)
	beam(p + Y * 0.61, p + Vector3(0, -0.36, -0.18), 0.18, STEEL, 0.28)
	pipe(p + Vector3(0, -0.32, -0.39), p + Vector3(0, -0.32, 0.1), 0.082, METAL)
	b(p + Y * 0.58 + Z * 0.13, Vector3(0.33, 0.24, 0.39), RUBBER)
	stack(p, [[0.62, 0.22, 0.23, 0], [0.71, 0.29, 0.29, 0], [0.77, 0.29, 0.29, 0]], [RED, WHITE])
	b(p + Y * 0.94, Vector3(0.4, 0.37, 0.42), INK)
	for i in 5:
		b(p + Y * (0.81 + 0.061 * i), Vector3(0.44, 0.029, 0.46), STEEL if i % 2 else METAL)
	pipe(p + Y * 1.11, p + Y * 1.21, 0.233, RED, 12)
	disk(p + Y * 1.215, Y, 0.168, INK, 12)
	pipe(p + Y * 1.212, p + Y * 1.255, 0.068, METAL, 6)
	for s: float in SIDES:
		var plug := p + Vector3(s * 0.1, 0.94, -0.267)
		pipe(plug + Z * 0.07, plug, 0.047, WHITE, 6)
		rope(plug, p + Vector3(s * 0.22, 0.83, 0.03), 0.22, 0.034, RUBBER, 4)
		rope(p + Vector3(s * 0.21, 0.71, 0.04), Vector3(s * 0.32, 0.68, -2.96), -0.14, 0.04, RUBBER, 4)


func _speedboat() -> void:
	_screen(1.06, 1.52, 0.94, 0.55)
	b(Vector3(0, 0.56, -1.79), Vector3(2.04, 0.44, 0.74), WHITE)
	b(Vector3(0, 0.87, -2.09), Vector3(2, 0.42, 0.24), PETROL)
	for i in 6:
		b(Vector3(i * 0.32 - 0.8, 0.79, -1.72), Vector3(0.29, 0.039, 0.58), METAL)
	for s: float in SIDES:
		var foot := Vector3(s * 1.14, 0.83, -1.11)
		var top := Vector3(s * 0.87, 2.42, -0.69)
		beam(foot, top, 0.105, WHITE)
		beam(foot - Z * 0.58, top, 0.056, METAL)
		b(Vector3(s * 0.73, 0.27, -3.312), Vector3(0.5, 0.045, 0.026), Color("#4dfef6"))
		b(Vector3(s * 0.76, 0.47, -3.029), Vector3(0.53, 0.08, 0.48), WHITE, Basis(X, -0.43))
		for p: Vector3 in [top - X * s * 0.18 - Y * 0.15, top - X * s * 0.53 - Y * 0.15, Vector3(s * 0.51, 0.87, -2.22), Vector3(s * 0.86, 0.87, -2.22)]:
			pipe(p + Z * 0.17, p - Z * 0.11, 0.129, WHITE, 10, 0.169)
			disk(p - Z * 0.116, -Z, 0.143, INK, 10)
			disk(p - Z * 0.12, -Z, 0.098, STEEL, 10)
			disk(p - Z * 0.125, -Z, 0.054, RUBBER)
		pipe(Vector3(s * 0.31, 0.09, -3.27), Vector3(s * 0.31, 0.09, -3.42), 0.114, METAL)
		disk(Vector3(s * 0.31, 0.09, -3.427), -Z, 0.078, RUBBER)
	b(Vector3(0, 2.45, -0.68), Vector3(1.86, 0.089, 0.26), PETROL)
	b(Vector3(0, 2.5, -0.7), Vector3(1.76, 0.028, 0.33), WHITE)


func _ski() -> void:
	stack(Vector3.ZERO, [[0.28, 0.32, 0.81, -0.36], [0.57, 0.275, 0.71, -0.33],
		[0.69, 0.33, 0.83, -0.37], [0.78, 0.29, 0.8, -0.39], [0.82, 0.23, 0.64, -0.37]], [LIME, INK, STEEL, INK])
	stack(Vector3.ZERO, [[0.36, 0.43, 0.46, 0.64], [0.62, 0.54, 0.46, 0.79], [0.87, 0.38, 0.35, 0.68],
		[1.03, 0.24, 0.21, 0.5], [1.13, 0.18, 0.13, 0.4]], [RUBBER, LIME, LIME, INK])
	pipe(Vector3(0, 0, -1.48), Vector3(0, 0, -1.64), 0.148, STEEL, 10)
	disk(Vector3(0, 0, -1.648), -Z, 0.12, RUBBER, 10)
	ring(Vector3(0, 0, -1.66), -Z, 0.089, 0.064, METAL)
	beam(Vector3(-0.322, -0.133, -1.611), Vector3(0.322, -0.133, -1.611), 0.063, STEEL)
	for s: float in SIDES:
		beam(Vector3(0, 1.1, 0.39), Vector3(s * 0.4, 1.13, 0.29), 0.07, METAL)
		pipe(Vector3(s * 0.18, 1.13, 0.34), Vector3(s * 0.42, 1.13, 0.29), 0.046, INK)
		# Grab strap anchors and the small folding reboarding step either side of the nozzle.
		var step := Vector3(s * 0.312, 0.098, -1.611)
		pipe(step + Z * 0.064, step - Z * 0.049, 0.077, METAL, 8)
		beam(step, step - Y * 0.238, 0.048, INK)
		disk(step - Z * 0.055, -Z, 0.039, INK, 6)
		var rail := Vector3(s * 0.29, 0.64, -1.18)
		beam(rail, rail - Z * 0.213, 0.064, INK)
		beam(rail - Z * 0.213, Vector3(s * 0.15, 0.63, -1.44), 0.062, INK)
		beam(Vector3(s * 0.51, 0.28, -1.39), Vector3(s * 0.6, 0.41, 0.33), 0.098, LIME)
		for i in 8:
			b(Vector3(s * 0.434, 0.355, -0.94 + 0.14 * i), Vector3(0.23, 0.033, 0.074), STEEL)
		for i in 3:
			beam(Vector3(s * 0.473, 0.65, 0.43 + i * 0.115), Vector3(s * 0.38, 0.79, 0.32 + i * 0.115), 0.034, INK)
	beam(Vector3(-0.16, 0.63, -1.44), Vector3(0.16, 0.63, -1.44), 0.065, INK)


func _tub() -> void:
	for z: float in [-2.46, 1.66]:
		b(Vector3(0, 0.61, z), Vector3(2.28, 0.116, 0.49), WOOD)
		for s: float in SIDES:
			b(Vector3(s * 0.86, 0.36, z), Vector3(0.095, 0.49, 0.39), VARNISH)
	# Scissor chair. The wool blanket is folded over the aft thwart.
	for s: float in SIDES:
		beam(Vector3(s * 0.32, 0.15, -0.37), Vector3(s * 0.32, 1.14, -1.16), 0.044, METAL)
		beam(Vector3(s * 0.32, 0.15, -1.08), Vector3(s * 0.32, 0.62, -0.41), 0.044, METAL)
	b(Vector3(0, 0.59, -0.68), Vector3(0.68, 0.076, 0.54), LODEN)
	b(Vector3(0, 0.96, -1.06), Vector3(0.68, 0.37, 0.06), LODEN, Basis(X, -0.53))
	var p := Vector3(-0.38, 0.739, -2.47)
	b(p, Vector3(1.03, 0.14, 0.58), Color("#a33c34"))
	b(p + Vector3(0, -0.18, -0.29), Vector3(1.03, 0.48, 0.089), Color("#963533"))
	for i in 6:
		var x := X * (i * 0.18 - 0.45)
		panel(p + x + Y * 0.073, X * 0.037, Z * 0.29, INK, Y)
		panel(p + x - Y * 0.18 - Z * 0.34, X * 0.037, Y * 0.24, INK, -Z)
		panel(p + x + Y * 0.076 + X * 0.05, X * 0.009, Z * 0.29, ROPE, Y)
	for i in 3:
		panel(p + Y * 0.08 + Z * (i * 0.17 - 0.17), X * 0.51, Z * 0.014, ROPE, Y)
		panel(p - Y * (i * 0.17 + 0.02) - Z * 0.347, X * 0.51, Y * 0.015, ROPE, -Z)
	var flask := Vector3(0.48, 0.67, -2.46)
	pipe(flask, flask + Y * 0.33, 0.093, TEAL)
	pipe(flask + Y * 0.33, flask + Y * 0.437, 0.098, METAL)
	pipe(flask + X * 0.24, flask + X * 0.24 + Y * 0.103, 0.07, WHITE)
	disk(flask + X * 0.24 + Y * 0.106, Y, 0.059, VARNISH)
	var rod := Vector3(-1.24, 0.8, -1.71)
	pipe(rod - Y * 0.31, rod + Y * 0.24, 0.087, STEEL)
	var elbow := rod + Vector3(-0.21, 1.45, -0.38)
	var tip := elbow + Vector3(-0.38, 1.28, -0.61)
	beam(rod, elbow, 0.047, WOOD)
	beam(elbow, tip, 0.027, INK)
	pipe(rod + Y * 0.39, rod + Y * 0.39 - Z * 0.19, 0.127, STEEL)
	beam(tip, tip - Y * 1.78, 0.012, ROPE)
	pipe(tip - Y * 1.7, tip - Y * 1.91, 0.057, RED, 6, 0.015)
	for s: float in SIDES:
		beam(Vector3(s * 1.23, 0.855, -1.91), Vector3(s * 1.31, 0.88, 1.16), 0.074, WOOD)
		beam(Vector3(s * 1.31, 0.88, 1.16), Vector3(s * 1.1, 0.99, 2.14), 0.185, PIPING, 0.048)
		ring(Vector3(s * 0.86, 0.865, -3.04), Y, 0.206, 0.162, ROPE, 10, 0.025)
	stack(Vector3(0, 0, -3.31), [[0.12, 0.09, 0.09, -0.16], [0.86, 0.12, 0.14, -0.14],
		[0.93, 0.24, 0.28, -0.13], [1.25, 0.23, 0.29, -0.13], [1.31, 0.2, 0.22, -0.13]], [STEEL, WHITE, PETROL, WHITE])


func _driver(kind: String) -> MeshInstance3D:
	var d := Parts.new()
	var arm := Parts.new()
	var at_shoulder := Vector3.ZERO
	var ski := kind == "kamil"
	var old := kind == "zdzisiek"
	var tall := kind == "szymek"
	var shirt: Color = {"player": TEAL, "szymek": WHITE, "zdzisiek": LODEN, "kamil": INK}[kind]
	var vest: Color = LIME if ski else (PETROL if tall else Color("#eb632e"))
	var rot := Basis(X, 0.61 if ski else (0.04 if old else 0.13))
	for s: float in SIDES:
		var knee := Vector3(s * (0.35 if ski else 0.162), -0.39 if tall else -0.12, 0.09 if tall else 0.385)
		var boot := Vector3(knee.x, -0.81 if tall else -0.41, 0.02 if tall or ski else 0.44)
		d.beam(X * s * 0.129, knee, 0.191, INK)
		d.beam(knee, boot, 0.148, STEEL)
		d.b(boot + Z * 0.045, Vector3(0.155, 0.119, 0.263), WHITE if tall else RUBBER)
		var shoulder := rot * Vector3(s * 0.25, 0.491, 0)
		var elbow := Vector3(s * 0.338, 0.23, 0.374 if ski else 0.149)
		var hand := Vector3(s * 0.282, 0.3, 0.677) if ski else Vector3(s * 0.18, 0.392, 0.535)
		var sheet := d
		if s < 0.0:
			# The right arm turns at its own shoulder: it punches the air, shakes a fist or lifts a mug.
			sheet = arm
			elbow -= shoulder
			hand -= shoulder
			at_shoulder = shoulder
			shoulder = Vector3.ZERO
		sheet.beam(shoulder, elbow, 0.165, shirt)
		sheet.beam(elbow, hand, 0.119, INK if ski else SKIN)
		sheet.b(hand, Vector3(0.138, 0.12, 0.13), SKIN)
		if s < 0.0 and old:
			arm.pipe(hand + Y * 0.02, hand + Y * 0.26, 0.09, WHITE, 6)
			arm.b(hand + Vector3(-0.12, 0.14, 0), Vector3(0.05, 0.14, 0.05), WHITE)
	d.xform = Transform3D(rot, Vector3.ZERO)
	d.stack(Vector3.ZERO, [[-0.075, 0.194, 0.139, 0], [0.09, 0.209, 0.151, 0], [0.47, 0.26, 0.18, 0], [0.57, 0.202, 0.134, 0]], [shirt, vest, vest])
	for h: float in [0.145, 0.39]:
		d.b(Y * h, Vector3(0.49, 0.045, 0.36), INK)
		d.b(Y * h - Z * 0.19, Vector3(0.104, 0.051, 0.025), STEEL)
	if ski:
		d.b(Vector3(0, 0.285, -0.193), Vector3(0.33, 0.293, 0.028), INK)
		d.lettering("12", Vector3(0, 0.285, -0.212), -X, Y, 0.028, WHITE)
	else:
		for s: float in SIDES:
			d.beam(Vector3(s * 0.178, 0.434, -0.17), Vector3(s * 0.147, 0.53, -0.159), 0.068, WHITE)
	d.pipe(Y * 0.526, Y * 0.665, 0.102, SKIN)
	d.stack(Y * 0.6, [[0, 0.077, 0.096, 0.047], [0.077, 0.135, 0.141, 0.017], [0.217, 0.133, 0.137, 0.008], [0.275, 0.103, 0.094, 0]], [SKIN])
	d.b(Vector3(0, 0.717, 0.162), Vector3(0.046, 0.065, 0.053), SKIN)
	d.b(Vector3(0, 0.761, -0.091), Vector3(0.244, 0.15, 0.127), METAL if old else VARNISH)
	if old:
		d.pipe(Y * 0.765, Y * 0.82, 0.221, ROPE, 10, 0.149)
		d.pipe(Y * 0.821, Y * 0.921, 0.155, ROPE, 10, 0.131)
		d.pipe(Y * 0.819, Y * 0.856, 0.157, LODEN, 10, 0.15, false)
		d.b(Vector3(0, 0.673, 0.155), Vector3(0.132, 0.041, 0.038), METAL)
	elif tall:
		d.stack(Y * 0.77, [[0, 0.131, 0.14, 0], [0.109, 0.148, 0.171, 0.024], [0.16, 0.112, 0.11, 0.05]], [VARNISH, WOOD])
		for s: float in SIDES:
			d.b(Vector3(s * 0.071, 0.856, 0.198), Vector3(0.123, 0.076, 0.036), INK)
			d.beam(Vector3(s * 0.121, 0.856, 0.197), Vector3(s * 0.149, 0.76, -0.086), 0.023, INK)
		d.beam(Vector3(-0.025, 0.86, 0.2), Vector3(0.025, 0.86, 0.2), 0.022, INK)
	else:
		d.stack(Y * 0.625, [[0, 0.146, 0.125, -0.052], [0.093, 0.168, 0.171, -0.019], [0.198, 0.174, 0.187, 0],
			[0.296, 0.127, 0.137, 0], [0.323, 0.079, 0.089, 0]], [INK, LIME if ski else RED, WHITE, WHITE])
		d.b(Vector3(0, 0.778, 0.172), Vector3(0.294, 0.08, 0.057), INK)
		d.beam(Vector3(0, 0.836, -0.184), Vector3(0, 0.925, -0.141), 0.045, LIME if ski else RED)
		d.beam(Vector3(0, 0.925, -0.141), Vector3(0, 0.947, 0.074), 0.045, LIME if ski else RED)
	var body := d.node("driver", HELM[kind])
	body.add_child(arm.node("arm", at_shoulder))
	return body
