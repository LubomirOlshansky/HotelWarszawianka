extends RefCounted
## What floats on the river in a still-shot reel (still_reel.gd): rowing eights, motorboats, a coach's launch, boards,
## midsummer wreaths, floes, and the people who sit, wave or skate by the water. Videos only, like the rig itself.
##
## A figure faces -z and floats at y 0. Parts with an empty colour take the mover's own "paint".

const Models := preload("res://scripts/models.gd")
const IDS := ["eight", "eight_crew", "eight_port", "eight_star", "launch", "sup", "floe", "sitter", "swan", "waver", "stork", "floe_b", "floe_c", "floe_d", "crumbs", "szkuta", "speedboat", "police_boat_a", "police_boat_b", "wreath", "big_wreath", "duck", "duckling",
		"santa_a", "santa_b", "flake_a", "flake_b", "tree_board", "skater", "skater_push"]


## A wash from its white start to almost the water's own colour.
const WAKE: Array[String] = ["#cfe4ea", "#a3c6d1", "#7ba7b8", "#5f90a6"]


static func mesh(id: String) -> ArrayMesh:
	match id:
		"eight": return _eight()
		"eight_crew": return _eight_crew()
		"eight_port": return _eight_oars(-1.0)
		"eight_star": return _eight_oars(1.0)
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
		"szkuta": return _szkuta()
		"speedboat": return _speedboat()
		"police_boat_a": return _police_boat(true)
		"police_boat_b": return _police_boat(false)
		"wreath": return _wreath(0.75, 9, false)
		"big_wreath": return _wreath(2.5, 20, true)
		"duck": return _duck()
		"duckling": return _duckling()
		"santa_a": return _on_board(true, 1.0)
		"santa_b": return _on_board(true, -1.0)
		"flake_a": return _on_board(false, 1.0)
		"flake_b": return _on_board(false, -1.0)
		"tree_board": return _tree_board()
		"skater": return _skater(false)
		"skater_push": return _skater(true)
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
	_wash(list)
	return _boxes(list)


## The river police's boat, 7 m: a dark blue hull with a white wheelhouse, a yellow stripe and a lamp that is lit on one
## side or the other (the mover's stride swaps the two).
static func _police_boat(left: bool) -> ArrayMesh:
	var list := []
	for k: Array in [[-3.4, 0.6], [-2.8, 1.3], [-1.9, 1.9], [-0.5, 2.3], [1.0, 2.4], [2.5, 2.3]]:
		list.append([Vector3(0.0, 0.5, k[0]), Vector3(k[1], 0.75, 1.5), "#1d3f7a"])
		list.append([Vector3(0.0, 0.62, k[0]), Vector3(k[1] + 0.1, 0.16, 1.5), "#f2c230"])
		list.append([Vector3(0.0, 0.9, k[0]), Vector3(k[1] - 0.3, 0.08, 1.4), "#dfe3e6"])
	list.append_array([[Vector3(0.0, 1.55, 0.1), Vector3(1.6, 1.3, 1.9), "#f4f4f0"], [Vector3(0.0, 1.75, 0.1), Vector3(1.66, 0.5, 1.96), "#22303f"],
			[Vector3(0.0, 2.24, 0.1), Vector3(1.7, 0.1, 2.0), "#f4f4f0"], [Vector3(0.0, 0.9, 3.3), Vector3(1.1, 0.9, 0.5), "#22252b"],
			[Vector3(-0.45, 2.42, 0.1), Vector3(0.7, 0.3, 0.4), "#3f8cff" if left else "#173a80"],
			[Vector3(0.45, 2.42, 0.1), Vector3(0.7, 0.3, 0.4), "#173a80" if left else "#3f8cff"]])
	_wash(list)
	return _boxes(list)


## What a fast hull leaves: two lines that open behind it and white water between them.
static func _wash(list: Array) -> void:
	for i in 14:
		var z := 4.2 + i * 1.7
		for side: float in [-1.0, 1.0]:
			list.append([Vector3(side * (0.6 + i * 0.3), 0.05, z), Vector3(0.7 - i * 0.03, 0.05, 1.9), WAKE[mini(i / 4, 3)]])
		if i < 7:
			list.append([Vector3(0.0, 0.04, z), Vector3(1.0 - i * 0.11, 0.05, 1.8), WAKE[mini(i / 3, 3)]])


## A mother duck, brown, and a duckling, yellow with a brown cap: a little bigger in the head than the real ones, so that
## they read from above (still-shot reels at a street).
static func _duck() -> ArrayMesh:
	return _boxes([[Vector3(0.0, 0.27, 0.05), Vector3(0.38, 0.28, 0.6), "#8a6038"], [Vector3(0.0, 0.34, 0.42), Vector3(0.24, 0.16, 0.22), "#5f4028"],
			[Vector3(-0.21, 0.3, 0.08), Vector3(0.08, 0.18, 0.42), "#6b4a2c"], [Vector3(0.21, 0.3, 0.08), Vector3(0.08, 0.18, 0.42), "#6b4a2c"],
			[Vector3(0.0, 0.56, -0.24), Vector3(0.24, 0.24, 0.24), "#6e4c2e"], [Vector3(0.0, 0.43, -0.2), Vector3(0.16, 0.14, 0.16), "#a27a4c"],
			[Vector3(0.0, 0.53, -0.45), Vector3(0.18, 0.09, 0.22), "#ffa22a"], [Vector3(-0.125, 0.6, -0.28), Vector3(0.03, 0.06, 0.06), "#fbfbf7"],
			[Vector3(0.125, 0.6, -0.28), Vector3(0.03, 0.06, 0.06), "#fbfbf7"], [Vector3(0.0, 0.46, 0.42), Vector3(0.14, 0.1, 0.16), "#fbfbf7"], [Vector3(-0.1, 0.07, -0.02), Vector3(0.1, 0.14, 0.16), "#f08a1d"],
			[Vector3(0.1, 0.07, -0.02), Vector3(0.1, 0.14, 0.16), "#f08a1d"]])


static func _duckling() -> ArrayMesh:
	return _boxes([[Vector3(0.0, 0.16, 0.03), Vector3(0.24, 0.2, 0.3), "#ffd21f"], [Vector3(0.0, 0.35, -0.11), Vector3(0.2, 0.19, 0.19), "#ffdf4a"],
			[Vector3(0.0, 0.46, -0.1), Vector3(0.16, 0.05, 0.16), "#7a5428"], [Vector3(0.0, 0.32, -0.24), Vector3(0.1, 0.05, 0.11), "#f08a1d"],
			[Vector3(-0.06, 0.04, 0.0), Vector3(0.07, 0.08, 0.1), "#f08a1d"], [Vector3(0.06, 0.04, 0.0), Vector3(0.07, 0.08, 0.1), "#f08a1d"]])


## A midsummer wreath as people put them on the river at Wianki: a ring of leaves with flowers on it, wider than a real
## one so that it reads. The big one, 5 m, is the city's own.
static func _wreath(r: float, n: int, big: bool) -> ArrayMesh:
	var list := []
	var flowers := ["#ffffff", "#f7d038", "#e8415a", "#f29ac0", "#5b7fe0"]
	var thick := 0.62 if big else 0.4
	for i in n:
		var at := Vector3(cos(TAU * i / n) * r, 0.14, sin(TAU * i / n) * r)
		list.append([at, Vector3(thick * 1.35, 0.24, thick * 1.35), "#4f9a3c" if i % 2 == 0 else "#6fb04a"])
		list.append([at + Vector3(0.0, 0.2, 0.0), Vector3(thick, 0.2, thick) * (0.8 if i % 2 == 0 else 0.62), flowers[i % 5]])
	return _boxes(list)


## Santa, or a girl dressed as a snowflake, standing on a board with the paddle in the water on one side: the winter trip
## from Port Czerniakowski down the river, in costume. A mover's stride swaps the two sides.
static func _on_board(santa: bool, side: float) -> ArrayMesh:
	var coat := "#e0262c" if santa else "#8fd0f0"
	var white := "#fbfbf7"
	var list := [[Vector3(0.0, 0.0, 0.0), Vector3(0.8, 0.14, 3.1), ""], [Vector3(0.0, 0.0, -1.75), Vector3(0.45, 0.14, 0.5), ""],
			[Vector3(0.0, 0.42, 0.0), Vector3(0.44, 0.7, 0.36), "#22252b" if santa else white], [Vector3(0.0, 0.98, 0.0), Vector3(0.74, 0.3, 0.6), coat],
			[Vector3(0.0, 1.36, 0.0), Vector3(0.68, 0.6, 0.5), coat], [Vector3(0.0, 0.84, 0.0), Vector3(0.8, 0.14, 0.66), white],
			[Vector3(0.0, 1.82, 0.0), Vector3(0.32, 0.3, 0.32), "#e8b494"]]
	if santa:
		list.append_array([[Vector3(0.0, 1.7, -0.17), Vector3(0.4, 0.34, 0.16), white], [Vector3(0.0, 2.0, 0.0), Vector3(0.44, 0.12, 0.44), white],
				[Vector3(0.0, 2.18, 0.02), Vector3(0.34, 0.26, 0.34), coat], [Vector3(0.0, 2.34, 0.14), Vector3(0.2, 0.16, 0.3), coat],
				[Vector3(0.0, 2.3, 0.34), Vector3(0.18, 0.18, 0.18), white]])
	else:
		list.append_array([[Vector3(0.0, 2.02, 0.05), Vector3(0.4, 0.16, 0.42), "#f0d27a"], [Vector3(0.0, 2.2, 0.0), Vector3(0.5, 0.2, 0.12), white]])
	list.append_array([[Vector3(side * 0.56, 1.12, -0.42), Vector3(0.08, 2.1, 0.08), "#d9b26a"], [Vector3(side * 0.56, 0.02, -0.42), Vector3(0.24, 0.4, 0.1), "#d9b26a"],
			[Vector3(side * 0.42, 1.4, -0.3), Vector3(0.2, 0.2, 0.6), coat], [Vector3(side * 0.62, 0.03, 0.9), Vector3(0.3, 0.03, 0.7), WAKE[1]]])
	return _boxes(list)


## The trip's big board, 6 m, for a whole crew (they are movers of their own), with a lit Christmas tree in the middle.
static func _tree_board() -> ArrayMesh:
	var list := [[Vector3.ZERO, Vector3(1.9, 0.24, 5.4), "#f4f4f0"], [Vector3(0.0, 0.0, -2.95), Vector3(1.2, 0.24, 0.7), "#e0262c"],
			[Vector3(0.0, 0.13, 0.0), Vector3(1.3, 0.03, 4.6), "#2f7fd0"], [Vector3(0.0, 0.35, 0.0), Vector3(0.24, 0.5, 0.24), "#6b4a2c"]]
	for i in 5:
		var wide := 1.7 - i * 0.34
		list.append([Vector3(0.0, 0.8 + i * 0.52, 0.0), Vector3(wide, 0.5, wide), "#1f6b3a" if i % 2 == 0 else "#2a7f47"])
		for k in 4:
			var a := TAU * (k + 0.5 * (i % 2)) / 4.0 + 0.4
			list.append([Vector3(cos(a) * wide * 0.52, 0.8 + i * 0.52, sin(a) * wide * 0.52), Vector3(0.2, 0.2, 0.2), ["#ffd23f", "#e0262c", "#ffffff"][(i + k) % 3]])
	list.append([Vector3(0.0, 3.5, 0.0), Vector3(0.36, 0.36, 0.36), "#ffd23f"])
	return _boxes(list)


## A skater side-on on the board, knees bent and arms out; or upright, one foot on the ground to push.
static func _skater(push: bool) -> ArrayMesh:
	var jeans := "#2f3b52"
	var skin := "#e2b48c"
	var low := 0.0 if push else -0.16
	var list := [[Vector3(0.0, 0.13, 0.0), Vector3(0.24, 0.05, 0.9), "#c8402f"], [Vector3(0.0, 0.06, 0.3), Vector3(0.24, 0.1, 0.1), "#f4f4f0"],
			[Vector3(0.0, 0.06, -0.3), Vector3(0.24, 0.1, 0.1), "#f4f4f0"], [Vector3(0.04, 0.5 + low * 0.5, -0.24), Vector3(0.2, 0.74 + low, 0.2), jeans],
			[Vector3(0.04, 1.16 + low, 0.0), Vector3(0.34, 0.62, 0.46), ""], [Vector3(0.04, 1.62 + low, -0.04), Vector3(0.27, 0.28, 0.27), skin],
			[Vector3(0.04, 1.77 + low, -0.06), Vector3(0.31, 0.1, 0.34), "#22252b"], [Vector3(0.04, 1.34 + low, -0.52), Vector3(0.14, 0.14, 0.62), skin],
			[Vector3(0.04, 1.34 + low, 0.52), Vector3(0.14, 0.14, 0.62), skin]]
	list.append([Vector3(0.34, 0.42, 0.34), Vector3(0.2, 0.8, 0.2), jeans] if push else [Vector3(0.04, 0.42, 0.26), Vector3(0.2, 0.6, 0.2), jeans])
	return _boxes(list)
