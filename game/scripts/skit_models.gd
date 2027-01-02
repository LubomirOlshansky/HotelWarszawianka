extends RefCounted
## Kerb skit props, built on first use. The road face is local -Z.

const Models := preload("res://scripts/models.gd")
const PropFamily := preload("res://scripts/prop_family.gd")
const Body := preload("res://scripts/rider_models.gd").Body
const PixelFont := preload("res://scripts/pixel_font.gd")

const DARK := Color("#303039")
const STEEL := Color("#6b7880")
const CREAM := Color("#fff0ca")
const WOOD := Color("#a5653a")
const RED := Color("#e45d3e")
const GOLD := Color("#e9b86a")
const PAINT := [Color.WHITE, Vector2(Models.PAINT, 0)]
const REFLECT := [Color("#eadfbc"), Vector2(Models.LIT_SIGN, 0)]

static var _shapes: Dictionary[String, Models.Shape] = {}


## Cache the same finished geometry for family packing and the headless clearance check.
static func shape(id: String) -> Models.Shape:
	if not _shapes.has(id):
		var b := Body.new()
		match id:
			"pizza": _pizza(b)
			"kebab": _kebab(b)
			"pierog": _pierog(b)
			"bag": _bag(b)
			"phone": _phone(b)
			"trolley": _trolley(b)
			"parcel": _parcel(b)
			"tow_deck": _tow_deck(b)
			"canopy": _canopy(b)
			"crate": _crate(b)
			"melon", "half_melon": _melon(b, id == "half_melon")
			"sofa": _sofa(b)
			"arch": _arch(b)
			"camera": _camera(b)
			"reflector": _reflector(b)
			"director_chair": _chair(b)
			"megaphone": _megaphone(b)
			"works_stage": _works_stage(b)
			"spade", "broom": _tool(b, id)
			_: push_error("skit models: no thing called " + id)
		_shapes[id] = b.s
	return _shapes[id]


## See prop_family.gd.
static func family(parts: Array[Models.Shape]) -> ArrayMesh:
	var mesh := PropFamily.apart(parts)
	_shapes.clear()  # only the finished mesh is kept
	return mesh


## Small offset and turn for a part whose own axis is Y.
static func _at(p: Vector3, axis := Vector3.UP, angle := 0.0) -> Transform3D:
	return Transform3D(Basis(axis, angle), p)


## Flat bevels and an inset top and bottom keep cloth and padding from reading as boxes.
static func _pad(b: Body, at: Vector3, size: Vector3, f: Array, bevel: float, pitch := 0.0) -> void:
	var h := size * .5
	b.prism(_at(at, Vector3.RIGHT, pitch), [
		[-h.y, 0.0, 0.0], [-h.y, h.x - bevel, h.z - bevel],
		[-h.y + bevel, h.x, h.z], [h.y - bevel, h.x, h.z],
		[h.y, h.x - bevel, h.z - bevel], [h.y, 0.0, 0.0]], f, .28)


## Closed ends for a rod with a visible tip.
static func _rod(b: Body, from: Vector3, to: Vector3, r: float, f: Array, sides := 6, tip := -1.0) -> void:
	var end := r if tip < 0.0 else tip
	var length := from.distance_to(to)
	b.turned(Body.along(from, to), [[0.0, 0.0, 0.0], [0.0, r, r],
			[length, end, end], [length, 0.0, 0.0]], sides, f)


## Connect two equal rims with flat facets. Their order runs around the axis from low to high.
static func _rim(s: Models.Shape, a: PackedVector3Array, c: PackedVector3Array, f: Array, centre: Vector3) -> void:
	for i in a.size():
		var j := (i + 1) % a.size()
		var out := (a[i] + a[j] + c[i] + c[j]) * .25 - centre
		s.quad(a[i], a[j], c[j], c[i], f, out)


## A convex piece with its two faces at different depths, such as a stone or blade.
static func _slab(s: Models.Shape, outline: PackedVector2Array, z0: float, z1: float, f: Array) -> void:
	var front := PackedVector3Array()
	var back := PackedVector3Array()
	var centre := Vector3(0, 0, (z0 + z1) * .5)
	for p in outline:
		front.append(Vector3(p.x, p.y, z0))
		back.append(Vector3(p.x, p.y, z1))
		centre += Vector3(p.x, p.y, 0) / outline.size()
	_rim(s, front, back, f, centre)
	for i in range(1, outline.size() - 1):
		s.tri(front[0], front[i], front[i + 1], f, Vector3.FORWARD)
		s.tri(back[0], back[i], back[i + 1], f, Vector3.BACK)


## A twelve-sided pie, with a gap at two o'clock and the crust rolled around the edge.
static func _pizza(b: Body) -> void:
	var dough := Models.fin(GOLD)
	var toast := Models.fin(Color("#c57939"))
	var cheese := Models.fin(Color("#ffd24f"))
	var melted := Models.fin(Color("#f7ae40"))
	var salami := Models.fin(Color("#b5352b"))
	var basil := Models.fin(Color("#507640"))
	var middle := Vector3(0, 1.03, 0)
	var pull := Vector3(.115, .115, -.045)
	var s := b.s
	for i in 12:
		var angle := float(i) * TAU / 12.0
		var v := Vector3(.967 * cos(angle), sin(angle), 0)
		var w := Vector3(.967 * cos(angle + TAU / 12.0), sin(angle + TAU / 12.0), 0)
		var p := middle + (pull if i == 1 else Vector3.ZERO)
		var r0 := 1.03 - .035 * (i % 2)
		var r1 := 1.03 - .035 * ((i + 1) % 2)
		var a := p + v * .87 + Vector3.FORWARD * .12
		var c := p + w * .87 + Vector3.FORWARD * .12
		var drip_a := p + v * (.90 + .034 * (i % 2)) + Vector3.FORWARD * .145
		var drip_b := p + w * (.90 + .034 * ((i + 1) % 2)) + Vector3.FORWARD * .145
		var e := p + v * r0 + Vector3.FORWARD * .04
		var g := p + w * r1 + Vector3.FORWARD * .04
		var h := p + v * (r0 - .04) + Vector3.BACK * .10
		var j := p + w * (r1 - .04) + Vector3.BACK * .10
		s.tri(p + Vector3.FORWARD * .12, a, c, cheese, Vector3.FORWARD)
		s.quad(a, drip_a, drip_b, c, melted, Vector3.FORWARD)
		s.quad(drip_a, e, g, drip_b, dough, Vector3.FORWARD)
		s.quad(e, h, j, g, dough, v + w)
		s.tri(p + Vector3.BACK * .10, j, h, toast, Vector3.BACK)
		if i in [0, 1, 2]:
			if i != 0:
				s.quad(p + Vector3.FORWARD * .12, a, h, p + Vector3.BACK * .10, dough, Vector3(v.y, -v.x, 0))
				s.quad(a, drip_a, e, h, dough, Vector3(v.y, -v.x, 0))
			if i != 2:
				s.quad(p + Vector3.FORWARD * .12, p + Vector3.BACK * .10, j, c, dough, Vector3(-w.y, w.x, 0))
				s.quad(c, j, g, drip_b, dough, Vector3(-w.y, w.x, 0))
	for p: Vector3 in [Vector3(-.48, .76, -.102), Vector3(.45, .72, -.103), Vector3(-.42, 1.43, -.102),
			Vector3(.49, 1.48, -.147), Vector3(-.03, 1.13, -.104), Vector3(.03, 1.73, -.098)]:
		b.turned(_at(p, Vector3.RIGHT, -PI / 2.0), [[0, .16, .16], [.055, .139, .139], [.055, 0, 0]], 8, salami)
	for p: Vector3 in [Vector3(-.67, 1.19, -.126), Vector3(.24, .49, -.126), Vector3(-.22, 1.62, -.126)]:
		s.quad(p + Vector3(-.12, -.048, 0), p + Vector3(.015, -.09, -.042),
				p + Vector3(.13, .046, 0), p + Vector3(-.022, .09, -.042), basil, Vector3.FORWARD)
	for p: Vector3 in [middle + Vector3(.48, .277, -.122), middle + Vector3(.25, .433, -.122)]:
		b.tube(p - pull * .35, p + pull, .025, cheese, 6)
	b.block(Transform3D.IDENTITY, Vector3(0, .065, 0), Vector3(.41, .13, .36), toast)


## Tapered foil ends in a torn rim which exposes folded flatbread and a green mouthful.
static func _kebab(b: Body) -> void:
	var silver := Models.fin(Color("#aabac1"))
	var bright := Models.fin(Color("#dce2db"))
	var bread := Models.fin(Color("#e9b86a"))
	var toast := Models.fin(Color("#cb8b4f"))
	var meat := Models.fin(Color("#874532"))
	var lettuce := Models.fin(Color("#83ae48"))
	var sauce := Models.fin(CREAM)
	var s := b.s
	var foot := PackedVector3Array()
	var belly := PackedVector3Array()
	var rim := PackedVector3Array()
	var filling := PackedVector3Array()
	var lip := PackedVector3Array()
	for i in 10:
		var q := Vector2.from_angle(TAU * (i + .5) / 10.0)
		foot.append(Vector3(q.x * .225, 0, q.y * .174))
		belly.append(Vector3(q.x * .365, .72, q.y * .233))
		rim.append(Vector3(q.x * .455, 1.14 + .15 * (i % 2) + .13 * q.y, q.y * .269))
		filling.append(Vector3(q.x * .493, 1.81 + .15 * q.y + .11 * absf(q.x), q.y * .256))
		lip.append(Vector3(q.x * .43, filling[i].y - .07, q.y * .208))
	for i in 10:
		var j := (i + 1) % 10
		var out := belly[i] + belly[j] - Vector3.UP * 1.44
		s.tri(Vector3.ZERO, foot[i], foot[j], silver, Vector3.DOWN)
		s.quad(foot[i], foot[j], belly[j], belly[i], silver if i % 3 == 0 else bright, out)
		s.quad(belly[i], belly[j], rim[j], rim[i], bright if i % 3 == 0 else silver, out)
		s.quad(rim[i], rim[j], filling[j], filling[i], bread if i % 3 != 1 else toast, out)
		s.quad(filling[i], filling[j], lip[j], lip[i], toast, Vector3.UP)
		s.tri(lip[i], lip[j], Vector3(0, 1.84, 0), meat, Vector3.UP)
	for i in 3:
		var p := Vector3((i - 1) * .256, 1.95 + .09 * (i % 2), -.08 + .04 * (i % 2))
		b.ball(_at(p, Vector3.BACK, -.34 + i * .36), Vector3(.20, .144, .185), 6, lettuce)
	for i in 3:
		var x := (i - 1) * .26
		b.prism(_at(Vector3(x, 1.88, -.17), Vector3.BACK, .43 - i * .34),
				[[-.09, .13, .10], [.04, .112, .125], [.14, 0, 0]], meat, .35)
	b.turned(_at(Vector3(.26, 1.98, -.091), Vector3.RIGHT, -.66),
			[[-.06, .16, .157], [.06, .158, .155], [.06, 0, 0]], 8, Models.fin(RED))
	# The wrap overlaps diagonally, with two broad drips crossing the bread and filling.
	for p: Vector3 in [Vector3(-.17, 1.91, -.264), Vector3(.11, 1.88, -.263)]:
		var d := p + Vector3(.075, -.38 if p.x < 0.0 else -.24, .048)
		b.tube(p, p.lerp(d, .43) + Vector3.FORWARD * .023, .053, sauce, 6, .048)
		b.tube(p.lerp(d, .43) + Vector3.FORWARD * .023, d, .048, sauce, 6, .028)
	_rod(b, Vector3(-.35, 1.24, -.150), Vector3(-.13, 1.89, -.254), .062, bread, 6, .042)


## A half moon: a plump belly with a flat top, so its facets don't fan out like a seashell's, and the pinched
## flat edge round the curve only. Golden where the pan touched it. Both sides the same: the car carries it away.
static func _pierog(b: Body) -> void:
	const ROUND := 18
	var dough := Models.fin(Color("#f3d79f"))
	var side := Models.fin(Color("#e3b872"))
	var rim := Models.fin(Color("#f8e6bd"))
	var crimp := Models.fin(Color("#ecd29c"))
	var brown := Models.fin(Color("#d9a25c"))
	var middle := Vector3(0, .62, 0)
	var edge := PackedVector3Array()
	for i in ROUND + 1:
		var a := float(i) * PI / ROUND
		edge.append(Vector3(cos(a) * 1.06, .36 + sin(a) * 1.19, 0) * (1.0 if i % 2 == 0 else .975))
	# The folded side, slightly sagging, down to the roof.
	for i in range(1, 6):
		var t := float(i) / 6.0
		edge.append(Vector3(lerpf(-1.06, 1.06, t), .36 - .34 * sin(t * PI), 0))
	var s := b.s
	for z: float in [-1.0, 1.0]:
		var face := Vector3(0, 0, z)
		for i in edge.size():
			var j := (i + 1) % edge.size()
			var curved := i < ROUND
			var ring: Array[Vector3] = []
			for p: Vector3 in [edge[i], edge[j]]:
				# The flat edge is 0.2 m wide round the curve and next to nothing along the fold.
				var away := (p - middle).normalized()
				var foot := p - away * (.13 if curved else .03)
				ring.append_array([p + face * .045, foot + face * .06, foot.lerp(middle, .1) + face * .2,
						foot.lerp(middle, .26) + face * .32])
			var out := (edge[i] + edge[j]) * .5 - middle
			s.quad(ring[0], ring[1], ring[5], ring[4], crimp if curved and i % 2 == 1 else rim, face)
			s.quad(ring[1], ring[2], ring[6], ring[5], side, out + face * .5)
			s.quad(ring[2], ring[3], ring[7], ring[6], dough, out * .3 + face)
			s.tri(middle + face * .32, ring[3], ring[7], dough, face)
			if z > 0.0:
				s.quad(edge[i] + face * .045, edge[j] + face * .045, edge[j] - face * .045, edge[i] - face * .045, rim, out)
		for spot: Array in [[Vector3(-.3, .78, 0), .15], [Vector3(.16, .6, 0), .19], [Vector3(.0, .9, 0), .08]]:
			for k in 6:
				var c: Vector3 = spot[0] + face * .326
				var r: float = spot[1]
				s.tri(c, c + Vector3(cos(k * TAU / 6) * r, sin(k * TAU / 6) * r * .7, 0),
						c + Vector3(cos((k + 1) * TAU / 6) * r, sin((k + 1) * TAU / 6) * r * .7, 0), brown, face)


## The lid and the broad reflective strip read across the whole back of the insulated pack.
static func _bag(b: Body) -> void:
	var binding := Models.fin(DARK)
	_pad(b, Vector3(0, .303, 0), Vector3(.70, .606, .484), PAINT, .052)
	_pad(b, Vector3(0, .632, 0), Vector3(.72, .136, .50), PAINT, .045)
	b.block(Transform3D.IDENTITY, Vector3(0, .575, .217), Vector3(.617, .045, .08), binding)
	b.block(Transform3D.IDENTITY, Vector3(0, .389, .233), Vector3(.635, .115, .047), REFLECT)
	for x: float in [-.196, .196]:
		b.limb(Vector3(x, .17, -.206), Vector3(x, .35, -.255), Vector3(x, .57, -.213),
				[0, .04, .025], [.04, .023], [0, .042, .024], binding, binding, true)


## The courier's held phone has a recessed-looking screen and rounded case.
static func _phone(b: Body) -> void:
	b.prism(_at(Vector3(0, .098, 0)), [[-.098, 0, 0], [-.098, .074, .036],
			[.098, .074, .036], [.098, 0, 0]], Models.fin(DARK), .33)
	b.block(Transform3D.IDENTITY, Vector3(0, .099, -.019), Vector3(.112, .151, .04), Models.fin(STEEL))


## A sack trolley with a low toe plate, two wheels on one axle and a loop handle.
static func _trolley(b: Body) -> void:
	var steel := Models.fin(STEEL)
	var tyre := Models.fin(DARK)
	b.prism(_at(Vector3(0, .244, -.012)), [[-.043, 0, 0], [-.043, .365, .54],
			[.034, .365, .54], [.034, 0, 0]], PAINT, .13)
	_rod(b, Vector3(-.31, .116, -.445), Vector3(.31, .116, -.445), .027, steel)
	for x: float in [-.318, .318]:
		var wheel := _at(Vector3(x, .111, -.445), Vector3.BACK, -signf(x) * PI / 2.0)
		b.turned(wheel, [[-.065, 0, 0], [-.065, .085, .085], [-.044, .116, .116],
				[.044, .116, .116], [.065, .085, .085], [.065, 0, 0]], 8, tyre)
		b.turned(wheel, [[.059, .055, .055], [.099, .055, .055], [.099, 0, 0]], 8, steel)
		var side := signf(x) * .258
		_rod(b, Vector3(side, .158, -.445), Vector3(side, .965, -.661), .044, steel)
	_rod(b, Vector3(-.258, .965, -.661), Vector3(.258, .965, -.661), .054, REFLECT)
	b.block(Transform3D.IDENTITY, Vector3(0, .48, -.537), Vector3(.56, .075, .076), steel)


## Tape follows the top seam and folds over both ends of the cardboard.
static func _parcel(b: Body) -> void:
	b.block(Transform3D.IDENTITY, Vector3(0, .33, 0), Vector3(.70, .66, .49), PAINT)
	var tape := Models.fin(Color("#a16a3c"))
	b.block(Transform3D.IDENTITY, Vector3(0, .646, 0), Vector3(.16, .063, .542), tape)
	for z: float in [-.25, .25]:
		b.block(Transform3D.IDENTITY, Vector3(0, .59, z), Vector3(.16, .115, .04), tape)


## The parked tow skit's lift keeps the old loading plane and adds wheel rails and a lip.
static func _tow_deck(b: Body) -> void:
	b.block(Transform3D.IDENTITY, Vector3(0, .13, 0), Vector3(1.62, .26, 3.78), PAINT)
	for x: float in [-.55, .55]:
		b.block(Transform3D.IDENTITY, Vector3(x, .29, 0), Vector3(.34, .14, 3.70), Models.fin(STEEL))
	b.block(Transform3D.IDENTITY, Vector3(0, .18, -1.85), Vector3(1.60, .10, .10), REFLECT)


## Striped cloth slopes over the display. Each stripe ends in a broad curved valance.
static func _canopy(b: Body) -> void:
	var timber := Models.fin(WOOD)
	var pale := Models.fin(CREAM)
	var stripes := [Models.fin(RED), pale]
	var s := b.s
	b.block(Transform3D.IDENTITY, Vector3(0, .443, .16), Vector3(2.28, .886, .91), timber)
	b.block(Transform3D.IDENTITY, Vector3(0, .93, .10), Vector3(2.40, .12, 1.14), Models.fin(GOLD))
	for x: float in [-1.06, 1.06]:
		b.block(Transform3D.IDENTITY, Vector3(x, 1.69, .47), Vector3(.10, 1.49, .10), pale)
	for i in 7:
		var x := (i - 3.5) * .36
		var f: Array = stripes[i % 2]
		var a := Vector3(x, 2.46, .765)
		var j := Vector3(.36, 0, 0)
		var d := Vector3(x, 2.23, -.715)
		var mid := Vector3(x, 2.29, .10)
		var underside := Vector3.DOWN * .05
		for span: Array in [[a, mid], [mid, d]]:
			var p: Vector3 = span[0]
			var q: Vector3 = span[1]
			s.quad(p, p + j, q + j, q, f, Vector3.UP)
			s.quad(p + underside, q + underside, q + j + underside, p + j + underside, f, Vector3.DOWN)
			if i == 0:
				s.quad(p, q, q + underside, p + underside, f, Vector3.LEFT)
			if i == 6:
				s.quad(p + j, q + j, q + j + underside, p + j + underside, f, Vector3.RIGHT)
		_slab(s, PackedVector2Array([Vector2(x, d.y), Vector2(x + .36, d.y), Vector2(x + .36, d.y - .10),
				Vector2(x + .27, d.y - .176), Vector2(x + .09, d.y - .176), Vector2(x, d.y - .10)]),
				d.z, d.z + .048, f)
	b.block(Transform3D.IDENTITY, Vector3(0, .695, -.315), Vector3(.94, .445, .11), Models.fin(DARK))
	const PIXEL := .046
	var x0 := float(PixelFont.width("9,99")) * PIXEL * .5
	PixelFont.each_pixel("9,99", 0, func(x: int, y: int) -> void:
		var p := Vector3(x0 - (x + 1) * PIXEL, .94 - y * PIXEL, -.372)
		s.quad(p, p + Vector3.RIGHT * PIXEL, p + Vector3(PIXEL, -PIXEL, 0),
				p + Vector3.DOWN * PIXEL, REFLECT, Vector3.FORWARD))


## The fruit sits on sloped packing boards with a low lip on both road-facing sides.
static func _crate(b: Body) -> void:
	var oak := Models.fin(WOOD)
	var pine := Models.fin(GOLD)
	for side: float in [-1.0, 1.0]:
		b.block(_at(Vector3(side * .102, .212, 0), Vector3.BACK, -side * .23),
				Vector3.ZERO, Vector3(.21, .048, 1.24), pine)
		b.block(Transform3D.IDENTITY, Vector3(side * .185, .094, 0), Vector3(.078, .188, 1.25), oak)
	for z: float in [-.611, .611]:
		_slab(b.s, PackedVector2Array([Vector2(-.225, .0), Vector2(.225, .0), Vector2(.225, .176),
				Vector2(.129, .259), Vector2(-.129, .259), Vector2(-.225, .176)]), z - .041, z + .041, oak)


## Wide jagged stripes turn with the rind. One fruit exposes a red cut face at the display.
static func _melon(b: Body, cut: bool) -> void:
	var s := b.s
	var axis := _at(Vector3(0, .25, 0), Vector3.RIGHT, .38 if cut else .0)
	var rind := Models.fin(Color("#83a647"))
	var stripe := Models.fin(Color("#345938"))
	var rows: Array[PackedVector3Array] = []
	const SIDES := 10
	var count := 6 if cut else SIDES
	for k in 6:
		var row := PackedVector3Array()
		var a := lerpf(-PI / 2.0, PI / 2.0, k / 5.0)
		for i in count:
			var phase := float(k % 2) * (.14 if i % 2 == 0 else -.09)
			var q := Vector2.from_angle(float(i) * TAU / SIDES + (0.0 if cut and i in [0, count - 1] else phase))
			row.append(axis * Vector3(.249 * cos(a) * q.x, sin(a) * .25, .249 * cos(a) * q.y))
		rows.append(row)
	for k in 5:
		for i in (count - 1 if cut else count):
			var j := (i + 1) % count
			var a := rows[k][i]
			var c := rows[k + 1][i]
			var d := rows[k + 1][j]
			var out := (a + c + d) / 3.0 - axis.origin
			var f := rind if i % 2 else stripe
			if k > 0:
				s.tri(a, rows[k][j], d, f, out)
			if k < 4:
				s.tri(a, d, c, f, out)
	if not cut:
		return
	var flesh := Models.fin(Color("#ed6755"))
	var pith := Models.fin(Color("#e8e8a9"))
	var out := axis.basis * Vector3.FORWARD
	for i in 10:
		var a := float(i) * TAU / 10.0 - PI / 2.0
		var c := a + TAU / 10.0
		var p := axis * Vector3(.249 * cos(a), .25 * sin(a), 0)
		var q := axis * Vector3(.249 * cos(c), .25 * sin(c), 0)
		var inner := axis.origin.lerp(p, .82)
		var next := axis.origin.lerp(q, .82)
		s.quad(p, q, next, inner, pith, out)
		s.tri(inner, next, axis.origin, flesh, out)
	for p: Vector2 in [Vector2(-.093, .078), Vector2(.087, .02), Vector2(-.04, -.087)]:
		var q := axis * Vector3(p.x, p.y, -.002)
		s.tri(q + axis.basis.y * .037, q - Vector3.RIGHT * .021 - axis.basis.y * .02,
				q + Vector3.RIGHT * .021 - axis.basis.y * .018, Models.fin(DARK), out)


## Rolled arms, separate seat cushions and a folded throw give the sofa its soft outline.
static func _sofa(b: Body) -> void:
	var cushion := Models.fin(Color("#f7bd76"))
	var frame := Models.fin(Color("#764732"))
	_pad(b, Vector3(0, .243, .001), Vector3(2.13, .315, .795), PAINT, .067)
	_pad(b, Vector3(0, .665, .272), Vector3(2.12, .606, .32), PAINT, .085, .14)
	for x: float in [-.448, .448]:
		_pad(b, Vector3(x, .435, -.106), Vector3(.87, .164, .59), cushion, .058)
	for x: float in [-.947, .947]:
		_pad(b, Vector3(x, .537, -.055), Vector3(.308, .405, .793), PAINT, .093)
		for z: float in [-.267, .277]:
			_rod(b, Vector3(x, 0, z), Vector3(x * .96, .166, z * .94), .054, frame, 6, .078)
	var fringed := Models.fin(Color("#42817a"))
	var fold := Models.fin(Color("#73a295"))
	var s := b.s
	var edge := [Vector3(.82, .733, .21), Vector3(.87, .755, -.28),
			Vector3(.875, .605, -.465), Vector3(.80, .322, -.445)]
	for i in edge.size() - 1:
		var p: Vector3 = edge[i]
		var q: Vector3 = edge[i + 1]
		var width := Vector3.RIGHT * .182
		var out := Vector3.UP if i == 0 else Vector3.FORWARD
		s.quad(p, q, q + width, p + width, fold if i == 0 else fringed, out)
		s.quad(p, q, q + Vector3.BACK * .048, p + Vector3.BACK * .048, fringed, Vector3.LEFT)


## An ashlar arch with a wedge-shaped keystone. It leans as a single frame in the clip.
static func _arch(b: Body) -> void:
	var stone := [Models.fin(Color("#c3a988")), Models.fin(Color("#ad937a")), Models.fin(Color("#d0b798"))]
	for side: float in [-1.0, 1.0]:
		for i in 4:
			var wide := .156 if i in [0, 3] else .134
			var depth := .23 if i in [0, 3] else .21
			b.block(Transform3D.IDENTITY, Vector3(side * .675, (i + .5) * .382, 0),
					Vector3(wide, .382, depth), stone[(i + int(side > 0)) % 3])
	for i in 7:
		var angle := i * PI / 7.0
		var next := angle + PI / 7.0
		var spring := Vector2(0, 1.528)
		var a := Vector2.from_angle(angle)
		var c := Vector2.from_angle(next)
		var r := .755 if i == 3 else .744
		_slab(b.s, PackedVector2Array([spring + a * .61, spring + a * r,
				spring + c * r, spring + c * .61]), -.11, .11, stone[2 if i == 3 else i % 2])
	b.block(Transform3D.IDENTITY, Vector3(0, 2.193, -.114), Vector3(.139, .09, .04), REFLECT)


## The camera's hood points forward, with two reel bulges above and three splayed legs below.
static func _camera(b: Body) -> void:
	var metal := Models.fin(STEEL)
	var body := Models.fin(DARK)
	for foot: Vector3 in [Vector3(-.319, .033, .17), Vector3(.319, .033, .17), Vector3(0, .033, -.34)]:
		var hub := Vector3(0, 1.355, .044)
		b.block(Transform3D.IDENTITY, Vector3(foot.x, .035, foot.z), Vector3(.105, .07, .107), body)
		_rod(b, foot, hub, .047, metal, 6, .056)
		b.tube(Vector3(0, .80, .044), foot.lerp(hub, .56), .027, body, 6)
	b.block(Transform3D.IDENTITY, Vector3(0, 1.407, .036), Vector3(.285, .125, .36), metal)
	b.prism(_at(Vector3(0, 1.557, -.042)), [[-.144, 0, 0], [-.144, .233, .27],
			[.13, .259, .27], [.13, 0, 0]], body, .25)
	b.turned(_at(Vector3(0, 1.557, -.264), Vector3.RIGHT, -PI / 2), [[0, .143, .143], [.21, .116, .116]], 8, metal)
	var glass := Models.fin(Color("#6da6aa"))
	b.prism(_at(Vector3(0, 1.56, -.393), Vector3.RIGHT, -PI / 2),
			[[0, .145, .121], [.178, .214, .172], [.178, .167, .129], [.065, .115, .096], [.065, 0, 0]],
			body, .18)
	b.turned(_at(Vector3(0, 1.56, -.463), Vector3.RIGHT, -PI / 2), [[0, .108, .08], [.043, 0, 0]], 8, glass)
	for p: Vector3 in [Vector3(0, 1.678, .147), Vector3(0, 1.713, -.022)]:
		b.turned(_at(p, Vector3.BACK, PI / 2), [[-.19, 0, 0], [-.19, .136, .136],
				[.19, .136, .136], [.19, 0, 0]], 8, metal if p.z > 0.0 else body)
	_rod(b, Vector3(.215, 1.64, .10), Vector3(.277, 1.773, .274), .052, body, 8, .068)
	b.block(Transform3D.IDENTITY, Vector3(-.153, 1.686, -.454), Vector3(.09, .067, .048), REFLECT)


## A tilted circular bounce disc catches the sky and shows a warm back on the pass.
static func _reflector(b: Body) -> void:
	var pole := Models.fin(STEEL)
	var centre := Vector3(0, 1.59, 0)
	for p: Vector3 in [Vector3(-.27, .031, .16), Vector3(.27, .031, .16), Vector3(0, .031, -.265)]:
		_rod(b, p, Vector3(0, .43, 0), .036, pole)
	_rod(b, Vector3(0, .16, 0), centre, .046, pole)
	var silver := Models.fin(Color("#e5e9e5"))
	var gold := Models.fin(GOLD)
	var xf := _at(centre, Vector3.RIGHT, .91)
	var s := b.s
	s.xform = xf
	for i in 10:
		var a := Vector2.from_angle((i + .5) * TAU / 10) * .805
		var c := Vector2.from_angle((i + 1.5) * TAU / 10) * .805
		var p := Vector3(a.x, a.y, -.031)
		var q := Vector3(c.x, c.y, -.031)
		s.quad(p, q, q + Vector3.BACK * .062, p + Vector3.BACK * .062, pole, Vector3(a.x + c.x, a.y + c.y, 0))
		s.tri(p, q, Vector3.FORWARD * .031, silver, Vector3.FORWARD)
		s.tri(p + Vector3.BACK * .062, q + Vector3.BACK * .062, Vector3.BACK * .031, gold, Vector3.BACK)
	s.xform = Transform3D.IDENTITY


## Crossed frames hold a sagging canvas seat and cloth back.
static func _chair(b: Body) -> void:
	var frame := Models.fin(WOOD)
	var cloth := Models.fin(Color("#b86a51"))
	for x: float in [-.262, .262]:
		_rod(b, Vector3(x, .033, -.211), Vector3(x, .39, .215), .038, frame)
		_rod(b, Vector3(x, .033, .216), Vector3(x, .39, -.219), .038, frame)
		_rod(b, Vector3(x, .35, .209), Vector3(x, .925, .281), .036, frame)
		b.block(Transform3D.IDENTITY, Vector3(x, .553, .052), Vector3(.072, .052, .42), frame)
	_cloth(b.s, Vector3(.262, .398, 0), Vector3(0, -.046, 0), Vector3(0, 0, .222), Vector3.UP * .042, cloth)
	_cloth(b.s, Vector3(.262, .775, .269), Vector3(0, 0, -.044), Vector3.UP * .139, Vector3.BACK * .043, cloth)


## One crease across a cloth panel, with both faces and a bound edge.
static func _cloth(s: Models.Shape, edge: Vector3, sag: Vector3, span: Vector3, normal: Vector3, f: Array) -> void:
	for side: float in [-1, 1]:
		var mid := Vector3(0, edge.y, edge.z) + sag
		var p := Vector3(edge.x * side, edge.y, edge.z)
		s.quad(p - span, p + span, mid + span, mid - span, f, normal)
		s.quad(p - span - normal, p + span - normal, mid + span - normal, mid - span - normal, f, -normal)
		for end: float in [-1.0, 1.0]:
			s.quad(p + span * end, mid + span * end, mid + span * end - normal,
					p + span * end - normal, f, span * end)
		s.quad(p - span, p + span, p + span - normal, p - span - normal, f, Vector3.RIGHT * side)


## The trumpet bell returns to a dark throat. The grip is under the narrow end.
static func _megaphone(b: Body) -> void:
	var axis := _at(Vector3(0, .128, .155), Vector3.RIGHT, -PI / 2)
	b.turned(axis, [[0, 0, 0], [0, .049, .049], [.295, .119, .119], [.325, .118, .118],
			[.325, .073, .073], [.204, .044, .044], [.204, 0, 0]], 8, PAINT)
	b.turned(axis, [[.210, .043, .043], [.210, 0, 0]], 8, Models.fin(DARK))
	_rod(b, Vector3(0, .095, .077), Vector3(0, .022, .111), .028, Models.fin(DARK))


## The stool and both barricades share one static prop. Their feet reach the kerb.
static func _works_stage(b: Body) -> void:
	var steel := Models.fin(STEEL)
	var red := Models.fin(RED)
	b.prism(_at(Vector3(0, .256, 0)), [[-.056, 0, 0], [-.056, .258, .191], [.044, .275, .215],
			[.044, 0, 0]], Models.fin(WOOD), .27)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			b.block(Transform3D.IDENTITY, Vector3(x * .174, .119, z * .126), Vector3(.071, .238, .074), steel)
		var centre := Vector3(x * .65, .0, .72)
		b.block(Transform3D.IDENTITY, centre + Vector3(0, .065, 0), Vector3(.238, .13, .22), steel)
		for side: float in [-.103, .103]:
			b.block(Transform3D.IDENTITY, centre + Vector3(side, .271, 0), Vector3(.056, .459, .07), steel)
		b.block(Transform3D.IDENTITY, centre + Vector3(0, .559, 0), Vector3(.30, .183, .136), red)
		for side: float in [-1.0, 1.0]:
			b.block(_at(centre + Vector3(0, .559, side * .064), Vector3.BACK, -.47),
					Vector3.ZERO, Vector3(.084, .163, .047), REFLECT)


## One long wooden handle with a blade and pick, or a flared broom head.
static func _tool(b: Body, id: String) -> void:
	var steel := Models.fin(STEEL)
	var wood := Models.fin(WOOD)
	_rod(b, Vector3(0, .072, 0), Vector3(0, 1.14, 0), .042, wood)
	match id:
		"spade":
			_slab(b.s, PackedVector2Array([Vector2(-.118, .235), Vector2(-.105, .064),
					Vector2(-.045, .0), Vector2(.055, .0), Vector2(.115, .077), Vector2(.121, .217)]),
					-.055, .020, steel)
			_rod(b, Vector3(0, .17, 0), Vector3(0, .287, 0), .056, steel)
			# The mattock's pick sits opposite the blade, so both heads show in a swing.
			_slab(b.s, PackedVector2Array([Vector2(-.071, .166), Vector2(-.054, .266),
					Vector2(.097, .265), Vector2(.208, .206), Vector2(.201, .163)]), -.034, .034, steel)
		"broom":
			var straw := Models.fin(GOLD)
			b.prism(Transform3D.IDENTITY, [[0, 0, 0], [0, .157, .074], [.158, .107, .052],
					[.158, 0, 0]], straw, .18)
			b.block(Transform3D.IDENTITY, Vector3(0, .15, 0), Vector3(.252, .051, .117), Models.fin(RED))
