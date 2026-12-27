extends "res://scripts/landmarks/shared.gd"
## Dobra 55: University of Warsaw, Faculty of Modern Languages & Applied Linguistics
## (Wydział Neofilologii i Lingwistyki Stosowanej UW, docs/landmarks/specs/dobra55.md).
## Built in two stages (NE courtyard block 2012, SW Lipowa–Browarna wing 2022–24) across from BUW.
## Footprint from OSM relation 5627370 (outer ring + four open inner courtyard rings).

const DOBRA55_ORIGIN := Vector2(-148.0, -849.5)  # SW/NW Browarna–Gęsta corner
const DOBRA55_U := Vector2(0.89796, -0.44008)    # NE along NW Gęsta service lane
const DOBRA55_V := Vector2(0.44008, 0.89796)     # SE toward ul. Lipowa

# Measured daylight colours from refs/dobra55/photos/c01..c10 and Street View 2026:
const D55_COPPER := Color("#6f9c94")       # patinated blue-green standing-seam copper (c03, PhMthwq)
const D55_COPPER_DARK := Color("#466661")  # copper alcove lining & dark seam undertone (c01, c07)
const D55_GLASS := Color("#8fb3c4")        # Lipowa / Browarna pale blue-grey glass (c04, c05)
const D55_GLASS_DOBRA := Color("#7ea8be")  # Dobra mirror curtain wall glass (c01, c02)
const D55_GLASS_FROST := Color("#c6dce4")  # translucent frosted white-blue glass panels (c05)
const D55_LIME := Color("#a9c93a")         # Lipowa lime-green vertical glass panels (c01, c04, c06)
const D55_GREEN := Color("#5fae5a")        # Lipowa emerald-green vertical glass panels (c01, c06)
const D55_MINT := Color("#7ec495")         # Lipowa pale mint-green glass panels (c04, c06)
const D55_YEL_GLASS := Color("#d8d84c")    # Lipowa occasional yellow-green panels (c06)
const D55_YELLOW := Color("#e8c514")       # NW copper deep window reveals & SW top terrace wall (c03, c04, PhMthwq)
const D55_LOUVRE := Color("#b2b6b4")       # Lipowa / Browarna horizontal silver-grey louvre bands (c04, c05)
const D55_STONE := Color("#cfcfca")        # SW white granite stairs & plinth wall (c04, c05)
const D55_DARK_BASE := Color("#2f3a3c")    # dark ground-floor foyer & NW north-corner base (c03, c04)
const D55_COURT_WALL := Color("#cfd2ce")   # inner courtyard pale grey-white render (3D tiles h000, h225)
const D55_SEDUM := Color("#6a7b4f")        # green sedum roof (3D tiles top, h225)
const D55_TERRACE := Color("#c7a087")      # Stage 1 terracotta-pink paved roof terrace (3D tiles top, h225)
const D55_PLANT := Color("#666c6f")        # grey mechanical plant boxes & vent grilles (3D tiles top)
const D55_COPING := Color("#b8bcb9")       # thin roof parapet coping (c01, c04)

# OSM relation 5627370 outer ring (flat x, z pairs, build/dobra55/footprint.txt).
const DOBRA55_ZONE := [
	-47.3, -899.8, -45.8, -900.6, -45.9, -900.8, -41.6, -903.0, -41.5, -902.7,
	-38.1, -904.4, -38.2, -904.6, -28.8, -909.4, -27.3, -908.6, -6.8, -918.7,
	-3.0, -917.5, 26.6, -881.4, 26.4, -881.3, 26.0, -881.7, 22.4, -886.1,
	20.6, -884.5, 19.0, -883.2, 21.7, -879.9, 21.4, -879.8, -9.1, -866.1,
	-13.9, -864.0, -21.5, -860.6, -26.5, -858.3, -26.1, -857.7, -66.8, -836.3,
	-69.0, -835.1, -71.1, -834.0, -90.8, -823.6, -91.9, -823.0, -93.1, -822.4,
	-102.8, -817.3, -103.0, -817.6, -115.3, -811.3, -120.5, -808.6, -126.5, -805.6,
	-129.9, -812.7, -132.7, -818.3, -146.7, -846.9, -148.0, -849.5,
]

# Four open inner courtyard rings (OSM relation 5627370).
const DOBRA55_COURTS := [
	[-20.9, -898.3, -12.9, -879.0, -3.8, -883.6, -11.5, -902.2],
	[-26.9, -872.0, -38.4, -865.9, -47.6, -883.9, -35.1, -891.5, -32.9, -886.4],
	[-64.2, -853.5, -73.5, -871.9, -60.9, -878.2, -51.5, -859.8],
	[-90.0, -840.8, -99.3, -859.0, -87.4, -864.9, -78.2, -846.7],
]

const D55_PLINTH_H := 1.4
const D55_F1 := 4.6
const D55_F2 := 8.4
const D55_F3 := 12.2
const D55_ROOF := 16.0
const D55_BLADE_PEAK := 19.4


func _find_dobra55() -> void:
	_add_site("dobra55", [_pts(DOBRA55_ZONE)])


func _build_dobra55(site: Dictionary) -> void:
	# Anchor datum at mid-Lipowa so the roof stays level across the NE-to-SW Powiśle slope,
	# while the foundation skirt sinks 0.5 m below the lowest perimeter corner (no black apron in solo views).
	_g = map.terrain_height(-67.0, -836.0)
	var foot := minf(_ground_under(site["zone"][0]), _g) - 0.5
	_mode = M_STONE
	_d55_frame()

	var courts: Array[PackedVector2Array] = []
	for raw: Array in DOBRA55_COURTS:
		courts.append(kit_ccw(_pts(raw)))

	# Keep the Dobra wall p_n -> p_base -> p_tip strictly collinear so glazing sits cleanly off it.
	var p_n_uv := Vector2(160.13, 2.75)
	var p_tip_uv := Vector2(170.82, 48.19)
	var d_len := p_n_uv.distance_to(p_tip_uv)
	var p_base_uv := p_n_uv.lerp(p_tip_uv, (d_len - 6.2) / d_len)

	# Clean upper body polygon (excludes the thin projecting Dobra corner glass blade, built apart).
	var upper := kit_ccw(_lpoly([
		[0.0, 0.0],
		[157.25, 0.0],
		[p_n_uv.x, p_n_uv.y],
		[p_base_uv.x, p_base_uv.y],
		[164.79, 43.23],
		[165.45, 47.34],
		[113.07, 46.28],
		[0.0, 48.88],
	]))
	# Ground floor ring: recessed 3.5 m on Browarna and 4.5 m on the SW 24 m of Lipowa (c04, c05).
	var ground := kit_ccw(_lpoly([
		[3.5, 0.0],
		[157.25, 0.0],
		[p_n_uv.x, p_n_uv.y],
		[p_base_uv.x, p_base_uv.y],
		[164.79, 43.23],
		[165.45, 47.34],
		[113.07, 46.28],
		[24.0, 48.35],
		[24.0, 44.3],
		[3.5, 44.3],
	]))

	_d55_shell(upper, ground, courts, foot)
	_d55_sw_corner(foot)
	_d55_ne_blade(foot)
	_d55_lipowa()
	_d55_browarna()
	_d55_dobra()
	_d55_gesta(foot)
	_d55_courtyards(courts, foot)
	_d55_roof(upper, courts)


func _d55_frame() -> void:
	_o = DOBRA55_ORIGIN
	_a = DOBRA55_U
	_b = DOBRA55_V
	_face = 0.0


## Main 4-storey shell (upper + recessed ground ring), open courtyards, and perimeter collision.
func _d55_shell(upper: PackedVector2Array, ground: PackedVector2Array,
		courts: Array[PackedVector2Array], foot: float) -> void:
	var y_f1 := _g + D55_F1
	var y_roof := _g + D55_ROOF
	for i in ground.size():
		var a := ground[i]
		var b := ground[(i + 1) % ground.size()]
		var out := _out(ground, a, b)
		_wall(a, b, foot, y_f1, out, _d55_wall_tone(a, b, out))
	for i in upper.size():
		var a := upper[i]
		var b := upper[(i + 1) % upper.size()]
		var out := _out(upper, a, b)
		_wall(a, b, y_f1, y_roof, out, _d55_wall_tone(a, b, out))
	var soffit_sw := kit_ccw(_lpoly([
		[0.0, 0.0], [3.5, 0.0], [3.5, 44.3], [24.0, 44.3], [24.0, 48.35], [0.0, 48.88],
	]))
	_soffit(soffit_sw, y_f1, D55_DARK_BASE.darkened(0.18))
	_cap_holes(upper, courts, y_roof, D55_SEDUM)
	_collide(ground)


func _d55_wall_tone(a: Vector2, b: Vector2, out: Vector2) -> Color:
	var mid := _local((a + b) * 0.5)
	if out.dot(-DOBRA55_V) > 0.7:
		return D55_COPPER_DARK
	if mid.x > 162.0 and mid.y > 41.0 and mid.y < 47.6:
		return D55_COPPER_DARK
	return D55_DARK_BASE


## SW Browarna / Lipowa cantilevered corner: 1.4 m granite plinth, café terrace rail, wide white
## granite corner stairs, six round columns, and warm lit recessed ground foyer (c04, c05).
func _d55_sw_corner(foot: float) -> void:
	_d55_frame()
	var y_p := _g + D55_PLINTH_H
	var y_f1 := _g + D55_F1
	# Disjoint plinth & landing slabs (zero coplanar overlaps).
	var pl_brow := _lrect(Rect2(0.0, 0.0, 3.5, 33.0))
	_prism(pl_brow, foot, y_p, D55_STONE, D55_STONE.darkened(0.08))
	_collide(pl_brow)
	var pl_lip := _lrect(Rect2(16.0, 44.3, 8.0, 4.15))
	_prism(pl_lip, foot, y_p, D55_STONE, D55_STONE.darkened(0.08))
	_collide(pl_lip)
	# Corner foyer landing deck under the overhang (L-shaped, disjoint from pl_brow and pl_lip).
	var landing := kit_ccw(_lpoly([
		[1.8, 33.0], [3.5, 33.0], [3.5, 44.3], [16.0, 44.3], [16.0, 46.8], [1.8, 46.8],
	]))
	_prism(landing, foot, y_p, D55_STONE, D55_STONE.darkened(0.06))
	# Wide white granite corner stairs: 6 disjoint stepped treads turning the SW corner (c04, c05).
	var steps := 6
	for k in steps:
		var top := _g + D55_PLINTH_H * float(steps - k) / float(steps)
		var bot := _g + D55_PLINTH_H * float(steps - k - 1) / float(steps) - (0.4 if k == steps - 1 else 0.0)
		var b_in := 1.8 - 0.32 * float(k)
		var b_out := 1.8 - 0.32 * float(k + 1)
		var l_in := 46.8 + 0.32 * float(k)
		var l_out := 46.8 + 0.32 * float(k + 1)
		# Browarna riser strip (v 33.0..l_in, u b_out..b_in).
		_prism(_lrect(Rect2(b_out, 33.0, b_in - b_out, l_in - 33.0)), bot, top, D55_STONE.lightened(0.04), D55_STONE)
		# Lipowa + corner miter riser strip (u b_out..16.0, v l_in..l_out).
		_prism(_lrect(Rect2(b_out, l_in, 16.0 - b_out, l_out - l_in)), bot, top, D55_STONE.lightened(0.04), D55_STONE)
	# The landing and its stairs stop the car like the plinth beside them, down to the last low tread.
	_collide(kit_ccw(_lpoly([
		[0.2, 33.0], [3.5, 33.0], [3.5, 44.3], [16.0, 44.3], [16.0, 48.4], [0.2, 48.4],
	])))
	# Round columns supporting the cantilevered upper floors at the SW corner.
	var cols_uv: Array[Vector2] = [
		Vector2(0.7, 34.0), Vector2(0.7, 41.2), Vector2(0.7, 47.8),
		Vector2(8.2, 47.6), Vector2(15.6, 47.5), Vector2(23.0, 47.5),
	]
	for p: Vector2 in cols_uv:
		kit_column(p.x, p.y, y_p, y_f1, PAL_PALE_CONCRETE, 0.32, Order.TUSCAN)
		_collide(_rect(p.x, p.y, 0.36, 0.36))
	# Recessed ground-floor dark café & foyer glazing along Browarna (u = 3.5, v 0..44.3).
	var b0 := _w(3.5, 0.0)
	var b1 := _w(3.5, 44.3)
	var bw := kit_front_out(b0, b1, -DOBRA55_U)
	kit_night("office_late")  # Profile: office_late (spec "Night and hours")
	kit_lobby(0.5, bw - 0.5, D55_F1 - 0.15, Color("#e6c88a"), true)
	# Low glass balustrade along the Browarna café terrace (u = 0.15, v 0.4..32.8).
	_d55_frame()
	var r0 := _w(0.15, 0.4)
	var r1 := _w(0.15, 32.8)
	var rw := kit_front_out(r0, r1, -DOBRA55_U)
	_kquad(0.0, rw, y_p + 0.04, y_p + 1.0, 0.03, D55_GLASS_FROST)
	_kquad(0.0, rw, y_p + 0.94, y_p + 1.02, 0.055, PAL_ALUMINIUM)
	# Recessed Lipowa corner foyer wall (u 3.5..24.0 at v = 44.3).
	_d55_frame()
	var l0 := _w(3.5, 44.3)
	var l1 := _w(24.0, 44.3)
	var lw := kit_front_out(l0, l1, DOBRA55_V)
	kit_night("office_late")
	kit_lobby(0.5, lw - 0.5, D55_F1 - 0.15, Color("#e6c88a"), true)


## NE Dobra / Lipowa iconic slanted glass blade, round corner column, and deep 3-storey copper
## entrance alcove with bridge fascia and interior balconies (c01, c02, c07, c08, c10).
func _d55_ne_blade(foot: float) -> void:
	_d55_frame()
	var p_n := _w(160.13, 2.75)
	var p_tip := _w(170.82, 48.19)
	var d_dir := (p_tip - p_n).normalized()
	var d_len := p_n.distance_to(p_tip)  # 46.7 m along ul. Dobra
	var d_out := Vector2(-d_dir.y, d_dir.x)
	if d_out.dot(DOBRA55_U) < 0.0:
		d_out = -d_out
	var p_join := p_n + d_dir * 13.0
	var p_base := p_n + d_dir * (d_len - 6.2)
	var thick := 0.65
	var blade_ring := kit_ccw(PackedVector2Array([
		p_base, p_tip, p_tip - d_out * thick, p_base - d_out * thick,
	]))
	_collide(blade_ring)

	var y_roof := _g + D55_ROOF
	var y_peak := _g + D55_BLADE_PEAK
	var n_out := Vector3(d_out.x, 0.0, d_out.y)
	var n_along := Vector3(d_dir.x, 0.0, d_dir.y)

	# Lower solid glazed blade extension (foot .. y_roof) on the projecting 6.2 m corner blade.
	_prism(blade_ring, foot, y_roof, D55_GLASS_DOBRA, Color.TRANSPARENT, M_STONE)
	# Upper rising slanted glass crown (p_join at y_roof -> p_tip at y_peak).
	var keep_mode := _mode
	var q_join_f := p_join
	var q_join_b := p_join - d_out * thick
	var q_tip_f := p_tip
	var q_tip_b := p_tip - d_out * thick
	_mode = M_GLASS_ROOF + 0.75
	_tri(Vector3(q_join_f.x, y_roof, q_join_f.y), Vector3(q_tip_f.x, y_roof, q_tip_f.y),
			Vector3(q_tip_f.x, y_peak, q_tip_f.y), n_out, D55_GLASS_DOBRA,
			Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_tri(Vector3(q_join_b.x, y_roof, q_join_b.y), Vector3(q_tip_b.x, y_peak, q_tip_b.y),
			Vector3(q_tip_b.x, y_roof, q_tip_b.y), -n_out, D55_GLASS_DOBRA.darkened(0.18),
			Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_mode = M_STONE
	# Slanted aluminium top coping edge and upper SE end cap (y_roof..y_peak; lower cap is in _prism).
	var top_dir := (Vector3(q_tip_f.x, y_peak, q_tip_f.y) - Vector3(q_join_f.x, y_roof, q_join_f.y)).normalized()
	var top_n := n_out.cross(top_dir).normalized()
	if top_n.y < 0.0:
		top_n = -top_n
	_quad(Vector3(q_join_f.x, y_roof, q_join_f.y), Vector3(q_tip_f.x, y_peak, q_tip_f.y),
			Vector3(q_tip_b.x, y_peak, q_tip_b.y), Vector3(q_join_b.x, y_roof, q_join_b.y),
			top_n, PAL_ALUMINIUM)
	_quad(Vector3(q_tip_b.x, y_roof, q_tip_b.y), Vector3(q_tip_f.x, y_roof, q_tip_f.y),
			Vector3(q_tip_f.x, y_peak, q_tip_f.y), Vector3(q_tip_b.x, y_peak, q_tip_b.y),
			n_along, PAL_ALUMINIUM)
	# Crisp silver corner trim strip proud of the blade's SE nose (c07, c08).
	var nose_f := q_tip_f + d_dir * 0.03
	var nose_b := q_tip_b + d_dir * 0.03
	_quad(Vector3(nose_b.x, _g, nose_b.y), Vector3(nose_f.x, _g, nose_f.y),
			Vector3(nose_f.x, y_roof, nose_f.y), Vector3(nose_b.x, y_roof, nose_b.y),
			n_along, PAL_ALUMINIUM)
	# Slim vertical mullions on the slanted glass crown (16 bays matching the curtain wall below).
	for k in range(1, 16):
		var t := float(k) / 16.0
		var pt := p_join.lerp(p_tip, t) + d_out * 0.04
		var yt := lerpf(y_roof, y_peak, t)
		var pa := pt - d_dir * 0.04
		var pb := pt + d_dir * 0.04
		_quad(Vector3(pa.x, y_roof, pa.y), Vector3(pb.x, y_roof, pb.y),
				Vector3(pb.x, yt, pb.y), Vector3(pa.x, yt, pa.y), n_out, PAL_ALUMINIUM)
	_mode = keep_mode

	# Tall round concrete column just behind the projecting blade corner (c07, c08, c10).
	var col_w := p_tip - d_dir * 1.15 - d_out * 1.45
	var col_uv := _local(col_w)
	kit_column(col_uv.x, col_uv.y, foot, y_peak - 0.7, PAL_PALE_CONCRETE, 0.44, Order.TUSCAN)
	_collide(_rect(col_uv.x, col_uv.y, 0.48, 0.48))

	# Copper bridge lintel spanning across the top of the recessed entrance alcove (c01, c07, c10).
	var p_lip := _w(165.45, 47.34)
	var p_alc_back := _w(164.79, 43.23)
	var bridge_ring := kit_ccw(PackedVector2Array([
		p_tip - d_out * thick, p_lip, p_alc_back, p_base - d_out * thick,
	]))
	_prism(bridge_ring, _g + 12.8, _g + 15.6, D55_COPPER, D55_COPPER_DARK)
	_soffit(bridge_ring, _g + 12.8, D55_DARK_BASE)

	# Recessed entrance alcove back wall (warm lit entrance lobby + upper glass & 2 balconies, c10).
	var alc_a := p_base - d_out * thick
	var alc_b := p_alc_back
	var alc_w := kit_front_out(alc_a, alc_b, d_dir)
	kit_night("office_rows")
	kit_lobby(0.3, alc_w - 0.3, D55_F1 - 0.3, Color("#e6c88a"), true)
	kit_panes(_spread(0.4, alc_w - 0.4, 2), [_g + 5.1, _g + 8.9], 1.5, 2.7, D55_GLASS_DOBRA)
	kit_balcony_run(0.3, alc_w - 0.3, _g + 5.0, Rail.SCREEN, PAL_DARK_STEEL, PAL_DARK_STEEL, 1.0)
	kit_balcony_run(0.3, alc_w - 0.3, _g + 8.8, Rail.SCREEN, PAL_DARK_STEEL, PAL_DARK_STEEL, 1.0)
	# Copper standing-seam cheek on the Lipowa side of the alcove (c01, c07, c08).
	var chk_w := kit_front_out(p_alc_back, p_lip, d_out)
	kit_standing_seam(0.0, chk_w, _g, _g + D55_ROOF, D55_COPPER, 1.0, 0.08)


## SE ul. Lipowa hero facade (166 m): 4-storey double-skin glass curtain wall with horizontal
## grey louvre bands and random lime/emerald/mint/yellow vertical panels (c01, c04, c06, ZRK6aJ).
func _d55_lipowa() -> void:
	_d55_frame()
	var cuts_full := [_g + 0.3, _g + D55_F1, _g + D55_F2, _g + D55_F3, _g + D55_ROOF]
	var cuts_mid := [_g + D55_F1, _g + D55_F2, _g + D55_F3]
	var cuts_top := [_g + D55_F3, _g + D55_ROOF]
	var accents := [D55_LIME, D55_GREEN, D55_MINT, D55_LIME, D55_YEL_GLASS]

	# u runs SW -> NE when outward normal is +DOBRA55_V.
	var p_sw := _w(0.0, 48.88)
	var p_mid := _w(113.07, 46.28)
	var p_ne := _w(165.45, 47.34)
	var p_cant := p_sw.lerp(p_mid, 24.0 / 113.07)

	# Segment 1: cantilevered SW corner (u 0..24 from Browarna).
	var w1 := kit_front_out(p_sw, p_cant, DOBRA55_V)
	kit_night("office_late")  # Profile: office_late (spec "Night and hours")
	kit_louvre_curtain(0.2, w1 - 0.1, cuts_mid, 2.0, D55_GLASS, PAL_ALUMINIUM, D55_LOUVRE, accents, 0.34, false)
	# Top floor: first 10 m shows warm yellow corner terrace behind glazing (c04), rest green/blue.
	kit_louvre_curtain(0.2, 9.95, cuts_top, 2.0, D55_GLASS, PAL_ALUMINIUM,
			D55_LOUVRE, [D55_YELLOW.lerp(D55_GLASS, 0.18), D55_YELLOW], 0.85, false)
	kit_louvre_curtain(10.05, w1 - 0.1, cuts_top, 2.0, D55_GLASS, PAL_ALUMINIUM, D55_LOUVRE, accents, 0.36, false)
	# Continuous louvre bands along floor 1, floor 3, and crown across Segment 1.
	_kbox(0.2, w1 - 0.1, 0.07, 0.48, _g + D55_F1 - 0.16, _g + D55_F1 + 0.30, D55_LOUVRE)
	_kbox(0.2, w1 - 0.1, 0.07, 0.48, _g + D55_F3 - 0.16, _g + D55_F3 + 0.30, D55_LOUVRE)
	_kbox(0.2, w1 - 0.1, 0.07, 0.40, _g + D55_ROOF - 0.20, _g + D55_ROOF + 0.16, D55_LOUVRE.lightened(0.06))

	# Segment 2: Stage 2 main Lipowa run (u 24..113).
	var w2 := kit_front_out(p_cant, p_mid, DOBRA55_V)
	kit_night("office_late")
	kit_louvre_curtain(0.1, w2 - 0.1, cuts_full, 2.0, D55_GLASS, PAL_ALUMINIUM, D55_LOUVRE, accents, 0.38, true)

	# Segment 3: Stage 1 Lipowa run (u 113..165.45 to Dobra alcove).
	var w3 := kit_front_out(p_mid, p_ne, DOBRA55_V)
	kit_night("office_late")
	kit_louvre_curtain(0.1, w3 - 0.2, cuts_full, 2.0, D55_GLASS, PAL_ALUMINIUM, D55_LOUVRE, accents, 0.40, true)


## SW ul. Browarna / Wiślana hero facade (49 m): 3 upper storeys of pale-blue/clear louvre-banded
## curtain wall (no green panels) with yellow top-right terrace glow over the plinth & foyer (c04, c05).
func _d55_browarna() -> void:
	_d55_frame()
	var p_nw := _w(0.0, 0.0)
	var p_sw := _w(0.0, 48.88)
	# u runs NW (0) -> SE Lipowa corner (48.88) with outward normal -DOBRA55_U.
	var w := kit_front_out(p_nw, p_sw, -DOBRA55_U)
	kit_night("office_late")  # Profile: office_late (spec "Night and hours")
	var cuts_mid := [_g + D55_F1, _g + D55_F2, _g + D55_F3]
	var cuts_top := [_g + D55_F3, _g + D55_ROOF]
	kit_louvre_curtain(0.2, w - 0.2, cuts_mid, 2.0, D55_GLASS, PAL_ALUMINIUM, D55_LOUVRE,
			[D55_GLASS_FROST], 0.22, false)
	# Top floor: NW 37 m clear/frosted, SE 11.6 m open corner glass terrace with yellow back wall (c05).
	kit_louvre_curtain(0.2, w - 11.85, cuts_top, 2.0, D55_GLASS, PAL_ALUMINIUM, D55_LOUVRE,
			[D55_GLASS_FROST], 0.20, false)
	kit_louvre_curtain(w - 11.75, w - 0.2, cuts_top, 2.0, D55_GLASS,
			PAL_ALUMINIUM, D55_LOUVRE, [D55_YELLOW.lerp(D55_GLASS, 0.20), D55_YELLOW], 0.85, false)
	_kbox(0.2, w - 0.2, 0.07, 0.48, _g + D55_F1 - 0.16, _g + D55_F1 + 0.30, D55_LOUVRE)
	_kbox(0.2, w - 0.2, 0.07, 0.48, _g + D55_F3 - 0.16, _g + D55_F3 + 0.30, D55_LOUVRE)
	_kbox(0.2, w - 0.2, 0.07, 0.40, _g + D55_ROOF - 0.20, _g + D55_ROOF + 0.16, D55_LOUVRE.lightened(0.06))


## NE ul. Dobra hero facade (47 m): SE 34 m sleek reflective curtain wall running to the blade tip;
## NW 13 m patinated copper standing-seam return with vertical stair slot & narrow windows (c01..c03).
func _d55_dobra() -> void:
	_d55_frame()
	var p_n := _w(160.13, 2.75)
	var p_tip := _w(170.82, 48.19)
	var d_dir := (p_tip - p_n).normalized()
	var d_out := Vector2(-d_dir.y, d_dir.x)
	if d_out.dot(DOBRA55_U) < 0.0:
		d_out = -d_out
	# With outward normal +d_out (NE), u runs SE (0 = blade tip) -> NW (w = north copper corner).
	var w := kit_front_out(p_tip, p_n, d_out)
	kit_night("office_late")  # Profile: office_late (spec "Night and hours")
	var cu_start := w - 13.0

	# SE 33.5 m: sleek full-height blue-grey mirror curtain wall (c01, c02, c07).
	# Ground foyer bays near the corner glow warmly; upper curtain panes reflect sky blue by day.
	var cuts := [_g + 0.2, _g + 4.3, _g + 8.2, _g + 12.1, _g + D55_ROOF]
	var lit_cells: Array[Vector2i] = []
	for col in 9:
		lit_cells.append(Vector2i(col, 0))
	for col: int in [1, 2, 6, 7, 11, 12]:
		lit_cells.append(Vector2i(col, 1))
	for col: int in [3, 4, 13]:
		lit_cells.append(Vector2i(col, 2))
	kit_curtain_grid(0.2, cu_start, cuts, 16, D55_GLASS_DOBRA, PAL_ALUMINIUM,
			lit_cells, pack_pane(0, 0.22, 0.72), 0.08, 0.14, false, M_GLASS_ROOF + 0.75)

	# NW 13.0 m: patinated copper standing-seam section (c03, DY54Fa9_h201).
	kit_standing_seam(cu_start, w, _g, _g + D55_ROOF, D55_COPPER, 1.3, 0.09)
	# Stand the stair slot and doors proud of standing-seam (+0.055) so nothing z-fights.
	kit_face(0.06)
	kit_stair_strip(cu_start + 2.4, _g + 0.2, _g + D55_ROOF - 0.2, 0.9, PAL_ALUMINIUM, D55_GLASS_DOBRA, 3.8, true)
	for u_col: float in [cu_start + 5.8, cu_start + 8.6]:
		kit_door(u_col, _g, 2.9, 0.72, D55_COPPER_DARK, PAL_DARK_DOOR)
	kit_face(0.0)
	# Two columns of narrow deep-reveal windows on floors 1..3 (c03, DY54Fa9_h201).
	for u_col: float in [cu_start + 5.8, cu_start + 8.6]:
		for fy: float in [_g + 5.3, _g + 9.1, _g + 12.8]:
			kit_deep_window(u_col, fy, 2.1, 0.42, D55_COPPER, PAL_GLASS_DARK, PAL_DARK_STEEL, 0.22)


## NW ul. Gęsta / service lane copper facade (157 m): patinated standing-seam copper in random
## vertical strips, scattered deep-reveal windows, 14 signature bright yellow-lined reveals,
## dark triangular-cut north base, flush metal vent grilles, and SW garage portal (c03, PhMthwq, DY54, 4-Jh).
func _d55_gesta(foot: float) -> void:
	_d55_frame()
	var p_nw := _w(0.0, 0.0)
	var p_n := _w(157.25, 0.0)
	# With outward normal -DOBRA55_V (NW), u runs NE (0 = north Dobra corner) -> SW (w = Browarna corner).
	var w := kit_front_out(p_n, p_nw, -DOBRA55_V)
	kit_night("office_late")  # Profile: office_late (spec "Night and hours")
	kit_standing_seam(0.0, w, foot, _g + D55_ROOF, D55_COPPER, 1.6, 0.10)

	# North-end dark slate-green base band with 45° triangular cut at the Dobra corner (c03, DY54Fa9).
	var tri_u := 4.6
	var base_u1 := 28.0
	var base_y := _g + 3.85
	_ktri(0.0, _g, tri_u, _g, tri_u, base_y, 0.085, D55_DARK_BASE)
	_kquad(tri_u, base_u1, _g, base_y, 0.085, D55_DARK_BASE)
	# Slanted vertical dark slot vents along the north-end dark base (DY54Fa9_h201, c03).
	for k in 9:
		var su := tri_u + 1.8 + float(k) * 2.45
		_kdiag(su, _g + 0.5, su + 0.55, _g + 3.1, 0.24, 0.115, KIT_SHADE)

	# Recessed dark underground garage portal near the SW end (4-Jhgheq_h115), proud of standing-seam.
	kit_face(0.06)
	kit_gateway(w - 17.5, _g, 3.6, 3.2, D55_COPPER_DARK, false)
	kit_face(0.0)

	# Scattered flush grey metal ventilation louvre grilles (PhMthwq_h138, 4-Jhgheq_h115).
	for g_spec: Array in [
		[w - 11.0, 8.9, 2.8, 1.4], [w - 11.0, 12.6, 2.8, 1.4],
		[w - 62.0, 5.2, 4.6, 1.9], [w - 62.0, 8.9, 4.6, 1.9],
		[w - 108.0, 5.2, 4.2, 1.9], [w - 108.0, 12.6, 4.2, 1.9],
	]:
		var gu := float(g_spec[0])
		var gy := _g + float(g_spec[1])
		var gw := float(g_spec[2]) * 0.5
		var gh := float(g_spec[3])
		_kquad(gu - gw, gu + gw, gy, gy + gh, 0.085, D55_PLANT.darkened(0.18))
		for s in 3:
			var sy := gy + gh * (float(s) + 0.5) / 3.0
			_kquad(gu - gw + 0.08, gu + gw - 0.08, sy - 0.04, sy + 0.04, 0.115, PAL_DARK_STEEL)

	# Signature bright yellow-lined deep window reveals (#e8c514):
	# u = 0 is the north Dobra corner; 10 single-storey + 4 tall two-storey boxes (c03, DY54, PhMthwq, 4-Jh).
	var yellow_specs: Array = [
		[6.8, 12.6, 2.3, 0.85],    # iconic top-floor yellow reveal right by the north corner (c03, DY54Fa9)
		[19.0, 5.2, 5.6, 0.72],    # tall 2-storey vertical yellow reveal (DY54Fa9, h180)
		[26.2, 8.9, 2.2, 0.68],
		[34.8, 12.6, 2.2, 0.72],
		[42.4, 8.9, 2.2, 0.68],
		[59.7, 1.2, 5.8, 0.72],    # tall 2-storey vertical yellow reveal (PhMthwq_h138)
		[67.0, 12.6, 2.2, 0.70],
		[80.2, 8.9, 2.2, 0.70],    # prominent upper yellow reveal (PhMthwq_h138)
		[87.7, 1.2, 5.6, 0.70],    # tall 2-storey vertical yellow reveal
		[104.8, 12.6, 2.2, 0.68],
		[113.4, 5.2, 5.6, 0.70],   # tall 2-storey vertical yellow reveal
		[122.0, 8.9, 2.2, 0.68],
		[131.6, 12.6, 2.2, 0.68],
		[150.4, 8.9, 2.2, 0.68],   # yellow reveal visible near SW Browarna corner (4-Jhgheq_h115)
	]
	for ys: Array in yellow_specs:
		kit_deep_window(float(ys[0]), _g + float(ys[1]), float(ys[2]), float(ys[3]),
				D55_COPPER, PAL_GLASS_DARK, PAL_DARK_STEEL, 0.26, D55_YELLOW)

	# Regular deep-reveal punched windows across all 4 floors in irregular clusters (DY54, PhMthwq, 4-Jh).
	var floors := [1.2, 5.2, 8.9, 12.6]
	for fy_idx in range(1, 4):
		kit_deep_window(1.8, _g + float(floors[fy_idx]), 2.3, 0.95,
				D55_COPPER, PAL_GLASS_DARK, PAL_DARK_STEEL, 0.26)
	var regular_clusters: Array = [
		[11.8, [1, 2, 3], 0.55], [14.8, [1, 3], 0.42], [22.4, [1, 2, 3], 0.55],
		[30.2, [1, 2, 3], 0.62], [38.6, [0, 1, 2, 3], 0.52], [54.7, [0, 1, 2, 3], 0.65],
		[63.4, [0, 2, 3], 0.55], [71.6, [0, 1, 2, 3], 0.62], [76.0, [0, 1, 2, 3], 0.45],
		[84.0, [0, 1, 3], 0.60], [100.0, [0, 1, 2, 3], 0.62], [109.0, [0, 1, 2, 3], 0.55],
		[117.8, [0, 1, 2, 3], 0.58], [126.8, [0, 1, 2, 3], 0.62], [135.7, [1, 2, 3], 0.55],
		[143.4, [1, 2, 3], 0.45], [153.8, [1, 2, 3], 0.55],
	]
	for cl: Array in regular_clusters:
		var cu := float(cl[0])
		var hw := float(cl[2])
		for fi: int in cl[1]:
			if fi == 0 and cu < base_u1 + 1.0:
				continue
			kit_deep_window(cu, _g + float(floors[fi]), 2.2, hw,
					D55_COPPER, PAL_GLASS_DARK, PAL_DARK_STEEL, 0.22)

	# Short 4 m north chamfer between Gęsta and Dobra ([-6.8,-918.7] -> [-3.0,-917.5]).
	_d55_frame()
	var c0 := _w(157.25, 0.0)
	var c1 := _w(160.13, 2.75)
	var cw := kit_front_out(c0, c1, (DOBRA55_U - DOBRA55_V).normalized())
	kit_standing_seam(0.0, cw, foot, _g + D55_ROOF, D55_COPPER, 1.3, 0.08)


## Four open inner courtyards: light grey-white render walls, 4 floors of dark horizontal ribbon
## glazing, and paved courtyard floors at ground datum (3D tiles top, h000, h045, h225).
func _d55_courtyards(courts: Array[PackedVector2Array], foot: float) -> void:
	var y_roof := _g + D55_ROOF
	for ring: PackedVector2Array in courts:
		var centre := _centre(ring)
		_cap(ring, _g + 0.05, D55_STONE.darkened(0.14))
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			if a.distance_to(b) < 1.5:
				continue
			var out := _out(ring, a, b)
			if out.dot(centre - (a + b) * 0.5) < 0.0:
				out = -out
			_wall(a, b, foot, y_roof, out, D55_COURT_WALL)
			var w := kit_front_out(a, b, out)
			kit_night("office_late")
			for fy: float in [1.1, 5.1, 8.9, 12.6]:
				kit_ribbon(0.6, w - 0.6, _g + fy, 1.9, 3.2, PAL_DARK_STEEL, PAL_GLASS_DARK)


## Roof dressing (3D tiles top, h225, h270): Stage 1 terracotta-pink paved terrace with 2 dark
## penthouse boxes, raised glazed skylights, copper north stairhead, grey plant housings & parapets.
func _d55_roof(upper: PackedVector2Array, courts: Array[PackedVector2Array]) -> void:
	_d55_frame()
	var y_roof := _g + D55_ROOF
	# Outer roof coping parapet: skip the glazed Dobra section (where the rising slanted glass blade
	# forms the parapet itself) so the parapet never overlaps the slanted blade at y = 16.0..16.45.
	var p_n := _w(160.13, 2.75)
	var p_tip := _w(170.82, 48.19)
	var p_join := p_n + (p_tip - p_n).normalized() * 13.0
	for i in upper.size():
		var a := upper[i]
		var b := upper[(i + 1) % upper.size()]
		var out := _out(upper, a, b)
		if a.distance_to(p_n) < 0.2 or b.distance_to(p_n) < 0.2:
			if a.distance_to(b) > 10.0:
				_wall(p_n, p_join, y_roof, y_roof + 0.45, out, D55_COPING)
				continue
		_wall(a, b, y_roof, y_roof + 0.45, out, D55_COPING)
	for ring: PackedVector2Array in courts:
		_parapet(ring, y_roof, 0.35, D55_LOUVRE)

	# Stage 1 terracotta-pink paved roof terrace on the SE (Lipowa) & NE (Dobra) wings (dobra55_top).
	var terrace := kit_ccw(_lpoly([
		[118.0, 33.8], [146.5, 33.5], [146.5, 13.0], [160.2, 13.0],
		[167.2, 41.8], [164.0, 42.6], [164.6, 46.8], [118.0, 45.8],
	]))
	_cap(terrace, y_roof + 0.06, D55_TERRACE)
	# Two dark-grey square mechanical / stair boxes sitting on the Stage 1 SE terrace (dobra55_top, h225).
	_lbox(141.5, 39.8, 2.7, 2.5, y_roof + 0.06, y_roof + 2.35, D55_PLANT, M_STONE, D55_PLANT.darkened(0.18))
	_lbox(159.0, 38.8, 2.6, 2.4, y_roof + 0.06, y_roof + 2.25, D55_PLANT, M_STONE, D55_PLANT.darkened(0.18))

	# Patinated-copper stair/plant penthouse near the north Dobra corner (c03, dobra55_h225).
	_lbox(154.5, 7.6, 3.4, 2.4, y_roof, y_roof + 2.3, D55_COPPER, M_STONE, D55_COPPER_DARK)

	# Raised glazed skylights (kit_rooflight):
	kit_rooflight(PackedVector2Array([_w(131.5, 13.0), _w(131.0, 32.5)]),
			y_roof + 0.1, 1.7, 1.35, 2.8, D55_GLASS_DOBRA, PAL_ALUMINIUM)
	kit_rooflight(PackedVector2Array([_w(15.0, 23.0), _w(41.0, 23.0)]),
			y_roof + 0.1, 3.0, 1.55, 3.2, D55_GLASS, PAL_ALUMINIUM)
	kit_rooflight(PackedVector2Array([_w(98.2, 15.0), _w(98.2, 31.0)]),
			y_roof + 0.1, 1.5, 1.1, 3.0, D55_GLASS, PAL_ALUMINIUM)
	kit_rooflight(PackedVector2Array([_w(69.2, 15.0), _w(69.2, 31.0)]),
			y_roof + 0.1, 1.5, 1.1, 3.0, D55_GLASS, PAL_ALUMINIUM)

	# Grey mechanical plant housings along the NW wing roof (dobra55_top, h135).
	_lbox(140.5, 6.2, 7.2, 2.0, y_roof, y_roof + 1.8, D55_PLANT, M_STONE, D55_COPING)
	_lbox(84.0, 6.2, 5.5, 1.9, y_roof, y_roof + 1.6, D55_PLANT, M_STONE, D55_COPING)
	_lbox(54.5, 6.2, 5.0, 1.9, y_roof, y_roof + 1.6, D55_PLANT, M_STONE, D55_COPING)
	_lbox(26.0, 7.5, 5.5, 2.1, y_roof, y_roof + 1.7, D55_PLANT, M_STONE, D55_COPING)
