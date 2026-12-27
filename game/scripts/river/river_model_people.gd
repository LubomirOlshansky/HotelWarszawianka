extends "res://scripts/river/river_model_parts.gd"
## +Z towards the water. The frame is at the soles or the seat on the tread.
const COATS := ["#ff4124", "#01c7d8", "#ffd334", "#fff9e2", "#4062f3", "#2adc94", "#ff3677", "#fff7e3", "#a867ee", "#ff8725"]
const HEADS := ["#e4aa80", "#bc7c56", "#efbc8d", "#ae6c49"]
const HAIR := ["#543828", "#2e2a2c", "#c08645", "#d4c6ac"]
const SIDES := [-1.0, 1.0]


# Omit the end caps at joints.
func _limb(a: Vector3, end: Vector3, width: float, col: Color) -> void:
	var frame := axes(a.direction_to(end))
	var u := frame.x * width * 0.5
	var v := frame.y * width * 0.5
	for s: float in SIDES:
		q(a + u * s - v, a + u * s + v, end + u * s + v, end + u * s - v, col, u * s)
		q(a + v * s - u, a + v * s + u, end + v * s + u, end + v * s - u, col, v * s)


func person(frame: Transform3D, id: int, action: String, beat: int, sitting: bool, row: bool) -> void:
	var phase := float((id + beat) % 2)
	var scale := 0.91 + 0.16 * absf(sin(id * 0.761))
	var shirt := Color(COATS[(id * 7) % COATS.size()])
	var skin := Color(HEADS[id % 4])
	var hair := Color(HAIR[(id / 3) % 4])
	var trousers := INK if id % 3 else STEEL
	var seat := sitting and not (row and beat == 2)
	var hip := 0.084 if seat else 0.846
	xform = frame * Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * scale), Y * hip * scale)
	var lean := 0.195 if action == "lean" else 0.034 * phase
	var neck := Vector3(0, 0.564, lean)
	var head := neck + Vector3(0, 0.149, 0.049)
	var hands := [Vector3(-0.305, 0.02, 0.247), Vector3(0.305, 0.04, 0.257)]
	if row and beat == 2:
		action = "towel" if id % 4 == 0 else "wave"
	match action:
		"lean":
			var rail := Vector3(0.249, 1.115 / scale - hip, 0.51 / scale)
			hands = [rail * Vector3(-1, 1, 1), rail]
		"wave", "dance":
			hands[0] = Vector3(-0.37, 0.81 + phase * 0.22, 0.19)
			if id % 2 or action == "dance":
				hands[1] = Vector3(0.369, 1.089 - phase * 0.19, 0.08)
		"phone":
			var phone := Vector3(0, 0.72 + phase * 0.077, 0.491)
			hands = [phone - X * 0.129, phone + X * 0.129]
			panel(phone + Z * 0.023, X * 0.17, Y * 0.1, INK, Z)
			panel(phone + Z * 0.026 + X * 0.105, X * 0.043, Y * 0.048, METAL, Z)
		"towel":
			var p := Vector3(0, 1.104, 0.144)
			hands = [p - X * 0.472, p + X * 0.472]
			panel(p, X * 0.53, Y * 0.164, WHITE, Z)
			panel(p - Y * 0.081 + Z * 0.013, X * 0.53, Y * 0.051, shirt, Z)
		"dj":
			hands = [Vector3(-0.21, 0.165, 0.456), Vector3(0.184, 0.682, 0)]
			b(head, Vector3(0.351, 0.151, 0.169), INK)
	beam(Vector3.ZERO, neck, 0.444, shirt, 0.292)
	box(head, Vector3(0.251, 0.293, 0.237), Models.fin(skin))
	var hat := id % 4 == 0
	box(head + Y * 0.132 - Z * 0.019, Vector3(0.278, 0.11, 0.244), Models.fin(RED if hat else hair))
	if hat:
		panel(head + Y * 0.121 + Z * 0.151, X * 0.143, Z * 0.076, RED, Y)
	if id % 5 == 0:
		panel(head + Y * 0.034 + Z * 0.127, X * 0.13, Y * 0.036, INK, Z)
	for s: float in SIDES:
		var arm := neck + Vector3(0.215 * s, -0.085, 0)
		var hand: Vector3 = hands[0 if s < 0 else 1]
		var elbow := arm.lerp(hand, 0.53) + Vector3(s * 0.054, -0.066, 0.033)
		_limb(arm, elbow, 0.147, shirt)
		_limb(elbow, hand, 0.114, skin)
		var leg := X * s * 0.112
		var knee := leg
		if seat:
			knee += Z * 0.383
			_limb(leg, knee, 0.168, trousers)
		var foot := knee - Y * (0.416 if seat else hip - 0.054) + Z * 0.023
		_limb(knee, foot, 0.15, trousers)
		box(foot + Z * 0.04, Vector3(0.163, 0.108, 0.234), Models.fin(WHITE if id % 2 else INK))
