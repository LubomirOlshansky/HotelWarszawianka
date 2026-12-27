extends "res://scripts/landmarks/shared.gd"
## Nowowiejska 37A: XIV Liceum Ogólnokształcące im. Stanisława Staszica and its 2021–23 boarding
## house (Internat), Ochota (docs/landmarks/specs/nowowiejska.md).
## Footprint from OSM way 961531969 (build/nowowiejska/footprint.txt) plus the south Internat block.

const N37_ORIGIN := Vector2(-1488.3, 1550.7)    # NW corner along ul. Nowowiejska
const N37_U := Vector2(0.998978, 0.045209)      # East-southeast along ul. Nowowiejska
const N37_V := Vector2(-0.045209, 0.998978)     # South-southwest along east/west wings

# Measured daylight colours from refs/nowowiejska/streetview/ (0GZK, QO01, C7Qg) and photos/c01.jpg:
const N37_WALL := Color("#d6d3c8")              # main XIV LO school pale warm-grey stucco (0GZK, QO01, C7Qg)
const N37_PLINTH := Color("#bfbcb2")            # slightly shaded ground-floor plinth tone (0GZK, QO01)
const N37_INTERNAT_WALL := Color("#babec0")     # 2021–23 Internat smooth cool light-grey render (c01.jpg)
const N37_BRICK := Color("#393d42")             # Internat dark charcoal-grey horizontal clinker brick (c01.jpg)
const N37_STEEL_RAIL := Color("#e2e4e6")        # bright brushed stainless-steel French balcony rails (c01.jpg)
const N37_LOBBY_DAY := Color("#4e4c49")         # dark anthracite entrance glazing by day, warm amber at night (r > b)
const N37_SOFFIT := Color("#c6c8c6")            # smooth pale-grey vehicle gateway soffit ceiling (c01.jpg)
const N37_CORNICE := Color("#e2dfd6")           # overhanging flat roof cornice & fascia trim (0GZK, c01)
const N37_ROOF := Color("#5b5f63")              # main school flat bituminous roof membrane
const N37_INTERNAT_ROOF := Color("#72767a")     # newer Internat flat grey membrane roof
const N37_PAVING := Color("#7d7f7e")            # gateway and courtyard paving pavers (c01.jpg)
const N37_PLANT := Color("#666b70")             # low rooftop HVAC/ventilation housings
const N37_STAIR_GLASS := Color("#3a4b56")       # multi-pane glazed stairwell glass (0GZK, QO01)

# OSM way 961531969 outer ring (flat x, z pairs, build/nowowiejska/footprint.txt).
const NOWOWIEJSKA_ZONE := [
	-1412.0, 1555.3, -1411.6, 1555.3, -1404.3, 1555.6, -1404.6, 1562.5, -1402.4, 1560.9,
	-1402.8, 1569.9, -1406.8, 1569.7, -1406.8, 1570.3, -1407.0, 1573.5, -1407.9, 1573.5,
	-1409.6, 1612.2, -1408.7, 1612.3, -1408.8, 1615.8, -1409.0, 1618.4, -1406.8, 1618.5,
	-1407.3, 1630.0, -1427.8, 1629.1, -1427.8, 1628.4, -1429.9, 1628.4, -1430.3, 1635.9,
	-1440.3, 1635.4, -1440.1, 1631.2, -1439.4, 1616.7, -1429.4, 1617.1, -1429.5, 1618.5,
	-1428.3, 1618.5, -1427.4, 1618.6, -1427.3, 1617.6, -1418.8, 1618.0, -1418.6, 1612.3,
	-1418.0, 1612.3, -1415.8, 1573.1, -1416.5, 1573.2, -1416.4, 1569.6, -1416.3, 1567.2,
	-1417.3, 1567.1, -1417.1, 1562.6, -1434.3, 1561.9, -1435.6, 1561.9, -1443.4, 1561.5,
	-1443.4, 1562.0, -1443.0, 1562.1, -1442.8, 1562.6, -1442.4, 1568.9, -1442.8, 1569.0,
	-1442.8, 1570.3, -1440.0, 1570.4, -1440.4, 1582.1, -1434.9, 1582.3, -1435.6, 1593.3,
	-1437.9, 1593.2, -1440.5, 1593.1, -1454.9, 1592.2, -1454.4, 1581.3, -1454.3, 1579.9,
	-1453.9, 1571.4, -1453.8, 1569.8, -1450.6, 1570.0, -1450.6, 1568.4, -1451.1, 1568.4,
	-1450.6, 1565.0, -1450.2, 1563.0, -1450.1, 1562.4, -1449.9, 1561.8, -1449.4, 1561.6,
	-1449.4, 1561.2, -1475.8, 1559.9, -1476.1, 1564.5, -1476.9, 1564.5, -1477.0, 1565.6,
	-1477.1, 1567.7, -1475.6, 1567.9, -1475.7, 1571.1, -1477.9, 1570.9, -1479.4, 1602.9,
	-1479.7, 1609.2, -1479.0, 1609.2, -1479.1, 1612.3, -1479.2, 1615.2, -1473.1, 1615.5,
	-1471.1, 1615.6, -1471.1, 1616.3, -1468.9, 1616.3, -1468.9, 1615.2, -1462.6, 1615.5,
	-1458.7, 1615.7, -1459.4, 1630.2, -1459.6, 1634.3, -1469.8, 1633.9, -1469.4, 1626.2,
	-1471.6, 1626.1, -1471.6, 1626.8, -1491.9, 1626.1, -1491.5, 1619.5, -1491.1, 1614.8,
	-1491.1, 1614.7, -1489.0, 1614.8, -1488.9, 1612.3, -1488.7, 1608.8, -1487.8, 1608.8,
	-1486.0, 1570.0, -1486.7, 1569.9, -1486.6, 1567.0, -1486.5, 1564.0, -1488.4, 1563.9,
	-1488.3, 1558.4, -1488.1, 1551.9, -1487.8, 1551.9, -1480.9, 1552.1, -1480.6, 1552.2,
	-1480.5, 1550.7, -1458.0, 1551.7, -1457.9, 1552.7, -1454.0, 1552.8, -1438.4, 1553.4,
	-1434.7, 1553.5, -1434.6, 1552.8, -1412.0, 1553.8,
]

# South 2021–23 Internat block bridging the gap between SW and SE school arms (replaces map box at -1449, 1618).
const NOWOWIEJSKA_INTERNAT := [
	-1459.4, 1630.2, -1458.7, 1615.7, -1458.2, 1606.0, -1448.4, 1606.5, -1445.4, 1606.6,
	-1438.9, 1606.9, -1439.4, 1616.7, -1440.1, 1631.2, -1449.5, 1630.7, -1456.3, 1630.4,
]

const N37_G_BAND := 3.35         # main school ground-to-1st-floor string course
const N37_F1_SILL := 4.55        # main school 1st floor window sill (square-ish modernist casements)
const N37_F2_SILL := 7.95        # main school 2nd floor window sill
const N37_ROOF_H := 11.05        # flat roof datum (3 storeys)
const N37_INT_PLINTH := 3.85     # Internat dark brick plinth top (c01.jpg)
const N37_INT_GATE_H := 3.45     # Internat vehicle gateway clear soffit height (c01.jpg)
const N37_INT_F1 := 4.50         # Internat 1st floor French balcony sill
const N37_INT_F2 := 7.90         # Internat 2nd floor French balcony sill


func _find_nowowiejska37() -> void:
	_add_site("nowowiejska", [_pts(NOWOWIEJSKA_ZONE), _pts(NOWOWIEJSKA_INTERNAT)])


func _build_nowowiejska(site: Dictionary) -> void:
	_g = map.terrain_height(-1447.0, 1593.0)
	var foot := minf(_ground_under(site["zone"][0]), _g) - 0.5
	_mode = M_STONE
	_n37_frame()

	# Clean orthogonal main school polygon in UV matching OSM way 961531969 (zero overlaps).
	var main_ring := kit_ccw(_lpoly([
		[0.3, 1.1], [7.6, 1.1], [7.6, -0.35], [30.3, -0.35], [30.3, 0.50],
		[53.7, 0.50], [53.7, -0.35], [76.4, -0.35], [76.4, 1.1], [84.1, 1.1],
		[84.1, 6.3], [86.3, 6.3], [86.3, 15.3], [82.3, 15.3], [82.3, 19.1], [81.4, 19.1],
		[81.4, 57.9], [82.3, 57.9], [82.3, 64.0], [84.5, 64.0], [84.5, 75.6],
		[61.8, 75.6], [61.8, 82.4], [51.85, 82.4], [51.85, 63.7],
		[72.4, 63.7], [72.4, 58.3], [73.2, 58.3], [73.2, 19.1], [72.7, 19.1],
		[72.7, 13.2], [71.7, 13.2], [71.7, 8.7], [46.0, 8.7],
		[46.0, 17.5], [49.2, 17.5], [49.2, 29.2], [54.7, 29.2], [54.7, 40.1],
		[35.2, 40.1], [35.2, 17.5], [38.6, 17.5], [38.6, 8.7],
		[12.9, 8.7], [12.9, 19.7], [11.3, 19.7], [11.3, 58.0], [12.0, 58.0], [12.0, 63.7],
		[32.45, 63.7], [32.45, 82.3], [22.25, 82.3], [22.25, 75.5], [0.0, 75.5],
		[0.0, 64.1], [2.2, 64.1], [2.2, 58.0], [3.1, 58.0], [3.1, 19.1],
		[2.4, 19.1], [2.4, 13.2], [0.3, 13.2],
	]))

	_n37_shell(main_ring, foot)
	_n37_internat(foot)
	_n37_north()
	_n37_east()
	_n37_west_south()
	_n37_courtyard()
	_n37_roof(main_ring)


func _n37_frame() -> void:
	_o = N37_ORIGIN
	_a = N37_U
	_b = N37_V
	_face = 0.0


## Main 3-storey XIV LO school shell, courtyard paving slabs, and solid perimeter colliders.
func _n37_shell(main_ring: PackedVector2Array, foot: float) -> void:
	var y_roof := _g + N37_ROOF_H
	_prism(main_ring, foot, y_roof, N37_WALL, N37_ROOF)
	_collide(main_ring)
	# Exact full-coverage courtyard paved floor slabs (disjoint, hugging every inner wall: zero sky gaps).
	_n37_frame()
	var court_w_top := _lrect(Rect2(12.9, 8.7, 25.7, 8.8))          # NW court north of stem jog (u 12.9..38.6, v 8.7..17.5)
	var court_w_mid := _lrect(Rect2(11.3, 17.5, 23.9, 46.2))        # West court main bay (u 11.3..35.2, v 17.5..63.7)
	var court_e_top := _lrect(Rect2(46.0, 8.7, 26.7, 8.8))          # NE court north of stem jog (u 46.0..72.7, v 8.7..17.5)
	var court_e_mid := _lrect(Rect2(49.2, 17.5, 24.0, 11.7))        # East court beside mid stem (u 49.2..73.2, v 17.5..29.2)
	var court_e_low := _lrect(Rect2(54.7, 29.2, 18.5, 34.5))        # East court beside south stem (u 54.7..73.2, v 29.2..63.7)
	var court_m := _lrect(Rect2(35.2, 40.1, 19.5, 13.8))            # Central court between stem & Internat (u 35.2..54.7, v 40.1..53.9)
	for slab: PackedVector2Array in [court_w_top, court_w_mid, court_e_top, court_e_mid, court_e_low, court_m]:
		_cap(slab, _g + 0.04, N37_PAVING)


## 2021–23 South Internat boarding house block (u = 32.51..51.79, v = 53.9..78.2, c01.jpg):
## dark charcoal-grey horizontal clinker-brick plinth, open 3D drive-through vehicle gateway tunnel,
## recessed entrance lobby with red INTERNAT plaque, and 24 projecting glass-and-steel French balconies.
func _n37_internat(foot: float) -> void:
	_n37_frame()
	var u0 := 32.51
	var u_gw0 := 42.35
	var u_gw1 := 50.45
	var u1 := 51.79
	var v0 := 53.9
	var v1 := 78.2
	var y_plinth := _g + N37_INT_PLINTH
	var y_gate := _g + N37_INT_GATE_H
	var y_roof := _g + N37_ROOF_H

	# Disjoint 3D gateway structure: West brick pier, East brick pier, dark-brick lintel beam + upper body.
	var pier_w := _lrect(Rect2(u0, v0, u_gw0 - u0, v1 - v0))
	var pier_e := _lrect(Rect2(u_gw1, v0, u1 - u_gw1, v1 - v0))
	var gate_beam := _lrect(Rect2(u_gw0, v0, u_gw1 - u_gw0, v1 - v0))
	var upper := _lrect(Rect2(u0, v0, u1 - u0, v1 - v0))

	# Emit brick piers without top caps (upper body sits cleanly on y_plinth; zero coplanar overlap).
	_prism(pier_w, foot, y_plinth, N37_BRICK, Color.TRANSPARENT)
	_prism(pier_e, foot, y_plinth, N37_BRICK, Color.TRANSPARENT)
	_collide(pier_w)
	_collide(pier_e)

	# Dark-brick gateway lintel walls (south and north faces only, y_gate..y_plinth) + pale grey soffit ceiling.
	_wall(_w(u_gw0, v1), _w(u_gw1, v1), y_gate, y_plinth, N37_V, N37_BRICK)
	_wall(_w(u_gw1, v0), _w(u_gw0, v0), y_gate, y_plinth, -N37_V, N37_BRICK)
	_soffit(gate_beam, y_gate, N37_SOFFIT)
	# Paved drive-through gateway floor.
	_cap(gate_beam, _g + 0.04, N37_PAVING)

	# Upper 2-storey smooth cool-grey rendered boarding house body (y_plinth..y_roof).
	_prism(upper, y_plinth, y_roof, N37_INTERNAT_WALL, N37_INTERNAT_ROOF)

	# --- SOUTH HERO FRONT facing ul. Referendarska (c01.jpg, v = 78.2) ---
	var sw := kit_front_out(_w(u0, v1), _w(u1, v1), N37_V)
	kit_night("flats_warm")  # Profile: flats_warm (spec "Night and hours")
	kit_flat(4.0, true)
	# Horizontal dark clinker brick coursing on brick plinth & lintel, avoiding door/window first layers.
	kit_joints(0.1, 1.0, _g + 0.15, y_plinth - 0.10, 4.0, 0.40, N37_BRICK.lightened(0.45))
	kit_joints(9.9, sw - 0.1, y_gate + 0.06, y_plinth - 0.06, 6.0, 0.16, N37_BRICK.lightened(0.45))
	kit_joints(sw - 1.3, sw - 0.08, _g + 0.15, y_plinth - 0.10, 4.0, 0.40, N37_BRICK.lightened(0.45))
	# Slim charcoal coping drip separating dark brick plinth from light grey upper render (c01.jpg).
	kit_ledge(0.0, sw, y_plinth - 0.04, 0.09, N37_BRICK.darkened(0.18), 0.08)
	# Left ground window (dark anthracite frame) & deeply recessed glazed INTERNAT double entrance door.
	kit_casement(2.0, _g + 0.45, 2.50, 0.80, PAL_DARK_STEEL, PAL_GLASS_DARK, Bars.MULLION, false)
	# Recessed dark entrance surround + dark glazed vestibule (warm amber at night) + red INTERNAT plaque (c01.jpg).
	_kbox(4.65, 7.65, 0.01, 0.10, _g, _g + 2.95, PAL_DARK_DOOR)
	kit_lobby(4.95, 7.35, 2.75, N37_LOBBY_DAY, true)
	_kquad(4.95, 7.35, _g + 2.25, _g + 2.33, 0.145, PAL_DARK_STEEL)
	_kquad(6.11, 6.19, _g + 0.10, _g + 2.75, 0.170, PAL_DARK_STEEL)
	_n37_plaque(6.15, _g + 3.12, 0.96, 0.56)
	# 5 bays x 2 upper storeys of projecting glass-and-steel French balconies (c01.jpg).
	var s_cols := kit_rhythm(0.3, sw - 0.3, [1.0, 1.0, 1.0, 1.0, 1.0])
	for u_b: float in s_cols:
		kit_french_balcony_glass(u_b, _g + N37_INT_F1, 2.28, 0.94, PAL_WHITE_STONE,
				N37_STEEL_RAIL, PAL_GLASS_DARK, PAL_GLASS_PALE)
		kit_french_balcony_glass(u_b, _g + N37_INT_F2, 2.28, 0.94, PAL_WHITE_STONE,
				N37_STEEL_RAIL, PAL_GLASS_DARK, PAL_GLASS_PALE)
	# Overhanging flat roof cornice + shadow reveal below y_roof (c01.jpg).
	kit_shade(0.05, sw - 0.05, y_roof - 0.36, 0.22, N37_INTERNAT_WALL)
	kit_ledge(0.05, sw - 0.05, y_roof - 0.36, 0.28, N37_CORNICE, 0.44, PAL_DARK_STEEL)

	# --- NORTH COURTYARD FRONT of Internat (v = 53.9) ---
	_n37_frame()
	var nw := kit_front_out(_w(u1, v0), _w(u0, v0), -N37_V)
	kit_night("flats_warm")  # Profile: flats_warm
	kit_flat(4.0, true)
	kit_ledge(0.05, nw - 0.05, y_plinth - 0.04, 0.09, N37_BRICK.darkened(0.18), 0.08)
	# Rear courtyard entrance door & window on the brick pier (u_local = 9.44..nw).
	kit_door(nw - 6.0, _g, 2.65, 0.95, PAL_DARK_STEEL, PAL_DARK_DOOR)
	kit_casement(nw - 2.2, _g + 0.65, 2.15, 0.75, PAL_DARK_STEEL, PAL_GLASS_DARK, Bars.MULLION, false)
	var n_cols := kit_rhythm(0.3, nw - 0.3, [1.0, 1.0, 1.0, 1.0, 1.0])
	for u_b: float in n_cols:
		kit_french_balcony_glass(u_b, _g + N37_INT_F1, 2.28, 0.94, PAL_WHITE_STONE,
				N37_STEEL_RAIL, PAL_GLASS_DARK, PAL_GLASS_PALE)
		kit_french_balcony_glass(u_b, _g + N37_INT_F2, 2.28, 0.94, PAL_WHITE_STONE,
				N37_STEEL_RAIL, PAL_GLASS_DARK, PAL_GLASS_PALE)
	kit_ledge(0.05, nw - 0.05, y_roof - 0.36, 0.28, N37_CORNICE, 0.40, PAL_DARK_STEEL)

	# --- EXPOSED COURTYARD FLANKS of Internat (v = 53.9..63.6 on West & East) ---
	_n37_frame()
	var fw := kit_front_out(_w(u0, v0), _w(u0, 63.55), -N37_U)
	kit_night("flats_warm")  # Profile: flats_warm
	kit_flat(4.0, true)
	kit_ledge(0.05, fw - 0.05, y_plinth - 0.04, 0.09, N37_BRICK.darkened(0.18), 0.08)
	for u_b: float in kit_rhythm(0.5, fw - 0.5, [1.0, 1.0]):
		kit_french_balcony_glass(u_b, _g + N37_INT_F1, 2.28, 0.88, PAL_WHITE_STONE,
				N37_STEEL_RAIL, PAL_GLASS_DARK, PAL_GLASS_PALE)
		kit_french_balcony_glass(u_b, _g + N37_INT_F2, 2.28, 0.88, PAL_WHITE_STONE,
				N37_STEEL_RAIL, PAL_GLASS_DARK, PAL_GLASS_PALE)
	kit_ledge(0.05, fw - 0.05, y_roof - 0.36, 0.28, N37_CORNICE, 0.36, PAL_DARK_STEEL)

	_n37_frame()
	var fe := kit_front_out(_w(u1, 63.55), _w(u1, v0), N37_U)
	kit_night("flats_warm")  # Profile: flats_warm
	kit_flat(4.0, true)
	kit_ledge(0.05, fe - 0.05, y_plinth - 0.04, 0.09, N37_BRICK.darkened(0.18), 0.08)
	for u_b: float in kit_rhythm(0.5, fe - 0.5, [1.0, 1.0]):
		kit_french_balcony_glass(u_b, _g + N37_INT_F1, 2.28, 0.88, PAL_WHITE_STONE,
				N37_STEEL_RAIL, PAL_GLASS_DARK, PAL_GLASS_PALE)
		kit_french_balcony_glass(u_b, _g + N37_INT_F2, 2.28, 0.88, PAL_WHITE_STONE,
				N37_STEEL_RAIL, PAL_GLASS_DARK, PAL_GLASS_PALE)
	kit_ledge(0.05, fe - 0.05, y_roof - 0.36, 0.28, N37_CORNICE, 0.36, PAL_DARK_STEEL)

	# --- INSIDE VEHICLE GATEWAY TUNNEL: horizontal dark-brick coursing bands on both walls ---
	_n37_frame()
	var gw_w := kit_front_out(_w(u_gw0, v0), _w(u_gw0, v1), N37_U)
	kit_joints(0.2, gw_w - 0.2, _g + 0.15, y_gate - 0.12, 8.0, 0.45, N37_BRICK.lightened(0.45))
	_n37_frame()
	var gw_e := kit_front_out(_w(u_gw1, v1), _w(u_gw1, v0), -N37_U)
	kit_joints(0.2, gw_e - 0.2, _g + 0.15, y_gate - 0.12, 8.0, 0.45, N37_BRICK.lightened(0.45))


## North ul. Nowowiejska hero school front (84 m in 5 stepped segments, 0GZK_h175 & QO01_h173):
## dense white-framed 2-leaf casements on floors 1–2, twin symmetrical 4x6 glazed staircase bays,
## continuous ground-floor band with recessed entrances & red Polish school plaques, overhanging cornice.
func _n37_north() -> void:
	var y_band := _g + N37_G_BAND
	var y_f1 := _g + N37_F1_SILL
	var y_f2 := _g + N37_F2_SILL
	var y_roof := _g + N37_ROOF_H
	var stair_cuts := [_g + 0.6, _g + 2.2, _g + 3.8, _g + 5.4, _g + 7.0, _g + 8.6, _g + 10.1]

	# Segment 1: NW recessed corner (u = 0.3..7.6, v = 1.1; outward -N37_V -> u_local runs E -> W).
	_n37_frame()
	var w1 := kit_front_out(_w(7.6, 1.1), _w(0.3, 1.1), -N37_V)
	kit_night("office_late")  # Profile: office_late (school classrooms)
	_n37_school_trim(w1, y_band, y_roof)
	var c1 := kit_rhythm(0.8, w1 - 0.8, [1.0, 1.0])
	kit_casements(c1, [y_f1, y_f2], 1.50, 0.74, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.MULLION)
	kit_casements(c1, [_g + 1.65], 1.05, 0.68, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.MULLION, false)

	# Segment 2: West projecting wing (u = 7.6..30.3, v = -0.35; u_local runs E(30.3)=0 -> W(7.6)=22.7).
	# Twin west 4x6 glazed stair bay sits near the west outer end (u_local = 16.5..20.1, i.e. u = 10.2..13.8).
	_n37_frame()
	var w2 := kit_front_out(_w(30.3, -0.35), _w(7.6, -0.35), -N37_V)
	kit_night("office_late")
	_n37_school_trim(w2, y_band, y_roof, 16.4, 20.2)
	# 7 dense casement bays east of stair bay (u_local = 0.5..15.8) + 1 narrow bay west of it (21.4).
	var c2 := kit_rhythm(0.5, 15.8, [1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0])
	c2.append(21.4)
	kit_casements(c2, [y_f1, y_f2], 1.50, 0.72, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.MULLION)
	# Ground floor: small recessed windows + west school entrance doorway with red plaque (0GZK_h175).
	for i in c2.size():
		if i == 1:
			_kbox(c2[i] - 1.05, c2[i] + 1.05, 0.01, 0.08, _g, _g + 2.65, PAL_DARK_DOOR)
			kit_lobby(c2[i] - 0.85, c2[i] + 0.85, 2.45, N37_LOBBY_DAY, true)
			_n37_plaque(c2[i], _g + 2.82, 0.75, 0.42)
		else:
			kit_casement(c2[i], _g + 1.65, 1.05, 0.65, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.MULLION, false)
	# Full-height 4x6 multi-pane glazed staircase bay (cool night lighting, 0GZK_h175).
	kit_curtain_grid(16.5, 20.1, stair_cuts, 4, N37_STAIR_GLASS, PAL_DARK_STEEL,
			[], M_PAVILION + 0.5, 0.10, 0.12, true)

	# Segment 3: Central recessed bay (u = 30.3..53.7, v = 0.50; 23.4 m, 9 dense window bays).
	_n37_frame()
	var w3 := kit_front_out(_w(53.7, 0.50), _w(30.3, 0.50), -N37_V)
	kit_night("office_late")
	_n37_school_trim(w3, y_band, y_roof)
	var c3 := kit_rhythm(0.6, w3 - 0.6, [1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0])
	kit_casements(c3, [y_f1, y_f2], 1.50, 0.72, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.MULLION)
	# Main central-east school entrance doorway with red plaque visible in QO01_h173 (near u_local = 3.5).
	for i in c3.size():
		if i == 1:
			_kbox(c3[i] - 1.10, c3[i] + 1.10, 0.01, 0.08, _g, _g + 2.70, PAL_DARK_DOOR)
			kit_lobby(c3[i] - 0.90, c3[i] + 0.90, 2.50, N37_LOBBY_DAY, true)
			_n37_plaque(c3[i], _g + 2.85, 0.78, 0.44)
		else:
			kit_casement(c3[i], _g + 1.65, 1.05, 0.65, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.MULLION, false)

	# Segment 4: East projecting wing (u = 53.7..76.4, v = -0.35; u_local runs E(76.4)=0 -> W(53.7)=22.7).
	# Symmetrical east 4x6 glazed stair bay sits near east outer end (u_local = 2.6..6.2, i.e. u = 70.2..73.8).
	_n37_frame()
	var w4 := kit_front_out(_w(76.4, -0.35), _w(53.7, -0.35), -N37_V)
	kit_night("office_late")
	_n37_school_trim(w4, y_band, y_roof, 2.5, 6.3)
	var c4: Array[float] = [1.3]
	c4.append_array(kit_rhythm(6.9, w4 - 0.5, [1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0]))
	kit_casements(c4, [y_f1, y_f2], 1.50, 0.72, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.MULLION)
	kit_casements(c4, [_g + 1.65], 1.05, 0.65, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.MULLION, false)
	kit_curtain_grid(2.6, 6.2, stair_cuts, 4, N37_STAIR_GLASS, PAL_DARK_STEEL,
			[], M_PAVILION + 0.5, 0.10, 0.12, true)

	# Segment 5: NE recessed corner (u = 76.4..84.1, v = 1.1).
	_n37_frame()
	var w5 := kit_front_out(_w(84.1, 1.1), _w(76.4, 1.1), -N37_V)
	kit_night("office_late")
	_n37_school_trim(w5, y_band, y_roof)
	var c5 := kit_rhythm(0.8, w5 - 0.8, [1.0, 1.0])
	kit_casements(c5, [y_f1, y_f2], 1.50, 0.74, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.MULLION)
	kit_casements(c5, [_g + 1.65], 1.05, 0.68, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.MULLION, false)


## East wing hero facade facing the red sports pitch / ul. Sędziowska (74 m, C7Qg_h272.jpg):
## 15 tight casement bays along the 38.8 m classroom run, NE corner wing, and SE projecting pavilion.
func _n37_east() -> void:
	var y_band := _g + N37_G_BAND
	var y_f1 := _g + N37_F1_SILL
	var y_f2 := _g + N37_F2_SILL
	var y_roof := _g + N37_ROOF_H

	# NE corner projecting east face (v = 6.3..15.3 at u = 86.3; visible top-right in C7Qg_h272).
	_n37_frame()
	var w_ne := kit_front_out(_w(86.3, 15.3), _w(86.3, 6.3), N37_U)
	kit_night("office_late")  # Profile: office_late
	_n37_school_trim(w_ne, y_band, y_roof)
	var c_ne := kit_rhythm(1.2, w_ne - 1.2, [1.0, 1.0])
	kit_casements(c_ne, [y_f1, y_f2], 1.50, 0.74, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.MULLION)

	# Main 38.8 m East classroom wing (v = 19.1..57.9 at u = 81.4; hero run in C7Qg_h272).
	_n37_frame()
	var w_mid := kit_front_out(_w(81.4, 57.9), _w(81.4, 19.1), N37_U)
	kit_night("office_late")
	_n37_school_trim(w_mid, y_band, y_roof)
	var c_mid := kit_rhythm(0.7, w_mid - 0.7, [
		1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0,
		1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0,
	])
	kit_casements(c_mid, [y_f1, y_f2], 1.50, 0.68, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.MULLION)
	kit_casements(c_mid, [_g + 1.65], 1.05, 0.62, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.MULLION, false)

	# SE projecting corner pavilion (v = 64.0..75.6 at u = 84.5; left end of C7Qg_h272).
	_n37_frame()
	var w_se := kit_front_out(_w(84.5, 75.6), _w(84.5, 64.0), N37_U)
	kit_night("office_late")
	_n37_school_trim(w_se, y_band, y_roof)
	var c_se := kit_rhythm(1.2, w_se - 1.2, [1.0, -0.6, 1.2, -0.6, 1.0])
	kit_casements(c_se, [y_f1, y_f2], 1.60, 0.68, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.MULLION)
	kit_door(w_se * 0.5, _g, 2.75, 0.85, N37_PLINTH, PAL_DARK_DOOR)


## West wing (symmetric to East wing, upper storey visible over adjacent 7.6 m sports hall in Jom2_h053)
## and stepped SE/SW south school arms flanking the Internat.
func _n37_west_south() -> void:
	var y_band := _g + N37_G_BAND
	var y_f1 := _g + N37_F1_SILL
	var y_f2 := _g + N37_F2_SILL
	var y_roof := _g + N37_ROOF_H

	# NW outer west flank (v = 1.1..13.2 at u = 0.3).
	_n37_frame()
	var w_nw := kit_front_out(_w(0.3, 1.1), _w(0.3, 13.2), -N37_U)
	kit_night("office_late")  # Profile: office_late
	_n37_school_trim(w_nw, y_band, y_roof)
	var c_nw := kit_rhythm(1.2, w_nw - 1.2, [1.0, 1.0, 1.0])
	kit_casements(c_nw, [y_f1, y_f2], 1.50, 0.72, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.MULLION)

	# West main classroom wing (v = 19.1..58.0 at u = 3.1): symmetric to East wing.
	_n37_frame()
	var w_wm := kit_front_out(_w(3.1, 19.1), _w(3.1, 58.0), -N37_U)
	kit_night("office_late")
	_n37_school_trim(w_wm, y_band, y_roof)
	var c_wm := kit_rhythm(0.7, w_wm - 0.7, [
		1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0,
		1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0,
	])
	kit_casements(c_wm, [y_f1, y_f2], 1.50, 0.68, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.MULLION)
	kit_panes(c_wm, [_g + 1.65], 1.24, 1.05, PAL_GLASS_DARK)

	# SW corner outer west end (v = 64.1..75.5 at u = 0.0).
	_n37_frame()
	var w_sw := kit_front_out(_w(0.0, 64.1), _w(0.0, 75.5), -N37_U)
	kit_night("office_late")
	_n37_school_trim(w_sw, y_band, y_roof)
	var c_sw := kit_rhythm(1.2, w_sw - 1.2, [1.0, -0.6, 1.2, -0.6, 1.0])
	kit_casements(c_sw, [y_f1, y_f2], 1.60, 0.68, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.MULLION)

	# South faces of the SW and SE school arms (v = 75.5/75.6 outer runs & v = 82.3/82.4 flanking Internat).
	_n37_frame()
	var south_segs: Array = [
		[_w(0.0, 75.5), _w(22.25, 75.5), 7],
		[_w(22.25, 82.3), _w(32.45, 82.3), 3],
		[_w(51.85, 82.4), _w(61.8, 82.4), 3],
		[_w(61.8, 75.6), _w(84.5, 75.6), 7],
	]
	for seg: Array in south_segs:
		var sw := kit_front_out(seg[0], seg[1], N37_V)
		kit_night("office_late")
		_n37_school_trim(sw, y_band, y_roof)
		var widths: Array = []
		for _k in int(seg[2]):
			widths.append(1.0)
		var cols := kit_rhythm(0.9, sw - 0.9, widths)
		kit_casements(cols, [y_f1, y_f2], 1.50, 0.70, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.MULLION)
		kit_panes(cols, [_g + 1.65], 1.22, 1.05, PAL_GLASS_DARK)


## Inner courtyard faces & Central Courtyard Stem: bare kit_panes in school rhythm plus the tall
## glazed courtyard stair tower visible straight through the Internat vehicle gateway in c01.jpg.
func _n37_courtyard() -> void:
	var y_f1 := _g + N37_F1_SILL
	var y_f2 := _g + N37_F2_SILL
	var y_roof := _g + N37_ROOF_H

	# Central Courtyard Stem south end (u = 35.2..54.7 at v = 40.1), directly aligned with the gateway!
	_n37_frame()
	var w_stem_s := kit_front_out(_w(35.2, 40.1), _w(54.7, 40.1), N37_V)
	kit_night("office_late")  # Profile: office_late
	kit_ledge(0.0, w_stem_s, y_roof - 0.25, 0.28, N37_CORNICE, 0.30)
	# Cool glazed stair tower strip on the east-center of the Central Stem (visible through gateway in c01.jpg).
	kit_stair_strip(13.6, _g + 0.5, y_roof - 0.5, 1.35, PAL_DARK_STEEL, N37_STAIR_GLASS, 3.2, true)
	var c_st := kit_rhythm(1.2, 11.4, [1.0, 1.0, 1.0, 1.0])
	c_st.append(17.2)
	kit_panes(c_st, [_g + 1.5, y_f1, y_f2], 1.35, 1.75, PAL_GLASS_DARK)

	# Courtyard-facing long walls (East wing west face, West wing east face, North wing south faces,
	# Central Stem flanks, and SE/SW inner faces): clean matching kit_panes.
	_n37_frame()
	var court_runs: Array = [
		[_w(73.2, 19.1), _w(73.2, 58.3), -N37_U, 12],   # East wing inner court wall
		[_w(11.3, 58.0), _w(11.3, 19.7), N37_U, 12],    # West wing inner court wall
		[_w(12.9, 8.7), _w(38.6, 8.7), N37_V, 8],       # North wing west court wall
		[_w(46.0, 8.7), _w(71.7, 8.7), N37_V, 8],       # North wing east court wall
		[_w(35.2, 40.1), _w(35.2, 17.5), -N37_U, 6],    # Central stem west flank
		[_w(49.2, 17.5), _w(49.2, 29.2), N37_U, 3],     # Central stem east upper flank
		[_w(54.7, 29.2), _w(54.7, 40.1), N37_U, 3],     # Central stem east south flank
		[_w(32.45, 63.7), _w(12.0, 63.7), -N37_V, 6],   # SW arm north court wall
		[_w(72.4, 63.7), _w(51.85, 63.7), -N37_V, 6],   # SE arm north court wall
	]
	for run: Array in court_runs:
		var rw := kit_front_out(run[0], run[1], run[2])
		kit_night("office_late")
		var cols := _spread(1.0, rw - 1.0, int(run[3]))
		kit_panes(cols, [_g + 1.55, y_f1, y_f2], 1.25, 1.75, PAL_GLASS_DARK)


## Flat modernist rooflines: slim perimeter coping parapets, low HVAC/ventilation plant boxes,
## and a glazed ridge skylight over the central courtyard assembly/gym hall.
func _n37_roof(main_ring: PackedVector2Array) -> void:
	_n37_frame()
	var y_roof := _g + N37_ROOF_H
	_parapet(main_ring, y_roof, 0.32, N37_CORNICE)
	var int_ring := _lrect(Rect2(32.51, 53.9, 19.28, 24.3))
	_parapet(int_ring, y_roof, 0.32, N37_CORNICE)

	# Modest set-back rooftop HVAC / stairhead boxes (invisible from street level, read nicely from above).
	_lbox(12.2, 4.4, 2.4, 1.8, y_roof, y_roof + 1.35, N37_PLANT, M_STONE, N37_CORNICE)
	_lbox(72.0, 4.4, 2.4, 1.8, y_roof, y_roof + 1.35, N37_PLANT, M_STONE, N37_CORNICE)
	_lbox(42.0, 4.8, 3.6, 1.7, y_roof, y_roof + 1.15, N37_PLANT, M_STONE, N37_CORNICE)
	_lbox(42.2, 66.0, 3.2, 2.4, y_roof, y_roof + 1.25, N37_PLANT, M_STONE, N37_CORNICE)
	_lbox(77.3, 38.5, 1.8, 4.2, y_roof, y_roof + 1.05, N37_PLANT, M_STONE, N37_CORNICE)
	_lbox(7.2, 38.5, 1.8, 4.2, y_roof, y_roof + 1.05, N37_PLANT, M_STONE, N37_CORNICE)

	# Glazed skylight over the Central Stem assembly/gym hall.
	kit_rooflight(PackedVector2Array([_w(38.5, 34.6), _w(51.4, 34.6)]),
			y_roof + 0.08, 1.8, 0.95, 2.6, N37_STAIR_GLASS, PAL_ALUMINIUM)


## Shared ground-to-1st-floor string course band, shadow reveal, and overhanging flat roof cornice.
func _n37_school_trim(w: float, y_band: float, y_roof: float,
		gap_u0 := -1.0, gap_u1 := -1.0) -> void:
	if gap_u0 > 0.0 and gap_u1 > gap_u0:
		if gap_u0 > 0.2:
			kit_ledge(0.05, gap_u0, y_band, 0.20, N37_CORNICE, 0.14)
			kit_shade(0.05, gap_u0, y_band, 0.22, N37_WALL)
		if w - gap_u1 > 0.2:
			kit_ledge(gap_u1, w - 0.05, y_band, 0.20, N37_CORNICE, 0.14)
			kit_shade(gap_u1, w - 0.05, y_band, 0.22, N37_WALL)
	else:
		kit_ledge(0.05, w - 0.05, y_band, 0.20, N37_CORNICE, 0.14)
		kit_shade(0.05, w - 0.05, y_band, 0.22, N37_WALL)
	kit_shade(0.05, w - 0.05, y_roof - 0.36, 0.22, N37_WALL)
	kit_ledge(0.05, w - 0.05, y_roof - 0.36, 0.28, N37_CORNICE, 0.44, PAL_DARK_STEEL)


## Polish red rectangular institutional plaque (INTERNAT / XIV LO im. Staszica) with thin white rim.
func _n37_plaque(u: float, y: float, w: float, h: float) -> void:
	var hw := w * 0.5
	_kquad(u - hw - 0.03, u + hw + 0.03, y - 0.03, y + h + 0.03, _face + 0.055, PAL_WHITE_STONE)
	_kquad(u - hw, u + hw, y, y + h, _face + 0.08, PAL_SIGNAL_RED)
