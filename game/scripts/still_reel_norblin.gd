extends RefCounted
## The people of Fabryka Norblina's two still-shot reels (still_reel.gd), both from what really happens in its passage: in
## summer the open-air salsa Sundays (June to September 2026, 12:00 to 15:00, free lessons first), stretched into a conga
## that goes round the whole crossing; in December the evening gospel concerts, stretched into a choir with lanterns that
## walks out singing. Videos only, like the rig itself (F 2026-12-24: every frame gets a summer and a winter reel).
##
## A figure faces -z with the ground at y 0. PAINT parts take the mover's own "paint". A pair "_a" and "_b" makes a step.

const Models := preload("res://scripts/models.gd")
const Square := preload("res://scripts/still_reel_square.gd")
const IDS := ["conga_a", "conga_b", "conga_lady_a", "conga_lady_b", "conga_hat_a", "conga_hat_b", "conga_lead_a", "conga_lead_b", "gospel", "gospel_lead"]

const SKINS: Array[Color] = [Color("#e2b48c"), Color("#b9794f")]
const STRAW := Color("#f0d48a")
const HAIR := Color("#2c1c16")
const GOLD := Color("#ffc52e")
const WHITE := Color("#f8f8f4")
const LAMP := Color("#ffb648")


static func mesh(id: String) -> ArrayMesh:
	var s := Models.Shape.new()
	var way := 1.0 if id.ends_with("_a") else -1.0
	var who := id.trim_suffix("_a").trim_suffix("_b")
	if who.begins_with("conga"):
		_conga(s, who, way)
	else:
		_singer(s, who == "gospel_lead")
	return s.mesh()


## One of the conga: hips out to one side, the free leg kicked to the other, both hands on whoever is ahead.
static func _conga(s: Models.Shape, who: String, way: float) -> void:
	var lady := who == "conga_lady"
	var skin := SKINS[1] if who == "conga_hat" else SKINS[0]
	var hip := Vector3(0.12 * way, 0.9, 0.0)
	Square._leaning(s, hip + Vector3(-0.1 * way, 0.0, 0.0), Vector3(-0.08 * way, 0.02, 0.0), 0.19, skin if lady else WHITE)
	Square._leaning(s, hip + Vector3(0.1 * way, 0.0, 0.0), Vector3(0.62 * way, 0.3, -0.12), 0.19, skin if lady else WHITE)
	if lady:  # a wide skirt that swings to the kick
		for k: Array in [[0.98, 0.5, 0.0], [0.82, 0.78, 0.05], [0.64, 1.04, 0.12]]:
			s.box(Vector3((0.12 + k[2]) * way, k[0], 0.0), Vector3(k[1], 0.17, k[1] * 0.86), Models.fin(Color.WHITE, Models.PAINT))
	Square._leaning(s, hip, Vector3(-0.04 * way, 1.48, 0.0), 0.42, Color.WHITE, Models.PAINT)
	var head := Vector3(-0.1 * way, 1.66, 0.0)
	s.box(head, Vector3(0.27, 0.28, 0.27), Models.fin(skin))
	match who:
		"conga_hat", "conga_lead":
			s.box(head + Vector3(0.0, 0.15, 0.0), Vector3(0.62, 0.06, 0.62), Models.fin(STRAW))
			s.box(head + Vector3(0.0, 0.25, 0.0), Vector3(0.34, 0.16, 0.34), Models.fin(STRAW))
		"conga_lady":
			s.box(head + Vector3(0.0, 0.12, 0.05), Vector3(0.34, 0.16, 0.36), Models.fin(HAIR))
			s.box(head + Vector3(0.0, -0.12, 0.2), Vector3(0.3, 0.5, 0.12), Models.fin(HAIR))
			s.box(head + Vector3(0.16, 0.16, 0.0), Vector3.ONE * 0.17, Models.fin(Color("#ff3d6e")))
		_:
			s.box(head + Vector3(0.0, 0.15, 0.02), Vector3(0.31, 0.12, 0.31), Models.fin(HAIR))
	for x: float in [-0.24, 0.24]:
		if who == "conga_lead":  # nobody ahead: both arms up, a maraca in each hand
			var hand := Vector3(x * 2.3 - 0.1 * way, 2.2 + 0.14 * way * signf(x), -0.1)
			Square._leaning(s, Vector3(x, 1.42, 0.0), hand, 0.12, skin)
			s.box(hand + Vector3(0.0, 0.16, 0.0), Vector3(0.26, 0.32, 0.26), Models.fin(Color("#ff3d2e")))
		else:
			Square._leaning(s, Vector3(x - 0.04 * way, 1.42, 0.0), Vector3(x - 0.04 * way, 1.46, -0.72), 0.12, skin)


## A chorister in a long robe (PAINT) with a golden stole, a lit lantern held out; whoever leads holds a taller one high.
static func _singer(s: Models.Shape, leads: bool) -> void:
	for k: Array in [[0.22, 0.74], [0.6, 0.64], [0.98, 0.54], [1.3, 0.5]]:
		s.box(Vector3(0.0, k[0], 0.0), Vector3(k[1], 0.4, k[1] * 0.72), Models.fin(Color.WHITE, Models.PAINT))
	for x: float in [-0.13, 0.13]:
		s.box(Vector3(x, 1.1, -0.21), Vector3(0.1, 0.8, 0.05), Models.fin(GOLD))
	s.box(Vector3(0.0, 1.5, 0.0), Vector3(0.52, 0.09, 0.4), Models.fin(GOLD))
	s.box(Vector3(0.0, 1.68, 0.0), Vector3(0.26, 0.28, 0.26), Models.fin(SKINS[1] if leads else SKINS[0]))
	s.box(Vector3(0.0, 1.83, 0.03), Vector3(0.31, 0.12, 0.31), Models.fin(HAIR))
	var hand := Vector3(0.2, 2.25, -0.35) if leads else Vector3(0.0, 1.2, -0.62)
	for x: float in [-0.24, 0.24]:
		Square._leaning(s, Vector3(x, 1.4, -0.05), hand, 0.14, Color.WHITE, Models.PAINT)
	s.box(hand + Vector3(0.0, 0.12, 0.0), Vector3.ONE * (0.44 if leads else 0.3), Models.fin(LAMP, Models.LIT_SIGN))
	s.box(hand + Vector3(0.0, 0.4 if leads else 0.3, 0.0), Vector3(0.2, 0.07, 0.2), Models.fin(HAIR))
