extends "res://scripts/landmarks/wiecha_swieta.gd"
## Powiśle, second part (F, 2026-11-20): Teatr Ateneum and Lipowa 1A. One link of landmarks.gd's
## base chain (TD-10): it may use this file, common.gd and the facade kit, never another area.
##
## Teatr Ateneum (Jaracza 2; spec docs/landmarks/specs/ateneum.md, F's four photos X-Ateneum): the
## theatre's grey house between Jaracza and the embankment, a flat block of the 20.8 m the map
## gives it with one free front, the one on Jaracza. The portico, the arched band and the big
## ATENEUM letters are tamka.gd's (`_ateneum`, 2026-11-09); here is the house they stand on:
## warm grey plaster over a pale blue-grey plinth, a tall ground floor with a framed window each
## side of the portico, a round window each side over it, three upper floors of framed windows
## on five axes, a pale cornice and a parapet, a stage house behind on the roof.
##
## Lipowa 1A (F's screenshot and the Lipowa photos, spec docs/landmarks/specs/lipowa1a.md): the
## seven-storey house across Lipowa from the University Library's glass vault and the law faculty:
## three floors of white plaster with small windows, four floors of dark glass behind balcony slabs
## between teal fins, a teal rim, and a planted roof terrace with plant boxes and a glass pavilion.

# --- Teatr Ateneum -----------------------------------------------------------------------

## The block's footprint (F's aerial and photos, 2026-11-21): the long Wybrzeże wing and the Jaracza
## wing joined by the rounded corner at the junction. The map has them as a 47.2 m "hotel" strip
## (wrong: the whole block is about 23 m) and a 20.8 m house; both are replaced by this ring. The
## corner is an arc from ATE_C0 (end of the Wybrzeże face) to ATE_C1 (start of the Jaracza face)
## bulging ATE_SAG metres out.
const ATE_AT := Vector2(581.0, -382.0)
const ATE_C0 := Vector2(598.1, -403.3)
const ATE_C1 := Vector2(592.1, -386.2)
const ATE_SAG := 3.0
const ATE_ARC := 5
const ATE_CORNICE := 19.9
const ATE_TOP := 23.0
const ATE_PINK := Color("#d9b8a4")
const ATE_TAUPE := Color("#b5a58b")
const ATE_WHITE := Color("#e6e2d6")
const ATE_RED := Color("#b3503f")
const ATE_STONE := Color("#78736d")
const ATE_ROOF := Color("#6e7072")
const ATE_PLINTH := Color("#8d8a84")
## The wall colour the far skyline sees (landmarks.gd).
const ATE_WALL := ATE_PINK


func _ate_ring() -> PackedVector2Array:
	var r := PackedVector2Array([Vector2(555.2, -456.5), Vector2(559.7, -451.0), Vector2(579.2, -426.8),
			Vector2(593.8, -408.7), ATE_C0])
	var m := (ATE_C0 + ATE_C1) * 0.5
	var d := (ATE_C1 - ATE_C0).normalized()
	var out := Vector2(-d.y, d.x)
	if out.dot(Vector2(1.0, 0.0)) < 0.0:
		out = -out
	var chord := ATE_C0.distance_to(ATE_C1)
	var rad := (chord * chord * 0.25 + ATE_SAG * ATE_SAG) / (2.0 * ATE_SAG)
	var c := m - out * (rad - ATE_SAG)
	var a0 := (ATE_C0 - c).angle()
	var delta := wrapf((ATE_C1 - c).angle() - a0, -PI, PI)
	for k in range(1, ATE_ARC):
		r.append(c + Vector2.from_angle(a0 + delta * float(k) / ATE_ARC) * rad)
	r.append_array(PackedVector2Array([ATE_C1, Vector2(579.9, -370.5), Vector2(571.2, -377.5),
			Vector2(581.9, -394.1), Vector2(584.4, -397.3), Vector2(587.0, -400.6), Vector2(585.8, -402.1),
			Vector2(571.1, -420.6), Vector2(556.3, -438.8), Vector2(551.8, -444.5), Vector2(548.7, -448.2)]))
	return r


func _find_ateneum() -> void:
	var ring := _ate_ring()
	_add_site("ateneum", [_largest(Geometry2D.offset_polygon(ring, 0.5, Geometry2D.JOIN_MITER))])
	if not sites.is_empty() and sites[-1]["key"] == "ateneum":
		sites[-1]["ring"] = ring
		sites[-1]["raw"] = ring


## Frames the edge a-b so that u runs along it and +v points out of the building.
func _ate_frame(ring: PackedVector2Array, a: Vector2, b: Vector2) -> float:
	var out := _out(ring, a, b)
	var left := Vector2(-(b - a).y, (b - a).x).normalized()
	if left.dot(out) > 0.0:
		return kit_front(a, b)
	return kit_front(b, a)


func _build_ateneum(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	_g = _ground_under(ring)
	var g := _g
	_mode = M_STONE
	_prism(ring, g - 1.5, g + ATE_CORNICE, ATE_PINK, ATE_ROOF, M_STONE, M_STONE)
	# the set-back attic: a red band under a white one, a roof deck inside
	for q: PackedVector2Array in Geometry2D.offset_polygon(ring, -1.6, Geometry2D.JOIN_MITER):
		if q.size() >= 3 and not Geometry2D.is_polygon_clockwise(q):
			_prism(q, g + ATE_CORNICE, g + ATE_TOP - 0.7, ATE_RED, ATE_ROOF, M_STONE, M_STONE)
			_prism(q, g + ATE_TOP - 0.7, g + ATE_TOP, ATE_WHITE, ATE_ROOF, M_STONE, M_STONE)
	var n := ring.size()
	var arc_from := 4
	for i in n:
		var a := ring[i]
		var b := ring[(i + 1) % n]
		var length := a.distance_to(b)
		if length < 4.0:
			continue
		var on_arc := i >= arc_from and i < arc_from + ATE_ARC
		var front := _out(ring, a, b).dot(Vector2(0.789, 0.614)) > 0.9 and length > 15.0
		var outer := _out(ring, a, b).dot(Vector2(0.78, -0.63)) > 0.9
		if not (on_arc or outer or front or i == n - 1):
			continue
		var w := _ate_frame(ring, a, b)
		kit_face(0.0)
		kit_cornice(0.0, w, g + ATE_CORNICE, ATE_WHITE, 0.5, 0.9)
		kit_ledge(0.0, w, g - 0.2, 1.3, ATE_PLINTH, 0.1)
		if on_arc:
			_ate_arc_bay(w, i - arc_from)
		else:
			_ate_flat_face(w, front)
	# the rooftop: a stage house over the Jaracza wing, plant, a lift head
	var keep := _mode
	_o = Vector2.ZERO
	_a = Vector2(1.0, 0.0)
	_b = Vector2(0.0, 1.0)
	_lbox(576.5, -392.0, 5.0, 4.0, g + ATE_TOP, g + ATE_TOP + 2.6, ATE_TAUPE.darkened(0.1), M_STONE, ATE_ROOF)
	_lbox(584.0, -384.0, 1.4, 1.2, g + ATE_TOP, g + ATE_TOP + 1.4, PAL_GREY_STONE, M_STONE, ATE_ROOF)
	_lbox(577.0, -420.0, 1.5, 1.2, g + ATE_TOP, g + ATE_TOP + 1.2, PAL_ALUMINIUM, M_STONE, ATE_ROOF)
	_lbox(565.0, -435.0, 1.3, 1.0, g + ATE_TOP, g + ATE_TOP + 1.0, PAL_GREY_STONE, M_STONE, ATE_ROOF)
	_mode = keep
	_ate_sign(ring)
	_collide_raw(site)


## A straight face: a taupe ground floor with framed windows, four floors of windows in pink walls,
## white pilaster strips at the ends and every 13 m; on the front (Jaracza) the middle is taupe with
## tall arched windows over the porch (which is tamka.gd's) and a round window each side of it.
func _ate_flat_face(w: float, front: bool) -> void:
	var g := _g
	kit_wall(0.0, w, g, g + 5.4, ATE_TAUPE.darkened(0.04))
	kit_ledge(0.0, w, g + 5.4, 0.3, ATE_WHITE, 0.22)
	var pil := maxi(1, roundi(w / 13.0))
	for k in pil + 1:
		kit_pilaster(0.0 + 0.7 + (w - 1.4) * float(k) / pil, g + 5.7, g + ATE_CORNICE - 0.5, ATE_WHITE, 1.1, 0.14)
	var bays := maxi(1, floori(w / 3.3))
	var cx := _spread(0.0, w, bays)
	for u: float in cx:
		var mid := front and absf(u - w * 0.5) < 5.0
		if mid:
			continue
		kit_window(u, g + 1.5, 2.3, Win.FRAMED, ATE_WHITE, PAL_GLASS_DARK, 0.65)
		for sill: float in [g + 6.7, g + 10.0, g + 13.3, g + 16.6]:
			if front and sill < g + 7.0 and absf(absf(u - w * 0.5) - 7.6) < 1.9:
				continue  # the round window stands there
			kit_window(u, sill, 1.9, Win.SILL, ATE_WHITE, PAL_GLASS_DARK, 0.6)
	if front:
		# over the porch: a taupe panel between white double pilasters, three tall arched windows
		var pw := 5.2
		kit_wall(w * 0.5 - pw, w * 0.5 + pw, g + 5.7, g + ATE_CORNICE, ATE_TAUPE)
		for s: float in [-1.0, 1.0]:
			kit_pilaster(w * 0.5 + s * (pw + 0.6), g + 5.7, g + ATE_CORNICE - 0.5, ATE_WHITE, 1.1, 0.16)
			kit_pilaster(w * 0.5 + s * (pw - 0.4), g + 5.7, g + ATE_CORNICE - 0.5, ATE_WHITE, 0.6, 0.12)
		for k in 3:
			kit_window(w * 0.5 + (k - 1) * 3.2, g + 9.6, 6.4, Win.ARCHED, ATE_WHITE, PAL_GLASS_DARK, 0.85)
		for s: float in [-1.0, 1.0]:
			var u := w * 0.5 + s * 7.6
			_ate_oculus(u, g + 7.6)


## One bay of the rounded corner: a cream round column in front of a dark arched opening, then a
## balcony rail on the first floor, tall arched windows over the middle three bays.
func _ate_arc_bay(w: float, k: int) -> void:
	var g := _g
	kit_wall(0.0, w, g, g + 5.4, ATE_STONE)
	kit_window(w * 0.5, g + 0.9, 3.6, Win.ARCHED, ATE_WHITE, PAL_GLASS_DARK, 0.95)
	kit_column(0.0, 0.9, g, g + 5.2, ATE_WHITE, 0.5, Order.CORINTHIAN)
	if k == ATE_ARC - 1:
		kit_column(w, 0.9, g, g + 5.2, ATE_WHITE, 0.5, Order.CORINTHIAN)
	kit_ledge(0.0, w, g + 5.2, 0.5, ATE_WHITE, 0.55)
	kit_balcony(w * 0.5, g + 6.0, w * 0.5 - 0.1, Balcony.IRON, PAL_IRON, ATE_WHITE, 0.8)
	kit_pilaster(0.0, g + 5.8, g + ATE_CORNICE - 0.5, ATE_WHITE, 0.9, 0.14)
	if k >= 1 and k <= 3:
		kit_window(w * 0.5, g + 8.4, 5.8, Win.ARCHED, ATE_WHITE, PAL_GLASS_DARK, 0.85)
		kit_balcony(w * 0.5, g + 8.4, 0.9, Balcony.IRON, PAL_IRON, ATE_WHITE, 0.6)
		kit_window(w * 0.5, g + 15.0, 1.9, Win.SILL, ATE_WHITE, PAL_GLASS_DARK, 0.6)
	else:
		for sill: float in [g + 6.7, g + 10.0, g + 13.3, g + 16.6]:
			kit_window(w * 0.5, sill, 1.9, Win.SILL, ATE_WHITE, PAL_GLASS_DARK, 0.6)


## A round window on the front at u, its centre y (absolute): a pale surround and a lit pane.
func _ate_oculus(u: float, y: float) -> void:
	var c := _w(u, 0.0)
	var n := Vector3(_b.x, 0.0, _b.y)
	var keep := _mode
	_mode = M_STONE
	_disc(Vector3(c.x + _b.x * 0.04, y, c.y + _b.y * 0.04), n, 1.15, 14, ATE_WHITE)
	_mode = _lit(u, y)
	_disc(Vector3(c.x + _b.x * 0.09, y, c.y + _b.y * 0.09), n, 0.88, 14, PAL_GLASS_DARK)
	_mode = keep


## The tall ATENEUM sign on the Jaracza wing's far end (photos 1, 4): seven lit letter boxes in
## the theatre's colours, one over the other.
func _ate_sign(ring: PackedVector2Array) -> void:
	var g := _g
	var a := Vector2(579.9, -370.5)
	var b := Vector2(592.1, -386.2)
	var out := Vector2(0.789, 0.614)
	var e := (a - b).normalized()
	var at := a + e * 0.6 + out * 0.12
	_o = at
	_a = e
	_b = out
	var cols: Array[Color] = [Color("#d23a35"), Color("#3fa34a"), Color("#e8e4da"), Color("#2f8fd8"), Color("#d23a35"), Color("#3fa34a"), Color("#e8e4da")]
	var keep := _mode
	_lbox(0.0, 0.0, 0.5, 0.15, g + 8.4, g + 19.4, ATE_WHITE, M_STONE)
	for k in 7:
		var y := g + 8.6 + 1.5 * k
		_mode = M_LAMP
		_lbox(0.0, 0.25, 0.5, 0.2, y, y + 1.3, cols[k], M_LAMP)
	_mode = keep


# --- Lipowa 1A ---------------------------------------------------------------------------

## Lipowa 1a (F, 2026-11-20: "the house with the green front", his aerial and two street photos
## of 2023): a white classical base of four storeys (arched ground-floor windows, a cornice), and
## four storeys over it clad in patina-green copper sheet: on Lipowa deep loggias between copper
## piers with concrete slabs and glass rails, the end towards Dobra solid copper with a few small
## windows, a roof terrace with a rail and a small glass room. OSM says 10.9 m; the photos ~25 m.
const L1A_AT := Vector2(114.8, -891.5)       # the address point inside its outline
const L1A_LIPOWA := Vector2(-0.45, -0.89)    # the Lipowa front's outward normal
const L1A_END := Vector2(0.89, -0.45)        # the end towards Dobra
const L1A_BASE := 12.6
const L1A_TOP := 24.8
const L1A_STOREY := 3.05
const L1A_WHITE := Color("#e4e1d8")
const L1A_CORNICE := Color("#f0eee8")
const L1A_COPPER := [Color("#5c9f8e"), Color("#55988a"), Color("#63a693"), Color("#519285"), Color("#68aa98")]
const L1A_LOGGIA := Color("#2c3a3c")
const L1A_SLAB := Color("#bfbcb3")
const L1A_RAIL := Color("#a9c6c8")
const L1A_ROOF := Color("#6e7270")


func _find_lipowa1a() -> void:
	var q := _tallest_at(L1A_AT)
	if q.size() < 4:
		return
	_add_site("lipowa1a", [_largest(Geometry2D.offset_polygon(q, 0.4, Geometry2D.JOIN_MITER))])
	if not sites.is_empty() and sites[-1]["key"] == "lipowa1a":
		sites[-1]["ring"] = _simplify(q, 0.6)
		sites[-1]["raw"] = q



## loggias on Lipowa, the solid copper end, the roof terrace. Its own outline, its own ground.
func _build_lipowa1a(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["raw"]
	if outline.size() < 3:
		return
	var ring := _simplify(outline, 0.6)
	if Geometry2D.is_polygon_clockwise(ring):
		ring.reverse()
	_g = _ground_under(outline)
	var g := _g
	var base := g + L1A_BASE
	var top := g + L1A_TOP
	_mode = M_STONE
	var n := ring.size()
	var run := 0.0
	for i in n:
		var a := ring[i]
		var b := ring[(i + 1) % n]
		var out := _out(ring, a, b)
		var length := a.distance_to(b)
		if length < 0.3:
			run += length
			continue
		var e := (b - a) / length
		# the white base and its plinth, the cornice under the copper
		_wall(a, b, g - 0.4, base, out, L1A_WHITE, run)
		_buw_face(a + out * 0.06, b + out * 0.06, g - 0.4, g + 0.8, out, L1A_WHITE.darkened(0.12))
		_buw_face(a + out * 0.2, b + out * 0.2, base - 0.45, base, out, L1A_CORNICE)
		_quad(Vector3(a.x, base - 0.45, a.y) + Vector3(out.x, 0, out.y) * 0.2,
				Vector3(b.x, base - 0.45, b.y) + Vector3(out.x, 0, out.y) * 0.2,
				Vector3(b.x, base - 0.45, b.y), Vector3(a.x, base - 0.45, a.y), Vector3.DOWN, L1A_CORNICE.darkened(0.2))
		# the ground floor's arched windows on the street fronts: dark panes with a white arch
		if out.dot(L1A_LIPOWA) > 0.7 or out.dot(L1A_END) > 0.7:
			var bays := maxi(1, floori(length / 3.2))
			for k in bays:
				var m := a + e * (length * (float(k) + 0.5) / float(bays)) + out * 0.04
				_buw_face(m - e * 0.55, m + e * 0.55, g + 1.0, g + 2.7, out, L1A_LOGGIA)
				_disc(Vector3(m.x, g + 2.7, m.y) + Vector3(out.x, 0, out.y) * 0.03, Vector3(out.x, 0.0, out.y), 0.55, 8, L1A_LOGGIA)
		# the base's three upper storeys: tall windows in white surrounds, a bay every ~2.6 m
		if length > 2.0:
			var wins := maxi(1, floori(length / 2.6))
			for k in wins:
				var m := a + e * (length * (float(k) + 0.5) / float(wins)) + out * 0.04
				for fl in 3:
					var wy := g + 3.9 + 3.0 * float(fl)
					_buw_face(m - e * 0.5, m + e * 0.5, wy, wy + 1.6, out, L1A_LOGGIA.lightened(0.08))
		# the copper storeys
		if out.dot(L1A_LIPOWA) > 0.7 and length > 3.0:
			_l1a_loggias(a, b, out, base, top, run)
		else:
			_l1a_copper(a, b, out, base, top, out.dot(L1A_END) > 0.7)
		run += length
	# the roof, its copper coping, the terrace's rail and the small glass room
	_cap(ring, top, L1A_ROOF)
	for i in n:
		var a := ring[i]
		var b := ring[(i + 1) % n]
		if a.distance_to(b) < 0.3:
			continue
		var out := _out(ring, a, b)
		_buw_face(a, b, top, top + 0.5, out, L1A_COPPER[1])
		_buw_face(b - out * 0.25, a - out * 0.25, top, top + 0.5, -out, L1A_COPPER[3])
		_buw_face(a - out * 0.6, b - out * 0.6, top, top + 1.1, out, L1A_RAIL)
	var c := _centre(outline)
	var room := _circle(c + L1A_END * 3.0, 2.2, 4)
	_prism(room, top, top + 2.6, L1A_LOGGIA, L1A_ROOF, M_STONE, M_STONE)
	_collide_raw(site)


## A copper face from `y0` to `y1`: panels of slightly different patina (2.4 m wide, a storey
## high), small dark windows on the end towards Dobra (photo: a few, off the grid).
func _l1a_copper(a: Vector2, b: Vector2, out: Vector2, y0: float, y1: float, end: bool) -> void:
	var length := a.distance_to(b)
	var e := (b - a) / length
	var cols := maxi(1, roundi(length / 2.4))
	var rows := maxi(1, roundi((y1 - y0) / L1A_STOREY))
	for r in rows:
		var ya := y0 + (y1 - y0) * float(r) / float(rows)
		var yb := y0 + (y1 - y0) * float(r + 1) / float(rows)
		for k in cols:
			var p0 := a + e * (length * float(k) / float(cols))
			var p1 := a + e * (length * float(k + 1) / float(cols))
			var h := _buw_hash(roundf(p0.x * 2.0) + float(r) * 7.0, roundf(p0.y * 2.0))
			_buw_face(p0, p1, ya, yb, out, L1A_COPPER[int(h * 97.0) % L1A_COPPER.size()])
	if end and length > 6.0:
		# [where along, width, storey]: one window per storey, so none overlaps another
		for w: Vector3 in [Vector3(0.3, 1.8, 3.0), Vector3(0.62, 0.9, 2.0), Vector3(0.8, 0.5, 1.0), Vector3(0.45, 0.9, 0.0)]:
			var m := a + e * (length * w.x) + out * 0.03
			var wy := y0 + L1A_STOREY * (w.z + 0.5)
			_buw_face(m - e * w.y * 0.5, m + e * w.y * 0.5, wy - 0.6, wy + 0.6, out, L1A_LOGGIA)


## The Lipowa front's copper storeys: copper piers every ~4.5 m, between them loggias 1.6 m deep
## (dark glass at the back, a concrete slab at each floor, a glass rail), copper over the top floor.
func _l1a_loggias(a: Vector2, b: Vector2, out: Vector2, y0: float, y1: float, run: float) -> void:
	var length := a.distance_to(b)
	var e := (b - a) / length
	var o3 := Vector3(out.x, 0.0, out.y)
	var bays := maxi(1, roundi(length / 4.5))
	var pier := 0.7
	var deep := 1.6
	var yt := y1 - 0.9
	var rows := maxi(1, roundi((yt - y0) / L1A_STOREY))
	for k in bays:
		var t0 := length * float(k) / float(bays)
		var t1 := length * float(k + 1) / float(bays)
		# the pier: its front and two cheeks
		var pa := a + e * t0
		var pb := a + e * minf(t0 + pier, t1)
		var col: Color = L1A_COPPER[k % L1A_COPPER.size()]
		_buw_face(pa, pb, y0, y1, out, col)
		_buw_face(pb - out * deep, pb, y0, yt, e, col.darkened(0.15))
		var qa := a + e * t1
		if k == bays - 1:
			_buw_face(qa - e * pier, qa, y0, y1, out, col)
			qa -= e * pier
		_buw_face(qa, qa - out * deep, y0, yt, -e, col.darkened(0.15))
		# the back wall of glass, the top band of copper over the loggia
		var la := pb
		var lb := qa
		_buw_face(la - out * deep, lb - out * deep, y0, yt, out, L1A_LOGGIA)
		_buw_face(la, lb, yt, y1, out, L1A_COPPER[(k + 2) % L1A_COPPER.size()])
		for r in rows:
			var ys := y0 + (yt - y0) * float(r) / float(rows)
			# the slab: its edge and its top, a glass rail on it
			if r > 0:  # the lowest slab's edge would lie on the base's wall: the cornice covers it
				_buw_face(la, lb, ys - 0.25, ys, out, L1A_SLAB)
			_quad(Vector3(la.x, ys, la.y) - o3 * deep, Vector3(lb.x, ys, lb.y) - o3 * deep,
					Vector3(lb.x, ys, lb.y), Vector3(la.x, ys, la.y), Vector3.UP, L1A_SLAB.darkened(0.1))
			_buw_face(la - out * 0.05, lb - out * 0.05, ys, ys + 1.0, out, L1A_RAIL)
		# under the top band: the soffit
		_quad(Vector3(la.x, yt, la.y), Vector3(lb.x, yt, lb.y), Vector3(lb.x, yt, lb.y) - o3 * deep,
				Vector3(la.x, yt, la.y) - o3 * deep, Vector3.DOWN, L1A_SLAB.darkened(0.25))




# --- Biały Pałacyk (docs/landmarks/specs/bialy_palacyk.md) ---------------------------------

const BIALY_WALL := Color("#e7e3d9")
const BIALY_ACCENT := Color("#a49d8f")
const BIALY_FRAME := Color("#faf8ef")
const BIALY_GLASS := Color("#60666a")
const BIALY_ROOF := Color("#858884")
const BIALY_LINK_ROOF := Color("#777d7e")
const BIALY_SOUTH_ROOF := Color("#666e75")


## Take only the named museum building. The LoD2 run centre also lies in this outline.
func _find_bialy_palacyk() -> void:
	_add_site("bialy_palacyk", [_landmark("Biały Pałacyk")])


## The roofline steps down from the tall north hip to the wooded south end.
func _build_bialy_palacyk(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	kit_front(Vector2(301.4, 537.9), Vector2(321.6, 531.8))
	var footprint := _lpoly([[0.0, 0.0], [21.1, 0.0], [21.1, 13.4], [15.5, 13.4],
		[15.5, 18.3], [16.6, 18.3], [16.6, 27.6], [15.3, 27.6], [15.3, 32.7],
		[20.2, 32.7], [20.2, 38.4], [0.1, 38.4], [0.1, 27.6], [0.4, 27.6],
		[0.4, 18.3], [0.75, 18.3], [0.75, 13.4], [0.0, 13.4]])
	# The portico catches the cream wash, with the wings and wooded ranges in ambient light.
	var run := 0.0
	for i in footprint.size():
		var a := footprint[i]
		var b := footprint[(i + 1) % footprint.size()]
		var out := _out(footprint, a, b)
		var stops := [0.31, 0.69, 1.0] if i == 10 else [1.0]
		var from := 0.0
		for to: float in stops:
			if i == 10 and from == 0.31:
				kit_flood(FLOOD_CREAM)
			_wall(a.lerp(b, from), a.lerp(b, to), _g - 1.0, _g + 4.8,
					out, BIALY_WALL, run + from * a.distance_to(b))
			_flood = false
			from = to
		run += a.distance_to(b)
	_collide(footprint)

	var north := _rect(10.55, 6.7, 10.55, 6.7)
	_prism(north, _g + 4.8, _g + 6.7, BIALY_WALL, Color.TRANSPARENT)
	_hip(10.55, 6.7, 10.7, 6.85, _g + 6.7, 3.8, BIALY_ROOF)
	for v: float in [3.0, 10.4]:
		for u: float in [6.1, 9.05, 12.05, 15.0]:
			_lbox(u, v, 0.73, 0.82, _g + 7.15, _g + 9.05, BIALY_ROOF.lightened(0.14))
	for u: float in [7.7, 13.4]:
		_lbox(u, 6.7, 0.39, 0.38, _g + 10.15, _g + 10.95, BIALY_WALL.darkened(0.12))

	var neck := _lrect(Rect2(0.75, 13.4, 14.75, 4.9))
	_prism(neck, _g + 4.8, _g + 5.7, BIALY_WALL, BIALY_LINK_ROOF)
	_hip(9.9, 17.0, 3.25, 4.3, _g + 5.7, 2.1, BIALY_LINK_ROOF.lightened(0.06))

	var crosswing := _lrect(Rect2(0.4, 18.3, 16.2, 9.3))
	_prism(crosswing, _g + 4.8, _g + 5.5, BIALY_WALL, Color.TRANSPARENT)
	_hip(8.5, 22.95, 8.18, 4.67, _g + 5.5, 2.0, BIALY_LINK_ROOF)

	var south_neck := _lrect(Rect2(0.1, 27.6, 15.2, 5.1))
	_cap(south_neck, _g + 4.8, BIALY_SOUTH_ROOF)
	_hip(10.15, 35.55, 10.17, 2.93, _g + 4.8, 2.0, BIALY_SOUTH_ROOF)
	_lbox(9.2, 35.65, 1.55, 1.55, _g + 5.5, _g + 7.05,
			BIALY_ROOF.darkened(0.10), M_STONE, BIALY_SOUTH_ROOF.darkened(0.28))
	_parapet(_rect(9.2, 35.65, 1.55, 1.55), _g + 7.05, 0.28, BIALY_ROOF.lightened(0.19))

	# The signed roof projection also gives the open porch its entablature.
	var porch := _lrect(Rect2(6.25, 38.2, 7.7, 1.95))
	kit_flood(FLOOD_CREAM)
	_prism(porch, _g + 3.05, _g + 3.65, BIALY_WALL, Color.TRANSPARENT)
	_soffit(porch, _g + 3.05, BIALY_WALL.darkened(0.12))
	kit_front(_w(10.1, 40.15), _w(10.1, 38.2))
	_gable(0.0, 1.95, 0.0, 3.85, _g + 3.65, 1.4, BIALY_WALL, BIALY_SOUTH_ROOF, false)

	_flood = false
	_bialy_pavilion(north)
	_bialy_ranges(footprint)
	_bialy_entrance(footprint)


## Use the signed porch roof as the entablature and pediment for its four columns.
func _bialy_entrance(ring: PackedVector2Array) -> void:
	var a := ring[10]
	var b := ring[11]
	var width := kit_front_out(a, b, _out(ring, a, b))
	var bays := kit_rhythm(0.7, width - 0.7, [1, 2.6, 1])
	kit_night("public_dark", 4.8)
	kit_flat(0.0)
	var centre := bays[1]
	kit_flood(FLOOD_CREAM)
	kit_gateway(centre, _g + 0.23, 2.59, 0.94, BIALY_ACCENT, false)
	kit_lobby(centre - 0.81, centre + 0.81, 2.62, Color("#e7ac77"), true)
	kit_ledge(centre - 3.86, centre + 3.86, _g - 0.02, 0.19, BIALY_ACCENT, 1.73)
	kit_ledge(centre - 3.69, centre + 3.69, _g + 0.17, 0.18, BIALY_ACCENT, 1.49)
	kit_colonnade(centre - 3.26, centre + 3.26, 4, 1.20, _g + 0.35, _g + 3.05,
			BIALY_WALL, 0.24, Order.TUSCAN)
	_flood = false
	kit_ledge(0.03, centre - 3.96, _g + 0.15, 0.22, BIALY_ACCENT)
	kit_ledge(centre + 3.96, width - 0.03, _g + 0.15, 0.22, BIALY_ACCENT)
	for wing: float in [bays[0], bays[2]]:
		var paired := kit_rhythm(wing - 1.72, wing + 1.72, [1, 1])
		kit_casements(paired, [_g + 1.21], 1.83, 0.52, BIALY_FRAME, BIALY_GLASS,
				Bars.NONE, true, BIALY_ACCENT)
		kit_panes(paired, [_g + 1.21], 1.04, 1.79, BIALY_GLASS, 0.16, false)
	kit_shade(0.18, width - 0.18, _g + 4.62, 0.22, BIALY_WALL)


## Punched upper-floor sash over taller ground openings on the exposed pavilion fronts.
func _bialy_pavilion(north: PackedVector2Array) -> void:
	for i: int in [0, 1, 3]:
		var a := north[i]
		var b := north[(i + 1) % north.size()]
		var width := kit_front_out(a, b, _out(north, a, b))
		var bays := kit_rhythm(0.5, width - 0.5, [1, 1, 1, 1])
		kit_night("public_dark", 6.7)
		kit_casements(bays, [_g + 4.56], 1.36, 0.59, BIALY_FRAME, BIALY_GLASS, Bars.CROSS)
		for k in bays.size():
			var lit := k == 1 and i != 1
			kit_tenement_window(bays[k], _g + 0.94, 1.90, 0.64, BIALY_FRAME, BIALY_ACCENT,
					Head.LINTEL, BIALY_GLASS, Bars.CROSS if lit else Bars.NONE)
			if not lit:
				kit_panes([bays[k]], [_g + 0.94], 1.28, 1.86, BIALY_GLASS, 0.16, false)
		kit_ledge(0.03, width - 0.03, _g + 0.16, 0.28, BIALY_ACCENT)
		kit_shade(0.12, width - 0.12, _g + 6.51, 0.20, BIALY_WALL)
		kit_shade(0.12, width - 0.12, _g + 3.87, 0.12, BIALY_WALL)
	var a := north[2]
	var b := north[3]
	var wing := a.lerp(b, 0.245)
	var width := kit_front_out(a, wing, _out(north, a, b))
	var bays := kit_rhythm(0.33, width - 0.33, [1, 1])
	kit_panes(bays, [_g + 1.0, _g + 4.58], 0.95, 1.32, BIALY_GLASS, 0.07, false)


## The lower ranges have short ranks of windows, with the upper band under the cross roof.
func _bialy_ranges(ring: PackedVector2Array) -> void:
	var fronts := {
		3: [[1, 1], 5.7, false],
		5: [[1, 1.15, 1.15, 1], 5.5, true],
		8: [[1, 1], 4.8, false],
		11: [[1, 1, -1.1, 1, 1], 4.8, false],
		13: [[1, 1.15, 1.15, 1], 5.5, true],
		15: [[1, 1], 5.7, false],
	}
	for edge: int in fronts:
		var a := ring[edge]
		var b := ring[(edge + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		var rhythm: Array = fronts[edge][0]
		var eave: float = fronts[edge][1]
		var bays := kit_rhythm(0.29, width - 0.29, rhythm)
		kit_night("public_dark", eave)
		kit_casements(bays, [_g + 0.94], 1.88, 0.55, BIALY_FRAME, BIALY_GLASS, Bars.NONE)
		kit_panes(bays, [_g + 0.94], 1.10, 1.84, BIALY_GLASS, 0.16, false)
		if fronts[edge][2]:
			kit_casements(bays, [_g + 3.76], 0.98, 0.61, BIALY_FRAME, BIALY_GLASS, Bars.NONE)
			kit_panes(bays, [_g + 3.76], 1.22, 0.94, BIALY_GLASS, 0.16, false)
		kit_shade(0.11, width - 0.11, _g + eave - 0.11, 0.18, BIALY_WALL)


# --- Rezydencja Orłowicza (docs/landmarks/specs/rezydencja_orlowicza.md) ---------------------

const ORLOWICZA_WALL := Color("#d9d4ca")
const ORLOWICZA_BELT := Color("#505b64")
const ORLOWICZA_FRAME := Color("#3f3632")
const ORLOWICZA_GLASS := Color("#51616b")
const ORLOWICZA_RAIL := Color("#81989b")
const ORLOWICZA_STAIR_GLASS := Color("#7b858b")
const ORLOWICZA_DECK := Color("#a7a69f")
const ORLOWICZA_GARDEN := Color("#73765d")
const ORLOWICZA_BASE_TOP := 3.65
const ORLOWICZA_BELT_BOTTOM := 13.25
const ORLOWICZA_BELT_TOP := 16.45
const ORLOWICZA_TERRACE := 26.05
const ORLOWICZA_ROOF := 29.18


## The garages immediately south of the named footprint have their own map outline.
func _find_rezydencja_orlowicza() -> void:
	_add_site("rezydencja_orlowicza", [_landmark("Rezydencja Orłowicza")])


## Nine storeys in four main bands, with an eastern jog and smaller roof plans at the top.
func _build_rezydencja_orlowicza(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	kit_front(Vector2(580.8, 284.3), Vector2(592.7, 280.6))
	var lower := _lpoly([[0.0, 0.0], [12.6, 0.0], [12.8, 22.3], [18.8, 22.3],
		[18.8, 35.95], [14.9, 35.95], [14.9, 40.0], [0.0, 40.0]])
	var upper := _lpoly([[0.0, 0.0], [12.6, 0.0], [12.8, 18.0], [15.2, 18.0],
		[15.2, 39.0], [14.9, 39.0], [14.9, 40.0], [0.0, 40.0]])
	var base := _lpoly([[0.35, 0.35], [12.25, 0.35], [12.45, 22.65], [18.45, 22.65],
		[18.45, 35.60], [14.55, 35.60], [14.55, 41.6], [0.35, 41.6]])
	var terrace_end := _lrect(Rect2(0.35, 40.0, 14.2, 1.6))
	var belt := _ring_out(upper, -0.45)
	# The low terrace faces the garage court in pale stone.
	for i in base.size():
		var a := base[i]
		var b := base[(i + 1) % base.size()]
		var colour := ORLOWICZA_WALL if i == 6 else ORLOWICZA_BELT
		_wall(a, b, _g - 0.9, _g + ORLOWICZA_BASE_TOP, _out(base, a, b), colour)
	_cap(terrace_end, _g + ORLOWICZA_BASE_TOP, ORLOWICZA_DECK.darkened(0.10))
	_collide(base)
	_prism(lower, _g + ORLOWICZA_BASE_TOP, _g + ORLOWICZA_BELT_BOTTOM, ORLOWICZA_WALL, ORLOWICZA_DECK)
	_soffit(lower, _g + ORLOWICZA_BASE_TOP, ORLOWICZA_BELT)
	_prism(belt, _g + ORLOWICZA_BELT_BOTTOM, _g + ORLOWICZA_BELT_TOP, ORLOWICZA_BELT, Color.TRANSPARENT)
	_prism(upper, _g + ORLOWICZA_BELT_TOP, _g + ORLOWICZA_TERRACE, ORLOWICZA_WALL, ORLOWICZA_DECK)
	_soffit(upper, _g + ORLOWICZA_BELT_TOP, ORLOWICZA_BELT)
	_parapet(upper, _g + ORLOWICZA_TERRACE, 0.36, ORLOWICZA_WALL.darkened(0.12))

	var attic := _lpoly([[1.05, 0.9], [11.7, 0.9], [11.85, 13.0], [10.15, 15.2],
		[14.2, 19.2], [14.2, 37.9], [14.0, 39.0], [1.05, 39.0], [1.05, 22.6],
		[2.45, 22.6], [2.45, 17.3], [1.05, 17.3]])
	_prism(attic, _g + ORLOWICZA_TERRACE, _g + ORLOWICZA_ROOF,
			ORLOWICZA_WALL.darkened(0.08), ORLOWICZA_DECK)
	_parapet(attic, _g + ORLOWICZA_ROOF, 0.32, ORLOWICZA_WALL.darkened(0.13))
	_lbox(5.9, 8.0, 4.35, 6.6, _g + ORLOWICZA_ROOF, _g + ORLOWICZA_ROOF + 0.08,
			ORLOWICZA_GARDEN, M_STONE, ORLOWICZA_GARDEN)
	_lbox(6.4, 20.25, 3.55, 2.55, _g + ORLOWICZA_ROOF, _g + ORLOWICZA_ROOF + 0.75,
			ORLOWICZA_DECK.darkened(0.28), M_STONE, ORLOWICZA_DECK.lightened(0.13))
	for at: Vector2 in [Vector2(5.7, 5.4), Vector2(7.8, 9.8), Vector2(8.4, 13.4),
			Vector2(7.8, 25.6), Vector2(9.2, 30.4), Vector2(8.4, 34.5)]:
		_lbox(at.x, at.y, 0.7, 1.15, _g + ORLOWICZA_ROOF, _g + 30.3, ORLOWICZA_BELT.lightened(0.21))
	_orlowicza_lane(lower, upper, belt, base, attic)
	_orlowicza_returns(lower, upper, belt, attic)


## The lane-facing elevation alternates shallow end loggias, projecting balconies and punched sash.
func _orlowicza_lane(lower: PackedVector2Array, upper: PackedVector2Array, belt: PackedVector2Array,
		base: PackedVector2Array, attic: PackedVector2Array) -> void:
	var rhythm := [1.4, 0.7, 1.5, 0.75, 1.5, 0.75, 1.5, 0.75, 1.1]
	for tier: PackedVector2Array in [lower, upper]:
		var bottom := ORLOWICZA_BASE_TOP if tier == lower else ORLOWICZA_BELT_TOP
		var width := kit_front(tier[0], tier[7])
		var bays := kit_rhythm(0.52, width - 0.52, rhythm)
		kit_night("flats_warm", ORLOWICZA_ROOF)
		kit_flat(5.9)
		for storey in 3:
			var floor_y := _g + bottom + storey * 3.2
			for i in bays.size():
				var u := bays[i]
				if i == 8:
					kit_loggia(u, floor_y + 0.15, 2.52, 1.55, Rail.GLASS,
							ORLOWICZA_RAIL, ORLOWICZA_WALL, ORLOWICZA_GLASS)
				elif i % 2 == 0:
					var half := 1.36 if i == 0 else 1.63
					kit_casement(u, floor_y + 0.19, 2.30, half - 0.18, ORLOWICZA_FRAME,
							ORLOWICZA_GLASS, Bars.THIRDS, false)
					kit_balcony_run(u - half, u + half, floor_y + 0.10, Rail.GLASS,
							ORLOWICZA_RAIL, ORLOWICZA_WALL.darkened(0.08), 1.18,
							ORLOWICZA_WALL if storey > 0 else Color.TRANSPARENT)
				else:
					kit_casement(u, floor_y + 0.84, 1.55, 0.62, ORLOWICZA_FRAME,
							ORLOWICZA_GLASS, Bars.MULLION)
		kit_shade(0.15, width - 0.15, _g + bottom + 9.54, 0.16, ORLOWICZA_WALL)

	var belt_width := kit_front(belt[0], belt[7])
	kit_night("flats_warm", ORLOWICZA_ROOF)
	kit_flat(5.9)
	var belt_bays := kit_rhythm(0.45, belt_width - 0.45, rhythm)
	for i in belt_bays.size():
		kit_casement(belt_bays[i], _g + 13.80, 1.99, 1.22 if i % 2 == 0 else 0.62,
				ORLOWICZA_FRAME, ORLOWICZA_GLASS, Bars.MULLION, false)

	var ground_width := kit_front(base[0], base[7])
	kit_night("retail_podium")
	var shops := [
		kit_rhythm(1.2, 12.0, [1, 1, 0.9]),
		kit_rhythm(12.3, 22.5, [1, 1.1, 1]),
		kit_rhythm(28.2, ground_width - 0.75, [1.05, 1, 1]),
	]
	for group: Array in shops:
		for u: float in group:
			kit_shopfront(u, _g + 0.13, _g + 2.72, 1.37, ORLOWICZA_FRAME,
					ORLOWICZA_GLASS.lightened(0.13), ORLOWICZA_BELT.lightened(0.10))
	var door := 25.35
	kit_lobby(door - 1.22, door + 1.22, 2.82, Color("#e2c39e"))
	kit_canopy(door, _g + 3.37, 1.57, 0.88, ORLOWICZA_BELT, ORLOWICZA_BELT)
	var terrace_width := kit_front(base[7], base[6])
	kit_lesenes(0.6, terrace_width - 0.6, _g + 0.18, _g + 3.56, 7, ORLOWICZA_BELT, 0.11)

	var north := kit_front(attic[0], attic[11])
	kit_night("flats_warm", ORLOWICZA_ROOF)
	kit_flat(5.9)
	kit_casements(kit_rhythm(0.7, north - 0.7, [1.1, 0.8, 1.4, 0.85]),
			[_g + 26.55], 1.93, 0.83, ORLOWICZA_FRAME, ORLOWICZA_GLASS, Bars.MULLION)
	var south := kit_front(attic[8], attic[7])
	kit_night("flats_warm", ORLOWICZA_ROOF)
	kit_flat(5.9)
	kit_casements(kit_rhythm(0.7, south - 0.7, [0.85, 1.4, 0.8, 1.1]),
			[_g + 26.55], 1.93, 0.83, ORLOWICZA_FRAME, ORLOWICZA_GLASS, Bars.MULLION)


## Three window axes face the garage court. The park side has a stair strip beside the loggias.
func _orlowicza_returns(lower: PackedVector2Array, upper: PackedVector2Array, belt: PackedVector2Array,
		attic: PackedVector2Array) -> void:
	for tier: PackedVector2Array in [lower, upper, belt]:
		var is_belt := tier == belt
		var bottom := ORLOWICZA_BELT_BOTTOM if is_belt else (
				ORLOWICZA_BASE_TOP if tier == lower else ORLOWICZA_BELT_TOP)
		var rows := [_g + bottom + 0.76]
		if not is_belt:
			rows.append_array([_g + bottom + 3.96, _g + bottom + 7.16])
		var width := kit_front(tier[7], tier[6])
		kit_night("flats_warm", ORLOWICZA_ROOF)
		kit_flat(0.0)
		var rhythm := [0.8, 0.8, 0.8, -0.7]
		kit_casements(kit_rhythm(1.05, width - 1.05, rhythm), rows,
				1.92 if is_belt else 1.43, 0.59, ORLOWICZA_FRAME, ORLOWICZA_GLASS, Bars.MULLION)
		width = kit_front(tier[1], tier[0])
		kit_night("flats_warm", ORLOWICZA_ROOF)
		kit_panes(kit_rhythm(0.6, width - 0.6, [1, 1, 1, -0.6]), rows,
				1.25, 1.48, ORLOWICZA_GLASS)

		width = kit_front(tier[2], tier[1])
		kit_night("flats_warm", ORLOWICZA_ROOF)
		kit_flat(0.0)
		# Leave a blind interval between the punched bays for the stair glazing.
		var east_bays := kit_rhythm(0.62, width - 0.62, [1.25, 0.9, 0.85, -1.0, 0.8])
		var storeys := 1 if is_belt else 3
		kit_stair_strip(width - 5.0, _g + bottom + 0.16, _g + bottom + 3.2 * storeys - 0.12,
				0.49, ORLOWICZA_FRAME, ORLOWICZA_STAIR_GLASS, 3.2)
		kit_panes(east_bays.slice(1), rows, 1.23, 1.5, ORLOWICZA_GLASS)
		for row: float in rows:
			kit_loggia(east_bays[0], row - 0.54, 2.45, 1.43, Rail.GLASS, ORLOWICZA_RAIL,
					ORLOWICZA_BELT if is_belt else ORLOWICZA_WALL, ORLOWICZA_GLASS)

		width = kit_front(tier[4], tier[3])
		kit_night("flats_warm", ORLOWICZA_ROOF)
		var return_bays := kit_rhythm(0.38, width - 0.38, [0.8, 1.25, 0.85, 1.35])
		kit_panes([return_bays[0], return_bays[2]], rows, 1.14, 1.5, ORLOWICZA_GLASS)
		for row: float in rows:
			for u: float in [return_bays[1], return_bays[3]]:
				kit_loggia(u, row - 0.54, 2.45, 1.42, Rail.GLASS, ORLOWICZA_RAIL,
						ORLOWICZA_BELT if is_belt else ORLOWICZA_WALL, ORLOWICZA_GLASS)

	var width := kit_front(attic[7], attic[6])
	kit_night("flats_warm", ORLOWICZA_ROOF)
	kit_flat(0.0)
	kit_casements(kit_rhythm(0.65, width - 0.65, [0.8, 0.8, 0.8, -0.7]), [_g + 26.56],
			1.97, 0.56, ORLOWICZA_FRAME, ORLOWICZA_GLASS, Bars.MULLION)
	width = kit_front(attic[2], attic[1])
	kit_night("flats_warm", ORLOWICZA_ROOF)
	kit_stair_strip(width - 4.1, _g + 26.22, _g + 29.02, 0.48,
			ORLOWICZA_FRAME, ORLOWICZA_STAIR_GLASS, 3.2)
	kit_panes(kit_rhythm(0.55, width - 0.55, [1.1, 1.0, -1.15, 0.78]), [_g + 26.68],
			1.38, 1.88, ORLOWICZA_GLASS)
