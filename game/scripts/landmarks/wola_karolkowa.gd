extends "res://scripts/landmarks/shared.gd"
## Quiet houses around Grzybowska and Hrubieszowska. Massing and facade evidence is in their site specs.

const WK_SITES := [
	["wk_grzybowska85", Vector2(-3062, 172), &"_build_wk_grzybowska85"],
	["wk_grzybowska85a", Vector2(-3047, 217), &"_build_wk_grzybowska85a"],
	["wk_przyokopowa35", Vector2(-2991, 207), &"_build_wk_przyokopowa35"],
	["wk_hrubieszowska7", Vector2(-3046, 452), &"_build_wk_hrubieszowska7"],
	["wk_hrubieszowska9", Vector2(-3074, 460), &"_build_wk_hrubieszowska9"],
]
const WK_WHITE := Color("#dedbd2")
const WK_WOOD := Color("#8d6d52")  # brown timber; #a87951 turned orange in the low sun
const WK_DARK := Color("#3e4249")
const WK_ALU := Color("#303438")
const WK_GLASS := Color("#495862")
const WK_RAIL := Color("#576671")
const WK_DECK := Color("#626466")
const WK_WARM_ENTRY := Color("#aa9576")
const WK_PLASTER := Color("#c7b598")
const WK_STONE := Color("#a88e6b")
const WK_ZINC := Color("#79868a")
const WK_7_PLASTER := Color("#dcd6c8")
const WK_7_CORNICE := Color("#e8e3d8")
const WK_7_ZINC := Color("#797c7e")
const WK_BRICK := Color("#936449")
const WK_BOARDS := Color("#705438")
const WK_MINT := Color("#6fb799")
const WK_OCHRE := Color("#b99358")

const WK_85_BASE := 4.6
const WK_85_PITCH := 2.95
const WK_85_FLOORS := 9
# From the east end toward the corner. 0 is a stair strip, 1 a window, 2 a loggia.
const WK_85_NORTH := [
	2, 1, 1, 2, 1, 0,
	1, 2, 1, 1, 2, 1, 0,
	1, 2, 1, 1, 2, 1,
]
const WK_85_WEST := [1, 1, 2, 1, 1, 2, 1]


func _find_wola_karolkowa() -> void:
	for entry: Array in WK_SITES:
		var outline := _tallest_at(entry[1])
		if outline.is_empty():
			continue
		_add_site(entry[0], [outline])
		sites[-1]["builder"] = entry[2]
		sites[-1]["quiet"] = true
	var ranges: Array = []
	for at: Vector2 in [Vector2(-3054, 412), Vector2(-3032, 418), Vector2(-3012, 413)]:
		var outline := _tallest_at(at)
		if outline.is_empty():
			return
		ranges.append(outline)
	_add_site("wk_hrubieszowska6a", ranges)
	sites[-1]["builder"] = &"_build_wk_hrubieszowska6a"
	sites[-1]["quiet"] = true


func _build_wk_grzybowska85(site: Dictionary) -> void:
	var ring := kit_ccw(_simplify(site["zone"][0], 0.2))
	_g = _ground_under(ring)
	var base := _g + WK_85_BASE
	var deck := base + WK_85_PITCH * WK_85_FLOORS
	var plinth := _ring_out(ring, -0.8)
	_prism(plinth, _g - 0.6, base, WK_DARK, Color.TRANSPARENT, M_STONE)
	_mode = M_STONE
	_soffit(ring, base, WK_DARK)
	_cap(ring, deck, WK_DECK)
	var terrace_edges: Array = []
	kit_night("flats_warm")
	var drawn: Array = []
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var normal := _out(ring, a, b)
		var width := kit_front_out(a, b, normal)
		if (normal.y < -0.85 and width > 60.0) or (normal.x < -0.9 and width > 34.0):
			drawn.append((a + b) * 0.5)
		if normal.y < -0.85 and width > 60.0:
			terrace_edges.append(i)
			_wk_apartment_front(width, base, WK_85_NORTH, WK_85_FLOORS, WK_85_PITCH, WK_WOOD)
			_wk_85_retail(width, true)
		elif normal.x < -0.9 and width > 34.0:
			_wk_apartment_front(width, base, WK_85_WEST, WK_85_FLOORS, WK_85_PITCH, WK_WOOD)
			_wk_85_retail(width, false)
		else:
			_wall(a, b, base, deck, normal, WK_WHITE)
	_wk_yard_sides(ring, base + 0.75, WK_85_PITCH, WK_85_FLOORS, WK_WOOD, drawn)
	# The setback leaves the northern terrace open. The long west roof face keeps its timber colour.
	var crown := _ring_out(ring, -1.85)
	_prism(crown, deck, deck + 2.85, WK_WOOD, WK_DECK, M_STONE, M_STONE)
	for i in crown.size():
		var a := crown[i]
		var b := crown[(i + 1) % crown.size()]
		var normal := _out(crown, a, b)
		if normal.x < -0.9 and a.distance_to(b) > 32.0:
			var width := kit_front_out(a, b, normal)
			kit_flat(6.0) # Profile: flats_warm
			var cols := kit_rhythm(0.8, width - 0.8, [1, -1.4, 1, 1, -0.8, 1, 1, 1])
			kit_casements(cols, [deck + 0.50], 1.69, 0.57, WK_ALU, WK_GLASS, Bars.NONE, false)
	kit_terrace_rail(ring, deck, 1.05, WK_RAIL, WK_ALU, 0.15, terrace_edges)
	_collide(ring)  # the shop bands and the overhang reach out to the house's own line


## Both street fronts leave genuine openings in the wall for their grouped loggia stacks.
func _wk_apartment_front(width: float, base: float, rhythm: Array, floors: int, pitch: float, lining: Color) -> void:
	kit_flat(6.0) # Profile: flats_warm
	var deck := base + pitch * floors
	var weights: Array = []
	var total := 0.0
	for bay: int in rhythm:
		var weight := 1.7 if bay == 2 else (0.72 if bay == 0 else 1.0)
		weights.append(weight)
		total += weight
	var centres := kit_rhythm(0.55, width - 0.55, weights)
	var rows: Array = []
	for row in floors:
		rows.append(base + row * pitch)
	_mode = M_STONE
	var wall_start := 0.0
	for i in rhythm.size():
		var u: float = centres[i]
		var span: float = weights[i] * (width - 1.1) / total
		if rhythm[i] == 0:
			_kquad(u - span * 0.41, u + span * 0.41, base, deck - 0.03, 0.045, WK_DARK)
			for y: float in rows:
				kit_panes([u], [y + 0.58], span * 0.27, 1.52, WK_GLASS, 0.085)
		elif rhythm[i] == 1:
			var sills: Array = []
			for y: float in rows:
				sills.append(y + 0.72)
			kit_casements([u], sills, 1.62, minf(0.68, span * 0.29), WK_WOOD, WK_GLASS, Bars.NONE, false)
		else:
			var left := u - span * 0.4
			var right := u + span * 0.4
			_wall(_w(wall_start, 0.0), _w(left, 0.0), base, deck, _b, WK_WHITE)
			for y: float in rows:
				var low := y + 0.17
				var head := y + 2.42
				_wall(_w(left, 0.0), _w(right, 0.0), y, low, _b, WK_WHITE)
				_wall(_w(left, 0.0), _w(right, 0.0), head, y + pitch, _b, WK_WHITE)
				kit_deep_loggia(left, right, low, head, 0.0, -0.83, lining.darkened(0.32),
						WK_ALU, WK_GLASS, _lit_flat(u, low))
				kit_face(-0.84)
				kit_balcony_run(left + 0.04, right - 0.04, low + 0.14, Rail.GLASS, WK_RAIL, WK_WHITE, 0.80)
				kit_face(0.0)
			wall_start = right
	_wall(_w(wall_start, 0.0), _w(width, 0.0), base, deck, _b, WK_WHITE)


## The courtyard sides and the gables: a window a room, every third axis a glass balcony.
func _wk_yard_sides(ring: PackedVector2Array, first: float, step: float, floors: int, frame: Color, drawn: Array) -> void:
	var sills: Array = []
	for row in floors:
		sills.append(first + step * row)
	kit_plain_sides(ring, sills, {"h": 1.6, "hw": 0.72, "pitch": 2.9, "frame": frame, "glass": WK_GLASS, "flat": 6.0,
			"lean": true, "every": 3, "rail": Rail.GLASS, "rail_colour": WK_RAIL, "slab": WK_WHITE, "depth": 1.15,
			"first": 1}, drawn)  # the lowest row hangs too near the yard, which rises, for a balcony


func _wk_85_retail(width: float, street: bool) -> void:
	kit_face(-0.80)
	kit_use(Use.RETAIL)
	var breaks: Array = [0.03, 0.32, 0.35, 0.62, 0.66, 0.97] if street else [0.05, 0.35, 0.39, 0.66, 0.70, 0.95]
	for i in range(0, breaks.size(), 2):
		var lo: float = width * breaks[i]
		var hi: float = width * breaks[i + 1]
		kit_shop_band(lo, hi, _g + 1.0, _g + 4.25, 1.75, WK_GLASS)
		kit_shade(lo, hi, _g + 4.49, 0.17, WK_DARK, 0.08)
	if not street:
		kit_lobby(width * 0.46, width * 0.56, 3.65, WK_WARM_ENTRY)
	kit_night("flats_warm")
	kit_face(0.0)


func _build_wk_grzybowska85a(site: Dictionary) -> void:
	var ring := kit_ccw(_simplify(site["zone"][0], 0.30))
	_g = _ground_under(ring)
	var deck := _g + 28.0
	_prism(ring, _g - 0.6, deck, WK_WHITE, WK_DECK, M_STONE, M_STONE)
	kit_night("flats_warm")
	var drawn: Array = []
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var normal := _out(ring, a, b)
		var width := kit_front_out(a, b, normal)
		if not (normal.x < -0.92 and width > 22.0):
			continue
		drawn.append((a + b) * 0.5)
		kit_flat(6.0) # Profile: flats_warm
		var cols := kit_rhythm(1.0, width - 1.0, [1, 1, 1.38, 1, 1, 1])
		_kquad(0.04, width - 0.04, deck - 6.15, deck, 0.045, WK_WOOD)
		for r in 9:
			var y := _g + 3.32 + r * 2.69
			kit_face(0.05 if r >= 7 else 0.0)
			for bay in cols.size():
				if bay == 2:
					kit_framed_loggia(cols[bay], y, 2.10, 1.18, WK_WOOD, WK_ALU, WK_RAIL, WK_GLASS, 1)
				else:
					kit_casement(cols[bay], y + 0.32, 1.60, 0.59, WK_ALU, WK_GLASS, Bars.NONE, false)
	_wk_yard_sides(ring, _g + 3.64, 2.69, 9, WK_ALU, drawn)
	# The two raised return roofs are visible in the museum orbit over the lower sections.
	kit_front(Vector2(-3092.2, 216.5), Vector2(-3010.9, 201.8))
	for patch: Rect2 in [Rect2(0.55, 0.50, 12.2, 23.3), Rect2(43.75, 0.60, 13.4, 22.1)]:
		for cap: PackedVector2Array in Geometry2D.intersect_polygons(ring, _lrect(patch)):
			_prism(kit_ccw(cap), deck, deck + 2.65, WK_WHITE, WK_DECK, M_STONE, M_STONE)
	_parapet(ring, deck, 0.45, WK_DECK)
	_collide(ring)


func _build_wk_przyokopowa35(site: Dictionary) -> void:
	var ring := kit_ccw(site["zone"][0])
	_g = _ground_under(ring)
	var deck := _g + 19.3
	_prism(ring, _g - 0.6, _g + 3.4, WK_DARK, Color.TRANSPARENT, M_STONE)
	kit_night("flats_warm")
	var drawn: Array = []
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var normal := _out(ring, a, b)
		if normal.x < 0.93:
			_wall(a, b, _g + 3.4, deck, normal, WK_WHITE)
			continue
		drawn.append((a + b) * 0.5)
		var width := kit_front_out(a, b, normal)
		_wk_apartment_front(width, _g + 3.4, [2, 2, 2, 2, 2, 2, 2, 2], 5, 3.18, WK_DARK)
	_wk_yard_sides(ring, _g + 4.2, 3.18, 5, WK_DARK, drawn)
	_mode = M_STONE
	_cap(ring, deck, WK_DECK)
	_parapet(ring, deck, 0.55, WK_WHITE)
	# The low central headhouse and longitudinal plant bank stand inside the roof rim.
	kit_front(Vector2(-2995.0, 196.1), Vector2(-2978.9, 193.2))
	_lbox(8.0, 12.2, 2.6, 2.2, deck, deck + 1.45, WK_WHITE, M_STONE, WK_DECK)
	_lbox(7.9, 17.1, 1.0, 2.0, deck, deck + 0.8, WK_DECK, M_STONE, WK_DECK)
	_collide(ring)


func _build_wk_hrubieszowska6a(site: Dictionary) -> void:
	var ring := kit_ccw(_simplify(site["zone"][0], 0.15))
	_g = _ground_under(ring)
	var eave := _g + 19.1
	kit_night("office_rows")
	_prism(ring, _g - 0.65, _g + 2.8, WK_STONE, Color.TRANSPARENT, M_STONE)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var normal := _out(ring, a, b)
		var width := kit_front_out(a, b, normal)
		var mid := (a + b) * 0.5
		var corner := mid.x < -3044.9 and mid.y > 425.4
		var col := WK_OCHRE if corner else WK_PLASTER.lightened(0.30)
		_wall(a, b, _g + 2.8, eave, normal, col)
		if corner and width > 0.4:
			kit_flat(0.0) # Profile: office_rows
			if width > 1.2:
				kit_casements([width * 0.5], [_g + 3.7, _g + 6.7, _g + 9.7, _g + 12.7, _g + 15.7],
						1.57, minf(0.68, width * 0.30), WK_STONE, WK_GLASS, Bars.NONE, false)
			kit_shade(0.08, width - 0.08, eave - 0.15, 0.19, col)
	_mode = M_STONE
	_cap(ring, eave, WK_MINT.darkened(0.19))
	kit_front(Vector2(-3057.5, 399.0), Vector2(-3051.85, 426.0))
	_hip(13.6, -4.2, 12.65, 4.1, eave, 3.15, WK_MINT)
	var turret := _circle(Vector2(-3048.25, 425.80), 3.15, 12)
	_prism(turret, eave - 0.10, eave + 0.28, WK_MINT.darkened(0.22), Color.TRANSPARENT, M_STONE)
	_frustum(turret, eave + 0.28, _circle(Vector2(-3048.25, 425.8), 0.82, 12), eave + 2.45,
			WK_MINT, WK_MINT)
	kit_front(Vector2(-3057.5, 396.0), Vector2(-3028.1, 389.0))
	_hip(16.0, 3.04, 13.75, 2.94, eave, 2.54, WK_MINT)
	kit_chimney(20.4, 3.04, eave + 2.07, 1.25, WK_OCHRE, 0.75, WK_ZINC)
	_collide(ring)
	# Lower contiguous ranges retain their separate roof pitches in the centre orbit.
	for j in range(1, 3):
		var range_ring := kit_ccw(_simplify(site["zone"][j], 0.28))
		var ground := _ground_under(range_ring)
		var top := ground + 14.7
		_prism(range_ring, ground - 0.65, top, WK_PLASTER.lightened(0.13), WK_DECK, M_STONE, M_STONE)
		var from := Vector2(-3043.9, 414.1) if j == 1 else Vector2(-3023.0, 409.8)
		var to := Vector2(-3023.3, 409.2) if j == 1 else Vector2(-3002.05, 404.7)
		var width := kit_front(from, to)
		_gable(0.03, width - 0.03, 6.38, 6.22, top, 2.08 if j == 1 else 1.67,
				WK_PLASTER.lightened(0.13), WK_DECK)
		_collide(range_ring)


func _build_wk_hrubieszowska7(site: Dictionary) -> void:
	var ring := kit_ccw(_simplify(site["zone"][0], 0.20))
	_g = _ground_under(ring)
	var eave := _g + 18.1
	_prism(ring, _g - 0.65, eave, WK_7_PLASTER, WK_7_ZINC, M_STONE, M_STONE)
	kit_ledge_ring(ring, eave - 0.39, 0.30, WK_7_CORNICE, 0.21)
	kit_night("flats_warm")
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var normal := _out(ring, a, b)
		var width := kit_front_out(a, b, normal)
		kit_flat(5.2, true) # Profile: flats_warm
		if normal.y < -0.90 and width > 14.0:
			_wk_tenement_north(width)
		elif normal.y > 0.91 and width > 3.0:
			var at := (a + b) * 0.5
			if at.x < -3053.0 and at.y > 462.5:
				_wk_tenement_court(width, [1], -1)
			elif at.x < -3045.0 and at.y < 462.4:
				_wk_tenement_court(width, [0.95, 1, 1, 0.95], 3)
	# The west gable and ridge on the main street bar. The returns keep short separate pitches.
	kit_front(Vector2(-3061.0, 449.3), Vector2(-3040.0, 444.5))
	_gable(0.09, 21.4, 5.25, 5.28, eave, 2.80, WK_7_PLASTER, WK_7_ZINC)
	_hip(2.4, 12.95, 2.36, 2.52, eave, 1.35, WK_7_ZINC)
	_hip(18.3, 14.1, 3.0, 3.45, eave, 1.55, WK_7_ZINC)
	kit_chimney(3.8, 5.25, eave + 2.6, 0.98, WK_7_PLASTER, 1.21, WK_7_ZINC)
	kit_chimney(10.8, 5.25, eave + 2.6, 1.2, WK_7_PLASTER, 1.02, WK_7_ZINC)
	_collide(ring)


func _wk_tenement_north(width: float) -> void:
	var cols := kit_rhythm(0.45, width - 0.45, [1, 1.08, 1, 1, 1.08, 1])
	var rows: Array = []
	for i in 5:
		rows.append(_g + 3.78 + i * 2.73)
	for i in cols.size():
		var u: float = cols[i]
		if i == 1 or i == 4:
			for y: float in rows:
				kit_casement(u, y - 0.48, 1.98, 0.61, WK_WHITE, WK_GLASS, Bars.MULLION, false)
				kit_balcony_run(u - 0.80, u + 0.80, y - 0.49, Rail.IRON, WK_ALU, WK_STONE, 0.64)
		else:
			kit_casements([u], rows, 1.63, 0.58, WK_WHITE, WK_GLASS, Bars.MULLION, true)
	kit_ledge(0.15, width - 0.15, _g + 2.95, 0.16, WK_STONE, 0.16)
	kit_use(Use.RETAIL)
	for i: int in [0, 2, 4, 5]:
		var u: float = cols[i]
		kit_shop_band(u - 0.91, u + 0.91, _g + 0.24, _g + 2.58, 1.70, WK_GLASS)
	kit_night("flats_warm")
	kit_door(cols[3], _g + 0.03, 2.56, 0.7, WK_STONE, WK_ALU)


func _wk_tenement_court(width: float, rhythm: Array, iron_bay: int) -> void:
	var cols := kit_rhythm(0.12, width - 0.12, rhythm)
	for i in cols.size():
		var u: float = cols[i]
		for row in 5:
			var y := _g + 3.78 + row * 2.73
			if i == iron_bay:
				kit_casement(u, y - 0.47, 1.99, 0.57, WK_WHITE, WK_GLASS, Bars.MULLION, false)
				kit_balcony_run(u - 0.68, u + 0.68, y - 0.48, Rail.IRON, WK_ALU, WK_STONE, 0.57)
			else:
				kit_casement(u, y, 1.63, 0.56, WK_WHITE, WK_GLASS, Bars.MULLION, false)


func _build_wk_hrubieszowska9(site: Dictionary) -> void:
	var outline := kit_ccw(site["zone"][0])
	_g = _ground_under(outline)
	var eave := _g + 7.25
	var north_west := Vector2(-3081.5, 454.45)
	var north_east := Vector2(-3061.0, 449.3)
	kit_front(north_west, north_east)
	var length := _front_w
	var hall := _lrect(Rect2(0.0, 0.0, length, 12.72))
	_prism(hall, _g - 0.6, eave, WK_BRICK, Color.TRANSPARENT, M_STONE)
	_gable(0.0, length, 6.36, 6.36, eave, 2.1, WK_BRICK, WK_ZINC)
	kit_chimney(1.85, 6.36, eave + 1.96, 1.0, WK_PLASTER, 1.15, WK_ZINC)
	kit_chimney(17.2, 6.36, eave + 1.96, 0.8, WK_BRICK, 0.86, WK_ZINC)
	var annex := PackedVector2Array([Vector2(-3088.3, 456.2), north_west,
			_w(0.0, 12.72), Vector2(-3084.7, 470.2)])
	_prism(annex, _g - 0.6, _g + 3.15, WK_BRICK.darkened(0.16), WK_DECK, M_STONE, M_STONE)
	kit_night("industrial")
	for i in hall.size():
		var a := hall[i]
		var b := hall[(i + 1) % hall.size()]
		var normal := _out(hall, a, b)
		var w := kit_front_out(a, b, normal)
		kit_flat(0.0) # Profile: industrial (the boarded works stay dark).
		if absf(normal.y) < 0.90:
			continue
		var cols := kit_rhythm(0.7, w - 0.7, [1, 1, 1, 1, 1, 1])
		kit_ledge(0.12, w - 0.12, _g + 3.24, 0.20, WK_BRICK.darkened(0.2), 0.10)
		for u: float in cols:
			var fill := WK_BOARDS if normal.y > 0.0 else WK_GLASS.darkened(0.5)
			kit_segmental_panel(u, _g + 3.83, _g + 5.98, 0.75, 0.28,
					WK_BRICK.darkened(0.20), fill, 2 if normal.y < 0.0 else 0)
			kit_segmental_panel(u, _g + 0.02, _g + 2.48, 0.72, 0.19,
					WK_BRICK.darkened(0.15), WK_BOARDS)
		if normal.y < 0.0:
			kit_segmental_panel(w * 0.50, _g + 0.02, _g + 2.69, 0.60, 0.29,
					WK_BRICK.darkened(0.22), WK_ALU)
	_collide(outline)
