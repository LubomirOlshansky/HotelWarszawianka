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
const HW_BASE_TOP := 8.6     # the ground floor (5 m) and the low base storey
const HW_STOREY := 3.8
const HW_ROWS := 12          # the shaft's storeys over the base
const HW_CORNICE := 54.2     # HW_BASE_TOP + 12 storeys
const HW_CROWN_TOP := 66.2
const HW_BACK := 25.0
const HW_STONE := Color("#ddcfb2")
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
const HW_GLOW := Color("#dcc59a")    # the pilasters' and cornices' floodlight strips (M_LAMP)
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
	_mode = M_GLASS
	var n := _b * out if not side else _a * out
	for c: float in cols:
		for y0: float in rows:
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
	_hw_panes(false, 0.0, 1.0, front_cols, [5.7], 1.3, 1.6, HW_GLASS)   # the base storey's small row
	_hw_panes(false, vb, -1.0, front_cols, high, 1.4, 1.8, HW_GLASS)
	# The two sides are stone, not windows: close fins from the wings' roofs to the cornice, one
	# column of windows on the north side, none on the south (3D view h180 and h270, photo 8).
	_hw_panes(true, u1, 1.0, [vb + s.size.y * 2.5 / 7.0], high, 1.2, 1.8, HW_GLASS)
	# The shaft.
	_prism(_lrect(s), g - 0.6, g + HW_CORNICE, HW_STONE, none, M_STONE)
	# The eight front pilasters (0.6 m wide, 0.3 m proud), base to cornice, each with a floodlight
	# strip down its face; the doubled strips at the corners on the sides.
	var pitch := s.size.x / 7.0
	for k in 8:
		var u := u0 + pitch * k
		_lbox(u, 0.2, 0.45, 0.2, g + HW_BASE_TOP - 3.6, g + HW_CORNICE, HW_PIER, M_STONE, HW_PIER)
		_hw_glow_strip(Vector2(u, 0.42), Vector2(0.0, 1.0), g + HW_BASE_TOP, g + HW_CORNICE - 0.4)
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
	_prism(_lrect(c), g + cy, g + HW_CROWN_TOP, HW_STONE, none, M_STONE)
	var cf := c.position.y + c.size.y
	for k in 6:
		var u := c.position.x + c.size.x * k / 5.0
		_lbox(u, cf + 0.12, 0.28, 0.12, g + cy, g + HW_CROWN_TOP, HW_PIER, M_STONE, HW_PIER)
		_hw_glow_strip(Vector2(u, cf + 0.31), Vector2(0.0, 1.0), g + cy + 0.3, g + HW_CROWN_TOP - 0.3)
	_hw_cornice(c, g + HW_CROWN_TOP, 1.1, 1.2)
	_prism(_lrect(c, 1.18), g + HW_CROWN_TOP + 0.95, g + HW_CROWN_TOP + 1.15, HW_GLOW, none, M_LAMP)
	_mode = M_STONE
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
	var fu0 := HW_WING_S.position.x
	var fu1 := HW_WING_N.position.x + HW_WING_N.size.x
	var fv := 1.0
	_lbox((fu0 + fu1) * 0.5, fv * 0.5 - 0.05, (fu1 - fu0) * 0.5 + 0.15, fv * 0.5 + 0.05, g - 0.6, g + 0.9,
			Color("#b9b09f"), M_STONE, Color("#c4bba9"))
	for side: Array in [[fu0, -10.5], [11.2, fu1]]:
		# The ground floor's stone face over each wing up to the string course, flush with the
		# portal's frame, and the course itself, both carried across the joint into the shaft.
		var su0: float = side[0]
		var su1: float = side[1]
		_lbox((su0 + su1) * 0.5, fv * 0.5, (su1 - su0) * 0.5 + 0.6, fv * 0.5, g + 0.9, g + 5.2, HW_PIER, M_STONE, HW_SHADE)
	_lbox((fu0 + fu1) * 0.5, fv * 0.5 + 0.1, (fu1 - fu0) * 0.5 + 0.2, fv * 0.5 + 0.1, g + 5.2, g + 5.65, HW_SHADE,
			M_STONE, HW_SHADE.darkened(0.05))
	for w: Rect2 in [HW_WING_N, HW_WING_S]:
		var outer := w.position.x + w.size.x - 1.6 if w.position.x > 0.0 else w.position.x + 1.6
		var wf := w.position.y + w.size.y
		var tall := []
		for k in 4:
			tall.append(HW_BASE_TOP + 0.6 + HW_STOREY * k)
		_hw_panes(false, wf, 1.0, [outer], tall, 1.1, 2.6, HW_GLASS)
		_hw_panes(false, 1.0, 1.0, [outer], [1.4], 1.6, 3.0, HW_GLASS)   # on the base's stone face
		_prism(_lrect(w), g - 0.6, g + HW_BACK, HW_STONE, HW_MEMBRANE, M_STONE, M_STONE)
		_prism(_lrect(w, 0.35), g + HW_BACK - 0.7, g + HW_BACK, HW_PIER, none, M_STONE)
		_parapet(_lrect(w, 0.35), g + HW_BACK, 0.45, HW_SHADE)
	# The portal: a stone frame proud of the base with three openings, each in a darker reveal,
	# under a projecting cornice slab with its shadow line, WARSZAWA cut over it, a copper door
	# either side, the shop-tall ground-floor windows beyond (F's look check: refine the portal).
	var pf := 1.3
	_mode = M_STONE
	for op: Vector3 in [Vector3(0.4, 1.6, 4.2), Vector3(-3.0, 0.8, 3.5), Vector3(3.8, 0.8, 3.5)]:
		_wall(_w(op.x - op.y - 0.25, pf + 0.03), _w(op.x + op.y + 0.25, pf + 0.03), g, g + op.z + 0.25, _b, HW_SHADE.darkened(0.25))
		_wall(_w(op.x - op.y, pf + 0.07), _w(op.x + op.y, pf + 0.07), g, g + op.z, _b, HW_DARK)
	_lbox(0.4, pf * 0.5, 4.7, pf * 0.5, g - 0.6, g + 5.0, HW_PIER, M_STONE, HW_SHADE)
	_lbox(0.4, pf * 0.5 + 0.25, 5.1, pf * 0.5 + 0.25, g + 5.0, g + 5.5, HW_PIER, M_STONE, HW_SHADE)
	_wall(_w(-4.7, pf + 0.52), _w(5.5, pf + 0.52), g + 4.86, g + 5.0, _b, HW_DARK.lightened(0.15))
	# F's photos (2026-11-08): the end doors are tall copper-framed panels (about 2.3 m wide and 5 m
	# high, the 2018 restoration) around a dark glass door with a bronze handle, and the centre
	# opening holds a slim copper door with a lit slit.
	for d: float in [-6.6, 7.6]:
		_wall(_w(d - 1.15, 0.08), _w(d + 1.15, 0.08), g, g + 5.0, _b, HW_COPPER)
		_wall(_w(d - 0.7, 0.14), _w(d + 0.7, 0.14), g, g + 3.4, _b, HW_DARK)
		_wall(_w(d - 0.05, 0.17), _w(d + 0.05, 0.17), g + 0.9, g + 2.1, _b, HW_COPPER.lightened(0.3))
	_wall(_w(-0.2, pf + 0.1), _w(1.0, pf + 0.1), g, g + 3.9, _b, HW_COPPER)
	_mode = M_LAMP
	_wall(_w(0.3, pf + 0.13), _w(0.5, pf + 0.13), g + 0.6, g + 3.4, _b, HW_GLOW)
	_mode = M_STONE
	_hw_panes(false, 0.0, 1.0, [-8.9, 9.7], [0.9], 1.8, 3.4, HW_GLASS)
	var scale := 0.42 / (Neon.ROW_H * Neon.PIXEL)
	var mid := _w(0.4, pf + 0.1)
	signs.append(["WARSZAWA", Vector3(mid.x, g + 4.55, mid.y), Vector3(_b.x, 0.0, _b.y), scale, HW_LETTERS])
	# A granite step before the portal and three flagpoles on the square, north of it.
	_lbox(0.4, pf + 1.2, 6.0, 1.2, g - 0.3, g + 0.14, Color("#bdb6a8"), M_STONE, Color("#c9c2b3"))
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
	_collide(ring)


## A side's fins between v0 and v1 on the face at u = `uf`: each a wide low step with a narrow
## rib on it, and sorted stone slabs, a storey tall, in the panels between them.
func _hw_fins(uf: float, side: float, v0: float, v1: float, bays: int, y0: float, y1: float) -> void:
	var pitch := (v1 - v0) / bays
	for k in bays + 1:
		var v := v0 + pitch * k
		_lbox(uf + side * 0.08, v, 0.08, 0.52, y0, y1, HW_PIER, M_STONE, HW_PIER)
		_lbox(uf + side * 0.2, v, 0.2, 0.24, y0, y1, HW_PIER, M_STONE, HW_PIER)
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
func _hw_glow_strip(at: Vector2, out: Vector2, y0: float, y1: float) -> void:
	var keep := _mode
	_mode = M_LAMP
	var n := _a * out.x + _b * out.y
	var t := Vector2(-n.y, n.x)
	var c := _w(at.x, at.y)
	_wall(c - t * 0.15, c + t * 0.15, y0, y1, n, HW_GLOW)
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
	_mode = M_GLASS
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
