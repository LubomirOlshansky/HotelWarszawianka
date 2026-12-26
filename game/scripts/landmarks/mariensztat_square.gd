extends "res://scripts/landmarks/shared.gd"
## The fountain, Przekupka and the east terrace of Rynek Mariensztacki.

# Centre of the mapped water and rim's bounds (centrum areas 2025, lines 1091).
const MARIENSZTAT_FOUNTAIN := Vector2(-466.0, -1379.1)
# The plinth moves 1.25 m east of the brief's pin to clear Boczna.
const MZ_STATUE := Vector2(-533.25, -1343.5)
# Keep the north corner inside the square where the mapped cycleway turns toward Garbarska.
const MZ_EDGE := [Vector2(-470, -1391.8), Vector2(-457.4, -1391.55), Vector2(-454.6, -1384.6),
		Vector2(-454.6, -1346), Vector2(-468.6, -1346)]
const MZ_STONE := Color("#b9b0a0")
const MZ_PALE := Color("#d6cdbb")
const MZ_WATER := Color("#497f7d")
const MZ_BRONZE := Color("#497767")


func _find_mariensztat() -> void:
	var zones := [_circle(MARIENSZTAT_FOUNTAIN, 4.6, 24), _circle(MZ_STATUE, 0.82, 8)]
	for i in MZ_EDGE.size() - 1:
		zones.append(_mz_strip(MZ_EDGE[i], MZ_EDGE[i + 1], 0.55))
	_add_site("mariensztat", zones)


func _build_mariensztat(_site: Dictionary) -> void:
	_mode = M_STONE
	_mz_fountain()
	_mz_przekupka()
	_mz_balustrade()


## A series of (height, radius) pairs, also used in reverse down the inside of a bowl.
func _mz_profile(p: Vector2, y: float, profile: Array, n: int, col: Color, cap := false) -> void:
	var ring := _circle(p, profile[0].y, n)
	for i in range(1, profile.size()):
		var next := _circle(p, profile[i].y, n)
		var a: Vector2 = profile[i - 1]
		var b: Vector2 = profile[i]
		if a.x == b.x:
			_mz_course(ring, next, y + a.x, col)
		elif b.x < a.x:
			# Inward-facing sides of the hollow rims.
			for k in n:
				var j := (k + 1) % n
				var normal := (p - (next[k] + next[j]) * 0.5).normalized()
				_quad(Vector3(ring[k].x, y + a.x, ring[k].y), Vector3(ring[j].x, y + a.x, ring[j].y),
						Vector3(next[j].x, y + b.x, next[j].y), Vector3(next[k].x, y + b.x, next[k].y),
						Vector3(normal.x, 0, normal.y), col)
		else:
			_frustum(ring, y + a.x, next, y + b.x, col)
		ring = next
	if cap:
		_cap(ring, y + profile[-1].x, col)


func _mz_course(outer: PackedVector2Array, inner: PackedVector2Array, y: float, col: Color) -> void:
	for i in outer.size():
		var j := (i + 1) % outer.size()
		_quad(Vector3(outer[i].x, y, outer[i].y), Vector3(outer[j].x, y, outer[j].y),
				Vector3(inner[j].x, y, inner[j].y), Vector3(inner[i].x, y, inner[i].y), Vector3.UP, col)


func _mz_fountain() -> void:
	var c := MARIENSZTAT_FOUNTAIN
	var foot := _circle(c, 4.6, 32)
	_g = map.terrain_height(c.x, c.y)
	var base := minf(_ground_under(foot) - _g - 0.12, -0.18)
	_mz_profile(c, _g, [Vector2(base, 4.6), Vector2(0.15, 4.6), Vector2(0.15, 4.25),
			Vector2(0.31, 4.25), Vector2(0.31, 3.88)], 32, MZ_PALE)
	_mz_profile(c, _g, [Vector2(0.31, 3.88), Vector2(0.96, 3.88), Vector2(1.11, 3.94),
			Vector2(1.11, 3.42), Vector2(0.56, 3.42)], 32, MZ_STONE)
	_cap(_circle(c, 3.27, 32), _g + 0.65, MZ_WATER)
	_mz_course(_circle(c, 3.43, 32), _circle(c, 3.27, 32), _g + 0.65, Color("#62938c"))

	_mz_profile(c, _g, [Vector2(0.56, 0.78), Vector2(0.75, 0.72), Vector2(1.26, 0.46),
			Vector2(1.34, 0.58), Vector2(1.46, 0.97), Vector2(1.63, 1.35),
			Vector2(1.73, 1.37), Vector2(1.73, 1.14), Vector2(1.49, 1.10)], 20, MZ_PALE)
	_cap(_circle(c, 1.16, 20), _g + 1.57, MZ_WATER.lightened(0.08))
	_mz_profile(c, _g, [Vector2(1.52, 0.47), Vector2(1.77, 0.39)], 10, MZ_STONE, true)
	_mz_boy(c + Vector2(-0.19, -0.08), _g + 1.76, 0.92, -1.0)
	_mz_boy(c + Vector2(0.20, 0.10), _g + 1.76, 0.75, 1.0)
	_collide_span(_circle(c, 3.91, 24), _g - 1.0, _g + 1.11)


func _mz_boy(p: Vector2, y: float, h: float, side: float) -> void:
	_o = p
	_a = Vector2(1, 0)
	_b = Vector2(0, 1)
	for k: float in [-1.0, 1.0]:
		_lbox(k * 0.075, k * 0.035, 0.046, 0.071, y, y + h * 0.46, MZ_BRONZE, M_STONE)
	_mz_profile(p, y, [Vector2(h * 0.40, 0.125), Vector2(h * 0.70, 0.142),
			Vector2(h * 0.77, 0.074)], 7, MZ_BRONZE)
	_mz_profile(p + Vector2(side * 0.029, -0.025), y,
			[Vector2(h * 0.74, 0.068), Vector2(h * 0.83, 0.102), Vector2(h * 0.96, 0.088),
			Vector2(h, 0.048)], 7, MZ_BRONZE.lightened(0.12), true)
	_lbox(side * 0.152, -0.065, 0.042, 0.051, y + h * 0.45, y + h * 0.71, MZ_BRONZE, M_STONE)
	_lbox(-side * 0.123, -0.105, 0.039, 0.055, y + h * 0.60, y + h * 0.84, MZ_BRONZE, M_STONE)


func _mz_przekupka() -> void:
	_o = MZ_STATUE
	_a = Vector2(0, 1)
	_b = Vector2(1, 0)
	_g = map.terrain_height(_o.x, _o.y)
	var stone := Color("#c3c2be")
	_lbox(0, 0, 0.57, 0.60, _g - 0.22, _g + 0.94, stone.darkened(0.11), M_STONE)
	_lbox(0, 0, 0.59, 0.62, _g + 0.94, _g + 1.0, stone, M_STONE)
	var y := _g + 1.0
	# A long skirt and apron, tapering up to the waist, with one foot forward.
	_mz_profile(_o, y, [Vector2(0.06, 0.33), Vector2(0.5, 0.28), Vector2(0.98, 0.20)], 9, stone)
	_lbox(-0.11, 0.19, 0.09, 0.19, y, y + 0.13, stone.darkened(0.12), M_STONE)
	_mz_profile(_o, y, [Vector2(0.97, 0.20), Vector2(1.35, 0.27), Vector2(1.53, 0.14)], 8, stone)
	_mz_profile(_o + Vector2(0.015, 0.02), y, [Vector2(1.49, 0.16), Vector2(1.72, 0.18),
			Vector2(1.86, 0.13), Vector2(1.90, 0.063)], 8, stone.darkened(0.06), true)
	_lbox(0.015, 0.149, 0.109, 0.057, y + 1.58, y + 1.80, stone.lightened(0.08), M_STONE)
	_lbox(0.012, 0.216, 0.038, 0.034, y + 1.66, y + 1.73, stone, M_STONE)
	_lbox(-0.21, 0.045, 0.083, 0.10, y + 0.92, y + 1.38, stone, M_STONE)
	_lbox(0.24, 0.08, 0.08, 0.11, y + 1.07, y + 1.39, stone, M_STONE)
	# Hen held to her side: breast and folded wing, lifted head, beak facing east.
	_mz_profile(_w(0.27, 0.17), y, [Vector2(1.04, 0.10), Vector2(1.16, 0.17),
			Vector2(1.29, 0.11)], 7, stone.darkened(0.14), true)
	_lbox(0.29, 0.31, 0.056, 0.066, y + 1.24, y + 1.40, stone.lightened(0.02), M_STONE)
	_lbox(0.29, 0.40, 0.026, 0.051, y + 1.31, y + 1.35, stone.darkened(0.12), M_STONE)
	_collide_span(_rect(0, 0, 0.59, 0.62), _g - 0.4, _g + 2.9)


func _mz_strip(a: Vector2, b: Vector2, half: float) -> PackedVector2Array:
	var n := a.direction_to(b).orthogonal() * half
	return PackedVector2Array([a + n, b + n, b - n, a - n])


func _mz_balustrade() -> void:
	var posts := PackedVector2Array([MZ_EDGE[0]])
	for i in MZ_EDGE.size() - 1:
		var n := ceili(MZ_EDGE[i].distance_to(MZ_EDGE[i + 1]) / 2.7)
		for j in range(1, n + 1):
			posts.append(MZ_EDGE[i].lerp(MZ_EDGE[i + 1], float(j) / n))
	for i in posts.size():
		_o = posts[i]
		_g = map.terrain_height(_o.x, _o.y)
		_a = Vector2(1, 0)
		_b = Vector2(0, 1)
		_lbox(0, 0, 0.28, 0.28, _g - 0.23, _g + 0.44, MZ_STONE, M_STONE)
		_lbox(0, 0, 0.21, 0.21, _g + 0.44, _g + 1.29, MZ_STONE.lightened(0.06), M_STONE)
		_lbox(0, 0, 0.27, 0.27, _g + 1.29, _g + 1.43, MZ_STONE, M_STONE)
		if i % 3 == 0:
			_mz_urn(_o, _g + 1.43)
		if i + 1 < posts.size():
			var b := posts[i + 1]
			_mz_span(_o, b, _g, map.terrain_height(b.x, b.y))


func _mz_span(a: Vector2, b: Vector2, ya: float, yb: float) -> void:
	var direction := a.direction_to(b)
	var half := direction.orthogonal()
	var foot_a := a + direction * 0.265
	var foot_b := b - direction * 0.265
	var wall := [Vector2(-0.25, -0.22), Vector2(-0.25, 0.30), Vector2(-0.20, 0.34),
			Vector2(0.20, 0.34), Vector2(0.25, 0.30), Vector2(0.25, -0.22)]
	var rail := [Vector2(-0.14, 1.20), Vector2(-0.14, 1.25), Vector2(-0.22, 1.30),
			Vector2(-0.22, 1.36), Vector2(-0.17, 1.39), Vector2(0.17, 1.39),
			Vector2(0.22, 1.36), Vector2(0.22, 1.30), Vector2(0.14, 1.25), Vector2(0.14, 1.20)]
	for section: Array in [wall, rail]:
		var start := foot_a if section == wall else a + direction * 0.198
		var end := foot_b if section == wall else b - direction * 0.198
		var y0 := lerpf(ya, yb, a.distance_to(start) / a.distance_to(b))
		var y1 := lerpf(yb, ya, b.distance_to(end) / a.distance_to(b))
		for k in section.size() - 1:
			var u: Vector2 = section[k]
			var v: Vector2 = section[k + 1]
			var a0 := _mz_edge_point(start + half * u.x, y0 + u.y)
			var b0 := _mz_edge_point(end + half * u.x, y1 + u.y)
			var b1 := _mz_edge_point(end + half * v.x, y1 + v.y)
			var a1 := _mz_edge_point(start + half * v.x, y0 + v.y)
			var normal := (b0 - a0).cross(a1 - a0).normalized()
			_quad(a0, b0, b1, a1, normal, MZ_STONE)
	for k in 4:
		var t := (k + 1.0) / 5.0
		var p := a.lerp(b, t)
		var y := lerpf(ya, yb, t)
		_mz_profile(p, y, [Vector2(0.335, 0.104), Vector2(0.68, 0.146), Vector2(0.99, 0.069),
				Vector2(1.21, 0.112)], 5, MZ_STONE.lightened(0.035))
	_collide_span(_mz_strip(a, b, 0.215), minf(ya, yb) - 0.35, maxf(ya, yb) + 1.39)


func _mz_edge_point(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)


func _mz_urn(p: Vector2, y: float) -> void:
	_mz_profile(p, y, [Vector2(0.0, 0.23), Vector2(0.10, 0.25), Vector2(0.26, 0.19),
			Vector2(0.40, 0.37), Vector2(0.62, 0.48)], 8, MZ_PALE, true)
	for i in 3:
		var q := p + Vector2.from_angle(TAU * i / 3.0) * 0.13
		_mz_profile(q, y, [Vector2(0.60, 0.25), Vector2(1.12 + i * 0.08, 0.05)], 5, Color("#395744").lightened(i * 0.055), true)
