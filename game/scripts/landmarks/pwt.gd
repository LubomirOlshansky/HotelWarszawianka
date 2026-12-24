extends "res://scripts/landmarks/shared.gd"
## Pracownia Przewrotu Kopernikańskiego (Wybrzeże Kościuszkowskie 18, Centrum Nauki Kopernik).
## Spec: docs/landmarks/specs/pwt.md (OSM way 1043093383, 3 levels, flat roof, ~1,945 m² footprint).
## New 2024–25 glass-and-steel research workshop in the riverfront park between CNK and the
## Świętokrzyski bridge ramp: cantilevered 2-storey silver double-skin steel exoskeleton over a
## recessed dark-glazed ground floor, projecting SW entrance canopy, and 6-panel roof solar rack.

const PWT_ORIGIN := Vector2(376.2, -745.4)  # westmost NW/SW corner of OSM way 1043093383
const PWT_U := Vector2(0.78354, -0.62135)   # NE along the NW garden edge (46.0 m span)
const PWT_V := Vector2(0.62135, 0.78354)    # SE toward the Świętokrzyski bridge ramp (45.6 m span)

# Exact 10-vertex OSM way 1043093383 outer polygon (build/pwt/footprint.txt).
const PWT_ZONE := [
	393.8, -723.6, 376.2, -745.4, 410.5, -772.6, 417.4, -764.1, 421.6, -758.9,
	423.1, -760.1, 440.6, -738.3, 424.3, -725.3, 409.6, -713.6, 398.5, -727.4,
]

# Measured daylight colours from Street View 2026-09 (D83oqIpBAFNdd1JA_vGpsA_h049, Dsd7XGLZwyA4jcDXjKrJIw_h323):
const PWT_CAGE := Color("#cdd2d6")         # pale silver-aluminium external steel exoskeleton grid
const PWT_SPANDREL := Color("#bcc4c9")     # cool pale silver-grey translucent backing / spandrel veil
const PWT_GLASS := Color("#4e6577")        # dark blue-slate interior curtain-wall vision glazing
const PWT_GROUND_GLASS := Color("#36454e") # recessed ground-floor dark green-grey glazing
const PWT_LOBBY := Color("#42443e")        # dark charcoal-green lobby glass by day (r > b -> warm amber glow at night)
const PWT_DARK := Color("#2c3237")         # recessed dark charcoal plinth, soffit & entrance canopy
const PWT_ROOF := Color("#a8adb0")         # pale cool grey flat membrane roof deck
const PWT_SOLAR := Color("#324961")        # photovoltaic blue-slate solar panels on roof rack

const PWT_F1 := 3.8       # ground floor height (recessed under cantilever)
const PWT_F2 := 7.9       # first upper floor cut
const PWT_ROOF_H := 12.0  # main flat roof deck (3 levels total)
const PWT_PARAPET := 12.32


func _find_pwt() -> void:
	_add_site("pwt", [_pts(PWT_ZONE)])


func _build_pwt(site: Dictionary) -> void:
	# Anchor datum at footprint centre so the flat roof stays strictly level on the park slope,
	# while the foundation skirt sinks only as far as needed below the lowest perimeter corner.
	_g = map.terrain_height(408.4, -743.1)
	var lo := _ground_under(site["zone"][0])
	var foot := minf(lo, _g) - (0.15 if absf(lo - _g) < 0.1 else 0.45)
	_mode = M_STONE
	_pwt_frame()

	var upper := kit_ccw(_lpoly([
		[0.0, 0.0], [43.9, 0.0], [43.9, 17.6], [46.0, 17.6],
		[46.0, 45.6], [6.3, 45.6], [6.3, 28.0], [0.0, 28.0],
	]))
	var ground := kit_ccw(_lpoly([
		[1.3, 1.0], [42.9, 1.0], [42.9, 18.6], [45.0, 18.6],
		[45.0, 44.3], [7.6, 44.3], [7.6, 26.7], [1.3, 26.7],
	]))

	_pwt_shell(upper, ground, foot)
	_pwt_sw_double_skin()
	_pwt_se_double_skin()
	_pwt_sw_entrance_ground(foot)
	_pwt_se_ground(foot)
	_pwt_plain_back_fronts(foot)
	_pwt_roof_solar_array(upper)


func _pwt_frame() -> void:
	_o = PWT_ORIGIN
	_a = PWT_U
	_b = PWT_V
	_face = 0.0


## Stepped 3-storey cantilevered massing: recessed ground ring, cantilevered upper ring,
## eight disjoint overhang soffit strips, flat roof deck cap, and perimeter collider.
func _pwt_shell(upper: PackedVector2Array, ground: PackedVector2Array, foot: float) -> void:
	var y_f1 := _g + PWT_F1
	var y_roof := _g + PWT_ROOF_H
	for i in ground.size():
		var a := ground[i]
		var b := ground[(i + 1) % ground.size()]
		_wall(a, b, foot, y_f1, _out(ground, a, b), PWT_DARK)
	for i in upper.size():
		var a := upper[i]
		var b := upper[(i + 1) % upper.size()]
		_wall(a, b, y_f1, y_roof, _out(upper, a, b), PWT_SPANDREL.darkened(0.08))
	# Pairwise-disjoint soffit strips covering upper \ ground at y = y_f1 (zero coplanar overlaps).
	var soffit_col := PWT_DARK.darkened(0.16)
	for r: Rect2 in [
		Rect2(0.0, 0.0, 43.9, 1.0),
		Rect2(42.9, 1.0, 1.0, 17.6),
		Rect2(43.9, 17.6, 2.1, 1.0),
		Rect2(45.0, 18.6, 1.0, 27.0),
		Rect2(6.3, 44.3, 38.7, 1.3),
		Rect2(6.3, 26.7, 1.3, 17.6),
		Rect2(1.3, 26.7, 5.0, 1.3),
		Rect2(0.0, 1.0, 1.3, 27.0),
	]:
		_soffit(_lrect(r), y_f1, soffit_col)
	_cap(upper, y_roof, PWT_ROOF)
	_collide(ground)


## SW hero upper 2 storeys (Wybrzeże Kościuszkowskie, D83oqIpBAFNdd1JA_vGpsA_h049):
## pale-silver steel double-skin exoskeleton over blue-grey glazing with alternating pale upper bays.
func _pwt_sw_double_skin() -> void:
	_pwt_frame()
	var cuts := [_g + PWT_F1, _g + PWT_F2, _g + PWT_ROOF_H]
	# Main 28.0 m SW front (u = 0, v = 0..28, outward -PWT_U).
	var w_main := kit_front_out(_w(0.0, 0.0), _w(0.0, 28.0), -PWT_U)
	kit_night("office_late")  # Profile: office_late (spec "Night and hours")
	kit_double_skin(0.15, w_main - 0.15, cuts, 1.30, PWT_GLASS, PWT_SPANDREL, PWT_CAGE, [1])
	# 6.3 m step-in cheek facing SE (v = 28.0, u = 0..6.3, outward +PWT_V).
	_pwt_frame()
	var w_cheek := kit_front_out(_w(0.0, 28.0), _w(6.3, 28.0), PWT_V)
	kit_night("office_late")
	kit_double_skin(0.15, w_cheek - 0.15, cuts, 1.30, PWT_GLASS, PWT_SPANDREL, PWT_CAGE, [1])
	# 17.6 m recessed SW entrance wing (u = 6.3, v = 28.0..45.6, outward -PWT_U).
	_pwt_frame()
	var w_south := kit_front_out(_w(6.3, 28.0), _w(6.3, 45.6), -PWT_U)
	kit_night("office_late")
	kit_double_skin(0.15, w_south - 0.15, cuts, 1.30, PWT_GLASS, PWT_SPANDREL, PWT_CAGE, [1])


## SE hero upper 2 storeys (Świętokrzyski bridge ramp, Dsd7XGLZwyA4jcDXjKrJIw_h323):
## 39.7 m continuous silver double-skin steel exoskeleton (~30 even bays) over dark blue-grey glass.
func _pwt_se_double_skin() -> void:
	_pwt_frame()
	var cuts := [_g + PWT_F1, _g + PWT_F2, _g + PWT_ROOF_H]
	var w_se := kit_front_out(_w(6.3, 45.6), _w(46.0, 45.6), PWT_V)
	kit_night("office_late")  # Profile: office_late (spec "Night and hours")
	kit_double_skin(0.15, w_se - 0.15, cuts, 1.32, PWT_GLASS, PWT_SPANDREL, PWT_CAGE)


## SW recessed ground floor (Wybrzeże Kościuszkowskie, D83oqIpBAFNdd1JA_vGpsA_h049):
## dark-framed full-height ground glazing, warm research lobby glow (dark charcoal glass by day),
## and projecting dark entrance canopy carrying crisp white lettering `PRACOWNIA PRZEWROTU`.
func _pwt_sw_entrance_ground(foot: float) -> void:
	_pwt_frame()
	var y_top := _g + PWT_F1 - 0.12
	# Main recessed SW ground wall (u = 1.3, v = 1.0..26.7 -> width 25.7 m, outward -PWT_U).
	var w_main := kit_front_out(_w(1.3, 1.0), _w(1.3, 26.7), -PWT_U)
	kit_night("office_late")  # Profile: office_late (spec "Night and hours")
	kit_curtain(0.2, w_main - 10.6, _g + 0.08, y_top, 2.1, PWT_F1 - 0.2, PWT_GROUND_GLASS, PWT_DARK, PAL_DARK_STEEL)
	kit_lobby(w_main - 10.5, w_main - 0.2, PWT_F1 - 0.55, PWT_LOBBY, true)
	# Slim dark vertical mullions proud of the warm lobby glazing (at 0.145, 2.5 cm off 0.12).
	for k in 6:
		var mu := lerpf(w_main - 10.5, w_main - 0.2, float(k) / 5.0)
		_kquad(mu - 0.04, mu + 0.04, _g + 0.08, _g + PWT_F1 - 0.52, 0.145, PAL_DARK_STEEL)
	# Projecting dark charcoal entrance canopy at the SE end of the main SW run (D83oq_h049),
	# projecting flush past the upper cantilever edge so the white sign reads cleanly from Wybrzeże.
	var can_u0 := w_main - 9.4
	var can_u1 := w_main + 1.0
	kit_face(0.16)
	kit_canopy((can_u0 + can_u1) * 0.5, _g + 2.95, (can_u1 - can_u0) * 0.5, 1.62, PWT_DARK, PWT_DARK)
	_kbox(can_u0, can_u1, 0.17, 1.78, _g + 3.13, _g + 3.55, PWT_DARK)
	kit_face(1.78)
	kit_letters("PRACOWNIA PRZEWROTU", (can_u0 + can_u1) * 0.5, _g + 3.09, 0.30, PAL_WHITE_STONE)
	kit_face(0.0)
	# Recessed ground glazing on the SW entrance step cheek (v = 26.7, u = 1.3..7.6) & south wing.
	_pwt_frame()
	var w_chk := kit_front_out(_w(1.3, 26.7), _w(7.6, 26.7), PWT_V)
	kit_night("office_late")
	kit_lobby(0.3, w_chk - 0.3, PWT_F1 - 0.40, PWT_LOBBY, true)
	for k in 4:
		var mu := lerpf(0.3, w_chk - 0.3, float(k) / 3.0)
		_kquad(mu - 0.04, mu + 0.04, _g + 0.08, _g + PWT_F1 - 0.38, 0.145, PAL_DARK_STEEL)
	_pwt_frame()
	var w_sw2 := kit_front_out(_w(7.6, 26.7), _w(7.6, 44.3), -PWT_U)
	kit_night("office_late")
	kit_lobby(0.3, 8.4, PWT_F1 - 0.45, PWT_LOBBY, true)
	for k in 5:
		var mu := lerpf(0.3, 8.4, float(k) / 4.0)
		_kquad(mu - 0.04, mu + 0.04, _g + 0.08, _g + PWT_F1 - 0.43, 0.145, PAL_DARK_STEEL)
	kit_curtain(8.5, w_sw2 - 0.2, _g + 0.08, y_top, 2.2, PWT_F1 - 0.2, PWT_GROUND_GLASS, PWT_DARK, PAL_DARK_STEEL)
	var _keep_foot := foot


## SE recessed ground floor (Świętokrzyski bridge ramp, Dsd7XGLZwyA4jcDXjKrJIw_h323):
## recessed dark glazed ground strip behind the park berm with subtle warm interior glow.
func _pwt_se_ground(foot: float) -> void:
	_pwt_frame()
	var w_se := kit_front_out(_w(7.6, 44.3), _w(45.0, 44.3), PWT_V)
	kit_night("office_late")  # Profile: office_late (spec "Night and hours")
	kit_curtain(0.3, 3.8, _g + 0.08, _g + PWT_F1 - 0.12, 1.75, PWT_F1 - 0.2,
			PWT_GROUND_GLASS, PWT_DARK, PAL_DARK_STEEL)
	kit_lobby(3.9, 14.0, PWT_F1 - 0.45, PWT_LOBBY, true)
	for k in 6:
		var mu := lerpf(3.9, 14.0, float(k) / 5.0)
		_kquad(mu - 0.04, mu + 0.04, _g + 0.08, _g + PWT_F1 - 0.43, 0.145, PAL_DARK_STEEL)
	kit_curtain(14.1, w_se - 0.3, _g + 0.08, _g + PWT_F1 - 0.12, 2.4, PWT_F1 - 0.2,
			PWT_GROUND_GLASS, PWT_DARK, PAL_DARK_STEEL)
	var _keep_foot := foot


## NE (riverfront park) and NW (CNK garden) non-hero sides (no current street-level photos):
## kept plain and coherent with the 3-storey silver/blue-grey massing, no invented hero features.
func _pwt_plain_back_fronts(foot: float) -> void:
	var y_f1 := _g + PWT_F1
	var y_f2 := _g + PWT_F2
	var y_roof := _g + PWT_ROOF_H
	var plain_upper := [
		[Vector2(0.0, 0.0), Vector2(43.9, 0.0), -PWT_V],
		[Vector2(43.9, 0.0), Vector2(43.9, 17.6), PWT_U],
		[Vector2(43.9, 17.6), Vector2(46.0, 17.6), -PWT_V],
		[Vector2(46.0, 17.6), Vector2(46.0, 45.6), PWT_U],
	]
	for seg: Array in plain_upper:
		_pwt_frame()
		var a := _w((seg[0] as Vector2).x, (seg[0] as Vector2).y)
		var b := _w((seg[1] as Vector2).x, (seg[1] as Vector2).y)
		var w := kit_front_out(a, b, seg[2] as Vector2)
		kit_night("office_late")  # Profile: office_late (spec "Night and hours")
		if w > 3.0:
			kit_curtain(0.2, w - 0.2, y_f1 + 0.15, y_roof - 0.15, 2.1, 4.0,
					PWT_GLASS.lightened(0.08), PWT_SPANDREL.lightened(0.06), PWT_CAGE.lightened(0.04))
		kit_ledge(0.0, w, y_f1 - 0.10, 0.24, PWT_CAGE, 0.20)
		kit_ledge(0.0, w, y_f2 - 0.10, 0.22, PWT_CAGE, 0.20)
		kit_ledge(0.0, w, y_roof - 0.14, 0.24, PWT_CAGE.lightened(0.05), 0.20)
	# Plain recessed dark ground glazing on NW and NE.
	var plain_ground := [
		[Vector2(1.3, 1.0), Vector2(42.9, 1.0), -PWT_V],
		[Vector2(42.9, 1.0), Vector2(42.9, 18.6), PWT_U],
		[Vector2(45.0, 18.6), Vector2(45.0, 44.3), PWT_U],
	]
	for seg: Array in plain_ground:
		_pwt_frame()
		var a := _w((seg[0] as Vector2).x, (seg[0] as Vector2).y)
		var b := _w((seg[1] as Vector2).x, (seg[1] as Vector2).y)
		var w := kit_front_out(a, b, seg[2] as Vector2)
		kit_night("office_late")
		var n := maxi(2, roundi(w / 4.2))
		kit_panes(_spread(1.4, w - 1.4, n), [_g + 0.35], 2.5, PWT_F1 - 0.75, PWT_GROUND_GLASS)
	var _keep_foot := foot


## Flat roof coping parapet, low dark equipment plinth beneath the solar rack, stairhead box,
## and the iconic 6-panel tilted rooftop photovoltaic array (Dsd7XGLZwyA4jcDXjKrJIw_h323).
func _pwt_roof_solar_array(upper: PackedVector2Array) -> void:
	_pwt_frame()
	var y_roof := _g + PWT_ROOF_H
	_parapet(upper, y_roof, PWT_PARAPET - PWT_ROOF_H, PWT_CAGE.darkened(0.04))
	# Low dark mechanical housing visible directly beneath the middle of the solar rack (Dsd7X_h323).
	_lbox(24.0, 38.0, 5.4, 2.7, y_roof, y_roof + 0.92, PWT_DARK, M_STONE, PWT_DARK.lightened(0.08))
	# Six parallel tilted blue-slate photovoltaic panels on a crisp open silver steel gantry frame.
	kit_solar_rack(15.2, 32.8, 34.0, 42.2, y_roof, 6, PWT_SOLAR, PWT_CAGE.lightened(0.06), 2.65, 0.38)
	# Compact pale-grey roof stair/service head and low HVAC unit set back toward the NW half.
	_lbox(18.5, 13.5, 2.4, 2.0, y_roof, y_roof + 1.10, PAL_ROOF_PALE.darkened(0.12), M_STONE, PWT_ROOF)
	_lbox(33.0, 12.0, 3.6, 1.8, y_roof, y_roof + 0.78, PAL_GREY_GRANITE, M_STONE, PWT_ROOF.darkened(0.08))
