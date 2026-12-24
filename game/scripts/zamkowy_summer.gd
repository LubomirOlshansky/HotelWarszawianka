extends "res://scripts/place.gd"
## Plac Zamkowy's summer (2026-12-24, the reel frame of the square): what stands there from spring to
## autumn and goes in Zima. The Christmas tree, its lights and its crowd are the winter half
## (landmarks/old_town.gd, zamkowy_christmas.gd). From the 3D view through the reel's own camera:
##  1. the big café garden before the brick-red house: two long white awnings over rows of tables,
##     hedges in boxes round it, and the small garden under two white tents by the lime house;
##  2. the leaves of the oak in its round bench, over the bare limbs the site draws all year;
##  3. the market tents on Krakowskie Przedmieście by St Anne's, the obwarzanki and flower stalls;
##  4. the dark joints and the bollards of that pavement, and the old walls' two brick bands across the
##     square, whole (the walks drawn over the map's own bands cut them up). Under the snow in Zima.
## All year: the round trees in tubs along the arcade of Krakowskie Przedmieście 66 (their leaves go).
## Static and poured: no draw call of its own. Nothing here is solid, like the other squares' gardens.

const Props := preload("res://scripts/props.gd")
const Models := preload("res://scripts/models.gd")
const Landmarks := preload("res://scripts/landmarks.gd")

const ANCHOR := Vector2(-705.0, -1500.0)
## The brick-red house's front corner by Piwna, the way along the fronts, the way out to the square.
const HOUSE := Vector2(-711.7, -1549.7)
const ALONG := Vector2(0.687, -0.727)
const OUT := Vector2(0.727, 0.687)
const CLOTH := Color("#f3efe4")
const FRAME := Color("#4a4c4f")
const HEDGE := Color("#4d7f3c")
const BOX := Color("#5b4a3c")
const LEAF: Array[Color] = [Color("#4f8a3a"), Color("#5c9842"), Color("#6aa64a"), Color("#467c36")]
const SHIRTS: Array[Color] = [Color("#e9e4d8"), Color("#3f6f9f"), Color("#c8553d"), Color("#2f3a4a"), Color("#e0b04a"),
		Color("#6a8f5b"), Color("#b98ba5"), Color("#d8dde2")]
const TROUSERS: Array[Color] = [Color("#2d3440"), Color("#4a5a73"), Color("#6b5d4d"), Color("#b8ab92")]

## The long awnings: [metres along the fronts from, to, metres out from them].
const AWNINGS := [[0.5, 17.5, 9.0], [2.5, 19.5, 16.6]]
## The two tents by the lime house, and the market's: x, z, yaw.
const TENTS := [[-731.0, -1514.6, 0.75], [-727.8, -1511.2, 0.75], [-692.8, -1308.6, 0.28], [-687.6, -1307.0, 0.28],
		[-694.6, -1329.4, 0.28], [-689.4, -1330.4, 0.28], [-683.6, -1271.6, 0.28], [-678.4, -1273.0, 0.28],
		[-679.4, -1257.4, 0.28], [-674.2, -1258.8, 0.28]]
## The old walls' bands: from, to (tools/plac_zamkowy_ground.py LINES).
const BANDS := [[-731.6, -1493.4, -678.6, -1472.0], [-729.0, -1508.4, -677.2, -1477.4]]
## Krakowskie's wide pavement: the kerb side and the arcade side, north to south.
const PAVEMENT := [Vector2(-698.6, -1315.6), Vector2(-678.4, -1244.8), Vector2(-683.6, -1320.0), Vector2(-663.0, -1249.0)]
## The arcade's line, north to south, and the trees along it (metres from its north end).
const ARCADE := Vector2(-684.1, -1326.0)
const ARCADE_ALONG := Vector2(0.275, 0.961)
const TUB_TREES := [6.0, 11.5, 17.0, 22.5, 28.0, 33.5]

var _summer: SurfaceTool
var _rng := RandomNumberGenerator.new()


func build() -> void:
	_rng.seed = 1596
	_summer = _tool()
	for a: Array in AWNINGS:
		_awning(a[0], a[1], a[2])
	_hedges()
	for t: Array in TENTS:
		_tent(_at(Vector2(t[0], t[1]), t[2]))
	Props.add_ice_cream_cart(_summer, _at(Vector2(-707.0, -1404.0), 0.4), Color("#d8574a"))
	Props.add_flower_stall(_summer, _at(Vector2(-697.5, -1383.0), 1.8))
	var oak: Vector2 = Landmarks.ZAMKOWY_OAK
	var foot := _at(oak).origin
	for c: Array in [[0.0, 10.4, 0.0, 4.6], [-3.1, 8.6, 1.2, 3.5], [3.0, 8.9, 1.6, 3.4], [0.8, 8.8, -3.2, 3.5], [-1.4, 12.9, -0.8, 3.1], [1.9, 12.3, 1.0, 2.9]]:
		_leaves(foot + Vector3(c[0], c[1], c[2]), c[3])
	_bands()
	pour_summer(_summer, true, "ZamkowySummer", ANCHOR)

	var tubs := _tool()
	_summer = _tool()
	for m: float in TUB_TREES:
		var at := _at(ARCADE + ARCADE_ALONG * m)
		Props.obox(tubs, at * Vector3(0, 0.35, 0), at.basis, Vector3(1.1, 0.7, 1.1), BOX)
		Props.obox(tubs, at * Vector3(0, 1.5, 0), at.basis, Vector3(0.18, 1.9, 0.18), Color("#5d4a3a"))
		_leaves(at * Vector3(0, 3.5, 0), 1.45)
		count += 1
	pour(tubs, true, "ZamkowyTubs", ARCADE)
	pour_summer(_summer, true, "ZamkowyTubLeaves", ARCADE)


func _tool() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


func _at(p: Vector2, yaw := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, map.ground_height(p.x, p.y), p.y))


func _garden(along: float, out: float) -> Transform3D:
	return _at(HOUSE + ALONG * along + OUT * out, atan2(ALONG.x, ALONG.y))


## Flat stones laid over the paving, in pieces short enough to follow the ground.
func _strip(a: Vector2, b: Vector2, wide: float, col: Color) -> void:
	var n := ceili(a.distance_to(b) / 3.0)
	var turn := Basis(Vector3.UP, atan2(b.x - a.x, b.y - a.y))
	for k in n:
		var p := a.lerp(b, (k + 0.5) / n)
		Props.obox(_summer, Vector3(p.x, map.ground_height(p.x, p.y) + 0.05, p.y), turn, Vector3(wide, 0.05, a.distance_to(b) / n), col)


func _bands() -> void:
	for l: Array in BANDS:
		_strip(Vector2(l[0], l[1]), Vector2(l[2], l[3]), 1.3, Color("#a5574a"))
	for k in 14:
		var u := (k + 0.5) / 14.0
		_strip(PAVEMENT[0].lerp(PAVEMENT[1], u), PAVEMENT[2].lerp(PAVEMENT[3], u), 0.42, Color("#8f8272"))
	for k in 30:
		var p := PAVEMENT[0].lerp(PAVEMENT[1], (k + 0.5) / 30.0)
		Props.obox(_summer, _at(p) * Vector3(0, 0.45, 0), Basis.IDENTITY, Vector3(0.26, 0.9, 0.26), FRAME)


## A long white awning on dark posts, a shallow ridge down its middle, tables and guests under its edge.
func _awning(from: float, to: float, out: float) -> void:
	var mid := _garden((from + to) * 0.5, out)
	var half := (to - from) * 0.5
	for side: float in [-1.0, 1.0]:
		var tilt := mid.basis * Basis(Vector3.BACK, -side * 0.16)
		Props.obox(_summer, mid * Vector3(side * 1.1, 2.86, 0), tilt, Vector3(2.26, 0.07, half * 2.0), CLOTH if side > 0.0 else CLOTH.darkened(0.05))
		Props.obox(_summer, mid * Vector3(side * 2.2, 2.58, 0), mid.basis, Vector3(0.05, 0.28, half * 2.0), CLOTH.darkened(0.08))
	var n := roundi(half * 2.0 / 4.2)
	for k in n + 1:
		var z := -half + 0.1 + (half * 2.0 - 0.2) * k / n
		Props.obox(_summer, mid * Vector3(0, 1.45, z), mid.basis, Vector3(0.12, 2.9, 0.12), FRAME)
	var i := 0
	var at := from + 1.0
	while at < to - 0.4:
		for side: float in [-1.6, 1.6]:
			_table(_garden(at, out + side), i)
			i += 1
		at += 2.1


## A table for four without a parasol of its own, and guests on some of its chairs.
func _table(xf: Transform3D, i: int) -> void:
	Props.obox(_summer, xf * Vector3(0, 0.37, 0), xf.basis, Vector3(0.1, 0.74, 0.1), FRAME)
	Props.obox(_summer, xf * Vector3(0, 0.75, 0), xf.basis, Vector3(0.8, 0.05, 0.8), Color("#efe9dc"))
	for s: float in [-1.0, 1.0]:
		Props.obox(_summer, xf * Vector3(0, 0.23, s * 0.72), xf.basis, Vector3(0.44, 0.46, 0.42), Color("#8a5a34"))
		Props.obox(_summer, xf * Vector3(0, 0.66, s * 0.92), xf.basis, Vector3(0.44, 0.44, 0.05), Color("#8a5a34"))
	if i % 3 != 2:
		var s := 1.0 if i % 2 == 0 else -1.0
		var guest := xf * Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(0, -0.4, 0.74 * s))
		Props.add_person(_summer, guest, SHIRTS[(i * 5 + 1) % SHIRTS.size()], TROUSERS[i % TROUSERS.size()])
	count += 1


## Clipped hedges in boxes round the big garden, with gaps to walk in by.
func _hedges() -> void:
	for line: Array in [[-0.6, 6.4, -0.6, 19.4], [20.8, 6.4, 20.8, 19.4], [0.6, 19.6, 19.6, 19.6]]:
		var a := Vector2(line[0], line[1])
		var b := Vector2(line[2], line[3])
		var n := roundi(a.distance_to(b) / 2.1)
		for k in n:
			if k % 4 == 3:
				continue
			var p := a.lerp(b, (k + 0.5) / n)
			var xf := _garden(p.x, p.y)
			var long := absf(a.x - b.x) > 1.0
			var size := Vector3(0.5, 0.4, 1.8) if long else Vector3(1.8, 0.4, 0.5)
			Props.obox(_summer, xf * Vector3(0, 0.2, 0), xf.basis, size, BOX)
			Props.obox(_summer, xf * Vector3(0, 0.68, 0), xf.basis, size * Vector3(0.9, 1.4, 0.9), HEDGE.lightened(0.06 * (k % 3)))


## A white pagoda tent on four posts, 4 m across, a table in its shade.
func _tent(xf: Transform3D) -> void:
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			Props.obox(_summer, xf * Vector3(sx * 1.94, 1.15, sz * 1.94), xf.basis, Vector3(0.1, 2.3, 0.1), CLOTH.darkened(0.12))
	var low := _square(xf, 2.05, 2.4)
	var mid := _square(xf, 0.9, 3.0)
	var top := xf * Vector3(0, 4.0, 0)
	for k in 4:
		var j := (k + 1) % 4
		var tone := CLOTH if k % 2 == 0 else CLOTH.darkened(0.05)
		_face(low[k], low[j], mid[j], xf * Vector3(0, 1.0, 0), tone)
		_face(low[k], mid[j], mid[k], xf * Vector3(0, 1.0, 0), tone)
		_face(mid[k], mid[j], top, xf * Vector3(0, 1.0, 0), tone)
		var turn := xf.basis * Basis(Vector3.UP, k * PI * 0.5)
		Props.obox(_summer, xf.origin + turn * Vector3(0, 2.26, 2.02), turn, Vector3(4.1, 0.3, 0.05), CLOTH)
	_table(xf, count)


static func _square(xf: Transform3D, r: float, y: float) -> Array[Vector3]:
	return [xf * Vector3(-r, y, -r), xf * Vector3(r, y, -r), xf * Vector3(r, y, r), xf * Vector3(-r, y, r)]


## A triangle that looks away from `from` whichever way its corners run.
func _face(a: Vector3, b: Vector3, c: Vector3, from: Vector3, col: Color) -> void:
	var n := (c - a).cross(b - a).normalized()
	if n.dot((a + b + c) / 3.0 - from) < 0.0:
		Props.tri(_summer, a, c, b, -n, col)
	else:
		Props.tri(_summer, a, b, c, n, col)


## One faceted ball of leaves like the city's own trees: a ring at the waist, one above, one below.
func _leaves(c: Vector3, r: float) -> void:
	var rings: Array = []
	var turn := _rng.randf() * TAU
	for ring: Array in [[-0.62, 0.66], [0.05, 1.0], [0.66, 0.7]]:
		var pts: Array[Vector3] = []
		turn += PI / 7.0  # each ring half a step on: the sides lie in even triangles
		for k in 7:
			var a := turn + TAU * k / 7.0
			var rr := r * float(ring[1]) * _rng.randf_range(0.9, 1.08)
			pts.append(c + Vector3(cos(a) * rr, r * float(ring[0]), sin(a) * rr))
		rings.append(pts)
	var top := c + Vector3(0, r, 0)
	var low := c - Vector3(0, r * 0.92, 0)
	for k in 7:
		var j := (k + 1) % 7
		for i in 2:
			var tone := LEAF[(k + i * 2 + int(r * 3.0)) % LEAF.size()]
			_face(rings[i][k], rings[i][j], rings[i + 1][j], c, tone)
			_face(rings[i][k], rings[i + 1][j], rings[i + 1][k], c, tone)
		_face(rings[2][k], rings[2][j], top, c, LEAF[(k + 1) % LEAF.size()].lightened(0.06))
		_face(rings[0][k], rings[0][j], low, c, LEAF[3].darkened(0.1))
