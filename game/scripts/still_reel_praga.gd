extends RefCounted
## The figures and props of Dworzec Wileński's two reels (still_reel.gd; F 2027-01-01): Praga's lads in striped
## tracksuits squatting on their heels, two scruffy regulars fighting over a kebab, riders for the boars and what they
## all bring along. Videos only.

const Models := preload("res://scripts/models.gd")
const RiderModels := preload("res://scripts/rider_models.gd")
const Winter := preload("res://scripts/still_reel_winter.gd")
const Body := RiderModels.Body
const PixelFont := preload("res://scripts/pixel_font.gd")

const IDS := ["lad_black", "lad_navy", "lad_red", "lad_grey", "lad_winter", "regular_olive", "regular_steel", "rider_yellow", "rider_blue", "rider_red", "rider_winter",
		"lad_cap", "boombox", "husks", "kebab", "dust", "star_pop", "bottle", "accordion", "drum", "snow_lad",
		"kebab_stand"]
const WHITE := Color("#f4f3ee")
const INK := Color("#17181c")
const SKIN := Color("#d9a47b")
const GOLD := Color("#e8b63a")


static func mesh(id: String) -> ArrayMesh:
	var b := Body.new()
	var s := b.s
	match id:
		"lad_black": _squat(b, Color("#1f2126"), WHITE, Color("#2c2e34"), false)
		"lad_navy": _squat(b, Color("#1f3f77"), WHITE, Color("#101318"), false)
		"lad_red": _squat(b, Color("#b3252d"), WHITE, Color("#7d1a20"), false)
		"lad_grey": _squat(b, Color("#8b9098"), INK, Color("#33363d"), false)
		"lad_winter": _squat(b, Color("#25272d"), WHITE, Color("#1b5f3a"), true)
		"regular_olive": _regular(b, Color("#6b5b3e"), Color("#3f4a3a"), Color("#9a3b32"))
		"regular_steel": _regular(b, Color("#4d5f73"), Color("#4a3a2c"), Color("#c7a24a"))
		"rider_yellow": _rider(b, Color("#e2b43b"), Color("#33424f"), false)
		"rider_blue": _rider(b, Color("#3f73a8"), Color("#26292f"), false)
		"rider_red": _rider(b, Color("#d8563e"), Color("#3a4a63"), false)
		"rider_winter": _rider(b, Color("#c8202a"), Color("#26292f"), true)
		"lad_cap":  # a flat tracksuit cap and a gold chain, on a boar's own measures (facing -z)
			s.box(Vector3(0.0, 1.14, -0.5), Vector3(0.46, 0.13, 0.46), Models.fin(INK))
			s.box(Vector3(0.0, 1.1, -0.8), Vector3(0.36, 0.04, 0.24), Models.fin(INK))
			s.box(Vector3(0.0, 1.14, -0.735), Vector3(0.14, 0.07, 0.02), Models.fin(WHITE))
			for k in 12:
				var a := TAU * k / 12.0
				s.box(Vector3(0.36 * cos(a), 0.68 + 0.4 * sin(a), -0.33 - 0.05 * sin(a)), Vector3(0.12, 0.12, 0.09), Models.fin(GOLD))
		"boombox":
			s.box(Vector3(0.0, 0.27, 0.0), Vector3(0.95, 0.5, 0.3), Models.fin(Color("#2b2d33")))
			for x: float in [-0.27, 0.27]:
				s.box(Vector3(x, 0.25, -0.16), Vector3(0.34, 0.34, 0.03), Models.fin(Color("#c9ccd2")))
				s.box(Vector3(x, 0.25, -0.18), Vector3(0.18, 0.18, 0.03), Models.fin(INK))
			s.box(Vector3(0.0, 0.44, -0.17), Vector3(0.14, 0.07, 0.02), Models.fin(Color("#e0452f")))
			s.box(Vector3(0.0, 0.6, 0.0), Vector3(0.7, 0.06, 0.07), Models.fin(Color("#c9ccd2")))
		"husks":  # sunflower shells all round them
			for k in 46:
				var a := k * 2.39996
				var r := 0.16 * sqrt(float(k))
				s.box(Vector3(r * cos(a), 0.015, r * sin(a)), Vector3(0.09, 0.02, 0.05), Models.fin(Color("#33302a") if k % 3 else Color("#d9d0b8")))
		"kebab":  # a roll in paper, big enough to be fought over
			s.box(Vector3(0.0, 0.0, 0.0), Vector3(0.24, 0.52, 0.24), Models.fin(Color("#f1ece0")))
			s.box(Vector3(0.0, 0.33, 0.0), Vector3(0.28, 0.2, 0.28), Models.fin(Color("#c98a45")))
			s.box(Vector3(0.05, 0.45, -0.03), Vector3(0.14, 0.09, 0.14), Models.fin(Color("#4f9a3f")))
			s.box(Vector3(-0.07, 0.45, 0.05), Vector3(0.11, 0.08, 0.11), Models.fin(Color("#d8432f")))
		"dust":  # one puff of a scuffle's cloud
			for k: Array in [[0.0, 0.3, 0.0, 0.46], [0.36, 0.18, 0.1, 0.3], [-0.34, 0.2, -0.06, 0.32], [0.05, 0.58, -0.12, 0.28]]:
				Winter._lump(s, Vector3(k[0], k[1], k[2]), k[3], Models.fin(Color("#ded8ca")))
		"star_pop":  # the comic star over a head that has met something
			for a in 4:
				var d := Vector3(cos(a * PI * 0.25), sin(a * PI * 0.25), 0.0)
				s.box(Vector3(0.0, 0.0, -0.005 * a), Vector3(0.1, 0.1, 0.08), Models.fin(GOLD))
				for e: float in [-1.0, 1.0]:
					s.box(d * 0.16 * e, Vector3(0.12, 0.12, 0.08), Models.fin(GOLD))
		"bottle":
			s.box(Vector3(0.0, 0.17, 0.0), Vector3(0.13, 0.34, 0.13), Models.fin(Color("#2f6b45")))
			s.box(Vector3(0.0, 0.41, 0.0), Vector3(0.06, 0.16, 0.06), Models.fin(Color("#2f6b45")))
		"accordion":  # held at the chest of a walker (y at his own height)
			s.box(Vector3(-0.2, 1.22, -0.3), Vector3(0.14, 0.46, 0.22), Models.fin(Color("#a11d28")))
			s.box(Vector3(0.2, 1.22, -0.3), Vector3(0.14, 0.46, 0.22), Models.fin(Color("#a11d28")))
			for k in 4:
				s.box(Vector3(-0.09 + 0.06 * k, 1.22, -0.3), Vector3(0.035, 0.4, 0.2), Models.fin(INK if k % 2 else WHITE))
		"drum":
			s.box(Vector3(0.0, 0.95, -0.45), Vector3(0.62, 0.62, 0.34), Models.fin(Color("#b3252d")))
			s.box(Vector3(0.0, 0.95, -0.63), Vector3(0.52, 0.52, 0.03), Models.fin(WHITE))
		"snow_lad":  # a snowman squatting like the lads, in their cap and stripes
			var snow := Models.fin(Color("#f6f8fb"))
			Winter._lump(s, Vector3(0.0, 0.45, 0.06), 0.46, snow)
			Winter._lump(s, Vector3(0.0, 0.98, -0.04), 0.32, snow)
			Winter._lump(s, Vector3(0.0, 1.38, -0.08), 0.23, snow)
			for x: float in [-0.3, 0.3]:
				Winter._lump(s, Vector3(x, 0.62, -0.34), 0.17, snow)
				s.box(Vector3(x * 1.45, 0.8, -0.1), Vector3(0.07, 0.6, 0.07), Models.fin(Color("#5a4330")))
			for x: float in [-0.09, 0.09]:
				s.box(Vector3(x, 1.42, -0.31), Vector3(0.06, 0.06, 0.04), Models.fin(INK))
			s.box(Vector3(0.0, 1.35, -0.36), Vector3(0.07, 0.07, 0.18), Models.fin(Color("#e8741e")))
			s.box(Vector3(0.0, 1.6, -0.08), Vector3(0.4, 0.14, 0.4), Models.fin(INK))
			s.box(Vector3(0.0, 1.56, -0.33), Vector3(0.32, 0.04, 0.2), Models.fin(INK))
			for k in 3:
				s.box(Vector3(0.0, 0.8 + 0.15 * k, -0.37 + 0.02 * k), Vector3(0.44, 0.05, 0.04), Models.fin(INK))
		"kebab_stand": _stand_round_the_lift(s)
		_:
			push_error("still_reel_praga: no mesh " + id)
	return s.mesh()


## A kebab stand built round the square's lift house (2.7 x 4.1 x 3.2 m): what the two regulars fight outside.
static func _stand_round_the_lift(s: Models.Shape) -> void:
	var wall := Color("#b3252d")
	s.box(Vector3(0.0, 2.15, 0.0), Vector3(3.34, 4.5, 2.84), Models.fin(wall))
	s.box(Vector3(0.0, 4.48, 0.0), Vector3(3.6, 0.18, 3.1), Models.fin(WHITE))
	s.box(Vector3(0.0, 1.55, -1.44), Vector3(2.4, 1.3, 0.04), Models.fin(Color("#3a2a20")))
	s.box(Vector3(0.0, 0.85, -1.52), Vector3(2.7, 0.14, 0.3), Models.fin(WHITE))
	for k in 8:
		s.box(Vector3(-1.4 + 0.4 * k, 2.42, -1.68), Vector3(0.4, 0.14, 0.6), Models.fin(WHITE if k % 2 else Color("#e0452f")))
	# the meat on its spit, behind the window
	s.box(Vector3(0.55, 1.55, -1.47), Vector3(0.42, 0.9, 0.06), Models.fin(Color("#b0652f")))
	for turn in 3:
		var side := Transform3D(Basis(Vector3.UP, [0.0, PI * 0.5, -PI * 0.5][turn]), Vector3.ZERO)
		var out: float = 1.44 if turn == 0 else 1.69
		var keep := s.xform
		s.xform = keep * side
		s.box(Vector3(0.0, 3.45, -out - 0.02), Vector3(2.6, 1.0, 0.04), Models.fin(INK))
		var px := 0.12
		var wide := PixelFont.width("KEBAB")
		for r: Rect2i in PixelFont.rects("KEBAB"):
			# read from outside: the text runs from +x to -x
			s.box(Vector3((wide * 0.5 - r.position.x - r.size.x * 0.5) * px, 3.45 - (r.position.y + r.size.y * 0.5 - 4.0) * px, -out - 0.06),
					Vector3(r.size.x * px, r.size.y * px, 0.03), Models.fin(GOLD))
		s.xform = keep


## Three white stripes along a limb, as one bar laid beside it.
static func _stripe(b: Body, a: Vector3, c: Vector3, off: Vector3, colour: Color) -> void:
	var d := c - a
	if d.length() < 0.02:
		return
	var up := Vector3.UP if absf(d.normalized().y) < 0.95 else Vector3.RIGHT
	var xf := Transform3D(Basis.looking_at(d.normalized(), up), (a + c) * 0.5 + off)
	b.block(xf, Vector3.ZERO, Vector3(0.045, 0.045, d.length()), Models.fin(colour))


## A man squatting on his heels, forearms on his knees: the Praga way of waiting.
static func _squat(b: Body, top_colour: Color, stripe: Color, cap: Color, winter: bool) -> void:
	var cloth := Models.fin(top_colour)
	var skin := Models.fin(SKIN)
	var shoe := Models.fin(WHITE)
	var hips := Vector3(0.0, 0.42, 0.22)
	var pelvis := Transform3D(Basis.IDENTITY, hips)
	var chest := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-16.0)), hips)
	for side: float in [1.0, -1.0]:
		var hip := pelvis * Vector3(side * 0.11, -0.02, 0.0)
		var foot := Vector3(side * 0.22, 0.105, 0.02)
		var knee := Vector3(side * 0.3, 0.56, -0.24)
		RiderModels._leg(b, hip, knee, foot, cloth, cloth, 1.2)
		RiderModels._shoe(b, foot, 0.0, shoe)
		_stripe(b, hip, knee, Vector3(side * 0.1, 0.04, 0.0), stripe)
		_stripe(b, knee, foot, Vector3(side * 0.09, 0.0, 0.0), stripe)
		var sh := chest * Vector3(side * 0.24, 0.42, 0.0)
		var hand := Vector3(side * 0.1, 0.62, -0.48)
		var el := Vector3(side * 0.34, 0.62, -0.2)
		RiderModels._arm(b, sh, el, hand, cloth, 0.98, cloth, skin)
		_stripe(b, sh, el, Vector3(side * 0.09, 0.03, 0.0), stripe)
		_stripe(b, el, hand, Vector3(side * 0.07, 0.04, 0.0), stripe)
	RiderModels._pelvis(b, pelvis, cloth)
	b.prism(chest, RiderModels._trunk(0.52, 1.18 if winter else 1.0, -0.08), cloth, 0.3)
	b.block(chest, Vector3(0.0, 0.3, -0.17), Vector3(0.05, 0.36, 0.03), Models.fin(stripe))
	var head := Transform3D(Basis.IDENTITY, chest * Vector3(0.0, 0.52, 0.0))
	var top := RiderModels.skull(head)
	RiderModels._head(b, head, skin)
	if winter:
		RiderModels._beanie(b, RiderModels.over(top, 0.0), Models.fin(cap))
	else:
		RiderModels._cap(b, RiderModels.over(top, 0.0), Models.fin(cap))


## A scruffy regular: a long coat, a woolly hat, a beard. Standing; the scuffle is his lean and his way.
static func _regular(b: Body, coat_colour: Color, legs: Color, hat: Color) -> void:
	var coat := Models.fin(coat_colour)
	var skin := Models.fin(SKIN)
	var hips := Vector3(0.0, 0.94, 0.0)
	var chest := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-12.0)), hips)
	for side: float in [1.0, -1.0]:
		var hip := hips + Vector3(side * 0.1, -0.02, 0.0)
		var foot := Vector3(side * 0.2, 0.105, -0.14 * side)
		var knee := RiderModels._joint(hip, foot, RiderModels.THIGH, RiderModels.SHIN, Vector3(0, 0, -1))
		RiderModels._leg(b, hip, knee, foot, Models.fin(legs), Models.fin(legs), 1.2)
		RiderModels._shoe(b, foot, 0.0, Models.fin(Color("#3a2b20")))
		var sh := chest * Vector3(side * 0.25, 0.42, 0.0)
		var hand := Vector3(side * 0.22, 1.5 + 0.12 * side, -0.52)
		var el := RiderModels._joint(sh, hand, RiderModels.UPPER, RiderModels.FORE, Vector3(side, -0.5, 0.2))
		RiderModels._arm(b, sh, el, hand, coat, 0.98, coat, skin, 1.2)
	b.prism(chest, RiderModels._trunk(0.54, 1.35, -0.08), coat, 0.3)
	b.prism(Transform3D(Basis.IDENTITY, hips), [[-0.42, 0.0, 0.0], [-0.42, 0.27, 0.2], [0.06, 0.22, 0.17]], coat, 0.3)
	var head := Transform3D(Basis.IDENTITY, chest * Vector3(0.0, 0.52, 0.0))
	var top := RiderModels.skull(head)
	RiderModels._head(b, head, skin)
	b.block(top, Vector3(0.0, 0.1, -0.09), Vector3(0.15, 0.1, 0.07), Models.fin(Color("#8d877e")))
	RiderModels._beanie(b, RiderModels.over(top, 0.0), Models.fin(hat))


## Astride a boar: the seat at y 1.45, knees forward and out, one arm high.
static func _rider(b: Body, top_colour: Color, legs: Color, winter: bool) -> void:
	var cloth := Models.fin(top_colour)
	var skin := Models.fin(SKIN)
	var hips := Vector3(0.0, 1.78, 0.12)
	var chest := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-8.0)), hips)
	for side: float in [1.0, -1.0]:
		var hip := hips + Vector3(side * 0.12, -0.02, 0.0)
		var knee := hips + Vector3(side * 0.46, -0.12, -0.3)
		var foot := hips + Vector3(side * 0.52, -0.55, -0.22)
		RiderModels._leg(b, hip, knee, foot, Models.fin(legs), Models.fin(legs), 1.15)
		RiderModels._shoe(b, foot, 0.0, Models.fin(WHITE))
		var sh := chest * Vector3(side * 0.24, 0.42, 0.0)
		var hand := hips + (Vector3(0.82, 0.86, -0.05) if side > 0.0 else Vector3(-0.14, 0.22, -0.5))
		var el := RiderModels._joint(sh, hand, RiderModels.UPPER, RiderModels.FORE, Vector3(side, -0.6, 0.3))
		RiderModels._arm(b, sh, el, hand, cloth, 0.98, cloth, skin)
	RiderModels._pelvis(b, Transform3D(Basis.IDENTITY, hips), Models.fin(legs))
	b.prism(chest, RiderModels._trunk(0.52, 1.2 if winter else 1.05, -0.08), cloth, 0.3)
	var head := Transform3D(Basis.IDENTITY, chest * Vector3(0.0, 0.52, 0.0))
	var top := RiderModels.skull(head)
	RiderModels._head(b, head, skin)
	if winter:
		RiderModels._beanie(b, RiderModels.over(top, 0.0), Models.fin(WHITE))
	else:
		RiderModels._hair(b, top, Models.fin(RiderModels.BROWN))
