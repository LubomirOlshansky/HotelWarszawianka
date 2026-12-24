extends "res://scripts/place.gd"
## Młotek's front yard (landmark site `mlotek`, landmarks/mlotek.gd): the ground from the
## tower's entrance down to the car park on Smolna (F, 2026-12-22: odd fences and walls between the
## trees). OSM's lines there drew as 1.2 to 2 m walls and three narrow flights with grey ground
## between them; the photos (Street View 2022, Mapillary) show one broad pale stair in two runs, seat
## tiers and a low white wall at its left, juniper beds, a knee-high stone edge round the woods
## with a curled end by the sloping path, and low rims round the front beds.
## City lines this replaces: city_barriers.gd SITE_WALLS and map_builder.gd SITE_FLIGHTS.
## One mesh poured in the actors' material, no draw call of its own. Only the white
## wall is solid; everything else is under the 0.6 m a car rides over.
##
## Frame: the tower's (MlotekLights.O, A): `u` along the slab to the east, `v` south to the car park.

const Props := preload("res://scripts/props.gd")
const Models := preload("res://scripts/models.gd")
const Lights := preload("res://scripts/mlotek_lights.gd")

const STONE := Color("#b3b0a7")
const STONE_LOW := Color("#949189")
const EDGE := Color("#c9c6bd")
const WHITE := Color("#e4e2da")
const PAVING := Color("#bdb9ae")
const JUNIPER := Color("#4c6b45")
const POST := Color("#3c4a48")
const RAIL := Color("#d2d5d2")
const GLOBE := Color("#fff0d2")

## How far the paving lies over the ground: map_builder drapes its own surfaces up to 0.12 m over it.
const LIE := 0.14
## The stair's plan is the gap between OSM's lawns (areas 2020 and 5927), which step along it.
## The three runs from the car park up: u from, u to at the foot, u to at the top, v of the foot, v of
## the top, steps. The lowest one widens along the sloping path.
const RUNS := [[26.0, 32.0, 36.6, 40.3, 35.5, 7], [27.5, 34.9, 34.9, 33.4, 29.8, 6], [29.7, 36.0, 36.0, 27.2, 24.4, 5]]
## The level pieces over each of the first two runs: u from, u to, v from, v to.
const RESTS := [Vector4(26.0, 38.6, 35.5, 33.4), Vector4(29.6, 36.9, 29.8, 27.2)]
## The seat tiers left of the lowest run: as many, each this deep, a tier's end this much further left
## than the one under it; the first one's u from and to. The white wall ends against them.
const TIERS := 5
const TIER_DEEP := 0.96
const TIER_U := Vector2(22.8, 26.0)
const WALL_U := Vector2(14.8, 19.9)
const WALL_V := 37.4
## The paving from the lower run's foot down to the pavement and the sloping path: rows of v, u from, u to.
const APRON: Array[Vector3] = [Vector3(40.3, 22.7, 34.0), Vector3(43.2, 24.6, 31.5), Vector3(45.8, 25.0, 29.3)]

## Low stone edges, by world points: [points, height, thickness, colour].
const EDGES := [
	# the woods' edge along the car park's pavement, from the curled end by the sloping path to the steps
	[[Vector2(108.9, 60.7), Vector2(108.2, 61.2), Vector2(107.9, 61.9), Vector2(108.4, 62.6), Vector2(110.1, 62.3), Vector2(113.9, 62.1),
			Vector2(118.5, 62.0), Vector2(123.4, 62.3), Vector2(129.7, 63.2)], 0.45, 0.42, EDGE],
	# the two front beds under the windows
	[[Vector2(80.1, 42.8), Vector2(81.4, 46.1), Vector2(71.0, 49.8)], 0.35, 0.22, EDGE],
	[[Vector2(97.9, 36.6), Vector2(98.7, 38.6), Vector2(85.3, 44.1), Vector2(84.0, 41.2)], 0.35, 0.22, EDGE],
	# the juniper bed over the seat tiers
	[[Vector2(93.6, 57.2), Vector2(92.8, 55.1), Vector2(100.2, 52.3)], 0.4, 0.25, EDGE],
	# the tree bed west of the upper run, against its cheek
	[[Vector2(101.8, 47.4), Vector2(98.7, 48.5), Vector2(97.8, 46.2), Vector2(101.0, 45.1)], 0.4, 0.25, EDGE],
]
## The woods' own flights down the escarpment (OSM steps 1364, 1906, 1913, 1914, 1005), from the top: pale
## stone with cheeks, a steel rail where OSM has handrails. The city drew them dark, with black rails.
const WOODS := [
	[[Vector2(133.6, 56.5), Vector2(136.6, 50.8), Vector2(140.0, 45.7)], true],
	[[Vector2(141.9, 43.6), Vector2(147.1, 38.05), Vector2(152.3, 32.5)], true],
	[[Vector2(141.2, 62.0), Vector2(144.8, 63.5)], false],
	[[Vector2(136.0, 59.9), Vector2(137.4, 60.5)], false],
	[[Vector2(145.5, 55.7), Vector2(144.5, 51.0)], false],
]
const WOODS_HALF := 1.1
const LAMP := Vector2(133.4, 61.2)
## Juniper mounds: u, v, radius.
const MOUNDS := [Vector3(20.0, 34.4, 1.0), Vector3(22.0, 34.3, 1.1), Vector3(24.2, 34.4, 1.0),
		Vector3(26.4, 31.6, 0.9), Vector3(27.9, 28.2, 1.1), Vector3(36.1, 31.8, 0.9), Vector3(37.4, 28.6, 0.9)]

var _st: SurfaceTool
var _a := Vector3(Lights.A.x, 0.0, Lights.A.y)
var _b := Vector3(-Lights.A.y, 0.0, Lights.A.x)


func build() -> void:
	_st = SurfaceTool.new()
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_stairs()
	_wall()
	for e: Array in EDGES:
		_edge(e[0], e[1], e[2], e[3])
	for m: Vector3 in MOUNDS:
		_mound(m.x, m.y, m.z)
	for w: Array in WOODS:
		_woods_flight(w[0], w[1])
	_lamp()
	pour(_st, true, "MlotekYard")


## The world point of the frame's (u, v) at height y.
func _p(u: float, v: float, y: float) -> Vector3:
	var p := Lights.O + Lights.A * u
	return Vector3(p.x, y, p.y) + _b * v


## The ground at the frame's (u, v).
func _ground(u: float, v: float) -> float:
	var p := _p(u, v, 0.0)
	return map.ground_height(p.x, p.z)


## The highest ground along a line across the stair at v.
func _across(u0: float, u1: float, v: float) -> float:
	var top := -INF
	for k in 5:
		top = maxf(top, _ground(lerpf(u0, u1, k / 4.0), v))
	return top


func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color) -> void:
	Props.tri(_st, a, b, c, n, col)
	Props.tri(_st, a, c, d, n, col)


## The three runs, the level pieces between them, the paving at the top and at the foot,
## the seat tiers beside the lowest run.
func _stairs() -> void:
	var foot := _across(RUNS[0][0], RUNS[0][1], RUNS[0][3]) + LIE
	var top := _across(RUNS[2][0], RUNS[2][1], RUNS[2][4]) + LIE
	var landing := maxf(maxf(_across(RESTS[0].x, RESTS[0].y, RESTS[0].z), _across(RESTS[0].x, RESTS[0].y, RESTS[0].w)) + LIE, foot + 0.6)
	var rest := maxf(lerpf(landing, top, 0.5), _across(RESTS[1].x, RESTS[1].y, RESTS[1].w) + LIE)
	var levels := [foot, landing, rest, top]
	for i in 3:
		var r: Array = RUNS[i]
		_run(r[0], r[1], r[2], r[3], r[4], levels[i], levels[i + 1], r[5])
	for k in TIERS:
		var v: float = RUNS[0][3] - TIER_DEEP * k
		var y := lerpf(foot, landing, float(k + 1) / TIERS)
		var u := TIER_U.x - TIER_DEEP * k
		_box(u, TIER_U.y - 0.01, v - TIER_DEEP, v, _ground(u, v) - 0.4, y, STONE.darkened(0.05 if k % 2 == 0 else 0.0))
	for i in 2:
		var r: Vector4 = RESTS[i]
		_slab(r.x, r.y, r.z, r.w, levels[i + 1])
	_drape(Vector3(22.4, 29.9, 36.0), Vector3(RUNS[2][4], RUNS[2][0], RUNS[2][1]), 1)
	for i in APRON.size() - 1:
		_drape(APRON[i], APRON[i + 1], 4)


## One run of `n` steps from the foot (v0, y0) up to the top (v1, y1), its right end from ua to ub:
## treads, risers (down into the ground, a wider step shows past the one under it) and both sides.
func _run(u0: float, ua: float, ub: float, v0: float, v1: float, y0: float, y1: float, n: int) -> void:
	for i in n:
		var va := lerpf(v0, v1, float(i) / n)
		var vb := lerpf(v0, v1, float(i + 1) / n)
		var y := lerpf(y0, y1, float(i + 1) / n)
		var u1 := lerpf(ua, ub, float(i) / maxi(n - 1, 1))
		var low := lerpf(y0, y1, float(i) / n) - 0.3
		_quad(_p(u0, va, y), _p(u1, va, y), _p(u1, vb, y), _p(u0, vb, y), Vector3.UP, STONE if i % 2 == 0 else STONE.darkened(0.04))
		_quad(_p(u0, va, low), _p(u1, va, low), _p(u1, va, y), _p(u0, va, y), _b, STONE_LOW)
		_sides(u0, u1, va, vb, y)


## A level piece of the stair.
func _slab(u0: float, u1: float, v0: float, v1: float, y: float) -> void:
	_quad(_p(u0, v0, y), _p(u1, v0, y), _p(u1, v1, y), _p(u0, v1, y), Vector3.UP, STONE)
	_sides(u0, u1, v0, v1, y)


## The stair's two side faces between va and vb, from y down into the ground.
func _sides(u0: float, u1: float, va: float, vb: float, y: float) -> void:
	for s: Array in [[u0, -1.0], [u1, 1.0]]:
		var u: float = s[0]
		var ga := minf(_ground(u, va), y) - 0.3
		var gb := minf(_ground(u, vb), y) - 0.3
		_quad(_p(u, va, ga), _p(u, vb, gb), _p(u, vb, y), _p(u, va, y), _a * float(s[1]), STONE_LOW)


## Paving laid on the slope between two rows (v, u from, u to), in n pieces following the ground.
func _drape(p: Vector3, q: Vector3, n: int) -> void:
	for i in n:
		var pa := lerpf(p.y, p.z, float(i) / n)
		var pb := lerpf(p.y, p.z, float(i + 1) / n)
		var qa := lerpf(q.y, q.z, float(i) / n)
		var qb := lerpf(q.y, q.z, float(i + 1) / n)
		_quad(_p(pa, p.x, _ground(pa, p.x) + LIE), _p(pb, p.x, _ground(pb, p.x) + LIE), _p(qb, q.x, _ground(qb, q.x) + LIE),
				_p(qa, q.x, _ground(qa, q.x) + LIE), Vector3.UP, PAVING)


## A box in the frame, from y0 to y1.
func _box(u0: float, u1: float, v0: float, v1: float, y0: float, y1: float, col: Color) -> void:
	Props.obox(_st, _p((u0 + u1) * 0.5, (v0 + v1) * 0.5, (y0 + y1) * 0.5), Basis(_a, Vector3.UP, _b), Vector3(u1 - u0, y1 - y0, v1 - v0), col)


## The low white wall at the seat tiers' end, the yard's one solid thing.
func _wall() -> void:
	var g := _ground(WALL_U.x, WALL_V)
	var h := _ground(WALL_U.y, WALL_V)
	_box(WALL_U.x, WALL_U.y, WALL_V - 0.35, WALL_V, minf(g, h) - 0.4, maxf(g, h) + 0.7, WHITE)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	# (0.95 m over the ground: a lower solid lifts a car on top of it, check_place_scripts LOW_SOLID)
	box.size = Vector3(WALL_U.y - WALL_U.x, 1.9, 0.35)
	shape.shape = box
	shape.transform = Transform3D(Basis(_a, Vector3.UP, _b), _p((WALL_U.x + WALL_U.y) * 0.5, WALL_V - 0.175, maxf(g, h)))
	var body := StaticBody3D.new()
	body.add_child(shape)
	part(body)


## One flight down the escarpment: straight pieces of 3 m at most between points on the ground, each
## with its steps, a low cheek on both sides and, with `rail`, a pipe rail over the cheeks.
func _woods_flight(pts: Array, rail: bool) -> void:
	var at: Array[Vector3] = []
	var leg: Array[int] = []   # the straight piece of each node: the next one is a hair wider and higher where they turn
	for i in pts.size() - 1:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var side := (b - a).orthogonal().normalized() * WOODS_HALF
		var n := ceili(a.distance_to(b) / 3.0)
		for k in range(0 if i == 0 else 1, n + 1):
			var p := a.lerp(b, float(k) / n)
			# half dug into a side slope, or its low side stands a metre out of the grass
			var g: float = map.ground_height(p.x, p.y)
			var high := maxf(g, maxf(map.ground_height(p.x + side.x, p.y + side.y), map.ground_height(p.x - side.x, p.y - side.y)))
			at.append(Vector3(p.x, lerpf(g, high, 0.5) + 0.1, p.y))
			leg.append(i)
	for i in at.size() - 1:
		var turn := leg[i + 1] * 0.035
		var half := WOODS_HALF + turn
		var a := at[i] + Vector3.UP * turn
		var b := at[i + 1] + Vector3.UP * turn
		var run := Vector3(b.x - a.x, 0.0, b.z - a.z)
		var dir := run.normalized()
		var side := Vector3(-dir.z, 0.0, dir.x)
		var w := side * half
		var n := maxi(2, roundi(run.length() / 0.75))
		for k in n:
			var p := a + run * (float(k) / n)
			var q := a + run * (float(k + 1) / n)
			p.y = lerpf(a.y, b.y, (k + 0.5) / n)
			q.y = p.y
			var low := Vector3(q.x, lerpf(a.y, b.y, (k + 1.5) / n) - 0.1, q.z)
			_quad(p - w, q - w, q + w, p + w, Vector3.UP, STONE if k % 2 == 0 else STONE.darkened(0.06))
			_quad(low - w, low + w, q + w, q - w, dir, STONE_LOW)
		for s: float in [-1.0, 1.0]:
			var out := side * s
			var c := a + out * half
			var d := b + out * half
			var up := Vector3.UP * 0.2
			var down := Vector3.DOWN * 0.7
			_quad(c + out * 0.2 + down, d + out * 0.2 + down, d + out * 0.2 + up, c + out * 0.2 + up, out, STONE.lightened(0.2))
			_quad(c + up, d + up, d + out * 0.2 + up, c + out * 0.2 + up, Vector3.UP, STONE.lightened(0.08))
			_quad(c, d, d + up, c + up, -out, STONE_LOW)
			if rail:
				var rise := Vector3.UP * 1.0 + out * 0.1
				Props.beam(_st, c + rise, d + rise, 0.07, 0.07, RAIL)
				Props.beam(_st, c + out * 0.1, c + rise, 0.06, 0.06, RAIL, dir)
	for e: Array in [[at[0], at[1]], [at[-1], at[-2]]]:
		var p: Vector3 = e[0]
		var out := (p - (e[1] as Vector3)) * Vector3(1.0, 0.0, 1.0)
		out = out.normalized()
		p += out * 0.04
		var side := Vector3(-out.z, 0.0, out.x) * (WOODS_HALF + 0.2)
		_quad(p - side + Vector3.DOWN * 0.7, p + side + Vector3.DOWN * 0.7, p + side, p - side, out, STONE.lightened(0.2))


## The white globe lamp where the woods' steps meet the pavement (Street View 2022).
func _lamp() -> void:
	var y: float = map.ground_height(LAMP.x, LAMP.y)
	Props.box(_st, Vector3(LAMP.x, y + 1.75, LAMP.y), Vector3(0.12, 3.9, 0.12), POST)
	var at := Vector3(LAMP.x, y + 3.92, LAMP.y)
	for k in 2:
		Props.obox(_st, at, Basis(Vector3.UP, k * PI / 4.0), Vector3(0.42, 0.42 - 0.1 * k, 0.42), GLOBE, Models.LIT_SIGN)


## A low stone edge along world points, following the ground, its corners closed.
func _edge(pts: Array, high: float, thick: float, col: Color) -> void:
	var left: Array[Vector2] = []
	var right: Array[Vector2] = []
	for i in pts.size():
		var p: Vector2 = pts[i]
		var d0: Vector2 = ((p - pts[i - 1]) if i > 0 else (pts[1] - p) as Vector2).normalized()
		var d1: Vector2 = ((pts[i + 1] - p) if i < pts.size() - 1 else d0 as Vector2).normalized()
		var n := Vector2(-(d0 + d1).y, (d0 + d1).x).normalized()
		var off := n * thick * 0.5 / maxf(0.5, n.dot(Vector2(-d0.y, d0.x)))
		left.append(p - off)
		right.append(p + off)
	for i in pts.size() - 1:
		var y0: float = map.ground_height(pts[i].x, pts[i].y)
		var y1: float = map.ground_height(pts[i + 1].x, pts[i + 1].y)
		var side := (left[i] - right[i]).normalized()
		for s: Array in [[left, 1.0], [right, -1.0]]:
			var a: Vector2 = s[0][i]
			var b: Vector2 = s[0][i + 1]
			_quad(Vector3(a.x, y0 - 0.4, a.y), Vector3(b.x, y1 - 0.4, b.y), Vector3(b.x, y1 + high, b.y), Vector3(a.x, y0 + high, a.y),
					Vector3(side.x, 0.0, side.y) * float(s[1]), col.darkened(0.12))
		_quad(Vector3(left[i].x, y0 + high, left[i].y), Vector3(left[i + 1].x, y1 + high, left[i + 1].y),
				Vector3(right[i + 1].x, y1 + high, right[i + 1].y), Vector3(right[i].x, y0 + high, right[i].y), Vector3.UP, col)
	for e: Array in [[0, 1], [pts.size() - 1, pts.size() - 2]]:
		var p: Vector2 = pts[e[0]]
		var out := (p - (pts[e[1]] as Vector2)).normalized()
		var y: float = map.ground_height(p.x, p.y)
		var a := left[e[0]]
		var b := right[e[0]]
		_quad(Vector3(a.x, y - 0.4, a.y), Vector3(b.x, y - 0.4, b.y), Vector3(b.x, y + high, b.y), Vector3(a.x, y + high, a.y),
				Vector3(out.x, 0.0, out.y), col.darkened(0.12))


## A low spreading juniper: a six-sided mound.
func _mound(u: float, v: float, r: float) -> void:
	var y := _ground(u, v)
	var ring: Array[Vector3] = []
	var top: Array[Vector3] = []
	for k in 6:
		var t := TAU * (k + u) / 6.0
		var out := _a * cos(t) + _b * sin(t)
		ring.append(_p(u, v, y - 0.25) + out * r * 1.25)
		top.append(_p(u, v, y + 0.34) + out * r * 0.8)
	for k in 6:
		var j := (k + 1) % 6
		var n := (ring[k] + ring[j] - _p(u, v, y - 0.25) * 2.0).normalized() + Vector3.UP * 0.6
		_quad(ring[k], ring[j], top[j], top[k], n.normalized(), JUNIPER.darkened(0.06 * (k % 3)))
		Props.tri(_st, top[k], top[j], _p(u, v, y + 0.42), Vector3.UP, JUNIPER.lightened(0.06))
