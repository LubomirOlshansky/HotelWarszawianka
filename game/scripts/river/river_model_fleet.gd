extends "res://scripts/river/river_model_parts.gd"
const Parts := preload("res://scripts/river/river_model_parts.gd")
const SIDES := [-1.0, 1.0]
const RUST := Color("#99442b")
const CANARY := Color("#ffcb32")
const SKIN := Color("#cf895e")
const TEAL_CLOTH := Color("#628e86")
const ORANGE := Color("#ff651e")


func _deck(length: float, width: float, height: float, paint: Color, top: Color, prow := false) -> void:
	# Chine, boot stripe, side, rubbing strake. Finer bows on the tram.
	var w := width * 0.5
	var l := length * 0.5
	var profile := [Vector2(-w + 0.47, -l), Vector2(w - 0.47, -l), Vector2(w, -l + 0.64),
		Vector2(w, l - (3.72 if prow else 0.64)), Vector2(w * 0.68, l - 1.28 if prow else l),
		Vector2(0.09 if prow else w * 0.35, l)]
	for i in range(5, 1, -1):
		var v: Vector2 = profile[i]
		profile.append(Vector2(-v.x, v.y))
	var prev: Array[Vector3] = []
	for k in 5:
		var row: Array[Vector3] = []
		var y: float = [-0.48, 0.12, height - 0.18, height - 0.047, height][k]
		for v: Vector2 in profile:
			var p := Vector3(v.x, y, v.y)
			if k == 0:
				p *= Vector3(0.81, 1, 0.927)
			row.append(p)
		for i in row.size():
			if k > 0:
				q(prev[i - 1], prev[i], row[i], row[i - 1], [INK, RUST, paint, INK, top][k], Y.cross(row[i] - row[i - 1]))
			if k == 4:
				t(Y * height, row[i], row[i - 1], top, Y)
		prev = row


func _fenders(width: float, y: float, spacing: float, count: int) -> void:
	for s: float in SIDES:
		for i in count:
			var p := Vector3(s * (width * 0.5 + 0.068), y - 0.391, (i - (count - 1) * 0.5) * spacing)
			ring(p, X * s, 0.447, 0.236, INK, 10, 0.116)
			beam(p + Y * 0.31, p - X * s * 0.36 + Y * 0.56, 0.057, ROPE)


func _rail(p: Vector3, end: Vector3, h: float, ink: Color) -> void:
	var count := ceili(p.distance_to(end) / 2.1)
	for i in count + 1:
		var base := p.lerp(end, float(i) / count)
		beam(base, base + Y * h, 0.071, ink)
	for f: float in [0.5, 1]:
		beam(p + Y * h * f, end + Y * h * f, 0.063, ink)


func tram() -> Node3D:
	_deck(26, 5, 1.14, WHITE, Color("#d0c8b2"), true)
	_fenders(4.94, 1.13, 4.0, 5)
	# Round-cornered saloon, continuous yellow belt and cream mullions.
	stack(Vector3(0, 0, -0.92), [[1.12, 2.16, 9.5, 0], [1.73, 2.16, 9.5, 0], [1.92, 2.16, 9.5, 0],
		[3.22, 2.16, 9.5, 0], [3.43, 2.16, 9.5, 0]], [WHITE, CANARY, GLASS, WHITE])
	b(Vector3(0, 3.48, -0.95), Vector3(4.66, 0.17, 19.59), CANARY)
	b(Vector3(0, 3.586, -0.95), Vector3(4.47, 0.081, 19.37), WHITE)
	for s: float in SIDES:
		for i in 12:
			var p := Vector3(s * 2.177, 2.57, -6.66 + 1.034 * i)
			b(p, Vector3(0.063, 1.34, 0.091), WHITE)
			if i % 3 == 0:
				panel(p + Z * 0.49 + X * s * 0.003, Z * 0.429, Y * 0.59, Color("#557888"), X * s)
		for e: float in SIDES:
			var z := -0.92 + e * 9.5
			for i in range(0 if s < 0 else 1, 3):
				b(Vector3(s * i * 0.565, 2.576, z), Vector3(0.085, 1.39, 0.08), WHITE)
			beam(Vector3(s * 1.3, 2.56, z), Vector3(s * 2.16, 2.56, z - 3.66 * e), 0.086, WHITE)
		_rail(Vector3(s * 2.16, 3.62, -10.42), Vector3(s * 2.16, 3.62, 8.27), 0.98, WHITE)
		_rail(Vector3(s * 2.41, 1.14, -12.27), Vector3(s * 2.41, 1.14, 9.24), 0.89, WHITE)
		_rail(Vector3(s * 2.41, 1.14, 9.24), Vector3(s * 0.09, 1.14, 12.91), 0.89, WHITE)
		for i in 8:
			var p := Vector3(s * 1.214, 4, -8.73 + 1.55 * i)
			b(p, Vector3(1.396, 0.11, 0.46), SEA)
			b(p - Y * 0.199, Vector3(0.81, 0.36, 0.257), STEEL)
			b(p + Y * 0.231 - Z * 0.206, Vector3(1.403, 0.41, 0.088), CANARY, Basis(X, -0.15))
		ring(Vector3(s * 2.235, 4.19, -4.1), X * s, 0.411, 0.245, RED, 12, 0.078, true)
	for z: float in [-10.42, 8.27]:
		_rail(Vector3(-2.16, 3.62, z), Vector3(2.16, 3.62, z), 0.98, WHITE)
	stack(Z * 6.12, [[3.61, 1.56, 1.46, 0], [4.54, 1.56, 1.46, 0], [5.47, 1.67, 1.59, 0], [5.65, 1.82, 1.65, 0]], [WHITE, GLASS, CANARY])
	for s: float in SIDES:
		beam(Vector3(s, 4.54, 7.58), Vector3(s, 5.53, 7.73), 0.093, WHITE)
		beam(Vector3(s * 1.56, 4.54, 6.12), Vector3(s * 1.67, 5.53, 6.12), 0.093, WHITE)
	beam(Vector3(0, 5.62, 6.26), Vector3(0, 7.01, 6.26), 0.079, WHITE)
	b(Vector3(0, 6.54, 6.26), Vector3(1.44, 0.094, 0.187), STEEL)
	b(Vector3(0, 4.29, -10.55), Vector3(1.66, 0.75, 0.12), SEA)
	lettering("T", Vector3(0, 4.29, -10.621), -X, Y, 0.083, WHITE)
	return node("water_tram")


func dredge() -> Node3D:
	_deck(28, 7.6, 1.48, Color("#475555"), STEEL)
	_fenders(7.6, 1.45, 5.04, 5)
	# Hopper, three unequal peaks and a rusted suction ladder on a cable bridle.
	b(Vector3(0, 1.82, -0.47), Vector3(5.22, 0.86, 9.47), RUST)
	for i in 3:
		var p := Vector3(sin(i * 4.5) * 0.6, 2.22, i * 2.43 - 2.87)
		pipe(p, p + Y * (1.49 + sin(i * 3.94) * 0.67) + X * 0.45, 2.14, ROPE, 7, 0.42)
	for s: float in SIDES:
		_rail(Vector3(s * 3.54, 1.49, -12.86), Vector3(s * 3.54, 1.49, 12.89), 0.97, GOLD)
		for i in 8:
			b(Vector3(s * 2.63, 1.88, 1.27 * i - 4.91), Vector3(0.13, 0.88, 0.17), WOOD)
		var peak := Vector3(s * 0.6, 8.673, 6.72)
		beam(Vector3(s * 2.96, 1.5, 4.6), peak, 0.283, GOLD)
		beam(Vector3(s * 2.96, 1.5, 8.6), peak, 0.225, GOLD)
		rope(peak, Vector3(s * 0.83, 5.287, 13.54), 0.16, 0.063, INK)
		beam(Vector3(s * 0.82, 2.02, 6.12), Vector3(s * 0.82, 5.285, 13.65), 0.187, RUST)
	beam(Vector3(-0.78, 8.67, 6.72), Vector3(0.78, 8.67, 6.72), 0.26, STEEL)
	for i in 12:
		var p := Vector3(0, 2.02 + i * 0.29, 6.12 + i * 0.669)
		beam(p - X * 0.84, p + X * 0.84, 0.14, STEEL)
	pipe(Vector3(0, 1.97, 4.18), Vector3(0, 4.76, 13.63), 0.47, INK, 10)
	pipe(Vector3(0, 4.73, 13.51), Vector3(0, -0.61, 13.51), 0.42, RUST)
	# Faded deckhouse, uneven panes, soot cap and a washing line to the exhaust.
	var cream := Color("#dbd3ae")
	b(Vector3(0, 3.02, -8.51), Vector3(5.18, 3.07, 5.36), cream)
	b(Vector3(0, 4.6, -8.51), Vector3(5.62, 0.238, 5.88), SEA)
	for s: float in SIDES:
		for i in 4:
			var pane := Vector3(2.612 * s, 3.43, -10.31 + i * 1.184)
			b(pane, Vector3(0.11, 1.209, 0.986), STEEL)
			b(pane + X * s * 0.04, Vector3(0.099, 1.053, 0.85), GLASS if i != 2 else INK)
			b(pane - Y * 0.71, Vector3(0.088, 0.25 + 0.12 * i, 0.126), RUST)
		for i in 2:
			b(Vector3(s * (0.57 + 1.12 * i), 3.44, -11.211), Vector3(0.96, 1.04, 0.1), GLASS)
		beam(Vector3(3.08, 1.48, -8.3 + s * 0.35), Vector3(3.08, 5.23, -8.3 + s * 0.35), 0.068, GOLD)
	for i in 11:
		beam(Vector3(3.08, 1.71 + i * 0.331, -8.65), Vector3(3.08, 1.71 + i * 0.331, -7.95), 0.064, METAL)
	var funnel := Vector3(-1.91, 4.62, -9.83)
	pipe(funnel, funnel + Y * 2.51, 0.405, RUST)
	pipe(funnel + Y * 2.51, funnel + Y * 2.93, 0.45, INK)
	beam(Vector3(2.17, 4.74, -9.83), Vector3(2.17, 6.66, -9.83), 0.076, STEEL)
	rope(funnel + Y * 2, Vector3(2.17, 6.66, -9.83), 0.185, 0.029, INK)
	for i in 4:
		var p := Vector3(-1.04 + i * 0.88, 6.453 + 0.031 * (i - 1.5) * (i - 1.5), -9.83)
		var col: Color = [WHITE, TEAL_CLOTH, WHITE, RED][i]
		b(p - Y * 0.357, Vector3(0.496, 0.725, 0.064), col, Basis(X, -0.09))
		if i != 2:
			b(p - Y * 0.137, Vector3(0.79, 0.253, 0.091), col)
		else:
			for s: float in SIDES:
				beam(p - Y * 0.61 + X * s * 0.12, p - Y * 1.07 + X * s * 0.16, 0.164, col)
	return node("dredger")


func platform() -> Node3D:
	_deck(18, 4.63, 0.85, RED, STEEL)
	_fenders(4.63, 0.85, 3.65, 5)
	for s: float in SIDES:
		for i in 5:
			var p := Vector3(s * 1.653, 0.85, i * 3.79 - 7.58)
			b(p + Y * 0.054, Vector3(0.67, 0.108, 0.67), INK)
			pipe(p + Y * 0.096, p + Y * 0.482, 0.291, ORANGE, 8, 0.181)
			pipe(p + Y * 0.482, p + Y * 0.71, 0.181, WHITE, 8, 0.115)
			pipe(p + Y * 0.71, p + Y * 0.979, 0.115, ORANGE, 8, 0.038)
		for i in 12:
			panel(Vector3(s * 2.042, 0.859, i * 1.401 - 7.73), X * 0.159, Z * 0.32, CANARY, Y)
	return node("pontoon")


func _judge(at: Vector3, side: float) -> void:
	b(at + Y * 0.253, Vector3(0.426, 0.504, 0.428), WOOD)
	beam(at + Y * 0.49, at + Vector3(side * 0.07, 1.119, -0.151), 0.477, WHITE, 0.29)
	b(at + Vector3(side * 0.114, 1.235, -0.219), Vector3(0.267, 0.28, 0.235), SKIN, Basis(Z, -side * 0.18))
	b(at + Vector3(side * 0.124, 1.391, -0.23), Vector3(0.289, 0.109, 0.27), STEEL)
	for s: float in SIDES:
		beam(at + X * s * 0.12 + Y * 0.554, at + Vector3(s * 0.133, 0.466, -0.354), 0.161, INK)
		beam(at + Vector3(s * 0.133, 0.466, -0.354), at + Vector3(s * 0.133, 0.071, -0.38), 0.148, INK)
		var elbow := at + Vector3(s * 0.23, 0.839, -0.486)
		beam(at + Vector3(s * 0.226, 1.021, -0.129), elbow, 0.135, WHITE)
		beam(elbow, at + Vector3(s * 0.133, 1.19 if side == s else 0.82, -0.372 if side == s else -0.66), 0.101, SKIN)


func officials() -> Node3D:
	_deck(8, 6, 0.82, SEA, WOOD)
	_fenders(6, 0.811, 2.89, 3)
	# Garden shed, pitched felt roof, sash counter, two timekeepers.
	var p := Vector3(-0.74, 0.827, 0.46)
	b(p + Y * 0.429, Vector3(3.24, 0.86, 2.88), TEAL_CLOTH)
	b(p + Vector3(0, 1.58, 0.55), Vector3(3.22, 1.45, 1.751), SEA)
	for s: float in SIDES:
		b(p + Vector3(s * 1.567, 1.564, 0), Vector3(0.128, 1.443, 2.882), WHITE)
		b(p + Vector3(s * 0.87, 2.552, 0), Vector3(1.916, 0.165, 3.54), INK, Basis(Z, -s * 0.329))
		_judge(p + Vector3(s * 0.71, 0.88, -0.76), s)
		b(p + Vector3(s * 0.71, 1.314, -1.282), Vector3(0.81, 0.853, 0.072), SEA)
		for i in 7:
			b(p + Vector3(s * 1.634, 0.146 + i * 0.305, 0), Vector3(0.045, 0.275, 2.863), TEAL_CLOTH)
		t(p + Vector3(0, 2.81, s * 1.44), p + Vector3(-1.65, 2.223, s * 1.44), p + Vector3(1.65, 2.223, s * 1.44), WHITE, Z * s)
	b(p + Vector3(0, 1.654, -1.41), Vector3(3.46, 0.116, 0.507), WOOD)
	for s: float in SIDES:
		b(p + Vector3(s * 0.71, 1.72, -1.44), Vector3(0.56, 0.021, 0.36), WHITE, Basis(Y, s * 0.112))
		beam(Vector3(2.67 * s, 0.82, -1.886), Vector3(2.67 * s, 4.633, -1.886), 0.075, METAL)
	b(Vector3(0, 4.069, -1.901), Vector3(5.403, 0.98, 0.084), RED)
	lettering("PUCHAR WISŁY", Vector3(0, 4.075, -1.959), -X, Y, 0.078, WHITE)
	var horn := Vector3(-2.275, 2.76, -1.258)
	pipe(horn + Z * 0.251, horn - Z * 0.38, 0.101, WHITE, 10, 0.257)
	disk(horn - Z * 0.384, -Z, 0.208, INK, 10)
	beam(horn - Y * 0.27, horn, 0.064, INK)
	# Starter and flag pivot at his upstage hand.
	var foot := Vector3(1.745, 0.821, -2.367)
	for s: float in SIDES:
		beam(foot + X * s * 0.198, foot + Y * 0.894 + X * s * 0.123, 0.183, INK)
		b(foot + Vector3(s * 0.191, 0.064, -0.044), Vector3(0.194, 0.124, 0.317), INK)
		b(foot + Vector3(s * 0.176, 1.167, -0.157), Vector3(0.185, 0.564, 0.138), ORANGE)
	b(foot + Y * 1.176, Vector3(0.48, 0.645, 0.321), WHITE)
	b(foot + Y * 1.622, Vector3(0.281, 0.292, 0.261), SKIN)
	b(foot + Y * 1.766, Vector3(0.296, 0.102, 0.282), INK)
	b(foot + Vector3(0, 1.282, -0.179), Vector3(0.081, 0.442, 0.044), INK)
	b(foot + Y * 1.016, Vector3(0.568, 0.074, 0.469), STEEL)
	var hand := foot + Vector3(0.523, 1.809, -0.398)
	beam(foot + Vector3(0.266, 1.392, 0), hand, 0.159, WHITE)
	beam(foot + Vector3(-0.266, 1.392, 0), foot + Vector3(-0.359, 0.922, -0.123), 0.164, WHITE)
	b(hand, Vector3.ONE * 0.151, SKIN)
	var result := node("start_pontoon")
	var flag := Parts.new()
	flag.beam(-Y * 0.21, Y * 1.321, 0.045, WOOD)
	for col in 6:
		var a := Vector3(0.2 * col, 0.54 - 0.012 * col, sin(col * 1.5) * 0.082)
		var end := Vector3(0.2 * (col + 1), 0.54 - 0.012 * (col + 1), sin((col + 1) * 1.5) * 0.082)
		for row in 4:
			var dye := Color.WHITE if (row + col) % 2 else Color.BLACK
			for face: float in SIDES:
				flag.panel((a + end) * 0.5 + Y * (row + 0.5) * 0.19, (end - a) * 0.5, Y * 0.095, dye, Z * face)
	var cloth := flag.node("flag", hand)
	cloth.rotation.z = -0.41
	result.add_child(cloth)
	return result
