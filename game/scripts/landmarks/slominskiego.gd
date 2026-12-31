extends "res://scripts/landmarks/shared.gd"
## Słomińskiego 17 and 19, on the south side of the avenue. See the two site specs for
## the laser roof levels, orbit views and bay counts. Plans use metres along and across the avenue.

const SLO_ALONG := Vector2(0.8511, -0.525)
const SLO_ACROSS := Vector2(0.525, 0.8511)
const SLO_TOWER := Vector2(-2477.0, -2422.0)
const SLO_BLOCK := Vector2(-2542.0, -2404.0)
const SLO_CREAM := Color("#e4dbca")
const SLO_WHITE := Color("#eeebe0")
const SLO_BASE := Color("#a89e8d")
const SLO_FRAME := Color("#7f8686")
const SLO_WINDOW := Color("#434f58")
const SLO_BLUE := Color("#738b9a")
const SLO_TOWER_ROOF := Color("#565958")
const SLO_GRAVEL := Color("#9c9386")
const SLO_DECK := Color("#9b7860")
const SLO_RAIL := Color("#825c51")
const SLO_FASCIA := Color("#944140")
const SLO_LOBBY := Color("#89857d")
const SLO_CLEAR := Color(0, 0, 0, 0)

# The wall planes step in above the balcony strips and the lower rounded shoulder.
# In the north the drum's three upper residential rows project above the glazed section.
const SLO_TOWER_FOOT := [
	[-19.0, -6.0], [-6.3, -6.0], [-6.3, -12.8], [-1.5, -14.3],
	[3.4, -13.9], [10.0, -13.1], [12.7, -12.0], [14.0, -8.0],
	[14.0, -1.5], [10.1, -1.5], [10.1, 9.8], [5.5, 9.8],
	[-6.4, 14.3], [-16.8, 16.9], [-20.5, 15.1], [-21.7, 10.0], [-21.4, 5.6], [-19.0, 2.7],
]
const SLO_TOWER_ARC := [
	[-8.0, -14.8], [-5.7, -15.55], [-3.25, -15.98], [-0.7, -16.0], [1.85, -15.65], [4.25, -14.88],
]
const SLO_TOWER_LOW := [
	[-20.5, -7.45], [-5.8, -7.45], [-8.0, -14.8], [-5.7, -15.55], [-3.25, -15.98],
	[-0.7, -16.0], [1.85, -15.65], [4.25, -14.88], [4.4, -14.3],
	[9.75, -14.3], [10.7, -16.1], [13.3, -17.6], [15.6, -16.3], [17.0, -14.2],
	[17.0, -1.25], [14.8, 0.8], [11.35, 0.8], [11.2, 11.05], [5.8, 11.05],
	[-5.5, 15.75], [-5.5, 18.3], [-15.0, 18.3], [-20.9, 17.1], [-22.6, 15.2],
	[-23.7, 11.8], [-24.0, 8.2], [-23.4, 5.0], [-22.3, 2.5], [-20.5, 2.5],
]
const SLO_TOWER_SHOULDER := [
	[-20.5, -7.45], [-5.8, -7.45], [-8.0, -14.8], [-5.7, -15.55], [-3.25, -15.98],
	[-0.7, -16.0], [1.85, -15.65], [4.25, -14.88], [4.4, -14.3],
	[9.75, -14.3], [10.7, -16.1], [13.3, -17.6], [15.6, -16.3], [17.0, -14.2],
	[17.0, -1.25], [14.8, 0.8], [11.35, 0.8], [11.2, 11.05], [5.8, 11.05],
	[-5.5, 13.4], [-20.5, 13.4],
]
const SLO_TOWER_MIDDLE := [
	[-20.5, -7.45], [-5.8, -7.45], [-5.8, -14.4], [-1.6, -14.45],
	[4.4, -14.3], [11.4, -14.3], [13.3, -15.8], [15.1, -14.5],
	[15.1, 0.8], [11.35, 0.8], [11.2, 11.05], [5.8, 11.05],
	[-5.5, 10.85], [-20.5, 10.85],
]
const SLO_TOWER_TERRACE := [
	[-20.5, -7.45], [-5.8, -7.45], [-5.8, -14.4], [-1.6, -14.45],
	[4.4, -14.3], [11.4, -14.3], [13.2, -15.2], [14.65, -13.75], [14.65, -1.25],
	[13.6, 0.8], [11.35, 0.8], [11.2, 11.05], [5.8, 11.05], [-5.5, 10.85],
	[-13.3, 10.85], [-13.3, 2.7], [-20.5, 2.7],
]
const SLO_TOWER_TOP := [
	[-13.3, -5.5], [-5.8, -5.5], [-1.6, -5.5], [-1.6, -15.6],
	[1.7, -15.6], [4.4, -14.3], [11.4, -14.3], [11.35, 0.8],
	[10.7, 5.45], [5.2, 5.45], [5.2, 10.95], [-5.5, 10.85], [-13.3, 10.85],
]

# North bows at u -12 and +11. Two upper terraces occupy the tops of the bows.
# Clockwise on the map from the north-west corner, with the rounded prow at the east end.
const SLO_BLOCK_HIGH := [
	[-36.9, -5.45], [-27.2, -5.45], [-27.2, -6.15], [-19.1, -6.15],
	[-19.1, -5.25], [-4.4, -5.25], [-4.4, -6.3], [3.7, -6.3],
	[3.7, -5.25], [18.05, -5.25], [18.05, -6.5], [26.1, -6.5],
	[26.1, -5.8], [33.0, -5.8], [34.8, -5.1], [35.55, -3.1],
	[35.55, 1.7], [35.0, 4.4], [33.9, 5.75], [32.1, 6.55],
	[26.1, 6.55], [26.1, 7.55], [18.3, 7.55], [18.3, 6.0],
	[13.9, 6.0], [12.4, 7.3], [9.5, 7.3], [8.3, 6.0], [3.9, 6.0],
	[3.9, 7.65], [-4.3, 7.65], [-4.3, 6.2], [-8.5, 6.2],
	[-10.0, 7.6], [-13.2, 7.6], [-14.7, 6.2], [-19.0, 6.2],
	[-19.0, 8.3], [-27.0, 8.3], [-27.0, 7.1], [-30.0, 7.1],
	[-31.65, 8.05], [-34.1, 8.05], [-35.65, 7.35], [-36.45, 7.35], [-35.3, 0.65], [-36.9, -3.25],
]
const SLO_BLOCK_WEST_BOW := [[-19.1, -5.25], [-15.9, -6.5], [-11.8, -6.98], [-7.0, -6.65], [-4.4, -5.25]]
const SLO_BLOCK_EAST_BOW := [[3.7, -5.25], [7.3, -6.95], [11.1, -7.25], [15.0, -7.05], [18.05, -5.25]]
const SLO_BLOCK_FOOT := [
	[-32.4, -4.75], [-27.2, -4.75], [-27.2, -6.0], [-19.1, -6.0],
	[-19.1, -4.75], [-13.5, -4.75], [-11.7, -3.05], [-9.9, -4.75],
	[-4.4, -4.75], [-4.4, -6.15], [3.7, -6.15], [3.7, -4.85],
	[9.3, -4.85], [10.9, -3.25], [12.5, -4.85], [18.05, -4.85],
	[18.05, -6.35], [26.1, -6.35], [26.1, -4.8], [32.2, -4.8],
	[32.45, 4.0], [30.6, 6.05], [18.3, 6.05], [18.3, 5.8],
	[12.7, 4.65], [9.4, 4.65], [8.3, 5.8], [3.9, 5.8],
	[3.9, 7.0], [-4.3, 7.0], [-4.3, 5.95], [-8.5, 5.95], [-10.0, 4.95],
	[-13.2, 4.95], [-14.7, 6.0], [-19.0, 6.0], [-19.0, 8.0], [-27.0, 8.0],
	[-27.0, 6.15], [-32.0, 6.15], [-32.65, 3.4], [-32.9, 0.1],
]


func _find_slominskiego() -> void:
	_find_slo_site("slominskiego19", Rect2(-2497.0, -2442.0, 32.0, 47.0), SLO_TOWER, SLO_TOWER_LOW)
	_find_slo_site("slominskiego17", Rect2(-2546.0, -2406.0, 6.0, 6.0), SLO_BLOCK, SLO_BLOCK_HIGH)


## The sites' mapped parts, plus small zones where a bent outline's vertex mean or bounding-box
## centre falls outside the outline. The runtime and prebuilt paths both supply these parts.
func _find_slo_site(key: String, search: Rect2, origin: Vector2, upper: Array) -> void:
	var zones: Array[PackedVector2Array] = []
	var scan := search.grow(48.0)
	for building: Dictionary in data.get("buildings", []):
		var points: Array = building["p"]
		if points.size() < 6 or not scan.has_point(Vector2(points[0], points[1])):
			continue
		var ring := _pts(points)
		var centre := _centre(ring)
		if not search.has_point(centre):
			continue
		zones.append(ring)
		for middle: Vector2 in [centre, _box_of([ring]).get_center()]:
			if not Geometry2D.is_point_in_polygon(middle, ring):
				zones.append(_square(middle, 0.6))
	if zones.is_empty():
		return
	_add_site(key, zones)
	_slo_frame(origin)
	sites[-1]["pick_rings"] = [_lpoly(upper)] as Array[PackedVector2Array]


func _slo_frame(origin: Vector2) -> void:
	_o = origin
	_a = SLO_ALONG
	_b = SLO_ACROSS
	kit_face(0.0)


## One storey group per setback. Terraces remain as exposed patches of the lower group's cap.
func _slo_tower_mass() -> void:
	_slo_frame(SLO_TOWER)
	var foot := _lpoly(SLO_TOWER_FOOT)
	var low := _lpoly(SLO_TOWER_LOW)
	_g = _ground_under(foot)
	_prism(foot, _g - 1.0, _g + 6.75, SLO_BASE, SLO_CLEAR, M_STONE)
	_collide(foot)
	_mode = M_STONE
	_soffit(low, _g + 6.75, SLO_BASE.darkened(0.24))
	_prism(low, _g + 6.75, _g + 36.8, SLO_CREAM, SLO_DECK, M_STONE, M_STONE)
	_prism(_lpoly(SLO_TOWER_SHOULDER), _g + 36.8, _g + 40.6, SLO_CREAM, SLO_DECK, M_STONE, M_STONE)
	_prism(_lpoly(SLO_TOWER_MIDDLE), _g + 40.6, _g + 44.0, SLO_CREAM, SLO_DECK, M_STONE, M_STONE)
	_prism(_lpoly(SLO_TOWER_TERRACE), _g + 44.0, _g + 49.0, SLO_CREAM, SLO_DECK, M_STONE, M_STONE)
	var top := _lpoly(SLO_TOWER_TOP)
	_prism(top, _g + 49.0, _g + 55.65, SLO_CREAM, SLO_TOWER_ROOF, M_STONE, M_STONE)
	kit_ledge_ring(top, _g + 55.6, 0.4, SLO_WHITE, 0.26)
	var lantern := _lrect(Rect2(-5.85, -5.3, 11.45, 10.8))
	_prism(lantern, _g + 55.65, _g + 62.85, SLO_WHITE, SLO_TOWER_ROOF, M_STONE, M_STONE)
	kit_ledge_ring(lantern, _g + 62.55, 0.3, SLO_WHITE, 0.18)


func _slo_block_mass() -> void:
	_slo_frame(SLO_BLOCK)
	var foot := _lpoly(SLO_BLOCK_FOOT)
	var high := _lpoly(SLO_BLOCK_HIGH)
	_g = _ground_under(foot)
	_prism(foot, _g - 1.0, _g + 6.75, SLO_BASE, SLO_CLEAR, M_STONE)
	_collide(foot)
	_mode = M_STONE
	_soffit(high, _g + 6.75, SLO_BASE.darkened(0.24))
	_prism(high, _g + 6.75, _g + 30.68, SLO_CREAM, SLO_CLEAR, M_STONE)
	var eave := _ring_out(high, 0.42)
	for i in range(12, 21):
		var along := (high[i] - SLO_BLOCK).dot(SLO_ALONG)
		eave[i] += SLO_ALONG * clampf((along - 26.1) * 0.11, 0.0, 1.05)
	_soffit(eave, _g + 30.61, SLO_BASE)
	_prism(eave, _g + 30.61, _g + 31.0, SLO_WHITE, SLO_GRAVEL, M_STONE, M_STONE)
	for plan: Array in [SLO_BLOCK_WEST_BOW, SLO_BLOCK_EAST_BOW]:
		var bow := _lpoly(plan)
		_soffit(bow, _g + 6.75, SLO_BASE.darkened(0.24))
		_prism(bow, _g + 6.75, _g + 24.7, SLO_CREAM, SLO_GRAVEL, M_STONE, M_STONE)


func _build_slominskiego19(_site: Dictionary) -> void:
	kit_night("flats_warm")
	_slo_tower_mass()
	_slo_tower_fronts(SLO_TOWER_LOW, [8.05, 11.0, 13.95, 16.9, 19.85, 22.8, 25.75, 28.7, 31.65, 34.6], true)
	_slo_tower_fronts(SLO_TOWER_SHOULDER, [37.65])
	_slo_tower_fronts(SLO_TOWER_MIDDLE, [41.6])
	_slo_tower_fronts(SLO_TOWER_TERRACE, [44.9, 47.35])
	_slo_tower_fronts(SLO_TOWER_TOP, [50.0, 52.8])
	_slo_tower_roofs()
	_slo_tower_ground()


func _build_slominskiego17(_site: Dictionary) -> void:
	kit_night("flats_warm")
	_slo_block_mass()
	_slo_block_fronts()
	_slo_block_roof()
	_slo_block_ground()


## Convert the photographed sill levels to the current house's datum.
func _slo_levels(sills: Array) -> Array:
	var rows: Array = []
	for y: float in sills:
		rows.append(_g + y)
	return rows


## A face begins at the end that points the kit out of this plan.
func _slo_face(ring: PackedVector2Array, edge: int) -> float:
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	return kit_front_out(a, b, _out(ring, a, b))


## The tower's repeated square windows share column axes between the different roof levels.
## A few front edges carry the glazed corner, office glass or projecting balconies.
func _slo_tower_fronts(plan: Array, sills: Array, lower := false) -> void:
	_slo_frame(SLO_TOWER)
	var ring := _lpoly(plan)
	var rows := _slo_levels(sills)
	for i in ring.size():
		var width := _slo_face(ring, i)
		if width < 1.55:
			continue
		kit_night("flats_warm")
		kit_flat(6.0, true)
		if lower and i in [2, 3, 4, 5, 6]:
			_slo_drum_face(width)
		elif lower and i in [10, 11, 12, 14]:
			kit_casements([width * 0.5], rows, 1.5, width * 0.34, SLO_FRAME, SLO_BLUE, Bars.NONE, false)
		elif lower and i == 13:
			_slo_tower_east(width)
		elif lower and i == 16:
			kit_panes([width * 0.2, width * 0.8], rows, 1.35, 1.48, SLO_WINDOW, 0.06)
			kit_night("office_rows")
			kit_curtain(width * 0.32, width * 0.68, _g + 8.0, _g + 31.5, 1.4, 2.95,
					SLO_BLUE, SLO_BLUE.darkened(0.14), SLO_FRAME)
			kit_night("flats_warm")
			kit_panes([width * 0.5], [_g + 34.6], 1.5, 1.48, SLO_WINDOW, 0.06)
		elif lower and i in [18, 23, 24, 25, 26]:
			kit_panes([width * 0.5], rows, minf(width * 0.6, 1.78), 1.72, SLO_WINDOW, 0.06)
			for k in range(1, rows.size() - 1):
				kit_balcony_run(width * 0.20, width * 0.80, rows[k] - 0.23, Rail.GLASS,
						SLO_FRAME, SLO_WHITE, 0.9)
		else:
			var columns := _slo_tower_axes(width)
			var stair := lower and i in [0, 19]
			if stair:
				columns = columns.filter(func(u: float) -> bool: return absf(u - width * 0.91) > 1.1)
			kit_panes(columns, rows, minf(width * 0.58, 1.42), 1.46, SLO_WINDOW, 0.06)
			if stair:
				kit_stair_strip(width * 0.91, _g + 7.45, _g + 35.95, 0.29,
						SLO_FRAME, SLO_WINDOW, 2.95)


func _slo_tower_axes(width: float) -> Array:
	var along := SLO_ALONG if absf(_a.dot(SLO_ALONG)) > 0.75 else SLO_ACROSS
	var start := (_o - SLO_TOWER).dot(along)
	var direction := _a.dot(along)
	var columns: Array = []
	for k in range(-10, 10):
		var at := (2.77 * k + 0.5 - start) / direction
		if at > 0.84 and at < width - 0.84:
			columns.append(at)
	if columns.is_empty():
		columns.append(width * 0.5)
	return columns


## The drum has five broad panes with smaller sashes and transoms, between taller stone piers.
func _slo_drum_face(width: float) -> void:
	kit_night("office_rows")
	kit_curtain(0.065, width - 0.065, _g + 8.7, _g + 28.55, width * 0.54, 2.84,
			SLO_BLUE, SLO_BLUE.darkened(0.12), SLO_FRAME)
	kit_night("flats_warm")
	kit_casements([width * 0.5], _slo_levels([29.7, 33.0]), 1.75, width * 0.35,
			SLO_FRAME, SLO_WINDOW, Bars.MULLION, false)


## The east return has a tall rectangular field of glass below two continuous balcony bands.
func _slo_tower_east(width: float) -> void:
	kit_night("office_rows")
	kit_curtain(1.4, width - 1.15, _g + 9.0, _g + 24.2, 2.15, 3.03,
			SLO_BLUE.darkened(0.12), SLO_BLUE.darkened(0.26), SLO_FRAME)
	kit_night("flats_warm")
	for y: float in _slo_levels([25.35, 28.25]):
		kit_ribbon(0.75, width - 0.7, y + 0.38, 1.6, 2.3, SLO_FRAME, SLO_WINDOW)
		kit_balcony_run(0.65, width - 0.65, y, Rail.SOLID, SLO_WHITE, SLO_WHITE, 1.0)
	kit_panes(kit_rhythm(0.5, width - 0.5, [1, 1, 1, 1]), _slo_levels([31.6, 34.55]),
			1.5, 1.45, SLO_WINDOW, 0.06)


func _slo_tower_roofs() -> void:
	_slo_frame(SLO_TOWER)
	var lantern := _lrect(Rect2(-5.85, -5.3, 11.45, 10.8))
	kit_pergola(Rect2(-5.65, -5.1, 11.05, 10.4), _g + 62.85, 1.15, SLO_WHITE)
	var conservatory := _lrect(Rect2(-20.05, -0.8, 6.5, 2.85))
	_prism(conservatory, _g + 48.95, _g + 50.2, SLO_FRAME, SLO_CLEAR, M_STONE)
	kit_glazed_barrel(Rect2(-20.05, -0.8, 6.5, 2.85), _g + 50.2, 0.75, SLO_BLUE, SLO_WHITE)
	kit_pergola(Rect2(-19.7, 11.12, 9.2, 1.95), _g + 40.6, 1.75, SLO_WHITE, 4)
	kit_pergola(Rect2(-11.9, 11.4, 5.2, 2.65), _g + 36.8, 1.65, SLO_DECK.lightened(0.14), 3)
	kit_terrace_rail(_lpoly(SLO_TOWER_LOW), _g + 36.8, 0.9, SLO_FRAME, SLO_WHITE, 0.16, [20, 21, 22, 23, 24, 25, 26])
	kit_terrace_rail(_lpoly(SLO_TOWER_SHOULDER), _g + 40.6, 0.9, SLO_FRAME, SLO_WHITE, 0.16, [19])
	kit_terrace_rail(_lpoly(SLO_TOWER_TERRACE), _g + 49.0, 0.92, SLO_FRAME, SLO_WHITE, 0.16, [0, 15, 16])
	for row: Array in [[-11.0, 8.9, 55.65], [-7.5, 2.2, 55.65], [8.1, 2.0, 55.65],
			[8.5, -10.7, 55.65], [-0.5, 0.15, 62.85]]:
		kit_chimney(row[0], row[1], _g + row[2], 0.55, SLO_WHITE, 0.7)
	# A shallow pale ring at the head of the blue glass, following the same convex plan.
	var arc := _lpoly(SLO_TOWER_ARC)
	kit_ring_spandrels(arc, _w(-2.3, 1.0), _g + 28.52, _g + 29.05, 1, 0.53, SLO_WHITE, 0.37)
	for i in lantern.size():
		var width := _slo_face(lantern, i)
		kit_night("glass_lantern")
		kit_curtain(0.36, width - 0.36, _g + 57.1, _g + 62.45, 1.35, 2.67,
				SLO_BLUE, SLO_WHITE, SLO_WHITE)
	for i in conservatory.size():
		var width := _slo_face(conservatory, i)
		kit_night("flats_warm")
		kit_ribbon(0.09, width - 0.09, _g + 49.04, 1.06, 1.12, SLO_FRAME, SLO_BLUE)


## Square freestanding piers carry the overhangs, with collision against each physical pier.
func _slo_piers(origin: Vector2, centres: Array, width: float, depth: float) -> void:
	_slo_frame(origin)
	for at: Array in centres:
		var pier := _rect(at[0], at[1], width * 0.5, depth * 0.5)
		_prism(pier, _g - 1.0, _g + 6.75, SLO_BASE.lightened(0.11), SLO_CLEAR, M_STONE)
		_collide(pier)


func _slo_tower_ground() -> void:
	_slo_piers(SLO_TOWER, [[-18.8, -6.85], [-14.65, -6.85], [-10.35, -6.85],
			[-6.35, -12.0], [-3.7, -14.85], [-0.8, -15.05], [2.15, -14.65], [6.6, -13.7],
			[11.05, -14.75], [13.0, -15.85], [15.3, -14.5], [15.85, -10.3], [15.85, -5.5],
			[-22.6, 8.15], [-21.85, 12.55], [-18.75, 16.45]], 1.0, 0.95)
	var foot := _lpoly(SLO_TOWER_FOOT)
	for i in [0, 2, 3, 4, 6, 7, 9, 12, 14]:
		var w := _slo_face(foot, i)
		if i in [0, 12]:
			kit_use(Use.RETAIL)
			kit_shop_band(0.28, w - 0.28, _g + 0.5, _g + 3.45, 2.7, SLO_BLUE)
		else:
			kit_use(Use.LOBBY)
			kit_lobby(0.28, w - 0.28, 3.6, SLO_LOBBY, true)
		kit_night("office_rows")
		kit_casements(kit_rhythm(0.22, w - 0.22, [1, 1]), [_g + 4.33],
				1.67, minf(0.73, w * 0.15), SLO_FRAME, SLO_BLUE, Bars.NONE, false)
		kit_ledge(0.03, w - 0.03, _g + 3.8, 0.25, SLO_BASE, 0.21)
	var shop := _slo_face(foot, 0)
	kit_face(0.03)
	kit_letters("LOKALE", shop * 0.55, _g + 3.45, 0.28, SLO_WHITE, M_LAMP)
	# Warmer circular lamps facing the avenue. The panels sit on the stone piers.
	_slo_frame(SLO_TOWER)
	for at: Array in [[-3.7, -14.85], [-0.8, -15.05], [2.15, -14.65], [6.6, -13.7],
			[11.05, -14.75], [13.0, -15.85], [15.3, -14.5]]:
		var a := _w(at[0] + 0.50, at[1] - 0.475)
		var b := _w(at[0] - 0.50, at[1] - 0.475)
		kit_front(a, b)
		kit_round_sconce(0.50, _g + 2.5, 0.18, SLO_FRAME.darkened(0.4), Color("#e4b880"))
		_slo_frame(SLO_TOWER)
	kit_night("flats_warm")


## The long block's avenue fronts switch between paired and single casements in groups.
## The inner two bows finish at the sixth apartment row and leave roof terraces above.
func _slo_block_fronts() -> void:
	_slo_frame(SLO_BLOCK)
	var high := _lpoly(SLO_BLOCK_HIGH)
	var bows: Array[PackedVector2Array] = [_lpoly(SLO_BLOCK_WEST_BOW), _lpoly(SLO_BLOCK_EAST_BOW)]
	var rows := _slo_levels([7.75, 10.65, 13.55, 16.45, 19.35, 22.25, 25.0, 27.9])
	var top_rows := rows.slice(6)
	for i in high.size():
		var w := _slo_face(high, i)
		kit_flat(6.0, true)
		if i in [4, 8]:
			_slo_block_bays(w, [2, 1, 1, 2], top_rows)
			kit_shade(0.08, w - 0.08, _g + 30.4, 0.38, SLO_CREAM)
		elif i in [0, 2, 6, 10, 12]:
			_slo_block_bays(w, [1, 2, 1], rows)
			kit_shade(0.08, w - 0.08, _g + 30.45, 0.38, SLO_CREAM)
		elif i in [13, 14, 15, 16, 17, 18, 19]:
			_slo_block_prow(w, i, rows)
		elif i == 45:
			kit_stair_strip(w * 0.45, _g + 7.75, _g + 28.9, 0.55, SLO_FRAME, SLO_BLUE, 2.85)
		elif i >= 20 and w > 1.75:
			_slo_block_yard(w, i, rows)
	for bow in bows:
		for i in bow.size() - 1:
			var w := _slo_face(bow, i)
			kit_flat(6.0, true)
			_slo_block_bays(w, [1, 2] if i in [1, 2] else [1], rows.slice(0, 6))
		kit_terrace_rail(bow, _g + 24.7, 0.92, SLO_FRAME.lightened(0.14), SLO_WHITE, 0.12, [0, 1, 2, 3])


func _slo_block_bays(width: float, rhythm: Array, rows: Array) -> void:
	var bays := kit_rhythm(0.20, width - 0.20, rhythm)
	for i in bays.size():
		var half := minf(width * 0.22, 1.02 if rhythm[i] == 2 else 0.63)
		kit_casements([bays[i]], rows, 1.47, half, SLO_FRAME, SLO_WINDOW,
				Bars.MULLION if rhythm[i] == 2 else Bars.NONE, false)


func _slo_block_prow(width: float, edge: int, rows: Array) -> void:
	if edge == 15:
		kit_stair_strip(width * 0.5, _g + 7.75, _g + 28.9, 0.58, SLO_FRAME, SLO_BLUE, 2.85)
	elif edge in [13, 16, 19]:
		_slo_block_bays(width, [2, 1] if width > 4.0 else [2], rows)
	else:
		kit_ribbon(0.15, width - 0.15, rows[0], 1.5, width, SLO_FRAME, SLO_BLUE)
		kit_casements([width * 0.5], rows.slice(1), 1.42, width * 0.29, SLO_FRAME, SLO_BLUE, Bars.NONE, false)


func _slo_block_yard(width: float, edge: int, rows: Array) -> void:
	if edge in [24, 25, 26, 32, 33, 34, 40, 41, 42]:
		for y: float in rows:
			kit_ribbon(0.14, width - 0.14, y - 0.19, 1.79, 1.35, SLO_FRAME, SLO_BLUE)
		return
	if edge in [19, 22, 27, 29, 31, 35, 37]:
		var cols := kit_rhythm(0.1, width - 0.1, [1, 2, 1] if width > 6.5 else [1, 1])
		kit_panes(cols, rows, 1.22, 1.43, SLO_WINDOW, 0.06)
		for y: float in rows:
			kit_balcony_run(width * 0.14, width * 0.41, y - 0.32, Rail.SOLID, SLO_RAIL, SLO_WHITE, 0.84)
		return
	var bays := kit_rhythm(0.12, width - 0.12, [2, 1] if width > 4.8 else [1])
	kit_panes(bays, rows, minf(width * 0.48, 1.35), 1.44, SLO_WINDOW, 0.06)


func _slo_block_roof() -> void:
	_slo_frame(SLO_BLOCK)
	for at: Array in [[-31.1, 1.3], [-28.4, 3.4], [-24.8, -3.5], [-21.1, 1.4],
			[-14.6, -2.0], [-9.3, -1.2], [-3.25, 1.65], [1.9, -3.2],
			[8.4, -1.9], [13.4, -2.3], [20.2, 1.0], [29.0, -1.0]]:
		var scale := _hash01(at[0], at[1])
		kit_chimney(at[0], at[1], _g + 31.0, 0.52 + 0.36 * scale, SLO_WHITE, 0.7 + 0.48 * scale)
	for span: Vector2 in [Vector2(-17.5, -6.0), Vector2(5.7, 16.5)]:
		_prism(_lrect(Rect2(span.x, 3.25, span.y - span.x, 1.8)), _g + 31.0, _g + 31.5,
				SLO_WHITE, SLO_TOWER_ROOF, M_STONE, M_STONE)


func _slo_block_ground() -> void:
	_slo_piers(SLO_BLOCK, [[33.18, -4.4], [34.55, -1.55], [34.6, 1.75], [33.8, 4.42],
			[31.35, 5.75], [28.2, 5.72], [-34.8, -4.35], [-34.3, -0.85],
			[-34.35, 3.85], [-35.0, 6.5]], 1.0, 1.08)
	var foot := _lpoly(SLO_BLOCK_FOOT)
	for i in foot.size():
		var w := _slo_face(foot, i)
		if w < 2.4:
			continue
		kit_use(Use.RETAIL)
		kit_shop_band(0.13, w - 0.13, _g + 0.55, _g + 3.16, 2.65, SLO_BLUE.darkened(0.2))
		kit_ledge(0.03, w - 0.03, _g + 3.24, 0.32, SLO_BASE, 0.16)
		kit_use(Use.OFFICE)
		kit_casements(kit_rhythm(0.12, w - 0.12, [1, 1] if w > 5.0 else [1]),
				[_g + 4.25], 1.52, 0.69, SLO_FRAME, SLO_BLUE, Bars.MULLION, false)
	var w := _slo_face(foot, 19)
	kit_ledge(0.42, w - 0.36, _g + 3.28, 0.62, SLO_FASCIA, 0.24)
	kit_face(0.27)
	kit_letters("SKLEP", w * 0.48, _g + 3.39, 0.36, SLO_WHITE, M_LAMP)
	kit_face(0.0)
	kit_use(Use.LOBBY)
	w = _slo_face(foot, 28)
	kit_lobby(w * 0.35, w * 0.65, 3.05, SLO_LOBBY, true)
	kit_night("flats_warm")
