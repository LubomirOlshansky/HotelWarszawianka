extends "res://scripts/river/river_model_parts.gd"
const Boar := preload("res://scripts/boar_models.gd")
const SILVER := Color("#c4d4da")
const FIN := Color("#658b9b")
const BELLY := Color("#eff2e5")
const SAND := Color("#e7ca8d")
const SIDES := [-1.0, 1.0]


func ramp() -> Node3D:
	var angle := -atan(1.44 / 9.0)
	var slope := Basis(X, angle)
	var run := Vector3(0, 1.44, 9)
	for s: float in SIDES:
		var x := X * 1.68 * s
		beam(x + Vector3(0, -0.36, -4.48), x + Vector3(0, 1.08, 4.48), 0.25, INK)
		for i in 4:
			var center := x + Vector3(0, 0.057 * i, 0.46 + i * 1.09)
			pipe(center - X * 0.69, center + X * 0.69, 0.492, SEA, 10)
			for k: float in SIDES:
				pipe(center + X * k * 0.44, center + X * k * 0.52, 0.503, STEEL, 10)
		beam(x + Z * 4.03, x + Z * 4.03 + Y, 0.17, STEEL)
	for i in 26:
		var p := Vector3(0, -0.238, -4.5) + run * ((i + 0.5) / 26.0)
		b(p, Vector3(5, 0.184, run.length() / 26.0 - 0.012), [WOOD, Color("#ca9352"), Color("#ad6b3c")][i % 3], slope)
		for s: float in SIDES:
			panel(p + X * 2.32 * s + slope.y * 0.099, X * 0.18, slope.z * 0.17, WHITE if i % 4 < 2 else RED, Y)
	for i in 3:
		var p := Vector3(0, -0.122, -4.5) + run * (0.29 + 0.28 * i)
		for s: float in SIDES:
			var edge := p + X * s * 1.62 - slope.z * 1.13
			q(p, edge, edge - slope.z * 0.8, p - slope.z * 0.8, WHITE, Y)
	return node("jetty")


# Welded gores, with a waist at the circumferential seams. [z, centre y, radius x, radius y]
const FISH := [[-5.31, 1.55, 0.2, 0.43], [-4.13, 1.85, 0.42, 0.54], [-2.95, 2.16, 0.79, 1.0],
	[-1.4, 2.45, 1.13, 1.46], [-1.31, 2.45, 1.09, 1.44], [-1.23, 2.47, 1.16, 1.51],
	[0.45, 2.57, 1.41, 1.87], [2.18, 2.64, 1.55, 2.04], [2.28, 2.64, 1.5, 2.0], [2.37, 2.64, 1.56, 2.05],
	[3.56, 2.68, 1.53, 1.99], [4.74, 2.71, 1.32, 1.73], [5.65, 2.65, 1.03, 1.34],
	[6.56, 2.52, 0.57, 0.77], [7.0, 2.46, 0.11, 0.18]]
const GORES := [SILVER, "#a6bcc7", "#648397", "#396477", "#4f7588", "#92afbd", SILVER,
	"#d6dfe0", BELLY, BELLY, "#e7ebe6", "#dae3e4"]


func _scale_point(row: Array, i: int) -> Vector3:
	var a := TAU * i / 12
	return Vector3(cos(a) * row[2], float(row[1]) + sin(a) * float(row[3]), row[0])


func _fin(outline: Array, crown: Vector3, ink: Color) -> void:
	for s: float in SIDES:
		for i in outline.size():
			t(outline[i - 1], outline[i], Vector3(crown.x * s, crown.y, crown.z), ink if i % 2 else ink.lightened(0.13), s * X)


func fish() -> Node3D:
	for k in range(1, FISH.size()):
		var row: Array = FISH[k]
		for i in 12:
			var a := _scale_point(FISH[k - 1], i)
			var e := _scale_point(row, i)
			var col := Color(GORES[i])
			var n := Vector3(cos(TAU * (i + 0.5) / 12), sin(TAU * (i + 0.5) / 12), 0)
			q(a, e, _scale_point(row, i + 1), _scale_point(FISH[k - 1], i + 1), col.darkened(0.23) if k in [4, 8] else col, n)
			if i in [0, 6] and k < 12:
				beam(a, e, 0.048, METAL)
			if k == FISH.size() - 1:
				t(e, _scale_point(row, i + 1), Vector3(0, 2.46, 7), FIN, Z)
	_fin([Vector3(0, 1.92, -4.84), Vector3(0, 2.89, -6.63), Vector3(0, 2.75, -7),
		Vector3(0, 1.55, -6.32), Vector3(0, 0.62, -6.96), Vector3(0, 0.58, -6.14), Vector3(0, 1.14, -5.09)], Vector3(0.34, 1.56, -5.8), FIN)
	_fin([Vector3(0, 3.63, -1.41), Vector3(0, 4.97, -1.58), Vector3(0, 4.85, -0.91),
		Vector3(0, 4.13, 0.92)], Vector3(0.37, 4.21, -0.43), FIN)
	for s: float in SIDES:
		var eye := Vector3(s * 1.252, 2.96, 5.09)
		var n := Vector3(s, 0.13, 0.37).normalized()
		var frame := axes(n)
		pipe(eye - n * 0.18, eye + n * 0.09, 0.59, FIN, 12, 0.563)
		disk(eye + n * 0.099, n, 0.515, WHITE, 12)
		disk(eye + n * 0.108 - Y * 0.139 + frame.x * 0.098 * s, n, 0.261, INK, 10)
		disk(eye + n * 0.117 - Y * 0.103 + frame.x * 0.186 * s, n, 0.064, WHITE)
		# One eyelid has lost pressure.
		if s > 0:
			var lid := eye + n * 0.167
			for i in 6:
				t(lid, lid + radial(frame, i, 12) * 0.56, lid + radial(frame, i + 1, 12) * 0.56, FIN, n)
			beam(lid - frame.x * 0.57, lid + frame.x * 0.57, 0.053, INK)
		beam(Vector3(s * 0.12, 2.37, 6.995), Vector3(s * 0.68, 2.12, 6.26), 0.075, STEEL)
		rope(Vector3(s * 1.5, 3.22, 3.78), Vector3(s * 1.3, 1.78, 3.71), 0.0, 0.055, FIN, 2)
		var wing := Vector3(1.58 * s, 2.22, 2.96)
		var end := Vector3(2.03 * s, 1.32, 0.58)
		for face: float in SIDES:
			t(wing, wing - Z * 1.28, end, FIN, X * s * face)
			t(wing, wing - Y * 0.72, end, Color("#8eacb7"), X * s * face)
		var valve := Vector3(1.406 * s, 2.51, 0.55)
		pipe(valve - X * s * 0.1, valve + X * s * 0.108, 0.218, STEEL, 10)
		pipe(valve + X * s * 0.109, valve + X * s * 0.18, 0.155, INK)
		var tape := Vector3(s * 1.437, 3.2, 1.04)
		var up := Vector3(-0.19 * s, 0.96, 0.15)
		panel(tape, Vector3(0.059 * s, -0.051, 0.394), up * 0.25, GOLD, s * X)
		for i in 4:
			panel(tape + X * s * 0.021 + Z * (i * 0.159 - 0.24), Z * 0.019, up * 0.147, WOOD, s * X)
		b(Vector3(s * 1.56, 0.08, 0), Vector3(0.92, 0.81, 11.84), SEA)
		for z: float in [-4.81, 4.81]:
			var post := Vector3(s * 2.02, 0.78, z)
			beam(post - Y * 0.33, post + Y * 0.15, 0.145, INK)
			rope(post, Vector3(s * 1.15, 2.28, z * 0.54), 0.57, 0.075)
			rope(post, Vector3(s * 2.48, -0.26, z * 1.27), 0.17, 0.085)
	for i in 17:
		b(Vector3(0, 0.505, i * 0.69 - 5.52), Vector3(4.27, 0.17, 0.679), WOOD if i % 2 else ROPE)
	var fan := Vector3(0.99, 1.045, -3.81)
	pipe(fan - Z * 0.293, fan + Z * 0.29, 0.446, RED, 12)
	disk(fan - Z * 0.3, -Z, 0.369, INK, 12)
	for i in 5:
		var bar := fan - Z * 0.317 + Y * (i * 0.12 - 0.24)
		beam(bar - X * 0.26, bar + X * 0.26, 0.032, METAL)
	pipe(fan, Vector3(0.52, 1.88, -3.19), 0.239, RED)
	rope(fan + X * 0.34, Vector3(1.79, 0.63, -4.96), 0.156, 0.046, INK)
	return node("sprat")


# Bake the existing family's adult vertices into the island. Roll onto one flank about the
# shoulder, fold the lower legs in, and discard the shader-only piglet stripe faces.
func _boar(p: Vector3, yaw: float, roll: float, scale: float) -> void:
	var arrays := Boar.mesh().surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var tags: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var inks: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var pose := Basis(Y, yaw) * Basis(Z, roll)
	for i in range(0, idx.size(), 3):
		if roundi(tags[idx[i]].x) == Boar.STRIPE:
			continue
		var face: Array[Vector3] = []
		for j in 3:
			var k := idx[i + j]
			var point := verts[k]
			if tags[k].y >= Boar.LEG:
				point.y = 0.42 + (point.y - 0.42) * 0.43
			face.append(p + pose * (point - Y * 0.69) * scale)
		var n := (face[2] - face[0]).cross(face[1] - face[0])
		t(face[0], face[1], face[2], inks[idx[i]], n)


func island() -> Node3D:
	# Two long shallows, slightly darker at the wet rim. The boars share a level patch.
	var prev: Array[Vector3] = []
	var rows := [[-22.5, 0.21, -0.14], [-18, 2.86, 0.14], [-13, 4.18, 0.49], [-7, 6.61, 0.88],
		[0, 7, 0.88], [7, 6.07, 0.88], [13, 4.78, 0.51], [19, 3.22, 0.13], [22.5, 0.12, -0.17]]
	for row: Array in rows:
		var w: float = row[1]
		var h: float = row[2]
		var z: float = row[0]
		var edge: Array[Vector3] = [Vector3(-w, -0.37, z), Vector3(-w * 0.88, minf(0.12, h), z),
			Vector3(-w * 0.44, h, z), Vector3(w * 0.58, h, z), Vector3(w * 0.93, minf(h, 0.135), z), Vector3(w, -0.34, z)]
		if not prev.is_empty():
			for i in 5:
				q(prev[i], prev[i + 1], edge[i + 1], edge[i], Color(["#b39567", "#dbb97b", SAND, "#f2d796", "#b29264"][i]), Y)
		prev = edge
	_boar(Vector3(0.61, 1.23, -3.62), -1.14, 1.21, 1.24)
	_boar(Vector3(1.97, 1.19, -1.26), -1.95, -1.47, 1.04)
	_boar(Vector3(1.61, 1.26, 1.36), -0.62, 1.44, 1.37)
	for i in 6:
		var p := Vector3(sin(7.7 * i) * 1.83, 0.96, 4.45 + 0.41 * i)
		pipe(p, p + Vector3(1.34 - i * 0.28, 0.16, 0.55), 0.119, ROPE if i % 2 else WOOD, 5, 0.035)
	var foot := Vector3(0, 0.47, -13)
	for s: float in SIDES:
		beam(foot + X * s * 0.093, foot + X * s * 0.074 + Y * 0.68, 0.041, INK)
	stack(foot, [[0.53, 0.12, 0.21, 0], [0.75, 0.204, 0.431, 0.11], [0.913, 0.114, 0.33, 0.15]], [SILVER, STEEL])
	beam(foot + Vector3(0, 0.74, -0.24), foot + Y * 1.143, 0.121, WHITE)
	beam(foot + Y * 1.135, foot + Vector3(0, 1.429, -0.235), 0.098, WHITE)
	var head := foot + Vector3(0, 1.46, -0.27)
	b(head, Vector3(0.17, 0.141, 0.32), WHITE)
	b(head + Y * 0.074, Vector3(0.171, 0.043, 0.37), INK)
	pipe(head - Z * 0.144, head - Z * 0.55, 0.067, GOLD, 5, 0.008)
	return node("sandbank")
