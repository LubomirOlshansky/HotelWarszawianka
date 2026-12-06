extends "res://scripts/landmarks/wola_offices.gd"
## Row 237 whole-building models at Wał Miedzeszyński, Grochowska, Żelazna, Pańska and Nowowiejska.

# First points identify the unnamed OSM rings in both centrum.json and index site_parts.
const ROW_237_RINGS := {
	"m36": [Vector2(1497.6, -110.1)],
	"m37": [Vector2(2036.2, -1519.2)],
	"m39": [Vector2(-2181.5, 315.6), Vector2(-2288.2, 378.7),
		Vector2(-2249.3, 338.5), Vector2(-2159.6, 308.0)],
	# The taller Pańska 73 owns shared coarse pick cells at the end of the M39 annex.
	"m38": [Vector2(-2124.0, 323.0)],
	"m40": [Vector2(-1108.5, 1557.4)],
}
# These LoD2 runs have their bounds centres in courtyards or notches outside the actual rings.
const ROW_237_LOD2_CENTRES := {
	"m38": [Vector2(-2140.97, 315.90)],
	"m39": [Vector2(-2275.97, 361.31), Vector2(-2255.57, 352.15), Vector2(-2164.59, 326.53)],
	"m40": [Vector2(-1078.64, 1592.59)],
}


func _find_row_237() -> void:
	var outlines := {}
	for anchors: Array in ROW_237_RINGS.values():
		for anchor: Vector2 in anchors:
			outlines[anchor] = PackedVector2Array()
	for building: Dictionary in data.get("buildings", []):
		var points: Array = building["p"]
		if points.size() < 6 or not str(building.get("name", "")).is_empty():
			continue
		var first := Vector2(points[0], points[1])
		if outlines.has(first):
			outlines[first] = _pts(points)
	for key: String in ROW_237_RINGS:
		var parts: Array[PackedVector2Array] = []
		for anchor: Vector2 in ROW_237_RINGS[key]:
			if not (outlines[anchor] as PackedVector2Array).is_empty():
				parts.append(outlines[anchor])
		if parts.size() != ROW_237_RINGS[key].size():
			continue
		var zone := parts.duplicate()
		# Suppress just the errant shell centres, leaving neighbouring buildings in the open courts.
		for part: PackedVector2Array in parts:
			var centre := _centre(part)
			if not Geometry2D.is_point_in_polygon(centre, part):
				zone.append(_box_poly(Rect2(centre - Vector2(0.4, 0.4), Vector2(0.8, 0.8))))
		for centre: Vector2 in ROW_237_LOD2_CENTRES.get(key, []):
			zone.append(_box_poly(Rect2(centre - Vector2(0.4, 0.4), Vector2(0.8, 0.8))))
		_add_site(key, zone)
		sites[-1]["parts"] = parts


func _build_m36(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["parts"][0]
	_g = _ground_under(ring)
	_mode = M_STONE
	var wall := Color("#cfc9bc")
	kit_front(Vector2(1475.7, -156.6), Vector2(1506.0, -116.2))
	_prism(ring, _g - 0.85, _g + 7.1, wall, Color("#5e6369"))
	var middle := _lpoly([[5.0, 0.0], [36.5, 0.0], [36.5, 10.35],
		[17.3, 10.35], [17.3, 13.42], [4.95, 13.38]])
	var end := _lpoly([[36.5, 0.0], [50.5, 0.0], [50.4, 6.9], [50.3, 10.4], [36.5, 10.35]])
	_prism(middle, _g + 7.1, _g + 8.1, wall, Color("#54575c"))
	_prism(end, _g + 7.1, _g + 8.45, wall, Color("#686e79"))
	_collide(ring)
	_dress_m36(ring, wall)


func _build_m37(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["parts"][0]
	_g = _ground_under(ring)
	_mode = M_STONE
	kit_front(Vector2(2009.0, -1508.8), Vector2(2070.1, -1503.1))
	_prism(ring, _g - 0.85, _g + 1.2, Color("#827976"), Color.TRANSPARENT)
	_prism(ring, _g + 1.2, _g + 19.4, Color("#c0b6a4"), Color("#737983"))
	_parapet(ring, _g + 19.4, 0.27, Color("#d4d2ca"))
	_lbox(26.9, -10.65, 19.5, 1.95, _g + 19.4, _g + 20.7,
		Color("#b2afa5"), M_STONE, Color("#858991"))
	_lbox(53.9, -9.65, 7.5, 2.7, _g + 19.4, _g + 22.4,
		Color("#c9c9c2"), M_STONE, Color("#80858c"))
	_collide(ring)
	_dress_m37(ring)


func _build_m38(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["parts"][0]
	_g = _ground_under(ring)
	_mode = M_STONE
	var wall := Color("#c7c8c2")
	var roof := Color("#555a60")
	kit_front(Vector2(-2158.8, 307.8), Vector2(-2132.2, 298.9))
	_prism(ring, _g - 0.85, _g + 18.4, wall, roof.darkened(0.10))
	var tall := _lpoly([[-0.78, 0.0], [28.05, 0.0], [28.15, 10.55], [-0.06, 10.55]])
	_prism(tall, _g + 18.4, _g + 31.1, wall, roof)
	_lbox(14.1, 5.3, 13.2, 4.55, _g + 31.1, _g + 34.4, wall, M_STONE, roof)
	_lbox(5.1, 5.7, 1.6, 1.35, _g + 34.4, _g + 35.35, wall.darkened(0.13))
	_lbox(21.8, 5.8, 1.85, 1.2, _g + 34.4, _g + 35.05, wall.darkened(0.13))
	_collide(ring)
	_dress_m38(ring, wall)


func _build_m39(site: Dictionary) -> void:
	var parts: Array[PackedVector2Array] = site["parts"]
	_g = _ground_under(parts[0])
	_mode = M_STONE
	var wall := Color("#cbc6b9")
	var street_roof := Color("#50565b")
	var yard_roof := Color("#696b66")
	kit_front(Vector2(-2237.0, 334.2), Vector2(-2181.5, 315.6))
	var eave := _g + 17.8
	_prism(parts[0], _g - 0.9, eave, wall, yard_roof)
	_gable(0.25, 58.5, 6.45, 6.15, eave, 4.7, wall, street_roof)
	_gable(1.25, 59.6, 32.35, 6.75, eave, 3.2, wall, yard_roof)
	_gable(-29.5, 1.23, 35.75, 3.25, eave, 2.6, wall, yard_roof)
	_hip(-11.35, 46.1, 7.75, 7.15, eave, 3.4, yard_roof)

	# The transverse street gable breaks the main pitch.
	kit_front(_w(23.0, 0.24), _w(23.0, 8.24))
	_gable(0.0, 6.2, 0.0, 3.0, eave + 0.05, 4.55, wall, street_roof.lightened(0.10), false)
	kit_front(Vector2(-2237.0, 334.2), Vector2(-2181.5, 315.6))

	# The eastern half of the court is glazed. The west half remains open to the ground.
	var glass := Color("#56788d")
	var atrium := _rect(35.8, 19.9, 16.8, 7.45)
	var shoulders := _rect(35.8, 19.9, 16.8, 5.0)
	var crown := _rect(35.8, 19.9, 16.8, 1.5)
	_frustum(atrium, eave - 0.16, shoulders, eave + 1.85, glass)
	_frustum(shoulders, eave + 1.85, crown, eave + 2.8, glass.lightened(0.10), glass.lightened(0.14))

	_prism(parts[1], _g - 0.9, _g + 15.5, wall.darkened(0.06), yard_roof)
	_gable(-62.9, -31.0, 6.4, 6.2, _g + 15.5, 4.3, wall, street_roof)
	_prism(parts[2], _g - 0.9, _g + 8.4, wall.darkened(0.10), street_roof.lightened(0.13))

	var annex_wall := Color("#bba18e")
	var annex_roof := Color("#785954")
	_prism(parts[3], _g - 0.9, _g + 10.8, annex_wall, annex_roof)
	var annex_front := _lpoly([[58.51, 0.0], [81.65, -0.18], [82.55, 11.1], [59.2, 11.25]])
	_prism(annex_front, _g + 10.8, _g + 17.0, wall.lightened(0.12), Color("#8d9295"))
	_gable(60.45, 83.1, 28.65, 2.5, _g + 10.8, 2.4, annex_wall, annex_roof)
	kit_front(_w(80.7, 12.0), _w(81.0, 26.5))
	_gable(0.0, 14.0, 0.0, 2.15, _g + 10.8, 2.65, annex_wall, annex_roof.lightened(0.08))
	for ring: PackedVector2Array in parts:
		_collide(ring)
	_dress_m39(parts, wall)


func _build_m40(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["parts"][0]
	_g = _ground_under(ring)
	_mode = M_STONE
	var brick := Color("#875146")
	var roof := Color("#575b60")
	var eave := _g + 18.4
	_prism(ring, _g - 0.9, _g + 1.05, Color("#b1a58e"), Color.TRANSPARENT)
	_prism(ring, _g + 1.05, eave, brick, roof.darkened(0.08))
	kit_front(Vector2(-1108.4, 1553.0), Vector2(-1047.2, 1556.4))
	_gable(0.35, 60.8, 7.6, 7.2, eave, 3.8, brick, roof)
	kit_front(Vector2(-1100.2, 1631.7), Vector2(-1049.4, 1604.1))
	_gable(0.4, 57.3, -9.87, 7.47, eave, 3.8, brick, roof)
	kit_front(Vector2(-1047.7, 1568.7), Vector2(-1049.35, 1602.8))
	_gable(0.25, 33.5, 4.25, 3.8, eave, 1.9, brick, roof.lightened(0.06))
	_collide(ring)
	_dress_m40(ring, brick)


## Establish an OSM face and restore its night profile after kit_front_out resets it.
func _row237_face(ring: PackedVector2Array, edge: int, profile: String) -> float:
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	kit_night(profile)
	return width


func _dress_m36(ring: PackedVector2Array, wall: Color) -> void:
	var accent := Color("#8b786b")
	var frame := Color("#484d50")
	var glass := Color("#607680")
	var base := _g
	var width := _row237_face(ring, 8, "retail_podium")
	var pavement := _w(width * 0.5, 0.65)
	_g += clampf(map.terrain_height(pavement.x, pavement.y) - base, 0.0, 3.2)
	var bays := kit_rhythm(0.6, width - 0.6, [1.4, 1.35, -0.65, 1, 0.9, 0.9, -0.55, 1, 1.15])
	for i in bays.size():
		var u := bays[i]
		if i == 1:
			kit_lobby(u - 1.8, u + 1.8, 3.15, Color("#8d7961"), true)
			kit_canopy(u, _g + 3.35, 2.05, 0.95, accent, wall)
		elif i in [2, 3, 4]:
			kit_ribbon(u - 1.95, u + 1.95, _g + 0.9, 2.05, 1.3, frame, glass)
		else:
			kit_shopfront(u, _g + 0.25, _g + 3.25, 2.85 if i == 0 else 2.15, frame, glass, accent)
	kit_face(0.065)
	kit_lesenes(bays[0] - 2.1, bays[0] + 1.1, _g + 0.70, _g + 3.13, 4, frame.lightened(0.18), 0.09)
	kit_face(0.0)
	kit_letters("NADBRZEG", bays[0], _g + 3.36, 0.42, Color("#f4e4bb"), M_LAMP)
	kit_shade(0.6, width - 0.7, _g + 4.08, 0.13, wall)
	_g = base

	# The lower river-side openings follow the steps in the building's plan.
	for edge: int in [0, 1, 4]:
		width = _row237_face(ring, edge, "retail_podium")
		kit_ribbon(0.45, width - 0.45, _g + 4.0, 1.8, 2.3, frame, glass)
		kit_panes(kit_rhythm(0.5, width - 0.5, [1, 1, -1.25, 1]), [_g + 1.0], 0.85, 1.2, glass)
	width = _row237_face(ring, 9, "retail_podium")
	kit_casements(kit_rhythm(0.3, width - 0.35, [-1.9, 0.6, 0.6]), [_g + 4.1], 1.45, 0.38,
			frame, glass, Bars.NONE, false)

	# Steel supports and the folded sign stand on the existing northwest roof.
	kit_front(Vector2(1475.7, -156.6), Vector2(1506.0, -116.2))
	for u: float in [7.15, 14.85]:
		_lbox(u, 5.0, 0.16, 0.23, _g + 8.1, _g + 14.45, frame)
	_lbox(11.0, 8.9, 0.16, 0.23, _g + 8.1, _g + 14.45, frame)
	var sign := _lpoly([[6.45, 4.7], [15.55, 4.7], [11.0, 9.3]])
	_prism(sign, _g + 11.6, _g + 15.2, Color("#89544e"), frame)
	var sign_width := _row237_face(sign, 0, "retail_podium")
	kit_crown_band(_g + 11.86, _g + 14.97, Color("#857567"), 0.27, sign_width - 0.27)
	kit_face(0.12)
	kit_letters("WISŁA", sign_width * 0.5, _g + 12.78, 1.1, Color("#e9d7b3"))
	kit_front(Vector2(1475.7, -156.6), Vector2(1506.0, -116.2))
	for u: float in [23.0, 27.5, 32.0]:
		kit_chimney(u, 6.4, _g + 8.1, 0.44, frame, 0.57)


func _dress_m37(ring: PackedVector2Array) -> void:
	var wall := Color("#c0b6a4")
	var accent := Color("#827976")
	var frame := Color("#eeeae2")
	var glass := Color("#64747c")
	var rows := [_g + 3.15, _g + 7.13, _g + 11.28, _g + 15.44]
	# The street face has a blind west end and a shallow step between its classroom runs.
	var west_width := _row237_face(ring, 7, "public_dark")
	var west := kit_rhythm(0.55, west_width - 0.45, [1, 1, 1, 1, 1])
	kit_casements(west, rows, 2.07, 0.77, frame, glass, Bars.CROSS, true,
			Color.TRANSPARENT, [Vector2i(4, 0)])
	kit_panes(west.slice(0, 4), [_g + 0.65], 0.92, 0.47, glass)
	kit_lobby(west[4] - 1.35, west[4] + 1.35, 3.05, Color("#8c7d6a"), true)
	kit_canopy(west[4], _g + 3.27, 1.43, 1.45, accent, wall)
	kit_shade(0.22, west_width - 0.16, _g + 19.27, 0.43, wall)
	var street_width := _row237_face(ring, 6, "public_dark")
	var bays := kit_rhythm(0.65, street_width - 0.6,
			[1, 1, 1, 1, 1, 0.85, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1])
	kit_casements(bays, rows, 2.07, 0.77, frame, glass, Bars.CROSS)
	kit_panes(bays, [_g + 0.65], 0.92, 0.47, glass)
	kit_shade(0.22, street_width - 0.20, _g + 19.27, 0.43, wall)
	for y: float in [6.42, 10.55, 14.73]:
		kit_shade(0.25, street_width - 0.26, _g + y, 0.14, wall)

	var width := _row237_face(ring, 3, "public_dark")
	bays = kit_rhythm(0.9, width - 0.9, [1, 1, 1, 1, 1, -0.5])
	kit_casements(bays.slice(0, 4), rows, 1.95, 0.76, frame, glass, Bars.MULLION, false)
	kit_stair_strip(bays[4], _g + 2.4, _g + 17.6, 0.51, frame, glass, 3.8)
	kit_shade(0.25, width - 0.25, _g + 19.25, 0.35, wall)
	width = _row237_face(ring, 2, "public_dark")
	kit_casements(kit_rhythm(0.6, width - 0.6, [1, 1, -0.6]), rows, 1.7, 0.65, frame, glass,
			Bars.NONE, false)
	for edge: int in [0, 13, 14]:
		width = _row237_face(ring, edge, "public_dark")
		kit_panes(_spread(0.5, width - 0.5, roundi(width / 2.6)), rows, 1.42, 1.84, glass)
	kit_front(Vector2(2009.0, -1508.8), Vector2(2070.1, -1503.1))
	for at: Vector2 in [Vector2(8.8, -9.2), Vector2(11.0, -10.9)]:
		kit_chimney(at.x, at.y, _g + 20.7, 0.48, frame, 0.64)
	for u: float in [55.7, 57.1, 58.5, 59.9]:
		kit_chimney(u, -8.15, _g + 22.4, 0.38, accent.lightened(0.30), 0.48)


func _dress_m38(ring: PackedVector2Array, wall: Color) -> void:
	var accent := Color("#6d7980")
	var frame := Color("#393f46")
	var glass := Color("#526a7b")
	kit_front(Vector2(-2158.8, 307.8), Vector2(-2132.2, 298.9))
	var tall_east := _w(28.05, 0.0)
	var tall_west := _w(-0.78, 0.0)
	for y: float in [13.15, 16.15, 19.89, 23.26, 26.64]:
		var width := _row237_face(ring, 10, "office_rows")
		if y > 18.4:
			width = kit_front(tall_east, tall_west)
			kit_night("office_rows")
		var bay := (width - 1.65) / 6.0
		for u: float in kit_rhythm(0.7, width - 0.95, [1, 1, 1, 0.95, 1, 1]):
			var module := bay * (0.8 if y > 18.4 else 0.5)
			kit_ribbon(u - bay * 0.43, u + bay * 0.43, _g + y, 2.1, module, wall.lightened(0.12), glass)
		kit_shade(0.7, width - 0.7, _g + y + 2.32, 0.11, wall)
	var street_width := _row237_face(ring, 10, "office_rows")
	var lower := kit_rhythm(0.65, street_width - 8.8, [1.35, 1.35, 1])
	for i in lower.size():
		var hw := 2.4 if i < 2 else 1.8
		kit_curtain(lower[i] - hw, lower[i] + hw, _g + 3.65, _g + 12.65, 1.45, 3.0, glass, accent, frame)
	var side := kit_rhythm(street_width - 8.3, street_width - 0.7, [1, 1])
	kit_casements(side, [_g + 6.0, _g + 9.36], 2.13, 1.55, frame, glass, Bars.MULLION, false)
	var entry := street_width * 0.40
	for ground_bays: Array in [_spread(1.05, entry - 2.65, 4),
			_spread(entry + 2.65, street_width - 1.20, 7)]:
		kit_panes(ground_bays, [_g + 0.52], 1.43, 2.55, glass, 0.075)
	kit_lobby(entry - 2.40, entry + 2.40, 3.15, Color("#857a69"))
	kit_canopy(entry, _g + 3.38, 3.23, 1.32, accent, wall)

	# Project the shorter Żelazna wing's rhythm onto the long east edge.
	var width := _row237_face(ring, 11, "office_rows")
	var wing := kit_rhythm(0.65, width - 10.7, [1.1, 1.15, 1, -0.55, 1])
	for y: float in [1.35, 4.7, 8.02, 11.35, 14.65]:
		for u: float in wing:
			kit_ribbon(u - 1.37, u + 1.37, _g + y, 1.75, 1.5, frame, glass)
	var upper_end := kit_rhythm(width - 10.3, width - 0.45, [-2.3, 0.75, -0.7])
	kit_casements(upper_end, [_g + 24.4, _g + 27.7], 1.7, 0.67, frame, glass, Bars.NONE, false)

	width = _row237_face(ring, 5, "office_rows")
	kit_panes(_spread(0.45, width - 0.45, 7), [_g + 4.6, _g + 8.0, _g + 11.4, _g + 14.7],
			1.55, 1.78, glass)
	width = _row237_face(ring, 6, "office_rows")
	kit_panes(_spread(0.55, width - 0.55, 4), [_g + 5.5, _g + 9.6, _g + 13.9],
			2.05, 1.48, glass)

	kit_front(Vector2(-2158.8, 307.8), Vector2(-2132.2, 298.9))
	var rear_a := _w(-0.06, 10.55)
	var rear_b := _w(28.15, 10.55)
	var attic_a := _w(27.3, 0.75)
	var attic_b := _w(0.9, 0.75)
	width = kit_front(attic_a, attic_b)
	kit_night("office_rows")
	var bays := kit_rhythm(0.35, width - 0.35, [1, 1, 1, 0.95, 1, 1])
	for u: float in bays:
		kit_ribbon(u - 1.82, u + 1.82, _g + 31.82, 1.95, 1.8, wall.lightened(0.10), glass)
	kit_shade(0.06, width - 0.06, _g + 34.28, 0.16, wall)
	width = kit_front(rear_a, rear_b)
	kit_night("office_rows")
	kit_panes(_spread(0.52, width - 0.52, 6), [_g + 19.9, _g + 23.3, _g + 26.7],
			2.36, 1.62, glass)


func _dress_m39(parts: Array[PackedVector2Array], wall: Color) -> void:
	var accent := Color("#928574")
	var frame := Color("#4c4b45")
	var glass := Color("#657785")
	var front: PackedVector2Array = parts[0]
	var rows := [_g + 4.55, _g + 7.65, _g + 10.8, _g + 13.92]
	# The shallow steps in the Pańska facade separate the first six axes.
	var street_groups := {33: [0.95], 35: [0.95, 1.05, 0.9], 37: [1.0, 1.1],
		38: [1, 1, 1, 1, -0.45, 1, 1, 1, 1, 1.1, 1.1]}
	for edge: int in street_groups:
		var width := _row237_face(front, edge, "office_rows")
		var bays := kit_rhythm(0.22, width - 0.22, street_groups[edge])
		for y: float in rows:
			for u: float in bays:
				var half_width := minf(0.73, width / 7.0)
				if y == rows[0] or y == rows[2]:
					kit_tenement_window(u, y, 1.66, half_width, frame, accent, Head.LINTEL, glass, Bars.MULLION)
				else:
					kit_casement(u, y, 1.66, half_width, frame, glass, Bars.TEE, false)
		for i in bays.size():
			var u := bays[i]
			if edge == 38 and i == 7:
				kit_gateway(u, _g + 0.15, 2.60, 1.12, accent)
				kit_lobby(u - 0.87, u + 0.87, 2.48, Color("#8c7a64"))
			elif i % 2 == 0:
				kit_shopfront(u, _g + 0.24, _g + 2.77, minf(1.19, width / 4.0), frame, glass, accent)
		kit_shade(0.13, width - 0.13, _g + 17.65, 0.31, wall)
		if edge != 38:
			kit_shade(0.24, width - 0.24, _g + 4.27, 0.15, wall)

	var width := _row237_face(parts[1], 2, "office_rows")
	var bays := kit_rhythm(0.6, width - 0.6, [1, 1, 1, -0.6, 1, 1, 1, 1])
	kit_casements(bays, rows.slice(0, 3), 1.63, 0.69, frame, glass, Bars.MULLION, true)
	for u: float in bays:
		kit_panes([u], [_g + 1.5, _g + 13.08], 1.38, 1.36, glass)
	kit_shade(0.2, width - 0.2, _g + 15.32, 0.32, wall)

	# Three contiguous short runs make the 5941 street head.
	for segment: Array in [[25, [1.1]], [26, [-0.9, 1.1]], [28, [1.15]]]:
		width = _row237_face(parts[2], segment[0], "office_rows")
		bays = kit_rhythm(0.32, width - 0.32, segment[1])
		kit_casements(bays, [_g + 1.1, _g + 4.85], 1.74, 0.83, frame, glass, Bars.MULLION, false)
		kit_shade(0.16, width - 0.16, _g + 8.33, 0.27, wall)

	width = kit_front_out(parts[3][32], parts[3][0], Vector2(-0.32, -0.95))
	kit_night("office_rows")
	bays = kit_rhythm(0.65, width - 0.65, [1, 1, 1, 1, 1, 1, 1])
	kit_casements(bays, [_g + 7.6, _g + 11.23, _g + 14.32], 1.42, 0.62, frame, glass, Bars.MULLION, false)
	for i in [0, 1, 2, 4, 5, 6]:
		kit_shopfront(bays[i], _g + 0.23, _g + 2.95, 1.24, frame, glass, accent)
	kit_gateway(bays[3], _g + 0.15, 2.55, 0.96, accent)
	kit_lobby(bays[3] - 0.75, bays[3] + 0.75, 2.30, Color("#8b7864"))
	kit_shade(0.15, width - 0.15, _g + 16.85, 0.33, wall)

	for edge: int in [6, 10, 13, 14, 16, 18, 20, 23, 29, 30]:
		width = _row237_face(front, edge, "office_rows")
		kit_panes(_spread(0.35, width - 0.35, roundi(width / 3.9)), rows, 1.45, 1.59, glass)
	for edge: int in [1, 4, 5, 27, 31]:
		width = _row237_face(parts[3], edge, "office_rows")
		kit_panes(_spread(0.35, width - 0.35, roundi(width / 3.7)), rows.slice(0, 2), 1.25, 1.46, glass)

	kit_front(Vector2(-2237.0, 334.2), Vector2(-2181.5, 315.6))
	kit_night("office_rows")
	var dormers := [3.6, 7.7, 11.8, 16.0, 30.25, 36.4, 42.4, 48.2, 54.0]
	var dormer_wall := wall.darkened(0.10)
	for u: float in dormers:
		_prism(_rect(u, 3.65, 0.62, 0.74), _g + 19.52, _g + 21.32, dormer_wall, Color.TRANSPARENT)
		_hip(u, 3.65, 0.66, 0.80, _g + 21.32, 0.42, Color("#555b5b"))
	for u: float in [4.0, 12.5, 22.0, 36.0, 43.0, 56.9]:
		kit_chimney(u, 33.75, _g + 20.2, 1.18, accent.lightened(0.13), 0.78)
	_row237_atrium_grid()

	# Glazed west end of the atrium follows the office schedule with a cool pane strip.
	var a := _w(18.94, 15.12)
	var b := _w(18.94, 24.70)
	kit_front(_w(58.0, 2.91), _w(0.0, 2.91))
	kit_night("office_rows")
	for u: float in dormers:
		kit_casement(58.0 - u, _g + 20.12, 0.88, 0.31, frame, glass, Bars.NONE, false)
	width = kit_front(a, b)
	kit_night("office_rows")
	kit_ribbon(0.14, width - 0.12, _g + 18.22, 0.60, 2.30, Color("#738791"), Color("#7d9ba8"))


## Narrow metal ribs follow the existing faceted roof, with no extra surface or material.
func _row237_atrium_grid() -> void:
	var ribs := Color("#78919d")
	var section := [Vector2(12.62, 17.79), Vector2(14.9, 19.71), Vector2(18.4, 20.66),
			Vector2(21.4, 20.66), Vector2(24.9, 19.71), Vector2(27.18, 17.79)]
	for i in section.size() - 1:
		var a: Vector2 = section[i]
		var b: Vector2 = section[i + 1]
		var slope := Vector3(_b.x * (a.y - b.y), b.x - a.x, _b.y * (a.y - b.y)).normalized()
		for u: float in [19.3, 23.4, 27.5, 31.6, 35.7, 39.8, 43.9, 48.0, 52.1]:
			var al := _w(u - 0.045, a.x)
			var ar := _w(u + 0.045, a.x)
			var br := _w(u + 0.045, b.x)
			var bl := _w(u - 0.045, b.x)
			_quad(Vector3(al.x, _g + a.y, al.y), Vector3(ar.x, _g + a.y, ar.y),
					Vector3(br.x, _g + b.y, br.y), Vector3(bl.x, _g + b.y, bl.y), slope, ribs)
	for at: Vector2 in section.slice(1, -1):
		var a := _w(19.25, at.x - 0.04)
		var b := _w(52.15, at.x - 0.04)
		var c := _w(52.15, at.x + 0.04)
		var d := _w(19.25, at.x + 0.04)
		_quad(Vector3(a.x, _g + at.y + 0.03, a.y), Vector3(b.x, _g + at.y + 0.03, b.y),
				Vector3(c.x, _g + at.y + 0.03, c.y), Vector3(d.x, _g + at.y + 0.03, d.y), Vector3.UP, ribs)


func _dress_m40(ring: PackedVector2Array, brick: Color) -> void:
	var accent := Color("#c7b9a0")
	var frame := Color("#e2dfd5")
	var glass := Color("#62727a")
	var rows := [_g + 2.25, _g + 6.05, _g + 9.90, _g + 13.78]
	var street := {3: [1, 1, 1], 5: [1, 1, 1, 1, 1, 1, 1], 7: [1.35],
			8: [1.35], 10: [1, 1, 1, 1, 1, 1, 1], 12: [1, 1, 1]}
	for edge: int in street:
		var width := _row237_face(ring, edge, "public_dark")
		var bays := kit_rhythm(0.16, width - 0.16, street[edge])
		for y: float in rows:
			for i in bays.size():
				var u := bays[i]
				if edge == 5 and i == 4 and y == rows[0]:
					kit_lobby(u - 0.89, u + 0.89, 3.10, Color("#8f7f68"))
					kit_canopy(u, _g + 3.34, 1.01, 0.79, accent.darkened(0.22), brick)
				elif edge in [3, 12] and y in [rows[0], rows[1]]:
					kit_tenement_window(u, y, 1.93, 0.64, frame, brick.lightened(0.17),
							Head.ARCH, glass, Bars.MULLION)
				else:
					kit_casement(u, y, 2.07, 0.68, frame, glass, Bars.MULLION, false)
		kit_shade(0.12, width - 0.12, _g + 17.72, 0.32, brick)
		kit_panes(bays, [_g + 0.46], 0.79, 0.43, glass)

	# The Filtrowa wing follows the diagonal masonry faces and their projecting heads.
	var wings := {23: [1, 1, 1], 25: [1, 1, 1, 1, 1, 1], 27: [1.25, 1.25],
		29: [1, 1, 1, 1, 1, 1], 31: [1, 1, 1], 32: [1, 1, -0.55, 1, 1],
		16: [1, 1], 20: [-0.75, 1, 1], 65: [1, 1, -0.55, 1, 1]}
	for edge: int in wings:
		var width := _row237_face(ring, edge, "public_dark")
		var bays := kit_rhythm(0.33, width - 0.33, wings[edge])
		kit_casements(bays, rows, 1.95, 0.62, frame, glass, Bars.NONE, false)
		kit_shade(0.18, width - 0.18, _g + 17.75, 0.33, brick)
	for edge: int in [37, 42, 44, 45, 47, 49, 50, 56]:
		var width := _row237_face(ring, edge, "public_dark")
		kit_panes(_spread(0.30, width - 0.30, roundi(width / 3.0)), rows, 1.36, 1.85, glass)

	kit_front(Vector2(-1108.4, 1553.0), Vector2(-1047.2, 1556.4))
	for u: float in [3.5, 8.5, 13.0, 17.6, 22.9, 28.8, 34.4, 39.2, 45.2, 50.6, 56.2]:
		kit_chimney(u, 5.4, _g + 20.6, 1.60, accent.darkened(0.15), 0.60)
	kit_front(Vector2(-1100.2, 1631.7), Vector2(-1049.4, 1604.1))
	for u: float in [4.0, 10.8, 16.2, 21.1, 27.4, 33.1, 38.4, 45.0, 55.3]:
		kit_chimney(u, -7.45, _g + 20.55, 1.65, accent.darkened(0.15), 0.60)
