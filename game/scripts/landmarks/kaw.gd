extends "res://scripts/landmarks/shared.gd"
## Praga tram depot hall (Zajezdnia Tramwajowa R-2 Praga, Hala postojowa tramwajow,
## ul. Kaweczynska 16A, docs/landmarks/specs/kaw.md).
## Built 1922-25: 161 x 75 m U-fronted depot shed with four two-tier red-tile mansard corner
## pavilions, two 142 m two-storey flanking workshop wings, 28 rectangular tramway door portals,
## a 121 m central silver ridge skylight, and 32 transverse pitched roof skylight lanterns.
## Footprint from OSM way 136491717 (build/kaw/footprint.txt).

const KAW_ORIGIN := Vector2(2010.93, -2431.48)  # West corner
const KAW_U := Vector2(0.90161, -0.43255)       # WSW -> ENE (0..161.1 m)
const KAW_V := Vector2(0.43255, 0.90161)        # NNW -> SSE (0..74.6 m)

# Measured daylight colours from refs/kaw/photos/c02..c04 and 3D Tiles kaw_top/h000..h315:
const KAW_CREAM := Color("#ebe0b4")       # warm Praga cream-yellow render (c02, c04, h315)
const KAW_CREAM_TRIM := Color("#f4edd2")  # paler classical cornices, belt courses & lintels (c02, c04)
const KAW_PLINTH := Color("#6c4a3e")      # dark terracotta-brown base plinth (c03, c04)
const KAW_TILE := Color("#b54d38")        # red-orange clay tile mansard roofs on 4 pavilions (c02..c04, top)
const KAW_DOOR := Color("#54372b")        # dark timber-brown folding tramway doors (c02, c03, c04)
const KAW_DARK := Color("#171a1e")        # deep dark open depot interior backing (c02, c04)
const KAW_ROOF_HALL := Color("#595f65")   # weathered slate-charcoal felt main hall roof (kaw_top, h045)
const KAW_ROOF_WING := Color("#767e84")   # lighter mid zinc-grey sloped workshop wing roofs (kaw_top, h315)
const KAW_SKYLIGHT := Color("#bcc7d0")    # bright pale silver-blue central ridge skylight (kaw_top, h045)
const KAW_LANTERN := Color("#929da6")     # silver-grey glazed transverse roof lanterns (kaw_top)
const KAW_CURB := Color("#4c5258")        # dark steel skylight curb & ribs (kaw_top)
const KAW_PLAQUE := Color("#f4f1e8")      # crisp white track-number plaques above portals (c02, c04)

# OSM way 136491717 outer ring (flat x, z pairs, build/kaw/footprint.txt).
const KAW_ZONE := [
	2147.6, -2496.3, 2147.3, -2496.9, 2154.9, -2500.5, 2155.2, -2500.6,
	2155.4, -2500.7, 2155.8, -2500.6, 2156.2, -2500.4, 2156.4, -2500.1,
	2160.1, -2492.9, 2160.1, -2492.4, 2160.0, -2492.1, 2159.7, -2491.7,
	2159.3, -2491.4, 2160.8, -2488.3, 2163.9, -2481.9, 2167.0, -2475.6,
	2170.0, -2469.2, 2173.6, -2461.9, 2175.9, -2457.1, 2177.4, -2453.9,
	2179.1, -2450.4, 2180.6, -2447.3, 2182.1, -2444.1, 2183.1, -2442.1,
	2183.6, -2442.2, 2184.0, -2442.2, 2184.2, -2442.1, 2184.4, -2442.1,
	2184.5, -2441.9, 2184.6, -2441.9, 2184.7, -2441.8, 2188.2, -2434.4,
	2188.2, -2434.3, 2188.2, -2434.2, 2188.1, -2434.0, 2188.1, -2433.8,
	2188.0, -2433.7, 2188.0, -2433.6, 2180.1, -2429.9, 2179.9, -2430.4,
	2051.5, -2368.8, 2051.4, -2368.3, 2043.5, -2364.6, 2039.7, -2372.6,
	2047.9, -2376.5, 2074.2, -2389.2, 2073.0, -2391.8, 2071.6, -2394.7,
	2070.1, -2397.8, 2068.3, -2401.5, 2066.8, -2404.6, 2064.3, -2409.9,
	2061.2, -2416.2, 2058.0, -2423.0, 2056.7, -2425.7, 2023.1, -2409.2,
	2021.3, -2412.7, 2018.2, -2419.2, 2016.2, -2423.2, 2015.9, -2423.1,
	2015.6, -2423.0, 2015.3, -2423.1, 2015.0, -2423.3, 2011.6, -2430.2,
	2011.5, -2430.3, 2011.5, -2430.6, 2011.6, -2430.8, 2011.6, -2431.0,
	2011.8, -2431.1, 2019.5, -2434.8, 2019.7, -2434.4,
]

const KAW_HALL_EAVE := 8.6
const KAW_HALL_RIDGE := 11.0
const KAW_SHED_ROOF := 8.0
const KAW_SHED_PARAPET := 8.4
const KAW_WING_EAVE := 7.5
const KAW_WING_INNER := 8.5
const KAW_PAV_TOP := 8.8
const KAW_PAV_MID := 10.6
const KAW_PAV_PEAK := 12.35
const KAW_STAIR_TOP := 11.8


func _find_kaw() -> void:
	_add_site("kaw", [_pts(KAW_ZONE)])


func _build_kaw(site: Dictionary) -> void:
	_g = map.terrain_height(2100.0, -2433.0)
	var foot := minf(_ground_under(site["zone"][0]), _g) - 0.5
	_mode = M_STONE
	kit_flood(FLOOD_SOFT)
	_kaw_frame()

	_kaw_main_hall(foot)
	_kaw_sw_shed(foot)
	_kaw_pavilions(foot)
	_kaw_wings(foot)
	_kaw_roof_skylights()


func _kaw_frame() -> void:
	_o = KAW_ORIGIN
	_a = KAW_U
	_b = KAW_V
	_face = 0.0


## Main 121 x 55.8 m low-pitched gabled tram hall, SW 10-bay portal front, NE 14-bay portal front
## with shallow gabled parapet and central stepped arched crest (c01, c02, kaw_h045, kaw_h225).
func _kaw_main_hall(foot: float) -> void:
	_kaw_frame()
	var u0 := 38.8
	var u1 := 159.8
	var v0 := 9.7
	var v1 := 65.5
	var vm := (v0 + v1) * 0.5  # 37.6 m central ridge
	var ye := _g + KAW_HALL_EAVE
	var yr := _g + KAW_HALL_RIDGE

	# Side fascia bands between the flanking wing roofs (8.5 m) and hall eaves (8.6 m).
	_wall(_w(u0, v0), _w(u1, v0), _g + KAW_WING_INNER - 0.15, ye, -KAW_V, KAW_CREAM)
	_wall(_w(u1, v1), _w(u0, v1), _g + KAW_WING_INNER - 0.15, ye, KAW_V, KAW_CREAM)

	# SW recessed main hall wall (u = 38.8): lower wall facing open forecourt (v 25.3..65.5) +
	# short closure above SW shed (v 9.7..25.3, y 8.0..8.6) + shallow gable end triangle (8.6..11.0).
	_wall(_w(u0, 25.3), _w(u0, v1), foot, ye, -KAW_U, KAW_CREAM)
	_wall(_w(u0, v0), _w(u0, 25.3), _g + KAW_SHED_ROOF - 0.15, ye, -KAW_U, KAW_CREAM)
	_kaw_gable_wall(u0, v0, v1, vm, ye, yr, -KAW_U, KAW_CREAM)

	# SW recessed 10-bay tramway portal front (tracks 5-14, c02.jpg, kaw_h045).
	var sw_w := kit_front_out(_w(u0, 25.3), _w(u0, v1), -KAW_U)
	kit_night("industrial")  # Profile: industrial (spec "Night and hours")
	kit_depot_bays(0.2, sw_w - 0.2, _g, _g + 5.8, 10, KAW_CREAM, KAW_DOOR, KAW_DARK,
			ye, KAW_PLAQUE, [1, 2, 4, 5, 7, 8])

	# NE full-width main hall wall (u = 159.8, v 10.1..65.0) + shallow gabled parapet + central crest.
	_kaw_frame()
	_wall(_w(u1, v1), _w(u1, v0), foot, ye, KAW_U, KAW_CREAM)
	_kaw_gable_wall(u1, v0, v1, vm, ye, yr + 0.2, KAW_U, KAW_CREAM)
	# Crisp coping band along the NE shallow gable parapet rakes (kaw_h225, c01).
	var ne_w := kit_front_out(_w(u1, v1), _w(u1, v0), KAW_U)
	kit_night("industrial")
	kit_depot_bays(0.4, ne_w - 0.4, _g, _g + 5.8, 14, KAW_CREAM, KAW_DOOR, KAW_DARK,
			ye, KAW_PLAQUE, [2, 3, 6, 7, 10, 11])
	# Central stepped classical crest with dark arched lunette panel at NE ridge (c01, kaw_h225).
	_kaw_frame()
	var ne_p0 := _w(u1, v0)
	var ne_pm := _w(u1, vm)
	var ne_p1 := _w(u1, v1)
	_beam(Vector3(ne_p0.x, ye + 0.08, ne_p0.y), Vector3(ne_pm.x, yr + 0.28, ne_pm.y), 0.34, KAW_CREAM_TRIM)
	_beam(Vector3(ne_p1.x, ye + 0.08, ne_p1.y), Vector3(ne_pm.x, yr + 0.28, ne_pm.y), 0.34, KAW_CREAM_TRIM)
	_lbox(u1 - 0.25, vm, 0.32, 4.5, yr - 0.3, yr + 1.95, KAW_CREAM, M_STONE, KAW_CREAM_TRIM)
	_lbox(u1 - 0.25, vm, 0.38, 4.75, yr + 1.95, yr + 2.22, KAW_CREAM_TRIM, M_STONE, KAW_CREAM_TRIM)
	for dv: float in [-4.35, 4.35]:
		_lbox(u1 - 0.25, vm + dv, 0.26, 0.26, yr + 2.22, yr + 2.85, KAW_CREAM_TRIM)
	_arch_panel(_w(u1 + 0.07, vm), KAW_V, KAW_U, 2.35, yr + 0.05, yr + 0.35, KAW_DARK, 0.04, M_STONE)

	# Main hall pitched dark charcoal roof slopes (u 38.8..159.8, v 9.7..37.6 and 37.6..65.5).
	_kaw_frame()
	var p00 := _w(u0, v0)
	var p10 := _w(u1, v0)
	var p0m := _w(u0, vm)
	var p1m := _w(u1, vm)
	var p01 := _w(u0, v1)
	var p11 := _w(u1, v1)
	_kaw_slope_quad(Vector3(p00.x, ye, p00.y), Vector3(p10.x, ye, p10.y),
			Vector3(p1m.x, yr, p1m.y), Vector3(p0m.x, yr, p0m.y), KAW_ROOF_HALL)
	_kaw_slope_quad(Vector3(p01.x, ye, p01.y), Vector3(p11.x, ye, p11.y),
			Vector3(p1m.x, yr, p1m.y), Vector3(p0m.x, yr, p0m.y), KAW_ROOF_HALL)

	_collide(_lrect(Rect2(u0, v0, u1 - u0, v1 - v0)))


## SW 4-bay projecting tram shed (u 1.2..38.8, v 9.7..25.3): 4 numbered portals on SW front,
## 8 tall multi-pane industrial windows along inner SE forecourt wall, flat dark roof (c02, c04).
func _kaw_sw_shed(foot: float) -> void:
	_kaw_frame()
	var u0 := 1.2
	var u1 := 38.8
	var v0 := 9.7
	var v1 := 25.3
	var y_roof := _g + KAW_SHED_ROOF
	var y_par := _g + KAW_SHED_PARAPET

	# Solid shed walls + flat roof deck (NW edge meets NW wing at v = 9.7; NE edge meets main hall at u = 38.8).
	_wall(_w(u0, v0), _w(u0, v1), foot, y_par, -KAW_U, KAW_CREAM)
	_wall(_w(u0, v1), _w(u1, v1), foot, y_par, KAW_V, KAW_CREAM)
	_cap(_lrect(Rect2(u0, v0, u1 - u0, v1 - v0)), y_roof, KAW_ROOF_HALL)
	# Slim roof parapet inner lip & coping along SW and SE edges.
	_lbox(u0 + 0.20, (v0 + v1) * 0.5, 0.20, (v1 - v0) * 0.5, y_roof, y_par, KAW_CREAM, M_STONE, KAW_CREAM_TRIM)
	_lbox((u0 + 0.4 + u1) * 0.5, v1 - 0.20, (u1 - u0 - 0.4) * 0.5, 0.20, y_roof, y_par, KAW_CREAM, M_STONE, KAW_CREAM_TRIM)

	# SW 4-bay tramway portal front (tracks 1-4, c02.jpg, c04.jpg).
	var sw_w := kit_front_out(_w(u0, v0), _w(u0, v1), -KAW_U)
	kit_night("industrial")  # Profile: industrial (spec "Night and hours")
	kit_depot_bays(0.2, sw_w - 0.2, _g, _g + 5.8, 4, KAW_CREAM, KAW_DOOR, KAW_DARK,
			y_par, KAW_PLAQUE, [0, 1, 3])

	# Inner SE forecourt wall: 8 tall industrial multi-pane factory windows between cream piers (c02.jpg).
	_kaw_frame()
	var se_w := kit_front_out(_w(u0, v1), _w(u1, v1), KAW_V)
	kit_night("industrial")
	kit_ledge(0.0, se_w, _g, 0.60, KAW_PLINTH, 0.06)
	kit_ledge(0.0, se_w, y_par - 0.35, 0.35, KAW_CREAM_TRIM, 0.18)
	kit_shade(0.0, se_w, y_par - 0.35, 0.28, KAW_CREAM)
	var cols := kit_rhythm(1.2, se_w - 1.2, [1, 1, 1, 1, 1, 1, 1, 1])
	kit_casements(cols, [_g + 1.25], 4.65, 1.22, PAL_ALUMINIUM, PAL_GLASS_DARK, Bars.GRID, true, KAW_CREAM_TRIM)

	_kaw_frame()
	_collide(_lrect(Rect2(u0, v0, u1 - u0, v1 - v0)))


## Four neoclassical corner pavilions with two-tier red-orange clay-tile mansard hip roofs,
## dormers, finials, white multi-pane upper windows and classical cornices (c02, c03, c04, kaw_top).
func _kaw_pavilions(foot: float) -> void:
	# Each entry: [u0, v0, u1, v1, kind]
	var specs: Array = [
		[0.0, 0.7, 9.2, 9.7, "west"],
		[0.4, 65.5, 9.5, 74.5, "south"],
		[151.3, 0.0, 161.0, 10.1, "north"],
		[151.8, 65.0, 161.1, 74.6, "east"],
	]
	for sp: Array in specs:
		_kaw_one_pavilion(float(sp[0]), float(sp[1]), float(sp[2]), float(sp[3]), String(sp[4]), foot)


func _kaw_one_pavilion(u0: float, v0: float, u1: float, v1: float, kind: String, foot: float) -> void:
	_kaw_frame()
	var cu := (u0 + u1) * 0.5
	var cv := (v0 + v1) * 0.5
	var hu := (u1 - u0) * 0.5
	var hv := (v1 - v0) * 0.5
	var y_top := _g + KAW_PAV_TOP
	var y_mid := _g + KAW_PAV_MID
	var y_peak := _g + KAW_PAV_PEAK
	var ring := _lrect(Rect2(u0, v0, u1 - u0, v1 - v0))
	_prism(ring, foot, y_top, KAW_CREAM, Color.TRANSPARENT)
	_collide(ring)

	# Plinth, bold horizontal belt course, and projecting classical dentil cornice round all 4 faces.
	kit_ledge_ring(ring, _g, 0.62, KAW_PLINTH, 0.08)
	kit_ledge_ring(ring, _g + 4.30, 0.26, KAW_CREAM_TRIM, 0.14)
	kit_cornice_ring(ring, y_top - 0.48, KAW_CREAM_TRIM, 0.48, 0.42)

	# Two-tier red-orange clay-tile mansard hip roof + curb + iron finial spike (c02, c03, c04).
	var ins1 := 1.15
	var base_r := _rect(cu, cv, hu + 0.18, hv + 0.18)
	var mid_r := _rect(cu, cv, hu - ins1, hv - ins1)
	var ridge_r := _rect(cu, cv, maxf(0.25, hu - ins1 - 2.3), maxf(0.25, hv - ins1 - 2.3))
	_frustum(base_r, y_top, mid_r, y_mid, KAW_TILE, Color.TRANSPARENT)
	_frustum(_rect(cu, cv, hu - ins1 + 0.08, hv - ins1 + 0.08), y_mid - 0.08,
			mid_r, y_mid + 0.08, PAL_ROOF_DARK, Color.TRANSPARENT)
	_frustum(mid_r, y_mid + 0.06, ridge_r, y_peak, KAW_TILE.darkened(0.06), KAW_TILE.darkened(0.12))
	_lbox(cu, cv, 0.09, 0.09, y_peak, y_peak + 0.72, PAL_IRON)

	# Two small pitched dormers on the steep lower mansard slopes facing the exposed outer fronts.
	var y_dorm := y_top + 0.25
	match kind:
		"west":
			kit_dormer(_w(u0 + 0.45, cv), -KAW_U, y_dorm, KAW_TILE.darkened(0.10), KAW_CREAM_TRIM, PAL_GLASS_DARK)
			kit_dormer(_w(cu, v0 + 0.45), -KAW_V, y_dorm, KAW_TILE.darkened(0.10), KAW_CREAM_TRIM, PAL_GLASS_DARK)
		"south":
			kit_dormer(_w(u0 + 0.45, cv), -KAW_U, y_dorm, KAW_TILE.darkened(0.10), KAW_CREAM_TRIM, PAL_GLASS_DARK)
			kit_dormer(_w(cu, v1 - 0.45), KAW_V, y_dorm, KAW_TILE.darkened(0.10), KAW_CREAM_TRIM, PAL_GLASS_DARK)
		"north":
			kit_dormer(_w(u1 - 0.45, cv), KAW_U, y_dorm, KAW_TILE.darkened(0.10), KAW_CREAM_TRIM, PAL_GLASS_DARK)
			kit_dormer(_w(cu, v0 + 0.45), -KAW_V, y_dorm, KAW_TILE.darkened(0.10), KAW_CREAM_TRIM, PAL_GLASS_DARK)
		"east":
			kit_dormer(_w(u1 - 0.45, cv), KAW_U, y_dorm, KAW_TILE.darkened(0.10), KAW_CREAM_TRIM, PAL_GLASS_DARK)
			kit_dormer(_w(cu, v1 - 0.45), KAW_V, y_dorm, KAW_TILE.darkened(0.10), KAW_CREAM_TRIM, PAL_GLASS_DARK)

	# Facade openings per pavilion, matched to c02.jpg, c03.jpg, c04.jpg, and kaw_h225/h315.
	var p00 := _w(u0, v0)
	var p10 := _w(u1, v0)
	var p11 := _w(u1, v1)
	var p01 := _w(u0, v1)
	var sw_w: float
	var side_w: float
	match kind:
		"west":
			# SW front (c04.jpg): 3 bays — ground left & right 6-pane windows + central brown door, upper 3 white windows.
			sw_w = kit_front_out(p00, p01, -KAW_U)
			kit_night("industrial")
			var cols3 := kit_rhythm(1.1, sw_w - 1.1, [1, 1, 1])
			kit_casement(cols3[0], _g + 1.05, 2.25, 0.72, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.GRID, true, KAW_CREAM_TRIM)
			kit_door(cols3[1], _g + 0.10, 3.20, 0.78, KAW_CREAM_TRIM, KAW_DOOR, false)
			kit_casement(cols3[2], _g + 1.05, 2.25, 0.72, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.GRID, true, KAW_CREAM_TRIM)
			kit_casements(cols3, [_g + 5.10], 2.20, 0.72, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.CROSS, true, KAW_CREAM_TRIM)
			# NW outer return (c04.jpg left): 2 bays per floor.
			side_w = kit_front_out(p10, p00, -KAW_V)
			kit_night("industrial")
			var cols2 := kit_rhythm(1.4, side_w - 1.4, [1, 1])
			kit_casements(cols2, [_g + 1.15, _g + 5.10], 2.15, 0.75, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.CROSS, true, KAW_CREAM_TRIM)
		"south":
			# SW front (c02.jpg right, c03.jpg): 2 wide tall brown double doors on ground, 3 upper white windows.
			sw_w = kit_front_out(p00, p01, -KAW_U)
			kit_night("industrial")
			var doors2 := kit_rhythm(1.2, sw_w - 1.2, [1, 1])
			kit_door(doors2[0], _g, 3.75, 1.45, KAW_CREAM_TRIM, KAW_DOOR, false)
			kit_door(doors2[1], _g, 3.75, 1.45, KAW_CREAM_TRIM, KAW_DOOR, false)
			var cols3 := kit_rhythm(1.1, sw_w - 1.1, [1, 1, 1])
			kit_casements(cols3, [_g + 5.10], 2.20, 0.72, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.CROSS, true, KAW_CREAM_TRIM)
			# SE outer return (kaw_h000, kaw_h315): 2 bays per floor.
			side_w = kit_front_out(p01, p11, KAW_V)
			kit_night("industrial")
			var cols2 := kit_rhythm(1.4, side_w - 1.4, [1, 1])
			kit_casements(cols2, [_g + 1.15, _g + 5.10], 2.15, 0.75, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.CROSS, true, KAW_CREAM_TRIM)
			# NW inner courtyard face (c02.jpg right): 2 upper windows + ground window & door.
			var in_w := kit_front_out(p10, p00, -KAW_V)
			kit_night("industrial")
			var in2 := kit_rhythm(1.4, in_w - 1.4, [1, 1])
			kit_casements(in2, [_g + 5.10], 2.15, 0.72, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.CROSS, true, KAW_CREAM_TRIM)
			kit_door(in2[0], _g, 2.8, 0.72, KAW_CREAM_TRIM, KAW_DOOR, false)
			kit_casement(in2[1], _g + 1.15, 2.15, 0.72, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.CROSS, true, KAW_CREAM_TRIM)
		"north":
			# NE front (kaw_h225, kaw_h270): 2 bays per floor (ground door + window, upper 2 white windows).
			sw_w = kit_front_out(p11, p10, KAW_U)
			kit_night("industrial")
			var ne2 := kit_rhythm(1.5, sw_w - 1.5, [1, 1])
			kit_casements(ne2, [_g + 5.10], 2.20, 0.78, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.CROSS, true, KAW_CREAM_TRIM)
			kit_door(ne2[0], _g, 3.0, 0.78, KAW_CREAM_TRIM, KAW_DOOR, false)
			kit_casement(ne2[1], _g + 1.15, 2.15, 0.78, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.CROSS, true, KAW_CREAM_TRIM)
			# NW outer return (kaw_h135, kaw_h180): 2 bays per floor.
			side_w = kit_front_out(p10, p00, -KAW_V)
			kit_night("industrial")
			var nw2 := kit_rhythm(1.5, side_w - 1.5, [1, 1])
			kit_casements(nw2, [_g + 1.15, _g + 5.10], 2.15, 0.75, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.CROSS, true, KAW_CREAM_TRIM)
		"east":
			# NE front (kaw_h225, kaw_h270): 2 bays per floor.
			sw_w = kit_front_out(p11, p10, KAW_U)
			kit_night("industrial")
			var ne2 := kit_rhythm(1.5, sw_w - 1.5, [1, 1])
			kit_casements(ne2, [_g + 5.10], 2.20, 0.78, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.CROSS, true, KAW_CREAM_TRIM)
			kit_casement(ne2[0], _g + 1.15, 2.15, 0.78, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.CROSS, true, KAW_CREAM_TRIM)
			kit_door(ne2[1], _g, 3.0, 0.78, KAW_CREAM_TRIM, KAW_DOOR, false)
			# SE outer return (kaw_h000, kaw_h315): 2 bays per floor.
			side_w = kit_front_out(p01, p11, KAW_V)
			kit_night("industrial")
			var se2 := kit_rhythm(1.5, side_w - 1.5, [1, 1])
			kit_casements(se2, [_g + 1.15, _g + 5.10], 2.15, 0.75, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.CROSS, true, KAW_CREAM_TRIM)


## Two 142 m flanking two-storey workshop wings (NW & SE) with sloped zinc-grey roofs, paired
## window bays, inner forecourt windows, and the raised SE stairhead tower (kaw_h000, h135, h315).
func _kaw_wings(foot: float) -> void:
	_kaw_frame()
	var y_out := _g + KAW_WING_EAVE
	var y_in := _g + KAW_WING_INNER

	# 1. NW Flanking Wing (u 9.2..151.3, v 0.7..9.7).
	_kaw_wing_bar(9.2, 151.3, 0.7, 9.7, foot, y_out, y_in, true)
	var nw_w := kit_front_out(_w(151.3, 0.7), _w(9.2, 0.7), -KAW_V)
	kit_night("industrial")
	kit_ledge(0.0, nw_w, _g, 0.58, KAW_PLINTH, 0.06)
	kit_ledge(0.0, nw_w, _g + 4.00, 0.22, KAW_CREAM_TRIM, 0.12)
	kit_ledge(0.0, nw_w, y_out - 0.30, 0.30, KAW_CREAM_TRIM, 0.22)
	kit_shade(0.0, nw_w, y_out - 0.30, 0.24, KAW_CREAM)
	var nw_cols := _spread(1.8, nw_w - 1.8, 30)
	kit_casements(nw_cols, [_g + 4.55], 1.95, 0.72, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.MULLION, true)
	for k in nw_cols.size():
		if k == 5 or k == 15 or k == 24:
			kit_door(nw_cols[k], _g, 2.95, 0.95, KAW_CREAM_TRIM, KAW_DOOR, false)
		else:
			kit_casement(nw_cols[k], _g + 1.05, 2.05, 0.72, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.MULLION, true)

	# 2. SE Flanking Wing SW segment (u 9.5..60.0, v 65.5..74.1).
	_kaw_frame()
	_kaw_wing_bar(9.5, 60.0, 65.5, 74.1, foot, y_out, y_in, false)
	# Outer SE face (u 9.5..60.0): 12 bays of white-framed casements + ground doors.
	var se1_w := kit_front_out(_w(9.5, 74.1), _w(60.0, 74.1), KAW_V)
	kit_night("industrial")
	kit_ledge(0.0, se1_w, _g, 0.58, KAW_PLINTH, 0.06)
	kit_ledge(0.0, se1_w, _g + 4.00, 0.22, KAW_CREAM_TRIM, 0.12)
	kit_ledge(0.0, se1_w, y_out - 0.30, 0.30, KAW_CREAM_TRIM, 0.22)
	kit_shade(0.0, se1_w, y_out - 0.30, 0.24, KAW_CREAM)
	var se1_cols := _spread(1.6, se1_w - 1.6, 12)
	kit_casements(se1_cols, [_g + 4.55], 1.95, 0.78, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.CROSS, true)
	for k in se1_cols.size():
		if k == 2 or k == 6 or k == 10:
			kit_door(se1_cols[k], _g, 2.95, 0.98, KAW_CREAM_TRIM, KAW_DOOR, false)
		else:
			kit_casement(se1_cols[k], _g + 1.05, 2.05, 0.78, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.CROSS, true)
	# Inner SW forecourt wall of SE wing (u 9.5..38.8, v = 65.5, seen in c02.jpg right & kaw_h135).
	_kaw_frame()
	var fc_w := kit_front_out(_w(38.8, 65.5), _w(9.5, 65.5), -KAW_V)
	kit_night("industrial")
	kit_ledge(0.0, fc_w, _g, 0.58, KAW_PLINTH, 0.06)
	kit_ledge(0.0, fc_w, _g + 4.00, 0.22, KAW_CREAM_TRIM, 0.12)
	kit_ledge(0.0, fc_w, y_in - 0.30, 0.30, KAW_CREAM_TRIM, 0.18)
	var fc_cols := kit_rhythm(1.5, fc_w - 1.5, [1, 1, 1, 1, 1, 1, 1])
	kit_casements(fc_cols, [_g + 4.65], 1.95, 0.76, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.CROSS, true)
	for k in fc_cols.size():
		if k == 1 or k == 5:
			kit_door(fc_cols[k], _g, 2.90, 0.85, KAW_CREAM_TRIM, KAW_DOOR, false)
		else:
			kit_casement(fc_cols[k], _g + 1.05, 2.05, 0.76, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.CROSS, true)

	# 3. SE Raised Stairhead / Tank Risalit (u 60.0..66.5, v 65.5..74.1, height 11.8 m, kaw_h000, h315).
	_kaw_frame()
	var y_st := _g + KAW_STAIR_TOP
	var st_ring := _lrect(Rect2(60.0, 65.5, 6.5, 8.6))
	_prism(st_ring, foot, y_st, KAW_CREAM, Color("#989ea2"))
	_parapet(st_ring, y_st, 0.40, KAW_CREAM_TRIM)
	_collide(st_ring)
	var st_w := kit_front_out(_w(60.0, 74.1), _w(66.5, 74.1), KAW_V)
	kit_night("industrial")
	kit_ledge(0.0, st_w, _g, 0.58, KAW_PLINTH, 0.06)
	kit_ledge(0.0, st_w, _g + 4.00, 0.22, KAW_CREAM_TRIM, 0.12)
	kit_ledge(0.0, st_w, y_st - 0.25, 0.25, KAW_CREAM_TRIM, 0.16)
	var st_cols := kit_rhythm(1.1, st_w - 1.1, [1, 1])
	kit_casements(st_cols, [_g + 4.85, _g + 7.95], 2.10, 0.72, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.CROSS, true)
	kit_door(st_cols[0], _g, 2.95, 0.78, KAW_CREAM_TRIM, KAW_DOOR, false)
	kit_casement(st_cols[1], _g + 1.05, 2.05, 0.72, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.CROSS, true)

	# 4. SE Flanking Wing NE segment (u 66.5..151.8, v 65.5..74.1).
	_kaw_frame()
	_kaw_wing_bar(66.5, 151.8, 65.5, 74.1, foot, y_out, y_in, false)
	var se2_w := kit_front_out(_w(66.5, 74.1), _w(151.8, 74.1), KAW_V)
	kit_night("industrial")
	kit_ledge(0.0, se2_w, _g, 0.58, KAW_PLINTH, 0.06)
	kit_ledge(0.0, se2_w, _g + 4.00, 0.22, KAW_CREAM_TRIM, 0.12)
	kit_ledge(0.0, se2_w, y_out - 0.30, 0.30, KAW_CREAM_TRIM, 0.22)
	kit_shade(0.0, se2_w, y_out - 0.30, 0.24, KAW_CREAM)
	var se2_cols := _spread(1.6, se2_w - 1.6, 20)
	kit_casements(se2_cols, [_g + 4.55], 1.95, 0.78, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.CROSS, true)
	for k in se2_cols.size():
		if k == 3 or k == 8 or k == 13 or k == 17:
			kit_door(se2_cols[k], _g, 2.95, 0.98, KAW_CREAM_TRIM, KAW_DOOR, false)
		else:
			kit_casement(se2_cols[k], _g + 1.05, 2.05, 0.78, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.CROSS, true)


## Builds one sloped-roof workshop wing bar (outer wall at y_out, inner wall at y_in, zinc roof).
func _kaw_wing_bar(u0: float, u1: float, v0: float, v1: float, foot: float,
		y_out: float, y_in: float, outer_is_v0: bool) -> void:
	var y_v0 := y_out if outer_is_v0 else y_in
	var y_v1 := y_in if outer_is_v0 else y_out
	_wall(_w(u1, v0), _w(u0, v0), foot, y_v0, -KAW_V, KAW_CREAM)
	_wall(_w(u0, v1), _w(u1, v1), foot, y_v1, KAW_V, KAW_CREAM)
	var p00 := _w(u0, v0)
	var p10 := _w(u1, v0)
	var p11 := _w(u1, v1)
	var p01 := _w(u0, v1)
	_kaw_slope_quad(Vector3(p00.x, y_v0, p00.y), Vector3(p10.x, y_v0, p10.y),
			Vector3(p11.x, y_v1, p11.y), Vector3(p01.x, y_v1, p01.y), KAW_ROOF_WING)
	_collide(_lrect(Rect2(u0, v0, u1 - u0, v1 - v0)))


## Iconic roof skylights read directly from kaw_top.png:
## - 1 continuous 120 m bright silver-blue central ridge skylight (kit_rooflight)
## - 2 rows of 13 transverse pitched skylight lanterns on main hall (6 + gap + 7, kit_shed_lantern)
## - 6 transverse pitched skylight lanterns on the SW 4-bay shed flat roof (kit_shed_lantern).
func _kaw_roof_skylights() -> void:
	_kaw_frame()
	var ye := _g + KAW_HALL_EAVE
	var yr := _g + KAW_HALL_RIDGE
	var vm := 37.6
	var slope_mag := (KAW_HALL_RIDGE - KAW_HALL_EAVE) / (vm - 9.7)  # 0.08602 m/m

	# 1. Continuous 120 m bright silver-blue central ridge monitor (kaw_top, c02, h045, h225).
	kit_rooflight(PackedVector2Array([_w(39.3, vm), _w(158.9, vm)]),
			yr - 0.22, 2.65, 2.20, 4.4, KAW_SKYLIGHT, PAL_ALUMINIUM)

	# 2. Two symmetrical longitudinal rows of 13 transverse skylights (6 SW + gap + 7 NE).
	var u_stations: Array[float] = [
		43.6, 52.3, 61.0, 69.7, 78.4, 87.1,
		102.4, 110.8, 119.2, 127.6, 136.0, 144.4, 152.8,
	]
	var v_nw := 17.8
	var y_nw := ye + (v_nw - 9.7) * slope_mag
	var v_se := 57.4
	var y_se := ye + (65.5 - v_se) * slope_mag
	for u_pos: float in u_stations:
		kit_shed_lantern(u_pos, v_nw, 1.90, 4.30, y_nw, 1.45, 0.0, slope_mag, KAW_LANTERN, KAW_CURB)
		kit_shed_lantern(u_pos, v_se, 1.90, 4.30, y_se, 1.45, 0.0, -slope_mag, KAW_LANTERN, KAW_CURB)

	# 3. Six transverse skylights along the SW 4-bay projecting shed flat roof (kaw_top, h045).
	var y_shed := _g + KAW_SHED_ROOF
	for k in 6:
		var su := 6.5 + float(k) * 5.4
		kit_shed_lantern(su, 17.5, 1.25, 4.20, y_shed, 1.15, 0.0, 0.0, KAW_LANTERN.lightened(0.08), KAW_CURB)


## Emits one upward-facing sloped roof quad with guaranteed outward (+y) winding.
func _kaw_slope_quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
	var n := (b - a).cross(d - a).normalized()
	if n.y < 0.0:
		_quad(d, c, b, a, -n, col)
	else:
		_quad(a, b, c, d, n, col)


## Emits one vertical triangular gable end wall at `u` spanning `v0..v1`, peak `yr` at `vm`.
func _kaw_gable_wall(u: float, v0: float, v1: float, vm: float, ye: float, yr: float,
		out: Vector2, col: Color) -> void:
	var p0 := _w(u, v0)
	var p1 := _w(u, v1)
	var pm := _w(u, vm)
	var a := Vector3(p0.x, ye, p0.y)
	var b := Vector3(p1.x, ye, p1.y)
	var c := Vector3(pm.x, yr, pm.y)
	var n := Vector3(out.x, 0.0, out.y)
	var top := yr - _g
	var uv0 := Vector2(0.0, ye - _g)
	var uv1 := Vector2(v1 - v0, ye - _g)
	var uvm := Vector2(vm - v0, top)
	if (b - a).cross(c - a).dot(n) >= 0.0:
		_tri(a, b, c, n, col, uv0, uv1, uvm, top)
	else:
		_tri(b, a, c, n, col, uv1, uv0, uvm, top)
