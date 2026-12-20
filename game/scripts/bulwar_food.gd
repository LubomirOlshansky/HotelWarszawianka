extends "res://scripts/place.gd"
## Schodki nad Wisłą Phase B item 4 (F, 2026-11-19): food on the upper promenade by the steps, beside
## Pawilon 512: an ice-cream cart under a striped umbrella ("LODY U SYRENKI") and a food truck
## ("ZAPIEKANKI Z BULWARU"), both parodies (no brand; Syrenka is the city's own mermaid), each with
## its vendor standing at the hatch. The queues are not here: a static mesh cannot know the hour, so
## boulevard_life.gd's `standers` (city_life.gd's guests) queue at the hatches in the evening.
## Built at runtime on both city paths as a place: one mesh poured in the actors' material, no draw
## call of its own. Nothing here is solid (the promenade is a walk, not a road).
##
## The steps' frame (boulevard_life.gd's C, A, N): `u` along the river, `v` towards the water. Both
## stand at v about -15 with their hatches facing the water (N), the walkers' side.

const Props := preload("res://scripts/props.gd")
const Models := preload("res://scripts/models.gd")
const Pixel := preload("res://scripts/pixel_font.gd")
const Blvd := preload("res://scripts/boulevard_life.gd")

## Where the two stand (frame u, v): on the plaza at the promenade's east end, beyond the lamp row and
## the benches, hatches to the water; see boulevard_life.gd STANDERS for their queues.
const CART_AT := Vector2(104.0, -19.0)
const TRUCK_AT := Vector2(92.0, -19.2)
const CREAM := Color("#f4efe2")
const PINK := Color("#e8749a")
const RED := Color("#b8322a")
const NAVY := Color("#1d2a4a")
const STEEL := Color("#9aa0a6")
const DARK := Color("#2a2420")
const INK := Color("#8f2a22")

var _st: SurfaceTool
var _basis: Basis
var _o: Vector3


func build() -> void:
	_st = SurfaceTool.new()
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Local axes of a piece: x along the river (A), y up, z away from the water, so -z (the hatch)
	# faces N.
	_basis = Basis(Vector3(Blvd.A.x, 0, Blvd.A.y), Vector3.UP, Vector3(-Blvd.N.x, 0, -Blvd.N.y))
	_cart(CART_AT)
	_truck(TRUCK_AT)
	pour(_st.commit(), true, "BulwarFood")


## Sets the local frame at the frame's (u, v) on the ground.
func _place(uv: Vector2) -> void:
	var p := Blvd.at(uv.x, uv.y)
	_o = Vector3(p.x, map.ground_height(p.x, p.y), p.y)


## A box in the local frame: centre `c`, size `s`.
func _b(c: Vector3, s: Vector3, colour: Color, part := Props.FIXED) -> void:
	Props.obox(_st, _o + _basis * c, _basis, s, colour, part)
	count += 1


## A box turned by `rot` (a Basis in the local frame): a slanted awning, a windscreen, a leaning board.
func _r(c: Vector3, s: Vector3, colour: Color, rot: Basis, part := Props.FIXED) -> void:
	Props.obox(_st, _o + _basis * c, _basis * rot, s, colour, part)
	count += 1


## A wheel turning about the local x axis (rolling along z): an octagon of two crossed slabs, a
## steel hub and a tyre-dark rim, `x` its position along the river, `r` its radius, `t` its thickness.
func _wheel(x: float, y: float, z: float, r: float, t: float) -> void:
	var d := r * 2.0
	_b(Vector3(x, y, z), Vector3(t, d, d * 0.72), Models.TYRE)
	_b(Vector3(x, y, z), Vector3(t - 0.05, d * 0.72, d), Models.TYRE)
	_b(Vector3(x, y, z), Vector3(t + 0.1, d * 0.42, d * 0.42), STEEL)


## A wheel turning about the local z axis (a truck's side wheel): `z` its outer face.
func _tyre_z(x: float, z: float, r: float, t: float) -> void:
	var d := r * 2.0
	_b(Vector3(x, r, z), Vector3(d, d * 0.72, t), Models.TYRE)
	_b(Vector3(x, r, z), Vector3(d * 0.72, d, t - 0.05), Models.TYRE)
	_b(Vector3(x, r, z + signf(z) * (t * 0.5 + 0.015)), Vector3(d * 0.4, d * 0.4, 0.04), STEEL)


## A line of pixel text on a local -z face at z, `cx` its centre x, `ytop` its top, lit at night.
func _text(text: String, cx: float, ytop: float, z: float, px: float, colour: Color) -> void:
	var w := Pixel.width(text) * px
	var origin := _o + _basis * Vector3(cx + w * 0.5, ytop, z - 0.01)
	var right := -_basis.x
	Pixel.add_quads(_st, text, origin, right, Vector3.DOWN, px, colour, Models.LIT_SIGN)


## A person standing at local `c` facing -z, in their own colours (Props.person).
func _person(c: Vector3, shirt: Color, trousers: Color) -> void:
	_st.append_from(Props.person(shirt, trousers), 0, Transform3D(_basis, _o + _basis * c))
	count += 1


## The ice-cream cart (a street vendor's two-wheeler): a cream chest with a pink skirt on two spoked
## wheels, a lid with the flavour tubs open at the front, handlebars behind and a kickstand ahead, a
## striped umbrella with a scalloped fringe, a lit cone on the name board and the vendor behind it.
func _cart(uv: Vector2) -> void:
	_place(uv)
	# Chassis rails and the two wheels at the ends of the axle.
	_b(Vector3(0, 0.3, 0), Vector3(1.5, 0.08, 0.1), STEEL)
	_b(Vector3(0, 0.34, -0.3), Vector3(1.4, 0.06, 0.06), STEEL)
	_b(Vector3(0, 0.34, 0.3), Vector3(1.4, 0.06, 0.06), STEEL)
	for x in [-0.82, 0.82]:
		_wheel(x, 0.34, 0.0, 0.34, 0.07)
	# The chest: a pink skirt under a cream body, a steel rim round the top.
	_b(Vector3(0, 0.5, 0), Vector3(1.5, 0.3, 0.84), PINK)
	_b(Vector3(0, 0.8, 0), Vector3(1.5, 0.34, 0.84), CREAM)
	_b(Vector3(0, 0.99, 0), Vector3(1.56, 0.04, 0.9), STEEL)
	# The lid: closed at the back, open at the front onto four tubs of ice cream.
	_r(Vector3(0, 1.08, 0.24), Vector3(1.46, 0.05, 0.42), Color("#bfe3ee"), Basis(Vector3.RIGHT, -0.18))
	_b(Vector3(0, 1.05, -0.2), Vector3(1.4, 0.08, 0.34), STEEL)
	var tubs := [PINK, Color("#f3e3b8"), Color("#9fd6b4"), Color("#6b4331")]
	for k in 4:
		_b(Vector3((k - 1.5) * 0.34, 1.1, -0.2), Vector3(0.28, 0.07, 0.28), tubs[k])
	# The name on a navy board across the skirt-high front, with a lit cone beside the words.
	_b(Vector3(0, 0.66, -0.43), Vector3(1.4, 0.32, 0.03), NAVY)
	_text("LODY U SYRENKI", -0.08, 0.77, -0.45, 0.019, Color("#fff3c4"))
	_b(Vector3(0.62, 0.55, -0.45), Vector3(0.14, 0.12, 0.02), Color("#d9a441"), Models.LIT_SIGN)
	_b(Vector3(0.62, 0.66, -0.45), Vector3(0.12, 0.1, 0.02), Color("#ffd6e4"), Models.LIT_SIGN)
	# Handlebars at the back, a kickstand at the front.
	_b(Vector3(-0.5, 0.9, 0.72), Vector3(0.05, 0.05, 0.6), STEEL)
	_b(Vector3(0.5, 0.9, 0.72), Vector3(0.05, 0.05, 0.6), STEEL)
	_b(Vector3(0, 1.1, 1.02), Vector3(1.05, 0.05, 0.05), STEEL)
	for x in [-0.5, 0.5]:
		_b(Vector3(x, 1.0, 1.02), Vector3(0.05, 0.2, 0.05), STEEL)
		_b(Vector3(x, 0.14, -0.58), Vector3(0.04, 0.28, 0.04), DARK)
	# The umbrella: a pole at the back corner, six stripes, a scalloped fringe and a finial.
	_b(Vector3(0.62, 1.4, 0.25), Vector3(0.05, 2.0, 0.05), STEEL)
	for k in 6:
		var c := PINK if k % 2 == 0 else CREAM
		_b(Vector3((k - 2.5) * 0.37 + 0.3, 2.36, 0.25), Vector3(0.37, 0.06, 2.1), c)
		_b(Vector3((k - 2.5) * 0.37 + 0.3, 2.28, -0.84), Vector3(0.37, 0.11, 0.05), c)
		_b(Vector3((k - 2.5) * 0.37 + 0.3, 2.28, 1.34), Vector3(0.37, 0.11, 0.05), c)
	_b(Vector3(0.3, 2.42, 0.25), Vector3(0.1, 0.1, 0.1), STEEL)
	# A cone with a scoop on the umbrella's top.
	_b(Vector3(0.3, 2.56, 0.25), Vector3(0.14, 0.22, 0.14), Color("#d9a441"))
	_b(Vector3(0.3, 2.74, 0.25), Vector3(0.22, 0.2, 0.22), PINK)
	# A chalk A-board on the ground in front.
	_r(Vector3(-1.1, 0.34, -0.95), Vector3(0.5, 0.62, 0.03), Color("#27302c"), Basis(Vector3.RIGHT, 0.2))
	_r(Vector3(-1.1, 0.34, -0.9), Vector3(0.5, 0.62, 0.03), Color("#27302c"), Basis(Vector3.RIGHT, -0.2))
	for k in 3:
		_r(Vector3(-1.1 - 0.06 * (k % 2), 0.46 - k * 0.12, -1.0), Vector3(0.3 - 0.06 * (k % 2), 0.025, 0.02), Color("#f4efe2"), Basis(Vector3.RIGHT, 0.2))
	_person(Vector3(0.0, 0.0, 0.75), Color("#f4f4f0"), Color("#2d3442"))


## The food truck: a step van, the box body a cream upper over a red band with chrome trim, a serving
## hatch with a striped flap awning on two poles, a lit string of bulbs, a counter, a griddle and
## shelves inside, chalk menu boards either side of the hatch and the name above it; a navy cab on
## the +u end with a slanted windscreen, mirror, grille, lamps and bumpers, four wheels in arches,
## an air-conditioner and a vent on the roof, a gas bottle at the back and the vendor inside.
func _truck(uv: Vector2) -> void:
	_place(uv)
	var wall := Color("#3b3430")
	var navy := Color("#2f3a4a")
	var gl := Color("#9bc3d6")
	# Chassis and wheels (four: two axles, in dark arches under the body).
	_b(Vector3(0.3, 0.52, 0), Vector3(5.7, 0.2, 1.5), DARK)
	for x in [-1.5, 2.2]:
		for z in [-0.98, 0.98]:
			_tyre_z(x, z, 0.44, 0.24)
			_b(Vector3(x, 1.0, z * 1.04), Vector3(1.2, 0.14, 0.08), DARK)
	# The floor, the back wall and the two ends of the box (x -2.5 to 1.7); the front keeps the hatch.
	_b(Vector3(-0.4, 0.74, 0), Vector3(4.1, 0.1, 1.9), DARK)
	_b(Vector3(-0.4, 1.85, 0.95), Vector3(4.2, 2.2, 0.1), wall)
	for x in [-2.5, 1.7]:
		_b(Vector3(x, 1.85, 0), Vector3(0.1, 2.2, 1.9), CREAM)
	# The roof with its rim, an air-conditioner, a vent and a lamp bar for the evening.
	_b(Vector3(-0.4, 3.0, 0), Vector3(4.5, 0.1, 2.15), CREAM)
	_b(Vector3(-0.4, 3.06, -1.08), Vector3(4.5, 0.1, 0.1), RED)
	_b(Vector3(-1.5, 3.25, 0.1), Vector3(1.0, 0.4, 0.75), STEEL)
	_b(Vector3(-1.5, 3.47, 0.1), Vector3(0.7, 0.05, 0.5), Color("#c4cacf"))
	_b(Vector3(0.7, 3.3, 0.35), Vector3(0.24, 0.5, 0.24), DARK)
	_b(Vector3(0.7, 3.58, 0.35), Vector3(0.34, 0.06, 0.34), STEEL)
	# The front: the red skirt, the chrome rub rail, the cream pillars and the name board above.
	_b(Vector3(-0.4, 1.0, -0.95), Vector3(4.2, 0.55, 0.1), RED)
	_b(Vector3(-0.4, 1.3, -1.01), Vector3(4.2, 0.05, 0.05), STEEL)
	for x in [-2.1, 1.3]:
		_b(Vector3(x, 1.8, -0.95), Vector3(0.8, 1.0, 0.1), CREAM)
	_b(Vector3(-0.4, 2.62, -0.95), Vector3(4.2, 0.62, 0.1), CREAM)
	_b(Vector3(-0.4, 2.62, -1.04), Vector3(3.9, 0.46, 0.03), Color("#fbf3dc"))
	_text("ZAPIEKANKI Z BULWARU", -0.4, 2.8, -1.07, 0.036, INK)
	# The hatch frame and the counter.
	_b(Vector3(-0.4, 2.3, -1.01), Vector3(2.6, 0.06, 0.06), DARK)
	_b(Vector3(-0.4, 1.4, -1.18), Vector3(2.6, 0.06, 0.44), STEEL)
	_b(Vector3(-0.4, 1.3, -1.2), Vector3(2.6, 0.1, 0.04), RED)
	# The chalk menu boards on the two pillars: a dark frame, the board, lines of chalk.
	for bx in [-2.1, 1.3]:
		_b(Vector3(bx, 1.85, -1.03), Vector3(0.7, 0.86, 0.04), Color("#6b4a30"))
		_b(Vector3(bx, 1.85, -1.07), Vector3(0.62, 0.78, 0.02), Color("#27302c"))
		for k in 4:
			var cw := 0.46 - (k % 2) * 0.14
			_b(Vector3(bx - 0.08 + (k % 2) * 0.07, 2.1 - k * 0.17, -1.095), Vector3(cw, 0.035, 0.01), Color("#f1ece0"))
	# The flap awning, propped on two poles, with a scalloped fringe; a string of bulbs under it.
	var tilt := Basis(Vector3.RIGHT, -0.45)
	for k in 6:
		var ax := -1.4 + k * 0.4
		var c := RED if k % 2 == 0 else CREAM
		_r(Vector3(ax, 2.24, -1.38), Vector3(0.4, 0.05, 0.86), c, tilt)
		_b(Vector3(ax, 1.9, -1.75), Vector3(0.4, 0.12, 0.04), c)
	for x in [-1.6, 0.8]:
		_b(Vector3(x, 1.65, -1.76), Vector3(0.04, 0.5, 0.04), STEEL)
	for k in 5:
		_b(Vector3(-1.4 + k * 0.56, 2.04, -1.5), Vector3(0.07, 0.07, 0.07), Color("#ffd98a"), Models.LIT_SIGN)
	# Inside: the vendor, a griddle and a fryer on a steel table, shelves with jars on the back wall.
	_b(Vector3(-1.2, 1.12, 0.1), Vector3(1.0, 0.7, 0.55), STEEL)
	_b(Vector3(-1.2, 1.5, 0.1), Vector3(0.9, 0.08, 0.5), DARK)
	_b(Vector3(0.5, 1.2, 0.5), Vector3(0.5, 0.9, 0.4), STEEL)
	_b(Vector3(-0.3, 2.0, 0.88), Vector3(2.4, 0.04, 0.12), Color("#6b4a30"))
	var jars := [Color("#d9534f"), Color("#e8c14a"), Color("#8dbf6a"), Color("#f4f1de"), Color("#d9534f")]
	for k in 5:
		_b(Vector3(-1.2 + k * 0.5, 2.15, 0.86), Vector3(0.2, 0.22, 0.2), jars[k])
	_person(Vector3(0.0, 0.8, 0.35), Color("#c8282a"), Color("#2d3442"))
	# The cab: lower body, glazed upper cabin, a slanted windscreen, side window, door line, mirror.
	_b(Vector3(1.83, 1.3, 0), Vector3(0.16, 1.2, 1.9), navy)
	_b(Vector3(2.5, 1.0, 0), Vector3(1.2, 0.9, 1.9), navy)
	_b(Vector3(2.35, 1.95, 0), Vector3(0.9, 0.7, 1.9), navy)
	_b(Vector3(2.3, 2.34, 0), Vector3(1.0, 0.08, 1.96), CREAM)
	_r(Vector3(2.82, 1.95, 0), Vector3(0.05, 0.72, 1.7), gl, Basis(Vector3.BACK, 0.35))
	_b(Vector3(2.35, 1.95, -0.96), Vector3(0.7, 0.55, 0.04), gl)
	_b(Vector3(2.35, 1.3, -0.96), Vector3(0.9, 0.04, 0.04), DARK)
	_b(Vector3(2.0, 1.3, -0.96), Vector3(0.04, 1.0, 0.04), DARK)
	_b(Vector3(2.45, 1.2, -0.97), Vector3(0.14, 0.04, 0.04), STEEL)
	_b(Vector3(2.9, 1.75, -1.12), Vector3(0.06, 0.34, 0.12), DARK)
	_b(Vector3(2.88, 1.75, -1.04), Vector3(0.04, 0.04, 0.16), DARK)
	# The cab's front: grille, two lamps, bumper; the rear bumper and a number plate each end.
	_b(Vector3(3.1, 1.0, 0), Vector3(0.05, 0.4, 0.9), STEEL)
	for z in [-0.7, 0.7]:
		_b(Vector3(3.11, 1.05, z), Vector3(0.05, 0.22, 0.3), Color("#fff3c4"), Models.HEAD_LAMP)
	_b(Vector3(3.15, 0.66, 0), Vector3(0.14, 0.16, 1.9), STEEL)
	_b(Vector3(3.23, 0.66, 0), Vector3(0.03, 0.1, 0.4), CREAM)
	_b(Vector3(-2.6, 0.62, 0), Vector3(0.14, 0.14, 1.9), STEEL)
	_b(Vector3(-2.52, 0.5, -0.8), Vector3(0.04, 0.1, 0.2), Color("#c8282a"), Models.TAIL_LAMP)
	_b(Vector3(-2.52, 0.5, 0.8), Vector3(0.04, 0.1, 0.2), Color("#c8282a"), Models.TAIL_LAMP)
	# A gas bottle hung at the back on a bracket.
	_b(Vector3(-2.85, 1.0, 0.6), Vector3(0.3, 0.7, 0.3), Color("#d8d4c8"))
	_b(Vector3(-2.85, 1.39, 0.6), Vector3(0.14, 0.08, 0.14), STEEL)
	_b(Vector3(-2.7, 0.95, 0.6), Vector3(0.12, 0.06, 0.06), STEEL)
