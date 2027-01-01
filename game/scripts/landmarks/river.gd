extends "res://scripts/landmarks/shared.gd"
## TD-10, the landmarks split (2026-11-15): one part of landmarks.gd, the Vistula: the bridges'
## towers, Most Świętokrzyski, the boulevards and their dressing, the barges, the marina and Port
## Czerniakowski. Moved as it was from the one big file. landmarks.gd is the class the game makes;
## every file of game/scripts/landmarks/ is one link of its base chain (facade_kit.gd, common.gd,
## then the areas in the order of landmarks.gd's `extends` chain), so code here may use this file,
## common.gd and the facade kit, never another area: a helper two areas need goes to common.gd.
## Most Poniatowskiego's four towers, two at each end of the river span: OpenStreetMap
## maps their outlines (no heights), each twice. Loop 3b (R7): the bake seats them
## (tools/bake_structures.py `towers`: the outline by the deck, trimmed clear of the road
## corridors and lanes, base at the boulevard, deck height from the solved profile, and a
## zone of both outlines grown 6 m, so the second outline is no longer drawn as a building
## fused into the tower); the search below is the fallback for a map baked before that.
func _find_towers() -> void:
	var seated: Array = data.get("towers", [])
	if seated.size() == 4:
		var zones: Array = []
		for t: Dictionary in seated:
			zones.append(_pts(t["zone"]))
		_add_site("poniatowski", zones)
		sites[-1]["towers"] = seated
		return
	var found: Array[PackedVector2Array] = []
	for area in [Rect2(910, -165, 40, 60), Rect2(1398, -332, 45, 65)]:
		for bld in data["buildings"]:
			var q := _pts(bld["p"])
			if q.size() < 3 or not area.has_point(_centre(q)):
				continue
			var lo := q[0]
			var hi := q[0]
			for v in q:
				lo = lo.min(v)
				hi = hi.max(v)
			var span := (hi - lo).length()
			if span < 7.0 or span > 24.0:
				continue
			var same := false
			for f in found:
				if _centre(f).distance_to(_centre(q)) < 9.0:
					same = true
					break
			if not same:
				found.append(q)
	if found.size() == 4:
		var zone: Array = []
		for f in found:
			zone.append(Geometry2D.offset_polygon(f, 3.0)[0])
		_add_site("poniatowski", zone)
const POWISLE_SAND := Color("#cdb48a")
const POWISLE_SAND_HI := Color("#dcc8a2")
const POWISLE_SAND_LO := Color("#b39a73")
const POWISLE_ROUGH: Array[Color] = [Color("#c2a26c"), Color("#a58a5e"), Color("#8d8069"), Color("#cdb48a")]
const POWISLE_JOINT := Color("#5f5140")
const POWISLE_SETTS: Array[Color] = [Color("#8a8782"), Color("#6a6b6d"), Color("#9a827c"), Color("#7b706b")]
const POWISLE_GRANITE := Color("#7f8186")
const POWISLE_WATER := Color("#3f6c86")
const POWISLE_SPILL := Color("#a9c6cf")
const POWISLE_IRON := Color("#24272a")
const POWISLE_BRONZE := Color("#55806f")
const POWISLE_BRONZE_LO := Color("#3b5f53")
const POWISLE_BRONZE_HI := Color("#7fae9a")
## The basin (u from the square to the wall over the plaza, v half width), the wall's base in front of it.
## Where the figure stands: shared.gd POWISLE_FIGURE_U, _V.
const POWISLE_BASIN_U0 := -2.75
const POWISLE_BASIN_U1 := 1.9
const POWISLE_BASE_U := 2.45
const POWISLE_HALF_V := 5.0
## The sett slopes: the north one runs along the edge to POWISLE_SLOPE_V, the corner by the metro to POWISLE_CORNER_V
## and down to POWISLE_SLOPE_U (map_builder.gd SUNKEN `sy_*` holds the same lines).
const POWISLE_SLOPE_TOP := -1.3
const POWISLE_SLOPE_V := 19.0
const POWISLE_CORNER_V := 10.0
const POWISLE_SLOPE_U := 8.0
const WODNY_REACH := 60.0
const WODNY_AT := Vector2(632.0, -680.0)
const BOAT_TIMBER := Color("#8e6b47")
const BOAT_TIMBER_HI := Color("#a98259")
const BOAT_GLASS := Color("#9dc0cc")


func _find_bulwary() -> void:
	_o = POWISLE_SYRENKA
	_a = POWISLE_SYRENKA_FWD
	_b = Vector2(-_a.y, _a.x)
	_add_site("syrenka_powisle", [_rect((POWISLE_BASIN_U0 + POWISLE_BASE_U + 2.6) * 0.5, 0.0,
			(POWISLE_BASE_U + 2.6 - POWISLE_BASIN_U0) * 0.5, POWISLE_HALF_V + 3.6)])
	var wodny := _landmark_near("Dworzec Wodny", WODNY_AT, WODNY_REACH)
	if wodny.size() >= 3:
		_add_site("dworzec_wodny", [wodny])
	# The old `kaskada` vessel site is gone (2026-12-10, build 20 hunt C17): it drew a second hull
	# in the same outline as the concert barge `barka_kaskada` (spec barki.md), which is the one kept.


## The monument (spec syrenka_powisle.md, re-measured 2026-12-23 on street photos of 2019-2026 and the aerial): on
## the upper level only a low stepped sandstone basin, the pedestal and the bronze show; towards the river the same
## body is a tall wall of rough sandstone on a base with three wide arches, water at its foot. Setts slope down
## either side of it from a clipped hedge to the plaza (SUNKEN `sy_*` make that drop; the 10 m grid had a ramp).
func _build_syrenka_powisle(_site: Dictionary) -> void:
	_o = POWISLE_SYRENKA
	_a = POWISLE_SYRENKA_FWD
	_b = Vector2(-_a.y, _a.x)
	_walls.clear()
	_caps.clear()
	var at := func(u: float, v: float) -> float:
		var p := _w(u, v)
		return map.terrain_height(p.x, p.y)
	# The upper level behind the basin, the plaza at the wall's foot.
	var g: float = at.call(POWISLE_BASIN_U0 - 0.6, 0.0)
	var foot: float = minf(at.call(POWISLE_BASE_U + 0.6, 0.0), g - 0.9)
	_g = g
	_mode = M_STONE
	var hv := POWISLE_HALF_V
	var u0 := POWISLE_BASIN_U0
	var u1 := POWISLE_BASIN_U1
	var mid := (u0 + u1) * 0.5
	var half := (u1 - u0) * 0.5
	var rim := g + 0.5
	# The body under it all, then the floor of the basin, the rim round it and the raised floor she stands on.
	_lbox(mid, 0.0, half, hv, foot - 0.3, g + 0.12, POWISLE_SAND_LO, M_STONE, POWISLE_WATER)
	_powisle_block(u0 + 0.22, 0.0, 0.22, hv, g + 0.1, rim, POWISLE_SAND, POWISLE_SAND_HI)
	for s: float in [-1.0, 1.0]:
		_powisle_block(mid, s * (hv - 0.22), half - 0.44, 0.22, g + 0.1, rim, POWISLE_SAND, POWISLE_SAND_HI)
	# The river side's parapet of dressed blocks, a taller block at each end of her platform.
	_powisle_block(u1 - 0.22, 0.0, 0.22, hv, g + 0.1, rim + 0.06, POWISLE_SAND, POWISLE_SAND_HI)
	for v: float in [-3.0, 2.4]:
		_powisle_block(u1 - 0.24, v, 0.32, 0.34, g + 0.1, rim + 0.3, POWISLE_SAND_HI, POWISLE_SAND_HI.lightened(0.05))
	var pu := POWISLE_FIGURE_U
	var pv := POWISLE_FIGURE_V
	_powisle_block(pu, pv, 1.75, 2.45, g + 0.1, g + 0.78, POWISLE_SAND, POWISLE_SAND_HI)
	# The pedestal: a tapering block and the slab over it.
	_frustum(_rect(pu, pv, 0.78, 1.3), g + 0.78, _rect(pu, pv, 0.7, 1.2), g + 1.42, POWISLE_SAND_HI)
	_powisle_block(pu, pv, 0.86, 1.42, g + 1.42, g + 1.76, POWISLE_SAND, POWISLE_SAND_HI.lightened(0.05))
	_powisle_wall(foot, g + 0.12)
	# Low jets in the basin either side of her, lit at night as the falls are.
	for k in 6:
		var jp := _w(pu + (0.9 if k % 3 == 1 else -0.5), 2.7 + 0.7 * k if k < 3 else -3.2 - 0.6 * (k - 3))
		_beam(Vector3(jp.x, g + 0.1, jp.y), Vector3(jp.x, g + 0.32 + 0.07 * float(k % 3), jp.y), 0.11, POWISLE_SPILL, false, M_STONE_LIT)
		_beam(Vector3(jp.x, g + 0.3, jp.y), Vector3(jp.x, g + 0.52 + 0.14 * float(k % 3), jp.y), 0.05, POWISLE_SPILL, false, M_STONE_LIT)
	_powisle_slopes(at)
	_syrenka_powisle_figure(_w(pu, pv), g + 1.76)
	_collide(_rect((u0 + POWISLE_BASE_U) * 0.5, 0.0, (POWISLE_BASE_U - u0) * 0.5, hv))


## A block of dressed stone whose top catches the floodlight at night.
func _powisle_block(u: float, v: float, hu: float, hv: float, y0: float, y1: float, col: Color, cap: Color) -> void:
	_prism(_rect(u, v, hu, hv), y0, y1, col, cap, M_STONE, M_STONE_LIT)


## The wall down to the plaza: rough sandstone in uneven stones, a ledge, the base with its three wide arches, a
## film of water falling from each into the strip at the foot.
func _powisle_wall(foot: float, top: float) -> void:
	var hv := POWISLE_HALF_V
	var u1 := POWISLE_BASIN_U1
	var ub := POWISLE_BASE_U
	var face := _a
	var ledge := foot + 1.15
	_lbox((u1 + ub) * 0.5, 0.0, (ub - u1) * 0.5, hv, foot - 0.3, ledge - 0.14, POWISLE_SAND, M_STONE, POWISLE_SAND_HI)
	_lbox((u1 + ub) * 0.5 + 0.05, 0.0, (ub - u1) * 0.5 + 0.05, hv + 0.06, ledge - 0.14, ledge, POWISLE_SAND_HI)
	# The rough stones: courses of uneven height, joints staggered, four tones (a fixed series, not random), standing
	# out of dark mortar.
	var mortar := _w(u1 + 0.02, 0.0)
	_wall(mortar - _b * hv, mortar + _b * hv, ledge, top, face, POWISLE_JOINT)
	var y := ledge
	var c := 0
	while y < top - 0.08:
		var h := minf([0.34, 0.48, 0.4, 0.3][c % 4], top - y)
		if top - y - h < 0.15:
			h = top - y
		var v := -hv
		var k := c * 3
		while v < hv - 0.05:
			var w := minf([0.62, 0.9, 0.5, 0.78, 0.56][k % 5], hv - v)
			_wall(_w(u1 + 0.07, v + 0.04), _w(u1 + 0.07, v + w - 0.04), y + 0.04, y + h - 0.035, face, POWISLE_ROUGH[(k * 3 + c) % 4])
			v += w
			k += 1
		y += h
		c += 1
	for i in 3:
		var v := -3.35 + 3.35 * i
		# A wide low arch: a dark mouth of five strips under a pale ring of stones.
		var spring := foot + 0.42
		for k in 6:
			var t0 := PI * k / 6.0
			var t1 := PI * (k + 1) / 6.0
			var a0 := _w(ub + 0.02, v - cos(t0) * 1.2)
			var a1 := _w(ub + 0.02, v - cos(t1) * 1.2)
			var h0 := spring + sin(t0) * 0.42
			var h1 := spring + sin(t1) * 0.42
			var n := Vector3(face.x, 0.0, face.y)
			_quad(Vector3(a0.x, foot, a0.y), Vector3(a1.x, foot, a1.y), Vector3(a1.x, h1, a1.y), Vector3(a0.x, h0, a0.y), n, POWISLE_SAND_LO.darkened(0.5))
			_beam(Vector3(a0.x, h0, a0.y), Vector3(a1.x, h1, a1.y), 0.13, POWISLE_SAND_HI, false)
		# A film of water out of each, in strips of two tones, leaning off the wall into its foam.
		var up := Vector3(face.x, 0.5, face.y).normalized()
		_mode = M_STONE_LIT
		for k in 6:
			var c0 := _w(ub + 0.05, v - 0.75 + 0.25 * k)
			var c1 := _w(ub + 0.05, v - 0.5 + 0.25 * k)
			var out := face * (0.26 + 0.05 * float(k % 3))
			var lip: float = spring + [0.1, 0.2, 0.26, 0.27, 0.19, 0.08][k]
			_quad(Vector3(c0.x, lip, c0.y), Vector3(c1.x, lip, c1.y), Vector3(c1.x + out.x, foot + 0.05, c1.y + out.y),
					Vector3(c0.x + out.x, foot + 0.05, c0.y + out.y), up, POWISLE_SPILL if k % 2 == 0 else POWISLE_SPILL.darkened(0.28))
		_drape(ub + 0.28, ub + 0.55, v - 0.85, v + 0.85, 0.07, POWISLE_SPILL, 3.0, 0.0)
		_mode = M_STONE
	# The water at the foot, held by a low stone kerb.
	_no_roof = true
	_drape(ub, ub + 2.6, -hv, hv, 0.045, POWISLE_WATER, 2.6, 0.06)
	_no_roof = false
	_lbox(ub + 2.68, 0.0, 0.1, hv, foot - 0.2, foot + 0.09, POWISLE_SAND_LO)


## The sett slopes either side (the hedges along their tops are the map's own) and the stone cheek with a black
## railing down the north one's far edge.
func _powisle_slopes(at: Callable) -> void:
	var hv := POWISLE_HALF_V
	var u0 := POWISLE_SLOPE_TOP
	var u1 := POWISLE_BASE_U
	_no_roof = true
	_powisle_setts(u0, u1, -POWISLE_SLOPE_V, -hv)
	_powisle_setts(-1.7, POWISLE_SLOPE_U, hv, POWISLE_CORNER_V)
	_no_roof = false
	# The north slope's end: a low stone cheek down its edge with the railing on it.
	var n := 5
	for k in n:
		var ua := lerpf(u0, u1, float(k) / n)
		var ub := lerpf(u0, u1, float(k + 1) / n)
		var ga: float = maxf(at.call(ua, -POWISLE_SLOPE_V - 0.4), at.call(ua, -POWISLE_SLOPE_V + 0.1)) + 0.12
		var gb: float = maxf(at.call(ub, -POWISLE_SLOPE_V - 0.4), at.call(ub, -POWISLE_SLOPE_V + 0.1)) + 0.12
		var a := _w(ua, -POWISLE_SLOPE_V)
		var b := _w(ub, -POWISLE_SLOPE_V)
		var low: float = minf(at.call(ua, -POWISLE_SLOPE_V + 0.1), at.call(ub, -POWISLE_SLOPE_V + 0.1)) - 0.3
		_lbox((ua + ub) * 0.5, -POWISLE_SLOPE_V, (ub - ua) * 0.5, 0.14, low, maxf(ga, gb), POWISLE_SAND_LO.darkened(0.15), M_STONE, POWISLE_SAND_LO)
		_beam(Vector3(a.x, ga - 0.05, a.y), Vector3(a.x, ga + 0.95, a.y), 0.07, POWISLE_IRON, false)
		_beam(Vector3(a.x, ga + 0.95, a.y), Vector3(b.x, gb + 0.95, b.y), 0.07, POWISLE_IRON, false)
	# Setts at 36 degrees are not a road: the north slope stops a car at its foot, at the hedge along its top
	# and at the railing down its end.
	var foot: float = at.call(u1 + 0.4, -12.0)
	_bs_face(_w(u1 + 0.05, -POWISLE_SLOPE_V), _w(u1 + 0.05, -hv), foot - 0.5, foot + 1.1, foot + 1.1)
	_bs_face(_w(u0 - 0.1, -POWISLE_SLOPE_V), _w(u0 - 0.1, -hv), _g - 1.0, _g + 1.0, _g + 1.0)
	_bs_face(_w(u0 - 0.1, -POWISLE_SLOPE_V), _w(u1 + 0.05, -POWISLE_SLOPE_V), foot - 0.5, _g + 1.0, foot + 1.1)
	# The corner slope by the metro the same way: along the water, across its far end and along the lawn above it.
	var edge := [Vector2(POWISLE_BASE_U, hv + 0.05), Vector2(POWISLE_SLOPE_U + 0.1, hv + 0.05), Vector2(POWISLE_SLOPE_U + 0.1, POWISLE_CORNER_V + 0.1),
			Vector2(3.2, POWISLE_CORNER_V - 0.2), Vector2(-1.7, 7.9)]
	for k in edge.size() - 1:
		var p: Vector2 = edge[k]
		var q: Vector2 = edge[k + 1]
		_bs_face(_w(p.x, p.y), _w(q.x, q.y), foot - 0.5, at.call(p.x, p.y) + 1.1, at.call(q.x, q.y) + 1.1)
	# Low stone blocks where the slopes meet the wall.
	for s: float in [-1.0, 1.0]:
		for e: Array in [[-1.3, 0.0, 0.05], [0.0, 1.2, 0.95], [1.2, 2.9, 1.85]]:
			_lbox((e[0] + e[1]) * 0.5, s * 5.32, (e[1] - e[0]) * 0.5, 0.3, _g - 3.3, _g - float(e[2]), POWISLE_SAND_LO, M_STONE, POWISLE_SAND)
	# The bronze plaque with the Virtuti Militari on its granite block on the paving behind her.
	_lbox(POWISLE_BASIN_U0 - 4.6, -1.6, 0.44, 0.7, _g - 0.1, _g + 0.3, POWISLE_GRANITE, M_STONE, POWISLE_GRANITE.lightened(0.08))
	_lbox(POWISLE_BASIN_U0 - 4.6, -1.6, 0.36, 0.6, _g + 0.28, _g + 0.35, POWISLE_BRONZE_LO, M_STONE, POWISLE_BRONZE)


## Setts laid on the ground over a local box: rows across the slope of uneven stones in close greys and browns.
func _powisle_setts(u0: float, u1: float, v0: float, v1: float) -> void:
	var rows := maxi(1, roundi((u1 - u0) / 0.42))
	for i in rows:
		var ua := lerpf(u0, u1, float(i) / rows)
		var ub := lerpf(u0, u1, float(i + 1) / rows)
		var v := v0
		var k := i * 5
		while v < v1 - 0.05:
			var w := minf([0.52, 0.66, 0.44, 0.58, 0.7][k % 5] - (0.26 if i % 2 == 1 and v == v0 else 0.0), v1 - v)
			if v1 - v - w < 0.3:
				w = v1 - v
			_sett(ua, ub, v, v + w, 0.06, POWISLE_SETTS[(k * 37 + i * 101) % 17 % 4])
			v += w
			k += 1


## One flat stone on the ground over a local box, `up` m over it.
func _sett(u0: float, u1: float, v0: float, v1: float, up: float, col: Color) -> void:
	var q: Array[Vector3] = []
	for uv: Vector2 in [Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1), Vector2(u0, v1)]:
		var p := _w(uv.x, uv.y)
		q.append(Vector3(p.x, map.terrain_height(p.x, p.y) + up, p.y))
	var n := (q[1] - q[0]).cross(q[3] - q[0]).normalized()
	_quad(q[0], q[1], q[2], q[3], n if n.y > 0.0 else -n, col)


## A round body through `rings` ([centre, half width across, half depth along], the axes `x` and `z` level with the
## ground): `sides` flat facets between each two rings, the last ring closed. For the bronze, which square beams
## made a robot of.
func _loft(rings: Array, x: Vector3, z: Vector3, sides: int, col: Color) -> void:
	for r in rings.size() - 1:
		var p: Array = rings[r]
		var q: Array = rings[r + 1]
		for k in sides:
			var a0 := TAU * k / sides
			var a1 := TAU * (k + 1) / sides
			var d0 := x * cos(a0)
			var e0 := z * sin(a0)
			var d1 := x * cos(a1)
			var e1 := z * sin(a1)
			var a: Vector3 = p[0] + d0 * p[1] + e0 * p[2]
			var b: Vector3 = p[0] + d1 * p[1] + e1 * p[2]
			var c: Vector3 = q[0] + d1 * q[1] + e1 * q[2]
			var d: Vector3 = q[0] + d0 * q[1] + e0 * q[2]
			var n := (c - a).cross(d - b)
			if n.length_squared() < 1e-9:
				continue
			n = n.normalized()
			if n.dot((a + b + c + d) * 0.25 - (p[0] + q[0]) * 0.5) < 0.0:
				n = -n
			_quad(a, b, c, d, n, col)
	var last: Array = rings[-1]
	for k in range(1, sides - 1):
		var ang := [0.0, TAU * k / sides, TAU * (k + 1) / sides]
		var v: Array[Vector3] = []
		for t: float in ang:
			v.append(last[0] + x * cos(t) * last[1] + z * sin(t) * last[2])
		_tri(v[0], v[1], v[2], Vector3.UP, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


## The bronze, 2.75 m as cast with its wave base, drawn 1.15 times so she reads from the camera. She kneels upright
## on her scaled tail and looks along the river to Most Świętokrzyski (north-west), the tail curling up behind her
## into a fluke; the round shield on her left arm faces the square, the right arm is up with the fist by her head
## and the broad sword level over it, pointing back. Measured on a side photo from the square (2019): `f` metres
## forward, `l` to her left, `h` over the pedestal.
func _syrenka_powisle_figure(at: Vector2, y: float) -> void:
	var k := 1.15
	var fw := -Vector3(_b.x, 0.0, _b.y)
	var lf := -Vector3(_a.x, 0.0, _a.y)
	var o := Vector3(at.x, y, at.y)
	var pt := func(f: float, l: float, h: float) -> Vector3:
		return o + (fw * f + lf * l + Vector3.UP * h) * k
	var ring := func(f: float, l: float, h: float, side: float, deep: float) -> Array:
		return [pt.call(f, l, h), side * k, deep * k]
	var bz := POWISLE_BRONZE
	var lo := POWISLE_BRONZE_LO
	var hi := POWISLE_BRONZE_HI
	_mode = M_STATUE_LIT
	# The wave base: a slab, the swell over it.
	_prism(PackedVector2Array([_syr_plan(pt.call(0.86, -0.5, 0)), _syr_plan(pt.call(0.86, 0.5, 0)), _syr_plan(pt.call(-0.92, 0.5, 0)), _syr_plan(pt.call(-0.92, -0.5, 0))]),
			y, y + 0.16 * k, lo, bz)
	_loft([ring.call(-0.03, 0.0, 0.14, 0.46, 0.84), ring.call(0.0, 0.0, 0.3, 0.38, 0.7), ring.call(0.02, 0.0, 0.36, 0.2, 0.4)], lf, fw, 8, lo)
	# The scaled tail she kneels on: wide at the knees, narrowing up to the hips.
	_loft([ring.call(0.12, 0.0, 0.2, 0.36, 0.52), ring.call(0.16, 0.0, 0.5, 0.35, 0.44), ring.call(0.13, 0.0, 0.88, 0.34, 0.37),
			ring.call(0.06, 0.0, 0.98, 0.29, 0.28), ring.call(0.05, 0.0, 1.12, 0.29, 0.25), ring.call(0.03, 0.0, 1.24, 0.27, 0.22)], lf, fw, 8, bz)
	for s in 4:
		var h := 0.42 + 0.17 * s
		_beam(pt.call(0.62 - 0.1 * s, -0.2, h), pt.call(0.62 - 0.1 * s, 0.2, h - 0.04), 0.05 * k, hi, false, M_STATUE_LIT)
	# Hips, waist, chest, shoulders.
	_loft([ring.call(0.03, 0.0, 1.22, 0.27, 0.22), ring.call(0.04, 0.0, 1.45, 0.205, 0.16), ring.call(0.06, 0.0, 1.66, 0.2, 0.16),
			ring.call(0.06, 0.0, 1.86, 0.24, 0.17), ring.call(0.03, 0.0, 2.02, 0.23, 0.12), ring.call(0.02, 0.0, 2.08, 0.1, 0.08)], lf, fw, 8, bz.lightened(0.05))
	for s: float in [-0.1, 0.1]:
		_loft([ring.call(0.17, s, 1.66, 0.07, 0.05), ring.call(0.2, s, 1.74, 0.09, 0.09), ring.call(0.16, s, 1.84, 0.06, 0.05)], lf, fw, 6, hi.darkened(0.08))
	# Neck and head, the hair swept back into a knot.
	_loft([ring.call(0.02, 0.0, 2.04, 0.07, 0.07), ring.call(0.02, 0.0, 2.16, 0.065, 0.065)], lf, fw, 6, bz)
	_loft([ring.call(0.04, 0.0, 2.13, 0.06, 0.08), ring.call(0.04, 0.0, 2.24, 0.1, 0.12), ring.call(0.02, 0.0, 2.38, 0.11, 0.13), ring.call(0.0, 0.0, 2.47, 0.06, 0.08)], lf, fw, 8, hi)
	_loft([ring.call(-0.05, 0.0, 2.2, 0.1, 0.09), ring.call(-0.05, 0.0, 2.36, 0.12, 0.12), ring.call(-0.03, 0.0, 2.5, 0.08, 0.1)], lf, fw, 6, lo)
	_beam(pt.call(-0.14, 0.0, 2.2), pt.call(-0.24, 0.0, 2.24), 0.12 * k, lo, false, M_STATUE_LIT)
	# The tail behind: one thick stem off the hips that fills the bronze to her thighs, up into a blunt ridged fan.
	_loft([ring.call(-0.36, 0.0, 0.14, 0.34, 0.5), ring.call(-0.42, 0.0, 0.42, 0.31, 0.45), ring.call(-0.52, 0.0, 0.68, 0.27, 0.36),
			ring.call(-0.64, 0.0, 0.9, 0.21, 0.24), ring.call(-0.7, 0.0, 1.08, 0.15, 0.16), ring.call(-0.7, 0.0, 1.2, 0.09, 0.12)], lf, fw, 8, bz)
	for s in 3:
		_beam(pt.call(-0.83 - 0.04 * s, -0.16, 0.42 + 0.2 * s), pt.call(-0.83 - 0.04 * s, 0.16, 0.42 + 0.2 * s), 0.05 * k, hi, false, M_STATUE_LIT)
	var root: Vector3 = pt.call(-0.7, 0.0, 1.08)
	var fan: Array[Vector2] = [Vector2(-1.02, 1.3), Vector2(-0.92, 1.47), Vector2(-0.72, 1.54), Vector2(-0.52, 1.48), Vector2(-0.4, 1.32)]
	for i in fan.size() - 1:
		var p: Vector3 = pt.call(fan[i].x, 0.0, fan[i].y)
		var q: Vector3 = pt.call(fan[i + 1].x, 0.0, fan[i + 1].y)
		for s: float in [-1.0, 1.0]:
			var off := lf * s * 0.06 * k
			_tri(root + off, p + off * 0.5, q + off * 0.5, lf * s, bz if i % 2 == 0 else hi, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
		_beam(p, q, 0.07 * k, hi, false, M_STATUE_LIT)
		if i > 0:
			_beam(root, p, 0.08 * k, lo, false, M_STATUE_LIT)
	# The right arm: out and forward to the elbow, back to the fist by her head; the sword over it.
	var elbow: Vector3 = pt.call(0.36, -0.36, 2.24)
	var fist: Vector3 = pt.call(0.1, -0.2, 2.64)
	_beam(pt.call(0.04, -0.22, 1.97), elbow, 0.13 * k, bz.lightened(0.05), false, M_STATUE_LIT)
	_beam(elbow, fist, 0.11 * k, bz.lightened(0.05), false, M_STATUE_LIT)
	_beam(pt.call(0.18, -0.2, 2.67), pt.call(-0.05, -0.2, 2.65), 0.06 * k, lo, false, M_STATUE_LIT)
	_beam(pt.call(-0.02, -0.28, 2.65), pt.call(-0.02, -0.12, 2.65), 0.07 * k, hi, false, M_STATUE_LIT)
	var blade: Array[Vector3] = [pt.call(-0.02, -0.2, 2.71), pt.call(-0.88, -0.2, 2.58), pt.call(-1.02, -0.2, 2.445), pt.call(-0.02, -0.2, 2.595)]
	for s: float in [-1.0, 1.0]:
		var off := lf * s * 0.02 * k
		_quad(blade[0] + off, blade[1] + off, blade[2] + off, blade[3] + off, lf * s, hi)
	_quad(blade[0] - lf * 0.023, blade[1] - lf * 0.023, blade[1] + lf * 0.023, blade[0] + lf * 0.023, Vector3.UP, hi.lightened(0.1))
	# The left arm bent under the shield; the shield's domed face to the square.
	_beam(pt.call(0.04, 0.22, 1.97), pt.call(0.1, 0.36, 1.66), 0.13 * k, bz, false, M_STATUE_LIT)
	_beam(pt.call(0.1, 0.36, 1.66), pt.call(0.24, 0.3, 1.7), 0.11 * k, bz, false, M_STATUE_LIT)
	var c: Vector3 = pt.call(0.1, 0.44, 1.6)
	var out := (lf + fw * 0.25).normalized()
	var across := Vector3.UP.cross(out).normalized()
	_shield(c, out, across, 0.42 * k, bz, hi, lo)


## A round domed shield at `c` facing `out`: a rim, a cone-shallow face, a boss, and its flat back.
func _shield(c: Vector3, out: Vector3, across: Vector3, r: float, face: Color, rim: Color, back: Color) -> void:
	var n := 14
	for k in n:
		var d0 := across * cos(TAU * k / n) + Vector3.UP * sin(TAU * k / n)
		var d1 := across * cos(TAU * (k + 1) / n) + Vector3.UP * sin(TAU * (k + 1) / n)
		var m := (d0 + d1).normalized()
		var none := Vector2(-1, -1)
		_quad(c + d0 * r, c + d1 * r, c + d1 * r * 0.86 + out * 0.05, c + d0 * r * 0.86 + out * 0.05, (out + m * 0.5).normalized(), rim)
		_quad(c + d0 * r * 0.86 + out * 0.05, c + d1 * r * 0.86 + out * 0.05, c + d1 * r * 0.24 + out * 0.11, c + d0 * r * 0.24 + out * 0.11, (out + m * 0.12).normalized(), face)
		_tri(c + d0 * r * 0.24 + out * 0.11, c + d1 * r * 0.24 + out * 0.11, c + out * 0.16, out, rim, none, none, none, -1.0)
		_tri(c + d0 * r, c + d1 * r, c - out * 0.02, -out, back, none, none, none, -1.0)


static func _syr_plan(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


## A sheet laid on the ground over the local box u0..u1 x v0..v1, `lift` m over it, in 1 m cells:
## `col`, every other cell's shade `chk` darker (setts) and, when `rows` > 0, a lighter joint
## line along v every `rows` of a cell. Not solid, not in the roof grid (the caller sets _no_roof).
func _drape(u0: float, u1: float, v0: float, v1: float, lift: float, col: Color, cell: float, chk: float) -> void:
	var nu := maxi(1, ceili(absf(u1 - u0) / cell))
	var nv := maxi(1, ceili(absf(v1 - v0) / cell))
	var keep := _mode
	_mode = M_STONE
	for i in nu:
		for j in nv:
			var ua := lerpf(u0, u1, float(i) / nu)
			var ub := lerpf(u0, u1, float(i + 1) / nu)
			var va := lerpf(v0, v1, float(j) / nv)
			var vb := lerpf(v0, v1, float(j + 1) / nv)
			var q: Array[Vector3] = []
			for uv: Vector2 in [Vector2(ua, va), Vector2(ub, va), Vector2(ub, vb), Vector2(ua, vb)]:
				var p := _w(uv.x, uv.y)
				q.append(Vector3(p.x, map.terrain_height(p.x, p.y) + lift, p.y))
			var shade := col if (i + j) % 2 == 0 else col.darkened(chk)
			var n := (q[1] - q[0]).cross(q[3] - q[0]).normalized()
			if n.y < 0.0:
				n = -n
			_quad(q[0], q[1], q[2], q[3], n, shade)
	_mode = keep


## A mapped outline's long axis: the local frame (_o centre, _a along the long side, _b across)
## and the half sizes (x along, y across), from its principal axis, so a rotated strip builds
## square to itself.
func _long_frame(poly: PackedVector2Array) -> Vector2:
	var c := _centre(poly)
	var best := 0.0
	var dir := Vector2.RIGHT
	for i in poly.size():
		var e := poly[(i + 1) % poly.size()] - poly[i]
		if e.length() > best:
			best = e.length()
			dir = e.normalized()
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	var perp := Vector2(-dir.y, dir.x)
	for q in poly:
		var d := q - c
		lo = Vector2(minf(lo.x, d.dot(dir)), minf(lo.y, d.dot(perp)))
		hi = Vector2(maxf(hi.x, d.dot(dir)), maxf(hi.y, d.dot(perp)))
	_o = c + dir * (lo.x + hi.x) * 0.5 + perp * (lo.y + hi.y) * 0.5
	_a = dir
	_b = perp
	return (hi - lo) * 0.5


## Dworzec Wodny: the Vistula's water station, a low glass-and-timber pavilion on its landing
## stage. The mapped outline (about 40 x 11 m) is the stage: a timber deck on a dark skirt, the
## glass hall on it with timber ends, posts along the water side, a flat timber-edged roof that
## overhangs, a railing round the open deck.
func _build_dworzec_wodny(site: Dictionary) -> void:
	var poly: PackedVector2Array = site["zone"][0]
	_g = _ground_under(poly)
	var g := _g
	var none := Color(0, 0, 0, 0)
	var half := _long_frame(poly)
	var hu := half.x - 0.3
	var hv := half.y - 0.3
	_mode = M_STONE
	_prism(poly, g - 1.5, g + 0.5, Color("#4c5559"), BOAT_TIMBER, M_STONE, M_STONE)
	# The hall, a little off the middle towards the land (+v): glass between timber ends.
	var hall_u := hu - 4.5
	_lbox(0.0, 0.6, hall_u - 0.6, hv - 3.2, g + 0.5, g + 3.5, BOAT_GLASS, M_PAVILION, none)
	for s in [-1.0, 1.0]:
		_lbox(s * (hall_u - 0.3), 0.6, 0.35, hv - 3.1, g + 0.5, g + 3.55, BOAT_TIMBER, M_STONE, BOAT_TIMBER_HI)
	# The posts of the waterside front (-v) and the mullions of the hall.
	for k in 7:
		var u := lerpf(-hall_u + 0.6, hall_u - 0.6, k / 6.0)
		_lbox(u, -hv + 2.6, 0.12, 0.12, g + 0.5, g + 3.55, BOAT_TIMBER_HI, M_STONE, none)
	# The flat roof, overhanging to the water, a timber fascia, a dark membrane.
	_lbox(0.0, -0.4, hall_u + 1.2, hv - 1.4, g + 3.5, g + 3.85, BOAT_TIMBER, M_STONE, Color("#808a89"))
	# The deck's railing round its open edge (the water side and both ends), a post every 4 m.
	for s in [-1.0, 1.0]:
		_lbox(s * (hu - 0.15), 0.0, 0.05, hv, g + 0.5, g + 1.2, Color("#c9ccc9"), M_STONE, none)
	_lbox(0.0, -hv + 0.15, hu, 0.05, g + 0.5, g + 1.2, Color("#c9ccc9"), M_STONE, none)
	for k in 9:
		_lbox(lerpf(-hu, hu, k / 8.0), -hv + 0.15, 0.06, 0.06, g + 0.5, g + 1.25, BOAT_TIMBER_HI, M_STONE, none)
	_collide(poly)


# --- Most Świętokrzyski (the landmarks loop, the user's ask 2026-10-31) --------------------------

## The cable-stayed bridge (2000), measured 2026-12-22 on the 3D view and photos (spec
## docs/landmarks/specs/swieto.md): a concrete pylon on the Praga bank whose two legs stand astride
## the road, just outside its railings, lean in and meet at 35 m; over that two upright arms with
## the dark steel core that holds the stays between them. The stays are 48, in two planes: 12 a
## side over the river and 12 a side back to Praga, each landing behind the road's railing. The
## decks are map_builder's; the deck's height along the axis is its profile from the bake (a
## parabola through its crown, within about a metre). The site is the strip under the stays, so
## every sector they cross builds them.
const SWIETO_PYLON := Vector2(755.0, -910.9)   # the axis between the legs, where the deck widens
const SWIETO_WEST := Vector2(-0.8142, 0.5806)  # along the deck, towards the Old Town bank
const SWIETO_TOP := 63.5                       # the arms' top (map y)
const SWIETO_CORE_TOP := 66.2                  # the steel core stands out over them
const SWIETO_BEND := 35.0                      # where the legs meet and turn upright
## Half the distance between the leg axes: at the deck, and from the bend up.
const SWIETO_FOOT_T := 11.25
const SWIETO_ARM_T := 1.95
const SWIETO_RAIL_T := 9.9                     # the stays' anchors, behind the railing at 9.5 m
const SWIETO_SPAN := 14.6                      # the first stay from the pylon, and the next ones' step
const SWIETO_STEP := 12.4
const SWIETO_GREY := Color("#cfcdc6")
const SWIETO_CORE := Color("#2c2f36")
const SWIETO_SHELTER_T := 16.6                 # the shelters on the footways' bulges
const SWIETO_SHELTER := Color("#6b7078")
const SWIETO_STAY := Color("#e6eaee")
## The legs' uplight starts at the deck and the stays fade toward their crowded pylon anchors.
## The material fractions select profiles in building.gdshader. check_deck_surface syncs its copy.
const SWIETO_PYLON_PARAM := 0.375
const SWIETO_STAY_PARAM := 0.75
const SWIETO_PYLON_MODE := M_STONE + SWIETO_PYLON_PARAM
const SWIETO_STAY_MODE := M_MEMBRANE + SWIETO_STAY_PARAM
const SWIETO_MARKER := Color("#c12420")


func _find_swieto() -> void:
	_o = SWIETO_PYLON
	_a = SWIETO_WEST
	_b = Vector2(-_a.y, _a.x)
	_add_site("swieto", [_rect(1.0, 0.0, 156.0, 14.0)])


## The deck's top on the axis at `s` metres west of the pylon.
func _swieto_deck(s: float) -> float:
	return -7.89 - 0.00007 * (s - 93.5) * (s - 93.5)


## The leg axis' distance from the bridge's axis at height y.
func _swieto_leg_t(y: float) -> float:
	return lerpf(SWIETO_FOOT_T, SWIETO_ARM_T, minf((y - _swieto_deck(0.0)) / (SWIETO_BEND - _swieto_deck(0.0)), 1.0))


## A leg's cross-section at height y: x half along the deck, y half across it.
func _swieto_leg_half(y: float) -> Vector2:
	var deck := _swieto_deck(0.0)
	if y < SWIETO_BEND:
		return Vector2(2.3, 1.0).lerp(Vector2(1.9, 0.92), (y - deck) / (SWIETO_BEND - deck))
	return Vector2(1.9, 0.92).lerp(Vector2(1.7, 0.85), (y - SWIETO_BEND) / (SWIETO_TOP - SWIETO_BEND))


## One stretch of a leg on `side` (+1 or -1) of the road, its four faces lit by the pylon's profile:
## the shader reads metres over the deck, the pylon's whole height, and a face's width as 7.2 m
## (long) or 2.3 m (narrow), so a face of any width spans that much of it.
func _swieto_leg(side: float, y0: float, y1: float) -> void:
	var rings: Array[PackedVector2Array] = []
	for y: float in [y0, y1]:
		var h := _swieto_leg_half(y)
		rings.append(_rect(0.0, side * _swieto_leg_t(y), h.x, h.y))
	var deck := _swieto_deck(0.0)
	var c := _centre(rings[0])
	for i in 4:
		var k := (i + 1) % 4
		var out := (rings[0][i] + rings[0][k]) * 0.5 - c
		var p0 := Vector3(rings[0][i].x, y0, rings[0][i].y)
		var p1 := Vector3(rings[0][k].x, y0, rings[0][k].y)
		var p2 := Vector3(rings[1][k].x, y1, rings[1][k].y)
		var p3 := Vector3(rings[1][i].x, y1, rings[1][i].y)
		var n := (p1 - p0).cross(p3 - p0).normalized()
		if Vector2(n.x, n.z).dot(out) < 0.0:
			n = -n
		var span := 2.3 if absf(out.normalized().dot(SWIETO_WEST)) > 0.5 else 7.2
		var h0 := y0 - deck
		var h1 := y1 - deck
		_quad(p0, p1, p2, p3, n, SWIETO_GREY, Vector2(0.0, h0), Vector2(span, h0), Vector2(span, h1),
				Vector2(0.0, h1), SWIETO_TOP - deck)


func _build_swieto(_site: Dictionary) -> void:
	_o = SWIETO_PYLON
	_a = SWIETO_WEST
	_b = Vector2(-_a.y, _a.x)
	var deck := _swieto_deck(0.0)
	var ground := INF
	for side: float in [-1.0, 1.0]:
		ground = minf(ground, _ground_under(_rect(0.0, side * 12.6, 2.5, 1.2)))
	_g = ground
	for side: float in [-1.0, 1.0]:
		# Under the deck the leg runs on outwards to the bank.
		var low := _swieto_leg_t(deck) + (deck - ground) * 0.215
		_mode = M_STONE
		_frustum(_rect(0.0, side * low, 2.5, 1.15), ground - 1.0, _rect(0.0, side * SWIETO_FOOT_T, 2.3, 1.0), deck, SWIETO_GREY)
		_mode = SWIETO_PYLON_MODE
		_swieto_leg(side, deck, SWIETO_BEND)
		_swieto_leg(side, SWIETO_BEND, SWIETO_TOP)
		_mode = M_STONE
		_cap(_rect(0.0, side * SWIETO_ARM_T, 1.7, 0.85), SWIETO_TOP, SWIETO_GREY.darkened(0.1))
		# Solid in slices, so the lean never reaches the lane: under the deck, beside a car or a
		# bus, then up to the bend.
		_collide_span(_rect(0.0, side * low, 2.5, 1.2), ground - 1.0, deck)
		for slice: Vector2 in [Vector2(0.0, 3.5), Vector2(3.5, 15.0), Vector2(15.0, 29.0), Vector2(29.0, SWIETO_BEND - deck)]:
			var t0 := _swieto_leg_t(deck + slice.x)
			var t1 := _swieto_leg_t(deck + slice.y)
			_collide_span(_rect(0.0, side * (t0 + t1) * 0.5, 2.3, 1.0 + (t0 - t1) * 0.5), deck + slice.x, deck + slice.y)
	# The tie beam between the feet, low over the bank.
	var tie := SWIETO_FOOT_T + (deck - ground) * 0.215 - 0.6
	_lbox(0.0, 0.0, 1.2, tie, ground - 0.5, ground + 1.6, SWIETO_GREY.darkened(0.08))
	_collide_span(_rect(0.0, 0.0, 1.2, tie), ground - 0.5, ground + 1.6)
	# The concrete web where the legs meet, a dark gantry under it, and the steel core over it.
	_lbox(0.0, 0.0, 1.3, 1.6, SWIETO_BEND - 2.4, 43.6, SWIETO_GREY.darkened(0.06))
	_lbox(0.0, 0.0, 1.75, 1.35, SWIETO_BEND - 2.95, SWIETO_BEND - 2.5, SWIETO_CORE)
	_lbox(0.0, 0.0, 1.5, 0.95, 43.5, SWIETO_CORE_TOP, SWIETO_CORE)
	_collide_span(_rect(0.0, 0.0, 1.9, SWIETO_ARM_T + 0.9), SWIETO_BEND - 2.4, SWIETO_CORE_TOP)
	# A deeper red makes the aviation light's bloom smaller at night.
	_prism(_circle(SWIETO_PYLON, 0.35, 6), SWIETO_CORE_TOP, SWIETO_CORE_TOP + 0.6, SWIETO_MARKER, SWIETO_MARKER, M_LAMP, M_LAMP)
	# The stays: 12 a fan, from the arms' end faces (60 m down to 39 m) to white anchor housings
	# behind the road's railings. The two last ones back to Praga share the anchor pier.
	for way: float in [1.0, -1.0]:
		for side: float in [-1.0, 1.0]:
			for k in 12:
				var s := way * (SWIETO_SPAN + SWIETO_STEP * k)
				if way < 0.0 and k > 9:
					s = -(SWIETO_SPAN + SWIETO_STEP * 9.0 + 3.6 * (k - 9))
				var land := _w(s, side * SWIETO_RAIL_T)
				var from := _w(way * 1.7, side * SWIETO_ARM_T)
				var foot := Vector3(land.x, _swieto_deck(s) + 0.1, land.y)
				var head := Vector3(from.x, 38.8 + 1.92 * k, from.y)
				_beam(head, foot, 0.2, SWIETO_STAY, false, SWIETO_STAY_MODE, true)
				_beam(foot + (head - foot).normalized() * 2.6, foot, 0.5, SWIETO_STAY, false, M_STONE)
	# A steel shelter on each widened footway: one post under two roof wings that rise outwards.
	for side: float in [-1.0, 1.0]:
		var at := _w(-1.5, side * SWIETO_SHELTER_T)
		_prism(_circle(at, 0.14, 4), deck - 0.2, deck + 2.9, SWIETO_CORE, SWIETO_CORE, M_STONE, M_STONE)
		for wing: float in [-1.0, 1.0]:
			var root: Array[Vector2] = [_w(-1.5, side * SWIETO_SHELTER_T - 1.3), _w(-1.5, side * SWIETO_SHELTER_T + 1.3)]
			var tip: Array[Vector2] = [_w(-1.5 + wing * 2.4, side * SWIETO_SHELTER_T - 1.3), _w(-1.5 + wing * 2.4, side * SWIETO_SHELTER_T + 1.3)]
			var q: Array[Vector3] = [Vector3(root[0].x, deck + 2.9, root[0].y), Vector3(root[1].x, deck + 2.9, root[1].y),
					Vector3(tip[1].x, deck + 3.6, tip[1].y), Vector3(tip[0].x, deck + 3.6, tip[0].y)]
			var up := (q[1] - q[0]).cross(q[3] - q[0]).normalized()
			up = up if up.y > 0.0 else -up
			_mode = M_STONE
			_quad(q[0], q[1], q[2], q[3], up, SWIETO_SHELTER)
			_quad(q[0] - up * 0.12, q[1] - up * 0.12, q[2] - up * 0.12, q[3] - up * 0.12, -up, SWIETO_CORE)


# --- Most Poniatowskiego's towers ---------------------------------------------------------------

## The river gate rises out of grey granite. The nearly white stone, dark iron and flat grey roof
## are the three values that separate its silhouette in the 2026 street views and photos 11, 24–27.
const PT_CREAM := PAL_WHITE_STONE
const PT_SHADE := Color("#cbc4b2")
const PT_BASE := Color("#85827d")
const PT_GLASS := Color("#3a3329")
const PT_ROOF := Color("#807e75")
const PT_DOOR := Color("#6e3b2c")
const PT_AMBER := Color("#ad692d")
const PT_STAIR := Color("#885528")
const PT_LAMP := Color("#ffe090")
const PT_BODY := 2.86
var _pt_id := ""
## The shaft's collision half size and the offset of its centre from the seat. C10 mirrors the
## envelope even though the visible tower above the granite foot is slimmer.
const PT_SHAFT := 3.5
const PT_SHAFT_U := 0.5
const PT_SHAFT_V := 3.5
## Stair nose centres and radii in the fixed seat frames, measured on the GUGiK orthos.
## The straight sides run back to the pavilion. Check_roads.py C10 uses the same outline.
const PT_STAIR_W := Vector3(3.10, 8.03, 3.04)
const PT_STAIR_E := Vector3(4.75, 8.88, 2.98)
const PT_STAIR_WN := Vector3(2.80, 7.85, 2.95)
const PT_STAIR_EN := Vector3(4.63, 7.86, 2.98)
const PT_LAMP_BASE := 0.34
const PT_VAULT := Color("#555049")


func _build_towers(site: Dictionary) -> void:
	kit_lights_reset("poniatowski")
	kit_night("public_dark")
	var seats: Array = site.get("towers", [])
	var count: int = seats.size() if not seats.is_empty() else (site["zone"] as Array).size()
	var cs: Array[Vector2] = []
	var axes: Array[Vector2] = []
	var hus: Array[float] = []
	var hvs: Array[float] = []
	var gs: Array[float] = []
	var decks: Array[float] = []
	for n in count:
		if not seats.is_empty():
			# Loop 3b (R7): the bake's seat.
			var t: Dictionary = seats[n]
			cs.append(Vector2(float(t["c"][0]), float(t["c"][1])))
			axes.append(Vector2(float(t["a"][0]), float(t["a"][1])))
			hus.append(float(t["hu"]))
			hvs.append(float(t["hv"]))
			gs.append(float(t["base"]))
			decks.append(float(t["deck"]))
			continue
		var poly: PackedVector2Array = Geometry2D.offset_polygon(site["zone"][n], -3.0)[0]
		var c := _centre(poly)
		var best := 0.0
		var ax := Vector2.RIGHT
		for i in poly.size():
			var e := poly[(i + 1) % poly.size()] - poly[i]
			if e.length() > best:
				best = e.length()
				ax = e.normalized()
		var hu := 0.0
		var hv := 0.0
		for q in poly:
			hu = maxf(hu, absf((q - c).dot(ax)))
			hv = maxf(hv, absf((q - c).dot(Vector2(-ax.y, ax.x))))
		var deck: float = map.terrain_height(c.x, c.y)
		for d in [Vector2(14, 0), Vector2(-14, 0), Vector2(0, 14), Vector2(0, -14)]:
			deck = maxf(deck, map.ground_height(c.x + d.x, c.y + d.y))
		cs.append(c)
		axes.append(ax)
		hus.append(minf(hu, 8.0))
		hvs.append(minf(hv, 3.0))
		gs.append(map.terrain_height(c.x, c.y))
		decks.append(deck)
	var mid := Vector2.ZERO
	for c in cs:
		mid += c / maxf(cs.size(), 1)
	for n in count:
		var c: Vector2 = cs[n]
		# The frame: +u towards the land, +v out away from the deck (from the pair's middle).
		var pair := c
		var near := INF
		for m in count:
			if m != n and cs[m].distance_to(c) < near:
				near = cs[m].distance_to(c)
				pair = (cs[m] + c) * 0.5
		_a = axes[n] * (1.0 if (c - mid).dot(axes[n]) > 0.0 else -1.0)
		_b = Vector2(-_a.y, _a.x)
		if (c - pair).dot(_b) < 0.0:
			_b = -_b
		_o = c
		_g = gs[n]
		var south := c.y > pair.y
		var west := c.x < mid.x
		_pt_id = ("W" if west else "E") + ("S" if south else "N")
		_pt_group(hus[n], hvs[n], gs[n], decks[n], south, west)


## One group in the seat frame: u goes landwards and v away from the walk. The granite foot
## keeps the baked collision envelope while the upper shaft pulls in to the photo's proportions.
func _pt_group(hu: float, hv: float, g: float, d: float, south: bool, west: bool) -> void:
	var origin := _o
	var land := _a
	var outer := _b
	var shaft := _w(hu + PT_SHAFT_U, -hv + PT_SHAFT_V)
	var pavilion := _rect(0.0, 0.0, hu + 0.30, hv + 0.30)
	var foot := _rect(hu + PT_SHAFT_U, -hv + PT_SHAFT_V, PT_SHAFT + 0.30, PT_SHAFT + 0.30)
	_flood = false
	var granite := _rect(hu + PT_SHAFT_U, -hv + PT_SHAFT_V, PT_SHAFT + 0.20, PT_SHAFT + 0.20)
	_pt_plinth(granite, shaft, g, d - 0.04, land, outer)
	_pt_plinth(pavilion, origin, g, d - 0.08, Vector2.ZERO, Vector2.ZERO)
	_o = origin
	_a = land
	_b = outer
	var end := hu + PT_SHAFT_U - PT_BODY + 0.06
	_pt_pavilion(kit_ccw(_rect((end - hu) * 0.5, 0.0, (end + hu) * 0.5, hv)), land, outer, d)
	_pt_shaft(shaft, land, outer, d, west and not south, south or not west)
	_o = origin
	_a = land
	_b = outer
	_face = 0.0
	_flood = false
	kit_flood_wall(0.0)
	var nose := PT_STAIR_W if west else PT_STAIR_E
	if not south:
		nose = PT_STAIR_WN if west else PT_STAIR_EN
	var drum := _pt_drum(hu, hv, g, d, nose, south or not west, not south)
	_o = origin
	_a = land
	_b = outer
	_collide_span(drum, g - 1.0, d + (3.0 if south else 1.2))
	_collide_span(_rect(0.0, 0.0, hu + 0.6, hv + 0.6), g - 1.0, d + 6.0)
	_collide_span(foot, g - 1.0, d + 6.0)


## The dark stone meets the ground, with coursing on the exposed faces. The lower shaft doorways
## belong to the granite stage. Keeping their heads below the deck lets the shaft read separately.
func _pt_plinth(ring: PackedVector2Array, centre: Vector2, g: float, top: float,
		land: Vector2, outer: Vector2) -> void:
	var plan := kit_ccw(ring)
	_prism(plan, g - 0.5, top, PT_BASE, PT_BASE, M_STONE, M_STONE)
	for f in plan.size():
		var a := plan[f]
		var b := plan[(f + 1) % plan.size()]
		var out := ((a + b) * 0.5 - centre).normalized()
		var w := kit_front_out(a, b, out)
		kit_bands(0.15, w - 0.15, g, top - 0.20, 1.36, PT_BASE, true)
		if out.dot(land) > 0.9 or out.dot(outer) > 0.9:
			kit_face(0.07)
			kit_door(w * 0.5, g, 3.4, 1.04, PT_BASE.lightened(0.24), PAL_DARK_DOOR, true)


## Photo rhythm from the river end: blind corner bay, then three arches. The walk and outer
## openings have different sills and backs, leaving the walk-side arcade open into the hall.
func _pt_pavilion(ring: PackedVector2Array, land: Vector2, outer: Vector2, d: float) -> void:
	kit_flood(FLOOD_CREAM)
	kit_flood_wall(d + 6.65 - _g)
	kit_moulded_cornice_ring(ring, d + 5.25, 0.5, 0.24, PT_SHADE, PT_CREAM, PT_ROOF)
	_mode = M_STONE
	_cap(_ring_out(ring, -0.05), d + 5.75, PT_ROOF)
	_soffit(ring, d + 5.25, PT_VAULT)
	for f in ring.size():
		var a := ring[f]
		var b := ring[(f + 1) % ring.size()]
		var along := (b - a).normalized()
		var out := Vector2(along.y, -along.x)
		var w := kit_front_out(a, b, out)
		var river_first := _a.dot(land) > 0.0
		if absf(out.dot(outer)) > 0.9:
			_pt_arcade(w, d, out.dot(outer) > 0.0, river_first)
			kit_face(0.08)
			kit_scroll_crest(0.28, w - 0.28, d + 5.72, 5, 0.95, 0.33, PT_CREAM, PT_SHADE, 3)
		else:
			_kquad(0.0, w, d - 0.08, d + 5.25, 0.0, PT_CREAM)
			kit_face(0.08)
			if out.dot(land) < -0.9:
				kit_door(w * 0.5, d, 3.45, 0.72, PT_SHADE, PAL_DARK_DOOR, true)
				kit_silhouette([Vector2(0.30, d + 6.13), Vector2(w * 0.23, d + 6.25),
						Vector2(w * 0.37, d + 6.99), Vector2(w * 0.44, d + 7.19),
						Vector2(w * 0.56, d + 7.19), Vector2(w * 0.63, d + 6.99),
						Vector2(w * 0.77, d + 6.25), Vector2(w - 0.30, d + 6.13)],
						d + 5.72, 0.34, PT_CREAM, PT_SHADE)
				kit_finial_ball(w * 0.5, -0.08, d + 7.19, 0.24, PT_CREAM)
				for c: float in [0.30, w - 0.30]:
					_kbox(c - 0.18, c + 0.18, -0.34, 0.03, d + 5.72, d + 6.34, PT_SHADE)
					kit_finial_ball(c, -0.14, d + 6.34, 0.22, PT_CREAM)
			else:
				_kbox(0.33, w - 0.33, -0.29, 0.025, d + 5.72, d + 6.11, PT_CREAM)


## The outer loggia has two engaged columns between three leaded bays. Its backing is amber
## pavilion glass, set deeper than the diamond lattice. The walk arches keep their lower opening.
func _pt_arcade(w: float, d: float, glazed: bool, river_first: bool) -> void:
	kit_flat(6.0)  # Profile: public_dark
	var centres := kit_rhythm(0.30, w - 0.30, [0.82, 1.0, 1.0, 1.0] if river_first else [1.0, 1.0, 1.0, 0.82])
	var corner: float = centres.pop_front() if river_first else centres.pop_back()
	var rad := minf(0.98, w * 0.082)
	var sill := d + 1.05 if glazed else d
	var spring := d + (3.30 if glazed else 3.12)
	var depth := 0.34
	kit_arch_wall(centres, 0.0, w, spring, d + 5.25, rad, depth, PT_CREAM, PT_SHADE, 4, not glazed)
	_kquad(0.0, w, d - 0.08, sill, 0.0, PT_CREAM)
	var left := 0.0
	for c: float in centres:
		_kquad(left, c - rad, sill, spring, 0.0, PT_CREAM)
		kit_arch_jambs(c, rad, sill, spring, depth, PT_SHADE)
		kit_archivolt(c, spring, spring, rad, 0.15, 0.05, PT_SHADE, 4)
		_kbox(c - 0.12, c + 0.12, 0.035, 0.20, spring + rad - 0.04, spring + rad + 0.28, PT_SHADE)
		if glazed:
			kit_arch_glass(c, sill, spring, rad, -0.31, PT_GLASS, M_STONE if lights_out else M_PAVILION + 0.75)
			kit_arch_lattice(c, sill + 0.035, spring, rad - 0.025, 0.38, 1.06, 0.039, -0.24, PAL_IRON)
			kit_light("poniatowski/%s/lobby/outer" % _pt_id, c, sill, spring + rad, rad, -0.31, true)
		left = c + rad
	_kquad(left, w, sill, spring, 0.0, PT_CREAM)
	if glazed:
		# The back of the outer wall encloses the hall. Its shaded side faces the walk
		# across the full depth of the wing, behind the cut arcade and the leaded glass.
		_flood = false
		_ktrap(0.03, d - 0.04, d + 5.24, w - 0.03, d - 0.04, d + 5.24, -0.43, PT_VAULT, false)
		kit_flood(FLOOD_CREAM)
		kit_ledge(0.08, w - 0.08, d + 0.38, 0.21, PT_SHADE, 0.17)
		kit_ledge(0.12, w - 0.12, sill - 0.19, 0.16, PT_SHADE, 0.20)
		for i in 2:
			var col := (centres[i] + centres[i + 1]) * 0.5
			kit_column(col, 0.04, sill - 0.03, spring, PT_SHADE, 0.23, Order.CORINTHIAN)
	kit_round_window(_w(corner, 0.0), _a, _b, d + 1.30, d + 3.10, 0.39, PT_SHADE,
			PT_CREAM.darkened(0.22) if glazed else PT_GLASS, 0.11, M_STONE)


## The shaft has a slim square body, an inset bell stage and scrolled crests which hide the flat
## roof. A portal cuts through the documented west approach face, where it is seen from the walk.
func _pt_shaft(c: Vector2, land: Vector2, outer: Vector2, d: float, portal: bool, low_slit: bool) -> void:
	var r := PT_BODY
	var rb := 2.60
	var head := d + 15.73
	var roof := d + 18.45
	kit_front(c, c + land)
	var plan := kit_ccw(_rect(0.0, 0.0, r, r))
	var bell := kit_ccw(_rect(0.0, 0.0, rb, rb))
	kit_flood(FLOOD_WARM)
	kit_flood_wall(roof - _g)
	kit_moulded_cornice_ring(plan, d + 14.87, 0.86, 0.42, PT_SHADE, PT_CREAM, PT_ROOF, 0.36)
	var faces: Array = [[land, "land"], [-land, "river"], [outer, "out"], [-outer, "walk"]]
	for face: Array in faces:
		var out: Vector2 = face[0]
		var side: String = face[1]
		var along := Vector2(out.y, -out.x)
		var at := c + out * r
		var w := kit_front(at - along * r, at + along * r)
		kit_light("poniatowski/%s/flood/%s" % [_pt_id, side], r, d + 0.38, head, r, 0.0)
		if portal and side == "land":
			var spring := d + 3.35
			var hw := 0.84
			_kquad(0.0, r - hw, d, spring, 0.0, PT_CREAM)
			_kquad(r + hw, w, d, spring, 0.0, PT_CREAM)
			kit_arch_wall([r], 0.0, w, spring, d + 14.87, hw, 0.44, PT_CREAM, PT_SHADE)
			kit_arch_jambs(r, hw, d, spring, 0.44, PT_SHADE)
			kit_arch_glass(r, d + 0.02, spring, hw, -0.39, PT_GLASS)
			kit_arch_lattice(r, d + 0.04, spring, hw - 0.02, 0.36, 1.14, 0.05, -0.22, PAL_IRON)
			kit_archivolt(r, d, spring, hw + 0.02, 0.18, 0.06, PT_SHADE)
		else:
			_kquad(0.0, w, d - 0.04, d + 14.87, 0.0, PT_CREAM)
		kit_hex_oculus(r, d + 12.9, 0.23, PT_SHADE, PT_GLASS)
		if side == "river":
			# Above the wing, the riverward face shows a square-headed opening below the oculus.
			kit_slot_window(r, d + 7.55, d + 9.15, 0.45, PT_SHADE, PT_GLASS)
		else:
			var sill := d + 7.9
			var spring := d + 8.92
			kit_round_window(at, _a, _b, sill, spring, 0.26, PT_SHADE, PT_GLASS, 0.09, M_STONE)
			_pt_glow("stairwell", side, r, sill + 0.025, spring, 0.235, 0.127, PT_STAIR)
			if low_slit and side in ["out", "land"]:
				kit_round_window(at, _a, _b, d + 3.5, d + 4.45, 0.20, PT_SHADE, PT_GLASS, 0.08, M_STONE)
	# Carry the cream wash up the bell stage without an abrupt reduction at the belt.
	kit_flood(FLOOD_CREAM)
	kit_moulded_cornice_ring(bell, d + 18.02, 0.43, 0.52, PT_SHADE, PT_CREAM, PT_ROOF)
	_mode = M_STONE
	_cap(_ring_out(bell, -0.05), roof, PT_ROOF)
	for face: Array in faces:
		var out: Vector2 = face[0]
		var side: String = face[1]
		var along := Vector2(out.y, -out.x)
		var at := c + out * rb
		var w := kit_front(at - along * rb, at + along * rb)
		var centres: Array[float] = [rb - 1.32, rb, rb + 1.32]
		var sill := d + 16.0
		var spring := d + 17.39
		_kquad(0.0, w, head, sill, 0.0, PT_CREAM)
		kit_arch_wall(centres, 0.0, w, spring, d + 18.02, 0.36, 0.21, PT_CREAM, PT_SHADE)
		var left := 0.0
		for u: float in centres:
			_kquad(left, u - 0.36, sill, spring, 0.0, PT_CREAM)
			kit_arch_jambs(u, 0.36, sill, spring, 0.21, PT_SHADE)
			kit_arch_glass(u, sill, spring, 0.36, -0.18, PT_GLASS)
			_pt_glow("belfry", side, u, sill + 0.03, spring, 0.32, -0.14, PT_AMBER)
			left = u + 0.36
		_kquad(left, w, sill, spring, 0.0, PT_CREAM)
		kit_face(0.075)
		kit_scroll_crest(0.37, w - 0.37, roof - 0.04, 2, 0.94, 0.36, PT_CREAM, PT_SHADE)
	kit_front(c, c + land)
	var pos := rb - 0.09
	for u: float in [-pos, pos]:
		for v: float in [-pos, pos]:
			_kbox(u - 0.24, u + 0.24, v - 0.24, v + 0.24, roof - 0.08, roof + 0.98, PT_CREAM)
			kit_finial_ball(u, v, roof + 0.98, 0.27, PT_CREAM)
	# The wax-coloured lamp glass is the brightest accent. Iron keeps its own tone in the wash.
	_flood = false
	var y := d + 10.2
	var bracket := c - outer * r + land * (r - 0.33)
	kit_bracket_lantern(bracket, -outer, y, PT_LAMP, PT_LAMP_BASE)
	var lamp := _w(1.45, 0.0)
	kit_front_out(lamp - land, lamp + land, -outer)
	kit_light("poniatowski/%s/lantern/walk" % _pt_id, 1.0, y + PT_LAMP_BASE, y + 0.86, 0.19, 0.0)


## The warm apertures sit ahead of their dark daytime backing but behind the stone surround.
func _pt_glow(kind: String, side: String, u: float, sill: float, spring: float, hw: float, proud: float, col: Color) -> void:
	kit_light("poniatowski/%s/%s/%s" % [_pt_id, kind, side], u, sill, spring + hw, hw, proud, true)
	if not lights_out:
		kit_night_pane(u, sill, spring, hw, proud, col)


## A round-ended stair enclosure, with the flight and the side terrace visible from above.
## The two orthos show the flight on the riverward half and a deep shadow behind the curved coping.
func _pt_drum(hu: float, hv: float, g: float, d: float, nose: Vector3, door: bool, lamps: bool) -> PackedVector2Array:
	var r := nose.z
	var back := hv + 0.075
	var top := d - 1.23
	var landing := d - 4.09
	var ring := PackedVector2Array([_w(nose.x + r, back)])
	for k in 8:
		var t := PI * k / 7.0
		ring.append(_w(nose.x + cos(t) * r, nose.y + sin(t) * r))
	ring.append(_w(nose.x - r, back))
	_prism(ring, g - 0.5, top - 0.27, PT_CREAM, Color.TRANSPARENT, M_STONE, M_STONE)
	kit_moulded_cornice_ring(ring, top - 0.27, 0.27, 0.13, PT_SHADE, PT_CREAM, PT_ROOF, 0.13)
	var inner := _ring_out(ring, -0.13)
	_mode = M_STONE
	_cap(inner, landing, PT_ROOF)
	for i in inner.size() - 1:
		_wall(inner[i], inner[i + 1], landing, top, -_out(inner, inner[i], inner[i + 1]), PT_SHADE)
	var upper := top - 0.035
	var apron := back + 0.69
	var stair_edge := nose.x - r + 0.21
	var shaft_edge := hu + PT_SHAFT_U - PT_SHAFT - 0.20
	var width := minf(r * 0.88, shaft_edge - stair_edge - 0.07)
	var cm := stair_edge + width * 0.5
	var foot := _w(cm, nose.y - 0.32)
	var head := _w(cm, apron)
	# The pad joins the flight to the level strip beside it. Both stops are kept above the
	# drum floor, while the ball and outer door sit on the apex facet of the rounded wall.
	_prism(_rect(nose.x, (back + apron) * 0.5, r - 0.157, (apron - back) * 0.5),
			landing, upper, PT_SHADE, PT_ROOF, M_STONE, M_STONE)
	var terrace_left := cm + width * 0.5 + 0.065
	var terrace_right := nose.x + r - 0.157
	var terrace_end := nose.y - 0.27
	_prism(_rect((terrace_left + terrace_right) * 0.5, (apron + terrace_end) * 0.5,
			(terrace_right - terrace_left) * 0.5, (terrace_end - apron) * 0.5),
			landing, upper, PT_SHADE, PT_ROOF, M_STONE, M_STONE)
	kit_stair_flight(foot, head, landing, upper, width, 16, PT_BASE,
			StairSide.CLOSED, StairSide.CLOSED, 0.9, PT_SHADE, landing - 0.08)
	if lamps:
		# The north approach lamps stand on the coping and the high side terrace.
		for at: Vector3 in [Vector3(nose.x - r * 0.71, nose.y + r * 0.66, top),
				Vector3(nose.x + r * 0.65, apron + 0.35, upper)]:
			var lamp := _w(at.x, at.y)
			_prism(_circle(lamp, 0.08, 4), at.z, at.z + 1.6, PAL_IRON, PAL_IRON, M_STONE, M_STONE)
			_prism(_circle(lamp, 0.20, 4), at.z + 1.6, at.z + 2.1, PT_LAMP, PAL_IRON,
					M_STONE if lights_out else M_LAMP, M_STONE)
			kit_face(at.y)
			kit_light("poniatowski/%s/lantern/stair" % _pt_id, at.x, at.z + 1.6, at.z + 2.1, 0.20, 0.0)
		kit_face(0.0)
	var w := kit_front_out(ring[4], ring[5], _b)
	if door:
		kit_door(w * 0.5, g, 2.85, 0.49, PT_SHADE, PT_DOOR, true)
	kit_finial_ball(w * 0.5, 0.00, top, 0.23, PT_CREAM)
	return ring


# --- Most Poniatowskiego's towers over the railway at Warszawa Powiśle -------------------------

## The viaduct's second set of gate towers (1904-1914, the same neo-Renaissance hand as the
## river towers), where Al. Jerozolimskie starts over the cross-city line's cutting by
## Warszawa Powiśle. Built from street-level photos (Mapillary 2025-2026, refs/powisle_towers,
## refs/powisle_stw, refs/powisle_kiosk; F's Google views 2026-11-13) and GUGiK LoD2 for the
## places and heights (the footprints and tops of LoD2 2454, 2995-2997, 3318; the models drew
## them as plain blocks with flat windows). North of the deck: a slender tower by the station's
## glass pavilion and, on the square west of it, the round-ended concrete toilet kiosk. South: a
## tower with a glazed arcade along the walk to its west and an open gallery running south down the
## escarpment to an L-shaped pavilion. Rebuilt 2026-12-22 from Street View and 3D Tiles
## (docs/landmarks/specs/powisle_towers.md).
const PWT_AXIS := Vector2(0.947, -0.321)   # along the deck, east (towards the river)
## A tower: centre, +1 south of the deck (-1 north), half width. The north one sits 1.1 m off its
## LoD2 footprint, away from the Aleje: there the footprint reached into the kerb lane (check_drive).
const PWT_TOWERS := [[Vector2(181.94, 96.83), -1.0, 2.6], [Vector2(190.4, 124.4), 1.0, 2.8]]
const PWT_ARCADE := Vector2(181.25, 127.3)   # centre
const PWT_ARCADE_HALF := Vector2(6.3, 2.3)    # half length (along the walk), half depth
const PWT_WING := Vector2(194.3, 136.4)      # centre
const PWT_WING_HALF := Vector2(9.4, 2.3)     # half length (south), half width
## The pavilion at the gallery's south end, in the wing's frame (u south, v west of PWT_WING), from
## the map's outline and the 3D view: [u, v] from the river side's north corner round.
const PWT_PAVILION := [[5.3, -5.4], [15.3, -5.4], [15.3, 5.65], [9.5, 5.65], [9.5, -1.95], [5.3, -1.95]]
const PWT_KIOSK := Vector2(142.4, 77.7)
const PWT_KIOSK_R := 1.75    # what it may take of the square round its centre (cars park beside it)
const PWT_NEON := Color(1.0, 0.3, 0.75)   # the club's sign on the south tower ("WIEŻYCZKA", a parody)
const PWT_STONE := Color("#ece7dc")    # the pale limestone render (Street View 2026-08)
const PWT_TRIM := Color("#d9d2c3")     # cornices, surrounds, copings
const PWT_SOFFIT := Color("#b9b1a2")   # what an arch keeps in shade
const PWT_ROOF := Color("#8f8a80")     # the gate's weathered flat roofs
const PWT_HOOD := Color("#74797c")     # the turrets' sheet-metal hoods
const PWT_GATE := Color("#5b5a52")     # the portals' lattice, light enough to read by day
const PWT_DOOR := Color("#6e3b2c")     # red-brown doors
const PWT_RUBBLE := Color("#bd8f66")   # the honey and salmon rubble under the gallery
## The wash starts this far under the walk: the walls are near white and street lamps stand by them, so
## the full foot of `kit_flood` burned them out.
const PWT_WASH_SINK := 3.0
const PWT_CONCRETE := Color("#c6bcae")  # the kiosk
const PWT_FLOOR := Color("#a8a296")    # the gallery's paving
# The lights' colours at night (the lamp mode multiplies by 2.4): the lamps are the brightest, then the
# belfries, the halls, the stair windows, and last the washed walls.
const PWT_AMBER := Color("#a5601a")    # behind the belfries' leaded slits
const PWT_HALL := Color("#54381a")     # the arcade's hall behind its lattices
const PWT_STAIR := Color("#9a5f22")    # the stair windows that are awake
const PWT_PORTAL := Color("#5e3f1c")   # through the iron gates
const PWT_POOL := Color("#3d2c18")     # the gallery's floor under its pendants

var _pwt_part := ""
var _pwt_side := ""


func _find_powisle_towers() -> void:
	var zone: Array = []
	_o = Vector2.ZERO
	_a = PWT_AXIS
	_b = Vector2(-_a.y, _a.x)
	for t: Array in PWT_TOWERS:
		_o = t[0]
		zone.append(_rect(0.0, 0.0, float(t[2]) + 0.6, float(t[2]) + 0.6))
	_o = PWT_ARCADE
	zone.append(_rect(0.0, 0.0, PWT_ARCADE_HALF.x + 0.6, PWT_ARCADE_HALF.y + 0.6))
	_o = PWT_WING
	zone.append(_rect(0.0, 0.0, PWT_WING_HALF.y + 0.6, PWT_WING_HALF.x + 0.6))
	_a = Vector2(-PWT_AXIS.y, PWT_AXIS.x)
	_b = Vector2(-_a.y, _a.x)
	zone.append(Geometry2D.offset_polygon(kit_ccw(_lpoly(PWT_PAVILION)), 0.5)[0])
	zone.append(_circle(PWT_KIOSK, PWT_KIOSK_R + 1.2, 8))
	_add_site("powisle_towers", zone)


# --- Most Poniatowskiego's gate at Kruczkowskiego (F's reel ask, 2026-12-10; build-20 row M3) ------

## The viaduct's third gate (1904-1914, Stefan Szyller's neo-Renaissance hand), where the deck
## crosses Kruczkowskiego / Al. 3 Maja on its concrete arch. Shape and facades verified from 3D
## Tiles (refs/krt_all/3dtiles), F's photos (refs/krt/f) and Street View (refs/krt/sv): all four
## corners carry symmetrical tripartite houses — a deeper street-to-deck pier body (granite
## plinth, wide semicircular arched portal with mullions, two bronze plaques, 4+2 diamond-leaded
## arched windows, 2+6+2 paired mezzanine squares, bold deck cornice) stepped back to a narrower
## one-storey deck pavilion (3 large arched windows between colonnettes + 2 flank windows on the
## outer face; an open 3-arch loggia on 2 columns + 2 flank windows on the deck face; cornice,
## ball-post parapet with 4 scrolled merlons, curved ogee end gables with balls and wrought-iron
## lamps). OpenStreetMap draws the four as plain 10.9 m houses (buildings 3484-3486, 5477: 13.7 x
## 2.9 m strips along the deck's edges); this site replaces them on their footprints.
## [centre, side (-1 north, +1 south), house tag (+1 SW café terrace, -1 SE awning, 0 north)]
const KRT_PARTS := [[Vector2(453.28, 8.15), -1.0, 0.0], [Vector2(461.85, 33.58), 1.0, 1.0],
		[Vector2(488.98, -4.1), -1.0, 0.0], [Vector2(497.6, 21.75), 1.0, -1.0]]
const KRT_AXIS := Vector2(0.9493, -0.3144)   # along the deck, east (the outlines' long edges)
const KRT_HALF := Vector2(6.85, 1.45)        # the outlines' half length and half depth
const KRT_OUT := 1.3                         # how far the lower pier stands out past the outline
const KRT_DECK_REACH := 1.2                  # the site's zone past the outline in under the deck
const KRT_RISE := 4.9                        # pavilion cornice height over the deck walk (photos with pedestrians)
const KRT_WHITE := Color("#ede9df")          # warm near-white render (Street View 2026-08)
const KRT_TRIM := Color("#d8d1c2")           # cornices, bands, surrounds, columns, posts (~9% darker than wall)
const KRT_GRANITE := Color("#7c7a76")        # rusticated grey granite plinth
const KRT_PLAQUE := Color("#666f63")         # weathered verdigris bronze commemorative plaques
const KRT_FRAME := Color("#b5a78e")          # pale warm-bronze window frames and diamond lattice bars (reads light over dark glass)
const KRT_WIN := Color("#252a2f")            # dark leaded glass (contrasts with KRT_FRAME diamond lattice)
const KRT_SHADOW := Color("#232226")         # recessed loggia interior and soffits
const KRT_ROOF := Color("#8a867c")           # flat roof inside the ball parapet
const KRT_BAR_GLASS := Color("#d8b45f")      # warm lit café glazing behind the SW/SE street arch
const KRT_LAMP := Color("#ffe090")           # warm wrought-iron gable lamp globes (M_LAMP)


func _find_kruczk_towers() -> void:
	var zone: Array = []
	_a = KRT_AXIS
	for part: Array in KRT_PARTS:
		_o = part[0]
		_b = Vector2(-_a.y, _a.x) * float(part[1])
		# Reaches KRT_DECK_REACH m further in under the deck (F 2026-12-11, an orange strip by
		# the south-west tower: the LoD2 gate's run under the slab, centre 0.3 m past the old zone).
		# Only there: by the east tower the wider zone would drop the neighbouring LoD2 run at
		# (497.6, 19.3) (check_sites row 209).
		var reach := KRT_DECK_REACH if float(part[2]) > 0.0 else 0.0
		zone.append(_rect(0.0, (KRT_OUT - reach) * 0.5, KRT_HALF.x + 0.6,
				KRT_HALF.y + (KRT_OUT + reach) * 0.5 + 0.6))
	_add_site("kruczk_towers", zone)


func _build_kruczk_towers(_site: Dictionary) -> void:
	for part: Array in KRT_PARTS:
		var c: Vector2 = part[0]
		var side: float = part[1]
		var end: float = part[2]
		var h_a := KRT_AXIS
		var h_b := Vector2(-h_a.y, h_a.x) * side   # +v away from the deck (street side)
		_o = c
		_a = h_a
		_b = h_b
		var d := _pwt_walk(c, side, KRT_HALF.y)
		_g = _ground_under(_rect(0.0, 0.15, KRT_HALF.x, 2.6))
		# bar: 2 = SW café with warm glass + terrace; 1 = SE café with warm glass + awning; 0 = north dark shop arch.
		var bar := 2 if end > 0.0 else (1 if end < 0.0 else 0)
		var east_pair := c.x > 470.0   # NE and SE have an arched deck doorway on their west (-u) arch-facing end
		_krt_house(c, h_a, h_b, _g, d, d + KRT_RISE, bar, east_pair)
	_krt_bollards()


## One of the four Kruczkowskiego viaduct gatehouses: a deeper tripartite street-to-deck pier body
## stepped back to a narrower one-storey deck pavilion with a recessed 3-arch deck loggia, a 3-arch
## colonnette outer arcade, ball-post and 4-merlon parapet, curved ogee end gables and iron lamps.
func _krt_house(h_o: Vector2, h_a: Vector2, h_b: Vector2, g: float, d: float, top: float,
		bar: int, east_pair: bool) -> void:
	var hu := KRT_HALF.x
	var flank_u := 3.75
	var v_lo_in := -2.45
	var v_lo_mid := 2.75
	var v_lo_out := 2.89
	var hu_up := 6.75
	var v_up_in := -1.45
	var v_up_loggia := -0.75
	var v_up_mid := 2.33
	var v_up_out := 2.45
	var loggia_u := 3.15
	var none := Color(0, 0, 0, 0)
	_o = h_o
	_a = h_a
	_b = h_b
	# --- 1. Lower street-to-deck pier body ---
	var has_lower := d - g > 3.0
	if has_lower:
		# Rusticated grey granite plinth + stepped cap moulding.
		_prism(kit_ccw(_rect(0.0, 0.22, hu + 0.12, 2.79)), g - 0.5, g + 1.48, KRT_GRANITE, none, M_STONE)
		_prism(kit_ccw(_rect(0.0, 0.22, hu + 0.07, 2.74)), g + 1.48, g + 1.66,
				KRT_GRANITE.lightened(0.08), KRT_GRANITE.lightened(0.10), M_STONE, M_STONE)
		# Tripartite lower body: 8-point U-shaped plan (flank piers proud 14 cm on the outer face).
		var lo_poly := kit_ccw(_lpoly([
			[-hu, v_lo_in], [hu, v_lo_in], [hu, v_lo_out], [flank_u, v_lo_out],
			[flank_u, v_lo_mid], [-flank_u, v_lo_mid], [-flank_u, v_lo_out], [-hu, v_lo_out],
		]))
		_prism(lo_poly, g + 1.66, d - 0.45, KRT_WHITE, none, M_STONE)
		# String course under the mezzanine row of paired square windows.
		_prism(kit_ccw(_rect(0.0, 0.23, hu + 0.10, 2.75)), d - 1.58, d - 1.44,
				KRT_TRIM, KRT_TRIM.darkened(0.06), M_STONE, M_STONE)
		# Projecting deck-level cornice (two steps, capped where the upper pavilion steps back).
		_prism(kit_ccw(_rect(0.0, 0.25, hu + 0.16, 2.81)), d - 0.45, d - 0.24, KRT_TRIM, none, M_STONE)
		_prism(kit_ccw(_rect(0.0, 0.30, hu + 0.34, 2.94)), d - 0.24, d + 0.15,
				KRT_TRIM, KRT_TRIM.darkened(0.08), M_STONE, M_STONE)
	# --- 2. Upper one-storey deck pavilion ---
	var up_base := d + 0.15 if has_lower else g
	if not has_lower:
		# Flat-ground stub (check_mesh_quality) has d == g: ground the pavilion on its plinth.
		_prism(kit_ccw(_rect(0.0, 0.50, hu_up + 0.12, 2.07)), g - 0.5, g + 0.15,
				KRT_GRANITE, KRT_GRANITE.lightened(0.08), M_STONE, M_STONE)
		up_base = g + 0.15
	# 12-point plan: 0.70 m recessed 3-arch loggia on deck (-v), 0.12 m proud flank piers on street (+v).
	var up_poly := kit_ccw(_lpoly([
		[-hu_up, v_up_in], [-loggia_u, v_up_in], [-loggia_u, v_up_loggia], [loggia_u, v_up_loggia],
		[loggia_u, v_up_in], [hu_up, v_up_in], [hu_up, v_up_out], [flank_u, v_up_out],
		[flank_u, v_up_mid], [-flank_u, v_up_mid], [-flank_u, v_up_out], [-hu_up, v_up_out],
	]))
	_prism(up_poly, up_base, top - 0.45, KRT_WHITE, none, M_STONE)
	# Main roof cornice (two steps) and flat roof inside the parapet.
	_prism(kit_ccw(_rect(0.0, 0.50, hu_up + 0.14, 2.09)), top - 0.45, top - 0.24, KRT_TRIM, none, M_STONE)
	_prism(kit_ccw(_rect(0.0, 0.50, hu_up + 0.40, 2.35)), top - 0.24, top, KRT_TRIM, KRT_ROOF, M_STONE, M_STONE)
	# --- 3. Facades and crown ---
	if has_lower:
		_krt_lower_faces(h_o, h_a, h_b, hu, flank_u, v_lo_in, v_lo_mid, v_lo_out, g, d, bar)
	_krt_upper_faces(h_o, h_a, h_b, hu_up, flank_u, loggia_u, v_up_in, v_up_loggia, v_up_mid, v_up_out,
			up_base, top, east_pair)
	_krt_crown(h_o, h_a, h_b, hu_up, flank_u, v_up_in, v_up_out, top)
	# --- 4. Solid car collision (street to deck on full lower footprint, deck to roof on pavilion) ---
	_o = h_o
	_a = h_a
	_b = h_b
	if has_lower:
		_collide_span(_rect(0.0, 0.20, hu + 0.12, 2.75), g - 1.0, d + 0.2)
	_collide_span(_rect(0.0, 0.50, hu_up + 0.10, 2.00), up_base - 0.2, top + 1.0)


## Lower street-to-deck facades: wide semicircular portal with mullions, two verdigris bronze
## plaques, 4 central + 2 flank diamond-leaded arched windows, 2+6+2 paired mezzanine squares,
## and end arches/windows.
func _krt_lower_faces(h_o: Vector2, h_a: Vector2, h_b: Vector2, hu: float, flank_u: float,
		v_in: float, v_mid: float, v_out: float, g: float, d: float, bar: int) -> void:
	# Anchor ground arch + plaques + 4+2 arched windows proportionally to the real street-to-deck height (~9-10 m).
	var arch_hw := 2.00
	var arch_sp := minf(2.15, (d - g) * 0.22)
	var arch_top := g + 0.05 + arch_sp + arch_hw
	var w0 := maxf(arch_top + 0.60, d - 4.70)
	var wh := clampf((d - 1.95) - w0 - 0.28, 1.15, 1.95)
	var sq_y := d - 1.24
	var sq_col := KIT_SHADE.lightened(0.05)
	# --- Outer central bay (v = v_mid): wide arch portal, 4 tight arched windows, 3 pairs of squares ---
	var cw := kit_front_out(h_o - h_a * flank_u + h_b * v_mid, h_o + h_a * flank_u + h_b * v_mid, h_b)
	var cm := cw * 0.5
	kit_night("public_dark")
	_krt_portal(cm, g + 0.05, arch_hw, arch_sp, bar)
	for off: float in [-1.56, -0.52, 0.52, 1.56]:
		kit_tenement_window(cm + off, w0, wh, 0.24, KRT_FRAME, KRT_TRIM, Head.ARCH_HOOD, KRT_WIN, Bars.DIAMOND)
	kit_panes([cm - 2.55, cm - 1.85, cm - 0.35, cm + 0.35, cm + 1.85, cm + 2.55], [sq_y], 0.42, 0.48, sq_col, 0.04, false)
	# --- Outer left & right flank piers (v = v_out): bronze plaque, 1 arched window, 2 squares each ---
	var pl_y0 := g + 2.15
	var pl_y1 := maxf(pl_y0 + 2.10, w0 - 0.42)
	for s: float in [-1.0, 1.0]:
		var u0 := s * flank_u
		var u1 := s * hu
		var fw := kit_front_out(h_o + h_a * u0 + h_b * v_out, h_o + h_a * u1 + h_b * v_out, h_b)
		var fm := fw * 0.5
		kit_night("public_dark")
		# Large verdigris bronze commemorative plaque directly below the flank arched window.
		_kquad(fm - 0.72, fm + 0.72, pl_y0 - 0.04, pl_y1 - 0.04, 0.03, KIT_SHADE)
		_kquad(fm - 0.69, fm + 0.69, pl_y0, pl_y1, 0.055, KRT_PLAQUE)
		kit_tenement_window(fm, w0 + 0.12, wh + 0.08, 0.30, KRT_FRAME, KRT_TRIM, Head.ARCH_HOOD, KRT_WIN, Bars.DIAMOND)
		kit_panes([fm - 0.38, fm + 0.38], [sq_y], 0.42, 0.48, sq_col, 0.04, false)
	# --- Café terrace in front of the SW house's south arch ---
	if bar == 2:
		_krt_terrace(h_o + h_b * v_mid, h_a, h_b)
	# --- Short end faces (u = ±hu): arched street doorway, 1 arched window, 2 pairs of squares ---
	for s: float in [-1.0, 1.0]:
		var ew := kit_front_out(h_o + h_a * (s * hu) + h_b * v_in, h_o + h_a * (s * hu) + h_b * v_out, h_a * s)
		var em := ew * 0.5
		kit_night("public_dark")
		kit_gateway(em, g + 0.05, 2.05, 1.20, KRT_TRIM, true)
		kit_tenement_window(em, w0 + 0.12, wh + 0.08, 0.30, KRT_FRAME, KRT_TRIM, Head.ARCH_HOOD, KRT_WIN, Bars.DIAMOND)
		kit_panes([em - 1.55, em - 0.85, em + 0.85, em + 1.55], [sq_y], 0.40, 0.46, sq_col, 0.04, false)


## Wide semicircular ground-level portal/café window on the current front: pale architrave ring,
## dark metal frame, 4 vertical mullions, horizontal transom, optional warm café glow and SE awning.
func _krt_portal(u: float, y0: float, hw: float, spring_h: float, bar: int) -> void:
	var f := _face
	var sp := y0 + spring_h
	var sw := hw + 0.34
	var fw := hw + 0.06
	var glass_col := KRT_BAR_GLASS if bar == 2 else (KRT_BAR_GLASS.darkened(0.32) if bar == 1 else KRT_WIN)
	var glass_mode := M_PAVILION if bar >= 1 else M_STONE
	_kquad(u - sw, u + sw, y0, sp, f + 0.03, KRT_TRIM)
	_kquad(u - fw, u + fw, y0, sp, f + 0.055, PAL_IRON)
	_kquad(u - hw, u + hw, y0 + 0.08, sp, f + 0.08, glass_col, glass_mode)
	for k in 6:
		var a0 := PI * k / 6.0
		var a1 := PI * (k + 1) / 6.0
		_ktri(u, sp, u + cos(a0) * sw, sp + sin(a0) * sw, u + cos(a1) * sw, sp + sin(a1) * sw, f + 0.03, KRT_TRIM)
		_ktri(u, sp, u + cos(a0) * fw, sp + sin(a0) * fw, u + cos(a1) * fw, sp + sin(a1) * fw, f + 0.055, PAL_IRON)
		_ktri(u, sp, u + cos(a0) * hw, sp + sin(a0) * hw, u + cos(a1) * hw, sp + sin(a1) * hw, f + 0.08, glass_col, glass_mode)
	# 4 vertical mullions + horizontal spring transom.
	var vm := f + 0.105
	for frac: float in [-0.62, -0.22, 0.22, 0.62]:
		var mu := u + hw * frac
		var top_y := sp + sqrt(maxf(0.0, 1.0 - frac * frac)) * hw
		_kquad(mu - 0.035, mu + 0.035, y0 + 0.08, top_y, vm, PAL_IRON)
	_kquad(u - hw, u + hw, sp - 0.04, sp + 0.04, vm, PAL_IRON)
	# SE house has a pale sloped canvas awning over its street arch (krt_se_sv1).
	if bar == 1:
		var keep := _mode
		_mode = M_STONE
		var a := _w(u - hw + 0.05, f + 0.12)
		var b := _w(u + hw - 0.05, f + 0.12)
		var c := _w(u + hw - 0.05, f + 0.95)
		var d2 := _w(u - hw + 0.05, f + 0.95)
		var n := Vector3(_b.x * 0.45, 0.89, _b.y * 0.45)
		_quad(Vector3(a.x, sp + 0.18, a.y), Vector3(b.x, sp + 0.18, b.y), Vector3(c.x, sp - 0.18, c.y),
				Vector3(d2.x, sp - 0.18, d2.y), n, Color("#e4e0d6"))
		_mode = keep


## Upper one-storey pavilion facades: outer 3-arch colonnette arcade + 2 flank windows, real
## recessed 3-arch open loggia on 2 columns + 2 flank windows on the deck face, and end openings.
func _krt_upper_faces(h_o: Vector2, h_a: Vector2, h_b: Vector2, hu: float, flank_u: float,
		loggia_u: float, v_in: float, v_loggia: float, v_mid: float, v_out: float,
		y_base: float, top: float, east_pair: bool) -> void:
	# --- 1. Outer (street) central bay: 3 large arched windows, 2 Corinthian colonnettes, 2 pilasters ---
	var cw := kit_front_out(h_o - h_a * flank_u + h_b * v_mid, h_o + h_a * flank_u + h_b * v_mid, h_b)
	var cm := cw * 0.5
	kit_night("public_dark")
	kit_ledge(0.0, cw, y_base + 0.58, 0.16, KRT_TRIM, 0.10)
	for off: float in [-2.05, 0.0, 2.05]:
		kit_tenement_window(cm + off, y_base + 1.02, 1.72, 0.55, KRT_FRAME, KRT_TRIM, Head.ARCH_HOOD, KRT_WIN, Bars.DIAMOND)
		# Projecting keystone above each arch crown (proud of the surround at +0.03).
		_kbox(cm + off - 0.14, cm + off + 0.14, 0.04, 0.16, y_base + 3.50, y_base + 3.78, KRT_TRIM)
	for off: float in [-1.025, 1.025]:
		kit_column(cm + off, 0.15, y_base + 0.76, y_base + 2.80, KRT_TRIM, 0.15, Order.CORINTHIAN)
	for off: float in [-3.18, 3.18]:
		kit_pilaster(cm + off, y_base + 0.76, top - 0.72, KRT_TRIM, 0.34, 0.12)
	kit_shade(0.0, cw, top - 0.45, 0.22, KRT_WHITE)
	# --- 2. Outer (street) left & right flank bays: 1 narrow arched diamond window each ---
	for s: float in [-1.0, 1.0]:
		var fw := kit_front_out(h_o + h_a * (s * flank_u) + h_b * v_out, h_o + h_a * (s * hu) + h_b * v_out, h_b)
		kit_night("public_dark")
		kit_ledge(0.0, fw, y_base + 0.58, 0.16, KRT_TRIM, 0.08)
		kit_tenement_window(fw * 0.5, y_base + 1.20, 1.48, 0.33, KRT_FRAME, KRT_TRIM, Head.ARCH_HOOD, KRT_WIN, Bars.DIAMOND)
		kit_shade(0.0, fw, top - 0.45, 0.20, KRT_WHITE)
	# --- 3. Deck face (-v): 2 flank arched windows + real 0.70 m recessed 3-arch open loggia ---
	var deck_out := -h_b
	for s: float in [-1.0, 1.0]:
		var dfw := kit_front_out(h_o + h_a * (s * loggia_u) + h_b * v_in, h_o + h_a * (s * hu) + h_b * v_in, deck_out)
		kit_night("public_dark")
		kit_tenement_window(dfw * 0.5, y_base + 1.05, 1.48, 0.34, KRT_FRAME, KRT_TRIM, Head.ARCH_HOOD, KRT_WIN, Bars.DIAMOND)
		kit_shade(0.0, dfw, top - 0.45, 0.20, KRT_WHITE)
	_krt_loggia(h_o, h_a, h_b, loggia_u, v_in, v_loggia, y_base, top)
	# --- 4. Short end faces (u = ±hu): narrow arched window, or arched deck doorway on NE/SE west end ---
	for s: float in [-1.0, 1.0]:
		var ew := kit_front_out(h_o + h_a * (s * hu) + h_b * v_in, h_o + h_a * (s * hu) + h_b * v_out, h_a * s)
		kit_night("public_dark")
		if east_pair and s < 0.0:
			kit_gateway(ew * 0.5, y_base - 0.12, 2.25, 0.65, KRT_TRIM, true)
		else:
			kit_tenement_window(ew * 0.5, y_base + 1.15, 1.45, 0.34, KRT_FRAME, KRT_TRIM, Head.ARCH_HOOD, KRT_WIN, Bars.DIAMOND)
		kit_shade(0.0, ew, top - 0.45, 0.20, KRT_WHITE)


## The real 0.70 m recessed 3-arch open loggia on the deck face: two free Corinthian columns,
## three cut semicircular arch spandrels with 24 cm arch-ring thickness, shaded interior back wall
## with two diamond-leaded arched windows and a dark doorway.
func _krt_loggia(h_o: Vector2, h_a: Vector2, h_b: Vector2, loggia_u: float, v_in: float,
		v_back: float, y_base: float, top: float) -> void:
	var deck_out := -h_b
	var y_sp := y_base + 2.40
	var y_top := y_base + 3.30
	var r_arch := 0.86
	var half_bay := loggia_u / 3.0   # 1.05 m half-bay -> 3 bays of 2.10 m
	var v_ring_back := v_in + 0.24
	# 1. Shaded interior back wall + 2 interior diamond windows + 1 dark doorway.
	var bw := kit_front_out(h_o - h_a * loggia_u + h_b * v_back, h_o + h_a * loggia_u + h_b * v_back, deck_out)
	var bm := bw * 0.5
	kit_night("public_dark")
	_kquad(0.02, bw - 0.02, y_base, y_top + 0.15, 0.03, KRT_SHADOW.lightened(0.05))
	kit_face(0.03)
	kit_gateway(bm - 2.05, y_base, 2.05, 0.52, KRT_TRIM.darkened(0.25), true)
	for off: float in [0.0, 2.05]:
		kit_tenement_window(bm + off, y_base + 0.75, 1.55, 0.40, KRT_FRAME, KRT_TRIM.darkened(0.20),
				Head.ARCH_HOOD, KRT_WIN, Bars.DIAMOND)
	kit_face(0.0)
	# 2. Ceiling soffit inside the loggia and floor threshold slab.
	_o = h_o
	_a = h_a
	_b = h_b
	var recess := kit_ccw(_lpoly([[-loggia_u + 0.02, v_in], [loggia_u - 0.02, v_in],
			[loggia_u - 0.02, v_back - 0.02], [-loggia_u + 0.02, v_back - 0.02]]))
	_soffit(recess, y_top + 0.10, KRT_SHADOW)
	_prism(recess, y_base - 0.14, y_base + 0.03, KRT_TRIM.darkened(0.10), KRT_TRIM.darkened(0.10), M_STONE, M_STONE)
	# 3. Upper entablature beam across the front of the loggia + 3 projecting keystones.
	var fw := kit_front_out(h_o - h_a * loggia_u + h_b * v_in, h_o + h_a * loggia_u + h_b * v_in, deck_out)
	var fm := fw * 0.5
	_kbox(0.02, fw - 0.02, -0.24, 0.0, y_top, top - 0.45, KRT_WHITE)
	kit_shade(0.02, fw - 0.02, top - 0.45, 0.22, KRT_WHITE)
	# 4. Two free-standing Corinthian columns between the 3 arches.
	for off: float in [-half_bay, half_bay]:
		kit_column(fm + off, -0.14, y_base + 0.04, y_sp + 0.02, KRT_TRIM, 0.20, Order.CORINTHIAN)
	# 5. Three cut semicircular arch spandrels (front face, back face, and arch-ring soffit).
	var keep := _mode
	_mode = M_STONE
	var n_front := Vector3(_b.x, 0.0, _b.y)
	var n_back := -n_front
	for k_arch in 3:
		var cu := fm + float(k_arch - 1) * (2.0 * half_bay)
		_kbox(cu - 0.15, cu + 0.15, 0.03, 0.13, y_sp + r_arch - 0.04, y_top + 0.24, KRT_TRIM)
		var pts: Array[Vector2] = []
		for j in 5:
			var ang := PI * float(j) / 4.0
			pts.append(Vector2(cu + cos(ang) * r_arch, y_sp + sin(ang) * r_arch))
		var u_r := cu + half_bay
		var u_l := cu - half_bay
		var tris := [
			[Vector2(u_r, y_sp), Vector2(u_r, y_top), pts[1]],
			[Vector2(u_r, y_sp), pts[1], pts[0]],
			[Vector2(u_r, y_top), pts[2], pts[1]],
			[Vector2(u_l, y_sp), pts[4], pts[3]],
			[Vector2(u_l, y_sp), pts[3], Vector2(u_l, y_top)],
			[Vector2(u_l, y_top), pts[3], pts[2]],
			[Vector2(u_l, y_top), pts[2], Vector2(u_r, y_top)],
		]
		for t: Array in tris:
			var q0: Vector2 = t[0]
			var q1: Vector2 = t[1]
			var q2: Vector2 = t[2]
			_ktri(q0.x, q0.y, q1.x, q1.y, q2.x, q2.y, 0.0, KRT_WHITE)
			var b0 := _w(q0.x, -0.24)
			var b1 := _w(q1.x, -0.24)
			var b2 := _w(q2.x, -0.24)
			_tri(Vector3(b0.x, q0.y, b0.y), Vector3(b2.x, q2.y, b2.y), Vector3(b1.x, q1.y, b1.y),
					n_back, KRT_WHITE.darkened(0.22), Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
		# Arch-ring soffit (24 cm depth connecting front and back curves).
		for j in 4:
			var p0: Vector2 = pts[j]
			var p1: Vector2 = pts[j + 1]
			var f0 := _w(p0.x, 0.0)
			var f1 := _w(p1.x, 0.0)
			var bk0 := _w(p0.x, -0.24)
			var bk1 := _w(p1.x, -0.24)
			var mid_ang := PI * (float(j) + 0.5) / 4.0
			var n_in := Vector3(-_a.x * cos(mid_ang), -sin(mid_ang), -_a.y * cos(mid_ang)).normalized()
			_quad(Vector3(f0.x, p0.y, f0.y), Vector3(bk0.x, p0.y, bk0.y),
					Vector3(bk1.x, p1.y, bk1.y), Vector3(f1.x, p1.y, f1.y), n_in, KRT_TRIM.darkened(0.20))
	_mode = keep


## Parapet crown: low wall, 4 large corner balls + 4 intermediate balls framing the central 3-bay
## section, 4 scrolled crenellation merlons on each long side, 2 solid curved ogee end gables with
## central balls, and 2 wrought-iron lamp brackets with warm glowing globes.
func _krt_crown(h_o: Vector2, h_a: Vector2, h_b: Vector2, hu: float, flank_u: float,
		v_in: float, v_out: float, top: float) -> void:
	_o = h_o
	_a = h_a
	_b = h_b
	var p_u := hu - 0.04
	var pv_in := v_in - 0.02
	var pv_out := v_out + 0.02
	# Low continuous parapet wall on both long sides (runs between the corner posts cleanly).
	for pv: float in [pv_in, pv_out]:
		_lbox(0.0, pv, p_u - 0.25, 0.12, top, top + 0.44, KRT_WHITE, M_STONE)
		# Corner ball posts (larger balls) and intermediate ball posts framing the central 3 bays.
		for pu: float in [-p_u, p_u]:
			_lbox(pu, pv, 0.24, 0.24, top, top + 0.92, KRT_TRIM, M_STONE)
			_krt_ball(_w(pu, pv), top + 0.92, 0.28)
		for pu: float in [-flank_u, flank_u]:
			_lbox(pu, pv, 0.21, 0.21, top, top + 0.84, KRT_TRIM, M_STONE)
			_krt_ball(_w(pu, pv), top + 0.84, 0.24)
		# Four scrolled crenellation merlons between the two intermediate ball posts.
		for mu: float in [-2.45, -0.82, 0.82, 2.45]:
			_lbox(mu, pv, 0.40, 0.13, top + 0.44, top + 0.62, KRT_WHITE, M_STONE)
			_lbox(mu, pv, 0.25, 0.13, top + 0.62, top + 0.94, KRT_TRIM, M_STONE)
	# Two solid curved scrolled ogee gables on the short ends + central ball + wrought-iron lamp.
	var vm := (pv_in + pv_out) * 0.5
	for s: float in [-1.0, 1.0]:
		var eu := s * p_u
		_krt_gable(eu, pv_in + 0.26, pv_out - 0.26, top, 1.72, 0.26)
		_lbox(eu, vm, 0.21, 0.21, top + 1.72, top + 1.92, KRT_TRIM, M_STONE)
		_krt_ball(_w(eu, vm), top + 1.92, 0.27)
		_krt_lamp(eu, s, pv_in + 0.35, top)


## A stone ball finial (6-sided tapered drum + 6-sided dome cap: 18 tris, reads round from all angles).
func _krt_ball(p: Vector2, y: float, r: float) -> void:
	var keep := _mode
	_mode = M_STONE
	_frustum(_circle(p, r * 0.55, 6), y, _circle(p, r, 6), y + r * 0.88, KRT_WHITE)
	_pyramid(_circle(p, r, 6), y + r * 0.88, y + r * 1.82, KRT_WHITE.lightened(0.05))
	_mode = keep


## A solid 3D curved scrolled ogee gable on a short end at u = u_pos, spanning v0..v1, thickness
## `thick` along u, rising from `y_base` to `y_base + peak_h`.
func _krt_gable(u_pos: float, v0: float, v1: float, y_base: float, peak_h: float, thick: float) -> void:
	var keep := _mode
	_mode = M_STONE
	var ht := thick * 0.5
	var vm := (v0 + v1) * 0.5
	var vh := (v1 - v0) * 0.5
	var ts := [-1.0, -0.76, -0.44, -0.15, 0.15, 0.44, 0.76, 1.0]
	var hs := [0.24, 0.34, 0.72, 0.99, 0.99, 0.72, 0.34, 0.24]
	var n_pos := Vector3(_a.x, 0.0, _a.y)
	var n_neg := -n_pos
	for i in ts.size() - 1:
		var va := vm + float(ts[i]) * vh
		var vb := vm + float(ts[i + 1]) * vh
		var ya := y_base + float(hs[i]) * peak_h
		var yb := y_base + float(hs[i + 1]) * peak_h
		var fp0 := _w(u_pos + ht, va)
		var fp1 := _w(u_pos + ht, vb)
		var bp0 := _w(u_pos - ht, va)
		var bp1 := _w(u_pos - ht, vb)
		_quad(Vector3(fp0.x, y_base, fp0.y), Vector3(fp1.x, y_base, fp1.y),
				Vector3(fp1.x, yb, fp1.y), Vector3(fp0.x, ya, fp0.y), n_pos, KRT_WHITE)
		_quad(Vector3(bp1.x, y_base, bp1.y), Vector3(bp0.x, y_base, bp0.y),
				Vector3(bp0.x, ya, bp0.y), Vector3(bp1.x, yb, bp1.y), n_neg, KRT_WHITE)
		# Curved top coping strip.
		var dv := vb - va
		var dy := yb - ya
		var nt := Vector3(-_b.x * dy, dv, -_b.y * dy).normalized()
		if nt.y < 0.0:
			nt = -nt
		_quad(Vector3(bp0.x, ya, bp0.y), Vector3(fp0.x, ya, fp0.y),
				Vector3(fp1.x, yb, fp1.y), Vector3(bp1.x, yb, bp1.y), nt, KRT_TRIM)
	_mode = keep


## An ornate dark wrought-iron gooseneck lamp bracket mounted on the deck-side slope of an end
## gable, curving up and out with a pendant hood and warm glowing globe (M_LAMP).
func _krt_lamp(u_pos: float, s: float, v_pos: float, top: float) -> void:
	var p_wall := _w(u_pos + s * 0.15, v_pos)
	var p_arch := _w(u_pos + s * 0.50, v_pos - 0.08)
	var p_tip := _w(u_pos + s * 0.72, v_pos - 0.14)
	_beam(Vector3(p_wall.x, top + 0.55, p_wall.y), Vector3(p_wall.x, top + 1.55, p_wall.y), 0.07, PAL_IRON, false)
	_beam(Vector3(p_wall.x, top + 1.48, p_wall.y), Vector3(p_arch.x, top + 1.88, p_arch.y), 0.055, PAL_IRON, false)
	_beam(Vector3(p_arch.x, top + 1.88, p_arch.y), Vector3(p_tip.x, top + 1.52, p_tip.y), 0.055, PAL_IRON, false)
	var keep_nr := _no_roof
	_no_roof = true
	_prism(_circle(p_tip, 0.20, 5), top + 1.38, top + 1.52, PAL_IRON, PAL_IRON, M_STONE, M_STONE)
	_prism(_circle(p_tip, 0.13, 5), top + 1.15, top + 1.38, KRT_LAMP, KRT_LAMP, M_LAMP, M_LAMP)
	_no_roof = keep_nr


## The café terrace in front of the SW house's south arch (F's Street View, 2026-08): a paved
## square with two white umbrellas over tables, a low wooden fence round it and bushes along it.
func _krt_terrace(face: Vector2, along: Vector2, out: Vector2) -> void:
	var keep := [_o, _a, _b, _mode]
	var y := _g
	var white := Color("#f3f0e8")
	_o = Vector2.ZERO
	_a = Vector2(1.0, 0.0)
	_b = Vector2(0.0, 1.0)
	var c := face + out * 2.6
	_prism(kit_ccw(PackedVector2Array([c - along * 3.0 - out * 2.4, c + along * 3.0 - out * 2.4,
			c + along * 3.0 + out * 1.9, c - along * 3.0 + out * 1.9])), y - 0.3, y + 0.04,
			Color("#b7b2a6"), Color("#b7b2a6"), M_STONE, M_STONE)
	for k: float in [-1.0, 1.0]:
		var p := c + along * (k * 1.5)
		_umbrella(p, atan2(along.x, along.y), y + 0.04, white)
		_o = Vector2.ZERO
		_a = Vector2(1.0, 0.0)
		_b = Vector2(0.0, 1.0)
	var fence := Color("#5c4a38")
	_o = c
	_a = along
	_b = out
	_lbox(0.0, 1.9, 3.0, 0.05, y, y + 0.82, fence, M_STONE)
	for s: float in [-1.0, 1.0]:
		_lbox(s * 3.0, 0.15, 0.05, 1.75, y, y + 0.82, fence, M_STONE)
	var green := Color("#3f6b33")
	for k in 6:
		var t := float(k) / 5.0
		var p := c + out * 2.45 + along * lerpf(-3.2, 3.2, t)
		var r := 0.55 + 0.22 * float(k % 3)
		_prism(_circle(p, r, 5), y, y + 0.7 + 0.28 * float((k + 1) % 2), green.lightened(0.06 * float(k % 2)),
				green.lightened(0.15), M_STONE, M_STONE)
	_o = keep[0]
	_a = keep[1]
	_b = keep[2]
	_mode = keep[3]


## The black ball-top bollards along the pavement by the south-west house's foot (Street View
## 2026-08), kerb to kerb beside Al. 3 Maja's lower carriageway.
const KRT_BOLLARDS := [Vector2(472.2, 28.6), Vector2(478.5, 47.7)]


func _krt_bollards() -> void:
	var keep := [_o, _a, _b]
	_o = Vector2.ZERO
	_a = Vector2(1.0, 0.0)
	_b = Vector2(0.0, 1.0)
	var a: Vector2 = KRT_BOLLARDS[0]
	var b: Vector2 = KRT_BOLLARDS[1]
	var n := ceili(a.distance_to(b) / 1.7)
	var none := Color(0, 0, 0, 0)
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		var y: float = map.terrain_height(p.x, p.y)
		_prism(_circle(p, 0.1, 5), y, y + 0.95, Color("#1d1d20"), none, M_STONE)
		_prism(_circle(p, 0.08, 5), y + 0.95, y + 1.08, Color("#e9e2c8"), Color("#f4efdc"), M_STONE, M_STONE)
	_o = keep[0]
	_a = keep[1]
	_b = keep[2]


## The walk's height by a tower or pavilion: the highest ground or deck a few metres from it
## towards the road (side = +1 when the road lies north of it).
func _pwt_walk(c: Vector2, side: float, reach: float) -> float:
	var across := Vector2(-PWT_AXIS.y, PWT_AXIS.x)   # south
	var d := -INF
	for k: float in [-1.0, 0.0, 1.0]:
		var p := c - across * side * (reach + 1.5) + PWT_AXIS * k * 2.0
		d = maxf(d, map.ground_height(p.x, p.y))
	return d


## One light of the towers on the current front (`kit_light`), named by the part and side being built.
func _pwt_light(kind: String, u: float, y0: float, y1: float, hw: float, proud: float, arched := true) -> void:
	kit_light("powisle_towers/%s/%s/%s" % [_pwt_part, kind, _pwt_side], u, y0, y1, hw, proud, arched)


## A glowing pane at a light of the list: the dark leaded glass behind it shows by day.
func _pwt_glow(kind: String, u: float, y0: float, spring: float, hw: float, proud: float, col: Color, arched := true) -> void:
	_pwt_light(kind, u, y0, spring + (hw if arched else 0.0), hw, proud, arched)
	if not lights_out:
		kit_night_pane(u, y0, spring, hw, proud, col, arched)


## The frame of a part standing along the deck: u east, v south, centred on `c`.
func _pwt_home(c: Vector2) -> void:
	kit_front(c, c + PWT_AXIS)


## The front of a part centred on `c` that faces `side` (N, E, S, W), `reach` m from the centre and
## `half` m to each side of it. Returns its width.
func _pwt_front(c: Vector2, side: String, reach: float, half: float) -> float:
	var south := Vector2(-PWT_AXIS.y, PWT_AXIS.x)
	var out: Vector2 = {"N": -south, "S": south, "E": PWT_AXIS, "W": -PWT_AXIS}[side]
	var along := Vector2(out.y, -out.x)
	_pwt_side = side
	return kit_front(c + out * reach - along * half, c + out * reach + along * half)


func _build_powisle_towers(_site: Dictionary) -> void:
	kit_lights_reset("powisle_towers")
	kit_flood(FLOOD_CREAM)
	var south_d := 0.0
	for t: Array in PWT_TOWERS:
		var c: Vector2 = t[0]
		var south: bool = t[1] > 0.0
		var d := _pwt_walk(c, t[1], t[2])
		if south:
			south_d = d
		_pwt_part = "S" if south else "N"
		_pwt_tower(c, t[2], map.terrain_height(c.x, c.y), d, south)
	# The wings a softer wash than the towers: the gate leads.
	kit_flood(FLOOD_SOFT)
	_pwt_part = "arcade"
	_pwt_arcade(south_d)
	_pwt_part = "gallery"
	_pwt_gallery(south_d)
	_pwt_part = "pavilion"
	_pwt_pavilion(south_d)
	kit_flood_wall(0.0)
	_flood = false   # the kiosk stands in the street's own light
	_pwt_kiosk()


## A stair window (`kit_slot_window`) on the light list, lit with `on`; a dark one is still listed,
## for a reel to wake.
func _pwt_stair_light(u: float, y0: float, y1: float, hw: float, on := true) -> void:
	kit_slot_window(u, y0, y1, hw, PWT_TRIM, KRT_WIN)
	if on:
		_pwt_glow("window", u, y0, y1, hw - 0.02, 0.1, PWT_STAIR, false)
	else:
		_pwt_light("window", u, y0, y1, hw, 0.1, false)


## A round window: a stone ring and dark glass (6 sides).
func _pwt_oculus(u: float, y: float, r: float) -> void:
	kit_hex_oculus(u, y, r, PWT_TRIM, KRT_WIN)
	_pwt_light("oculus", u, y - r, y + r, r, 0.1)


## A narrow round-headed slit with its surround, lead lozenges and the amber light behind.
func _pwt_slit(u: float, y0: float, spring: float, hw: float, kind := "belfry", glow := PWT_AMBER) -> void:
	_arch_panel(_w(u, _face), _a, _b, hw, y0, spring, KRT_WIN, 0.06, M_STONE)
	_pwt_glow(kind, u, y0, spring, hw - 0.01, 0.09, glow)
	if kind == "slit":
		return
	_kdiag(u - hw, y0, u + hw, spring, 0.018, _face + 0.12, PAL_IRON)
	_kdiag(u + hw, y0, u - hw, spring, 0.018, _face + 0.12, PAL_IRON)


## The portal of a shaft front `w` wide: its walls from the walk to `top`, an arch cut 0.55 m deep
## (hw 1.15, springing 3.85 m up), the iron lattice in it, the archivolt, the keystone and its ball.
func _pwt_portal(w: float, d: float, top: float) -> void:
	var m := w * 0.5
	var hw := 1.15
	var spring := d + 3.85
	var arch := d + 5.35
	_kquad(0.0, m - hw, d, spring, 0.0, PWT_STONE)
	_kquad(m + hw, w, d, spring, 0.0, PWT_STONE)
	kit_arch_wall([m], 0.0, w, spring, arch, hw, 0.55, PWT_STONE, PWT_SOFFIT, 6)
	_kquad(0.0, w, arch, top, 0.0, PWT_STONE)
	kit_arch_jambs(m, hw, d, spring, 0.55, PWT_SOFFIT)
	_arch_panel(_w(m, 0.0), _a, _b, hw, d, spring, KRT_SHADOW, -0.55, M_STONE)
	_pwt_glow("portal", m, d + 0.02, spring, hw - 0.02, -0.45, PWT_PORTAL)
	kit_arch_lattice(m, d + 0.05, spring, hw, 0.46, 1.25, 0.05, -0.2, PWT_GATE)
	_kquad(m - hw, m + hw, d + 1.05, d + 1.15, -0.17, PWT_GATE)
	kit_archivolt(m, d + 0.9, spring, hw + 0.02, 0.24, 0.05, PWT_TRIM)
	_kbox(m - 0.19, m + 0.19, -0.02, 0.24, spring + hw - 0.1, d + 5.6, PWT_TRIM)
	_kbox(m - 0.26, m + 0.26, -0.02, 0.3, d + 5.6, d + 5.72, PWT_TRIM)
	kit_finial_ball(m, 0.17, d + 5.72, 0.2, PWT_STONE)


## A battered plinth on the current front, 0.9 m tall and 0.25 m out at the foot, left open from
## `gap0` to `gap1` (a portal). It runs round the corners with the next front's.
func _pwt_batter(w: float, d: float, gap0 := 0.0, gap1 := 0.0) -> void:
	_mode = M_STONE
	var spans := [[0.0, w]] if gap1 <= gap0 else [[0.0, gap0], [gap1, w]]
	for s: Array in spans:
		var u0: float = s[0]
		var u1: float = s[1]
		var b0 := _w(u0 - (0.25 if u0 == 0.0 else 0.0), 0.25)
		var b1 := _w(u1 + (0.25 if u1 == w else 0.0), 0.25)
		var t0 := _w(u0, 0.0)
		var t1 := _w(u1, 0.0)
		_quad(Vector3(b0.x, d, b0.y), Vector3(b1.x, d, b1.y), Vector3(t1.x, d + 0.9, t1.y), Vector3(t0.x, d + 0.9, t0.y),
				Vector3(_b.x, 0.27, _b.y).normalized(), PWT_TRIM,
				Vector2(u0, d - _g), Vector2(u1, d - _g), Vector2(u1, d + 0.9 - _g), Vector2(u0, d + 0.9 - _g), d + 0.9 - _g)
		for u: float in [gap0, gap1]:
			if gap1 > gap0 and (u == u0 or u == u1):
				var f := _w(u, 0.25)
				var h := _w(u, 0.0)
				var n := Vector3(_a.x, 0.0, _a.y) * (1.0 if u == gap0 else -1.0)
				_tri(Vector3(f.x, d, f.y), Vector3(h.x, d, h.y), Vector3(h.x, d + 0.9, h.y), n, PWT_TRIM,
						Vector2(0.0, 0.0), Vector2(0.25, 0.0), Vector2(0.25, 0.9), 0.9)


## One gate tower (the photos, heights over the walk): the battered foot, the shaft to 11.7 m with
## its portals, windows and oculi, the double cornice, the belfry of three arched niches a side, the
## upper cornice and the carved crown: posts with stone balls, volutes and scrolled merlons.
func _pwt_tower(c: Vector2, r: float, g: float, d: float, south: bool) -> void:
	_g = d - PWT_WASH_SINK
	kit_flood(FLOOD_CREAM)
	kit_flood_wall(12.4 + PWT_WASH_SINK)
	_pwt_home(c)
	if d - g > 0.3:
		_lbox(0.0, 0.0, r + 0.25, r + 0.25, g - 0.5, d, PT_BASE, M_STONE)
	var road := "N" if south else "S"
	for side: String in ["N", "E", "S", "W"]:
		var w := _pwt_front(c, side, r, r)
		var m := r
		var gate := side == road or (not south and side == "W")
		_pwt_light("flood", m, d, d + 11.7, r, 0.0, false)
		if gate:
			_pwt_portal(w, d, d + 11.7)
			_pwt_batter(w, d, m - 1.15, m + 1.15)
		else:
			_kquad(0.0, w, d, d + 11.7, 0.0, PWT_STONE)
			_pwt_batter(w, d)
		if side == "E":
			_pwt_turret(m, d, g)
		elif south and side != road:
			# The red-brown doors out on the arcade's and the gallery's roofs.
			_kquad(m - 0.6, m + 0.6, d + 6.3, d + 8.55, 0.04, PWT_TRIM)
			_kquad(m - 0.45, m + 0.45, d + 6.3, d + 8.4, 0.08, PWT_DOOR)
			_pwt_oculus(m, d + 10.6, 0.24)
		else:
			_pwt_stair_light(m, d + 7.5, d + 8.75, 0.3)
			_pwt_oculus(m, d + 10.6, 0.24)
	_pwt_home(c)
	kit_moulded_cornice_ring(_rect(0.0, 0.0, r, r), d + 11.55, 0.9, 0.44, PWT_TRIM, PWT_STONE, PWT_ROOF, 0.3)
	# The belfry.
	var rb := r - 0.2
	var foot := d + 12.4
	kit_flood_wall(16.0 + PWT_WASH_SINK)
	kit_flood(FLOOD_SOFT)   # the cornice shades the belfry from the lamps at the foot: its amber slits lead
	for side: String in ["N", "E", "S", "W"]:
		_pwt_belfry_side(_pwt_front(c, side, rb, rb), foot, d + 15.35)
	_pwt_home(c)
	kit_moulded_cornice_ring(_rect(0.0, 0.0, rb, rb), d + 15.3, 0.75, 0.38, PWT_TRIM, PWT_STONE, PWT_ROOF)
	_pwt_crown(c, rb + 0.08, d + 16.0)
	if south:
		# The club in the tower: its pink sign over the walk's portal.
		_pwt_home(c)
		var at := _w(0.0, -r - 0.14)
		signs.append(["WIEŻYCZKA", Vector3(at.x, d + 6.72, at.y), Vector3(-_b.x, 0.0, -_b.y), 0.36, PWT_NEON])
	for s: float in [-1.0, 1.0]:
		_pwt_home(c)
		var k := -1.0 if south else 1.0
		_pwt_side = road + ("W" if s < 0.0 else "E")
		_pwt_lantern(_w(s * r, k * r), (_a * s + _b * k).normalized(), d)
	# The walk side's collider stops at the shaft (the plinth is 0.25 m proud): a bus in the
	# Aleje's kerb lane brushes the plinth's line by the north tower (check_drive).
	_pwt_home(c)
	var in_v := 0.15 if south else -0.15
	_collide_span(_rect(0.0, in_v, r + 0.3, r + 0.15), g - 1.0, d + 6.0)


## One side of a belfry `w` wide from y0 to y1: three round-headed niches cut 0.22 m deep between
## piers with an impost, a slim leaded slit in each, incised triangles between the arches.
func _pwt_belfry_side(w: float, y0: float, y1: float) -> void:
	var m := w * 0.5
	var sill := y0 + 0.5
	var spring := y1 - 0.88
	var rad := 0.41
	var step := minf(1.32, (w - 2.0 * rad - 0.5) * 0.5)
	var at := [m - step, m, m + step]
	_kquad(0.0, w, y0, sill, 0.0, PWT_STONE)
	_kquad(0.3, w - 0.3, sill, spring + rad, -0.22, PWT_SOFFIT)
	var left := 0.0
	for k in 4:
		var right: float = at[k] - rad if k < 3 else w
		_kquad(left, right, sill, spring, 0.0, PWT_STONE)
		_kquad(left, right, spring - 0.12, spring + 0.02, 0.05, PWT_TRIM)
		if k < 3:
			left = at[k] + rad
	kit_arch_wall(at, 0.0, w, spring, y1, rad, 0.22, PWT_STONE, PWT_SOFFIT, 4)
	for u: float in at:
		kit_arch_jambs(u, rad, sill, spring, 0.22, PWT_SOFFIT)
		_kquad(u - 0.09, u + 0.09, spring + rad - 0.02, y1 - 0.1, 0.04, PWT_TRIM)
		_face = -0.22
		_pwt_slit(u, sill + 0.28, spring + 0.08, 0.18)
		_face = 0.0
	for k in 2:
		var u: float = (at[k] + at[k + 1]) * 0.5
		_ktri(u - 0.3, y1 - 0.14, u + 0.3, y1 - 0.14, u, y1 - 0.52, 0.03, PWT_TRIM.darkened(0.08))


## The carved crown over the upper cornice: a post with a stone ball on each corner, a volute
## running down from it, two scrolled merlons a side; behind them the flat roof and its hatch.
func _pwt_crown(c: Vector2, r: float, y: float) -> void:
	kit_flood_wall(18.0 + PWT_WASH_SINK)
	_pwt_home(c)
	_cap(kit_ccw(_rect(0.0, 0.0, r, r)), y + 0.05, KRT_ROOF.darkened(0.1))
	_lbox(0.5, 0.4, 0.55, 0.4, y + 0.05, y + 0.32, KRT_ROOF.lightened(0.2))
	for cu: float in [-1.0, 1.0]:
		for cv: float in [-1.0, 1.0]:
			var u := cu * (r - 0.26)
			var v := cv * (r - 0.26)
			_prism(_rect(u, v, 0.3, 0.3), y, y + 1.12, PWT_STONE, Color(0, 0, 0, 0), M_STONE)
			_lbox(u, v, 0.36, 0.36, y + 1.12, y + 1.26, PWT_TRIM)
			kit_finial_ball(u, v, y + 1.26, 0.27, PWT_STONE)
	for side: String in ["N", "E", "S", "W"]:
		var w := _pwt_front(c, side, r, r)
		var up: Array[Vector2] = [Vector2(0.5, y + 1.02), Vector2(0.72, y + 0.97), Vector2(0.98, y + 0.5), Vector2(1.3, y + 0.38)]
		var down: Array[Vector2] = []
		for i in up.size():
			var p: Vector2 = up[up.size() - 1 - i]
			down.append(Vector2(w - p.x, p.y))
		kit_silhouette(up, y, 0.3, PWT_STONE, PWT_TRIM)
		kit_silhouette(down, y, 0.3, PWT_STONE, PWT_TRIM)
		kit_scroll_crest(1.3, w - 1.3, y, 2, 0.86, 0.3, PWT_STONE, PWT_TRIM)


## The stair turret on the river side of a tower: a bay with chamfered corners from below the deck
## (on corbels) to 9.5 m, its own cornice and a grey sheet-metal hood against the shaft.
func _pwt_turret(m: float, d: float, g: float) -> void:
	var o := _o
	var a := _a
	var out := _b
	var ring := kit_ccw(_lpoly([[m - 2.15, -0.05], [m - 2.15, 0.0], [m - 1.3, 1.2], [m + 1.3, 1.2], [m + 2.15, 0.0], [m + 2.15, -0.05]]))
	var bay := kit_ccw(_lpoly([[m - 2.15, 0.0], [m - 1.3, 1.2], [m + 1.3, 1.2], [m + 2.15, 0.0]]))
	var low := kit_ccw(_lpoly([[m - 1.5, 0.0], [m - 1.0, 0.45], [m + 1.0, 0.45], [m + 1.5, 0.0]]))
	var under := _w(m, 1.6)
	var hangs: bool = d - map.terrain_height(under.x, under.y) > 3.2
	var foot := d - 1.2 if hangs else g - 0.5
	_prism(bay, foot, d + 9.55, PWT_STONE, Color(0, 0, 0, 0), M_STONE)
	if hangs:
		_frustum(low, d - 2.6, bay, foot, PWT_TRIM)
		_soffit(low, d - 2.6, PWT_SOFFIT)
	kit_moulded_cornice_ring(ring, d + 9.45, 0.7, 0.3, PWT_TRIM, PWT_STONE, PWT_ROOF)
	var eave := kit_ccw(_lpoly([[m - 2.35, 0.0], [m - 1.42, 1.42], [m + 1.42, 1.42], [m + 2.35, 0.0]]))
	var knee := kit_ccw(_lpoly([[m - 1.75, 0.0], [m - 1.05, 0.85], [m + 1.05, 0.85], [m + 1.75, 0.0]]))
	var ridge := kit_ccw(_lpoly([[m - 1.0, 0.0], [m - 0.75, 0.1], [m + 0.75, 0.1], [m + 1.0, 0.0]]))
	_frustum(eave, d + 10.05, knee, d + 10.65, PWT_HOOD)
	_frustum(knee, d + 10.65, ridge, d + 11.4, PWT_HOOD, PWT_HOOD)
	# Its windows: two on the front, an oculus over them, one on each chamfer.
	kit_face(1.2)
	_pwt_stair_light(m, d + 2.2, d + 3.6, 0.27, false)
	_pwt_stair_light(m, d + 5.4, d + 6.7, 0.27)
	_pwt_oculus(m, d + 8.55, 0.22)
	var q0 := _w(m + 1.3, 1.2)
	var q1 := _w(m + 2.15, 0.0)
	var p0 := _w(m - 2.15, 0.0)
	var p1 := _w(m - 1.3, 1.2)
	_pwt_stair_light_on(p0, p1, d + 6.9, d + 8.2, 0.24, "En")
	_pwt_stair_light_on(q0, q1, d + 6.9, d + 8.2, 0.24, "Es")
	_o = o
	_a = a
	_b = out
	_face = 0.0


## One window in the middle of the wall a-b (its outside to the left of that direction).
func _pwt_stair_light_on(a: Vector2, b: Vector2, y0: float, y1: float, hw: float, side: String) -> void:
	_pwt_side = side
	_pwt_stair_light(kit_front(a, b) * 0.5, y0, y1, hw)


## Register the gate's bracket after the kit sets its frame in the bracket's plane.
func _pwt_lantern(at: Vector2, out: Vector2, d: float) -> void:
	var y := d + 9.2
	kit_bracket_lantern(at, out, y, KRT_LAMP)
	_pwt_light("lantern", 1.45, y + 0.6, y + 0.86, 0.19, 0.0, false)


## The arcade pavilion along the walk, west of the south tower: a blind block, then five glazed
## arches in iron lozenges between small columns over a high sill, the same on the yard side; the
## west front with its door under a lunette and the carved gable with the city's arms.
func _pwt_arcade(d: float) -> void:
	var c := PWT_ARCADE
	var hv := PWT_ARCADE_HALF.y
	var x0 := -PWT_ARCADE_HALF.x
	var x1 := PWT_ARCADE_HALF.x + 0.55   # into the tower's west wall
	_pwt_home(c)
	var ring := _rect((x0 + x1) * 0.5, 0.0, (x1 - x0) * 0.5, hv)
	var g := _ground_under(ring)
	_g = d
	kit_flood_wall(6.2)
	_lbox((x0 + x1) * 0.5, 0.0, (x1 - x0) * 0.5 + 0.12, hv + 0.12, g - 0.5, d + 0.55, PWT_TRIM, M_STONE)
	var south := _b
	for side: String in ["N", "S"]:
		var w := kit_front_out(c + PWT_AXIS * x0 + south * (hv if side == "S" else -hv),
				c + PWT_AXIS * x1 + south * (hv if side == "S" else -hv), south if side == "S" else -south)
		_pwt_side = side
		_pwt_light("flood", w * 0.5, d, d + 5.7, w * 0.5, 0.0, false)
		var at: Array = []
		for k in 5:
			var x := x0 + 3.9 + k * 1.95
			at.append(x - x0 if side == "S" else x1 - x)
		at.sort()
		var rad := 0.66
		var sill := d + 2.0
		var spring := d + 3.95
		_kquad(0.0, w, d + 0.5, sill, 0.0, PWT_STONE)
		var left := 0.0
		for k in 6:
			var right: float = at[k] - rad if k < 5 else w
			_kquad(left, right, sill, spring, 0.0, PWT_STONE)
			if k < 5:
				left = at[k] + rad
		kit_arch_wall(at, 0.0, w, spring, d + 5.72, rad, 0.32, PWT_STONE, PWT_SOFFIT, 4)
		_kbox(at[0] - 1.05, at[4] + 1.05, -0.02, 0.16, sill - 0.14, sill, PWT_TRIM)
		for k in 5:
			var u: float = at[k]
			kit_arch_jambs(u, rad, sill, spring, 0.32, PWT_SOFFIT)
			_arch_panel(_w(u, 0.0), _a, _b, rad, sill, spring, KRT_WIN, -0.32, M_STONE)
			_pwt_glow("window", u, sill, spring, rad - 0.01, -0.27, PWT_HALL)
			if side == "N":
				kit_arch_lattice(u, sill, spring, rad, 0.42, 1.2, 0.035, -0.2, KRT_FRAME.darkened(0.35))
			else:
				_kquad(u - 0.03, u + 0.03, sill, spring + rad - 0.03, -0.2, KRT_FRAME.darkened(0.35))
				_kquad(u - rad, u + rad, spring - 0.03, spring + 0.03, -0.17, KRT_FRAME.darkened(0.35))
			kit_archivolt(u, spring, spring, rad, 0.14, 0.04, PWT_TRIM, 4)
		for k in 6:
			var u: float = at[0] - 0.975 + k * 1.95
			if side == "S":
				_kquad(u - 0.15, u + 0.15, sill, spring, 0.06, PWT_TRIM)   # plain pilasters to the yard
				continue
			_prism(_circle(_w(u, -0.03), 0.24, 6), sill, spring - 0.2, PWT_STONE, Color(0, 0, 0, 0), M_STONE)
			_frustum(_square(_w(u, -0.03), 0.22), spring - 0.24, _square(_w(u, -0.03), 0.31), spring - 0.02, PWT_TRIM, PWT_TRIM)
			_ktri(u - 0.32, d + 5.42, u + 0.32, d + 5.42, u, d + 5.0, 0.03, PWT_TRIM.darkened(0.08))
	# The west front.
	var hall := _pwt_front(c, "W", -x0, hv)
	var m := hall * 0.5
	_pwt_light("flood", m, d, d + 5.7, hv, 0.0, false)
	_kquad(0.0, hall, d + 0.5, d + 5.72, 0.0, PWT_STONE)
	_arch_panel(_w(m, 0.0), _a, _b, 0.85, d, d + 3.3, KRT_WIN, 0.15, M_STONE)
	_pwt_glow("lunette", m, d + 2.75, d + 3.3, 0.8, 0.18, PWT_HALL)
	_kquad(m - 0.8, m + 0.8, d, d + 2.55, 0.18, PWT_DOOR.lerp(KRT_WIN, 0.75))
	_kquad(m - 0.85, m + 0.85, d + 2.55, d + 2.75, 0.19, PWT_TRIM)
	kit_archivolt(m, d, d + 3.3, 0.86, 0.24, 0.19, PWT_TRIM)
	_kbox(m - 0.16, m + 0.16, -0.02, 0.28, d + 4.15, d + 4.8, PWT_TRIM)
	_pwt_home(c)
	kit_moulded_cornice_ring(ring, d + 5.6, 0.7, 0.36, PWT_TRIM, PWT_STONE, PWT_ROOF)
	_cap(kit_ccw(ring), d + 6.26, PWT_ROOF)
	_pwt_arcade_top(c, x0, x1, hv, d + 6.24)
	_pwt_home(c)
	_collide_span(_rect((x0 + x1) * 0.5, 0.0, (x1 - x0) * 0.5 + 0.2, hv + 0.2), g - 1.0, d + 6.0)


## What stands on the arcade's cornice: the scrolled merlons, two posts with balls on the west
## corners, a volute sweeping down from each along the sides, and between them the gable's carved
## outline round the oval cartouche with a crown on it.
func _pwt_arcade_top(c: Vector2, x0: float, x1: float, hv: float, y: float) -> void:
	kit_flood_wall(9.2)
	var south := Vector2(-PWT_AXIS.y, PWT_AXIS.x)
	for s: float in [-1.0, 1.0]:
		var line := hv + 0.08
		var w := kit_front_out(c + PWT_AXIS * (x0 - 0.05) + south * s * line, c + PWT_AXIS * (x1 - 0.3) + south * s * line, south * s)
		var pts: Array[Vector2] = [Vector2(0.62, y + 1.62), Vector2(0.86, y + 1.5), Vector2(1.1, y + 1.08), Vector2(1.45, y + 0.76), Vector2(1.95, y + 0.62), Vector2(2.4, y + 0.38)]
		if s < 0.0:
			var flip: Array[Vector2] = []
			for i in pts.size():
				var p := pts[pts.size() - 1 - i]
				flip.append(Vector2(w - p.x, p.y))
			kit_silhouette(flip, y, 0.3, PWT_STONE, PWT_TRIM)
			kit_scroll_crest(0.0, w - 2.4, y, 7, 0.92, 0.3, PWT_STONE, PWT_TRIM)
		else:
			kit_silhouette(pts, y, 0.3, PWT_STONE, PWT_TRIM)
			kit_scroll_crest(2.4, w, y, 7, 0.92, 0.3, PWT_STONE, PWT_TRIM)
		_pwt_home(c)
		_prism(_rect(x0 + 0.28, s * (hv - 0.24), 0.36, 0.36), y, y + 1.9, PWT_STONE, Color(0, 0, 0, 0), M_STONE)
		_lbox(x0 + 0.28, s * (hv - 0.24), 0.45, 0.45, y + 1.9, y + 2.06, PWT_TRIM)
		_prism(_circle(_w(x0 + 0.28, s * (hv - 0.24)), 0.15, 4), y + 2.06, y + 2.22, PWT_TRIM, Color(0, 0, 0, 0), M_STONE)
		kit_finial_ball(x0 + 0.28, s * (hv - 0.24), y + 2.2, 0.34, PWT_STONE)
	var w := _pwt_front(c, "W", -x0 + 0.02, hv)
	var m := w * 0.5
	var half := [Vector2(0.58, 0.75), Vector2(0.85, 0.95), Vector2(1.05, 1.35), Vector2(1.3, 1.5), Vector2(1.5, 1.95), Vector2(1.8, 2.2), Vector2(2.02, 2.5), Vector2(m, 2.56)]
	var outline: Array[Vector2] = []
	for p: Vector2 in half:
		outline.append(Vector2(p.x, y + p.y))
	for i in range(half.size() - 2, -1, -1):
		outline.append(Vector2(w - half[i].x, y + half[i].y))
	kit_silhouette(outline, y, 0.34, PWT_STONE, PWT_TRIM)
	kit_cartouche(m, y + 0.35, 1.25, 1.65, PWT_STONE)
	_ktri(m - 0.24, y + 0.95, m + 0.24, y + 0.95, m, y + 1.6, 0.12, PWT_TRIM.darkened(0.12))   # the mermaid, as a relief
	_kbox(m - 0.36, m + 0.36, -0.42, 0.12, y + 2.1, y + 2.32, PWT_TRIM)
	for k in 3:
		_kbox(m - 0.34 + k * 0.26, m - 0.18 + k * 0.26, -0.3, 0.06, y + 2.32, y + 2.62, PWT_TRIM)
	# Carved leaves either side of it.
	for s: float in [-1.0, 1.0]:
		for k in 3:
			var u := m + s * (0.78 + k * 0.28)
			_kdiag(u + s * 0.12, y + 0.12, u - s * 0.1, y + 0.9 - k * 0.2, 0.06, 0.05, PWT_TRIM)


## The gallery south of the tower: an open loggia at deck level, six round arches on Corinthian
## columns over a stone balustrade to the river, seven to the yard, pendant lamps under its
## ceiling, scrolled merlons with balls; below the deck a wall of red rubble stone with white
## framed arches on a granite foot.
func _pwt_gallery(d: float) -> void:
	var u0 := -PWT_WING_HALF.x + 0.15   # the tower's south wall
	var ue := 5.4                         # the pavilion's north wall, river side
	var uw := 9.6                         # the same on the yard side
	var ve := -2.5
	var vw := 2.2
	var o := PWT_WING
	var frame := func() -> void: kit_front(o, o + Vector2(-PWT_AXIS.y, PWT_AXIS.x))   # +u south, +v west
	frame.call()
	var body := _lpoly([[u0, ve], [ue, ve], [ue, -1.9], [uw, -1.9], [uw, vw], [u0, vw]])
	var g := _ground_under(body)
	_g = g
	kit_flood_wall(0.0)
	_prism(body, g - 0.5, d, PWT_STONE, PWT_FLOOR, M_STONE, M_STONE)
	_g = d
	kit_flood_wall(6.2)
	var east := PWT_AXIS
	for side: String in ["E", "W"]:
		var river := side == "E"
		var v := ve if river else vw
		var end := ue if river else uw
		var a := o + Vector2(-PWT_AXIS.y, PWT_AXIS.x) * u0 - PWT_AXIS * v
		var b := o + Vector2(-PWT_AXIS.y, PWT_AXIS.x) * end - PWT_AXIS * v
		var w := kit_front_out(a, b, east if river else -east)
		_pwt_side = side
		_pwt_light("flood", w * 0.5, d, d + 5.7, w * 0.5, 0.0, false)
		var n := 6 if river else 7
		var pier := 0.3
		var bay := (w - 2.0 * pier) / n
		var rad := bay * 0.5 - 0.2
		var spring := d + 3.62
		var at: Array = []
		for k in n:
			at.append(pier + (k + 0.5) * bay)
		kit_arch_wall(at, 0.0, w, spring, d + 5.72, rad, 0.44, PWT_STONE, PWT_SOFFIT, 5, true)
		for e: float in [pier * 0.5 + 0.05, w - pier * 0.5 - 0.05]:
			_kbox(e - 0.2, e + 0.2, -0.44, 0.0, d, spring, PWT_STONE)
		for k in range(1, n):
			kit_column(pier + k * bay, -0.22, d, spring, PWT_STONE, 0.27, Order.CORINTHIAN)
		for k in n:
			kit_archivolt(at[k], spring, spring, rad, 0.13, 0.04, PWT_TRIM, 5)
			_kquad(at[k] - 0.1, at[k] + 0.1, spring + rad - 0.05, d + 5.5, 0.07, PWT_TRIM)
			if river:
				# The balustrade between the columns.
				var b0: float = at[k] - bay * 0.5 + 0.2
				var b1: float = at[k] + bay * 0.5 - 0.2
				_kbox(b0, b1, -0.32, -0.12, d + 0.84, d + 0.98, PWT_TRIM)
				for j in 5:
					var bu := lerpf(b0, b1, (j + 0.5) / 5.0)
					_kquad(bu - 0.09, bu + 0.09, d, d + 0.84, -0.22, PWT_STONE)
		for k in n + 1:
			var tu := clampf(pier + k * bay, 0.45, w - 0.45)
			_ktri(tu - 0.36, d + 5.42, tu + 0.36, d + 5.42, tu, d + 4.92, 0.03, PWT_TRIM.darkened(0.08))
	frame.call()
	_flood = false
	_soffit(body, d + 5.35, PWT_SOFFIT.lightened(0.2))
	for k in 6:
		var u := u0 + 0.3 + (k + 0.5) * (ue - u0 - 0.6) / 6.0
		var lamp := _w(u, (ve + vw) * 0.5)
		_kquad(u - 0.02, u + 0.02, d + 3.62, d + 5.35, (ve + vw) * 0.5, PAL_IRON)
		_prism(_circle(lamp, 0.2, 6), d + 3.3, d + 3.62, KRT_LAMP, PAL_IRON, M_STONE if lights_out else M_LAMP, M_STONE)
		_pwt_side = "in"
		_pwt_light("pendant", u, d + 3.3, d + 3.62, 0.2, (ve + vw) * 0.5, false)
	if not lights_out:
		# The floor under the pendants.
		var p := [_w(u0 + 0.1, ve + 0.5), _w(ue + 0.05, ve + 0.5), _w(uw, vw - 0.5), _w(u0 + 0.1, vw - 0.5)]
		var keep := _mode
		_mode = M_NIGHT_LAMP
		_quad(Vector3(p[0].x, d + 0.05, p[0].y), Vector3(p[1].x, d + 0.05, p[1].y), Vector3(p[2].x, d + 0.05, p[2].y),
				Vector3(p[3].x, d + 0.05, p[3].y), Vector3.UP, PWT_POOL)
		_mode = keep
	_flood = true
	kit_moulded_cornice_ring(body, d + 5.6, 0.7, 0.36, PWT_TRIM, PWT_STONE, PWT_ROOF)
	_cap(kit_ccw(body), d + 6.26, PWT_ROOF)
	kit_flood_wall(8.0)
	for side: String in ["E", "W"]:
		var river := side == "E"
		var v := ve - 0.08 if river else vw + 0.08
		var a := o + Vector2(-PWT_AXIS.y, PWT_AXIS.x) * (u0 + 0.1) - PWT_AXIS * v
		var b := o + Vector2(-PWT_AXIS.y, PWT_AXIS.x) * ((ue if river else uw) - 0.05) - PWT_AXIS * v
		var w := kit_front_out(a, b, east if river else -east)
		kit_scroll_crest(0.0, w, d + 6.24, 7 if river else 9, 0.92, 0.3, PWT_STONE, PWT_TRIM, 3)
	if d - g > 5.0:
		_pwt_rubble(o, u0, ue, ve, g, d)
	frame.call()
	_collide_span(body, g - 1.0, d + 6.0)


## The river face under the gallery: the red rubble panel between white bands, two tall arches, a
## lower one and two small windows in white quoined frames, the granite foot.
func _pwt_rubble(o: Vector2, u0: float, ue: float, ve: float, g: float, d: float) -> void:
	var south := Vector2(-PWT_AXIS.y, PWT_AXIS.x)
	var w := kit_front_out(o + south * u0 - PWT_AXIS * ve, o + south * ue - PWT_AXIS * ve, PWT_AXIS)
	_pwt_side = "low"
	kit_flood_wall(0.0)
	_g = g
	_kbox(0.0, w, -0.02, 0.2, g - 0.5, g + 1.5, KRT_GRANITE)
	_kquad(0.35, w - 0.35, g + 1.5, d - 0.55, 0.04, PWT_RUBBLE)
	_kbox(0.0, w, -0.02, 0.24, d - 0.4, d - 0.05, PWT_TRIM)
	var s := kit_front_out(o + south * u0 - PWT_AXIS * ve, o + south * ue - PWT_AXIS * ve, PWT_AXIS)
	var from_north := func(u: float) -> float:
		return s - (u - u0) if _a.dot(south) < 0.0 else u - u0
	for hole: Array in [[-7.6, 0.85, 2.0, 5.0], [-4.6, 0.85, 2.0, 5.0], [-1.7, 0.75, 1.8, 3.9], [1.1, 0.32, 3.2, 4.4], [3.4, 0.32, 3.2, 4.4]]:
		var u: float = from_north.call(hole[0])
		var hw: float = hole[1]
		var y0: float = g + float(hole[2])
		var y1: float = minf(g + float(hole[3]), d - 1.5 - hw)
		_arch_panel(_w(u, 0.0), _a, _b, hw, y0, y1, KRT_WIN, 0.09, M_STONE)
		kit_archivolt(u, y0, y1, hw - 0.01, 0.26, 0.12, PWT_STONE, 6)
		_kquad(u - hw - 0.3, u + hw + 0.3, y0 - 0.2, y0, 0.14, PWT_TRIM)
		for q in 4:
			for e: float in [-1.0, 1.0]:
				var qy := lerpf(y0, y1, (q + 0.25) / 4.0)
				_kquad(u + e * (hw + 0.36) - 0.12, u + e * (hw + 0.36) + 0.12, qy, qy + 0.3, 0.075, PWT_STONE)
		_pwt_light("window", u, y0, y1 + hw, hw, 0.115)


## The pavilion that closes the gallery, an L round its south end: a lower stage to the gallery's
## cornice, an upper one with groups of round-headed slits, its own cornice and scrolled crest with
## balls on the corners.
func _pwt_pavilion(d: float) -> void:
	kit_front(PWT_WING, PWT_WING + Vector2(-PWT_AXIS.y, PWT_AXIS.x))
	var ring := kit_ccw(_lpoly(PWT_PAVILION))
	var g := _ground_under(ring)
	_g = g
	kit_flood_wall(0.0)
	_prism(ring, g - 0.5, d, PWT_STONE, Color(0, 0, 0, 0), M_STONE)
	_g = d
	kit_flood_wall(9.0)
	_prism(ring, d, d + 8.75, PWT_STONE, Color(0, 0, 0, 0), M_STONE)
	kit_moulded_cornice_ring(ring, d + 5.6, 0.7, 0.32, PWT_TRIM, PWT_STONE, PWT_ROOF)
	kit_moulded_cornice_ring(ring, d + 8.55, 0.7, 0.34, PWT_TRIM, PWT_STONE, PWT_ROOF)
	_cap(ring, d + 9.2, PWT_ROOF)
	var o := _o
	var a := _a
	var b := _b
	# [corner, corner, side, groups of slits up, small windows [u share, y0, y1], crest merlons]
	for e: Array in [[0, 1, "E", [0.24, 0.7], [[0.24, 1.3, 2.4], [0.24, 3.9, 5.0], [0.7, 3.9, 5.0]], 5],
			[1, 2, "S", [0.5], [[0.5, 1.6, 2.7]], 5],
			[2, 3, "W", [0.5], [[0.5, 3.9, 5.0], [0.5, 1.4, 2.5]], 2],
			[3, 4, "Ny", [0.38], [[0.38, 3.9, 5.0]], 4],
			[5, 0, "N", [0.5], [[0.5, 3.9, 5.0], [0.5, 1.3, 2.4]], 2]]:
		_o = o
		_a = a
		_b = b
		var pa: Array = PWT_PAVILION[e[0]]
		var pb: Array = PWT_PAVILION[e[1]]
		var p := _w(pa[0], pa[1])
		var q := _w(pb[0], pb[1])
		var out := _out(ring, p, q)
		var w := kit_front_out(p, q, out)
		_pwt_side = e[2]
		var turn := _o != p   # u runs from the far corner: shares are given from the first
		_pwt_light("flood", w * 0.5, d, d + 8.6, w * 0.5, 0.0, false)
		for share: float in e[3]:
			var m := w * (1.0 - share if turn else share)
			for k: float in [-0.75, 0.0, 0.75] if w > 4.5 else [-0.45, 0.45]:
				_pwt_slit(m + k, d + 6.75, d + 7.75, 0.17, "slit")
			_kquad(m - 1.1, m + 1.1, d + 6.5, d + 6.66, 0.05, PWT_TRIM)
		for win: Array in e[4]:
			_pwt_stair_light(w * (1.0 - float(win[0]) if turn else float(win[0])), d + float(win[1]), d + float(win[2]), 0.27, float(win[1]) > 3.0)
		if e[2] == "E" and d - g > 5.0:
			# The yard's entrance: a door under a fanlight in one arch, with its keystone.
			_arch_panel(_w(w * 0.5, 0.0), _a, _b, 0.95, g, g + 3.2, KRT_WIN, 0.07, M_STONE)
			kit_archivolt(w * 0.5, g, g + 3.2, 0.94, 0.26, 0.1, PWT_TRIM)
			_kquad(w * 0.5 - 0.93, w * 0.5 + 0.93, g, g + 2.6, 0.12, PWT_DOOR)
			_kbox(w * 0.5 - 0.17, w * 0.5 + 0.17, -0.02, 0.28, g + 4.05, g + 4.7, PWT_TRIM)
			_pwt_glow("lunette", w * 0.5, g + 2.75, g + 3.2, 0.91, 0.12, PWT_STAIR)
		kit_flood_wall(10.4)
		_face = 0.05
		kit_scroll_crest(0.4, w - 0.4, d + 9.18, e[5], 0.9, 0.3, PWT_STONE, PWT_TRIM)
		_face = 0.0
		kit_flood_wall(9.0)
	_o = o
	_a = a
	_b = b
	kit_flood_wall(10.4)
	var mid := _centre(ring)
	for i in PWT_PAVILION.size():
		var p: Array = PWT_PAVILION[i]
		if i == 4:
			continue   # the inner corner has none
		var q := _w(p[0], p[1])
		var inward := _ring_out(ring, -0.22)
		var at := q
		for r: Vector2 in inward:
			if r.distance_to(q) < at.distance_to(q) or at == q:
				at = r
		_prism(_square(at, 0.27), d + 9.15, d + 10.1, PWT_STONE, Color(0, 0, 0, 0), M_STONE)
		_prism(_square(at, 0.35), d + 10.1, d + 10.22, PWT_TRIM, PWT_TRIM, M_STONE, M_STONE)
		var l := _local(at)
		kit_finial_ball(l.x, l.y, d + 10.22, 0.25, PWT_STONE)
	_collide_span(ring, g - 1.0, d + 6.0)


## The toilet kiosk on the square west of the station (Mapillary 2026-05 and 2026-06): a plain drum
## of pale concrete 3 m tall, two round ends on a short straight middle, with a narrow door slot
## towards the station and no window.
func _pwt_kiosk() -> void:
	_pwt_home(PWT_KIOSK)
	_g = _ground_under(_circle(PWT_KIOSK, PWT_KIOSK_R, 8))
	var pts: Array = []
	for k in 14:
		var a := TAU * (k % 7) / 12.0 + (-PI * 0.5 if k < 7 else PI * 0.5)
		pts.append([cos(a) * 1.35 + (0.35 if k < 7 else -0.35), sin(a) * 1.35])
	var ring := kit_ccw(_lpoly(pts))
	_prism(ring, _g - 0.3, _g + 3.0, PWT_CONCRETE, PWT_CONCRETE.darkened(0.12), M_STONE, M_STONE)
	_pwt_front(PWT_KIOSK, "E", 1.7, 0.6)
	_kquad(0.3, 0.9, _g, _g + 2.2, 0.03, KRT_WIN)
	_kquad(0.35, 0.85, _g, _g + 2.14, 0.06, PWT_CONCRETE.darkened(0.35))
	_collide(ring)


# --- The river's barges (2026-11-01, docs/landmarks/specs/barki.md) ---------------------------

## OSM name (or "" for the unnamed one) -> site key; the unnamed white barge is told apart by
## where it lies (the northernmost "boat" by the Old Town, at river km 512).
const BARGE_NAMES := {"Wieczór nad Wisłą": "barka_wieczor", "Marina Warszawa": "barka_marina", "Kaskada": "barka_kaskada",
		"River Cafe": "barka_rzeczna"}
const BARGE_WHITE_AT := Vector2(-465.0, -1848.0)
## Barges OSM still maps that are gone (site key): the outline keeps its site, so no building stands in the
## river, but nothing is built and it has no card. `barka_marina` (OSM "Marina Warszawa", 40 x 11 m off the
## Patton quay steps): not in F's 2026 aerial nor in the 3D Tiles (refs/bella, refs/pawilon_scene; F
## 2026-12-11). Take its key out to bring the barge back.
const BARGE_GONE := ["barka_marina"]
## The floating sauna in the houseboat harbour (OSM a 3.6 m pavilion, mapped as a building on the
## water): it gets a houseboat's hull and cabin (build 20 hunt C21).
const SAUNA_NAME := "Sauna Wisła"
## A mapped boat wider than this is two hulls moored side by side (River Cafe: two white
## riverboats, 35 and 55 m, in one outline): `_barge_split` cuts it in two.
const BARGE_ONE_W := 13.0
## The bar barges built from their OSM outline, in build order.
const BARGE_KEYS: Array[String] = ["barka_wieczor", "barka_biala", "barka_marina", "barka_kaskada", "barka_rzeczna"]
## Per barge: hull, antifouling band, deck timber, the deckhouse's frame, its glass, the roof,
## the umbrellas, the neon word and tube, where the deckhouse sits along the hull (u0, u1 as
## fractions of the length from the -u end), and whether its roof is a terrace with umbrellas.
const BARGE_STYLE := {
	"barka_wieczor": {"hull": Color("#1f2f4a"), "band": Color("#7a2a22"), "deck": Color("#9a7451"),
			"frame": Color("#eef0ee"), "glass": Color("#5d7f8f"), "roof": Color("#b48a62"),
			"brella": Color("#efe6cf"), "word": "WIECZOREK", "tube": Color(1.0, 0.62, 0.25),
			"house": Vector2(0.38, 0.86), "terrace": true, "stalls": 0},
	"barka_biala": {"hull": Color("#ecebe6"), "band": Color("#3c4148"), "deck": Color("#a07a55"),
			"frame": Color("#f4f4f1"), "glass": Color("#6a8894"), "roof": Color("#d8d6cf"),
			"brella": Color("#ffffff"), "word": "BARKA", "tube": Color(0.25, 0.85, 1.0),
			"house": Vector2(0.70, 0.95), "terrace": true, "stalls": 3},
	# The two-deck white party barge below Most Świętokrzyski (F's photo, 2026-11-02): a white
	# lower storey with warm windows, an open upper deck behind a railing under a canopy, bulbs.
	"barka_marina": {"hull": Color("#f1f2ef"), "band": Color("#1d3557"), "deck": Color("#b08a60"),
			"frame": Color("#f5f4ee"), "glass": Color("#b9805a"), "roof": Color("#e9e7e1"),
			"brella": Color("#22406b"), "word": "MARINKA", "tube": Color(1.0, 0.55, 0.3),
			"house": Vector2(0.14, 0.92), "terrace": true, "stalls": 0, "canopy": true},
	# Majami Wawa's floating pontoon (F's photos, 2026-11-07): a white two-storey pontoon, glass
	# below, an open upper deck with navy planks behind a white tube railing, orange lifebuoys.
	"port_majami": {"hull": Color("#f3f3f0"), "band": Color("#1d2f52"), "deck": Color("#23324f"),
			"frame": Color("#f7f7f4"), "glass": Color("#7d98a4"), "roof": Color("#24345a"),
			"brella": Color("#f2f0ea"), "word": "MAJAMI", "tube": Color(1.0, 0.45, 0.35),
			"house": Vector2(0.12, 0.78), "terrace": true, "stalls": 0},
	"barka_kaskada": {"hull": Color("#1c1d1f"), "band": Color("#5b2320"), "deck": Color("#6f5a46"),
			"frame": Color("#e6e6e2"), "glass": Color("#3d4f58"), "roof": Color("#2a2b2e"),
			"brella": Color("#26272a"), "word": "KASKADKA", "tube": Color(1.0, 1.0, 1.0),
			"house": Vector2(0.08, 0.72), "terrace": false, "stalls": 0},
	# River Cafe below Most Śląsko-Dąbrowski (Mapillary 2007 and 2020, build 20 M5): two white
	# riverboats moored side by side, a glazed lower deck and an open upper deck under a canopy.
	"barka_rzeczna": {"hull": Color("#f0f1ee"), "band": Color("#2b3a4f"), "deck": Color("#a5805b"),
			"frame": Color("#f6f6f2"), "glass": Color("#7f9aa6"), "roof": Color("#e4e2dc"),
			"brella": Color("#f2f0ea"), "word": "RZECZNA", "tube": Color(0.4, 0.8, 1.0),
			"house": Vector2(0.10, 0.88), "terrace": true, "stalls": 0, "canopy": true},
}
const BARGE_DRAFT := 0.5       # the hull's bottom under the water (into the river bed's drape)
const BARGE_BAND := 0.3        # the antifouling band's top over the water
const BARGE_HOUSE_H := 2.8     # the deckhouse's glass storey
const BARGE_ROOF := 0.25       # its roof slab
const BARGE_RAIL := 1.0        # bulwarks and railings
const BARGE_GANG_W := 1.4      # the gangway's width

const BARGE_FLAG_W := Color("#f2f2f2")
const BARGE_FLAG_R := Color("#d4213d")
const BARGE_STALLS := [Color("#e8b431"), Color("#d4483b"), Color("#3f9a76")]
## The houseboats' cabins: painted timber.
const HOUSEBOAT_WALLS := [Color("#6e4f3a"), Color("#4b6b7a"), Color("#c9c1ad"), Color("#7b8a5e"), Color("#9a4d3c")]


func _find_barges() -> void:
	var homes: Array[PackedVector2Array] = []
	var white_d := INF
	var white := PackedVector2Array()
	var named := {}
	for bld in data.get("buildings", []):
		var kind := str(bld.get("kind", ""))
		if str(bld.get("name", "")) == SAUNA_NAME:
			kind = "houseboat"
		if kind != "boat" and kind != "houseboat":
			continue
		var q := _pts(bld["p"])
		if q.size() < 3:
			continue
		if kind == "houseboat":
			homes.append(q)
			continue
		var name := str(bld.get("name", ""))
		if BARGE_NAMES.has(name):
			named[BARGE_NAMES[name]] = q
		elif name == "" and _centre(q).distance_to(BARGE_WHITE_AT) < white_d:
			white_d = _centre(q).distance_to(BARGE_WHITE_AT)
			white = q
	if white_d < 30.0:
		named["barka_biala"] = white
	for key: String in BARGE_KEYS:
		if not named.has(key):
			continue
		var q: PackedVector2Array = named[key]
		_add_site(key, [_largest(Geometry2D.offset_polygon(q, 1.0, Geometry2D.JOIN_MITER))])
		if not sites.is_empty() and sites[-1]["key"] == key:
			if key in BARGE_GONE:
				sites[-1]["gone"] = true
			var hulls := _barge_split(q)
			sites[-1]["frame"] = _barge_frame(hulls[0])
			if hulls.size() > 1:
				var frames: Array = []
				for h: PackedVector2Array in hulls:
					frames.append(_barge_frame(h))
				sites[-1]["frames"] = frames
	if not homes.is_empty():
		var zone: Array = []
		var frames: Array = []
		for q in homes:
			zone.append(_largest(Geometry2D.offset_polygon(q, 0.8, Geometry2D.JOIN_MITER)))
			frames.append(_barge_frame(q))
		_add_site("houseboats", zone)
		if not sites.is_empty() and sites[-1]["key"] == "houseboats":
			sites[-1]["frames"] = frames


## The outline cut into its hulls: itself when its box is one hull wide, else the two runs of its
## ring (cut at two corners) whose boxes cover the least, when both are one hull wide. Static and
## pure, so check_sites runs it on the map's boats.
static func _barge_split(q: PackedVector2Array) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = [q]
	var whole: Array = _barge_frame(q)
	if whole.is_empty() or float(whole[4]) * 2.0 <= BARGE_ONE_W:
		return out
	var n := q.size()
	var best := INF
	for i in n:
		for j in range(i + 3, i + n - 2):
			var a := PackedVector2Array()
			var b := PackedVector2Array()
			for k in range(i, j):
				a.append(q[k % n])
			for k in range(j, i + n):
				b.append(q[k % n])
			var fa: Array = _barge_frame(a)
			var fb: Array = _barge_frame(b)
			if fa.is_empty() or fb.is_empty():
				continue
			if float(fa[4]) * 2.0 > BARGE_ONE_W or float(fb[4]) * 2.0 > BARGE_ONE_W:
				continue
			var cover := float(fa[3]) * float(fa[4]) + float(fb[3]) * float(fb[4])
			if cover < best:
				best = cover
				out = [a, b]
	return out


## Set the local frame from a barge's box and return the water's level under it (the lowest
## ground under its corners and centre: the river's drape, not the bank's).
func _barge_set(f: Array) -> float:
	_o = f[0]
	_a = f[1]
	_b = f[2]
	var hu: float = f[3]
	var hv: float = f[4]
	var g := INF
	for p in [_w(0.0, 0.0), _w(-hu, -hv), _w(hu, -hv), _w(hu, hv), _w(-hu, hv)]:
		g = minf(g, map.terrain_height(p.x, p.y))
	_g = g
	return g


## The hull's plan: the box with its ends raked (chamfered corners).
func _barge_hull(hu: float, hv: float, r: float) -> PackedVector2Array:
	return PackedVector2Array([_w(-hu, -hv + r), _w(-hu + r, -hv), _w(hu - r, -hv), _w(hu, -hv + r),
			_w(hu, hv - r), _w(hu - r, hv), _w(-hu + r, hv), _w(-hu, hv - r)])


## Which long side faces the bank (+1 or -1): the side whose points lie less far into the water.
func _barge_shore_side(hu: float, hv: float) -> float:
	if not map.has_method("shore_distance"):
		return 1.0
	var plus := 0.0
	var minus := 0.0
	for u in [-hu * 0.5, 0.0, hu * 0.5]:
		var p := _w(u, hv + 4.0)
		var m := _w(u, -hv - 4.0)
		plus += map.shore_distance(p.x, p.y)
		minus += map.shore_distance(m.x, m.y)
	return 1.0 if plus <= minus else -1.0


## A low wall (a bulwark, a railing) round a local rectangle, `t` thick, with a gap from gu0 to
## gu1 on the side v = gs * v1 (gs 0: none). The long sides run the whole length, the ends fit
## between them, so no two tops overlap.
func _barge_rail(u0: float, u1: float, v0: float, v1: float, y: float, h: float, t: float, col: Color,
		gs := 0.0, gu0 := 0.0, gu1 := 0.0) -> void:
	var top := col.lightened(0.1)
	for side: float in [-1.0, 1.0]:
		var vc := (v1 - t * 0.5) if side > 0.0 else (v0 + t * 0.5)
		if gs != 0.0 and signf(gs) == side and gu1 > gu0:
			if gu0 - u0 > 0.3:
				_lbox((u0 + gu0) * 0.5, vc, (gu0 - u0) * 0.5, t * 0.5, y, y + h, col, M_STONE, top)
			if u1 - gu1 > 0.3:
				_lbox((gu1 + u1) * 0.5, vc, (u1 - gu1) * 0.5, t * 0.5, y, y + h, col, M_STONE, top)
		else:
			_lbox((u0 + u1) * 0.5, vc, (u1 - u0) * 0.5, t * 0.5, y, y + h, col, M_STONE, top)
	for end: float in [-1.0, 1.0]:
		var uc := (u1 - t * 0.5) if end > 0.0 else (u0 + t * 0.5)
		_lbox(uc, (v0 + v1) * 0.5, t * 0.5, (v1 - v0) * 0.5 - t, y, y + h, col, M_STONE, top)


## A bar counter at a local spot (half sizes hu, hv): dark timber under a light top.
func _barge_bar(u: float, v: float, hu: float, hv: float, y: float, wood: Color) -> void:
	_lbox(u, v, hu, hv, y, y + 1.1, wood.darkened(0.35), M_STONE, wood.lightened(0.25))


## A festoon of warm bulbs from p to q, sagging `sag` in the middle: the wire in short pieces
## and a bulb at every joint (they glow at night: M_LAMP).
func _barge_festoon(p: Vector3, q: Vector3, sag: float, n: int) -> void:
	var prev := p
	for k in range(1, n + 1):
		var t := float(k) / n
		var at := p.lerp(q, t) - Vector3.UP * sag * 4.0 * t * (1.0 - t)
		_beam(prev, at, 0.03, BARGE_POST, false)
		if k < n:
			var keep := _mode
			_mode = M_LAMP
			var col := BARGE_BULB if k % 2 == 0 else BARGE_BULB_2
			var sq := PackedVector2Array([Vector2(at.x - 0.07, at.z - 0.07), Vector2(at.x + 0.07, at.z - 0.07),
					Vector2(at.x + 0.07, at.z + 0.07), Vector2(at.x - 0.07, at.z + 0.07)])
			_prism(sq, at.y - 0.16, at.y - 0.02, col, col, M_LAMP, M_LAMP)
			_mode = keep
		prev = at


## A post for the festoons at a local spot, from y up h.
func _barge_post(u: float, v: float, y: float, h: float) -> Vector3:
	_prism(_rect(u, v, 0.05, 0.05), y, y + h, BARGE_POST, BARGE_POST, M_STONE, M_STONE)
	var p := _w(u, v)
	return Vector3(p.x, y + h, p.y)


## The gangway from the deck's edge at u on side s out to the bank: a timber ramp with two
## handrails, from the first dry point the water map knows (4 m when it knows none).
func _barge_gangway(u: float, s: float, hv: float, deck: float) -> void:
	var reach := 4.0
	var bank := deck
	if map.has_method("shore_distance"):
		var t := 0.5
		while t <= 24.0:
			var p := _w(u, s * (hv + t))
			if map.shore_distance(p.x, p.y) <= 0.05:
				reach = t + 1.0
				var e := _w(u, s * (hv + reach))
				bank = clampf(map.terrain_height(e.x, e.y) + 0.05, deck - 1.5, deck + 2.5)
				break
			t += 0.5
	var w := BARGE_GANG_W * 0.5
	var a0 := _w(u - w, s * hv)
	var a1 := _w(u + w, s * hv)
	var b0 := _w(u - w, s * (hv + reach))
	var b1 := _w(u + w, s * (hv + reach))
	var p0 := Vector3(a0.x, deck + 0.05, a0.y)
	var p1 := Vector3(a1.x, deck + 0.05, a1.y)
	var q0 := Vector3(b0.x, bank, b0.y)
	var q1 := Vector3(b1.x, bank, b1.y)
	# Solid from below and from the side: where the bank is low a car drove through the ramp (check_colliders.gd kind T).
	if map.has_method("_solid"):
		for e: Array in [[p0, q0], [p1, q1], [q0, q1]]:
			var lo0 := Vector3(e[0].x, deck - 3.0, e[0].z)
			var lo1 := Vector3(e[1].x, deck - 3.0, e[1].z)
			map._solid(&"landmark", [lo0, lo1, e[1], lo0, e[1], e[0]], _r2)
	var up := (q0 - p0).cross(p1 - p0).normalized()
	if up.y < 0.0:
		up = -up
	var down := Vector3.UP * 0.18
	var wood := Color("#8a6a4c")
	_mode = M_STONE
	_quad(p0, p1, q1, q0, up, wood)
	var side := Vector3(_a.x, 0.0, _a.y)
	_quad(p0 - down, q0 - down, q0, p0, -side, wood.darkened(0.3))
	_quad(p1 - down, q1 - down, q1, p1, side, wood.darkened(0.3))
	for e: Array in [[p0, q0], [p1, q1]]:
		var ps: Vector3 = e[0]
		var qs: Vector3 = e[1]
		_beam(ps, ps + Vector3.UP * 1.0, 0.05, BARGE_POST)
		_beam(qs, qs + Vector3.UP * 1.0, 0.05, BARGE_POST)
		_beam(ps + Vector3.UP * 1.0, qs + Vector3.UP * 1.0, 0.05, Color("#c9ccd0"))


## A bar barge: every hull of the site (two for River Cafe), the neon name on the first.
func _build_barge(site: Dictionary) -> void:
	if site.get("gone", false):
		return  # BARGE_GONE: the outline is held, nothing built
	var first := true
	for f: Array in site.get("frames", [site["frame"]]):
		_barge_one(site, f, first)
		first = false


func _barge_one(site: Dictionary, f: Array, named: bool) -> void:
	var sty: Dictionary = BARGE_STYLE[site["key"]]
	var g := _barge_set(f)
	var hu: float = f[3]
	var hv: float = f[4]
	var none := Color(0, 0, 0, 0)
	var deck := g + BARGE_FREEBOARD
	var r := minf(1.6, hv * 0.4)
	# The hull: the antifouling band at the waterline, the hull's paint, the timber deck.
	var hull := _barge_hull(hu, hv, r)
	_prism(hull, g - BARGE_DRAFT, g + BARGE_BAND, sty["band"], none, M_STONE)
	_prism(hull, g + BARGE_BAND, deck, sty["hull"], sty["deck"], M_STONE, M_STONE)
	_collide(hull)
	var s := _barge_shore_side(hu, hv)
	# The deckhouse: glass between the frame's mullions, the roof slab on a small overhang.
	var hs: Vector2 = sty["house"]
	var u0 := -hu + 2.0 * hu * hs.x
	var u1 := -hu + 2.0 * hu * hs.y
	var hvh := hv - 0.8
	var house := _rect((u0 + u1) * 0.5, 0.0, (u1 - u0) * 0.5, hvh)
	var top := deck + BARGE_HOUSE_H
	_prism(house, deck, top, sty["glass"], none, M_PAVILION)
	_mode = M_STONE
	_mullions(house, deck, top, 1.8, 0.05, sty["frame"])
	var roof := _rect((u0 + u1) * 0.5, 0.0, (u1 - u0) * 0.5 + 0.25, hvh + 0.25)
	_prism(roof, top, top + BARGE_ROOF, sty["frame"], sty["roof"], M_STONE, M_STONE)
	var terr := top + BARGE_ROOF
	# The open deck's bulwark round the hull, a gap for the gangway on the bank's side.
	var gu := (-hu + r + u0) * 0.5 if u0 + hu > 5.0 else (u1 + hu - r) * 0.5
	var gw := BARGE_GANG_W * 0.5 + 0.1
	var rail: Color = (sty["hull"] as Color).lightened(0.06) if (sty["hull"] as Color).v < 0.5 else sty["band"]
	_barge_rail(-hu + r, hu - r, -hv + 0.05, hv - 0.05, deck, BARGE_RAIL, 0.12, rail,
			s, gu - gw, gu + gw)
	_barge_gangway(gu, s, hv, deck)
	# The open decks either side of the deckhouse: tables under umbrellas, a bar on the longer one.
	var fore := Vector2(-hu + r + 0.6, u0 - 0.5)
	var aft := Vector2(u1 + 0.5, hu - r - 0.6)
	var big := fore if fore.y - fore.x >= aft.y - aft.x else aft
	for span: Vector2 in [fore, aft]:
		var length := span.y - span.x
		if length < 3.5:
			continue
		var stalls: int = sty["stalls"] if span == big else 0
		if span == big:
			# The bar across the open deck's house end, its back to the deckhouse.
			var bu := span.y - 0.8 if span == fore else span.x + 0.8
			_barge_bar(bu, 0.0, 0.35, minf(hv - 1.6, 2.4), deck, sty["deck"])
		# Food stalls along the bank's side (the white barge): coloured kiosks with a lit hatch.
		for k in stalls:
			var su := span.x + 1.6 + k * 3.6
			if su + 1.4 > span.y - 2.0:
				break
			var col: Color = BARGE_STALLS[k % BARGE_STALLS.size()]
			_lbox(su, -s * (hv - 1.4), 1.3, 0.9, deck, deck + 2.4, col, M_STONE, col.darkened(0.15))
			var h0 := _w(su - 0.8, -s * (hv - 2.35))
			var h1 := _w(su + 0.8, -s * (hv - 2.35))
			var keep := _mode
			_mode = M_LAMP
			_quad(Vector3(h0.x, deck + 1.0, h0.y), Vector3(h1.x, deck + 1.0, h1.y), Vector3(h1.x, deck + 1.9, h1.y),
					Vector3(h0.x, deck + 1.9, h0.y), Vector3(_b.x, 0.0, _b.y) * s, BARGE_BULB)
			_mode = keep
		# Tables under umbrellas in a row or two.
		var start := span.x + (1.6 + stalls * 3.6 if stalls > 0 else 1.6)
		var stop := span.y - (2.2 if span == big else 1.4)
		var rows: Array = [0.0] if hv < 4.0 else [-hv * 0.45, hv * 0.45]
		if stalls > 0:
			rows = [s * hv * 0.3]
		var u := start
		while u <= stop:
			for v: float in rows:
				_barge_umbrella(u, v, deck, minf(1.3, hv * 0.38), sty["brella"])
			u += 3.2
		# The festoons over this deck: posts at its outer corners, strings to the deckhouse.
		var outer := span.x + 0.3 if span == fore else span.y - 0.3
		var inner := span.y if span == fore else span.x
		var pa := _barge_post(outer, -hv + 0.35, deck + BARGE_RAIL, 2.2)
		var pb := _barge_post(outer, hv - 0.35, deck + BARGE_RAIL, 2.2)
		var ia := _w(inner, -hvh)
		var ib := _w(inner, hvh)
		_barge_festoon(pa, pb, 0.35, 6)
		_barge_festoon(pa, Vector3(ib.x, top - 0.1, ib.y), 0.5, 7)
		_barge_festoon(pb, Vector3(ia.x, top - 0.1, ia.y), 0.5, 7)
	# The roof: a sun terrace behind a railing (umbrellas and a bar), or a plain roof with the
	# festoons strung over it on four posts.
	var tu0 := u0 - 0.15
	var tu1 := u1 + 0.15
	var tv := hvh + 0.15
	var canopy_top := terr
	if sty["terrace"]:
		_barge_rail(tu0, tu1, -tv, tv, terr, BARGE_RAIL, 0.08, sty["frame"])
		_barge_bar(tu1 - 1.0, 0.0, 0.3, minf(tv - 1.0, 2.0), terr, sty["deck"])
		var u := tu0 + 1.8
		while u <= tu1 - 2.8 and not sty.get("canopy", false):
			for v: float in ([0.0] if hv < 4.0 else [-tv * 0.5, tv * 0.5]):
				_barge_umbrella(u, v, terr, minf(1.2, tv * 0.42), sty["brella"])
			u += 3.4
		if sty.get("canopy", false):
			# The upper deck's canopy: slim posts every 2.6 m along both long sides, a pale roof
			# slab with a small overhang, and bulbs strung along its eaves; tables under it.
			var ch := 2.6
			canopy_top = terr + ch + 0.2
			var pu := tu0 + 0.4
			while pu <= tu1 - 0.3:
				for sd: float in [-1.0, 1.0]:
					_prism(_rect(pu, sd * (tv - 0.12), 0.05, 0.05), terr, terr + ch, sty["frame"], sty["frame"], M_STONE, M_STONE)
				pu += 2.6
			_prism(_rect((tu0 + tu1) * 0.5, 0.0, (tu1 - tu0) * 0.5 + 0.4, tv + 0.3), terr + ch, canopy_top,
					sty["frame"], sty["roof"], M_STONE, M_STONE)
			for sd: float in [-1.0, 1.0]:
				_barge_festoon(Vector3(_w(tu0, sd * (tv + 0.2)).x, terr + ch - 0.05, _w(tu0, sd * (tv + 0.2)).y),
						Vector3(_w(tu1, sd * (tv + 0.2)).x, terr + ch - 0.05, _w(tu1, sd * (tv + 0.2)).y), 0.3, maxi(6, roundi((tu1 - tu0) / 1.8)))
			var tu := tu0 + 2.0
			while tu <= tu1 - 3.2:
				for v: float in [-tv * 0.5, tv * 0.5]:
					_lbox(tu, v, 0.45, 0.45, terr, terr + 0.75, Color("#3a3029"), M_STONE, Color("#5a4a3c"))
				tu += 2.8
	if not sty.get("canopy", false):
		var posts: Array[Vector3] = []
		for c: Vector2 in [Vector2(tu0 + 0.3, -tv + 0.3), Vector2(tu1 - 0.3, -tv + 0.3), Vector2(tu1 - 0.3, tv - 0.3), Vector2(tu0 + 0.3, tv - 0.3)]:
			posts.append(_barge_post(c.x, c.y, terr, 2.6))
		var n := maxi(5, roundi((tu1 - tu0) / 2.5))
		_barge_festoon(posts[0], posts[1], 0.45, n)
		_barge_festoon(posts[3], posts[2], 0.45, n)
		_barge_festoon(posts[0], posts[2], 0.6, n + 1)
	# A flagpole at the -u end with the white-and-red flag.
	var fp := _barge_post(-hu + r + 0.4, 0.0, deck, 4.2)
	var fd := Vector3(_b.x, 0.0, _b.y) * 1.2
	_mode = M_STONE
	var nf := Vector3(_a.x, 0.0, _a.y)
	_quad(fp - Vector3.UP * 0.4, fp - Vector3.UP * 0.4 + fd, fp + fd, fp, nf, BARGE_FLAG_W)
	_quad(fp - Vector3.UP * 0.8, fp - Vector3.UP * 0.8 + fd, fp - Vector3.UP * 0.4 + fd, fp - Vector3.UP * 0.4, nf, BARGE_FLAG_R)
	# The name in neon standing on the roof's edge, on the face the game's camera sees most
	# (BEHIND_FACE, as the other landmarks' signs): on the river's north-south run that is the
	# deckhouse's southern end, read by whoever drives up the boulevard.
	if not named:
		return
	var word: String = sty["word"]
	var best := -INF
	var at := Vector2.ZERO
	var out := Vector2.ZERO
	var room := 0.0
	for face: Array in [[_a, _w(u1 + 0.11, 0.0), 2.0 * hvh], [-_a, _w(u0 - 0.11, 0.0), 2.0 * hvh],
			[_b, _w((u0 + u1) * 0.5, hvh + 0.11), u1 - u0], [-_b, _w((u0 + u1) * 0.5, -hvh - 0.11), u1 - u0]]:
		var d := (face[0] as Vector2).dot(BEHIND_FACE)
		if d > best:
			best = d
			out = face[0]
			at = face[1]
			room = face[2]
	var k := minf(0.5, (room - 1.0) / Neon.length_of(word))
	var nrm := Vector3(out.x, 0.0, out.y)
	var base := canopy_top + 0.3 if sty.get("canopy", false) else terr + (BARGE_RAIL if sty["terrace"] else 0.0)
	signs.append([word, Vector3(at.x, base + 0.02, at.y), nrm, k, sty["tube"]])


## The houseboats: a short steel hull, a timber cabin with a band of windows and a flat roof on a
## small overhang, a railing round the open deck at one end.
func _build_houseboats(site: Dictionary) -> void:
	var none := Color(0, 0, 0, 0)
	var i := 0
	for f: Array in site["frames"]:
		var g := _barge_set(f)
		_walls.clear()
		_caps.clear()
		var hu: float = f[3]
		var hv: float = f[4]
		var deck := g + 0.6
		var r := minf(0.9, hv * 0.35)
		var hull := _barge_hull(hu, hv, r)
		_prism(hull, g - 0.4, g + 0.15, Color("#3a2b26"), none, M_STONE)
		_prism(hull, g + 0.15, deck, Color("#2d3238"), Color("#8f7255"), M_STONE, M_STONE)
		_collide(hull)
		var wall: Color = HOUSEBOAT_WALLS[i % HOUSEBOAT_WALLS.size()]
		i += 1
		var c0 := -hu + r + maxf(1.5, hu * 0.5)
		var c1 := hu - r * 0.5
		var cv := hv - 0.35
		var cab := _rect((c0 + c1) * 0.5, 0.0, (c1 - c0) * 0.5, cv)
		_prism(cab, deck, deck + 2.5, wall, none, M_STONE)
		# The windows: a glass band proud of the long walls (lit at night).
		for sd: float in [-1.0, 1.0]:
			var w0 := _w(c0 + 0.6, sd * (cv + 0.03))
			var w1 := _w(c1 - 0.6, sd * (cv + 0.03))
			var keep := _mode
			_mode = M_PAVILION
			_quad(Vector3(w0.x, deck + 0.9, w0.y), Vector3(w1.x, deck + 0.9, w1.y), Vector3(w1.x, deck + 2.0, w1.y),
					Vector3(w0.x, deck + 2.0, w0.y), Vector3(_b.x, 0.0, _b.y) * sd, Color("#6b8794"))
			_mode = keep
		_prism(_rect((c0 + c1) * 0.5, 0.0, (c1 - c0) * 0.5 + 0.3, cv + 0.3), deck + 2.5, deck + 2.7,
				wall.darkened(0.3), Color("#3b3f44"), M_STONE, M_STONE)
		_barge_rail(-hu + r, c0 - 0.05, -hv + 0.05, hv - 0.05, deck, 0.9, 0.06, Color("#c9ccd0"))


# --- The sailing marina in Port Czerniakowski (2026-11-02, spec docs/landmarks/specs/przystan.md) ---

## F's ask: the "przystań dla żaglówek" at the harbour on the Czerniakowska bank. OpenStreetMap
## maps its club house as an unnamed 14 m "building" standing in the water at the dam's west end,
## and the finger piers of the small south basin only as footpaths. The model: the club house on
## its outline (white walls, a glazed upper floor, a red hipped roof, a flagpole, a neon name),
## lit pier-end lamps, sailboats berthed between the fingers and along the dam, and more on
## buoys in the big basin, all bows to the wind. Built from the map's own outline and the water
## map (no photos in the cloud: the Mac check settles colours and the berth count).
const MARINA_AT := Vector2(1588.5, 1589.0)  # inside the unnamed club house
const MARINA_BOX := Rect2(1535.0, 1480.0, 130.0, 215.0)
## Berths between the fingers: centre z of each slip, and the x of its boats' centres.
const MARINA_SLIPS := [[1641.2, [1601.0, 1611.5]], [1647.2, [1601.0, 1611.0]], [1652.8, [1601.5, 1610.5]], [1658.5, [1601.5, 1608.0]]]
## Boats lying along the dam's north face (z, x) and on buoys in the basin (x, z).
const MARINA_DAM := [Vector2(1593.0, 1614.2), Vector2(1604.5, 1614.2), Vector2(1616.0, 1614.2), Vector2(1627.5, 1614.2), Vector2(1639.0, 1614.4)]
const MARINA_BUOYS := [Vector2(1618.0, 1470.0), Vector2(1640.0, 1492.0), Vector2(1620.0, 1515.0), Vector2(1645.0, 1535.0),
		Vector2(1624.0, 1556.0), Vector2(1598.0, 1530.0), Vector2(1636.0, 1572.0), Vector2(1604.0, 1580.0)]
const MARINA_LAMPS := [Vector2(1621.0, 1638.6), Vector2(1620.0, 1644.8), Vector2(1615.0, 1650.1), Vector2(1617.0, 1655.9), Vector2(1611.0, 1661.7)]
const MARINA_HULLS := [Color("#f2f2ee"), Color("#1f3a5f"), Color("#f2f2ee"), Color("#a3262a"), Color("#e8e0c8"), Color("#2e6e6a"), Color("#f2f2ee"), Color("#3b3f46")]
const MARINA_WALL := Color("#efeee8")
const MARINA_ROOF := Color("#a4412e")
const MARINA_TRIM := Color("#1f3a5f")
const MARINA_NEON := Color(0.3, 0.75, 1.0)
const MARINA_WIND := Vector2(0.45, -0.89)  # the boats' bows: into the wind from the north-north-east


func _find_marina() -> void:
	var q := _tallest_at(MARINA_AT)
	if q.size() < 3:
		return
	var zone: Array = [_largest(Geometry2D.offset_polygon(q, 1.0, Geometry2D.JOIN_MITER))]
	# Tiny zones at the corners of the marina's extent keep the site's box over every boat (a
	# site's zone drops what stands in it, and nothing's centre stands in a 0.2 m square).
	for c: Vector2 in [MARINA_BOX.position, MARINA_BOX.end, Vector2(MARINA_BOX.position.x, MARINA_BOX.end.y),
			Vector2(MARINA_BOX.end.x, MARINA_BOX.position.y)]:
		zone.append(PackedVector2Array([c, c + Vector2(0.2, 0.0), c + Vector2(0.2, 0.2), c + Vector2(0.0, 0.2)]))
	_add_site("marina", zone)
	if not sites.is_empty() and sites[-1]["key"] == "marina":
		sites[-1]["club"] = q


# --- Port Czerniakowski (docs/landmarks/specs/port_*.md) ------------------------------------

const PORT_TIP := Vector2(1404.0, 687.0)
const PORT_WTW := Vector2(1420.0, 794.0)
const PORT_WTW_ANNEX := Vector2(1420.0, 807.0)
const PORT_WTW_WALL := Color("#f0efe8")
const PORT_WTW_ROOF := Color("#416993")
const PORT_WTW_BLUE := Color("#2457a0")
const PORT_WTW_GATE := Vector2(1437.5, 789.0)
const PORT_WTW_ALONG := Vector2(0.43, 0.90)
const PORT_FRAME := Color("#343c43")
const PORT_GLASS := Color("#748993")
const PORT_KAYAK_BLUE := Color("#315e94")

enum PortHall { KAYAK, WORKSHOP, LINK, BLUE, SOUTHWEST, NORTHEAST }

## The six outlines in order from the roof survey. The last column is rise above the eaves.
const PORT_HALLS := [
	[Vector2(1395, 755), 4.0, Color("#ecece4"), Color("#edece7"), 0.9],
	[Vector2(1425, 835), 7.4, Color("#969590"), Color("#424952"), 0.0],
	[Vector2(1429, 825), 3.4, Color("#807e78"), Color("#54575b"), 0.0],
	[Vector2(1450, 864), 4.2, Color("#c6c4b9"), Color("#a7c1d1"), 0.8],
	[Vector2(1456, 890), 3.5, Color("#88684f"), Color("#858c94"), 1.0],
	[Vector2(1468, 883), 3.7, Color("#95938a"), Color("#bac3c9"), 0.8],
]
const PORT_YARD_AXIS := Vector2(0.083, 0.997)
const PORT_YARD_OFFICE := Vector2(1315, 774.3)
const PORT_YARD_SHED := Vector2(1312.9, 757.5)
const PORT_YARD_LEAN := Vector2(1304.6, 755.5)
const PORT_BASIN_Z := Vector2(718.0, 905.0)
const PORT_BASIN_X := Vector2(1338.0, 1420.0)
const PORT_TIMBER := Color("#8a6a4c")
const PORT_DECK := Color("#4e3a2c")
const PORT_TENT_RED := Color("#c64d37")
const PORT_TENT_BEIGE := Color("#cbb99e")
const PORT_STRAW := Color("#c9a764")
const PORT_HOUSEBOATS := [Color("#3a3d42"), Color("#8f969c"), Color("#2c2f33")]
const PORT_COPPER := Color("#b26a3a")


func _find_port() -> void:
	var tip := _tallest_at(PORT_TIP)
	if tip.size() >= 3:
		_add_site("port_majami", [_ring_out(tip, 0.8)])
		sites[-1]["box"] = (sites[-1]["box"] as Rect2).grow(45.0)
	var wtw := _tallest_at(PORT_WTW)
	var annex := _tallest_at(PORT_WTW_ANNEX)
	if wtw.size() >= 3:
		_add_site("port_wtw", [_ring_out(wtw, 0.8), _ring_out(annex, 0.8)])
		sites[-1]["hall"] = wtw
		sites[-1]["annex"] = annex
		sites[-1]["box"] = (sites[-1]["box"] as Rect2).grow(15.0)
	var zone: Array = []
	var halls := {}
	for i in PORT_HALLS.size():
		var q := _tallest_at(PORT_HALLS[i][0])
		if q.size() >= 3:
			zone.append(_ring_out(q, 0.8))
			halls[i] = q
	if not zone.is_empty():
		_add_site("port_halls", zone)
		sites[-1]["halls"] = halls
		sites[-1]["box"] = (sites[-1]["box"] as Rect2).grow(21.0)
	var yard := [
		_port_yard_ring(PORT_YARD_OFFICE, 5.1, 8.0),
		_port_yard_ring(PORT_YARD_SHED, 11.9, 5.8),
		_port_yard_ring(PORT_YARD_LEAN, 8.8, 2.50),
	]
	_add_site("port_boatyard", yard)
	sites[-1]["box"] = (sites[-1]["box"] as Rect2).expand(Vector2(1301, 711)).expand(Vector2(1334, 788))
	var b := Rect2(PORT_BASIN_X.x, PORT_BASIN_Z.x,
			PORT_BASIN_X.y - PORT_BASIN_X.x, PORT_BASIN_Z.y - PORT_BASIN_Z.x)
	# Tiny rings set the culling box, while leaving the quay and bank to the city.
	var corners: Array = []
	for c: Vector2 in [b.position, b.end, Vector2(b.position.x, b.end.y), Vector2(b.end.x, b.position.y)]:
		corners.append(PackedVector2Array([c, c + Vector2(0.2, 0), c + Vector2(0.2, 0.2), c + Vector2(0, 0.2)]))
	_add_site("port_basin", corners)


func _port_yard_ring(c: Vector2, along: float, across: float) -> PackedVector2Array:
	var a := PORT_YARD_AXIS * along
	var b := Vector2(PORT_YARD_AXIS.y, -PORT_YARD_AXIS.x) * across
	return PackedVector2Array([c - a - b, c + a - b, c + a + b, c - a + b])


## Start walls below the lowest corner and set the eaves from the floor's mean grade.
func _port_hall(q: PackedVector2Array, h: float, wall: Color, roof: Color, rise: float) -> float:
	if q.size() < 3:
		return 0.0
	_g = _mean_ground(q)
	var eave := _g + h
	_prism(kit_ccw(q), _ground_under(q) - 0.22, eave, wall, roof if rise == 0.0 else Color.TRANSPARENT, M_STONE, M_STONE)
	_collide(q)
	if rise > 0.0:
		var f := _barge_frame(q)
		_o = f[0]
		_a = f[1]
		_b = f[2]
		var hu: float = f[3]
		var hv: float = f[4]
		_gable(hu + 0.12, -hu - 0.12, 0.0, hv + 0.11, eave, rise, wall, roof)
	return eave


## Short high strips on the sheds and a two-tier window rhythm on the taller workshop.
func _port_hall_facades(q: PackedVector2Array, hall: int, wall: Color) -> void:
	for i in q.size():
		var a := q[i]
		var b := q[(i + 1) % q.size()]
		var out := _out(q, a, b)
		var width := kit_front_out(a, b, out)
		kit_night("industrial")  # Profile: industrial
		match hall:
			PortHall.KAYAK:
				if width < 14.0 and out.y > 0.0:
					var doors := kit_rhythm(0.8, width - 0.8, [2, 2])
					for u: float in doors:
						kit_gateway(u, _g + 0.12, 2.9, 2.05, PORT_KAYAK_BLUE, false)
						for level: float in [0.9, 1.7, 2.5]:
							_kquad(u - 2.0, u + 2.0, _g + level, _g + level + 0.06, 0.085, PORT_KAYAK_BLUE)
					kit_edge_line(Vector2(width * 0.5 - 0.6, _g + 3.46),
							Vector2(width * 0.5 + 0.6, _g + 3.46), Color("#ffdfab"), 0.16)
				elif width > 20.0 and out.x > 0.0:
					for u: float in kit_rhythm(1.4, width - 1.4, [1, 1, -1, 1, 1]):
						kit_ribbon(u - 1.45, u + 1.45, _g + 2.68, 0.6, 1.0, PORT_FRAME, PORT_GLASS)
			PortHall.WORKSHOP:
				if width >= 9.0:
					var cols := kit_rhythm(0.5, width - 0.5, [1, 1, -0.7, 1, 1])
					kit_casements(cols, [_g + 4.45], 1.32, minf(width * 0.06, 0.83), PORT_FRAME, PORT_GLASS, Bars.MULLION, true)
					if width > 19.0:
						for u: float in [cols[0], cols[3]]:
							kit_gateway(u, _g + 0.15, 2.65, 1.45, PORT_FRAME, false)
						kit_shade(0.6, width - 0.6, _g + 3.72, 0.22, wall)
			PortHall.LINK:
				if width > 14.0 and out.x > 0.0:
					kit_panes(kit_rhythm(1.0, width - 1.0, [1, -1, 1, 1]), [_g + 2.1], 1.05, 0.63, PORT_GLASS)
			_:
				if width < 14.0 and out.y < 0.0:
					var bays := kit_rhythm(0.72, width - 0.72, [-0.55, 2, 1])
					kit_gateway(bays[0], _g + 0.1, 2.6, minf(width * 0.20, 2.35), PORT_FRAME, false)
					kit_casement(bays[1], _g + 1.1, 1.1, 0.51, PORT_FRAME, PORT_GLASS, Bars.MULLION)
				elif width > 14.0 and out.x > 0.0:
					for u: float in kit_rhythm(0.9, width - 0.9, [1, 1, -0.6, 1, 1]):
						kit_casement(u, _g + 2.0, 0.82, 0.64, PORT_FRAME, PORT_GLASS, Bars.NONE, false)


## The timber rigging apron and three simple A-frames of stacked shells.
func _port_kayak_yard() -> void:
	_o = Vector2(1408.2, 749.4)
	_a = Vector2(0.345, 0.939)
	_b = Vector2(_a.y, -_a.x)
	var apron := _rect(0.0, 0.0, 12.0, 4.8)
	var y := _mean_ground(apron) + 0.16
	_g = y
	_prism(apron, _ground_under(apron) - 0.12, y, PORT_TIMBER.darkened(0.24), Color("#ab9980"), M_STONE, M_STONE)
	for u: float in [-8.3, 0.7, 8.6]:
		for du: float in [-0.95, 0.95]:
			_lbox(u + du, 2.7, 0.055, 0.26, y, y + 1.48, PORT_FRAME)
		for k in 3:
			var level := y + 0.42 + 0.46 * k
			_lbox(u, 2.7, 1.03, 0.32, level - 0.10, level, PORT_FRAME)
			var hull := _lpoly([[u - 2.6, 2.7], [u - 1.4, 2.46], [u + 1.3, 2.46],
					[u + 2.7, 2.7], [u + 1.3, 2.94], [u - 1.4, 2.94]])
			var col: Color = [Color("#e5ddc8"), Color("#c59352"), Color("#c9d2d3")][k]
			_prism(hull, level - 0.025, level + 0.14, col.darkened(0.18), col, M_STONE, M_STONE)


## The fascia is a continuous blue band with a shallow arched plate at the basin entrance.
func _port_wtw_front(q: PackedVector2Array, eave: float) -> void:
	var front := kit_front_out(q[0], q[1], _out(q, q[0], q[1]))
	var bays := kit_rhythm(0.9, front - 0.9, [1, 1, 1, 1, 2, 1, 1, 1, 1])
	var mid := bays[4]
	kit_night("industrial")  # Profile: industrial
	kit_shade(0.25, front - 0.25, eave - 0.34, 0.22, PORT_WTW_WALL)
	_kbox(0.0, front, 0.04, 0.25, eave - 0.35, eave + 0.49, PORT_WTW_BLUE)
	var n := Vector3(_b.x, 0, _b.y)
	var y := eave + 0.49
	for k in 12:
		var a := PI * float(k) / 12.0
		var b := PI * float(k + 1) / 12.0
		var ua := mid + 3.08 * cos(a)
		var ub := mid + 3.08 * cos(b)
		_ktri(mid, y, ua, y + 1.14 * sin(a), ub, y + 1.14 * sin(b), 0.25, PORT_WTW_BLUE)
	for i in bays.size():
		if i != 4:
			kit_casement(bays[i], _g + 1.1, 1.2, 0.78, PORT_FRAME, PORT_GLASS, Bars.MULLION)
	kit_gateway(mid, _g + 0.1, 2.65, 1.5, PORT_FRAME, false)
	kit_lobby(mid - 1.2, mid + 1.2, 2.46, Color("#b9a17e"), true)
	var lettering := _w(mid, 0.31)
	signs.append(["WTW", Vector3(lettering.x, eave + 0.69, lettering.y), n, 0.38, Color("#e1e7ed")])


func _port_wtw_gate() -> void:
	_o = PORT_WTW_GATE
	_a = PORT_WTW_ALONG
	_b = Vector2(_a.y, -_a.x)
	var g: float = map.terrain_height(_o.x, _o.y)
	_g = g
	for k in 14:
		_lbox(-4.45 + k * 0.69, 0.0, 0.045, 0.045, g - 0.05, g + 1.9, PORT_WTW_BLUE)
	for y: float in [0.18, 1.73]:
		_lbox(0, 0.015, 4.65, 0.065, g + y, g + y + 0.12, PORT_WTW_BLUE)
	var u := -6.75
	for du: float in [-0.8, 0.8]:
		_lbox(u + du, 0.0, 0.065, 0.07, g, g + 2.45, PORT_WTW_BLUE)
	var p := _w(u, 0.13)
	var n := Vector3(_b.x, 0.0, _b.y)
	var sign_centre := Vector3(p.x, g + 1.82, p.y)
	_disc(sign_centre, n, 1.55, 6, Color("#f2f1e8"))
	_disc(sign_centre + n * 0.055, n, 1.12, 6, PORT_WTW_BLUE)
	_kquad(u - 0.23, u + 0.23, g + 0.87, g + 1.97, 0.215, Color("#f2f1e8"))
	signs.append(["WTW", sign_centre + Vector3.UP * 0.08 + n * 0.13, n, 0.38, Color("#eceff0")])
	for anchor: float in [-8.7, 5.7]:
		_lbox(anchor, 0.9, 0.7, 0.48, g - 0.08, g + 0.17, Color("#a9a49a"))
		_lbox(anchor, 0.9, 0.10, 0.10, g + 0.15, g + 1.9, PORT_WTW_BLUE)
		_lbox(anchor, 0.93, 0.59, 0.08, g + 1.61, g + 1.74, PORT_WTW_BLUE)
		for side: float in [-1.0, 1.0]:
			var foot := _w(anchor, 0.9)
			var tip := _w(anchor + side * 0.64, 0.9)
			_beam(Vector3(foot.x, g + 0.25, foot.y), Vector3(tip.x, g + 0.77, tip.y), 0.12, PORT_WTW_BLUE)


func _build_port_halls(site: Dictionary) -> void:
	for i: int in site["halls"]:
		var h: Array = PORT_HALLS[i]
		var q: PackedVector2Array = site["halls"][i]
		var eave := _port_hall(q, h[1], h[2], h[3], h[4])
		if i == PortHall.KAYAK:
			var f := _barge_frame(q)
			_lbox(0.0, 0.0, float(f[3]) + 0.12, 0.15, eave + 0.90, eave + 0.98, PORT_KAYAK_BLUE)
		_port_hall_facades(q, i, h[2])
	if site["halls"].has(PortHall.KAYAK):
		_port_kayak_yard()


func _build_port_wtw(site: Dictionary) -> void:
	var q: PackedVector2Array = site["hall"]
	var eave := _port_hall(q, 4.0, PORT_WTW_WALL, PORT_WTW_ROOF, 0.85)
	_port_wtw_front(q, eave)
	var side := kit_front_out(q[1], q[2], _out(q, q[1], q[2]))
	kit_night("industrial")
	var side_bays := kit_rhythm(0.8, side - 0.8, [2, -0.5, 1])
	kit_gateway(side_bays[0], _g + 0.10, 2.7, 1.9, PORT_WTW_BLUE, false)
	kit_casement(side_bays[1], _g + 1.56, 1.12, 0.57, PORT_FRAME, PORT_GLASS, Bars.MULLION)
	var annex: PackedVector2Array = site["annex"]
	_port_hall(annex, 3.0, Color("#d9dbd7"), Color("#637786"), 0.0)
	for i in annex.size():
		var a := annex[i]
		var b := annex[(i + 1) % annex.size()]
		if a.distance_to(b) > 9.0 and _out(annex, a, b).y > 0.0:
			var width := kit_front_out(a, b, _out(annex, a, b))
			kit_night("industrial")
			kit_panes(kit_rhythm(0.7, width - 0.7, [1, 1, -0.6, 1]), [_g + 1.56], 1.08, 0.71, PORT_GLASS)
	_port_wtw_gate()


func _build_port_boatyard(site: Dictionary) -> void:
	var q: Array = site["zone"]
	_port_hall(q[0], 7.4, Color("#81909a"), Color("#45484b"), 0.0)
	_port_hall(q[1], 4.3, Color("#b8b9b2"), Color("#9fb6c3"), 0.9)
	_port_hall(q[2], 2.75, Color("#939b9c"), Color("#747d84"), 0.0)
	_port_boatyard_facades(q[0], q[1])
	_port_dry_storage()


func _port_boatyard_facades(office: PackedVector2Array, shed: PackedVector2Array) -> void:
	_g = _mean_ground(office)
	for i in office.size():
		var a := office[i]
		var b := office[(i + 1) % office.size()]
		var out := _out(office, a, b)
		var width := kit_front_out(a, b, out)
		kit_night("industrial")  # Profile: industrial
		if out.x < -0.8:
			_kquad(0.55, width - 0.55, _g + 0.29, _g + 5.65, 0.025, Color("#356477"))
			_ktri(0.58, _g + 0.3, width - 0.55, _g + 0.3, 1.2, _g + 5.45, 0.055, Color("#bd945c"))
			kit_panes(kit_rhythm(0.75, width - 0.75, [2, 1, 1, 1, -1, 2]), [_g + 5.89], 0.92, 0.76, PORT_GLASS)
		else:
			var cols := kit_rhythm(0.65, width - 0.65, [2, 1, 1, 1, -0.6, 2])
			kit_casements(cols, [_g + 4.75], 1.02, minf(width * 0.037, 0.64), PORT_FRAME, PORT_GLASS, Bars.MULLION, false)
			if out.x > 0.8:
				kit_gateway(cols.back(), _g + 0.1, 2.42, 0.88, PORT_FRAME, false)
	_g = _mean_ground(shed)
	for i in shed.size():
		var a := shed[i]
		var b := shed[(i + 1) % shed.size()]
		var out := _out(shed, a, b)
		var width := kit_front_out(a, b, out)
		kit_night("industrial")
		if out.x > 0.8:
			var bays := kit_rhythm(1.05, width - 1.05, [2, 2, -1, 1])
			for u: float in [bays[0], bays[1]]:
				kit_gateway(u, _g + 0.1, 3.10, 2.7, Color("#506169"), false)
				for h: float in [0.9, 1.8, 2.7]:
					_kquad(u - 2.65, u + 2.65, _g + h, _g + h + 0.06, 0.09, Color("#728086"))
			kit_gateway(bays[2], _g + 0.1, 2.18, 0.8, PORT_FRAME, false)
			kit_edge_line(Vector2(bays[2] - 0.54, _g + 2.61),
					Vector2(bays[2] + 0.54, _g + 2.61), Color("#ffdba6"), 0.15)
		elif width > 20.0:
			kit_panes(kit_rhythm(1.2, width - 1.2, [1, 1, 1, -2, 1, 1]), [_g + 2.85], 1.53, 0.65, PORT_GLASS)
		elif out.y < 0.0:
			kit_gateway(width * 0.5, _g + 0.12, 2.85, 2.0, Color("#506169"), false)


func _port_dry_storage() -> void:
	var i := 0
	for row: Array in [
		[Vector2(1307, 716), Vector2(0.34, 4.5), 6, Vector2(0.99, -0.14)],
		[Vector2(1315.4, 720), Vector2(0.38, 4.3), 5, Vector2(0.96, -0.27)],
		[Vector2(1328.4, 733.5), Vector2(0.20, 6.1), 4, Vector2(-0.08, -0.997)],
	]:
		for k in row[2]:
			var centre: Vector2 = row[0] + row[1] * k
			var bow: Vector2 = row[3]
			var length := 3.8 + 0.48 * ((i * 7) % 5)
			var grade: float = map.terrain_height(centre.x, centre.y)
			_o = centre
			_a = bow.normalized()
			_b = Vector2(_a.y, -_a.x)
			_g = grade
			_lbox(0.2, 0.0, length * 0.45, 0.25, grade + 0.22, grade + 0.50, Color("#747d80"))
			if i % 3 == 2:
				for u: float in [-0.94, 0.97]:
					_lbox(u, 0.0, 0.18, 0.70, grade - 0.05, grade + 0.46, PORT_TIMBER.darkened(0.22))
			else:
				for side: float in [-1.0, 1.0]:
					_lbox(-0.58, side * 0.65, 0.28, 0.16, grade - 0.06, grade + 0.52, Color("#31363a"))
			_port_motorboat(centre, bow, length, i, grade + 0.70)
			i += 1


## The open deck runs north of the service cabin, with the smaller kiosk tucked to the east.
const PORT_MAJAMI_AXIS := Vector2(0.40, 0.9165)
const PORT_MAJAMI_DECK := Vector2(1404.4, 680.6)
const PORT_MAJAMI_WALL := Color("#584335")


func _build_port_majami(_site: Dictionary) -> void:
	var d := Vector2(cos(deg_to_rad(-35.0)), sin(deg_to_rad(-35.0)))
	_build_barge({"key": "port_majami", "frame": [Vector2(1441, 661), Vector2(-d.y, d.x), d, 7.0, 2.8]})
	_o = PORT_MAJAMI_DECK
	_a = PORT_MAJAMI_AXIS
	_b = Vector2(_a.y, -_a.x)
	var terrace := _rect(0.0, 0.0, 8.5, 5.0)
	var deck := _mean_ground(terrace) + 0.45
	_g = deck - 0.45
	_prism(terrace, _ground_under(terrace) - 0.15, deck, PORT_DECK.darkened(0.18), PORT_DECK, M_STONE, M_STONE)
	var cabin := _rect(9.4, -1.2, 3.0, 4.6)
	var kiosk := _rect(9.8, 5.4, 1.8, 1.65)
	_port_hall(kiosk, 2.55, PORT_MAJAMI_WALL.lightened(0.12), Color("#545450"), 0.0)
	_port_hall(cabin, 3.0, PORT_MAJAMI_WALL, Color("#414748"), 0.42)
	var front := kit_front_out(cabin[3], cabin[0], _out(cabin, cabin[3], cabin[0]))
	kit_night("public_dark")  # Profile: public_dark
	var bays := kit_rhythm(0.55, front - 0.55, [2, -1, 1])
	kit_gateway(bays[1], _g + 0.12, 2.01, 0.51, Color("#332d29"), false)
	kit_shopfront(bays[0], _g + 0.15, _g + 1.92, 1.48, Color("#332d29"), Color("#807861"), Color("#a47c4f"))
	kit_face(0.03)
	kit_lobby(bays[0] - 1.28, bays[0] + 0.38, 1.83, Color("#c99963"), true)
	kit_face(0.0)
	_port_majami_terrace(terrace, deck)


func _port_majami_terrace(terrace: PackedVector2Array, deck: float) -> void:
	_o = PORT_MAJAMI_DECK
	_a = PORT_MAJAMI_AXIS
	_b = Vector2(_a.y, -_a.x)
	_g = deck - 0.45
	_barge_rail(-8.4, 8.38, -4.9, 4.9, deck, 0.88, 0.12, Color("#624a37"), 1.0, -1.35, 1.35)
	# Alternating high and low corners approximate the tensioned canvas over the open deck.
	var posts: Array[Vector3] = []
	for sail: Array in [[-4.35, PORT_TENT_BEIGE], [3.85, PORT_TENT_RED]]:
		var u: float = sail[0]
		var col: Color = sail[1]
		var points: Array[Vector3] = []
		var k := 0
		for corner: Vector2 in [Vector2(u - 3.2, -3.55), Vector2(u + 3.2, -3.55),
				Vector2(u + 3.2, 2.05), Vector2(u - 3.2, 2.05)]:
			var h := 3.45 if k % 2 == 0 else 2.55
			var point := _barge_post(corner.x, corner.y, deck, h)
			points.append(point)
			k += 1
		var mid := _w(u, -0.65)
		var centre := Vector3(mid.x, deck + 2.85, mid.y)
		_mode = M_STONE
		for i in points.size():
			var p0 := points[i]
			var p1 := points[(i + 1) % points.size()]
			var n := (p1 - p0).cross(centre - p0).normalized()
			if n.y < 0.0:
				n = -n
			_tri(p0, p1, centre, n, col, Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, centre.y - _g)
			var lip := Vector3.DOWN * 0.035
			_tri(p0 + lip, p1 + lip, centre + lip, -n, col.darkened(0.16),
					Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, centre.y - _g)
		posts.append_array(points)
		for du: float in [-1.8, 1.65]:
			_lbox(u + du, -0.95, 0.49, 0.36, deck, deck + 0.71, Color("#604e3d"), M_STONE, Color("#96785a"))
	_barge_umbrella(-4.55, 3.12, deck, 1.14, PORT_STRAW)
	_barge_umbrella(3.9, 3.25, deck, 1.14, PORT_STRAW)
	for u: float in [-6.8, 1.7]:
		var fp := _w(u, 7.0)
		var fg: float = map.terrain_height(fp.x, fp.y)
		_g = fg
		_prism(_circle(fp, 0.45, 8), fg - 0.02, fg + 0.40, Color("#2e2b28"), Color("#2e2b28"), M_STONE, M_STONE)
		for side: float in [-1.0, 1.0]:
			var ch := fp + _a * side * 1.27
			var grade: float = map.terrain_height(ch.x, ch.y)
			_prism(_circle(ch, 0.32, 6), grade, grade + 0.42, Color("#6d5744"), Color("#987b5a"), M_STONE, M_STONE)
	_collide(terrace)
	_port_majami_lights(posts, deck)


## Festoons follow the high sides of the two sails. The sign faces the approach along the tip.
func _port_majami_lights(posts: Array[Vector3], deck: float) -> void:
	for pair: Vector2i in [Vector2i(0, 1), Vector2i(1, 2), Vector2i(2, 3),
			Vector2i(4, 5), Vector2i(5, 6), Vector2i(6, 7), Vector2i(1, 4)]:
		_barge_festoon(posts[pair.x] - Vector3.UP * 0.12, posts[pair.y] - Vector3.UP * 0.12, 0.27, 6)
	for u: float in [-6.8, 1.7]:
		var fp := _w(u, 7.0)
		var fg: float = map.terrain_height(fp.x, fp.y)
		_g = fg
		var ember := Color("#f98139")
		_prism(_circle(fp, 0.29, 6), fg + 0.38, fg + 0.47, ember, ember, M_LAMP, M_LAMP)
	var at := _w(4.9, 4.96)
	signs.append(["MAJAMI WAWA", Vector3(at.x, deck + 0.91, at.y), Vector3(_b.x, 0, _b.y), 0.36, Color("#fa806a")])


## West quay's long rows of short stern-to berths. The gaps hold three larger houseboats.
const PORT_WEST_RUNS := [
	[Vector2(1342.3, 719.0), Vector2(1342.7, 736.8)],
	[Vector2(1343.3, 756.0), Vector2(1344.0, 803.8)],
	[Vector2(1345.4, 822.0), Vector2(1356.2, 866.0)],
	[Vector2(1362.6, 883.0), Vector2(1367.8, 904.0)],
]
const PORT_EAST_PIERS := [
	[Vector2(1380.6, 787.6), Vector2(1370.7, 790.1), Vector2(1370.1, 784.7), Vector2(1372.1, 800.5)],
	[Vector2(1385.8, 812.6), Vector2(1376.7, 815.6), Vector2(1375.9, 811.1), Vector2(1382.5, 843.0)],
	[Vector2(1404.4, 874.1), Vector2(1396.4, 876.8), Vector2(1393.8, 867.5), Vector2(1403.7, 899.1)],
]


func _build_port_basin(_site: Dictionary) -> void:
	var index := 0
	for run: Array in PORT_WEST_RUNS:
		var start: Vector2 = run[0]
		var end: Vector2 = run[1]
		var along := (end - start).normalized()
		var into := Vector2(along.y, -along.x)
		_port_finger(start, end, 0.66)
		var berths := floori(start.distance_to(end) / 3.1)
		for k in berths:
			if index in [7, 27]:
				index += 1
				continue
			var quay := start.lerp(end, (float(k) + 0.5) / berths)
			var length := 4.2 + float((index * 7) % 8) * 0.45
			var bow := into.rotated(0.035 * float(index % 5 - 2))
			_port_motorboat(quay + bow * (1.15 + length * 0.5), bow, length, index)
			index += 1
	_port_houseboat(Vector2(1346.8, 746.5), Vector2(0.04, 1).normalized(), 0)
	_port_houseboat(Vector2(1350.5, 812.3), Vector2(0.12, 1).normalized(), 1)
	_port_houseboat(Vector2(1364.0, 875.0), Vector2(0.30, 1).normalized(), 2)
	_port_motorboat(Vector2(1370.5, 753.0), Vector2(-0.1, -1).normalized(), 10.6, 6)
	for i in PORT_EAST_PIERS.size():
		var pier: Array = PORT_EAST_PIERS[i]
		var shore: Vector2 = pier[0]
		var junction: Vector2 = pier[1]
		var start: Vector2 = pier[2]
		var end: Vector2 = pier[3]
		_port_finger(shore, junction, 1.48, true, 0.08)
		var deck := _port_finger(start, end, 1.30, true)
		var along := (end - start).normalized()
		var into := Vector2(-along.y, along.x)
		var positions: Array = [[0.20, 0.83], [0.39, 0.57, 0.79], [0.15, 0.37, 0.61]][i]
		for t: float in positions:
			var length := 5.0 + 0.47 * float((index * 5) % 6)
			_port_motorboat(start.lerp(end, t) + into * (1.1 + length * 0.5), into, length, index)
			index += 1
		var at := end - along * 0.44
		_o = at
		_a = along
		_b = into
		_g = deck - 0.42
		_lbox(0, 0, 0.16, 0.16, deck - 0.10, deck + 0.41, PORT_FRAME)
		var lamp := Color("#ffda9b")
		_prism(_rect(0, 0, 0.17, 0.17), deck + 0.40, deck + 0.59, lamp, lamp, M_LAMP, M_LAMP)


## The basin's water follows the game's terrain grid. Follow it under the long boardwalks, with
## a level cross-section and a slope up each gangway. Larger east piers carry edge collision.
func _port_finger(a: Vector2, b: Vector2, width: float, solid := false, lift := 0.0) -> float:
	var side := (b - a).normalized().orthogonal()
	var across := side * width * 0.5
	var steps := ceili(a.distance_to(b) / 4.0)
	var inner := PORT_TIMBER.darkened(0.38)
	_mode = M_STONE
	var previous_left := Vector3.ZERO
	var previous_right := Vector3.ZERO
	for i in range(steps + 1):
		var p := a.lerp(b, float(i) / steps)
		var left := p - across
		var right := p + across
		var deck := maxf(map.terrain_height(left.x, left.y), map.terrain_height(right.x, right.y)) + 0.42 + lift
		var next_left := Vector3(left.x, deck, left.y)
		var next_right := Vector3(right.x, deck, right.y)
		_g = deck - 0.42
		if i > 0:
			var n := (next_left - previous_left).cross(previous_right - previous_left).normalized()
			_quad(previous_left, next_left, next_right, previous_right, n if n.y > 0.0 else -n, PORT_TIMBER)
			var down := Vector3.DOWN * 0.35
			var out := Vector3(side.x, 0, side.y)
			_quad(previous_left + down, next_left + down, next_left, previous_left, -out, inner)
			_quad(previous_right + down, next_right + down, next_right, previous_right, out, inner)
		previous_left = next_left
		previous_right = next_right
	if solid:
		_collide(PackedVector2Array([a - across, b - across, b + across, a + across]))
	return previous_left.y


## Small motorboat with a tapered hull, pale deck and a screen. The height is shared for
## boats on the basin and lifted by the trailer's height for boats in the dry yard.
func _port_motorboat(c: Vector2, d: Vector2, length: float, i: int, base := INF) -> void:
	var a := d.normalized()
	var b := Vector2(-a.y, a.x)
	var hl := length * 0.5
	var hb := minf(length * 0.155, 1.24)
	var hull := PackedVector2Array([c + a * hl, c + a * hl * 0.4 + b * hb, c - a * hl + b * hb * 0.9,
			c - a * hl - b * hb * 0.9, c + a * hl * 0.4 - b * hb])
	var g := base
	if base == INF:
		g = map.terrain_height(c.x, c.y)
		for p in hull:
			g = maxf(g, map.terrain_height(p.x, p.y))
	_g = g
	var col: Color = MARINA_HULLS[(i * 3) % MARINA_HULLS.size()]
	_prism(hull, g - 0.3, g + 0.16, Color("#2b2f36"), Color.TRANSPARENT, M_STONE)
	_prism(hull, g + 0.16, g + 0.62, col, Color("#e4ded0"), M_STONE, M_STONE)
	var cs := c + a * hl * 0.05
	var con := PackedVector2Array([cs + a * 0.5 + b * hb * 0.55, cs - a * 0.6 + b * hb * 0.55,
			cs - a * 0.6 - b * hb * 0.55, cs + a * 0.5 - b * hb * 0.55])
	_prism(con, g + 0.61, g + 0.97, Color("#e9e8e2"), Color("#d6d4cc"), M_STONE, M_STONE)
	var w0 := cs + a * 0.47 + b * hb * 0.54
	var w1 := cs + a * 0.47 - b * hb * 0.54
	var rake := Vector3(-a.x, 0, -a.y) * 0.14
	_quad(Vector3(w0.x, g + 0.955, w0.y), Vector3(w1.x, g + 0.955, w1.y),
			Vector3(w1.x, g + 1.28, w1.y) + rake, Vector3(w0.x, g + 1.28, w0.y) + rake,
			Vector3(a.x, 0.42, a.y).normalized(), Color("#4b6470"))
	if i % 2 == 1:
		var cover := PackedVector2Array([c - a * hl * 0.35 + b * hb * 0.78, c - a * hl * 0.9 + b * hb * 0.72,
				c - a * hl * 0.9 - b * hb * 0.72, c - a * hl * 0.35 - b * hb * 0.78])
		var canvas: Color = [Color("#26476a"), Color("#606e70"), Color("#a99c81")][i % 3]
		_prism(cover, g + 0.60, g + 0.88, canvas.darkened(0.27), canvas, M_STONE, M_STONE)


## The three different houseboat roofs from the winter photos, with glazing on the basin side.
func _port_houseboat(c: Vector2, d: Vector2, i: int) -> void:
	_o = c
	_a = d
	_b = Vector2(d.y, -d.x)
	var hu := 5.75 + float(i % 2) * 1.05
	var hv := 2.12
	var col: Color = PORT_HOUSEBOATS[i]
	var hull := _rect(0, 0, hu, hv)
	var water := _mean_ground(hull)
	_g = water
	var cabin := _rect(-0.35, 0, hu - 1.45, hv - 0.29)
	_prism(hull, water - 0.36, water + 0.55, Color("#3b3e43"), Color("#6c5a48"), M_STONE, M_STONE)
	_prism(cabin, water + 0.53, water + 2.91, col, Color.TRANSPARENT, M_STONE)
	if i == 2:
		_gable(hu - 1.78, -hu + 1.08, 0.0, hv - 0.25, water + 2.91, 1.04, col, PORT_COPPER)
	else:
		_prism(_rect(-0.35, 0, hu - 1.4, hv - 0.23), water + 2.9, water + 3.09,
				col.lightened(0.1), col.darkened(0.15), M_STONE, M_STONE)
		if i == 1:
			_barge_rail(-hu + 1.1, hu - 1.8, -hv + 0.33, hv - 0.33, water + 3.08, 0.64, 0.06, Color("#c9ccd0"))
	_collide(hull)
	var width := kit_front_out(cabin[2], cabin[3], Vector2(d.y, -d.x))
	kit_night("hotel_grid")  # Profile: hotel_grid keeps the houseboat glazing pale warm.
	kit_flat(width)
	for u: float in kit_rhythm(0.4, width - 0.4, [-0.6, 2, 2, -0.45]):
		kit_casement(u, water + 1.11, 1.24, minf(width * 0.154, 1.40), Color("#30373a"), Color("#798d91"), Bars.MULLION, false)


## Monkey Love's garden at Bulwar Flotylli Pińskiej 1A, south of Most Łazienkowski (F, 2026-11-07,
## his photos IMG_7476-7477), as the parody "Małpi Love": dark vertical-board timber cabins under
## low black metal gables, one end wall painted yolk yellow, a grey-roofed kiosk, and between them a
## gravel garden of plank tables and benches under white market umbrellas, with festoons. The OSM
## outline (one block, 4.3 m) is the whole garden: the cabins take its two ends and its two bumps.
const MONKEY_AT := Vector2(1736.0, 1320.0)
const MONKEY_WALL := Color("#5c3d28")
const MONKEY_BATTEN := Color("#3f291b")
const MONKEY_ROOF := Color("#2a2d30")
const MONKEY_KIOSK_ROOF := Color("#8b9095")
const MONKEY_YELLOW := Color("#f0ac1c")
const MONKEY_GRAVEL := Color("#cdc3ae")
const MONKEY_UMBRELLA := Color("#ecebe4")
const MONKEY_PLANK := Color("#9a7552")


func _find_monkey() -> void:
	var q := _tallest_at(MONKEY_AT)
	if q.size() < 3:
		return
	_add_site("monkey_love", [_largest(Geometry2D.offset_polygon(q, 0.8, Geometry2D.JOIN_MITER))])
	if not sites.is_empty() and sites[-1]["key"] == "monkey_love":
		sites[-1]["garden"] = q


## A timber cabin at a local spot: board walls (dark battens every 0.6 m on the long sides), a
## low gable along u with an overhang, and its ring for the cars. Returns the eaves height.
func _monkey_cabin(cu: float, cv: float, hu: float, hv: float, g: float, h: float, roof: Color) -> float:
	var none := Color(0, 0, 0, 0)
	var eave := g + h
	_prism(_rect(cu, cv, hu, hv), g - 0.3, eave, MONKEY_WALL, none, M_STONE)
	_collide(_rect(cu, cv, hu, hv))
	for sd: float in [-1.0, 1.0]:
		var k := 0
		var u := cu - hu + 0.3
		while u < cu + hu - 0.2:
			if k % 2 == 1:
				_lbox(u, cv + sd * (hv + 0.03), 0.04, 0.03, g, eave - 0.05, MONKEY_BATTEN, M_STONE)
			u += 0.6
			k += 1
	var keep := _o
	_o = _w(cu, cv)
	_gable(hu + 0.4, -hu - 0.4, 0.0, hv + 0.45, eave, minf(0.9, hv * 0.3), MONKEY_WALL, roof)
	_o = keep
	return eave


func _build_monkey_love(site: Dictionary) -> void:
	var q: PackedVector2Array = site["garden"]
	var f := _barge_frame(q)
	if f.is_empty():
		return
	_barge_set(f)
	var hu: float = f[3]
	var hv: float = f[4]
	var g := INF
	for p in q:
		g = minf(g, map.terrain_height(p.x, p.y))
	_g = g
	_mode = M_STONE
	var none := Color(0, 0, 0, 0)
	# The gravel garden over the strip between the cabins.
	var mid := minf(7.5, hu * 0.45)
	_prism(_rect(0.0, 0.0, mid, hv - 0.3), g - 0.3, g + 0.05, MONKEY_GRAVEL.darkened(0.2), MONKEY_GRAVEL, M_STONE, M_STONE)
	# The cabins at both ends of the strip (the north one with the yellow end wall and door).
	var cab := minf(4.0, (hu - mid) * 0.5 + 0.3)
	var n_u := -hu + cab + 0.3
	var s_u := hu - cab - 0.3
	var cv := minf(4.5, hv - 0.6)
	var eave := _monkey_cabin(n_u, 0.0, cab, cv, g, 3.0, MONKEY_ROOF)
	_monkey_cabin(s_u, 0.0, cab, cv, g, 2.8, MONKEY_ROOF)
	# The yellow bay on the north cabin's garden end: the painted wall and a dark door in it.
	_lbox(n_u + cab + 0.04, -cv * 0.35, 0.04, cv * 0.45, g, eave - 0.1, MONKEY_YELLOW, M_STONE)
	_lbox(n_u + cab + 0.08, -cv * 0.35, 0.03, 0.55, g, g + 2.1, Color("#2c2620"), M_STONE)
	# The kiosk on the river-side bump (grey roof, as behind the cabins in IMG_7476) and the bar
	# hut on the land-side bump, if the outline has them (the strip is half as wide as the box).
	if hv > 8.0:
		var bump := hv - 5.6
		_monkey_cabin(3.6, -hv + bump * 0.5 + 0.2, 2.9, bump * 0.45, g, 2.6, MONKEY_KIOSK_ROOF)
		_monkey_cabin(-3.7, hv - bump * 0.5 - 0.2, 2.9, bump * 0.45, g, 2.6, MONKEY_ROOF)
	# Plank tables with two benches each, under white market umbrellas: two rows down the garden.
	var k := 0
	for row: float in [-1.0, 1.0]:
		var uu := -mid + 2.4
		while uu <= mid - 2.0:
			var v := row * minf(2.6, hv * 0.3)
			_lbox(uu, v, 0.9, 0.4, g, g + 0.75, MONKEY_PLANK.darkened(0.2), M_STONE, MONKEY_PLANK)
			for sd: float in [-1.0, 1.0]:
				_lbox(uu, v + sd * 0.75, 0.9, 0.16, g, g + 0.45, MONKEY_PLANK.darkened(0.3), M_STONE, MONKEY_PLANK.darkened(0.1))
			if k % 2 == 0:
				_prism(_rect(uu, v, 0.04, 0.04), g + 0.75, g + 2.4, BARGE_POST, none, M_STONE)
				_mode = M_STONE
				_pyramid(_circle(_w(uu, v), 1.7, 8), g + 2.25, g + 2.75, MONKEY_UMBRELLA)
			uu += 3.4
			k += 1
	# Festoons between the cabins' garden corners over the tables.
	var posts: Array[Vector3] = []
	for c: Vector2 in [Vector2(n_u + cab, -cv), Vector2(s_u - cab, -cv), Vector2(s_u - cab, cv), Vector2(n_u + cab, cv)]:
		posts.append(_barge_post(c.x, c.y, g, 3.1))
	_barge_festoon(posts[0], posts[1], 0.6, 9)
	_barge_festoon(posts[3], posts[2], 0.6, 9)
	_barge_festoon(posts[0], posts[2], 0.8, 10)
	# The name on the north cabin's garden end, above the yellow bay, in warm neon.
	var at := _w(n_u + cab + 0.12, cv * 0.3)
	signs.append(["MAŁPI LOVE", Vector3(at.x, eave - 0.55, at.y), Vector3(_a.x, 0.0, _a.y), 0.34, Color(1.0, 0.72, 0.3)])
	_g = g


## True where the water map says there is open water (a boat's centre wants a metre of it).
func _marina_wet(p: Vector2, margin: float) -> bool:
	return not map.has_method("shore_distance") or map.shore_distance(p.x, p.y) > margin


func _build_marina(site: Dictionary) -> void:
	_marina_club(site["club"])
	var n := 0
	# Berths: boats along x with the bow to the east, two to a slip where the water goes on.
	for slip: Array in MARINA_SLIPS:
		for x: float in slip[1]:
			var c := Vector2(x, slip[0])
			if _marina_wet(c, 1.2) and _marina_wet(c + Vector2(4.0, 0.0), 0.6) and _marina_wet(c - Vector2(4.0, 0.0), 0.6):
				_sailboat(c, Vector2.RIGHT, 8.4 + 0.3 * (n % 3), n)
				n += 1
	# Alongside the dam, bows to the west, the head of the harbour.
	for c: Vector2 in MARINA_DAM:
		if _marina_wet(c, 0.8):
			_sailboat(c, Vector2.LEFT, 9.0 + 0.4 * (n % 3), n)
			n += 1
	# On buoys in the big basin, all bows into the wind, each a little off the next.
	for c: Vector2 in MARINA_BUOYS:
		if _marina_wet(c, 8.0):
			var d := MARINA_WIND.rotated(0.18 * float(n % 5 - 2)).normalized()
			_sailboat(c, d, 8.6 + 0.8 * (n % 4), n)
			_marina_buoy(c + d * 7.5)
			n += 1
	for c: Vector2 in MARINA_LAMPS:
		_marina_lamp(c)


## One sailboat on the water at `c`, bow towards `d`: a hull with a dark sheer band and a deck, a
## doghouse, a mast with a forestay and a furled sail on the boom.
func _sailboat(c: Vector2, d: Vector2, length: float, i: int) -> void:
	var g: float = map.terrain_height(c.x, c.y)
	_g = g
	var none := Color(0, 0, 0, 0)
	var a := d.normalized()
	var b := Vector2(-a.y, a.x)
	var hl := length * 0.5
	var hb := length * 0.15
	var hull := PackedVector2Array([c + a * hl, c + a * hl * 0.45 + b * hb, c - a * hl * 0.8 + b * hb, c - a * hl + b * hb * 0.7,
			c - a * hl - b * hb * 0.7, c - a * hl * 0.8 - b * hb, c + a * hl * 0.45 - b * hb])
	var col: Color = MARINA_HULLS[i % MARINA_HULLS.size()]
	_prism(hull, g - 0.35, g + 0.35, col.darkened(0.25), none, M_STONE)
	_prism(hull, g + 0.35, g + 0.85, col, Color("#c9a77a"), M_STONE, M_STONE)
	var cab := PackedVector2Array([c + a * hl * 0.15 + b * hb * 0.6, c - a * hl * 0.5 + b * hb * 0.6,
			c - a * hl * 0.5 - b * hb * 0.6, c + a * hl * 0.15 - b * hb * 0.6])
	_prism(cab, g + 0.85, g + 1.35, Color("#e9e8e2"), Color("#d9d8d0"), M_STONE, M_STONE)
	var m0 := c + a * hl * 0.12
	var top := Vector3(m0.x, g + length * 1.15, m0.y)
	_beam(Vector3(m0.x, g + 0.85, m0.y), top, 0.1, Color("#c9ced2"))
	var bow := c + a * hl * 0.92
	_beam(Vector3(bow.x, g + 0.85, bow.y), top, 0.03, Color("#8a9096"), false)
	var boom_end := c - a * hl * 0.85
	_beam(Vector3(m0.x, g + 1.5, m0.y), Vector3(boom_end.x, g + 1.55, boom_end.y), 0.1, Color("#c9ced2"))
	_beam(Vector3(m0.x, g + 1.75, m0.y), Vector3(boom_end.x, g + 1.75, boom_end.y), 0.34, Color("#f0eadb"))


## A mooring buoy: a small red drum on the water.
func _marina_buoy(p: Vector2) -> void:
	_g = map.terrain_height(p.x, p.y)
	var ring := _circle(p, 0.35, 6)
	_prism(ring, _g - 0.1, _g + 0.35, Color("#d4483b"), Color("#d4483b"), M_STONE, M_STONE)


## A pier-end lamp: a post with a warm lantern (it glows at night).
func _marina_lamp(p: Vector2) -> void:
	var g: float = map.terrain_height(p.x, p.y)
	_g = g
	var sq := PackedVector2Array([p + Vector2(-0.05, -0.05), p + Vector2(0.05, -0.05), p + Vector2(0.05, 0.05), p + Vector2(-0.05, 0.05)])
	_prism(sq, g, g + 2.2, BARGE_POST, BARGE_POST, M_STONE, M_STONE)
	var lan := PackedVector2Array([p + Vector2(-0.14, -0.14), p + Vector2(0.14, -0.14), p + Vector2(0.14, 0.14), p + Vector2(-0.14, 0.14)])
	var keep := _mode
	_mode = M_LAMP
	_prism(lan, g + 2.2, g + 2.55, BARGE_BULB, BARGE_BULB, M_LAMP, M_LAMP)
	_mode = keep


## The club house on its mapped outline: piles into the water, white walls with a glazed upper
## band, a red hipped roof, a flagpole, and the name in neon on the face the camera sees.
func _marina_club(outline: PackedVector2Array) -> void:
	var none := Color(0, 0, 0, 0)
	var f := _barge_frame(outline)
	if f.is_empty():
		return
	_barge_set(f)
	var hu: float = f[3]
	var hv: float = f[4]
	var low := INF
	var quay := -INF
	for p in outline:
		var h: float = map.terrain_height(p.x, p.y)
		low = minf(low, h)
		quay = maxf(quay, h)
	quay = maxf(quay, low + 0.8)
	_g = low
	_prism(outline, low - 0.8, quay, Color("#5b5650"), Color("#8a7a62"), M_STONE, M_STONE)
	var walls := _largest(Geometry2D.offset_polygon(outline, -0.3, Geometry2D.JOIN_MITER))
	if walls.size() < 3:
		walls = outline
	var eave := quay + 5.4
	_prism(walls, quay, quay + 2.7, MARINA_WALL, none, M_STONE)
	_prism(walls, quay + 2.7, eave, Color("#6e8a96"), none, M_PAVILION)
	_mullions(walls, quay + 2.7, eave, 1.6, 0.05, MARINA_WALL)
	_mode = M_STONE
	_prism(_rect(0.0, 0.0, hu + 0.5, hv + 0.5), eave, eave + 0.25, MARINA_TRIM, MARINA_ROOF, M_STONE, M_STONE)
	_hip(0.0, 0.0, hu + 0.45, hv + 0.45, eave + 0.25, 2.6, MARINA_ROOF)
	var fp := _w(-hu + 0.8, -hv + 0.8)
	var base := Vector3(fp.x, quay + 0.2, fp.y)
	_beam(base, base + Vector3.UP * 9.0, 0.12, Color("#c9ced2"))
	var nf := Vector3(_a.x, 0.0, _a.y)
	var fd := Vector3(_b.x, 0.0, _b.y) * 1.5
	_quad(base + Vector3.UP * 8.0, base + Vector3.UP * 8.0 + fd, base + Vector3.UP * 9.0 + fd, base + Vector3.UP * 9.0, nf, BARGE_FLAG_W)
	_quad(base + Vector3.UP * 7.0, base + Vector3.UP * 7.0 + fd, base + Vector3.UP * 8.0 + fd, base + Vector3.UP * 8.0, nf, BARGE_FLAG_R)
	var best := -INF
	var at := Vector2.ZERO
	var out := Vector2.ZERO
	var room := 0.0
	for face: Array in [[_a, _w(hu + 0.55, 0.0), 2.0 * hv], [-_a, _w(-hu - 0.55, 0.0), 2.0 * hv],
			[_b, _w(0.0, hv + 0.55), 2.0 * hu], [-_b, _w(0.0, -hv - 0.55), 2.0 * hu]]:
		var d := (face[0] as Vector2).dot(BEHIND_FACE)
		if d > best:
			best = d
			out = face[0]
			at = face[1]
			room = face[2]
	var word := "PRZYSTAŃ"
	var k := minf(0.5, (room - 1.0) / Neon.length_of(word))
	signs.append([word, Vector3(at.x, quay + 3.0, at.y), Vector3(out.x, 0.0, out.y), k, MARINA_NEON])
	_collide(outline)


# The cross-city line's underground station by the Palace (1963): above ground only two long
# pavilions by Romanowicz and Szymaniak, "oversized shelters" over the stairs down to the
# platforms. Built from their two OSM outlines as glass halls under a deep light fascia and a
# thin roof, the station's name on the side the camera sees.


# --- The Vistula boulevards' dressing (2026-11-02, docs/landmarks/specs/bulwary.md) -----------

## Where each group's outlines lie (the bake's buildings, found by position and kind).
const BULWAR_PAW_BOX := Rect2(-270.0, -1510.0, 250.0, 250.0)
const BULWAR_BAR_BOXES := [Rect2(25.0, -1110.0, 40.0, 45.0), Rect2(195.0, -1068.0, 50.0, 43.0), Rect2(670.0, -575.0, 42.0, 50.0)]
## The timber deck strips by the water: centre x, z and the shore's direction there (measured
## from the bake's shore runs, 4.5 m in from the edge, clear of buildings, steps, roads and
## the children's pool at BULWARY_POOL).
const BULWAR_DECKS := [
	[-457.4, -1814.1, -0.532, -0.847], [-427.2, -1766.0, -0.532, -0.847], [-349.3, -1645.1, -0.552, -0.834],
	[-315.1, -1596.7, -0.579, -0.815], [28.2, -1237.2, -0.772, -0.635],
	[84.1, -1191.1, -0.762, -0.647], [127.1, -1154.6, -0.762, -0.647], [206.9, -1086.5, -0.749, -0.662],
	# The two strips on either side of flight 679 would now straddle the new lower rows and stone slope.
	[388.0, -921.8, -0.680, -0.733],
	# The banks by the Syrenka and on Solec have their own rows and landings.
]
const BULWAR_DECK_HU := 5.0    # a strip's half length along the shore
const BULWAR_DECK_HV := 1.6    # its half depth
const BULWAR_DECK_H := 0.25    # its top over the ground
const BULWAR_TIMBER := Color("#a37a52")
## The concrete, metal and fabric shared by the pavilion row (refs/blvd/sheet_00–02.jpg).
const BULWAR_PLINTH := Color("#45484d")
const BULWAR_ROOF := Color("#2e3238")
const BULWAR_RAIL := Color("#666a6b")
const BULWAR_CREAM := Color("#eee2c8")
const BULWAR_PLINTH_H := 1.10
const BULWAR_LEAN := 0.42
const BULWAR_GLASS := Color("#434f55")
const BULWAR_PAW_H := 3.94
## Per pavilion, north-west to south-east: the end the pergola stands on (+1 the south-east one).
const BULWAR_PERGOLA_ENDS: Array[float] = [1.0, -1.0, 1.0, -1.0, -1.0, 1.0]
## Per pavilion, north-west to south-east: parody word, fin stain, umbrella canvas, river deck depth.
const BULWAR_PAWS := [
	["CUDAK", Color("#9b5435"), Color("#f2efe6"), 3.2],
	["", Color("#8b593b"), Color("#b5b6b4"), 2.8],
	["POMOSTEK", Color("#a66a43"), Color("#eae0c9"), 3.3],
	["", Color("#b7804b"), Color("#c2c2bd"), 2.9],
	["RZECZKA", Color("#7f5036"), Color("#d8d4c8"), 3.2],
	["BAR", Color("#a26c43"), Color("#efe6cf"), 3.0],
]
## The first three older containers keep their paint. The modular kiosks use near-black panels.
const BULWAR_BOXES := [Color("#2f6f8f"), Color("#c8452f"), Color("#e2b23a")]
const BULWAR_KIOSK := Color("#27292b")
## Per group (BULWAR_BAR_BOXES order): the neon word on its first box.
## Groups 3 to 7 are the extra kiosks of the row before Pawilon Tańca (TN_KIOSK_WORDS).
const BULWAR_BAR_WORDS := ["PIWO", "LEMONIADA", "ZAPIEKANKI", "GOFRY", "LODY", "PIWO", "ZAPIEKANKI", "KAWA"]
## Per group: which side of the boxes the chairs go, +1 the river's, -1 inland (measured in
## the shots: Karowa's containers stand in the park, the others with the road behind them).
const BULWAR_BAR_FRONT := [-1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0]
## The deck chairs' canvas, in turn.
const BULWAR_CANVAS := [Color("#2f6fb0"), Color("#ece6d4"), Color("#d9483b"), Color("#f0b429"), Color("#3f9a76")]


func _find_bulwar_dress() -> void:
	var paws: Array = []
	var bars: Array = []
	for bld in data.get("buildings", []):
		var q := _pts(bld["p"])
		if q.size() < 3:
			continue
		var c := _centre(q)
		var kind := str(bld.get("kind", ""))
		if kind == "pavilion" and BULWAR_PAW_BOX.has_point(c):
			paws.append(q)
			continue
		# The four bars on the boulevard's lawn are `bulwar_syrenka_bary`'s, not containers as well.
		if BS_BARS.any(func(b: Array) -> bool: return Geometry2D.is_point_in_polygon(b[0], q)):
			continue
		for i in BULWAR_BAR_BOXES.size():
			if (BULWAR_BAR_BOXES[i] as Rect2).has_point(c) and kind in ["pavilion", "service", "yes"]:
				bars.append([i, q])
				break
	# North-west to south-east along the river, so each keeps its style on both city paths.
	var along := func(a: PackedVector2Array, b: PackedVector2Array) -> bool:
		return _centre(a).dot(Vector2(0.665, 0.747)) < _centre(b).dot(Vector2(0.665, 0.747))
	paws.sort_custom(along)
	bars.sort_custom(func(a: Array, b: Array) -> bool:
		return a[0] < b[0] if a[0] != b[0] else along.call(a[1], b[1]))
	if not paws.is_empty():
		var zone: Array = []
		var frames: Array = []
		for q: PackedVector2Array in paws:
			zone.append(_largest(Geometry2D.offset_polygon(q, 0.8, Geometry2D.JOIN_MITER)))
			frames.append(_barge_frame(q))
		_add_site("bulwary_pawilony", zone)
		if not sites.is_empty() and sites[-1]["key"] == "bulwary_pawilony":
			sites[-1]["frames"] = frames
	if not bars.is_empty():
		var zone: Array = []
		var items: Array = []
		for e: Array in bars:
			zone.append(_largest(Geometry2D.offset_polygon(e[1], 0.8, Geometry2D.JOIN_MITER)))
			items.append([e[0], _barge_frame(e[1])])
		# Phase C (2026-11-19, F's aerial photo of the Pawilon: ~10 dark kiosks in a row): five
		# more containers on the line of the mapped ones, each its own group (word, dark paint).
		var dir := TN_KIOSK_DIR.normalized()
		for k in TN_KIOSK_WORDS.size():
			var kc := TN_KIOSK_FROM + TN_KIOSK_DIR * (TN_KIOSK_STEP * float(k + 1) + 0.8)
			# The row stops before Punkt widokowy (2026-12-11): the 3D Tiles show no kiosk on the
			# plaza, whose seat flight and paving bands begin at u PW_NW_END of its frame.
			if (kc - PW_O).dot(PW_U) + TN_KIOSK_HU > PW_NW_END:
				continue
			var kb := Vector2(-dir.y, dir.x)
			zone.append(PackedVector2Array([kc - dir * (TN_KIOSK_HU + 0.8) - kb * (TN_KIOSK_HV + 0.8), kc + dir * (TN_KIOSK_HU + 0.8) - kb * (TN_KIOSK_HV + 0.8),
					kc + dir * (TN_KIOSK_HU + 0.8) + kb * (TN_KIOSK_HV + 0.8), kc - dir * (TN_KIOSK_HU + 0.8) + kb * (TN_KIOSK_HV + 0.8)]))
			items.append([3 + k, [kc, dir, kb, TN_KIOSK_HU, TN_KIOSK_HV]])
		_add_site("bulwary_bary", zone)
		if not sites.is_empty() and sites[-1]["key"] == "bulwary_bary":
			sites[-1]["items"] = items
	# The deck strips: no building stands there, the zone is just their own plan.
	var decks: Array = []
	for d: Array in BULWAR_DECKS:
		var c := Vector2(d[0], d[1])
		var t := Vector2(d[2], d[3])
		var n := Vector2(-t.y, t.x)
		decks.append(PackedVector2Array([c - t * BULWAR_DECK_HU - n * BULWAR_DECK_HV, c + t * BULWAR_DECK_HU - n * BULWAR_DECK_HV,
				c + t * BULWAR_DECK_HU + n * BULWAR_DECK_HV, c - t * BULWAR_DECK_HU + n * BULWAR_DECK_HV]))
	_add_site("bulwary_pomosty", decks)


## Set the local frame on an outline's box (u along it, v across) with its v axis turned so
## +v points to the river; returns the ground (the lowest under the box).
func _bulwar_set(f: Array) -> float:
	_o = f[0]
	_a = f[1]
	_b = f[2]
	if _b.dot(BULWAR_RIVER) < 0.0:
		_a = -_a
		_b = -_b
	var hu: float = f[3]
	var hv: float = f[4]
	_g = _ground_under(PackedVector2Array([_w(-hu, -hv), _w(hu, -hv), _w(hu, hv), _w(-hu, hv)]))
	return _g


## Six summer bars share the same section, with the canopy taking one end of each mapped footprint.
func _build_bulwar_pavilions(site: Dictionary) -> void:
	for i: int in site["frames"].size():
		var f: Array = site["frames"][i]
		_bulwar_set(f)
		_walls.clear()
		_caps.clear()
		_mode = M_STONE
		var sty: Array = BULWAR_PAWS[i % BULWAR_PAWS.size()]
		var open_end := BULWAR_PERGOLA_ENDS[i % BULWAR_PERGOLA_ENDS.size()] * signf(_a.dot(BULWARY_AXIS))
		var hu: float = f[3]
		var hv: float = f[4]
		var canopy := minf(9.4, hu * 0.55)
		var u0 := -hu + canopy if open_end < 0.0 else -hu
		var u1 := hu - canopy if open_end > 0.0 else hu
		var house := Vector2(u0, u1)
		var plinth := _bulwar_chamfer(-hu, hu, hv, 0.68)
		_g = _ground_under(plinth)
		var base := _g + BULWAR_PLINTH_H
		var top := _g + BULWAR_PAW_H
		_prism(plinth, _g - 0.15, base, BULWAR_PLINTH, BULWAR_PLINTH.lightened(0.13), M_STONE, M_STONE)
		_collide(plinth)
		_bulwar_paw_shell(house, hv, base, top, sty[1], i)
		_bulwar_paw_ramp(house, hv, base, open_end)
		var pergola := Vector2(hu - canopy, hu) if open_end > 0.0 else Vector2(-hu, -hu + canopy)
		_bulwar_paw_pergola(pergola, hv, base, top, sty[1], 6 + i % 3)
		_bulwar_paw_patio(hu, hv, sty[3], sty[2], i, open_end)
		var word: String = sty[0]
		if word != "":
			var origin := _o
			_o = _w((u0 + u1) * 0.5, 0.0)
			_bulwar_sign(word, (u1 - u0) * 0.5 - 0.28, hv - 0.52, top + 0.14, Neon.colour_for(word, float(i + 1) / 7.0))
			_o = origin


## A chamfered ring in the pavilion frame. The long edges stay at indices 1 and 5.
func _bulwar_chamfer(u0: float, u1: float, hv: float, cut: float) -> PackedVector2Array:
	return PackedVector2Array([_w(u0, -hv + cut), _w(u0 + cut, -hv), _w(u1 - cut, -hv), _w(u1, -hv + cut),
			_w(u1, hv - cut), _w(u1 - cut, hv), _w(u0 + cut, hv), _w(u0, hv - cut)])


func _bulwar_point(u: float, v: float, y: float) -> Vector3:
	var p := _w(u, v)
	return Vector3(p.x, y, p.y)


## Draw the raked glazing behind the fins. The inland face has a recessed service bay.
func _bulwar_paw_shell(house: Vector2, hv: float, base: float, top: float, wood: Color, index: int) -> void:
	var eave := top - 0.52
	var mid := (house.x + house.y) * 0.5
	var pane_v := hv - 0.39
	var bottom := _bulwar_chamfer(house.x + 0.10, house.y - 0.10, pane_v, 0.62)
	var upper := _bulwar_chamfer(house.x + 0.10 + BULWAR_LEAN, house.y - 0.10 - BULWAR_LEAN, pane_v - BULWAR_LEAN, 0.62)
	_mode = M_PAVILION + 0.75
	for k in bottom.size():
		if k == 1:
			continue
		var j := (k + 1) % bottom.size()
		kit_raked_pane(bottom[k], bottom[j], upper[j], upper[k], base, eave, _out(bottom, bottom[k], bottom[j]), BULWAR_GLASS)
	for door_side: float in [-1.0, 1.0]:
		var corner := 1 if door_side < 0.0 else 2
		var u := mid + door_side * 1.55
		var a := _w(u, -pane_v)
		var b := _w(u, -pane_v + BULWAR_LEAN)
		_mode = M_PAVILION + 0.75
		kit_raked_pane(bottom[corner], a, b, upper[corner], base, eave, -_b, BULWAR_GLASS.darkened(0.12))
		_mode = M_STONE
		kit_raked_pane(a, a + _b * 0.74, b + _b * 0.74, b, base, eave, -_a * door_side, BULWAR_ROOF)
	kit_raked_pane(_w(mid - 1.55, -pane_v + 0.74), _w(mid + 1.55, -pane_v + 0.74),
			_w(mid + 1.55, -pane_v + BULWAR_LEAN + 0.74), _w(mid - 1.55, -pane_v + BULWAR_LEAN + 0.74),
			base, eave, -_b, BULWAR_ROOF.darkened(0.33))
	## The round of chamfers leaves the long screens a clear run. Each pair leans together,
	## and the shorter timber screens mix closely spaced upright slats into the same frame.
	var left := house.x + 1.3
	var right := house.y - 1.3
	var pairs := maxi(1, roundi((right - left) / 2.2))
	for side: float in [-1.0, 1.0]:
		var screen := lerpf(left, right, 0.73 if index % 2 == 0 else 0.25)
		for k in pairs:
			var c := lerpf(left, right, (float(k) + 0.5) / pairs)
			if side < 0.0 and absf(c - mid) < 2.5:
				continue
			if side < 0.0 and absf(c - screen) < 2.4:
				for j in 4:
					var u := c + (float(j) - 1.5) * 0.46
					_beam(_bulwar_point(u, side * (hv - 0.19), base),
							_bulwar_point(u, side * (hv - 0.19 - BULWAR_LEAN), eave), 0.13, wood.darkened(0.10), false)
			else:
				for lean: float in [-1.0, 1.0]:
					_beam(_bulwar_point(c + lean * 0.55, side * (hv - 0.19), base),
							_bulwar_point(c + lean * 0.23, side * (hv - 0.19 - BULWAR_LEAN), eave),
							0.21, wood.lightened(0.055 * float(k % 3)), false)
	## Roof fascia set back from the bottom of the fins, with separate pale decking inside the rail.
	var rim := _bulwar_chamfer(house.x + 0.31, house.y - 0.31, hv - 0.52, 0.62)
	_prism(rim, eave, top, BULWAR_ROOF, BULWAR_ROOF, M_STONE, M_STONE)
	_soffit(rim, eave, BULWAR_ROOF.darkened(0.12))
	_bulwar_boards(mid, 0.0, (house.y - house.x) * 0.5 - 0.94, hv - 0.76, top, top + 0.065, Color("#aeaeaa"))
	var rail := _bulwar_chamfer(house.x + 0.44, house.y - 0.44, hv - 0.65, 0.62)
	for k in rail.size():
		_bulwar_paw_rail(rail[k], rail[(k + 1) % rail.size()], top, top)
	if index % 2 == 0:
		_lbox(mid + 1.2, 0.2, 1.25, 0.66, top + 0.065, top + 0.40, BULWAR_ROOF, M_STONE, Color("#60747c"))
	else:
		_bulwar_planter(mid - 1.0, 0.35, top + 0.065, 1.15)


## The skirt closes the decking below flush boards. Seams are colour changes on shared edges.
func _bulwar_boards(u: float, v: float, hu: float, hv: float, bottom: float, y: float, col: Color) -> void:
	_prism(_rect(u, v, hu, hv), bottom, y, col.darkened(0.24), Color.TRANSPARENT, M_STONE)
	var boards := maxi(1, roundi(2.0 * hv / 0.34))
	_mode = M_STONE
	for j in boards:
		var v0 := v - hv + 2.0 * hv * float(j) / boards
		var v1 := v - hv + 2.0 * hv * float(j + 1) / boards
		var shade := col.darkened(0.045 * float(j % 4))
		_quad(_bulwar_point(u - hu, v0, y), _bulwar_point(u + hu, v0, y),
				_bulwar_point(u + hu, v1, y), _bulwar_point(u - hu, v1, y), Vector3.UP, shade)


## Slim posts and an open handrail follow the roof, the covered deck or a sloping access ramp.
func _bulwar_paw_rail(a: Vector2, b: Vector2, y0: float, y1: float) -> void:
	var length := a.distance_to(b)
	var inset := 0.075 / length
	var p := Vector3(a.x, y0, a.y)
	var q := Vector3(b.x, y1, b.y)
	var h := Vector3.UP * 0.97
	_beam(p.lerp(q, inset) + h, p.lerp(q, 1.0 - inset) + h, 0.08, BULWAR_RAIL, false)
	var posts := maxi(1, ceili(length / 3.6))
	for j in posts:
		var foot := p.lerp(q, (float(j) + 0.5) / posts)
		_beam(foot, foot + h, 0.075, BULWAR_RAIL, false)


## The service landing and ramp run lengthwise beside the cycle path. The foot takes its level
## from its own patch of ground while the top meets the plinth.
func _bulwar_paw_ramp(house: Vector2, hv: float, base: float, end: float) -> void:
	var mid := (house.x + house.y) * 0.5
	var pitch := minf(7.4, (house.y - house.x) * 0.5 - 2.4)
	var u0 := mid - end * 1.55
	var u1 := u0 - end * pitch
	var v0 := -hv - 1.46
	var v1 := -hv - 0.065
	var landing := _rect(mid, -hv - 0.70, 1.55, 0.76)
	var y0 := base + 0.065
	_prism(landing, _ground_under(landing) - 0.12, y0, BULWAR_PLINTH, BULWAR_PLINTH.lightened(0.13), M_STONE, M_STONE)
	var ring := _rect((u0 + u1) * 0.5, (v0 + v1) * 0.5, absf(u1 - u0) * 0.5, (v1 - v0) * 0.5)
	var g := _ground_under(ring) - 0.10
	var toe := _rect(u1, (v0 + v1) * 0.5, 0.16, (v1 - v0) * 0.5)
	var y1 := minf(y0, _ground_under(toe) + 0.085)
	var a := _bulwar_point(u0, v0, y0)
	var b := _bulwar_point(u1, v0, y1)
	var c := _bulwar_point(u1, v1, y1)
	var d := _bulwar_point(u0, v1, y0)
	var n := (b - a).cross(d - a).normalized()
	_quad(a, b, c, d, n if n.y > 0.0 else -n, BULWAR_PLINTH.lightened(0.15))
	_bulwar_ramp_edge(a, b, g, -_b)
	_bulwar_ramp_edge(c, d, g, _b)
	_bulwar_ramp_edge(b, c, g, -_a * end)
	_bulwar_paw_rail(_w(u0, v0 + 0.075), _w(u1, v0 + 0.075), y0, y1)
	# The ramp and its landing are one low block to a car.
	_collide_low(_rect((mid + end * 1.55 + u1) * 0.5, (v0 + v1) * 0.5, absf(mid + end * 1.55 - u1) * 0.5, (v1 - v0) * 0.5), BULWAR_PLINTH_H)
	_bulwar_paw_rail(_w(mid - 1.55, v0 + 0.075), _w(mid + 1.55, v0 + 0.075), y0, y0)


func _bulwar_ramp_edge(a: Vector3, b: Vector3, g: float, out: Vector2) -> void:
	_quad(Vector3(a.x, g, a.z), Vector3(b.x, g, b.z), b, a, Vector3(out.x, 0.0, out.y), BULWAR_PLINTH)


## Rust trestles carry the pleated cream fabric. Two planes per bay make the fold visible
## from overhead and from below; the fabric lies over the cross beams, so that from the game's view it reads
## as one pale roof and the beams do not flicker through it.
func _bulwar_paw_pergola(span: Vector2, hv: float, base: float, top: float, wood: Color, bays: int) -> void:
	var length := span.y - span.x
	var mid := (span.x + span.y) * 0.5
	var y := top - 0.43
	var half_v := hv - 0.60
	var edge := wood.darkened(0.26)
	_bulwar_boards(mid, 0.0, length * 0.5 - 0.16, hv - 0.55, base, base + 0.065, BULWAR_TIMBER)
	for side: float in [-1.0, 1.0]:
		var v := side * half_v
		_beam(_bulwar_point(span.x + 0.12, v, y), _bulwar_point(span.y - 0.16, v, y), 0.20, edge, false)
		for t in 2:
			var centre := lerpf(span.x, span.y, 0.18 + 0.64 * t)
			for leg: float in [-1.0, 1.0]:
				_beam(_bulwar_point(centre + leg * 0.88, v + side * 0.23, base),
						_bulwar_point(centre + leg * 0.14, v, y), 0.20, wood, false)
		var rail_v := side * (hv - 0.12)
		_bulwar_paw_rail(_w(span.x + 0.70, rail_v), _w(span.y - 0.70, rail_v), base, base)
	for j in bays + 1:
		var u := lerpf(span.x + 0.18, span.y - 0.22, float(j) / bays)
		_beam(_bulwar_point(u, -half_v + 0.09, y + 0.14), _bulwar_point(u, half_v - 0.09, y + 0.14),
				0.14, edge, false)
		if j == bays:
			continue
		var next := lerpf(span.x + 0.18, span.y - 0.22, float(j + 1) / bays)
		var fold := (u + next) * 0.5
		_bulwar_cloth(u + 0.065, fold, half_v, y + 0.36, y + 0.29, BULWAR_CREAM)
		_bulwar_cloth(fold, next - 0.065, half_v, y + 0.29, y + 0.36, BULWAR_CREAM.darkened(0.105))


func _bulwar_cloth(u0: float, u1: float, hv: float, y0: float, y1: float, col: Color) -> void:
	var a := _bulwar_point(u0, -hv, y0)
	var b := _bulwar_point(u1, -hv, y1)
	var c := _bulwar_point(u1, hv, y1)
	var d := _bulwar_point(u0, hv, y0)
	var n := (b - a).cross(d - a).normalized()
	if n.y < 0.0:
		n = -n
	var down := Vector3.DOWN * 0.065
	_quad(a, b, c, d, n, col)
	_quad(a + down, b + down, c + down, d + down, -n, col.darkened(0.16))


## Each river terrace has its own timber platform, summer tables, planters and a serving counter.
func _bulwar_paw_patio(hu: float, hv: float, depth: float, canvas: Color, index: int, end: float) -> void:
	var half := minf(hu - 1.4, hu * (0.55 + 0.10 * float(index % 3)))
	var u := (hu - half - 1.1) * end * 0.55
	var v := hv + 0.15 + depth * 0.5
	var deck := _bulwar_patio_deck(u, v, half, depth * 0.5)
	var tables := mini(4, maxi(2, roundi(2.0 * half / 4.8)))
	for k in tables:
		var at := u + end * lerpf(-half + 1.7, half - 1.6, float(k) / (tables - 1))
		if k == tables - 1:
			_barge_bar(at, v - 0.12, 0.95, 0.38, deck, BULWAR_TIMBER)
			_collide_low(_rect(at, v - 0.12, 0.95, 0.38), 1.2)
		else:
			_barge_umbrella(at, v + 0.08 * (k % 2), deck, 1.7, canvas)
	for side: float in [-1.0, 1.0]:
		_bulwar_planter(u + side * (half - 0.63), v + depth * 0.32, deck, 0.52)
		_collide_low(_rect(u + side * (half - 0.63), v + depth * 0.32, 0.52, 0.28), 0.75)
	var run := minf(half - 0.45, 5.0)
	var wire_v := v - depth * 0.5 + 0.29
	var head := deck + 2.55
	for side: float in [-1.0, 1.0]:
		_beam(_bulwar_point(u + side * run, wire_v, deck), _bulwar_point(u + side * run, wire_v, head),
				0.10, BULWAR_RAIL, false)
	var prev := _bulwar_point(u - run, wire_v, head)
	for k in range(1, 7):
		var t := float(k) / 6.0
		var at := _bulwar_point(u + lerpf(-run, run, t), wire_v, head - 1.0 * t * (1.0 - t))
		_beam(prev, at, 0.06, BULWAR_RAIL.darkened(0.26), false)
		if k < 6:
			_lbox(u + lerpf(-run, run, t), wire_v, 0.056, 0.056, at.y - 0.11, at.y, Color("#ffd18a"), M_LAMP)
		prev = at


## Deck boards and the edge share the top level. Sink the skirt to the lowest sample and
## keep the deck clear of the highest one where the terrain grid slopes across its footprint.
func _bulwar_patio_deck(u: float, v: float, hu: float, hv: float) -> float:
	var ring := _rect(u, v, hu, hv)
	var samples := ring.duplicate()
	var steps := ceili(2.0 * hu / 2.0)
	for k in range(steps + 1):
		var at := lerpf(u - hu, u + hu, float(k) / steps)
		for across: float in [-hv, 0.0, hv]:
			samples.append(_w(at, v + across))
	var g := _ground_under(samples)
	var high := g
	for p in samples:
		high = maxf(high, map.terrain_height(p.x, p.y))
	var y := high + 0.24
	_bulwar_boards(u, v, hu, hv, g - 0.12, y, BULWAR_TIMBER.lightened(0.09))
	return y


func _bulwar_planter(u: float, v: float, y: float, hu: float) -> void:
	_lbox(u, v, hu, 0.28, y, y + 0.35, BULWAR_ROOF)
	_lbox(u, v, hu - 0.08, 0.20, y + 0.28, y + 0.53, Color("#65734a"), M_STONE, Color("#7e8a5a"))


## A neon word standing on a box's top edge (half sizes hu, hv in the current frame), on the
## face that looks most towards the game's camera (BEHIND_FACE), sized to fit that face.
func _bulwar_sign(word: String, hu: float, hv: float, y: float, tube: Color) -> void:
	var best := -INF
	var at := Vector2.ZERO
	var out := Vector2.ZERO
	var room := 0.0
	for face: Array in [[_a, _w(hu + 0.05, 0.0), 2.0 * hv], [-_a, _w(-hu - 0.05, 0.0), 2.0 * hv],
			[_b, _w(0.0, hv + 0.05), 2.0 * hu], [-_b, _w(0.0, -hv - 0.05), 2.0 * hu]]:
		var d := (face[0] as Vector2).dot(BEHIND_FACE)
		if d > best:
			best = d
			out = face[0]
			at = face[1]
			room = face[2]
	var k := minf(0.4, maxf(0.15, (room - 0.6) / Neon.length_of(word)))
	signs.append([word, Vector3(at.x, y + 0.02, at.y), Vector3(out.x, 0.0, out.y), k, tube])


## Open modular bars face their own timber decks. Reskin the older containers in their existing
## parade of colours, with the rest picking up the black panel modules in sheets 08–09.
func _build_bulwar_bars(site: Dictionary) -> void:
	var signed := {}
	for i: int in site["items"].size():
		var e: Array = site["items"][i]
		var grp: int = e[0]
		var f: Array = e[1]
		var g := _bulwar_set(f)
		_walls.clear()
		_caps.clear()
		_mode = M_STONE
		var hu: float = f[3]
		var hv: float = f[4]
		## The mapped near-square kiosks have their longer edge across the promenade;
		## their service faces and decks still line up along the river.
		if grp == 1 and absf(_a.dot(BULWAR_RIVER)) > _b.dot(BULWAR_RIVER):
			var along := _b
			var river := _a * signf(_a.dot(BULWAR_RIVER))
			_a = along if along.cross(river) > 0.0 else -along
			_b = river
			hu = f[4]
			hv = f[3]
		var front: float = BULWAR_BAR_FRONT[grp]
		var old := grp == 0 and i < BULWAR_BOXES.size()
		var col: Color = BULWAR_BOXES[i] if old else BULWAR_KIOSK.lightened(0.025 * (i % 3))
		var roof := g + (2.60 if old else 2.72) + 0.065 * (i % 2)
		var body := _rect(0.0, 0.0, hu, hv)
		var back := -front * hv
		_bulwar_kiosk_panel(_w(-hu, back), _w(hu, back), -_b * front, g - 0.15, roof, col)
		var glass_end := -1.0 if _a.dot(BEHIND_FACE) < 0.0 else 1.0
		for side: float in [-1.0, 1.0]:
			var u := side * hu
			if side == glass_end:
				_bulwar_kiosk_glass(u, hv, g, roof, col)
			else:
				_bulwar_kiosk_panel(_w(u, -hv), _w(u, hv), _a * side, g - 0.15, roof, col)
		if old:
			var ribs := roundi((2.0 * hu - 0.36) / 0.46)
			var v := back - front * 0.07
			for j in ribs:
				var u := lerpf(-hu + 0.18, hu - 0.18, (float(j) + 0.5) / ribs)
				_beam(_bulwar_point(u, v, g), _bulwar_point(u, v, roof), 0.08, col.darkened(0.19), false)
		var lid := _rect(0.0, 0.0, hu + 0.12, hv + 0.12)
		_prism(lid, roof, roof + 0.14, col.darkened(0.24), col.darkened(0.08), M_STONE, M_STONE)
		_soffit(lid, roof, col.darkened(0.25))
		_bulwar_kiosk_hatch(hu, hv, front, g, roof, col)
		_collide(body)
		var depth := 2.55
		var deck_hu := maxf(1.18, hu - 0.10)
		var v := front * (hv + 0.48 + depth * 0.5)
		var deck := _bulwar_patio_deck(0.0, v, deck_hu, depth * 0.5)
		var terrace := _rect(0.0, v, deck_hu, depth * 0.5)
		_collide_span(terrace, _ground_under(terrace) - 1.0, deck + 0.7)
		var umbrellas := 2 if hu > 3.5 else 1
		for k in umbrellas:
			var u := 0.0 if umbrellas == 1 else deck_hu * 0.53 * (2.0 * k - 1.0)
			_barge_umbrella(u, v + front * 0.10, deck, 1.04, Color("#f2efe7"))
		if not signed.has(grp):
			signed[grp] = true
			var word: String = BULWAR_BAR_WORDS[grp]
			_bulwar_sign(word, hu, hv, roof + 0.14, Neon.colour_for(word, float(grp) / 3.0))


## Wide horizontal cladding courses share edges with the near-black panel joints.
func _bulwar_kiosk_panel(a: Vector2, b: Vector2, out: Vector2, low: float, high: float, col: Color) -> void:
	var count := maxi(1, roundi((high - low) / 0.62))
	for k in count:
		var y0 := lerpf(low, high, float(k) / count)
		var y1 := lerpf(low, high, float(k + 1) / count)
		_wall(a, b, y0, y1 - 0.065, out, col.lightened(0.012 * (k % 2)))
		_wall(a, b, y1 - 0.065, y1, out, col.darkened(0.47))


## A framed window wraps one end of the kiosk, with the same warm night glass as the pavilions.
func _bulwar_kiosk_glass(u: float, hv: float, g: float, roof: float, col: Color) -> void:
	var sill := g + 0.34
	var head := roof - 0.22
	var post := 0.18
	var out := _a * signf(u)
	_wall(_w(u, -hv), _w(u, hv), g - 0.15, sill, out, col)
	_wall(_w(u, -hv), _w(u, hv), head, roof, out, col)
	for s: float in [-1.0, 1.0]:
		_wall(_w(u, s * hv), _w(u, s * (hv - post)), sill, head, out, col)
	_mode = M_PAVILION + 0.75
	_wall(_w(u, -hv + post), _w(u, hv - post), sill, head, out, BULWAR_GLASS)
	_mode = M_STONE
	_lbox(u + signf(u) * 0.041, 0.0, 0.041, 0.045, sill, head, col.darkened(0.25))


## The hatch is cut into the serving face. Dark returns lead back to warm shelves under a propped flap.
func _bulwar_kiosk_hatch(hu: float, hv: float, front: float, g: float, roof: float, col: Color) -> void:
	var v := hv * front
	var inset := v - front * 0.38
	var width := hu * 0.68
	var sill := g + 1.04
	var head := g + 2.09
	var out := _b * front
	_bulwar_kiosk_panel(_w(-hu, v), _w(-width, v), out, g - 0.15, roof, col)
	_bulwar_kiosk_panel(_w(width, v), _w(hu, v), out, g - 0.15, roof, col)
	_wall(_w(-width, v), _w(width, v), g - 0.15, sill, out, col)
	_wall(_w(-width, v), _w(width, v), head, roof, out, col)
	for s: float in [-1.0, 1.0]:
		_wall(_w(s * width, v), _w(s * width, inset), sill, head, -_a * s, col.darkened(0.22))
	_mode = M_PAVILION + 0.75
	_wall(_w(-width, inset), _w(width, inset), sill, head, out, Color("#635348"))
	_mode = M_STONE
	_lbox(0.0, v + front * 0.04, width + 0.06, 0.33, sill - 0.08, sill, col, M_STONE, BULWAR_TIMBER.lightened(0.14))
	_lbox(0.0, inset + front * 0.07, width - 0.10, 0.10, sill + 0.44, sill + 0.52, col.darkened(0.15))
	_lbox(0.0, inset + front * 0.11, width - 0.14, 0.06, head - 0.17, head - 0.095, Color("#ffcf89"), M_LAMP)
	var lip := v + front * 0.77
	var a := _bulwar_point(-width, v, head + 0.13)
	var b := _bulwar_point(width, v, head + 0.13)
	var c := _bulwar_point(width, lip, head + 0.34)
	var d := _bulwar_point(-width, lip, head + 0.34)
	var n := (b - a).cross(d - a).normalized()
	if n.y < 0.0:
		n = -n
	var down := Vector3.DOWN * 0.075
	_quad(a, b, c, d, n, col)
	_quad(a + down, b + down, c + down, d + down, -n, col.darkened(0.18))
	for s: float in [-1.0, 1.0]:
		_beam(_bulwar_point(s * width, v, head - 0.23),
				_bulwar_point(s * width, lip - front * 0.08, head + 0.24), 0.065, BULWAR_RAIL, false)


## The deck strips: a low timber platform on the boulevard's edge, leżaki in a row facing the
## water, an umbrella at one end of every other strip.
func _build_bulwar_decks(site: Dictionary) -> void:
	var k := 0
	for q: PackedVector2Array in site["zone"]:
		_walls.clear()
		_caps.clear()
		_o = (q[0] + q[2]) * 0.5
		_a = (q[1] - q[0]).normalized()
		_b = (q[3] - q[0]).normalized()
		if _b.dot(BULWAR_RIVER) < 0.0:
			_b = -_b
			_a = -_a
		var g := _ground_under(q)
		_g = g
		var y := g + BULWAR_DECK_H
		_lbox(0.0, 0.0, BULWAR_DECK_HU, BULWAR_DECK_HV, g, y, BULWAR_TIMBER.darkened(0.25), M_STONE, BULWAR_TIMBER)
		var n := 4 if k % 3 != 1 else 3
		for c in n:
			var u := -BULWAR_DECK_HU + 1.2 + c * 1.5
			_bulwar_lezak(u, 0.05, y, BULWAR_CANVAS[(k + c) % BULWAR_CANVAS.size()])
		# The row stops a car: a drawn chair is not driven through.
		var row := 0.75 * (n - 1)
		_collide_low(_rect(-BULWAR_DECK_HU + 1.2 + row, 0.05, row + 0.4, 0.7), BULWAR_DECK_H + 0.9)
		if k % 2 == 0:
			_barge_umbrella(BULWAR_DECK_HU - 1.6, 0.0, y, 1.2, BULWAR_CANVAS[(k + 3) % BULWAR_CANVAS.size()])
		k += 1


# --- Bulwary Wiślane, stage 2: the splash pool and the fish (K7) ---------------------------------

## Krajobraz places K7 (docs/design/krajobraz-places.md, 2026-11-02; spec docs/landmarks/specs/bulwary_basen.md).
## The 2017 stage of the boulevards has a children's corner by the plaza between the third and
## fourth bar pavilions: a splash pool with jets and Vistula fish sculptures. (The pavilions
## themselves are `bulwary_pawilony`, the boulevard dressing lane.) Built here: the pool, its
## paving and three fish (sturgeon, pike, perch) leaping from stone plinths. No building
## stands there, so the site is its own paving. No photo in the cloud: the Mac look check
## settles the exact spot and colours. No new draw call (the city's one surface).
const BULWARY_POOL := Vector2(-124.0, -1365.0)
const BULWARY_AXIS := Vector2(0.665, 0.747)  # along the boulevard there
const BULWARY_POOL_HALF := Vector2(4.2, 2.6)
const BULWARY_STONE := Color("#8d8f8c")
const BULWARY_WATER := Color("#87979c")  # a film of water on grey slabs (panoramas of June 2026; toy blue until 2026-12-26)
const BULWARY_JET := Color("#e3f6fa")
const BULWARY_PAVING := Color("#cfc7b2")
const BULWARY_FISH := [Color("#a97a45"), Color("#8fa2ab"), Color("#6f9a8a")]


func _find_bulwary_pool() -> void:
	var pa := BULWARY_AXIS
	var pb := Vector2(-pa.y, pa.x)
	_add_site("bulwary_basen", [PackedVector2Array([BULWARY_POOL - pa * 6.4 - pb * 4.6, BULWARY_POOL + pa * 6.4 - pb * 4.6,
			BULWARY_POOL + pa * 6.4 + pb * 4.6, BULWARY_POOL - pa * 6.4 + pb * 4.6])])


## The splash pool: a paved apron, a low granite rim, shallow water, a row of jets, and three
## Vistula fish leaping on plinths round it (the children's corner of the 2017 stage).
func _build_bulwary_pool(_site: Dictionary) -> void:
	var axis := BULWARY_AXIS
	_o = BULWARY_POOL
	_a = axis
	_b = Vector2(-axis.y, axis.x)
	_walls.clear()
	_caps.clear()
	var ring := _rect(0.0, 0.0, 6.4, 4.6)
	_g = _ground_under(ring)
	var g := _g
	_mode = M_STONE
	_cap(ring, g + 0.04, BULWARY_PAVING)
	var hp := BULWARY_POOL_HALF
	var rim := _rect(0.0, 0.0, hp.x + 0.4, hp.y + 0.4)
	# The rim is four boxes round the water (a solid slab would cover it).
	var rl := BULWARY_STONE.lightened(0.1)
	_lbox(0.0, -hp.y - 0.2, hp.x + 0.4, 0.2, g - 0.2, g + 0.32, BULWARY_STONE, M_STONE, rl)
	_lbox(0.0, hp.y + 0.2, hp.x + 0.4, 0.2, g - 0.2, g + 0.32, BULWARY_STONE, M_STONE, rl)
	_lbox(-hp.x - 0.2, 0.0, 0.2, hp.y, g - 0.2, g + 0.32, BULWARY_STONE, M_STONE, rl)
	_lbox(hp.x + 0.2, 0.0, 0.2, hp.y, g - 0.2, g + 0.32, BULWARY_STONE, M_STONE, rl)
	_prism(_rect(0.0, 0.0, hp.x, hp.y), g - 0.2, g + 0.2, BULWARY_WATER, BULWARY_WATER, M_STONE, M_STONE)
	for k in 7:
		var u := lerpf(-hp.x + 0.9, hp.x - 0.9, float(k) / 6.0)
		for v: float in [-0.9, 0.9]:
			var j := _w(u, v)
			var jh := 0.7 + 0.5 * float((k + (1 if v > 0.0 else 0)) % 3) / 2.0
			_beam(Vector3(j.x, g + 0.2, j.y), Vector3(j.x, g + 0.2 + jh, j.y), 0.07, BULWARY_JET)
	_collide(rim)
	# The fish: a leaping sturgeon at the east end, a pike and a perch at the other corners.
	_bulwary_fish(-(hp.x + 1.9), 0.0, 3.4, 0.0, BULWARY_FISH[0], g)
	_bulwary_fish(hp.x + 1.7, 0.9, 2.2, PI, BULWARY_FISH[1], g)
	_bulwary_fish(0.4, hp.y + 1.6, 1.7, -PI * 0.5, BULWARY_FISH[2], g)


## One fish leaping from a stone plinth at a local spot: a beam chain along an arc, thick at
## the shoulder, a head, a forked tail and a dorsal fin. `len` its length, `yaw` where it heads
## (0 is local +u), the arc rising over its first half and falling.
func _bulwary_fish(u: float, v: float, flen: float, yaw: float, col: Color, g: float) -> void:
	_lbox(u, v, 0.45, 0.45, g - 0.2, g + 0.55, BULWARY_STONE, M_STONE, BULWARY_STONE.lightened(0.1))
	_collide_low(_rect(u, v, 0.45, 0.45), 1.2)
	var dir := _a * cos(yaw) + _b * sin(yaw)
	var pt := func(t: float) -> Vector3:
		var w := _w(u, v) + dir * (t - 0.5) * flen
		var rise := sin(t * PI) * flen * 0.28 + (1.0 - t) * flen * 0.05
		return Vector3(w.x, g + 1.05 + rise, w.y)
	# A stem from the plinth to the belly, so the leap rests on its stand.
	var belly: Vector3 = pt.call(0.45)
	_beam(Vector3(belly.x, g + 0.55, belly.z), belly, 0.1 * flen, BULWARY_STONE)
	var width := [0.12, 0.34, 0.42, 0.34, 0.2, 0.1]
	for k in 5:
		_beam(pt.call(float(k) / 5.0), pt.call(float(k + 1) / 5.0), width[k] * flen * 0.8, col if k % 2 == 0 else col.darkened(0.12))
	# The head, a blunt snout past the last joint, and the tail's two flukes.
	var head: Vector3 = pt.call(1.0)
	var fore: Vector3 = pt.call(0.92)
	_beam(fore, head + (head - fore) * 0.9, 0.1 * flen, col.lightened(0.1))
	var tail: Vector3 = pt.call(0.0)
	var side := Vector3(-dir.y, 0.0, dir.x)
	var back: Vector3 = (tail - (pt.call(0.1) as Vector3)).normalized()
	for sd: float in [-1.0, 1.0]:
		_beam(tail, tail + back * flen * 0.16 + side * sd * flen * 0.1 + Vector3.UP * flen * 0.06 * sd, 0.035 * flen, col.darkened(0.08))
	# The dorsal fin over the shoulder, a small raised sail.
	var sh: Vector3 = pt.call(0.4)
	_beam(sh + Vector3.UP * flen * 0.06, sh + Vector3.UP * flen * 0.2 + (tail - head).normalized() * flen * 0.05, 0.025 * flen, col.darkened(0.15))


# --- Schodki nad Wisłą: the concrete seating steps along the left bank (2026-11-19) ---------------

## Spec docs/landmarks/specs/schodki_wisla.md, plan /schodki/PLAN.md. The ground is map_builder.gd's SUNKEN
## entries `schodki_wisla` (east of the shore's turn at u -36) and `schodki_wisla_w` (west of it): their floor
## is the plane from the top edge (`a`) to the quay (`b`), `rows` treads over it. This site draws what stands
## on it, all in the city's one stone material (no draw call of its own): the seat steps, the walking stairs
## cut into them, the timber seat boards, the coping and lamps on the top edge, the granite quay.
## The corners of the band's box (a tiny square each, as `_find_sunken`: nothing mapped is replaced).
const SCHODKI_BOX := [Vector2(371.0, -936.0), Vector2(526.0, -781.0)]
const SCHODKI_CUT_RISE := 0.15
const SCHODKI_LAMP_GAP := 25.0
const SCHODKI_SEAT := Color("#b9b6ae")
const SCHODKI_RISER := Color("#a29f98")
const SCHODKI_NOSE := Color("#cdcac2")
const SCHODKI_BOARD := Color("#a37a52")
const SCHODKI_QUAY := Color("#a9a59c")
const SCHODKI_CUT := Color("#a7a49d")
const SCHODKI_CUT_RISER := Color("#8f8c86")
const SCHODKI_COPING := Color("#c4c1b9")
const SCHODKI_POST := Color("#4a4e53")


func _find_schodki_wisla() -> void:
	if map._sunk.is_empty():
		return
	var zone: Array = []
	for a: Vector2 in SCHODKI_BOX:
		zone.append(PackedVector2Array([a, a + Vector2(0.2, 0), a + Vector2(0.2, 0.2), a + Vector2(0, 0.2)]))
	_add_site("schodki_wisla", zone)


static func _schodki_area(poly: PackedVector2Array) -> float:
	var s := 0.0
	for i in poly.size():
		s += poly[i].cross(poly[(i + 1) % poly.size()])
	return absf(s) * 0.5


## `poly` less every cut, as polygons (slivers dropped).
static func _schodki_minus(poly: PackedVector2Array, cuts: Array[PackedVector2Array]) -> Array[PackedVector2Array]:
	var pieces: Array[PackedVector2Array] = [poly]
	for c: PackedVector2Array in cuts:
		var next: Array[PackedVector2Array] = []
		for pc: PackedVector2Array in pieces:
			for q: PackedVector2Array in Geometry2D.clip_polygons(pc, c):
				if q.size() >= 3 and not Geometry2D.is_polygon_clockwise(q) and _schodki_area(q) > 0.3:
					next.append(q)
		pieces = next
	return pieces


## `a` ∩ `b` as polygons (holes and slivers dropped).
static func _schodki_meet(a: PackedVector2Array, b: PackedVector2Array) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	for q: PackedVector2Array in Geometry2D.intersect_polygons(a, b):
		if q.size() >= 3 and not Geometry2D.is_polygon_clockwise(q) and _schodki_area(q) > 0.05:
			out.append(q)
	return out


## The strip of the band between `s0` and `s1` metres down from `a` (all its width).
static func _schodki_strip(f: Dictionary, s0: float, s1: float) -> PackedVector2Array:
	var a: Vector2 = f["a"]
	var d: Vector2 = f["d"]
	var side: Vector2 = f["side"]
	return PackedVector2Array([a + d * s0 + side * float(f["lo"]), a + d * s1 + side * float(f["lo"]),
			a + d * s1 + side * float(f["hi"]), a + d * s0 + side * float(f["hi"])])


func _build_schodki_wisla(_site: Dictionary) -> void:
	_no_roof = true
	_mode = M_STONE
	var cuts := schodki_cuts()
	for sk: Dictionary in map._sunk:
		if str(sk.get("site", "")) == "schodki_wisla":
			_schodki_band(sk, cuts)
	_no_roof = false


## One entry's band: the quay, the coping and lamps along the top, then each tread row between the
## walking stairs, each stair as small steps.
func _schodki_band(sk: Dictionary, cuts: Array[PackedVector2Array]) -> void:
	var ring: PackedVector2Array = sk["ring"]
	var f := _schodki_frame(ring, sk["a"], sk["b"])
	var a: Vector2 = f["a"]
	var d: Vector2 = f["d"]
	var side: Vector2 = f["side"]
	var length: float = f["reach"]
	var ha := float(sk["ha"])
	var hb := float(sk["hb"])
	var n := int(sk["rows"])
	var tread := length / n
	# The quay: the ring past the foot line, flat at the floor's end.
	for q in _schodki_meet(_schodki_strip(f, length, length + 40.0), ring):
		var c := _centre(q)
		var g := minf(_ground_under(q), map.terrain_height(c.x, c.y))
		# Down to the drawn ground under its edges too: a river floor beside it (`quay_water_*`, under the
		# Patton steps' bottom tread) reaches under its edge by a sub-cell, and its face goes down into the water.
		for p: Vector2 in q:
			g = minf(g, map.sunk_floor(p.x, p.y, true))
		_schodki_slab(q, minf(hb - 0.3, g - 0.05), hb, SCHODKI_QUAY.darkened(0.12), SCHODKI_QUAY)
	# A band whose top is another band's walkway (the Patton quay steps' lower rows) has no coping or lamps.
	if bool(sk.get("coping", true)):
		_schodki_top(ring, f, ha)
	var count := 0
	for k in n:
		var s0 := -1.5 if k == 0 else tread * k
		var s1 := tread * (k + 1)
		var top := lerpf(ha, hb, float(k) / n)
		for poly in _schodki_meet(_schodki_strip(f, s0, s1), ring):
			for piece in _schodki_minus(poly, cuts):
				_schodki_row(piece, f, top, s1)
				if k in [2, 3, 5, 6] and count % 3 == 0 and str(sk.get("site", "")) != "bulwar_syrenka":
					_schodki_boards(piece, f, top, s1, count)
				count += 1
	# The walking stairs: small steps over the same depth, a shade darker.
	var m := maxi(4, roundi((ha - hb) / SCHODKI_CUT_RISE))
	for c: PackedVector2Array in cuts:
		for cp in _schodki_meet(c, ring):
			for j in m:
				var s0 := -1.5 if j == 0 else length * j / m
				var s1 := length * (j + 1) / m
				var y0 := lerpf(ha, hb, float(j) / m)
				var y1 := lerpf(ha, hb, float(j + 1) / m)
				for tp in _schodki_meet(_schodki_strip(f, s0, s1), cp):
					_cap_piece(tp, y0, SCHODKI_CUT, LAMPLIT)
				var line := PackedVector2Array([a + d * s1 + side * float(f["lo"]), a + d * s1 + side * float(f["hi"])])
				for h: PackedVector2Array in Geometry2D.intersect_polyline_with_polygon(line, cp):
					if h.size() >= 2:
						var p := h[0]
						var q := h[h.size() - 1]
						_quad(Vector3(p.x, y1, p.y), Vector3(q.x, y1, q.y), Vector3(q.x, y0, q.y), Vector3(p.x, y0, p.y),
								Vector3(d.x, 0.0, d.y), SCHODKI_CUT_RISER)


## A tread block: walls (the riser face a shade darker) from the ground up to `top`, the tread's top
## with a lighter nosing along its front (s = `s_front` down from `a`).
func _schodki_row(piece: PackedVector2Array, f: Dictionary, top: float, s_front: float) -> void:
	var c := _centre(piece)
	var g := minf(_ground_under(piece), map.terrain_height(c.x, c.y))
	_schodki_slab(piece, minf(top - 0.5, g - 0.05), top, SCHODKI_RISER, Color(0, 0, 0, 0))
	for q in _schodki_meet(piece, _schodki_strip(f, s_front - 0.14, s_front + 2.0)):
		_cap_piece(q, top, SCHODKI_NOSE, LAMPLIT)
	for q in _schodki_meet(piece, _schodki_strip(f, s_front - 40.0, s_front - 0.14)):
		_cap_piece(q, top, SCHODKI_SEAT, LAMPLIT)


## A timber seat board, 0.45 m deep and 0.06 m thick, along 6-8 m of the tread's front.
func _schodki_boards(piece: PackedVector2Array, f: Dictionary, top: float, s_front: float, count: int) -> void:
	var a: Vector2 = f["a"]
	var d: Vector2 = f["d"]
	var side: Vector2 = f["side"]
	var lo := INF
	var hi := -INF
	for q in piece:
		lo = minf(lo, (q - a).dot(side))
		hi = maxf(hi, (q - a).dot(side))
	if hi - lo < 3.0:
		return
	var span := minf(6.0 + float(count % 3), hi - lo - 1.0)
	var mid := lerpf(lo + span * 0.5 + 0.5, hi - span * 0.5 - 0.5, fposmod(count * 0.37, 1.0))
	var s0 := s_front - 0.57
	var s1 := s_front - 0.12
	var w := PackedVector2Array([a + d * s0 + side * (mid - span * 0.5), a + d * s1 + side * (mid - span * 0.5),
			a + d * s1 + side * (mid + span * 0.5), a + d * s0 + side * (mid + span * 0.5)])
	for q in _schodki_meet(w, piece):
		_schodki_slab(q, top, top + 0.06, SCHODKI_BOARD.darkened(0.12), SCHODKI_BOARD)


## Walls round `poly` from y0 to y1, then a flat top (when `top_col` has alpha).
func _schodki_slab(poly: PackedVector2Array, y0: float, y1: float, wall: Color, top_col: Color) -> void:
	if y1 <= y0:
		return
	for i in poly.size():
		var p := poly[i]
		var q := poly[(i + 1) % poly.size()]
		if p.distance_to(q) < 0.02:
			continue
		var o := _out(poly, p, q)
		_quad(Vector3(p.x, y0, p.y), Vector3(q.x, y0, q.y), Vector3(q.x, y1, q.y), Vector3(p.x, y1, p.y),
				Vector3(o.x, 0.0, o.y).normalized(), wall)
	if top_col.a > 0.0:
		_cap_piece(poly, y1, top_col)


## The top edge: a 0.5 m coping along it and a low lamp post every ~25 m just behind it.
func _schodki_top(ring: PackedVector2Array, f: Dictionary, ha: float) -> void:
	var a: Vector2 = f["a"]
	var d: Vector2 = f["d"]
	var side: Vector2 = f["side"]
	# The two corners nearest the promenade (least way down), west to east along the band.
	var order: Array = []
	for q in ring:
		order.append(q)
	order.sort_custom(func(p: Vector2, q: Vector2) -> bool: return (p - a).dot(d) < (q - a).dot(d))
	var t0: Vector2 = order[0]
	var t1: Vector2 = order[1]
	if (t0 - a).dot(side) > (t1 - a).dot(side):
		var sw := t0
		t0 = t1
		t1 = sw
	var coping := PackedVector2Array([t0, t1, t1 - d * 0.5, t0 - d * 0.5])
	var g := minf(_ground_under(coping), ha - 0.4)
	_schodki_slab(coping, g - 0.05, ha + 0.12, SCHODKI_COPING.darkened(0.1), SCHODKI_COPING)
	var span := t0.distance_to(t1)
	var lamps := maxi(1, roundi(span / SCHODKI_LAMP_GAP))
	for i in lamps:
		var p := t0.lerp(t1, (i + 0.5) / lamps) - d * 1.0
		var y: float = map.terrain_height(p.x, p.y)
		var head := p + d * 0.7
		_mode = M_STONE
		_beam(Vector3(p.x, y - 0.1, p.y), Vector3(p.x, y + 3.5, p.y), 0.12, SCHODKI_POST)
		_beam(Vector3(p.x, y + 3.45, p.y), Vector3(head.x, y + 3.45, head.y), 0.07, SCHODKI_POST)
		_prism(_circle(head, 0.2, 4), y + 3.2, y + 3.45, Color("#ffd27a"), Color("#1e1e22"), M_LAMP, M_STONE)
# --- The boulevards, phase C (2026-11-19, docs/landmarks/specs/pawilon_tanca.md, zachodni_brzezek.md,
# --- barki_bary.md): the dance pavilion with Palomka, the bar barges, the kiosk row -----------------

const BBC_BASE := Color("#b9b5ab")
const BBC_TIMBER_DARK := Color("#5a4535")
const BBC_LEAF := Color("#4f8a46")
const BBC_BARREL := Color("#7a583a")
const BBC_CHAIR := Color("#f1efe8")

## Pawilon Tańca i Innych Sztuk Performatywnych (Wybrzeże Kościuszkowskie 22): OSM's `Pawilon
## Tańca` outline, a 57 x 20 m box. Its height is F's aerial photo (~8 m), not the bake's 14 m.
const TN_H := 10.5  # F 2026-11-20, the photos: a tall white box, people about a sixth of it (was 8 m)
const TN_BODY := Color("#f2f1ec")
const TN_UNITS := [[-8.0, -2.0, 3.0, 1.6, 1.3], [4.0, 2.5, 2.2, 1.5, 1.8], [15.0, -3.0, 1.4, 1.1, 2.4],
		[-20.0, 3.0, 1.6, 1.0, 1.1], [22.0, 2.0, 1.2, 1.2, 1.6]]
## The extra kiosks of the row before the pavilion, from the last mapped one (group 2 of
## BULWAR_BAR_BOXES) on, along the boulevard.
const TN_KIOSK_FROM := Vector2(236.0, -1033.0)
const TN_KIOSK_DIR := Vector2(0.783, 0.622)
const TN_KIOSK_STEP := 9.0
const TN_KIOSK_HU := 4.0
const TN_KIOSK_HV := 1.3
const TN_KIOSK_WORDS := ["GOFRY", "LODY", "PIWO", "ZAPIEKANKI", "KAWA"]

var _bbc_ring := PackedVector2Array()


## A two-sided triangle (sails, fronds): the normal from the winding, the back a shade darker.
func _bbc_tri(a: Vector3, b: Vector3, c: Vector3, col: Color) -> void:
	var n := (b - a).cross(c - a).normalized()
	_tri(a, b, c, n, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_tri(a, b, c, -n, col.darkened(0.1), Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


## An upright quad on a plan segment p0-p1 from y0 to y1, facing the plan direction n.
func _bbc_face(p0: Vector2, p1: Vector2, y0: float, y1: float, n: Vector2, col: Color) -> void:
	_quad(Vector3(p0.x, y0, p0.y), Vector3(p1.x, y0, p1.y), Vector3(p1.x, y1, p1.y), Vector3(p0.x, y1, p0.y),
			Vector3(n.x, 0.0, n.y), col)


## Pixel letters (the font's own pixels, runs of a row as one face) on a wall face standing at local
## v, reading from outside (`side` +1: the face looks along +v). Centred on u_c, `px` wide and
## `py` tall a pixel, the top row at y_top. In the current mode (M_LAMP: lit at night).
func _bbc_letters(word: String, u_c: float, v: float, y_top: float, px: float, py: float, side: float, col: Color) -> void:
	var rows := {}
	PixelFont.each_pixel(word, 0, func(x: int, row: int) -> void:
		if not rows.has(row):
			rows[row] = []
		(rows[row] as Array).append(x))
	var half := PixelFont.width(word) * px * 0.5
	var n := Vector2(_b.x, _b.y) * side
	for row: int in rows:
		var xs: Array = rows[row]
		xs.sort()
		var s0: int = xs[0]
		var prev: int = xs[0]
		for idx in range(1, xs.size() + 1):
			var x: int = xs[idx] if idx < xs.size() else -999
			if x == prev + 1:
				prev = x
				continue
			var y := y_top - float(row - PixelFont.BODY + 1) * py
			var ua := u_c + side * (-half + s0 * px)
			var ub := u_c + side * (-half + (prev + 1) * px)
			_bbc_face(_w(ua, v), _w(ub, v), y - py, y, n, col)
			s0 = x
			prev = x


## Solid pixel letters (Phase D): every run of a row a box `depth` deep, lit (M_LAMP) on the side faces, readable from the side `side` (+1: looking along -v from the +v side), centred on u_c at local v,
## the top row at y_top, each pixel `px` square. `on_end`: along local v at u = `v` (an end face, reading towards +v).
func _bbc_letters3d(word: String, u_c: float, v: float, y_top: float, px: float, depth: float, side: float, col: Color, on_end := false) -> void:
	var rows := {}
	PixelFont.each_pixel(word, 0, func(x: int, row: int) -> void:
		if not rows.has(row):
			rows[row] = []
		(rows[row] as Array).append(x))
	var half := PixelFont.width(word) * px * 0.5
	for row: int in rows:
		var xs: Array = rows[row]
		xs.sort()
		var s0: int = xs[0]
		var prev: int = xs[0]
		for idx in range(1, xs.size() + 1):
			var x: int = xs[idx] if idx < xs.size() else -999
			if x == prev + 1:
				prev = x
				continue
			var y := y_top - float(row - PixelFont.BODY + 1) * px
			var ua := u_c + side * (-half + s0 * px)
			var ub := u_c + side * (-half + (prev + 1) * px)
			if on_end:
				# On an end face (u fixed at `v`): the run along local v, reading towards +v from outside the -u end.
				_lbox(v, (ua + ub) * 0.5, depth * 0.5, absf(ub - ua) * 0.5, y - px, y, col, M_LAMP, col)
			else:
				_lbox((ua + ub) * 0.5, v, absf(ub - ua) * 0.5, depth * 0.5, y - px, y, col, M_LAMP, col)
			s0 = x
			prev = x


## A wall for the pavilion's line murals: [is_end, the fixed local coordinate, side]. A long face
## stands at local v (c runs along u), an end face at local u (c runs along v); `side` is where it faces.
func _bbc_wp(wall: Array, c: float, off: float) -> Vector2:
	var s: float = wall[2]
	if wall[0]:
		return _w(float(wall[1]) + s * off, c)
	return _w(c, float(wall[1]) + s * off)


func _bbc_wn(wall: Array) -> Vector3:
	var n: Vector2 = (_a if wall[0] else _b) * float(wall[2])
	return Vector3(n.x, 0.0, n.y)
## The murals' heights are drawn for an 8 m wall; `_bbc_murals` stretches them up the taller box.
var _bbc_ys := 1.0


## A polyline of paint on a wall, `w` thick, `pts` as (c, height over g). Each polyline stands at
## one of twelve depths (3 to 26 cm proud, the probe's coplanar window is 2 cm), so crossing lines of the net murals never share a plane.
func _bbc_poly(wall: Array, g: float, pts: Array, w: float, col: Color) -> void:
	_mode = M_STONE
	_bbc_lvl += 1
	var off := 0.03 + 0.021 * float(_bbc_lvl % 12)
	var n := _bbc_wn(wall)
	# One ribbon: the points joined with mitres (so the pieces share their edges and never overlap).
	var p: Array[Vector2] = []
	for q: Vector2 in pts:
		var qs := Vector2(q.x, q.y * _bbc_ys)
		if p.is_empty() or qs.distance_to(p[p.size() - 1]) >= 0.02:
			p.append(qs)
	if p.size() < 2:
		return
	var left: Array[Vector2] = []
	var right: Array[Vector2] = []
	var last := p.size() - 1
	var closed := p.size() > 3 and p[0].distance_to(p[last]) < 0.02
	for i in p.size():
		var d0 := (p[i] - p[i - 1]).normalized() if i > 0 else ((p[last] - p[last - 1]).normalized() if closed else (p[1] - p[0]).normalized())
		var d1 := (p[i + 1] - p[i]).normalized() if i < last else ((p[1] - p[0]).normalized() if closed else d0)
		var n0 := Vector2(-d0.y, d0.x)
		var n1 := Vector2(-d1.y, d1.x)
		var m := (n0 + n1)
		m = m.normalized() * (w * 0.5) / maxf(m.normalized().dot(n1), 0.45) if m.length() > 0.01 else n1 * (w * 0.5)
		left.append(p[i] + m)
		right.append(p[i] - m)
	for i in range(p.size() - 1):
		var wa := _bbc_wp(wall, left[i].x, off)
		var wb := _bbc_wp(wall, left[i + 1].x, off)
		var wc := _bbc_wp(wall, right[i + 1].x, off)
		var wd := _bbc_wp(wall, right[i].x, off)
		_quad(Vector3(wa.x, g + left[i].y, wa.y), Vector3(wb.x, g + left[i + 1].y, wb.y), Vector3(wc.x, g + right[i + 1].y, wc.y),
				Vector3(wd.x, g + right[i].y, wd.y), n, col)


## An ellipse arc (centre cc, cy; radii rc, ry; from a0 to a1; turned by rot) as points.
func _bbc_ell(cc: float, cy: float, rc: float, ry: float, a0: float, a1: float, segs: int, rot := 0.0) -> Array:
	var out: Array = []
	for i in range(segs + 1):
		var t := lerpf(a0, a1, float(i) / float(segs))
		var x := rc * cos(t)
		var y := ry * sin(t)
		out.append(Vector2(cc + x * cos(rot) - y * sin(rot), cy + x * sin(rot) + y * cos(rot)))
	return out


## A spring: a sine along a line from (c0, y0) to (c1, y1), `turns` crests, ending in a round head.
func _bbc_coil(wall: Array, g: float, c0: float, y0: float, c1: float, y1: float, amp: float, turns: float, w: float, col: Color) -> void:
	var pts: Array = []
	var n := int(turns * 4.0)
	var d := Vector2(c1 - c0, y1 - y0)
	var nrm := Vector2(-d.y, d.x).normalized()
	for i in range(n + 1):
		var t := float(i) / float(n)
		var p := Vector2(c0, y0) + d * t + nrm * amp * sin(TAU * turns * t)
		pts.append(p)
	_bbc_poly(wall, g, pts, w, col)
	_bbc_poly(wall, g, _bbc_ell(c1, y1, 0.22 + amp * 0.5, 0.22 + amp * 0.5, 0.0, TAU, 7), w * 1.3, col)


## A net cone: two sides meeting at the apex, rungs across and two diagonals.
func _bbc_cone(wall: Array, g: float, cc: float, y_apex: float, y_top: float, half: float, w: float, col: Color, col2: Color) -> void:
	_bbc_poly(wall, g, [Vector2(cc - half, y_top), Vector2(cc, y_apex)], w * 1.3, col)
	_bbc_poly(wall, g, [Vector2(cc, y_apex), Vector2(cc + half, y_top)], w * 1.3, col)
	for k in range(1, 4):
		var f := float(k) / 4.0
		var yy := lerpf(y_apex, y_top, f)
		_bbc_poly(wall, g, [Vector2(cc - half * f, yy), Vector2(cc + half * f, yy)], w, col2)
	_bbc_poly(wall, g, [Vector2(cc - half, y_top), Vector2(cc + half * 0.25, y_apex + (y_top - y_apex) * 0.25)], w, col2)
	_bbc_poly(wall, g, [Vector2(cc + half, y_top), Vector2(cc - half * 0.25, y_apex + (y_top - y_apex) * 0.25)], w, col2)


## The black flower: seven petals round a ring, `r` the petal ring's radius, lines `w` thick.
func _bbc_flower(wall: Array, g: float, cc: float, cy: float, r: float, col: Color, w := 0.24) -> void:
	for k in 7:
		var ang := TAU * float(k) / 7.0
		var pc := cc + cos(ang) * r * 0.9
		var py := cy + sin(ang) * r * 0.9
		_bbc_poly(wall, g, _bbc_ell(pc, py, r * 0.8, r * 0.4, 0.0, TAU, 7, ang), w, col)
	_bbc_poly(wall, g, _bbc_ell(cc, cy, r * 0.35, r * 0.35, 0.0, TAU, 6), w, col)


## The starfish of the long river face, `k` times the first size: spiky red arms, a teal and red core;
## arms' tips kept between y 1.4 and 7.4.
func _bbc_starfish(wall: Array, g: float, cc: float, cy: float, k := 1.0) -> void:
	var red := Color("#cf3340")
	var teal := Color("#2a9aa3")
	for i in 9:
		var ang := TAU * float(i) / 9.0 + 0.3
		var len := (2.2 + 1.5 * float(i % 3) / 2.0) * k
		var tip := Vector2(cc + cos(ang) * len * 1.5, clampf(cy + sin(ang) * len * 0.9, 1.4 + 0.12 * float(i), 7.4 - 0.12 * float(i)))
		var b1 := Vector2(cc + cos(ang - 1.7) * 0.4 * k, cy + sin(ang - 1.7) * 0.4 * k)
		var b2 := Vector2(cc + cos(ang + 1.7) * 0.4 * k, cy + sin(ang + 1.7) * 0.4 * k)
		# One ribbon per arm, base - tip - base (the arms' levels 1..9, the core's 10 and 11: none shared).
		_bbc_poly(wall, g, [b1, tip, b2], 0.22, red if i % 3 != 2 else teal)
	_bbc_poly(wall, g, _bbc_ell(cc, cy, 1.1 * k, 0.8 * k, 0.0, TAU, 12), 0.3, red)
	_bbc_poly(wall, g, _bbc_ell(cc, cy, 0.65 * k, 0.5 * k, 0.0, TAU, 10), 0.3, teal)


## The teal wire globe: an outline, two meridians and two parallels.
func _bbc_globe(wall: Array, g: float, cc: float, cy: float, rc: float, ry: float) -> void:
	var teal := Color("#2a9aa3")
	_bbc_poly(wall, g, _bbc_ell(cc, cy, rc, ry, 0.0, TAU, 24), 0.35, teal)
	_bbc_poly(wall, g, _bbc_ell(cc, cy, rc * 0.4, ry, 0.0, TAU, 16), 0.22, teal)
	_bbc_poly(wall, g, _bbc_ell(cc, cy, rc * 0.75, ry, 0.0, TAU, 16), 0.22, Color("#d63a45"))
	_bbc_poly(wall, g, _bbc_ell(cc, cy + ry * 0.45, rc * 0.9, ry * 0.15, 0.0, TAU, 14), 0.22, teal)
	_bbc_poly(wall, g, _bbc_ell(cc, cy - ry * 0.45, rc * 0.9, ry * 0.15, 0.0, TAU, 14), 0.22, teal)


## The three painted faces of the pavilion, bold calligraphic lines (F's photos; Phase D scaled them up to
## cover 60-70 % of each wall, lines 0.22-0.35 m; re-laid from the 3D Tiles face views 2026-12-10): the
## river long face has a teal leaf, the big swirl, a blue shell, a red star and the black flower; the street
## long face blue springs, a red circle, a net cone and a flower; Palomka's end a spring and a red ring; the
## south-east end the wire globe over its door. Windows are painted round.
func _bbc_murals(g: float, hu: float, hv: float) -> void:
	_bbc_ys = TN_H / 8.0
	_bbc_murals_drawn(g, hu, hv)
	_bbc_ys = 1.0


func _bbc_murals_drawn(g: float, hu: float, hv: float) -> void:
	var blue := Color("#2c4f9c")
	var red := Color("#cf3340")
	var black := Color("#1e1f22")
	var teal := Color("#2a9aa3")
	# River face, from the south-east (+u) to Palomka (-u), as the 3D Tiles face view shows it (2026-12-10):
	# a teal net leaf, a blue crescent, the big red-teal swirl a little south-east of the middle, a red
	# curl, the blue shell, a red star and the black flower near Palomka's end.
	var river: Array = [false, hv, 1.0]
	_bbc_cone(river, g, 25.5, 1.8, 7.4, 2.0, 0.26, teal, Color("#7cc4c9"))
	_bbc_poly(river, g, _bbc_ell(13.5, 3.6, 3.6, 2.4, 0.3, 2.6, 10), 0.3, blue)
	_bbc_starfish(river, g, 6.5, 4.6, 1.75)
	_bbc_lvl += 2  # the curl and the shell sit left of the swirl's arms: levels apart from the arms that reach them
	_bbc_poly(river, g, _bbc_ell(-0.5, 5.6, 1.4, 0.9, -0.4, 3.6, 9), 0.26, red)
	_bbc_poly(river, g, _bbc_ell(-5.8, 4.8, 3.9, 1.9, 0.0, TAU, 20, -0.25), 0.32, blue)
	_bbc_poly(river, g, _bbc_ell(-5.8, 4.8, 2.6, 1.1, 3.4, 6.0, 8, -0.25), 0.22, blue)
	for k in 4:
		var ang := PI * float(k) / 4.0
		var d := Vector2(cos(ang) * 1.6, sin(ang) * 1.3)
		_bbc_poly(river, g, [Vector2(-16.0, 5.6) - d, Vector2(-16.0, 5.6) + d], 0.24 if k % 2 == 0 else 0.2, red)
	_bbc_flower(river, g, -24.0, 4.6, 2.3, black)
	var street: Array = [false, -hv, -1.0]
	_bbc_coil(street, g, -27.0, 7.0, -10.0, 4.8, 0.75, 7.0, 0.3, blue)
	_bbc_coil(street, g, -25.0, 4.0, -9.0, 3.0, 0.55, 6.0, 0.26, blue)
	_bbc_poly(street, g, _bbc_ell(6.0, 4.6, 3.2, 2.8, 0.0, TAU, 22), 0.32, red)
	_bbc_poly(street, g, _bbc_ell(6.0, 4.6, 2.2, 1.9, 0.0, TAU, 18), 0.24, red)
	_bbc_cone(street, g, 17.0, 1.7, 7.4, 2.6, 0.26, blue, red)
	_bbc_flower(street, g, 25.0, 4.6, 2.0, black)
	# Palomka's end (north-west, -u): light lines over the café, a blue spring and a red ring.
	var end: Array = [true, -hu, -1.0]
	_bbc_coil(end, g, -9.0, 7.0, 3.0, 4.8, 0.7, 6.0, 0.3, blue)
	_bbc_poly(end, g, _bbc_ell(4.5, 6.4, 1.6, 1.2, 0.0, TAU, 14), 0.3, red)
	# The south-east end (+u): the teal wire globe high on the river side, a pink scribble on the
	# street side, a door and two windows below (`_bbc_end_door`).
	var end2: Array = [true, hu, 1.0]
	_bbc_globe(end2, g, 2.5, 5.4, 2.7, 2.3)
	_bbc_poly(end2, g, _bbc_ell(-3.2, 3.8, 1.5, 1.0, 0.0, TAU, 14), 0.22, Color("#d77aa6"))


## A table with two benches (cushioned) and, when `brella` is set, a parasol through it.
func _bbc_set(u: float, v: float, y: float, top: Color, seat: Color, brella := Color(0, 0, 0, 0)) -> void:
	if brella.a > 0.0:
		_barge_umbrella(u, v, y, 1.25, brella)
	else:
		_prism(_rect(u, v, 0.05, 0.05), y, y + 0.72, BBC_TIMBER_DARK, BBC_TIMBER_DARK, M_STONE, M_STONE)
	_lbox(u, v, 0.45, 0.4, y + 0.76, y + 0.82, top.darkened(0.12), M_STONE, top)
	for sd: float in [-1.0, 1.0]:
		_lbox(u, v + sd * 0.78, 0.42, 0.17, y, y + 0.44, BBC_TIMBER_DARK, M_STONE, seat)


## A potted palm: a barrel planter, a slim trunk, six drooping fronds.
func _bbc_palm(u: float, v: float, y: float, h := 2.3) -> void:
	var p := _w(u, v)
	_prism(_circle(p, 0.42, 6), y, y + 0.7, BBC_BARREL, BBC_BARREL.darkened(0.3), M_STONE, M_STONE)
	_prism(_rect(u, v, 0.07, 0.07), y + 0.7, y + h, Color("#6b5a47"), Color(0, 0, 0, 0), M_STONE)
	var top := Vector3(p.x, y + h, p.y)
	for k in 6:
		var ang := TAU * float(k) / 6.0 + 0.4
		var d := Vector3(cos(ang), 0.0, sin(ang))
		var side := Vector3(-d.z, 0.0, d.x)
		var col := BBC_LEAF if k % 2 == 0 else BBC_LEAF.lightened(0.1)
		var m := top + d * 0.75 + Vector3.UP * 0.12
		var tip := top + d * 1.45 - Vector3.UP * 0.4
		_bbc_tri(top, m + side * 0.3, tip, col)
		_bbc_tri(top, tip, m - side * 0.3, col)


## A potted plant on a rail or deck: a pot and a bush.
func _bbc_pot(u: float, v: float, y: float) -> void:
	var p := _w(u, v)
	_prism(_circle(p, 0.26, 5), y, y + 0.4, Color("#9a5a3c"), Color("#6b4a32"), M_STONE, M_STONE)
	_pyramid(_circle(p, 0.5, 5), y + 0.4, y + 1.15, BBC_LEAF)


## A round lit logo on a short pole at a local spot, facing the plan direction n: dark rim, a lit
## disc (M_LAMP), a dark inner ring and a small lit eye.
func _bbc_logo(u: float, v: float, y: float, n: Vector2, r: float, col: Color) -> void:
	var p := _w(u, v)
	_prism(_rect(u, v, 0.05, 0.05), y, y + 1.6, BARGE_POST, BARGE_POST, M_STONE, M_STONE)
	var nrm := Vector3(n.x, 0.0, n.y)
	var c := Vector3(p.x, y + 1.6 + r, p.y)
	_mode = M_STONE
	_disc(c, nrm, r + 0.12, 10, BARGE_POST)
	_disc(c - nrm * 0.05, -nrm, r + 0.12, 10, BARGE_POST)
	_mode = M_LAMP
	_disc(c + nrm * 0.04, nrm, r, 10, col)
	_mode = M_STONE
	_disc(c + nrm * 0.07, nrm, r * 0.6, 10, BARGE_POST)
	_mode = M_LAMP
	_disc(c + nrm * 0.10, nrm, r * 0.32, 8, col)
	_mode = M_STONE


## The direction among the current frame's four that looks most towards the game's camera.
func _bbc_cam_dir() -> Vector2:
	var best := -INF
	var out := _a
	for d: Vector2 in [_a, -_a, _b, -_b]:
		var k := d.dot(BEHIND_FACE)
		if k > best:
			best = k
			out = d
	return out


# --- Pawilon Tańca and Palomka --------------------------------------------------------------

func _find_pawilon_tanca() -> void:
	var q := _landmark("Pawilon Tańca")
	if q.size() < 3:
		return
	# -u is the north-west (tunnel) end, where Palomka stands (shared.gd `pawilon_frame`).
	var f := pawilon_frame(q)
	if f.is_empty():
		return
	var o: Vector2 = f[0]
	var a: Vector2 = f[1]
	var b: Vector2 = f[2]
	var hu: float = f[3]
	var hv: float = f[4]
	var zone: Array = [_largest(Geometry2D.offset_polygon(q, 0.8, Geometry2D.JOIN_MITER))]
	# Palomka's terrace: the end face at the north-west (-u) and the river face's first 12 m.
	zone.append(PackedVector2Array([o + a * (-hu - 8.2) + b * (-hv + 0.8), o + a * (-hu - 0.2) + b * (-hv + 0.8),
			o + a * (-hu - 0.2) + b * (hv + 6.2), o + a * (-hu - 8.2) + b * (hv + 6.2)]))
	zone.append(PackedVector2Array([o + a * (-hu - 0.2) + b * (hv + 0.2), o + a * (-hu + 12.2) + b * (hv + 0.2),
			o + a * (-hu + 12.2) + b * (hv + 6.2), o + a * (-hu - 0.2) + b * (hv + 6.2)]))
	_add_site("pawilon_tanca", zone)
	if not sites.is_empty() and sites[-1]["key"] == "pawilon_tanca":
		sites[-1]["frame"] = f


func _build_pawilon_tanca(site: Dictionary) -> void:
	var f: Array = site["frame"]
	var g := _bulwar_set(f)
	var hu: float = f[3]
	var hv: float = f[4]
	var top := g + TN_H
	var body := _rect(0.0, 0.0, hu, hv)
	# The pure white box on a pale plinth band, a grey flat roof behind a low white parapet.
	_prism(body, g - 0.4, top, TN_BODY, PAL_ROOF_PALE, M_STONE, M_STONE)
	_collide(body)
	_barge_rail(-hu - 0.08, hu + 0.08, -hv - 0.08, hv + 0.08, g + 0.9, 0.25, 0.08, BBC_BASE)
	_barge_rail(-hu, hu, -hv, hv, top, 0.5, 0.3, TN_BODY)
	# The roof's small units (plant, lift head, stair head) and two skylights.
	for r: Array in TN_UNITS:
		_lbox(r[0], r[1], r[2], r[3], top, top + float(r[4]), PAL_ROOF_GREY if int(r[0]) % 2 == 0 else PAL_ALUMINIUM)
	for sk: float in [-14.0, 9.0]:
		_prism(_rect(sk, -1.5, 2.2, 1.0), top, top + 0.7, PAL_GLASS_STEEL, PAL_GLASS_STEEL, M_PAVILION, M_PAVILION)
	# The murals, thin lines on the three faces F's photos show.
	_bbc_murals(g, hu, hv)
	# River face: three small dark square windows, one near the south-east end and two towards
	# Palomka (3D Tiles face view 2026-12-10, looking south-west; +u is south-east here).
	_mode = M_STONE
	for wu: float in [22.5, -16.5, -21.2]:
		_bbc_dark_quad(wu - 0.45, wu + 0.45, g + 2.0, g + 2.9, hv + 0.03, 1.0, PAL_IRON)
	# Street face: the dark door and two small windows.
	for wu: float in [-6.0, 6.0]:
		_bbc_dark_quad(wu - 0.45, wu + 0.45, g + 1.6, g + 2.5, -hv - 0.03, -1.0, PAL_IRON)
	_lbox(0.0, -hv - 0.1, 1.1, 0.06, g, g + 2.8, PAL_DARK_DOOR)
	# The south-east end (+u): a plain white wall with a glazed door and a small window each side, under
	# the wire globe (3D Tiles face view looking north-west, 2026-12-10).
	_bbc_end_door(hu, g)
	# End face (Palomka's, north-west): the cafe's two big windows, warm lit at night, with a door between.
	for wv: Vector2 in [Vector2(-7.0, -1.4), Vector2(1.4, 7.0)]:
		_mode = M_PAVILION
		var e0 := _w(-hu - 0.04, wv.x)
		var e1 := _w(-hu - 0.04, wv.y)
		_quad(Vector3(e0.x, g + 0.5, e0.y), Vector3(e1.x, g + 0.5, e1.y), Vector3(e1.x, g + 3.0, e1.y), Vector3(e0.x, g + 3.0, e0.y),
				Vector3(-_a.x, 0.0, -_a.y), PAL_GLASS_NAVY)
		_mode = M_STONE
		var nm := roundi((wv.y - wv.x) / 1.8)
		for k in range(0, nm + 1):
			_lbox(-hu - 0.07, wv.x + (wv.y - wv.x) * float(k) / float(nm), 0.04, 0.06, g + 0.5, g + 3.0, PAL_IRON)
	_lbox(-hu - 0.06, 0.0, 0.04, 0.9, g, g + 2.6, PAL_DARK_DOOR)
	_lbox(-hu - 0.5, 0.0, 0.5, 1.5, g + 3.1, g + 3.3, TN_BODY)
	# MUZEUM (Phase D, F's photo f_3: the letters stand over the SHORT end face above Palomka's terrace, the
	# bridge beyond: the north-west end, looking south-east): 2.6 m solid letters, 0.25 m deep, centred on that end face (-u), on a steel frame
	# standing 0.9 m over the roof, reading from outside the end, lit cool white at night (M_LAMP).
	var py := 2.6 / 7.0
	var half := PixelFont.width("MUZEUM") * py * 0.5
	var fy := top + 0.9
	var ue := -hu + 2.5
	_mode = M_STONE
	# The frame: a rail under the letters and a lower rail 0.45 m below it, posts to the roof every ~3 m,
	# an X brace in each bay (dark steel).
	_lbox(ue, 0.0, 0.06, half + 0.3, fy - 0.12, fy - 0.02, PAL_IRON)
	_lbox(ue, 0.0, 0.05, half + 0.3, top + 0.35, top + 0.43, PAL_IRON)
	var bays := ceili((2.0 * half + 0.6) / 3.0)
	var pv0 := -half - 0.3
	var span := (2.0 * half + 0.6) / float(bays)
	for k in range(bays + 1):
		_lbox(ue, pv0 + span * float(k), 0.05, 0.05, top, fy - 0.02, PAL_IRON)
	for k in bays:
		var q0 := _w(ue, pv0 + span * float(k))
		var q1 := _w(ue, pv0 + span * float(k + 1))
		_beam(Vector3(q0.x, top + 0.43, q0.y), Vector3(q1.x, fy - 0.12, q1.y), 0.03, BARGE_POST, false)
		_beam(Vector3(q1.x, top + 0.43, q1.y), Vector3(q0.x, fy - 0.12, q0.y), 0.03, BARGE_POST, false)
	# side -1: the frame is mirrored (pawilon_frame), so the run is laid the other way to read right.
	_bbc_letters3d("MUZEUM", 0.0, ue, fy + 8.0 * py, py, 0.25, -1.0, Color(0.9, 0.96, 1.0), true)
	_mode = M_STONE
	_bbc_palomka(g, hu, hv)


## The south-east end's ground floor (local u = hu, facing +u): a glazed door in a dark frame and a small
## dark window 2.6 m each side of it.
func _bbc_end_door(hu: float, g: float) -> void:
	var n := Vector3(_a.x, 0.0, _a.y)
	_mode = M_STONE
	# Depths: the plinth band's face is 8 cm proud, so the frame stands to 11 cm, the glass at 14 cm and
	# its bar 17-21 cm, each at least 3 cm from the next (check_mesh_quality's coplanar window is 2 cm).
	_lbox(hu + 0.055, 0.0, 0.055, 0.75, g, g + 2.6, PAL_IRON)
	for wv: float in [-2.6, 2.6]:
		var p0 := _w(hu + 0.04, wv - 0.55)
		var p1 := _w(hu + 0.04, wv + 0.55)
		_quad(Vector3(p0.x, g + 1.5, p0.y), Vector3(p1.x, g + 1.5, p1.y), Vector3(p1.x, g + 2.6, p1.y), Vector3(p0.x, g + 2.6, p0.y), n, PAL_IRON)
	_mode = M_PAVILION
	var d0 := _w(hu + 0.14, -0.6)
	var d1 := _w(hu + 0.14, 0.6)
	_quad(Vector3(d0.x, g + 0.1, d0.y), Vector3(d1.x, g + 0.1, d1.y), Vector3(d1.x, g + 2.45, d1.y), Vector3(d0.x, g + 2.45, d0.y), n, PAL_GLASS_NAVY)
	_mode = M_STONE
	_lbox(hu + 0.19, 0.0, 0.02, 0.03, g + 0.1, g + 2.45, PAL_IRON)


## Two short drop wires from a wire at height `yw` to a bar hung 0.27 m below, at two local spots.
func _bbc_drops(u0: float, v0: float, u1: float, v1: float, yw: float) -> void:
	for pt: Vector2 in [Vector2(u0, v0), Vector2(u1, v1)]:
		var w := _w(pt.x, pt.y)
		_beam(Vector3(w.x, yw - 0.27, w.y), Vector3(w.x, yw, w.y), 0.02, BARGE_POST, false)


## A small dark pane on a long face at local v (facing `side`), from u0 to u1.
func _bbc_dark_quad(u0: float, u1: float, y0: float, y1: float, v: float, side: float, col: Color) -> void:
	var p0 := _w(u0, v)
	var p1 := _w(u1, v)
	_quad(Vector3(p0.x, y0, p0.y), Vector3(p1.x, y0, p1.y), Vector3(p1.x, y1, p1.y), Vector3(p0.x, y1, p0.y),
			Vector3(_b.x, 0.0, _b.y) * side, col)


## A white metal chair: a seat block and a thin back on the side away from the table.
func _bbc_chair(u: float, v: float, y: float, away: float) -> void:
	_lbox(u, v, 0.19, 0.19, y, y + 0.46, BBC_CHAIR)
	_lbox(u, v + away * 0.17, 0.19, 0.025, y + 0.46, y + 0.86, BBC_CHAIR)


## A small white table with two chairs.
func _bbc_cafe_set(u: float, v: float, y: float) -> void:
	_prism(_rect(u, v, 0.04, 0.04), y, y + 0.72, BBC_CHAIR, BBC_CHAIR, M_STONE, M_STONE)
	_lbox(u, v, 0.4, 0.4, y + 0.72, y + 0.77, BBC_CHAIR)
	_bbc_chair(u, v - 0.75, y, -1.0)
	_bbc_chair(u, v + 0.75, y, 1.0)


## Palomka: the raised light-timber terrace at the pavilion's end face (and 12 m along the river
## face), white metal chairs and small tables, LED light bars hung on wires between tall dark
## poles, two or three low sails, a small wooden bar counter at one corner.
func _bbc_palomka(g: float, hu: float, hv: float) -> void:
	var corners := PackedVector2Array([_w(-hu - 8.0, -hv + 1.0), _w(-hu - 0.4, -hv + 1.0), _w(-hu - 0.4, hv + 6.0),
			_w(-hu - 8.0, hv + 6.0), _w(-hu + 12.0, hv + 0.4), _w(-hu + 12.0, hv + 6.0)])
	var tg := g
	for c in corners:
		tg = maxf(tg, map.terrain_height(c.x, c.y))
	var y := tg + 0.3
	var deck := Color("#cfae80")
	# Deck A at the end face, deck B along the river face: the same height, side by side.
	_lbox(-hu - 4.2, 3.5, 3.8, hv + 2.5, tg - 0.4, y, BBC_TIMBER_DARK, M_STONE, deck)
	_lbox(-hu + 5.8, hv + 3.2, 6.2, 2.8, tg - 0.4, y, BBC_TIMBER_DARK, M_STONE, deck)
	# Café sets: three columns by three rows on the end deck (the door's row left clear), five on the river deck.
	for cu: float in [-hu - 2.2, -hu - 4.7, -hu - 7.0]:
		for cv: float in [-5.0, 0.0, 5.0]:
			if cv == 0.0 and cu > -hu - 3.0:
				continue
			_bbc_cafe_set(cu, cv, y)
	for k in 5:
		_bbc_cafe_set(-hu + 1.5 + 2.3 * float(k), hv + 3.0, y)
	# Tall dark poles with LED bars hung on wires between them (M_LAMP bars, cool white).
	var pole_h := 3.6
	var pu: Array = [-hu - 7.7, -hu - 3.4]
	var pv: Array = [-7.0, -2.5, 2.5, 7.0]
	var tops := {}
	for iu in 2:
		for iv in 4:
			tops[Vector2i(iu, iv)] = _barge_post(pu[iu], pv[iv], y, pole_h)
	var led := Color(0.85, 0.95, 1.0)
	for iu in 2:
		for iv in 4:
			var p0: Vector3 = tops[Vector2i(iu, iv)]
			if iv < 3:
				var p1: Vector3 = tops[Vector2i(iu, iv + 1)]
				_beam(p0, p1, 0.02, BARGE_POST, false)
				_lbox(pu[iu], (pv[iv] + pv[iv + 1]) * 0.5, 0.04, 1.2, y + pole_h - 0.35, y + pole_h - 0.27, led, M_LAMP)
				_bbc_drops(pu[iu], (pv[iv] + pv[iv + 1]) * 0.5 - 1.1, pu[iu], (pv[iv] + pv[iv + 1]) * 0.5 + 1.1, y + pole_h)
			if iu == 0:
				var p2: Vector3 = tops[Vector2i(1, iv)]
				_beam(p0, p2, 0.02, BARGE_POST, false)
				_lbox((pu[0] + pu[1]) * 0.5, pv[iv], 1.2, 0.04, y + pole_h - 0.35, y + pole_h - 0.27, led, M_LAMP)
				_bbc_drops((pu[0] + pu[1]) * 0.5 - 1.1, pv[iv], (pu[0] + pu[1]) * 0.5 + 1.1, pv[iv], y + pole_h)
	# Cream sails over the end deck (F's photos, 2026-12-10): tilted triangles from an anchor high on the
	# end wall to the inner poles, and a twisted one between each pair of poles, above the LED bars.
	var sail := Color("#e8dcb2")
	for iv in 3:
		var vm := (float(pv[iv]) + float(pv[iv + 1])) * 0.5
		var wa := _w(-hu - 0.3, vm)
		var anchor := Vector3(wa.x, y + 5.2, wa.y)
		var i0: Vector3 = tops[Vector2i(1, iv)] - Vector3.UP * 0.1
		var i1: Vector3 = tops[Vector2i(1, iv + 1)] - Vector3.UP * 0.1
		_bbc_tri(anchor, i0, i1, sail)
		var o0: Vector3 = tops[Vector2i(0, iv)] - Vector3.UP * 0.1
		var o1: Vector3 = tops[Vector2i(0, iv + 1)] + Vector3.UP * 0.5
		_bbc_tri(i0 + Vector3.UP * 0.5, o1, o0, sail.darkened(0.04))
	# Low sails on the river deck's masts, the same cream.
	var pts := {"a": Vector3(-hu + 2.0, hv + 1.0, 3.0), "b": Vector3(-hu + 6.2, hv + 1.0, 2.4), "c": Vector3(-hu + 10.4, hv + 1.0, 3.0),
			"d": Vector3(-hu + 4.0, hv + 5.2, 2.6), "e": Vector3(-hu + 8.4, hv + 5.2, 2.6)}
	var world := {}
	for k: String in pts:
		var m: Vector3 = pts[k]
		var w := _w(m.x, m.y)
		world[k] = Vector3(w.x, y + m.z, w.y)
		_prism(_rect(m.x, m.y, 0.05, 0.05), y, y + m.z, BARGE_POST, BARGE_POST, M_STONE, M_STONE)
	for s: String in ["abd", "bce", "bde"]:
		_bbc_tri(world[s[0]], world[s[1]], world[s[2]], sail)
	# The bar against the end wall: a golden slatted screen (slats 12 to 20 cm out, clear of the plinth
	# band's 8 cm), a dark counter with a warm lit strip, and a planted bed along the wall's other half.
	var gold := Color("#c9a14a")
	for k in 12:
		_lbox(-hu - 0.16, 1.9 + 0.26 * float(k), 0.04, 0.05, y, y + 2.3, gold)
	_lbox(-hu - 0.16, 3.3, 0.04, 1.5, y + 2.3, y + 2.42, gold.darkened(0.2))
	_lbox(-hu - 1.05, 3.3, 0.3, 1.4, y, y + 1.05, Color("#3b2f26"), M_STONE, Color("#a37a52"))
	_lbox(-hu - 1.37, 3.3, 0.02, 1.3, y + 0.8, y + 0.92, Color(1.0, 0.82, 0.45), M_LAMP)
	_lbox(-hu - 0.55, -7.2, 0.4, 1.9, y, y + 0.35, Color("#6b5a48"), M_STONE, Color("#4d5a2e"))
	for c: Vector3 in [Vector3(-8.6, 0.55, 1.0), Vector3(-7.4, 0.42, 0.8), Vector3(-6.1, 0.5, 1.1), Vector3(-5.7, 0.36, 0.7)]:
		var ring := PackedVector2Array()
		var top := PackedVector2Array()
		for j in 5:
			var ang := TAU * float(j) / 5.0
			ring.append(_w(-hu - 0.55 + cos(ang) * c.y, c.x + sin(ang) * c.y))
			top.append(_w(-hu - 0.55 + cos(ang) * c.y * 0.45, c.x + sin(ang) * c.y * 0.45))
		_frustum(ring, y + 0.35, top, y + 0.35 + c.z, Color("#5f7a34"), Color("#7a9440"))
	_lbox(-hu - 0.9, -3.6, 0.45, 0.06, y, y + 1.0, Color("#26282a"), M_STONE, Color("#26282a"))
	# Leżaki scattered on the lawn past the end deck, off the paths (F, 2026-12-10), feet to the river, each
	# on its own ground sample. palomka_plan seats a guest on most of them.
	for c: Vector2 in palomka_lezaki({"paths": _mapped("paths")}, [_o, _a, _b], hu):
		var gp := _w(c.x, c.y)
		_bulwar_lezak(c.x, c.y, map.terrain_height(gp.x, gp.y), BULWAR_CANVAS[absi(int(c.x * 3.0 + c.y)) % BULWAR_CANVAS.size()], 1.0)
	# PALOMKA on a short post at the terrace's south-east edge, facing the camera.
	var post := _barge_post(-hu - 7.9, hv + 2.0, y, 3.0)
	var nrm := Vector3(-_a.x, 0.0, -_a.y)
	signs.append(["PALOMKA", post + Vector3(0.0, 0.05, 0.0), nrm, 0.4, Color(1.0, 0.92, 0.7)])


# --- The bar barges (Nowa Falka, Zanurzenie, Wirek, Kalmar, BarKas) -----------------------------

## The river's outline: the largest water area of the map.
func _bbc_river() -> PackedVector2Array:
	if _bbc_ring.size() == 0:
		_bbc_ring = bbc_river_of(data)
	return _bbc_ring


## The bank's edge near `at`: [the point on the bank's chord level with `at`, the bank's direction
## (smoothed over 20 m each way), the direction into the water], or [] when the map has no river.
func _bbc_shore(at: Vector2) -> Array:
	return bbc_shore_in(_bbc_river(), at)


func _find_bbc_barges() -> void:
	for key: String in BBC_BARGES:
		if key in BBC_GONE:
			continue
		var sty: Dictionary = BBC_BARGES[key]
		var shore := _bbc_shore(sty["at"])
		if shore.is_empty():
			continue
		var t: Vector2 = shore[1]
		var nrm: Vector2 = shore[2]
		var hu: float = float(sty["len"]) * 0.5
		var hv: float = float(sty["wid"]) * 0.5
		var a := t if t.dot(Vector2(0.665, 0.747)) >= 0.0 else -t
		var b := Vector2(-a.y, a.x)
		var c: Vector2 = (shore[0] as Vector2) + nrm * (hv + 1.5)
		var q := PackedVector2Array([c - a * hu - b * hv, c + a * hu - b * hv, c + a * hu + b * hv, c - a * hu + b * hv])
		_add_site(key, [_largest(Geometry2D.offset_polygon(q, 1.0, Geometry2D.JOIN_MITER))])
		if not sites.is_empty() and sites[-1]["key"] == key:
			sites[-1]["frame"] = [c, a, b, hu, hv]


## One bar barge: hull, deck (timber or sand), a hall (long dark, a hut or a bar), the bulwark with
## a gangway to the bank, tables under parasols or leżaki or pallet sofas on the open side, bulbs,
## potted plants, a round lit logo and the name in neon on the hall's roof edge.
func _build_bbc_barge(site: Dictionary) -> void:
	var f: Array = site["frame"]
	var key: String = site["key"]
	var sty: Dictionary = BBC_BARGES[key]
	var g := _barge_set(f)
	var hu: float = f[3]
	var hv: float = f[4]
	var none := Color(0, 0, 0, 0)
	var deck := g + BARGE_FREEBOARD
	var r := minf(1.6, hv * 0.4)
	_mode = M_STONE
	var hull := _barge_hull(hu, hv, r)
	_prism(hull, g - BARGE_DRAFT, g + BARGE_BAND, sty["band"], none, M_STONE)
	_prism(hull, g + BARGE_BAND, deck, sty["hull"], sty["deck"], M_STONE, M_STONE)
	_collide(hull)
	var s := _barge_shore_side(hu, hv)
	var y := deck
	if sty.get("sand", false):
		var sand: Color = sty["deck"]
		_prism(_rect(0.0, 0.0, hu - r - 0.3, hv - 0.5), deck, deck + 0.12, sand, sand.lightened(0.04), M_STONE, M_STONE)
		y = deck + 0.12
	# The hall, on the river's side of the deck.
	var hs: Vector2 = sty["hall"]
	var h0 := maxf(-hu + 2.0 * hu * hs.x, -hu + r + 0.2)
	var h1 := minf(-hu + 2.0 * hu * hs.y, hu - r - 0.2)
	var hall_h: float = sty["hall_h"]
	var hh := hv * 0.38
	var vc := -s * (hv - 0.5 - hh)
	var uc := (h0 + h1) * 0.5
	var hhu := (h1 - h0) * 0.5
	var hall_top := y + hall_h
	_prism(_rect(uc, vc, hhu, hh), y, hall_top, sty["wall"], sty["roof"], M_STONE, M_STONE)
	_prism(_rect(uc, vc, hhu + 0.4, hh + 0.4), hall_top, hall_top + 0.25, (sty["roof"] as Color).lightened(0.06), sty["roof"], M_STONE, M_STONE)
	var roof_y := hall_top + 0.25
	for sd: float in [-1.0, 1.0]:
		var vv := vc + sd * (hh + 0.03)
		var q0 := _w(h0 + 0.8, vv)
		var q1 := _w(h1 - 0.8, vv)
		var nrm := Vector3(_b.x, 0.0, _b.y) * sd
		_mode = M_PAVILION
		_quad(Vector3(q0.x, y + 0.5, q0.y), Vector3(q1.x, y + 0.5, q1.y), Vector3(q1.x, hall_top - 0.5, q1.y), Vector3(q0.x, hall_top - 0.5, q0.y),
				nrm, sty["glass"])
		_mode = M_STONE
		var nm := maxi(2, roundi((h1 - h0 - 1.6) / 2.5))
		for k in range(0, nm + 1):
			var mu := h0 + 0.8 + (h1 - h0 - 1.6) * float(k) / float(nm)
			_bbc_face(_w(mu - 0.05, vv + sd * 0.04), _w(mu + 0.05, vv + sd * 0.04), y + 0.5, hall_top - 0.5, Vector2(_b.x, _b.y) * sd, BARGE_POST)
	# The bar's counter against the hall's open-deck face: dark timber under a light top.
	_barge_bar(uc, -s * (hv - 0.5 - 2.0 * hh) + s * 0.45, minf(hhu - 0.6, 3.5), 0.3, y, sty["top"])
	# The open deck: the gangway at the middle of the longer free span, the bulwark round the hull.
	var left := Vector2(-hu + r + 0.8, h0 - 0.6)
	var right := Vector2(h1 + 0.6, hu - r - 0.8)
	var longer := left if left.y - left.x >= right.y - right.x else right
	var gu := (longer.x + longer.y) * 0.5 if longer.y - longer.x >= 2.5 else hu * 0.3
	var gw := BARGE_GANG_W * 0.5 + 0.1
	var hull_col: Color = sty["hull"]
	var rail: Color = hull_col.lightened(0.06) if hull_col.v < 0.5 else sty["band"]
	_barge_rail(-hu + r, hu - r, -hv + 0.05, hv - 0.05, deck, BARGE_RAIL * 0.9, 0.1, rail, s, gu - gw, gu + gw)
	_barge_gangway(gu, s, hv, deck)
	var w_max := hv - 0.5
	var w_min := -(hv - 0.5 - 2.0 * hh - 0.6)
	var w1 := w_max - 1.7
	var rows: Array = [w1]
	if w1 - 3.1 - 0.95 >= w_min:
		rows.append(w1 - 3.1)
	var canopy: bool = sty.get("canopy", false)
	var lez: bool = sty.get("lez", false)
	var pallets: bool = sty.get("pallets", false)
	var umb: Color = sty["brella"]
	var u := -hu + r + 1.6
	var k := 0
	var ustop := hu - r - 1.6
	if sty.get("stages", false):
		u += 3.5
		ustop -= 3.5
	while u <= ustop:
		for wr: float in rows:
			if absf(u - gu) < 1.7 and wr == rows[0]:
				continue
			var v := s * wr
			if lez and (k + rows.find(wr)) % 2 == 1:
				var cv := Color("#2f6fb0") if k % 3 == 0 else (Color("#ece6d4") if k % 3 == 1 else Color("#d9483b"))
				_bulwar_lezak(u - 0.45, v, y, cv, -s)
				_bulwar_lezak(u + 0.45, v, y, cv.lightened(0.1), -s)
			elif pallets and (k + rows.find(wr)) % 2 == 1:
				_lbox(u, v, 1.0, 0.45, y, y + 0.32, sty["top"], M_STONE, (sty["top"] as Color).lightened(0.1))
				_lbox(u, v - s * 0.4, 1.0, 0.08, y + 0.32, y + 0.95, sty["top"], M_STONE, (sty["top"] as Color).lightened(0.1))
				_lbox(u, v + s * 0.06, 0.9, 0.32, y + 0.32, y + 0.52, sty["seat"], M_STONE, (sty["seat"] as Color).lightened(0.1))
			else:
				var br := none if canopy else (umb if (k + rows.find(wr)) % 3 != 2 or key != "barka_kalmar" else Color("#f4f2ea"))
				_bbc_set(u, v, y, sty["top"], sty["seat"] if not (key == "barka_nowa_falka") else Color("#6a7f8c"), br)
		u += 3.6
		k += 1
	# A canopy over the open deck (Zanurzenie): slim posts, a pale fabric roof, bulbs under it.
	if canopy:
		var cu0 := longer.x if longer == left else h1 + 0.4
		var cu1 := h0 - 0.4 if longer == left else longer.y
		var cu0b := minf(cu0, cu1)
		var cu1b := maxf(cu0, cu1)
		var wc0 := maxf(w_min, 0.4)
		var cw := (w_max + wc0) * 0.5
		var chw := (w_max - wc0) * 0.5 + 0.2
		var ch := 2.8
		_prism(_rect((cu0b + cu1b) * 0.5, s * cw, (cu1b - cu0b) * 0.5 + 0.3, chw), y + ch, y + ch + 0.2, umb, umb.darkened(0.1), M_STONE, M_STONE)
		var ps: Array[Vector3] = []
		for pu: float in [cu0b + 0.3, cu1b - 0.3]:
			for pw: float in [wc0 + 0.2, w_max - 0.2]:
				ps.append(_barge_post(pu, s * pw, y, ch))
		_barge_festoon(ps[0], ps[1], 0.3, 4)
		_barge_festoon(ps[2], ps[3], 0.3, 4)
		_barge_festoon(ps[0], ps[2], 0.4, 5)
		_barge_festoon(ps[1], ps[3], 0.4, 5)
	elif not sty.get("stages", false) and not sty.get("lamps", false):
		# Bulbs on posts along the bank's side, a string between each pair.
		var posts: Array[Vector3] = []
		var pu := -hu + r + 1.0
		var step := maxf(8.0, (2.0 * hu - 2.0 * r - 2.0) / 7.0)
		while pu <= hu - r - 0.9:
			posts.append(_barge_post(pu, s * (w_max - 0.2), deck, BARGE_RAIL + 1.6))
			pu += step
		for i in range(1, posts.size()):
			_barge_festoon(posts[i - 1], posts[i], 0.35, 4)
	if sty.get("lamps", false):
		# Industrial lamps (Wirek): black posts with a cone shade, lit warm.
		var lu := -hu + r + 2.0
		while lu < hu - r - 1.0:
			var lp := _w(lu, s * (w_max - 0.2))
			_prism(_rect(lu, s * (w_max - 0.2), 0.04, 0.04), deck, deck + 2.7, BARGE_POST, BARGE_POST, M_STONE, M_STONE)
			_mode = M_LAMP
			_frustum(_circle(lp, 0.34, 6), deck + 2.55, _circle(lp, 0.08, 6), deck + 2.95, BARGE_BULB)
			_mode = M_STONE
			lu += 5.5
	if sty.get("stages", false):
		# Two stages at the ends: a low dark platform, a backdrop wall with a lit LED panel.
		for eu: float in [-1.0, 1.0]:
			var su := eu * (hu - r - 2.4)
			_lbox(su, 0.0, 2.0, hv - 1.3, y, y + 0.5, Color("#2a2d31"), M_STONE, Color("#3a3d42"))
			var bu := eu * (hu - r - 0.6)
			_lbox(bu, 0.0, 0.12, hv - 1.5, y + 0.5, y + 3.3, Color("#26282b"))
			var p0 := _w(bu - eu * 0.16, -hv + 1.8)
			var p1 := _w(bu - eu * 0.16, hv - 1.8)
			_mode = M_LAMP
			_quad(Vector3(p0.x, y + 1.0, p0.y), Vector3(p1.x, y + 1.0, p1.y), Vector3(p1.x, y + 3.0, p1.y), Vector3(p0.x, y + 3.0, p0.y),
					Vector3(_a.x, 0.0, _a.y) * -eu, sty["logo"])
			_mode = M_STONE
	# Plants along the bank's rail.
	var np: int = sty.get("plants", 0)
	for i in np:
		var pu2 := lerpf(-hu + r + 1.4, hu - r - 1.4, (float(i) + 0.5) / float(np))
		if absf(pu2 - gu) < 1.6:
			pu2 += 2.0
		if sty.get("sand", false):
			_bbc_palm(pu2, s * (w_max - 0.5), y)
		else:
			_bbc_pot(pu2, s * (w_max - 0.4), deck)
	# The round lit logo on the roof's corner nearest the camera; the name in neon on the roof edge.
	var cd := _bbc_cam_dir()
	var end_face := absf(cd.dot(_a)) > absf(cd.dot(_b))
	var lu_pos := (h1 - 0.7 if cd.dot(_a) > 0.0 else h0 + 0.7) if end_face else uc
	var lv_pos := vc if end_face else vc + signf(cd.dot(_b)) * (hh - 0.3)
	_bbc_logo(lu_pos, lv_pos, roof_y, cd, minf(0.9, hv * 0.12 + 0.3), sty["logo"])
	var word: String = sty["word"]
	var at := _w(h1 + 0.45 if cd.dot(_a) > 0.0 else h0 - 0.45, vc) if end_face else _w(uc, vc + signf(cd.dot(_b)) * (hh + 0.45))
	var room := 2.0 * hh if end_face else 2.0 * hhu
	var kk := clampf((room - 1.0) / Neon.length_of(word), 0.25, 0.5)
	signs.append([word, Vector3(at.x, hall_top + 0.27, at.y), Vector3(cd.x, 0.0, cd.y), kk, sty["tube"]])
const ZBZ_CONCRETE := Color("#a9a79f")
const ZBZ_LETTER := Color("#f6f5ef")
const ZBZ_DECK_D := 8.4


func _find_zachodni_brzezek() -> void:
	var q := _landmark(ZBZ_NAME)
	if q.size() < 3:
		return
	var i := _edge_facing(q, ZBZ_RIVER, 15.0)
	if i < 0:
		return
	var p0 := q[i]
	var p1 := q[(i + 1) % q.size()]
	var b := _out(q, p0, p1)
	var a := Vector2(b.y, -b.x)
	var mid := (p0 + p1) * 0.5
	var hu := p0.distance_to(p1) * 0.5 - 0.3
	var zone := PackedVector2Array([mid - a * (hu + 1.5) + b * 0.1, mid + a * (hu + 1.5) + b * 0.1,
			mid + a * (hu + 1.5) + b * (ZBZ_DEPTH + ZBZ_DECK_D + 0.3), mid - a * (hu + 1.5) + b * (ZBZ_DEPTH + ZBZ_DECK_D + 0.3)])
	_add_site("zachodni_brzezek", [zone])
	if not sites.is_empty() and sites[-1]["key"] == "zachodni_brzezek":
		sites[-1]["frame"] = [mid, a, b, hu, 0.0]


func _build_zachodni_brzezek(site: Dictionary) -> void:
	var f: Array = site["frame"]
	_o = f[0]
	_a = f[1]
	_b = f[2]
	var hu: float = f[3]
	var g := _ground_under(_rect(0.0, ZBZ_DEPTH * 0.5, hu, ZBZ_DEPTH * 0.5 + 3.0))
	_g = g
	_mode = M_STONE
	var top := g + ZBZ_H
	var v0 := 0.2
	var cv := (v0 + ZBZ_DEPTH) * 0.5
	var chv := (ZBZ_DEPTH - v0) * 0.5
	# The ground floor: a grey concrete box, its roof a timber terrace.
	_prism(_rect(0.0, cv, hu, chv), g - 0.4, top, ZBZ_CONCRETE, PAL_TIMBER.darkened(0.1), M_STONE, M_STONE)
	_collide(_rect(0.0, cv, hu, chv))
	# Glass doors between concrete piers (five bays), lit warm at night; a dark sill and a pale
	# fascia band over them for the letters.
	var bays := 5
	var vf := ZBZ_DEPTH + 0.04
	var nr := Vector3(_b.x, 0.0, _b.y)
	for k in bays:
		var u0 := -hu + (2.0 * hu) * float(k) / float(bays) + 0.7
		var u1 := -hu + (2.0 * hu) * float(k + 1) / float(bays) - 0.7
		var w0 := _w(u0, vf)
		var w1 := _w(u1, vf)
		_mode = M_PAVILION
		_quad(Vector3(w0.x, g + 0.3, w0.y), Vector3(w1.x, g + 0.3, w1.y), Vector3(w1.x, g + 2.5, w1.y), Vector3(w0.x, g + 2.5, w0.y), nr, PAL_GLASS_DARK)
		_mode = M_STONE
		_lbox((u0 + u1) * 0.5, vf + 0.06, (u1 - u0) * 0.5, 0.03, g + 1.4, g + 1.46, PAL_IRON)
		_lbox((u0 + u1) * 0.5, vf + 0.06, 0.04, 0.03, g + 0.3, g + 2.5, PAL_IRON)
	_lbox(0.0, ZBZ_DEPTH + 0.05, hu, 0.05, g + 2.5, top - 0.15, ZBZ_CONCRETE.lightened(0.08))
	# ZACHODNI BRZEŻEK in big white letters on the fascia (lit at night).
	_mode = M_LAMP
	_bbc_letters("ZACHODNI BRZEŻEK", 0.0, ZBZ_DEPTH + 0.14, top - 0.35, 0.24, 0.2, 1.0, ZBZ_LETTER)
	_mode = M_STONE
	# The roof terrace's glass balustrade on the front and the two returns, a rail and posts.
	var gy0 := top
	var gy1 := top + 1.1
	var gv := ZBZ_DEPTH - 0.1
	var a0 := _w(-hu + 0.1, gv)
	var a1 := _w(hu - 0.1, gv)
	_mode = M_PAVILION
	_two_sided(Vector3(a0.x, gy0, a0.y), Vector3(a1.x, gy0, a1.y), Vector3(a1.x, gy1, a1.y), Vector3(a0.x, gy1, a0.y), PAL_GLASS_PALE)
	for sd: float in [-1.0, 1.0]:
		var r0 := _w(sd * (hu - 0.1), v0 + 0.1)
		var r1 := _w(sd * (hu - 0.1), gv)
		_two_sided(Vector3(r0.x, gy0, r0.y), Vector3(r1.x, gy0, r1.y), Vector3(r1.x, gy1, r1.y), Vector3(r0.x, gy1, r0.y), PAL_GLASS_PALE)
	_mode = M_STONE
	_lbox(0.0, gv, hu, 0.04, gy1, gy1 + 0.06, PAL_ALUMINIUM)
	var pu := -hu + 0.1
	while pu <= hu - 0.05:
		_lbox(pu, gv, 0.04, 0.04, gy0, gy1 + 0.06, PAL_ALUMINIUM)
		pu += 3.0
	# On the roof: four tables and two palms.
	for k in 4:
		_bbc_set(-hu + 4.0 + float(k) * (2.0 * hu - 8.0) / 3.0, ZBZ_DEPTH * 0.55, top, Color("#4b3a2e"), Color("#2f6fb0"))
	_bbc_palm(-hu + 1.0, v0 + 1.0, top, 2.0)
	_bbc_palm(hu - 1.0, v0 + 1.0, top, 2.0)
	# The deck before it: timber boards, two rows of dark tables with blue-cushioned benches, palms
	# in barrels along its edge and at the ends, bulbs on posts.
	var dv0 := ZBZ_DEPTH
	var dv1 := ZBZ_DEPTH + ZBZ_DECK_D
	var y := g + 0.25
	_lbox(0.0, (dv0 + dv1) * 0.5, hu + 1.0, ZBZ_DECK_D * 0.5, g - 0.3, y, BBC_TIMBER_DARK, M_STONE, PAL_TIMBER)
	var tu := -hu + 2.5
	while tu <= hu - 2.0:
		for tv: float in [dv0 + 2.4, dv0 + 5.6]:
			_bbc_set(tu, tv, y, Color("#4b3a2e"), Color("#2f6fb0"))
		tu += 4.4
	var pk := 0
	var pp := -hu + 1.2
	while pp <= hu + 0.5:
		_bbc_palm(pp, dv1 - 0.7, y, 2.2 + 0.25 * float(pk % 3))
		pp += 4.0
		pk += 1
	_bbc_palm(-hu - 0.4, dv0 + 3.2, y, 2.1)
	_bbc_palm(hu + 0.4, dv0 + 3.2, y, 2.4)
	var posts: Array[Vector3] = []
	for fu: float in [-hu + 0.4, 0.0, hu - 0.4]:
		posts.append(_barge_post(fu, dv1 - 0.3, y, 3.1))
	_barge_festoon(posts[0], posts[1], 0.4, 6)
	_barge_festoon(posts[1], posts[2], 0.4, 6)
# --- Bella Wiślana (OSM `Bella Italia`): the restaurant pavilion and its sand umbrella deck ------------
# Spec docs/landmarks/specs/bella_italia.md. 3D Tiles top and orbits 2026-12-10, Mapillary 2021-06-17 and
# 2025 dusk (refs/bella_italia/).

const BELLA_WALL := Color("#3a2f29")     ## dark timber behind the battens, the fascia (3D Tiles river face)
const BELLA_BATTEN := Color("#a9693a")   ## warm vertical battens on the street face (Mapillary 2021-06-17)
const BELLA_PLINTH := Color("#3d4147")   ## the grey plinth under them
const BELLA_ROOF := Color("#2c3034")     ## the dark membrane roof (top view)
const BELLA_SLAT := Color("#ece8dc")     ## the pergola's white slats
const BELLA_POST := Color("#4a3a30")
const BELLA_BRELLA := Color("#f1eee4")   ## the round white parasols
const BELLA_SEAT := Color("#3a3029")     ## dark chairs and sofas on the sand
const BELLA_SIGN := Color(1.0, 0.93, 0.78)
const BELLA_H := 4.3                     ## OSM `height`, one storey with a deep fascia
const BELLA_WORD := "BELLA WIŚLANA"


func _find_bella_italia() -> void:
	var q := _landmark(BELLA_NAME)
	if q.size() < 3:
		return
	var f := bella_frame(q)
	if f.is_empty():
		return
	var o: Vector2 = f[0]
	var a: Vector2 = f[1]
	var b: Vector2 = f[2]
	var hu: float = f[3]
	var hv: float = f[4]
	var zone: Array = [_largest(Geometry2D.offset_polygon(q, 0.6, Geometry2D.JOIN_MITER))]
	# The quay (SUNKEN `bella_quay_top`: the sand deck and the planter strip, its wall into the river).
	var top := _bella_quay_ring()
	if top.size() >= 3:
		zone.append(_largest(Geometry2D.offset_polygon(top, 0.6, Geometry2D.JOIN_MITER)))
	# The street face's stair and bins.
	zone.append(PackedVector2Array([o + a * (-hu + BELLA_PERGOLA_D) + b * (-hv - 2.2), o + a * (hu + 0.3) + b * (-hv - 2.2),
			o + a * (hu + 0.3) + b * (-hv - 0.2), o + a * (-hu + BELLA_PERGOLA_D) + b * (-hv - 0.2)]))
	_add_site("bella_italia", zone)
	if not sites.is_empty() and sites[-1]["key"] == "bella_italia":
		sites[-1]["frame"] = f


func _bella_chair(u: float, v: float, y: float, away: float) -> void:
	_lbox(u, v, 0.19, 0.19, y, y + 0.46, BELLA_SEAT)
	_lbox(u, v + away * 0.17, 0.19, 0.025, y + 0.46, y + 0.86, BELLA_SEAT)


## A lounge sofa on the sand: a low dark base with a pale cushion top, a back behind it (face +1 = river).
func _bella_sofa(u: float, v: float, y: float, face: float) -> void:
	_lbox(u, v, 1.0, 0.42, y, y + BAR_SOFA_H, BELLA_SEAT, M_STONE, Color("#cfc7b4"))
	_lbox(u, v - face * 0.36, 1.0, 0.06, y + BAR_SOFA_H, y + 0.9, BELLA_SEAT)


func _bella_ground(u: float, v: float) -> float:
	var p := _w(u, v)
	return map.terrain_height(p.x, p.y)


func _build_bella_italia(site: Dictionary) -> void:
	var f: Array = site["frame"]
	var g := _bulwar_set(f)
	var o := _o
	var ax := _a
	var bx := _b
	_walls.clear()
	_caps.clear()
	var hu: float = f[3]
	var hv: float = f[4]
	var top := g + BELLA_H
	var us := -hu + BELLA_PERGOLA_D   # the body's south-east end
	var bc := (us + hu) * 0.5
	var bh := (hu - us) * 0.5
	var body := _rect(bc, 0.0, bh, hv)
	_mode = M_STONE
	# The body: one dark box, a dark membrane roof behind a low parapet and a thin rail (3D Tiles h135).
	_prism(body, g - 0.4, top, BELLA_WALL, BELLA_ROOF, M_STONE, M_STONE)
	_collide(body)
	_barge_rail(us, hu, -hv, hv, top, 0.3, 0.1, BELLA_ROOF.lightened(0.08))
	for r: Array in [[-3.0, 0.8, 1.1, 0.9, 0.9], [7.5, -1.2, 0.9, 0.7, 1.2], [14.5, 1.0, 1.4, 0.9, 0.8]]:
		_lbox(float(r[0]), float(r[1]), float(r[2]), float(r[3]), top, top + float(r[4]), PAL_ROOF_GREY)
	for sk: float in [-9.0, 10.0]:
		_prism(_rect(sk, 0.0, 2.6, 1.2), top, top + 0.3, PAL_GLASS_STEEL, PAL_GLASS_STEEL, M_PAVILION, M_PAVILION)
	# River face (v = +hv): the glazed restaurant front between timber posts, a plinth under it and a
	# deep fascia with the name. Kit frame u runs from the south-east end to the north-west.
	kit_night("retail_podium")  # Profile: retail_podium
	var wa := _w(us, hv)
	var wb := _w(hu, hv)
	var width := kit_front_out(wa, wb, bx)
	_g = g
	kit_ledge(0.06, width - 0.06, g, 0.9, BELLA_PLINTH, 0.1)
	kit_shop_band(0.4, width - 0.4, g + 0.9, g + 3.3, 2.5, PAL_GLASS_DARK)
	kit_lesenes(0.3, width - 0.3, g + 0.9, g + 3.3, maxi(1, roundi((width - 0.8) / 2.5)) + 1, BELLA_POST, 0.2)
	kit_door(8.0, g + 0.1, 2.3, 0.9, BELLA_POST, PAL_GLASS_DARK)
	kit_door(width - 9.0, g + 0.1, 2.3, 0.9, BELLA_POST, PAL_GLASS_DARK)
	_kquad(0.0, width, g + 3.3, top, 0.03, BELLA_WALL.lightened(0.1))
	kit_face(0.03)  # the letters stand on the fascia, 4 cm proud of it
	kit_letters(BELLA_WORD, width * 0.5, g + 3.45, 0.62, BELLA_SIGN, M_LAMP)
	kit_face(0.0)
	# Street face (v = -hv): the warm battens on dark, over the plinth; a clerestory strip under the roof.
	width = kit_front_out(wa - bx * (2.0 * hv), wb - bx * (2.0 * hv), -bx)
	_g = g
	kit_ledge(0.06, width - 0.06, g, 0.9, BELLA_PLINTH, 0.1)
	var bn := floori((width - 0.6) / 0.56)
	for k in bn:
		var c := 0.5 + 0.56 * float(k)
		_kquad(c, c + 0.28, g + 0.9, g + 3.55, 0.04, BELLA_BATTEN)
	_kquad(0.0, width, g + 3.55, top, 0.04, PAL_GLASS_STEEL, M_PAVILION)
	# The stair and door at the north-west end (Mapillary 2021: steps up to a door by the bins).
	_o = o
	_a = ax
	_b = bx
	for k in 4:
		_lbox(hu - 3.6, -hv - 0.45 - 0.3 * float(k), 0.8, 0.3, g, g + 0.18 * float(4 - k), BBC_BASE)
	_lbox(hu - 3.6, -hv - 0.04, 0.9, 0.04, g + 0.75, g + 2.65, PAL_DARK_DOOR)
	for k in 5:
		var bk := Color("#2f6fb0") if k < 2 else Color("#3f7a4a")
		_lbox(hu - 8.0 - 1.3 * float(k), -hv - 0.65, 0.4, 0.35, g, g + 1.05, bk)
	# The south-east end of the body (facing the pergola): a glazed band in the dark wall.
	width = kit_front_out(_w(us, -hv), _w(us, hv), -ax)
	_g = g
	kit_shop_band(0.6, width - 0.6, g + 0.4, g + 2.8, 2.0, PAL_GLASS_DARK)
	# The north-west end: battens across the end wall.
	_o = o
	_a = ax
	_b = bx
	width = kit_front_out(_w(hu, -hv), _w(hu, hv), ax)
	_g = g
	for k in floori((width - 0.4) / 0.56):
		var c2 := 0.3 + 0.56 * float(k)
		_kquad(c2, c2 + 0.28, g + 0.9, top - 0.5, 0.04, BELLA_BATTEN)
	_o = o
	_a = ax
	_b = bx
	_mode = M_STONE
	# The pergola at the south-east end: six dark posts, two beams, white slats across (3D Tiles top view).
	var py0 := g + 2.95
	for pu: float in [-hu + 0.2, -hu + 4.0, us - 0.2]:
		for sv: float in [-1.0, 1.0]:
			_prism(_rect(pu, sv * (hv - 0.2), 0.08, 0.08), g - 0.05, py0, BELLA_POST, BELLA_POST, M_STONE, M_STONE)
	for sv: float in [-1.0, 1.0]:
		_lbox(-hu + BELLA_PERGOLA_D * 0.5, sv * (hv - 0.2), BELLA_PERGOLA_D * 0.5, 0.1, py0, py0 + 0.16, BELLA_POST)
	var ns := 9
	for k in ns:
		_lbox(-hu + 0.45 + (BELLA_PERGOLA_D - 0.9) * float(k) / float(ns - 1), 0.0, 0.1, hv + 0.05, py0 + 0.16, py0 + 0.27, BELLA_SLAT)
	# The pergola is glazed on its three open sides (Mapillary 2025-12-17: timber posts, dark plinth, lit glass).
	var pa := [[_w(-hu, hv), _w(us, hv), bx], [_w(us, -hv), _w(-hu, -hv), -bx], [_w(-hu, -hv), _w(-hu, hv), -ax]]
	for fc: Array in pa:
		var w2 := kit_front_out(fc[0], fc[1], fc[2])
		_g = g
		kit_shop_band(0.3, w2 - 0.3, g + 0.9, py0 - 0.1, 2.0, PAL_GLASS_DARK)
		kit_ledge(0.06, w2 - 0.06, g, 0.9, BELLA_PLINTH, 0.1)
	_o = o
	_a = ax
	_b = bx
	for st: Vector2 in bella_pergola(hu):
		var ty := _bella_ground(st.x, st.y)
		_bbc_cafe_set(st.x, st.y, ty)
	# The terrace on the paving before the glass: café sets on their own ground.
	for st: Vector2 in bella_terrace(hu):
		_bbc_cafe_set(st.x, st.y, _bella_ground(st.x, st.y))
	# The quay (F, 2026-12-11: the deck hung down into the water): one flat top at the promenade's level, its
	# concrete wall straight down into the river, the planter strip north-west of the deck.
	_bella_quay()
	# The sand deck: OSM's sand area on the quay's floor (map_builder draws it); a low timber edging round it
	# on the promenade's side and its ends (the railing and the coping close the river side).
	var md := bella_deck_mid()
	var sand := _bella_ground(md.x, md.y) + BELLA_SAND_UP
	var du0 := BELLA_DECK_U.x
	var du1 := BELLA_DECK_U.y
	var dv0 := BELLA_DECK_V.x
	var dv1 := BELLA_DECK_V.y
	_lbox((du0 + du1) * 0.5, dv0 + 0.08, (du1 - du0) * 0.5, 0.08, sand - 0.05, sand + 0.1, BBC_TIMBER_DARK)
	for ue: float in [du0 + 0.08, du1 - 0.08]:
		_lbox(ue, (dv0 + dv1) * 0.5 - 0.3, 0.08, (dv1 - dv0) * 0.5 - 0.46, sand - 0.05, sand + 0.1, BBC_TIMBER_DARK)
	# Eight white parasols over round tables with four dark chairs each, lounge sofas inboard facing the river.
	for t: Vector2 in BELLA_BRELLAS:
		_barge_umbrella(t.x, t.y, sand, 1.9, BELLA_BRELLA)
		for c: Vector3 in BELLA_CHAIRS:
			_bella_chair(t.x + c.x, t.y + c.y, sand, c.z)
	for s: Vector2 in BELLA_SOFAS:
		_bella_sofa(s.x, s.y, sand, 1.0)


## The quay's top, wall and coping (3D Tiles 2026-12-10, F's aerial 2026-12-11: light concrete paving, a pale
## coping on a grey wall), the planter strip's beds and its shade sails.
const BELLA_QUAY_PAVE := Color("#b4b0a7")
const BELLA_QUAY_WALL := Color("#a19d94")
const BELLA_COPING := Color("#d2cfc7")
const BELLA_COPING_W := 0.4      ## the coping's width inboard of the wall line
const BELLA_COPING_UP := 0.06    ## its top over the paving
## The planter strip north-west of the deck (F's aerial 2026-12-11; OSM maps its sand patches, `sand`
## 263-266, and the playground, `surfaces` 613): concrete beds with clipped hedges in a row along the
## promenade and in the gaps between the sand patches, (u, v) of the pavilion's frame; 5 x 2.4 m each.
const BELLA_BEDS := [Vector2(34.0, 13.9), Vector2(41.0, 13.9), Vector2(48.0, 13.9), Vector2(55.0, 13.9),
		Vector2(62.0, 13.9), Vector2(69.0, 13.9), Vector2(76.0, 13.9), Vector2(83.0, 13.9), Vector2(90.0, 13.9),
		Vector2(97.0, 13.9), Vector2(35.0, 21.2), Vector2(41.5, 21.2), Vector2(59.0, 21.2), Vector2(65.5, 21.2)]
const BELLA_BED_HALF := Vector2(2.5, 1.2)
const BELLA_BED := Color("#8f8b83")
const BELLA_HEDGE := Color("#4f6b35")
## Two white shade sails over the strip: three corners (u, v) with each post's height.
const BELLA_SAILS := [[Vector3(41.0, 16.2, 3.3), Vector3(47.0, 19.5, 2.7), Vector3(46.0, 15.8, 3.0)],
		[Vector3(60.5, 16.3, 3.2), Vector3(67.5, 19.6, 2.6), Vector3(66.0, 15.9, 3.1)]]


## The quay's top ring (SUNKEN `bella_quay_top`, as the map built it), or empty.
func _bella_quay_ring() -> PackedVector2Array:
	for sk: Dictionary in map._sunk:
		if str(sk["key"]) == "bella_quay_top":
			return sk["ring"]
	return PackedVector2Array()


## The quay's top as a slab (frame set by `_build_bella_italia`): its paving just under the floor's level
## (the ground layers lie on it), the wall along the river straight down under the water (SUNKEN
## `quay_water_*`, the river's floor at its foot) with a pale coping, the ends and the promenade's edge down
## to the ground beyond; then the planter strip. Off the roof and tap grids: it is ground, not the restaurant.
func _bella_quay() -> void:
	var ring := _bella_quay_ring()
	if ring.size() < 3:
		return
	var md := bella_deck_mid()
	var top := _bella_ground(md.x, md.y) - 0.02
	var keep_roof := _no_roof
	var keep_id := _id
	_no_roof = true
	_id = 0
	_mode = M_STONE
	_cap(ring, top, BELLA_QUAY_PAVE)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		if a.distance_to(b) < 0.05:
			continue
		var o := _out(ring, a, b)
		var la := _bella_local(a)
		var lb := _bella_local(b)
		var y0 := minf(_bella_beyond(a, o), _bella_beyond(b, o)) - 0.15
		var river := la.y > 20.0 and lb.y > 20.0
		if river:
			# The wall into the river, and the coping on its top, BELLA_COPING_W inboard.
			var cy := top + BELLA_COPING_UP
			_wall(a, b, y0, cy, o, BELLA_QUAY_WALL)
			var ai := a - o * BELLA_COPING_W
			var bi := b - o * BELLA_COPING_W
			_quad(Vector3(a.x, cy, a.y), Vector3(b.x, cy, b.y), Vector3(bi.x, cy, bi.y), Vector3(ai.x, cy, ai.y), Vector3.UP, BELLA_COPING)
			_quad(Vector3(ai.x, top, ai.y), Vector3(bi.x, top, bi.y), Vector3(bi.x, cy, bi.y), Vector3(ai.x, cy, ai.y),
					Vector3(-o.x, 0.0, -o.y), BELLA_COPING.darkened(0.08))
		else:
			_wall(a, b, y0, top, o, BELLA_QUAY_WALL)
	_bella_planters(top + 0.02)
	_no_roof = keep_roof
	_id = keep_id


## A world point in the pavilion's frame (u, v).
func _bella_local(p: Vector2) -> Vector2:
	return Vector2((p - _o).dot(_a), (p - _o).dot(_b))


## The ground just beyond a quay edge at p (outwards o): the river's floor (`quay_water_*`), the promenade, the steps.
func _bella_beyond(p: Vector2, o: Vector2) -> float:
	var q := p + o * 0.6
	return minf(map.terrain_height(q.x, q.y), map.sunk_floor(q.x, q.y))


## The planter strip on the quay's floor `y`: the hedge beds and the shade sails.
func _bella_planters(y: float) -> void:
	_mode = M_STONE
	for c: Vector2 in BELLA_BEDS:
		_lbox(c.x, c.y, BELLA_BED_HALF.x, BELLA_BED_HALF.y, y - 0.05, y + 0.45, BELLA_BED, M_STONE, BELLA_BED.lightened(0.1))
		_lbox(c.x, c.y, BELLA_BED_HALF.x - 0.2, BELLA_BED_HALF.y - 0.2, y + 0.45, y + 1.05, BELLA_HEDGE, M_STONE, BELLA_HEDGE.lightened(0.08))
	for sail: Array in BELLA_SAILS:
		var tops: Array[Vector3] = []
		for c: Vector3 in sail:
			_lbox(c.x, c.y, 0.06, 0.06, y - 0.05, y + c.z, PW_POLE)
			var p := _w(c.x, c.y)
			tops.append(Vector3(p.x, y + c.z - 0.1, p.y))
		var n := (tops[1] - tops[0]).cross(tops[2] - tops[0]).normalized()
		if n.y < 0.0:
			n = -n
		_tri(tops[0], tops[1], tops[2], n, PW_SAIL, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
		_tri(tops[0], tops[2], tops[1], -n, PW_SAIL.darkened(0.12), Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


const PLYTA_HUT := Color("#5a4333")
const PLYTA_ROOFS := [Color("#d9483b"), Color("#2f6fb0"), Color("#e9b23c")]


func _find_plyta_desantu() -> void:
	var zone: Array = []
	var items: Array = []
	for e: Array in PLYTA_BARS:
		var shore := _bbc_shore(e[0])
		if shore.is_empty():
			continue
		var b: Vector2 = shore[2]
		var a := Vector2(b.y, -b.x)
		var o: Vector2 = shore[0]
		zone.append(PackedVector2Array([o - a * 10.0 - b * 18.0, o + a * 10.0 - b * 18.0, o + a * 10.0 + b * (14.0 if e[2] else 3.0),
				o - a * 10.0 + b * (14.0 if e[2] else 3.0)]))
		items.append([o, a, b, e[1], e[2]])
	_add_site("plyta_desantu", zone)
	if not sites.is_empty() and sites[-1]["key"] == "plyta_desantu":
		sites[-1]["items"] = items


func _build_plyta_desantu(site: Dictionary) -> void:
	var n := 0
	for it: Array in site["items"]:
		_o = it[0]
		_a = it[1]
		_b = it[2]
		_walls.clear()
		_caps.clear()
		_mode = M_STONE
		var word: String = it[3]
		var g := _ground_under(_rect(0.0, -11.0, 9.0, 6.0))
		_g = g
		var roof_col: Color = PLYTA_ROOFS[n % PLYTA_ROOFS.size()]
		n += 1
		# The bar hut: dark timber, a flat roof on an overhang, a lit hatch towards the water with a
		# counter and a flap; a plank deck before it.
		var hv := -14.0
		_prism(_rect(0.0, hv, 2.8, 1.7), g - 0.3, g + 2.9, PLYTA_HUT, Color(0, 0, 0, 0), M_STONE)
		_prism(_rect(0.0, hv, 3.2, 2.1), g + 2.9, g + 3.1, roof_col, roof_col.darkened(0.12), M_STONE, M_STONE)
		_collide(_rect(0.0, hv, 2.8, 1.7))
		var hf := hv + 1.78
		var h0 := _w(-2.0, hf)
		var h1 := _w(2.0, hf)
		var nr := Vector3(_b.x, 0.0, _b.y)
		_mode = M_LAMP
		_quad(Vector3(h0.x, g + 1.05, h0.y), Vector3(h1.x, g + 1.05, h1.y), Vector3(h1.x, g + 2.1, h1.y), Vector3(h0.x, g + 2.1, h0.y), nr, Color(1.0, 0.82, 0.55))
		_mode = M_STONE
		_lbox(0.0, hf + 0.45, 2.2, 0.35, g, g + 1.0, PLYTA_HUT.darkened(0.2), M_STONE, PAL_TIMBER)
		_lbox(0.0, hv + 3.5, 4.6, 1.8, g - 0.2, g + 0.2, BBC_TIMBER_DARK, M_STONE, PAL_TIMBER)
		for sd: float in [-1.0, 1.0]:
			_lbox(sd * 1.0, hf + 1.4, 0.3, 0.3, g + 0.2, g + 0.8, BBC_TIMBER_DARK, M_STONE, PAL_TIMBER)
		# Tables under parasols, then leżaki in two rows facing the river.
		for k in 3:
			_bbc_set(-5.0 + 5.0 * float(k), hv + 7.5, g, PAL_TIMBER, BBC_CHAIR if k % 2 == 0 else Color("#2f6fb0"), BULWAR_CANVAS[(n + k) % BULWAR_CANVAS.size()])
		for k in 5:
			_bulwar_lezak(-6.0 + 3.0 * float(k), hv + 10.5, g, BULWAR_CANVAS[(n + k) % BULWAR_CANVAS.size()], 1.0)
		for k in 4:
			_bulwar_lezak(-4.5 + 3.0 * float(k), hv + 12.3, g, BULWAR_CANVAS[(n + k + 2) % BULWAR_CANVAS.size()], 1.0)
		var p0 := _barge_post(-5.2, hv + 5.0, g, 3.0)
		var p1 := _barge_post(5.2, hv + 5.0, g, 3.0)
		var r0 := Vector3(_w(-3.0, hv + 1.7).x, g + 2.9, _w(-3.0, hv + 1.7).y)
		var r1 := Vector3(_w(3.0, hv + 1.7).x, g + 2.9, _w(3.0, hv + 1.7).y)
		_barge_festoon(p0, r0, 0.4, 4)
		_barge_festoon(p1, r1, 0.4, 4)
		# The name in neon on the roof's edge on the camera's side.
		var cd := _bbc_cam_dir()
		var end_face := absf(cd.dot(_a)) > absf(cd.dot(_b))
		var at := _w(signf(cd.dot(_a)) * 3.3, hv) if end_face else _w(0.0, hv + signf(cd.dot(_b)) * 2.2)
		var room := 4.2 if end_face else 6.4
		signs.append([word, Vector3(at.x, g + 3.12, at.y), Vector3(cd.x, 0.0, cd.y), clampf((room - 1.0) / Neon.length_of(word), 0.25, 0.5),
				Neon.colour_for(word, float(n) / 4.0)])
		if it[4]:
			# The floating dock: a timber pontoon out over the water, a bollard at its end.
			var wv := _ground_under(_rect(0.0, 9.0, 1.7, 3.0))
			var dy := wv + 0.55
			_lbox(0.0, 5.0, 1.7, 7.0, wv - 0.4, dy, BBC_TIMBER_DARK, M_STONE, PAL_TIMBER)
			_lbox(0.0, 11.4, 0.15, 0.15, dy, dy + 0.5, BARGE_POST)
			_bbc_set(0.0, 7.5, dy, PAL_TIMBER, Color("#2f6fb0"), Color("#f4f2ea"))


# --- Punkt widokowy: the stepped viewing plaza south-east of the Pawilon Tańca (2026-12-11) -------

## Spec docs/landmarks/specs/punkt_widokowy.md (Google 3D Tiles refs/pawilon_scene, Mapillary and
## Panoramax refs/punkt_widokowy). The ground is map_builder.gd's SUNKEN `pw_*` rings and GRID_HOLD. The
## seat flights (`pw_steps`, `pw_steps_k`, `pw_steps_e`, `pw_steps_se`) are the steps' band builder's
## (`_schodki_band`: Schodki nad Wisłą's rows, nosings, boards, walking stairs, coping and lamps); this
## site adds the raised landing's block and railing, its north-west stair, the granite paving bands over
## the upper terrace, the landing and the lower plaza, three ship-mast sculptures, the sail lamps, the
## rust lamp poles, granite boulders, the concrete planter garden by the pavilion and LED dots in the
## paving. All in the city's stone and lamp modes: no draw call of its own.
## The plaza's frame: u along the river (south-east), v towards the water (north-east), from PW_O.
const PW_O := Vector2(270.0, -1000.0)
const PW_U := Vector2(0.741, 0.671)
const PW_V := Vector2(0.671, -0.741)
## The plaza's north-west end along u (the seat flight's end): the kiosk row stops before it.
const PW_NW_END := -31.5
## The site's box corners (tiny squares, as `_find_schodki_wisla`: nothing mapped is replaced). The first
## two are the Patton quay steps' north-west corners (on the promenade and the quay, clear of the Bella deck's
## zone), so every sector the band reaches builds the site.
const PW_BOX := [Vector2(206.8, -1071.6), Vector2(216.0, -1082.8), Vector2(223.0, -1034.0), Vector2(319.0, -956.0)]
## The upper terrace's paving, in the frame (u, v): from the flights' tops back to the planter garden,
## the pavilion's south-east end and the lawn.
const PW_UPPER := [Vector2(-31.5, -10.6), Vector2(-6.5, -10.6), Vector2(10.5, -18.1), Vector2(14.0, -18.1),
	Vector2(14.0, -35.5), Vector2(-28.6, -35.5), Vector2(-28.4, -25.2), Vector2(-31.5, -24.5)]
## The paving bands (3D Tiles): across the whole plaza at one slant, dark grey, light and mid granite.
## The band direction in the frame, the period (m) and each band's [start, end, colour index].
const PW_BAND_DIR := Vector2(0.419, 0.908)
const PW_BAND_PERIOD := 8.4
const PW_BANDS := [[0.0, 2.2, 0], [2.2, 4.6, 1], [4.6, 5.6, 2], [5.6, 8.4, 1]]
const PW_PAVE := [Color("#8e9196"), Color("#cfcdc6"), Color("#b0afa9")]
const PW_CONCRETE := Color("#bab7af")
const PW_RAIL := Color("#3b4046")
const PW_MAST := Color("#6e4a30")
const PW_RUST := Color("#8a4b26")
const PW_POLE := Color("#4a4e53")
const PW_SAIL := Color("#f4f2ea")
const PW_STONE := Color("#7f7c77")
const PW_GREEN := [Color("#5d7d3f"), Color("#6b8a46"), Color("#56743a")]
const PW_LED := Color("#ffd890")
## The paving's lift over the floor: over the ground layers' depth bias (areas, OSM paving and the
## footways, map_builder.gd `_drape_bias` up to 0.1 over Y_PATH), under the roads' (the boulevard's
## living street keeps its own surface across the plaza).
const PW_PAVE_LIFT := 0.16
## The ship-mast sculptures by the river edge (3D Tiles): [u, v, height].
const PW_MASTS := [[19.0, 12.5, 12.0], [26.0, 13.5, 11.0], [33.0, 11.5, 12.5]]
## The sail lamps (a slim pole, a white sail lit from below at night; Mapillary 2025-2026): [u, v].
const PW_SAILS := [[-22.0, 8.0], [-4.0, 10.0], [12.0, 8.5], [40.0, 8.0]]
## Rust lamp poles behind the flights' tops (Panoramax 2024): [u, v].
const PW_POLES := [[-27.0, -12.5], [-17.0, -13.0], [-9.0, -13.0], [18.0, -12.2], [27.0, -12.2], [36.0, -12.2], [45.0, -12.2]]
## Granite boulders in clusters on the lower plaza (3D Tiles): [u, v, count].
const PW_STONES := [[21.5, 14.6, 5], [32.0, 13.6, 4], [42.5, 11.5, 4], [32.0, 3.2, 5], [-15.0, 13.8, 4], [-4.5, 1.2, 3]]
## The concrete planter garden by the pavilion's south-east end (OSM's small `park` squares, 3D Tiles):
## its first cell's corner in the frame, the cell, the columns and rows.
const PW_GARDEN_AT := Vector2(-21.0, -37.0)
const PW_GARDEN_CELL := 2.4
const PW_GARDEN_N := Vector2i(11, 4)


static func _pw(u: float, v: float) -> Vector2:
	return PW_O + PW_U * u + PW_V * v


static func _pw_poly(pts: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q: Vector2 in pts:
		out.append(_pw(q.x, q.y))
	return out


func _find_punkt_widokowy() -> void:
	if map._sunk.is_empty():
		return
	var zone: Array = []
	for a: Vector2 in PW_BOX:
		zone.append(PackedVector2Array([a, a + Vector2(0.2, 0), a + Vector2(0.2, 0.2), a + Vector2(0, 0.2)]))
	_add_site("punkt_widokowy", zone)


func _build_punkt_widokowy(_site: Dictionary) -> void:
	var own: Dictionary = {}
	for sk: Dictionary in map._sunk:
		if str(sk.get("site", "")) == "punkt_widokowy":
			own[str(sk["key"])] = sk
	if not own.has("pw_plaza"):
		return
	_no_roof = true
	_mode = M_STONE
	var cuts := schodki_cuts()
	for key: String in own:
		if str((own[key] as Dictionary).get("style", "")) == "seats":
			_schodki_band(own[key], cuts)
	var quay_rings: Array[PackedVector2Array] = []
	for key: String in PW_QUAY_KEYS:
		if own.has(key):
			quay_rings.append((own[key] as Dictionary)["ring"])
	for key: String in PW_QUAY_KEYS:
		if own.has(key):
			_pw_cheeks(own[key], quay_rings)
	if own.has("pw_box"):
		_pw_landing(own["pw_box"])
	if own.has("pw_box_nw"):
		_pw_stair(own["pw_box_nw"])
	var plaza: Dictionary = own["pw_plaza"]
	_pw_paving(plaza["ring"], PW_PAVE_LIFT, false)
	_pw_paving(_pw_poly(PW_UPPER), PW_PAVE_LIFT, true)
	_pw_garden()
	_pw_dress(float(plaza["hb"]))
	_mode = M_STONE
	_no_roof = false


## The paving bands over `poly` (world), each piece `lift` m over the ground, in 4 m chunks along the
## band so each follows the ground (the plaza's floor, or the upper terrace's held grid); a granite
## edge face round it down to the ground (the step to a flight's foot strip, the river's coping);
## `tops`: none on an edge a flight's top meets (its coping stands there).
func _pw_paving(poly: PackedVector2Array, lift: float, tops: bool) -> void:
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var o := _out(poly, a, b)
		var mid := (a + b) * 0.5 + o * 0.4
		if tops and map.sunk_floor(mid.x, mid.y) < INF:
			continue
		var n := maxi(1, ceili(a.distance_to(b) / 4.0))
		for k in n:
			var p0 := a.lerp(b, float(k) / n)
			var p1 := a.lerp(b, float(k + 1) / n)
			var g0: float = map.terrain_height(p0.x, p0.y)
			var g1: float = map.terrain_height(p1.x, p1.y)
			_quad(Vector3(p0.x, g0 - 0.05, p0.y), Vector3(p1.x, g1 - 0.05, p1.y), Vector3(p1.x, g1 + lift, p1.y),
					Vector3(p0.x, g0 + lift, p0.y), Vector3(o.x, 0.0, o.y).normalized(), PW_PAVE[2].darkened(0.1))
	var dir := (PW_U * PW_BAND_DIR.x + PW_V * PW_BAND_DIR.y).normalized()
	var across := Vector2(-dir.y, dir.x)
	var s_lo := INF
	var s_hi := -INF
	var t_lo := INF
	var t_hi := -INF
	for q in poly:
		s_lo = minf(s_lo, (q - PW_O).dot(across))
		s_hi = maxf(s_hi, (q - PW_O).dot(across))
		t_lo = minf(t_lo, (q - PW_O).dot(dir))
		t_hi = maxf(t_hi, (q - PW_O).dot(dir))
	var start := floorf(s_lo / PW_BAND_PERIOD) * PW_BAND_PERIOD
	var p := start
	while p < s_hi:
		for bd: Array in PW_BANDS:
			var s0 := maxf(p + float(bd[0]), s_lo)
			var s1 := minf(p + float(bd[1]), s_hi)
			if s1 - s0 < 0.05:
				continue
			var t := t_lo
			while t < t_hi:
				var t1 := minf(t + 4.0, t_hi)
				var cell := PackedVector2Array([PW_O + across * s0 + dir * t, PW_O + across * s0 + dir * t1,
						PW_O + across * s1 + dir * t1, PW_O + across * s1 + dir * t])
				for piece in _schodki_meet(cell, poly):
					_pw_cap_follow(piece, lift, PW_PAVE[int(bd[2])])
				t = t1
		p += PW_BAND_PERIOD


## A flat piece whose every corner stands `lift` over the ground there.
func _pw_cap_follow(poly: PackedVector2Array, lift: float, col: Color) -> void:
	var idx := Geometry2D.triangulate_polygon(poly)
	for i in range(0, idx.size(), 3):
		var a := poly[idx[i]]
		var b := poly[idx[i + 1]]
		var c := poly[idx[i + 2]]
		if absf((b - a).cross(c - a)) < 0.001:
			continue
		_tri(Vector3(a.x, map.terrain_height(a.x, a.y) + lift, a.y), Vector3(b.x, map.terrain_height(b.x, b.y) + lift, b.y),
				Vector3(c.x, map.terrain_height(c.x, c.y) + lift, c.y), Vector3.UP, col,
				Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


## The raised landing (SUNKEN `pw_box`): a concrete block from the plaza up to its floor, its top in the
## paving bands, a dark steel railing along its drop to the plaza and the car's collision there.
func _pw_landing(sk: Dictionary) -> void:
	var ring: PackedVector2Array = sk["ring"]
	var top := float(sk["hb"]) + PW_PAVE_LIFT
	_mode = M_STONE
	_schodki_slab(ring, top - 1.8, top, PW_CONCRETE.darkened(0.08), Color(0, 0, 0, 0))
	var dir := (PW_U * PW_BAND_DIR.x + PW_V * PW_BAND_DIR.y).normalized()
	var across := Vector2(-dir.y, dir.x)
	var s_lo := INF
	var s_hi := -INF
	for q in ring:
		s_lo = minf(s_lo, (q - PW_O).dot(across))
		s_hi = maxf(s_hi, (q - PW_O).dot(across))
	var p := floorf(s_lo / PW_BAND_PERIOD) * PW_BAND_PERIOD
	while p < s_hi:
		for bd: Array in PW_BANDS:
			var s0 := p + float(bd[0])
			var s1 := p + float(bd[1])
			var strip := PackedVector2Array([PW_O + across * s0 - dir * 400.0, PW_O + across * s0 + dir * 400.0,
					PW_O + across * s1 + dir * 400.0, PW_O + across * s1 - dir * 400.0])
			for piece in _schodki_meet(strip, ring):
				_cap_piece(piece, top, PW_PAVE[int(bd[2])], LAMPLIT)
		p += PW_BAND_PERIOD
	# The drop to the plaza: the ring's edge whose outside is the plaza's floor, well under the landing.
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var mid := (a + b) * 0.5
		var out := _out(ring, a, b)
		var past: float = map.sunk_floor(mid.x + out.x * 0.8, mid.y + out.y * 0.8)
		if past >= top - 0.95:
			continue
		var length := a.distance_to(b)
		var posts := maxi(2, ceili(length / 1.8) + 1)
		var w0 := a - out * 0.15
		var w1 := b - out * 0.15
		for k in posts:
			var q := w0.lerp(w1, float(k) / (posts - 1))
			_beam(Vector3(q.x, top, q.y), Vector3(q.x, top + 1.05, q.y), 0.05, PW_RAIL, false)
		_beam(Vector3(w0.x, top + 1.05, w0.y), Vector3(w1.x, top + 1.05, w1.y), 0.06, PW_RAIL, false)
		_beam(Vector3(w0.x, top + 0.5, w0.y), Vector3(w1.x, top + 0.5, w1.y), 0.03, PW_RAIL, false)
		map._solid(&"landmark", [Vector3(a.x, past - 0.5, a.y), Vector3(b.x, past - 0.5, b.y), Vector3(b.x, top + 1.6, b.y),
				Vector3(a.x, past - 0.5, a.y), Vector3(b.x, top + 1.6, b.y), Vector3(a.x, top + 1.6, a.y)], _r2)


## The landing's north-west stair (SUNKEN `pw_box_nw`): plain stone treads from the plaza up to it.
func _pw_stair(sk: Dictionary) -> void:
	var ring: PackedVector2Array = sk["ring"]
	var f := _schodki_frame(ring, sk["a"], sk["b"])
	var ha := float(sk["ha"])
	var hb := float(sk["hb"])
	var n := maxi(4, roundi((ha - hb) / 0.17))
	var tread := float(f["reach"]) / n
	_mode = M_STONE
	for k in n:
		var s0 := -1.0 if k == 0 else tread * k
		var s1 := tread * (k + 1)
		var top := lerpf(ha, hb, float(k) / n)
		for piece in _schodki_meet(_schodki_strip(f, s0, s1), ring):
			_schodki_slab(piece, hb - 0.1, top, SCHODKI_RISER, SCHODKI_SEAT)


## The Patton quay steps' bands (SUNKEN `pw_quay_steps`, its walkway, `pw_quay_low` and the quay; 2026-12-11).
const PW_QUAY_KEYS := ["pw_quay_steps", "pw_quay_low"]
## Their end walls' cap, out from the ring: past the drawn ground's cut margin (one sub-cell's diagonal, 1.42 m).
const PW_CHEEK_OUT := 1.5


## A quay band's end walls: along each ring edge that runs down the band (its ends: the plaza's north-west
## corner, the ground before the Bella deck), a concrete cheek from under the floor up to the ground beyond it
## (the plaza's paving, the grid's slope) or a kerb over the rows' tops, capped PW_CHEEK_OUT m outwards: the
## drawn ground takes the band's floor over that margin (`_drawn_corner`), which left a pit by the plaza's
## paving and the deck. The inner face stands 0.05 m inside the ring, clear of the paving's own edge face.
## `bands`: every quay band's ring; where one's wall runs on into the next's, no end face stands between them.
func _pw_cheeks(sk: Dictionary, bands: Array[PackedVector2Array]) -> void:
	var ring: PackedVector2Array = sk["ring"]
	var d := ((sk["b"] as Vector2) - (sk["a"] as Vector2)).normalized()
	_mode = M_STONE
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		if absf((b - a).normalized().dot(d)) < 0.7:
			continue
		var o := _out(ring, a, b)
		var along := (b - a).normalized()
		# The part of the edge beside the river (the bottom tread's north-west end past the Bella deck's
		# corner, SUNKEN `quay_water_*`): no kerb or cap over the water, the tread's own slab closes that end
		# down into it; the wall stops where the water starts, with no end face there (the deck's wall stands on it).
		var wet_a := _pw_wet(a, o)
		var wet_b := _pw_wet(b, o)
		if wet_a and wet_b:
			continue
		if wet_a or wet_b:
			var lo := 0.0
			var hi := 1.0
			for _i in 20:
				var mid := (lo + hi) * 0.5
				if _pw_wet(a.lerp(b, mid), o) == wet_a:
					lo = mid
				else:
					hi = mid
			var cut := a.lerp(b, (lo + hi) * 0.5)
			if wet_a:
				a = cut
			else:
				b = cut
		var n := maxi(1, ceili(a.distance_to(b)))
		for k in n:
			var p0 := a.lerp(b, float(k) / n) - o * 0.05
			var p1 := a.lerp(b, float(k + 1) / n) - o * 0.05
			var q0 := p0 + o * (PW_CHEEK_OUT + 0.05)
			var q1 := p1 + o * (PW_CHEEK_OUT + 0.05)
			var t0 := _pw_cheek_top(sk, p0, o)
			var t1 := _pw_cheek_top(sk, p1, o)
			var y0 := minf(map.terrain_height(p0.x - o.x * 0.3, p0.y - o.y * 0.3), map.terrain_height(p1.x - o.x * 0.3, p1.y - o.y * 0.3)) - 0.15
			var g0: float = map.terrain_height(q0.x, q0.y) - 0.1
			var g1: float = map.terrain_height(q1.x, q1.y) - 0.1
			# A cap corner on the deck's wall line, at the river's edge: its face stops at the cap (the deck's wall
			# goes on down into the water there).
			if map.in_quay_water(q0.x, q0.y):
				g0 = t0
			if map.in_quay_water(q1.x, q1.y):
				g1 = t1
			_quad(Vector3(p1.x, y0, p1.y), Vector3(p0.x, y0, p0.y), Vector3(p0.x, t0, p0.y), Vector3(p1.x, t1, p1.y),
					Vector3(-o.x, 0.0, -o.y), PW_CONCRETE.darkened(0.06))
			# Keep level kerbs open. At a drop the inner face must stop a car on the upper quay too.
			var mid := (p0 + p1) * 0.5
			var outside := mid + o * 0.45
			var inside := mid - o * 0.3
			if map.terrain_height(outside.x, outside.y) - map.terrain_height(inside.x, inside.y) >= 0.35:
				map._solid(&"landmark", [Vector3(p1.x, y0, p1.y), Vector3(p0.x, y0, p0.y), Vector3(p0.x, t0 + 1.2, p0.y),
						Vector3(p1.x, y0, p1.y), Vector3(p0.x, t0 + 1.2, p0.y), Vector3(p1.x, t1 + 1.2, p1.y)], _r2)
			_quad(Vector3(p0.x, t0, p0.y), Vector3(q0.x, t0, q0.y), Vector3(q1.x, t1, q1.y), Vector3(p1.x, t1, p1.y),
					Vector3.UP, SCHODKI_COPING)
			_quad(Vector3(q0.x, minf(g0, t0 - 0.05), q0.y), Vector3(q1.x, minf(g1, t1 - 0.05), q1.y), Vector3(q1.x, t1, q1.y),
					Vector3(q0.x, t0, q0.y), Vector3(o.x, 0.0, o.y), PW_CONCRETE.darkened(0.06))
			# The wall's two ends: the promenade's (top) and the quay's (the river sees it).
			if k == 0 and not wet_a and not _pw_in_other(a - along * 0.2, ring, bands):
				_quad(Vector3(q0.x, y0, q0.y), Vector3(p0.x, y0, p0.y), Vector3(p0.x, t0, p0.y), Vector3(q0.x, t0, q0.y),
						Vector3(-along.x, 0.0, -along.y), PW_CONCRETE.darkened(0.1))
			if k == n - 1 and not wet_b and not _pw_in_other(b + along * 0.2, ring, bands):
				_quad(Vector3(p1.x, y0, p1.y), Vector3(q1.x, y0, q1.y), Vector3(q1.x, t1, q1.y), Vector3(p1.x, t1, p1.y),
						Vector3(along.x, 0.0, along.y), PW_CONCRETE.darkened(0.1))


## Whether a quay band's end edge at plan point p (outwards o) has the river beside it (SUNKEN `quay_water_*`
## where its cheek's top is read, `_pw_cheek_top`).
func _pw_wet(p: Vector2, o: Vector2) -> bool:
	var q := p + o * 0.45
	return map.in_quay_water(q.x, q.y)


## Whether plan point p lies in one of `bands` other than `own` (grown 0.1 m: a shared edge counts).
static func _pw_in_other(p: Vector2, own: PackedVector2Array, bands: Array[PackedVector2Array]) -> bool:
	for r: PackedVector2Array in bands:
		if r == own:
			continue
		var g := Geometry2D.offset_polygon(r, 0.1, Geometry2D.JOIN_MITER)
		if not g.is_empty() and Geometry2D.is_point_in_polygon(p, g[0]):
			return true
	return false


## The cheek's top at plan point p of a quay band's end edge (outwards o): the ground 0.4 m beyond it (over a
## sunken floor's paving there: the plaza's) or 0.12 m over the band's row top at p, whichever is higher.
func _pw_cheek_top(sk: Dictionary, p: Vector2, o: Vector2) -> float:
	var q := p + o * 0.45
	var g: float = map.terrain_height(q.x, q.y)
	if map.sunk_floor(q.x, q.y) < INF:
		g += PW_PAVE_LIFT
	var a: Vector2 = sk["a"]
	var ab: Vector2 = (sk["b"] as Vector2) - a
	var reach := ab.length()
	var s := (p - a).dot(ab / reach)
	var n := int(sk["rows"])
	var row := float(sk["hb"])
	if s < reach:
		row = lerpf(float(sk["ha"]), float(sk["hb"]), float(clampi(floori(s / (reach / n)), 0, n - 1)) / n)
	return maxf(g, row) + 0.12


## The planter garden: a checker of 2.4 m cells, each a concrete block (some seat-high, some knee-high),
## a low planted box or open paving, seeded.
func _pw_garden() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026_12_11
	_mode = M_STONE
	for j in PW_GARDEN_N.y:
		for i in PW_GARDEN_N.x:
			var u0 := PW_GARDEN_AT.x + i * PW_GARDEN_CELL + 0.15
			var v0 := PW_GARDEN_AT.y + j * PW_GARDEN_CELL + 0.15
			var u1 := u0 + PW_GARDEN_CELL - 0.3
			var v1 := v0 + PW_GARDEN_CELL - 0.3
			var cell := PackedVector2Array([_pw(u0, v0), _pw(u1, v0), _pw(u1, v1), _pw(u0, v1)])
			var g := _ground_under(cell)
			var r := rng.randf()
			if (i + j) % 2 == 0:
				var h := 0.9 if r < 0.25 else 0.45
				_prism(cell, g - 0.1, g + h, PW_CONCRETE, PW_CONCRETE.lightened(0.06))
			elif r < 0.75:
				_prism(cell, g - 0.1, g + 0.3, PW_CONCRETE.darkened(0.05), PW_GREEN[rng.randi() % PW_GREEN.size()])


## The plaza's dressing: the ship masts, the sail lamps, the rust poles, the boulders and the LED dots.
func _pw_dress(floor_y: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1611
	for m: Array in PW_MASTS:
		var c := _pw(float(m[0]), float(m[1]))
		var h := float(m[2])
		var y: float = map.terrain_height(c.x, c.y)
		_mode = M_STONE
		_prism(_square(c, 0.5), y - 0.1, y + 0.3, PW_STONE, PW_STONE.lightened(0.1))
		var lean := c + PW_V * 0.5
		var top := Vector3(lean.x, y + h, lean.y)
		_beam(Vector3(c.x, y + 0.3, c.y), top, 0.3, PW_MAST)
		for yard: Array in [[0.62, 2.8], [0.85, 1.7]]:
			var yc := Vector3(c.x, y, c.y).lerp(top, float(yard[0]))
			var half := Vector3(PW_U.x, 0.0, PW_U.y) * float(yard[1])
			_beam(yc - half, yc + half, 0.16, PW_MAST)
		# The rigging: thin cables from the top to the ground, to both sides and inland.
		for gnd: Vector2 in [c + PW_U * 4.0, c - PW_U * 4.0, c - PW_V * 3.5 + PW_U * 1.5]:
			_beam(top, Vector3(gnd.x, y + 0.05, gnd.y), 0.035, PW_RAIL, false)
	for sl: Array in PW_SAILS:
		var c := _pw(float(sl[0]), float(sl[1]))
		var y: float = map.terrain_height(c.x, c.y)
		_mode = M_STONE
		_beam(Vector3(c.x, y - 0.1, c.y), Vector3(c.x, y + 9.0, c.y), 0.16, PW_POLE)
		var tip := c + PW_V * 1.5
		_mode = M_LAMP
		_bbc_tri(Vector3(c.x, y + 8.8, c.y), Vector3(c.x, y + 5.6, c.y), Vector3(tip.x, y + 6.4, tip.y), PW_SAIL)
	for pl: Array in PW_POLES:
		var c := _pw(float(pl[0]), float(pl[1]))
		var y: float = map.terrain_height(c.x, c.y)
		_mode = M_STONE
		_beam(Vector3(c.x, y - 0.1, c.y), Vector3(c.x, y + 7.0, c.y), 0.2, PW_RUST)
		_beam(Vector3(c.x, y + 4.6, c.y), Vector3(c.x, y + 4.9, c.y), 0.3, PW_POLE)
		var head := c + PW_V * 0.45
		_mode = M_LAMP
		_prism(_square(head, 0.14), y + 6.4, y + 6.75, Color("#ffd27a"), PW_POLE, M_LAMP, M_STONE)
	_mode = M_STONE
	for st: Array in PW_STONES:
		var c := _pw(float(st[0]), float(st[1]))
		for k in int(st[2]):
			var q := c + PW_U * rng.randf_range(-2.0, 2.0) + PW_V * rng.randf_range(-0.8, 0.8)
			var r := rng.randf_range(0.35, 0.55)
			var y: float = map.terrain_height(q.x, q.y)
			var col: Color = PW_STONE.lightened(rng.randf_range(-0.08, 0.1))
			_prism(_circle(q, r, 7), y - 0.1, y + rng.randf_range(0.35, 0.55), col, col.lightened(0.08))
	# LED dots in the lower plaza's paving (lit at night: F's dusk photos show dozens).
	_mode = M_LAMP
	for k in 36:
		var u := rng.randf_range(-28.0, 46.0)
		var v := rng.randf_range(-4.0, 12.0)
		var q := _pw(u, v)
		if map.sunk_floor(q.x, q.y) > floor_y + 0.05:
			continue
		var y: float = map.terrain_height(q.x, q.y) + PW_PAVE_LIFT + 0.04
		var dot := PackedVector2Array([q - PW_U * 0.3 - PW_V * 0.07, q + PW_U * 0.3 - PW_V * 0.07, q + PW_U * 0.3 + PW_V * 0.07,
				q - PW_U * 0.3 + PW_V * 0.07])
		_cap_piece(dot, y, PW_LED)
	_mode = M_STONE


# --- The boulevard from Most Świętokrzyski to the railway bridge (F, 2026-12-23) -------------------

## Spec docs/landmarks/specs/bulwar_syrenka.md, truth map docs/areas/bulwar_syrenka.md (GUGiK's current orthophoto
## and 1 m terrain, Mapillary panoramas of 2025-12 and 2026-08, all in refs/bulwar_syrenka: the 3D Tiles there
## are older than the 2019 rebuild). The ground is map_builder.gd's SUNKEN `bs_*`, the paving, lawns and the
## river's edge tools/bulwar_syrenka_ground.py's. This site draws what stands on them, in the city's one surface:
## the seat rows, the river wall with its railing, the terrace by the water station with its stair and ramp, the
## plaza's masts, bench and light slits, the skate spot with the neon under the bridge, and two moored barges.
## The four bar cabins on the lawn are their own site (`bulwar_syrenka_bary`), on OSM's outlines.
const BS_BOX := [Vector2(536.9, -767.0), Vector2(640.0, -640.0), Vector2(716.0, -536.0), Vector2(780.6, -446.0), Vector2(790.6, -451.6),
	Vector2(516.0, -731.0), Vector2(706.0, -608.0)]
## The two banks' frames: W along the river wall from under the bridge, S along the long steps' top; the second
## axis of each points into the river.
const BS_W_O := Vector2(536.45, -767.64)
const BS_W_U := Vector2(0.6564, 0.7545)
const BS_W_N := Vector2(0.7545, -0.6564)
const BS_S_O := Vector2(656.0, -616.5)
const BS_S_U := Vector2(0.5899, 0.8075)
const BS_S_N := Vector2(0.8075, -0.5899)
const BS_LIFT := 0.16                     # floors over the ground layers and the footways (as PW_PAVE_LIFT)
const BS_LOW := -20.3                     # the walkway and the terrace (SUNKEN `bs_w_walk`, `bs_m_terrace`)
const BS_TOP := -16.86                    # the walls' coping, a kerb over the plaza
const BS_WALL := Color("#cdc9bf")
const BS_FLOOR := Color("#bdbab2")
const BS_RAIL := Color("#7b8086")
const BS_SLIT := Color("#ffe6b8")
const BS_BENCH := Color("#4b4d52")
## The walls, each point [x, z, the coping's height]: the river wall down to the terrace stair, the terrace's back
## wall with the ramp's inner side, the ramp's outer wall up to the plaza and round to the long steps' top.
const BS_WALLS := [
	[[536.45, -767.64, BS_TOP], [602.0, -692.3, BS_TOP], [606.27, -687.4, -19.3]],
	[[599.9, -690.5, BS_TOP], [606.1, -683.0, BS_TOP], [609.0, -679.4, BS_TOP], [610.9, -680.9, BS_TOP], [614.4, -676.6, BS_TOP],
		[618.5, -671.6, BS_TOP], [616.6, -670.1, BS_TOP], [641.5, -639.6, BS_TOP]],
	[[618.9, -670.7, -19.6], [642.9, -640.8, BS_TOP], [646.2, -636.4, BS_TOP], [643.4, -633.7, BS_TOP]],
]
## The plaza's rust-steel masts [x, z, height], a flood lamp on each; hammock beams run between their feet.
const BS_MASTS := [[567.6, -708.2, 10.5], [572.9, -710.6, 12.0], [583.4, -703.2, 11.0], [579.6, -694.4, 12.0]]
const BS_MAST := Color("#7a4a31")
const BS_NEON := [Color("#20e0a0"), Color("#e03cd8"), Color("#3a6cff"), Color("#20c8e8")]
const BS_MURAL := [Color("#e8e4da"), Color("#4f8f8a"), Color("#d9783c"), Color("#5a5f86"), Color("#c94f58"), Color("#e2c14e")]
## The bar cabins: a point in each OSM outline, the wall colour.
const BS_BARS := [[Vector2(678.3, -567.3), Color("#b8462f")], [Vector2(686.2, -550.8), Color("#c9682f")],
	[Vector2(704.0, -540.4), Color("#a83f2c")], [Vector2(704.2, -531.8), Color("#8f3a2d")]]
## Their timber decks, and the string lights' posts round each (a line of bulbs from post to post).
const BS_DECKS := [
	[Vector2(669.8, -569.2), Vector2(679.5, -577.6), Vector2(688.0, -566.0), Vector2(683.4, -563.0), Vector2(685.2, -558.4),
		Vector2(679.6, -554.4), Vector2(671.8, -563.6)],
	[Vector2(680.8, -553.6), Vector2(686.6, -557.2), Vector2(694.6, -552.2), Vector2(692.4, -546.2), Vector2(697.6, -543.6),
		Vector2(709.4, -547.0), Vector2(709.8, -530.6), Vector2(703.2, -526.6), Vector2(694.0, -537.4)]]
const BS_TIMBER := Color("#a98763")
const BS_BULB := Color("#ffd58a")
const BS_PARASOLS := [Color("#f1efe8"), Color("#e2b93c"), Color("#3f9a86"), Color("#c8503c")]


static func _bs_w(s: float, o: float) -> Vector2:
	return BS_W_O + BS_W_U * s + BS_W_N * o


static func _bs_s(s: float, o: float) -> Vector2:
	return BS_S_O + BS_S_U * s + BS_S_N * o


func _find_bulwar_syrenka() -> void:
	if map._sunk.is_empty():
		return
	var zone: Array = []
	for a: Vector2 in BS_BOX:
		zone.append(PackedVector2Array([a, a + Vector2(0.2, 0), a + Vector2(0.2, 0.2), a + Vector2(0, 0.2)]))
	_add_site("bulwar_syrenka", zone)
	var bars: Array = []
	for b: Array in BS_BARS:
		var ring := _outline_at(b[0])
		if ring.size() >= 3:
			bars.append(ring)
	if bars.size() == BS_BARS.size():
		_add_site("bulwar_syrenka_bary", bars)


func _build_bulwar_syrenka(_site: Dictionary) -> void:
	var own: Dictionary = {}
	for sk: Dictionary in map._sunk:
		if str(sk.get("site", "")) == "bulwar_syrenka":
			own[str(sk["key"])] = sk
	if not own.has("bs_s_rows"):
		return
	_no_roof = true
	_mode = M_STONE
	var cuts := schodki_cuts()
	var rows: Array[PackedVector2Array] = []
	for key: String in ["bs_w_rows", "bs_m_rows", "bs_s_rows"]:
		_schodki_band(own[key], cuts)
		rows.append((own[key] as Dictionary)["ring"])
	for key: String in ["bs_w_rows", "bs_m_rows", "bs_s_rows"]:
		_pw_cheeks(own[key], rows)
	# The walkway and the terrace, their quay face down into the river.
	for key: String in ["bs_w_walk", "bs_m_terrace"]:
		for piece in _schodki_minus((own[key] as Dictionary)["ring"], [rows[1]] as Array[PackedVector2Array]):
			_schodki_slab(piece, -23.3 if key == "bs_m_terrace" else BS_LOW - 0.3, BS_LOW + BS_LIFT, BS_WALL, BS_FLOOR)
	_pw_stair(own["bs_m_stair"])
	_bs_ramp(own["bs_m_ramp"])
	for w in BS_WALLS.size():
		_bs_wall(BS_WALLS[w], 0.023 * w)
	# Steps and a foot ramp, too narrow for a car, which could get down them and not back up (play test, 2026-12-23).
	_bs_bollards(Vector2(599.3, -691.0), Vector2(601.6, -692.9))
	_bs_bollards(Vector2(641.0, -639.0), Vector2(643.0, -633.6))
	# The long steps' two ends are raised cheeks, and the terrace stands over the green bank: a car stops at both.
	for e: Array in [[Vector2(643.44, -633.7), Vector2(652.88, -640.6), -1.0], [Vector2(782.0, -444.0), Vector2(791.45, -450.9), 1.0]]:
		for off: float in [0.0, PW_CHEEK_OUT]:
			_bs_face(e[0] + BS_S_U * off * float(e[2]), e[1] + BS_S_U * off * float(e[2]), BS_LOW - 1.0, -16.3, BS_LOW + 0.8)
	_bs_face(Vector2(638.6, -654.2), Vector2(652.88, -640.6), -24.0, BS_LOW, BS_LOW)
	_bs_face(Vector2(638.6, -654.2), Vector2(641.5, -656.6), -24.0, BS_LOW, BS_LOW)
	# The rows' bridge end, over the lower quay there.
	_bs_face(Vector2(537.67, -768.7), Vector2(544.7, -770.9), -24.0, BS_LOW, -21.5)
	_bs_face(Vector2(537.67, -768.7) - BS_W_U * PW_CHEEK_OUT, Vector2(544.7, -770.9) - BS_W_U * PW_CHEEK_OUT, -24.0, BS_LOW + 0.1, -21.4)
	# Nor up the steps' foot from the bank below them (down is open: the last row's lip is lower than the car's floor).
	_bs_face(Vector2(652.88, -640.6), Vector2(791.45, -450.9), -24.0, BS_LOW + 0.2, BS_LOW + 0.2)
	_bs_plaza()
	_bs_stones()
	_bs_underpass()
	_bs_boats()
	_mode = M_STONE
	_no_roof = false


## The ramp's floor: from the terrace up to the plaza, over the sunken ring's slope.
func _bs_ramp(sk: Dictionary) -> void:
	var ring: PackedVector2Array = sk["ring"]
	var n := 8
	for k in n:
		var q: Array[Vector3] = []
		for e: Array in [[0, 3, k], [1, 2, k], [1, 2, k + 1], [0, 3, k + 1]]:
			var p := ring[e[0]].lerp(ring[e[1]], float(e[2]) / n)
			# The ramp's own height: the drawn ground beside it is already the terrace's, 3 m lower.
			q.append(Vector3(p.x, map.sunk_level(sk, p) + BS_LIFT, p.y))
		_quad(q[0], q[1], q[2], q[3], Vector3.UP, BS_FLOOR if k % 2 == 0 else BS_FLOOR.darkened(0.05))


## A concrete wall along `line` ([x, z, top] points) from under the lower floor up to its coping, 0.34 m thick,
## with a dark steel railing on it; the car is stopped at the drop.
func _bs_wall(line: Array, lift: float) -> void:
	for i in line.size() - 1:
		var a := Vector2(line[i][0], line[i][1])
		var b := Vector2(line[i + 1][0], line[i + 1][1])
		# Each piece a hair over the one before: their copings overlap at the corners.
		var ya := float(line[i][2]) + lift + 0.035 * (i % 2)
		var yb := float(line[i + 1][2]) + lift + 0.035 * (i % 2)
		var d := (b - a).normalized()
		var o := Vector2(-d.y, d.x) * 0.17
		var y0 := BS_LOW - 0.4
		a -= d * 0.17
		b += d * 0.17
		for sd: float in [-1.0, 1.0]:
			var p := a + o * sd
			var q := b + o * sd
			_quad(Vector3(p.x, y0, p.y), Vector3(q.x, y0, q.y), Vector3(q.x, yb, q.y), Vector3(p.x, ya, p.y),
					Vector3(o.x * sd, 0.0, o.y * sd).normalized(), BS_WALL)
		_quad(Vector3(a.x + o.x, ya, a.y + o.y), Vector3(b.x + o.x, yb, b.y + o.y), Vector3(b.x - o.x, yb, b.y - o.y),
				Vector3(a.x - o.x, ya, a.y - o.y), Vector3.UP, SCHODKI_COPING)
		for e: Array in [[a, ya, -1.0], [b, yb, 1.0]]:
			var c: Vector2 = e[0]
			_quad(Vector3(c.x + o.x, y0, c.y + o.y), Vector3(c.x - o.x, y0, c.y - o.y), Vector3(c.x - o.x, e[1], c.y - o.y),
					Vector3(c.x + o.x, e[1], c.y + o.y), Vector3(d.x, 0.0, d.y) * float(e[2]), BS_WALL)
		var posts := maxi(1, roundi(a.distance_to(b) / 2.4))
		for k in posts + 1:
			var t := float(k) / posts
			var q := a.lerp(b, t)
			var y := lerpf(ya, yb, t)
			_beam(Vector3(q.x, y - 0.06, q.y), Vector3(q.x, y + 0.95, q.y), 0.06, BS_RAIL, false)
		for h: float in [0.5, 0.95]:
			_beam(Vector3(a.x, ya + h, a.y), Vector3(b.x, yb + h, b.y), 0.06, BS_RAIL, false)
		map._solid(&"landmark", [Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, yb + 1.0, b.y),
				Vector3(a.x, y0, a.y), Vector3(b.x, yb + 1.0, b.y), Vector3(a.x, ya + 1.0, a.y)], _r2)


static func _bs_xz(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


## A row of steel posts from `a` to `b` that people walk through and a car can't.
func _bs_bollards(a: Vector2, b: Vector2) -> void:
	var n := maxi(1, ceili(a.distance_to(b) / 1.4))
	for k in n + 1:
		var p := a.lerp(b, float(k) / n)
		var y: float = map.terrain_height(p.x, p.y)
		_prism(_circle(p, 0.1, 6), y - 0.1, y + 0.9, BS_RAIL, BS_WALL)
	_bs_stop(a, b, 0.9)


## Car collision along the plan line `a`-`b`, `h` m over the ground.
func _bs_stop(a: Vector2, b: Vector2, h: float) -> void:
	var y: float = minf(map.terrain_height(a.x, a.y), map.terrain_height(b.x, b.y))
	var a0 := Vector3(a.x, y - 0.5, a.y)
	var b0 := Vector3(b.x, y - 0.5, b.y)
	var up := Vector3.UP * (h + 0.5)
	map._solid(&"landmark", [a0, b0, b0 + up, a0, b0 + up, a0 + up], _r2)


## Car collision round a drawn thing standing on plan ring `ring`, from y0 to y1 (absolute).
func _bs_solid(ring: PackedVector2Array, y0: float, y1: float) -> void:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		_bs_face(a, b, y0, y1, y1)


## One upright collision face along `a`-`b` from y0 up to ya at `a` and yb at `b`.
func _bs_face(a: Vector2, b: Vector2, y0: float, ya: float, yb: float) -> void:
	var a0 := Vector3(a.x, y0, a.y)
	var b0 := Vector3(b.x, y0, b.y)
	var a1 := Vector3(a.x, ya, a.y)
	var b1 := Vector3(b.x, yb, b.y)
	map._solid(&"landmark", [a0, b0, b1, a0, b1, a1], _r2)


## The plaza's dressing: the masts with their floods and hammocks, the dark U-shaped bench, the slanted light bars
## set in the grey slab before the Syrenka's wall.
func _bs_plaza() -> void:
	var feet: Array[Vector3] = []
	for m: Array in BS_MASTS:
		var y: float = map.terrain_height(m[0], m[1])
		var foot := Vector3(m[0], y - 0.1, m[1])
		var top := foot + Vector3(0.0, float(m[2]), 0.0) + Vector3(BS_W_N.x, 0.0, BS_W_N.y) * 0.7
		feet.append(foot)
		_beam(foot, top, 0.26, BS_MAST)
		var arm := top + Vector3(BS_W_N.x, 0.0, BS_W_N.y) * 0.9
		_beam(top, arm, 0.12, BS_RAIL, false)
		_prism(_square(Vector2(arm.x, arm.z), 0.3), arm.y - 0.2, arm.y + 0.09, Color("#fff0c8") if feet.size() % 2 == 0 else Color("#b9f7c4"), BS_RAIL, M_LAMP, M_STONE)
	# Two separate frames (masts 0-1 and 2-3), and a short arm off each of two masts another way.
	for arm: Array in [[1, Vector2(2.6, 1.5), 3.4], [2, Vector2(-0.8, -3.2), 3.0]]:
		var from: Vector3 = feet[arm[0]] + Vector3.UP * float(arm[2])
		var out: Vector2 = arm[1]
		_beam(from, from + Vector3(out.x, -0.5, out.y), 0.12, BS_MAST, false)
	for i: int in [0, 2]:
		var a := feet[i] + Vector3.UP * 2.3
		var b := feet[i + 1] + Vector3.UP * 2.3
		_beam(a, b, 0.12, BS_MAST, false)
		_bs_stop(_bs_xz(a), _bs_xz(b), 1.4)
		# Two hammocks a side: a sagging cloth on its ropes.
		for t: float in [0.27, 0.68]:
			var span := 1.7 / a.distance_to(b)
			var p := a.lerp(b, t - span * 0.5) + Vector3.DOWN * 1.15
			var q := a.lerp(b, t + span * 0.5) + Vector3.DOWN * 1.15
			var m := (p + q) * 0.5 + Vector3.DOWN * 0.3
			var cloth := Color("#e9e4d6") if t < 0.5 else Color("#d98b45")
			_beam(p, m, 0.34, cloth, false)
			_beam(m, q, 0.34, cloth, false)
			_beam(p, a.lerp(b, t - span), 0.04, BS_RAIL, false)
			_beam(q, a.lerp(b, t + span), 0.04, BS_RAIL, false)
	var bench := [Vector2(561.0, -723.6), Vector2(566.0, -716.8), Vector2(561.8, -712.9), Vector2(558.6, -716.6)]
	for i in 3:
		var a: Vector2 = bench[i]
		var b: Vector2 = bench[i + 1]
		var d := (b - a).normalized() * 0.95
		var o := Vector2(-d.y, d.x)
		var g: float = map.terrain_height(a.x, a.y)
		_prism(PackedVector2Array([a - d - o, b + d - o, b + d + o, a - d + o]), g - 0.1, g + 0.5 + i * 0.01, BS_BENCH, BS_BENCH.lightened(0.12))
		_bs_solid(PackedVector2Array([a - d - o, b + d - o, b + d + o, a - d + o]), g - 0.5, g + 0.5)
	_bs_stair()
	var fwd := POWISLE_SYRENKA_FWD
	var side := Vector2(-fwd.y, fwd.x)
	var c := POWISLE_SYRENKA + fwd * 11.5
	var y: float = map.terrain_height(c.x, c.y) + 0.13
	_mode = M_LAMP
	for k in 10:
		var q := c + fwd * (-4.8 + 3.2 * (k % 4)) + side * (-4.9 + 3.3 * float(k / 4) + 1.1 * (k % 4))
		var e := (fwd * 0.5 + side * 0.86) * 0.75
		var w := Vector2(-e.y, e.x) * 0.14
		_cap_piece(PackedVector2Array([q - e - w, q + e - w, q + e + w, q - e + w]), y + 0.03, BS_SLIT)
	_mode = M_STONE


## Pale stones along the green bank's foot, sizes and gaps from a fixed series.
func _bs_stones() -> void:
	for i in 78:
		var t := (i + 0.5 * sin(i * 2.4)) / 78.0
		var c := Vector2(664.6, -640.4).lerp(Vector2(796.0, -454.6), t) + BS_S_N * (0.45 * sin(i * 5.1) - 1.7)
		var r := 0.45 + 0.3 * absf(sin(i * 1.7))
		var g: float = map.terrain_height(c.x, c.y)
		_bs_solid(_circle(c, r, 5), g - 0.6, g + 0.2 + 0.22 * r)
		_prism(_circle(c, r, 5), g - 0.3, g + 0.2 + 0.22 * r, Color("#a8a294").darkened(0.12 * absf(sin(i * 3.3))), Color("#c4beb0"))


## The wide stone stair from the upper level down to the plaza, between the bridge and OSM's narrow flight 556
## (OSM has no line for it): treads over the grid's slope, from its foot to where the ground levels off.
func _bs_stair() -> void:
	var b0 := Vector2(522.5, -727.0)
	var b1 := Vector2(535.3, -709.8)
	var back := Vector2(-0.802, 0.597)
	var depth := 9.6
	var n := 18
	var y0: float = map.terrain_height((b0.x + b1.x) * 0.5, (b0.y + b1.y) * 0.5)
	var t0 := b0 + back * depth
	var t1 := b1 + back * depth
	var y1: float = maxf(map.terrain_height(t0.x, t0.y), map.terrain_height(t1.x, t1.y)) + 0.1
	for k in n:
		var p := b0 + back * (depth * k / n)
		var q := b1 + back * (depth * k / n)
		var w := back * (depth / n)
		var top := lerpf(y0, y1, float(k + 1) / n)
		_schodki_slab(PackedVector2Array([p, q, q + w, p + w]), y0 - 0.4, top, SCHODKI_RISER.darkened(0.08), SCHODKI_SEAT)
	# No car on it: its treads stand over the grid's slope. Posts along the top, its own foot and sides below.
	_bs_bollards(t0 + back * 0.5, t1 + back * 0.5)
	_bs_face(b0, b1, y0 - 0.5, y0 + 1.0, y0 + 1.0)
	_bs_face(b0, t0 + back * 0.5, y0 - 0.5, y0 + 1.0, y1 + 0.9)
	_bs_face(b1, t1 + back * 0.5, y0 - 0.5, y0 + 1.0, y1 + 0.9)


## Under the bridge: the mural wall at the skate spot's back, neon tubes along its top, concrete ledges, and the
## pale stone blocks between it and the promenade.
func _bs_underpass() -> void:
	var a := Vector2(522.4, -727.4)
	var b := Vector2(507.4, -744.6)
	var d := (b - a).normalized()
	var river := BS_W_N
	var n := 11
	var g := INF
	for k in n + 1:
		var q := a.lerp(b, float(k) / n)
		g = minf(g, map.terrain_height(q.x, q.y))
	for k in n:
		var p := a.lerp(b, float(k) / n)
		var q := a.lerp(b, float(k + 1) / n)
		_schodki_slab(PackedVector2Array([p, q, q - river * 0.4, p - river * 0.4]), g - 0.3, g + 3.3, BS_MURAL[(k * 5 + 1) % BS_MURAL.size()], BS_WALL)
		_mode = M_NIGHT_LAMP
		_beam(Vector3(p.x + river.x * 0.12, g + 3.45, p.y + river.y * 0.12), Vector3(q.x + river.x * 0.12, g + 3.45, q.y + river.y * 0.12), 0.2,
				BS_NEON[(k / 3) % BS_NEON.size()], false, M_NIGHT_LAMP)
		_mode = M_STONE
	_bs_stop(a, b, 3.3)
	for l: Array in [[3.0, 5.0, 8.0, 0.35], [6.5, 11.0, 6.0, 0.5], [10.0, 3.5, 5.0, 0.3]]:
		var c := a + d * float(l[1]) + river * float(l[0])
		var h: float = map.terrain_height(c.x, c.y)
		var ledge := PackedVector2Array([c, c + d * float(l[2]), c + d * float(l[2]) + river * 0.9, c + river * 0.9])
		_prism(ledge, h - 0.3, h + float(l[3]), BS_WALL, BS_FLOOR)
		_bs_solid(ledge, h - 0.5, h + float(l[3]))
	for k in 8:
		var c := a + d * (1.5 + 2.6 * k) + river * 13.0
		var h: float = map.terrain_height(c.x, c.y)
		var block := PackedVector2Array([c, c + d * 1.9, c + d * 1.9 + river * 0.8, c + river * 0.8])
		_prism(block, h - 0.2, h + 0.5, SCHODKI_COPING, SCHODKI_COPING.lightened(0.05))
		_bs_solid(block, h - 0.5, h + 0.5)


## A pointed parasol or tent roof: a square of half size r at y, its peak h higher (its top only: a second,
## down-facing sheet in the same place threw its shadow on the first).
func _bs_tent(c: Vector2, along: Vector2, r: float, y: float, h: float, col: Color) -> void:
	var o := Vector2(-along.y, along.x)
	var ring := [c - along * r - o * r, c + along * r - o * r, c + along * r + o * r, c - along * r + o * r]
	for i in 4:
		var p: Vector2 = ring[i]
		var q: Vector2 = ring[(i + 1) % 4]
		var out := (p + q) * 0.5 - c
		var n := Vector3(out.x * h / (r * r), 1.0, out.y * h / (r * r)).normalized()
		_tri(Vector3(p.x, y, p.y), Vector3(q.x, y, q.y), Vector3(c.x, y + h, c.y), n, col if i % 2 == 0 else col.darkened(0.08),
				Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


## A moored hull: `c` its middle, `along` its length, half sizes, freeboard `up` over the river, a pale rail.
func _bs_hull(c: Vector2, along: Vector2, hu: float, hv: float, up: float, hull: Color, deck: Color) -> void:
	_o = c
	_a = along
	_b = Vector2(-along.y, along.x)
	_lbox(0.0, 0.0, hu, hv, -23.6, -23.1 + up, hull, M_STONE, deck)
	_bs_solid(_rect(0.0, 0.0, hu, hv), -24.0, -22.2 + up)
	for sd: float in [-1.0, 1.0]:
		_lbox(0.0, sd * (hv - 0.08), hu, 0.05, -22.3 + up, -22.2 + up, Color("#e6e6e2"), M_STONE)
		_lbox(sd * (hu - 0.08), 0.0, 0.05, hv, -22.3 + up, -22.2 + up, Color("#e6e6e2"), M_STONE)


## A railed gangway from the quay at `a` to a deck at `b`.
func _bs_gangway(a: Vector2, ya: float, b: Vector2, yb: float) -> void:
	var p := Vector3(a.x, ya, a.y)
	var q := Vector3(b.x, yb, b.y)
	var o := Vector3(p.z - q.z, 0.0, q.x - p.x).normalized() * 0.7
	_beam(p, q, 0.14, BS_RAIL, false)
	for sd: float in [-1.0, 1.0]:
		_bs_face(a + _bs_xz(o) * sd, b + _bs_xz(o) * sd, -24.0, ya + 1.0, yb + 1.0)
	_bs_face(a - _bs_xz(o), a + _bs_xz(o), -24.0, ya + 1.0, ya + 1.0)
	_quad(p - o + Vector3.UP * 0.12, q - o + Vector3.UP * 0.12, q + o + Vector3.UP * 0.12, p + o + Vector3.UP * 0.12, Vector3.UP, Color("#8d9396"))
	for sd: float in [-1.0, 1.0]:
		_beam(p + o * sd + Vector3.UP, q + o * sd + Vector3.UP, 0.07, Color("#d8dad8"), false)
		for k in 4:
			var m := (p + o * sd).lerp(q + o * sd, k / 3.0)
			_beam(m, m + Vector3.UP, 0.05, Color("#d8dad8"), false)


## The barge the orthophoto shows and OSM doesn't: the white tent barge by the long steps with its working hull
## outside it; the gangways, and small boats beside the bar barges (BBC_BARGES `barka_kalmar`, Kaskada).
func _bs_boats() -> void:
	_mode = M_STONE
	var white := Color("#efede6")
	_bs_hull(_bs_s(33.8, 32.6), BS_S_U, 10.0, 2.5, 1.0, Color("#d8d6cd"), Color("#cfc7b2"))
	_lbox(-5.5, 0.0, 3.0, 1.9, -22.1, -19.9, white, M_STONE, white)
	_bs_hull(_bs_s(33.8, 24.3), BS_S_U, 9.8, 5.3, 1.1, white, Color("#c9b28e"))
	_lbox(-1.4, 0.0, 7.6, 4.2, -22.0, -20.0, Color("#ffd9a0"), M_PAVILION, Color(0, 0, 0, 0))
	for i in 3:
		for j in 2:
			_bs_tent(_w(-6.2 + 5.1 * i, -2.55 + 5.1 * j), BS_S_U, 2.5, -20.1, 2.6 if i == 1 else 2.0, white)
	_bs_gangway(Vector2(679.9, -598.3), BS_LOW + 0.1, _bs_s(29.0, 19.6), -21.9)
	_bs_gangway(Vector2(688.4, -586.8), BS_LOW + 0.1, _bs_s(41.6, 19.6), -21.9)
	_bs_gangway(Vector2(604.8, -698.4), -21.9, _bs_w(97.0, 11.0), -22.1)
	for bt: Array in [[_bs_w(83.0, 23.2), BS_W_U, 2.9, Color("#3c5a78")], [_bs_w(101.0, 23.0), BS_W_U, 2.4, Color("#8a5a3a")],
			[_bs_s(94.0, 26.0), BS_S_U, 6.4, Color("#dfe0da")], [_bs_s(93.0, 21.8), BS_S_U, 2.6, Color("#2f5d57")]]:
		_bs_boat(bt[0], bt[1], bt[2], bt[3])


## A small moored boat: a pointed hull, a light deck and a low cabin.
func _bs_boat(c: Vector2, along: Vector2, hu: float, col: Color) -> void:
	_o = c
	_a = along
	_b = Vector2(-along.y, along.x)
	var hv := hu * 0.34
	_prism(_lpoly([[-hu, -hv * 0.8], [hu * 0.45, -hv], [hu, 0.0], [hu * 0.45, hv], [-hu, hv * 0.8]]), -23.5, -22.6, col, Color("#d9d2c2"))
	_bs_solid(_rect(0.0, 0.0, hu, hv), -24.0, -22.0)
	_lbox(-hu * 0.2, 0.0, hu * 0.36, hv * 0.62, -22.6, -21.9, Color("#e8e8e4"), M_STONE)


## The bars on the lawn: low red and orange cabins with grey gable roofs and a lit hatch, timber decks round them,
## tables under parasols, and strings of warm bulbs from post to post over it all.
func _build_bulwar_syrenka_bary(site: Dictionary) -> void:
	_no_roof = true
	_mode = M_STONE
	for deck: Array in BS_DECKS:
		var poly := PackedVector2Array(deck)
		var g := -INF
		for q in poly:
			g = maxf(g, map.terrain_height(q.x, q.y))
		_schodki_slab(poly, g - 0.8, g + 0.2, BS_TIMBER.darkened(0.25), BS_TIMBER)
		# The lawn falls away under a deck: its high edges stop a car, its low ones are a kerb to ride over.
		for i in poly.size():
			var p := poly[i]
			var q := poly[(i + 1) % poly.size()]
			if minf(map.terrain_height(p.x, p.y), map.terrain_height(q.x, q.y)) < g - 0.12:
				_bs_face(p, q, g - 0.8, g + 0.2, g + 0.2)
	var zone: Array = site["zone"]
	for i in zone.size():
		var f := _barge_frame(zone[i])
		_o = f[0]
		_a = f[1]
		_b = f[2]
		var hu := float(f[3])
		var hv := float(f[4])
		var g: float = map.terrain_height(_o.x, _o.y) + 0.2
		var col: Color = BS_BARS[i][1]
		_lbox(0.0, 0.0, hu, hv, g - 0.9, g + 2.6, col, M_STONE, Color(0, 0, 0, 0))
		var ridge := g + 3.9
		for sd: float in [-1.0, 1.0]:
			var e0 := _w(-hu - 0.35, sd * (hv + 0.4))
			var e1 := _w(hu + 0.35, sd * (hv + 0.4))
			var r0 := _w(-hu - 0.35, 0.0)
			var r1 := _w(hu + 0.35, 0.0)
			var up := (Vector3(_b.x, 0.0, _b.y) * sd * 1.3 + Vector3.UP * hv).normalized()
			_quad(Vector3(e0.x, g + 2.5, e0.y), Vector3(e1.x, g + 2.5, e1.y), Vector3(r1.x, ridge, r1.y), Vector3(r0.x, ridge, r0.y), up, Color("#6f757a"))
			_quad(Vector3(e0.x, g + 2.4, e0.y), Vector3(e1.x, g + 2.4, e1.y), Vector3(r1.x, ridge - 0.1, r1.y), Vector3(r0.x, ridge - 0.1, r0.y), -up, Color("#51565a"))
			var w0 := _w(sd * hu, -hv)
			var w1 := _w(sd * hu, hv)
			var w2 := _w(sd * hu, 0.0)
			_bbc_tri(Vector3(w0.x, g + 2.6, w0.y), Vector3(w1.x, g + 2.6, w1.y), Vector3(w2.x, ridge - 0.12, w2.y), col.lightened(0.06))
			# The lit serving hatch, a dark counter under it.
			_lbox(0.0, sd * (hv + 0.03), hu * 0.55, 0.05, g + 1.05, g + 2.1, Color("#ffd08a"), M_PAVILION)
			_lbox(0.0, sd * (hv + 0.2), hu * 0.6, 0.22, g + 0.9, g + 1.02, Color("#3c2f28"), M_STONE)
		# The drawn cabin, not OSM's outline: two of the outlines have notches a car's nose went into.
		_collide(_rect(0.0, 0.0, hu, hv))
	var k := 0
	for t: Vector2 in [Vector2(680.4, -561.6), Vector2(677.6, -558.8), Vector2(682.6, -558.4), Vector2(674.6, -574.0), Vector2(684.6, -570.6),
			Vector2(690.8, -549.6), Vector2(694.6, -541.2), Vector2(697.6, -538.0), Vector2(698.8, -541.6), Vector2(707.8, -545.4)]:
		_o = t
		_a = BS_S_U
		_b = BS_S_N
		var g: float = map.terrain_height(t.x, t.y) + 0.2
		_lbox(0.0, 0.0, 0.75, 0.4, g + 0.66, g + 0.74, BS_TIMBER.lightened(0.15), M_STONE)
		for sd: float in [-1.0, 1.0]:
			_lbox(0.0, sd * 0.72, 0.75, 0.16, g, g + 0.42, BS_TIMBER.darkened(0.1), M_STONE)
		_lbox(0.0, 0.0, 0.04, 0.04, g, g + 2.6, Color("#e8e6df"), M_STONE)
		_bs_solid(_rect(0.0, 0.0, 0.75, 0.88), g - 0.7, g + 0.75)
		_bs_tent(t, BS_S_U, 1.5, g + 2.2, 0.7, BS_PARASOLS[k % BS_PARASOLS.size()])
		k += 1
	for deck: Array in BS_DECKS:
		for i in deck.size():
			_bs_bulbs(deck[i], deck[(i + 1) % deck.size()])
		_bs_bulbs(deck[0], deck[deck.size() / 2], false)
		_bs_bulbs(deck[1], deck[deck.size() - 2], false)
	_mode = M_STONE
	_no_roof = false


## A post at `a` (not `post`: one stands there already) and a sagging line of warm bulbs to `b`, 4 m up.
func _bs_bulbs(a: Vector2, b: Vector2, post := true) -> void:
	var ga: float = map.terrain_height(a.x, a.y)
	var gb: float = map.terrain_height(b.x, b.y)
	if post:
		_beam(Vector3(a.x, ga, a.y), Vector3(a.x, ga + 4.2, a.y), 0.1, Color("#d8d4c8"), false)
	var n := maxi(2, roundi(a.distance_to(b) / 1.3))
	for i in range(1, n):
		var t := float(i) / n
		var q := a.lerp(b, t)
		var y := lerpf(ga, gb, t) + 4.1 - sin(t * PI) * 0.6
		_prism(_circle(q, 0.13, 4), y - 0.12, y + 0.12, BS_BULB, BS_BULB, M_LAMP, M_LAMP)


# --- Pawilon 512 (Centrum Nauki Kopernik, Bulwary Wiślane; 2026-12-18) ---------------------------

## Spec docs/landmarks/specs/pawilon_512.md (Google 3D Tiles refs/pawilon_512/3dtiles, park-side
## Street View refs/pawilon_512/streetview, Mapillary and Panoramax refs/pawilon_512/photos, night
## refs/pawilon_512/night). The 83.4 m banded rammed-earth riverside pavilion between Kopernik and
## Most Świętokrzyski: six horizontal ochre and red-brown earth courses under a concrete coping cap,
## ten tall dark glass door slots (with stainless clips and pull bars) and one central grey roller
## shutter bay, a flush smooth grey concrete NW end wall with `512 ←`, backlit notice case and steel
## `PAWILON 512` sign, a wide 14-tread dark-timber flight climbing SW beside it, a grassed roof deck
## flush with the park edged by an inland skylight parapet and two vent benches, and the smooth grey
## concrete retaining walls of the upper walkway and SE ramp trench. All in the shared city surface.
const PAV_AT := Vector2(444.0, -817.0)
const PAV_FALLBACK := [
	Vector2(473.0, -783.0), Vector2(414.0, -842.0), Vector2(418.0, -846.0),
	Vector2(420.0, -844.0), Vector2(431.0, -833.0), Vector2(477.0, -787.0),
	Vector2(475.0, -785.0),
]
## Pavilion plan axes: PAV_SE runs NW -> SE along the wall, PAV_NE points outward toward the river.
const PAV_SE := Vector2(0.70710678, 0.70710678)
const PAV_NE := Vector2(0.70710678, -0.70710678)
## Colours sampled from Panoramax and Mapillary daylight frames (refs/pawilon_512/photos/).
const PAV_OCHRE := Color("#b8965f")      # lower ochre rammed-earth course
const PAV_OCHRE_HI := Color("#c09f6b")   # upper ochre rammed-earth course
const PAV_DARK := Color("#744d3d")       # dark red-brown earth bands (foot, middle, broad top)
const PAV_DARK_HI := Color("#6a4536")    # upper layer of the broad top band (horizontal course line)
const PAV_CONCRETE := Color("#a9a8a3")   # smooth grey concrete end wall, parapet, coping, trench walls
const PAV_GLASS := Color("#2c3a3a")      # dark glass door slots (kit_panes)
const PAV_GLASS_WARM := Color("#363a35") # active door slots: dark by day, warm M_PAVILION at night (r >= b)
const PAV_GRASS := Color("#5d7d3f")      # grassed roof deck matching the park lawn
const PAV_TREAD := Color("#5a3d2c")      # dark timber stair treads
const PAV_NOSING := Color("#e0b830")     # yellow anti-slip stair nosings
const PAV_SHUTTER := Color("#7c7e82")    # central grey metal slatted roller shutter bay
const PAV_COVE := Color("#cfe4ff")       # faint cool-white roof edge cove line (M_NIGHT_LAMP)
const PAV_SIGN_LIT := Color("#fff6e4")   # warm-white PAWILON 512 steel sign glow at night
const PAV_CASE_LIT := Color("#dce8ff")   # cool-white backlit poster notice case (pawilon_512_night_1.jpg)
const PAV_STEP_LIT := Color("#f2dcb0")   # warm-white recessed parapet & trench step lights
const PAV_H := 4.45                      # total wall height above promenade (4.25 m earth + 0.20 m cap)
## NE river-face openings counted from pan_8409e139, pan_9a1b8419, pan_f7e6c29e, map_894477759778595,
## map_1826589124993984, map_1135069448460440 and map_887449400385615: [u from SE corner (m), width (m), kind].
## kind: 0 = dark glass slot (kit_panes), 1 = active warm-lit glass door (kit_lobby), 2 = grey roller shutter.
const PAV_OPENINGS := [
	[3.2, 1.8, 1],   # SE pair #1: wide glazed double door (warm-lit in map_2272342883598526)
	[6.9, 1.4, 0],   # SE pair #2
	[13.0, 1.4, 0],  # single slot
	[21.0, 1.5, 0],  # single slot
	[31.2, 1.1, 0],  # central pair: narrow glazed door (SE side)
	[33.4, 1.7, 2],  # central pair: grey horizontal-slatted roller shutter (map_894477759778595)
	[45.4, 1.4, 0],  # single slot
	[56.9, 1.4, 0],  # single slot
	[67.6, 1.4, 0],  # NW pair #1 (pan_9a1b8419)
	[71.4, 1.8, 1],  # NW pair #2 (wide glazed door)
	[81.2, 1.5, 1],  # NW entrance door next to backlit notice case (pan_8409e139)
]


func _find_pawilon_512() -> void:
	var ring := _outline_at(PAV_AT)
	if ring.size() < 3:
		ring = PackedVector2Array(PAV_FALLBACK)
	ring = kit_ccw(ring)
	_add_site("pawilon_512", [ring])
	if not sites.is_empty() and sites[-1]["key"] == "pawilon_512":
		sites[-1]["ring"] = ring


func _build_pawilon_512(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	if ring.size() < 3:
		return
	_walls.clear()
	_caps.clear()
	_no_roof = false
	_mode = M_STONE
	var s_min := INF
	var s_max := -INF
	var t_min := INF
	var t_max := -INF
	for q in ring:
		s_min = minf(s_min, q.dot(PAV_SE))
		s_max = maxf(s_max, q.dot(PAV_SE))
		t_min = minf(t_min, q.dot(PAV_NE))
		t_max = maxf(t_max, q.dot(PAV_NE))
	var nw_i := PAV_SE * s_min + PAV_NE * t_min
	var nw_r := PAV_SE * s_min + PAV_NE * t_max
	var se_i := PAV_SE * s_max + PAV_NE * t_min
	var se_r := PAV_SE * s_max + PAV_NE * t_max
	var pav_len := s_max - s_min
	var pav_dep := t_max - t_min
	var foot_sum := 0.0
	var park_sum := 0.0
	for k in 9:
		var frac := float(k) / 8.0
		var fp := se_r.lerp(nw_r, frac) + PAV_NE * 0.4
		var pp := se_i.lerp(nw_i, frac) - PAV_NE * 6.0
		foot_sum += map.terrain_height(fp.x, fp.y)
		park_sum += map.terrain_height(pp.x, pp.y)
	var foot_avg := foot_sum / 9.0
	var park_avg := park_sum / 9.0
	var roof_y := maxf(park_avg, foot_avg + PAV_H)
	_g = foot_avg
	# Collision along the river face and the two ends only (the promenade stays open): the inland edge is
	# flush with the park's lawn and the roof is a lawn a car may drive onto, so no wall stands there
	# (PR 1688 audit: a closed ring made an invisible wall along the roof's inland edge).
	_collide(PackedVector2Array([nw_i, nw_r, se_r, se_i]), false)
	var st_a := nw_r - PAV_NE * 0.9
	var st_b := nw_i - PAV_NE * 2.4
	_collide(kit_ccw(PackedVector2Array([st_a, st_b, st_b - PAV_SE * 7.5, st_a - PAV_SE * 7.5])))
	var geom := {
		"nw_i": nw_i, "nw_r": nw_r, "se_i": se_i, "se_r": se_r,
		"len": pav_len, "dep": pav_dep, "roof_y": roof_y, "foot": foot_avg,
	}
	_pav_wall(geom)
	_pav_slots(geom)
	_pav_roof(geom)
	_pav_end(geom)
	_pav_flight(geom)
	_pav_trench_walls(geom)
	_mode = M_STONE
	_no_roof = false


## Vertical banded courses between plan points a -> b facing horizontal normal `n`, with the foot
## band following `map.terrain_height` at each end and all upper earth courses kept dead level.
func _pav_courses(a: Vector2, b: Vector2, roof_y: float, n: Vector3) -> void:
	var g0: float = map.terrain_height(a.x, a.y)
	var g1: float = map.terrain_height(b.x, b.y)
	var y1 := roof_y - 3.85
	var y2 := roof_y - 2.80
	var y3 := roof_y - 2.45
	var y4 := roof_y - 1.40
	var y5 := roof_y - 0.80
	var y6 := roof_y - 0.20
	var f0 := minf(g0 - 0.15, y1 - 0.15)
	var f1 := minf(g1 - 0.15, y1 - 0.15)
	_quad(Vector3(a.x, f0, a.y), Vector3(b.x, f1, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y), n, PAV_DARK)
	var bands := [
		[y1, y2, PAV_OCHRE],
		[y2, y3, PAV_DARK],
		[y3, y4, PAV_OCHRE_HI],
		[y4, y5, PAV_DARK],
		[y5, y6, PAV_DARK_HI],
	]
	for bd: Array in bands:
		var ya: float = float(bd[0])
		var yb: float = float(bd[1])
		var col: Color = bd[2]
		_quad(Vector3(a.x, ya, a.y), Vector3(b.x, ya, b.y), Vector3(b.x, yb, b.y), Vector3(a.x, yb, a.y), n, col)


## The banded rammed-earth river wall (per 4 m ground-following piece), concrete coping cap, and
## SE end wrap with its slatted metal service door and plaques.
func _pav_wall(geom: Dictionary) -> void:
	var se_r: Vector2 = geom["se_r"]
	var nw_r: Vector2 = geom["nw_r"]
	var se_i: Vector2 = geom["se_i"]
	var pav_len: float = float(geom["len"])
	var pav_dep: float = float(geom["dep"])
	var roof_y: float = float(geom["roof_y"])
	_mode = M_STONE
	kit_front(se_r, nw_r)
	var n_ne := Vector3(_b.x, 0.0, _b.y)
	var chunks := maxi(1, ceili(pav_len / 4.0))
	for k in chunks:
		var u0 := pav_len * float(k) / float(chunks)
		var u1 := pav_len * float(k + 1) / float(chunks)
		_pav_courses(_w(u0, 0.0), _w(u1, 0.0), roof_y, n_ne)
	# Concrete coping cap along the NE river edge (7 cm proud of the earth courses, 5 cm over the grass).
	_kbox(0.0, pav_len, -0.25, 0.07, roof_y - 0.20, roof_y + 0.05, PAV_CONCRETE)
	# SE end wall: banded earth courses wrap cleanly across the return from the SW parapet to the river corner.
	kit_front(se_i, se_r)
	var n_se := Vector3(_b.x, 0.0, _b.y)
	_pav_courses(_w(0.25, 0.0), _w(pav_dep, 0.0), roof_y, n_se)
	_kbox(0.25, pav_dep - 0.25, -0.25, 0.07, roof_y - 0.20, roof_y + 0.05, PAV_CONCRETE)
	var g_door: float = map.terrain_height(_w(2.1, 0.0).x, _w(2.1, 0.0).y)
	var d_top := minf(g_door + 2.85, roof_y - 1.2)
	_kquad(1.12, 3.08, g_door, d_top + 0.08, 0.03, PAL_IRON)
	_kquad(1.20, 3.00, g_door + 0.04, d_top, 0.06, PAV_SHUTTER.darkened(0.18))
	for k in 5:
		var ly := lerpf(g_door + 0.45, d_top - 0.35, float(k) / 4.0)
		_kquad(1.25, 2.95, ly, ly + 0.06, 0.085, PAL_IRON)
	# Two small dark plaques near the SE river corner (map_887449400385615).
	var g_plq: float = map.terrain_height(_w(4.6, 0.0).x, _w(4.6, 0.0).y)
	_kquad(4.15, 4.50, g_plq + 1.15, g_plq + 1.42, 0.03, PAL_IRON)
	_kquad(4.80, 5.15, g_plq + 1.15, g_plq + 1.42, 0.03, PAL_IRON)


## Ten tall dark glass door slots (stainless patch clips, steel sills and horizontal pull bars) and
## the central grey horizontal-slatted roller shutter bay along the NE river front.
func _pav_slots(geom: Dictionary) -> void:
	var se_r: Vector2 = geom["se_r"]
	var nw_r: Vector2 = geom["nw_r"]
	var pav_len: float = float(geom["len"])
	var roof_y: float = float(geom["roof_y"])
	kit_front(se_r, nw_r)
	kit_flat(0.0)  # Profile: public_dark
	kit_night("public_dark", PAV_H)
	for op: Array in PAV_OPENINGS:
		var u: float = float(op[0])
		var w: float = float(op[1])
		var kind: int = int(op[2])
		if u > pav_len - 1.2:
			continue
		var p := _w(u, 0.0)
		var gs: float = map.terrain_height(p.x, p.y)
		var top_y := minf(gs + 3.25, roof_y - 0.95)
		var sh := maxf(top_y - gs, 2.2)
		var hw := w * 0.5
		_g = gs
		if kind == 2:
			# Central grey slatted roller shutter bay (map_894477759778595).
			_kquad(u - hw - 0.08, u + hw + 0.08, gs, gs + sh + 0.08, 0.03, PAL_IRON)
			_kquad(u - hw, u + hw, gs + 0.04, gs + sh, 0.06, PAV_SHUTTER)
			for k in 6:
				var sy := lerpf(gs + 0.42, gs + sh - 0.36, float(k) / 5.0)
				_kquad(u - hw + 0.04, u + hw - 0.04, sy, sy + 0.055, 0.085, PAV_SHUTTER.darkened(0.28))
			continue
		# Dark steel reveal frame, then kit glass (kit_lobby for active warm-lit doors, kit_panes for dark).
		_kquad(u - hw - 0.07, u + hw + 0.07, gs, gs + sh + 0.07, 0.03, PAL_IRON)
		var pane_v := 0.06
		if kind == 1:
			kit_lobby(u - hw, u + hw, sh, PAV_GLASS_WARM)
			pane_v = 0.12
		else:
			kit_panes([u], [gs + 0.06], w, sh - 0.06, PAV_GLASS, 0.06, true)
		var trim_v := pane_v + 0.025
		# Steel foot sill, horizontal pull bar at 1.05 m, and 4 corner spider clips.
		_kquad(u - hw - 0.07, u + hw + 0.07, gs, gs + 0.08, trim_v, PAL_DARK_STEEL)
		_kquad(u - hw * 0.82, u + hw * 0.82, gs + 1.02, gs + 1.09, trim_v, PAL_ALUMINIUM)
		for sx: float in [-1.0, 1.0]:
			var cx := u + sx * (hw - 0.14)
			for cy: float in [gs + 0.32, gs + sh - 0.30]:
				_kquad(cx - 0.055, cx + 0.055, cy - 0.055, cy + 0.055, trim_v, PAL_ALUMINIUM)
	_g = float(geom["foot"])


## Grassed roof deck flush with the park, inland SW concrete walkway parapet with sloped brushed-steel
## flashing, narrow tilted glass skylight strip and recessed step lights, two concrete-and-timber roof
## ventilation benches, and the night-only cool-white cove line along the river coping.
func _pav_roof(geom: Dictionary) -> void:
	var nw_i: Vector2 = geom["nw_i"]
	var se_i: Vector2 = geom["se_i"]
	var se_r: Vector2 = geom["se_r"]
	var nw_r: Vector2 = geom["nw_r"]
	var pav_len: float = float(geom["len"])
	var pav_dep: float = float(geom["dep"])
	var roof_y: float = float(geom["roof_y"])
	_mode = M_STONE
	kit_front(nw_i, se_i)
	# Grass roof deck (disjoint from NW end wall at u = 0.25, SE cap at pav_len - 0.25, NE coping and SW parapet).
	var ga := _w(0.25, -pav_dep + 0.25)
	var gb := _w(pav_len - 0.25, -pav_dep + 0.25)
	var gc := _w(pav_len - 0.25, -0.25)
	var gd := _w(0.25, -0.25)
	_quad(Vector3(ga.x, roof_y, ga.y), Vector3(gb.x, roof_y, gb.y),
			Vector3(gc.x, roof_y, gc.y), Vector3(gd.x, roof_y, gd.y), Vector3.UP, PAV_GRASS)
	# SW inland concrete parapet/retaining wall (u = 0.25..pav_len, v = -0.25..+0.35), grounded per 4 m chunk.
	var n_sw := Vector3(_b.x, 0.0, _b.y)
	var top_p := roof_y + 0.05
	var sw_u0 := 0.25
	var chunks := maxi(1, ceili((pav_len - sw_u0) / 4.0))
	for k in chunks:
		var u0 := lerpf(sw_u0, pav_len, float(k) / float(chunks))
		var u1 := lerpf(sw_u0, pav_len, float(k + 1) / float(chunks))
		var p0 := _w(u0, 0.35)
		var p1 := _w(u1, 0.35)
		var b0 := minf(map.terrain_height(p0.x, p0.y) - 0.15, roof_y - 1.15)
		var b1 := minf(map.terrain_height(p1.x, p1.y) - 0.15, roof_y - 1.15)
		_quad(Vector3(p0.x, b0, p0.y), Vector3(p1.x, b1, p1.y),
				Vector3(p1.x, top_p, p1.y), Vector3(p0.x, top_p, p0.y), n_sw, PAV_CONCRETE)
	var pi0 := _w(sw_u0, -0.25)
	var pi1 := _w(pav_len, -0.25)
	var po0 := _w(sw_u0, 0.35)
	var po1 := _w(pav_len, 0.35)
	_quad(Vector3(pi0.x, roof_y, pi0.y), Vector3(pi1.x, roof_y, pi1.y),
			Vector3(pi1.x, top_p, pi1.y), Vector3(pi0.x, top_p, pi0.y), -n_sw, PAV_CONCRETE.darkened(0.08))
	_quad(Vector3(pi0.x, top_p, pi0.y), Vector3(pi1.x, top_p, pi1.y),
			Vector3(po1.x, top_p, po1.y), Vector3(po0.x, top_p, po0.y), Vector3.UP, PAV_CONCRETE.lightened(0.04))
	# SE end cap of the SW parapet (the NW end butts cleanly against _pav_end's concrete wall at u = 0.25).
	var se_b := minf(map.terrain_height(po1.x, po1.y) - 0.15, roof_y - 1.15)
	_quad(Vector3(pi1.x, se_b, pi1.y), Vector3(po1.x, se_b, po1.y),
			Vector3(po1.x, top_p, po1.y), Vector3(pi1.x, top_p, pi1.y), Vector3(_a.x, 0.0, _a.y), PAV_CONCRETE.darkened(0.06))
	# Sloped brushed-steel flashing + narrow tilted glass skylight strip on the SW parapet (Street View).
	var s_lo := Vector3(_w(0.30, 0.38).x, roof_y + 0.08, _w(0.30, 0.38).y)
	var s_lo1 := Vector3(_w(pav_len - 0.2, 0.38).x, roof_y + 0.08, _w(pav_len - 0.2, 0.38).y)
	var s_mid := Vector3(_w(0.30, 0.08).x, roof_y + 0.16, _w(0.30, 0.08).y)
	var s_mid1 := Vector3(_w(pav_len - 0.2, 0.08).x, roof_y + 0.16, _w(pav_len - 0.2, 0.08).y)
	var s_in := Vector3(_w(0.30, -0.26).x, roof_y + 0.08, _w(0.30, -0.26).y)
	var s_in1 := Vector3(_w(pav_len - 0.2, -0.26).x, roof_y + 0.08, _w(pav_len - 0.2, -0.26).y)
	var n_st := (s_lo1 - s_lo).cross(s_mid - s_lo).normalized()
	if n_st.y < 0.0:
		n_st = -n_st
	var n_gl := (s_mid1 - s_mid).cross(s_in - s_mid).normalized()
	if n_gl.y < 0.0:
		n_gl = -n_gl
	_quad(s_lo, s_lo1, s_mid1, s_mid, n_st, PAL_ALUMINIUM)
	_quad(s_mid, s_mid1, s_in1, s_in, n_gl, PAL_GLASS_STEEL)
	# Recessed rectangular step lights along the SW parapet walkway face (aJAb8FJrLY9Ixf9Bj449dQ_h138).
	var step_u := 6.0
	while step_u < pav_len - 4.0:
		var ly := roof_y - 0.65
		_kquad(step_u - 0.18, step_u + 0.18, ly - 0.09, ly + 0.09, 0.38, PAL_DARK_STEEL)
		_kquad(step_u - 0.13, step_u + 0.13, ly - 0.05, ly + 0.05, 0.405, PAV_STEP_LIT, M_LAMP)
		step_u += 8.0
	# Two concrete-base, timber-topped ventilation/bench boxes on the grass roof (top.png & Street View).
	for vu: float in [24.0, 55.0]:
		if vu > pav_len - 6.0:
			continue
		_lbox(vu, -2.8, 1.10, 0.42, roof_y, roof_y + 0.68, PAV_CONCRETE.darkened(0.06))
		_lbox(vu, -2.8, 1.05, 0.38, roof_y + 0.68, roof_y + 0.78, PAL_IRON)
		_lbox(vu, -2.8, 1.25, 0.52, roof_y + 0.78, roof_y + 0.90, PAL_TIMBER, M_STONE, PAL_TIMBER.lightened(0.08))
	# Night-only faint cool-white roof edge cove line under the river-side concrete cap.
	kit_front(se_r, nw_r)
	kit_edge_line(Vector2(0.4, roof_y - 0.22), Vector2(pav_len - 0.4, roof_y - 0.22), PAV_COVE, 0.10, M_NIGHT_LAMP)


## Flush NW end face (banded river corner return + smooth grey concrete wall carrying `512 ←`),
## plus the backlit poster notice case and brushed-steel `PAWILON 512` sign on the NE entrance bay.
func _pav_end(geom: Dictionary) -> void:
	var nw_r: Vector2 = geom["nw_r"]
	var nw_i: Vector2 = geom["nw_i"]
	var se_r: Vector2 = geom["se_r"]
	var pav_len: float = float(geom["len"])
	var pav_dep: float = float(geom["dep"])
	var roof_y: float = float(geom["roof_y"])
	_mode = M_STONE
	# NW end face: u = 0 at river corner, u = pav_dep at inland corner; +_b faces NW toward Kopernik.
	kit_front(nw_r, nw_i)
	var n_nw := Vector3(_b.x, 0.0, _b.y)
	# Narrow 0.9 m banded rammed-earth wrap at the river corner (pan_8409e139).
	_pav_courses(_w(0.0, 0.0), _w(0.90, 0.0), roof_y, n_nw)
	_kbox(0.25, 0.90, -0.25, 0.07, roof_y - 0.20, roof_y + 0.05, PAV_CONCRETE)
	# Smooth grey concrete end wall flush with roof height (u = 0.90..pav_dep + 0.35 to close the SW parapet).
	var g0: float = map.terrain_height(_w(0.90, 0.0).x, _w(0.90, 0.0).y)
	var g1: float = map.terrain_height(_w(pav_dep + 0.35, 0.0).x, _w(pav_dep + 0.35, 0.0).y)
	var f_nw := minf(minf(g0, g1) - 0.15, roof_y - 4.0)
	_kbox(0.90, pav_dep + 0.35, -0.25, 0.0, f_nw, roof_y + 0.05, PAV_CONCRETE)
	# Dark `512` numeral and left-pointing arrow `←` directing toward the promenade entrance.
	kit_letters("512", 2.55, roof_y - 1.10, 0.56, PAL_IRON, M_STONE)
	kit_letters("←", 2.25, roof_y - 1.52, 0.30, PAL_IRON, M_STONE)
	# NE river-face NW entrance signage: backlit notice case and steel `PAWILON 512` letters.
	kit_front(se_r, nw_r)
	var cu := pav_len - 4.8
	var g_case: float = map.terrain_height(_w(cu, 0.0).x, _w(cu, 0.0).y)
	var c_bot := minf(g_case + 0.95, roof_y - 2.9)
	var c_top := c_bot + 1.65
	_kbox(cu - 0.60, cu + 0.60, 0.0, 0.12, c_bot, c_top, PAL_IRON)
	_kquad(cu - 0.50, cu + 0.50, c_bot + 0.10, c_top - 0.10, 0.145, PAV_CASE_LIT, M_LAMP)
	kit_letters("PAWILON 512", pav_len - 5.0, roof_y - 0.92, 0.42, PAV_SIGN_LIT, M_LAMP)


## Wide dark-timber staircase immediately NW of the `512` concrete end wall, climbing SW from the
## Kopernik plaza to the upper park walkway: 14 treads split by a mid-landing, yellow safety nosings,
## sloped grey concrete NW cheek wall, three brushed-steel handrails, and the black info monolith.
func _pav_flight(geom: Dictionary) -> void:
	var nw_r: Vector2 = geom["nw_r"]
	var nw_i: Vector2 = geom["nw_i"]
	var roof_y: float = float(geom["roof_y"])
	var foot_avg: float = float(geom["foot"])
	_mode = M_STONE
	# NW end frame: u runs SW (up the stairs), v runs NW (across the 7 m width of the flight).
	kit_front(nw_r, nw_i)
	var v0 := 0.04   # 4 cm clear of the 512 concrete wall (no z-fight, within TOUCH = 10 cm)
	var v1 := 7.04   # 7.0 m wide stair flight
	var p_foot := _w(0.9, 3.5)
	var y_bot := minf(map.terrain_height(p_foot.x, p_foot.y), foot_avg)
	var y_top := roof_y
	var y_mid := lerpf(y_bot, y_top, 0.5)
	var y_base := y_bot - 0.15
	var n_back := Vector3(-_a.x, 0.0, -_a.y)  # faces NE (down the stairs)
	var n_up := Vector3(_a.x, 0.0, _a.y)      # faces SW (back of top landing)
	var n_se := Vector3(-_b.x, 0.0, -_b.y)    # faces SE (toward 512 wall)
	var n_nw := Vector3(_b.x, 0.0, _b.y)      # faces NW (toward cheek wall)
	# Solid stepped substructure sides and back so the flight is closed and grounded from every angle.
	var profile := [
		[0.90, y_bot], [3.70, y_mid], [5.10, y_mid], [7.90, y_top], [8.70, y_top],
	]
	for k in profile.size() - 1:
		var ua: float = float(profile[k][0])
		var ya: float = float(profile[k][1])
		var ub: float = float(profile[k + 1][0])
		var yb: float = float(profile[k + 1][1])
		for sd: Array in [[v0, n_se], [v1, n_nw]]:
			var vv: float = float(sd[0])
			var nn: Vector3 = sd[1]
			var pa := _w(ua, vv)
			var pb := _w(ub, vv)
			_quad(Vector3(pa.x, y_base, pa.y), Vector3(pb.x, y_base, pb.y),
					Vector3(pb.x, yb, pb.y), Vector3(pa.x, ya, pa.y), nn, PAV_CONCRETE.darkened(0.12))
	var bk0 := _w(8.70, v0)
	var bk1 := _w(8.70, v1)
	_quad(Vector3(bk0.x, y_base, bk0.y), Vector3(bk1.x, y_base, bk1.y),
			Vector3(bk1.x, y_top, bk1.y), Vector3(bk0.x, y_top, bk0.y), n_up, PAV_CONCRETE.darkened(0.10))
	# 14 dark timber treads (7 lower, 1.4 m mid-landing, 7 upper, 0.8 m top landing) with yellow nosings.
	for step_i in 14:
		var lower := step_i < 7
		var idx := step_i if lower else step_i - 7
		var u_f := (0.90 if lower else 5.10) + float(idx) * 0.40
		var u_b := u_f + 0.40
		var y_lo := lerpf(y_bot, y_top, float(step_i) / 14.0)
		var y_hi := lerpf(y_bot, y_top, float(step_i + 1) / 14.0)
		var y_nos := y_hi - 0.035
		var f0 := _w(u_f, v0)
		var f1 := _w(u_f, v1)
		var n0 := _w(u_f + 0.07, v0)
		var n1 := _w(u_f + 0.07, v1)
		var b0 := _w(u_b, v0)
		var b1 := _w(u_b, v1)
		_quad(Vector3(f0.x, y_lo, f0.y), Vector3(f1.x, y_lo, f1.y),
				Vector3(f1.x, y_nos, f1.y), Vector3(f0.x, y_nos, f0.y), n_back, PAV_TREAD.darkened(0.20))
		_quad(Vector3(f0.x, y_nos, f0.y), Vector3(f1.x, y_nos, f1.y),
				Vector3(f1.x, y_hi, f1.y), Vector3(f0.x, y_hi, f0.y), n_back, PAV_NOSING)
		_quad(Vector3(f0.x, y_hi, f0.y), Vector3(f1.x, y_hi, f1.y),
				Vector3(n1.x, y_hi, n1.y), Vector3(n0.x, y_hi, n0.y), Vector3.UP, PAV_NOSING)
		_quad(Vector3(n0.x, y_hi, n0.y), Vector3(n1.x, y_hi, n1.y),
				Vector3(b1.x, y_hi, b1.y), Vector3(b0.x, y_hi, b0.y), Vector3.UP, PAV_TREAD)
	for land: Array in [[3.70, 5.10, y_mid], [7.90, 8.70, y_top]]:
		var lu0: float = float(land[0])
		var lu1: float = float(land[1])
		var ly: float = float(land[2])
		var a0 := _w(lu0, v0)
		var a1 := _w(lu0, v1)
		var c0 := _w(lu1, v0)
		var c1 := _w(lu1, v1)
		_quad(Vector3(a0.x, ly, a0.y), Vector3(a1.x, ly, a1.y),
				Vector3(c1.x, ly, c1.y), Vector3(c0.x, ly, c0.y), Vector3.UP, PAV_TREAD.darkened(0.06))
	# Sloped smooth grey concrete NW cheek wall (v = 7.04..7.49) flanking the stairs.
	var cw0 := v1
	var cw1 := v1 + 0.45
	var c_prof := [
		[0.70, y_bot + 1.05], [3.70, y_mid + 0.85], [5.10, y_mid + 0.85], [7.90, y_top + 0.25], [8.70, y_top + 0.15],
	]
	for k in c_prof.size() - 1:
		var ua: float = float(c_prof[k][0])
		var ya: float = float(c_prof[k][1])
		var ub: float = float(c_prof[k + 1][0])
		var yb: float = float(c_prof[k + 1][1])
		var ia := _w(ua, cw0)
		var ib := _w(ub, cw0)
		var oa := _w(ua, cw1)
		var ob := _w(ub, cw1)
		_quad(Vector3(ia.x, y_base, ia.y), Vector3(ib.x, y_base, ib.y),
				Vector3(ib.x, yb, ib.y), Vector3(ia.x, ya, ia.y), n_se, PAV_CONCRETE.darkened(0.06))
		_quad(Vector3(oa.x, y_base, oa.y), Vector3(ob.x, y_base, ob.y),
				Vector3(ob.x, yb, ob.y), Vector3(oa.x, ya, oa.y), n_nw, PAV_CONCRETE)
		var t0 := Vector3(ia.x, ya, ia.y)
		var t1 := Vector3(ib.x, yb, ib.y)
		var t2 := Vector3(ob.x, yb, ob.y)
		var t3 := Vector3(oa.x, ya, oa.y)
		var nt := (t1 - t0).cross(t3 - t0).normalized()
		if nt.y < 0.0:
			nt = -nt
		_quad(t0, t1, t2, t3, nt, PAV_CONCRETE.lightened(0.05))
	var cf0 := _w(0.70, cw0)
	var cf1 := _w(0.70, cw1)
	_quad(Vector3(cf0.x, y_base, cf0.y), Vector3(cf1.x, y_base, cf1.y),
			Vector3(cf1.x, y_bot + 1.05, cf1.y), Vector3(cf0.x, y_bot + 1.05, cf0.y), n_back, PAV_CONCRETE.darkened(0.08))
	var cb0 := _w(8.70, cw0)
	var cb1 := _w(8.70, cw1)
	_quad(Vector3(cb0.x, y_base, cb0.y), Vector3(cb1.x, y_base, cb1.y),
			Vector3(cb1.x, y_top + 0.15, cb1.y), Vector3(cb0.x, y_top + 0.15, cb0.y), n_up, PAV_CONCRETE.darkened(0.08))
	# Three brushed-steel handrails (SE side, centre divider, NW side) on dark steel posts (pan_8409e139).
	var r_nodes := [
		[1.05, y_bot + 0.15], [3.70, y_mid], [5.10, y_mid], [8.10, y_top],
	]
	for rv: float in [v0 + 0.16, (v0 + v1) * 0.5, v1 - 0.16]:
		for k in r_nodes.size():
			var p2 := _w(float(r_nodes[k][0]), rv)
			var py: float = float(r_nodes[k][1])
			_beam(Vector3(p2.x, py - 0.04, p2.y), Vector3(p2.x, py + 0.96, p2.y), 0.05, PAL_DARK_STEEL, false)
		for k in r_nodes.size() - 1:
			var a2 := _w(float(r_nodes[k][0]), rv)
			var b2 := _w(float(r_nodes[k + 1][0]), rv)
			var ay: float = float(r_nodes[k][1])
			var by: float = float(r_nodes[k + 1][1])
			_beam(Vector3(a2.x, ay + 0.95, a2.y), Vector3(b2.x, by + 0.95, b2.y), 0.055, PAL_ALUMINIUM, false)
			_beam(Vector3(a2.x, ay + 0.50, a2.y), Vector3(b2.x, by + 0.50, b2.y), 0.032, PAL_ALUMINIUM, false)
	# Slim black information monolith standing beside the NW cheek wall (pan_8409e139 foreground right).
	var mp := _w(3.6, 8.35)
	var mg: float = map.terrain_height(mp.x, mp.y)
	_lbox(3.6, 8.35, 0.34, 0.08, mg - 0.15, mg + 2.25, PAL_IRON)


## Continuous terrain-following smooth concrete ribbon wall along `pts`, `thick` wide, height tapering
## from `h0` to `h1` over `map.terrain_height`, with zero internal faces between chunks.
func _pav_ribbon_wall(pts: PackedVector2Array, thick: float, h0: float, h1: float, col: Color) -> void:
	var n := pts.size() - 1
	if n < 1:
		return
	var half := thick * 0.5
	var left: Array[Vector2] = []
	var right: Array[Vector2] = []
	var yb: Array[float] = []
	var yt: Array[float] = []
	for k in n + 1:
		var dir: Vector2
		if k == 0:
			dir = (pts[1] - pts[0]).normalized()
		elif k == n:
			dir = (pts[n] - pts[n - 1]).normalized()
		else:
			dir = ((pts[k] - pts[k - 1]).normalized() + (pts[k + 1] - pts[k]).normalized()).normalized()
		var side := Vector2(-dir.y, dir.x)
		left.append(pts[k] + side * half)
		right.append(pts[k] - side * half)
		var g: float = map.terrain_height(pts[k].x, pts[k].y)
		yb.append(g - 0.15)
		yt.append(g + lerpf(h0, h1, float(k) / float(n)))
	for k in n:
		var d := (pts[k + 1] - pts[k]).normalized()
		var nl := Vector3(-d.y, 0.0, d.x)
		var nr := -nl
		var l0 := left[k]
		var l1 := left[k + 1]
		var r0 := right[k]
		var r1 := right[k + 1]
		_quad(Vector3(l0.x, yb[k], l0.y), Vector3(l1.x, yb[k + 1], l1.y),
				Vector3(l1.x, yt[k + 1], l1.y), Vector3(l0.x, yt[k], l0.y), nl, col)
		_quad(Vector3(r1.x, yb[k + 1], r1.y), Vector3(r0.x, yb[k], r0.y),
				Vector3(r0.x, yt[k], r0.y), Vector3(r1.x, yt[k + 1], r1.y), nr, col.darkened(0.05))
		var t0 := Vector3(l0.x, yt[k], l0.y)
		var t1 := Vector3(l1.x, yt[k + 1], l1.y)
		var t2 := Vector3(r1.x, yt[k + 1], r1.y)
		var t3 := Vector3(r0.x, yt[k], r0.y)
		var nt := (t1 - t0).cross(t3 - t0).normalized()
		if nt.y < 0.0:
			nt = -nt
		_quad(t0, t1, t2, t3, nt, col.lightened(0.06))
	var d0 := (pts[1] - pts[0]).normalized()
	_quad(Vector3(right[0].x, yb[0], right[0].y), Vector3(left[0].x, yb[0], left[0].y),
			Vector3(left[0].x, yt[0], left[0].y), Vector3(right[0].x, yt[0], right[0].y),
			Vector3(-d0.x, 0.0, -d0.y), col.darkened(0.08))
	var d1 := (pts[n] - pts[n - 1]).normalized()
	_quad(Vector3(left[n].x, yb[n], left[n].y), Vector3(right[n].x, yb[n], right[n].y),
			Vector3(right[n].x, yt[n], right[n].y), Vector3(left[n].x, yt[n], left[n].y),
			Vector3(d1.x, 0.0, d1.y), col.darkened(0.08))


## Smooth grey concrete retaining walls SW of the roof: the park-side walkway retaining wall between
## the two glass stair heads, the twin retaining walls of the SE ramp trench descending toward Most
## Świętokrzyski, the SE plaza stair cheek wall, and square recessed wall sconces along the trench.
func _pav_trench_walls(geom: Dictionary) -> void:
	var nw_i: Vector2 = geom["nw_i"]
	var pav_len: float = float(geom["len"])
	_mode = M_STONE
	var line_pts := func(u0: float, u1: float, sw_off: float, segs: int) -> PackedVector2Array:
		var out := PackedVector2Array()
		for k in segs + 1:
			var u := lerpf(u0, u1, float(k) / float(segs))
			out.append(nw_i + PAV_SE * u - PAV_NE * sw_off)
		return out
	# 1. Park-side low concrete retaining wall along the upper walkway (between the two glass stair heads).
	_pav_ribbon_wall(line_pts.call(18.0, minf(62.0, pav_len - 18.0), 4.0, 6), 0.35, 1.05, 1.05, PAV_CONCRETE)
	# 2. SE ramp trench NE wall (running SE from the SE end of the walkway toward the bridge underpass).
	var t0 := pav_len - 0.5
	var t1 := pav_len + 28.5
	_pav_ribbon_wall(line_pts.call(t0, t1, 6.0, 6), 0.35, 1.15, 1.85, PAV_CONCRETE)
	# 3. SE ramp trench SW wall (parallel, 3.8 m further SW).
	_pav_ribbon_wall(line_pts.call(t0, t1, 9.8, 6), 0.35, 1.05, 1.85, PAV_CONCRETE)
	# 4. SE plaza connector stair retaining wall and cross return (map_887449400385615 & FVz3Zc9mti5bx8HfZHd82Q_h138).
	_pav_ribbon_wall(line_pts.call(pav_len + 0.2, pav_len + 11.6, 1.2, 3), 0.35, 1.80, 1.10, PAV_CONCRETE)
	var ret := PackedVector2Array([
		nw_i + PAV_SE * (pav_len + 0.4) - PAV_NE * 1.45,
		nw_i + PAV_SE * (pav_len + 0.4) - PAV_NE * 5.75,
	])
	_pav_ribbon_wall(ret, 0.35, 1.45, 1.25, PAV_CONCRETE)
	# 5. Square concrete wall sconces along the inner SW face of the SE trench NE wall (map_1284690418957106).
	kit_front(nw_i + PAV_SE * t0 - PAV_NE * 6.175, nw_i + PAV_SE * t1 - PAV_NE * 6.175)
	for k in 4:
		var su := 4.0 + float(k) * 6.8
		var sp := _w(su, 0.0)
		var sy: float = map.terrain_height(sp.x, sp.y) + 0.72
		_kquad(su - 0.14, su + 0.14, sy - 0.14, sy + 0.14, 0.03, PAL_PALE_CONCRETE)
		_kquad(su - 0.09, su + 0.09, sy - 0.09, sy + 0.09, 0.055, PAV_STEP_LIT, M_LAMP)
