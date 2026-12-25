extends "res://scripts/landmarks/shared.gd"
## The market on Plac Mirowski (2026-12-24): the twin halls Hala Mirowska and Hala Gwardii (Stefan
## Szyller and Czesław Domaniewski, 1899-1901), the roofed stalls and the green bazaar between and
## beside them, and the tarps along the park. Rebuilt from the 3D view, the 2018 laser heights and
## street photos of May 2026 (docs/landmarks/specs/mirowska.md, gwardii.md, mirow_market.md).
##
## Frame of a hall: origin at its south-west corner, u east along the long side, v north across it;
## heights are metres over its lowest ground. Both halls are the same design, so one builder draws
## them (`_hm_hall`); what differs is Mirowska's glazed west gallery with its name on the roof and
## Gwardii's old timber canopy.
const HM_CLEAR := Color(0, 0, 0, 0)
const HM_AXIS := Vector2(0.970, -0.242)
const HM_MIROWSKA := Vector2(-1857.4, -501.8)
const HM_GWARDII := Vector2(-1712.77, -537.24)

const HM_BRICK := Color("#a87e66")
const HM_PIER := Color("#b28c74")
const HM_BAND := Color("#8f543e")
const HM_STONE := Color("#c9b894")
const HM_PLINTH := Color("#8c7f6d")
const HM_FELT := Color("#4a4d53")
const HM_SHEET := Color("#565a61")
const HM_LANTERN := Color("#62666d")
const HM_GLASS := Color("#39434b")
const HM_FRAME := Color("#cfcbbd")
const HM_RED := Color("#a52b32")
const HM_TIMBER := Color("#4d423a")
const HM_DOOR := Color("#33271f")

const HM_WALL := 9.5       ## the outer walls' top
const HM_AISLE := 9.0      ## how deep the lean-to aisles are
const HM_END := 8.2        ## how deep the two-storey ranges at the short ends are
## Bay centres of the west half of a long side and the piers between them, on a 96.8 m hall.
const HM_BAYS: Array[float] = [14.7, 21.6, 28.3, 35.0, 41.7]
const HM_PIERS: Array[float] = [0.6, 7.6, 11.1, 18.2, 24.95, 31.65, 38.3, 44.6]

## The roofed market, in Mirowska's frame.
const MM_CREAM := Color("#d9d7ca")
const MM_YELLOW := Color("#d3cc9c")
const MM_GREEN := Color("#23a06b")
const MM_PALE := Color("#c3ccc8")
const MM_SAND := Color("#c2a277")
const MM_SHUT := Color("#6d716f")
## Mapped outlines the market takes over: a point inside each (world metres are derived from it).
const MM_ANCHORS: Array[Vector2] = [Vector2(135.4, 10.0), Vector2(135.4, 30.0), Vector2(111.3, 30.0), Vector2(111.3, 10.0),
		Vector2(123.4, 10.0), Vector2(123.4, 30.0), Vector2(60.0, -35.0), Vector2(50.0, -23.0), Vector2(123.0, -16.0),
		Vector2(125.0, -26.5), Vector2(107.5, -16.0)]
const MM_TARPS := ["#dc9db8", "#b79ad0", "#e6b7c8", "#e3dfd4", "#d98fae", "#2f9a78", "#c9b3dc", "#dfb0c4", "#efe9dc", "#cf6f86"]
const MM_FRUIT := ["#d8432f", "#e9912c", "#e3c234", "#6fa53a", "#8c2f4a", "#c9d05a"]


func _find_mirow() -> void:
	for row: Array in [["mirowska", "Hala Mirowska"], ["gwardii", "Hala Gwardii"]]:
		var outline := _landmark(row[1])
		if outline.size() >= 3:
			_add_site(row[0], [outline])
			if not sites.is_empty() and sites[-1]["key"] == row[0]:
				sites[-1]["ring"] = outline
				sites[-1]["box"] = sites[-1]["box"].grow(4.0)  # the canopy, the gallery's overhang
	var zones: Array = []
	_hm_base(HM_MIROWSKA)
	for at in MM_ANCHORS:
		zones.append_array(_mm_zone(_w(at.x, at.y)))
	if zones.size() >= MM_ANCHORS.size():
		_add_site("mirow_market", zones)
		sites[-1]["box"] = sites[-1]["box"].grow(2.5)
	var tarps := _mm_zone(_w(193.0, -14.0))
	if not tarps.is_empty():
		_add_site("mirow_stalls", tarps)
		sites[-1]["box"] = sites[-1]["box"].grow(9.0)


## The mapped outline over `at`, and a small square on its middle: the map drops its own block by
## that point, which a bent outline can leave outside.
func _mm_zone(at: Vector2) -> Array:
	var ring := _tallest_at(at)
	if ring.size() < 3:
		return []
	var box := Rect2(ring[0], Vector2.ZERO)
	for p in ring:
		box = box.expand(p)
	return [ring, _square(_centre(ring), 1.2), _square(box.get_center(), 1.2)]


func _hm_base(origin: Vector2) -> void:
	_o = origin
	_a = HM_AXIS.normalized()
	_b = Vector2(_a.y, -_a.x)


func _build_mirowska(site: Dictionary) -> void:
	_hm_hall(site, HM_MIROWSKA, 97.4, 43.6, true)


func _build_gwardii(site: Dictionary) -> void:
	_hm_hall(site, HM_GWARDII, 96.8, 44.1, false)


func _hm_hall(site: Dictionary, origin: Vector2, hu: float, hv: float, gallery: bool) -> void:
	_hm_base(origin)
	_g = _ground_under(_rect(hu * 0.5, hv * 0.5, hu * 0.5, hv * 0.5))
	var g := _g
	var c := [_w(0.0, 0.0), _w(hu, 0.0), _w(hu, hv), _w(0.0, hv)]
	var south := -_b
	var east := _a
	var end_w := [_w(HM_END, 0.0), _w(HM_END, hv)]
	var end_e := [_w(hu - HM_END, 0.0), _w(hu - HM_END, hv)]
	_prism(_rect(hu * 0.5, hv * 0.5, hu * 0.5, hv * 0.5), g - 0.6, g + HM_WALL, HM_BRICK, HM_CLEAR, M_STONE)

	# the plinth and the cornice run right round, mitred at the corners
	var round := PackedVector2Array(c)
	kit_ledge_ring(round, g - 0.6, 1.5, HM_PLINTH, 0.12)
	kit_ledge_ring(round, g + 9.0, 0.35, HM_BAND, 0.35)
	kit_ledge_ring(round, g + 9.35, 0.55, HM_PIER, 0.55)

	# the roofs: the ranges at the ends, the aisles, the nave and its lantern
	for e: Array in [[0.0, HM_END], [hu, hu - HM_END]]:
		kit_seamed_pitch(Vector3(e[0], g + HM_WALL, 0.0), Vector3(e[0], g + HM_WALL, hv),
				Vector3(e[1], g + 10.4, 0.0), Vector3(e[1], g + 10.4, hv), HM_FELT, 7.3)
		for v: float in [0.0, hv]:
			_hm_tri(Vector3(e[0], g + HM_WALL, v), Vector3(e[1], g + HM_WALL, v), Vector3(e[1], g + 10.4, v),
					south if v == 0.0 else -south, HM_BRICK)
	var u0 := HM_END + 0.4
	var u1 := hu - HM_END - 0.4
	for s: Array in [[0.0, HM_AISLE], [hv, hv - HM_AISLE]]:
		kit_seamed_pitch(Vector3(u0, g + HM_WALL, s[0]), Vector3(u1, g + HM_WALL, s[0]),
				Vector3(u0, g + 11.2, s[1]), Vector3(u1, g + 11.2, s[1]), HM_FELT, 6.7)
		kit_seamed_pitch(Vector3(u0, g + 14.4, s[1] + signf(s[0] - s[1]) * 0.35), Vector3(u1, g + 14.4, s[1] + signf(s[0] - s[1]) * 0.35),
				Vector3(u0, g + 18.3, hv * 0.5), Vector3(u1, g + 18.3, hv * 0.5), HM_SHEET, 6.7)
	_lbox(hu * 0.5, hv * 0.5, (u1 - u0) * 0.5, hv * 0.5 - HM_AISLE, g + 10.6, g + 14.45, HM_SHEET.darkened(0.15), M_STONE, HM_CLEAR)
	var lu := hu * 0.5 - 18.6
	_lbox(hu * 0.5, hv * 0.5, lu, 5.6, g + 15.6, g + 19.2, HM_LANTERN, M_STONE, HM_CLEAR)
	_gable(hu * 0.5 - lu, hu * 0.5 + lu, hv * 0.5, 5.6, g + 19.2, 1.4, HM_FRAME, HM_LANTERN)
	for s in [-1.0, 1.0]:
		_lbox(hu * 0.5, hv * 0.5 + s * 5.75, lu + 0.3, 0.2, g + 18.95, g + 19.25, HM_FRAME, M_STONE, HM_FRAME)
	# both rows of high windows, a pale post every three metres or so
	for side in 2:
		var v := HM_AISLE if side == 0 else hv - HM_AISLE
		_hm_glazed_row(_w(u0, v), _w(u1, v), south if side == 0 else -south, g + 11.9, g + 14.0, 24)
		var lv := hv * 0.5 + (5.6 if side == 1 else -5.6)
		_hm_glazed_row(_w(18.6, lv), _w(hu - 18.6, lv), south if side == 0 else -south, g + 17.3, g + 18.8, 18)
	# roof hatches and vents on the aisles
	for k in 7:
		var vu := 17.0 + k * 10.3
		_hm_base(origin)
		_lbox(vu, 4.0 + fposmod(k * 1.7, 2.5), 0.45, 0.35, g + 9.9, g + 11.2, HM_FRAME.darkened(0.25), M_STONE, HM_FRAME.darkened(0.1))
		_lbox(vu + 3.0, hv - 3.6 - fposmod(k * 2.3, 2.5), 0.45, 0.35, g + 9.9, g + 11.1, HM_FRAME.darkened(0.25), M_STONE, HM_FRAME.darkened(0.1))

	_hm_gable_wall(origin, end_w[0], end_w[1], -east, hv)
	_hm_gable_wall(origin, end_e[0], end_e[1], east, hv)
	_hm_long_side(c[0], c[1], south, hu, gallery)
	_hm_long_side(c[3], c[2], -south, hu, gallery)
	_hm_short_side(c[1], c[2], east, hv)
	if gallery:
		_hm_gallery(c[0], c[3], -east, hv)
	else:
		_hm_short_side(c[0], c[3], -east, hv)
		_hm_canopy(c[3], c[2], -south, 3.0)
		_hm_canopy(c[1], c[2], east, 2.6)
	_hm_base(origin)
	_mode = M_STONE
	_collide(site["ring"])


## A triangle in the hall's frame (u, height, v).
func _hm_tri(p: Vector3, q: Vector3, r: Vector3, out: Vector2, colour: Color) -> void:
	var keep := _mode
	_mode = M_STONE
	var pts: Array[Vector3] = []
	for t: Vector3 in [p, q, r]:
		var at := _w(t.x, t.z)
		pts.append(Vector3(at.x, t.y, at.y))
	var none := Vector2(-1.0, -1.0)
	_tri(pts[0], pts[1], pts[2], Vector3(out.x, 0.0, out.y), colour, none, none, none, -1.0)
	_mode = keep


## A long row of high windows between two plan points: one glazed band and `n` pale posts.
func _hm_glazed_row(from: Vector2, to: Vector2, out: Vector2, y0: float, y1: float, n: int) -> void:
	var keep: Array = [_o, _a, _b]
	var w := kit_front_out(from, to, out)
	_kquad(0.4, w - 0.4, y0, y1, 0.04, HM_GLASS, M_GLASS)
	for k in n + 1:
		var u := 0.4 + (w - 0.8) * k / n
		_kquad(maxf(u - 0.14, 0.3), minf(u + 0.14, w - 0.3), y0, y1, 0.09, HM_FRAME)
	_kquad(0.3, w - 0.3, y0 - 0.2, y0 + 0.05, 0.12, HM_FRAME)
	_o = keep[0]
	_a = keep[1]
	_b = keep[2]


## A round-headed window on the current front: a brick archivolt, the pane (the kit's round window) and, on a wide one, the
## two brick mullions that make it a three-light window.
func _hm_arched(u: float, y0: float, spring: float, hw: float, ring := 0.35, glass := HM_GLASS) -> void:
	kit_round_window(_w(u, _face), _a, _b, y0, spring, hw, HM_BAND, glass, ring, M_GLASS)
	if hw > 1.6:
		for s: float in [-0.34, 0.34]:
			_kquad(u + s * hw - 0.14, u + s * hw + 0.14, y0, spring + hw * 0.82, _face + 0.12, HM_PIER)
		_kquad(u - hw, u + hw, y0 - 0.32, y0 - 0.02, _face + 0.12, HM_STONE)


## A raised, scrolled crest on the wall top at u: stepped shoulders, a round medallion and a pier with
## a stone ball at each side.
func _hm_crest(u: float, y: float, half: float, rise: float) -> void:
	var shape: Array[Vector2] = []
	for p: Vector2 in [Vector2(-1.0, 0.18), Vector2(-0.72, 0.22), Vector2(-0.58, 0.62), Vector2(-0.34, 0.9), Vector2(-0.18, 1.0),
			Vector2(0.18, 1.0), Vector2(0.34, 0.9), Vector2(0.58, 0.62), Vector2(0.72, 0.22), Vector2(1.0, 0.18)]:
		shape.append(Vector2(u + p.x * half, y + p.y * rise))
	kit_silhouette(shape, y - 0.3, 0.6, HM_PIER, HM_STONE)
	var at := _w(u, _face + 0.05)
	var n := Vector3(_b.x, 0.0, _b.y)
	_mode = M_STONE
	_disc(Vector3(at.x, y + rise * 0.5, at.y), n, rise * 0.29, 10, HM_BAND)
	at = _w(u, _face + 0.1)
	_disc(Vector3(at.x, y + rise * 0.5, at.y), n, rise * 0.2, 10, HM_STONE)
	for s: float in [-1.0, 1.0]:
		_kbox(u + s * half - 0.45, u + s * half + 0.45, _face - 0.7, _face + 0.3, y - 0.3, y + rise * 0.42, HM_BRICK)
		_kbox(u + s * half - 0.55, u + s * half + 0.55, _face - 0.8, _face + 0.4, y + rise * 0.42, y + rise * 0.52, HM_STONE)


## A long side: eleven wide arched bays between piers that rise over the cornice, the entrance with
## its crest in the middle, and two storeys of small windows in the corner parts.
func _hm_long_side(from: Vector2, to: Vector2, out: Vector2, hu: float, gallery: bool) -> void:
	var w := kit_front_out(from, to, out)
	var g := _g
	var turned := _o.distance_to(from) > 1.0   # u may run from the east end
	var k := hu / 96.8
	var mid := w * 0.5
	for bay: float in HM_BAYS:
		for u: float in [bay * k, w - bay * k]:
			_hm_arched(u, g + 2.3, g + 5.2, 2.15)
	_hm_arched(mid, g + 4.6, g + 5.5, 2.7, 0.45)
	_kquad(mid - 2.2, mid + 2.2, g, g + 3.7, 0.08, HM_DOOR)
	_kbox(mid - 2.6, mid + 2.6, 0.0, 0.9, g + 3.7, g + 3.95, HM_TIMBER)
	_hm_crest(mid, g + 9.9, 3.5, 3.0)
	for pier: float in HM_PIERS:
		for u: float in [pier * k, w - pier * k]:
			_kbox(u - 0.55, u + 0.55, 0.0, 0.3, g - 0.5, g + 9.0, HM_PIER)
			_kbox(u - 0.45, u + 0.45, -0.5, 0.42, g + 9.9, g + 10.75, HM_PIER)
			_kbox(u - 0.55, u + 0.55, -0.6, 0.52, g + 10.75, g + 10.95, HM_STONE)
			if pier > 12.0:
				var at := _w(u, 0.34)
				_mode = M_STONE
				_disc(Vector3(at.x, g + 7.3, at.y), Vector3(_b.x, 0.0, _b.y), 0.4, 8, HM_STONE)
	for end in 2:
		var at_west := (end == 0) != turned
		if gallery and at_west:
			continue   # the red side of the gallery stands here
		for du: float in [2.6, 5.6]:
			var u := du if end == 0 else w - du
			_hm_arched(u, g + 5.5, g + 6.9, 0.55, 0.2)
			_hm_arched(u, g + 1.2, g + 2.7, 0.8, 0.25)


## A short side: the middle bay with the wide lunette over the gates and its crest, small arched
## windows upstairs, wide arches below.
func _hm_short_side(from: Vector2, to: Vector2, out: Vector2, hv: float) -> void:
	var w := kit_front_out(from, to, out)
	var g := _g
	var mid := hv * 0.5
	for s: float in [-1.0, 1.0]:
		for i in 6:
			_hm_arched(mid + s * (6.6 + i * 2.45 + (0.35 if i % 2 == 0 else -0.05)), g + 5.7, g + 7.1, 0.62, 0.22)
		for i in 3:
			_hm_arched(mid + s * (7.9 + i * 4.9), g + 0.9, g + 2.5, 1.4, 0.3, HM_DOOR if i == 0 else HM_GLASS)
		_kbox(mid + s * (mid - 0.75) - 0.8, mid + s * (mid - 0.75) + 0.8, 0.0, 0.3, g - 0.5, g + 9.0, HM_PIER)
		for p: float in [0.75, 5.4]:
			var u := mid + s * (mid - p)
			_kbox(u - 0.55, u + 0.55, -0.8, 0.42, g + 9.9, g + 11.0, HM_PIER)
			_kbox(u - 0.65, u + 0.65, -0.9, 0.52, g + 11.0, g + 11.25, HM_STONE)
	_kbox(mid - 5.0, mid + 5.0, 0.0, 0.5, g - 0.5, g + 9.0, HM_PIER)
	kit_face(0.5)
	_hm_arched(mid, g + 5.0, g + 5.3, 3.2, 0.55)
	_kquad(mid - 2.6, mid + 2.6, g, g + 4.0, 0.58, HM_DOOR)
	_hm_crest(mid, g + 9.9, 4.2, 2.6)
	kit_face(0.0)
	for s: Array in [[0.0, mid - 5.0], [mid + 5.0, w]]:
		_kquad(s[0], s[1], g + 4.6, g + 4.85, 0.06, HM_BAND)


## The high wall behind an end range: the nave's gable with the huge three-part lunette, a crest
## with a round window, and the two square turrets with their crowns of corner posts.
func _hm_gable_wall(origin: Vector2, from: Vector2, to: Vector2, out: Vector2, hv: float) -> void:
	var w := kit_front_out(from, to, out)
	var g := _g
	var mid := w * 0.5
	var shape: Array[Vector2] = [Vector2(0.06, g + 10.7), Vector2(8.4, g + 11.6), Vector2(8.4, g + 15.0), Vector2(12.0, g + 15.9),
			Vector2(mid - 2.0, g + 18.7), Vector2(mid - 2.0, g + 19.7), Vector2(mid - 1.1, g + 20.4), Vector2(mid + 1.1, g + 20.4),
			Vector2(mid + 2.0, g + 19.7), Vector2(mid + 2.0, g + 18.7), Vector2(w - 12.0, g + 15.9), Vector2(w - 8.4, g + 15.0),
			Vector2(w - 8.4, g + 11.6), Vector2(w - 0.06, g + 10.7)]
	kit_silhouette(shape, g + 9.0, 0.8, HM_BRICK, HM_STONE)
	# the brick band under the gable's slope
	for s: float in [-1.0, 1.0]:
		_ktrap_ordered(mid + s * 9.7, g + 14.95, g + 15.75, mid + s * 2.0, g + 17.75, g + 18.5, 0.06, HM_BAND)
	var n := Vector3(_b.x, 0.0, _b.y)
	var r := 5.7
	var y := g + 11.0
	var at := _w(mid, 0.05)
	_mode = M_STONE
	_arch_cap(Vector3(at.x, y, at.y), n, r + 0.65, 12, HM_BAND)
	at = _w(mid, 0.1)
	_mode = M_GLASS
	_arch_cap(Vector3(at.x, y, at.y), n, r, 12, HM_GLASS)
	_mode = M_STONE
	for s: float in [-2.7, 2.7]:
		_kquad(mid + s - 0.24, mid + s + 0.24, y, y + 5.0, 0.15, HM_STONE)
	_kquad(mid - r - 0.6, mid + r + 0.6, y - 0.35, y, 0.15, HM_STONE)
	at = _w(mid, 0.06)
	_disc(Vector3(at.x, g + 18.9, at.y), n, 0.95, 10, HM_BAND)
	at = _w(mid, 0.1)
	_disc(Vector3(at.x, g + 18.9, at.y), n, 0.65, 10, HM_GLASS)
	for tu: float in [10.0, w - 10.0]:
		_kbox(tu - 2.0, tu + 2.0, -3.8, 0.45, g + 9.4, g + 16.2, HM_BRICK)
		_kbox(tu - 2.2, tu + 2.2, -4.0, 0.65, g + 16.2, g + 16.7, HM_BAND)
		for pu: float in [-1.0, 1.0]:
			for pv: float in [-3.6, 0.25]:
				_kbox(tu + pu * 1.75 - 0.5, tu + pu * 1.75 + 0.5, pv - 0.45, pv + 0.45, g + 16.7, g + 18.0, HM_PIER)
		_kbox(tu - 1.3, tu + 1.3, 0.05, 0.35, g + 16.7, g + 17.3, HM_PIER)
		_kbox(tu - 1.3, tu + 1.3, -3.75, -3.45, g + 16.7, g + 17.3, HM_PIER)
		kit_face(0.45)
		_hm_arched(tu, g + 11.5, g + 13.0, 0.75, 0.3)
		for i in 4:
			_kquad(tu - 1.5 + i * 0.86, tu - 1.08 + i * 0.86, g + 14.5, g + 15.9, 0.5, HM_BAND)
		kit_face(0.0)
	_hm_base(origin)


## `_ktrap` for a pair of ends given in either order.
func _ktrap_ordered(ua: float, y0a: float, y1a: float, ub: float, y0b: float, y1b: float, v: float, colour: Color) -> void:
	if ua < ub:
		_ktrap(ua, y0a, y1a, ub, y0b, y1b, v, colour)
	else:
		_ktrap(ub, y0b, y1b, ua, y0a, y1a, v, colour)


## Mirowska's west end, to aleja Jana Pawła II: brick arches on the ground floor and over them a dark
## glass gallery in a red frame that stands out over the pavement, the hall's name on its roof edge.
func _hm_gallery(from: Vector2, to: Vector2, out: Vector2, hv: float) -> void:
	var w := kit_front_out(from, to, out)
	var g := _g
	var mid := hv * 0.5
	for s: float in [-1.0, 1.0]:
		for i in 5:
			_hm_arched(mid + s * (5.6 + i * 3.6), g + 0.6, g + 2.4, 1.05, 0.3)
	_kquad(mid - 2.8, mid + 2.8, g, g + 3.6, 0.08, HM_DOOR)
	_kbox(-0.45, w + 0.45, -HM_END + 0.2, 1.4, g + 4.4, g + 11.0, HM_RED)
	_kquad(0.1, w - 0.1, g + 5.0, g + 10.1, 1.44, HM_GLASS, M_GLASS)
	for k in 13:
		var u := 0.1 + (w - 0.2) * k / 12.0
		_kquad(maxf(u - 0.07, 0.0), minf(u + 0.07, w), g + 5.0, g + 10.1, 1.49, HM_DOOR)
	_kbox(-0.6, w + 0.6, -HM_END + 0.1, 1.6, g + 11.0, g + 11.2, HM_FELT)
	_kbox(4.0, w - 4.0, 1.2, 1.3, g + 11.2, g + 11.45, HM_TIMBER)
	kit_face(1.3)
	kit_letters("HALA MIROWSKA", mid, g + 11.45, 1.9, Color("#e6e3da"), M_LAMP, true)
	kit_face(0.0)


## Gwardii's old timber canopy over the pavement: a sloping deck, a dark fascia, raking posts.
func _hm_canopy(from: Vector2, to: Vector2, out: Vector2, depth: float) -> void:
	var w := kit_front_out(from, to, out)
	var g := _g
	_kbox(0.0, w, 0.12, depth, g + 3.35, g + 3.5, HM_TIMBER, M_STONE)
	_kbox(0.0, w, depth, depth + 0.12, g + 3.1, g + 3.75, HM_TIMBER.lightened(0.12), M_STONE)
	var n := roundi(w / 5.6)
	for k in n + 1:
		var u := clampf(w * k / n, 0.2, w - 0.2)
		_kbox(u - 0.1, u + 0.1, depth - 0.35, depth - 0.15, g - 0.4, g + 3.35, HM_TIMBER)


# --- the roofed market between and beside the halls ---

func _build_mirow_market(site: Dictionary) -> void:
	_hm_base(HM_MIROWSKA)
	_g = _ground_under(_rect(123.0, 12.0, 17.0, 26.0))
	var g := _g
	# six halls of stalls under cream sheet, three by two
	for u: float in [107.3, 119.2, 131.2]:
		_mm_stall_hall(u, u + 8.2, -1.8, 19.9, g + 4.1)
		_mm_stall_hall(u, u + 8.2, 22.9, 37.6, g + 4.1)
	for u: float in [115.5, 127.4]:
		_mm_lantern(u + 0.06, u + 3.74, -1.6, 19.9, g + 3.9, true)
		_mm_lantern(u + 0.06, u + 3.74, 22.97, 37.4, g + 3.9, true)
	_mm_lantern(106.9, 139.8, 19.7, 23.1, g + 4.05, false)
	# the south hall, joined to the bazaar
	_mm_stall_hall(98.0, 137.0, -29.4, -24.3, g + 4.1)
	_mm_stall_hall(136.9, 141.4, -29.0, -11.9, g + 4.14)
	_mm_stall_hall(114.2, 133.4, -19.6, -12.0, g + 4.1)
	_mm_stall_hall(106.0, 110.6, -20.2, -11.6, g + 4.1)
	_mm_lantern(103.0, 136.8, -24.4, -19.5, g + 3.9, false)
	_mm_lantern(110.5, 114.3, -19.5, -12.0, g + 3.9, true)
	_mm_lantern(133.3, 136.7, -19.5, -12.0, g + 3.9, true)
	_mm_bazaar(g)
	# tarps in the lanes between the roofs, over the fruit
	var i := 0
	for spot: Array in [[104.7, 1.0, 2.2, 1.6], [104.7, 6.5, 2.2, 1.8], [104.9, 13.0, 2.0, 1.5], [104.7, 30.0, 2.2, 1.6], [104.8, 35.5, 2.2, 1.7],
			[109.6, -4.2, 2.2, 1.8], [114.4, -4.4, 2.0, 1.9], [119.4, -4.2, 2.4, 1.8], [124.6, -4.4, 2.2, 1.9], [130.0, -4.2, 2.2, 1.7], [135.4, -4.5, 2.3, 1.9],
			[112.0, -9.0, 2.2, 1.7], [117.6, -9.2, 2.2, 1.7], [127.8, -9.1, 2.3, 1.7], [134.2, -9.0, 2.1, 1.7],
			[142.2, 3.0, 1.9, 1.7], [142.2, 9.0, 1.9, 1.8], [142.2, 28.5, 1.9, 1.7], [142.2, 34.0, 1.9, 1.8]]:
		_mm_tarp(spot[0], spot[1], spot[2], spot[3], Color(MM_TARPS[(i * 7 + 3) % MM_TARPS.size()]), i)
		i += 1
	# white tents in the lane between Hala Mirowska and the bazaar
	for u: float in [58.0, 64.5, 71.0, 77.5, 84.0, 90.5]:
		_mm_tarp(u, -13.0, 2.4, 1.7, MS_LEDGE, i)
		i += 1
	for z: PackedVector2Array in site["zone"]:
		if _area(z) > 20.0:
			_collide(z)


## One stall hall: shutters under a flat sheet roof that overhangs, its corrugation as a few seams.
func _mm_stall_hall(u0: float, u1: float, v0: float, v1: float, y: float) -> void:
	_lbox((u0 + u1) * 0.5, (v0 + v1) * 0.5, (u1 - u0) * 0.5 - 0.35, (v1 - v0) * 0.5 - 0.35, _g - 0.5, y - 0.25, MM_SHUT, M_STONE, HM_CLEAR)
	_lbox((u0 + u1) * 0.5, (v0 + v1) * 0.5, (u1 - u0) * 0.5, (v1 - v0) * 0.5, y - 0.4, y - 0.05, MM_CREAM.darkened(0.08))
	if u1 - u0 > v1 - v0:
		kit_seamed_pitch(Vector3(u0, y, v0), Vector3(u1, y, v0), Vector3(u0, y + 0.02, v1), Vector3(u1, y + 0.02, v1), MM_CREAM, 1.9)
	else:
		kit_seamed_pitch(Vector3(u0, y, v0), Vector3(u0, y, v1), Vector3(u1, y + 0.02, v0), Vector3(u1, y + 0.02, v1), MM_CREAM, 1.9)
	# vents and an air conditioner or two
	var n := maxi(1, roundi((u1 - u0) * (v1 - v0) / 70.0))
	for k in n:
		var du := fposmod(k * 0.618 + u0 * 0.13, 1.0)
		var dv := fposmod(k * 0.414 + v0 * 0.17 + 0.3, 1.0)
		_lbox(lerpf(u0 + 1.0, u1 - 1.0, du), lerpf(v0 + 1.0, v1 - 1.0, dv), 0.32, 0.32, y - 0.1, y + 0.5, HM_SHEET, M_STONE, HM_FELT)


## A raised roof light over an aisle: low cream sides and two yellowed plastic slopes.
func _mm_lantern(u0: float, u1: float, v0: float, v1: float, y: float, along_v: bool) -> void:
	var cu := (u0 + u1) * 0.5
	var cv := (v0 + v1) * 0.5
	var top := y + 1.0
	var ridge := y + 1.9
	_lbox(cu, cv, (u1 - u0) * 0.5, (v1 - v0) * 0.5, y - 0.3, top, MM_CREAM.darkened(0.1), M_STONE, HM_CLEAR)
	if along_v:
		for u: float in [u0 - 0.15, u1 + 0.15]:
			kit_seamed_pitch(Vector3(u, top - 0.05, v0), Vector3(u, top - 0.05, v1), Vector3(cu, ridge, v0), Vector3(cu, ridge, v1), MM_YELLOW, 2.4)
		for v: float in [v0, v1]:
			_hm_tri(Vector3(u0, top, v), Vector3(u1, top, v), Vector3(cu, ridge, v), -_b if v == v0 else _b, MM_CREAM)
	else:
		for v: float in [v0 - 0.15, v1 + 0.15]:
			kit_seamed_pitch(Vector3(u0, top - 0.05, v), Vector3(u1, top - 0.05, v), Vector3(u0, ridge, cv), Vector3(u1, ridge, cv), MM_YELLOW, 2.4)
		for u: float in [u0, u1]:
			_hm_tri(Vector3(u, top, v0), Vector3(u, top, v1), Vector3(u, ridge, cv), -_a if u == u0 else _a, MM_CREAM)


## The long bazaar along the park: sand brick, green sheet roofs, two pale glazed vaults down its
## length and a taller one across it.
func _mm_bazaar(g: float) -> void:
	var y := g + 4.3
	var south := _lpoly([[10.5, -38.8], [134.4, -38.9], [140.1, -33.4], [140.1, -29.6], [10.6, -29.7]])
	var north := _lpoly([[1.6, -29.7], [97.5, -29.5], [97.5, -16.4], [1.5, -16.2]])
	for ring: PackedVector2Array in [south, north]:
		_prism(ring, g - 0.6, y, MM_SAND, HM_CLEAR, M_STONE)
		_mode = M_STONE
		_cap(_ring_out(ring, 0.35), y + 0.02, MM_GREEN)
		_prism(_ring_out(ring, 0.35), y - 0.45, y + 0.02, MM_GREEN.darkened(0.2), HM_CLEAR, M_STONE)
	# seams of the green sheet, and the small roof boxes that march along it
	for row: Array in [[-37.9, 12.0, 133.0], [-31.2, 12.0, 137.5], [-27.6, 3.0, 96.0], [-18.4, 3.0, 96.0]]:
		_kquad_flat(row[1], row[2], row[0] - 0.05, row[0] + 0.05, y + 0.05, MM_GREEN.darkened(0.25))
	for k in 16:
		var u := 6.0 + k * 5.8
		_lbox(u, -17.6, 0.35, 0.3, y, y + 0.45, MM_SHUT, M_STONE, HM_FELT)
		if u > 12.0:
			_lbox(u + 2.0, -30.4, 0.3, 0.3, y, y + 0.4, MM_SHUT, M_STONE, HM_FELT)
	_mm_vault(12.0, 131.5, -34.6, 2.5, y, 1.3, 40)
	_mm_vault(3.0, 95.5, -23.0, 2.6, y, 1.3, 31)
	_mm_cross_vault(41.2, 49.0, -40.2, -14.6, y)
	# the shop doors and the high windows to the lane by the hall
	var w := kit_front_out(north[3], north[2], _lnorth())
	for k in 15:
		var u := 3.6 + k * (w - 7.2) / 14.0
		_kquad(u - 1.7, u + 1.7, g + 0.1, g + 2.7, 0.05, HM_GLASS, M_GLASS)
		_kquad(u - 1.8, u + 1.8, g + 2.8, g + 3.4, 0.08, Color(MM_TARPS[(k * 3 + 1) % MM_TARPS.size()]).darkened(0.12))
	_hm_base(HM_MIROWSKA)
	w = kit_front_out(south[0], south[1], -_lnorth())
	for k in 20:
		var u := 3.0 + k * (w - 6.0) / 19.0
		_kquad(u - 1.0, u + 1.0, g + 2.4, g + 3.3, 0.05, HM_GLASS, M_GLASS)
	_kbox(0.0, w, 0.0, 0.1, g - 0.6, g + 0.6, MM_SAND.darkened(0.15))
	_hm_base(HM_MIROWSKA)


## The way north across the halls (world plan direction), whatever front is set.
func _lnorth() -> Vector2:
	var a := HM_AXIS.normalized()
	return Vector2(a.y, -a.x)


## A flat strip on a roof in the local plan.
func _kquad_flat(u0: float, u1: float, v0: float, v1: float, y: float, colour: Color) -> void:
	_mode = M_STONE
	_cap(_lpoly([[u0, v0], [u1, v0], [u1, v1], [u0, v1]]), y, colour)


## A glazed barrel vault along u: five flat facets, closed ends, a dark rib every three metres.
func _mm_vault(u0: float, u1: float, cv: float, half: float, y: float, rise: float, ribs: int) -> void:
	_mm_shell(Vector2(u0, cv), Vector2(u1, cv), half, y, rise, 5, MM_PALE, ribs)


## The taller vault across the bazaar, its ends round brick gables.
func _mm_cross_vault(u0: float, u1: float, v0: float, v1: float, y: float) -> void:
	var cu := (u0 + u1) * 0.5
	_lbox(cu, (v0 + v1) * 0.5, (u1 - u0) * 0.5, (v1 - v0) * 0.5, _g - 0.6, y + 0.6, MM_SAND, M_STONE, HM_CLEAR)
	_mm_shell(Vector2(cu, v0), Vector2(cu, v1), (u1 - u0) * 0.5 + 0.2, y + 0.6, 2.9, 7, Color("#b9c6b4"), 9)
	# its two ends stand over a metre out of the bazaar's mapped outline, which is the collider there
	_collide(_rect(cu, (v0 + v1) * 0.5, (u1 - u0) * 0.5, (v1 - v0) * 0.5))


## The skin of a vault from plan point p to q (local), `half` wide each way.
func _mm_shell(p: Vector2, q: Vector2, half: float, y: float, rise: float, facets: int, colour: Color, ribs: int) -> void:
	var along := (q - p).normalized()
	var across := Vector2(-along.y, along.x)
	var pts: Array[Vector2] = []
	for k in facets + 1:
		var t := PI * k / facets
		pts.append(Vector2(-cos(t) * half, y + sin(t) * rise))
	var world := func(base: Vector2, s: Vector2) -> Vector3:
		var at := _w(base.x + across.x * s.x, base.y + across.y * s.x)
		return Vector3(at.x, s.y, at.y)
	for k in facets:
		var a: Vector3 = world.call(p, pts[k])
		var b: Vector3 = world.call(q, pts[k])
		var c: Vector3 = world.call(q, pts[k + 1])
		var d: Vector3 = world.call(p, pts[k + 1])
		var n := (b - a).cross(d - a).normalized()
		var mid: Vector3 = (a + c) * 0.5 - world.call((p + q) * 0.5, Vector2(0.0, y - rise))
		if n.dot(mid) < 0.0:
			n = -n
		_mode = M_STONE
		_quad(a, b, c, d, n, colour)
		if k > 0 and k < facets - 1 and ribs > 0:
			for i in ribs:
				var f0 := (i + 0.46) / ribs
				var f1 := (i + 0.54) / ribs
				var up := n * 0.05
				_quad(a.lerp(b, f0) + up, a.lerp(b, f1) + up, d.lerp(c, f1) + up, d.lerp(c, f0) + up, n, colour.darkened(0.22))
	for e: Array in [[p, -1.0], [q, 1.0]]:
		var dir := (_wl(q) - _wl(p)).normalized() * float(e[1])
		var foot: Vector3 = world.call(e[0], Vector2(0.0, y))
		var none := Vector2(-1.0, -1.0)
		for k in facets:
			_tri(foot, world.call(e[0], pts[k]), world.call(e[0], pts[k + 1]), Vector3(dir.x, 0.0, dir.y), MM_SAND if rise > 2.0 else colour.darkened(0.1),
					none, none, none, -1.0)


## A market stall: a sagging tarp on four posts, a counter and crates of fruit at its edge.
func _mm_tarp(u: float, v: float, hu: float, hv: float, colour: Color, seed_no: int, y := 2.5) -> void:
	var spot := _w(u, v)
	var g: float = map.terrain_height(spot.x, spot.y)
	var tilt := 0.35 if seed_no % 2 == 0 else -0.3
	var p: Array[Vector3] = []
	for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var at := _w(u + c.x * hu, v + c.y * hv)
		p.append(Vector3(at.x, g + y + c.y * tilt * 0.5, at.y))
	var n := (p[1] - p[0]).cross(p[3] - p[0]).normalized()
	if n.y < 0.0:
		n = -n
	_mode = M_STONE
	_quad(p[0], p[1], p[2], p[3], n, colour)
	var down := Vector3.DOWN * 0.04
	_quad(p[3] + down, p[2] + down, p[1] + down, p[0] + down, -n, colour.darkened(0.3))
	for e: Array in [[0, 1, -_b], [2, 3, _b]]:
		var a: Vector3 = p[e[0]]
		var b: Vector3 = p[e[1]]
		var o: Vector2 = e[2]
		_quad(a + Vector3.DOWN * 0.3, b + Vector3.DOWN * 0.3, b, a, Vector3(o.x, 0.0, o.y), colour.darkened(0.1))
	for c: Vector2 in [Vector2(-0.93, -0.9), Vector2(0.93, 0.9)]:
		_lbox(u + c.x * hu, v + c.y * hv, 0.04, 0.04, g - 0.2, g + y - 0.1, HM_SHEET, M_STONE, HM_CLEAR)
	_lbox(u, v, hu * 0.8, hv * 0.45, g - 0.2, g + 0.8, HM_TIMBER.lightened(0.25), M_STONE, Color(MM_FRUIT[seed_no % MM_FRUIT.size()]))
	_lbox(u + hu * 0.2, v - hv * 0.85, hu * 0.55, 0.35, g - 0.2, g + 0.55, HM_STONE.darkened(0.2), M_STONE, Color(MM_FRUIT[(seed_no + 2) % MM_FRUIT.size()]))
	# the counter and its crates stop a car (check_colliders kind T); one drives under the tarp's edge
	var table := _lpoly([[u - hu * 0.8, v - hv * 0.85 - 0.35], [u + hu * 0.8, v - hv * 0.85 - 0.35], [u + hu * 0.8, v + hv * 0.45], [u - hu * 0.8, v + hv * 0.45]])
	_collide_span(table, g - 1.0, g + 1.2)


## The double row of tarps between Hala Gwardii and the park: pink, lilac and green by the wall,
## long pale sheets by the trees.
func _build_mirow_stalls(site: Dictionary) -> void:
	_hm_base(HM_MIROWSKA)
	_g = _ground_under(site["zone"][0])
	for k in 19:
		var u := 150.0 + k * 4.75
		_mm_tarp(u, -4.6 - fposmod(k * 0.37, 0.5), 2.1, 1.6, Color(MM_TARPS[(k * 3) % MM_TARPS.size()]), k, 2.45)
		_mm_tarp(u + 0.7, -8.6 - fposmod(k * 0.61, 0.5), 2.0, 1.55, Color(MM_TARPS[(k * 7 + 4) % MM_TARPS.size()]), k + 1, 2.6)
	for k in 11:
		var u := 151.4 + k * 8.3
		_mm_tarp(u, -14.0 - fposmod(k * 0.53, 0.7), 4.1, 2.7, [Color("#dcdcd6"), Color("#c6ced2"), Color("#e6e2d6")][k % 3], k * 2, 2.9)
	_collide(site["zone"][0])


# --- the two tall blocks behind the park, Marszałkowska 111A and Graniczna 4 ---

## Large-panel blocks of 1972 (Osiedle Za Żelazną Bramą): frame origin at the north-east corner, u
## along the block to the south, v across it to the west; 86.5 x 15.2 m, 51 m with a set-back 54 m
## top over the middle. Each long side has one blank stair shaft with two dark slits.
const MS_SLABS := [
	["marszalkowska_111a", Vector2(-1369.6, -601.9), Vector2(-1366.6, -558.2), "#a4434b"],
	["graniczna_4", Vector2(-1438.3, -541.0), Vector2(-1435.4, -497.4), "#70757d"],
]
const MS_AXIS := Vector2(0.2445, 0.9697)
const MS_PANEL := Color("#bcc2cc")
const MS_END := Color("#d6d9de")
const MS_LEDGE := Color("#eceef0")
const MS_RECESS := Color("#9aa2ae")
const MS_GLASS := Color("#38414b")


## The quiet ones (no card, no tap id): found after every site with a card, whose tap id is its place.
func _find_mirow_quiet() -> void:
	_find_mirow_slabs()
	_find_jpii_32()


func _find_mirow_slabs() -> void:
	for row: Array in MS_SLABS:
		var zones: Array = []
		for bld in data["buildings"]:
			var q := _pts(bld["p"])
			if q.size() >= 3 and Geometry2D.is_point_in_polygon(row[2], q):
				zones.append(q)
				zones.append(_square(_centre(q), 1.2))
				zones.append(_square(_box_of([q]).get_center(), 1.2))
		if not zones.is_empty():
			_add_site(row[0], zones)
			sites[-1]["box"] = sites[-1]["box"].grow(1.5)
			sites[-1]["quiet"] = true
			sites[-1]["slab"] = row


func _build_mirow_slab(site: Dictionary) -> void:
	var row: Array = site["slab"]
	_ms_base(row[1])
	var ring := _lpoly([[0.0, 0.0], [21.8, 0.0], [21.8, 1.8], [31.4, 1.8], [31.4, 0.0], [86.5, 0.0], [86.5, 15.2],
			[64.2, 15.2], [64.2, 13.7], [54.7, 13.7], [54.7, 15.2], [0.0, 15.2]])
	_g = _ground_under(ring)
	var g := _g
	var roof := Color(row[3])
	var n := ring.size()
	for i in n:
		var a := ring[i]
		var b := ring[(i + 1) % n]
		_mode = M_STONE
		_wall(a, b, g - 0.6, g + 51.0, _out(ring, a, b), MS_END if i in [5, 11] else MS_PANEL)
	_cap(ring, g + 50.75, roof)
	_strip(_ring_out(ring, -0.35), ring, g + 51.0, MS_END)
	# the shop fronts run straight past the two recessed shafts, so the collider does too
	_collide(_lpoly([[0.0, 0.0], [86.5, 0.0], [86.5, 15.2], [0.0, 15.2]]))
	# the set-back top and what stands on it
	_lbox(43.0, 7.75, 21.5, 5.95, g + 50.6, g + 54.4, MS_PANEL, M_STONE, roof)
	for k in 6:
		_lbox(26.0 + k * 6.7, 6.0 + fposmod(k * 2.7, 4.0), 0.9, 0.6, g + 54.2, g + 55.1, MS_RECESS, M_STONE, HM_FELT)
	for at: Array in [[8.0, 6.0], [14.5, 9.5], [71.0, 8.0], [79.0, 5.5]]:
		_lbox(at[0], at[1], 0.8, 0.6, g + 50.6, g + 51.7, MS_RECESS, M_STONE, HM_FELT)
	# the shafts reach the upper roof
	_lbox(26.6, 1.75, 4.8, 0.12, g + 50.0, g + 54.4, MS_END, M_STONE, HM_CLEAR)
	_lbox(59.45, 13.75, 4.75, 0.12, g + 50.0, g + 54.4, MS_END, M_STONE, HM_CLEAR)
	for side in 2:
		var v := 0.0 if side == 0 else 15.2
		var out := -_b if side == 0 else _b
		var w := kit_front_out(_w(0.0, v), _w(86.5, v), out)
		kit_night("flats_warm")
		# both sides read alike from outside: the shaft stands past the middle, to the right
		_ms_face(0.7, w - 32.4, 10)
		_ms_face(w - 21.8, w - 0.6, 4)
		for u: float in [w - 30.0, w - 25.0]:
			_kquad(u - 0.35, u + 0.35, g + 4.0, g + 50.6, -1.74 if side == 0 else -1.44, MS_GLASS)
		for k in 14:
			_kquad(w - 63.6 + k * 3.0 - 0.35, w - 63.6 + k * 3.0 + 0.35, g + 52.0, g + 52.7, -1.75 if side == 0 else -1.45, MS_GLASS)
		_kbox(0.4, w - 0.4, 0.0, 0.6, g + 3.5, g + 3.8, MS_END)
		kit_shop_band(1.0, w - 1.0, g + 0.4, g + 3.3, 4.4, MS_GLASS)
		_ms_base(row[1])
	for u: float in [0.0, 86.5]:
		var w := kit_front_out(_w(u, 0.0), _w(u, 15.2), -_a if u == 0.0 else _a)
		_kquad(w * 0.5 - 0.55, w * 0.5 + 0.55, g + 6.0, g + 48.5, 0.08, MS_GLASS)
		_kquad(0.0, w, g + 17.55, g + 17.7, 0.03, MS_RECESS)
		_ms_base(row[1])


func _ms_base(origin: Vector2) -> void:
	_o = origin
	_a = MS_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)


## Seventeen storeys of `n` flats between u0 and u1: a shaded strip up the building with a narrow and
## a wide window a storey behind a white balcony, a line of slit windows in the panels between.
func _ms_face(u0: float, u1: float, n: int) -> void:
	var pitch := (u1 - u0) / n
	var floor_h := 2.75
	for k in 17:
		var y := _g + 4.0 + k * floor_h
		_kquad(u0, u1, y + 2.05, y + 2.32, 0.03, MS_RECESS.darkened(0.35))
	_kquad(u0, u1, _g + 17.5, _g + 17.75, 0.065, MS_GLASS)
	for i in n:
		var c := u0 + (i + 0.5) * pitch
		_kquad(c - 1.5, c + 1.5, _g + 4.0, _g + 50.3, 0.1, MS_RECESS)
		for k in 17:
			var y := _g + 4.0 + k * floor_h
			_kquad(c - 1.35, c - 0.7, y + 0.8, y + 2.3, 0.14, MS_GLASS, _lit(c - 1.0, y))
			_kquad(c - 0.3, c + 1.35, y + 0.25, y + 2.35, 0.14, MS_GLASS, _lit(c + 0.6, y))
			_kquad(c + 0.48, c + 0.58, y + 0.25, y + 2.35, 0.17, MS_LEDGE)
			_kquad(c - 1.55, c + 1.55, y + 0.05, y + 0.85, 0.75, MS_LEDGE if (i + k) % 5 else MS_END.darkened(0.12))
			_mode = M_STONE
			_ms_level_quad(c - 1.55, c + 1.55, 0.05, 0.75, y + 0.85, MS_LEDGE)


## A level quad on the current front between two u and two v: a balcony's top as seen from above.
func _ms_level_quad(u0: float, u1: float, v0: float, v1: float, y: float, colour: Color) -> void:
	var p := [_w(u0, v0), _w(u1, v0), _w(u1, v1), _w(u0, v1)]
	_quad(Vector3(p[0].x, y, p[0].y), Vector3(p[1].x, y, p[1].y), Vector3(p[2].x, y, p[2].y), Vector3(p[3].x, y, p[3].y),
			Vector3.UP, colour)


# --- aleja Jana Pawła II 32 ---

## The stone corner tower of 1954 on the corner of Elektoralna: an open arcade in pale stone, five
## storeys of triple windows between giant pilasters, a deep cornice and an attic. Frame: origin at
## the south-west corner, u along the avenue to the north, v away from it.
const JP_AXIS := Vector2(-0.48564, -0.87416)
const JP_WALL := Color("#bab1a4")
const JP_BASE := Color("#c6b69c")
const JP_TRIM := Color("#dcd6ca")
const JP_PANEL := Color("#8d7f70")


func _find_jpii_32() -> void:
	var zones: Array = []
	for at: Vector2 in [Vector2(-1901.0, -646.0), Vector2(-1911.0, -642.0)]:
		zones.append_array(_mm_zone(at))
	if not zones.is_empty():
		_add_site("jpii_32", zones)
		sites[-1]["box"] = sites[-1]["box"].grow(2.0)
		sites[-1]["quiet"] = true


func _build_jpii_32(_site: Dictionary) -> void:
	_o = Vector2(-1905.0, -634.1)
	_a = JP_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	var ring := _lpoly([[0.0, -4.6], [20.7, -4.6], [20.4, 12.9], [12.5, 12.9], [12.5, 17.7], [0.2, 17.7]])
	_g = _ground_under(ring)
	var g := _g
	_prism(ring, g - 0.6, g + 7.0, JP_BASE, HM_CLEAR, M_STONE)
	_prism(ring, g + 7.0, g + 29.2, JP_WALL, HM_CLEAR, M_STONE)
	_mode = M_STONE
	_cap(ring, g + 28.8, HM_SHEET)
	kit_ledge_ring(ring, g + 7.0, 0.5, JP_TRIM, 0.35)
	kit_cornice_ring(ring, g + 26.9, JP_TRIM, 0.9, 1.3)
	_strip(_ring_out(ring, -0.6), _ring_out(ring, 0.1), g + 29.25, JP_TRIM)
	_collide(ring)
	var frame := [_o, _a, _b]
	for spot: Array in [[4.0, 0.0], [9.5, -1.5], [15.0, 0.5], [6.0, 6.0], [12.0, 6.5], [16.5, 8.5], [5.0, 12.5], [8.5, 15.0]]:
		_lbox(spot[0], spot[1], 1.5, 0.45, g + 28.6, g + 30.1, JP_TRIM.darkened(0.08), M_STONE, HM_FELT)
	_lbox(10.5, 3.0, 2.4, 1.8, g + 28.6, g + 31.2, JP_TRIM.darkened(0.15), M_STONE, HM_FELT)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var w := kit_front_out(a, b, _out(ring, a, b))
		kit_night("flats_warm")
		var bays := roundi(w / 6.4)
		if bays < 1:
			continue
		var pitch := w / bays
		for k in bays:
			var c := (k + 0.5) * pitch
			_arch_panel(_w(c, 0.0), _a, _b, 2.0, g, g + 3.8, HM_DOOR, 0.05, M_STONE)
			_kquad(c - 1.75, c + 1.75, g + 7.9, g + 25.9, 0.05, JP_PANEL)
			for f in 5:
				var y := g + 8.6 + f * 3.45
				_kquad(c - 1.6, c + 1.6, y - 0.1, y + 2.1, 0.09, JP_TRIM)
				for p: float in [-1.02, 0.0, 1.02]:
					_kquad(c + p - 0.42, c + p + 0.42, y, y + 2.0, 0.13, MS_GLASS, _lit(c + p, y))
		for k in bays + 1:
			var u := clampf(k * pitch, 0.7, w - 0.7)
			_kbox(u - 0.6, u + 0.6, 0.0, 0.28, g + 7.5, g + 26.9, JP_WALL.lightened(0.05))
		_o = frame[0]
		_a = frame[1]
		_b = frame[2]
