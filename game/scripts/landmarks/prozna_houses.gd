extends "res://scripts/landmarks/shared.gd"
## The houses of Próżna, Zielna and Bagno (square E7,
## 2026-12-26). One quiet site per house, shapes from the 3D view and the laser heights, fronts from
## street photos (docs/landmarks/specs/<key>.md). Heights are metres over the house's lowest ground.


const PZ_WOLANOWSKI: PackedVector2Array = [
	Vector2(-1323.3, -265.5), Vector2(-1360.9, -249.8), Vector2(-1362.9, -250.5), Vector2(-1371.5, -266.6),
	Vector2(-1366.3, -268.4), Vector2(-1367.2, -271.0), Vector2(-1360.4, -274.6), Vector2(-1359.0, -274.4),
	Vector2(-1355.4, -266.9), Vector2(-1347.0, -271.8), Vector2(-1346.2, -271.0), Vector2(-1330.4, -277.8),
	Vector2(-1332.6, -282.1), Vector2(-1333.7, -287.6), Vector2(-1348.3, -282.4), Vector2(-1351.6, -292.7),
	Vector2(-1344.6, -294.6), Vector2(-1343.5, -290.5), Vector2(-1328.8, -293.3)
]
const PZ_BOWS: PackedVector2Array = [
	Vector2(-1323.3, -265.5), Vector2(-1300.0, -275.0), Vector2(-1300.5, -279.1), Vector2(-1307.7, -299.7),
	Vector2(-1325.3, -293.9), Vector2(-1328.2, -291.1)
]
const PZ_PROZNA10: PackedVector2Array = [
	Vector2(-1307.6, -299.4), Vector2(-1309.3, -305.1), Vector2(-1299.5, -308.6), Vector2(-1292.2, -292.1),
	Vector2(-1288.5, -282.3), Vector2(-1296.4, -280.7), Vector2(-1300.5, -279.1)
]
const PZ_NOZYK: PackedVector2Array = [
	Vector2(-1356.3, -238.6), Vector2(-1317.9, -254.6), Vector2(-1311.0, -237.3), Vector2(-1330.1, -229.8),
	Vector2(-1331.6, -233.6), Vector2(-1334.7, -234.8), Vector2(-1339.9, -234.5), Vector2(-1341.6, -232.8),
	Vector2(-1350.5, -228.2)
]
const PZ_PROZNA7: PackedVector2Array = [
	Vector2(-1317.9, -254.6), Vector2(-1281.8, -269.4), Vector2(-1280.4, -265.8), Vector2(-1276.3, -255.5),
	Vector2(-1280.2, -253.4), Vector2(-1279.4, -249.8), Vector2(-1311.0, -237.3)
]
const PZ_PROZNA_EAST: PackedVector2Array = [
	Vector2(-1236.2, -281.5), Vector2(-1235.4, -279.7), Vector2(-1232.2, -271.4), Vector2(-1246.6, -265.6),
	Vector2(-1247.0, -266.4), Vector2(-1261.2, -260.6), Vector2(-1261.6, -261.5), Vector2(-1276.3, -255.5),
	Vector2(-1280.4, -265.8), Vector2(-1265.6, -271.8), Vector2(-1265.1, -270.8), Vector2(-1250.9, -276.6),
	Vector2(-1250.5, -275.7)
]
const PZ_CORNER_OFFICE: PackedVector2Array = [
	Vector2(-1235.4, -279.7), Vector2(-1229.1, -283.3), Vector2(-1224.7, -285.4), Vector2(-1220.9, -286.8),
	Vector2(-1218.1, -287.7), Vector2(-1213.9, -286.4), Vector2(-1208.8, -286.3), Vector2(-1205.8, -278.1),
	Vector2(-1201.5, -267.9), Vector2(-1225.5, -259.0), Vector2(-1229.5, -269.6), Vector2(-1232.2, -271.4)
]
const PZ_MALA_PASTA: PackedVector2Array = [
	Vector2(-1194.0, -248.1), Vector2(-1185.6, -225.4), Vector2(-1202.0, -219.3), Vector2(-1205.3, -228.1),
	Vector2(-1207.2, -227.4), Vector2(-1208.7, -231.4), Vector2(-1211.2, -235.5), Vector2(-1208.4, -236.5),
	Vector2(-1210.6, -242.2)
]
const PZ_BAGNO: PackedVector2Array = [
	Vector2(-1185.6, -225.4), Vector2(-1179.2, -208.6), Vector2(-1179.6, -208.5), Vector2(-1195.6, -202.6),
	Vector2(-1195.9, -203.3), Vector2(-1199.8, -213.7), Vector2(-1202.0, -219.3)
]
const PZ_SQUARE_EAST: PackedVector2Array = [
	Vector2(-1350.5, -228.2), Vector2(-1340.5, -232.2), Vector2(-1332.4, -212.9), Vector2(-1329.9, -213.9),
	Vector2(-1321.0, -193.4), Vector2(-1334.6, -187.4)
]
const PZ_SQUARE_NORTH: PackedVector2Array = [
	Vector2(-1371.5, -266.6), Vector2(-1373.3, -270.9), Vector2(-1374.2, -270.6), Vector2(-1381.7, -290.8),
	Vector2(-1381.9, -293.9), Vector2(-1368.8, -298.5), Vector2(-1365.6, -288.8), Vector2(-1360.4, -274.6),
	Vector2(-1367.2, -271.0), Vector2(-1366.3, -268.4)
]
const PZ_NORTH_TOWER: PackedVector2Array = [
	Vector2(-1381.9, -313.0), Vector2(-1392.5, -341.6), Vector2(-1386.5, -343.8), Vector2(-1387.0, -345.2),
	Vector2(-1383.1, -346.5), Vector2(-1382.6, -345.1), Vector2(-1375.2, -347.7), Vector2(-1362.8, -316.1),
	Vector2(-1371.5, -312.8), Vector2(-1373.5, -313.1), Vector2(-1374.5, -315.7)
]
## Królewska 45: the same block as 47, moved one yard east.
const PZ_EAST_TOWER: PackedVector2Array = [
	Vector2(-1333.5, -336.9), Vector2(-1343.9, -365.3), Vector2(-1338.0, -367.5), Vector2(-1338.5, -368.8),
	Vector2(-1335.1, -370.0), Vector2(-1334.6, -368.8), Vector2(-1327.2, -371.4), Vector2(-1314.7, -340.0),
	Vector2(-1323.0, -336.9), Vector2(-1324.9, -337.1), Vector2(-1325.9, -339.7)
]
const PZ_ZIELNA45: PackedVector2Array = [
	Vector2(-1253.9, -341.1), Vector2(-1247.7, -343.4), Vector2(-1248.2, -344.8), Vector2(-1244.3, -346.3),
	Vector2(-1243.7, -344.6), Vector2(-1236.0, -347.5), Vector2(-1224.2, -315.6), Vector2(-1232.7, -312.5),
	Vector2(-1234.0, -315.8), Vector2(-1243.2, -312.3)
]
const PZ_ZIELNA45_SHOP: PackedVector2Array = [
	Vector2(-1243.2, -312.3), Vector2(-1234.0, -315.8), Vector2(-1232.7, -312.5), Vector2(-1234.1, -312.0),
	Vector2(-1231.9, -306.4), Vector2(-1243.1, -301.9), Vector2(-1246.9, -311.0)
]


func _find_prozna_houses() -> void:
	_pz_find("prozna_14", &"_build_prozna_14", [Vector2(-1346, -271)], [PZ_WOLANOWSKI], ["b1399"])
	_pz_find("prozna_12", &"_build_prozna_12", [Vector2(-1313, -286)], [PZ_BOWS])
	_pz_find("prozna_10", &"_build_prozna_10", [Vector2(-1298, -291)], [PZ_PROZNA10])
	_pz_find("prozna_9", &"_build_prozna_9", [Vector2(-1334, -243)], [PZ_NOZYK])
	_pz_find("prozna_7", &"_build_prozna_7", [Vector2(-1300, -252)], [PZ_PROZNA7])
	_pz_find("prozna_5", &"_build_prozna_5", [Vector2(-1259, -269)], [PZ_PROZNA_EAST])
	_pz_find("zielna_41_43", &"_build_zielna_41_43", [Vector2(-1219, -278)], [PZ_CORNER_OFFICE])
	_pz_find("zielna_37", &"_build_zielna_37", [Vector2(-1199, -234)], [PZ_MALA_PASTA])
	_pz_find("zielna_37b", &"_build_zielna_37b", [Vector2(-1190, -215)], [PZ_BAGNO])
	_pz_find("plac_grzybowski_2", &"_build_plac_grzybowski_2", [Vector2(-1339, -213)], [_pz_square_east_plan()])
	_pz_find("plac_grzybowski_6", &"_build_plac_grzybowski_6", [Vector2(-1374, -285)], [PZ_SQUARE_NORTH])
	_pz_find("krolewska_47", &"_build_krolewska_47", [Vector2(-1377, -328)], [PZ_NORTH_TOWER])
	_pz_find("krolewska_45", &"_build_krolewska_45", [Vector2(-1329, -353)], [PZ_EAST_TOWER])
	_pz_find("zielna_45", &"_build_zielna_45", [Vector2(-1236, -332), Vector2(-1241, -309)],
			[PZ_ZIELNA45, PZ_ZIELNA45_SHOP])



## A house takes the mapped outlines its `anchors` stand in; `rings` are its own plans, for picking.
func _pz_find(key: String, make: StringName, anchors: Array, rings: Array, photo_fronts: Array = []) -> void:
	var zones: Array = []
	for at: Vector2 in anchors:
		var ring := _tallest_at(at)
		if ring.size() < 3:
			return
		zones.append(ring)
		# The map drops its own house by its vertex mean and the measured roof by the middle of its
		# box; either can fall outside a bent outline.
		var box := Rect2(ring[0], Vector2.ZERO)
		for p in ring:
			box = box.expand(p)
		for middle: Vector2 in [_centre(ring), box.get_center()]:
			if not Geometry2D.is_point_in_polygon(middle, ring):
				zones.append(_square(middle, 0.6))
	_add_site(key, zones)
	sites[-1]["box"] = sites[-1]["box"].grow(1.8)
	sites[-1]["make"] = make
	sites[-1]["quiet"] = true
	sites[-1]["pick_id"] = 0
	var picks: Array[PackedVector2Array] = []
	picks.assign(rings)
	sites[-1]["pick_rings"] = picks
	if not photo_fronts.is_empty():
		sites[-1]["replaces_photo_fronts"] = photo_fronts


const PZ_DARK_GLASS := Color("#4a5861")
const PZ_CREAM_FRAME := Color("#ede9df")
const PZ_ZINC_ROOF := Color("#555a62")
const PZ_IRONWORK := Color("#3e3d3d")
const PZ_SHOP_GLOW := Color("#ffd69b")


## Streets and courts take their own outward axis, including outlines with mixed winding.
func _pz_edge(ring: PackedVector2Array, edge: int, profile := "flats_warm") -> float:
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	kit_night(profile)
	if profile == "flats_warm":
		kit_flat(6.0)
	return width


func _pz_rows(first: float, step: float, count: int) -> Array[float]:
	var rows: Array[float] = []
	for level in count:
		rows.append(_g + first + step * level)
	return rows


## Plain openings for backs and courts, where trim and balcony positions are unverified.
func _pz_yard(ring: PackedVector2Array, edges: Array, rows: Array, glass: Color, height := 1.45, course := 3.5,
		profile := "flats_warm") -> void:
	for edge: int in edges:
		var width := _pz_edge(ring, edge, profile)
		var bays := floori(width / course)
		var centres: Array[float] = []
		for bay in bays:
			centres.append(width * (float(bay) + 0.5) / bays)
		kit_panes(centres, rows, 1.15, height, glass, 0.05, profile != "public_dark")


## A seamed hip above a four-sided roof bay. a–b is the street eave.
func _pz_hip(ring: PackedVector2Array, eave: float, ridge: float, hip: float, roof: Color) -> void:
	var near_end := (ring[0] + ring[3]) * 0.5
	var far_end := (ring[1] + ring[2]) * 0.5
	var left := near_end.lerp(far_end, hip)
	var right := far_end.lerp(near_end, hip)
	_mh_slope(ring[0], ring[1], right, left, eave, eave, ridge, ridge, roof, 1.85)
	_pz_hip_end(ring[1], ring[2], right, eave, ridge, roof.darkened(0.06))
	_mh_slope(ring[2], ring[3], left, right, eave, eave, ridge, ridge, roof, 1.85)
	_pz_hip_end(ring[3], ring[0], left, eave, ridge, roof.darkened(0.06))


## Each hip end is one triangular sheet, between the seamed long slopes.
func _pz_hip_end(a: Vector2, b: Vector2, c: Vector2, eave: float, ridge: float, roof: Color) -> void:
	var pa := Vector3(a.x, _g + eave, a.y)
	var pb := Vector3(b.x, _g + eave, b.y)
	var pc := Vector3(c.x, _g + ridge, c.y)
	var out := (pb - pa).cross(pc - pa).normalized()
	_tri(pa, pb, pc, out if out.y > 0.0 else -out, roof, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


## Skew roof sheets use separate triangle normals on either side of their diagonal.
func _pz_roof_panel(a: Vector2, b: Vector2, c: Vector2, d: Vector2, eave: float, ridge: float, roof: Color) -> void:
	_pz_hip_end(a, b, c, eave, ridge, roof)
	_pz_hip_end(c, d, a, ridge, eave, roof)


## Four pitched sides up to a sheet-metal attic deck.
func _pz_mansard(ring: PackedVector2Array, eave: float, high: float, recess: float, roof: Color) -> void:
	var inner := _ring_out(ring, -recess)
	for i in ring.size():
		var next := (i + 1) % ring.size()
		_mh_slope(ring[i], ring[next], inner[next], inner[i], eave, eave, high, high, roof, 1.6)
	_cap(kit_ccw(inner), _g + high, roof.lightened(0.13))


func _pz_awning(u: float, half_width: float, y: float, depth: float, canvas: Color) -> void:
	var a := _w(u - half_width, 0.07)
	var b := _w(u + half_width, 0.07)
	var c := _w(u + half_width, depth)
	var d := _w(u - half_width, depth)
	_two_sided(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y),
			Vector3(c.x, y - 0.54, c.y), Vector3(d.x, y - 0.54, d.y), canvas)
	_kquad(u - half_width, u + half_width, y - 0.72, y - 0.54, depth, canvas.darkened(0.06))


## Wolanowski. The wrap hides the upstairs masonry, leaving the old balconies and brick foot visible.
func _build_prozna_14(_site: Dictionary) -> void:
	var ring := PZ_WOLANOWSKI
	var plaster := Color("#7e695e")
	var brick := Color("#865c4b")
	var wrap := Color("#b9ac95")
	_g = _ground_under(ring)
	_prism(ring, _g - 0.8, _g + 21.2, plaster, PZ_ZINC_ROOF, M_STONE, M_STONE)
	_collide(ring)
	# The square end hipped into the street run. The rear range closes only the far side of the yard.
	var join := ring[8]
	var front := PackedVector2Array([ring[1], ring[0], Vector2(-1326.0, -279.4), join])
	var west := PackedVector2Array([ring[1], ring[3], ring[6], join])
	var rear := PackedVector2Array([ring[14], Vector2(-1333.4, -286.8), Vector2(-1334.2, -291.2),
			Vector2(-1349.2, -287.8)])
	_pz_hip(front, 21.2, 25.3, 0.13, PZ_ZINC_ROOF)
	# Near the bevel the eave and ridge are skew. Each sheet gets its own plane.
	var ridge_a := Vector2(-1361.9, -256.8)
	var ridge_b := Vector2(-1364.6, -266.7)
	_pz_roof_panel(west[0], west[1], ridge_b, ridge_a, 21.2, 24.2, PZ_ZINC_ROOF.darkened(0.08))
	_pz_roof_panel(west[2], west[3], ridge_a, ridge_b, 21.2, 24.2, PZ_ZINC_ROOF)
	_pz_hip_end(west[1], west[2], ridge_b, 21.2, 24.2, PZ_ZINC_ROOF)
	_pz_hip_end(west[3], west[0], ridge_a, 21.2, 24.2, PZ_ZINC_ROOF)
	_pz_hip(rear, 21.2, 23.3, 0.21, PZ_ZINC_ROOF.lightened(0.08))
	_pz_yard(ring, [4, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17], _pz_rows(5.6, 3.6, 4), Color("#594d47"), 1.45, 3.5, "public_dark")
	for side: Array in [[0, 12, [2, 6, 10]], [1, 0, []], [2, 5, [1, 3]]]:
		_pz_wolanowski_face(ring, side[0], side[1], side[2], brick, wrap)
	_pz_edge(ring, 0, "public_dark")
	for u: float in [5.9, 20.1, 35.0]:
		kit_chimney(u, -6.0, _g + 23.0, 2.8, brick, 1.4, PZ_ZINC_ROOF)


func _pz_wolanowski_face(ring: PackedVector2Array, edge: int, bays: int, balconies: Array, brick: Color, wrap: Color) -> void:
	var width := _pz_edge(ring, edge, "public_dark")
	var g := _g
	var steel := Color("#65706c")
	_kquad(0.02, width - 0.02, g - 0.55, g + 4.2, 0.035, brick)
	kit_ledge(0.07, width - 0.07, g + 20.9, 0.26, wrap.darkened(0.16), 0.29)
	for y: float in [0.45, 0.93, 1.4, 1.93, 2.44, 2.9, 3.47, 4.01]:
		_kquad(0.05, width - 0.05, g + y, g + y + 0.065, 0.065, brick.lightened(0.22))
	_kbox(0.02, width - 0.02, 0.04, 1.55, g + 4.1, g + 4.21, steel.darkened(0.23))
	if bays == 0:
		_kquad(0.02, width - 0.02, g + 4.2, g + 20.9, 0.04, wrap.darkened(0.08))
		return
	var span := width / bays
	# Weathering follows the cloth panels, with darker repairs around the old balcony slots.
	for panel in bays:
		var start := maxf(0.02, panel * span)
		var end := minf(width - 0.02, (panel + 1) * span)
		var tint := wrap.darkened(0.025 * posmod(panel * 5 + edge, 7))
		_kquad(start, end, g + 4.2, g + 9.9, 0.04, tint.darkened(0.09))
		_kquad(start, end, g + 9.9, g + 16.6, 0.04, tint)
		_kquad(start, end, g + 16.6, g + 20.9, 0.04, tint.lightened(0.045))
	for k in bays:
		var u := (float(k) + 0.5) * span
		kit_face(0.085)
		kit_gateway(u, g + 0.24, 2.55, minf(0.83, span * 0.27), brick.lightened(0.3), true, 6)
		_kquad(u - 0.66, u + 0.66, g + 0.28, g + 1.1, 0.17, Color("#948572"))
		kit_face(0.04)
		for floor in 4:
			var y := g + 5.45 + float(floor) * 3.8
			var stain := wrap.darkened(0.10 + 0.035 * posmod(k + 3 * floor, 4))
			_kquad(u - 0.55, u + 0.55, y, y + 2.25, 0.086, stain)
			_kquad(u - 0.025, u + 0.025, y, y + 2.25, 0.12, wrap.lightened(0.03))
		for floor: int in [0, 1]:
			if balconies.has(k) and (floor == 1 or k != 6):
				kit_balcony_run(u - 0.97, u + 0.97, g + 8.25 + 3.8 * floor, Rail.IRON,
						PZ_IRONWORK, Color("#62584d"), 0.68)
		var seam := float(k) * span + 0.11
		_kbox(seam, seam + 0.07, 0.1, 1.6, g + 4.04, g + 4.1, steel)
		_kquad(seam, seam + 0.025, g + 4.27, g + 20.8, 0.082, wrap.darkened(0.13))
		if k % 2 == 0:
			_kquad(u + 0.68, u + 1.03, g + 5.1, g + 20.55, 0.073, wrap.darkened(0.08))
	kit_face(0.0)


## Próżna 12. Bowed bays on the street, a narrow open light well behind the roof ridge.
func _build_prozna_12(_site: Dictionary) -> void:
	var ring := PZ_BOWS
	var wall := Color("#d9d7cc")
	var trim := Color("#f3eee0")
	var court := PackedVector2Array([Vector2(-1317.1, -282.9), Vector2(-1307.9, -286.3),
			Vector2(-1309.8, -291.2), Vector2(-1319.0, -288.2)])
	_g = _ground_under(ring)
	var g := _g
	_prism(ring, g - 0.7, g + 23.0, wall, Color.TRANSPARENT, M_STONE)
	_cap_holes(kit_ccw(ring), [court], g + 23.0, PZ_ZINC_ROOF)
	_collide(ring)
	_collide(court)
	var front_roof := PackedVector2Array([ring[0], ring[1], Vector2(-1303.5, -283.6), Vector2(-1325.8, -274.9)])
	_pz_hip(front_roof, 23.0, 27.1, 0.11, PZ_ZINC_ROOF)
	_pz_yard(ring, [2, 3, 4], _pz_rows(5.9, 3.3, 5), Color("#5d6367"))
	for edge in court.size():
		var a := court[edge]
		var b := court[(edge + 1) % court.size()]
		var inward := -_out(court, a, b)
		_wall(a, b, g - 0.7, g + 23.0, inward, wall.darkened(0.13))
		var len := kit_front_out(a, b, inward)
		kit_night("flats_warm")
		kit_panes(kit_rhythm(0.0, len, [1, 1]), _pz_rows(6.0, 3.35, 5), 1.2, 1.65, PZ_DARK_GLASS)
	var width := _pz_edge(ring, 0)
	kit_ledge(0.15, width - 0.15, g + 4.65, 0.27, trim, 0.28)
	kit_ledge(0.12, width - 0.12, g + 22.42, 0.58, trim, 0.42)
	kit_shade(0.12, width - 0.12, g + 22.42, 0.23, wall)
	var cols := kit_rhythm(0.1, width - 0.1, [1, 1.0, 1.08, 1.08, 1.0, 1])
	for k in cols.size():
		var u := cols[k]
		kit_shop_pane(u, g + 0.28, g + 3.84, 1.31, PZ_IRONWORK, PZ_DARK_GLASS, PZ_SHOP_GLOW)
		if k in [1, 4]:
			_pz_bow(u, wall, trim)
		else:
			for y: float in _pz_rows(5.5, 3.25, 5):
				kit_tenement_window(u, y, 2.1, 0.65, PZ_CREAM_FRAME, trim, Head.LINTEL, PZ_DARK_GLASS)
	_pz_awning(width * 0.52, width * 0.34, g + 3.82, 1.60, Color("#c8c4b1"))
	for row: Array in [[2.5, -3.9], [width - 2.4, -4.6], [width * 0.46, -11.4]]:
		kit_chimney(row[0], row[1], g + 23.05, 2.4, wall.darkened(0.22), 1.05, PZ_ZINC_ROOF)


## The five facets of each bow carry the window groups up with the projecting masonry.
func _pz_bow(u: float, wall: Color, trim: Color) -> void:
	var g := _g
	var bow := PackedVector2Array([_w(u - 1.37, 0.0), _w(u - 1.14, 0.62), _w(u - 0.64, 1.02),
			_w(u + 0.64, 1.02), _w(u + 1.14, 0.62), _w(u + 1.37, 0.0)])
	_hang(bow, g + 5.18, g + 21.88, wall.lightened(0.04), trim, trim.darkened(0.17))
	var sill := _ring_out(bow, 0.12)
	kit_face(1.02)
	for y: float in _pz_rows(5.68, 3.25, 5):
		kit_casement(u, y, 2.27, 0.54, PZ_CREAM_FRAME, PZ_DARK_GLASS, Bars.CROSS, false)
		_hang(sill, y - 0.25, y - 0.09, trim, trim.lightened(0.04), trim.darkened(0.24))
		if y < g + 12.0:
			# The little pale rail lifts off the bowed apron, which remains continuous at the sides.
			kit_face(1.14)
			kit_balcony_run(u - 0.72, u + 0.72, y + 0.03, Rail.STONE_BALUSTERS, trim, trim, 0.21)
			kit_face(1.02)
	kit_face(0.0)


## Próżna 10. The warm grey slab behind the white bows, with a long pale shop base.
func _build_prozna_10(_site: Dictionary) -> void:
	var ring := PZ_PROZNA10
	var wall := Color("#dfcdb6")
	var accent := Color("#ddb98f")
	var roof := Color("#64736a")
	_g = _ground_under(ring)
	var g := _g
	_mh_flat(ring, -0.7, 27.4, wall, roof, wall.lightened(0.18))
	_collide(ring)
	var east := _pz_edge(ring, 2)
	_pz_panel_face(east, [1.04, 1.03, 0.81, 1.2, 1.03], [1, 3, 4], _pz_rows(7.4, 2.84, 7), wall, accent, 1.0)
	kit_ledge(0.08, east - 0.08, g + 4.36, 0.3, wall.lightened(0.11), 0.30)
	kit_shop_band(0.35, east - 0.7, g + 0.44, g + 3.92, 3.2, PZ_DARK_GLASS, 0.58)
	var width := _pz_edge(ring, 3)
	_pz_panel_face(width, [1.19, 0.75, 1.1], [1], _pz_rows(7.4, 2.84, 7), wall, accent, 0.71)
	kit_ledge(0.16, width - 0.16, g + 4.36, 0.3, wall.lightened(0.11), 0.30)
	for u: float in kit_rhythm(0.4, width - 0.4, [1.25, 1, 1.0]):
		kit_shop_pane(u, g + 0.28, g + 3.92, 1.34, PZ_IRONWORK, PZ_DARK_GLASS, PZ_SHOP_GLOW)
	_pz_yard(ring, [0, 1, 5], _pz_rows(4.3, 2.87, 8), PZ_DARK_GLASS)
	_pz_edge(ring, 2)
	_kbox(east * 0.54, east * 0.54 + 2.4, -4.9, -3.05, g + 26.95, g + 28.27, roof.darkened(0.14))
	for u: float in [3.35, 7.35, 13.5, 18.5]:
		kit_chimney(u, -5.9, g + 26.95, 0.82, roof.darkened(0.03), 0.65)


func _pz_panel_face(width: float, rhythm: Array, balconies: Array, rows: Array, wall: Color, accent: Color,
		half_width: float) -> void:
	var cols := kit_rhythm(0.12, width - 0.12, rhythm)
	for i in cols.size():
		var u := cols[i]
		var has_balcony := balconies.has(i)
		for y: float in rows:
			kit_casement(u, y, 1.45, half_width * (0.82 if has_balcony else 1.0), PZ_CREAM_FRAME,
					PZ_DARK_GLASS, Bars.MULLION, false)
			if has_balcony:
				kit_balcony_run(u - half_width * 0.94, u + half_width * 0.94, y - 0.1, Rail.SOLID,
						accent, wall.darkened(0.11), 0.90, wall)


## Nożyk's corner. A low street pitch gives way to the roof terrace above the rear range.
func _build_prozna_9(_site: Dictionary) -> void:
	var ring := PZ_NOZYK
	var wall := Color("#d8ccba")
	var trim := Color("#f2e9d6")
	_g = _ground_under(ring)
	_prism(ring, _g - 0.75, _g + 16.95, wall, PZ_ZINC_ROOF, M_STONE, M_STONE)
	_collide(ring)
	var pitch := PackedVector2Array([ring[0], ring[1], Vector2(-1314.3, -245.1), Vector2(-1351.5, -229.9)])
	_pz_hip(pitch, 16.95, 20.15, 0.14, PZ_ZINC_ROOF)
	var court_roof := PackedVector2Array([Vector2(-1349.5, -230.2), Vector2(-1315.1, -244.4),
			Vector2(-1312.1, -237.9), Vector2(-1331.2, -230.8), Vector2(-1332.8, -235.1), Vector2(-1348.4, -229.4)])
	_mh_flat(court_roof, 16.92, 17.79, wall.darkened(0.08), Color("#8e8579"), trim.darkened(0.18))
	# The yard range was rebuilt in brick-orange render, with creeper on its corner.
	for edge in range(3, 8):
		var run := _pz_edge(ring, edge, "office_rows")
		_kquad(0.05, run - 0.05, _g - 0.5, _g + 16.8, 0.03, Color("#b8674a"))
	_kquad(0.05, 1.5, _g - 0.5, _g + 12.4, 0.08, Color("#5f7a45"))
	_pz_yard(ring, [2, 3, 4, 5, 6, 7], _pz_rows(5.4, 3.45, 3), PZ_DARK_GLASS, 1.87, 3.5, "office_rows")
	_pz_restored(ring, 0, [1, 1, 1, 1, 1.05, 1.04, 1, 1, 1, 1, 1], [1, 4, 7, 9],
			wall, trim, Head.GABLE, 16.95, 5)
	_pz_restored(ring, 8, [1, 1.05, 1], [1], wall, trim, Head.GABLE, 16.95, -1)
	var width := _pz_edge(ring, 0, "office_rows")
	_pz_awning(width * 0.17, width * 0.13, _g + 3.63, 1.72, Color("#ded7c7"))
	for u: float in [5.1, 15.8, 35.0]:
		kit_chimney(u, -4.0, _g + 17.6, 3.1, wall.darkened(0.19), 1.18, PZ_ZINC_ROOF)
	for u: float in [10.3, 24.1, 30.1]:
		kit_peak_dormer(_w(u, -1.0), _b, _g + 17.54, 1.22, 1.1, 0.56, PZ_ZINC_ROOF)
	# The long lines of glazed roof openings are visible from the northern orbit.
	for u: float in [11.8, 17.7, 23.6, 29.5]:
		kit_pitch_rooflight(Vector3(u, _g + 18.80, -2.95), Vector2(4.82, 1.33),
				Vector2(0.0, -0.64), Color("#939d9e"), Color("#627983"))



## Braumann's house. The high charcoal mansard has a continuous row of small dormers.
func _build_prozna_7(_site: Dictionary) -> void:
	var ring := PZ_PROZNA7
	var wall := Color("#d1bb96")
	var trim := Color("#e8dbc0")
	var roof := Color("#6c7681")
	_g = _ground_under(ring)
	_prism(ring, _g - 0.75, _g + 17.0, wall, PZ_ZINC_ROOF, M_STONE, M_STONE)
	_collide(ring)
	var attic := PackedVector2Array([ring[0], ring[1], Vector2(-1278.1, -260.0), Vector2(-1314.1, -244.9)])
	_pz_mansard(attic, 17.0, 21.0, 1.85, roof)
	var rear := PackedVector2Array([Vector2(-1313.5, -245.4), Vector2(-1278.9, -259.5), ring[5], ring[6]])
	_pz_hip(rear, 17.0, 18.42, 0.16, PZ_ZINC_ROOF)
	_pz_yard(ring, [2, 3, 4, 5], _pz_rows(5.4, 3.46, 3), PZ_DARK_GLASS, 1.83, 3.5, "office_rows")
	_pz_restored(ring, 0, [1.03, 1, 1, 1.04, 1, 1, 1.04, 1, 1, 1.03], [2, 5, 7],
			wall, trim, Head.LINTEL, 17.0, 3)
	var width := _pz_edge(ring, 0, "office_rows")
	for u: float in kit_rhythm(0.8, width - 0.8, [1.05, 1, 1, 1, 1, 1, 1, 1, 1.05]):
		kit_dormer(_w(u, -0.36), _b, _g + 17.82, roof, trim, PZ_DARK_GLASS)
	for u: float in [3.15, 32.3]:
		kit_chimney(u, -3.5, _g + 20.92, 1.8, wall.darkened(0.20), 1.13, PZ_ZINC_ROOF)
	for u: float in [12.3, 21.6, 29.0]:
		_kbox(u - 1.4, u + 1.4, -4.96, -3.74, _g + 20.96, _g + 21.10, Color("#99a1a0"))
		_kbox(u - 1.29, u + 1.29, -4.84, -3.86, _g + 21.1, _g + 21.15, Color("#6c7f87"))



## The restored tenements share stonework, with separate bay rhythms, rooflines and balcony stacks.
func _pz_restored(ring: PackedVector2Array, edge: int, rhythm: Array, balconies: Array, wall: Color, trim: Color,
		head: Head, eave: float, gate: int) -> void:
	var width := _pz_edge(ring, edge, "office_rows")
	var g := _g
	var base := wall.darkened(0.14)
	_kquad(0.03, width - 0.03, g - 0.65, g + 4.41, 0.033, base)
	for y: float in [0.45, 1.06, 1.62, 2.16, 2.72, 3.26, 3.83]:
		_kquad(0.07, width - 0.07, g + y, g + y + 0.065, 0.061, base.darkened(0.19))
	kit_ledge(0.04, width - 0.04, g + 4.38, 0.25, trim, 0.26)
	for y: float in [8.54, 12.24]:
		kit_ledge(0.05, width - 0.05, g + y, 0.12, trim, 0.21)
	kit_ledge(0.03, width - 0.03, g + eave - 0.59, 0.58, trim, 0.47)
	kit_shade(0.03, width - 0.03, g + eave - 0.59, 0.28, wall)
	var cols := kit_rhythm(0.30, width - 0.30, rhythm)
	for bay in cols.size():
		var u := cols[bay]
		var hw := minf(1.09, width / cols.size() * 0.33)
		kit_face(0.08)
		kit_gateway(u, g + 0.14, 2.82, hw, trim.darkened(0.09), true, 6)
		if bay != gate:
			kit_face(0.17)
			kit_shop_pane(u, g + 0.26, g + 2.92, hw - 0.1, Color("#493e39"), PZ_DARK_GLASS, PZ_SHOP_GLOW)
			kit_night_pane(u, g + 2.93, g + 3.0, hw - 0.11, 0.106, Color("#b49060"))
		kit_face(0.0)
		for f in 3:
			var y := g + 5.3 + f * 3.65
			kit_tenement_window(u, y, 2.3 if f < 2 else 2.0, 0.63, PZ_CREAM_FRAME, trim,
					head if f == 0 else Head.LINTEL, PZ_DARK_GLASS, Bars.TEE)
			if balconies.has(bay) and (f != 2 or head == Head.LINTEL):
				var rail := Rail.IRON if head == Head.LINTEL else Rail.STONE_BALUSTERS
				kit_balcony_run(u - 0.99, u + 0.99, y - 0.22, rail, PZ_IRONWORK if rail == Rail.IRON else trim,
						trim.darkened(0.09), 0.68, wall)


## The postwar infill beside no. 7. The ground glazing recesses behind the end pier seen from Próżna.
func _build_prozna_5(_site: Dictionary) -> void:
	var ring := PZ_PROZNA_EAST
	var wall := Color("#b9b6aa")
	var trim := Color("#e5e1d8")
	var roof := Color("#646a69")
	_g = _ground_under(ring)
	var g := _g
	_mh_flat(ring, 4.35, 18.55, wall, roof, wall.lightened(0.1))
	_pz_edge(ring, 8)
	var recess := _lrect(Rect2(1.28, -1.68, 7.5, 2.22))
	for base in Geometry2D.clip_polygons(ring, recess):
		_prism(base, g - 0.67, g + 4.35, wall, Color.TRANSPARENT, M_STONE)
		_collide_span(base, g - 0.86, g + 4.35)
	_soffit(kit_ccw(ring), g + 4.35, wall.darkened(0.21))
	_collide_span(ring, g + 4.35, g + 18.55)
	# Each change in the plane is a separate group of windows, from no. 7 to the office corner.
	for row: Array in [[8, [1, 1.36, 1.05]], [10, [1.42, 0.9, 1.45]], [12, [1.2, 1.64, 1.05]]]:
		var width := _pz_edge(ring, row[0])
		var centres := kit_rhythm(0.12, width - 0.12, row[1])
		for k in centres.size():
			var u: float = centres[k]
			var hw := minf(width / 7.4, 1.07 if k == 1 else 1.56)
			for y: float in _pz_rows(5.55, 3.08, 4):
				kit_casement(u, y, 1.24, hw, trim, PZ_DARK_GLASS, Bars.THIRDS, false)
			if row[0] == 8:
				kit_face(-1.68 if u >= 1.28 and u <= 8.78 else 0.0)
				kit_shop_pane(u, g + 0.22, g + 3.28, minf(hw, 1.25), PZ_IRONWORK, PZ_DARK_GLASS, PZ_SHOP_GLOW)
				kit_face(0.0)
			else:
				kit_casement(u, g + 0.52, 2.57, minf(hw, 0.95), trim.darkened(0.12), PZ_DARK_GLASS, Bars.MULLION, false)
		if row[0] == 8:
			var post := _lrect(Rect2(4.64, -0.58, 0.48, 0.56))
			_prism(post, g - 0.3, g + 4.35, trim.darkened(0.07), Color.TRANSPARENT, M_STONE)
			_collide_span(post, g - 0.60, g + 4.35)
			kit_shade(0.08, width - 0.08, g + 4.36, 0.32, wall)
		else:
			kit_shade(0.08, width - 0.08, g + 4.37, 0.31, wall)
	_pz_yard(ring, [2, 4, 6], _pz_rows(4.85, 3.1, 4), PZ_DARK_GLASS, 1.27, 3.3)
	_pz_edge(ring, 10)
	_kbox(2.2, 5.8, -5.6, -3.55, g + 18.1, g + 19.4, roof.darkened(0.08))
	for u: float in [1.75, 7.3, 10.3]:
		kit_chimney(u, -4.3, g + 18.05, 0.88, Color("#858177"), 0.73)


## Zielna 41/43. The corner's pale stone folds towards the tall blue curtain on Zielna.
func _build_zielna_41_43(_site: Dictionary) -> void:
	var ring := PZ_CORNER_OFFICE
	var stone := Color("#c4bfb3")
	var glass := Color("#557682")
	var trim := Color("#84979b")
	var roof := Color("#6c6d6c")
	_g = _ground_under(ring)
	var g := _g
	_mh_flat(ring, -0.6, 30.8, stone, roof, stone.lightened(0.09))
	_collide(ring)
	for edge: int in [0, 1, 2, 3, 4]:
		var width := _pz_edge(ring, edge, "office_rows")
		_kquad(0.06, width - 0.06, g + 28.28, g + 30.33, 0.04, Color("#4e5a60"))
		kit_face(0.07)
		kit_ribbon(0.19, width - 0.19, g + 28.78, 1.02, 1.38, trim.darkened(0.22), glass)
		kit_face(0.0)
		kit_ledge(0.1, width - 0.1, g + 30.34, 0.28, stone.darkened(0.13), 0.27)
		kit_ribbon(0.32, width - 0.32, g + 6.43, 0.85, 1.65, trim, glass.darkened(0.10))
		var cols := kit_rhythm(0.2, width - 0.2, [1.1, 1] if width > 5.0 else [1])
		for y: float in _pz_rows(9.22, 3.39, 6):
			var hw := 0.65 if edge < 3 else 0.76
			kit_casements(cols, [y], 1.78, hw, trim, glass, Bars.NONE, false)
		for u: float in cols:
			kit_shop_pane(u, g + 0.37, g + 4.89, minf(1.18, width / 4.2), trim.darkened(0.22),
					glass.darkened(0.14), PZ_SHOP_GLOW if edge == 2 else Color.TRANSPARENT)
		for y: float in _pz_rows(7.82, 1.69, 13):
			_kquad(0.11, width - 0.11, y, y + 0.028, 0.022, stone.darkened(0.13))
	for edge: int in [5, 6, 7]:
		var width := _pz_edge(ring, edge, "office_rows")
		kit_curtain(0.08, width - 0.08, g + 1.2, g + 29.58, 1.36, 3.18, glass, Color("#39565f"), trim)
		kit_ledge(0.08, width - 0.08, g + 29.67, 0.42, stone, 0.21)
		kit_ledge(0.16, width - 0.16, g + 5.41, 0.21, stone.darkened(0.15), 0.46)
	_pz_yard(ring, [9, 10], _pz_rows(5.7, 3.56, 7), glass, 1.76, 3.5, "office_rows")
	_pz_edge(ring, 8, "office_rows")
	_kbox(3.75, 16.15, -5.45, -1.78, g + 30.35, g + 33.48, Color("#aea89c"))
	_kbox(5.05, 14.6, -6.65, -5.45, g + 30.35, g + 31.72, roof.darkened(0.08))
	# Compact groups of vents occupy the curved corner of the roof, clear of the service house.
	for row: Array in [[7.9, -9.9, 1.15], [10.25, -12.65, 1.1], [15.2, -13.3, 1.65], [18.3, -9.3, 1.2]]:
		_kbox(row[0] - row[2] * 0.5, row[0] + row[2] * 0.5, row[1] - 1.2, row[1] + 1.2,
				g + 30.35, g + 31.30, Color("#8f9795"))

	for row: Array in [[4.35, -11.1], [9.7, -13.0], [19.15, -7.7]]:
		kit_chimney(row[0], row[1], g + 30.34, 0.91, trim.darkened(0.18), 1.17)


## Mała PAST-a and the side extension. Tall stone piers carry the old masonry front.
func _build_zielna_37(_site: Dictionary) -> void:
	var ring := PZ_MALA_PASTA
	var stone := Color("#a89888")
	var trim := Color("#c7b8a8")
	var roof := Color("#67686a")
	var glass := Color("#47606d")
	_g = _ground_under(ring)
	var g := _g
	_prism(ring, g - 0.65, g + 26.9, stone, roof, M_STONE, M_STONE)
	_collide(ring)
	var width := _pz_edge(ring, 0, "office_rows")
	var split := width * 0.61
	var attic := PackedVector2Array([_w(0.0, 0.0), _w(split, 0.0), _w(split, -13.0), _w(0.0, -13.0)])
	var later_box := _lrect(Rect2(split, -25.0, width - split + 0.5, 25.03))
	for later in Geometry2D.intersect_polygons(ring, later_box):
		_mh_flat(later, 26.9, 30.8, stone, roof, trim)
	_pz_hip(attic, 26.9, 30.12, 0.12, roof)
	width = _pz_edge(ring, 0, "office_rows")
	kit_ledge(0.1, split - 0.08, g + 26.44, 0.45, trim, 0.33)
	_kquad(0.08, split, g - 0.2, g + 5.15, 0.038, stone.darkened(0.21))
	kit_ledge(0.1, split - 0.08, g + 5.09, 0.35, trim, 0.24)
	kit_ledge(0.1, split - 0.08, g + 23.77, 0.31, trim, 0.27)
	kit_cornice(0.15, split - 0.12, g + 26.18, trim, 0.37, 0.27)
	var cols := kit_rhythm(0.2, split - 0.25, [1.05, 1, 1.05, 1.1, 1])
	for k in cols.size():
		var u := cols[k]
		kit_pilaster(u + 1.22, g + 5.44, g + 23.73, stone.lightened(0.09), 0.26, 0.15)
		for y: float in _pz_rows(6.6, 3.52, 5):
			kit_tenement_window(u, y, 2.19, 0.61, PZ_CREAM_FRAME, trim,
					Head.ARCH if y > g + 19.0 else Head.LINTEL, glass, Bars.MULLION)
		kit_casement(u, g + 24.54, 1.43, 0.64, PZ_CREAM_FRAME, glass, Bars.TEE, false)
		kit_face(0.04)
		kit_shop_pane(u, g + 0.38, g + 4.35, 0.88, PZ_IRONWORK, glass,
				PZ_SHOP_GLOW if k == 2 else Color.TRANSPARENT)
		kit_face(0.0)
	kit_curtain(split + 0.28, width - 0.55, g + 0.64, g + 29.93, 1.52, 3.28,
			Color("#58727c"), Color("#466069"), Color("#8c9798"), [2])
	_pz_yard(ring, [2, 3, 4, 5, 6, 7], _pz_rows(4.9, 3.5, 7), glass, 1.55, 3.5, "office_rows")
	_pz_edge(ring, 0, "office_rows")
	for u: float in [3.0, 7.3, 11.3]:
		kit_peak_dormer(_w(u, -1.1), _b, g + 27.42, 1.21, 0.94, 0.51, roof)
	_kbox(split + 1.15, width - 0.85, -12.5, -4.45, g + 30.35, g + 31.92, Color("#9c968e"))
	_kbox(split + 1.62, width - 1.3, -11.1, -5.85, g + 31.85, g + 32.11, roof.darkened(0.07))
	for u: float in [split + 0.91, width - 1.45]:
		kit_chimney(u, -14.9, g + 30.35, 0.82, Color("#8e9694"), 0.93)

	for u: float in [split + 1.15, width - 2.43]:
		kit_chimney(u, -3.1, g + 30.35, 0.94, roof, 0.96)


## Centreline endpoints of the mapped Bagno carriageway through the site.
const PZ_BAGNO_WEST := Vector2(-1199.8, -213.7)
const PZ_BAGNO_EAST := Vector2(-1183.4, -219.8)
const PZ_BAGNO_HALF_CLEAR := 4.3
const PZ_BAGNO_HIGH_CLEAR := 5.5


## Zielna 37C. Roof and curtains cross the road, split ground walls leave a continuous lane.
func _build_zielna_37b(_site: Dictionary) -> void:
	var ring := PZ_BAGNO
	var stone := Color("#c7beb0")
	var glass := Color("#5a7c88")
	var roof := Color("#636b71")
	_g = _ground_under(ring)
	var g := _g
	var dir := (PZ_BAGNO_EAST - PZ_BAGNO_WEST).normalized()
	var across := Vector2(-dir.y, dir.x)
	var crown := g
	for along_fraction: float in [0.0, 0.25, 0.5, 0.75, 1.0]:
		var at := PZ_BAGNO_WEST.lerp(PZ_BAGNO_EAST, along_fraction)
		for cross_offset: float in [-3.25, 0.0, 3.25]:
			var sample := at + across * cross_offset
			crown = maxf(crown, map.terrain_height(sample.x, sample.y))
	var soffit := crown + PZ_BAGNO_HIGH_CLEAR
	_hang(ring, soffit, g + 29.15, stone, roof, Color("#8a8479"))
	_collide_span(ring, soffit, g + 29.15)
	# The roof mesh is emitted separately. The two-sided soffit collider sits at the visual ceiling.
	var deck := PackedVector3Array()
	for i in Geometry2D.triangulate_polygon(ring):
		deck.append(Vector3(ring[i].x, soffit, ring[i].y))
	map._solid(&"landmark", deck, _r2)
	for side: float in [-1.0, 1.0]:
		var edge := across * side
		var a := PZ_BAGNO_WEST - dir * 4.0 + edge * PZ_BAGNO_HALF_CLEAR
		var b := PZ_BAGNO_EAST + dir * 4.0 + edge * PZ_BAGNO_HALF_CLEAR
		var cut := PackedVector2Array([a, b, b + edge * 14.0, a + edge * 14.0])
		for pier in Geometry2D.intersect_polygons(ring, cut):
			_prism(pier, g - 0.7, soffit, stone.darkened(0.07), Color.TRANSPARENT, M_STONE)
			_collide_span(pier, g - 0.92, soffit)
			var lane := _edge_facing(pier, -edge, 8.0)
			if lane >= 0:
				var length := _pz_edge(pier, lane, "office_rows")
				kit_ledge(0.11, length - 0.11, g + 0.38, 0.24, stone.darkened(0.14), 0.10)
				for u: float in kit_rhythm(0.8, length - 0.8, [1.0, 1.2, 1.0]):
					kit_casement(u, g + 1.38, 1.38, 0.84, stone.lightened(0.1), glass.darkened(0.22), Bars.NONE, false)
	# The glass bows out over the lane independently of the plinth below it.
	_pz_bagno_bow(ring, 0, 1, soffit, stone, glass)
	_pz_bagno_bow(ring, 4, 6, soffit, stone, glass)
	var width := _pz_edge(ring, 0, "office_rows")
	_kbox(width * 0.31, width * 0.83, -9.8, -5.2, g + 29.04, g + 32.15, stone.darkened(0.12))
	for u: float in [2.8, 7.1, 10.25]:
		kit_chimney(u, -3.4, g + 29.04, 0.74, roof, 0.84)


func _pz_bagno_bow(ring: PackedVector2Array, start: int, finish: int, soffit: float, stone: Color,
		glass: Color) -> void:
	var a := ring[start]
	var b := ring[finish]
	var outside := _out(ring, a, b)
	var segments := PackedVector2Array()
	for i in 5:
		var t := float(i) / 4.0
		segments.append(a.lerp(b, t) + outside * (0.93 * sin(PI * t)))
	# Set the straight closure just inside the main spandrel.
	segments.append(b - outside * 0.17)
	segments.append(a - outside * 0.17)
	_hang(segments, soffit + 0.24, _g + 29.04, stone, stone, stone.darkened(0.17))
	for edge in 4:
		var width := _pz_edge(segments, edge, "office_rows")
		_pz_bagno_glass(width, soffit, stone, glass)
		if edge in [0, 3]:
			var u0 := 0.07 if edge == 0 else width * 0.72
			var u1 := width * 0.30 if edge == 0 else width - 0.07
			_kbox(u0, u1, 0.02, 0.26, soffit + 0.55, _g + 28.87, stone.darkened(0.09))



func _pz_bagno_glass(width: float, soffit: float, stone: Color, glass: Color) -> void:
	kit_curtain(0.17, width - 0.17, soffit + 0.58, _g + 28.65, 1.59, 3.04,
			glass, Color("#45616e"), Color("#a5ada9"))
	kit_ledge(0.09, width - 0.09, soffit + 0.29, 0.27, stone.lightened(0.09), 0.29)
	kit_ledge(0.09, width - 0.09, _g + 28.77, 0.31, stone.lightened(0.09), 0.32)


## The long white frontage curves shallowly between its shared north wall and short Bagno return.
func _pz_square_east_plan() -> PackedVector2Array:
	var ring := PackedVector2Array(PZ_SQUARE_EAST)
	var a := ring[-1]
	var b := ring[0]
	var outward := _out(ring, a, b)
	for k in range(1, 6):
		var t := float(k) / 6.0
		ring.append(a.lerp(b, t) + outward * (0.82 * sin(t * PI)))
	return ring


func _build_plac_grzybowski_2(_site: Dictionary) -> void:
	var ring := _pz_square_east_plan()
	var wall := Color("#dadcd8")
	var trim := Color("#a9aaa0")
	var glass := Color("#516069")
	var roof := Color("#5d6164")
	_g = _ground_under(ring)
	var g := _g
	_mh_flat(ring, -0.72, 18.65, wall, roof, wall.lightened(0.10))
	_collide(ring)
	var bays := [2, 3, 3, 3, 3, 2]
	for k in bays.size():
		var width := _pz_edge(ring, 5 + k)
		var group: int = bays[k]
		var spacing := (width - 0.26) / group
		for window in group:
			var u := 0.13 + (float(window) + 0.5) * spacing
			for y: float in _pz_rows(5.5, 3.07, 4):
				kit_casement(u, y, 1.52, spacing * 0.40, trim, glass, Bars.MULLION, false)
		for y: float in _pz_rows(5.30, 3.07, 4):
			kit_ledge(0.075, width - 0.075, y, 0.09, wall.darkened(0.08), 0.15)
		kit_ledge(0.035, width - 0.035, g + 18.11, 0.34, wall.lightened(0.13), 0.16)
		kit_shop_pane(width * 0.50, g + 0.45, g + 3.57, width * 0.39, Color("#454d4a"), glass,
				PZ_SHOP_GLOW if k in [1, 3, 4] else Color.TRANSPARENT)
		var start := 0.50 if k in [1, 4] else 0.28
		kit_canopy(width * 0.5, g + 3.84, width * 0.39, start, trim, wall)
	var end_width := _pz_edge(ring, 4)
	# The end wall is plain and white: small windows by its two corners.
	for y: float in _pz_rows(5.56, 3.06, 4):
		for u: float in [1.7, 4.2, end_width - 1.9]:
			kit_casement(u, y, 1.42, 0.62, trim, glass, Bars.MULLION, false)
	kit_shop_pane(end_width * 0.43, g + 0.35, g + 3.32, 2.42, Color("#454d4a"), glass, PZ_SHOP_GLOW)
	_pz_yard(ring, [1, 2, 3], _pz_rows(5.1, 3.16, 4), glass, 1.38)
	_pz_edge(ring, 5)
	_kbox(1.7, 4.9, -7.9, -5.3, g + 18.19, g + 19.37, roof.darkened(0.07))
	for edge: int in [6, 7, 8, 9]:
		var width := _pz_edge(ring, edge)
		kit_chimney(width * 0.45, -5.15, g + 18.19, 0.68, trim, 0.92)
		kit_chimney(width * 0.77, -7.95, g + 18.19, 0.45, roof, 0.68)


## The ochre block abutting Wolanowski. Rust-coloured wall, narrow pale ribbons and a shop plinth.
func _build_plac_grzybowski_6(_site: Dictionary) -> void:
	var ring := PZ_SQUARE_NORTH
	var wall := Color("#cdb78f")
	var trim := Color("#e2d3b5")
	var glass := Color("#53616b")
	var roof := Color("#626467")
	_g = _ground_under(ring)
	var g := _g
	_mh_flat(ring, -0.72, 25.67, wall, roof, wall.lightened(0.17))
	_collide(ring)
	for edge: int in [0, 2, 3]:
		var width := _pz_edge(ring, edge)
		_kquad(0.05, width - 0.05, g - 0.4, g + 3.62, 0.035, Color("#8d8e73"))
		for y: float in _pz_rows(4.67, 2.71, 8):
			kit_ribbon(0.16, width - 0.16, y, 1.22, 1.56, trim, glass)
			kit_shade(0.11, width - 0.11, y + 1.4, 0.09, wall, 0.038)
		kit_face(0.035)
		for u: float in kit_rhythm(0.08, width - 0.08, [1, 1.24, 1, 1.18, 1] if edge == 2 else [1]):
			kit_shop_pane(u, g + 0.28, g + 3.12, minf(1.48, width * 0.34), Color("#49574c"), glass, PZ_SHOP_GLOW)
		kit_face(0.0)
		kit_ledge(0.11, width - 0.11, g + 3.61, 0.23, Color("#697363"), 0.30)
	_pz_yard(ring, [4, 5, 6], _pz_rows(4.63, 2.72, 8), glass, 1.2, 3.2)
	_pz_edge(ring, 2)
	_kbox(5.4, 17.5, -11.5, -6.1, g + 25.20, g + 28.1, Color("#9c907c"))
	_kbox(6.1, 17.0, -10.93, -6.62, g + 28.04, g + 28.25, roof.lightened(0.12))

	for u: float in [3.1, 7.8, 12.5, 17.9]:
		kit_chimney(u, -4.7, g + 25.2, 0.63, roof.darkened(0.08), 0.91)


## Królewska 47. The twelve-storey slab has a tall blind pier beside a thin stair stack.
func _build_krolewska_47(_site: Dictionary) -> void:
	_pz_north_tower(PZ_NORTH_TOWER, Color("#ead9c3"), Color("#b38979"), true)


## Królewska 45, its twin: all cream, with one stack of balconies at the south end.
func _build_krolewska_45(_site: Dictionary) -> void:
	_pz_north_tower(PZ_EAST_TOWER, Color("#e9dfd1"), Color("#b9b3a8"), false)


## The pair of eleven-storey blocks south of Królewska. Their south end steps once: the western half is
## a blank wall, the eastern half carries the windows; only 47 has the pink strip in the step.
func _pz_north_tower(ring: PackedVector2Array, wall: Color, accent: Color, pink: bool) -> void:
	var roof := Color("#707477")
	_g = _ground_under(ring)
	var g := _g
	_mh_flat(ring, -0.7, 35.4, wall, roof, wall.darkened(0.09))
	_collide(ring)
	var rows := _pz_rows(3.45, 2.77, 11)
	_pz_yard(ring, [6], rows, PZ_DARK_GLASS, 1.27, 3.2)
	var width := _pz_edge(ring, 0)
	_pz_panel_face(width, [1.18, 0.86, 1.14, 0.84, 1.3, 0.89, 1.13, 1.07],
			[1, 3, 5], rows, wall, accent.lightened(0.13), 1.04)
	var end := _pz_edge(ring, 3)
	# The projecting reddish stair pier has a narrow opening alongside its blind panel.
	_kquad(0.15, end - 0.15, g - 0.64, g + 34.93, 0.064, accent)
	kit_face(0.064)
	kit_casements([end * 0.55], rows, 1.3, 0.54, PZ_CREAM_FRAME, PZ_DARK_GLASS, Bars.NONE, false)
	kit_face(0.0)
	var south := _pz_edge(ring, 7)
	if pink:
		var strip := Color("#dba593")
		_kquad(0.05, south * 0.27, g - 0.6, g + 34.9, 0.03, strip)
		for edge: int in [8, 9]:
			var step := _pz_edge(ring, edge)
			_kquad(0.02, step - 0.02, g - 0.6, g + 34.9, 0.03, strip)
		south = _pz_edge(ring, 7)
	kit_panes([south * 0.12, south * 0.21], rows, 0.55, 1.1, PZ_DARK_GLASS, 0.06)
	kit_panes([south * 0.44], rows, 1.2, 1.27, PZ_DARK_GLASS, 0.06)
	for y: float in rows:
		_kquad(south * 0.60, south * 0.94, y - 0.1, y + 1.95, 0.045, PZ_DARK_GLASS.darkened(0.1))
		kit_balcony_run(south * 0.59, south * 0.95, y - 0.12, Rail.SOLID, Color("#dfe0da"), wall.darkened(0.11), 0.95, wall)
	_pz_yard(ring, [1, 5], rows, PZ_DARK_GLASS, 1.27, 3.0)
	_pz_edge(ring, 0)
	_kbox(width * 0.36, width * 0.61, -9.0, -5.8, g + 34.94, g + 36.49, roof.darkened(0.12))
	for u: float in [4.1, 24.6]:
		_kbox(u - 1.32, u + 1.32, -7.1, -4.7, g + 34.94, g + 35.40, roof.lightened(0.10))

	for u: float in [3.1, 8.2, 17.6, 22.9, 27.1]:
		kit_chimney(u, -7.0, g + 34.94, 0.58, roof, 0.98)


## Zielna 45. Deep balcony stacks and an independent shallow glazed pavilion on the end.
func _build_zielna_45(_site: Dictionary) -> void:
	var ring := PZ_ZIELNA45
	var shop := PZ_ZIELNA45_SHOP
	var wall := Color("#b5ad98")
	var accent := Color("#aaa688")
	var rose := Color("#b99485")
	var roof := Color("#616867")
	_g = _ground_under(ring)
	var g := _g
	_mh_flat(ring, -0.74, 34.34, wall, roof, wall.lightened(0.1))
	_collide(ring)
	_prism(shop, g - 0.7, g + 5.67, Color("#a29e91"), Color("#777a6d"), M_STONE, M_STONE)
	_collide_low(shop, 5.67)
	var rows := _pz_rows(4.71, 2.83, 10)
	var east := _pz_edge(ring, 5)
	_pz_panel_face(east, [1.1, 0.82, 1.17, 0.91, 1.15, 0.95, 1.2, 1.05, 0.9, 1.08],
			[0, 2, 4, 6, 8], rows, wall, accent, 1.03)
	var west := _pz_edge(ring, 9)
	_pz_panel_face(west, [1.07, 1.05, 0.79, 1.2, 1.12, 1.01, 1.1, 1.02, 0.92, 1.09],
			[2, 5, 7], rows, wall, accent, 0.98)
	var end := _pz_edge(ring, 6)
	_kquad(0.12, end - 0.12, g + 1.1, g + 33.87, 0.052, rose)
	kit_face(0.052)
	kit_casements([end * 0.48], rows, 1.42, 0.67, PZ_CREAM_FRAME, PZ_DARK_GLASS, Bars.MULLION, false)
	_pz_yard(ring, [0, 4, 8], rows, PZ_DARK_GLASS, 1.22)
	for edge: int in [4, 5, 6]:
		var width := _pz_edge(shop, edge, "retail_podium")
		kit_shop_band(0.2, width - 0.2, g + 0.34, g + 4.11, 2.75, PZ_DARK_GLASS, 0.62)
		kit_ledge(0.14, width - 0.14, g + 4.23, 0.32, Color("#686d63"), 0.19)
	_pz_edge(ring, 5)
	_kbox(8.2, 23.1, -10.7, -7.5, g + 33.9, g + 35.71, roof.darkened(0.15))
	_kbox(3.4, 7.1, -10.2, -7.6, g + 33.90, g + 34.58, Color("#78817a"))
	_kbox(23.75, 26.95, -10.35, -7.4, g + 33.90, g + 34.76, Color("#747d76"))

	for u: float in [4.8, 11.9, 20.21, 27.5]:
		kit_chimney(u, -4.8, g + 33.87, 0.51, roof, 1.18)
