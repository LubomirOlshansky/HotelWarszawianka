extends "res://scripts/landmarks/shared.gd"
## Row 230, Whole replacement models for the five sites.

const M1_WALL := Color("#bcb4a4")
const M1_ROOF := Color("#555a62")
const M1_OFFICE := Color("#d7d9d6")
const M2_NORTH_WALL := Color("#cdb77c")
const M2_SOUTH_WALL := Color("#c7cbca")
const M2_TERMINAL := Color("#66777b")
const M2_ROOF := Color("#4e535e")
const M3_WALL := Color("#657983")
const M3_SCREEN := Color("#414c51")
const M3_ROOF := Color("#7e8385")
const M4_WALL := Color("#b27b67")
const M4_STONE := Color("#d3c3a8")
const M4_ROOF := Color("#5e6266")
const M5_WALL := Color("#bfb4a2")
const M5_ROOF := Color("#535962")
const M1_BASE := Color("#776c63")
const M1_FRAME := Color("#ebe7df")
const M1_GLASS := Color("#667783")
const M2_BRICK := Color("#8b6056")
const M2_NORTH_FRAME := Color("#e9eaf0")
const M2_SOUTH_FRAME := Color("#46575b")
const M2_OFFICE_GLASS := Color("#708893")
const M2_ENTRY := Color("#dec29b")
const M2_LETTERS := Color("#ffe6bd")
const M3_FRAME := Color("#bec9cc")
const M3_GLASS := Color("#668799")
const M4_FRAME := Color("#ecede9")
const M4_BASE := Color("#746961")
const M4_GLASS := Color("#6b8090")
const M4_ENTRY := Color("#ddb27a")
const M4_LETTERS := Color("#ffe7bb")
const M5_BASE := Color("#737573")
const M5_FRAME := Color("#deded7")
const M5_GLASS := Color("#627482")


func _find_row230() -> void:
	# Exact interior points select the unnamed OSM outlines in both the full map and site_parts.
	# M1's vertex mean falls in its rear recess. Claim that point as well as the raw ring.
	var institute := _outline_at(Vector2(542.4, -2671.9))
	if institute.size() >= 3:
		_add_site("m1", [institute, _square(Vector2(524.73, -2662.32), 0.35)])

	# Salzburg's courtyard return and overhang share its LoD2 run. Its run centre is in the
	# elbow, outside the unnamed street outline but inside the full named boundary.
	var grojecka_north := _outline_at(Vector2(-2461, 1170))
	var grojecka_south := _outline_at(Vector2(-2474, 1218))
	var salzburg := _landmark("Salzburg Center")
	if grojecka_north.size() >= 3 and grojecka_south.size() >= 3 and salzburg.size() >= 3:
		_add_site("m2", [grojecka_north, grojecka_south, salzburg])

	_add_site("m3", [_outline_at(Vector2(-3068, -205))])

	var pkp := _outline_at(Vector2(-2521, 1313))
	var annex := _outline_at(Vector2(-2517, 1326))
	if pkp.size() >= 3 and annex.size() >= 3:
		# The LoD2 box centre and the OSM annex mean both fall in the open elbow.
		_add_site("m4", [pkp, annex, _square(Vector2(-2511.10, 1314.02), 0.35),
				_square(Vector2(-2514.54, 1321.45), 0.35)])

	_add_site("m5", [_outline_at(Vector2(-445, 510))])


## Ratuszowa 11, Praga Północ. Profile: office_rows.
func _build_m1(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var start := Vector2(455.4, -2621.3)
	kit_front(start, start + Vector2(0.8044, -0.5941))

	var foot := _lpoly([[0, 0], [72.6, 0], [72.6, 9.2], [81.6, 9.2],
		[81.6, 5.2], [88.4, 5.2], [88.4, 3.1], [139.6, 3.1],
		[138.7, -80.4], [152.8, -80.4], [153.7, -8.1], [148.5, -8.1],
		[148.8, 17.8], [43.6, 18.4], [43.6, 22.4], [29.6, 22.4],
		[29.6, 18.7], [0, 18.9]])
	var street := _lpoly([[0, 0], [72.6, 0], [72.6, 9.2], [81.6, 9.2],
		[81.6, 5.2], [88.4, 5.2], [88.4, 3.1], [139.6, 3.1],
		[139.5, -8.1], [148.5, -8.1], [148.8, 17.8], [43.6, 18.4],
		[43.6, 22.4], [29.6, 22.4], [29.6, 18.7], [0, 18.9]])
	_prism(foot, _g - 1.0, _g + 7.4, M1_WALL, M1_ROOF)
	_prism(street, _g + 7.4, _g + 14.8, M1_WALL, M1_ROOF)
	var pavilion := _rect(36.6, 14.65, 7.0, 7.75)
	_prism(pavilion, _g + 14.8, _g + 18.5,
			M1_WALL, M1_ROOF.darkened(0.1))

	# The gable at the inland end belongs to the white office, across the low link.
	var inland := _lpoly([[138.7, -80.4], [152.8, -80.4], [153.4, -36.0], [139.2, -36.0]])
	_prism(inland, _g + 7.4, _g + 29.6, M1_OFFICE, M1_ROOF.lightened(0.16))
	_lbox(145.6, -70.2, 4.5, 6.1, _g + 29.6, _g + 31.5, M1_OFFICE)
	_lbox(145.8, -46.4, 3.8, 3.9, _g + 29.6, _g + 30.7, M1_OFFICE)
	for housing: Vector3 in [Vector3(66.0, 7.3, 4.0), Vector3(83.0, 10.8, 4.0),
			Vector3(102.0, 10.0, 7.0), Vector3(132.0, 12.0, 4.4)]:
		_lbox(housing.x, housing.y, housing.z, 2.7, _g + 14.8, _g + 16.2,
				Color("#797e82"), M_STONE, M1_ROOF.lightened(0.13))
	_collide(foot)
	_m1_facade(street, inland, pavilion)


## Grójecka 1/3 and 5, Ochota. Profile: office_rows.
func _build_m2(site: Dictionary) -> void:
	_mode = M_STONE
	_g = _ground_under(site["zone"][0])
	var start := Vector2(-2476.3, 1188.7)
	var axis := Vector2(0.475, -0.880)
	kit_front(start, start + axis)
	var north := _lpoly([[0, 0], [4.2, 0], [4.2, 1.9], [43.2, 1.9], [43.2, 0],
		[47.6, 0], [47.6, 18.2], [0, 18.2]])
	_prism(north, _g - 0.9, _g + 22.2, M2_NORTH_WALL, M2_ROOF)
	_hip(23.8, 10.4, 23.6, 7.6, _g + 22.2, 3.6, M2_ROOF)
	for u: float in [6.1, 16.4, 27.4, 39.4]:
		_lbox(u, 3.9, 2.4, 1.9, _g + 22.2, _g + 25.5, M2_NORTH_WALL, M_STONE,
				M2_ROOF.lightened(0.14))
	_collide(north)
	_m2_north_facade(north)

	_g = _ground_under(site["zone"][1])
	start = Vector2(-2501.7, 1242.1)
	kit_front(start, start + axis)
	var front_base := _lpoly([[0, 2.7], [13, 2.7], [15, 0.12], [59.0, 0.16],
		[58.9, 15.1], [54.8, 15.1], [54.8, 16.1], [46.3, 16.1],
		[46.3, 18.4], [0, 18.4]])
	# The measured projection crosses the short end of the L. Its top sits over the recessed foot.
	var front := _lpoly([[-3.8, -1.7], [13.8, -1.7], [14.0, 0.12], [59.0, 0.16],
		[58.9, 15.1], [54.8, 15.1], [54.8, 16.1], [46.3, 16.1], [46.3, 18.4],
		[0, 18.4], [0, 17.1], [-3.8, 17.1]])
	_prism(front_base, _g - 0.9, _g + 6.6, M2_TERMINAL, Color.TRANSPARENT)
	_prism(front, _g + 6.6, _g + 27.0, M2_SOUTH_WALL, M2_ROOF)
	_soffit(front, _g + 6.6, M2_TERMINAL)
	var upper := _lpoly([[11.8, 6.0], [23.5, 6.0], [23.5, 1.2], [52.5, 1.2],
		[52.5, 4.0], [54.8, 4.0], [54.8, 13.2], [24.0, 15.5], [24.0, 12.5], [11.8, 12.5]])
	_prism(upper, _g + 27.0, _g + 31.1, M2_TERMINAL, M2_ROOF.lightened(0.1))
	for u: float in [28.2, 32.6]:
		_lbox(u, 8.2, 1.3, 1.5, _g + 31.1, _g + 33.0, M2_SOUTH_WALL, M_STONE, M2_ROOF)

	var rear := _pts([-2467.5, 1216.8, -2463.8, 1209.7, -2425.7, 1233.7,
		-2431.6, 1242.8, -2445.5, 1235.5, -2442.6, 1230.0, -2448.2, 1227.1,
		-2451.1, 1232.6, -2464.5, 1225.6, -2461.6, 1220.0])
	_prism(_rect(38.8, 36.6, 6.8, 20.2), _g - 0.9, _g + 4.7,
			M2_TERMINAL.darkened(0.1), M2_ROOF)
	_prism(rear, _g + 4.7, _g + 19.0, M2_TERMINAL, M2_ROOF.lightened(0.14))
	_soffit(rear, _g + 4.7, M2_TERMINAL)
	_collide(front_base)
	_collide(rear)
	_m2_south_facade(front_base, front, rear)


## Spark B, Mirów. Profile: office_rows.
func _build_m3(site: Dictionary) -> void:
	var body := kit_ccw(site["zone"][0])
	_g = _ground_under(body)
	_mode = M_STONE
	var foot := _ring_out(body, -0.75)
	_prism(foot, _g - 0.9, _g + 4.6, M3_SCREEN, Color.TRANSPARENT)
	_prism(body, _g + 4.6, _g + 33.3, M3_WALL, M3_ROOF)
	_soffit(body, _g + 4.6, M3_SCREEN)
	var start := Vector2(-3102.3, -226.5)
	kit_front(start, start + Vector2(0.953, -0.302))
	var north := _lpoly([[0.8, 1.4], [52.8, 1.4], [46.5, 15.7], [0.8, 15.7]])
	var south := _lpoly([[-1.8, 39.0], [5.9, 40.6], [29.3, 44.0], [55.7, 49.5],
		[54.5, 60.8], [-3.8, 49.3]])
	_prism(north, _g + 33.3, _g + 37.0, M3_WALL.darkened(0.12), M3_ROOF.darkened(0.12))
	_prism(south, _g + 33.3, _g + 37.0, M3_WALL.darkened(0.12), M3_ROOF.darkened(0.12))
	_lbox(40.0, 8.6, 7.0, 3.0, _g + 37.0, _g + 38.8, M3_SCREEN)
	_collide(foot)
	_m3_facade(site["zone"][0], north, south)


## Grójecka 17 at Daleka, Ochota. Profile: office_rows.
func _build_m4(site: Dictionary) -> void:
	var foot := kit_ccw(site["zone"][0])
	_g = _ground_under(foot)
	_mode = M_STONE
	var start := Vector2(-2557.8, 1350.9)
	kit_front(start, start + Vector2(0.475, -0.880))
	var annex := kit_ccw(site["zone"][1])
	var body := _lpoly([[0.4, 4.4], [75.9, 4.4], [75.9, 5.3], [80, 5.3],
		[80, 2.7], [94.0, 2.7], [94.0, 55.7], [80, 54.8], [80, 18.7],
		[2.5, 18.7], [2.5, 12.8], [0.4, 12.8]])
	_prism(foot, _g - 1.0, _g + 7.1, M4_STONE, M4_ROOF.lightened(0.15))
	_prism(annex, _g - 0.92, _g + 4.1, Color("#83796f"), M4_ROOF.lightened(0.1))
	_prism(body, _g + 7.1, _g + 22.8, M4_WALL, M4_ROOF)
	var attic := _ring_out(body, -0.7)
	_prism(attic, _g + 22.8, _g + 24.2, M4_STONE, M4_ROOF)
	for housing: Vector3 in [Vector3(14.0, 10.2, 2.3), Vector3(46.0, 13.2, 3.1),
			Vector3(68.0, 11.0, 2.2), Vector3(85.5, 39.0, 2.8)]:
		_lbox(housing.x, housing.y, housing.z, 1.6, _g + 24.2, _g + 25.8,
				M4_STONE.darkened(0.22), M_STONE, M4_ROOF)
	_collide(foot)
	_collide(annex)
	_m4_facade(site["zone"][0], body, attic, annex)


## Krucza 38/42, Śródmieście Południowe. Profile: public_dark.
func _build_m5(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var start := Vector2(-464.5, 474.1)
	kit_front(start, start + Vector2(0.2968, 0.9549))
	var body := _rect(44.6, -7.75, 44.6, 7.75)
	var foot := _lpoly([[0, -17.5], [89.2, -17.5], [89.2, -2.0], [71.5, -2.0], [71.5, 0.0],
			[11.0, 0.0], [11.0, -2.0], [0, -2.0]])
	_m5_upper_stone(body)
	_soffit(body, _g + 5.4, M5_WALL.darkened(0.28))
	_prism(body, _g + 27.15, _g + 27.5, M5_WALL.lightened(0.12), Color.TRANSPARENT)
	var deck := _rect(44.6, -7.75, 44.26, 7.43)
	_strip(deck, body, _g + 27.5, M5_WALL.lightened(0.12))
	_cap(deck, _g + 27.5, M5_ROOF)
	for plant: Vector3 in [Vector3(48.8, -6.1, 1.9)]:
		_lbox(plant.x, plant.y, plant.z, 1.05, _g + 27.5, _g + 29.0,
				Color("#747778"), M_STONE, M5_ROOF.lightened(0.2))
	_collide(foot)
	_m5_ground(foot)
	_m5_facade(body)

## Courses are absolute heights. The frame is reset for each face, including its night profile.
func _row230_courses(sill: float, count: int, rise: float) -> Array[float]:
	var rows: Array[float] = []
	for floor_index in count:
		rows.append(_g + sill + rise * floor_index)
	return rows


func _row230_face(ring: PackedVector2Array, edge: int, profile := "office_rows") -> float:
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	kit_night(profile)
	return width


## One curtain field per positive bay. A narrow break keeps paired mullions from overlapping.
func _row230_curtains(u0: float, u1: float, rhythm: Array, y0: float, y1: float,
		floor_height: float, glass: Color, spandrel: Color, frame: Color) -> void:
	var units := 0.0
	for bay: float in rhythm:
		units += absf(bay)
	var module := (u1 - u0) / units
	var centres := kit_rhythm(u0, u1, rhythm)
	var index := 0
	for bay: float in rhythm:
		if bay <= 0.0:
			continue
		var half := bay * module * 0.5 - 0.055
		kit_curtain(centres[index] - half, centres[index] + half, y0, y1,
				half * 2.0, floor_height, glass, spandrel, frame)
		index += 1


func _m1_facade(street: PackedVector2Array, inland: PackedVector2Array, pavilion: PackedVector2Array) -> void:
	var rows := _row230_courses(1.45, 4, 3.55)
	var width := _row230_face(street, 14)
	var bays := kit_rhythm(1.1, width - 1.1, [1, 1, 1, 1, 1, 1, 1, 1])
	kit_casements(bays, rows, 1.85, 0.59, M1_FRAME, M1_GLASS, Bars.MULLION, true)
	kit_shade(0.15, width - 0.15, _g + 14.6, 0.30, M1_WALL)
	width = _row230_face(street, 10)
	bays = kit_rhythm(1.3, width - 1.35, [1, 1, 1, 1, 1, 1, 1, -0.65,
			1, 1, 1, 1, 1, 1, 1, 1, -0.55, 1, 1, 1, 1, 1, 1, 1, 1])
	kit_casements(bays, rows, 1.88, 0.67, M1_FRAME, M1_GLASS, Bars.MULLION, true)
	kit_shade(0.16, width - 0.16, _g + 14.6, 0.32, M1_WALL)
	kit_shade(0.16, width - 0.16, _g + 0.9, 0.60, M1_BASE)

	width = _row230_face(street, 12)
	bays = kit_rhythm(0.7, width - 0.7, [1, 1, -0.8, 1.2, 1.2, 1])
	kit_casements(bays, _row230_courses(5.1, 3, 3.55), 1.8, 0.61, M1_FRAME, M1_GLASS, Bars.MULLION)
	var door := width * 0.53
	kit_lobby(door - 1.7, door + 1.7, 3.1, Color("#d6af79"))
	kit_canopy(door, _g + 3.4, 2.5, 1.15, M1_BASE, M1_WALL)
	width = _row230_face(pavilion, 2)
	kit_ribbon(1.05, width - 1.05, _g + 16.0, 1.15, 1.1, M1_FRAME, M1_GLASS)
	width = _row230_face(street, 9)
	bays = kit_rhythm(1.2, width - 1.2, [1, 1, 1, -0.7, 1, 1])
	kit_casements(bays, rows, 1.75, 0.66, M1_FRAME, M1_GLASS, Bars.MULLION, false)

	for edge: int in [0, 2, 4, 6, 8, 15]:
		width = _row230_face(street, edge)
		var start := 3.0 if edge in [0, 6] else 0.8
		kit_panes(_spread(start, width - 0.85, maxi(1, roundi(width / 4.0))),
				rows, 1.18, 1.72, M1_GLASS)
		if edge in [0, 6]:
			kit_stair_strip(1.42, _g + 0.8, _g + 13.9, 0.54, M1_FRAME, Color("#887b70"), 3.2)
	for edge: int in [1, 3]:
		width = _row230_face(inland, edge)
		for y: float in _row230_courses(1.35, 8, 3.48):
			kit_ribbon(0.9, width - 0.9, y, 1.58, (width - 1.8) / 14.0, M1_FRAME, M1_GLASS)
	for edge: int in [0, 2]:
		width = _row230_face(inland, edge)
		kit_panes(_spread(0.85, width - 0.85, 4), _row230_courses(8.3, 6, 3.48), 1.65, 1.55, M1_GLASS)


func _m2_north_facade(north: PackedVector2Array) -> void:
	var width := _row230_face(north, 2)
	var rows := _row230_courses(4.45, 6, 2.91)
	var bays := kit_rhythm(0.85, width - 0.85, [1.1, 1, 1, 1, -0.7, 1, 1, 1, 1, 1,
			-0.8, 1, 1, 1, 1, 1, 1, 1, 1])
	kit_casements(bays, rows, 1.72, 0.68, M2_NORTH_FRAME, M2_OFFICE_GLASS, Bars.MULLION, false)
	kit_lesenes(7.2, 8.5, _g + 3.8, _g + 21.8, 1, M2_BRICK, 1.3)
	kit_lesenes(width - 19.0, width - 17.7, _g + 3.8, _g + 21.8, 1, M2_BRICK, 1.3)
	for centre: float in kit_rhythm(0.8, width - 0.8, [1, 1, 1.3, -2, 1.3, 1, 1]):
		kit_shopfront(centre, _g + 0.25, _g + 2.55, 1.75, M2_BRICK, M2_OFFICE_GLASS, M2_BRICK)
	kit_lobby(width * 0.51 - 2.0, width * 0.51 + 2.0, 3.0, M2_ENTRY)
	kit_face(0.16)
	kit_letters("LOKALE", width * 0.25, _g + 2.73, 0.35, M2_LETTERS, M_LAMP)
	width = _row230_face(north, 6)
	kit_panes(_spread(0.8, width - 0.8, 15), rows, 1.45, 1.52, M2_OFFICE_GLASS)


func _m2_south_facade(base: PackedVector2Array, front: PackedVector2Array, rear: PackedVector2Array) -> void:
	var rows := _row230_courses(7.85, 6, 3.03)
	var width := _row230_face(front, 2)
	var bays := kit_rhythm(0.9, width - 0.9, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1])
	kit_casements(bays, rows, 1.90, 1.10, M2_SOUTH_FRAME, M2_OFFICE_GLASS, Bars.MULLION, false)
	kit_shade(0.16, width - 0.16, _g + 26.8, 0.55, M2_TERMINAL)
	width = _row230_face(front, 0)
	_row230_curtains(0.65, width - 0.65, [1.5, 1.5, 1.5, -0.55], _g + 7.5, _g + 26.1,
			3.1, M2_OFFICE_GLASS, M2_TERMINAL, M2_SOUTH_FRAME)
	width = _row230_face(front, 11)
	_row230_curtains(0.55, width - 0.55, [1.4, 1, 1, 1, -0.7, 1.4], _g + 7.5, _g + 26.1,
			3.1, M2_OFFICE_GLASS, M2_TERMINAL, M2_SOUTH_FRAME)
	for edge: int in [0, 2, 9]:
		width = _row230_face(base, edge)
		var ground_bays := [1, 1.2, -2, 1.2, 1] if edge == 0 else [1, 1, 1, 1, 1, 1, 1]
		var shop_width := 0.82 if edge == 0 else minf(2.35, width * 0.058)
		for centre: float in kit_rhythm(0.4, width - 0.4, ground_bays):
			kit_shopfront(centre, _g + 0.22, _g + 3.32, shop_width,
					M2_SOUTH_FRAME, M2_OFFICE_GLASS, M2_TERMINAL)
		if edge == 0:
			kit_lobby(width * 0.5 - 1.75, width * 0.5 + 1.75, 4.25, M2_ENTRY)
			kit_face(0.16)
			kit_letters("G5", width * 0.5, _g + 4.55, 0.56, M2_LETTERS, M_LAMP)
		elif edge == 2:
			kit_face(0.16)
			kit_letters("BIURA", width * 0.5, _g + 4.35, 0.52, M2_LETTERS, M_LAMP)
	for edge: int in [4, 6, 8]:
		width = _row230_face(front, edge)
		kit_panes(_spread(1.0, width - 1.0, maxi(1, roundi(width / 3.7))), rows, 1.45, 1.60, M2_OFFICE_GLASS)
	for edge: int in [1, 3, 8]:
		width = _row230_face(rear, edge)
		kit_panes(_spread(1.05, width - 1.05, maxi(1, roundi(width / 3.45))),
				_row230_courses(5.65, 4, 3.03), 1.73, 1.55, M2_OFFICE_GLASS)


func _m3_facade(raw: PackedVector2Array, north: PackedVector2Array, south: PackedVector2Array) -> void:
	var avenue := [1, 1, 1, 1, 1, 1, -0.45, 1, 1, 1, 1, 1, 1, -0.45, 1, 1, 1, 1, 1, 1]
	var wolska := [1, 1, 1, 1, 1, 1, 1, -0.55, 1, 1, 1, 1, 1, 1, 1, 1]
	var width := 0.0
	for elevation: Array in [[raw[0], raw[2], avenue], [raw[10], raw[13], wolska]]:
		var a: Vector2 = elevation[0]
		var b: Vector2 = elevation[1]
		width = kit_front_out(a, b, _out(raw, a, b))
		kit_night("office_rows")
		_row230_curtains(0.48, width - 0.48, elevation[2], _g + 4.82, _g + 33.04,
				3.5, M3_GLASS, M3_SCREEN, M3_FRAME)
		kit_shade(0.15, width - 0.15, _g + 33.29, 0.16, M3_SCREEN)
		# The wider vertical blades are a separate layer above the curtain mullions.
		kit_face(0.14)
		for centre: float in kit_rhythm(0.48, width - 0.48, elevation[2]):
			var fin := centre - 0.41
			kit_lesenes(fin - 0.11, fin + 0.11, _g + 4.83, _g + 32.91, 1, M3_FRAME, 0.22)
	for edge: int in [2, 9, 13, 19]:
		width = _row230_face(raw, edge)
		_row230_curtains(0.45, width - 0.45, [1.3, 1, 1, 1, -0.55, 1, 1, 1],
				_g + 5.0, _g + 32.91, 3.5, M3_GLASS, M3_SCREEN, M3_FRAME)
	var courses := _row230_courses(5.75, 8, 3.51)
	for edge: int in [3, 5, 6, 8, 15, 18]:
		width = _row230_face(raw, edge)
		kit_panes(_spread(0.65, width - 0.65, maxi(1, roundi(width / 2.75))),
				courses, 1.33, 2.18, M3_GLASS)
	for upper: PackedVector2Array in [north, south]:
		for edge: int in [0, 2] if upper == north else [4]:
			width = _row230_face(upper, edge)
			kit_ribbon(0.75, width - 0.75, _g + 34.0, 2.22, 3.17, M3_FRAME, M3_GLASS)
	var ground := _ring_out(raw, -0.75)
	width = kit_front_out(ground[0], ground[2], _out(ground, ground[0], ground[2]))
	kit_night("office_rows")
	for centre: float in kit_rhythm(1.3, width - 1.3, [1, 1.2, -1, 1, 1, 1]):
		kit_shopfront(centre, _g + 0.19, _g + 3.24, 2.3, M3_FRAME, M3_GLASS, M3_SCREEN)
	var a := ground[4]
	var b := ground[7]
	width = kit_front_out(a, b, _out(ground, a, b))
	kit_night("office_rows")
	kit_lobby(width * 0.50 - 3.5, width * 0.50 + 3.5, 3.80, Color("#dec296"))
	kit_shade(width * 0.5 - 4.0, width * 0.5 + 4.0, _g + 4.25, 0.35, M3_SCREEN)


func _m4_facade(foot: PackedVector2Array, body: PackedVector2Array, attic: PackedVector2Array,
		annex: PackedVector2Array) -> void:
	var rows := _row230_courses(8.15, 4, 3.46)
	var width := _row230_face(body, 0)
	var street := [1, 1, 1, 1, 1, 1, 1, -0.45, 1, 1, 1, 1, 1, 1, 1, -0.5, 1, 1, 1, 1, 1, 1]
	var bays := kit_rhythm(0.75, width - 0.75, street)
	kit_casements(bays, rows, 1.62, 0.69, M4_FRAME, M4_GLASS, Bars.NONE, false)
	for i in [6, 13]:
		var seam := (bays[i] + bays[i + 1]) * 0.5
		kit_lesenes(seam - 0.34, seam + 0.34, _g + 7.2, _g + 22.11, 1, M4_STONE, 0.68)
	kit_shade(0.14, width - 0.14, _g + 22.73, 0.42, M4_WALL)
	for edge: int in [4, 5]:
		width = _row230_face(body, edge)
		var rhythm := [1.1, 1, 1] if edge == 4 else [1, 1, 1, 1, 1, 1, 1, -0.45, 1, 1, 1, 1, 1, 1, 1]
		bays = kit_rhythm(0.8, width - 0.8, rhythm)
		kit_casements(bays, rows, 1.65, 0.70, M4_FRAME, M4_GLASS, Bars.MULLION, true, M4_STONE)
		kit_lesenes(0.45, width - 0.40, _g + 7.2, _g + 22.11, 2, M4_STONE, 0.68)
		kit_shade(0.14, width - 0.14, _g + 22.73, 0.42, M4_WALL)
	for edge: int in [0, 4, 5]:
		width = _row230_face(attic, edge)
		var rhythm := street if edge == 0 else (
				[1, 1, 1] if edge == 4 else [1, 1, 1, 1, 1, 1, 1, -0.45, 1, 1, 1, 1, 1, 1, 1])
		kit_panes(kit_rhythm(0.8, width - 0.8, rhythm), [_g + 23.02], 1.02, 0.81, M4_GLASS)

	# Follow both survey edges of the shallow bend. A single chord buries most of
	# the shop glazing behind the signed plinth.
	for edge: int in [5, 7]:
		width = _row230_face(foot, edge)
		var rhythm := [1, 1, 1, -0.55, 1, 1] if edge == 5 else [1, 1, 1, 1, -0.45, 1, 1, 1, 1, 1, 1, 1]
		var lower_bays := kit_rhythm(0.95, width - 0.95, rhythm)
		kit_panes(lower_bays, [_g + 4.85], 1.20, 1.48, M4_GLASS)
		for centre: float in lower_bays:
			kit_shopfront(centre, _g + 0.23, _g + 2.85, 1.64, M4_BASE, M4_GLASS, M4_BASE)
		kit_shade(0.30, width - 0.30, _g + 3.93, 0.23, M4_STONE)

	width = _row230_face(foot, 13)
	var corner := 3.6 if _o.distance_to(foot[13]) < 0.1 else width - 3.6
	kit_arcade(0.7, width - 0.7, _g + 0.27, _g + 4.05, 12, M4_STONE, M4_BASE, M4_GLASS)
	kit_lobby(corner - 1.4, corner + 1.4, 2.97, M4_ENTRY)
	kit_face(0.15)
	kit_letters("DALEKA", corner, _g + 3.60, 0.48, M4_LETTERS, M_LAMP)
	kit_face(0.0)
	kit_panes(_spread(0.9, width - 0.9, 14), [_g + 4.82], 1.20, 1.42, M4_GLASS)
	for edge: int in [7, 8, 10]:
		width = _row230_face(body, edge)
		kit_panes(_spread(0.85, width - 0.85, maxi(1, roundi(width / 3.8))), rows, 1.26, 1.63, M4_GLASS)
	for edge: int in [1, 3, 5]:
		width = _row230_face(annex, edge)
		kit_panes(_spread(0.55, width - 0.55, maxi(1, roundi(width / 3.1))),
				[_g + 1.4], 1.12, 1.36, M4_GLASS)


func _m5_facade(body: PackedVector2Array) -> void:
	var width := _row230_face(body, 2, "public_dark")
	var bays := kit_rhythm(0.85, width - 0.85, [1, 1, 1, 1, 1, 1, 1, 1, -0.45,
			1, 1, 1, 1, 1, 1, 1, 1, 1, -0.45, 1, 1, 1, 1, 1, 1, 1, 1])
	var rows := _row230_courses(6.45, 5, 3.64)
	var central: Array[Vector2i] = []
	for i in bays.size():
		if bays[i] >= 34.0 and bays[i] <= 50.0:
			central.append(Vector2i(i, 0))
			central.append(Vector2i(i, 1))
	kit_casements(bays, rows, 1.97, 0.77, M5_FRAME, M5_GLASS, Bars.MULLION, true, Color.TRANSPARENT, central)
	for u: float in [35.7, 41.5, 47.3]:
		for y: float in rows.slice(0, 2):
			kit_face(0.055)
			kit_tenement_window(u, y, 2.50, 0.95, M5_FRAME, M5_WALL.lightened(0.13),
					Head.SEGMENTAL, M5_GLASS, Bars.MULLION)
			_kquad(u - 1.05, u + 1.05, y + 0.54, y + 0.66, 0.22, M5_WALL.lightened(0.18))
			for dx: float in [-0.75, -0.25, 0.25, 0.75]:
				_kquad(u + dx - 0.045, u + dx + 0.045, y - 0.07, y + 0.54, 0.22, M5_WALL)
	kit_face(0.0)
	kit_casements(bays, [_g + 24.47], 1.56, 0.64, M5_FRAME, M5_GLASS, Bars.MULLION, false)
	kit_lesenes(0.5, width - 0.5, _g + 5.6, _g + 26.4, 26, M5_WALL.darkened(0.20), 0.32)
	kit_face(0.075)
	kit_shade(0.15, width - 0.15, _g + 24.12, 0.57, M5_WALL)
	kit_face(0.0)
	kit_shade(0.15, width - 0.15, _g + 26.71, 0.29, M5_WALL)
	for edge: int in [1, 3]:
		width = _row230_face(body, edge, "public_dark")
		bays = kit_rhythm(0.6, width - 0.6, [1, -0.35, 1, 1, 1, 1])
		kit_casements(bays, rows, 1.95, 0.70, M5_FRAME, M5_GLASS, Bars.NONE, true)
		kit_panes(bays, [_g + 24.47], 1.34, 1.42, M5_GLASS)
		kit_shade(0.2, width - 0.2, _g + 24.12, 0.55, M5_WALL)
	width = _row230_face(body, 0, "public_dark")
	kit_panes(_spread(0.95, width - 0.95, 18), rows, 1.36, 1.88, M5_GLASS)
	kit_panes(_spread(0.95, width - 0.95, 18), [_g + 24.47], 1.25, 1.38, M5_GLASS)


## The middle bays sit at the building line. Only the end galleries retain the 2 m recess.
func _m5_ground(foot: PackedVector2Array) -> void:
	var stone := Color("#a39a86")
	var bottom := _g - 1.0
	var top := _g + 5.4
	for edge: int in [0, 1, 3, 5, 7]:
		var a := foot[edge]
		var b := foot[(edge + 1) % foot.size()]
		_wall(a, b, bottom, top, _out(foot, a, b), stone if edge in [1, 7] else M5_BASE)
	kit_front_out(foot[7] + foot[5] - foot[6], foot[2] + foot[4] - foot[3], Vector2.LEFT)
	kit_night("public_dark")
	var doors := [8.0, 29.8, 35.4, 40.9, 74.4]
	var openings := [8.0, 14.0, 19.0, 24.2, 29.8, 35.4, 40.9, 46.5, 55.0, 60.5, 66.2, 74.4, 80.2, 84.5]
	for band: Vector3 in [Vector3(0, 11, -2), Vector3(11, 71.5, 0), Vector3(71.5, 89.2, -2)]:
		var last := band.x
		kit_face(band.z)
		for u: float in openings:
			if u < band.x or u > band.y:
				continue
			var span := Vector2(u - 1.1, u + 1.1)
			var pavement := _m5_pavement(span)
			var door := doors.has(u)
			var sill := pavement + (0.30 if u == 40.9 else 0.0 if door else 0.6)
			var head := minf(top - 0.16, sill + 4.5)
			_kquad(last, span.x, bottom, top, _face, stone)
			if band.z == 0.0:
				_kquad(last + 0.20, minf(last + 1.10, span.x - 0.18),
						pavement + 0.78, head - 0.36, 0.087, stone.darkened(0.10))
			_m5_opening(span, sill, head, bottom, top, stone, door)
			if door and u != 40.9:
				_cap(_lrect(Rect2(span.x, _face - 0.30, span.y - span.x, 0.30)), sill, stone)
			last = span.y
		_kquad(last, band.y, bottom, top, _face, stone)
	kit_face(0.0)
	for i in 10:
		var u := 16.45 + i * 5.7
		_kquad(u - 0.19, u + 0.19, bottom, top, 0.055, stone.lightened(0.12))
	for u: float in [0.43, 5.65, 10.55, 71.94, 77.12, 82.39, 88.74]:
		var pier := _lrect(Rect2(u - 0.36, -0.67, 0.72, 0.67))
		_prism(pier, bottom, top, M5_WALL, Color.TRANSPARENT)
		_collide(pier)
	_m5_main_entry(40.9, _m5_pavement(Vector2(39.8, 42.0)), stone)
	# The bronze openings go round both corners, flat in the wall: a car passes these ends at a crossing.
	for edge: int in [1, 7]:
		var width := kit_front_out(foot[edge], foot[(edge + 1) % foot.size()], _out(foot, foot[edge], foot[(edge + 1) % foot.size()]))
		kit_night("public_dark")
		for k in 4:
			var u := width * (k + 0.5) / 4.0
			var sill := _m5_pavement(Vector2(u - 1.1, u + 1.1)) + 0.6
			_kquad(u - 1.35, u + 1.35, sill - 0.12, _g + 5.2, 0.03, stone.lightened(0.14))
			_kquad(u - 1.1, u + 1.1, sill, _g + 4.95, 0.06, Color("#6a5232"))
			_kquad(u - 0.98, u + 0.98, sill + 0.1, _g + 4.85, 0.09, Color("#606d65"), M_GLASS)


func _m5_pavement(span: Vector2) -> float:
	var pavement := -INF
	for u: float in [span.x, (span.x + span.y) * 0.5, span.y]:
		var p := _w(u, _face + 0.5)
		pavement = maxf(pavement, map.terrain_height(p.x, p.y))
	return pavement


## Deep bronze sash, with two fanlights above a transom and a pale stone surround.
func _m5_opening(span: Vector2, sill: float, head: float, bottom: float, top: float, stone: Color, door: bool) -> void:
	var a := span.x
	var b := span.y
	var u := (a + b) * 0.5
	var front := _face
	var back := front - 0.30
	var bronze := Color("#6a5232")
	var glass := Color("#606d65")
	var trim := stone.lightened(0.14)
	_kquad(a, b, bottom, sill, front, stone)
	_kquad(a, b, head, top, front, trim)
	_wall(_w(a, back), _w(a, front), sill, head, _a, stone.darkened(0.26))
	_wall(_w(b, front), _w(b, back), sill, head, -_a, stone.darkened(0.36))
	_kquad(a, b, sill, head, back, bronze)
	var rail := head - 1.23
	for pane: Vector2 in [Vector2(a + 0.10, u - 0.045), Vector2(u + 0.045, b - 0.10)]:
		if door:
			_kquad(pane.x, pane.y, sill + 0.24, rail - 0.10, back + 0.04, glass, M_GLASS)
		_kquad(pane.x, pane.y, rail + 0.08, head - 0.10, back + 0.04, glass.lightened(0.13), M_GLASS)
	if door:
		_kquad(u - 0.16, u - 0.10, sill + 0.88, sill + 1.15, back + 0.08, Color("#b8a182"))
	else:
		_kquad(a + 0.10, b - 0.10, sill + 0.10, rail - 0.10, back + 0.04, glass, M_GLASS)


func _m5_main_entry(u: float, pavement: float, stone: Color) -> void:
	for i in 2:
		_kbox(u - 1.1, u + 1.1, -0.31 + i * 0.64, 0.33 + i * 0.32,
				pavement - 0.22, pavement + (2 - i) * 0.15, stone.lightened(0.10))
	_kquad(u + 1.34, u + 2.00, pavement + 1.48, pavement + 1.94, 0.12, Color("#91292f"))
	_kquad(u - 2.01, u - 1.30, pavement + 1.47, pavement + 1.80, 0.12, Color("#193b62"))
	kit_face(0.16)
	kit_letters("38/42", u - 1.655, pavement + 1.55, 0.165, Color.WHITE)
	kit_face(0.0)
	for side: float in [-1.0, 1.0]:
		var x := u + side * 1.68
		var base := _w(x, 0.0)
		var tip := _w(x + side * 0.24, 0.64)
		var y := pavement + 3.05
		_beam(Vector3(base.x, y, base.y), Vector3(tip.x, y + 0.78, tip.y), 0.055, PAL_DARK_STEEL, false)
		kit_bicolour_flag(Vector3(tip.x, y + 0.72, tip.y), _b * 0.51 + _a * side * 0.18, 0.46,
				Color.WHITE, Color("#bf2844"))


## Restrict the cream wash to the southern bays of the Krucza range and its end wall.
func _m5_upper_stone(body: PackedVector2Array) -> void:
	for edge in body.size():
		var a := body[edge]
		var b := body[(edge + 1) % body.size()]
		var out := _out(body, a, b)
		if edge == 2:
			var seam := a.lerp(b, 0.19)
			kit_flood(FLOOD_CREAM)
			_wall(a, seam, _g + 5.4, _g + 27.15, out, M5_WALL)
			_flood = false
			_wall(seam, b, _g + 5.4, _g + 27.15, out, M5_WALL, a.distance_to(seam))
		else:
			if edge == 1:
				kit_flood(FLOOD_CREAM)
			_wall(a, b, _g + 5.4, _g + 27.15, out, M5_WALL)
			_flood = false
