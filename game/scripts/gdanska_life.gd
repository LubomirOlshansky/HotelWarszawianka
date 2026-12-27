extends "res://scripts/place.gd"
## Allotments, station forecourt and yards along Słomińskiego. The layout was surveyed against
## centrum.json and gdanska_ground.py. Each prop takes its own ground height, and the place
## pours vertex colours into the existing 256 m batches on both city build paths.

const MapBuilderRef := preload("res://scripts/map_builder.gd")
const Props := preload("res://scripts/props.gd")

const STEEL := Color("#656d71")
const DARK := Color("#303336")
const WOOD := Color("#8c6446")
const IVORY := Color("#e5dfcd")
const LEAVES: Array[Color] = [Color("#5b713b"), Color("#758b46"), Color("#4c684a"), Color("#8c9860")]
const WALLS: Array[Color] = [Color("#586b47"), Color("#805b45"), Color("#c3ad85"), Color("#955747")]
const ROOFS: Array[Color] = [Color("#404d3e"), Color("#4b4540"), Color("#68736c"), Color("#8b4a38")]
const COATS: Array[Color] = [Color("#406b7c"), Color("#a4714f"), Color("#6d754a"), Color("#884d59"),
		Color("#c1a355"), Color("#53516a"), Color("#aca69a"), Color("#43525f")]
const TROUSERS: Array[Color] = [Color("#333a42"), Color("#4d5663"), Color("#54473c")]
const SKINS: Array[Color] = [Color("#d6a582"), Color("#a47154"), Color("#e3b994")]
const GARDEN_YAW := 0.269
const AVENUE_YAW := 0.37

## The open plot centres and bed dimensions match gdanska_ground.py. The first six huts and
## the crosswise hut stand at their ends, leaving the three strips free for vegetables.
const OPEN_PLOTS: Array[Vector4] = [
	Vector4(-2471, -2549, 9, 7), Vector4(-2430, -2563, 9, 6), Vector4(-2385, -2571, 10, 7),
	Vector4(-2345, -2586, 10, 7), Vector4(-2303, -2592, 9, 7), Vector4(-2262, -2606, 10, 7),
	Vector4(-2218, -2616, 9, 6),
]
const TAXI_YAW := -1.088
const YARD_YAW := 0.56
const RECYCLE_YAW := -0.66

## Allotments and thicket.
const HUTS: Array[Vector2] = [
	Vector2(-2461.84, -2549.45), Vector2(-2437.83, -2557.73), Vector2(-2335.41, -2588.64),
	Vector2(-2312.43, -2592.51), Vector2(-2274.1, -2600.59), Vector2(-2227.16, -2615.55),
	Vector2(-2489.27, -2535.1), Vector2(-2491.72, -2549.64), Vector2(-2475.35, -2558.83),
	Vector2(-2463.83, -2542.38), Vector2(-2449.69, -2568.22), Vector2(-2443.83, -2572.77),
	Vector2(-2405.85, -2550.65), Vector2(-2421.82, -2567.96), Vector2(-2396.75, -2579.99),
	Vector2(-2394.31, -2572.19), Vector2(-2364.08, -2573.95), Vector2(-2367.4, -2566.91),
	Vector2(-2322.65, -2572.9), Vector2(-2331.02, -2593.71), Vector2(-2342.94, -2577.77),
	Vector2(-2288.89, -2618.03), Vector2(-2282.9, -2589.22), Vector2(-2299.87, -2608.63),
	Vector2(-2268.72, -2616.34), Vector2(-2252.28, -2590.67), Vector2(-2210.58, -2621.63),
	Vector2(-2245.59, -2607.21), Vector2(-2233.39, -2615.21), Vector2(-2201.82, -2606.35),
	Vector2(-2487.9, -2522.75), Vector2(-2245.1, -2621.4), Vector2(-2205.85, -2625.9),
]
const CROSSWISE_HUT := Vector2(-2393.29, -2564.67)
const TUNNELS: Array[Vector2] = [
	Vector2(-2474.02, -2538.79), Vector2(-2439.31, -2540.42), Vector2(-2383.62, -2592.93),
	Vector2(-2358.11, -2558.98), Vector2(-2300.26, -2574.25), Vector2(-2273.7, -2618.17),
	Vector2(-2236.37, -2632.32), Vector2(-2183.69, -2610.42),
]
const BARRELS: Array[Vector2] = [
	Vector2(-2460, -2547), Vector2(-2436, -2555), Vector2(-2392.5, -2567.9),
	Vector2(-2334, -2586), Vector2(-2274, -2597.75), Vector2(-2225, -2613),
]
const COMPOST: Array[Vector2] = [
	Vector2(-2486, -2534), Vector2(-2405.5, -2553.75), Vector2(-2340.25, -2577),
	Vector2(-2230.5, -2614),
]
const BEANS: Array[Vector2] = [
	Vector2(-2467.8, -2541.9), Vector2(-2378, -2578.8), Vector2(-2301.7, -2600.1),
	Vector2(-2222.4, -2621.2),
]
const PARASOL := Vector2(-2433, -2556.6)
const WASHING := Vector2(-2316, -2594.7)
const GARDENERS: Array[Vector3] = [
	Vector3(-2470.45, -2551.1, 0.27), Vector3(-2304.6, -2593.9, 2.7),
	Vector3(-2435, -2556.8, -1.1),
]
const OLD_HUTS: Array[Vector2] = [
	Vector2(-2412, -2455), Vector2(-2326.5, -2468.5), Vector2(-2224.5, -2492.5),
]
const DIRT_PATH: Array[Vector2] = [
	Vector2(-2437, -2459), Vector2(-2434, -2460), Vector2(-2430, -2460),
	Vector2(-2427, -2460.9), Vector2(-2423, -2461.2), Vector2(-2420, -2460),
	Vector2(-2417, -2458.8), Vector2(-2414.8, -2457.4),
]
const HOARDING := Vector2(-2427, -2478)
const POSTER := {"lines": ["WOLNY", "KWADRAT", "BEZ", "CZYNSZU"], "en": "A free square. No rent."}

## The station's service street runs along the forecourt. The taxi line follows its one-way lane.
const STATION_BENCHES: Array[Vector3] = [
	Vector3(-2057.25, -2684, 0.37), Vector3(-2039.15, -2696.75, 0.37),
	Vector3(-2025.5, -2683, 0.37), Vector3(-1987.45, -2694.25, 0.37),
]
const STATION_BINS: Array[Vector2] = [
	Vector2(-2053.25, -2684.2), Vector2(-2037.8, -2694.5), Vector2(-2024.2, -2682.45),
	Vector2(-1989.2, -2693.25),
]
const STATION_LAMPS: Array[Vector2] = [
	Vector2(-2066.2, -2689), Vector2(-2037.9, -2708.55), Vector2(-2023.8, -2676.9),
	Vector2(-1984.7, -2691),
]
const BOLLARDS: Array[Vector2] = [
	Vector2(-2027.88, -2670.01), Vector2(-2026.2, -2670.5), Vector2(-2024.67, -2670.99),
	Vector2(-2023.29, -2671.48), Vector2(-2021.76, -2671.82), Vector2(-2020.23, -2672.01),
	Vector2(-2018.7, -2672.2), Vector2(-2017.17, -2672.69), Vector2(-2015.94, -2673.18),
	Vector2(-2014.71, -2673.67),
]
const BIKE_RACK: Array[Vector2] = [
	Vector2(-2027.534, -2677.227), Vector2(-2026.667, -2677.564), Vector2(-2025.8, -2677.9),
	Vector2(-2024.933, -2678.236), Vector2(-2024.066, -2678.573),
]
const TAXIS: Array[Vector2] = [
	Vector2(-1998, -2683.2), Vector2(-1993.45, -2685.59), Vector2(-1989.5, -2688.88),
]
const KEBAB_HATCH := Vector2(-1992.5, -2694.25)
const QUEUE: Array[Vector2] = [
	Vector2(-1991.4, -2692.9), Vector2(-1991.1, -2691.9), Vector2(-1990.8, -2691),
	Vector2(-1990.3, -2690.15),
]
const TRAVELLERS: Array[Vector3] = [
	Vector3(-2012.1, -2686.1, -1.24), Vector3(-2010.5, -2686.8, 0.44),
	Vector3(-2007.2, -2686.9, 2.51), Vector3(-2006.6, -2684.45, 1.76),
]
const STATION_SMOKERS: Array[Vector3] = [
	Vector3(-2016, -2681.9, 2.1), Vector3(-2014.7, -2681.9, -1.3),
	Vector3(-2015.6, -2680.7, 0.14),
]
const PIGEONS: Array[Vector2] = [
	Vector2(-2034.6, -2683.7), Vector2(-2033.4, -2683.6), Vector2(-2033.2, -2682.65),
	Vector2(-2034.1, -2682.5), Vector2(-2033.25, -2681.75), Vector2(-2034.95, -2682.8),
]
const SKIP := Vector2(-2037.5, -2689.2)
const UTILITY_BOX := Vector2(-2038.5, -2686.8)

## Along the existing beds and in the middle of the roundabout's flowerbed.
const OFFICE_SEATS: Array[Vector3] = [
	Vector3(-2050, -2392, 0.52), Vector3(-2043.4, -2394.5, 0.52),
	Vector3(-2034, -2388.7, 0.52), Vector3(-2064, -2385.8, 0.52),
]
const PLANTERS: Array[Vector2] = [
	Vector2(-2040.9, -2406), Vector2(-2034.8, -2408.7), Vector2(-2038, -2411.3),
]
const OFFICE_SMOKERS: Array[Vector3] = [
	Vector3(-2045, -2415, -2.3), Vector3(-2046.2, -2416, 1.9),
	Vector3(-2045.15, -2416.8, 0.26),
]
const LUNCH: Array[Vector3] = [
	Vector3(-2032, -2396, 2.1), Vector3(-2031, -2396.6, -0.6),
	Vector3(-2030, -2397, -1.25),
]
const SCOOTERS: Array[Vector3] = [
	Vector3(-2037.5, -2397.5, 0.52), Vector3(-2036.9, -2397.9, 0.52),
	Vector3(-2036.3, -2398.3, 0.52),
]
const FLAGS: Array[Vector2] = [
	Vector2(-2043, -2426.7), Vector2(-2039.3, -2428.55), Vector2(-2038.6, -2429.15),
	Vector2(-2036.4, -2430),
]
const ROUNDABOUT := Vector2(-2128.4, -2320.9)

## The yard beside the block on Inflancka.
const RECYCLING: Array[Vector2] = [
	Vector2(-2510.65, -2408.2), Vector2(-2509.98, -2407.66), Vector2(-2509.31, -2407.12),
	Vector2(-2508.64, -2406.58), Vector2(-2507.97, -2406.04),
]
const TRZEPAK := Vector2(-2530.5, -2399.05)
const CHILDREN: Array[Vector3] = [
	Vector3(-2531.15, -2397.9, 0.37), Vector3(-2530.3, -2398.45, -0.45),
]
const YARD_BENCHES: Array[Vector3] = [
	Vector3(-2532.5, -2402.25, 0.56), Vector3(-2519.45, -2405.95, 0.56),
]
const DOG_WALKER := Vector3(-2520.3, -2407.2, 2.1)
const DOG := Vector2(-2519, -2407.4)

## Crossings and stops along Słomińskiego. Rows carry x, z, yaw and the tram-platform flag.
const STREET_PEOPLE: Array[Vector4] = [
	## Arkadia west
	Vector4(-2538, -2488.7, 2.56, 0), Vector4(-2539.2, -2488.4, 2.67, 0),
	Vector4(-2538.8, -2489.5, 2.78, 0), Vector4(-2540, -2489.5, 2.89, 0),
	## Arkadia east
	Vector4(-2510.08, -2509.75, -1.1, 0), Vector4(-2511.1, -2511.15, -0.99, 0),
	Vector4(-2510.53, -2510.5, -0.88, 0),
	## Baseny Inflancka tram
	Vector4(-2542.4, -2451.7, 0.54, 1), Vector4(-2543.5, -2451.1, 0.65, 1),
	Vector4(-2544.6, -2450.5, 0.76, 1), Vector4(-2545.7, -2449.9, 0.87, 1),
	## Arkadia bus
	Vector4(-2570.1, -2467.6, 2.55, 0), Vector4(-2571.2, -2467.1, 2.66, 0),
	Vector4(-2569.32, -2468.07, 2.77, 0),
	## Słomińskiego bus
	Vector4(-2441.6, -2485.7, 0.4, 0), Vector4(-2442.4, -2485, 0.51, 0),
	Vector4(-2443.5, -2484.9, 0.62, 0), Vector4(-2444.7, -2484.3, 0.73, 0),
	## Gdański tram
	Vector4(-1989.1, -2647.1, 0.4, 1), Vector4(-1990.6, -2646.45, 0.51, 1),
	Vector4(-1992, -2645.8, 0.62, 1), Vector4(-1993.3, -2645.1, 0.73, 1),
	## Gdański bus
	Vector4(-1982.6, -2678, -2.77, 0), Vector4(-1983.8, -2677.5, -2.66, 0),
	Vector4(-1984.9, -2677, -2.55, 0),
]

enum Pose { WAIT, WALK, CASE, SMOKE, LUNCH, BEND, SIT, PLAY }

## Surface tools are keyed by the same cells as Places.take, so long stretches of the avenue
## do not end up in the batch for just one end.
var _surfaces: Dictionary[Vector2i, SurfaceTool] = {}


func build() -> void:
	_gardens()
	_thicket()
	_station()
	_offices()
	_estate()
	for i in STREET_PEOPLE.size():
		var spot: Vector4 = STREET_PEOPLE[i]
		_person(Vector2(spot.x, spot.y), spot.z, i, Pose.WAIT, spot.w > 0.0)
	for cell: Vector2i in _surfaces:
		var anchor := (Vector2(cell) + Vector2(0.5, 0.5)) * MapBuilderRef.INSTANCE_CELL
		pour(_surfaces[cell], true, "GdanskaLife", anchor)
	_surfaces.clear()


func _surface(at: Vector2) -> SurfaceTool:
	var cell := Vector2i(floori(at.x / MapBuilderRef.INSTANCE_CELL), floori(at.y / MapBuilderRef.INSTANCE_CELL))
	if not _surfaces.has(cell):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_surfaces[cell] = st
	return _surfaces[cell]


## x east, z south. Each frame samples the map at the named object's position.
func _frame(at: Vector2, yaw: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, yaw), _ground(at))


func _ground(at: Vector2) -> Vector3:
	return Vector3(at.x, map.ground_height(at.x, at.y), at.y)


func _box(st: SurfaceTool, xf: Transform3D, p: Vector3, size: Vector3, colour: Color, code := Props.FIXED) -> void:
	Props.obox(st, xf * p, xf.basis, size, colour, code)


func _beam(st: SurfaceTool, xf: Transform3D, a: Vector3, b: Vector3, w: float, t: float, colour: Color) -> void:
	Props.beam(st, xf * a, xf * b, w, t, colour)


func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, colour: Color, code := Props.FIXED) -> void:
	Props.tri(st, a, b, c, (b - a).cross(c - a).normalized(), colour, code)


func _panel(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, colour: Color, code := Props.FIXED) -> void:
	_tri(st, a, b, c, colour, code)
	_tri(st, a, c, d, colour, code)


## A low-sided tapered cylinder. A top and side band suffice for standing props.
func _round(st: SurfaceTool, at: Vector3, height: float, base: float, rim: float, colour: Color,
		sides := 8) -> void:
	var top := at + Vector3.UP * height
	for i in sides:
		var u := Vector3(cos(i * TAU / sides), 0, sin(i * TAU / sides))
		var v := Vector3(cos((i + 1) * TAU / sides), 0, sin((i + 1) * TAU / sides))
		_panel(st, at + base * u, top + rim * u, top + rim * v, at + base * v, colour)
		_tri(st, top, top + rim * v, top + rim * u, colour.lightened(0.11))


## Six-sided foliage with a light top and dark lower leaves.
func _leaves(st: SurfaceTool, at: Vector3, r: float, h: float, colour: Color) -> void:
	var tip := at + Vector3.UP * h * 0.55
	var bottom := at - Vector3.UP * h * 0.45
	for i in 6:
		var a := at + Vector3(cos(i * TAU / 6), 0, sin(i * TAU / 6)) * r
		var b := at + Vector3(cos((i + 1) * TAU / 6), 0, sin((i + 1) * TAU / 6)) * r
		_tri(st, a, tip, b, colour.lightened(0.13))
		_tri(st, a, b, bottom, colour)


func _gardens() -> void:
	for i in HUTS.size():
		_hut(HUTS[i], i, false)
	_hut(CROSSWISE_HUT, 2, false, GARDEN_YAW + PI * 0.5)
	for at: Vector2 in TUNNELS:
		_tunnel(at)
	var u := Vector2(cos(GARDEN_YAW), -sin(GARDEN_YAW))
	var v := Vector2(-u.y, u.x)
	for i in OPEN_PLOTS.size():
		var plot: Vector4 = OPEN_PLOTS[i]
		for row in range(-1, 2):
			for j in 8:
				var at := Vector2(plot.x, plot.y) + u * (j - 3.5) * plot.z * 0.17 + v * row * plot.w * 0.62
				_crop(at, j, row == ((i % 2) * 2 - 1))
	for at: Vector2 in BARRELS:
		_barrel(at)
	for at: Vector2 in COMPOST:
		_compost(at)
	for at: Vector2 in BEANS:
		_bean_poles(at)
	_parasol(PARASOL)
	_washing(WASHING)
	for i in GARDENERS.size():
		var spot: Vector3 = GARDENERS[i]
		_person(Vector2(spot.x, spot.y), spot.z, i + 4, Pose.SIT if i == 2 else Pose.BEND)


## The 3 × 4 m shells share a footprint. Roof section and finish distinguish the individual huts.
func _hut(at: Vector2, i: int, derelict: bool, yaw := GARDEN_YAW) -> void:
	var st := _surface(at)
	var xf := _frame(at, yaw)
	var wall := WALLS[i % WALLS.size()]
	var roof := ROOFS[(i * 3 + 1) % ROOFS.size()]
	if derelict:
		wall = wall.darkened(0.28)
		roof = Color("#8e5340").darkened(float(i) * 0.09)
	var lean := i % 4 == 1
	var lo := 1.92
	var hi := 2.60
	var eave := 2.03
	_box(st, xf, Vector3(0, 0.92, 0), Vector3(3.0, 1.94, 4.0), wall)
	for z: float in [-2.0, 2.0]:
		var a := xf * Vector3(-1.5, 1.89, z)
		var b := xf * Vector3(1.5, 1.89, z)
		var ridge := xf * Vector3(1.5 if lean else 0.0, hi - 0.06, z)
		var left := xf * Vector3(-1.5, lo if lean else eave - 0.06, z)
		var right := xf * Vector3(1.5, hi - 0.06 if lean else eave - 0.06, z)
		if z > 0:
			_tri(st, a, b, ridge, wall.lightened(0.06))
			_tri(st, a, ridge, left, wall)
			if not lean:
				_tri(st, b, right, ridge, wall)
		else:
			_tri(st, b, a, ridge, wall)
			_tri(st, ridge, a, left, wall)
			if not lean:
				_tri(st, right, b, ridge, wall)
	if lean:
		_panel(st, xf * Vector3(1.5, 1.89, -2), xf * Vector3(1.5, hi - 0.06, -2),
			xf * Vector3(1.5, hi - 0.06, 2), xf * Vector3(1.5, 1.89, 2), wall.darkened(0.09))
		_roof_plane(st, xf, -1.62, lo + 0.03, 1.62, hi, roof)
	else:
		for side: float in [-1.0, 1.0]:
			_panel(st, xf * Vector3(side * 1.5, 1.89, -side * 2), xf * Vector3(side * 1.5, eave - 0.06, -side * 2),
				xf * Vector3(side * 1.5, eave - 0.06, side * 2), xf * Vector3(side * 1.5, 1.89, side * 2), wall)
		_roof_plane(st, xf, -1.62, eave, 0.0, hi, roof)
		_roof_plane(st, xf, 0.0, hi, 1.62, eave, roof.lightened(0.12))
	var trim := wall.darkened(0.24) if derelict else wall.lightened(0.24)
	_box(st, xf, Vector3(-0.69, 0.83, 2.015), Vector3(0.76, 1.7, 0.12), trim)
	_box(st, xf, Vector3(0.65, 1.22, 1.99), Vector3(0.94, 0.69, 0.14), trim)
	_box(st, xf, Vector3(0.65, 1.23, 2.06), Vector3(0.78, 0.53, 0.05),
		Color("#534638") if derelict else Color("#576a6b"))
	_box(st, xf, Vector3(0.65, 1.22, 2.088), Vector3(0.065, 0.53, 0.04), trim)
	_box(st, xf, Vector3(0.65, 0.87, 2.09), Vector3(1.02, 0.09, 0.21), trim)


func _roof_plane(st: SurfaceTool, xf: Transform3D, x0: float, y0: float, x1: float, y1: float, colour: Color) -> void:
	var a := xf * Vector3(x0, y0, -2.13)
	var b := xf * Vector3(x0, y0, 2.13)
	var c := xf * Vector3(x1, y1, 2.13)
	var d := xf * Vector3(x1, y1, -2.13)
	_panel(st, a, b, c, d, colour)
	var drop := Vector3.DOWN * 0.075
	_panel(st, b, a, a + drop, b + drop, colour.darkened(0.2))
	_panel(st, c, b, b + drop, c + drop, colour.darkened(0.2))
	_panel(st, a, d, d + drop, a + drop, colour.darkened(0.2))


## A polytunnel uses pale strips of vertex colour for the plastic, with exposed hoop ends and a door.
func _tunnel(at: Vector2) -> void:
	var st := _surface(at)
	var xf := _frame(at, GARDEN_YAW)
	var film := Color("#b8c9b1")
	for i in 6:
		var a := Vector3(-1.14 * cos(i * PI / 6), 1.93 * sin(i * PI / 6) - 0.03, 0.0)
		var b := Vector3(-1.14 * cos((i + 1) * PI / 6), 1.93 * sin((i + 1) * PI / 6) - 0.03, 0.0)
		_panel(st, xf * (a + Vector3.FORWARD * 2.1), xf * (a + Vector3.BACK * 2.1),
			xf * (b + Vector3.BACK * 2.1), xf * (b + Vector3.FORWARD * 2.1), film.lightened(float(i % 2) * 0.1))
		_tri(st, xf * (a + Vector3.FORWARD * 2.1), xf * (b + Vector3.FORWARD * 2.1),
			xf * Vector3(0, -0.03, -2.1), film.darkened(0.12))
		_tri(st, xf * (b + Vector3.BACK * 2.1), xf * (a + Vector3.BACK * 2.1),
			xf * Vector3(0, -0.03, 2.1), film.darkened(0.09))
		for z: float in [-1.42, 0.06, 1.48]:
			_beam(st, xf, a + Vector3(0, 0.025, z), b + Vector3(0, 0.025, z), 0.048, 0.036, IVORY)
	_box(st, xf, Vector3(0, 0.68, 2.11), Vector3(0.72, 1.43, 0.05), Color("#80987c"))
	_box(st, xf, Vector3(0.23, 0.72, 2.15), Vector3(0.1, 0.06, 0.045), IVORY)


func _crop(at: Vector2, i: int, sunflower: bool) -> void:
	var st := _surface(at)
	var p := _ground(at)
	if sunflower:
		var xf := Transform3D(Basis(Vector3.UP, GARDEN_YAW + 0.18 * (i % 3)), p)
		var h := 1.12 + float(i % 3) * 0.12
		_box(st, xf, Vector3(0, h * 0.48, 0), Vector3(0.055, h, 0.054), LEAVES[0])
		_tri(st, xf * Vector3(0, h * 0.46, 0), xf * Vector3(0.24, h * 0.69, 0.05),
			xf * Vector3(0.05, h * 0.7, 0.02), LEAVES[1])
		for j in 6:
			var a := Vector3(cos(j * TAU / 6), sin(j * TAU / 6), 0)
			var b := Vector3(cos((j + 1) * TAU / 6), sin((j + 1) * TAU / 6), 0)
			var head := Vector3(0, h, 0.015)
			_tri(st, xf * (head + a * 0.19), xf * (head + b * 0.19), xf * (head + Vector3.BACK * 0.065),
				Color("#dcb240"))
			_tri(st, xf * (head + a * 0.087 + Vector3.BACK * 0.051), xf * (head + b * 0.087 + Vector3.BACK * 0.051),
				xf * (head + Vector3.BACK * 0.075), Color("#684b37"))
	else:
		_leaves(st, p + Vector3.UP * 0.15, 0.28, 0.32, LEAVES[i % LEAVES.size()])


func _barrel(at: Vector2) -> void:
	var st := _surface(at)
	var p := _ground(at)
	var blue := Color("#416d93")
	_round(st, p + Vector3.DOWN * 0.035, 0.88, 0.29, 0.32, blue)
	_round(st, p + Vector3.UP * 0.84, 0.055, 0.343, 0.334, blue.darkened(0.2))


func _compost(at: Vector2) -> void:
	var st := _surface(at)
	var xf := _frame(at, GARDEN_YAW)
	_box(st, xf, Vector3(0, 0.24, 0), Vector3(1.18, 0.64, 1.02), WOOD.darkened(0.2))
	for y: float in [0.12, 0.34, 0.56]:
		_box(st, xf, Vector3(0, y, 0.49), Vector3(1.23, 0.17, 0.12), WOOD)
	_box(st, xf, Vector3(0, 0.57, 0), Vector3(1.06, 0.09, 0.92), Color("#584435"))


func _bean_poles(at: Vector2) -> void:
	var st := _surface(at)
	var xf := _frame(at, GARDEN_YAW)
	for x: float in [-1.05, -0.35, 0.35, 1.05]:
		for s: float in [-1.0, 1.0]:
			var a := Vector3(x - 0.09 * s, -0.05, s * 0.47)
			var b := Vector3(x + 0.09 * s, 1.73, -s * 0.08)
			_beam(st, xf, a, b, 0.055, 0.055, WOOD)
			_leaves(st, xf * a.lerp(b, 0.55), 0.18, 0.64, LEAVES[1])
	_beam(st, xf, Vector3(-1.3, 1.60, 0), Vector3(1.3, 1.60, 0), 0.065, 0.065, WOOD)


func _parasol(at: Vector2) -> void:
	var st := _surface(at)
	var p := _ground(at)
	Props.box(st, p + Vector3.UP * 1.015, Vector3(0.09, 2.1, 0.09), STEEL)
	_round(st, p + Vector3.UP * 0.68, 0.11, 0.61, 0.63, WOOD)
	for i in 8:
		var a := p + Vector3(cos(i * TAU / 8), 1.91, sin(i * TAU / 8))
		var b := p + Vector3(cos((i + 1) * TAU / 8), 1.91, sin((i + 1) * TAU / 8))
		_tri(st, b, a, p + Vector3.UP * 2.25, IVORY if i % 2 == 0 else Color("#a9554b"))


func _washing(at: Vector2) -> void:
	var st := _surface(at)
	var xf := _frame(at, GARDEN_YAW)
	for x: float in [-1.75, 1.75]:
		_box(st, xf, Vector3(x, 0.77, 0), Vector3(0.08, 1.62, 0.08), WOOD)
	_beam(st, xf, Vector3(-1.75, 1.5, 0), Vector3(1.75, 1.5, 0), 0.025, 0.025, IVORY)
	for i in 4:
		_box(st, xf, Vector3((i - 1.5) * 0.64, 1.2 + 0.07 * (i % 2), 0.01), Vector3(0.47, 0.59 - 0.14 * (i % 2), 0.038),
			IVORY if i % 2 == 0 else COATS[i])


func _thicket() -> void:
	for i in OLD_HUTS.size():
		_hut(OLD_HUTS[i], i, true)
	var st := _surface(DIRT_PATH[0])
	var previous := PackedVector3Array()
	for i in DIRT_PATH.size():
		var at: Vector2 = DIRT_PATH[i]
		var along := DIRT_PATH[mini(i + 1, DIRT_PATH.size() - 1)] - DIRT_PATH[maxi(i - 1, 0)]
		var across := along.orthogonal().normalized() * (0.62 + float(i % 3) * 0.08)
		var row := PackedVector3Array([_ground(at - across) + Vector3.UP * 0.035,
			_ground(at + across) + Vector3.UP * 0.035])
		if i > 0:
			_panel(st, previous[1], previous[0], row[0], row[1], Color("#79694e"))
		previous = row
	_hoarding()


## A white board facing the avenue, with a square as the parody estate agent's listing photo.
func _hoarding() -> void:
	var st := _surface(HOARDING)
	var xf := _frame(HOARDING, AVENUE_YAW)
	for x: float in [-1.99, 1.99]:
		_box(st, xf, Vector3(x, 1.47, 0.075), Vector3(0.14, 3.03, 0.17), STEEL)
	_box(st, xf, Vector3(0, 2.45, 0), Vector3(5.15, 1.98, 0.15), IVORY)
	_box(st, xf, Vector3(0, 2.45, -0.085), Vector3(4.83, 1.69, 0.045), Color("#d2c981"))
	for i in 3:
		var side: float = [0.61, 0.36, 0.215][i]
		var z := -0.145 - float(i) * 0.034
		_panel(st, xf * Vector3(1.53 - side, 2.45 - side, z), xf * Vector3(1.53 - side, 2.45 + side, z),
			xf * Vector3(1.53 + side, 2.45 + side, z), xf * Vector3(1.53 + side, 2.45 - side, z),
			IVORY if i == 1 else Color("#46664e"))
	for i in POSTER["lines"].size():
		var line: String = POSTER["lines"][i]
		Props.PixelFont.add_quads(st, line, xf * Vector3(0.47, 3.13 - float(i) * 0.36, -0.113),
			-xf.basis.x, Vector3.DOWN, 0.041, Color("#354a3b"), Props.FIXED)


func _station() -> void:
	for spot: Vector3 in STATION_BENCHES:
		_bench(Vector2(spot.x, spot.y), spot.z, Color("#8d9395"), true)
	for at: Vector2 in STATION_BINS:
		_litter_bin(at)
	for at: Vector2 in STATION_LAMPS:
		_lamp(at)
	for at: Vector2 in BOLLARDS:
		_bollard(at)
	for at: Vector2 in BIKE_RACK:
		_bike_stand(at, at != BIKE_RACK[-1])
	for at: Vector2 in TAXIS:
		_taxi(at)
	_kebab_hatch()
	for i in QUEUE.size():
		_person(QUEUE[i], AVENUE_YAW, i + 3)
	for i in TRAVELLERS.size():
		var spot: Vector3 = TRAVELLERS[i]
		_person(Vector2(spot.x, spot.y), spot.z, i + 5, Pose.CASE)
	for i in STATION_SMOKERS.size():
		var spot: Vector3 = STATION_SMOKERS[i]
		_person(Vector2(spot.x, spot.y), spot.z, i + 9, Pose.SMOKE)
	for i in PIGEONS.size():
		_pigeon(PIGEONS[i], i)
	_skip(SKIP)
	_utility_box(UTILITY_BOX)


## Sitting height and the open gap under each slatted back read from both sides.
func _bench(at: Vector2, yaw: float, slat: Color, back: bool) -> void:
	var st := _surface(at)
	var xf := _frame(at, yaw)
	for x: float in [-0.84, 0.84]:
		_box(st, xf, Vector3(x, 0.19, 0), Vector3(0.12, 0.49, 0.38), STEEL)
		if back:
			_beam(st, xf, Vector3(x, 0.32, 0.14), Vector3(x, 0.96, 0.32), 0.065, 0.075, STEEL)
	for z: float in [-0.16, 0.01, 0.18]:
		_box(st, xf, Vector3(0, 0.44, z), Vector3(2.18, 0.088, 0.155), slat)
	if back:
		for y: float in [0.68, 0.87]:
			_box(st, xf, Vector3(0, y, y * 0.28 + 0.01), Vector3(2.18, 0.139, 0.074), slat)


func _litter_bin(at: Vector2) -> void:
	var st := _surface(at)
	var p := _ground(at)
	_round(st, p + Vector3.DOWN * 0.055, 0.85, 0.205, 0.24, DARK)
	_round(st, p + Vector3.UP * 0.79, 0.085, 0.26, 0.25, STEEL)
	Props.box(st, p + Vector3(0, 0.81, -0.245), Vector3(0.27, 0.085, 0.04), Color("#232629"))


## Double arms and flat saucers, 7 m up, with warm undersides in the shared actor material.
func _lamp(at: Vector2) -> void:
	var st := _surface(at)
	var xf := _frame(at, AVENUE_YAW)
	_round(st, xf.origin + Vector3.DOWN * 0.09, 6.79, 0.115, 0.077, STEEL, 6)
	for s: float in [-1.0, 1.0]:
		_beam(st, xf, Vector3(0, 6.55, 0), Vector3(1.18 * s, 6.93, 0), 0.095, 0.096, STEEL)
		var p := xf * Vector3(1.25 * s, 6.86, 0)
		_round(st, p, 0.14, 0.31, 0.26, STEEL)
		for i in 8:
			var a := Vector3(cos(i * TAU / 8), 0, sin(i * TAU / 8)) * 0.275
			var b := Vector3(cos((i + 1) * TAU / 8), 0, sin((i + 1) * TAU / 8)) * 0.275
			_tri(st, p - Vector3.UP * 0.012, p + a - Vector3.UP * 0.012, p + b - Vector3.UP * 0.012,
				Color("#e6dec4"), Props.LIT_SIGN)


func _bollard(at: Vector2) -> void:
	var st := _surface(at)
	var p := _ground(at)
	_round(st, p + Vector3.DOWN * 0.055, 0.87, 0.084, 0.075, DARK, 6)
	_round(st, p + Vector3.UP * 0.70, 0.06, 0.087, 0.087, STEEL, 6)


## One hoop per bicycle. The bike frame is three beams between open polygonal wheels.
func _bike_stand(at: Vector2, occupied: bool) -> void:
	var st := _surface(at)
	var xf := _frame(at, AVENUE_YAW)
	for z: float in [-0.34, 0.34]:
		_beam(st, xf, Vector3(0.32, -0.05, z), Vector3(0.32, 0.76, z), 0.055, 0.063, STEEL)
	_beam(st, xf, Vector3(0.32, 0.72, -0.37), Vector3(0.32, 0.72, 0.37), 0.061, 0.063, STEEL)
	if not occupied:
		return
	var frame_colour := Color("#3c776d") if at.x < BIKE_RACK[1].x else Color("#925c46")
	for z: float in [-0.61, 0.61]:
		var hub := Vector3(0, 0.31, z)
		for i in 8:
			var a := hub + Vector3(0, sin(i * TAU / 8), cos(i * TAU / 8)) * 0.31
			var b := hub + Vector3(0, sin((i + 1) * TAU / 8), cos((i + 1) * TAU / 8)) * 0.31
			_beam(st, xf, a, b, 0.053, 0.055, DARK)
		_beam(st, xf, hub + Vector3(0, -0.28, 0), hub + Vector3(0, 0.27, 0), 0.023, 0.021, STEEL)
	var rear := Vector3(0, 0.31, 0.61)
	var crank := Vector3(0, 0.34, 0.11)
	var seat := Vector3(0, 0.78, 0.28)
	var bars := Vector3(0, 0.86, -0.45)
	_beam(st, xf, rear, crank, 0.047, 0.052, frame_colour)
	_beam(st, xf, rear, seat, 0.048, 0.055, frame_colour)
	_beam(st, xf, crank, seat, 0.048, 0.052, frame_colour)
	_beam(st, xf, crank, bars, 0.046, 0.054, frame_colour)
	_beam(st, xf, seat, bars, 0.048, 0.059, frame_colour)
	_beam(st, xf, bars, Vector3(0, 0.31, -0.61), 0.055, 0.061, frame_colour)
	_box(st, xf, Vector3(0, 0.83, 0.31), Vector3(0.178, 0.051, 0.21), DARK)
	_box(st, xf, Vector3(0, 0.9, -0.45), Vector3(0.42, 0.051, 0.057), STEEL)


## The taxicabs face along the mapped one-way frontage road.
static func standing() -> Array:
	var nose := Vector2(-sin(TAXI_YAW), -cos(TAXI_YAW))
	var rank: Array = []
	for at: Vector2 in TAXIS:
		rank.append(["station taxi", at, nose])
	return rank


func _taxi(at: Vector2) -> void:
	var st := _surface(at)
	var xf := _frame(at, TAXI_YAW)
	var yellow := Color("#caa447")
	_box(st, xf, Vector3(0, 0.55, 0), Vector3(1.76, 0.65, 4.25), yellow)
	_box(st, xf, Vector3(0, 1.045, 0.12), Vector3(1.61, 0.39, 2.18), Color("#4e6168"))
	_box(st, xf, Vector3(0, 1.29, 0.17), Vector3(1.54, 0.145, 1.67), yellow.lightened(0.08))
	_box(st, xf, Vector3(0, 1.46, 0.04), Vector3(0.75, 0.21, 0.27), IVORY)
	Props.PixelFont.add_quads(st, "TAXI", xf * Vector3(-0.276, 1.546, 0.18), xf.basis.x, Vector3.DOWN, 0.024, DARK, Props.FIXED)
	for s: float in [-1.0, 1.0]:
		for z: float in [-1.32, 1.33]:
			_box(st, xf, Vector3(s * 0.78, 0.23, z), Vector3(0.26, 0.52, 0.62), DARK)
		_box(st, xf, Vector3(s * 0.61, 0.63, -2.128), Vector3(0.32, 0.14, 0.07), IVORY)
		_box(st, xf, Vector3(s * 0.63, 0.59, 2.131), Vector3(0.32, 0.14, 0.075), Color("#903f37"))
		_box(st, xf, Vector3(s * 0.816, 1.05, 0.16), Vector3(0.077, 0.36, 0.088), yellow)


func _kebab_hatch() -> void:
	var st := _surface(KEBAB_HATCH)
	var xf := _frame(KEBAB_HATCH, AVENUE_YAW)
	var red := Color("#8c5145")
	_box(st, xf, Vector3(0, 1.22, 0), Vector3(2.17, 2.52, 0.64), red)
	_box(st, xf, Vector3(0, 1.55, 0.329), Vector3(1.85, 0.89, 0.055), Color("#584a3f"), Props.LIT_WINDOW)
	_box(st, xf, Vector3(-0.85, 1.54, 0.373), Vector3(0.15, 0.85, 0.06), IVORY)
	_box(st, xf, Vector3(0, 1.08, 0.51), Vector3(1.97, 0.095, 0.36), STEEL)
	_box(st, xf, Vector3(0, 2.23, 0.37), Vector3(1.97, 0.31, 0.14), DARK)
	Props.PixelFont.add_quads(st, "KEBAB", xf * Vector3(-0.493, 2.35, 0.446), xf.basis.x, Vector3.DOWN,
		0.034, IVORY, Props.LIT_SIGN)


func _pigeon(at: Vector2, i: int) -> void:
	var st := _surface(at)
	var xf := _frame(at, i * 1.7)
	var grey := Color("#85909b").darkened(float(i % 3) * 0.09)
	for x: float in [-0.07, 0.07]:
		_box(st, xf, Vector3(x, 0.045, 0), Vector3(0.04, 0.14, 0.048), Color("#b27572"))
	_box(st, xf, Vector3(0, 0.20, 0.02), Vector3(0.27, 0.23, 0.43), grey)
	_box(st, xf, Vector3(0, 0.29, -0.17), Vector3(0.16, 0.22, 0.16), Color("#68657e"))
	_box(st, xf, Vector3(0.008, 0.39 - float(i % 2) * 0.07, -0.234), Vector3(0.148, 0.145, 0.17), grey.lightened(0.04))
	_box(st, xf, Vector3(0.008, 0.365 - float(i % 2) * 0.07, -0.331), Vector3(0.052, 0.043, 0.072), IVORY)
	_box(st, xf, Vector3(0, 0.177, 0.24), Vector3(0.185, 0.075, 0.21), grey.darkened(0.24))


func _skip(at: Vector2) -> void:
	var st := _surface(at)
	var xf := _frame(at, AVENUE_YAW)
	var red := Color("#92483a")
	var low := PackedVector3Array([Vector3(-1.10, 0.13, -0.73), Vector3(-1.10, 0.13, 0.73),
		Vector3(1.10, 0.13, 0.73), Vector3(1.10, 0.13, -0.73)])
	var rim := PackedVector3Array([Vector3(-1.55, 1.15, -0.86), Vector3(-1.55, 1.15, 0.86),
		Vector3(1.55, 1.15, 0.86), Vector3(1.55, 1.15, -0.86)])
	for i in 4:
		var j := (i + 1) % 4
		_panel(st, xf * low[j], xf * rim[j], xf * rim[i], xf * low[i], red)
		_panel(st, xf * (low[i] * Vector3(0.91, 2.6, 0.91)), xf * (rim[i] * Vector3(0.94, 1, 0.90)),
			xf * (rim[j] * Vector3(0.94, 1, 0.90)), xf * (low[j] * Vector3(0.91, 2.6, 0.91)), red.darkened(0.22))
		_panel(st, xf * rim[j], xf * (rim[j] * Vector3(0.94, 1, 0.90)),
			xf * (rim[i] * Vector3(0.94, 1, 0.90)), xf * rim[i], red.lightened(0.2))
	_box(st, xf, Vector3(0, 0.22, 0), Vector3(2.17, 0.37, 1.38), red.darkened(0.27))
	for x: float in [-0.65, 0.65]:
		_box(st, xf, Vector3(x, 0.03, 0), Vector3(0.17, 0.17, 1.4), DARK)


func _utility_box(at: Vector2) -> void:
	var st := _surface(at)
	var xf := _frame(at, AVENUE_YAW)
	_box(st, xf, Vector3(0, 0.64, 0), Vector3(1.28, 1.39, 0.65), STEEL)
	_box(st, xf, Vector3(0, 0.71, 0.337), Vector3(1.15, 1.17, 0.045), Color("#969c9c"))
	_box(st, xf, Vector3(0.39, 0.74, 0.374), Vector3(0.047, 0.17, 0.053), DARK)


func _offices() -> void:
	for spot: Vector3 in OFFICE_SEATS:
		_bench(Vector2(spot.x, spot.y), spot.z, WOOD.lightened(0.15), false)
	for i in PLANTERS.size():
		_planter(PLANTERS[i], i)
	for i in OFFICE_SMOKERS.size():
		var spot: Vector3 = OFFICE_SMOKERS[i]
		_person(Vector2(spot.x, spot.y), spot.z, i + 1, Pose.SMOKE)
	for i in LUNCH.size():
		var spot: Vector3 = LUNCH[i]
		_person(Vector2(spot.x, spot.y), spot.z, i + 3, Pose.LUNCH)
	for spot: Vector3 in SCOOTERS:
		_scooter(Vector2(spot.x, spot.y), spot.z)
	for i in FLAGS.size():
		_flag(FLAGS[i], i)
	for i in 24:
		var angle := i * TAU / 24.0
		var at := ROUNDABOUT + Vector2.from_angle(angle) * (5.55 + float(i % 2) * 0.17)
		_leaves(_surface(at), _ground(at) + Vector3.UP * 0.30, 0.83, 0.77, LEAVES[2].darkened(float(i % 3) * 0.08))


func _planter(at: Vector2, i: int) -> void:
	var st := _surface(at)
	var p := _ground(at)
	_round(st, p + Vector3.DOWN * 0.045, 0.60, 0.74, 0.82, Color("#5e5955"), 10)
	_round(st, p + Vector3.UP * 0.53, 0.07, 0.746, 0.74, Color("#645140"), 10)
	Props.beam(st, p + Vector3.UP * 0.57, p + Vector3(0.13, 2.31, 0), 0.13, 0.13, WOOD.darkened(0.22))
	_leaves(st, p + Vector3(0.10, 2.39, 0), 0.76, 1.35, LEAVES[i % LEAVES.size()])
	_leaves(st, p + Vector3(-0.33, 2.14, 0.12), 0.52, 1.0, LEAVES[(i + 1) % LEAVES.size()])


func _scooter(at: Vector2, yaw: float) -> void:
	var st := _surface(at)
	var xf := _frame(at, yaw)
	var deck := Color("#657086")
	for z: float in [-0.48, 0.50]:
		_box(st, xf, Vector3(0, 0.085, z), Vector3(0.08, 0.22, 0.21), DARK)
	_box(st, xf, Vector3(0, 0.12, 0.04), Vector3(0.18, 0.09, 0.96), deck)
	_beam(st, xf, Vector3(0, 0.15, -0.49), Vector3(0, 1.02, -0.40), 0.058, 0.06, STEEL)
	_box(st, xf, Vector3(0, 1.02, -0.4), Vector3(0.43, 0.057, 0.058), DARK)


func _flag(at: Vector2, i: int) -> void:
	var st := _surface(at)
	var xf := _frame(at, 0.19)
	_round(st, xf.origin + Vector3.DOWN * 0.06, 6.03, 0.061, 0.042, STEEL, 6)
	for j in 4:
		var a := Vector3(0.035 + j * 0.31, 5.83, sin(j * 1.48 + i) * 0.10)
		var b := Vector3(0.035 + (j + 1) * 0.31, 5.83, sin((j + 1) * 1.48 + i) * 0.10)
		var c := Vector3(0, -0.85, 0)
		var tint := COATS[(i * 3) % COATS.size()].lightened(0.12)
		_panel(st, xf * a, xf * b, xf * (b + c), xf * (a + c), tint)
		var back := Vector3.BACK * 0.018
		_panel(st, xf * (b + back), xf * (a + back), xf * (a + c + back), xf * (b + c + back), tint.darkened(0.1))


func _estate() -> void:
	for i in RECYCLING.size():
		_recycling_bin(RECYCLING[i], i)
	for spot: Vector3 in YARD_BENCHES:
		_bench(Vector2(spot.x, spot.y), spot.z, WOOD, true)
	_trzepak(TRZEPAK)
	for i in CHILDREN.size():
		var spot: Vector3 = CHILDREN[i]
		_person(Vector2(spot.x, spot.y), spot.z, i + 5, Pose.PLAY)
	var walker := Vector2(DOG_WALKER.x, DOG_WALKER.y)
	_person(walker, DOG_WALKER.z, 7, Pose.WALK)
	_dog(DOG, walker, DOG_WALKER.z)


## Paper, glass, metal and plastics, bio, and mixed waste.
func _recycling_bin(at: Vector2, i: int) -> void:
	const COLOURS: Array[Color] = [Color("#3d6d9a"), Color("#467650"), Color("#cbb645"), Color("#775644"), Color("#383839")]
	var st := _surface(at)
	var xf := _frame(at, RECYCLE_YAW)
	var c := COLOURS[i]
	_box(st, xf, Vector3(0, 0.54, 0), Vector3(0.57, 0.93, 0.63), c.darkened(0.1))
	_box(st, xf, Vector3(0, 1.03, -0.015), Vector3(0.64, 0.14, 0.71), c)
	_box(st, xf, Vector3(0, 1.061, 0.351), Vector3(0.24, 0.06, 0.076), DARK)
	for s: float in [-1.0, 1.0]:
		_box(st, xf, Vector3(0.255 * s, 0.093, -0.25), Vector3(0.14, 0.235, 0.19), DARK)


func _trzepak(at: Vector2) -> void:
	var st := _surface(at)
	var xf := _frame(at, YARD_YAW)
	var paint := Color("#728577")
	for x: float in [-1.28, 1.28]:
		_box(st, xf, Vector3(x, 0.99, 0), Vector3(0.083, 2.1, 0.084), paint)
	for y: float in [1.25, 1.99]:
		_box(st, xf, Vector3(0, y, 0), Vector3(2.56, 0.071, 0.073), paint.lightened(0.1))
	_box(st, xf, Vector3(-0.64, 1.6, 0.061), Vector3(0.89, 0.84, 0.051), Color("#8a5445"))
	for y: float in [1.36, 1.42, 1.79, 1.85]:
		_box(st, xf, Vector3(-0.64, y, 0.096), Vector3(0.82, 0.035, 0.027), Color("#b89c74"))


func _dog(at: Vector2, owner: Vector2, yaw: float) -> void:
	var st := _surface(at)
	var xf := _frame(at, yaw)
	var fur := Color("#947254")
	for x: float in [-0.109, 0.109]:
		for z: float in [-0.21, 0.22]:
			_box(st, xf, Vector3(x, 0.15, z), Vector3(0.13, 0.37, 0.12), fur.darkened(0.13))
	_box(st, xf, Vector3(0, 0.37, 0), Vector3(0.29, 0.31, 0.65), fur)
	_box(st, xf, Vector3(0.006, 0.47, -0.35), Vector3(0.235, 0.23, 0.28), fur.lightened(0.1))
	_box(st, xf, Vector3(0.006, 0.42, -0.51), Vector3(0.14, 0.12, 0.14), DARK)
	for x: float in [-0.09, 0.09]:
		_box(st, xf, Vector3(x, 0.57, -0.31), Vector3(0.075, 0.18, 0.105), fur.darkened(0.24))
	_beam(st, xf, Vector3(0, 0.405, 0.25), Vector3(0.13, 0.61, 0.59), 0.061, 0.071, fur)
	var walker := _frame(owner, yaw)
	Props.beam(st, xf * Vector3(0.10, 0.46, -0.24), walker * Vector3(0.29, 0.87, 0.0), 0.022, 0.022, DARK)


## Connected limbs give silhouettes for a stride, a gardener's reach and a child's lifted arms.
## Props are held in the same pose as hands, suitcases rolling behind the walkers.
func _person(at: Vector2, yaw: float, i: int, pose := Pose.WAIT, on_platform := false) -> void:
	var st := _surface(at)
	var xf := _frame(at, yaw)
	if on_platform:
		var top: float = map.platform_top(at.x, at.y)
		if not is_nan(top):
			xf.origin.y = maxf(xf.origin.y, top)
	var shirt := COATS[i % COATS.size()]
	var trousers := TROUSERS[i % TROUSERS.size()]
	var skin := SKINS[(i * 2) % SKINS.size()]
	var walking := pose == Pose.WALK or pose == Pose.CASE
	var seated := pose == Pose.SIT
	var bending := pose == Pose.BEND
	var child := pose == Pose.PLAY
	var scale_height := 0.74 if child else 1.0
	var hip := Vector3(0, 0.83 * scale_height if not seated else 0.48, 0.0)
	var chest := Vector3(0, 1.36 * scale_height, 0.0)
	if seated:
		chest.y = 1.02
	elif bending:
		chest = Vector3(0, 1.07, -0.38)
	_beam(st, xf, hip, chest, 0.405 * scale_height, 0.27, shirt)
	for s: float in [-1.0, 1.0]:
		var foot := Vector3(s * 0.11, -0.035, s * 0.31 if walking else (-0.31 if seated else 0.02 * s))
		var knee := Vector3(s * 0.111, hip.y * 0.53, foot.z * 0.73 - 0.07)
		if seated:
			knee = Vector3(s * 0.111, 0.40, -0.35)
		_beam(st, xf, foot, knee, 0.145, 0.154, trousers)
		_beam(st, xf, knee, hip + Vector3(s * 0.117, 0.05, 0.014), 0.159, 0.162, trousers)
		_box(st, xf, foot + Vector3(0, 0.027, -0.045), Vector3(0.147, 0.079, 0.255), DARK)
		var arm := chest + Vector3(s * 0.218 * scale_height, -0.02, 0.011)
		var elbow := arm + Vector3(s * 0.061, -0.23, -0.017 if not walking else -0.10 * s)
		var hand := elbow + Vector3(s * 0.008, -0.23, -0.05)
		if bending or pose == Pose.LUNCH:
			hand = elbow + Vector3(-s * 0.085, 0.03, -0.25)
		elif pose == Pose.SMOKE and s > 0:
			hand = chest + Vector3(0.10, 0.115, -0.195)
		elif child and s > 0:
			elbow = arm + Vector3(0.125, 0.09, -0.091)
			hand = elbow + Vector3(0.012, 0.225, -0.065)
		_beam(st, xf, arm, elbow, 0.117, 0.126, shirt)
		_beam(st, xf, elbow, hand, 0.103, 0.111, shirt)
		_box(st, xf, hand, Vector3(0.097, 0.083, 0.084), skin)
		if pose == Pose.SMOKE and s > 0:
			_box(st, xf, hand + Vector3(-0.041, 0.013, -0.061), Vector3(0.019, 0.019, 0.09), IVORY)
	var head := chest + Vector3(0, 0.155 * scale_height, -0.072 if bending else -0.009)
	_box(st, xf, head, Vector3(0.25, 0.266, 0.241) * scale_height, skin)
	_box(st, xf, head + Vector3(0, 0.136, 0.016) * scale_height, Vector3(0.257, 0.072, 0.252) * scale_height,
		Color("#534035").darkened(float(i % 3) * 0.15))
	if pose == Pose.CASE:
		_suitcase(st, xf, at, yaw)
	elif pose == Pose.LUNCH:
		_box(st, xf, Vector3(0, chest.y - 0.22, -0.264), Vector3(0.4, 0.12, 0.26), IVORY)
		_box(st, xf, Vector3(0, chest.y - 0.14, -0.269), Vector3(0.405, 0.046, 0.27), Color("#a3794c"))
	elif seated:
		_box(st, xf, Vector3(0.002, 0.216, 0.045), Vector3(0.39, 0.48, 0.32), WOOD)


func _suitcase(st: SurfaceTool, xf: Transform3D, at: Vector2, yaw: float) -> void:
	var offset := xf.basis * Vector3(0.35, 0, 0.55)
	var bag := _frame(at + Vector2(offset.x, offset.z), yaw)
	_box(st, bag, Vector3(0, 0.30, 0), Vector3(0.36, 0.53, 0.27), Color("#657480"))
	_box(st, bag, Vector3(0, 0.04, 0.103), Vector3(0.28, 0.15, 0.12), DARK)
	Props.beam(st, bag * Vector3(0, 0.53, 0), xf * Vector3(0.291, 0.89, 0.018), 0.052, 0.043, STEEL)
