extends "res://scripts/landmarks/shared.gd"
## Three whole offices on Nowogrodzka. The plans use metres east along the street and
## south across it. They also register the sites when the prebuilt city has no map buildings.

const NOWO_EAST := Vector2(0.945, -0.327)
const NOWO_SOUTH := Vector2(0.327, 0.945)

const ROMA_ORIGIN := Vector2(-1089.5, 694.7)
const ROMA_PLAN: Array[Vector2] = [
	Vector2(-1.35, 0.0), Vector2(43.0, -0.55), Vector2(43.0, 1.6), Vector2(44.75, 1.6),
	Vector2(44.75, 7.8), Vector2(42.5, 7.8), Vector2(42.5, 13.5), Vector2(37.9, 13.5),
	Vector2(37.9, 15.4), Vector2(21.6, 15.4), Vector2(22.1, 57.4), Vector2(23.8, 57.4),
	Vector2(23.8, 70.2), Vector2(20.6, 73.5), Vector2(11.0, 73.5), Vector2(11.0, 60.0),
	Vector2(-3.9, 60.0), Vector2(-3.9, 49.1), Vector2(-1.35, 49.1),
]
const ROMA_SERVICE: Array[Vector2] = [
	Vector2(-1.35, 22.75), Vector2(-1.35, 49.1), Vector2(-8.65, 49.1),
	Vector2(-8.65, 46.2), Vector2(-5.7, 38.8), Vector2(-2.4, 38.8), Vector2(-2.4, 22.75),
]
const ROMA_UPPER: Array[Vector2] = [
	Vector2(0.1, 1.8), Vector2(41.1, 1.3), Vector2(41.1, 11.85), Vector2(19.8, 13.9),
	Vector2(19.8, 58.3), Vector2(21.4, 58.3), Vector2(21.4, 70.4), Vector2(12.7, 71.6),
	Vector2(12.7, 58.2), Vector2(0.1, 58.2),
]
const ROMA_STONE := Color("#d9d0c0")
const ROMA_BASE := Color("#80594e")
const ROMA_GLASS := Color("#354e6b")
const ROMA_FRAME := Color("#56626f")
const ROMA_WHITE := Color("#e6e4dc")
const ROMA_FELT := Color("#686c70")
const ROMA_EAVE := 28.0

const BANK_ORIGIN := Vector2(-1162.4, 671.4)
const BANK_PLAN: Array[Vector2] = [
	Vector2(0.0, 0.0), Vector2(25.3, -0.25), Vector2(25.3, -6.6), Vector2(41.0, -6.6),
	Vector2(41.0, -0.25), Vector2(73.2, -0.25), Vector2(73.2, 20.9), Vector2(65.4, 20.9),
	Vector2(65.4, 16.2), Vector2(41.0, 16.2), Vector2(41.0, 21.25), Vector2(25.7, 21.25),
	Vector2(25.7, 16.2), Vector2(1.0, 16.2), Vector2(1.0, 21.0), Vector2(-6.65, 21.0),
	Vector2(-6.65, 4.9), Vector2(0.0, 4.9),
]
const BANK_STONE := Color("#c0b192")
const BANK_ACCENT := Color("#a49578")
const BANK_TRIM := Color("#ded1b3")
const BANK_FRAME := Color("#dddcd0")
const BANK_GREEN := Color("#7d9480")
const BANK_EAVE := 22.1

const PALACE_ORIGIN := Vector2(-918.1, 664.5)
const PALACE_PLAN: Array[Vector2] = [
	Vector2(0.0, 0.0), Vector2(6.2, 0.0), Vector2(6.2, -3.8), Vector2(29.2, -3.8),
	Vector2(29.2, 0.0), Vector2(35.35, 0.0), Vector2(35.35, 45.35), Vector2(0.0, 45.35),
]
const PALACE_STONE := Color("#e5d5cc")
const PALACE_TRIM := Color("#f1e6d8")
const PALACE_ACCENT := Color("#b6a599")
const PALACE_FRAME := Color("#e3dfd5")
const PALACE_ZINC := Color("#7b828b")
const PALACE_EAVE := 13.1
const PALACE_RIDGE := 17.45
const PALACE_COURT := Rect2(6.8, 10.9, 21.05, 20.35)


## The original block is replaced as a whole, including the palace's low court parts.
func _find_nowogrodzka_offices() -> void:
	_add_site("roma_office", [_nowo_ring(ROMA_ORIGIN, ROMA_PLAN), _nowo_ring(ROMA_ORIGIN, ROMA_SERVICE)])
	sites[-1]["quiet"] = true
	_add_site("nowogrodzka_urzad", [_nowo_ring(BANK_ORIGIN, BANK_PLAN)])
	sites[-1]["quiet"] = true
	_add_site("nowogrodzka_palac", [_nowo_ring(PALACE_ORIGIN, PALACE_PLAN)])
	sites[-1]["quiet"] = true


## Keep roof, wall and collision plans in the same street frame.
func _nowo_ring(origin: Vector2, plan: Array[Vector2]) -> PackedVector2Array:
	var ring := PackedVector2Array()
	for p: Vector2 in plan:
		ring.append(origin + NOWO_EAST * p.x + NOWO_SOUTH * p.y)
	return ring


## Reset the kit to the plan frame before placing roof masses or fittings.
func _nowo_plan(origin: Vector2) -> void:
	kit_front(origin, origin + NOWO_EAST)


## Set the frame and the office profile on one surveyed wall.
func _nowo_front(ring: PackedVector2Array, edge: int, profile := "office_rows") -> float:
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var w := kit_front_out(a, b, _out(ring, a, b))
	kit_night(profile)
	return w


## Roma's pale stone office turns south behind the theatre. The short service wing occupies
## the notch at the foot of the west wall, below the taller return.
func _build_roma_office(_site: Dictionary) -> void:
	var body := _nowo_ring(ROMA_ORIGIN, ROMA_PLAN)
	var service := _nowo_ring(ROMA_ORIGIN, ROMA_SERVICE)
	var upper := _nowo_ring(ROMA_ORIGIN, ROMA_UPPER)
	_g = _ground_under(body)
	_prism(body, _g - 0.85, _g + ROMA_EAVE, ROMA_STONE, ROMA_FELT, M_STONE, M_STONE)
	_prism(service, _g - 0.85, _g + 6.1, ROMA_BASE, ROMA_FELT, M_STONE, M_STONE)
	## The shared service wall is inside the building. Its exposed perimeter remains solid to cars.
	for ring: PackedVector2Array in Geometry2D.merge_polygons(body, service):
		_collide(ring)
	_prism(upper, _g + ROMA_EAVE, _g + 32.0, ROMA_WHITE, ROMA_FELT, M_STONE, M_STONE)
	kit_cornice_ring(body, _g + ROMA_EAVE - 0.6, ROMA_WHITE, 0.6, 0.24)
	_nowo_roma_entrance(body)
	_roma_returns(body)
	_roma_terraces(upper)


## One tall round-headed window over the entry, flanked by two big mullioned fields and
## narrower side lights. The stone grid sits in front of the glass over the red stone shops.
func _nowo_roma_entrance(body: PackedVector2Array) -> void:
	var w := _nowo_front(body, 0)
	kit_ledge(0.0, w, _g + 0.1, 5.1, ROMA_BASE, 0.12)
	kit_ledge(0.05, w - 0.05, _g + 5.21, 0.58, ROMA_BASE.darkened(0.13), 0.16)
	var u := w * 0.5
	kit_round_window(_w(u, 0.0), _a, _b, _g + 5.93, _g + 20.6, 3.65, ROMA_WHITE, ROMA_GLASS, 0.95)
	kit_face(0.11)
	kit_curtain(u - 3.51, u + 3.51, _g + 6.02, _g + 20.52, 1.4, 3.62,
			ROMA_GLASS, ROMA_FRAME.darkened(0.22), ROMA_FRAME)
	kit_face(0.0)
	for limits: Vector2 in [Vector2(2.0, 6.4), Vector2(7.7, u - 4.65),
			Vector2(u + 4.65, w - 7.7), Vector2(w - 6.4, w - 2.0)]:
		kit_curtain(limits.x, limits.y, _g + 6.01, _g + 20.05, 1.65, 3.52,
				ROMA_GLASS, ROMA_FRAME.darkened(0.22), ROMA_FRAME)
		kit_ledge(limits.x, limits.y, _g + 20.05, 0.68, ROMA_WHITE, 0.55)
	var piers: Array[float] = [1.05, 7.0, u - 4.22, u + 4.22, w - 7.0, w - 1.05]
	kit_proud_lesenes(piers, _g + 5.84, _g + 21.05, 1.25, 0.39, ROMA_WHITE)
	kit_proud_lesenes(piers, _g + 0.24, _g + 5.1, 1.04, 0.38, ROMA_BASE.darkened(0.13))
	var shops: Array[float] = kit_rhythm(1.0, w - 1.0, [1, 1, 1, 1, 1.15, 1, 1, 1, 1])
	kit_face(0.16)
	kit_use(Use.RETAIL)
	for i in shops.size():
		if i != 4:
			kit_shopfront(shops[i], _g + 0.4, _g + 3.72, 1.56, ROMA_FRAME, ROMA_GLASS,
					ROMA_BASE.darkened(0.19), ROMA_BASE.darkened(0.22) if i in [2, 6] else Color.TRANSPARENT)
	kit_curtain(u - 2.6, u + 2.6, _g + 0.36, _g + 4.42, 1.3, 4.05,
			ROMA_GLASS, ROMA_FRAME.darkened(0.21), ROMA_FRAME, [0, 1, 2, 3])
	kit_canopy(u, _g + 4.99, 3.0, 1.43, ROMA_FRAME.darkened(0.28), ROMA_BASE)
	kit_face(0.0)
	kit_night("office_rows")
	kit_ribbon(1.2, w - 1.2, _g + 25.25, 1.53, 1.75, ROMA_FRAME, ROMA_GLASS)


## Long sides have stacked wide strip windows between pale panels. Give the short returns their
## own smaller bay counts and keep the yard staircase distinct from the office rows.
func _roma_returns(body: PackedVector2Array) -> void:
	var counts: Array[int] = [0, 0, 0, 2, 0, 2, 0, 0, 5, 13, 0, 3, 0, 2, 3, 4, 3, 0, 15]
	for edge in range(1, body.size()):
		var w := _nowo_front(body, edge)
		if counts[edge] == 0:
			continue
		kit_ledge(0.08, w - 0.08, _g + 0.18, 0.82, ROMA_BASE, 0.13)
		var rhythm: Array[float] = []
		rhythm.resize(counts[edge])
		rhythm.fill(1.0)
		var bays := kit_rhythm(0.4, w - 0.4, rhythm)
		if edge == 14:
			bays.pop_back()
		var pane := minf(1.72, (w - 0.8) / counts[edge] * 0.37)
		var rows: Array = [_g + 2.2, _g + 6.0, _g + 9.65, _g + 13.3, _g + 16.95, _g + 20.6, _g + 24.25]
		kit_casements(bays, rows, 1.75, pane, ROMA_FRAME, ROMA_GLASS, Bars.NONE, false)
		kit_shade(0.08, w - 0.08, _g + 27.38, 0.37, ROMA_STONE, 0.05)
		if edge == 14:
			kit_stair_strip(w * 0.83, _g + 2.2, _g + 26.0, 0.49, ROMA_WHITE, ROMA_GLASS, 3.4, true)


## Narrow white penthouses, grey walkable decks, silver edge rails and the plant strip along
## the north roof are what the driving camera sees over the arch.
func _roma_terraces(upper: PackedVector2Array) -> void:
	for edge: int in [0, 1, 3, 5, 8, 9]:
		var w := _nowo_front(upper, edge)
		kit_ribbon(0.45, w - 0.45, _g + 29.34, 1.4, 2.4, ROMA_FRAME, ROMA_GLASS)
	kit_terrace_rail(upper, _g + 32.0, 1.0, Color("#9babb3"), ROMA_WHITE)
	_nowo_plan(ROMA_ORIGIN)
	var penthouse := _lrect(Rect2(5.0, 3.1, 31.9, 6.0))
	_prism(penthouse, _g + 32.0, _g + 34.75, ROMA_WHITE, ROMA_FELT, M_STONE, M_STONE)
	for edge: int in [0, 2]:
		var w := _nowo_front(penthouse, edge)
		kit_ribbon(0.6, w - 0.6, _g + 32.5, 1.05, 2.15, ROMA_FRAME, ROMA_GLASS)
	_nowo_plan(ROMA_ORIGIN)
	for u: float in [7.6, 10.2, 12.8, 27.8, 30.4, 33.0]:
		_kbox(u, u + 1.7, 5.0, 7.25, _g + 34.75, _g + 35.56, PAL_DARK_STEEL)
	_kbox(11.6, 18.4, 62.7, 68.7, _g + 32.0, _g + 34.1, ROMA_WHITE)


## The former Bank Rolny has a long stone body, three projecting bays on the street and
## different roof heights over the two wings, the portico and the rear stair block.
func _build_nowogrodzka_urzad(_site: Dictionary) -> void:
	var body := _nowo_ring(BANK_ORIGIN, BANK_PLAN)
	_g = _ground_under(body)
	_prism(body, _g - 0.9, _g + BANK_EAVE, BANK_STONE, BANK_GREEN.darkened(0.18), M_STONE, M_STONE)
	_collide(body)
	kit_cornice_ring(body, _g + BANK_EAVE - 0.52, BANK_TRIM, 0.52, 0.52)
	_bank_faces(body)
	_nowo_bank_portico(body)
	_bank_roof()


## The attic has smaller windows above the string course. The bank wings' rows line up
## over the rusticated base. Short faces and party returns keep their own bay counts.
func _bank_faces(body: PackedVector2Array) -> void:
	var counts: Array[int] = [6, 2, 5, 2, 8, 4, 2, 1, 7, 1, 0, 1, 7, 1, 2, 4, 2, 1]
	for edge in body.size():
		if counts[edge] == 0:
			continue
		var w := _nowo_front(body, edge)
		var street := edge >= 6 and edge <= 15
		kit_ledge(0.04, w - 0.04, _g + 0.2, 0.86, BANK_ACCENT, 0.16)
		kit_ledge(0.06, w - 0.06, _g + 5.45, 0.29, BANK_ACCENT, 0.18)
		kit_ledge(0.06, w - 0.06, _g + 17.68, 0.31, BANK_TRIM, 0.22)
		kit_shade(0.08, w - 0.08, _g + 21.57, 0.44, BANK_STONE, 0.05)
		var rhythm: Array[float] = []
		rhythm.resize(counts[edge])
		rhythm.fill(1.0)
		var bays := kit_rhythm(0.35, w - 0.35, rhythm)
		var pane := minf(0.73, (w - 0.7) / counts[edge] * 0.3)
		if street:
			for u: float in bays:
				kit_round_window(_w(u, 0.0), _a, _b, _g + 1.55, _g + 3.71, pane, BANK_ACCENT, PAL_GLASS_DARK, 0.17)
			kit_casements(bays, [_g + 6.23, _g + 10.1, _g + 13.93], 2.55, pane, BANK_FRAME,
					PAL_GLASS_DARK, Bars.CROSS, true, BANK_TRIM)
			for y: float in [1.2, 4.8, 5.14]:
				kit_ledge(0.08, w - 0.08, _g + y, 0.07, BANK_ACCENT, 0.045)
		else:
			kit_casements(bays, [_g + 2.1, _g + 6.23, _g + 10.1, _g + 13.93], 2.1, pane, BANK_FRAME,
					PAL_GLASS_DARK, Bars.MULLION, false)
		kit_casements(bays, [_g + 18.78], 1.47, pane * 0.86, BANK_FRAME, PAL_GLASS_DARK, Bars.MULLION, false)


## Three arched entries in the south projection carry tall windows, blocked stone piers and a
## heavy projecting entablature. The middle arch reads as a lit lobby after dark.
func _nowo_bank_portico(body: PackedVector2Array) -> void:
	var w := _nowo_front(body, 10)
	var bays := kit_rhythm(0.6, w - 0.6, [1, 1, 1])
	for u: float in bays:
		kit_round_window(_w(u, 0.0), _a, _b, _g + 0.32, _g + 5.5, 1.56, BANK_ACCENT,
				PAL_GLASS_DARK, 0.35)
		kit_casement(u, _g + 8.04, 5.15, 0.94, BANK_FRAME, PAL_GLASS_DARK, Bars.GRID, true, BANK_TRIM)
		kit_casement(u, _g + 16.82, 1.65, 0.81, BANK_FRAME, PAL_GLASS_DARK, Bars.CROSS)
	var centre := w * 0.5
	kit_night_pane(centre, _g + 0.41, _g + 5.48, 1.49, 0.13, Color("#9c7552"))
	var piers: Array[float] = [0.67, w * 0.345, w * 0.655, w - 0.67]
	kit_proud_lesenes(piers, _g + 0.02, _g + 16.4, 1.14, 0.27, BANK_STONE)
	for u: float in piers:
		for k in 17:
			kit_shade(u - 0.52, u + 0.52, _g + 0.75 + k * 0.91, 0.13, BANK_STONE, 0.305)
		kit_ledge(u - 0.75, u + 0.75, _g + 15.84, 0.64, BANK_TRIM, 0.47)
	kit_cornice(0.02, w - 0.02, _g + 19.45, BANK_TRIM, 0.89, 0.65)
	kit_pediment(centre, w * 0.5 - 0.12, _g + BANK_EAVE, 3.1, BANK_TRIM, BANK_GREEN, 0.6, BANK_ACCENT, 0.23)


## Sheet-metal hips over the wide wings, pointed street dormers and a pale rear stair block.
func _bank_roof() -> void:
	_nowo_plan(BANK_ORIGIN)
	var y := _g + BANK_EAVE
	_hip(12.85, 7.98, 12.85, 8.15, y, 7.4, BANK_GREEN)
	_hip(57.1, 7.98, 16.05, 8.15, y, 7.4, BANK_GREEN.lightened(0.025))
	_hip(33.35, 14.05, 7.6, 7.18, y, 3.65, BANK_GREEN)
	_hip(-2.88, 12.95, 3.75, 8.0, y, 2.35, BANK_GREEN.darkened(0.07))
	_hip(69.3, 18.35, 3.88, 2.5, y, 1.79, BANK_GREEN.darkened(0.05))
	var stair := _lrect(Rect2(26.28, -5.75, 13.72, 11.4))
	_prism(stair, y, y + 4.85, BANK_TRIM, BANK_GREEN, M_STONE, M_STONE)
	_hip(33.14, -0.05, 6.88, 5.75, y + 4.85, 2.5, BANK_GREEN)
	for edge: int in [0, 2]:
		var w := _nowo_front(stair, edge)
		kit_casements(kit_rhythm(0.4, w - 0.4, [1, 1, 1, 1, 1]), [y + 0.52, y + 2.71],
				1.47, 0.57, BANK_FRAME, PAL_GLASS_DARK, Bars.MULLION, false)
	_nowo_plan(BANK_ORIGIN)
	for u: float in [5.8, 10.4, 15.0, 19.6, 46.7, 51.8, 56.9, 62.0, 67.1]:
		for v: float in [2.55, 13.4]:
			var out := -NOWO_SOUTH if v < 8.0 else NOWO_SOUTH
			kit_peak_dormer(_w(u, v), out, y + 2.29, 1.64, 1.7, 0.92, BANK_GREEN, PAL_GLASS_DARK)
	for p: Vector2 in [Vector2(12.8, 8.02), Vector2(54.6, 8.02), Vector2(62.6, 8.02)]:
		_kbox(p.x - 0.34, p.x + 0.34, p.y - 0.34, p.y + 0.34, y + 7.1, y + 8.46, BANK_ACCENT)


## Four walls and four roof ranges enclose the district office court. The narrow low range
## inside the north wing belongs to the palace, and the court remains visible from above.
func _build_nowogrodzka_palac(_site: Dictionary) -> void:
	var outside := _nowo_ring(PALACE_ORIGIN, PALACE_PLAN)
	_nowo_plan(PALACE_ORIGIN)
	var court := _lrect(PALACE_COURT)
	_g = _ground_under(outside)
	_prism(outside, _g - 0.9, _g + PALACE_EAVE, PALACE_STONE, Color.TRANSPARENT, M_STONE)
	for i in court.size():
		var a := court[i]
		var b := court[(i + 1) % court.size()]
		_wall(a, b, _g - 0.5, _g + PALACE_EAVE, -_out(court, a, b), PALACE_STONE.darkened(0.05))
	_collide(outside)
	_collide(court)
	kit_cornice_ring(outside, _g + PALACE_EAVE - 0.5, PALACE_TRIM, 0.5, 0.33)
	_palace_street(outside)
	_palace_yard(court)
	_palace_roof()


## The short Nowogrodzka front has a stepped central pavilion. The long Poznańska front
## has the large gable over the arched gateway and wide tripartite base windows.
func _palace_street(outside: PackedVector2Array) -> void:
	var counts: Array[int] = [1, 1, 7, 1, 1, 14, 11, 14]
	for edge in outside.size():
		var w := _nowo_front(outside, edge, "public_dark")
		var rhythm: Array[float] = []
		rhythm.resize(counts[edge])
		rhythm.fill(1.0)
		if edge == 7:
			rhythm = [1.2, 1.2, 1.2, 1.0, 1.0, 1.0, -1.5, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0]
		var bays := kit_rhythm(0.62, w - 0.62, rhythm)
		var upper_bays := bays.duplicate()
		if edge == 7:
			upper_bays.append(w * 0.454)
		kit_ledge(0.025, w - 0.025, _g + 0.28, 0.71, PALACE_ACCENT, 0.12)
		kit_ledge(0.04, w - 0.04, _g + 4.19, 0.35, PALACE_ACCENT, 0.115)
		kit_ledge(0.04, w - 0.04, _g + 8.48, 0.17, PALACE_TRIM, 0.10)
		kit_shade(0.06, w - 0.06, _g + 12.56, 0.34, PALACE_STONE, 0.05)
		kit_casements(upper_bays, [_g + 5.24], 2.6, 0.63, PALACE_FRAME, PAL_GLASS_DARK,
				Bars.CROSS, true, PALACE_TRIM)
		kit_casements(upper_bays, [_g + 9.34], 1.95, 0.57, PALACE_FRAME, PAL_GLASS_DARK, Bars.CROSS)
		for i in bays.size():
			var u: float = bays[i]
			var wide := edge == 7 and i < 3
			var hw := 1.03 if wide else 0.64
			if edge == 2 and i == 3:
				kit_round_window(_w(u, 0.0), _a, _b, _g + 0.38, _g + 2.65, 0.99, PALACE_TRIM)
				kit_night_pane(u, _g + 0.43, _g + 2.64, 0.95, 0.16, Color("#947455"))
			else:
				kit_round_window(_w(u, 0.0), _a, _b, _g + 1.23, _g + 2.83, hw, PALACE_TRIM, PAL_GLASS_DARK, 0.13)
		if edge == 2:
			kit_pediment(w * 0.5, 5.3, _g + PALACE_EAVE, 1.55, PALACE_TRIM, PALACE_ZINC, 0.36,
					PALACE_STONE, 0.16)
		if edge == 7:
			kit_gateway(w * 0.454, _g + 0.2, 2.78, 1.49, PALACE_ACCENT)
			kit_pediment(w * 0.454, 5.1, _g + PALACE_EAVE, 2.55, PALACE_TRIM, PALACE_ZINC, 0.47,
					PALACE_STONE, 0.18)


## Inside the closed court the walls are plain. One service range takes the north edge and
## the court stair's glazing stays visible when the offices have gone dark.
func _palace_yard(court: PackedVector2Array) -> void:
	for edge in court.size():
		var a := court[edge]
		var b := court[(edge + 1) % court.size()]
		var w := kit_front_out(a, b, -_out(court, a, b))
		kit_night("public_dark")
		var bays := _spread(0.6, w - 0.6, 7 if edge % 2 == 0 else 6)
		var rows: Array[float] = [_g + 5.15, _g + 9.15]
		if edge != 0:
			rows.push_front(_g + 1.34)
		if edge == 1:
			var stair := float(bays.pop_front())
			kit_stair_strip(stair, _g + 4.19, _g + 11.3, 0.45, PALACE_FRAME, PAL_GLASS_DARK, 3.35, true)
		kit_panes(bays, rows, 1.1, 1.68, PAL_GLASS_DARK)
	_nowo_plan(PALACE_ORIGIN)
	var service := _lrect(Rect2(PALACE_COURT.position, Vector2(PALACE_COURT.size.x, 4.6)))
	_prism(service, _g - 0.18, _g + 4.19, PALACE_STONE.darkened(0.09), PALACE_ZINC.darkened(0.12), M_STONE, M_STONE)
	_collide(service)
	var w := kit_front_out(_w(6.8, 15.5), _w(27.85, 15.5), NOWO_SOUTH)
	kit_night("public_dark")
	kit_panes(_spread(0.5, w - 0.5, 7), [_g + 1.34], 0.93, 1.58, PAL_GLASS_DARK)


## Outer and inner eaves share one ridge loop, giving diagonal hips at the four outside
## corners and valleys on the court side. The rooflights follow the actual roof slopes.
func _palace_roof() -> void:
	_nowo_plan(PALACE_ORIGIN)
	var street: Array[Vector2] = [Vector2.ZERO, Vector2(35.35, 0), Vector2(35.35, 45.35), Vector2(0, 45.35)]
	var ridge: Array[Vector2] = [Vector2(3.47, 4.65), Vector2(31.55, 4.65), Vector2(31.55, 38.2), Vector2(3.47, 38.2)]
	var nw := PALACE_COURT.position
	var se := PALACE_COURT.end
	var inner: Array[Vector2] = [nw, Vector2(se.x, nw.y), se, Vector2(nw.x, se.y)]
	for i in 4:
		var j := (i + 1) % 4
		_palace_pitch(street[i], street[j], ridge[i], ridge[j], PALACE_ZINC, 1.62)
		_palace_pitch(inner[i], inner[j], ridge[i], ridge[j], PALACE_ZINC.lightened(0.035), 1.65)
	_hip(17.7, -1.90, 11.5, 1.9, _g + PALACE_EAVE, 1.54, PALACE_ZINC.darkened(0.055))
	for u: float in [7.8, 12.6, 17.4, 22.2, 27.0]:
		kit_pitch_rooflight(Vector3(u, _g + PALACE_EAVE + 2.44, 7.38), Vector2(1.5, 1.17),
				Vector2(0, -0.696), PAL_ALUMINIUM, PAL_GLASS_STEEL)
	for u: float in [8.6, 14.2, 20.1, 25.7]:
		kit_pitch_rooflight(Vector3(u, _g + PALACE_EAVE + 1.96, 34.38), Vector2(1.43, 1.62),
				Vector2(0, 0.626), PAL_ALUMINIUM, PAL_GLASS_STEEL.darkened(0.16))
	for p: Vector2 in [Vector2(4.3, 9.8), Vector2(30.8, 13.9), Vector2(9.0, 37.4), Vector2(26.7, 37.4)]:
		_kbox(p.x - 0.34, p.x + 0.34, p.y - 0.29, p.y + 0.29, _g + 16.4, _g + 18.23, PALACE_ACCENT)


## Shared kit pitches take local 3D points; both eave and ridge use the same surveyed plan.
func _palace_pitch(a: Vector2, b: Vector2, c: Vector2, d: Vector2, roof: Color, seam: float) -> void:
	var low := _g + PALACE_EAVE
	var high := _g + PALACE_RIDGE
	kit_seamed_pitch(Vector3(a.x, low, a.y), Vector3(b.x, low, b.y),
			Vector3(c.x, high, c.y), Vector3(d.x, high, d.y), roof, seam)
