extends "res://scripts/place.gd"
## Fabryka Norblina's lane (F, 2026-12-22: "it is modelled, but there is no life, just houses
## standing"): what the revitalised works' street carries between its old halls, from the 2025 street
## photographs (docs/areas/norblin.md): the gate and its sign on Żelazna, ten café gardens with their
## own tables and chairs, the bars' boards, bulbs strung across the lane under black pendant lamps, the
## old machines on their rail trolleys and iron plates, the small stage, a silver drinks trailer, the
## little old car full of flowers, the narrow-gauge rails in the west plaza's paving.
##
## The tables are norblin_life.gd's plan, the same one crowds.gd seats the guests by. Everything is
## poured in the actors' material (no draw call of its own); the sails, the parasols and the flowers
## stand only in Lato. The heavy things (machines, stage, trailer, car, gate piers, big pots) are
## solid; tables and chairs are not, like every café garden in the city, and the middle of the lane
## (v -2.3..2.3) is clear.
##
## Boxes are placed by lane point: x = -u (so that the basis is right-handed), y up, z = +v (south).

const Props := preload("res://scripts/props.gd")
const Models := preload("res://scripts/models.gd")
const Pixel := preload("res://scripts/pixel_font.gd")
const Life := preload("res://scripts/norblin_life.gd")

const IRON := Color("#2b2d30")
const RUST := Color("#7a4a30")
const RUST_DARK := Color("#573626")
const STEEL := Color("#9aa0a6")
const SILVER := Color("#c9ced2")
const CREAM := Color("#efe6d2")
const WOOD := Color("#9a6b3f")
const LEAF := Color("#4f7a3a")
const TEAL := Color("#2a7f80")
const BULB := Color("#ffd08a")
const COPPER := Color("#a2552f")

## The bars' boards on the houses' fronts: [text, u of the middle, v of the face, height of the top,
## pixel (m), board colour, letters]. All parodies; NORBLIN on the gate is the place's own name.
const BOARDS := [
	["WIŚNIA I KROPKA", 5.0, -7.75, 5.0, 0.098, "#4a1420", "#ffb3a8"],
	["UWAGA PIANA", 16.0, -7.75, 5.0, 0.115, "#2b2418", "#ffcf4a"],
	["KAKTUS NA KACU", 27.4, -7.75, 5.0, 0.105, "#123c3a", "#8ff0c0"],
	["BUZIA PEŁNA", 55.0, -7.6, 4.5, 0.108, "#26282b", "#fff0d0"],
	["HUMUS ZA ROGIEM", 82.6, -7.55, 4.5, 0.098, "#5a3018", "#ffd9a0"],
	["OŚLI KAPEĆ", 98.4, -7.45, 4.5, 0.108, "#b85f14", "#fff6e0"],
	["FUD TAUN", 141.0, -15.9, 5.4, 0.15, "#7a1d1a", "#ffe3c0"],
]
## The two south houses' boards, on their gate-side ends (facing Żelazna): [text, u of the face, v of the
## middle, height of the top, pixel (m), board colour, letters].
const END_BOARDS := [
	["FOCH", 10.75, 9.0, 5.0, 0.12, "#e6e0d2", "#8a4a34"],
	["PIEKARNIA POD WALCEM", 50.35, 13.6, 3.9, 0.085, "#573626", "#ffd9a0"],
]
## Bulb strings across the lane: from the north eaves to the south side (u north, u south, v south).
const STRINGS := [[1.5, 4.5, 3.4], [8.0, 11.5, 3.6], [14.5, 12.0, 3.6], [14.5, 19.0, 3.6], [22.0, 19.5, 3.6], [22.0, 27.0, 3.6],
	[31.0, 27.5, 3.6], [31.0, 36.5, 3.6], [47.0, 40.5, 3.6], [47.0, 54.0, 6.0], [58.0, 54.5, 6.0], [58.0, 63.5, 6.0],
	[67.5, 64.0, 6.0], [78.5, 71.0, 6.0], [78.5, 85.0, 6.0], [89.0, 85.5, 6.0], [89.0, 95.0, 6.0], [100.0, 95.5, 6.0],
	[100.0, 102.8, 6.0]]
const STRING_V := -7.7
const STRING_Y := 4.35
const SAG := 0.5

## Potted green: [u, v, kind] (palm: a teal pot with a palm; tub: a barrel of flowers; cube: the
## plaza's white and red cubes with an oleander).
const POTS := [[0.6, -3.1, "tub"], [10.7, -3.0, "tub"], [21.6, -2.9, "tub"], [33.0, -3.2, "tub"],
	[46.6, -6.4, "palm"], [60.8, -3.2, "palm"], [68.6, -4.4, "palm"], [65.6, -3.4, "palm"],
	[77.0, -3.2, "tub"], [92.8, -3.2, "tub"], [51.6, 5.2, "palm"], [70.0, 5.2, "palm"], [80.0, 5.2, "palm"], [102.0, 5.2, "palm"],
	[119.4, -12.6, "cube"], [132.4, -14.2, "cube"], [139.0, -14.2, "cube"], [145.6, -12.4, "cube"], [126.4, -10.2, "cube"],
	[1.0, 4.4, "tub"], [9.8, 9.2, "palm"]]
const FLOWERS := ["#e8a6b8", "#c8282a", "#f2c12e", "#f4f2ec", "#7a52b8", "#e8762a"]
const HEATERS := [[7.6, -7.0], [14.3, -7.2], [21.8, -6.6], [32.4, -6.6], [56.4, -7.1], [63.6, -6.4], [80.4, -7.1], [99.8, -7.0],
	[126.4, -14.8], [133.8, -13.0], [5.4, 4.6]]
## Shade in Lato: [u0, u1, v0, v1, height at v0, height at v1, colour]. Narrow and up against the
## fronts, so that the guests are seen from the camera's side.
const SAILS := [[11.4, 20.8, -7.7, -6.45, 3.0, 2.6, "#e9dcc0"], [94.0, 102.4, -7.5, -6.45, 3.0, 2.6, "#efe6d2"],
	[77.4, 87.0, -7.6, -6.45, 3.0, 2.6, "#c9a070"], [47.0, 62.6, -7.7, -6.45, 3.0, 2.6, "#33363a"],
	[1.0, 9.4, -7.7, -6.45, 3.0, 2.6, "#7c2f28"], [22.6, 31.6, -7.7, -6.45, 3.0, 2.6, "#2a8f8a"]]

var _st: SurfaceTool
var _sum: SurfaceTool
var _basis: Basis
var _body: StaticBody3D


func build() -> void:
	_st = SurfaceTool.new()
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_sum = SurfaceTool.new()
	_sum.begin(Mesh.PRIMITIVE_TRIANGLES)
	_basis = Basis(Vector3(-Life.A.x, 0.0, -Life.A.y), Vector3.UP, Vector3(Life.B.x, 0.0, Life.B.y)).orthonormalized()
	_body = StaticBody3D.new()
	_body.name = "NorblinSolids"
	_body.set_meta(&"solid", &"prop")
	_gate()
	for id: String in Life.VENUES:
		_garden(Life.VENUES[id])
	for b: Array in BOARDS:
		_board(b)
	for b: Array in END_BOARDS:
		_end_board(b)
	for s: Array in STRINGS:
		_string(s)
	for p: Array in POTS:
		_pot(p)
	for h: Array in HEATERS:
		Props.add_patio_heater(_st, Transform3D(_basis, _p(h[0], h[1])))
		count += 1
	for s: Array in SAILS:
		_sail(s)
	_square()
	_stage()
	_trailer(Vector2(133.0, -6.9))
	_flower_car(Vector2(105.8, 8.6))
	_plaza()
	part(_body)
	var anchor := Life.centre()
	pour(_st, true, "NorblinLane", anchor)
	pour_summer(_sum, true, "NorblinLaneLato", anchor)


## A lane point on the ground, `y` metres up.
func _p(u: float, v: float, y := 0.0) -> Vector3:
	var p := Life.at(u, v)
	return Vector3(p.x, map.ground_height(p.x, p.y) + y, p.y)


## A box standing off the point `o` (from `_p`): `c` = [along u, up, along v], `s` its size the same way.
func _b(o: Vector3, c: Vector3, s: Vector3, colour: Color, part_ := Props.FIXED, rot := Basis.IDENTITY, st: SurfaceTool = null) -> void:
	var b := _basis * rot
	Props.obox(_st if st == null else st, o + b * Vector3(-c.x, c.y, c.z), b, s, colour, part_)


func _solid(o: Vector3, size: Vector3) -> void:
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	cs.transform = Transform3D(_basis, o + Vector3(0.0, size.y * 0.5, 0.0))
	_body.add_child(cs)


## A line of pixel text centred on `mid` (its top edge), readable from the side `n` (lane way: +1 south,
## -1 north), lit after dark.
func _text(text: String, mid: Vector3, px: float, colour: Color, n := 1.0) -> void:
	var right := _basis.x * n
	Pixel.add_quads(_st, text, mid - right * (Pixel.width(text) * px * 0.5), right, Vector3.DOWN, px, colour, Models.LIT_SIGN)


## The gate on Żelazna: two brick piers on the houses' corners, a riveted iron lattice across and the
## oval NORBLIN shield in its middle, read from the street and from the lane.
func _gate() -> void:
	var u := -8.7
	var o := _p(u, 0.3)
	for v: float in [-2.2, 2.75]:
		var q := _p(u, v)
		_b(q, Vector3(0, 2.3, 0), Vector3(0.6, 4.6, 0.5), Color("#8a4a34"))
		_b(q, Vector3(0, 4.7, 0), Vector3(0.76, 0.2, 0.66), CREAM)
		_solid(q, Vector3(0.6, 4.6, 0.5))
	for y: float in [4.0, 5.0]:
		_b(o, Vector3(0, y, 0), Vector3(0.16, 0.12, 4.8), IRON)
	for k in 8:
		var z := -2.1 + k * 0.6
		_b(o, Vector3(0, 4.5, z), Vector3(0.07, 1.16, 0.07), IRON, Props.FIXED, Basis(Vector3.RIGHT, 0.5 if k % 2 == 0 else -0.5))
	# the shield: an oval of three slabs with a copper rim behind
	for r: Array in [[3.5, 0.62, 0.0], [3.1, 0.98, 0.05], [2.5, 1.24, 0.1]]:
		_b(o, Vector3(0, 4.55, 0), Vector3(0.22 + float(r[2]), float(r[1]) + 0.12, float(r[0]) + 0.12), COPPER)
		_b(o, Vector3(0, 4.55, 0), Vector3(0.42 + float(r[2]), float(r[1]), float(r[0])), Color("#17202a"))
	for side: float in [-1.0, 1.0]:
		var right := _basis.z * -side
		var mid := o + Vector3(0, 4.83, 0) + _basis.x * side * 0.29
		Pixel.add_quads(_st, "NORBLIN", mid - right * (Pixel.width("NORBLIN") * 0.034), right, Vector3.DOWN, 0.068, Color("#ffe2b0"), Models.LIT_SIGN)
	count += 4


## A garden's tables and chairs, each table with a small light on it.
func _garden(ven: Dictionary) -> void:
	var chairs: Array = ven["chairs"]
	var top := Color(str(ven["top"])) if str(ven["top"]) != "" else WOOD
	var k := 0
	for t: Array in ven["tables"]:
		var kind := str(t[0])
		var o := _p(t[1], t[2])
		# the lane's frame has u against x, so a turn in (u, v) is the same turn about y
		var rot := Basis(Vector3.UP, Life.turn_of(t))
		var high := kind == "high"
		var y := 1.06 if high else (0.46 if kind == "low" else 0.75)
		match kind:
			"long":
				_b(o, Vector3(0, y, 0), Vector3(2.5, 0.06, 0.8), top, Props.FIXED, rot)
				for x: float in [-0.95, 0.95]:
					_b(o, Vector3(x, y * 0.5, 0), Vector3(0.08, y, 0.6), IRON, Props.FIXED, rot)
			"high":
				_b(o, Vector3(0, 0.51, 0), Vector3(0.56, 1.02, 0.56), top, Props.FIXED, rot)
				_b(o, Vector3(0, 0.45, 0), Vector3(0.6, 0.1, 0.6), IRON, Props.FIXED, rot)
				_round(o, y, 0.78, top.lightened(0.12), rot)
			"four":
				_b(o, Vector3(0, y * 0.5, 0), Vector3(0.1, y, 0.1), IRON, Props.FIXED, rot)
				_b(o, Vector3(0, 0.03, 0), Vector3(0.5, 0.05, 0.5), IRON, Props.FIXED, rot)
				_b(o, Vector3(0, y, 0), Vector3(0.86, 0.05, 1.0), top, Props.FIXED, rot)
			_:
				_b(o, Vector3(0, y * 0.5, 0), Vector3(0.09, y, 0.09), IRON, Props.FIXED, rot)
				_round(o, y, 0.74, top, rot)
		_b(o, Vector3(0.1, y + 0.1, 0.06), Vector3(0.09, 0.14, 0.09), BULB, Models.LIT_SIGN, rot)
		_b(o, Vector3(-0.2, y + 0.09, -0.12), Vector3(0.09, 0.12, 0.09), Color("#e9b23c") if k % 2 == 0 else Color("#b8323a"), Props.FIXED, rot)
		if kind == "long":
			for z: float in [-0.72, 0.72]:
				_b(o, Vector3(0, 0.42, z), Vector3(2.5, 0.06, 0.34), top.darkened(0.12), Props.FIXED, rot)
				for x: float in [-1.0, 1.0]:
					_b(o, Vector3(x, 0.2, z), Vector3(0.07, 0.4, 0.3), IRON, Props.FIXED, rot)
		else:
			for s: Array in Life.seats_of(t):
				_chair(s, kind, Color(str(chairs[k % chairs.size()])))
				k += 1
		count += 1
		k += 1


## A round top of two crossed slabs.
func _round(o: Vector3, y: float, d: float, colour: Color, rot: Basis) -> void:
	_b(o, Vector3(0, y, 0), Vector3(d, 0.05, d * 0.68), colour, Props.FIXED, rot)
	_b(o, Vector3(0, y - 0.025, 0), Vector3(d * 0.68, 0.05, d), colour, Props.FIXED, rot)


## The seat under a guest's place `s` ([u, v, du, dv]): a stool at the high tables, a deep woven
## armchair in the lounge, a chair elsewhere.
func _chair(s: Array, kind: String, colour: Color) -> void:
	var p := _p(s[0], s[1])
	var xf := Transform3D(Basis(Vector3.UP, Life.yaw_of(s[2], s[3])), p)  # -z looks at the table
	match kind:
		"high":
			Props._xbox(_st, xf, Vector3(0, 0.35, 0), Vector3(0.07, 0.7, 0.07), IRON)
			Props._xbox(_st, xf, Vector3(0, 0.71, 0), Vector3(0.36, 0.07, 0.36), colour)
			Props._xbox(_st, xf, Vector3(0, 0.03, 0), Vector3(0.36, 0.05, 0.36), IRON)
		"low":
			Props._xbox(_st, xf, Vector3(0, 0.2, 0), Vector3(0.74, 0.3, 0.7), colour)
			Props._xbox(_st, xf, Vector3(0, 0.56, 0.32), Vector3(0.74, 0.5, 0.1), colour.darkened(0.08))
			for x: float in [-0.36, 0.36]:
				Props._xbox(_st, xf, Vector3(x, 0.44, 0.02), Vector3(0.09, 0.22, 0.64), colour.darkened(0.08))
		_:
			Props._xbox(_st, xf, Vector3(0, 0.44, 0), Vector3(0.42, 0.05, 0.42), colour)
			Props._xbox(_st, xf, Vector3(0, 0.68, 0.2), Vector3(0.42, 0.42, 0.05), colour)
			for x: float in [-0.17, 0.17]:
				Props._xbox(_st, xf, Vector3(x, 0.21, 0), Vector3(0.05, 0.42, 0.36), IRON)


## A bar's board on its front: a lit name on a painted box, a warm strip under it washing the wall.
func _board(b: Array) -> void:
	var text := str(b[0])
	var px := float(b[4])
	var w := Pixel.width(text) * px + px * 8.0
	var h := px * 11.5
	var o := _p(b[1], b[2])
	var top := float(b[3])
	_b(o, Vector3(0, top - h * 0.5, -0.28), Vector3(w, h, 0.56), Color(str(b[5])))
	_text(text, o + Vector3(0, top - px * 2.6, 0) + _basis.z * 0.02, px, Color(str(b[6])))
	_b(o, Vector3(0, top - h - 0.05, -0.1), Vector3(w * 0.96, 0.07, 0.1), BULB, Models.LIT_SIGN)
	count += 1


## A board on a house's end wall, read from the gate's side.
func _end_board(b: Array) -> void:
	var text := str(b[0])
	var px := float(b[4])
	var w := Pixel.width(text) * px + px * 8.0
	var h := px * 11.5
	var o := _p(b[1], b[2])
	_b(o, Vector3(0.28, float(b[3]) - h * 0.5, 0), Vector3(0.56, h, w), Color(str(b[5])))
	var right := -_basis.z
	var mid := o + Vector3(0, float(b[3]) - px * 2.6, 0) + _basis.x * 0.02
	Pixel.add_quads(_st, text, mid - right * (Pixel.width(text) * px * 0.5), right, Vector3.DOWN, px, Color(str(b[6])), Models.LIT_SIGN)
	_b(o, Vector3(0.1, float(b[3]) - h - 0.05, 0), Vector3(0.1, 0.07, w * 0.96), BULB, Models.LIT_SIGN)
	count += 1


## A string of bulbs over the lane on a sagging wire, a black pendant lamp in its middle.
func _string(s: Array) -> void:
	var a := _p(s[0], STRING_V, STRING_Y)
	var b := _p(s[1], s[2], STRING_Y)
	var n := maxi(5, int(a.distance_to(b) / 1.3))
	var last := a
	for k in range(1, n + 1):
		var f := float(k) / n
		var q := a.lerp(b, f) - Vector3(0, SAG * 4.0 * f * (1.0 - f), 0)
		Props.beam(_st, last, q, 0.03, 0.03, IRON)
		last = q
		if k < n:
			_b(q, Vector3(0, -0.12, 0), Vector3(0.18, 0.2, 0.18), BULB, Models.LIT_SIGN)
	var m := a.lerp(b, 0.5) - Vector3(0, SAG, 0)
	_b(m, Vector3(0, -0.2, 0), Vector3(0.05, 0.4, 0.05), IRON)
	_b(m, Vector3(0, -0.46, 0), Vector3(0.5, 0.16, 0.5), IRON)
	_b(m, Vector3(0, -0.57, 0), Vector3(0.34, 0.06, 0.34), Color("#fff0c8"), Models.LIT_SIGN)
	if float(s[2]) < 3.5:  # no house behind this end: a post
		_b(_p(s[1], s[2]), Vector3(0, STRING_Y * 0.5, 0), Vector3(0.12, STRING_Y, 0.12), IRON)
	count += 1


func _pot(p: Array) -> void:
	var o := _p(p[0], p[1])
	var n := POTS.find(p)
	var flower := Color(FLOWERS[n % FLOWERS.size()])
	match str(p[2]):
		"palm":
			_b(o, Vector3(0, 0.36, 0), Vector3(0.72, 0.72, 0.72), TEAL)
			_b(o, Vector3(0, 0.74, 0), Vector3(0.6, 0.06, 0.6), RUST_DARK)
			_b(o, Vector3(0, 1.35, 0), Vector3(0.16, 1.2, 0.16), Color("#7a5a3a"))
			for k in 6:
				var turn := Basis(Vector3.UP, k * TAU / 6.0 + n)
				_b(o + Vector3(0, 1.98, 0), Vector3(-0.5, 0.0, 0), Vector3(1.05, 0.05, 0.24), LEAF.lightened(0.06 * (k % 3)), Props.FIXED,
						turn * Basis(Vector3.FORWARD, 0.42))
			_solid(o, Vector3(0.72, 1.4, 0.72))
		"tub":
			_b(o, Vector3(0, 0.34, 0), Vector3(0.74, 0.68, 0.5), WOOD)
			_b(o, Vector3(0, 0.34, 0), Vector3(0.5, 0.62, 0.74), WOOD)
			for y: float in [0.14, 0.54]:
				_b(o, Vector3(0, y, 0), Vector3(0.68, 0.06, 0.68), IRON)
			_b(o, Vector3(0, 0.76, 0), Vector3(0.62, 0.2, 0.62), LEAF)
			_flowers(o, 0.92, 0.22, flower)
			_solid(o, Vector3(0.74, 0.8, 0.74))
		_:
			_b(o, Vector3(0, 0.42, 0), Vector3(0.9, 0.84, 0.9), Color("#c5302a") if n % 2 == 0 else Color("#eeeae2"))
			_b(o, Vector3(0, 1.2, 0), Vector3(0.8, 0.8, 0.8), LEAF.darkened(0.1))
			_b(o, Vector3(0, 1.66, 0), Vector3(0.5, 0.3, 0.5), LEAF)
			_flowers(o, 1.86, 0.2, flower)
			_solid(o, Vector3(0.9, 1.5, 0.9))
	count += 1


## A few blossoms at height `y` round `o`: Lato only.
func _flowers(o: Vector3, y: float, r: float, colour: Color) -> void:
	for k in 4:
		var a := k * TAU / 4.0 + 0.5
		_b(o, Vector3(cos(a) * r, y, sin(a) * r), Vector3(0.2, 0.14, 0.2), colour, Props.FIXED, Basis.IDENTITY, _sum)


## A canvas over a garden's back row, let down from the front on two posts (Lato).
func _sail(s: Array) -> void:
	var len_ := float(s[1]) - float(s[0])
	var d := float(s[3]) - float(s[2])
	var o := _p((float(s[0]) + float(s[1])) * 0.5, (float(s[2]) + float(s[3])) * 0.5)
	var tilt := atan2(float(s[4]) - float(s[5]), d)
	var y := (float(s[4]) + float(s[5])) * 0.5
	var c := Color(str(s[6]))
	_b(o, Vector3(0, y, 0), Vector3(len_, 0.05, d / cos(tilt)), c, Props.FIXED, Basis(Vector3.RIGHT, tilt), _sum)
	_b(o, Vector3(0, float(s[5]) - 0.12, d * 0.5 + 0.03), Vector3(len_, 0.22, 0.04), c.darkened(0.12), Props.FIXED, Basis.IDENTITY, _sum)
	for x: float in [-len_ * 0.5 + 0.1, len_ * 0.5 - 0.1]:
		_b(o, Vector3(x, float(s[5]) * 0.5, d * 0.5), Vector3(0.07, float(s[5]), 0.07), IRON, Props.FIXED, Basis.IDENTITY, _sum)
	count += 1


## A wheel standing across the lane (its axle along v), or along it.
func _wheel(o: Vector3, c: Vector3, d: float, t: float, colour: Color, along := true) -> void:
	# each slab a step thicker than the last, so that no two caps lie in one plane
	for q: Vector3 in [Vector3(1.0, 0.55, 0.0), Vector3(0.55, 1.0, 0.05), Vector3(0.84, 0.84, 0.1)]:
		var s := Vector3(d * q.x, d * q.y, t + q.z) if along else Vector3(t + q.z, d * q.y, d * q.x)
		_b(o, c, s, colour.lightened(0.02 * q.x))
	_b(o, c, Vector3(d * 0.24, d * 0.24, t + 0.2) if along else Vector3(t + 0.2, d * 0.24, d * 0.24), IRON)


## The machine square: rusted iron plates in the paving and three of the works' machines on their
## trolleys: a rolling mill, a steam engine's flywheel and an eccentric press.
func _square() -> void:
	for g: Array in [[35.0, -8.6, 2.6, 1.8], [44.6, -2.9, 2.2, 1.6], [34.9, -12.6, 2.6, 2.2], [107.2, -4.4, 2.4, 2.0]]:
		var plate := _p(g[0], g[1])
		_b(plate, Vector3(0, 0.03, 0), Vector3(g[2], 0.06, g[3]), RUST)
		for k in 4:
			_b(plate, Vector3((k - 1.5) * float(g[2]) * 0.24, 0.07, 0), Vector3(0.06, 0.05, float(g[3]) * 0.94), RUST_DARK)
	# the rolling mill
	var m := _p(35.0, -8.6, 0.06)
	_trolley(m, 2.3, 1.3)
	for x: float in [-0.62, 0.62]:
		_b(m, Vector3(x, 1.28, 0), Vector3(0.3, 1.5, 0.8), Color("#3f5a4c"))
		_b(m, Vector3(x, 2.1, 0), Vector3(0.44, 0.16, 0.94), Color("#34493e"))
		_b(m, Vector3(x, 2.34, 0), Vector3(0.12, 0.36, 0.12), STEEL)
	for y: float in [1.05, 1.5]:
		_b(m, Vector3(0, y, 0), Vector3(1.6, 0.3, 0.42), STEEL)
		_b(m, Vector3(0, y, 0), Vector3(1.58, 0.42, 0.3), STEEL)
	_wheel(m, Vector3(-1.02, 1.3, 0), 0.9, 0.1, RUST, false)
	_solid(m, Vector3(2.3, 2.3, 1.3))
	# the flywheel
	var f := _p(34.9, -12.6, 0.06)
	_trolley(f, 2.4, 1.5)
	_wheel(f, Vector3(-0.2, 1.75, 0.2), 2.3, 0.22, Color("#8c2f26"))
	_b(f, Vector3(-0.2, 1.1, -0.35), Vector3(0.5, 1.3, 0.5), IRON)
	_b(f, Vector3(0.75, 0.9, -0.2), Vector3(0.6, 0.7, 0.6), RUST)
	_solid(f, Vector3(2.4, 2.6, 1.5))
	# the eccentric press at the lane's side
	var e := _p(107.2, -4.4, 0.06)
	_trolley(e, 1.6, 1.4)
	_b(e, Vector3(0, 1.4, -0.3), Vector3(0.9, 1.8, 0.6), Color("#3c4b5e"))
	_b(e, Vector3(0, 2.0, 0.2), Vector3(0.8, 0.7, 0.7), Color("#3c4b5e"))
	_b(e, Vector3(0, 0.72, 0.25), Vector3(1.0, 0.24, 0.8), STEEL)
	_wheel(e, Vector3(-0.62, 2.0, -0.1), 1.2, 0.14, RUST, false)
	_solid(e, Vector3(1.6, 2.4, 1.4))
	# a timber-topped iron beam on the square's edge, to sit on and look at them
	var o := _p(44.9, -6.0)
	_b(o, Vector3(0, 0.22, 0), Vector3(0.5, 0.44, 2.6), RUST_DARK)
	_b(o, Vector3(0, 0.47, 0), Vector3(0.58, 0.06, 2.68), WOOD)
	count += 5


## A low iron rail trolley under a machine, `l` along the lane and `w` across.
func _trolley(o: Vector3, l: float, w: float) -> void:
	_b(o, Vector3(0, 0.44, 0), Vector3(l, 0.18, w), RUST_DARK)
	for x: float in [-l * 0.32, l * 0.32]:
		for z: float in [-w * 0.42, w * 0.42]:
			_wheel(o, Vector3(x, 0.2, z), 0.4, 0.1, IRON)
	for z: float in [-w * 0.42, w * 0.42]:
		_b(o, Vector3(0, 0.025, z), Vector3(l + 0.9, 0.05, 0.07), STEEL)


## The small stage at the square's north end: a timber podium, a steel frame with four lamps, a drum kit
## and two amplifiers. The players are crowds.gd's `norblin_scena` staff, there in opening hours.
func _stage() -> void:
	var o := _p(39.8, -9.6)
	_b(o, Vector3(0, 0.2, 0), Vector3(5.0, 0.4, 3.0), IRON)
	_b(o, Vector3(0, 0.41, 0), Vector3(5.04, 0.03, 3.04), WOOD)
	_solid(o, Vector3(5.0, 0.42, 3.0))
	for x: float in [-2.4, 2.4]:
		_b(o, Vector3(x, 1.9, -1.35), Vector3(0.12, 3.0, 0.12), IRON)
		_b(o, Vector3(x * 0.86, 0.84, -0.9), Vector3(0.6, 0.8, 0.45), Color("#1c1d20"))
		_b(o, Vector3(x * 0.86, 0.84, -0.66), Vector3(0.44, 0.6, 0.03), Color("#55585e"))
	_b(o, Vector3(0, 3.4, -1.35), Vector3(4.92, 0.14, 0.14), IRON)
	_b(o, Vector3(0, 2.2, -1.42), Vector3(4.6, 2.1, 0.05), Color("#3a1f2a"))
	var lamps := ["#ff7a4a", "#ffd08a", "#ff5a8a", "#8ac8ff"]
	for k in 4:
		_b(o, Vector3(-1.65 + k * 1.1, 3.24, -1.2), Vector3(0.24, 0.22, 0.24), Color(lamps[k]), Models.LIT_SIGN)
	_text("GRAMY NA BLACHACH", o + Vector3(0, 2.95, 0) + _basis.z * -1.38, 0.036, Color("#ffd08a"))
	# drums
	_wheel(o, Vector3(0, 0.76, -0.8), 0.62, 0.36, Color("#b8322a"))
	for d: Array in [[-0.45, 0.86, -0.75, 0.34], [0.45, 0.8, -0.75, 0.38]]:
		_b(o, Vector3(d[0], d[1], d[2]), Vector3(d[3], 0.26, d[3]), Color("#b8322a"))
		_b(o, Vector3(d[0], float(d[1]) + 0.14, d[2]), Vector3(d[3], 0.03, d[3]), CREAM)
	for x: float in [-0.8, 0.85]:
		_b(o, Vector3(x, 0.98, -0.85), Vector3(0.04, 1.1, 0.04), STEEL)
		_b(o, Vector3(x, 1.54, -0.85), Vector3(0.5, 0.03, 0.5), Color("#d9b44a"))
	for x: float in [-1.0, 1.0]:
		_b(o, Vector3(x, 1.1, 0.6), Vector3(0.04, 1.4, 0.04), IRON)
		_b(o, Vector3(x, 1.82, 0.64), Vector3(0.09, 0.09, 0.16), IRON)
	count += 1


## The silver drinks trailer against the brick hall, its hatch to the plaza (north).
func _trailer(uv: Vector2) -> void:
	var o := _p(uv.x, uv.y)
	_b(o, Vector3(0, 1.45, 0), Vector3(4.4, 1.7, 2.0), SILVER)
	_b(o, Vector3(0, 1.45, 0), Vector3(4.7, 1.3, 1.84), SILVER.lightened(0.05))
	_b(o, Vector3(0, 2.36, 0), Vector3(4.0, 0.16, 1.7), SILVER.lightened(0.1))
	_b(o, Vector3(0, 0.52, 0), Vector3(4.2, 0.16, 1.8), IRON)
	for y: float in [0.9, 1.2]:
		_b(o, Vector3(0, y, 0), Vector3(4.44, 0.03, 2.04), STEEL)
	for z: float in [-0.94, 0.94]:
		_wheel(o, Vector3(0.2, 0.36, z), 0.72, 0.2, Models.TYRE)
	_b(o, Vector3(-2.9, 0.5, 0), Vector3(1.3, 0.1, 0.1), IRON)
	_b(o, Vector3(0.2, 1.7, -1.0), Vector3(2.6, 0.9, 0.06), Color("#ffdf9e"), Models.LIT_SIGN)
	_b(o, Vector3(0.2, 1.22, -1.16), Vector3(2.8, 0.06, 0.4), WOOD)
	_b(o, Vector3(0.2, 2.3, -1.36), Vector3(2.8, 0.05, 0.9), Color("#c5302a"), Props.FIXED, Basis(Vector3.RIGHT, -0.25))
	_b(o, Vector3(0, 2.86, 0), Vector3(4.3, 0.66, 0.16), Color("#1c1d20"))
	for side: float in [-1.0, 1.0]:
		_text("NAPÓJ ZA NAPOJEM", o + Vector3(0, 3.08, 0) + _basis.z * side * 0.1, 0.042, Color("#ffe3a0"), side)
	_solid(o, Vector3(4.7, 2.4, 2.0))
	count += 1


## The little pale-blue old car parked for good in the gap by the rolling hall, flowers out of its roof and boot.
func _flower_car(uv: Vector2) -> void:
	var o := _p(uv.x, uv.y)
	var blue := Color("#9cc3d6")
	_b(o, Vector3(0, 0.56, 0), Vector3(1.4, 0.5, 3.0), blue)
	_b(o, Vector3(0, 0.98, 0.15), Vector3(1.24, 0.42, 1.5), Color("#2a3a44"))
	_b(o, Vector3(0, 1.22, 0.15), Vector3(1.26, 0.08, 1.4), blue.lightened(0.08))
	for z: float in [-1.0, 1.0]:
		for x: float in [-0.66, 0.66]:
			_wheel(o, Vector3(x, 0.29, z), 0.56, 0.14, Models.TYRE, false)
		_b(o, Vector3(0, 0.42, z * 1.53), Vector3(1.36, 0.12, 0.08), SILVER)
	for x: float in [-0.5, 0.5]:
		_b(o, Vector3(x, 0.66, -1.52), Vector3(0.22, 0.22, 0.05), CREAM)
	_b(o, Vector3(0, 1.4, 0.15), Vector3(1.0, 0.28, 1.1), LEAF)
	_b(o, Vector3(0, 0.92, -1.05), Vector3(1.0, 0.22, 0.6), LEAF)
	_flowers(o + _basis.z * 0.15, 1.58, 0.34, Color("#e8a6b8"))
	_flowers(o + _basis.z * -1.05, 1.06, 0.24, Color("#f2c12e"))
	_solid(o, Vector3(1.4, 1.3, 3.1))
	count += 1


## The west plaza: the works' narrow-gauge rails let into the paving, and globe lamps on red poles.
func _plaza() -> void:
	for v: float in [-9.0, -8.3]:
		var last := _p(109.0, v, 0.03)
		for k in range(1, 8):
			var q := _p(109.0 + k * 5.4, v, 0.03)
			Props.beam(_st, last, q, 0.08, 0.05, STEEL)
			last = q
	for u: float in [118.6, 132.6, 146.6]:
		var o := _p(u, -10.6)
		_b(o, Vector3(0, 1.6, 0), Vector3(0.12, 3.2, 0.12), Color("#c5302a"))
		_b(o, Vector3(0, 0.08, 0), Vector3(0.36, 0.16, 0.36), IRON)
		_b(o, Vector3(0, 3.35, 0), Vector3(0.42, 0.3, 0.42), Color("#fff0c8"), Models.LIT_SIGN)
		_b(o, Vector3(0, 3.35, 0), Vector3(0.3, 0.42, 0.3), Color("#fff0c8"), Models.LIT_SIGN)
		_solid(o, Vector3(0.2, 3.2, 0.2))
	count += 4
