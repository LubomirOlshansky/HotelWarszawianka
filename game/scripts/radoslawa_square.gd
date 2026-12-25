extends "res://scripts/place.gd"
## Rondo Zgrupowania AK „Radosław”: what stands and who waits round it (F, 2026-12-22, the still reel;
## Google's 3D view and Mapillary street photos of 2026). The black posts along the ring's outer kerb,
## the round paved court of the memorial with its red disc, benches and grave candles, e-scooters by
## the crossings, the garden bar's white tent in the yard behind the red-roofed house, and the people:
## at the crossings, at the avenue's stops, by the hotel, and a few at the memorial, who only stand.
## Static, one mesh; drive-through like the map's own benches.

const Props := preload("res://scripts/props.gd")

const PAVING := Color("#c3beb4")
const PAVING_LINE := Color("#8d8a84")
const DISC := Color("#8e3a33")
const POST := Color("#26282b")
const MINT := Color("#46c9a5")
const TENT := Color("#ece9e0")
const COATS: Array[Color] = [Color("#3c647c"), Color("#9b533a"), Color("#547354"), Color("#c2a14d"), Color("#58455e"),
		Color("#b34a4a"), Color("#d8d2c4"), Color("#33424f"), Color("#7b8a93"), Color("#a07d55")]
const TROUSERS: Array[Color] = [Color("#2f3440"), Color("#3f4a5c"), Color("#4a4038"), Color("#26292f")]

const COURT := Vector2(-2796.1, -2360.5)
const COURT_R := 6.4
const PLAZA := Vector2(-2761.0, -2443.0)
const SHRUBS_FROM := Vector2(-2780.0, -2413.5)
const SHRUBS_TO := Vector2(-2791.5, -2382.5)
const LEAVES: Array[Color] = [Color("#4a6138"), Color("#7a4a2e"), Color("#56703f"), Color("#8a6a34")]
const TENT_AT := Vector2(-2967.0, -2294.0)
const SCOOTERS := [[-2755.2, -2283.0, 1.46], [-2833.5, -2226.1, -0.04], [-2872.4, -2360.5, -2.60], [-2862.6, -2225.2, -0.45], [-2777.5, -2328.9, 2.19]]
## The posts on the ring's outer edge, off every crossing.
const POSTS: Array[Vector2] = [
		Vector2(-2762.4, -2284.7), Vector2(-2764.6, -2282.9), Vector2(-2766.2, -2281.0), Vector2(-2767.7, -2279.3), Vector2(-2768.7, -2277.5), Vector2(-2769.6, -2275.7),
		Vector2(-2770.6, -2274.0), Vector2(-2772.5, -2272.5), Vector2(-2774.8, -2271.3), Vector2(-2775.4, -2269.6), Vector2(-2776.3, -2268.0), Vector2(-2777.0, -2266.3),
		Vector2(-2777.8, -2264.7), Vector2(-2778.8, -2263.2), Vector2(-2779.7, -2261.6), Vector2(-2780.6, -2260.0), Vector2(-2781.6, -2258.5), Vector2(-2782.6, -2257.0),
		Vector2(-2783.5, -2255.4), Vector2(-2783.9, -2253.3), Vector2(-2784.0, -2251.0), Vector2(-2784.1, -2248.5), Vector2(-2794.8, -2243.5), Vector2(-2796.3, -2242.4),
		Vector2(-2797.8, -2241.4), Vector2(-2799.3, -2240.4), Vector2(-2807.0, -2235.2), Vector2(-2809.1, -2235.2), Vector2(-2810.7, -2234.4), Vector2(-2812.4, -2233.8),
		Vector2(-2814.2, -2233.3), Vector2(-2816.0, -2232.8), Vector2(-2817.1, -2219.0), Vector2(-2824.5, -2225.2), Vector2(-2826.6, -2226.2), Vector2(-2828.6, -2227.3),
		Vector2(-2830.6, -2228.3), Vector2(-2832.5, -2229.3), Vector2(-2834.3, -2230.3), Vector2(-2836.1, -2230.7), Vector2(-2838.0, -2230.7), Vector2(-2839.9, -2230.9),
		Vector2(-2841.7, -2231.2), Vector2(-2843.5, -2231.5), Vector2(-2845.4, -2231.8), Vector2(-2847.2, -2232.4), Vector2(-2848.9, -2232.9), Vector2(-2850.8, -2233.3),
		Vector2(-2852.5, -2234.0), Vector2(-2854.7, -2233.5), Vector2(-2857.3, -2232.5), Vector2(-2860.4, -2230.6), Vector2(-2858.3, -2246.0), Vector2(-2859.7, -2246.7),
		Vector2(-2861.2, -2247.5), Vector2(-2862.6, -2248.2), Vector2(-2863.9, -2249.2), Vector2(-2865.1, -2250.4), Vector2(-2866.3, -2251.5), Vector2(-2867.0, -2253.2),
		Vector2(-2879.5, -2248.6), Vector2(-2877.6, -2252.6), Vector2(-2878.8, -2254.1), Vector2(-2873.6, -2260.1), Vector2(-2874.5, -2261.4), Vector2(-2875.4, -2262.8),
		Vector2(-2876.4, -2264.1), Vector2(-2877.4, -2265.4), Vector2(-2878.4, -2266.7), Vector2(-2879.3, -2268.1), Vector2(-2879.6, -2269.7), Vector2(-2879.8, -2271.4),
		Vector2(-2880.4, -2272.9), Vector2(-2881.0, -2274.4), Vector2(-2881.6, -2275.9), Vector2(-2882.1, -2277.4), Vector2(-2882.5, -2279.0), Vector2(-2882.8, -2280.6),
		Vector2(-2883.3, -2282.1), Vector2(-2883.6, -2283.7), Vector2(-2883.8, -2285.4), Vector2(-2883.9, -2287.0), Vector2(-2884.0, -2288.6), Vector2(-2884.1, -2290.2),
		Vector2(-2884.3, -2291.8), Vector2(-2884.2, -2293.5), Vector2(-2884.1, -2295.1), Vector2(-2884.0, -2296.7), Vector2(-2883.8, -2298.3), Vector2(-2883.5, -2300.0),
		Vector2(-2883.2, -2301.6), Vector2(-2882.9, -2303.2), Vector2(-2882.5, -2304.7), Vector2(-2882.0, -2306.3), Vector2(-2881.5, -2307.9), Vector2(-2881.0, -2309.4),
		Vector2(-2880.6, -2311.0), Vector2(-2879.8, -2312.4), Vector2(-2879.1, -2313.9), Vector2(-2878.4, -2315.4), Vector2(-2877.6, -2316.8), Vector2(-2876.8, -2318.2),
		Vector2(-2876.0, -2319.6), Vector2(-2875.1, -2321.0), Vector2(-2874.1, -2322.3), Vector2(-2873.1, -2323.6), Vector2(-2872.0, -2324.8), Vector2(-2870.9, -2326.0),
		Vector2(-2869.8, -2327.2), Vector2(-2868.7, -2328.4), Vector2(-2867.5, -2329.5), Vector2(-2866.2, -2330.5), Vector2(-2865.0, -2331.5), Vector2(-2863.7, -2332.5),
		Vector2(-2862.4, -2333.5), Vector2(-2861.1, -2334.5), Vector2(-2859.7, -2335.2), Vector2(-2858.3, -2336.0), Vector2(-2856.9, -2336.9), Vector2(-2855.5, -2337.6),
		Vector2(-2854.0, -2338.2), Vector2(-2852.5, -2338.9), Vector2(-2851.1, -2339.5), Vector2(-2849.5, -2339.9), Vector2(-2851.6, -2351.0), Vector2(-2844.0, -2352.7),
		Vector2(-2842.1, -2353.1), Vector2(-2840.2, -2353.4), Vector2(-2838.3, -2353.4), Vector2(-2836.4, -2353.6), Vector2(-2826.5, -2358.5), Vector2(-2824.6, -2356.1),
		Vector2(-2822.8, -2354.3), Vector2(-2821.1, -2352.9), Vector2(-2819.2, -2352.3), Vector2(-2817.4, -2351.7), Vector2(-2815.5, -2351.3), Vector2(-2813.8, -2350.6),
		Vector2(-2811.9, -2350.0), Vector2(-2810.2, -2349.2), Vector2(-2808.4, -2348.6), Vector2(-2806.8, -2347.7), Vector2(-2805.0, -2346.9), Vector2(-2803.3, -2346.1),
		Vector2(-2801.8, -2345.0), Vector2(-2800.1, -2344.1), Vector2(-2798.5, -2343.1), Vector2(-2797.1, -2341.9), Vector2(-2795.5, -2340.9), Vector2(-2794.0, -2339.8),
		Vector2(-2792.7, -2338.4), Vector2(-2791.2, -2337.2), Vector2(-2790.0, -2335.9), Vector2(-2788.6, -2334.6), Vector2(-2787.3, -2333.3), Vector2(-2786.2, -2331.8),
		Vector2(-2784.8, -2330.5), Vector2(-2783.0, -2329.6), Vector2(-2781.0, -2328.7), Vector2(-2778.9, -2327.8), Vector2(-2776.5, -2327.1), Vector2(-2773.9, -2326.3),
		Vector2(-2777.3, -2315.7), Vector2(-2776.7, -2314.0), Vector2(-2776.2, -2312.2), Vector2(-2761.4, -2315.5), Vector2(-2774.6, -2303.4), Vector2(-2774.2, -2301.7),
		Vector2(-2773.9, -2299.9), Vector2(-2773.9, -2298.2), Vector2(-2773.7, -2296.4),
]
## Where people stand: position and the way they face (radians).
const PEOPLE := [
		[-2754.4, -2284.5, 1.54], [-2751.2, -2287.1, 1.76], [-2753.8, -2286.2, 1.69], [-2750.5, -2286.4, 1.45], [-2777.0, -2243.3, 1.39], [-2779.1, -2242.6, 0.64],
		[-2778.9, -2241.5, 1.29], [-2776.4, -2238.9, 1.25], [-2827.0, -2220.2, 0.6], [-2826.2, -2220.2, 0.09], [-2823.3, -2220.9, 0.5], [-2826.3, -2222.5, 0.15],
		[-2858.4, -2219.6, -0.04], [-2863.2, -2223.2, -0.26], [-2859.1, -2225.0, -0.46], [-2860.8, -2226.5, 0.01], [-2897.1, -2248.7, -0.46], [-2894.8, -2250.8, -0.78],
		[-2896.5, -2250.8, -0.74], [-2896.4, -2247.0, -1.54], [-2823.9, -2369.7, 3.59], [-2827.5, -2369.5, 2.92], [-2826.2, -2367.5, 2.81], [-2827.1, -2370.2, 2.64],
		[-2873.0, -2357.4, -2.25], [-2873.8, -2353.9, -2.36], [-2874.8, -2355.4, -2.07], [-2872.8, -2354.3, -3.01], [-2755.0, -2160.1, 1.07], [-2753.3, -2156.1, 0.95],
		[-2755.6, -2160.8, 0.8], [-2739.2, -2167.0, 0.47], [-2740.2, -2167.4, 0.63], [-2737.6, -2163.6, 0.38], [-2709.5, -2151.5, 1.04], [-2711.0, -2154.3, 0.9],
		[-2780.1, -2128.3, 0.35], [-2781.9, -2129.1, 0.02], [-2777.7, -2128.4, 0.33], [-2801.4, -2362.0, -1.53], [-2802.7, -2364.7, -1.96], [-2799.3, -2364.7, -2.54],
		[-2799.2, -2365.8, -2.35], [-2789.9, -2362.5, 2.21], [-2788.1, -2360.1, 1.71], [-2798.2, -2108.3, -2.33], [-2797.2, -2108.1, -3.11], [-2798.8, -2107.6, -2.35],
		[-2694.2, -2093.3, 0.93], [-2693.1, -2090.1, 0.79], [-2692.4, -2095.6, 0.56], [-2706.3, -2137.4, 1.01], [-2704.5, -2135.6, 0.87], [-2711.4, -2136.5, 0.6],
]


func build() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for at in POSTS:
		_box(st, _xf(at, 0.0), Vector3(0.0, 0.46, 0.0), Vector3(0.13, 0.96, 0.13), POST)
	_court(st)
	_tent(st)
	_plaza(st)
	for spot: Array in SCOOTERS:
		var xf := _xf(Vector2(spot[0], spot[1]), spot[2])
		Props.add_scooter_zone(st, xf)
		for k in 4:
			_scooter(st, xf * Transform3D(Basis(Vector3.UP, 0.1 * (k % 3) - 0.1), Vector3(-1.05 + 0.7 * k, 0.0, 0.0)), MINT if k % 3 != 1 else Color("#e2762c"))
	for i in PEOPLE.size():
		var who: Array = PEOPLE[i]
		Props.add_person(st, _xf(Vector2(who[0], who[1]), who[2]), COATS[(i * 7) % COATS.size()], TROUSERS[(i * 3) % TROUSERS.size()])
	pour(st, true, "RadoslawaSquare")


## A frame standing on the ground at `at`, turned `yaw`.
func _xf(at: Vector2, yaw: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, yaw), Vector3(at.x, map.ground_height(at.x, at.y), at.y))


func _box(st: SurfaceTool, xf: Transform3D, centre: Vector3, size: Vector3, colour: Color) -> void:
	Props.obox(st, xf * centre, xf.basis, size, colour, Props.FIXED)


## A hire scooter on its stand: a deck, a stem and a bar.
func _scooter(st: SurfaceTool, xf: Transform3D, colour: Color) -> void:
	_box(st, xf, Vector3(0.0, 0.16, 0.0), Vector3(0.18, 0.1, 1.05), POST)
	_box(st, xf, Vector3(0.0, 0.65, -0.48), Vector3(0.09, 0.95, 0.09), colour)
	_box(st, xf, Vector3(0.0, 1.12, -0.45), Vector3(0.5, 0.06, 0.06), POST)


## The memorial's court: pale slabs in rings of blocks laid on the ground's own slope, dark joints,
## the red disc in the middle, three benches turned to it and a few candles.
func _court(st: SurfaceTool) -> void:
	for ring in 3:
		var r := 2.6 + ring * 1.6
		var parts := 12 + ring * 6
		for i in parts:
			var a := TAU * (i + 0.5) / parts
			var xf := _xf(COURT + Vector2(cos(a), sin(a)) * r, -a)
			_box(st, xf, Vector3(0.0, 0.03, 0.0), Vector3(1.5, 0.12, TAU * r / parts - 0.12), PAVING if (i + ring) % 3 != 0 else PAVING_LINE)
	for i in 4:
		_box(st, _xf(COURT, i * PI / 8.0), Vector3(0.0, 0.06 + i * 0.004, 0.0), Vector3(2.7, 0.12, 2.7), DISC)
	for a: float in [0.6, 2.2, 3.9]:
		Props.add_long_bench(st, _xf(COURT + Vector2(cos(a), sin(a)) * COURT_R, -a), 2.4)
	for i in 7:
		var at := COURT + Vector2(-0.9 + 0.3 * i, 1.75 + 0.12 * (i % 2))
		_box(st, _xf(at, i), Vector3(0.0, 0.2, 0.0), Vector3(0.14, 0.26, 0.14), Color("#b3252c") if i % 3 != 1 else Color("#e8e2d2"))


## The mall's round plaza by the same roundabout: pale bands across its paving, posts round its
## southern edge, clipped shrubs in two rows between the walks that lead down to the ring.
func _plaza(st: SurfaceTool) -> void:
	for band in 13:
		var v := -25.5 + 4.2 * band
		for k in 20:
			var at := PLAZA + (Vector2(-28.5 + 3.0 * k, v)).rotated(-0.35)
			var r := at.distance_to(PLAZA)
			if r > 26.5 or r < 13.0:
				continue
			_box(st, _xf(at, 0.35), Vector3(0.0, 0.0, 0.0), Vector3(2.9, 0.14, 0.7), PAVING)
	for k in 26:
		var a := 0.35 + 2.55 * k / 25.0
		_box(st, _xf(PLAZA + Vector2(cos(a), sin(a)) * 29.2, -a), Vector3(0.0, 0.4, 0.0), Vector3(0.22, 0.84, 0.22), POST)
	for row in 2:
		for k in 13:
			var at := (SHRUBS_FROM + Vector2(2.4 * row, 0.8 * row)).lerp(SHRUBS_TO + Vector2(2.4 * row, 0.8 * row), k / 12.0)
			var across := 1.5 + 0.8 * fposmod(sin(k * 12.9 + row * 4.1) * 43.7, 1.0)
			var xf := _xf(at, k * 0.9)
			var leaf := LEAVES[(k + row) % LEAVES.size()]
			_box(st, xf, Vector3(0.0, across * 0.3, 0.0), Vector3(across, across * 0.62, across), leaf)
			_box(st, _xf(at, k * 0.9 + 0.78), Vector3(0.0, across * 0.42, 0.0), Vector3(across * 0.8, across * 0.7, across * 0.8), leaf.lightened(0.07))


## The garden bar's white tent: a square canvas that rises to a point on four posts, tables under it.
func _tent(st: SurfaceTool) -> void:
	var xf := _xf(TENT_AT, 0.47)
	for corner: Vector2 in [Vector2(-3.4, -3.4), Vector2(3.4, -3.4), Vector2(3.4, 3.4), Vector2(-3.4, 3.4)]:
		_box(st, xf, Vector3(corner.x, 1.4, corner.y), Vector3(0.14, 2.8, 0.14), TENT.darkened(0.2))
	for step in 5:
		var across := 7.4 - step * 1.55
		_box(st, xf, Vector3(0.0, 2.85 + step * 0.42, 0.0), Vector3(across, 0.44, across), TENT.lightened(0.02 * step))
