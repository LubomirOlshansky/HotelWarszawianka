extends "res://scripts/landmarks/shared.gd"
## Four quiet houses in the east of 19. Dzielnica. The mapped podiums anchor their
## terraces and roofs on the terrain. See d19_east.md for the street coverage.

const D19E_AXIS := Vector2(0.942, -0.335)
const D19E_BASE := 4.3
const D19E_FLOOR := 3.3
const D19E_DECK := Color("#7e8082")
const D19E_PLANT := Color("#a3a5a1")
const D19E_GARDEN := Color("#677851")
const D19E_AMBER := Color("#d9b578")
const D19E_DISPLAY := Color("#b39570")
# Wall, frame or reveal, edge, and glass, sampled against the May lawn and plaza frames.
const H03_STONE := Color("#dddcd3")
const H03_REVEAL := Color("#9b8970")
const H03_GLASS := Color("#577785")
const H03_RAIL := Color("#839da3")
const H04_STONE := Color("#858984")
const H04_EDGE := Color("#cac7b9")
const H04_GLASS := Color("#62808a")
const H08_FRAME := Color("#343c3e")
const H08_EDGE := Color("#b7b8ac")
const H08_GLASS := Color("#466368")
const H12_FRAME := Color("#333e47")
const H12_EDGE := Color("#aeb8b9")
const H12_GLASS := Color("#3b5666")

# Each wing is [rect, upper storeys, bays on north/east/south/west, setback, plant groups, optional shared parapet].
# Shared rectangle edges sit on the same survey cut. Zero bays leaves massing on that face.
const H03_WINGS := [
	[Rect2(0, 0, 16.5, 21.9), 6, [0, 0, 0, 0], 0.0, 2, true],
	[Rect2(0, 21.9, 31.6, 16.5), 6, [0, 0, 10, 4], 0.0, 3, true],
	[Rect2(31.6, 21.9, 32.1, 16.5), 9, [0, 4, 10, 0], 0.0, 3],
	[Rect2(47.1, 0, 16.6, 21.9), 6, [0, 5, 0, 0], 0.0, 2],
]
const H04_WINGS := [
	[Rect2(-0.3, 10.2, 69.8, 6.7), 6, [0, 1, 0, 0], 0.0, 0],
	[Rect2(2.7, 1.2, 63.7, 9.0), 7, [0, 2, 0, 0], 0.0, 6],
]
const H08_WINGS := [
	[Rect2(-0.3, -1.4, 39.5, 15.6), 7, [0, 0, 0, 0], 0.9, 4],
	[Rect2(-0.3, 14.2, 15.6, 8.3), 4, [0, 0, 0, 0], 0.0, 0],
	[Rect2(-0.3, 22.5, 15.6, 33.4), 6, [0, 0, 0, 0], 0.9, 4],
	[Rect2(39.2, -1.4, 8.4, 15.6), 4, [0, 0, 0, 0], 0.0, 0],
	[Rect2(47.6, -1.4, 15.6, 33.4), 6, [0, 8, 0, 0], 0.85, 4],
	[Rect2(47.6, 32.0, 15.6, 8.4), 3, [0, 2, 0, 0], 0.0, 0],
	[Rect2(26.7, 40.4, 36.5, 15.5), 4, [0, 4, 8, 0], 0.8, 4],
]
const H12_WINGS := [
	[Rect2(-0.3, -1.4, 15.6, 45.4), 6, [0, 0, 0, 0], 0.9, 5],
	[Rect2(15.3, 28.4, 8.5, 15.6), 4, [0, 0, 0, 0], 0.0, 0],
	[Rect2(23.8, 28.4, 33.4, 15.6), 9, [0, 5, 0, 0], 0.8, 4],
	[Rect2(41.6, 20.0, 15.6, 8.4), 4, [0, 0, 0, 0], 0.0, 0],
	[Rect2(41.6, -1.4, 15.6, 21.4), 6, [0, 0, 0, 0], 0.8, 3],
]


func _build_d19_east(site: Dictionary) -> void:
	for part: Array in site["parts"]:
		# One mapped 4.3 m podium per house. H04's isolated roof parts are canopies.
		if part[1] != D19E_BASE or part[3] == "roof":
			continue
		match part[4]:
			"H03": _build_h03(part[0])
			"H04": _build_h04(part[0])
			"H08": _build_h08(part[0])
			"H12": _build_h12(part[0])


func _build_h03(podium: PackedVector2Array) -> void:
	var origin := Vector2(-2795.3, 669.6)
	_d19e_frame(origin)
	var ring := _lrect(Rect2(0, 0, 63.7, 38.4))
	_d19e_podium(podium, ring, H03_STONE, D19E_GARDEN)
	var width := kit_front(_d19e_at(origin, Vector2(0, 38.4)), _d19e_at(origin, Vector2(63.7, 38.4)))
	_d19e_storefront(width, 13, H03_GLASS, [1, 2, 6, 7, 10, 11])
	kit_front(_d19e_at(origin, Vector2(63.7, 38.4)), _d19e_at(origin, Vector2(63.7, 0)))
	kit_lobby(6.0, 8.4, 3.25, D19E_AMBER)
	_d19e_wings(origin, H03_WINGS, H03_STONE, H03_STONE.lightened(0.08), _h03_face)
	_d19e_frame(origin)
	var west_roof := _lpoly([[0.0, 0.0], [16.5, 0.0], [16.5, 21.9],
		[31.6, 21.9], [31.6, 38.4], [0.0, 38.4]])
	var west_top := _g + D19E_BASE + 6.0 * D19E_FLOOR
	kit_roof_parapet_ring(kit_ccw(west_roof), _ring_out(kit_ccw(west_roof), -0.29), west_top - 0.46, west_top - 0.46, west_top,
			H03_STONE.lightened(0.08), H03_STONE.lightened(0.19), true)


func _build_h04(podium: PackedVector2Array) -> void:
	var origin := Vector2(-2876.8, 719.9)
	_d19e_frame(origin)
	var ring := _lrect(Rect2(-0.3, 1.2, 69.8, 15.7))
	_d19e_podium(podium, ring, H04_STONE.darkened(0.2), D19E_DECK)
	kit_front(_d19e_at(origin, Vector2(69.5, 1.2)), _d19e_at(origin, Vector2(-0.3, 1.2)))
	for u: float in [3.5, 66.3]:
		kit_canopy(u, _g + D19E_BASE, 2.7, 1.2, H04_EDGE, H04_STONE)
	_d19e_wings(origin, H04_WINGS, H04_STONE, H04_EDGE, _h04_face)


func _build_h08(podium: PackedVector2Array) -> void:
	var origin := Vector2(-2855.5, 761.0)
	_d19e_frame(origin)
	var ring := _lpoly([[-0.3, -1.4], [63.2, -1.4], [63.2, 55.9], [26.7, 55.9],
		[26.7, 51.4], [15.3, 51.4], [15.3, 55.9], [-0.3, 55.9]])
	_d19e_podium(podium, ring, H08_FRAME, D19E_GARDEN)
	var width := kit_front(_d19e_at(origin, Vector2(63.2, 55.9)), _d19e_at(origin, Vector2(63.2, -1.4)))
	_d19e_storefront(width, 12, H08_GLASS, [0, 1, 3, 4, 7, 9])
	width = kit_front(_d19e_at(origin, Vector2(26.7, 55.9)), _d19e_at(origin, Vector2(63.2, 55.9)))
	_d19e_storefront(width, 8, H08_GLASS, [1, 2, 4])
	_d19e_wings(origin, H08_WINGS, H08_FRAME, H08_EDGE, _h08_face)
	_d19e_frame(origin)
	kit_terrace_rail(_lrect(Rect2(15.3, 48.0, 11.4, 3.4)), _g + D19E_BASE, 1.02, H08_GLASS, H08_EDGE, 0.16, [2])


func _build_h12(podium: PackedVector2Array) -> void:
	var origin := Vector2(-2838.0, 827.6)
	_d19e_frame(origin)
	var ring := _lpoly([[-0.3, -1.4], [15.3, -1.4], [15.3, 2.4], [41.6, 2.4],
		[41.6, -1.4], [57.2, -1.4], [57.2, 44.0], [-0.3, 44.0]])
	_d19e_podium(podium, ring, H12_FRAME, D19E_GARDEN)
	_d19e_wings(origin, H12_WINGS, H12_FRAME, H12_EDGE, _h12_face)
	_d19e_frame(origin)
	kit_terrace_rail(_lrect(Rect2(15.3, 2.4, 26.3, 26.0)), _g + D19E_BASE, 1.02, H12_GLASS, H12_EDGE, 0.16, [0])


func _d19e_frame(origin: Vector2) -> void:
	_o = origin
	_a = D19E_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	_mode = M_STONE


func _d19e_at(origin: Vector2, local: Vector2) -> Vector2:
	var axis := D19E_AXIS.normalized()
	return origin + axis * local.x + Vector2(-axis.y, axis.x) * local.y


func _d19e_podium(mapped: PackedVector2Array, ring: PackedVector2Array, wall: Color, deck: Color) -> void:
	_g = _ground_under(mapped)
	var rim := _g + D19E_BASE
	_prism(kit_ccw(ring), _g - 1.0, rim - 0.42, wall, Color.TRANSPARENT, M_STONE)
	_prism(kit_ccw(ring), rim - 0.42, rim, wall.lightened(0.10), deck, M_STONE, M_STONE)
	_collide(ring)
	pocket_rings.append(ring)


func _d19e_storefront(width: float, bays: int, glass: Color, display: Array[int]) -> void:
	var step := (width - 1.0) / bays
	kit_ledge(0.35, width - 0.35, _g + 3.62, 0.19, glass.darkened(0.52), 0.19)
	for bay in bays:
		var show := bay in display
		kit_display_window(0.5 + step * (bay + 0.5), _g + 0.25, _g + 3.5,
			step * 0.5 - 0.23, glass.darkened(0.54), D19E_DISPLAY if show else glass, show)


func _d19e_wings(origin: Vector2, wings: Array, wall: Color, edge: Color, dress: Callable) -> void:
	var membrane := D19E_DECK.darkened(0.07) if wall == H04_STONE else D19E_DECK
	if wall in [H08_FRAME, H12_FRAME]:
		membrane = D19E_DECK.lightened(0.06 if wall == H08_FRAME else 0.11)
	for wing: Array in wings:
		var rect: Rect2 = wing[0]
		var floors: int = wing[1]
		var base := _g + D19E_BASE
		var top := base + floors * D19E_FLOOR
		var inset: float = wing[3]
		var deck := top - (D19E_FLOOR if inset > 0.0 else 0.46)
		for side in 4:
			_d19e_exposed(origin, rect, side, base, deck, wings, wing[2][side], wall, edge, dress)
		_d19e_frame(origin)
		_cap(_lrect(rect), deck, membrane)
		var cap: Rect2 = rect.grow(-inset)
		if inset > 0.0:
			kit_terrace_rail(_lrect(rect), deck, 0.94, H08_GLASS if wall == H08_FRAME else H12_GLASS,
				edge, 0.14)
			for side in 4:
				var width := _d19e_front(origin, cap, side)
				dress.call(width, side, deck, top - 0.46, wing[2][side], wall, edge)
			_d19e_frame(origin)
			_cap(_lrect(cap), top - 0.46, membrane)
		if wing.size() == 5:
			kit_roof_parapet(cap, top - 0.46, top - 0.46, top, edge, edge.lightened(0.12), 0.29)
		_d19e_plant(cap, top - 0.46, wing[4])
		if wing[4] == 0 and wall in [H08_FRAME, H12_FRAME]:
			# Lower links have an open centre and a shallow planted strip along their court edge.
			_d19e_link_planter(cap, top - 0.46)


## The kit front for one edge of an orthogonal wing, starting at the outward-facing end.
func _d19e_front(origin: Vector2, rect: Rect2, side: int) -> float:
	var corners := [rect.position, Vector2(rect.end.x, rect.position.y), rect.end,
		Vector2(rect.position.x, rect.end.y)]
	return kit_front(_d19e_at(origin, corners[(side + 1) % 4]), _d19e_at(origin, corners[side]))


## Split at any adjoining wing and draw only the exposed wall above it.
func _d19e_exposed(origin: Vector2, rect: Rect2, side: int, base: float, top: float,
		wings: Array, bays: int, wall: Color, edge: Color, dress: Callable) -> void:
	var across := side % 2 == 0
	var lo := rect.position.x if across else rect.position.y
	var hi := rect.end.x if across else rect.end.y
	var cuts: Array[float] = [lo, hi]
	var covers: Array[Vector3] = []
	for wing: Array in wings:
		var other: Rect2 = wing[0]
		var adjacency := [rect.position.y - other.end.y, rect.end.x - other.position.x,
			rect.end.y - other.position.y, rect.position.x - other.end.x]
		if absf(adjacency[side]) > 0.01:
			continue
		var start := maxf(lo, other.position.x if across else other.position.y)
		var end := minf(hi, other.end.x if across else other.end.y)
		if end - start <= 0.02:
			continue
		cuts.append(start)
		cuts.append(end)
		var roof: float = base + wing[1] * D19E_FLOOR
		if wing[3] > 0.0:
			roof -= D19E_FLOOR
		covers.append(Vector3(start, end, roof))
	var width := _d19e_front(origin, rect, side)
	if covers.is_empty():
		dress.call(width, side, base, top, bays, wall, edge)
		return
	cuts.sort()
	for i in cuts.size() - 1:
		var start := cuts[i]
		var end := cuts[i + 1]
		if end - start <= 0.02:
			continue
		var mid := (start + end) * 0.5
		var bottom := base
		for cover in covers:
			if mid > cover.x and mid < cover.y:
				bottom = maxf(bottom, cover.z)
		if top - bottom > 0.02:
			var u0 := start - lo if side >= 2 else hi - end
			var u1 := end - lo if side >= 2 else hi - start
			kit_wall(u0, u1, bottom, top, edge if bottom > base and wall in [H08_FRAME, H12_FRAME] else wall, 0.0)
			_d19e_lean(u0, u1, bottom, top, wall)


## The courts and the far sides, no street in front of them: dark houses get a band of glass, a pale
## slab edge and a glass rail in every storey, light ones windows with a wood-lined loggia now and then.
func _d19e_lean(u0: float, u1: float, base: float, top: float, wall: Color) -> void:
	var rows := roundi((top - base) / D19E_FLOOR)
	if rows < 1 or u1 - u0 < 2.4 or top - base < 2.4:
		return
	kit_night("flats_warm")
	kit_flat(6.3, true, 0.35 if wall in [H08_FRAME, H12_FRAME] else 0.25) # Profile: flats_warm
	var dark := wall in [H08_FRAME, H12_FRAME]
	var glass: Color = {H08_FRAME: H08_GLASS, H12_FRAME: H12_GLASS, H04_STONE: H04_GLASS}.get(wall, H03_GLASS)
	var n := maxi(1, roundi((u1 - u0 - 0.7) / (3.3 if dark else 2.75)))
	var bay := (u1 - u0 - 0.7) / n
	for row in rows:
		var y := base + D19E_FLOOR * row
		for k in n:
			var u := u0 + 0.35 + bay * (k + 0.5)
			var wide := dark or (k * 2 + row) % 5 == 0
			var half := bay * (0.45 if dark else (0.43 if wide else 0.24))
			var low := y + (0.3 if wide else 0.75)
			if not dark:
				_kquad(u - half - 0.08, u + half + 0.08, low - 0.08, y + 2.83, _face + 0.055, H03_REVEAL if wide else wall.darkened(0.5))
			_kquad(u - half, u + half, low, y + 2.75, _face + 0.09, glass.darkened(0.25), _lit_flat(u, y + 1.0))
			if wide and not dark:
				_kquad(u - half, u + half, low, low + 0.95, _face + 0.13, H03_RAIL)
		if dark:
			var foot := y + (0.06 if row == 0 else -0.12)
			_kbox(u0 + 0.12, u1 - 0.12, _face - 0.02, _face + 0.62, foot, y + 0.14, D19E_PLANT)
			_kquad(u0 + 0.16, u1 - 0.16, y + 0.14, y + 1.12, _face + 0.58, glass.lightened(0.12))


func _h03_face(width: float, _side: int, base: float, top: float, bays: int,
		wall: Color, _edge: Color) -> void:
	if bays == 0:
		kit_wall(0.0, width, base, top, wall, 0.0)
		_d19e_lean(0.0, width, base, top, wall)
		return
	kit_night("flats_warm")
	kit_flat(6.4, true, 0.25) # Profile: flats_warm
	var rows := roundi((top - base) / D19E_FLOOR)
	var start := base
	for row in rows:
		var bottom := base + row * D19E_FLOOR + 0.38
		var head := bottom + 2.35
		kit_wall(0.0, width, start, bottom, wall, 0.0)
		var rhythm: Array = []
		var types: Array = [[1, 2, 1, 2, 1, 2, 1, 1, 2, 1], [3, 1, 1, 2, 1, 1, 2, 1, 2, 1],
			[1, 1, 2, 1, 3, 1, 2, 1, 1, 2], [2, 1, 1, 3, 1, 2, 1, 2, 1, 1]]
		for bay in bays:
			rhythm.append(types[posmod(row + bays, types.size())][bay])
		var centres := kit_rhythm(0.55, width - 0.55, rhythm)
		var cursor := 0.0
		for bay in bays:
			var u := centres[bay]
			var left := 0.55 if bay == 0 else (centres[bay - 1] + u) * 0.5
			var right := width - 0.55 if bay == bays - 1 else (centres[bay + 1] + u) * 0.5
			var hw := minf((minf(u - left, right - u) - 0.12), [0.0, 0.63, 1.35, 2.38][rhythm[bay]])
			if rhythm[bay] == 1:
				kit_casement(u, bottom + 0.19, 1.95, hw, H03_REVEAL.darkened(0.36), H03_GLASS, Bars.NONE, false)
			else:
				kit_wall(cursor, u - hw, bottom, head, wall, 0.0)
				kit_lattice_loggia(u, bottom, head - bottom, hw, H03_REVEAL,
					H03_REVEAL.darkened(0.40), H03_RAIL, H03_GLASS, rhythm[bay], 0.18, 0.16, true, 0.89)
				cursor = u + hw
		kit_wall(cursor, width, bottom, head, wall, 0.0)
		start = head
	kit_wall(0.0, width, start, top, wall, 0.0)


func _h04_face(width: float, _side: int, base: float, top: float, bays: int,
		wall: Color, edge: Color) -> void:
	kit_wall(0.0, width, base, top, wall, 0.0)
	if bays == 0:
		_d19e_lean(0.0, width, base, top, wall)
		return
	kit_night("flats_warm")
	kit_flat(5.8, true, 0.25) # Profile: flats_warm
	kit_proud_block(width - 0.48, width - 0.06, 0.18, base, top, edge)
	var centres := kit_rhythm(0.3, width - 0.57, [1, 1] if bays == 2 else [1])
	for row in roundi((top - base) / D19E_FLOOR):
		var floor_y := base + row * D19E_FLOOR
		for u in centres:
			kit_framed_loggia(u, floor_y + 0.31, 2.50, minf(1.79, width * 0.33),
				wall.darkened(0.32), wall.darkened(0.25), H04_GLASS, H04_GLASS, 2)


func _h08_face(width: float, side: int, base: float, top: float, bays: int,
		wall: Color, edge: Color) -> void:
	_d19e_glazed_face(width, base, top, bays, wall, edge, H08_GLASS, 1.05 if side == 1 else 0.85, true)


func _h12_face(width: float, _side: int, base: float, top: float, bays: int,
		wall: Color, edge: Color) -> void:
	_d19e_glazed_face(width, base, top, bays, wall, edge, H12_GLASS, 0.74, false)


func _d19e_glazed_face(width: float, base: float, top: float, bays: int, wall: Color,
		edge: Color, glass: Color, depth: float, stagger: bool) -> void:
	kit_wall(0.0, width, base, top, wall, 0.0)
	if bays == 0:
		_d19e_lean(0.0, width, base, top, wall)
		return
	kit_night("flats_warm")
	kit_flat(6.3, true, 0.25) # Profile: flats_warm
	for row in roundi((top - base) / D19E_FLOOR):
		var y := base + row * D19E_FLOOR
		kit_ribbon(0.29, width - 0.29, y + 0.31, 2.47, (width - 0.58) / bays, wall, glass)
		kit_balcony_run(0.12, width - 0.12, y + 0.21, Rail.SCREEN, glass,
			edge, depth, wall)
		var rhythm: Array = []
		for bay in bays:
			rhythm.append(1.0 + 0.30 * float(stagger and (bay + row) % 3 == 0))
		var fins := kit_rhythm(0.33, width - 0.33, rhythm)
		for bay in range(1, bays):
			var u := (fins[bay - 1] + fins[bay]) * 0.5
			kit_proud_block(u - 0.047, u + 0.047, depth + 0.04, y + 1.27, y + 2.96, wall)


func _d19e_plant(rect: Rect2, y: float, groups: int) -> void:
	if groups == 0:
		return
	var along_u := rect.size.x > rect.size.y
	var length := rect.size.x if along_u else rect.size.y
	var breadth := rect.size.y if along_u else rect.size.x
	var step := (length - 4.0) / groups
	var middle := rect.get_center()
	var axis := Vector2.RIGHT if along_u else Vector2.DOWN
	var cross := Vector2.DOWN if along_u else Vector2.RIGHT
	var offset := minf(2.25, breadth * 0.24)
	for i in groups:
		var along := -length * 0.5 + 2.0 + step * (i + 0.5)
		var long_half := minf(step * 0.39, 3.8)
		for side: float in [-1.0, 1.0]:
			var centre := middle + axis * along + cross * offset * side
			var h := 1.25 if side < 0.0 and i in [0, groups - 1] else 0.76
			_lbox(centre.x, centre.y, long_half if along_u else 1.06, 1.06 if along_u else long_half,
					y, y + h, D19E_PLANT)
	var duct := length * 0.5 - 2.0
	_lbox(middle.x, middle.y, duct if along_u else 0.48, 0.48 if along_u else duct,
			y, y + 0.50, D19E_PLANT.darkened(0.18))


func _d19e_link_planter(rect: Rect2, y: float) -> void:
	var c := rect.get_center()
	var along_u := rect.size.x > rect.size.y
	_lbox(c.x, c.y, 2.2 if along_u else 0.6, 0.6 if along_u else 2.2,
		y, y + 0.36, D19E_DECK, M_STONE, D19E_GARDEN)
