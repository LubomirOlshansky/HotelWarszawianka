extends RefCounted
## Flat-shaded things for the fixed street scenes. The clips put their feet, grips and faces here.
## Front is -Z. Models are built on demand and shared by each scene and the wedding car.

const Models := preload("res://scripts/models.gd")
const PropFamily := preload("res://scripts/prop_family.gd")
const Body := preload("res://scripts/rider_models.gd").Body

const IVORY := Color("#fff1d9")
const CREAM := Color("#edd5b9")
const INK := Color("#29262d")
const STEEL := Color("#525966")
const SKIN := Color("#dfad86")
const ROSE := Color("#de5270")
const GOLD := Color("#f0b642")
const JADE := Color("#367d67")
const TEAL := Color("#43aeb7")
const BALLOON_CENTRES := [
	Vector3(0, 3.7, 0), Vector3(0.62, 3.3, 0.1), Vector3(-0.56, 3.35, 0.28),
	Vector3(0.1, 3.15, -0.62), Vector3(-0.15, 2.95, 0.66), Vector3(0.45, 2.7, -0.3),
]
const ROPE_WIDE := 6.4

static var _pieces: Dictionary[String, Models.Shape] = {}
static var _roof_balloons: ArrayMesh


## Packs the Models.family layout directly. Static props need only one packed normal per
## flat triangle, and the hidden copies can all use the same point and unit normal.
static func family(names: Array) -> ArrayMesh:
	var parts: Array[Models.Shape] = []
	for id: String in names:
		parts.append(shape(id))
	var mesh := PropFamily.apart(parts)
	_pieces.clear()  # only the finished mesh is kept
	return mesh


## The car and the cast use the same bunch, with the car keeping its own one-surface mesh.
static func balloons() -> ArrayMesh:
	if _roof_balloons == null:
		var bunch := shape("balloons")
		var b := Body.new()
		# The roof is 0.83 m above the wedding car's balloon mount.
		b.tube(Vector3(0, 0.83, 0), Vector3(0, 1.12, 0), 0.031, Models.fin(CREAM))
		b.s.pos.append_array(bunch.pos)
		b.s.nrm.append_array(bunch.nrm)
		b.s.col.append_array(bunch.col)
		b.s.uv.append_array(bunch.uv)
		b.s.flip.append_array(bunch.flip)
		b.s.solid.append_array(bunch.solid)
		_roof_balloons = b.s.mesh()
	return _roof_balloons


## A single named piece, independent of its family slot.
static func shape(id: String) -> Models.Shape:
	if _pieces.has(id):
		return _pieces[id]
	var b := Body.new()
	match id:
		"bride": _bride(b)
		"photographer": _photographer(b)
		"balloons", "balloon": _balloons(b, id == "balloon")
		"veil": _veil(b)
		"pigeon": _pigeon(b)
		"hat": _hat(b)
		"piano": _piano(b)
		"hoist": _hoist(b)
		"sheet": _sheet(b)
		"puff": _puff(b)
		"rope": _rope(b)
		"sweets": _sweets(b)
		_:
			push_error("place models: no thing called %s" % id)
	_pieces[id] = b.s
	return b.s


static func _at(x: float, y: float, z: float) -> Transform3D:
	return Transform3D(Basis.IDENTITY, Vector3(x, y, z))


## Extrude a strip between paired edges. The upper or front face follows the bends.
static func _cloth(s: Models.Shape, left: Array[Vector3], right: Array[Vector3], back: Vector3, f: Array, tip: Array = []) -> void:
	for i in left.size() - 1:
		var a := left[i]
		var b := right[i]
		var c := right[i + 1]
		var d := left[i + 1]
		var panel := tip if not tip.is_empty() and i == left.size() - 2 else f
		s.quad(a, b, c, d, panel, -back)
		s.quad(a + back, b + back, c + back, d + back, panel, back)
		s.quad(a, d, d + back, a + back, f, a - b)
		s.quad(b, c, c + back, b + back, f, b - a)
	for i: int in [0, left.size() - 1]:
		var inner := 1 if i == 0 else i - 1
		s.quad(left[i], right[i], right[i] + back, left[i] + back, f, left[i] + right[i] - left[inner] - right[inner])


## A bell skirt shifts back into a train. The bouquet sits out past the two elbows.
static func _bride(b: Body) -> void:
	var satin := Models.fin(IVORY)
	var veil := Models.fin(Color("#fff8ed"))
	var skin := Models.fin(SKIN)
	var hair := Models.fin(Color("#533323"))
	b.turned(Transform3D.IDENTITY, [[0.0, 0.0, 0.0, 0.38], [0.0, 0.55, 0.87, 0.39],
			[0.14, 0.50, 0.71, 0.27], [0.54, 0.32, 0.42, 0.12],
			[0.97, 0.136, 0.14]], 10, satin)
	b.turned(Transform3D.IDENTITY, [[0.97, 0.136, 0.14], [1.021, 0.143, 0.144]], 10,
			Models.fin(CREAM, Models.LIT_SIGN))
	b.prism(Transform3D.IDENTITY, [[0.96, 0.133, 0.125], [1.16, 0.15, 0.125, -0.02],
			[1.39, 0.19, 0.12], [1.43, 0.115, 0.097]], satin, 0.42)
	b.turned(Transform3D.IDENTITY, [[1.39, 0.076, 0.07], [1.55, 0.068, 0.064]], 6, skin)
	b.turned(Transform3D.IDENTITY, [[1.46, 0.0, 0.0, -0.02], [1.49, 0.10, 0.104, -0.02],
			[1.64, 0.137, 0.129], [1.73, 0.112, 0.114]], 8, skin)
	b.turned(Transform3D.IDENTITY, [[1.61, 0.134, 0.11, 0.028], [1.71, 0.148, 0.145, 0.008],
			[1.775, 0.095, 0.103, 0.02], [1.775, 0.0, 0.0, 0.02]], 8, hair)
	b.ball(_at(0.045, 1.69, 0.15), Vector3(0.105, 0.084, 0.105), 6, hair)
	_cloth(b.s, [Vector3(-0.09, 1.72, 0.12), Vector3(-0.165, 1.44, 0.275), Vector3(-0.23, 0.92, 0.27)],
			[Vector3(0.10, 1.73, 0.12), Vector3(0.168, 1.45, 0.23), Vector3(0.22, 0.84, 0.23)],
			Vector3(0, 0, -0.042), veil)
	for side: float in [-1.0, 1.0]:
		var hand := Vector3(side * 0.08, 1.17, -0.335)
		b.limb(Vector3(side * 0.174, 1.393, 0), Vector3(side * 0.239, 1.15, -0.11), hand,
				[-0.02, 0.051, 0.054], [0.046, 0.043], [0.01, 0.035, 0.037], skin, skin, true)
		b.ball(Transform3D(Basis.IDENTITY, hand), Vector3(0.05, 0.052, 0.055), 6, skin)
	b.turned(_at(0, 1.16, -0.385), [[-0.095, 0.0, 0.0], [-0.095, 0.045, 0.044],
			[0.08, 0.118, 0.09], [0.13, 0.0, 0.0]], 6, Models.fin(JADE))
	b.ball(_at(-0.096, 1.25, -0.435), Vector3(0.085, 0.079, 0.089), 6, Models.fin(ROSE))
	b.ball(_at(0.085, 1.275, -0.42), Vector3(0.087, 0.083, 0.093), 6, Models.fin(ROSE))
	b.ball(_at(0.007, 1.31, -0.35), Vector3(0.076, 0.073, 0.082), 6, Models.fin(Color("#f78887")))


## The front knee takes the weight. The elbows cradle a camera right at the eye.
static func _photographer(b: Body) -> void:
	var jacket := Models.fin(JADE)
	var trousers := Models.fin(Color("#404e5c"))
	var dark := Models.fin(INK)
	var skin := Models.fin(SKIN)
	b.limb(Vector3(-0.107, 0.91, 0.005), Vector3(-0.131, 0.49, -0.205), Vector3(-0.145, 0.10, -0.11),
			[0.0, 0.083, 0.092], [0.075, 0.085], [0.015, 0.052, 0.061], trousers, trousers)
	b.limb(Vector3(0.107, 0.91, 0.045), Vector3(0.148, 0.49, 0.045), Vector3(0.171, 0.10, 0.16),
			[0.0, 0.085, 0.088], [0.067, 0.075], [0.014, 0.047, 0.057], trousers, trousers)
	for foot: Vector3 in [Vector3(-0.145, 0.0, -0.163), Vector3(0.171, 0.0, 0.112)]:
		b.prism(Transform3D(Basis.IDENTITY, foot), [[0.0, 0.0, 0.0], [0.0, 0.079, 0.136],
				[0.065, 0.079, 0.136], [0.12, 0.063, 0.096, 0.025], [0.12, 0.0, 0.0, 0.025]], dark, 0.3)
	b.prism(Transform3D.IDENTITY, [[0.85, 0.0, 0.0, 0.02], [0.85, 0.17, 0.12, 0.02],
			[1.09, 0.18, 0.132, 0.018], [1.36, 0.205, 0.137, -0.018], [1.44, 0.125, 0.10, -0.03],
			[1.44, 0.0, 0.0, -0.03]], jacket, 0.32)
	b.turned(_at(0, 0, -0.035), [[1.39, 0.08, 0.073], [1.49, 0.073, 0.074],
			[1.49, 0.104, 0.105], [1.61, 0.13, 0.126], [1.69, 0.106, 0.107]], 6, skin)
	b.turned(_at(0, 0, -0.026), [[1.646, 0.0, 0.0], [1.646, 0.146, 0.148],
			[1.705, 0.147, 0.15, 0.013], [1.765, 0.107, 0.103, 0.016], [1.765, 0.0, 0.0, 0.016]], 8, dark)
	b.prism(_at(0, 0, -0.134), [[1.632, 0.0, 0.0], [1.632, 0.135, 0.102],
			[1.676, 0.127, 0.115], [1.676, 0.0, 0.0]], dark, 0.48)
	for side: float in [-1.0, 1.0]:
		var hand := Vector3(side * 0.145, 1.529, -0.342)
		b.limb(Vector3(side * 0.195, 1.397, -0.028), Vector3(side * 0.246, 1.271, -0.24), hand,
				[-0.044, 0.064, 0.065], [0.059, 0.064], [-0.025, 0.049, 0.056], jacket, jacket, true)
		b.ball(Transform3D(Basis.IDENTITY, hand), Vector3(0.051, 0.056, 0.062), 6, skin)
	b.prism(_at(0, 0, -0.287), [[1.47, 0.0, 0.0], [1.47, 0.142, 0.108],
			[1.63, 0.142, 0.108], [1.657, 0.11, 0.090], [1.657, 0.0, 0.0]], dark, 0.29)
	var lens := Body.along(Vector3(0, 1.554, -0.37), Vector3(0, 1.554, -0.55))
	b.turned(lens, [[0.0, 0.078, 0.078], [0.07, 0.078, 0.078],
			[0.13, 0.093, 0.093], [0.18, 0.092, 0.092]], 8, Models.fin(STEEL))
	b.turned(lens, [[0.18, 0.092, 0.092], [0.166, 0.06, 0.06], [0.166, 0.0, 0.0]], 8, Models.fin(Color("#477d83")))
	b.prism(_at(0.303, 0.0, 0.077), [[0.726, 0.0, 0.0], [0.726, 0.078, 0.133], [0.797, 0.095, 0.17],
			[0.971, 0.075, 0.147], [1.01, 0.059, 0.116], [1.01, 0.0, 0.0]], Models.fin(Color("#bc7850")), 0.4)
	var strap := Models.fin(Color("#785344"))
	b.tube(Vector3(-0.15, 1.42, 0.114), Vector3(0.26, 0.963, 0.141), 0.034, strap)
	b.tube(Vector3(-0.149, 1.416, -0.103), Vector3(0.287, 0.975, -0.073), 0.034, strap)
	b.s.box(Vector3(0.303, 0.932, 0.232), Vector3(0.11, 0.055, 0.042), Models.fin(CREAM), true)


## Six lines meet at the old grip height. Stretch the neck, keeping each bulb's centre.
static func _balloons(b: Body, single: bool) -> void:
	var cord := Models.fin(CREAM)
	var colours: Array[Color] = [TEAL, ROSE, GOLD, ROSE, TEAL, GOLD]
	var count := 1 if single else BALLOON_CENTRES.size()
	var grip := Vector3(0, 1.15 if single else 1.10, 0)
	for i in count:
		var p: Vector3 = Vector3(0, 2.55, 0) if single else BALLOON_CENTRES[i]
		var f := Models.fin(Color.WHITE, Models.PAINT) if single else Models.fin(colours[i])
		var scale_factor := 0.88 if single else 1.0
		var frame := _at(p.x, p.y, p.z).scaled_local(Vector3.ONE * scale_factor)
		b.turned(frame, [[-0.33, 0.026, 0.026], [-0.24, 0.13, 0.13],
				[-0.075, 0.293, 0.293], [0.111, 0.34, 0.34],
				[0.243, 0.251, 0.251], [0.324, 0.0, 0.0]], 8, f)
		b.turned(frame, [[-0.393, 0.044, 0.044], [-0.318, 0.025, 0.025]], 6, f)
		var knot := p + Vector3.DOWN * 0.38 * scale_factor
		b.tube(grip, knot, 0.03, cord)


## A single strip streams from the bun, bows twice, and narrows at its loose end.
static func _veil(b: Body) -> void:
	_cloth(b.s, [Vector3(-0.13, 1.73, 0.05), Vector3(-0.255, 1.84, 0.67), Vector3(-0.37, 1.89, 1.32),
			Vector3(-0.33, 1.73, 2.01), Vector3(-0.18, 1.77, 2.8)],
			[Vector3(0.13, 1.73, 0.05), Vector3(0.3, 1.77, 0.67), Vector3(0.31, 1.82, 1.32),
			Vector3(0.29, 1.87, 2.06), Vector3(0.085, 1.91, 2.72)],
			Vector3(0, -0.043, 0), Models.fin(IVORY))


## Keel, raised wings and a flared tail. Two broad wing colours carry the flight pose.
static func _pigeon(b: Body) -> void:
	var body := Models.fin(Color("#858991"))
	var wing := Models.fin(Color("#abb0b4"))
	var tail := Models.fin(Color("#525567"))
	var neck := Models.fin(Color("#4f7770"))
	b.ball(_at(0, 0.159, 0.012), Vector3(0.132, 0.132, 0.263), 8, body)
	b.ball(_at(0, 0.345, -0.199), Vector3(0.097, 0.115, 0.108), 8, neck)
	b.turned(Body.along(Vector3(0, 0.343, -0.25), Vector3(0, 0.333, -0.375)),
			[[0.0, 0.045, 0.038], [0.081, 0.032, 0.03], [0.125, 0.0, 0.0]], 6, Models.fin(GOLD))
	for side: float in [-1.0, 1.0]:
		_cloth(b.s, [Vector3(0.045 * side, 0.233, -0.122), Vector3(0.263 * side, 0.294, -0.084),
				Vector3(0.438 * side, 0.329, 0.057)],
				[Vector3(0.08 * side, 0.216, 0.135), Vector3(0.285 * side, 0.256, 0.168),
				Vector3(0.433 * side, 0.309, 0.124)], Vector3(0, -0.044, 0), wing, tail)
	_cloth(b.s, [Vector3(-0.046, 0.198, 0.151), Vector3(-0.111, 0.176, 0.419), Vector3(-0.077, 0.18, 0.452)],
			[Vector3(0.046, 0.198, 0.151), Vector3(0.111, 0.176, 0.419), Vector3(0.077, 0.18, 0.452)],
			Vector3(0, -0.047, 0), tail)


## A slanted sweep of brim frames a warm flower above the darker hat band.
static func _hat(b: Body) -> void:
	var cloth := Models.fin(TEAL)
	var xf := Transform3D(Basis(Vector3.RIGHT, 0.15) * Basis(Vector3.BACK, -0.10), Vector3(0, 1.79, 0))
	b.turned(xf, [[-0.029, 0.0, 0.0], [-0.029, 0.39, 0.39],
			[-0.057, 0.51, 0.51], [-0.008, 0.51, 0.51], [0.018, 0.32, 0.34], [0.012, 0.0, 0.0]], 10, cloth)
	b.turned(xf, [[0.004, 0.205, 0.187], [0.081, 0.199, 0.181]], 10, Models.fin(JADE))
	b.turned(xf, [[0.081, 0.199, 0.181], [0.174, 0.155, 0.145],
			[0.21, 0.103, 0.104], [0.21, 0.0, 0.0]], 10, cloth)
	var petals := Models.fin(GOLD)
	var centre := Vector3(0.229, 1.876, -0.223)
	var rim: Array[Vector3] = []
	for i in 10:
		var a := Vector2.from_angle(TAU * i / 10.0) * (0.138 if i % 2 == 0 else 0.082)
		rim.append(centre + Vector3(a.x, a.y, 0.04))
	for i in rim.size():
		var j := (i + 1) % rim.size()
		b.s.tri(centre, rim[i], rim[j], petals, Vector3.FORWARD)
		b.s.tri(centre + Vector3.BACK * 0.091, rim[i], rim[j], petals, Vector3.BACK)
	b.ball(Transform3D(Basis.IDENTITY, centre), Vector3(0.054, 0.055, 0.045), 6, Models.fin(CREAM))


## Open grand at the old platform mount. The low rim leaves the strings readable from the road.
static func _piano(b: Body) -> void:
	var ivory := Models.fin(IVORY)
	var dark := Models.fin(INK)
	var steel := Models.fin(STEEL)
	var outline := PackedVector2Array([Vector2(-0.95, -0.72), Vector2(0.95, -0.72), Vector2(0.95, -0.21),
			Vector2(0.86, 0.11), Vector2(0.66, 0.31), Vector2(0.39, 0.48), Vector2(0.27, 0.74),
			Vector2(0.08, 0.884), Vector2(-0.31, 0.94), Vector2(-0.69, 0.87), Vector2(-0.89, 0.66),
			Vector2(-0.95, 0.41)])
	var inner := PackedVector2Array()
	for p in outline:
		inner.append(p.lerp(Vector2(-0.22, -0.02), 0.115))
	for i in outline.size():
		var j := (i + 1) % outline.size()
		var a := outline[i]
		var c := outline[j]
		var d := inner[i]
		var e := inner[j]
		var out := Vector3(c.y - a.y, 0, a.x - c.x)
		b.s.quad(_plane(a, 0.79), _plane(c, 0.79), _plane(c, 1.12), _plane(a, 1.12), ivory, out)
		b.s.quad(_plane(a, 1.12), _plane(c, 1.12), _plane(e, 1.096), _plane(d, 1.096), ivory, Vector3.UP)
		b.s.quad(_plane(d, 1.096), _plane(e, 1.096), _plane(e, 0.982), _plane(d, 0.982), dark, -out)
	var board := Models.fin(Color("#855037"))
	_flat_polygon(b.s, inner, 0.982, board, Vector3.UP)
	_flat_polygon(b.s, outline, 0.79, ivory, Vector3.DOWN)
	var brass := Models.fin(GOLD)
	for i in 8:
		var x := (i - 3.5) * 0.197
		var rear_z: float = [0.66, 0.74, 0.78, 0.72, 0.60, 0.43, 0.29, 0.16][i]
		var rear_x := -0.23 + x * 0.56
		# Wide string courses read as a fan of brass on the dark sounding board.
		b.s.quad(Vector3(x - 0.024, 0.986, -0.48), Vector3(x + 0.024, 0.986, -0.48),
				Vector3(rear_x + 0.024, 0.986, rear_z), Vector3(rear_x - 0.024, 0.986, rear_z), brass, Vector3.UP)
	b.s.box(Vector3(0, 0.861, -0.921), Vector3(1.83, 0.145, 0.47), dark, true)
	for i in 14:
		var x := (i - 6.5) * 0.116
		b.s.box(Vector3(x, 0.969, -0.992), Vector3(0.11, 0.054, 0.286), ivory)
		if i % 7 in [0, 1, 3, 4, 5]:
			b.s.box(Vector3(x + 0.058, 1.015, -0.945), Vector3(0.053, 0.042, 0.174), dark)
	for leg: Vector3 in [Vector3(-0.8, 0, -0.54), Vector3(0.8, 0, -0.54), Vector3(-0.32, 0, 0.67)]:
		b.turned(Transform3D(Basis.IDENTITY, leg), [[0.0, 0.0, 0.0], [0.0, 0.059, 0.059],
				[0.10, 0.067, 0.067], [0.43, 0.043, 0.043], [0.78, 0.095, 0.095], [0.83, 0.104, 0.104]], 6, ivory)
	b.prism(Transform3D.IDENTITY, [[-0.148, 0.0, 0.0, 0.029], [-0.148, 1.10, 0.95, 0.029],
			[-0.115, 1.15, 0.977, 0.029], [-0.004, 1.15, 0.977, 0.029], [-0.004, 0.0, 0.0, 0.029]], steel, 0.1)
	for side: float in [-1.0, 1.0]:
		b.s.box(Vector3(side * 1.071, 0.202, 0.972), Vector3(0.112, 0.436, 0.092), steel, true)
		b.s.box(Vector3(side * 1.107, -0.045, -0.65), Vector3(0.087, 0.079, 0.216), Models.fin(GOLD, Models.LIT_SIGN), true)
		var sling := Models.fin(Color("#bd6c3d"))
		_cloth(b.s, [Vector3(side * 1.01, 0.01, -0.02), Vector3(side * 1.01, 0.74, 0.14),
				Vector3(side * 0.83, 1.16, 0.36), Vector3(side * 0.24, 1.19, 0.70)],
				[Vector3(side * 1.01, 0.01, 0.08), Vector3(side * 1.01, 0.74, 0.24),
				Vector3(side * 0.83, 1.16, 0.46), Vector3(side * 0.24, 1.19, 0.80)],
				Vector3(-side * 0.04, -0.04, 0), sling)
	b.s.box(Vector3(0, 0.419, 0.972), Vector3(2.208, 0.088, 0.083), steel, true)


static func _plane(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)


## Cap the grand's indented profile without crossing the rim.
static func _flat_polygon(s: Models.Shape, poly: PackedVector2Array, y: float, f: Array, out: Vector3) -> void:
	var triangles := Geometry2D.triangulate_polygon(poly)
	for i in range(0, triangles.size(), 3):
		s.tri(_plane(poly[triangles[i]], y), _plane(poly[triangles[i + 1]], y),
				_plane(poly[triangles[i + 2]], y), f, out)


## Square rails, staggered cross braces and a cable drum on the dark steel winch bed.
static func _hoist(b: Body) -> void:
	var gold := Models.fin(GOLD)
	var steel := Models.fin(STEEL)
	var brace := Models.fin(Color("#b88635"))
	for x: float in [-0.5, 0.5]:
		b.s.box(Vector3(x, 8.5, 0), Vector3(0.155, 17.0, 0.205), gold, true)
		b.s.box(Vector3(x, 0.074, -0.065), Vector3(0.29, 0.148, 0.41), steel, true)
	for i in 17:
		var y := i + 0.5
		var rung := Body.along(Vector3(-0.47, y, -0.045), Vector3(0.47, y, -0.045))
		b.prism(rung, [[0.0, 0.047, 0.06], [0.94, 0.047, 0.06]], gold)
	for i in 8:
		var y := i * 2.0 + 0.5
		var width := 0.447
		b.tube(Vector3(-width, y, 0.053), Vector3(width, y + 2.0, 0.053), 0.047, brace)
		b.tube(Vector3(width, y, 0.077), Vector3(-width, y + 2.0, 0.077), 0.047, brace)
	b.prism(_at(0, 0.0, -0.54), [[0, 0.0, 0.0], [0, 0.84, 0.51],
			[0.18, 0.84, 0.51], [0.52, 0.73, 0.46], [0.56, 0.68, 0.42], [0.56, 0.0, 0.0]], steel, 0.24)
	for side: float in [-1.0, 1.0]:
		b.s.box(Vector3(side * 0.665, 0.59, -0.51), Vector3(0.16, 0.41, 0.47), gold, true)
	var drum := Body.along(Vector3(-0.52, 0.879, -0.51), Vector3(0.52, 0.879, -0.51))
	b.turned(drum, [[0.0, 0.0, 0.0], [0.0, 0.29, 0.29], [0.105, 0.29, 0.29],
			[0.105, 0.184, 0.184], [0.935, 0.184, 0.184], [0.935, 0.29, 0.29],
			[1.04, 0.29, 0.29], [1.04, 0.0, 0.0]], 8, steel)
	b.turned(drum, [[0.155, 0.184, 0.184], [0.205, 0.20, 0.20], [0.83, 0.20, 0.20],
			[0.883, 0.184, 0.184]], 8, Models.fin(CREAM))
	b.tube(Vector3(-0.25, 1.047, -0.47), Vector3(-0.25, 16.85, -0.168), 0.032, steel)
	b.s.box(Vector3(0.56, 0.515, -1.028), Vector3(0.224, 0.115, 0.068), Models.fin(GOLD, Models.LIT_SIGN), true)
	b.turned(_at(0.71, 0, -0.786), [[0.74, 0.079, 0.079], [0.899, 0.074, 0.074],
			[0.935, 0.0, 0.0]], 6, Models.fin(GOLD))


## One shallow curl at each end. Two score bars give the falling page a face.
static func _sheet(b: Body) -> void:
	var front: Array[Vector3] = [Vector3(-0.30, 0.047, -0.424), Vector3(-0.31, 0.02, -0.24),
			Vector3(-0.31, 0.02, 0.26), Vector3(-0.29, 0.063, 0.428)]
	var back: Array[Vector3] = [Vector3(0.32, 0.05, -0.429), Vector3(0.31, 0.02, -0.24),
			Vector3(0.31, 0.02, 0.26), Vector3(0.28, 0.099, 0.415)]
	_cloth(b.s, front, back, Vector3(0, -0.04, 0), Models.fin(IVORY))
	for z: float in [-0.15, 0.14]:
		b.s.quad(Vector3(-0.224, 0.021, z - 0.032), Vector3(0.224, 0.021, z - 0.032),
				Vector3(0.224, 0.021, z + 0.032), Vector3(-0.224, 0.021, z + 0.032), Models.fin(INK), Vector3.UP)


## Five intersecting dust lobes with a light crown and warm shadow.
static func _puff(b: Body) -> void:
	var dust := Models.fin(Color("#dfcaab"))
	b.ball(_at(0.0, 0.6, 0.0), Vector3(0.366, 0.35, 0.361), 6, Models.fin(IVORY))
	b.ball(_at(-0.254, 0.348, 0.045), Vector3(0.287, 0.277, 0.333), 6, dust)
	b.ball(_at(0.251, 0.352, -0.04), Vector3(0.292, 0.282, 0.333), 6, dust)
	b.ball(_at(-0.024, 0.379, -0.249), Vector3(0.358, 0.294, 0.287), 6, dust)
	b.ball(_at(0.067, 0.298, 0.221), Vector3(0.28, 0.255, 0.315), 6, dust)


static func _sag(x: float) -> float:
	return -0.175 * (1.0 - pow(x / (ROPE_WIDE * 0.5), 2.0))


## The rope still meets both hands at the old ends. Ribbons shorten near its lowest point.
static func _rope(b: Body) -> void:
	var cord := Models.fin(IVORY)
	var edge := ROPE_WIDE * 0.5
	var rings: Array = []
	for i in 9:
		var x := lerpf(-edge, edge, i / 8.0)
		var ring: Array[Vector3] = []
		for j in 6:
			var q := Vector2.from_angle(TAU * j / 6.0) * 0.062
			ring.append(Vector3(x, _sag(x) + q.x, q.y))
		rings.append(ring)
	for i in 8:
		var finish := Models.fin(IVORY, Models.LIT_SIGN) if i in [1, 6] else cord
		for j in 6:
			var k := (j + 1) % 6
			var a: Vector3 = rings[i][j]
			var c: Vector3 = rings[i][k]
			b.s.quad(a, c, rings[i + 1][k], rings[i + 1][j], finish, (a + c) * 0.5 - Vector3(a.x, _sag(a.x), 0))
	for side: int in [0, 8]:
		var centre := Vector3(-edge if side == 0 else edge, 0, 0)
		for j in 6:
			b.s.tri(centre, rings[side][j], rings[side][(j + 1) % 6], cord, centre.normalized())
	var colours: Array[Color] = [ROSE, GOLD, TEAL]
	for i in 9:
		var x := (i - 4) * ROPE_WIDE / 9.0
		var y := _sag(x)
		var lean := 0.084 * (-1.0 if i % 2 == 0 else 1.0)
		var drop := 0.23 + absf(x) * 0.044
		var ribbon := Models.fin(colours[i % colours.size()])
		_cloth(b.s, [Vector3(x - 0.09, y, 0.018), Vector3(x - 0.112 + lean, y - 0.16, 0.067),
				Vector3(x - 0.122 + lean, y - drop, 0.105)],
				[Vector3(x + 0.09, y, 0.018), Vector3(x + 0.108 + lean, y - 0.16, 0.064),
				Vector3(x + 0.117 + lean, y - drop + 0.06, 0.057)], Vector3(0, 0, -0.044), ribbon)
		if i % 2 == 0:
			for side: float in [-1.0, 1.0]:
				var grip := Vector3(x + side * 0.022, y + 0.041, 0.0)
				var curl := Vector3(x + side * 0.125, y + 0.13, side * 0.197)
				var tip := Vector3(x + side * 0.2, y + 0.161, side * 0.082)
				_cloth(b.s, [grip + Vector3.DOWN * 0.033, curl + Vector3.DOWN * 0.066, tip + Vector3.DOWN * 0.077],
						[grip + Vector3.UP * 0.033, curl + Vector3.UP * 0.08, tip + Vector3.UP * 0.072],
						Vector3(0, 0, -side * 0.058), ribbon)
			b.ball(_at(x, y + 0.034, 0.076), Vector3(0.071, 0.076, 0.067), 6, cord)


## A rose hem hangs in broad folds. The cake, bottle and two chunky cups have room on top.
static func _sweets(b: Body) -> void:
	var cloth := Models.fin(IVORY)
	var hem := Models.fin(ROSE)
	var wood := Models.fin(Color("#805542"))
	for x: float in [-0.42, 0.42]:
		for z: float in [-0.221, 0.221]:
			b.prism(_at(x, 0, z), [[0.0, 0.0, 0.0], [0.0, 0.045, 0.045], [0.77, 0.063, 0.063],
					[0.77, 0.0, 0.0]], wood)
	b.s.box(Vector3(0, 0.78, 0), Vector3(1.08, 0.10, 0.66), cloth, true)
	var outline: Array[Vector2] = [Vector2(-0.54, -0.33), Vector2(-0.27, -0.33), Vector2(0, -0.33),
			Vector2(0.27, -0.33), Vector2(0.54, -0.33), Vector2(0.54, 0), Vector2(0.54, 0.33),
			Vector2(0.27, 0.33), Vector2(0, 0.33), Vector2(-0.27, 0.33), Vector2(-0.54, 0.33), Vector2(-0.54, 0)]
	for i in outline.size():
		var j := (i + 1) % outline.size()
		var a := outline[i]
		var c := outline[j]
		var d := a * (0.87 if i % 2 == 0 else 0.97)
		var e := c * (0.87 if j % 2 == 0 else 0.97)
		var low := 0.24 + 0.07 * (i % 2)
		var next_low := 0.24 + 0.07 * (j % 2)
		var out := Vector3(c.y - a.y, 0, a.x - c.x)
		b.s.quad(_plane(a, 0.79), _plane(c, 0.79), _plane(e, next_low + 0.11), _plane(d, low + 0.11), cloth, out)
		b.s.quad(_plane(d, low + 0.11), _plane(e, next_low + 0.11), _plane(e, next_low), _plane(d, low), hem, out)
		b.s.quad(_plane(d, low), _plane(e, next_low), _plane(e * 0.84, next_low), _plane(d * 0.84, low), hem, Vector3.DOWN)
		b.s.quad(_plane(a * 0.84, 0.79), _plane(c * 0.84, 0.79), _plane(e * 0.84, next_low),
				_plane(d * 0.84, low), cloth, -out)
	var cake := _at(-0.256, 0, 0.003)
	b.turned(cake, [[0.831, 0.208, 0.172], [0.881, 0.214, 0.178]], 8, Models.fin(CREAM))
	b.turned(cake, [[0.874, 0.188, 0.157], [0.993, 0.184, 0.154]], 8, Models.fin(GOLD))
	b.turned(cake, [[0.993, 0.186, 0.156], [1.035, 0.161, 0.134],
			[1.035, 0.0, 0.0]], 8, cloth)
	var bottle := _at(0.27, 0, 0.067)
	b.turned(bottle, [[0.829, 0.0, 0.0], [0.829, 0.094, 0.094], [1.008, 0.094, 0.094],
			[1.072, 0.046, 0.046], [1.112, 0.038, 0.038]], 8, Models.fin(JADE))
	b.turned(bottle, [[1.105, 0.048, 0.048], [1.152, 0.043, 0.043], [1.152, 0.0, 0.0]], 8,
			Models.fin(GOLD, Models.LIT_SIGN))
	for x: float in [0.044, 0.218]:
		b.turned(_at(x, 0, -0.192), [[0.831, 0.058, 0.058], [0.882, 0.059, 0.059],
				[0.964, 0.075, 0.075], [0.964, 0.027, 0.027], [0.92, 0.022, 0.022], [0.92, 0.0, 0.0]],
				6, Models.fin(Color("#bfdbd1")))
