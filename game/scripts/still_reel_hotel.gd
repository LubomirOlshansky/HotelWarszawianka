extends RefCounted
## The props of Hotel Warszawa's two reels (still_reel.gd): what a star brings along when it checks in (sunglasses, a
## gold luggage cart), the window cleaners' cradle that moves, and the winter's roof snow that comes down on the carpet.

const Models := preload("res://scripts/models.gd")
const Winter := preload("res://scripts/still_reel_winter.gd")
const IDS := ["star_shades", "star_chain", "star_hat", "luggage_cart", "hotel_cradle", "roof_slab", "roof_burst", "roof_heap", "snow_lump", "warning_tape", "camera_flash",
		"hotel_bed", "pillow", "spa_lounger", "masseur", "champagne_waiter", "champagne", "champagne_cork", "foam_drop", "photo_vest", "hotel_snowman", "snow_bucket", "carrot"]
const GOLD := Color("#e0b24a")
const INK := Color("#121216")
const LINEN := Color("#fff8e9")
const RED := Color("#ac2737")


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
		"hotel_bed": _bed(s)
		"pillow":
			s.box(Vector3.ZERO, Vector3(0.78, 0.14, 0.54), Models.fin(LINEN), true)
			s.box(Vector3.ZERO, Vector3(0.65, 0.29, 0.44), Models.fin(LINEN), true)
		"spa_lounger": _lounger(s)
		"masseur": _attendant(s, true)
		"champagne_waiter": _attendant(s, false)
		"champagne":
			s.box(Vector3(0.0, 0.22, 0.0), Vector3(0.24, 0.44, 0.24), Models.fin(Color("#245443")), true)
			s.box(Vector3(0.0, 0.23, 0.0), Vector3(0.25, 0.16, 0.25), Models.fin(LINEN))
			s.box(Vector3(0.0, 0.48, 0.0), Vector3(0.13, 0.17, 0.13), Models.fin(GOLD))
		"champagne_cork":
			s.box(Vector3.ZERO, Vector3(0.16, 0.16, 0.16), Models.fin(Color("#ce9a5b")), true)
		"foam_drop":
			Winter._lump(s, Vector3.ZERO, 0.17, Models.fin(LINEN))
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


## A white mattress with a red throw over its foot. The gold headboard is at +z.
static func _bed(s: Models.Shape) -> void:
	for x: float in [-0.87, 0.87]:
		for z: float in [-0.93, 0.93]:
			s.box(Vector3(x, 0.19, z), Vector3(0.1, 0.38, 0.1), Models.fin(GOLD))
	s.box(Vector3(0.0, 0.35, 0.0), Vector3(2.02, 0.15, 2.1), Models.fin(GOLD))
	s.box(Vector3(0.0, 0.55, 0.0), Vector3(1.98, 0.27, 2.06), Models.fin(LINEN))
	s.box(Vector3(0.0, 0.67, -0.65), Vector3(2.0, 0.12, 0.78), Models.fin(RED))
	s.box(Vector3(0.0, 0.48, -1.04), Vector3(1.98, 0.4, 0.06), Models.fin(RED))
	s.box(Vector3(0.0, 0.95, 1.0), Vector3(2.04, 0.85, 0.13), Models.fin(GOLD))
	s.box(Vector3(0.0, 1.39, 1.0), Vector3(2.14, 0.12, 0.18), Models.fin(GOLD))


## A low, flat spa lounger with a thicker pad under the head at -z.
static func _lounger(s: Models.Shape) -> void:
	for z: float in [-1.02, 1.02]:
		s.box(Vector3(0.0, 0.16, z), Vector3(1.14, 0.32, 0.15), Models.fin(GOLD))
	s.box(Vector3(0.0, 0.32, 0.0), Vector3(1.21, 0.16, 2.44), Models.fin(Color("#772638")))
	s.box(Vector3(0.0, 0.47, 0.0), Vector3(1.19, 0.19, 2.43), Models.fin(RED))
	s.box(Vector3(0.0, 0.56, -1.0), Vector3(1.18, 0.12, 0.44), Models.fin(Color("#c13949")))


## Two standing attendants facing -z. The masseur reaches down with both hands.
## The waiter's forward hand grips the separate bottle so its cork can fly away.
static func _attendant(s: Models.Shape, massage: bool) -> void:
	var white := Models.fin(LINEN)
	var dark := Models.fin(INK)
	var skin := Models.fin(Color("#d8a782"))
	for x: float in [-0.12, 0.12]:
		s.box(Vector3(x, 0.1, -0.06), Vector3(0.18, 0.2, 0.32), white if massage else dark)
		s.box(Vector3(x, 0.52, 0.0), Vector3(0.19, 0.82, 0.24), white if massage else dark)
	s.box(Vector3(0.0, 1.17, 0.0), Vector3(0.46, 0.61, 0.32), white)
	s.box(Vector3(0.0, 1.63, 0.0), Vector3(0.28, 0.32, 0.28), skin)
	s.box(Vector3(0.0, 1.79, 0.03), Vector3(0.29, 0.1, 0.29), dark)
	if massage:
		for x: float in [-0.25, 0.25]:
			s.box(Vector3(x, 1.27, -0.24), Vector3(0.15, 0.16, 0.56), white)
			s.box(Vector3(x, 1.13, -0.49), Vector3(0.14, 0.35, 0.17), white)
			s.box(Vector3(x, 0.97, -0.61), Vector3(0.14, 0.16, 0.24), skin)
	else:
		s.box(Vector3(0.0, 1.39, -0.17), Vector3(0.19, 0.08, 0.04), dark)
	s.box(Vector3(0.28, 1.13, 0.0), Vector3(0.14, 0.49, 0.16), white)
	s.box(Vector3(-0.25, 1.22, -0.22), Vector3(0.14, 0.16, 0.46), white)
	s.box(Vector3(-0.25, 1.22, -0.45), Vector3(0.16, 0.15, 0.15), skin)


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
