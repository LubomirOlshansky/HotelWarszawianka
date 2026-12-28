extends "res://scripts/landmarks/shared.gd"
## Plac Powstańców Warszawy (2026-12-23): Hotel Warszawa (the Prudential), the hotel wing at Warecka
## and the square's north half, the white pergola with its glass pavilions over the car park. The
## National Bank's headquarters and the TVP house stay in srodmiescie.gd, the bank's hall in works.gd;
## what stands on the ground between them is the place script plac_powstancow.gd.

# --- Hotel Warszawa (the 1933 Prudential) -------------------------------------------------------

## City inventory item 4 (2026-11-02; spec docs/landmarks/specs/hotel_warszawa.md, from the Mac's
## photos and orthophoto in refs/hotel_warszawa). Marcin Weinfeld's stone tower on Plac
## Powstańców: a wide shaft of eight full-height pilasters and seven columns of small deep
## windows, a heavy cornice, a set-back two-storey crown with masts, a low two-storey base with a
## three-opening portal under the word WARSZAWA, and two six-storey wings flush with the front.
## Behind it a U of 25 m wings round a low glass-roofed hall. Local frame: u along the front
## (north, towards Świętokrzyska), v out of the front (east, onto the square); the shaft's front
## is v = 0, the outline's parts (centrum.json) give every rectangle below.
const HW_O := Vector2(-770.5, -190.0)
const HW_A := Vector2(-0.33035, -0.94386)   # along the front, south to north
const HW_SHAFT := Rect2(-10.5, -15.6, 21.7, 15.6)   # u0, v0, width, depth (part 3482)
const HW_CROWN := Rect2(-8.0, -14.4, 17.2, 13.0)    # the set-back crown box (part 3483)
const HW_WING_N := Rect2(11.2, -5.5, 6.1, 6.4)      # the front wings (parts 11860, 11865)
const HW_WING_S := Rect2(-16.5, -5.0, 6.0, 5.6)
const HW_COURT := Rect2(-8.6, -47.4, 11.8, 31.8)    # the glass-roofed court in the middle (part 11857)
const HW_COURT_ROOF := 21.0  # its glass, 4 m under the wings' roofs
const HW_BARREL := Rect2(5.4, -43.6, 7.8, 27.2)     # the curved glass roof over the north wing
const HW_GF_FACE := 0.6                              # how far the ground floor's stone stands before the shaft
const HW_PORCH := Vector2(-4.35, 5.05)               # the porch, u from and to
const HW_PORCH_DEPTH := 2.2
const HW_PORCH_BACK := 0.12
const HW_BASE_TOP := 8.6     # the ground floor (5 m) and the low base storey
const HW_STOREY := 3.8
const HW_ROWS := 12          # the shaft's storeys over the base
const HW_CORNICE := 54.2     # HW_BASE_TOP + 12 storeys
const HW_CROWN_TOP := 66.2
const HW_BACK := 25.0
const HW_STONE := Color("#ddcfb2")
const HW_SANDSTONE := Color("#b9a27b")   # the tower's own walls, darker and yellower than its ribs (Street View, May 2026)
const HW_PIER := Color("#ece2cc")
const HW_SHADE := Color("#cdbfa3")
## The restored cladding is sorted stone, some slabs ochre, some grey (photo of September 2026).
const HW_SLABS: Array[Color] = [Color("#d2b98f"), Color("#e4d9c1"), Color("#cfc3ab"), Color("#d8c39c")]
const HW_FIRE_WALL := Color("#d3d1ca")   # the back block's blank south and west walls
const HW_GLASS := Color("#5f7079")
const HW_DARK := Color("#3c3733")
const HW_COPPER := Color("#a5583f")
const HW_ROOF := Color("#55504a")
const HW_MEMBRANE := Color("#cfcbc4")
const HW_HALL_GLASS := Color("#7f9faf")
const HW_LAMP := Color("#ffe6bd")    # a rib's light at its foot, and (HW_AMBER) halfway up
const HW_AMBER := Color("#c9813a")
const HW_FADE: Array[float] = [0.0, 0.06, 0.13, 0.22, 0.34, 0.5, 0.72, 0.9, 1.0]
const HW_GLOW := Color("#ffc98c")    # the pilasters' and cornices' floodlight strips (M_LAMP)
const HW_LETTERS := Color(0.45, 0.43, 0.4)


func _find_hotel_warszawa() -> void:
	var q := _landmark("Hotel Warszawa")
	if q.size() < 3:
		return
	_add_site("hotel_warszawa", [_largest(Geometry2D.offset_polygon(q, 1.5, Geometry2D.JOIN_MITER))])
	if not sites.is_empty() and sites[-1]["key"] == "hotel_warszawa":
		sites[-1]["ring"] = _simplify(q, 0.3)


## Punched windows on one local face: the face runs along u (dir 1) at v = `v` facing +v (or −v
## with out = −1), or along v at u = `v` facing ±u when `side`; `cols` centres, `rows` sill
## heights over the ground, each pane w × h, 7 cm proud.
func _hw_panes(side: bool, at: float, out: float, cols: Array, rows: Array, w: float, h: float, col: Color) -> void:
	var keep := _mode
	var n := _b * out if not side else _a * out
	kit_night("hotel_late")
	for c: float in cols:
		for y0: float in rows:
			_mode = _lit(c, _g + y0)
			var p0: Vector2
			var p1: Vector2
			if side:
				p0 = _w(at + out * 0.07, c - w * 0.5)
				p1 = _w(at + out * 0.07, c + w * 0.5)
			else:
				p0 = _w(c - w * 0.5, at + out * 0.07)
				p1 = _w(c + w * 0.5, at + out * 0.07)
			_wall(p0, p1, _g + y0, _g + y0 + h, n, col, c * 3.0)
	_mode = keep


func _build_hotel_warszawa(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	_o = HW_O
	_a = HW_A
	_b = Vector2(-_a.y, _a.x)   # east, onto the square
	_g = _ground_under(ring)
	var g := _g
	var none := Color(0, 0, 0, 0)
	var s := HW_SHAFT
	var u0 := s.position.x
	var u1 := s.position.x + s.size.x
	var vb := s.position.y
	# Windows first (7 cm proud), so the walls behind them stay whole.
	var rows := []
	for r in HW_ROWS:
		rows.append(HW_BASE_TOP + 0.9 + HW_STOREY * r)
	var high := []   # the rows over the back wings' roofs (the side and back faces)
	for y: float in rows:
		if y > HW_BACK + 0.3:
			high.append(y)
	var front_cols := _spread(u0, u1, 7)
	_hw_panes(false, 0.0, 1.0, front_cols, rows, 1.4, 1.8, HW_GLASS)
	_hw_panes(false, vb, -1.0, front_cols, high, 1.4, 1.8, HW_GLASS)
	# The two sides are stone, not windows: close fins from the wings' roofs to the cornice, one
	# column of windows on the north side, none on the south (3D view h180 and h270, photo 8).
	_hw_panes(true, u1, 1.0, [vb + s.size.y * 2.5 / 7.0], high, 1.2, 1.8, HW_GLASS)
	# The shaft, washed gold from the lamps at its foot at night (the night photo of 2019); the base,
	# the wings and the block behind stay unlit.
	kit_flood(FLOOD_WARM)
	_prism(_lrect(s), g - 0.6, g + HW_CORNICE, HW_SANDSTONE, none, M_STONE)
	# The eight front pilasters (0.6 m wide, 0.3 m proud), base to cornice, each with a floodlight
	# strip down its face; the doubled strips at the corners on the sides.
	var pitch := s.size.x / 7.0
	for k in 8:
		var u := u0 + pitch * k
		_lbox(u, 0.2, 0.45, 0.2, g + HW_BASE_TOP, g + HW_CORNICE, HW_PIER, M_STONE, HW_PIER)
		_hw_glow_strip(Vector2(u, 0.48), Vector2(0.0, 1.0), g + HW_BASE_TOP, g + HW_CORNICE - 0.4)
	for side: float in [-1.0, 1.0]:
		var uf := u1 if side > 0.0 else u0
		_hw_fins(uf, side, vb, 0.0, 7, g + HW_BACK, g + HW_CORNICE)
	_hw_slabs(front_cols, rows, g)
	# The string course over the base, the heavy cornice and its lit edge. F's look check
	# (2026-11-03): the cornice projects clearly, so it steps out twice (a fascia, then the slab
	# 1.5 m proud) over a dark shadow line under the slab.
	_prism(_lrect(s, 0.32), g + HW_BASE_TOP - 0.25, g + HW_BASE_TOP + 0.2, HW_SHADE, HW_SHADE, M_STONE, M_STONE)
	_hw_cornice(s, g + HW_CORNICE, 1.5, 1.6)
	_mode = M_LAMP
	_prism(_lrect(s, 1.58), g + HW_CORNICE + 1.35, g + HW_CORNICE + 1.55, HW_GLOW, none, M_LAMP)
	_mode = M_STONE
	# The crown: two storeys of five bays between six pilasters, an attic, the top cornice.
	var c := HW_CROWN
	var cy := HW_CORNICE + 1.6
	var crows := [cy + 1.0, cy + 4.8]
	var cc := _spread(c.position.x, c.position.x + c.size.x, 5)
	_hw_panes(false, c.position.y + c.size.y, 1.0, cc, crows, 1.4, 1.9, HW_GLASS)
	_hw_panes(false, c.position.y, -1.0, cc, crows, 1.4, 1.9, HW_GLASS)
	_hw_panes(true, c.position.x + c.size.x, 1.0, [c.position.y + c.size.y * 2.5 / 6.0], crows, 1.2, 1.9, HW_GLASS)
	for side: float in [-1.0, 1.0]:
		_hw_fins(c.position.x + (c.size.x if side > 0.0 else 0.0), side, c.position.y, c.position.y + c.size.y, 6,
				g + cy, g + HW_CROWN_TOP)
	_prism(_lrect(c), g + cy, g + HW_CROWN_TOP, HW_SANDSTONE, none, M_STONE)
	var cf := c.position.y + c.size.y
	for k in 6:
		var u := c.position.x + c.size.x * k / 5.0
		_lbox(u, cf + 0.12, 0.28, 0.12, g + cy, g + HW_CROWN_TOP, HW_PIER, M_STONE, HW_PIER)
		_hw_glow_strip(Vector2(u, cf + 0.31), Vector2(0.0, 1.0), g + cy + 0.3, g + HW_CROWN_TOP - 0.3)
	_hw_cornice(c, g + HW_CROWN_TOP, 1.1, 1.2)
	_prism(_lrect(c, 1.18), g + HW_CROWN_TOP + 0.95, g + HW_CROWN_TOP + 1.15, HW_GLOW, none, M_LAMP)
	_mode = M_STONE
	_flood = false
	# The roof: the lift head, two white masts and the flagpole with the white-and-red flag.
	var top := g + HW_CROWN_TOP + 1.2
	_lbox(2.5, -9.0, 2.2, 1.8, top, top + 2.6, HW_SHADE, M_STONE, HW_ROOF)
	for m: Vector2 in [Vector2(-5.5, -4.0), Vector2(6.5, -12.0)]:
		var p := _w(m.x, m.y)
		_beam(Vector3(p.x, top, p.y), Vector3(p.x, top + 8.0, p.y), 0.22, Color("#e6e6e2"))
	var fp := _w(0.6, -2.6)
	_beam(Vector3(fp.x, top, fp.y), Vector3(fp.x, top + 6.5, fp.y), 0.12, Color("#e6e6e2"))
	_hw_flag(fp, top + 5.0, 2.4)
	# The two front wings, six storeys, one column of tall narrow windows by their outer edges.
	# F's look check (2026-11-03): the wings and the shaft stand on one stone base. The wings rise
	# to the back wings' height (one mass with them, no step), and a granite plinth, the ground
	# floor's stone band and its string course run unbroken across the whole front, wings and
	# shaft; each wing's top cornice turns the corner onto its side.
	for w: Rect2 in [HW_WING_N, HW_WING_S]:
		var outer := w.position.x + w.size.x - 1.6 if w.position.x > 0.0 else w.position.x + 1.6
		var wf := w.position.y + w.size.y
		var tall := []
		for k in 4:
			tall.append(HW_BASE_TOP + 0.6 + HW_STOREY * k)
		_hw_panes(false, wf, 1.0, [outer], tall, 1.1, 2.6, HW_GLASS)
		_prism(_lrect(w), g - 0.6, g + HW_BACK, HW_STONE, HW_MEMBRANE, M_STONE, M_STONE)
		_prism(_lrect(w, 0.35), g + HW_BACK - 0.7, g + HW_BACK, HW_PIER, none, M_STONE)
		_parapet(_lrect(w, 0.35), g + HW_BACK, 0.45, HW_SHADE)
	_hw_ground_floor(g)
	# Three flagpoles on the square, north of the portal.
	for k in 3:
		var p := _w(12.5 + 1.6 * k, 4.0)
		_beam(Vector3(p.x, g, p.y), Vector3(p.x, g + 9.0, p.y), 0.12, Color("#e6e6e2"))
		_hw_flag(p, g + 7.6, 1.25)
	# Behind: the U of 25 m wings (Świętokrzyska's, the west end, the south one) round the low hall.
	var back := PackedVector2Array()
	for q: Vector2 in [Vector2(-16.1, -5.0), Vector2(-10.5, -5.0), Vector2(-10.5, -15.6), Vector2(-8.6, -15.6),
			Vector2(-8.6, -47.4), Vector2(3.2, -47.4), Vector2(3.2, -15.6), Vector2(11.2, -15.6), Vector2(11.2, -5.5),
			Vector2(17.4, -5.5), Vector2(18.8, -54.4), Vector2(-16.1, -54.5)]:
		back.append(_w(q.x, q.y))
	var back_rows := []
	for k in 6:
		back_rows.append(3.6 + 3.6 * k)
	_hw_back_panes(back, back_rows)
	_prism(back, g - 0.6, g + HW_BACK, HW_STONE, HW_MEMBRANE, M_STONE, M_STONE)
	_parapet(back, g + HW_BACK, 0.5, HW_SHADE)
	_hw_back_roof(g)
	_mode = M_STONE
	# The mapped footprint includes the porch canopy. Recess its front to the model's back wall.
	var opening := _lrect(Rect2(HW_PORCH.x - 0.15, HW_PORCH_BACK, HW_PORCH.y - HW_PORCH.x + 0.3, HW_PORCH_DEPTH))
	for wall: PackedVector2Array in Geometry2D.clip_polygons(ring, opening):
		_collide(wall)


## The ground floor and the low storey over it, for a camera that comes close (F, 2026-12-27; Street
## View of April 2026): pale sorted ashlar down to the pavement; a real porch 2.2 m deep behind four
## stone piers, its middle door standing open on the lit lobby; a tall copper niche with a glass door
## either side; bronze window frames; the copper garage gate in the south wing; WARSZAWA cut in the
## lintel; box trees in copper tubs. The stone stands HW_GF_FACE m in front of the shaft, so every
## opening is a real recess.
func _hw_ground_floor(g: float) -> void:
	var fu0 := HW_WING_S.position.x
	var fu1 := HW_WING_N.position.x + HW_WING_N.size.x
	var f := HW_GF_FACE
	var granite := Color("#a9a194")
	_mode = M_STONE
	# The wings' stone faces (the south one leaves the garage gate open) and the shaft's between the niches.
	for w: Array in [[fu0, -15.6, 1.0, 0.0], [-15.6, -12.0, 1.0, 2.75], [-12.0, -9.7, 1.0, 0.0], [10.4, fu1, 1.0, 0.0],
			[-9.7, -9.55, f, 0.0], [-9.55, -7.25, f, 4.6], [-7.25, HW_PORCH.x, f, 0.0], [HW_PORCH.y, 7.95, f, 0.0],
			[7.95, 10.25, f, 4.6], [10.25, 10.4, f, 0.0]]:
		_lbox((w[0] + w[1]) * 0.5, w[2] * 0.5, (w[1] - w[0]) * 0.5, w[2] * 0.5, g + (w[3] if w[3] > 0.0 else -0.6), g + 5.2,
				HW_PIER, M_STONE, HW_SHADE)
	# The string course over it, one line across wings and shaft; the low storey's pale face.
	for c: Array in [[fu0 - 0.2, -9.6, 1.2], [-9.6, 10.3, f + 0.2], [10.3, fu1 + 0.2, 1.2]]:
		_lbox((c[0] + c[1]) * 0.5, c[2] * 0.5, (c[1] - c[0]) * 0.5, c[2] * 0.5, g + 5.2, g + 5.6, HW_SHADE, M_STONE, HW_SHADE.darkened(0.05))
	_kquad(-10.5, 11.2, g + 5.6, g + HW_BASE_TOP - 0.25, 0.03, HW_PIER)
	for p: Array in [[fu0, -15.6, 1.0], [-12.0, -9.7, 1.0], [10.4, fu1, 1.0], [-7.25, HW_PORCH.x, f], [HW_PORCH.y, 7.95, f]]:
		_kquad(p[0], p[1], g - 0.3, g + 0.42, p[2] + 0.05, granite)
	_hw_ashlar(fu0, -9.7, g + 0.42, g + 5.2, 1.0, 1, [Rect2(-15.75, 0.0, 3.9, 2.9), Rect2(-14.75, 3.0, 2.0, 1.9)])
	_hw_ashlar(10.4, fu1, g + 0.42, g + 5.2, 1.0, 4, [Rect2(12.9, 3.0, 2.0, 1.9), Rect2(12.7, 0.0, 2.4, 1.5)])
	_hw_ashlar(-7.25, HW_PORCH.x, g + 0.42, g + 5.2, f, 2)
	_hw_ashlar(HW_PORCH.y, 7.95, g + 0.42, g + 5.2, f, 7)
	var cols := _spread(HW_SHAFT.position.x, HW_SHAFT.position.x + HW_SHAFT.size.x, 7)
	var holes: Array[Rect2] = []
	for c: float in cols:
		holes.append(Rect2(c - 0.85, 5.8, 1.7, 2.0))
	_hw_ashlar(-10.4, 11.1, g + 5.6, g + HW_BASE_TOP - 0.25, 0.03, 3, holes)
	var bronze := HW_COPPER.darkened(0.42)
	kit_night("hotel_late")
	_face = 0.03   # the kit's windows stand on the face of each part of the storey
	kit_casements(cols, [g + 5.95], 1.6, 0.65, bronze, HW_GLASS)
	_face = 1.0
	kit_casements([-13.75, 13.9], [g + 3.2], 1.45, 0.75, bronze, HW_GLASS)
	kit_casement(13.9, g + 0.62, 0.7, 0.95, bronze, HW_GLASS, Bars.MULLION)
	_face = 0.0
	_kquad(16.0, 16.45, g + 1.6, g + 2.15, 1.07, HW_COPPER.darkened(0.25))   # the bronze plate
	# The garage gate at the foot of the ramp: copper leaves under a louvre with the light behind it.
	_kquad(-15.6, -12.0, g - 0.3, g + 2.75, 0.64, HW_COPPER)
	_kquad(-15.45, -12.15, g + 2.05, g + 2.65, 0.68, HW_GLOW.darkened(0.25), M_LAMP)
	for k in 12:
		_kquad(-15.42 + 0.295 * k, -15.32 + 0.295 * k, g + 1.98, g + 2.7, 0.72, HW_COPPER.darkened(0.45))
	for k in 5:
		_kquad(-15.6 + 0.72 * k - 0.03, -15.6 + 0.72 * k + 0.03, g - 0.3, g + 1.98, 0.68, HW_COPPER.darkened(0.35))
	# The two niches: copper from the pavement to the lintel, a glass door with a long handle in it.
	for u: float in [-8.4, 9.1]:
		var h := _hw_pavement(u, f + 0.6)
		_kquad(u - 1.15, u + 1.15, g, g + 4.6, 0.1, HW_COPPER)
		for s: float in [-1.0, 1.0]:
			_lbox(u + s * 1.09, f * 0.5 + 0.02, 0.06, f * 0.5 + 0.02, g, g + 4.6, HW_COPPER.lightened(0.12))
			_kquad(u + s * 0.42 - 0.03, u + s * 0.42 + 0.03, g + 3.6, g + 4.5, 0.15, HW_COPPER.darkened(0.3))
		_kquad(u - 0.86, u + 0.86, h + 0.05, g + 3.5, 0.15, HW_COPPER.darkened(0.45))
		_kquad(u - 0.74, u + 0.74, h + 0.12, g + 3.38, 0.19, HW_DARK, M_PAVILION + 0.875)
		_kquad(u - 0.035, u + 0.035, h + 0.12, g + 3.38, 0.23, HW_COPPER.darkened(0.3))
		_kquad(u + 0.12, u + 0.2, h + 0.8, h + 2.2, 0.25, HW_LAMP.darkened(0.15))
		_lbox(u, f + 0.3, 1.45, 0.3, g - 0.3, h + 0.12, granite, M_STONE, Color("#c9c2b3"))
	_hw_porch(g, granite)
	_mode = M_STONE


## The porch: four piers and a lintel in front, the open door on the lit lobby behind, a small
## bronze window over each side bay, the steps and the runner that the square's carpet joins.
func _hw_porch(g: float, granite: Color) -> void:
	var d := HW_PORCH_DEPTH
	var mid := (HW_PORCH.x + HW_PORCH.y) * 0.5
	var h := _hw_pavement(mid, d + 0.3)   # the square rises half a metre from the garage to the door
	var inner := HW_PIER.darkened(0.16)
	_face = HW_PORCH_BACK   # the porch's back wall, for the kit's windows in the side bays
	for s: float in [-1.0, 1.0]:
		_lbox(mid + s * 4.325, d * 0.5, 0.375, d * 0.5, g - 0.6, g + 4.35, HW_PIER, M_STONE, HW_SHADE)
		_lbox(mid + s * 1.8, d - 0.36, 0.34, 0.36, g - 0.6, g + 4.35, HW_PIER, M_STONE, HW_SHADE)
		_collide_span(_lrect(Rect2(mid + s * 4.325 - 0.375, 0.0, 0.75, d)), g - 0.6, g + 4.35)
		_collide_span(_lrect(Rect2(mid + s * 1.8 - 0.34, d - 0.72, 0.68, 0.72)), g - 0.6, g + 4.35)
		_lbox(mid + s * 1.8, d - 0.36, 0.4, 0.42, h + 0.1, h + 0.45, granite, M_STONE, HW_SHADE)
		_kquad(mid + s * 2.725 - 1.225, mid + s * 2.725 + 1.225, g, g + 4.35, HW_PORCH_BACK, inner)
		kit_casement(mid + s * 2.95, h + 2.1, 1.35, 0.625, HW_COPPER.darkened(0.42), HW_GLASS)
		# A bronze lantern on each inner pier, and the copper leaf of the open door.
		_lbox(mid + s * 1.8, d + 0.1, 0.13, 0.1, h + 2.45, h + 3.15, HW_GLOW, M_LAMP, HW_COPPER.darkened(0.4))
		_lbox(mid + s * 1.8, d + 0.1, 0.17, 0.13, h + 3.15, h + 3.24, HW_COPPER.darkened(0.4))
		_lbox(mid + s * 1.8, d + 0.1, 0.17, 0.13, h + 2.36, h + 2.45, HW_COPPER.darkened(0.4))
		_lbox(mid + s * 1.38, 0.62, 0.05, 0.5, h + 0.1, g + 4.2, HW_COPPER)
		_lbox(mid + s * 1.3, 0.98, 0.03, 0.04, h + 0.9, h + 2.4, HW_LAMP.darkened(0.15))
	_face = 0.0
	_kquad(mid - 1.5, mid + 1.5, g, g + 4.35, HW_PORCH_BACK, HW_COPPER)
	_kquad(mid - 1.26, mid + 1.26, h + 0.1, g + 3.4, 0.16, Color("#f0b45e"), M_LAMP)   # the lobby
	_kquad(mid - 1.26, mid + 1.26, g + 3.52, g + 4.2, 0.16, HW_DARK, M_PAVILION + 0.90625)
	_kquad(mid - 0.62, mid + 0.62, h + 0.1, h + 1.1, 0.2, HW_COPPER.darkened(0.5))   # its desk
	for k in 3:
		_kquad(mid - 0.42 + 0.42 * k - 0.05, mid - 0.42 + 0.42 * k + 0.05, h + 1.9 - 0.2 * (k % 2), g + 3.4, 0.2, HW_COPPER)
	# The lintel with the word, its two-stepped top.
	_lbox(mid, d * 0.5, 4.7, d * 0.5, g + 4.35, g + 5.45, HW_PIER, M_STONE, HW_SHADE)
	_lbox(mid, d * 0.5 + 0.08, 4.88, d * 0.5 + 0.08, g + 5.45, g + 5.68, HW_SHADE, M_STONE, HW_PIER)
	_kquad(mid - 4.7, mid + 4.7, g + 5.37, g + 5.45, d + 0.02, HW_SHADE.darkened(0.3))
	_hw_word("WARSZAWA", mid, g + 4.58, 0.6, d + 0.03)
	for e: Array in [[HW_PORCH.x + 0.75, mid - 2.14], [mid - 1.46, mid + 1.46], [mid + 2.14, HW_PORCH.y - 0.75]]:
		_kquad(e[0], e[1], g + 4.35, g + 4.42, d + 0.02, HW_SHADE.darkened(0.35))
	# Two granite steps, the runner, the box trees.
	_lbox(mid, d * 0.5 + 0.9, 5.6, d * 0.5 + 0.9, g - 0.3, h + 0.07, granite, M_STONE, Color("#bdb6a8"))
	_lbox(mid, d * 0.5 + 0.55, 5.1, d * 0.5 + 0.55, g - 0.3, h + 0.14, granite, M_STONE, Color("#cfc8ba"))
	_lbox(mid, 2.0, 1.0, 1.7, h, h + 0.18, Color("#b3262b"), M_STONE, Color("#b3262b"))
	for q: Vector2 in [Vector2(-1.8, 2.72), Vector2(1.8, 2.72), Vector2(-4.4, 2.72), Vector2(4.4, 2.72), Vector2(-6.4, 1.25), Vector2(6.4, 1.25)]:
		var t := maxf(_hw_pavement(mid + q.x, q.y), h + 0.1 if q.y > 2.0 else 0.0)
		_lbox(mid + q.x, q.y, 0.36, 0.36, g, t + 0.75, HW_COPPER.darkened(0.3), M_STONE, Color("#3a2f28"))
		_collide_span(_lrect(Rect2(mid + q.x - 0.36, q.y - 0.36, 0.72, 0.72)), g, t + 0.75)
		var at := _w(mid + q.x, q.y)
		var leaf := Color("#3f6b35")
		_frustum(_circle(at, 0.24, 7), t + 0.78, _circle(at, 0.46, 7), t + 1.05, leaf.darkened(0.25))
		_frustum(_circle(at, 0.46, 7), t + 1.05, _circle(at, 0.42, 7), t + 1.35, leaf)
		_frustum(_circle(at, 0.42, 7), t + 1.35, _circle(at, 0.18, 7), t + 1.59, leaf.lightened(0.1), leaf.lightened(0.18))


## The pavement's height in front of the hotel at (u, v).
func _hw_pavement(u: float, v: float) -> float:
	var p := _w(u, v)
	return map.terrain_height(p.x, p.y)


## Sorted sandstone blocks on a face `v` m out: a fine bed joint each course, and about every second
## block a shade warmer or greyer. `holes` (u, height over the ground) are left clear.
func _hw_ashlar(u0: float, u1: float, y0: float, y1: float, v: float, salt: int, holes: Array[Rect2] = []) -> void:
	const TINTS: Array[Color] = [Color("#e3d3b6"), Color("#e6dfd0"), Color("#dccfb8"), Color("#ead9ba"), Color("#d9d2c4")]
	var courses := maxi(1, roundi((y1 - y0) / 0.68))
	var step := (y1 - y0) / courses
	for r in courses:
		var y := y0 + step * r
		var u := u0
		var k := 0
		while u < u1 - 0.05:
			var h := (r * 7 + k * 5 + salt * 3 + (r * k) % 4) % 11
			var to := minf(u + 0.95 + 0.13 * ((h * 3 + r) % 7), u1)
			var block := Rect2(u, y - _g, to - u, step)
			if h < 5 and not holes.any(func(q: Rect2) -> bool: return q.intersects(block)):
				_kquad(u, to, y + 0.02, y + step - 0.02, v + 0.03, TINTS[h])
			u = to
			k += 1


## A word cut in the stone: plain strokes in the letters of 1933, `h` m high, centred on u.
func _hw_word(word: String, u: float, y: float, h: float, v: float) -> void:
	const STROKES := {
		"W": [0.9, [[0, 1, 0.22, 0], [0.22, 0, 0.45, 0.85], [0.45, 0.85, 0.68, 0], [0.68, 0, 0.9, 1]]],
		"A": [0.66, [[0, 0, 0.33, 1], [0.33, 1, 0.66, 0], [0.12, 0.3, 0.54, 0.3]]],
		"R": [0.56, [[0, 0, 0, 1], [0, 1, 0.5, 1], [0.52, 1, 0.52, 0.5], [0.5, 0.48, 0, 0.48], [0.24, 0.48, 0.56, 0]]],
		"S": [0.54, [[0.54, 1, 0, 1], [0.02, 1, 0.02, 0.52], [0, 0.52, 0.54, 0.52], [0.52, 0.52, 0.52, 0], [0.54, 0, 0, 0]]],
		"Z": [0.58, [[0, 1, 0.58, 1], [0.56, 1, 0.02, 0], [0, 0, 0.58, 0]]],
	}
	const GAP := 0.26
	var length := -GAP
	for c in word:
		length += STROKES[c][0] + GAP
	var x := u - length * h * 0.5
	var ink := HW_LETTERS.darkened(0.25)
	for c in word:
		for i: int in STROKES[c][1].size():
			var s: Array = STROKES[c][1][i]
			var p := _w(x + s[0] * h, v + 0.03 * (i % 2))
			var q := _w(x + s[2] * h, v + 0.03 * (i % 2))
			_beam(Vector3(p.x, y + s[1] * h, p.y), Vector3(q.x, y + s[3] * h, q.y), h * 0.13, ink, false)
		x += (STROKES[c][0] + GAP) * h


## A side's fins between v0 and v1 on the face at u = `uf`: each a wide low step with a narrow
## rib on it, and sorted stone slabs, a storey tall, in the panels between them.
func _hw_fins(uf: float, side: float, v0: float, v1: float, bays: int, y0: float, y1: float) -> void:
	var pitch := (v1 - v0) / bays
	for k in bays + 1:
		var v := v0 + pitch * k
		_lbox(uf + side * 0.08, v, 0.08, 0.52, y0, y1, HW_PIER, M_STONE, HW_PIER)
		_lbox(uf + side * 0.2, v, 0.2, 0.24, y0, y1, HW_PIER, M_STONE, HW_PIER)
		_hw_glow_strip(Vector2(uf + side * 0.48, v), Vector2(side, 0.0), y0 + 0.3, y1 - 0.4, 0.46)
	_mode = M_STONE
	var storeys := floori((y1 - y0) / HW_STOREY)
	for k in bays:
		for r in storeys:
			var h := (k * 7 + r * 5 + (3 if side > 0.0 else 0)) % 11
			if h >= HW_SLABS.size():
				continue
			var c0 := v0 + pitch * k + 0.52
			var c1 := v0 + pitch * (k + 1) - 0.52
			_wall(_w(uf + side * 0.03, c0), _w(uf + side * 0.03, c1), y0 + HW_STOREY * r, y0 + HW_STOREY * (r + 0.7),
					_a * side, HW_SLABS[h])


## The front's sorted slabs: about one spandrel in three is ochre or grey.
func _hw_slabs(cols: Array, rows: Array, g: float) -> void:
	_mode = M_STONE
	for k in cols.size():
		for r in rows.size() - 1:
			var h := (k * 5 + r * 3) % 12
			if h >= HW_SLABS.size():
				continue
			var y: float = g + rows[r] + 1.95
			_wall(_w(cols[k] - 0.95, 0.03), _w(cols[k] + 0.95, 0.03), y, y + 1.7, _b, HW_SLABS[h])


## The roofscape behind the tower (orthophoto of 2025, 3D views h045 and h180): the court's dark
## blue glass roof with its rounded west end, the curved glass roof over the north wing, the
## blank grey walls to the television yard, and the cooling plant along them.
func _hw_back_roof(g: float) -> void:
	var top := g + HW_BACK
	_mode = M_STONE
	_wall(_w(-16.2, -54.5), _w(-16.2, -5.0), g, top - 0.3, -_a, HW_FIRE_WALL)
	_wall(_w(18.8, -54.6), _w(-16.1, -54.6), g, top - 0.3, -_b, HW_FIRE_WALL)
	# The court: walls stay the wings' own; a flat glass roof on a grid, a lift head through it.
	var ct := HW_COURT
	var cm := ct.get_center().x
	var v0 := ct.position.y
	var v1 := v0 + ct.size.y
	_mode = M_GLASS_ROOF
	_cap(_lrect(ct), g + HW_COURT_ROOF, Color("#3f5f86"))
	for k in 9:
		var v := lerpf(v0, v1, (k + 1) / 10.0)
		_lbox(cm, v, ct.size.x * 0.5, 0.07, g + HW_COURT_ROOF - 0.1, g + HW_COURT_ROOF + 0.12, Color("#8b979f"), M_STONE, Color("#a9b3b8"))
	for u: float in [-3.0, 0.0, 3.0]:
		_lbox(cm + u, (v0 + v1) * 0.5, 0.07, ct.size.y * 0.5, g + HW_COURT_ROOF - 0.1, g + HW_COURT_ROOF + 0.15, Color("#8b979f"),
				M_STONE, Color("#a9b3b8"))
	_lbox(0.3, -29.1, 1.6, 1.9, g + HW_COURT_ROOF - 0.1, top + 1.6, Color("#c9ccca"), M_STONE, Color("#8e9496"))
	for su: float in [-1.0, 1.0]:   # the rounded west end's two corners
		var cu := cm + su * ct.size.x * 0.5
		var tri := PackedVector2Array([_w(cu, v0), _w(cu, v0 + 4.6), _w(cu - su * 1.4, v0 + 1.5), _w(cu - su * 4.6, v0)])
		_prism(tri, g + HW_COURT_ROOF - 0.1, top, HW_FIRE_WALL, HW_MEMBRANE, M_STONE, M_STONE)
	# The north wing's curved glass: six flat strips of a low vault, closed ends, light ribs.
	var br := HW_BARREL
	var bu := br.get_center().x
	var half := br.size.x * 0.5
	var b0 := br.position.y
	var b1 := b0 + br.size.y
	var arc: Array[Vector2] = []
	for k in 7:
		var t := PI * k / 6.0
		arc.append(Vector2(bu - cos(t) * half, top + 0.5 + sin(t) * 2.7))
	for k in 6:
		var p := arc[k]
		var q := arc[k + 1]
		var nl := Vector2(p.y - q.y, q.x - p.x).normalized()
		var n := Vector3(_a.x * nl.x, nl.y, _a.y * nl.x)
		var a0 := _w(p.x, b0)
		var a1 := _w(p.x, b1)
		var c0 := _w(q.x, b0)
		var c1 := _w(q.x, b1)
		_mode = M_GLASS_ROOF
		_quad(Vector3(a0.x, p.y, a0.y), Vector3(a1.x, p.y, a1.y), Vector3(c1.x, q.y, c1.y), Vector3(c0.x, q.y, c0.y), n, HW_HALL_GLASS)
		_mode = M_STONE
		for e: Array in [[b0, -_b], [b1, _b]]:
			var m := _w(bu, e[0])
			var l := _w(p.x, e[0])
			var o := _w(q.x, e[0])
			var en: Vector2 = e[1]
			_tri(Vector3(l.x, p.y, l.y), Vector3(o.x, q.y, o.y), Vector3(m.x, top + 0.5, m.y), Vector3(en.x, 0.0, en.y), HW_SHADE,
					Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_lbox(bu, (b0 + b1) * 0.5, half, (b1 - b0) * 0.5, top - 0.1, top + 0.5, HW_SHADE, M_STONE)
	for k in 8:
		var v := lerpf(b0 + 0.2, b1 - 0.2, k / 7.0)
		for j in 6:
			var p := _w(arc[j].x, v)
			var q := _w(arc[j + 1].x, v)
			_beam(Vector3(p.x, arc[j].y + 0.04, p.y), Vector3(q.x, arc[j + 1].y + 0.04, q.y), 0.12, Color("#c3cfd2"))
	# The plant: a row of fan units along the south wall, ducts and boxes on the west range.
	for k in 7:
		_lbox(-13.6, -51.0 + 4.3 * k, 1.35, 1.8, top, top + 1.5, Color("#b4b8b8"), M_STONE, Color("#c6caca"))
		for d: float in [-0.85, 0.85]:
			_prism(_circle(_w(-13.6, -51.0 + 4.3 * k + d), 0.62, 8), top + 1.5, top + 1.68, Color("#8a8f90"), Color("#3b4042"), M_STONE, M_STONE)
	for q: Rect2 in [Rect2(-6.0, -53.0, 5.0, 3.6), Rect2(1.0, -52.6, 3.4, 3.0), Rect2(6.0, -52.8, 6.5, 6.0)]:
		_prism(_lrect(q), top, top + 1.9, Color("#a5aaab"), Color("#8f9596"), M_STONE, M_STONE)
	for k in 6:
		var p := _w(-15.4, -20.5 - 2.6 * k)
		var q := _w(-9.2, -20.5 - 2.6 * k)
		_beam(Vector3(p.x, top + 2.3, p.y), Vector3(q.x, top + 2.3, q.y), 0.16, Color("#6d7375"))
		_beam(Vector3(p.x, top, p.y), Vector3(p.x, top + 2.3, p.y), 0.16, Color("#6d7375"))
	_mode = M_STONE


## A projecting stone cornice round a local rectangle at y: a fascia half out, then the slab
## `out` m proud and `h` tall, a dark shadow line under the slab's lip so it reads from the street.
func _hw_cornice(r: Rect2, y: float, out: float, h: float) -> void:
	var none := Color(0, 0, 0, 0)
	_prism(_lrect(r, out * 0.45), y, y + h * 0.4, HW_SHADE, none, M_STONE)
	_prism(_lrect(r, out), y + h * 0.4, y + h, HW_PIER, HW_FIRE_WALL, M_STONE, M_STONE)
	_prism(_lrect(r, out - 0.05), y + h * 0.4 - 0.18, y + h * 0.4, HW_DARK.lightened(0.2), none, M_STONE)
	_mode = M_STONE


## A floodlight strip (M_LAMP) down a pilaster's face: 0.3 m wide at local `at`, facing `out`.
func _hw_glow_strip(at: Vector2, out: Vector2, y0: float, y1: float, w := 0.3) -> void:
	var keep := _mode
	_mode = M_LAMP + 0.125   # drawn at night only: by day the ribs are bare stone
	var n := _a * out.x + _b * out.y
	var t := Vector2(-n.y, n.x) * w * 0.5
	var c := _w(at.x, at.y)
	# The lamp sits at the rib's foot: almost white there, amber halfway up, caught again under the cornice.
	for k in HW_FADE.size() - 1:
		var f0: float = HW_FADE[k]
		var f1: float = HW_FADE[k + 1]
		var m := (f0 + f1) * 0.5
		var lit := maxf(exp(-m * 3.2), 0.55 * smoothstep(0.86, 1.0, m))
		_wall(c - t, c + t, lerpf(y0, y1, f0), lerpf(y0, y1, f1), n, HW_AMBER.lerp(HW_LAMP, lit))
	_mode = keep


## A small white-over-red flag off a pole at `p`, its top at `y`.
func _hw_flag(p: Vector2, y: float, flen: float) -> void:
	var keep := _mode
	_mode = M_STONE
	var d := _a
	var n := Vector3(_b.x, 0.0, _b.y)
	var q := p + d * flen
	var h := flen * 0.32
	_quad(Vector3(p.x, y, p.y), Vector3(q.x, y, q.y), Vector3(q.x, y - h, q.y), Vector3(p.x, y - h, p.y), n, Color("#f2f2ee"))
	_quad(Vector3(p.x, y - h, p.y), Vector3(q.x, y - h, q.y), Vector3(q.x, y - 2.0 * h, q.y), Vector3(p.x, y - 2.0 * h, p.y), n,
			Color("#c8203a"))
	_mode = keep


## Rows of small windows round the back wings' ring, on every edge that faces the street or the
## hall (an edge against the shaft or a front wing is skipped; over the hall, from its roof up).
func _hw_back_panes(back: PackedVector2Array, rows: Array) -> void:
	var keep := _mode
	kit_night("hotel_late")
	var hidden := [_lrect(HW_SHAFT, 0.5), _lrect(HW_WING_N, 0.5), _lrect(HW_WING_S, 0.5),
			_lrect(Rect2(-19.0, -54.0, 2.8, 38.0)), _lrect(Rect2(-16.0, -57.0, 34.0, 2.4))]   # the two blank walls
	var hall := _lrect(HW_COURT, 0.5)
	var along := 0.0
	for i in back.size():
		var a := back[i]
		var b := back[(i + 1) % back.size()]
		var length := a.distance_to(b)
		var e := (b - a) / length
		var out := _out(back, a, b)
		var probe := (a + b) * 0.5 + out * 1.0
		var skip := false
		for r: PackedVector2Array in hidden:
			if Geometry2D.is_point_in_polygon(probe, r):
				skip = true
		var n := floori((length - 1.0) / 3.2)
		if skip or n < 1:
			along += length
			continue
		var over_hall := Geometry2D.is_point_in_polygon(probe, hall)
		var t0 := (length - n * 3.2) * 0.5 + 1.6
		for k in n:
			var p := a + e * (t0 + k * 3.2) + out * 0.07
			for y0: float in rows:
				if over_hall and y0 < HW_COURT_ROOF:
					continue
				_mode = _lit(along + t0 + k * 3.2, _g + y0)
				_wall(p - e * 0.65, p + e * 0.65, _g + y0, _g + y0 + 1.8, out, HW_GLASS, along + t0 + k * 3.2)
		along += length
	_mode = keep


# --- The hotel wing at Warecka and Plac Powstańców (the reel frame's house 11) ---
# Shape and colours from the 3D view h000 to h315 of 2026-12-22 and street photos: a cream block
# to the south and a taller pinkish one to the north under a dark glass storey, a dark red stair
# bay, a green barrel roof between them, a dark glass foot. Local frame: u east along Warecka from
# the north-west corner, v south.

const WH_O := Vector2(-659.6, -74.2)
const WH_A := Vector2(0.9463, -0.3233)
const WH_LEN := 40.5
const WH_DEEP := 17.0
const WH_CREAM := Color("#e6cfa3")
const WH_PINK := Color("#cdb5a6")
const WH_RED := Color("#8a3a3c")
const WH_GREEN := Color("#6f8f7a")
const WH_DARK := Color("#2b3440")
const WH_GLASS := Color("#3b4856")
const WH_WALL_TOP := 25.0
const WH_GLASS_TOP := 29.3


func _find_warecka_hotel() -> void:
	var outline := _tallest_at(Vector2(-642.0, -70.0))
	if outline.is_empty():
		return
	_add_site("warecka_hotel", [outline, _square(_centre(outline), 0.6)])
	sites[-1]["quiet"] = true


func _build_warecka_hotel(site: Dictionary) -> void:
	var ring := kit_ccw(site["zone"][0])
	_o = WH_O
	_a = WH_A.normalized()
	_b = Vector2(-_a.y, _a.x)
	_g = _ground_under(ring)
	var g := _g
	var foot := g - 0.8
	var top := g + WH_WALL_TOP
	_mode = M_STONE
	# The two long blocks, the lower west end by the square, the green decks.
	_ubox(0.0, WH_LEN, 0.0, 8.2, foot, top, WH_PINK, M_STONE, WH_GREEN)
	_ubox(3.0, WH_LEN + 0.2, 8.2, WH_DEEP, foot, top - 0.4, WH_CREAM, M_STONE, WH_GREEN)
	_ubox(-6.0, 0.0, 2.6, 13.6, foot, g + 26.6, WH_PINK, M_STONE, Color("#8b938f"))
	_ubox(0.0, 3.0, 8.2, 15.0, foot, g + 21.0, WH_PINK.darkened(0.08), M_STONE, WH_GREEN)
	# The dark glass storey over the north block and the strip between the blocks at the east end.
	_ubox(0.3, WH_LEN - 0.3, 0.3, 6.4, top, g + WH_GLASS_TOP, WH_DARK, M_STONE, WH_GREEN.darkened(0.12))
	_ubox(WH_LEN, WH_LEN + 0.35, 6.2, 9.4, g + 4.0, g + WH_GLASS_TOP - 1.4, WH_DARK, M_STONE, WH_GREEN)
	# The barrel: five strips of a low vault along the middle, red gables.
	var arc: Array[Vector2] = []
	for k in 6:
		var t := PI * k / 5.0
		arc.append(Vector2(9.6 - cos(t) * 4.4, top + sin(t) * 5.2))
	for k in 5:
		var p := arc[k]
		var q := arc[k + 1]
		var nl := Vector2(p.y - q.y, q.x - p.x).normalized()
		var n := Vector3(_b.x * nl.x, nl.y, _b.y * nl.x)
		var p0 := _w(5.0, p.x)
		var p1 := _w(26.0, p.x)
		var q0 := _w(5.0, q.x)
		var q1 := _w(26.0, q.x)
		_quad(Vector3(p0.x, p.y, p0.y), Vector3(p1.x, p.y, p1.y), Vector3(q1.x, q.y, q1.y), Vector3(q0.x, q.y, q0.y), n, WH_GREEN)
		for e: Array in [[5.0, -_a], [26.0, _a]]:
			var l := _w(e[0], p.x)
			var o := _w(e[0], q.x)
			var m := _w(e[0], 9.6)
			var en: Vector2 = e[1]
			_tri(Vector3(l.x, p.y, l.y), Vector3(o.x, q.y, o.y), Vector3(m.x, top, m.y), Vector3(en.x, 0.0, en.y), WH_DARK,
					Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_ubox(29.0, 32.0, 1.6, 4.4, g + WH_GLASS_TOP, g + WH_GLASS_TOP + 0.9, Color("#c3c8c6"))
	_ubox(12.0, 15.0, 1.6, 4.4, g + WH_GLASS_TOP, g + WH_GLASS_TOP + 0.7, Color("#a9b0ae"))
	_warecka_hotel_fronts(g)
	_collide(ring)


## The hotel's four sides: rows of square windows, the dark glass foot, the red stair bay.
func _warecka_hotel_fronts(g: float) -> void:
	var at := func(u: float, v: float) -> Vector2:
		var a := WH_A.normalized()
		return WH_O + a * u + Vector2(-a.y, a.x) * v
	var rows: Array = []
	for r in 6:
		rows.append(g + 6.2 + 3.1 * r)
	# North, onto Warecka's car park.
	var width := kit_front(at.call(WH_LEN, 0.0), at.call(0.0, 0.0))
	kit_panes(kit_rhythm(1.0, width - 1.0, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]), rows, 1.45, 1.5, WH_GLASS)
	kit_shop_band(0.6, width - 0.6, g + 0.3, g + 4.6, 3.3, WH_GLASS)
	kit_ledge(0.0, width, g + 4.75, 0.3, WH_DARK, 0.12)
	kit_front(at.call(WH_LEN - 0.3, 0.3), at.call(0.3, 0.3))
	kit_panes(kit_rhythm(0.4, width - 1.0, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]), [g + WH_WALL_TOP + 0.7], 2.7, 2.9, WH_GLASS)
	# South, onto the yard: cream with the red stair bay.
	width = kit_front(at.call(3.0, WH_DEEP), at.call(WH_LEN + 0.2, WH_DEEP))
	_kquad(9.5, 16.0, g + 0.4, g + WH_WALL_TOP - 0.5, 0.03, WH_RED)
	for u: float in [10.9, 14.6]:
		_kquad(u - 0.55, u + 0.55, g + 4.8, g + 23.6, 0.06, WH_GLASS, M_GLASS)
	var cols: Array = [1.8, 4.6, 7.4, 12.75]
	cols.append_array(kit_rhythm(17.0, width - 0.9, [1, 1, 1, 1, 1, 1, 1]))
	kit_panes(cols, rows, 1.3, 1.5, WH_GLASS)
	kit_panes(cols, [g + 1.4], 1.3, 2.0, WH_GLASS)
	# East end: two blank walls and the dark slot with its short balconies.
	kit_front(at.call(WH_LEN + 0.35, 9.4), at.call(WH_LEN + 0.35, 6.2))
	for r in 6:
		_lbox(1.6, 0.45, 1.3, 0.45, g + 6.0 + 3.1 * r, g + 6.2 + 3.1 * r, WH_PINK)
	# West end, onto the square: narrow slots and a glass foot.
	width = kit_front(at.call(-6.0, 2.6), at.call(-6.0, 13.6))
	kit_panes([width * 0.3, width * 0.7], rows, 0.8, 2.0, WH_GLASS)
	kit_shop_band(0.5, width - 0.5, g + 0.3, g + 4.4, 3.3, WH_GLASS)
	_mode = M_STONE


# --- Plac pod Pergolami: the pergola over the car park's two pavilions (photos of September 2026) ---
# Frame: the bank hall's (works.gd NBP_O, NBP_A): u south along the square, v west.

const PP_O := Vector2(-703.2, -225.0)
const PP_A := Vector2(0.32948, 0.94416)
const PP_WHITE := Color("#dcdbd5")
const PP_FRAME := Color("#2c2f33")
const PP_GLASS := Color("#5f7580")
const PP_MESH := Color("#9a9fa2")
const PP_ROOF := Rect2(20.5, 40.6, 47.0, 9.4)   # u, v, along, across
const PP_CLEAR := 3.9   # under the slats
const PP_TOP := 4.7
const PP_PAVILIONS: Array[Rect2] = [Rect2(23.1, 44.6, 14.8, 3.9), Rect2(58.4, 41.4, 6.6, 7.5)]


func _find_powstancow_pergola() -> void:
	var north := _tallest_at(Vector2(-737.1, -180.9))
	var south := _tallest_at(Vector2(-725.0, -152.0))
	if north.is_empty() or south.is_empty():
		return
	_add_site("powstancow_pergola", [north, south])
	sites[-1]["quiet"] = true


func _build_powstancow_pergola(site: Dictionary) -> void:
	_o = PP_O
	_a = PP_A
	_b = Vector2(-_a.y, _a.x)
	_g = _ground_under(site["zone"][0])
	var g := _g
	var r := PP_ROOF
	var u0 := r.position.x
	var u1 := r.end.x
	var v0 := r.position.y
	var v1 := r.end.y
	_mode = M_STONE
	# The glass pavilions: dark frames, perforated metal on the ends, a solid lid under the slats.
	for p: Rect2 in PP_PAVILIONS:
		var ring := _lrect(p)
		_prism(ring, g - 0.4, g + PP_CLEAR, PP_FRAME, PP_WHITE, M_STONE, M_STONE)
		_collide(ring)
		for side: float in [-1.0, 1.0]:
			var v := p.end.y if side > 0.0 else p.position.y
			var n := maxi(3, roundi(p.size.x / 1.9))
			for k in n:
				var a := p.position.x + 0.15 + (p.size.x - 0.3) * k / n
				var b := a + (p.size.x - 0.3) / n - 0.14
				_mode = M_PAVILION if (k + (1 if side > 0.0 else 0)) % 4 != 3 else M_STONE
				_wall(_w(a, v + side * 0.05), _w(b, v + side * 0.05), g + 0.15, g + PP_CLEAR - 0.45, _b * side,
						PP_GLASS if _mode == M_PAVILION else PP_MESH)
		_mode = M_STONE
		for side: float in [-1.0, 1.0]:
			var u := p.end.x if side > 0.0 else p.position.x
			_wall(_w(u + side * 0.05, p.position.y + 0.2), _w(u + side * 0.05, p.end.y - 0.2), g + 0.15, g + PP_CLEAR - 0.3,
					_a * side, PP_MESH)
	# The roof: a white fascia all round and close fins across it, one every 0.8 m.
	_ubox(u0, u1, v0 - 0.16, v0, g + PP_CLEAR + 0.05, g + PP_TOP, PP_WHITE)
	_ubox(u0, u1, v1, v1 + 0.16, g + PP_CLEAR + 0.05, g + PP_TOP, PP_WHITE)
	_ubox(u0 - 0.16, u0, v0 - 0.16, v1 + 0.16, g + PP_CLEAR + 0.05, g + PP_TOP, PP_WHITE)
	_ubox(u1, u1 + 0.16, v0 - 0.16, v1 + 0.16, g + PP_CLEAR + 0.05, g + PP_TOP, PP_WHITE)
	var fins := floori(r.size.x / 0.8)
	for k in fins:
		var u := u0 + (k + 0.5) * r.size.x / fins
		_ubox(u - 0.14, u + 0.14, v0, v1, g + PP_CLEAR + 0.2, g + PP_TOP - 0.08, PP_WHITE)
	# Slim white legs in pairs, spread like a V.
	for u: float in [21.6, 30.0, 41.0, 47.5, 54.0, 66.6]:
		for v: float in [v0 + 0.3, v1 - 0.3]:
			for side: float in [-1.0, 1.0]:
				var foot := _w(u + side * 0.13, v)
				var head := _w(u + side * 0.8, v)
				_beam(Vector3(foot.x, g, foot.y), Vector3(head.x, g + PP_CLEAR + 0.1, head.y), 0.17, PP_WHITE)
			_collide(_lrect(Rect2(u - 0.4, v - 0.12, 0.8, 0.24)))
	# The row of upright fins along the car park's drive, and the green climbing them.
	for k in 31:
		var u := 29.2 + k
		_ubox(u - 0.07, u + 0.07, 38.2, 38.75, g - 0.3, g + 2.7, PP_WHITE)
	_collide(_lrect(Rect2(29.1, 38.2, 30.2, 0.55)))   # no car gets between them
	for k in 7:
		var u := 31.0 + 4.3 * k
		_ubox(u, u + 1.3, 38.3, 38.65, g, g + 1.5 + 0.35 * (k % 3), Color("#5f8a47") if k % 2 == 0 else Color("#7b9a4e"))
	_mode = M_STONE


# --- The car park's south pavilion: stairs and lift in a glass box (Street View of May 2026) ---
# Frame: u along its south wall from the road (east) corner, v north into the house.

const CP_AT := Vector2(-697.9, -74.0)
const CP_PLINTH := Color("#a9a7a1")
const CP_FRAME := Color("#25282b")
const CP_CONCRETE := Color("#8fa39d")
const CP_JOINT := Color("#6d7370")
const CP_ROOF := Color("#c3c4c2")
const CP_GREEN := Color("#5c7672")
const CP_LIGHT := Color("#fff1d6")
const CP_TOP := 3.7


func _find_powstancow_pavilion() -> void:
	var ring := _tallest_at(CP_AT)
	if ring.size() != 4:
		return
	_add_site("powstancow_pavilion", [ring])
	sites[-1]["quiet"] = true


## Clear glass is drawn as what stands behind it: slim black posts on the wall line, the lit concrete
## stair core just inside, a light under the thin roof slab, and the frosted glass box over the slab.
## Bikes and scooters stand along its south side, as in the photos.
func _build_powstancow_pavilion(site: Dictionary) -> void:
	var ring := kit_ccw(site["zone"][0])
	_g = _ground_under(ring)
	var g := _g
	var top := g + CP_TOP
	var none := Color(0, 0, 0, 0)
	_mode = M_STONE
	_prism(ring, g - 0.5, g + 0.3, CP_PLINTH, CP_PLINTH, M_STONE, M_STONE_LIT)
	_prism(_grown(ring, -1.0), g + 0.3, top, CP_CONCRETE, none, M_STONE_LIT)
	_prism(_grown(ring, 0.28), top, top + 0.3, CP_ROOF, CP_ROOF, M_STONE_LIT, M_STONE)
	var box := _grown(ring, -0.75)
	_prism(box, top + 0.3, top + 1.35, CP_GREEN, CP_ROOF, M_STONE_LIT, M_STONE)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var width := kit_front_out(a, b, out)
		_kquad(0.7, width - 0.7, top - 0.2, top - 0.08, -0.6, CP_LIGHT, M_LAMP)
		_kquad(0.0, width, top - 0.08, top, 0.02, CP_FRAME)
		_kquad(0.0, width, g + 0.3, g + 0.42, 0.02, CP_FRAME)
		var n := maxi(3, roundi(width / 1.15))
		for k in n + 1:
			var u := clampf(width * k / n, 0.05, width - 0.05)
			_kbox(u - 0.045, u + 0.045, -0.12, 0.02, g + 0.3, top, CP_FRAME)
			if k < n:   # the concrete's joints, half a pane off the posts
				var j := width * (k + 0.5) / n
				_kquad(j - 0.02, j + 0.02, g + 0.3, top - 0.25, -0.97, CP_JOINT)
		_kquad(1.0, width - 1.0, g + 2.0, g + 2.04, -0.97, CP_JOINT)
		if out.dot(Vector2(0.94, -0.33)) > 0.9:
			# The doors to the street: a low black transom over two leaves, darker stairs behind.
			_kquad(width * 0.5 - 1.15, width * 0.5 + 1.15, g + 0.3, g + 2.5, -0.9, Color("#4c4f4e"))
			_kbox(width * 0.5 - 1.2, width * 0.5 + 1.2, -0.1, 0.03, g + 2.5, g + 2.62, CP_FRAME)
		if out.dot(Vector2(0.33, 0.94)) > 0.9:
			# The stairs' rail and the lift's dark door behind the glass, and somebody waiting for the lift.
			_kquad(width * 0.62, width * 0.62 + 1.1, g + 0.3, g + 2.5, -0.95, Color("#3c4644"))
			_cp_waiting(width * 0.62 - 0.7, -0.55)
			_cp_racks(width)
	_collide(ring)
	_mode = M_STONE


## A person in a dark coat, seen through the glass: legs, coat, head.
func _cp_waiting(u: float, v: float) -> void:
	var y := _g + 0.3
	_kbox(u - 0.16, u + 0.16, v - 0.1, v + 0.1, y, y + 0.75, Color("#23262d"))
	_kbox(u - 0.22, u + 0.22, v - 0.13, v + 0.13, y + 0.75, y + 1.45, Color("#5a2f36"))
	_kbox(u - 0.1, u + 0.1, v - 0.1, v + 0.1, y + 1.5, y + 1.74, Color("#c99a7c"))


## The row of low black posts along the pavilion's south side, with two bikes and two scooters.
func _cp_racks(width: float) -> void:
	var g := _g
	# One solid from the wall to the far side of the bikes, so no car ends up between posts and glass.
	_collide(PackedVector2Array([_w(0.3, 0.0), _w(0.3, 2.1), _w(width - 0.3, 2.1), _w(width - 0.3, 0.0)]))
	for k in 8:
		var u := 0.4 + (width - 0.8) * k / 7.0
		_kbox(u - 0.04, u + 0.04, 1.5, 1.58, g - 0.1, g + 0.95, CP_FRAME)
	for q: Array in [[1.0, Color("#2f6f8f")], [3.2, Color("#b8452f")]]:
		var u: float = q[0]
		for w: float in [0.0, 1.05]:
			_disc_ring(u + w, g + 0.36, 0.34, 1.85)
		var at := func(du: float, y: float) -> Vector3:
			var p := _w(u + du, 1.85)
			return Vector3(p.x, g + y, p.y)
		for bar: Array in [[0.0, 0.36, 0.3, 0.86], [0.3, 0.86, 0.45, 0.36], [0.45, 0.36, 0.0, 0.36], [0.3, 0.8, 0.88, 0.86],
				[0.45, 0.36, 0.88, 0.86], [0.84, 1.02, 1.05, 0.36], [0.28, 0.9, 0.26, 0.98]]:
			_beam(at.call(bar[0], bar[1]), at.call(bar[2], bar[3]), 0.035, q[1])
		_kbox(u + 0.14, u + 0.4, 1.79, 1.91, g + 0.96, g + 1.02, CP_FRAME)
		_kbox(u + 0.8, u + 0.88, 1.6, 2.1, g + 1.0, g + 1.05, CP_FRAME)
	for u: float in [5.4, 6.6]:
		_kbox(u, u + 0.95, 1.8, 1.94, g + 0.1, g + 0.18, Color("#3fae7a"))
		_kbox(u + 0.9, u + 0.96, 1.84, 1.9, g + 0.1, g + 1.12, CP_FRAME)
		_kbox(u + 0.9, u + 0.96, 1.62, 2.12, g + 1.1, g + 1.15, CP_FRAME)
		for w: float in [0.02, 0.98]:
			_disc_front(u + w, g + 0.11, 0.11, 1.95, CP_FRAME, M_STONE)


## A bike wheel: eight short dark bars round a hub at (u, y), `v` out of the front.
func _disc_ring(u: float, y: float, r: float, v: float) -> void:
	for k in 8:
		var a := TAU * k / 8.0
		var b := TAU * (k + 1) / 8.0
		var p := _w(u + cos(a) * r, v)
		var q := _w(u + cos(b) * r, v)
		_beam(Vector3(p.x, y + sin(a) * r, p.y), Vector3(q.x, y + sin(b) * r, q.y), 0.035, CP_FRAME)


# --- Świętokrzyska 14 (the brown house over the white arcade, north of the square) ---
# Street View of April and May 2026 and the 3D view h000 to h270 of 2026-12-23: eleven bays over a
# white arcade, a white storey behind a long balcony, five storeys of brown tiles with white ones
# scattered between, small attic windows, masts and a lit board on the flat roof.

const S14_BODY: Array[Vector2] = [Vector2(-785.4, -246.8), Vector2(-742.3, -260.4), Vector2(-742.9, -265.0),
	Vector2(-744.6, -277.9), Vector2(-760.6, -273.3), Vector2(-758.5, -266.1), Vector2(-775.6, -260.8),
	Vector2(-778.0, -268.0), Vector2(-790.8, -263.7), Vector2(-786.8, -251.3)]
const S14_RUN := Vector2(-766.5, -264.3)   # its LoD2 building's middle, in the yard's notch
const S14_BROWN := Color("#a85c45")
const S14_FLECK := Color("#e3d6c6")
const S14_WHITE := Color("#e9e4d8")
const S14_CREAM := Color("#e2d2ab")
const S14_FRAME := Color("#eeebe4")
const S14_GLASS := Color("#4f5f6c")
const S14_ROOF := Color("#4b4d50")
const S14_ARCADE := 6.0   # under the arcade's ceiling
const S14_FLOOR := 7.1    # the long balcony
const S14_TILES := 10.7   # where the brown tiles start
const S14_TOP := 28.0
const S14_DEEP := 4.4     # the arcade's walk


func _find_swietokrzyska14() -> void:
	if _tallest_at(Vector2(-785.5, -259.0)).is_empty():
		return
	_add_site("swietokrzyska14", [PackedVector2Array(S14_BODY), _square(S14_RUN, 0.6)])
	sites[-1]["quiet"] = true


func _build_swietokrzyska14(_site: Dictionary) -> void:
	var ring := kit_ccw(PackedVector2Array(S14_BODY))
	_g = _ground_under(ring)
	var g := _g
	var top := g + S14_TOP
	_mode = M_STONE
	# The street lamps' light on the walls, brightest over the arcade.
	kit_flood(FLOOD_SOFT)
	# The body over the arcade, the white storey and the tiles; the ground floor set back behind the walk.
	_prism(ring, g + S14_ARCADE, g + S14_TILES, S14_WHITE, Color(0, 0, 0, 0))
	_prism(ring, g + S14_TILES, top, S14_BROWN, S14_ROOF)
	_parapet(ring, top, 0.45, S14_WHITE)
	var width := kit_front(S14_BODY[0], S14_BODY[1])
	var foot := PackedVector2Array([_w(0.0, -S14_DEEP), _w(width, -S14_DEEP)])
	for k in range(3, S14_BODY.size() - 1):
		foot.append(S14_BODY[k])
	_prism(kit_ccw(foot), g - 0.6, g + S14_ARCADE, S14_CREAM, Color(0, 0, 0, 0))
	_collide(foot)
	_s14_arcade(width)
	_s14_tiles(width, 11, true)
	# The end towards Mazowiecka: the same tiles, one column of windows to the arcade's depth and two behind.
	var side := kit_front(S14_BODY[1], S14_BODY[2])
	side = kit_front(S14_BODY[2], S14_BODY[3])
	_s14_tiles(side, 4, false)
	kit_shop_band(0.6, side - 0.6, g + 0.5, g + 4.6, 3.0, S14_GLASS, 0.6)
	# The west end and the yard (3D view, looking east and south): the same tiles, three columns each.
	for e: Array in [[8, 9, 3], [7, 8, 3], [5, 6, 4], [3, 4, 4]]:
		var a := S14_BODY[e[0]]
		var b := S14_BODY[e[1]]
		_s14_tiles(kit_front_out(a, b, _out(PackedVector2Array(S14_BODY), a, b)), e[2], false)
	_flood = false
	_s14_roof(width)
	_mode = M_STONE


## The arcade along Świętokrzyska: twelve square white columns, lit shops deep in the walk, the two
## doors under round windows, and the long balcony over it.
func _s14_arcade(width: float) -> void:
	var g := _g
	kit_front(S14_BODY[0], S14_BODY[1])
	var bay := (width - 1.0) / 11.0
	for k in 12:
		_kbox(bay * k + 0.05, bay * k + 0.95, -0.94, -0.04, g - 0.4, g + S14_ARCADE, S14_WHITE)
		_collide(PackedVector2Array([_w(bay * k + 0.05, -0.94), _w(bay * k + 0.05, -0.04), _w(bay * k + 0.95, -0.04), _w(bay * k + 0.95, -0.94)]))
	_kquad(0.0, width, g + S14_ARCADE - 0.55, g + S14_ARCADE, 0.01, S14_WHITE)
	# The walk's back wall, washed by the lamps under the ceiling.
	_kquad(0.2, width - 0.2, g + 0.05, g + S14_ARCADE, -S14_DEEP + 0.03, S14_CREAM, M_STONE_LIT)
	for k in 11:
		var u := 0.5 + bay * (k + 0.5)
		if k in [2, 7]:
			_kquad(u - 0.75, u + 0.75, g + 0.1, g + 2.7, -S14_DEEP + 0.08, Color("#4a3a2f"))
			_disc_front(u, g + 4.3, 0.75, -S14_DEEP + 0.08, S14_GLASS, M_PAVILION + 0.875)
		else:
			_kquad(u - 1.65, u + 1.65, g + 0.2, g + 5.0, -S14_DEEP + 0.06, Color("#2f3133"))
			_kquad(u - 1.55, u + 1.55, g + 0.35, g + 4.85, -S14_DEEP + 0.1, S14_GLASS,
					M_PAVILION + (0.90625 if k % 3 != 1 else 0.9375))
		_kquad(u - 0.35, u + 0.35, g + 5.45, g + 5.75, -1.6, Color("#ffe2b0"), M_LAMP)
	# The balcony: a slab 0.9 m out along the whole front, a rail of slim bars.
	_kbox(-0.1, width + 0.1, 0.0, 0.9, g + S14_FLOOR - 0.35, g + S14_FLOOR - 0.12, S14_WHITE)
	for u0: float in [0.4, width * 0.5 + 0.3]:
		var u1 := u0 + width * 0.5 - 0.7
		_kbox(u0, u1, 0.82, 0.86, g + S14_FLOOR + 0.78, g + S14_FLOOR + 0.84, Color("#6d6f6c"))
		var n := floori((u1 - u0) / 0.9)
		for k in n + 1:
			var u := lerpf(u0, u1, float(k) / n)
			_kquad(u - 0.02, u + 0.02, g + S14_FLOOR - 0.12, g + S14_FLOOR + 0.8, 0.84, Color("#6d6f6c"))


## A flat eight-sided disc on the current front, `v` out of its line.
func _disc_front(u: float, y: float, r: float, v: float, col: Color, mode: float) -> void:
	var keep := _mode
	_mode = mode
	var n := Vector3(_b.x, 0.0, _b.y)
	var m := _w(u, v)
	for k in 8:
		var a := TAU * k / 8.0
		var b := TAU * (k + 1) / 8.0
		var p := _w(u + cos(a) * r, v)
		var q := _w(u + cos(b) * r, v)
		_tri(Vector3(m.x, y, m.y), Vector3(p.x, y + sin(a) * r, p.y), Vector3(q.x, y + sin(b) * r, q.y), n, col,
				Vector2(0.5, 2.0), Vector2(0.5, 2.0), Vector2(0.5, 2.0), 4.0)
	_mode = keep


## The white storey's and the tiled storeys' windows, and the white tiles scattered between them.
func _s14_tiles(width: float, bays: int, attic: bool) -> void:
	var g := _g
	var cols := _spread(0.5, width - 0.5, bays)
	kit_night("flats_late")
	kit_casements(cols, [g + S14_FLOOR + 0.5], 2.2, 1.05, S14_FRAME, S14_GLASS, Bars.MULLION, false)
	kit_casements(cols, [g + 11.5], 2.5, 0.8, S14_FRAME, S14_GLASS, Bars.MULLION, false)
	kit_casements(cols, [g + 15.75, g + 19.15, g + 22.35], 1.9, 0.8, S14_FRAME, S14_GLASS, Bars.MULLION)
	if attic:
		for k in range(1, bays, 2):
			kit_casement((cols[k] + 0.0), g + 26.6, 0.75, 0.38, S14_FRAME, S14_GLASS, Bars.MULLION, false)
	kit_ledge(0.0, width, g + S14_TILES - 0.25, 0.25, S14_WHITE, 0.1)
	var step := 1.55
	for r in 13:
		var y := g + S14_TILES + 0.75 + 1.28 * r
		for k in floori(width / step):
			var u := (k + (0.25 if r % 2 == 0 else 0.75)) * step + 0.12 * sin(k * 5.1 + r * 3.7)
			var clear := u > 0.3 and u < width - 0.3
			for c: float in cols:
				if absf(u - c) < 1.1:
					for w: Vector2 in [Vector2(11.3, 14.2), Vector2(15.5, 17.8), Vector2(18.9, 21.2), Vector2(22.1, 24.4), Vector2(26.4, 27.5)]:
						if y - g > w.x and y - g < w.y:
							clear = false
			if clear:
				_kquad(u - 0.2, u + 0.2, y, y + 0.16, 0.03, S14_FLECK)


## The roof: phone masts along the front edge and the advertising board over the east bays, lit.
func _s14_roof(width: float) -> void:
	var top := _g + S14_TOP + 0.45
	kit_front(S14_BODY[0], S14_BODY[1])
	for m: Vector3 in [Vector3(1.2, -1.0, 4.4), Vector3(9.6, -1.2, 4.6), Vector3(12.0, -2.4, 3.0), Vector3(15.6, -1.4, 3.6),
			Vector3(22.8, -1.2, 4.2), Vector3(41.8, -1.6, 4.4)]:
		var p := _w(m.x, m.y)
		_beam(Vector3(p.x, top - 0.4, p.y), Vector3(p.x, top + m.z, p.y), 0.12, Color("#b9bcbd"))
		_lbox(m.x, m.y + 0.16, 0.17, 0.1, top + m.z - 1.9, top + m.z, Color("#e4e6e6"))
	var u0 := 29.2
	var u1 := 39.4
	var y0 := top + 0.5
	var y1 := top + 3.6
	_kbox(u0 - 0.12, u1 + 0.12, -1.75, -1.5, y0 - 0.12, y1 + 0.12, Color("#3a3d40"))
	_kquad(u0, u1, y0, y1, -1.47, Color("#8f8470"), M_LAMP)
	for u: float in [u0 + 0.8, u1 - 0.8]:
		_kbox(u - 0.08, u + 0.08, -2.2, -1.75, top - 0.4, y1, Color("#6d7072"))
	var k := (u1 - u0) * 0.8 / Neon.length_of("KEBAB FM 87,3")
	var at := _w((u0 + u1) * 0.5, -1.4)
	signs.append(["KEBAB FM 87,3", Vector3(at.x, (y0 + y1) * 0.5, at.y), Vector3(_b.x, 0.0, _b.y), k, Color(0.62, 0.08, 0.3)])
