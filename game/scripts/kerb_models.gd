extends RefCounted
## The pavement scenes' hand props, shaped for the low driving view and packed into the existing batches.

const Models := preload("res://scripts/models.gd")
const PropFamily := preload("res://scripts/prop_family.gd")
const PeopleModels := preload("res://scripts/people_models.gd")
const RiderModels := preload("res://scripts/rider_models.gd")
const Body := RiderModels.Body

const CREAM := Color("#fff2d8")
const RED := Color("#dc3328")
const DARK := Color("#34262a")
const GLINT := Color("#fff5d4")
const DOUGH := Color("#ce863b")
const PINK := Color("#f28fae")
const PAPER := Color("#f5dbab")
const POLE := Vector3(0, 0, 0.34)

static var _props: ArrayMesh
static var _yard: ArrayMesh


## Rider, stopped rider, clamp and lizak share the police-stop and clamping batch.
static func prop_mesh() -> ArrayMesh:
	if _props == null:
		_props = PropFamily.aligned(prop_shapes())
	return _props


## Dog, bag, open cart and folded cart share the yard batch.
static func yard_mesh() -> ArrayMesh:
	if _yard == null:
		_yard = PropFamily.aligned(yard_shapes())
	return _yard


## Use the two corn poses at the kerb and leave out the city family's unused duo and wipeout slots.
static func prop_shapes() -> Array:
	var riding := PeopleModels._corn(0)
	var stopped := PeopleModels._corn(3)
	# Both poses start with the same frame. Translate only the figure that follows it.
	var frame_end := 0
	while frame_end < stopped.pos.size() and riding.pos[frame_end] == stopped.pos[frame_end]:
		frame_end += 3
	for i in range(frame_end, stopped.pos.size()):
		stopped.pos[i] += Vector3(0.05, 0, 0.20)
	var extra := riding.pos.size() - stopped.pos.size()
	if extra > 0:
		var start := stopped.pos.size()
		stopped.pos.resize(start + extra)
		stopped.nrm.append_array(riding.nrm.slice(start))
		stopped.col.append_array(riding.col.slice(start))
		stopped.uv.append_array(riding.uv.slice(start))
		stopped.flip.append_array(riding.flip.slice(start / 3))
		stopped.solid.resize(riding.solid.size())
	var clamp_model := _clamp()
	var paddle := _lizak()
	var shapes := [riding, stopped, Models.Shape.new(), Models.Shape.new()]
	_section(shapes[2], riding, false)
	_section(shapes[3], riding, false)
	for i in shapes.size():
		var shape: Models.Shape = shapes[i]
		_section(shape, clamp_model, i == 2)
		_section(shape, paddle, i == 3)
	return shapes


## Copy the tray and cart once into each roof pose. The rest collapses in the unused slots.
static func yard_shapes() -> Array:
	var dog := _dog()
	var bag := _bag()
	var cart := _cart()
	var open := Body.new()
	var shut := Body.new()
	_canopy(open, true)
	_canopy(shut, false)
	var shapes: Array[Models.Shape] = []
	for i in 4:
		var shape := Models.Shape.new()
		_section(shape, dog, i == 0)
		_section(shape, bag, i == 1)
		_section(shape, cart.s, i >= 2)
		_section(shape, shut.s if i == 3 else open.s, i >= 2)
		shapes.append(shape)
	return shapes


## Carry finishes and winding even on a section folded away to its origin.
static func _section(to: Models.Shape, from: Models.Shape, shown: bool) -> void:
	var count := from.pos.size()
	if shown:
		to.pos.append_array(from.pos)
		to.solid.append_array(from.solid)
	else:
		to.pos.resize(to.pos.size() + count)
		to.solid.resize(to.solid.size() + count / 3)
	to.col.append_array(from.col)
	to.uv.append_array(from.uv)
	to.nrm.append_array(from.nrm)
	to.flip.append_array(from.flip)


## A chest-led stride with separated paws, floppy ears and a tail that hooks up behind the rump.
static func _dog() -> Models.Shape:
	var b := Body.new()
	var coat := Models.fin(Color.WHITE, Models.PAINT)
	var bib := Models.fin(Color("#f0d5ac"))
	var ears := Models.fin(Color("#80502e"))
	var muzzle := Models.fin(Color("#e6bc85"))
	var nose := Models.fin(DARK)
	var along_back := Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN)
	b.turned(Transform3D(along_back, Vector3(0, 0.64, 0)), [
		[-0.44, 0.0, 0.0, -0.03], [-0.34, 0.21, 0.24, 0.025], [-0.17, 0.23, 0.245, 0.02],
		[0.12, 0.175, 0.165], [0.34, 0.18, 0.19, 0.03], [0.43, 0.0, 0.0, 0.04]], 8, coat)
	b.turned(Body.along(Vector3(0, 0.48, -0.28), Vector3(0, 0.93, -0.52)), [
		[-0.02, 0.0, 0.0], [0.10, 0.20, 0.19], [0.25, 0.175, 0.18],
		[0.37, 0.125, 0.12], [0.46, 0.0, 0.0]], 6, bib)
	b.ball(Transform3D(Basis.IDENTITY, Vector3(0, 0.90, -0.51)), Vector3(0.156, 0.17, 0.183), 8, coat)
	b.turned(Transform3D(along_back, Vector3(0, 0.879, -0.604)), [
		[-0.15, 0.0, 0.0], [-0.13, 0.075, 0.058], [-0.048, 0.107, 0.074], [0.075, 0.13, 0.105]], 6, muzzle)
	b.turned(Transform3D(along_back, Vector3(0, 0.906, -0.723)),
		[[-0.046, 0.0, 0.0], [-0.026, 0.071, 0.05], [0.04, 0.067, 0.048]], 6, nose)
	for side: float in [-1.0, 1.0]:
		var ear := Body.along(Vector3(side * 0.115, 1.035, -0.49), Vector3(side * 0.185, 0.76, -0.43))
		b.turned(ear, [[0.0, 0.0, 0.0], [0.055, 0.072, 0.106], [0.20, 0.047, 0.078],
			[0.285, 0.0, 0.0]], 6, ears)
		b.s.tri(Vector3(side * 0.138, 0.966, -0.575), Vector3(side * 0.145, 0.917, -0.584),
				Vector3(side * 0.113, 0.942, -0.622), nose, Vector3(side, 0.25, -0.6))
	var tail := Body.along(Vector3(0, 0.69, 0.32), Vector3(0.035, 1.09, 0.60))
	b.turned(tail, [[0.0, 0.064, 0.065], [0.17, 0.099, 0.095], [0.33, 0.109, 0.104, 0.025],
		[0.46, 0.074, 0.072, 0.06], [0.54, 0.0, 0.0, 0.12]], 8, coat)
	var legs: Array[Array] = [
		[Vector3(-0.139, 0.55, -0.29), Vector3(-0.16, 0.32, -0.39), Vector3(-0.18, 0.065, -0.49)],
		[Vector3(0.139, 0.55, -0.27), Vector3(0.16, 0.29, -0.14), Vector3(0.167, 0.145, -0.27)],
		[Vector3(-0.132, 0.56, 0.26), Vector3(-0.16, 0.29, 0.32), Vector3(-0.17, 0.12, 0.56)],
		[Vector3(0.132, 0.55, 0.27), Vector3(0.17, 0.32, 0.16), Vector3(0.18, 0.056, 0.29)],
	]
	for leg: Array in legs:
		b.limb(leg[0], leg[1], leg[2], [0.0, 0.067, 0.10], [0.05, 0.058], [0.0, 0.037, 0.047], coat, ears, true)
		b.prism(Transform3D(Basis.IDENTITY, leg[2] - Vector3.BACK * 0.03),
				[[-0.055, 0.0, 0.0], [-0.055, 0.053, 0.076], [0.038, 0.041, 0.061], [0.038, 0.0, 0.0]], ears)
	var collar := Body.along(Vector3(0, 0.66, -0.36), Vector3(0, 0.91, -0.52))
	b.turned(collar, [[0.115, 0.187, 0.196], [0.204, 0.174, 0.188]], 6, Models.fin(DARK))
	b.turned(collar, [[0.15, 0.183, 0.195], [0.196, 0.179, 0.192]], 6, Models.fin(GLINT, Models.LIT_SIGN))
	return b.s


## A pinched paper sack, with a wrap peeking over the edge and two broad paper loops.
static func _bag() -> Models.Shape:
	var b := Body.new()
	var paper := Models.fin(PAPER)
	var fold := Models.fin(Color("#b87e49"))
	var wrap := Models.fin(CREAM)
	var stripe := Models.fin(RED)
	b.prism(Transform3D.IDENTITY, [[0.0, 0.0, 0.0], [0.0, 0.20, 0.135], [0.055, 0.241, 0.166],
		[0.175, 0.255, 0.182], [0.30, 0.235, 0.145, 0.012], [0.393, 0.203, 0.091, 0.03],
		[0.39, 0.173, 0.057, 0.03], [0.316, 0.0, 0.0, 0.03]], paper, 0.21)
	# One wraparound band follows the taper rather than making a collar of square blocks.
	b.prism(Transform3D.IDENTITY, [[0.134, 0.253, 0.179], [0.175, 0.258, 0.185],
		[0.246, 0.246, 0.165, 0.007]], stripe, 0.21)
	for side: float in [-1.0, 1.0]:
		var z := 0.03 + side * 0.103
		var loop := PackedVector2Array([Vector2(-0.126, 0.329), Vector2(-0.109, 0.473), Vector2(-0.043, 0.502),
			Vector2(0.043, 0.502), Vector2(0.109, 0.473), Vector2(0.126, 0.329)])
		var hole := PackedVector2Array([Vector2(-0.083, 0.329), Vector2(-0.070, 0.443), Vector2(-0.033, 0.460),
			Vector2(0.033, 0.460), Vector2(0.070, 0.443), Vector2(0.083, 0.329)])
		for j in loop.size() - 1:
			for face: Vector3 in [Vector3.BACK, Vector3.FORWARD]:
				b.s.quad(Vector3(loop[j].x, loop[j].y, z), Vector3(loop[j + 1].x, loop[j + 1].y, z),
					Vector3(hole[j + 1].x, hole[j + 1].y, z), Vector3(hole[j].x, hole[j].y, z), fold, face)
	var roll := Transform3D(Basis(Vector3.BACK, -0.29), Vector3(0.088, 0.40, 0.018))
	b.turned(roll, [[-0.09, 0, 0], [-0.09, 0.069, 0.061], [0.072, 0.081, 0.073],
		[0.132, 0.065, 0.064], [0.136, 0.047, 0.045]], 8, wrap)
	b.turned(roll, [[0.136, 0.047, 0.045], [0.137, 0, 0]], 8, Models.fin(Color("#9d623b")))
	return b.s


## A hub shield backed by a crooked arm and two hooks, with the lock proud of its rear edge.
static func _clamp() -> Models.Shape:
	var b := Body.new()
	var yellow := Models.fin(Color("#ffd23d"))
	var deep := Models.fin(Color("#e9a824"))
	var lock := Models.fin(RED, Models.LIT_SIGN)
	var across := Basis(Vector3.BACK, -PI * 0.5)
	b.turned(Transform3D(across, Vector3(-0.094, 0, 0)), [
		[-0.086, 0.0, 0.0], [-0.086, 0.318, 0.32],
		[0.041, 0.318, 0.32], [0.041, 0.0, 0.0]], 8, yellow)
	b.limb(Vector3(-0.125, 0.18, 0.075), Vector3(-0.15, 0.41, 0.044), Vector3(0.20, 0.42, -0.015),
		[0.0, 0.079, 0.095], [0.073, 0.092], [0.0, 0.052, 0.085], yellow, yellow)
	b.block(Transform3D(Basis(Vector3.UP, 0.15), Vector3(0.156, 0.411, -0.007)),
			Vector3.ZERO, Vector3(0.101, 0.10, 0.17), yellow)
	for side: float in [-1.0, 1.0]:
		var z := 0.36 * side
		b.limb(Vector3(-0.13, -0.12, side * 0.15), Vector3(-0.128, -0.083, side * 0.442),
			Vector3(0.145, -0.076, side * 0.445), [0.0, 0.066, 0.074], [0.067, 0.07],
			[0.0, 0.054, 0.057], yellow, deep)
		var hook := Body.along(Vector3(0.136, -0.076, side * 0.444), Vector3(0.19, -0.112, z))
		b.prism(hook, [[-0.04, 0.063, 0.056], [0.067, 0.053, 0.048], [0.106, 0.0, 0.0]], yellow, 0.19)
	b.prism(Transform3D(Basis.IDENTITY, Vector3(-0.16, 0.015, 0.158)),
		[[-0.102, 0.0, 0.0], [-0.102, 0.061, 0.082], [0.095, 0.061, 0.082],
			[0.095, 0.0, 0.0]], lock, 0.28)
	return b.s


## A double-sided lizak with a broad red annulus and a white reflector on each face.
static func _lizak() -> Models.Shape:
	var b := Body.new()
	var red := Models.fin(RED, Models.LIT_SIGN)
	var white := Models.fin(CREAM, Models.LIT_SIGN)
	var rim := Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0.67, 0))
	b.turned(rim, [[-0.035, 0.0, 0.0], [-0.035, 0.255, 0.255]], 12, white)
	b.turned(rim, [[-0.035, 0.255, 0.255], [-0.032, 0.375, 0.375],
		[0.032, 0.375, 0.375], [0.035, 0.255, 0.255]], 12, red)
	b.turned(rim, [[0.035, 0.255, 0.255], [0.035, 0.0, 0.0]], 12, white)
	b.turned(Transform3D.IDENTITY, [[-0.04, 0.0, 0.0], [-0.04, 0.036, 0.036],
		[0.079, 0.036, 0.036], [0.36, 0.032, 0.032]], 6, Models.fin(CREAM))
	return b.s


## One rounded cart under both roofs. The wheels and the lifted counter leave air under the skirt.
static func _cart() -> Body:
	var b := Body.new()
	var wood := Models.fin(Color("#b56838"))
	var top := Models.fin(CREAM)
	var paint := Models.fin(Color.WHITE, Models.PAINT)
	var cream := Models.fin(Color("#f9dca8"))
	b.prism(Transform3D.IDENTITY, [[0.18, 0.0, 0.0], [0.18, 0.35, 0.239], [0.28, 0.39, 0.251],
		[0.69, 0.381, 0.25], [0.82, 0.409, 0.267]], wood, 0.30)
	var apron := PackedVector2Array([Vector2(0.391, 0.161), Vector2(0.273, 0.254), Vector2(-0.273, 0.254),
		Vector2(-0.391, 0.161), Vector2(-0.391, -0.161), Vector2(-0.273, -0.254),
		Vector2(0.273, -0.254), Vector2(0.391, -0.161)])
	for i in apron.size():
		var a := apron[i]
		var c := apron[(i + 1) % apron.size()]
		var strips := 5 if i % 4 == 1 else (3 if i % 2 == 1 else 1)
		var out := Vector3(a.x + c.x, 0, a.y + c.y)
		for k in strips:
			var lo := a.lerp(c, float(k) / strips)
			var hi := a.lerp(c, float(k + 1) / strips)
			b.s.quad(Vector3(lo.x, 0.282, lo.y), Vector3(hi.x, 0.282, hi.y),
				Vector3(hi.x * 1.065, 0.766, hi.y * 1.065), Vector3(lo.x * 1.065, 0.766, lo.y * 1.065),
				paint if (k + i) % 2 == 0 else cream, out)
	b.prism(Transform3D.IDENTITY, [[0.744, 0.0, 0.0], [0.744, 0.402, 0.257], [0.775, 0.44, 0.287],
		[0.851, 0.421, 0.276], [0.851, 0.0, 0.0]], top, 0.28)
	for side: float in [-1.0, 1.0]:
		RiderModels._drum(b, Vector3(side * 0.351, 0.14, -0.153), 0.1515, 0.066, Models.fin(DARK))
		RiderModels._drum(b, Vector3(side * 0.419, 0.14, -0.153), 0.069, 0.025, wood)
		var foot := Vector3(side * 0.281, 0.006, 0.17)
		var mount := Vector3(side * 0.31, 0.24, 0.16)
		b.turned(Body.along(foot, mount), [[0.0, 0.0, 0.0], [0.0, 0.045, 0.045],
			[foot.distance_to(mount), 0.045, 0.045]], 6, Models.fin(DARK))
	var tray := Transform3D(Basis.IDENTITY, Vector3(0, 0.85, -0.021))
	b.prism(tray, [[0.0, 0.325, 0.157], [0.072, 0.344, 0.173], [0.072, 0.299, 0.129],
		[0.032, 0.278, 0.112], [0.032, 0.0, 0.0]], Models.fin(Color("#48605b")), 0.14)
	_ring_doughnut(b, Transform3D(Basis.IDENTITY, Vector3(-0.155, 0.929, -0.032)), 0.083, 0.043, Models.fin(PINK))
	_ring_doughnut(b, Transform3D(Basis.IDENTITY, Vector3(0.155, 0.942, -0.032)), 0.089, 0.045, Models.fin(Color("#753e36")))
	b.tube(POLE + Vector3.UP * 0.12, POLE + Vector3.UP * 2.32, 0.039, Models.fin(Color("#84796b")), 6)
	var sign := Transform3D(Basis(Vector3.UP, 0.56) * Basis(Vector3.RIGHT, 1.28), POLE + Vector3(0, 2.405, -0.022))
	_ring_doughnut(b, sign, 0.156, 0.079, Models.fin(PINK, Models.LIT_SIGN))
	return b


## Eight segments around the hole, with baked icing on the upper half of a six-sided section.
static func _ring_doughnut(b: Body, xf: Transform3D, major: float, minor: float, icing: Array) -> void:
	var dough := Models.fin(DOUGH)
	var pos := PackedVector3Array()
	for i in 8:
		var ring := Vector3(cos(TAU * i / 8.0), 0.0, sin(TAU * i / 8.0))
		for k in 6:
			var a := TAU * k / 6.0
			pos.append(xf * (ring * (major + minor * cos(a)) + Vector3.UP * (minor * sin(a))))
	for i in 8:
		var j := (i + 1) % 8
		var centre := xf * (Vector3(cos(TAU * (i + 0.5) / 8.0), 0, sin(TAU * (i + 0.5) / 8.0)) * major * cos(PI / 8.0))
		for k in 6:
			var n := (k + 1) % 6
			var a := pos[i * 6 + k]
			var c := pos[j * 6 + k]
			var d := pos[j * 6 + n]
			var e := pos[i * 6 + n]
			b.s.quad(a, c, d, e, icing if k < 3 else dough, (a + c + d + e) * 0.25 - centre)


## Eight cloth panels fall from the crown. Each hem dips between its two ribs.
static func _canopy(b: Body, opened: bool) -> void:
	var paint := Models.fin(Color.WHITE, Models.PAINT)
	var cream := Models.fin(CREAM)
	var crown := POLE + Vector3.UP * 2.34
	var lip := Vector3.DOWN * 0.045
	var radius := Vector2(0.75, 0.72) if opened else Vector2(0.09, 0.084)
	var rib_y := 2.126 if opened else 1.568
	var hem_y := 2.044 if opened else 1.529
	for i in 8:
		var a := Vector2.from_angle(TAU * i / 8.0)
		var c := Vector2.from_angle(TAU * (i + 1) / 8.0)
		var mid := (a + c) * (0.513 if opened else 0.57)
		var hem := [POLE + Vector3(radius.x * a.x, rib_y, radius.y * a.y),
			POLE + Vector3(radius.x * mid.x, hem_y, radius.y * mid.y),
			POLE + Vector3(radius.x * c.x, rib_y, radius.y * c.y)]
		var cloth := paint if i % 2 == 0 else cream
		for j in 2:
			var p: Vector3 = hem[j]
			var q: Vector3 = hem[j + 1]
			b.s.tri(crown, p, q, cloth, Vector3.UP)
			b.s.tri(crown + lip, p + lip, q + lip, cloth, Vector3.DOWN)
			var out := (p + q) * 0.5 - POLE
			b.s.quad(p, q, q + lip, p + lip, cloth, Vector3(out.x, 0, out.z))


## The unit carton keeps the physics box's centre and extents. Tape, seam and label fold with it.
static func carton_mesh() -> ArrayMesh:
	var b := Body.new()
	var board := Models.fin(Color.WHITE, Models.PAINT)
	var tape := Models.fin(Color("#f4be59"))
	var seam := Models.fin(Color("#7d553d"))
	var label := Models.fin(Color("#fff0d5"))
	b.prism(Transform3D.IDENTITY, [[-0.5, 0.0, 0.0], [-0.5, 0.438, 0.446, 0.008],
		[-0.409, 0.5, 0.5], [0.418, 0.5, 0.5], [0.493, 0.46, 0.445, -0.019],
		[0.493, 0.0, 0.0, -0.019]], board, 0.16)
	# These flat marks are laid just above the board, with the tape tucked over both ends.
	for side: float in [-1.0, 1.0]:
		var a := Vector3(side * 0.501, 0.102, -0.127)
		var c := Vector3(side * 0.501, 0.418, -0.127)
		var d := Vector3(side * 0.461, 0.5, -0.127)
		var across := Vector3(0, 0, 0.254)
		b.s.quad(a, c, c + across, a + across, tape, Vector3.RIGHT * side)
		b.s.quad(c, d, d + across, c + across, tape, Vector3(side, 1, 0))
	b.s.quad(Vector3(-0.461, 0.5, -0.127), Vector3(0.461, 0.5, -0.127),
		Vector3(0.461, 0.5, 0.127), Vector3(-0.461, 0.5, 0.127), tape, Vector3.UP)
	for side: float in [-1.0, 1.0]:
		b.s.quad(Vector3(-0.052, 0.496, side * 0.124), Vector3(0.052, 0.496, side * 0.124),
			Vector3(0.052, 0.496, side * 0.424), Vector3(-0.052, 0.496, side * 0.424), seam, Vector3.UP)
	b.s.quad(Vector3(0.112, 0.076, -0.501), Vector3(0.387, 0.076, -0.501),
		Vector3(0.387, 0.338, -0.501), Vector3(0.112, 0.338, -0.501), label, Vector3.FORWARD)
	b.s.quad(Vector3(0.12, 0.231, -0.503), Vector3(0.379, 0.231, -0.503),
		Vector3(0.379, 0.329, -0.503), Vector3(0.12, 0.329, -0.503), Models.fin(GLINT, Models.LIT_SIGN), Vector3.FORWARD)
	return b.s.mesh()
