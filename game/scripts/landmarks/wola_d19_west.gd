extends "res://scripts/landmarks/shared.gd"
## The west houses of the 19. Dzielnica estate (H05, H06, H07, H10 without Kolejowa 43, H11), each in
## its own look, from the mapped parts in `site["parts"]` ([outline, height, bottom, kind, house];
## wola.gd finds them), and the bricked-up tenement across Przyokopowa. The 3D view agrees with the
## mapped parts to half a metre, so they give the volumes; see docs/landmarks/specs/dzielnica19.md. The
## quarter by the two Towarowa Towers, north-east of the estate, is built the same way (asbud.md).

const DW_AXIS := Vector2(0.942, -0.335)
const DW_BASE := 4.3
const DW_FLOOR := 3.3
const DW_PLANT := Color("#b4b6b3")
const DW_GARDEN := Color("#6a7752")
const DW_BLACK := Color("#2c2f33")
const DW_GLASS := Color("#51656e")
# Wall, roof deck and the second colour of each house, from the street photos and the top view.
const H05_WHITE := Color("#e6e5df")
const H05_WOOD := Color("#a5623a")
const H06_SLATE := Color("#83878b")
const H06_WHITE := Color("#e3e2dc")
const H07_SAND := Color("#c9c1b2")
const H07_RUST := Color("#7a4238")
const H10_STONE := Color("#dcd6ca")
const H10_WOOD := Color("#b08a60")
const H11_SAND := Color("#bdb6a8")
const H11_RUST := Color("#6b3d36")
const DW_DECK := Color("#77797a")
# The towers' quarter: grey decks, cream walls and wood in the reveals.
const AQ_DECK := Color("#686b6d")
const AQ_CREAM := Color("#e4ded0")
const AQ_WHITE := Color("#e9e7e1")
const AQ_WOOD := Color("#a5845f")
const AQ_AWNING := Color("#e0d8bb")
const AQ_GLASS := Color("#2f4d6c")
const AQ_RIB := Color("#e6e1d3")
const AQ_GOLD := Color("#b99a5c")
const AQ_RUST := Color("#8f4a34")
const AQ_SIGN := Color(0.35, 1.0, 0.45)
const AQ_TOWER_FOOT := 7.6

## Ends without windows (3D view, camera looking north), as wall middles.
const H10_BLANK := [Vector2(-2954.0, 885.3), Vector2(-2964.4, 837.5)]


func _find_wola_d19_west() -> void:
	var ring := _tallest_at(Vector2(-3098.0, 844.0))
	if ring.is_empty():
		return
	_add_site("wk_przyokopowa10", [ring])
	sites[-1]["quiet"] = true
	sites[-1]["builder"] = &"_build_wk_przyokopowa10"


func _build_d19_west(site: Dictionary) -> void:
	var houses := {}
	for part: Array in site["parts"]:
		houses.get_or_add(part[4], []).append(part)
	_dw_house(houses.get("H05", []), H05_WHITE, DW_DECK, 0.0, _h05_face)
	_dw_house(houses.get("H06", []), H06_SLATE, DW_DECK.darkened(0.08), 0.0, _h06_face)
	_dw_house(houses.get("H07", []), H07_SAND, DW_DECK.lightened(0.06), 2.5, _h07_face)
	_dw_house(houses.get("H10", []), H10_STONE, DW_DECK.lightened(0.11), 0.0, _h10_face, H10_BLANK)
	_dw_house(houses.get("H11", []), H11_SAND, DW_DECK.darkened(0.04), 2.5, _h11_face)


## One house: its podium with the shop glass and the garden deck, then every mapped upper part as a
## volume, its walls drawn only where no neighbour covers them. `rim` > 0 puts the plant behind a
## second parapet that far in from the edge, as on H07 and H11.
func _dw_house(parts: Array, wall: Color, deck: Color, rim: float, dress: Callable, blank: Array = []) -> void:
	var uppers: Array = []
	var foot := PackedVector2Array()
	for part: Array in parts:
		var ring: PackedVector2Array = part[0]
		if float(part[1]) > DW_BASE:
			# H10's thin ring at 26.4 m is its roof edge: every part gets a parapet of its own.
			# H05's passage roof (7.6 m) lies under its bridge: left out.
			if float(part[2]) < 26.0 and float(part[1]) > 8.0:
				uppers.append(part)
		if float(part[2]) < 1.0 and (foot.is_empty() or absf(_dw_area(ring)) > absf(_dw_area(foot))):
			foot = ring
	if uppers.is_empty():
		return
	# A taller part mapped inside a lower one takes its place: the lower keeps what is left.
	for k in uppers.size():
		for other: Array in uppers:
			if float(other[1]) > float(uppers[k][1]) and float(other[2]) < 10.0:
				var rest := Geometry2D.clip_polygons(uppers[k][0], other[0])
				var kept: PackedVector2Array = uppers[k][0]
				for piece in rest:
					if piece == rest[0] or absf(_dw_area(piece)) > absf(_dw_area(kept)):
						kept = piece
				uppers[k] = [kept, uppers[k][1], uppers[k][2]]
	_g = _ground_under(foot)
	_mode = M_STONE
	# The podium is mapped in pieces that share edges (the ring round a court and the court): one deck.
	var decks: Array[PackedVector2Array] = [foot]
	for part: Array in parts:
		if float(part[1]) <= DW_BASE and part[0] != foot:
			decks = Geometry2D.merge_polygons(decks[0], part[0])
	for ring: PackedVector2Array in decks:
		if absf(_dw_area(ring)) > 60.0 and not Geometry2D.is_polygon_clockwise(ring):
			_dw_podium(kit_ccw(_simplify(ring, 1.5)), DW_BASE)
	for k in uppers.size():
		_dw_volume(uppers, k, wall, deck, rim, dress, blank)


func _dw_podium(ring: PackedVector2Array, height: float) -> void:
	var top := _g + height
	_prism(ring, _g - 1.0, top - 0.5, DW_BLACK, Color.TRANSPARENT, M_STONE)
	_prism(ring, top - 0.5, top, DW_BLACK.lightened(0.25), DW_GARDEN, M_STONE, M_STONE)
	_collide(ring)
	pocket_rings.append(ring)
	kit_night("flats_warm")
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		if a.distance_to(b) > 5.0:
			var w := kit_front_out(a, b, _out(ring, a, b))
			kit_shop_band(0.6, w - 0.6, _g + 0.35, _g + 3.35, 3.6, DW_GLASS)


func _dw_volume(uppers: Array, index: int, wall: Color, deck: Color, rim: float, dress: Callable, blank: Array) -> void:
	var part: Array = uppers[index]
	var ring := kit_ccw(_simplify(part[0], 0.3))
	var top := _g + float(part[1])
	# An added top storey starts on the roof of the part below it.
	var base := _g + (DW_BASE if float(part[2]) < 10.0 else float(part[2]) + 1.0)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var w := kit_front_out(a, b, out)
		var bare := w < 2.4
		for at: Vector2 in blank:
			bare = bare or Geometry2D.get_closest_point_to_segment(at, a, b).distance_to(at) < 1.0
		var steps := maxi(1, roundi(w / 0.8))
		var from := 0
		var bottom := _dw_neighbour(uppers, index, _w(w * 0.5 / steps, 0.5), base)
		for k in range(1, steps + 1):
			var next := INF if k == steps else _dw_neighbour(uppers, index, _w(w * (k + 0.5) / steps, 0.5), base)
			if is_equal_approx(next, bottom):
				continue
			var u0 := w * from / steps
			var u1 := w * k / steps
			if top - bottom > 0.1:
				kit_wall(u0, u1, bottom, top - 0.45, wall, 0.0)
				if not bare and u1 - u0 > 2.2 and top - bottom > 3.0:
					kit_night("flats_warm")
					kit_flat(6.4, true, 0.25) # Profile: flats_warm
					dress.call(u0, u1, bottom, roundi((top - bottom) / DW_FLOOR), wall)
			from = k
			bottom = next
	_mode = M_STONE
	_cap(ring, top - 0.45, deck)
	kit_roof_parapet_ring(kit_ccw(ring), _ring_out(kit_ccw(ring), -0.3), top - 0.45, top - 0.45, top + 0.02,
			wall, wall.lightened(0.2), true)
	var inner := ring
	if rim > 0.0:
		var inset := Geometry2D.offset_polygon(ring, -rim, Geometry2D.JOIN_MITER)
		if not inset.is_empty():
			inner = kit_ccw(inset[0])
			kit_roof_parapet_ring(kit_ccw(inner), _ring_out(kit_ccw(inner), -0.25), top - 0.45, top - 0.45, top + 0.55,
					wall.lightened(0.25), wall.lightened(0.35), true)
	_dw_plant(inner, top - 0.45)


## The roof height of whatever part of the house stands at `at`, never under `base`.
func _dw_neighbour(uppers: Array, index: int, at: Vector2, base: float) -> float:
	var high := base
	for k in uppers.size():
		if k == index:
			continue
		var part: Array = uppers[k]
		if Geometry2D.is_point_in_polygon(at, part[0]):
			high = maxf(high, _g + float(part[1]))
	return high


func _dw_area(ring: PackedVector2Array) -> float:
	var sum := 0.0
	for i in ring.size():
		sum += ring[i].cross(ring[(i + 1) % ring.size()])
	return sum * 0.5


## Long service rows on the exposed deck, with ducts joining adjacent modules.
func _dw_plant(ring: PackedVector2Array, y: float) -> void:
	var room := _largest(Geometry2D.offset_polygon(ring, -1.1, Geometry2D.JOIN_MITER))
	if room.is_empty():
		return
	_o = ring[0]
	_a = DW_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for q in ring:
		var l := _local(q)
		lo = lo.min(l)
		hi = hi.max(l)
	if hi.y - lo.y > hi.x - lo.x:
		var along := _b
		_b = -_a
		_a = along
		var old_lo := lo
		lo = Vector2(lo.y, -hi.x)
		hi = Vector2(hi.y, -old_lo.x)
	var rows := clampi(floori((hi.y - lo.y) / 4.7), 1, 3)
	for row in rows:
		var v := lerpf(lo.y, hi.y, (row + 0.5) / rows)
		var start := INF
		var cells := floori((hi.x - lo.x) / 5.6)
		for i in range(cells + 1):
			var u := lo.x + i * 5.6
			var fits := true
			for p in _rect(u + 2.8, v, 2.8, 1.43):
				fits = fits and Geometry2D.is_point_in_polygon(p, room)
			fits = fits and i < cells
			if fits:
				start = minf(start, u)
				_lbox(u + 2.8, v + 0.44, 2.22, 0.92, y, y + (1.18 if (i + row) % 3 == 0 else 0.83), DW_PLANT)
			elif is_finite(start):
				_lbox((start + u) * 0.5, v - 0.81, (u - start) * 0.5 - 0.48, 0.48, y, y + 0.49,
						DW_PLANT.darkened(0.19))
				start = INF


## H05, by Przyokopowa: staggered openings in wide white bands, with a timber box at one end.
func _h05_face(u0: float, u1: float, y: float, floors: int, wall: Color) -> void:
	var span := u1 - u0
	var count := maxi(1, roundi((span - 0.44) / 6.1))
	var bay := (span - 0.44) / count
	var half := minf(2.25, bay * 0.41)
	var front := 0.76
	for row in floors:
		var at := y + DW_FLOOR * row
		var low := at + 0.68
		var high := at + DW_FLOOR - 0.32
		kit_ledge(u0 + 0.12, u1 - 0.12, at + (0.035 if row == 0 else -0.32),
				0.645 if row == 0 else 1.0, wall, front)
		var cursor := u0 + 0.12
		var shift := bay * 0.5 if row % 2 == 1 and count > 1 else 0.0
		for k in count:
			var u := u0 + 0.22 + bay * (k + 0.5) + shift
			if u + half > u1 - 0.35 or 2.0 * half < 1.40:
				continue
			var left := u - half
			var right := u + half
			_kquad(cursor, left, low, high, front, wall)
			kit_deep_loggia(left, right, low, high, front, 0.04, wall.darkened(0.38),
					DW_BLACK, DW_GLASS, _lit_flat(u, at + 1.0))
			_kquad(left + 0.04, left + 0.77, low + 0.04, high - 0.04, 0.31, H05_WOOD)
			_wall(_w(left + 0.77, 0.31), _w(left + 0.77, 0.07), low + 0.04, high - 0.04,
					_a, H05_WOOD.darkened(0.19))
			_kquad(left + 0.04, right - 0.04, low + 0.04, low + 0.88, front - 0.055,
					DW_GLASS.lerp(Color.WHITE, 0.37))
			cursor = right
		_kquad(cursor, u1 - 0.12, low, high, front, wall)


## H10, Kolejowa 43's family: a square lattice of pale stone, one deep loggia a cell
## (photos 295118768941537, 166212522000379).
func _h10_face(u0: float, u1: float, y: float, floors: int, wall: Color) -> void:
	_dw_lattice(u0, u1, y, floors, wall, H10_WOOD, 3.7, 0.24, 0.42, 1)


## A lattice of piers and slab edges in relief over recessed bands of glass, with a glass rail in
## every storey: depth that holds from above at a few triangles a cell.
func _dw_lattice(u0: float, u1: float, y: float, floors: int, wall: Color, reveal: Color, step: float,
		pier: float, slab: float, panes: int) -> void:
	var w := u1 - u0
	var n := maxi(1, roundi((w - pier) / step))
	var cell := (w - pier * 2.0) / n
	for row in floors:
		var at := y + DW_FLOOR * row
		_kquad(u0 + 0.05, u1 - 0.05, at + slab * 0.5, at + DW_FLOOR - slab * 0.5, _face + 0.03, reveal.darkened(0.35))
		for k in n:
			var c := u0 + pier + cell * (k + 0.5)
			var half := cell * 0.5 - pier
			# The room's glass sits to one side of the loggia, the wood reveal shows on the other.
			var shift := 0.35 if (k + row) % 2 == 0 else -0.35
			for p in panes:
				var wide := (half * 2.0 - 0.8) / panes
				var mid := c + shift + (p - (panes - 1) * 0.5) * wide
				_kquad(mid - wide * 0.5 + 0.06, mid + wide * 0.5 - 0.06, at + slab * 0.5 + 0.05, at + DW_FLOOR - slab * 0.5 - 0.25,
						_face + 0.06, DW_GLASS, _lit_flat(mid, at + 1.0))
			_kquad(c - half, c + half, at + slab * 0.5, at + slab * 0.5 + 0.95, _face + 0.30, DW_GLASS.lerp(Color.WHITE, 0.42))
		_kbox(u0 + 0.44, u1 - 0.44, _face - 0.02, _face + 0.38, at - slab * 0.5 if row > 0 else at + 0.09, at + slab * 0.5, wall)
	# Piers of two walls cross in an inner corner: ends of their own keep them from flickering.
	var sink := 0.004 + 0.012 * fposmod(_o.x * 0.37 + _o.y * 0.73 + u0, 1.0)
	var tuck := 0.03 + 0.06 * fposmod(_o.x * 0.53 + _o.y * 0.29 + u1, 1.0)
	for k in n + 1:
		var c := clampf(u0 + pier + cell * k, u0 + pier + tuck, u1 - pier - tuck)
		_kbox(c - pier, c + pier, _face - 0.02, _face + 0.42, y - sink, y + DW_FLOOR * floors - sink, wall.lightened(0.05))


## H06, north of the estate's middle: slate walls, white window frames, white balconies that step
## from storey to storey.
func _h06_face(u0: float, u1: float, y: float, floors: int, _wall: Color) -> void:
	var n := maxi(1, roundi((u1 - u0 - 0.8) / 3.0))
	var bay := (u1 - u0 - 0.8) / n
	for row in floors:
		var at := y + DW_FLOOR * row
		for k in n:
			var u := u0 + 0.4 + bay * (k + 0.5)
			var door := n > 1 and (k + row) % 3 == 0
			var half := bay * (0.36 if door else 0.27)
			kit_casement(u, at + (0.25 if door else 0.85), 2.5 if door else 1.9, half, H06_WHITE, DW_GLASS, Bars.NONE, false)
			if door:
				kit_balcony_run(u - bay * 0.5, u + bay * 0.5, at + 0.16, Rail.SOLID, H06_WHITE, H06_WHITE, 1.05)


## H07 and H11, the two sandy courts: windows that jump from storey to storey, some with a
## dark red shutter panel at their side (photos 319709056361491, 1143666629359031).
func _h07_face(u0: float, u1: float, y: float, floors: int, wall: Color) -> void:
	_dw_jumping(u0, u1, y, floors, wall, H07_RUST, 0)


func _h11_face(u0: float, u1: float, y: float, floors: int, wall: Color) -> void:
	_dw_jumping(u0, u1, y, floors, wall, H11_RUST, 1)


func _dw_jumping(u0: float, u1: float, y: float, floors: int, wall: Color, panel: Color, phase: int) -> void:
	var n := maxi(1, roundi((u1 - u0 - 0.8) / 2.95))
	var bay := (u1 - u0 - 0.8) / n
	for row in floors:
		var at := y + DW_FLOOR * row
		var shift: float = bay * 0.2 * [-1.0, 1.0, 0.2, -0.6][(row + phase) % 4]
		for k in n:
			var u := u0 + 0.4 + bay * (k + 0.5) + shift
			var kind := (k * 3 + row * 2 + phase + k / 4) % 5
			var half := bay * (0.32 if kind == 0 else 0.22)
			kit_casement(u, at + 0.55, 2.2, half, wall.darkened(0.55), DW_GLASS, Bars.NONE, false)
			if kind in [1, 3] and n > 1:
				var side := 1.0 if kind == 1 else -1.0
				var mid := u + side * (half + bay * 0.12)
				_kquad(mid - bay * 0.09, mid + bay * 0.09, at + 0.5, at + 2.8, _face + 0.13, panel)
		_kquad(u0 + 0.02, u1 - 0.02, at - 0.03, at + 0.10, _face + 0.025, wall.darkened(0.16))


## The quarter by the two Towarowa Towers: the office block on Kasprzaka in a white frame, three cream
## houses round a court, the long house to the south, the towers and the low shops between them.
func _build_asbud_quarter(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	var uppers: Array = []
	var towers: Array[PackedVector2Array] = []
	for part: Array in site["parts"]:
		var ring: PackedVector2Array = part[0]
		var height := float(part[1])
		if part[3] == "roof":
			_mode = M_STONE
			_prism(kit_ccw(_simplify(ring, 0.1)), _g + height - 0.4, _g + height, AQ_WHITE.darkened(0.15), AQ_WHITE, M_STONE, M_STONE)
		elif height > 60.0:
			towers.append(ring)
		elif height > 5.0:
			uppers.append(part)
			_dw_podium(kit_ccw(_simplify(ring, 0.3)), DW_BASE)
		else:
			_dw_podium(kit_ccw(_simplify(ring, 0.6)), height)
	for k in uppers.size():
		# The two parts along Kasprzaka are one office house.
		var office: bool = _centre(uppers[k][0]).y < 566.0
		_dw_volume(uppers, k, AQ_WHITE if office else AQ_CREAM, AQ_DECK, 0.0, _aq_office_face if office else _aq_cream_face, [])
	# Two rows of cream sunshades over the office's roof terrace.
	kit_front(Vector2(-2864.0, 551.5), Vector2(-2828.0, 543.0))
	for v: float in [-4.6, 1.2]:
		_lbox(18.0, v + 1.0, 15.5, 1.7, _g + 42.4, _g + 42.8, AQ_AWNING, M_STONE)
		for u: float in [3.0, 13.0, 23.0, 33.0]:
			_lbox(u, v + 1.0, 0.12, 1.3, _g + 40.1, _g + 42.4, AQ_WHITE, M_STONE)
	for ring in towers:
		_aq_tower(ring)


## The office: a white frame two storeys to a cell, dark glass behind.
func _aq_office_face(u0: float, u1: float, y: float, floors: int, wall: Color) -> void:
	_dw_lattice(u0, u1, y, floors, wall, DW_BLACK, 4.4, 0.32, 0.55, 2)


## The cream houses: tall narrow windows and square wood-lined loggias, dealt so that no storey
## repeats the one below (street photos 2062117801038429, 4208741039436967).
func _aq_cream_face(u0: float, u1: float, y: float, floors: int, wall: Color) -> void:
	var n := maxi(1, roundi((u1 - u0 - 0.6) / 2.6))
	var bay := (u1 - u0 - 0.6) / n
	for row in floors:
		var at := y + DW_FLOOR * row
		for k in n:
			var u := u0 + 0.3 + bay * (k + 0.5)
			var kind := (k * 3 + row * 2 + (k * row) % 3) % 5
			if kind < 2:
				_kquad(u - bay * 0.44, u + bay * 0.44, at + 0.35, at + 2.85, _face + 0.05, AQ_WOOD.darkened(0.3 if kind == 0 else 0.45))
				var side := bay * (0.12 if k % 2 == 0 else -0.12)
				_kquad(u + side - bay * 0.28, u + side + bay * 0.28, at + 0.45, at + 2.7, _face + 0.085, DW_GLASS.darkened(0.25), _lit_flat(u, at + 1.0))
				_kquad(u - bay * 0.44, u + bay * 0.44, at + 0.35, at + 1.35, _face + 0.13, DW_GLASS.lerp(Color.WHITE, 0.3))
			else:
				var half := bay * (0.38 if kind == 2 else 0.22)
				_kquad(u - half, u + half, at + (0.35 if kind == 3 else 0.8), at + 2.75, _face + 0.05, DW_GLASS.darkened(0.2), _lit_flat(u, at + 1.0))
		_kquad(u0 + 0.02, u1 - 0.02, at - 0.03, at + 0.07, _face + 0.022, wall.darkened(0.14))


## A Towarowa Tower: dark blue glass; white ribs from foot to crown on the two narrow ends with a
## terrace between them in every storey; on the long sides staggered frames in cream, gold and (low
## down) rust, balconies in every other column; a white rim, white plant and open arms at the top.
func _aq_tower(raw: PackedVector2Array) -> void:
	var ring := kit_ccw(_simplify(raw, 1.5))
	var foot := _g + AQ_TOWER_FOOT
	var roof := _g + 96.0
	var bare := Color(0, 0, 0, 0)
	_prism(ring, _g - 0.5, _g + 5.4, DW_BLACK, bare, M_GLASS)
	_prism(ring, _g + 5.4, foot, AQ_RUST, bare, M_STONE)
	_prism(ring, foot, roof, AQ_GLASS, AQ_DECK, skin_use(S_DARK, Use.FLAT), M_STONE)
	_collide(ring)
	pocket_rings.append(ring)
	kit_night("flats_warm")
	var floors := floori((roof - foot) / DW_FLOOR)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		if a.distance_to(b) < 6.0:
			continue
		var w := kit_front_out(a, b, _out(ring, a, b))
		kit_flat(0.0) # Profile: flats_warm (the panes behind are the tower's own)
		if w > 24.0:
			_aq_long_side(w, foot, floors)
		else:
			_aq_narrow_end(w, foot, floors)
		_kbox(-0.2, w + 0.2, -0.4, 0.5, roof - 0.5, roof + 1.1 + 0.06 * (i % 3), AQ_RIB)
		for u: float in ([0.6, w - 0.6] if w < 24.0 else _spread(0.6, w - 0.6, 4)):
			_kbox(u - 0.16, u + 0.16, 0.45, 2.3, roof + 0.25, roof + 0.65, AQ_RIB)
	# The plant: a big white hall and two low ones along the tower's long axis.
	var c := _centre(ring)
	var longest := 0
	for i in ring.size():
		if ring[i].distance_to(ring[(i + 1) % ring.size()]) > ring[longest].distance_to(ring[(longest + 1) % ring.size()]):
			longest = i
	kit_front(ring[longest], ring[(longest + 1) % ring.size()])
	var l := _local(c)
	_lbox(l.x, l.y, 3.4, 2.7, roof, roof + 3.3, AQ_WHITE, M_STONE)
	_lbox(l.x - 7.4, l.y - 1.0, 2.2, 1.7, roof, roof + 1.7, DW_PLANT, M_STONE)
	_lbox(l.x + 7.6, l.y + 0.8, 2.4, 2.9, roof, roof + 1.2, AQ_WHITE, M_STONE)
	_crown_signs(ring, roof + 5.0, "ASBUDKA", AQ_SIGN, 3.6, 0.45)


func _aq_long_side(w: float, foot: float, floors: int) -> void:
	var n := maxi(2, roundi((w - 1.0) / 3.7))
	var bay := (w - 1.0) / n
	for k in n:
		var u0 := 0.5 + bay * k
		var u1 := u0 + bay
		var row := -((k * 2) % 5)
		var piece := k
		while row < floors:
			var from := maxi(row, 0)
			var to := mini(row + 4, floors)
			if to > from:
				var y0 := foot + DW_FLOOR * from + 0.12
				var y1 := foot + DW_FLOOR * to - 0.12
				var low := float(from) / floors < 0.35
				var col: Color = [AQ_RIB, AQ_RUST if low else AQ_GOLD, AQ_RIB, AQ_GOLD][piece % 4]
				var proud := 0.42 if piece % 2 == 0 else 0.30
				_kbox(u0 + 0.06, u0 + 0.5, -0.02, proud, y0, y1, col)
				_kbox(u1 - 0.42, u1 - 0.06, -0.02, proud - 0.04, y0, y1, col.darkened(0.06))
				_kquad(u0 + 0.5, u1 - 0.42, y1 - 0.42, y1, proud - 0.08, col)
			row += 5
			piece += 1
		if k % 2 == 1:
			for f in range(1, floors):
				var y := foot + DW_FLOOR * f
				_kbox(u0 + 0.52, u1 - 0.44, 0.0, 1.15, y - 0.1, y + 0.1, AQ_RIB.darkened(0.1))
				_kquad(u0 + 0.52, u1 - 0.44, y + 0.1, y + 1.12, 1.12, AQ_GLASS.lerp(Color.WHITE, 0.45))


func _aq_narrow_end(w: float, foot: float, floors: int) -> void:
	var ribs := maxi(3, roundi(w / 4.6) + 1)
	for k in ribs:
		var u := 0.35 + (w - 0.7) * k / (ribs - 1)
		_kbox(u - 0.34, u + 0.34, -0.02, 1.25 if k in [0, ribs - 1] else 0.95, foot + 0.05, foot + DW_FLOOR * floors + 0.6, AQ_RIB)
	for f in range(1, floors):
		var y := foot + DW_FLOOR * f
		_kbox(0.72, w - 0.72, 0.0, 0.82, y - 0.12, y + 0.12, AQ_RIB.darkened(0.12))
		_kquad(0.74, w - 0.74, y + 0.12, y + 1.1, 0.78, AQ_GLASS.lerp(Color.WHITE, 0.35))


## Przyokopowa 10: a three-storey brick tenement that stands empty, its windows walled up with pale
## blocks, the lowest ones boarded (photo 611989026860050). Nobody lives here: no lights.
func _build_wk_przyokopowa10(site: Dictionary) -> void:
	var ring := kit_ccw(_simplify(site["zone"][0], 0.7))
	_g = _ground_under(ring)
	var eave := _g + 10.9
	var brick := Color("#93604a")
	_prism(ring, _g - 0.8, _g + 0.9, Color("#8d8478"), Color.TRANSPARENT, M_STONE)
	_prism(ring, _g + 0.9, eave, brick, Color("#5c5a58"), M_STONE, M_STONE)
	kit_cornice_ring(ring, eave - 0.45, brick.darkened(0.12), 0.45, 0.35)
	kit_night("industrial")
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		if a.distance_to(b) < 4.0:
			continue
		var w := kit_front_out(a, b, _out(ring, a, b))
		kit_flat(0.0) # Profile: industrial (walled up, dark at night)
		for u: float in _spread(0.6, w - 0.6, maxi(1, roundi(w / 2.7))):
			for row in 3:
				var y := _g + 1.5 + 3.25 * row
				kit_segmental_panel(u, y, y + 1.65, 0.52, 0.18, brick.darkened(0.25),
						Color("#6d5b48") if row == 0 else Color("#b9b3a6"))
	kit_front(ring[0], ring[1])
	for at: Vector2 in [Vector2(-3100.0, 836.0), Vector2(-3096.0, 846.0)]:
		var l := _local(at)
		kit_chimney(l.x, l.y, eave - 0.02, 1.7, brick.darkened(0.1), 0.6)
	_collide(ring)
