extends "res://scripts/river/river_model_parts.gd"
## Wall fittings share a local frame, +X downstream and +Z out over the river.
const STONE := [Color("#999792"), Color("#aba79d"), Color("#929393"), Color("#b3ab9f"), Color("#a8a6a0")]
const IRON := Color("#37414a")
const MOSS := Color("#515e59")
const SIDES := [-1.0, 1.0]


func courses(a: Vector3, end: Vector3, id: int) -> void:
	# One running bond in the water, three above. A recessed bed of mortar shows
	# through the joints. The coping turns over the top and casts its own shadow.
	var u := (end - a).normalized()
	var n := u.cross(Y).normalized()
	var base := a * Vector3(1, 0, 1)
	var foot := end * Vector3(1, 0, 1)
	q(base - Y * 0.48, foot - Y * 0.48, end, a, Color("#676765"), n)
	var levels := [-0.39, 0.225, 0.41, 0.675, 0.96]
	for i in 4:
		var lo: float = levels[i]
		var hi: float = levels[i + 1]
		var start := base + Y * (lo if i == 0 else a.y * lo)
		var stop := foot + Y * (lo if i == 0 else end.y * lo)
		var upper := base + Y * a.y * hi
		var last := foot + Y * end.y * hi
		var breaks := [0, 0.5, 1] if i % 2 else [0, 0.249, 0.756, 1]
		for j in range(1, breaks.size()):
			var offset := n * (0.039 + 0.009 * sin(id * 37 + i * 11 + j))
			var k := (id * 17 + i * 3 + j * 11) % STONE.size()
			var ink: Color = STONE[k]
			if i == 0:
				ink = MOSS.lightened(0.024 * k)
			elif i == 1:
				ink = ink.darkened(0.22)
			var l: float = breaks[j - 1]
			var r: float = breaks[j]
			var gap := u * 0.018 if j > 1 or i % 2 == 1 else Vector3.ZERO
			q(start.lerp(stop, l) + offset + gap, start.lerp(stop, r) + offset,
				last.lerp(upper, 1 - r) + offset - Y * 0.021, upper.lerp(last, l) + offset + gap - Y * 0.021, ink, n)
	var cap := n * 0.134
	q(a + cap, end + cap, end + cap - Y * 0.144, a + cap - Y * 0.144, Color("#c5bfb1"), n)
	q(a + cap, a - n * 1.08, end - n * 1.08, end + cap, Color("#d5cfc0") if id % 3 else Color("#c6beb1"), Y)
	q(a - n * 1.08, end - n * 1.08, end - n * 1.08 - Y * 0.89, a - n * 1.08 - Y * 0.89, STONE[1], -n)


func ladder(h: float) -> void:
	for s: float in SIDES:
		var top := Vector3(0.311 * s, 0.594, 0.295)
		beam(top, top - Y * (h + 0.85), 0.073, METAL)
		beam(top, top - Z * 0.465, 0.073, GOLD)
		beam(top - Z * 0.465, top - Z * 0.465 - Y * 0.624, 0.073, STEEL)
		beam(top - Y * (h + 0.245), top - Y * (h + 0.245) - Z * 0.31, 0.071, STEEL)
	for i in ceili((h + 0.33) / 0.347):
		var p := Vector3(0, 0.09 - i * 0.347, 0.292)
		beam(p - X * 0.311, p + X * 0.311, 0.063, STEEL if i > 2 else GOLD)


func hanger(tyre: bool, h: float) -> void:
	var p := Vector3(0, -0.31, 0.124)
	b(p, Vector3(0.37, 0.22, 0.097), IRON)
	ring(p + Z * 0.099 - Y * 0.165, Z, 0.196, 0.136, METAL, 9, 0.033)
	if tyre:
		var center := Vector3(0, 0.46 - h, 0.275)
		ring(center, Z, 0.489, 0.253, INK, 11, 0.146)
		for s: float in SIDES:
			beam(p + Z * 0.137, center + X * 0.194 * s + Y * 0.27, 0.054, ROPE)
			beam(center + X * 0.194 * s + Y * 0.27, center + X * 0.194 * s + Y * 0.43 + Z * 0.108, 0.054, ROPE)


func rails(length: float) -> void:
	for y: float in [0.412, 0.718, 1.041]:
		beam(Y * y - X * length * 0.5, Y * y + X * length * 0.5, 0.066 if y < 1 else 0.093, IRON)
	var posts := ceili(length / 2.47)
	for i in posts + 1:
		var p := X * length * (float(i) / posts - 0.5)
		beam(p - Y * 0.082, p + Y * 1.074, 0.073, STEEL)


func lamp() -> void:
	beam(-Y * 0.12, Y * 4.85, 0.116, STEEL)
	beam(Y * 3.12, Y * 3.12 + Z * 1.27, 0.085, STEEL)
	b(Y * 3.052 + Z * 0.883, Vector3(0.283, 0.114, 0.71), WHITE)
	# Slight twist puts the canvas in silhouette when looking nearly down the row.
	for s: float in SIDES:
		var tack := Vector3(0.55 * s, 3.23, 1.218)
		t(Y * 3.19, Y * 4.791, tack, WHITE, X * s)
		t(Y * 3.19, Y * 4.791, tack, ROPE, -X * s)
		beam(Y * 3.14 + Z * 1.215, tack, 0.051, STEEL)


func rescue() -> void:
	beam(-Y * 0.093, Y * 1.955, 0.109, RED)
	b(Y * 1.97, Vector3(1.118, 0.123, 0.401), RED)
	ring(Y * 1.296 + Z * 0.154, Z, 0.509, 0.295, RED, 12, 0.11, true)
	b(Y * 0.551, Vector3(0.525, 0.222, 0.281), WHITE)


func planter() -> void:
	b(Y * 0.279, Vector3(2.15, 0.573, 0.764), WOOD)
	b(Y * 0.579, Vector3(2.21, 0.09, 0.818), IRON)
	for i in 6:
		var p := Vector3(i * 0.34 - 0.85, 0.57, sin(3.7 * i) * 0.22)
		pipe(p, p + Y * (0.39 + 0.25 * sin(i * 5.0)) + X * 0.124, 0.312,
			Color("#708553") if i % 3 else Color("#416859"), 5, 0.157)


func parasol(id: int) -> void:
	var ink: Color = [SEA, RED, GOLD][id % 3]
	beam(-Y * 0.15, Y * 2.76, 0.096, WOOD)
	for i in 10:
		var a := radial(axes(Y), i, 10) * 1.807 + Y * 2.16
		var e := radial(axes(Y), i + 1, 10) * 1.807 + Y * 2.16
		var col := ink if i % 2 else WHITE
		t(a, e, Y * 2.78, col, Y)
		t(a, e, Y * 2.78, col.darkened(0.21), -Y)
		q(a, e, e - Y * 0.139, a - Y * 0.139, col, a - Y * 2.16)


func bike(ink: Color) -> void:
	xform.basis *= Basis(X, -0.162)
	var pedal := Vector3(0, 0.354, 0)
	for s: float in SIDES:
		var hub := Vector3(s * 0.614, 0.347, 0)
		ring(hub, Z, 0.359, 0.302, INK, 12)
		beam(hub, pedal, 0.049, ink)
		for i in 3:
			var spoke := radial(axes(Z), i, 6) * 0.324
			panel(hub, spoke, spoke.cross(Z) * 0.024, METAL, Z)
	var seat := Vector3(-0.211, 0.879, 0)
	var bar := Vector3(0.431, 0.863, 0)
	beam(pedal, seat, 0.052, ink)
	beam(pedal, bar, 0.056, ink)
	beam(seat, Vector3(-0.62, 0.339, 0), 0.049, ink)
	beam(bar, Vector3(0.62, 0.339, 0), 0.055, STEEL)
	beam(seat, bar, 0.053, ink)
	b(seat + Y * 0.063, Vector3(0.308, 0.11, 0.151), INK)
	beam(bar, bar + Y * 0.186, 0.048, METAL)
	beam(bar + Y * 0.186 - Z * 0.243, bar + Y * 0.186 + Z * 0.243, 0.053, IRON)
