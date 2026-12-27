extends "res://scripts/place.gd"
## The life of Rynek Starego Miasta (2026-12-23, the reel frame of the square; docs/areas/rynek.md),
## on the paving the site `rynek` lays and round the Christmas rink of `rynek_swieta`:
##  1. as long as the market stands: a crowd in winter coats watching the skaters, a queue at the skate
##     hire, shoppers at the stalls and round high tables, families under the tree, groups and couples
##     on the setts, a horse cab waiting in the west corner and a barrel organ in the north one;
##  2. strollers who walk: along the house fronts and round the inside of the market. One MultiMesh, up
##     only while the view is within ACTIVE_R of the fountain, and not built with --life=0.
## All of it but the benches goes with the market (Place.pour_xmas, map_builder.gd `show_xmas`): people in
## winter coats round a rink that isn't there would make no summer. The 58 café parasols that stood open
## beside the ice are gone; the summer cafés (eight white octagons on the Barss side, white tents on the
## Kołłątaj side) are still to be built (Place.pour_summer).
## Everything that stands still is poured, so it adds no draw call. Only the horse cab is solid.
##
## Frame: the market's (landmarks/old_town_xmas.gd XM_YAW), `u` along the square from the Dekert side (-)
## to the Zakrzewski side (+), `v` across it from the Barss side (-) to the Kołłątaj side (+), the fountain at 0.

const Props := preload("res://scripts/props.gd")
const Models := preload("res://scripts/models.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")

const FOUNTAIN := Vector2(-806.5, -1745.5)
const YAW := 0.853
## The paving's outline (old_town.gd RYNEK_QUAD): its highest ground carries the whole floor.
const QUAD := [Vector2(-854.2, -1756.1), Vector2(-811.2, -1796.6), Vector2(-758.2, -1735.9), Vector2(-799.7, -1695.4)]
const FLOOR_OVER := 0.05
const ACTIVE_R := 190.0

const COATS: Array[Color] = [Color("#b8323a"), Color("#27324a"), Color("#e9e2d2"), Color("#3f6b52"), Color("#cf9a38"),
		Color("#33353b"), Color("#8c4f3a"), Color("#7a92ad"), Color("#6b4a72"), Color("#c9a98a"), Color("#4a5a3c"), Color("#d8798c")]
const HATS: Array[Color] = [Color("#c8323a"), Color("#f1ece0"), Color("#2b3550"), Color("#d9a531"), Color("#5a5d66"), Color("#4f8a6d")]
const TROUSERS: Array[Color] = [Color("#2b3a55"), Color("#2e2f34"), Color("#5b4a3c"), Color("#4b5563")]
const OAK := Color("#6b4a30")
const IRON := Color("#26292c")

## The queue at the skate hire, from its window out through the gap in the stalls [u, v].
const QUEUE := [[-15.75, 4.4], [-15.75, 3.3], [-15.9, 2.2], [-16.3, 1.2], [-16.9, 0.3], [-17.6, -0.4], [-18.5, -0.9],
		[-19.4, -1.2], [-20.4, -1.3], [-21.4, -1.2], [-22.4, -1.0], [-23.4, -0.7]]
## High tables by the stalls [distance from the fountain, degrees]: mulled wine, two or three people each.
const TABLES := [[18.3, 28.0], [18.4, 62.0], [18.2, 118.0], [18.3, 152.0], [18.3, 208.0], [18.4, 242.0], [18.2, 298.0], [18.3, 332.0]]
## Groups on the open setts: [u, v, people].
const GROUPS := [[-32.0, -8.5, 4], [-33.5, 3.5, 3], [-40.5, -4.0, 2], [-40.0, 13.0, 3], [-34.5, 8.6, 3], [-27.0, -21.5, 4],
		[-35.5, -21.0, 3], [-33.0, -26.5, 4], [-20.0, -30.5, 3], [-8.5, -29.0, 2], [3.5, -31.5, 4], [11.0, -29.5, 2],
		[21.0, -30.0, 3], [30.0, -22.0, 4], [31.5, -5.5, 3], [40.5, -14.0, 2], [33.0, 13.0, 3], [38.5, 3.0, 2],
		[24.0, 27.0, 3], [9.0, 31.0, 2], [-3.0, 29.5, 4], [-19.0, 30.0, 3], [-27.5, 25.0, 2], [35.5, 25.0, 3],
		[-41.5, 21.0, 4], [-36.0, 27.5, 3], [-43.5, 5.5, 2], [28.0, 33.0, 3], [33.5, 29.5, 4], [41.0, 18.0, 3], [44.0, 30.5, 3], [48.0, 36.5, 2],
		[41.5, -24.0, 3], [36.0, -30.5, 2], [17.0, 33.5, 2], [-13.0, -33.0, 3], [27.5, -33.5, 3], [42.0, -6.0, 4]]
## Benches along the houses [u, v, turn from the frame's u].
const BENCHES := [[-30.0, -1.8, PI * 0.5], [-29.0, 24.0, 0.0], [30.5, 1.0, PI * 0.5], [-6.0, -27.6, 0.0], [6.0, 27.6, 0.0], [-9.5, 27.6, 0.0]]
const CAB := Vector2(-30.5, 12.5)
const CAB_TURN := -0.5
const ORGAN := Vector2(-22.5, -26.0)

## Walks, there and back: ["line", u0, v0, u1, v1, m/s] or ["arc", radius, degrees from, to, m/s].
const WALKS := [
	["line", -38.0, -33.2, 38.0, -33.4, 1.2], ["line", -36.0, -33.9, 30.0, -34.1, 1.0], ["line", 34.0, -32.5, -26.0, -32.5, 1.3],
	["line", 20.0, -34.3, -30.0, -34.0, 0.9], ["line", -20.0, -31.7, 39.0, -32.0, 1.1],
	["line", -43.6, -30.0, -43.8, 28.0, 1.1], ["line", -42.8, 26.0, -42.6, -27.0, 1.3], ["line", -44.3, -12.0, -44.2, 30.0, 0.9],
	["line", -38.7, -29.0, -38.4, 24.0, 1.0], ["line", -38.9, 26.0, -31.0, -29.5, 1.2],
	["line", 42.7, -30.0, 42.7, 26.0, 1.2], ["line", 43.6, 24.0, 43.6, -26.0, 1.0], ["line", 38.6, -28.0, 38.8, 27.0, 1.1],
	["line", -37.0, 33.0, 36.0, 32.6, 1.2], ["line", 32.0, 33.6, -34.0, 33.8, 1.0], ["line", -30.0, 32.2, 38.0, 31.8, 1.3],
	["line", -47.0, -34.0, -29.0, -16.5, 1.2], ["line", -30.0, 0.6, -44.0, 0.2, 1.0], ["line", 28.5, 0.8, 44.0, 1.4, 1.1],
	["line", 27.0, 21.0, 46.0, 34.0, 1.2], ["line", -27.0, 22.5, -41.0, 31.0, 1.1],
	["arc", 16.9, 18.0, 158.0, 0.9], ["arc", 17.4, 154.0, 24.0, 1.1], ["arc", 16.7, 200.0, 338.0, 1.0], ["arc", 17.3, 334.0, 204.0, 0.8],
	["arc", 27.6, 24.0, 66.0, 1.1], ["arc", 27.8, 160.0, 116.0, 1.0], ["arc", 27.6, 204.0, 246.0, 1.1], ["arc", 27.7, 338.0, 294.0, 0.9],
	["arc", 16.4, 30.0, 150.0, 1.2],
]

var _a := Vector2.from_angle(YAW)
var _b := Vector2(-sin(YAW), cos(YAW))
var _floor := 0.0
var _rng := RandomNumberGenerator.new()
var _walkers: MultiMeshInstance3D
var _t := 0.0


func build() -> void:
	_rng.seed = 1701
	_floor = -INF
	for q: Vector2 in QUAD:
		_floor = maxf(_floor, float(map.terrain_height(q.x, q.y)))
	_floor += FLOOR_OVER
	var st := _tool()
	_market_crowd(st)
	_square_crowd(st)
	_cab(st)
	_organ(st)
	pour_xmas(st, true, "RynekLife", FOUNTAIN)
	var benches := _tool()
	for b: Array in BENCHES:
		Props.add_long_bench(benches, _at(b[0], b[1], float(b[2])), 2.2)
	pour(benches, true, "RynekBenches", FOUNTAIN)
	if bool(ctx.get("life", true)):  # --life=0, as for the skaters (city_life.gd): the crowd's cost in one build
		_build_walkers()
	set_process(_walkers != null)


func _tool() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


func _xz(u: float, v: float) -> Vector2:
	return FOUNTAIN + _a * u + _b * v


## A spot of the frame on the floor; `turn` counts from facing +u (a prop's own -z looks that way).
func _at(u: float, v: float, turn := 0.0, up := 0.0) -> Transform3D:
	var p := _xz(u, v)
	var d := Vector2.from_angle(YAW + turn)
	return Transform3D(Basis(Vector3.UP, atan2(-d.x, -d.y)), Vector3(p.x, _floor + up, p.y))


# --- the crowd ------------------------------------------------------------------------------------

## One person in a winter coat and a hat, children two thirds of the size.
func _person(st: SurfaceTool, u: float, v: float, turn: float, child := false) -> void:
	var xf := _at(u, v, turn)
	xf.basis = xf.basis.scaled(Vector3.ONE * (0.68 if child else _rng.randf_range(0.94, 1.04)))
	Props.add_person(st, xf, COATS[_rng.randi() % COATS.size()], TROUSERS[_rng.randi() % TROUSERS.size()])
	if _rng.randf() < 0.75:
		var hat: Color = HATS[_rng.randi() % HATS.size()]
		Props.obox(st, xf * Vector3(0.0, 1.8, 0.02), xf.basis, Vector3(0.35, 0.17, 0.37), hat)
	count += 1


## The angle (from +u) at which someone at (u, v) looks at (tu, tv).
func _look(u: float, v: float, tu: float, tv: float) -> float:
	return Vector2(tu - u, tv - v).angle()


func _market_crowd(st: SurfaceTool) -> void:
	# At the boards, elbows on the rail, some with a child; the way in (180 degrees) stays free.
	for k in 26:
		var a := deg_to_rad(14.0 + 13.0 * k + _rng.randf_range(-4.0, 4.0))
		if absf(angle_difference(a, PI)) < 0.32:
			continue
		var r := 15.75
		_person(st, cos(a) * r, sin(a) * r, a + PI)
		if k % 3 == 0:
			_person(st, cos(a + 0.045) * r, sin(a + 0.045) * r, a + PI, k % 2 == 0)
	for i in QUEUE.size():
		var q: Array = QUEUE[i]
		var to: Array = QUEUE[i - 1] if i > 0 else [-17.2, 4.4]
		_person(st, q[0], q[1], _look(q[0], q[1], to[0], to[1]), i % 5 == 3)
	# Shoppers before the counters: eight groups of three stalls between the gaps.
	for grp in 8:
		var mid := TAU * (float(grp) + 0.5) / 8.0
		for k in 5:
			if _rng.randf() < 0.2:
				continue
			var a := mid + (k - 2) * 0.085 + _rng.randf_range(-0.02, 0.02)
			var r := 19.95 - 0.5 * float(k % 2)
			_person(st, cos(a) * r, sin(a) * r, a + _rng.randf_range(-0.4, 0.4), k == 3 and grp % 2 == 0)
	for t: Array in TABLES:
		var a := deg_to_rad(float(t[1]))
		_high_table(st, cos(a) * float(t[0]), sin(a) * float(t[0]))


func _high_table(st: SurfaceTool, u: float, v: float) -> void:
	var xf := _at(u, v)
	Props.obox(st, xf * Vector3(0, 0.03, 0), xf.basis, Vector3(0.5, 0.06, 0.5), IRON)
	Props.obox(st, xf * Vector3(0, 0.54, 0), xf.basis, Vector3(0.08, 0.96, 0.08), IRON)
	Props.obox(st, xf * Vector3(0, 1.05, 0), xf.basis, Vector3(0.72, 0.06, 0.72), OAK)
	var n := 2 + _rng.randi() % 2
	var turn := _rng.randf() * TAU
	for k in n:
		var a := turn + TAU * k / n
		var d := Vector2.from_angle(a)
		Props.obox(st, xf * Vector3(d.x * 0.22, 1.14, d.y * 0.22), xf.basis, Vector3(0.09, 0.12, 0.09), Color("#c8323a"))
		_person(st, u + d.x * 0.75, v + d.y * 0.75, a + PI)


func _square_crowd(st: SurfaceTool) -> void:
	for g: Array in GROUPS:
		var n: int = g[2]
		var turn := _rng.randf() * TAU
		for k in n:
			var a := turn + TAU * k / n + _rng.randf_range(-0.3, 0.3)
			var d := Vector2.from_angle(a) * (0.55 + 0.13 * n)
			_person(st, float(g[0]) + d.x, float(g[1]) + d.y, a + PI, k == 2)
	# Looking up at the tree, phones out.
	for k in 9:
		var a := deg_to_rad(-60.0 + 32.0 * k + _rng.randf_range(-8.0, 8.0))
		var r := _rng.randf_range(4.6, 6.2)
		_person(st, -31.0 + cos(a) * r, -21.0 + sin(a) * r, a + PI, k % 4 == 1)


# --- the horse cab and the barrel organ --------------------------------------------------------------

## A box in the local frame of `xf` (-z ahead).
func _bit(st: SurfaceTool, xf: Transform3D, at: Vector3, size: Vector3, col: Color) -> void:
	Props.obox(st, xf * at, xf.basis, size, col)


func _bar(st: SurfaceTool, xf: Transform3D, a: Vector3, b: Vector3, w: float, col: Color) -> void:
	Props.beam(st, xf * a, xf * b, w, w, col, xf.basis.x if absf((b - a).normalized().y) > 0.9 else Vector3.UP)


func _wheel(st: SurfaceTool, xf: Transform3D, at: Vector3, r: float, rim: Color) -> void:
	var n := 12
	for k in n:
		var p := Vector3(0.0, sin(TAU * k / n), cos(TAU * k / n)) * r
		var q := Vector3(0.0, sin(TAU * (k + 1) / n), cos(TAU * (k + 1) / n)) * r
		_bar(st, xf, at + p, at + q, 0.07, rim)
		if k % 2 == 0:
			_bar(st, xf, at, at + p, 0.045, rim.lightened(0.15))


## A Warsaw horse cab: a bay horse, a black open carriage with its hood folded back, wine-red seats
## and wheels, two lamps, and a cabman in a bowler on the box.
func _cab(st: SurfaceTool) -> void:
	var xf := _at(CAB.x, CAB.y, CAB_TURN)
	var bay := Color("#7a4a2c")
	var mane := Color("#2a1d16")
	var black := Color("#24252a")
	var wine := Color("#8a2a30")
	# The horse, ahead of the shafts.
	_bit(st, xf, Vector3(0, 1.3, -3.1), Vector3(0.62, 0.66, 1.5), bay)
	_bit(st, xf, Vector3(0, 1.36, -2.45), Vector3(0.7, 0.66, 0.5), bay.darkened(0.06))
	for x: float in [-0.2, 0.2]:
		_bit(st, xf, Vector3(x, 0.57, -3.68), Vector3(0.16, 0.9, 0.18), bay.darkened(0.15))
		_bit(st, xf, Vector3(x, 0.57, -2.4), Vector3(0.18, 0.9, 0.2), bay.darkened(0.15))
		_bit(st, xf, Vector3(x, 0.07, -3.7), Vector3(0.19, 0.14, 0.24), mane)
		_bit(st, xf, Vector3(x, 0.07, -2.42), Vector3(0.2, 0.14, 0.24), mane)
		_bar(st, xf, Vector3(x * 2.1, 1.05, -3.5), Vector3(x * 2.1, 0.85, -0.9), 0.07, black)
		_bit(st, xf, Vector3(x * 0.5, 2.42, -4.12), Vector3(0.08, 0.18, 0.06), bay)
	_bar(st, xf, Vector3(0, 1.4, -3.65), Vector3(0, 2.15, -4.15), 0.38, bay)
	_bar(st, xf, Vector3(0, 1.66, -3.55), Vector3(0, 2.4, -4.02), 0.14, mane)
	_bar(st, xf, Vector3(0, 2.25, -4.1), Vector3(0, 1.92, -4.72), 0.26, bay)
	_bar(st, xf, Vector3(0, 1.55, -2.2), Vector3(0, 0.75, -2.02), 0.16, mane)
	_bit(st, xf, Vector3(0, 1.4, -3.5), Vector3(0.72, 0.8, 0.12), black)
	_bit(st, xf, Vector3(0, 1.7, -2.95), Vector3(0.78, 0.1, 0.6), Color("#c8b27a"))
	# The carriage.
	for x: float in [-0.72, 0.72]:
		_wheel(st, xf, Vector3(x, 0.46, -0.75), 0.46, wine)
		_wheel(st, xf, Vector3(x, 0.58, 1.05), 0.58, wine)
		_bit(st, xf, Vector3(x * 0.95, 1.42, -0.5), Vector3(0.14, 0.3, 0.14), Color("#ffd890"))
	_bit(st, xf, Vector3(0, 0.72, 0.2), Vector3(1.16, 0.2, 2.3), black)
	for x: float in [-0.6, 0.6]:
		_bit(st, xf, Vector3(x, 1.05, 0.55), Vector3(0.08, 0.5, 1.5), black)
	_bit(st, xf, Vector3(0, 1.0, 1.05), Vector3(1.1, 0.3, 0.55), wine)
	_bit(st, xf, Vector3(0, 1.4, 1.36), Vector3(1.14, 0.7, 0.14), wine)
	_bit(st, xf, Vector3(0, 1.0, -0.05), Vector3(1.1, 0.26, 0.4), wine.darkened(0.15))
	_bit(st, xf, Vector3(0, 1.72, 1.6), Vector3(1.32, 0.34, 0.42), black)
	_bit(st, xf, Vector3(0, 1.3, -0.62), Vector3(0.9, 0.16, 0.5), black)
	# The cabman, and a blanketed pair behind him.
	_bit(st, xf, Vector3(0, 1.72, -0.6), Vector3(0.5, 0.66, 0.34), Color("#33404a"))
	_bit(st, xf, Vector3(0, 1.4, -0.9), Vector3(0.42, 0.18, 0.5), Color("#2b2c30"))
	_bit(st, xf, Vector3(0, 2.18, -0.6), Vector3(0.26, 0.26, 0.26), Color("#e2b48c"))
	_bit(st, xf, Vector3(0, 2.32, -0.6), Vector3(0.42, 0.05, 0.42), Color("#1e1e20"))
	_bit(st, xf, Vector3(0, 2.42, -0.6), Vector3(0.26, 0.16, 0.26), Color("#1e1e20"))
	for x: float in [-0.27, 0.27]:
		_bit(st, xf, Vector3(x, 1.49, 1.0), Vector3(0.42, 0.6, 0.3), COATS[0 if x < 0.0 else 7])
		_bit(st, xf, Vector3(x, 1.91, 1.0), Vector3(0.25, 0.26, 0.25), Color("#e2b48c"))
		_bit(st, xf, Vector3(x, 2.08, 1.0), Vector3(0.29, 0.15, 0.3), HATS[1 if x < 0.0 else 2])
	_bit(st, xf, Vector3(0, 1.22, 0.72), Vector3(1.04, 0.14, 0.6), Color("#a8453a"))
	# Horse and carriage stop a car; the people round them do not.
	var body := StaticBody3D.new()
	body.name = "RynekCabCollider"
	body.set_meta(&"solid", &"landmark")
	var box := BoxShape3D.new()
	box.size = Vector3(1.4, 2.4, 6.4)
	var cs := CollisionShape3D.new()
	cs.shape = box
	body.add_child(cs)
	body.transform = xf * Transform3D(Basis.IDENTITY, Vector3(0.0, 1.2, -1.4))
	part_xmas(body)


## The barrel organ of the Old Town with its player and the green parrot that draws fortunes.
func _organ(st: SurfaceTool) -> void:
	var xf := _at(ORGAN.x, ORGAN.y, PI * 0.5)
	for x: float in [-0.5, 0.5]:
		_wheel(st, xf, Vector3(x, 0.36, 0.0), 0.36, Color("#c9a040"))
	_bit(st, xf, Vector3(0, 0.95, 0), Vector3(0.86, 0.66, 0.55), Color("#9c2a2c"))
	_bit(st, xf, Vector3(0, 0.97, -0.29), Vector3(0.66, 0.44, 0.04), Color("#e2bd62"))
	_bit(st, xf, Vector3(0, 1.31, 0), Vector3(0.94, 0.07, 0.62), Color("#5a3420"))
	_bit(st, xf, Vector3(0.24, 1.46, 0), Vector3(0.12, 0.24, 0.14), Color("#3fa046"))
	_bit(st, xf, Vector3(0.24, 1.62, -0.03), Vector3(0.11, 0.11, 0.13), Color("#d8382c"))
	var man := xf * Transform3D(Basis.IDENTITY, Vector3(-0.1, 0.0, 0.62))
	Props.add_person(st, man, Color("#3a3f4c"), Color("#2b2c30"))
	_bit(st, man, Vector3(0, 1.8, 0), Vector3(0.44, 0.05, 0.44), Color("#1e1e20"))
	_bit(st, man, Vector3(0, 1.88, 0), Vector3(0.33, 0.16, 0.27), Color("#1e1e20"))
	for k in 5:
		var a := -PI * 0.5 + (k - 2) * 0.42
		_person(st, ORGAN.x + cos(a + PI) * 2.6, ORGAN.y + sin(a + PI) * 2.6, a, k % 2 == 1)


# --- the strollers ------------------------------------------------------------------------------------

func _build_walkers() -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	InstanceBuffers.prepare(mm)
	mm.mesh = Models.person_mesh()
	mm.instance_count = WALKS.size()
	InstanceBuffers.whiten(mm)
	mm.custom_aabb = AABB(Vector3(FOUNTAIN.x - 62.0, _floor - 2.0, FOUNTAIN.y - 62.0), Vector3(124.0, 6.0, 124.0))
	for i in WALKS.size():
		var coat: Color = COATS[(i * 5) % COATS.size()]
		mm.set_instance_custom_data(i, Color(coat.r, coat.g, coat.b, fposmod(i * 0.618, 0.99)))
	var stride := Models.material().duplicate() as ShaderMaterial
	stride.set_shader_parameter("walk", 0.16)
	_walkers = MultiMeshInstance3D.new()
	_walkers.name = "RynekStrollers"
	_walkers.multimesh = mm
	_walkers.material_override = stride
	_walkers.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	part(_walkers)
	part_tris += mesh_triangles(mm.mesh) * WALKS.size()
	_step(0.0)


## Where stroller `i` is at time `t`, and which way they go: [u, v, turn].
static func walk_pose(i: int, t: float) -> Vector3:
	var w: Array = WALKS[i]
	var arc: bool = w[0] == "arc"
	var span := deg_to_rad(absf(float(w[3]) - float(w[2]))) * float(w[1]) if arc \
			else Vector2(w[1], w[2]).distance_to(Vector2(w[3], w[4]))
	var s := fposmod(t * float(w[-1]) / span + fposmod(i * 0.754, 2.0), 2.0)
	var ahead := s < 1.0
	var f := s if ahead else 2.0 - s
	if arc:
		var a := deg_to_rad(lerpf(w[2], w[3], f))
		var way := signf(float(w[3]) - float(w[2])) * (1.0 if ahead else -1.0)
		return Vector3(cos(a) * float(w[1]), sin(a) * float(w[1]), a + PI * 0.5 * way)
	var from := Vector2(w[1], w[2])
	var to := Vector2(w[3], w[4])
	var at := from.lerp(to, f)
	return Vector3(at.x, at.y, (to - from).angle() if ahead else (from - to).angle())


func _step(dt: float) -> void:
	_t += dt
	for i in WALKS.size():
		var w := walk_pose(i, _t)
		_walkers.multimesh.set_instance_transform(i, _at(w.x, w.y, w.z))


func _process(dt: float) -> void:
	if _walkers == null:
		return
	var focus: Callable = ctx.get("focus", Callable())
	var near := xmas_shown()
	if near and focus.is_valid():
		var at: Vector3 = focus.call()
		near = Vector2(at.x, at.z).distance_to(FOUNTAIN) < ACTIVE_R
	_walkers.visible = near
	if near:
		_step(dt)
