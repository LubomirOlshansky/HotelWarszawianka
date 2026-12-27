extends RefCounted
## A small old open truck: a snub-nosed flatbed with low boards all round, a word on its cab's roof for the view from above
## and on its tailgate, no badge. The portable toilets ride on it (toilet_crew.gd; docs/plans/2026-12-26-toilet-truck.md);
## it was drawn for the boars, who have a trailer now (boar_trailer.gd). car.gd lends it (its size, speed and turn are the
## row in `BORROWED`); models.gd builds it through `lent_bodies`.

const Models := preload("res://scripts/models.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")

const HALF := Vector2(1.0, 2.6)

const CREAM := Color("#efe6cf")
const FRAME := Color("#2c3036")
const PLANK := Color("#b08a5a")
const PLANK_DARK := Color("#8f6d45")
const GLASS := Color("#34404e")
const CHROME := Color("#c9ccd0")

## The floor of the back (m).
const FLOOR := 0.84
const CAB_TOP := 2.02
const WORD_PX := 0.085
const TAIL_PX := 0.07

static var _parts := {}


## The body, the head lamps and the tail lamps, as models.gd `player_meshes` gives any car: built at the first run. `look`
## is its owner's: "word" on the cab and tailgate, "paint", "deep" and "letters" (colours), "board": how high its boards stand (m).
static func meshes(look: Dictionary) -> Array[ArrayMesh]:
	if not _parts.has(look["word"]):
		var body := Models.Shape.new()
		var heads := Models.Shape.new()
		var tails := Models.Shape.new()
		_build(body, heads, tails, look)
		var made: Array[ArrayMesh] = [body.mesh(true), heads.mesh(), tails.mesh()]
		_parts[look["word"]] = made
	return _parts[look["word"]]


static func _build(s: Models.Shape, heads: Models.Shape, tails: Models.Shape, look: Dictionary) -> void:
	var word: String = look["word"]
	var board: float = look["board"]
	var ink := Models.fin(look["letters"])
	var blue := Models.fin(look["paint"])
	var deep := Models.fin(look["deep"])
	var cream := Models.fin(CREAM)
	var frame := Models.fin(FRAME)
	var glass := Models.fin(GLASS)
	var chrome := Models.fin(CHROME)
	s.box(Vector3(0, 0.56, 0.1), Vector3(1.5, 0.22, 4.9), frame)
	# The cab: a snub nose that leans back to the roof. (z, y) round its side.
	var side := PackedVector2Array([Vector2(-2.5, 0.42), Vector2(-2.58, 0.95), Vector2(-2.5, 1.28), Vector2(-2.2, 1.9), Vector2(-2.08, CAB_TOP),
			Vector2(-1.2, CAB_TOP), Vector2(-1.06, 1.9), Vector2(-1.06, 0.42)])
	var half := PackedFloat32Array([0.92, 0.98, 0.98, 0.9, 0.84, 0.84, 0.9, 0.98])
	s.loft(side, half, [blue, cream, cream, cream, cream, cream, blue, null], blue)
	s.pane(s.edge_face(side, half, 2), 0.07, 0.485, 0.12, 0.92, glass)
	s.pane(s.edge_face(side, half, 2), 0.515, 0.93, 0.12, 0.92, glass)
	for sgn: float in [-1.0, 1.0]:
		s.side_rect(sgn * 0.985, sgn, 1.3, 1.78, -2.02, -1.3, glass)
		s.box(Vector3(sgn * 1.05, 1.5, -2.22), Vector3(0.1, 0.28, 0.06), frame, true)
	s.box(Vector3(0, 1.0, -2.58), Vector3(1.0, 0.24, 0.05), cream)
	for k in 3:
		s.box(Vector3(0, 0.93 + k * 0.07, -2.61), Vector3(0.84, 0.025, 0.03), frame)
	s.box(Vector3(0, 0.5, -2.58), Vector3(1.9, 0.14, 0.12), chrome, true)
	# The back: planks, low boards all round with a cream rail, a frame behind the cab.
	s.box(Vector3(0, FLOOR - 0.06, 0.8), Vector3(1.96, 0.12, 3.56), Models.fin(PLANK))
	for k in 5:
		s.box(Vector3(-0.72 + k * 0.36, FLOOR + 0.004, 0.8), Vector3(0.03, 0.01, 3.4), Models.fin(PLANK_DARK))
	var mid := (FLOOR + board) * 0.5
	for sgn: float in [-1.0, 1.0]:
		s.box(Vector3(sgn * 0.97, mid, 0.8), Vector3(0.06, board - FLOOR + 0.2, 3.6), blue, true)
		s.box(Vector3(sgn * 0.97, board + 0.02, 0.8), Vector3(0.09, 0.05, 3.62), cream, true)
		for z: float in [-0.35, 0.8, 1.95]:
			s.box(Vector3(sgn * 1.0, mid, z), Vector3(0.04, board - FLOOR + 0.08, 0.09), deep)
	for z: float in [-0.97, 2.57]:
		s.box(Vector3(0, mid, z), Vector3(1.98, board - FLOOR + 0.2, 0.06), blue, true)
		s.box(Vector3(0, board + 0.02, z), Vector3(1.98, 0.05, 0.09), cream, true)
	for sgn: float in [-1.0, 1.0]:
		for z: float in [-1.75, 1.6]:
			s.wheel(Vector3(sgn * 0.86, 0.4, z), 0.4, 0.26, 10, sgn, Models.fin(Color("#2a2a2e")), cream, 0, false, 0.6)
		s.arch(sgn * 0.99, sgn, -1.75, 0.4, 0.5, 0.42, frame, 6)
		heads.box(Vector3(sgn * 0.7, 0.98, -2.6), Vector3(0.26, 0.26, 0.06), Models.fin(Color.WHITE))
		tails.box(Vector3(sgn * 0.78, 0.72, 2.6), Vector3(0.22, 0.13, 0.05), Models.fin(Color.WHITE))
	# The word on the roof and on the tailgate, which the pile leaves in sight: both read from behind the truck.
	var letters := Models._text_rects(word)
	var width := PixelFont.width(word)
	for r: Rect2i in letters:
		var x0 := (r.position.x - width * 0.5) * WORD_PX
		var z0 := -1.98 + r.position.y * WORD_PX
		var x1 := x0 + r.size.x * WORD_PX
		var z1 := z0 + r.size.y * WORD_PX
		s.quad(Vector3(x0, CAB_TOP + 0.008, z0), Vector3(x1, CAB_TOP + 0.008, z0), Vector3(x1, CAB_TOP + 0.008, z1), Vector3(x0, CAB_TOP + 0.008, z1), ink, Vector3.UP)
		var y0 := board - 0.04 - r.position.y * TAIL_PX
		var y1 := y0 - r.size.y * TAIL_PX
		x0 *= TAIL_PX / WORD_PX
		x1 *= TAIL_PX / WORD_PX
		s.quad(Vector3(x0, y0, 2.608), Vector3(x1, y0, 2.608), Vector3(x1, y1, 2.608), Vector3(x0, y1, 2.608), ink, Vector3.BACK)
