extends "res://scripts/river/river_model_parts.gd"
## One fixed surface each, including passengers, oars and rigging.
const SKIN := Color("#edac79")
const TAN := Color("#b7724e")
const HAIR := Color("#473237")
const MINT := Color("#39d9bb")
const PINK := Color("#ff5487")
const NAVY := Color("#173873")
const SIDES := [-1.0, 1.0]


func build(i: int) -> Mesh:
	match i:
		0: _kayak()
		1: _yoga()
		2: _swan()
		3: _family()
		4: _punt()
		5: _rings()
		6: _sail()
		7: _patrol()
	return finish()


# A flat sole and a flared chine. Pinch the transom for the double-ended boats.
func _hull(length: float, width: float, height: float, stern: float, paint: Color, deck: Color) -> void:
	var last: Array[Vector3] = []
	for section: Vector3 in [Vector3(-0.5, stern, 0.08), Vector3(-0.27, 0.97, 0),
			Vector3(0.14, 1, 0), Vector3(0.36, 0.68, 0.04), Vector3(0.5, 0.066, 0.18)]:
		var p := Z * length * section.x
		var half := X * width * section.y * 0.5
		var top := Y * height * (1.0 + section.z)
		var edge: Array[Vector3] = [p - half * 0.67 - Y * 0.17, p - half + top, p + half + top, p + half * 0.67 - Y * 0.17]
		if not last.is_empty():
			for j in 4:
				q(last[j - 1], last[j], edge[j], edge[j - 1], deck if j == 2 else paint, [-Y, -X, Y, X][j])
		if absf(section.x) == 0.5:
			q(edge[0], edge[1], edge[2], edge[3], paint, Z * section.x)
		last = edge


func _body(hip: Vector3, shirt: Color, skin: Color, lean := Vector3.ZERO) -> Vector3:
	var neck := hip + Y * 0.59 + lean
	beam(hip, neck, 0.429, shirt, 0.287)
	b(neck + Y * 0.134, Vector3(0.252, 0.286, 0.253), skin)
	b(neck + Y * 0.263 - Z * 0.029, Vector3(0.285, 0.126, 0.294), HAIR)
	return neck


func _sit(hip: Vector3, shirt: Color, skin: Color, wave := false) -> void:
	var neck := _body(hip, shirt, skin, -Z * 0.09)
	for s: float in SIDES:
		var knee := hip + Vector3(s * 0.15, 0.07, 0.397)
		beam(hip + X * 0.11 * s, knee, 0.17, NAVY)
		beam(neck + Vector3(s * 0.21, -0.09, 0), neck + Vector3(-0.42, 0.43, 0.15)
			if s < 0 and wave else knee + X * 0.08 * s, 0.114, skin)


func _kayak() -> void:
	_hull(5.27, 0.89, 0.21, 0.046, RED, GOLD)
	for s: float in SIDES:
		var hip := Vector3(0, 0.224, s * 0.85)
		b(hip, Vector3(0.56, 0.043, 1.18), INK)
		var neck := _body(hip, MINT if s > 0 else RED, TAN)
		var mid := hip + Vector3(0, 0.37, 0.39)
		var shaft := Vector3(0.84, s * 0.47, -0.18).normalized()
		beam(mid - shaft * 1.19, mid + shaft * 1.19, 0.048, INK)
		for side: float in SIDES:
			beam(neck + Vector3(side * 0.2, -0.14, 0), mid + shaft * 0.36 * side, 0.116, TAN)
			beam(mid + shaft * side, mid + shaft * side * 1.42, 0.213, WHITE, 0.06)
			beam(hip + X * side * 0.12, hip + Vector3(side * 0.128, 0.136, 0.45), 0.159, NAVY)


func _yoga() -> void:
	_hull(3.55, 0.92, 0.126, 0.65, MINT, WHITE)
	b(Y * 0.142, Vector3(0.69, 0.032, 1.81), PINK)
	# Tree pose, one foot against the other thigh, palms touching overhead.
	var hip := Vector3(0, 1.02, 0)
	var neck := _body(hip, GOLD, TAN)
	b(hip - Y * 0.282, Vector3(0.092, 0.211, 0.115), TAN)
	b(neck + Y * 0.217, Vector3(0.292, 0.054, 0.309), PINK)
	beam(hip - X * 0.1, Vector3(-0.09, 0.201, 0), 0.167, NAVY)
	b(Vector3(-0.09, 0.204, 0.07), Vector3(0.147, 0.093, 0.284), TAN)
	beam(hip + X * 0.08, hip + Vector3(0.48, -0.22, 0.03), 0.168, NAVY)
	beam(hip + Vector3(0.48, -0.22, 0.03), hip - Y * 0.34, 0.127, NAVY)
	for s: float in SIDES:
		var elbow := neck + Vector3(s * 0.39, 0.28, 0)
		beam(neck + Vector3(s * 0.19, -0.098, 0), elbow, 0.126, TAN)
		beam(elbow, neck + Y * 0.697, 0.107, TAN)
	b(neck + Vector3(0, 0.35, -0.123), Vector3.ONE * 0.175, HAIR)
	beam(Vector3(0.33, 0.19, -1.22), Vector3(0.33, 0.19, 1.09), 0.044, INK)
	b(Vector3(0.33, 0.19, 1.06), Vector3(0.184, 0.044, 0.431), SEA)
	for z: float in [-0.78, 0.78]:
		b(Vector3(0.33, 0.207, z), Vector3(0.129, 0.034, 0.053), MINT)


func _swan() -> void:
	_hull(3.69, 1.87, 0.32, 0.57, WHITE, SEA)
	b(Vector3(0, 0.49, -0.43), Vector3(1.48, 0.35, 0.54), WHITE)
	for s: float in SIDES:
		for leg: float in SIDES:
			var knee := Vector3(s * 0.383 + leg * 0.15, 0.733, -0.033)
			beam(knee, knee + Vector3(0, -0.348, 0.32), 0.141, SKIN)
		_sit(Vector3(s * 0.383, 0.663, -0.43), RED if s > 0 else MINT, SKIN, s < 0)
		for j in 3:
			beam(Vector3(s * 0.786, 0.379, 0.59 - 0.28 * j), Vector3(s * 0.87, 0.67 + j * 0.168, -1.48), 0.228, WHITE)
	var last := Vector3(0, 0.26, 1)
	for p: Vector3 in [Vector3(0, 0.89, 1.43), Vector3(0, 1.42, 1.09), Vector3(0, 1.983, 1.24)]:
		pipe(last, p, 0.279, WHITE, 6, 0.203)
		last = p
	b(last, Vector3(0.487, 0.436, 0.656), WHITE)
	b(last + Z * 0.219, Vector3(0.512, 0.117, 0.129), INK)
	beam(last + Z * 0.311, last + Vector3(0, -0.114, 0.716), 0.283, RED, 0.148)


func _family() -> void:
	_hull(4.32, 1.98, 0.295, 0.74, SEA, ROPE)
	for s: float in SIDES:
		pipe(Vector3(s * 0.806, 0.254, -1.75), Vector3(s * 0.81, 0.29, 0.97), 0.259, MINT, 7)
		_sit(Vector3(s * 0.349, 0.352, -0.66), RED if s > 0 else WHITE, TAN)
	xform = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.69), Vector3(-0.36, 0.34, 0.54))
	_sit(Vector3.ZERO, GOLD, SKIN, true)
	xform = Transform3D.IDENTITY
	b(Vector3(0.32, 0.533, 0.83), Vector3(0.58, 0.45, 0.658), NAVY)
	b(Vector3(0.32, 0.792, 0.83), Vector3(0.61, 0.107, 0.688), WHITE)
	var crown := Vector3(0, 2.227, -0.92)
	beam(crown - Y * 1.94, crown, 0.066, WHITE)
	for i in 10:
		var a := crown + radial(axes(Y), i, 10) * 1.29 - Y * 0.48
		var end := crown + radial(axes(Y), i + 1, 10) * 1.29 - Y * 0.48
		for s: float in SIDES:
			t(a, end, crown, GOLD if i % 2 else PINK, Y * s)


func _punt() -> void:
	_hull(6.47, 1.42, 0.222, 0.41, Color("#704023"), WOOD)
	for s: float in SIDES:
		beam(Vector3(0.67 * s, 0.29, -1.76), Vector3(0.7 * s, 0.29, 0.95), 0.124, ROPE)
		beam(Vector3(0.7 * s, 0.29, 0.95), Vector3(0.03 * s, 0.43, 3.23), 0.122, ROPE)
		beam(Vector3(s * 0.19, 0.22, -1.07), Vector3(s * 0.098, 1.046, -1.07), 0.164, INK)
	var neck := _body(Vector3(0, 1.046, -1.07), WHITE, SKIN)
	pipe(neck + Y * 0.25, neck + Y * 0.31, 0.296, ROPE)
	pipe(neck + Y * 0.31, neck + Y * 0.44, 0.187, WOOD)
	beam(neck + X * 0.2, Vector3(0.69, 1.41, -1.12), 0.129, SKIN)
	beam(Vector3(0.91, -0.26, -2.38), Vector3(0.57, 2.51, -0.29), 0.073, WOOD)
	beam(neck - X * 0.2, Vector3(-0.426, 1.26, -0.55), 0.129, SKIN)
	b(Vector3(0, 0.48, 0.563), Vector3(1.13, 0.519, 0.71), RED)
	for s: float in SIDES:
		beam(Vector3(s * 0.53, 0.707, 0.56), Vector3(s * 0.53, 1.67, 0.56), 0.056, WOOD)
	beam(Vector3(-0.58, 1.64, 0.56), Vector3(0.58, 1.64, 0.56), 0.046, WOOD)
	for i in 3:
		var p := Vector3(0.341 * (i - 1), 1.38 - 0.139 * (i % 2), 0.56)
		beam(p + Y * 0.128, Vector3(p.x, 1.64, 0.56), 0.029, ROPE)
		ring(p, Z, 0.166, 0.074, GOLD, 8, 0.041)
	ring(Vector3(-0.426, 1.18, -0.55), Z, 0.16, 0.077, GOLD, 8, 0.048)


func _rings() -> void:
	for j in 3:
		var p := Vector3(0.758 if j == 1 else -0.52, 0.112, (j - 1) * 1.507)
		ring(p, Y, 0.749, 0.339, [PINK, GOLD, MINT][j], 9, 0.241)
		_sit(p + Y * 0.123, [WHITE, NAVY, RED][j], TAN if j else SKIN, j != 1)
		for s: float in SIDES:
			beam(p + Vector3(s * 0.15, 0.19, 0.397), p + Vector3(s * 0.21, 0.061, 0.84), 0.136, SKIN)
		if j != 1:
			beam(p + X * 0.47, Vector3(0.35, 0.32, (j - 1) * 0.436), 0.054, ROPE)
	beam(Vector3(-0.52, 0.28, -0.99), Vector3(-0.52, 0.28, 0.99), 0.068, ROPE)


func _sail() -> void:
	_hull(5.81, 1.872, 0.498, 0.631, NAVY, WHITE)
	_sit(Vector3(-0.51, 0.521, -1.29), RED, SKIN)
	var foot := Vector3(0, 0.48, 0.414)
	beam(foot, foot + Y * 5.74, 0.091, METAL)
	beam(foot + Y * 5.54, Vector3(0, 0.57, 2.86), 0.031, STEEL)
	for s: float in SIDES:
		beam(foot + Y * 4.97, Vector3(s * 0.913, 0.502, -0.25), 0.031, METAL)
		var top := foot + Y * (5.12 - s * 0.373)
		var tack := foot + Y * (0.87 - s * 0.281)
		if s > 0:
			beam(Vector3(0.37, 1.09, 2.79), Vector3(0.01, 0.581, 2.853), 0.037, ROPE)
		var clew := Vector3(0.37, 1.38 - s * 0.29, 2.79 * s)
		if s < 0:
			beam(tack, clew, 0.077, WOOD)
		# Loose foot and a crease spilling down from the head of each sail.
		var last := tack
		for j in range(1, 7):
			var p := tack.lerp(clew, j / 6.0) + Vector3(0.29 * sin(j * 1.0472), -0.31 * sin(PI * j / 6), 0)
			var a := last.lerp(top, 0.15)
			var e := p.lerp(top, 0.15)
			for face: float in SIDES:
				t(top, a, e, WHITE if j % 2 else Color("#efeadb"), X * face)
				q(a, last, p, e, RED if s < 0 else GOLD, X * face)
			last = p


func _patrol() -> void:
	_hull(6.52, 2.26, 0.63, 0.81, NAVY, WHITE)
	b(Vector3(0, 0.98, 0.38), Vector3(1.64, 0.71, 1.52), WHITE)
	b(Vector3(0, 1.637, 0.74), Vector3(1.589, 0.617, 0.736), GLASS, Basis(X, -0.132))
	b(Vector3(0, 1.976, 0.484), Vector3(1.86, 0.107, 1.41), WHITE)
	b(Vector3(0, 2.132, 0.533), Vector3(0.77, 0.194, 0.224), MINT)
	b(Vector3(0, 0.56, -3.14), Vector3(0.69, 0.758, 0.512), INK)
	for s: float in SIDES:
		# Three diagonal slashes and a mint diamond.
		var p := Vector3(s * 1.033, 0.368, 0)
		var up := Vector3(s * 0.054, 0.122, -0.086)
		for j in 3:
			panel(p + Z * (j * 0.23 - 0.67), Z * 0.073, up, WHITE, X * s)
		panel(p + Z * 0.36, up, up + Z * 0.193, MINT, X * s)
	xform = Transform3D(Basis(Y, 1.26), Vector3(0.612, 1.098, -1.223))
	b(-Y * 0.234, Vector3(0.457, 0.471, 0.51), STEEL)
	var neck := _body(Vector3.ZERO, NAVY, SKIN, Vector3(-0.097, -0.063, -0.133))
	b(neck + Vector3(0, 0.272, 0.056), Vector3(0.339, 0.144, 0.412), WHITE)
	b(neck + Vector3(0, 0.158, 0.123), Vector3(0.265, 0.048, 0.056), INK)
	for s: float in SIDES:
		var knee := Vector3(0.13 * s, -0.036, 0.446)
		beam(X * s * 0.108, knee, 0.159, INK)
		beam(knee, knee - Y * 0.417, 0.137, INK)
	var cone := neck + Vector3(0.107, -0.137, 0.311)
	beam(neck - X * 0.21, Vector3(-0.32, 0, 0.32), 0.121, SKIN)
	beam(neck + X * 0.21, Vector3(0.29, 0.127, 0.19), 0.129, NAVY)
	beam(Vector3(0.29, 0.127, 0.19), cone, 0.116, SKIN)
	pipe(cone - Y * 0.14, cone + Y * 0.124, 0.014, GOLD, 6, 0.104)
	pipe(cone + Y * 0.107, cone + Y * 0.25, 0.123, PINK, 7, 0.074)
