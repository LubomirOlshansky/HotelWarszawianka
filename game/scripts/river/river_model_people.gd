extends "res://scripts/river/river_model_parts.gd"
## The crowd faces local +Z (the river). On distant rows only the faces visible from
## the water are built. All three poses use the same positions, heights and clothes.
const COATS := ["#ce4836", "#3c7a89", "#dfaa41", "#f8ebd2", "#4d637d", "#388774", "#913c4e", "#eeeae1", "#345b70", "#ca7142"]
const HEADS := ["#e4aa80", "#bc7c56", "#efbc8d", "#ae6c49"]
const HAIR := ["#543828", "#2e2a2c", "#c08645", "#d4c6ac"]
const SIDES := [-1.0, 1.0]


func _half_box(p: Vector3, size: Vector3, ink: Color) -> void:
	var u := X * size.x * 0.5
	var v := Y * size.y * 0.5
	var w := Z * size.z * 0.5
	panel(p + w, u, v, ink, Z)
	panel(p + v, u, w, ink, Y)
	for s: float in SIDES:
		panel(p + u * s, w, v, ink, X * s)


## For tiers behind the front row, fold the long faces down the middle. There's
## depth looking along the steps from either end, even for the upraised arms.
func _fold(a: Vector3, end: Vector3, width: float, depth: float, col: Color, cap := false) -> void:
	var side := (end - a).cross(Z).normalized() * width * 0.5
	var back := Z * depth * 0.42
	var front := Z * depth * 0.58
	for s: float in SIDES:
		q(a + front, end + front, end + side * s - back, a + side * s - back, col, Z)
	if cap:
		t(end + front, end + side - back, end - side - back, col, Y)


func person(frame: Transform3D, id: int, action: String, beat: int, sitting := false, row := false) -> void:
	var phase := float((id + beat) % 2)
	var scale := 0.91 + 0.16 * absf(sin(id * 0.761))
	var shirt := Color(COATS[(id * 7) % COATS.size()])
	var skin := Color(HEADS[id % 4])
	var hair := Color(HAIR[(id / 3) % 4])
	var trousers := INK if id % 3 else STEEL
	var seat := sitting and not (row and beat == 2)
	var hip := 0.106 if seat else 0.846
	if action == "dance":
		hip += phase * 0.104
	var motion := X * phase * 0.11 if action in ["dance", "run"] else Vector3.ZERO
	xform = frame * Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * scale), motion + Y * hip * scale)
	var head := Vector3(0, 0.723, 0.042 + phase * 0.047)
	if action == "couple":
		head.x = (0.5 - id % 2) * 0.188
	var hands := [Vector3(-0.305, 0.02, 0.247), Vector3(0.305, 0.04, 0.257)]
	if row and beat == 2:
		action = "towel" if id % 4 == 0 else "wave"
	match action:
		"wave", "dance", "run":
			hands[0] = Vector3(-0.429, 0.81 + phase * 0.20, 0.19)
			if id % 2 or action == "dance":
				hands[1] = Vector3(0.384, 1.089 - phase * 0.19, 0.08)
		"phone":
			var phone := Vector3(0, 0.72 + phase * 0.077, 0.491)
			hands = [phone - X * 0.129, phone + X * 0.129]
			b(phone, Vector3(0.34, 0.199, 0.048), INK)
			panel(phone + Z * 0.026 + X * 0.105, X * 0.043, Y * 0.048, METAL, Z)
		"towel":
			var p := Vector3(0, 1.104, 0.144)
			hands = [p - X * 0.472, p + X * 0.472]
			panel(p, X * 0.53, Y * 0.164, WHITE, Z)
			panel(p - Y * 0.081 + Z * 0.013, X * 0.53, Y * 0.051, shirt, Z)
		"drink":
			var p := Vector3(-0.29, 0.43 + phase * 0.45, 0.316)
			hands[0] = p
			pipe(p, p + Y * 0.2, 0.065, GOLD, 5, 0.091)
			disk(p + Y * 0.205, Y, 0.091, WHITE, 5)
		"accordion":
			var span := 0.246 + phase * 0.122
			var p := Vector3(0, 0.293, 0.293)
			b(p, Vector3(span * 2, 0.38, 0.174), INK)
			for j in 7:
				panel(p + X * span * (j - 3) * 0.233 + Z * 0.092, X * 0.014, Y * 0.19, RED, Z)
			for s: float in SIDES:
				b(p + X * s * span, Vector3(0.166, 0.442, 0.213), RED)
			for j in 8:
				panel(p + X * span + Y * (j * 0.05 - 0.179) + Z * 0.112, X * 0.062, Y * 0.017, WHITE, Z)
			hands = [p - X * span, p + X * span]
		"net":
			var grip := Vector3(0.26, 0.287, 0.215)
			var end := grip + Vector3(0.41, -0.673 + phase * 0.49, 1.268)
			beam(grip, end, 0.048, WOOD)
			var c := end + Z * 0.33
			ring(c, Y, 0.36, 0.316, STEEL, 10)
			for j in 6:
				beam(c + radial(axes(Y), j, 6) * 0.339, c - Y * 0.474, 0.019, METAL)
			hands[1] = grip
		"dj":
			hands = [Vector3(-0.21, 0.165, 0.456), Vector3(0.184, 0.682, 0)]
			b(head, Vector3(0.351, 0.151, 0.169), INK)
	if row:
		_fold(Vector3.ZERO, Y * 0.588, 0.51, 0.277, shirt, true)
		_fold(head - Y * 0.15, head + Y * 0.088, 0.291, 0.221, skin)
		_fold(head + Y * 0.088, head + Y * 0.172, 0.302, 0.244, hair, true)
	else:
		_half_box(Y * 0.294, Vector3(0.454, 0.588, 0.299), shirt)
		_half_box(head, Vector3(0.251, 0.293, 0.237), skin)
		b(head + Y * 0.132 - Z * 0.029, Vector3(0.278, 0.11, 0.244), hair)
		if id % 4 == 0:
			b(head + Y * 0.153 + Z * 0.057, Vector3(0.31, 0.059, 0.324), RED if id % 8 else GOLD)
		if id % 5 == 0:
			panel(head + Y * 0.034 + Z * 0.127, X * 0.13, Y * 0.036, INK, Z)
	for s: float in SIDES:
		var arm := Vector3(0.215 * s, 0.479, 0)
		var hand: Vector3 = hands[0 if s < 0 else 1]
		var leg := X * s * 0.112
		var knee := leg + Vector3(0, -0.032, 0.383) if seat else leg - Y * 0.413
		var foot := knee - Y * 0.431 + Z * 0.051
		if action == "run":
			foot.x += s * (0.131 + phase * 0.172)
			if (phase - 0.5) * s > 0:
				foot.y += 0.27
		if row:
			_fold(arm, hand, 0.135, 0.114, skin if id % 2 else shirt)
			if seat:
				panel(leg + Z * 0.184 + Y * 0.017, X * 0.087, Z * 0.211, trousers, Y)
			_fold(knee if seat else leg, foot, 0.165, 0.135, trousers)
		else:
			var elbow := arm.lerp(hand, 0.53) + Vector3(s * 0.062, -0.061, 0.033)
			beam(arm, elbow, 0.147, shirt)
			beam(elbow, hand, 0.11, skin)
			if seat:
				beam(leg, knee, 0.168, trousers)
			beam(knee if seat else leg, foot, 0.15, trousers)
			b(foot + Z * 0.06, Vector3(0.159, 0.068, 0.23), WHITE if id % 2 else INK)
