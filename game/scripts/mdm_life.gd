extends "res://scripts/place.gd"
## What makes Plac Konstytucji (MDM) live, round the square itself (F, 2026-12-22: "decide what to add so
## that it feels alive"; the place of a still reel). mdm_square.gd owns the pub, the bays and the car
## park's bollards; this script owns the long pavements and the streets and yards behind the blocks:
##  1. the red slab pattern of the two pavements: squares, diamonds and bars down their middle, a circle
##     in a square at each end (3D view's top pictures, local refs/mdm/);
##  2. people on the pavements and two news kiosks on Marszałkowska;
##  3. summer only: the white pagoda tents of the square's fair and café tables under parasols;
##  4. the parked cars along the east block's colonnade and in the yards.
## The young trees and pale slabs are map data (tools/mdm_square_ground.py). Every spot was picked clear of
## lanes, the cycle path, buildings, lamps, trees and the map's own cars; check_place_scripts.gd holds the
## cars to it. Everything static is poured: no draw call of its own.

const Props := preload("res://scripts/props.gd")
const Models := preload("res://scripts/models.gd")

const ANCHOR := Vector2(-525.0, 1340.0)   # mdm_square.gd's: one batch for the whole square
## The square's own axis, along the long pavements (south-south-east) and across them (east).
const ALONG := Vector2(0.349, 0.937)
const ACROSS := Vector2(0.937, -0.349)

## The two pavements' middle lines (centres of the end squares) and the side their walls stand on.
const PATTERNS := [
	[Vector2(-514.0, 1201.0), Vector2(-481.0, 1294.0), 1.0],
	[Vector2(-602.0, 1232.0), Vector2(-567.0, 1325.0), -1.0],
]
const RED_SLAB := Color("#b0614f")
const PATTERN_LIFT := 0.075   # over the footways' slabs (map_builder.gd Y_PATH)
const LINE_W := 0.6
const END_HALF := 4.2
const BAY := 11.0             # metres from one square of the pattern to the next

const TENTS: Array[Vector2] = [
	Vector2(-513.62, 1198.01), Vector2(-512.12, 1202.04), Vector2(-510.62, 1206.07), Vector2(-506.12, 1218.16),
	Vector2(-504.61, 1222.19), Vector2(-503.11, 1226.22), Vector2(-497.11, 1242.33), Vector2(-495.61, 1246.36),
	Vector2(-494.11, 1250.39), Vector2(-509.59, 1196.51), Vector2(-508.09, 1200.54), Vector2(-506.06, 1205.98),
	Vector2(-504.56, 1210.0), Vector2(-499.71, 1223.03), Vector2(-498.21, 1227.06), Vector2(-492.21, 1243.17),
	Vector2(-490.71, 1247.2), Vector2(-500.47, 1209.55), Vector2(-498.97, 1213.57), Vector2(-497.47, 1217.6),
]
const TENT_SIDE := 3.9
const TENT_CLOTH := Color("#f3f1ea")
const TENT_WARES: Array[Color] = [Color("#c8553d"), Color("#e0a93b"), Color("#5d8a4a"), Color("#4a7fa5"), Color("#b96a8c")]

const CAFES_WEST: Array[Vector2] = [
	Vector2(-606.1, 1240.57), Vector2(-604.98, 1243.57), Vector2(-603.87, 1246.57), Vector2(-597.17, 1264.56),
	Vector2(-596.05, 1267.55), Vector2(-594.93, 1270.55), Vector2(-590.46, 1282.55), Vector2(-589.35, 1285.54),
	Vector2(-588.23, 1288.54), Vector2(-603.17, 1240.12), Vector2(-602.06, 1243.12), Vector2(-600.94, 1246.12),
	Vector2(-595.36, 1261.11), Vector2(-594.24, 1264.11), Vector2(-593.12, 1267.1), Vector2(-587.54, 1282.1),
	Vector2(-586.42, 1285.09), Vector2(-585.3, 1288.09),
]
const CAFES_EAST: Array[Vector2] = [
	Vector2(-486.95, 1264.65), Vector2(-485.83, 1267.65), Vector2(-484.71, 1270.65), Vector2(-478.01, 1288.64),
	Vector2(-484.14, 1263.6), Vector2(-483.02, 1266.6), Vector2(-481.27, 1271.29), Vector2(-475.06, 1287.96),
]
const PARASOL_BLUE := Color("#2f6da8")
const PARASOL_SAND := Color("#e6d9bd")

const KIOSKS := [[-560.0, 1142.0, 1.927], [-563.0, 1152.0, 1.927]]

## People: x, z, yaw.
const PEOPLE := [
	[-514.28, 1219.06, 3.48], [-514.99, 1219.31, 3.19], [-500.6, 1246.73, 0.08], [-511.79, 1222.38, 0.12],
	[-510.77, 1220.29, 0.17], [-485.35, 1260.14, 3.08], [-492.97, 1256.68, 0.1], [-492.22, 1256.6, 0.37],
	[-481.02, 1267.51, 3.01], [-494.92, 1260.88, 0.27], [-506.69, 1236.62, 3.26], [-481.62, 1286.52, 3.7],
	[-482.26, 1286.91, 3.8], [-495.25, 1253.69, 0.21], [-491.46, 1280.44, 0.56], [-490.83, 1280.04, 0.61],
	[-492.57, 1276.44, 0.15], [-491.83, 1276.33, 0.06], [-507.67, 1226.12, 3.96], [-494.94, 1230.09, 0.15],
	[-494.2, 1229.98, 0.12], [-513.25, 1208.26, 0.19], [-512.52, 1208.12, -0.09], [-506.97, 1229.58, 0.3],
	[-506.25, 1229.37, 0.55], [-519.12, 1208.06, 0.45], [-498.95, 1249.6, -0.02], [-491.01, 1266.63, 0.33],
	[-490.31, 1266.38, 0.28], [-501.33, 1215.55, 0.36], [-500.63, 1215.29, 0.21], [-512.4, 1219.02, 0.27],
	[-511.38, 1226.19, 3.96], [-482.79, 1273.72, 0.35], [-591.41, 1247.95, 0.19], [-575.15, 1301.55, 3.53],
	[-584.17, 1293.4, 3.95], [-584.69, 1293.95, 4.24], [-569.4, 1315.86, 0.25], [-581.47, 1300.59, 0.73],
	[-588.65, 1272.63, 3.93], [-589.18, 1273.16, 3.63], [-579.92, 1315.78, 3.11], [-572.39, 1298.85, 0.74],
	[-571.83, 1298.34, 0.84], [-587.19, 1258.51, 3.91], [-587.73, 1259.03, 3.66], [-586.04, 1295.06, 3.61],
	[-586.71, 1295.39, 3.52], [-577.89, 1299.33, 0.15], [-577.14, 1299.22, -0.1], [-572.48, 1316.81, 0.64],
	[-571.88, 1316.36, 0.48], [-580.97, 1272.01, -0.07], [-579.07, 1302.9, 3.41], [-587.12, 1270.0, 0.49],
	[-593.15, 1275.74, 0.23], [-592.42, 1275.57, 0.35], [-588.42, 1251.67, 0.57], [-592.69, 1258.65, 3.78],
	[-573.69, 1119.46, 3.85], [-574.26, 1119.95, 4.01], [-554.86, 1166.38, 0.47], [-554.19, 1166.04, 0.71],
	[-571.57, 1111.72, 3.93], [-575.88, 1110.24, 3.14], [-578.4, 1101.95, 0.29], [-566.82, 1134.4, 3.9],
	[-567.37, 1134.92, 3.95], [-579.31, 1100.92, -0.07], [-561.33, 1159.22, 3.32], [-562.06, 1159.36, 3.04],
	[-588.3, 1065.49, 0.66], [-571.75, 1125.53, 0.62], [-538.98, 1387.24, 0.47], [-522.06, 1430.87, 3.37],
	[-524.8, 1431.93, 3.4], [-525.53, 1432.12, 3.12], [-521.19, 1431.41, 3.22], [-521.31, 1430.32, 0.78],
	[-520.78, 1429.79, 0.56], [-543.29, 1384.37, 3.02],
]
const SHIRTS: Array[Color] = [Color("#e9e4d8"), Color("#3f6f9f"), Color("#c8553d"), Color("#2f3a4a"), Color("#e0b04a"),
		Color("#6a8f5b"), Color("#b98ba5"), Color("#8a8f98"), Color("#d8dde2")]
const TROUSERS: Array[Color] = [Color("#2d3440"), Color("#4a5a73"), Color("#6b5d4d"), Color("#1f2328"), Color("#b8ab92")]

## Parked cars: x, z, yaw. Diagonal along the east block's colonnade, then the yards.
const CARS := [
	[-466.44, 1391.79, 1.32], [-465.43, 1394.51, 1.32], [-463.42, 1399.95, 1.32], [-461.42, 1405.39, 1.32],
	[-460.41, 1408.11, 1.32], [-458.4, 1413.55, 1.32], [-457.4, 1416.27, 1.32], [-455.39, 1421.72, 1.32],
	[-454.38, 1424.44, 1.32], [-453.38, 1427.16, 1.32], [-452.38, 1429.88, 1.32], [-450.37, 1435.32, 1.32],
	[-448.36, 1440.76, 1.32], [-447.35, 1443.48, 1.32], [-446.35, 1446.2, 1.32], [-445.34, 1448.92, 1.32],
	[-444.34, 1451.64, 1.32], [-443.33, 1454.36, 1.32], [-418.24, 1413.18, 1.93], [-417.3, 1415.71, 1.93],
	[-416.36, 1418.24, 1.93], [-415.42, 1420.77, 1.93], [-413.54, 1425.84, 1.93], [-412.6, 1428.37, 1.93],
	[-411.66, 1430.9, 1.93], [-410.72, 1433.43, 1.93], [-409.78, 1435.96, 1.93], [-408.84, 1438.49, 1.93],
	[-407.9, 1441.02, 1.93], [-406.02, 1446.08, 1.93], [-405.08, 1448.62, 1.93], [-403.2, 1453.68, 1.93],
	[-402.26, 1456.21, 1.93], [-400.38, 1461.27, 1.93], [-433.25, 1398.6, 0.36], [-431.44, 1403.48, 0.36],
	[-429.63, 1408.35, 0.36], [-424.2, 1422.98, 0.36], [-418.77, 1437.6, 0.36], [-416.96, 1442.48, 0.36],
	[-415.15, 1447.35, 0.36], [-413.34, 1452.22, 0.36], [-411.53, 1457.1, 0.36], [-649.84, 1106.71, 1.93],
	[-648.92, 1109.15, 1.93], [-648.01, 1111.58, 1.93], [-647.1, 1114.02, 1.93], [-645.27, 1118.89, 1.93],
	[-644.36, 1121.32, 1.93], [-642.53, 1126.19, 1.93], [-641.62, 1128.62, 1.93], [-640.71, 1131.06, 1.93],
	[-638.88, 1135.93, 1.93], [-637.97, 1138.36, 1.93], [-637.06, 1140.8, 1.93], [-636.14, 1143.23, 1.93],
	[-634.32, 1148.1, 1.93], [-633.4, 1150.53, 1.93], [-401.75, 1381.4, 1.93], [-400.79, 1383.92, 1.93],
	[-398.89, 1388.97, 1.93], [-397.93, 1391.5, 1.93], [-396.98, 1394.03, 1.93], [-396.03, 1396.55, 1.93],
	[-395.08, 1399.08, 1.93], [-391.26, 1409.18, 1.93], [-390.31, 1411.71, 1.93], [-388.4, 1416.76, 1.93],
	[-387.45, 1419.29, 1.93], [-386.5, 1421.81, 1.93], [-384.59, 1426.87, 1.93], [-383.64, 1429.39, 1.93],
	[-382.68, 1431.92, 1.93],
]
const CAR_PAINTS: Array[Color] = [
	Color("#e6e4de"), Color("#2c3036"), Color("#c2c5c9"), Color("#8e2e2a"), Color("#70757c"),
	Color("#213554"), Color("#d6d8dc"), Color("#4a5360"), Color("#b8ad96"), Color("#345040"),
]


func build() -> void:
	var flat := _tool()
	for p: Array in PATTERNS:
		_pattern(flat, p[0], p[1], p[2])
	pour(flat, false, "MdmLifePaving", ANCHOR)

	var st := _tool()
	for i in PEOPLE.size():
		var p: Array = PEOPLE[i]
		Props.add_person(st, _at(Vector2(p[0], p[1]), p[2]), SHIRTS[(i * 5) % SHIRTS.size()],
				TROUSERS[(i * 3) % TROUSERS.size()], i % 11 == 4)
		count += 1
	for k: Array in KIOSKS:
		Props.add_kiosk(st, _at(Vector2(k[0], k[1]), k[2]))
		count += 1
	pour(st, true, "MdmLife", ANCHOR)

	var summer := _tool()
	for i in TENTS.size():
		_tent(summer, TENTS[i], i)
	for i in CAFES_WEST.size():
		_cafe(summer, CAFES_WEST[i], PARASOL_BLUE, i)
	for i in CAFES_EAST.size():
		_cafe(summer, CAFES_EAST[i], PARASOL_SAND, i)
	pour_summer(summer, true, "MdmLifeSummer", ANCHOR)

	var parked: Callable = ctx.get("parked", Callable())
	if parked.is_valid():
		var spots: Array[Transform3D] = []
		var paints: Array[Color] = []
		for i in CARS.size():
			var c: Array = CARS[i]
			spots.append(_at(Vector2(c[0], c[1]), float(c[2]) + (PI if (i * 7) % 5 == 0 else 0.0)))
			paints.append(CAR_PAINTS[(i * 7 + i / 3) % CAR_PAINTS.size()])
		parked.call(spots, Models.parked_painted_mesh(), Models.material(), paints)


func _tool() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


func _ground(p: Vector2) -> float:
	return float(map.terrain_height(p.x, p.y))


func _at(p: Vector2, yaw := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, _ground(p), p.y))


## The square's axis as a turn: a model's x runs across the pavement, its z along it.
static func _axis_yaw() -> float:
	return atan2(ALONG.x, ALONG.y)


## One pavement's pattern: end squares with a circle and a diamond, between them a square every BAY
## joined by a bar, and long rectangles by the wall (`wall` +1 east, -1 west).
func _pattern(st: SurfaceTool, from: Vector2, to: Vector2, wall: float) -> void:
	var u := (to - from).normalized()
	var v := Vector2(u.y, -u.x)
	for c: Vector2 in [from, to]:
		_frame(st, c, u, v, END_HALF, END_HALF)
		_ngon(st, c, u, v, END_HALF * 0.84, 16)
		_ngon(st, c, u, v, END_HALF * 0.52, 4)
	var clear := from.distance_to(to) - 2.0 * END_HALF - LINE_W
	var bays := roundi(clear / BAY)
	var step := clear / bays
	var edge := 2.4 + LINE_W * 0.5
	for k in bays:
		var c := from + u * (END_HALF + LINE_W * 0.5 + step * (k + 0.5))
		_frame(st, c, u, v, 2.4, 2.4)
		_line(st, c - u * step * 0.5, c - u * edge)
		_line(st, c + u * edge, c + u * step * 0.5)
		_frame(st, c + v * wall * 6.6, u, v, 4.2, 1.5)
		count += 1


func _frame(st: SurfaceTool, c: Vector2, u: Vector2, v: Vector2, hu: float, hv: float) -> void:
	var w := LINE_W * 0.5
	var inner: Array[Vector2] = []
	var outer: Array[Vector2] = []
	for k: Array in [[-1.0, -1.0], [1.0, -1.0], [1.0, 1.0], [-1.0, 1.0]]:
		inner.append(c + u * (hu - w) * k[0] + v * (hv - w) * k[1])
		outer.append(c + u * (hu + w) * k[0] + v * (hv + w) * k[1])
	_band(st, inner, outer)


func _ngon(st: SurfaceTool, c: Vector2, u: Vector2, v: Vector2, r: float, sides: int) -> void:
	var w := LINE_W * 0.5 / cos(PI / sides)
	var inner: Array[Vector2] = []
	var outer: Array[Vector2] = []
	for i in sides:
		var d := u * cos(TAU * i / sides) + v * sin(TAU * i / sides)
		inner.append(c + d * (r - w))
		outer.append(c + d * (r + w))
	_band(st, inner, outer)


## The closed red line between two rings of corners: mitred, so no two of its slabs overlap.
func _band(st: SurfaceTool, inner: Array[Vector2], outer: Array[Vector2]) -> void:
	for i in inner.size():
		var j := (i + 1) % inner.size()
		_slab(st, inner[i], inner[j], outer[j], outer[i])


func _line(st: SurfaceTool, a: Vector2, b: Vector2) -> void:
	var span := a.distance_to(b)
	if span < 0.05:
		return
	var side := (b - a).orthogonal() / span * LINE_W * 0.5
	_slab(st, a - side, b - side, b + side, a + side)


## A red slab a-b-c-d (a to b is its length) on the ground, in pieces of at most 3 m so that it
## follows the slope.
func _slab(st: SurfaceTool, a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> void:
	var pieces := ceili(d.distance_to(c) / 3.0)
	for i in pieces:
		var s := float(i) / pieces
		var t := float(i + 1) / pieces
		var p: Array[Vector3] = []
		for q: Vector2 in [a.lerp(b, s), a.lerp(b, t), d.lerp(c, t), d.lerp(c, s)]:
			p.append(Vector3(q.x, _ground(q) + PATTERN_LIFT, q.y))
		# up-facing whichever way the corners run
		if (p[2] - p[0]).cross(p[1] - p[0]).y < 0.0:
			p.reverse()
		Props.tri(st, p[0], p[1], p[2], Vector3.UP, RED_SLAB)
		Props.tri(st, p[0], p[2], p[3], Vector3.UP, RED_SLAB)


## A white pagoda tent: four legs, a valance, a roof drawn up to a point, a counter with wares inside.
func _tent(st: SurfaceTool, at: Vector2, i: int) -> void:
	var xf := _at(at, _axis_yaw())
	var h := TENT_SIDE * 0.5
	var turn := xf.basis
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			Props.obox(st, xf * Vector3(sx * (h - 0.06), 1.15, sz * (h - 0.06)), turn, Vector3(0.1, 2.3, 0.1), TENT_CLOTH.darkened(0.1))
	for k in 4:
		var q := turn * Basis(Vector3.UP, k * PI * 0.5)
		Props.obox(st, xf.origin + q * Vector3(0, 2.32, h), q, Vector3(TENT_SIDE + 0.06, 0.36, 0.05), TENT_CLOTH)
	# the roof bends in halfway up, as a stretched cloth does
	var low := _ring(xf, h + 0.05, 2.5)
	var mid := _ring(xf, h * 0.42, 3.15)
	var top := xf * Vector3(0, 4.3, 0)
	for k in 4:
		var j := (k + 1) % 4
		var tone := TENT_CLOTH if k % 2 == 0 else TENT_CLOTH.darkened(0.04)
		_face(st, low[k], low[j], mid[j], xf.origin, tone)
		_face(st, low[k], mid[j], mid[k], xf.origin, tone)
		_face(st, mid[k], mid[j], top, xf.origin, tone)
	Props.obox(st, xf * Vector3(-0.9, 0.45, 0), turn, Vector3(0.7, 0.9, TENT_SIDE - 0.7), Color("#d9d2c2"))
	for k in 4:
		Props.obox(st, xf * Vector3(-0.9, 1.0, (k - 1.5) * 0.75), turn, Vector3(0.5, 0.22, 0.5), TENT_WARES[(i + k) % TENT_WARES.size()])
	count += 1


static func _ring(xf: Transform3D, r: float, y: float) -> Array[Vector3]:
	return [xf * Vector3(-r, y, -r), xf * Vector3(r, y, -r), xf * Vector3(r, y, r), xf * Vector3(-r, y, r)]


## A triangle that looks away from the tent's middle whichever way its corners run.
static func _face(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, foot: Vector3, col: Color) -> void:
	var n := (c - a).cross(b - a).normalized()
	if n.dot((a + b + c) / 3.0 - foot - Vector3(0, 2.0, 0)) < 0.0:
		Props.tri(st, a, c, b, -n, col)
	else:
		Props.tri(st, a, b, c, n, col)


## A café table with its parasol, and a guest on every second chair.
func _cafe(st: SurfaceTool, at: Vector2, parasol: Color, i: int) -> void:
	var xf := _at(at, _axis_yaw())
	Props.add_cafe_set(st, xf, parasol)
	if i % 3 != 2:
		var side := 1.0 if i % 2 == 0 else -1.0
		var guest := xf * Transform3D(Basis(Vector3.UP, 0.0 if side > 0.0 else PI), Vector3(0.95, 0, 0.5 * side))
		Props.add_person(st, guest, SHIRTS[(i * 4 + 1) % SHIRTS.size()], TROUSERS[i % TROUSERS.size()])
	count += 1
