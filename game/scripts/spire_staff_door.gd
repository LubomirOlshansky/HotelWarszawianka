extends "res://scripts/place.gd"
## The Spire's staff door, the way into the office-chair race (PR 3a, docs/design/chair-race.md 13.9;
## critique-2 item 16: "the staff door has nothing to see"). The canopy's front door has no lane within
## 60 m, so the race's ring (chair_race.gd RING) is on the service drive off Łucka at the tower's south
## end; this dresses the tower's face behind it so the ring leads somewhere: a grey steel door under a
## small canopy with a lamp, a lit plate over it („WEJŚCIE SŁUŻBOWE”) and a lit sign on a post by the
## drive (a lit gold box, „KRZESŁA” over „WEJŚCIE SŁUŻBOWE”: the joke of the door, clients use the front), two
## office chairs parked outside, a ficus in a pot and two bollards. The parody bank's name stays inside
## (critique-2 item 21): nothing here names it.
##
## Built at runtime on both city paths as a place: one mesh poured in the actors' material (the signs
## and the lamp in LIT_SIGN, so they glow at night), no draw call of its own. Nothing is solid: the
## drive stays as the map built it and the ring sits on it.

const Props := preload("res://scripts/props.gd")
const Models := preload("res://scripts/models.gd")
const Pixel := preload("res://scripts/pixel_font.gd")
const Chairs := preload("res://scripts/chair_race.gd")

## The door's frame on the tower's south face (map x, z): the face runs along FACE (from the outline's
## points (-2720.2, 229.1) to (-2724.3, 230.8)), its outward normal towards the drive.
const FACE := Vector2(-0.924, 0.383)
const STEEL := Color("#6d747b")
const STEEL_D := Color("#3f454b")
const DOOR_C := Color("#8a9097")
const PLATE := Color("#1d5a3c")
const SIGN_TEXT := Color("#fff3c4")
const GOLD_SIGN := Color("#ffd23a")
const INK := Color("#16191d")
const CHAIR := Color("#22262b")
const CHAIR_SEAT := Color("#2f4a7a")
const POT := Color("#7a4a2a")
const LEAF := Color("#3f8a3a")
const BOLLARD := Color("#5a5f66")

var _st: SurfaceTool
var _basis: Basis
var _o: Vector3


func build() -> void:
	_st = SurfaceTool.new()
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Local axes: x along the face (left to right seen from the drive), y up, z out of the face.
	var out := Vector2(-FACE.y, FACE.x)
	if out.dot(Chairs.RING - Chairs.DOOR) < 0.0:
		out = -out
	var xa := Vector3(-out.y, 0.0, out.x)
	_basis = Basis(xa, Vector3.UP, Vector3(out.x, 0.0, out.y))
	_place(Chairs.DOOR)
	_door()
	_furniture()
	# The sign on a post by the drive, 1.5 m short of the ring, facing the drive.
	var to_ring := Chairs.RING - Chairs.DOOR
	_place(Chairs.DOOR + to_ring.normalized() * (to_ring.length() - 3.2) + Vector2(xa.x, xa.z) * 2.6)
	_post_sign()
	pour(_st.commit(), true, "SpireStaffDoor")


## The local frame's origin at map (x, z) on the ground.
func _place(at: Vector2) -> void:
	_o = Vector3(at.x, map.ground_height(at.x, at.y), at.y)


func _b(c: Vector3, s: Vector3, colour: Color, part := Props.FIXED) -> void:
	Props.obox(_st, _o + _basis * c, _basis, s, colour, part)
	count += 1


## A line of pixel text on the local +z face at z, `cx` its centre x, `ytop` its top, lit at night.
func _text(text: String, cx: float, ytop: float, z: float, px: float, colour: Color, part := Models.LIT_SIGN) -> void:
	# Seen from the front (looking along -z) the reader's right is -x: the basis is x along the face,
	# y up, z out, so the text starts at its +x end and runs towards -x.
	var w := Pixel.width(text) * px
	var origin := _o + _basis * Vector3(cx + w * 0.5, ytop, z + 0.01)
	Pixel.add_quads(_st, text, origin, -_basis.x, Vector3.DOWN, px, colour, part)


## The door: a steel frame and leaf in the glass, a canopy with a lamp under it, the plate over it.
func _door() -> void:
	# The steel surround in the glass, up to the plate's top, carries the canopy and the plate.
	_b(Vector3(0.0, 1.91, 0.05), Vector3(3.2, 3.78, 0.3), STEEL_D)
	_b(Vector3(0.0, 1.19, 0.22), Vector3(1.5, 2.22, 0.06), DOOR_C)
	_b(Vector3(0.0, 1.15, 0.262), Vector3(0.04, 2.2, 0.02), STEEL_D)
	_b(Vector3(0.45, 1.1, 0.28), Vector3(0.18, 0.05, 0.08), Color("#c9d2d8"))
	# The canopy and its lamp.
	_b(Vector3(0.0, 2.75, 0.75), Vector3(2.4, 0.12, 1.5), STEEL)
	_b(Vector3(0.0, 2.67, 1.2), Vector3(0.5, 0.08, 0.2), Color("#fff1c0"), Models.LIT_SIGN)
	# The plate over the canopy: bottle green, the words lit.
	_b(Vector3(0.0, 3.35, 0.235), Vector3(3.0, 0.75, 0.08), PLATE)
	_text("WEJŚCIE SŁUŻBOWE", 0.0, 3.58, 0.275, 0.026, SIGN_TEXT)


## Two office chairs parked outside the door, a ficus in a pot, two bollards at the drive's edge.
func _furniture() -> void:
	for c: Array in [[Vector3(-1.7, 0.0, 1.1), 0.3], [Vector3(-2.5, 0.0, 1.5), -0.5]]:
		_chair(c[0], float(c[1]))
	_b(Vector3(1.7, 0.3, 0.8), Vector3(0.6, 0.6, 0.6), POT)
	_b(Vector3(1.7, 1.05, 0.8), Vector3(0.7, 0.9, 0.7), LEAF)
	_b(Vector3(1.7, 1.6, 0.8), Vector3(0.45, 0.4, 0.45), LEAF.lightened(0.15))
	for x in [-1.2, 1.2]:
		_b(Vector3(x, 0.45, 3.6), Vector3(0.22, 0.9, 0.22), BOLLARD)
		_b(Vector3(x, 0.82, 3.6), Vector3(0.26, 0.08, 0.26), Color("#e8c23a"))


## An office chair at local `at`, turned `yaw` radians: the five-star base, the stem, the seat, the back.
func _chair(at: Vector3, yaw: float) -> void:
	var keep := _basis
	_basis = keep * Basis(Vector3.UP, yaw)
	var o := keep * at
	_o += o
	_b(Vector3(0.0, 0.06, 0.0), Vector3(0.62, 0.06, 0.1), CHAIR)
	_b(Vector3(0.0, 0.075, 0.0), Vector3(0.1, 0.07, 0.62), CHAIR)
	_b(Vector3(0.0, 0.28, 0.0), Vector3(0.07, 0.4, 0.07), Color("#9aa3aa"))
	_b(Vector3(0.0, 0.5, 0.0), Vector3(0.52, 0.1, 0.5), CHAIR_SEAT)
	_b(Vector3(0.0, 0.85, -0.24), Vector3(0.48, 0.6, 0.08), CHAIR_SEAT)
	_o -= o
	_basis = keep


## The sign by the drive, big enough to read from the driving camera (the first shots showed a 2 m plate
## with 13 cm letters as a dark bar): a lit gold box on two posts (the ring's and the map icon's gold),
## „KRZESŁA” in 0.35 m ink letters over „WEJŚCIE SŁUŻBOWE”.
func _post_sign() -> void:
	for x in [-1.3, 1.3]:
		_b(Vector3(x, 1.4, 0.0), Vector3(0.1, 2.8, 0.1), STEEL_D)
	_b(Vector3(0.0, 2.45, 0.1), Vector3(3.2, 1.0, 0.12), GOLD_SIGN, Models.LIT_SIGN)
	_text("KRZESŁA", 0.0, 2.87, 0.16, 0.05, INK, Props.FIXED)
	_text("WEJŚCIE SŁUŻBOWE", 0.0, 2.38, 0.16, 0.024, INK, Props.FIXED)
