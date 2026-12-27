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


# Welded gores. Rows run from the drooping tail stock to the upper lip.
# [z, centre y, half beam, half height]
const FISH := [[-4.88, 2.48, 0.18, 0.32], [-4.23, 2.63, 0.29, 0.47],
	[-3.13, 2.71, 0.54, 0.96], [-1.84, 2.78, 0.81, 1.47],
	[-0.38, 2.79, 1.02, 1.96], [1.16, 2.79, 1.1, 2.21],
	[2.87, 2.83, 1.08, 2.14], [3.94, 2.89, 0.98, 1.91],
	[5.08, 2.96, 0.78, 1.47], [6.04, 3.03, 0.48, 0.84], [6.81, 3.1, 0.11, 0.14]]
const GORES := ["#c5eff1", "#42aeab", "#126676", "#105569", "#36a7a0", "#c5eff1",
	"#fafffa", "#b2c8d6", BELLY, BELLY, "#bed2de", "#fafffa"]


func _scale_point(row: Array, i: int) -> Vector3:
	var a := TAU * i / 12
	return Vector3(cos(a) * row[2], float(row[1]) + sin(a) * float(row[3]), row[0])


# Follow the actual flats between rings. h is height relative to the local radius.
func _flank(z: float, h: float, side: float) -> Vector3:
	var k := 1
	while z > FISH[k][0]:
		k += 1
	var u := inverse_lerp(FISH[k - 1][0], FISH[k][0], z)
	var i := floori(asin(h) * 6 / PI)
	var a := _scale_point(FISH[k - 1], i).lerp(_scale_point(FISH[k], i), u)
	var e := _scale_point(FISH[k - 1], i + 1).lerp(_scale_point(FISH[k], i + 1), u)
	var p := a.lerp(e, inverse_lerp(sin(i * PI / 6), sin((i + 1) * PI / 6), h))
	p.x = (p.x + 0.024) * side
	return p


func _fin(outline: Array, crown: Vector3, ink: Color) -> void:
	for s: float in SIDES:
		for i in outline.size():
			t(outline[i - 1], outline[i], Vector3(crown.x * s, crown.y, crown.z), ink if i % 2 else ink.lightened(0.19), s * X)


func _skin() -> void:
	for k in range(1, FISH.size()):
		var row: Array = FISH[k]
		for i in 12:
			var a := _scale_point(FISH[k - 1], i)
			var e := _scale_point(row, i)
			var f := _scale_point(row, i + 1)
			var n := Vector3(cos(TAU * (i + 0.5) / 12), sin(TAU * (i + 0.5) / 12), 0)
			var col := Color(GORES[i])
			q(a, e, f, _scale_point(FISH[k - 1], i + 1), col.lightened(0.12 if k % 2 else 0.0), n)
			if i in [0, 6]:
				beam(a, e, 0.094, METAL)
			if k in [3, 6]:
				beam(e, f, 0.124, FIN)
			if k == 1:
				t(a, _scale_point(FISH[0], i + 1), Vector3(0, 2.48, -4.88), FIN, -Z)
			if k == FISH.size() - 1:
				t(e, f, Vector3(0, 3.1, 6.83), FIN, Z)
	# Distinct inflated lobes share a narrow root. The deep notch stays open.
	for s: float in SIDES:
		var root := Vector3(0, 2.43, -5.31)
		_fin([Vector3(0, 2.5, -4.48), Vector3(0, 2.5 + s * 0.43, -4.69),
			Vector3(0, 2.39 + s * 1.99, -6.77), Vector3(0, 2.27 + s * 1.8, -7.03),
			Vector3(0, 2.31 + s * 1.34, -6.85), root], Vector3(0.26, 2.41 + s * 0.54, -5.51), SEA)
	_fin([Vector3(0, 4.26, -1.48), Vector3(0, 5.39, -1.61), Vector3(0, 5.91, -1.41),
		Vector3(0, 6.07, -1.03), Vector3(0, 5.95, -0.69), Vector3(0, 4.81, 0.63)],
		Vector3(0.26, 5.23, -0.76), SEA)
	# Lower jaw projects past the tip of the snout.
	pipe(Vector3(0, 2.52, 6.02), Vector3(0, 2.95, 7.05), 0.368, SILVER, 8, 0.115)
	for s: float in SIDES:
		beam(Vector3(0, 3.03, 6.98), Vector3(0.31 * s, 2.88, 6.48), 0.09, INK)
		beam(Vector3(0.31 * s, 2.88, 6.48), _flank(6.02, -0.42, s), 0.09, INK)
		var eye := _flank(4.96, 0.18, s)
		var n := Vector3(s, 0.1, 0.21).normalized()
		var frame := axes(n)
		pipe(eye - n * 0.27, eye + n * 0.09, 0.78, INK, 16, 0.74)
		disk(eye + n * 0.108, n, 0.686, Color("#fff3ac"), 16)
		var pupil := eye + n * 0.129 - frame.y * 0.106 - frame.x * s * 0.132
		disk(pupil, n, 0.416, Color.BLACK, 14)
		disk(pupil + n * 0.018 + frame.y * 0.17, n, 0.101, Color.WHITE)
		beam(_flank(4.43, 0.59, s), _flank(5.08, 0.78, s), 0.101, INK)
		var gill := _flank(3.98, 0.56, s)
		for p: Vector2 in [Vector2(3.57, 0.26), Vector2(3.46, -0.17), Vector2(3.61, -0.49), Vector2(4.11, -0.72)]:
			var end := _flank(p.x, p.y, s)
			beam(gill, end, 0.094, SEA)
			gill = end
		for j in 10:
			var z := -2.85 + j * 0.568
			var mid := _flank(z, 0.256, s)
			var tip := _flank(z + 0.26, 0.25, s)
			for dy: float in SIDES:
				var edge := _flank(z + 0.09, 0.25 + dy * 0.17, s)
				t(mid, tip, edge, Color.WHITE if dy > 0 else Color("#81b3c7"), X * s)
		var wing := _flank(3.21, -0.18, s)
		var end := wing + Vector3(s * 0.52, -0.78, -1.65)
		for face: float in SIDES:
			t(wing, wing - Z * 0.99, end, SEA, X * s * face)
			t(wing, wing - Y * 0.52, end, FIN, X * s * face)
	var valve := _flank(-0.79, -0.25, 1)
	pipe(valve - X * 0.13, valve + X * 0.11, 0.23, STEEL, 10)
	pipe(valve + X * 0.11, valve + X * 0.22, 0.16, INK)
	var patch := _flank(0.7, -0.23, -1) - X * 0.035
	var up := Vector3(-0.134, 1, 0.18)
	panel(patch, Z * 0.46, up * 0.29, GOLD, -X)
	for i in 4:
		panel(patch - X * 0.021 + Z * (i * 0.17 - 0.26), Z * 0.021, up * 0.179, WOOD, -X)


func fish() -> Node3D:
	_skin()
	for s: float in SIDES:
		var sign_at := Vector3(2.086 * s, 0.957, 0)
		b(sign_at, Vector3(0.075, 0.754, 5.64), SEA)
		lettering("SZPROTKA 1:80", sign_at + X * s * 0.052, -Z * s, Y, 0.073, WHITE)
		b(Vector3(s * 1.56, 0.08, 0), Vector3(0.92, 0.81, 11.84), SEA)
		for z: float in [-4.81, 4.81]:
			var post := Vector3(s * 2.02, 0.78, z)
			beam(post - Y * 0.33, post + Y * 0.15, 0.145, INK)
			rope(post, _flank(z * 0.54, -0.25, s), 0.57, 0.075)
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


func _sand() -> void:
	# The fast route goes over the +X shallows, six metres off centre.
	# Leave that shelf awash and put the high windrows behind the animals.
	var rows := [[-22.5, 0.18, -0.14], [-18, 2.86, 0.23], [-14, 3.74, 0.45],
		[-11, 4.55, 0.57], [-8, 5.79, 0.79], [-5, 6.61, 0.94], [-2, 7, 0.94],
		[2, 6.78, 0.94], [5, 6.47, 0.94], [8, 5.93, 0.71], [11, 5.34, 0.63],
		[14, 4.78, 0.41], [19, 3.22, 0.21], [22.5, 0.12, -0.17]]
	var inks := ["#68594b", "#9f7e59", "#d9ab68", "#ffe2a1", "#cda260",
		"#f9dba0", "#bf9158", SAND, "#ffde97", "#aa865e", "#695649"]
	var prev: Array[Vector3] = []
	for row: Array in rows:
		var z: float = row[0]
		var w: float = row[1]
		var h: float = row[2]
		var ripple := sin(z * 1.35)
		var ridge := minf(1.0, maxf(h, 0.0))
		var edge: Array[Vector3] = [Vector3(-w, -0.33, z), Vector3(-w * 0.94, minf(h, 0.08), z),
			Vector3(-w * 0.83, minf(h, 0.25), z), Vector3(-w * 0.71, h * 0.73, z),
			Vector3(-w * (0.61 + ripple * 0.065), h + ridge * (0.48 + ripple * 0.34), z),
			Vector3(-w * 0.47, h * 0.81, z), Vector3(-w * (0.31 - ripple * 0.086), h + ridge * (0.69 - ripple * 0.34), z),
			Vector3(-w * 0.12, h, z), Vector3(w * 0.38, h, z),
			Vector3(w * 0.57, minf(h, 0.24 + ripple * 0.061), z),
			Vector3(w * 0.77, minf(h, 0.064), z), Vector3(w, -0.31, z)]
		if not prev.is_empty():
			for i in inks.size():
				q(prev[i], prev[i + 1], edge[i + 1], edge[i], Color(inks[i]), Y)
		prev = edge


func _willow(p: Vector3, height: float) -> void:
	for j in 6:
		var tip := p + Vector3(cos(j * 4.0) * 0.48, 0.69 + 0.17 * sin(j * 7.0), sin(j * 4.0) * 0.47) * height
		beam(p, tip, 0.082, WOOD)
		pipe(tip - Y * height * 0.28, tip, height * 0.16, Color("#576941"), 5, height * 0.29, false)
		pipe(tip, tip + Y * height * 0.49, height * 0.29, Color("#a3b464") if j % 2 else Color("#819652"), 5, 0.029, false)


func _reeds(p: Vector3) -> void:
	for j in 15:
		var base := p + Vector3(sin(j * 4.0) * 0.18, 0, j * 0.12)
		var tip := base + Vector3(0.45 * sin(j * 2.0), 1.12 + 0.47 * cos(j * 7.5), 0.33 * cos(j * 3.7))
		for s: float in SIDES:
			t(base - Z * 0.105, base + Z * 0.105, tip, Color("#8d9738") if j % 3 else ROPE, X * s)
		if j % 4 == 0:
			beam(tip - Y * 0.18, tip + Y * 0.19, 0.082, Color("#734631"))


func _trolley() -> void:
	xform = Transform3D(Basis(Y, -0.81) * Basis(Z, 0.39), Vector3(1.12, 0.48, -11.17))
	for s: float in SIDES:
		var side := X * s * 0.39
		beam(side - Z * 0.61, side + Z * 0.61, 0.058, STEEL)
		beam(side - Z * 0.36, side - Z * 0.83 + Y * 1.17, 0.066, STEEL)
		for z: float in SIDES:
			var axle := side + Z * z * 0.506 - Y * 0.112
			pipe(axle - X * 0.05, axle + X * 0.05, 0.137, INK, 6)
		for j in 7:
			var p := side + Y * 0.42 + Z * (j * 0.18 - 0.51)
			beam(p, p + Y * 0.59 + Z * (j - 3) * 0.045, 0.032, METAL)
			if j % 3 == 0:
				beam(p, p - side * 2, 0.033, STEEL)
		for j in 4:
			var p := side + Y * (0.42 + 0.196 * j) + Z * 0.03
			var span := Z * (0.54 + 0.045 * j)
			beam(p - span, p + span, 0.034, METAL)
			beam(p + span, p + span - side * 2, 0.034, METAL)
	beam(Vector3(-0.42, 1.17, -0.83), Vector3(0.42, 1.17, -0.83), 0.095, RED)
	xform = Transform3D.IDENTITY


func _gull(p: Vector3, yaw: float) -> void:
	xform = Transform3D(Basis(Y, yaw), p)
	for s: float in SIDES:
		beam(X * s * 0.09, X * s * 0.08 + Y * 0.24, 0.035, GOLD)
		var wing := Vector3(s * 0.17, 0.42, 0)
		beam(wing, wing - Z * 0.52 - Y * 0.12, 0.128, METAL)
		beam(wing - Z * 0.49 - Y * 0.12, wing - Z * 0.66 - Y * 0.18, 0.089, INK)
	b(Y * 0.32, Vector3(0.35, 0.27, 0.68), WHITE)
	b(Vector3(0, 0.53, 0.29), Vector3(0.25, 0.32, 0.26), WHITE)
	b(Vector3(0, 0.54, 0.34), Vector3(0.264, 0.058, 0.059), INK)
	pipe(Vector3(0, 0.49, 0.39), Vector3(0, 0.48, 0.67), 0.074, GOLD, 5, 0.009)
	xform = Transform3D.IDENTITY


func island() -> Node3D:
	_sand()
	_boar(Vector3(0.61, 1.57, -2.76), -0.91, 1.21, 2.04)
	_boar(Vector3(1.21, 1.49, -0.85), -1.63, -1.47, 1.76)
	_boar(Vector3(0.38, 1.59, 0.18), -2.06, 1.44, 2.15)
	_willow(Vector3(-2.89, 0.55, 6.24), 2.9)
	_willow(Vector3(-3.78, 0.44, 3.86), 1.67)
	_willow(Vector3(-2.12, 0.42, -8.53), 1.83)
	_reeds(Vector3(2.27, 0.28, 7.78))
	_reeds(Vector3(-4.78, 0.33, -5.14))
	_reeds(Vector3(1.48, 0.13, -15.42))
	_reeds(Vector3(-1.62, 0.17, 14.65))
	_trolley()
	var top := Vector3(-0.28, 3.12, -6.78)
	beam(top - Y * 2.61, top, 0.245, WOOD)
	beam(top - Z * 0.87, top + Z * 0.87, 0.18, ROPE)
	_gull(top + Y * 0.09 - Z * 0.51, 2.36)
	_gull(top + Y * 0.09 + Z * 0.46, 0.72)
	return node("sandbank")
