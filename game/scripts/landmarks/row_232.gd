extends "res://scripts/landmarks/wola_offices.gd"
## Row 232 whole-building landmarks for Praga, Muranów, Powiśle, Wola and Ochota.
## The volumes, colour references and facade plans are in specs m11–m15.

const M11_WALL := Color("#c5bfb2")
const M11_ROOF := Color("#555965")
const M12_WALL := Color("#bdb8af")
const M12_ROOF := Color("#575d67")
const M12_FOLD := Color("#6f5661")
const M12_CLERESTORY := Color("#465460")
const M12_FOLD_PITCH := 6.8
const M12_TILE_RUN := 5.35
const M13_OFFICE := Color("#54636b")
const M13_HOME := Color("#3c3d40")
const M13_ROOF := Color("#666c70")
const M14_WALL := Color("#c6c5bf")
const M14_ROOF := Color("#777171")
const M14_CURVE := Color("#444e58")
const M15_WALL := Color("#8b929a")
const M15_ROOF := Color("#59595b")
## Daylight wall colours above and the accents and frames below follow each site's street photographs.
const M11_ACCENT := Color("#737983")
const M11_FRAME := Color("#ece8df")
const M11_GLASS := Color("#53616c")
const M12_ACCENT := Color("#73514e")
const M12_FRAME := Color("#ebeae4")
const M12_GLASS := Color("#586977")
const M13_OFFICE_ACCENT := Color("#8e6e53")
const M13_OFFICE_FRAME := Color("#242b30")
const M13_HOME_ACCENT := Color("#92704d")
const M13_HOME_FRAME := Color("#212125")
const M13_OFFICE_GLASS := Color("#465e71")
const M13_HOME_GLASS := Color("#535e6a")
const M14_ACCENT := Color("#9b6b47")
const M14_FRAME := Color("#424a50")
const M14_GLASS := Color("#697d8d")
const M15_ACCENT := Color("#56575b")
const M15_FRAME := Color("#d7d5cd")
const M15_GLASS := Color("#586675")
const ROW_232_KEYS := ["m11", "m12", "m13", "m14", "m15"]


func _find_row_232() -> void:
	_add_site("m11", [_outline_at(Vector2(557, -1871))])
	_add_site("m12", [_outline_at(Vector2(-2562, -1988))])
	var office := _outline_at(Vector2(286, -637))
	var corner := _outline_at(Vector2(255, -585))
	if office.size() >= 3 and corner.size() >= 3:
		# The vertex mean falls in the office's notch. The small zone drops its OSM shell.
		_add_site("m13", [office, corner, _square(_centre(office), 0.65)])
	_add_site("m14", [_outline_at(Vector2(-2919, -517))])
	_add_site("m15", [_outline_at(Vector2(-1356, 1450))])


## The row follows quiet sites and street blocks, which have no corresponding card.
func _row_232_card_id(cards: Array[Dictionary], key: String) -> int:
	for i in range(cards.size() - 1, -1, -1):
		if cards[i]["key"] == key:
			return i + 1
	return 0


func _build_m11(site: Dictionary) -> void:
	_mode = M_STONE
	_g = _ground_under(site["zone"][0])
	var origin := Vector2(513.9, -1856.2)
	kit_front(origin, origin + Vector2(0.825, -0.565))
	var podium := _lpoly([[0.0, -0.5], [66.5, -0.4], [66.5, 3.6], [88.4, 3.6],
		[88.4, 5.2], [93.3, 5.2], [93.3, 18.7], [84.7, 18.6], [85.1, 16.0],
		[69.6, 16.0], [70.4, 18.5], [0.5, 18.4], [-0.15, 17.5]])
	var slab := _lpoly([[8.5, 0.0], [16.9, 0.0], [16.9, 4.7], [88.4, 4.7],
		[88.4, 5.2], [93.3, 5.2], [93.3, 18.7], [85.1, 18.7], [85.1, 17.55],
		[69.6, 17.55], [69.6, 18.5], [8.5, 18.5]])
	_prism(podium, _g - 0.8, _g + 10.3, M11_WALL.darkened(0.11), M11_ROOF)
	_prism(slab, _g + 10.3, _g + 28.05, M11_WALL, Color.TRANSPARENT)
	var rim := _ring_out(slab, 0.32)
	_prism(rim, _g + 28.05, _g + 28.6, M11_WALL.lightened(0.12), M11_ROOF.lightened(0.06))
	_parapet(rim, _g + 28.6, 0.6, M11_WALL.lightened(0.12))
	for i in 8:
		var along := 21.0 + i * 6.4
		_lbox(along, 10.3, 1.35, 0.48, _g + 28.6, _g + 29.06, Color("#a9a9a6"))
		_lbox(along - 1.7, 14.25, 1.15, 0.44, _g + 28.6, _g + 29.0, Color("#a9a9a6"))
	_lbox(88.7, 9.4, 2.1, 2.3, _g + 28.6, _g + 30.0, M11_ROOF.lightened(0.23))
	_lbox(82.0, 7.6, 2.4, 0.68, _g + 28.6, _g + 29.55, M11_ROOF.lightened(0.24))
	_collide(podium)
	_m11_facades(podium, slab)


func _build_m12(site: Dictionary) -> void:
	_mode = M_STONE
	_g = _ground_under(site["zone"][0])
	var origin := Vector2(-2619.7, -1986.3)
	kit_front(origin, origin + Vector2(0.883, -0.469))
	var base := _lrect(Rect2(0.0, 0.0, 112.0, 54.1))
	var courts := [_lrect(Rect2(8.2, 9.0, 10.9, 33.9)),
		_lrect(Rect2(33.8, 7.8, 12.6, 38.5))]
	var foot := _g - 0.8
	var deck := _g + 7.2
	_prism(base, foot, deck, M12_WALL, Color.TRANSPARENT)
	_cap_holes(base, courts, deck, M12_ROOF)
	for court: PackedVector2Array in courts:
		for i in court.size():
			var a := court[i]
			var b := court[(i + 1) % court.size()]
			_wall(a, b, foot, deck, -_out(court, a, b), M12_WALL.darkened(0.14))
		_collide(court)
	var classrooms := _lrect(Rect2(19.1, 2.8, 14.7, 48.5))
	_prism(classrooms, deck, _g + 18.4, M12_WALL, M12_ROOF.lightened(0.09))
	_parapet(classrooms, _g + 18.4, 0.28, Color("#a07a70"))
	for vent: Vector2 in [Vector2(21.9, 7.2), Vector2(29.8, 11.1), Vector2(24.4, 14.2),
			Vector2(29.3, 23.4), Vector2(26.0, 27.1), Vector2(20.9, 38.5), Vector2(27.4, 45.1),
			Vector2(31.2, 48.0)]:
		_lbox(vent.x, vent.y, 1.34, 0.37, _g + 18.4, _g + 18.92, Color("#996759"))
	var hall_start := 50.3
	var hall := _lrect(Rect2(hall_start, 7.8, 8 * M12_FOLD_PITCH, 38.5))
	_prism(hall, deck, _g + 8.45, M12_WALL.darkened(0.17), Color.TRANSPARENT)
	for i in 8:
		_m12_roof_fold(hall_start + M12_FOLD_PITCH * i, _g + 8.45, _g + 11.5)
	_collide(base)
	_m12_facades(base, classrooms, courts)


## Each workshop fold has a long tile face and a steep clerestory on the opposite side.
func _m12_roof_fold(start: float, eave: float, top: float) -> void:
	var left := _w(start, 7.8)
	var right := _w(start + M12_FOLD_PITCH, 7.8)
	var ridge := _w(start + M12_TILE_RUN, 7.8)
	var across := Vector3(_b.x, 0.0, _b.y) * 38.5
	var along := Vector3(_a.x, 0.0, _a.y)
	var a := Vector3(left.x, eave, left.y)
	var b := Vector3(right.x, eave, right.y)
	var c := Vector3(ridge.x, top, ridge.y)
	var rise := top - eave
	var tile_normal := (Vector3.UP * M12_TILE_RUN - along * rise).normalized()
	var clerestory_normal := (Vector3.UP * (M12_FOLD_PITCH - M12_TILE_RUN) + along * rise).normalized()
	_quad(a, a + across, c + across, c, tile_normal, M12_FOLD)
	_quad(c, c + across, b + across, b, clerestory_normal, M12_CLERESTORY)
	var end_normal := across.normalized()
	var uv := Vector2(-1.0, -1.0)
	_tri(a, c, b, -end_normal, M12_WALL, uv, uv, uv, top - _g)
	_tri(a + across, b + across, c + across, end_normal, M12_WALL, uv, uv, uv, top - _g)


func _build_m13(site: Dictionary) -> void:
	_mode = M_STONE
	var office: PackedVector2Array = site["zone"][0]
	var corner: PackedVector2Array = site["zone"][1]
	_g = minf(_ground_under(office), _ground_under(corner))
	var office_base := _ring_out(office, -0.65)
	_prism(office_base, _g - 0.8, _g + 4.25, M13_OFFICE.darkened(0.23), Color.TRANSPARENT)
	_prism(office, _g + 4.25, _g + 22.2, M13_OFFICE, M13_ROOF)
	_soffit(office, _g + 4.25, M13_OFFICE.darkened(0.38))
	_parapet(office, _g + 22.2, 0.48, M13_OFFICE.lightened(0.13))
	var roof_rooms := _pts([261.8, -654.0, 268.5, -655.2, 298.0, -633.8, 305.2, -624.1,
		275.3, -602.8, 270.1, -608.0, 293.6, -624.0, 291.4, -629.7, 285.9, -634.7])
	_prism(roof_rooms, _g + 22.2, _g + 25.0, Color("#727575"), M13_ROOF.darkened(0.10))
	_prism(_pts([279.9, -614.3, 283.6, -616.9, 285.5, -614.6, 281.7, -612.0]),
		_g + 25.0, _g + 25.4, Color("#666c6b"), M13_ROOF)
	_collide(office_base)

	var home_base := _ring_out(corner, -0.7)
	_prism(home_base, _g - 0.8, _g + 4.1, M13_HOME.darkened(0.27), Color.TRANSPARENT)
	_prism(corner, _g + 4.1, _g + 20.1, M13_HOME, M13_ROOF.darkened(0.17))
	_soffit(corner, _g + 4.1, M13_HOME.darkened(0.38))
	_collide(home_base)
	kit_front(Vector2(233.6, -579.8), Vector2(258.4, -594.0))
	_lbox(22.0, 5.8, 13.7, 2.6, _g + 20.1, _g + 22.45, M13_HOME, M_STONE, M13_ROOF.darkened(0.11))
	_m13_canopy()
	_m13_facades(office, office_base, corner, home_base)


## The completed apartment's folded terrace canopy, with its open inner strip.
func _m13_canopy() -> void:
	var roof_edges := [Vector3(4.9, 22.35, 5.6), Vector3(7.2, 23.7, 10.2),
		Vector3(17.5, 22.7, 10.1), Vector3(29.0, 22.55, 9.85), Vector3(37.9, 23.45, 8.7)]
	for i in roof_edges.size() - 1:
		var p: Vector3 = roof_edges[i]
		var q: Vector3 = roof_edges[i + 1]
		var a := _w(p.x, p.z)
		var b := _w(q.x, q.z)
		var c := _w(q.x, 6.0)
		var d := _w(p.x, minf(6.0, p.z - 0.8))
		var outer_a := Vector3(a.x, _g + p.y, a.y)
		var outer_b := Vector3(b.x, _g + q.y, b.y)
		var inner_b := Vector3(c.x, _g + 22.45, c.y)
		var inner_a := Vector3(d.x, _g + 22.45, d.y)
		var colour := Color("#343439")
		_quad(outer_a, outer_b, inner_b, inner_a, Vector3.UP, colour)
		_quad(outer_a, inner_a, inner_b, outer_b, Vector3.DOWN, colour.darkened(0.12))


func _build_m14(site: Dictionary) -> void:
	_mode = M_STONE
	_g = _ground_under(site["zone"][0])
	var origin := Vector2(-2927.9, -520.3)
	kit_front(origin, origin + Vector2(0.976, -0.219))
	var body := _lpoly([[0.0, 0.0], [6.0, -0.72], [6.0, -5.6], [31.0, -5.7],
		[31.1, -0.27], [56.5, -0.2], [56.5, 12.4], [31.0, 12.2],
		[31.0, 11.4], [23.4, 11.3], [23.4, 10.7], [12.7, 10.7], [12.7, 10.2],
		[0.0, 9.9]])
	var curve := _lpoly([[-8.3, -0.3], [0.0, 0.0], [0.0, 7.9],
		[-1.8, 7.2], [-3.55, 6.0], [-5.35, 4.25], [-6.85, 2.45], [-7.9, 0.65]])
	_prism(body, _g - 0.8, _g + 25.9, M14_WALL, M14_ROOF)
	_parapet(body, _g + 25.9, 0.45, M14_WALL.lightened(0.15))
	_prism(curve, _g - 0.8, _g + 4.35, M14_WALL.darkened(0.17), Color.TRANSPARENT)
	_prism(curve, _g + 4.35, _g + 23.8, M14_CURVE, M14_ROOF.darkened(0.14))
	_lbox(29.0, 1.1, 4.1, 3.35, _g + 25.9, _g + 28.8, M14_WALL.darkened(0.12))
	for u: float in [19.4, 21.25, 23.1, 25.0]:
		_lbox(u, 1.65, 0.66, 1.4, _g + 25.9, _g + 26.85, Color("#a9a8a3"))
	_collide(body)
	_collide(curve)
	_m14_facades(body, curve)


func _build_m15(site: Dictionary) -> void:
	_mode = M_STONE
	_g = _ground_under(site["zone"][0])
	var origin := Vector2(-1368.8, 1505.0)
	kit_front(origin, origin + Vector2(0.040, -0.999))
	var body := _lpoly([[0.0, 0.0], [10.3, 0.0], [10.4, 5.1], [70.1, 4.8],
		[81.0, 4.7], [82.4, 24.4], [84.0, 24.4], [84.7, 37.0], [73.8, 38.4],
		[72.6, 37.5], [72.3, 32.1], [71.4, 17.8], [70.4, 17.8], [70.1, 14.9],
		[61.7, 14.9], [61.7, 17.3], [1.0, 17.5], [1.1, 12.0], [0.0, 11.9]])
	_prism(body, _g - 0.8, _g + 2.35, M15_WALL.darkened(0.34), Color.TRANSPARENT)
	_prism(body, _g + 2.35, _g + 14.8, M15_WALL, Color.TRANSPARENT)
	var cornice := _ring_out(body, 0.23)
	_prism(cornice, _g + 14.8, _g + 15.1, M15_WALL.darkened(0.12), M15_ROOF.lightened(0.08))
	var upper := _ring_out(body, -0.62)
	_prism(upper, _g + 15.1, _g + 17.7, M15_WALL.darkened(0.04), M15_ROOF)
	_parapet(upper, _g + 17.7, 0.25, M15_WALL.darkened(0.12))
	_collide(body)
	_m15_facades(body, upper)


## The long street elevation continues across the slab's shallow changes of plane.
func _m11_facades(podium: PackedVector2Array, slab: PackedVector2Array) -> void:
	var rows := [_g + 11.75, _g + 15.15, _g + 18.55, _g + 21.95, _g + 25.35]
	var street := {
		10: [1, 1, 1, 1, 1, 1, 1, -0.55, 1, 1, 1, 1, 1, 1, 1, -0.55, 1, 1, 1, 1, 1, 1],
		8: [1, 1, 1, -0.55, 1], 6: [1, 1], 11: [1, 1, 1, 1, 1, 1],
	}
	for edge: int in street:
		var a := slab[edge]
		var b := slab[(edge + 1) % slab.size()]
		var width := kit_front_out(a, b, _out(slab, a, b))
		kit_night("public_dark")
		kit_casements(kit_rhythm(0.64, width - 0.64, street[edge]), rows, 1.42, 0.69,
				M11_FRAME, M11_GLASS, Bars.NONE, false)
		kit_shade(0.18, width - 0.18, _g + 28.02, 0.23, M11_WALL)

	var width := kit_front_out(slab[2], slab[3], _out(slab, slab[2], slab[3]))
	kit_night("public_dark")
	var yard := [1, 1, 1, 1, 1, 1, -1, 1, 1, 1, 1, 1, 1, -1,
		1, 1, 1, 1, 1, 1, -1.1, 1, 1, 1, 1, 1, 1, -2]
	kit_panes(kit_rhythm(0.9, width - 1.2, yard), rows, 1.36, 1.4, M11_GLASS)
	kit_shade(0.35, width - 0.35, _g + 27.98, 0.26, M11_WALL)

	width = kit_front_out(podium[10], podium[11], _out(podium, podium[10], podium[11]))
	kit_night("public_dark")
	var door := width * 0.30
	kit_shop_band(0.9, door - 3.3, _g + 2.2, _g + 5.15, 3.4, M11_GLASS)
	kit_shop_band(door + 3.3, width - 0.8, _g + 2.2, _g + 5.15, 3.4, M11_GLASS)
	var upper_podium := kit_rhythm(0.9, width - 0.8,
			[1, 1, 1, 1, 1, -0.55, 1, 1, 1, 1, 1, 1, -0.55, 1, 1, 1, 1, 1])
	kit_casements(upper_podium, [_g + 7.02], 1.37, 0.83, M11_FRAME, M11_GLASS, Bars.MULLION, false)
	kit_flood(FLOOD_CREAM)
	kit_lesenes(door, door, _g + 0.2, _g + 4.82, 1, M11_WALL, 5.9)
	_flood = false
	kit_lobby(door - 2.68, door + 2.68, 4.15, Color("#d2b487"))
	kit_canopy(door, _g + 5.45, 3.05, 1.8, M11_ACCENT, M11_WALL)


## The classrooms have banks of small white frames and one uninterrupted stair slot.
func _m12_facades(base: PackedVector2Array, bar: PackedVector2Array, courts: Array) -> void:
	var rows := [_g + 7.64, _g + 10.32, _g + 13.0, _g + 15.68]
	var width := kit_front_out(bar[3], bar[0], _out(bar, bar[3], bar[0]))
	kit_night("public_dark")
	var classroom_bays := kit_rhythm(0.7, width - 0.7,
			[1, 1, 1, 1, 1, 1, 1, -1.55, 1, 1, 1, 1, 1, 1, 1])
	for y: float in rows:
		for u: float in classroom_bays:
			kit_ribbon(u - 1.14, u + 1.14, y, 1.40, 0.76, M12_FRAME, M12_GLASS)
	var stair := width * 0.5
	kit_stair_strip(stair, _g + 7.54, _g + 17.95, 1.93, M12_ACCENT, Color("#80909a"), 1.74)
	# The school leaves the bottom landing warm during use, with the upper stair dark.
	_kquad(stair - 1.93, stair + 1.93, _g + 7.62, _g + 9.16, 0.085,
			Color("#9a9690"), pack_pane(1, 0.20, 0.74))
	kit_shade(0.3, width - 0.3, _g + 18.33, 0.19, M12_WALL)

	width = kit_front_out(bar[1], bar[2], _out(bar, bar[1], bar[2]))
	kit_night("public_dark")
	kit_panes(_spread(1.35, width - 1.35, 13), rows, 1.36, 2.28, M12_GLASS)

	for edge: int in [0, 2]:
		var a := bar[edge]
		var b := bar[edge + 1]
		width = kit_front_out(a, b, _out(bar, a, b))
		kit_night("public_dark")
		kit_casements(kit_rhythm(0.45, width - 0.45, [0.55, -4, 0.55]), rows.slice(1),
				1.35, 0.43, M12_FRAME, M12_GLASS, Bars.MULLION, false)

	for edge in base.size():
		var a := base[edge]
		var b := base[(edge + 1) % base.size()]
		width = kit_front_out(a, b, _out(base, a, b))
		kit_night("public_dark")
		if edge == 3:
			var door := width * 0.5
			kit_shop_band(1.3, door - 3.4, _g + 2.0, _g + 4.70, 3.0, M12_GLASS)
			kit_shop_band(door + 3.4, width - 1.3, _g + 2.0, _g + 4.70, 3.0, M12_GLASS)
			kit_lobby(door - 2.4, door + 2.4, 3.40, Color("#d4bb98"), true)
			kit_canopy(door, _g + 4.35, 3.15, 2.15, M12_ACCENT, M12_WALL)
		elif edge == 0:
			var shops := kit_rhythm(2.0, width - 2.0,
					[1, 1, 1, -0.65, 1, 1, 1, 1, -0.8, 1, 1, 1, 1, -1.2, 1, 1, 1, 1, 1])
			kit_casements(shops, [_g + 2.35], 1.95, 1.55, M12_FRAME, M12_GLASS, Bars.MULLION, false)
		elif edge == 2:
			kit_panes(_spread(1.5, width - 1.5, 20), [_g + 2.35], 1.95, 2.0, M12_GLASS)
		else:
			kit_shop_band(1.2, width - 1.2, _g + 2.3, _g + 4.25, 3.75, M12_GLASS)

	for court: PackedVector2Array in courts:
		for edge: int in [0, 2]:
			var a := court[edge]
			var b := court[edge + 1]
			width = kit_front_out(a, b, -_out(court, a, b))
			kit_night("public_dark")
			kit_panes(_spread(0.65, width - 0.65, 4), [_g + 2.6, _g + 4.8], 1.25, 1.05, M12_GLASS)


## The office's glass and the apartment's loggias meet at a separate building joint.
func _m13_facades(office: PackedVector2Array, office_base: PackedVector2Array,
		home: PackedVector2Array, home_base: PackedVector2Array) -> void:
	var street := {
		0: [1, 1, 1, 1, 1, 1, -0.55, 1, 1, 1, 1, 1],
		1: [1, 1, 1, 1, 1, 1, 1],
		2: [1, 1, 1, 1, 1, 1, 1, 1, -0.55, 1, 1, 1, 1, 1, 1, 1, 1, 1],
	}
	for edge in office.size():
		var a := office[edge]
		var b := office[(edge + 1) % office.size()]
		var width := kit_front_out(a, b, _out(office, a, b))
		kit_night("office_rows")
		if edge in street:
			var weight := 0.0
			for bay: float in street[edge]:
				weight += absf(bay)
			var bay_width := (width - 0.75) / weight
			var start := -1.0
			var last := -1.0
			for u: float in kit_rhythm(0.38, width - 0.37, street[edge]):
				if start < 0.0:
					start = u - bay_width * 0.48
				elif u - last > bay_width * 1.2:
					kit_curtain(start, last + bay_width * 0.48, _g + 4.38, _g + 21.95,
							bay_width, 3.52, M13_OFFICE_GLASS, M13_OFFICE_FRAME, M13_OFFICE_ACCENT)
					start = u - bay_width * 0.48
				last = u
			kit_curtain(start, last + bay_width * 0.48, _g + 4.38, _g + 21.95,
					bay_width, 3.52, M13_OFFICE_GLASS, M13_OFFICE_FRAME, M13_OFFICE_ACCENT)
		elif edge in [4, 5, 6, 7, 8, 9] and width > 6.0:
			kit_panes(_spread(1.25, width - 1.25, maxi(2, roundi(width / 4.7))),
					[_g + 4.6, _g + 8.12, _g + 11.64, _g + 15.16, _g + 18.68],
					2.86, 1.94, M13_OFFICE_GLASS)

	for edge: int in [0, 1, 2, 7, 8]:
		var a := office_base[edge]
		var b := office_base[(edge + 1) % office_base.size()]
		var width := kit_front_out(a, b, _out(office_base, a, b))
		kit_night("office_rows")
		var end_margin := 1.8 if edge == 2 else 0.70
		var door := width * 0.57
		var glass_end := door - 1.45 if edge == 2 else width - end_margin
		kit_curtain(0.70, glass_end, _g + 0.36, _g + 3.94, 3.35, 3.55,
				M13_OFFICE_GLASS, M13_OFFICE_FRAME, M13_OFFICE_ACCENT)
		if edge == 2:
			kit_curtain(door + 1.45, width - end_margin, _g + 0.36, _g + 3.94, 3.35, 3.55,
					M13_OFFICE_GLASS, M13_OFFICE_FRAME, M13_OFFICE_ACCENT)
			kit_lobby(door - 1.35, door + 1.35, 3.65, Color("#627986"), true)
			kit_face(0.165)
			kit_canopy(door, _g + 3.99, 1.65, 0.48, M13_OFFICE_FRAME, M13_OFFICE)

	var home_street := {2: [0.65, 1], 3: [1.35, 1], 4: [1, 1.25], 5: [1, 0.75], 6: [1],
		7: [1.15, 1, -0.6, 1.2], 8: [1]}
	var rows := [_g + 4.52, _g + 7.62, _g + 10.72, _g + 13.82, _g + 16.92]
	for edge in home.size():
		var a := home[edge]
		var b := home[(edge + 1) % home.size()]
		var width := kit_front_out(a, b, _out(home, a, b))
		kit_flat(6.0)
		kit_night("flats_warm")
		if edge in home_street:
			var bays := kit_rhythm(0.55, width - 0.55, home_street[edge])
			var hw := minf(2.3, width * 0.22)
			for bay in range(1, bays.size()):
				hw = minf(hw, (bays[bay] - bays[bay - 1]) * 0.47)
			for y: float in rows:
				for u: float in bays:
					kit_loggia(u, y, 2.51, hw, Rail.GLASS, M13_HOME_FRAME, M13_HOME, M13_HOME_GLASS)
				kit_shade(0.24, width - 0.24, y - 0.14, 0.22, M13_HOME)
		elif width > 4.2:
			kit_panes(_spread(0.8, width - 0.8, 2), rows, 1.05, 1.75, M13_HOME_GLASS)

	for edge: int in [2, 3, 4, 5, 6, 7]:
		var a := home_base[edge]
		var b := home_base[(edge + 1) % home_base.size()]
		var width := kit_front_out(a, b, _out(home_base, a, b))
		# Display panes go dark overnight. The closing lobby inserts carry the warm shop light.
		kit_night("industrial")
		kit_shopfront(width * 0.5, _g + 0.25, _g + 3.34, width * 0.38,
				M13_HOME_FRAME, M13_HOME_GLASS, M13_HOME_ACCENT.darkened(0.20))
		if edge in [5, 6]:
			kit_lobby(width * 0.16, width * 0.53, 3.24, Color("#d4aa67"), true)
		elif edge == 3:
			kit_lobby(width * 0.43, width * 0.63, 3.24, Color("#a49179"))


## Two six-row banks and a dark stair slot above the Leszno shop row.
func _m14_facades(body: PackedVector2Array, curve: PackedVector2Array) -> void:
	var rows := [_g + 5.35, _g + 8.98, _g + 12.61, _g + 16.24, _g + 19.87, _g + 23.5]
	var street := {6: [-1.15, 1.25, 1, 1, 1, 1, 1, 1.35],
		8: [1, 1], 10: [1, 1, 1], 12: [1.4, 1, 1, 1], 5: [-1.7, 1.2, 1, 1, -0.5]}
	for edge: int in street:
		var a := body[edge]
		var b := body[(edge + 1) % body.size()]
		var width := kit_front_out(a, b, _out(body, a, b))
		kit_night("office_rows")
		kit_casements(kit_rhythm(0.65, width - 0.65, street[edge]), rows,
				1.49, 0.77, M14_FRAME, M14_GLASS, Bars.MULLION, false)
		kit_shade(0.19, width - 0.19, _g + 25.65, 0.22, M14_WALL)
		if edge == 6:
			kit_stair_strip(1.7, _g + 4.45, _g + 25.02, 1.07, M14_FRAME, Color("#79939e"), 1.84)
			kit_lobby(0.65, 2.75, 3.82, Color("#d7c3a2"))
		if edge != 5:
			for u: float in _spread(3.3 if edge == 6 else 0.4, width - 0.4, 4 if edge == 6 else 2):
				var hw := minf(1.80, (width - 1.0) * 0.20)
				kit_shopfront(u, _g + 0.27, _g + 3.36, hw, M14_FRAME, M14_GLASS, M14_ACCENT.darkened(0.2))

	for edge: int in [2, 4]:
		var a := body[edge]
		var b := body[edge + 1]
		var width := kit_front_out(a, b, _out(body, a, b))
		kit_night("office_rows")
		kit_panes(_spread(0.65, width - 0.65, 8 if edge == 2 else 7), rows, 1.78, 1.40, M14_GLASS)
	for edge in range(2, curve.size()):
		var a := curve[edge]
		var b := curve[(edge + 1) % curve.size()]
		var width := kit_front_out(a, b, _out(curve, a, b))
		kit_night("office_rows")
		kit_curtain(0.05, width - 0.05, _g + 4.48, _g + 23.52, 1.08, 3.26,
				M14_GLASS.darkened(0.13), M14_CURVE, M14_FRAME.lightened(0.25))
		kit_face(0.055)
		kit_lesenes(width * 0.5, width * 0.5, _g + 10.1, _g + 10.48, 1, M14_ACCENT, width - 0.16)


## The avenue reads as four recessed balcony stacks with paired pale casements between.
func _m15_facades(body: PackedVector2Array, upper: PackedVector2Array) -> void:
	var rows := [_g + 3.18, _g + 6.26, _g + 9.34, _g + 12.42]
	var a := body[15]
	var b := body[16]
	var width := kit_front_out(a, b, _out(body, a, b))
	kit_flat(6.0)
	kit_night("flats_warm")
	var avenue := [-1.25, 1, 1, 1.25, 1, 1, 1.25, 1, 1, 1.25, 1, 1, 1.25, 1, 1, 1]
	var centres := kit_rhythm(0.72, width - 0.72, avenue)
	for j in centres.size():
		for y: float in rows:
			if j in [2, 5, 8, 11]:
				kit_loggia(centres[j], y - 0.50, 2.48, 1.02, Rail.SCREEN,
						M15_ACCENT, M15_WALL, M15_GLASS)
			else:
				kit_casement(centres[j], y, 1.46, 0.73, M15_FRAME, M15_GLASS, Bars.MULLION, false)
	kit_casements(centres, [_g + 0.88], 0.91, 0.65, M15_FRAME, M15_GLASS, Bars.NONE, false)
	kit_stair_strip(lerpf(0.72, centres[0], 0.28), _g + 2.60, _g + 14.38, 0.56,
			M15_ACCENT, Color("#a19b86"), 2.95)
	kit_shade(0.20, width - 0.20, _g + 14.75, 0.23, M15_WALL)

	for edge: int in [2, 3, 6, 8, 11, 13, 15, 18]:
		var a1 := upper[edge]
		var b1 := upper[(edge + 1) % upper.size()]
		width = kit_front_out(a1, b1, _out(upper, a1, b1))
		kit_flat(6.0)
		kit_night("flats_warm")
		var cols: Array = kit_rhythm(0.72, width - 0.72, avenue) if edge == 15 \
				else _spread(0.70, width - 0.70, maxi(1, roundi(width / 4.6)))
		kit_casements(cols, [_g + 15.85], 1.10, 0.69, M15_FRAME, M15_GLASS, Bars.NONE, false)

	for edge: int in [2, 3, 4, 6, 8, 11, 13, 18]:
		var a1 := body[edge]
		var b1 := body[(edge + 1) % body.size()]
		width = kit_front_out(a1, b1, _out(body, a1, b1))
		kit_flat(6.0)
		kit_night("flats_warm")
		if edge == 18:
			kit_casements(kit_rhythm(0.52, width - 0.52, [1.25, 1, -0.65, 1, 1, 1.1]),
					rows, 1.38, 0.63, M15_FRAME, M15_GLASS, Bars.NONE, false)
			kit_night("industrial")
			kit_shopfront(width * 0.65, _g + 0.12, _g + 2.45, width * 0.26,
					M15_FRAME, M15_GLASS, M15_ACCENT)
			kit_lobby(width * 0.40, width * 0.64, 2.38, Color("#d4aa71"), true)
		elif edge == 13:
			kit_stair_strip(width * 0.5, _g + 2.55, _g + 14.52, 0.48, M15_ACCENT,
					Color("#8d8b7d"), 3.0)
		elif width > 4.0:
			kit_panes(_spread(0.75, width - 0.75, maxi(1, roundi(width / 4.85))),
					rows, 1.34, 1.38, M15_GLASS)
