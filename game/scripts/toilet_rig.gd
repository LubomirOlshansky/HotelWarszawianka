extends RefCounted
## The rig that takes portable toilets to a concert (F 2026-12-26, "more like the truckers"): a long-nosed tractor with chrome
## stacks and a giant roll of paper on its roof, and a flatbed trailer. Meshes and measures only: car.gd lends the tractor as a
## model, toilet_crew.gd drags the trailer by its hitch.

const Models := preload("res://scripts/models.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")

## The hitch behind the tractor's middle; from it (m): the axle, the bed's height, where the bed begins and ends.
const HITCH := 1.75
const AXLE := 7.0
const BED := 0.98
const FRONT := -1.3
const REAR := 8.6
const ORANGE := Color("#e9762a")
const DEEP := Color("#a8481a")
const CREAM := Color("#f3e9d2")
const CHROME := Color("#d5d9dd")
const DARK := Color("#26292e")
const AMBER := Color("#ffb23a")


static func _letters(s: Models.Shape, word: String, mid: Vector3, right: Vector3, out: Vector3, px: float, ink: Array) -> void:
	var width := PixelFont.width(word)
	for r: Rect2i in Models._text_rects(word):
		var a := mid + right * ((r.position.x - width * 0.5) * px) - Vector3.UP * (r.position.y * px)
		var b := a + right * (r.size.x * px)
		var d := Vector3.DOWN * (r.size.y * px)
		s.quad(a, b, b + d, a + d, ink, out)


static func tractor() -> Array[ArrayMesh]:
	var s := Models.Shape.new()
	var heads := Models.Shape.new()
	var tails := Models.Shape.new()
	var o := Models.fin(ORANGE)
	var deep := Models.fin(DEEP)
	var cream := Models.fin(CREAM)
	var chrome := Models.fin(CHROME)
	var dark := Models.fin(DARK)
	var glass := Models.fin(Color("#34404e"))
	var amber := Models.fin(AMBER, Models.LIT_SIGN)
	s.box(Vector3(0, 0.72, 0.2), Vector3(0.95, 0.3, 6.2), dark)
	# The long nose, the cab and the sleeper behind it.
	var side := PackedVector2Array([Vector2(-3.35, 0.7), Vector2(-3.4, 1.72), Vector2(-3.2, 1.86), Vector2(-1.55, 2.0), Vector2(-1.2, 2.86),
			Vector2(-0.9, 2.98), Vector2(0.2, 3.12), Vector2(0.85, 3.12), Vector2(0.85, 0.7)])
	var half := PackedFloat32Array([0.78, 0.78, 0.76, 0.92, 1.0, 1.0, 1.08, 1.08, 1.1])
	s.loft(side, half, [chrome, o, o, glass, o, o, o, o, null], o)
	for k in 5:
		s.box(Vector3(-0.52 + k * 0.26, 1.24, -3.42), Vector3(0.07, 0.84, 0.05), dark)
	s.box(Vector3(0, 1.93, -2.4), Vector3(0.22, 0.05, 1.6), cream)
	for g: float in [-1.0, 1.0]:
		s.side_rect(g * 1.075, g, 1.95, 2.62, -1.1, -0.35, glass)
		s.side_rect(g * 1.1, g, 1.4, 1.62, -1.3, 0.85, cream)
		s.box(Vector3(g * 1.0, 1.02, -2.55), Vector3(0.5, 0.16, 1.35), o)
		s.box(Vector3(g * 1.0, 0.86, -3.2), Vector3(0.5, 0.36, 0.12), o)
		s.box(Vector3(g * 1.0, 0.72, -0.55), Vector3(0.52, 0.56, 1.7), chrome, true)
		s.box(Vector3(g * 1.0, 2.35, 1.02), Vector3(0.2, 3.1, 0.2), chrome)
		s.box(Vector3(g * 1.0, 3.95, 1.06), Vector3(0.24, 0.14, 0.26), dark)
		s.box(Vector3(g * 1.3, 2.2, -1.25), Vector3(0.12, 0.5, 0.2), chrome, true)
		s.box(Vector3(g * 0.42, 3.24, -0.2), Vector3(0.11, 0.11, 0.95), chrome)
		s.wheel(Vector3(g * 0.98, 0.52, -2.55), 0.52, 0.32, 12, g, Models.fin(Color("#222226")), chrome, 0, false, 0.6)
		for z: float in [1.45, 2.6]:
			s.wheel(Vector3(g * 0.92, 0.52, z), 0.52, 0.5, 12, g, Models.fin(Color("#222226")), chrome, 0, false, 0.6)
		s.box(Vector3(g * 0.95, 1.1, 2.02), Vector3(0.6, 0.06, 2.4), dark)
		heads.box(Vector3(g * 0.95, 1.16, -3.3), Vector3(0.34, 0.3, 0.1), Models.fin(Color.WHITE))
		tails.box(Vector3(g * 0.8, 0.86, 3.3), Vector3(0.3, 0.16, 0.05), Models.fin(Color.WHITE))
	for x: float in [-0.8, -0.4, 0.0, 0.4, 0.8]:
		s.box(Vector3(x, 3.1, -0.78), Vector3(0.16, 0.12, 0.14), amber)
	# The firm's pride on the roof: a giant roll of paper, its end flying behind.
	for g: float in [-1.0, 1.0]:
		s.wheel(Vector3(g * 0.42, 3.78, 0.15), 0.62, 0.84, 14, g, Models.fin(Color("#fbfaf4")), Models.fin(Color("#b98d58")), 0, false, 0.4)
	s.box(Vector3(0, 4.3, 0.75), Vector3(1.66, 0.04, 1.1), Models.fin(Color("#fbfaf4")), true)
	s.box(Vector3(0, 0.62, -3.5), Vector3(2.35, 0.34, 0.16), chrome, true)
	s.box(Vector3(0, 1.0, 2.0), Vector3(1.0, 0.12, 1.0), dark)
	return [s.mesh(true), heads.mesh(), tails.mesh()]


static func trailer() -> ArrayMesh:
	var s := Models.Shape.new()
	var o := Models.fin(ORANGE)
	var dark := Models.fin(DARK)
	var chrome := Models.fin(CHROME)
	var cream := Models.fin(CREAM)
	var ink := Models.fin(Color("#2a1a10"))
	var mid := (FRONT + REAR) * 0.5
	var long := REAR - FRONT
	s.box(Vector3(0, BED - 0.08, mid), Vector3(2.5, 0.16, long), Models.fin(Color("#a37c4e")))
	s.box(Vector3(0, BED - 0.32, mid + 0.6), Vector3(1.0, 0.34, long - 1.4), dark)
	for g: float in [-1.0, 1.0]:
		s.box(Vector3(g * 1.26, BED - 0.1, mid), Vector3(0.08, 0.26, long), o, true)
		var n := 9
		for k in n:
			s.box(Vector3(g * 1.31, BED - 0.1, FRONT + 0.5 + k * (long - 1.0) / (n - 1)), Vector3(0.04, 0.1, 0.18), Models.fin(AMBER, Models.LIT_SIGN))
		for z: float in [AXLE - 1.2, AXLE]:
			s.wheel(Vector3(g * 0.95, 0.42, z), 0.42, 0.5, 12, g, Models.fin(Color("#222226")), chrome, 0, false, 0.6)
		s.box(Vector3(g * 0.8, 0.6, 1.9), Vector3(0.14, 0.9, 0.14), dark)
		s.box(Vector3(g * 1.0, 0.62, REAR - 0.05), Vector3(0.36, 0.2, 0.06), Models.fin(Color("#d8352b"), Models.LIT_SIGN))
	s.box(Vector3(0, BED + 0.7, FRONT + 0.05), Vector3(2.5, 1.4, 0.1), o)
	# The tail board: the firm and the joke every truck has on its back.
	s.box(Vector3(0, BED - 0.22, REAR + 0.02), Vector3(2.5, 0.62, 0.08), cream, true)
	_letters(s, "TUP TUP", Vector3(0, BED + 0.02, REAR + 0.075), Vector3.RIGHT, Vector3.BACK, 0.062, ink)
	return s.mesh(true)
