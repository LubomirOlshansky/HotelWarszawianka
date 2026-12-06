extends "res://scripts/landmarks/wola_offices.gd"
## Row 235. Whole-building models for the automotive school, Okopowa 55,
## Jasna 24 and the southern Krucza 6/14 range.

const ROW_235_OUTLINES := {
	Vector2(-2744.8, -1935.9): "m26",  # 12818, the school and its workshops
	Vector2(-3094.3, -1564.0): "m28",  # 2979, between the Bursa and the west annex
	Vector2(-910.7, -275.7): "m29",  # 4652, between Jasna 22 and Jasna 26
	Vector2(-289.2, 999.8): "m30",  # 6681, north of the Metalexport connector
}


func _find_row_235() -> void:
	for building: Dictionary in data["buildings"]:
		var points: Array = building["p"]
		if points.size() < 6 or not str(building.get("name", "")).is_empty():
			continue
		var anchor := Vector2(points[0], points[1])
		if ROW_235_OUTLINES.has(anchor):
			_add_site(ROW_235_OUTLINES[anchor], [_pts(points)])


## The classroom bar, pool and workshop share a plan axis across the open slot.
func _build_m26(site: Dictionary) -> void:
	var footprint: PackedVector2Array = site["zone"][0]
	_mode = M_STONE
	_g = _ground_under(footprint)
	kit_front(footprint[7], footprint[6])
	var wall := Color("#ccc3b0")
	var slate := Color("#626975")
	var zinc := Color("#b7b9b4")
	var workshop := _lrect(Rect2(0.0, -48.6, 66.9, 48.6))
	var classroom := _lrect(Rect2(9.65, -94.35, 48.32, 33.65))
	var stair := _lrect(Rect2(-2.6, -94.32, 12.32, 9.45))
	var pool := _lrect(Rect2(-38.72, -97.0, 36.19, 12.25))

	_prism(workshop, _g - 1.0, _g + 6.4, Color("#aca294"), Color("#68645d"))
	_prism(classroom, _g - 1.0, _g + 13.3, wall, slate)
	_prism(stair, _g - 1.0, _g + 11.45, wall, Color("#6a6359"))
	_parapet(stair, _g + 11.45, 0.25, wall)
	_prism(pool, _g - 1.0, _g + 6.6, wall, slate)
	var links: Array[PackedVector2Array] = []
	for start: float in [15.6, 43.7]:
		var link := _lrect(Rect2(start, -60.78, 8.0, 12.27))
		links.append(link)
		_prism(link, _g - 1.0, _g + 4.2, Color("#83888a"), Color("#545c65"))
		_collide(link)
	for shell: PackedVector2Array in [workshop, classroom, stair, pool]:
		_collide(shell)

	# Five ranks of six rooflights, each with a steep north-facing side.
	for rank in range(5):
		for row in range(6):
			var u := 6.4 + rank * 13.35
			var v := -6.6 - row * 7.05
			var foot := _rect(u, v, 5.0, 1.47)
			var ridge := _rect(u, v + 0.89, 4.78, 0.34)
			_frustum(foot, _g + 6.4, ridge, _g + 8.5, zinc, zinc.lightened(0.08))

	var monitor := _rect(33.4, -77.6, 13.3, 10.15)
	var monitor_top := _rect(33.4, -77.6, 11.9, 8.6)
	var monitor_zinc := Color("#b1b9c5")
	_frustum(monitor, _g + 13.3, monitor_top, _g + 15.12, monitor_zinc, monitor_zinc)
	_lbox(33.4, -77.6, 9.65, 6.1, _g + 15.12, _g + 15.3, Color("#5d6575"))
	for u: float in [16.9, 50.0]:
		_lbox(u, -77.6, 2.7, 2.25, _g + 13.3, _g + 14.45, Color("#9da2a4"))
	_m26_fronts(classroom, pool, stair, workshop, links)


## The cream teaching bar has split ribbons, with broader glazed groups on the pool wing.
func _m26_fronts(classroom: PackedVector2Array, pool: PackedVector2Array,
		stair: PackedVector2Array, workshop: PackedVector2Array, links: Array[PackedVector2Array]) -> void:
	var frame := Color("#f0eee5")
	var glass := Color("#576976")
	var accent := Color("#797163")
	for i in classroom.size():
		var b := classroom[(i + 1) % classroom.size()]
		var width := kit_front_out(classroom[i], b, _out(classroom, classroom[i], b))
		kit_night("public_dark")
		var groups := 8 if i % 2 == 0 else 4
		var gap := -0.35 if i % 2 == 0 else -0.5
		var margin := 0.8
		var module := (width - 2.0 * margin) / (2.0 * groups - gap)
		var centres := kit_rhythm(margin, width - margin, [groups, gap, groups])
		var half := module * float(groups) * 0.5 - 0.08
		for y: float in [2.88, 6.25, 9.68]:
			for u: float in centres:
				kit_ribbon(u - half, u + half, _g + y, 1.48, module, frame, glass)
		kit_shade(0.18, width - 0.18, _g + 13.1, 0.17, Color("#ccc3b0"))
		if i == 0:
			var door := width * 0.68
			kit_lobby(door - 1.48, door + 1.48, 2.36, Color("#776e60"))
			kit_canopy(door, _g + 2.54, 1.82, 0.84, accent, Color("#ccc3b0"))
			kit_face(0.16)
			kit_lesenes(door - 1.53, door + 1.53, _g + 0.10, _g + 2.36, 3, frame, 0.09)
	for i: int in [0, 2]:
		var b := pool[(i + 1) % pool.size()]
		var width := kit_front_out(pool[i], b, _out(pool, pool[i], b))
		kit_night("public_dark")
		var centres := kit_rhythm(0.76, width - 0.76, [1, 1, 1, 1, 1, 1, 1, 1])
		for u: float in centres:
			kit_ribbon(u - 1.62, u + 1.62, _g + 1.8, 3.2, 0.82, frame, glass)
		kit_shade(0.32, width - 0.32, _g + 1.67, 0.24, accent)
	var stair_width := kit_front_out(stair[2], stair[3], _out(stair, stair[2], stair[3]))
	kit_night("public_dark")
	kit_casements([stair_width * 0.53], [_g + 2.7, _g + 6.1, _g + 9.4],
			1.36, 0.6, frame, glass, Bars.MULLION, false)
	for i: int in [1, 2]:
		var b := workshop[(i + 1) % workshop.size()]
		var width := kit_front_out(workshop[i], b, _out(workshop, workshop[i], b))
		var bays := kit_rhythm(1.25, width - 1.25, [1.15, 1, 1, 1, 1.15])
		kit_panes(bays, [_g + 1.05, _g + 3.28], 4.5, 1.5, glass, 0.05, false)
		kit_shade(0.58, width - 0.58, _g + 5.42, 0.30, accent)
	for link: PackedVector2Array in links:
		for i: int in [1, 3]:
			var width := kit_front_out(link[i], link[(i + 1) % 4], _out(link, link[i], link[(i + 1) % 4]))
			var bays := kit_rhythm(0.38, width - 0.38, [1, 1, 1, 1, 1])
			kit_panes(bays, [_g + 0.74], 2.08, 2.66, glass, 0.05, false)


## Flat grey decks and the splayed south end of Centrum Okopowa.
func _build_m28(site: Dictionary) -> void:
	var raw: PackedVector2Array = site["zone"][0]
	var shell := _simplify(raw, 0.22)
	_mode = M_STONE
	_g = _ground_under(raw)
	var origin := raw[22]
	kit_front(origin, raw[1])
	var wall := Color("#d4cdc1")
	var roof := Color("#aeb8c3")
	var joint_limit := _lrect(Rect2(-1.5, -1.5, 11.95, 25.0))
	var joint := _largest(Geometry2D.intersect_polygons(shell, joint_limit))
	var body := _largest(Geometry2D.clip_polygons(shell, joint_limit))
	var north_limit := _lrect(Rect2(9.5, -1.5, 21.0, 25.0))
	var north := _largest(Geometry2D.intersect_polygons(body, north_limit))
	_prism(shell, _g - 1.0, _g + 10.8, wall, Color.TRANSPARENT)
	_cap(joint, _g + 10.8, Color("#72767c"))
	_prism(body, _g + 10.8, _g + 16.2, wall, Color.TRANSPARENT)
	for deck: PackedVector2Array in Geometry2D.clip_polygons(body, north_limit):
		_cap(deck, _g + 16.2, roof)
	_prism(north, _g + 16.2, _g + 16.65, wall, roof.lightened(0.07))
	_lbox(17.4, 12.45, 1.18, 0.72, _g + 16.65, _g + 17.42, roof.darkened(0.21))
	for plant: Vector2 in [Vector2(39.1, 11.8), Vector2(46.3, 5.5)]:
		_lbox(plant.x, plant.y, 1.3, 0.8, _g + 16.2, _g + 17.25, roof.darkened(0.24))
	_collide(shell)
	_m28_fronts(raw, _w(10.50, 0.0))


## Pairs of small openings flank Okopowa's dark stack. The court has its own lit stair.
func _m28_fronts(raw: PackedVector2Array, street_north: Vector2) -> void:
	var frame := Color("#f2f0e8")
	var glass := Color("#52616c")
	var accent := Color("#89837a")
	var street_stair := Color("#454f58")
	var levels := [_g + 1.65, _g + 5.26, _g + 8.91, _g + 12.62]
	var width := kit_front_out(raw[1], street_north, _out(raw, raw[0], raw[1]))
	kit_night("public_dark")
	var bays := kit_rhythm(0.6, width - 0.8,
			[1.2, 1, 1, -0.22, 1, 1, -0.18, 1, 1, -0.24, 1, 1, -0.24, 1, 1])
	kit_casements(bays, levels, 1.27, 0.62, frame, glass, Bars.MULLION, false)
	kit_shade(0.14, width - 0.14, _g + 1.15, 0.74, accent)
	width = kit_front_out(raw[5], raw[6], _out(raw, raw[5], raw[6]))
	kit_night("public_dark")
	kit_casements(kit_rhythm(0.5, width - 0.5, [1, 1]), levels,
			1.27, 0.64, frame, glass, Bars.MULLION, false)
	width = kit_front_out(raw[2], raw[4], _out(raw, raw[2], raw[4]))
	kit_night("public_dark")
	kit_stair_strip(width * 0.5, _g + 0.59, _g + 14.9, width * 0.39, street_stair, glass, 3.65)

	width = kit_front_out(raw[11], raw[15], _out(raw, raw[14], raw[15]))
	kit_night("public_dark")
	var court := kit_rhythm(0.72, width - 0.65, [1, 1, 1, 1.35, 1, 1, 1, 1])
	kit_casements(court, levels.slice(1), 1.22, 0.58, frame, glass, Bars.MULLION, false)
	kit_panes([court[0], court[1], court[2], court[4], court[5], court[6], court[7]],
			[_g + 1.5], 1.13, 1.37, glass, 0.05, false)
	var door: float = court[3]
	kit_lobby(door - 1.56, door + 1.56, 2.66, Color("#79756d"))
	kit_canopy(door, _g + 2.90, 1.79, 0.68, accent, Color("#d4cdc1"))
	kit_face(0.16)
	kit_lesenes(door - 1.63, door + 1.63, _g + 0.1, _g + 2.69, 3, frame, 0.1)
	width = kit_front_out(raw[19], raw[20], _out(raw, raw[19], raw[20]))
	# Four cool-white landing panels hold one colour through the night.
	var left := width * 0.22
	var right := width * 0.78
	for level in range(4):
		var y := _g + 0.66 + level * 3.65
		kit_crown_band(y, y + 3.49, glass, left, right)
		kit_shade(left, right, y + 3.65, 0.22, street_stair)


## Five older levels and two added levels in the narrow infill at Jasna 24.
func _build_m29(site: Dictionary) -> void:
	var raw: PackedVector2Array = site["zone"][0]
	var shell := _simplify(raw, 0.24)
	_mode = M_STONE
	_g = _ground_under(raw)
	kit_front(raw[5], raw[3])
	var roof := Color("#60626a")
	var crown := raw.duplicate()
	for i in [3, 4, 5]:
		crown[i] -= _b * 0.55
	crown = _simplify(crown, 0.24)
	_prism(shell, _g - 0.9, _g + 18.55, Color("#d0c6b5"), Color.TRANSPARENT)
	for ledge: PackedVector2Array in Geometry2D.clip_polygons(shell, crown):
		_cap(ledge, _g + 18.55, roof)
	for i in crown.size():
		var a := crown[i]
		var b := crown[(i + 1) % crown.size()]
		var out := _out(crown, a, b)
		var wall := Color("#a69e98") if out.dot(_b) > 0.9 else Color("#c4bcae")
		_wall(a, b, _g + 18.55, _g + 25.36, out, wall)
	_cap(crown, _g + 25.36, roof)
	_ring_slab(crown, _g + 25.16, _g + 25.4, 0.20, Color("#a9a69c"))
	var plant := Color("#a4a7a6")
	_lbox(3.7, -10.65, 1.55, 1.55, _g + 25.36, _g + 27.1, plant)
	_lbox(16.1, -11.15, 2.45, 1.25, _g + 25.36, _g + 26.55, plant)
	_lbox(23.6, -10.0, 2.9, 2.2, _g + 25.36, _g + 26.72, plant)
	_collide(shell)
	_m29_fronts(raw, crown)


## Jasna's narrow sash rows continue onto the shallow street setback.
func _m29_fronts(raw: PackedVector2Array, crown: PackedVector2Array) -> void:
	var frame := Color("#43464a")
	var glass := Color("#627285")
	var stone := Color("#d0c6b5")
	var accent := Color("#a69e98")
	var width := kit_front_out(raw[5], raw[3], _out(raw, raw[3], raw[4]))
	kit_night("office_rows")
	var rhythm := [-0.35, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.35]
	var bays := kit_rhythm(0.38, width - 0.38, rhythm)
	kit_casements(bays, [_g + 4.67, _g + 8.19, _g + 11.71, _g + 15.23],
			1.76, 0.82, frame, glass, Bars.MULLION, false)
	for y: float in [6.58, 10.10, 13.62, 17.14]:
		kit_shade(0.1, width - 0.1, _g + y, 0.11, stone)
	var shops := kit_rhythm(0.8, width - 0.8, [1.25, 1, 1.25])
	for u: float in [shops[0], shops[2]]:
		kit_shopfront(u, _g + 0.22, _g + 3.09, 2.80, frame, glass, accent)
	var door: float = shops[1]
	kit_lobby(door - 1.85, door + 1.85, 3.20, Color("#7b776f"))
	kit_shade(door - 2.12, door + 2.12, _g + 3.64, 0.22, stone)
	kit_face(0.16)
	kit_lesenes(door - 1.89, door + 1.89, _g + 0.1, _g + 3.22, 3, frame, 0.10)

	# The upper shell moves only the street plane, 0.55 metres back from these same axes.
	kit_face(-0.55)
	kit_casements(bays, [_g + 19.30, _g + 22.61], 1.65, 0.76, frame, glass, Bars.MULLION, false)
	kit_shade(0.16, width - 0.16, _g + 25.13, 0.13, accent)
	var yard_a := raw[0]
	var yard_b := raw[2]
	width = kit_front_out(yard_a, yard_b, _out(crown, yard_a, yard_b))
	kit_night("office_rows")
	var yard := kit_rhythm(0.47, width - 0.57, [1, 1, 1, -1.25, 1, 1, 1, 1, 1])
	kit_panes(yard, [_g + 1.35, _g + 4.67, _g + 8.19, _g + 11.71, _g + 15.23,
			_g + 19.3, _g + 22.61], 1.48, 1.54, glass, 0.075)
	var stair := width * 0.387
	for level in range(7):
		var y := _g + 0.57 + level * 3.41
		kit_crown_band(y, y + 3.25, glass, stair - 1.19, stair + 1.19)
		kit_shade(stair - 1.19, stair + 1.19, y + 3.41, 0.21, frame)


## The pink southern range of Krucza 6/14, with its recessed ground envelope.
func _build_m30(site: Dictionary) -> void:
	var raw: PackedVector2Array = site["zone"][0]
	_mode = M_STONE
	_g = _ground_under(raw)
	var along := (raw[1] - raw[0]).normalized()
	kit_front(raw[6], raw[6] + along)
	var length := 50.86
	var depth := 13.35
	var shell := _lrect(Rect2(0.0, -depth, length, depth))
	var base := _lrect(Rect2(0.0, -depth, length, depth - 1.45))
	var stone := Color("#bcb5a9")
	var rose := Color("#a66e77")
	var roof := Color("#62656b")
	_prism(base, _g - 0.85, _g + 5.1, stone.darkened(0.17), Color.TRANSPARENT)
	_soffit(_lrect(Rect2(0.0, -1.45, length, 1.45)), _g + 5.1, stone.darkened(0.14))
	_prism(shell, _g + 5.1, _g + 9.0, stone, Color.TRANSPARENT)
	var south := along
	var street := _b
	for i in shell.size():
		var a := shell[i]
		var b := shell[(i + 1) % shell.size()]
		var out := _out(shell, a, b)
		var wall := rose if out.dot(street) > 0.9 or out.dot(south) > 0.9 else stone
		_wall(a, b, _g + 9.0, _g + 23.0, out, wall)
	_prism(shell, _g + 23.0, _g + 26.4, stone.lightened(0.16), Color.TRANSPARENT)
	_gable(0.0, length, -depth * 0.5, depth * 0.5, _g + 26.4, 0.5, roof, roof)
	_lbox(17.0, -4.2, 6.1, 1.95, _g + 26.52, _g + 27.42, roof.lightened(0.16))
	_collide(base)
	_m30_fronts(shell, length, stone)


## The real Krucza arcade opens into a deep shaded walk, with glazing at its back.
func _m30_fronts(shell: PackedVector2Array, length: float, stone: Color) -> void:
	var frame := Color("#e3d9cd")
	var dark_frame := Color("#514949")
	var glass := Color("#566375")
	var accent := Color("#8a8278")
	kit_night("office_rows")
	var rhythm := [-0.35, 1, 1, 1, 1, 1, 1, 1.12, 1.12, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1.12, 1.12, 1, -0.35]
	var bays := kit_rhythm(0.65, length - 0.61, rhythm)
	for pair: int in [6, 17]:
		_kquad(bays[pair] - 1.12, bays[pair + 1] + 1.12, _g + 9.20, _g + 22.64,
				0.025, Color("#82747a"))
	for row: int in range(6):
		var y := _g + float([6.20, 9.90, 13.36, 16.86, 20.29, 23.71][row])
		var h := float([1.54, 1.76, 1.76, 1.76, 1.60, 1.59][row])
		for i in bays.size():
			var bars := Bars.TEE if row == 1 else Bars.NONE
			if row != 1 and i in [6, 7, 17, 18]:
				bars = Bars.MULLION
			kit_casement(bays[i], y, h, 0.74 if i in [6, 7, 17, 18] else 0.63, frame, glass, bars, false)
	kit_shade(0.12, length - 0.12, _g + 23.0, 0.22, stone)
	kit_shade(0.12, length - 0.12, _g + 9.0, 0.24, stone)
	kit_shade(0.12, length - 0.12, _g + 5.08, 0.21, stone)
	kit_face(0.025)
	for pair: int in [6, 17]:
		kit_lesenes(bays[pair] - 1.04, bays[pair + 1] + 1.04, _g + 9.20, _g + 22.64, 2, accent, 0.13)
	kit_face(0.0)

	var arcade := kit_rhythm(0.61, length - 0.61, [1, 1, 1, 1, 1, 1, 1, 1])
	for i in range(arcade.size() + 1):
		var u := lerpf(0.61, length - 0.61, float(i) / arcade.size())
		var pier := _rect(u, -0.58, 0.38, 0.43)
		_prism(pier, _g - 0.55, _g + 5.1, stone, Color.TRANSPARENT)
		_collide_span(pier, _g - 0.55, _g + 5.1)
	kit_face(-1.45)
	kit_shade(0.17, length - 0.17, _g + 4.75, 0.36, accent)
	for i in arcade.size():
		var u: float = arcade[i]
		if i == 5:
			kit_lobby(u - 2.0, u + 2.0, 3.02, Color("#786e61"))
		else:
			kit_shopfront(u, _g + 0.17, _g + 2.86, 2.19, dark_frame, glass, accent)
		kit_edge_line(Vector2(u - 2.12, _g + 3.78), Vector2(u + 2.12, _g + 3.78),
				Color("#ac9b80"), 0.12)

	var width := kit_front_out(shell[1], shell[2], _out(shell, shell[1], shell[2]))
	kit_night("office_rows")
	var end_bays := kit_rhythm(0.7, width - 0.56, [-0.5, 1, 1, 1, -0.5])
	kit_casements(end_bays, [_g + 9.9, _g + 13.36, _g + 16.86, _g + 20.29, _g + 23.71],
			1.55, 0.72, frame, glass, Bars.NONE, false)
	width = kit_front_out(shell[0], shell[1], _out(shell, shell[0], shell[1]))
	kit_night("office_rows")
	kit_panes(_spread(1.50, width - 1.38, 18), [_g + 6.2, _g + 9.9, _g + 13.36,
			_g + 16.86, _g + 20.29, _g + 23.71], 1.27, 1.55, glass)
