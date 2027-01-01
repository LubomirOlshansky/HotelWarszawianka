extends RefCounted
## The props of Hotel Warszawa's two reels (still_reel.gd): what a star brings along when it checks in (sunglasses, a
## gold luggage cart), the summer's limousine and roof acts, and the winter's runaway snowman.

const Models := preload("res://scripts/models.gd")
const ShowCars := preload("res://scripts/show_cars.gd")
const Winter := preload("res://scripts/still_reel_winter.gd")
const IDS := ["star_shades", "star_chain", "star_hat", "luggage_cart", "hotel_cradle", "roof_slab", "roof_burst", "roof_heap", "snow_lump", "warning_tape", "camera_flash",
		"show_hotel_limo_body", "show_hotel_limo_wheels", "show_hotel_limo_door",
		"hotel_door_guard", "hotel_deck", "hotel_record", "hotel_headphones", "hotel_speaker", "hotel_speaker_pulse",
		"hotel_gong", "hotel_bowl", "hotel_healer", "hotel_mallet", "hotel_sound_ring", "hotel_healing_mat",
		"photo_vest", "hotel_snowman", "snow_bucket", "carrot"]
const GOLD := Color("#e0b24a")
const INK := Color("#121216")
const LINEN := Color("#fff8e9")
const CYAN := Color("#43e9fa")
const TEAL := Color("#287a78")
const BRASS := Color("#986125")
## The opening in the unscaled limousine. See build/gen.py for the keyed hinge.
const DOOR_FRONT := 0.04
const DOOR_BACK := 1.32
const DOOR_SILL := 0.32
const DOOR_TOP := 1.388
const LIMO_PAINT := Color("#1a1d22")


static func mesh(id: String) -> ArrayMesh:
	var s := Models.Shape.new()
	match id:
		"star_shades":  # on a boar's own measures (boar_models.gd, facing -z): two wide lenses round the corner of the head
			for x: float in [-1.0, 1.0]:
				s.box(Vector3(0.2 * x, 0.78, -0.75), Vector3(0.29, 0.28, 0.07), Models.fin(INK))
				s.box(Vector3(0.335 * x, 0.8, -0.58), Vector3(0.05, 0.22, 0.36), Models.fin(INK))
				s.box(Vector3(0.25 * x, 0.85, -0.79), Vector3(0.09, 0.05, 0.02), Models.fin(Color("#cfe2f2")))
			s.box(Vector3(0.0, 0.86, -0.74), Vector3(0.2, 0.05, 0.06), Models.fin(GOLD))
		"star_chain":
			for k in 12:
				var a := TAU * k / 12.0
				s.box(Vector3(0.36 * cos(a), 0.68 + 0.4 * sin(a), -0.33 - 0.05 * sin(a)), Vector3(0.13, 0.13, 0.1), Models.fin(GOLD))
			s.box(Vector3(0.0, 0.26, -0.45), Vector3(0.24, 0.24, 0.06), Models.fin(GOLD))
		"star_hat":  # a woolly hat with a bobble between a boar's ears, and its scarf
			Winter._lump(s, Vector3(0.0, 1.1, -0.45), 0.24, Models.fin(Color.WHITE, Models.PAINT))
			Winter._lump(s, Vector3(0.0, 1.38, -0.45), 0.11, Models.fin(Winter.SNOW))
			for k in 10:
				var a := TAU * k / 10.0
				s.box(Vector3(0.35 * cos(a), 0.68 + 0.36 * sin(a), -0.3), Vector3(0.18, 0.18, 0.15), Models.fin(Color.WHITE, Models.PAINT))
		"luggage_cart":  # a hotel's birdcage cart: brass hoops over a red deck, cases, and a sack of acorns on top
			s.box(Vector3(0.0, 0.3, 0.0), Vector3(1.0, 0.1, 1.9), Models.fin(Color("#a3202c")))
			for x: float in [-0.46, 0.46]:
				for z: float in [-0.88, 0.88]:
					s.box(Vector3(x, 1.15, z), Vector3(0.07, 1.7, 0.07), Models.fin(GOLD))
					s.box(Vector3(x, 0.13, z), Vector3(0.1, 0.24, 0.24), Models.fin(INK))
				s.box(Vector3(x, 2.02, 0.0), Vector3(0.07, 0.07, 1.8), Models.fin(GOLD))
			for z: float in [-0.88, 0.88]:
				s.box(Vector3(0.0, 2.02, z), Vector3(0.95, 0.07, 0.07), Models.fin(GOLD))
			for k: Array in [[0.0, 0.58, -0.35, 0.8, 0.46, 0.9, "#7a4a2a"], [0.0, 0.52, 0.5, 0.8, 0.34, 0.62, "#e8e0cf"], [0.05, 0.98, -0.3, 0.66, 0.32, 0.72, "#d0563e"], [-0.05, 0.85, 0.5, 0.6, 0.3, 0.5, "#3e6a86"]]:
				s.box(Vector3(k[0], k[1], k[2]), Vector3(k[3], k[4], k[5]), Models.fin(Color(str(k[6]))))
			for k in 7:
				s.box(Vector3(0.18 * (k % 3 - 1), 1.24 + 0.12 * (k % 2), -0.55 + 0.14 * k), Vector3(0.2, 0.2, 0.2), Models.fin(Color("#b8792e") if k % 2 == 0 else Color("#8a5a22")))
		"hotel_cradle":  # the place's own cradle (plac_powstancow.gd `_cradle`), its ropes left to a "link"; the men face -z, the wall
			s.box(Vector3(0.0, 0.06, 0.0), Vector3(4.4, 0.12, 0.8), Models.fin(Color("#4a4f55")))
			for z: float in [-0.38, 0.38]:
				s.box(Vector3(0.0, 0.55, z), Vector3(4.4, 0.4 if z > 0.0 else 0.1, 0.06), Models.fin(Color("#e0702c")))
				s.box(Vector3(0.0, 1.08, z), Vector3(4.4, 0.08, 0.07), Models.fin(Color("#e0702c")))
			for x: float in [-2.16, 2.16]:
				s.box(Vector3(x, 0.62, 0.0), Vector3(0.1, 1.1, 0.76), Models.fin(Color("#e0702c")))
			for x: float in [-1.0, 1.0]:
				s.box(Vector3(x, 0.5, 0.0), Vector3(0.34, 0.8, 0.28), Models.fin(Color("#2f4a6d")))
				s.box(Vector3(x, 1.2, 0.0), Vector3(0.46, 0.62, 0.32), Models.fin(Color("#f0c23a")))
				s.box(Vector3(x, 1.66, 0.0), Vector3(0.26, 0.28, 0.26), Models.fin(Color("#e2b48c")))
				s.box(Vector3(x, 1.84, 0.0), Vector3(0.34, 0.14, 0.34), Models.fin(Color("#f8f8f4")))
			s.box(Vector3(0.1, 0.3, 0.1), Vector3(0.34, 0.36, 0.34), Models.fin(Color("#3f86b8")))
		"roof_slab":  # a slab of snow as it slides off a cornice, 6 m long
			for k in 9:
				Winter._lump(s, Vector3(-2.8 + 0.7 * k, 0.15 * sin(k * 2.3), 0.25 * cos(k * 1.7)), 0.72 + 0.14 * sin(k * 3.1), Models.fin(Winter.SNOW))
		"roof_burst":  # the ring of powder it throws up where it lands
			for k in 14:
				var a := TAU * k / 14.0
				var r := 1.0 + 0.25 * sin(k * 2.7)
				Winter._lump(s, Vector3(cos(a) * r, 0.25 + 0.5 * absf(sin(k * 1.9)), sin(a) * r), 0.3 + 0.1 * sin(k * 1.3), Models.fin(Winter.SNOW))
		"roof_heap":
			for k: Array in [[0.0, 0.3, 0.0, 1.5], [1.5, 0.1, 0.3, 1.05], [-1.5, 0.1, -0.2, 1.1], [0.4, 0.1, 1.3, 1.0], [-0.5, 0.1, -1.3, 1.0], [2.4, 0.0, -0.3, 0.6], [-2.4, 0.0, 0.5, 0.65]]:
				Winter._lump(s, Vector3(k[0], k[1], k[2]), k[3], Models.fin(Winter.SNOW))
		"snow_lump": Winter._lump(s, Vector3(0.0, 0.3, 0.0), 0.5, Models.fin(Winter.SNOW))
		"camera_flash":  # a white star, bright at any hour
			for k in 3:
				for turn: float in [0.0, PI * 0.25]:
					var b := Basis([Vector3.UP, Vector3.RIGHT, Vector3.BACK][k], turn)
					for way: Vector3 in [Vector3.UP, Vector3.RIGHT, Vector3.BACK]:
						var a := b * way * (0.55 if turn == 0.0 else 0.34)
						var c := (b * way).cross(Vector3(0.37, 0.61, 0.7)).normalized() * 0.07
						var d := (b * way).cross(c).normalized() * 0.07
						for e: Vector3 in [c, d]:
							s.tri(-a, e, a, Models.fin(Color.WHITE, Models.LIT_SIGN), c.cross(d))
							s.tri(-a, -e, a, Models.fin(Color.WHITE, Models.LIT_SIGN), c.cross(d))
		"warning_tape":  # red and white, between two posts 5 m apart: "careful, snow from the roof"
			for x: float in [-2.5, 2.5]:
				s.box(Vector3(x, 0.55, 0.0), Vector3(0.09, 1.1, 0.09), Models.fin(Color("#d8342c")))
			for k in 10:
				s.box(Vector3(-2.25 + 0.5 * k, 0.95, 0.0), Vector3(0.5, 0.16, 0.05), Models.fin(Color("#d8342c") if k % 2 == 0 else Color("#f8f8f4")))
		"show_hotel_limo_body", "show_hotel_limo_wheels": _limousine(s, id.ends_with("wheels"))
		"show_hotel_limo_door": _limo_door(s)
		"hotel_door_guard": _door_guard(s)
		"hotel_deck": _deck(s)
		"hotel_record":
			_disc(s, Vector3.ZERO, Vector3.UP, 0.259, 0.044, INK, Color("#302948"))
			_disc(s, Vector3(0.0, 0.025, 0.0), Vector3.UP, 0.094, 0.012, CYAN, CYAN)
			s.box(Vector3(0.0, 0.025, -0.179), Vector3(0.052, 0.012, 0.12), Models.fin(CYAN, Models.LIT_SIGN))
		"hotel_headphones": _headphones(s)
		"hotel_speaker": _speaker(s)
		"hotel_speaker_pulse":
			for k: Array in [[0.63, 0.195], [1.36, 0.147]]:
				_ring(s, Vector3(0, k[0], 0), Vector3.RIGHT, Vector3.UP, k[1], 0.046, CYAN)
		"hotel_gong": _gong(s)
		"hotel_bowl": _bowl(s)
		"hotel_healer": _healer(s)
		"hotel_mallet":
			s.box(Vector3(0.0, 0.0, -0.31), Vector3(0.075, 0.075, 0.78), Models.fin(BRASS))
			Winter._lump(s, Vector3(0, 0, -0.74), 0.135, Models.fin(Color("#f3dbba")))
		"hotel_sound_ring":
			_ring(s, Vector3.ZERO, Vector3.RIGHT, Vector3.FORWARD, 1.0, 0.076, GOLD)
		"hotel_healing_mat":
			s.box(Vector3(0, 0.034, 0), Vector3(1.04, 0.068, 2.55), Models.fin(TEAL))
			for z: float in [-1.13, 1.13]:
				s.box(Vector3(0, 0.07, z), Vector3(1.02, 0.01, 0.09), Models.fin(Color("#96d8aa")))
		"photo_vest": _photo_vest(s)
		"hotel_snowman": _snowman(s)
		"snow_bucket": _bucket(s, Vector3(0.0, 1.0, -0.45))
		"carrot":
			var orange := Models.fin(Color("#ef7929"))
			var base: Array[Vector3] = [Vector3(-0.13, 0.16, 0.0), Vector3(0.13, 0.16, 0.0), Vector3(0.1, -0.12, 0.0), Vector3(-0.1, -0.12, 0.0)]
			for i in base.size():
				var a := base[i]
				var b := base[(i + 1) % base.size()]
				var tip := Vector3(0.0, -0.06, -0.68)
				s.tri(a, b, tip, orange, (b - a).cross(tip - a).normalized())
	return s.mesh()


## Split the stock 5.4 m limousine into unsprung wheels and sprung body.
## Clip the camera-side entry out of the stock facets, including the shell under the cabin.
static func _limousine(s: Models.Shape, wheels: bool) -> void:
	var car: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ShowCars.DIR + "limuzyna.json"))
	var inks: Dictionary = car["inks"]
	var body: Array = car["body"]
	if wheels:
		ShowCars._wheels(s, car["wheels"], body, inks)
		return
	var stock := Models.Shape.new()
	ShowCars._shell(stock, ShowCars._body_rings(body), Models.fin(LIMO_PAINT))
	ShowCars._shell(stock, ShowCars._cabin_rings(car["cabin"]), Models.fin(LIMO_PAINT))
	var shells := stock.pos.size()
	for mark: Dictionary in car["marks"]:
		var poly := PackedVector2Array()
		for p: Array in mark["p"]:
			poly.append(Vector2(p[0], p[1]))
		ShowCars._mark(stock, shells, mark["on"], poly, ShowCars._fin(inks, mark["ink"], mark.get("lamp", "")), ShowCars.LIFT * int(mark.get("up", 1)))
	for part: Dictionary in car["add"]:
		for side: float in ([1.0, -1.0] if part.get("mx", false) else [1.0]):
			ShowCars._add(stock, part, side, inks)

	# Each plane keeps a piece of the shell outside the aperture. The piece
	# left inside all five planes is the door hole.
	var cut := [Plane(Vector3.RIGHT, 0.43), Plane(Vector3.UP, DOOR_TOP),
		Plane(Vector3.DOWN, -DOOR_SILL), Plane(Vector3.BACK, DOOR_BACK),
		Plane(Vector3.FORWARD, -DOOR_FRONT)]
	for i in range(0, stock.pos.size(), 3):
		var inside := PackedVector3Array([stock.pos[i], stock.pos[i + 1], stock.pos[i + 2]])
		s._flat = stock.nrm[i]
		for plane: Plane in cut:
			var outside := _cut_polygon(inside, plane)
			for j in range(1, outside.size() - 1):
				s.tri(outside[0], outside[j], outside[j + 1], [stock.col[i], stock.uv[i]], stock.nrm[i])
			inside = _cut_polygon(inside, Plane(-plane.normal, -plane.d))
			if inside.size() < 3:
				break
	s._flat = Vector3.ZERO
	var cabin := Models.fin(Color("#090809"))
	var seat := Models.fin(Color("#231c24"))
	s.box(Vector3(-0.22, DOOR_SILL - 0.038, 0.67), Vector3(1.37, 0.076, 1.28), cabin)
	s.box(Vector3(0.42, 0.83, 0.68), Vector3(0.065, 1.03, 1.39), cabin)
	s.box(Vector3(0.16, 0.42, 0.68), Vector3(0.49, 0.19, 1.22), seat)
	s.box(Vector3(-0.91, DOOR_SILL, 0.68), Vector3(0.048, 0.045, 1.28), Models.fin(Color("#7f8792")))


static func _cut_polygon(poly: PackedVector3Array, plane: Plane) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var da := plane.distance_to(a)
		var db := plane.distance_to(b)
		if da >= 0.0:
			out.append(a)
		if (da < 0.0) != (db < 0.0):
			out.append(a.lerp(b, da / (da - db)))
	return out


## The hinge is the origin. The free edge points toward the tail in its closed position.
static func _limo_door(s: Models.Shape) -> void:
	var edge := DOOR_BACK - DOOR_FRONT
	var sill := DOOR_SILL
	var belt := 0.935
	var glass_top := DOOR_TOP
	var panel := Models.fin(LIMO_PAINT)
	var trim := Models.fin(Color("#b9c1c9"))
	var lining := Models.fin(Color("#543b3f"))
	for face: float in [-1.0, 1.0]:
		var dx := 0.037 if face > 0.0 else -0.006
		var normal := Vector3(face, 0, 0)
		var lower := Vector3(dx + 0.019, sill, 0)
		var shoulder := Vector3(dx + 0.091, belt, 0)
		var rear := Vector3.BACK * edge
		s.quad(lower, shoulder, shoulder + rear, lower + rear, panel if face < 0 else lining, normal)
		var top := Vector3(dx + 0.269, glass_top, 0.018)
		var top_rear := top + Vector3.BACK * (edge - 0.14)
		s.quad(shoulder, top, top_rear, shoulder + rear, Models.fin(Color("#48576a")), normal)
		_bar(s, shoulder, shoulder + rear, 0.046, trim)
		_bar(s, shoulder + rear, top_rear, 0.051, trim)
		_bar(s, top, top_rear, 0.04, trim)
		_bar(s, shoulder, top, 0.05, trim)
	s.box(Vector3(0.014, 0.485, edge * 0.5), Vector3(0.075, 0.025, edge), trim)
	s.box(Vector3(0.071, 0.77, edge - 0.23), Vector3(0.09, 0.065, 0.26), trim)


## The guard's right hand meets the inside of the open door's free edge.
static func _door_guard(s: Models.Shape) -> void:
	var coat := Models.fin(Color("#191c27"))
	var skin := Models.fin(Color("#b88b70"))
	var shoe := Models.fin(INK)
	for x: float in [-0.12, 0.12]:
		s.box(Vector3(x, 0.066, -0.055), Vector3(0.19, 0.132, 0.31), shoe)
		s.box(Vector3(x, 0.54, 0.01), Vector3(0.19, 0.86, 0.23), coat)
	s.box(Vector3(0, 1.19, 0), Vector3(0.45, 0.56, 0.31), coat)
	Winter._lump(s, Vector3(0, 1.64, -0.01), 0.159, skin)
	s.box(Vector3(0, 1.753, 0.014), Vector3(0.281, 0.096, 0.267), coat)
	s.box(Vector3(0, 1.367, -0.163), Vector3(0.09, 0.15, 0.023), Models.fin(LINEN))
	_bar(s, Vector3(0.225, 1.37, -0.012), Vector3(0.25, 1.17, -0.29), 0.15, coat)
	_bar(s, Vector3(0.25, 1.17, -0.29), Vector3(0.15, 1.02, -0.57), 0.126, coat)
	Winter._lump(s, Vector3(0.15, 1.015, -0.62), 0.074, skin)
	_bar(s, Vector3(-0.224, 1.35, 0), Vector3(-0.26, 0.95, -0.07), 0.148, coat)
	Winter._lump(s, Vector3(-0.26, 0.90, -0.08), 0.073, skin)


## Open decks and bright speaker cones read from the fixed, high camera.
static func _deck(s: Models.Shape) -> void:
	var metal := Models.fin(Color("#21304a"))
	var blue := Models.fin(CYAN, Models.LIT_SIGN)
	s.box(Vector3(0, 0.275, 0), Vector3(1.54, 0.55, 0.59), metal)
	s.box(Vector3(0, 0.555, 0), Vector3(1.63, 0.07, 0.64), Models.fin(Color("#5847a1")))
	s.box(Vector3(0, 0.395, -0.299), Vector3(1.53, 0.09, 0.024), blue)
	for x: float in [-0.105, 0.0, 0.105]:
		s.box(Vector3(x, 0.598, 0.08), Vector3(0.038, 0.025, 0.22), Models.fin(INK))
		s.box(Vector3(x, 0.626, x * 0.65), Vector3(0.062, 0.051, 0.044), Models.fin(LINEN))
	for x: float in [-0.69, 0.69]:
		_bar(s, Vector3(x, 0.65, 0.21), Vector3(x * 0.81, 0.65, -0.067), 0.025, Models.fin(LINEN))


static func _headphones(s: Models.Shape) -> void:
	var foam := Models.fin(INK)
	for side: float in [-1.0, 1.0]:
		s.box(Vector3(side * 0.329, 0.99, -0.53), Vector3(0.19, 0.39, 0.35), foam)
		_disc(s, Vector3(side * 0.455, 0.99, -0.53), Vector3.RIGHT * side, 0.169, 0.05, CYAN, Color("#654acd"))
	for i in 10:
		var a := PI * i / 10.0
		var b := PI * (i + 1) / 10.0
		_bar(s, Vector3(0.35 * cos(a), 1.04 + 0.33 * sin(a), -0.52),
			Vector3(0.35 * cos(b), 1.04 + 0.33 * sin(b), -0.52), 0.083, Models.fin(CYAN))


static func _speaker(s: Models.Shape) -> void:
	s.box(Vector3(0, 0.93, 0), Vector3(0.59, 1.86, 0.49), Models.fin(INK))
	s.box(Vector3(0, 0.93, -0.251), Vector3(0.5, 1.72, 0.04), Models.fin(Color("#332a50")))
	for k: Array in [[0.63, 0.22], [1.36, 0.17]]:
		_disc(s, Vector3(0, k[0], -0.29), Vector3.FORWARD, k[1], 0.027, Color("#6570a3"), Color("#181628"))
	s.box(Vector3(0, 1.72, -0.282), Vector3(0.18, 0.049, 0.035), Models.fin(CYAN, Models.LIT_SIGN))


static func _gong(s: Models.Shape) -> void:
	var timber := Models.fin(Color("#653c36"))
	for x: float in [-0.87, 0.87]:
		s.box(Vector3(x, 0.06, 0), Vector3(0.15, 0.12, 0.57), timber)
		s.box(Vector3(x, 1.105, 0), Vector3(0.10, 2.21, 0.11), timber)
	s.box(Vector3(0, 2.20, 0), Vector3(1.95, 0.12, 0.13), timber)
	for x: float in [-0.41, 0.41]:
		_bar(s, Vector3(x, 2.19, 0), Vector3(x, 1.81, -0.034), 0.029, Models.fin(BRASS))
	_disc(s, Vector3(0, 1.29, -0.085), Vector3.FORWARD, 0.717, 0.135, BRASS, GOLD)
	_disc(s, Vector3(0, 1.29, -0.119), Vector3.FORWARD, 0.23, 0.064, GOLD, Color("#fbe4a0"))


static func _bowl(s: Models.Shape) -> void:
	var gold := Models.fin(GOLD)
	var inner := Models.fin(BRASS)
	_disc(s, Vector3(0, 0.053, 0), Vector3.UP, 0.27, 0.053, TEAL, TEAL)
	for i in 16:
		var a := Vector3(cos(TAU * i / 16.0), 0, sin(TAU * i / 16.0))
		var b := Vector3(cos(TAU * (i + 1) / 16.0), 0, sin(TAU * (i + 1) / 16.0))
		var h := Vector3.UP * 0.278
		s.quad(a * 0.18 + Vector3.UP * 0.052, b * 0.18 + Vector3.UP * 0.052, b * 0.32 + h, a * 0.32 + h, gold, a + b)
		s.quad(a * 0.16 + Vector3.UP * 0.086, b * 0.16 + Vector3.UP * 0.086, b * 0.293 + h, a * 0.293 + h, inner, -a - b + Vector3.UP)
		s.quad(a * 0.293 + h, b * 0.293 + h, b * 0.32 + h, a * 0.32 + h, gold, Vector3.UP)
		s.tri(Vector3.UP * 0.086, a * 0.16 + Vector3.UP * 0.086, b * 0.16 + Vector3.UP * 0.086, inner, Vector3.UP)


static func _healer(s: Models.Shape) -> void:
	var robe := Models.fin(Color("#245a58"))
	var sash := Models.fin(Color("#deb358"))
	var skin := Models.fin(Color("#c89772"))
	for x: float in [-0.125, 0.125]:
		s.box(Vector3(x, 0.064, -0.058), Vector3(0.21, 0.128, 0.31), robe)
	s.box(Vector3(0, 0.51, 0), Vector3(0.48, 0.84, 0.36), robe)
	s.box(Vector3(0, 1.06, 0), Vector3(0.44, 0.52, 0.31), robe)
	s.box(Vector3(0, 0.93, 0), Vector3(0.47, 0.142, 0.367), sash)
	Winter._lump(s, Vector3(0, 1.47, -0.022), 0.16, skin)
	s.box(Vector3(0, 1.59, -0.002), Vector3(0.295, 0.14, 0.28), robe)
	_bar(s, Vector3(0.20, 1.20, 0), Vector3(0.26, 1.04, -0.16), 0.15, robe)
	_bar(s, Vector3(0.26, 1.04, -0.16), Vector3(0.15, 1.18, -0.33), 0.14, robe)
	Winter._lump(s, Vector3(0.15, 1.18, -0.33), 0.087, skin)
	_bar(s, Vector3(-0.19, 1.19, 0), Vector3(-0.26, 0.87, -0.02), 0.16, robe)


static func _bar(s: Models.Shape, a: Vector3, b: Vector3, width: float, finish: Array) -> void:
	var axis := (b - a).normalized()
	var up := Vector3.UP if absf(axis.y) < 0.97 else Vector3.RIGHT
	s.xform = Transform3D(Basis.looking_at(axis, up), (a + b) * 0.5)
	s.box(Vector3.ZERO, Vector3(width, width, a.distance_to(b)), finish, true)
	s.xform = Transform3D.IDENTITY


static func _disc(s: Models.Shape, at: Vector3, normal: Vector3, radius: float, deep: float, rim: Color, face: Color) -> void:
	var u := normal.cross(Vector3.RIGHT).normalized() if absf(normal.x) < 0.9 else Vector3.UP
	var v := normal.cross(u)
	for i in 24:
		var a := u * cos(TAU * i / 24.0) + v * sin(TAU * i / 24.0)
		var b := u * cos(TAU * (i + 1) / 24.0) + v * sin(TAU * (i + 1) / 24.0)
		var p := at + a * radius
		var q := at + b * radius
		var r := at + a * radius * 0.84
		var t := at + b * radius * 0.84
		s.quad(p - normal * deep, q - normal * deep, q, p, Models.fin(rim), a + b)
		s.quad(p, q, t, r, Models.fin(rim), normal)
		s.tri(at, r, t, Models.fin(face), normal)
		s.tri(at - normal * deep, p - normal * deep, q - normal * deep, Models.fin(rim), -normal)


static func _ring(s: Models.Shape, at: Vector3, u: Vector3, v: Vector3, radius: float, width: float, colour: Color) -> void:
	var light := Models.fin(colour, Models.LIT_SIGN)
	var normal := u.cross(v)
	for i in 28:
		var a := u * cos(TAU * i / 28.0) + v * sin(TAU * i / 28.0)
		var b := u * cos(TAU * (i + 1) / 28.0) + v * sin(TAU * (i + 1) / 28.0)
		s.quad(at + a * radius, at + b * radius, at + b * (radius - width), at + a * (radius - width), light, normal)
		if absf(normal.y) < 0.5:
			s.quad(at + a * radius, at + b * radius, at + b * (radius - width), at + a * (radius - width), light, -normal)


## An orange work vest over the existing photographer's body.
static func _photo_vest(s: Models.Shape) -> void:
	var orange := Models.fin(Color("#e8741e"))
	s.box(Vector3(0.0, 1.13, 0.0), Vector3(0.47, 0.51, 0.29), orange)
	s.box(Vector3(0.0, 1.01, 0.0), Vector3(0.475, 0.055, 0.295), Models.fin(LINEN))
	for x: float in [-0.257, 0.257]:
		s.box(Vector3(x, 1.42, -0.11), Vector3(0.13, 0.14, 0.27), orange)


## The winter snowman with a zinc bucket and a nose the piglet can put on separately.
static func _snowman(s: Models.Shape) -> void:
	var winter := Models.Shape.new()
	Winter._snowman(winter)
	var nose: Color = Models.fin(Color("#f08a2c"))[0]
	var hat: Color = Models.fin(Color("#26282e"))[0]
	for i in range(0, winter.pos.size(), 3):
		var colour := winter.col[i]
		if colour == nose or colour == hat:
			continue
		s.tri(winter.pos[i], winter.pos[i + 1], winter.pos[i + 2], [colour, winter.uv[i]], winter.nrm[i])
	_bucket(s, Vector3(0.0, 2.7, 0.0))


## A tapered galvanised bucket worn upside down by the snowman and the star.
static func _bucket(s: Models.Shape, foot: Vector3) -> void:
	var zinc := Models.fin(Color("#7e9cae"))
	var rim := Models.fin(Color("#d0dde2"))
	for i in 8:
		var a := Vector3(cos(TAU * i / 8.0), 0.0, sin(TAU * i / 8.0))
		var b := Vector3(cos(TAU * (i + 1) / 8.0), 0.0, sin(TAU * (i + 1) / 8.0))
		var top := foot + Vector3.UP * 0.4
		var normal := (a + b).normalized()
		s.quad(foot + a * 0.27, foot + b * 0.27, top + b * 0.21, top + a * 0.21, zinc, normal)
		s.quad(foot + a * 0.28, foot + b * 0.28, foot + b * 0.28 + Vector3.UP * 0.05, foot + a * 0.28 + Vector3.UP * 0.05, rim, normal)
		s.tri(top, top + a * 0.21, top + b * 0.21, zinc, Vector3.UP)
