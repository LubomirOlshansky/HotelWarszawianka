extends RefCounted
## Faceted pavement works. Parts keep the stage's local origins so the clips and loose props still line up.

const Models := preload("res://scripts/models.gd")
const PropFamily := preload("res://scripts/prop_family.gd")
const Body := preload("res://scripts/rider_models.gd").Body
const WorksKit := preload("res://scripts/works_kit.gd")

const DARK := Color("#303035")
const STEEL := Color("#9da5a6")
const CONCRETE := Color("#b7b0a1")
const CAST_IRON := Color("#54575c")
const WELL := Color("#19191d")
const AMBER := Color("#ffb21e")

## Alpha uses the actor's existing look bits for the related models in each works shape.
const ALT_LOOK := 1
const STANDARD := Models.NOT_LOOK + ALT_LOOK
const ALTERNATE := Models.LOOK + ALT_LOOK


## Share triangle slots wherever shapes use the same finish. Empty slots collapse at the origin.
static func family_shapes(rows: Array[Models.Shape]) -> Array[Models.Shape]:
	var groups := {}
	var shapes: Array[Models.Shape] = []
	for i in rows.size():
		shapes.append(Models.Shape.new())
		var row := rows[i]
		for v in range(0, row.pos.size(), 3):
			var colour := row.col[v]
			var uv := row.uv[v]
			if not groups.has(colour):
				groups[colour] = {}
			var parts: Dictionary = groups[colour]
			if not parts.has(uv):
				parts[uv] = [[], [], [], []]
			var slots: Array = parts[uv]
			slots[i].append(v)
	var colours := PackedColorArray()
	var finishes := PackedVector2Array()
	for colour: Color in groups:
		var parts: Dictionary = groups[colour]
		for uv: Vector2 in parts:
			var slots: Array = parts[uv]
			var count := maxi(maxi(slots[0].size(), slots[1].size()), maxi(slots[2].size(), slots[3].size()))
			var end := colours.size() + count * 3
			var colour_run := PackedColorArray()
			colour_run.resize(count * 3)
			colour_run.fill(colour)
			colours.append_array(colour_run)
			var finish_run := PackedVector2Array()
			finish_run.resize(count * 3)
			finish_run.fill(uv)
			finishes.append_array(finish_run)
			for i in rows.size():
				var shape := shapes[i]
				var row := rows[i]
				var occupied: Array = slots[i]
				for v: int in occupied:
					shape.pos.append(row.pos[v])
					shape.pos.append(row.pos[v + 1])
					shape.pos.append(row.pos[v + 2])
					var normal := row.nrm[v]
					shape.nrm.append(normal)
					shape.nrm.append(normal)
					shape.nrm.append(normal)
				var solid := PackedByteArray()
				solid.resize(occupied.size())
				solid.fill(1)
				shape.solid.append_array(solid)
				shape.solid.resize(end / 3)
				shape.pos.resize(end)
				shape.nrm.resize(end)
	for s in shapes:
		# Their source triangles already have clockwise winding.
		s.flip.resize(s.solid.size())
		s.col = colours
		s.uv = finishes
	return shapes


## Commit the packed shapes to one actor surface.
static func family(rows: Array[Models.Shape]) -> ArrayMesh:
	return PropFamily.aligned(family_shapes(rows))


static func _at(p: Vector3) -> Transform3D:
	return Transform3D(Basis.IDENTITY, p)


## A capped cross pin marks the articulation on both sides of the arm.
static func _pin(b: Body, x0: float, x1: float, y: float, z: float, r: float, f: Array, sides := 8) -> void:
	var xf := Body.along(Vector3(x0, y, z), Vector3(x1, y, z))
	var span := x1 - x0
	b.turned(xf, [[0.0, 0.0, 0.0], [0.0, r, r], [span, r, r], [span, 0.0, 0.0]], sides, f)


## A short tracked chassis and a rounded house under an open, pitched canopy.
static func digger() -> Models.Shape:
	var b := Body.new()
	var s := b.s
	var rubber := Models.fin(DARK)
	var rollers := Models.fin(STEEL)
	var paint := Models.fin(Color.WHITE, Models.PAINT)
	var shade := Models.fin(CONCRETE, Models.PAINT)
	var track := PackedVector2Array([Vector2(-0.63, 0), Vector2(0.63, 0), Vector2(0.78, 0.09),
			Vector2(0.86, 0.24), Vector2(0.77, 0.39), Vector2(0.62, 0.46), Vector2(-0.62, 0.46),
			Vector2(-0.77, 0.39), Vector2(-0.86, 0.24), Vector2(-0.78, 0.09)])
	for side: float in [-1.0, 1.0]:
		s.xform = Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(side * 0.4, 0, 0))
		WorksKit._sweep(s, track, -0.14, 0.14, rubber)
		s.xform = Transform3D.IDENTITY
		for z: float in [-0.61, 0.0, 0.61]:
			var x := side * 0.54
			var radius := 0.105 if z == 0.0 else 0.165
			var centre := Vector3(x + side * 0.043, 0.225, z)
			for k in 6:
				var a := Vector2.from_angle(TAU * k / 6.0) * radius
				var c := Vector2.from_angle(TAU * (k + 1) / 6.0) * radius
				var lip := Vector3(-side * 0.043, 0, 0)
				s.tri(centre, centre + lip + Vector3(0, a.y, a.x),
						centre + lip + Vector3(0, c.y, c.x), rollers, Vector3(side, 0, 0))
	b.turned(_at(Vector3(0, 0.44, 0)), [[0.0, 0.38, 0.50], [0.15, 0.38, 0.50]], 8, rubber)
	b.turned(_at(Vector3(0, 0.54, 0)), [[0.04, 0.0, 0.0, 0.04], [0.06, 0.53, 0.81, 0.04],
			[0.36, 0.51, 0.72, 0.04], [0.36, 0.0, 0.0, 0.04]], 8, paint)
	b.turned(_at(Vector3(0, 0.82, 0.49)), [[0.0, 0.50, 0.37],
			[0.38, 0.42, 0.28, -0.06], [0.42, 0.0, 0.0, -0.075]], 8, shade)
	b.block(Transform3D.IDENTITY, Vector3(0, 0.94, -0.63), Vector3(0.34, 0.22, 0.30), paint)
	b.prism(_at(Vector3(0, 0.91, 0.13)), [[0.0, 0.24, 0.23], [0.11, 0.24, 0.21], [0.11, 0, 0]], rubber, 0.22)
	b.block(Transform3D(Basis(Vector3.RIGHT, 0.17), Vector3(0, 1.13, 0.32)),
			Vector3.ZERO, Vector3(0.48, 0.35, 0.12), rubber)
	for x: float in [-0.43, 0.43]:
		b.tube(Vector3(x * 0.95, 1.12, 0.66), Vector3(x, 2.19, 0.59), 0.055, rubber, 4)
	b.prism(Transform3D(Basis(Vector3.RIGHT, -0.10), Vector3(0, 2.22, 0.14)),
			[[-0.06, 0, 0], [-0.06, 0.55, 0.64], [0.065, 0.51, 0.60], [0.065, 0, 0]], paint, 0.14)
	_beacon(b, Vector3(0.31, 2.30, 0.52), 0.105, 0.15, rubber)
	# Two pitched panels make the rolled blade and its forward cutting edge.
	var blade_profile := [Vector2(-1.045, 0.05), Vector2(-0.975, 0.18), Vector2(-0.946, 0.32), Vector2(-0.99, 0.40)]
	for k in blade_profile.size() - 1:
		var a: Vector2 = blade_profile[k]
		var c: Vector2 = blade_profile[k + 1]
		var f := Models.fin(STEEL) if k == 0 else shade
		for side: float in [-1.0, 1.0]:
			var z := 0.065 if side > 0.0 else 0.0
			s.quad(Vector3(-0.54, a.y, a.x + z), Vector3(0.54, a.y, a.x + z), Vector3(0.54, c.y, c.x + z),
					Vector3(-0.54, c.y, c.x + z), f, Vector3(0, 0, side))
			s.quad(Vector3(side * 0.54, a.y, a.x), Vector3(side * 0.54, a.y, a.x + 0.065),
					Vector3(side * 0.54, c.y, c.x + 0.065), Vector3(side * 0.54, c.y, c.x), f, Vector3(side, 0, 0))
	s.quad(Vector3(-0.54, 0.40, -0.99), Vector3(0.54, 0.40, -0.99),
			Vector3(0.54, 0.40, -0.925), Vector3(-0.54, 0.40, -0.925), shade, Vector3.UP)
	s.box(Vector3(0, 0.225, -0.815), Vector3(0.97, 0.142, 0.23), rubber)
	return s


## A curved boom with its ram underneath, between the two existing pin centres.
static func boom(length: float) -> Models.Shape:
	var b := Body.new()
	var paint := Models.fin(Color.WHITE, Models.PAINT)
	var rubber := Models.fin(DARK)
	var steel := Models.fin(STEEL)
	b.limb(Vector3.ZERO, Vector3(0, 0.23, -length * 0.48), Vector3(0, 0, -length),
			[-0.04, 0.14, 0.16], [0.12, 0.16], [0.025, 0.085, 0.09], paint, paint, true)
	_pin(b, -0.17, 0.17, 0, 0, 0.12, steel, 6)
	_pin(b, -0.12, 0.12, 0, -length, 0.093, steel, 6)
	var start := Vector3(0, -0.19, -0.10)
	var joint := Vector3(0, 0.015, -length * 0.68)
	b.tube(start, start.lerp(joint, 0.62), 0.073, rubber, 6)
	b.tube(start.lerp(joint, 0.57), joint, 0.041, steel, 6)
	return b.s


## The tapered dipper arm carries a concave toothed scoop and a paintable load.
static func stick(length: float) -> Models.Shape:
	var b := Body.new()
	var arm := Models.fin(Color("#eeb32d"))
	var iron := Models.fin(DARK)
	b.prism(Body.along(Vector3.ZERO, Vector3.FORWARD), [[-0.06, 0, 0], [-0.06, 0.11, 0.13],
			[length * 0.43, 0.116, 0.13], [length, 0.077, 0.086], [length, 0, 0]], arm)
	var start := Vector3(0, 0.155, -0.10)
	var end := Vector3(0, 0.085, -length + 0.095)
	b.tube(start, start.lerp(end, 0.49), 0.065, iron, 6)
	b.tube(start.lerp(end, 0.45), end, 0.037, Models.fin(STEEL), 6)
	_pin(b, -0.11, 0.11, 0, -length, 0.09, Models.fin(STEEL), 6)
	_bucket(b, length)
	return b.s


static func _bucket(b: Body, length: float) -> void:
	var s := b.s
	var metal := Models.fin(DARK)
	var edge := Models.fin(STEEL)
	var load_fill := Models.fin(Color.WHITE, Models.PAINT)
	var shell := PackedVector2Array([Vector2(0.16, 0.2), Vector2(0.20, 0.01), Vector2(0.13, -0.14),
			Vector2(-0.03, -0.20), Vector2(-0.17, -0.15), Vector2(-0.22, -0.055)])
	var inside := PackedVector2Array([Vector2(0.108, 0.18), Vector2(0.146, 0.017), Vector2(0.09, -0.095),
			Vector2(-0.03, -0.145), Vector2(-0.13, -0.106), Vector2(-0.182, -0.034)])
	var at := func(x: float, p: Vector2) -> Vector3: return Vector3(x, p.y, p.x - length)
	for k in shell.size() - 1:
		var a := shell[k]
		var c := shell[k + 1]
		var out := Vector3(0, c.x - a.x, a.y - c.y)
		s.quad(at.call(-0.30, a), at.call(0.30, a), at.call(0.30, c), at.call(-0.30, c), metal, out)
		s.quad(at.call(-0.25, inside[k]), at.call(0.25, inside[k]), at.call(0.25, inside[k + 1]),
				at.call(-0.25, inside[k + 1]), metal, -out)
		for side: float in [-1.0, 1.0]:
			s.quad(at.call(side * 0.30, a), at.call(side * 0.30, c), at.call(side * 0.25, inside[k + 1]),
					at.call(side * 0.25, inside[k]), metal, out)
	for side: float in [-1.0, 1.0]:
		for k in range(1, shell.size() - 1):
			s.tri(at.call(side * 0.30, shell[0]), at.call(side * 0.30, shell[k]), at.call(side * 0.30, shell[k + 1]),
					metal, Vector3(side, 0, 0))
			s.tri(at.call(side * 0.25, inside[0]), at.call(side * 0.25, inside[k]), at.call(side * 0.25, inside[k + 1]),
					metal, Vector3(-side, 0, 0))
		s.quad(at.call(side * 0.30, shell[0]), at.call(side * 0.30, shell[-1]), at.call(side * 0.25, inside[-1]),
				at.call(side * 0.25, inside[0]), edge, Vector3.UP)
	for k: int in [0, shell.size() - 1]:
		s.quad(at.call(-0.30, shell[k]), at.call(0.30, shell[k]), at.call(0.25, inside[k]),
				at.call(-0.25, inside[k]), edge, Vector3.UP)
	for x: float in [-0.23, 0, 0.23]:
		var tooth := PackedVector2Array([Vector2(x - 0.047, 0.010), Vector2(x + 0.047, 0.010),
				Vector2(x + 0.035, 0.066), Vector2(x - 0.035, 0.066)])
		s.xform = _at(Vector3.DOWN * 0.125)
		WorksKit._sweep(s, tooth, -length - 0.287, -length - 0.151, edge)
	s.xform = Transform3D.IDENTITY
	# The empty paint reads as a deep shadow under the edge, the full paint as earth.
	b.prism(_at(Vector3(0, -0.062, -length + 0.012)), [[0.0, 0.23, 0.105],
			[0.095, 0.16, 0.067, 0.025], [0.095, 0, 0, 0.025]], load_fill)



## The broken rectangle has a dark floor just above the map surface so the map never fills the cut.
static func trench(b: Body) -> void:
	var s := b.s
	var asphalt := Models.fin(CONCRETE, Models.PAINT)
	var dirt := Models.fin(Color("#785641"))
	var black := Models.fin(Color("#221b17"))
	var border := PackedVector2Array([Vector2(-0.45, -0.84), Vector2(0.15, -0.88), Vector2(0.50, -0.78),
			Vector2(0.45, 0.12), Vector2(0.49, 0.81), Vector2(0.04, 0.87), Vector2(-0.48, 0.83), Vector2(-0.41, 0.28)])
	var floor_point := func(p: Vector2) -> Vector3: return Vector3(p.x * 0.76, 0.025, p.y * 0.88)
	for k in border.size():
		var a := border[k]
		var c := border[(k + 1) % border.size()]
		var qa: Vector3 = floor_point.call(a)
		var qc: Vector3 = floor_point.call(c)
		var top_a := Vector3(a.x, 0.13 + 0.03 * sin(k * 2.4), a.y)
		var top_c := Vector3(c.x, 0.13 + 0.03 * sin(((k + 1) % border.size()) * 2.4), c.y)
		var out := Vector3(a.x + c.x, 0, a.y + c.y)
		s.tri(Vector3(0, 0.025, 0), qa, qc, black, Vector3.UP)
		s.quad(qa, qc, top_c * Vector3(0.83, 1, 0.91), top_a * Vector3(0.83, 1, 0.91), dirt, -out)
		s.quad(top_a * Vector3(0.83, 1, 0.91), top_c * Vector3(0.83, 1, 0.91), top_c, top_a, asphalt, Vector3.UP)
		s.quad(top_a, top_c, Vector3(c.x, 0, c.y), Vector3(a.x, 0, a.y), dirt, out)
	b.tube(Vector3(-0.435, 0.134, 0.255), Vector3(0.455, 0.134, 0.255), 0.104, Models.fin(Color("#b96942")), 8)
	b.tube(Vector3(-0.18, 0.134, 0.255), Vector3(-0.078, 0.134, 0.255), 0.125, Models.fin(Color("#ca8454")), 8)
	# Lifted square slabs rest in a fan against the kerb stones.
	var slab := Models.fin(CONCRETE, Models.PAINT)
	for k in 3:
		var tilt := Basis(Vector3.RIGHT, 0.22 + k * 0.046) * Basis(Vector3.UP, -0.08)
		s.xform = Transform3D(tilt, Vector3(0.39 - k * 0.056, 0.157 + k * 0.132, -1.30 + k * 0.09))
		s.box(Vector3.ZERO, Vector3(0.69, 0.13, 0.62), slab)
	s.xform = Transform3D.IDENTITY
	for k in 2:
		b.prism(_at(Vector3(0.61, 0, -0.3 + k * 0.65)),
				[[0.0, 0.065, 0.30], [0.15, 0.053, 0.27], [0.15, 0, 0]], slab)



## A slumped heap, no taller than the men beside it, with a spade stuck in its shoulder.
static func heap(b: Body) -> void:
	var s := b.s
	var sand := Color("#e6cb94")
	s.xform = Transform3D(Basis(Vector3.RIGHT, Vector3(-0.15, 1, 0.05), Vector3.BACK), Vector3(0.12, 0, -2.36))
	WorksKit._heap(s, Vector3.ZERO, Vector2(0.72, 0.74), 1.35, 9, Models.fin(sand), Models.fin(sand.darkened(0.10)))
	s.xform = Transform3D.IDENTITY
	var handle := Models.fin(Color("#6e4530"))
	var iron := Models.fin(DARK)
	var blade := Vector3(0.40, 0.50, -2.40)
	var grip := Vector3(0.30, 1.66, -2.34)
	var xf := Body.along(blade, grip)
	b.prism(xf, [[0.0, 0.083, 0.027], [0.125, 0.135, 0.046], [0.33, 0.112, 0.035],
			[0.34, 0, 0]], iron)
	b.tube(xf * Vector3(0, 0.29, 0), grip, 0.033, handle, 6)
	b.tube(grip, grip + Vector3(-0.105, 0.115, 0), 0.027, iron)
	b.tube(grip, grip + Vector3(0.065, 0.115, 0), 0.027, iron)
	b.block(Transform3D.IDENTITY, grip + Vector3(-0.02, 0.13, 0), Vector3(0.216, 0.05, 0.052), handle)


## Zinc mesh on broad concrete feet. Flat strips read as one welded panel without casting fine shadows.
static func fence(b: Body) -> void:
	var s := b.s
	var frame := Models.fin(STEEL)
	var wire := frame
	var x := 0.69
	for z: float in [-0.40, 1.55]:
		b.prism(_at(Vector3(x, 0, z)), [[0.0, 0.15, 0.17],
				[0.16, 0.105, 0.125], [0.16, 0, 0]], Models.fin(CONCRETE, Models.PAINT))
		s.box(Vector3(x, 0.82, z), Vector3(0.068, 1.36, 0.068), frame)
	for side: float in [-1.0, 1.0]:
		var out := Vector3(side, 0, 0)
		for y: float in [0.24, 1.44]:
			var face := x + side * 0.029
			s.quad(Vector3(face, y - 0.033, -0.40), Vector3(face, y - 0.033, 1.55),
					Vector3(face, y + 0.033, 1.55), Vector3(face, y + 0.033, -0.40), frame, out)
		for k in 7:
			var z := -0.155 + k * 0.243
			s.quad(Vector3(x, 0.24, z - 0.023), Vector3(x, 1.44, z - 0.023), Vector3(x, 1.44, z + 0.023),
					Vector3(x, 0.24, z + 0.023), wire, out)
		for k in 3:
			var y := 0.52 + k * 0.30
			s.quad(Vector3(x, y - 0.023, -0.40), Vector3(x, y - 0.023, 1.55), Vector3(x, y + 0.023, 1.55),
					Vector3(x, y + 0.023, -0.40), wire, out)


## Red-edged A-14, turned towards the kerb; one broad chevron on a separate board.
static func signs(b: Body, red: Color) -> void:
	var s := b.s
	var post := Models.fin(STEEL)
	var ink := Models.fin(DARK)
	var anchor := Vector3(-0.76, 0, -2.67)
	s.box(anchor + Vector3.UP * 0.94, Vector3(0.07, 1.88, 0.07), post)
	s.xform = Transform3D(Basis(Vector3.UP, -PI * 0.5 + 0.26), anchor + Vector3.UP * 1.78)
	var rim := PackedVector2Array([Vector2(-0.38, 0.72), Vector2(0.38, 0.72), Vector2(0, 1.47)])
	# The helper leaves a grounded edge open, so the outline is kept above zero before the sweep.
	s.xform.origin.y -= 0.99
	WorksKit._sweep(s, rim, 0.015, 0.069, Models.fin(red))
	var field := Models.fin(Color("#ffd047"))
	s.tri(Vector3(-0.283, 0.785, 0.071), Vector3(0.283, 0.785, 0.071), Vector3(0, 1.32, 0.071), field, Vector3.BACK)
	_mark(s, Vector2(-0.075, 1.102), Vector2(-0.071, 1.177), 0.085, ink)
	_mark(s, Vector2(-0.15, 0.93), Vector2(-0.065, 1.055), 0.083, ink)
	_mark(s, Vector2(-0.172, 0.819), Vector2(-0.15, 0.93), 0.059, ink)
	_mark(s, Vector2(-0.063, 0.819), Vector2(-0.15, 0.93), 0.049, ink)
	_mark(s, Vector2(-0.042, 1.025), Vector2(0.037, 0.969), 0.045, ink)
	_mark(s, Vector2(0.005, 1.033), Vector2(0.122, 0.845), 0.041, ink)
	s.tri(Vector3(0.052, 0.803, 0.074), Vector3(0.156, 0.873, 0.074), Vector3(0.234, 0.803, 0.074), ink, Vector3.BACK)
	s.xform = Transform3D.IDENTITY
	var chevron := Vector3(0.02, 1.42, -2.91)
	s.box(chevron - Vector3.UP * 0.62, Vector3(0.071, 1.6, 0.071), post)

	s.box(chevron, Vector3(0.77, 0.77, 0.088), Models.fin(Color.WHITE, Models.PAINT))
	for side: float in [-1.0, 1.0]:
		for rise: float in [-1.0, 1.0]:
			var z := side * 0.047
			s.quad(chevron + Vector3(-0.30, rise * 0.305, z), chevron + Vector3(-0.045, rise * 0.305, z),
					chevron + Vector3(0.30, 0, z), chevron + Vector3(0.055, 0, z),
					Models.fin(red), Vector3(0, 0, side))


## A stroke on a sign face. The paint uses the same surface as the sign batch.
static func _mark(s: Models.Shape, a: Vector2, b: Vector2, width: float, f: Array) -> void:
	var d := (b - a).normalized().orthogonal() * width * 0.5
	var p := func(q: Vector2) -> Vector3: return Vector3(q.x, q.y, 0.074)
	s.quad(p.call(a - d), p.call(b - d), p.call(b + d), p.call(a + d), f, Vector3.BACK)


## A slim delineator, on a broad rubber base and with diagonal faces readable from the car.
static func delineator(b: Body, z: float, lamp: bool, red: Color) -> void:
	var p := Vector3(-0.76, 0, z)
	b.prism(_at(p), [[0.0, 0.17, 0.235], [0.13, 0.13, 0.19], [0.13, 0, 0]], Models.fin(DARK))
	b.s.box(p + Vector3.UP * 0.575, Vector3(0.102, 0.89, 0.329), Models.fin(Color.WHITE, Models.PAINT))
	for side: float in [-1.0, 1.0]:
		for y: float in [0.24, 0.49, 0.74]:
			var x := side * 0.053
			var c := p + Vector3(x, y, 0)
			b.s.quad(c + Vector3(0, 0, -0.13), c + Vector3(0, 0.15, 0.13), c + Vector3(0, 0.275, 0.13),
					c + Vector3(0, 0.125, -0.13), Models.fin(red), Vector3(side, 0, 0))
	if lamp:
		_beacon(b, p + Vector3.UP * 1.02, 0.12, 0.20, Models.fin(DARK))


static func _beacon(b: Body, at: Vector3, r: float, tall: float, base: Array, phase := 0.0) -> void:
	var xf := _at(at)
	b.turned(xf, [[0.0, r, r], [0.042, r, r]], 6, base)
	b.turned(xf, [[0.042, r, r], [tall, r * 0.74, r * 0.74], [tall, 0, 0]], 6, Models.fin(AMBER, Models.BLINK, phase))


## The hollow moulded shell pinches at its waist. Two wide feet set the loose box's ground contact.
static func water_barrier(size: Vector3) -> ArrayMesh:
	var b := Body.new()
	var plastic := Models.fin(Color.WHITE, Models.PAINT)
	var cap := Models.fin(Color("#cecbc3"), Models.PAINT)
	var xf := _at(Vector3.DOWN * 0.5)
	b.prism(xf, [[0.09 / size.y, 0, 0], [0.09 / size.y, 0.45, 0.48], [0.23 / size.y, 0.44, 0.49],
			[0.43 / size.y, 0.275, 0.47], [0.70 / size.y, 0.375, 0.48],
			[0.85 / size.y, 0.25, 0.423], [0.85 / size.y, 0, 0]], plastic, 0.20)
	for side: float in [-1.0, 1.0]:
		b.prism(_at(Vector3(0, -0.5, side * 0.37)), [[0.0, 0, 0], [0.0, 0.50, 0.13],
				[0.18 / size.y, 0.395, 0.108], [0.18 / size.y, 0, 0]], plastic)
	b.turned(_at(Vector3(0, 0.85 / size.y - 0.5, -0.32)),
			[[0.0, 0.19, 0.076], [0.05 / size.y, 0.175, 0.07], [0.05 / size.y, 0, 0]], 8, cap)
	return b.s.mesh()


## The old round blank keeps its proportions for the helmets, earth and stacked foil wrap.
static func round_blank(b: Body) -> void:
	var paint := Models.fin(Color.WHITE, Models.PAINT, STANDARD)
	for size: Vector2 in [Vector2(0.49, 0.17), Vector2(0.39, 0.31)]:
		b.turned(Transform3D.IDENTITY, [[-size.y * 0.5, 0, 0], [-size.y * 0.5, size.x, size.x],
				[size.y * 0.5, size.x, size.x], [size.y * 0.5, 0, 0]], 8, paint)


## A flush surround, then a bevel into the shaft. Its dark floor masks the uncut pavement.
static func manhole_ring(b: Body) -> void:
	var surround := Models.fin(Color.WHITE, Models.PAINT, ALTERNATE)
	var rim := Models.fin(CAST_IRON, Models.FIXED, ALTERNATE)
	var well := Models.fin(WELL, Models.FIXED, ALTERNATE)
	var xf := Transform3D.IDENTITY
	b.turned(xf, [[0.012, 0.606, 0.606], [0.106, 0.526, 0.526]], 12, surround)
	b.turned(xf, [[0.106, 0.526, 0.526], [0.106, 0.476, 0.476]], 12, rim)
	b.turned(xf, [[0.106, 0.476, 0.476], [0.024, 0.423, 0.423], [0.024, 0, 0]], 12, well)


## The twelve-sided lid has a thick cast edge and raised tread in three simple rows.
static func manhole_lid(b: Body) -> void:
	var iron := Models.fin(Color.WHITE, Models.PAINT, ALTERNATE)
	var tread := Models.fin(STEEL, Models.FIXED, ALTERNATE)
	var xf := Transform3D.IDENTITY
	b.turned(xf, [[-0.048, 0, 0], [-0.048, 0.516, 0.516], [0.041, 0.49, 0.49], [0.041, 0, 0]], 12, iron)
	for z: float in [-0.196, 0, 0.196]:
		var half := 0.306 if z == 0.0 else 0.213
		WorksKit._sweep(b.s, PackedVector2Array([Vector2(-half, 0.037), Vector2(half, 0.037),
				Vector2(half - 0.027, 0.081), Vector2(-half + 0.027, 0.081)]), z - 0.036, z + 0.036, tread)


## The rim rolls into the basin. A contrasting foot under each corner gives the enamel its outline.
static func bath(b: Body) -> void:
	var mark := STANDARD
	var enamel := Models.fin(Color.WHITE, Models.PAINT, mark)
	var inside := Models.fin(Color("#cadbd6"), Models.FIXED, mark)
	var claws := Models.fin(DARK, Models.FIXED, mark)
	var xf := Transform3D.IDENTITY
	b.turned(xf, [[-0.054, 0, 0], [-0.054, 0.25, 0.52], [0.223, 0.356, 0.639],
			[0.267, 0.391, 0.683], [0.29, 0.326, 0.615]], 10, enamel)
	b.turned(xf, [[0.29, 0.326, 0.615], [0.022, 0.226, 0.445], [0.022, 0, 0]], 10, inside)
	for side: float in [-1.0, 1.0]:
		for z: float in [-0.446, 0.446]:
			b.prism(_at(Vector3(side * 0.217, 0, z)), [[-0.116, 0, 0], [-0.116, 0.078, 0.082],
					[0.014, 0.047, 0.052, -signf(z) * 0.026]], claws)


## A heavy rubber sole, a bulging toe and a tapered shaft with a rolled, hollow opening.
static func boot(b: Body) -> void:
	var paint := Models.fin(Color.WHITE, Models.PAINT, STANDARD)
	var sole := Models.fin(DARK, Models.FIXED, STANDARD)
	var xf := _at(Vector3(0, 0, -0.125))
	b.prism(xf, [[-0.24, 0, 0], [-0.24, 0.233, 0.446],
			[-0.119, 0.243, 0.464], [-0.119, 0, 0]], sole, 0.25)
	b.turned(Transform3D.IDENTITY, [[-0.155, 0.235, 0.463, -0.131], [-0.034, 0.239, 0.454, -0.127],
			[0.136, 0.174, 0.246, 0.083], [0.428, 0.201, 0.183, 0.173],
			[0.496, 0.231, 0.19, 0.194], [0.496, 0.176, 0.138, 0.189]], 8, paint)
	b.turned(Transform3D.IDENTITY, [[0.496, 0.176, 0.138, 0.189], [0.29, 0, 0, 0.155]], 8, sole)


## A grooved tram rail with a polished running head, flangeway, tapered web and wide foot.
static func tram_rail(b: Body) -> void:
	var s := b.s
	var mark := ALTERNATE
	var rust := Models.fin(Color.WHITE, Models.PAINT, mark)
	var steel := Models.fin(STEEL, Models.FIXED, mark)
	var profile := PackedVector2Array([Vector2(-0.145, -0.14), Vector2(0.145, -0.14), Vector2(0.145, -0.10),
			Vector2(0.046, -0.062), Vector2(0.036, 0.029), Vector2(0.103, 0.055), Vector2(0.103, 0.119),
			Vector2(0.056, 0.119), Vector2(0.048, 0.070), Vector2(0.004, 0.070), Vector2(-0.006, 0.14),
			Vector2(-0.103, 0.14), Vector2(-0.117, 0.115), Vector2(-0.117, 0.061), Vector2(-0.048, 0.036),
			Vector2(-0.046, -0.060), Vector2(-0.145, -0.10)])
	var at := func(q: Vector2, z: float) -> Vector3: return Vector3(q.x, q.y, z)
	for k in profile.size():
		var a := profile[k]
		var c := profile[(k + 1) % profile.size()]
		s.quad(at.call(a, -0.77), at.call(c, -0.77), at.call(c, 0.77), at.call(a, 0.77),
				steel if k in [6, 10, 11] else rust, Vector3(c.y - a.y, a.x - c.x, 0))
	var cap := Geometry2D.triangulate_polygon(profile)
	for z: float in [-0.77, 0.77]:
		for k in range(0, cap.size(), 3):
			s.tri(at.call(profile[cap[k]], z), at.call(profile[cap[k + 1]], z), at.call(profile[cap[k + 2]], z),
					rust, Vector3(0, 0, signf(z)))


## A red and white works board with broad rubber feet, usable upright or on the loose leaning foot.
static func works_board(red: Color, white: Color) -> Models.Shape:
	var b := Body.new()
	var s := b.s
	var rubber := Models.fin(WELL, Models.FIXED, ALTERNATE)
	var steel := Models.fin(STEEL, Models.FIXED, ALTERNATE)
	for x: float in [-0.32, 0.32]:
		b.prism(_at(Vector3(x, 0, 0)), [[0.0, 0.113, 0.148], [0.129, 0.08, 0.106],
				[0.129, 0, 0]], rubber)
		s.box(Vector3(x, 0.382, 0), Vector3(0.088, 0.55, 0.09), steel)
	s.box(Vector3(0, 0.663, 0), Vector3(0.856, 0.33, 0.105), Models.fin(white))
	for side: float in [-1.0, 1.0]:
		for k in 3:
			var x := -0.414 + k * 0.22
			var z := side * 0.054
			s.quad(Vector3(x, 0.509, z), Vector3(x + 0.146, 0.509, z), Vector3(x + 0.364, 0.817, z),
					Vector3(x + 0.218, 0.817, z), Models.fin(red), Vector3(0, 0, side))
	_beacon(b, Vector3(0, 0.815, 0), 0.12, 0.20, rubber, 0.24)
	return s
