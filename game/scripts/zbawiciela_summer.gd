extends "res://scripts/place.gd"
## Plac Zbawiciela's summer terrace (F, 2026-12-17; ZDM's summer layout of June 2025): on the
## north-east side only, in front of Charlotte and Klub PLAN C (both at Plac Zbawiciela 4; F: only
## the cafés that are really there, the other corners stay empty), the ring's outer lane is fenced off with a chain of yellow barriers and given to the cafés (lane_graph.gd
## keeps the ring's traffic in the inner lane, ONE_LANE_RINGS). Behind the barriers: tables with
## people, umbrellas in the open only (never under the arcades), clipped hedges and bushes, four
## round trees, stone planters with white hydrangeas and parked bicycles.
## One mesh of its own (not the sector mesh) and its barrier colliders, both off in winter
## (ctx "season"). Everything follows the ring's lane-graph edges, so a re-bake moves it with them.

const Props := preload("res://scripts/props.gd")

const RING_NAME := "Plac Zbawiciela"
## Ring angles (degrees, east 0, north 90, counterclockwise) that get a terrace: the cafés' side.
const CAFES_FROM := 0.0
const CAFES_TO := 75.0
## The ice-cream shop round the corner (al. Wyzwolenia 15; its outdoor tables): the table sets on
## the pavement before its front.
const ICE_CREAM_TABLES := [Vector2(-346.0, 1578.6), Vector2(-342.0, 1578.8), Vector2(-338.0, 1579.0)]
## Offsets right of the ring's centreline (m, outward): the barrier chain, the two table rows.
const BARRIER_OFF := 0.4
const ROW_INNER := 1.65
const ROW_OUTER := 3.55
const GREEN_OFF := 5.55
## The paving's own row beyond the green edge; the arcade fronts stand some 19 m out, so nothing here reaches under them.
const ROW_PAVING := 7.9
## Clear of each junction node along an edge (m), and of the tram rails.
const MOUTH := 3.5
const RAIL_CLEAR := 2.4
const BLOCK := 1.7
const BLOCK_GAP := 0.14
const YELLOW := Color("#f2bd1d")
const METAL := Color("#2a2c30")
const TABLE_TOP := Color("#e4ddd0")
const CHAIRS := [Color("#3f7a55"), Color("#b83a34"), Color("#e9e6de"), Color("#8a5a34")]
const CANOPIES := [Color("#f1e9d6"), Color("#f7f4ec"), Color("#d9763a"), Color("#f1e9d6")]
const SHIRTS := ["#c83834", "#2e62a8", "#e8c03c", "#ece8df", "#3a7a48", "#7852a8", "#df7832", "#2b2c32", "#d88ca4", "#489db2"]
const TROUSERS := ["#2a303c", "#3a3d45", "#685848", "#22252b", "#465264"]
const HEDGE := Color("#3f6b33")
const LEAF := Color("#4f8a3a")
const STONE := Color("#b9b3a6")
const BLOOM := Color("#f4f2ea")

var _graph_points: Array = []  # [at: Vector2, along: Vector2, out: Vector2, s: float] per edge
var _rails: Array[PackedVector2Array] = []
var _root: Node3D
var _body: StaticBody3D
var _wait := 0.0


func build() -> void:
	var data: Dictionary = ctx.get("data", {})
	var edges: Array = (data.get("graph", {}) as Dictionary).get("edges", [])
	for t: Dictionary in data.get("trams", []):
		var p: Array = t["p"]
		var line := PackedVector2Array()
		for k in range(0, p.size() - 1, 2):
			line.append(Vector2(p[k], p[k + 1]))
		_rails.append(line)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_body = StaticBody3D.new()
	var runs := 0
	for e: Dictionary in edges:
		if String(e.get("name", "")) != RING_NAME:
			continue
		var p: Array = e["p"]
		var line := PackedVector2Array()
		var mid := Vector2.ZERO
		for k in range(0, p.size() - 1, 2):
			line.append(Vector2(p[k], p[k + 1]))
		var length := 0.0
		for k in line.size() - 1:
			length += line[k].distance_to(line[k + 1])
		if length < 2.0 * MOUTH + BLOCK * 3.0:
			continue
		mid = _at(line, length * 0.5)
		var angle := rad_to_deg(atan2(1566.0 - mid.y, mid.x + 411.0))
		if angle < CAFES_FROM or angle > CAFES_TO:
			continue
		_run(st, line, length, runs)
		runs += 1
	for i in ICE_CREAM_TABLES.size():
		var at: Vector2 = ICE_CREAM_TABLES[i]
		var xf := Transform3D(Basis.IDENTITY, Vector3(at.x, map.ground_height(at.x, at.y), at.y))
		_table(st, xf, i + 1)
		_umbrella(st, xf, CANOPIES[(i + 1) % CANOPIES.size()], 0.09 * (i % 3))
		count += 1
	if runs == 0:
		_body.free()
		_body = null
		return
	_root = Node3D.new()
	_root.name = "Terrace"
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _Models.material()
	part(mi)
	# `part` counts and adds the mesh; it moves under the season's switch with the colliders.
	remove_child(mi)
	_root.add_child(mi)
	_root.add_child(_body)
	add_child(_root)
	_season()


func _process(dt: float) -> void:
	_wait -= dt
	if _wait <= 0.0:
		_wait = 0.5
		_season()


## Shown and solid in summer only.
func _season() -> void:
	if _root == null:
		return
	var season: Callable = ctx.get("season", Callable())
	var on: bool = not season.is_valid() or int(season.call()) == 0
	_root.visible = on
	_body.collision_layer = 1 if on else 0


## The point `s` metres along the polyline.
func _at(line: PackedVector2Array, s: float) -> Vector2:
	for k in line.size() - 1:
		var seg := line[k].distance_to(line[k + 1])
		if s <= seg or k == line.size() - 2:
			return line[k].lerp(line[k + 1], s / maxf(seg, 0.001))
		s -= seg
	return line[0]


## A frame on the ground `off` m outward from the line at `s`: +x along the road, +z outward.
func _frame(line: PackedVector2Array, s: float, off: float, yaw := 0.0) -> Transform3D:
	var along := (_at(line, s + 1.0) - _at(line, maxf(s - 1.0, 0.0))).normalized()
	var out := Vector2(-along.y, along.x)  # right of travel: away from the ring's middle
	var p := _at(line, s) + out * off
	var base := Basis(Vector3(along.x, 0.0, along.y), Vector3.UP, Vector3(out.x, 0.0, out.y))
	return Transform3D(base * Basis(Vector3.UP, yaw), Vector3(p.x, map.ground_height(p.x, p.y), p.y))


## Whether the spot is clear of the tram rails.
func _clear(xf: Transform3D) -> bool:
	var p := Vector2(xf.origin.x, xf.origin.z)
	for line: PackedVector2Array in _rails:
		for k in line.size() - 1:
			if Geometry2D.get_closest_point_to_segment(p, line[k], line[k + 1]).distance_to(p) < RAIL_CLEAR:
				return false
	return true


## One side of the square between two street mouths.
func _run(st: SurfaceTool, line: PackedVector2Array, length: float, run: int) -> void:
	var from := MOUTH
	var to := length - MOUTH
	var n := int((to - from) / (BLOCK + BLOCK_GAP))
	var chain: Array[Transform3D] = []
	for i in n + 1:
		var xf := _frame(line, from + (float(i) + 0.5) * (BLOCK + BLOCK_GAP), BARRIER_OFF)
		if i < n and _clear(xf):
			chain.append(xf)
			continue
		# A single block between two rail gaps would stand alone on the crossing.
		if chain.size() > 1:
			for block: Transform3D in chain:
				_barrier(st, block)
		chain.clear()
	# Table sets in two staggered rows, an umbrella over most of them.
	var k := run * 3
	var s := from + 1.6
	while s < to - 1.2:
		for row in 2:
			var off := ROW_INNER if row == 0 else ROW_OUTER
			var xf := _frame(line, s + row * 1.5, off)
			k += 1
			if s + row * 1.5 > to - 1.0 or not _clear(xf):
				continue
			_table(st, xf, k)
			if k % 4 != 0:
				_umbrella(st, xf, CANOPIES[(k / 2) % CANOPIES.size()], 0.09 * (k % 3))
			count += 1
		s += 3.2
	# The green edge behind the tables: hedges, round bushes, planters, bicycles and people.
	s = from + 1.2
	var g := run
	while s < to - 1.0:
		var xf := _frame(line, s, GREEN_OFF)
		if _clear(xf):
			match g % 5:
				0:
					_hedge(st, xf)
				1:
					_planter(st, xf)
				2:
					_bicycle(st, xf)
					_bicycle(st, _frame(line, s + 0.8, GREEN_OFF))
				3:
					_bush(st, xf)
				4:
					for j in 3:
						var turn := TAU * float(j) / 3.0
						var at := Transform3D(xf.basis * Basis(Vector3.UP, turn + PI), xf * Vector3(sin(turn) * 0.55, 0.0, cos(turn) * 0.55))
						_person(st, at, g + j, 1.0)
		g += 1
		s += 2.6
	s = from + 2.4
	var m := run * 5
	while s < to - 2.0:
		var xf := _frame(line, s, ROW_PAVING)
		if _clear(xf):
			m += 1
			_table(st, xf, m)
			if m % 3 != 0:
				_umbrella(st, xf, CANOPIES[m % CANOPIES.size()], 0.09 * (m % 3))
			count += 1
		s += 4.4
	# One round-crowned tree a run.
	var tree := _frame(line, length * 0.5 + 1.3, GREEN_OFF + 0.9)
	if _clear(tree):
		_tree(st, tree)


func _box(st: SurfaceTool, xf: Transform3D, c: Vector3, size: Vector3, colour: Color) -> void:
	Props._xbox(st, xf, c, size, colour)


## A yellow road barrier block: a wide foot, a narrower wall, black stencil on both faces.
func _barrier(st: SurfaceTool, xf: Transform3D) -> void:
	_box(st, xf, Vector3(0.0, 0.17, 0.0), Vector3(BLOCK, 0.34, 0.56), YELLOW)
	_box(st, xf, Vector3(0.0, 0.62, 0.0), Vector3(BLOCK - 0.04, 0.64, 0.28), YELLOW)
	for z: float in [-0.145, 0.145]:
		_box(st, xf, Vector3(0.0, 0.66, z), Vector3(0.5, 0.16, 0.05), METAL)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(BLOCK, 0.94, 0.4)
	shape.shape = box
	shape.transform = xf * Transform3D(Basis.IDENTITY, Vector3(0.0, 0.47, 0.0))
	_body.add_child(shape)


## A round café table and two or three chairs, most of them taken.
func _table(st: SurfaceTool, xf: Transform3D, k: int) -> void:
	_box(st, xf, Vector3(0.0, 0.37, 0.0), Vector3(0.08, 0.72, 0.08), METAL)
	for turn: float in [0.0, PI / 4.0]:
		_box(st, Transform3D(xf.basis * Basis(Vector3.UP, turn), xf.origin), Vector3(0.0, 0.75 + turn * 0.04, 0.0), Vector3(0.62, 0.04, 0.62), TABLE_TOP)
	var chair: Color = CHAIRS[(k / 3) % CHAIRS.size()]
	var seats := 2 + k % 2
	for i in seats:
		var turn := TAU * float(i) / float(seats) + PI * 0.5
		var b := xf.basis * Basis(Vector3.UP, turn)
		var c := Transform3D(b, xf * (Basis(Vector3.UP, turn) * Vector3(0.0, 0.0, 0.66)))
		for sx: float in [-0.19, 0.19]:
			for sz: float in [-0.18, 0.17]:
				_box(st, c, Vector3(sx, 0.23, sz), Vector3(0.05, 0.46, 0.05), METAL)
		_box(st, c, Vector3(0.0, 0.46, 0.0), Vector3(0.44, 0.06, 0.42), chair)
		_box(st, c, Vector3(0.0, 0.69, 0.235), Vector3(0.44, 0.46, 0.05), chair)
		if (k + i) % 4 != 3:
			_person(st, Transform3D(b, c * Vector3(0.0, 0.06, -0.05)), k + i * 3, 0.66)


func _person(st: SurfaceTool, xf: Transform3D, k: int, tall: float) -> void:
	var mesh := Props.person(Color(SHIRTS[k % SHIRTS.size()]), Color(TROUSERS[k % TROUSERS.size()]))
	st.append_from(mesh, 0, Transform3D(xf.basis * Basis.from_scale(Vector3(1.05, 1.05 * tall, 1.05)), xf.origin))


## A square café umbrella with a low pointed canopy.
func _umbrella(st: SurfaceTool, xf: Transform3D, colour: Color, lift: float) -> void:
	# Neighbouring canopies overlap: each hangs at its own height, so no two share a plane.
	var top := xf * Vector3(0.0, 2.65 + lift, 0.0)
	_box(st, xf, Vector3(0.0, 1.7 + lift * 0.5, 0.0), Vector3(0.05, 1.9 + lift, 0.05), METAL)
	var y := 2.2 + lift
	var corners := [Vector3(-1.05, y, -1.05), Vector3(1.05, y, -1.05), Vector3(1.05, y, 1.05), Vector3(-1.05, y, 1.05)]
	for i in 2:  # the ribs the canopy hangs on
		Props.beam(st, xf * (corners[i] as Vector3), xf * (corners[i + 2] as Vector3), 0.03, 0.02 + 0.008 * i, METAL)
	for i in 4:
		var a: Vector3 = xf * corners[i]
		var b: Vector3 = xf * corners[(i + 1) % 4]
		var n := (b - a).cross(top - a).normalized()
		if n.y < 0.0:
			n = -n
		Props.tri(st, a, b, top, n, colour)
		var drop := Vector3.DOWN * 0.04
		Props.tri(st, b + drop, a + drop, top + drop, -n, colour.darkened(0.25))


## A clipped hedge: a low box with rounded shoulders.
func _hedge(st: SurfaceTool, xf: Transform3D) -> void:
	_box(st, xf, Vector3(0.0, 0.3, 0.0), Vector3(2.0, 0.6, 0.66), HEDGE)
	_box(st, xf, Vector3(0.0, 0.66, 0.0), Vector3(1.8, 0.14, 0.46), HEDGE.lightened(0.1))


## A clipped ball of box or privet.
func _bush(st: SurfaceTool, xf: Transform3D) -> void:
	var b := Transform3D(xf.basis * Basis(Vector3.UP, PI * 0.25), xf.origin)
	_box(st, xf, Vector3(0.0, 0.34, 0.0), Vector3(0.92, 0.68, 0.92), HEDGE)
	_box(st, b, Vector3(0.0, 0.56, 0.0), Vector3(0.82, 0.8, 0.82), HEDGE.lightened(0.07))


## A stone planter of white hydrangeas.
func _planter(st: SurfaceTool, xf: Transform3D) -> void:
	_box(st, xf, Vector3(0.0, 0.3, 0.0), Vector3(1.4, 0.6, 0.6), STONE)
	_box(st, xf, Vector3(0.0, 0.68, 0.0), Vector3(1.24, 0.18, 0.48), LEAF)
	for i in 4:
		_box(st, xf, Vector3(-0.45 + 0.3 * i, 0.86 + 0.05 * (i % 2), 0.08 * (i % 2 * 2 - 1)), Vector3(0.28, 0.24, 0.28), BLOOM)


## A small street tree with a round crown.
func _tree(st: SurfaceTool, xf: Transform3D) -> void:
	_box(st, xf, Vector3(0.0, 1.1, 0.0), Vector3(0.22, 2.2, 0.22), Color("#6a4c34"))
	for i in 3:
		var b := Transform3D(xf.basis * Basis(Vector3.UP, PI / 6.0 * i), xf.origin)
		_box(st, b, Vector3(0.0, 2.9 + 0.05 * i, 0.0), Vector3(2.3 - 0.08 * i, 1.3, 2.3 - 0.08 * i), LEAF.darkened(0.04 * i))
	_box(st, xf, Vector3(0.0, 3.75, 0.0), Vector3(1.5, 0.6, 1.5), LEAF.lightened(0.08))


## A parked bicycle, side on: two octagon wheels, a frame, saddle and bars.
func _bicycle(st: SurfaceTool, xf: Transform3D) -> void:
	var turned := Transform3D(xf.basis * Basis(Vector3.UP, PI * 0.5), xf.origin)
	for wx: float in [-0.5, 0.5]:
		var last := Vector3.ZERO
		for i in 9:
			var a := TAU * float(i) / 8.0
			var p := turned * Vector3(wx + cos(a) * 0.3, 0.32 + sin(a) * 0.3, 0.0)
			if i > 0:
				Props.beam(st, last, p, 0.04 + 0.006 * (i % 2), 0.04, METAL, turned.basis.z)
			last = p
	var paint: Color = CHAIRS[int(absf(xf.origin.x)) % CHAIRS.size()]
	var width := 0.056
	for seg: Array in [[Vector3(-0.5, 0.32, 0), Vector3(-0.15, 0.7, 0)], [Vector3(-0.15, 0.7, 0), Vector3(0.36, 0.7, 0)],
			[Vector3(0.36, 0.7, 0), Vector3(0.5, 0.32, 0)], [Vector3(-0.15, 0.7, 0), Vector3(0.05, 0.3, 0)],
			[Vector3(0.05, 0.3, 0), Vector3(0.36, 0.7, 0)], [Vector3(0.36, 0.7, 0), Vector3(0.34, 0.92, 0)]]:
		width += 0.006
		Props.beam(st, turned * (seg[0] as Vector3), turned * (seg[1] as Vector3), width, 0.05, paint, turned.basis.z)
	_box(st, turned, Vector3(-0.17, 0.74, 0.0), Vector3(0.22, 0.06, 0.1), METAL)
	_box(st, turned, Vector3(0.34, 0.94, 0.0), Vector3(0.06, 0.05, 0.42), METAL)
