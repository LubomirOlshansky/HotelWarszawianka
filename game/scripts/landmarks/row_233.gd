extends "res://scripts/landmarks/shared.gd"
## Row 233. The map rings own shell replacement. The measured planes carry the roof breaks
## and the shared kit dresses the street and court faces.

const M20_ORIGIN := Vector2(-467.5, 602.6)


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
			_build_m20()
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


func _build_m20() -> void:
	# Both rows use the same court datum and Żurawia grid, including the joint at u = 162.
	_g = map.terrain_height(-557.0, 635.0)
	var g := _g
	var origin := Vector2(-634.8, 653.6)
	kit_front(origin, origin + Vector2(167.3, -50.1))
	var wall := Color("#d3cec2")
	var trim := Color("#f6f2e7")
	var felt := Color("#a7a9ab")
	var wing := _lpoly([[162, -1], [175.6, -1], [175.6, 58.8], [121.6, 58.8], [121.6, 44.7], [162, 44.7], [162, 13]])
	_mh_flat(wing, -2.0, 23.45, wall, felt, trim)
	# Stop the cornice at the party wall. The other row picks it up at the same two points.
	var lip := _ring_out(wing, 0.86)
	lip[0] = _w(162, -1.86)
	lip[6] = _w(161.14, 13.86)
	_prism(lip, g + 21.8, g + 22.44, trim, trim)
	for v: float in [16.5, 46.4]:
		_lbox(166.4, v, 2.72, 2.45, g + 23, g + 25.2, wall, M_STONE, felt.lightened(0.18))
		_lbox(166.4, v, 1.15, 0.24, g + 25.2, g + 25.38, Color("#636770"))
	for u: float in [165.8, 171.9]:
		for v: float in _spread(1, 44, 8):
			if u < 170 and absf(v - 16.5) < 3.5:
				continue
			_lbox(u, v, 0.69, 1.03, g + 23, g + 23.56, Color("#81858a"), M_STONE, trim)
			kit_pitch_rooflight(Vector3(u, g + 23.49, v), Vector2(1.4, 2.1), Vector2.ZERO, trim, Color("#677281"))
	for v: float in [47.1, 56.1]:
		for u: float in _spread(123, 174, 9):
			if v < 50 and absf(u - 166.4) < 4:
				continue
			_lbox(u, v, 1.13, 0.66, g + 23, g + 23.52, Color("#81858a"), M_STONE, trim)
			kit_pitch_rooflight(Vector3(u, g + 23.45, v), Vector2(2.28, 1.36), Vector2.ZERO, trim, Color("#677281"))
	_dress_m20(wing, wall, trim)


func _dress_m20(wing: PackedVector2Array, wall: Color, trim: Color) -> void:
	var g := _g
	kit_flood(FLOOD_CREAM)
	# Żurawia's last three, Krucza, Wspólna, then the garden returns.
	for face: Array in [[0, [[2.4, 11.4, 3]]], [1, [[1.9, 10.9, 3], [12, 48, 12], [49, 58, 3]]],
			[2, [[2, 11, 3], [13.5, 40.5, 9], [43, 52, 3]]], [4, [[1, 28, 9], [29, 38, 3]]], [5, [[2.4, 29.4, 9]]]]:
		var w := _row233_front(wing, face[0], "public_dark", 23.0)
		var street: bool = face[0] < 3
		var krucza: bool = face[0] == 1
		_flood = street
		if krucza:
			_m20_plinth(w)
		else:
			_kquad(0, w, g - 1.8, g + 4.08, 0.035, Color("#bdb7aa"))
			_kquad(0, w, g - 1.8, g + 0.84, 0.07, Color("#988f80"))
			for y: float in [1.04, 1.78, 2.52, 3.26, 4.0]:
				_kquad(0, w, g + y, g + y + 0.075, 0.07, Color("#9f988b"))
		_flood = false
		kit_ledge(0.52, w - 0.52, g + 7.54, 0.46, trim, 0.47)
		kit_shade(0, w, g + 7.54, 0.29, wall)
		kit_shade(0, w, g + 21.8, 0.48, wall)
		_kquad(0, w, g + 22.91, g + 23.07, 0.04, Color("#98958f"))
		for group: Array in face[1]:
			var cols := _spread(group[0], group[1], group[2])
			var relief := 0.24 if group[2] == 3 else 0.0
			if relief > 0:
				kit_proud_block(group[0] - 0.6, group[1] + 0.6, relief, g + 8.0, g + 21.8, wall)
			kit_face(relief)
			if street:
				var piers := _spread(group[0] - 1.45, group[1] + 1.45, group[2] + 1)
				kit_proud_lesenes(piers, g + 8.0, g + 21.8, 0.72, 0.38, Color("#e7e3d9"))
				for u: float in cols:
					_kquad(u - 0.94, u + 0.94, g + 8.08, g + 21.25, relief + 0.03, Color("#bdb9b0"))
					_kquad(u - 0.97, u + 0.97, g + 20.99, g + 21.22, relief + 0.17, Color("#766f64"))
			kit_casements(cols, [g + 8.57, g + 11.97, g + 15.37, g + 18.77], 2.06, 0.71, trim, Color("#46525e"), Bars.MULLION)
			kit_face(0.06)
			if krucza:
				kit_casements(cols, [g + 4.87], 2.02, 0.73, trim, Color("#505961"), Bars.NONE)
				for u: float in cols:
					for dx: float in [-0.25, 0.25]:
						_kquad(u + dx - 0.03, u + dx + 0.03, g + 4.87, g + 6.75, 0.21, Color("#393630"))
			else:
				kit_casements(cols, [g + 1.28, g + 4.87], 2.02, 0.73, trim, Color("#505961"), Bars.MULLION)
			kit_face(0)


## Wide sandstone courses above the pavement, with shallow, dark recesses behind the iron bars.
func _m20_plinth(width: float) -> void:
	var stone := Color("#8e7d64")
	var iron := Color("#38352f")
	var bottom := _g - 2.0
	var mid := _w(width * 0.5, 0.5)
	var top := minf(_g + 4.50, map.terrain_height(mid.x, mid.y) + 3.3)
	var count := floori(width / 3.7)
	var last := 0.0
	var proud := 0.18
	for i in count:
		var u := width * 0.5 + (i - (count - 1) * 0.5) * 3.7
		var a := u - 0.6
		var b := u + 0.6
		var p := _w(u, 0.5)
		var sill: float = map.terrain_height(p.x, p.y) + 0.3
		var head := sill + 0.6
		_kquad(last, a, bottom, top, proud, stone)
		_kquad(a, b, bottom, sill, proud, stone)
		_kquad(a, b, head, top, proud, stone)
		_kquad(a, b, sill, head, 0.035, stone.darkened(0.76))
		_wall(_w(a, 0.035), _w(a, proud), sill, head, _a, stone.darkened(0.23))
		_wall(_w(b, proud), _w(b, 0.035), sill, head, -_a, stone.darkened(0.34))
		for dx: float in [-0.3, 0.0, 0.3]:
			_kquad(u + dx - 0.03, u + dx + 0.03, sill, head, 0.12, iron)
		last = b
	_kquad(last, width, bottom, top, proud, stone)
	for drop: float in [0.07, 0.77, 1.47]:
		_kquad(0.0, width, top - drop - 0.06, top - drop, proud + 0.027, stone.darkened(0.23))
	_wall(_w(0.0, 0.0), _w(0.0, proud), bottom, top, -_a, stone)
	_wall(_w(width, proud), _w(width, 0.0), bottom, top, _a, stone)
