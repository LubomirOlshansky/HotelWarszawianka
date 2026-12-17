extends "res://scripts/place.gd"
## Błękitny Wieżowiec 30 m plaza-to-metro zone (docs/landmarks/specs/blekitny.md):
##  - NW corner white concrete terrace, steps, sloped accessibility ramp, dark steel handrails,
##    and corner sidewalk bollards (iWll_TciCrl7pnF9Lqsu_Q_h176.jpg);
##  - west Plac Bankowy raised white concrete planter walls overflowing with green shrubs,
##    landscaped plaza shrub islands, and 6 U-shaped bike racks with parked bicycles
##    (21Q77j-r2iB5GKJxFSOCJw_h113.jpg);
##  - outdoor café terrace sets (tables, dark chairs, umbrellas, seated patrons);
##  - broad plaza walk to the M1 Ratusz-Arsenał metro entrances (granite-and-wood benches, warm
##    LIT_SIGN bollard lamps, low dark steel tram-side guard rails, and commuters), kept cleanly
##    clear of Props._metro_ratusz's metro entrances at ref 3 and ref 4.
## Poured into the Places sector mesh (`pour`): zero extra draw calls, zero new materials.

const Props := preload("res://scripts/props.gd")
const Models := preload("res://scripts/models.gd")

const BL_O := Vector2(-1505.9, -1140.0)  # NW podium corner
const BL_A := Vector2(0.454, 0.891)      # NNW -> SSE along Plac Bankowy (92.2 m)
const BL_B := Vector2(-0.891, 0.454)     # outward WSW toward tram tracks & M1 metro

const WHITE_STONE := Color("#ebe8df")
const CONCRETE := Color("#d0ccc2")
const METAL := Color("#2a2d32")
const WOOD := Color("#9a6e44")
const TABLE_TOP := Color("#e4ded2")
const UMBRELLA := Color("#f2eee4")
const UMBRELLA_RIM := Color("#ded8ca")
const SOIL := Color("#54493b")
const SHRUB_A := Color("#396b34")
const SHRUB_B := Color("#4b7f3c")
const SHRUB_C := Color("#5e8f46")
const LAMP_WARM := Color("#ffe096")
const BIKE_COLS := ["#c83630", "#2d60a4", "#3b7a48", "#d8a234", "#444850", "#d4d0c8"]
const SHIRTS := ["#2c4c7c", "#c63c34", "#e6e2d8", "#3c7246", "#d69436", "#383b44", "#745096"]
const TROUSERS := ["#252932", "#3a3e48", "#5c5042", "#2e3c52"]


func build() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	# 1. NW corner white concrete terrace, stairs, sloped ramp, handrails, and corner bollards.
	_nw_terrace_and_ramp(st)

	# 2. West Plac Bankowy white raised planter walls (21Q77j..._h113.jpg) + plaza shrub islands.
	for pl: Array in [
		[19.5, 27.0, 2.55, 0.55],
		[35.5, 42.8, 2.55, 0.55],
		[56.8, 67.8, 2.55, 0.55],
		[79.6, 89.8, 2.55, 0.55],
	]:
		_white_planter_wall(st, float(pl[0]), float(pl[1]), float(pl[2]), float(pl[3]), 0.66)
		count += 1
	# Landscaped plaza shrub islands (clearing scanned trees at (50.2, 5.7) and (39.3, 8.9)).
	_white_planter_wall(st, 42.5, 47.6, 7.4, 1.15, 0.42)
	_white_planter_wall(st, 53.8, 66.2, 7.5, 1.25, 0.42)
	count += 2

	# 3. Row of 6 black steel U-shaped bike racks with parked bicycles (u=28.2..33.6, v=3.2).
	for k in 6:
		var bu := 28.4 + float(k) * 0.96
		_bike_rack(st, _xf(bu, 3.15, 0.0), k < 5, k)
		count += 1

	# 4. Outdoor café seating: NW white terrace + west arcade café terrace.
	for tu: float in [2.6, 6.4, 10.2, 13.8]:
		_cafe_set(st, _xf_y(tu, 1.15, 0.72, 0.0), 2, int(tu))
		count += 1
	for uu: float in [4.5, 12.0]:
		_umbrella(st, _xf_y(uu, 1.15, 0.72, 0.0))
		count += 1
	for tu: float in [47.2, 50.8, 54.4]:
		_cafe_set(st, _xf(tu, 2.55, 0.0), 2, int(tu) + 3)
		count += 1
	for uu: float in [49.0, 52.6]:
		_umbrella(st, _xf(uu, 2.55, 0.0))
		count += 1

	# 5. Broad plaza & M1 Ratusz-Arsenał metro approach (clear of metro ref 4 at (18.0, 14.1) and ref 3 at (-16.6, -11.2)).
	for bspec: Array in [
		[6.5, 9.6, 0.0, true, 0],
		[11.0, 9.6, 0.0, false, 1],
		[25.5, 9.8, 0.0, true, 3],
		[33.8, 9.8, 0.0, false, 2],
		[62.5, 10.2, 0.0, true, 5],
		[83.5, 9.6, 0.0, false, 4],
	]:
		var bxf := _xf(float(bspec[0]), float(bspec[1]), float(bspec[2]))
		_plaza_bench(st, bxf)
		if bool(bspec[3]):
			_seated_person(st, _xf(float(bspec[0]) - 0.3, float(bspec[1]), 180.0), int(bspec[4]))
		count += 1

	# Grounded warm bollard lamps guiding pedestrians from Błękitny portals to metro ref 4 & ref 3.
	for lp: Array in [
		[-6.5, 4.5], [-10.5, -3.5], [14.0, 6.2], [21.5, 9.2],
		[38.5, 4.8], [52.0, 4.5], [69.0, 5.2], [79.0, 5.2],
		[70.0, 10.2], [78.0, 10.2],
	]:
		_bollard_lamp(st, _xf(float(lp[0]), float(lp[1]), 0.0))
		count += 1

	# Low dark steel pedestrian guard rails bordering the tram-stop edge (u=46..88, v=11.3 m).
	_guard_rail(st, 46.0, 67.0, 11.3)
	_guard_rail(st, 79.0, 88.5, 11.3)

	# Commuters walking between Błękitny's monumental white portal and M1 metro entrances.
	for pspec: Array in [
		[73.2, 3.8, 170.0, 0],
		[75.4, 5.2, -15.0, 2],
		[22.8, 11.2, 130.0, 4],
		[14.2, 11.8, -45.0, 1],
		[-8.5, -5.5, 95.0, 6],
		[31.0, 5.6, -110.0, 3],
	]:
		_standing_person(st, _xf(float(pspec[0]), float(pspec[1]), float(pspec[2])), int(pspec[3]))
		count += 1

	pour(st.commit(), true, "BlekitnyPlaza")


func _xf(u: float, v: float, yaw_deg: float) -> Transform3D:
	return _xf_y(u, v, 0.0, yaw_deg)


func _xf_y(u: float, v: float, dy: float, yaw_deg: float) -> Transform3D:
	var p := BL_O + BL_A * u + BL_B * v
	var y: float = map.ground_height(p.x, p.y) + dy
	var base := Basis(Vector3(BL_A.x, 0.0, BL_A.y), Vector3.UP, Vector3(BL_B.x, 0.0, BL_B.y))
	return Transform3D(base * Basis(Vector3.UP, deg_to_rad(yaw_deg)), Vector3(p.x, y, p.y))


## NW corner white concrete raised terrace, stepped access stairs, sloped accessibility ramp,
## dark steel safety railings, and corner steel bollards (iWll_TciCrl7pnF9Lqsu_Q_h176.jpg).
func _nw_terrace_and_ramp(st: SurfaceTool) -> void:
	var h := 0.72
	# West wing terrace platform (u = -1.2..16.0, v = 0.08..2.20).
	var w_len := 17.2
	Props._xbox(st, _xf(7.4, 1.14, 0.0), Vector3(0.0, h * 0.5, 0.0), Vector3(w_len, h, 2.12), WHITE_STONE)
	# North wing terrace platform split into 4 grounded blocks so no 48 m probe tile cut isolates rails.
	for k in 4:
		var v0 := lerpf(-22.5, 2.20, float(k) / 4.0)
		var v1 := lerpf(-22.5, 2.20, float(k + 1) / 4.0)
		Props._xbox(st, _xf(-2.525, (v0 + v1) * 0.5, 0.0), Vector3(0.0, h * 0.5, 0.0), Vector3(2.55, h, (v1 - v0) - 0.02), WHITE_STONE)
	# Wide concrete steps descending south from the west terrace (u = 16.02..18.42, 4 steps).
	for s in 4:
		var sh := h * float(4 - s) / 4.0
		Props._xbox(st, _xf(16.32 + float(s) * 0.60, 1.14, 0.0), Vector3(0.0, sh * 0.5, 0.0), Vector3(0.58, sh, 2.10), CONCRETE)
	# Stepped accessibility ramp along the north retaining wall (u = -5.45..-3.85, v = -18.5..-5.5).
	for s in 6:
		var rh := h * float(s + 1) / 6.0
		Props._xbox(st, _xf(-4.65, -17.4 + float(s) * 2.15, 0.0), Vector3(0.0, rh * 0.5, 0.0), Vector3(1.56, rh, 2.12), WHITE_STONE)
	# Dark steel handrails on grounded posts atop west & north terrace edges (posts anchored inside terrace).
	_terrace_rail(st, -3.5, 15.6, 2.08, h, true)
	_terrace_rail(st, -22.0, 1.8, -3.65, h, false)
	# Low white shrub planter bordering the north ramp kerb (u = -6.2, v = -19.0..-6.0).
	Props._xbox(st, _xf(-6.15, -12.5, 0.0), Vector3(0.0, 0.28, 0.0), Vector3(0.88, 0.56, 12.6), WHITE_STONE)
	for k in 5:
		var pv := -17.5 + float(k) * 2.5
		Props._xbox(st, _xf(-6.15, pv, 0.0), Vector3(0.0, 0.78, 0.0), Vector3(0.72, 0.44, 2.2), SHRUB_A if k % 2 == 0 else SHRUB_B)
	# 8 dark steel corner bollards along the NW corner kerb (iWll_TciCrl7pnF9Lqsu_Q_h176.jpg).
	for bp: Array in [
		[-5.8, 3.6], [-4.2, 4.1], [-2.5, 4.4], [-0.8, 4.4],
		[1.0, 4.4], [2.8, 4.4], [-6.6, 1.8], [-6.6, -0.4],
	]:
		Props._xbox(st, _xf(float(bp[0]), float(bp[1]), 0.0), Vector3(0.0, 0.44, 0.0), Vector3(0.12, 0.88, 0.12), METAL)
		count += 1


## Clean non-overlapping handrail segments atop the white concrete terrace (posts grounded to y=0
## just outside the slab edge so every segment is grounded even across a 48 m probe tile cut).
func _terrace_rail(st: SurfaceTool, s0: float, s1: float, fixed_coord: float, base_y: float, along_u: bool) -> void:
	var seg := 3.2
	var s := s0
	while s + seg <= s1 + 0.1:
		var s_end := minf(s + seg, s1)
		var slen := s_end - s
		var sm := (s + s_end) * 0.5
		var off := fixed_coord + (0.16 if along_u else -0.18)
		var xf := _xf(sm, off, 0.0) if along_u else _xf(off, sm, 90.0)
		var post_h := base_y + 0.96
		Props._xbox(st, xf, Vector3(-slen * 0.47, post_h * 0.5, 0.0), Vector3(0.05, post_h, 0.05), METAL)
		Props._xbox(st, xf, Vector3(slen * 0.47, post_h * 0.5, 0.0), Vector3(0.05, post_h, 0.05), METAL)
		Props._xbox(st, xf, Vector3(0.0, base_y + 0.92, 0.0), Vector3(slen - 0.18, 0.05, 0.05), METAL)
		Props._xbox(st, xf, Vector3(0.0, base_y + 0.48, 0.0), Vector3(slen - 0.18, 0.04, 0.04), METAL)
		s += seg


## Crisp white concrete raised planter wall filled with dark soil and lush clipped shrubs.
func _white_planter_wall(st: SurfaceTool, u0: float, u1: float, vc: float, hw: float, h: float) -> void:
	var length := u1 - u0
	var xf := _xf((u0 + u1) * 0.5, vc, 0.0)
	Props._xbox(st, xf, Vector3(0.0, h * 0.5, 0.0), Vector3(length, h, hw * 2.0), WHITE_STONE)
	Props._xbox(st, xf, Vector3(0.0, h + 0.02, 0.0), Vector3(length - 0.18, 0.04, hw * 2.0 - 0.18), SOIL)
	var n := maxi(1, int(floor(length / 2.2)))
	var step := (length - 0.36) / float(n)
	for i in n:
		var lx := -length * 0.5 + 0.18 + (float(i) + 0.5) * step
		var sh := 0.44 if i % 2 == 0 else 0.58
		var col := SHRUB_A if i % 3 == 0 else (SHRUB_B if i % 3 == 1 else SHRUB_C)
		Props._xbox(st, xf, Vector3(lx, h + 0.04 + sh * 0.5, 0.0), Vector3(step * 0.88, sh, hw * 1.55), col)


## Black steel U-shaped bike rack + optional low-poly parked bicycle (21Q77j..._h113.jpg).
func _bike_rack(st: SurfaceTool, xf: Transform3D, with_bike: bool, seed_k: int) -> void:
	# U-rack: two grounded vertical posts + top horizontal bar spanning cleanly between them.
	Props._xbox(st, xf, Vector3(0.0, 0.40, -0.34), Vector3(0.05, 0.80, 0.05), METAL)
	Props._xbox(st, xf, Vector3(0.0, 0.40, 0.34), Vector3(0.05, 0.80, 0.05), METAL)
	Props._xbox(st, xf, Vector3(0.0, 0.77, 0.0), Vector3(0.05, 0.05, 0.62), METAL)
	if with_bike:
		var frame_col := Color(BIKE_COLS[seed_k % BIKE_COLS.size()])
		# Two wheels touching ground + frame bar & saddle sitting cleanly on wheels.
		Props._xbox(st, xf, Vector3(0.18, 0.30, -0.42), Vector3(0.06, 0.60, 0.56), METAL)
		Props._xbox(st, xf, Vector3(0.18, 0.30, 0.42), Vector3(0.06, 0.60, 0.56), METAL)
		Props._xbox(st, xf, Vector3(0.18, 0.64, 0.0), Vector3(0.06, 0.08, 0.82), frame_col)
		Props._xbox(st, xf, Vector3(0.18, 0.78, -0.22), Vector3(0.12, 0.18, 0.16), METAL)


## Sleek granite-and-wood plaza bench.
func _plaza_bench(st: SurfaceTool, xf: Transform3D) -> void:
	Props._xbox(st, xf, Vector3(-0.88, 0.20, 0.0), Vector3(0.24, 0.40, 0.48), CONCRETE)
	Props._xbox(st, xf, Vector3(0.88, 0.20, 0.0), Vector3(0.24, 0.40, 0.48), CONCRETE)
	Props._xbox(st, xf, Vector3(0.0, 0.43, -0.11), Vector3(2.04, 0.06, 0.18), WOOD)
	Props._xbox(st, xf, Vector3(0.0, 0.43, 0.11), Vector3(2.04, 0.06, 0.18), WOOD)


## Grounded dark steel bollard lamp with warm evening globe (LIT_SIGN; zero float).
func _bollard_lamp(st: SurfaceTool, xf: Transform3D) -> void:
	Props._xbox(st, xf, Vector3(0.0, 0.46, 0.0), Vector3(0.14, 0.92, 0.14), METAL)
	Props._xbox(st, xf, Vector3(0.0, 1.00, 0.0), Vector3(0.14, 0.16, 0.14), LAMP_WARM, Models.LIT_SIGN)
	Props._xbox(st, xf, Vector3(0.0, 1.10, 0.0), Vector3(0.18, 0.04, 0.18), METAL)


## Low dark steel pedestrian guard rail along the tram-stop edge.
func _guard_rail(st: SurfaceTool, u0: float, u1: float, v: float) -> void:
	var seg := 3.6
	var u := u0
	while u + seg <= u1 + 0.1:
		var u_end := minf(u + seg, u1)
		var slen := u_end - u
		var xf := _xf((u + u_end) * 0.5, v, 0.0)
		Props._xbox(st, xf, Vector3(-slen * 0.47, 0.45, 0.0), Vector3(0.05, 0.90, 0.05), METAL)
		Props._xbox(st, xf, Vector3(slen * 0.47, 0.45, 0.0), Vector3(0.05, 0.90, 0.05), METAL)
		Props._xbox(st, xf, Vector3(0.0, 0.84, 0.0), Vector3(slen - 0.18, 0.05, 0.04), METAL)
		Props._xbox(st, xf, Vector3(0.0, 0.44, 0.0), Vector3(slen - 0.18, 0.04, 0.04), METAL)
		u += seg


## Patio umbrella on dark steel pole & square base.
func _umbrella(st: SurfaceTool, xf: Transform3D) -> void:
	Props._xbox(st, xf, Vector3(0.0, 0.04, 0.0), Vector3(0.50, 0.08, 0.50), METAL)
	Props._xbox(st, xf, Vector3(0.0, 1.18, 0.0), Vector3(0.06, 2.20, 0.06), METAL)
	Props._xbox(st, xf, Vector3(0.0, 2.33, 0.0), Vector3(2.45, 0.10, 2.45), UMBRELLA_RIM)
	Props._xbox(st, xf, Vector3(0.0, 2.46, 0.0), Vector3(2.05, 0.16, 2.05), UMBRELLA)


## Café table set with dark chairs and seated guests.
func _cafe_set(st: SurfaceTool, xf: Transform3D, chairs: int, seed_k: int) -> void:
	Props._xbox(st, xf, Vector3(0.0, 0.03, 0.0), Vector3(0.42, 0.06, 0.42), METAL)
	Props._xbox(st, xf, Vector3(0.0, 0.39, 0.0), Vector3(0.06, 0.66, 0.06), METAL)
	Props._xbox(st, xf, Vector3(0.0, 0.745, 0.0), Vector3(0.76, 0.05, 0.76), TABLE_TOP)
	for i in chairs:
		var turn := Basis(Vector3.UP, PI * float(i))
		var cxf := Transform3D(xf.basis * turn, xf * (turn * Vector3(0.0, 0.0, 0.60)))
		_chair(st, cxf)
		if (seed_k + i) % 3 != 2:
			_seated_person(st, Transform3D(cxf.basis * Basis(Vector3.UP, PI), cxf.origin), (seed_k + i) % SHIRTS.size())


func _chair(st: SurfaceTool, xf: Transform3D) -> void:
	for sx: float in [-0.17, 0.17]:
		for sz: float in [-0.17, 0.17]:
			Props._xbox(st, xf, Vector3(sx, 0.215, sz), Vector3(0.035, 0.43, 0.035), METAL)
	Props._xbox(st, xf, Vector3(0.0, 0.455, 0.0), Vector3(0.40, 0.05, 0.40), METAL)
	Props._xbox(st, xf, Vector3(0.0, 0.675, 0.175), Vector3(0.40, 0.39, 0.05), METAL)


func _seated_person(st: SurfaceTool, xf: Transform3D, idx: int) -> void:
	var shirt := Color(SHIRTS[idx % SHIRTS.size()])
	var pants := Color(TROUSERS[idx % TROUSERS.size()])
	Props._xbox(st, xf, Vector3(0.0, 0.55, 0.06), Vector3(0.35, 0.14, 0.34), pants)
	Props._xbox(st, xf, Vector3(0.0, 0.24, 0.24), Vector3(0.29, 0.48, 0.10), pants)
	Props._xbox(st, xf, Vector3(0.0, 0.88, -0.04), Vector3(0.36, 0.52, 0.22), shirt)
	Props._xbox(st, xf, Vector3(0.0, 1.25, -0.02), Vector3(0.20, 0.22, 0.20), Color("#e5be9e"))


func _standing_person(st: SurfaceTool, xf: Transform3D, idx: int) -> void:
	var shirt := Color(SHIRTS[idx % SHIRTS.size()])
	var pants := Color(TROUSERS[idx % TROUSERS.size()])
	Props._xbox(st, xf, Vector3(0.0, 0.42, 0.0), Vector3(0.28, 0.84, 0.18), pants)
	Props._xbox(st, xf, Vector3(0.0, 1.12, 0.0), Vector3(0.38, 0.56, 0.22), shirt)
	Props._xbox(st, xf, Vector3(0.0, 1.51, 0.0), Vector3(0.20, 0.22, 0.20), Color("#e5be9e"))
