extends RefCounted
## The props of Plac Zamkowy's two still-shot reels (still_reel.gd), both from what really happens there: in summer the
## Mermaid Parade (Parada Syrenki, June, it ends on the square: a giant pink ball, mermaids on the districts' platforms,
## dancers with golden fans), in winter the Three Kings' procession (6 January, it ends there too: camels, a dancing
## dragon, three kings' platforms, a crowd in paper crowns). Videos only, like the rig itself (F 2026-12-24).
##
## A figure faces -z with the ground at y 0. PAINT parts take the mover's own "paint". A pair "_a" and "_b" makes a step.

const Models := preload("res://scripts/models.gd")

const IDS := ["ball_float", "mermaid_float", "fan_a", "fan_b", "drummer_a", "drummer_b", "camel_a", "camel_b", "dragon_head", "dragon_body", "dragon_tail",
	"king_float", "crowned_a", "crowned_b", "star_bearer", "confetti", "bubble", "bubble_man", "puff", "mat", "stage",
	"flake", "goer0_a", "goer0_b", "goer1_a", "goer1_b", "goer2_a", "goer2_b", "goer3_a", "goer3_b", "angel_a", "angel_b", "shepherd_a", "shepherd_b", "legion_a", "legion_b",
	"lung_head", "lung_body", "lung_tail", "banner_europa", "banner_azja", "banner_afryka", "royal_float", "stable"]

const SKIN := Color("#e2b48c")
const CRIMSON := Color("#c8102e")
const GOLD := Color("#f5b81f")
const WHITE := Color("#f8f8f4")
const PINK := Color("#ff2a86")
const DARK := Color("#24262c")
const CAMEL := Color("#c08a4e")


static func mesh(id: String) -> ArrayMesh:
	var s := Models.Shape.new()
	var step := 0.22 if id.ends_with("_a") else -0.22
	match id.trim_suffix("_a").trim_suffix("_b"):
		"flake": _bit(s, Vector3.ZERO, Vector3(0.08, 0.08, 0.08), WHITE)
		"goer0", "goer1", "goer2", "goer3": _goer(s, step, id.substr(4, 1).to_int())
		"angel": _angel(s, step)
		"shepherd": _shepherd(s, step)
		"legion": _legion(s, step)
		"lung_head": _lung(s, -1)
		"lung_body": _lung(s, 0)
		"lung_tail": _lung(s, 1)
		"banner_europa": _banner(s, "EUROPA", Color("#f5b81f"), CRIMSON)
		"banner_azja": _banner(s, "AZJA", Color("#c8102e"), Color("#ffe27a"))
		"banner_afryka": _banner(s, "AFRYKA", Color("#1d8f52"), WHITE)
		"royal_float": _royal_float(s)
		"stable": _stable(s)
		"ball_float": _ball_float(s)
		"mermaid_float": _mermaid_float(s)
		"fan": _fan_dancer(s, step)
		"drummer": _drummer(s, step)
		"camel": _camel(s, step)
		"dragon_head": _dragon(s, -1)
		"dragon_body": _dragon(s, 0)
		"dragon_tail": _dragon(s, 1)
		"king_float": _king_float(s)
		"crowned": _crowned(s, step)
		"star_bearer": _star_bearer(s)
		"confetti": _bit(s, Vector3.ZERO, Vector3(0.34, 0.05, 0.22), WHITE, Models.PAINT)
		"bubble": _bubble(s)
		"bubble_man": _bubble_man(s)
		"puff": _ring_body(s, [[0.0, 0.0, 0.0], [-0.35, 0.42, 0.3], [0.0, 0.62, 0.42], [0.35, 0.42, 0.3]], 0.3, Models.fin(WHITE), Models.fin(WHITE))
		"stage": _stage(s)
		"mat":
			_bit(s, Vector3(0.0, 0.05, 0.0), Vector3(4.2, 0.1, 4.2), DARK)
			_bit(s, Vector3(0.0, 0.08, 0.0), Vector3(3.8, 0.1, 3.8), Color("#ffd21f"))
	return s.mesh()


static func _bit(s: Models.Shape, at: Vector3, size: Vector3, col: Color, part := Models.FIXED) -> void:
	s.box(at, size, Models.fin(col, part))


## A body of eight-sided rings [z, half width, half height] round a line `y` up, the lower faces in `under`.
static func _ring_body(s: Models.Shape, rings: Array, y: float, f: Array, under: Array) -> void:
	for i in range(1, rings.size()):
		var a: Array = rings[i - 1]
		var b: Array = rings[i]
		for k in 8:
			var u := TAU * (k + 0.5) / 8.0
			var v := TAU * (k + 1.5) / 8.0
			var out := Vector3(cos((u + v) * 0.5), sin((u + v) * 0.5), 0.0)
			var p := [Vector3(cos(u) * float(a[1]), y + sin(u) * float(a[2]), a[0]), Vector3(cos(v) * float(a[1]), y + sin(v) * float(a[2]), a[0]),
					Vector3(cos(v) * float(b[1]), y + sin(v) * float(b[2]), b[0]), Vector3(cos(u) * float(b[1]), y + sin(u) * float(b[2]), b[0])]
			s.quad(p[0], p[1], p[2], p[3], under if out.y < -0.5 else f, out)


## A thin triangle or blade seen from both sides.
static func _fin(s: Models.Shape, a: Vector3, b: Vector3, c: Vector3, out: Vector3, col: Color) -> void:
	s.tri(a, b, c, Models.fin(col), out)
	s.tri(a, b, c, Models.fin(col), -out)


static func _wheels(s: Models.Shape, xs: Array, zs: Array, r: float) -> void:
	for x: float in xs:
		for z: float in zs:
			_bit(s, Vector3(x, r, z), Vector3(0.12, r * 2.0, r * 1.3), Models.TYRE)
			_bit(s, Vector3(x, r, z), Vector3(0.11, r * 1.3, r * 2.0), Models.TYRE)
			_bit(s, Vector3(x, r, z), Vector3(0.14, r * 0.7, r * 0.7), GOLD)


## A square bar from `a` to `b`.
static func _leaning(s: Models.Shape, a: Vector3, b: Vector3, w: float, col: Color, part := Models.FIXED) -> void:
	var was: Transform3D = s.xform
	s.xform = was * Transform3D(Basis.looking_at(b - a, Vector3.RIGHT), (a + b) * 0.5)
	s.box(Vector3.ZERO, Vector3(w, w, a.distance_to(b)), Models.fin(col, part))
	s.xform = was


## A soap bubble as a reel can see it: a pale ball with a pink and a mint patch.
static func _bubble(s: Models.Shape) -> void:
	var rings := [[-0.5, 0.0, 0.0], [-0.42, 0.28, 0.28], [-0.16, 0.48, 0.48], [0.16, 0.48, 0.48], [0.42, 0.28, 0.28], [0.5, 0.0, 0.0]]
	_ring_body(s, rings, 0.0, Models.fin(Color("#dff3ff")), Models.fin(Color("#ffb8e0")))
	_bit(s, Vector3(0.12, 0.42, -0.1), Vector3(0.3, 0.14, 0.3), Color("#ffffff"))
	_bit(s, Vector3(-0.3, 0.26, 0.1), Vector3(0.24, 0.22, 0.34), Color("#a8f0d8"))


## The bubble maker of the Old Town: a striped shirt, both arms up, two sticks and the wet rope between them.
static func _bubble_man(s: Models.Shape) -> void:
	for x: float in [-0.12, 0.12]:
		_bit(s, Vector3(x, 0.43, 0.0), Vector3(0.18, 0.86, 0.22), Color("#2d3440"))
		_leaning(s, Vector3(x * 2.2, 1.4, 0.0), Vector3(x * 4.6, 1.95, -0.25), 0.12, WHITE)
		_leaning(s, Vector3(x * 4.6, 1.95, -0.25), Vector3(x * 7.0, 2.9, -0.7), 0.06, Color("#c9a26a"))
	for i in 4:
		_bit(s, Vector3(0.0, 0.95 + i * 0.14, 0.0), Vector3(0.46, 0.14, 0.28), WHITE if i % 2 == 0 else CRIMSON)
	_bit(s, Vector3(0.0, 1.62, 0.0), Vector3(0.26, 0.26, 0.26), SKIN)
	_bit(s, Vector3(0.0, 1.8, 0.0), Vector3(0.44, 0.06, 0.44), Color("#e6c98a"))
	_bit(s, Vector3(0.0, 1.88, 0.0), Vector3(0.28, 0.16, 0.28), Color("#e6c98a"))
	_bit(s, Vector3(0.0, 2.75, -0.72), Vector3(1.6, 0.05, 0.05), WHITE)


## Legs in mid step, a body in the mover's paint (or `coat`), a head: what every figure here starts from.
static func _figure(s: Models.Shape, step: float, legs: Color, coat: Color, part := Models.PAINT) -> void:
	for x: float in [-0.12, 0.12]:
		_leaning(s, Vector3(x, 0.9, 0.0), Vector3(x, 0.02, step * signf(x)), 0.23, legs)
	_bit(s, Vector3(0.0, 1.17, 0.0), Vector3(0.48, 0.66, 0.3), coat, part)
	_bit(s, Vector3(0.0, 1.64, 0.0), Vector3(0.26, 0.28, 0.26), SKIN)


## Half a disc of a fan, its hub at `hub`, opening round `up`.
static func _half_disc(s: Models.Shape, hub: Vector3, up: Vector3, side: Vector3, r: float, col: Color) -> void:
	for k in 6:
		var u := PI * k / 6.0
		var v := PI * (k + 1) / 6.0
		_fin(s, hub, hub + (side * cos(u) + up * sin(u)) * r, hub + (side * cos(v) + up * sin(v)) * r, Vector3.BACK, col if k % 2 == 0 else col.darkened(0.16))


## A dancer of the parade in gold, two big yellow fans: over the head on one step, spread to the sides on the next.
static func _fan_dancer(s: Models.Shape, step: float) -> void:
	_figure(s, step, Color("#b8863a"), Color("#e0a94a"), Models.FIXED)
	_bit(s, Vector3(0.0, 0.72, 0.0), Vector3(0.56, 0.5, 0.44), Color("#c9973f"))
	_bit(s, Vector3(0.0, 1.82, 0.0), Vector3(0.42, 0.2, 0.4), WHITE)
	for x: float in [-1.0, 1.0]:
		var hand := Vector3(x * 0.42, 2.0, -0.1) if step > 0.0 else Vector3(x * 0.78, 1.35, -0.1)
		_leaning(s, Vector3(x * 0.24, 1.42, 0.0), hand, 0.11, SKIN)
		_half_disc(s, hand, Vector3(x * 0.2, 1.0, 0.0).normalized() if step > 0.0 else Vector3(x, 0.25, 0.0).normalized(), Vector3(1.0, -x * 0.2, 0.0).normalized() if step > 0.0 else Vector3(-0.25 * x, 1.0, 0.0).normalized(), 0.95, Color("#ffd400"))


## A samba drummer: the band's shirt, a white drum in front.
static func _drummer(s: Models.Shape, step: float) -> void:
	_figure(s, step, WHITE, WHITE)
	_bit(s, Vector3(0.0, 1.02, -0.42), Vector3(0.62, 0.5, 0.5), Color("#e9edf2"))
	_bit(s, Vector3(0.0, 1.28, -0.42), Vector3(0.64, 0.06, 0.52), CRIMSON)
	_bit(s, Vector3(0.0, 1.83, 0.0), Vector3(0.36, 0.12, 0.36), GOLD)
	for x: float in [-0.3, 0.3]:
		_leaning(s, Vector3(x, 1.4, 0.0), Vector3(x * 0.7, 1.45 + step * signf(x), -0.42), 0.11, SKIN)


## A low platform with a cloth round it, `long` metres, a small tug in front.
static func _platform(s: Models.Shape, long: float, cloth: Color, part := Models.FIXED) -> void:
	_bit(s, Vector3(0.0, 0.5, 0.0), Vector3(2.5, 0.8, long), cloth, part)
	_bit(s, Vector3(0.0, 0.94, 0.0), Vector3(2.6, 0.1, long + 0.1), WHITE)
	var z := -long * 0.5 - 1.7
	_bit(s, Vector3(0.0, 0.5, z + 1.0), Vector3(0.1, 0.1, 1.2), Models.TRIM)
	_bit(s, Vector3(0.0, 0.72, z), Vector3(1.4, 0.55, 2.0), CRIMSON)
	_bit(s, Vector3(0.0, 1.3, z + 0.2), Vector3(1.2, 0.65, 1.0), Models.TRIM)
	_bit(s, Vector3(0.0, 1.68, z + 0.2), Vector3(1.3, 0.1, 1.2), CRIMSON)
	_wheels(s, [-0.65, 0.65], [z - 0.6, z + 0.6], 0.36)


## The parade's giant ball: hot pink, seven metres across, a mermaid's blue tail, flowers on its side.
static func _ball_float(s: Models.Shape) -> void:
	_platform(s, 5.0, CRIMSON)
	var r := 3.5
	var y := 1.0 + r
	var rows := 9
	var cols := 16
	for i in rows:
		var a := -PI * 0.5 + PI * i / rows
		var b := -PI * 0.5 + PI * (i + 1) / rows
		for k in cols:
			var u := TAU * k / cols
			var v := TAU * (k + 1) / cols
			var p := [Vector3(cos(a) * cos(u), sin(a), cos(a) * sin(u)), Vector3(cos(a) * cos(v), sin(a), cos(a) * sin(v)), Vector3(cos(b) * cos(v), sin(b), cos(b) * sin(v)), Vector3(cos(b) * cos(u), sin(b), cos(b) * sin(u))]
			var out: Vector3 = ((p[0] as Vector3) + p[1] + p[2] + p[3]).normalized()
			var col := PINK
			var at := k % 8  # the same picture on both halves: gold shoulders, a blue tail that curls, flowers round it
			if i in [2, 3, 4] and at in [3, 4] or i == 2 and at == 5 or i == 1 and at in [5, 6]:
				col = Color("#2f6fe0") if (i + k) % 2 == 0 else Color("#58b4f0")
			elif i == 5 and at in [3, 4]:
				col = GOLD
			elif i in [3, 5] and at in [0, 7] or i == 7 and at == 1:
				col = Color("#ff8a2a") if i == 3 else Color("#7a1450")
			s.quad(Vector3(0, y, 0) + p[0] * r, Vector3(0, y, 0) + p[1] * r, Vector3(0, y, 0) + p[2] * r, Vector3(0, y, 0) + p[3] * r, Models.fin(col), out)


## A district's platform with its mermaid, four metres tall: the tail in the platform's own paint, a raised sword, a shield.
static func _mermaid_float(s: Models.Shape) -> void:
	_platform(s, 4.6, WHITE, Models.PAINT)
	# The platform rides along the picture's depth, so she sits across it: her tail and fin show from behind.
	s.xform = Transform3D(Basis.IDENTITY, Vector3(-0.6, 1.0, 0.6))
	for i in 7:
		var u := i / 6.0
		var w := lerpf(0.95, 0.4, u)
		_bit(s, Vector3(-0.1 + 1.9 * u * u, 1.25 - 1.0 * sin(u * 2.4), 0.0), Vector3(0.62, w, w), WHITE, Models.PAINT)
	_leaning(s, Vector3(1.8, 0.5, 0.0), Vector3(2.2, 1.9, 0.0), 0.36, WHITE, Models.PAINT)
	for x: float in [1.45, 2.95]:  # the two blades of her fin
		_leaning(s, Vector3(2.2, 1.8, 0.0), Vector3(x, 2.7, 0.0), 0.5, WHITE, Models.PAINT)
	_bit(s, Vector3(-0.15, 2.1, 0.0), Vector3(0.75, 1.1, 0.95), SKIN)
	_bit(s, Vector3(-0.15, 1.75, 0.0), Vector3(0.8, 0.3, 1.0), WHITE, Models.PAINT)
	_bit(s, Vector3(-0.15, 3.0, 0.0), Vector3(0.62, 0.64, 0.62), SKIN)
	_bit(s, Vector3(0.3, 2.6, 0.0), Vector3(0.36, 1.5, 0.95), Color("#a83a14"))
	_bit(s, Vector3(-0.05, 3.36, 0.0), Vector3(0.8, 0.2, 0.76), Color("#a83a14"))
	_leaning(s, Vector3(-0.2, 2.45, -0.45), Vector3(-0.6, 3.4, -0.7), 0.26, SKIN)
	_leaning(s, Vector3(-0.6, 3.3, -0.7), Vector3(-0.2, 5.1, -0.7), 0.2, Color("#eef3f8"))
	_leaning(s, Vector3(-0.3, 2.4, 0.45), Vector3(-1.1, 2.2, 0.2), 0.26, SKIN)
	_bit(s, Vector3(-1.25, 2.1, 0.1), Vector3(0.18, 0.9, 0.9), CRIMSON)
	s.xform = Transform3D.IDENTITY


## A camel with a red and gold saddle cloth, led by its keeper in a blue coat.
static func _camel(s: Models.Shape, step: float) -> void:
	_bit(s, Vector3(0.0, 1.65, 0.0), Vector3(0.75, 0.8, 1.9), CAMEL)
	for z: float in [-0.42, 0.42]:
		_bit(s, Vector3(0.0, 2.2, z), Vector3(0.5, 0.45, 0.5), CAMEL.darkened(0.1))
		_bit(s, Vector3(0.0, 2.5, z), Vector3(0.3, 0.24, 0.3), CAMEL.darkened(0.2))
	_bit(s, Vector3(0.0, 1.85, 0.0), Vector3(0.84, 0.7, 0.9), CRIMSON)
	_bit(s, Vector3(0.0, 1.5, 0.0), Vector3(0.86, 0.14, 0.94), GOLD)
	_leaning(s, Vector3(0.0, 1.6, -0.85), Vector3(0.0, 1.55, -1.45), 0.38, CAMEL)
	_leaning(s, Vector3(0.0, 1.5, -1.4), Vector3(0.0, 2.6, -1.75), 0.32, CAMEL)
	_bit(s, Vector3(0.0, 2.68, -1.98), Vector3(0.3, 0.32, 0.7), CAMEL)
	_leaning(s, Vector3(0.0, 1.8, 0.95), Vector3(0.0, 1.1, 1.15), 0.1, CAMEL.darkened(0.25))
	for z: float in [-0.7, 0.7]:
		for x: float in [-0.24, 0.24]:
			_leaning(s, Vector3(x, 1.4, z), Vector3(x, 0.05, z + step * 1.8 * signf(x * z)), 0.2, CAMEL.darkened(0.12))
	s.xform = Transform3D(Basis.IDENTITY, Vector3(0.75, 0.0, -2.0))
	_figure(s, step, DARK, Color("#2f62c8"), Models.FIXED)
	_bit(s, Vector3(0.0, 1.85, 0.0), Vector3(0.42, 0.22, 0.42), WHITE)
	s.xform = Transform3D.IDENTITY


## A piece of the long dragon on its poles: -1 the head, 0 a stretch of the body, 1 the tail, the bearer under each. The scales are
## PAINT, because winter greys green vertex colours like leaves.
static func _dragon(s: Models.Shape, which: int) -> void:
	_figure(s, 0.2, CRIMSON, GOLD, Models.FIXED)
	_bit(s, Vector3(0.0, 2.0, 0.0), Vector3(0.09, 1.0, 0.09), DARK)
	if which == -1:
		_bit(s, Vector3(0.0, 3.0, -0.2), Vector3(1.5, 1.2, 1.5), WHITE, Models.PAINT)
		_bit(s, Vector3(0.0, 2.85, -1.3), Vector3(1.2, 0.4, 1.1), WHITE, Models.PAINT)
		_bit(s, Vector3(0.0, 2.45, -1.2), Vector3(1.0, 0.24, 1.0), CRIMSON)
		_bit(s, Vector3(0.0, 2.62, -1.75), Vector3(1.1, 0.14, 0.16), WHITE)
		for x: float in [-0.5, 0.5]:
			_bit(s, Vector3(x, 3.6, -0.75), Vector3(0.46, 0.46, 0.4), WHITE)
			_bit(s, Vector3(x, 3.62, -0.96), Vector3(0.22, 0.24, 0.1), DARK)
			_leaning(s, Vector3(x, 3.6, 0.0), Vector3(x * 2.0, 4.6, 0.7), 0.2, GOLD)
			_bit(s, Vector3(x * 1.9, 2.9, 0.5), Vector3(0.5, 0.9, 0.5), CRIMSON)
		return
	var w := 0.62 if which == 1 else 1.15
	_bit(s, Vector3(0.0, 2.75, 0.0), Vector3(w, 0.9, 1.75), WHITE, Models.PAINT)
	_bit(s, Vector3(0.0, 2.38, 0.0), Vector3(w * 0.8, 0.3, 1.76), GOLD)
	for z: float in [-0.5, 0.35]:
		_bit(s, Vector3(0.0, 3.32, z), Vector3(0.22, 0.4, 0.5), CRIMSON)
		_bit(s, Vector3(0.0, 2.8, z), Vector3(w + 0.06, 0.5, 0.24), Color("#f7d95a"))
	if which == 1:
		_bit(s, Vector3(0.0, 3.0, 1.3), Vector3(0.24, 1.2, 1.1), CRIMSON)


## A king's platform, open to the sky: he stands on a step in a long cloak of his retinue's paint, a big gold crown on.
static func _king_float(s: Models.Shape) -> void:
	_platform(s, 5.2, WHITE, Models.PAINT)
	_bit(s, Vector3(0.0, 1.25, 0.0), Vector3(1.9, 0.5, 2.6), GOLD)
	# The city sees his back: the cloak falls down it and trails behind, with a gold hem.
	_bit(s, Vector3(0.0, 2.3, 0.0), Vector3(1.4, 1.7, 0.9), WHITE, Models.PAINT)
	_bit(s, Vector3(0.0, 1.8, 0.8), Vector3(1.9, 0.8, 1.2), WHITE, Models.PAINT)
	_bit(s, Vector3(0.0, 1.55, 1.6), Vector3(2.3, 0.5, 1.3), WHITE, Models.PAINT)
	_bit(s, Vector3(0.0, 1.4, 2.3), Vector3(2.4, 0.3, 0.2), GOLD)
	_bit(s, Vector3(0.0, 3.2, 0.0), Vector3(1.4, 0.3, 1.0), WHITE)
	_bit(s, Vector3(0.0, 3.65, 0.0), Vector3(0.62, 0.64, 0.62), SKIN)
	_bit(s, Vector3(0.0, 4.15, 0.0), Vector3(0.86, 0.44, 0.86), GOLD)
	for x: float in [-0.35, 0.35]:
		for z: float in [-0.35, 0.35]:
			_bit(s, Vector3(x, 4.5, z), Vector3(0.18, 0.36, 0.18), GOLD)
	_leaning(s, Vector3(0.6, 2.9, 0.0), Vector3(1.3, 3.8, -0.2), 0.3, WHITE)


## One of the thousands in the paper crowns that are given out on the way.
static func _crowned(s: Models.Shape, step: float) -> void:
	_figure(s, step, DARK, WHITE)
	_bit(s, Vector3(0.0, 1.86, 0.0), Vector3(0.4, 0.24, 0.4), Color("#ffc91f"))


## The star that goes in front: gold, on a tall pole.
static func _star_bearer(s: Models.Shape) -> void:
	_figure(s, 0.2, DARK, Color("#7a3fb0"), Models.FIXED)
	_bit(s, Vector3(0.0, 3.4, -0.3), Vector3(0.24, 4.6, 0.24), Color("#8b6a45"))
	for k in 8:
		var a := TAU * k / 8.0
		var r := 2.5 if k % 2 == 0 else 1.7
		var side := Vector3(cos(a + PI * 0.5), sin(a + PI * 0.5), 0.0) * 0.6
		_fin(s, Vector3(0, 6.8, -0.3) + Vector3(cos(a), sin(a), 0.0) * r, Vector3(0, 6.8, -0.3) + side, Vector3(0, 6.8, -0.3) - side, Vector3.BACK, GOLD if k % 2 == 0 else Color("#ffe27a"))
		# and again across, so that it is a star from the side too
		var turn := Basis(Vector3.UP, PI * 0.5)
		_fin(s, Vector3(0, 6.8, -0.3) + turn * (Vector3(cos(a), sin(a), 0.0) * r), Vector3(0, 6.8, -0.3) + turn * side, Vector3(0, 6.8, -0.3) - turn * side, Vector3.RIGHT, GOLD if k % 2 == 0 else Color("#ffe27a"))


## The concert stage at the parade's end, open towards +Z: a deck, black trusses, a turquoise back wall with scales, a band.
static func _stage(s: Models.Shape) -> void:
	_bit(s, Vector3(0.0, 0.6, 0.0), Vector3(13.0, 1.2, 7.0), DARK)
	_bit(s, Vector3(0.0, 1.24, 0.0), Vector3(12.6, 0.1, 6.6), Color("#5a5d66"))
	_bit(s, Vector3(0.0, 4.0, -3.2), Vector3(12.4, 5.6, 0.3), Color("#0fa7b4"))
	for i in 6:
		for j in 3:
			_bit(s, Vector3(-5.0 + 2.0 * i + (j % 2) * 0.9, 2.4 + 1.6 * j, -3.0), Vector3(1.1, 0.9, 0.12), Color("#5fd6d2"))
	for x: float in [-6.2, 6.2]:
		_bit(s, Vector3(x, 4.2, 3.0), Vector3(0.4, 6.4, 0.4), DARK)
		_bit(s, Vector3(x, 4.2, -3.2), Vector3(0.4, 6.4, 0.4), DARK)
		_bit(s, Vector3(x * 1.12, 3.0, 2.6), Vector3(1.0, 3.6, 1.0), DARK)
	_bit(s, Vector3(0.0, 7.4, -1.6), Vector3(13.0, 0.35, 3.6), WHITE)
	_bit(s, Vector3(0.0, 7.3, 3.0), Vector3(12.8, 0.5, 0.5), DARK)
	var shirts := [CRIMSON, WHITE, GOLD, PINK, WHITE]
	for i in 5:
		s.xform = Transform3D(Basis(Vector3.UP, PI).scaled(Vector3.ONE * 1.3), Vector3(-4.4 + 2.2 * i, 1.29, 0.9 if i == 2 else -0.4))
		_figure(s, 0.1, DARK, shirts[i], Models.FIXED)
	s.xform = Transform3D.IDENTITY
	_bit(s, Vector3(-2.2, 1.8, 0.7), Vector3(1.6, 0.9, 0.9), CRIMSON)


## A paper crown: the band and five points, as the ones handed out on the way.
static func _paper_crown(s: Models.Shape, y: float, col: Color) -> void:
	_bit(s, Vector3(0.0, y, 0.0), Vector3(0.34, 0.11, 0.34), col)
	for at: Vector2 in [Vector2(-0.13, -0.15), Vector2(0.13, -0.15), Vector2(-0.15, 0.13), Vector2(0.15, 0.13), Vector2(0.0, 0.15)]:
		var base := Vector3(at.x, y + 0.05, at.y)
		_fin(s, base + Vector3(-0.07, 0.0, 0.0), base + Vector3(0.07, 0.0, 0.0), base + Vector3(0.0, 0.17, 0.0), Vector3.BACK, col)
		_fin(s, base + Vector3(0.0, 0.0, -0.07), base + Vector3(0.0, 0.0, 0.07), base + Vector3(0.0, 0.17, 0.0), Vector3.RIGHT, col)
	_bit(s, Vector3(0.0, y, -0.175), Vector3(0.08, 0.07, 0.02), CRIMSON)


static func _arm(s: Models.Shape, x: float, to: Vector3, col: Color, part := Models.FIXED) -> void:
	var from := Vector3(x, 1.42, 0.0)
	_leaning(s, from, to, 0.13, col, part)
	_bit(s, to, Vector3(0.11, 0.11, 0.11), SKIN)


## Somebody in a winter coat and a paper crown. Four kinds: hands down, waving, a paper flag, a child on the shoulders.
static func _goer(s: Models.Shape, step: float, kind: int) -> void:
	var trousers: Color = [DARK, Color("#33415c"), Color("#4a3b32"), Color("#2d3440")][kind]
	for x: float in [-0.12, 0.12]:
		_leaning(s, Vector3(x, 0.86, 0.0), Vector3(x, 0.06, step * signf(x)), 0.18, trousers)
		_bit(s, Vector3(x, 0.07, step * signf(x) - 0.04), Vector3(0.19, 0.14, 0.28), DARK)
	_bit(s, Vector3(0.0, 0.98, 0.0), Vector3(0.52, 0.42, 0.34), WHITE, Models.PAINT)
	_bit(s, Vector3(0.0, 1.33, 0.0), Vector3(0.46, 0.34, 0.3), WHITE, Models.PAINT)
	_bit(s, Vector3(0.0, 1.5, 0.0), Vector3(0.34, 0.09, 0.32), [CRIMSON, WHITE, Color("#2f62c8"), Color("#ffb020")][kind])
	_bit(s, Vector3(0.0, 1.67, 0.0), Vector3(0.28, 0.26, 0.27), SKIN)
	_bit(s, Vector3(0.0, 1.69, 0.08), Vector3(0.31, 0.25, 0.15), [Color("#5a3a22"), Color("#d8b070"), Color("#222222"), Color("#9a9a9a")][kind])
	for x: float in [-0.06, 0.06]:
		_bit(s, Vector3(x, 1.69, -0.14), Vector3(0.035, 0.04, 0.01), DARK)
	if kind == 1:
		_bit(s, Vector3(0.0, 1.85, 0.0), Vector3(0.33, 0.17, 0.33), Color("#d8d2c4"))
		_bit(s, Vector3(0.0, 1.98, 0.0), Vector3(0.11, 0.11, 0.11), WHITE)
	elif kind == 2:
		_paper_crown(s, 1.84, Color("#f4efe2"))
	else:
		_paper_crown(s, 1.84, Color("#ffc91f"))
	var left := Vector3(-0.34, 0.92, 0.0)
	var right := Vector3(0.34, 0.92, 0.0)
	if kind == 1:  # singing from the songbook that is handed out with the crown
		left = Vector3(-0.12, 1.27, -0.32)
		right = Vector3(0.12, 1.27, -0.32)
		_bit(s, Vector3(0.0, 1.36, -0.36), Vector3(0.34, 0.22, 0.04), WHITE)
	elif kind == 2:
		right = Vector3(0.36, 1.5, -0.28)
		_bit(s, Vector3(0.36, 1.95, -0.28), Vector3(0.035, 1.0, 0.035), Color("#8b6a45"))
		_bit(s, Vector3(0.36, 2.28, -0.07), Vector3(0.02, 0.3, 0.42), WHITE)
		_bit(s, Vector3(0.36, 2.13, -0.07), Vector3(0.025, 0.14, 0.42), CRIMSON)
	elif kind == 3:
		for x: float in [-0.2, 0.2]:
			_leaning(s, Vector3(x, 1.55, -0.18), Vector3(x * 0.5, 1.9, 0.0), 0.12, Color("#33415c"))
		_bit(s, Vector3(0.0, 2.08, 0.04), Vector3(0.32, 0.4, 0.24), Color("#ff7fa8"))
		_bit(s, Vector3(0.0, 2.42, 0.04), Vector3(0.22, 0.22, 0.22), SKIN)
		_paper_crown(s, 2.56, Color("#ffc91f"))
	_arm(s, -0.27, left, WHITE, Models.PAINT)
	_arm(s, 0.27, right, WHITE, Models.PAINT)


## An angel of the procession: a long white robe, two tall wings, a ring of light.
static func _angel(s: Models.Shape, step: float) -> void:
	for i in 4:
		var w := 0.76 - 0.1 * i
		_bit(s, Vector3(0.0, 0.2 + 0.34 * i, step * 0.15), Vector3(w, 0.36, w * 0.75), WHITE)
	_bit(s, Vector3(0.0, 1.05, 0.0), Vector3(0.5, 0.1, 0.42), GOLD)
	_bit(s, Vector3(0.0, 1.62, 0.0), Vector3(0.27, 0.27, 0.27), SKIN)
	_bit(s, Vector3(0.0, 1.66, 0.09), Vector3(0.34, 0.34, 0.16), Color("#e8c060"))
	_bit(s, Vector3(0.0, 1.94, 0.0), Vector3(0.36, 0.05, 0.36), GOLD)
	for x: float in [-1.0, 1.0]:
		_arm(s, x * 0.24, Vector3(x * 0.1, 1.28, -0.34), WHITE)
		var root := Vector3(x * 0.1, 1.38, 0.2)
		var tip := root + Vector3(x * 0.5, 1.05, 0.55)
		var low := root + Vector3(x * 0.45, -0.65, 0.65)
		_fin(s, root, tip, root + Vector3(x * 0.55, 0.15, 0.7), Vector3.BACK, Color("#ffffff"))
		_fin(s, root, root + Vector3(x * 0.55, 0.15, 0.7), low, Vector3.BACK, Color("#e6eefc"))
		_fin(s, root, tip, root + Vector3(x * 0.55, 0.15, 0.7), Vector3.RIGHT, Color("#ffffff"))


## A little shepherd: a sheepskin waistcoat over a white shirt, a fleece cap, a crook.
static func _shepherd(s: Models.Shape, step: float) -> void:
	_figure(s, step, Color("#6b4a2f"), WHITE, Models.FIXED)
	_bit(s, Vector3(0.0, 1.14, 0.0), Vector3(0.58, 0.62, 0.38), Color("#e8dcc0"))
	_bit(s, Vector3(0.0, 0.98, 0.0), Vector3(0.6, 0.07, 0.4), Color("#7a4a20"))
	_bit(s, Vector3(0.0, 1.84, 0.02), Vector3(0.36, 0.22, 0.36), Color("#f4ecd8"))
	_arm(s, -0.26, Vector3(-0.34, 0.95, 0.0), WHITE)
	_arm(s, 0.26, Vector3(0.38, 1.25, -0.2), WHITE)
	_bit(s, Vector3(0.38, 1.1, -0.2), Vector3(0.06, 2.1, 0.06), Color("#8a5a2c"))
	_bit(s, Vector3(0.38, 2.15, -0.32), Vector3(0.06, 0.06, 0.3), Color("#8a5a2c"))


## The Roman legion that marches with Europe's king: red cloak, brass, a crested helmet, a shield and a spear.
static func _legion(s: Models.Shape, step: float) -> void:
	_figure(s, step, Color("#8a5a2c"), Color("#c9973f"), Models.FIXED)
	_bit(s, Vector3(0.0, 1.1, 0.22), Vector3(0.6, 1.0, 0.08), CRIMSON)
	_bit(s, Vector3(0.0, 1.83, 0.0), Vector3(0.34, 0.18, 0.34), Color("#d9a520"))
	_bit(s, Vector3(0.0, 2.02, 0.0), Vector3(0.09, 0.22, 0.46), CRIMSON)
	_arm(s, -0.27, Vector3(-0.42, 1.15, -0.15), SKIN)
	_bit(s, Vector3(-0.48, 1.05, -0.15), Vector3(0.09, 0.9, 0.62), CRIMSON)
	_bit(s, Vector3(-0.54, 1.05, -0.15), Vector3(0.04, 0.24, 0.24), GOLD)
	_arm(s, 0.27, Vector3(0.38, 1.3, -0.18), SKIN)
	_bit(s, Vector3(0.38, 1.55, -0.18), Vector3(0.05, 2.5, 0.05), Color("#8a5a2c"))
	_bit(s, Vector3(0.38, 2.9, -0.18), Vector3(0.1, 0.28, 0.1), Color("#dfe4ea"))


## The Asian dragon on its poles, as it dances there: -1 the head with its open jaw, horns and beard, 0 a scaled stretch, 1 the
## tail; under each a bearer in red and gold. Scales and head are PAINT, so one dragon is green and one red.
static func _lung(s: Models.Shape, which: int) -> void:
	_figure(s, 0.22, CRIMSON, CRIMSON, Models.FIXED)
	_bit(s, Vector3(0.0, 1.08, 0.0), Vector3(0.5, 0.1, 0.32), GOLD)
	_bit(s, Vector3(0.0, 1.28, -0.16), Vector3(0.12, 0.34, 0.02), GOLD)
	_bit(s, Vector3(0.0, 1.84, 0.0), Vector3(0.3, 0.14, 0.3), Color("#8c1020"))
	_arm(s, -0.27, Vector3(-0.03, 1.5, -0.3), CRIMSON)
	_arm(s, 0.27, Vector3(0.03, 1.85, -0.3), CRIMSON)
	_bit(s, Vector3(0.0, 2.0, -0.3), Vector3(0.08, 1.5, 0.08), Color("#c9a26a"))
	var pale := Color("#f4f0dc")
	if which == -1:
		_bit(s, Vector3(0.0, 3.35, -0.25), Vector3(0.9, 0.75, 0.9), WHITE, Models.PAINT)
		_bit(s, Vector3(0.0, 3.4, -1.0), Vector3(0.72, 0.34, 0.75), WHITE, Models.PAINT)
		_bit(s, Vector3(0.0, 3.62, -1.34), Vector3(0.5, 0.2, 0.22), GOLD)
		_bit(s, Vector3(0.0, 2.7, -0.85), Vector3(0.6, 0.2, 0.9), WHITE, Models.PAINT)
		_bit(s, Vector3(0.0, 2.84, -0.9), Vector3(0.48, 0.08, 0.8), CRIMSON)
		_bit(s, Vector3(0.0, 2.95, -1.4), Vector3(0.22, 0.22, 0.22), GOLD)
		for z: float in [-0.65, -0.9, -1.15, -1.32]:
			for x: float in [-0.28, 0.28]:
				_fin(s, Vector3(x, 3.24, z - 0.09), Vector3(x, 3.24, z + 0.09), Vector3(x, 2.96, z), Vector3.RIGHT, Color.WHITE)
				_fin(s, Vector3(x, 2.88, z - 0.07), Vector3(x, 2.88, z + 0.07), Vector3(x, 3.08, z), Vector3.RIGHT, Color.WHITE)
		for x: float in [-1.0, 1.0]:
			_bit(s, Vector3(x * 0.34, 3.82, -0.55), Vector3(0.28, 0.28, 0.28), Color.WHITE)
			_bit(s, Vector3(x * 0.47, 3.83, -0.62), Vector3(0.07, 0.13, 0.13), DARK)
			_leaning(s, Vector3(x * 0.25, 3.7, -0.15), Vector3(x * 0.55, 4.45, 0.35), 0.13, GOLD)
			_leaning(s, Vector3(x * 0.5, 4.3, 0.25), Vector3(x * 0.8, 4.55, 0.1), 0.09, GOLD)
			for k in 5:  # the mane, orange flames behind the cheek
				var at := Vector3(x * 0.47, 2.95 + 0.22 * k, 0.12)
				_fin(s, at, at + Vector3(0.0, 0.22, 0.0), at + Vector3(x * 0.25, 0.2, 0.55), Vector3.RIGHT, Color("#ff8a1a"))
			_leaning(s, Vector3(x * 0.3, 3.5, -1.3), Vector3(x * 0.85, 3.9, -1.65), 0.04, CRIMSON)
		for k in 4:  # the beard
			var z := -1.15 + 0.22 * k
			_fin(s, Vector3(0.0, 2.62, z - 0.12), Vector3(0.0, 2.62, z + 0.12), Vector3(0.0, 2.05, z + 0.25), Vector3.RIGHT, pale)
		return
	var w := 0.4 if which == 1 else 0.66
	_ring_body(s, [[-0.85, w * 0.5, w * 0.5], [-0.35, w * 0.66, w * 0.66], [0.35, w * 0.66, w * 0.66], [0.85, w * 0.5 if which == 0 else w * 0.2, w * 0.5 if which == 0 else w * 0.2]], 3.0, Models.fin(WHITE, Models.PAINT), Models.fin(GOLD))
	for z: float in [-0.55, -0.15, 0.25, 0.65]:
		_fin(s, Vector3(0.0, 3.0 + w * 0.45, z - 0.2), Vector3(0.0, 3.0 + w * 0.45, z + 0.18), Vector3(0.0, 3.0 + w * 0.45 + 0.36, z + 0.14), Vector3.RIGHT, Color("#ff8a1a"))
		for x: float in [-1.0, 1.0]:  # scales: pale half moons in rows
			var at := Vector3(x * (w * 0.5 + 0.012), 3.06, z)
			_fin(s, at + Vector3(0, 0.12, -0.17), at + Vector3(0, 0.12, 0.17), at + Vector3(0, -0.14, 0.0), Vector3(x, 0, 0), pale)
	if which == 1:
		for k in 3:
			var at := Vector3(0.0, 3.0, 0.75)
			_fin(s, at, at + Vector3(0.0, 0.5 - 0.5 * k, 0.85), at + Vector3(0.0, 0.2 - 0.4 * k, 1.2), Vector3.RIGHT, Color("#ff8a1a") if k != 1 else GOLD)


## Three by five dots a letter, top row first: what the three continents' banners say.
const GLYPHS := {"A": "010101111101101", "E": "111100110100111", "F": "111100110100100", "J": "001001001101010", "K": "101101110101101", "O": "010101101101010",
		"P": "110101110100100", "R": "110101110101101", "U": "101101101101111", "Y": "101101010010010", "Z": "111001010100111"}


## A retinue's banner on a tall pole, carried: the cloth lies along the way, so it is read from the side.
static func _banner(s: Models.Shape, word: String, cloth: Color, ink: Color) -> void:
	_figure(s, 0.22, DARK, Color("#8c1020"), Models.FIXED)
	_paper_crown(s, 1.84, GOLD)
	_arm(s, -0.27, Vector3(-0.05, 1.45, -0.32), Color("#8c1020"))
	_arm(s, 0.27, Vector3(0.05, 1.75, -0.32), Color("#8c1020"))
	_bit(s, Vector3(0.0, 2.6, -0.32), Vector3(0.08, 3.4, 0.08), Color("#8b6a45"))
	var dot := 0.13
	var long := word.length() * 4 * dot + dot
	var mid := Vector3(0.0, 3.85, -0.32 + long * 0.5)
	_bit(s, mid, Vector3(0.07, 0.95, long + 0.1), cloth)
	_bit(s, mid + Vector3(0, 0.52, 0), Vector3(0.1, 0.09, long + 0.2), GOLD)
	for face: float in [-1.0, 1.0]:
		var ahead := -face  # the way the letters run, as whoever stands on that side reads them
		for n in word.length():
			var rows: String = GLYPHS[word[n]]
			for i in 15:
				if rows[i] == "1":
					var run := -long * 0.5 + dot * (1.5 + n * 4 + i % 3)
					_bit(s, mid + Vector3(face * 0.045, dot * (2 - i / 3), ahead * run), Vector3(0.02, dot, dot), ink)


## A king's car as the procession draws it: a low platform with a canopy on gilt posts; the king stands in his cloak
## (the mover's paint), crowned, with his gift.
static func _royal_float(s: Models.Shape) -> void:
	_bit(s, Vector3(0.0, 0.75, 0.0), Vector3(2.2, 0.9, 4.0), WHITE, Models.PAINT)
	_bit(s, Vector3(0.0, 1.24, 0.0), Vector3(2.36, 0.12, 4.16), GOLD)
	_bit(s, Vector3(0.0, 0.34, 0.0), Vector3(2.36, 0.1, 4.16), GOLD)
	for z: float in [-1.4, -0.47, 0.47, 1.4]:
		for x: float in [-1.12, 1.12]:
			_bit(s, Vector3(x, 0.78, z), Vector3(0.03, 0.5, 0.5), GOLD)
	_wheels(s, [-1.05, 1.05], [-1.4, 1.4], 0.42)
	for x: float in [-0.95, 0.95]:
		for z: float in [-0.9, 1.5]:
			_bit(s, Vector3(x, 2.75, z), Vector3(0.12, 3.0, 0.12), GOLD)
	_bit(s, Vector3(0.0, 4.35, 0.3), Vector3(2.3, 0.18, 2.8), WHITE, Models.PAINT)
	_bit(s, Vector3(0.0, 4.55, 0.3), Vector3(1.5, 0.25, 1.9), GOLD)
	for x: float in [-1.16, 1.16]:
		for k in 6:
			var z := -0.95 + 0.5 * k
			_fin(s, Vector3(x, 4.28, z - 0.22), Vector3(x, 4.28, z + 0.22), Vector3(x, 3.95, z), Vector3(signf(x), 0, 0), GOLD)
	for i in 4:
		_bit(s, Vector3(0.0, 1.5 + 0.34 * i, 0.3), Vector3(1.05 - 0.14 * i, 0.36, 0.9 - 0.12 * i), WHITE, Models.PAINT)
	_bit(s, Vector3(0.0, 2.72, 0.3), Vector3(0.78, 0.16, 0.6), WHITE)
	_bit(s, Vector3(0.0, 3.04, 0.3), Vector3(0.46, 0.46, 0.44), SKIN)
	_bit(s, Vector3(0.0, 2.9, 0.06), Vector3(0.4, 0.26, 0.1), Color("#6a4a30"))
	_paper_crown(s, 3.34, GOLD)
	_bit(s, Vector3(0.0, 3.4, 0.3), Vector3(0.52, 0.2, 0.5), GOLD)
	_arm(s, 0.0, Vector3(0.0, 2.2, -0.55), SKIN)
	_bit(s, Vector3(0.0, 2.33, -0.6), Vector3(0.34, 0.26, 0.28), GOLD)


## The stable on the square where the way ends: a straw roof, Mary in blue, Joseph in brown, the manger, a donkey, the star.
static func _stable(s: Models.Shape) -> void:
	var wood := Color("#8a5a2c")
	var straw := Color("#e0b84a")
	_bit(s, Vector3(0.0, 0.1, 0.0), Vector3(6.2, 0.2, 3.6), straw.darkened(0.15))
	for x: float in [-2.9, 0.0, 2.9]:
		_bit(s, Vector3(x, 1.7, -1.6), Vector3(0.22, 3.2, 0.22), wood)
	for x: float in [-2.9, 2.9]:
		_bit(s, Vector3(x, 1.5, 1.5), Vector3(0.22, 2.8, 0.22), wood)
	for i in 12:
		_bit(s, Vector3(-2.75 + 0.5 * i, 1.6, -1.72), Vector3(0.46, 3.0, 0.1), wood.darkened(0.25 if i % 2 == 0 else 0.35))
	for x: float in [-1.0, 1.0]:
		_leaning(s, Vector3(0.0, 4.6, 0.1), Vector3(x * 3.5, 3.2, 0.1), 0.25, wood.darkened(0.1))
		var a := Vector3(0.0, 4.7, -1.9)
		var b := Vector3(x * 3.6, 3.25, -1.9)
		s.quad(a, b, b + Vector3(0, 0, 3.8), a + Vector3(0, 0, 3.8), Models.fin(straw), Vector3(x * 0.4, 1.0, 0.0))
		s.quad(a, b, b + Vector3(0, 0, 3.8), a + Vector3(0, 0, 3.8), Models.fin(straw.darkened(0.3)), Vector3(-x * 0.4, -1.0, 0.0))
	_bit(s, Vector3(0.0, 0.55, 0.5), Vector3(1.0, 0.4, 0.6), wood)
	_bit(s, Vector3(0.0, 0.82, 0.5), Vector3(1.05, 0.16, 0.65), straw)
	_bit(s, Vector3(0.0, 0.98, 0.5), Vector3(0.5, 0.2, 0.28), WHITE)
	_bit(s, Vector3(0.28, 1.02, 0.5), Vector3(0.2, 0.2, 0.2), SKIN)
	for who: Array in [[-0.95, Color("#2f62c8"), Color("#e8eefc"), 1.4], [0.95, Color("#7a5230"), Color("#4a3220"), 1.75]]:
		var x: float = who[0]
		var h: float = who[3]
		_bit(s, Vector3(x, h * 0.4, 0.2), Vector3(0.62, h * 0.8, 0.5), who[1])
		_bit(s, Vector3(x, h * 0.95, 0.2), Vector3(0.3, 0.3, 0.3), SKIN)
		_bit(s, Vector3(x, h + 0.1, 0.14), Vector3(0.4, 0.3, 0.36), who[2])
	_bit(s, Vector3(2.05, 0.95, 0.2), Vector3(0.55, 0.6, 1.3), Color("#8a8a90"))
	for z: float in [-0.25, 0.65]:
		for x: float in [1.88, 2.22]:
			_bit(s, Vector3(x, 0.45, z), Vector3(0.14, 0.7, 0.14), Color("#6a6a70"))
	_leaning(s, Vector3(2.05, 1.15, 0.75), Vector3(2.05, 1.7, 1.15), 0.28, Color("#8a8a90"))
	_bit(s, Vector3(2.05, 1.72, 1.3), Vector3(0.3, 0.3, 0.55), Color("#8a8a90"))
	for x: float in [1.95, 2.15]:
		_bit(s, Vector3(x, 2.05, 1.12), Vector3(0.08, 0.4, 0.08), Color("#6a6a70"))
	for k in 8:
		var a := TAU * k / 8.0
		var r := 1.15 if k % 2 == 0 else 0.65
		var side := Vector3(cos(a + PI * 0.5), sin(a + PI * 0.5), 0.0) * 0.26
		var hub := Vector3(0.0, 5.5, 1.9)
		_fin(s, hub + Vector3(cos(a), sin(a), 0.0) * r, hub + side, hub - side, Vector3.BACK, GOLD if k % 2 == 0 else Color("#ffe27a"))
