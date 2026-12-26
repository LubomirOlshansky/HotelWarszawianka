extends "res://scripts/place.gd"
## Francuska on Saska Kępa and Rondo Waszyngtona as they stand in 2026 (street photos of May and November 2026, the view
## from above): the café gardens along the street, first of all the one on the corner of Walecznych under rows
## of small bright parasols; the shrubs in the roundabout's two lawns, the orange flower pots along its
## pavements and the pale glass-sided stairs down to the passages under it. The houses are the street sets
## francuska_* and rondo_waszyngtona; gardens, parked cars and trees are map data (tools/saska_ground.py).

const Props := preload("res://scripts/props.gd")

const CREAM := Color("#e9dfc4")
const WHITE := Color("#f1efe9")
const SAND := Color("#dccaa4")
const GREEN := Color("#5e8a5a")
const RED := Color("#b8483c")
const POT := Color("#c8683a")
const CONCRETE := Color("#cdc8bd")
const LEAVES: Array[Color] = [Color("#3f6330"), Color("#4b7038"), Color("#375a2c")]
const BRIGHT: Array[Color] = [Color("#d9534a"), Color("#4a8fc4"), Color("#e6b84a"), Color("#e58fa8"), Color("#5fae7c"), Color("#f0ece0"), Color("#d97a3c")]
const COOL: Array[Color] = [Color("#5b7fc0"), Color("#d58fb4"), Color("#8a78b8"), Color("#7fb2d6")]

## Tables under a square parasol: x, z, turn (degrees), canopy.
const TABLES := [
	[1993.2, -232.4, 18.0, WHITE], [1994.4, -228.7, 18.0, WHITE], [1996.8, -221.4, 18.0, WHITE], [1998.0, -217.8, 18.0, WHITE],
	[2002.0, -143.0, 20.0, SAND], [2003.2, -139.6, 20.0, SAND], [2004.4, -136.2, 20.0, SAND],
	[2093.4, 26.4, 20.0, WHITE], [2094.8, 30.4, 20.0, WHITE],
	[2058.5, -41.0, 22.0, GREEN], [2058.9, -37.8, 22.0, GREEN], [2095.6, 45.6, 21.0, CREAM], [2096.4, 49.2, 21.0, CREAM], [2097.3, 52.8, 21.0, CREAM],
	[2108.6, 89.6, 21.0, RED], [2123.2, 123.6, 20.0, SAND], [2124.9, 127.2, 20.0, SAND], [2127.9, 138.0, 20.0, SAND],
	[2140.9, 169.2, 22.0, RED], [2139.7, 172.8, 22.0, RED], [2148.5, 193.6, 23.0, GREEN], [2150.0, 197.2, 23.0, GREEN], [2151.5, 200.8, 23.0, GREEN],
	[2136.7, 203.0, 23.0, WHITE], [2141.4, 214.0, 23.0, CREAM], [2143.1, 217.6, 23.0, CREAM], [2144.7, 221.2, 23.0, CREAM],
]
## Rows of small round parasols: first x, z, step along the row, rows and their step, count, palette (0 bright, 1 cool).
const PARASOLS := [
	[2035.0, -126.8, 0.6, 1.61, 6, -1.61, 0.6, 2, 0],
	[2040.0, -112.9, 1.72, -0.55, 6, 0.4, 1.35, 2, 1],
]
## Timber floors under the parasols of the Walecznych corner, a low hedge along the kerb side and one end: middle, turn of the long side,
## length, width; the white pavilion at the north end of the first: middle, turn, length, width.
const DECKS := [[2035.7, -122.5, 69.5, 11.0, 3.9], [2044.5, -113.6, -18.0, 10.8, 3.4]]
const PAVILION := [2031.5, -131.8, 69.5, 6.4, 3.0]
## The shrubs in the two lawns: middle, half axes, turn, how many heaps.
const SHRUBS := [[1897.9, -450.2, 10.5, 8.4, 12.0, 26], [1895.2, -470.9, 8.4, 2.6, -6.0, 9]]
## Flower pots: from x, z to x, z, count.
const POTS := [
	[1873.8, -496.2, 1888.4, -499.0, 6], [1925.2, -484.6, 1926.8, -479.8, 3], [1931.0, -468.2, 1934.6, -457.0, 6],
	[1903.2, -417.0, 1916.6, -421.8, 6],
]
## Stairs to the passages: middle, turn of their long side off +x (degrees), length, width.
const STAIRS := [
	[1846.8, -488.5, 275.0, 7.5, 3.2], [1836.2, -477.0, 163.0, 7.5, 3.0], [1840.2, -457.8, 156.0, 7.5, 3.0],
	[1846.8, -443.0, 160.0, 7.5, 3.0], [1853.0, -434.2, 160.0, 7.5, 3.2], [1880.0, -409.5, 22.0, 7.5, 3.4],
]


func build() -> void:
	var rondo := _tool()
	for s: Array in SHRUBS:
		_shrubs(rondo, s)
	for p: Array in POTS:
		var n := int(p[4])
		for k in n:
			var t := float(k) / (n - 1)
			_pot(rondo, _at(lerpf(p[0], p[2], t), lerpf(p[1], p[3], t)), k)
	for s: Array in STAIRS:
		_stairs(rondo, _at(s[0], s[1], s[2]), s[3], s[4])
	pour(rondo, true, "SaskaRondo", Vector2(1890.0, -450.0))

	var summer := _tool()
	for t: Array in TABLES:
		Props.add_cafe_set(summer, _at(t[0], t[1], t[2]), t[3])
	for d: Array in DECKS:
		_deck(summer, _at(d[0], d[1], d[2]), d[3], d[4])
	_pavilion(summer, _at(PAVILION[0], PAVILION[1], PAVILION[2]), PAVILION[3], PAVILION[4])
	for g: Array in PARASOLS:
		for row in int(g[7]):
			for k in int(g[4]):
				var palette: Array[Color] = BRIGHT if int(g[8]) == 0 else COOL
				_parasol(summer, _at(g[0] + g[2] * k + g[5] * row, g[1] + g[3] * k + g[6] * row), palette[(k * 3 + row * 2) % palette.size()])
	pour_summer(summer, true, "SaskaCafes", Vector2(2035.0, -120.0))


## A small round parasol over a stool-high table: eight sides, a pointed top.
func _parasol(st: SurfaceTool, at: Transform3D, canopy: Color) -> void:
	Props.obox(st, at * Vector3(0, 1.1, 0), at.basis, Vector3(0.06, 2.2, 0.06), Color("#6a5a48"))
	Props.obox(st, at * Vector3(0, 0.68, 0), at.basis, Vector3(0.6, 0.06, 0.6), Color("#e9e4d8"))
	for side: float in [-0.55, 0.55]:
		Props.obox(st, at * Vector3(0, 0.23, side), at.basis, Vector3(0.36, 0.46, 0.32), Color("#8a5a34"))
	var top := at * Vector3(0, 2.62, 0)
	for k in 8:
		var a := at * Vector3(cos(k * TAU / 8.0) * 0.98, 2.12, sin(k * TAU / 8.0) * 0.98)
		var b := at * Vector3(cos((k + 1) * TAU / 8.0) * 0.98, 2.12, sin((k + 1) * TAU / 8.0) * 0.98)
		var n := (b - top).cross(a - top).normalized()
		Props.tri(st, top, a, b, n if n.y > 0.0 else -n, canopy if k % 2 == 0 else canopy.lightened(0.1))


func _deck(st: SurfaceTool, at: Transform3D, length: float, width: float) -> void:
	Props.obox(st, at * Vector3(0, 0.03, 0), at.basis, Vector3(length, 0.14, width), Color("#a9835a"))
	Props.obox(st, at * Vector3(0, 0.45, width * 0.5 + 0.2), at.basis, Vector3(length, 0.9, 0.45), LEAVES[0])
	Props.obox(st, at * Vector3(length * 0.5 + 0.2, 0.42, 0), at.basis, Vector3(0.45, 0.88, width), LEAVES[1])


## A light café pavilion: a white frame with a pale canvas roof and open bays.
func _pavilion(st: SurfaceTool, at: Transform3D, length: float, width: float) -> void:
	Props.obox(st, at * Vector3(0, 0.015, 0), at.basis, Vector3(length, 0.14, width), Color("#a9835a"))
	Props.obox(st, at * Vector3(0, 2.75, 0), at.basis, Vector3(length + 0.4, 0.22, width + 0.4), WHITE)
	Props.obox(st, at * Vector3(0, 2.95, 0), at.basis, Vector3(length - 0.8, 0.2, width - 0.8), WHITE.lightened(0.3))
	for k in 4:
		for side: float in [-1.0, 1.0]:
			Props.obox(st, at * Vector3((k / 3.0 - 0.5) * (length - 0.2), 1.4, side * (width * 0.5 - 0.1)), at.basis, Vector3(0.14, 2.7, 0.14), WHITE)
	Props.obox(st, at * Vector3(0, 0.5, 0), at.basis, Vector3(length - 1.4, 0.9, 1.0), Color("#c9b48c"))


## Heaps of clipped shrubs filling an oval, higher in the middle.
func _shrubs(st: SurfaceTool, s: Array) -> void:
	var frame := _at(s[0], s[1], s[4])
	var n := int(s[5])
	for k in n:
		var r := sqrt((k + 0.5) / n)
		var turn := k * 2.39996
		var h := 1.5 - 0.7 * r
		var size := 3.6 - 0.8 * r
		var at := frame * Transform3D(Basis(Vector3.UP, turn), Vector3(cos(turn) * r * float(s[2]), 0.0, sin(turn) * r * float(s[3])))
		var green := LEAVES[k % LEAVES.size()]
		var sunk := 0.04 + 0.03 * k  # every heap stands a little deeper than the last, so no two share a face
		Props.obox(st, at * Vector3(0, (h - sunk) * 0.5, 0), at.basis, Vector3(size, h + sunk, size * 0.85), green)
		Props.obox(st, at * Vector3(0.2, h, 0.1), at.basis * Basis(Vector3.UP, 0.7), Vector3(size * 0.62, 0.5, size * 0.6), green.lightened(0.07))


## A square terracotta pot with a clump of flowers.
func _pot(st: SurfaceTool, at: Transform3D, k: int) -> void:
	Props.obox(st, at * Vector3(0, 0.36, 0), at.basis, Vector3(1.0, 0.72, 1.0), POT)
	Props.obox(st, at * Vector3(0, 0.86, 0), at.basis, Vector3(0.86, 0.34, 0.86), Color("#4f7a3a"))
	Props.obox(st, at * Vector3(0.05, 1.08, 0), at.basis * Basis(Vector3.UP, 0.6), Vector3(0.5, 0.2, 0.5), Color("#d8485a") if k % 2 == 0 else Color("#e8a13a"))


## A stair down to the passage: a dark opening with three steps in sight, pale walls on three sides with
## milky glass panels over them, a steel rail on top.
func _stairs(st: SurfaceTool, at: Transform3D, length: float, width: float) -> void:
	Props.obox(st, at * Vector3(0, -0.01, 0), at.basis, Vector3(length, 0.22, width), Color("#2c2d30"))
	for k in 4:
		Props.obox(st, at * Vector3(length * 0.5 - 0.35 - k * 0.6, 0.12 - k * 0.0125, 0), at.basis, Vector3(0.5, 0.18 - k * 0.025, width - 0.7), CONCRETE.darkened(0.12 * k))
	for side: float in [-1.0, 1.0]:
		_wall(st, at * Transform3D(Basis.IDENTITY, Vector3(0, 0, side * width * 0.5)), length)
	_wall(st, at * Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-length * 0.5, -0.05, 0)), width)


func _wall(st: SurfaceTool, at: Transform3D, length: float) -> void:
	Props.obox(st, at * Vector3(0, 0.25, 0), at.basis, Vector3(length + 0.3, 0.5, 0.35), CONCRETE)
	var n := maxi(2, roundi(length / 2.1))
	for k in n:
		Props.obox(st, at * Vector3((k + 0.5) * length / n - length * 0.5, 0.85, 0), at.basis, Vector3(length / n - 0.18, 0.62, 0.07), Color("#dfe6e4"))
	Props.obox(st, at * Vector3(0, 1.22, 0), at.basis, Vector3(length + 0.2, 0.09, 0.12), Color("#8f959a"))


## A frame on the ground at x, z, turned by `turn` degrees (its x runs from +x towards +z).
func _at(x: float, z: float, turn := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, -deg_to_rad(turn)), Vector3(x, float(map.terrain_height(x, z)), z))


func _tool() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st
