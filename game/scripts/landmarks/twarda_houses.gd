extends "res://scripts/landmarks/shared.gd"
## The houses of Twarda, Emilii Plater and Świętokrzyska by All Saints that had no model of their own (squares F6 and E7,
## 2026-12-26). One quiet site per house, shapes from the 3D view and the laser heights, fronts from
## street photos (docs/landmarks/specs/<key>.md). Heights are metres over the house's lowest ground.

const TW_FRAME := Color("#eeece1")
const TW_GLASS := Color("#505b60")
const TW_CLEAR := Color(0, 0, 0, 0)
const TW_FELT := Color("#606873")

## The upper bar turns back at both ends. The lower bar continues one shop past the east end.
const TW_S32_FLATS: PackedVector2Array = [
	Vector2(-1470.5, -24.4), Vector2(-1352.7, -63.7), Vector2(-1360.0, -82.7),
	Vector2(-1372.1, -78.0), Vector2(-1369.6, -71.1), Vector2(-1462.2, -40.5),
	Vector2(-1465.5, -48.4), Vector2(-1476.7, -44.4),
]
const TW_S32_BASE: PackedVector2Array = [
	Vector2(-1470.5, -24.4), Vector2(-1352.7, -63.7), Vector2(-1346.8, -65.6),
	Vector2(-1354.4, -84.9), Vector2(-1360.0, -82.7), Vector2(-1372.1, -78.0),
	Vector2(-1369.6, -71.1), Vector2(-1462.2, -40.5), Vector2(-1465.5, -48.4), Vector2(-1476.7, -44.4),
]
const TW_S32_WALL := Color("#e8d6a6")
const TW_S32_TRIM := Color("#bd8e60")
const TW_S32_RAIL := Color("#946252")
const TW_S32_SHOP := Color("#c9c5b7")
const TW_S32_PHARMACY := Color("#186c4c")
const TW_S32_INK := Color("#222728")
const TW_S32_LETTERS := Color("#fbf3dc")
const TW_S32_BASE_TOP := 6.5
const TW_S32_TOP := 27.4
## The seven floors read as alternating short balconies and near-continuous runs.
## Pairs are the end axes of each run, from the west to the east.
const TW_S32_BALCONIES := [
	[0, 7, 9, 14, 16, 23, 25, 33],
	[1, 2, 4, 5, 8, 10, 12, 12, 15, 17, 20, 21, 24, 26, 28, 28, 31, 33],
	[0, 3, 5, 9, 11, 16, 18, 22, 24, 28, 30, 33],
	[1, 1, 3, 5, 7, 8, 11, 12, 15, 15, 17, 19, 21, 22, 25, 25, 28, 30, 32, 33],
	[0, 4, 6, 11, 13, 17, 19, 24, 26, 30, 32, 33],
	[1, 2, 4, 4, 6, 7, 10, 12, 14, 14, 16, 18, 20, 21, 23, 25, 28, 28, 31, 33],
	[0, 8, 10, 16, 18, 25, 27, 33],
]
const TW_S32_SHOP_WIDTHS := [4.0, 5.0, 3.0, 5.0, 7.0, 5.0, 5.0, 4.0, 4.0, 4.0, 5.0, 4.0,
	4.0, 6.0, 5.0, 5.0, 6.0, 5.0, 4.0, 4.5, 5.0, 4.0, 4.0, 5.0, 6.0]

const TW_T1: PackedVector2Array = [
	Vector2(-1490.7, -117.2), Vector2(-1442.2, -137.4), Vector2(-1437.9, -125.7), Vector2(-1485.8, -105.4),
]
const TW_EP36: PackedVector2Array = [
	Vector2(-1480.0, -53.7), Vector2(-1468.9, -57.7), Vector2(-1485.8, -105.4),
	Vector2(-1490.7, -117.2), Vector2(-1501.7, -112.6),
]
const TW_EP36_END: PackedVector2Array = [
	Vector2(-1476.7, -44.4), Vector2(-1465.5, -48.4), Vector2(-1468.9, -57.7), Vector2(-1480.0, -53.7),
]
const TW_T1_WALL := Color("#b9ac96")
const TW_EP_WALL := Color("#c7baa5")
const TW_RANGE_TRIM := Color("#ddd4c0")
const TW_RANGE_TOP := 20.2
const TW_RANGE_END_TOP := 18.8
## The Twarda and Emilii fronts have different end bays around their regularly spaced pairs.
const TW_T1_BAYS := [2.8, 3.6, 3.6, 4.1, 3.0, 3.6, 3.6, 3.6, 4.1, 3.0, 3.6, 3.6, 3.6, 3.6, 2.8]
const TW_EP_BAYS := [3.0, 3.9, 3.9, 4.2, 3.3, 3.9, 3.9, 3.9, 4.4, 3.3, 3.9, 3.9, 3.9, 3.9, 4.2, 3.3, 3.0]

## South end, east long face, the indented north end, then the west long face.
const TW_B7: PackedVector2Array = [
	Vector2(-1332.7, -122.8), Vector2(-1316.4, -128.2), Vector2(-1328.6, -163.9),
	Vector2(-1332.5, -162.6), Vector2(-1332.9, -164.0), Vector2(-1337.9, -162.3),
	Vector2(-1338.7, -164.6), Vector2(-1345.9, -162.2),
]
const TW_B5: PackedVector2Array = [
	Vector2(-1277.9, -138.7), Vector2(-1261.7, -143.9), Vector2(-1273.7, -179.4),
	Vector2(-1277.4, -178.2), Vector2(-1277.9, -179.6), Vector2(-1282.9, -178.0),
	Vector2(-1283.7, -180.5), Vector2(-1291.2, -178.0),
]
const TW_B3: PackedVector2Array = [
	Vector2(-1223.3, -154.4), Vector2(-1207.1, -159.7), Vector2(-1219.2, -195.6),
	Vector2(-1223.0, -194.3), Vector2(-1223.5, -195.7), Vector2(-1228.5, -194.1),
	Vector2(-1229.3, -196.4), Vector2(-1236.7, -193.9),
]
## Separate low entrance volumes from the plan, one at each end of the circulation spine.
const TW_B7_N: PackedVector2Array = [Vector2(-1338.1, -164.8), Vector2(-1329.9, -167.6),
	Vector2(-1328.6, -163.9), Vector2(-1332.5, -162.6), Vector2(-1332.9, -164.0),
	Vector2(-1337.9, -162.3), Vector2(-1338.7, -164.6)]
const TW_B5_N: PackedVector2Array = [Vector2(-1282.4, -180.9), Vector2(-1275.0, -183.2),
	Vector2(-1273.7, -179.4), Vector2(-1277.4, -178.2), Vector2(-1277.9, -179.6),
	Vector2(-1282.9, -178.0), Vector2(-1283.7, -180.5)]
const TW_B3_N: PackedVector2Array = [Vector2(-1229.3, -196.4), Vector2(-1220.5, -199.3),
	Vector2(-1219.2, -195.6), Vector2(-1223.0, -194.3), Vector2(-1223.5, -195.7),
	Vector2(-1228.5, -194.1)]
const TW_B7_S: PackedVector2Array = [Vector2(-1336.4, -133.9), Vector2(-1333.0, -123.9),
	Vector2(-1335.5, -123.0), Vector2(-1338.9, -133.0)]
const TW_B5_S: PackedVector2Array = [Vector2(-1281.8, -150.0), Vector2(-1278.3, -140.0),
	Vector2(-1280.9, -139.1), Vector2(-1284.4, -149.1)]
const TW_B3_S: PackedVector2Array = [Vector2(-1227.1, -165.4), Vector2(-1223.8, -155.8),
	Vector2(-1226.3, -155.0), Vector2(-1229.6, -164.6)]
const TW_BAGNO_EAVE := 47.4
const TW_BAGNO_FLOOR := 2.88
const TW_BAGNO_WALL := Color("#cbc9ba")
const TW_BAGNO_EAST := [1.15, 0.88, 1.18, 1.17, 0.87, 1.20, 1.18, 0.91]
const TW_BAGNO_WEST := [1.15, 1.16, 0.85, 1.2, 1.18, 0.87, 1.2, 1.10]
const TW_BAGNO_BLOCKS := {"bagno_7": "422648044", "bagno_5": "30621665", "bagno_3": "30621666"}
const TW_SUBSTATION: PackedVector2Array = [
	Vector2(-1449.0, -106.0), Vector2(-1433.6, -112.4), Vector2(-1418.4, -75.9), Vector2(-1433.8, -69.5),
]
const TW_SUB_WALL := Color("#b9bbb1")
const TW_SUB_ROOF := Color("#646b71")
const TW_T2: PackedVector2Array = [
	Vector2(-1477.5, -180.3), Vector2(-1483.5, -165.7), Vector2(-1505.2, -184.7),
	Vector2(-1502.5, -191.2), Vector2(-1476.8, -182.4),
]
const TW_T2_CANOPY: PackedVector2Array = [
	Vector2(-1483.5, -165.7), Vector2(-1500.7, -154.7), Vector2(-1510.5, -182.2), Vector2(-1505.2, -184.7),
]
const TW_T2_GLASS := Color("#526f78")
const TW_T2_SPANDREL := Color("#3e5156")
const TW_T2_FRAME := Color("#93a5a1")
const TW_T2_TOP := 17.5


func _find_twarda_houses() -> void:
	_tw_find("swietokrzyska_32_34", &"_tw_build_swietokrzyska_32_34", [Vector2(-1414, -49)],
			[TW_S32_BASE, TW_S32_FLATS], ["b495", "b1393", "b8233"],
			[Vector2(-1417.39, -56.76), Vector2(-1416.49, -57.69), Vector2(-1425.19, -55.9)])
	# All Saints already draws both open galleries. Claim their mapped shells here to avoid solid duplicates.
	_tw_find("twarda_1", &"_tw_build_twarda_1", [Vector2(-1465, -121), Vector2(-1436, -136), Vector2(-1378, -161.5)], [TW_T1])
	_tw_find("emilii_plater_36", &"_tw_build_emilii_plater_36",
			[Vector2(-1483, -80), Vector2(-1473, -51)], [TW_EP36, TW_EP36_END])
	_tw_find("bagno_7", &"_tw_build_bagno_7", [Vector2(-1331, -145), Vector2(-1336, -128.5), Vector2(-1333.5, -165.4)],
			[TW_B7, TW_B7_N, TW_B7_S])
	_tw_find("bagno_5", &"_tw_build_bagno_5", [Vector2(-1276, -160), Vector2(-1281.5, -144.5), Vector2(-1278.5, -181.1)],
			[TW_B5, TW_B5_N, TW_B5_S])
	_tw_find("bagno_3", &"_tw_build_bagno_3", [Vector2(-1221.5, -176), Vector2(-1226.8, -160), Vector2(-1223.5, -197.2)],
			[TW_B3, TW_B3_N, TW_B3_S])
	_tw_find("twarda_1_rozdzielnia", &"_tw_build_twarda_1_rozdzielnia", [Vector2(-1433.3, -91.0)], [TW_SUBSTATION])
	_tw_find("twarda_2", &"_tw_build_twarda_2", [Vector2(-1489, -181), Vector2(-1499.8, -171.8)],
			[TW_T2, TW_T2_CANOPY])


## A house takes the outlines its anchors stand in. Probes also catch stacked parts with an
## off-outline centre, and the model plan contributes to the bounds.
func _tw_find(key: String, make: StringName, anchors: Array, rings: Array,
		photo_fronts: Array = [], probes: Array = []) -> void:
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
	for at: Vector2 in probes:
		zones.append(_square(at, 0.6))
	_add_site(key, zones)
	var box: Rect2 = sites[-1]["box"]
	sites[-1]["box"] = box.merge(_box_of(rings)).grow(1.8)
	sites[-1]["make"] = make
	sites[-1]["quiet"] = true
	if not photo_fronts.is_empty():
		sites[-1]["replaces_photo_fronts"] = photo_fronts
	if TW_BAGNO_BLOCKS.has(key):
		sites[-1]["replaces_block"] = TW_BAGNO_BLOCKS[key]


## Set the front from its outline, independent of the winding of the source polygons.
func _tw_front(ring: PackedVector2Array, i: int, profile := "flats_warm") -> float:
	var a := ring[i]
	var b := ring[(i + 1) % ring.size()]
	var w := kit_front_out(a, b, _out(ring, a, b))
	kit_night(profile)
	return w


## A shell with an enclosed flat deck and a narrow raised edge, in the shared surface.
func _tw_deck(ring: PackedVector2Array, foot: float, top: float, wall: Color, roof := TW_FELT) -> void:
	_prism(ring, foot, top - 0.23, wall, roof, M_STONE, M_STONE)
	_parapet(ring, top - 0.23, 0.23, roof.lightened(0.15))


func _tw_rows(first: float, step: float, count: int) -> Array[float]:
	var rows: Array[float] = []
	for floor in count:
		rows.append(_g + first + step * floor)
	return rows


## Keep the vents on the roof axis of the current front. Offsets are u, distance in, and height.
func _tw_vents(vents: Array, deck: float, colour: Color, width := 0.54) -> void:
	for vent: Vector3 in vents:
		kit_chimney(vent.x, -vent.y, deck - 0.25, vent.z + 0.25, colour, width)


func _tw_build_swietokrzyska_32_34(_site: Dictionary) -> void:
	_g = _ground_under(TW_S32_BASE)
	var g := _g
	_prism(TW_S32_BASE, g - 0.85, g + TW_S32_BASE_TOP, TW_S32_SHOP, TW_CLEAR, M_STONE)
	var terrace := PackedVector2Array([TW_S32_BASE[1], TW_S32_BASE[2], TW_S32_BASE[3], TW_S32_BASE[4]])
	_mode = M_STONE
	_cap(terrace, g + TW_S32_BASE_TOP, TW_FELT.darkened(0.12))
	_tw_deck(TW_S32_FLATS, g + TW_S32_BASE_TOP, g + TW_S32_TOP, TW_S32_WALL)
	_collide(TW_S32_BASE)

	var w := _tw_front(TW_S32_FLATS, 0)
	var axes := _spread(2.15, w - 2.15, 34)
	kit_flat(6.0)
	var pitch := (TW_S32_TOP - TW_S32_BASE_TOP - 0.65) / 7.0
	for floor in 7:
		var y := g + TW_S32_BASE_TOP + 0.27 + floor * pitch
		for k in axes.size():
			var hw := 0.77 if k % 5 in [0, 3] else 0.53
			kit_casement(axes[k], y + 0.49, 1.64, hw, TW_FRAME, TW_GLASS, Bars.MULLION, false)
		var runs: Array = TW_S32_BALCONIES[floor]
		for k in range(0, runs.size(), 2):
			kit_balcony_run(axes[runs[k]] - 1.03, axes[runs[k + 1]] + 1.03, y, Rail.SOLID,
					TW_S32_RAIL.lightened(0.11 if floor == 6 else 0.0), TW_S32_SHOP, 0.91, TW_S32_WALL)
	kit_ledge(0.2, w - 0.2, g + TW_S32_TOP - 0.98, 0.62, TW_S32_TRIM, 0.15)
	kit_shade(0.2, w - 0.2, g + TW_S32_TOP - 0.98, 0.18, TW_S32_WALL)
	_tw_vents([
		Vector3(4, 9, 0.8), Vector3(11, 6, 0.65), Vector3(16, 9, 0.95), Vector3(22, 4, 0.55),
		Vector3(24, 9, 0.75), Vector3(33, 10, 1.0), Vector3(38, 5, 0.7), Vector3(43, 8, 0.88),
		Vector3(52, 5, 1.1), Vector3(55, 10, 0.75), Vector3(61, 7, 1.25), Vector3(65, 4, 0.82),
		Vector3(73, 9, 1.15), Vector3(81, 6, 0.85), Vector3(88, 9, 0.7), Vector3(94, 4, 1.05),
		Vector3(99, 6, 0.75), Vector3(106, 9, 1.1), Vector3(113, 12.5, 0.65), Vector3(119, 10, 1.0),
	], g + TW_S32_TOP, TW_S32_SHOP)
	for duct: Vector3 in [Vector3(8.2, 7.0, 1.05), Vector3(20.1, 6.7, 1.3), Vector3(45.9, 6, 1.45),
			Vector3(68.1, 10.8, 1.1), Vector3(83.5, 7.2, 1.25), Vector3(120.2, 14.7, 1.45)]:
		_kbox(duct.x - duct.z, duct.x + duct.z, -duct.y - 0.55, -duct.y + 0.55,
				g + TW_S32_TOP - 0.25, g + TW_S32_TOP + 0.27, TW_FELT.lightened(0.2))
	_kbox(107.5, 116.8, -16.8, -14.6, g + TW_S32_TOP - 0.24, g + TW_S32_TOP + 0.64, TW_FELT.lightened(0.13))
	_tw_s32_shops()

	for i in [1, 2, 4, 6, 7]:
		var width := _tw_front(TW_S32_FLATS, i)
		var count: int = {1: 5, 2: 3, 4: 29, 6: 3, 7: 4}[i]
		var columns := kit_rhythm(0.45, width - 0.45, _tw_equal_bays(count))
		if i == 4:
			# The yard elevation is cooler than the street, with rose paint on the stair axes.
			_kquad(0.05, width - 0.05, g + TW_S32_BASE_TOP, g + TW_S32_TOP - 0.28, 0.032, Color("#bdc2bf"))
			for k in [2, 7, 12, 17, 22, 27]:
				_kquad(columns[k] - 0.99, columns[k] + 0.99, g + TW_S32_BASE_TOP,
						g + TW_S32_TOP - 0.28, 0.064, Color("#c4a69b"))
			kit_face(0.065)
		kit_panes(columns, _tw_rows(7.55, pitch, 7), 1.15, 1.55, TW_GLASS)


func _tw_s32_shops() -> void:
	var g := _g
	var street_end := TW_S32_BASE[2]
	var w := kit_front_out(TW_S32_BASE[0], street_end, Vector2(0.314, 0.949))
	var centres := kit_rhythm(0.75, w - 0.8, TW_S32_SHOP_WIDTHS)
	var total := 0.0
	for span: float in TW_S32_SHOP_WIDTHS:
		total += span
	for k in centres.size():
		var hw := float(TW_S32_SHOP_WIDTHS[k]) * (w - 1.55) / (2.0 * total) - 0.22
		if k >= 21:
			_tw_s32_east_shop(k, centres[k], hw, w)
			continue
		var awning := TW_CLEAR
		if k in [10, 11, 20]:
			awning = Color("#863c43")
		elif k in [14, 15]:
			awning = Color("#ded6b7")
		kit_use(Use.RETAIL)
		kit_shopfront(centres[k], g + 0.22, g + 3.14, hw, Color("#777a72"), TW_GLASS,
				TW_S32_SHOP.darkened(0.12), awning)
		kit_night("office_rows")
		kit_ribbon(centres[k] - hw, centres[k] + hw, g + 4.45, 1.32, 1.8, TW_FRAME, TW_GLASS)
	kit_ledge(0.35, w - 0.4, g + 4.11, 0.18, TW_S32_SHOP.lightened(0.12), 0.14)
	kit_shade(0.35, w - 0.4, g + 4.10, 0.18, TW_S32_SHOP)
	_tw_s32_pharmacy_return()
	w = _tw_front(TW_S32_BASE, 9)
	kit_use(Use.RETAIL)
	kit_shop_band(0.6, w - 0.8, g + 0.28, g + 3.1, 3.75, TW_GLASS, 0.35)


## Four east-end tenants, keyed to the podium's existing bays from west to east.
func _tw_s32_east_shop(k: int, u: float, hw: float, w: float) -> void:
	var g := _g
	match k:
		21:
			_street_shop(u, hw - 0.10, "MAMMA MIJA", TW_S32_INK, TW_S32_LETTERS, Color("#416447"))
			_tw_s32_terrace(u, hw)
		22:
			_street_shop(u, hw - 0.10, "SUSHI Z WISŁY", TW_S32_INK, TW_S32_LETTERS)
		23:
			# Keep the banner centred on the shop after giving the pharmacy its full eight metres.
			var left := u - hw
			var right := w - 8.21
			var salon := (left + right) * 0.5
			var foot := _street_pavement(salon)
			kit_display_window(salon, foot, foot + 3.16, 0.67, TW_S32_INK, PAL_GLASS_DARK, false, true)
			var pane_hw := (right - left - 1.50) * 0.25
			for s: float in [-1.0, 1.0]:
				var display := salon + s * (0.75 + pane_hw)
				kit_display_window(display, _street_pavement(display) + 0.18, foot + 3.16, pane_hw,
						TW_S32_INK, PAL_GLASS_DARK)
			_kquad(left, right, g + 4.49, g + 5.63, 0.06, Color("#f4f0e8"))
			kit_face(0.06)
			kit_letters("AKADEMIA GRZYWKI", salon, g + 4.86, 0.33, Color("#363334"))
			kit_face(0.0)
			return
		24:
			var door := w - 1.05
			var foot := _street_pavement(door)
			var head := foot + 3.12
			kit_display_window(door, foot, head, 0.73, TW_S32_PHARMACY, PAL_GLASS_DARK, true, true)
			for d: float in [2.85, 4.89, 6.93]:
				_tw_s32_pharmacy_window(w - d, head, 0.96)
			_street_fascia(w - 4.08, 3.79, head + 0.05, "APTEKA POD GRYPĄ", TW_S32_PHARMACY, TW_S32_LETTERS)

	kit_night("office_rows")
	kit_ribbon(u - hw, u + hw, g + 4.45, 1.32, 1.8, TW_FRAME, TW_GLASS)


## Shelf silhouettes are set into the lower pharmacy glazing, behind the sign band.
func _tw_s32_pharmacy_window(u: float, head: float, hw: float) -> void:
	var sill := _street_pavement(u) + 0.27
	kit_display_window(u, sill, head, hw, TW_S32_PHARMACY, Color("#64817b"), true)
	for y: float in [0.47, 0.88]:
		_kquad(u - hw + 0.21, u + hw - 0.21, sill + y, sill + y + 0.055, 0.084, Color("#426058"))
		_kquad(u - 0.37, u + 0.30, sill + y + 0.055, sill + y + 0.18, 0.084, Color("#c5d4b6"))


## Six metres of wraparound pharmacy glass, then the original east return.
func _tw_s32_pharmacy_return() -> void:
	var w := _tw_front(TW_S32_BASE, 2)
	var head := _street_pavement(1.05) + 3.12
	for u: float in [1.11, 3.0, 4.89]:
		_tw_s32_pharmacy_window(u, head, 0.88)
	_street_fascia(3.0, 2.76, head + 0.05, "APTEKA", TW_S32_PHARMACY, TW_S32_LETTERS)
	kit_use(Use.RETAIL)
	var bays := kit_rhythm(0.7, w - 0.7, [1, 1, 1.15, 1, 1, 0.9])
	for i in range(2, bays.size()):
		kit_shopfront(bays[i], _g + 0.22, _g + 3.14, 1.25, Color("#687b75"), TW_GLASS, Color("#526d61"))
	kit_night("office_rows")
	kit_ribbon(0.5, w - 0.5, _g + 4.45, 1.32, 2.9, TW_FRAME, TW_GLASS)

	var u := 0.59
	var y := _street_pavement(u) + 4.0
	var mount := _w(u, 0.0)
	var tip := _w(u, 1.02)
	_kbox(u - 0.055, u + 0.055, 0.01, 0.95, y - 0.055, y + 0.055, TW_S32_INK)
	# A double-sided blade visible along the avenue and on the Wallenberga approach.
	for s: float in [1.0, -1.0]:
		kit_front(mount, tip) if s > 0.0 else kit_front(tip, mount)
		var centre := 0.68 if s > 0.0 else 0.34
		_kquad(centre - 0.32, centre + 0.32, y - 0.32, y + 0.32, 0.031, Color("#154937"))
		var neon := Color("#56eb80")
		_kquad(centre - 0.10, centre + 0.10, y - 0.28, y + 0.28, 0.058, neon, M_LAMP)
		for x: float in [-0.19, 0.19]:
			_kquad(centre + x - 0.09, centre + x + 0.09, y - 0.10, y + 0.10, 0.058, neon, M_LAMP)


## Two dark canvas parasols behind low railings. The opening lines up with the door.
func _tw_s32_terrace(u: float, hw: float) -> void:
	var navy := Color("#28354f")
	for s: float in [-1.0, 1.0]:
		var pole := u + s * 1.02
		var y := _street_pavement(pole, 1.85)
		_kbox(pole - 0.044, pole + 0.044, 1.806, 1.894, y, y + 2.62, TW_S32_INK)
		var cloth := _circle(_w(pole, 1.85), 0.97, 8)
		_mode = M_STONE
		_pyramid(cloth, y + 2.30, y + 2.62, navy)
		_soffit(cloth, y + 2.30, navy.darkened(0.16))
		var inner := u + s * 0.76
		var outer := u + s * (hw - 0.08)
		var fence_y := _street_pavement((inner + outer) * 0.5, 2.92)
		for post: float in [inner, outer]:
			_kbox(post - 0.047, post + 0.047, 2.872, 2.968, fence_y, fence_y + 0.81, TW_S32_INK)
		for dy: float in [0.27, 0.69]:
			_kquad(minf(inner, outer), maxf(inner, outer), fence_y + dy, fence_y + dy + 0.075, 2.92, TW_S32_INK)


## A regular group belongs on a back or an end; street groups specify their measured spans.
func _tw_equal_bays(count: int) -> Array:
	var spans: Array = []
	spans.resize(count)
	spans.fill(1.0)
	return spans


func _tw_build_twarda_1(_site: Dictionary) -> void:
	_g = _ground_under(TW_T1)
	var g := _g
	var w := _tw_front(TW_T1, 0)
	var cols := kit_rhythm(0.45, w - 0.45, TW_T1_BAYS)
	var portal_bay := 2
	var portal := cols[portal_bay]
	# The white passage is open. Both lower walls stop at it and the reveals run across the house.
	var delta := 1.28 if _o.is_equal_approx(TW_T1[0]) else -1.28
	var a := _w(portal - delta, 0.0)
	var b := _w(portal + delta, 0.0)
	var c: Vector2 = Geometry2D.line_intersects_line(b, -_b, TW_T1[2], TW_T1[3] - TW_T1[2])
	var d: Vector2 = Geometry2D.line_intersects_line(a, -_b, TW_T1[2], TW_T1[3] - TW_T1[2])
	var wing_a := PackedVector2Array([TW_T1[0], a, d, TW_T1[3]])
	var wing_b := PackedVector2Array([b, TW_T1[1], TW_T1[2], c])
	_prism(wing_a, g - 0.7, g + 3.35, TW_T1_WALL, TW_CLEAR, M_STONE)
	_prism(wing_b, g - 0.7, g + 3.35, TW_T1_WALL, TW_CLEAR, M_STONE)
	var reveal := _a * signf(delta) * 0.035
	_mode = M_STONE
	_wall(a + reveal, d + reveal, g + 0.02, g + 3.35, reveal.normalized(), TW_FRAME)
	_wall(c - reveal, b - reveal, g + 0.02, g + 3.35, -reveal.normalized(), TW_FRAME)
	var opening := PackedVector2Array([a, b, c, d])
	_mode = M_STONE
	_soffit(kit_ccw(opening), g + 3.35, TW_RANGE_TRIM)
	_tw_deck(TW_T1, g + 3.35, g + TW_RANGE_TOP, TW_T1_WALL)
	_collide(wing_a)
	_collide(wing_b)
	_collide_span(opening, g + 3.35, g + TW_RANGE_TOP)
	_tw_range_street(TW_T1, 0, TW_T1_BAYS, TW_T1_WALL, TW_RANGE_TOP, portal_bay)
	_tw_range_yard(TW_T1, 2, 14)
	var yard := _tw_front(TW_T1, 2)
	for u: float in _spread(0.8, yard - 0.8, 14):
		kit_panes([u - 0.46, u + 0.46], [g + 18.55], 0.50, 0.70, TW_GLASS)
	_tw_front(TW_T1, 0)
	_tw_vents([Vector3(6, 6.5, 0.75), Vector3(19, 5, 1.0), Vector3(32, 7, 0.8), Vector3(43, 6, 0.85)],
			g + TW_RANGE_TOP, TW_RANGE_TRIM)
	for u: float in [9.0, 21.7, 34.9, 45.3]:
		_kbox(u - 3.5, u + 3.5, -8.6, -8.05, g + TW_RANGE_TOP - 0.24, g + TW_RANGE_TOP + 0.20, TW_FELT)


func _tw_build_emilii_plater_36(_site: Dictionary) -> void:
	_g = _ground_under(TW_EP36)
	var g := _g
	_tw_deck(TW_EP36, g - 0.75, g + TW_RANGE_TOP, TW_EP_WALL)
	_tw_deck(TW_EP36_END, g - 0.75, g + TW_RANGE_END_TOP, TW_EP_WALL.darkened(0.07))
	_collide(TW_EP36)
	_collide(TW_EP36_END)
	_tw_range_street(TW_EP36, 4, TW_EP_BAYS, TW_EP_WALL, TW_RANGE_TOP)
	_tw_range_street(TW_EP36, 3, [0.9, 1.15, 1.15], TW_EP_WALL, TW_RANGE_TOP)
	_tw_range_yard(TW_EP36, 1, 15)
	var w := _tw_front(TW_EP36_END, 3)
	kit_use(Use.RETAIL)
	kit_shop_band(0.55, w - 0.55, g + 0.28, g + 3.3, 4.25, TW_GLASS, 0.45)
	kit_ledge(0.18, w - 0.16, g + 3.65, 0.28, TW_RANGE_TRIM, 0.18)
	kit_night("flats_warm")
	kit_casements(kit_rhythm(0.25, w - 0.25, [1, 1.1, 1]), _tw_rows(4.78, 3.04, 4),
			1.66, 0.58, TW_FRAME, TW_GLASS, Bars.MULLION)
	w = _tw_front(TW_EP36_END, 1)
	kit_panes(_spread(0.5, w - 0.5, 3), _tw_rows(4.78, 3.04, 4), 1.36, 1.55, TW_GLASS)
	_kbox(w * 0.58 - 1.18, w * 0.58 + 1.18, -6.7, -5.1, g + TW_RANGE_END_TOP - 0.24,
			g + TW_RANGE_END_TOP + 1.75, TW_FELT.lightened(0.17))
	_tw_front(TW_EP36, 4)
	_tw_vents([Vector3(5, 5, 0.9), Vector3(14, 5, 0.72), Vector3(24, 6, 1.12),
			Vector3(34, 6, 0.77), Vector3(47, 6, 0.9), Vector3(55, 4, 0.75)],
			g + TW_RANGE_TOP, TW_RANGE_TRIM)
	for u: float in [7.5, 19.4, 43.7, 54.0]:
		_kbox(u - 0.85, u + 0.85, -9.3, -8.2, g + TW_RANGE_TOP - 0.24,
				g + TW_RANGE_TOP + 0.24, TW_FELT.lightened(0.16))


## The shallow bands continue past each group of windows and stop below the little attic lights.
func _tw_range_street(ring: PackedVector2Array, edge: int, spans: Array, wall: Color, top: float, portal := -1) -> void:
	var w := _tw_front(ring, edge)
	var cols := kit_rhythm(0.42, w - 0.42, spans)
	var g := _g
	kit_flat(6.0)
	for floor in 4:
		var y := g + 4.72 + floor * 3.25
		for k in cols.size():
			kit_casement(cols[k], y, 1.55, 0.50 if k % 5 == 2 else 0.72, TW_FRAME, TW_GLASS, Bars.MULLION)
		kit_ledge(0.23, w - 0.22, y - 0.24, 0.13, TW_RANGE_TRIM.darkened(0.12), 0.095)
	for u: float in cols:
		kit_panes([u - 0.46, u + 0.46], [g + top - 1.7], 0.57, 0.8, TW_GLASS)
	kit_ledge(0.15, w - 0.14, g + top - 2.04, 0.24, TW_RANGE_TRIM, 0.22)
	kit_shade(0.18, w - 0.17, g + top - 2.05, 0.18, wall)
	if portal < 0:
		_kquad(0.08, w - 0.08, g + 0.05, g + 3.5, 0.035, Color("#a19b8e"))
		kit_face(0.044)
	for k in cols.size():
		if k == portal:
			kit_ledge(cols[k] - 1.43, cols[k] + 1.43, g + 3.34, 0.17, TW_FRAME, 0.13)
			for side: float in [-1.0, 1.0]:
				var jamb := cols[k] + side * 1.35
				_kquad(jamb - 0.075, jamb + 0.075, g + 0.12, g + 3.34, 0.064, TW_FRAME)
		elif portal < 0 and k % 4 in [0, 1]:
			kit_use(Use.RETAIL)
			kit_shopfront(cols[k], g + 0.29, g + 2.8, 0.94, Color("#706d62"), TW_GLASS, wall.darkened(0.16))
		else:
			kit_night("flats_warm")
			kit_casement(cols[k], g + 0.94, 1.85, 0.60, TW_FRAME, TW_GLASS, Bars.MULLION, false)


func _tw_range_yard(ring: PackedVector2Array, edge: int, bays: int) -> void:
	var w := _tw_front(ring, edge)
	var cols := kit_rhythm(0.6, w - 0.6, _tw_equal_bays(bays))
	kit_panes(cols, _tw_rows(4.72, 3.25, 4), 1.39, 1.66, TW_GLASS)


func _tw_build_bagno_7(_site: Dictionary) -> void:
	_tw_bagno(TW_B7, TW_B7_N, TW_B7_S, Color("#9ba98d"), Color("#5cb6ad"),
			Color("#87938f"), [Vector3(7.4, 28.5, 2.8), Vector3(12.5, 32.1, 2.15)], true, Color("#d5e3da"))


func _tw_build_bagno_5(_site: Dictionary) -> void:
	_tw_bagno(TW_B5, TW_B5_N, TW_B5_S, Color("#9eaaa3"), Color("#929e96"),
			Color("#716967"), [Vector3(6.6, 29.8, 2.95), Vector3(12.7, 33.1, 2.35)], false, Color("#dbe4e8"))


func _tw_build_bagno_3(_site: Dictionary) -> void:
	_tw_bagno(TW_B3, TW_B3_N, TW_B3_S, Color("#b5b68a"), Color("#9f9f77"),
			Color("#66746a"), [Vector3(7.4, 31.0, 2.65), Vector3(12.4, 34.0, 2.15)], false, Color("#d3cf8c"))


## A slab with plain corners, generous glazed housing bays and a rooftop behind an open beam.
func _tw_bagno(ring: PackedVector2Array, north: PackedVector2Array, south: PackedVector2Array,
		panel: Color, end_paint: Color, roof: Color, huts: Array, street_end := false,
		end_band := Color.WHITE) -> void:
	_g = minf(_ground_under(ring), minf(_ground_under(north), _ground_under(south)))
	var g := _g
	_tw_deck(ring, g - 0.8, g + TW_BAGNO_EAVE, TW_BAGNO_WALL, roof)
	_collide(ring)
	_tw_bagno_long(ring, 1, TW_BAGNO_EAST, [1, 3, 6], panel)
	_tw_bagno_long(ring, 7, TW_BAGNO_WEST, [1, 4, 6], panel)
	var w := _tw_front(ring, 0)
	kit_flat(6.0)
	kit_face(0.07)
	_kquad(0.05, w - 0.05, g + 2.5, g + TW_BAGNO_EAVE - 1.3, 0.028, Color("#e9ebe4"))
	var end := kit_rhythm(0.68, w - 0.68, [1.2, 1.0, 1.3, 1.12, 1.3, 1.05])
	for floor in 15:
		var y := g + 3.35 + floor * TW_BAGNO_FLOOR
		_kquad(0.16, w - 0.16, y - 0.59, y + 1.82, 0.056, end_band)
		for k in end.size():
			var hw := 0.81 if k % 3 == 1 else 1.01
			kit_casement(end[k], y + 0.30, 1.14, hw, TW_FRAME, TW_GLASS.lightened(0.08), Bars.THIRDS, false)
	_kquad(0.16, w - 0.16, g + TW_BAGNO_EAVE - 1.22, g + TW_BAGNO_EAVE - 0.24,
			0.045, roof.darkened(0.18))
	# The broad, open screen along the roof edge throws a shadow across the deck.
	var deck := g + TW_BAGNO_EAVE - 0.23
	for i in 5:
		var u := lerpf(0.6, w - 0.6, i / 4.0)
		_kbox(u - 0.14, u + 0.14, -2.65, -2.15, deck - 0.03, deck + 1.95, TW_BAGNO_WALL)
	_kbox(0.45, w - 0.45, -2.71, -2.09, deck + 1.95, deck + 2.3, Color("#eeeeea"))
	for i in 4:  # white panels between the posts, dark gaps beside them
		var u0 := lerpf(0.6, w - 0.6, i / 4.0) + 0.4
		_kbox(u0, u0 + (w - 1.2) / 4.0 - 0.8, -2.55, -2.25, deck + 0.15, deck + 1.95, Color("#eeeeea"))
	for hut: Vector3 in huts:
		_kbox(hut.x - 2.25, hut.x + 2.25, -hut.y - 3.7, -hut.y + 3.7,
				deck - 0.04, deck + hut.z, TW_BAGNO_WALL.lightened(0.18))
		_kbox(hut.x - 2.33, hut.x + 2.33, -hut.y - 3.78, -hut.y + 3.78,
				deck + hut.z, deck + hut.z + 0.21, roof.darkened(0.18))
	_kbox(7.9, 8.95, -21.5, -5.4, deck - 0.03, deck + 0.49, roof.darkened(0.25))
	_tw_vents([Vector3(3, 11, 0.8), Vector3(12.3, 16, 0.65), Vector3(4.8, 21.4, 0.65)],
			g + TW_BAGNO_EAVE, TW_BAGNO_WALL)
	for i in range(2, 7):
		w = _tw_front(ring, i)
		if w > 2.7:
			_kquad(0.09, w - 0.09, g + 0.2, g + 2.38, 0.05, end_paint)
	w = _tw_front(ring, 2)
	_kquad(0.08, w - 0.08, g + 2.45, g + TW_BAGNO_EAVE - 0.32, 0.043, panel.lightened(0.33))
	if street_end:
		w = _tw_front(ring, 6)
		kit_panes([w - 0.76], _tw_rows(3.82, TW_BAGNO_FLOOR, 15), 0.64, 0.73, TW_GLASS)
	_tw_bagno_base(north, 0, end_paint, 3.65)
	_tw_bagno_base(south, 2, panel.darkened(0.2), 3.08)


func _tw_bagno_long(ring: PackedVector2Array, edge: int, spans: Array, balconies: Array, panel: Color) -> void:
	var w := _tw_front(ring, edge)
	var cols := kit_rhythm(1.5, w - 1.4, spans)
	var g := _g
	kit_flat(6.0)
	kit_face(0.035)
	for floor in 15:
		var y := g + 3.35 + floor * TW_BAGNO_FLOOR
		_kquad(1.28, w - 1.26, y - 0.38, y + 1.8, 0.028, panel.lightened(0.22))
		for k in cols.size():
			var u := cols[k]
			if k in balconies:
				kit_loggia(u, y + 0.12, 1.90, 1.47, Rail.SOLID, panel.darkened(0.13), TW_BAGNO_WALL, TW_GLASS)
				if floor < 3 or (edge == 7 and floor % 2 == 0):
					kit_balcony_run(u - 1.49, u + 1.49, y - 0.01, Rail.SOLID,
							panel.darkened(0.12), TW_BAGNO_WALL, 0.54, TW_BAGNO_WALL)
			elif floor < 3:
				kit_casement(u, y + 0.39, 1.27, 1.06, TW_FRAME, TW_GLASS, Bars.THIRDS, false)
			else:
				kit_panes([u - 0.72, u, u + 0.72], [y + 0.39], 0.65, 1.21, TW_GLASS, 0.067)
	kit_panes(cols, [g + 0.95], 1.76, 1.42, TW_GLASS, 0.055)


func _tw_bagno_base(ring: PackedVector2Array, edge: int, colour: Color, low: float) -> void:
	var g := _g
	_tw_deck(ring, g - 0.60, g + low, colour, TW_FELT)
	_collide_low(ring, low + 0.3)
	var w := _tw_front(ring, edge, "public_dark")
	kit_lobby(0.65, w - 0.65, 2.48, TW_GLASS, false, true)
	kit_canopy(w * 0.5, g + low - 0.26, w * 0.5 - 0.18, 0.9, TW_BAGNO_WALL, colour)


## The substation keeps the long roof spine and the paired vent runs of the aerial view.
func _tw_build_twarda_1_rozdzielnia(_site: Dictionary) -> void:
	_g = _ground_under(TW_SUBSTATION)
	var g := _g
	var deck := g + 10.9
	_tw_deck(TW_SUBSTATION, g - 0.6, deck, TW_SUB_WALL, TW_SUB_ROOF)
	_collide(TW_SUBSTATION)
	var w := _tw_front(TW_SUBSTATION, 0, "public_dark")
	kit_panes([w * 0.44 - 0.36, w * 0.44 + 0.36], [g + 4.65], 0.46, 1.05, TW_GLASS, 0.05, false)
	kit_ledge(0.18, w - 0.18, g + 10.27, 0.21, TW_SUB_WALL.darkened(0.14), 0.12)
	_kbox(8.7, 11.5, -31.6, -8.6, deck - 0.23, deck + 1.9, TW_SUB_ROOF.lightened(0.17))
	_tw_vents([
		Vector3(4.7, 7.1, 0.75), Vector3(10.3, 5.3, 0.7), Vector3(4.8, 12.2, 0.58),
		Vector3(4.8, 16.3, 0.55), Vector3(4.8, 20.6, 0.62), Vector3(4.8, 24.1, 0.72),
		Vector3(5, 27.7, 0.62), Vector3(5, 31.8, 0.82), Vector3(10.5, 34, 0.62),
		Vector3(12.7, 10.5, 0.82), Vector3(12.7, 18.0, 0.54), Vector3(12.7, 29.0, 0.74),
	], deck, TW_SUB_ROOF.darkened(0.18), 0.70)
	for edge in [1, 2, 3]:
		w = _tw_front(TW_SUBSTATION, edge, "public_dark")
		var count := 3 if edge == 2 else 7
		kit_panes(_spread(0.8, w - 0.8, count), [g + 5.17], 0.86, 1.25, TW_GLASS, 0.05, false)


## The low office, with its green deck and the glass roof that meets the existing western podium.
func _tw_build_twarda_2(_site: Dictionary) -> void:
	_g = _ground_under(TW_T2)
	var g := _g
	_tw_deck(TW_T2, g - 0.55, g + TW_T2_TOP, TW_T2_SPANDREL, Color("#909896"))
	_collide(TW_T2)
	var bays := [8, 14, 3, 13, 1]
	for edge in range(4):
		var w := _tw_front(TW_T2, edge, "office_rows")
		kit_curtain(0.1, w - 0.1, g + 4.06, g + TW_T2_TOP - 0.42, w / bays[edge], 3.25,
				TW_T2_GLASS, TW_T2_SPANDREL, TW_T2_FRAME)
		kit_use(Use.RETAIL)
		kit_shop_band(0.24, w - 0.24, g + 0.21, g + 3.75, 2.53, TW_T2_GLASS.darkened(0.14), 0.62)
		kit_ledge(0.14, w - 0.14, g + 3.82, 0.22, TW_T2_FRAME, 0.085)
	var lawns := Geometry2D.offset_polygon(TW_T2, -1.25, Geometry2D.JOIN_MITER)
	if lawns.size() == 1:
		_mode = M_STONE
		_cap(lawns[0], g + TW_T2_TOP - 0.18, Color("#778363"))
	_tw_front(TW_T2, 3, "office_rows")
	if lawns.size() == 1:
		# The pale walk curves around the rooflight and joins the gravel rim.
		var walk := PackedVector2Array()
		for p: Vector2 in [Vector2(3.8, -1.4), Vector2(6.8, -6.7), Vector2(11.9, -8.6),
				Vector2(17.0, -8.2), Vector2(21.3, -5.5), Vector2(24.2, -1.4)]:
			walk.append(_wl(p))
		for strip: PackedVector2Array in Geometry2D.offset_polyline(walk, 0.34):
			for panel: PackedVector2Array in Geometry2D.intersect_polygons(lawns[0], strip):
				_cap(panel, g + TW_T2_TOP - 0.13, Color("#b2b4ac"))
	_kbox(8.0, 14.5, -6.65, -3.5, g + TW_T2_TOP - 0.22, g + TW_T2_TOP + 1.34, Color("#9b9e94"))
	_kbox(16.8, 21.2, -7.2, -5.6, g + TW_T2_TOP - 0.22, g + TW_T2_TOP + 0.36, Color("#8f9791"))
	_tw_t2_canopy()


## The covered patio is open at pavement level. The steel cap and the glazed nose meet part 3966.
func _tw_t2_canopy() -> void:
	var y := _g + TW_T2_TOP - 0.58
	var a := TW_T2_CANOPY[0]
	var b := TW_T2_CANOPY[1]
	var c := TW_T2_CANOPY[2]
	var d := TW_T2_CANOPY[3]
	_mode = M_GLASS
	_cap(TW_T2_CANOPY, y, Color("#65747a"))
	_soffit(TW_T2_CANOPY, y - 0.09, Color("#4e5d63"))
	for k in range(1, 14):
		var t := k / 14.0
		var front := a.lerp(d, t)
		var back := b.lerp(c, t)
		var w := kit_front(front, back)
		_kbox(0.04, w - 0.04, -0.08, 0.08, y, y + 0.115, TW_T2_FRAME.lightened(0.17))
	var w := _tw_front(TW_T2_CANOPY, 0, "office_rows")
	kit_curtain_grid(0.1, w - 0.1, [y - 2.06, y - 1.03, y - 0.12], 12,
			TW_T2_GLASS.lightened(0.13), TW_T2_FRAME)
	_collide_span(TW_T2_CANOPY, y - 0.2, y + 0.15)
