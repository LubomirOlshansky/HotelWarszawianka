extends "res://scripts/landmarks/shared.gd"
## The houses behind the MDM blocks that a camera over Plac Konstytucji sees (2026-12-23): the white
## Piękna 44, the grey Piękna 46, Willa Struvego in its garden, the little house of Mokotowska 25
## under a half red roof and the corner of plac Zbawiciela under blue-grey sheet. Shapes come from the
## 3D view and the 2018 laser heights (docs/landmarks/specs/<key>.md). The silver-roofed houses of
## Koszykowa and Mokotowska keep their measured shape and take their own colours, dormers and flues.
## Heights are metres over the house's lowest ground; plan points are world metres.
const MH_CLEAR := Color(0, 0, 0, 0)
const MH_GLASS := Color("#47535d")
const MH_WHITE := Color("#eeebe3")
const MH_ZINC := Color("#a9b2b8")
const MH_FELT := Color("#4b4e54")

const P44_STREET := [Vector2(-680.1, 1190.2), Vector2(-655.0, 1187.0)]
const P44_RIDGE := [Vector2(-680.9, 1183.7), Vector2(-655.8, 1180.4)]
const P44: PackedVector2Array = [Vector2(-680.1, 1190.2), Vector2(-655.0, 1187.0), Vector2(-655.8, 1180.4), Vector2(-656.6, 1174.3),
		Vector2(-658.4, 1158.9), Vector2(-664.4, 1159.6), Vector2(-662.9, 1174.9), Vector2(-675.9, 1176.5), Vector2(-677.3, 1161.2),
		Vector2(-683.7, 1161.9), Vector2(-681.9, 1177.2), Vector2(-680.9, 1183.7)]
const P44_EAVE := 23.0
const P44_TOP := 26.0
const P44_WING := 25.6
const P44_CREAM := Color("#dccbaa")
const P44_GREY := Color("#d3d4d2")

const P46: PackedVector2Array = [Vector2(-722.3, 1170.9), Vector2(-713.0, 1199.9), Vector2(-686.7, 1191.5), Vector2(-696.2, 1162.5)]
const P46_LOW: PackedVector2Array = [Vector2(-725.3, 1161.6), Vector2(-722.3, 1170.9), Vector2(-696.2, 1162.5), Vector2(-699.3, 1153.1)]
const P46_HALL: PackedVector2Array = [Vector2(-712.8, 1168.2), Vector2(-705.5, 1190.9), Vector2(-698.2, 1188.5), Vector2(-705.5, 1165.8)]
const P46_SIDE: PackedVector2Array = [Vector2(-714.6, 1178.0), Vector2(-712.0, 1192.4), Vector2(-706.0, 1190.6), Vector2(-709.9, 1178.4)]
const P46_WALL := Color("#a3a6ab")
const P46_KERB := Color("#d5d7d6")
const P46_TOP := 17.8
const P46_LOW_TOP := 14.2
const P46_HALL_TOP := 21.1

const STRUVE_BODY: PackedVector2Array = [Vector2(-679.0, 1138.1), Vector2(-675.2, 1151.6), Vector2(-667.8, 1149.6), Vector2(-671.4, 1136.0)]
const STRUVE_EAST: PackedVector2Array = [Vector2(-671.4, 1136.0), Vector2(-669.6, 1142.6), Vector2(-662.6, 1140.4), Vector2(-664.0, 1134.0)]
const STRUVE_WEST: PackedVector2Array = [Vector2(-682.7, 1143.6), Vector2(-680.7, 1150.3), Vector2(-675.6, 1149.0), Vector2(-677.6, 1142.2)]
const STRUVE_TOWER: PackedVector2Array = [Vector2(-671.4, 1143.1), Vector2(-670.2, 1147.4), Vector2(-666.4, 1146.3), Vector2(-667.5, 1142.0)]
const STRUVE_WALL := Color("#dcc28d")
const STRUVE_TRIM := Color("#f0e6cb")
const STRUVE_ROOF := Color("#7f8f86")

const M25: PackedVector2Array = [Vector2(-404.2, 1416.0), Vector2(-405.7, 1437.4), Vector2(-393.5, 1438.4), Vector2(-391.8, 1416.8)]
const M25_WALL := Color("#e4dccb")
const M25_GABLE := Color("#eee9e0")
const M25_SLATE := Color("#5f666c")
const M25_TILE := Color("#b9453a")
const M25_TEAL := Color("#3f9a8a")
const M25_WEST := 12.8
const M25_EAST := 10.1
const M25_RIDGE := 14.7

## The corner of plac Zbawiciela: the outer ring at the eaves and the ring of the sunk plant deck.
const M21: PackedVector2Array = [Vector2(-430.8, 1481.2), Vector2(-418.3, 1516.1), Vector2(-403.9, 1516.7), Vector2(-392.6, 1490.2),
		Vector2(-405.4, 1484.2), Vector2(-415.6, 1485.6), Vector2(-418.6, 1476.9)]
const M21_DECK: PackedVector2Array = [Vector2(-425.0, 1484.0), Vector2(-415.2, 1511.2), Vector2(-407.4, 1511.4), Vector2(-399.4, 1492.4),
		Vector2(-404.3, 1490.4), Vector2(-418.0, 1491.3), Vector2(-421.1, 1482.6)]
const M21_LOW: PackedVector2Array = [Vector2(-418.6, 1476.9), Vector2(-415.6, 1485.6), Vector2(-405.4, 1484.2), Vector2(-403.7, 1480.4)]
const M21_LINK: PackedVector2Array = [Vector2(-403.7, 1480.0), Vector2(-405.4, 1484.2), Vector2(-392.6, 1490.2), Vector2(-391.0, 1485.2)]
const M21_WALL := Color("#d8cbb6")
const M21_SHEET := Color("#8697a1")
const M21_GREEN := Color("#6f988c")
const M21_EAVE := 22.0
const M21_TOP := 24.5

## The houses that keep their laser-measured shape: key, points inside each mapped part, wall and roof
## colours, and what stands on the roofs: [plan point, height over the ground, "flue" | "dormer", the
## way a dormer looks].
const MH_KEPT := [
	["koszykowa_35", [Vector2(-404.5, 1330.0), Vector2(-387.0, 1315.0)], "#c3c4c6", "#b3bbc0", [
		[Vector2(-412.0, 1313.4), 28.6, "flue", Vector2.ZERO], [Vector2(-403.0, 1326.0), 26.4, "flue", Vector2.ZERO],
		[Vector2(-404.6, 1333.6), 26.0, "dormer", Vector2(-1.0, 0.05)], [Vector2(-404.0, 1321.6), 25.8, "dormer", Vector2(-1.0, 0.05)],
		[Vector2(-409.6, 1310.6), 27.6, "dormer", Vector2(-0.1, -1.0)]]],
	["mokotowska_29a", [Vector2(-405.0, 1345.0), Vector2(-394.0, 1377.0), Vector2(-375.0, 1378.0)], "#e3c9a0", "#a9b1b6", [
		[Vector2(-415.0, 1344.0), 27.2, "flue", Vector2.ZERO], [Vector2(-407.0, 1350.0), 27.0, "flue", Vector2.ZERO],
		[Vector2(-409.0, 1367.5), 20.6, "dormer", Vector2(-1.0, 0.05)], [Vector2(-396.0, 1375.6), 16.0, "flue", Vector2.ZERO],
		[Vector2(-388.0, 1377.0), 14.4, "flue", Vector2.ZERO], [Vector2(-372.5, 1378.4), 8.8, "dormer", Vector2(0.1, 1.0)]]],
	["mokotowska_14", [Vector2(-365.0, 1488.0), Vector2(-372.0, 1510.0)], "#8d8277", "#54565a", [
		[Vector2(-366.0, 1488.5), 32.8, "flue", Vector2.ZERO], [Vector2(-352.0, 1492.6), 32.6, "flue", Vector2.ZERO],
		[Vector2(-371.0, 1500.0), 32.9, "flue", Vector2.ZERO]]],
]
## Mokotowska 14's back house on plac Zbawiciela has a tall pale sheet roof beside the flat dark one.
const MH_ZONES := {"mokotowska_14": [{"ring": [Vector2(-377.9, 1501.2), Vector2(-364.0, 1507.5), Vector2(-352.3, 1512.8), Vector2(-350.0, 1540.0),
		Vector2(-392.0, 1540.0), Vector2(-392.0, 1512.0)], "roof": "#a4b1b8"}]}


func _find_mdm_houses() -> void:
	_mh_find("piekna_44", [Vector2(-668.0, 1182.0)], [P44])
	_mh_find("piekna_46", [Vector2(-705.0, 1182.0), Vector2(-711.0, 1163.0)], [P46, P46_LOW])
	_mh_find("willa_struvego", [Vector2(-673.0, 1143.0)], [STRUVE_BODY, STRUVE_EAST, STRUVE_WEST])
	_mh_find("mokotowska_25", [Vector2(-398.0, 1428.0)], [M25])
	_mh_find("zbawiciela_corner", [Vector2(-411.0, 1500.0)], [M21, M21_LOW, M21_LINK])
	for row: Array in MH_KEPT:
		if not _mh_find(row[0], row[1], []):
			continue
		sites[-1]["skin"] = {"mode": M_MONUMENT, "wall": Color(row[2]), "roof": Color(row[3])}
		if MH_ZONES.has(row[0]):
			var patches: Array = []
			for patch: Dictionary in MH_ZONES[row[0]]:
				patches.append({"ring": PackedVector2Array(patch["ring"]), "roof": Color(patch["roof"])})
			sites[-1]["skin"]["roof_zones"] = patches
		sites[-1]["quiet"] = true
		sites[-1]["roof_things"] = row[4]


## One site over the mapped outlines that hold the anchors. The map drops its own house by the mean
## of its corners and the measured roof by the middle of its box; a bent outline can leave either
## point outside, so a small square on each joins the zone.
func _mh_find(key: String, anchors: Array, rings: Array) -> bool:
	var zones: Array = []
	for at: Vector2 in anchors:
		var ring := _tallest_at(at)
		if ring.size() < 3:
			return false
		zones.append(ring)
		var box := Rect2(ring[0], Vector2.ZERO)
		for p in ring:
			box = box.expand(p)
		for middle: Vector2 in [_centre(ring), box.get_center()]:
			# Even a middle just inside counts: the measured outline differs by half a metre.
			zones.append(_square(middle, 1.2))
	_add_site(key, zones)
	if not rings.is_empty():
		sites[-1]["box"] = sites[-1]["box"].grow(1.5)
		var picks: Array[PackedVector2Array] = []
		picks.assign(rings)
		sites[-1]["pick_rings"] = picks
	return true


# --- shared by these houses only ---

func _mh_front(ring: PackedVector2Array, edge: int, profile := "flats_warm") -> float:
	var width := kit_front_out(ring[edge], ring[(edge + 1) % ring.size()], _out(ring, ring[edge], ring[(edge + 1) % ring.size()]))
	kit_night(profile)
	return width


## One wall of a ring whose top may slope: `ya` over the first corner, `yb` over the second.
func _mh_wall(ring: PackedVector2Array, edge: int, ya: float, yb: float, colour: Color) -> void:
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var out := _out(ring, a, b)
	_mode = M_STONE
	_quad(Vector3(a.x, _g - 0.8, a.y), Vector3(b.x, _g - 0.8, b.y), Vector3(b.x, _g + yb, b.y), Vector3(a.x, _g + ya, a.y),
			Vector3(out.x, 0.0, out.y), colour)


## A seamed sheet slope between plan points in world metres: the eave a-b, the ridge d-c.
func _mh_slope(a: Vector2, b: Vector2, c: Vector2, d: Vector2, ya: float, yb: float, yc: float, yd: float, colour: Color, step := 1.4) -> void:
	_o = Vector2.ZERO
	_a = Vector2.RIGHT
	_b = Vector2.DOWN
	kit_seamed_pitch(Vector3(a.x, _g + ya, a.y), Vector3(b.x, _g + yb, b.y), Vector3(d.x, _g + yd, d.y), Vector3(c.x, _g + yc, c.y), colour, step)


## A flat roof behind a kerb: walls to `top`, the felt 0.45 m lower.
func _mh_flat(ring: PackedVector2Array, foot: float, top: float, wall: Color, felt: Color, kerb: Color) -> void:
	_prism(ring, _g + foot, _g + top, wall, MH_CLEAR, M_STONE)
	_mode = M_STONE
	_cap(ring, _g + top - 0.45, felt)
	var inner := _ring_out(ring, -0.4)
	for i in ring.size():
		var j := (i + 1) % ring.size()
		_wall(inner[j], inner[i], _g + top - 0.45, _g + top, -_out(ring, ring[i], ring[j]), kerb.darkened(0.15))
	_strip(inner, ring, _g + top, kerb)


## A box in world metres on a roof, its long side along `along`.
func _mh_box(at: Vector2, along: Vector2, half: Vector2, y0: float, y1: float, colour: Color, top := MH_CLEAR) -> void:
	_o = at
	_a = along.normalized()
	_b = Vector2(-_a.y, _a.x)
	_lbox(0.0, 0.0, half.x, half.y, _g + y0, _g + y1, colour, M_STONE, top)


func _build_mh_kept(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	for row: Array in site["roof_things"]:
		var at: Vector2 = row[0]
		var y := float(row[1])
		if row[2] == "flue":
			_mh_box(at, Vector2(1.0, 0.08), Vector2(0.45, 1.1), y - 2.6, y + 0.9, Color("#c9c3b8"), Color("#6a6d72"))
		else:
			kit_dormer(at, row[3], _g + y - 0.6, Color("#b9c1c6"), MH_WHITE, MH_GLASS)


# --- Piękna 44 ---

func _build_piekna_44(_site: Dictionary) -> void:
	_g = _ground_under(P44)
	var tops := [P44_EAVE, P44_EAVE, P44_TOP, P44_WING, P44_WING, P44_WING, P44_WING, P44_WING, P44_WING, P44_WING, P44_WING, P44_TOP]
	var colours := [MH_WHITE, P44_CREAM, P44_CREAM, P44_CREAM, MH_WHITE, MH_WHITE, MH_WHITE, MH_WHITE, P44_GREY, P44_GREY, P44_GREY, P44_GREY]
	for i in P44.size():
		_mh_wall(P44, i, tops[i], tops[(i + 1) % P44.size()], colours[i])
	_collide(P44)
	# The street slope, the flat fall to the yard behind the ridge and the two wings, all light sheet.
	_mh_slope(P44[0], P44[1], P44[2], P44[11], P44_EAVE, P44_EAVE, P44_TOP, P44_TOP, MH_ZINC)
	_mh_slope(P44[10], P44[3], P44[2], P44[11], P44_WING, P44_WING, P44_TOP, P44_TOP, MH_ZINC.lightened(0.08))
	_mh_slope(P44[4], P44[3], P44[6], P44[5], P44_WING, P44_WING, P44_WING - 0.02, P44_WING - 0.02, MH_ZINC.lightened(0.08), 1.0)
	_mh_slope(P44[10], P44[9], P44[8], P44[7], P44_WING, P44_WING, P44_WING - 0.02, P44_WING - 0.02, MH_ZINC.lightened(0.08), 1.0)
	_cap(PackedVector2Array([P44[10], P44[3], P44[6], P44[7]]), _g + P44_WING, MH_ZINC.lightened(0.08))
	_p44_roof_things()
	_p44_street()
	_p44_yard()


## Eight roof windows on the street slope, the long flues with the stair heads, plant on the west wing.
func _p44_roof_things() -> void:
	var along: Vector2 = (P44[1] - P44[0]).normalized()
	var back: Vector2 = (P44[11] - P44[0]).normalized()
	_o = P44[0]
	_a = along
	_b = back
	var rise := (P44_TOP - P44_EAVE) / P44[0].distance_to(P44[11])
	for u: float in [2.6, 6.0, 7.4, 10.0, 11.6, 17.6, 18.9, 22.4]:
		var v := 4.2 if u > 20.0 else 3.4
		kit_pitch_rooflight(Vector3(u, _g + P44_EAVE + v * rise, v), Vector2(0.95, 1.4), Vector2(0.0, rise), Color("#8b949b"), MH_GLASS)
	for row: Array in [[P44_RIDGE[0].lerp(P44_RIDGE[1], 0.32) - back * 0.4, 2.3], [P44_RIDGE[0].lerp(P44_RIDGE[1], 0.14), 1.2],
			[P44_RIDGE[0].lerp(P44_RIDGE[1], 0.62) - back * 1.2, 1.9], [P44_RIDGE[0].lerp(P44_RIDGE[1], 0.66) + back * 2.0, 1.6],
			[P44_RIDGE[0].lerp(P44_RIDGE[1], 0.93), 1.0]]:
		_mh_box(row[0], along, Vector2(row[1], 0.55), P44_TOP - 0.8, P44_TOP + 1.2, MH_WHITE.darkened(0.12), Color("#858d94"))
	for at: Vector2 in [Vector2(-679.8, 1168.4), Vector2(-680.2, 1173.4), Vector2(-660.9, 1167.4)]:
		_mh_box(at, along, Vector2(1.9, 0.7), P44_WING - 0.1, P44_WING + 1.3, MH_WHITE.darkened(0.16), Color("#858d94"))
	for at: Vector2 in [Vector2(-658.4, 1171.6), Vector2(-658.0, 1175.0), Vector2(-659.4, 1164.0)]:
		_mh_box(at, along, Vector2(0.5, 0.7), P44_WING - 0.1, P44_WING + 0.25, Color("#8b949b"), MH_GLASS)


func _p44_street() -> void:
	var g := _g
	var width := _mh_front(P44, 0)
	kit_flat(6.3)
	_kquad(0.0, width, g - 0.4, g + 3.4, 0.03, Color("#cfcabf"))
	kit_ledge(0.0, width, g + 3.4, 0.22, MH_WHITE, 0.16)
	kit_cornice(0.0, width, g + P44_EAVE - 0.5, MH_WHITE, 0.4, 0.55)
	kit_face(0.03)
	for k in 8:
		var u := width * (float(k) + 0.5) / 8.0
		if k == 4:
			kit_gateway(u, g, 2.5, 0.95, MH_WHITE)
		else:
			kit_casement(u, g + 1.0, 1.7, 0.72, MH_WHITE, MH_GLASS, Bars.MULLION)
	kit_face(0.0)
	for floor in 6:
		var y := g + 4.5 + 3.05 * floor
		for k in 8:
			var u := width * (float(k) + 0.5) / 8.0
			if k in [3, 5] and floor in [1, 2, 3]:
				kit_french_balcony(u, y - 0.4, 2.2, 0.62, MH_WHITE, PAL_IRON)
			else:
				kit_tenement_window(u, y, 1.75, 0.6, MH_WHITE, MH_WHITE.darkened(0.06), Head.LINTEL if floor < 2 else Head.NONE, MH_GLASS)


## The bare end wall to the east with its one double column of small windows, the yard's fronts and
## the narrow ends of both wings under their steep strip of sheet.
func _p44_yard() -> void:
	var g := _g
	var width := _mh_front(P44, 3)
	for floor in 6:
		kit_casements([5.4, 6.7], [g + 5.4 + 3.05 * floor], 1.15, 0.36, MH_WHITE, MH_GLASS, Bars.NONE)
	for y: float in [7.6, 14.0, 20.2]:
		_kquad(0.1, width - 0.1, g + y, g + y + 0.1, 0.03, P44_CREAM.darkened(0.08))
	for end: Array in [[4, [1.6, 4.4]], [8, [3.2]]]:
		width = _mh_front(P44, end[0])
		_kquad(0.0, width, g + P44_WING - 2.7, g + P44_WING, 0.05, MH_ZINC.darkened(0.22))
		for floor in 7:
			kit_casements(end[1], [g + 1.6 + 3.05 * floor], 1.55, 0.55, MH_WHITE, MH_GLASS, Bars.MULLION)
			kit_ledge(0.0, width, g + 4.3 + 3.05 * floor, 0.1, MH_WHITE.darkened(0.1), 0.05)
	for side: int in [5, 6, 7]:
		width = _mh_front(P44, side)
		var cols := _spread(0.8, width - 0.8, 4)
		for floor in 7:
			kit_casements(cols, [g + 1.6 + 3.05 * floor], 1.55, 0.52, MH_WHITE, MH_GLASS, Bars.MULLION)


# --- Piękna 46 ---

func _build_piekna_46(_site: Dictionary) -> void:
	_g = _ground_under(P46)
	_mh_flat(P46, -0.8, P46_TOP, P46_WALL, MH_FELT, P46_KERB)
	_mh_flat(P46_LOW, -0.8, P46_LOW_TOP, P46_WALL.lightened(0.05), Color("#393c42"), P46_KERB)
	_mh_flat(P46_HALL, P46_TOP - 0.5, P46_HALL_TOP, P46_WALL.lightened(0.12), MH_FELT.lightened(0.05), P46_KERB)
	_mh_flat(P46_SIDE, P46_TOP - 0.5, P46_TOP + 2.0, P46_WALL.lightened(0.06), MH_FELT, P46_KERB)
	_collide(P46)
	_collide(P46_LOW)
	var g := _g
	# Long windows on both streets and the yard side, five floors between grey bands.
	for side: int in [0, 1, 2]:
		var width := _mh_front(P46, side, "office_late")
		_kquad(0.0, width, g - 0.4, g + 0.9, 0.06, P46_WALL.darkened(0.3))
		for floor in 5:
			var y := g + 1.5 + 3.3 * floor
			kit_ribbon(0.8, width - 0.8, y, 1.55, 1.7, P46_KERB, MH_GLASS)
			_kquad(0.0, width, y + 1.95, y + 2.05, 0.03, P46_WALL.darkened(0.16))
	for side: int in [0, 2]:
		var width := _mh_front(P46_LOW, side, "office_late")
		for floor in 4:
			kit_ribbon(1.0, width - 1.0, g + 1.5 + 3.3 * floor, 1.45, 1.7, P46_KERB, MH_GLASS)
	# The blank north wall in tall panels, and the glazed upper wall over the low roof.
	var blank := _mh_front(P46_LOW, 3)
	for u: float in [blank * 0.33, blank * 0.66]:
		_kquad(u - 0.05, u + 0.05, g, g + P46_LOW_TOP - 0.2, 0.03, P46_WALL.darkened(0.2))
	var upper := _mh_front(P46, 3, "office_late")
	_kquad(upper * 0.34, upper * 0.66, g + P46_LOW_TOP + 0.3, g + P46_TOP - 0.6, 0.03, MH_GLASS.lightened(0.12))
	# The street door under a flat canopy, with steps.
	var south := _mh_front(P46, 1, "office_late")
	_kbox(south * 0.42, south * 0.76, 0.0, 2.2, g + 3.1, g + 3.4, P46_KERB)
	_kbox(south * 0.42, south * 0.76, 0.0, 1.8, g - 0.4, g + 0.3, Color("#b9bab8"))
	_kquad(south * 0.5, south * 0.68, g + 0.3, g + 3.0, 0.14, MH_GLASS.darkened(0.2))
	# The roof: two rows of vents down the raised hall, hatches, the long duct on the east deck.
	var along: Vector2 = (P46_HALL[1] - P46_HALL[0]).normalized()
	var across := Vector2(-along.y, along.x)
	var middle := _centre(P46_HALL)
	for k in 4:
		for side: float in [-1.5, 1.5]:
			_mh_box(middle + along * (1.0 + 2.2 * k) + across * side, along, Vector2(0.6, 0.75), P46_HALL_TOP - 0.5, P46_HALL_TOP + 0.55,
					Color("#2f3338"), Color("#25282c"))
	for row: Array in [[Vector2(-692.6, 1181.0), 0.5, 5.5], [Vector2(-690.6, 1189.0), 0.6, 1.4], [Vector2(-701.6, 1193.2), 0.6, 1.0],
			[Vector2(-718.4, 1176.0), 0.7, 2.6]]:
		_mh_box(row[0], along, Vector2(row[2], row[1]), P46_TOP - 0.5, P46_TOP + 0.7, P46_WALL.lightened(0.15), MH_FELT.lightened(0.15))
	for at: Vector2 in [Vector2(-703.0, 1161.0), Vector2(-714.0, 1163.6)]:
		_mh_box(at, along, Vector2(0.8, 1.1), P46_LOW_TOP - 0.5, P46_LOW_TOP + 0.3, P46_KERB, MH_GLASS)


# --- Willa Struvego ---

func _build_willa_struvego(_site: Dictionary) -> void:
	_g = _ground_under(STRUVE_BODY)
	var g := _g
	_struve_gabled(STRUVE_BODY, 8.2, 9.8)
	_struve_gabled(STRUVE_WEST, 5.6, 7.1)
	# The east wing's ridge runs into the house, so it turns the other way.
	_struve_gabled(PackedVector2Array([STRUVE_EAST[3], STRUVE_EAST[0], STRUVE_EAST[1], STRUVE_EAST[2]]), 6.4, 7.9)
	# The low stair tower over the garden door.
	_prism(STRUVE_TOWER, g + 5.0, g + 10.9, STRUVE_WALL.lightened(0.06), MH_CLEAR, M_STONE)
	_mode = M_STONE
	_frustum(_ring_out(STRUVE_TOWER, 0.35), g + 10.9, _ring_out(STRUVE_TOWER, -1.5), g + 12.4, STRUVE_ROOF, STRUVE_ROOF.lightened(0.1))
	for ring: PackedVector2Array in [STRUVE_BODY, STRUVE_WEST, STRUVE_EAST]:
		_collide(ring)
	for row: Array in [[STRUVE_BODY, 0, 5, 2], [STRUVE_BODY, 1, 2, 2], [STRUVE_BODY, 3, 2, 2], [STRUVE_BODY, 2, 3, 2],
			[STRUVE_EAST, 1, 2, 1], [STRUVE_EAST, 2, 2, 1], [STRUVE_EAST, 3, 2, 1], [STRUVE_WEST, 0, 2, 1], [STRUVE_WEST, 1, 2, 1], [STRUVE_WEST, 3, 2, 1]]:
		var width := _mh_front(row[0], row[1])
		var top := 8.2 if row[3] == 2 else 5.6
		_kquad(0.0, width, g - 0.4, g + 0.8, 0.03, Color("#a99b80"))
		kit_ledge(0.0, width, g + top - 0.35, 0.22, STRUVE_TRIM, 0.18)
		if row[3] == 2:
			kit_ledge(0.0, width, g + 4.5, 0.18, STRUVE_TRIM, 0.1)
		for floor in int(row[3]):
			for u: float in _spread(0.7, width - 0.7, row[2]):
				kit_tenement_window(u, g + 1.5 + 3.7 * floor, 1.75, 0.5, MH_WHITE, STRUVE_TRIM, Head.LINTEL, MH_GLASS)
	for at: Vector2 in [Vector2(-674.4, 1141.6), Vector2(-673.4, 1147.8)]:
		_mh_box(at, Vector2(1.0, -0.27), Vector2(0.7, 0.35), 8.6, 11.0, Color("#b98f6d"), Color("#7b7e80"))


## A small house under two seamed slopes with the ridge along edge 0 (and 2), eaves 0.4 m out.
func _struve_gabled(ring: PackedVector2Array, eave: float, ridge: float) -> void:
	_prism(ring, _g - 0.8, _g + eave, STRUVE_WALL, MH_CLEAR, M_STONE)
	var outer := _ring_out(ring, 0.4)
	var from := outer[0].lerp(outer[3], 0.5)
	var to := outer[1].lerp(outer[2], 0.5)
	_mh_slope(outer[0], outer[1], to, from, eave, eave, ridge, ridge, STRUVE_ROOF, 1.0)
	_mh_slope(outer[2], outer[3], from, to, eave, eave, ridge, ridge, STRUVE_ROOF.lightened(0.05), 1.0)
	_mode = M_STONE
	for end: Array in [[ring[0], ring[3]], [ring[1], ring[2]]]:
		var a: Vector2 = end[0]
		var b: Vector2 = end[1]
		var peak := a.lerp(b, 0.5)
		var out := _out(ring, a, b)
		var flat := Vector2(-1, -1)
		_tri(Vector3(a.x, _g + eave, a.y), Vector3(b.x, _g + eave, b.y), Vector3(peak.x, _g + ridge - 0.05, peak.y),
				Vector3(out.x, 0.0, out.y), STRUVE_WALL.lightened(0.05), flat, flat, flat, -1.0)


# --- Mokotowska 25 ---

func _build_mokotowska_25(_site: Dictionary) -> void:
	_g = _ground_under(M25)
	var g := _g
	var south := M25[1].lerp(M25[2], 0.47)
	var north := M25[0].lerp(M25[3], 0.49)
	# West, south, east and north walls; the gables follow the two unequal slopes.
	var ring := PackedVector2Array([M25[0], M25[1], south, M25[2], M25[3], north])
	var tops := [M25_WEST, M25_WEST, M25_RIDGE, M25_EAST, M25_EAST, M25_RIDGE]
	for i in ring.size():
		_mh_wall(ring, i, tops[i], tops[(i + 1) % ring.size()], M25_WALL if i in [0, 3] else M25_GABLE)
	_collide(M25)
	_mh_slope(M25[0] + Vector2(-0.4, 0.0), M25[1] + Vector2(-0.4, 0.0), south, north, M25_WEST - 0.1, M25_WEST - 0.1, M25_RIDGE, M25_RIDGE, M25_SLATE, 0.9)
	_mh_slope(M25[2] + Vector2(0.5, 0.0), M25[3] + Vector2(0.5, 0.0), north, south, M25_EAST - 0.3, M25_EAST - 0.3, M25_RIDGE, M25_RIDGE, M25_TILE, 1.6)
	# The turquoise hipped dormer that looks east out of the tiles.
	var at := Vector2(-393.8, 1427.6)
	_mh_box(at, Vector2(1.0, -0.08), Vector2(1.5, 1.6), 9.6, 12.4, M25_WALL)
	_mode = M_STONE
	_frustum(_rect(0.0, 0.0, 1.9, 2.0), g + 12.4, _rect(-0.6, 0.0, 0.2, 0.2), g + 14.0, M25_TEAL, M25_TEAL)
	# A row of roof windows along the ridge on the dark side, and the flues.
	for k in 9:
		_mh_box(north.lerp(south, (float(k) + 0.8) / 10.0) + Vector2(-0.75, 0.05), Vector2(0.07, -1.0), Vector2(0.75, 0.3), M25_RIDGE - 0.6, M25_RIDGE - 0.12,
				Color("#7c858b"), MH_GLASS)
	for row: Vector2 in [Vector2(-401.6, 1421.4), Vector2(-402.6, 1432.0), Vector2(-394.4, 1420.0)]:
		_mh_box(row, Vector2(0.07, -1.0), Vector2(0.8, 0.35), 11.5, 15.2, M25_GABLE, M25_SLATE)
	# The round stair bay on the west front, under a cone.
	var bay := _circle(Vector2(-404.7, 1425.1), 1.7, 10)
	_prism(bay, g - 0.8, g + 12.9, M25_WALL.lightened(0.05), MH_CLEAR, M_STONE)
	_mode = M_STONE
	_pyramid(_circle(Vector2(-404.7, 1425.1), 2.0, 10), g + 12.9, g + 14.5, M25_SLATE)
	for row: Array in [[0, [1.8, 4.4, 7.0, 12.4, 15.0, 17.6, 20.0], 4], [2, [2.0, 5.0, 8.0, 11.0, 14.0, 17.0, 19.8], 3]]:
		var width := _mh_front(M25, row[0])
		_kquad(0.0, width, g - 0.4, g + 1.0, 0.03, Color("#b7ad9c"))
		kit_ledge(0.0, width, g + (M25_WEST if row[0] == 0 else M25_EAST) - 0.45, 0.25, MH_WHITE, 0.2)
		kit_ledge(0.0, width, g + 4.2, 0.16, MH_WHITE, 0.08)
		for floor in int(row[2]):
			for u: float in row[1]:
				kit_casement(u, g + 1.6 + 3.05 * floor, 1.55, 0.5, MH_WHITE, MH_GLASS, Bars.MULLION)
	var end := _mh_front(M25, 1)
	for floor in 4:
		kit_casements([end * 0.3, end * 0.62], [g + 1.6 + 3.05 * floor], 1.4, 0.45, MH_WHITE, MH_GLASS, Bars.MULLION)
	end = _mh_front(M25, 3)
	kit_casement(end * 0.5, g + 10.6, 1.3, 0.45, MH_WHITE, MH_GLASS, Bars.MULLION)


# --- the corner of plac Zbawiciela, Mokotowska 21A ---

func _build_zbawiciela_corner(_site: Dictionary) -> void:
	_g = _ground_under(M21)
	var g := _g
	_prism(M21, g - 0.8, g + M21_EAVE, M21_WALL, MH_CLEAR, M_STONE)
	_mh_flat(M21_LOW, -0.8, 5.6, M21_WALL, MH_FELT, P46_KERB)
	_mh_flat(M21_LINK, -0.8, 19.7, Color("#7f8d95"), MH_FELT, P46_KERB)
	for ring: PackedVector2Array in [M21, M21_LOW, M21_LINK]:
		_collide(ring)
	var n := M21.size()
	var eaves := _ring_out(M21, 0.35)
	for i in n:
		var j := (i + 1) % n
		_mh_slope(eaves[i], eaves[j], M21_DECK[j], M21_DECK[i], M21_EAVE, M21_EAVE, M21_TOP, M21_TOP, M21_SHEET.lightened(0.05 * float(i % 2)), 0.8)
	# The plant deck lies sunk behind the ridge: a pale kerb, then air handlers in rows.
	var inner := _ring_out(M21_DECK, -0.5)
	_mode = M_STONE
	_strip(inner, M21_DECK, g + M21_TOP + 0.02, P46_KERB)
	for i in n:
		var j := (i + 1) % n
		_wall(inner[j], inner[i], g + 22.6, g + M21_TOP, -_out(M21_DECK, M21_DECK[i], M21_DECK[j]), Color("#b8bbb9"))
	_cap(inner, g + 22.6, MH_FELT.darkened(0.15))
	var along := Vector2(0.338, 0.941)
	for row: Array in [[Vector2(-409.6, 1496.6), 2.4, 1.5, 1.7], [Vector2(-405.4, 1498.4), 1.6, 1.1, 1.5], [Vector2(-413.4, 1498.0), 2.8, 0.9, 1.4],
			[Vector2(-408.8, 1503.4), 2.0, 1.6, 1.8], [Vector2(-412.6, 1505.6), 1.4, 1.0, 1.3], [Vector2(-409.6, 1508.0), 1.0, 1.4, 1.2],
			[Vector2(-404.0, 1494.4), 0.9, 1.6, 1.2], [Vector2(-421.0, 1490.4), 2.6, 0.6, 1.2]]:
		_mh_box(row[0], along, Vector2(row[1], row[2]), 22.5, 22.6 + row[3], Color("#c9c6bd"), Color("#8b8c8a"))
	for k in 4:
		var fan := Vector2(-409.6, 1496.6) + along * (float(k) - 1.5) * 1.1
		_cap(_circle(fan, 0.42, 6), g + 24.33, Color("#3c3f42"))
	_m21_fronts()


## Stone fronts on three streets: shops, four floors of tall windows between flat piers, and the green
## glass storey under the eaves.
func _m21_fronts() -> void:
	var g := _g
	for side: Array in [[0, 11, true], [1, 5, true], [2, 9, true], [6, 4, false], [3, 4, false], [5, 3, false]]:
		var width := _mh_front(M21, side[0], "office_late")
		var bays: int = side[1]
		var step := width / bays
		if side[2]:
			_kquad(0.0, width, g - 0.4, g + 4.6, 0.03, M21_WALL.darkened(0.12))
			kit_face(0.03)
			for k in bays:
				kit_shop_pane(step * (k + 0.5), g + 0.4, g + 3.9, step * 0.33, Color("#3d4346"), MH_GLASS, Color("#ffd89a"))
			kit_face(0.0)
			kit_ledge(0.0, width, g + 4.6, 0.3, MH_WHITE, 0.25)
			for k in bays + 1:
				_kbox(clampf(step * k - 0.28, 0.0, width - 0.56), clampf(step * k + 0.28, 0.56, width), 0.0, 0.16, g + 4.9, g + 18.2, MH_WHITE.darkened(0.04))
		kit_ledge(0.0, width, g + 18.2, 0.35, MH_WHITE, 0.4)
		_kquad(0.0, width, g + 18.6, g + M21_EAVE - 0.2, 0.05, M21_GREEN)
		for k in bays:
			var u := step * (k + 0.5)
			for floor in 4:
				kit_casement(u, g + 5.6 + 3.2 * floor, 2.1, minf(step * 0.28, 0.75), MH_WHITE, MH_GLASS, Bars.MULLION)
			_kquad(u - step * 0.36, u + step * 0.36, g + 18.9, g + M21_EAVE - 0.6, 0.08, MH_GLASS.lerp(M21_GREEN, 0.35))
