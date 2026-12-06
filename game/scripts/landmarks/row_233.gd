extends "res://scripts/landmarks/wola_offices.gd"
## Row 233. The map rings own shell replacement. The measured planes carry the roof breaks
## and the shared kit dresses the street and court faces.

const M20_ORIGIN := Vector2(-467.5, 602.6)
const M20_AXIS := Vector2(0.292, 0.956)
const M20_PLAN := [
	[-0.3, 0.0], [59.6, -0.4], [59.4, 53.3], [45.3, 53.3],
	[45.7, 13.1], [13.8, 13.0], [-0.3, 12.6],
]


func _find_row_233() -> void:
	var school := _outline_at(Vector2(574.0, -2620.0))
	if school.size() >= 3:
		# The vertex mean falls in the open yard.
		_add_site("m16", [school, _square(_centre(school), 0.5)])
	var raszynska := _outline_at(Vector2(-2372.0, 1427.0))
	if raszynska.size() >= 3:
		_add_site("m17", [raszynska])
	var slominskiego := _outline_at(Vector2(-1600.0, -2688.0))
	if slominskiego.size() >= 3:
		_add_site("m18", [slominskiego])
	var north := _outline_at(Vector2(1484.0, -2483.0))
	var south := _outline_at(Vector2(1532.0, -2379.0))
	if north.size() >= 3 and south.size() >= 3:
		_add_site("m19", [north, south])
	var krucza := _outline_at(Vector2(-458.0, 650.0))
	if krucza.size() >= 3:
		_add_site("m20", [krucza, _square(_centre(krucza), 0.5)])
		# The full LoD2 run also carries the colonnade and the northern ranges.
		# Clip triangles at the target L, keeping the shared run's own centre outside the zone.
		var cut := _largest(Geometry2D.offset_polygon(krucza, 0.4, Geometry2D.JOIN_MITER))
		lod2_tops.append([cut, -2.0, M20_ORIGIN])


func _build_row_233(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["zone"][0]
	_g = _ground_under(ring)
	_mode = M_STONE
	match site["key"]:
		"m16":
			_build_m16(_g)
		"m17":
			_build_m17(_g)
		"m18":
			_build_m18(_g)
		"m19":
			_build_m19(ring, site["zone"][1])
		"m20":
			_build_m20(_g)
	for i in (2 if site["key"] == "m19" else 1):
		_collide(site["zone"][i])


func _row233_front(ring: PackedVector2Array, edge: int, profile: String, top: float) -> float:
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	kit_night(profile, top)
	return width


func _row233_levels(offsets: Array) -> Array:
	return offsets.map(func(offset: float) -> float: return _g + offset)


func _row233_entry(u: float, hw: float, accent: Color, wall: Color, glass: Color, closes := true) -> void:
	kit_gateway(u, _g, 2.65, hw, accent, false)
	kit_lobby(u - hw + 0.13, u + hw - 0.13, 2.48, glass, closes)
	kit_canopy(u, _g + 3.48, hw + 0.28, 0.85, accent, wall)


func _build_m16(g: float) -> void:
	kit_front(Vector2(565.4, -2621.2), Vector2(596.8, -2644.6))
	var wall := Color("#cdbca8")
	var accent := Color("#8b7869")
	var frame := Color("#f0eee6")
	var roof := Color("#606977")
	# The tall Targowa arm meets the lower cross-wing along the inside of its north end.
	var classroom := _lpoly([[-1.0, 13.5], [14.4, 13.5], [14.2, 53.8], [-3.1, 53.7],
		[-2.7, 16.0], [-1.0, 15.8]])
	_prism(classroom, g - 0.9, g + 14.8, wall, roof)
	var workshop := _lpoly([[0.0, 0.2], [47.5, 0.2], [47.5, 15.9],
		[14.4, 15.9], [14.4, 13.5], [0.0, 13.5]])
	_prism(workshop, g - 0.9, g + 11.1, wall, roof.lightened(0.035))
	var yard := _lpoly([[14.4, 15.9], [47.5, 15.9], [47.5, 22.7], [14.4, 22.9]])
	_prism(yard, g - 0.9, g + 7.8, wall, roof.darkened(0.12))
	_lbox(24.7, 9.0, 15.2, 1.4, g + 11.1, g + 11.85, roof.darkened(0.24), M_STONE, roof)
	_lbox(6.4, 22.5, 1.8, 1.25, g + 14.8, g + 16.0, wall.lightened(0.12))
	_lbox(44.3, 4.7, 3.2, 3.1, g + 11.1, g + 12.1, wall, M_STONE, roof)
	var gym := _lpoly([[47.5, 0.2], [57.6, 0.2], [57.6, 10.4], [59.5, 10.4],
		[59.5, 18.2], [47.5, 18.2]])
	_prism(gym, g - 0.9, g + 7.4, wall, roof.darkened(0.12))
	var court_strip := _lpoly([[47.5, 18.2], [59.5, 18.2], [59.4, 24.2], [47.5, 24.2]])
	_prism(court_strip, g - 0.9, g + 3.8, wall, roof.darkened(0.2))
	_lbox(49.2, 19.7, 0.75, 0.62, g + 3.8, g + 10.0, Color("#945a50"))
	var tail := _lpoly([[-3.1, 53.7], [8.0, 53.8], [7.9, 72.3], [-3.1, 72.2]])
	_prism(tail, g - 0.9, g + 4.1, wall.darkened(0.13), roof.darkened(0.2))

	var w := _row233_front(classroom, 3, "public_dark", 14.8)
	var bays := kit_rhythm(0.35, w - 0.45, [-0.7, 1.15, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1.15])
	kit_casements(bays, _row233_levels([1.0, 4.52, 7.7, 11.05]), 1.94, 0.81, frame,
		PAL_GLASS_DARK, Bars.MULLION)
	kit_shade(0.08, w - 0.08, g + 14.75, 0.36, wall)
	_row233_entry(1.27, 0.83, accent, wall, Color("#a08d72"))
	kit_stair_strip(1.27, g + 3.73, g + 13.2, 0.5, frame)
	kit_ledge(2.18, w - 0.08, g + 0.12, 0.54, accent)

	w = _row233_front(workshop, 0, "public_dark", 11.1)
	bays = kit_rhythm(1.0, w - 0.7, [1.15, 1, 1, 1, 1, -0.75, 1, 1, 1, 1, 1.2])
	kit_casements(bays, _row233_levels([1.1, 4.54, 7.6]), 2.08, 1.23, frame,
		PAL_GLASS_DARK, Bars.MULLION)
	kit_shade(0.07, w - 0.07, g + 11.05, 0.32, wall)
	kit_ledge(0.1, w - 0.1, g + 0.13, 0.5, accent)
	w = _row233_front(workshop, 5, "public_dark", 11.1)
	kit_casements(kit_rhythm(w * 0.36, w - 0.45, [1, 1.15]),
		_row233_levels([4.6, 7.82]), 1.4, 0.68, frame, PAL_GLASS_DARK, Bars.MULLION, false)

	w = _row233_front(classroom, 1, "public_dark", 14.8)
	kit_panes(kit_rhythm(0.7, w - 10.7, [1, 1, 1, 1, 1, 1, 1, 1]),
		_row233_levels([1.15, 4.55, 7.85, 11.2]), 1.8, 1.78, PAL_GLASS_DARK)
	w = _row233_front(classroom, 2, "public_dark", 14.8)
	kit_casements(kit_rhythm(2.1, w - 1.2, [1.2, -0.85, 1, 1]),
		_row233_levels([4.4, 7.75, 11.1]), 2.05, 0.83, frame, PAL_GLASS_DARK, Bars.MULLION, false)
	w = _row233_front(yard, 2, "public_dark", 7.8)
	kit_panes(kit_rhythm(1.5, w - 1.5, [1, 1, 1, 1, 1, 1, 1]),
		_row233_levels([1.0, 4.45]), 2.5, 1.88, PAL_GLASS_DARK)
	w = _row233_front(gym, 0, "public_dark", 7.4)
	kit_ribbon(0.85, w - 0.85, g + 4.24, 1.84, 2.7, frame)
	w = _row233_front(gym, 3, "public_dark", 7.4)
	kit_ribbon(0.95, w - 0.95, g + 4.24, 1.84, 2.3, frame)
	w = _row233_front(tail, 1, "public_dark", 4.1)
	kit_panes(kit_rhythm(1.0, w - 1.0, [1, 1, 1, 1]), [g + 1.25], 1.6, 1.35, PAL_GLASS_DARK)


func _build_m17(g: float) -> void:
	kit_front(Vector2(-2383.8, 1388.1), Vector2(-2362.5, 1389.9))
	var wall := Color("#b9aa89")
	var accent := Color("#766856")
	var frame := Color("#e9e5d8")
	var roof := Color("#51545a")
	var slab := _lpoly([[10.3, 19.2], [26.2, 19.2], [26.2, 20.2], [28.0, 20.2],
		[28.0, 26.7], [26.2, 26.7], [26.2, 69.4], [8.4, 69.4], [8.4, 55.8],
		[10.3, 55.8]])
	_prism(slab, g - 0.9, g + 15.7, wall, roof)
	var north := _lpoly([[0.0, 0.0], [21.4, 0.0], [21.4, 19.2], [12.3, 19.2],
		[12.3, 10.1], [0.0, 10.1]])
	_prism(north, g - 0.9, g + 11.0, wall, roof.lightened(0.035))
	var west := _lpoly([[6.5, 52.0], [10.3, 52.0], [10.3, 55.8], [8.4, 55.8],
		[8.4, 68.4], [3.4, 68.4], [3.4, 56.1], [6.5, 56.1]])
	_prism(west, g - 0.9, g + 3.8, wall.darkened(0.14), roof.darkened(0.12))
	_lbox(23.0, 37.5, 1.6, 2.0, g + 15.7, g + 17.4, wall.darkened(0.1), M_STONE, roof)
	_lbox(3.8, 7.8, 1.4, 1.2, g + 11.0, g + 13.0, wall.darkened(0.1), M_STONE, roof)

	var w := _row233_front(slab, 9, "public_dark", 15.7)
	var bays := kit_rhythm(0.6, w - 0.6, [1, 1, 1, 1.2, -0.65, 1, 1, 1, 1.2, 1, 1])
	kit_casements(bays, _row233_levels([1.05, 4.55, 8.05, 11.55]), 2.23, 1.14,
		frame, PAL_GLASS_DARK, Bars.MULLION)
	kit_shade(0.08, w - 0.08, g + 15.62, 0.42, wall)
	kit_ledge(0.12, w - 0.12, g + 0.12, 0.51, accent)

	w = _row233_front(slab, 7, "public_dark", 15.7)
	for y: float in _row233_levels([4.48, 8.05]):
		kit_loggia(w * 0.23, y, 2.52, w * 0.18, Rail.SCREEN, frame, wall)
		kit_loggia(w * 0.76, y, 2.52, w * 0.18, Rail.SCREEN, frame, wall)
	kit_stair_strip(w * 0.5, g + 4.46, g + 14.1, 0.57, frame)
	kit_ribbon(1.0, w * 0.44, g + 11.63, 2.0, 1.8, frame)
	kit_ribbon(w * 0.56, w - 1.0, g + 11.63, 2.0, 1.8, frame)

	w = _row233_front(north, 0, "public_dark", 11.0)
	kit_casements(kit_rhythm(0.85, w - 0.85, [1, 1, -0.75, 1.35, 1.35]),
		_row233_levels([1.06, 4.24, 7.42]), 2.13, 1.16, frame, PAL_GLASS_DARK, Bars.MULLION)
	kit_ledge(0.1, w - 0.1, g + 0.1, 0.5, accent)
	w = _row233_front(north, 5, "public_dark", 11.0)
	kit_casements(kit_rhythm(0.65, w - 0.65, [1.15, 1.25]), _row233_levels([4.24, 7.42]),
		2.13, 1.22, frame, PAL_GLASS_DARK, Bars.MULLION, false)
	_row233_entry(w * 0.49, 1.5, accent, wall, Color("#b4a084"))
	w = _row233_front(slab, 6, "public_dark", 15.7)
	kit_casements(kit_rhythm(0.65, w - 0.65, [1.2, -0.65, 1, 1.15]),
		_row233_levels([1.05, 4.55, 8.05, 11.55]), 2.18, 1.23, frame, PAL_GLASS_DARK, Bars.MULLION, false)
	w = _row233_front(slab, 5, "public_dark", 15.7)
	kit_panes(kit_rhythm(0.8, w - 0.8, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]),
		_row233_levels([1.15, 4.65, 8.15, 11.65]), 2.1, 2.0, PAL_GLASS_DARK)
	w = _row233_front(west, 5, "public_dark", 3.8)
	kit_panes(kit_rhythm(1.1, w - 1.1, [1, 1, 1]), [g + 1.85], 1.55, 1.0, PAL_GLASS_DARK)


func _build_m18(g: float) -> void:
	kit_front(Vector2(-1627.1, -2691.9), Vector2(-1576.1, -2664.3))
	var wall := Color("#c6bda7")
	var accent := Color("#796c61")
	var frame := Color("#e7e5db")
	var roof := Color("#4c4f5e")
	var slab := _lpoly([[0.0, 0.0], [58.0, 0.0], [58.0, -16.5], [51.2, -16.5],
		[51.2, -12.0], [6.3, -12.0], [0.0, -12.0]])
	_prism(slab, g - 0.9, g + 11.8, wall, roof)
	var annex := _lpoly([[-11.7, -9.4], [0.0, -9.4], [0.0, -12.0], [6.3, -12.0],
		[6.3, -19.4], [-11.7, -19.4]])
	_prism(annex, g - 0.9, g + 7.4, wall.darkened(0.12), roof.darkened(0.12))
	var roof_frame := Color("#c1c1b7")
	_parapet(_lrect(Rect2(-11.35, -19.1, 10.95, 9.35)), g + 7.4, 0.75, roof_frame)
	for u in [-9.2, -6.6, -4.0, -1.4]:
		_lbox(u, -14.43, 0.14, 4.6, g + 7.4, g + 8.08, roof_frame)
	for u in [13.6, 24.0, 36.0, 47.0]:
		_lbox(u, -6.3, 1.2, 0.65, g + 11.8, g + 12.35, roof.lightened(0.13))

	var w := _row233_front(slab, 0, "office_rows", 11.8)
	var bays := kit_rhythm(0.8, w - 0.8, [1.15, 1, 1, -0.9, 1.25, 1, 1.2, -0.7, 1, 1, 1.1])
	for sill: float in _row233_levels([1.22, 4.55, 7.88]):
		for u: float in bays:
			kit_ribbon(u - 1.98, u + 1.98, sill, 1.94, 1.31, frame)
	kit_shade(0.1, w - 0.1, g + 11.75, 0.42, wall)
	kit_ledge(0.1, w - 0.1, g + 0.11, 0.42, accent)
	_row233_entry((bays[2] + bays[3]) * 0.5, 1.05, accent, wall, Color("#b3a188"))

	w = _row233_front(slab, 4, "office_rows", 11.8)
	bays = kit_rhythm(0.7, w - 0.7, [1.3, 1, -0.8, 1.1, 1, 1, -0.9, 1, 1.1, 1, 1.3])
	kit_casements(bays, _row233_levels([4.73, 8.06]), 1.73, 1.4, frame,
		PAL_GLASS_DARK, Bars.MULLION, false)
	kit_panes(bays, [g + 1.4], 2.8, 1.73, PAL_GLASS_DARK)
	kit_ledge(0.08, w - 0.08, g + 11.31, 0.19, accent, 0.1)
	w = _row233_front(slab, 1, "office_rows", 11.8)
	bays = kit_rhythm(2.1, w - 1.3, [2.2, 1.25])
	for sill: float in _row233_levels([1.22, 4.55, 7.88]):
		kit_ribbon(bays[0] - 2.9, bays[0] + 2.9, sill, 1.94, 1.46, frame)
		kit_ribbon(bays[1] - 1.51, bays[1] + 1.51, sill, 1.94, 1.51, frame)
	w = _row233_front(slab, 2, "office_rows", 11.8)
	kit_panes([w * 0.3, w * 0.68], _row233_levels([1.35, 4.68, 8.01]), 1.65, 1.68, PAL_GLASS_DARK)
	w = _row233_front(annex, 0, "office_rows", 7.4)
	kit_casements(kit_rhythm(0.65, w - 0.65, [1, -0.8, 1.2]), _row233_levels([1.14, 4.37]),
		1.72, 1.49, frame, PAL_GLASS_DARK, Bars.MULLION, false)
	w = _row233_front(annex, 4, "office_rows", 7.4)
	kit_panes(kit_rhythm(0.75, w - 0.75, [1.1, 1, -0.75, 1, 1.2]),
		_row233_levels([1.14, 4.37]), 2.62, 1.72, PAL_GLASS_DARK)
	w = _row233_front(annex, 5, "office_rows", 7.4)
	kit_panes([w * 0.32, w * 0.68], _row233_levels([1.2, 4.43]), 1.7, 1.62, PAL_GLASS_DARK)


func _build_m19(north: PackedVector2Array, south: PackedVector2Array) -> void:
	var wall := Color("#a46350")
	var roof := Color("#696f76")
	var plant := Color("#a7adb0")
	var green := Color("#667150")
	var north_plan := _simplify(north, 0.35)
	var south_plan := _simplify(south, 0.35)
	_g = _ground_under(north)
	_prism(north_plan, _g - 0.9, _g + 22.2, wall, roof)
	kit_front(Vector2(1504.3, -2438.4), Vector2(1525.8, -2446.4))
	# The equipment sits back from the Nieporęcka parapet, leaving the corner terraces visible.
	_lbox(11.8, -23.0, 3.1, 16.5, _g + 22.2, _g + 24.2, plant)
	_lbox(0.9, -34.2, 0.75, 9.5, _g + 22.2, _g + 22.38, green)
	_row233_monopol(north_plan, 3, 4, [0, 2, 6, 10, 13, 14, 15, 19],
		[1.3, 1, 1, 1.8, 1, 1, -0.7, 1, 1, 1.8, 1, 1.3], [3, 8], wall)
	_g = _ground_under(south)
	_prism(south_plan, _g - 0.9, _g + 22.2, wall, roof)
	kit_front(Vector2(1507.4, -2429.9), Vector2(1529.0, -2437.9))
	_lbox(13.3, 24.0, 3.0, 16.0, _g + 22.2, _g + 24.2, plant)
	_lbox(14.1, 61.9, 3.2, 16.0, _g + 22.2, _g + 24.2, plant)
	_lbox(21.4, 40.4, 0.7, 36.2, _g + 22.2, _g + 22.38, green)
	_row233_monopol(south_plan, 12, 11, [0, 3, 5, 9],
		[1.3, 1, 1, 1, 1.8, 1, 1, -0.7, 1.3, 1, 1, 1.8, 1, 1, 1.25], [4, 10], wall)


func _row233_monopol(ring: PackedVector2Array, street: int, passage: int, returns: Array,
		rhythm: Array, oriels: Array, wall: Color) -> void:
	var accent := Color("#c38972")
	var frame := Color("#3e4147")
	var glass := Color("#47525f")
	var g := _g
	var w := _row233_front(ring, street, "office_rows", 22.2)
	# These weights run from the passage to the outside end of each street bar.
	if (_o - ring[passage]).length() > 30.0:
		rhythm.reverse()
		oriels = oriels.map(func(i: int) -> int: return rhythm.size() - 2 - i)
	var bays := kit_rhythm(0.85, w - 0.85, rhythm)
	var group: float = (w - 1.7) / rhythm.reduce(func(sum: float, bay: float) -> float: return sum + absf(bay), 0.0)
	for i in bays.size():
		var u := bays[i]
		if i in oriels:
			kit_oriel(u, g + 3.7, g + 21.95, group * 0.73, frame, frame.lightened(0.16), glass, 3.63, 0.38)
		else:
			kit_curtain(u - group * 0.37, u + group * 0.37, g + 3.72, g + 21.86,
				group * 0.74, 3.63, glass, frame.darkened(0.16), frame)
	kit_ledge(0.1, w - 0.1, g + 3.68, 0.24, accent, 0.11)
	kit_panes(bays, [g + 0.48], group * 0.68, 2.55, glass)

	w = _row233_front(ring, passage, "office_rows", 22.2)
	bays = kit_rhythm(0.7, w - 0.7, [1.15, 1, 1.2, 1, 1.15])
	for i in bays.size():
		var u := bays[i]
		kit_curtain(u - 1.65, u + 1.65, g + 3.8, g + 21.9, 1.65, 3.63, glass, frame, frame.darkened(0.23))
		if i == 2:
			_row233_entry(u, 1.56, frame, wall, Color("#b6a18a"), false)
		else:
			kit_shopfront(u, g + 0.16, g + 2.81, 1.58, frame, glass, accent)

	for edge: int in returns:
		w = _row233_front(ring, edge, "office_rows", 22.2)
		var n := maxi(2, roundi(w / 7.0))
		var step := (w - 1.14) / n
		var cols := range(n).map(func(i: int) -> float: return 0.57 + step * (i + 0.5))
		kit_panes(cols, _row233_levels([0.65, 4.8, 8.42, 12.04, 15.66, 19.28]),
			step * 0.72, 2.56, glass)


func _build_m20(g: float) -> void:
	kit_front(M20_ORIGIN, M20_ORIGIN + M20_AXIS)
	var wall := Color("#cbc6ba")
	var accent := Color("#93877a")
	var frame := Color("#565451")
	var roof := Color("#a8adb6")
	var wing := _lpoly(M20_PLAN)
	var run := 0.0
	for edge in wing.size():
		var a := wing[edge]
		var b := wing[(edge + 1) % wing.size()]
		var out := _out(wing, a, b)
		if edge < 2:
			kit_flood(FLOOD_CREAM)
			_wall(a, b, g - 0.9, g + 4.42, out, wall.darkened(0.10), run)
			_flood = false
			_wall(a, b, g + 4.42, g + 22.6, out, wall, run)
		else:
			_wall(a, b, g - 0.9, g + 22.6, out, wall, run)
		run += a.distance_to(b)
	var top := _largest(Geometry2D.offset_polygon(wing, 0.24, Geometry2D.JOIN_MITER))
	_prism(top, g + 22.6, g + 23.0, wall.lightened(0.09), roof)
	_lbox(14.5, 7.8, 2.65, 2.1, g + 23.0, g + 25.2, wall.lightened(0.07), M_STONE, roof)
	_lbox(46.8, 7.7, 2.7, 2.25, g + 23.0, g + 25.2, wall.lightened(0.07), M_STONE, roof)

	for edge in [0, 1]:
		var w := _row233_front(wing, edge, "public_dark", 22.6)
		var rhythm := [1.1, 1, 1, 1, 1, 1, 1, 1, -0.85, 1, 1, 1, 1, 1, 1, 1, 1.15] if edge == 0 \
			else [1.2, 1, 1, 1, 1, 1, 1, -0.8, 1, 1, 1, 1, 1, 1, 1.15]
		rhythm.reverse()
		var bays := kit_rhythm(0.8, w - 0.8, rhythm)
		kit_casements(bays, _row233_levels([10.25, 14.32, 18.39]), 2.95, 0.76, frame,
			PAL_GLASS_DARK, Bars.MULLION, false)
		for u: float in bays:
			kit_lesenes(u - 1.25, u - 0.88, g + 9.81, g + 21.94, 1, wall.lightened(0.22), 0.37)
			kit_lesenes(u + 0.88, u + 1.25, g + 9.81, g + 21.94, 1, wall.lightened(0.22), 0.37)
		kit_casements(bays, _row233_levels([1.33, 5.73]), 2.88, 0.83, frame,
			PAL_GLASS_DARK, Bars.MULLION, true, Color.TRANSPARENT,
			[Vector2i(bays.size() - 2, 0), Vector2i(bays.size() - 1, 0)] if edge == 1 else [])
		kit_shade(0.12, w - 0.12, g + 22.55, 0.54, wall)
		kit_shade(0.12, w - 0.12, g + 9.73, 0.35, wall)
		kit_flood(FLOOD_CREAM)
		kit_ledge(0.12, w - 0.12, g + 0.12, 0.96, accent, 0.22)
		kit_ledge(0.12, w - 0.12, g + 4.62, 0.31, wall.darkened(0.12), 0.24)
		kit_ledge(0.12, w - 0.12, g + 9.36, 0.42, wall, 0.19)
		if edge == 1:
			kit_arcade(w - 7.1, w - 0.45, g + 0.17, g + 4.42, 2, wall, wall,
				PAL_GLASS_DARK, false, false)
		_flood = false
	for edge in [3, 4]:
		var w := _row233_front(wing, edge, "public_dark", 22.6)
		var n := roundi(w / 3.5)
		var step := w / n
		var cols := range(n).map(func(i: int) -> float: return step * (i + 0.5))
		kit_panes(cols, _row233_levels([1.42, 5.82, 10.34, 14.41, 18.48]), 1.55, 2.74, PAL_GLASS_DARK)
