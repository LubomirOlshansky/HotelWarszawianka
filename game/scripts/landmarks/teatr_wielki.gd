extends "res://scripts/landmarks/shared.gd"
## Teatr Wielki, Plac Teatralny 1. Plan from the mapped parts, silhouette and eaves
## from LoD2 and the lane orbit. The measured Focha frame keeps +v towards Focha.
## See docs/landmarks/specs/teatr.md and refs/teatr/teatr_parts_uv.txt.

const OPERA_O := Vector2(-903.1, -952.5)
const OPERA_U := Vector2(0.7956, -0.6058)
const OPERA_V := Vector2(0.6058, 0.7956)
const OPERA_WALL := Color("#ebe7dc")
const OPERA_WHITE := Color("#efece4")
const OPERA_TRIM := Color("#f3e9d4")
const OPERA_BASE := Color("#c8bdab")
const OPERA_RELIEF := Color("#c9baa0")
const OPERA_RED := Color("#6b3a2c")
const OPERA_GLASS := Color("#343944")
const OPERA_IRON := Color("#3e413e")
const OPERA_FLAT := Color("#6a6e72")
const OPERA_COPPER := Color("#6f8a78")
const OPERA_NE_COPPER := Color("#8db79c")
const OPERA_DOME := Color("#69746a")
const OPERA_DECK_PALE := Color("#8b8d8c")
const OPERA_DECK_WARM := Color("#6b6460")
const OPERA_DECK_DARK := Color("#3f4347")
const OPERA_BRONZE := Color("#3b4640")
const OPERA_CAPITAL := Color("#5d5a50")
const OPERA_LAMP := Color("#e7b679")
const OPERA_LOBBY := Color("#9a7049")

enum Street { MAIN, LINK, WING, END }

const OPERA_BAYS := [0.0, 8.9, 17.6, 26.5, 35.0, 43.8, 52.5, 61.3, 69.9, 78.7, 87.5, 96.4]
# Centroids of the real shaft outlines. The narrow third bay spacing is different on each end.
const OPERA_FOCHA := [
	[Vector2(0.59, -0.62), Vector2(3.10, -0.59), Vector2(5.73, -0.50), Vector2(8.32, -0.51)],
	[Vector2(9.51, -0.52), Vector2(11.79, -0.48), Vector2(14.59, -0.46), Vector2(17.01, -0.43)],
	[Vector2(18.24, -0.44), Vector2(20.75, -0.43), Vector2(23.37, -0.37), Vector2(25.98, -0.36)],
	[Vector2(27.12, -0.30), Vector2(29.40, -0.30), Vector2(32.00, -0.28), Vector2(34.43, -0.24)],
	[Vector2(35.56, -0.26), Vector2(38.07, -0.23), Vector2(40.70, -0.15), Vector2(43.29, -0.15)],
	[Vector2(44.38, -0.20), Vector2(46.68, -0.14), Vector2(49.45, -0.12), Vector2(51.92, -0.10)],
	[Vector2(53.00, -0.03), Vector2(55.51, 0.00), Vector2(58.14, 0.09), Vector2(60.75, 0.06)],
	[Vector2(61.88, 0.05), Vector2(64.08, 0.09), Vector2(66.86, 0.09), Vector2(69.30, 0.17)],
	[Vector2(70.44, 0.18), Vector2(72.95, 0.20), Vector2(75.57, 0.29), Vector2(78.18, 0.27)],
	[Vector2(79.36, 0.26), Vector2(81.67, 0.28), Vector2(84.43, 0.30), Vector2(86.89, 0.36)],
	[Vector2(88.04, 0.36), Vector2(90.56, 0.39), Vector2(93.20, 0.47), Vector2(95.79, 0.46)],
]
const OPERA_NW_ORDER := [
	Vector2(37.62, -150.70), Vector2(40.18, -150.57), Vector2(42.72, -150.44),
	Vector2(45.27, -150.33), Vector2(47.85, -150.18), Vector2(50.42, -150.07),
	Vector2(52.97, -149.93), Vector2(55.52, -149.84), Vector2(58.09, -149.69),
	Vector2(60.66, -149.57), Vector2(37.62, -148.03), Vector2(60.54, -146.94),
]
const OPERA_PORCH := [
	Vector2(45.13, -156.14), Vector2(47.75, -156.03), Vector2(50.62, -155.86), Vector2(53.52, -155.73),
]
const OPERA_WEST_ARCADE := [
	Vector2(27.00, -134.33), Vector2(24.01, -134.27), Vector2(21.05, -134.21), Vector2(18.03, -134.17),
	Vector2(15.07, -134.11), Vector2(12.07, -134.06), Vector2(9.09, -134.00), Vector2(6.11, -133.95),
	Vector2(3.11, -133.91), Vector2(0.15, -133.83), Vector2(-2.86, -133.81), Vector2(-5.84, -133.73),
	Vector2(-8.81, -133.70), Vector2(-11.82, -133.62), Vector2(-14.79, -133.59), Vector2(-17.79, -133.54),
	Vector2(-20.76, -133.49), Vector2(-23.77, -133.42), Vector2(-26.72, -133.38), Vector2(-29.72, -133.32),
	Vector2(-32.69, -133.27), Vector2(-35.68, -133.21),
]
const OPERA_EAST_ARCADE := [
	Vector2(132.52, -128.56), Vector2(129.54, -128.76), Vector2(126.54, -128.94), Vector2(123.59, -129.15),
	Vector2(120.61, -129.33), Vector2(117.63, -129.54), Vector2(114.67, -129.73), Vector2(111.67, -129.96),
	Vector2(108.72, -130.16), Vector2(105.72, -130.34), Vector2(102.75, -130.54), Vector2(99.77, -130.72),
	Vector2(96.80, -130.94), Vector2(93.81, -131.12), Vector2(90.86, -131.33), Vector2(87.87, -131.51),
	Vector2(84.90, -131.72), Vector2(81.93, -131.94), Vector2(78.94, -132.13), Vector2(75.95, -132.33),
	Vector2(72.99, -132.52), Vector2(70.32, -132.68),
]
const OPERA_MAIN := [
	Vector2(0, -1.65), Vector2(96.4, -1.65), Vector2(96.77, -1.69), Vector2(97.21, -1.91),
	Vector2(97.57, -2.31), Vector2(98.11, -2.62), Vector2(99, -2.72),
	Vector2(99.2, -56), Vector2(99.35, -70.72), Vector2(79.82, -71),
	Vector2(80.18, -112.28), Vector2(69.68, -112.73), Vector2(69.65, -121.44),
	Vector2(27.52, -121.48), Vector2(27.62, -113.64), Vector2(-27.62, -112.59),
	Vector2(-15.85, -66.95), Vector2(-2.23, -66.55), Vector2(-2.4, -3.4),
	Vector2(-1.58, -3.28), Vector2(-0.91, -2.85), Vector2(-0.46, -2.27),
]
const OPERA_BACK := [
	Vector2(7.1, -6.8), Vector2(18.3, -6.8), Vector2(22.9, -8.7), Vector2(32.1, -11.8),
	Vector2(41.8, -13.4), Vector2(48.8, -13.72), Vector2(56.4, -13.2), Vector2(66, -11.4),
	Vector2(75.3, -8.1), Vector2(79.7, -5.9), Vector2(89.4, -5.8), Vector2(89.8, -61.7),
	Vector2(7.3, -62.8),
]
const OPERA_TOWER := [Vector2(27.7, -31.6), Vector2(68.3, -31.1), Vector2(68.5, -63.9), Vector2(27.9, -64.4)]
## Light wells sunk 4 to 6 m into the decks, (u, v, width, depth), read from the 3D view's top.
const OPERA_DECK_WELLS := [
	Rect2(1.6, -89.8, 10.6, 13.6), Rect2(14.4, -89.8, 5.6, 15.6), Rect2(45.3, -6.4, 7.4, 3.5),
]
const OPERA_BACK_WELLS := [Rect2(73.0, -58.8, 13.0, 33.2), Rect2(21.6, -17.4, 8.6, 4.6)]
const OPERA_DOME_WELL := [Rect2(28.6, -98.2, 40.2, 34.0)]
const OPERA_COURT := [Vector2(92.5, -78.9), Vector2(114.5, -78.7), Vector2(122.9, -109.7), Vector2(93.1, -111.6)]


func _opera_at(p: Vector2) -> Vector2:
	return OPERA_O + p.x * OPERA_U + p.y * OPERA_V


func _opera_ring(points: Array) -> PackedVector2Array:
	var ring := PackedVector2Array()
	for p: Vector2 in points:
		ring.append(_opera_at(p))
	return kit_ccw(ring)


func _opera_rect(u0: float, u1: float, v0: float, v1: float) -> PackedVector2Array:
	return _opera_ring([Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1), Vector2(u0, v1)])


func _opera_front(a: Vector2, b: Vector2) -> float:
	return kit_front(_opera_at(a), _opera_at(b))


func _opera_base(ring: PackedVector2Array) -> float:
	var low := INF
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var samples := maxi(1, ceili(a.distance_to(b) / 5.0))
		for k in samples:
			var p := a.lerp(b, float(k) / samples)
			low = minf(low, map.terrain_height(p.x, p.y))
	return low - 0.2


func _opera_mass(ring: PackedVector2Array, top: float, wall := OPERA_WALL, roof := OPERA_FLAT) -> void:
	_prism(ring, _opera_base(ring), _g + top, wall, roof, M_STONE, M_STONE)
	_collide(ring)


func _opera_solid_post(u: float, v: float, r: float, y0: float, y1: float, order: Order) -> void:
	kit_column(u, v, y0, y1, OPERA_WALL, r, order)
	_collide(_circle(_w(u, v), r, 6))


func _build_teatr(_site: Dictionary) -> void:
	var porch := _opera_at(Vector2(49, -155))
	_g = map.terrain_height(porch.x, porch.y)
	_mode = M_STONE
	_flood = false
	kit_night("public_dark")
	var courts := _holes
	_opera_open(OPERA_DECK_WELLS)
	_opera_mass(_opera_ring(OPERA_MAIN), 23.8)
	_holes = courts
	_opera_wells(OPERA_DECK_WELLS, 23.8, 18.6, OPERA_DECK_DARK)
	_opera_focha()
	_opera_stage()
	_opera_sides()
	_opera_decks()
	_opera_court()
	kit_flood(FLOOD_WARM)
	_opera_portico()
	_opera_wing(false)
	_opera_wing(true)
	_flood = false
	_opera_square_statues()


func _opera_focha() -> void:
	var g := _g
	_opera_front(Vector2(0, 0), Vector2(96.4, 0))
	var widths: Array = []
	for i in OPERA_BAYS.size() - 1:
		widths.append(OPERA_BAYS[i + 1] - OPERA_BAYS[i])
	var centres := kit_rhythm(0, 96.4, widths)
	for i in centres.size():
		var lo: float = OPERA_BAYS[i]
		var hi: float = OPERA_BAYS[i + 1]
		var c: float = centres[i]
		var giant := i % 2 == 0
		var axes: Array = OPERA_FOCHA[i]
		var foot := _opera_base(_rect(c, -0.62, (hi - lo) * 0.5, 0.72))
		if giant:
			var front: float = axes[1].y + 0.45
			kit_face(front)
			kit_arch_wall([c], lo + 0.035, hi - 0.035, g + 3.65, g + 7.0, 1.63,
					front + 1.65, OPERA_WALL, OPERA_BASE)
			kit_face(-1.65)
			for pier: Vector2 in [Vector2(lo + 0.035, c - 1.63), Vector2(c + 1.63, hi - 0.035)]:
				var depth := front + 1.65
				kit_proud_block(pier.x, pier.y, depth, foot, g + 3.65, OPERA_WALL)
				_collide(_rect((pier.x + pier.y) * 0.5, front - depth * 0.5, (pier.y - pier.x) * 0.5, depth * 0.5))
				kit_face(front)
				kit_joints(pier.x, pier.y, g + 0.2, g + 3.43, pier.y - pier.x, 0.8, OPERA_BASE)
				kit_shade(pier.x, pier.y, g + 3.65, 0.19, OPERA_BASE, 0.07)
				kit_face(-1.65)
			kit_round_window(_w(c, -1.65), _a, _b, g + 0.25, g + 3.58, 1.57,
					OPERA_BASE, OPERA_GLASS, 0.14, M_GLASS)
			kit_face(-1.16)
			kit_proud_block(lo + 0.04, hi - 0.04, 1.67 + axes[1].y, g + 7.03, g + 7.68, OPERA_TRIM, 1)
			kit_proud_block(lo + 0.04, hi - 0.04, 1.88 + axes[1].y, g + 19.55, g + 20.25, OPERA_TRIM)
			for p: Vector2 in axes:
				kit_column(p.x, p.y, g + 7.68, g + 19.55, OPERA_WALL, 0.45, Order.FLUTED_CORINTHIAN)
		else:
			kit_face(-1.65)
			kit_proud_block(lo + 0.05, hi - 0.05, 2.74 + axes[1].y,
					g + 7.48, g + 7.68, OPERA_TRIM, 1)
			for p: Vector2 in axes:
				_opera_solid_post(p.x, p.y, 0.38, foot, g + 7.50, Order.ARCADE)
		kit_face(-1.65)
		for j in 3:
			var x: float = (axes[j].x + axes[j + 1].x) * 0.5
			if not giant:
				kit_shop_pane(x, g + 0.4, g + 3.45, 0.59, OPERA_RED, OPERA_GLASS)
				kit_hooded_pane(x, g + 4.45, 1.2, 0.38, OPERA_RED, OPERA_GLASS)
			if i in [3, 7]:
				kit_use(Use.LOBBY)
			kit_lesenes(x, x, g + 8.96, g + 14.7, 1, OPERA_BASE, 1.86)
			kit_face(-1.62)
			kit_hooded_pane(x, g + 9.25, 5.3, 0.67, OPERA_RED, OPERA_GLASS, OPERA_TRIM)
			kit_face(-1.65)
			kit_night("public_dark")
			kit_hooded_pane(x, g + 16.1, 1.55, 0.64, OPERA_RED, OPERA_GLASS)
		kit_face((0.42 if giant else 1.05) + axes[1].y)
		kit_railing(lo + 0.16, hi - 0.16, g + 7.68, g + 8.70, OPERA_IRON, 1.21, 0.07)

	kit_face(-1.65)
	kit_shade(0.0, 96.4, g + 20.13, 0.42, OPERA_BASE)
	kit_cornice(-0.08, 96.48, g + 20.53, OPERA_TRIM, 0.58, 1.50)
	kit_attic(0, 96.4, g + 21.11, OPERA_WALL, 3.72, Attic.WALL)


func _opera_stage() -> void:
	var g := _g
	var back := _opera_ring(OPERA_BACK)
	var courts := _holes
	_opera_open(OPERA_BACK_WELLS)
	_prism(back, g + 23.74, g + 33.14, OPERA_WHITE, OPERA_FLAT, M_STONE, M_STONE)
	_holes = courts
	_opera_wells(OPERA_BACK_WELLS, 33.14, 27.4, OPERA_DECK_PALE)
	for i in OPERA_BACK.size():
		var width := kit_front_out(back[i], back[(i + 1) % back.size()], _out(back, back[i], back[(i + 1) % back.size()]))
		kit_shade(0.035, width - 0.035, g + 28.0, 0.19, OPERA_WHITE, 0.055)
	kit_ledge_ring(back, g + 32.65, 0.45, OPERA_WHITE, 0.49)
	for ends: Vector2i in [Vector2i(10, 11), Vector2i(12, 0)]:
		var side := _opera_front(OPERA_BACK[ends.x], OPERA_BACK[ends.y])
		kit_panes(_spread(3.0, side - 3.0, 11), [g + 30.8], 1.5, 1.0, OPERA_GLASS, 0.05, false)
	var tower := _opera_ring(OPERA_TOWER)
	_prism(tower, g + 33.04, g + 48.65, OPERA_WHITE, OPERA_FLAT, M_STONE, M_STONE)
	kit_moulded_cornice_ring(tower, g + 47.82, 0.83, 0.68, OPERA_BASE, OPERA_TRIM, OPERA_WHITE)
	for i in OPERA_TOWER.size():
		var span := _opera_front(OPERA_TOWER[i], OPERA_TOWER[(i + 1) % OPERA_TOWER.size()])
		if i == 0:
			var gap := span * 0.5
			kit_blind_arch(gap, g + 35.0, g + 39.1, 7.1, Color("#ded4bc"), OPERA_TRIM, 0.56)
			kit_lesenes(1.1, gap - 8.25, g + 34.4, g + 47.65, 4, OPERA_WHITE.darkened(0.10), 0.63)
			kit_lesenes(gap + 8.25, span - 1.1, g + 34.4, g + 47.65, 4, OPERA_WHITE.darkened(0.10), 0.63)
		else:
			kit_lesenes(1.0, span - 1.0, g + 34.4, g + 47.65, 9, OPERA_WHITE.darkened(0.12), 0.59)
	var drum := _opera_ring([Vector2(22.4, -62.5), Vector2(74, -61.9), Vector2(74.5, -98.7),
			Vector2(22.9, -99.9)])
	courts = _holes
	_opera_open(OPERA_DOME_WELL)
	_prism(drum, g + 23.74, g + 28.8, OPERA_WHITE, OPERA_FLAT, M_STONE, M_STONE)
	_holes = courts
	# The dome stands free in its well on a low white drum, as the 3D view shows.
	_opera_wells(OPERA_DOME_WELL, 28.8, 23.8, Color.TRANSPARENT)
	var side := _opera_front(Vector2(74.0, -61.9), Vector2(74.5, -98.7))
	kit_panes(_spread(4.0, side - 2.0, 11), [g + 25.4], 1.3, 1.5, OPERA_GLASS, 0.05, false)
	var profile := [Vector2(1.0, 23.8), Vector2(1.0, 29.7), Vector2(1.03, 29.75), Vector2(0.95, 31.4),
			Vector2(0.77, 33.5), Vector2(0.5, 35.1), Vector2(0.2, 35.9)]
	var last := PackedVector2Array()
	for j in profile.size():
		var ring := PackedVector2Array()
		for i in 20:
			var angle := TAU * i / 20.0
			ring.append(_opera_at(Vector2(48.5, -81.4) + Vector2(cos(angle), sin(angle)) * 16.5 * profile[j].x))
		if j > 0 and j != 2:
			_frustum(last, g + profile[j - 1].y, ring, g + profile[j].y,
					OPERA_WHITE if j == 1 else OPERA_DOME.lightened(0.05 * (j % 2)))
		last = ring
	_pyramid(last, g + 35.9, g + 36.15, OPERA_DOME)
	var lower := [Vector2(34, -115.12), Vector2(63.15, -114.65), Vector2(62.89, -99), Vector2(33.7, -99.62)]
	var upper := [Vector2(43.1, -109.4), Vector2(54.1, -109.1), Vector2(54, -105.2), Vector2(42.9, -105.4)]
	_prism(_opera_ring(lower), g + 23.76, g + 30.9, OPERA_WHITE, Color.TRANSPARENT, M_STONE)
	_opera_front(Vector2.ZERO, Vector2.RIGHT)
	for i in lower.size():
		var j := (i + 1) % lower.size()
		kit_seamed_pitch(Vector3(lower[i].x, g + 30.9, lower[i].y), Vector3(lower[j].x, g + 30.9, lower[j].y),
				Vector3(upper[i].x, g + 34.8, upper[i].y), Vector3(upper[j].x, g + 34.8, upper[j].y), OPERA_COPPER, 12.5)
	_prism(_opera_ring(upper), g + 34.8, g + 36, OPERA_WHITE, OPERA_FLAT, M_STONE, M_STONE)


## Marks the wells of the next deck, so its cap leaves them open.
func _opera_open(wells: Array) -> void:
	_holes = []
	for r: Rect2 in wells:
		_holes.append(_opera_rect(r.position.x, r.end.x, r.position.y, r.end.y))


## White walls down to a floor inside every well.
func _opera_wells(wells: Array, deck: float, floor_y: float, floor_col: Color) -> void:
	for r: Rect2 in wells:
		var ring := _opera_rect(r.position.x, r.end.x, r.position.y, r.end.y)
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			_wall(a, b, _g + floor_y, _g + deck, -_out(ring, a, b), OPERA_WHITE)
		if floor_col.a > 0.0:
			_cap(ring, _g + floor_y, floor_col)


## The roofscape read from the 3D view's top: stepped decks behind white parapets, skylights, the
## fan field beside the hall and the teal glass over the back block. From the driving camera the
## roofs are the largest face of the house.
func _opera_decks() -> void:
	var g := _g
	_opera_front(Vector2.ZERO, Vector2.RIGHT)
	# The three decks between the Wierzbowa wing and the dome.
	for deck: Array in [
		[[Vector2(-26.2, -111.4), Vector2(-0.7, -112.0), Vector2(-0.7, -91.6), Vector2(-21.4, -91.6)], 25.5, OPERA_FLAT],
		[[Vector2(-21.0, -90.8), Vector2(-0.7, -90.8), Vector2(-0.7, -81.6), Vector2(-18.8, -81.6)], 24.5, OPERA_DECK_PALE.darkened(0.2)],
		[[Vector2(-18.5, -81.0), Vector2(-0.7, -81.0), Vector2(-0.7, -67.8), Vector2(-15.2, -67.8)], 25.0, OPERA_FLAT.darkened(0.12)],
	]:
		_prism(_opera_ring(deck[0]), g + 23.74, g + deck[1], OPERA_WHITE, deck[2], M_STONE, M_STONE)
	kit_roof_parapet(Rect2(0.8, -112.8, 21.4, 21.8), g + 27.0, g + 27.09, g + 27.95, OPERA_WHITE, OPERA_TRIM, 0.5)
	_prism(_opera_rect(1.3, 21.7, -112.3, -91.5), g + 27.0, g + 27.12, OPERA_WHITE, OPERA_DECK_WARM, M_STONE, M_STONE)
	# The long deck over the scene store, the pale gutter beside the tower and the raised south deck.
	_prism(_opera_rect(8.0, 20.8, -61.6, -18.6), g + 33.1, g + 34.1, OPERA_WHITE, OPERA_FLAT.darkened(0.08), M_STONE, M_STONE)
	_prism(_opera_rect(21.6, 26.4, -61.6, -31.0), g + 33.1, g + 33.22, OPERA_WHITE, Color("#a8a190"), M_STONE, M_STONE)
	_prism(_opera_rect(28.4, 68.0, -30.6, -15.0), g + 33.1, g + 33.9, OPERA_WHITE, OPERA_DECK_PALE.darkened(0.14), M_STONE, M_STONE)
	_prism(_opera_rect(73.6, 85.4, -41.8, -26.2), g + 27.3, g + 29.4, OPERA_WHITE, Color("#b9b4a6"), M_STONE, M_STONE)
	# Shallow trays along both side decks.
	for tray: Rect2 in [Rect2(-1.0, -49.6, 5.4, 4.6), Rect2(-1.0, -25.6, 5.4, 4.6), Rect2(92.0, -58.0, 5.4, 6.4),
			Rect2(92.0, -36.6, 5.4, 4.6)]:
		_prism(_opera_rect(tray.position.x, tray.end.x, tray.position.y, tray.end.y), g + 23.74, g + 24.3,
				OPERA_WHITE, OPERA_DECK_PALE, M_STONE, M_STONE)
	# White skylights, dark hatches of the tower, huts and vents: (u, v, half u, half v, foot, top, colour).
	for box: Array in [
		[10.8, -102.5, 2.3, 2.1, 27.1, 28.4, OPERA_WHITE], [-14.2, -99.5, 1.1, 1.9, 25.4, 26.5, OPERA_WHITE],
		[-3.4, -99.6, 1.4, 1.2, 25.4, 26.3, OPERA_WHITE], [-13.0, -86.0, 1.2, 1.0, 24.4, 25.6, OPERA_DECK_PALE],
		[-6.0, -74.0, 1.6, 1.2, 24.9, 26.2, OPERA_DECK_PALE], [-12.5, -69.8, 1.7, 0.9, 24.9, 25.9, OPERA_DECK_PALE],
		[6.4, -79.6, 3.4, 3.4, 18.6, 25.3, OPERA_WHITE], [77.2, -110.2, 2.5, 1.7, 23.7, 26.4, OPERA_WHITE],
		[49.4, -57.0, 4.1, 3.0, 48.6, 49.5, OPERA_DECK_DARK], [49.4, -36.0, 4.1, 3.2, 48.6, 49.5, OPERA_DECK_DARK],
		[37.0, -50.0, 0.8, 0.7, 48.6, 49.5, OPERA_WHITE], [61.5, -50.0, 0.8, 0.7, 48.6, 49.5, OPERA_WHITE],
		[79.5, -14.0, 6.2, 2.7, 33.1, 33.8, Color("#2f9482")], [81.5, -8.6, 2.2, 1.2, 33.1, 34.5, OPERA_DECK_PALE],
		[6.0, -4.2, 4.4, 0.6, 23.7, 24.2, OPERA_WHITE], [22.6, -4.8, 3.4, 1.5, 23.7, 24.1, OPERA_DECK_PALE],
		[83.0, -4.0, 6.6, 0.6, 23.7, 24.2, OPERA_WHITE], [2.0, -58.6, 1.9, 1.6, 23.7, 25.6, OPERA_WHITE],
	]:
		_lbox(box[0], box[1], box[2], box[3], g + box[4], g + box[5], box[6], M_STONE, (box[6] as Color).lightened(0.06))
	for u: float in [68.9, 72.4]:
		for v: float in [-111.0, -107.6, -104.2, -101.4]:
			_lbox(u, v, 1.2, 1.2, g + 23.7, g + 24.7, OPERA_DECK_DARK, M_STONE, OPERA_DECK_DARK.darkened(0.3))
	for at: Vector2 in [Vector2(86, -78), Vector2(89.5, -81.5), Vector2(85, -84.5)]:
		_lbox(at.x, at.y, 0.6, 0.6, g + 21.85, g + 22.9, OPERA_WHITE, M_STONE)


func _opera_sides() -> void:
	var g := _g
	# The lower links step away from the walls of the 24 m main block.
	_opera_mass(_opera_ring([Vector2(-2.28, -66.61), Vector2(-15.91, -67.07),
			Vector2(-19.97, -57.47), Vector2(-2.17, -57.05)]), 21.1)
	_opera_mass(_opera_ring([Vector2(99.18, -56.02), Vector2(117.05, -55.74),
			Vector2(112.22, -70.25), Vector2(99.33, -70.76)]), 20.5)
	_opera_mass(_opera_ring([Vector2(0.23, -113.16), Vector2(22.39, -113.61),
			Vector2(22.85, -90.62), Vector2(0.5, -90.64)]), 27.05, OPERA_WHITE)
	_opera_mass(_opera_ring([Vector2(80.17, -112.29), Vector2(93.1, -111.6),
			Vector2(92.5, -78.9), Vector2(114.5, -78.7), Vector2(112.2, -70.19), Vector2(79.95, -71.02)]),
			21.9, OPERA_WHITE)
	# The first 9.5 m on the west are behind the low link. Its exposed end
	# faces Focha, while the sloping main wall beyond is inside the copper wing.
	var span := _opera_front(Vector2(-2.23, -66.55), Vector2(-2.4, -3.4))
	_opera_street_rows(span, Street.MAIN, false, 9.55)
	span = _opera_front(Vector2(-19.97, -57.47), Vector2(-2.17, -57.05))
	_opera_street_rows(span, Street.LINK, false)
	span = _opera_front(Vector2(99, -2.72), Vector2(99.2, -56))
	_opera_street_rows(span, Street.MAIN, true)
	span = _opera_front(Vector2(99.18, -56.02), Vector2(117.05, -55.74))
	_opera_street_rows(span, Street.LINK, true)
	# Near the concave Focha returns the courses follow the sweep of the stone.
	for i in [1, 2, 3, 4, 5, 18, 19, 20, 21]:
		var a: Vector2 = OPERA_MAIN[i]
		var b: Vector2 = OPERA_MAIN[(i + 1) % OPERA_MAIN.size()]
		if a.distance_to(b) > 3.0:
			continue
		var width := _opera_front(a, b)
		for level: float in [0.45, 3.65, 6.9, 8.12, 19.05, 23.55]:
			kit_shade(0.025, width - 0.025, g + level, 0.14, OPERA_TRIM, 0.065)


func _opera_street_rows(span: float, part: Street, moliera: bool, start := 0.0) -> void:
	var g := _g
	var main := part == Street.MAIN
	var link := part == Street.LINK
	var wing := part == Street.WING
	var widths: Array
	# Four triplets separated by singles on the tall blocks (Moliera and
	# Wierzbowa street views). Each triplet has just one opening below it.
	if main:
		widths = [1.6, 1, 1, 1, 1.6, 1, 1, 1, 1.6, 1, 1, 1, 1.6, 1, 1, 1, 1.6]
	elif wing:
		widths = [1, 1, 1, 1.3, 1, 1, 1, 1.3, 1, 1, 1, 1.3, 1, 1, 1]
		if not moliera:
			widths = [1.3] + widths + [1.3]
	elif link:
		widths = [1, 1, 1, 1, 1]
	else:
		widths = [1, 1, 1]
	var cols := kit_rhythm(start + 0.8, span - 0.8, widths)
	var piers: Array[float] = []
	var eave := 19.45 if main else 18.45
	var coping := 23.55 if main else 19.78
	var bay := 0
	for i in cols.size():
		var u := cols[i]
		# Raised piers at group boundaries, flush strips within a triplet.
		if i > 0:
			var pier := (cols[i - 1] + u) * 0.5
			if main and i % 4 in [2, 3]:
				kit_lesenes(pier, pier, g + 8.53, g + eave - 0.35, 1, OPERA_BASE, 0.49)
			elif main or link or (wing and i % 4 in [1, 3]):
				piers.append(pier)
		# Both upper courses follow every axis, including the two end singles.
		if moliera and ((main and i in [5, 6, 7]) or (wing and i in [8, 9, 10])):
			kit_use(Use.LOBBY)
		# A single stone strip backs the brown frame. Stand the windows
		# clear of both this surround and the ground-storey joints at 3 cm.
		kit_lesenes(u, u, g + 8.77, g + 13.4, 1, OPERA_BASE, 1.8)
		kit_face(0.03)
		kit_hooded_pane(u, g + 9.04, 4.23, 0.64, OPERA_RED, OPERA_GLASS, OPERA_TRIM)
		kit_night("public_dark")
		kit_hooded_pane(u, g + eave - 3.38, 1.62, 0.63, OPERA_RED, OPERA_GLASS)
		if main and i % 2 == 1:
			kit_face(0.0)
			continue
		kit_hooded_pane(u, g + 5.14, 1.42, 0.64, OPERA_RED, OPERA_GLASS)
		kit_face(0.0)
		if link:
			kit_shop_pane(u, g + 1.2, g + 3.25, 0.82, OPERA_RED, OPERA_GLASS)
		elif moliera and wing and i in [3, 11]:
			var base := _rect(u, 0.14, 1.36, 0.14)
			kit_proud_block(u - 1.36, u + 1.36, 0.28, _opera_base(base), g + 4.34, OPERA_WALL, 1)
			_collide(base)
			kit_round_window(_w(u, 0.28), _a, _b, g + 0.45, g + 2.75, 0.85,
					OPERA_BASE, OPERA_GLASS, 0.18, M_GLASS)
		elif not wing or i % 3 != 0:
			var display := OPERA_GLASS
			if bay % 5 == 1:
				display = Color("#644344")
			elif bay % 5 == 4:
				display = Color("#465955")
			var lit := OPERA_LOBBY if bay == 4 else Color.TRANSPARENT
			kit_shop_pane(u, g + 0.65, g + 3.75, 1.24 if main and bay % 2 else 0.78, OPERA_RED, display, lit)
		bay += 1
	kit_proud_lesenes(piers, g + 8.53, g + eave - 0.35, 0.56, 0.32, OPERA_BASE)
	if link:
		kit_proud_lesenes(piers, g + 0.42, g + 7.91, 0.63, 0.32, OPERA_BASE)
	# Thin ashlar joints behind the joinery and shadow under the projecting courses.
	var lo := start + 0.06
	var hi := span - 0.06
	kit_joints(lo, hi, g + 0.43, g + 7.7, span, 0.83, OPERA_BASE)
	for h: float in [0.45, 4.48, 6.9, 8.12]:
		kit_shade(lo, hi, g + h, 0.18, OPERA_TRIM, 0.09)
	# Let the link's ledge run through the re-entrant corner.
	var ledge_start := start + 0.52 if main and not moliera else lo
	var ledge_end := span - 0.52 if main and moliera else hi
	kit_proud_block(ledge_start, ledge_end, 0.47, g + 8.12, g + 8.53, OPERA_TRIM, 1)
	kit_shade(lo, hi, g + eave, 0.35, OPERA_BASE, 0.08)
	kit_proud_block(lo, hi, 0.82, g + eave, g + eave + 0.56, OPERA_TRIM, 1)
	kit_proud_block(lo, hi, 0.31, g + coping - 0.25, g + coping, OPERA_BASE, 1)


func _opera_court() -> void:
	var g := _g
	var corners := OPERA_COURT
	for i in 3:
		for j in 3:
			var cell: Array[Vector3] = []
			for offset: Vector2 in [Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN]:
				var u := (i + offset.x) / 3.0
				var v := (j + offset.y) / 3.0
				var p := _opera_at(corners[0].lerp(corners[1], u).lerp(corners[3].lerp(corners[2], u), v))
				cell.append(Vector3(p.x, map.terrain_height(p.x, p.y) + 0.065, p.y))
			_quad(cell[0], cell[1], cell[2], cell[3], Vector3.UP, Color("#696662"))
	for i in OPERA_COURT.size():
		var span := _opera_front(OPERA_COURT[(i + 1) % OPERA_COURT.size()], OPERA_COURT[i])
		# The enclosing masses supply the walls. Their court faces already point into the void.
		kit_panes(_spread(0.65, span - 0.65, 4 if i % 2 == 0 else 5),
				[g + 1.25, g + 4.25, g + 7.25, g + 10.25, g + 13.25, g + 16.25],
				1.1, 1.5, OPERA_GLASS, 0.095, false)
	_opera_front(Vector2.ZERO, Vector2.RIGHT)
	for j in 4:
		var u := 96.4 + 3.12 * j
		var v := -83.2
		var p := _w(u, v)
		var y: float = map.terrain_height(p.x, p.y) + 0.025
		var paint: Color = [Color("#494f56"), Color("#9fa4a2"), Color("#8d6962"), Color("#424754")][j]
		_lbox(u, v, 0.9, 2.04, y, y + 0.74, paint, M_STONE, paint.lightened(0.07))
		_frustum(_rect(u, v - 0.15, 0.84, 1.15), y + 0.72, _rect(u, v - 0.22, 0.68, 0.8),
				y + 1.31, OPERA_GLASS, paint)


func _opera_portico() -> void:
	var g := _g
	kit_flood_wall(25.3)
	kit_night("palace_warm")
	var core := _opera_rect(27.58, 69.77, -143.7, -121.49)
	_opera_mass(core, 23.18, OPERA_WALL)
	_opera_mass(_opera_rect(36.86, 61.39, -145.45, -143.62), 25.1, OPERA_WALL)
	_opera_front(Vector2(96.4, -145.45), Vector2(0, -145.45))
	kit_flat(0.0, true)  # Profile: palace_warm. Scheduled foyer glazing uses the lobby use.
	kit_use(Use.LOBBY)
	for u: float in [44.0, 49.25, 54.9]:
		var x := 96.4 - u
		kit_round_window(_w(x, 0), _a, _b, g + 0.48, g + 4.32, 1.27,
				OPERA_TRIM, OPERA_GLASS, 0.22, M_PAVILION, 8)
		kit_lobby(x - 1.18, x + 1.18, 4.29, OPERA_LOBBY, true)
		kit_face(0.13)
		kit_railing(x - 1.23, x + 1.23, g + 0.44, g + 4.27, OPERA_IRON, 0.32)
		kit_face(0.0)
		kit_edge_line(Vector2(x - 0.48, g + 6.12), Vector2(x + 0.48, g + 6.12), OPERA_LAMP, 0.22)
	for u: float in [38.95, 41.47, 44.02, 46.57, 49.12, 51.7, 54.25, 56.79, 59.36]:
		kit_hooded_pane(96.4 - u, g + 9.25, 8.0, 0.73, OPERA_RED, Color("#4c4542"), OPERA_RELIEF, true)
	kit_night("palace_warm")
	# Main slab under the giant columns, with a lower porch projecting from its centre.
	var terrace := _opera_rect(36.45, 61.71, -151.55, -145.38)
	_prism(terrace, g + 7.7, g + 8.65, OPERA_WALL, OPERA_TRIM, M_STONE, M_STONE)
	_soffit(terrace, g + 7.7, OPERA_BASE)
	_opera_front(Vector2(96.4, 0), Vector2.ZERO)
	kit_face(151.57)
	kit_proud_block(39.60, 54.47, 5.05, g + 8.42, g + 8.64, OPERA_TRIM, 1)
	kit_face(156.61)
	kit_railing(39.60, 54.47, g + 8.64, g + 9.65, OPERA_TRIM, 0.57, 0.20)
	var porch_beam := _opera_rect(41.94, 56.77, -156.56, -151.57)
	_prism(porch_beam, g + 7.31, g + 8.42, OPERA_WALL, Color.TRANSPARENT, M_STONE)
	_soffit(porch_beam, g + 7.31, OPERA_BASE)
	kit_face(156.58)
	kit_ledge(39.59, 54.49, g + 7.16, 0.24, OPERA_TRIM, 0.23)
	var relief: Array[Vector4] = []
	for u in 7:
		relief.append(Vector4(40.28 + u * 2.15, g + 7.55, 0.66, -1.0 if u % 3 else 1.0))
	kit_figure_relief(relief, OPERA_RELIEF)
	var stoop := _opera_rect(41.25, 57.38, -157.65, -145.51)
	# The ground falls to the east: a higher step would stand at bumper height there, with no top to stop a car.
	_prism(stoop, _opera_base(stoop), g + 0.28, OPERA_BASE, OPERA_WALL, M_STONE, M_STONE)
	_collide_span(stoop, _opera_base(stoop), g + 0.28)
	for p: Vector2 in OPERA_PORCH:
		_opera_solid_post(96.4 - p.x, -p.y, 0.48, g + 0.24, g + 7.34, Order.ARCADE)
	for u: float in [42.46, 56.28]:
		var pier := _opera_rect(u - 0.64, u + 0.64, -156.54, -154.99)
		_prism(pier, g + 0.24, g + 7.36, OPERA_WALL, Color.TRANSPARENT, M_STONE)
		_collide(pier)
	for p: Vector2 in OPERA_NW_ORDER:
		kit_column(96.4 - p.x, -p.y, g + 8.65, g + 20.25, OPERA_TRIM, 0.50,
				Order.FLUTED_CORINTHIAN, OPERA_CAPITAL)
	for section: Vector2 in [Vector2(34.8, 39.57), Vector2(54.50, 59.91)]:
		kit_face(151.49)
		kit_railing(section.x, section.y, g + 8.65, g + 9.56, OPERA_TRIM, 0.72, 0.19)
	var crown := _opera_rect(36.22, 61.93, -151.45, -144.94)
	_prism(crown, g + 20.23, g + 22.63, OPERA_WALL, OPERA_TRIM, M_STONE, M_STONE)
	_soffit(crown, g + 20.23, OPERA_BASE)
	kit_face(151.45)
	kit_shade(34.54, 60.16, g + 20.92, 0.22, OPERA_TRIM, 0.12)
	kit_cornice(34.95, 59.75, g + 22.15, OPERA_TRIM, 0.54, 0.48)
	relief.clear()
	for i in 9:
		relief.append(Vector4(35.12 + i * 2.90, g + 21.03, 0.83, cos(i * 1.6)))
	kit_figure_relief(relief, OPERA_RELIEF)
	_frustum(_opera_rect(36.42, 61.74, -151.33, -144.68), g + 22.63,
			_opera_rect(38.06, 60.18, -150.63, -145.05), g + 24.37, OPERA_WALL, OPERA_TRIM)
	kit_paving_spill(40.3, 54.4, 157.8, 162.2, Color("#7c5839"))
	_opera_shoulders()
	_opera_hall()
	_opera_quadriga()


func _opera_shoulders() -> void:
	var g := _g
	for east: bool in [false, true]:
		var a := 61.42 if east else 27.63
		var b := 69.72 if east else 36.79
		var front := -147.5 if east else -149.15
		var upper := front + 2.55
		var lower := _opera_rect(a, b, front + 0.8, -143.66)
		_opera_mass(lower, 8.9)
		var wall := _opera_rect(a + 0.10, b - 0.09, upper, -143.58)
		_prism(wall, g + 8.85, g + 21.8, OPERA_WALL, OPERA_FLAT, M_STONE, M_STONE)
		var span := _opera_front(Vector2(b, front), Vector2(a, front))
		var foot := _opera_base(lower)
		var piers := _spread(0.15, span - 0.15, 4)
		for u: float in piers:
			var pier := _rect(u, 0.02, 0.32, 0.49)
			_prism(pier, foot, g + 7.95, OPERA_WALL, Color.TRANSPARENT, M_STONE)
			_collide(pier)
		kit_face(-0.8)
		kit_use(Use.LOBBY)
		for j in 3:
			var u: float = (piers[j] + piers[j + 1]) * 0.5
			kit_hooded_pane(u, g + 0.84, 2.85, 0.64, OPERA_RED, OPERA_GLASS, Color.TRANSPARENT, true)
			kit_hooded_pane(u, g + 4.93, 1.48, 0.64, OPERA_RED, OPERA_GLASS)
		kit_face(0.53)
		kit_proud_block(0.0, span, 0.20, g + 7.92, g + 8.68, OPERA_TRIM)
		kit_face(-2.55)
		kit_fluted_lesenes(piers, g + 9.11, g + 17.65, 0.61, OPERA_WALL, 2)
		kit_proud_block(0.15, span - 0.15, 0.56, g + 17.65, g + 17.97, OPERA_TRIM)
		kit_shade(0.14, span - 0.14, g + 19.35, 0.20, OPERA_TRIM, 0.075)
		kit_proud_block(0.11, span - 0.11, 0.58, g + 20.6, g + 21.10, OPERA_TRIM)
		var figures: Array[Vector4] = []
		for u: float in _spread(0.24, span - 0.24, 6):
			figures.append(Vector4(u, g + 18.01, 0.92, sin(u * 2.1)))
		kit_figure_relief(figures, OPERA_RELIEF)

		# Photo 3: the return has an arched door below three glazed
		# bays. The pilasters facing the square frame blind stone instead.
		var width: float
		if east:
			width = _opera_front(Vector2(69.77, -130.2), Vector2(69.77, -143.7))
		else:
			width = _opera_front(Vector2(27.58, -143.7), Vector2(27.58, -132.0))
		var centre := width - 4.25 if east else 4.25
		kit_round_window(_w(centre, 0.0), _a, _b, g + 0.45, g + 4.42, 2.05,
				OPERA_BASE, OPERA_GLASS, 0.34, -1.0, 6)
		for j in 3:
			var x := centre + (j - 1) * 2.27
			kit_hooded_pane(x, g + 9.18, 4.08, 0.70, OPERA_RED, OPERA_GLASS, Color.TRANSPARENT, true)
			kit_hooded_pane(x, g + 13.98, 1.91, 0.70, OPERA_RED, OPERA_GLASS)
		kit_night("palace_warm")
		kit_proud_lesenes([centre - 3.405, centre - 1.135, centre + 1.135, centre + 3.405],
				g + 8.68, g + 16.42, 0.49, 0.36, OPERA_BASE)
		for level: float in [8.16, 16.42, 20.6]:
			kit_proud_block(0.06, width - 0.06, 0.56, g + level, g + level + 0.52, OPERA_TRIM, 1)
			kit_shade(0.06, width - 0.06, g + level, 0.21, OPERA_BASE)
		kit_metope_frieze(centre - 3.65, centre + 3.65, g + 17.23, 1.45, 1.4, OPERA_BASE, OPERA_TRIM)


func _opera_hall() -> void:
	var g := _g
	var hall := _opera_rect(34.0, 63.0, -146.95, -114.58)
	_prism(hall, g + 23.03, g + 29.0, OPERA_WALL, Color.TRANSPARENT, M_STONE)
	kit_cornice_ring(hall, g + 28.59, OPERA_TRIM, 0.43, 0.57)
	_opera_front(Vector2(63.0, -146.95), Vector2(34.0, -146.95))
	kit_night("public_dark")
	for u: float in _spread(3.4, 25.6, 7):
		kit_hooded_pane(u, g + 24.75, 3.17, 0.76, OPERA_RED, OPERA_GLASS, Color.TRANSPARENT, true)
	kit_lesenes(6.2, 22.8, g + 24.57, g + 28.16, 6, OPERA_BASE, 0.74)
	kit_pediment(14.5, 14.5, g + 29.06, 4.99, OPERA_TRIM, OPERA_COPPER, 0.74, OPERA_RELIEF, 0.42)
	kit_face(0.81)
	var figures: Array[Vector4] = []
	for i in 9:
		var x := 14.5 + (i - 4) * 2.49
		figures.append(Vector4(x, g + 29.59, 0.78 + (1.0 - absf(i - 4) / 4.0) * 2.44, sin(i * 1.8)))
	kit_figure_relief(figures, OPERA_TRIM)
	kit_finial_ball(0.53, 0.27, g + 29.03, 0.35, OPERA_TRIM)
	kit_finial_ball(28.47, 0.27, g + 29.03, 0.35, OPERA_TRIM)
	for side in [[Vector2(63, -114.58), Vector2(63, -146.95)], [Vector2(34, -146.95), Vector2(34, -114.58)]]:
		var span := _opera_front(side[0], side[1])
		for x: float in _spread(1.6, span - 1.6, 8):
			kit_hooded_pane(x, g + 24.71, 2.92, 0.64, OPERA_RED, OPERA_GLASS)
	_flood = false
	_opera_front(Vector2.ZERO, Vector2.RIGHT)
	for u: float in [34.0, 63.0]:
		kit_seamed_pitch(Vector3(u, g + 29.02, -147.02), Vector3(u, g + 29.02, -114.58),
				Vector3(48.5, g + 34.01, -147.02), Vector3(48.5, g + 34.01, -114.58), OPERA_COPPER, 10.4)
	_opera_front(Vector2(34, -114.58), Vector2(63, -114.58))
	kit_pediment(14.5, 14.5, g + 29.02, 4.99, OPERA_WALL, OPERA_COPPER, 0.04)
	kit_flood(FLOOD_WARM)


func _opera_point(u: float, v: float, y: float) -> Vector3:
	var at := _opera_at(Vector2(u, v))
	return Vector3(at.x, y, at.y)


func _opera_quadriga() -> void:
	_flood = false
	_opera_front(Vector2.ZERO, Vector2.RIGHT)
	var y := _g + 24.37
	_lbox(49.0, -148.93, 4.0, 1.32, y, y + 0.5, OPERA_RELIEF, M_STONE, OPERA_TRIM)
	y += 0.50
	for i in 4:
		var u := 46.5 + i * 1.67
		var v := -148.95 - (0.25 if i == 1 or i == 2 else 0.0)
		var lift := 0.15 if i % 2 == 0 else 0.0
		var shade := OPERA_BRONZE.lightened(0.045 * (i % 2))
		# Barrel, neck, head, forelegs and hocks. The four necks fan slightly in plan.
		_frustum(_rect(u, v + 0.07, 0.30, 0.80), y + 0.89, _rect(u, v - 0.06, 0.35, 0.81),
				y + 1.67, shade, shade.lightened(0.08))
		var head := u + (i - 1.5) * 0.13
		_beam(_opera_point(u, v - 0.57, y + 1.31), _opera_point(head, v - 1.15, y + 2.15 + lift),
				0.37, shade, false)
		_beam(_opera_point(head, v - 1.06, y + 2.15 + lift), _opera_point(head, v - 1.59, y + 1.92 + lift),
				0.27, shade, false)
		for side: float in [-1.0, 1.0]:
			var x := u + side * 0.22
			_beam(_opera_point(x, v - 0.54, y + 1.15),
					_opera_point(x, v - 0.81 + side * 0.31, y + (0.42 if side > 0 else 0.0)),
					0.15, shade, false)
			_beam(_opera_point(x, v + 0.59, y + 1.17),
					_opera_point(x, v + 0.54 + side * 0.19, y), 0.16, shade, false)
		_beam(_opera_point(u, v + 0.78, y + 1.44), _opera_point(u + 0.13, v + 1.15, y + 0.68),
				0.17, shade, false)
	# Chariot behind the horses, wheels and Apollo standing above their heads.
	_lbox(49.0, -147.88, 0.84, 0.59, y, y + 0.83, OPERA_BRONZE)
	for u: float in [48.03, 49.97]:
		_disc(_opera_point(u, -147.87, y + 0.5), Vector3(OPERA_U.x, 0, OPERA_U.y) * signf(u - 49),
				0.48, 8, OPERA_BRONZE.lightened(0.12))
	_opera_figure(49.0, -147.86, y + 0.70, 2.75)
	kit_flood(FLOOD_WARM)


func _opera_figure(u: float, v: float, y: float, h: float) -> void:
	var waist := _rect(u, v, h * 0.11, h * 0.076)
	_frustum(_rect(u, v, h * 0.15, h * 0.105), y, waist, y + h * 0.50, OPERA_BRONZE)
	_frustum(waist, y + h * 0.50, _rect(u, v, h * 0.16, h * 0.085), y + h * 0.81, OPERA_BRONZE)
	kit_stone_ball(u, v, y + h * 0.81, h * 0.102, OPERA_BRONZE)
	_beam(_opera_point(u + h * 0.12, v, y + h * 0.72),
			_opera_point(u + h * 0.33, v - h * 0.13, y + h * 0.89), h * 0.08, OPERA_BRONZE, false)


func _opera_square_statues() -> void:
	_opera_front(Vector2.ZERO, Vector2.RIGHT)
	for c: Vector2 in [Vector2(-4.65, -148.2), Vector2(101.1, -144.05)]:
		var base := _rect(c.x, c.y, 1.02, 1.01)
		var p := _opera_at(c)
		var y: float = map.terrain_height(p.x, p.y)
		_prism(base, _opera_base(base), y + 0.38, OPERA_BASE, OPERA_TRIM, M_STONE, M_STONE)
		_frustum(_rect(c.x, c.y, 0.83, 0.84), y + 0.38, _rect(c.x, c.y, 0.69, 0.69), y + 2.23,
				OPERA_WALL, OPERA_TRIM)
		_opera_figure(c.x, c.y, y + 2.23, 2.01)
		_collide(base)


func _opera_wing(east: bool) -> void:
	var g := _g
	kit_flood_wall(20.3)
	var colour := OPERA_NE_COPPER if east else OPERA_COPPER
	var right := Vector2(132.9, -126.2) if east else Vector2(27.58, -132.00)
	var left := Vector2(69.72, -130.2) if east else Vector2(-36.2, -130.7)
	var back_l := Vector2(69.72, -112.75) if east else Vector2(-27.68, -112.64)
	var back_r := Vector2(131.9, -109.5) if east else Vector2(27.56, -113.64)
	var ring := _opera_ring([right, left, back_l, back_r])
	var eave := 20.3 if east else 20.0
	var foot := _opera_base(ring)
	var square_front := _opera_at((right + left) * 0.5)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		_flood = ((a + b) * 0.5).distance_squared_to(square_front) < 0.01
		_wall(a, b, foot, g + eave, _out(ring, a, b), OPERA_WALL)
	_collide(ring)
	kit_flood(FLOOD_WARM)
	var span := _opera_front(right, left)
	kit_night("public_dark")
	kit_shade(0.04, span - 0.04, g + 18.45, 0.33, OPERA_BASE)
	kit_proud_block(0.04, span - 0.04, 0.82, g + 18.45, g + 19.01, OPERA_TRIM, 1)
	kit_proud_block(0.04, span - 0.04, 0.31, g + 19.53, g + 19.78, OPERA_BASE, 1)
	var axes := OPERA_EAST_ARCADE if east else OPERA_WEST_ARCADE
	var cols := PackedVector2Array()
	for i in axes.size():
		var point := _local(_opera_at(axes[i]))
		cols.append(point)
		if i % 4 == 1:
			kit_edge_line(Vector2(point.x + 0.57, g + 5.4), Vector2(point.x + 1.04, g + 5.4),
					OPERA_LAMP, 0.16)
	for i in cols.size() - 1:
		var x: float = (cols[i].x + cols[i + 1].x) * 0.5
		if i in [2, 3, 4, 9, 10, 11, 16, 17, 18]:
			kit_use(Use.LOBBY)
		kit_lesenes(x, x, g + 8.86, g + 13.88, 1, OPERA_BASE, 1.86)
		kit_face(0.03)
		kit_hooded_pane(x, g + 9.12, 4.64, 0.67, OPERA_RED, OPERA_GLASS, OPERA_TRIM)
		kit_face(0.0)
		kit_night("public_dark")
		kit_hooded_pane(x, g + 15.07, 1.62, 0.65, OPERA_RED, OPERA_GLASS)
		kit_shop_pane(x, g + 0.55, g + 4.1, 0.82, OPERA_RED, OPERA_GLASS)
		kit_panes([x], [g + 5.22], 1.16, 1.24, OPERA_GLASS, 0.06, false)
	var piers: Array[float] = []
	for i in range(7, 15):
		piers.append(cols[i].x)
	kit_proud_lesenes(piers, g + 8.14, g + 18.12, 0.48, 0.3, OPERA_BASE)
	var slab := _rect(span * 0.5, 1.48, span * 0.5, 1.43)
	_prism(slab, g + 7.23, g + 8.07, OPERA_WALL, OPERA_TRIM, M_STONE, M_STONE)
	_soffit(slab, g + 7.23, OPERA_BASE)
	kit_face(2.94)
	kit_railing(0.12, span - 0.12, g + 8.07, g + 9.05, OPERA_IRON, 1.63, 0.07)
	_opera_arcade_step(span)
	for point in cols:
		var p := _w(point.x, point.y)
		var ground: float = map.terrain_height(p.x, p.y)
		_opera_solid_post(point.x, point.y, 0.43, ground + 0.34, g + 7.25, Order.ARCADE)
	_flood = false
	_opera_front(Vector2.ZERO, Vector2.RIGHT)
	_opera_hip([right, left, back_l, back_r], g + eave, g + eave + 3.6, colour)
	# The SW return links to the main block. The NE return forms the street wall of the open court.
	kit_night("public_dark")
	if east:
		var outer := _opera_ring([Vector2(112.22, -70.23), Vector2(114.5, -78.7), Vector2(122.9, -109.7),
				Vector2(131.89, -109.47), Vector2(117.06, -55.73)])
		_opera_mass(outer, 20.95, OPERA_WALL, Color.TRANSPARENT)
		_opera_hip([Vector2(117.06, -55.73), Vector2(131.89, -109.47),
				Vector2(122.92, -109.67), Vector2(112.24, -70.22)], g + 20.97, g + 23.8, colour, false)
		var w := _opera_front(Vector2(117.06, -55.73), Vector2(131.89, -109.47))
		_opera_street_rows(w, Street.WING, true)
		w = _opera_front(Vector2(131.9, -109.5), Vector2(132.9, -126.2))
		_opera_street_rows(w, Street.END, true)
	else:
		var outer := _opera_ring([Vector2(-19.97, -57.47), Vector2(-37.67, -120.77),
				Vector2(-35.95, -121.26), Vector2(-29.21, -118.07), Vector2(-15.91, -67.03)])
		_opera_mass(outer, 20.73, OPERA_WALL, Color.TRANSPARENT)
		_opera_hip([Vector2(-37.67, -120.77), Vector2(-19.97, -57.47),
				Vector2(-15.91, -67.03), Vector2(-29.21, -118.07)], g + 20.75, g + 23.32, colour, false)
		var w := _opera_front(Vector2(-37.67, -120.77), Vector2(-19.97, -57.47))
		_opera_street_rows(w, Street.WING, false)
		w = _opera_front(Vector2(-36.2, -130.7), Vector2(-27.68, -112.64))
		# The diagonal end disappears into the Wierzbowa wing after 13.3 m.
		_opera_street_rows(minf(w, 13.3), Street.END, false)
	kit_flood(FLOOD_WARM)


func _opera_arcade_step(span: float) -> void:
	# A low stone step keeps cars off the colonnade. The top follows the pavement
	# along the run and reaches the foot of every column behind it.
	var prev := Vector3.ZERO
	var back := Vector3.ZERO
	var n := ceili(span / 8.8)
	for i in n + 1:
		var u := span * i / n
		var p := _w(u, 3.02)
		var q := _w(u, 0.04)
		var next := Vector3(p.x, map.terrain_height(p.x, p.y) + 0.42, p.y)
		var far := Vector3(q.x, map.terrain_height(q.x, q.y) + 0.42, q.y)
		if i > 0:
			var a := prev - Vector3.UP * 0.55
			var b := next - Vector3.UP * 0.55
			_quad(a, b, next, prev, Vector3(_b.x, 0, _b.y), OPERA_BASE)
			_quad(prev, next, far, back, Vector3.UP, OPERA_WALL)
			map._solid(&"landmark", [a, b, next, a, next, prev], _r2)
		if i == 0 or i == n:
			var edge := _a * (-1.0 if i == 0 else 1.0)
			var foot := next - Vector3.UP * 0.55
			var heel := far - Vector3.UP * 0.55
			_quad(foot, heel, far, next, Vector3(edge.x, 0, edge.y), OPERA_BASE)
			map._solid(&"landmark", [foot, heel, far, foot, far, next], _r2)
		prev = next
		back = far


func _opera_hip(corners: Array, y0: float, y1: float, copper: Color, details := true) -> void:
	var near: Vector2 = (corners[0] + corners[3]) * 0.5
	var far: Vector2 = (corners[1] + corners[2]) * 0.5
	var ridge := [near.lerp(far, 0.095), near.lerp(far, 0.905)]
	for i in 4:
		var j := (i + 1) % 4
		var a: Vector2 = corners[i]
		var b: Vector2 = corners[j]
		var c: Vector2 = ridge[0 if i == 0 or i == 3 else 1]
		var d: Vector2 = ridge[0 if j == 0 or j == 3 else 1]
		kit_seamed_pitch(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y),
				Vector3(c.x, y1, c.y), Vector3(d.x, y1, d.y), copper, 19.0)
	if not details:
		return
	for t: float in [0.20, 0.50, 0.79]:
		var eave: Vector2 = corners[0].lerp(corners[1], t)
		var at := eave.lerp(near.lerp(far, t), 0.38)
		var out := (eave - at).normalized()
		var pitch := (y1 - y0) / eave.distance_to(near.lerp(far, t))
		kit_peak_dormer(_opera_at(at), OPERA_U * out.x + OPERA_V * out.y, y0 + (y1 - y0) * 0.38,
				1.46, 0.91, pitch, copper, OPERA_GLASS)
	for t: float in [0.25, 0.71]:
		var p := near.lerp(far, t)
		_lbox(p.x, p.y, 0.66, 0.48, y1 - 0.55, y1 + 0.9, OPERA_WALL, M_STONE, OPERA_TRIM)
