extends "res://scripts/landmarks/shared.gd"
## The houses round rondo Zgrupowania AK „Radosław” that had no model of their own (2026-12-23): the
## red-towered estate at Dzika and al. Jana Pawła II, the new flats on Burakowska, the white hotel at
## Kłopot and the red-roofed house among the ruins. Shapes from the 3D view and the 2018 laser heights,
## the Burakowska flats (newer than both) from 2026 street photos: docs/landmarks/specs/<key>.md.
## Heights are metres over the house's lowest ground.
const RR_CLEAR := Color(0, 0, 0, 0)
const RR_CREAM := Color("#e6dfd1")
const RR_WHITE := Color("#efece5")
const RR_RED := Color("#a05240")
const RR_FELT := Color("#687481")
const RR_BASE := Color("#978d84")
const RR_GLASS := Color("#46525b")
const RR_LANTERN := Color("#6f8582")
const RR_YARD := Vector2(-2640.0, -2112.0)
const RR_FIRST := 4.5
const RR_STOREY := 2.88

## The estate's three mapped outlines, small arcs (the towers' halves) left out.
const RR_NORTH: PackedVector2Array = [Vector2(-2680.5, -2113.8), Vector2(-2683.7, -2119.8), Vector2(-2687.0, -2124.1),
		Vector2(-2686.2, -2130.3), Vector2(-2687.3, -2130.8), Vector2(-2684.4, -2135.4), Vector2(-2681.8, -2141.7),
		Vector2(-2679.2, -2148.1), Vector2(-2677.9, -2153.6), Vector2(-2672.7, -2157.3), Vector2(-2667.5, -2158.9),
		Vector2(-2660.9, -2161.0), Vector2(-2654.2, -2163.1), Vector2(-2643.9, -2166.4), Vector2(-2636.9, -2168.6),
		Vector2(-2630.7, -2170.5), Vector2(-2625.7, -2173.0), Vector2(-2624.4, -2169.2), Vector2(-2618.8, -2167.4),
		Vector2(-2615.6, -2170.1), Vector2(-2611.9, -2165.7), Vector2(-2610.6, -2162.6), Vector2(-2608.5, -2160.2),
		Vector2(-2604.0, -2156.6), Vector2(-2602.0, -2152.8), Vector2(-2615.4, -2148.4), Vector2(-2618.5, -2152.0),
		Vector2(-2622.9, -2157.0), Vector2(-2627.3, -2159.7), Vector2(-2633.4, -2157.7), Vector2(-2641.2, -2155.3),
		Vector2(-2643.0, -2154.0), Vector2(-2647.8, -2152.3), Vector2(-2650.4, -2152.4), Vector2(-2657.4, -2150.2),
		Vector2(-2663.7, -2147.3), Vector2(-2666.7, -2146.3), Vector2(-2669.8, -2141.0), Vector2(-2668.1, -2140.3),
		Vector2(-2671.0, -2133.2), Vector2(-2675.0, -2128.3), Vector2(-2670.4, -2118.7)]
const RR_EAST: PackedVector2Array = [Vector2(-2626.2, -2083.9), Vector2(-2619.8, -2087.3), Vector2(-2613.2, -2091.8),
		Vector2(-2610.4, -2092.2), Vector2(-2601.3, -2097.0), Vector2(-2595.6, -2100.0), Vector2(-2594.3, -2103.8),
		Vector2(-2592.8, -2110.8), Vector2(-2591.5, -2117.3), Vector2(-2591.2, -2121.3), Vector2(-2597.9, -2127.6),
		Vector2(-2587.0, -2134.3), Vector2(-2583.9, -2130.5), Vector2(-2579.4, -2127.2), Vector2(-2579.3, -2120.5),
		Vector2(-2580.3, -2115.1), Vector2(-2581.7, -2108.5), Vector2(-2582.4, -2105.0), Vector2(-2582.3, -2101.2),
		Vector2(-2583.4, -2095.9), Vector2(-2587.8, -2091.4), Vector2(-2592.3, -2088.1), Vector2(-2596.0, -2087.0),
		Vector2(-2606.4, -2081.5), Vector2(-2612.3, -2076.2), Vector2(-2620.9, -2073.8)]
## The tall slab on the avenue: its street line runs from the first corner to the last.
const RR_SLAB: PackedVector2Array = [Vector2(-2680.5, -2113.8), Vector2(-2670.4, -2118.7), Vector2(-2665.7, -2109.9),
		Vector2(-2661.5, -2112.1), Vector2(-2659.2, -2107.9), Vector2(-2663.4, -2105.6), Vector2(-2655.5, -2091.0),
		Vector2(-2649.7, -2081.9), Vector2(-2642.6, -2066.8), Vector2(-2638.4, -2069.0), Vector2(-2636.1, -2064.8),
		Vector2(-2640.4, -2062.5), Vector2(-2650.4, -2057.35)]
const RR_SLAB_END: PackedVector2Array = [Vector2(-2650.4, -2057.35), Vector2(-2640.4, -2062.5), Vector2(-2635.0, -2052.5),
		Vector2(-2645.0, -2047.3)]
const RR_LOW: PackedVector2Array = [Vector2(-2660.7, -2054.2), Vector2(-2668.4, -2055.8), Vector2(-2690.7, -2097.7),
		Vector2(-2693.3, -2106.2), Vector2(-2704.1, -2122.9), Vector2(-2703.3, -2129.3), Vector2(-2702.8, -2134.6),
		Vector2(-2701.4, -2139.9), Vector2(-2698.6, -2143.0), Vector2(-2694.6, -2143.2), Vector2(-2691.4, -2141.0),
		Vector2(-2696.5, -2126.0), Vector2(-2683.5, -2101.5), Vector2(-2661.2, -2059.6)]
const RR_NEW: PackedVector2Array = [Vector2(-2615.4, -2148.4), Vector2(-2602.0, -2152.8), Vector2(-2585.9, -2134.9),
		Vector2(-2597.9, -2127.6)]

## The estate's roofs step up to the corner by the roundabout. [top, corners of the outline]; a side
## between two corners that follow each other on the outline is a front, the others are party walls.
const RR_NORTH_BLOCKS: Array = [
	[36.0, [0, 1, 2, 3, 4, 5, 6, 38, 39, 40, 41]],
	[41.5, [6, 7, 35, 36, 37, 38]],
	[45.0, [7, 8, 9, 10, 34, 35]],
	[42.0, [10, 11, 33, 34]],
	[38.5, [11, 12, 13, 30, 31, 32, 33]],
	[36.0, [13, 14, 29, 30]],
	[28.5, [14, 15, 28, 29]],
	[30.5, [15, 16, 17, 18, 19, 20, 21, 27, 28]],
	[27.0, [21, 22, 26, 27]],
	[21.0, [22, 23, 24, 25, 26]],
]
const RR_EAST_BLOCKS: Array = [
	[20.8, [9, 10, 11, 12, 13, 14]],
	[20.5, [7, 8, 9, 14, 15, 16]],
	[23.5, [6, 7, 16, 17]],
	[26.5, [5, 6, 17, 18, 19]],
	[27.0, [4, 5, 19, 20, 21, 22]],
	[23.5, [2, 3, 4, 22, 23]],
	[20.8, [0, 1, 2, 23, 24, 25]],
]
## The round stair towers: middle, radius, top of the drum, and the roof its lift house stands on.
const RR_TOWERS: Array = [
	[Vector2(-2685.1, -2127.5), 40.5, 36.0], [Vector2(-2674.5, -2154.9), 49.0, 45.0], [Vector2(-2644.9, -2151.8), 43.0, 38.5],
	[Vector2(-2620.9, -2170.5), 34.5, 30.5], [Vector2(-2651.0, -2087.3), 40.0, 36.0], [Vector2(-2616.2, -2091.7), 28.0, 23.5],
	[Vector2(-2586.4, -2094.0), 31.5, 27.0], [Vector2(-2580.4, -2123.3), 25.5, 20.5],
]
const RR_LOW_TOP := 12.2

const BUR_GREY := Color("#6d7073")
const BUR_WHITE := Color("#ecebe6")
const BUR_STONE := Color("#d8d3c8")
const BUR_ROOF := Color("#9ba4a8")
const BUR_RAIL := Color("#a9c0c9")
const BUR_STOREY := 3.1

const KH_WHITE := Color("#eeebe2")
const KH_ROOF := Color("#b9c3c9")
const KH_MAIN: PackedVector2Array = [Vector2(-2789.2, -2065.0), Vector2(-2772.0, -2060.6), Vector2(-2767.0, -2076.2),
		Vector2(-2771.8, -2085.5), Vector2(-2784.0, -2084.6)]
const KH_HIP: PackedVector2Array = [Vector2(-2789.2, -2065.0), Vector2(-2772.0, -2060.6), Vector2(-2767.0, -2076.2),
		Vector2(-2784.0, -2084.6)]
const KH_WING: PackedVector2Array = [Vector2(-2785.9, -2098.0), Vector2(-2780.2, -2101.1), Vector2(-2771.8, -2085.5),
		Vector2(-2777.5, -2082.4)]
const KH_HALL: PackedVector2Array = [Vector2(-2772.0, -2060.6), Vector2(-2764.7, -2059.3), Vector2(-2761.9, -2067.9),
		Vector2(-2767.0, -2076.2)]
const KH_FRONT: PackedVector2Array = [Vector2(-2790.0, -2099.0), Vector2(-2795.4, -2100.6), Vector2(-2797.7, -2104.7),
		Vector2(-2790.5, -2108.4), Vector2(-2783.0, -2106.3), Vector2(-2780.2, -2101.1), Vector2(-2783.4, -2099.4)]

const RY_BRICK := Color("#8a5a49")
const RY_PLASTER := Color("#b7a79a")
const RY_RED := Color("#9c3430")
const RY_FELT := Color("#56565a")
const RY_HOUSE: PackedVector2Array = [Vector2(-2963.9, -2307.5), Vector2(-2951.3, -2314.0), Vector2(-2942.6, -2295.9),
		Vector2(-2955.0, -2289.8)]
const RY_NOOK: PackedVector2Array = [Vector2(-2944.3, -2299.4), Vector2(-2935.8, -2303.6), Vector2(-2934.2, -2299.9),
		Vector2(-2942.6, -2295.9)]
const RY_ROW: PackedVector2Array = [Vector2(-2948.7, -2308.9), Vector2(-2951.3, -2314.0), Vector2(-2934.5, -2322.1),
		Vector2(-2932.0, -2317.1)]
const RY_BARN: PackedVector2Array = [Vector2(-2958.0, -2289.0), Vector2(-2953.3, -2279.2), Vector2(-2939.7, -2286.1),
		Vector2(-2944.1, -2295.1)]
const RY_RUIN: PackedVector2Array = [Vector2(-2966.3, -2306.1), Vector2(-2969.2, -2312.0), Vector2(-2942.6, -2326.1),
		Vector2(-2939.5, -2319.9)]
const RY_SHED: PackedVector2Array = [Vector2(-3000.5, -2308.8), Vector2(-2995.2, -2311.9), Vector2(-2978.6, -2282.0),
		Vector2(-2983.9, -2279.4)]
const RY_STUDIO: PackedVector2Array = [Vector2(-2968.8, -2304.9), Vector2(-2977.3, -2300.7), Vector2(-2980.5, -2306.7),
		Vector2(-2972.1, -2311.2)]


func _find_radoslawa() -> void:
	_find_rr("radoslawa_osiedle", [Vector2(-2681.0, -2125.0), Vector2(-2655.0, -2080.0), Vector2(-2587.0, -2110.0),
			Vector2(-2600.0, -2140.0)], [RR_NORTH, RR_SLAB, RR_SLAB_END, RR_LOW, RR_EAST, RR_NEW], ["b2145"])
	_find_rr("burakowska_16", [Vector2(-3010.0, -2475.0), Vector2(-2975.0, -2550.0), Vector2(-3045.0, -2475.0),
			Vector2(-3003.0, -2610.0), Vector2(-3040.0, -2543.0), Vector2(-3047.0, -2580.0)])
	_find_rr("klopot_hotel", [Vector2(-2778.0, -2070.0), Vector2(-2780.0, -2093.0), Vector2(-2790.0, -2104.0)],
			[KH_MAIN, KH_WING, KH_HALL, KH_FRONT])
	_find_rr("burakowska_yard", [Vector2(-2953.0, -2302.0), Vector2(-2939.0, -2295.0), Vector2(-2941.0, -2316.0), Vector2(-2950.0, -2286.0),
			Vector2(-2956.0, -2315.0), Vector2(-2989.0, -2296.0), Vector2(-2975.0, -2306.0)],
			[RY_HOUSE, RY_NOOK, RY_ROW, RY_BARN, RY_RUIN, RY_SHED, RY_STUDIO])


## One site over the mapped outlines at `anchors`. The map's own house is dropped by its vertex mean
## and its measured roof by the middle of its box; a bent outline can miss either, so both get a zone.
func _find_rr(key: String, anchors: Array, rings: Array = [], photo_fronts: Array = []) -> void:
	var zones: Array = []
	var mapped: Array = []
	for at: Vector2 in anchors:
		var ring := _tallest_at(at)
		if ring.size() < 3:
			continue
		zones.append(ring)
		mapped.append(ring)
		var box := Rect2(ring[0], Vector2.ZERO)
		for p in ring:
			box = box.expand(p)
		for middle: Vector2 in [_centre(ring), box.get_center()]:
			if not Geometry2D.is_point_in_polygon(middle, ring):
				zones.append(_square(middle, 0.6))
	if zones.is_empty():
		return
	_add_site(key, zones)
	sites[-1]["box"] = sites[-1]["box"].grow(2.0)
	var picks: Array[PackedVector2Array] = []
	picks.assign(mapped if rings.is_empty() else rings)
	sites[-1]["pick_rings"] = picks
	if not photo_fronts.is_empty():
		sites[-1]["replaces_photo_fronts"] = photo_fronts


# --- shared by these houses only ---

## The plan itself as the current frame, so roof corners are given in world metres.
func _rr_world() -> void:
	_o = Vector2.ZERO
	_a = Vector2.RIGHT
	_b = Vector2.DOWN
	_face = 0.0


## A flat felt roof 0.4 m under a white raised kerb.
func _rr_flat_roof(ring: PackedVector2Array, top: float, wall: Color, felt: Color) -> void:
	_mode = M_STONE
	_cap(ring, _g + top - 0.4, felt)
	var inner := _ring_out(ring, -0.45)
	var n := ring.size()
	for i in n:
		var j := (i + 1) % n
		_wall(inner[j], inner[i], _g + top - 0.4, _g + top, -_out(ring, ring[i], ring[j]), wall.darkened(0.25))
	_strip(inner, ring, _g + top, RR_WHITE)


## One seamed roof slope between four plan points: the eave a-b at `low`, the ridge d-c at `high`.
func _rr_slope(a: Vector2, b: Vector2, c: Vector2, d: Vector2, low: float, high: float, colour: Color, spacing := 1.2) -> void:
	_rr_world()
	kit_seamed_pitch(Vector3(a.x, _g + low, a.y), Vector3(b.x, _g + low, b.y), Vector3(d.x, _g + high, d.y),
			Vector3(c.x, _g + high, c.y), colour, spacing)


## A gable's peak over the wall a-b, both sides drawn.
func _rr_gable(a: Vector2, b: Vector2, out: Vector2, low: float, high: float, colour: Color) -> void:
	_mode = M_STONE
	var flat := Vector2(-1, -1)
	var mid := (a + b) * 0.5
	_tri(Vector3(a.x, _g + low, a.y), Vector3(b.x, _g + low, b.y), Vector3(mid.x, _g + high, mid.y), Vector3(out.x, 0.0, out.y),
			colour, flat, flat, flat, -1.0)


## A pitched roof over the four corners of `q`, its ridge from the middle of 0-1 to the middle of 2-3.
func _rr_pitched(q: PackedVector2Array, eave: float, ridge: float, over12: Color, over30: Color, gable: Color) -> void:
	var r0 := (q[0] + q[1]) * 0.5
	var r1 := (q[2] + q[3]) * 0.5
	_rr_slope(q[1], q[2], r1, r0, eave, ridge, over12)
	_rr_slope(q[3], q[0], r0, r1, eave, ridge, over30)
	_rr_gable(q[0], q[1], _out(q, q[0], q[1]), eave, ridge, gable)
	_rr_gable(q[2], q[3], _out(q, q[2], q[3]), eave, ridge, gable)


## Vents and hatches scattered over a flat roof, the same ones every time.
func _rr_vents(ring: PackedVector2Array, top: float, step := 5.5) -> void:
	_rr_world()
	_mode = M_STONE
	var box := _box_of([ring])
	var x := box.position.x + 2.0
	while x < box.end.x:
		var z := box.position.y + 2.0
		while z < box.end.y:
			var h := _hash01(x, z)
			var at := Vector2(x + h * 2.4, z + fposmod(h * 7.3, 1.0) * 2.4)
			if h > 0.3 and Geometry2D.is_point_in_polygon(at, ring) and _rr_free(at, ring, 1.3):
				var tall := 0.9 if h < 0.75 else 1.6
				_prism(_square(at, 0.38 if h < 0.75 else 0.6), _g + top - 0.4, _g + top + tall - 0.4, RR_WHITE.darkened(0.12), RR_FELT.lightened(0.2),
						M_STONE, M_STONE)
			z += step
		x += step


## True when a plan point keeps `gap` metres from every edge of `ring`.
func _rr_free(at: Vector2, ring: PackedVector2Array, gap: float) -> bool:
	for i in ring.size():
		if at.distance_to(Geometry2D.get_closest_point_to_segment(at, ring[i], ring[(i + 1) % ring.size()])) < gap:
			return false
	return true


# --- the red-towered estate (Dzika 15, Inflancka, al. Jana Pawła II 78) ---

func _build_radoslawa_osiedle(_site: Dictionary) -> void:
	_g = _ground_under(RR_NORTH)
	kit_night("flats_warm")
	_rr_blocks(RR_NORTH, RR_NORTH_BLOCKS)
	_rr_blocks(RR_EAST, RR_EAST_BLOCKS)
	_rr_slab()
	_rr_low_house()
	_rr_new_house()
	for row: Array in RR_TOWERS:
		_rr_tower(row[0], row[1], row[2])
	for ring: PackedVector2Array in [RR_NORTH, RR_EAST, RR_SLAB, RR_SLAB_END, RR_LOW, RR_NEW]:
		_collide(ring)


## The stepped blocks of one outline: walls, felt roofs with white kerbs, windows on the fronts.
func _rr_blocks(outline: PackedVector2Array, blocks: Array) -> void:
	var n := outline.size()
	for block: Array in blocks:
		var top: float = block[0]
		var ids: Array = block[1]
		var ring := PackedVector2Array()
		for id: int in ids:
			ring.append(outline[id])
		_prism(ring, _g - 0.8, _g + top, RR_CREAM, RR_CLEAR, M_STONE)
		_rr_flat_roof(ring, top, RR_CREAM, RR_FELT)
		_rr_vents(ring, top)
		for k in ids.size():
			var i: int = ids[k]
			var j: int = ids[(k + 1) % ids.size()]
			if j == (i + 1) % n:
				_rr_estate_front(outline[i], outline[j], _out(outline, outline[i], outline[j]), top)


## One front of the estate: a darker shop floor, small two-leaf windows, a balcony stack on the wide
## ones; fronts on the yard carry long brown loggias instead.
func _rr_estate_front(a: Vector2, b: Vector2, out: Vector2, top: float) -> void:
	var width := kit_front_out(a, b, out)
	if width < 1.7:
		return
	var g := _g
	var yard := out.dot(RR_YARD - (a + b) * 0.5) > 0.0
	_kquad(0.0, width, g - 0.3, g + RR_FIRST - 0.7, 0.03, RR_BASE)
	var floors := floori((top - RR_FIRST - 0.4) / RR_STOREY)
	var rows: Array = []
	for f in floors:
		rows.append(g + RR_FIRST + 0.85 + RR_STOREY * f)
	if yard and width > 5.0 and top < 32.0:
		for f in floors:
			var y := g + RR_FIRST + RR_STOREY * f
			_kquad(0.5, width - 0.5, y + 0.1, y + RR_STOREY - 0.25, 0.04, Color("#5a4a45"))
			kit_panes(_spread(0.8, width - 0.8, floori(width / 2.4)), [y + 0.15], 1.5, 2.1, RR_GLASS, 0.07)
			kit_balcony_run(0.4, width - 0.4, y + 0.1, Rail.SOLID, Color("#8a5b4c") if f % 2 == 0 else RR_CREAM.darkened(0.1), RR_CREAM, 0.9)
		return
	kit_panes(_spread(0.4, width - 0.4, maxi(1, floori(width / 2.6))), [g + 0.5], 1.7, 2.6, RR_GLASS, 0.06)
	var cols: Array = _spread(0.3, width - 0.3, maxi(1, floori(width / 2.55)))
	if width > 5.2:
		var u: float = cols[0] if cols.size() % 2 == 0 else cols[-1]
		cols.erase(u)
		for y: float in rows:
			_kquad(u - 1.05, u + 1.05, y - 0.75, y + 1.6, 0.03, RR_CREAM.darkened(0.3))
			kit_panes([u], [y - 0.7], 1.5, 2.1, RR_GLASS, 0.06)
			kit_balcony_run(u - 1.15, u + 1.15, y - 0.75, Rail.SCREEN, Color("#6b5650"), RR_WHITE, 1.05)
	kit_casements(cols, rows, 1.4, 0.55, RR_WHITE, RR_GLASS, Bars.MULLION, false)


## A brick-red stair tower: the drum, its joints, a slit of windows, a white kerb and a glazed lantern.
func _rr_tower(at: Vector2, top: float, roof: float) -> void:
	var g := _g
	var ring := _circle(at, 3.05, 16)
	_prism(ring, g - 0.8, g + top, RR_RED, RR_FELT, M_STONE, M_STONE)
	_collide(ring)
	var y := RR_FIRST
	while y < top - 2.0:
		_prism(_circle(at, 3.09, 16), g + y, g + y + 0.14, RR_RED.darkened(0.35), RR_CLEAR, M_STONE)
		y += RR_STOREY * 3.0
	_prism(_circle(at, 3.2, 16), g + top - 0.35, g + top + 0.25, RR_WHITE, RR_WHITE, M_STONE, M_STONE)
	_prism(_circle(at, 2.25, 8), g + top + 0.2, g + top + 1.3, RR_LANTERN, RR_CLEAR, M_STONE)
	_frustum(_circle(at, 2.45, 8), g + top + 1.3, _circle(at, 0.75, 8), g + top + 2.6, RR_LANTERN.darkened(0.12))
	_prism(_square(at, 0.75), g + top + 2.5, g + top + 3.3, RR_WHITE, RR_WHITE.darkened(0.1), M_STONE, M_STONE)
	# The lift house that ties the drum to the roof behind it.
	var away := (_centre(RR_NORTH) if at.y < -2110.0 and at.x < -2600.0 else RR_YARD) - at
	if at.distance_to(Vector2(-2651.0, -2087.3)) < 1.0:
		away = Vector2(-1.0, 0.45)
	elif at.x > -2600.0:
		away = Vector2(-1.0, 0.0)
	elif at.distance_to(Vector2(-2644.9, -2151.8)) < 1.0:
		away = Vector2(-0.3, -1.0)
	var house := at + away.normalized() * 4.6
	kit_front(house - away.normalized().orthogonal() * 2.0, house + away.normalized().orthogonal() * 2.0)
	_kbox(0.0, 4.0, -1.8, 1.8, g + roof - 0.4, g + top - 0.6, RR_WHITE.darkened(0.03))
	_kbox(0.25, 3.75, -1.55, 1.55, g + top - 0.6, g + top - 0.5, RR_FELT)
	# Windows up the stairs, on the side that looks out.
	for k: int in [2, 6, 10, 14]:
		kit_front_out(ring[k], ring[k + 1], _out(ring, ring[k], ring[k + 1]))
		var floor_y := RR_FIRST + 1.0
		var rows: Array = []
		while floor_y < top - 2.4:
			rows.append(g + floor_y)
			floor_y += RR_STOREY
		kit_panes([0.6], rows, 0.55, 1.2, RR_GLASS, 0.05)


## The tall slab behind the low shops: four flat strips under a red top floor, three balcony bays
## that stand 1.5 m out between them, and a lower house at the south end.
func _rr_slab() -> void:
	var g := _g
	_prism(RR_SLAB, g - 0.8, g + 36.0, RR_CREAM, RR_CLEAR, M_STONE)
	_rr_flat_roof(RR_SLAB, 36.0, RR_CREAM, RR_FELT)
	_rr_vents(RR_SLAB, 36.0, 4.2)
	_prism(RR_SLAB_END, g - 0.8, g + 33.0, RR_CREAM, RR_CLEAR, M_STONE)
	_rr_flat_roof(RR_SLAB_END, 33.0, RR_CREAM, RR_FELT)
	_rr_vents(RR_SLAB_END, 33.0, 4.2)
	for i in range(1, RR_SLAB.size() - 1):
		_rr_estate_front(RR_SLAB[i], RR_SLAB[i + 1], _out(RR_SLAB, RR_SLAB[i], RR_SLAB[i + 1]), 36.0)
	for i in range(1, 4):
		var b := RR_SLAB_END[(i + 1) % 4]
		_rr_estate_front(RR_SLAB_END[i], b, _out(RR_SLAB_END, RR_SLAB_END[i], b), 33.0)
	var first := RR_SLAB[0]
	var last := RR_SLAB[RR_SLAB.size() - 1]
	var length := kit_front_out(first, last, _out(RR_SLAB, last, first))
	var rows: Array = []
	for f in 11:
		rows.append(g + RR_FIRST + 0.85 + RR_STOREY * f)
	var bay := 8.4
	var flat := (length - 3.0 * bay) / 4.0
	for k in 4:
		var u0 := k * (flat + bay)
		_kquad(u0 + 0.05, u0 + flat - 0.05, g + 33.0, g + 35.6, 0.025, RR_RED)
		kit_casements(_spread(u0 + 0.3, u0 + flat - 0.3, 4), rows, 1.4, 0.55, RR_WHITE, RR_GLASS, Bars.MULLION, false)
	rows.pop_back()  # the bays stop under the red floor
	for k in 3:
		var u0 := flat + k * (flat + bay)
		kit_face(0.0)
		_kbox(u0, u0 + bay, -0.5, 1.5, g - 0.8, g + 33.2, RR_CREAM)
		_collide(PackedVector2Array([_w(u0, -0.5), _w(u0 + bay, -0.5), _w(u0 + bay, 1.5), _w(u0, 1.5)]))
		_kbox(u0 - 0.1, u0 + bay + 0.1, -0.5, 1.6, g + 33.2, g + 33.5, RR_WHITE)
		kit_face(1.5)
		kit_casements([u0 + 1.0, u0 + bay - 1.0], rows, 1.4, 0.5, RR_WHITE, RR_GLASS, Bars.MULLION, false)
		for f in rows.size():
			var y: float = rows[f] - 0.75
			_kquad(u0 + 2.0, u0 + bay - 2.0, y, y + 2.45, 1.53, RR_RED if f % 3 == 1 else RR_CREAM.darkened(0.35))
			kit_panes([u0 + 3.1, u0 + bay - 3.1], [y + 0.05], 1.4, 2.1, RR_GLASS, 0.06)
			kit_balcony_run(u0 + 1.9, u0 + bay - 1.9, y, Rail.SOLID if f % 3 == 1 else Rail.SCREEN,
					RR_RED if f % 3 == 1 else Color("#8d7a70"), RR_WHITE, 1.1)
	kit_face(0.0)


## The low house along the avenue: cream below, a red band with a row of windows above, a drum at
## each end, and the glass roof of the passage behind it.
func _rr_low_house() -> void:
	var g := _g
	_prism(RR_LOW, g - 0.8, g + RR_LOW_TOP, RR_CREAM, RR_CLEAR, M_STONE)
	_rr_flat_roof(RR_LOW, RR_LOW_TOP, RR_RED, RR_FELT)
	_rr_vents(RR_LOW, RR_LOW_TOP, 3.4)
	for i in range(0, 10):
		var width := kit_front_out(RR_LOW[i], RR_LOW[i + 1], _out(RR_LOW, RR_LOW[i], RR_LOW[i + 1]))
		_kquad(0.0, width, g + 7.9, g + RR_LOW_TOP - 0.1, 0.04, RR_RED)
		kit_ledge(0.0, width, g + 7.7, 0.2, RR_WHITE, 0.12)
		var count := maxi(1, floori(width / 2.0))
		kit_face(0.04)
		kit_casements(_spread(0.2, width - 0.2, count), [g + 9.0], 1.5, 0.6, RR_WHITE, RR_GLASS, Bars.NONE, false)
		kit_face(0.0)
		kit_casements(_spread(0.2, width - 0.2, maxi(1, floori(width / 3.1))), [g + 4.7], 1.6, 0.85, RR_WHITE, RR_GLASS, Bars.MULLION, false)
		kit_shop_band(0.2, width - 0.2, g + 0.3, g + 3.3, 3.2, RR_GLASS)
		if width > 15.0:
			kit_ledge(width * 0.12, width * 0.44, g + 3.4, 0.5, Color("#2f8f86"), 0.9)
			kit_ledge(width * 0.55, width * 0.9, g + 3.4, 0.5, RR_RED.darkened(0.1), 0.9)
	# The raised hall over the entrance, between the two halves.
	var hall: PackedVector2Array = [Vector2(-2689.6, -2095.8), Vector2(-2693.5, -2105.9), Vector2(-2686.3, -2107.4), Vector2(-2682.2, -2099.6)]
	_prism(hall, g + RR_LOW_TOP - 0.6, g + 14.6, RR_WHITE, RR_CLEAR, M_STONE)
	_rr_flat_roof(hall, 14.6, RR_WHITE, RR_FELT)
	for row: Array in [[Vector2(-2702.8, -2126.4), 14.0], [Vector2(-2664.4, -2055.6), 14.2]]:
		_prism(_circle(row[0], 3.0, 16), g - 0.8, g + row[1], RR_RED, RR_FELT, M_STONE, M_STONE)
		_collide(_circle(row[0], 3.0, 16))
		_prism(_circle(row[0], 3.15, 16), g + row[1] - 0.3, g + row[1] + 0.2, RR_WHITE, RR_WHITE, M_STONE, M_STONE)
		_frustum(_circle(row[0], 2.2, 8), g + row[1] + 0.2, _circle(row[0], 0.7, 8), g + row[1] + 1.7, RR_LANTERN)
		_prism(_square(row[0], 0.7), g + row[1] + 1.6, g + row[1] + 2.4, RR_WHITE, RR_WHITE, M_STONE, M_STONE)
	# The passage: a planted strip at the slab's foot, the glass roof beside it.
	var passage: PackedVector2Array = [Vector2(-2661.2, -2059.6), Vector2(-2683.5, -2101.5), Vector2(-2696.5, -2126.0), Vector2(-2692.3, -2138.6),
			Vector2(-2685.2, -2135.7), Vector2(-2686.2, -2130.3), Vector2(-2687.0, -2124.1), Vector2(-2680.5, -2113.8), Vector2(-2651.6, -2059.6),
			Vector2(-2653.7, -2055.8)]
	_prism(passage, g - 0.8, g + 7.0, RR_CREAM, RR_BASE.lightened(0.15), M_STONE, M_STONE)
	_collide(passage)
	var spine: Array[Vector2] = [Vector2(-2658.6, -2059.6), Vector2(-2681.1, -2101.8), Vector2(-2693.2, -2124.4)]
	for k in 2:
		var width := kit_front(spine[k], spine[k + 1])
		_rr_glass_roof(width)


## A ridge of glass 4.4 m wide on the current front's line, with a white bar every 1.6 m.
func _rr_glass_roof(width: float) -> void:
	var g := _g
	var keep_o := _o
	var keep_a := _a
	var keep_b := _b
	for side: float in [-1.0, 1.0]:
		_o = keep_o
		_a = keep_a
		_b = keep_b
		kit_seamed_pitch(Vector3(0.0, g + 7.1, side * 2.2), Vector3(width, g + 7.1, side * 2.2), Vector3(0.0, g + 8.5, 0.0),
				Vector3(width, g + 8.5, 0.0), RR_LANTERN.darkened(0.1), 1.6)
	_kbox(0.0, width, -0.12, 0.12, g + 8.45, g + 8.65, RR_WHITE)


## The house that closes the ring to the north-east: plain fronts under a low grey sheet roof.
func _rr_new_house() -> void:
	var g := _g
	_prism(RR_NEW, g - 0.8, g + 18.6, RR_CREAM, RR_CLEAR, M_STONE)
	_rr_pitched(RR_NEW, 18.6, 21.0, Color("#7a8792"), Color("#7a8792"), RR_CREAM)
	for i: int in [1, 3]:
		_rr_estate_front(RR_NEW[i], RR_NEW[(i + 1) % 4], _out(RR_NEW, RR_NEW[i], RR_NEW[(i + 1) % 4]), 19.2)
	var length := kit_front_out(RR_NEW[1], RR_NEW[2], _out(RR_NEW, RR_NEW[1], RR_NEW[2]))
	for k in 7:
		for v: float in [-3.2, -9.4]:
			var slope := 2.4 / 6.4
			var y := 18.6 + (-v if v > -6.4 else 12.8 + v) * slope
			kit_pitch_rooflight(Vector3(length * (k + 0.5) / 7.0, g + y, v), Vector2(1.0, 1.5), Vector2(0.0, -slope if v > -6.4 else slope),
					RR_WHITE, RR_GLASS)


# --- the new flats on Burakowska ---

func _build_burakowska_16(site: Dictionary) -> void:
	kit_night("flats_warm")
	for row: Array in [[Vector2(-3010.0, -2475.0), 40.6], [Vector2(-2975.0, -2550.0), 40.6], [Vector2(-3045.0, -2475.0), 30.7],
			[Vector2(-3003.0, -2610.0), 53.8]]:
		for ring: PackedVector2Array in site["zone"]:
			if ring.size() > 4 and Geometry2D.is_point_in_polygon(row[0], ring):
				_bur_house(ring, row[1])
	for at: Vector2 in [Vector2(-3040.0, -2543.0), Vector2(-3047.0, -2580.0)]:
		for ring: PackedVector2Array in site["zone"]:
			if ring.size() > 4 and Geometry2D.is_point_in_polygon(at, ring):
				_g = _ground_under(ring)
				_prism(ring, _g - 0.8, _g + 4.3, BUR_STONE, Color("#76804e"), M_STONE, M_STONE)
				_collide(ring)


## One block: dark walls between white floor bands, glass balconies along every long front, pale
## stone on the short ones, and a set-back top floor under a light flat roof.
func _bur_house(mapped: PackedVector2Array, height: float) -> void:
	_g = _ground_under(mapped)
	var g := _g
	var ring := _simplify(mapped, 1.1)
	var floors := roundi((height - 4.6) / BUR_STOREY) - 1
	var main := 4.6 + BUR_STOREY * floors
	_prism(ring, g - 0.8, g + 4.2, BUR_STONE.darkened(0.25), RR_CLEAR, M_STONE)
	_prism(ring, g + 4.2, g + main, BUR_GREY, RR_CLEAR, M_STONE)
	_rr_flat_roof(ring, main + 0.12, BUR_WHITE, BUR_ROOF)
	_collide(ring)
	# The set-back floor. A thin arm of the plan may lose it.
	for piece: PackedVector2Array in Geometry2D.offset_polygon(ring, -2.3):
		if absf(_area(piece)) < 30.0 or Geometry2D.is_polygon_clockwise(piece) != Geometry2D.is_polygon_clockwise(Geometry2D.offset_polygon(ring, -2.3)[0]):
			continue
		_prism(piece, g + main - 0.4, g + height - 0.4, BUR_GREY.lightened(0.1), RR_CLEAR, M_STONE)
		_rr_flat_roof(piece, height, BUR_WHITE, BUR_ROOF)
		_rr_vents(piece, height, 6.5)
		for i in piece.size():
			var j := (i + 1) % piece.size()
			var wide := kit_front_out(piece[i], piece[j], _out(piece, piece[i], piece[j]))
			kit_ledge(-0.3, wide + 0.3, g + height - 0.5, 0.5, BUR_WHITE, 0.35)
			if wide > 3.0:
				kit_panes(_spread(0.5, wide - 0.5, floori(wide / 2.6)), [g + main + 0.1], 1.9, 2.2, RR_GLASS)
	for i in ring.size():
		var j := (i + 1) % ring.size()
		_bur_front(ring[i], ring[j], _out(ring, ring[i], ring[j]), floors, main)


func _bur_front(a: Vector2, b: Vector2, out: Vector2, floors: int, main: float) -> void:
	var g := _g
	var width := kit_front_out(a, b, out)
	if width < 1.0:
		return
	if width < 9.0:
		# A stone end: pale slabs and one narrow window a floor.
		_kquad(0.0, width, g + 4.2, g + main, 0.03, BUR_STONE)
		kit_ledge(0.0, width, g + main - 0.5, 0.46, BUR_WHITE, 0.12)
		if width > 3.0:
			var rows: Array = []
			for f in floors:
				rows.append(g + 5.2 + BUR_STOREY * f)
			kit_panes([width * 0.5] if width < 6.0 else [width * 0.3, width * 0.7], rows, 1.0, 1.9, RR_GLASS, 0.06)
		return
	kit_shop_band(0.4, width - 0.4, g + 0.3, g + 3.7, 4.0, RR_GLASS)
	kit_ledge(0.0, width, g + 4.1, 0.55, BUR_WHITE, 0.16)
	var runs := maxi(1, roundi(width / 17.0))
	var run := width / runs
	for f in floors:
		var y := g + 4.6 + BUR_STOREY * f
		kit_ledge(0.0, width, y + BUR_STOREY - 0.42, 0.42, BUR_WHITE, 0.16)
		for k in runs:
			var u := run * k
			# A window pair, then a run of glass balconies; the runs shift on every third floor.
			var shift := 0.0 if f % 6 < 4 else run * 0.12
			kit_panes([u + run * 0.12 + shift, u + run * 0.27 + shift], [y + 0.55], 1.35, 1.95, RR_GLASS, 0.06)
			kit_panes(_spread(u + run * 0.40 + shift * 0.5, u + run * 0.97, 4), [y + 0.05], run * 0.12, 2.5, RR_GLASS, 0.06)
			kit_balcony_run(u + run * 0.38 + shift * 0.5, u + run * 0.98, y + 0.05, Rail.GLASS, BUR_RAIL, BUR_WHITE, 1.35)
	kit_ledge(0.0, width, g + main - 0.1, 0.5, BUR_WHITE, 0.2)


# --- the white hotel at Kłopot ---

func _build_klopot_hotel(_site: Dictionary) -> void:
	_g = _ground_under(KH_MAIN)
	kit_use(Use.HOTEL)
	kit_flood(FLOOD_CREAM)
	var g := _g
	for row: Array in [[KH_MAIN, 14.4], [KH_WING, 13.8], [KH_HALL, 7.2], [KH_FRONT, 9.8]]:
		_prism(row[0], g - 0.8, g + row[1], KH_WHITE, RR_CLEAR, M_STONE)
		_collide(row[0])
	_kh_hip(KH_HIP, 14.4, 18.4, 6.8)
	_rr_pitched(KH_WING, 13.8, 17.2, KH_ROOF, KH_ROOF, KH_WHITE)
	_kh_hip(KH_FRONT, 9.8, 12.6, 3.0)
	_rr_flat_roof(KH_HALL, 7.2, KH_WHITE, Color("#3d4043"))
	_kh_fronts(KH_MAIN, [0, 1, 4], [5.4, 8.7, 11.7])
	_kh_fronts(KH_WING, [0, 1, 3], [5.0, 8.2, 11.1])
	_kh_fronts(KH_FRONT, [0, 1, 2, 3, 4], [5.2, 7.6])
	_kh_fronts(KH_HALL, [0, 1, 2], [])
	# Three dormers over the hall and two on the side of the car park.
	for row: Array in [[1, [0.25, 0.5, 0.75]], [3, [0.3, 0.7]]]:
		var a := KH_HIP[row[0]]
		var b := KH_HIP[(row[0] + 1) % 4]
		var out := _out(KH_HIP, a, b)
		for t: float in row[1]:
			kit_dormer(a.lerp(b, t) - out * 1.6, out, g + 15.3, KH_ROOF.lightened(0.1), KH_WHITE)
	var wing := kit_front_out(KH_WING[1], KH_WING[2], _out(KH_WING, KH_WING[1], KH_WING[2]))
	for k in 4:
		kit_pitch_rooflight(Vector3(wing * (0.15 + 0.2 * k), g + 15.5, -1.62), Vector2(1.1, 1.3), Vector2(0.0, -1.05), PAL_DARK_STEEL, RR_GLASS)
	for u: float in [0.3, 0.66]:
		kit_chimney(wing * u, -3.3, g + 16.6, 1.7, KH_WHITE, 1.0, KH_ROOF)
	# The name in blue tubes on the roof's edge, towards the roundabout.
	var width := kit_front_out(KH_HIP[3], KH_HIP[0], _out(KH_HIP, KH_HIP[3], KH_HIP[0]))
	_kbox(width * 0.12, width * 0.88, 0.42, 0.52, g + 14.45, g + 14.6, PAL_DARK_STEEL)
	kit_face(0.5)
	kit_letters("HOTEL KŁOPOT", width * 0.5, g + 14.6, 1.9, Color("#3f8cff"), M_LAMP)
	kit_face(0.0)


## A hipped sheet roof: every side of `ring` leans `run` metres in to a small flat ridge.
func _kh_hip(ring: PackedVector2Array, eave: float, ridge: float, run: float) -> void:
	var outer := _ring_out(ring, 0.45)
	var c := _centre(ring)
	var inner := PackedVector2Array()
	for p in _ring_out(ring, -run):
		inner.append(p if Geometry2D.is_point_in_polygon(p, ring) else c)
	for i in ring.size():
		var j := (i + 1) % ring.size()
		_rr_slope(outer[i], outer[j], inner[j], inner[i], eave, ridge, KH_ROOF, 0.9)
	_mode = M_STONE
	_cap(inner, _g + ridge, KH_ROOF.lightened(0.08))
	_ring_slab(ring, _g + eave - 0.3, _g + eave, 0.4, KH_WHITE)


## White fronts: tall round-headed windows on the ground floor, narrow ones in rows above.
func _kh_fronts(ring: PackedVector2Array, edges: Array, rows: Array) -> void:
	var g := _g
	for i: int in edges:
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var width := kit_front_out(a, b, out)
		if width < 2.0:
			continue
		var arches := maxi(1, floori(width / 2.6))
		for u: float in _spread(0.3, width - 0.3, arches):
			_arch_panel(_w(u, 0.0), _a, _b, 0.85, g + 0.4, g + 3.0, RR_GLASS, 0.06, M_PAVILION + 0.90625)
		kit_ledge(0.0, width, g + 4.4, 0.22, KH_WHITE.lightened(0.05), 0.14)
		var sills: Array = []
		for y: float in rows:
			sills.append(g + y)
		kit_casements(_spread(0.4, width - 0.4, maxi(1, floori(width / 1.75))), sills, 1.6, 0.42, KH_WHITE.lightened(0.05), RR_GLASS, Bars.NONE, false)


# --- the red-roofed house among the ruins ---

func _build_burakowska_yard(_site: Dictionary) -> void:
	_g = _ground_under(RY_HOUSE)
	kit_night("flats_warm")
	var g := _g
	_prism(RY_HOUSE, g - 0.8, g + 10.4, RY_PLASTER, RR_CLEAR, M_STONE)
	_rr_pitched(RY_HOUSE, 10.4, 13.1, RY_RED, RY_FELT, RY_BRICK)
	_collide(RY_HOUSE)
	# The bare fire wall towards the roundabout: brick, two flues, a painted mural low down.
	var fire := kit_front_out(RY_HOUSE[0], RY_HOUSE[1], _out(RY_HOUSE, RY_HOUSE[0], RY_HOUSE[1]))
	_kquad(0.0, fire, g - 0.3, g + 10.4, 0.04, RY_BRICK)
	for u: float in [0.42, 0.58]:
		_kbox(fire * u - 0.5, fire * u + 0.5, -0.5, 0.18, g + 0.1, g + 14.4, RY_BRICK.lightened(0.12))
	for patch: Array in [[0.05, 0.3, 4.5, 8.8], [0.68, 0.94, 5.6, 9.4], [0.1, 0.24, 1.0, 3.2]]:
		_kquad(fire * patch[0], fire * patch[1], g + patch[2], g + patch[3], 0.06, RY_PLASTER.darkened(0.08))
	for k in 6:
		var u := fire * (0.06 + 0.15 * k)
		var tone: Color = [Color("#4f8fb8"), Color("#d8a13a"), Color("#b8506e"), Color("#5f9a6b"), Color("#e4ddd0"), Color("#7a5ba0")][k]
		_kquad(u, u + fire * 0.13, g + 0.4, g + 2.3 + 0.35 * (k % 3), 0.08, tone)
	for i: int in [1, 3]:
		var width := kit_front_out(RY_HOUSE[i], RY_HOUSE[(i + 1) % 4], _out(RY_HOUSE, RY_HOUSE[i], RY_HOUSE[(i + 1) % 4]))
		kit_casements(_spread(0.6, width - 0.6, 6), [g + 1.2, g + 4.5, g + 7.7], 1.7, 0.5, RR_WHITE, RR_GLASS, Bars.CROSS)
		kit_ledge(0.0, width, g + 10.0, 0.35, RY_PLASTER.lightened(0.15), 0.3)
		if i == 1:
			for u: float in [0.28, 0.45, 0.7]:
				kit_chimney(width * u, -4.6, g + 11.6, 2.4, RR_WHITE.darkened(0.08), 1.6, RY_BRICK)
	_prism(RY_NOOK, g - 0.8, g + 11.2, RY_PLASTER.lightened(0.1), RR_CLEAR, M_STONE)
	_collide(RY_NOOK)
	_rr_flat_roof(RY_NOOK, 11.2, RR_WHITE, RY_RED)
	for i: int in [0, 1, 2]:
		var width := kit_front_out(RY_NOOK[i], RY_NOOK[i + 1], _out(RY_NOOK, RY_NOOK[i], RY_NOOK[i + 1]))
		kit_casements(_spread(0.3, width - 0.3, maxi(1, floori(width / 2.6))), [g + 1.2, g + 4.5, g + 7.8], 1.7, 0.5, RR_WHITE, RR_GLASS, Bars.CROSS)
	# The low row with its red roof.
	_prism(RY_ROW, g - 0.8, g + 4.6, RY_PLASTER.darkened(0.1), RR_CLEAR, M_STONE)
	_rr_slope(RY_ROW[1], RY_ROW[2], RY_ROW[3], RY_ROW[0], 4.7, 5.9, RY_RED)
	_collide(RY_ROW)
	var row := kit_front_out(RY_ROW[1], RY_ROW[2], _out(RY_ROW, RY_ROW[1], RY_ROW[2]))
	kit_casements(_spread(0.5, row - 0.5, 6), [g + 1.3], 1.5, 0.5, RR_WHITE, RR_GLASS, Bars.CROSS)
	# The barn behind it, rust on pale sheet.
	_prism(RY_BARN, g - 0.8, g + 5.2, RY_PLASTER.lightened(0.2), RR_CLEAR, M_STONE)
	_rr_pitched(RY_BARN, 5.2, 7.4, Color("#a7745a"), Color("#c3bcae"), RY_PLASTER.lightened(0.2))
	_collide(RY_BARN)
	_ry_ruin()
	for shed: Array in [[RY_SHED, 4.2, Color("#8f9695")], [RY_STUDIO, 4.0, Color("#6f7274")]]:
		_g = _ground_under(shed[0])
		_prism(shed[0], _g - 0.8, _g + shed[1], RY_PLASTER.darkened(0.15), RR_CLEAR, M_STONE)
		_rr_flat_roof(shed[0], shed[1], RY_PLASTER, shed[2])
		_collide(shed[0])
		var ring: PackedVector2Array = shed[0]
		for i in 4:
			var width := kit_front_out(ring[i], ring[(i + 1) % 4], _out(ring, ring[i], ring[(i + 1) % 4]))
			kit_panes(_spread(0.5, width - 0.5, maxi(1, floori(width / 3.4))), [_g + 1.3], 1.4, 1.5, RR_GLASS)


## Roofless walls: broken tops of different heights, empty windows, two cross walls, grass inside.
func _ry_ruin() -> void:
	var g := _g
	_mode = M_STONE
	_cap(RY_RUIN, g + 0.25, Color("#6c7046"))
	for i in 4:
		var width := kit_front_out(RY_RUIN[i], RY_RUIN[(i + 1) % 4], _out(RY_RUIN, RY_RUIN[i], RY_RUIN[(i + 1) % 4]))
		var bays := maxi(1, roundi(width / 2.9))
		for k in bays:
			var u := width * k / bays
			var tall := 2.0 + 2.6 * _hash01(u + i * 3.7, width)
			_kbox(u, u + width / bays, -0.45, 0.0, g - 0.6, g + tall, RY_BRICK.lerp(RY_PLASTER, _hash01(u, i) * 0.6))
			if tall > 2.9:
				_kquad(u + 0.8, u + width / bays - 0.8, g + 0.9, g + 2.5, 0.04, Color("#2c2826"))
				_kquad(u + width / bays - 0.8, u + 0.8, g + 0.9, g + 2.5, -0.5, Color("#2c2826"))
	var long := kit_front_out(RY_RUIN[1], RY_RUIN[2], _out(RY_RUIN, RY_RUIN[1], RY_RUIN[2]))
	for t: float in [0.3, 0.52, 0.74]:
		_kbox(long * t, long * t + 0.4, -6.2, -0.3, g - 0.6, g + 1.6 + 2.0 * t, RY_BRICK)
	_collide(RY_RUIN)
