extends "res://scripts/landmarks/wola_offices.gd"
## Row 231: whole buildings for the interwar ministry, Świętokrzyska slab,
## former Prosta offices and Stawki schools. Plans and reference surveys are in the site specs.

const M6_WALL := Color("#815f56")
const M6_ROOF := Color("#55575a")
const M6_BASALT := Color("#343538")
const M6_FRAME := Color("#c5bbb0")
const M8_WALL := Color("#bbb5a8")
const M8_ROOF := Color("#666c71")
const M8_BUFF := Color("#84786a")
const M8_FRAME := Color("#ebeae3")
const M9_WALL := Color("#c2c3bd")
const M9_ROOF := Color("#5e6161")
const M9_CANOPY := Color("#bfc2b8")
const M9_CHARCOAL := Color("#4c4b4a")
const M9_FRAME := Color("#81898e")
const M9_GLASS := Color("#65808c")
const M10_SCHOOL := Color("#c9c5b5")
const M10_SCHOOL_ROOF := Color("#5e6268")
const M10_UNIVERSITY := Color("#c4bfae")
const M10_UNIVERSITY_ROOF := Color("#626d77")
const M10_OCHRE := Color("#a39075")
const M10_FRAME := Color("#ecebe6")


func _find_row_231() -> void:
	var north := _outline_at(Vector2(-1315.0, 1113.0))
	var centre := _outline_at(Vector2(-1295.0, 1127.0))
	var south := _outline_at(Vector2(-1302.0, 1150.0))
	var annex := _outline_at(Vector2(-1283.0, 1102.0))
	if north.size() >= 3 and centre.size() >= 3 and south.size() >= 3 and annex.size() >= 3:
		# The GUGiK run is a union of the north range, crosswing and low northeast annex.
		# Its bounds centre is in the yard. The annex's street block supplies its existing walls.
		_add_site("m6", [north, centre, south, _square(Vector2(-1297.86, 1114.56), 0.35)])
		sites[-1]["annex_roof"] = annex

	var slab := _outline_at(Vector2(-865.0, -228.0))
	_add_site("m8", [slab])

	var office := _outline_at(Vector2(-2843.0, 515.0))
	var service := _outline_at(Vector2(-2793.5, 512.6))
	if office.size() >= 3 and service.size() >= 3:
		_add_site("m9", [office, service])

	var school := _outline_at(Vector2(-2333.0, -2066.0))
	var university := _outline_at(Vector2(-2284.0, -2048.0))
	if school.size() >= 3 and university.size() >= 3:
		# The university's LoD2 bounds centre is just inside the crook of the garden.
		_add_site("m10", [school, university, _square(Vector2(-2281.26, -2043.69), 0.35)])


func _build_row_231(site: Dictionary, in_city: bool) -> void:
	match site["key"]:
		"m6":
			_build_m6(site, in_city)
		"m8":
			_build_m8(site)
		"m9":
			_build_m9(site)
		"m10":
			_build_m10(site)


## Interwar ministry: joined brick wings, a raised crosswing and the higher west head.
func _build_m6(site: Dictionary, in_city: bool) -> void:
	_o = Vector2(-1326.1, 1104.6)
	_a = Vector2(0.944, -0.330).normalized()
	_b = Vector2(-_a.y, _a.x)
	_g = _ground_under(site["zone"][1])
	_mode = M_STONE
	var trunk := _lpoly([[0.0, 0.0], [14.7, 0.0], [14.7, 22.8],
		[40.9, 23.0], [40.9, 39.2], [15.0, 39.2], [14.9, 61.8],
		[0.2, 61.5], [0.2, 39.1], [-0.8, 39.1], [-0.8, 22.8], [0.0, 22.8]])
	var crosswing := _lpoly([[-0.8, 22.8], [40.9, 23.0], [40.9, 39.2], [-0.8, 39.1]])
	_prism(trunk, _g - 0.85, _g + 29.7, M6_WALL, M6_ROOF)
	_prism(crosswing, _g + 29.7, _g + 33.4, M6_WALL, M6_ROOF)
	var head := _lrect(Rect2(-0.8, 23.0, 13.5, 15.9))
	_prism(head, _g + 33.4, _g + 35.8, M6_WALL, Color("#666668"))
	_lbox(10.5, 54.5, 1.45, 1.25, _g + 29.7, _g + 30.7, M6_ROOF)
	_collide(trunk)
	if in_city:
		# Replace only the cap lost with the shared run. The adjacent street block owns the annex.
		var annex: PackedVector2Array = site["annex_roof"]
		var pick_id := _id
		_id = 0
		_cap(annex, _ground_under(annex) + 11.7, M6_ROOF)
		_id = pick_id
	_dress_m6(trunk)


func _dress_m6(trunk: PackedVector2Array) -> void:
	var wing_rows := [_g + 2.15, _g + 6.55, _g + 11.0,
		_g + 15.45, _g + 19.9, _g + 24.35]
	for edge: int in [7, 11, 0, 6]:
		var a := trunk[edge]
		var b := trunk[(edge + 1) % trunk.size()]
		var width := kit_front_out(a, b, _out(trunk, a, b))
		kit_night("public_dark")
		var rhythm := [1, 1, 1, 1, 1, 1, 1] if edge in [7, 11] else [1, 1, 1, -0.45, 1, 1]
		var cols := kit_rhythm(0.65, width - 0.65, rhythm)
		_kquad(0.12, width - 0.12, _g - 0.2, _g + 1.4, 0.028, M6_BASALT)
		kit_casements(cols, wing_rows, 2.68, 0.85, M6_FRAME, PAL_GLASS_DARK, Bars.TEE, true)
		kit_shade(0.08, width - 0.08, _g + 28.7, 0.34, M6_WALL)
		kit_ledge(0.08, width - 0.08, _g + 28.85, 0.22, M6_FRAME.darkened(0.26), 0.09)

	var width := kit_front_out(trunk[9], trunk[10], _out(trunk, trunk[9], trunk[10]))
	kit_night("public_dark")
	var entrance := kit_rhythm(0.15, width - 0.15, [1, 1, 1, 1, 1])
	kit_flood(FLOOD_CREAM)
	_kquad(0.11, width - 0.11, _g + 0.1, _g + 29.62, 0.028, M6_WALL)
	_flood = false
	kit_face(0.028)
	kit_arcade(0.19, width - 0.19, _g + 0.05, _g + 6.4, 5, M6_BASALT, M6_WALL, PAL_GLASS_DARK, false, false)
	kit_lesenes(0.22, width - 0.22, _g + 6.48, _g + 29.25, 6, M6_WALL.darkened(0.34), 0.59)
	kit_casements(entrance, [_g + 7.45, _g + 11.6, _g + 15.75, _g + 19.9, _g + 24.05],
		3.15, 0.8, M6_FRAME, Color("#404851"), Bars.TEE, false)
	for u: float in entrance:
		kit_lobby(u - 0.55, u + 0.55, 4.0, Color("#9a8064"))
	kit_ledge(0.08, width - 0.08, _g + 32.8, 0.28, M6_FRAME.darkened(0.22), 0.09)

	for edge: int in [1, 2, 3, 4, 5]:
		var a := trunk[edge]
		var b := trunk[edge + 1]
		var side := kit_front_out(a, b, _out(trunk, a, b))
		kit_night("public_dark")
		var start := 8.4 if edge == 2 else 0.9
		kit_panes(_spread(start, side - 0.95, roundi((side - start) / 3.6)), wing_rows,
			1.58, 2.58, PAL_GLASS_DARK)


## Świętokrzyska 18: a continuous roof with two shallow front projections.
func _build_m8(site: Dictionary) -> void:
	_o = Vector2(-900.2, -210.5)
	_a = Vector2(0.953, -0.303).normalized()
	_b = Vector2(-_a.y, _a.x)
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var slab := _lpoly([[0.0, 0.0], [32.5, 0.0], [32.5, 0.55], [41.0, 0.55],
		[41.0, 0.0], [67.0, 0.0], [67.0, 0.55], [75.0, 0.55], [75.0, 0.0],
		[102.5, 0.0], [102.8, -14.4], [0.0, -14.3]])
	var deck := _g + 26.4
	_prism(slab, _g - 0.8, deck, M8_WALL, M8_ROOF)
	_lbox(38.8, -10.6, 1.6, 1.45, deck, deck + 0.95, M8_ROOF, M_STONE, M8_ROOF.lightened(0.12))
	_lbox(63.7, -10.2, 2.1, 1.35, deck, deck + 1.05, M8_ROOF, M_STONE, M8_ROOF.lightened(0.10))
	for u: float in [6.6, 10.0, 13.4, 16.8, 20.2, 24.5, 28.0, 43.5, 47.0, 50.5,
			54.0, 57.5, 61.0, 70.0, 76.5, 80.0, 83.5, 87.0, 90.5, 94.0, 98.0]:
		_lbox(u, -6.8, 0.49, 0.45, deck, deck + 0.40, M8_ROOF.darkened(0.25))
	for u: float in [11.3, 14.7, 18.1, 21.5, 45.2, 48.7, 52.2, 55.7, 59.2, 79.0, 82.5, 86.0, 89.5, 93.0, 96.5]:
		_lbox(u, -9.2, 0.42, 0.43, deck, deck + 0.37, M8_ROOF.darkened(0.24))
	_collide(slab)
	_dress_m8(slab)


func _dress_m8(slab: PackedVector2Array) -> void:
	var rows := [_g + 9.0, _g + 13.0, _g + 17.0, _g + 21.0]
	var regular := [1, 1, 1, 1, 1, 1, 1, 1]
	var projection := [-0.25, 0.9, 0.9, 0.9, -0.25]
	for edge: int in [0, 2, 4, 6, 8, 11]:
		var a := slab[edge]
		var b := slab[(edge + 1) % slab.size()]
		var width := kit_front_out(a, b, _out(slab, a, b))
		kit_night("office_rows")
		var rhythm := regular if edge in [0, 4, 8] else projection
		if edge == 11:
			rhythm = [1, 1, -0.4, 1, 1]
		var cols := kit_rhythm(0.38, width - 0.38, rhythm)
		var pier := 0.81 if edge in [2, 6] else 1.04
		_kquad(0.04, width - 0.04, _g - 0.25, _g + 5.48, 0.028, M8_BUFF.lightened(0.17))
		_kquad(0.04, width - 0.04, _g + 5.5, _g + 8.23, 0.028, M8_BUFF)
		kit_casements(cols, rows, 2.83, pier, M8_FRAME, Color("#536064"), Bars.MULLION, true)
		kit_panes(cols, [_g + 6.05], 2.0 * pier, 1.47, Color("#41484b"), 0.06)
		kit_shade(0.04, width - 0.04, _g + 8.53, 0.27, M8_WALL)
		kit_ledge(0.04, width - 0.04, _g + 25.66, 0.36, M8_FRAME.darkened(0.2), 0.09)
		var shops := [1.05, 1.0, -0.28, 1.0, 0.92] if edge in [0, 4, 8] else [1.0]
		if edge == 11:
			shops = [1.0, -0.4, 1.0]
		var doors := kit_rhythm(0.45, width - 0.45, shops)
		kit_face(0.028)
		for u: float in doors:
			var half := minf(2.25, width * 0.39)
			var awning := Color("#786745") if edge in [0, 4] else Color("#626859")
			if edge in [2, 6, 11]:
				awning = Color.TRANSPARENT
			kit_shopfront(u, _g + 0.08, _g + 4.22, half, M8_FRAME.darkened(0.42),
				Color("#4b5050"), M8_BUFF.darkened(0.19), awning)
			if edge == 4 and u == doors[1]:
				kit_lobby(u - 1.55, u + 1.55, 4.07, Color("#a18c6f"))
			elif (edge == 0 or edge == 8) and u == doors[0]:
				kit_face(-0.01)
				kit_lobby(u - 1.87, u + 0.57, 3.94, Color("#8f775b"), true)
				kit_face(0.028)

	for edge: int in [9, 10]:
		var a := slab[edge]
		var b := slab[edge + 1]
		var width := kit_front_out(a, b, _out(slab, a, b))
		kit_night("office_rows")
		kit_panes(_spread(1.6, width - 1.6, roundi(width / 3.55)), rows, 2.03, 2.72, Color("#4d585b"))
		kit_shade(0.1, width - 0.1, _g + 8.23, 0.6, M8_BUFF)


## Pre-demolition Prosta 69 with its open flat roof canopies.
func _build_m9(site: Dictionary) -> void:
	_o = Vector2(-2892.3, 515.1)
	_a = Vector2(0.972, -0.233).normalized()
	_b = Vector2(-_a.y, _a.x)
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var deck := _g + 27.6
	# The old footprint includes the entry apron. The enclosed stair is the narrow head.
	var body := _lpoly([[0.0, 0.0], [25.0, 0.0], [25.0, -5.2], [34.6, -5.2],
		[34.6, 0.1], [100.7, 0.1], [100.6, 17.7], [0.0, 17.4]])
	_prism(body, _g - 0.8, deck, M9_WALL, M9_ROOF)
	_prism(_lrect(Rect2(25.0, -5.2, 9.6, 9.1)), deck, _g + 31.4, M9_WALL, M9_CANOPY)
	var service := _simplify(site["zone"][1], 0.65)
	_prism(service, _g - 0.8, _g + 26.3, M9_WALL.darkened(0.08), M9_ROOF)
	for span: Vector2 in [Vector2(2.0, 24.4), Vector2(35.4, 98.3)]:
		var u := (span.x + span.y) * 0.5
		var hu := (span.y - span.x) * 0.5
		for v: float in [4.0, 12.2]:
			for post: float in [span.x + 0.65, u, span.y - 0.65]:
				_lbox(post, v, 0.17, 0.17, deck, deck + 1.9, M9_WALL)
			var canopy := _lrect(Rect2(span.x, v - 1.7, hu * 2.0, 3.4))
			_prism(canopy, deck + 1.9, deck + 2.3, M9_CANOPY, M9_CANOPY)
			_soffit(canopy, deck + 1.9, M9_CANOPY.darkened(0.18))
	_collide(body)
	_collide(service)
	_dress_m9(body, service)


func _dress_m9(body: PackedVector2Array, service: PackedVector2Array) -> void:
	var prosta := {
		0: [1, 1, 1, 1, 1, 1, 1, 1, -0.30],
		2: [-0.30, 0.8, 1.1, 0.8, -0.30],
		4: [-0.30, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
		7: [1, 1, -0.5, 1, 1, 1],
	}
	for edge: int in prosta:
		var a := body[edge]
		var b := body[(edge + 1) % body.size()]
		var width := kit_front_out(a, b, _out(body, a, b))
		kit_night("office_rows")
		# The three Prosta frames run east to west, opposite the list in the survey.
		var rhythm: Array = prosta[edge]
		if edge != 7:
			rhythm.reverse()
		var cols := kit_rhythm(0.38, width - 0.38, rhythm)
		var half := width / float(rhythm.size()) * 0.41
		for u: float in cols:
			var mullion_step := half * 2.0 if edge in [2, 7] else half
			kit_curtain(u - half, u + half, _g + 4.86, _g + 26.67, mullion_step, 3.64,
				M9_GLASS, M9_FRAME.darkened(0.26), M9_FRAME)
		_kquad(0.04, width - 0.04, _g - 0.15, _g + 4.79, 0.028, M9_CHARCOAL)
		_kquad(0.08, width - 0.08, _g + 8.46, _g + 8.94, 0.11, M9_WALL.lightened(0.1))
		kit_ledge(0.05, width - 0.05, _g + 27.02, 0.26, M9_WALL.lightened(0.09), 0.08)
		kit_face(0.028)
		if edge == 2:
			kit_arcade(0.6, width - 0.6, _g + 0.02, _g + 4.68, 3,
				M9_CHARCOAL, M9_CHARCOAL, M9_GLASS.darkened(0.48), false, false)
			kit_lobby(width * 0.5 - 1.11, width * 0.5 + 1.11, 3.51, Color("#a99478"))
			kit_face(0.079)
			kit_letters("69", width * 0.5, _g + 3.96, 0.58, Color("#e9e7df"), M_LAMP)
			kit_face(0.0)
			kit_stair_strip(width * 0.5, _g + 27.85, _g + 30.78, 0.44, M9_FRAME, M9_GLASS, 3.0)
		elif edge != 7:
			var shops := [1.0, 0.8, 1.0, -0.32, 1.0, 1.0, 0.9] if edge == 0 else [1, 1, 0.9, 1, 1, -0.6, 1, 1, 1, 1, 1, -0.32, 0.9, 1, 1, 1]
			for u: float in kit_rhythm(0.42, width - 0.42, shops):
				kit_shopfront(u, _g + 0.1, _g + 3.87, 1.24, M9_FRAME.darkened(0.35),
					M9_GLASS.darkened(0.48), M9_CHARCOAL.lightened(0.08))

	var rows := [_g + 6.0, _g + 10.45, _g + 14.9, _g + 19.35, _g + 23.8]
	for edge: int in [1, 3, 6]:
		var a := body[edge]
		var b := body[edge + 1]
		var width := kit_front_out(a, b, _out(body, a, b))
		kit_night("office_rows")
		kit_panes(_spread(1.2, width - 1.2, roundi(width / 4.05)), rows, 1.82, 2.24, M9_GLASS.darkened(0.24))
	for i in service.size():
		var a := service[i]
		var b := service[(i + 1) % service.size()]
		var width := kit_front_out(a, b, _out(service, a, b))
		if width > 3.9 and not Geometry2D.is_point_in_polygon((a + b) * 0.5 + _b * 0.2, body):
			kit_night("office_rows")
			kit_panes(_spread(1.15, width - 1.15, roundi(width / 4.25)), rows, 1.65, 2.02, M9_GLASS.darkened(0.34))


## The two historic schools have distinct datums and footprints on opposite sides of Stawki.
func _build_m10(site: Dictionary) -> void:
	_mode = M_STONE
	_o = Vector2(-2369.6, -2024.1)
	_a = Vector2(0.754, -0.657).normalized()
	_b = Vector2(-_a.y, _a.x)
	var school := _simplify(site["zone"][0], 0.65)
	_g = _ground_under(school)
	var lower := _g + 17.5
	_prism(school, _g - 0.85, lower, M10_SCHOOL, M10_SCHOOL_ROOF)
	# Keep the projections of three stair heads and the lower yard strip behind them.
	var east := _lpoly([[29.7, -7.4], [38.9, -7.4], [38.9, -14.35],
		[96.6, -14.35], [96.6, -0.15], [70.5, -0.15], [70.5, 1.05],
		[65.0, 1.05], [65.0, -0.1], [29.7, -0.24]])
	var upper := _g + 19.2
	_prism(east, lower, upper, M10_SCHOOL, M10_SCHOOL_ROOF)
	for u: float in [43.8, 67.8, 91.0]:
		_lbox(u, -12.9, 1.55, 2.8, lower, upper + 0.9, M10_SCHOOL, M_STONE, M10_SCHOOL_ROOF)
	for u: float in [54.9, 79.6]:
		_lbox(u, -10.2, 8.0, 2.6, upper, upper + 0.58, M10_SCHOOL_ROOF, M_STONE, M10_SCHOOL_ROOF.lightened(0.09))
	for v: float in [-42.5, -37.7, -32.9, -27.4, -22.4, -17.5]:
		_lbox(24.5, v, 0.65, 0.6, lower, lower + 0.45, M10_SCHOOL_ROOF.darkened(0.18))
	_collide(school)
	_dress_m10_school(school)

	_o = Vector2(-2304.2, -2045.4)
	_a = Vector2(0.754, -0.657).normalized()
	_b = Vector2(-_a.y, _a.x)
	var university := _simplify(site["zone"][1], 0.56)
	_g = _ground_under(university)
	var main := _lpoly([[0.15, 0.1], [13.8, 0.1], [15.0, -0.54], [46.6, -0.66],
		[46.6, 15.3], [37.65, 15.3], [37.65, 13.48], [29.82, 13.48],
		[29.82, 15.2], [0.15, 15.2]])
	_prism(university, _g - 0.85, _g + 18.4, M10_UNIVERSITY, M10_UNIVERSITY_ROOF)
	_prism(main, _g + 18.4, _g + 19.0, M10_UNIVERSITY, M10_UNIVERSITY_ROOF)
	_lbox(23.6, 5.65, 15.6, 3.9, _g + 19.0, _g + 19.72, M10_UNIVERSITY_ROOF,
			M_STONE, M10_UNIVERSITY_ROOF.lightened(0.08))
	_lbox(41.9, 7.15, 3.8, 5.1, _g + 19.0, _g + 20.4, M10_UNIVERSITY, M_STONE, M10_UNIVERSITY_ROOF)
	_collide(university)
	_dress_m10_university(university)


func _dress_m10_school(school: PackedVector2Array) -> void:
	var rows := [_g + 5.55, _g + 9.44, _g + 13.33]
	# Long street wall in four lengths, including the shallow central projection.
	var street := {
		27: [1, 1, 1, 1, -0.5, 1, 1, 1],
		26: [1, 1, 1, 1, 1, 1, 1],
		24: [1, 1],
		22: [1, 1, 1, 1, 1],
	}
	for edge: int in street:
		var a := school[edge]
		var b := school[edge + 1]
		var width := kit_front_out(a, b, _out(school, a, b))
		kit_night("public_dark")
		var cols := kit_rhythm(0.37, width - 0.37, street[edge])
		_kquad(0.06, width - 0.06, _g - 0.22, _g + 4.78, 0.028, M10_OCHRE)
		kit_lesenes(0.28, width - 0.28, _g + 4.83, _g + 16.99,
			street[edge].size() + 1, M10_SCHOOL.darkened(0.23), 0.21)
		kit_casements(cols, rows, 2.73, minf(0.99, width / float(cols.size()) * 0.32),
			M10_FRAME, Color("#6e7471"), Bars.TEE, true)
		var lower_cols := cols.duplicate()
		if edge == 24:
			lower_cols.clear()
			kit_lobby(0.98, width - 0.98, 3.63, Color("#a79779"))
		kit_panes(lower_cols, [_g + 1.36], 1.75, 2.17, Color("#4d524f"), 0.066)
		kit_face(0.028)
		kit_shade(0.06, width - 0.06, _g + 5.0, 0.27, M10_SCHOOL)
		kit_face(0.0)
		kit_ledge(0.06, width - 0.06, _g + 16.95, 0.27, M10_FRAME.darkened(0.16), 0.09)

	for edge: int in [0, 1, 10, 12, 14, 16, 18, 21, 28, 32]:
		var a := school[edge]
		var b := school[edge + 1]
		var width := kit_front_out(a, b, _out(school, a, b))
		kit_night("public_dark")
		if edge in [10, 14, 18]:
			kit_night("glass_lantern")
			kit_stair_strip(width * 0.5, _g + 1.2, _g + 17.04, minf(0.57, width * 0.21),
				M10_FRAME, Color("#6e7471"), 3.75)
		else:
			var count := roundi(width / 3.1)
			kit_panes(_spread(1.1, width - 1.1, count), rows, 1.66, 2.55, Color("#626a68"))
			kit_shade(0.06, width - 0.06, _g + 4.88, 0.52, M10_OCHRE)


func _dress_m10_university(university: PackedVector2Array) -> void:
	var rows := [_g + 3.94, _g + 7.44, _g + 10.94, _g + 14.44]
	for edge: int in [2, 3, 1, 4, 7, 8, 11, 12]:
		var a := university[edge]
		var b := university[(edge + 1) % university.size()]
		var width := kit_front_out(a, b, _out(university, a, b))
		kit_night("public_dark")
		if edge in [2, 3]:
			var rhythm := [1, 1, 1, 1, 1, 1, -0.55, 1, 1, 1, 1, 1, 1] if edge == 2 else [-0.65, 1, 1, 1]
			var cols := kit_rhythm(0.55, width - 0.55, rhythm)
			_kquad(0.07, width - 0.07, _g - 0.25, _g + 3.4, 0.028, M10_OCHRE)
			kit_casements(cols, rows, 2.21, 1.14, M10_FRAME, Color("#616b6b"), Bars.TEE, true)
			kit_shade(0.05, width - 0.05, _g + 17.65, 0.4, M10_UNIVERSITY)
			if edge == 2:
				kit_lobby(width * 0.5 - 1.85, width * 0.5 + 1.85, 3.46, Color("#a89a7d"))
		else:
			kit_panes(_spread(1.2, width - 1.2, roundi(width / 3.9)), rows, 2.12, 2.22, Color("#616b6b"))
