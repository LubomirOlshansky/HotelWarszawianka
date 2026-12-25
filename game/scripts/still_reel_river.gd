extends RefCounted
## What floats on the river in a still-shot reel (still_reel.gd): rowing eights, a galar, a coach's launch, boards, an
## icebreaker, floes, and the people who sit by the water or swim in it. Videos only, like the rig itself.
##
## A figure faces -z and floats at y 0. Parts with an empty colour take the mover's own "paint".

const Models := preload("res://scripts/models.gd")
const IDS := ["eight", "eight_crew", "eight_port", "eight_star", "galar", "launch", "sup", "floe", "sitter", "swan", "icebreaker", "swimmer", "santa", "waver", "stork", "floe_b", "floe_c", "floe_d", "crumbs", "szkuta", "speedboat"]


## A wash from its white start to almost the water's own colour.
const WAKE: Array[String] = ["#cfe4ea", "#a3c6d1", "#7ba7b8", "#5f90a6"]


static func mesh(id: String) -> ArrayMesh:
	match id:
		"eight": return _eight()
		"eight_crew": return _eight_crew()
		"eight_port": return _eight_oars(-1.0)
		"eight_star": return _eight_oars(1.0)
		"galar": return _galar()
		"launch": return _launch()
		"sup": return _boxes([[Vector3.ZERO, Vector3(0.8, 0.14, 3.0), ""], [Vector3(0.0, 0.0, -1.7), Vector3(0.45, 0.14, 0.5), ""]])
		"floe": return _floe(1, 7, "#f4f8fa")
		"floe_b": return _floe(2, 6, "#e6eef2")
		"floe_c": return _floe(3, 8, "#dbe6ec")
		"floe_d": return _floe(5, 5, "#eef3f5")
		"crumbs": return _crumbs()
		"waver": return _boxes([[Vector3(0.0, 0.42, 0.0), Vector3(0.36, 0.84, 0.28), "#2c3a55"], [Vector3(0.0, 1.14, 0.0), Vector3(0.48, 0.62, 0.32), ""],
				[Vector3(0.0, 1.6, 0.0), Vector3(0.27, 0.28, 0.27), "#e2b48c"], [Vector3(0.0, 1.75, 0.02), Vector3(0.3, 0.1, 0.3), "#3a2a1e"],
				[Vector3(-0.34, 1.72, 0.0), Vector3(0.14, 0.72, 0.14), "#e2b48c"], [Vector3(0.34, 1.72, 0.0), Vector3(0.14, 0.72, 0.14), "#e2b48c"]])
		"stork": return _boxes([[Vector3(0.0, 0.95, 0.0), Vector3(0.42, 0.44, 0.95), "#fbfbf7"], [Vector3(0.0, 0.95, 0.62), Vector3(0.4, 0.3, 0.5), "#1d1f24"],
				[Vector3(0.62, 1.05, 0.1), Vector3(0.9, 0.08, 0.6), "#fbfbf7"], [Vector3(-0.62, 1.05, 0.1), Vector3(0.9, 0.08, 0.6), "#fbfbf7"],
				[Vector3(1.4, 1.05, 0.2), Vector3(0.7, 0.08, 0.5), "#1d1f24"], [Vector3(-1.4, 1.05, 0.2), Vector3(0.7, 0.08, 0.5), "#1d1f24"],
				[Vector3(0.0, 1.4, -0.52), Vector3(0.16, 0.6, 0.16), "#fbfbf7"], [Vector3(0.0, 1.72, -0.6), Vector3(0.22, 0.22, 0.28), "#fbfbf7"],
				[Vector3(0.0, 1.7, -0.98), Vector3(0.1, 0.1, 0.56), "#e0352a"], [Vector3(0.0, 0.38, 0.05), Vector3(0.12, 0.76, 0.12), "#e0352a"]])
		"sitter": return _boxes([[Vector3(0.0, 0.32, 0.05), Vector3(0.46, 0.6, 0.3), ""], [Vector3(0.0, 0.1, -0.22), Vector3(0.4, 0.18, 0.5), "#2c3a55"],
				[Vector3(0.0, -0.16, -0.42), Vector3(0.36, 0.42, 0.16), "#2c3a55"], [Vector3(0.0, 0.76, 0.03), Vector3(0.26, 0.27, 0.26), "#e2b48c"],
				[Vector3(0.0, 0.9, 0.05), Vector3(0.29, 0.1, 0.3), "#3a2a1e"]])
		"swan": return _boxes([[Vector3(0.0, 0.2, 0.0), Vector3(0.62, 0.36, 1.0), "#fbfbf7"], [Vector3(0.0, 0.32, 0.55), Vector3(0.4, 0.2, 0.4), "#e9ecec"],
				[Vector3(0.0, 0.6, -0.55), Vector3(0.14, 0.75, 0.16), "#fbfbf7"], [Vector3(0.0, 0.98, -0.68), Vector3(0.18, 0.18, 0.34), "#fbfbf7"],
				[Vector3(0.0, 0.95, -0.92), Vector3(0.1, 0.09, 0.2), "#e8792a"]])
		"icebreaker": return _icebreaker()
		"swimmer": return _swimmer()
		"santa": return _santa()
		"szkuta": return _szkuta()
		"speedboat": return _speedboat()
	return null


## One moment of a rowing stroke. An oar turns about its rowlock near the boat's middle line, which over its small swing
## is a shear: the farther out, the farther it moves along (z) and up. The blade is in the water while it goes aft.
static func stroke(mesh: String, at: float) -> Transform3D:
	if mesh == "eight_crew":  # they sit with their backs to the bow and slide aft to reach
		return Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, -0.32 * cos(at)))
	var out := -1.0 if mesh == "eight_port" else 1.0
	return Transform3D(Basis(Vector3(1.0, out * 0.13 * maxf(sin(at), 0.0), out * 0.42 * cos(at)), Vector3.UP, Vector3.BACK), Vector3.ZERO)


## A racing eight, 17.5 m: a long hull in the paint, its dark inside, the cox in the stern and a pale wash. Wider than
## the real 0.6 m, which would be 4 pixels in a reel.
static func _eight() -> ArrayMesh:
	var list := [[Vector3(0.0, 0.16, 0.0), Vector3(0.95, 0.36, 11.0), ""], [Vector3(0.0, 0.17, -6.9), Vector3(0.6, 0.32, 2.8), ""],
			[Vector3(0.0, 0.18, -8.5), Vector3(0.26, 0.26, 0.9), "#ffffff"], [Vector3(0.0, 0.17, 6.9), Vector3(0.6, 0.32, 2.8), ""],
			[Vector3(0.0, 0.18, 8.4), Vector3(0.26, 0.26, 0.8), ""], [Vector3(0.0, 0.345, 0.2), Vector3(0.6, 0.02, 11.4), "#3a2f26"],
			[Vector3(0.0, 0.62, 6.5), Vector3(0.46, 0.56, 0.4), "#d8322c"], [Vector3(0.0, 1.02, 6.5), Vector3(0.28, 0.26, 0.28), "#e2b48c"],
			[Vector3(0.0, 1.16, 6.48), Vector3(0.32, 0.08, 0.36), "#f8f8f4"]]
	for side: float in [-1.0, 1.0]:  # the bow wave spreads aft in pieces and melts into the water
		for i in 7:
			list.append([Vector3(side * (0.6 + i * 0.3), 0.02, -5.5 + i * 2.7 + side * 0.5), Vector3(0.2, 0.02, 1.9 - i * 0.16), WAKE[mini(i / 2, 3)]])
	for i in 4:
		list.append([Vector3(0.14 * (1 if i % 2 == 0 else -1), 0.02, 9.4 + i * 1.7), Vector3(0.6 - i * 0.1, 0.02, 1.1), WAKE[mini(i, 3)]])
	return _boxes(list)


## Its eight rowers: white shirts, dark shorts, arms to the oar.
static func _eight_crew() -> ArrayMesh:
	var list := []
	for i in 8:
		var z := -4.5 + i * 1.32
		list.append([Vector3(0.0, 0.68, z), Vector3(0.5, 0.62, 0.36), ""])
		list.append([Vector3(0.0, 0.42, z + 0.4), Vector3(0.4, 0.16, 0.7), "#26334a"])
		list.append([Vector3(0.0, 1.1, z), Vector3(0.28, 0.27, 0.28), "#e2b48c" if i % 3 != 1 else "#c98f66"])
		list.append([Vector3(0.0, 1.24, z), Vector3(0.3, 0.08, 0.3), ["#3a2a1e", "#c9a25a", "#1d1a18", "#6b4226"][i % 4]])
		list.append([Vector3(0.0, 0.78, z + 0.5), Vector3(0.62, 0.1, 0.12), "#e2b48c"])
	return _boxes(list)


## The four oars of one side (`out`: -1 port, 1 starboard), pale shafts and broad blades in the paint.
static func _eight_oars(out: float) -> ArrayMesh:
	var list := []
	for i in 4:
		var z := -4.0 + (i * 2 + (0 if out < 0.0 else 1)) * 1.32
		list.append([Vector3(out * 2.0, 0.46, z), Vector3(3.5, 0.08, 0.1), "#f2ead8"])
		list.append([Vector3(out * 4.1, 0.4, z), Vector3(0.95, 0.12, 0.46), ""])
	return _boxes(list)


## A galar, the old flat Vistula cargo boat: tarred planks, a linen sail set along the boat on a sprit (across it, it would be a
## line from the side), barrels, a man at the long steering oar.
static func _galar() -> ArrayMesh:
	var plank := "#6b4a30"
	var list := [[Vector3(0.0, 0.3, 0.0), Vector3(2.9, 0.7, 9.4), plank], [Vector3(0.0, 0.55, -5.2), Vector3(2.5, 0.5, 1.6), plank],
			[Vector3(0.0, 0.8, -6.2), Vector3(2.0, 0.4, 0.9), plank], [Vector3(0.0, 0.55, 5.2), Vector3(2.5, 0.5, 1.4), plank],
			[Vector3(0.0, 0.66, 0.0), Vector3(2.4, 0.04, 9.0), "#a5805a"], [Vector3(0.0, 4.6, -1.2), Vector3(0.2, 8.0, 0.2), "#4b3524"],
			[Vector3(0.0, 8.35, 1.0), Vector3(0.12, 0.14, 4.6), "#4b3524"], [Vector3(0.0, 8.9, -1.2), Vector3(0.05, 0.5, 0.9), "#d8322c"],
			[Vector3(0.0, 1.3, 4.2), Vector3(0.5, 1.2, 0.36), "#7a2f2a"], [Vector3(0.0, 2.05, 4.2), Vector3(0.3, 0.3, 0.3), "#e2b48c"],
			[Vector3(0.0, 2.25, 4.2), Vector3(0.62, 0.08, 0.62), "#d9c089"], [Vector3(0.0, 1.35, 6.6), Vector3(0.12, 0.12, 5.0), "#a5805a"]]
	for i in 6:  # the sail bellies to one side, darker seams between its cloths
		list.append([Vector3(0.22 * sin(PI * (i + 0.5) / 6.0), 3.05 + i * 0.95, 0.75 + i * 0.12), Vector3(0.08, 0.95, 3.6 + i * 0.24), "#e6d3a8" if i % 2 == 0 else "#dcc695"])
	for k: Array in [[-0.6, 1.2], [0.5, 1.5], [-0.1, 2.3]]:
		list.append([Vector3(k[0], 1.1, k[1]), Vector3(0.75, 0.9, 0.75), "#8f5e34"])
	return _boxes(list)


## The coach's white motor launch, he stands with a red megaphone; two lines of wash.
static func _launch() -> ArrayMesh:
	return _boxes([[Vector3(0.0, 0.3, 0.3), Vector3(1.8, 0.6, 4.2), "#f4f4f0"], [Vector3(0.0, 0.34, -2.2), Vector3(1.2, 0.5, 1.0), "#f4f4f0"],
			[Vector3(0.0, 0.62, 0.3), Vector3(1.3, 0.04, 3.4), "#5d6a78"], [Vector3(0.0, 0.6, 2.6), Vector3(0.5, 0.9, 0.5), "#22252b"],
			[Vector3(0.0, 1.2, -0.4), Vector3(0.5, 1.2, 0.36), "#24519b"], [Vector3(0.0, 1.95, -0.4), Vector3(0.3, 0.3, 0.3), "#e2b48c"],
			[Vector3(0.0, 2.12, -0.4), Vector3(0.36, 0.1, 0.4), "#f8f8f4"], [Vector3(0.1, 1.9, -0.95), Vector3(0.34, 0.34, 0.6), "#d8322c"],
			[Vector3(1.0, 0.02, 2.6), Vector3(0.26, 0.02, 1.8), WAKE[0]], [Vector3(-1.0, 0.02, 2.9), Vector3(0.26, 0.02, 1.8), WAKE[0]],
			[Vector3(1.4, 0.02, 5.0), Vector3(0.24, 0.02, 1.6), WAKE[1]], [Vector3(-1.4, 0.02, 5.4), Vector3(0.24, 0.02, 1.6), WAKE[1]],
			[Vector3(1.8, 0.02, 7.4), Vector3(0.2, 0.02, 1.4), WAKE[2]], [Vector3(-1.8, 0.02, 7.9), Vector3(0.2, 0.02, 1.4), WAKE[2]]])


## A floe, about 6 m: an uneven slab with a grey-blue foot at the waterline and a broken piece of snow on it.
static func _floe(seed: int, sides: int, top: String) -> ArrayMesh:
	var s := Models.Shape.new()
	for layer: Array in [[1.08, 0.02, 0.1, "#8fadbb"], [1.0, 0.1, 0.38, top], [0.45, 0.38, 0.5, "#fbfdfe"]]:
		var ring: Array[Vector2] = []
		for i in sides:
			var far := 2.2 + 1.3 * fposmod(sin(float(seed * 31 + i * 17)) * 43.7, 1.0)
			ring.append(Vector2(cos(TAU * i / sides) * far * 1.25, sin(TAU * i / sides) * far) * float(layer[0]))
		var ink := Models.fin(Color(str(layer[3])))
		var low := float(layer[1])
		var high := float(layer[2])
		for i in sides:
			var p := ring[i]
			var q := ring[(i + 1) % sides]
			var out := (p + q).normalized()
			s.quad(Vector3(p.x, low, p.y), Vector3(q.x, low, q.y), Vector3(q.x, high, q.y), Vector3(p.x, high, p.y), ink, Vector3(out.x, 0.0, out.y))
			s.tri(Vector3(0.0, high, 0.0), Vector3(p.x, high, p.y), Vector3(q.x, high, q.y), ink, Vector3.UP)
	return s.mesh()


## Ice broken small, in a ship's wake.
static func _crumbs() -> ArrayMesh:
	var list := []
	for i in 14:
		var far := fposmod(i * 0.618, 1.0)
		list.append([Vector3((fposmod(i * 0.37, 1.0) - 0.5) * 5.5, 0.06, (far - 0.5) * 11.0), Vector3(0.3 + (i % 4) * 0.22, 0.14, 0.3 + (i % 3) * 0.3), "#e8f1f4" if i % 3 != 0 else "#b9d0d9"])
	return _boxes(list)


## A small river icebreaker, 26 m: black hull with a red waterline and a raised bow, white wheelhouse, a red funnel, and
## the crew's Christmas tree on the foredeck.
static func _icebreaker() -> ArrayMesh:
	var black := "#23272e"
	var red := "#d8322c"
	var white := "#f6f4ec"
	var list := [[Vector3(0.0, 0.25, 1.0), Vector3(6.6, 0.6, 20.0), "#8e2a26"], [Vector3(0.0, 1.35, 1.0), Vector3(6.8, 1.7, 20.0), red],
						[Vector3(0.0, 2.45, -6.4), Vector3(6.9, 0.5, 5.4), black], 
			[Vector3(0.0, 2.32, 4.0), Vector3(6.9, 0.25, 14.2), black], [Vector3(0.0, 2.5, -0.5), Vector3(6.0, 0.1, 17.0), "#a8563f"],
			[Vector3(0.0, 3.6, 1.6), Vector3(5.2, 2.3, 8.4), white], [Vector3(0.0, 3.8, 1.6), Vector3(5.26, 0.6, 7.0), "#38506a"],
			[Vector3(0.0, 4.85, 1.6), Vector3(5.6, 0.2, 8.8), "#cfd6da"], [Vector3(0.0, 5.9, -0.4), Vector3(4.2, 2.0, 3.4), white],
			[Vector3(0.0, 6.2, -0.4), Vector3(4.28, 0.75, 3.48), "#2b4058"], [Vector3(0.0, 7.0, -0.4), Vector3(4.8, 0.22, 4.0), red],
			[Vector3(0.0, 6.1, 3.8), Vector3(1.7, 2.6, 1.7), red], [Vector3(0.0, 6.9, 3.8), Vector3(1.76, 0.5, 1.76), white], [Vector3(0.0, 7.5, 3.8), Vector3(1.76, 0.3, 1.76), black],
			[Vector3(0.0, 8.4, -0.4), Vector3(0.16, 2.8, 0.16), white], [Vector3(0.0, 9.0, -0.4), Vector3(1.8, 0.1, 0.1), white],
			[Vector3(0.0, 3.3, 9.6), Vector3(0.1, 1.9, 0.1), white], [Vector3(0.05, 4.0, 10.2), Vector3(0.05, 0.4, 1.1), "#f8f8f4"], [Vector3(0.05, 3.6, 10.2), Vector3(0.05, 0.4, 1.1), red],
			[Vector3(0.0, 2.95, 7.8), Vector3(1.8, 0.8, 1.6), "#e8a33a"]]
	for side: float in [-1.0, 1.0]:
		for i in 5:
			list.append([Vector3(side * 3.0, 3.0, -9.0 + i * 1.3), Vector3(0.08, 0.7, 0.08), white])
		list.append([Vector3(side * 3.0, 3.35, -6.4), Vector3(0.08, 0.08, 5.6), white])
	for i in 4:  # the tree: four tiers, baubles, a star
		var wide := 2.6 - i * 0.6
		list.append([Vector3(0.0, 3.3 + i * 0.95, -7.2), Vector3(wide, 0.95, wide), "#1f5a37" if i % 2 == 0 else "#2a6b42"])
		for side: float in [-1.0, 1.0]:
			list.append([Vector3(side * wide * 0.5, 3.2 + i * 0.95, -7.2 + side * wide * 0.2), Vector3(0.26, 0.26, 0.26), "#ffcf33" if i % 2 == 0 else "#e8382c"])
			list.append([Vector3(side * wide * 0.2, 3.35 + i * 0.95, -7.2 + side * wide * 0.5), Vector3(0.26, 0.26, 0.26), "#e8382c" if i % 2 == 0 else "#ffcf33"])
	list.append([Vector3(0.0, 7.2, -7.2), Vector3(0.5, 0.5, 0.5), "#ffcf33"])
	for side: float in [-1.0, 1.0]:  # broken ice and foam along the hull
		for i in 7:
			list.append([Vector3(side * (3.9 + (i * 5 % 7) * 0.3), 0.08, -10.5 + i * 3.4 + (i * 3 % 5) * 0.5), Vector3(0.7 + (i % 3) * 0.4, 0.12, 1.0 + (i * 4 % 5) * 0.55), "#e8f2f5"])
	for i in 16:  # churned water astern
		list.append([Vector3((fposmod(i * 0.618, 1.0) - 0.5) * 4.4, 0.05, 11.4 + i * 0.55), Vector3(0.5 + (i % 3) * 0.4, 0.08, 0.5 + (i % 4) * 0.25), WAKE[mini(i / 5, 3)]])
	var s := Models.Shape.new()
	_add(s, list)
	# The bow: it rides up on the ice and breaks it, so its foot lies far behind its nose.
	var foot := [Vector3(3.4, 0.0, -9.0), Vector3(0.0, 0.0, -10.6)]
	var belt := [Vector3(3.4, 2.2, -9.0), Vector3(0.0, 2.2, -14.2)]
	var rail := [Vector3(3.45, 2.75, -9.0), Vector3(0.0, 2.9, -14.9)]
	for side: float in [1.0, -1.0]:
		var m := Vector3(side, 1.0, 1.0)
		var out := Vector3(side, 0.0, -0.7).normalized()
		s.quad(foot[0] * m, foot[1] * m, belt[1] * m, belt[0] * m, Models.fin(Color(red)), out)
		s.quad(belt[0] * m, belt[1] * m, rail[1] * m, rail[0] * m, Models.fin(Color(black)), out)
		s.tri(Vector3(0.0, 2.7, -9.0), rail[0] * m, rail[1] * m, Models.fin(Color("#a8563f")), Vector3.UP)
	return s.mesh()


## A winter swimmer in the river up to the shoulders, in a woolly hat (the paint).
static func _swimmer() -> ArrayMesh:
	return _boxes([[Vector3(0.0, 0.12, 0.0), Vector3(0.62, 0.34, 0.34), "#e2a886"], [Vector3(0.0, 0.46, 0.0), Vector3(0.3, 0.3, 0.3), "#e8b494"],
			[Vector3(0.0, 0.66, 0.0), Vector3(0.36, 0.2, 0.36), ""], [Vector3(0.0, 0.82, 0.0), Vector3(0.18, 0.16, 0.18), "#f8f8f4"]])


## Santa standing on a board, with a paddle.
static func _santa() -> ArrayMesh:
	var red := "#e0262c"
	var white := "#fbfbf7"
	return _boxes([[Vector3(0.0, 0.2, 0.0), Vector3(0.44, 0.34, 0.36), "#22252b"], [Vector3(0.0, 0.62, 0.0), Vector3(0.5, 0.56, 0.4), red],
			[Vector3(0.0, 1.16, 0.0), Vector3(0.7, 0.66, 0.52), red], [Vector3(0.0, 0.88, 0.0), Vector3(0.74, 0.14, 0.56), white], [Vector3(0.0, 1.06, 0.0), Vector3(0.72, 0.1, 0.54), "#22252b"],
			[Vector3(0.0, 1.62, 0.0), Vector3(0.32, 0.3, 0.32), "#e8b494"], [Vector3(0.0, 1.5, -0.16), Vector3(0.4, 0.34, 0.16), white],
			[Vector3(0.0, 1.8, 0.0), Vector3(0.44, 0.12, 0.44), white], [Vector3(0.0, 1.98, 0.02), Vector3(0.34, 0.26, 0.34), red], [Vector3(0.0, 2.16, 0.14), Vector3(0.2, 0.16, 0.3), red],
			[Vector3(0.0, 2.1, 0.34), Vector3(0.18, 0.18, 0.18), white], [Vector3(0.52, 0.95, -0.2), Vector3(0.07, 2.1, 0.07), "#d9b26a"], [Vector3(0.52, -0.02, -0.2), Vector3(0.22, 0.4, 0.08), "#d9b26a"]])


static func _boxes(list: Array) -> ArrayMesh:
	var s := Models.Shape.new()
	_add(s, list)
	return s.mesh()


static func _add(s: Models.Shape, list: Array) -> void:
	for k: Array in list:
		s.box(k[0], k[1], Models.fin(Color.WHITE, Models.PAINT) if k[2] == "" else Models.fin(Color(str(k[2]))))


## The Vistula's old cargo boat as the city still sails them: a tarred plank hull, open and wide, pointed at both ends,
## one mast with a big square sail, a skipper at the long steering oar. 11 m, read from far above by the sail and the pale deck.
static func _szkuta() -> ArrayMesh:
	var hull := "#5a3a24"
	var list := []
	for k: Array in [[-5.2, 0.7], [-4.4, 1.5], [-3.2, 2.2], [-1.2, 2.6], [1.2, 2.6], [3.2, 2.3], [4.5, 1.6], [5.2, 0.9]]:
		list.append([Vector3(0.0, 0.35, k[0]), Vector3(k[1], 0.9, 2.1 if absf(k[0]) < 3.0 else 1.3), hull])
		if absf(k[0]) < 5.0:
			list.append([Vector3(0.0, 0.8, k[0]), Vector3(k[1] - 0.4, 0.06, 2.2 if absf(k[0]) < 3.0 else 1.35), "#c99a5e"])
	list.append_array([[Vector3(0.0, 3.6, -0.6), Vector3(0.18, 5.8, 0.18), "#6b4a2c"], [Vector3(0.0, 6.2, -0.75), Vector3(4.6, 0.14, 0.14), "#6b4a2c"],
			[Vector3(0.0, 5.1, -0.95), Vector3(4.3, 1.9, 0.1), "#f1e6cc"], [Vector3(0.0, 3.3, -1.1), Vector3(4.5, 1.8, 0.1), "#f1e6cc"],
			[Vector3(0.0, 4.2, -1.03), Vector3(4.55, 0.9, 0.34), "#c8402f"], [Vector3(0.0, 6.9, -0.6), Vector3(0.1, 0.5, 0.9), "#c8402f"]])
	for at: Array in [[Vector3(-0.6, 1.25, 1.2), "#2f6fd0"], [Vector3(0.7, 1.25, 2.2), "#f2c230"], [Vector3(0.0, 1.45, 4.3), "#f8f8f4"]]:
		list.append([at[0], Vector3(0.45, 0.9, 0.4), at[1]])
		list.append([at[0] + Vector3(0.0, 0.62, 0.0), Vector3(0.28, 0.3, 0.28), "#e2b48c"])
	list.append([Vector3(0.0, 0.9, 6.0), Vector3(0.12, 0.12, 3.4), "#6b4a2c"])
	return _boxes(list)


## A small motorboat with two aboard and the white water it leaves behind.
static func _speedboat() -> ArrayMesh:
	var list := []
	for k: Array in [[-3.0, 0.5], [-2.5, 1.1], [-1.8, 1.7], [-0.6, 2.1], [0.8, 2.2], [2.1, 2.1]]:
		list.append([Vector3(0.0, 0.45, k[0]), Vector3(k[1], 0.7, 1.4), "#f8f8f4"])
		list.append([Vector3(0.0, 0.3, k[0]), Vector3(k[1] + 0.12, 0.3, 1.4), "#c8402f"])
	list.append_array([[Vector3(0.0, 0.84, 0.9), Vector3(1.5, 0.08, 2.6), "#b98a55"], [Vector3(0.0, 1.05, -0.5), Vector3(1.5, 0.45, 0.12), "#2b3a4a"],
			[Vector3(0.0, 0.8, 2.95), Vector3(0.5, 0.8, 0.5), "#26282e"]])
	for at: Array in [[Vector3(-0.4, 1.2, 0.4), "#f2c230"], [Vector3(0.45, 1.2, 1.2), "#2f6fd0"]]:
		list.append([at[0], Vector3(0.42, 0.7, 0.4), at[1]])
		list.append([at[0] + Vector3(0.0, 0.5, 0.0), Vector3(0.27, 0.28, 0.27), "#e2b48c"])
	for i in 9:
		var z := 3.6 + i * 1.5
		var wide := 0.5 + i * 0.36
		for side: float in [-1.0, 1.0]:
			list.append([Vector3(side * wide, 0.06, z), Vector3(0.62 - i * 0.05, 0.06, 1.75), "#c3d3dc"])
		if i < 5:
			list.append([Vector3(0.0, 0.05, z), Vector3(0.8 - i * 0.12, 0.05, 1.6), "#c3d3dc"])
	return _boxes(list)
