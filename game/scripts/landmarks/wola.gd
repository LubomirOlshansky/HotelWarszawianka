extends "res://scripts/landmarks/shared.gd"
## TD-10, the landmarks split (2026-11-15): one part of landmarks.gd, Wola: 19. Dzielnica, Asbud's
## towers, Stacja Muzeum and Nocny Targ, Kolejowa, the Rising Museum, the market halls, Osiedle Za
## Żelazną Bramą. Moved as it was from the one big file. landmarks.gd is the class the game makes;
## every file of game/scripts/landmarks/ is one link of its base chain (facade_kit.gd, common.gd,
## then the areas in the order of landmarks.gd's `extends` chain), so code here may use this file,
## common.gd and the facade kit, never another area: a helper two areas need goes to common.gd.


# --- Grzybowska 24 and Bagno 2/6 --------------------------------------------------------------

const RADCOL_ORIGIN := Vector2(-1763.0, -256.7)
const RADCOL_AXIS := Vector2(0.862, -0.507)
const RADCOL_STONE := Color("#c6c8c3")
const RADCOL_ROOF := Color("#c4c7c6")
const RADCOL_MEMBRANE := Color("#555b60")
const RADCOL_DRUM := Color("#5d6266")
const RADCOL_GREEN := Color("#65a182")
const RADCOL_FRAME := Color("#69777b")
const RADCOL_COPPER := Color("#b18670")
const RADCOL_GLASS := Color("#82aba6")
const RADCOL_DECK := [[0.55, 0.16], [78.35, 0.16], [78.45, -13.0], [82.1, -13.2],
		[85.0, -24.3], [45.3, -35.9], [43.4, -35.3], [43.4, -37.4],
		[24.0, -37.2], [22.4, -34.5], [17.0, -17.2], [4.85, -16.7]]
const RADCOL_RANGE := [[9.6, 0.16], [78.2, 0.16], [78.25, -14.2], [61.5, -18.95],
		[46.2, -16.9], [17.2, -17.0], [9.6, -16.55]]
const RADCOL_CROSSWING := [[44.6, -15.8], [61.5, -17.9], [76.4, -13.95], [80.1, -13.65],
		[82.9, -24.9], [46.0, -35.46], [44.55, -34.8]]
const RADCOL_WEST := [[0.75, 0.11], [9.6, 0.11], [9.6, -16.55], [4.98, -16.55]]
const RADCOL_BOW := [[54.1, -28.8], [61.2, -29.1], [68.2, -27.9], [73.5, -25.3],
		[77.15, -21.3], [78.7, -16.35], [77.95, -11.1], [75.0, -7.0],
		[70.3, -3.9], [62.0, -2.8], [54.1, -2.7]]


## The hotel has a low service deck behind its street range. Its link ends at the PZU plot.
func _build_radisson_coll(_site: Dictionary) -> void:
	_o = RADCOL_ORIGIN
	_a = RADCOL_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	_mode = M_STONE
	var base := _lpoly(RADCOL_DECK)
	var street := _lpoly(RADCOL_RANGE)
	var rear := _lpoly(RADCOL_CROSSWING)
	_g = _ground_under(base)
	_prism(base, _g - 0.65, _g + 5.25, Color("#383c40"), Color.TRANSPARENT)
	_prism(base, _g + 5.25, _g + 11.8, Color("#a0a8a5"), RADCOL_MEMBRANE)
	for i in street.size():
		var a := street[i]
		var b := street[(i + 1) % street.size()]
		var wall := Color("#819c98") if i == 0 else RADCOL_STONE
		_wall(a, b, _g + 11.8, _g + 35.8, _out(street, a, b), wall)
	for membrane in Geometry2D.intersect_polygons(street, _urect(8.5, 54.2, -20.0, -8.35)):
		_cap(membrane, _g + 35.8, RADCOL_MEMBRANE)
	_cap(street, _g + 35.8, RADCOL_ROOF)
	_prism(_lpoly(RADCOL_WEST), _g + 11.8, _g + 32.0, RADCOL_STONE.darkened(0.11), RADCOL_ROOF)
	_prism(rear, _g + 11.8, _g + 33.0, RADCOL_STONE, RADCOL_ROOF)
	var west_stair := _lpoly([[39.7, -25.9], [45.4, -25.4], [45.5, -34.9], [41.6, -35.9]])
	var east_stair := _lpoly([[79.4, -13.8], [81.6, -13.7], [84.6, -24.3], [81.9, -25.0]])
	_prism(west_stair, _g + 11.8, _g + 25.8, RADCOL_STONE, RADCOL_ROOF)
	_prism(east_stair, _g + 11.8, _g + 26.4, RADCOL_STONE, RADCOL_ROOF)
	_radisson_coll_roofs()
	_collide(base)
	_radisson_coll_street(street, base, _lpoly(RADCOL_WEST))
	_radisson_coll_returns(street, rear, base)


## The low green gable ends at the flat, round-ended plant drum.
func _radisson_coll_roofs() -> void:
	var bow := _lpoly(RADCOL_BOW)
	_prism(bow, _g + 32.9, _g + 40.02, RADCOL_DRUM, RADCOL_MEMBRANE)
	_prism(bow, _g + 40.02, _g + 40.2, RADCOL_ROOF, Color("#999d98"))
	_frustum(_urect(10.2, 54.2, -12.5, -3.8), _g + 35.8,
			_urect(10.2, 54.2, -8.3, -8.0), _g + 37.4, RADCOL_GREEN, RADCOL_GREEN)
	_lbox(65.5, -16.25, 4.0, 6.0, _g + 40.2, _g + 40.65, RADCOL_GREEN, M_STONE, RADCOL_GREEN)
	for item: Vector4 in [Vector4(64.8, -23.5, 3.4, 0.95), Vector4(71.8, -17.0, 0.95, 3.5),
			Vector4(59.9, -17.0, 0.95, 2.6), Vector4(60.8, -9.3, 0.95, 2.7)]:
		_lbox(item.x, item.y, item.z, item.w, _g + 40.2, _g + 41.05, RADCOL_DRUM, M_STONE, RADCOL_ROOF)


## Seven guest-room bands, divided into the three runs on Grzybowska.
func _radisson_coll_street(street: PackedVector2Array, base: PackedVector2Array, link: PackedVector2Array) -> void:
	var width := kit_front_out(street[0], street[1], _out(street, street[0], street[1]))
	kit_night("hotel_grid", 35.8)
	var start := 0.3
	for group: Vector2 in [Vector2(12.25, 4), Vector2(55.6, 14), Vector2(width - 0.35, 4)]:
		var rhythm: Array = []
		rhythm.resize(int(group.y))
		rhythm.fill(1)
		var bay := (group.x - start) / group.y
		kit_curtain(start, group.x, _g + 11.85, _g + 33.13, bay, 3.04,
				RADCOL_GLASS, RADCOL_FRAME, RADCOL_FRAME.lightened(0.27))
		for y in 7:
			var sill := _g + 11.85 + 3.04 * y
			for u in kit_rhythm(start, group.x, rhythm):
				_kquad(u + bay * 0.15, u + bay * 0.44, sill + 0.29, sill + 2.91, 0.085, RADCOL_COPPER)
				var mullion := u - bay * 0.16
				_kquad(mullion - 0.038, mullion + 0.038, sill + 0.91, sill + 2.93,
						0.115, RADCOL_FRAME.lightened(0.20))
			_kquad(start, group.x, sill + 2.93, sill + 3.07, 0.115, RADCOL_FRAME.lightened(0.24))
		start = group.x + 0.10
	kit_ribbon(0.35, width - 0.35, _g + 33.38, 1.95, 3.18, RADCOL_FRAME, RADCOL_GLASS.lightened(0.12))
	kit_shade(0.35, width - 0.35, _g + 35.76, 0.27, RADCOL_STONE)

	width = kit_front_out(link[0], link[1], _out(link, link[0], link[1]))
	kit_night("hotel_grid", 32.0)
	var u: float = kit_rhythm(0.1, width - 0.1, [-0.4, 2, -0.4])[0]
	for row in 8:
		kit_face(0.10 if row < 2 else 0.0)
		kit_ribbon(u - width * 0.35, u + width * 0.35, _g + 5.8 + 3.12 * row, 1.83,
				width, RADCOL_FRAME.lightened(0.25), RADCOL_GLASS.darkened(0.15))

	width = kit_front_out(base[0], base[1], _out(base, base[0], base[1]))
	kit_night("hotel_grid", 11.8)
	kit_curtain(9.4, width - 1.0, _g + 5.38, _g + 11.62, 3.4, 3.12,
			RADCOL_GLASS.darkened(0.22), RADCOL_FRAME, RADCOL_FRAME.lightened(0.22))
	kit_ledge(12.2, 38.1, _g + 5.05, 2.20, RADCOL_STONE, 0.38)
	for shop in kit_rhythm(2.0, 31.8, [1, 1, 1, 1, -0.25, 1, 1]):
		kit_shopfront(shop, _g + 0.14, _g + 3.75, 1.88, RADCOL_FRAME,
				RADCOL_GLASS.darkened(0.28), RADCOL_FRAME.darkened(0.25))
	kit_lobby(46.4, 60.4, 4.3, Color("#9b8267"))
	kit_lobby(62.4, width - 0.8, 4.25, Color("#90795e"))
	kit_face(0.15)
	kit_lesenes(47.1, 59.7, _g + 0.15, _g + 4.3, 7, RADCOL_FRAME, 0.11)
	kit_lesenes(62.9, width - 1.2, _g + 0.15, _g + 4.25, 7, RADCOL_FRAME, 0.11)
	kit_face(0.0)
	kit_canopy(53.4, _g + 4.45, 7.2, 2.65, RADCOL_FRAME, RADCOL_FRAME)
	kit_face(2.57)  # edge strip just outside the canopy fascia
	kit_edge_line(Vector2(46.4, _g + 4.54), Vector2(60.4, _g + 4.54), Color("#fff0d7"), 0.085)
	kit_face(0.0)
	_radisson_coll_letters("RADYSŁAW", 39.5, _g + 2.65, 0.16)
	_radisson_coll_letters("COLLECTION", 39.5, _g + 1.65, 0.12)


## Shared glyphs, merged by horizontal stroke on the charcoal panel.
func _radisson_coll_letters(word: String, centre: float, y: float, pixel_size: float) -> void:
	var count := -1
	for letter in word:
		count += _pow_glyph_w(letter) + 1
	var left := centre - count * pixel_size * 0.5
	for letter in word:
		var lit := {}
		for pixel: Vector2i in _pow_glyph(letter):
			lit[pixel] = true
		for pixel: Vector2i in lit:
			if lit.has(pixel - Vector2i(1, 0)):
				continue
			var end := pixel.x + 1
			while lit.has(Vector2i(end, pixel.y)):
				end += 1
			var bottom := y + (PixelFont.BODY + 6 - pixel.y) * pixel_size
			_kquad(left + pixel.x * pixel_size, left + end * pixel_size, bottom,
					bottom + pixel_size, 0.16, Color("#fff1df"), M_LAMP)
		left += (_pow_glyph_w(letter) + 1) * pixel_size


## Punched casements on the street return and shallow panes on the service elevations.
func _radisson_coll_returns(street: PackedVector2Array, rear: PackedVector2Array, base: PackedVector2Array) -> void:
	var width := kit_front_out(street[1], street[2], _out(street, street[1], street[2]))
	kit_night("hotel_grid", 35.8)
	var rows: Array[float] = []
	for row in 7:
		rows.append(_g + 12.6 + row * 3.05)
	var ends := kit_rhythm(0.7, width - 0.65, [-0.5, 1, 1, 1, -0.5])
	kit_casements(ends, rows, 1.42, 0.90, RADCOL_FRAME,
			RADCOL_GLASS.darkened(0.28), Bars.MULLION, false)
	kit_shade(0.35, width - 0.35, _g + 35.65, 0.29, RADCOL_STONE)

	for face in [[street, 4, 8], [rear, 4, 11], [rear, 3, 3], [base, 4, 11], [base, 8, 4]]:
		var ring: PackedVector2Array = face[0]
		var i: int = face[1]
		var a := ring[i]
		var b := ring[i + 1]
		width = kit_front_out(a, b, _out(ring, a, b))
		kit_night("hotel_grid")
		var back_rows: Array = rows if ring != base else [_g + 6.4, _g + 9.5]
		kit_panes(_spread(0.55, width - 0.55, face[2]), back_rows, 1.9, 1.32, RADCOL_GLASS.darkened(0.34))


const ATELIER_ORIGIN := Vector2(-1319.4, -222.5)
const ATELIER_AXIS := Vector2(0.929, -0.3715)
const ATELIER_WHITE := Color("#e4e4df")
const ATELIER_ROOF := Color("#cbcdca")
const ATELIER_TERRACE := Color("#737772")
const ATELIER_PAVING := Color("#8c7d73")
const ATELIER_PLINTH := Color("#9b9b93")
const ATELIER_FRAME := Color("#535c60")
const ATELIER_ACCENT := Color("#b56554")
const ATELIER_GLASS := Color("#4d697b")
const ATELIER_NORTH_BAYS := [1, 1, 1, 1, 1, -0.35, 1, 1, 1, 1, 1, 1, 1]
const ATELIER_BASE := [[0.15, 0.18], [88.6, 0.18], [88.6, 7.8], [84.5, 7.8],
		[84.55, 21.9], [100.6, 21.9], [100.6, 28.8], [105.7, 28.9],
		[105.7, 35.7], [100.7, 35.9], [100.9, 45.9], [83.0, 45.6],
		[66.0, 43.7], [43.6, 41.5], [25.0, 40.4], [0.45, 38.0]]
const ATELIER_RANGE := [[0.45, 22.5], [89.0, 22.5], [88.8, 43.45], [82.5, 43.4],
		[82.5, 45.45], [45.0, 41.4], [44.8, 42.35], [0.45, 38.0]]
const ATELIER_CORE := [[88.4, 22.5], [100.3, 22.5], [100.3, 29.15], [105.35, 29.25],
		[105.35, 35.45], [100.45, 35.6], [100.65, 45.4], [88.4, 44.95]]


## The tall Bagno range backs three projections, with open recesses above their shared podium.
func _build_atelier(_site: Dictionary) -> void:
	_o = ATELIER_ORIGIN
	_a = ATELIER_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	_mode = M_STONE
	var base := _lpoly(ATELIER_BASE)
	_g = _ground_under(base)
	var foot: Array = ATELIER_BASE.duplicate()
	foot[11] = [83.0, 43.2]
	foot[12] = [66.0, 41.3]
	foot[13] = [43.6, 39.1]
	foot[14] = [25.0, 38.0]
	foot[15] = [0.45, 35.6]
	var ground_ring := _lpoly(foot)
	_prism(ground_ring, _g - 0.65, _g + 5.3, ATELIER_PLINTH, Color.TRANSPARENT)
	var soffit := _g + 5.3
	var untextured := Vector2(-1.0, -1.0)
	_tri(Vector3(base[10].x, soffit, base[10].y), Vector3(base[11].x, soffit, base[11].y),
			Vector3(ground_ring[11].x, soffit, ground_ring[11].y), Vector3.DOWN, ATELIER_PLINTH,
			untextured, untextured, untextured, -1.0)
	for i in range(11, base.size() - 1):
		var j := i + 1
		_quad(Vector3(base[i].x, soffit, base[i].y), Vector3(base[j].x, soffit, base[j].y),
				Vector3(ground_ring[j].x, soffit, ground_ring[j].y),
				Vector3(ground_ring[i].x, soffit, ground_ring[i].y), Vector3.DOWN, ATELIER_PLINTH)
	_prism(base, _g + 5.3, _g + 12.9, ATELIER_WHITE, Color("#494e52"))
	var north := _urect(1.2, 84.0, 0.42, 8.6)
	var range_ring := _lpoly(ATELIER_RANGE)
	_prism(north, _g + 12.9, _g + 19.1, ATELIER_WHITE, Color("#626766"))
	_prism(range_ring, _g + 12.9, _g + 50.0, ATELIER_WHITE, ATELIER_PAVING)
	var core := _lpoly(ATELIER_CORE)
	for i in core.size():
		var a := core[i]
		var b := core[(i + 1) % core.size()]
		var wall := Color("#697378") if i in [5, 6] else Color("#c7c9c7")
		_wall(a, b, _g + 12.9, _g + 55.0, _out(core, a, b), wall)
	_cap(core, _g + 55.0, ATELIER_TERRACE)
	var tiers: Array[PackedVector2Array] = []
	for step: Vector2 in [Vector2(3.2, 21.5), Vector2(36.2, 54.8), Vector2(66.9, 84.7)]:
		var tier := _urect(step.x, step.y, 8.45, 23.1)
		_prism(tier, _g + 12.9, _g + 30.8, ATELIER_WHITE, ATELIER_TERRACE)
		tiers.append(tier)
	for step: Vector2 in [Vector2(35.6, 55.1), Vector2(67.5, 85.4)]:
		var tier := _urect(step.x, step.y, 15.4, 23.1)
		_prism(tier, _g + 30.8, _g + 36.9, ATELIER_WHITE, ATELIER_TERRACE)
		tiers.append(tier)
	_atelier_crown()
	_collide(ground_ring)
	var crown := _urect(7.3, 84.1, 24.3, 37.25)
	var bagno_beacon := _w(54.7, 27.9)
	var core_beacon := _w(96.0, 34.0)
	var beacons := PackedVector3Array([Vector3(bagno_beacon.x, _g + 55.77, bagno_beacon.y),
			Vector3(core_beacon.x, _g + 56.97, core_beacon.y)])
	kit_aviation(Array(beacons), 0.34)
	_atelier_podium(base, ground_ring, north)
	_atelier_range_fronts(range_ring, tiers)
	_atelier_terrace_fronts(tiers)
	_atelier_high_fronts(core, crown)


## Pale service level, a central vent bank and a separate compact screen over the east core.
func _atelier_crown() -> void:
	var plant := Color("#9c9d97")
	_prism(_urect(7.3, 84.1, 24.3, 37.25), _g + 50.0, _g + 54.1, plant, ATELIER_ROOF)
	_lbox(50.1, 27.9, 8.5, 2.1, _g + 54.1, _g + 55.6, plant, M_STONE, Color("#858987"))
	_lbox(96.0, 34.0, 2.75, 5.0, _g + 55.0, _g + 56.8, plant, M_STONE, ATELIER_ROOF)
	for item: Vector4 in [Vector4(16, 28.1, 3.8, 1.65), Vector4(31, 30.2, 3, 2.1),
			Vector4(73.8, 28.4, 4.1, 1.7), Vector4(96, 26.1, 2.3, 1.7)]:
		var y := 55.0 if item.x > 90.0 else 54.1
		_lbox(item.x, item.y, item.z, item.w, _g + y, _g + y + 0.75, plant, M_STONE, ATELIER_ROOF)


## The deep shop line under Bagno's pale overhang.
func _atelier_podium(base: PackedVector2Array, ground: PackedVector2Array, north: PackedVector2Array) -> void:
	for i in range(11, 15):
		var width := kit_front_out(ground[i], ground[i + 1], _out(ground, ground[i], ground[i + 1]))
		var rhythm := [1, 1, 1] if i != 13 else [1, -0.65, 1.4, 1]
		var shops := kit_rhythm(0.55, width - 0.55, rhythm)
		for bay in shops.size():
			var u: float = shops[bay]
			if i == 13 and bay == 1:
				kit_lobby(u - 1.65, u + 1.65, 3.95, Color("#99836a"))
				kit_canopy(u, _g + 4.43, 2.35, 3.0, ATELIER_FRAME.lightened(0.21), ATELIER_PLINTH)
				for side in [-2.13, 2.13]:
					kit_column(u + side, 2.0, _g - 0.18, _g + 4.45, ATELIER_FRAME.lightened(0.34), 0.12)
			else:
				var half := (width - 1.1) / 7.0
				kit_lobby(u - half, u + half, 3.86, ATELIER_GLASS, true)
				kit_face(0.14)
				kit_lesenes(u - half, u + half, _g + 0.1, _g + 3.86, 3,
						ATELIER_FRAME.lightened(0.12), 0.11)
				kit_face(0.0)
				kit_shade(u - half, u + half, _g + 4.26, 0.4, ATELIER_PLINTH)

	for i in [0, 10, 11, 12, 13, 14, 15]:
		var a := base[i]
		var b := base[(i + 1) % base.size()]
		var width := kit_front_out(a, b, _out(base, a, b))
		var rhythm: Array = ATELIER_NORTH_BAYS
		match i:
			10: rhythm = [1, 1, -0.35]
			15: rhythm = [1, 1, 1, 1, 1]
			11, 12, 13, 14: rhythm = [1, 1, 1]
		kit_night("flats_warm", 12.9)
		kit_flat(6.0)
		var bays := kit_rhythm(0.7, width - 0.7, rhythm)
		var rows := [_g + 6.52, _g + 9.57]
		var pane_width := (width - 1.4) / (bays.size() * 1.5)
		if i == 0:
			kit_panes(bays, rows, pane_width, 1.72, ATELIER_GLASS)
		else:
			kit_casements(bays, rows, 1.72, pane_width * 0.5,
					ATELIER_FRAME, ATELIER_GLASS, Bars.MULLION, false)
		kit_shade(0.24, width - 0.24, _g + 12.72, 0.26, ATELIER_WHITE)

	var width := kit_front_out(north[0], north[1], _out(north, north[0], north[1]))
	kit_night("flats_warm", 19.1)
	kit_panes(kit_rhythm(0.6, width - 0.6, ATELIER_NORTH_BAYS),
			[_g + 13.65, _g + 16.57], 4.12, 1.84, ATELIER_GLASS)


## Pale piers and deep two-storey window frames wrap the residential slab.
func _atelier_range_fronts(range_ring: PackedVector2Array, tiers: Array[PackedVector2Array]) -> void:
	for i in [0, 2, 4, 6, 7]:
		var a := range_ring[i]
		var b := range_ring[(i + 1) % range_ring.size()]
		var width := kit_front_out(a, b, _out(range_ring, a, b))
		kit_night("flats_warm", 50.0)
		kit_flat(6.0)
		var rhythm: Array = ATELIER_NORTH_BAYS
		match i:
			2: rhythm = [1]
			4: rhythm = [1, 1, 1, -0.35, 1, 1]
			6: rhythm = [1, 1, 1, 1, 1, 1]
			7: rhythm = [1, 1]
		var bays := kit_rhythm(0.55, width - 0.55, rhythm)
		var hw := minf((width - 1.1) / (bays.size() * 2.43), 3.0)
		var covered: Array[Vector3] = []
		if i == 0:
			for tier in tiers.size():
				var lo := _local(tiers[tier][0]).x
				var hi := _local(tiers[tier][1]).x
				covered.append(Vector3(minf(lo, hi), maxf(lo, hi), 30.8 if tier < 3 else 36.9))
		for pair in 6:
			var y := _g + 13.2 + 6.08 * pair
			for u in bays:
				if covered.any(func(span: Vector3) -> bool:
						return u > span.x and u < span.y and y + 5.42 < _g + span.z):
					continue
				kit_shade(u - hw, u + hw, y + 5.42, 5.42, ATELIER_FRAME)
				kit_panes([u - hw * 0.15], [y + 0.20, y + 2.88], hw * 1.48, 2.26, ATELIER_GLASS, 0.06)
				kit_face(0.06)
				kit_lesenes(u + hw * 0.61, u + hw * 0.84, y + 0.18, y + 5.26,
						1, ATELIER_ACCENT, minf(hw * 0.28, 0.7))
				kit_face(0.0)
			if i in [4, 6] and pair in [1, 3, 5]:
				kit_balcony_run(0.41, width - 0.41, y + 2.77, Rail.GLASS, ATELIER_GLASS,
						ATELIER_WHITE, 0.68)


## Three projecting stacks repeat their three front bays and shorter return loggias.
func _atelier_terrace_fronts(tiers: Array[PackedVector2Array]) -> void:
	for tier in tiers.size():
		var ring := tiers[tier]
		var first := 19.7 if tier < 3 else 31.35
		var rows := [_g + first, _g + first + 3.0]
		if tier < 3:
			rows.append(_g + 26.1)
		var width := kit_front_out(ring[0], ring[1], _out(ring, ring[0], ring[1]))
		kit_night("flats_warm")
		kit_flat(6.0)
		for u in kit_rhythm(0.5, width - 0.5, [1, 1, 1]):
			for y: float in rows:
				kit_loggia(u, y, 2.37, 1.86, Rail.GLASS, ATELIER_GLASS, ATELIER_FRAME, ATELIER_GLASS)
				kit_face(0.13)
				kit_lesenes(u + 1.0, u + 1.25, y + 1.03, y + 2.31, 1, ATELIER_ACCENT, 0.46)
				kit_face(0.0)
		for edge in [1, 3]:
			var a := ring[edge]
			var b := ring[(edge + 1) % ring.size()]
			width = kit_front_out(a, b, _out(ring, a, b))
			kit_night("flats_warm")
			kit_flat(6.0)
			var bays := kit_rhythm(0.3, width - 0.3, [1, 1] if tier < 3 else [1])
			kit_panes(bays, rows, 2.1, 1.94, ATELIER_GLASS)


## Banded east core, lit stair at its junction and the single pale service band.
func _atelier_high_fronts(core: PackedVector2Array, crown: PackedVector2Array) -> void:
	for i in [5, 6]:
		var a := core[i]
		var b := core[i + 1]
		var width := kit_front_out(a, b, _out(core, a, b))
		kit_night("flats_warm", 55.0)
		var ribbon: float = kit_rhythm(0.03, width - 0.03, [-0.35, 2, -0.55])[0]
		for row in 13:
			var y := _g + 13.25 + row * 3.14
			kit_ribbon(ribbon - width * 0.345, ribbon + width * 0.345, y, 2.55,
					3.5, ATELIER_FRAME.lightened(0.26), ATELIER_GLASS.darkened(0.19))
			if i == 6:
				kit_crown_band(y + 0.42, y + 1.76, Color("#a99170"), 0.32, 1.23)
	var width := kit_front_out(crown[2], crown[3], _out(crown, crown[2], crown[3]))
	kit_night("flats_warm", 54.1)
	kit_flat(6.0)
	kit_ribbon(1.25, width - 1.25, _g + 51.13, 1.77, 6.0, ATELIER_FRAME, ATELIER_GLASS)


# --- Unique Tower, Grzybowska 51 --------------------------------------------------------------

## Two unnamed footprints share a podium. The north outline also contains the main tower's shoulder.
const UNIQUE_NORTH_AT := Vector2(-2337.0, 25.0)
const UNIQUE_SOUTH_AT := Vector2(-2322.0, 76.0)
const UNIQUE_ORIGIN := Vector2(-2358.5, 5.3)
const UNIQUE_AXIS := Vector2(0.96, -0.28)
const UNIQUE_PODIUM_TOP := 17.2
const UNIQUE_SHOULDER_TOP := 55.6
const UNIQUE_SOUTH_TOP := 57.4
const UNIQUE_TOWER_TOP := 91.3
## Daylight photos show off-white slab edges, blue glass and champagne metal against charcoal.
const UNIQUE_WHITE := Color("#f2f2ed")
const UNIQUE_BODY := Color("#393e45")
const UNIQUE_BRONZE := Color("#b7a080")
const UNIQUE_GLASS := Color("#62798b")
const UNIQUE_FRAME := Color("#acaeac")
const UNIQUE_PLINTH := Color("#554d48")
const UNIQUE_PODIUM_BAYS := [[], [], [], [], [], [1.2, 1, 1, 1.5, 1, 1.2],
		[1, 1, 1, 1, 1, 1, 1, -0.7, 1, 1, 1, 1, 1, 1], [1],
		[1, 1, 1, 1, 1, 1, 1], [1, 1], [], [1, -1, 1], [], [1],
		[1, 1, 1, 1.45, 1, 1], [1, 1, -0.7, 1], [1, 1, -1, 1, 1],
		[1, 1, 1, 1], [1, 1, 1, 1, 1.45, 1, 1, 1, 1]]
const UNIQUE_NORTH_BAYS := [[1], [1], [1], [1], [1], [1], [], [1], [],
		[1, 1, 1.2, 1], [1, 1, 1, 1, 1, 1, -0.65, 1, 1, 1, 1, 1, 1],
		[1, 1, 1, -0.65, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1]]
const UNIQUE_TOWER_BAYS := [[1], [1], [1], [1], [1], [1], [], [1], [],
		[1, 1, 1.2, 1], [1, 1, 1, -0.65, 1, 1, 1],
		[1, 1, 1, -0.65, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1]]
const UNIQUE_SOUTH_BAYS := [[1], [1, 1, 1, -0.65, 1, 1, 1, 1], [1], [1, 1, 1, 1, 1, 1],
		[1], [1, 1, 1, 1, 1, 1, 1], [1], [1, 1, 1, 1, 1, 1]]
const UNIQUE_GUARD := Color("#536979")
const UNIQUE_ROOF := Color("#92948f")
const UNIQUE_SCREEN := Color("#41464d")
const UNIQUE_GREEN := Color("#69704c")
const UNIQUE_BAND := 0.64
const UNIQUE_BEND_EDGES := 5

## Local plans, u east along the frontage and v south. The first five edges turn the northwest
## corner. Keep the same profile up the tower so its bands line up above the shoulder.
const UNIQUE_PODIUM := [[0.0, 3.5], [0.35, 1.25], [1.25, -0.65], [2.8, -2.1], [4.5, -2.8],
		[6.5, -3.0], [30.9, -3.0], [30.9, 57.4], [27.2, 57.4], [27.2, 87.1],
		[18.8, 87.1], [18.5, 83.0], [6.5, 83.0], [6.4, 87.1], [0.0, 87.1],
		[0.0, 63.3], [16.7, 63.3], [16.7, 40.3], [0.0, 40.3]]
const UNIQUE_NORTH_FRONT := [[0.7, 3.8], [1.0, 1.75], [1.8, 0.0], [3.1, -1.35], [4.8, -2.1],
		[6.7, -2.3], [11.2, -2.3], [12.2, -1.0], [15.4, -1.0], [16.4, -2.3], [30.2, -2.3]]
const UNIQUE_SOUTH := [[0.8, 65.05], [1.75, 64.1], [25.5, 64.1], [26.4, 65.0], [26.4, 85.2],
		[25.5, 86.1], [1.7, 86.1], [0.8, 85.2]]


## Replace the OSM fallback buildings and any LoD2 runs centred in their two plots.
func _find_unique() -> void:
	var north := _outline_at(UNIQUE_NORTH_AT)
	var south := _outline_at(UNIQUE_SOUTH_AT)
	if north.size() >= 3 and south.size() >= 3:
		_add_site("unique", [_grown(north, 3.0), _grown(south, 3.0)])
	else:
		# Older streamed indexes omit both unnamed outlines. The podium follows their union.
		_o = UNIQUE_ORIGIN
		_a = UNIQUE_AXIS.normalized()
		_b = Vector2(-_a.y, _a.x)
		_add_site("unique", [_grown(_lpoly(UNIQUE_PODIUM), 3.0)])


## Use one ground datum and draw the connected base, terraced shoulder and two skyline roofs.
func _build_unique(_site: Dictionary) -> void:
	_o = UNIQUE_ORIGIN
	_a = UNIQUE_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	var podium := _lpoly(UNIQUE_PODIUM)
	var shoulder := _lpoly(UNIQUE_NORTH_FRONT + [[30.2, 39.5], [0.7, 39.5]])
	var tower := _lpoly(UNIQUE_NORTH_FRONT + [[30.2, 22.2], [0.7, 22.2]])
	var south := _lpoly(UNIQUE_SOUTH)
	_g = _ground_under(podium)
	_mode = M_STONE
	_unique_terraces()
	_unique_plant()
	_unique_crown(tower)
	_unique_podium(podium)
	# Royal Tulip operates the lower floors of the main tower through level 16.
	_unique_blocks(shoulder, UNIQUE_PODIUM_TOP, UNIQUE_SHOULDER_TOP, 12, UNIQUE_NORTH_BAYS, true, Use.HOTEL)
	_unique_blocks(tower, UNIQUE_SHOULDER_TOP, UNIQUE_TOWER_TOP, 11, UNIQUE_TOWER_BAYS, true)
	_unique_blocks(south, UNIQUE_PODIUM_TOP, UNIQUE_SOUTH_TOP, 12, UNIQUE_SOUTH_BAYS, false)
	_collide(podium)


## Set tall lobby glazing between stone piers, under the four levels tying the blocks together.
func _unique_podium(ring: PackedVector2Array) -> void:
	kit_use(Use.RETAIL)
	var lobby_top := _g + 5.0
	_prism(ring, _g - 0.65, lobby_top, PAL_WARM_GRANITE, Color.TRANSPARENT, M_STONE)
	_prism(ring, lobby_top, _g + UNIQUE_PODIUM_TOP, UNIQUE_BODY, UNIQUE_ROOF, M_STONE, M_STONE)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		var rhythm: Array = UNIQUE_PODIUM_BAYS[i]
		if rhythm.is_empty():
			continue
		var places := kit_rhythm(0.0, width, rhythm)
		var door := places.size() / 2 if i in [5, 14, 18] else -1
		var half := minf(1.2, width / rhythm.size() * 0.32)
		var skip: Array[Vector2i] = []
		if door >= 0:
			skip.append(Vector2i(door, 0))
			var u := places[door]
			kit_door(u, _g - 0.05, 3.4, minf(1.05, half), UNIQUE_BRONZE, UNIQUE_BODY)
			_kquad(u - 0.68, u + 0.68, _g + 0.34, _g + 3.05, 0.10, UNIQUE_GLASS, pack_pane(PANE_LOBBY, 0.25, 0.75))
		if i in [5, 8, 14, 18]:
			kit_casements(places, [_g + 0.53], 3.75, half, UNIQUE_FRAME, UNIQUE_GLASS, Bars.MULLION,
					false, Color.TRANSPARENT, skip)
			kit_ledge(0.03, width - 0.03, _g - 0.06, 0.35, UNIQUE_PLINTH, 0.13)
			kit_shade(0.03, width - 0.03, lobby_top - 0.035, 0.32, PAL_WARM_GRANITE)
		else:
			kit_panes(places, [_g + 0.51], 2.0 * half, 3.75, UNIQUE_GLASS)
	_unique_bands(ring, 5.0, 3.05, 4, false)
	_unique_glazing(ring, 5.0, 3.05, 4, UNIQUE_PODIUM_BAYS)


## Layer a glazed residential block over the roof supporting it.
func _unique_blocks(ring: PackedVector2Array, bottom: float, top: float, floors: int, rhythms: Array, rounded: bool, use := Use.FLAT) -> void:
	_prism(ring, _g + bottom, _g + top, UNIQUE_BODY, UNIQUE_ROOF, M_STONE, M_STONE)
	var step := (top - bottom) / floors
	_unique_bands(ring, bottom, step, floors, rounded)
	kit_use(use)
	_unique_glazing(ring, bottom, step, floors, rhythms)


## Wrap slab edges and soffits around the plan. Sit the glass guards just inboard of the edge
## and pick out the north bend with the champagne trim visible in the street photos.
func _unique_bands(ring: PackedVector2Array, bottom: float, step: float, floors: int, rounded: bool) -> void:
	var residential := bottom >= UNIQUE_PODIUM_TOP
	var depth := 0.78 if residential else 0.40
	var edge := _ring_out(ring, depth)
	var guard := _ring_out(ring, depth - 0.13)
	var trim := _ring_out(ring, depth + 0.045)
	for floor_index in floors:
		var y := _g + bottom + floor_index * step
		if residential or floor_index == floors - 1:
			kit_ledge_ring(ring, y, UNIQUE_BAND, UNIQUE_WHITE, depth)
		if residential and floor_index == 0:
			_soffit(edge, y, UNIQUE_WHITE.darkened(0.23))
		for i in ring.size():
			var j := (i + 1) % ring.size()
			var out := _out(ring, ring[i], ring[j])
			if not residential and floor_index != floors - 1:
				var width := kit_front_out(ring[i], ring[j], out)
				_kquad(0.0, width, y + 0.025, y + UNIQUE_BAND, 0.055, UNIQUE_WHITE)
			if residential and out.dot(UNIQUE_AXIS) < 0.48:
				var width := kit_front_out(guard[i], guard[j], out)
				_kquad(0.0, width, y + UNIQUE_BAND, y + UNIQUE_BAND + 0.83, 0.0, UNIQUE_GUARD, M_PAVILION + 0.96875)
			if rounded and i < UNIQUE_BEND_EDGES and floor_index % 2 == 0:
				var width := kit_front_out(trim[i], trim[j], out)
				_kquad(0.0, width, y + 0.13, y + 0.50, 0.0, UNIQUE_BRONZE)
	_mode = M_STONE


## Dress the street base and leave flat, apartment-lit ribbon bands in the shafts.
func _unique_glazing(ring: PackedVector2Array, bottom: float, step: float, floors: int, rhythms: Array) -> void:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		var rhythm: Array = rhythms[i]
		if rhythm.is_empty():
			continue
		var places := kit_rhythm(0.0, width, rhythm)
		var half := minf(1.18, width / rhythm.size() * 0.30)
		var dressed := (bottom == 5.0 and i in [5, 8, 14, 18]) \
				or (bottom >= UNIQUE_SHOULDER_TOP and i in [5, 9, 12])
		for floor_index in floors:
			var y := _g + bottom + floor_index * step
			var sill := y + UNIQUE_BAND + 0.15
			if dressed and (floor_index < 3 if bottom == 5.0 else floor_index == floors - 1):
				kit_casements(places, [sill], step - 1.05, half, UNIQUE_FRAME, UNIQUE_GLASS, Bars.MULLION, false)
			else:
				kit_panes(places, [sill], half * 2.0, step - 1.05, UNIQUE_GLASS, 0.06)
			if i in [5, 9, 11, 12] and (bottom == 5.0 or floor_index % 2 == 0 or floor_index == floors - 1):
				kit_shade(0.02, width - 0.02, y + step - 0.10, 0.18, UNIQUE_BODY)


## Close the tall roof's parapet on both sides, with champagne only at the rounded street corner.
func _unique_crown(ring: PackedVector2Array) -> void:
	var y := _g + UNIQUE_TOWER_TOP
	var outer := _ring_out(ring, 0.14)
	var inner := _inset_ring(ring, 0.25)
	for i in ring.size():
		var j := (i + 1) % ring.size()
		var out := _out(ring, ring[i], ring[j])
		_wall(outer[i], outer[j], y - 0.24, y + 2.0, out, UNIQUE_BRONZE if i <= UNIQUE_BEND_EDGES else UNIQUE_SCREEN)
		_wall(inner[i], inner[j], y, y + 2.0, -out, UNIQUE_SCREEN)
	_strip(inner, outer, y + 2.0, UNIQUE_SCREEN.lightened(0.10))


## Low planting on the shoulder and the podium connector reads from the overhead game camera.
func _unique_terraces() -> void:
	var y := _g + UNIQUE_SHOULDER_TOP
	_lbox(8.0, 31.6, 5.2, 2.4, y, y + 0.37, PAL_GREY_GRANITE, M_STONE, UNIQUE_GREEN)
	_lbox(15.0, 37.3, 12.3, 0.75, y, y + 0.34, PAL_GREY_GRANITE, M_STONE, UNIQUE_GREEN)
	y = _g + UNIQUE_PODIUM_TOP
	_lbox(23.0, 50.0, 4.6, 6.1, y, y + 0.35, PAL_GREY_GRANITE, M_STONE, UNIQUE_GREEN)


## Set back the broad dark equipment screen on the tower and the two smaller roof houses.
func _unique_plant() -> void:
	var y := _g + UNIQUE_TOWER_TOP
	_lbox(18.4, 11.7, 8.8, 6.9, y, y + 5.0, UNIQUE_SCREEN)
	_lbox(8.05, 12.8, 1.1, 4.15, y, y + 1.9, UNIQUE_SCREEN.lightened(0.12))
	y = _g + UNIQUE_SHOULDER_TOP
	_lbox(23.0, 29.6, 5.1, 4.6, y, y + 3.4, UNIQUE_SCREEN)
	y = _g + UNIQUE_SOUTH_TOP
	_lbox(13.8, 74.4, 8.9, 5.7, y, y + 1.9, UNIQUE_SCREEN)


# --- Osiedle Za Żelazną Bramą: eleven large-panel blocks ---------------------------------------

## F's ask (2026-11-01): the estate between Żelazna and Aleja Jana Pawła II (Jerzy Skolimowski's,
## 1965-72) as a model, as the halls are. Eleven OpenStreetMap blocks, found by a point inside
## Osiedle Za Żelazną Bramą (Pańska / Prosta / Sienna / Śliska, 1965-72 + infill; spec zelazna.md):
## eleven residential blocks south of ul. Prosta between ul. Żelazna, Sienna, Twarda and Śliska:
## five 15-storey large-panel slabs (B00..B03 raw weathered concrete along Prosta, B04 renovated
## pale grey behind Feniks), the stepped white 60 m Sienna 72A tower with open rooftop pergola
## crown (B05), four 12-storey painted saw-toothed eastern slabs (B06 sage-green loggias, B07
## cream-taupe, B08 dusty rose, B09 warm ochre-apricot) and Sienna 65 (B10).
const ZELAZNA_AT := [Vector2(-2085.6, 304.2), Vector2(-2034.6, 287.2), Vector2(-1979.1, 270.5),
		Vector2(-1927.2, 255.2), Vector2(-2045.6, 348.6), Vector2(-1995.5, 322.2), Vector2(-1857.0, 316.4),
		Vector2(-1857.9, 260.4), Vector2(-1843.5, 217.7), Vector2(-1873.1, 382.1), Vector2(-1842.6, 377.0)]
## Colours measured from Street View and 3D Tiles (2026-12-14, spec zelazna.md section 5).
const ZELAZNA_PROSTA_LONG := ["#a69a7e", "#9e978a", "#9a9488", "#a0988a", "#d4d3cd"]
const ZELAZNA_PROSTA_SOUTH := ["#d2c6a8", "#cdbfa2", "#cbbba0", "#cbbda1", "#d8d7d1"]
const ZELAZNA_PROSTA_NORTH := ["#a59f93", "#a29c91", "#9f9a90", "#a39d92", "#d8d7d1"]
const ZELAZNA_PROSTA_RAIL := ["#dcd5c2", "#dad3c2", "#d8d1c0", "#ddd6c4", "#e3e2dc"]
const ZELAZNA_EAST_WALL := ["#d2d5d0", "#d3cbb9", "#c5b2ac", "#cfab76"]
const ZELAZNA_EAST_ACCENT := ["#93a588", "#a39282", "#dad2c8", "#bd8d59"]
const ZELAZNA_ROOF := Color("#525558")
const ZELAZNA_COPE := Color("#b8b6af")
const ZELAZNA_WHITE_FRAME := Color("#e5e5e1")
const ZELAZNA_DARK_FRAME := Color("#323539")
const ZELAZNA_GLASS := Color("#303942")
const ZELAZNA_PLINTH := Color("#63605a")
const ZELAZNA_CANOPY := Color("#9a9790")
const ZELAZNA_S72_WALL := Color("#e0e0dc")
const ZELAZNA_S72_GLASS_RAIL := Color("#9bb0aa")
const ZELAZNA_S72_BASE := Color("#757678")
const ZELAZNA_S65_WALL := Color("#dcd7cc")
const ZELAZNA_S65_BAND := Color("#54565a")
const ZELAZNA_S65_WOOD := Color("#9b5634")
const ZELAZNA_S65_PLINTH := Color("#c7b89c")


func _find_zelazna() -> void:
	var zones: Array[PackedVector2Array] = []
	var rings: Array[PackedVector2Array] = []
	var heights: Array[float] = []
	for at: Vector2 in ZELAZNA_AT:
		for bld in data["buildings"]:
			var q := _pts(bld["p"])
			if q.size() >= 3 and float(bld["mh"]) < 0.5 and _box_of([q]).has_point(at) and Geometry2D.is_point_in_polygon(at, q):
				zones.append(_largest(Geometry2D.offset_polygon(q, 3.0, Geometry2D.JOIN_MITER)))
				rings.append(q)
				heights.append(float(bld["h"]))
				break
	_add_site("zelazna", zones)
	if not sites.is_empty() and sites[-1]["key"] == "zelazna":
		sites[-1]["outlines"] = rings
		sites[-1]["heights"] = heights


func _build_zelazna(site: Dictionary) -> void:
	var outlines: Array = site["outlines"]
	var heights: Array = site["heights"]
	for k in outlines.size():
		var poly := kit_ccw(_simplify(outlines[k], 0.6))
		if poly.size() < 3:
			continue
		var height: float = float(heights[k])
		_g = _ground_under(poly)
		if k <= 4:
			_zelazna_prosta_slab(poly, height, k)
		elif k == 5:
			_zelazna_sienna72a(poly, height)
		elif k <= 9:
			_zelazna_east_slab(poly, height, k - 6)
		else:
			_zelazna_sienna65(poly, height)
		_collide(poly)
	_mode = M_STONE


## Dominant long-axis unit vector pointing south-southeast (+Z) for a zelazna slab outline.
func _zelazna_axis(poly: PackedVector2Array) -> Vector2:
	var axis := Vector2.ZERO
	for i in poly.size():
		var e := poly[(i + 1) % poly.size()] - poly[i]
		if e.length() > axis.length():
			axis = e
	axis = axis.normalized()
	if axis.y < 0.0:
		axis = -axis
	return axis


## Roof cap, pale parapet coping rim, lift/stair bulkheads and vent chimneys for one slab.
func _zelazna_roof_top(poly: PackedVector2Array, top: float, axis: Vector2, lift_col: Color,
		cope_col: Color, lift_offsets: Array, lift_w: float, lift_d: float, lift_h: float,
		vent_count: int) -> void:
	_mode = M_STONE
	_cap(poly, top, ZELAZNA_ROOF)
	kit_ledge_ring(poly, top - 0.32, 0.46, cope_col, 0.12)
	var across := Vector2(-axis.y, axis.x)
	var min_l := 1e9
	var max_l := -1e9
	var min_a := 1e9
	var max_a := -1e9
	for q in poly:
		var l := q.dot(axis)
		var a := q.dot(across)
		min_l = minf(min_l, l)
		max_l = maxf(max_l, l)
		min_a = minf(min_a, a)
		max_a = maxf(max_a, a)
	# across = (-axis.y, axis.x) points WSW, so max_a is the straight west edge and min_a is the
	# stepped east edge; bias slightly toward max_a on narrow slabs so lift houses sit inside the core.
	var core_a := lerpf(min_a, max_a, 0.58 if (max_a - min_a) < 14.0 else 0.50)
	var c0 := axis * ((min_l + max_l) * 0.5) + across * core_a
	var span := (max_l - min_l) * 0.5
	for f: float in lift_offsets:
		var p := c0 + axis * span * f
		if not Geometry2D.is_point_in_polygon(p, poly):
			p = c0
		var box := kit_ccw(PackedVector2Array([
			p - axis * (lift_d * 0.5) - across * (lift_w * 0.5),
			p + axis * (lift_d * 0.5) - across * (lift_w * 0.5),
			p + axis * (lift_d * 0.5) + across * (lift_w * 0.5),
			p - axis * (lift_d * 0.5) + across * (lift_w * 0.5),
		]))
		_prism(box, top, top + lift_h, lift_col, ZELAZNA_ROOF.lightened(0.05), M_STONE, M_STONE)
	for v in vent_count:
		var t := lerpf(-0.62, 0.10, float(v) / float(maxi(vent_count - 1, 1)))
		var vp := c0 + axis * span * t
		if not Geometry2D.is_point_in_polygon(vp, poly):
			continue
		var vbox := kit_ccw(PackedVector2Array([
			vp - axis * 0.45 - across * 0.55,
			vp + axis * 0.45 - across * 0.55,
			vp + axis * 0.45 + across * 0.55,
			vp - axis * 0.45 + across * 0.55,
		]))
		_prism(vbox, top, top + 0.95, cope_col.darkened(0.18), ZELAZNA_ROOF.darkened(0.12), M_STONE, M_STONE)


## B00..B04: 15-storey Prosta/Żelazna panel slabs with S_ESTATE long faces, real 3D south end
## balcony stacks, weathered north end stair strips, Żelazna ground arcade/mezzanine and hero
## 3D protruding portfenetr boxes.
func _zelazna_prosta_slab(poly: PackedVector2Array, height: float, idx: int) -> void:
	var g := _g
	var top := g + height
	var axis := _zelazna_axis(poly)
	var long_col := Color(ZELAZNA_PROSTA_LONG[idx])
	var south_col := Color(ZELAZNA_PROSTA_SOUTH[idx])
	var north_col := Color(ZELAZNA_PROSTA_NORTH[idx])
	var rail_col := Color(ZELAZNA_PROSTA_RAIL[idx])
	var pf := 2.85
	var bw := 3.2
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var o := _out(poly, a, b)
		var length := a.distance_to(b)
		var end_dot := o.dot(axis)
		var is_end := absf(end_dot) > 0.72
		if is_end:
			var is_south := end_dot > 0.0
			var wcol := south_col if is_south else north_col
			_mode = M_STONE
			_wall(a, b, g - 0.4, top, o, wcol, 0.0)
			if length < 10.0:
				continue
			var fw := kit_front_out(a, b, o)
			kit_night("panel_estate", height)
			kit_flat(6.0)
			var mid := fw * 0.5
			if is_south:
				# South end (C-8fVkc...h000.jpg): warm beige wall with central 7.2 m stack of 13
				# recessed/projecting balconies and a ground-floor shop band under a crisp fascia.
				var bhw := minf(3.6, fw * 0.24)
				if mid - bhw - 0.45 > 1.2:
					kit_joints(0.25, mid - bhw - 0.35, g + 3.6, top - 0.6, 3.6, pf * 2.0, wcol)
					kit_joints(mid + bhw + 0.35, fw - 0.25, g + 3.6, top - 0.6, 3.6, pf * 2.0, wcol)
				var fascia := Color("#e2e1dc") if idx == 3 else (wcol.lightened(0.08) if idx == 4 else ZELAZNA_CANOPY.lightened(0.08))
				kit_shop_band(0.6, fw - 0.6, g + 0.25, g + 3.2, 3.4, ZELAZNA_GLASS, 0.45 if idx == 3 else 0.25)
				kit_ledge(0.0, fw, g + 3.3, 0.62, fascia, 0.85 if idx == 3 else 0.42)
				# 1st-floor wide window directly above the shop fascia (C-8fVkc...h000.jpg).
				kit_ribbon(mid - bhw + 0.25, mid + bhw - 0.25, g + 4.35, 1.38, 2.3, ZELAZNA_WHITE_FRAME, ZELAZNA_GLASS)
				for fl in range(1, 14):
					var fy := g + 3.6 + float(fl) * pf
					if fy + 2.3 > top - 0.5:
						break
					# Ribbon glazing sits at fy + 0.65..fy + 1.98; upper balcony shade starts at
					# fy + pf - 0.63 = fy + 2.22, leaving a clean 24 cm gap (zero z-fight).
					kit_ribbon(mid - bhw + 0.15, mid + bhw - 0.15, fy + 0.65, 1.32, 3.3, ZELAZNA_WHITE_FRAME, ZELAZNA_GLASS)
					kit_balcony_run(mid - bhw, mid + bhw, fy, Rail.SOLID, rail_col, rail_col.darkened(0.1), 0.82, wcol)
			else:
				# North end (rlA_tj...h150/h210.jpg): raw concrete with flanking panel joints,
				# lighter central vertical band and 14-storey stair/corridor window strip.
				var shw := 0.64
				if mid - 1.3 > 1.2:
					kit_joints(0.25, mid - 1.25, g + 3.8, top - 0.6, 3.6, pf * 2.0, wcol)
					kit_joints(mid + 1.25, fw - 0.25, g + 3.8, top - 0.6, 3.6, pf * 2.0, wcol)
				var band_col := wcol.lightened(0.11)
				kit_lesenes(mid - 1.12, mid - shw - 0.10, g + 3.8, top - 0.5, 1, band_col, 0.36)
				kit_lesenes(mid + shw + 0.10, mid + 1.12, g + 3.8, top - 0.5, 1, band_col, 0.36)
				kit_stair_strip(mid, g + 3.9, top - 0.6, shw, ZELAZNA_WHITE_FRAME, ZELAZNA_GLASS, pf)
				kit_ledge(0.0, fw, g, 3.6, ZELAZNA_PLINTH if idx < 4 else wcol.darkened(0.14), 0.08)
		else:
			# Long face: align _wall's u direction with kit_front_out so S_ESTATE bays match 3D parts.
			var dir := (b - a).normalized()
			var flip := Vector2(-dir.y, dir.x).dot(o) < 0.0
			var wa := b if flip else a
			var wb := a if flip else b
			_mode = M_SKIN + float(S_ESTATE) / 16.0
			_wall(wa, wb, g - 0.4, top, o, long_col, 0.0)
			if length < 10.0:
				continue
			var fw := kit_front(wa, wb)
			kit_night("panel_estate", height)
			kit_flat(6.4)
			var is_zelazna_west := idx == 0 and o.x < -0.5
			if is_zelazna_west:
				# B00 west along ul. Żelazna (G2J0c...h065.jpg): dark recessed ground shop arcade
				# under a continuous 1st-floor white-framed mezzanine ribbon window.
				kit_arcade(0.4, fw - 0.4, g, g + 3.55, maxi(4, roundi(fw / 4.8)), long_col.darkened(0.12),
						long_col, ZELAZNA_GLASS, false, true, false)
				kit_ribbon(0.35, fw - 0.35, g + 3.85, 1.80, 1.55, ZELAZNA_WHITE_FRAME, ZELAZNA_GLASS)
				kit_ledge(0.0, fw, g + 3.55, 0.24, long_col.darkened(0.15), 0.16)
			else:
				# Courtyard / side long faces: glazed entrance cleanly below the canopy's shade.
				var mid := fw * 0.5
				kit_shop_band(mid - 2.4, mid + 2.4, g + 0.1, g + 2.45, 2.4, ZELAZNA_GLASS, 0.35)
				kit_canopy(mid, g + 3.05, 2.35, 1.7, ZELAZNA_CANOPY if idx < 4 else Color("#bcbab4"), long_col)
			if is_zelazna_west:
				# Real 3D protruding half-width portfenetr parapet boxes on the hero Żelazna front.
				var pbox_col := Color("#8a8068")
				var n_bays := floori(fw / bw)
				for fl in range(2, 14):
					var by := g + float(fl) * pf + 0.24
					if by + 1.05 > top - 0.9:
						break
					for bay in range(1, n_bays, 2):
						var u0 := float(bay) * bw + 0.42
						var u1 := float(bay) * bw + 1.72
						if u1 < fw - 0.3:
							kit_ledge(u0, u1, by, 0.98, pbox_col, 0.36)
	var lift_off: Array = [0.34] if idx < 4 else [-0.15]
	var lift_w := 7.2 if idx < 4 else 5.2
	var lift_d := 4.2 if idx < 4 else 3.6
	var lift_h := 3.0 if idx < 4 else 2.6
	_zelazna_roof_top(poly, top, axis, south_col.darkened(0.08), ZELAZNA_COPE, lift_off, lift_w, lift_d, lift_h, 3)


## B05: Sienna 72A stepped white residential tower (56 m + 3.6 m open rooftop pergola crown)
## with three stepped horizontal-balcony podium wings (25.5 m north, 19.5/13.5 m east, 16.5 m west)
## fitted inside the OSM inverted-T outline (verified from all eight 3D Tiles orbits).
func _zelazna_sienna72a(poly: PackedVector2Array, height: float) -> void:
	var g := _g
	# Align local axes (u_east, v_south) to B05's longest edge (the 58.6 m north bar edge).
	var u_east := Vector2.ZERO
	for i in poly.size():
		var e := poly[(i + 1) % poly.size()] - poly[i]
		if e.length() > u_east.length():
			u_east = e
	u_east = u_east.normalized()
	if u_east.x < 0.0:
		u_east = -u_east
	var v_south := Vector2(-u_east.y, u_east.x)
	var c0 := _centre(poly)
	var pt := func(ee: float, ss: float) -> Vector2:
		return c0 + u_east * ee + v_south * ss
	var mk_rect := func(e0: float, e1: float, s0: float, s1: float) -> PackedVector2Array:
		return kit_ccw(PackedVector2Array([pt.call(e0, s0), pt.call(e1, s0), pt.call(e1, s1), pt.call(e0, s1)]))
	# 1. Main central-south tower (E: -17.5..+6.85, S: +2.8..+24.4, h = 56.0 m + 3.6 m pergola).
	var tw_h := minf(height - 4.4, 56.0)
	var tw_top := g + tw_h
	var tw_ring: PackedVector2Array = mk_rect.call(-17.5, 6.85, 2.8, 24.4)
	_mode = M_STONE
	_prism(tw_ring, g - 0.4, tw_top, ZELAZNA_S72_WALL, ZELAZNA_ROOF, M_STONE, M_STONE)
	kit_ledge_ring(tw_ring, tw_top - 0.30, 0.44, ZELAZNA_S72_WALL.lightened(0.04), 0.12)
	var s72_fl := 3.15
	# Tower east and west faces: 15 floors of horizontal frosted-glass balcony runs between piers.
	var tw_ew: Array = [
		[pt.call(6.85, 2.8), pt.call(6.85, 24.4), u_east],
		[pt.call(-17.5, 24.4), pt.call(-17.5, 2.8), -u_east],
	]
	for face: Array in tw_ew:
		var fw := kit_front_out(face[0], face[1], face[2])
		kit_night("panel_estate", tw_h)
		kit_flat(6.0)
		kit_ledge(0.0, fw, g, 3.6, ZELAZNA_S72_BASE, 0.06)
		kit_face(0.06)
		kit_shop_band(0.8, fw - 0.8, g + 0.3, g + 3.2, 3.4, ZELAZNA_GLASS, 0.4)
		kit_face(0.0)
		for fl in range(1, 17):
			var fy := g + 3.8 + float(fl) * 3.12
			if fy + 2.1 > tw_top - 0.4:
				break
			kit_ribbon(1.1, fw - 1.1, fy + 0.65, 1.50, 5.5, ZELAZNA_DARK_FRAME, ZELAZNA_GLASS)
			kit_balcony_run(0.9, fw - 0.9, fy, Rail.GLASS, ZELAZNA_S72_GLASS_RAIL, ZELAZNA_S72_WALL, 1.15)
	# Tower south and north faces: paired windows in real 3-group rhythm + south central loggia.
	var tw_ns: Array = [
		[pt.call(-17.5, 24.4), pt.call(6.85, 24.4), v_south, true],
		[pt.call(6.85, 2.8), pt.call(-17.5, 2.8), -v_south, false],
	]
	for face: Array in tw_ns:
		var fw := kit_front_out(face[0], face[1], face[2])
		var is_south: bool = face[3]
		kit_night("panel_estate", tw_h)
		kit_flat(6.0)
		var cols := kit_rhythm(1.2, fw - 1.2, [1.2, 1.2, -0.7, 1.2, 1.2, -0.7, 1.2, 1.2])
		var start_y := g + 4.4 if is_south else g + 26.5
		var rows: Array = []
		var yy := start_y
		while yy + 1.8 < tw_top - 0.7:
			rows.append(yy)
			yy += s72_fl
		var skip: Array = []
		if is_south and rows.size() > 11:
			for r in [9, 10]:
				skip.append(Vector2i(2, r))
				skip.append(Vector2i(3, r))
		kit_casements(cols, rows, 1.62, 0.72, ZELAZNA_DARK_FRAME, ZELAZNA_GLASS, Bars.NONE, false, Color(0, 0, 0, 0), skip)
		if is_south:
			kit_ledge(0.0, fw, g, 3.6, ZELAZNA_S72_BASE, 0.06)
			kit_face(0.06)
			kit_shop_band(1.0, fw - 1.0, g + 0.3, g + 3.2, 3.8, ZELAZNA_GLASS, 0.35)
			kit_face(0.0)
			if rows.size() > 11:
				var ly: float = float(rows[9]) - 0.55
				kit_balcony_run(fw * 0.5 - 3.3, fw * 0.5 + 3.3, ly, Rail.GLASS, ZELAZNA_S72_GLASS_RAIL, ZELAZNA_S72_WALL, 1.25)
				kit_ribbon(fw * 0.5 - 3.0, fw * 0.5 + 3.0, ly + 0.7, 2.1, 2.0, ZELAZNA_DARK_FRAME, ZELAZNA_GLASS)
				kit_balcony_run(fw * 0.5 - 3.3, fw * 0.5 + 3.3, ly + s72_fl, Rail.GLASS, ZELAZNA_S72_GLASS_RAIL, ZELAZNA_S72_WALL, 1.25)
				kit_ribbon(fw * 0.5 - 3.0, fw * 0.5 + 3.0, ly + s72_fl + 0.7, 2.1, 2.0, ZELAZNA_DARK_FRAME, ZELAZNA_GLASS)
	# Signature open white concrete rooftop pergola crown (zelazna_h000..h315, rlA_tj...h150.jpg).
	# Columns stop at p_top - 0.9 so the perimeter ring beam rests cleanly on top (zero coplanar overlap).
	var p_top := tw_top + 3.6
	var col_s := 1.5
	for ce: float in [-17.5 + col_s * 0.5, -5.3, 6.85 - col_s * 0.5]:
		for cs: float in [2.8 + col_s * 0.5, 24.4 - col_s * 0.5]:
			var pbox: PackedVector2Array = mk_rect.call(ce - col_s * 0.5, ce + col_s * 0.5, cs - col_s * 0.5, cs + col_s * 0.5)
			_prism(pbox, tw_top, p_top - 0.9, ZELAZNA_S72_WALL, ZELAZNA_S72_WALL, M_STONE, M_STONE)
	# Perimeter top ring beam + two interior pergola cross-beams (non-overlapping segments).
	var bw_t := 1.4
	_prism(mk_rect.call(-17.5, 6.85, 2.8, 2.8 + bw_t), p_top - 0.9, p_top, ZELAZNA_S72_WALL, ZELAZNA_S72_WALL, M_STONE, M_STONE)
	_prism(mk_rect.call(-17.5, 6.85, 24.4 - bw_t, 24.4), p_top - 0.9, p_top, ZELAZNA_S72_WALL, ZELAZNA_S72_WALL, M_STONE, M_STONE)
	_prism(mk_rect.call(-17.5, -17.5 + bw_t, 2.8 + bw_t, 24.4 - bw_t), p_top - 0.9, p_top, ZELAZNA_S72_WALL, ZELAZNA_S72_WALL, M_STONE, M_STONE)
	_prism(mk_rect.call(6.85 - bw_t, 6.85, 2.8 + bw_t, 24.4 - bw_t), p_top - 0.9, p_top, ZELAZNA_S72_WALL, ZELAZNA_S72_WALL, M_STONE, M_STONE)
	_prism(mk_rect.call(-6.0, -4.6, 2.8 + bw_t, 12.9), p_top - 0.85, p_top, ZELAZNA_S72_WALL, ZELAZNA_S72_WALL, M_STONE, M_STONE)
	_prism(mk_rect.call(-6.0, -4.6, 14.3, 24.4 - bw_t), p_top - 0.85, p_top, ZELAZNA_S72_WALL, ZELAZNA_S72_WALL, M_STONE, M_STONE)
	_prism(mk_rect.call(-17.5 + bw_t, 6.85 - bw_t, 12.9, 14.3), p_top - 0.85, p_top, ZELAZNA_S72_WALL, ZELAZNA_S72_WALL, M_STONE, M_STONE)
	# Steady red aviation lamps on opposite tower crown corners (height ~60 m > 55 m).
	var av_a: Vector2 = pt.call(-16.8, 3.5)
	var av_b: Vector2 = pt.call(6.1, 23.7)
	kit_aviation([Vector3(av_a.x, p_top + 0.35, av_a.y), Vector3(av_b.x, p_top + 0.35, av_b.y)], 0.55)
	# 2. Stepped lower podium wings: North (25.5 m), East inner (19.5 m), East outer (13.5 m), West (16.5 m).
	var wings: Array = [
		[-17.5, 6.85, -13.75, 2.8, 25.5, 7],
		[6.85, 21.5, -13.75, -5.38, 19.5, 5],
		[21.5, 36.7, -13.75, -5.38, 13.5, 3],
		[-32.8, -17.5, -13.75, -5.38, 16.5, 4],
	]
	for w_idx in wings.size():
		var wd: Array = wings[w_idx]
		var e0: float = wd[0]
		var e1: float = wd[1]
		var s0: float = wd[2]
		var s1: float = wd[3]
		var wh: float = wd[4]
		var nfl: int = wd[5]
		var wtop := g + wh
		var wring: PackedVector2Array = mk_rect.call(e0, e1, s0, s1)
		_mode = M_STONE
		_prism(wring, g - 0.4, wtop, ZELAZNA_S72_WALL, ZELAZNA_ROOF, M_STONE, M_STONE)
		# Dress exposed north and south faces of each wing with frosted-glass balcony runs and granite base.
		var wfaces: Array = [
			[pt.call(e1, s0), pt.call(e0, s0), -v_south, true],
			[pt.call(e0, s1), pt.call(e1, s1), v_south, w_idx > 0],
		]
		for wf: Array in wfaces:
			if not wf[3]:
				continue
			var fw := kit_front_out(wf[0], wf[1], wf[2])
			kit_night("panel_estate", wh)
			kit_flat(6.0)
			kit_ledge(0.0, fw, g, 3.4, ZELAZNA_S72_BASE, 0.06)
			kit_face(0.06)
			kit_shop_band(0.8, fw - 0.8, g + 0.3, g + 3.0, 3.4, ZELAZNA_GLASS, 0.35)
			kit_face(0.0)
			kit_ledge(0.0, fw, wtop - 0.28, 0.42, ZELAZNA_S72_WALL.lightened(0.04), 0.10)
			for fl in nfl:
				var fy := g + 3.6 + float(fl) * 3.05
				if fy + 2.2 > wtop - 0.4:
					break
				kit_ribbon(0.9, fw - 0.9, fy + 0.65, 1.45, 3.6, ZELAZNA_DARK_FRAME, ZELAZNA_GLASS)
				kit_balcony_run(0.7, fw - 0.7, fy, Rail.GLASS, ZELAZNA_S72_GLASS_RAIL, ZELAZNA_S72_WALL, 1.0)
		# North podium wing (w_idx == 0) exposed East and West flanks south of the E/W bars:
		# horizontal frosted-glass balcony runs (CAoSFk...h000/h090.jpg, zelazna_h090/h270).
		if w_idx == 0:
			var np_sides: Array = [
				[pt.call(e1, -5.38), pt.call(e1, s1), u_east],
				[pt.call(e0, s1), pt.call(e0, -5.38), -u_east],
			]
			for sf: Array in np_sides:
				var sfw := kit_front_out(sf[0], sf[1], sf[2])
				kit_night("panel_estate", wh)
				kit_flat(6.0)
				kit_ledge(0.0, sfw, g, 3.4, ZELAZNA_S72_BASE, 0.06)
				kit_face(0.06)
				kit_shop_band(0.6, sfw - 0.6, g + 0.3, g + 3.0, 3.4, ZELAZNA_GLASS, 0.35)
				kit_face(0.0)
				kit_ledge(0.0, sfw, wtop - 0.28, 0.42, ZELAZNA_S72_WALL.lightened(0.04), 0.10)
				for fl in nfl:
					var fy := g + 3.6 + float(fl) * 3.05
					if fy + 2.2 > wtop - 0.4:
						break
					kit_ribbon(0.6, sfw - 0.6, fy + 0.65, 1.45, 3.4, ZELAZNA_DARK_FRAME, ZELAZNA_GLASS)
					kit_balcony_run(0.45, sfw - 0.45, fy, Rail.GLASS, ZELAZNA_S72_GLASS_RAIL, ZELAZNA_S72_WALL, 0.95)
		# West wing west end + east outer wing east end: paired casements.
		if w_idx == 2 or w_idx == 3:
			var ea: Vector2 = pt.call(e1, s0) if w_idx == 2 else pt.call(e0, s1)
			var eb: Vector2 = pt.call(e1, s1) if w_idx == 2 else pt.call(e0, s0)
			var eo: Vector2 = u_east if w_idx == 2 else -u_east
			var efw := kit_front_out(ea, eb, eo)
			kit_night("panel_estate", wh)
			kit_flat(6.0)
			var erows: Array = []
			for fl in nfl:
				var fy := g + 4.2 + float(fl) * 3.05
				if fy + 1.6 < wtop - 0.5:
					erows.append(fy)
			kit_casements([efw * 0.30, efw * 0.70], erows, 1.5, 0.75, ZELAZNA_DARK_FRAME, ZELAZNA_GLASS, Bars.NONE, false)


## B06..B09: four 12-storey painted saw-toothed eastern slabs (sage green, cream-taupe, dusty
## rose, warm ochre-apricot) with recessed loggia stacks on the straight west face, white-framed
## casements on the stepped east face, and end-wall stair window columns.
func _zelazna_east_slab(poly: PackedVector2Array, height: float, idx: int) -> void:
	var g := _g
	var top := g + height
	var axis := _zelazna_axis(poly)
	var wall_col := Color(ZELAZNA_EAST_WALL[idx])
	var accent_col := Color(ZELAZNA_EAST_ACCENT[idx])
	var fl_h := 2.95
	var n_floors := mini(11, floori((height - 4.0) / fl_h))
	var rows: Array = []
	for fl in n_floors:
		rows.append(g + 4.15 + float(fl) * fl_h)
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var o := _out(poly, a, b)
		var length := a.distance_to(b)
		_mode = M_STONE
		_wall(a, b, g - 0.4, top, o, wall_col, 0.0)
		var end_dot := o.dot(axis)
		var is_end := absf(end_dot) > 0.72
		if is_end:
			if length < 5.0:
				continue
			var fw := kit_front_out(a, b, o)
			kit_night("panel_estate", height)
			var stair_u := fw * (0.34 if end_dot < 0.0 else 0.66)
			if idx == 3:
				# B09 (SvDeJO...h210.jpg): warm terracotta vertical stripe framing the end stair
				# windows and a dark brown entrance vestibule on the north end.
				kit_lesenes(stair_u - 1.55, stair_u - 0.68, g + 3.2, top - 0.4, 1, accent_col, 0.84)
				kit_lesenes(stair_u + 0.68, stair_u + 1.55, g + 3.2, top - 0.4, 1, accent_col, 0.84)
				if end_dot < 0.0:
					kit_canopy(fw * 0.5, g + 2.75, 2.3, 1.5, Color("#5a4232"), wall_col)
			kit_stair_strip(stair_u, g + 3.6, top - 0.8, 0.55, ZELAZNA_WHITE_FRAME, ZELAZNA_GLASS, fl_h)
			kit_ledge(0.0, fw, g, 0.9, wall_col.darkened(0.22), 0.05)
		elif o.x < -0.5 and length >= 20.0:
			# Straight west face (SvDeJO...h020.jpg, C-8fVkc...h090.jpg): 3 recessed loggia stacks
			# on 31 m slabs (4 on 46 m B09) alternating with white-framed window columns.
			var fw := kit_front_out(a, b, o)
			kit_night("panel_estate", height)
			kit_flat(6.0)
			var is_long := length > 38.0
			var rhythm: Array = [1.7, 1.0, 1.15, 1.7, 1.15, 1.0, 1.7, 1.0, 1.15, 1.7] if is_long else [1.7, 1.0, 1.2, 1.7, 1.2, 1.0, 1.7]
			var loggia_idx: Array = [0, 3, 6, 9] if is_long else [0, 3, 6]
			var cols := kit_rhythm(0.9, fw - 0.9, rhythm)
			var win_cols: Array = []
			for ci in cols.size():
				if ci in loggia_idx:
					for fl in n_floors:
						var ly := g + 3.55 + float(fl) * fl_h
						kit_loggia(cols[ci], ly, 2.35, 1.75, Rail.SOLID, accent_col, wall_col, ZELAZNA_GLASS)
				else:
					win_cols.append(cols[ci])
			kit_casements(win_cols, rows, 1.48, 0.72, ZELAZNA_WHITE_FRAME, ZELAZNA_GLASS,
					Bars.MULLION if idx != 2 else Bars.NONE, false)
			var emid := fw * 0.5
			kit_ledge(0.0, emid - 2.0, g, 0.85, wall_col.darkened(0.22), 0.05)
			kit_ledge(emid + 2.0, fw, g, 0.85, wall_col.darkened(0.22), 0.05)
			kit_shop_band(emid - 1.8, emid + 1.8, g + 0.1, g + 2.45, 1.8, ZELAZNA_GLASS, 0.3)
			kit_canopy(emid, g + 3.05, 2.1, 1.45, Color("#5a4232") if idx == 3 else ZELAZNA_CANOPY, wall_col)
		elif o.x > 0.5 and length >= 2.6:
			# Stepped east face (4gD84...h250.jpg): white-framed horizontal windows on risalits
			# and recesses, including the raised ground-floor row above the plinth.
			var fw := kit_front_out(a, b, o)
			kit_night("panel_estate", height)
			kit_flat(6.0)
			var nb := maxi(1, roundi(fw / 3.4))
			var ecols: Array = []
			for c in nb:
				ecols.append(fw * (float(c) + 0.5) / float(nb))
			var erows: Array = [g + 1.55]
			erows.append_array(rows)
			var ehw := minf(0.72, (fw / float(nb)) * 0.32)
			kit_casements(ecols, erows, 1.42, ehw, ZELAZNA_WHITE_FRAME, ZELAZNA_GLASS, Bars.NONE, false)
			kit_ledge(0.0, fw, g, 0.85, wall_col.darkened(0.22), 0.05)
	var lift_offs: Array = [-0.36, 0.36] if idx == 3 else [0.0]
	_zelazna_roof_top(poly, top, axis, wall_col.darkened(0.1), ZELAZNA_COPE, lift_offs, 4.2, 3.4, 2.8, 2)


## B10: Sienna 65 (QiXDfe...h270.jpg, SvDeJO...h130.jpg): 13-storey modern cream apartment block
## with charcoal window-surround strips, projecting glass balconies with warm cedar-wood side
## screens, sandstone ground plinth, dark corner retail and a continuous 1st-floor terrace rail.
func _zelazna_sienna65(poly: PackedVector2Array, height: float) -> void:
	var g := _g
	var top := g + height
	var axis := _zelazna_axis(poly)
	var fl_h := 3.05
	var n_floors := mini(12, floori((height - 4.2) / fl_h))
	var rows: Array = []
	for fl in n_floors:
		rows.append(g + 4.35 + float(fl) * fl_h)
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var o := _out(poly, a, b)
		var length := a.distance_to(b)
		_mode = M_STONE
		_wall(a, b, g - 0.4, top, o, ZELAZNA_S65_WALL, 0.0)
		if length < 3.2:
			continue
		var fw := kit_front_out(a, b, o)
		kit_night("panel_estate", height)
		kit_flat(6.5)
		var is_end := absf(o.dot(axis)) > 0.72
		if is_end:
			var ecols := kit_rhythm(0.8, fw - 0.8, [1.0, 1.0]) if fw > 6.5 else [fw * 0.5]
			kit_casements(ecols, rows, 1.75, 0.72, ZELAZNA_DARK_FRAME, ZELAZNA_GLASS, Bars.NONE, false)
			kit_ledge(0.0, fw, g, 3.5, ZELAZNA_S65_PLINTH, 0.06)
		elif length >= 10.0:
			# Long east/west faces: sandstone plinth, dark retail glass, continuous 1st-floor
			# terrace glass railing, charcoal vertical accent bands and stacked glass balconies.
			kit_ledge(0.0, fw, g, 0.75, ZELAZNA_S65_PLINTH, 0.06)
			kit_shop_band(0.6, fw - 0.6, g + 0.82, g + 3.55, 3.8, ZELAZNA_GLASS, 0.55)
			kit_balcony_run(0.3, fw - 0.3, g + 3.8, Rail.GLASS, ZELAZNA_S72_GLASS_RAIL, ZELAZNA_S65_BAND, 1.15)
			var nb := maxi(3, roundi(fw / 4.4))
			var bstep := (fw - 1.2) / float(nb)
			var cols: Array = []
			for c in nb:
				cols.append(0.6 + bstep * (float(c) + 0.5))
			kit_casements(cols, rows, 1.78, minf(0.95, bstep * 0.30), ZELAZNA_DARK_FRAME, ZELAZNA_GLASS, Bars.NONE, false)
			# Vertical charcoal strips placed strictly on piers between window columns.
			for c in range(1, nb):
				if c % 2 == 1:
					var pu := 0.6 + bstep * float(c)
					kit_lesenes(pu - 0.28, pu + 0.28, g + 4.9, top - 0.6, 1, ZELAZNA_S65_BAND, 0.52)
			# Stacked projecting glass balconies with warm cedar-wood side accents on 2 stacks on long spans.
			var b_cols: Array = [0, nb - 1] if fw >= 18.0 and nb >= 4 else [0]
			for c: int in b_cols:
				var bu: float = cols[c]
				var bhw := minf(1.55, bstep * 0.42)
				for fl in range(1, n_floors):
					var fy := g + 3.8 + float(fl) * fl_h
					if fy + 2.2 > top - 0.5:
						break
					kit_balcony_run(bu - bhw, bu + bhw, fy, Rail.GLASS, ZELAZNA_S72_GLASS_RAIL, ZELAZNA_S65_BAND, 1.2)
					kit_ledge(bu - bhw + 0.08, bu - bhw + 0.52, fy + 0.04, 0.88, ZELAZNA_S65_WOOD, 1.28)
		else:
			var scols := [fw * 0.5] if fw < 6.0 else [fw * 0.3, fw * 0.7]
			kit_casements(scols, rows, 1.72, 0.68, ZELAZNA_DARK_FRAME, ZELAZNA_GLASS, Bars.NONE, false)
			kit_ledge(0.0, fw, g, 3.5, ZELAZNA_S65_PLINTH, 0.06)
	_zelazna_roof_top(poly, top, axis, ZELAZNA_S65_BAND, ZELAZNA_S65_WALL.lightened(0.04), [0.0], 6.0, 11.0, 2.8, 2)


# --- Plac Małachowskiego and the Presidential Palace (2026-10-31) ------------------------------

const MIROWSKA_DOOR := Color("#33271f")


# --- Muzeum Powstania Warszawskiego (2026-11-02, spec docs/landmarks/specs/mpw.md) ------------

## The Warsaw Rising Museum, Grzybowska 79 / Przyokopowa 28: the tram power station of 1904-1908
## (OSM "Elektrownia Tramwajów Miejskich"), the museum since 2004. Built from F's Mac photo pass
## (refs/mpw/: 25 Commons photos, the GUGiK ortho and REPORT.md/PARTS.md in game coordinates) and
## LoD2's heights. On Przyokopowa the west leg in orange-red brick: two corner blocks (W1, W3)
## under cream attics and between them the long arcade hall (W2): brick piers, eleven tall
## round-arched windows with a blind fourth bay, paired small arches under them, a cream frieze
## and attic. Behind it the halls in pale render under grey-blue metal gables (ridges N-S in the
## middle, E-W with red steel grids on the gables facing Freedom Park), the low yard wing with
## the museum doors, and at the halls' south-east corner the observation tower: a steel frame,
## a concrete shaft whose east face tapers out as a wedge carrying the white Kotwica, the black
## mesh platform and cabin at 28-31.5 m, the flag. Around it: the hipped brick office block, the
## gatehouse with its pinnacles, the KASA pavilion, the brick fence with railings on Przyokopowa,
## the Tobruk bunker, and in the park the curved black granite Wall of Remembrance with the bell.
## Frame: u east, v south from the outline's NW corner, turned with its west wall (2.4 degrees).
const MPW_O := Vector2(-2955.1, 160.4)
const MPW_B := Vector2(0.0422, 1.0)                 # along the west wall, to the south
const MPW_BAND := Color("#8a4a3c")                  # archivolts and shaded brick
const MPW_CREAM := Color("#d9cdb5")
const MPW_RENDER := Color("#a09b94")                # the yard-side halls
const MPW_METAL := Color("#8394a0")                 # standing-seam gables (lit a5b5c0, shaded 596577)
const MPW_FLAT := Color("#8f9396")
const MPW_GLASS := Color("#3a4248")
const MPW_RED := Color("#9a2a25")                   # the steel grids on the east gables
const MPW_CONCRETE := Color("#8a8a88")
const MPW_STEEL := Color("#2a2523")
const MPW_WHITE := Color("#f2f0ea")
const MPW_GRANITE := Color("#3a3b3d")
const MPW_TILE := Color("#b5683f")
const MPW_ROOF_DARK := Color("#4a4e52")
## The west leg's blocks and the halls: [u0, u1, v0, v1, eaves, top] in the frame.
const MPW_W1 := [-0.8, 9.5, 0.0, 12.0, 15.0, 19.0]
const MPW_W2 := [0.0, 18.0, 12.0, 63.5, 14.0, 15.5]
const MPW_W2N := [9.5, 18.0, 4.5, 12.0, 14.0, 15.5]
const MPW_W3 := [-0.8, 18.3, 63.5, 73.5, 15.0, 17.0]
const MPW_LOW := [9.5, 52.3, 0.3, 4.5, 12.5, 12.5]   # the pale bannered wing (look check: 3 storeys)
## [u0, u1, v0, v1, eaves, ridge, ridge along u]
const MPW_HALLS := [
	[18.0, 40.6, 4.5, 23.0, 12.0, 16.5, false],   # M1
	[18.0, 40.6, 27.0, 44.5, 12.0, 16.0, false],  # M2
	[40.6, 57.7, 4.5, 23.0, 12.0, 17.0, true],    # E1, its gable to the park
	[40.6, 57.7, 27.0, 45.0, 11.0, 15.0, true],   # E2
	[18.0, 57.7, 23.0, 27.0, 12.0, 14.0, true],   # the cross gable between them
]
const MPW_TOWER := [48.8, 55.8, 32.7, 40.7]
## The Wall of Remembrance (world x, z), from the ortho; its south end under the trees is a guess.
const MPW_WALL := [Vector2(-2903.0, 141.0), Vector2(-2891.0, 167.0), Vector2(-2879.0, 192.0),
		Vector2(-2866.0, 218.0), Vector2(-2858.0, 236.0), Vector2(-2848.0, 255.0)]
const MPW_BELL := Vector2(-2873.0, 204.0)
const MPW_OFFICE := Vector2(-2931.0, 130.0)         # the hipped office block's centre
const MPW_OFFICE_AXIS := Vector2(0.9673, -0.2543)
const MPW_GATEHOUSE := Rect2(-2959.0, 142.3, 9.4, 6.1)
const MPW_KASA := Rect2(-2911.5, 139.5, 7.0, 11.5)
const MPW_TOBRUK := Vector2(-2926.0, 117.0)


func _mpw_frame() -> void:
	_o = MPW_O
	_b = MPW_B.normalized()
	_a = Vector2(_b.y, -_b.x)


func _mpw_rect(u0: float, u1: float, v0: float, v1: float) -> PackedVector2Array:
	return _rect((u0 + u1) * 0.5, (v0 + v1) * 0.5, (u1 - u0) * 0.5, (v1 - v0) * 0.5)


## The office block's plan in its own frame (25 x 14 m, turned 15 degrees).
func _mpw_office() -> PackedVector2Array:
	var a := MPW_OFFICE_AXIS.normalized()
	var b := Vector2(-a.y, a.x)
	var c := MPW_OFFICE
	return PackedVector2Array([c - a * 11.0 - b * 6.6, c + a * 11.0 - b * 6.6, c + a * 11.0 + b * 6.6, c - a * 11.0 + b * 6.6])


## The Wall of Remembrance as one mitred band `half` either side of its line.
func _mpw_wall_band(half: float) -> PackedVector2Array:
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	var n := MPW_WALL.size()
	for i in n:
		var p: Vector2 = MPW_WALL[i]
		var d0: Vector2 = (p - MPW_WALL[i - 1]).normalized() if i > 0 else (MPW_WALL[1] - p).normalized()
		var d1: Vector2 = (MPW_WALL[i + 1] - p).normalized() if i < n - 1 else d0
		var t := (d0 + d1).normalized()
		var m := Vector2(-t.y, t.x)
		var s := half / maxf(m.dot(Vector2(-d0.y, d0.x)), 0.5)
		left.append(p + m * s)
		right.append(p - m * s)
	right.reverse()
	left.append_array(right)
	return left


func _find_mpw() -> void:
	var outline := _landmark("Elektrownia Tramwajów Miejskich")
	if outline.size() < 3:
		return
	var gate := MPW_GATEHOUSE
	var kasa := MPW_KASA
	var zone: Array = [outline, _mpw_office(), _mpw_wall_band(3.0),
		PackedVector2Array([gate.position, Vector2(gate.end.x, gate.position.y), gate.end, Vector2(gate.position.x, gate.end.y)]),
		PackedVector2Array([kasa.position, Vector2(kasa.end.x, kasa.position.y), kasa.end, Vector2(kasa.position.x, kasa.end.y)]),
		_circle(MPW_TOBRUK, 4.0, 8)]
	_add_site("mpw", zone)
	if not sites.is_empty() and sites[-1]["key"] == "mpw":
		sites[-1]["ring"] = outline


## A round-headed window on a wall: a rim (an archivolt) behind its pane; `glass` transparent
## (alpha 0) leaves the rim alone (a blind arch).
func _mpw_win(at: Vector2, along: Vector2, out: Vector2, hw: float, sill: float, spring: float, glass: Color,
		rim := MPW_BAND) -> void:
	_arch_panel(at, along, out, hw + 0.25, _g + sill - 0.2, _g + spring, rim, 0.04, M_STONE)
	if glass.a > 0.0:
		_arch_panel(at, along, out, hw, _g + sill, _g + spring, glass, 0.08, M_GLASS)


## A block of the west leg: brick to the eaves, a cream attic to its top, a flat roof.
func _mpw_block(b: Array) -> void:
	var g := _g
	var none := Color(0, 0, 0, 0)
	_prism(_mpw_rect(b[0], b[1], b[2], b[3]), g - 0.6, g + float(b[4]), MPW_BRICK, none, M_STONE, M_STONE)
	_prism(_mpw_rect(b[0], b[1], b[2], b[3]), g + float(b[4]), g + float(b[5]), MPW_CREAM, MPW_FLAT, M_STONE, M_STONE)


## A hall in pale render under a metal gable. Ridge along u: its gables face east and west.
func _mpw_hall(h: Array) -> void:
	var g := _g
	var u0: float = h[0]
	var u1: float = h[1]
	var v0: float = h[2]
	var v1: float = h[3]
	var eave: float = h[4]
	var rise: float = float(h[5]) - eave
	_prism(_mpw_rect(u0, u1, v0, v1), g - 0.6, g + eave, MPW_RENDER, Color(0, 0, 0, 0), M_STONE, M_STONE)
	if h[6]:
		_gable(u1, u0, (v0 + v1) * 0.5, (v1 - v0) * 0.5, g + eave, rise, MPW_RENDER, MPW_METAL)
	else:
		var ka := _a
		var kb := _b
		_a = kb
		_b = ka
		_gable(v0, v1, (u0 + u1) * 0.5, (u1 - u0) * 0.5, g + eave, rise, MPW_RENDER, MPW_METAL)
		_a = ka
		_b = kb


## The red steel grid on an east gable at u: six posts, four rails, clipped by the roof's slope.
func _mpw_grid(u: float, v0: float, v1: float, eave: float, ridge: float) -> void:
	var g := _g
	var mid := (v0 + v1) * 0.5
	var half := (v1 - v0) * 0.5
	var height := func(v: float) -> float:
		return eave + (ridge - eave) * (1.0 - absf(v - mid) / half)
	for k in 6:
		var v := lerpf(v0 + 0.6, v1 - 0.6, k / 5.0)
		var p := _w(u + 0.15, v)
		_beam(Vector3(p.x, g + 0.4, p.y), Vector3(p.x, g + float(height.call(v)) - 0.4, p.y), 0.25, MPW_RED)
	for k in 4:
		var y := 2.0 + (eave - 2.0) * k / 3.0
		var a := _w(u + 0.15, v0 + 0.6)
		var b := _w(u + 0.15, v1 - 0.6)
		_beam(Vector3(a.x, g + y, a.y), Vector3(b.x, g + y, b.y), 0.25, MPW_RED)


func _build_mpw(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	_mpw_frame()
	_g = _ground_under(ring)
	var g := _g
	var east := _a
	var south := _b
	_mode = M_STONE
	# The west leg on Przyokopowa: the arcade hall between the two corner blocks.
	for blk: Array in [MPW_W1, MPW_W2, MPW_W2N, MPW_W3]:
		_mpw_block(blk)
	# W2's street front: eleven bays between brick piers (the fourth from the north blind), the
	# paired small arches of the ground floor under one archivolt, a small arch over them, the
	# tall fan windows, and the cream frieze under the attic.
	for i in 11:
		var v := 14.1 + 4.6 * i
		var at := _w(0.0, v)
		# F's look check (2026-11-03): deeper arches. A wide brick archivolt, then a dark reveal
		# round the window, between piers that stand out 0.6 m.
		# The reveal is the window's rim here: layers 2.5 cm apart so none of them flickers.
		_arch_panel(at, south, -east, 1.75, g + 5.8, g + 9.4, MPW_BAND, 0.025, M_STONE)
		_arch_panel(at, south, -east, 1.5, g + 6.0, g + 9.4, MPW_BAND.darkened(0.45), 0.05, M_STONE)
		if i == 3:
			_arch_panel(at, south, -east, 1.2, g + 6.2, g + 9.4, MPW_CREAM, 0.075, M_STONE)
		else:
			_arch_panel(at, south, -east, 1.2, g + 6.2, g + 9.4, MPW_GLASS, 0.08, M_GLASS)
		_arch_panel(at, south, -east, 1.4, g + 0.6, g + 2.3, MPW_BAND, 0.04, M_STONE)
		for s: float in [-0.7, 0.7]:
			_arch_panel(_w(0.0, v + s), south, -east, 0.42, g + 0.8, g + 2.3, MPW_GLASS, 0.08, M_GLASS)
		_mpw_win(at, south, -east, 0.4, 4.0, 4.8, MPW_GLASS)
	for i in 12:
		var v := 11.8 + 4.6 * i
		if v < 12.3:
			continue
		_prism(_mpw_rect(-0.6, 0.0, v - 0.35, v + 0.35), g - 0.6, g + 14.0, MPW_BRICK, Color(0, 0, 0, 0), M_STONE, M_STONE)
	_wall(_w(-0.05, 12.0), _w(-0.05, 63.5), g + 12.2, g + 13.6, -east, MPW_CREAM)
	# W2's yard side to the gravel court: tall windows.
	for v: float in [47.0, 51.6, 56.2, 60.8]:
		_mpw_win(_w(18.0, v), south, east, 1.1, 5.4, 9.0, MPW_GLASS)
	# W1 (north corner): three floors of arched windows, a pair and a single to the street, one to
	# Grzybowska's side; the city's arms on the street face.
	for sill: float in [1.0, 5.4, 9.6]:
		for v: float in [2.8, 7.1, 8.9]:
			_mpw_win(_w(-0.8, v), south, -east, 0.55, sill, sill + 1.65, MPW_GLASS)
		_mpw_win(_w(4.3, 0.0), east, -south, 0.55, sill, sill + 1.65, MPW_GLASS)
		# W3 (south corner): three narrow windows to the street, two to the south.
		for v: float in [66.0, 68.5, 71.0]:
			_mpw_win(_w(-0.8, v), south, -east, 0.45, sill, sill + 1.7, MPW_GLASS)
		for u: float in [5.0, 12.0]:
			_mpw_win(_w(u, 73.5), east, south, 0.45, sill, sill + 1.7, MPW_GLASS)
	var arms := _w(-0.85, 5.1)
	_disc(Vector3(arms.x, g + 12.4, arms.y), Vector3(-east.x, 0.0, -east.y), 0.8, 8, MPW_CREAM)
	arms = _w(-0.9, 5.1)
	_disc(Vector3(arms.x, g + 12.4, arms.y), Vector3(-east.x, 0.0, -east.y), 0.5, 8, MPW_RED)
	# The pale yard wing north of the first hall (F's look check, 2026-11-03: "add the pale
	# bannered wing"): three storeys in pale render to MPW_LOW's eaves under a cornice, the
	# museum's doors under a cream arch, tall windows over a row of small arched ones, and the
	# white-and-red banners: two hung down its face and four flags on poles before it.
	var low := _mpw_rect(MPW_LOW[0], MPW_LOW[1], MPW_LOW[2], MPW_LOW[3])
	var eave: float = MPW_LOW[4]
	_prism(low, g - 0.6, g + eave, MPW_WHITE.darkened(0.06), Color("#55585c"), M_STONE, M_STONE)
	_prism(_mpw_rect(MPW_LOW[0], MPW_LOW[1], MPW_LOW[2] - 0.3, MPW_LOW[3]), g + eave - 0.6, g + eave, MPW_CREAM,
			Color(0, 0, 0, 0), M_STONE)
	_arch_panel(_w(14.5, 0.3), east, -south, 3.6, g + 0.0, g + 3.4, MPW_CREAM.lightened(0.05), 0.04, M_STONE)
	for u: float in [12.4, 14.5, 16.6]:
		_arch_panel(_w(u, 0.3), east, -south, 0.7, g + 0.0, g + 2.1, MIROWSKA_DOOR, 0.08, M_GLASS)
	for k in 9:
		var wu := 22.0 + 3.5 * k
		_mpw_win(_w(wu, 0.3), east, -south, 0.35, 3.0, 4.2, MPW_GLASS, MPW_CREAM.darkened(0.12))
		for sill: float in [5.6, 8.9]:
			_mpw_win(_w(wu, 0.3), east, -south, 0.55, sill, sill + 2.0, MPW_GLASS, MPW_CREAM.darkened(0.12))
	for bu: float in [20.2, 51.0]:
		_lbox(bu + 0.45, 0.22, 0.45, 0.04, g + 4.6, g + eave - 0.9, MPW_WHITE, M_STONE, MPW_WHITE)
		_lbox(bu - 0.45, 0.22, 0.45, 0.04, g + 4.6, g + eave - 0.9, MPW_RED.lightened(0.15), M_STONE, MPW_RED)
	for k in 4:
		var fp := _w(26.0 + 6.0 * k, -2.6)
		_beam(Vector3(fp.x, g, fp.y), Vector3(fp.x, g + 9.5, fp.y), 0.12, MPW_WHITE)
		_mpw_flag(fp, g + 9.2, 2.2)
	# The halls behind, the red grids on their park gables, their windows and doors.
	for h: Array in MPW_HALLS:
		_mpw_hall(h)
	_mpw_grid(57.7, 4.5, 23.0, 12.0, 17.0)
	_mpw_grid(57.7, 27.0, 45.0, 11.0, 15.0)
	_mode = M_GLASS
	_wall(_w(57.75, 12.5), _w(57.75, 15.5), g, g + 4.0, east, MIROWSKA_DOOR)
	_mode = M_STONE
	for v: float in [8.5, 18.5]:
		_mpw_win(_w(57.7, v), south, east, 0.4, 6.5, 8.5, MPW_GLASS, MPW_CREAM)
	for u: float in [21.0, 26.4, 31.8, 37.2, 46.0, 52.0]:
		_mpw_win(_w(u, 44.5 if u < 40.6 else 45.0), east, south, 0.7, 3.2, 6.8, MPW_GLASS, MPW_CREAM)
	# The light strip on W2's flat roof.
	_prism(_mpw_rect(8.0, 11.0, 14.0, 61.0), g + 15.5, g + 15.8, Color("#b8bcbf"), Color("#b8bcbf"), M_STONE, M_STONE)
	_mpw_tower()
	_collide(ring)
	# The grounds.
	_mpw_office_block()
	_mpw_gatehouse()
	_mpw_kasa()
	_mpw_fence()
	_mpw_tobruk()
	_mpw_wall_of_remembrance()


## A white-over-red flag hanging from a pole at `p`, its top at `y`, flown along east.
func _mpw_flag(p: Vector2, y: float, flen: float) -> void:
	var keep := _mode
	_mode = M_STONE
	var q := p + _a * flen
	var h := flen * 0.3
	var n := Vector3(-_b.x, 0.0, -_b.y)
	for side: float in [1.0, -1.0]:
		_quad(Vector3(p.x, y, p.y), Vector3(q.x, y, q.y), Vector3(q.x, y - h, q.y), Vector3(p.x, y - h, p.y), n * side, MPW_WHITE)
		_quad(Vector3(p.x, y - h, p.y), Vector3(q.x, y - h, q.y), Vector3(q.x, y - 2.0 * h, q.y), Vector3(p.x, y - 2.0 * h, p.y),
				n * side, MPW_RED.lightened(0.15))
	_mode = keep


## The observation tower (2004): a steel frame to 14 m, the concrete shaft to the platform at
## 28 m, its east face a wedge leaning out to 1.5 m with the white Kotwica; the black mesh
## platform, the cabin to 31.5 m and the flag at 36 m. Lit blue-white under the platform at night.
func _mpw_tower() -> void:
	_mpw_frame()
	var g := _g
	var east := _a
	var t: Array = MPW_TOWER
	var u0: float = t[0]
	var u1: float = t[1]
	var v0: float = t[2]
	var v1: float = t[3]
	var vc := (v0 + v1) * 0.5
	# the steel frame: four corner columns, crossed braces on the two open faces above the roofs
	for c: Vector2 in [Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1), Vector2(u0, v1)]:
		var p := _w(c.x, c.y)
		_beam(Vector3(p.x, g, p.y), Vector3(p.x, g + 14.2, p.y), 0.4, Color("#4a4846"))
	for f: Array in [[Vector2(u1, v0), Vector2(u1, v1)], [Vector2(u0, v0), Vector2(u1, v0)], [Vector2(u0, v1), Vector2(u1, v1)]]:
		var a := _w(f[0].x, f[0].y)
		var b := _w(f[1].x, f[1].y)
		# the two braces of a cross a beam's width apart, so their faces never share a plane
		var off := (a + b) * 0.5 - _w((u0 + u1) * 0.5, vc)
		off = off.normalized() * 0.3
		_beam(Vector3(a.x + off.x, g + 10.5, a.y + off.y), Vector3(b.x + off.x, g + 14.0, b.y + off.y), 0.22, Color("#4a4846"))
		_beam(Vector3(b.x + off.x * 2.0, g + 10.5, b.y + off.y * 2.0), Vector3(a.x + off.x * 2.0, g + 14.0, a.y + off.y * 2.0), 0.22,
				Color("#4a4846"))
	_prism(_mpw_rect(u0 + 2.0, u1 - 2.0, v0 + 2.0, v1 - 2.0), g, g + 14.0, MPW_CONCRETE.darkened(0.15), Color(0, 0, 0, 0), M_STONE, M_STONE)
	# the shaft and the wedge on its east face
	_prism(_mpw_rect(u0, u1, v0, v1), g + 14.0, g + 27.5, MPW_CONCRETE, MPW_CONCRETE, M_STONE, M_STONE)
	var w0 := _mpw_rect(u1, u1 + 0.05, vc - 3.5, vc + 3.5)
	var w1 := _mpw_rect(u1, u1 + 1.5, vc - 3.5, vc + 3.5)
	_frustum(w0, g + 12.0, w1, g + 27.5, MPW_CONCRETE.lightened(0.04), MPW_CONCRETE)
	# the Kotwica on the wedge: the P on the stem, the W of the anchor's arms below
	var n3 := Vector3(east.x * 15.5, -1.5, east.y * 15.5).normalized()
	var face := func(s: float, y: float, proud: float) -> Vector3:
		var lean := 1.5 * (y - 12.0) / 15.5
		var p := _w(u1 + lean, vc - s)
		return Vector3(p.x, g + y, p.y) + n3 * proud
	var strokes := [
		[Vector2(0.0, -1.0), Vector2(0.0, 2.1), 0.04],
		[Vector2(0.0, 2.1), Vector2(0.8, 2.0), 0.07], [Vector2(0.8, 2.0), Vector2(1.05, 1.5), 0.1],
		[Vector2(1.05, 1.5), Vector2(0.8, 1.0), 0.07], [Vector2(0.8, 1.0), Vector2(0.0, 0.9), 0.1],
		[Vector2(-1.5, -0.6), Vector2(-0.8, -2.1), 0.07], [Vector2(-0.8, -2.1), Vector2(0.0, -1.0), 0.1],
		[Vector2(0.0, -1.0), Vector2(0.8, -2.1), 0.07], [Vector2(0.8, -2.1), Vector2(1.5, -0.6), 0.1],
	]
	for st_: Array in strokes:
		var p: Vector2 = st_[0] * 1.3
		var q: Vector2 = st_[1] * 1.3
		var pr: float = st_[2]
		var d := (q - p).normalized()
		var side := Vector2(-d.y, d.x) * 0.26
		var ext := d * 0.12
		var a := p - ext
		var b := q + ext
		_quad(face.call(a.x + side.x, 20.0 + a.y + side.y, pr), face.call(b.x + side.x, 20.0 + b.y + side.y, pr),
				face.call(b.x - side.x, 20.0 + b.y - side.y, pr), face.call(a.x - side.x, 20.0 + a.y - side.y, pr), n3, MPW_WHITE)
	# the platform on its cantilever, the mesh rail, the cabin, the light under it, the flag
	var pu0 := u0 - 2.0
	var pv1 := v1 + 1.0
	_prism(_mpw_rect(pu0, u1, v0, pv1), g + 27.5, g + 28.0, MPW_STEEL, MPW_STEEL.lightened(0.1), M_STONE, M_STONE)
	_parapet(_mpw_rect(pu0, u1, v0, pv1), g + 28.0, 1.1, MPW_STEEL)
	var cu := (pu0 + u1) * 0.5
	var cv := (v0 + pv1) * 0.5
	_prism(_mpw_rect(cu - 2.5, cu + 2.5, cv - 2.5, cv + 2.5), g + 28.0, g + 31.5, MPW_STEEL, MPW_STEEL.darkened(0.1), M_STONE, M_STONE)
	_mode = M_LAMP
	_prism(_mpw_rect(pu0 + 1.0, u1 - 1.0, v0 + 1.0, pv1 - 1.0), g + 27.2, g + 27.5, Color("#bfd8ff"), Color(0, 0, 0, 0), M_LAMP, M_LAMP)
	_mode = M_STONE
	var pole := _w(cu, cv)
	_beam(Vector3(pole.x, g + 31.5, pole.y), Vector3(pole.x, g + 36.0, pole.y), 0.15, Color("#d8d8d4"))
	var f0 := _w(cu, cv + 0.08)
	var f1 := _w(cu, cv + 2.6)
	for k in 2:
		var y0 := g + 35.2 - 0.8 * k
		var col := Color.WHITE if k == 0 else Color("#d4213d")
		for nn: Vector2 in [east, -east]:
			_quad(Vector3(f0.x, y0 - 0.8, f0.y), Vector3(f1.x, y0 - 0.8, f1.y), Vector3(f1.x, y0, f1.y), Vector3(f0.x, y0, f0.y),
					Vector3(nn.x, 0.0, nn.y), col)


## The power station's office block (now the museum's offices): four storeys in brick with cream
## pilaster strips between the window columns, an orange tiled hipped roof, two chimneys.
func _mpw_office_block() -> void:
	_o = MPW_OFFICE
	_a = MPW_OFFICE_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	var ring := _mpw_office()
	_g = _ground_under(ring)
	var g := _g
	_prism(ring, g - 0.6, g + 12.5, MPW_BRICK, Color(0, 0, 0, 0), M_STONE, M_STONE)
	_hip(0.0, 0.0, 11.3, 6.9, g + 12.5, 4.5, MPW_TILE)
	for side: Array in [[11.0, 6.6, _b, _a], [11.0, -6.6, -_b, _a], [6.6, 11.0, _a, _b], [6.6, -11.0, -_a, _b]]:
		var half: float = side[0]
		var at: float = side[1]
		var out: Vector2 = side[2]
		var along: Vector2 = side[3]
		var base := _o + out * absf(at)
		var cols := floori(half * 2.0 / 3.2)
		var t0 := -cols * 1.6
		for k in cols + 1:
			var s := t0 + 3.2 * k
			var p := base + out * 0.03 + along * s
			_wall(p - along * 0.6, p + along * 0.6, g + 0.4, g + 12.3, out, Color("#a8a29a"))
		_mode = M_GLASS
		for k in cols:
			var s := t0 + 3.2 * k + 1.6
			var p := base + out * 0.06 + along * s
			for sill: float in [1.0, 4.3, 7.6, 10.4]:
				_wall(p - along * 0.5, p + along * 0.5, g + sill, g + sill + 1.6, out, Color("#4a3a32"))
		_mode = M_STONE
	for s: float in [-6.0, 6.0]:
		_lbox(s, 1.5, 0.45, 0.45, g + 14.0, g + 17.8, MPW_BRICK, M_STONE, MPW_BAND)
	_collide(ring)


## The gatehouse at the gate: brick, a dark metal gable, three stepped pinnacles with tile caps.
func _mpw_gatehouse() -> void:
	var r := MPW_GATEHOUSE
	_o = Vector2.ZERO
	_a = Vector2.RIGHT
	_b = Vector2.DOWN
	var ring := PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
	_g = _ground_under(ring)
	var g := _g
	var cz := r.get_center().y
	_prism(ring, g - 0.6, g + 3.5, MPW_BRICK, Color(0, 0, 0, 0), M_STONE, M_STONE)
	_gable(r.end.x, r.position.x, cz, r.size.y * 0.5, g + 3.5, 3.0, MPW_BRICK, MPW_ROOF_DARK)
	for p: Vector2 in [Vector2(r.position.x + 0.3, cz), Vector2(r.end.x - 0.3, cz), Vector2(r.get_center().x, r.position.y + 0.3)]:
		_pinnacle(p.x, p.y, 0.55, g + 3.0, 4.5, MPW_BRICK)
	_collide(ring)


## The KASA (ticket) pavilion in the yard: brick, a grey metal gable, three blind arches round
## the door on its yard (north) end.
func _mpw_kasa() -> void:
	var r := MPW_KASA
	_o = Vector2.ZERO
	_a = Vector2.DOWN
	_b = Vector2.RIGHT
	var ring := PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
	_g = _ground_under(ring)
	var g := _g
	var cx := r.get_center().x
	_prism(ring, g - 0.6, g + 3.2, MPW_BRICK, Color(0, 0, 0, 0), M_STONE, M_STONE)
	_gable(r.position.y, r.end.y, cx, r.size.x * 0.5, g + 3.2, 2.3, MPW_BRICK, Color("#7e8790"))
	for s: float in [-2.2, 0.0, 2.2]:
		_arch_panel(Vector2(cx + s, r.position.y), Vector2.RIGHT, Vector2.UP, 0.75, g + 0.2, g + 2.4,
				MPW_CREAM if s != 0.0 else MPW_CREAM.darkened(0.05), 0.04, M_STONE)
	_arch_panel(Vector2(cx, r.position.y), Vector2.RIGHT, Vector2.UP, 0.55, g + 0.0, g + 2.0, MIROWSKA_DOOR, 0.08, M_GLASS)
	_collide(ring)


## The brick fence on Przyokopowa: a low wall with a cream coping, pinnacled posts every 6.5 m,
## black railings; the black steel gate north of the museum and the line north of the gatehouse.
func _mpw_fence() -> void:
	_o = Vector2.ZERO
	_a = Vector2.RIGHT
	_b = Vector2.DOWN
	var west := func(z: float) -> Vector2:
		return Vector2(MPW_O.x - 3.0 + (z - MPW_O.y) * MPW_B.x, z)
	for run: Array in [[155.0, 235.0], [114.0, 142.0]]:
		var p0: Vector2 = west.call(run[0])
		var p1: Vector2 = west.call(run[1])
		_g = _ground_under(PackedVector2Array([p0, p1]))
		var g := _g
		var d := (p1 - p0).normalized()
		var n := Vector2(-d.y, d.x)
		var band := PackedVector2Array([p0 - n * 0.2, p1 - n * 0.2, p1 + n * 0.2, p0 + n * 0.2])
		_prism(band, g - 0.4, g + 1.2, MPW_BRICK, MPW_CREAM, M_STONE, M_STONE)
		var length := p0.distance_to(p1)
		var posts := ceili(length / 6.5)
		for k in posts + 1:
			var p := p0 + d * (length * k / posts)
			_prism(_square(p, 0.25), g - 0.4, g + 2.0, MPW_BRICK, Color(0, 0, 0, 0), M_STONE, M_STONE)
			_pyramid(_square(p, 0.3), g + 2.0, g + 2.5, MPW_BRICK.darkened(0.08))
		_beam(Vector3(p0.x, g + 2.35, p0.y), Vector3(p1.x, g + 2.35, p1.y), 0.08, MPW_STEEL)
		var bars := floori(length / 1.6)
		for k in range(1, bars):
			var p := p0 + d * (length * k / bars)
			for side: float in [-1.0, 1.0]:
				_wall(p - d * 0.03, p + d * 0.03, g + 1.2, g + 2.35, n * side, MPW_STEEL)
		_collide(PackedVector2Array([p0, p1]))
	# the gate between the two runs, on its brick posts
	var q0: Vector2 = west.call(148.0)
	var q1: Vector2 = west.call(155.0)
	_g = _ground_under(PackedVector2Array([q0, q1]))
	var gg := _g
	for p: Vector2 in [q0, q1]:
		_prism(_square(p, 0.35), gg - 0.4, gg + 3.5, MPW_BRICK, Color(0, 0, 0, 0), M_STONE, M_STONE)
		_pyramid(_square(p, 0.42), gg + 3.5, gg + 4.1, MPW_BRICK.darkened(0.08))
	var e := (q1 - q0).normalized()
	var m := Vector2(-e.y, e.x)
	_prism(PackedVector2Array([q0 + e * 0.35 - m * 0.08, q1 - e * 0.35 - m * 0.08, q1 - e * 0.35 + m * 0.08, q0 + e * 0.35 + m * 0.08]),
			gg, gg + 2.5, Color("#313133"), Color("#313133"), M_STONE, M_STONE)


## The Tobruk (Ringstand 58c) in the park: a low round concrete shell with its gun opening.
func _mpw_tobruk() -> void:
	_g = _ground_under(_circle(MPW_TOBRUK, 1.8, 8))
	var g := _g
	_frustum(_circle(MPW_TOBRUK, 1.8, 8), g - 0.2, _circle(MPW_TOBRUK, 1.0, 8), g + 0.7, Color("#8d8b84"), Color("#8d8b84"))
	_prism(_circle(MPW_TOBRUK, 0.45, 8), g + 0.7, g + 0.72, Color("#2a2a28"), Color("#2a2a28"), M_STONE, M_STONE)


## The Wall of Remembrance (Mur Pamięci) in Freedom Park: a gently curved black granite wall,
## 4 m high and about 120 m long, the names of the fallen on it; the bell "Monter" in its recess.
func _mpw_wall_of_remembrance() -> void:
	var band := _mpw_wall_band(0.3)
	_g = _ground_under(band)
	var g := _g
	_prism(band, g - 0.5, g + 4.0, MPW_GRANITE, MPW_GRANITE.lightened(0.1), M_STONE, M_STONE)
	_collide(band)
	# the recess on the museum (west) side and the bell in it
	var p2: Vector2 = MPW_WALL[2]
	var p3: Vector2 = MPW_WALL[3]
	var d := (p3 - p2).normalized()
	var n := Vector2(-d.y, d.x)
	if n.x > 0.0:
		n = -n
	var c := p2 + d * (MPW_BELL - p2).dot(d)
	_mode = M_GLASS
	_wall(c + n * 0.33 - d * 0.9, c + n * 0.33 + d * 0.9, g + 1.1, g + 3.3, n, Color("#141516"))
	_mode = M_STONE
	var b := c + n * 0.75
	_frustum(_circle(b, 0.22, 8), g + 2.35, _circle(b, 0.42, 8), g + 1.45, Color("#4a3f36"), Color("#4a3f36"))
	_prism(_circle(b, 0.1, 6), g + 2.35, g + 3.0, MPW_STEEL, Color(0, 0, 0, 0), M_STONE, M_STONE)


# --- Wola's "19. Dzielnica": the Kolejowa estate, Asbud's towers, the old drug works' building site ---

## The building site's frame: u along Kasprzaka (east), v into the plot (south).
const D19_O := Vector2(-3089.0, 552.0)
const D19_A := Vector2(0.9856, -0.1705)
const D19_B := Vector2(0.1705, 0.9856)
## The drug works' plot (OpenStreetMap's `construction` outline, simplified) and the strip south of
## it where the estate's last stage stands as frames (to the diagonal street's kerb).
const NOHO_PLOT := [Vector2(-3089.0, 552.0), Vector2(-2904.0, 520.0), Vector2(-2878.0, 650.0), Vector2(-2924.0, 665.0),
		Vector2(-2983.0, 684.0), Vector2(-3026.0, 719.0), Vector2(-3062.0, 726.0)]
const NOHO_STRIP := [Vector2(-2880.0, 653.0), Vector2(-2873.0, 694.0), Vector2(-2990.0, 744.0), Vector2(-3024.0, 723.0),
		Vector2(-2983.0, 688.0), Vector2(-2944.0, 676.0), Vector2(-2924.0, 669.0)]
## Gates in the hoarding: [ring (0 plot, 1 strip), edge index, from, to] in metres along the edge.
const NOHO_GATES := [[0, 0, 92.0, 104.0], [0, 1, 60.0, 70.0], [1, 0, 16.0, 24.0]]
## Frames: [u0, u1, v0, v1, floors, glazed floors, cascade floors, slab overhang].
const NOHO_FRAMES := [
	# F's Kasprzaka photos (2026-10-26): both blocks topped out at 11 storeys, the cascade's stepped
	# terraces on top, windows in, wrapped in scaffolding with red and white boards.
	[150.0, 182.0, 22.0, 118.0, 11, 10, 3, 0.0, true],   # the long block on the east street
	[70.0, 138.0, 9.0, 27.0, 11, 10, 3, 0.0, true],      # the block on Kasprzaka, its cores ahead
	[70.0, 120.0, 161.0, 187.0, 8, 3, 0, 1.4],    # the estate's last stage (Street View): balconies
	[136.0, 180.0, 149.0, 172.0, 8, 3, 0, 1.4],
]
## The Kasprzaka block's two cores, rising past its floors: [u, v, half size, floors].
const NOHO_CORES := [[86.0, 18.0, 3.2, 12], [122.0, 18.0, 3.2, 12]]
## Cranes: [u, v, mast height, jib angle (deg, from +u), jib length, counter-jib length, colour].
const NOHO_CRANES := [[143.0, 72.0, 46.0, 200.0, 46.0, 12.0, "#4f8a3c"], [104.0, 38.0, 42.0, 110.0, 40.0, 11.0, "#c8322e"],
		[127.0, 167.0, 38.0, 330.0, 36.0, 10.0, "#d9d6cf"]]
## The yard: pallet blocks [u, v, half u, half v, height, colour].
const NOHO_STACKS := [
	[66.0, 58.0, 3.0, 2.2, 1.9, "#eef0f1"], [74.0, 58.0, 3.0, 2.2, 2.3, "#eef0f1"], [82.0, 58.0, 3.0, 2.2, 1.6, "#e9a3ae"],
	[90.0, 58.0, 3.0, 2.2, 2.2, "#eef0f1"], [66.0, 66.0, 3.0, 2.2, 2.4, "#eef0f1"], [74.0, 66.0, 3.0, 2.2, 1.7, "#e48a3c"],
	[82.0, 66.0, 3.0, 2.2, 2.1, "#eef0f1"], [90.0, 66.0, 3.0, 2.2, 1.8, "#eef0f1"],
	[104.0, 78.0, 2.6, 2.0, 1.6, "#7cc0ea"], [110.0, 78.0, 2.6, 2.0, 2.0, "#7cc0ea"], [116.0, 78.0, 2.6, 2.0, 1.4, "#7cc0ea"],
	[104.0, 85.0, 2.6, 2.0, 1.2, "#7cc0ea"], [110.0, 85.0, 2.6, 2.0, 1.8, "#7cc0ea"],
	[128.0, 52.0, 2.4, 1.6, 1.5, "#a9a6a0"], [128.0, 57.0, 2.4, 1.6, 1.1, "#a9a6a0"], [128.0, 62.0, 2.4, 1.6, 1.4, "#e8d8a8"],
	[96.0, 96.0, 3.5, 1.2, 0.6, "#5f6266"], [96.0, 100.0, 3.5, 1.2, 0.9, "#8a6a4c"],
	[140.0, 108.0, 1.6, 1.6, 2.2, "#eef0f1"], [144.0, 103.0, 1.6, 1.6, 1.7, "#7cc0ea"],
]
## Sand and spoil heaps: [u, v, half u, half v, height].
const NOHO_HEAPS := [[40.0, 128.0, 9.0, 6.0, 3.6], [62.0, 138.0, 6.0, 5.0, 2.6], [22.0, 104.0, 5.0, 4.0, 2.0]]
const NOHO_SAND := Color("#c9b083")
const NOHO_CONCRETE := Color("#b8b5ae")
const NOHO_SLAB_EDGE := Color("#a9a69f")
const NOHO_GLASS := Color("#3e5560")
const NOHO_RAIL := Color("#d8c23a")      # the yellow edge barriers and their tags
const NOHO_HOARD := Color("#454c53")     # the navy boards with the name
const NOHO_FENCE := Color("#8e9497")     # galvanised mesh panels elsewhere
const NOHO_CABIN := Color("#eceeef")
const NOHO_CABIN_RED := Color("#c8322e")
const NOHO_FLOOR := 3.2                  # storey height of the frames
const NOHO_BAY := 8.0                    # column spacing round a frame's edge
const NOHO_CAR_COLS := ["#e9ebed", "#2b2d31", "#8e9499", "#3b5f8f", "#a33a32", "#c9ccd0", "#4b4f55"]

## The estate's ground (spec dzielnica19.md): the zone in which the map's own buildings and LoD2 give
## way to site `d19`. It chooses no parts: D19_HOUSES does. Every listed part's middle lies in one of
## the two rings; the east edge stops short of 5619, the pavilion on the green, which stays the map's.
const D19_ESTATE := [Vector2(-3082.0, 775.0), Vector2(-2995.0, 770.0), Vector2(-2870.0, 714.0), Vector2(-2805.0, 690.0),
		Vector2(-2790.0, 705.0), Vector2(-2770.0, 760.0), Vector2(-2768.5, 800.0), Vector2(-2768.5, 858.0),
		Vector2(-2830.0, 876.0), Vector2(-2868.0, 890.0), Vector2(-2896.0, 896.0), Vector2(-2908.0, 891.0),
		Vector2(-3000.0, 915.0), Vector2(-3045.0, 905.0), Vector2(-3045.0, 830.0), Vector2(-3085.0, 815.0)]
## The same ground cut in two along the estate's middle street: the west houses (site `d19`: H05, H06,
## H07, H10, H11) and the east ones (site `d19_east`).
const D19_EAST_HOUSES := ["H03", "H04", "H08", "H12"]
const D19_WEST_RING := [Vector2(-3082.0, 775.0), Vector2(-2995.0, 770.0), Vector2(-2879.0, 718.0), Vector2(-2879.0, 740.0),
		Vector2(-2864.0, 745.0), Vector2(-2864.0, 822.0), Vector2(-2847.0, 840.0), Vector2(-2847.0, 881.0),
		Vector2(-2868.0, 890.0), Vector2(-2896.0, 896.0), Vector2(-2908.0, 891.0), Vector2(-3000.0, 915.0),
		Vector2(-3045.0, 905.0), Vector2(-3045.0, 830.0), Vector2(-3085.0, 815.0)]
const D19_EAST_RING := [Vector2(-2879.0, 718.0), Vector2(-2870.0, 714.0), Vector2(-2805.0, 690.0), Vector2(-2790.0, 705.0),
		Vector2(-2770.0, 760.0), Vector2(-2768.5, 800.0), Vector2(-2768.5, 858.0), Vector2(-2830.0, 876.0),
		Vector2(-2847.0, 881.0), Vector2(-2847.0, 840.0), Vector2(-2864.0, 822.0), Vector2(-2864.0, 745.0),
		Vector2(-2879.0, 740.0)]
## Its second ring, round house H03 (the podium's outline, 1 m out). It touches ASBUD_ZONE's south
## edge, but no part's middle lies in both, so neither site builds the other's.
const D19_ESTATE_NE := [Vector2(-2796.5, 669.5), Vector2(-2751.0, 652.6), Vector2(-2734.6, 647.0), Vector2(-2729.5, 660.5),
		Vector2(-2722.0, 682.0), Vector2(-2740.0, 692.0), Vector2(-2782.0, 707.0), Vector2(-2795.0, 673.5)]
## The estate as houses (docs/areas/d19-noho-survey.md section 3, tools/d19_footprints.py): the mapped
## parts of each, podiums included, as [index in centrum.json's `buildings`, first point, height].
## The index names the part for people and tools. The game finds it by first point and height: the
## streamed city reads its sites from index.json's `site_parts`, a shorter list with other indices.
## `python3 -I tools/d19_footprints.py --check` compares this table with the map.
const D19_HOUSES := {
	# Kolejowa 49A "B", the north-east corner
	"H03": [
		[11973, Vector2(-2728.0, 668.9), 20.8], [11974, Vector2(-2752.7, 695.2), 20.8], [11975, Vector2(-2729.4, 669.4), 24.1],
		[11976, Vector2(-2722.4, 684.4), 34.0], [11977, Vector2(-2756.2, 694.8), 24.1], [11978, Vector2(-2734.0, 652.0), 4.3],
	],
	# 11981 and 11982 are its two 6 m2 door canopies (`roof`)
	"H04": [
		[11979, Vector2(-2835.9, 723.3), 24.1], [11980, Vector2(-2870.8, 728.6), 27.4], [11981, Vector2(-2811.6, 698.0), 4.3],
		[11982, Vector2(-2876.4, 719.8), 4.3], [11983, Vector2(-2812.0, 696.9), 4.3], [12860, Vector2(-2842.3, 709.0), 27.4],
	],
	"H05": [
		[11971, Vector2(-3051.1, 802.2), 4.3], [11972, Vector2(-3049.9, 803.9), 4.3], [11996, Vector2(-3021.8, 802.0), 20.8],
		[11997, Vector2(-3019.5, 802.2), 27.4], [11998, Vector2(-3061.3, 788.7), 7.6], [11999, Vector2(-3057.2, 794.5), 14.2],
		[12000, Vector2(-3050.2, 824.0), 34.0],
	],
	"H06": [
		[11984, Vector2(-2960.9, 769.3), 27.4], [11985, Vector2(-2948.6, 749.5), 4.3],
	],
	"H07": [
		[12021, Vector2(-2914.0, 780.5), 24.1], [12022, Vector2(-2925.9, 801.8), 20.8], [12023, Vector2(-2922.7, 810.7), 24.1],
		[12024, Vector2(-2922.7, 810.7), 34.0], [12025, Vector2(-2937.5, 790.2), 4.3],
	],
	"H08": [
		[12016, Vector2(-2854.1, 766.0), 27.4], [12017, Vector2(-2836.5, 752.8), 27.4], [12018, Vector2(-2842.2, 754.8), 27.4],
		[12019, Vector2(-2853.1, 768.8), 27.4], [12020, Vector2(-2851.3, 773.9), 27.4], [12026, Vector2(-2833.6, 777.1), 24.1],
		[12027, Vector2(-2836.4, 769.2), 17.5], [12028, Vector2(-2805.9, 758.4), 17.5], [12029, Vector2(-2785.3, 770.0), 24.1],
		[12030, Vector2(-2782.8, 778.0), 14.2], [12031, Vector2(-2816.8, 790.1), 17.5], [12032, Vector2(-2841.6, 754.6), 4.3],
	],
	# without its south wing, 11992 and 12863: site `kolejowa43`
	"H10": [
		[8801, Vector2(-2962.3, 887.9), 4.3], [11986, Vector2(-2986.6, 909.6), 17.5], [11987, Vector2(-2981.4, 894.3), 24.1],
		[11988, Vector2(-3019.6, 839.9), 17.5], [11989, Vector2(-2968.6, 821.8), 27.4], [11990, Vector2(-2972.6, 840.3), 27.4],
		[11991, Vector2(-2965.8, 838.5), 17.5], [11993, Vector2(-2950.2, 872.7), 20.8], [11994, Vector2(-2962.3, 887.9), 24.1],
		[11995, Vector2(-2938.2, 906.2), 4.3], [12004, Vector2(-2972.4, 840.9), 30.7], [12861, Vector2(-3018.4, 869.6), 27.4],
		[12862, Vector2(-2952.1, 867.4), 27.4],
	],
	# Kolejowa 45
	"H11": [
		[12015, Vector2(-2869.8, 885.4), 20.8], [12040, Vector2(-2886.9, 891.5), 24.1], [12041, Vector2(-2884.2, 844.8), 24.1],
		[12042, Vector2(-2878.4, 861.2), 27.4], [12043, Vector2(-2927.1, 845.3), 4.3],
	],
	# Kolejowa 49A "Miau Grau"
	"H12": [
		[12033, Vector2(-2783.4, 854.8), 34.0], [12034, Vector2(-2772.4, 841.4), 34.0], [12035, Vector2(-2808.9, 863.5), 17.5],
		[12036, Vector2(-2795.5, 823.0), 24.1], [12037, Vector2(-2775.0, 835.4), 17.5], [12038, Vector2(-2823.5, 822.9), 24.1],
		[12039, Vector2(-2781.9, 818.8), 4.3],
	],
}
## Each house's look in `_d19_block`: 1 the dark grid over bronze glass with white ends, 0 cream with
## rust frames. Street View and 3D Tiles files are in refs/d19_estate/ (not in the repo).
const D19_LOOKS := {
	"H03": 0,  # look unverified (F's photos): 3D Tiles h225 shows pale walls with punched windows
	"H04": 0,  # look unverified (F's photos)
	"H05": 0,  # look unverified (F's photos): Street View ViFpZ3fE (2026-06) shows pale brick and wide glazed bays, no rust
	# Neither look: Street View ViFpZ3fE (2026-06) shows dark slate, white windows and stepped white
	# balconies. Today's look stays until the house gets its own.
	"H06": 0,
	"H07": 0,  # look unverified (F's photos): 3D Tiles h000 shows pale walls with punched windows
	# Street View AJnMKCfl (2026-06), across the green: dark floor bands and piers over glass (trees hide most of it).
	"H08": 1,
	# look unverified (F's photos) but for the west front: Street View p5BmMwKT (2026-06) shows pale stone with deep loggias, no rust
	"H10": 0,
	# Street View qeBoQ9rr (2026-06), the east front: beige walls, punched windows, rust-brown folding
	# shutters. The old coordinate rule gave its two east blocks (12041, 12042) the dark grid.
	"H11": 0,
	# Street View AJnMKCfl (2026-06): dark floor bands and piers over glass, a blank pale end wall.
	"H12": 1,
}
## Kolejowa 43 (spec kolejowa43.md): southern wing of 19. Dzielnica (OSM parts 11992 and 12863).
const K43_ZONE := [Vector2(-2980.4, 925.2), Vector2(-2936.3, 909.5), Vector2(-2942.2, 893.2), Vector2(-2990.5, 910.4)]
const K43_ORIGIN := Vector2(-2980.0, 924.4)
const K43_AXIS := Vector2(0.9419, -0.3359)
## Colours sampled from Street View UM8SUyhcWyXsxlCE0cUgzQ_h301.jpg and 5o4lZ4wEpQunFAyl4-Up2w_h003.jpg
## (round 2, build/kolejowa43/photo_inventory2.md): cream stone face, loggia reveals a slightly
## darker warm stone (not honey-tan), pale grey frames, clear glass balustrades over dark glazing.
const K43_STONE := Color("#dfdcd2")
const K43_REVEAL := Color("#c6baa5")
const K43_FRAME := Color("#d3d6d4")
const K43_RAIL := Color("#b7c2be")
const K43_GLASS := Color("#44524f")
## The loggias' floor-to-ceiling glass: lighter than the shop and courtyard panes, it carries the sky.
const K43_LOGGIA_GLASS := Color("#8a9998")
## Loggia opening in the lattice: one 3.2 m module leaves 0.48 m stone piers; 2.5 m of the 3.02 m storey.
const K43_LOGGIA_HW := 1.36
const K43_LOGGIA_H := 2.55
const K43_TERRACE := Color("#6b6258")
const K43_GREEN_SIGN := Color("#3c6e54")
const D19_CREAM := Color("#dfcdb0")
const D19_RUST := Color("#94573a")
const D19_PANE := Color("#2c343b")
const D19_BRONZE := Color("#7b6450")
const D19_CHARCOAL := Color("#3f4245")
const D19_WHITE := Color("#eceae4")
const D19_ROOF := Color("#b9b7b1")
const D19_GARDEN := Color("#7f9b58")
const D19_SHOP := Color("#2f383f")
## Asbud's quarter by the towers (spec dzielnica19.md): everything mapped inside is rebuilt.
const ASBUD_ZONE := [Vector2(-2882.0, 528.0), Vector2(-2776.0, 526.0), Vector2(-2770.0, 560.0), Vector2(-2738.0, 617.0),
		Vector2(-2740.0, 656.0), Vector2(-2808.0, 656.0), Vector2(-2870.0, 640.0), Vector2(-2884.0, 600.0)]
const ASBUD_GLASS := Color("#2f4d6c")
const ASBUD_GOLD := Color("#c9a24c")
const ASBUD_ORANGE := Color("#d5562a")
const ASBUD_STONE := Color("#e4e1da")
const ASBUD_SIGN := Color(0.35, 1.0, 0.45)
## The pattern of the estate's punched windows (building.gdshader S_PUNCHED): one every 3.2 m along
## the front, 2.95 m storeys, the pane from 0.3 to 0.775 of the storey.
const D19_BAY := 3.2
const D19_STOREY := 2.95


func _d19_frame_set() -> void:
	_o = D19_O
	_a = D19_A
	_b = D19_B


## The ground under a spot of the building site's frame (the plot is not flat: the laser scan's
## ground rises a few metres in its middle, so each piece stands on its own spot).
func _gy(u: float, v: float) -> float:
	var p := D19_O + D19_A * u + D19_B * v
	return map.terrain_height(p.x, p.y)


## The lowest ground under a rectangle of the frame (its corners and middle).
func _gy_rect(u0: float, u1: float, v0: float, v1: float) -> float:
	var g := _gy((u0 + u1) * 0.5, (v0 + v1) * 0.5)
	for u: float in [u0, u1]:
		for v: float in [v0, v1]:
			g = minf(g, _gy(u, v))
	return g


func _find_dzielnica19() -> void:
	var plot := PackedVector2Array(NOHO_PLOT)
	var strip := PackedVector2Array(NOHO_STRIP)
	_add_site("noho", [plot, strip])
	# The laser scan's self-sown trees on the cleared plot stay out of the yard and the frames.
	for r: PackedVector2Array in [plot, strip]:
		tree_free.append([r, 0.0, _box_of([r])])
	# The estate is two sites (its west and east houses), so that a street view draws only its own half.
	var west: Array = []
	var east: Array = []
	for p: Array in _d19_parts():
		(east if D19_EAST_HOUSES.has(p[4]) else west).append(p)
	if not west.is_empty():
		_add_site("d19", [PackedVector2Array(D19_WEST_RING)])
		if not sites.is_empty() and sites[-1]["key"] == "d19":
			sites[-1]["parts"] = west
			sites[-1]["builder"] = &"_build_d19_west"
	if not east.is_empty():
		_add_site("d19_east", [PackedVector2Array(D19_EAST_RING), PackedVector2Array(D19_ESTATE_NE)])
		if not sites.is_empty() and sites[-1]["key"] == "d19_east":
			sites[-1]["parts"] = east
			sites[-1]["builder"] = &"_build_d19_east"
			sites[-1]["quiet"] = true  # the estate's card is d19's
	var zone := PackedVector2Array(ASBUD_ZONE)
	var parts: Array = []
	for bld in data["buildings"]:
		var q := _pts(bld["p"])
		if q.size() < 3:
			continue
		var c := _centre(q)
		if not _box_of([zone]).has_point(c) or not Geometry2D.is_point_in_polygon(c, zone):
			continue
		parts.append([q, float(bld["h"]), float(bld["mh"]), str(bld["kind"])])
	if parts.is_empty():
		return
	_add_site("asbud", [zone])
	if not sites.is_empty() and sites[-1]["key"] == "asbud":
		sites[-1]["parts"] = parts


## A mapped part's key in D19_HOUSES: its first point and height in decimetres (the map's own step).
func _d19_part_key(p: Vector2, h: float) -> Vector3i:
	return Vector3i(roundi(p.x * 10.0), roundi(p.y * 10.0), roundi(h * 10.0))


## The estate's mapped parts, in the map's order: [outline, height, bottom, kind, house].
## Empty where the map has none of them (the prebuilt index drops `site_parts`).
func _d19_parts() -> Array:
	var house_of := {}
	for house: String in D19_HOUSES:
		for e: Array in D19_HOUSES[house]:
			house_of[_d19_part_key(e[1], float(e[2]))] = house
	var k43_zone := PackedVector2Array(K43_ZONE)
	var parts: Array = []
	for bld in data["buildings"]:
		var q := _pts(bld["p"])
		if q.size() < 3:
			continue
		var house: String = house_of.get(_d19_part_key(q[0], float(bld["h"])), "")
		if house == "" or Geometry2D.is_point_in_polygon(_centre(q), k43_zone):
			continue
		parts.append([q, float(bld["h"]), float(bld["mh"]), str(bld["kind"]), house])
	if not parts.is_empty() and parts.size() != house_of.size():
		push_error("d19: %d of D19_HOUSES' %d parts are in the map (tools/d19_footprints.py --check; bake_sectors.py SITE_AREAS)"
				% [parts.size(), house_of.size()])
	return parts


func _find_kolejowa43() -> void:
	_add_site("kolejowa43", [PackedVector2Array(K43_ZONE)])


## Kolejowa 43 (spec kolejowa43.md): 8-storey southern wing of 19. Dzielnica (pilot house).
## Recessed ground retail base (proud of estate podium 11995), 7 upper loggia floors with staggered
## double-wide bays, Floor-7 open terrace notch, raised west attic parapet (cap 12863), blank
## panelled east wall, and plain north courtyard panes.
func _build_kolejowa43(_site: Dictionary) -> void:
	_o = K43_ORIGIN
	_a = K43_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	_mode = M_STONE
	# Outer trapezoid offset +0.12 m on S, E and N to clear shared d19 podium 11995 cleanly.
	var outer := kit_ccw(_lpoly([[0.0, 0.12], [45.67, 0.12], [45.67, -16.28], [-4.44, -16.28]]))
	_g = _ground_under(outer)
	var g := _g
	var y_shop := g + 4.35
	var y_fl6 := g + 22.48
	var y_deck := g + 25.56
	var y_east_top := g + 26.20
	var y_west_top := g + 27.40
	# Ground floor core matching Street View and clearing podium 11995 (+0.12 m to +0.75 m proud):
	#   - East 6 bays (u = 26.35..45.67): deep cantilevered arcade (shop wall at v = -2.40)
	#   - West-central (u = 3.20..26.35): flush piers at v = +0.08 with 2 recessed lobby niches
	#   - SW corner & SW face: cantilevered arcade (recessed 2.30 m parallel to SW edge)
	var core := kit_ccw(_lpoly([
		[2.50, 0.08], [13.80, 0.08], [13.80, -1.45], [15.80, -1.45], [15.80, 0.08],
		[20.10, 0.08], [20.10, -1.05], [22.20, -1.05], [22.20, 0.08], [26.35, 0.08],
		[26.35, -2.40], [45.67, -2.40], [45.67, -16.28], [-1.94, -16.28],
	]))
	_prism(core, g - 0.4, y_shop, K43_STONE.darkened(0.06), Color.TRANSPARENT, M_STONE)
	# Overhang soffits at y_shop closing the cantilevered east arcade, SW arcade, and lobby niches.
	_soffit(kit_ccw(_lpoly([[26.35, 0.12], [45.67, 0.12], [45.67, -2.40], [26.35, -2.40]])),
			y_shop, K43_STONE.darkened(0.22))
	_soffit(kit_ccw(_lpoly([[0.0, 0.12], [2.50, 0.12], [-1.94, -16.28], [-4.44, -16.28]])),
			y_shop, K43_STONE.darkened(0.22))
	_soffit(kit_ccw(_lpoly([[13.80, 0.12], [15.80, 0.12], [15.80, -1.45], [13.80, -1.45]])),
			y_shop, K43_STONE.darkened(0.22))
	_soffit(kit_ccw(_lpoly([[20.10, 0.12], [22.20, 0.12], [22.20, -1.05], [20.10, -1.05]])),
			y_shop, K43_STONE.darkened(0.22))
	# Floors 1..6 full trapezoid, plus Floor-7 terrace deck in the central 2-bay notch.
	_prism(outer, y_shop, y_fl6, K43_STONE, Color.TRANSPARENT, M_STONE)
	var notch_deck := kit_ccw(_lpoly([[19.96, 0.12], [26.35, 0.12], [26.35, -3.50], [19.96, -3.50]]))
	_cap(notch_deck, y_fl6, K43_TERRACE)
	# Floor 7 notched polygon (steps back 3.62 m at u = 19.96..26.35).
	var fl7 := kit_ccw(_lpoly([[0.0, 0.12], [19.96, 0.12], [19.96, -3.50], [26.35, -3.50],
			[26.35, 0.12], [45.67, 0.12], [45.67, -16.28], [-4.44, -16.28]]))
	_prism(fl7, y_fl6, y_deck, K43_STONE, Color.TRANSPARENT, M_STONE)
	# West roof deck (dark membrane) and raised stone parapet (cap 12863: 25.56..27.40 m).
	var west_outer := kit_ccw(_lpoly([[0.0, 0.12], [19.96, 0.12], [19.96, -16.28], [-4.44, -16.28]]))
	var west_inner := kit_ccw(_lpoly([[0.42, -0.43], [19.41, -0.43], [19.41, -15.73], [-3.72, -15.73]]))
	_cap(west_inner, y_deck, PAL_ROOF_GREY)
	_prism(west_outer, y_deck, y_west_top, K43_STONE, Color.TRANSPARENT, M_STONE)
	for i in west_inner.size():
		var a := west_inner[i]
		var b := west_inner[(i + 1) % west_inner.size()]
		_wall(a, b, y_deck, y_west_top, -_out(west_inner, a, b), K43_STONE.darkened(0.24))
	_strip(west_inner, west_outer, y_west_top, PAL_PALE_CONCRETE)
	# East roof deck and lower parapet (25.56..26.20 m), meeting the west dividing parapet cleanly.
	var east_outer := kit_ccw(_lpoly([[19.99, -3.50], [26.35, -3.50], [26.35, 0.12],
			[45.67, 0.12], [45.67, -16.28], [19.99, -16.28]]))
	var east_inner := kit_ccw(_lpoly([[19.99, -3.95], [26.80, -3.95], [26.80, -0.33],
			[45.22, -0.33], [45.22, -15.83], [19.99, -15.83]]))
	_cap(east_inner, y_deck, PAL_ROOF_GRAVEL)
	for i in east_outer.size():
		var j := (i + 1) % east_outer.size()
		var a := east_outer[i]
		var b := east_outer[j]
		if absf(_local(a).x - 19.99) < 0.05 and absf(_local(b).x - 19.99) < 0.05:
			continue
		_wall(a, b, y_deck, y_east_top, _out(east_outer, a, b), K43_STONE)
		_wall(east_inner[i], east_inner[j], y_deck, y_east_top, -_out(east_inner, east_inner[i], east_inner[j]),
				K43_STONE.darkened(0.24))
		var ia := east_inner[i]
		var ib := east_inner[j]
		_quad(Vector3(ia.x, y_east_top, ia.y), Vector3(ib.x, y_east_top, ib.y),
				Vector3(b.x, y_east_top, b.y), Vector3(a.x, y_east_top, a.y), Vector3.UP, PAL_PALE_CONCRETE)
	# Roof plant enclosures counted on kolejowa43_top.png.
	_lbox(7.2, -8.6, 3.2, 1.8, y_deck, y_deck + 1.7, PAL_GREY_STONE, M_STONE, PAL_ROOF_DARK)
	_lbox(14.2, -10.0, 2.0, 1.5, y_deck, y_deck + 1.4, PAL_GREY_STONE, M_STONE, PAL_ROOF_DARK)
	_lbox(1.8, -11.4, 1.5, 1.1, y_deck, y_deck + 1.1, PAL_GREY_STONE, M_STONE, PAL_ROOF_PALE)
	_lbox(29.0, -10.4, 4.2, 2.1, y_deck, y_deck + 1.8, PAL_GREY_STONE, M_STONE, PAL_ROOF_DARK)
	_lbox(38.0, -10.6, 1.2, 0.9, y_deck, y_deck + 1.0, PAL_GREY_STONE, M_STONE, PAL_ROOF_PALE)
	_lbox(41.8, -12.4, 1.1, 0.8, y_deck, y_deck + 0.9, PAL_GREY_STONE, M_STONE, PAL_ROOF_PALE)
	_collide(outer)
	_k43_south_front(g, y_shop, y_fl6)
	_k43_west_front(g, y_shop)
	_k43_east_and_north(g, y_shop, y_east_top)
	_mode = M_STONE


## South frontage on ul. Kolejowa: 14 modules of staggered warm-lined loggias over recessed shops
## (flush piers on west-central bays with two lobby niches, deep cantilevered arcade on east 6 bays).
func _k43_south_front(g: float, y_shop: float, y_fl6: float) -> void:
	_o = K43_ORIGIN
	_a = K43_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	var p_sw := _w(0.0, 0.12)
	var p_se := _w(45.67, 0.12)
	kit_front_out(p_sw, p_se, _b)
	kit_night("flats_warm", 27.4)
	kit_flat(6.4, true)  # Profile: flats_warm
	var mods := kit_rhythm(0.45, 45.22, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1])
	var merges := [[4, 12], [8], [3, 10], [12], [4], [6, 12], [3]]
	for fl in 7:
		var y := y_shop + fl * 3.02 + 0.05
		var row_merges: Array = merges[fl]
		var m := 0
		while m < 14:
			if fl == 6 and (m == 6 or m == 7):
				m += 1
				continue
			if m in row_merges:
				var cu := (mods[m] + mods[m + 1]) * 0.5
				kit_lattice_loggia(cu, y, K43_LOGGIA_H, K43_LOGGIA_HW + 1.6, K43_REVEAL, K43_FRAME, K43_RAIL, K43_LOGGIA_GLASS, 4, 0.3, 0.18)
				m += 2
			else:
				kit_lattice_loggia(mods[m], y, K43_LOGGIA_H, K43_LOGGIA_HW, K43_REVEAL, K43_FRAME, K43_RAIL, K43_LOGGIA_GLASS, 2, 0.3, 0.18)
				m += 1
	# Floor-7 middle terrace notch: flush glass rail at v = 0 and recessed glazed doors at v = -3.62.
	var rail_body := K43_RAIL.lerp(Color.WHITE, 0.22)
	_kquad(20.02, 26.29, y_fl6, y_fl6 + 1.05, -0.04, rail_body)
	_kquad(20.02, 26.29, y_fl6 + 0.98, y_fl6 + 1.05, -0.01, PAL_ALUMINIUM)
	kit_face(-3.62)
	kit_casement(21.55, y_fl6 + 0.08, 2.40, 0.96, K43_FRAME, K43_GLASS, Bars.MULLION, false)
	kit_casement(24.75, y_fl6 + 0.08, 2.40, 0.96, K43_FRAME, K43_GLASS, Bars.MULLION, false)
	# Ground floor west-central flush bays (u = 3.20..26.35, wall at local v = -0.04 = world v +0.08).
	kit_face(-0.04)
	kit_pier_slots([3.52, 6.84, 10.04, 13.45, 16.15, 19.75, 22.55, 26.05], g - 0.3, y_shop, 0.52, 0.14, K43_STONE, false)
	for m: int in [1, 2, 3, 5, 7]:
		var lit: bool = m in [1, 3, 5]
		var door: bool = m in [2, 5]
		kit_display_window(mods[m], g + 0.05, y_shop - 0.45, 1.16, PAL_DARK_STEEL, K43_GLASS, lit, door)
	# Parody salon fascia on west bay 1 (5o4lZ4w...h003.jpg).
	_kquad(mods[1] - 1.16, mods[1] + 1.16, y_shop - 1.05, y_shop - 0.50, 0.06, PAL_DARK_GRANITE)
	kit_face(0.10)
	kit_letters("STRZYŻ", mods[1], y_shop - 0.92, 0.30, Color("#f2efe6"), M_LAMP)
	# Two recessed residential entrance lobbies (u = 13.8..15.8 at v = -1.57, u = 20.1..22.2 at v = -1.17).
	kit_face(-1.57)
	kit_lobby(14.0, 15.6, 3.65, Color("#d4b483"), false)
	kit_face(-1.17)
	kit_lobby(20.3, 22.0, 3.65, Color("#d4b483"), false)
	# East 6-bay cantilevered shop arcade (u = 26.35..45.67, recessed shop wall at local v = -2.52).
	kit_face(-2.52)
	kit_pier_slots([28.88, 32.08, 35.28, 38.48, 41.68], g - 0.3, y_shop, 0.48, 0.38, K43_STONE.darkened(0.04), false)
	for m in range(8, 14):
		var lit := m in [8, 10, 12, 13]
		var door := m in [9, 11, 13]
		kit_display_window(mods[m], g + 0.05, y_shop - 0.45, 1.16, PAL_DARK_STEEL, K43_GLASS, lit, door)
	# Parody green veterinary sign in east arcade bay 12 (visible below soffit, UM8SUyhc...h301.jpg).
	_kquad(mods[12] - 1.16, mods[12] + 1.16, y_shop - 1.32, y_shop - 0.78, -2.42, K43_GREEN_SIGN)
	kit_face(-2.38)
	kit_letters("KOTERYNARZ", mods[12], y_shop - 1.18, 0.24, Color("#f2efe6"), M_LAMP)
	kit_face(0.0)


## Angled SW face (16.99 m): 5 staggered loggia modules x 7 floors over cantilevered ground arcade.
func _k43_west_front(g: float, y_shop: float) -> void:
	_o = K43_ORIGIN
	_a = K43_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	var p_nw := _w(-4.44, -16.28)
	var p_sw := _w(0.0, 0.12)
	# Explicit outward WSW normal (avoids kit_ccw vertex reversal flipping _out inward).
	var sw_out := (-16.40 * _a + 4.44 * _b).normalized()
	var fw := kit_front_out(p_nw, p_sw, sw_out)
	kit_night("flats_warm", 27.4)
	kit_flat(6.4, true)  # Profile: flats_warm
	var wmods := kit_rhythm(0.45, fw - 0.45, [1, 1, 1, 1, 1])
	var wmerges := [[], [1], [], [2], [], [1], []]
	for fl in 7:
		var y := y_shop + fl * 3.02 + 0.05
		var row_merges: Array = wmerges[fl]
		var m := 0
		while m < 5:
			if m in row_merges:
				var cu := (wmods[m] + wmods[m + 1]) * 0.5
				kit_lattice_loggia(cu, y, K43_LOGGIA_H, K43_LOGGIA_HW + 1.6, K43_REVEAL, K43_FRAME, K43_RAIL, K43_LOGGIA_GLASS, 4, 0.3, 0.18)
				m += 2
			else:
				kit_lattice_loggia(wmods[m], y, K43_LOGGIA_H, K43_LOGGIA_HW, K43_REVEAL, K43_FRAME, K43_RAIL, K43_LOGGIA_GLASS, 2, 0.3, 0.18)
				m += 1
	# Cantilevered SW shop arcade (shop wall recessed 2.41 m parallel to SW face).
	var recess := 2.41
	kit_face(-recess)
	var sw_shops := kit_rhythm(1.15, fw - 0.35, [1, 1, 1, 1, 1])
	kit_pier_slots([1.10, 4.15, 7.25, 10.35, 13.45], g - 0.3, y_shop, 0.50, 0.42, K43_STONE.darkened(0.04), false)
	for k in sw_shops.size():
		kit_display_window(sw_shops[k], g + 0.05, y_shop - 0.45, 1.06, PAL_DARK_STEEL, K43_GLASS,
				k in [0, 2, 4], k in [1, 3])
	_kquad(sw_shops[4] - 1.06, sw_shops[4] + 1.06, y_shop - 1.32, y_shop - 0.78, -recess + 0.10, PAL_DARK_GRANITE)
	kit_face(-recess + 0.14)
	kit_letters("KAWA", sw_shops[4], y_shop - 1.18, 0.28, Color("#f2efe6"), M_LAMP)
	kit_face(0.0)


## Blank large-panel stone east end wall (UM8SUyhc...h301.jpg) and plain north courtyard face.
func _k43_east_and_north(g: float, y_shop: float, y_east_top: float) -> void:
	_o = K43_ORIGIN
	_a = K43_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	var k43_east := _a
	var k43_north := -_b
	var p_se := _w(45.67, 0.12)
	var p_ne := _w(45.67, -16.28)
	var p_nw := _w(-4.44, -16.28)
	# East end wall (16.40 m): completely blank pale stone with large-panel joint lines.
	var ew := kit_front_out(p_se, p_ne, k43_east)
	# Panel grid counted on h301: about 1.35 m wide, 4 courses a storey, stack bond. The wall's
	# colour is the front's: it renders grey under the fixed Day look only because that sun (yaw
	# -20, from the SSW) never reaches an ENE face (report2.md); the game clock's morning sun does.
	kit_joints(0.0, ew, y_shop, y_east_top - 0.1, 1.35, 0.755, K43_STONE)
	kit_joints(2.55, ew, g, y_shop, 1.35, 0.725, K43_STONE.darkened(0.06))
	# North courtyard wall (50.11 m, no public photo): plain panes from 3D view.
	var nw := kit_front_out(p_ne, p_nw, k43_north)
	kit_night("flats_warm", 26.2)
	kit_flat(6.4, true)  # Profile: flats_warm
	var east_cols := kit_rhythm(0.8, 33.2, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1])
	var court_rows: Array[float] = []
	for fl in 7:
		court_rows.append(y_shop + fl * 3.02 + 0.65)
	kit_panes(east_cols, court_rows, 1.85, 1.82, K43_GLASS)
	# Western 16.7 m abuts 5-storey link 11986 (h = 17.5 m): plain panes only on Floors 6..7 above it.
	var west_cols := kit_rhythm(34.0, nw - 0.8, [1, 1, 1, 1, 1])
	kit_panes(west_cols, [court_rows[5], court_rows[6]], 1.85, 1.82, K43_GLASS)


# --- the building site ---

func _build_noho(_site: Dictionary) -> void:
	_d19_frame_set()
	var rings: Array[PackedVector2Array] = [PackedVector2Array(NOHO_PLOT), PackedVector2Array(NOHO_STRIP)]
	_g = minf(_ground_under(rings[0]), _ground_under(rings[1]))
	var g := _g
	# The ground stays the map's (OpenStreetMap's `construction` earth); the pieces stand on it.
	# The hoarding: navy boards along Kasprzaka (the first edge) and the east street, galvanised
	# panels elsewhere; gates left open.
	for ri in rings.size():
		var r := rings[ri]
		for i in r.size():
			var a := r[i]
			var b := r[(i + 1) % r.size()]
			var cuts: Array = []
			for gt: Array in NOHO_GATES:
				if gt[0] == ri and gt[1] == i:
					cuts.append(Vector2(gt[2], gt[3]))
			var navy := ri == 0 and (i == 0 or i == 1)
			_noho_fence(r, a, b, cuts, NOHO_HOARD if navy else NOHO_FENCE, g)
		_collide(r)
	# The name on the navy boards, every 45 m along Kasprzaka and once on the east street.
	var k := 0.9 / (Neon.ROW_H * Neon.PIXEL)
	var plot := rings[0]
	for edge: Array in [[0, [30.0, 75.0, 140.0]], [1, [30.0, 95.0]]]:
		var a := plot[edge[0]]
		var b := plot[edge[0] + 1]
		var d := (b - a).normalized()
		var o := _out(plot, a, b)
		for t: float in edge[1]:
			var p := a + d * t + o * 0.25
			var gs: float = map.terrain_height(p.x, p.y)
			signs.append(["OHO ONE", Vector3(p.x, gs + 1.3, p.y), Vector3(o.x, 0.0, o.y), k, Color(0.95, 0.96, 1.0)])
	# The frames, the cores, the foundation slab.
	for f: Array in NOHO_FRAMES:
		_noho_frame(f)
	for c: Array in NOHO_CORES:
		var gc := _gy_rect(c[0] - c[2], c[0] + c[2], c[1] - c[2], c[1] + c[2])
		_lbox(c[0], c[1], c[2], c[2], gc - 0.3, gc + NOHO_FLOOR * c[3] + 1.2, NOHO_CONCRETE.darkened(0.06), M_STONE, NOHO_CONCRETE)
	_noho_slab()
	_noho_yard()
	for c: Array in NOHO_CRANES:
		_noho_crane(c)
	_d19_frame_set()
	_mode = M_STONE


## One side of the hoarding, a→b of `ring`, 2.4 m boards 15 cm inside the edge, less the gates
## (`cuts`, metres along the edge).
func _noho_fence(ring: PackedVector2Array, a: Vector2, b: Vector2, cuts: Array, col: Color, _g0: float) -> void:
	var length := a.distance_to(b)
	var d := (b - a) / maxf(length, 0.01)
	var o := _out(ring, a, b)
	var runs: Array[Vector2] = [Vector2(0.0, length)]
	for c: Vector2 in cuts:
		var next: Array[Vector2] = []
		for r in runs:
			if c.y <= r.x or c.x >= r.y:
				next.append(r)
				continue
			if c.x > r.x:
				next.append(Vector2(r.x, c.x))
			if c.y < r.y:
				next.append(Vector2(c.y, r.y))
		runs = next
	for r in runs:
		if r.y - r.x < 0.5:
			continue
		# in pieces of up to 12 m, each on its own ground
		var n := ceili((r.y - r.x) / 12.0)
		for k in n:
			var t0 := r.x + (r.y - r.x) * k / n
			var t1 := r.x + (r.y - r.x) * (k + 1) / n
			var p0 := a + d * t0 - o * 0.15
			var p1 := a + d * t1 - o * 0.15
			var g0: float = map.terrain_height(p0.x, p0.y)
			var g1: float = map.terrain_height(p1.x, p1.y)
			var t := o * 0.06
			_prism(PackedVector2Array([p0 - t, p1 - t, p1 + t, p0 + t]), minf(g0, g1) - 0.3, maxf(g0, g1) + 2.4, col,
					col.darkened(0.15), M_STONE, M_STONE)


## A frame under construction: bare slabs on columns round the edge, yellow edge barriers, the
## lowest `glazed` floors closed in dark glass; the top `cascade` floors step back 3.5 m a floor
## on the west (the cascade's terraces); `over` lets the long sides' slabs run out as balconies.
func _noho_frame(f: Array) -> void:
	_d19_frame_set()
	var u0: float = f[0]
	var u1: float = f[1]
	var v0: float = f[2]
	var v1: float = f[3]
	var g := _gy_rect(u0, u1, v0, v1)
	_g = g
	var floors: int = f[4]
	var glazed: int = f[5]
	var cascade: int = f[6]
	var over: float = f[7]
	var none := Color(0, 0, 0, 0)
	for n in floors + 1:
		var y := g + n * NOHO_FLOOR
		# the slab of floor n steps back with the cascade; what stands on it (columns, glass) steps
		# back with the slab over it, so each step leaves a terrace
		var back := _noho_back(n, floors, cascade)
		var cu0 := u0 + back
		var cu := (cu0 + u1) * 0.5
		var cv := (v0 + v1) * 0.5
		var hu := (u1 - cu0) * 0.5
		var hv := (v1 - v0) * 0.5
		# the slab (the ground floor's is the ground itself)
		if n > 0:
			_lbox(cu, cv, hu, hv + over, y - 0.3, y, NOHO_SLAB_EDGE, M_STONE, NOHO_CONCRETE)
		if n == floors:
			break
		var top := y + NOHO_FLOOR - 0.3
		var bottom := y if n > 0 else g - 0.2
		var rail_u0 := cu0
		cu0 = u0 + _noho_back(n + 1, floors, cascade)
		cu = (cu0 + u1) * 0.5
		hu = (u1 - cu0) * 0.5
		if n < glazed:
			# closed in: a dark glazed box set 0.6 m in from the slab's edge
			_lbox(cu, cv, hu - 0.6, hv - 0.6, bottom, top, NOHO_GLASS, M_GLASS, none)
		# columns round the edge, 0.5 m in (behind the glass and the scaffolding they don't show)
		if n < glazed:
			continue
		var nu := maxi(1, roundi((hu * 2.0 - 1.0) / NOHO_BAY))
		var nv := maxi(1, roundi((hv * 2.0 - 1.0) / NOHO_BAY))
		for i in nu + 1:
			var cu_i := cu0 + 0.5 + (hu * 2.0 - 1.0) * i / nu
			for vv: float in [v0 + 0.5, v1 - 0.5]:
				_lbox(cu_i, vv, 0.25, 0.25, bottom, top, NOHO_CONCRETE, M_STONE, none)
		for j in range(1, nv):
			var cv_j := v0 + 0.5 + (hv * 2.0 - 1.0) * j / nv
			for uu: float in [cu0 + 0.5, u1 - 0.5]:
				_lbox(uu, cv_j, 0.25, 0.25, bottom, top, NOHO_CONCRETE, M_STONE, none)
		# the edge barriers on the floors still open: a 1 m mesh screen with a yellow top rail
		if n >= glazed and n > 0:
			var e := 0.15
			var ru := (rail_u0 + u1) * 0.5
			var rh := (u1 - rail_u0) * 0.5
			for vv: float in [v0 - over + e, v1 + over - e]:
				_lbox(ru, vv, rh - e, 0.04, y, y + 1.08, NOHO_RAIL.darkened(0.35), M_STONE, NOHO_RAIL)
			for uu: float in [rail_u0 + e, u1 - e]:
				_lbox(uu, cv, 0.04, hv + over - 2.0 * e, y, y + 1.08, NOHO_RAIL.darkened(0.35), M_STONE, NOHO_RAIL)
	if f.size() > 8 and f[8]:
		_noho_scaffold(u0, u1, v0, v1, g, floors + 1 - cascade)
	_collide(_rect((u0 + u1) * 0.5, (v0 + v1) * 0.5, (u1 - u0) * 0.5, (v1 - v0) * 0.5))


## Scaffolding round a block up to `levels` floors: galvanised posts every 5 m, 0.9 m out, and a
## board at each floor in red or white (the photos' scaffolding).
func _noho_scaffold(u0: float, u1: float, v0: float, v1: float, g: float, levels: int) -> void:
	var out := 0.9
	var top := g + levels * NOHO_FLOOR + 1.0
	var a0 := u0 - out
	var a1 := u1 + out
	var b0 := v0 - out
	var b1 := v1 + out
	var none := Color(0, 0, 0, 0)
	for side in 4:
		var p0: Vector2 = [Vector2(a0, b0), Vector2(a1, b0), Vector2(a1, b1), Vector2(a0, b1)][side]
		var p1: Vector2 = [Vector2(a1, b0), Vector2(a1, b1), Vector2(a0, b1), Vector2(a0, b0)][side]
		var ln := p0.distance_to(p1)
		var n := maxi(1, roundi(ln / 5.0))
		for i in n:
			var q := p0.lerp(p1, float(i) / n)
			var w := _w(q.x, q.y)
			_beam(Vector3(w.x, g - 0.2, w.y), Vector3(w.x, top, w.y), 0.08, NOHO_FENCE.lightened(0.15))
	for lv in range(1, levels + 1):
		var y := g + lv * NOHO_FLOOR + 0.7
		var col := Color("#b8473a") if lv % 2 == 1 else Color("#dcd8cf")
		_lbox((a0 + a1) * 0.5, b0, (a1 - a0) * 0.5, 0.03, y, y + 0.3, col, M_STONE, none)
		_lbox((a0 + a1) * 0.5, b1, (a1 - a0) * 0.5, 0.03, y, y + 0.3, col, M_STONE, none)
		_lbox(a0, (b0 + b1) * 0.5, 0.03, (b1 - b0) * 0.5 - 0.04, y, y + 0.3, col, M_STONE, none)
		_lbox(a1, (b0 + b1) * 0.5, 0.03, (b1 - b0) * 0.5 - 0.04, y, y + 0.3, col, M_STONE, none)


## How far the slab of floor n (0 the ground, `floors` the roof) steps back with the cascade.
func _noho_back(n: int, floors: int, cascade: int) -> float:
	return maxf(0.0, float(n - (floors + 1 - cascade))) * 3.5


## The foundation slab in the plot's south-west: a raft with starter columns and their bars.
func _noho_slab() -> void:
	var g := _gy_rect(8.0, 40.0, 116.0, 156.0)
	var none := Color(0, 0, 0, 0)
	_lbox(24.0, 136.0, 16.0, 20.0, g - 0.2, g + 0.6, NOHO_CONCRETE.darkened(0.05), M_STONE, NOHO_CONCRETE)
	for i in 5:
		for j in 6:
			var u := 10.0 + i * 7.0
			var v := 119.0 + j * 6.8
			_lbox(u, v, 0.25, 0.25, g + 0.6, g + 2.0, NOHO_CONCRETE, M_STONE, none)
			_lbox(u, v, 0.08, 0.08, g + 2.0, g + 3.1, Color("#6d4b36"), M_STONE, none)  # the bars


## The yard: pallets, cabins with the contractor's parody name, a container, a silo, cars, heaps,
## a skip and a digger.
func _noho_yard() -> void:
	var none := Color(0, 0, 0, 0)
	var g := 0.0
	for s: Array in NOHO_STACKS:
		g = _gy_rect(s[0] - s[2], s[0] + s[2], s[1] - s[3], s[1] + s[3]) + 0.1
		var c := Color(s[5])
		_lbox(s[0], s[1], s[2], s[3], g, g + s[4], c, M_STONE, c.lightened(0.05))
		_lbox(s[0], s[1], s[2] - 0.1, s[3] - 0.1, g - 0.05, g + 0.15, Color("#8a6a4c"), M_STONE, none)  # the pallets
	# The site office: two storeys of cabins along the gate road, white with a red band.
	g = _gy_rect(52.0, 80.0, 35.0, 41.0) + 0.1
	for i in 10:
		var u := 54.0 + i * 2.6
		for lv in 2:
			var y := g + lv * 2.8
			_lbox(u, 38.0, 1.25, 3.0, y, y + 2.75, NOHO_CABIN, M_STONE, NOHO_CABIN.darkened(0.08))
		_lbox(u, 38.0, 1.27, 3.02, g + 5.0, g + 5.5, NOHO_CABIN_RED, M_STONE, NOHO_CABIN_RED)
	var face := _w(67.0, 34.9)
	var k := 0.6 / (Neon.ROW_H * Neon.PIXEL)
	signs.append(["ATLAS WIATR", Vector3(face.x, g + 4.4, face.y), Vector3(-_b.x, 0.0, -_b.y), k, Color(1.0, 0.25, 0.2)])
	# A blue container, a silo on legs by the long frame, a skip.
	g = _gy_rect(126.8, 129.2, 89.0, 95.0) + 0.1
	_lbox(128.0, 92.0, 1.2, 3.0, g, g + 2.6, Color("#2f5e9e"), M_STONE)
	var silo := _w(146.0, 122.0)
	g = _gy_rect(144.0, 148.0, 120.0, 124.0) + 0.1
	for q: Vector2 in [Vector2(-1.1, -1.1), Vector2(1.1, -1.1), Vector2(1.1, 1.1), Vector2(-1.1, 1.1)]:
		_prism(_square(silo + q, 0.12), g, g + 3.2, Color("#9aa0a4"), none, M_STONE)
	_prism(_circle(silo, 1.5, 8), g + 3.2, g + 11.0, Color("#e9ebe8"), Color("#d9dbd8"), M_STONE, M_STONE)
	_mode = M_STONE
	_pyramid(_circle(silo, 1.5, 8), g + 1.6, g + 3.2, Color("#d4d6d3"))
	g = _gy_rect(97.0, 103.0, 118.0, 122.0) + 0.1
	_prism(_rect(100.0, 120.0, 2.8, 1.3), g, g + 1.6, Color("#d8692e"), none, M_STONE)
	_lbox(100.0, 120.0, 2.6, 1.1, g, g + 1.2, NOHO_SAND.darkened(0.2), M_STONE, NOHO_SAND.darkened(0.2))
	# Heaps of sand and spoil.
	for h: Array in NOHO_HEAPS:
		g = _gy_rect(h[0] - h[2], h[0] + h[2], h[1] - h[3], h[1] + h[3])
		_mode = M_STONE
		_frustum(_rect(h[0], h[1], h[2], h[3]), g, _rect(h[0], h[1], h[2] * 0.3, h[3] * 0.3), g + h[4], NOHO_SAND, NOHO_SAND.lightened(0.05))
	# The workers' cars, nose to the fence in four rows (the yard photo).
	for row in 4:
		for i in 9:
			if (row * 9 + i) % 7 == 3:
				continue  # a gap now and then
			var u := 14.0 + i * 2.6
			var v := 48.0 + row * 12.0
			g = _gy_rect(u - 0.9, u + 0.9, v - 2.2, v + 2.2) + 0.05
			var c := Color(NOHO_CAR_COLS[(row * 5 + i * 3) % NOHO_CAR_COLS.size()])
			_lbox(u, v, 0.88, 2.2, g, g + 0.85, c, M_STONE, c)
			_lbox(u, v + 0.2, 0.78, 1.2, g + 0.85, g + 1.45, c.darkened(0.25), M_STONE, c)
	_noho_digger(Vector2(52.0, 150.0), 210.0)


## A small excavator by the heaps: tracks, the turning body, the cab and the boom.
func _noho_digger(at: Vector2, deg: float) -> void:
	var g := _gy_rect(at.x - 2.0, at.x + 2.0, at.y - 2.0, at.y + 2.0) + 0.05
	var p := _w(at.x, at.y)
	_o = p
	_a = Vector2.from_angle(deg_to_rad(deg) + D19_A.angle())
	_b = Vector2(-_a.y, _a.x)
	var yellow := Color("#e2b33a")
	for side: float in [-1.1, 1.1]:
		_lbox(0.0, side, 1.9, 0.4, g, g + 0.7, Color("#2f3033"), M_STONE)
	_lbox(-0.2, 0.0, 1.5, 1.2, g + 0.7, g + 1.75, yellow, M_STONE)
	_lbox(0.6, 0.6, 0.6, 0.55, g + 1.75, g + 2.95, yellow.darkened(0.1), M_STONE, Color("#3a4046"))
	_lbox(2.6, -0.4, 1.4, 0.2, g + 1.45, g + 2.05, yellow, M_STONE)
	_lbox(4.0, -0.4, 0.2, 0.2, g, g + 2.05, Color("#4a4d52"), M_STONE)
	_d19_frame_set()


## A tower crane (like TR's): a mast on a concrete foot, the slewing deck and cab, the jib and the
## counter-jib with its weights, the A-frame and its ties, a red lamp on top (lit at night).
func _noho_crane(c: Array) -> void:
	_d19_frame_set()
	var g := _gy_rect(c[0] - 2.2, c[0] + 2.2, c[1] - 2.2, c[1] + 2.2)
	var base := _w(c[0], c[1])
	var h: float = c[2]
	var col := Color(c[6])
	var steel := col if col.v < 0.8 else Color("#c8322e")  # the white crane's jib in red
	_o = base
	_a = Vector2.from_angle(deg_to_rad(c[3]) + D19_A.angle())
	_b = Vector2(-_a.y, _a.x)
	var none := Color(0, 0, 0, 0)
	_lbox(0.0, 0.0, 2.2, 2.2, g - 0.3, g + 1.2, NOHO_CONCRETE, M_STONE)
	_prism(_rect(0.0, 0.0, 0.8, 0.8), g + 1.2, g + h, col, none, M_STONE)
	_lbox(0.0, 0.0, 1.3, 1.3, g + h, g + h + 1.0, col.darkened(0.15), M_STONE)
	_lbox(1.6, -1.6, 0.9, 0.8, g + h - 1.2, g + h + 1.0, NOHO_CABIN, M_STONE)
	var jl: float = c[4]
	var cl: float = c[5]
	_lbox(jl * 0.5, 0.0, jl * 0.5, 0.5, g + h + 1.0, g + h + 2.2, steel, M_STONE)
	_lbox(-cl * 0.5, 0.0, cl * 0.5, 0.6, g + h + 1.0, g + h + 1.8, steel, M_STONE)
	_lbox(-cl + 1.6, 0.0, 1.5, 1.1, g + h - 0.6, g + h + 1.0, NOHO_CONCRETE.darkened(0.15), M_STONE)
	_mode = M_STONE
	_frustum(_rect(0.0, 0.0, 0.7, 0.7), g + h + 2.2, _rect(0.0, 0.0, 0.25, 0.25), g + h + 8.0, steel, steel)
	for tie: Vector2 in [Vector2(jl * 0.7, g + h + 2.2), Vector2(-cl + 0.5, g + h + 1.8)]:
		var top := _w(0.0, 0.0)
		var end := _w(tie.x, 0.0)
		var side := _b * 0.12
		var y_top := g + h + 7.6
		var n := Vector3(end.x - top.x, tie.y - y_top, end.y - top.y).cross(Vector3(side.x, 0.0, side.y)).normalized()
		_quad(Vector3(top.x - side.x, y_top, top.y - side.y), Vector3(top.x + side.x, y_top, top.y + side.y),
				Vector3(end.x + side.x, tie.y, end.y + side.y), Vector3(end.x - side.x, tie.y, end.y - side.y),
				n if n.y > 0.0 else -n, steel.darkened(0.1))
	# The hook block, hanging two thirds out.
	var hook := _w(jl * 0.66, 0.0)
	_prism(_square(hook, 0.05), g + h - 12.0, g + h + 1.0, Color("#2c2f33"), none, M_STONE)
	_prism(_square(hook, 0.45), g + h - 13.0, g + h - 12.0, Color("#e2b33a"), Color("#e2b33a"), M_STONE, M_STONE)
	_red_lamp(_rect(0.0, 0.0, 0.25, 0.25), g + h + 8.0, g + h + 8.6)
	_mode = M_STONE
	_d19_frame_set()


# --- the estate and Asbud's quarter ---

func _build_asbud(site: Dictionary) -> void:
	_d19_blocks(site, true)


## Every mapped part of the site in its look. Parts 5 m high or less from the ground are podiums
## (glazed shop fronts, a garden on top) or, mapped as `roof`, canopies; the rest are blocks.
func _d19_blocks(site: Dictionary, asbud: bool) -> void:
	_d19_seen.clear()
	_d19_fronts.clear()
	var parts: Array = site["parts"]
	var rings: Array = []
	for p: Array in parts:
		rings.append(_simplify(p[0], 0.05))
	_d19_index(rings)
	var zone: PackedVector2Array = site["zone"][0]
	_g = _ground_under(zone)
	for p: Array in parts:
		var raw: PackedVector2Array = p[0]
		# barely simplified: the parts share fronts, and only identical edges are told apart
		var ring := _simplify(raw, 0.05)
		if ring.size() < 3 or absf(_area(ring)) < 4.0:
			continue
		var g := _ground_under(ring)
		_g = g
		var h: float = p[1]
		var mh: float = p[2]
		var kind: String = p[3]
		var none := Color(0, 0, 0, 0)
		if kind == "roof":
			_prism(ring, g + h - 0.4, g + h, D19_ROOF.darkened(0.1), D19_ROOF, M_STONE, M_STONE)
			continue
		var y0 := g + (mh if mh > 3.6 else 0.0)
		var y1 := g + h
		if h <= 5.0:
			# a podium: dark shop glass, a light fascia, a garden (or the plain roof) on top
			_prism(ring, g - 0.3, y1 - 0.6, D19_SHOP, none, M_GLASS)
			_prism(ring, y1 - 0.6, y1, D19_WHITE, D19_GARDEN if absf(_area(ring)) > 600.0 else D19_ROOF, M_STONE, M_STONE)
			_collide(raw)
			pocket_rings.append(raw)
			continue
		if asbud and h > 60.0:
			_asbud_tower(ring, g, y1)
		else:
			var look: int = 2 if asbud else int(D19_LOOKS[p[4]])
			_d19_block(ring, g, y0, y1, look)
		if mh <= 3.6:
			_collide(raw)
			pocket_rings.append(raw)
	_mode = M_STONE


## A block from y0 to y1 in one of the looks: 0 cream with rust window frames scattered over it,
## 1 the dark grid over bronze glass (white ends), 2 white with orange balcony stacks. A shop
## band of dark glass on the ground floor when the block stands on the ground.
func _d19_block(ring: PackedVector2Array, g: float, y0: float, y1: float, look: int) -> void:
	var none := Color(0, 0, 0, 0)
	var on_ground := y0 <= g + 0.5
	var wall_from := g + 3.6 if on_ground else y0
	if on_ground:
		# the shop fronts, 40 cm in under the floors above (and clear of a podium's own glass)
		var shop := _largest(Geometry2D.offset_polygon(ring, -0.4, Geometry2D.JOIN_MITER))
		if shop.size() >= 3:
			_prism(shop, g - 0.3, wall_from, D19_SHOP, none, M_GLASS)
	var wall := D19_CREAM if look == 0 else (D19_BRONZE if look == 1 else D19_WHITE)
	var mode := M_SKIN + float(S_PUNCHED if look != 1 else S_GOLD) / 16.0
	var run := 0.0
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var length := a.distance_to(b)
		var o := _out(ring, a, b)
		var d := (b - a) / maxf(length, 0.01)
		var end_wall := look == 1 and length < 14.0
		_mode = M_STONE if end_wall else mode
		_wall(a, b, wall_from, y1, o, D19_WHITE if end_wall else wall, run)
		if length >= 6.0 and not end_wall and not _d19_decorated(a, b, o):
			if look == 1:
				_d19_grid(a, d, o, length, wall_from, y1)
			else:
				_d19_frames(a, d, o, length, run, g, wall_from, y1, look)
		run += length
	_mode = M_STONE
	_cap(ring, y1, D19_ROOF)
	# a parapet line and a plant room on a big roof
	if absf(_area(ring)) > 500.0:
		var c := _centre(ring)
		if Geometry2D.is_point_in_polygon(c, ring):
			_prism(_square(c, 2.4), y1, y1 + 2.2, Color("#9b9a95"), Color("#8a8984"), M_STONE, M_STONE)


## Look 0 and 2: frames round some of S_PUNCHED's windows, 4 cm proud, the pane 8 cm proud in the
## frame. Look 0 scatters rust frames (a third of the windows); look 2 runs orange balcony panels up
## whole columns (one in six).
func _d19_frames(a: Vector2, d: Vector2, o: Vector2, length: float, run: float, g: float, y0: float, y1: float, look: int) -> void:
	var first := ceilf((run - D19_BAY * 0.5) / D19_BAY)
	var k := first
	while true:
		var centre := k * D19_BAY + D19_BAY * 0.5 - run   # along this edge
		k += 1.0
		if centre > length - 1.4:
			break
		if centre < 1.4:
			continue
		var col_hash := absi(int(k * 7919.0 + a.x * 13.0 + a.y * 7.0)) % 97
		if look == 2 and col_hash % 6 != 0:
			continue
		var lvl0 := ceili((y0 - g) / D19_STOREY)
		var lvl1 := floori((y1 - g) / D19_STOREY) - 1
		for lvl in range(lvl0, lvl1 + 1):
			if look == 0 and (col_hash * 31 + lvl * 17) % 97 > 32:
				continue
			var yb := g + lvl * D19_STOREY
			var p := a + d * centre
			if look == 0:
				_d19_plate(p, d, o, 1.45, yb + 0.4, yb + 2.7, 0.04, D19_RUST)
				_d19_plate(p, d, o, 0.95, yb + 0.88, yb + 2.29, 0.08, D19_PANE)
			else:
				_d19_plate(p, d, o, 1.5, yb + 0.15, yb + 1.05, 0.04, ASBUD_ORANGE)


## Plates already on a front (by 1.6 m cell, storey and facing): two mapped parts can share a
## front, and plates of both on one spot would flicker.
var _d19_seen := {}
## The fronts already dressed with frames or a grid, [a, b, out]: a second mapped part on the same
## front (the estate's parts overlap: a 27 m and a 31 m part on one outline) leaves it as it is.
var _d19_fronts: Array = []


## Every front of the site's parts, [a, b, out], by 8 m cell of the points along it: a plate or a
## grid band that would lie in another part's front (a neighbour standing a few cm proud) is left out.
var _d19_edges := {}


func _d19_index(rings: Array) -> void:
	_d19_edges.clear()
	for ring: PackedVector2Array in rings:
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			var length := a.distance_to(b)
			if length < 0.05:
				continue
			var e := [a, b, _out(ring, a, b)]
			var t := 0.0
			while true:
				var p := a.lerp(b, minf(t / length, 1.0))
				var key := Vector2i(floori(p.x / 8.0), floori(p.y / 8.0))
				if not _d19_edges.has(key):
					_d19_edges[key] = []
				if not (_d19_edges[key] as Array).has(e):
					_d19_edges[key].append(e)
				if t >= length:
					break
				t = minf(t + 4.0, length)


## True when the face q0-q1 (facing o) lies in some part's front (within 4 cm, same facing).
func _d19_clash(q0: Vector2, q1: Vector2, o: Vector2) -> bool:
	var d := (q1 - q0).normalized()
	var mid := (q0 + q1) * 0.5
	var key := Vector2i(floori(mid.x / 8.0), floori(mid.y / 8.0))
	for dz in range(-1, 2):
		for dx in range(-1, 2):
			for e: Array in _d19_edges.get(key + Vector2i(dx, dz), []):
				if (e[2] as Vector2).dot(o) < 0.99:
					continue
				var ea: Vector2 = e[0]
				var eb: Vector2 = e[1]
				if absf((ea - q0).dot(o)) > 0.04 or absf((eb - q0).dot(o)) > 0.04:
					continue
				var t0 := minf((ea - q0).dot(d), (eb - q0).dot(d))
				var t1 := maxf((ea - q0).dot(d), (eb - q0).dot(d))
				if t1 > 0.0 and t0 < q0.distance_to(q1):
					return true
	return false


## True when another part stands back to back with the front a-b (a party wall, within 35 cm,
## facing the other way): nothing to dress, it is inside.
func _d19_party(a: Vector2, b: Vector2, o: Vector2) -> bool:
	var d := (b - a).normalized()
	var length := a.distance_to(b)
	var t := 0.0
	while t <= length:
		var p := a + d * t
		var key := Vector2i(floori(p.x / 8.0), floori(p.y / 8.0))
		for e: Array in _d19_edges.get(key, []):
			if (e[2] as Vector2).dot(o) > -0.99:
				continue
			var ea: Vector2 = e[0]
			var eb: Vector2 = e[1]
			if absf((ea - a).dot(o)) > 0.35 or absf((eb - a).dot(o)) > 0.35:
				continue
			var t0 := minf((ea - a).dot(d), (eb - a).dot(d))
			var t1 := maxf((ea - a).dot(d), (eb - a).dot(d))
			if minf(t1, length) - maxf(t0, 0.0) > 0.5 * minf(length, t1 - t0):
				return true
		t += 8.0
	return false


func _d19_decorated(a: Vector2, b: Vector2, o: Vector2) -> bool:
	if _d19_party(a, b, o):
		return true
	for f: Array in _d19_fronts:
		var fa: Vector2 = f[0]
		var fb: Vector2 = f[1]
		var fo: Vector2 = f[2]
		if fo.dot(o) < 0.995:
			continue
		# this front's ends against the dressed one's line: near it, and overlapping along it
		var fd := (fb - fa).normalized()
		var lo := minf((a - fa).dot(fd), (b - fa).dot(fd))
		var hi := maxf((a - fa).dot(fd), (b - fa).dot(fd))
		var near_a := absf((a - fa).dot(fo)) <= 0.35
		var near_b := absf((b - fa).dot(fo)) <= 0.35
		if (near_a or near_b) and hi > 0.5 and lo < fa.distance_to(fb) - 0.5:
			return true
	_d19_fronts.append([a, b, o])
	return false


## A flat plate on a front: `half` m each side of p along d, from y0 to y1, `proud` m out along o.
func _d19_plate(p: Vector2, d: Vector2, o: Vector2, half: float, y0: float, y1: float, proud: float, col: Color) -> void:
	var key := Vector4i(roundi(p.x / 1.6), roundi(p.y / 1.6), roundi(y0 / D19_STOREY), roundi(o.angle() * 4.0) * 10 + roundi(proud * 100.0))
	if _d19_seen.has(key):
		return
	_d19_seen[key] = true
	var q0 := p - d * half + o * proud
	var q1 := p + d * half + o * proud
	if _d19_clash(q0, q1, o):
		return
	var keep := _mode
	_mode = M_STONE
	var n := Vector3(o.x, 0.0, o.y)
	_quad(Vector3(q0.x, y0, q0.y), Vector3(q1.x, y0, q1.y), Vector3(q1.x, y1, q1.y), Vector3(q0.x, y1, q0.y), n, col)
	_mode = keep


## A fin on a front: `half` m each side of p along d, from y0 to y1, `proud` m out along o, with
## its two sides and its top (so it reads as a solid strip from the side).
func _d19_fin(p: Vector2, d: Vector2, o: Vector2, half: float, y0: float, y1: float, proud: float, col: Color) -> void:
	var keep := _mode
	_mode = M_STONE
	var w0 := p - d * half
	var w1 := p + d * half
	var q0 := w0 + o * proud
	var q1 := w1 + o * proud
	if _d19_clash(q0, q1, o):
		_mode = keep
		return
	_quad(Vector3(q0.x, y0, q0.y), Vector3(q1.x, y0, q1.y), Vector3(q1.x, y1, q1.y), Vector3(q0.x, y1, q0.y), Vector3(o.x, 0.0, o.y), col)
	_quad(Vector3(w0.x, y0, w0.y), Vector3(q0.x, y0, q0.y), Vector3(q0.x, y1, q0.y), Vector3(w0.x, y1, w0.y), Vector3(-d.x, 0.0, -d.y), col.darkened(0.12))
	_quad(Vector3(q1.x, y0, q1.y), Vector3(w1.x, y0, w1.y), Vector3(w1.x, y1, w1.y), Vector3(q1.x, y1, q1.y), Vector3(d.x, 0.0, d.y), col.darkened(0.12))
	_quad(Vector3(w0.x, y1, w0.y), Vector3(w1.x, y1, w1.y), Vector3(q1.x, y1, q1.y), Vector3(q0.x, y1, q0.y), Vector3.UP, col.lightened(0.06))
	_mode = keep


## Look 1: the charcoal grid over the bronze glass: a floor band every 3 m and a pier every 6 m,
## 25 cm proud (fronts and tops; the band's underside is in shadow).
func _d19_grid(a: Vector2, d: Vector2, o: Vector2, length: float, y0: float, y1: float) -> void:
	var keep := _mode
	_mode = M_STONE
	var y := y0 + 3.0
	var band_ok := not _d19_clash(a + o * 0.25, a + d * length + o * 0.25, o)
	while y < y1 - 1.0 and band_ok:
		var q0 := a + o * 0.25
		var q1 := a + d * length + o * 0.25
		_quad(Vector3(q0.x, y, q0.y), Vector3(q1.x, y, q1.y), Vector3(q1.x, y + 0.45, q1.y), Vector3(q0.x, y + 0.45, q0.y),
				Vector3(o.x, 0.0, o.y), D19_CHARCOAL)
		# the top, kept 26 cm short of each corner so two fronts' tops never overlap there
		var b0 := a + d * 0.26
		var b1 := a + d * (length - 0.26)
		var c0 := b0 + o * 0.25
		var c1 := b1 + o * 0.25
		_quad(Vector3(b0.x, y + 0.45, b0.y), Vector3(b1.x, y + 0.45, b1.y), Vector3(c1.x, y + 0.45, c1.y),
				Vector3(c0.x, y + 0.45, c0.y), Vector3.UP, D19_CHARCOAL.lightened(0.08))
		y += 3.0
	var n := maxi(1, roundi(length / 6.0))
	for i in range(1, n):
		var p := a + d * (length * i / n)
		_d19_fin(p, d, o, 0.22, y0, y1, 0.34, D19_CHARCOAL)
	_mode = keep


## A Towarowa Tower: dark blue glass, an orange base, a white stone spine on its longest front,
## staggered frames (orange low, gold high) that run 4.5 m past the roof as an open crown, and
## the parody ASBUDKA on the crown.
func _asbud_tower(raw: PackedVector2Array, g: float, y1: float) -> void:
	var ring := _simplify(raw, 1.5)
	var none := Color(0, 0, 0, 0)
	_prism(ring, g - 0.3, g + 5.4, D19_SHOP, none, M_GLASS)
	_prism(ring, g + 5.4, g + 7.6, ASBUD_ORANGE, none, M_STONE)
	_prism(ring, g + 7.6, y1, ASBUD_GLASS, Color("#4a4d52"), skin_use(S_DARK, Use.FLAT), M_STONE)
	var longest := 0
	for i in ring.size():
		if ring[i].distance_to(ring[(i + 1) % ring.size()]) > ring[longest].distance_to(ring[(longest + 1) % ring.size()]):
			longest = i
	var crown := y1 + 4.5
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var length := a.distance_to(b)
		if length < 6.0:
			continue
		var o := _out(ring, a, b)
		var d := (b - a) / length
		if i == longest:
			# the spine: a stone band a fifth of the way along, full height
			var s := a + d * length * 0.22
			_d19_plate(s, d, o, 2.2, g + 7.6, y1 + 0.6, 0.06, ASBUD_STONE)
		var n := maxi(2, roundi(length / 4.2))
		for j in range(1, n):
			var p := a + d * (length * j / n)
			if i == longest and absf(length * j / n - length * 0.22) < 3.0:
				continue
			# frames in 3-storey pieces, every other piece shifted, orange up to 40 %
			var y := g + 7.6 + (3.2 if j % 2 == 0 else 0.0)
			while y < y1 - 1.0:
				var top := minf(y + 9.6, y1)
				var col := ASBUD_ORANGE if (y - g) < (y1 - g) * 0.4 else ASBUD_GOLD
				_d19_fin(p, d, o, 0.22, y, top - 0.4, 0.3, col)
				y += 12.8
			_d19_fin(p, d, o, 0.22, y1, crown, 0.3, ASBUD_GOLD)
	_crown_signs(ring, crown + 1.0, "ASBUDKA", ASBUD_SIGN, 3.6, 0.45)


# --- Stacja Muzeum (Warszawa Główna's railway museum, Towarowa 3) and Nocny Targ on its old platform ---

## From the Mac's 19 Commons photos (~/Documents/warsaw-needed-photos/stacja-muzeum{,-claude}/,
## spec docs/landmarks/specs/stacja_muzeum.md). The hall is OpenStreetMap's L at Towarowa: the
## barrel-roofed hall at its north end shows Towarowa a cream gable with a segmental-arch top,
## eight pilasters and gold WARSZAWA GŁÓWNA letters over a red-brown canopy and wide steps; a long
## low wing under a dark hipped roof runs south along the street. The museum's four sidings hold
## its locomotives: black steam engines on red wheels, green tank engines, the streamlined green
## Pm3, a green electric and a row of grey coaches; a water crane and lamps on the platform.
## Frame: u along Towarowa from the hall's north corner (south), v into the yard (west).
const SM_O := Vector2(-2508.0, 832.0)
const SM_A := Vector2(0.419, 0.908)
const SM_B := Vector2(-0.908, 0.419)
## The four sidings from their museum ends (Trains.MUSEUM_ENDS) west, in world metres.
const SM_SIDINGS := [
	[Vector2(-2531.6, 870.1), Vector2(-2635.1, 916.3)],
	[Vector2(-2529.9, 874.5), Vector2(-2633.5, 920.5)],
	[Vector2(-2638.9, 933.1), Vector2(-2736.2, 977.1)],
	[Vector2(-2636.8, 936.9), Vector2(-2699.9, 965.5), Vector2(-2739.7, 983.4)],
]
## What stands on each siding, from its end: kinds of SM_STOCK, in order.
const SM_TRAINS := [
	["eu20", "tank", "ty2", "tank", "ol49"],
	["tank", "coach", "coach", "coach"],
	["ty2", "ol49", "tank", "ty2"],
	["pm3", "ty2", "tank", "eu20"],
]
## Kinds: [engine length, tender length (0 none), body colour, cab colour].
const SM_STOCK := {
	"ty2": [13.0, 9.0, "#1c1e20", "#1c1e20"],
	"ol49": [12.0, 8.0, "#202224", "#2b4a3c"],
	"tank": [10.0, 0.0, "#1c1e20", "#3f8a6a"],
	"pm3": [14.0, 9.0, "#2f6b4f", "#2f6b4f"],
	"eu20": [15.5, 0.0, "#4d7f6c", "#4d7f6c"],
	"coach": [24.0, 0.0, "#d6d1c3", "#d6d1c3"],
}
const SM_CREAM := Color("#e6dcbf")
const SM_CREAM_DARK := Color("#d3c8a6")
const SM_ROOF := Color("#55595d")
const SM_GLASS := Color("#353c40")
const SM_CANOPY := Color("#6e3026")
const SM_RED := Color("#a8312a")
const SM_FENCE := Color("#e9e9e4")
const SM_IRON := Color("#3a3f3c")
const SM_GOLD := Color(1.0, 0.78, 0.32)
## The hall: barrel over u 0..19, v -1..25; walls to 9 m, the arch rises 3.5 m more.
const SM_HALL_U := 19.0
const SM_HALL_V := Vector2(-1.0, 25.0)
const SM_HALL_WALL := 9.0
const SM_HALL_RISE := 3.5
## Nocny Targ (F's 11 photos, 2026-11-07): the old Główna platforms west of the hall, two long
## canopies of rusty corrugated roofing with the old track bed between them as the court. The south
## one (OpenStreetMap's strip off the hall) leans its single pitch over a back wall of kiosks; the
## north one (the `warehouse` outlines) has two gables side by side on two rows of posts, stalls down
## its middle. Coloured tubes under both roofs, painted benches, tables, a food truck.
## Frame: u west along the platforms from the hall's end, v north across them.
const NT_O := Vector2(-2551.0, 856.0)
const NT_A := Vector2(-0.8924, 0.4512)
const NT_B := Vector2(-0.4512, -0.8924)
const NT_RING := [Vector2(-2555.0, 847.0), Vector2(-2547.0, 865.0), Vector2(-2632.0, 903.0), Vector2(-2637.0, 892.0),
		Vector2(-2624.0, 886.0), Vector2(-2626.0, 880.0)]
## The north canopy's span and rows (local metres). It starts at u 80, not 62 (2026-12-22): the
## post office's low shed (OSM 8212) fills u 29 to 78.4 and now stands again, so the canopy's first
## 18 m would have gone through its roof.
const NT_NORTH := Vector2(80.0, 226.0)
const NT_NORTH_V := Vector2(31.0, 59.0)
## The post office's low shed round the white block's west and north sides: under the 5 m keep rule
## but not drawn by the market (only this outline holds the point), so its LoD2 mass is kept.
const NT_SHED_AT := Vector2(-2622.6, 837.9)
## The south canopy's span (u) and its back wall (v).
const NT_SOUTH := Vector2(1.0, 92.0)
const NT_SOUTH_V := Vector2(-7.0, 10.0)
const NT_RUST := Color("#86492f")
const NT_RUST_UNDER := Color("#4a3a32")
const NT_TUBES := [Color(0.2, 0.5, 1.0), Color(0.2, 1.0, 0.5), Color(1.0, 0.45, 0.15), Color(1.0, 0.25, 0.6), Color(0.95, 0.95, 1.0)]
const NT_GRAFFITI := ["#e8407a", "#2fb5c9", "#f2c230", "#7a4fc9", "#3fae5a", "#ef7a2c", "#d9d9d9", "#2b6fd6"]
const NT_STALLS := ["#c8432f", "#2f6f8f", "#e0a02a", "#3d8a4f", "#8a3f8a", "#d9d2c0"]


func _sm_frame() -> void:
	_o = SM_O
	_a = SM_A
	_b = SM_B


func _sm_local_ring(pts: Array) -> PackedVector2Array:
	var r := PackedVector2Array()
	for q: Vector2 in pts:
		r.append(_o + _a * q.x + _b * q.y)
	return r


func _find_stacja_muzeum() -> void:
	_sm_frame()
	# The hall's L (front block and the yard arm) is replaced; the yard and its sidings are the site.
	var hall := _sm_local_ring([Vector2(-7, -6), Vector2(60, -6), Vector2(60, 27), Vector2(14, 27), Vector2(14, 49.5), Vector2(-7, 49.5)])
	var yard := _sm_local_ring([Vector2(18, 28), Vector2(36, 28), Vector2(36, 150), Vector2(46, 150), Vector2(46, 275), Vector2(31, 275), Vector2(31, 158), Vector2(18, 158)])
	_add_site("stacja_muzeum", [hall, yard])
	tree_free.append([yard, 0.0, _box_of([yard])])
	# One zone over both canopies and the court (LoD2's old sheds there go too); the waiting room
	# building in the middle stays.
	_nt_frame()
	var zone := _nt_ring(-3.0, 230.0, -10.0, 64.0)
	var keep: Array = []
	for bld in data["buildings"]:
		var q := _pts(bld["p"])
		if q.size() < 3:
			continue
		var c := _centre(q)
		if Geometry2D.is_point_in_polygon(c, zone) and float(bld["h"]) > 5.0:
			keep.append(q)
	keep.append(_outline_at(NT_SHED_AT))
	var rings: Array = [zone]
	_add_site("nocny", rings, keep)


## A round bar from a to b (a boiler, a pipe), `sides` faces round.
func _sm_tube(a: Vector3, b: Vector3, r: float, sides: int, col: Color) -> void:
	var z := (b - a).normalized()
	var x := Vector3.UP.cross(z)
	if x.length_squared() < 0.001:
		x = Vector3.RIGHT
	x = x.normalized()
	var y := z.cross(x).normalized()
	for k in sides:
		var a0 := TAU * k / sides
		var a1 := TAU * (k + 1) / sides
		var d0 := x * cos(a0) + y * sin(a0)
		var d1 := x * cos(a1) + y * sin(a1)
		var n := (d0 + d1).normalized()
		_quad(a + d0 * r, a + d1 * r, b + d1 * r, b + d0 * r, n, col)


func _build_stacja_muzeum(_site: Dictionary) -> void:
	_sm_frame()
	_g = map.terrain_height(SM_O.x + SM_A.x * 10.0, SM_O.y + SM_A.y * 10.0)
	var g := _g
	_sm_hall(g)
	# The long wing south along Towarowa: cream walls, a row of shop windows, a dark hipped roof.
	_sm_frame()
	_lbox(38.6, 12.5, 19.4, 12.5, g - 0.3, g + 5.6, SM_CREAM, M_STONE)
	_hip(38.6, 12.5, 19.6, 12.7, g + 5.6, 3.0, SM_ROOF)
	_mode = M_STONE
	var u := 21.0
	while u < 56.5:
		_sm_window(u, -0.05, 0.75, g + 1.0, g + 3.0, -1.0)
		_sm_window(u, -0.05, 0.6, g + 3.9, g + 4.9, -1.0)
		u += 3.3
	# The yard arm behind the hall (the photo of the courtyard: cream walls, a dark roof on
	# brackets, red-framed windows).
	_lbox(3.5, 37.3, 10.5, 12.2, g - 0.3, g + 4.6, SM_CREAM_DARK, M_STONE)
	_hip(3.5, 37.3, 11.0, 12.6, g + 4.6, 2.2, SM_ROOF)
	_mode = M_STONE
	var v := 28.0
	while v < 48.0:
		_sm_window_v(14.05, v, 0.8, g + 1.0, g + 2.9)
		v += 4.0
	var hall := _sm_local_ring([Vector2(0, -1), Vector2(58, -1), Vector2(58, 25), Vector2(14, 25), Vector2(14, 49.5), Vector2(-6.8, 49.5), Vector2(-6.8, 25), Vector2(0, 25)])
	_collide(hall)
	pocket_rings.append(hall)
	# The rolling stock on the sidings.
	for i in SM_SIDINGS.size():
		_sm_siding(SM_SIDINGS[i], SM_TRAINS[i])
	_sm_frame()
	# The water crane at the far platform's end, lamps along the platform between the rows, a white
	# fence between the museum and the live line.
	var wc := _w(33.5, 164.0)
	var gw: float = map.terrain_height(wc.x, wc.y)
	_mode = M_STONE
	_sm_tube(Vector3(wc.x, gw, wc.y), Vector3(wc.x, gw + 4.2, wc.y), 0.28, 8, SM_IRON)
	var arm := _w(33.5, 164.0) + _a * 3.2
	_sm_tube(Vector3(wc.x, gw + 3.9, wc.y), Vector3(arm.x, gw + 3.6, arm.y), 0.16, 6, SM_IRON)
	_sm_tube(Vector3(arm.x, gw + 3.6, arm.y), Vector3(arm.x, gw + 2.6, arm.y), 0.12, 6, SM_IRON)
	v = 170.0
	while v < 268.0:
		var lp := _w(33.6, v)
		var gl: float = map.terrain_height(lp.x, lp.y)
		_beam(Vector3(lp.x, gl, lp.y), Vector3(lp.x, gl + 4.6, lp.y), 0.14, SM_IRON)
		_mode = M_LAMP
		_prism(_square(lp, 0.22), gl + 4.6, gl + 4.9, Color(1.0, 0.92, 0.7), Color(1.0, 0.92, 0.7), M_LAMP, M_LAMP)
		_mode = M_STONE
		v += 16.0
	var d_pts: Array = SM_SIDINGS[3]
	for k in d_pts.size() - 1:
		var p0: Vector2 = d_pts[k]
		var p1: Vector2 = d_pts[k + 1]
		var dir := (p1 - p0).normalized()
		var side := Vector2(-dir.y, dir.x)
		if side.dot(_a) < 0.0:
			side = -side
		var f0 := p0 + side * 3.0
		var f1 := p1 + side * 3.0
		var gf := minf(map.terrain_height(f0.x, f0.y), map.terrain_height(f1.x, f1.y))
		_wall(f0, f1, gf - 0.2, gf + 1.9, side, SM_FENCE)
		_wall(f1, f0, gf - 0.2, gf + 1.9, -side, SM_FENCE)
	_sm_frame()
	_mode = M_STONE


## The barrel hall and its arched front on Towarowa.
func _sm_hall(g: float) -> void:
	var v0 := SM_HALL_V.x
	var v1 := SM_HALL_V.y
	var top := g + SM_HALL_WALL
	_mode = M_STONE
	# Side walls and the plain lower front and back.
	_wall(_w(0, v0), _w(0, v1), g - 0.3, top, -_a, SM_CREAM)
	_wall(_w(SM_HALL_U, v1), _w(SM_HALL_U, v0), g - 0.3, top, _a, SM_CREAM)
	_wall(_w(SM_HALL_U, v0), _w(0, v0), g - 0.3, top, -_b, SM_CREAM)
	_wall(_w(0, v1), _w(SM_HALL_U, v1), g - 0.3, top, _b, SM_CREAM)
	# The segmental arch: chord 19 m, rise 3.5 m.
	var c := SM_HALL_U * 0.5
	var rr := (c * c + SM_HALL_RISE * SM_HALL_RISE) / (2.0 * SM_HALL_RISE)
	var cy := top + SM_HALL_RISE - rr
	var steps := 10
	var arc: Array[Vector2] = []
	for k in steps + 1:
		var uu := SM_HALL_U * k / steps
		arc.append(Vector2(uu, cy + sqrt(maxf(rr * rr - (uu - c) * (uu - c), 0.0))))
	for side: Array in [[v0, -_b], [v1, _b]]:
		var vv: float = side[0]
		var o2: Vector2 = side[1]
		var n := Vector3(o2.x, 0.0, o2.y)
		var mid := _w(c, vv)
		for k in steps:
			var p0 := _w(arc[k].x, vv)
			var p1 := _w(arc[k + 1].x, vv)
			_tri(Vector3(mid.x, top, mid.y), Vector3(p0.x, arc[k].y, p0.y), Vector3(p1.x, arc[k + 1].y, p1.y), n, SM_CREAM,
					Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	# The barrel roof, a little over the walls.
	for k in steps:
		var a0 := arc[k]
		var a1 := arc[k + 1]
		var nn := Vector2(((a0.x + a1.x) * 0.5) - c, ((a0.y + a1.y) * 0.5) - cy).normalized()
		var n3 := Vector3(_a.x * nn.x, nn.y, _a.y * nn.x)
		var q0 := _w(a0.x, v0 - 0.3)
		var q1 := _w(a1.x, v0 - 0.3)
		var q2 := _w(a1.x, v1 + 0.3)
		var q3 := _w(a0.x, v1 + 0.3)
		_quad(Vector3(q0.x, a0.y + 0.05, q0.y), Vector3(q1.x, a1.y + 0.05, q1.y), Vector3(q2.x, a1.y + 0.05, q2.y),
				Vector3(q3.x, a0.y + 0.05, q3.y), n3, SM_ROOF)
	# The front: pilasters (the outer two from the ground, the rest above the canopy), the upper
	# windows, the ground floor's windows and door, the canopy, the letters, the steps.
	for k in 8:
		var pu := 0.7 + k * 2.51
		var h := cy + sqrt(maxf(rr * rr - (pu - c) * (pu - c), 0.0)) - 0.25
		var y0 := g if k == 0 or k == 7 else g + 4.5
		_lbox(pu, v0 - 0.18, 0.3, 0.18, y0, h, SM_CREAM.lightened(0.06), M_STONE)
	_mode = M_STONE
	for uu: float in [7.2, 9.5, 11.8]:
		_sm_window(uu, v0 - 0.04, 0.9, g + 6.0, g + 7.7, -1.0)
	for uu: float in [2.6, 5.0, 14.0, 16.4]:
		_sm_window(uu, v0 - 0.04, 0.9, g + 1.2, g + 3.3, -1.0)
	_sm_window(9.5, v0 - 0.04, 1.0, g + 0.7, g + 3.2, -1.0)
	_lbox(9.5, v0 - 2.0, 6.6, 2.0, g + 4.0, g + 4.45, SM_CANOPY, M_STONE, SM_CREAM_DARK)
	for s in 4:
		_lbox(9.5, v0 - 2.4 - (3 - s) * 0.45 + 0.45 * 1.5, 7.2 - s * 0.3, 0.45 * (4 - s) * 0.5 + 0.35, g - 0.3, g + 0.17 * (s + 1),
				Color("#c9c4b8"), M_STONE)
	var k_sign := 0.95 / (Neon.ROW_H * Neon.PIXEL)
	var sp := _w(9.5, v0 - 0.45)
	signs.append(["WARSZAWA GŁÓWNA", Vector3(sp.x, g + 4.95, sp.y), Vector3(-_b.x, 0.0, -_b.y), k_sign, SM_GOLD])


## A dark window on a face of constant v (the hall's front: `facing` -1 looks out of the yard).
func _sm_window(cu: float, v: float, hw: float, y0: float, y1: float, facing: float) -> void:
	var n2 := _b * facing
	var a := _w(cu - hw, v)
	var b := _w(cu + hw, v)
	_mode = M_STONE
	_quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y), Vector3(n2.x, 0.0, n2.y), SM_GLASS)


## A red-framed window on a face of constant u facing +u (the yard arm's courtyard side).
func _sm_window_v(u: float, cv: float, hw: float, y0: float, y1: float) -> void:
	var a := _w(u, cv - hw - 0.12)
	var b := _w(u, cv + hw + 0.12)
	var n := Vector3(_a.x, 0.0, _a.y)
	_quad(Vector3(a.x, y0 - 0.12, a.y), Vector3(b.x, y0 - 0.12, b.y), Vector3(b.x, y1 + 0.12, b.y), Vector3(a.x, y1 + 0.12, a.y), n, SM_CANOPY)
	var a2 := _w(u + 0.04, cv - hw)
	var b2 := _w(u + 0.04, cv + hw)
	_quad(Vector3(a2.x, y0, a2.y), Vector3(b2.x, y0, b2.y), Vector3(b2.x, y1, b2.y), Vector3(a2.x, y1, a2.y), n, SM_GLASS)


## The vehicles on one siding, from its museum end west, 1.5 m apart.
func _sm_siding(pts: Array, kinds: Array) -> void:
	var line := PackedVector2Array(pts)
	var at := 2.0
	for kind: String in kinds:
		var spec: Array = SM_STOCK[kind]
		var length: float = spec[0] + (spec[1] + 0.6 if spec[1] > 0.0 else 0.0)
		var p0 := _sm_along(line, at)
		var p1 := _sm_along(line, at + length)
		if p0.distance_to(p1) < length * 0.5:
			break
		var dir := (p1 - p0).normalized()
		var y: float = minf(map.terrain_height(p0.x, p0.y), map.terrain_height(p1.x, p1.y)) + 0.05
		_sm_vehicle(kind, p0, dir, y)
		# The car stops at an engine or a coach: its footprint (3.1 m wide, as the stock's
		# buffers) collides, and goes to the pocket bridging so two neighbours leave no slit.
		var side := Vector2(-dir.y, dir.x) * 1.55
		var p_end := p0 + dir * length
		var foot := PackedVector2Array([p0 - side, p_end - side, p_end + side, p0 + side])
		_collide(foot)
		pocket_rings.append(foot)
		at += length + 1.5


func _sm_along(line: PackedVector2Array, s: float) -> Vector2:
	var left := s
	for i in line.size() - 1:
		var seg := line[i].distance_to(line[i + 1])
		if left <= seg:
			return line[i].lerp(line[i + 1], left / seg)
		left -= seg
	var last := line[line.size() - 1]
	return last + (last - line[line.size() - 2]).normalized() * left


## One engine (with its tender) or coach, its front at p, its length along dir, on rails at y.
func _sm_vehicle(kind: String, p: Vector2, dir: Vector2, y: float) -> void:
	_o = p
	_a = dir
	_b = Vector2(-dir.y, dir.x)
	var spec: Array = SM_STOCK[kind]
	var ln: float = spec[0]
	var body := Color(spec[2])
	var cab := Color(spec[3])
	var black := Color("#1c1e20")
	_mode = M_STONE
	if kind == "coach":
		_lbox(ln * 0.5, 0.0, ln * 0.5 - 0.3, 1.45, y + 1.1, y + 3.9, body, M_STONE, Color("#9a9c9a"))
		var u := 2.0
		while u < ln - 2.0:
			for s: float in [-1.0, 1.0]:
				var a := _w(u, s * 1.5)
				var b := _w(u + 1.3, s * 1.5)
				_quad(Vector3(a.x, y + 2.3, a.y), Vector3(b.x, y + 2.3, b.y), Vector3(b.x, y + 3.3, b.y), Vector3(a.x, y + 3.3, a.y),
						Vector3(_b.x * s, 0.0, _b.y * s), SM_GLASS)
			u += 2.0
		for bu: float in [3.0, ln - 3.0]:
			_lbox(bu, 0.0, 1.4, 1.1, y + 0.15, y + 1.1, black, M_STONE)
		return
	if kind == "eu20":
		_lbox(ln * 0.5, 0.0, ln * 0.5, 1.45, y + 1.3, y + 4.1, body, M_STONE, Color("#8a6a52"))
		for s: float in [-1.0, 1.0]:
			var e := 0.0 if s < 0.0 else ln
			var a := _w(e + s * 0.05, -1.1)
			var b := _w(e + s * 0.05, 1.1)
			_quad(Vector3(a.x, y + 2.9, a.y), Vector3(b.x, y + 2.9, b.y), Vector3(b.x, y + 3.6, b.y), Vector3(a.x, y + 3.6, a.y),
					Vector3(_a.x * s, 0.0, _a.y * s), SM_GLASS)
		for bu: float in [3.2, ln - 3.2]:
			_lbox(bu, 0.0, 1.6, 1.15, y + 0.15, y + 1.3, black, M_STONE)
		var p0 := _w(ln * 0.35, 0.0)
		var p1 := _w(ln * 0.5, 0.0)
		_beam(Vector3(p0.x, y + 4.1, p0.y), Vector3(p1.x, y + 5.1, p1.y), 0.1, SM_IRON)
		return
	# A steam engine: red frame and wheels, a black boiler, a chimney and a dome, the cab; a tender.
	_lbox(ln * 0.5, 0.0, ln * 0.5, 1.1, y + 0.9, y + 1.45, SM_RED, M_STONE, black)
	var wheels := 4 if ln >= 12.0 else 3
	for k in wheels:
		var wu := 3.0 + k * (ln - 5.0) / maxf(wheels - 1, 1)
		for s: float in [-1.0, 1.0]:
			var c := _w(wu, s * 1.16)
			_disc(Vector3(c.x, y + 0.85, c.y), Vector3(_b.x * s, 0.0, _b.y * s), 0.78, 10, SM_RED)
	var b0 := _w(0.4, 0.0)
	var b1 := _w(ln * 0.7, 0.0)
	if kind == "pm3":
		# The streamlined casing over everything: a green box with a sloping nose.
		_lbox(ln * 0.5 + 1.2, 0.0, ln * 0.5 - 1.2, 1.4, y + 1.45, y + 4.2, body, M_STONE)
		_lbox(1.2, 0.0, 1.2, 1.3, y + 1.45, y + 2.9, body.darkened(0.08), M_STONE)
		var n0 := _w(0.0, -1.3)
		var n1 := _w(0.0, 1.3)
		var t0 := _w(2.4, -1.3)
		var t1 := _w(2.4, 1.3)
		var nrm := Vector3(-_a.x, 1.0, -_a.y).normalized()
		_quad(Vector3(n0.x, y + 2.9, n0.y), Vector3(n1.x, y + 2.9, n1.y), Vector3(t1.x, y + 4.2, t1.y), Vector3(t0.x, y + 4.2, t0.y), nrm, body.lightened(0.05))
	else:
		_sm_tube(Vector3(b0.x, y + 2.5, b0.y), Vector3(b1.x, y + 2.5, b1.y), 0.92, 8, body)
		_disc(Vector3(b0.x, y + 2.5, b0.y) - Vector3(_a.x, 0.0, _a.y) * 0.02, Vector3(-_a.x, 0.0, -_a.y), 0.9, 8, black.lightened(0.05))
		var ch := _w(1.6, 0.0)
		_prism(_circle(ch, 0.3, 8), y + 3.3, y + 4.4, black, black, M_STONE, M_STONE)
		var dm := _w(ln * 0.4, 0.0)
		_prism(_circle(dm, 0.42, 8), y + 3.3, y + 3.85, black, black, M_STONE, M_STONE)
		if kind == "tank":
			_lbox(ln * 0.42, 0.0, ln * 0.24, 1.35, y + 1.45, y + 2.9, cab, M_STONE)
		_lbox(ln * 0.84, 0.0, ln * 0.16, 1.4, y + 1.45, y + 4.15, cab, M_STONE)
		_lbox(ln * 0.84, 0.0, ln * 0.16 + 0.15, 1.5, y + 4.15, y + 4.3, black, M_STONE)
	for s: float in [-1.0, 1.0]:
		_lbox(-0.25, s * 0.85, 0.25, 0.18, y + 1.0, y + 1.35, black, M_STONE)
	var tl: float = spec[1]
	if tl > 0.0:
		var t0u := ln + 0.6
		_lbox(t0u + tl * 0.5, 0.0, tl * 0.5, 1.4, y + 0.95, y + 3.5, body if kind == "pm3" else black, M_STONE)
		for k in 3:
			var wu := t0u + 1.6 + k * (tl - 3.2) * 0.5
			for s: float in [-1.0, 1.0]:
				var c := _w(wu, s * 1.46)
				_disc(Vector3(c.x, y + 0.55, c.y), Vector3(_b.x * s, 0.0, _b.y * s), 0.5, 8, SM_RED.darkened(0.25))


# --- Nocny Targ: the old platforms' two canopies and the court between them ---

func _nt_frame() -> void:
	_o = NT_O
	_a = NT_A
	_b = NT_B


func _nt_gy(u: float, v: float) -> float:
	var p := NT_O + NT_A * u + NT_B * v
	return map.terrain_height(p.x, p.y)


## A coloured tube light across under a roof: a thin lit bar from v0 to v1 at u, height y.
func _nt_tube(u: float, v0: float, v1: float, y: float, col: Color) -> void:
	_mode = M_LAMP
	var a := _w(u, v0)
	var b := _w(u, v1)
	_beam(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), 0.12, col, true, M_LAMP)
	_mode = M_STONE


func _build_nocny(_site: Dictionary) -> void:
	_nt_frame()
	var ring := PackedVector2Array(NT_RING)
	_g = _ground_under(ring)
	_mode = M_STONE
	_nt_south()
	_nt_north()
	_nt_court()
	_collide(_nt_ring(NT_SOUTH.x, NT_SOUTH.y, NT_SOUTH_V.x, NT_SOUTH_V.x + 3.0))
	_collide(_nt_ring(NT_NORTH.x, NT_NORTH.y, 43.5, 46.5))
	var k_sign := 0.9 / (Neon.ROW_H * Neon.PIXEL)
	var sp := _w(-0.6, 5.5)
	var gs := _nt_gy(-0.6, 5.5)
	_beam(Vector3(sp.x, gs, sp.y), Vector3(sp.x, gs + 3.2, sp.y), 0.25, SM_IRON)
	signs.append(["NOCNY TARG", Vector3(sp.x, gs + 3.9, sp.y), Vector3(-_a.x, 0.0, -_a.y), k_sign, Color(0.4, 0.75, 1.0)])
	_sm_frame()
	_mode = M_STONE


func _nt_ring(u0: float, u1: float, v0: float, v1: float) -> PackedVector2Array:
	return PackedVector2Array([_w(u0, v0), _w(u1, v0), _w(u1, v1), _w(u0, v1)])


## The south canopy: a back wall of kiosks (graffiti outside), posts, one pitch falling to the court.
func _nt_south() -> void:
	var u0 := NT_SOUTH.x
	var u1 := NT_SOUTH.y
	var vb := NT_SOUTH_V.x
	var vf := NT_SOUTH_V.y
	var gi := 0
	var u := u0
	while u < u1 - 0.5:
		var w := minf(4.0, u1 - u)
		var g := _nt_gy(u + w * 0.5, vb + 1.5)
		# The kiosk: graffiti on its back, a lit hatch on the court side.
		var col := Color(NT_GRAFFITI[gi % NT_GRAFFITI.size()])
		_lbox(u + w * 0.5, vb + 1.5, w * 0.5, 1.5, g - 0.3, g + 3.0, col, M_STONE, Color("#3a3a3a"))
		if gi % 4 != 3:
			var ha := _w(u + 0.6, vb + 3.05)
			var hb := _w(u + w - 0.6, vb + 3.05)
			_mode = M_LAMP
			_quad(Vector3(ha.x, g + 1.1, ha.y), Vector3(hb.x, g + 1.1, hb.y), Vector3(hb.x, g + 2.4, hb.y), Vector3(ha.x, g + 2.4, ha.y),
					Vector3(_b.x, 0.0, _b.y), Color(1.0, 0.86, 0.6))
			_mode = M_STONE
		gi += 3
		u += w
	u = u0 + 1.0
	var ti := 0
	while u < u1:
		var g := _nt_gy(u, 1.0)
		for v: float in [vb + 3.4, 5.0]:
			var p := _w(u, v)
			_beam(Vector3(p.x, g - 0.2, p.y), Vector3(p.x, g + 4.3 - (v - vb) * 0.06, p.y), 0.26, SM_IRON)
		_nt_tube(u + 3.0, vb + 3.6, vf - 1.0, g + 3.55, NT_TUBES[ti % NT_TUBES.size()])
		ti += 1
		u += 6.0
	# The pitch: from the back (4.5 m) to the court's edge (3.6 m), rusty above, dark below; a
	# string of coloured tubes along the edge over the court.
	var g0 := _nt_gy((u0 + u1) * 0.5, 1.0)
	_nt_roof(u0 - 0.5, u1 + 0.5, vb - 0.5, g0 + 4.5, vf, g0 + 3.5)
	_nt_edge(u0, u1, vf + 0.1, g0 + 3.35)


## A flat pitched sheet from v0 (height y0) to v1 (height y1), u0..u1: a top and an underside.
func _nt_roof(u0: float, u1: float, v0: float, y0: float, v1: float, y1: float, edges := true) -> void:
	var a0 := _w(u0, v0)
	var a1 := _w(u1, v0)
	var b1 := _w(u1, v1)
	var b0 := _w(u0, v1)
	var slope := (y1 - y0) / (v1 - v0)
	var up := Vector3(-_b.x * slope, 1.0, -_b.y * slope).normalized()
	_mode = M_STONE
	_quad(Vector3(a0.x, y0 + 0.12, a0.y), Vector3(a1.x, y0 + 0.12, a1.y), Vector3(b1.x, y1 + 0.12, b1.y), Vector3(b0.x, y1 + 0.12, b0.y), up, NT_RUST)
	_quad(Vector3(a0.x, y0, a0.y), Vector3(a1.x, y0, a1.y), Vector3(b1.x, y1, b1.y), Vector3(b0.x, y1, b0.y), -up, NT_RUST_UNDER)
	if not edges:
		return
	# The edges, so the sheet has a thickness from the side.
	var e := Vector3(-_b.x, 0.0, -_b.y)
	_quad(Vector3(a0.x, y0, a0.y), Vector3(a1.x, y0, a1.y), Vector3(a1.x, y0 + 0.12, a1.y), Vector3(a0.x, y0 + 0.12, a0.y), e, NT_RUST_UNDER)
	_quad(Vector3(b0.x, y1, b0.y), Vector3(b1.x, y1, b1.y), Vector3(b1.x, y1 + 0.12, b1.y), Vector3(b0.x, y1 + 0.12, b0.y), -e, NT_RUST_UNDER)


## A canopy's edge lit in coloured tubes, 6 m each, along u at v.
func _nt_edge(u0: float, u1: float, v: float, y: float) -> void:
	var u := u0
	var k := 0
	while u < u1 - 0.5:
		var e := minf(u + 6.0, u1)
		var a := _w(u + 0.3, v)
		var b := _w(e - 0.3, v)
		_beam(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), 0.16, NT_TUBES[k % NT_TUBES.size()], true, M_LAMP)
		k += 1
		u = e


## The north canopy: two gables side by side on two rows of posts, stalls down the middle.
func _nt_north() -> void:
	var u0 := NT_NORTH.x
	var u1 := NT_NORTH.y
	var v0 := NT_NORTH_V.x
	var v1 := NT_NORTH_V.y
	var vm := (v0 + v1) * 0.5
	var g := _nt_gy((u0 + u1) * 0.5, vm)
	var ridge1 := (v0 + vm) * 0.5
	var ridge2 := (vm + v1) * 0.5
	for k in 2:
		var ra: float = [v0, vm][k]
		var rr: float = [ridge1, ridge2][k]
		var rb: float = [vm, v1][k]
		_nt_roof(u0, u1, ra, g + 3.7, rr, g + 5.4, false)
		_nt_roof(u0, u1, rb, g + 3.7, rr, g + 5.4, false)
	var u := u0 + 2.0
	var ti := 0
	while u < u1 - 1.0:
		var gp := _nt_gy(u, vm)
		for v: float in [ridge1, ridge2]:
			var p := _w(u, v)
			_beam(Vector3(p.x, gp - 0.2, p.y), Vector3(p.x, g + 5.4, p.y), 0.26, SM_IRON)
		_nt_tube(u + 3.0, v0 + 1.0, vm - 0.5, g + 3.6, NT_TUBES[ti % NT_TUBES.size()])
		_nt_tube(u + 3.0, vm + 0.5, v1 - 1.0, g + 3.6, NT_TUBES[(ti + 2) % NT_TUBES.size()])
		ti += 1
		u += 6.0
	_nt_edge(u0, u1, v0 - 0.1, g + 3.55)
	_nt_edge(u0, u1, v1 + 0.1, g + 3.55)
	# Bulb strings across the court to the south canopy's edge.
	var gs0 := _nt_gy(70.0, 20.0)
	u = u0 + 2.0
	while u < NT_SOUTH.y - 2.0:
		var a := _w(u, NT_SOUTH_V.y + 0.1)
		var b := _w(u, v0 - 0.1)
		var ya := gs0 + 3.3
		var yb := g + 3.55
		_beam(Vector3(a.x, ya, a.y), Vector3(b.x, yb, b.y), 0.04, SM_IRON)
		_mode = M_LAMP
		for k in range(1, 12):
			var f := k / 12.0
			var q := a.lerp(b, f)
			var y := lerpf(ya, yb, f) - 0.09
			_prism(_square(q, 0.08), y, y + 0.12, Color(1.0, 0.85, 0.5), Color(1.0, 0.85, 0.5), M_LAMP, M_LAMP)
		_mode = M_STONE
		u += 6.0
	# Stalls along the middle, back to back, hatches out to both sides.
	var si := 0
	u = u0 + 4.0
	while u < u1 - 4.0:
		if si % 6 != 5:
			var gs := _nt_gy(u, vm)
			var col := Color(NT_STALLS[si % NT_STALLS.size()])
			_lbox(u, vm, 2.0, 1.5, gs - 0.3, gs + 2.8, col, M_STONE, col.darkened(0.25))
			for s: float in [-1.0, 1.0]:
				var ha := _w(u - 1.4, vm + s * 1.53)
				var hb := _w(u + 1.4, vm + s * 1.53)
				var n := _b * s
				_mode = M_LAMP
				_quad(Vector3(ha.x, gs + 1.1, ha.y), Vector3(hb.x, gs + 1.1, hb.y), Vector3(hb.x, gs + 2.3, hb.y), Vector3(ha.x, gs + 2.3, ha.y),
						Vector3(n.x, 0.0, n.y), Color(1.0, 0.86, 0.6))
				_mode = M_STONE
		si += 1
		u += 6.0


## The court on the old track bed: painted benches along it, tables, a food truck at the gate.
func _nt_court() -> void:
	var bench := ["#e8407a", "#2fb5c9", "#f2c230", "#3fae5a", "#7a4fc9", "#ef7a2c"]
	var k := 0
	var u := 6.0
	while u < 90.0:
		var g := _nt_gy(u, 12.0)
		_lbox(u, 12.0, 1.6, 0.45, g - 0.2, g + 0.85, Color(bench[k % bench.size()]), M_STONE)
		var gt := _nt_gy(u + 4.0, 20.0)
		_lbox(u + 4.0, 20.0, 0.7, 0.7, gt - 0.2, gt + 0.75, Color("#2e3235"), M_STONE)
		k += 1
		u += 8.0
	var gf := _nt_gy(4.0, 22.0)
	_lbox(4.0, 22.0, 3.2, 1.2, gf + 0.3, gf + 3.0, Color("#eeeeea"), M_STONE)
	for wu: float in [2.0, 6.2]:
		_lbox(wu, 22.0, 0.45, 1.25, gf - 0.1, gf + 0.6, Color("#1c1e20"), M_STONE)
	var ha := _w(2.6, 20.78)
	var hb := _w(5.4, 20.78)
	_mode = M_LAMP
	_quad(Vector3(ha.x, gf + 1.5, ha.y), Vector3(hb.x, gf + 1.5, hb.y), Vector3(hb.x, gf + 2.5, hb.y), Vector3(ha.x, gf + 2.5, ha.y),
			Vector3(-_b.x, 0.0, -_b.y), Color(1.0, 0.86, 0.6))
	_mode = M_STONE


# --- Kolejowa: the old railway warehouses at 8/10, the pinball museum at 8a, the teal club ---

## From F's photos (2026-11-07, ~/Documents/warsaw-needed-photos/kolejowa/): long low warehouses
## of dark brick under grey roofs on brackets along the street (KOLEJOWA 8/10 on the front); the
## grey plastered one with blind arches where the pinball museum is (parody FLIPEROWNIA); the teal
## club box with a black banner (parody ODESSKA). Found by their OpenStreetMap outlines' middles.
const KJ_PARTS := [
	[Vector2(-3002.0, 964.0), "brick"],
	[Vector2(-3037.0, 1014.0), "brick"],
	[Vector2(-3043.0, 983.0), "pinball"],
	[Vector2(-3093.0, 997.0), "club"],
]
## Kolejowa's line here, for which side of each warehouse looks at the street.
const KJ_STREET := [Vector2(-3136.0, 986.0), Vector2(-3059.0, 961.0), Vector2(-3023.0, 949.0), Vector2(-2915.0, 912.0)]
const KJ_BRICK := Color("#6e3d2e")
const KJ_PLASTER := Color("#a6a49e")
const KJ_TEAL := Color("#1d9da3")
const KJ_ROOF := Color("#5d6164")
const KJ_DOOR := Color("#3a2c26")


func _find_kolejowa() -> void:
	var rings: Array = []
	var parts: Array = []
	for bld in data["buildings"]:
		var q := _pts(bld["p"])
		if q.size() < 3:
			continue
		var c := _centre(q)
		for kp: Array in KJ_PARTS:
			if c.distance_to(kp[0]) < 3.0:
				rings.append(q)
				parts.append([q, kp[1]])
	if rings.is_empty():
		return
	_add_site("kolejowa", rings)
	if not sites.is_empty() and sites[-1]["key"] == "kolejowa":
		sites[-1]["parts"] = parts


func _kj_street_side(ring: PackedVector2Array) -> int:
	var best := 0
	var bd := INF
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		if a.distance_to(b) < 6.0:
			continue
		var m := (a + b) * 0.5 + _out(ring, a, b) * 2.0
		var d := INF
		for k in KJ_STREET.size() - 1:
			d = minf(d, Geometry2D.get_closest_point_to_segment(m, KJ_STREET[k], KJ_STREET[k + 1]).distance_to(m))
		var d_in := INF
		for k in KJ_STREET.size() - 1:
			d_in = minf(d_in, Geometry2D.get_closest_point_to_segment((a + b) * 0.5, KJ_STREET[k], KJ_STREET[k + 1]).distance_to((a + b) * 0.5))
		if d < d_in and d < bd:
			bd = d
			best = i
	return best


func _build_kolejowa(site: Dictionary) -> void:
	for part: Array in site.get("parts", []):
		var raw: PackedVector2Array = part[0]
		var ring := _simplify(raw, 0.6)
		if ring.size() < 3:
			ring = raw
		_g = _ground_under(ring)
		var g := _g
		var kind: String = part[1]
		var wall := KJ_BRICK if kind == "brick" else (KJ_PLASTER if kind == "pinball" else KJ_TEAL)
		var h := 4.6 if kind != "club" else 4.2
		_mode = M_STONE
		_prism(ring, g - 0.3, g + h, wall, KJ_ROOF, M_STONE, M_STONE)
		# The roof standing out over the walls (on brackets, in the photos), a shallow ridge cap.
		var eave: Array = Geometry2D.offset_polygon(ring, 0.7 if kind != "club" else 0.35)
		if not eave.is_empty():
			var er: PackedVector2Array = eave[0]
			_prism(er, g + h, g + h + 0.25, KJ_ROOF.darkened(0.1), KJ_ROOF, M_STONE, M_STONE)
		# The car's walls on the mapped outline (8/10 shares a party wall: a simplified edge
		# would open a slit), handed to the pocket bridging as `_collide_raw` does.
		_collide(raw)
		pocket_rings.append(raw)
		var si := _kj_street_side(ring)
		var a := ring[si]
		var b := ring[(si + 1) % ring.size()]
		var d := (b - a).normalized()
		var o := _out(ring, a, b)
		var ln := a.distance_to(b)
		var n3 := Vector3(o.x, 0.0, o.y)
		if kind == "brick":
			var t := 4.0
			while t < ln - 3.0:
				var p0 := a + d * (t - 1.4) + o * 0.05
				var p1 := a + d * (t + 1.4) + o * 0.05
				_quad(Vector3(p0.x, g, p0.y), Vector3(p1.x, g, p1.y), Vector3(p1.x, g + 3.0, p1.y), Vector3(p0.x, g + 3.0, p0.y), n3, KJ_DOOR)
				t += 9.0
		elif kind == "pinball":
			var t := 3.0
			var k := 0
			while t < ln - 2.0:
				var at := a + d * t
				if k % 3 == 1:
					_arch_panel(at, d, o, 0.9, g, g + 2.2, Color("#2f3a40"), 0.06, M_STONE)
				else:
					_arch_panel(at, d, o, 1.1, g + 0.9, g + 2.6, KJ_PLASTER.darkened(0.12), 0.04, M_STONE)
				k += 1
				t += 3.6
			var sp := a + d * (ln * 0.5) + o * 0.3
			var ks := 0.6 / (Neon.ROW_H * Neon.PIXEL)
			signs.append(["FLIPEROWNIA", Vector3(sp.x, g + 3.6, sp.y), n3, ks, Color(1.0, 0.3, 0.75)])
		else:
			# The black banner over most of the street side, the name on it.
			var p0 := a + d * (ln * 0.15) + o * 0.06
			var p1 := a + d * (ln * 0.85) + o * 0.06
			_quad(Vector3(p0.x, g + 0.6, p0.y), Vector3(p1.x, g + 0.6, p1.y), Vector3(p1.x, g + 3.7, p1.y), Vector3(p0.x, g + 3.7, p0.y), n3, Color("#1a1c1d"))
			var sp := a + d * (ln * 0.5) + o * 0.3
			var ks := 0.7 / (Neon.ROW_H * Neon.PIXEL)
			signs.append(["ODESSKA", Vector3(sp.x, g + 2.2, sp.y), n3, ks, Color(0.45, 1.0, 0.75)])
	_mode = M_STONE


# --- Sądy na Lesznie -----------------------------------------------------------------------

## GUGiK's roof tiers in the named footprint, measured from its lowest terrain sample.
## Each row ends at a depth v. Its spans give the start, end and roof height along u.
const SAD_ORIGIN := Vector2(-2237.1, -762.2)
const SAD_AXIS := Vector2(69.3, -36.3)
const SAD_FRONT := 26.0
const SAD_TOWER := 28.3
const SAD_HIGH := 30.5
const SAD_RETURN := 26.6
const SAD_REAR := 23.2
const SAD_REAR_END := 24.6
const SAD_COLUMNS := [0.0, 4.4, 9.5, 10.0, 16.5, 25.0, 33.5, 35.0, 50.5, 53.5, 61.5, 70.0, 76.1, 77.0, 82.7, 86.0]
const SAD_PLAN := [
	[0.4, [[0.0, 4.4, SAD_TOWER], [82.7, 86.0, SAD_TOWER]]],
	[8.2, [[0.0, 4.4, SAD_TOWER], [4.4, 82.7, SAD_FRONT], [82.7, 86.0, SAD_TOWER]]],
	[10.5, [[0.0, 86.0, SAD_FRONT]]],
	[12.4, [[0.0, 10.0, SAD_FRONT], [25.0, 61.5, SAD_FRONT], [77.0, 86.0, SAD_FRONT]]],
	[27.5, [[0.0, 10.0, SAD_FRONT], [25.0, 35.0, SAD_FRONT], [50.5, 61.5, SAD_FRONT], [77.0, 86.0, SAD_FRONT]]],
	[36.5, [[0.0, 86.0, SAD_HIGH]]],
	[42.5, [[16.5, 70.0, SAD_HIGH]]],
	[77.8, [[16.5, 33.5, SAD_HIGH], [53.5, 70.0, SAD_HIGH]]],
	[79.6, [[16.5, 70.0, SAD_RETURN]]],
	[89.0, [[0.0, 86.0, SAD_RETURN]]],
	[105.5, [[0.0, 9.5, SAD_RETURN], [76.1, 86.0, SAD_RETURN]]],
	[111.0, [[0.0, 9.5, SAD_RETURN], [9.5, 76.1, SAD_REAR], [76.1, 86.0, SAD_RETURN]]],
	[121.0, [[0.0, 4.4, SAD_REAR_END], [4.4, 82.7, SAD_REAR], [82.7, 86.0, SAD_REAR_END]]],
]
## Limestone, darker gallery stone and painted frames from the street obliques.
const SAD_WALL := Color("#dcd6c9")
const SAD_ACCENT := Color("#a39a8b")
const SAD_FRAME := Color("#8b867b")
const SAD_ROOF := Color("#7d7f8c")
const SAD_SOFFIT := Color("#a8a094")
const SAD_SOLIDARNOSCI_BAYS := [
	-0.12, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
	1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.12,
]
const SAD_ATTIC_BAYS := [
	-0.32, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
	1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
	1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.32,
]
const SAD_GALLERY_BAYS := [-1.6, 1, -1.9, 1, -1.9, 1, -1.6]
## Ogrodowa's rear wing has close-set groups split by broad piers at the middle levels.
const SAD_OGRODOWA_BAYS := [
	-0.34, 1, 1, 1, 1, -0.85, 1, 1, 1, 1, 1, 1, 1, -0.85, 1, 1, 1, 1, 1, 1, 1,
	-0.85, 1, 1, 1, 1, 1, 1, -0.85, 1, 1, 1, 1, 1, 1, -0.85, 1, 1, 1, 1, 1, 1,
	-0.85, 1, 1, 1, 1, 1, 1, 1, -0.85, 1, 1, 1, 1, -0.34,
]
const SAD_OGRODOWA_GROUND := [
	-0.45, 1, 1, 1, 1, 1, 1, 1, 1, -2.35, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
	-2.35, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -2.35, 1, 1, 1, 1, 1, 1, 1, 1, -0.45,
]
const SAD_OGRODOWA_ENTRIES := [-8.45, 2.35, -10, 2.35, -10, 2.35, -8.45]
enum SadFace { COURT, BLANK_END, SOLIDARNOSCI, OGRODOWA, CORNER }


## Replace the named LoD2 run with the court wings and keep the mapped perimeter collision.
func _build_sad_okregowy(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	_o = SAD_ORIGIN
	_a = SAD_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x) + _a * 0.014
	_sad_okregowy_roof_fittings()
	_sad_okregowy_rear_bay()
	_sad_okregowy_massing()
	_collide(outline)


## Place service caps on the roof spans so the flat planes pick up the reference's small shadows.
func _sad_okregowy_roof_fittings() -> void:
	for at: Vector2 in [Vector2(6.3, 11.0), Vector2(30.0, 20.0), Vector2(56.0, 18.2), Vector2(81.0, 15.0)]:
		_lbox(at.x, at.y, 1.25, 0.85, _g + SAD_FRONT - 0.02, _g + SAD_FRONT + 0.65, PAL_ROOF_PALE)
	for at: Vector2 in [Vector2(13.0, 32.0), Vector2(40.0, 31.4), Vector2(74.0, 33.2),
			Vector2(24.1, 53.0), Vector2(27.3, 71.0), Vector2(63.0, 51.0), Vector2(60.1, 72.5)]:
		_lbox(at.x, at.y, 1.7, 1.0, _g + SAD_HIGH - 0.02, _g + SAD_HIGH + 0.88, PAL_ROOF_PALE)
	for u: float in [39.5, 48.0]:
		_lbox(u, 108.4, 1.6, 1.25, _g + SAD_REAR - 0.02, _g + SAD_REAR + 1.2, PAL_ROOF_GREY)


## Round off the projecting bay inside the long rear court, under the Ogrodowa roof line.
func _sad_okregowy_rear_bay() -> void:
	var bay := _lpoly([[35.8, 105.55], [36.4, 104.1], [38.7, 102.7], [51.5, 102.7],
			[53.0, 103.7], [53.4, 105.55]])
	_prism(bay, _g - 0.55, _g + 22.9, SAD_WALL, SAD_ROOF, M_STONE, M_STONE)


## Cap the occupied spans and draw the height difference at each boundary. Coalesce adjacent
## edges of the same height so windows stay in step across each uninterrupted facade.
func _sad_okregowy_massing() -> void:
	var rows: Array[Array] = []
	var depths: Array[float] = [0.0]
	var plan_origin := _o
	var east := _a
	var south := _b
	for band: Array in SAD_PLAN:
		var v0 := depths[-1]
		var v1: float = band[0]
		depths.append(v1)
		var heights: Array[float] = []
		heights.resize(SAD_COLUMNS.size() - 1)
		heights.fill(0.0)
		for span: Array in band[1]:
			var u0: float = span[0]
			var u1: float = span[1]
			var top: float = span[2]
			_cap(_urect(u0, u1, v0, v1), _g + top, SAD_ROOF)
			for k in range(SAD_COLUMNS.find(u0), SAD_COLUMNS.find(u1)):
				heights[k] = top
		rows.append(heights)
	for across: bool in [true, false]:
		var fixed: Array = depths if across else SAD_COLUMNS
		var along: Array = SAD_COLUMNS if across else depths
		for line in fixed.size():
			var previous := Vector2.ZERO
			var start := 0
			for cell in along.size():
				var sides := Vector2.ZERO
				if cell < along.size() - 1:
					if line > 0:
						sides.x = rows[line - 1][cell] if across else rows[cell][line - 1]
					if line < fixed.size() - 1:
						sides.y = rows[line][cell] if across else rows[cell][line]
				if sides == previous:
					continue
				if previous.x != previous.y:
					var axis := east if across else south
					var origin: Vector2 = plan_origin + (south if across else east) * float(fixed[line])
					var from := origin + axis * float(along[start])
					var to := origin + axis * float(along[cell])
					if (previous.x < previous.y) == across:
						var swap := from
						from = to
						to = swap
					var top := maxf(previous.x, previous.y)
					var bottom := minf(previous.x, previous.y)
					var face := SadFace.COURT
					if is_equal_approx(top, SAD_TOWER) or is_equal_approx(top, SAD_REAR_END):
						face = SadFace.CORNER
					elif across and line == 1:
						face = SadFace.SOLIDARNOSCI
					elif across and line == fixed.size() - 1:
						face = SadFace.OGRODOWA
					elif not across and (line == 0 or line == fixed.size() - 1):
						face = SadFace.BLANK_END
					_sad_okregowy_shell(from, to, bottom, top, face)
				start = cell
				previous = sides


## Dress the public gallery elevation and keep the court wings and rear in flat panes.
func _sad_okregowy_shell(from: Vector2, to: Vector2, bottom: float, top: float, face: SadFace) -> void:
	var width := kit_front(from, to)
	var y0 := _g + (bottom if bottom > 0.0 else -0.55)
	var y1 := _g + top
	if bottom > 0.0:
		if width > 2.0 and top - bottom > 1.0:
			kit_ledge(0.22, width - 0.22, y1 - 0.48, 0.29, PAL_PALE_CONCRETE, 0.21)
		_wall(from, to, y0, y1, _b, SAD_WALL)
		return
	match face:
		SadFace.SOLIDARNOSCI:
			_sad_okregowy_portal(width)
			y0 = _g + 5.4
			kit_cornice(0.52, width - 0.52, y1 - 0.5, PAL_WHITE_STONE, 0.38, 0.57)
			kit_shade(0.03, width - 0.03, y1 - 0.92, 0.26, SAD_WALL)
			kit_flat(width / 3.0)
			var bays := kit_rhythm(0.0, width, SAD_SOLIDARNOSCI_BAYS)
			kit_casements(bays, [_g + 7.25, _g + 12.05, _g + 16.85], 2.55, 0.68,
					SAD_FRAME, PAL_GLASS_DARK, Bars.MULLION)
			var attic := kit_rhythm(0.0, width, SAD_ATTIC_BAYS)
			kit_face(0.07)
			kit_casements(attic, [_g + 21.95], 2.65, 0.28, SAD_FRAME, PAL_GLASS_DARK, Bars.NONE, false)
			kit_face(0.0)
			kit_ledge(0.3, width - 0.3, _g + 21.45, 0.32, PAL_WHITE_STONE, 0.26)
			_wall(from + _b * 0.042, to + _b * 0.042, _g + 21.77, _g + 24.76, _b, SAD_ACCENT.darkened(0.34))
		SadFace.OGRODOWA:
			kit_ledge(0.22, width - 0.22, y1 - 0.47, 0.31, PAL_WHITE_STONE, 0.27)
			kit_ledge(0.22, width - 0.22, y0, _g + 1.3 - y0, SAD_ACCENT, 0.12)
			kit_shade(0.22, width - 0.22, y1 - 0.49, 0.22, SAD_WALL)
			kit_shade(0.22, width - 0.22, _g + 4.48, 0.24, SAD_WALL)
			var bays := kit_rhythm(0.0, width, SAD_OGRODOWA_BAYS)
			kit_panes(bays, [_g + 5.38, _g + 8.59, _g + 12.11, _g + 15.33, _g + 18.49],
					0.93, 1.50, PAL_GLASS_STEEL)
			var after := 0
			for size: int in [4, 7, 7, 6, 6, 6, 7]:
				after += size
				var centre := (bays[after - 1] + bays[after]) * 0.5
				kit_pilaster(centre, _g + 4.84, y1 - 0.79, PAL_PALE_CONCRETE, 0.58, 0.09)
			var ground := kit_rhythm(0.0, width, SAD_OGRODOWA_GROUND)
			kit_panes(ground, [_g + 1.75], 0.77, 1.35, PAL_GLASS_DARK)
			kit_ledge(0.22, width - 0.22, _g + 4.5, 0.32, SAD_ACCENT, 0.22)
			for u in kit_rhythm(0.0, width, SAD_OGRODOWA_ENTRIES):
				kit_door(u, _g + 0.65, 3.5, 1.32, SAD_ACCENT, PAL_BRONZE)
		SadFace.CORNER:
			if width > 2.2:
				kit_ledge(0.22, width - 0.22, y1 - 0.47, 0.31, PAL_WHITE_STONE, 0.27)
				kit_ledge(0.22, width - 0.22, y0, _g + 1.3 - y0, SAD_ACCENT, 0.12)
			if width > 2.2 and width < 5.0:
				var bay := kit_rhythm(0.0, width, [1])
				if is_equal_approx(top, SAD_REAR_END):
					kit_panes(bay, [_g + 2.0], 1.36, 19.5, PAL_GLASS_DARK)
				else:
					kit_casements(bay, [_g + 2.25, _g + 5.80, _g + 9.35, _g + 12.90,
							_g + 16.45, _g + 20.0, _g + 23.55], 1.8, 0.64,
							SAD_FRAME, PAL_GLASS_DARK, Bars.MULLION)
		SadFace.COURT:
			if width > 3.2:
				# The court wings use one aligned opening per masonry module.
				var rhythm: Array[float] = [-0.22]
				for i in maxi(1, roundi(width / 2.9)):
					rhythm.append(1.0)
				rhythm.append(-0.22)
				var bays := kit_rhythm(0.0, width, rhythm)
				var sills := [_g + 1.9, _g + 5.5, _g + 9.1, _g + 12.7, _g + 16.3, _g + 19.9]
				if top > 24.0:
					sills.append(_g + 23.5)
				if is_equal_approx(top, SAD_HIGH):
					sills.append(_g + 27.1)
				kit_panes(bays, sills, 1.42, 2.1, PAL_GLASS_DARK)
		SadFace.BLANK_END:
			if width > 2.2:
				kit_ledge(0.22, width - 0.22, y1 - 0.47, 0.31, PAL_WHITE_STONE, 0.27)
				kit_ledge(0.22, width - 0.22, y0, _g + 1.3 - y0, SAD_ACCENT, 0.12)
	_wall(from, to, y0, y1, _b, SAD_WALL)


## Recess the original public front under the stone slab and give each doorway group its
## own steps. The continuous backing wall, return cheeks and soffit close the recess.
func _sad_okregowy_portal(width: float) -> void:
	var base := _g - 0.55
	var underside := _g + 5.4
	var depth := -2.3
	kit_face(depth)
	kit_ledge(0.03, width - 0.03, base, _g + 0.52 - base, SAD_ACCENT, 0.10)
	kit_shade(0.03, width - 0.03, underside - 0.03, 0.34, SAD_SOFFIT)
	for u in kit_rhythm(0.0, width, SAD_GALLERY_BAYS):
		for offset: float in [-1.44, 1.44]:
			var door := u + offset
			kit_door(door, _g + 1.12, 3.35, 0.99, SAD_ACCENT, PAL_BRONZE)
			_kquad(door - 0.69, door + 0.69, _g + 3.75, _g + 4.22,
					depth + 0.10, PAL_GLASS_DARK, M_PAVILION)
		for i in 4:
			var v := depth + float(i) * 0.73
			var tread := _g + 1.12 - float(i) * 0.21
			_ubox(u - 4.3, u + 4.3, v, v + 0.73, base, tread, PAL_WARM_GRANITE)
	kit_face(0.0)
	kit_ledge(0.28, width - 0.28, underside + 0.02, 0.58, PAL_WARM_GRANITE, 0.24)
	_soffit(_urect(0.0, width, depth, 0.0), underside, SAD_SOFFIT)
	_wall(_w(0.0, depth), _w(width, depth), base, underside, _b, SAD_SOFFIT)
	_wall(_w(0.0, 0.0), _w(0.0, depth), base, underside, _a, SAD_WALL)
	_wall(_w(width, depth), _w(width, 0.0), base, underside, -_a, SAD_WALL)

# --- Generation Park X and Z (Towarowa 28 / Prosta 36, Rondo Daszyńskiego) ---------------------

## Generation Park X (11 storeys, 37.3 m) and Generation Park Z (13 storeys / 43.9 m stepping to
## 16 storeys / 53.8 m), the two 2017-2019 light-stone-grid office blocks flanking Generation Park
## Y (which keeps its own TOWERS entry `gpy` and draws the decked roof terraces on X and Z roofs).
## Spec: docs/landmarks/specs/generation_park_xz.md; references: Street View frames and 3D Tiles.
## Shared plan frame: GPXZ_U along Prosta/Łucka (ENE), GPXZ_V along Wronia/Towarowa (SSE).
const GPXZ_U := Vector2(0.963, -0.268)
const GPXZ_V := Vector2(0.268, 0.963)
const GPXZ_Z_TOP_AT := Vector2(-2687.0, 286.0)
const GPXZ_Z_TOP_H := 53.8
const GPXZ_X_H := 37.3
const GPXZ_Z_H := 43.9
const GPXZ_GROUND_H := 4.3
const GPXZ_FIRST_H := 7.6
const GPXZ_STOREY := 3.3
const GPXZ_BAY := 4.8
const GPXZ_BAND_H := 0.72
const GPXZ_BAND_PROUD := 0.22
const GPXZ_PIER_W := 0.62
const GPXZ_PIER_PROUD := 0.27
const GPXZ_CORNER_R := 0.34
const GPXZ_PARAPET_H := 1.0
const GPXZ_PARAPET_IN := 0.35
const GPXZ_PARAPET_OUT := 0.28
## Palette constants measured from docs/landmarks/specs/generation_park_xz.md and Street View refs.
const GPXZ_STONE := Color("#d3d4d0")        # light grey stone grid: piers, bands, parapets
const GPXZ_BACK := Color("#232a32")         # dark recessed backing and thin mullions behind panes
const GPXZ_GLASS := Color("#33506f")        # office glazing for X and Z body (matches Y)
const GPXZ_GLASS_TOP := Color("#2b4560")    # darker office glazing on Z's 53.8 m top
const GPXZ_BAND1 := Color("#4f6f64")        # X first-floor green-tinted glass band
const GPXZ_GROUND := Color("#3d4146")       # X recessed dark grey ground floor
const GPXZ_DOOR := Color("#5a5f64")         # X grey garage and service doors
const GPXZ_ROOF := Color("#8d969c")         # flat light grey roof membrane (matches Y)
const GPXZ_PLANT := Color("#6f767b")        # low rooftop plant boxes
const GPXZ_CANOPY := Color("#c9ccce")       # Z lobby thin flat canopy
const GPXZ_SHOP := Color("#2e4860")         # ground-floor shopfront and double-height lobby glass
const GPXZ_SIGN_BG := Color("#1e2328")      # dark fascia panel behind roof and café signs
const GPXZ_WHITE := Color("#f4f6f8")        # white parody bank name `cyti` (M_LAMP)
const GPXZ_CAFE_TXT := Color("#ffe6b8")     # warm cream parody café sign `KAWKA` (M_LAMP)
## Terrace centres drawn by `gpy` (skyline.gd): rooftop plant boxes stay well clear (> 3 m).
const GPXZ_TERRACES := [Vector2(-2605.0, 300.0), Vector2(-2654.0, 268.0), Vector2(-2687.0, 286.0)]
## Simplified stroke definitions for lowercase `cyti` and uppercase `KAWKA` built in M_LAMP geometry
## so letters read cleanly by day, glow at night, and add zero extra nodes or neon-atlas rows.
## Each glyph: [advance_in_h, Array of [x0, y0, x1, y1]] in multiples of letter height.
const GPXZ_GLYPHS := {
	"c": [0.68, [[0.0, 0.0, 0.20, 0.72], [0.0, 0.52, 0.58, 0.72], [0.0, 0.0, 0.58, 0.20]]],
	"y": [0.68, [[0.0, 0.26, 0.20, 0.72], [0.38, -0.20, 0.58, 0.72], [0.0, 0.22, 0.58, 0.40], [0.02, -0.20, 0.58, -0.02]]],
	"t": [0.58, [[0.14, 0.0, 0.34, 1.00], [0.0, 0.54, 0.50, 0.72], [0.14, 0.0, 0.50, 0.18]]],
	"i": [0.28, [[0.0, 0.0, 0.20, 0.68], [0.0, 0.80, 0.20, 0.98]]],
	"K": [0.72, [[0.0, 0.0, 0.20, 1.0], [0.16, 0.40, 0.40, 0.60], [0.34, 0.52, 0.58, 1.0], [0.34, 0.0, 0.58, 0.48]]],
	"A": [0.74, [[0.0, 0.0, 0.20, 1.0], [0.42, 0.0, 0.62, 1.0], [0.0, 0.80, 0.62, 1.0], [0.0, 0.36, 0.62, 0.54]]],
	"W": [0.94, [[0.0, 0.0, 0.18, 1.0], [0.32, 0.0, 0.50, 0.66], [0.64, 0.0, 0.82, 1.0], [0.0, 0.0, 0.82, 0.20]]],
}


## Finds Generation Park X, Generation Park Z, and Z's 53.8 m top part from centrum.json and
## registers them as one site `gpxz` whose zone is both outlines offset 1.0 m (clear of Y).
func _find_gpxz() -> void:
	var x_raw := _landmark("Generation Park X")
	if x_raw.size() < 3:
		push_error("gpxz: landmark outline 'Generation Park X' is missing from centrum.json")
	var z_raw := _landmark("Generation Park Z")
	if z_raw.size() < 3:
		push_error("gpxz: landmark outline 'Generation Park Z' is missing from centrum.json")
	var z_top_raw := PackedVector2Array()
	for bld: Dictionary in data.get("buildings", []):
		if absf(float(bld["h"]) - GPXZ_Z_TOP_H) > 0.3:
			continue
		var q := _pts(bld["p"])
		if q.size() >= 3 and Geometry2D.is_point_in_polygon(GPXZ_Z_TOP_AT, q):
			z_top_raw = q
			break
	if z_top_raw.size() < 3:
		push_error("gpxz: 53.8 m top building holding (-2687, 286) is missing from centrum.json")
	var zones: Array = []
	if x_raw.size() >= 3:
		var zx := _largest(Geometry2D.offset_polygon(x_raw, 1.0, Geometry2D.JOIN_MITER))
		if zx.size() >= 3:
			zones.append(zx)
	if z_raw.size() >= 3:
		var zz := _largest(Geometry2D.offset_polygon(z_raw, 1.0, Geometry2D.JOIN_MITER))
		if zz.size() >= 3:
			zones.append(zz)
	if zones.is_empty():
		return
	_add_site("gpxz", zones)
	if not sites.is_empty() and sites[-1]["key"] == "gpxz":
		sites[-1]["x_raw"] = x_raw
		sites[-1]["z_raw"] = z_raw
		sites[-1]["z_top_raw"] = z_top_raw


## Starts a kit_front along edge a->b oriented so _b points along outward normal `out`.
func _gpxz_front_edge(a: Vector2, b: Vector2, out: Vector2) -> float:
	var dir := (b - a).normalized()
	if Vector2(-dir.y, dir.x).dot(out) < 0.0:
		return kit_front(b, a)
	return kit_front(a, b)


## Simplifies an OSM outline into clean rectilinear edges without small revolving-door bumps.
func _gpxz_clean(raw: PackedVector2Array, tol := 1.35) -> PackedVector2Array:
	var ring := _simplify(raw, tol)
	return ring if ring.size() >= 3 else raw


## Places full-height stone corner posts aligned to the site's (GPXZ_U, GPXZ_V) frame at every
## vertex of `ring` from `y0` to `y1`, slightly prouder than piers and bands to prevent z-fighting.
func _gpxz_corners(ring: PackedVector2Array, y0: float, y1: float) -> void:
	var ua := GPXZ_U.normalized()
	var vb := GPXZ_V.normalized()
	var r := GPXZ_CORNER_R
	for p in ring:
		var sq := PackedVector2Array([
			p - ua * r - vb * r,
			p + ua * r - vb * r,
			p + ua * r + vb * r,
			p - ua * r + vb * r,
		])
		_prism(sq, y0, y1, GPXZ_STONE, GPXZ_STONE.darkened(0.08), M_STONE, M_STONE)


## Draws the characteristic stone-grid facade on one edge: full-height stone piers every ~GPXZ_BAY m
## and two kit_panes glazing strips per bay per storey with a thin dark mullion gap between them.
## `skip_u` (if x < y) leaves an opening (e.g. a double-height lobby or tall entrance) clear for
## heights below `skip_y`.
func _gpxz_face_grid(a: Vector2, b: Vector2, out: Vector2, y_sills: Array[float], pane_h: float,
		pier_y0: float, pier_y1: float, glass: Color, skip_u := Vector2(-1.0, -1.0), skip_y := -INF,
		pier_full_ground := false, ground_y0 := 0.0) -> void:
	var w := _gpxz_front_edge(a, b, out)
	if w < 1.8:
		return
	var margin := 0.55
	var usable := w - 2.0 * margin
	if usable < 0.8:
		return
	var bays := maxi(1, roundi(usable / GPXZ_BAY))
	var step := usable / float(bays)
	var half_gap := 0.06
	# Intermediate vertical stone piers (proud 0.27 m > 0.22 m bands so front faces never share a plane).
	for k in range(1, bays):
		var pu := margin + float(k) * step
		var in_skip := skip_u.x < skip_u.y and pu > skip_u.x + 0.15 and pu < skip_u.y - 0.15
		var py0 := ground_y0 if (pier_full_ground and not in_skip) else (skip_y if in_skip else pier_y0)
		if pier_y1 - py0 > 0.5:
			_kbox(pu - GPXZ_PIER_W * 0.5, pu + GPXZ_PIER_W * 0.5, -0.02, GPXZ_PIER_PROUD, py0, pier_y1, GPXZ_STONE)
	# Two glass panes per bay on every storey, separated by a thin 12 cm dark mullion reveal.
	var clear_w := step - GPXZ_PIER_W - 0.08
	var pane_w := maxf(0.4, (clear_w - 2.0 * half_gap) * 0.5)
	var all_cols: Array[float] = []
	var unskipped_cols: Array[float] = []
	for k in bays:
		var bc := margin + (float(k) + 0.5) * step
		var p_lo := bc - (pane_w * 0.5 + half_gap)
		var p_hi := bc + (pane_w * 0.5 + half_gap)
		all_cols.append(p_lo)
		all_cols.append(p_hi)
		if not (skip_u.x < skip_u.y and bc > skip_u.x - 0.1 and bc < skip_u.y + 0.1):
			unskipped_cols.append(p_lo)
			unskipped_cols.append(p_hi)
	var low_rows: Array[float] = []
	var high_rows: Array[float] = []
	for sy in y_sills:
		if skip_u.x < skip_u.y and sy < skip_y - 0.1:
			low_rows.append(sy)
		else:
			high_rows.append(sy)
	if not high_rows.is_empty():
		kit_panes(all_cols, high_rows, pane_w, pane_h, glass, 0.05)
	if not low_rows.is_empty() and not unskipped_cols.is_empty():
		kit_panes(unskipped_cols, low_rows, pane_w, pane_h, glass, 0.05)


## Draws the green-tinted first-floor glass band (4.3-7.6 m) on one edge of X in M_STONE so it
## keeps its green tint (#4f6f64) with the piers and thin mullions reading cleanly across it.
func _gpxz_x_band1(a: Vector2, b: Vector2, out: Vector2, y0: float, y1: float, skip_u := Vector2(-1.0, -1.0)) -> void:
	var w := _gpxz_front_edge(a, b, out)
	if w < 1.8:
		return
	var margin := 0.55
	var usable := w - 2.0 * margin
	if usable < 0.8:
		return
	var bays := maxi(1, roundi(usable / GPXZ_BAY))
	var step := usable / float(bays)
	var half_gap := 0.06
	var pane_w := maxf(0.4, (step - GPXZ_PIER_W - 0.08 - 2.0 * half_gap) * 0.5)
	var keep := _mode
	_mode = M_STONE
	for k in bays:
		var bc := margin + (float(k) + 0.5) * step
		if skip_u.x < skip_u.y and bc > skip_u.x - 0.1 and bc < skip_u.y + 0.1:
			continue
		for s: float in [-1.0, 1.0]:
			var u := bc + s * (pane_w * 0.5 + half_gap)
			_wall(_w(u - pane_w * 0.5, 0.05), _w(u + pane_w * 0.5, 0.05), y0, y1, _b, GPXZ_BAND1)
	_mode = keep


## Builds a 1.0 m solid stone parapet with a crisp coping along every outer edge of `ring` at
## `roof_y` (extending GPXZ_PARAPET_OUT over the piers so the roofline reads razor-straight with
## no pier teeth, and GPXZ_PARAPET_IN inward so it stays clear of Y's 1.5 m-inset roof terraces).
## When `clip_against` is non-empty, only outer edges outside `clip_against` receive a parapet.
func _gpxz_parapet(ring: PackedVector2Array, roof_y: float, clip_against := PackedVector2Array()) -> void:
	var top := roof_y + GPXZ_PARAPET_H
	var keep := _mode
	_mode = M_STONE
	if clip_against.size() < 3:
		var outer := _ring_out(ring, GPXZ_PARAPET_OUT)
		var inner := _inset_ring(ring, GPXZ_PARAPET_IN)
		_prism(outer, roof_y, top, GPXZ_STONE, Color(0, 0, 0, 0), M_STONE)
		for i in inner.size():
			var a := inner[i]
			var b := inner[(i + 1) % inner.size()]
			_wall(a, b, roof_y, top, -_out(inner, a, b), GPXZ_STONE.darkened(0.08))
		_strip(inner, outer, top, GPXZ_STONE.lightened(0.05))
		kit_ledge_ring(outer, top - 0.16, 0.16, GPXZ_STONE.lightened(0.08), 0.08)
		_mode = keep
		return
	# Exposed edges of `ring` minus `clip_against` (Z's 43.9 m east/north wing around the 53.8 m top).
	for piece: PackedVector2Array in Geometry2D.clip_polygons(ring, clip_against):
		if piece.size() < 3 or Geometry2D.is_polygon_clockwise(piece):
			continue
		for i in piece.size():
			var a := piece[i]
			var b := piece[(i + 1) % piece.size()]
			var ln := a.distance_to(b)
			if ln < 0.8:
				continue
			var out := _out(piece, a, b)
			var mid := (a + b) * 0.5
			# Only outer perimeter edges (just outside `ring`), never the seam against `clip_against`.
			if Geometry2D.is_point_in_polygon(mid + out * 0.4, ring):
				continue
			var w := _gpxz_front_edge(a, b, out)
			var u0 := 0.1 if Geometry2D.is_point_in_polygon(_w(0.0, 0.0) - _a * 0.3, clip_against) else -GPXZ_PARAPET_OUT
			var u1 := w - 0.1 if Geometry2D.is_point_in_polygon(_w(w, 0.0) + _a * 0.3, clip_against) else w + GPXZ_PARAPET_OUT
			if u1 - u0 < 0.5:
				continue
			_kbox(u0, u1, -GPXZ_PARAPET_IN, GPXZ_PARAPET_OUT, roof_y, top, GPXZ_STONE)
			kit_ledge(u0, u1, top - 0.16, 0.16, GPXZ_STONE.lightened(0.08), GPXZ_PARAPET_OUT + 0.08)
	_mode = keep


## Places a low grey rooftop plant box (size_u x size_v x h) centred at `world_c` aligned to
## (GPXZ_U, GPXZ_V), after verifying it sits at least 3.0 m clear of every `gpy` terrace point.
func _gpxz_plant(world_c: Vector2, roof_y: float, size_u: float, size_v: float, h: float) -> void:
	var hu := size_u * 0.5
	var hv := size_v * 0.5
	var ua := GPXZ_U.normalized()
	var vb := GPXZ_V.normalized()
	var poly := PackedVector2Array([
		world_c - ua * hu - vb * hv,
		world_c + ua * hu - vb * hv,
		world_c + ua * hu + vb * hv,
		world_c - ua * hu + vb * hv,
	])
	for tp: Vector2 in GPXZ_TERRACES:
		if _dist_to_ring(tp, poly) < 3.0 or Geometry2D.is_point_in_polygon(tp, poly):
			return
	_prism(poly, roof_y, roof_y + h, GPXZ_PLANT, GPXZ_PLANT.darkened(0.14), M_STONE, M_STONE)
	kit_ledge_ring(poly, roof_y + h - 0.18, 0.18, GPXZ_PLANT.lightened(0.08), 0.08)


## Draws a word of built M_LAMP letters on the current kit_front, centred at `u_mid` with baseline
## `y_base`, letter height `h`, standing on a thin dark backing panel anchored to the wall so no
## letter stroke floats or z-fights. Readers looking from +v see left-to-right along -u.
func _gpxz_word(word: String, u_mid: float, y_base: float, h: float, col: Color, face_v: float,
		with_backing := true) -> void:
	var total := 0.0
	for i in word.length():
		var g: Array = GPXZ_GLYPHS.get(word[i], [])
		if not g.is_empty():
			total += float(g[0]) * h
			if i > 0:
				total += 0.12 * h
	if total <= 0.0:
		return
	var back_v := face_v + 0.03
	if with_backing:
		_kbox(u_mid - total * 0.5 - 0.45, u_mid + total * 0.5 + 0.45, face_v - 0.04, back_v,
				y_base - 0.25 * h, y_base + 1.15 * h, GPXZ_SIGN_BG, M_STONE)
	var cursor := u_mid + total * 0.5
	var keep := _mode
	_mode = M_LAMP
	for i in word.length():
		var g: Array = GPXZ_GLYPHS.get(word[i], [])
		if g.is_empty():
			continue
		var adv := float(g[0]) * h
		var x_left := cursor
		for box: Array in g[1]:
			var u1 := x_left - float(box[0]) * h
			var u0 := x_left - float(box[2]) * h
			var y0 := y_base + float(box[1]) * h
			var y1 := y_base + float(box[3]) * h
			_kbox(u0, u1, back_v - 0.02, back_v + 0.09, y0, y1, col, M_LAMP)
		cursor -= adv + 0.12 * h
	_mode = keep


## Draws a shop bay and its scheduled glass face 3 cm in front.
func _gpxz_shop(u: float, y0: float, y1: float, hw: float, trim: Color, glass: Color) -> void:
	kit_shop_bay(u, y0, y1, hw, trim, glass)
	var keep := _mode
	_mode = _retail_glass(u, y0)
	_wall(_w(u - hw + 0.04, _face + 0.08), _w(u + hw - 0.04, _face + 0.08), y0 + 0.04, y1 - 0.02, _b, glass)
	_mode = keep


## Main builder for Generation Park X and Z (`gpxz`).
func _build_gpxz(site: Dictionary) -> void:
	kit_use(Use.OFFICE)
	var x_raw: PackedVector2Array = site.get("x_raw", PackedVector2Array())
	var z_raw: PackedVector2Array = site.get("z_raw", PackedVector2Array())
	var z_top_raw: PackedVector2Array = site.get("z_top_raw", PackedVector2Array())
	if x_raw.size() >= 3:
		_gpxz_build_x(x_raw)
		_collide(x_raw)
	if z_raw.size() >= 3:
		_gpxz_build_z(z_raw, z_top_raw)
		_collide(z_raw)
	_mode = M_STONE


## Builds Generation Park X: inset dark ground floor with garage doors every ~9 m and tall glazed
## entrances, flush green-tinted first-floor glass band, nine storeys of light stone grid over
## paired blue-grey panes, top-storey SE corner `cyti` signs on both faces, flat roof at +37.3 m
## with 1.0 m stone parapet and low plant boxes clear of Y's terrace.
func _gpxz_build_x(x_raw: PackedVector2Array) -> void:
	var ring := _gpxz_clean(x_raw, 1.35)
	var g := _ground_under(x_raw)
	_g = g
	var ua := GPXZ_U.normalized()
	var vb := GPXZ_V.normalized()
	var roof_y := g + GPXZ_X_H
	var g_top := g + GPXZ_GROUND_H
	var f1_top := g + GPXZ_FIRST_H
	# Ground floor inset 1.2 m in dark grey (#3d4146) under the overhanging first-floor soffit.
	var ground_ring := _largest(Geometry2D.offset_polygon(ring, -1.2, Geometry2D.JOIN_MITER))
	if ground_ring.size() < 3:
		ground_ring = ring
	_mode = M_STONE
	_prism(ground_ring, g - 0.5, g_top, GPXZ_GROUND, Color(0, 0, 0, 0), M_STONE)
	_soffit(ring, g_top, GPXZ_STONE.darkened(0.24))
	# Upper body prism (4.3-37.3 m): dark charcoal backing wall so recessed panes and thin mullions pop,
	# capped cleanly at exact roof slab top g + 37.3 m in roof membrane #8d969c.
	_prism(ring, g_top, roof_y, GPXZ_BACK, GPXZ_ROOF, M_STONE, M_STONE)
	# Upper corner stone posts (4.3 m to just under roof cap) and solid full-depth ground-floor
	# corner blocks anchoring the 1.2 m overhang cleanly to the pavement (no skinny stilt corners).
	_gpxz_corners(ring, g_top + 0.02, roof_y - 0.08)
	# Identify key faces: south Prosta end (out ~ +v, len ~17.5 m) and long east Wronia face (out ~ +u, len ~90 m).
	var south_i := _edge_facing(ring, vb, 12.0)
	var east_i := _edge_facing(ring, ua, 60.0)
	# Storey bands: full kit_ledge_ring on floors 2..10 (7.6 to 34.0 m) plus top edge band.
	var office_sills: Array[float] = []
	for fl in 9:
		var y_line := f1_top + float(fl) * GPXZ_STOREY
		kit_ledge_ring(ring, y_line, GPXZ_BAND_H, GPXZ_STONE, GPXZ_BAND_PROUD)
		office_sills.append(y_line + GPXZ_BAND_H + 0.05)
	kit_ledge_ring(ring, roof_y - GPXZ_BAND_H, GPXZ_BAND_H, GPXZ_STONE, GPXZ_BAND_PROUD)
	var pane_h := GPXZ_STOREY - GPXZ_BAND_H - 0.1
	# Ground-floor band at 4.3 m drawn per edge so the 6 m tall south entrance passes cleanly through it.
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var ln := a.distance_to(b)
		if ln < 1.5:
			continue
		var w := _gpxz_front_edge(a, b, out)
		var ent_skip := Vector2(-1.0, -1.0)
		if i == south_i:
			# Tall 6 m x 8 m glazed entrance at the south end (Prosta face).
			var ec := w * 0.5
			ent_skip = Vector2(ec - 4.0, ec + 4.0)
			# Flush stone portal cheeks back to the recessed ground wall so the entrance sits solid.
			_kbox(ec - 4.45, ec - 4.0, -1.25, 0.2, g - 0.5, g + 6.3, GPXZ_STONE)
			_kbox(ec + 4.0, ec + 4.45, -1.25, 0.2, g - 0.5, g + 6.3, GPXZ_STONE)
			_kbox(ec - 4.45, ec + 4.45, -1.25, 0.2, g + 6.0, g + 6.3, GPXZ_STONE)
			_gpxz_shop(ec, g, g + 6.0, 3.9, GPXZ_STONE, GPXZ_SHOP)
			# Split 4.3 m band either side of the entrance.
			if ec - 4.45 > 0.45:
				kit_ledge(0.35, ec - 4.45, g_top, GPXZ_BAND_H, GPXZ_STONE, GPXZ_BAND_PROUD)
			if w - (ec + 4.45) > 0.45:
				kit_ledge(ec + 4.45, w - 0.35, g_top, GPXZ_BAND_H, GPXZ_STONE, GPXZ_BAND_PROUD)
		else:
			if w > 0.9:
				kit_ledge(0.35, w - 0.35, g_top, GPXZ_BAND_H, GPXZ_STONE, GPXZ_BAND_PROUD)
		# First-floor green-tinted glass band (4.3-7.6 m) and 9 office storeys above (7.6-37.3 m).
		_gpxz_x_band1(a, b, out, g_top + GPXZ_BAND_H + 0.04, f1_top - 0.04, ent_skip)
		_gpxz_face_grid(a, b, out, office_sills, pane_h, g_top + 0.05, roof_y - 0.05, GPXZ_GLASS, ent_skip, f1_top)
		# Ground-floor substantial full-depth stone piers framing recessed garage bays (sv_x bottom row).
		if ln >= 8.0:
			var n_sup := maxi(2, roundi(w / 9.0))
			for k in range(1, n_sup):
				var su := w * float(k) / float(n_sup)
				if ent_skip.x < ent_skip.y and su > ent_skip.x - 1.2 and su < ent_skip.y + 1.2:
					continue
				_kbox(su - 0.55, su + 0.55, -1.24, 0.25, g - 0.5, g_top - 0.03, GPXZ_STONE)
			# End return piers anchoring the recessed corners cleanly back to the ground wall.
			if i != south_i:
				_kbox(0.05, 1.15, -1.24, 0.25, g - 0.5, g_top - 0.03, GPXZ_STONE)
				_kbox(w - 1.15, w - 0.05, -1.24, 0.25, g - 0.5, g_top - 0.03, GPXZ_STONE)
		# East (Wronia) face: wide recessed grey garage doors every 9 m plus a glazed north-end lobby bay.
		if i == east_i:
			var n_gar := maxi(1, floori((w - 14.0) / 9.0))
			kit_face(-1.2)
			for k in n_gar:
				var du := 5.5 + float(k) * 9.0
				if du + 3.4 < w - 10.0:
					kit_door(du, g, 3.2, 2.9, GPXZ_GROUND.darkened(0.18), GPXZ_DOOR)
			# Glazed north-end street entrance on Wronia (Street View sv_x bottom-right).
			if w > 18.0:
				_gpxz_shop(w - 6.0, g, g_top - 0.2, 3.4, GPXZ_STONE, GPXZ_SHOP)
			kit_face(0.0)
	# Parody bank name `cyti` (white, lowercase, M_LAMP, 1.75 m tall) on a dark top-storey frieze
	# panel at the SE corner (both Prosta south face and Wronia east face, sv_x top & 3D Tiles h315).
	var sign_y := roof_y - 2.25
	if south_i >= 0:
		var sa := ring[south_i]
		var sb := ring[(south_i + 1) % ring.size()]
		var sw := _gpxz_front_edge(sa, sb, _out(ring, sa, sb))
		# Dark top-storey frieze across the south end (as in sv_x top-right) with bold white `cyti`.
		_kbox(0.45, sw - 0.45, 0.06, 0.24, roof_y - 2.55, roof_y - GPXZ_BAND_H - 0.03, GPXZ_SIGN_BG, M_STONE)
		_gpxz_word("cyti", minf(5.0, sw * 0.36), sign_y, 1.75, GPXZ_WHITE, 0.26, false)
	if east_i >= 0:
		var ea := ring[east_i]
		var eb := ring[(east_i + 1) % ring.size()]
		var ew := _gpxz_front_edge(ea, eb, _out(ring, ea, eb))
		var se_near_start := _w(0.0, 0.0).dot(vb) > _w(ew, 0.0).dot(vb)
		var su := 5.2 if se_near_start else ew - 5.2
		_kbox(su - 4.4, su + 4.4, 0.06, 0.24, roof_y - 2.55, roof_y - GPXZ_BAND_H - 0.03, GPXZ_SIGN_BG, M_STONE)
		_gpxz_word("cyti", su, sign_y, 1.75, GPXZ_WHITE, 0.26, false)
	# Roof parapet (1.0 m) and low plant boxes on the north head and south end (> 20 m from Y's terrace).
	_gpxz_parapet(ring, roof_y)
	var base_o := Vector2(-2650.0, 280.0)
	_gpxz_plant(base_o + ua * 35.0 + vb * -16.0, roof_y, 7.0, 3.5, 2.2)
	_gpxz_plant(base_o + ua * 48.5 + vb * 56.0, roof_y, 3.5, 6.5, 2.0)


## Builds Generation Park Z: 13-storey body (43.9 m) stepping to 16 storeys (53.8 m) at the west
## part, light stone grid over paired blue panes (darker on the top 3 storeys), clear M_PAVILION
## shopfronts all round, double-height glazed lobby with thin flat canopy and tie-rods on the plaza
## corner, `KAWKA` café sign, flat roofs at +43.9 m and +53.8 m with parapets and plant boxes.
func _gpxz_build_z(z_raw: PackedVector2Array, z_top_raw: PackedVector2Array) -> void:
	var ring := _gpxz_clean(z_raw, 1.35)
	var top_ring := _gpxz_clean(z_top_raw, 0.5) if z_top_raw.size() >= 3 else PackedVector2Array()
	var g := _ground_under(z_raw)
	_g = g
	var ua := GPXZ_U.normalized()
	var vb := GPXZ_V.normalized()
	var g_top := g + GPXZ_GROUND_H
	var f1_top := g + GPXZ_FIRST_H
	var roof_y := g + GPXZ_Z_H
	var top_g := _ground_under(z_top_raw) if z_top_raw.size() >= 3 else g
	var top_roof_y := top_g + GPXZ_Z_TOP_H
	# Main Z prism (0-43.9 m) capped cleanly at exact roof slab top g + 43.9 m.
	_mode = M_STONE
	_prism(ring, g - 0.5, roof_y, GPXZ_BACK, GPXZ_ROOF, M_STONE, M_STONE)
	_gpxz_corners(ring, g - 0.5, roof_y - 0.08)
	# Identify main street/plaza faces: west Towarowa face (out ~ -u, len ~33 m) and south plaza
	# lobby face (longest south-facing edge with largest v, i.e. the SW plaza front ~25.6 m).
	var west_i := _edge_facing(ring, -ua, 20.0)
	var lobby_i := -1
	var lobby_v := -INF
	var south_cafe_i := -1
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var ln := a.distance_to(b)
		if ln < 12.0:
			continue
		var out := _out(ring, a, b)
		if out.dot(vb) > 0.8:
			var mv := ((a + b) * 0.5).dot(vb)
			if mv > lobby_v:
				lobby_v = mv
				lobby_i = i
	for i in ring.size():
		if i == lobby_i:
			continue
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		if a.distance_to(b) >= 18.0 and _out(ring, a, b).dot(vb) > 0.8:
			south_cafe_i = i
	# Storey bands for Z body (floors 2..12: 7.6 to 40.6 m) plus the 43.9 m roof edge band.
	var body_sills: Array[float] = [g_top + GPXZ_BAND_H + 0.05]
	for fl in range(1, 12):
		var y_line := g_top + float(fl) * GPXZ_STOREY
		kit_ledge_ring(ring, y_line, GPXZ_BAND_H, GPXZ_STONE, GPXZ_BAND_PROUD)
		body_sills.append(y_line + GPXZ_BAND_H + 0.05)
	var pane_h := GPXZ_STOREY - GPXZ_BAND_H - 0.1
	# Dress every face of Z body: ground-floor shopfronts, double-height lobby + canopy, café sign, grid.
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var ln := a.distance_to(b)
		if ln < 1.5:
			continue
		var w := _gpxz_front_edge(a, b, out)
		var lobby_skip := Vector2(-1.0, -1.0)
		if i == lobby_i:
			# Double-height (0-7.6 m) glazed lobby across the central/west 16 m of the plaza face,
			# with a thin 1.5 m deep, 0.3 m thick flat canopy and diagonal tie-rods over the doors.
			var l0 := maxf(1.2, w * 0.5 - 8.0)
			var l1 := minf(w - 1.2, w * 0.5 + 8.0)
			lobby_skip = Vector2(l0, l1)
			var lb_bays := 3
			var lb_step := (l1 - l0) / float(lb_bays)
			for k in lb_bays:
				var uc := l0 + (float(k) + 0.5) * lb_step
				_gpxz_shop(uc, g, f1_top - 0.05, lb_step * 0.46, GPXZ_STONE, GPXZ_SHOP)
			# Thin flat canopy (#c9ccce, 1.8 m deep, 0.32 m thick) and diagonal tie-rods (sv_z top row).
			var c0 := l0 + 0.3
			var c1 := l1 - 0.3
			_kbox(c0, c1, 0.02, 1.82, g + 3.8, g + 4.12, GPXZ_CANOPY, M_STONE)
			var n_rods := 6
			for k in n_rods:
				var ru := lerpf(c0 + 0.6, c1 - 0.6, float(k) / float(n_rods - 1))
				var p_out := _w(ru, 1.66)
				var p_wall := _w(ru, 0.04)
				_beam(Vector3(p_out.x, g + 4.12, p_out.y), Vector3(p_wall.x, g + 6.0, p_wall.y), 0.07, GPXZ_CANOPY, false)
			# Split 4.3 m storey band on the non-lobby portions of this face.
			if l0 > 0.5:
				kit_ledge(0.35, l0 - 0.05, g_top, GPXZ_BAND_H, GPXZ_STONE, GPXZ_BAND_PROUD)
			if w - l1 > 0.5:
				kit_ledge(l1 + 0.05, w - 0.35, g_top, GPXZ_BAND_H, GPXZ_STONE, GPXZ_BAND_PROUD)
		else:
			if i == west_i and w > 14.0:
				# Towarowa face: double-height lobby return on its southmost bay, shopfronts & café on the rest.
				var south_at_start := _w(0.0, 0.0).dot(vb) > _w(w, 0.0).dot(vb)
				var r0 := 0.55 if south_at_start else w - 7.5
				var r1 := 7.5 if south_at_start else w - 0.55
				lobby_skip = Vector2(r0, r1)
				_gpxz_shop((r0 + r1) * 0.5, g, f1_top - 0.05, (r1 - r0) * 0.46, GPXZ_STONE, GPXZ_SHOP)
				_kbox(r0 + 0.3, r1 - 0.3, 0.02, 1.52, g + 3.8, g + 4.12, GPXZ_CANOPY, M_STONE)
				if south_at_start:
					kit_ledge(r1 + 0.05, w - 0.35, g_top, GPXZ_BAND_H, GPXZ_STONE, GPXZ_BAND_PROUD)
				else:
					kit_ledge(0.35, r0 - 0.05, g_top, GPXZ_BAND_H, GPXZ_STONE, GPXZ_BAND_PROUD)
			elif w > 0.9:
				kit_ledge(0.35, w - 0.35, g_top, GPXZ_BAND_H, GPXZ_STONE, GPXZ_BAND_PROUD)
		# Ground-floor glazed shopfronts (kit_shop_bay + M_PAVILION) in every non-lobby bay.
		var margin := 0.55
		var usable := w - 2.0 * margin
		if usable >= 1.4:
			var bays := maxi(1, roundi(usable / GPXZ_BAY))
			var step := usable / float(bays)
			for k in bays:
				var bc := margin + (float(k) + 0.5) * step
				if lobby_skip.x < lobby_skip.y and bc > lobby_skip.x - 0.1 and bc < lobby_skip.y + 0.1:
					continue
				_gpxz_shop(bc, g, g_top - 0.25, maxf(0.4, (step - GPXZ_PIER_W - 0.12) * 0.5), GPXZ_STONE, GPXZ_SHOP)
		# Parody café sign `KAWKA` over a bay on Towarowa (sv_z bottom) and on the south Prosta-side face.
		if i == west_i and w > 16.0:
			var mid_u := w * 0.55 if _w(0.0, 0.0).dot(vb) > _w(w, 0.0).dot(vb) else w * 0.45
			_gpxz_word("KAWKA", mid_u, g + 3.35, 0.9, GPXZ_CAFE_TXT, GPXZ_BAND_PROUD)
		elif i == south_cafe_i:
			_gpxz_word("KAWKA", w * 0.5, g + 3.35, 0.9, GPXZ_CAFE_TXT, GPXZ_BAND_PROUD)
		# Office grid (4.3-43.9 m) with piers running down to ground between shop bays.
		_gpxz_face_grid(a, b, out, body_sills, pane_h, g_top + 0.05, roof_y - 0.05, GPXZ_GLASS,
				lobby_skip, f1_top, true, g - 0.5)
	# Parapet on Z's exposed 43.9 m roof edges (clipped against Z's 53.8 m top so nothing z-fights).
	_gpxz_parapet(ring, roof_y, top_ring)
	# Z's 53.8 m top part (storeys 14-16, 43.9-53.8 m) with the same stone grid and darker glass #2b4560.
	if top_ring.size() < 3:
		return
	_mode = M_STONE
	_prism(top_ring, roof_y, top_roof_y, GPXZ_BACK.darkened(0.18), GPXZ_ROOF, M_STONE, M_STONE)
	_gpxz_corners(top_ring, roof_y + 0.06, top_roof_y - 0.08)
	var top_sills: Array[float] = []
	for fl in 3:
		var y_line := roof_y + float(fl) * GPXZ_STOREY
		kit_ledge_ring(top_ring, y_line, GPXZ_BAND_H, GPXZ_STONE, GPXZ_BAND_PROUD)
		top_sills.append(y_line + GPXZ_BAND_H + 0.05)
	kit_ledge_ring(top_ring, top_roof_y - GPXZ_BAND_H, GPXZ_BAND_H, GPXZ_STONE, GPXZ_BAND_PROUD)
	for i in top_ring.size():
		var a := top_ring[i]
		var b := top_ring[(i + 1) % top_ring.size()]
		var out := _out(top_ring, a, b)
		if a.distance_to(b) < 1.5:
			continue
		_gpxz_face_grid(a, b, out, top_sills, pane_h, roof_y + 0.06, top_roof_y - 0.05, GPXZ_GLASS_TOP)
	_gpxz_parapet(top_ring, top_roof_y)
	# Three low grey plant boxes (3 x 6 m, 2.2 m tall) on Z's 53.8 m roof, > 12 m clear of (-2687, 286).
	var base_o := Vector2(-2650.0, 280.0)
	_gpxz_plant(base_o + ua * -52.0 + vb * 2.0, top_roof_y, 6.0, 3.0, 2.2)
	_gpxz_plant(base_o + ua * -52.0 + vb * -9.5, top_roof_y, 6.0, 3.0, 2.2)
	_gpxz_plant(base_o + ua * -21.0 + vb * -8.0, top_roof_y, 6.0, 3.0, 2.2)


# --- City Gate, Wolska ------------------------------------------------------------------------

## Read from the Wolska and south obliques: cool slab edges against blue and teal glass.
const CITY_GATE_STONE := Color("#d8dedd")
const CITY_GATE_BODY := Color("#475961")
const CITY_GATE_TEAL := Color("#6d9996")
const CITY_GATE_FRAME := Color("#39474d")
const CITY_GATE_PLINTH := Color("#394244")
const CITY_GATE_ROOF := Color("#5c6063")
const CITY_GATE_AT := Vector2(-2839.4, -368.55)
const CITY_GATE_AXIS := Vector2(114.0, -32.0)
const CITY_GATE_WING_TOP := 29.6
const CITY_GATE_MAIN_TOP := 52.2
const CITY_GATE_CROWN_TOP := 56.7

## North bow, east return and folded south wall in the mapped frontage frame.
const CITY_GATE_NORTH := [[-60.0, 2.8], [-53.0, -5.0], [-45.0, -11.2], [-36.9, -15.4],
		[-26.2, -18.4], [-15.0, -19.5], [-3.0, -18.3], [7.0, -14.9], [18.1, -8.3], [26.4, -8.3]]
const CITY_GATE_EAST := [[59.2, -8.1], [59.0, 1.8], [56.1, 5.8], [51.1, 7.7], [41.7, 5.4], [30.0, 2.4]]
const CITY_GATE_SOUTH := [[26.4, 7.4], [1.8, 7.2], [-5.3, 4.2], [-14.5, 7.7], [-35.0, 8.1], [-58.9, 8.1]]


# Edge order follows the bow from west to east, then returns along the south folds.
const CITY_GATE_BASE_BAYS := [[1, 1, 1], [1, 1, 1], [1, 1, 1], [1, 1, 1, 1], [1, 1, 1, 1],
		[1, 1, 1, 1], [1, 1, 1, 1], [1, 1, 1, 1], [1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
		[1, 1, 1], [1, 1], [1, 1], [1, 1, 1], [1, 1, 1, 1], [1, 1],
		[1, 1, 1, 1, 1, 1, 1], [1, 1, 1], [1, 1.45, 1], [1, 1, 1, 1, 1, 1],
		[1, 1, 1, 1, 1, 1, 1], [1, 1]]
const CITY_GATE_UPPER_BAYS := [[1, 1, 1], [1, 1, 1], [1, 1, 1], [1, 1, 1, 1], [1, 1, 1, 1],
		[1, 1, 1, 1], [1, 1, 1, 1], [1, 1, 1, 1], [1, 1, 1], [1, 1, 1, 1, 1, 1],
		[1, 1, 1, 1, 1, 1, 1], [1, 1, 1], [1, 1.45, 1], [1, 1, 1, 1, 1, 1],
		[1, 1, 1, 1, 1, 1, 1], [1, 1]]


## Build the low east end and tall bow together so the terraces step within the mapped outline.
func _build_city_gate(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	kit_front(CITY_GATE_AT, CITY_GATE_AT + CITY_GATE_AXIS)
	var base := _lpoly(CITY_GATE_NORTH + CITY_GATE_EAST + CITY_GATE_SOUTH)
	var upper := _lpoly(CITY_GATE_NORTH + CITY_GATE_SOUTH)
	_city_gate_mass(base, upper)
	_city_gate_crown()
	_city_gate_plant()
	_city_gate_glazing(base, upper)
	_collide(outline)


## The continuous lower body carries the glass bow and leaves a roof deck over the east wing.
func _city_gate_mass(base: PackedVector2Array, upper: PackedVector2Array) -> void:
	_mode = M_STONE
	_prism(base, _g - 0.7, _g + 4.6, PAL_DARK_STEEL, Color.TRANSPARENT)
	_prism(base, _g + 4.6, _g + CITY_GATE_WING_TOP, CITY_GATE_BODY, CITY_GATE_ROOF)
	_prism(upper, _g + CITY_GATE_WING_TOP, _g + CITY_GATE_MAIN_TOP, CITY_GATE_BODY, CITY_GATE_ROOF)
	_parapet(_ring_out(upper, -0.25), _g + CITY_GATE_MAIN_TOP, 0.55, CITY_GATE_STONE)
	# The exposed eastern deck needs coping only beyond the tall body.
	var east_deck := _lpoly([CITY_GATE_NORTH[-1]] + CITY_GATE_EAST + [CITY_GATE_SOUTH[0]])
	_parapet(_ring_out(east_deck, -0.3), _g + CITY_GATE_WING_TOP, 0.48, CITY_GATE_STONE)


## Keep the bowed curtain wall above the lower street bays and the folded turquoise ribbons.
func _city_gate_glazing(base: PackedVector2Array, upper: PackedVector2Array) -> void:
	var low_step := (CITY_GATE_WING_TOP - 4.6) / 7.0
	var high_step := (CITY_GATE_MAIN_TOP - CITY_GATE_WING_TOP) / 6.0
	for i in base.size():
		var a := base[i]
		var b := base[(i + 1) % base.size()]
		var width := kit_front_out(a, b, _out(base, a, b))
		kit_flat(width + 1.0)
		var rhythm: Array = CITY_GATE_BASE_BAYS[i]
		var bays := kit_rhythm(0.0, width, rhythm)
		var half := width / rhythm.size() * 0.405
		var glass := CITY_GATE_TEAL if _b.y > 0.15 else PAL_GLASS_STEEL.lightened(0.13)
		var dressed := i in [2, 3, 4, 5, 6, 7, 8, 9, 16, 19, 20]
		var door := bays.size() / 2 if i == 19 else -1
		if dressed:
			var skip: Array[Vector2i] = []
			if door >= 0:
				skip.append(Vector2i(door, 0))
				var u := bays[door]
				kit_door(u, _g - 0.08, 3.35, 1.25, CITY_GATE_STONE, PAL_GLASS_NAVY)
				_kquad(u - 1.05, u + 1.05, _g + 0.34, _g + 3.10, 0.10, glass, M_PAVILION)
			kit_casements(bays, [_g + 0.44], 3.47, half, CITY_GATE_FRAME, glass, Bars.MULLION,
					false, Color.TRANSPARENT, skip)
			kit_ledge(0.025, width - 0.025, _g - 0.04, 0.30, CITY_GATE_PLINTH, 0.12)
			kit_shade(0.02, width - 0.02, _g + 4.58, 0.28, CITY_GATE_FRAME)
		else:
			kit_panes(bays, [_g + 0.44], half * 2.0, 3.47, glass)
		for floor_index in 7:
			var y := _g + 4.6 + floor_index * low_step
			_kquad(0.0, width, y + 0.06, y + 1.04, 0.055, CITY_GATE_STONE)
			var sill := y + 1.25
			if dressed and floor_index < 3:
				kit_casements(bays, [sill], low_step - 1.48, half, CITY_GATE_FRAME, glass,
						Bars.NONE, false)
			elif not dressed and floor_index < 3:
				kit_panes(bays, [sill], half * 2.0, low_step - 1.48, glass)
			else:
				kit_panes([width * 0.5], [sill], width - 0.10, low_step - 1.48, glass)
			if floor_index > 0 and i in [3, 5, 7, 9, 16, 19, 20]:
				kit_shade(0.02, width - 0.02, y + 0.04, 0.12, CITY_GATE_BODY)
		# Only the low eastern wing has an exposed cornice at this level.
		if i in range(9, 16):
			kit_shade(0.02, width - 0.02, _g + CITY_GATE_WING_TOP - 0.025, 0.19, CITY_GATE_BODY)

	for i in upper.size():
		var a := upper[i]
		var b := upper[(i + 1) % upper.size()]
		var width := kit_front_out(a, b, _out(upper, a, b))
		kit_flat(width + 1.0)
		var curtain := i in [3, 4, 5, 6, 7, 9, 11, 12, 15]
		var rhythm: Array = CITY_GATE_UPPER_BAYS[i]
		var bays := kit_rhythm(0.0, width, rhythm)
		var glass := CITY_GATE_TEAL if _b.y > 0.15 else PAL_GLASS_STEEL.lightened(0.14)
		for floor_index in 6:
			var y := _g + CITY_GATE_WING_TOP + floor_index * high_step
			if not curtain:
				_kquad(0.0, width, y + 0.06, y + 1.04, 0.055, CITY_GATE_STONE)
			var sill := y + (0.16 if curtain else 1.16)
			var pane_h := high_step - (0.49 if curtain else 1.37)
			if floor_index == 5 and i in [8, 11, 12, 13]:
				kit_casements(bays, [sill], pane_h - 0.09, width / rhythm.size() * 0.41,
						CITY_GATE_FRAME, glass, Bars.MULLION, false)
			else:
				kit_panes([width * 0.5], [sill], width - 0.09, pane_h, glass)
		kit_shade(0.02, width - 0.02, _g + CITY_GATE_MAIN_TOP - 0.025, 0.18, CITY_GATE_BODY)


## A pale roofhouse rises over the dark deck and has a short south-facing window slot.
func _city_gate_crown() -> void:
	var ring := _lpoly([[-38.8, -3.9], [-32.1, -7.8], [-22.0, -10.2], [-10.6, -10.5],
			[1.0, -7.7], [7.9, -3.1], [7.0, 4.9], [-5.4, 3.8], [-19.0, 5.2], [-34.2, 7.3]])
	var y := _g + CITY_GATE_MAIN_TOP
	var top := _g + CITY_GATE_CROWN_TOP
	_prism(ring, y, top, PAL_ALUMINIUM, CITY_GATE_ROOF)
	_parapet(_ring_out(ring, -0.27), top, 0.48, CITY_GATE_STONE)
	var width := kit_front(ring[7], ring[6])
	kit_flat(width)
	kit_casements(kit_rhythm(0.0, width, [-2, 1, 1, 1, 1, -2]), [y + 0.43], 2.88,
			width * 0.047, CITY_GATE_FRAME, CITY_GATE_TEAL, Bars.MULLION, false)
	kit_shade(0.025, width - 0.025, top - 0.025, 0.24, CITY_GATE_BODY)
	kit_front(CITY_GATE_AT, CITY_GATE_AT + CITY_GATE_AXIS)


## Set the east drum around an open centre and group the air handlers on the higher roofs.
func _city_gate_plant() -> void:
	var y := _g + CITY_GATE_CROWN_TOP
	_lbox(-19.0, -2.5, 4.2, 1.45, y, y + 0.8, PAL_ROOF_PALE)
	_lbox(-9.0, 1.9, 1.85, 0.86, y, y + 2.3, PAL_DARK_STEEL)
	_lbox(-30.5, 0.8, 1.2, 0.82, y, y + 1.65, PAL_ALUMINIUM)
	_lbox(-1.7, -2.0, 2.4, 1.2, y, y + 0.95, PAL_ROOF_PALE)
	y = _g + CITY_GATE_MAIN_TOP
	_lbox(-46.0, -1.0, 3.1, 1.4, y, y + 1.45, PAL_ROOF_PALE)
	_lbox(15.0, 1.25, 3.4, 1.55, y, y + 1.4, PAL_ALUMINIUM)
	y = _g + CITY_GATE_WING_TOP
	_lbox(34.2, -2.75, 2.5, 1.0, y, y + 1.18, PAL_ROOF_PALE)
	var centre := _w(49.2, -0.65)
	var drum := _circle(centre, 6.25, 14)
	var inside := _circle(centre, 4.25, 14)
	_prism(drum, y, y + 2.1, PAL_GLASS_NAVY, CITY_GATE_ROOF)
	_prism(drum, y + 2.1, y + 5.6, PAL_ALUMINIUM, Color.TRANSPARENT)
	_strip(inside, drum, y + 5.6, CITY_GATE_STONE)
	_lbox(49.2, -0.65, 1.1, 1.0, y + 2.1, y + 3.45, PAL_ROOF_PALE)
	for i in drum.size():
		var j := (i + 1) % drum.size()
		_wall(inside[i], inside[j], y + 2.1, y + 5.6, -_out(inside, inside[i], inside[j]), CITY_GATE_ROOF)
		var a := drum[i]
		var b := drum[j]
		var width := kit_front_out(a, b, _out(drum, a, b))
		kit_panes([width * 0.5], [y + 0.17], width * 0.88, 1.73, CITY_GATE_TEAL)


# --- Meridian --------------------------------------------------------------------------------

## Warm stone, shadowed glazing and taupe roof membrane in the Meridian obliques.
const MERIDIAN_WALL := Color("#c8beb0")
const MERIDIAN_SLAB := Color("#e4ded1")
const MERIDIAN_GLASS := Color("#58666e")
const MERIDIAN_FRAME := Color("#353b40")
const MERIDIAN_PLINTH := Color("#71695d")
const MERIDIAN_RAIL := Color("#726764")
const MERIDIAN_ROOF := Color("#938780")
const MERIDIAN_AT := Vector2(-2657.45, -305.6)
const MERIDIAN_AXIS := Vector2(52.0, -30.0)
const MERIDIAN_LOW_TOP := 26.2
const MERIDIAN_HIGH_TOP := 32.4

## The north bar leads into the high east wing. The lower west wing curls round the open court.
const MERIDIAN_NORTH := [[-23.2, -27.4], [-15.6, -25.4], [36.0, -27.8], [36.0, -14.2],
		[30.1, -14.5], [30.3, 11.1], [29.4, 16.5], [20.2, 20.5], [13.3, 21.4]]
const MERIDIAN_COURT := [[12.6, -10.6], [-6.3, -10.7], [-9.5, -7.5], [-13.4, 8.0],
		[-13.7, 12.3], [-12.8, 16.7], [-10.3, 21.2], [-2.9, 38.6]]
const MERIDIAN_WEST := [[-23.7, 35.3], [-33.4, 14.8], [-29.6, -0.6]]
const MERIDIAN_STEP := [-16.4, -10.1]


# A wide balcony door and its smaller window share a bay; the negative slots are masonry.
const MERIDIAN_BAYS := [[1], [1, 1, 1, -0.6, 1, 1, 1, -0.6, 1, 1], [1, 1], [],
		[1, 1, 1, 1], [1], [1, 1], [], [1, 1, 1, 1, 1], [1, 1, 1, 1], [],
		[1, 1, 1], [1], [1], [1], [1, 1, 1, 1], [1, 1, 1, 1], [1, 1, 1, 1],
		[1, 1, 1], [1, 1, 1, 1, 1]]
const MERIDIAN_HIGH_BAYS := [[1, 1, 1, -0.6, 1, 1, 1, -0.6, 1, 1], [1, 1], [],
		[1, 1, 1, 1], [1], [1, 1], [], [1, 1, 1, 1, 1], [1, 1, 1, 1], [], [1, 1], []]


## Build the connected lower body, then add two storeys over the northeast leg of the U.
func _build_meridian(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	kit_front(MERIDIAN_AT, MERIDIAN_AT + MERIDIAN_AXIS)
	var base := _lpoly(MERIDIAN_NORTH + MERIDIAN_COURT + MERIDIAN_WEST)
	var high := _lpoly(MERIDIAN_NORTH.slice(1) + MERIDIAN_COURT.slice(0, 3) + [MERIDIAN_STEP])
	var low := _lpoly(MERIDIAN_COURT.slice(2) + MERIDIAN_WEST + MERIDIAN_NORTH.slice(0, 2) + [MERIDIAN_STEP])
	_meridian_mass(base, high)
	_meridian_plant(low, high)
	_meridian_glazing(base, 4.0, MERIDIAN_LOW_TOP, 7, true)
	_meridian_glazing(high, MERIDIAN_LOW_TOP, MERIDIAN_HIGH_TOP, 2, false)
	_collide(outline)


## The lower roof supports the high bar, with an open notch for the courtyard at both levels.
func _meridian_mass(base: PackedVector2Array, high: PackedVector2Array) -> void:
	_mode = M_STONE
	_prism(base, _g - 0.7, _g + 4.0, PAL_GREY_GRANITE, Color.TRANSPARENT)
	_prism(base, _g + 4.0, _g + MERIDIAN_LOW_TOP, MERIDIAN_WALL, MERIDIAN_ROOF)
	_prism(high, _g + MERIDIAN_LOW_TOP, _g + MERIDIAN_HIGH_TOP, MERIDIAN_WALL, MERIDIAN_ROOF)


## Alternate wide balcony doors and narrow punched windows between the pale slab edges.
func _meridian_glazing(ring: PackedVector2Array, bottom: float, top: float, floors: int, lower: bool) -> void:
	var step := (top - bottom) / floors
	var rhythms := MERIDIAN_BAYS if lower else MERIDIAN_HIGH_BAYS
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		var rhythm: Array = rhythms[i]
		if rhythm.is_empty():
			continue
		kit_flat(6.0)
		var bays := kit_rhythm(0.0, width, rhythm)
		var bay := width / rhythm.size()
		var street := i in [1, 4, 17, 18, 19] if lower else i in [0, 3]
		var primary := (i in [1, 17, 19] if lower else i == 0)
		var ground_h := 3.0
		if lower:
			var door := bays.size() / 2 if i == 17 else -1
			if street:
				var skip: Array[Vector2i] = []
				if door >= 0:
					skip.append(Vector2i(door, 0))
					var u := bays[door]
					kit_door(u, _g - 0.08, 3.06, 1.14, MERIDIAN_SLAB, PAL_GLASS_NAVY)
					_kquad(u - 0.94, u + 0.94, _g + 0.31, _g + 2.88, 0.10, PAL_GLASS_STEEL, M_PAVILION)
				kit_casements(bays, [_g + 0.56], ground_h, bay * 0.34, MERIDIAN_FRAME, PAL_GLASS_STEEL,
						Bars.MULLION, false, Color.TRANSPARENT, skip)
				kit_ledge(0.03, width - 0.03, _g - 0.04, 0.35, MERIDIAN_PLINTH, 0.13)
				if i != 17:
					kit_shade(0.02, width - 0.02, _g + 3.97, 0.27, MERIDIAN_WALL)
			else:
				kit_panes(bays, [_g + 0.56], bay * 0.68, ground_h, PAL_GLASS_STEEL)
		var wide: Array[float] = []
		var narrow: Array[float] = []
		for u: float in bays:
			wide.append(u - bay * 0.115 if bay > 3.8 else u)
			if bay > 3.8:
				narrow.append(u + bay * 0.30)
		for floor_index in floors:
			var y := _g + bottom + floor_index * step
			var sill := y + 0.51
			var glass := MERIDIAN_GLASS
			var half := bay * (0.27 if bay > 3.8 else 0.33)
			if primary and floor_index < (5 if lower else 1):
				kit_casements(wide, [sill], step - 0.95, half, MERIDIAN_FRAME, glass, Bars.MULLION, false)
			else:
				kit_panes(wide, [sill], half * 2.0, step - 0.95, glass)
			kit_panes(narrow, [sill + 0.24], bay * 0.154, step - 1.19, glass)
			if lower and i == 17:
				kit_balcony_run(width * 0.18, width * 0.86, y + 0.31, Rail.SCREEN,
						MERIDIAN_RAIL, MERIDIAN_SLAB, 0.92, MERIDIAN_WALL)
			elif street or i == 15:
				_kquad(0.0, width, y + 0.04, y + 0.34, 0.055, MERIDIAN_SLAB)
				if floor_index > 0:
					kit_shade(0.02, width - 0.02, y + 0.02, 0.18, MERIDIAN_WALL)
		if street:
			kit_shade(0.02, width - 0.02, _g + top - 0.035, 0.23, MERIDIAN_WALL)


## Pale copings and small vent clusters keep both decks visible from overhead.
func _meridian_plant(low: PackedVector2Array, high: PackedVector2Array) -> void:
	var y := _g + MERIDIAN_LOW_TOP
	_parapet(_ring_out(low, -0.23), y, 0.55, MERIDIAN_SLAB)
	_lbox(-22.8, -16.0, 2.2, 1.45, y, y + 1.0, PAL_ROOF_PALE)
	_lbox(-24.9, 7.3, 1.4, 1.0, y, y + 0.72, PAL_ALUMINIUM)
	_lbox(-20.7, 21.2, 2.4, 1.4, y, y + 1.28, MERIDIAN_SLAB)
	_lbox(-13.0, 30.3, 1.4, 1.1, y, y + 0.65, PAL_ROOF_PALE)
	y = _g + MERIDIAN_HIGH_TOP
	_parapet(_ring_out(high, -0.23), y, 0.55, MERIDIAN_SLAB)
	_lbox(19.45, -16.0, 3.6, 2.4, y, y + 3.1, MERIDIAN_SLAB)
	_lbox(17.8, -20.4, 5.0, 1.8, y, y + 1.35, PAL_ROOF_PALE)
	_lbox(14.75, -16.2, 1.35, 1.27, y, y + 0.88, PAL_ROOF_PALE)
	_lbox(-8.5, -17.5, 2.4, 1.2, y, y + 1.05, PAL_ROOF_PALE)
	_lbox(4.8, -18.2, 1.8, 0.85, y, y + 0.66, PAL_ALUMINIUM)
	_lbox(23.2, 10.8, 2.1, 1.2, y, y + 0.82, PAL_ROOF_PALE)


# --- Oxygen ----------------------------------------------------------------------------------

## The street stone reads cool grey in the obliques and the courtyard a warmer limestone.
const OXYGEN_STREET := Color("#a8a6a2")
const OXYGEN_COURT := Color("#c3b5a2")
const OXYGEN_TRIM := Color("#d1cbc0")
const OXYGEN_FRAME := Color("#414d56")
const OXYGEN_PLINTH := Color("#65635f")
const OXYGEN_BALCONY := Color("#8b8175")
const OXYGEN_ROOF := Color("#aaa49a")
const OXYGEN_AT := Vector2(-2691.75, -87.05)
const OXYGEN_AXIS := Vector2(60.0, -17.0)
const OXYGEN_DECK := 27.5
const OXYGEN_TOP := 30.7

## The mapped sides bow out slightly. The short edges hold the four rounded corners.
const OXYGEN_OUTER := [[-35.4, -21.4], [-33.5, -27.0], [-29.3, -32.2], [-22.6, -35.3],
		[-3.8, -35.8], [22.5, -35.2], [32.8, -33.8], [38.5, -30.0], [41.6, -22.5],
		[39.3, 1.2], [35.1, 22.0], [31.5, 30.4], [25.9, 34.6], [11.8, 35.8], [-13.3, 35.6],
		[-31.9, 34.0], [-38.0, 31.1], [-41.9, 22.1], [-41.0, 7.3], [-38.3, -9.6]]
const OXYGEN_INNER := [[-20.5, -20.7], [22.6, -20.7], [22.6, 21.0], [-22.0, 21.0]]

## Full-height south and west roof strips and the recessed north and east terrace back.
const OXYGEN_HIGH_ROOF := [[-34.0, -23.0], [-25.0, -23.0], [-20.5, -20.7], [-22.0, 21.0],
		[22.6, 21.0], [33.5, 19.6], [34.4, 22.0], [31.0, 30.0], [25.6, 34.0], [11.8, 35.45],
		[-13.3, 35.25], [-31.5, 33.62], [-37.65, 30.73], [-41.5, 22.0], [-40.68, 7.3], [-37.95, -9.6]]
const OXYGEN_TERRACE_BACK := [[-19.8, -30.6], [29.1, -30.6], [29.1, 16.2], [22.6, 20.0],
		[22.6, -20.7], [-19.8, -20.7]]


const OXYGEN_STREET_BAYS := [[1], [1, 1], [1, 1], [1, 1, 1, 1], [1, 1, 1.2, 1, 1, 1],
		[1, 1, 1], [1, 1], [1, 1], [1, 1, 1, 1, 1], [1, 1, 1, 1, 1], [1, 1], [1, 1],
		[1, 1, 1], [1, 1, 1, 1, 1], [1, 1, 1, 1], [1, 1], [1, 1], [1, 1, 1],
		[1, 1, 1, 1], [1, 1, 1]]
const OXYGEN_COURT_BAYS := [2, 1, -0.4, 2, 1, -0.4, 2, 1, -0.4, 2, 1, -0.4, 2, 1]
const OXYGEN_ROOF_BAYS := [
	[[1, 1], [1], [1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1],
		[1, 1], [], [1, 1], [1, 1], [1, 1, 1], [1, 1, 1, 1, 1],
		[1, 1, 1, 1], [1], [1, 1], [1, 1, 1], [1, 1, 1, 1], [1, 1, 1]],
	[[1, 1, -0.5, 1, 1, -0.5, 1, 1, 1], [1, 1, 1, -0.5, 1, 1, -0.5, 1, 1], [1],
		[1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1], [1, 1]],
]


## Keep the roof and the cars clear of the court while the street walls follow the mapped ring.
func _build_oxygen(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	kit_front(OXYGEN_AT, OXYGEN_AT + OXYGEN_AXIS)
	var outer := _lpoly(OXYGEN_OUTER)
	var court := _lpoly(OXYGEN_INNER)
	_oxygen_mass(outer, court)
	_oxygen_terraces()
	_oxygen_plant(outer, court)
	_oxygen_glazing(outer, court)
	_collide(outline)
	_collide(court)


## Give the continuous lower roof a real hole, with warmer stone on the inside of the block.
func _oxygen_mass(outer: PackedVector2Array, court: PackedVector2Array) -> void:
	_mode = M_STONE
	var y := _g + OXYGEN_DECK
	_prism(outer, _g - 0.7, _g + 3.55, PAL_GREY_GRANITE, Color.TRANSPARENT)
	_prism(outer, _g + 3.55, y, OXYGEN_STREET, Color.TRANSPARENT)
	_cap_holes(outer, [court], y, PAL_ROOF_GREY.lightened(0.19))
	for i in court.size():
		var a := court[i]
		var b := court[(i + 1) % court.size()]
		_wall(a, b, _g - 0.7, y, -_out(court, a, b), OXYGEN_COURT)


## Run dark ribbons round the street bows and broad balcony bays along the inner walls.
func _oxygen_glazing(outer: PackedVector2Array, court: PackedVector2Array) -> void:
	var step := (OXYGEN_DECK - 3.55) / 7.0
	for i in outer.size():
		var a := outer[i]
		var b := outer[(i + 1) % outer.size()]
		var width := kit_front_out(a, b, _out(outer, a, b))
		kit_flat(6.0)
		var rhythm: Array = OXYGEN_STREET_BAYS[i]
		var bays := kit_rhythm(0.0, width, rhythm)
		var half := width / rhythm.size() * 0.386
		var street := i in [3, 4, 5, 8, 9, 10]
		if street:
			var door := bays.size() / 2 if i == 4 else -1
			var skip: Array[Vector2i] = []
			if door >= 0:
				skip.append(Vector2i(door, 0))
				var u := bays[door]
				kit_door(u, _g - 0.1, 2.85, 1.25, OXYGEN_TRIM, PAL_GLASS_NAVY)
				_kquad(u - 1.04, u + 1.04, _g + 0.36, _g + 2.50, 0.10, PAL_GLASS_STEEL, M_PAVILION)
			kit_casements(bays, [_g + 0.48], 2.38, half * 0.85, OXYGEN_FRAME,
					PAL_GLASS_STEEL, Bars.MULLION, false, Color.TRANSPARENT, skip)
			kit_ledge(0.025, width - 0.025, _g - 0.04, 0.33, OXYGEN_PLINTH, 0.12)
			kit_shade(0.02, width - 0.02, _g + 3.52, 0.24, OXYGEN_STREET)
		else:
			kit_panes(bays, [_g + 0.48], half * 1.70, 2.38, PAL_GLASS_NAVY)
		for floor_index in 7:
			var y := _g + 3.55 + floor_index * step
			_kquad(0.0, width, y + 0.04, y + 1.19, 0.055, OXYGEN_TRIM)
			var sill := y + 1.43
			if street and (floor_index < 3 if i in [3, 4, 8, 9] else floor_index == 0):
				kit_casements(bays, [sill], 1.25, half, OXYGEN_FRAME, PAL_GLASS_STEEL,
						Bars.NONE, false)
			else:
				kit_panes(bays, [sill], half * 2.0, 1.25, PAL_GLASS_STEEL)
			if floor_index > 0 and street:
				kit_shade(0.02, width - 0.02, y + 0.02, 0.19, OXYGEN_STREET)
		if street:
			kit_shade(0.02, width - 0.02, _g + OXYGEN_DECK - 0.49, 0.25, OXYGEN_STREET)

	for i in court.size():
		var a := court[i]
		var b := court[(i + 1) % court.size()]
		var width := kit_front_out(a, b, -_out(court, a, b))
		kit_flat(6.0)
		var bays := kit_rhythm(0.0, width, OXYGEN_COURT_BAYS)
		for floor_index in 7:
			var y := _g + 3.55 + floor_index * step
			for j in bays.size():
				var wide := j % 2 == 0
				kit_panes([bays[j]], [y + (0.57 if wide else 0.81)],
						width * (0.102 if wide else 0.046), 2.16 if wide else 1.67, PAL_GLASS_STEEL)
			if i in [0, 1]:
				_kquad(0.37, width - 0.37, y + 0.05, y + 0.34, 0.055, OXYGEN_TRIM)
				_kquad(0.39, width - 0.39, y + 0.34, y + 0.96, 0.12, OXYGEN_BALCONY)
				kit_shade(0.37, width - 0.37, y + 0.025, 0.19, OXYGEN_COURT)


## Break up the north and east upper storey with shallow glazed rooms opening onto terraces.
func _oxygen_terraces() -> void:
	var deck := _g + OXYGEN_DECK
	var top := _g + OXYGEN_TOP
	var solid := _lpoly(OXYGEN_HIGH_ROOF)
	var back := _lpoly(OXYGEN_TERRACE_BACK)
	var court := _lpoly(OXYGEN_INNER)
	_prism(solid, deck, top, OXYGEN_STREET, OXYGEN_ROOF)
	_prism(back, deck, top, OXYGEN_STREET, OXYGEN_ROOF)
	for u: float in [-14.6, -4.7, 6.0, 16.7, 25.2]:
		_lbox(u, -31.7, 2.25, 1.8, deck, top - 0.82, OXYGEN_STREET)
	for v: float in [-24.0, -12.3, 0.0, 11.2]:
		_lbox(30.3, v, 1.9, 2.35, deck, top - 0.82, OXYGEN_STREET)
	var rings := [solid, back]
	for part in rings.size():
		var ring: PackedVector2Array = rings[part]
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			var width := kit_front_out(a, b, _out(ring, a, b))
			var rhythm: Array = OXYGEN_ROOF_BAYS[part][i]
			if rhythm.is_empty():
				continue
			kit_flat(6.0)
			var bays := kit_rhythm(0.0, width, rhythm)
			var half := width / rhythm.size() * 0.33
			var inside := Geometry2D.is_point_in_polygon(_w(width * 0.5, 1.0), court)
			if inside or part == 0 or i not in [0, 1]:
				kit_panes(bays, [deck + 0.59], half * 2.0, 1.7, PAL_GLASS_STEEL)
			else:
				kit_casements(bays, [deck + 0.59], 1.7, half, OXYGEN_FRAME,
						PAL_GLASS_STEEL, Bars.NONE, false)
				kit_shade(0.02, width - 0.02, top - 0.06, 0.20, OXYGEN_STREET)
	kit_front(OXYGEN_AT, OXYGEN_AT + OXYGEN_AXIS)
	for u: float in [-14.6, -4.7, 6.0, 16.7, 25.2]:
		var width := kit_front(_w(u + 2.25, -33.5), _w(u - 2.25, -33.5))
		kit_flat(6.0)
		kit_casements(kit_rhythm(0.0, width, [1]), [deck + 0.36], 1.46, width * 0.36,
				OXYGEN_FRAME, PAL_GLASS_STEEL, Bars.MULLION, false)
		kit_front(OXYGEN_AT, OXYGEN_AT + OXYGEN_AXIS)
	for v: float in [-24.0, -12.3, 0.0, 11.2]:
		var width := kit_front(_w(32.2, v + 2.35), _w(32.2, v - 2.35))
		kit_flat(6.0)
		kit_casements(kit_rhythm(0.0, width, [1]), [deck + 0.36], 1.46, width * 0.36,
				OXYGEN_FRAME, PAL_GLASS_STEEL, Bars.MULLION, false)
		kit_front(OXYGEN_AT, OXYGEN_AT + OXYGEN_AXIS)


## Pale roof edges, with small air handlers grouped on the full-depth roof strips.
func _oxygen_plant(outer: PackedVector2Array, court: PackedVector2Array) -> void:
	var deck := _g + OXYGEN_DECK
	var top := _g + OXYGEN_TOP
	kit_ledge_ring(outer, deck - 0.49, 0.41, OXYGEN_TRIM, 0.28)
	_parapet(_ring_out(outer, -0.16), deck, 0.48, OXYGEN_TRIM)
	_parapet(_ring_out(court, 0.17), deck, 0.46, OXYGEN_TRIM)
	for ring: PackedVector2Array in [_lpoly(OXYGEN_HIGH_ROOF), _lpoly(OXYGEN_TERRACE_BACK)]:
		_parapet(_ring_out(ring, -0.18), top, 0.38, OXYGEN_TRIM)
	for u: float in [-26.5, -12.0, 2.5, 16.0]:
		_lbox(u + 0.65, 28.15, 1.58, 1.15, top, top + 0.64, PAL_ROOF_PALE)
	for v: float in [-13.0, -1.0, 10.8]:
		_lbox(-29.5, v, 1.62, 1.1, top, top + 0.7, PAL_ROOF_PALE)
	_lbox(-29.3, 19.5, 2.45, 1.72, top, top + 1.2, PAL_ROOF_PALE)
	_lbox(23.7, -26.0, 2.18, 1.65, top, top + 0.9, PAL_DARK_STEEL, M_STONE, PAL_ALUMINIUM)
	_lbox(0.5, -26.0, 2.6, 1.5, top, top + 0.75, PAL_ROOF_PALE)


# --- Crown offices --------------------------------------------------------------------------

## Grey stone, aluminium and blue-green glazing from the Crown street photos and obliques.
const CROWN_STONE := Color("#bcbab3")
const CROWN_METAL := Color("#aab2b7")
const CROWN_ROOF := Color("#72777a")
const CROWN_BLUE := Color("#54738a")
const CROWN_GREEN := Color("#527a7c")
const CROWN_RED := Color("#782e23")
const CROWN_FRAME := Color("#404d54")
const CROWN_PLINTH := Color("#655f57")
const CROWN_SQUARE_STREET := [1, 1, 1.3, 1, 1, 1, 1.3, 1, 1, 1, 1, 1]
const CROWN_SQUARE_LOBBY := [[1, 1, 1, 1, 1, -1, 1, 1, 1], [], [1], [1, 1, 1, 1, 1.4, 1, 1, 1],
		[1, 1, 1, 1, 1], [1], [], [1], [1], [1], [1, 1, 1], [1, 1, 1], [1], [1, 1, 1]]
const CROWN_TOWER_EAST_BAYS := [[1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1], [1, 1]]
const CROWN_POINT_PROSTA := [[1, 1, 1, 1], [1, 1, 1, 1], [1, 1], [1, 1, 1, 1, 1, 1, 1, 1]]
const CROWN_POINT_PROW := [[1, 1, 1, 1, 1, 1], [1], [1], [1, 1, 1, 1, 1, 1], [1], [1], [1], [1], [1]]

const CROWN_SQUARE_AT := Vector2(-2997.75, 359.5)
const CROWN_SQUARE_AXIS := Vector2(57.6, -10.5)
const CROWN_SQUARE_DECK := 25.8
const CROWN_SQUARE_REAR := 43.3
const CROWN_SQUARE_TOP := 46.7

## Local plan coordinates retain the west return, the lane-side recess and the east street wall.
const CROWN_SQUARE_NORTH := [[-27.2, -16.5], [25.8, -15.9], [26.1, -16.8], [31.3, -16.5]]
const CROWN_SQUARE_EAST := [[26.5, 20.3], [2.6, 21.4], [2.4, 17.4], [0.4, 17.5], [0.0, 10.3]]

const CROWN_TOWER_AT := Vector2(-2986.4, 396.0)
const CROWN_TOWER_AXIS := Vector2(38.3, -8.8)
const CROWN_TOWER_WING := 18.2
const CROWN_TOWER_SHOULDER := 25.1
const CROWN_TOWER_DECK := 39.1
const CROWN_TOWER_TOP := 42.8

## The east curtain wall runs through the chamfer while the curved wing turns into the court.
const CROWN_TOWER_EAST := [[20.0, -0.3], [16.9, 14.3], [13.4, 17.1]]
const CROWN_TOWER_CURVE := [[-17.1, -0.2], [-14.2, -0.2], [-12.5, -4.7],
		[-10.1, -9.0], [-6.0, -11.8], [-1.3, -12.8], [1.8, -12.7]]

const CROWN_POINT_AT := Vector2(-3000.85, 446.6)
const CROWN_POINT_AXIS := Vector2(64.0, -16.0)
const CROWN_POINT_SHOULDER := 21.9
const CROWN_POINT_DECK := 25.4
const CROWN_POINT_EAVE := 27.2
const CROWN_POINT_TOP := 28.7

## The Prosta wall is straight beyond the mapped facets of the rounded east corner.
const CROWN_POINT_EAST := [[8.1, -11.7], [36.7, -11.5], [36.8, -8.3], [40.2, -7.4], [39.2, 4.5],
		[38.6, 6.7], [36.9, 8.7], [35.1, 10.3], [32.7, 11.4], [28.2, 11.6]]
const CROWN_POINT_WEST := [[-34.3, 12.1], [-34.3, 7.3], [-37.5, 7.3], [-37.5, -11.7],
		[-16.8, -11.7], [-16.7, -7.2]]


## Crown Square steps back over the lane wings while retaining the tall Przyokopowa frontage.
func _build_crown_square(site: Dictionary) -> void:
	kit_use(Use.OFFICE)
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	kit_front(CROWN_SQUARE_AT, CROWN_SQUARE_AT + CROWN_SQUARE_AXIS)
	var base := _lpoly(CROWN_SQUARE_NORTH + CROWN_SQUARE_EAST + [[-5.9, 10.5], [-5.5, 17.9],
			[-20.0, 18.5], [-20.9, -0.4], [-27.2, -0.5]])
	var low := _lpoly(CROWN_SQUARE_NORTH + CROWN_SQUARE_EAST + [[-20.4, 10.8], [-20.9, -0.4], [-27.2, -0.5]])
	var street_bar := [[-7.8, -16.25]] + CROWN_SQUARE_NORTH.slice(1) + [[26.96, 16.8], [5.5, 17.2], [5.4, 10.2]]
	var middle := _lpoly(street_bar + [[-20.3, 11.1], [-21.6, -0.45], [-7.8, -0.3]])
	var high := _lpoly(street_bar + [[-7.8, 10.65]])
	_prism(base, _g - 0.7, _g + 4.7, PAL_DARK_STEEL, CROWN_ROOF)
	_prism(low, _g + 4.7, _g + CROWN_SQUARE_DECK, CROWN_STONE, CROWN_ROOF)
	_prism(middle, _g + CROWN_SQUARE_DECK, _g + CROWN_SQUARE_REAR, CROWN_STONE, CROWN_ROOF)
	_prism(high, _g + CROWN_SQUARE_REAR, _g + CROWN_SQUARE_TOP, CROWN_STONE, CROWN_ROOF)
	_crown_square_roof(high)
	_crown_square_glazing(low, 4.7, CROWN_SQUARE_DECK, 6, true)
	_crown_square_glazing(middle, CROWN_SQUARE_DECK, CROWN_SQUARE_REAR, 5, false)
	_crown_square_glazing(high, CROWN_SQUARE_REAR, CROWN_SQUARE_TOP, 1, false)
	var street_width := kit_front(low[4], low[3])
	var seam_foot := _w(street_width * 0.37, 0.14)
	var seam_head := _w(street_width * 0.76, 0.14)
	_beam(Vector3(seam_foot.x, _g + 4.7, seam_foot.y),
			Vector3(seam_head.x, _g + CROWN_SQUARE_TOP, seam_head.y), 0.28, PAL_DARK_STEEL)
	for i in base.size():
		var a := base[i]
		var b := base[(i + 1) % base.size()]
		var width := kit_front_out(a, b, _out(base, a, b))
		_crown_lobby(width, 0.0, 4.7, CROWN_SQUARE_LOBBY[i], 4 if i == 3 else -1,
				CROWN_METAL, i in [0, 2, 3, 4])
	_collide(outline)


## The pale east grid turns into a broad dark curtain wall at the north end.
func _crown_square_glazing(ring: PackedVector2Array, bottom: float, top: float, floors: int, lower: bool) -> void:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		if i == 3:
			var start := _o
			var split := _w(width * (0.74 if lower else 0.71), 0.0)
			var end := _w(width, 0.0)
			var street_width := kit_front(start, split)
			_crown_grid(street_width, bottom, top, floors, CROWN_SQUARE_STREET, CROWN_BLUE,
					CROWN_METAL, 3 if lower else int(floors == 1))
			var corner := kit_front(split, end)
			_crown_grid(corner, bottom, top, floors, [1], CROWN_BLUE.darkened(0.13), CROWN_FRAME, 0)
		elif i == 0:
			var bays := [1, 1, 1, 1, 1, 1, 1, 1] if lower else [1, 1, 1, 1, 1, 1, 1, 1, 1, 1]
			_crown_grid(width, bottom, top, floors, bays, CROWN_BLUE, CROWN_FRAME, 0)
		elif _b.x < -0.82:
			if width > 8.0 and (not lower or width > 18.0):
				var bays := kit_rhythm(0.0, width, [-6, 1])
				var pitch := (top - bottom) / floors
				for floor_index in floors:
					kit_panes(bays, [_g + bottom + floor_index * pitch + 1.0], 1.65, 1.25, PAL_GLASS_STEEL)
		elif width > 5.5:
			var bays := [1, -0.24, 1] if width < 17.0 else [1, -0.24, 1, -0.24, 1]
			_crown_ribbons(width, bottom, top, floors, bays, CROWN_BLUE, false)


## The high deck carries the slatted street screen and the measured central plant stack.
func _crown_square_roof(high: PackedVector2Array) -> void:
	var y := _g + CROWN_SQUARE_TOP
	_parapet(_ring_out(high, -0.23), y, 0.52, CROWN_METAL)
	_kbox(5.4, 20.0, 0.1, 10.1, y, y + 2.05, CROWN_ROOF)
	_kbox(6.7, 15.1, 1.2, 9.55, y + 2.05, _g + 51.2, CROWN_METAL)
	_lbox(-12.7, 2.7, 3.1, 1.55, _g + CROWN_SQUARE_REAR, _g + CROWN_SQUARE_REAR + 1.1, CROWN_ROOF)
	_lbox(-20.0, -12.2, 1.6, 1.3, _g + CROWN_SQUARE_DECK, _g + CROWN_SQUARE_DECK + 1.2, CROWN_METAL)
	_lbox(-15.1, -11.3, 0.8, 1.1, _g + CROWN_SQUARE_DECK, _g + CROWN_SQUARE_DECK + 0.7, CROWN_METAL)
	var width := kit_front(high[4], high[3])
	var profile := PackedVector2Array([Vector2(-0.9, 0.0), Vector2(-1.65, 0.8),
			Vector2(-2.02, 1.72), Vector2(-1.94, 2.62), Vector2(-1.55, 3.55)])
	for du: float in _spread(3.0, width - 1.8, 10):
		for i in profile.size() - 1:
			var a := _w(du, profile[i].x)
			var b := _w(du, profile[i + 1].x)
			_beam(Vector3(a.x, y + profile[i].y, a.y), Vector3(b.x, y + profile[i + 1].y, b.y), 0.16, PAL_DARK_STEEL)
	for k in range(1, profile.size()):
		_lbox(width * 0.5 + 0.6, profile[k].x, width * 0.5 - 2.5, 0.11,
				y + profile[k].y - 0.09, y + profile[k].y + 0.09, CROWN_METAL)


## Crown Tower rises from a low court platform, a curved wing and the stepped stone shoulder.
func _build_crown_tower(site: Dictionary) -> void:
	kit_use(Use.OFFICE)
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	kit_front(CROWN_TOWER_AT, CROWN_TOWER_AT + CROWN_TOWER_AXIS)
	var platform := _lpoly([[-17.0, -16.6], [22.4, -16.6]] + CROWN_TOWER_EAST + [[-17.3, 17.7]])
	var wing := _lpoly(CROWN_TOWER_CURVE + [[1.8, -16.6], [22.4, -16.6]] + CROWN_TOWER_EAST + [[-17.3, 17.7]])
	var shoulder := _lpoly([[-17.1, -0.2], [1.8, -0.2], [1.8, -16.6], [22.4, -16.6]]
			+ CROWN_TOWER_EAST + [[-17.3, 17.7]])
	var main := _lpoly([[-12.7, -0.2], [1.8, -0.2], [1.8, -12.7], [22.05, -12.7]]
			+ CROWN_TOWER_EAST + [[-12.7, 17.61]])
	var top := _lpoly([[-12.7, -0.2], [1.8, -0.2], [1.8, -11.0], [10.0, -10.6], [15.2, -8.5],
			[20.5, -3.3], [20.0, -0.3], [17.0, 13.65], [13.45, 15.9], [-12.7, 16.4]])
	_prism(platform, _g - 0.7, _g + 2.4, PAL_GREY_STONE, CROWN_ROOF)
	_prism(wing, _g + 2.4, _g + 4.6, CROWN_STONE, Color.TRANSPARENT)
	_prism(wing, _g + 4.6, _g + CROWN_TOWER_WING, CROWN_STONE, CROWN_ROOF)
	_prism(shoulder, _g + CROWN_TOWER_WING, _g + CROWN_TOWER_SHOULDER, CROWN_STONE, CROWN_ROOF)
	_prism(main, _g + CROWN_TOWER_SHOULDER, _g + CROWN_TOWER_DECK, CROWN_STONE, CROWN_ROOF)
	_prism(top, _g + CROWN_TOWER_DECK, _g + CROWN_TOWER_TOP, CROWN_STONE, CROWN_ROOF)
	_crown_tower_roof(top)
	_crown_tower_glazing(wing, 4.6, CROWN_TOWER_WING, 4)
	_crown_tower_glazing(shoulder, CROWN_TOWER_WING, CROWN_TOWER_SHOULDER, 2)
	_crown_tower_glazing(main, CROWN_TOWER_SHOULDER, CROWN_TOWER_DECK, 4)
	_crown_tower_glazing(top, CROWN_TOWER_DECK, CROWN_TOWER_TOP, 1)
	# The street-level lobby faces east. The curved court glazing begins above the platform.
	for i in wing.size():
		if i in [7, 11]:
			continue
		var a := wing[i]
		var b := wing[(i + 1) % wing.size()]
		var width := kit_front_out(a, b, _out(wing, a, b))
		if i in [8, 9, 10]:
			var bays := [1, 1, 1, 1] if i != 10 else [1]
			_crown_lobby(width, 0.0, 4.6, bays, 1 if i == 9 else -1, CROWN_METAL, true)
		else:
			_crown_lobby(width, 2.4, 4.6, [1] if i != 12 else [1, 1, 1], -1, CROWN_METAL, false)
	_collide(outline)


## Curtain-wall modules wrap the chamfer, with deeper recesses in the stone shoulders.
func _crown_tower_glazing(ring: PackedVector2Array, bottom: float, top: float, floors: int) -> void:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		var east := i - (8 if bottom == 4.6 else 6 if floors == 1 else 3)
		if east >= 0 and east < 3 and _b.x > 0.55:
			var rhythm: Array = CROWN_TOWER_EAST_BAYS[east] if width > 8.0 else [1, 1]
			_crown_grid(width, bottom, top, floors, rhythm, CROWN_GREEN,
					CROWN_FRAME, 3 if bottom == 4.6 else int(floors == 1))
		elif _b.y > 0.55:
			var bays := [1, -0.27, 1, -0.27, 1, -0.27, 1] if width > 20.0 else [1, 1]
			var broad := width > 20.0
			_crown_ribbons(width, bottom, top, floors, bays, CROWN_GREEN, bottom == 4.6 and broad,
					0.55 if broad else 0.36)
			if bottom == 4.6 and width > 20.0:
				_crown_lobby(width, 0.0, 4.6, [1, 1, 1, 1, 1], -1, CROWN_STONE, true)
		elif bottom >= CROWN_TOWER_SHOULDER:
			_crown_grid(width, bottom, top, floors, [1, 1] if width > 7.0 else [1],
					CROWN_GREEN, CROWN_FRAME, 0)
		elif bottom == 4.6 and i in range(1, 6):
			_crown_ribbons(width, bottom, top, floors, [1, 1], CROWN_GREEN, false)


## The silver roof curves round the service recess, with a red soffit on its exposed edge.
func _crown_tower_roof(top: PackedVector2Array) -> void:
	var y := _g + CROWN_TOWER_TOP
	_parapet(_ring_out(top, -0.25), y, 0.4, CROWN_METAL)
	_lbox(5.3, 4.8, 6.7, 4.9, y, y + 1.57, CROWN_ROOF)
	var eave := _lpoly([[-2.0, -11.15], [7.0, -10.65], [13.4, -8.7], [18.6, -4.7],
			[21.4, 0.3], [21.0, 5.5], [18.9, 10.8], [15.5, 15.1], [10.3, 17.1],
			[-12.8, 17.1], [-12.8, 11.1], [2.3, 11.1], [9.1, 9.5],
			[12.1, 5.9], [11.9, 2.8], [8.4, 0.3], [-2.0, 0.3]])
	var ridge := _ring_out(eave, -0.85)
	_prism(eave, y + 1.57, y + 1.88, CROWN_RED, Color.TRANSPARENT)
	_soffit(eave, y + 1.57, CROWN_RED)
	_slope(eave, eave, y + 1.88, ridge, y + 2.29, CROWN_METAL)
	_cap(ridge, y + 2.29, CROWN_METAL)
	_lbox(4.8, 4.0, 3.1, 1.95, y + 1.57, y + 2.72, CROWN_ROOF)
	_prism(_circle(_w(10.4, 5.9), 1.65, 10), y + 1.57, y + 3.35, CROWN_ROOF, CROWN_METAL)
	_lbox(-8.15, 4.6, 1.6, 1.15, y, y + 1.15, CROWN_ROOF)


## Crown Point wraps a long recessed north side and a rounded, glazed prow at Prosta.
func _build_crown_point(site: Dictionary) -> void:
	kit_use(Use.OFFICE)
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	kit_front(CROWN_POINT_AT, CROWN_POINT_AT + CROWN_POINT_AXIS)
	var base := _lpoly(CROWN_POINT_EAST + CROWN_POINT_WEST + [[8.1, -7.2]])
	var main := _lpoly(CROWN_POINT_EAST + [[-34.3, 12.1], [-33.4, -7.2], [8.1, -7.2]])
	var top := _lpoly([[-33.0, -6.65], [9.0, -6.65], [9.0, -10.2], [35.1, -10.0], [35.15, -7.7],
			[38.65, -6.25], [37.7, 4.3], [35.65, 7.6], [32.45, 9.7], [28.1, 10.15], [-32.8, 10.55]])
	_prism(base, _g - 0.7, _g + 4.4, CROWN_STONE, Color.TRANSPARENT)
	_prism(base, _g + 4.4, _g + CROWN_POINT_SHOULDER, CROWN_STONE, CROWN_ROOF)
	_prism(main, _g + CROWN_POINT_SHOULDER, _g + CROWN_POINT_DECK, CROWN_STONE, CROWN_ROOF)
	_prism(top, _g + CROWN_POINT_DECK, _g + CROWN_POINT_EAVE, CROWN_ROOF, CROWN_ROOF)
	_crown_point_roof()
	_crown_point_glazing(base, 4.4, CROWN_POINT_SHOULDER, 5)
	_crown_point_glazing(main, CROWN_POINT_SHOULDER, CROWN_POINT_DECK, 1)
	_crown_point_glazing(top, CROWN_POINT_DECK, CROWN_POINT_EAVE, 1)
	_collide(outline)


## The sloped silver roof wraps an open service channel and a circular eastern vent.
func _crown_point_roof() -> void:
	var roof := _lpoly([[-33.2, -7.2], [9.0, -7.2], [9.0, -10.5], [35.4, -10.3], [35.6, -8.0],
			[39.2, -6.45], [38.0, 4.55], [35.95, 7.95], [32.65, 10.0], [28.2, 10.5], [-33.2, 10.85]])
	var ridge := _ring_out(roof, -0.8)
	var channel := _lpoly([[-26.0, -2.75], [-8.0, -2.75], [-2.0, -3.65], [12.0, -3.65], [15.0, -3.0],
			[22.7, -2.75], [24.3, 0.0], [22.7, 3.5], [18.0, 5.15], [11.5, 5.2], [-26.0, 5.2]])
	var y := _g + CROWN_POINT_TOP
	_slope(roof, roof, _g + CROWN_POINT_EAVE, ridge, y, CROWN_METAL)
	_cap_holes(ridge, [channel], y, CROWN_METAL)
	for i in channel.size():
		var a := channel[i]
		var b := channel[(i + 1) % channel.size()]
		_wall(a, b, _g + CROWN_POINT_EAVE, y, -_out(channel, a, b), CROWN_ROOF)
	var vent := _w(30.5, 0.6)
	_prism(_circle(vent, 4.3, 18), y, y + 0.36, CROWN_ROOF, Color.TRANSPARENT)
	_frustum(_circle(vent, 4.3, 18), y + 0.36, _circle(vent, 1.65, 18), _g + 30.7, CROWN_METAL, CROWN_ROOF)
	for u: float in [-22.0, -15.0, -6.5, 4.0, 13.3, 18.8]:
		_lbox(u, 1.0, 1.45, 1.13, _g + CROWN_POINT_EAVE, y - 0.32, CROWN_ROOF)


## Stone-framed ribbons on Prosta give way to narrow glazed modules at the prow.
func _crown_point_glazing(ring: PackedVector2Array, bottom: float, top: float, floors: int) -> void:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		var lobby := bottom == 4.4
		if _b.y > 0.8 and width > 50.0:
			var cuts := [_o, _w(width * 0.47, 0.0), _w(width * 0.59, 0.0), _w(width * 0.72, 0.0), _w(width, 0.0)]
			for j in 4:
				var part := kit_front_out(cuts[j], cuts[j + 1], _out(ring, a, b))
				var rhythm: Array = CROWN_POINT_PROSTA[j]
				if j in [0, 2]:
					_crown_ribbons(part, bottom, top, floors, rhythm, CROWN_GREEN, lobby)
				else:
					_crown_grid(part, bottom, top, floors, rhythm, CROWN_GREEN, CROWN_FRAME,
							3 if lobby else int(floors == 1 and j == 1))
				if lobby:
					_crown_lobby(part, 0.0, 4.4, rhythm, 1 if j == 1 else -1, CROWN_STONE, true)
		elif _b.x > 0.45:
			var rhythm: Array = CROWN_POINT_PROW[i] if lobby and i < CROWN_POINT_PROW.size() else [1]
			var dressed := 3 if lobby and width > 3.0 else 0
			_crown_grid(width, bottom, top, floors, rhythm, CROWN_GREEN, CROWN_FRAME, dressed)
			if lobby:
				_crown_lobby(width, 0.0, 4.4, [1, 1, 1] if width > 8.0 else [1], -1,
						CROWN_STONE, width > 3.0)
				kit_ledge(0.1, width - 0.1, _g + 4.11, 0.21, CROWN_RED, 0.14)
		elif _b.y < -0.8 and width > 21.0:
			var pitch := (top - bottom) / floors
			var rows: Array[float] = []
			kit_flat(width + 1.0)
			for floor_index in floors:
				rows.append(_g + bottom + (floor_index + 0.20) * pitch)
			kit_pier_windows(width, rows, pitch * 0.62, CROWN_BLUE, 5.1, 2.1)
			if lobby:
				_crown_lobby(width, 0.0, 4.4, [1, 1, 1, 1, 1, 1], -1, CROWN_STONE, false)
		elif _b.x >= -0.8 and width > 3.0:
			var rhythm := [1, 1, 1, 1] if width > 14.0 else [1]
			_crown_ribbons(width, bottom, top, floors, rhythm, CROWN_BLUE, false)
			if lobby:
				_crown_lobby(width, 0.0, 4.4, rhythm, -1, CROWN_STONE, false)


## Wide ribbons leave the broad pale stone uprights visible between bays.
func _crown_ribbons(width: float, bottom: float, top: float, floors: int, rhythm: Array,
		glass: Color, dressed: bool, half_ratio := 0.36) -> void:
	var pitch := (top - bottom) / floors
	var bays := kit_rhythm(0.0, width, rhythm)
	var half := width / rhythm.size() * half_ratio
	kit_flat(width + 1.0)
	for floor_index in floors:
		var sill := _g + bottom + (floor_index + 0.20) * pitch
		if dressed and floor_index < 3:
			kit_casements(bays, [sill], pitch * 0.57, half, CROWN_FRAME, glass, Bars.MULLION, false)
		else:
			kit_panes(bays, [sill], half * 2.0, pitch * 0.63, glass)
		_kquad(0.03, width - 0.03, sill - 0.18, sill - 0.08, 0.055, CROWN_METAL)
	kit_face(0.05)
	kit_shade(0.02, width - 0.02, _g + top - 0.025, 0.18, CROWN_STONE)
	kit_face(0.0)


## Keep curtain strips above the street casements, with the checked bay spacing on the crown.
func _crown_grid(width: float, bottom: float, top: float, floors: int, rhythm: Array,
		glass: Color, frame: Color, dressed_rows: int) -> void:
	var pitch := (top - bottom) / floors
	var bays := kit_rhythm(0.0, width, rhythm)
	var half := width / rhythm.size() * 0.36
	kit_flat(width + 1.0)
	_kquad(0.02, width - 0.02, _g + bottom + 0.04, _g + top - 0.025, 0.03, CROWN_FRAME)
	for floor_index in floors:
		var sill := _g + bottom + (floor_index + 0.12) * pitch
		if floor_index < dressed_rows:
			kit_casements(bays, [sill], pitch * 0.69, half, frame, glass, Bars.MULLION, false)
		else:
			kit_panes(bays, [sill], half * 2.0, pitch * 0.69, glass, 0.06)
	kit_face(0.03)
	kit_shade(0.02, width - 0.02, _g + top - 0.025, 0.18, CROWN_FRAME)
	kit_face(0.0)


## Tall ground-floor bays sit between stone piers beneath the entrance canopy.
func _crown_lobby(width: float, bottom: float, top: float, rhythm: Array, door: int, trim: Color, street: bool) -> void:
	if width < 1.45 or rhythm.is_empty():
		return
	var bays := kit_rhythm(0.0, width, rhythm)
	var half := width / rhythm.size() * 0.36
	var sill := _g + bottom + 0.42
	var h := top - bottom - 0.72
	if not street:
		kit_panes(bays, [sill], half * 2.0, h, PAL_GLASS_STEEL)
		return
	kit_flat(width + 1.0)
	var skip: Array[Vector2i] = []
	if door >= 0:
		skip.append(Vector2i(door, 0))
		var u := bays[door]
		var pane_half := minf(1.03, half * 0.88)
		kit_door(u, _g + bottom - 0.03, 2.85, minf(1.25, half), trim, PAL_GLASS_NAVY)
		_kquad(u - pane_half, u + pane_half, sill, _g + bottom + 2.65, 0.10, PAL_GLASS_STEEL, M_PAVILION)
		kit_casements([u], [_g + bottom + 3.29], top - bottom - 3.65, half,
				CROWN_FRAME, PAL_GLASS_STEEL, Bars.MULLION, false)
		var reach := minf(half * 1.70, minf(u, width - u) - 0.16)
		kit_ledge(u - reach, u + reach, _g + bottom + 3.04, 0.19, CROWN_FRAME, 1.35)
		kit_shade(u - reach, u + reach, _g + bottom + 3.04, 0.17, CROWN_FRAME)
	kit_casements(bays, [sill], h, half, trim, PAL_GLASS_STEEL, Bars.MULLION,
			false, Color.TRANSPARENT, skip)
	kit_ledge(0.025, width - 0.025, _g + bottom - 0.04, 0.29, CROWN_PLINTH, 0.12)
	kit_shade(0.02, width - 0.02, _g + top - 0.02, 0.23, CROWN_STONE)


# --- Wola Center, Przyokopowa (docs/landmarks/specs/wola_center.md) ---------------------------

const WOLA_CENTER_AT := Vector2(-3030.0, 287.0)
const WOLA_CENTER_AXIS := Vector2(44.5, -9.1)
const WOLA_CENTER_WALL := Color("#35414c")
const WOLA_CENTER_METAL := Color("#84939a")
const WOLA_CENTER_FRAME := Color("#232a31")
const WOLA_CENTER_GLASS := Color("#627684")
const WOLA_CENTER_DECK := Color("#626956")
const WOLA_CENTER_LOW := 16.0
const WOLA_CENTER_HIGH := 28.0
const WOLA_CENTER_TOP := 48.5
const WOLA_CENTER_ATRIUM := 18.8

# The north and south wings meet the towers at the setbacks in the named outline.
const WOLA_CENTER_NORTH := [[-43.1, -37.1], [2.3, -37.1], [2.2, -32.3], [7.5, -32.2],
		[7.7, -37.5], [61.8, -28.5], [54.1, 6.0], [28.2, 1.9], [28.2, -18.6],
		[8.3, -18.6], [8.3, -11.7], [-19.8, -11.7], [-19.8, -19.2], [-38.5, -19.2],
		[-38.5, -13.5], [-43.2, -13.4]]
const WOLA_CENTER_SOUTH := [[-38.5, -7.8], [-38.5, 20.8], [8.3, 20.8], [28.2, 20.6],
		[31.6, 20.6], [34.0, 41.0], [-15.4, 38.1], [-15.6, 31.2], [-42.9, 31.3],
		[-39.8, -7.6]]
const WOLA_CENTER_WEST_BAR := [[-38.5, -19.2], [-19.8, -19.2], [-19.8, 20.8], [-38.5, 20.8]]
const WOLA_CENTER_EAST_BAR := [[8.3, -18.6], [28.2, -18.6], [28.2, 20.6], [8.3, 20.8]]
const WOLA_CENTER_PLAZA_BAYS := [-0.6, 1, 1, 1.35, 1, 1, -0.6]
const WOLA_CENTER_WING_BAYS := [[1, 1, 1], [1, 1, 1, -0.25, 1, 1, 1.3],
		[1, 1, 1, 1, -0.28, 1, 1, 1, 1], [1, 1, 1, -0.23, 1, 1, 1, -0.23, 1, 1, 1]]


## Leave the plaza recess between the two podium wings and span the central slot with glass.
func _build_wola_center(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	kit_front(WOLA_CENTER_AT, WOLA_CENTER_AT + WOLA_CENTER_AXIS)
	var north := _lpoly(WOLA_CENTER_NORTH)
	var south := _lpoly(WOLA_CENTER_SOUTH)
	var west_bar := _lpoly(WOLA_CENTER_WEST_BAR)
	var east_bar := _lpoly(WOLA_CENTER_EAST_BAR)
	var well := _rect(43.0, -11.0, 6.6, 5.7)
	_prism(north, _g - 0.7, _g + WOLA_CENTER_LOW, WOLA_CENTER_WALL, Color.TRANSPARENT)
	_cap_holes(north, [well], _g + WOLA_CENTER_LOW, WOLA_CENTER_DECK)
	for i in well.size():
		var a := well[i]
		var b := well[(i + 1) % well.size()]
		_wall(a, b, _g + 12.5, _g + WOLA_CENTER_LOW, -_out(well, a, b), WOLA_CENTER_METAL)
	_cap(well, _g + 12.5, WOLA_CENTER_GLASS.darkened(0.48))
	_parapet(well, _g + WOLA_CENTER_LOW, 0.45, WOLA_CENTER_METAL)
	_prism(south, _g - 0.7, _g + WOLA_CENTER_HIGH, WOLA_CENTER_WALL, WOLA_CENTER_DECK)
	for bar in [west_bar, east_bar]:
		_prism(bar, _g - 0.7, _g + WOLA_CENTER_TOP, WOLA_CENTER_WALL, WOLA_CENTER_FRAME)
		_parapet(_ring_out(bar, -0.18), _g + WOLA_CENTER_TOP, 1.0, WOLA_CENTER_FRAME)
	_wola_center_roofs()
	_wola_center_wing_fronts(north, WOLA_CENTER_LOW, 3, [0, 4, 5, 6, 15])
	_wola_center_wing_fronts(south, WOLA_CENTER_HIGH, 6, [4, 5, 7, 8])
	_wola_center_bar_fronts(west_bar, 1)
	_wola_center_bar_fronts(east_bar, 3)
	_wola_center_plaza()
	_collide(kit_ccw(outline))


## Roof banks sit within the rim, with the rooftop screen at the east end of the complex.
func _wola_center_roofs() -> void:
	var y := _g + WOLA_CENTER_TOP
	for u: float in [-29.2, 18.25]:
		_lbox(u, -0.15, 4.1, 13.1, y, y + 2.15, WOLA_CENTER_FRAME)
		_lbox(u - 0.15, -1.25, 2.4, 10.5, y + 2.15, y + 2.85, WOLA_CENTER_METAL)
		for v: float in [-12.1, -7.4, 3.3, 8.2, 13.2]:
			_lbox(u + 5.7, v, 1.2, 1.05, y, y + 1.15, PAL_ROOF_PALE)
			_lbox(u - 5.75, v, 0.95, 0.85, y, y + 1.0, WOLA_CENTER_METAL)
	_lbox(18.25, 12.3, 8.25, 4.2, y, y + 5.95, WOLA_CENTER_FRAME)
	_lbox(26.46, 12.3, 0.13, 4.16, y + 3.75, y + 5.65, Color("#647d3c"))
	_lbox(18.25, 16.49, 8.20, 0.13, y + 3.75, y + 5.65, Color("#647d3c"))
	y = _g + WOLA_CENTER_HIGH
	_lbox(15.1, 30.2, 12.0, 4.0, y, y + 1.65, WOLA_CENTER_FRAME)
	_lbox(12.3, 30.2, 5.5, 2.65, y + 1.65, y + 3.15, WOLA_CENTER_METAL)
	_lbox(-29.9, 24.8, 2.9, 1.6, y, y + 1.8, WOLA_CENTER_METAL)
	y = _g + WOLA_CENTER_LOW
	_lbox(-2.0, -18.0, 6.7, 3.3, y, y + 2.6, WOLA_CENTER_FRAME)
	_lbox(-3.45, -17.1, 2.9, 1.3, y + 2.6, y + 3.45, WOLA_CENTER_METAL)
	var atrium := _lrect(Rect2(-19.8, -11.7, 28.1, 32.5))
	_prism(atrium, _g - 0.7, _g + WOLA_CENTER_ATRIUM, WOLA_CENTER_FRAME, WOLA_CENTER_GLASS.darkened(0.20))
	_lbox(-5.75, -2.3, 13.7, 8.95, _g + WOLA_CENTER_ATRIUM,
			_g + WOLA_CENTER_ATRIUM + 0.18, WOLA_CENTER_GLASS.darkened(0.12))
	y = _g + WOLA_CENTER_ATRIUM + 0.18
	for u: float in _spread(-19.4, 7.9, 14):
		_lbox(u, -2.3, 0.055, 8.90, y, y + 0.10, WOLA_CENTER_METAL)
	for v: float in _spread(-11.2, 6.6, 9):
		_lbox(-5.75, v, 13.64, 0.055, y + 0.01, y + 0.16, WOLA_CENTER_METAL)


## Break the graphite ribbons at the street recesses, with glazing grouped by floor.
func _wola_center_wing_fronts(ring: PackedVector2Array, top: float, floors: int, street: Array) -> void:
	var pitch := (top - 4.6) / floors
	for i: int in street:
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		var rhythm: Array = WOLA_CENTER_WING_BAYS[0]
		if width > 41.0:
			rhythm = WOLA_CENTER_WING_BAYS[3]
		elif width > 31.0:
			rhythm = WOLA_CENTER_WING_BAYS[2]
		elif width > 20.0:
			rhythm = WOLA_CENTER_WING_BAYS[1]
		var bays := kit_rhythm(0.35, width - 0.35, rhythm)
		var units := 0.0
		for span: float in rhythm:
			units += absf(span)
		var bay := (width - 0.7) / units
		var half := bay * 0.38
		var bands: Array[Vector3] = []
		var start := 0.35
		var end := start
		var count := 0
		for span: float in rhythm + [0.0]:
			if span > 0.0:
				end += span * bay
				count += 1
				continue
			if count > 0:
				bands.append(Vector3(start + 0.13, end - 0.13, count))
			end -= span * bay
			start = end
			count = 0
		kit_flat(width + 1.0)
		for u: float in bays:
			kit_shopfront(u, _g + 0.26, _g + 3.44, half, WOLA_CENTER_FRAME,
					WOLA_CENTER_GLASS, WOLA_CENTER_WALL)
		kit_shade(0.1, width - 0.1, _g + 4.49, 0.24, WOLA_CENTER_FRAME)
		kit_shade(0.1, width - 0.1, _g + top - 0.06, 0.36, WOLA_CENTER_FRAME)
		for row in floors:
			var y := _g + 4.6 + row * pitch
			# Several short ribbons retain the stone joints on the long street frontage.
			for band in bands:
				kit_ribbon(band.x, band.y, y + pitch * 0.59, pitch * 0.28,
						(band.y - band.x) / band.z, WOLA_CENTER_FRAME, WOLA_CENTER_GLASS)
			_kquad(0.11, width - 0.11, y + pitch * 0.44, y + pitch * 0.49,
					0.03, WOLA_CENTER_METAL.darkened(0.28))


## Use narrow vertical slots on the street and continuous glazing beside the atrium.
func _wola_center_bar_fronts(ring: PackedVector2Array, court: int) -> void:
	var pitch := (WOLA_CENTER_TOP - 5.1) / 11.0
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		var span := width - 0.54
		var y := _g + 5.1
		if i == court:
			kit_curtain(0.27, width - 0.27, _g + WOLA_CENTER_ATRIUM + 0.25,
					_g + WOLA_CENTER_TOP - 0.75, span / 14.0, pitch,
					WOLA_CENTER_GLASS.darkened(0.1), WOLA_CENTER_WALL, WOLA_CENTER_METAL.darkened(0.29))
		else:
			var count := 15 if width > 30.0 else 8
			var bay := span / count
			kit_flat(width + 1.0)
			for row in 11:
				kit_ribbon(0.27, width - 0.27, y + row * pitch + 0.55, pitch - 1.0,
						bay, WOLA_CENTER_FRAME, WOLA_CENTER_GLASS)
			# Full-height graphite fins cover the ribbon joints and narrow the vision panes.
			for k in count + 1:
				var u := 0.27 + bay * k
				var half := 0.22 if k % 3 == 0 else 0.13
				_kquad(u - half, u + half, y, _g + WOLA_CENTER_TOP - 0.48,
						0.12, WOLA_CENTER_WALL.darkened(0.16))
		kit_shade(0.12, width - 0.12, _g + WOLA_CENTER_TOP - 0.04, 0.29, WOLA_CENTER_FRAME)


## Put the lit entry and its canopy on the recessed east tower face.
func _wola_center_plaza() -> void:
	kit_front(WOLA_CENTER_AT, WOLA_CENTER_AT + WOLA_CENTER_AXIS)
	var width := kit_front(_w(28.2, 20.6), _w(28.2, 1.9))
	var bays := kit_rhythm(0.0, width, WOLA_CENTER_PLAZA_BAYS)
	for u: float in bays:
		kit_shopfront(u, _g + 0.18, _g + 3.6, 1.25, WOLA_CENTER_FRAME,
				WOLA_CENTER_GLASS, WOLA_CENTER_METAL.darkened(0.32))
	var door: float = bays[2]
	_kquad(door + 0.62, door + 1.33, _g + 0.26, _g + 3.49,
			0.085, WOLA_CENTER_GLASS, M_PAVILION)
	kit_canopy(door, _g + 4.9, 3.35, 1.75, WOLA_CENTER_FRAME, WOLA_CENTER_WALL)
	kit_shade(0.2, width - 0.2, _g + 5.05, 0.13, WOLA_CENTER_FRAME)


# --- V Tower, Chmielna (docs/landmarks/specs/v_tower.md) -------------------------------------

const V_TOWER_AT := Vector2(-2107.0, 764.0)
const V_TOWER_AXIS := Vector2(68.3, -23.6)
const V_TOWER_WALL := Color("#77716b")
const V_TOWER_ACCENT := Color("#a38b78")
const V_TOWER_FRAME := Color("#29323c")
const V_TOWER_GLASS := Color("#253b58")
const V_TOWER_ROOF := Color("#6a6d70")
const V_TOWER_DECK := 26.1
const V_TOWER_SKIN_START := 15.8
const V_TOWER_SHOULDER := 74.4
const V_TOWER_CROWN := 79.8
const V_TOWER_TOP := 86.0
const V_TOWER_STREET_BAYS := [1, 1, 1, 1, 1, 1, -0.45, 1, 1, 1, 1, 1, 1]
const V_TOWER_LOBBY_BAYS := [1, 1.25, 1.25, 1]

# Follow the inner podium edge to preserve the courts and the setback at the Chmielna entry.
const V_TOWER_PODIUM := [[-6.0, -39.2], [-5.9, -25.3], [-20.7, -25.2], [-20.7, -23.2],
		[-22.6, -23.3], [-22.6, -10.5], [-27.8, -10.5], [-27.8, 10.4], [-22.7, 10.3],
		[-22.7, 22.7], [-20.7, 22.8], [-20.6, 24.8], [19.9, 24.9], [19.8, 23.1],
		[21.8, 23.2], [21.8, 10.4], [27.1, 10.4], [27.0, -10.2], [21.6, -10.3],
		[21.6, -23.4], [19.7, -23.4], [19.8, -25.3], [5.1, -25.3], [5.1, -39.2],
		[35.7, -39.2], [35.9, 38.6], [-36.4, 38.6], [-36.5, -39.2]]
const V_TOWER_SHAFT := [[-15.8, -13.8], [14.4, -13.9], [14.4, -12.2], [16.2, -12.2],
		[16.3, -3.0], [14.5, -2.9], [14.5, 2.2], [16.3, 2.1], [16.3, 12.0],
		[14.5, 11.9], [14.5, 13.2], [-15.6, 13.2], [-15.6, 12.0], [-17.1, 12.0],
		[-17.2, 2.2], [-15.7, 2.3], [-15.7, -2.9], [-17.3, -2.9], [-17.3, -12.2],
		[-15.8, -12.2]]


## Keep the street ring low and the mirror shaft independent so the courtyards read from above.
func _build_v_tower(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	kit_front(V_TOWER_AT, V_TOWER_AT + V_TOWER_AXIS)
	var podium := _lpoly(V_TOWER_PODIUM)
	var shaft := _lpoly(V_TOWER_SHAFT)
	var north_link := _lpoly([[-5.9, -33.7], [5.1, -33.7], [5.1, -25.3], [8.5, -25.3],
			[8.55, -13.877], [-9.4, -13.821], [-9.45, -25.3], [-5.9, -25.3]])
	var south_link := _lrect(Rect2(-6.2, 13.2, 11.5, 11.65))
	_prism(podium, _g - 1.0, _g + V_TOWER_DECK, V_TOWER_WALL, V_TOWER_ROOF)
	_parapet(_ring_out(podium, -0.22), _g + V_TOWER_DECK, 0.62, V_TOWER_ACCENT)
	_prism(north_link, _g - 0.7, _g + 19.8, V_TOWER_FRAME, V_TOWER_GLASS)
	_prism(south_link, _g - 0.7, _g + 12.4, V_TOWER_FRAME, V_TOWER_ROOF)
	_prism(shaft, _g - 0.7, _g + V_TOWER_SKIN_START, V_TOWER_FRAME, Color.TRANSPARENT)
	var mirror := skin_use(S_MIRROR, Use.OFFICE)
	_prism(shaft, _g + V_TOWER_SKIN_START, _g + V_TOWER_SHOULDER, V_TOWER_GLASS, V_TOWER_ROOF, mirror, M_STONE)
	_v_tower_roofs()
	_v_tower_podium_fronts(podium)
	_v_tower_lower_glass(shaft)
	_v_tower_lobbies(north_link, south_link, podium)
	_collide(kit_ccw(outline))


## Model the stepped mechanical enclosure and the four smaller podium plant banks.
func _v_tower_roofs() -> void:
	kit_use(Use.SERVICE)
	var shoulder := _g + V_TOWER_SHOULDER
	var crown := _g + V_TOWER_CROWN
	var top := _g + V_TOWER_TOP
	var deck := _rect(-0.65, -0.35, 15.0, 12.95)
	var screen := _rect(-0.7, -0.55, 12.35, 9.85)
	_prism(deck, shoulder, crown, V_TOWER_GLASS, V_TOWER_ROOF,
			skin_use(S_DARK, Use.SERVICE), M_STONE)
	_prism(screen, crown, top - 1.05, V_TOWER_FRAME, V_TOWER_ROOF)
	_parapet(screen, top - 1.05, 1.05, V_TOWER_FRAME)
	_lbox(-3.4, -0.5, 4.3, 4.6, top - 1.05, top - 0.17, V_TOWER_ROOF)
	_lbox(6.2, -0.6, 2.9, 5.5, top - 1.05, top - 0.28, V_TOWER_ROOF)
	var podium_y := _g + V_TOWER_DECK
	for side: float in [-1.0, 1.0]:
		for end: float in [-1.0, 1.0]:
			_lbox(side * 23.7, end * 29.6, 3.1, 2.4, podium_y, podium_y + 1.8, V_TOWER_FRAME)
	for i in screen.size():
		var a := screen[i]
		var b := screen[(i + 1) % screen.size()]
		var width := kit_front_out(a, b, _out(screen, a, b))
		kit_ribbon(0.55, width - 0.55, crown + 1.15, 2.9, width / 9.0,
				V_TOWER_FRAME, V_TOWER_GLASS.darkened(0.16))


## Carry the closely spaced tall slots around the stone ring and simplify the inner returns.
func _v_tower_podium_fronts(podium: PackedVector2Array) -> void:
	kit_use(Use.OFFICE)
	var pitch := (V_TOWER_DECK - 5.1) / 5.0
	for i in podium.size():
		var a := podium[i]
		var b := podium[(i + 1) % podium.size()]
		var width := kit_front_out(a, b, _out(podium, a, b))
		if i in [23, 24, 25, 26, 27]:
			var fields := 2 if i in [24, 25, 26] else 1
			var field := width / fields
			for k in fields:
				var start := k * field + 0.72
				var end := (k + 1) * field - 0.72
				var bays := kit_rhythm(start, end, V_TOWER_STREET_BAYS)
				var bay := (end - start) / 12.45
				for row in 5:
					var y := _g + 5.1 + pitch * row
					kit_ribbon(start, end, y + 0.14, pitch - 0.54, bay,
							V_TOWER_FRAME, V_TOWER_GLASS.lightened(0.32))
				# The stone between the slots is wide enough to read across the street.
				for j in bays.size() - 1:
					var pier: float = (bays[j] + bays[j + 1]) * 0.5
					var half: float = bay * (0.33 if j == 5 else 0.19)
					_kquad(pier - half, pier + half, _g + 5.19, _g + V_TOWER_DECK - 0.34,
							0.108, V_TOWER_WALL)
				for j in range(0, bays.size(), 2):
					var u: float = (bays[j] + bays[j + 1]) * 0.5
					if i == 25 and absf(u - width * 0.5) < 5.5:
						continue
					kit_shopfront(u, _g + 0.18, _g + 3.92, bay * 0.92,
							V_TOWER_FRAME, V_TOWER_GLASS.lightened(0.30), V_TOWER_ACCENT)
			if i == 25:
				kit_shade(0.12, width * 0.5 - 5.29, _g + 5.01, 0.29, V_TOWER_FRAME)
				kit_shade(width * 0.5 + 5.29, width - 0.12, _g + 5.01, 0.29, V_TOWER_FRAME)
			else:
				kit_shade(0.12, width - 0.12, _g + 5.01, 0.29, V_TOWER_FRAME)
			kit_shade(0.12, width - 0.12, _g + V_TOWER_DECK - 0.02, 0.24, V_TOWER_FRAME)
		elif width > 5.0:
			var count := 4 if width > 17.0 else 2
			for row in 5:
				kit_ribbon(0.42, width - 0.42, _g + 5.1 + pitch * row + 0.65,
						pitch - 1.22, (width - 0.84) / count, V_TOWER_FRAME, V_TOWER_GLASS.lightened(0.23))
			kit_ribbon(0.42, width - 0.42, _g + 0.55, 3.29,
					(width - 0.84) / count, V_TOWER_FRAME, V_TOWER_GLASS.lightened(0.23))


## Dress the first four levels in the courts, where the shaft is visible below its mirror skin.
func _v_tower_lower_glass(shaft: PackedVector2Array) -> void:
	kit_use(Use.OFFICE)
	for i in shaft.size():
		var a := shaft[i]
		var b := shaft[(i + 1) % shaft.size()]
		var width := kit_front_out(a, b, _out(shaft, a, b))
		if width < 3.0:
			continue
		var count := 12 if width > 25.0 else 3
		for row in 4:
			kit_ribbon(0.20, width - 0.20, _g + 0.70 + row * 3.85, 3.02,
					(width - 0.40) / count, V_TOWER_FRAME, V_TOWER_GLASS.lightened(0.21))


## Frame the public approaches on their own walls and light the central door glass.
func _v_tower_lobbies(north: PackedVector2Array, south: PackedVector2Array, podium: PackedVector2Array) -> void:
	kit_use(Use.LOBBY)
	var width := kit_front_out(north[0], north[1], _out(north, north[0], north[1]))
	kit_curtain(0.28, width - 0.28, _g + 5.5, _g + 19.55, 1.47, 3.5,
			V_TOWER_GLASS.lightened(0.36), V_TOWER_FRAME, V_TOWER_ACCENT)
	var bays := kit_rhythm(0.25, width - 0.25, V_TOWER_LOBBY_BAYS)
	for u: float in bays:
		kit_shopfront(u, _g + 0.13, _g + 3.85, 1.04, V_TOWER_FRAME,
				V_TOWER_GLASS.lightened(0.37), V_TOWER_ACCENT)
	_kquad(width * 0.33, width * 0.67, _g + 0.3, _g + 3.62,
			0.101, V_TOWER_GLASS.lightened(0.47), M_PAVILION)
	kit_canopy(width * 0.5, _g + 5.22, width * 0.47, 2.25, V_TOWER_FRAME, V_TOWER_WALL)
	var left := _w(0.33, 2.26)
	var right := _w(width - 0.33, 2.26)
	var back_left := _w(0.33, 0.11)
	var back_right := _w(width - 0.33, 0.11)
	var front_y := _g + 5.48
	var back_y := _g + 8.02
	var edge_a := Vector3(left.x, front_y, left.y)
	var edge_b := Vector3(right.x, front_y, right.y)
	var head_a := Vector3(back_left.x, back_y, back_left.y)
	var head_b := Vector3(back_right.x, back_y, back_right.y)
	var normal := (edge_b - edge_a).cross(head_a - edge_a).normalized()
	_quad(edge_a, edge_b, head_b, head_a, normal, V_TOWER_GLASS.lightened(0.24))
	_beam(edge_a, head_a, 0.18, V_TOWER_ACCENT)
	_beam(edge_b, head_b, 0.18, V_TOWER_ACCENT)

	var a := south[2]
	var b := south[3]
	width = kit_front_out(a, b, _out(south, a, b))
	kit_curtain(0.24, width - 0.24, _g + 0.5, _g + 12.17, 1.48, 3.7,
			V_TOWER_GLASS.lightened(0.23), V_TOWER_FRAME, V_TOWER_ACCENT)
	a = podium[25]
	b = podium[26]
	width = kit_front_out(a, b, _out(podium, a, b))
	var door := width * 0.5
	kit_shopfront(door, _g + 0.14, _g + 3.92, 4.3, V_TOWER_FRAME,
			V_TOWER_GLASS.lightened(0.35), V_TOWER_ACCENT)
	_kquad(door + 1.9, door + 4.02, _g + 0.26, _g + 3.78,
			0.085, V_TOWER_GLASS.lightened(0.43), M_PAVILION)
	kit_canopy(door, _g + 5.16, 5.24, 1.75, V_TOWER_FRAME, V_TOWER_WALL)


# --- Sienna Center (docs/landmarks/specs/sienna_center.md) -------------------------------------

const SIENNA_CENTER_RING := [
	Vector2(-1970.8, 406.7), Vector2(-1990.2, 453.4), Vector2(-2035.4, 467.0),
	Vector2(-2051.9, 426.1), Vector2(-2044.5, 410.5), Vector2(-1983.9, 392.4),
]
const SIENNA_CENTER_COURT := [
	Vector2(-1987.8, 409.1), Vector2(-2000.5, 439.3), Vector2(-2024.5, 447.1),
	Vector2(-2030.1, 442.7), Vector2(-2035.7, 428.0), Vector2(-2032.8, 421.9),
]
const SIENNA_CENTER_RHYTHMS := [
	[1, 1, 1, 1, 1, 1, 1, -1.35, 1, 1, 1],
	[1, 1, 1, 1, -1.2, 1, 1, 1, 1, 1],
	[1, 1, 1, -1.25, 1, 1, 1, -1.25, 1, 1, 1],
	[1, 1, 1],
	[1, 1, 1, 1, 1, 1, 1, -1.3, 1, 1, 1, 1, 1, 1],
	[1, 1, 1],
]
const SIENNA_CENTER_WALL := Color("#c5c3b9")
const SIENNA_CENTER_ACCENT := Color("#777366")
const SIENNA_CENTER_FRAME := Color("#38454d")
const SIENNA_CENTER_GLASS := Color("#7697ac")
const SIENNA_CENTER_ROOF := Color("#a3a6a8")
const SIENNA_CENTER_SLOT_TOP := 21.25
const SIENNA_CENTER_EAVE := 28.1
const SIENNA_CENTER_TERRACE := 31.4
const SIENNA_CENTER_CROWN := 33.7
const SIENNA_CENTER_RECESS := 1.45
const SIENNA_CENTER_DRIVEWAY := 4.65


func _build_sienna_center(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	var ring := PackedVector2Array(SIENNA_CENTER_RING)
	var court := PackedVector2Array(SIENNA_CENTER_COURT)
	_g = _ground_under(outline)
	_mode = M_STONE
	var foot := _g - 0.65
	var gate := PackedVector2Array()
	for edge in ring.size():
		var a := ring[edge]
		var b := ring[(edge + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		var slots := _sienna_center_slots(width, SIENNA_CENTER_RHYTHMS[edge])
		var driveway := edge == 4
		_sienna_center_shell(width, foot, slots, driveway)
		if driveway:
			gate = _sienna_center_driveway(slots[0], court[5], court[0], foot)
		_sienna_center_street(width, SIENNA_CENTER_RHYTHMS[edge], slots, edge)
	for edge in court.size():
		var a := court[edge]
		var b := court[(edge + 1) % court.size()]
		var out := -_out(court, a, b)
		if edge == 5:
			var soffit := _g + SIENNA_CENTER_DRIVEWAY
			_wall(a, b, soffit, _g + SIENNA_CENTER_CROWN, out, SIENNA_CENTER_WALL)
			_wall(a, gate[0], foot, soffit, out, SIENNA_CENTER_WALL)
			_wall(gate[1], b, foot, soffit, out, SIENNA_CENTER_WALL)
			_wola_office_wall_collision(a, gate[0], out)
			_wola_office_wall_collision(gate[1], b, out)
		else:
			_wall(a, b, foot, _g + SIENNA_CENTER_CROWN, out, SIENNA_CENTER_WALL)
			_wola_office_wall_collision(a, b, out)
		var width := kit_front_out(a, b, out)
		var cols := _spread(0.5, width - 0.5, [4, 4, 2, 3, 2, 7][edge])
		kit_panes(cols, [_g + 5.8, _g + 9.6, _g + 13.4, _g + 17.2, _g + 21.0, _g + 24.8],
				1.45, 1.9, SIENNA_CENTER_GLASS.darkened(0.15))
	_cap(court, map.terrain_height(-2010.0, 429.0) + 0.22, Color("#77756f"))
	_sienna_center_roof(ring, court)


## A negative rhythm width sets the position and width of a recessed entrance stack.
func _sienna_center_slots(width: float, rhythm: Array) -> Array[Vector2]:
	var units := 0.0
	for span: float in rhythm:
		units += absf(span)
	var scale := (width - 1.2) / units
	var cursor := 0.6
	var slots: Array[Vector2] = []
	for span: float in rhythm:
		var next := cursor + absf(span) * scale
		if span < 0.0:
			slots.append(Vector2(cursor, next))
		cursor = next
	return slots


## Granite spans over the glazing slots, with return jambs and a soffit in each cut.
func _sienna_center_shell(width: float, foot: float, slots: Array[Vector2], driveway: bool) -> void:
	var head := _g + SIENNA_CENTER_SLOT_TOP
	var last := 0.0
	for span in slots:
		var a := _w(span.x, 0.0)
		var b := _w(span.y, 0.0)
		var inner_a := _w(span.x, -SIENNA_CENTER_RECESS)
		var inner_b := _w(span.y, -SIENNA_CENTER_RECESS)
		_wall(_w(last, 0.0), a, foot, head, _b, SIENNA_CENTER_WALL)
		_wall(a, inner_a, foot, head, _a, SIENNA_CENTER_ACCENT)
		var glass_foot := _g + SIENNA_CENTER_DRIVEWAY if driveway else foot
		_wall(inner_a, inner_b, glass_foot, head, _b, SIENNA_CENTER_FRAME)
		_wall(inner_b, b, foot, head, -_a, SIENNA_CENTER_ACCENT)
		_quad(Vector3(a.x, head, a.y), Vector3(b.x, head, b.y),
				Vector3(inner_b.x, head, inner_b.y), Vector3(inner_a.x, head, inner_a.y),
				Vector3.DOWN, SIENNA_CENTER_ACCENT)
		_wola_office_wall_collision(_w(last, 0.0), a, _b)
		_wola_office_wall_collision(a, inner_a, _a)
		if not driveway:
			_wola_office_wall_collision(inner_a, inner_b, _b)
		_wola_office_wall_collision(inner_b, b, -_a)
		last = span.y
	_wall(_w(last, 0.0), _w(width, 0.0), foot, head, _b, SIENNA_CENTER_WALL)
	_wall(_w(0.0, 0.0), _w(width, 0.0), head, _g + SIENNA_CENTER_EAVE, _b, SIENNA_CENTER_WALL)
	_wola_office_wall_collision(_w(last, 0.0), _w(width, 0.0), _b)


## Continue the Sienna driveway under the north wing to its opening on the courtyard wall.
func _sienna_center_driveway(slot: Vector2, court_west: Vector2, court_east: Vector2,
		foot: float) -> PackedVector2Array:
	var east := _w(slot.x, -SIENNA_CENTER_RECESS)
	var west := _w(slot.y, -SIENNA_CENTER_RECESS)
	var court_edge := court_east - court_west
	var inner_east: Vector2 = Geometry2D.line_intersects_line(east, -_b, court_west, court_edge)
	var inner_west: Vector2 = Geometry2D.line_intersects_line(west, -_b, court_west, court_edge)
	var head := _g + SIENNA_CENTER_DRIVEWAY
	_wall(east, inner_east, foot, head, _a, SIENNA_CENTER_ACCENT)
	_wall(west, inner_west, foot, head, -_a, SIENNA_CENTER_ACCENT)
	_quad(Vector3(east.x, head, east.y), Vector3(west.x, head, west.y),
			Vector3(inner_west.x, head, inner_west.y), Vector3(inner_east.x, head, inner_east.y),
			Vector3.DOWN, SIENNA_CENTER_ACCENT)
	_wola_office_wall_collision(east, inner_east, _a)
	_wola_office_wall_collision(west, inner_west, -_a)
	return PackedVector2Array([inner_west, inner_east])


## Five rows of punched granite bays stop at the entrance cuts, with two continuous rows above.
func _sienna_center_street(width: float, rhythm: Array, slots: Array[Vector2], edge: int) -> void:
	var upper: Array = []
	var units := 0.0
	for span: float in rhythm:
		units += absf(span)
		upper.append(absf(span))
	var bay := (width - 1.2) / units
	kit_flat(width / 3.0)
	var lower_rows := [_g + 5.65, _g + 8.83, _g + 12.05, _g + 15.27, _g + 18.49]
	var upper_rows := [_g + 21.72, _g + 24.86]
	kit_casements(kit_rhythm(0.6, width - 0.6, rhythm), lower_rows, 1.87, bay * 0.32,
			SIENNA_CENTER_FRAME, SIENNA_CENTER_GLASS, Bars.NONE, false)
	kit_casements(kit_rhythm(0.6, width - 0.6, upper), upper_rows, 1.72, bay * 0.32,
			SIENNA_CENTER_FRAME, SIENNA_CENTER_GLASS, Bars.NONE, false)
	var last := 0.5
	var first := true
	for slot in slots:
		kit_shop_band(last, slot.x - 0.22, _g + 0.38, _g + 4.55, bay * 1.16, SIENNA_CENTER_GLASS.darkened(0.23))
		var mid := (slot.x + slot.y) * 0.5
		var half := (slot.y - slot.x) * 0.5
		kit_face(-SIENNA_CENTER_RECESS)
		kit_curtain(slot.x + 0.19, slot.y - 0.19, _g + 5.0, _g + 20.98, half - 0.19, 3.2,
				SIENNA_CENTER_GLASS.darkened(0.17), SIENNA_CENTER_FRAME, SIENNA_CENTER_ACCENT)
		if edge != 4:
			kit_shopfront(mid, _g + 0.26, _g + 3.45, half - 0.30,
					SIENNA_CENTER_FRAME, SIENNA_CENTER_GLASS, SIENNA_CENTER_ACCENT)
			_kquad(mid - 0.5, mid + 0.5, _g + 2.72, _g + 3.32, -SIENNA_CENTER_RECESS + 0.09,
					SIENNA_CENTER_GLASS, M_PAVILION)
		if first and edge in [0, 2]:
			kit_canopy(mid, _g + 4.68, half - 0.14, SIENNA_CENTER_RECESS + 0.75,
					SIENNA_CENTER_FRAME, SIENNA_CENTER_ACCENT)
		kit_face(0.0)
		last = slot.y + 0.22
		first = false
	kit_shop_band(last, width - 0.5, _g + 0.38, _g + 4.55, bay * 1.16, SIENNA_CENTER_GLASS.darkened(0.23))


## The outer terraces and the slimmer service rim share the same opening into the court.
func _sienna_center_roof(ring: PackedVector2Array, court: PackedVector2Array) -> void:
	var belt := _ring_out(ring, -2.1)
	var crown := _ring_out(ring, -5.6)
	_strip(belt, ring, _g + SIENNA_CENTER_EAVE, SIENNA_CENTER_ROOF)
	_prism(belt, _g + SIENNA_CENTER_EAVE, _g + SIENNA_CENTER_TERRACE, SIENNA_CENTER_WALL, Color.TRANSPARENT)
	_strip(crown, belt, _g + SIENNA_CENTER_TERRACE, SIENNA_CENTER_ROOF.lightened(0.1))
	_prism(crown, _g + SIENNA_CENTER_TERRACE, _g + SIENNA_CENTER_CROWN,
			SIENNA_CENTER_ROOF.lightened(0.21), Color.TRANSPARENT)
	_cap_holes(crown, [court], _g + SIENNA_CENTER_CROWN, SIENNA_CENTER_ROOF)
	kit_front(Vector2(-2023.0, 415.0), Vector2(-2019.0, 413.8))
	for box: Vector4 in [
		Vector4(0.0, 0.0, 3.1, 1.0), Vector4(19.0, 0.0, 2.3, 0.9),
		Vector4(-17.0, 12.0, 1.0, 3.0), Vector4(35.0, 10.0, 1.4, 2.4),
		Vector4(8.0, 32.0, 3.5, 1.0), Vector4(22.7, 29.0, 2.5, 1.0),
	]:
		_lbox(box.x, box.y, box.z, box.w, _g + SIENNA_CENTER_CROWN, _g + SIENNA_CENTER_CROWN + 0.85,
				SIENNA_CENTER_ROOF.lightened(0.37))
	for edge in belt.size():
		var a := belt[edge]
		var b := belt[(edge + 1) % belt.size()]
		var width := kit_front_out(a, b, _out(belt, a, b))
		kit_flat(width / 3.0)
		kit_ribbon(0.5, width - 0.5, _g + 28.62, 1.88, 4.1, SIENNA_CENTER_FRAME, SIENNA_CENTER_GLASS)


# --- Feniks (docs/landmarks/specs/feniks.md) ---------------------------------------------------

const FENIKS_RING := [
	Vector2(-2083.8, 340.4), Vector2(-2071.1, 333.5), Vector2(-2057.0, 370.5),
	Vector2(-2055.2, 372.5), Vector2(-2052.5, 372.9), Vector2(-2048.2, 371.6),
	Vector2(-2049.1, 368.8), Vector2(-2030.7, 363.3), Vector2(-2029.9, 366.2),
	Vector2(-2018.9, 362.9), Vector2(-2013.5, 380.9), Vector2(-2057.8, 394.0),
	Vector2(-2060.3, 394.2), Vector2(-2062.6, 393.3), Vector2(-2064.3, 391.2),
]
const FENIKS_WALL := Color("#c8c3b5")
const FENIKS_SPANDREL := Color("#374650")
const FENIKS_MULLION := Color("#85999f")
const FENIKS_FRAME := Color("#283943")
const FENIKS_GLASS := Color("#7695a4")
const FENIKS_ROOF := Color("#9ea1a4")
const FENIKS_PLINTH := 7.7
const FENIKS_LOWER := 25.1
const FENIKS_UPPER := 28.9
const FENIKS_ZELAZNA_BAYS := [1, 1, 1, 1, -0.4, 1, 1, 1, 1, 1, -0.42, 1, 1, 1, 1]
const FENIKS_SIENNA_BAYS := [-0.3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.3]


## The L reads as one building, with the ground floor set back from the office slab.
func _build_feniks(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	var ring := PackedVector2Array(FENIKS_RING)
	var base := _ring_out(ring, -0.85)
	_g = map.terrain_height(-2073.4, 386.5)
	_mode = M_STONE
	_prism(base, _ground_under(outline) - 0.65, _g + FENIKS_PLINTH, FENIKS_WALL.darkened(0.16), Color.TRANSPARENT)
	_strip(base, ring, _g + FENIKS_PLINTH, FENIKS_WALL.darkened(0.26), true)
	_prism(ring, _g + FENIKS_PLINTH, _g + FENIKS_LOWER, FENIKS_WALL, Color.TRANSPARENT)
	for edge in base.size():
		var a := base[edge]
		var b := base[(edge + 1) % base.size()]
		_wola_office_wall_collision(a, b, _out(base, a, b))
	_feniks_roof(ring)
	_feniks_street(ring, base)


## The tall belt follows the Żelazna edge and steps behind the low Sienna return.
func _feniks_roof(ring: PackedVector2Array) -> void:
	var upper := PackedVector2Array([
		Vector2(-2082.8, 340.5), Vector2(-2074.0, 335.8), Vector2(-2059.8, 373.2),
		Vector2(-2056.7, 377.0), Vector2(-2053.0, 377.6), Vector2(-2044.2, 375.0),
		Vector2(-2044.6, 370.5), Vector2(-2033.1, 367.0), Vector2(-2030.6, 369.5),
		Vector2(-2022.1, 367.0), Vector2(-2018.8, 378.0), Vector2(-2058.1, 389.6),
		Vector2(-2060.4, 389.8), Vector2(-2062.1, 388.8), Vector2(-2063.5, 386.6),
	])
	_strip(upper, ring, _g + FENIKS_LOWER, FENIKS_ROOF)
	_prism(upper, _g + FENIKS_LOWER, _g + FENIKS_UPPER, FENIKS_WALL, FENIKS_ROOF)
	kit_front(Vector2(-2079.5, 341.4), Vector2(-2066.0, 337.3))
	_lbox(2.6, 14.9, 2.1, 13.6, _g + FENIKS_UPPER, _g + 33.6, FENIKS_SPANDREL)
	for v: float in [6.2, 11.0, 15.8, 20.6, 25.4]:
		_lbox(2.6, v, 1.42, 0.95, _g + 33.6, _g + 34.05, FENIKS_MULLION)
	kit_front(Vector2(-2031.8, 375.2), Vector2(-2022.4, 372.4))
	_lbox(0.0, 0.0, 6.7, 3.35, _g + FENIKS_UPPER, _g + 33.1, FENIKS_SPANDREL)
	for u: float in [-4.7, -1.6, 1.6, 4.7]:
		_lbox(u, 0.5, 1.08, 1.7, _g + 33.1, _g + 33.55, FENIKS_MULLION)
	for edge: int in [14, 10, 9, 1, 6]:
		var a := upper[edge]
		var b := upper[(edge + 1) % upper.size()]
		var width := kit_front_out(a, b, _out(upper, a, b))
		kit_flat(width / 3.0)
		var count: int = {14: 22, 10: 15, 9: 5, 1: 13, 6: 5}[edge]
		if edge in [1, 6]:
			kit_ribbon(0.35, width - 0.35, _g + 25.56, 2.82, (width - 0.7) / count,
					FENIKS_FRAME, FENIKS_GLASS)
		else:
			kit_casements(_spread(0.35, width - 0.35, count), [_g + 25.56], 2.82,
					(width - 0.7) / count * 0.29, FENIKS_FRAME, FENIKS_GLASS, Bars.NONE, false)


## Dark glass on Żelazna turns to tall punched bays around the stone corner on Sienna.
func _feniks_street(ring: PackedVector2Array, base: PackedVector2Array) -> void:
	var rows := [_g + 8.22, _g + 12.44, _g + 16.66, _g + 20.88]
	for edge: int in [0, 1, 6, 8, 9, 10, 11, 12, 13, 14]:
		var next := (edge + 1) % ring.size()
		var a := ring[edge]
		var b := ring[next]
		var out := _out(ring, a, b)
		var width := kit_front_out(a, b, out)
		kit_flat(width / 3.0)
		match edge:
			14:
				_feniks_zelazna(width)
			10:
				kit_casements(kit_rhythm(0.35, width - 0.35, FENIKS_SIENNA_BAYS), rows, 3.08,
						0.72, FENIKS_FRAME, FENIKS_GLASS, Bars.NONE, false)
			9, 11, 12, 13:
				var count := 6 if edge == 9 else 1
				kit_casements(_spread(0.08, width - 0.08, count), rows, 3.08, width / count * 0.31,
						FENIKS_FRAME, FENIKS_GLASS, Bars.NONE, false)
			_:
				var count: int = {0: 5, 1: 9, 6: 6, 8: 4}[edge]
				kit_curtain(0.42, width - 0.42, _g + 8.08, _g + 24.52,
						(width - 0.84) / count, 4.11, FENIKS_GLASS, FENIKS_SPANDREL, FENIKS_MULLION)
		width = kit_front_out(base[edge], base[next], out)
		_feniks_shops(width, edge)


## The Żelazna curtain wall has a continuous mullion grid and five rows of grouped vision glass.
func _feniks_zelazna(width: float) -> void:
	var start := 1.38
	var end := width - 1.26
	var bay := (end - start) / 23.0
	_kquad(start, end, _g + 7.86, _g + 24.69, 0.03, FENIKS_SPANDREL)
	kit_flat(width / 5.0)
	kit_face(0.027)
	for floor in 5:
		kit_ribbon(start + 0.08, end - 0.08, _g + 8.85 + 3.27 * floor, 2.5, bay,
				FENIKS_FRAME, FENIKS_GLASS)
	kit_face(0.103)
	kit_lesenes(start, end, _g + 7.86, _g + 24.69, 24, FENIKS_MULLION, 0.063)


## Shop bays sit below the dark mezzanine ribbon and the projecting office floors.
func _feniks_shops(width: float, edge: int) -> void:
	kit_flat(width / 3.0)
	var n: int = {0: 5, 1: 12, 6: 7, 8: 4, 9: 6, 10: 17, 11: 1, 12: 1, 13: 1, 14: 23}[edge]
	kit_ribbon(0.19, width - 0.19, _g + 5.05, 2.17, (width - 0.38) / n, FENIKS_FRAME, FENIKS_GLASS.darkened(0.25))
	if edge == 14:
		var bays := kit_rhythm(0.65, width - 0.65, FENIKS_ZELAZNA_BAYS)
		var half := (width - 1.3) / 13.82 * 0.43
		for u in bays:
			kit_shopfront(u, _g + 0.18, _g + 3.35, half, FENIKS_FRAME, FENIKS_GLASS, FENIKS_SPANDREL)
		kit_canopy(width * 0.5, _g + 4.55, width * 0.45, 1.35, FENIKS_MULLION, FENIKS_WALL)
		_kquad(bays[3] - 0.55, bays[3] + 0.55, _g + 2.44, _g + 3.23, 0.09, FENIKS_GLASS, M_PAVILION)
	elif edge == 10:
		var bays := kit_rhythm(0.7, width - 0.7, FENIKS_SIENNA_BAYS)
		for k in bays.size():
			var u := bays[k]
			if k in [1, 4, 8, 13, 15]:
				kit_shopfront(u, _g + 0.18, _g + 3.12, 0.72,
						FENIKS_FRAME, FENIKS_GLASS, FENIKS_SPANDREL, FENIKS_MULLION)
			else:
				kit_casement(u, _g + 0.85, 2.56, 0.58, FENIKS_FRAME, FENIKS_GLASS, Bars.NONE, false)
		_kquad(bays[1] - 0.45, bays[1] + 0.45, _g + 2.48, _g + 2.99, 0.09, FENIKS_GLASS, M_PAVILION)
	elif edge in [0, 1, 6, 8, 9]:
		kit_shop_band(0.45, width - 0.45, _g + 0.6, _g + 3.9, 3.45, FENIKS_GLASS.darkened(0.22))


## Use shallow oriented boxes on the solid side of each wall, clear of both open courts.
func _wola_office_wall_collision(a: Vector2, b: Vector2, out: Vector2) -> void:
	var inset := (b - a).normalized() * 0.045
	var depth := out * 0.24
	var ring := PackedVector2Array([a + inset, b - inset, b - inset - depth, a + inset - depth])
	var foot := minf(_collide_foot(a), _collide_foot(b))
	_collide_span(ring, foot, foot + 7.0)


# --- Prosta Office Center (docs/landmarks/specs/prosta_office.md) -----------------------------

const PROSTA_OFFICE_ORIGIN := Vector2(-2540.4, 388.2)
const PROSTA_OFFICE_AXIS := Vector2(0.9463, -0.3233)
const PROSTA_OFFICE_WALL := Color("#bbc5c7")
const PROSTA_OFFICE_STONE := Color("#cec8b9")
const PROSTA_OFFICE_FRAME := Color("#374955")
const PROSTA_OFFICE_GLASS := Color("#7fa4b1")
const PROSTA_OFFICE_ROOF := Color("#c6c9c8")
const PROSTA_OFFICE_DECK := Color("#adb4b6")
const PROSTA_OFFICE_TERRACE := Color("#bcb7ac")
const PROSTA_OFFICE_PLINTH := 9.8
const PROSTA_OFFICE_STEP := 24.0
const PROSTA_OFFICE_EAVE := 38.7
const PROSTA_OFFICE_WINGS := [
	Rect2(0.4, 24.55, 23.75, 5.60),
	Rect2(30.4, 24.55, 21.25, 5.00),
	Rect2(57.9, 24.55, 23.10, 5.65),
]
const PROSTA_OFFICE_BASE := [
	[0.4, 0.1], [33.65, 0.1], [33.65, 1.8], [48.1, 1.8], [48.1, 0.1],
	[89.75, 0.1], [90.6, 30.2], [51.65, 30.2], [51.65, 28.2], [30.4, 28.2], [24.15, 28.2],
	[24.15, 30.15], [0.4, 30.15],
]
const PROSTA_OFFICE_SLAB := [
	[0.4, 0.1], [24.15, 0.1], [24.15, 0.55], [30.4, 0.55], [30.4, 0.1],
	[51.65, 0.1], [51.65, 0.55], [57.9, 0.55], [57.9, 0.1], [81.0, 0.1],
	[81.0, 24.55], [0.4, 24.55],
]
const PROSTA_OFFICE_NORTH_MODULES := [20, 17, 18]
const PROSTA_OFFICE_SOUTH_MODULES := [12, 11, 12]
const PROSTA_OFFICE_PIER_RHYTHM := [3, -0.75, 3]


func _build_prosta_office(site: Dictionary) -> void:
	kit_front(PROSTA_OFFICE_ORIGIN, PROSTA_OFFICE_ORIGIN + PROSTA_OFFICE_AXIS)
	var pavement := _w(40.8, 0.1)
	_g = map.terrain_height(pavement.x, pavement.y)
	_mode = M_STONE
	var foot := _ground_under(site["zone"][0]) - 0.5
	var base := _lpoly(PROSTA_OFFICE_BASE)
	_prosta_office_shell(base, foot)
	_prosta_office_roof()
	_prosta_office_elevations(_lpoly(PROSTA_OFFICE_SLAB))
	_prosta_office_ground(base)
	for i in base.size():
		var a := base[i]
		var b := base[(i + 1) % base.size()]
		_wola_office_wall_collision(a, b, _out(base, a, b))


## Cap the exposed steps and leave the roof clear where a higher volume takes over.
func _prosta_office_shell(base: PackedVector2Array, foot: float) -> void:
	var plinth := _g + PROSTA_OFFICE_PLINTH
	var step := _g + PROSTA_OFFICE_STEP
	_prism(base, foot, plinth, PROSTA_OFFICE_STONE, Color.TRANSPARENT)
	_prism(_lpoly(PROSTA_OFFICE_SLAB), plinth, _g + PROSTA_OFFICE_EAVE,
			PROSTA_OFFICE_WALL, PROSTA_OFFICE_ROOF)
	for wing: Rect2 in PROSTA_OFFICE_WINGS:
		var ring := _lrect(wing)
		for edge in [1, 2, 3]:
			var a := ring[edge]
			var b := ring[(edge + 1) % ring.size()]
			_wall(a, b, plinth, step, _out(ring, a, b), PROSTA_OFFICE_STONE)
		_cap(ring, step, PROSTA_OFFICE_TERRACE)
		_parapet(_lrect(wing.grow(-0.23)), step, 0.37, PROSTA_OFFICE_WALL)
	_cap(_urect(24.15, 30.4, 24.55, 28.2), plinth, PROSTA_OFFICE_TERRACE)
	_cap(_urect(51.65, 57.9, 24.55, 30.2), plinth, PROSTA_OFFICE_TERRACE)
	_cap(_lpoly([[81, 0.1], [89.75, 0.1], [90.6, 30.2], [81, 30.2]]),
			plinth, PROSTA_OFFICE_ROOF)
	_cap(_urect(24.15, 30.4, 0.1, 0.55), plinth, PROSTA_OFFICE_WALL)
	_cap(_urect(51.65, 57.9, 0.1, 0.55), plinth, PROSTA_OFFICE_WALL)
	# Two overhangs above the set-back entrance glass.
	for recess: Rect2 in [Rect2(33.65, 0.1, 14.45, 1.7), Rect2(30.4, 28.2, 21.25, 1.35)]:
		var ring := _lrect(recess)
		_quad(Vector3(ring[0].x, plinth, ring[0].y), Vector3(ring[1].x, plinth, ring[1].y),
				Vector3(ring[2].x, plinth, ring[2].y), Vector3(ring[3].x, plinth, ring[3].y),
				Vector3.DOWN, PROSTA_OFFICE_WALL)


## Separate the light sheet-metal edge from the two equipment decks and the atrium roof.
func _prosta_office_roof() -> void:
	var eave := _g + PROSTA_OFFICE_EAVE
	for span: Vector2 in [Vector2(-0.27, 24.6), Vector2(27.5, 53.2), Vector2(56.3, 81.65)]:
		for side: Vector2 in [Vector2(-0.68, 3.55), Vector2(21.4, 25.25)]:
			_prism(_urect(span.x, span.y, side.x, side.y), eave - 0.23, eave + 0.66,
					PROSTA_OFFICE_WALL, PROSTA_OFFICE_ROOF)
	for end: Vector2 in [Vector2(-0.27, 4.0), Vector2(77.4, 81.65)]:
		for side: Vector2 in [Vector2(3.66, 9.4), Vector2(15.6, 21.29)]:
			_prism(_urect(end.x, end.y, side.x, side.y), eave - 0.23, eave + 0.61,
					PROSTA_OFFICE_WALL, PROSTA_OFFICE_ROOF)
	var west_deck := _lpoly([[10.8, 4.3], [37.0, 4.3], [37.0, 20.5], [10.8, 20.5],
			[8.9, 18.1], [8.9, 6.8]])
	var east_deck := _lpoly([[44.3, 4.3], [70.4, 4.3], [72.3, 6.8], [72.3, 18.1],
			[70.4, 20.5], [44.3, 20.5]])
	var deck := eave + 1.0
	for ring: PackedVector2Array in [west_deck, east_deck]:
		_prism(ring, eave, deck, PROSTA_OFFICE_WALL, PROSTA_OFFICE_DECK)
	_prosta_office_skylight(eave)
	for u: float in [7.2, 74.0]:
		_kbox(u - 0.65, u + 0.65, 7.7, 17.2, eave, eave + 0.65, PROSTA_OFFICE_WALL)
		for i in 7:
			var v := 8.0 + i * 1.32
			var y := eave + 0.685
			_quad(_prosta_office_vertex(u - 0.42, v, y), _prosta_office_vertex(u + 0.42, v, y),
					_prosta_office_vertex(u + 0.42, v + 0.81, y), _prosta_office_vertex(u - 0.42, v + 0.81, y),
					Vector3.UP, PROSTA_OFFICE_DECK.darkened(0.25))
	for unit: Vector4 in [
		Vector4(15, 12.5, 1.4, 0.65), Vector4(22, 12, 2.6, 1.05),
		Vector4(24.1, 14.2, 1.8, 1.2), Vector4(31, 9, 1.2, 0.8), Vector4(49, 16.5, 1.3, 0.7),
		Vector4(54, 11.3, 1.8, 1.1), Vector4(56, 9, 1.9, 1.25), Vector4(58.3, 12.4, 2.0, 1.3),
		Vector4(59.5, 15.6, 1.6, 0.8), Vector4(65, 16, 1.1, 0.7),
	]:
		_lbox(unit.x, unit.y, unit.z * 0.5, unit.z * 0.39, deck, deck + unit.w,
				PROSTA_OFFICE_WALL.darkened(0.17), M_STONE, PROSTA_OFFICE_ROOF)


## Barrel glazing across the central gap between the plant decks.
func _prosta_office_skylight(eave: float) -> void:
	var ends := Vector2(36.95, 44.35)
	var last_v := 5.9
	var last_y := eave + 0.18
	for i in range(1, 7):
		var t := float(i) / 6.0
		var v := lerpf(5.9, 19.8, t)
		var y := eave + 0.18 + sin(t * PI) * 2.34
		var a := _prosta_office_vertex(ends.x, last_v, last_y)
		var b := _prosta_office_vertex(ends.y, last_v, last_y)
		var c := _prosta_office_vertex(ends.y, v, y)
		var d := _prosta_office_vertex(ends.x, v, y)
		var normal := (d - a).cross(b - a).normalized()
		_quad(a, b, c, d, normal, Color("#a0b6c4").darkened(0.12 if i % 2 == 0 else 0.0))
		for p: Vector2 in [Vector2(ends.x, -1.0), Vector2(ends.y, 1.0)]:
			var end_normal := Vector3(_a.x * p.y, 0.0, _a.y * p.y)
			_quad(_prosta_office_vertex(p.x, last_v, eave), _prosta_office_vertex(p.x, v, eave),
					_prosta_office_vertex(p.x, v, y), _prosta_office_vertex(p.x, last_v, last_y),
					end_normal, Color("#82959e"))
		last_v = v
		last_y = y


func _prosta_office_vertex(u: float, v: float, y: float) -> Vector3:
	var p := _w(u, v)
	return Vector3(p.x, y, p.y)


## Wrap the high slab with office bands and darker glazing in the vertical joints.
func _prosta_office_elevations(slab: PackedVector2Array) -> void:
	kit_use(Use.OFFICE)
	var step := 3.46
	for side in 2:
		if side == 1:
			kit_front(slab[11], slab[10])
		for i in 3:
			var u0 := 0.0
			var u1 := 0.0
			var modules: int = PROSTA_OFFICE_NORTH_MODULES[i]
			var first_row := 0
			if side == 0:
				u1 = kit_front(slab[i * 4 + 1], slab[i * 4])
			else:
				u0 = PROSTA_OFFICE_SLAB[i * 4][0] - PROSTA_OFFICE_SLAB[0][0]
				u1 = PROSTA_OFFICE_SLAB[i * 4 + 1][0] - PROSTA_OFFICE_SLAB[0][0]
				modules = PROSTA_OFFICE_SOUTH_MODULES[i]
				first_row = 4
			for row in range(first_row, 8):
				kit_ribbon(u0 + 0.24, u1 - 0.24, _g + 10.02 + row * step, 2.72,
						(u1 - u0 - 0.48) / modules, PROSTA_OFFICE_FRAME, PROSTA_OFFICE_GLASS)
		for i in 2:
			var start := 0.0
			var end := 0.0
			if side == 0:
				end = kit_front(slab[i * 4 + 3], slab[i * 4 + 2])
			else:
				start = PROSTA_OFFICE_SLAB[i * 4 + 1][0] - PROSTA_OFFICE_SLAB[0][0]
				end = PROSTA_OFFICE_SLAB[i * 4 + 4][0] - PROSTA_OFFICE_SLAB[0][0]
			var bottom := 10.02 if side == 0 else 24.12
			kit_curtain(start + 0.28, end - 0.28, _g + bottom, _g + 37.75, end - start, step,
					PROSTA_OFFICE_GLASS.darkened(0.1), PROSTA_OFFICE_FRAME, PROSTA_OFFICE_WALL)

	var width := kit_front(slab[0], slab[11])
	for section: Vector2 in [Vector2(0.25, 9.25), Vector2(width - 9.25, width - 0.25)]:
		kit_curtain(section.x, section.y, _g + 10.02, _g + 37.7, 1.82, step,
				PROSTA_OFFICE_GLASS, PROSTA_OFFICE_WALL, PROSTA_OFFICE_FRAME)
	kit_curtain(9.52, width - 9.52, _g + 10.02, _g + 38.2, 2.8, step,
			PROSTA_OFFICE_GLASS, PROSTA_OFFICE_FRAME, PROSTA_OFFICE_WALL)
	# The neighbouring tenements screen the lower east curtain wall.
	width = kit_front(slab[10], slab[9])
	_kquad(0.28, width - 0.28, _g + 10.02, _g + 23.83, 0.03, PROSTA_OFFICE_GLASS, M_GLASS)
	kit_curtain(0.28, width - 0.28, _g + 23.86, _g + 37.7, 4.8, step,
			PROSTA_OFFICE_GLASS, PROSTA_OFFICE_WALL, PROSTA_OFFICE_FRAME)

	kit_front(PROSTA_OFFICE_ORIGIN, PROSTA_OFFICE_ORIGIN + PROSTA_OFFICE_AXIS)
	var fronts: Array[PackedVector2Array] = []
	for wing: Rect2 in PROSTA_OFFICE_WINGS:
		fronts.append(_lrect(wing))
	for ring in fronts:
		width = kit_front(ring[3], ring[2])
		for u in kit_rhythm(0.5, width - 0.5, [1, 1, 1, 1, 1]):
			var half := (width - 1.0) * 0.086
			kit_curtain(u - half, u + half, _g + 10.3, _g + 23.0, half, 4.23,
					PROSTA_OFFICE_GLASS, PROSTA_OFFICE_FRAME, PROSTA_OFFICE_WALL)
		for edge in [1, 3]:
			var a := ring[edge]
			var b := ring[(edge + 1) % ring.size()]
			width = kit_front_out(a, b, _out(ring, a, b))
			kit_curtain(0.19, width - 0.19, _g + 10.1, _g + 23.3, width, 4.4,
					PROSTA_OFFICE_GLASS.darkened(0.12), PROSTA_OFFICE_FRAME, PROSTA_OFFICE_WALL)


## Stone piers frame the Prosta lobby and glazed tall bays at pavement level.
func _prosta_office_ground(base: PackedVector2Array) -> void:
	kit_use(Use.LOBBY)
	var north_glass := PROSTA_OFFICE_GLASS.darkened(0.08)
	for edge in [0, 4]:
		var width := kit_front(base[edge + 1], base[edge])
		var start := 8.95 if edge == 4 else 0.55
		var run := width - 0.5
		var bays := kit_rhythm(start, run, PROSTA_OFFICE_PIER_RHYTHM)
		for u in bays:
			var half := (run - start) * 1.5 / 6.75 - 0.17
			kit_ribbon(u - half, u + half, _g + 4.35, 4.77, 1.18,
					PROSTA_OFFICE_STONE.lightened(0.09), north_glass)
			kit_ribbon(u - half, u + half, _g + 0.22, 3.4, 2.85, PROSTA_OFFICE_FRAME, north_glass)
		if edge == 4:
			kit_ribbon(0.38, start - 0.45, _g + 0.28, 8.84, 2.25, PROSTA_OFFICE_FRAME, north_glass)
	var lobby := kit_front(base[3], base[2])
	_prosta_office_lobby(lobby, 6.85, 3.35)

	for edge in [6, 8, 11]:
		var width := kit_front(base[(edge + 1) % base.size()], base[edge])
		if edge == 8:
			_prosta_office_lobby(width, 5.7, 2.25)
			continue
		kit_ribbon(0.32, width - 0.32, _g + 0.26, 8.85, 2.6, PROSTA_OFFICE_FRAME, PROSTA_OFFICE_GLASS)
		kit_face(0.065)
		kit_shade(0.36, width - 0.36, _g + 4.45, 0.28, PROSTA_OFFICE_WALL)
	var east := kit_front(base[6], base[5])
	kit_ribbon(0.38, east - 0.38, _g + 0.32, 8.81, 4.35, PROSTA_OFFICE_FRAME, PROSTA_OFFICE_GLASS)
	var west := kit_front(base[0], base[-1])
	for wing: Vector2 in [Vector2(0.38, 9.22), Vector2(15.63, west - 0.38)]:
		kit_ribbon(wing.x, wing.y, _g + 4.1, 5.06, 1.88, PROSTA_OFFICE_WALL, PROSTA_OFFICE_GLASS)
		kit_ribbon(wing.x, wing.y, _g + 0.27, 3.47, 3.12, PROSTA_OFFICE_FRAME, PROSTA_OFFICE_GLASS)
	kit_shopfront(12.35, _g + 0.25, _g + 3.25, 2.6, PROSTA_OFFICE_FRAME,
			PROSTA_OFFICE_GLASS, PROSTA_OFFICE_WALL)
	kit_ribbon(9.66, 15.28, _g + 4.13, 5.08, 2.8, PROSTA_OFFICE_FRAME, PROSTA_OFFICE_GLASS)


## Separate the lobby glass from the canopy's shade, and hold the slab on plain piers.
func _prosta_office_lobby(width: float, canopy_y: float, canopy_depth: float) -> void:
	var mid := width * 0.5
	var half := minf(4.1, width * 0.4)
	for bay: Vector2 in [Vector2(0.36, mid - 2.45), Vector2(mid + 2.45, width - 0.36)]:
		kit_curtain(bay.x, bay.y, _g + 0.22, _g + canopy_y - 0.57, 3.1, 3.0,
				PROSTA_OFFICE_GLASS, PROSTA_OFFICE_FRAME, PROSTA_OFFICE_WALL)
	kit_ribbon(0.36, width - 0.36, _g + canopy_y + 0.24, 9.28 - canopy_y - 0.24, 2.3,
			PROSTA_OFFICE_FRAME, PROSTA_OFFICE_GLASS)
	kit_shopfront(mid, _g + 0.18, _g + 3.65, 2.1, PROSTA_OFFICE_FRAME,
			PROSTA_OFFICE_GLASS, PROSTA_OFFICE_WALL)
	_kquad(mid - 1.05, mid + 1.05, _g + 0.27, _g + 3.18, 0.085, PROSTA_OFFICE_GLASS, M_PAVILION)
	kit_canopy(mid, _g + canopy_y, half, canopy_depth, PROSTA_OFFICE_WALL, PROSTA_OFFICE_STONE)
	for u: float in [mid - half + 0.3, mid + half - 0.3]:
		var pier := _circle(_w(u, canopy_depth - 0.42), 0.23, 6)
		_prism(pier, _g - 0.32, _g + canopy_y, PROSTA_OFFICE_WALL, Color.TRANSPARENT)


# --- Atrium 2 (docs/landmarks/specs/atrium2.md) -------------------------------------------------

const ATRIUM2_WALL := Color("#e4e7e7")
const ATRIUM2_ROOF := Color("#b3b1a9")
const ATRIUM2_SCREEN := Color("#a6afb7")
const ATRIUM2_FRAME := Color("#343e49")
const ATRIUM2_GLASS := Color("#414a52")
const ATRIUM2_BASE := 5.5
const ATRIUM2_EAVE := 52.0
const ATRIUM2_TOP := 56.5


func _build_atrium2(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	var origin := Vector2(-1927.4, 17.8)
	kit_front(origin, origin + Vector2(0.966, -0.259))
	var shaft := _lpoly([[0, 0], [55.7, 0.1], [57.5, 30.4], [2.0, 34.1]])
	var lobby := _inset_ring(shaft, 1.25)
	_g = _ground_under(outline)
	_mode = M_STONE
	_prism(shaft, _g + ATRIUM2_BASE, _g + ATRIUM2_EAVE, ATRIUM2_WALL, ATRIUM2_ROOF)
	_prism(lobby, _g - 0.55, _g + ATRIUM2_BASE, ATRIUM2_FRAME, Color.TRANSPARENT)
	_soffit(shaft, _g + ATRIUM2_BASE, ATRIUM2_FRAME)
	_atrium2_roof(_inset_ring(shaft, 2.0))
	_atrium2_elevations(shaft)
	_atrium2_lobby(shaft, lobby)
	_collide_span(shaft, _g + ATRIUM2_BASE, _g + ATRIUM2_EAVE)


## Put the plant behind a silver louvre screen with the concrete roof visible from above.
func _atrium2_roof(screen: PackedVector2Array) -> void:
	var roof := _g + ATRIUM2_EAVE
	for plant: Vector4 in [Vector4(15, 25, 8.0, 2.2), Vector4(34, 25, 7, 2.25),
			Vector4(20, 11, 3.1, 4.7), Vector4(28, 13, 3.5, 4.0), Vector4(41, 12, 5.3, 3.3),
			Vector4(9, 13, 2.5, 2.1), Vector4(48, 17, 2.2, 3.5)]:
		_lbox(plant.x, plant.y, plant.z, plant.w, roof, roof + 2.1, ATRIUM2_SCREEN.darkened(0.18),
				M_STONE, ATRIUM2_SCREEN)
	for u: float in [9, 12, 15, 18, 31, 34, 37, 40]:
		_lbox(u, 25, 0.75, 1.1, roof + 2.1, roof + 2.55, ATRIUM2_FRAME, M_STONE, ATRIUM2_SCREEN)
	var inner := _inset_ring(screen, 0.32)
	var top := _g + ATRIUM2_TOP
	_parapet(screen, roof, ATRIUM2_TOP - ATRIUM2_EAVE, ATRIUM2_SCREEN)
	for edge in screen.size():
		var next := (edge + 1) % screen.size()
		var out := _out(screen, screen[edge], screen[next])
		_wall(inner[edge], inner[next], roof, top, -out, ATRIUM2_SCREEN.darkened(0.16))
		var width := kit_front_out(screen[edge], screen[next], out)
		kit_lesenes(0.18, width - 0.18, roof + 0.1, top - 0.08,
				roundi(width / 1.17), ATRIUM2_SCREEN.lightened(0.16), 0.12)
	_strip(inner, screen, top, ATRIUM2_ROOF)
	for edge in [0, 2]:
		var a := screen[edge].lerp(inner[edge], 0.52)
		var b := screen[edge + 1].lerp(inner[edge + 1], 0.52)
		kit_front(a, b)
		_lbox(1.0, 0.0, 0.22, 0.15, top, top + 0.32, ATRIUM2_FRAME, M_LAMP + 0.75)


## Keep the grid on the long elevations and three much wider passages on each short end.
func _atrium2_elevations(shaft: PackedVector2Array) -> void:
	for edge in shaft.size():
		var a := shaft[edge]
		var b := shaft[(edge + 1) % shaft.size()]
		var width := kit_front_out(a, b, _out(shaft, a, b))
		kit_night("office_rows", ATRIUM2_EAVE)
		for floor_index in 13:
			var y := _g + ATRIUM2_BASE + 0.54 + floor_index * 3.5
			if edge in [0, 2]:
				var stack := width * 0.18
				var at_start := edge == 2
				var start := stack + 0.06 if at_start else 0.45
				var end := width - 0.45 if at_start else width - stack - 0.06
				kit_ribbon(start, end, y + 0.3, 2.4, (end - start) / 27.0, ATRIUM2_WALL, ATRIUM2_GLASS)
				var u0 := 0.45 if at_start else width - stack + 0.24
				var u1 := stack - 0.24 if at_start else width - 0.45
				kit_panes(kit_rhythm(u0, u1, [1, 1]), [y], (u1 - u0) * 0.48, 2.88,
						ATRIUM2_GLASS.darkened(0.23), 0.055)
			else:
				var bays := kit_rhythm(0.2, width - 0.2, [-1.8, 1, -0.65, 1, -0.65, 1, -1.8])
				var half := width * 0.058
				if floor_index < 3:
					kit_casements(bays, [y], 2.74, half, ATRIUM2_FRAME, ATRIUM2_GLASS.darkened(0.29),
							Bars.MULLION, false)
				else:
					kit_panes(bays, [y], half * 2.0, 2.74, ATRIUM2_GLASS.darkened(0.34), 0.055)
				for u in bays:
					_kquad(u - half, u + half, y - 0.13, y + 0.50, 0.15, ATRIUM2_SCREEN)
		if edge in [0, 2]:
			# the white piers between the window strips, what makes the block read white from above
			var from := width * 0.18 if edge == 2 else 0.45
			var to := width - 0.45 if edge == 2 else width * 0.82
			_face += 0.09  # clear of the ribbons' panes and shade lines
			kit_lesenes(from, to, _g + ATRIUM2_BASE + 0.3, _g + ATRIUM2_EAVE - 0.4, 27, ATRIUM2_WALL, 0.45)
			_face -= 0.09
		if edge in [1, 3]:
			for start: float in [width * 0.055, width * 0.825]:
				kit_lesenes(start, start + width * 0.12, _g + ATRIUM2_BASE + 0.1, _g + ATRIUM2_EAVE - 0.5,
						2, ATRIUM2_WALL.darkened(0.11), 0.08)
		kit_shade(0.13, width - 0.13, _g + ATRIUM2_EAVE - 0.06, 0.22, ATRIUM2_WALL)


## Glaze the set-back walls and leave clear space between the columns along the overhang.
func _atrium2_lobby(shaft: PackedVector2Array, lobby: PackedVector2Array) -> void:
	for edge in lobby.size():
		var a := lobby[edge]
		var b := lobby[(edge + 1) % lobby.size()]
		var out := _out(lobby, a, b)
		var width := kit_front_out(a, b, out)
		kit_night("office_rows", ATRIUM2_BASE)
		var bays := kit_rhythm(0.5, width - 0.5, [1, 1, 1.25, 1, 1] if edge in [0, 2] else [1, 1, 1])
		kit_face(0.052)
		kit_shop_band(0.35, width - 0.35, _g + 0.22, _g + 4.88, 3.65, ATRIUM2_GLASS.darkened(0.27))
		kit_face(0.0)
		if edge in [0, 2]:
			var door := bays[2]
			_kquad(door - 2.05, door + 2.05, _g + 0.32, _g + 3.82, 0.115, ATRIUM2_GLASS, M_PAVILION)
			kit_canopy(door, _g + 4.14, 2.7, 1.65, ATRIUM2_FRAME, ATRIUM2_FRAME)
		_wola_office_wall_collision(a, b, out)
		width = kit_front_out(shaft[edge], shaft[(edge + 1) % shaft.size()], out)
		for u in kit_rhythm(1.4, width - 1.4, [1, 1, 1, 1, 1] if edge in [0, 2] else [1, 1, 1]):
			var pier := _rect(u, -0.50, 0.23, 0.23)
			_prism(pier, _g - 0.55, _g + ATRIUM2_BASE, ATRIUM2_FRAME, Color.TRANSPARENT)
			_collide_span(pier, _g - 0.55, _g + ATRIUM2_BASE)


# --- Mennica Legacy Tower Budynek Zachodni (docs/landmarks/specs/mlt_west.md) -------------------

const MLT_WEST_WALL := Color("#344d53")
const MLT_WEST_GLASS := Color("#547582")
const MLT_WEST_FIN := Color("#a8b5b9")
const MLT_WEST_ROOF := Color("#b4bec0")
const MLT_WEST_GARDEN := Color("#7e845d")
const MLT_WEST_COPPER := Color("#845e4b")
const MLT_WEST_BASE := 8.0
const MLT_WEST_STEP := 28.0
const MLT_WEST_TOP := 36.0
const MLT_WEST_PLAN := [[0, 0], [21.8, 0], [18.4, 10.8], [15.6, 25.5], [15.0, 33.8],
		[14.8, 74.6], [13.9, 79.1], [10.5, 85.3], [6, 88.6], [0.6, 91.4],
		[-6.0, 94.1], [-8.3, 86.3], [-13.3, 23.7], [0.2, 23.7]]
const MLT_WEST_HIGH_PLAN := [[-13.3, 23.7], [0.2, 23.7], [6.9, 24.7], [12.8, 29.7],
		[15.0, 33.8], [14.8, 74.6], [13.9, 79.1], [10.5, 85.3], [6, 88.6],
		[0.6, 91.4], [-6.0, 94.1], [-8.3, 86.3]]


func _build_mlt_west(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	var origin := Vector2(-2172.1, 81.1)
	kit_front(origin, origin + Vector2(0.9627, -0.2706))
	var slab := _lpoly(MLT_WEST_PLAN)
	var upper := _lpoly(MLT_WEST_HIGH_PLAN)
	var lobby := _inset_ring(slab, 3.1)
	_g = _ground_under(outline)
	_mode = M_STONE
	_prism(lobby, _g - 0.55, _g + MLT_WEST_BASE, MLT_WEST_GLASS, Color.TRANSPARENT)
	_prism(slab, _g + MLT_WEST_BASE, _g + MLT_WEST_STEP, MLT_WEST_WALL, Color.TRANSPARENT)
	_soffit(slab, _g + MLT_WEST_BASE, MLT_WEST_WALL)
	_cap(_lpoly([[0, 0], [21.8, 0], [18.4, 10.8], [15.6, 25.5], [15, 33.8],
			[12.8, 29.7], [6.9, 24.7], [0.2, 23.7]]), _g + MLT_WEST_STEP, MLT_WEST_ROOF)
	_prism(upper, _g + MLT_WEST_STEP, _g + MLT_WEST_TOP, MLT_WEST_WALL, Color.TRANSPARENT)
	_mlt_west_roof(upper)
	_mlt_west_curtain(slab, MLT_WEST_BASE, MLT_WEST_STEP, [7, 3, 5, 3, 17, 2, 3, 2, 2, 3, 3, 24, 5, 8])
	_mlt_west_curtain(upper, MLT_WEST_STEP, MLT_WEST_TOP, [5, 3, 2, 2, 17, 2, 3, 2, 2, 3, 3, 24])
	_mlt_west_lobby(slab, lobby)
	_collide_span(slab, _g + MLT_WEST_BASE, _g + MLT_WEST_STEP)
	_collide_span(upper, _g + MLT_WEST_STEP, _g + MLT_WEST_TOP)


## Two equipment lines sit in the green roof, between the grey rim and the straight plant path.
func _mlt_west_roof(upper: PackedVector2Array) -> void:
	var roof := _g + MLT_WEST_TOP
	var garden := _inset_ring(upper, 0.92)
	_cap(garden, roof, MLT_WEST_GARDEN)
	_strip(garden, upper, roof, MLT_WEST_ROOF)
	_parapet(_inset_ring(upper, 0.19), roof, 0.63, MLT_WEST_FIN)
	_lbox(8.5, 54.7, 2.45, 18.6, roof, roof + 0.27, MLT_WEST_ROOF, M_STONE, MLT_WEST_ROOF)
	_lbox(7.9, 55.3, 1.75, 16.9, roof + 0.27, roof + 1.38, MLT_WEST_FIN, M_STONE, MLT_WEST_ROOF)
	for v: float in [40.3, 45.8, 51.3, 56.8, 62.3, 67.8]:
		_lbox(2.8, v, 1.32, 2.42, roof, roof + 1.10, MLT_WEST_WALL, M_STONE, MLT_WEST_ROOF)


## Break the reflective wall at each change of tangent and let the silver fins catch the light.
func _mlt_west_curtain(ring: PackedVector2Array, base: float, top: float, bays: Array) -> void:
	for edge in ring.size():
		var a := ring[edge]
		var b := ring[(edge + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("office_rows", top)
		var glass := MLT_WEST_GLASS.lerp(Color("#73908e"), 0.24 if edge % 2 == 0 else 0.06)
		var columns: int = bays[edge]
		var bay := (width - 0.24) / float(columns)
		var sill := _g + base + 0.03
		var head := _g + top - 0.23
		kit_curtain(0.12, width - 0.12, sill, head, bay, 4.0, glass,
				MLT_WEST_GLASS.darkened(0.14), MLT_WEST_FIN)
		if columns >= 16:
			var fins := (columns - 1) / 3
			kit_face(0.08)
			kit_lesenes(0.04 + 3.0 * bay, 0.20 + fins * 3.0 * bay, sill, head, fins,
					MLT_WEST_FIN, 0.16)


## Use the stone and glass core for collision and leave pedestrian space within the arcade.
func _mlt_west_lobby(slab: PackedVector2Array, lobby: PackedVector2Array) -> void:
	for edge in lobby.size():
		var a := lobby[edge]
		var b := lobby[(edge + 1) % lobby.size()]
		var out := _out(lobby, a, b)
		var width := kit_front_out(a, b, out)
		kit_night("office_rows", MLT_WEST_BASE)
		if width > 1.3:
			kit_shop_band(0.23, width - 0.23, _g + 4.56, _g + 7.27, 2.75, MLT_WEST_GLASS)
			if edge in [4, 11]:
				var rhythm := [1, 1, 1, -0.45, 1.3, 1.3, 1] if edge == 4 else [1, 1, 1, 1, -0.55, 1, 1, 1]
				var bays := kit_rhythm(0.30, width - 0.30, rhythm)
				var door := bays[bays.size() / 2]
				kit_shop_band(0.23, door - 2.10, _g + 0.22, _g + 3.55, 3.25, MLT_WEST_GLASS)
				kit_shop_band(door + 2.10, width - 0.23, _g + 0.22, _g + 3.55, 3.25, MLT_WEST_GLASS)
				kit_shopfront(door, _g + 0.22, _g + 3.23, 1.69, MLT_WEST_WALL, MLT_WEST_GLASS, MLT_WEST_COPPER)
				_kquad(door - 1.58, door + 1.58, _g + 0.45, _g + 3.07, 0.09, MLT_WEST_GLASS, M_PAVILION)
				kit_canopy(door, _g + 4.46, 1.91, 1.45, MLT_WEST_FIN, MLT_WEST_WALL)
				if edge == 4:
					_kquad(door - 5.2, door + 5.2, _g + 6.85, _g + 6.99,
							0.08, Color("#ffe2b3"), M_LAMP)
			else:
				kit_shop_band(0.23, width - 0.23, _g + 0.22, _g + 3.55, 2.85, MLT_WEST_GLASS)
				if edge in [7, 8, 9]:
					_kquad(width * 0.27, width * 0.73, _g + 0.50, _g + 3.33,
							0.08, MLT_WEST_GLASS, M_PAVILION)
		_wola_office_wall_collision(a, b, out)
		width = kit_front_out(slab[edge], slab[(edge + 1) % slab.size()], out)
		var posts := [1, 1, 1, 1, 1] if width > 25.0 else ([1] if width > 6.5 else [])
		for u in kit_rhythm(0.5, width - 0.5, posts):
			var pier := _rect(u, -1.0, 0.24, 0.24)
			_prism(pier, _g - 0.5, _g + MLT_WEST_BASE, MLT_WEST_FIN, Color.TRANSPARENT)
			_collide_span(pier, _g - 0.5, _g + MLT_WEST_BASE)


# --- Apartamenty Pereca (docs/landmarks/specs/pereca.md) ---------------------------------------

const PERECA_WALL := Color("#e6e4df")
const PERECA_RUST := Color("#ab6545")
const PERECA_FRAME := Color("#343941")
const PERECA_GLASS := Color("#627584")
const PERECA_ROOF := Color("#8a7659")
const PERECA_STONE := Color("#c2c0b5")
const PERECA_BASE := 4.8
const PERECA_STEP := 37.1
const PERECA_TOP := 46.6
const PERECA_PLAN := [[0, 0], [45.3, 0], [45.4, 22.7], [15.4, 22.7], [15.4, 29], [0, 29]]


func _build_pereca(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	var origin := Vector2(-2026.7, 44.7)
	kit_front(origin, origin + Vector2(0.966, -0.259))
	var shaft := _lpoly(PERECA_PLAN)
	var crown := _inset_ring(shaft, 1.05)
	var terrace := _lpoly([[15.4, 22.7], [41.4, 22.7], [41.4, 32.8], [15.4, 32.8], [15.4, 29]])
	_g = _ground_under(outline)
	_mode = M_STONE
	_prism(shaft, _g - 0.55, _g + PERECA_BASE, PERECA_FRAME, Color.TRANSPARENT)
	_prism(shaft, _g + PERECA_BASE, _g + PERECA_STEP, PERECA_WALL, PERECA_STONE)
	_prism(crown, _g + PERECA_STEP, _g + PERECA_TOP, PERECA_WALL, PERECA_ROOF)
	for edge in [1, 2, 3]:
		_wall(terrace[edge], terrace[edge + 1], _g - 0.55, _g + 4.25,
				_out(terrace, terrace[edge], terrace[edge + 1]), PERECA_FRAME)
	_cap(terrace, _g + 4.25, Color("#64676a"))
	_lbox(30.65, 31.3, 4.75, 0.57, _g + 4.25, _g + 4.85, PERECA_STONE)
	_pereca_roof(crown)
	_pereca_floors(shaft, PERECA_BASE, PERECA_STEP, 10, false)
	_pereca_floors(crown, PERECA_STEP, PERECA_TOP, 3, true)
	_pereca_ground(shaft)
	_collide_span(shaft, _g + PERECA_BASE, _g + PERECA_STEP)
	_collide_span(crown, _g + PERECA_STEP, _g + PERECA_TOP)
	for edge in [1, 2, 3]:
		var a := terrace[edge]
		var b := terrace[edge + 1]
		_wola_office_wall_collision(a, b, _out(terrace, a, b))


## Keep the green roof open with a low pale parapet and two loose groups of vents.
func _pereca_roof(crown: PackedVector2Array) -> void:
	var y := _g + PERECA_TOP
	var parapet := _inset_ring(crown, 0.18)
	_parapet(parapet, y, 0.54, PERECA_WALL)
	_lbox(42.5, 11.3, 1.35, 9.5, y, y + 0.20, PERECA_STONE, M_STONE, PERECA_STONE)
	for plant: Vector4 in [Vector4(9, 9, 2.3, 2.1), Vector4(13, 16, 2.2, 3.2), Vector4(19, 12, 3.4, 2.0),
			Vector4(23.5, 15, 1.0, 1.65), Vector4(31, 8, 1.4, 1.55), Vector4(35.5, 13, 1.4, 1.9),
			Vector4(7, 23, 1.2, 1.2), Vector4(39, 8, 1.3, 2.1)]:
		_lbox(plant.x, plant.y, plant.z, plant.w, y, y + 1.35, PERECA_STONE, M_STONE, Color("#aeb8bd"))
	for vent: Vector2 in [Vector2(5, 8), Vector2(17, 7.7), Vector2(24.5, 7),
			Vector2(31, 17.7), Vector2(10.4, 25.5)]:
		_lbox(vent.x, vent.y, 0.66, 0.63, y, y + 0.65, PERECA_STONE, M_STONE, Color("#aeb8bd"))
	for edge in [0, 4]:
		kit_front(parapet[edge], parapet[edge + 1])
		_lbox(1.0, 0.04, 0.18, 0.15, y + 0.47, y + 0.80, PERECA_FRAME, M_LAMP + 0.75)


## Preserve distinct Pereca, garden, west and inner-return rhythms through the setback.
func _pereca_floors(ring: PackedVector2Array, base: float, top: float, floors: int, crown: bool) -> void:
	var rhythms := [
		[1, 1, 1.25, 1.3, 1, 1, 1.15, 1.25, 1, 1, 1], [1.0, -2.6, 1.0],
		[1, 1.15, 1, 1.3, 1, 1, 1.15, 1], [1.3, 1.0], [1.2, 1, 1, 1.32], [1.15, 1, 1, 1.15, 1.2, 1],
	]
	var step := (top - base) / floors
	for edge in ring.size():
		var a := ring[edge]
		var b := ring[(edge + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("flats_warm", top)
		kit_flat(6.0)
		if edge == 1 and not crown:
			continue
		var bays := kit_rhythm(0.32, width - 0.32, rhythms[edge])
		var half := minf(1.38, (width - 0.64) / (bays.size() * 3.05))
		for floor_index in floors:
			var y := _g + base + step * floor_index
			var windows := bays.duplicate()
			if edge in [2, 3] and not crown:
				var loggia := bays[1]
				windows.remove_at(1)
				kit_loggia(loggia, y + 0.16, 2.55, half * 1.18, Rail.GLASS, PERECA_GLASS, PERECA_WALL, PERECA_GLASS)
			if edge == 3:
				windows.remove_at(0)
				var stair := bays[0]
				_kquad(stair - 0.4, stair + 0.4, y + 0.7, y + 2.16, 0.08, PERECA_GLASS, M_PAVILION)
			var dressed := not crown and floor_index < 3 and edge in [0, 4, 5]
			if dressed:
				kit_casements(windows, [y + 0.55], 1.94, half, PERECA_FRAME, PERECA_GLASS, Bars.MULLION, false)
			else:
				for u in windows:
					_kquad(u - half, u + half, y + 0.57, y + 2.49, 0.055, PERECA_GLASS, _lit_flat(u, y + 0.57))
					if edge == 0 and not crown:
						_kquad(u - 0.035, u + 0.035, y + 0.57, y + 2.49, 0.082, PERECA_FRAME)
			if not crown:
				_pereca_outdoor_stacks(edge, bays, y, half, floor_index)
			var band := PERECA_RUST if crown and floor_index != 2 and edge in [0, 2, 4] else PERECA_STONE
			_kquad(0.10, width - 0.10, y + step - 0.45, y + step - 0.15, 0.064, band)


## Widen the balcony pairs on the street and keep a staggered return on the garden side.
func _pereca_outdoor_stacks(edge: int, bays: Array[float], y: float, half: float, floor_index: int) -> void:
	var rail := PERECA_RUST if floor_index % 3 != 1 else PERECA_GLASS
	var kind := Rail.SOLID if floor_index % 3 != 1 else Rail.GLASS
	var shade_wall := Color.TRANSPARENT if floor_index == 0 else PERECA_WALL
	match edge:
		0:
			kit_balcony_run(bays[2] - half * 1.1, bays[3] + half * 1.1, y + 0.17,
					kind, rail, PERECA_WALL, 1.12, shade_wall)
			kit_balcony_run(bays[7] - half * 1.25, bays[8] + half, y + 0.17,
					Rail.GLASS, PERECA_GLASS, PERECA_WALL, 1.02, shade_wall)
		2:
			kit_balcony_run(bays[4] - half * 1.05, bays[5] + half * 1.05, y + 0.17,
					kind, rail, PERECA_WALL, 1.05, shade_wall)
		4:
			kit_balcony_run(bays[1] - half, bays[2] + half, y + 0.17,
					kind, rail, PERECA_WALL, 0.95, shade_wall)
		5:
			if floor_index % 2 == 1:
				kit_balcony_run(bays[1] - half, bays[1] + half, y + 0.17,
						kind, rail, PERECA_WALL, 0.95, shade_wall)


## Continue the retail fascia round the corner and keep the low garden entrance behind the terrace.
func _pereca_ground(ring: PackedVector2Array) -> void:
	for edge in ring.size():
		var a := ring[edge]
		var b := ring[(edge + 1) % ring.size()]
		var out := _out(ring, a, b)
		var width := kit_front_out(a, b, out)
		kit_night("flats_warm", PERECA_BASE)
		_wola_office_wall_collision(a, b, out)
		if edge in [0, 5]:
			var rhythm := [1, 1, 1.3, -0.55, 1, 1.15, 1] if edge == 0 else [1, 1, 1]
			var bays := kit_rhythm(1.0, width - 1.0, rhythm)
			for u in bays:
				kit_shopfront(u, _g + 0.24, _g + 3.3, minf(2.55, width / (bays.size() * 2.4)),
						PERECA_FRAME, PERECA_GLASS, PERECA_WALL)
			kit_canopy(width * 0.5, _g + 4.57, width * 0.5 - 0.24, 1.25, PERECA_WALL, PERECA_FRAME)
			kit_shade(0.18, width - 0.18, _g + 4.02, 0.02, PERECA_FRAME)
		elif edge == 4:
			kit_shop_band(0.5, width - 0.5, _g + 0.25, _g + 3.72, 3.65, PERECA_GLASS)


# --- Dom Mody Klif and Klif Tower (docs/landmarks/specs/klif.md) -------------------------------

const KLIF_FASCIA := Color("#e0e4e6")
const KLIF_METAL := Color("#a4acb4")
const KLIF_FRAME := Color("#343d47")
const KLIF_ROOF := Color("#868c95")
const KLIF_DECK := Color("#acb1bb")
const KLIF_GLASS := Color("#8daab7")
const KLIF_ROOF_H := 10.4
const KLIF_DECK_H := 7.6
const KLIF_SHAFT_BASE := 6.2
const KLIF_SHAFT_TOP := 56.1
const KLIF_MALL_AXIS := Vector2(0.906, 0.423)
const KLIF_PLANT := [
	Vector4(-3005, -1477, 8, 2.8), Vector4(-2971, -1447, 12.8, 4.0),
	Vector4(-3028, -1437, 13.2, 4.6), Vector4(-3033, -1432, 13.2, 3.4),
	Vector4(-3001, -1428, 11.7, 4.1), Vector4(-2979, -1408, 11.5, 4.4),
	Vector4(-2981, -1402, 11.5, 3.2), Vector4(-3010, -1377, 5.0, 20.0),
	Vector4(-2997, -1383, 12.9, 3.7), Vector4(-3068, -1388, 12.8, 3.0),
	Vector4(-3065, -1393, 12.8, 3.8), Vector4(-3050, -1358, 13.0, 3.5),
]
const KLIF_HALL := [
	Vector2(-3043, -1399), Vector2(-3037, -1394), Vector2(-3032, -1387),
	Vector2(-3032, -1381), Vector2(-3038, -1376), Vector2(-3046, -1371),
	Vector2(-3054, -1369), Vector2(-3059, -1371), Vector2(-3061, -1376),
	Vector2(-3058, -1382), Vector2(-3052, -1388), Vector2(-3048, -1397),
]


func _build_klif(site: Dictionary) -> void:
	var zones: Array = site["zone"]
	var mall := _klif_ring(zones[0], 0.65)
	var deck := _klif_ring(zones[1], 0.53)
	var tower := _klif_ring(zones[2], 0.55)
	_g = _ground_under(mall)
	_mode = M_STONE
	_klif_mall(mall)
	_klif_roof()
	_klif_mall_fronts(mall)
	_klif_parking(deck)
	_klif_tower(tower)


## Simplify the tiny outline jogs while keeping the long bends and joining edges.
func _klif_ring(raw: PackedVector2Array, tolerance: float) -> PackedVector2Array:
	var closed := PackedVector2Array(raw)
	closed.append(raw[0])
	var ring := _dp(closed, tolerance)
	ring.resize(ring.size() - 1)
	return kit_ccw(ring)


func _klif_mall(ring: PackedVector2Array) -> void:
	var foot := _g - 0.75
	var roof := _g + KLIF_ROOF_H
	_prism(ring, foot, _g + 7.45, KLIF_METAL.darkened(0.16), Color.TRANSPARENT)
	_prism(ring, _g + 7.45, roof, KLIF_FASCIA, KLIF_ROOF)
	_ring_slab(ring, roof - 0.28, roof + 0.19, 0.18, KLIF_FASCIA)
	_collide_span(ring, foot, roof)


func _klif_roof() -> void:
	var roof := _g + KLIF_ROOF_H
	var hall := kit_ccw(PackedVector2Array(KLIF_HALL))
	_prism(hall, roof, roof + 2.25, KLIF_FRAME.lightened(0.17), KLIF_ROOF.lightened(0.18))

	# A dark, shallow sawtooth beside the change from car park to membrane.
	kit_front(Vector2(-3004.5, -1466), Vector2(-3004.5, -1466) + KLIF_MALL_AXIS)
	var light := _rect(0.0, 0.0, 6.2, 13.0)
	var high := roof + 2.65
	var low := roof + 0.52
	var heights := [low, high, high, low]
	for i in light.size():
		var j := (i + 1) % light.size()
		var a := light[i]
		var b := light[j]
		var n := _out(light, a, b)
		_quad(Vector3(a.x, roof, a.y), Vector3(b.x, roof, b.y),
				Vector3(b.x, heights[j], b.y), Vector3(a.x, heights[i], a.y),
				Vector3(n.x, 0.0, n.y), KLIF_FRAME)
	var pitch := Vector3(-_a.x * (high - low) / 12.4, 1.0, -_a.y * (high - low) / 12.4).normalized()
	_quad(Vector3(light[0].x, low, light[0].y), Vector3(light[1].x, high, light[1].y),
			Vector3(light[2].x, high, light[2].y), Vector3(light[3].x, low, light[3].y),
			pitch, KLIF_FRAME.lightened(0.12))

	kit_front(Vector2.ZERO, KLIF_MALL_AXIS)
	for i in KLIF_PLANT.size():
		var bank: Vector4 = KLIF_PLANT[i]
		var centre := _local(Vector2(bank.x, bank.y))
		var height := 1.0 if i % 3 else 1.55
		_lbox(centre.x, centre.y, bank.z * 0.5, bank.w * 0.5, roof, roof + height,
				KLIF_FRAME, M_STONE, KLIF_METAL)
		if i % 3 == 0 and i < 9:
			_lbox(centre.x, centre.y, bank.z * 0.36, bank.w * 0.32, roof + height, roof + height + 0.45,
					KLIF_METAL.lightened(0.18))


func _klif_parking(ring: PackedVector2Array) -> void:
	var deck := _g + KLIF_DECK_H
	var lower := _g + 3.63
	_prism(ring, _g + 3.2, lower, KLIF_FASCIA, Color.TRANSPARENT)
	_prism(ring, deck - 0.62, deck + 0.22, KLIF_FASCIA, Color.TRANSPARENT)
	_ring_slab(ring, deck + 0.76, deck + 0.90, 0.02, KLIF_FASCIA)
	_klif_ramp(ring, Vector2(-2977.3, -1527.5), Vector2(-2975.3, -1500.9),
			_g + 0.1, lower, KLIF_DECK.darkened(0.1))
	_klif_ramp(ring, Vector2(-2969.0, -1506.5), Vector2(-2961.0, -1480.0), lower, deck, KLIF_DECK)
	for v in [-2.6, 2.6]:
		_kbox(0.0, _front_w, v - 0.14, v + 0.14, deck - 0.04, deck + 0.62, KLIF_METAL)

	for i in ring.size():
		var p := ring[i]
		var q := ring[(i + 1) % ring.size()]
		var width := kit_front_out(p, q, _out(ring, p, q))
		var supports := maxi(1, roundi(width / 8.0))
		for j in supports:
			var u := width * (float(j) + 0.5) / float(supports)
			_kbox(u - 0.23, u + 0.23, -0.8, -0.32, _g - 0.45, deck + 0.82, KLIF_METAL)
			_collide_span(_urect(u - 0.23, u + 0.23, -0.8, -0.32), _g - 0.45, deck + 0.82)
	_klif_parking_details()


## Sloping drive through an opening in the deck it reaches.
func _klif_ramp(ring: PackedVector2Array, from: Vector2, to: Vector2, low: float, high: float,
		paving: Color) -> void:
	var width := kit_front(from, to)
	var slot := _urect(0.0, width, -2.6, 2.6)
	_cap_holes(ring, [slot], high, paving)
	var rise := Vector3(to.x - from.x, high - low, to.y - from.y)
	var slope := Vector3(_b.x, 0.0, _b.y).cross(rise).normalized()
	var a := _w(0.0, -2.6)
	var b := _w(0.0, 2.6)
	var c := _w(width, 2.6)
	var d := _w(width, -2.6)
	_quad(Vector3(a.x, low, a.y), Vector3(b.x, low, b.y),
			Vector3(c.x, high, c.y), Vector3(d.x, high, d.y), slope, KLIF_DECK.darkened(0.15))


func _klif_tower(ring: PackedVector2Array) -> void:
	var shaft := _g + KLIF_SHAFT_BASE
	var top := _g + KLIF_SHAFT_TOP
	_prism(ring, shaft, top, KLIF_FRAME, KLIF_ROOF)
	_mode = M_STONE
	for t in range(1, ring.size() - 1):
		var a := ring[0]
		var b := ring[t]
		var c := ring[t + 1]
		_tri(Vector3(a.x, shaft, a.y), Vector3(b.x, shaft, b.y), Vector3(c.x, shaft, c.y),
				Vector3.DOWN, KLIF_FRAME, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, -1.0, false)
	_ring_slab(ring, top - 0.3, top + 0.12, 0.12, KLIF_METAL)
	var lobby := _ring_out(ring, -2.2)
	_prism(lobby, _g - 0.55, shaft, KLIF_FRAME, Color.TRANSPARENT)
	_collide_span(lobby, _g - 0.55, shaft)
	_collide_span(ring, shaft, top)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		if a.distance_to(b) < 10.0:
			continue
		var out := _out(ring, a, b)
		var width := kit_front_out(a, b, out)
		_klif_office_rows(width)
		for t in [0.17, 0.5, 0.83]:
			var u := width * float(t)
			_prism(_circle(_w(u, -0.75), 0.36, 6), _g - 0.6, shaft, KLIF_METAL, Color.TRANSPARENT)
			_collide_span(_rect(u, -0.75, 0.35, 0.35), _g - 0.6, shaft)

	_klif_office_lobby(lobby)
	kit_front(Vector2(-3041.6, -1502.0), Vector2(-3025.7, -1536.1))
	_ubox(6.1, 31.8, 2.5, 12.4, top, _g + 59.45, KLIF_METAL, M_STONE, KLIF_ROOF)
	_ubox(19.7, 30.0, 3.5, 10.8, _g + 59.45, _g + 61.0, KLIF_FRAME, M_STONE, KLIF_DECK)
	_ubox(8.0, 15.8, 4.15, 10.3, _g + 59.45, _g + 60.5, KLIF_FRAME, M_STONE, KLIF_DECK)
	var beacons: Array[Vector3] = []
	for uv in [Vector2(27.7, 5.0), Vector2(9.6, 8.2), Vector2(3.0, 11.5)]:
		var p := _wl(uv)
		var y := _g + (61.0 if uv.x > 20.0 else 60.5 if uv.x > 8.0 else KLIF_SHAFT_TOP)
		beacons.append(Vector3(p.x, y + 0.23, p.y))
	kit_aviation(beacons, 0.46)


const KLIF_ROSE := Color("#ed5480")
const KLIF_COOL_LIGHT := Color("#d5e6f7")
const KLIF_ENTRY_LIGHT := Color("#a99480")
const KLIF_WEST_RHYTHMS := [[1, 1, 1, 2, 1], [1, 1, 2, 1, 1], [1, 2, 1, 1]]
const KLIF_SIGN_STROKES := [
	[Vector4(0.0, 0.0, 0.0, 1.0), Vector4(0.11, 0.48, 0.61, 1.0), Vector4(0.11, 0.48, 0.67, 0.0)],
	[Vector4(0.96, 1.0, 0.96, 0.0), Vector4(1.06, 0.0, 1.56, 0.0)],
	[Vector4(1.89, 0.0, 1.89, 1.0)],
	[Vector4(2.26, 0.0, 2.26, 1.0), Vector4(2.37, 1.0, 2.91, 1.0), Vector4(2.37, 0.54, 2.77, 0.54)],
]


func _klif_mall_fronts(ring: PackedVector2Array) -> void:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var width := kit_front_out(a, b, out)
		kit_night("retail_podium", KLIF_ROOF_H)
		if out.x < -0.75 and width > 20.0:
			var group := 1 if width > 60.0 else (0 if width > 34.0 else 2)
			_klif_west_cladding(width)
			var glazed := Vector2(width * 0.08, width * 0.94)
			if group == 1:
				_klif_retail_group(glazed.x, width * 0.39, KLIF_WEST_RHYTHMS[group], true)
				_klif_retail_group(width * 0.57, glazed.y, KLIF_WEST_RHYTHMS[group], true)
			else:
				_klif_retail_group(glazed.x, glazed.y, KLIF_WEST_RHYTHMS[group], group == 0)
		elif out.y > 0.5 or out.x > 0.5:
			_klif_retail_return(width, out)


## The folded silver screens above the Okopowa shop windows catch light along diagonal ridges.
func _klif_west_cladding(width: float) -> void:
	kit_flood(FLOOD_COOL)
	var panels := maxi(1, roundi(width / 6.45))
	var bay := width / float(panels)
	var colours := [KLIF_FASCIA, KLIF_METAL.lightened(0.12), KLIF_METAL.lightened(0.36), KLIF_METAL]
	var out := Vector3(_b.x, 0.0, _b.y)
	for row in 2:
		var y := _g + 4.75 + 2.82 * row
		for i in panels:
			var u := bay * i
			var a := _w(u, 0.18)
			var b := _w(u + bay, 0.18)
			var ridge := _w(u + bay * (0.56 if row == 0 else 0.44), 0.67)
			var edge := [
				Vector3(a.x, y, a.y), Vector3(b.x, y, b.y),
				Vector3(b.x, y + 2.8, b.y), Vector3(a.x, y + 2.8, a.y),
			]
			var tip := Vector3(ridge.x, y + 1.4, ridge.y)
			for j in 4:
				var start: Vector3 = edge[j]
				var end: Vector3 = edge[(j + 1) % 4]
				var normal := (end - start).cross(tip - start).normalized()
				if normal.dot(out) < 0.0:
					normal = -normal
				_tri(start, end, tip, normal, colours[(j + row * 2) % 4],
						Vector2(u, y - _g), Vector2(u + bay, y + 2.8 - _g),
						Vector2(u + bay * 0.5, y + 1.4 - _g), KLIF_ROOF_H, false)
	_flood = false


func _klif_retail_group(u0: float, u1: float, rhythm: Array, entrance: bool) -> void:
	var centres := kit_rhythm(u0, u1, rhythm)
	var door_index := rhythm.find(2)
	var unit := (u1 - u0) / (rhythm.size() + 1)
	var door := centres[door_index]
	for i in centres.size():
		var centre := centres[i]
		var half := minf(2.45, unit * float(rhythm[i]) * 0.44)
		kit_shopfront(centre, _g + 0.22, _g + 3.76, half, KLIF_FRAME, KLIF_GLASS, KLIF_FRAME)
	if entrance:
		var half := minf(3.65, unit * 0.84)
		_klif_entrance(door, half)


func _klif_retail_return(width: float, out: Vector2) -> void:
	if width < 8.0:
		return
	_kquad(0.16, width - 0.16, _g - 0.1, _g + 0.16, 0.04, KLIF_FRAME)
	if out.x > 0.85 and width > 45.0:
		kit_shop_band(3.0, width - 5.0, _g + 4.68, _g + 5.87, 7.4, KLIF_GLASS.darkened(0.17))
		_klif_retail_group(width * 0.31, width * 0.64, [1, 2, 1], true)
	elif width > 24.0:
		kit_shop_band(width * 0.12, width * 0.86, _g + 0.55, _g + 3.83, 4.8, KLIF_GLASS)
	else:
		kit_shopfront(width * 0.52, _g + 0.25, _g + 3.16, minf(width * 0.29, 2.9),
				KLIF_FRAME, KLIF_GLASS.darkened(0.15), KLIF_METAL)


func _klif_entrance(centre: float, half: float) -> void:
	var glass := KLIF_ENTRY_LIGHT
	kit_lobby(centre - half * 0.52, centre + half * 0.52, 3.76, glass)
	for u in [centre - 0.63, centre + 0.63]:
		_kquad(u - 0.055, u + 0.055, _g + 0.1, _g + 3.76, 0.17, KLIF_FRAME)
	kit_face(0.06)
	kit_canopy(centre, _g + 4.25, half + 0.45, 2.24, KLIF_METAL, KLIF_FRAME)
	kit_face(2.19)
	kit_edge_line(Vector2(centre - half, _g + 4.29), Vector2(centre + half, _g + 4.29),
			KLIF_COOL_LIGHT, 0.075)
	_klif_sign(centre, _g + 5.65, 1.62)
	kit_face(0.0)


## Lit capitals within the shared building mesh.
func _klif_sign(centre: float, y: float, height: float) -> void:
	var left := centre - 1.455 * height
	for letter in KLIF_SIGN_STROKES:
		for i in letter.size():
			var s: Vector4 = letter[i]
			kit_face(0.81 + 0.028 * i)
			kit_edge_line(Vector2(left + s.x * height, y + s.y * height),
					Vector2(left + s.z * height, y + s.w * height), KLIF_ROSE, height * 0.123)


func _klif_parking_details() -> void:
	var deck := _g + KLIF_DECK_H
	kit_front(Vector2(-3011.0, -1493.0), Vector2(-3011.0, -1493.0) + KLIF_MALL_AXIS)
	var stripe := Color("#d4d6d9")
	for row in [3.0, 8.2, 23.7, 29.0]:
		for i in 9:
			var u := 4.2 + 4.0 * i
			var box := _rect(u, -float(row), 0.061, 2.52)
			_cap(box, deck + 0.045, stripe)
	for p: Vector2 in [Vector2(8, -15.5), Vector2(25, -15.5), Vector2(36, -8.6), Vector2(46, -21.0)]:
		_lbox(p.x, p.y, 0.1, 0.1, deck, deck + 4.35, KLIF_FRAME)
		_lbox(p.x, p.y, 0.55, 0.18, deck + 4.27, deck + 4.48, KLIF_COOL_LIGHT, M_LAMP)
		_collide_span(_rect(p.x, p.y, 0.1, 0.1), deck, deck + 4.35)
	for u in [14.0, 32.0]:
		var core := _rect(u, -8.0, 2.15, 1.38)
		_prism(core, _g - 0.35, deck + 0.34, KLIF_METAL.darkened(0.17), KLIF_DECK)
		_collide_span(core, _g - 0.35, deck + 0.34)


func _klif_office_rows(width: float) -> void:
	kit_night("office_rows", KLIF_SHAFT_TOP)
	var base := _g + KLIF_SHAFT_BASE
	var top := _g + KLIF_SHAFT_TOP
	var floor_pitch := (top - base - 1.2) / 14.0
	if width > 28.0:
		var mullions := KLIF_METAL.darkened(0.05)
		var glass := Color("#8ba4b6")
		for row in 14:
			var y := base + 0.55 + floor_pitch * row
			kit_ribbon(0.31, width - 0.31, y, floor_pitch * 0.65,
					(width - 0.62) / 9.0, mullions, glass)
			if row < 4:
				_kquad(0.12, width - 0.12, y - 0.43, y - 0.11, 0.12, KLIF_METAL.darkened(0.22))
	else:
		kit_curtain(0.15, width - 0.15, base + 0.1, top - 1.25, (width - 0.3) / 5.0,
				floor_pitch, Color("#9bbbc1"), Color("#657684"), KLIF_FASCIA.darkened(0.12))
	kit_crown_band(top - 0.78, top - 0.53, Color("#506c87"), 0.2, width - 0.2)


func _klif_office_lobby(ring: PackedVector2Array) -> void:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var width := kit_front_out(a, b, out)
		kit_night("office_rows", KLIF_SHAFT_BASE)
		if out.x < -0.5:
			kit_lobby(0.6, width - 0.6, 4.8, KLIF_ENTRY_LIGHT.darkened(0.18))
			for u in _spread(0.6, width - 0.6, 9):
				_kquad(u - 0.09, u + 0.09, _g + 0.1, _g + 4.8, 0.18, KLIF_FRAME)
		else:
			kit_ribbon(0.32, width - 0.32, _g + 0.3, 4.15, 2.7, KLIF_METAL, KLIF_GLASS)


# --- Kamienica pod Zegarem (docs/landmarks/specs/zegar.md) -----------------------------------

const ZEGAR_ORIGIN := Vector2(-2295.7, -412.2)
const ZEGAR_AXIS := Vector2(0.8784, -0.4777)
const ZEGAR_WALL := Color("#e4e0d6")
const ZEGAR_YARD := Color("#afa598")
const ZEGAR_BASE := Color("#827b70")
const ZEGAR_FRAME := Color("#f5f2e9")
const ZEGAR_GLASS := Color("#65717b")
const ZEGAR_ROOF := Color("#836d65")
const ZEGAR_EAVE := 20.8


func _build_zegar(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(ZEGAR_ORIGIN, ZEGAR_ORIGIN + ZEGAR_AXIS * 24.55)
	var shell := _lrect(Rect2(0.0, -68.6, 24.55, 68.6))
	var courts := [
		_lrect(Rect2(6.0, -30.6, 12.7, 19.0)),
		_lrect(Rect2(6.2, -60.0, 12.4, 17.8)),
	]
	_zegar_roof()
	var a := _w(0.0, 0.0)
	var b := _w(24.55, 0.0)
	for court: PackedVector2Array in courts:
		for i in court.size():
			var p := court[i]
			var q := court[(i + 1) % court.size()]
			var out := -_out(court, p, q)
			_wall(p, q, _g - 0.9, _g + ZEGAR_EAVE, out, ZEGAR_YARD)
			_wola_office_wall_collision(p, q, out)
			var width := kit_front_out(p, q, out)
			kit_night("flats_warm", ZEGAR_EAVE)
			kit_flat(6.0)
			var columns := _spread(0.6, width - 0.6, 5 if width > 15.0 else 4)
			kit_panes(columns, [_g + 5.0, _g + 8.6, _g + 12.2, _g + 15.8, _g + 18.4],
					1.10, 1.60, ZEGAR_GLASS)
		_cap(court, _g + 0.06, Color("#756c60"))
	for i in shell.size():
		var p := shell[i]
		var q := shell[(i + 1) % shell.size()]
		var out := _out(shell, p, q)
		_wola_office_wall_collision(p, q, out)
		if out.dot(Vector2(0.4777, 0.8784)) > 0.95:
			continue
		_wall(p, q, _g - 0.9, _g + ZEGAR_EAVE, out, ZEGAR_YARD)
		var width := kit_front_out(p, q, out)
		kit_night("flats_warm", ZEGAR_EAVE)
		kit_flat(6.0)
		var columns := kit_rhythm(1.0, width - 1.0, [1, 1, -8, 1, -4, 1] if width > 30.0 else [1, 1, -2, 1, 1])
		kit_panes(columns, [_g + 5.1, _g + 9.3, _g + 14.0, _g + 17.9], 0.85, 1.25, ZEGAR_GLASS)
	_zegar_chlodna(a, b)


## Roof ranges surround the two open courts, with a zinc patch on the north wing.
func _zegar_roof() -> void:
	var y := _g + ZEGAR_EAVE
	_hip(12.275, -5.8, 12.275, 5.8, y, 4.0, ZEGAR_ROOF)
	_hip(3.0, -21.1, 3.0, 9.5, y, 2.8, ZEGAR_ROOF.darkened(0.16))
	_hip(21.625, -21.1, 2.925, 9.5, y, 2.6, ZEGAR_ROOF)
	_hip(12.275, -36.4, 12.275, 5.8, y, 3.1, ZEGAR_ROOF.darkened(0.08))
	_hip(3.1, -51.1, 3.1, 8.9, y, 2.5, ZEGAR_ROOF.darkened(0.22))
	_hip(21.575, -51.1, 2.975, 8.9, y, 2.9, ZEGAR_ROOF)
	_hip(5.0, -64.3, 5.0, 4.3, y, 2.0, Color("#77797a"))
	_hip(17.275, -64.3, 7.275, 4.3, y, 2.4, ZEGAR_ROOF.darkened(0.08))
	for at: Vector3 in [
		Vector3(3.5, 2.25, -6.3), Vector3(10.2, 2.85, -6.0), Vector3(19.7, 2.8, -6.1),
		Vector3(3.0, 2.75, -20.3), Vector3(21.6, 2.6, -25.0),
		Vector3(6.6, 2.85, -36.5), Vector3(16.7, 3.0, -36.8),
		Vector3(3.2, 2.4, -49.0), Vector3(21.6, 2.85, -52.5),
		Vector3(5.3, 1.9, -64.0), Vector3(18.9, 2.4, -64.6),
	]:
		kit_chimney(at.x, at.z, y + at.y - 0.28, 1.05, ZEGAR_YARD, 0.88)


func _zegar_chlodna(a: Vector2, b: Vector2) -> void:
	var width := kit_front(a, b)
	var g := _g
	var iron := Color("#4f4c47")
	var trim := ZEGAR_WALL.lightened(0.32)
	kit_night("flats_warm", ZEGAR_EAVE)
	kit_flat(6.0)
	kit_wall(0.0, width, g - 0.9, g + 0.78, ZEGAR_BASE)
	kit_wall(0.0, width, g + 0.78, g + ZEGAR_EAVE, ZEGAR_WALL)
	kit_ledge(0.0, width, g + 0.76, 0.20, ZEGAR_BASE, 0.17)
	kit_cornice(0.0, width, g + 8.85, trim, 0.46, 0.40)
	kit_cornice(0.0, width, g + ZEGAR_EAVE - 0.21, trim, 0.38, 0.42)
	kit_shade(0.05, width - 0.05, g + 8.78, 0.25, ZEGAR_WALL)
	kit_shade(0.05, width - 0.05, g + ZEGAR_EAVE - 0.27, 0.22, ZEGAR_WALL)
	var axes := kit_rhythm(0.25, width - 0.25, [0.8, 1.2, 1.0, 1.2, 0.8])
	for i in [0, 1, 2, 4]:
		kit_shopfront(axes[i], g + 0.91, g + 4.22, 1.10 if i in [0, 4] else 1.72,
				ZEGAR_FRAME, ZEGAR_GLASS, ZEGAR_WALL)
	kit_gateway(axes[3], g + 0.08, 3.45, 1.15, trim, false)
	kit_crown_band(g + 2.8, g + 3.4, Color("#887663"), axes[3] - 0.8, axes[3] + 0.8)
	kit_shade(0.24, width - 0.24, g + 4.99, 0.065, ZEGAR_WALL)
	for i in axes.size():
		var u := axes[i]
		var wide := i in [1, 3]
		kit_tenement_window(u, g + 5.25, 1.95, 1.10 if wide else 0.68,
				ZEGAR_FRAME, trim, Head.ARCH, ZEGAR_GLASS, Bars.THIRDS if wide else Bars.CROSS)
		if wide:
			kit_lesenes(u - 2.30, u + 2.30, g + 9.03, g + 20.18, 2, trim, 0.42)
		var openings := [u - 1.05, u + 1.05] if i == 2 else [u]
		for row in [g + 9.92, g + 13.55, g + 17.18]:
			for center: float in openings:
				kit_casement(center, row, 2.25, 1.33 if wide else 0.56, ZEGAR_FRAME, ZEGAR_GLASS,
						Bars.THIRDS if wide else Bars.CROSS, true, trim)
				if not wide:
					kit_balcony_run(center - 0.78, center + 0.78, row - 0.10,
							Rail.SCREEN, iron, trim, 0.72, ZEGAR_WALL)
		if i in [0, 2, 4]:
			kit_balcony_run(u - 1.2, u + 1.2, g + 5.1, Rail.SOLID, trim, trim, 0.87)
	var last := 0.15
	for i in axes.size():
		var gap := [1.35, 1.95, 1.95, 1.77, 1.35][i] as float
		kit_joints(last, axes[i] - gap, g + 1.0, g + 8.2, width, 0.86, ZEGAR_WALL)
		last = axes[i] + gap
	kit_joints(last, width - 0.15, g + 1.0, g + 8.2, width, 0.86, ZEGAR_WALL)
	_zegar_clock(axes[2], g + 9.45, trim, iron)


## The dial sits in a raised plaster medallion on the central cornice.
func _zegar_clock(u: float, y: float, trim: Color, iron: Color) -> void:
	var at := _w(u, 0.46)
	var face := Vector3(at.x, y, at.y)
	var normal := Vector3(_b.x, 0.0, _b.y)
	var along := Vector3(_a.x, 0.0, _a.y)
	_disc(face, normal, 0.80, 16, trim)
	_disc(face + normal * 0.04, normal, 0.62, 16, iron)
	var dial := face + normal * 0.08
	_disc(dial, normal, 0.54, 16, Color("#ddd3ae"))
	var hands := dial + normal * 0.04
	for i in 12:
		var ray := Vector2.from_angle(TAU * i / 12.0)
		var inner := Vector2(u, y) + ray * 0.42
		var outer := Vector2(u, y) + ray * 0.50
		var side := ray.orthogonal() * 0.017
		_ktri(inner.x, inner.y, outer.x + side.x, outer.y + side.y,
				outer.x - side.x, outer.y - side.y, 0.57, iron)
	_beam(hands, hands + Vector3.UP * 0.42 - along * 0.065, 0.079, iron, false)
	_beam(hands, hands + along * 0.30 + Vector3.UP * 0.12, 0.090, iron, false)


# --- Wojewódzka Stacja Sanitarno-Epidemiologiczna (docs/landmarks/specs/sanepid.md) -------------

const SANEPID_ORIGIN := Vector2(-2440.4, -412.8)
const SANEPID_AXIS := Vector2(0.435, 0.900)
const SANEPID_WALL := Color("#bfb9ab")
const SANEPID_BASE := Color("#77796e")
const SANEPID_FRAME := Color("#e3e6df")
const SANEPID_GLASS := Color("#657785")
const SANEPID_ROOF := Color("#54565a")
const SANEPID_SLAB := 19.9
const SANEPID_EAST := 16.9
const SANEPID_WEST := 10.7
const SANEPID_LINK := 8.8


func _build_sanepid(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(SANEPID_ORIGIN, SANEPID_ORIGIN + SANEPID_AXIS * 58.0)
	var slab := _lpoly([[0.05, 6.7], [58.0, 6.7], [58.0, 13.4],
		[56.55, 13.4], [56.55, 21.85], [0.28, 21.85]])
	var east := _lpoly([[-0.15, -23.3], [8.76, -23.62], [8.85, 6.76], [0.07, 6.76]])
	var west := _lpoly([[0.36, 26.37], [9.77, 26.37], [10.06, 40.28], [0.50, 40.32]])
	var link := _lpoly([[0.28, 21.85], [9.59, 21.85], [9.78, 26.41], [0.36, 26.41]])
	_sanepid_shell(slab, SANEPID_SLAB)
	_sanepid_shell(east, SANEPID_EAST)
	_sanepid_shell(west, SANEPID_WEST)
	_sanepid_shell(link, SANEPID_LINK)
	_lbox(28.7, 14.15, 27.15, 2.72, _g + SANEPID_SLAB, _g + 22.9,
			SANEPID_WALL.darkened(0.22), M_STONE, SANEPID_ROOF.lightened(0.14))
	_sanepid_roof(slab, east, west)
	var main_rows := [1.60, 5.39, 9.19, 12.99, 16.79]
	var wing_rows := [1.55, 5.35, 9.15, 12.95]
	_sanepid_ribbons(slab[1], east[2], SANEPID_SLAB, main_rows, [11, 12, 12], 2)
	_sanepid_ribbons(link[1], slab[4], SANEPID_SLAB, main_rows, [10, 9, 10], 2)
	_sanepid_ribbons(east[1], east[0], SANEPID_EAST, wing_rows, [3])
	_sanepid_ribbons(east[2], east[1], SANEPID_EAST, wing_rows, [7, 10], 0, true)
	_sanepid_ribbons(east[0], east[3], SANEPID_EAST, wing_rows, [17])
	_sanepid_ribbons(west[2], west[1], SANEPID_WEST, [4.05, 7.33], [8])
	_sanepid_ribbons(west[0], west[3], SANEPID_WEST, [4.05, 7.33], [8])
	_sanepid_ribbons(west[3], west[2], SANEPID_WEST, [4.05, 7.33], [5])
	_sanepid_ribbons(link[2], link[1], SANEPID_LINK, [1.65, 4.95], [3])
	_sanepid_ribbons(link[0], link[3], SANEPID_LINK, [1.65, 4.95], [3])
	_sanepid_mural(slab)


func _sanepid_shell(ring: PackedVector2Array, height: float) -> void:
	_prism(ring, _g - 0.8, _g + 1.1, SANEPID_BASE, Color.TRANSPARENT)
	_prism(ring, _g + 1.1, _g + height, SANEPID_WALL, SANEPID_ROOF)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		_wola_office_wall_collision(a, b, _out(ring, a, b))


func _sanepid_roof(slab: PackedVector2Array, east: PackedVector2Array, west: PackedVector2Array) -> void:
	_parapet(slab, _g + SANEPID_SLAB, 0.35, SANEPID_WALL)
	_parapet(east, _g + SANEPID_EAST, 0.29, SANEPID_WALL)
	_parapet(west, _g + SANEPID_WEST, 0.29, SANEPID_WALL)
	var vent := SANEPID_ROOF.lightened(0.38)
	for u: float in [4.3, 13.2, 20.9, 28.2, 35.6, 43.0, 51.5]:
		_lbox(u, 13.75, 0.86, 0.55, _g + 22.9, _g + 23.38, vent)
	_lbox(4.7, -13.4, 0.69, 1.3, _g + SANEPID_EAST, _g + 17.62, vent)
	_lbox(4.7, -2.6, 0.69, 1.13, _g + SANEPID_EAST, _g + 17.48, vent)
	_lbox(5.3, 32.1, 0.51, 1.22, _g + SANEPID_WEST, _g + 11.18, vent)


func _sanepid_ribbons(a: Vector2, b: Vector2, height: float, rows: Array, groups: Array,
		piers := 0, entrance := false) -> void:
	var width := kit_front(a, b)
	kit_night("office_rows", height)
	var count := 0
	for group: int in groups:
		count += group
	var module := (width - 1.48) / count
	var centers := kit_rhythm(0.74, width - 0.74, groups)
	for row: float in rows:
		for i in groups.size():
			if entrance and row == rows[0] and i == 0:
				continue
			var half := module * float(groups[i]) * 0.5 - 0.15
			kit_ribbon(centers[i] - half, centers[i] + half, _g + row, 1.78,
					module, SANEPID_FRAME, SANEPID_GLASS)
	if piers > 0:
		kit_lesenes(0.13, width - 0.13, _g + 1.1, _g + height - 0.55, piers, SANEPID_FRAME, 0.34)
	kit_shade(0.22, width - 0.22, _g + height - 0.34, 0.12, SANEPID_WALL)
	if entrance:
		var door := centers[0]
		kit_lobby(door - 1.26, door + 1.26, 2.74, Color("#827d70"))
		kit_face(0.15)
		kit_lesenes(door - 1.30, door + 1.30, _g + 0.10, _g + 2.76, 3, SANEPID_FRAME, 0.085)
		kit_face(0.0)
		kit_canopy(door, _g + 3.22, 1.95, 1.56, SANEPID_BASE, SANEPID_WALL)
		_kquad(door + 1.58, door + 2.20, _g + 1.61, _g + 2.06, 0.09, Color("#d0c9ab"))


## Flat washes of the capture's blue and green paint, divided by the real stair slit.
func _sanepid_mural(slab: PackedVector2Array) -> void:
	for edge: int in [1, 3]:
		var a := slab[edge]
		var b := slab[edge + 1]
		var width := kit_front_out(a, b, _out(slab, a, b))
		var alternate := edge == 3
		var field := Color("#8dbfbb") if alternate else Color("#74b8c2")
		var g := _g
		kit_night("office_rows", SANEPID_SLAB)
		_kquad(0.04, width - 0.04, g + 2.25, g + 19.68, 0.04, field)
		var blue := Color("#526e83") if alternate else Color("#5c91a0")
		var green := Color("#adc788") if alternate else Color("#d1d6ac")
		_ktri(width * 0.10, g + 5.6, width * 0.86, g + 7.1,
				width * 0.27, g + 12.2, 0.075, blue)
		_ktri(width * 0.23, g + 12.8, width * 0.91, g + 13.9,
				width * 0.50, g + 18.8, 0.075, green)
		if alternate:
			kit_face(0.11)
			kit_stair_strip(width - 0.66, g + 2.0, g + 19.45, 0.51, SANEPID_FRAME, SANEPID_GLASS, 3.5)


# --- Katolicka Agencja Informacyjna (docs/landmarks/specs/kai.md) -----------------------------

const KAI_ORIGIN := Vector2(-2866.2, -680.5)
const KAI_AXIS := Vector2(0.9623, -0.2724)
const KAI_WALL := Color("#c8c5bd")
const KAI_FIELD := Color("#918576")
const KAI_BASE := Color("#b3aa99")
const KAI_FRAME := Color("#4a4542")
const KAI_GLASS := Color("#788793")
const KAI_ROOF := Color("#777875")
const KAI_CORNICE := 19.35
const KAI_ATTIC := 22.65
const KAI_GROUND := 3.7


func _build_kai(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(KAI_ORIGIN, KAI_ORIGIN + KAI_AXIS * 33.35)
	var body := _lpoly([[0.0, 0.0], [13.2, 0.0], [13.2, 1.05], [16.9, 1.05], [16.9, 0.0],
		[29.94, 0.0], [29.94, 3.4], [33.34, 3.4], [33.34, 22.3], [19.85, 22.0],
		[19.68, 15.65], [-0.08, 15.77]])
	var base := _ring_out(body, -0.52)
	var attic := _ring_out(body, -1.0)
	_prism(base, _g - 0.85, _g + KAI_GROUND, KAI_BASE, Color.TRANSPARENT)
	_prism(body, _g + KAI_GROUND, _g + KAI_CORNICE, KAI_WALL, KAI_ROOF)
	_soffit(body, _g + KAI_GROUND, KAI_WALL.darkened(0.12))
	_prism(attic, _g + KAI_CORNICE, _g + KAI_ATTIC, KAI_WALL.lightened(0.10), KAI_ROOF.lightened(0.12))
	_lbox(16.5, 10.1, 5.68, 4.82, _g + KAI_ATTIC, _g + 26.5,
			KAI_WALL.lightened(0.08), M_STONE, KAI_ROOF.darkened(0.06))
	for at: Vector2 in [Vector2(4.6, 5.0), Vector2(5.4, 11.8), Vector2(8.3, 4.1),
			Vector2(23.8, 5.3), Vector2(26.2, 9.2), Vector2(27.0, 16.1), Vector2(24.2, 18.5)]:
		_lbox(at.x, at.y, 0.72, 0.45, _g + KAI_ATTIC, _g + KAI_ATTIC + 0.58, KAI_FIELD)
	var rhythms := {0: [1, 1, 1, 1], 2: [1, 1], 4: [1, 1, 1, 1],
		7: [1, 1, 1, 1, 1, -0.36], 11: [1, 1, 1, 1]}
	for i in base.size():
		var a := base[i]
		var b := base[(i + 1) % base.size()]
		_wola_office_wall_collision(a, b, _out(base, a, b))
		var next := (i + 1) % body.size()
		if rhythms.has(i):
			_kai_stone_bays(body, i, next, rhythms[i])
			_kai_setback(attic, i, next, rhythms[i])
			_kai_base_glass(base, i, next, rhythms[i].size())
		elif i in [8, 10]:
			var width := kit_front_out(body[i], body[next], _out(body, body[i], body[next]))
			kit_night("office_rows", KAI_CORNICE)
			kit_panes(_spread(0.5, width - 0.5, 4 if i == 10 else 3),
					[_g + 5.15, _g + 8.7, _g + 12.2, _g + 15.75], 1.12, 1.48, KAI_GLASS)
	_kai_entrance(base)


func _kai_stone_bays(ring: PackedVector2Array, edge: int, next: int, rhythm: Array) -> void:
	var a := ring[edge]
	var b := ring[next]
	var width := kit_front_out(a, b, _out(ring, a, b))
	kit_night("office_rows", KAI_CORNICE)
	var bays := kit_rhythm(0.58, width - 0.58, rhythm)
	var rows := [_g + 5.15, _g + 8.7, _g + 12.2, _g + 15.75]
	var field_width := (width - 1.16) / rhythm.size() * 0.59
	for u: float in bays:
		kit_lesenes(u - field_width * 0.5, u + field_width * 0.5, _g + 4.38,
				_g + KAI_CORNICE - 0.72, 1, KAI_FIELD, field_width)
	kit_casements(bays, rows, 1.55, field_width * 0.31, KAI_FRAME, KAI_GLASS, Bars.NONE, true)
	kit_shade(0.10, width - 0.10, _g + KAI_CORNICE - 0.02, 0.15, KAI_WALL)


func _kai_setback(ring: PackedVector2Array, edge: int, next: int, rhythm: Array) -> void:
	var a := ring[edge]
	var b := ring[next]
	var width := kit_front_out(a, b, _out(ring, a, b))
	kit_night("office_rows", KAI_ATTIC)
	kit_casements(kit_rhythm(0.3, width - 0.3, rhythm), [_g + 19.91], 1.44, 0.49,
			KAI_FRAME, KAI_GLASS, Bars.NONE, false)


func _kai_base_glass(ring: PackedVector2Array, edge: int, next: int, bays: int) -> void:
	if edge == 2:
		return  # the recessed doorway is built as one lit entrance
	var a := ring[edge]
	var b := ring[next]
	var width := kit_front_out(a, b, _out(ring, a, b))
	kit_night("office_rows", KAI_GROUND)
	var bay := (width - 0.56) / bays
	var centers := _spread(0.28, width - 0.28, bays)
	var sidelights: Array[float] = []
	for u: float in centers:
		sidelights.append(u - bay * 0.30)
		sidelights.append(u + bay * 0.30)
	var glass := KAI_GLASS.darkened(0.12)
	kit_panes(centers, [_g + 2.47], bay - 0.48, 0.81, glass)
	kit_panes(sidelights, [_g + 1.04], 0.38, 1.40, glass)
	kit_shade(0.28, width - 0.28, _g + 3.68, 0.065, KAI_BASE)
	kit_lesenes(0.12, width - 0.12, _g + 0.06, _g + KAI_GROUND - 0.10, bays + 1, KAI_FRAME, 0.23)
	kit_ledge(0.1, width - 0.1, _g + 0.07, 0.14, KAI_FIELD.darkened(0.24), 0.09)


func _kai_entrance(base: PackedVector2Array) -> void:
	var a := base[2]
	var b := base[3]
	var width := kit_front_out(a, b, _out(base, a, b))
	var door := width * 0.5
	kit_night("office_rows", KAI_GROUND)
	kit_lobby(door - 1.20, door + 1.20, 2.86, Color("#847c6c"))
	kit_face(0.15)
	kit_lesenes(door - 1.29, door + 1.29, _g + 0.10, _g + 2.9, 3, KAI_FRAME, 0.11)
	kit_face(0.0)
	kit_canopy(door, _g + 3.08, 1.67, 3.0, KAI_FRAME, KAI_BASE)
	_kquad(door + 1.35, door + 1.76, _g + 1.58, _g + 1.99, 0.07, Color("#913d37"))
	var bracket := _w(door + 0.88, 0.04)
	var tip := _w(door + 0.88, 1.02)
	_beam(Vector3(bracket.x, _g + 3.97, bracket.y), Vector3(tip.x, _g + 5.16, tip.y),
			0.048, KAI_FRAME, false)
	_mpw_flag(tip, _g + 5.16, 0.94)


# --- Vizja Park, Okopowa 59 (docs/landmarks/specs/vizja_park.md) -------------------------------

const VIZJA_PARK_HEIGHT := 25.9
const VIZJA_PARK_WALL := Color("#b6aea0")
const VIZJA_PARK_DARK := Color("#505861")
const VIZJA_PARK_GLASS_MASS := Color("#627480")
const VIZJA_PARK_ROOF := Color("#62676b")
# Okopowa photos: near-black frames, neutral blue glass and cold-white ground letters.
const VIZJA_PARK_FRAME := Color("#232a31")
const VIZJA_PARK_GLASS := Color("#728894")
const VIZJA_PARK_SIGN := Color("#e2f3ff")
const VIZJA_PARK_RIBBONS := [-1.25, 1, 1, 1, 1, 1, 1, 1, 1, -0.7]
const VIZJA_PARK_EAST_GLASS := {
	6: [-0.7, 1, 1, 1],
	5: [1, 2, 1, 1],
	4: [1, 1, 2, 1, 1, 1, 1],
}
const VIZJA_PARK_NORTH := {
	22: [1, 1, 1, 1, 1, -1],
	24: [2, 1, 1, 2],
}


## Registers the school outline and removes its former photo frontage.
func _find_vizja_park() -> void:
	var ring := _landmark("Vizja Park")
	if ring.size() < 3:
		return
	_add_site("vizja_park", [ring])
	sites[-1]["replaces_photo_front"] = "b7050"


## Builds the continuous L-shaped school and its raised flat roof volumes.
func _build_vizja_park(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["zone"][0]
	_g = _ground_under(ring)
	_mode = M_STONE
	var roof_y := _g + VIZJA_PARK_HEIGHT
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var wall := VIZJA_PARK_WALL
		if i in [0, 1, 2, 7, 8, 9, 10, 11, 12, 13, 25, 26]:
			wall = VIZJA_PARK_DARK
		elif i in [4, 5, 6, 23, 24]:
			wall = VIZJA_PARK_GLASS_MASS
		_wall(a, b, _g - 0.9, roof_y, _out(ring, a, b), wall)
	_cap(kit_ccw(ring), roof_y, VIZJA_PARK_ROOF)
	_collide(ring)

	var origin := Vector2(-3105.7, -1856.2)
	kit_front(origin, origin + Vector2(0.968, 0.251))
	_lbox(24.0, 50.0, 3.2, 20.0, roof_y, _g + 27.5,
			VIZJA_PARK_DARK, M_STONE, Color("#707679"))
	_lbox(17.0, 88.0, 2.3, 2.6, roof_y, _g + 28.0,
			VIZJA_PARK_DARK, M_STONE, VIZJA_PARK_ROOF)
	_vizja_park_fronts(ring)
	_vizja_park_sign_wall()


## Dresses the surveyed street runs and the shorter return faces of the school.
func _vizja_park_fronts(ring: PackedVector2Array) -> void:
	var upper := [_g + 4.64, _g + 8.13, _g + 11.65, _g + 15.17, _g + 18.70, _g + 23.30]
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("public_dark", VIZJA_PARK_HEIGHT)
		if i == 7:
			_vizja_park_banded_field(width, upper)
		elif VIZJA_PARK_EAST_GLASS.has(i):
			var rhythm: Array = VIZJA_PARK_EAST_GLASS[i]
			var centres := kit_rhythm(0.22, width - 0.22, rhythm)
			var step := (width - 0.44) / (rhythm.size() + 1.0)
			var left := 0.22 if i != 6 else centres[0] - step * 0.5
			kit_curtain(left, width - 0.22, _g + 4.54, _g + 22.50,
					(width - 0.22 - left) / (centres.size() + 1.0), 3.7,
					VIZJA_PARK_GLASS, VIZJA_PARK_GLASS_MASS.darkened(0.10), VIZJA_PARK_FRAME)
			kit_face(0.10)
			for u: float in centres:
				kit_lesenes(u, u, _g + 4.10, _g + 22.46, 1, VIZJA_PARK_FRAME, 0.115)
			kit_face(0.0)
			kit_casements(centres, [upper[5]], 1.02, 0.53,
					VIZJA_PARK_FRAME, VIZJA_PARK_GLASS.darkened(0.14), Bars.NONE, false)
			if i == 4:
				var door := width * 0.62
				kit_lobby(door - 2.05, door + 2.05, 3.20, Color("#8c7c69"), true)
				kit_canopy(door, _g + 3.77, 2.78, 1.85, VIZJA_PARK_DARK, VIZJA_PARK_GLASS_MASS)
				kit_face(0.14)
				kit_lesenes(door - 2.10, door + 2.10, _g + 0.14, _g + 3.18,
						4, VIZJA_PARK_FRAME, 0.09)
			else:
				_vizja_park_closed_glass(centres, step * 0.86, 3.30)
		elif VIZJA_PARK_NORTH.has(i):
			var rhythm: Array = VIZJA_PARK_NORTH[i]
			var centres := kit_rhythm(0.28, width - 0.28, rhythm)
			for c in centres.size():
				var half := 0.66 if rhythm[c] == 1 else 1.02
				kit_casements([centres[c]], upper, 1.76, half, VIZJA_PARK_FRAME,
						VIZJA_PARK_GLASS.darkened(0.18), Bars.NONE, false)
			kit_shade(0.28, width - 0.28, _g + 25.3, 0.24, VIZJA_PARK_WALL)
			if i == 22:
				kit_shopfront(centres[1], _g + 0.20, _g + 3.12, 0.98,
						VIZJA_PARK_FRAME, VIZJA_PARK_GLASS.darkened(0.25), VIZJA_PARK_DARK)
		elif i in [20, 21, 23, 25, 26]:
			var return_bays: Array = {20: [-0.55, 1, 1], 21: [1, 2, 1], 23: [2, 1, 1],
					25: [1, 2, -0.45], 26: [1, 1, 2, 1, 1]}[i]
			var centres := kit_rhythm(0.36, width - 0.36, return_bays)
			kit_curtain(0.50, width - 0.50, _g + 4.54, _g + 24.38,
					width / centres.size(), 3.7, VIZJA_PARK_GLASS.darkened(0.18),
					VIZJA_PARK_DARK, VIZJA_PARK_FRAME)
			kit_face(0.10)
			for u: float in centres:
				kit_lesenes(u, u, _g + 4.05, _g + 24.34, 1, VIZJA_PARK_FRAME, 0.12)
		elif i in [3, 14, 15, 17, 19]:
			var bays := maxi(2, roundi(width / 3.4))
			kit_panes(_spread(0.40, width - 0.40, bays), upper,
					minf(1.67, width / bays - 0.25), 1.58, VIZJA_PARK_GLASS.darkened(0.24))


## The five pale ribbon rows and the smaller sixth row punched into the charcoal head.
func _vizja_park_banded_field(width: float, upper: Array) -> void:
	var centres := kit_rhythm(0.26, width - 0.26, VIZJA_PARK_RIBBONS)
	var step := centres[1] - centres[0]
	var left := centres[0] - step * 0.50
	var right := centres[-1] + step * 0.50
	kit_face(0.06)
	kit_wall(left - 0.38, right + 0.38, _g + 3.72, _g + 22.13, VIZJA_PARK_WALL)
	for y: float in upper.slice(0, 5):
		kit_ribbon(left, right, y, 1.99, step, VIZJA_PARK_FRAME, VIZJA_PARK_GLASS)
	kit_shade(left, right, _g + 22.06, 0.18, VIZJA_PARK_WALL)
	kit_face(0.0)
	kit_casements(centres, [upper[5]], 1.03, 0.60,
			VIZJA_PARK_FRAME, VIZJA_PARK_GLASS.darkened(0.14), Bars.NONE, false)
	_vizja_park_closed_glass(centres, step, 2.92)


## The classroom and concourse panes at street level stay dark beside the separate lit lobby.
func _vizja_park_closed_glass(centres: Array[float], width: float, height: float) -> void:
	for u: float in centres:
		kit_lesenes(u, u, _g + 0.23, _g + height + 0.30, 1, VIZJA_PARK_FRAME, width)
	kit_panes(centres, [_g + 0.34], width - 0.14, height - 0.13,
			VIZJA_PARK_GLASS.darkened(0.26), 0.062, false)


## The low Okopowa sign uses the shared glyphs, with each horizontal stroke merged into the mesh.
func _vizja_park_sign_wall() -> void:
	var at := Vector2(-3043.5, -1788.0)
	var along := Vector2(0.28, -0.96)
	kit_front(at - along * 5.0, at + along * 5.0)
	var foot: float = map.terrain_height(at.x, at.y)
	_lbox(5.0, 0.0, 5.0, 0.23, foot - 0.8, foot + 2.2,
			VIZJA_PARK_FRAME, M_STONE, VIZJA_PARK_DARK)
	_collide(_urect(0, 10, -0.23, 0.23))
	var word := "VIZJAPARK"
	var pixel_size := 0.165
	var pixels := -1
	for letter in word:
		pixels += _pow_glyph_w(letter) + 1
	var left := 5.0 - float(pixels) * pixel_size * 0.5
	for letter in word:
		var lit := {}
		for pixel: Vector2i in _pow_glyph(letter):
			lit[pixel] = true
		for pixel: Vector2i in lit:
			if lit.has(pixel - Vector2i(1, 0)):
				continue
			var end := pixel.x + 1
			while lit.has(Vector2i(end, pixel.y)):
				end += 1
			var y := foot + 0.54 + (PixelFont.BODY + 6 - pixel.y) * pixel_size
			_kquad(left + pixel.x * pixel_size, left + end * pixel_size, y,
					y + pixel_size, 0.255, VIZJA_PARK_SIGN, M_LAMP)
		left += (_pow_glyph_w(letter) + 1) * pixel_size


# --- Kamienica Karola Bagieńskiego (docs/landmarks/specs/bagienski.md) -------------------------

const BAGIENSKI_ORIGIN := Vector2(-1947.3, 646.3)
const BAGIENSKI_FRONT_END := Vector2(-1925.4, 638.1)
const BAGIENSKI_EAVE := 22.4
const BAGIENSKI_WALL := Color("#bfbdaf")
const BAGIENSKI_COURT := Color("#a99e8b")
const BAGIENSKI_ROOF := Color("#656565")
const BAGIENSKI_ACCENT := Color("#5d554c")
const BAGIENSKI_FRAME := Color("#eeeae0")
const BAGIENSKI_GLASS := Color("#606b70")


func _build_bagienski(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(BAGIENSKI_ORIGIN, BAGIENSKI_FRONT_END)

	# u follows Chmielna and negative v runs into the two courts.
	var outer := _lpoly([
		[0.0, 0.0], [23.38, 0.0], [24.05, -12.6], [24.72, -25.2], [25.35, -36.6],
		[25.80, -46.0], [26.02, -49.52], [17.39, -49.87], [17.36, -47.21],
		[19.56, -45.75], [18.86, -40.60], [20.77, -36.6], [6.02, -36.6],
		[7.62, -40.60], [8.61, -46.10], [11.04, -47.44], [11.07, -50.10],
		[1.62, -50.54], [1.46, -46.10], [1.18, -36.6], [0.89, -25.2], [0.42, -12.6],
	])
	var court := _lpoly([[5.10, -12.6], [18.40, -12.6], [20.45, -25.2], [4.30, -25.2]])
	var eave := _g + BAGIENSKI_EAVE
	for i in outer.size():
		var a := outer[i]
		var b := outer[(i + 1) % outer.size()]
		_wall(a, b, _g - 0.9, eave, _out(outer, a, b), BAGIENSKI_WALL if i == 0 else BAGIENSKI_COURT)
	for i in court.size():
		var a := court[i]
		var b := court[(i + 1) % court.size()]
		_wall(a, b, _g - 0.9, eave, -_out(court, a, b), BAGIENSKI_COURT)
	_collide(outer)
	_collide(court)

	# Eaves share the wall vertices. The long ridges follow the front and the crosswing.
	# The two end returns widen independently, preserving the opening of the rear court.
	var roofs := [
		[[[0.0, 0.0], [23.38, 0.0], [24.05, -12.6], [0.42, -12.6]],
			[[2.5, -6.1], [21.0, -6.1], [21.0, -6.4], [2.5, -6.4]], 25.0, BAGIENSKI_ROOF],
		[[[0.42, -12.6], [5.10, -12.6], [4.30, -25.2], [0.89, -25.2]],
			[[1.65, -13.9], [1.95, -13.9], [1.95, -24.0], [1.65, -24.0]], 24.7, BAGIENSKI_ROOF.lightened(0.05)],
		[[[18.40, -12.6], [24.05, -12.6], [24.72, -25.2], [20.45, -25.2]],
			[[22.75, -14.2], [23.05, -14.2], [23.05, -23.7], [22.75, -23.7]], 24.7, BAGIENSKI_ROOF],
		[[[0.89, -25.2], [24.72, -25.2], [25.35, -36.6], [1.18, -36.6]],
			[[1.35, -30.8], [24.6, -30.8], [24.6, -31.1], [1.35, -31.1]], 25.2, BAGIENSKI_ROOF.darkened(0.05)],
		[[[1.18, -36.6], [6.02, -36.6], [7.62, -40.60], [8.61, -46.10], [1.46, -46.10]],
			[[3.4, -37.5], [3.7, -37.5], [3.95, -40.60], [4.2, -45.0], [3.9, -45.0]], 25.0, BAGIENSKI_ROOF],
		[[[20.77, -36.6], [25.35, -36.6], [25.80, -46.0], [19.56, -45.75], [18.86, -40.60]],
			[[22.35, -37.5], [22.65, -37.5], [23.0, -44.7], [22.7, -44.7], [22.45, -40.60]], 24.7, BAGIENSKI_ROOF.lightened(0.04)],
		[[[1.46, -46.10], [8.61, -46.10], [11.04, -47.44], [11.07, -50.10], [1.62, -50.54]],
			[[3.0, -47.9], [7.5, -47.9], [9.1, -48.1], [9.1, -48.5], [3.0, -48.5]], 24.5, BAGIENSKI_ROOF],
		[[[19.56, -45.75], [25.80, -46.0], [26.02, -49.52], [17.39, -49.87], [17.36, -47.21]],
			[[20.4, -47.5], [24.05, -47.5], [24.05, -47.9], [19.4, -48.1], [19.6, -47.7]], 24.6, BAGIENSKI_ROOF.lightened(0.04)],
	]
	for roof: Array in roofs:
		_frustum(_lpoly(roof[0]), eave, _lpoly(roof[1]), _g + float(roof[2]), roof[3], roof[3])
	_bagienski_chmielna(outer[0], outer[1])
	_bagienski_yards(outer, court)


## The shallow portal, rusticated outer bays and three iron balcony stacks on Chmielna.
func _bagienski_chmielna(a: Vector2, b: Vector2) -> void:
	var width := kit_front(a, b)
	var g := _g
	var cols := kit_rhythm(0.55, width - 0.55, [0.90, 0.95, 1.10, 1.24, 1.10, 0.99, 0.97])
	var rows := [g + 5.10, g + 8.45, g + 11.80, g + 15.15]
	var base := BAGIENSKI_ACCENT.lightened(0.24)
	kit_face(0.04)
	kit_wall(0.03, width - 0.03, g - 0.55, g + 3.85, base)
	kit_shade(0.06, width - 0.06, g + 3.84, 0.20, BAGIENSKI_WALL)
	kit_face(0.0)
	kit_ledge(0.05, width - 0.05, g + 3.86, 0.17, base, 0.10)
	kit_cornice(0.53, width - 0.53, g + 18.35, BAGIENSKI_WALL.darkened(0.18), 0.24, 0.35)
	kit_shade(0.06, width - 0.06, g + 17.95, 0.24, BAGIENSKI_WALL)
	kit_ledge(0.05, width - 0.05, g + BAGIENSKI_EAVE - 0.21, 0.21, BAGIENSKI_WALL.darkened(0.13), 0.20)
	kit_shade(0.06, width - 0.06, g + BAGIENSKI_EAVE - 0.22, 0.24, BAGIENSKI_WALL)
	var groove := BAGIENSKI_WALL.lightened(0.14)
	for i in range(1, 24):
		var y := g + 4.04 + 0.55 * i
		kit_shade(0.1, (cols[1] + cols[2]) * 0.5, y, 0.09, groove)
		kit_shade((cols[4] + cols[5]) * 0.5, width - 0.1, y, 0.09, groove)

	kit_face(0.04)
	kit_night("flats_warm", BAGIENSKI_EAVE)
	kit_flat(6.0)
	var stone := BAGIENSKI_WALL.darkened(0.16)
	for i in cols.size():
		var u := cols[i]
		var balcony := i in [2, 3, 4]
		if balcony:
			kit_casement(u, rows[0], 2.30, 0.67, BAGIENSKI_FRAME, BAGIENSKI_GLASS, Bars.TEE)
		else:
			kit_tenement_window(u, rows[0], 2.20, 0.51, BAGIENSKI_FRAME, stone,
					Head.LINTEL, BAGIENSKI_GLASS, Bars.TEE)
		for y: float in rows.slice(1):
			kit_casement(u, y, 2.28 if balcony else 2.10, 0.62 if balcony else 0.49,
					BAGIENSKI_FRAME, BAGIENSKI_GLASS, Bars.TEE)
			if balcony:
				kit_balcony_run(u - 0.91, u + 0.91, y - 0.08, Rail.SCREEN, BAGIENSKI_ACCENT,
						stone, 0.76, BAGIENSKI_WALL)
		kit_casement(u, g + 19.27, 1.53, 0.48, BAGIENSKI_FRAME, BAGIENSKI_GLASS, Bars.MULLION)

	kit_night("public_dark")
	kit_flat(0.0)
	kit_face(0.09)
	for i: int in [0, 1, 5]:
		kit_shopfront(cols[i], g + 0.16, g + 2.80, 0.86, BAGIENSKI_ACCENT,
				BAGIENSKI_GLASS.darkened(0.21), base)
	kit_casements([cols[2], cols[4], cols[6]], [g + 0.72], 2.25, 0.50,
			BAGIENSKI_ACCENT, BAGIENSKI_GLASS.darkened(0.22), Bars.MULLION)
	var gate := cols[3]
	kit_gateway(gate, g + 0.04, 3.37, 1.30, base, false)
	# A strip of glass visible at the inside edge of the dark entrance.
	kit_face(0.075)
	kit_lobby(gate + 0.48, gate + 0.94, 2.66, Color("#937654"))


## The exposed west return, the closed court, and the rooms in the rear wings.
func _bagienski_yards(outer: PackedVector2Array, court: PackedVector2Array) -> void:
	var a := outer[20]
	var b := outer[0]
	var width := kit_front_out(a, b, _out(outer, a, b))
	kit_face(0.05)
	kit_night("flats_warm", BAGIENSKI_EAVE)
	kit_flat(5.5)
	var west := kit_rhythm(0.42, width - 0.42, [-0.35, 1, 1.12, 1, 0.86, 1, 1.12, 1, -0.35])
	kit_casements(west, [_g + 8.50, _g + 11.85, _g + 15.20], 1.90, 0.50,
			BAGIENSKI_FRAME, BAGIENSKI_GLASS, Bars.MULLION)
	kit_casements(west, [_g + 19.25], 1.48, 0.44, BAGIENSKI_FRAME, BAGIENSKI_GLASS, Bars.MULLION)

	var rows := [_g + 5.38, _g + 8.64, _g + 11.92, _g + 15.20, _g + 18.63]
	for i in court.size():
		a = court[i]
		b = court[(i + 1) % court.size()]
		width = kit_front_out(a, b, -_out(court, a, b))
		kit_night("flats_warm", BAGIENSKI_EAVE)
		kit_flat(5.0)
		var stairs := i in [1, 3]
		kit_panes(_spread(0.8, width - (3.4 if stairs else 0.8), 4 if stairs else 5),
				rows, 1.08, 1.63, BAGIENSKI_GLASS)
		if stairs:
			kit_night("glass_lantern")
			kit_stair_strip(width - 1.45, _g + 4.92, _g + 20.86, 0.32,
					BAGIENSKI_FRAME, Color("#988366"), 3.20)
	for edge: int in [9, 10, 11, 12, 13, 14]:
		a = outer[edge]
		b = outer[edge + 1]
		width = kit_front_out(a, b, _out(outer, a, b))
		kit_night("flats_warm", BAGIENSKI_EAVE)
		kit_flat(5.0)
		kit_panes(_spread(0.55, width - 0.55, maxi(1, roundi(width / 3.25))),
				rows, 0.98, 1.62, BAGIENSKI_GLASS)
# --- Żelazna 41 and Sienna 82 (docs/landmarks/specs/pod_strzelcem.md, instytut_pileckiego.md) ---

const SIENNA_LANDMARK_ORIGIN := Vector2(-2119.0, 417.9)
const SIENNA_LANDMARK_AXIS := Vector2(0.935, -0.3546)
# The unnamed OSM workshop behind Sienna 82 also has its own LoD2 run.
const PILECKI_GARAGE_OUTLINE := [-2112.5, 379.8, -2108.0, 391.3, -2118.2, 395.2,
	-2116.9, 398.5, -2125.5, 401.9, -2131.2, 387.0, -2129.9, 386.5]
const STRZELEC_WALL := Color("#c2b39e")
const STRZELEC_UPPER := Color("#ded6c6")
const STRZELEC_ROOF := Color("#827d79")
const STRZELEC_TRIM := Color("#655448")
const STRZELEC_FRAME := Color("#efede3")
const STRZELEC_GLASS := Color("#657178")
const STRZELEC_BRONZE := Color("#536d5c")
const STRZELEC_SIENNA := [1, 1, 1.35, 1, 1.35, 1, 1, -0.60]
const STRZELEC_ZELAZNA := [-0.60, 1, 1.1, 1.25, 1, 1, 1.25, 1, 1, 1, 1.25]
const PILECKI_WALL := Color("#cecac0")
const PILECKI_ROOF := Color("#885b57")
const PILECKI_MEMBRANE := Color("#4c4b50")
const PILECKI_ZINC := Color("#b9bec0")
const PILECKI_TRIM := Color("#7f7569")
const PILECKI_FRAME := Color("#f2f0e9")
const PILECKI_GLASS := Color("#697780")
const PILECKI_SIENNA := [-0.65, 1, 1, 1, 1.15, 1.15, 1, 1, 1, 1, 1, -0.75]


## Both map paths have the named outlines. Include the workshop so its roof and shell are replaced.
func _find_sienna_landmarks() -> void:
	var strzelec := _landmark("Kamienica \"Pod Strzelcem\"")
	if strzelec.size() >= 3:
		_add_site("pod_strzelcem", [strzelec])
		sites[-1]["replaces_photo_front"] = "b1493"
	var institute := _landmark("Instytut Pileckiego")
	if institute.size() >= 3:
		_add_site("instytut_pileckiego", [institute, _pts(PILECKI_GARAGE_OUTLINE)])
		sites[-1]["replaces_photo_front"] = "b12865"


## The six-storey street body carries two residential setbacks around the folded corner.
func _build_pod_strzelcem(site: Dictionary) -> void:
	var body := kit_ccw(site["zone"][0])
	_g = _ground_under(body)
	_mode = M_STONE
	kit_front(SIENNA_LANDMARK_ORIGIN, SIENNA_LANDMARK_ORIGIN + SIENNA_LANDMARK_AXIS)
	var foot := kit_ccw(_lpoly([[0.0, 0.0], [20.4, 0.0], [24.9, -4.6], [27.9, -8.3],
		[29.6, -8.3], [29.56, -33.39], [19.59, -33.32], [19.72, -20.97],
		[8.80, -20.94], [8.84, -17.39], [-0.4, -17.26]]))
	var middle := kit_ccw(_lpoly([[-0.07, -3.15], [21.4, -2.8], [21.8, -1.45],
		[23.6, -1.45], [25.3, -4.0], [25.4, -6.0], [27.1, -7.2], [27.0, -28.3],
		[19.64, -28.3], [19.72, -20.97], [8.80, -20.94], [8.84, -17.39],
		[-0.4, -17.26]]))
	var crown := kit_ccw(_lpoly([[-0.12, -4.7], [21.6, -4.7], [22.3, -3.25],
		[24.1, -4.65], [24.8, -7.1], [24.85, -28.3], [19.64, -28.3],
		[19.72, -20.97], [8.80, -20.94], [8.84, -17.39], [-0.4, -17.26]]))
	_prism(foot, _g - 0.9, _g + 3.8, STRZELEC_WALL.darkened(0.12), Color.TRANSPARENT)
	_soffit(body, _g + 3.8, STRZELEC_WALL.darkened(0.16))
	_prism(body, _g + 3.8, _g + 22.5, STRZELEC_WALL, STRZELEC_ROOF.darkened(0.13))
	_prism(middle, _g + 22.5, _g + 28.8, STRZELEC_UPPER, STRZELEC_ROOF)
	_prism(crown, _g + 28.8, _g + 33.0, STRZELEC_UPPER, STRZELEC_ROOF.lightened(0.10))
	var coping := STRZELEC_UPPER.lightened(0.30)
	_parapet(crown, _g + 33.0, 0.55, coping)
	_strip(_ring_out(crown, -0.32), crown, _g + 33.55, coping)
	_lbox(9.95, -13.85, 3.1, 3.45, _g + 33.0, _g + 34.7,
			STRZELEC_UPPER, M_STONE, STRZELEC_ROOF.lightened(0.16))
	_lbox(17.25, -14.0, 2.0, 2.45, _g + 33.0, _g + 33.9, STRZELEC_ROOF.darkened(0.22))
	_lbox(21.4, -8.7, 0.85, 1.1, _g + 33.0, _g + 33.65, STRZELEC_ROOF.darkened(0.22))
	_lbox(21.95, -21.15, 0.95, 0.7, _g + 33.0, _g + 33.8, STRZELEC_ROOF)
	_lbox(22.45, -25.85, 0.7, 0.75, _g + 33.0, _g + 33.55, STRZELEC_ROOF.darkened(0.17))
	_collide(foot)
	# The signed shell owns the roof and tap cells. Proud trim may cross a cell into the garage.
	var pick_id := _id
	var no_roof := _no_roof
	_id = 0
	_no_roof = true
	_strzelec_archer()
	_strzelec_facades(site["zone"][0], middle, crown)
	_no_roof = no_roof
	_id = pick_id


## The green bronze archer sits behind the coping, with the bow visible from both streets.
func _strzelec_archer() -> void:
	var y := _g + 33.0
	var at := _w(23.0, -5.20)
	_lbox(23.0, -5.20, 0.43, 0.36, y, y + 0.35, STRZELEC_BRONZE)
	_kp_figure(23.0, -5.20, y + 0.35, 1.65, STRZELEC_BRONZE)
	var aim := Vector3(_a.x, 0.0, _a.y)
	var shoulder := Vector3(at.x, y + 1.50, at.y)
	var grip := shoulder + aim * 0.82
	_beam(shoulder, grip, 0.15, STRZELEC_BRONZE, false)
	var bow := [
		grip - aim * 0.20 + Vector3.UP * 0.57,
		grip + aim * 0.07 + Vector3.UP * 0.32,
		grip + aim * 0.12,
		grip + aim * 0.06 - Vector3.UP * 0.31,
		grip - aim * 0.20 - Vector3.UP * 0.54,
	]
	for i in range(bow.size() - 1):
		_beam(bow[i], bow[i + 1], 0.075, STRZELEC_BRONZE, false)


func _strzelec_facades(body: PackedVector2Array, middle: PackedVector2Array, crown: PackedVector2Array) -> void:
	# Capture every segment in the signed plan frame before the kit turns to the first elevation.
	var sienna_foot := _w(20.4, 0.0)
	var zelazna_foot_a := _w(29.6, -8.3)
	var zelazna_foot_b := _w(29.56, -33.39)
	var upper_streets := [
		[_w(-0.07, -3.15), _w(21.4, -2.8), [1.3, 1, 1, 1.25, 1, 1], 22.5, 2, [1, 3]],
		[_w(27.1, -7.2), _w(27.0, -28.3), [1, 1, 1.25, 1, 1, 1.25, 1, 1], 22.5, 2, [2, 5]],
		[_w(-0.12, -4.7), _w(21.6, -4.7), [1, 1, 1.25, 1, 1, 1], 28.8, 1, [2]],
		[_w(24.8, -7.1), _w(24.85, -28.3), [1, 1, 1.25, 1, 1, 1.25, 1], 28.8, 1, [5]],
	]
	var corner_stairs := [
		[body[11], body[10], [5.4, 8.8, 12.2, 15.6, 19.0]],
		[_w(21.8, -1.45), _w(23.6, -1.45), [23.0, 26.1]],
		[_w(22.3, -3.25), _w(24.1, -4.65), [29.5]],
	]
	_strzelec_street(body[1], body[0], STRZELEC_SIENNA, [2, 4], [2], 14)
	_strzelec_street(body[8], body[7], STRZELEC_ZELAZNA, [2, 5, 9], [2, 5, 9], 20)
	_strzelec_shops(body[1], sienna_foot, [1, 1, 1.2, 1.2, 1, 1], 4)
	_strzelec_shops(zelazna_foot_a, zelazna_foot_b, [-0.5, 1, 1, 1.25, 1, 1, 1.1], -1)
	for street: Array in upper_streets:
		_strzelec_terrace(street[0], street[1], street[2], street[3], street[4], street[5])
	for stair: Array in corner_stairs:
		var width := kit_front(stair[0], stair[1])
		kit_night("glass_lantern")
		for landing: float in stair[2]:
			kit_stair_strip(width * 0.52, _g + landing, _g + landing + 1.36, 0.23,
					STRZELEC_FRAME.darkened(0.22), Color("#77786c"), 1.36)
	# Windows on the three return faces. The adjoining west party wall stays blind at the join.
	for i in [2, 3, 4, 5]:
		var a: Vector2 = body[i]
		var b: Vector2 = body[i + 1]
		var width := kit_front_out(a, b, _out(body, a, b))
		kit_night("flats_warm", 22.5)
		kit_flat(4.5)
		kit_panes(_spread(0.5, width - 0.5, maxi(1, roundi(width / 3.1))),
				[_g + 5.9, _g + 9.35, _g + 12.8, _g + 16.25], 0.95, 1.65, STRZELEC_GLASS)
	_strzelec_upper_court(middle, 22.5, [_g + 23.4, _g + 26.35])
	_strzelec_upper_court(crown, 28.8, [_g + 29.6])


func _strzelec_street(a: Vector2, b: Vector2, rhythm: Array, wide_bays: Array,
		balcony_bays: Array, slots: int) -> void:
	var width := kit_front(a, b)
	kit_night("flats_warm", 22.5)
	kit_flat(4.5)
	var bays := kit_rhythm(0.52, width - 0.52, rhythm)
	var rows := [_g + 5.6, _g + 9.08, _g + 12.56, _g + 16.04]
	for i in bays.size():
		var u := bays[i]
		var hw := 0.79 if i in wide_bays else 0.58
		kit_casements([u], rows, 1.98, hw, STRZELEC_FRAME, STRZELEC_GLASS, Bars.MULLION)
		if i in balcony_bays:
			for y: float in rows.slice(1):
				kit_balcony_run(u - 0.95, u + 0.95, y - 0.24, Rail.SCREEN, STRZELEC_TRIM,
						STRZELEC_WALL.lightened(0.16), 0.73, STRZELEC_WALL)
	var paired_slots := []
	for i in range(0, slots, 2):
		paired_slots.append_array([1.0, 1.0, -0.24])
	kit_panes(kit_rhythm(0.55, width - 0.55, paired_slots), [_g + 20.24],
			0.52, 1.44, STRZELEC_GLASS.darkened(0.18), 0.07)
	kit_shade(0.12, width - 0.12, _g + 22.38, 0.5, STRZELEC_WALL)


func _strzelec_shops(a: Vector2, b: Vector2, rhythm: Array, entry: int) -> void:
	var width := kit_front(a, b)
	kit_night("industrial")  # A scatter of after-hours shop lights below the occupied flats.
	var bays := kit_rhythm(0.6, width - 0.6, rhythm)
	for i in bays.size():
		var u := bays[i]
		if i == entry:
			kit_gateway(u, _g + 0.08, 2.7, 0.95, STRZELEC_TRIM, false)
			kit_lobby(u - 0.83, u + 0.83, 2.54, Color("#a39577"))
		else:
			kit_shopfront(u, _g + 0.18, _g + 2.65, 1.23, STRZELEC_TRIM,
					STRZELEC_GLASS.darkened(0.17), STRZELEC_TRIM.darkened(0.25))
	kit_shade(0.1, width - 0.1, _g + 3.78, 0.28, STRZELEC_WALL)


func _strzelec_terrace(a: Vector2, b: Vector2, rhythm: Array, base: float, levels: int, loggia_bays: Array) -> void:
	var width := kit_front(a, b)
	kit_night("flats_warm", base + 3.2 * levels)
	kit_flat(4.5)
	var bays := kit_rhythm(0.55, width - 0.55, rhythm)
	for i in bays.size():
		for floor_i in levels:
			var y := _g + base + floor_i * 3.05
			if floor_i == 0 and i in loggia_bays:
				kit_loggia(bays[i], y + 0.12, 2.50, 1.07, Rail.SCREEN, STRZELEC_TRIM,
						STRZELEC_UPPER, STRZELEC_GLASS)
			else:
				kit_casement(bays[i], y + 0.75, 1.87, 0.74, STRZELEC_FRAME, STRZELEC_GLASS,
						Bars.MULLION)


func _strzelec_upper_court(ring: PackedVector2Array, base: float, rows: Array) -> void:
	var yard := Vector2(-2130.0, 385.0)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		if a.distance_to(b) < 3.3 or out.dot((yard - (a + b) * 0.5).normalized()) < 0.58:
			continue
		var width := kit_front_out(a, b, out)
		kit_night("flats_warm", base + 3.2 * rows.size())
		kit_flat(4.5)
		kit_panes(_spread(0.55, width - 0.55, maxi(1, roundi(width / 3.4))),
				rows, 0.95, 1.48, STRZELEC_GLASS)


## The six-storey Sienna range occupies the street edge. Its garage hugs the east side of the yard.
func _build_instytut_pileckiego(site: Dictionary) -> void:
	_mode = M_STONE
	kit_front(SIENNA_LANDMARK_ORIGIN, SIENNA_LANDMARK_ORIGIN + SIENNA_LANDMARK_AXIS)
	var slab := kit_ccw(_lpoly([[0.0, 0.0], [-28.45, 0.0], [-28.45, -0.9],
		[-28.6, -1.1], [-28.72, -16.0], [-0.40, -17.26]]))
	var garage := kit_ccw(site["zone"][1])
	var link := _lrect(Rect2(-2.4, -18.1, 4.65, 2.1))
	_g = _ground_under(slab)
	# Keep the signed shell and apply the cream wash only to the wall facing Sienna.
	var run := 0.0
	for i in slab.size():
		var a := slab[i]
		var b := slab[(i + 1) % slab.size()]
		var out := _out(slab, a, b)
		if out.dot(_b) > 0.95 and a.distance_to(b) > 20.0:
			kit_flood(FLOOD_CREAM)
			_wall(a, b, _g - 0.9, _g + 1.12, out, PILECKI_TRIM, run)
			_wall(a, b, _g + 1.12, _g + 22.2, out, PILECKI_WALL, run)
		else:
			_wall(a, b, _g - 0.9, _g + 22.2, out, PILECKI_WALL, run)
		_flood = false
		run += a.distance_to(b)
	_cap(slab, _g + 22.2, PILECKI_ROOF)
	_parapet(slab, _g + 22.2, 0.38, PILECKI_WALL.darkened(0.10))
	_prism(garage, _g - 0.9, _g + 6.5, PILECKI_WALL.darkened(0.17), PILECKI_MEMBRANE)
	_prism(link, _g - 0.9, _g + 5.3, PILECKI_WALL.darkened(0.17), PILECKI_MEMBRANE)
	_lbox(2.7, -23.0, 1.45, 1.5, _g + 6.5, _g + 7.25, PILECKI_MEMBRANE.lightened(0.18))
	_cap(_lrect(Rect2(-24.4, -14.7, 20.6, 7.5)), _g + 22.25, PILECKI_MEMBRANE)
	_cap(_lrect(Rect2(-27.8, -2.05, 27.0, 1.4)), _g + 22.25, PILECKI_MEMBRANE)
	_lbox(-14.15, -8.05, 6.5, 1.1, _g + 22.2, _g + 24.0, PILECKI_ZINC)
	_lbox(-9.7, -4.95, 0.7, 2.0, _g + 22.2, _g + 23.2, PILECKI_ZINC)
	_lbox(-12.3, -5.1, 0.7, 1.95, _g + 22.2, _g + 23.1, PILECKI_ZINC)
	_lbox(-5.6, -8.45, 1.4, 4.45, _g + 22.2, _g + 23.55, PILECKI_ZINC)
	_lbox(-23.35, -9.65, 1.1, 0.85, _g + 22.2, _g + 23.0, PILECKI_ZINC)
	_lbox(-19.1, -11.65, 0.5, 0.95, _g + 22.2, _g + 22.9, PILECKI_ZINC)
	_lbox(-17.45, -11.65, 0.5, 0.95, _g + 22.2, _g + 22.9, PILECKI_ZINC)
	_collide(slab)
	_collide(garage)
	_collide(link)
	# Keep the canopy and glazing out of the roof and picking grids.
	var pick_id := _id
	var no_roof := _no_roof
	_id = 0
	_no_roof = true
	_pilecki_facades()
	_no_roof = no_roof
	_id = pick_id


func _pilecki_facades() -> void:
	var street_west := _w(-28.45, 0.0)
	var street_east := _w(0.0, 0.0)
	var drive_south := _w(-28.6, -1.1)
	var drive_north := _w(-28.72, -16.0)
	var court_east := _w(-0.40, -17.26)
	var garage_door_a := Vector2(-2131.2, 387.0)
	var garage_door_b := Vector2(-2125.5, 401.9)
	_pilecki_sienna(street_west, street_east)
	var drive := kit_front(drive_north, drive_south)
	kit_night("public_dark", 22.2)
	var drive_bays := kit_rhythm(0.65, drive - 0.55, [-2.9, 0.9, 1, 1, 1])
	kit_casements(drive_bays, [_g + 5.03], 1.84, 0.54, PILECKI_FRAME, PILECKI_GLASS,
			Bars.MULLION)
	kit_panes(drive_bays, [_g + 8.48, _g + 11.93, _g + 15.38, _g + 19.6],
			1.12, 1.72, PILECKI_GLASS, 0.075)
	var court := kit_front(court_east, drive_north)
	kit_night("public_dark", 22.2)
	kit_panes(_spread(2.25, court - 2.25, 10),
			[_g + 5.03, _g + 8.48, _g + 11.93, _g + 15.38], 1.03, 1.83, PILECKI_GLASS, 0.075)
	kit_panes(_spread(2.25, court - 2.25, 10), [_g + 19.6], 1.02, 1.0, PILECKI_GLASS, 0.075)
	for u: float in [0.88, court - 0.88]:
		kit_stair_strip(u, _g + 1.1, _g + 20.7, 0.43, PILECKI_FRAME, PILECKI_GLASS,
				3.5)
	var workshop := kit_front(garage_door_a, garage_door_b)
	for u: float in kit_rhythm(4.0, workshop - 3.4, [1, 1.25]):
		kit_gateway(u, _g + 0.07, 2.64, 1.35, PILECKI_TRIM, false)


func _pilecki_sienna(a: Vector2, b: Vector2) -> void:
	var width := kit_front(a, b)
	kit_night("public_dark", 22.2)
	var bays := kit_rhythm(0.48, width - 0.48, PILECKI_SIENNA)
	kit_casements(bays, [_g + 5.03, _g + 8.48, _g + 11.93, _g + 15.38],
			1.84, 0.58, PILECKI_FRAME, PILECKI_GLASS, Bars.MULLION)
	kit_casements(bays, [_g + 19.6], 1.06, 0.59, PILECKI_FRAME, PILECKI_GLASS,
			Bars.NONE, false)
	kit_night("industrial")  # The side units thin out while the main entrance stays lit.
	for i in [0, 2, 6, 8, 9]:
		kit_shopfront(bays[i], _g + 0.22, _g + 2.88, 0.94, PILECKI_TRIM,
				PILECKI_GLASS.darkened(0.21), PILECKI_TRIM.darkened(0.15))
	var entry := (bays[4] + bays[5]) * 0.5
	kit_gateway(entry, _g + 0.07, 3.16, 1.74, PILECKI_TRIM, false)
	kit_lobby(entry - 1.59, entry + 1.59, 2.98, Color("#b5a88b"))
	kit_canopy(entry, _g + 4.08, 1.94, 0.88, PILECKI_TRIM, PILECKI_WALL)
	_kquad(entry - 0.62, entry + 0.62, _g + 4.47, _g + 4.68, 0.045, PILECKI_TRIM)


# --- Moxy Warsaw City and ibis Styles Warszawa City (docs/landmarks/specs/) -----------------

const MOXY_CITY_WALL := Color("#4b5055")
const MOXY_CITY_ROOF := Color("#42464c")
const MOXY_CITY_COPPER := Color("#bf7654")
const MOXY_CITY_FRAME := Color("#242a31")
const MOXY_CITY_GLASS := Color("#5e7986")
const MOXY_CITY_CORNER_GLASS := Color("#708b96")
const MOXY_CITY_SIGN := Color("#fa5bb6")
const MOXY_CITY_TOWAROWA := [2.15, 1, 1, 1, 0.95, 1, 1, 1, 1, 1, 1, 1,
	1, 1, 1, 1, 1, 1, 1, 1, 1, 0.9]
const IBIS_CITY_WALL := Color("#3b4653")
const IBIS_CITY_PARTY_WALL := Color("#aaa9a2")
const IBIS_CITY_ROOF := Color("#525963")
const IBIS_CITY_TERRACE := Color("#777a7d")
const IBIS_CITY_GLASS := Color("#64818a")
const IBIS_CITY_FRAME := Color("#222b34")
const IBIS_CITY_LIME := Color("#70833c")
const IBIS_CITY_SIGN := Color("#fff3dc")
const IBIS_CITY_WALICOW := [0.8, 2, 2, 2, 2, 2, 2, 2, 2, -1.5]
const IBIS_CITY_GRZYBOWSKA := [0.7, 2, 2, 2, 2, 2, 2, -1.2]


## Both maps carry the named outlines. The old office and warehouses behind Moxy
## and the apartments adjoining ibis have their centres outside the hotel zones.
func _find_wola_city_hotels() -> void:
	_add_site("moxy_city", [_landmark("Moxy Warsaw City")])
	_add_site("ibis_styles_city", [_landmark("Ibis Styles Warszawa City")])


func _build_moxy_city(site: Dictionary) -> void:
	var body: PackedVector2Array = site["zone"][0]
	_g = _ground_under(body)
	_mode = M_STONE
	# Recess the ground floor along Towarowa and keep the service-side steps.
	var base := body.duplicate()
	var street_corner := Vector2(-2869.7, -73.4)
	var inward := Vector2(0.9474, -0.3200)
	for i in base.size():
		if absf((base[i] - street_corner).dot(inward)) < 0.15:
			base[i] += inward * 0.55
	var lobby_top := _g + 4.3
	var deck := _g + 26.9
	_prism(base, _g - 0.8, lobby_top, MOXY_CITY_WALL.darkened(0.22), Color.TRANSPARENT)
	_prism(body, lobby_top, deck, MOXY_CITY_WALL, MOXY_CITY_ROOF)
	_soffit(body, lobby_top, MOXY_CITY_WALL.darkened(0.22))
	_parapet(body, deck, 0.5, MOXY_CITY_WALL)
	_collide(base)
	_moxy_city_fronts(body, base)


func _moxy_city_fronts(body: PackedVector2Array, base: PackedVector2Array) -> void:
	var rows: Array[float] = []
	for row in 7:
		rows.append(_g + 5.03 + 3.12 * row)

	var width := kit_front(body[0], body[18])
	# The mapped break in the otherwise straight Towarowa wall is 5 cm proud.
	kit_face(0.07)
	kit_night("hotel_grid", 27.4)
	var bays := kit_rhythm(0.25, width - 0.45, MOXY_CITY_TOWAROWA)
	kit_casements(bays.slice(1), rows, 1.72, 0.81, MOXY_CITY_FRAME, MOXY_CITY_GLASS, Bars.NONE, false)
	var corner_pier := (bays[0] + bays[1]) * 0.5 + 0.34
	for y: float in rows:
		kit_ribbon(0.18, corner_pier - 0.36, y - 0.2, 1.95, 1.15, MOXY_CITY_FRAME, MOXY_CITY_CORNER_GLASS)
	for i in range(0, bays.size() - 1, 2):
		var pier := corner_pier if i == 0 else (bays[i] + bays[i + 1]) * 0.5
		kit_lesenes(pier, pier, _g + 4.4, _g + 26.64, 1, MOXY_CITY_COPPER, 0.46)
	_moxy_city_belts(width, 27.0)

	width = kit_front_out(body[0], body[1], _out(body, body[0], body[1]))
	kit_night("hotel_grid", 27.4)
	# The kit frame reads east to west here, with the wrap at its far end.
	bays = kit_rhythm(0.45, width - 0.12, [0.65, -1.15, 0.65, -1.15, 2.4])
	kit_casements(bays.slice(0, 2), rows, 1.66, 0.44, MOXY_CITY_FRAME, MOXY_CITY_GLASS, Bars.NONE, false)
	for y: float in rows:
		kit_ribbon(width - 6.0, width - 0.16, y - 0.2, 1.95, 1.2, MOXY_CITY_FRAME, MOXY_CITY_CORNER_GLASS)
	for pier: float in [(bays[0] + bays[1]) * 0.5, width - 6.42]:
		kit_lesenes(pier, pier, _g + 4.4, _g + 26.64, 1, MOXY_CITY_COPPER, 0.42)
	_moxy_city_belts(width, 0.14)
	_wola_hotel_sign("MOKSI", width - 3.9, _g + 25.48, 0.15, MOXY_CITY_SIGN)
	width = kit_front_out(base[0], base[1], _out(base, base[0], base[1]))
	_wola_hotel_lobby(width - 8.0, width - 0.43, 4, 3.44)
	kit_shade(width - 8.0, width - 0.43, _g + 4.14, 0.32, MOXY_CITY_WALL)

	width = kit_front_out(body[17], body[18], _out(body, body[17], body[18]))
	kit_night("hotel_grid", 27.4)
	bays = kit_rhythm(0.6, width - 0.55, [-3.5, 0.75, -0.85])
	kit_casements(bays, rows.slice(0, 6), 1.55, 0.44, MOXY_CITY_FRAME, MOXY_CITY_GLASS, Bars.NONE, false)
	_kquad(0.12, width - 0.12, _g + 4.45, _g + 4.82, 0.04, MOXY_CITY_COPPER)
	_kquad(0.12, width - 0.12, _g + 26.75, _g + 27.22, 0.04, MOXY_CITY_COPPER)
	_wola_hotel_sign("MOKSI", width * 0.5, _g + 25.34, 0.175, MOXY_CITY_SIGN)

	for edge: int in [2, 4, 6, 8, 10, 12, 14, 16]:
		var a := body[edge]
		var b := body[edge + 1]
		width = kit_front_out(a, b, _out(body, a, b))
		kit_night("hotel_grid", 27.4)
		kit_panes(_spread(0.25, width - 0.25, maxi(1, floori(width / 2.7))),
				rows, 1.36, 1.58, MOXY_CITY_GLASS.darkened(0.16))

	width = kit_front(base[0], base[18])
	kit_face(0.06)
	_wola_hotel_lobby(0.55, 22.3, 8, 3.49)
	kit_night("retail_podium")
	var shops := kit_rhythm(23.6, width - 2.1, [2, 1, 2, 2, -1, 2, 1])
	for i in shops.size():
		var half := 1.55 if i in [1, 5] else 3.25
		kit_shopfront(shops[i], _g + 0.15, _g + 3.02, half, MOXY_CITY_FRAME,
				MOXY_CITY_GLASS.darkened(0.13), MOXY_CITY_FRAME)
	kit_shade(0.3, width - 0.3, _g + 4.19, 0.36, MOXY_CITY_WALL)
	kit_face(0.73)  # The letter faces sit outboard of the recessed doors.
	_wola_hotel_sign("MOKSI", 18.2, _g + 3.72, 0.16, MOXY_CITY_SIGN)


## Copper cladding bands, with the upper one turning the roof edge.
func _moxy_city_belts(width: float, base_start: float) -> void:
	_kquad(base_start, width - 0.08, _g + 4.36, _g + 4.70, _face + 0.06, MOXY_CITY_COPPER)
	for y: float in [10.76, 17.0, 23.24]:
		_kquad(0.07, width - 0.07, _g + y - 0.56, _g + y, _face + 0.06, MOXY_CITY_COPPER)
	_kquad(0.07, width - 0.07, _g + 26.62, _g + 27.31, _face + 0.06, MOXY_CITY_COPPER)


func _build_ibis_styles_city(site: Dictionary) -> void:
	var base: PackedVector2Array = site["zone"][0]
	_g = _ground_under(base)
	_mode = M_STONE
	kit_front(Vector2(-2181.7, -75.7), Vector2(-2170.6, -36.7))
	var podium := _lpoly([[-3.2, -5.8], [-3.2, -27.52], [39.6, -27.72],
		[40.55, 0.0], [6.0, 0.0], [6.0, -5.8]])
	var shoulder := _lpoly([[-3.2, -5.8], [-3.2, -27.52], [32.7, -27.69],
		[32.7, -20.8], [40.32, -20.8], [40.55, 0.0], [6.0, 0.0], [6.0, -5.8]])
	var shaft := _lpoly([[-3.2, -5.8], [-3.2, -27.52], [32.7, -27.69], [32.7, -5.8]])
	_ibis_city_tier(base, -0.8, 4.3)
	_ibis_city_tier(podium, 4.3, 13.2)
	_ibis_city_tier(shoulder, 13.2, 22.6)
	_prism(shaft, _g + 22.6, _g + 42.6, IBIS_CITY_WALL, IBIS_CITY_ROOF)
	# The Grzybowska end projects over the short entrance notch.
	var overhang := _lpoly([[-3.2, -5.8], [-3.2, -9.55], [0.0, -9.24], [0.0, -5.8]])
	_soffit(overhang, _g + 4.3, IBIS_CITY_WALL.darkened(0.15))
	_collide(base)

	var deck := _g + 42.6
	var rim := _ring_out(shaft, -0.30)
	_ring_slab(rim, deck, deck + 0.45, 0.30, IBIS_CITY_WALL)
	_parapet(rim, deck, 0.45, IBIS_CITY_WALL)
	var screen := _lrect(Rect2(0.35, -24.35, 29.0, 14.3))
	_ring_slab(screen, deck, deck + 3.2, 0.35, IBIS_CITY_WALL)
	_parapet(screen, deck, 3.2, IBIS_CITY_WALL)
	var metal := Color("#92999d")
	_lbox(37.8, -10.8, 1.25, 3.35, _g + 22.6, _g + 24.2, metal)
	_lbox(38.1, -16.0, 1.00, 1.20, _g + 22.6, _g + 23.6, metal)
	for u: float in [3.5, 12.8]:
		var duct := _lpoly([[u, -11.9], [u + 2.4, -11.9], [u + 2.4, -16.2],
			[u + 5.1, -16.2], [u + 5.1, -18.1], [u, -18.1]])
		_prism(duct, deck, deck + 1.4, metal, metal.lightened(0.12))
	var south_duct := _lpoly([[24.7, -12.1], [28.5, -12.1], [28.5, -23.3],
		[23.9, -23.3], [23.9, -21.2], [26.6, -21.2], [26.6, -14.1], [24.7, -14.1]])
	_prism(south_duct, deck, deck + 1.55, metal, metal.lightened(0.12))
	for u: float in [9.2, 19.0]:
		_lbox(u, -21.7, 3.35, 1.25, deck, deck + 1.05, metal, M_STONE, IBIS_CITY_WALL)
	_ibis_city_fronts(base, podium, shoulder, shaft)


func _ibis_city_fronts(base: PackedVector2Array, podium: PackedVector2Array,
		shoulder: PackedVector2Array, shaft: PackedVector2Array) -> void:
	var width := kit_front(shaft[2], shaft[1])
	_ibis_city_street_glass(width, IBIS_CITY_WALICOW)
	width = kit_front(shaft[1], shaft[0])
	_ibis_city_street_glass(width, IBIS_CITY_GRZYBOWSKA)

	width = kit_front(shaft[0], shaft[3])
	kit_night("hotel_grid", 42.6)
	kit_curtain(1.1, width - 1.1, _g + 22.67, _g + 41.85, 4.8, 3.18,
			IBIS_CITY_GLASS.darkened(0.08), IBIS_CITY_WALL, IBIS_CITY_FRAME)
	width = kit_front(shaft[3], shaft[2])
	kit_night("hotel_grid", 42.6)
	var upper: Array[float] = []
	for row in 6:
		upper.append(_g + 23.62 + 3.15 * row)
	kit_panes(_spread(1.1, width - 1.1, 5), upper, 3.63, 2.14, IBIS_CITY_GLASS.darkened(0.12))

	width = kit_front(shoulder[6], shoulder[5])
	kit_night("hotel_grid", 22.6)
	var lower := [_g + 5.25, _g + 8.28, _g + 11.26, _g + 14.25, _g + 17.24, _g + 20.2]
	kit_panes(_spread(1.1, width - 1.1, 6), lower, 4.4, 2.02, IBIS_CITY_GLASS.darkened(0.21))
	width = kit_front(shoulder[7], shoulder[6])
	kit_night("hotel_grid", 22.6)
	kit_panes(kit_rhythm(0.6, width - 0.6, [1, 1]), lower, 1.78, 1.98, IBIS_CITY_GLASS.darkened(0.18))
	width = kit_front(shoulder[4], shoulder[3])
	kit_night("hotel_grid", 22.6)
	for y: float in lower.slice(3):
		kit_ribbon(0.5, width - 0.62, y, 1.9, 2.28, IBIS_CITY_FRAME, IBIS_CITY_GLASS.darkened(0.14))
	width = kit_front(podium[2], shaft[2])
	kit_night("office_rows", 13.2)
	for y: float in lower.slice(0, 3):
		kit_ribbon(0.6, width - 0.39, y, 1.87, 2.58, IBIS_CITY_FRAME, IBIS_CITY_GLASS.darkened(0.16))

	width = kit_front(base[6], base[5])
	kit_night("retail_podium")
	var shops := kit_rhythm(1.0, width - 2.0, [1, -1.5, 1, 2, 2, 1, -1.4])
	for i in shops.size():
		var half := 2.88 if i in [2, 3] else 1.47
		kit_shopfront(shops[i], _g + 0.14, _g + 2.99, half, IBIS_CITY_FRAME,
				IBIS_CITY_GLASS.darkened(0.14), IBIS_CITY_FRAME)
	kit_face(0.12)
	kit_shade(0.31, width - 0.32, _g + 4.44, 0.27, IBIS_CITY_WALL)
	kit_face(0.0)
	_wola_hotel_sign("43", width - 2.05, _g + 3.28, 0.115, IBIS_CITY_SIGN)

	width = kit_front(base[5], base[4])
	_wola_hotel_lobby(0.44, width - 0.45, 6, 3.10)
	kit_face(0.12)
	kit_shade(0.32, width - 0.35, _g + 4.44, 0.27, IBIS_CITY_WALL)
	kit_face(0.0)
	_kquad(0.78, 4.5, _g + 3.24, _g + 4.14, 0.08, IBIS_CITY_LIME)
	_wola_hotel_sign("IBIK", 2.64, _g + 3.34, 0.105, IBIS_CITY_SIGN)


## Each broad glass group holds two vision cells. The offset narrow wrap
## and blind corner keep their own widths along each street.
func _ibis_city_street_glass(width: float, rhythm: Array) -> void:
	var total := 0.0
	for span: float in rhythm:
		total += absf(span)
	var unit := (width - 0.62) / total
	var centres := kit_rhythm(0.31, width - 0.31, rhythm)
	kit_face(0.04)
	kit_night("hotel_grid", 42.6)
	for i in centres.size():
		var cells := 1 if i == 0 else 2
		var half := float(rhythm[i]) * unit * 0.5 - 0.045
		kit_curtain(centres[i] - half, centres[i] + half, _g + 4.33, _g + 42.18,
				2.0 * half / cells, 3.155, IBIS_CITY_GLASS, IBIS_CITY_WALL, IBIS_CITY_FRAME.lightened(0.06))


func _wola_hotel_lobby(u0: float, u1: float, bays: int, height: float) -> void:
	var span := (u1 - u0) / bays
	for u: float in _spread(u0, u1, bays):
		kit_lobby(u - span * 0.5 + 0.085, u + span * 0.5 - 0.085, height, Color("#8f8070"))


## Shared font shapes, drawn as contiguous lit strokes in the building mesh.
func _wola_hotel_sign(word: String, centre: float, baseline: float, size: float, colour: Color) -> void:
	var width := -1
	for letter in word:
		width += _pow_glyph_w(letter) + 1
	var left := centre - width * size * 0.5
	for letter in word:
		var pixels := {}
		for pixel: Vector2i in _pow_glyph(letter):
			pixels[pixel] = true
		for pixel: Vector2i in pixels:
			if pixels.has(pixel - Vector2i(1, 0)):
				continue
			var end := pixel.x + 1
			while pixels.has(Vector2i(end, pixel.y)):
				end += 1
			var y := baseline + (PixelFont.BODY + 6 - pixel.y) * size
			kit_crown_band(y, y + size, colour, left + pixel.x * size, left + end * size, true)
		left += (_pow_glyph_w(letter) + 1) * size


## The exposed south party wall ends in concrete along the podium and shoulder.
func _ibis_city_tier(ring: PackedVector2Array, foot: float, top: float) -> void:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var south_wall := minf(_local(a).x, _local(b).x) > 39.4
		var wall := IBIS_CITY_PARTY_WALL if south_wall else IBIS_CITY_WALL
		_wall(a, b, _g + foot, _g + top, _out(ring, a, b), wall)
	_cap(ring, _g + top, IBIS_CITY_TERRACE)


# --- Kamienica Wolfa Krongolda (docs/landmarks/specs/krongold.md) -----------------------------

const KRONGOLD_FRONT := Vector2(-2008.7, 543.6)
const KRONGOLD_END := Vector2(-1982.8, 535.1)
const KRONGOLD_WALL := Color("#c6bdae")
const KRONGOLD_NEW_WALL := Color("#d1cfc8")
const KRONGOLD_BASE := Color("#84796c")
const KRONGOLD_FRAME := Color("#f3f1ea")
const KRONGOLD_ROOF := Color("#585b60")
const KRONGOLD_DECK := Color("#76777a")


func _find_wola_tenements_and_home() -> void:
	var boduen := _landmark("Dom Księdza Boduena")
	if boduen.size() >= 3:
		# The LoD2 run centres in the garden, outside the C-shaped outline.
		_add_site("boduen", [boduen, _square(Vector2(-2111.02, 1094.18), 0.6)])
	var rostkowski := _landmark("Kamienica Stanisława Rostkowskiego")
	if rostkowski.size() >= 3:
		_add_site("rostkowski", [rostkowski])
		sites[-1]["replaces_photo_front"] = "b12783"
	_add_site("krongold", [_landmark("Kamienica Wolfa Krongolda")])


func _build_krongold(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	kit_front(KRONGOLD_FRONT, KRONGOLD_END)
	# The pitched ranges and modern end share a boundary. The centre remains a recessed court.
	var north := _lpoly([[-8.0, 8.1], [-1.8, 1.1], [0.0, 0.0], [21.0, 0.0], [21.0, 13.0], [3.2, 13.0]])
	var west := _lpoly([[-9.0, 10.7], [-8.0, 8.1], [3.2, 13.0], [4.2, 34.0], [-7.6, 42.7]])
	var rear := _lpoly([[-7.6, 42.7], [4.2, 34.0], [21.2, 34.0], [21.2, 41.7]])
	var modern := _lpoly([[21.0, 0.0], [27.26, 0.0], [27.64, 41.49], [21.2, 41.7]])
	var court := _lpoly([[3.2, 13.0], [21.04, 13.0], [21.2, 34.0], [4.2, 34.0]])
	var eave := _g + 21.0
	_prism(north, _g - 0.8, eave, KRONGOLD_WALL, Color.TRANSPARENT)
	_prism(west, _g - 0.8, eave, KRONGOLD_WALL, Color.TRANSPARENT)
	_prism(rear, _g - 0.8, eave, KRONGOLD_WALL, Color.TRANSPARENT)
	_prism(modern, _g - 0.8, _g + 22.0, KRONGOLD_NEW_WALL, KRONGOLD_DECK)
	_cap(court, _g + 14.0, Color("#66717a"))
	_frustum(north, eave, _lpoly([[0.0, 7.25], [0.8, 6.35], [1.9, 6.0], [19.8, 6.0],
			[19.8, 7.0], [3.45, 7.0]]), _g + 26.0, KRONGOLD_ROOF, KRONGOLD_ROOF)
	_frustum(west, eave, _lpoly([[-3.9, 12.0], [-3.6, 11.22], [-2.6, 13.4],
			[-1.0, 33.9], [-1.7, 38.1]]), _g + 25.6, KRONGOLD_ROOF, KRONGOLD_ROOF)
	_frustum(rear, eave, _lpoly([[2.0, 39.4], [5.0, 38.1], [18.7, 37.9], [18.7, 38.9]]),
			_g + 23.8, KRONGOLD_ROOF.darkened(0.07), KRONGOLD_ROOF)
	_lbox(24.25, 22.0, 2.15, 15.1, _g + 22.0, _g + 25.4, KRONGOLD_NEW_WALL, M_STONE, KRONGOLD_DECK)
	_lbox(24.2, 31.5, 0.95, 1.65, _g + 25.4, _g + 26.8, KRONGOLD_NEW_WALL, M_STONE, KRONGOLD_DECK)
	# At the chamfer, the attic is a solid part of the skyline.
	var crest := _lpoly([[-7.45, 7.6], [-1.75, 1.5], [-0.9, 2.25], [-6.6, 8.35]])
	var crest_top := _lpoly([[-5.7, 5.8], [-3.45, 3.4], [-2.65, 4.1], [-4.9, 6.5]])
	_prism(crest, eave, _g + 23.8, KRONGOLD_WALL, KRONGOLD_WALL)
	_prism(crest_top, _g + 23.8, _g + 27.0, KRONGOLD_WALL, KRONGOLD_WALL)
	_collide(outline)
	# Ranges are still in the massing frame until the chimney stacks are placed.
	for u: float in [2.8, 5.3, 8.5, 11.4, 14.2, 17.1]:
		kit_chimney(u, 6.53, _g + 25.82, 0.81, KRONGOLD_WALL.darkened(0.18), 0.60)
	_krongold_street(north, 2, [1, 1, 1, 1.25, 1, 1, 1.2, 1, 1, 1], [1, 5, 8], -1, false)
	_krongold_street(north, 0, [1, 1.25, 1], [1], -1, true)
	_krongold_street(west, 4, [1, 1, 1.2, 1, 1, 1.25, 1, 1, 1], [1, 4, 7], 5, true)
	_krongold_returns(court, modern, rear)

## Restored tenement openings, with the stone wash restricted to Żelazna and the chamfer.
func _krongold_street(ring: PackedVector2Array, edge: int, rhythm: Array, balconies: Array,
		entrance: int, wash: bool) -> void:
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	var g := _g
	var bays := kit_rhythm(0.21, width - 0.21, rhythm)
	var half := minf(0.61, width / rhythm.size() * 0.235)
	var trim := Color("#a49682")
	var rail := Color("#4a4640")
	var glass := Color("#637580")
	if entrance >= 0:
		var door: float = bays[entrance]
		kit_ledge(0.16, door - half - 0.32, g + 0.10, 0.26, KRONGOLD_BASE, 0.11)
		kit_ledge(door + half + 0.32, width - 0.16, g + 0.10, 0.26, KRONGOLD_BASE, 0.11)
	else:
		kit_ledge(0.16, width - 0.16, g + 0.10, 0.26, KRONGOLD_BASE, 0.11)
	kit_ledge(0.14, width - 0.14, g + 4.18, 0.19, trim, 0.18)
	if wash:
		kit_flood(FLOOD_CREAM)
	kit_ledge(0.14, width - 0.14, g + 20.54, 0.33, trim, 0.22)
	_flood = false
	kit_shade(0.15, width - 0.15, g + 20.52, 0.19, KRONGOLD_WALL)
	for i in bays.size():
		var u := bays[i]
		var lit_bay := wash and (i % 2 == 0 or bays.size() < 4)
		kit_night("industrial", 4.0)
		kit_flat(0.0)
		if i == entrance:
			kit_gateway(u, g + 0.10, 2.84, half + 0.06, trim)
			kit_lobby(u + half * 0.15, u + half * 0.74, 2.47, Color("#a38663"))
		else:
			kit_tenement_window(u, g + 0.57, 2.23, half + 0.05, KRONGOLD_FRAME, trim,
					Head.ARCH, glass, Bars.MULLION)
		kit_night("flats_warm", 21.0)
		kit_flat(6.0)
		kit_casement(u, g + 4.97, 1.98, half, KRONGOLD_FRAME, glass, Bars.MULLION)
		if lit_bay:
			kit_flood(FLOOD_CREAM)
			for side: float in [-1.0, 1.0]:
				var pier := u + side * (half + 0.37)
				kit_lesenes(pier - 0.07, pier + 0.07, g + 8.19, g + 13.71, 1, trim, 0.14)
		kit_tenement_window(u, g + 8.28, 2.08, half, KRONGOLD_FRAME, trim,
				Head.GABLE if i in balconies else Head.LINTEL, glass, Bars.TEE)
		_flood = false
		kit_casement(u, g + 11.62, 2.07, half, KRONGOLD_FRAME, glass, Bars.MULLION, true, trim)
		kit_casements([u], [g + 14.96, g + 18.18], 1.69, half, KRONGOLD_FRAME, glass,
				Bars.MULLION, false)
		if i in balconies:
			for y: float in [g + 8.10, g + 11.42, g + 14.78]:
				kit_balcony_run(u - half - 0.17, u + half + 0.17, y, Rail.SCREEN,
						rail, trim, 0.61, KRONGOLD_WALL)
		if lit_bay:
			for y: float in [g + 4.06, g + 20.38]:
				kit_edge_line(Vector2(u - 0.17, y), Vector2(u + 0.17, y), Color("#b59b70"), 0.065)
	_flood = false


## Gallery glazing above the court cover and the contemporary end's broader windows.
func _krongold_returns(court: PackedVector2Array, modern: PackedVector2Array,
		rear: PackedVector2Array) -> void:
	var glass := Color("#637580")
	for i in court.size():
		var a := court[i]
		var b := court[(i + 1) % court.size()]
		var width := kit_front_out(a, b, -_out(court, a, b))
		kit_night("flats_warm", 21.0)
		kit_flat(6.0)
		kit_panes(_spread(0.55, width - 0.55, 6), [_g + 15.18, _g + 18.36], 0.97, 1.65, glass)
	var width := kit_front_out(rear[2], rear[3], _out(rear, rear[2], rear[3]))
	kit_night("flats_warm", 21.0)
	kit_flat(6.0)
	kit_panes(_spread(0.45, width - 0.45, 7), [_g + 5.0, _g + 8.25, _g + 11.62,
			_g + 14.9, _g + 18.16], 1.0, 1.69, glass)
	for edge: int in [0, 1]:
		var a := modern[edge]
		var b := modern[edge + 1]
		width = kit_front_out(a, b, _out(modern, a, b))
		kit_night("flats_warm", 22.0)
		kit_flat(6.0)
		var rhythm := [-1.2, 1, -0.38] if edge == 0 else [-0.65, 1, 1.25, 1.25, 1.4, -0.55]
		var bays := kit_rhythm(0.24, width - 0.24, rhythm)
		kit_casements(bays, [_g + 4.85, _g + 8.17, _g + 11.49, _g + 14.81, _g + 18.14],
				1.95, 0.53 if edge == 0 else 1.05, KRONGOLD_FRAME, glass, Bars.MULLION, false)
		kit_shade(0.15, width - 0.15, _g + 21.78, 0.16, KRONGOLD_NEW_WALL)


# --- Dom Księdza Boduena (docs/landmarks/specs/boduen.md) -------------------------------------

const BODUEN_WALL := Color("#d7d1ad")
const BODUEN_BRICK := Color("#a25540")
const BODUEN_FRAME := Color("#f3f1e9")
const BODUEN_ROOF := Color("#585c61")


func _build_boduen(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	# Keep the boundary with the neighbouring teaching range at the south arm's east end.
	var spine := _pts([-2135.0, 1071.2, -2122.3, 1079.4, -2118.8, 1082.2, -2116.7, 1094.5,
			-2114.1, 1101.1, -2114.1, 1113.4, -2118.2, 1117.1, -2127.0, 1128.0,
			-2132.0, 1124.1, -2134.8, 1104.3, -2137.0, 1102.4, -2137.9, 1096.4,
			-2134.9, 1096.2, -2138.9, 1074.7])
	var south := _pts([-2127.0, 1128.0, -2118.2, 1117.1, -2109.5, 1117.9, -2109.0, 1111.5,
			-2082.9, 1113.6, -2084.3, 1131.4])
	var north := _pts([-2135.0, 1071.2, -2094.7, 1057.1, -2092.0, 1064.3, -2090.1, 1063.6,
			-2087.9, 1070.3, -2088.4, 1073.9, -2106.9, 1081.2, -2108.2, 1077.3,
			-2110.7, 1078.2, -2111.7, 1075.5, -2122.3, 1079.4])
	_prism(spine, _g - 0.8, _g + 16.0, BODUEN_WALL, BODUEN_ROOF)
	_prism(south, _g - 0.8, _g + 18.0, BODUEN_WALL, BODUEN_ROOF)
	_prism(north, _g - 0.8, _g + 13.0, BODUEN_WALL, BODUEN_ROOF.lightened(0.10))

	var spine_roof := _pts([-2136.8, 1074.6, -2122.5, 1079.7, -2116.2, 1114.0, -2130.4, 1123.8])
	var south_roof := _pts([-2127.0, 1128.0, -2118.2, 1117.1, -2082.9, 1113.6, -2084.3, 1131.4])
	var north_roof := _pts([-2134.2, 1071.0, -2094.7, 1057.1, -2088.4, 1073.9, -2122.3, 1079.4])
	_frustum(spine_roof, _g + 16.0, _ring_out(spine_roof, -5.8), _g + 22.5, BODUEN_ROOF, BODUEN_ROOF)
	_frustum(south_roof, _g + 18.0, _ring_out(south_roof, -5.0), _g + 22.0, BODUEN_ROOF, BODUEN_ROOF)
	_frustum(north_roof, _g + 13.0, _ring_out(north_roof, -4.0), _g + 16.0, BODUEN_ROOF.lightened(0.10), BODUEN_ROOF)
	# The raised brick corner masses are visible both along Koszykowa and at the northwest gate.
	var southwest := _pts([-2132.2, 1123.8, -2131.0, 1126.6, -2127.6, 1128.5,
			-2124.7, 1126.2, -2125.3, 1120.3, -2130.2, 1120.1])
	var northwest := _pts([-2139.0, 1074.6, -2136.8, 1071.6, -2131.4, 1071.5,
			-2130.0, 1076.8, -2136.6, 1077.5])
	_prism(southwest, _g - 0.8, _g + 19.6, BODUEN_BRICK, BODUEN_ROOF)
	_prism(northwest, _g - 0.8, _g + 18.6, BODUEN_BRICK, BODUEN_ROOF)
	_prism(_ring_out(southwest, -0.65), _g + 19.6, _g + 20.6, BODUEN_BRICK, BODUEN_ROOF)
	_collide(outline)
	kit_front(Vector2.ZERO, Vector2.RIGHT)
	for roof: Array in [[spine_roof, 5.8, 22.5], [south_roof, 5.0, 22.0], [north_roof, 4.0, 16.0]]:
		var ridge := _ring_out(roof[0], -float(roof[1]))
		var start := (ridge[0] + ridge[1]) * 0.5
		var end := (ridge[2] + ridge[3]) * 0.5
		for fraction: float in [0.30, 0.70]:
			var at := start.lerp(end, fraction)
			kit_chimney(at.x, at.y, _g + float(roof[2]) - 0.13, 0.91, BODUEN_BRICK.darkened(0.12), 0.75)
	_boduen_street(south, 5, [1, 1, 1.15, 1, -0.55, 1, 1.15, 1, 1, 1], 18.0, true)
	_boduen_street(spine, 8, [1.25, 1, 1, 1], 16.0, false)
	_boduen_street(spine, 12, [1.2, 1, 1, 1, 1.2], 16.0, false)
	_boduen_street(north, 0, [1.05, 1, 1, -0.75, 1.1, 1, 1, 1, 1.1, 1.05], 13.0, false)
	_boduen_garden(spine, south, north)
	for edge in 3:
		var a := southwest[edge]
		var b := southwest[edge + 1]
		var width := kit_front_out(a, b, _out(southwest, a, b))
		kit_night("public_dark", 19.6)
		kit_casements(kit_rhythm(0.25, width - 0.25, [1]), [_g + 2.05, _g + 6.77, _g + 12.43],
				2.48, 0.39, BODUEN_FRAME, Color("#64737d"), Bars.CROSS, false, BODUEN_WALL)


## The cream institution is held together by brick piers and white sash at three levels.
func _boduen_street(ring: PackedVector2Array, edge: int, rhythm: Array,
		height: float, balconies: bool) -> void:
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	var g := _g
	var plinth := BODUEN_BRICK.darkened(0.18)
	var sash := Color("#64737d")
	var bays := kit_rhythm(0.56, width - 0.56, rhythm)
	var half := minf(0.65, width / rhythm.size() * 0.24)
	var rows := [g + 1.90, g + height * 0.36, g + height * 0.68]
	kit_night("public_dark", height)
	kit_flat(0.0)  # public_dark uses the height of each individual pane
	kit_ledge(0.15, width - 0.15, g + 0.20, 0.67, plinth, 0.11)
	kit_ledge(0.2, width - 0.2, g + 4.42, 0.10, plinth, 0.14)
	kit_ledge(0.2, width - 0.2, g + height - 0.37, 0.25, BODUEN_BRICK, 0.13)
	kit_shade(0.2, width - 0.2, g + height - 0.38, 0.16, BODUEN_WALL)
	kit_casements(bays, [rows[1], rows[2]], 2.02, half, BODUEN_FRAME, sash, Bars.CROSS)
	for u: float in bays:
		kit_tenement_window(u, rows[0], 1.98, half, BODUEN_FRAME, BODUEN_BRICK,
				Head.LINTEL, sash, Bars.TEE)
		kit_lesenes(u - half * 1.18, u + half * 1.18, rows[1] + 2.10, rows[1] + 2.23,
				1, BODUEN_BRICK, half * 2.25)
	var divide := (bays[bays.size() / 2 - 1] + bays[bays.size() / 2]) * 0.5
	for u: float in [0.33, divide, width - 0.33]:
		kit_lesenes(u - 0.29, u + 0.29, g + 0.87, g + height - 0.55, 1, BODUEN_BRICK, 0.58)
	if balconies:
		for pair: Vector2i in [Vector2i(0, 2), Vector2i(5, 7)]:
			for y: float in [rows[1], rows[2]]:
				kit_balcony_run(bays[pair.x] - 0.88, bays[pair.y] + 0.88, y - 0.16,
						Rail.SCREEN, Color("#595a53"), Color("#b1ada1"), 0.88, BODUEN_WALL)


## Small garden sashes and the tall brick entrance bay.
func _boduen_garden(spine: PackedVector2Array, south: PackedVector2Array, north: PackedVector2Array) -> void:
	var g := _g
	var sash := Color("#64737d")
	for spec: Array in [[spine, 1, 3, 16.0], [spine, 2, 3, 16.0], [spine, 3, 2, 16.0],
			[south, 3, 7, 18.0], [north, 5, 3, 13.0],
			[north, 9, 3, 13.0]]:
		var ring: PackedVector2Array = spec[0]
		var i: int = spec[1]
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("public_dark", spec[3])
		kit_flat(0.0)  # public_dark uses the height of each individual pane
		kit_panes(_spread(0.50, width - 0.50, spec[2]), [g + 2.0, g + 5.85, g + 9.68],
				0.92, 1.81, sash)
	var a := spine[4]
	var b := spine[5]
	var width := kit_front_out(a, b, _out(spine, a, b))
	kit_night("public_dark", 16.0)
	kit_flat(0.0)  # public_dark uses the height of each individual pane
	var axes := kit_rhythm(0.70, width - 0.70, [1, 1.45, 1])
	var portal := axes[1]
	kit_gateway(portal, g + 0.13, 3.10, 0.96, BODUEN_BRICK)
	kit_tenement_window(portal, g + 6.14, 2.30, 0.74, BODUEN_FRAME, BODUEN_BRICK,
			Head.ARCH, sash, Bars.CROSS)
	kit_casements([axes[0], axes[2]], [g + 2.1, g + 6.05, g + 10.38], 1.88, 0.45,
			BODUEN_FRAME, sash, Bars.CROSS)
	for u: float in [portal - 1.55, portal + 1.55]:
		kit_lesenes(u - 0.20, u + 0.20, g + 0.85, g + 13.42, 1, BODUEN_BRICK, 0.40)


# --- Kamienica Stanisława Rostkowskiego (docs/landmarks/specs/rostkowski.md) -----------------

const ROSTKOWSKI_FRONT := Vector2(-1836.3, 831.3)
const ROSTKOWSKI_END := Vector2(-1805.0, 820.4)
const ROSTKOWSKI_WALL := Color("#cec4ac")
const ROSTKOWSKI_GATE := Color("#8b7b61")
const ROSTKOWSKI_FRAME := Color("#f0eee4")
const ROSTKOWSKI_ROOF := Color("#595957")


func _build_rostkowski(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(ROSTKOWSKI_FRONT, ROSTKOWSKI_END)
	# The two front houses present chamfered inner corners to the avenue.
	var west := _lpoly([[0.05, 0.15], [8.4, 0.15], [10.3, 1.85], [10.3, 28.5], [0.4, 28.5]])
	var east := _lpoly([[22.7, 1.85], [24.6, 0.15], [33.10, 0.15], [33.58, 28.5], [22.7, 28.5]])
	var crosswing := _lpoly([[0.4, 28.5], [33.58, 28.5], [33.74, 40.0], [0.6, 40.0]])
	_prism(west, _g - 0.8, _g + 22.0, ROSTKOWSKI_WALL, ROSTKOWSKI_ROOF)
	_prism(east, _g - 0.8, _g + 22.0, ROSTKOWSKI_WALL, ROSTKOWSKI_ROOF)
	# The raised oriel bodies project into the avenue forecourt without reaching the ground.
	var west_oriel := _lpoly([[7.6, 0.4], [9.3, -0.25], [11.15, 1.4], [11.15, 3.7], [9.1, 3.7]])
	var east_oriel := _lpoly([[25.5, 0.4], [23.8, -0.25], [21.95, 1.4], [21.95, 3.7], [24.0, 3.7]])
	for oriel: PackedVector2Array in [west_oriel, east_oriel]:
		_prism(oriel, _g + 7.3, _g + 22.0, ROSTKOWSKI_WALL, ROSTKOWSKI_ROOF)
		_soffit(oriel, _g + 7.3, ROSTKOWSKI_WALL)
	_prism(crosswing, _g - 0.8, _g + 22.0, ROSTKOWSKI_WALL.darkened(0.08), Color.TRANSPARENT)
	_lbox(5.1, 15.5, 3.7, 11.8, _g + 22.0, _g + 23.3, ROSTKOWSKI_WALL, M_STONE, ROSTKOWSKI_ROOF)
	_lbox(28.2, 15.5, 3.9, 11.8, _g + 22.0, _g + 23.3, ROSTKOWSKI_WALL, M_STONE, ROSTKOWSKI_ROOF)
	_hip(5.1, 15.5, 3.7, 11.8, _g + 23.3, 2.2, ROSTKOWSKI_ROOF)
	_hip(28.2, 15.5, 3.9, 11.8, _g + 23.3, 2.2, ROSTKOWSKI_ROOF)
	_frustum(crosswing, _g + 22.0, _ring_out(crosswing, -4.4), _g + 25.0, ROSTKOWSKI_ROOF, ROSTKOWSKI_ROOF)

	var west_return := _lpoly([[0.6, 40.0], [8.2, 40.0], [8.2, 55.7], [0.75, 55.7]])
	var east_return := _lpoly([[25.6, 40.0], [33.74, 40.0], [34.0, 55.7], [25.6, 55.7]])
	var rear := _lpoly([[0.75, 55.7], [34.0, 55.7], [34.15, 64.62], [0.84, 65.1]])
	_prism(west_return, _g - 0.8, _g + 21.0, ROSTKOWSKI_WALL.darkened(0.10), Color.TRANSPARENT)
	_prism(east_return, _g - 0.8, _g + 21.0, ROSTKOWSKI_WALL.darkened(0.10), Color.TRANSPARENT)
	_prism(rear, _g - 0.8, _g + 21.0, ROSTKOWSKI_WALL.darkened(0.10), Color.TRANSPARENT)
	_frustum(west_return, _g + 21.0, _ring_out(west_return, -2.2), _g + 22.1, ROSTKOWSKI_ROOF, ROSTKOWSKI_ROOF)
	_frustum(east_return, _g + 21.0, _ring_out(east_return, -2.2), _g + 22.1, ROSTKOWSKI_ROOF, ROSTKOWSKI_ROOF)
	_frustum(rear, _g + 21.0, _ring_out(rear, -3.7), _g + 23.3, ROSTKOWSKI_ROOF, ROSTKOWSKI_ROOF)

	# The street range is only a storey high. Keep its passage and the air above it open.
	var gate_west := _rect(12.05, 1.8, 1.8, 1.65)
	var gate_east := _rect(20.95, 1.8, 1.8, 1.65)
	_prism(gate_west, _g - 0.8, _g + 3.3, ROSTKOWSKI_GATE, Color.TRANSPARENT)
	_prism(gate_east, _g - 0.8, _g + 3.3, ROSTKOWSKI_GATE, Color.TRANSPARENT)
	_lbox(16.5, 1.8, 6.25, 1.65, _g + 3.3, _g + 4.4, ROSTKOWSKI_GATE, M_STONE, ROSTKOWSKI_ROOF)
	for body: PackedVector2Array in [west, east, crosswing, west_return, east_return, rear, gate_west, gate_east]:
		_collide(body)
	_rostkowski_avenue(west, 0, west_oriel, [1, 1, 1, 1.2, 1.2], false)
	_rostkowski_avenue(east, 1, east_oriel, [1.2, 1.2, 1, 1, 1], true)
	_rostkowski_forecourt(west, east, crosswing, gate_west, gate_east)
	_rostkowski_back(crosswing, west_return, east_return, rear)


## Five avenue axes on each house, with the upper oriel sashes on the signed projecting bodies.
func _rostkowski_avenue(body: PackedVector2Array, edge: int, oriel: PackedVector2Array,
		rhythm: Array, east: bool) -> void:
	var a := body[edge]
	var b := body[(edge + 1) % body.size()]
	var width := kit_front_out(a, b, _out(body, a, b))
	var g := _g
	var bays := kit_rhythm(0.16, width - 0.16, rhythm)
	var glass := Color("#697783")
	var trim := Color("#a89a80")
	kit_night("flats_warm", 22.0)
	kit_flat(6.0)
	kit_ledge(0.13, width - 0.13, g + 0.34, 0.53, ROSTKOWSKI_GATE, 0.11)
	kit_ledge(0.14, width - 0.14, g + 7.18, 0.17, trim, 0.14)
	kit_shade(0.14, width - 0.14, g + 21.83, 0.22, ROSTKOWSKI_WALL)
	var oriel_end := 0 if east else bays.size() - 1
	if _a.dot(b - a) < 0.0:
		oriel_end = bays.size() - 1 - oriel_end
	for i in bays.size():
		var u := bays[i]
		kit_casement(u, g + 1.01, 2.18, 0.43, ROSTKOWSKI_FRAME, glass, Bars.MULLION)
		kit_casement(u, g + 4.49, 2.01, 0.42, ROSTKOWSKI_FRAME, glass, Bars.TEE)
		if abs(i - oriel_end) < 2:
			continue
		kit_tenement_window(u, g + 8.05, 2.00, 0.44, ROSTKOWSKI_FRAME, trim, Head.LINTEL, glass, Bars.CROSS)
		kit_casements([u], [g + 11.58, g + 15.03, g + 18.56], 1.98, 0.43, ROSTKOWSKI_FRAME, glass)
	for i: int in [0, 1, 2]:
		a = oriel[i]
		b = oriel[i + 1]
		width = kit_front_out(a, b, _out(oriel, a, b))
		kit_night("flats_warm", 22.0)
		kit_flat(6.0)
		kit_casements(kit_rhythm(0.12, width - 0.12, [1]), [g + 8.03, g + 11.58, g + 15.03, g + 18.56],
				1.98, 0.44, ROSTKOWSKI_FRAME, glass, Bars.MULLION)


## The two inner street-facing wings frame the avenue court and its stair bays.
func _rostkowski_forecourt(west: PackedVector2Array, east: PackedVector2Array,
		crosswing: PackedVector2Array, gate_west: PackedVector2Array, gate_east: PackedVector2Array) -> void:
	var g := _g
	var trim := Color("#a89a80")
	var glass := Color("#697783")
	for face: Array in [[west, 2, 3], [east, 4, 0]]:
		var ring: PackedVector2Array = face[0]
		var a := ring[face[1]]
		var b := ring[face[2]]
		var width := kit_front_out(a, b, _out(ring, a, b))
		var rhythm := [1.2, 1, 1, 1, 1, 0.8, 1, 1, 1, 1]
		var toward_rear := _a.dot(b - a) * (1.0 if ring == west else -1.0) > 0.0
		if not toward_rear:
			rhythm.reverse()
		var stair := kit_rhythm(0.76, width - 0.76, rhythm)[5 if toward_rear else 4]
		rhythm[5 if toward_rear else 4] = -0.8
		var bays := kit_rhythm(0.76, width - 0.76, rhythm)
		kit_night("flats_warm", 22.0)
		kit_flat(6.0)
		kit_casements(bays, [g + 1.21, g + 4.49], 1.92, 0.52, ROSTKOWSKI_FRAME, glass, Bars.MULLION)
		var near_street := 0 if toward_rear else bays.size() - 1
		for i in bays.size():
			if i == near_street:
				continue
			var u := bays[i]
			kit_casements([u], [g + 8.05, g + 11.58, g + 15.03, g + 18.56], 1.95, 0.53,
					ROSTKOWSKI_FRAME, glass, Bars.MULLION, true)
		for axis: Vector2i in [Vector2i(2, 3), Vector2i(5, 6)]:
			var first := axis.x if toward_rear else bays.size() - 1 - axis.y
			var last := axis.y if toward_rear else bays.size() - 1 - axis.x
			for y: float in [g + 7.91, g + 11.44, g + 14.90]:
				kit_balcony_run(bays[first] - 0.78, bays[last] + 0.78, y, Rail.SCREEN,
						Color("#605b50"), trim, 0.84, ROSTKOWSKI_WALL)
		kit_shade(0.3, width - 0.3, g + 21.78, 0.18, ROSTKOWSKI_WALL)
		kit_night("glass_lantern")
		kit_stair_strip(stair, g + 4.56, g + 20.48, 0.32, trim, Color("#8f7e62"), 3.2)
	var a := crosswing[0]
	var b := crosswing[1]
	var width := kit_front_out(a, b, _out(crosswing, a, b))
	kit_night("flats_warm", 22.0)
	kit_flat(6.0)
	var pair := kit_rhythm(width * 0.33, width * 0.67, [1.2, 1.2])
	for u: float in pair:
		for y: float in [g + 8.03, g + 11.56, g + 15.02]:
			kit_tenement_window(u, y, 2.0, 0.77, ROSTKOWSKI_FRAME, trim, Head.HOOD, glass, Bars.TEE)
			kit_balcony_run(u - 0.98, u + 0.98, y - 0.16, Rail.SOLID, trim, trim, 0.54, ROSTKOWSKI_WALL)
	kit_casements(pair, [g + 4.48, g + 18.56], 2.0, 0.76, ROSTKOWSKI_FRAME, glass)
	kit_gateway(width * 0.5, g + 0.06, 2.59, 1.34, trim)
	for wing: PackedVector2Array in [gate_west, gate_east]:
		a = wing[0]
		b = wing[1]
		width = kit_front_out(a, b, _out(wing, a, b))
		kit_night("retail_podium", 4.4)
		var bays := kit_rhythm(0.25, width - 0.25, [1, 1])
		for u: float in bays:
			kit_shopfront(u, g + 0.46, g + 2.60, 0.49, ROSTKOWSKI_FRAME, glass, ROSTKOWSKI_GATE)
		if wing == gate_east:
			# The glazing sits on the inner door of the gatehouse. The central passage remains open.
			a = wing[3]
			b = wing[0]
			width = kit_front_out(a, b, _out(wing, a, b))
			kit_gateway(width * 0.5, g + 0.04, 2.37, 0.69, trim)
			kit_lobby(width * 0.5 - 0.45, width * 0.5 + 0.45, 2.28, Color("#a48965"), true)
	# The stone balustrade reads continuously above the open passage and shops.
	a = gate_west[0]
	b = gate_east[1]
	width = kit_front_out(a, b, _out(gate_west, a, gate_west[1]))
	kit_lesenes(0.32, width - 0.32, g + 3.54, g + 4.19, 11, ROSTKOWSKI_FRAME.darkened(0.10), 0.19)
	kit_ledge(0.09, width - 0.09, g + 4.19, 0.15, trim, 0.13)


## The back court gets smaller sashes on each exposed side.
func _rostkowski_back(crosswing: PackedVector2Array, west: PackedVector2Array,
		east: PackedVector2Array, rear: PackedVector2Array) -> void:
	var rows := [_g + 1.26, _g + 4.42, _g + 7.66, _g + 10.9, _g + 14.21, _g + 17.67]
	for side: Array in [[crosswing, 2, 3, 5], [west, 1, 2, 4], [east, 3, 0, 4],
			[rear, 0, 1, 5], [rear, 2, 3, 8]]:
		var ring: PackedVector2Array = side[0]
		var a := ring[side[1]]
		var b := ring[side[2]]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("flats_warm", 21.0)
		kit_flat(6.0)
		kit_panes(_spread(0.56, width - 0.56, side[3]), rows, 1.02, 1.68, Color("#697783"))
# --- Prima Court, Nowogrodzka 68 -----------------------------------------------------------

const PRIMA_ORIGIN := Vector2(-1804.3, 924.6)
const PRIMA_AXIS := Vector2(0.93645, -0.35081)
const PRIMA_WALL := Color("#b8b7ad")
const PRIMA_ROOF := Color("#666d71")
const PRIMA_GLASS := Color("#4d777b")
const PRIMA_FRAME := Color("#303c40")

func _find_prima_court() -> void:
	var prima := _landmark("Prima Court")
	if prima.size() >= 3:
		_add_site("prima_court", [prima])


## The low curve, main shaft and eighth-storey deck follow separate GUGiK roof bands.
func _build_prima_court(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	kit_front(PRIMA_ORIGIN, PRIMA_ORIGIN + PRIMA_AXIS)
	var shaft := _lpoly([[0.0, 0.0], [0.0, -8.95], [5.45, -9.05], [5.5, -12.0],
		[9.1, -12.0], [9.1, -14.15], [12.8, -14.15], [12.8, -17.45],
		[35.4, -17.45], [35.3, 0.0]])
	var base := _ring_out(shaft, -0.58)
	var bow := _lpoly([[19.9, -17.43], [20.6, -19.7], [22.5, -21.1],
		[24.0, -21.3], [35.4, -21.3], [35.4, -17.43]])
	var crown := _lpoly([[5.8, -0.04], [5.8, -7.8], [13.2, -7.8], [13.2, -10.7],
		[20.4, -10.7], [20.4, -14.2], [24.7, -14.2], [24.7, -8.3],
		[23.8, -7.7], [23.8, -0.04]])
	_prism(base, _g - 0.8, _g + 4.1, PRIMA_WALL.darkened(0.17), Color.TRANSPARENT)
	_prism(shaft, _g + 4.1, _g + 26.2, PRIMA_WALL, PRIMA_ROOF)
	_soffit(shaft, _g + 4.1, PRIMA_WALL.darkened(0.17))
	_prism(bow, _g - 0.8, _g + 13.3, PRIMA_WALL, PRIMA_ROOF.lightened(0.08))
	_prism(crown, _g + 26.2, _g + 29.5, PRIMA_WALL, PRIMA_ROOF.lightened(0.08))
	_collide(base)
	_collide(bow)
	_prima_nowogrodzka(shaft, base, crown)
	_prima_east_return(shaft)
	for i: int in [2, 4, 6, 7]:
		var a := shaft[i]
		var b := shaft[i + 1]
		var width := kit_front_out(a, b, _out(shaft, a, b))
		kit_night("office_rows")
		kit_panes(_spread(0.55, width - 0.55, maxi(1, roundi(width / 3.7))),
				[_g + 7.2, _g + 11.1, _g + 15.0, _g + 18.9, _g + 22.8], 0.9, 1.4, PRIMA_GLASS)
	var rear := kit_front_out(bow[3], bow[4], _out(bow, bow[3], bow[4]))
	kit_night("office_rows")
	kit_panes(_spread(0.55, rear - 0.55, 4), [_g + 4.8, _g + 8.9], 1.45, 1.6, PRIMA_GLASS)


## The broad glass fields and smaller punched ribbons follow the groups seen from Nowogrodzka.
func _prima_nowogrodzka(shaft: PackedVector2Array, base: PackedVector2Array, crown: PackedVector2Array) -> void:
	var g := _g
	var width := kit_front(shaft[0], shaft[9])
	kit_night("office_rows")
	var bays := kit_rhythm(0.6, width - 0.6, [1, 1.1, 1.1, -0.45, 1.6, 1.6, -0.45, 1.05, 1.05])
	for i in bays.size():
		var u: float = bays[i]
		if i in [3, 4]:
			kit_curtain(u - 2.40, u + 2.40, g + 4.4, g + 25.3, 1.2, 3.49,
					PRIMA_GLASS, PRIMA_FRAME.lightened(0.13), PRIMA_FRAME)
			continue
		for y: float in [5.27, 8.86, 12.45, 16.04, 19.63, 23.22]:
			kit_ribbon(u - 1.72, u + 1.72, g + y, 1.86, 1.15, PRIMA_FRAME, PRIMA_GLASS.lightened(0.10))
	kit_shade(0.22, width - 0.22, g + 26.05, 0.20, PRIMA_WALL)
	var top_width := kit_front(crown[0], crown[9])
	kit_night("office_rows")
	for u: float in kit_rhythm(0.34, top_width - 0.34, [1, 1.17, -0.48, 1.45, 1.45]):
		kit_ribbon(u - 1.43, u + 1.43, g + 27.04, 1.77, 0.97, PRIMA_FRAME, PRIMA_GLASS)
	# Use the same street origin on the recessed ground plane.
	kit_front(shaft[0], shaft[9])
	var recess := (base[0] - shaft[0]).dot(_b)
	kit_face(recess)
	kit_night("office_rows")
	for i in [0, 1, 2, 4]:
		kit_shopfront(bays[i], g + 0.16, g + 3.25, 1.39, PRIMA_FRAME, PRIMA_GLASS, PRIMA_WALL)
	var door: float = bays[3]
	kit_lobby(door - 2.0, door + 2.0, 2.94, Color("#87806d"))
	kit_face(recess + 0.14)
	kit_lesenes(door - 2.05, door + 2.05, g + 0.12, g + 2.94, 4, PRIMA_FRAME, 0.09)
	kit_face(recess)
	kit_canopy(door, g + 3.84, 2.36, 0.93, PRIMA_FRAME, PRIMA_WALL)
	kit_face(recess + 0.16)
	kit_letters("PRIMO BIURA", door, g + 3.18, 0.51, Color("#e8bd73"), M_LAMP)
	# One elliptical frame gives the fictional sign its own silhouette.
	var sign_centre := Vector2(door, g + 3.41)
	var sign_radii := Vector2(2.20, 0.27)
	for i in 12:
		var a := Vector2.from_angle(TAU * float(i) / 12.0) * sign_radii
		var b := Vector2.from_angle(TAU * float(i + 1) / 12.0) * sign_radii
		kit_edge_line(sign_centre + a, sign_centre + b, Color("#c99b56"), 0.055)
	kit_edge_line(Vector2(door - 2.16, g + 3.76), Vector2(door + 2.16, g + 3.76),
			Color("#b99e72"), 0.08)
	kit_face(recess)
	kit_gateway(bays[6], g + 0.06, 2.86, 1.30, PRIMA_FRAME, false)


func _prima_east_return(shaft: PackedVector2Array) -> void:
	var width := kit_front_out(shaft[8], shaft[9], _out(shaft, shaft[8], shaft[9]))
	kit_night("office_rows")
	var bays := kit_rhythm(0.3, width - 0.3, [-0.6, 1.15, 1.15, 1.15, -0.45, 1.1, 1.1])
	for y: float in [5.27, 8.86, 12.45, 16.04, 19.63, 23.22]:
		for u: float in bays:
			kit_ribbon(u - 0.93, u + 0.93, _g + y, 1.75, 0.96, PRIMA_FRAME, PRIMA_GLASS)
	kit_shade(0.16, width - 0.16, _g + 26.08, 0.21, PRIMA_WALL)


# --- Pasaż Saski and Grzybowska Park, Grzybowska Street ---------------------------------------

const PASAZ_SASKI_WALL := Color("#e1ddd0")
const PASAZ_SASKI_ACCENT := Color("#8f8880")
const PASAZ_SASKI_FRAME := Color("#437e77")
const PASAZ_SASKI_GLASS := Color("#527676")
const PASAZ_SASKI_BASE := Color("#777973")
const PASAZ_SASKI_COURT := Color("#797871")
const PASAZ_SASKI_DECK := Color("#99918a")
const PASAZ_SASKI_ROOF := Color("#b3a69b")
const PASAZ_SASKI_COURT_CAP := Color("#668480")


## The retail deck spans the plot. The flats rise around an open court above it.
func _build_pasaz_saski(site: Dictionary) -> void:
	var deck: PackedVector2Array = kit_ccw(site["zone"][0])
	_g = _ground_under(deck)
	_mode = M_STONE
	var origin := Vector2(-1658.0, -330.8)
	kit_front(origin, origin + Vector2(0.967, -0.255))
	_prism(deck, _g - 1.1, _g + 5.2, PASAZ_SASKI_BASE, PASAZ_SASKI_COURT)
	var body := _lpoly([[0.6, -0.5], [8.0, -0.5], [8.0, 0.7], [30.0, 0.7],
		[32.1, -0.7], [33.1, -3.0], [35.0, -5.5], [38.0, -7.7], [41.2, -9.3],
		[41.3, -32.6], [40.2, -33.4], [40.0, -47.4], [21.0, -47.7],
		[18.5, -45.6], [18.6, -40.2], [19.5, -36.8], [22.0, -34.3], [25.3, -33.3],
		[24.2, -19.4], [11.7, -16.9], [9.7, -19.4], [6.3, -20.9], [3.0, -20.5], [0.7, -18.3]])
	_prism(kit_ccw(body), _g + 5.2, _g + 22.8, PASAZ_SASKI_WALL, PASAZ_SASKI_DECK)
	_pasaz_saski_terraces()
	_pasaz_saski_flats(body)
	_pasaz_saski_retail(site["zone"][0])
	_collide(deck)


## Three terraces wrap the bend. The crown has two flat roofs with a diagonal joint.
func _pasaz_saski_terraces() -> void:
	var first := _lpoly([[3.7, -2.5], [29.4, -1.4], [32.4, -3.8], [35.7, -7.3],
		[39.7, -10.1], [39.6, -37.3], [25.4, -38.4], [23.2, -34.1], [25.9, -17.3],
		[11.7, -17.8], [5.1, -16.2], [3.7, -12.5]])
	var middle := _lpoly([[8.9, -4.4], [29.7, -3.6], [34.1, -6.4], [37.3, -10.8],
		[37.8, -36.8], [24.8, -36.3], [24.2, -29.9], [25.9, -16.9], [9.2, -16.0]])
	var upper := _lpoly([[13.7, -6.2], [28.3, -5.5], [33.2, -8.4], [35.3, -11.3],
		[35.9, -33.5], [24.9, -33.3], [25.5, -15.1], [13.7, -15.3]])
	_prism(kit_ccw(first), _g + 22.8, _g + 26.0, PASAZ_SASKI_WALL, PASAZ_SASKI_DECK)
	_prism(kit_ccw(middle), _g + 26.0, _g + 32.4, PASAZ_SASKI_WALL, PASAZ_SASKI_DECK)
	_prism(kit_ccw(upper), _g + 32.4, _g + 35.6, PASAZ_SASKI_WALL, PASAZ_SASKI_ROOF)
	var south := _lpoly([[15.1, -7.2], [27.8, -6.6], [32.0, -9.1],
		[25.9, -14.4], [15.1, -14.1]])
	var east := _lpoly([[32.5, -9.7], [34.1, -11.7], [34.7, -32.4],
		[26.4, -32.2], [26.8, -15.1]])
	_prism(kit_ccw(south), _g + 35.6, _g + 38.8, PASAZ_SASKI_WALL, PASAZ_SASKI_ROOF)
	_prism(kit_ccw(east), _g + 35.6, _g + 38.8, PASAZ_SASKI_WALL, PASAZ_SASKI_ROOF)
	_lbox(11.1, -12.0, 1.8, 3.1, _g + 32.4, _g + 34.9, PASAZ_SASKI_WALL, M_STONE, PASAZ_SASKI_DECK)
	for at: Vector2 in [Vector2(5.7, -18.2), Vector2(21.5, -41.0)]:
		var cap := _rect(at.x, at.y, 2.1, 1.7)
		_frustum(cap, _g + 22.8, _ring_out(cap, -0.45), _g + 24.2,
				PASAZ_SASKI_COURT_CAP, PASAZ_SASKI_COURT_CAP)

	# Wrap the occupied sides of every setback and leave small mechanical walls solid.
	_pasaz_saski_setback(first, {0: [2, 1, 1, 2, 1, 1], 2: [1], 4: [2, 1, 1, 2, 1, 1, 1]}, 22.8, 1)
	_pasaz_saski_setback(middle, {0: [2, 1, 1, 2, 1, 1], 1: [1], 3: [1, 2, 1, 1, 2, 1, 1]}, 26.0, 2)
	_pasaz_saski_setback(upper, {0: [2, 1, 1, 1], 1: [1], 3: [1, 2, 1, 1, 2, 1]}, 32.4, 1)
	_pasaz_saski_setback(south, {0: [1, 2, 1, 1], 1: [1], 4: [1, 1]}, 35.6, 1)
	_pasaz_saski_setback(east, {1: [1, 1, 2, 1, 1], 2: [1, 1]}, 35.6, 1)


## The three street balcony stacks stand proud of the cream wall.
func _pasaz_saski_flats(body: PackedVector2Array) -> void:
	var street := {
		0: [2.1], 2: [1, 1, 2.35, 1, 1, 0.82], 6: [1.55],
		8: [1, 1, 2.1, 1, -0.75, 1, 1], 10: [1.7, 1, 1, 1],
		23: [1, 1, 1.7, -0.8],
	}
	for i in body.size():
		var a := body[i]
		var b := body[(i + 1) % body.size()]
		var w := kit_front_out(a, b, _out(body, a, b))
		if w < 2.9:
			continue
		kit_night("flats_warm", 22.8)
		kit_flat(5.8)
		if not street.has(i):
			var cols := _spread(0.0, w, maxi(1, int(w / 3.2)))
			kit_panes(cols, [_g + 7.45, _g + 10.65, _g + 13.85, _g + 17.05, _g + 20.25],
					1.22, 1.36, PASAZ_SASKI_GLASS)
			continue
		var rhythm: Array = street[i]
		var cols := kit_rhythm(0.3, w - 0.3, rhythm)
		var slot := 0
		for module: float in rhythm:
			if module < 0:
				continue
			var u := cols[slot]
			slot += 1
			var projection := i in [0, 2, 6] and module >= 1.55
			var loggia := not projection and module >= 1.7
			for row in 5:
				var y := _g + 6.72 + row * 3.2
				if projection:
					var half := minf(w * 0.43, 2.65 if i in [0, 2] else 2.0)
					kit_balcony_run(u - half, u + half, y + 0.08, Rail.SOLID,
							PASAZ_SASKI_ACCENT, PASAZ_SASKI_DECK, 1.18, PASAZ_SASKI_WALL)
					kit_casement(u, y + 0.17, 2.10, half * 0.79, PASAZ_SASKI_FRAME,
							PASAZ_SASKI_GLASS, Bars.MULLION, false)
				elif loggia:
					kit_loggia(u, y, 2.43, minf(1.6, w * 0.41), Rail.SOLID,
							PASAZ_SASKI_ACCENT, PASAZ_SASKI_WALL, PASAZ_SASKI_GLASS)
				else:
					kit_casement(u, y + 0.62, 1.42, 0.69, PASAZ_SASKI_FRAME,
							PASAZ_SASKI_GLASS, Bars.NONE, false)
		kit_shade(0.08, w - 0.08, _g + 22.77, 0.25, PASAZ_SASKI_WALL)
		if i in [0, 2, 8]:
			kit_night("retail_podium")
			kit_ribbon(0.21, w - 0.21, _g + 5.35, 0.74, 1.75, PASAZ_SASKI_FRAME, PASAZ_SASKI_GLASS)
		if i == 8:
			var stair := kit_rhythm(0.4, w - 0.4, [-5.1, 0.75, -2.0])[0]
			kit_night("glass_lantern", 22.8)
			kit_stair_strip(stair, _g + 6.83, _g + 22.22, 0.36,
					PASAZ_SASKI_FRAME, Color("#a19a82"), 3.2)


func _pasaz_saski_setback(ring: PackedVector2Array, fronts: Dictionary, bottom: float, floors: int) -> void:
	for i: int in fronts:
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var w := kit_front_out(a, b, _out(ring, a, b))
		kit_night("flats_warm", bottom + 3.2 * floors)
		kit_flat(5.8)
		var cols := kit_rhythm(0.4, w - 0.4, fronts[i])
		for row in floors:
			var y := _g + bottom + 0.65 + row * 3.2
			kit_casements(cols, [y], 1.53, minf(w * 0.27, 0.65), PASAZ_SASKI_FRAME,
					PASAZ_SASKI_GLASS, Bars.NONE, false)
		kit_shade(0.10, w - 0.10, _g + bottom + 3.2 * floors - 0.06, 0.16, PASAZ_SASKI_WALL)


## The glazed shops sit below the turquoise entrance letters on Grzybowska.
func _pasaz_saski_retail(deck: PackedVector2Array) -> void:
	var fronts := {9: [1, 1, -1.2, 1, 1], 10: [1], 12: [1], 13: [1], 24: [1, -1, 1, 1]}
	for i: int in fronts:
		var a := deck[i]
		var b := deck[(i + 1) % deck.size()]
		var w := kit_front_out(a, b, _out(deck, a, b))
		kit_night("retail_podium")
		var cols := kit_rhythm(0.16, w - 0.16, fronts[i])
		for u in cols:
			kit_shopfront(u, _g + 0.13, _g + 3.46, minf(1.43, w * 0.40),
					PASAZ_SASKI_FRAME, PASAZ_SASKI_GLASS, PASAZ_SASKI_ACCENT)
		kit_shade(0.06, w - 0.06, _g + 5.14, 0.28, PASAZ_SASKI_BASE)
		if i == 9:
			kit_lobby(w * 0.41, w * 0.60, 3.42, Color("#bba388"))
			var word := "PASAŻ SASKI"
			var pixel := 0.21
			var left := (w - PixelFont.width(word) * pixel) * 0.5
			PixelFont.each_pixel(word, 0, func(x: int, row: int) -> void:
				var y := _g + 4.96 - row * 0.130
				_kquad(left + x * pixel, left + (x + 1) * pixel, y - 0.130, y,
						0.17, Color("#77e8cc"), M_LAMP))


const GRZYBOWSKA_PARK_STONE := Color("#c9beab")
const GRZYBOWSKA_PARK_GLASS := Color("#67808b")
const GRZYBOWSKA_PARK_FRAME := Color("#41494c")
const GRZYBOWSKA_PARK_DECK := Color("#a79f94")
const GRZYBOWSKA_PARK_RIM := Color("#545c60")
const GRZYBOWSKA_PARK_PLANT := Color("#6b6d70")


## One common office floor plate, bowed along the street and square at the garden wing.
func _build_grzybowska_park(site: Dictionary) -> void:
	var body: PackedVector2Array = site["zone"][0]
	_g = _ground_under(body)
	_mode = M_STONE
	var base := kit_ccw(_largest(Geometry2D.offset_polygon(body, -1.1, Geometry2D.JOIN_MITER)))
	_prism(base, _g - 1.25, _g + 4.2, GRZYBOWSKA_PARK_RIM, Color.TRANSPARENT)
	_soffit(kit_ccw(body), _g + 4.2, GRZYBOWSKA_PARK_RIM)
	for i in body.size():
		var a := body[i]
		var b := body[(i + 1) % body.size()]
		var street := i >= 10 and i <= 18
		var colour := GRZYBOWSKA_PARK_GLASS if street else GRZYBOWSKA_PARK_STONE
		_wall(a, b, _g + 4.2, _g + 29.08, _out(body, a, b), colour)
	# The roof sweeps out over the street and rounds the northeast end.
	var overhang := _ring_out(body, 1.15)
	var roof := body.duplicate()
	for i in range(10, 20):
		roof[i] = overhang[i]
	_prism(kit_ccw(roof), _g + 29.08, _g + 29.6, GRZYBOWSKA_PARK_RIM, GRZYBOWSKA_PARK_DECK)
	_soffit(kit_ccw(roof), _g + 29.08, GRZYBOWSKA_PARK_RIM)
	_grzybowska_park_plant()
	_grzybowska_park_fronts(body, roof)
	_grzybowska_park_entry(base)
	_collide(base)


## The equipment sits behind a recessed angular screen, with two large banks on the rear wing.
func _grzybowska_park_plant() -> void:
	var origin := Vector2(-1631.1, -300.6)
	kit_front(origin, origin + Vector2(0.894, -0.448))
	var enclosure := _lpoly([[6.7, 4.1], [19.0, 1.9], [37.0, 2.3], [50.8, 3.3],
		[54.7, 5.1], [53.0, 13.0], [51.6, 18.6], [53.3, 32.5], [34.5, 29.4],
		[36.3, 16.1], [5.1, 10.1]])
	_prism(kit_ccw(enclosure), _g + 29.6, _g + 30.85, GRZYBOWSKA_PARK_RIM, GRZYBOWSKA_PARK_PLANT)
	_lbox(30.5, 7.4, 10.7, 1.1, _g + 30.85, _g + 31.8, Color("#949690"))
	for at: Vector2 in [Vector2(41.0, 24.3), Vector2(48.3, 25.3)]:
		_lbox(at.x, at.y, 2.0, 3.7, _g + 30.85, _g + 32.0, Color("#929391"))


## The curved north front has continuous vision glass. Pale piers divide the rear window fields.
func _grzybowska_park_fronts(body: PackedVector2Array, roof: PackedVector2Array) -> void:
	# One count per chord from the west bookend to the short glazed return.
	var street_bays := [[4, 5], [3, 5], [6], [5], [1], [1], [1], [1], [2, 3]]
	var stone_bays := {0: [1.2, 1, 1, 1, 1, -0.7, 1, 1],
		1: [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], 2: [1, 1, 1], 3: [1, 1, 1],
		7: [-2.8, 1, 1, -0.5], 9: [1], 21: [1]}
	for i in body.size():
		var a := body[i]
		var b := body[(i + 1) % body.size()]
		var w := kit_front_out(a, b, _out(body, a, b))
		kit_night("office_rows", 29.6)
		if i >= 10 and i <= 18:
			var groups: Array = street_bays[i - 10]
			var count: int = groups[0]
			if groups.size() == 2:
				count += groups[1]
			var bay := (w - 0.09) / count
			var centres := kit_rhythm(0.045, w - 0.045, groups)
			for k in groups.size():
				var half := float(groups[k]) * bay * 0.5 - (0.065 if groups.size() == 2 else 0.01)
				kit_curtain(centres[k] - half, centres[k] + half, _g + 4.32, _g + 28.94, bay, 3.52,
						GRZYBOWSKA_PARK_GLASS, GRZYBOWSKA_PARK_FRAME, GRZYBOWSKA_PARK_GLASS.lightened(0.31))
			kit_face(0.10)
			for row in range(1, 7):
				kit_shade(0.06, w - 0.06, _g + 4.32 + 3.517 * row + 0.22,
						0.2, GRZYBOWSKA_PARK_GLASS.lightened(0.25))
		elif i == 5:
			var rows := []
			for row in 7:
				rows.append(_g + 4.71 + row * 3.49)
			kit_panes(_spread(0.17, w - 0.17, 19), rows, 1.31, 2.68, GRZYBOWSKA_PARK_GLASS)
		elif stone_bays.has(i):
			var cols := kit_rhythm(0.24, w - 0.24, stone_bays[i])
			var half := 0.37 if i == 7 else 0.635
			for row in 7:
				kit_casements(cols, [_g + 4.49 + row * 3.51], 2.76, half, GRZYBOWSKA_PARK_FRAME,
						GRZYBOWSKA_PARK_GLASS.darkened(0.17), Bars.NONE, false)
	for i in range(10, 19):
		var a := roof[i]
		var b := roof[i + 1]
		var w := kit_front_out(a, b, _out(roof, a, b))
		kit_edge_line(Vector2(0.025, _g + 29.15), Vector2(w - 0.025, _g + 29.15),
				Color("#efba6a"), 0.135)


func _grzybowska_park_entry(base: PackedVector2Array) -> void:
	for i: int in [2, 16, 17, 18, 19]:
		var a := base[i]
		var b := base[(i + 1) % base.size()]
		var w := kit_front_out(a, b, _out(base, a, b))
		kit_night("retail_podium")
		var rhythm := [1, 1] if i in [16, 17] else [1]
		var half := minf(4.7, (w - 0.42) / (2 * rhythm.size()) - 0.40)
		for u in kit_rhythm(0.21, w - 0.21, rhythm):
			kit_shopfront(u, _g + 0.16, _g + 3.38, half, GRZYBOWSKA_PARK_FRAME,
					GRZYBOWSKA_PARK_GLASS.darkened(0.10), GRZYBOWSKA_PARK_STONE)
		if i == 17:
			kit_lobby(w * 0.37, w * 0.63, 3.31, Color("#b8a28a"))
		kit_shade(0.08, w - 0.08, _g + 4.18, 0.095, GRZYBOWSKA_PARK_RIM)
const SAD_51A_ORIGIN := Vector2(-2637.8, -377.2)
const SAD_51A_AXIS := Vector2(0.9274, -0.3740)
const SAD_51A_WALL := Color("#d7cdbb")
const SAD_51A_ATTIC := Color("#5d5055")
const SAD_51A_FRAME := Color("#474347")
const SAD_51A_GLASS := Color("#46535e")
const SAD_51A_STREET_ROOF := Color("#6c5f68")
const SAD_51A_TILE := Color("#955c57")
const SAD_51A_DECK := Color("#574d50")
const SAD_51A_PODIUM := 5.6
const SAD_51A_SHOULDER := 22.2


func _build_sad_rejonowy_ogrodowa(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	kit_front(SAD_51A_ORIGIN, SAD_51A_ORIGIN + SAD_51A_AXIS)

	var front := [
		[0.0, 0.0], [4.8, 0.0], [4.8, 2.0], [10.8, 2.0], [10.8, 0.2], [16.6, 0.2],
		[16.6, 2.0], [22.1, 2.0], [22.1, 0.0], [26.7, 0.0],
	]
	var west_rear := Vector2(-0.3, 28.0)
	var east_rear := Vector2(27.2, 29.5)
	var west_join := [lerpf(0.0, west_rear.x, 16.1 / west_rear.y), 16.1]
	var east_join := [lerpf(26.7, east_rear.x, 16.1 / east_rear.y), 16.1]
	var west_corner := [west_rear.x, west_rear.y]
	var east_corner := [east_rear.x, east_rear.y]
	var podium := _lpoly(front + [east_corner, west_corner])
	var street := _lpoly(front + [east_join, west_join])
	_prism(podium, _g - 0.7, _g + SAD_51A_PODIUM, SAD_51A_WALL, Color.TRANSPARENT)
	_prism(street, _g + SAD_51A_PODIUM, _g + SAD_51A_SHOULDER, SAD_51A_WALL, Color.TRANSPARENT)
	_collide(podium)

	var west := _lpoly([
		west_join, [5.5, 16.1], [5.5, 20.7], [7.0, 20.7], [7.0, 28.4], west_corner,
	])
	var east := _lpoly([
		[21.2, 16.1], east_join, east_corner, [20.0, 29.1], [20.0, 20.7], [21.2, 20.7],
	])
	var deck := _lpoly([
		[5.5, 16.1], [21.2, 16.1], [21.2, 20.7], [20.0, 20.7],
		[20.0, 29.1], [7.0, 28.4], [7.0, 20.7], [5.5, 20.7],
	])
	_prism(west, _g + SAD_51A_PODIUM, _g + 27.4, SAD_51A_WALL, SAD_51A_DECK)
	_prism(east, _g + SAD_51A_PODIUM, _g + 27.7, SAD_51A_WALL, SAD_51A_DECK)
	_cap(deck, _g + SAD_51A_PODIUM, Color("#aca89d"))
	_hip(16.8, 24.9, 0.75, 2.0, _g + SAD_51A_PODIUM, 1.5, SAD_51A_TILE)

	_sad_51a_attic()
	# The cream ends project through the charcoal street tier.
	_lbox(2.2, 1.03, 2.2, 1.07, _g + SAD_51A_SHOULDER, _g + 25.4, SAD_51A_WALL, M_STONE, SAD_51A_DECK)
	_lbox(24.6, 1.03, 2.1, 1.07, _g + SAD_51A_SHOULDER, _g + 25.4, SAD_51A_WALL, M_STONE, SAD_51A_DECK)
	_lbox(24.0, 17.85, 2.77, 3.72, _g + 26.6, _g + 32.2, SAD_51A_WALL)
	_hip(24.0, 17.85, 2.77, 3.72, _g + 32.2, 1.6, SAD_51A_TILE)
	var street_eave := PackedVector2Array([_w(0.0, 0.04), _w(26.7, 0.04)])
	var yard_eave := PackedVector2Array([_w(5.62, 16.1), _w(21.06, 16.1)])
	_sad_51a_street(street)
	_sad_51a_attic_bays(street_eave[1], street_eave[0], SAD_51A_ATTIC, 4.55, 1.01)
	_sad_51a_attic_bays(yard_eave[0], yard_eave[1], SAD_51A_TILE, 0.16, 0.90)
	_sad_51a_yard(yard_eave, west, east)


## The seven lower bays follow the three inset panels and the projecting end piers.
func _sad_51a_street(street: PackedVector2Array) -> void:
	var rows := [_g + 1.14, _g + 4.58, _g + 8.20, _g + 11.82, _g + 15.44, _g + 19.06]
	var rhythm := [[1.15], [1, 1], [1], [1, 1], [1.15]]
	for part in rhythm.size():
		var i := part * 2
		var a := street[i]
		var b := street[i + 1]
		var width := kit_front_out(a, b, _out(street, a, b))
		kit_night("public_dark", SAD_51A_SHOULDER)
		var columns := kit_rhythm(0.18, width - 0.18, rhythm[part])
		var h := 1.83
		var hw := 0.77 if part in [0, 4] else 0.72
		if part == 2:
			kit_casements(columns, rows.slice(1), h, hw, SAD_51A_FRAME, SAD_51A_GLASS,
					Bars.MULLION, true)
			var u: float = columns[0]
			kit_gateway(u, _g + 0.10, 2.62, 1.13, SAD_51A_FRAME, false)
			var lobby := Color("#a7957e")
			kit_lobby(u - 1.02, u - 0.04, 2.51, lobby)
			kit_lobby(u + 0.04, u + 1.02, 2.51, lobby)
			kit_canopy(u, _g + 3.57, 1.44, 0.72, SAD_51A_FRAME, SAD_51A_WALL)
			kit_shade(0.15, u - 1.48, _g + 0.77, 0.33, SAD_51A_WALL)
			kit_shade(u + 1.48, width - 0.15, _g + 0.77, 0.33, SAD_51A_WALL)
		else:
			kit_casements(columns, rows, h, hw, SAD_51A_FRAME, SAD_51A_GLASS, Bars.MULLION, true)
			kit_shade(0.15, width - 0.15, _g + 0.77, 0.33, SAD_51A_WALL)
		kit_shade(0.15, width - 0.15, _g + SAD_51A_SHOULDER - 0.06, 0.24, SAD_51A_WALL)
		if part in [0, 4]:
			kit_face(0.04)
			kit_casement(columns[0], _g + 22.98, 1.57, hw, SAD_51A_FRAME, SAD_51A_GLASS,
					Bars.MULLION, true)


## Vertical cheeks let the attic glazing sit in the two steep roof faces.
func _sad_51a_attic_bays(a: Vector2, b: Vector2, colour: Color, margin: float, run: float) -> void:
	var width := kit_front(a, b)
	kit_night("public_dark", 28.5)
	var columns := kit_rhythm(margin, width - margin, [1, 1, 1, 1, 1])
	for row: float in [22.95, 25.94]:
		kit_face(-(row - SAD_51A_SHOULDER) * run / 6.3 + 0.045)
		for u: float in columns:
			kit_wall(u - 0.81, u + 0.81, _g + row - 0.17, _g + row + 1.95, colour)
			kit_casement(u, _g + row, 1.70, 0.59, SAD_51A_FRAME, SAD_51A_GLASS,
					Bars.MULLION, true, colour.lightened(0.31))


func _sad_51a_yard(eave: PackedVector2Array, west: PackedVector2Array, east: PackedVector2Array) -> void:
	var width := kit_front(eave[0], eave[1])
	kit_night("public_dark", SAD_51A_SHOULDER)
	var rows := [_g + 6.30, _g + 9.48, _g + 12.68, _g + 15.88, _g + 19.08]
	kit_casements(_spread(0.6, width - 0.6, 5), rows, 1.85, 0.66, SAD_51A_FRAME,
			SAD_51A_GLASS.darkened(0.12), Bars.NONE, false)
	var inner_walls := [[west[1], west[2]], [west[3], west[4]], [east[3], east[4]], [east[5], east[0]]]
	for i in inner_walls.size():
		var a: Vector2 = inner_walls[i][0]
		var b: Vector2 = inner_walls[i][1]
		width = kit_front(b, a)
		kit_night("public_dark", 27.7)
		kit_panes(_spread(0.38, width - 0.38, 1 if i in [0, 3] else 2),
				rows + [_g + 22.3, _g + 25.03], 1.03, 1.64, SAD_51A_GLASS)


## The two steep attic faces run into a shallow pitched roof over the full street range.
func _sad_51a_attic() -> void:
	var profile := [
		Vector2(0.04, SAD_51A_SHOULDER), Vector2(1.05, 28.5), Vector2(9.3, 31.9),
		Vector2(15.2, 28.5), Vector2(16.1, SAD_51A_SHOULDER),
	]
	var colours := [SAD_51A_ATTIC, SAD_51A_STREET_ROOF, SAD_51A_TILE, SAD_51A_TILE]
	var ends: Array[PackedVector3Array] = []
	for u: float in [-0.11, 26.9]:
		var points := PackedVector3Array()
		for level: Vector2 in profile:
			var p := _w(u, level.x)
			points.append(Vector3(p.x, _g + level.y, p.y))
		ends.append(points)
	var west := ends[0]
	var east := ends[1]
	for i in colours.size():
		var n := (west[i + 1] - west[i]).cross(east[i] - west[i]).normalized()
		_quad(west[i], east[i], east[i + 1], west[i + 1], n, colours[i])
	var end_normal := Vector3(_a.x, 0.0, _a.y)
	for i in range(1, profile.size() - 1):
		_tri(west[0], west[i], west[i + 1], -end_normal, SAD_51A_WALL,
				Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, -1.0)
		_tri(east[0], east[i], east[i + 1], end_normal, SAD_51A_WALL,
				Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, -1.0)


# --- Metropoint Office (docs/landmarks/specs/metropoint.md) ------------------------------------

const METROPOINT_WALL := Color("#506775")
const METROPOINT_BASE := Color("#414d56")
const METROPOINT_ROOF := Color("#626870")
const METROPOINT_TERRACE := Color("#69765c")
const METROPOINT_FIN := Color("#adb7ba")
const METROPOINT_FRAME := Color("#303b43")
const METROPOINT_GLASS := Color("#75909f")
const METROPOINT_LOBBY := Color("#938b7e")
const METROPOINT_KAROLKOWA := [1, 1, 2, 2, 2, 2, 1, 1]
const METROPOINT_HRUBIESZOWSKA := [2, 2, 1, 1, 2, 2]
const METROPOINT_LANE := [1, 2, 2, 2, 2, 1]


## The wide lower plate steps first at the south end, then back from the east patio.
func _build_metropoint(site: Dictionary) -> void:
	var origin := Vector2(-3063.0, 354.6)
	kit_front(origin, origin + Vector2(0.984, -0.178))
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var base := _lpoly([[1.1, 1.0], [35.1, 1.0], [35.1, 12.1], [21.6, 12.1],
		[21.6, 23.8], [23.5, 23.8], [23.5, 39.0], [7.7, 39.9], [7.3, 32.1], [1.1, 32.3]])
	var first := _lpoly([[0.55, 0.6], [35.6, 0.6], [35.6, 14.1], [22.6, 14.1],
		[22.6, 24.0], [24.1, 24.0], [24.1, 39.6], [7.2, 40.5], [6.8, 32.6], [0.55, 33.0]])
	var shoulder := _lpoly([[0.0, 0.0], [36.1, 0.0], [36.1, 16.0], [23.2, 16.1],
		[23.2, 24.2], [24.7, 24.2], [24.7, 40.1], [6.8, 41.1], [6.2, 33.2], [0.0, 33.5]])
	var fifth := _lpoly([[0.35, 0.45], [35.55, 0.45], [35.55, 15.65], [22.85, 15.75],
		[22.85, 32.25], [0.35, 32.9]])
	var upper := _lpoly([[0.85, 0.95], [22.0, 0.95], [22.0, 31.3], [0.85, 32.0]])
	_prism(base, _g - 0.9, _g + 3.7, METROPOINT_BASE, Color.TRANSPARENT)
	_prism(first, _g + 3.7, _g + 7.4, METROPOINT_WALL.darkened(0.1), Color.TRANSPARENT)
	_soffit(first, _g + 3.7, METROPOINT_BASE)
	_prism(shoulder, _g + 7.4, _g + 18.5, METROPOINT_WALL, METROPOINT_ROOF)
	_soffit(shoulder, _g + 7.4, METROPOINT_BASE)
	_prism(fifth, _g + 18.5, _g + 22.2, METROPOINT_WALL, METROPOINT_ROOF)
	_prism(upper, _g + 22.2, _g + 40.7, METROPOINT_WALL, METROPOINT_ROOF)
	# The green roofs occupy the broad terraces inside their grey deck edges.
	_lbox(15.6, 36.45, 8.35, 2.7, _g + 18.5, _g + 18.62, METROPOINT_TERRACE, M_STONE, METROPOINT_TERRACE)
	_lbox(28.95, 8.1, 5.95, 7.0, _g + 22.2, _g + 22.32, METROPOINT_TERRACE, M_STONE, METROPOINT_TERRACE)
	_collide(base)
	_metropoint_office_faces(first, 3.7, 7.4, {
		0: METROPOINT_LANE, 1: [1, 2, 1], 2: [2, 1, 2], 5: [1, 2, 2, 1],
		6: METROPOINT_HRUBIESZOWSKA,
		9: [1, 1, 2, 2, 2, -2, 1, 1]})
	_metropoint_office_faces(shoulder, 7.4, 18.5, {
		0: METROPOINT_LANE, 1: [1, 2, 2, 1], 2: [2, 1, 2], 3: [1, 2, 1],
		5: [1, 2, 2, 1], 6: METROPOINT_HRUBIESZOWSKA, 7: [1, 2, 1],
		8: [1, 1], 9: METROPOINT_KAROLKOWA})
	_metropoint_office_faces(fifth, 18.5, 22.2, {
		0: METROPOINT_LANE, 1: [1, 2, 2, 1], 2: [2, 1, 2], 3: [1, 2, 2, 1],
		4: [2, 1, 1, 2], 5: METROPOINT_KAROLKOWA})
	_metropoint_office_faces(upper, 22.2, 40.7, {
		0: METROPOINT_LANE, 1: [1, 2, 2, 2, 1], 2: METROPOINT_HRUBIESZOWSKA, 3: METROPOINT_KAROLKOWA})
	_metropoint_entry(base, first)


## Broad glass groups and narrow returns keep the same mullion spacing within each office tier.
func _metropoint_office_faces(ring: PackedVector2Array, low: float, high: float, rhythms: Dictionary) -> void:
	for i: int in rhythms:
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		var weights: Array = rhythms[i]
		var units := 0.0
		for weight: int in weights:
			units += absf(weight)
		var module := (width - 0.46) / units
		var centers := kit_rhythm(0.23, width - 0.23, weights)
		kit_night("office_rows", high)
		var runs: Array[Vector2] = [Vector2(0.23, width - 0.23)]
		if weights.has(-2):
			# The first Karolkowa tier leaves this two-module gap over the lobby.
			var gap_mid := kit_rhythm(0.23, width - 0.23, METROPOINT_KAROLKOWA)[5]
			runs = [Vector2(0.23, gap_mid - module), Vector2(gap_mid + module, width - 0.23)]
		for run in runs:
			kit_curtain(run.x, run.y, _g + low + 0.12, _g + high - 0.22, module, 3.7,
					METROPOINT_GLASS, METROPOINT_WALL.darkened(0.18), METROPOINT_FRAME)
		if width < 9.0:
			continue  # the short recess returns have straight mullions without the projecting fins
		var group := 0
		for count: int in weights:
			if count < 0:
				continue
			var u := centers[group]
			group += 1
			var half := module * count * 0.5
			kit_face(0.09)
			kit_lesenes(u - half + 0.05, u - half + 0.05, _g + low + 0.24,
					_g + high - 0.26, 1, METROPOINT_FIN, minf(module * 0.18, 0.27))
			kit_face(0.0)
		kit_shade(0.24, width - 0.24, _g + high - 0.015, 0.14, METROPOINT_WALL)


## The glass above the entrance continues over the signed step between the first two plates.
func _metropoint_entry(base: PackedVector2Array, first: PackedVector2Array) -> void:
	var width := kit_front_out(first[9], first[0], _out(first, first[9], first[0]))
	var mid := kit_rhythm(0.23, width - 0.23, METROPOINT_KAROLKOWA)[5]
	kit_crown_band(_g + 3.85, _g + 7.18, METROPOINT_LOBBY, mid - 2.35, mid + 2.35)
	kit_face(0.14)
	kit_lesenes(mid - 2.20, mid + 2.20, _g + 3.85, _g + 7.18, 4, METROPOINT_FIN, 0.12)

	for i: int in [1, 5]:
		var a := base[i]
		var b := base[i + 1]
		width = kit_front_out(a, b, _out(base, a, b))
		kit_night("office_rows", 3.7)
		kit_shop_band(0.55, width - 0.55, _g + 0.23, _g + 2.72, 3.55, METROPOINT_GLASS)

	for i: int in [0, 6, 9]:
		var a := base[i]
		var b := base[(i + 1) % base.size()]
		width = kit_front_out(a, b, _out(base, a, b))
		kit_night("office_rows", 3.7)
		var shops := [0.2, 0.49, 0.82] if i != 9 else [0.15, 0.40]
		for fraction: float in shops:
			kit_shopfront(width * fraction, _g + 0.2, _g + 2.76, minf(width * 0.11, 3.6),
					METROPOINT_FRAME, METROPOINT_GLASS, METROPOINT_BASE)
		if i != 9:
			continue
		mid = kit_rhythm(0.23, width - 0.23, METROPOINT_KAROLKOWA)[5]
		kit_lobby(mid - 2.55, mid + 2.55, 2.99, METROPOINT_LOBBY)
		kit_face(0.14)
		kit_lesenes(mid - 2.55, mid + 2.55, _g + 0.12, _g + 2.99, 5, METROPOINT_FRAME, 0.11)
		kit_face(0.0)
		const WORD := "BIURA 6B"
		const PITCH := 0.083
		var left := mid - PixelFont.width(WORD) * PITCH * 0.5
		PixelFont.each_pixel(WORD, 0, func(x: int, row: int) -> void:
			var u := left + x * PITCH
			var y := _g + 3.09 + (PixelFont.BODY + 6 - row) * PITCH
			_kquad(u, u + PITCH, y, y + PITCH, 0.17, Color("#fff1d2"), M_LAMP))


# --- Mazowiecki Instytut Kultury (docs/landmarks/specs/mik.md) -------------------------------

const MIK_ORIGIN := Vector2(-1779.6, -719.3)
const MIK_AXIS := Vector2(0.8643, -0.5030)
const MIK_WALL := Color("#e1dfd5")
const MIK_STONE := Color("#aaa291")
const MIK_SASH := Color("#f7f5ef")
const MIK_GLASS := Color("#66747f")
const MIK_ROOF := Color("#6b7776")
const MIK_HALL_ROOF := Color("#464951")
const MIK_EAVE := 10.9


## The old hospital range, with the curved auditorium and low connection on the yard side.
func _build_mik(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	kit_front(MIK_ORIGIN, MIK_ORIGIN + MIK_AXIS)
	var foot := _g - 0.85
	var eave := _g + MIK_EAVE
	var range_ring := _lpoly([[0.0, -15.05], [48.7, -15.05], [48.7, 0.0], [30.35, 0.0],
			[30.35, 0.6], [18.42, 0.6], [18.42, 0.0], [0.0, 0.0]])
	# The cream wash reaches the shallow risalit. The two long wings keep their ordinary stone.
	var run := 0.0
	for i in range_ring.size():
		var a := range_ring[i]
		var b := range_ring[(i + 1) % range_ring.size()]
		if i == 4:
			kit_flood(FLOOD_CREAM)
		_wall(a, b, foot, eave, _out(range_ring, a, b), MIK_WALL, run)
		_flood = false
		run += a.distance_to(b)
	_hip(24.35, -7.525, 24.5, 7.68, eave, 5.52, MIK_ROOF)
	_mik_rooflights(eave)

	var hall := kit_ccw(_lpoly([[14.31, -15.01], [34.15, -15.01], [33.6, -18.0],
			[32.08, -21.13], [29.55, -23.53], [26.75, -24.7], [21.73, -24.61],
			[18.91, -23.36], [16.54, -21.27], [14.87, -18.19]]))
	_prism(hall, foot, _g + 6.55, MIK_WALL, MIK_HALL_ROOF)
	_parapet(hall, _g + 6.55, 0.25, MIK_WALL)
	_prism(_lpoly([[21.73, -24.55], [26.75, -24.55], [27.07, -31.8], [21.83, -31.95]]),
			foot, _g + 4.0, MIK_WALL, MIK_HALL_ROOF.lightened(0.08))

	# The four Tuscan supports keep the signed terrace and its original collision rings.
	var terrace := _lrect(Rect2(18.63, 0.55, 11.5, 3.85))
	kit_flood(FLOOD_CREAM)
	_prism(terrace, _g + 5.25, _g + 5.8, MIK_WALL, Color("#9b9081"))
	_soffit(terrace, _g + 5.25, MIK_WALL.darkened(0.1))
	for u: float in [19.25, 22.66, 26.10, 29.51]:
		kit_column(u, 3.8, _g + 0.58, _g + 5.25, MIK_WALL, 0.46)
		_collide(kit_ccw(_circle(_w(u, 3.8), 0.46, 8)))
	_flood = false
	_collide(outline)

	var pediment := _w(24.385, 0.6)
	kit_front(pediment, _w(24.385, 1.6))
	_gable(0.0, -4.6, 0.0, 5.965, eave, 2.2, MIK_WALL, MIK_ROOF, false)
	_mik_facades(range_ring, hall)


## Four lights on the long rear slope of the restored hip.
func _mik_rooflights(eave: float) -> void:
	var rise_per_m := 5.52 / 7.53
	var normal := Vector3(-_b.x * rise_per_m, 1.0, -_b.y * rise_per_m).normalized()
	for u: float in [10.6, 18.4, 26.0, 37.2]:
		var a := _w(u - 0.38, -11.3)
		var b := _w(u + 0.38, -11.3)
		var c := _w(u + 0.38, -10.11)
		var d := _w(u - 0.38, -10.11)
		var low := eave + (15.205 - 11.3) * rise_per_m + 0.05
		var high := low + 1.19 * rise_per_m
		_quad(Vector3(a.x, low, a.y), Vector3(b.x, low, b.y),
				Vector3(c.x, high, c.y), Vector3(d.x, high, d.y), normal, Color("#8d9e99"))
	kit_chimney(33.0, -7.52, eave + 5.48, 0.58, MIK_STONE, 0.52)


## The stone elevations keep the three four-bay groups of the Elektoralna front.
func _mik_facades(range_ring: PackedVector2Array, hall: PackedVector2Array) -> void:
	var upper := _g + 6.74
	var lower := _g + 1.54
	kit_front(MIK_ORIGIN, MIK_ORIGIN + MIK_AXIS * 48.7)
	kit_night("public_dark", MIK_EAVE)
	for span: Vector3 in [Vector3(0.08, 18.34, 0.0), Vector3(18.47, 30.3, 0.6),
			Vector3(30.43, 48.62, 0.0)]:
		var central := span.z > 0.0
		kit_face(span.z)
		var bays := kit_rhythm(span.x, span.y, [-0.35, 1, 1, 1, 1, -0.35])
		for u in bays:
			kit_tenement_window(u, upper, 2.38, 0.68 if central else 0.76,
					MIK_SASH, MIK_STONE, Head.HOOD, MIK_GLASS, Bars.TEE)
			if not central:
				kit_casement(u, lower, 2.42, 0.76, MIK_SASH, MIK_GLASS, Bars.TEE, true, MIK_STONE)
		kit_ledge(span.x, span.y, _g + 10.54, 0.31, MIK_WALL.lightened(0.23), 0.23)
		kit_shade(span.x, span.y, _g + 10.53, 0.27, MIK_WALL)
		kit_ledge(span.x, span.y, _g + 5.52, 0.24, MIK_STONE, 0.18)
		kit_ledge(span.x, span.y, _g + 0.24, 0.48, MIK_STONE, 0.10)
	_mik_entrance()

	# Minor faces with tall pairs, and the rear windows above the auditorium.
	for i in [0, 1, 7]:
		var a := range_ring[i]
		var b := range_ring[(i + 1) % range_ring.size()]
		var width := kit_front_out(a, b, _out(range_ring, a, b))
		kit_night("public_dark", MIK_EAVE)
		kit_ledge(0.08, width - 0.08, _g + 10.54, 0.31, MIK_WALL.lightened(0.23), 0.23)
		kit_ledge(0.08, width - 0.08, _g + 5.52, 0.24, MIK_STONE, 0.15)
		var cols := _spread(1.25, width - 1.25, 12 if i == 0 else 2)
		if i == 0:
			kit_panes(cols, [upper], 1.36, 2.4, MIK_GLASS)
			kit_panes(cols.slice(0, 3) + cols.slice(9), [lower], 1.36, 2.4, MIK_GLASS, 0.05, false)
		else:
			kit_casements(cols, [lower, upper], 2.35, 0.63, MIK_SASH, MIK_GLASS, Bars.TEE)
	for i in hall.size():
		var a := hall[i]
		var b := hall[(i + 1) % hall.size()]
		var mid := (a + b) * 0.5 - MIK_ORIGIN
		var depth := mid.dot(Vector2(-MIK_AXIS.y, MIK_AXIS.x))
		if depth > -16.0 or depth < -24.0:
			continue  # The hip and the connector cover the two ends of the auditorium.
		var width := kit_front_out(a, b, _out(hall, a, b))
		kit_night("public_dark", 6.8)
		kit_casements([width * 0.5], [_g + 2.0], 2.75, 0.60, MIK_SASH, MIK_GLASS, Bars.TEE)


## Shallow stone stair, the balustrade above it, and the three openings under the terrace.
func _mik_entrance() -> void:
	var g := _g
	for i in 3:
		var projection := 0.37 * (3 - i)
		_kbox(18.48, 30.28, 0.57, 4.38 + projection, g + i * 0.1933, g + (i + 1) * 0.1933, MIK_STONE)
	kit_face(4.22)
	kit_attic(18.77, 29.99, g + 5.8, MIK_WALL, 0.92)
	kit_face(4.4)
	kit_letters("DOM KULTURY", 24.38, g + 5.34, 0.32, Color("#6e6557"))

	kit_face(0.60)
	var porch := kit_rhythm(19.35, 29.42, [1, 1.25, 1])
	for u: float in [porch[0], porch[2]]:
		kit_casement(u, g + 1.26, 2.80, 0.67, MIK_SASH, MIK_GLASS, Bars.TEE, true, MIK_STONE)
	var door := porch[1]
	kit_gateway(door, g + 0.58, 3.45, 0.99, MIK_STONE, false)
	kit_lobby(door - 0.84, door + 0.84, 3.83, Color("#a78256"), true)
	# The timber leaves mask the lobby up to the transom.
	_kquad(door - 1.01, door + 1.01, g + 0.09, g + 3.08, 0.75, Color("#5c4030"))
	kit_face(0.76)
	kit_lesenes(door, door, g + 0.61, g + 3.08, 1, Color("#342c26"), 0.08)
	for u: float in [door - 1.78, door + 1.78]:
		_kbox(u - 0.20, u + 0.20, 0.61, 0.93, g + 3.31, g + 3.87, Color("#4b4338"))
		kit_face(0.85)
		kit_edge_line(Vector2(u, g + 3.38), Vector2(u, g + 3.80), Color("#fff0c6"), 0.24)


# --- Kamienica Lejba Osnosa (docs/landmarks/specs/kamienica_osnosa.md) ------------------------

const OSNOS_ORIGIN := Vector2(-1835.8, 98.2)
const OSNOS_AXIS := Vector2(0.5136, -0.8581)
const OSNOS_WALL := Color("#aaa49a")
const OSNOS_BRICK := Color("#8c6957")
const OSNOS_FRAME := Color("#4d4740")
const OSNOS_ROOF := Color("#555253")
const OSNOS_YARD_ROOF := Color("#6e6460")


## Three connected masses leave the mapped court and the adjoining Ciepła house clear.
func _build_kamienica_osnosa(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	kit_front(OSNOS_ORIGIN, OSNOS_ORIGIN + OSNOS_AXIS)
	var foot := _g - 0.85
	var front := _lpoly([[-0.6, -15.02], [0.0, 0.0], [31.35, 0.0], [33.08, -0.22],
			[34.04, -0.56], [34.94, -1.21], [35.95, -2.05], [37.3, -3.65],
			[31.9, -15.25], [8.78, -13.76]])
	var ridge := _lpoly([[-0.26, -6.6], [-0.24, -5.95], [29.25, -5.95], [30.55, -5.96],
			[31.4, -5.96], [31.98, -5.99], [32.54, -6.03], [33.4, -6.08],
			[32.86, -7.24], [8.7, -6.6]])
	_prism(front, foot, _g + 20.6, OSNOS_WALL, Color.TRANSPARENT)
	_frustum(front, _g + 20.6, ridge, _g + 23.6, OSNOS_ROOF, OSNOS_ROOF)

	var shoulder := _lpoly([[31.9, -15.25], [37.3, -3.65], [44.64, -12.26], [33.4, -21.94]])
	var shoulder_ridge := _lpoly([[35.5, -11.4], [35.95, -11.1], [38.4, -15.3], [37.95, -15.6]])
	_prism(shoulder, foot, _g + 15.7, OSNOS_WALL.darkened(0.09), Color.TRANSPARENT)
	_frustum(shoulder, _g + 15.7, shoulder_ridge, _g + 18.7, OSNOS_ROOF, OSNOS_ROOF)

	var wing := _lpoly([[13.83, -38.81], [33.4, -21.94], [31.9, -15.25],
			[27.2, -19.2], [26.02, -18.84], [20.79, -22.7], [21.03, -23.66], [11.05, -32.37]])
	_osnos_court_wing(wing, foot)
	# The lane ends at the Twarda frontage. Recess the car wall just at the approach,
	# where the car's front corner overhangs the mapped outline as it turns in.
	var lane_clearance := _lrect(Rect2(16.5, -0.4, 1.5, 1.0))
	for ring: PackedVector2Array in Geometry2D.clip_polygons(outline, lane_clearance):
		_collide(ring)
	for u: float in [6.3, 16.8, 26.5]:
		kit_chimney(u, -6.23, _g + 23.32, 0.82, OSNOS_BRICK, 0.74)
	kit_chimney(17.65, -33.8, _g + 21.12, 0.88, OSNOS_BRICK, 0.72)
	kit_chimney(26.8, -25.72, _g + 21.09, 0.86, OSNOS_BRICK, 0.72)
	_osnos_facades(front, shoulder, wing)


## Weathered stone heads remain above the sealed sash pockets. Every pane stays dark.
func _osnos_facades(front: PackedVector2Array, shoulder: PackedVector2Array, wing: PackedVector2Array) -> void:
	var width := kit_front_out(front[1], front[2], _out(front, front[1], front[2]))
	var bays := kit_rhythm(0.64, width - 0.64, [1, 0.9, 1, 1.15, 0.9, 1, 1.1, 0.9, 1, 1.15, 0.9, 1])
	var g := _g
	kit_night("public_dark", 20.6)
	var rows := [g + 5.22, g + 9.26, g + 13.36, g + 17.55]
	var caps := [Head.HOOD, Head.LINTEL, Head.LINTEL, Head.NONE]
	var weathered := OSNOS_WALL.darkened(0.18)
	var plaster := OSNOS_WALL.lightened(0.20)
	for i in bays.size():
		for j in rows.size():
			var u := bays[i]
			var y: float = rows[j]
			var h := 1.48 if j == 3 else 2.38
			var hw := 0.76 if i in [3, 6, 9] else 0.57
			var frame := OSNOS_FRAME.lerp(weathered, 0.21 * float((i + j) % 3))
			kit_tenement_window(u, y, h, hw, frame, weathered, caps[j], plaster, Bars.NONE)
			var infill := plaster.lerp(OSNOS_BRICK, 0.54 if (i + 2 * j) % 5 == 0 else 0.13)
			_kquad(u - hw + 0.03, u + hw - 0.03, y + 0.02, y + h - 0.13, 0.164, infill)
			if i in [3, 6, 9]:
				# The masonry still shows the division of the wider paired opening.
				_kquad(u - 0.045, u + 0.045, y + 0.02, y + h - 0.13, 0.19, infill.darkened(0.16))
	var slab := Color("#929188")
	for i: int in [1, 4, 7, 10]:
		for y: float in rows.slice(0, 3):
			var u := bays[i]
			kit_balcony_run(u - 1.0, u + 1.0, y - 0.14, Rail.SCREEN, OSNOS_FRAME, slab, 0.85, OSNOS_WALL)
	var gate := bays[5] + 1.16
	kit_gateway(gate, g + 0.14, 2.62, 0.97, weathered)
	kit_face(0.12)
	kit_letters("28", gate + 1.46, g + 2.85, 0.27, OSNOS_WALL.lightened(0.65))
	kit_face(0.06)
	kit_canopy(width * 0.5, g + 4.62, width * 0.5 - 0.3, 1.32, Color("#637b70"), OSNOS_WALL)
	kit_face(0.0)
	kit_shade(0.06, width - 0.06, g + 20.53, 0.43, OSNOS_WALL)
	kit_ledge(0.07, width - 0.07, g + 20.48, 0.19, weathered, 0.13)

	# The curved corner carries two axes, each on its own short tangent.
	for i in [2, 6]:
		var a := front[i]
		var b := front[i + 1]
		var length := kit_front_out(a, b, _out(front, a, b))
		_osnos_sealed_bays(kit_rhythm(0.08, length - 0.08, [1.0 if i == 2 else 0.9]),
				rows, 0.38, OSNOS_WALL.darkened(0.07))
	width = kit_front_out(shoulder[1], shoulder[2], _out(shoulder, shoulder[1], shoulder[2]))
	_osnos_sealed_bays(kit_rhythm(0.42, width - 0.42, [1, 0.9, 1, -0.55]),
			[g + 4.46, g + 8.04, g + 11.75], 0.61, OSNOS_WALL.darkened(0.12))
	kit_ledge(0.09, width - 0.09, g + 15.51, 0.18, weathered, 0.11)

	# Only the exposed court edges take windows. The western and southern party walls stay blind.
	for span: Array in [[front, 8], [front, 9], [wing, 2], [wing, 4], [wing, 6]]:
		var ring: PackedVector2Array = span[0]
		var i: int = span[1]
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		width = kit_front_out(a, b, _out(ring, a, b))
		kit_night("public_dark")
		var cols := _spread(0.24, width - 0.24, maxi(1, floori(width / 2.9)))
		kit_panes(cols, [g + 4.64, g + 8.32, g + 12.10, g + 15.58],
				0.77, 1.6, Color("#686660"), 0.07, false)


## Plain infill on the shorter elevations, over a shadow reveal and a weathered frame.
func _osnos_sealed_bays(bays: Array[float], rows: Array, hw: float, wall: Color) -> void:
	for u in bays:
		for y: float in rows:
			var fill := wall.lightened(0.24)
			_kquad(u - hw - 0.09, u + hw + 0.09, y - 0.09, y + 2.0, 0.055, OSNOS_FRAME)
			_kquad(u - hw, u + hw, y, y + 1.83, 0.085, fill)


## One plane falls from the diagonal party wall to the stepped courtyard edge.
func _osnos_court_wing(ring: PackedVector2Array, foot: float) -> void:
	var eave := _g + 17.7
	var wall := OSNOS_WALL.darkened(0.12)
	_prism(ring, foot, eave, wall, Color.TRANSPARENT)
	var ridge_dir := (ring[1] - ring[0]).normalized()
	var down := Vector2(-ridge_dir.y, ridge_dir.x)
	var roof := PackedVector3Array()
	for p in ring:
		var y := _g + 22.1 - (p - ring[0]).dot(down) * 0.47
		roof.append(Vector3(p.x, y, p.y))
	for i in ring.size():
		var j := (i + 1) % ring.size()
		var a := ring[i]
		var b := ring[j]
		var out := _out(ring, a, b)
		_quad(Vector3(a.x, eave, a.y), Vector3(b.x, eave, b.y), roof[j], roof[i],
				Vector3(out.x, 0.0, out.y), wall)
	var triangles := Geometry2D.triangulate_polygon(ring)
	var normal := Vector3(down.x * 0.47, 1.0, down.y * 0.47).normalized()
	var uv := Vector2(-1, -1)
	for i in range(0, triangles.size(), 3):
		_tri(roof[triangles[i]], roof[triangles[i + 1]], roof[triangles[i + 2]], normal,
				OSNOS_YARD_ROOF, uv, uv, uv, -1.0)


# --- Avenue office group (row 203) ---------------------------------------------------

func _find_atrium_offices() -> void:
	for pair: Array in [
		["atrium_centrum", "Atrium Centrum"],
		["atrium_plaza", "Atrium Plaza"],
		["deloitte_house", "Deloitte House"],
	]:
		_add_site(pair[0], [_landmark(pair[1])])


func _build_atrium_centrum(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var origin := Vector2(-1940.0, -429.0)
	kit_front(origin, origin + Vector2(0.968, -0.251))
	var wall := Color("#b6a295")
	var base := Color("#815b54")
	var roof := Color("#565354")
	var roof_glass := Color("#475a71")
	var plant := Color("#96918c")
	var body := _lpoly([[-20.0, -46.3], [15.1, -45.7], [15.0, -38.3], [16.4, -38.2],
		[16.1, -7.8], [14.6, -7.8], [14.4, 3.5], [16.9, 3.5], [16.2, 46.6],
		[15.5, 48.0], [13.9, 48.9], [-20.4, 48.3], [-20.2, 3.4]])
	var north_deck := _lpoly([[-20.0, -46.3], [15.1, -45.7], [15.0, -38.3], [16.4, -38.2],
		[16.1, -7.8], [14.6, -7.8], [14.4, 3.5], [-20.2, 3.4]])
	var south_deck := _lpoly([[-19.8, 3.6], [15.5, 3.8], [14.8, 45.4], [14.1, 46.9],
		[12.9, 47.6], [-19.8, 47.1]])
	var south_eave := _g + 23.7
	var north_top := _g + 25.9
	var south_top := _g + 26.5
	_prism(body, _g - 1.0, _g + 4.1, base, Color.TRANSPARENT)
	_prism(body, _g + 4.1, south_eave, wall, roof)
	_prism(north_deck, south_eave, north_top, wall, roof)
	_prism(south_deck, south_eave, south_top, roof_glass.darkened(0.27), roof)
	_collide(body)

	# The north atrium projects slightly below its hood, and the south core rises out of the setback.
	var north_atrium := _lpoly([[-11.4, -45.6], [-11.4, -46.5], [-7.0, -47.1], [1.5, -47.1],
		[5.9, -46.5], [5.9, -45.6]])
	_prism(north_atrium, _g - 1.0, north_top + 0.08, roof_glass.darkened(0.25), roof_glass)
	_collide(north_atrium)
	var south_atrium := _lrect(Rect2(-10.5, 46.5, 9.0, 2.5))
	_prism(south_atrium, _g - 1.0, south_top + 0.08, roof_glass.darkened(0.25), roof_glass)
	_collide(south_atrium)

	for ends: Vector2 in [Vector2(-46.5, -35.0), Vector2(-33.9, -19.2)]:
		var hood := ends.x < -40.0
		_atrium_centrum_vault(Rect2(-11.4, ends.x, 17.3, ends.y - ends.x), north_top,
				4.7 if hood else 6.1, roof_glass.darkened(0.15) if hood else roof_glass)
	_atrium_centrum_vault(Rect2(-11.6, -7.5, 17.6, 10.8), north_top, 6.3, roof_glass)
	_atrium_centrum_vault(Rect2(-8.4, 19.9, 12.0, 16.0), south_top, 1.8, roof_glass)

	_lbox(-5.7, -13.6, 3.8, 4.4, north_top, _g + 29.3, plant)
	_lbox(-15.4, -2.3, 2.2, 4.7, north_top, _g + 28.7, plant)
	_lbox(9.8, -2.1, 2.5, 4.8, north_top, _g + 28.5, plant)
	_lbox(-5.9, 12.2, 4.1, 4.6, south_top, _g + 30.0, plant)
	_lbox(-6.0, 43.35, 4.5, 4.1, south_top, _g + 30.5, plant)
	_lbox(10.2, 27.8, 3.5, 11.2, south_top, _g + 27.4, plant.darkened(0.15))

	_atrium_centrum_fronts(body, north_atrium, south_atrium, wall, base)


## The three taller roof covers and the shallow light have an elliptical section and flat ends.
func _atrium_centrum_vault(plan: Rect2, spring: float, rise: float, colour: Color) -> void:
	var ring := _lrect(plan)
	var y := spring
	for i in range(1, 6):
		var angle := float(i) * PI / 10.0
		var scale := maxf(cos(angle), 0.035)
		var size := plan.size * Vector2(scale, 1.0)
		var next := _lrect(Rect2(plan.get_center() - size * 0.5, size))
		var top := spring + rise * sin(angle)
		_frustum(ring, y, next, top, colour, colour if i == 5 else Color.TRANSPARENT)
		ring = next
		y = top


func _build_atrium_plaza(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var origin := Vector2(-1992.0, -550.0)
	kit_front(origin, origin + Vector2(0.968, -0.251))
	var wall := Color("#b99c94")
	var base := Color("#865e58")
	var roof := Color("#4d5057")
	var roof_glass := Color("#4d627a")
	var plant := Color("#9a9ca0")
	var ground := _g - 1.0
	var shop_top := _g + 4.4
	var deck := _g + 28.9
	var west_eave := _g + 25.4
	var east := _lpoly([[0.4, -11.1], [32.0, -20.0], [33.8, -14.6], [36.5, -11.6],
		[39.2, -11.6], [39.2, 12.0], [35.4, 12.0], [34.1, 13.4], [34.3, 29.9],
		[0.4, 29.6]])
	var west := _lpoly([[-42.4, 1.1], [-12.6, -7.5], [-12.6, 13.6], [-42.4, 13.6]])
	for ring: PackedVector2Array in [east, west]:
		_prism(ring, ground, shop_top, base, Color.TRANSPARENT)
		_collide(ring)
	_prism(east, shop_top, deck, wall, roof)
	_prism(west, shop_top, west_eave, wall, roof)
	var west_top := _lpoly([[-41.7, 1.6], [-12.6, -7.0], [-12.6, 12.7], [-41.7, 12.7]])
	_prism(west_top, west_eave, deck, roof_glass.darkened(0.22), roof)

	# Convex volumes at the two avenue corners and the west wing's square-facing bay.
	var corners: Array[PackedVector2Array] = [
		_lpoly([[33.0, -17.5], [35.7, -17.2], [37.8, -15.9], [39.0, -13.9], [39.2, -11.5],
			[35.9, -11.5], [33.6, -14.5]]),
		_lpoly([[34.2, 11.9], [39.2, 11.9], [39.2, 13.4], [38.5, 15.2], [36.6, 17.0], [34.2, 17.7]]),
		_lpoly([[-34.8, 13.5], [-27.7, 13.5], [-28.5, 15.0], [-30.8, 16.1],
			[-32.9, 15.8], [-34.1, 14.9]]),
	]
	for ring: PackedVector2Array in corners:
		_prism(ring, ground, _g + 24.8, roof_glass.darkened(0.20), roof)
		_collide(ring)

	var bridge := _atrium_plaza_link(deck, base, roof_glass.darkened(0.18), roof)
	# Shallow raised ends where the link meets the dark walls above the passage.
	for edge: Vector2 in [Vector2(-6.1, -8.1), Vector2(-6.1, 12.3)]:
		var rim := _rect(edge.x, edge.y, 5.1, 0.9)
		var bottom := deck
		for i in range(1, 5):
			var phi := float(i) * PI / 8.0
			var next := _rect(edge.x, edge.y, maxf(5.1 * cos(phi), 0.18), 0.9)
			var top := deck + 1.9 * sin(phi)
			_frustum(rim, bottom, next, top, roof_glass, roof_glass if i == 4 else Color.TRANSPARENT)
			rim = next
			bottom = top
	var barrel := _rect(21.4, 8.0, 8.0, 12.0)
	var spring := deck
	for i in range(1, 6):
		var angle := float(i) * PI / 10.0
		var next := _rect(21.4, 8.0, maxf(8.0 * cos(angle), 0.27), 12.0)
		var top := deck + 5.5 * sin(angle)
		_frustum(barrel, spring, next, top, roof_glass, roof_glass if i == 5 else Color.TRANSPARENT)
		barrel = next
		spring = top
	_lbox(5.3, 3.7, 4.35, 7.6, deck, _g + 32.0, plant, M_STONE, roof)
	_lbox(-16.5, 6.3, 3.3, 4.3, deck, _g + 32.1, plant, M_STONE, roof)
	_lbox(-5.0, 6.1, 3.9, 4.9, deck, _g + 30.3, plant.darkened(0.14))

	_atrium_plaza_fronts(east, west, west_top, bridge, wall, base)
	_atrium_plaza_corner(corners[0], [0, 1, 2, 3])
	_atrium_plaza_corner(corners[1], [1, 2, 3, 4])
	_atrium_plaza_corner(corners[2], [1, 2, 3, 4, 5])


## The bridge spans the service lane. The arch is a cut through the mass along its entire depth.
func _atrium_plaza_link(deck: float, stone: Color, glass: Color, roof: Color) -> PackedVector2Array:
	var bridge := _lpoly([[-12.65, -7.51], [0.45, -11.07], [0.45, 13.57], [-12.65, 13.57]])
	var underside := _g + 7.1
	_prism(bridge, underside, deck, glass, roof)
	var toward_south := Vector3(_b.x, 0.0, _b.y)
	var toward_north := Vector3(_a.x * -3.56 - _b.x * 13.1, 0.0,
			_a.y * -3.56 - _b.y * 13.1).normalized()
	var span := func(f: float, side: int, y: float) -> Vector3:
		var v := 13.57 if side == 1 else lerpf(-7.51, -11.07, f)
		var p := _w(lerpf(-12.65, 0.45, f), v)
		return Vector3(p.x, y, p.y)
	for i in 8:
		var a := float(i) / 8.0
		var b := float(i + 1) / 8.0
		var ya := _g + 3.7 + 2.7 * sin(PI * a)
		var yb := _g + 3.7 + 2.7 * sin(PI * b)
		var sa: Vector3 = span.call(a, 1, ya)
		var sb: Vector3 = span.call(b, 1, yb)
		var na: Vector3 = span.call(a, 0, ya)
		var nb: Vector3 = span.call(b, 0, yb)
		_quad(sa, sb, span.call(b, 1, underside), span.call(a, 1, underside), toward_south, stone)
		_quad(na, nb, span.call(b, 0, underside), span.call(a, 0, underside), toward_north, stone)
		var down := (sb - sa).cross(na - sa).normalized()
		_quad(sa, sb, nb, na, down if down.y < 0.0 else -down, stone.darkened(0.24))
	return bridge


func _build_deloitte_house(site: Dictionary) -> void:
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var origin := Vector2(-1852.0, -74.0)
	kit_front(origin, origin + Vector2(0.968, -0.251))
	var wall := Color("#adaaa7")
	var base := Color("#737272")
	var glass := Color("#456472")
	var tower_glass := Color("#485664")
	var roof := Color("#59585a")
	var upper_roof := Color("#9a9b98")
	var low_top := _g + 33.0
	var north_top := _g + 52.4
	var rear_top := _g + 50.8
	var body := _lpoly([[-18.9, -33.7], [17.4, -33.6], [17.1, 34.1], [-18.9, 34.0]])
	_prism(body, _g - 1.0, _g + 4.3, base, Color.TRANSPARENT)
	_prism(body, _g + 4.3, low_top, wall, roof)
	_collide(body)

	var north := _lpoly([[-18.9, -33.7], [17.4, -33.6], [17.3, -21.1], [-6.8, -20.9],
		[-6.9, -26.1], [-18.8, -25.9]])
	var rear := _lpoly([[-18.8, -25.95], [-6.95, -26.05], [-6.6, -0.5], [-18.8, -0.3]])
	_prism(north, low_top, _g + 38.7, wall, Color.TRANSPARENT)
	_prism(north, _g + 38.7, north_top, tower_glass, upper_roof)
	_prism(rear, low_top, _g + 35.8, wall.darkened(0.05), Color.TRANSPARENT)
	_prism(rear, _g + 35.8, rear_top, tower_glass.darkened(0.06), upper_roof)
	_lbox(0.4, -28.4, 7.2, 3.5, north_top, _g + 55.4, upper_roof.darkened(0.15))
	_lbox(-12.2, -14.5, 4.6, 9.2, rear_top, _g + 52.8, upper_roof.darkened(0.18))

	_lbox(-0.9, -5.5, 5.8, 15.4, low_top, _g + 33.7, glass.darkened(0.18), M_STONE, glass)
	_lbox(10.0, -10.0, 5.0, 10.7, low_top, _g + 33.15, Color("#795b56"), M_STONE, Color("#795b56"))
	var plant := _lpoly([[-11.3, 12.2], [-0.8, 12.2], [-0.5, 32.4], [-17.5, 32.7],
		[-17.5, 25.8], [-11.1, 25.7]])
	_prism(plant, low_top, _g + 36.5, base, upper_roof.darkened(0.24))
	var beacons: Array[Vector3] = []
	for at: Vector2 in [Vector2(-16.8, -32.7), Vector2(16.5, -32.7)]:
		var p := _w(at.x, at.y)
		beacons.append(Vector3(p.x, north_top + 0.23, p.y))
	kit_aviation(beacons, 0.46)
	_deloitte_fronts(body, north, rear, wall)

## Punched stone openings on the two low offices.
func _atrium_stone_rows(start: float, finish: float, rhythm: Array, floors: Array, half_width: float,
		frame: Color, glass: Color) -> void:
	kit_casements(kit_rhythm(start, finish, rhythm), floors, 1.78, half_width,
			frame, glass, Bars.NONE, false)


## Ground glazing on the current street front. The spaces between units stay masonry.
func _atrium_shops(width: float, rhythm: Array, half_width: float, height: float,
		frame: Color, glass: Color, fascia: Color, closes := false) -> void:
	for u: float in kit_rhythm(0.6, width - 0.6, rhythm):
		kit_shopfront(u, _g + 0.17, _g + height, half_width, frame, glass, fascia)
		if closes:
			# Keep the metal divider and door visible beside the glass that goes dark late.
			kit_lobby(u - half_width + 0.15, u + half_width * 0.4 - 0.12, height - 0.16,
					Color("#bb8867"), true)


func _atrium_centrum_fronts(body: PackedVector2Array, north_atrium: PackedVector2Array,
		south_atrium: PackedVector2Array, wall: Color, accent: Color) -> void:
	var frame := Color("#3f464e")
	var glass := Color("#526780")
	var spandrel := Color("#475565")
	var offices := [_g + 5.3, _g + 8.96, _g + 12.62, _g + 16.28, _g + 19.94]
	for edge: int in [0, 1, 3, 5, 7, 8, 9, 10, 11, 12]:
		var a := body[edge]
		var b := body[(edge + 1) % body.size()]
		var width := kit_front_out(a, b, _out(body, a, b))
		kit_night("office_rows", 25.9)
		match edge:
			0:
				# The separate projecting atrium fills the gap between the two stone shoulders.
				_atrium_stone_rows(0.8, width - 0.8, [1, 1, 1, 1, -8.5, 1, 1, 1, 1],
						offices, 0.72, frame, glass)
				_atrium_shops(width, [2, 2, -8.5, 2, 2], 1.38, 3.35, frame, glass, accent)
			1:
				_atrium_stone_rows(0.3, width - 0.3, [1, 1], offices, 0.72, frame, glass)
				_atrium_shops(width, [1, 1], 1.22, 3.35, frame, glass, accent)
			3:
				# Four broad panes per row on the projecting northern avenue range.
				kit_curtain(0.28, width - 0.28, _g + 4.15, _g + 22.6, width / 4.0,
						3.7, glass, spandrel, frame)
				_atrium_shops(width, [2, 2, 2, 2], 2.80, 3.35, frame, glass, accent)
			5:
				kit_curtain(0.25, width - 0.25, _g + 4.35, _g + 24.9, 2.4, 3.7, glass, spandrel, frame)
				kit_lobby(1.5, width - 1.5, 3.75, Color("#bea18c"))
				kit_canopy(width * 0.5, _g + 4.05, 2.7, 1.25, frame, wall)
			7:
				var curve := 9.6
				kit_curtain(0.17, curve, _g + 4.1, _g + 23.28, 1.22, 3.7, glass, spandrel, frame)
				_atrium_stone_rows(curve + 0.3, width - 0.5, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
						offices, 0.73, frame, glass)
				_atrium_shops(width, [1.2, 1.2, 1, 1, 1, 1, 1, 1], 1.73, 3.4, frame, glass, accent)
			8, 9:
				kit_curtain(0.04, width - 0.04, _g + 4.1, _g + 23.28, width,
						3.7, glass, spandrel, frame)
			10:
				kit_curtain(width - 5.2, width - 0.10, _g + 4.1, _g + 23.28, 1.27,
						3.7, glass, spandrel, frame)
				_atrium_stone_rows(0.6, width - 5.7, [1, 1, 1, -2.1, 1, 1], offices, 0.79, frame, glass)
				_atrium_shops(width, [2, 2, -3, 2, 1, 1], 1.16, 3.35, frame, glass, accent)
			11, 12:
				kit_panes(_spread(0.8, width - 0.8, 11), offices, 1.65, 1.50, glass.darkened(0.08))
		if edge in [0, 1, 3, 12]:
			kit_panes(_spread(0.3, width - 0.3, maxi(1, roundi(width / 3.0))),
					[_g + 23.85], 1.32, 1.1, glass)
			kit_shade(0.1, width - 0.1, _g + 25.72, 0.52, accent.lightened(0.20))
		elif edge != 5:
			kit_shade(0.04, width - 0.04, _g + 23.68, 0.33, accent.lightened(0.20))

	for ring: PackedVector2Array in [north_atrium, south_atrium]:
		# The end face of the north projection is edge 2. The south core is the rectangle's south edge.
		var north_end := ring.size() == 6
		var edge := 2
		var a := ring[edge]
		var b := ring[edge + 1]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("office_rows", 26.0)
		kit_curtain(0.11, width - 0.11, _g + 4.1, _g + 25.6, 2.0, 3.7, glass, spandrel, frame)
		if north_end:
			kit_lobby(0.6, width - 0.6, 3.8, Color("#bea18c"))
			kit_canopy(width * 0.5, _g + 4.02, width * 0.44, 1.12, frame, accent)


func _atrium_plaza_fronts(east: PackedVector2Array, west: PackedVector2Array,
		west_top: PackedVector2Array, bridge: PackedVector2Array,
		wall: Color, accent: Color) -> void:
	var frame := Color("#434b55")
	var glass := Color("#55708b")
	var spandrel := Color("#445469")
	var offices := [_g + 5.15, _g + 9.18, _g + 13.22, _g + 17.25, _g + 21.28]
	var eleven := [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]
	for edge: int in [0, 4, 7, 8, 9]:
		var a := east[edge]
		var b := east[(edge + 1) % east.size()]
		var width := kit_front_out(a, b, _out(east, a, b))
		kit_night("office_rows", 28.9)
		match edge:
			0:
				kit_panes(kit_rhythm(0.55, width - 0.55, eleven), offices, 1.38, 1.78, glass)
			4:
				kit_panes(kit_rhythm(0.40, width - 0.40, [1, 1, 1, 1, 1, 1, 1]), offices, 1.44, 1.78, glass)
			7:
				kit_panes(kit_rhythm(0.55, width - 0.55, [1, 1, 1, 1, -0.7, 1]),
						offices, 1.35, 1.78, glass)
			8:
				_atrium_stone_rows(0.32, width - 0.32, [1, 1, 1, 1, 1, -2.25, 1, 1, 1, 1, 1],
						offices, 0.70, frame, glass)
				var centre := width * 0.5
				kit_curtain(centre - 2.68, centre + 2.68, _g + 4.60, _g + 28.48,
						1.75, 3.75, glass, spandrel, frame)
				kit_lobby(centre - 2.5, centre + 2.5, 4.12, Color("#c0a28a"))
				kit_canopy(centre, _g + 4.56, 2.65, 1.60, frame, wall)
				_atrium_shops(width, [2, 2, -2.4, 2, 2], 2.15, 3.44, frame, glass, accent)
				for u: float in kit_rhythm(0.32, width - 0.32, [-0.5, 1, 1, 1, 1, -3.25, 1, 1, 1, 1, -0.5]):
					kit_lesenes(u, u, _g + 10.80, _g + 24.3, 1, accent, 0.28)
			9:
				# The west side of the avenue wing faces into the drive and the glazed link.
				kit_panes(_spread(1.0, width - 1.0, 7), offices, 1.45, 1.58, glass.darkened(0.12))
		if edge in [0, 4, 7]:
			kit_night("industrial", 4.4)
			_atrium_shops(width, [1, 1, 1, 1] if edge != 7 else [1, 1, 1],
					2.05, 3.54, frame, Color("#997357"), accent, true)
		var upper: Array = _spread(0.45, width - 0.45, maxi(1, roundi(width / 3.0)))
		if edge == 8:
			upper = upper.filter(func(u: float) -> bool: return absf(u - width * 0.5) > 3.6)
		kit_panes(upper, [_g + 25.42], 1.42, 1.67, glass)
		kit_shade(0.1, width - 0.1, _g + 28.85, 0.33, accent.lightened(0.18))

	for edge in west.size():
		var a := west[edge]
		var b := west[(edge + 1) % west.size()]
		var width := kit_front_out(a, b, _out(west, a, b))
		kit_night("office_rows", 25.4)
		match edge:
			0:
				kit_panes(kit_rhythm(0.65, width - 0.65, [1, 1, 1, 1, 1, 1, 1]), offices, 1.48, 1.78, glass)
				kit_night("industrial", 4.4)
				_atrium_shops(width, [1, 1, 1, 1], 2.13, 3.45, frame, Color("#997357"), accent, true)
			1:
				kit_panes(_spread(width * 0.83, width - 0.30, 1), offices, 0.9, 1.58, glass)
			2:
				# The projecting round bay sits between the two sets of openings at the square.
				kit_panes(kit_rhythm(0.31, width - 0.31, [1, 1, 1, 1, 1, 1, -4.5, 1, 1, 1, 1, 1]),
						offices, 1.18, 1.78, glass)
				_atrium_shops(width, [2, 2, -3.2, 2, 2], 1.98, 3.5, frame, glass, accent)
			3:
				kit_panes(_spread(0.55, width - 0.55, 4), offices, 1.5, 1.58, glass)
		kit_shade(0.10, width - 0.10, _g + 25.35, 0.57, accent.lightened(0.18))
	for edge: int in [0, 2, 3]:
		var a := west_top[edge]
		var b := west_top[(edge + 1) % west_top.size()]
		var width := kit_front_out(a, b, _out(west_top, a, b))
		kit_night("office_rows", 28.9)
		kit_curtain(0.11, width - 0.11, _g + 25.54, _g + 28.7, 2.5, 3.2, glass, spandrel, frame)

	for edge: int in [0, 2]:
		var a := bridge[edge]
		var b := bridge[(edge + 1) % bridge.size()]
		var width := kit_front_out(a, b, _out(bridge, a, b))
		kit_night("office_rows", 28.9)
		kit_curtain(0.1, width - 0.1, _g + 7.22, _g + 28.62,
				width / 6.0, 3.6, glass, spandrel, frame)
		kit_shade(0.12, width - 0.12, _g + 7.13, 0.35, accent)


func _atrium_plaza_corner(ring: PackedVector2Array, faces: Array) -> void:
	var rows: Array = []
	for level in 7:
		rows.append(_g + 0.68 + level * 3.48)
	for edge: int in faces:
		var a := ring[edge]
		var b := ring[(edge + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("office_rows", 24.8)
		kit_panes([width * 0.5], rows, width - 0.12, 2.65, Color("#55708b"))


func _deloitte_fronts(body: PackedVector2Array, north: PackedVector2Array, rear: PackedVector2Array,
		wall: Color) -> void:
	var frame := Color("#343c46")
	var accent := Color("#5f666e")
	var glass := Color("#516579")
	var spandrel := Color("#414e5e")
	var floors: Array = []
	for level in 8:
		floors.append(_g + 4.88 + 3.48 * level)
	for edge in body.size():
		var a := body[edge]
		var b := body[(edge + 1) % body.size()]
		var width := kit_front_out(a, b, _out(body, a, b))
		kit_night("office_rows", 33.0)
		match edge:
			0:
				kit_panes(kit_rhythm(0.7, width - 0.7, [1.4, 1, 1, 1, 1.4]), floors, 4.2, 2.10, glass)
				_atrium_shops(width, [1, 1, 1, 1, 1], 2.25, 3.62, frame, glass, accent)
			1:
				# This edge reads from south to north. The deep glass seam divides the nine-level
				# wing from the narrow high end, where a slot adjoins the broad ribbon.
				var low_end := width - 16.6
				var seam_end := width - 12.8
				var rhythm := [1.4, 1, 1, 1, 1, 1.6]
				var fields := kit_rhythm(0.65, low_end - 0.3, rhythm)
				for bay in range(1, 5):
					kit_lesenes(fields[bay], fields[bay], _g + 4.45, _g + 28.95, 1, accent,
							(low_end - 0.95) / 7.0 * 0.91)
				kit_face(0.027)
				_deloitte_bands(0.65, low_end - 0.3, rhythm, 8, 4.88, frame, glass)
				kit_face(0.0)
				kit_curtain(low_end, seam_end, _g + 4.45, _g + 32.87, 1.85, 3.5,
						glass.darkened(0.14), spandrel, frame)
				_deloitte_bands(seam_end + 0.3, width - 0.59, [0.7, 2], 8, 4.88, frame, glass)
				var lobby := (low_end + seam_end) * 0.5
				kit_lobby(lobby - 1.65, lobby + 1.65, 3.72, Color("#c6a48b"))
				kit_canopy(lobby, _g + 4.16, 1.96, 1.28, frame, accent)
				_atrium_shops(low_end, [1, 1, 1, 1, 1, 1], 2.26, 3.6, frame, glass, accent)
			2:
				var south_rhythm := [1, 1, 1.7, 1]
				var centres := kit_rhythm(0.6, width - 0.6, south_rhythm)
				for i in centres.size():
					kit_panes([centres[i]], floors, 4.90 * float(south_rhythm[i]), 2.1, glass)
				kit_shop_band(0.75, width - 0.75, _g + 0.16, _g + 3.7, 5.8, glass)
			3:
				kit_panes(_spread(1.0, width - 1.0, 13), floors, 3.12, 2.10, glass.darkened(0.08))
		if edge != 1:
			kit_shade(0.2, width - 0.2, _g + 32.91, 0.38, wall)

	for edge: int in [0, 1, 2, 4, 5]:
		var a := north[edge]
		var b := north[(edge + 1) % north.size()]
		var width := kit_front_out(a, b, _out(north, a, b))
		kit_night("office_rows", 52.4)
		if edge == 0:
			_deloitte_bands(0.7, width - 0.7, [1.4, 1, 1, 1, 1.4], 2, 33.0, frame, glass)
		elif edge == 1:
			_deloitte_bands(0.29, width - 0.59, [0.7, 2], 2, 33.0, frame, glass)
		else:
			kit_ribbon(0.37, width - 0.37, _g + 34.6, 2.65, 3.25, frame, glass)
		kit_curtain(0.12, width - 0.12, _g + 38.78, _g + 52.24, 2.65, 3.35,
				glass, spandrel, frame)
	for edge: int in [1, 2, 3]:
		var a := rear[edge]
		var b := rear[(edge + 1) % rear.size()]
		var width := kit_front_out(a, b, _out(rear, a, b))
		kit_night("office_rows", 50.8)
		kit_curtain(0.13, width - 0.13, _g + 35.94, _g + 50.64, 2.55, 3.7,
				glass.darkened(0.04), spandrel, frame)


## A darker four-field centre and wider margins, read in the street photos.
func _deloitte_bands(start: float, finish: float, rhythm: Array, floors: int, sill: float,
		frame: Color, glass: Color) -> void:
	var total := 0.0
	for weight: float in rhythm:
		total += weight
	var unit := (finish - start) / total
	var centres := kit_rhythm(start, finish, rhythm)
	for bay in centres.size():
		var half_width := unit * float(rhythm[bay]) * 0.37
		for floor_index in floors:
			var y := _g + sill + 3.48 * floor_index
			kit_ribbon(centres[bay] - half_width, centres[bay] + half_width, y, 2.12,
					half_width * 1.7, frame, glass.darkened(0.14) if bay > 0 and bay < centres.size() - 1 else glass)


# --- Stare Powązki burial gallery (docs/landmarks/specs/katakumby.md) ---

func _build_katakumby(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	var west := (outline[0] + outline[1]) * 0.5
	var east := (outline[2] + outline[3]) * 0.5
	var length := kit_front(west, east)
	var depth := (outline[0].distance_to(outline[1]) + outline[2].distance_to(outline[3])) * 0.5
	# The east end is on the city terrain. The roof continues past the west edge of the grid.
	_g = map.terrain_height(east.x, east.y)
	_mode = M_STONE
	var wall := Color("#dfd7c4")
	var eaves := _g + 3.7
	var body := _lrect(Rect2(0.08, -depth * 0.5 + 0.1, length - 0.16, depth - 2.5))
	_prism(body, _g - 0.8, eaves, wall, Color.TRANSPARENT)
	# The roof soffit spans the open south arcade.
	var roof := _lrect(Rect2(-0.12, -depth * 0.5 - 0.1, length + 0.24, depth + 0.2))
	_soffit(roof, eaves, wall.darkened(0.17))
	_gable(-0.12, length + 0.12, 0.0, depth * 0.5 + 0.1, eaves, 1.1, wall, Color("#777c82"))
	_collide(body)
	kit_night("public_dark", 3.7)
	var rhythm: Array[float] = []
	rhythm.resize(64)
	rhythm.fill(1.0)
	var v := depth * 0.5 - 0.09
	var bays := kit_rhythm(0.68, length - 0.68, rhythm)
	var half_opening := 1.30
	var spring := _g + 1.66
	var left := 0.05
	for u: float in bays:
		_kquad(left, u - half_opening, _g - 0.15, eaves, v, wall)
		_arch(u - half_opening, u + half_opening, v, spring, eaves, wall)
		left = u + half_opening
	_kquad(left, length - 0.05, _g - 0.15, eaves, v, wall)
	kit_face(v)
	kit_shade(0.07, length - 0.07, eaves - 0.08, 0.16, wall)
	# Groups of anonymous burial plaques sit on the recessed wall under the gallery roof.
	kit_face(depth * 0.5 - 2.4)
	kit_shade(0.09, length - 0.09, eaves - 0.03, 3.64, wall)
	var backing := depth * 0.5 - 2.4 + 0.065
	var niches := _spread(0.8, length - 0.8, 24)
	for y: float in [_g + 0.38, _g + 1.34, _g + 2.3]:
		for u: float in niches:
			_kquad(u - 3.71, u + 3.71, y, y + 0.68, backing, Color("#8a775d"))


# --- Grzybowska 45: JM Tower ---------------------------------------------------------------

# The four main corners of the mapped shaft, without the survey notches at the bases of the ribs.
const JM_SHAFT := [Vector2(-2315.4, -35.3), Vector2(-2289.5, -45.1),
		Vector2(-2281.0, -22.6), Vector2(-2306.9, -12.8)]
const JM_LINK := [Vector2(-2288.3, -39.5), Vector2(-2284.5, -40.5),
		Vector2(-2280.2, -28.7), Vector2(-2283.9, -27.5)]
const JM_GLASS := Color("#263d57")  # The cool navy between the ribs in the southwest street view.
const JM_RIB := Color("#bfbfc4")  # The mapped grey alloy ribs.
const JM_FLOOR := 3.3
const JM_DATUM := 7.0
const JM_HOTEL_ROW := 16  # The datum is level 2. Hotel floors are 18–27.
const JM_ROOM_ROWS := 26
const JM_DECK := 96.7


func _build_jm(site: Dictionary) -> void:
	var zone: PackedVector2Array = site["zone"][0]
	_g = _ground_under(zone)
	var g := _g
	var shaft := PackedVector2Array(JM_SHAFT)
	var base := Geometry2D.offset_polygon(shaft, -0.46)[0]
	var office := kit_glass_mode(GlassProfiles.JM_OFFICES)
	var hotel := kit_glass_mode(GlassProfiles.JM_HOTEL)
	var run := 0.0
	# kit_front_out directs each front with the street on its left. Walk in that
	# direction too, so the glazing run advances through neighbouring corners.
	for side in range(shaft.size() - 1, -1, -1):
		var a := shaft[side]
		var b := shaft[(side + 1) % shaft.size()]
		var out := _out(shaft, a, b)
		var width := kit_front_out(a, b, out)
		for floor in JM_ROOM_ROWS:
			var y := g + JM_DATUM + floor * JM_FLOOR
			# The slab is physical. Its upper edge meets the pane on the same plane.
			kit_shade(0.0, width, y + 0.55, 0.55, PAL_DARK_STEEL, 0.0)
			_mode = office if floor < JM_HOTEL_ROW else hotel
			_wall(_o, _w(width, 0.0), y + 0.55, g + JM_DATUM + (floor + 1) * JM_FLOOR,
					out, JM_GLASS, run)
			_mode = M_STONE
		run += width
		_wall(a, b, g + JM_DATUM + JM_ROOM_ROWS * JM_FLOOR, g + JM_DECK, out, PAL_DARK_STEEL)

	# The shaft projects over a glazed two-storey plinth. The east return is opaque
	# at the link to the low Żelazna wing.
	_prism(base, g - 0.45, g + JM_DATUM, PAL_DARK_STEEL, Color.TRANSPARENT, M_STONE)
	_soffit(shaft, g + JM_DATUM, PAL_DARK_STEEL)
	for side in base.size():
		var a := base[side]
		var b := base[(side + 1) % base.size()]
		var out := _out(base, a, b)
		if out.x > 0.8:
			continue
		var width := kit_front_out(a, b, out)
		kit_use(Use.LOBBY)
		var spans := [Vector2(0.6, width - 0.6)]
		if out.y > 0.8:
			var left := width * 0.38
			var right := width * 0.62
			spans = [Vector2(0.6, left), Vector2(right, width - 0.6)]
			kit_lobby(left, right, 3.65, Color("#aa9077"), true)
			kit_canopy(width * 0.5, g + 3.86, width * 0.112, 1.6, PAL_DARK_STEEL, PAL_ALUMINIUM)
			kit_curtain(left + 0.09, right - 0.09, g + 4.2, g + 6.3, 2.4, 3.1,
					JM_GLASS.darkened(0.28), PAL_DARK_STEEL, PAL_ALUMINIUM.darkened(0.4))
		for span: Vector2 in spans:
			kit_curtain(span.x, span.y, g + 0.12, g + 6.3, 2.4, 3.1,
					JM_GLASS.darkened(0.28), PAL_DARK_STEEL, PAL_ALUMINIUM.darkened(0.4))
		kit_ledge(0.6, width - 0.6, g + 6.35, 0.38, PAL_DARK_STEEL, 0.16)

	_cap(shaft, g + JM_DECK, PAL_ROOF_DARK)
	var plant := Geometry2D.offset_polygon(shaft, -3.8)[0]
	_prism(plant, g + JM_DECK, g + 98.0, PAL_DARK_STEEL, PAL_ROOF_GREY, M_STONE, M_STONE)
	_collide(base)
	for part: Dictionary in _parts_in(zone, func(b: Dictionary) -> bool: return b["c"] == "#bfbfc4" and b["h"] == 98.0):
		var ring := kit_ccw(_pts(part["p"]))
		var foot := g + float(part["mh"])
		_prism(ring, foot if foot > g else g - 0.45, g + 98.0, JM_RIB, JM_RIB, M_STONE, M_STONE)

	var link := kit_ccw(PackedVector2Array(JM_LINK))
	_prism(link, g - 0.45, g + 4.9, PAL_DARK_STEEL, PAL_ROOF_DARK, M_STONE, M_STONE)
	_collide(link)


# --- Grzybowska 61–63: Chilton and Platinum Towers -------------------------------------------

# The hotel finish comes from the supplier's white enamel specification and the Łucka photos.
const HILTON_GLASS := Color("#7596a7")
const HILTON_ENAMEL := Color("#d6e0e2")
const HILTON_END_GLASS := Color("#c6d6da")
const HILTON_HALL_TILE := Color("#39434b")
const HILTON_FRAME := Color("#465357")
const HILTON_HALL_ROOF := Color("#a6a8a8")
const HILTON_ROOMS := 10.0
const HILTON_FLOOR := 3.3
const HILTON_DECK := 92.5

# The long mapped shaft edges have survey points along them. Use their end corners for the
# uninterrupted curtain runs and keep the mapped podium parts underneath.
const HILTON_SHAFT := [Vector2(-2578.1, 24.9), Vector2(-2567.0, 67.7),
		Vector2(-2585.4, 72.4), Vector2(-2596.5, 29.5)]
const HILTON_HALL := [Vector2(-2580.1, 71.8), Vector2(-2553.0, 64.8),
		Vector2(-2541.9, 107.3), Vector2(-2569.0, 114.3)]
const HILTON_LINK := [Vector2(-2548.0, 68.9), Vector2(-2540.3, 66.8),
		Vector2(-2536.5, 81.2), Vector2(-2544.3, 83.3)]


func _build_grzybowska63(site: Dictionary) -> void:
	var zone: PackedVector2Array = site["zone"][0]
	_g = _ground_under(zone)
	var g := _g
	var shaft := PackedVector2Array(HILTON_SHAFT)
	var profile := kit_glass_mode(GlassProfiles.HILTON)
	var run := 0.0
	for side in shaft.size():
		var a := shaft[side]
		var b := shaft[(side + 1) % shaft.size()]
		var out := _out(shaft, a, b)
		var width := kit_front_out(a, b, out)
		if side in [0, 2]:
			_mode = profile
			_wall(a, b, g + HILTON_ROOMS, g + HILTON_DECK, out, HILTON_GLASS, run)
			_mode = M_STONE
			for floor in 25:
				var y := g + HILTON_ROOMS + floor * HILTON_FLOOR
				_kquad(0.05, width - 0.05, y + 0.04, y + 0.51, 0.06, HILTON_ENAMEL)
		else:
			# The end slabs show a narrow vertical bank of windows in a pale field.
			var slot := width * (0.39 if side == 1 else 0.58)
			_kquad(0.0, slot, g + HILTON_ROOMS, g + HILTON_DECK, 0.0, HILTON_END_GLASS)
			_kquad(slot + 2.7, width, g + HILTON_ROOMS, g + HILTON_DECK, 0.0, HILTON_END_GLASS)
			_mode = profile
			_wall(_w(slot, 0.0), _w(slot + 2.7, 0.0), g + HILTON_ROOMS, g + HILTON_DECK,
					out, HILTON_FRAME, run + slot)
			_mode = M_STONE
			kit_ledge(slot - 0.13, slot, g + HILTON_ROOMS, HILTON_DECK - HILTON_ROOMS, HILTON_FRAME)
			kit_ledge(slot + 2.7, slot + 2.83, g + HILTON_ROOMS, HILTON_DECK - HILTON_ROOMS, HILTON_FRAME)
			for floor in 25:
				var sill := g + HILTON_ROOMS + floor * HILTON_FLOOR
				_kquad(0.04, width - 0.04, sill + 0.04, sill + 0.64, 0.06, HILTON_ENAMEL)
			for u in range(1, floori(width / 1.6)):
				var x := u * 1.6
				if x < slot - 0.1 or x > slot + 2.8:
					_kquad(x - 0.024, x + 0.024, g + HILTON_ROOMS, g + HILTON_DECK, 0.03, HILTON_END_GLASS.darkened(0.11))
		run += width
	var roof_width := kit_front_out(shaft[3], shaft[0], _out(shaft, shaft[3], shaft[0]))
	var roof_depth := absf((shaft[1] - _o).dot(_b))
	var deck := Rect2(0.0, -roof_depth, roof_width, roof_depth)
	kit_roof_parapet(deck, g + HILTON_DECK, g + HILTON_DECK, g + 94.0, HILTON_ENAMEL, PAL_ALUMINIUM)
	_cap(_lrect(deck, -0.55), g + HILTON_DECK, PAL_ROOF_DARK)
	_prism(_lrect(Rect2(3.5, -32.0, 9.8, 21.0)), g + HILTON_DECK, g + 93.85,
			HILTON_FRAME, PAL_ROOF_GREY, M_STONE, M_STONE)
	_prism(_lrect(Rect2(5.0, -36.0, 7.4, 3.1)), g + HILTON_DECK, g + 93.4,
			HILTON_FRAME, PAL_ROOF_DARK, M_STONE, M_STONE)
	for v in [-8.5, -5.9, -3.3]:
		_prism(_lrect(Rect2(4.0, v, 9.2, 1.55)), g + HILTON_DECK, g + 93.1,
				HILTON_FRAME, PAL_ALUMINIUM, M_STONE, M_STONE)

	# The original sign atlas uses the mapped crown edges to pick the south and east faces.
	for part in _parts_in(zone, func(b: Dictionary) -> bool: return b["h"] >= 90.0):
		_crown_signs(_pts(part["p"]), g + 94.0, site["tower"]["sign"], Color(1.0, 0.95, 0.86))

	# The opaque 8/10 m volumes and the 16 m conference and side wings are mapped separately.
	for part: Dictionary in _parts_in(zone, func(b: Dictionary) -> bool:
			return b["mh"] == 0.0 and b["h"] in [8.0, 10.0, 16.0] and _pts(b["p"]).size() in [4, 7, 8]):
		var ring := kit_ccw(_pts(part["p"]))
		var top: float = part["h"]
		if ring.size() == 8:
			_build_hilton_hall_walls(ring, g, top, zone)
			continue
		_prism(ring, g - 0.45, g + top, HILTON_FRAME, PAL_ROOF_GREY, M_STONE, M_STONE)
		_collide(ring)
		for side in ring.size():
			var a := ring[side]
			var b := ring[(side + 1) % ring.size()]
			var out := _out(ring, a, b)
			var w := kit_front_out(a, b, out)
			if w < 7.0 or Geometry2D.is_point_in_polygon((a + b) * 0.5 + out * 0.65, zone):
				continue
			kit_use(Use.SERVICE)
			var bays := roundi(w / 3.5)
			kit_curtain(0.42, w - 0.42, g + 5.4, g + top - 0.55, w / bays, 3.5,
					HILTON_GLASS, HILTON_FRAME, PAL_ALUMINIUM)
			kit_ledge(0.12, w - 0.12, g + top - 0.45, 0.45, PAL_ALUMINIUM, 0.18)
			kit_use(Use.LOBBY)
			for u in kit_rhythm(0.45, w - 0.45, [1, 1, 2, 1, 1]):
				kit_shopfront(u, g + 0.14, g + 3.9, minf(0.85, (w - 0.9) / 12.0 - 0.12),
						HILTON_FRAME, PAL_GLASS_NAVY, HILTON_FRAME)

	# The north canopy projects from the shaft podium. The light columns share its outer beam.
	var north_width := kit_front_out(shaft[3], shaft[0], _out(shaft, shaft[3], shaft[0]))
	var entrance_base := kit_ccw(_lrect(Rect2(0.05, -8.3, north_width - 0.1, 8.3)))
	_prism(entrance_base, g - 0.45, g + 10.0, HILTON_FRAME, Color.TRANSPARENT, M_STONE)
	kit_use(Use.LOBBY)
	kit_lobby(1.3, north_width - 1.3, 5.1, Color("#aa9077"))
	kit_canopy(north_width * 0.5, g + 5.38, north_width * 0.47, 3.7, PAL_ALUMINIUM, HILTON_FRAME)
	kit_face(3.05)
	kit_pier_slots(kit_rhythm(0.75, north_width - 0.75, [1, 1, 1, 1]), g - 0.43, g + 5.45,
			0.62, 0.32, HILTON_ENAMEL, false)
	for u in kit_rhythm(0.75, north_width - 0.75, [1, 1, 1, 1]):
		_collide(kit_ccw(_rect(u, 3.2, 0.31, 0.18)))
	kit_face(0.0)
	_collide(entrance_base)

	# The glazed link leads into the hall. The arch's survey outline belongs to the hotel.
	var link := PackedVector2Array(HILTON_LINK)
	_prism(kit_ccw(link), g - 0.45, g + 3.0, HILTON_FRAME, PAL_ROOF_DARK, M_STONE, M_STONE)
	_collide(link)
	var entry := kit_front_out(link[1], link[2], _out(link, link[1], link[2]))
	kit_use(Use.LOBBY)
	kit_lobby(0.55, entry - 0.55, 2.68, Color("#98816a"), true)
	_build_hilton_hall(g)

	# The small oval beside the barrel is a separate stair enclosure on the hall's east edge.
	for part in _parts_in(zone, func(b: Dictionary) -> bool:
			return b["h"] == 19.5 and b["mh"] == 0.0 and _pts(b["p"]).size() == 28):
		var outline := _pts(part["p"])
		var oval := PackedVector2Array()
		for i in range(0, outline.size(), 2):
			oval.append(outline[i])
		oval = kit_ccw(oval)
		var centre := _centre(oval)
		var inside := PackedVector2Array()
		for at in oval:
			inside.append(at.lerp(centre, 0.17))
		_prism(oval, g - 0.45, g + 19.5, HILTON_HALL_ROOF, Color.TRANSPARENT, M_STONE)
		for i in inside.size():
			var a := inside[i]
			var b := inside[(i + 1) % inside.size()]
			_wall(a, b, g + 18.72, g + 19.5, -_out(inside, a, b), HILTON_FRAME)
		_cap(inside, g + 18.72, PAL_ROOF_DARK)
		_strip(inside, oval, g + 19.5, PAL_ALUMINIUM)
		_collide(oval)


# The Łucka service entry is cut into the dark hall walls. The curb and three ribbon
# levels carry around the exposed faces of the conference box.
func _build_hilton_hall_walls(ring: PackedVector2Array, g: float, top: float, zone: PackedVector2Array) -> void:
	_cap(ring, g + top, PAL_ROOF_GREY)
	for side in ring.size():
		var a := ring[side]
		var b := ring[(side + 1) % ring.size()]
		var out := _out(ring, a, b)
		var w := kit_front_out(a, b, out)
		var exposed := w > 10.0 and not Geometry2D.is_point_in_polygon((a + b) * 0.5 + out * 0.65, zone)
		if exposed and out.y > 0.85:
			var left := w * 0.55 - 4.0
			var right := left + 8.0
			var head := g + 5.0
			_wall(_w(0.0, 0.0), _w(left, 0.0), g - 0.45, g + top, out, HILTON_HALL_TILE)
			_wall(_w(right, 0.0), _w(w, 0.0), g - 0.45, g + top, out, HILTON_HALL_TILE)
			_wall(_w(left, 0.0), _w(right, 0.0), head, g + top, out, HILTON_HALL_TILE)
			var bay := _lrect(Rect2(left, -3.0, right - left, 3.0))
			_soffit(bay, head, HILTON_HALL_TILE)
			_wall(_w(left, 0.0), _w(left, -3.0), g - 0.45, head, _a, PAL_DARK_STEEL)
			_wall(_w(right, -3.0), _w(right, 0.0), g - 0.45, head, -_a, PAL_DARK_STEEL)
			_kquad(left, right, g - 0.45, head, -3.0, PAL_IRON)
			_collide(PackedVector2Array([_w(0.0, 0.0), _w(left, 0.0), _w(left, -3.0),
					_w(right, -3.0), _w(right, 0.0), _w(w, 0.0)]), false)
			kit_ledge(left - 0.12, right + 0.12, head + 0.09, 0.38, PAL_DARK_STEEL, 0.45)
		else:
			_wall(a, b, g - 0.45, g + top, out, HILTON_HALL_TILE)
			_collide(PackedVector2Array([a, b]), false)
		if exposed:
			kit_use(Use.SERVICE)
			for i in range(7, int(top)):
				_kquad(0.15, w - 0.15, g + i, g + i + 0.035, 0.025, HILTON_HALL_TILE.darkened(0.18))
			kit_face(0.052)
			kit_ribbon(1.2, w - 1.2, g + 7.2, 0.66, 3.2, HILTON_FRAME, HILTON_GLASS)
			kit_ribbon(1.2, w - 1.2, g + 10.1, 0.58, 3.2, HILTON_FRAME, HILTON_GLASS)
			kit_ribbon(1.2, w - 1.2, g + 12.75, 1.92, 3.2, HILTON_FRAME, HILTON_GLASS)
			kit_face(0.0)
			kit_ledge(0.2, w - 0.2, g + top - 0.28, 0.28, PAL_DARK_STEEL, 0.12)


# A shallow barrel over the conference hall. The full-width standing seams read on the high orbit.
func _build_hilton_hall(g: float) -> void:
	var ring := PackedVector2Array(HILTON_HALL)
	var w := kit_front_out(ring[0], ring[1], _out(ring, ring[0], ring[1]))
	var depth := absf((ring[2] - _o).dot(_b))
	var spring := g + 16.0
	var rise := 3.5
	var arc := PackedFloat32Array([0.0, 0.48, 0.82, 1.0, 0.82, 0.48, 0.0])
	_mode = M_STONE
	for j in arc.size() - 1:
		var u0 := w * j / (arc.size() - 1)
		var u1 := w * (j + 1) / (arc.size() - 1)
		var y0 := spring + rise * arc[j]
		var y1 := spring + rise * arc[j + 1]
		var a := _w(u0, 0.0)
		var b := _w(u1, 0.0)
		var c := _w(u1, -depth)
		var d := _w(u0, -depth)
		var p := Vector3(a.x, y0, a.y)
		var q := Vector3(b.x, y1, b.y)
		var r := Vector3(c.x, y1, c.y)
		var s := Vector3(d.x, y0, d.y)
		var normal := (q - p).cross(s - p).normalized()
		if normal.y < 0.0:
			normal = -normal
		_quad(p, q, r, s, normal, HILTON_HALL_ROOF)
		for rib in range(1, 6):
			var along := rib / 6.0
			var low := p.lerp(s, along) + normal * 0.04
			var high := q.lerp(r, along) + normal * 0.04
			var strip := Vector3(_b.x, 0.0, _b.y) * 0.33
			_quad(low - strip, high - strip, high + strip, low + strip, normal, PAL_ROOF_GREY)
		for end: float in [0.0, 1.0]:
			var e0 := p.lerp(s, end)
			var e1 := q.lerp(r, end)
			var up := Vector3(_b.x, 0.0, _b.y) * (1.0 - 2.0 * end)
			var foot0 := Vector3(e0.x, spring - 0.12, e0.z)
			var foot1 := Vector3(e1.x, spring - 0.12, e1.z)
			_quad(foot0, foot1, e1, e0, up, HILTON_HALL_ROOF)


const PLATINUM_STONE := Color("#e4e0d6")
const PLATINUM_RAIL := Color("#8aa1ad")
const PLATINUM_RECESS := Color("#485b66")
const PLATINUM_DATUM := 5.0
const PLATINUM_FLOOR := 3.5
const PLATINUM_FLOORS := 21
const PLATINUM_DEPTH := 1.08

# From the four mapped balcony strips, in clockwise order starting on the east face.
# Each pair is the stone shoulder either side of the recess, measured in metres.
const PLATINUM_A_REVEALS := [Vector2(8.8, 5.5), Vector2(5.7, 8.7), Vector2(8.1, 5.3), Vector2(5.0, 8.7)]
const PLATINUM_B_REVEALS := [Vector2(9.1, 4.7), Vector2(4.2, 9.2), Vector2(8.2, 4.9), Vector2(4.1, 8.9)]


func _build_platinum(site: Dictionary, tower_a: bool) -> void:
	var zone: PackedVector2Array = site["zone"][0]
	_g = _ground_under(zone)
	var g := _g
	# Ignore the nearly collinear survey point on each tower's podium for its four main fronts.
	var shaft := PackedVector2Array([zone[0], zone[1 if tower_a else 2], zone[2 if tower_a else 3],
			zone[4]])
	var reveals := PLATINUM_A_REVEALS if tower_a else PLATINUM_B_REVEALS
	var profile := GlassProfiles.PLATINUM_A_RECESS if tower_a else GlassProfiles.PLATINUM_B_RECESS
	var punched := skin_use(S_PUNCHED, Use.FLAT)
	var low := g + PLATINUM_DATUM
	var high := low + PLATINUM_FLOOR * PLATINUM_FLOORS
	var base := Geometry2D.offset_polygon(shaft, -1.25)[0]
	var soffit := low - 0.44
	_prism(base, g - 0.45, soffit, PLATINUM_STONE, Color.TRANSPARENT, M_STONE)
	_prism(shaft, soffit, low, PLATINUM_STONE, Color.TRANSPARENT, M_STONE)
	_soffit(shaft, soffit, PAL_GREY_GRANITE)
	_collide(base)
	var run := 0.0
	for side in shaft.size():
		var a := shaft[side]
		var b := shaft[(side + 1) % shaft.size()]
		var out := _out(shaft, a, b)
		var w := kit_front_out(a, b, out)
		var shoulders: Vector2 = reveals[side]
		var l := shoulders.x
		var r := w - shoulders.y
		# S_PUNCHED expects 2.95 m rows. Map one skin row to each 3.5 m balcony floor.
		var skin_top := PLATINUM_FLOORS * 2.95
		var normal := Vector3(out.x, 0.0, out.y)
		_mode = punched
		for span: Vector2 in [Vector2(0.0, l), Vector2(r, w)]:
			var left := _w(span.x, 0.0)
			var right := _w(span.y, 0.0)
			_quad(Vector3(left.x, low, left.y), Vector3(right.x, low, right.y),
					Vector3(right.x, high, right.y), Vector3(left.x, high, left.y), normal, PLATINUM_STONE,
					Vector2(span.x, 0.0), Vector2(span.y, 0.0), Vector2(span.y, skin_top), Vector2(span.x, skin_top), high - g)
		_mode = M_STONE

		# The returns turn into an actual recess. Only the back wall is curtain glass.
		_wall(_w(l, 0.0), _w(l, -PLATINUM_DEPTH), low, high, _a, PLATINUM_STONE.darkened(0.14))
		_wall(_w(r, -PLATINUM_DEPTH), _w(r, 0.0), low, high, -_a, PLATINUM_STONE.darkened(0.14))
		_mode = kit_glass_mode(profile)
		_wall(_w(r, -PLATINUM_DEPTH), _w(l, -PLATINUM_DEPTH), low, high, out, PLATINUM_RECESS, run + w - r)
		run += w
		_mode = M_STONE
		kit_face(-PLATINUM_DEPTH)
		var full_stack := side != (0 if tower_a else 2)
		for floor in range(0, PLATINUM_FLOORS, 1 if full_stack else 2):
			var y := low + PLATINUM_FLOOR * floor
			kit_balcony_run(l + 0.035, r - 0.035, y, Rail.GLASS, PLATINUM_RAIL, PLATINUM_STONE,
					PLATINUM_DEPTH - 0.04, PLATINUM_RECESS)
		kit_face(-1.23)
		kit_use(Use.LOBBY)
		var public_entry := side == 1 or side == (2 if tower_a else 0)
		var axes := kit_rhythm(1.0, w - 1.0, [1, 1, 1, 1, 1, 1])
		if public_entry:
			kit_lobby(0.95, w - 0.95, soffit - g, Color("#788185"), true)
		else:
			kit_ribbon(1.0, w - 1.0, g + 2.75, 1.35, 5.0, PAL_DARK_STEEL, PAL_GLASS_STEEL)
		kit_face(-1.28)
		kit_pier_slots(axes, g - 0.45, soffit, 1.12, 1.30, PLATINUM_STONE, false)
		for u in axes:
			_collide(kit_ccw(_rect(u, -0.59, 0.56, 0.58)))

	var width := kit_front_out(shaft[0], shaft[1], _out(shaft, shaft[0], shaft[1]))
	var depth := absf((shaft[2] - _o).dot(_b))
	var deck := Rect2(0.0, -depth, width, depth)
	kit_roof_parapet(deck, high, high + 0.08, high + 1.05, PLATINUM_STONE, PAL_ALUMINIUM)
	_cap(_lrect(deck, -0.55), high + 0.08, PAL_ROOF_GRAVEL)
	var penthouse := Rect2(4.2, -depth + 4.4, width - 8.4, depth - 8.8)
	_prism(_lrect(penthouse), high + 0.08, g + 81.15, PLATINUM_STONE, PAL_ROOF_DARK, M_STONE, M_STONE)
	for end in [-1, 1]:
		var face := _lrect(penthouse)
		var edge := 0 if end == -1 else 2
		var a := face[edge]
		var b := face[(edge + 1) % face.size()]
		_mode = kit_glass_mode(profile)
		_wall(a.lerp(b, 0.16) + _out(face, a, b) * 0.055, a.lerp(b, 0.84) + _out(face, a, b) * 0.055,
				high + 0.25, g + 81.0, _out(face, a, b), PLATINUM_RECESS)
		_mode = M_STONE
	var plant := Rect2(7.2, -depth + 7.1, 9.1, 7.2) if tower_a else Rect2(10.5, -15.0, 8.8, 8.6)
	_prism(_lrect(plant), g + 81.15, g + 83.0, PAL_DARK_STEEL, PAL_ROOF_GREY, M_STONE, M_STONE)
# --- The Form, Pańska 97 (docs/landmarks/specs/the-form.md) --------------------------------------

## Colours measured from the daylight & dusk photos (Street View 2026-05, jll11..16.jpg, ortho.jpg).
const FORM_GLASS := Color("#354e58")
const FORM_RETAIL_GLASS := Color("#4a6670")
const FORM_METAL := Color("#30373b")
const FORM_BAND := Color("#a5afb2")
const FORM_MEMBRANE := Color("#3c4044")
const FORM_DECK := Color("#8d9396")
const FORM_PATIO := Color("#d4d0c6")
const FORM_PLANT_BOX := Color("#b4bbb9")
const FORM_PAVING := Color("#c6c8c6")
const FORM_GREEN := Color("#557442")
const FORM_RAIL_GLASS := Color("#7d9aa6")
const FORM_SOLAR := Color("#263442")
const FORM_RING_LAMP := Color("#ffe6b5")

## Ground-truth 7-sided CCW plans (parallax-corrected from ortho.jpg and OSM cores [11740..11758]).
## Order: 0 NW, 1 W, 2 SW, 3 S, 4 SE, 5 NE-E, 6 N.
## In each 21-vertex rounded ring (segs=2), straight edges sit at indices [2, 5, 8, 11, 14, 17, 20]:
##   side 0 (edge 2): WNW | side 1 (edge 5): W | side 2 (edge 8): S-SW | side 3 (edge 11): SE-S
##   side 4 (edge 14): E (Miedziana) | side 5 (edge 17): NE chamfer | side 6 (edge 20): N (Pańska)
const FORM_T1 := [Vector2(-2400.5, 391.5), Vector2(-2409.5, 412.5), Vector2(-2398.2, 446.8),
		Vector2(-2361.6, 453.5), Vector2(-2324.2, 443.2), Vector2(-2334.5, 395.0), Vector2(-2362.5, 379.5)]
const FORM_T2 := [Vector2(-2394.5, 396.5), Vector2(-2404.5, 415.5), Vector2(-2397.8, 446.4),
		Vector2(-2361.6, 453.2), Vector2(-2324.5, 442.9), Vector2(-2334.8, 395.3), Vector2(-2360.5, 383.0)]
const FORM_T3 := [Vector2(-2391.0, 398.5), Vector2(-2401.5, 419.5), Vector2(-2397.4, 445.9),
		Vector2(-2361.6, 452.9), Vector2(-2324.8, 442.6), Vector2(-2336.8, 397.4), Vector2(-2361.5, 385.5)]
const FORM_T4 := [Vector2(-2389.0, 399.8), Vector2(-2399.0, 421.8), Vector2(-2396.8, 445.4),
		Vector2(-2361.6, 452.5), Vector2(-2325.1, 442.3), Vector2(-2338.4, 399.0), Vector2(-2362.4, 387.5)]
const FORM_COURT := [Vector2(-2383.5, 410.5), Vector2(-2387.5, 420.5), Vector2(-2382.0, 431.5),
		Vector2(-2361.5, 435.5), Vector2(-2343.5, 432.5), Vector2(-2350.0, 409.5), Vector2(-2363.0, 403.5)]
const FORM_STRAIGHT := [2, 5, 8, 11, 14, 17, 20]
const FORM_TERRACE1_EDGES := [19, 20, 0, 1, 2, 3, 4, 5]
const FORM_TERRACE2_EDGES := [16, 17, 18, 19, 20, 0, 1, 2, 3, 4, 5]


## Round every corner of a CCW polygon with a circular fillet of `radius` in `segs` steps.
func _the_form_ring(verts: Array, radius: float, segs := 2) -> PackedVector2Array:
	var n := verts.size()
	var out := PackedVector2Array()
	for i in n:
		var prev: Vector2 = verts[(i + n - 1) % n]
		var curr: Vector2 = verts[i]
		var next: Vector2 = verts[(i + 1) % n]
		var d0 := (prev - curr).normalized()
		var d1 := (next - curr).normalized()
		var half_cos := clampf(d0.dot(d1), -0.95, 0.95)
		var half_ang := acos(half_cos) * 0.5
		var t_len := minf(radius / maxf(tan(half_ang), 0.15),
				minf(curr.distance_to(prev), curr.distance_to(next)) * 0.35)
		var p0 := curr + d0 * t_len
		var p1 := curr + d1 * t_len
		var bis := (d0 + d1).normalized()
		var r_eff := t_len * tan(half_ang)
		var centre := curr + bis * (r_eff / maxf(sin(half_ang), 0.15))
		var a0 := (p0 - centre).angle()
		var a1 := (p1 - centre).angle()
		var da := wrapf(a1 - a0, -PI, PI)
		for k in segs + 1:
			var ang := a0 + da * float(k) / float(segs)
			out.append(centre + Vector2(cos(ang), sin(ang)) * r_eff)
	return kit_ccw(out)


## Replace all 19 construction-site OSM cores inside the real outline and keep trees out.
func _find_the_form() -> void:
	var outer := _the_form_ring(FORM_T1, 3.0, 2)
	var zone := _grown(outer, 3.0)
	_add_site("the_form", [zone])
	var clear := _grown(outer, 1.5)
	tree_free.append([clear, 0.0, _box_of([clear])])


## Build The Form (Pańska 97): recessed retail base, four cascading rounded glass tiers around an
## open planted inner court with suspended light rings, and a recessed rooftop plant screen.
func _build_the_form(_site: Dictionary) -> void:
	var r1 := _the_form_ring(FORM_T1, 3.0, 2)
	var r2 := _the_form_ring(FORM_T2, 3.0, 2)
	var r3 := _the_form_ring(FORM_T3, 2.8, 2)
	var r4 := _the_form_ring(FORM_T4, 2.6, 2)
	var court := _the_form_ring(FORM_COURT, 2.4, 2)
	var gf_ring := _inset_ring(r1, 1.5)
	_g = _ground_under(r1)
	_mode = M_STONE

	# Forecourt slab apron around the building foot (replaces T22_OCT's paving).
	_no_roof = true
	var apron := _grown(r1, 2.6)
	_cap_holes(apron, [court], _g + 0.05, FORM_PAVING)
	_no_roof = false

	# Ground floor (0.0 .. 4.4 m): recessed retail, NE lobby base, W and S through-passages.
	_the_form_ground(gf_ring, r1)

	# Tier 1 (Floors 1..2, 4.4 .. 12.3 m): full outer ring, dark-membrane NW/Pańska terrace at 12.3 m.
	_the_form_tier(r1, _g + 4.4, _g + 12.3, 2,
			[_g + 4.4, _g + 8.3, _g + 11.75], [0.46, 0.44, 0.55],
			r2, FORM_MEMBRANE, FORM_TERRACE1_EDGES, true, false)

	# Tier 2 (Floors 3..4, 12.3 .. 20.4 m): steps back on NW/W/N, white-paved patio terrace at 20.4 m.
	_the_form_tier(r2, _g + 12.3, _g + 20.4, 2,
			[_g + 16.25, _g + 19.85], [0.36, 0.55],
			r3, FORM_PATIO, FORM_TERRACE2_EDGES, false, false)

	# Tier 3 (Floor 5, 20.4 .. 24.4 m): steps back on NE/N/NW/W, mid terrace at 24.4 m.
	_the_form_tier(r3, _g + 20.4, _g + 24.4, 1,
			[_g + 23.85], [0.55],
			r4, FORM_DECK, FORM_TERRACE2_EDGES, false, false)

	# Tier 4 (Floors 6..7, 24.4 .. 32.8 m): top two office floors, Floor 7 brightly lit at night (jll15.jpg).
	_the_form_tier(r4, _g + 24.4, _g + 32.8, 2,
			[_g + 28.45, _g + 32.25], [0.36, 0.55],
			court, FORM_DECK, [], false, true)

	# Open 6-sided/7-sided inner court: glazed walls, planted floor, two suspended warm LED rings.
	_the_form_court(court)

	# Recessed rooftop plant screen (32.8 .. 36.43 m), AHU ducts, chillers, solar strip & planters.
	_the_form_roof(r4, court, r1, r2)

	# Car collision along the occupied ring walls only (never across the open court floor).
	_collide(gf_ring)
	_collide(court)
	_mode = M_STONE


## Ground floor: recessed charcoal backing, dark overhang soffit, NE double-height lobby base,
## retail glass along Pańska/E/W (no brands), NW service portal, and W/S through-passages.
func _the_form_ground(gf_ring: PackedVector2Array, outer_ring: PackedVector2Array) -> void:
	var y0 := _g - 0.5
	var y1 := _g + 4.4
	_mode = M_STONE
	for i in gf_ring.size():
		var a := gf_ring[i]
		var b := gf_ring[(i + 1) % gf_ring.size()]
		_wall(a, b, y0, y1, _out(gf_ring, a, b), FORM_METAL)
	_strip(gf_ring, outer_ring, y1, FORM_METAL.darkened(0.28), true)

	for side_i in FORM_STRAIGHT.size():
		var ei: int = FORM_STRAIGHT[side_i]
		var a := gf_ring[ei]
		var b := gf_ring[(ei + 1) % gf_ring.size()]
		var w := kit_front_out(a, b, _out(gf_ring, a, b))
		kit_night("retail_podium", 4.4)
		kit_shade(0.1, w - 0.1, y1 - 0.02, 0.20, FORM_METAL, 0.025)
		if side_i == 5:
			# NE chamfer: central bright double-height lobby (11 m wide) flanked by retail glass.
			var c := w * 0.5
			var l0 := maxf(1.0, c - 5.5)
			var l1 := minf(w - 1.0, c + 5.5)
			kit_shop_band(0.4, l0 - 0.4, _g + 0.12, y1 - 0.25, 3.2, FORM_RETAIL_GLASS, 0.85)
			kit_shop_band(l1 + 0.4, w - 0.4, _g + 0.12, y1 - 0.25, 3.2, FORM_RETAIL_GLASS, 0.85)
			kit_lobby(l0, l1, 4.18, Color("#e4eef4"), false, false)
			kit_face(0.15)
			kit_lesenes(l0 + 0.2, l1 - 0.2, _g + 0.12, y1 - 0.1, 6, FORM_METAL, 0.10)
			kit_face(0.0)
		elif side_i == 6:
			# North / Pańska front: retail shops + dark service/garage bay near the NW end (mPip_h133.jpg).
			var g0 := maxf(1.2, w - 6.8)
			var g1 := maxf(g0 + 3.6, w - 2.4)
			kit_shop_band(0.4, g0 - 0.6, _g + 0.12, y1 - 0.25, 3.4, FORM_RETAIL_GLASS, 0.85)
			_kquad(g0, g1, _g + 0.08, y1 - 0.25, 0.04, FORM_METAL.darkened(0.55))
		elif side_i == 0:
			# WNW front: 5.2 m pedestrian through-passage into the inner court (jll14.jpg) + retail.
			var p0 := w * 0.52 - 2.6
			var p1 := w * 0.52 + 2.6
			kit_shop_band(0.4, p0 - 0.4, _g + 0.12, y1 - 0.25, 3.0, FORM_RETAIL_GLASS, 0.75)
			kit_shop_band(p1 + 0.4, w - 0.4, _g + 0.12, y1 - 0.25, 3.0, FORM_RETAIL_GLASS, 0.75)
			_kquad(p0, p1, _g + 0.08, y1 - 0.25, 0.04, FORM_METAL.darkened(0.55))  # stops under the fascia (4.18-4.38 m): a taller dark quad lay in its plane and z-fought
			kit_edge_line(Vector2(p0 + 0.3, y1 - 0.32), Vector2(p1 - 0.3, y1 - 0.32), Color("#fff1d6"), 0.14)
		elif side_i == 3:
			# SE-S front: 5.2 m south through-passage into the inner court + glazed base.
			var p0 := w * 0.58 - 2.6
			var p1 := w * 0.58 + 2.6
			kit_shop_band(0.4, p0 - 0.4, _g + 0.12, y1 - 0.25, 3.6, FORM_RETAIL_GLASS, 0.55)
			kit_shop_band(p1 + 0.4, w - 0.4, _g + 0.12, y1 - 0.25, 3.6, FORM_RETAIL_GLASS, 0.55)
			_kquad(p0, p1, _g + 0.08, y1 - 0.25, 0.04, FORM_METAL.darkened(0.55))  # stops under the fascia (4.18-4.38 m): a taller dark quad lay in its plane and z-fought
			kit_edge_line(Vector2(p0 + 0.3, y1 - 0.32), Vector2(p1 - 0.3, y1 - 0.32), Color("#fff1d6"), 0.14)
		else:
			var share := 0.75 if side_i in [1, 4] else 0.45
			kit_shop_band(0.4, w - 0.4, _g + 0.12, y1 - 0.25, 3.6, FORM_RETAIL_GLASS, share)

	# Curved ground corners glazed so the retail base wraps smoothly around every bend.
	_mode = M_GLASS
	for i in gf_ring.size():
		if i in FORM_STRAIGHT:
			continue
		var a := gf_ring[i]
		var b := gf_ring[(i + 1) % gf_ring.size()]
		var out := _out(gf_ring, a, b)
		_wall(a + out * 0.04, b + out * 0.04, _g + 0.15, y1 - 0.25, out, FORM_RETAIL_GLASS)
	_mode = M_STONE


## One glazed tier ring: seamless dark glass skin round every rounded corner, office_rows panes and
## crisp dark mullions on the 7 straight fronts, pale grey-bronze spandrel bands, roof cap, and
## glass terrace balustrade along exposed terrace edges only.
func _the_form_tier(ring: PackedVector2Array, y0: float, y1: float, floors: int,
		band_ys: Array, band_hs: Array, roof_hole: PackedVector2Array, roof_col: Color,
		rail_edges: Array, has_ne_lobby_top: bool, bright_top_floor: bool) -> void:
	_mode = M_SKIN + S_DARK / 16.0
	var run := 0.0
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		_wall(a, b, y0, y1, _out(ring, a, b), FORM_GLASS, run)
		run += a.distance_to(b)

	var fh := (y1 - y0) / float(floors)
	for side_i in FORM_STRAIGHT.size():
		var ei: int = FORM_STRAIGHT[side_i]
		var a := ring[ei]
		var b := ring[(ei + 1) % ring.size()]
		var w := kit_front_out(a, b, _out(ring, a, b))
		kit_night("office_rows", 32.8)
		var is_hero := side_i in [0, 1, 4, 5, 6]
		var pane_step := 4.4 if is_hero else 6.4
		var np := maxi(2, roundi(w / pane_step))
		var pw := (w - 0.3) / float(np)
		var cols: Array = []
		for k in np:
			cols.append(0.15 + pw * (float(k) + 0.5))
		for fi in floors:
			var fy0 := y0 + fh * float(fi) + 0.36
			var fy1 := y0 + fh * float(fi + 1) - 0.22
			if has_ne_lobby_top and side_i == 5 and fi == 0:
				# Upper half of the bright NE double-height lobby (4.4 .. 8.3 m) + flanking offices.
				var c := w * 0.5
				var l0 := maxf(1.2, c - 5.5)
				var l1 := minf(w - 1.2, c + 5.5)
				_kquad(l0, l1, fy0 - 0.14, fy1 + 0.08, 0.055, Color("#e4eef4"), M_PAVILION + 0.5)
				for u: float in cols:
					if u + pw * 0.4 < l0 or u - pw * 0.4 > l1:
						kit_panes([u], [fy0], pw - 0.14, fy1 - fy0, FORM_GLASS, 0.055)
			elif bright_top_floor and fi == floors - 1 and side_i in [4, 5, 6]:
				# Top office floor (Floor 7) brightly lit on NE/N/E as seen in jll15.jpg.
				_kquad(0.2, w - 0.2, fy0, fy1, 0.055, Color("#d4e4ec"), M_PAVILION + 0.5)
			else:
				kit_panes(cols, [fy0], pw - 0.14, fy1 - fy0, FORM_GLASS, 0.055)
		# Crisp dark vertical metal mullions/fins cleanly 3 cm proud of the panes.
		var fin_step := 2.4 if is_hero else 4.8
		var nf := maxi(2, roundi(w / fin_step))
		kit_face(0.055)
		kit_lesenes(0.15, w - 0.15, y0 + 0.26, y1 - 0.28, nf + 1, FORM_METAL, 0.11)
		kit_face(0.0)

	# Pale grey-bronze rounded spandrel bands wrapping cleanly round every corner.
	_mode = M_STONE
	for bi in band_ys.size():
		var by: float = float(band_ys[bi])
		var bh: float = float(band_hs[bi])
		if bh >= 0.42:
			kit_ledge_ring(ring, by, bh, FORM_BAND, 0.16)
		else:
			_band(ring, 0.12, by, by + bh, FORM_BAND)

	# Terrace / roof cap and glass balustrade along the exposed stepped terrace edges only.
	_cap_holes(ring, [roof_hole], y1, roof_col)
	if not rail_edges.is_empty():
		kit_terrace_rail(ring, y1, 1.05, FORM_RAIL_GLASS, FORM_BAND.lightened(0.08), 0.14, rail_edges)


## Open-to-sky inner court: glazed inward walls, dark bronze floor bands, paved floor (never
## collided), green planter islands, and the two suspended circular warm-white light rings (jll16.jpg).
func _the_form_court(court: PackedVector2Array) -> void:
	var top_y := _g + 32.8
	_mode = M_SKIN + S_DARK / 16.0
	var run := 0.0
	for i in court.size():
		var a := court[i]
		var b := court[(i + 1) % court.size()]
		_wall(a, b, _g - 0.4, top_y, -_out(court, a, b), FORM_GLASS, run)
		run += a.distance_to(b)

	_mode = M_STONE
	var band_in := _ring_out(court, -0.06)
	for by: float in [_g + 4.3, _g + 18.0, _g + 32.3]:
		for i in band_in.size():
			var a := band_in[i]
			var b := band_in[(i + 1) % band_in.size()]
			_wall(a, b, by, by + 0.40, -_out(band_in, a, b), FORM_METAL.lightened(0.12))

	_no_roof = true
	_cap(court, _g + 0.12, FORM_PAVING)
	var c := _centre(court)
	for bed: Array in [[Vector2(-5.5, -2.5), 4.0, 2.3], [Vector2(4.8, 3.2), 4.4, 2.5],
			[Vector2(-2.8, 5.0), 3.2, 1.9]]:
		var p: Vector2 = c + bed[0]
		var r := PackedVector2Array([
			p + Vector2(-bed[1], -bed[2]), p + Vector2(bed[1], -bed[2]),
			p + Vector2(bed[1], bed[2]), p + Vector2(-bed[1], bed[2]),
		])
		_prism(kit_ccw(r), _g + 0.12, _g + 0.62, FORM_METAL, FORM_GREEN)
		_prism(_square(p, 0.16), _g + 0.62, _g + 3.0, PAL_OAK, Color.TRANSPARENT)
		_pyramid(_circle(p, 1.85, 5), _g + 2.6, _g + 6.6, FORM_GREEN.darkened(0.08))
	_no_roof = false

	# Two iconic suspended warm-white light rings anchored by cross-wires to the court walls (jll16.jpg).
	_the_form_court_ring(c + Vector2(-1.5, -1.0), _g + 15.0, 8.8, court)
	_the_form_court_ring(c + Vector2(2.0, 1.5), _g + 20.5, 6.0, court)


## One suspended circular glowing ring in the inner court, anchored by four thin wires to the walls.
func _the_form_court_ring(centre: Vector2, y: float, radius: float, court: PackedVector2Array) -> void:
	var segs := 12
	var w := 0.22
	var inner := _circle(centre, radius - w, segs)
	var outer := _circle(centre, radius + w, segs)
	var keep := _mode
	_no_roof = true
	_mode = M_LAMP
	_strip(inner, outer, y + 0.08, FORM_RING_LAMP)
	_strip(inner, outer, y - 0.08, FORM_RING_LAMP, true)
	# Four thin horizontal tension wires reaching the court walls so the ring is grounded (0 floats).
	_mode = M_STONE
	for ang: float in [0.35, 1.92, 3.49, 5.06]:
		var dir := Vector2(cos(ang), sin(ang))
		var p_ring := centre + dir * (radius + w - 0.05)
		var best := centre + dir * 24.0
		var best_t := 1e6
		for i in court.size():
			var ca := court[i]
			var cb := court[(i + 1) % court.size()]
			var hit: Variant = Geometry2D.segment_intersects_segment(centre, best, ca, cb)
			if hit != null:
				var d := centre.distance_to(hit as Vector2)
				if d < best_t:
					best_t = d
					best = hit as Vector2
		_beam(Vector3(p_ring.x, y, p_ring.y), Vector3(best.x, y, best.y), 0.06, FORM_METAL, false)
	_no_roof = false
	_mode = keep


## Upper roof tapered dark plant screen (32.8 .. 36.43 m), AHU ducts, chillers, solar strip & planters.
func _the_form_roof(top_ring: PackedVector2Array, court: PackedVector2Array,
		r1: PackedVector2Array, r2: PackedVector2Array) -> void:
	var y0 := _g + 32.8
	var y1 := _g + 36.43
	_mode = M_STONE
	# Tapered dark charcoal perimeter plant screen (jll15.jpg & ortho.jpg).
	var scr_base := _ring_out(top_ring, -0.85)
	var scr_top := _ring_out(top_ring, -1.65)
	_frustum(scr_base, y0, scr_top, y1, FORM_METAL, Color.TRANSPARENT)
	var scr_in := _ring_out(top_ring, -2.05)
	for i in scr_in.size():
		var a := scr_in[i]
		var b := scr_in[(i + 1) % scr_in.size()]
		_wall(a, b, y0, y1, -_out(scr_in, a, b), FORM_METAL.darkened(0.15))
	_strip(scr_in, scr_top, y1, FORM_METAL.lightened(0.08))

	# Inner court roof parapet rim.
	var court_out := _ring_out(court, 0.55)
	for i in court.size():
		var a := court[i]
		var b := court[(i + 1) % court.size()]
		_wall(a, b, y0, y0 + 0.95, -_out(court, a, b), FORM_METAL)
	for i in court_out.size():
		var a := court_out[i]
		var b := court_out[(i + 1) % court_out.size()]
		_wall(a, b, y0, y0 + 0.95, _out(court_out, a, b), FORM_METAL)
	_strip(court, court_out, y0 + 0.95, FORM_BAND.darkened(0.15))

	# Rooftop AHU duct runs, chiller banks, and south-edge solar panel strip (ortho.jpg).
	_o = Vector2(-2368.0, 420.0)
	_a = Vector2(0.955, -0.296)
	_b = Vector2(-_a.y, _a.x)
	for box: Array in [
		[Vector2(-2.0, -23.0), 11.0, 4.0, 1.9, FORM_PLANT_BOX],
		[Vector2(18.0, -10.5), 4.5, 8.8, 1.9, FORM_PLANT_BOX],
		[Vector2(24.5, 9.5), 4.2, 8.5, 1.8, FORM_PLANT_BOX],
		[Vector2(10.5, 22.0), 10.0, 4.0, 1.8, FORM_DECK.lightened(0.14)],
		[Vector2(-12.5, 21.5), 9.0, 3.8, 1.8, FORM_PLANT_BOX],
		[Vector2(-23.5, 4.0), 3.8, 9.0, 1.8, FORM_PLANT_BOX],
	]:
		var pos: Vector2 = box[0]
		_lbox(pos.x, pos.y, box[1], box[2], y0, y0 + box[3], box[4], M_STONE, box[4].lightened(0.06))
	for pos: Vector2 in [Vector2(10.5, 22.0), Vector2(24.5, 9.5)]:
		_lbox(pos.x, pos.y, 3.2, 1.6, y0 + 1.8, y0 + 2.05, FORM_METAL, M_STONE, FORM_METAL)
	# South-edge solar panel arrays along the south parapet (ortho.jpg bottom edge).
	_lbox(-14.0, 29.0, 9.0, 1.1, y0, y0 + 0.45, FORM_SOLAR, M_STONE, FORM_SOLAR.lightened(0.08))
	_lbox(14.0, 29.0, 9.0, 1.1, y0, y0 + 0.45, FORM_SOLAR, M_STONE, FORM_SOLAR.lightened(0.08))

	# Low planted terrace boxes along the deep NW/W terraces (y = 12.3 m & 20.4 m).
	for side_i in [0, 6]:
		var ei: int = FORM_STRAIGHT[side_i]
		var a := r1[ei]
		var b := r1[(ei + 1) % r1.size()]
		var inward := -_out(r1, a, b)
		var mid := (a + b) * 0.5 + inward * 1.6
		var dir := (b - a).normalized()
		var hl := minf(a.distance_to(b) * 0.28, 7.0)
		var r := PackedVector2Array([
			mid - dir * hl - inward * 0.7, mid + dir * hl - inward * 0.7,
			mid + dir * hl + inward * 0.7, mid - dir * hl + inward * 0.7,
		])
		_prism(kit_ccw(r), _g + 12.3, _g + 12.95, FORM_METAL, FORM_GREEN)
	for side_i in [0, 1]:
		var ei: int = FORM_STRAIGHT[side_i]
		var a := r2[ei]
		var b := r2[(ei + 1) % r2.size()]
		var inward := -_out(r2, a, b)
		var mid := (a + b) * 0.5 + inward * 1.1
		var dir := (b - a).normalized()
		var hl := minf(a.distance_to(b) * 0.24, 5.5)
		var r := PackedVector2Array([
			mid - dir * hl - inward * 0.55, mid + dir * hl - inward * 0.55,
			mid + dir * hl + inward * 0.55, mid - dir * hl + inward * 0.55,
		])
		_prism(kit_ccw(r), _g + 20.4, _g + 21.0, FORM_METAL, FORM_GREEN)
