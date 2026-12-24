extends "res://scripts/landmarks/shared.gd"
## The bank by the splash fountain on the Vistula boulevards, below Wybrzeże Gdyńskie at Skwer
## Cubryny (F, 2026-12-23, the helicopter reel's first frame: "a piece of the riverbank, make it
## good"): the wet granite floor with stone water animals and jets, the timber pavilion under a
## white ribbed roof, the concrete steps down to the river, the sand with its shoal of stone fish, the timber deck, and the gardens under
## shade sails. The ground itself (granite, sand, slabs, the red strip) is the map's
## (tools/heli_reel_ground.py). Shapes from the 3D view, looks from boulevard photos of 2020 to 2024
## (docs/landmarks/specs/bulwar_plac.md).
## The plan frame: u along the quay upstream from the beach's corner, v inland; metres.
const BP_O := Vector2(77.7, -1197.7)
const BP_A := Vector2(0.7668, 0.6419)
const BP_CLEAR := Color(0, 0, 0, 0)
const BP_STONE := Color("#a8a59c")
const BP_STONE_2 := Color("#8f8d86")
const BP_WOOD := Color("#7a4a33")
const BP_WOOD_2 := Color("#9a6446")
const BP_ROOF := Color("#e9e8e3")
const BP_RIB := Color("#5d4a40")
const BP_DECK := Color("#b58a63")
const BP_SAIL := Color("#e6e3da")
const BP_SAND := Color("#e6bd74")
const BP_STEEL := Color("#3d4246")
const BP_BIN := Color("#5a5d60")
const BP_WATER := Color("#cfe6ee")
const BP_GREENS: Array[Color] = [Color("#3f6b35"), Color("#55803c"), Color("#6f8f3e"), Color("#7c7f45")]
const BP_BLOOMS: Array[Color] = [Color("#d8a93c"), Color("#b8577a"), Color("#e6ddc4")]
## The hedge between the splash floor and the red strip: its middle line.
const BP_HEDGE: Array[Vector2] = [Vector2(-37.0, 21.0), Vector2(-31.5, 22.0), Vector2(-26.4, 23.0), Vector2(-21.6, 25.2), Vector2(-18.4, 26.1), Vector2(-0.6, 26.5)]
## The water animals: [spine points (u, v, height of the spine), radii].
const BP_ANIMALS := [
	# a catfish curled round a pool
	[[Vector3(-14.2, 24.6, 0.1), Vector3(-15.9, 23.8, 0.45), Vector3(-15.9, 22.0, 0.65), Vector3(-14.0, 21.5, 0.6), Vector3(-12.8, 22.4, 0.2)], [0.15, 0.4, 0.62, 0.6, 0.35]],
	# the big fish, head down, that rears out of the floor
	[[Vector3(-12.4, 24.5, 0.2), Vector3(-11.4, 23.6, 0.8), Vector3(-9.9, 23.0, 1.05), Vector3(-8.6, 21.8, 0.9), Vector3(-8.4, 20.4, 0.3)], [0.22, 0.6, 1.0, 0.95, 0.45]],
	# the sturgeon, a long arc by the promenade
	[[Vector3(-7.0, 17.0, 0.35), Vector3(-5.4, 16.9, 0.6), Vector3(-4.0, 17.9, 0.75), Vector3(-3.5, 19.6, 0.7), Vector3(-4.3, 21.2, 0.25)], [0.12, 0.38, 0.68, 0.62, 0.22]],
	# a tail out of the water
	[[Vector3(-2.9, 24.5, 1.6), Vector3(-3.1, 24.2, 0.9), Vector3(-3.5, 23.9, 0.0)], [0.12, 0.32, 0.5]],
	# a crayfish's back by the narrow end
	[[Vector3(-24.4, 21.4, 0.1), Vector3(-22.8, 22.2, 0.45), Vector3(-21.2, 22.6, 0.1)], [0.3, 0.6, 0.25]],
]
## Boulders to sit on: [u, v, radius].
const BP_BOULDERS := [[-25.0, 17.8, 0.5], [-22.0, 17.4, 0.55], [-20.5, 18.6, 0.7], [-18.7, 17.2, 0.45], [-1.6, 17.6, 0.6], [-0.4, 18.8, 0.7],
		[-1.7, 20.4, 0.5], [-28.6, 19.6, 0.5], [-31.0, 19.4, 0.6], [-39.4, 18.6, 0.8], [-45.8, 18.4, 0.7], [-51.4, 18.2, 0.8]]
## Jets out of the floor: [u, v, height].
const BP_JETS := [[-17.6, 20.0, 1.3], [-19.6, 21.6, 0.9], [-16.0, 18.6, 1.6], [-13.0, 19.4, 1.1], [-7.0, 22.6, 1.4], [-27.0, 20.2, 0.9], [-23.4, 19.8, 1.0], [-10.6, 18.0, 1.2]]
## The stone fish in the sand: a big one that bends and three small ones that leap, tail first.
const BP_FISH := [
	[[Vector3(10.8, 1.3, 1.1), Vector3(10.5, 2.6, 0.75), Vector3(11.2, 4.1, 0.65), Vector3(12.8, 5.1, 0.55), Vector3(14.6, 5.1, 0.25)], [0.12, 0.36, 0.72, 0.7, 0.28]],
	[[Vector3(18.3, 1.4, 0.85), Vector3(18.4, 2.3, 0.55), Vector3(19.1, 3.2, 0.5), Vector3(20.2, 3.6, 0.15)], [0.08, 0.28, 0.46, 0.2]],
	[[Vector3(20.3, 4.6, 0.8), Vector3(20.6, 5.4, 0.5), Vector3(21.4, 6.1, 0.45), Vector3(22.5, 6.2, 0.15)], [0.08, 0.26, 0.44, 0.2]],
	[[Vector3(24.6, 4.3, 0.85), Vector3(24.7, 5.2, 0.55), Vector3(25.4, 6.1, 0.5), Vector3(26.5, 6.5, 0.15)], [0.08, 0.28, 0.46, 0.2]],
]
## The pavilion: u0, u1, v0, v1 of its roof and its height.
const BP_PAV := [8.6, 27.6, 17.2, 25.4]
const BP_PAV_H := 3.6
## Garden beds: [u0, u1, v0, v1, tone]. Land side of the slab walk, then the river side.
const BP_BEDS := [
	[38.4, 43.6, 16.6, 19.4, 0], [38.2, 43.8, 24.6, 27.0, 1], [45.6, 49.8, 16.8, 20.0, 1], [45.4, 48.4, 24.8, 27.0, 0],
	[52.6, 59.0, 16.4, 19.2, 0], [52.4, 58.4, 25.0, 27.2, 2], [64.4, 70.8, 16.4, 19.2, 1], [65.2, 71.2, 24.8, 27.0, 0],
	[73.8, 79.8, 17.0, 22.0, 0], [73.2, 78.4, 25.0, 27.2, 1], [82.0, 88.4, 16.4, 19.2, 2], [81.6, 88.4, 24.4, 27.0, 0], [91.6, 96.4, 16.8, 22.4, 1],
	[36.8, 42.2, 0.8, 9.4, 0], [45.4, 50.2, 8.3, 10.6, 1], [53.0, 59.4, 5.6, 9.8, 0], [63.4, 70.4, 8.4, 10.6, 2], [74.4, 79.2, 5.6, 9.8, 0],
]
## Shade sails over a group of seats: the middle of each.
const BP_SAILS := [Vector2(39.9, 22.0), Vector2(56.0, 22.2), Vector2(68.0, 22.0), Vector2(87.6, 21.8)]


## The concrete steps down to the river, north-west of the mapped stair at the beach's end: from their top
## edge seven seat rows to the walkway half way down, three more to the low quay, whose edge stands
## over the water. [river-side edge, land-side edge] of every tread, v.
const BP_STEPS := [[10.6, 11.5], [9.7, 10.6], [8.8, 9.7], [7.9, 8.8], [7.0, 7.9], [6.1, 7.0], [5.2, 6.1], [3.0, 5.2],
		[2.0, 3.0], [1.0, 2.0], [0.0, 1.0], [-2.9, 0.0]]
const BP_STEPS_U := [-95.0, -3.6]
const BP_CONCRETE := Color("#cfccc4")
const BP_RISER := Color("#8b8983")
const BP_SHADE := Color("#77767a")


func _find_bulwar_plac() -> void:
	var ring := PackedVector2Array()
	for p: Vector2 in [Vector2(-95.0, -3.0), Vector2(0.0, -3.0), Vector2(0.0, 0.2), Vector2(97.0, 0.2), Vector2(97.0, 27.6), Vector2(-95.0, 27.6)]:
		ring.append(_bp(p.x, p.y))
	_add_site("bulwar_plac", [ring])


func _bp(u: float, v: float) -> Vector2:
	return BP_O + BP_A * u + Vector2(-BP_A.y, BP_A.x) * v


func _bp_ground(u: float, v: float) -> float:
	var p := _bp(u, v)
	return map.terrain_height(p.x, p.y)


func _bp_frame() -> void:
	_o = BP_O
	_a = BP_A
	_b = Vector2(-BP_A.y, BP_A.x)


func _build_bulwar_plac(_site: Dictionary) -> void:
	_bp_frame()
	_g = _bp_ground(18.0, 21.0)
	_no_roof = true
	_mode = M_STONE
	_bp_steps()
	_bp_fountain()
	_bp_pavilion()
	_bp_beach()
	_bp_gardens()
	_no_roof = false
	_mode = M_STONE


## A smooth stone animal: a tube of nine sides along a curve through its spine points, closed at both
## ends; `fin` puts a forked tail on the first point.
func _bp_animal(spine: Array, radii: Array, col: Color, fin := false) -> void:
	for i in spine.size() - 1:
		var from: Vector3 = spine[i]
		var to: Vector3 = spine[i + 1]
		var along := Vector2(to.x - from.x, to.y - from.y).normalized()
		var side := Vector2(-along.y, along.x) * (maxf(radii[i], radii[i + 1]) * 0.8)
		var ring := PackedVector2Array()
		for p: Vector2 in [Vector2(from.x, from.y) - side, Vector2(to.x, to.y) - side, Vector2(to.x, to.y) + side, Vector2(from.x, from.y) + side]:
			ring.append(_bp(p.x, p.y))
		_collide_low(ring, maxf(from.z + float(radii[i]), to.z + float(radii[i + 1])))
	var sides := 9
	var points: Array[Vector3] = []
	var sizes: Array[float] = []
	for i in spine.size() - 1:
		var p0: Vector3 = spine[maxi(i - 1, 0)]
		var p3: Vector3 = spine[mini(i + 2, spine.size() - 1)]
		for k in 3:
			var t := k / 3.0
			points.append((spine[i] as Vector3).cubic_interpolate(spine[i + 1], p0, p3, t))
			sizes.append(lerpf(radii[i], radii[i + 1], smoothstep(0.0, 1.0, t)))
	points.append(spine[-1])
	sizes.append(radii[-1])
	var mids: Array[Vector3] = []
	for p in points:
		var here := _bp(p.x, p.y)
		mids.append(Vector3(here.x, _bp_ground(p.x, p.y) + p.z, here.y))
	var rings: Array = []
	for i in mids.size():
		var along := (mids[mini(i + 1, mids.size() - 1)] - mids[maxi(i - 1, 0)]).normalized()
		var side := along.cross(Vector3.UP).normalized()
		var up := side.cross(along).normalized()
		var ring: Array[Vector3] = []
		for k in sides:
			var ang := TAU * k / sides
			ring.append(mids[i] + (side * cos(ang) + up * sin(ang) * 0.9) * sizes[i])
		rings.append(ring)
	for i in rings.size() - 1:
		for k in sides:
			var j := (k + 1) % sides
			var a: Vector3 = rings[i][k]
			var b: Vector3 = rings[i][j]
			var c: Vector3 = rings[i + 1][j]
			var d: Vector3 = rings[i + 1][k]
			var n := ((a + b + c + d) * 0.25 - (mids[i] + mids[i + 1]) * 0.5).normalized()
			_quad(a, b, c, d, n, col.lightened(0.1) if n.y > 0.3 else col)
	for e: int in [0, rings.size() - 1]:
		var out := (mids[e] - mids[1 if e == 0 else e - 1]).normalized()
		for k in sides:
			_tri(rings[e][k], rings[e][(k + 1) % sides], mids[e] + out * sizes[e] * 0.5, out, col, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, 0.0, false)
	if fin:
		var back := (mids[0] - mids[1]).normalized()
		var across := back.cross(Vector3.UP).normalized()
		for s: float in [-1.0, 1.0]:
			var tip := mids[0] + back * 0.75 + across * s * 0.75
			var root := mids[0] - back * 0.2
			var notch := mids[0] + back * 0.3
			for face: float in [-1.0, 1.0]:
				_tri(root + across * s * 0.14, tip, notch, Vector3.UP * face, col, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, 0.0, false)


func _bp_boulder(u: float, v: float, r: float) -> void:
	var c := _bp(u, v)
	var y := _bp_ground(u, v)
	var turn := _hash01(u, v) * 1.4
	var low := PackedVector2Array()
	var top := PackedVector2Array()
	for k in 7:
		var d := Vector2.from_angle(turn + TAU * k / 7.0) * r * (0.85 + 0.3 * _hash01(u + k, v))
		low.append(c + d)
		top.append(c + d * 0.62)
	_frustum(low, y - 0.1, top, y + r * 0.95, BP_STONE_2, BP_STONE)


## A clipped bed: a low stone edge, the planting, and tufts of grass standing out of it.
func _bp_bed(u0: float, u1: float, v0: float, v1: float, tone: int) -> void:
	_bp_frame()
	var ring := _lrect(Rect2(u0, v0, u1 - u0, v1 - v0))
	var y := _ground_under(ring)
	var col := BP_GREENS[tone]
	_prism(ring, y - 0.3, y + 0.3, Color("#8d8a84"), BP_CLEAR, M_STONE, M_STONE)
	var inner := _lrect(Rect2(u0 + 0.18, v0 + 0.18, u1 - u0 - 0.36, v1 - v0 - 0.36))
	_prism(inner, y + 0.2, y + 0.85, col.darkened(0.1), col, M_STONE, M_STONE)
	_collide(ring)
	# The tufts stand on a loose grid, so no two grow into each other.
	var cols := maxi(1, floori((u1 - u0 - 0.6) / 1.55))
	var rows := maxi(1, floori((v1 - v0 - 0.5) / 1.5))
	for k in cols * rows:
		var cu := lerpf(u0 + 0.3, u1 - 0.3, (float(k % cols) + 0.5) / cols) + 0.2 * (_hash01(k * 1.7, u0) - 0.5)
		var cv := lerpf(v0 + 0.25, v1 - 0.25, (float(k / cols) + 0.5) / rows) + 0.2 * (_hash01(v0, k * 2.3) - 0.5)
		var at := _w(cu, cv)
		var r := 0.32 + 0.3 * _hash01(at.x, at.y)
		var leaf := BP_GREENS[(tone + 1 + k) % 4] if k % 4 != 2 else BP_BLOOMS[(k + tone) % 3]
		var low := _circle(at, r, 6)
		var belly := _circle(at, r * 1.15, 6)
		_frustum(low, y + 0.75, belly, y + 0.95 + r * 0.4, leaf.darkened(0.12), BP_CLEAR)
		_frustum(belly, y + 0.95 + r * 0.4, _circle(at, r * 0.55, 6), y + 1.0 + r, leaf, leaf.lightened(0.1))


## The steps: each tread lies level with the ground at its land-side edge, so the bank's slope stays under
## it and the walkers on the two walkways stand on it (their lines run near that edge:
## tools/heli_reel_ground.py). They follow the ground along the river, which falls half a metre in 90.
func _bp_steps() -> void:
	var n := 12
	var out := Vector3(BP_A.y, 0.0, -BP_A.x)
	for k in n:
		var u0 := lerpf(BP_STEPS_U[0], BP_STEPS_U[1], float(k) / n)
		var u1 := lerpf(BP_STEPS_U[0], BP_STEPS_U[1], float(k + 1) / n)
		for i in BP_STEPS.size():
			var front: float = BP_STEPS[i][0]
			var back: float = BP_STEPS[i][1]
			var a0 := _bp(u0, front)
			var a1 := _bp(u1, front)
			var b0 := _bp(u0, back)
			var b1 := _bp(u1, back)
			var y0 := _bp_tread(u0, back)
			var y1 := _bp_tread(u1, back)
			var tone := BP_CONCRETE.darkened(0.05 * _hash01(k * 3.1, i * 1.7))
			_quad(Vector3(a0.x, y0, a0.y), Vector3(a1.x, y1, a1.y), Vector3(b1.x, y1, b1.y), Vector3(b0.x, y0, b0.y), Vector3.UP, tone)
			# The shade line at the foot of the row above, which draws the rows from the land side too.
			var foot := lerpf(back, front, 0.24 if back - front < 1.5 else 0.1)
			var f0 := _bp(u0, foot)
			var f1 := _bp(u1, foot)
			_quad(Vector3(f0.x, y0 + 0.03, f0.y), Vector3(f1.x, y1 + 0.03, f1.y), Vector3(b1.x, y1 + 0.03, b1.y), Vector3(b0.x, y0 + 0.03, b0.y),
					Vector3.UP, BP_SHADE)
			var low0 := _bp_tread(u0, front) - 0.05
			var low1 := _bp_tread(u1, front) - 0.05
			if i == BP_STEPS.size() - 1:
				low0 -= 1.6
				low1 -= 1.6
			_quad(Vector3(a0.x, low0, a0.y), Vector3(a1.x, low1, a1.y), Vector3(a1.x, y1, a1.y), Vector3(a0.x, y0, a0.y), out, BP_RISER)
	# The end walls: a cheek at each end, stepped with the treads.
	for u: float in BP_STEPS_U:
		for tread: Array in BP_STEPS:
			var y := _bp_tread(u, tread[1])
			_lbox(u, (float(tread[0]) + float(tread[1])) * 0.5 - 0.03, 0.16, (float(tread[1]) - float(tread[0])) * 0.5 + 0.03, y - 1.8, y + 0.12, BP_RISER, M_STONE, BP_CONCRETE)


func _bp_tread(u: float, v: float) -> float:
	return _bp_ground(u, v) + 0.06


## The splash floor: painted rings round the jets, the jets, the animals, the boulders and the hedge.
func _bp_fountain() -> void:
	for ring: Array in [[-17.4, 20.6, 2.0], [-17.4, 20.6, 1.1], [-7.4, 22.2, 1.5]]:
		var c := _bp(ring[0], ring[1])
		var y := _bp_ground(ring[0], ring[1]) + 0.09
		var outer := _circle(c, ring[2], 14)
		var inner := _circle(c, float(ring[2]) - 0.22, 14)
		_strip(inner, outer, y, Color("#c3ccd1"))
	for jet: Array in BP_JETS:
		var c := _bp(jet[0], jet[1])
		var y := _bp_ground(jet[0], jet[1])
		_frustum(_circle(c, 0.07, 5), y, _circle(c, 0.15, 5), y + float(jet[2]), BP_WATER, BP_WATER)
		_prism(_circle(c, 0.42, 7), y, y + 0.05, BP_WATER.darkened(0.25), BP_WATER.darkened(0.2), M_STONE, M_STONE)
	for animal: Array in BP_ANIMALS:
		_bp_animal(animal[0], animal[1], Color("#d3d2cb"))
	for b: Array in BP_BOULDERS:
		_bp_boulder(b[0], b[1], b[2])
		_collide_low(_square(_bp(b[0], b[1]), float(b[2]) * 0.8), 0.7)
	for i in BP_HEDGE.size() - 1:
		var from := _bp(BP_HEDGE[i].x, BP_HEDGE[i].y)
		var to := _bp(BP_HEDGE[i + 1].x, BP_HEDGE[i + 1].y)
		var along := (to - from).normalized()
		var side := Vector2(-along.y, along.x) * 0.6
		var ring := PackedVector2Array([from - side - along * 0.2, to - side + along * 0.2, to + side + along * 0.2, from + side - along * 0.2])
		var y := _ground_under(ring)
		_prism(ring, y - 0.2, y + 1.15, BP_GREENS[0].darkened(0.08), BP_GREENS[0].lightened(0.06), M_STONE, M_STONE)
		_collide(ring)


## The pavilion: brown timber posts and slats, benches along the back, a white ribbed roof.
func _bp_pavilion() -> void:
	_bp_frame()
	var u0: float = BP_PAV[0]
	var u1: float = BP_PAV[1]
	var v0: float = BP_PAV[2]
	var v1: float = BP_PAV[3]
	var y := _ground_under(_lrect(Rect2(u0, v0, u1 - u0, v1 - v0)))
	var top := y + BP_PAV_H
	_lbox((u0 + u1) * 0.5, (v0 + v1) * 0.5, (u1 - u0) * 0.5 - 0.4, (v1 - v0) * 0.5 - 0.4, y - 0.3, y + 0.12, Color("#a6765a"), M_STONE, Color("#a6765a"))
	var bays := 9
	for k in bays + 1:
		var u := lerpf(u0 + 0.5, u1 - 0.5, float(k) / bays)
		for v: float in [v0 + 0.5, v1 - 0.5]:
			_lbox(u, v, 0.13, 0.13, y, top, BP_WOOD)
			_collide_low(_lrect(Rect2(u - 0.13, v - 0.13, 0.26, 0.26)), BP_PAV_H)
		_lbox(u, (v0 + v1) * 0.5, 0.1, (v1 - v0) * 0.5, top, top + 0.3, BP_WOOD, M_STONE, BP_WOOD_2)
	# The slatted back wall towards the road, with a serving hatch, and the bench along it.
	for k in 38:
		var u := lerpf(u0 + 0.7, u1 - 0.7, k / 37.0)
		if k > 14 and k < 22:
			continue
		_lbox(u, v1 - 0.8, 0.12, 0.05, y + 0.1, y + 2.9, BP_WOOD_2 if k % 3 == 0 else BP_WOOD)
	_lbox(u0 + 9.4, v1 - 1.7, 1.9, 0.5, y + 0.1, y + 1.1, BP_WOOD_2, M_STONE, Color("#d8c6a8"))
	_lbox(u0 + 3.8, v1 - 1.5, 3.0, 0.3, y + 0.1, y + 0.55, BP_WOOD, M_STONE, BP_WOOD_2)
	_lbox(u1 - 3.9, v1 - 1.5, 3.0, 0.3, y + 0.1, y + 0.55, BP_WOOD, M_STONE, BP_WOOD_2)
	for t: Array in [[12.4, 20.0], [16.6, 19.6], [20.8, 20.0], [24.6, 19.7]]:
		_lbox(t[0], t[1], 0.95, 0.38, y + 0.8, y + 0.88, BP_WOOD_2, M_STONE, Color("#b98a5a"))
		_lbox(t[0], t[1], 0.08, 0.3, y + 0.1, y + 0.8, BP_STEEL)
		_collide_low(_lrect(Rect2(float(t[0]) - 0.95, float(t[1]) - 0.9, 1.9, 1.8)), 0.9)
		for side: float in [-0.75, 0.75]:
			_lbox(t[0], float(t[1]) + side, 0.95, 0.15, y + 0.45, y + 0.52, BP_WOOD, M_STONE, BP_WOOD_2)
			_lbox(t[0], float(t[1]) + side, 0.06, 0.12, y + 0.1, y + 0.45, BP_STEEL)
	# The roof: white panels between dark ribs, a brown board along the edge, warm lamps under it.
	_no_roof = false
	_lbox((u0 + u1) * 0.5, (v0 + v1) * 0.5, (u1 - u0) * 0.5, (v1 - v0) * 0.5, top + 0.3, top + 0.55, BP_WOOD_2, M_STONE, BP_ROOF)
	_no_roof = true
	_soffit(_lrect(Rect2(u0, v0, u1 - u0, v1 - v0)), top + 0.3, BP_WOOD_2.darkened(0.3))
	for k in 13:
		var u := lerpf(u0 + 0.1, u1 - 0.1, k / 12.0)
		_lbox(u, (v0 + v1) * 0.5, 0.09, (v1 - v0) * 0.5 + 0.02, top + 0.5, top + 0.66, BP_RIB, M_STONE, BP_RIB)
	for u: float in [12.0, 18.0, 24.0]:
		_lbox(u, 20.6, 0.5, 0.12, top + 0.12, top + 0.26, Color("#ffd9a0"), M_LAMP)
	_collide(_lrect(Rect2(u0 + 0.3, v1 - 1.9, u1 - u0 - 0.6, 1.6)))


## The sand: the shoal, deck chairs, two wicker beach baskets; then the timber deck with its tables.
func _bp_beach() -> void:
	# The sand itself, golden, a hand over the quay's level top.
	var sand := PackedVector2Array([_bp(0.3, 0.6), _bp(28.4, 0.6), _bp(28.4, 10.2), _bp(0.3, 10.2)])
	_drape_cap(sand, 0.05, BP_SAND)
	for k in 9:
		var at := _bp(2.0 + 2.9 * k, 1.8 + 7.0 * _hash01(k, 4.4))
		_prism(_circle(at, 0.7 + 0.5 * _hash01(k, 1.1), 7), map.terrain_height(at.x, at.y), map.terrain_height(at.x, at.y) + 0.075, BP_SAND, BP_SAND.darkened(0.07), M_STONE, M_STONE)
	for fish: Array in BP_FISH:
		_bp_animal(fish[0], fish[1], Color("#e4e1d8"), true)
	_bp_frame()
	# The sand's timber edge.
	var y := _ground_under(_lrect(Rect2(0.2, 10.1, 28.0, 0.3)))
	_lbox(14.1, 10.3, 14.0, 0.14, y - 0.2, y + 0.24, BP_DECK.darkened(0.2), M_STONE, BP_DECK)
	var stripes := [Color("#2f8fd4"), Color("#e9e4d8"), Color("#d9542f"), Color("#e2b23c")]
	var i := 0
	for u: float in [2.6, 4.2, 5.8, 16.2, 17.8, 24.4]:
		_bulwar_lezak(u, 7.9, _bp_ground(u, 7.9), stripes[i % 4], -1.0)
		_collide_low(_lrect(Rect2(u - 0.35, 7.2, 0.7, 1.4)), 0.9)
		i += 1
	for basket: Vector2 in [Vector2(3.4, 3.4), Vector2(7.0, 5.2)]:
		var by := _bp_ground(basket.x, basket.y)
		_collide_low(_lrect(Rect2(basket.x - 0.7, basket.y - 0.5, 1.4, 1.0)), 1.7)
		_lbox(basket.x, basket.y + 0.35, 0.65, 0.12, by, by + 1.6, Color("#6b4a34"), M_STONE, Color("#8a6446"))
		_lbox(basket.x, basket.y - 0.1, 0.65, 0.42, by, by + 0.5, Color("#6b4a34"), M_STONE, Color("#d8cfbd"))
		_lbox(basket.x, basket.y + 0.1, 0.68, 0.35, by + 1.55, by + 1.7, Color("#6b4a34"), M_STONE, Color("#8a6446"))
		for side: float in [-0.66, 0.66]:
			_lbox(basket.x + side, basket.y, 0.05, 0.45, by, by + 1.1, Color("#7a563c"))
	# The deck.
	var deck := _lrect(Rect2(28.6, 0.9, 7.6, 9.4))
	var dy := _ground_under(deck)
	var hi := dy
	for p in deck:
		hi = maxf(hi, map.terrain_height(p.x, p.y))
	_prism(deck, dy - 0.3, hi + 0.14, BP_DECK.darkened(0.25), BP_DECK, M_STONE, M_STONE)
	for k in 9:
		_lbox(32.4, 1.8 + k * 0.95, 3.75, 0.02, hi + 0.13, hi + 0.155, BP_DECK.darkened(0.3), M_STONE, BP_DECK.darkened(0.3))
	for t: Vector2 in [Vector2(30.4, 3.0), Vector2(33.8, 3.4), Vector2(30.8, 6.6), Vector2(34.0, 7.0)]:
		_lbox(t.x, t.y, 0.75, 0.75, hi + 0.14, hi + 0.9, BP_STEEL, M_STONE, Color("#4d4a47"))
		_collide_low(_lrect(Rect2(t.x - 1.4, t.y - 1.4, 2.8, 2.8)), 1.1)
		for d: Vector2 in [Vector2(1.15, 0.0), Vector2(-1.15, 0.0), Vector2(0.0, 1.15), Vector2(0.0, -1.15)]:
			_lbox(t.x + d.x, t.y + d.y, 0.25, 0.25, hi + 0.14, hi + 0.6, BP_STEEL, M_STONE, BP_WOOD_2)


## The gardens: beds of grasses and box, sails on masts, seats and a table under each, litter bins.
func _bp_gardens() -> void:
	for bed: Array in BP_BEDS:
		_bp_bed(bed[0], bed[1], bed[2], bed[3], bed[4])
	_bp_frame()
	var i := 0
	for s: Vector2 in BP_SAILS:
		var y := _bp_ground(s.x, s.y)
		var tips: Array[Vector3] = []
		var reach := 2.9
		for k in 4:
			var d := Vector2.from_angle(PI * 0.25 + PI * 0.5 * k + 0.25)
			var foot := _w(s.x + d.x * (reach + 0.5), s.y + d.y * reach)
			var h := 3.6 if k % 2 == 0 else 2.6
			_beam(Vector3(foot.x, y - 0.2, foot.y), Vector3(foot.x, y + h + 0.15, foot.y), 0.11, BP_STEEL)
			tips.append(Vector3(foot.x, y + h, foot.y))
		# The cloth: four curved sides that meet a little under the masts' tops.
		var c := (tips[0] + tips[1] + tips[2] + tips[3]) * 0.25 + Vector3.DOWN * 0.1
		for k in 4:
			var a := tips[k]
			var b := tips[(k + 1) % 4]
			var mid := (a + b) * 0.5
			mid = mid.lerp(c, 0.32)
			for tri: Array in [[a, mid], [mid, b]]:
				var n := ((tri[1] as Vector3) - (tri[0] as Vector3)).cross(c - (tri[0] as Vector3)).normalized()
				if n.y < 0.0:
					n = -n
				_tri(tri[0], tri[1], c, n, BP_SAIL, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, 0.0, false)
				_tri(tri[0], tri[1], c, -n, BP_SAIL.darkened(0.06), Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, 0.0, false)
		_lbox(s.x, s.y, 0.7, 0.45, y + 0.02, y + 0.62, BP_WOOD, M_STONE, BP_WOOD_2)
		_collide_low(_lrect(Rect2(s.x - 1.3, s.y - 1.65, 2.6, 3.3)), 0.8)
		for side: float in [-1.35, 1.35]:
			_lbox(s.x, s.y + side, 1.3, 0.3, y + 0.02, y + 0.45, Color("#8d8a84"), M_STONE, BP_WOOD_2)
		_lbox(s.x + 3.6, s.y - 1.4, 0.24, 0.24, y, y + 0.95, BP_BIN, M_STONE, BP_BIN.lightened(0.15))
		i += 1
