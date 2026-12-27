extends RefCounted
## The zoo's old open truck of the boar round-up (boar_rush.gd; docs/plans/2026-12-26-boar-roundup.md): a small
## snub-nosed flatbed in faded blue, "ZOO" on its cab's roof for the view from above, no badge. car.gd lends it as the
## model "boar_truck" (its size, speed and turn are the row in `BORROWED`); models.gd builds it through `lent_bodies`.
##
## `SEATS` are the eight places in the back (`seats` adds the pile on top of them), in the car's own frame (front -Z): the grown ones stand crossways with
## their heads over the boards, so each is seen from above; the young ones stand on the wheel boxes beside their rumps and look out over the boards, the last of them on the cab.

const Models := preload("res://scripts/models.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")

const MODEL := "boar_truck"
const HALF := Vector2(1.0, 2.6)

## What one owner's truck has of its own: the paint, the word on its cab and tailgate, how high its boards stand (m) and
## whether the piglets' boxes are in the back. The portable toilets' truck is another (toilet_crew.gd).
const ZOO := {"word": "ZOO", "paint": Color("#6f9dbb"), "deep": Color("#4d7894"), "letters": Color("#1f3a52"), "board": 1.36, "boxes": true}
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

## {"at", "yaw" (0: looks ahead), "young": who it is for, "scale": of that animal}.
const SEATS: Array[Dictionary] = [
	{"at": Vector3(0.12, FLOOR, -0.45), "yaw": PI * 0.5, "young": false, "scale": 1.12},
	{"at": Vector3(-0.12, FLOOR, 0.35), "yaw": -PI * 0.5, "young": false, "scale": 1.12},
	{"at": Vector3(0.12, FLOOR, 1.15), "yaw": PI * 0.5, "young": false, "scale": 1.12},
	{"at": Vector3(-0.12, FLOOR, 1.95), "yaw": -PI * 0.5, "young": false, "scale": 1.12},
	{"at": Vector3(0.45, FLOOR + 0.35, 1.15), "yaw": -PI * 0.5, "young": true, "scale": 1.45},
	{"at": Vector3(-0.45, FLOOR + 0.35, 0.35), "yaw": PI * 0.5, "young": true, "scale": 1.45},
	{"at": Vector3(-0.45, FLOOR + 0.35, 1.95), "yaw": PI * 0.5, "young": true, "scale": 1.45},
	{"at": Vector3(0.0, CAB_TOP, -1.75), "yaw": 0.0, "young": true, "scale": 1.45},
]

## Over the first eight they stand on one another's backs, four to a layer: the pile sways, but nobody falls off.
const LAYERS := 4
const LAYER_H := 0.86


## Every place: the eight in the back, then the pile. "layer" 0 is the back itself.
static func seats() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for s in SEATS:
		out.append(s.merged({"layer": 0}))
	for l in range(1, LAYERS + 1):
		for i in 4:
			var side := 1.0 if (i + l) % 2 == 0 else -1.0
			out.append({"at": Vector3(0.12 * side, FLOOR + 0.16 + LAYER_H * l, 0.75 + (i - 1.5) * (0.76 - 0.05 * l)), "yaw": PI * 0.5 * side,
					"young": false, "scale": 1.12, "layer": l})
	return out


static var _parts := {}


## The body, the head lamps and the tail lamps, as models.gd `player_meshes` gives any car: built at the first run.
static func meshes(look := ZOO) -> Array[ArrayMesh]:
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
	for at: Vector2 in ([Vector2(0.72, 1.15), Vector2(-0.72, 0.35), Vector2(-0.72, 1.95)] if look["boxes"] else []):
		s.box(Vector3(at.x, FLOOR + 0.17, at.y), Vector3(0.44, 0.34, 0.7), Models.fin(PLANK_DARK))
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
