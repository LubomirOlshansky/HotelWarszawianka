extends RefCounted
## The people of Fabryka Norblina's two still-shot reels (still_reel.gd), both from what really happens in its passage: in
## summer the open-air salsa Sundays (June to September 2026, 12:00 to 15:00, free lessons first), stretched into a conga
## that goes round the whole crossing; in December the evening gospel concerts, stretched into a choir with lanterns that
## walks out singing, with carollers in costume among them (F 2026-12-26: the choir's people all looked the same, make
## them more fun than the summer's). Videos only, like the rig itself (F 2026-12-24: every frame gets a summer and a winter reel).
##
## A figure faces -z with the ground at y 0. PAINT parts take the mover's own "paint". A step is seven poses, "_p0" (all to the left)
## to "_p6" (all to the right), which still_reel.gd runs through with "swing": two poses flickered.

const Models := preload("res://scripts/models.gd")
const Square := preload("res://scripts/still_reel_square.gd")
const PROPS := ["plough_lights_a", "plough_lights_b", "fresh_snow", "ploughed", "heart_light", "spark"]

const SKINS: Array[Color] = [Color("#e2b48c"), Color("#b9794f")]
const STRAW := Color("#f0d48a")
const HAIR := Color("#2c1c16")
const GOLD := Color("#ffc52e")
const WHITE := Color("#f8f8f4")
const LAMP := Color("#ffb648")


static func owns(id: String) -> bool:
	return id.begins_with("conga") or id.begins_with("gospel") or id in PROPS


static func mesh(id: String) -> ArrayMesh:
	var s := Models.Shape.new()
	if id in PROPS:
		_prop(s, id)
		return s.mesh()
	var way := 1.0
	var who := id.trim_suffix("_a")
	if id.right(2).begins_with("p"):
		way = (id.right(1).to_int() - 3) / 3.0
		who = id.left(-3)
	if who.begins_with("conga"):
		_conga(s, who, way)
	else:
		_caroller(s, who.trim_prefix("gospel_"), way)
	return s.mesh()


## The plough's lamps (the amber ones on in "_a", off in "_b"), the snow on the crossing, and a metre of street behind the blade.
static func _prop(s: Models.Shape, id: String) -> void:
	match id:
		"plough_lights_a", "plough_lights_b":
			for x: float in [-0.8, 0.8]:
				_bit(s, Vector3(x, 1.25, -3.5), Vector3(0.5, 0.34, 0.14), Color("#fff3cf"), Models.LIT_SIGN)
				_bit(s, Vector3(x, 1.3, 3.6), Vector3(0.34, 0.26, 0.1), Color("#ff3326"), Models.LIT_SIGN)
				if id.ends_with("_a"):
					_bit(s, Vector3(x, 3.0, -2.4), Vector3(0.62, 0.5, 0.62), Color("#ffa51f"), Models.LIT_SIGN)
		"fresh_snow":
			_bit(s, Vector3(0.0, 0.05, 0.0), Vector3(4.3, 0.1, 4.3), Color("#f4f6fb"))
		"heart_light":  # the same metre once the heart is closed and lights up
			_bit(s, Vector3(0.0, 0.2, 0.0), Vector3(1.9, 0.1, 1.5), Color("#ff3b52"), Models.LIT_SIGN)
			for x: float in [-1.4, 1.4]:
				_bit(s, Vector3(x, 0.22, 0.0), Vector3(0.42, 0.3, 0.42), LAMP, Models.LIT_SIGN)
		"spark":  # gold paper that catches the lamps
			_bit(s, Vector3.ZERO, Vector3(0.3, 0.06, 0.24), Color("#ffd66b"), Models.LIT_SIGN)
		"ploughed":  # the bare street
			_bit(s, Vector3(0.0, 0.08, 0.0), Vector3(3.3, 0.1, 1.5), Color("#3a3640"))


## One of the conga: hips out to one side, the free leg kicked to the other, both hands on whoever is ahead.
static func _conga(s: Models.Shape, who: String, way: float) -> void:
	var lady := who == "conga_lady"
	var skin := SKINS[1] if who == "conga_hat" else SKINS[0]
	var hip := Vector3(0.12 * way, 0.9, 0.0)
	Square._leaning(s, hip + Vector3(-0.1 * way, 0.0, 0.0), Vector3(-0.08 * way, 0.02, 0.0), 0.19, skin if lady else WHITE)
	Square._leaning(s, hip + Vector3(0.1 * way, 0.0, 0.0), Vector3(0.62 * way, lerpf(0.04, 0.3, absf(way)), -0.12), 0.19, skin if lady else WHITE)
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


## One of the winter ring, in step with everybody: a chorister in a robe (PAINT) with a golden stole, or a caroller
## dressed up. All lean and kick to one side and then to the other; the silhouettes are what tells them apart.
static func _caroller(s: Models.Shape, who: String, way: float) -> void:
	var was: Transform3D = s.xform
	s.xform = was * Transform3D(Basis(Vector3.BACK, 0.16 * way), Vector3.ZERO)
	match who:
		"snowman":
			_snowman(s, way)
		"tree":
			_tree_suit(s, way)
		"goat":
			_goat(s, way)
		"ginger":
			_ginger(s, way)
		_:
			_robed(s, who, way)
	s.xform = was


static func _bit(s: Models.Shape, at: Vector3, size: Vector3, col: Color, part := Models.FIXED) -> void:
	s.box(at, size, Models.fin(col, part))


## Two legs, one of them kicked out to the side, in the colour of the suit.
static func _legs(s: Models.Shape, way: float, col: Color, w := 0.24) -> void:
	Square._leaning(s, Vector3(-0.13 * way, 0.85, 0.0), Vector3(-0.16 * way, 0.02, 0.0), w, col)
	Square._leaning(s, Vector3(0.13 * way, 0.85, 0.0), Vector3(0.62 * way, lerpf(0.04, 0.34, absf(way)), -0.12), w, col)


## Both arms up and waving, the far one higher.
static func _arms_up(s: Models.Shape, way: float, col: Color, part := Models.FIXED, w := 0.17) -> void:
	for x: float in [-1.0, 1.0]:
		var hand := Vector3(0.62 * x, 2.05 + 0.22 * way * x, -0.1)
		Square._leaning(s, Vector3(0.24 * x, 1.4, 0.0), hand, w, col, part)
		_bit(s, hand, Vector3.ONE * 0.18, SKINS[0])


static func _robed(s: Models.Shape, who: String, way: float) -> void:
	var red := Color("#d8202c")
	var skin := SKINS[1] if who in ["afro", "tuba", "king"] else SKINS[0]
	var coat: Color = {"santa": red, "devil": Color("#8e1220"), "angel": WHITE, "deer": Color("#9a6236"), "tuba": Color("#2456b8"), "star": Color("#1f8a5b")}.get(who, Color.WHITE)
	var part := Models.PAINT if who in ["clap", "afro", "hat", "lamp", "king"] else Models.FIXED
	if who in ["santa", "devil", "deer", "tuba", "star"]:
		_legs(s, way, HAIR if who == "tuba" else coat)
		var fat := 0.86 if who == "santa" else 0.56
		_bit(s, Vector3(0.0, 1.12, 0.0), Vector3(fat, 0.76, fat * 0.8), coat)
	else:  # a long robe that swings to the kick
		for k: Array in [[0.24, 0.94, 0.2], [0.6, 0.76, 0.12], [0.96, 0.6, 0.05], [1.28, 0.52, 0.0]]:
			_bit(s, Vector3(k[2] * way, k[0], 0.0), Vector3(k[1], 0.38, k[1] * 0.74), coat, part)
	var head := Vector3(0.0, 1.7, 0.0)
	_bit(s, head, Vector3(0.32, 0.32, 0.32), skin)
	match who:
		"clap", "afro", "hat", "lamp":
			for x: float in [-0.14, 0.14]:
				_bit(s, Vector3(x, 1.1, -0.24), Vector3(0.12, 0.8, 0.06), GOLD)
			_bit(s, Vector3(0.0, 1.5, 0.0), Vector3(0.56, 0.1, 0.44), GOLD)
			if who == "afro":
				_bit(s, head + Vector3(0.0, 0.2, 0.06), Vector3(0.62, 0.42, 0.54), HAIR)
			elif who == "hat":
				_santa_hat(s, head, way)
			elif who == "lamp":
				_bit(s, head + Vector3(0.0, 0.16, 0.04), Vector3(0.38, 0.14, 0.38), Color("#e9c25a"))
				_bit(s, head + Vector3(0.0, -0.1, 0.2), Vector3(0.36, 0.5, 0.12), Color("#e9c25a"))
			else:
				_bit(s, head + Vector3(0.0, 0.17, 0.03), Vector3(0.36, 0.14, 0.36), HAIR)
			if who == "lamp":
				var hand := Vector3(0.5 * way, 2.0, -0.3)
				for x: float in [-0.24, 0.24]:
					Square._leaning(s, Vector3(x, 1.4, -0.05), hand, 0.15, Color.WHITE, Models.PAINT)
				_bit(s, hand + Vector3(0.0, 0.2, 0.0), Vector3.ONE * 0.42, LAMP, Models.LIT_SIGN)
				_bit(s, hand + Vector3(0.0, 0.46, 0.0), Vector3(0.26, 0.1, 0.26), HAIR)
			else:
				_arms_up(s, way, Color.WHITE, Models.PAINT)
		"santa":
			_bit(s, Vector3(0.0, 0.86, 0.0), Vector3(0.92, 0.16, 0.76), WHITE)
			_bit(s, Vector3(0.0, 1.1, 0.0), Vector3(0.9, 0.12, 0.72), HAIR)
			_bit(s, Vector3(0.0, 1.52, -0.2), Vector3(0.42, 0.42, 0.24), WHITE)
			_santa_hat(s, head, way)
			_arms_up(s, way, coat, Models.FIXED, 0.22)
			_bit(s, Vector3(-0.3 * way, 1.3, 0.55), Vector3(0.75, 0.85, 0.55), Color("#b98a4e"))
		"angel":
			for x: float in [-1.0, 1.0]:  # wings that beat with the step
				Square._leaning(s, Vector3(0.12 * x, 1.2, 0.3), Vector3(0.86 * x, 1.75 + 0.2 * way * x, 0.36), 0.36, GOLD)
				Square._leaning(s, Vector3(0.12 * x, 1.05, 0.3), Vector3(0.68 * x, 1.15 + 0.2 * way * x, 0.36), 0.28, GOLD)
			_bit(s, head + Vector3(0.0, 0.14, 0.05), Vector3(0.4, 0.18, 0.4), Color("#e9c25a"))
			_bit(s, head + Vector3(0.0, 0.42, 0.0), Vector3(0.52, 0.08, 0.52), LAMP, Models.LIT_SIGN)
			_arms_up(s, way, WHITE)
		"devil":
			_bit(s, head + Vector3(0.0, 0.14, 0.04), Vector3(0.38, 0.2, 0.38), HAIR)
			for x: float in [-1.0, 1.0]:
				Square._leaning(s, head + Vector3(0.14 * x, 0.2, 0.0), head + Vector3(0.3 * x, 0.56, 0.0), 0.13, red)
			_arms_up(s, way, coat)
			var fork := Vector3(0.62 * way, 1.0, -0.1)
			_bit(s, fork + Vector3(0.0, 0.65, 0.0), Vector3(0.09, 2.3, 0.09), GOLD)
			_bit(s, fork + Vector3(0.0, 1.75, 0.0), Vector3(0.56, 0.1, 0.09), GOLD)
			for x: float in [-0.24, 0.0, 0.24]:
				_bit(s, fork + Vector3(x, 1.98, 0.0), Vector3(0.09, 0.4, 0.09), GOLD)
		"king":
			_bit(s, Vector3(0.0, 1.48, 0.02), Vector3(0.74, 0.18, 0.6), WHITE)
			_bit(s, head + Vector3(0.0, 0.24, 0.0), Vector3(0.46, 0.2, 0.46), GOLD)
			for x: float in [-0.18, 0.18]:
				for z: float in [-0.18, 0.18]:
					_bit(s, head + Vector3(x, 0.42, z), Vector3(0.12, 0.22, 0.12), GOLD)
			_arms_up(s, way, Color.WHITE, Models.PAINT)
			_bit(s, Vector3(0.62 * way, 2.42, -0.1), Vector3(0.36, 0.3, 0.36), GOLD)
		"deer":
			_bit(s, head + Vector3(0.0, 0.1, 0.03), Vector3(0.44, 0.4, 0.4), coat)
			_bit(s, head + Vector3(0.0, 0.0, -0.24), Vector3(0.18, 0.18, 0.16), Color("#ff2a2a"), Models.LIT_SIGN)
			for x: float in [-1.0, 1.0]:
				Square._leaning(s, head + Vector3(0.12 * x, 0.26, 0.0), head + Vector3(0.42 * x, 0.78, 0.0), 0.11, Color("#e8d3a4"))
				Square._leaning(s, head + Vector3(0.28 * x, 0.52, 0.0), head + Vector3(0.62 * x, 0.6, 0.0), 0.1, Color("#e8d3a4"))
			_arms_up(s, way, coat)
			_bit(s, Vector3(0.0, 1.46, 0.0), Vector3(0.6, 0.14, 0.5), red)
		"tuba":
			_bit(s, head + Vector3(0.0, 0.2, 0.0), Vector3(0.4, 0.18, 0.4), coat)
			_bit(s, Vector3(0.0, 1.14, -0.24), Vector3(0.3, 0.6, 0.06), GOLD)
			Square._leaning(s, Vector3(-0.42, 0.9, 0.12), Vector3(0.42, 1.5, 0.2), 0.24, GOLD)
			Square._leaning(s, Vector3(0.42, 1.45, 0.2), Vector3(0.36, 2.2, 0.1), 0.22, GOLD)
			for k: Array in [[2.2, 0.5], [2.36, 0.78], [2.5, 1.0]]:
				_bit(s, Vector3(0.36, k[0], 0.05), Vector3(k[1], 0.14, k[1]), GOLD)
			_bit(s, Vector3(0.36, 2.585, 0.05), Vector3(0.7, 0.03, 0.7), Color("#8a5a12"))
			for x: float in [-0.26, 0.26]:
				Square._leaning(s, Vector3(x, 1.4, 0.0), Vector3(x * 0.6, 1.2, -0.42), 0.16, coat)
		"star":  # nobody ahead: the carollers' star, lit, on its pole, its flat side to the camera
			_santa_hat(s, head, way)
			for x: float in [-0.24, 0.24]:
				Square._leaning(s, Vector3(x, 1.4, 0.0), Vector3(0.0, 1.7 + x, -0.42), 0.17, coat)
			_bit(s, Vector3(0.0, 2.0, -0.42), Vector3(0.1, 1.9, 0.1), Color("#8a5a2c"))
			for k in 4:
				var arm := Vector3(0.0, sin(k * PI / 4.0 + 0.2 * way), cos(k * PI / 4.0 + 0.2 * way)) * (0.95 if k % 2 == 0 else 0.7)
				Square._leaning(s, Vector3(0.0, 3.3, -0.42) - arm, Vector3(0.0, 3.3, -0.42) + arm, 0.26, LAMP if k % 2 == 0 else Color("#ff5a4a"), Models.LIT_SIGN)
			_bit(s, Vector3(0.0, 3.3, -0.42), Vector3(0.34, 0.66, 0.66), GOLD, Models.LIT_SIGN)


static func _santa_hat(s: Models.Shape, head: Vector3, way: float) -> void:
	_bit(s, head + Vector3(0.0, 0.16, 0.0), Vector3(0.44, 0.14, 0.44), WHITE)
	_bit(s, head + Vector3(0.0, 0.31, 0.0), Vector3(0.36, 0.2, 0.36), Color("#e02430"))
	_bit(s, head + Vector3(0.12 * way, 0.47, 0.04), Vector3(0.26, 0.16, 0.24), Color("#e02430"))
	_bit(s, head + Vector3(0.32 * way, 0.44, 0.06), Vector3.ONE * 0.2, WHITE)


static func _snowman(s: Models.Shape, way: float) -> void:
	_legs(s, way, HAIR, 0.2)
	for k: Array in [[0.78, 1.16], [1.5, 0.86], [2.08, 0.58]]:  # three snowballs, each a box in a wider, lower one
		_bit(s, Vector3(0.0, k[0], 0.0), Vector3(k[1], k[1] * 0.62, k[1]), WHITE)
		_bit(s, Vector3(0.0, k[0], 0.0), Vector3(k[1] * 0.72, k[1] * 0.86, k[1] * 0.72), WHITE)
	_bit(s, Vector3(0.0, 1.8, 0.0), Vector3(0.72, 0.16, 0.72), Color("#18a6c8"))
	_bit(s, Vector3(0.3 * way, 1.52, -0.42), Vector3(0.18, 0.5, 0.1), Color("#18a6c8"))
	Square._leaning(s, Vector3(0.0, 2.08, -0.26), Vector3(0.0, 2.04, -0.7), 0.15, Color("#ff7a1a"))
	_bit(s, Vector3(0.0, 2.4, 0.0), Vector3(0.78, 0.08, 0.78), HAIR)
	_bit(s, Vector3(0.0, 2.62, 0.0), Vector3(0.48, 0.42, 0.48), HAIR)
	for x: float in [-1.0, 1.0]:
		Square._leaning(s, Vector3(0.36 * x, 1.55, 0.0), Vector3(0.95 * x, 1.95 + 0.26 * way * x, 0.0), 0.12, Color("#7a4a26"))


static func _tree_suit(s: Models.Shape, way: float) -> void:
	_legs(s, way, Color("#d8202c"), 0.2)
	var lights: Array[Color] = [Color("#ff4a3a"), Color("#ffd23a"), Color("#4ac8ff"), Color("#ff7ad0")]
	for k in 4:
		var w := 1.36 - 0.3 * k
		var y := 0.72 + 0.46 * k
		_bit(s, Vector3(0.05 * way * k, y, 0.0), Vector3(w, 0.26, w), Color("#1f9a4c"))
		_bit(s, Vector3(0.05 * way * k, y + 0.22, 0.0), Vector3(w * 0.74, 0.22, w * 0.74), Color("#2bb35c"))
		for i in 4:
			var at := Vector3(cos(i * PI / 2.0 + PI / 4.0), 0.0, sin(i * PI / 2.0 + PI / 4.0)) * w * 0.66
			_bit(s, Vector3(0.05 * way * k, y - 0.04, 0.0) + at, Vector3.ONE * 0.2, lights[(i + k) % 4], Models.LIT_SIGN)
	_bit(s, Vector3(0.05 * way, 1.62, -0.42), Vector3(0.3, 0.3, 0.2), SKINS[0])
	_bit(s, Vector3(0.2 * way, 2.66, 0.0), Vector3(0.34, 0.34, 0.34), LAMP, Models.LIT_SIGN)
	for x: float in [-1.0, 1.0]:
		Square._leaning(s, Vector3(0.4 * x, 1.35, 0.0), Vector3(0.92 * x, 1.6 + 0.25 * way * x, 0.01), 0.16, Color("#d8202c"))


## The turoń, the carollers' shaggy beast: a man under a fur with horns and a red jaw that snaps.
static func _goat(s: Models.Shape, way: float) -> void:
	var fur := Color("#5b4636")
	_legs(s, way, HAIR, 0.22)
	for k: Array in [[0.7, 1.05, 1.0], [1.05, 0.95, 0.9], [1.4, 0.76, 0.76]]:
		_bit(s, Vector3(0.0, k[0], 0.08), Vector3(k[1], 0.36, k[2]), fur if k[0] != 1.05 else Color("#74594a"))
	_bit(s, Vector3(0.0, 1.95, -0.22), Vector3(0.5, 0.46, 0.8), fur)
	var open := 0.3 if way > 0.0 else 0.12
	_bit(s, Vector3(0.0, 1.95 - open, -0.56), Vector3(0.42, 0.14, 0.72), Color("#ff2f2f"))
	for x: float in [-1.0, 1.0]:
		_bit(s, Vector3(0.18 * x, 2.1, -0.6), Vector3(0.14, 0.14, 0.1), GOLD, Models.LIT_SIGN)
		Square._leaning(s, Vector3(0.2 * x, 2.12, 0.0), Vector3(0.6 * x, 2.5, 0.06), 0.18, Color("#f0e2c0"))
		Square._leaning(s, Vector3(0.6 * x, 2.46, 0.06), Vector3(0.5 * x, 2.86, 0.0), 0.13, Color("#f0e2c0"))
		_bit(s, Vector3(0.3 * x, 2.5, 0.0), Vector3(0.12, 0.4, 0.06), Color("#ff5fa2") if x > 0.0 else Color("#18c2b8"))


static func _ginger(s: Models.Shape, way: float) -> void:
	var dough := Color("#c47a35")
	_legs(s, way, dough, 0.36)
	_bit(s, Vector3(0.0, 1.14, 0.0), Vector3(0.78, 0.84, 0.34), dough)
	_bit(s, Vector3(0.0, 1.98, 0.0), Vector3(0.86, 0.7, 0.36), dough)
	_bit(s, Vector3(0.0, 1.98, 0.0), Vector3(0.6, 0.9, 0.34), dough)
	for x: float in [-1.0, 1.0]:
		Square._leaning(s, Vector3(0.3 * x, 1.36, 0.0), Vector3(0.95 * x, 1.6 + 0.3 * way * x, 0.0), 0.34, dough)
		_bit(s, Vector3(0.8 * x, 1.53 + 0.24 * way * x, 0.0), Vector3(0.1, 0.4, 0.4), WHITE)
		for z: float in [-0.19, 0.19]:
			_bit(s, Vector3(0.18 * x, 2.08, z), Vector3(0.12, 0.14, 0.04), HAIR)
	for z: float in [-0.19, 0.19]:
		_bit(s, Vector3(0.0, 1.84, z), Vector3(0.44, 0.09, 0.04), WHITE)
		for y: float in [0.92, 1.16, 1.4]:
			_bit(s, Vector3(0.0, y, z), Vector3(0.15, 0.15, 0.05), Color("#ff3d6e") if y != 1.16 else WHITE)
