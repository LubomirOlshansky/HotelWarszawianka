extends "res://scripts/landmarks/shared.gd"
## The four sites between Słomińskiego and Inflancka. Plans in map metres; see each site spec.

## Gdański Business Center (Inflancka, by Dworzec Gdański; spec docs/landmarks/specs/gbc.md).
## Version 3, 2026-11-28: every volume read from the 3D view (refs/gbc, the spec's volumes table),
## not from the four mapped outlines, which merge volumes and carry OpenStreetMap height tags only
## (no LoD2 here). What the view shows and this builds:
## - the tower: two glass volumes with flat roofs, a 74 m L and a 54 m west wing with a
##   terracotta roof terrace (no slanted crown: version 2 invented it);
## - the stone house south of it (two volumes of pale sandstone, tall dark windows two floors
##   high between piers, a set-back upper stage, a dark plant box): not a glass block;
## - the four glass bars west and south, all 38 m: pale slab bands and uprights round dark teal
##   glass, a dark top stage set back 2 m, and a lower link with a roof terrace between two bars.
## The volumes are constants in map metres, cut from the mapped corners along the lines the top
## view shows; the mapped parts still give the zone and the car collision.
const GBC_MAP := [Vector2(-2017.1, -2487.4), Vector2(-1996.5, -2428.6),
	Vector2(-2081.0, -2384.1), Vector2(-2104.7, -2428.4)]
const GBC_BLOCK := Color("#33494d")    # the bars' glass
const GBC_FRAME := Color("#e2e4e0")    # the bars' pale slab bands and uprights
const GBC_STONE := Color("#dbc39d")    # the stone house
const GBC_WINDOW := Color("#3a4046")   # its tall dark windows
const GBC_TERRACE := Color("#9a6a58")  # terracotta roof terraces
const GBC_LEDGE := Color("#a79a8c")    # the bars' grey-beige ledge under the dark top stage
const GBC_FLOOR := 3.7
const GBC_BAY := 3.9
const GBC_DARK := Color("#3a3d44")
const GBC_ROOF := Color("#b1b1ac")
const GBC_TOWER_TALL: Array[Vector2] = [Vector2(-2026.9, -2478.2), Vector2(-2039.1, -2499.5), Vector2(-2020.4, -2510.0),
	Vector2(-2012.8, -2514.2), Vector2(-2010.3, -2512.4), Vector2(-1992.1, -2498.8), Vector2(-1978.2, -2474.6),
	Vector2(-1999.6, -2462.5), Vector2(-2012.9, -2486.1), Vector2(-2016.9, -2483.9)]
const GBC_TOWER_LOW: Array[Vector2] = [Vector2(-2032.3, -2475.2), Vector2(-2028.5, -2468.5), Vector2(-2043.0, -2460.2),
	Vector2(-2059.1, -2488.3), Vector2(-2039.1, -2499.5), Vector2(-2026.9, -2478.2)]
const GBC_STONE_W: Array[Vector2] = [Vector2(-2010.4, -2453.5), Vector2(-2032.6, -2440.9), Vector2(-2007.8, -2397.2),
	Vector2(-1985.5, -2409.7)]
const GBC_STONE_E: Array[Vector2] = [Vector2(-1965.0, -2452.5), Vector2(-1952.3, -2430.1), Vector2(-1975.0, -2417.4),
	Vector2(-1987.7, -2439.8)]
## The lower joint between the stone house's two volumes, under a terracotta roof.
const GBC_STONE_LINK: Array[Vector2] = [Vector2(-1987.7, -2439.8), Vector2(-1975.0, -2417.4), Vector2(-1986.3, -2411.1),
	Vector2(-1999.0, -2433.2), Vector2(-1996.2, -2434.8)]
const GBC_STONE_LINK_H := 30.0
## The four stone pylons on the plaza by the stone house's west face.
const GBC_PYLONS := Vector2(-2029.0, -2409.5)
const GBC_PYLON_STEP := Vector2(2.4, 1.1)
const GBC_BARS: Array = [
	[Vector2(-2076.7, -2477.7), Vector2(-2064.1, -2455.7), Vector2(-2115.2, -2426.7), Vector2(-2127.9, -2448.7)],
	[Vector2(-2116.9, -2388.8), Vector2(-2139.1, -2376.2), Vector2(-2167.3, -2425.9), Vector2(-2145.1, -2438.3)],
	[Vector2(-2054.8, -2422.9), Vector2(-2042.4, -2400.6), Vector2(-2071.2, -2384.3), Vector2(-2067.8, -2378.2),
		Vector2(-2061.5, -2367.0), Vector2(-2109.3, -2340.2), Vector2(-2121.9, -2362.2), Vector2(-2086.9, -2382.1),
		Vector2(-2088.0, -2384.1), Vector2(-2090.4, -2382.6), Vector2(-2101.3, -2402.0), Vector2(-2079.2, -2414.5),
		Vector2(-2076.9, -2410.6), Vector2(-2072.1, -2413.1)],
]
const GBC_LINK: Array[Vector2] = [Vector2(-2133.5, -2417.9), Vector2(-2117.0, -2427.3), Vector2(-2096.0, -2437.6),
	Vector2(-2089.8, -2433.2), Vector2(-2079.2, -2414.5), Vector2(-2101.3, -2402.0), Vector2(-2103.3, -2405.7),
	Vector2(-2120.7, -2395.9)]
const GBC_TOWER_H := 74.0
const GBC_WING_H := 54.0
const GBC_BAR_H := 38.0      # 31 m of glass floors and a 7 m dark top stage
const GBC_LINK_H := 27.0
const GBC_STONE_H := 36.0    # the stone body; the upper stage ends at 42.5, the plant box at 46.5
func _find_inflancka() -> void:
	_find_gbc()
	_find_slominskiego5()
	_find_slominskiego7()
	_find_inflancka_pools()


## Match the map's vertex mean as the sector baker does. LoD2 uses the box centre.
func _inflancka_zones(parts: Array) -> Array:
	var zones: Array = []
	for part: Dictionary in parts:
		zones.append_array(_inflancka_outline_zones(_pts(part["p"])))
	return zones


func _inflancka_outline_zones(ring: PackedVector2Array) -> Array:
	var zones: Array = [ring]
	var box := Rect2(ring[0], Vector2.ZERO)
	for point: Vector2 in ring:
		box = box.expand(point)
	for middle: Vector2 in [_centre(ring), box.get_center()]:
		if not Geometry2D.is_point_in_polygon(middle, ring):
			zones.append(_square(middle, 0.6))
	return zones


func _find_gbc() -> void:
	var parts: Array = []
	for part: Dictionary in data["buildings"]:
		var ring := _pts(part["p"])
		if ring.size() < 3 or float(part["h"]) < 25.0:
			continue
		var centre := _centre(ring)
		for at: Vector2 in GBC_MAP:
			if at.distance_squared_to(centre) < 1.0:
				parts.append(part)
				break
	_add_site("gbc", _inflancka_zones(parts))
	if not parts.is_empty():
		sites[-1]["parts"] = parts


func _build_gbc(site: Dictionary) -> void:
	kit_night("office_panes")
	var parts: Array = site["parts"]
	_g = INF
	for bld in parts:
		_g = minf(_g, _ground_under(_pts(bld["p"])))
		_collide(_pts(bld["p"]))
	var g := _g
	var none := Color(0, 0, 0, 0)
	var tall := PackedVector2Array(GBC_TOWER_TALL)
	var low := PackedVector2Array(GBC_TOWER_LOW)
	# The tower: two glass volumes in a fine grid, flat roofs, a plant box on the tall one and
	# the terracotta terrace on the west wing.
	for vol: Array in [[tall, GBC_TOWER_H, GBC_ROOF], [low, GBC_WING_H, GBC_TERRACE]]:
		var ring: PackedVector2Array = vol[0]
		var top: float = g + float(vol[1])
		_prism(ring, g - 0.4, g + 5.0, GBC_DARK, none, M_STONE)
		_gbc_base(ring, g, 5.0, GBC_GLASS, false, [low if ring == tall else tall])
		var crown := 4.1 if ring == tall else 1.2
		_prism(ring, g + 5.0, top - crown, GBC_GLASS, none, skin_use(S_FINS, Use.OFFICE))
		if ring == tall:
			_prism(ring, top - crown, top - 0.8, GBC_DARK, GBC_ROOF, M_STONE, M_STONE)
			_parapet(ring, top - 0.8, 0.8, GBC_DARK)
		else:
			_prism(ring, top - crown, top, GBC_DARK, vol[2], M_STONE, M_STONE)
	var tower_deck := g + GBC_TOWER_H - 0.8
	_gbc_roof_strip(tall, tower_deck, 5, 3.0)
	_gbc_tower_plant(tall, tower_deck)
	_gbc_terrace(low, g + GBC_WING_H, 4)
	_gbc_crown(tall, 6, g + GBC_TOWER_H - 3.3, "AWIWA", 1.65, 0.035)
	_gbc_crown(tall, 4, g + GBC_TOWER_H - 3.3, "AWIWA", 1.45, 0.035)
	_gbc_crown(tall, 5, g + GBC_TOWER_H - 3.3, "KPMJ", 1.45, 0.035)
	# The stone house: sandstone, dark windows two floors tall between piers in an uneven
	# rhythm, a terracotta ledge where the upper stage steps back, a dark plant box.
	var stone_w := PackedVector2Array(GBC_STONE_W)
	var stone_e := PackedVector2Array(GBC_STONE_E)
	var stone_link := PackedVector2Array(GBC_STONE_LINK)
	_prism(stone_link, g - 0.4, g + GBC_STONE_LINK_H, GBC_STONE, GBC_TERRACE, M_STONE, M_STONE)
	var link_rows: Array = []
	for k in range(1, 4):
		link_rows.append(g + 0.9 + GBC_STONE_H / 5.0 * k)
	_gbc_stone_faces(stone_link, [stone_w, stone_e], link_rows, GBC_STONE_H / 5.0 - 1.1)
	_gbc_base(stone_link, g, 7.1, GBC_WINDOW, true, [stone_w, stone_e])
	_gbc_terrace(stone_link, g + GBC_STONE_LINK_H, 3)
	for k in 4:
		var pier := _square(GBC_PYLONS + GBC_PYLON_STEP * k, 0.55)
		_prism(pier, g - 0.4, g + 14.0, GBC_STONE.lightened(0.08), GBC_STONE, M_STONE, M_STONE)
		_collide(pier)
	for ring: PackedVector2Array in [stone_w, stone_e]:
		var other: Array = [stone_link]
		var body := g + GBC_STONE_H
		_prism(ring, g - 0.4, body, GBC_STONE, GBC_TERRACE, M_STONE, M_STONE)
		var rows: Array = []
		for k in range(1, 5):
			rows.append(g + 0.9 + GBC_STONE_H / 5.0 * k)
		_gbc_stone_faces(ring, other, rows, GBC_STONE_H / 5.0 - 1.1)
		_gbc_base(ring, g, 7.1, GBC_WINDOW, true, other)
		for piece: PackedVector2Array in Geometry2D.offset_polygon(ring, -2.0):
			_prism(piece, body, body + 6.5, GBC_STONE, GBC_ROOF, M_STONE, M_STONE)
			_gbc_stone_faces(piece, [], [body + 0.7], 5.2)
		for piece: PackedVector2Array in Geometry2D.offset_polygon(ring, -4.5):
			_prism(piece, body + 6.5, body + 10.5, GBC_DARK, GBC_ROOF.darkened(0.1), M_STONE, M_STONE)
			_gbc_roof_strip(piece, body + 10.5, 3, 2.0)
	# The glass bars and their lower link.
	var link := PackedVector2Array(GBC_LINK)
	var vols: Array = [[link, GBC_LINK_H, false]]
	for bar: Array in GBC_BARS:
		vols.append([PackedVector2Array(bar), GBC_BAR_H, true])
	for vol: Array in vols:
		var ring: PackedVector2Array = kit_ccw(vol[0])
		var crowned: bool = vol[2]
		var glass_top := g + float(vol[1]) - (7.0 if crowned else 0.0)
		_prism(ring, g - 0.4, g + 5.0, GBC_DARK, none, M_STONE)
		var neighbours: Array = []
		for other: Array in vols:
			if other[0] != vol[0]:
				neighbours.append(other[0])
		_gbc_base(ring, g, 5.0, GBC_BLOCK, false, neighbours)
		_prism(ring, g + 5.0, glass_top, GBC_FRAME, GBC_LEDGE if crowned else GBC_TERRACE, M_STONE, M_STONE)
		var even: Array = []
		var odd: Array = []
		for k in floori((glass_top - g - 5.2) / GBC_FLOOR):
			(even if k % 2 == 0 else odd).append(g + 5.5 + GBC_FLOOR * k)
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			var out := _out(ring, a, b)
			var probe := (a + b) * 0.5 + out * 1.0
			var hidden := false
			for other: Array in vols:
				if other[0] != vol[0] and Geometry2D.is_point_in_polygon(probe, other[0]):
					hidden = true
			if hidden:
				continue
			var width := kit_front_out(a, b, out)
			# Ribbons of glass between white floor bands: a white upright only at every third bay,
			# one bay further along on the odd floors; hairlines between the other panes.
			var bays := floori((width - 0.6) / GBC_BAY)
			if bays < 1:
				continue
			var step := (width - 0.6) / bays
			for turn in 2:
				var rows: Array = [even, odd][turn]
				var plain: Array = []
				var post: Array = []
				for k in bays:
					var u := 0.3 + step * (k + 0.5)
					if (k + turn) % 3 == 2 and k < bays - 1:
						post.append(u - 0.16)
					else:
						plain.append(u)
				kit_panes(plain, rows, step - 0.08, GBC_FLOOR - 0.75, GBC_BLOCK)
				kit_panes(post, rows, step - 0.4, GBC_FLOOR - 0.75, GBC_BLOCK)
		_mode = M_STONE
		if crowned:
			for piece: PackedVector2Array in Geometry2D.offset_polygon(ring, -2.0):
				_prism(piece, glass_top, g + float(vol[1]), GBC_DARK, Color.TRANSPARENT, M_STONE)
				_gbc_bar_roof(piece, g + float(vol[1]))
		else:
			_gbc_terrace(ring, g + GBC_LINK_H, 5)
	var south := PackedVector2Array(GBC_BARS[2])
	_gbc_crown(south, 4, g + GBC_BAR_H - 2.4, "NIELZEN", 1.15, -1.92)
	_gbc_crown(south, 0, g + GBC_BAR_H - 2.4, "AWIWA", 1.15, -1.92)


## The stone house's windows on every outward face of `ring` (a face against one of `others`
## is inside the building): `kit_pier_windows` at each of `rows`, `h` tall.
func _gbc_stone_faces(ring: PackedVector2Array, others: Array, rows: Array, h: float) -> void:
	var ccw := kit_ccw(ring)
	for i in ccw.size():
		var a := ccw[i]
		var b := ccw[(i + 1) % ccw.size()]
		var out := _out(ccw, a, b)
		var hidden := false
		for other: PackedVector2Array in others:
			if Geometry2D.is_point_in_polygon((a + b) * 0.5 + out, other):
				hidden = true
		if not hidden:
			kit_pier_windows(kit_front_out(a, b, out), rows, h, GBC_WINDOW)
	_mode = M_STONE


## Use the dominant roof direction for plant rows and terrace beds.
func _inflancka_long_edge(ring: PackedVector2Array) -> PackedVector2Array:
	var edge := PackedVector2Array([ring[0], ring[1]])
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		if a.distance_squared_to(b) > edge[0].distance_squared_to(edge[1]):
			edge = PackedVector2Array([a, b])
	return edge


func _gbc_roof_strip(ring: PackedVector2Array, top: float, count: int, inset: float) -> void:
	var edge := _inflancka_long_edge(ring)
	var length := kit_front_out(edge[0], edge[1], _out(ring, edge[0], edge[1]))
	var room := Rect2(length * 0.68 - 2.1, -inset - 1.05, 4.2, 2.1)
	if _inflancka_rect_in_ring(room, ring):
		_lbox(room.get_center().x, room.get_center().y, 2.1, 1.05, top - 0.08, top + 1.35, PAL_ROOF_PALE, M_STONE, PAL_ROOF_GRAVEL)
	var start := length * 0.30
	var spacing := 1.87
	var width := spacing * (count - 1) + 1.7
	if _inflancka_rect_in_ring(Rect2(start - width * 0.5, -inset - 0.95, width, 1.9), ring):
		kit_cooling_row(start, -inset, top, count, spacing, Vector2(1.42, 1.22), PAL_ALUMINIUM)
	var duct := Rect2(length * 0.58, -inset - 2.04, minf(8.0, length * 0.19), 0.64)
	if _inflancka_rect_in_ring(duct, ring):
		var middle := duct.get_center()
		_lbox(middle.x, middle.y, duct.size.x * 0.5, duct.size.y * 0.5, top - 0.06, top + 0.55, PAL_ALUMINIUM, M_STONE, GBC_ROOF)


func _gbc_bar_roof(ring: PackedVector2Array, top: float) -> void:
	var edge := _inflancka_long_edge(ring)
	var width := kit_front_out(edge[0], edge[1], _out(ring, edge[0], edge[1]))
	var shaft := Rect2(width * 0.19, -4.25, minf(width * 0.33, 15.7), 3.1)
	if _inflancka_rect_in_ring(shaft, ring):
		kit_roof_service_well(ring, shaft, top, 1.25, GBC_ROOF, GBC_DARK)
		kit_cooling_row(shaft.get_center().x, shaft.get_center().y, top - 1.25,
				clampi(floori(shaft.size.x / 2.1), 2, 6), 1.85, Vector2(1.39, 1.12), PAL_ALUMINIUM)
	else:
		_cap(ring, top, GBC_ROOF)


## Three paired banks on the tower's northern elbow, visible from the tracks.
func _gbc_tower_plant(ring: PackedVector2Array, top: float) -> void:
	var width := kit_front_out(ring[4], ring[5], _out(ring, ring[4], ring[5]))
	for v: float in [-3.3, -6.0, -8.7]:
		for u: float in [width * 0.33, width * 0.69]:
			if _inflancka_rect_in_ring(Rect2(u - 2.7, v - 0.86, 5.4, 1.72), ring):
				kit_cooling_row(u, v, top, 3, 1.65, Vector2(1.35, 1.25), PAL_ALUMINIUM)
	# Loose fans, ducts and hatches on the rest of the deck.
	for i in 14:
		var u := width * (0.12 + 0.76 * fposmod(i * 0.618, 1.0))
		var v := -12.0 - 2.6 * (i % 7)
		var half := Vector2(0.55 + 0.35 * (i % 3), 0.5 + 0.25 * (i % 2))
		if _inflancka_rect_in_ring(Rect2(u - half.x, v - half.y, half.x * 2.0, half.y * 2.0), ring):
			_lbox(u, v, half.x, half.y, top, top + 0.55 + 0.3 * (i % 3), PAL_ALUMINIUM if i % 3 else PAL_ROOF_DARK)


func _inflancka_rect_in_ring(rect: Rect2, ring: PackedVector2Array) -> bool:
	for p: Vector2 in [rect.position, rect.end, Vector2(rect.end.x, rect.position.y), Vector2(rect.position.x, rect.end.y)]:
		if not Geometry2D.is_point_in_polygon(_w(p.x, p.y), ring):
			return false
	return true


func _gbc_terrace(ring: PackedVector2Array, top: float, beds: int) -> void:
	kit_terrace_rail(ring, top, 1.04, PAL_GLASS_STEEL, PAL_ALUMINIUM, 0.28)
	var edge := _inflancka_long_edge(ring)
	var width := kit_front_out(edge[0], edge[1], _out(ring, edge[0], edge[1]))
	for k in beds:
		var u := width * (k + 1) / (beds + 1.0)
		if _inflancka_rect_in_ring(Rect2(u - 1.45, -2.78, 2.9, 1.4), ring):
			kit_hedge_planter(u, -2.05, top, Vector2(2.9, 1.35), PAL_WARM_GRANITE, Color("#626c49"))


## The limestone entrance has deep pier bays. The shops sit along the bars' street fronts.
func _gbc_base(ring: PackedVector2Array, g: float, high: float, glass: Color, stone: bool, neighbours: Array) -> void:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var probe := (a + b) * 0.5 + out
		if neighbours.any(func(part: PackedVector2Array): return Geometry2D.is_point_in_polygon(probe, part)):
			continue
		var width := kit_front_out(a, b, out)
		if width < 4.5:
			continue
		var south_street := probe.y > -2415.0 and width > 12.0 and (out.y > 0.45 or out.x < -0.7)
		var entrance := width > 16.0 and out.dot(Vector2(-0.48, 0.87)) > 0.63
		var bays := maxi(2, roundi(width / (5.5 if stone else (4.8 if south_street else 7.7))))
		var pitch := (width - 1.0) / bays
		var hw := pitch * (0.38 if stone else 0.44)
		var lobby := floori(bays * 0.5)
		var piers: Array = []
		for k in bays:
			var u := 0.5 + (k + 0.5) * pitch
			if k == lobby and entrance:
				kit_display_window(u, g + 0.13, g + high - 0.55, hw, GBC_DARK, glass, true, true)
			elif south_street and not stone:
				kit_night("retail")
				var fascia := Color("#673a48") if k % 4 == 1 else GBC_DARK
				kit_shopfront(u, g + 0.10, g + high - 1.20, hw, GBC_DARK, glass, fascia, Color.TRANSPARENT, true)
			else:
				kit_panes([u], [g + 0.55], hw * 2.0, high - 1.06, glass, 0.06, false)
			if k > 0 and stone and entrance:
				piers.append(u - pitch * 0.5)
		if stone:
			kit_pier_slots(piers, g - 0.25, g + high, 0.66, 0.53, GBC_STONE, false)
		if entrance and not stone:
			var u := 0.5 + (lobby + 0.5) * pitch
			kit_face(0.085)
			kit_canopy(u, g + high - 0.35, hw + 0.29, 1.8, GBC_FRAME, GBC_DARK)
			kit_face(0.0)
		if south_street and not stone and probe.y > -2372.0:
			kit_hedge_planter(width * 0.18, 1.4, g, Vector2(3.6, 1.38), PAL_PALE_CONCRETE, SLOM_GREEN)
			_collide(_rect(width * 0.18, 1.4, 1.8, 0.69))
			kit_face(0.038)
			kit_letters("GBC C", width * 0.77, g + high - 0.3, 0.27, GBC_FRAME, M_LAMP)
			kit_face(0.0)
	kit_night("office_panes")


func _gbc_crown(ring: PackedVector2Array, i: int, y: float, word: String, h: float, proud: float) -> void:
	var a := ring[i]
	var b := ring[(i + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	kit_face(proud)
	kit_letters(word, width * 0.52, y, h, Color("#edf0f5"), M_LAMP)


# --- Słomińskiego 5 and 7 ---------------------------------------------------
const S5_MAP := [Vector3(-2049.1, 73.0, -2570.6), Vector3(-2042.9, 67.0, -2562.1),
	Vector3(-2089.0, 57.0, -2548.9), Vector3(-2077.6, 57.0, -2561.4), Vector3(-2092.5, 24.1, -2528.8)]
const S5_GARAGE := Vector2(-2110.7, -2536.3)
const S5_GARAGE_BASE := Vector2(-2111.3, -2536.9)
const S5_STAIR := Vector2(-2075.0, -2545.3)
const S7_MAP := [Vector3(-2154.5, 56.0, -2537.4), Vector3(-2192.5, 56.0, -2527.2),
	Vector3(-2149.7, 50.5, -2525.0), Vector3(-2189.0, 50.5, -2514.3), Vector3(-2143.2, 24.1, -2501.4),
	Vector3(-2184.6, 24.1, -2489.2), Vector3(-2173.9, 24.1, -2536.4)]
const S7_DECK := Vector2(-2170.7, -2524.6)
const S7_DECK_BASE := Vector2(-2170.9, -2526.4)
const SLOM_STREET := Vector2(-0.26, -0.97)
const SLOM_YARD := Vector2(0.26, 0.97)
const SLOM_WEST := Vector2(-0.97, 0.26)
const S5_WALL := Color("#d9dddd")  # Pale exterior field above the gate in map_198479832234776.
const S7_WALL := Color("#d7d8d5")  # Pale fields between the loggias in the west-corner views.
const S5_GARAGE_PANEL := Color("#8a939e")  # The exposed return in map_481765353095643.
const S5_BLUE := Color("#536e8b")  # Blue-grey glass on the Słomińskiego frontage.
const SLOM_FRAME := Color("#a6adb1")
const S7_SCREEN := Color("#d5d9da")
const SLOM_DECK := Color("#69784d")
const SLOM_ROOF := Color("#777d82")
const SLOM_GREEN := Color("#526742")
const S5_LOOK := {
	"wall": S5_WALL, "frame": PAL_ALUMINIUM, "accent": Color("#eeeae1"), "roof": SLOM_ROOF,
	"rail": Rail.SOLID, "floor": 3.0, "ground": 4.6, "unit": [1.5, 1, 1], "unit_w": 9.9, "bands": false,
	"bars": Bars.NONE, "fronts": [[SLOM_STREET, "windows"], [SLOM_YARD, "stacks"]],
	"skin_over": 60.0, "plant": false, "shop_band": false, "flat_width": 0.0, "skin_use": Use.FLAT,
}
const S7_LOOK := {
	"wall": S7_WALL, "frame": Color("#6e787e"), "accent": Color("#a3b6bf"), "roof": SLOM_ROOF,
	"rail": Rail.GLASS, "floor": 3.0, "ground": 4.4, "unit": [1.5, 1, 1], "unit_w": 9.6, "bands": false,
	"bars": Bars.NONE, "fronts": [[SLOM_STREET, "full"], [SLOM_YARD, "stacks"]],
	"plant": false, "shop_band": false, "flat_width": 0.0, "skin_use": Use.FLAT,
}


func _find_slominskiego5() -> void:
	_slom_find("slominskiego5", S5_MAP, [Vector3(S5_GARAGE.x, 8.0, S5_GARAGE.y),
		Vector3(S5_GARAGE_BASE.x, 4.3, S5_GARAGE_BASE.y), Vector3(S5_STAIR.x, 7.6, S5_STAIR.y)])


func _find_slominskiego7() -> void:
	_slom_find("slominskiego7", S7_MAP, [Vector3(S7_DECK.x, 4.3, S7_DECK.y),
		Vector3(S7_DECK_BASE.x, 4.3, S7_DECK_BASE.y)])


func _slom_find(key: String, anchors: Array, lower: Array) -> void:
	var parts: Array = []
	var decks: Dictionary = {}
	var mapped: Array = []
	for bld: Dictionary in data["buildings"]:
		var h := float(bld["h"])
		var ring := _pts(bld["p"])
		if ring.size() < 3:
			continue
		var centre := _centre(ring)
		for at: Vector3 in anchors + lower:
			var plan := Vector2(at.x, at.z)
			var tolerance := 0.65 if at in lower else 0.95
			if absf(at.y - h) > 0.12 or centre.distance_squared_to(plan) > tolerance * tolerance:
				continue
			mapped.append(bld)
			if at in lower:
				decks[plan] = ring
			else:
				parts.append(bld)
			break
	if parts.is_empty():
		return
	_add_site(key, _inflancka_zones(mapped))
	sites[-1]["parts"] = parts
	sites[-1]["decks"] = decks
	var picks: Array[PackedVector2Array] = []
	for part: Dictionary in mapped:
		picks.append(_pts(part["p"]))
	sites[-1]["pick_rings"] = picks


func _build_slominskiego5(site: Dictionary) -> void:
	_slom_houses(site, S5_LOOK, true)
	var decks: Dictionary = site["decks"]
	if decks.has(S5_GARAGE):
		var garden := kit_ccw(_simplify(decks[S5_GARAGE], 0.7))
		var base := kit_ccw(_simplify(decks.get(S5_GARAGE_BASE, garden), 0.7))
		_mode = M_STONE
		_prism(base, _g - 0.4, _g + 4.3, S5_GARAGE_PANEL, Color.TRANSPARENT, M_STONE)
		_prism(garden, _g + 4.3, _g + 8.0, S5_GARAGE_PANEL.lightened(0.1), PAL_WARM_GRANITE, M_STONE, M_STONE)
		_slom_garden(garden, _g + 8.0, true)
		_slom_garage(base, _g + 4.3, true)
		_collide(base)
	if decks.has(S5_STAIR):
		_slom_stair(kit_ccw(_simplify(decks[S5_STAIR], 0.52)))


func _build_slominskiego7(site: Dictionary) -> void:
	_slom_houses(site, S7_LOOK, false)
	var decks: Dictionary = site["decks"]
	if decks.has(S7_DECK):
		var garden := kit_ccw(_simplify(decks[S7_DECK], 0.6))
		_mode = M_STONE
		_prism(garden, _g - 0.4, _g + 4.3, S7_WALL.darkened(0.13), PAL_WARM_GRANITE, M_STONE, M_STONE)
		_slom_garden(garden, _g + 4.3, false)
		_slom_garage(garden, _g + 4.3, false)
		_collide(garden)


func _slom_houses(site: Dictionary, look: Dictionary, five: bool) -> void:
	var parts: Array = site["parts"]
	_g = INF
	for part: Dictionary in parts:
		_g = minf(_g, _ground_under(_pts(part["p"])))
	for part: Dictionary in parts:
		var ring := _mf_outline(part, look)
		var height := float(part["h"])
		var shoulder := not five and height > 44.0 and height < 53.0
		var part_look := look.merged({"fronts": [[SLOM_YARD, "stacks"]]}, true) if shoulder else look
		var top := _g + height
		var bridge := float(part["mh"]) > 12.0
		var foot := _g + (float(part["mh"]) if bridge else 0.0)
		kit_night("flats_rooms")
		_mf_part(ring, _g, foot, top, part_look)
		if not bridge:
			_collide(ring)
		_slom_roof(ring, top, foot, five)
		if not shoulder:
			_slom_base(ring, top, five, bridge)


func _slom_roof(ring: PackedVector2Array, top: float, foot: float, five: bool) -> void:
	if top - foot < 15.0:
		return
	var edge := _inflancka_long_edge(ring)
	var width := kit_front_out(edge[0], edge[1], _out(ring, edge[0], edge[1]))
	var height := top - _g
	if not five and height > 53.0:
		_slom_tower_screen(ring, top)
		kit_front_out(edge[0], edge[1], _out(ring, edge[0], edge[1]))
	elif not five and height > 44.0:
		kit_terrace_rail(ring, top + 0.72, 0.55, PAL_GLASS_PALE, PAL_ALUMINIUM, 0.39)
		if _inflancka_rect_in_ring(Rect2(width * 0.5 - 2.1, -3.7, 4.2, 2.1), ring):
			_lbox(width * 0.5, -2.65, 2.08, 1.03, top - 0.04, top + 0.08, GBC_TERRACE)
		return
	if width < 7.5:
		return
	if five:   # the white rim every roof of No. 5 has in the view from above
		for i in ring.size():
			if ring[i].distance_to(ring[(i + 1) % ring.size()]) > 4.0:
				var a := ring[i]
				var b := ring[(i + 1) % ring.size()]
				_kbox(0.6, kit_front_out(a, b, _out(ring, a, b)) - 0.6, -0.5, -0.06, top + 0.6, top + 1.15, Color("#eeeeea"))
		kit_front_out(edge[0], edge[1], _out(ring, edge[0], edge[1]))
	var count := clampi(roundi(width / (3.0 if five else 5.4)), 2, 11)
	for k in count:
		var u := width * (k + 0.72) / (count + 0.45)
		var v := -2.5 - 1.4 * _hash01(u, top)
		if _inflancka_rect_in_ring(Rect2(u - 0.6, v - 0.62, 1.2, 1.24), ring):
			kit_chimney(u, v, top - 0.07, 0.84 + 0.62 * _hash01(top, u), PAL_ROOF_PALE, 0.88, PAL_PALE_CONCRETE)
	var lift := Rect2(width * 0.55 - 1.85, -8.0, 3.7, 2.6)
	if _inflancka_rect_in_ring(lift, ring):
		var c := lift.get_center()
		_lbox(c.x, c.y, lift.size.x * 0.5, lift.size.y * 0.5, top - 0.09, top + (2.3 if five else 1.7),
				PAL_PALE_CONCRETE, M_STONE, SLOM_ROOF.lightened(0.12))
		var duct := Rect2(c.x - 2.8, c.y - 2.25, 5.6, 0.56)
		if _inflancka_rect_in_ring(duct, ring):
			_lbox(duct.get_center().x, duct.get_center().y, 2.8, 0.28, top - 0.06, top + 0.63,
					PAL_ALUMINIUM, M_STONE, PAL_ALUMINIUM)
	var row := Rect2(width * 0.23 - 2.5, -7.15, 5.0, 1.65)
	if _inflancka_rect_in_ring(row, ring):
		kit_cooling_row(row.get_center().x, row.get_center().y, top, 3, 1.57, Vector2(1.14, 1.14), PAL_ROOF_PALE)


## The street towers wear a tall silver screen of slats on all four sides (photos from Słomińskiego).
func _slom_tower_screen(ring: PackedVector2Array, top: float) -> void:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		if width < 3.0:
			continue
		for k in 4:
			_kbox(0.0, width, -0.32, -0.1, top + 0.3 + k * 0.95, top + 0.95 + k * 0.95, S7_SCREEN)
		var posts := maxi(1, roundi(width / 4.5))
		for k in posts + 1:
			var u := clampf(width * k / posts, 0.12, width - 0.12)
			_kbox(u - 0.1, u + 0.1, -0.42, -0.32, top - 0.05, top + 3.8, SLOM_FRAME)


## Glazed foot and crown on No. 5's street-facing tower. Shops and lobbies occupy
## selected north and west edges. The free faces of the gateway get a lit soffit strip.
func _slom_base(ring: PackedVector2Array, top: float, five: bool, bridge: bool) -> void:
	var height := top - _g
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var width := kit_front_out(a, b, out)
		if width < 4.5:
			continue
		var street := out.dot(SLOM_STREET) > 0.68
		if bridge:
			if street:
				kit_edge_line(Vector2(0.42, _g + 16.44), Vector2(width - 0.42, _g + 16.44), Color("#b7b4a8"), 0.09)
			continue
		var tower := five and height > 60.0
		if tower and street:
			kit_night("flats_rooms")
			kit_curtain(0.32, width - 0.32, _g + 4.75, _g + 19.4, 2.3, 3.05, S5_BLUE,
					S5_BLUE.darkened(0.16), SLOM_FRAME)
			kit_curtain(0.32, width - 0.32, top - 10.0, top - 0.95, 2.3, 3.04, S5_BLUE,
					S5_BLUE.darkened(0.12), SLOM_FRAME)
		var west := out.dot(SLOM_WEST) > 0.74
		if not five and height > 53.0 and west and width > 11.0:
			kit_night("flats_rooms")
			kit_curtain(width * 0.25, width * 0.81, _g + 4.84, top - 1.65, 2.5, 3.0,
					PAL_GLASS_STEEL, SLOM_FRAME, PAL_ALUMINIUM)
		var shop_side := street or (west and (five or height > 35.0))
		if shop_side:
			var sign_at := Vector2(-2113.0, -2561.1) if five else Vector2(-2202.9, -2537.0)
			var sign_face := sign_at.distance_to(Geometry2D.get_closest_point_to_segment(sign_at, a, b)) < 1.1
			_slom_street_foot(width, five, tower, sign_face)
		elif out.dot(SLOM_YARD) > 0.74 and height >= 50.0 and width > 10.0:
			var u := width * 0.78
			kit_face(0.17)
			kit_stair_strip(u, _g + 4.56, top - 2.15, 0.48, SLOM_FRAME, PAL_GLASS_STEEL, 3.0, true)
			kit_face(0.0)
			kit_display_window(u, _g + 0.17, _g + 3.85, 1.12, SLOM_FRAME, PAL_GLASS_STEEL, true, true)


func _slom_street_foot(width: float, five: bool, tower: bool, sign_face: bool) -> void:
	var wall := S5_WALL if five else S7_WALL
	var bays := maxi(1, roundi((width - 0.42) / 4.1))
	var pitch := (width - 0.42) / bays
	var entry := floori(bays * 0.5)
	kit_night("retail")
	for k in bays:
		var u := 0.21 + pitch * (k + 0.5)
		if k == entry:
			kit_display_window(u, _g + 0.16, _g + 3.92, pitch * 0.40, SLOM_FRAME, PAL_GLASS_STEEL, true, true)
			if width > 8.0:
				kit_canopy(u, _g + 3.98, pitch * 0.44, 0.93 if tower else 0.72, SLOM_FRAME, wall, false, false)
		else:
			var fascia := (Color("#683444") if five else Color("#9d824a")) if k == 0 else PAL_DARK_STEEL
			kit_shopfront(u, _g + 0.12, _g + 3.55, pitch * 0.42, SLOM_FRAME, PAL_GLASS_STEEL, fascia, Color.TRANSPARENT, true)
			if sign_face and k == 0:
				kit_face(0.04)
				kit_letters("PIEKARNIA" if five else "SKLEP", u, _g + 3.75, 0.22, PAL_WHITE_STONE, M_LAMP)
				kit_face(0.0)


func _slom_garage(ring: PackedVector2Array, top: float, five: bool) -> void:
	var best := -1
	var best_score := 0.0
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var score := a.distance_to(b) * maxf(out.dot(SLOM_WEST if five else SLOM_YARD), 0.0)
		if score > best_score:
			best = i
			best_score = score
	if best < 0 or best_score < 3.5:
		return
	var a := ring[best]
	var b := ring[(best + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	var u := width * (0.67 if five else 0.5)
	var hw := minf(2.9 if five else 2.6, width * 0.26)
	kit_gateway(u, _g - 0.13, 2.68, hw, PAL_IRON, false)
	kit_ledge(u - hw - 0.22, u + hw + 0.22, _g + 2.68, 0.18, PAL_DARK_STEEL, 0.17)
	kit_joints(0.13, width - 0.13, _g + 2.97, top - 0.18, 2.7, 1.18, SLOM_FRAME)
	kit_face(0.04)
	kit_edge_line(Vector2(u - hw + 0.24, _g + 2.57), Vector2(u + hw - 0.24, _g + 2.57), Color("#aeabb0"), 0.08)


func _slom_garden(ring: PackedVector2Array, top: float, play: bool) -> void:
	for grass: PackedVector2Array in Geometry2D.offset_polygon(ring, -1.25):
		if _area(grass) > 4.0:
			_cap(grass, top + 0.04, SLOM_DECK)
	var edge := _inflancka_long_edge(ring)
	var width := kit_front_out(edge[0], edge[1], _out(ring, edge[0], edge[1]))
	var count := clampi(roundi(width / 5.7), 2, 6)
	for k in count:
		var u := width * (k + 1) / (count + 1.0)
		if _inflancka_rect_in_ring(Rect2(u - 1.28, -2.85, 2.56, 1.25), ring):
			kit_hedge_planter(u, -2.22, top + 0.04, Vector2(2.5, 1.2), PAL_GREY_STONE, SLOM_GREEN)
	if play:
		var court := Rect2(width * 0.6 - 2.4, -9.4, 4.8, 4.9)
		if _inflancka_rect_in_ring(court, ring):
			kit_play_deck(court.get_center(), top + 0.04)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var w := kit_front_out(a, b, _out(ring, a, b))
		if w >= 2.1:
			kit_face(-0.14)
			kit_railing(0.14, w - 0.14, top + 0.08, top + 1.13, PAL_DARK_STEEL, 1.15, 0.046)


func _slom_stair(ring: PackedVector2Array) -> void:
	var foot := Vector2(-2069.71, -2532.02)
	var landing := Vector2(-2075.43, -2552.54)
	_mode = M_STONE
	kit_stair_flight(foot, landing, _g + 0.12, _g + 7.6, 2.72, 43, PAL_PALE_CONCRETE,
			StairSide.CLOSED, StairSide.CLOSED, 0.95, S5_WALL, _g - 0.15, 1)
	_collide(ring)


# --- Ośrodek Sportowy Inflancka 8 --------------------------------------------
## Ośrodek Sportowy Inflancka 8, across Inflancka from the estate (F, 2026-11-07: "the centre of
## Muranów where the pools are"), from F's row K09: the GUGiK ortho (georeferenced, 0.15 m a
## pixel, it matches OSM's lap pool to under a metre), the 2018 oblique and five 2022 summer
## photos. The white air dome over the indoor pool (OSM's 14 m `building` outline), the yellow
## deck with three round leisure pools (a pale one, one with a red-brown painted floor, a deep
## blue one), the 25 m lap pool with its lanes on a sand-yellow deck, the slide tower with a red
## chute and a green spiral, and a beach volleyball court.
const IP_DOME_AT := Vector2(-2336.0, -2370.0)
const IP_DOME_H := 11.0
const IP_DOME_WALL := 1.1
const IP_DECK_H := 0.35                # the decks stand this far over the ground
const IP_LEISURE := [Vector2(-2325.9, -2413.8), Vector2(-2304.5, -2427.4), Vector2(-2289.8, -2400.6), Vector2(-2311.3, -2389.3)]
## The round pools: centre, radius, water colour.
const IP_ROUND := [[Vector2(-2310.3, -2415.2), 4.2, Color("#8fd0e2")], [Vector2(-2309.2, -2405.0), 6.4, Color("#8fd0e2")],
		[Vector2(-2299.3, -2406.1), 6.2, Color("#7fcbe4")]]
const IP_LAP := [Vector2(-2294.6, -2381.9), Vector2(-2271.4, -2393.5), Vector2(-2265.5, -2381.8), Vector2(-2288.7, -2370.2)]
const IP_SPIRAL := Vector2(-2255.8, -2385.8)
const IP_CHUTE_END := Vector2(-2258.0, -2377.6)
const IP_SAND := Vector2(-2220.5, -2374.5)
const IP_DOME := Color("#eef0ec")
const IP_DOME_BASE := Color("#c9c7c0")
const IP_DECK := Color("#d39a62")
const IP_LAP_DECK := Color("#cf9660")
const IP_RIM := Color("#e8eeee")
const IP_RING := Color("#2f86c8")
const IP_WATER := Color("#41c3e6")
const IP_LANE := Color("#1d5fa8")
const IP_RED := Color("#d8343a")
const IP_GREEN := Color("#3fa66a")
const IP_STEEL := Color("#9aa1a6")
const IP_SANDC := Color("#dccb9d")


func _find_inflancka_pools() -> void:
	var dome := _outline_at(IP_DOME_AT)
	var zone: Array = []
	if dome.size() >= 3:
		zone.append_array(_inflancka_outline_zones(dome))
		zone.append(_largest(Geometry2D.offset_polygon(dome, 1.5, Geometry2D.JOIN_MITER)))
	zone.append(PackedVector2Array(IP_LEISURE))
	zone.append(_ip_lap_deck())
	zone.append(_ip_circle(IP_SAND, 10.5, 8))
	_add_site("inflancka_pools", zone)
	if sites.is_empty() or sites[-1]["key"] != "inflancka_pools":
		return
	sites[-1]["dome"] = dome
	for plan: PackedVector2Array in [PackedVector2Array(IP_LEISURE), _ip_lap_deck()]:
		var grown := _largest(Geometry2D.offset_polygon(plan, 1.5, Geometry2D.JOIN_MITER))
		tree_free.append([grown, 0.0, _box_of([grown])])
	tree_free.append([IP_SPIRAL, 5.0])
	tree_free.append([IP_SAND, 10.0])


## The lap pool's deck: the pool grown 3.5 m, and 6 m more on the slide's end.
func _ip_lap_deck() -> PackedVector2Array:
	var p := PackedVector2Array(IP_LAP)
	var u := (p[1] - p[0]).normalized()       # along the pool, towards the slide
	var v := (p[3] - p[0]).normalized()
	var m := 3.5
	return PackedVector2Array([p[0] - u * m - v * m, p[1] + u * (m + 6.0) - v * m, p[2] + u * (m + 6.0) + v * m, p[3] - u * m + v * m])


static func _ip_circle(c: Vector2, r: float, sides := 28) -> PackedVector2Array:
	var out := PackedVector2Array()
	for k in sides:
		var t := TAU * k / sides
		out.append(c + Vector2(cos(t), sin(t)) * r)
	return out


func _build_inflancka_pools(site: Dictionary) -> void:
	kit_night("public_dark")
	var leisure := PackedVector2Array(IP_LEISURE)
	_g = _ground_under(leisure)
	var g := _g
	_mode = M_STONE
	# The decks are low slabs (IP_DECK_H) so the park's pitch and grass under them never show
	# through; on the leisure deck the three round pools: a blue ring, then the water.
	var top := g + IP_DECK_H
	_prism(leisure, g - 0.3, top, IP_DECK.darkened(0.15), IP_DECK, M_STONE, M_STONE)
	for r: Array in IP_ROUND:
		_cap(_ip_circle(r[0], float(r[1]) + 0.35), top + 0.03, IP_RING)
	for r: Array in IP_ROUND:
		_cap(_ip_circle(r[0], float(r[1])), top + 0.06, r[2])
	# The lap pool: the deck, a white rim, the water and five lane lines.
	var lap := PackedVector2Array(IP_LAP)
	_prism(_ip_lap_deck(), g - 0.3, top, IP_LAP_DECK.darkened(0.15), IP_LAP_DECK, M_STONE, M_STONE)
	var rim := Geometry2D.offset_polygon(lap, 0.45, Geometry2D.JOIN_MITER)
	if not rim.is_empty():
		_cap(rim[0], top + 0.03, IP_RIM)
	_cap(lap, top + 0.06, IP_WATER)
	var u := lap[1] - lap[0]
	var v := lap[3] - lap[0]
	for k in range(1, 6):
		var s := float(k) / 6.0
		var a := lap[0] + v * s + u.normalized() * 1.5
		var b := lap[1] + v * s - u.normalized() * 1.5
		var w := v.normalized() * 0.12
		_cap(PackedVector2Array([a - w, b - w, b + w, a + w]), top + 0.095, IP_LANE)
	# The beach volleyball court (turned with the lap pool), a low sand bed; the playground's
	# sand circle is OpenStreetMap's own.
	var cu := u.normalized()
	var cv := v.normalized()
	var court := PackedVector2Array([IP_SAND - cu * 9.0 - cv * 4.5, IP_SAND + cu * 9.0 - cv * 4.5, IP_SAND + cu * 9.0 + cv * 4.5,
			IP_SAND - cu * 9.0 + cv * 4.5])
	if Geometry2D.is_polygon_clockwise(court):
		court.reverse()
	# The court lies higher than the pools: its own ground, or the lawn covers it.
	g = _mean_ground(court) + 0.15
	_prism(court, g - 0.6, g + 0.2, IP_SANDC.darkened(0.2), IP_SANDC, M_STONE, M_STONE)
	_collide_span(court, g - 1.0, g + 0.5)
	for sgn: float in [-1.0, 1.0]:
		var post := IP_SAND + cv * 4.8 * sgn
		_beam(Vector3(post.x, g, post.y), Vector3(post.x, g + 2.5, post.y), 0.1, IP_STEEL)
	var n0 := IP_SAND - cv * 4.8
	var n1 := IP_SAND + cv * 4.8
	_beam(Vector3(n0.x, g + 2.35, n0.y), Vector3(n1.x, g + 2.35, n1.y), 0.06, Color("#f4f4f0"), false)
	g = _g
	_ip_deck_edges(leisure, _ip_lap_deck(), top)
	_ip_slide(g)
	_ip_dome(site.get("dome", PackedVector2Array()))


## The slide tower: four posts and a deck at 6.5 m, the red chute down to the end of the strip
## by the lap pool and the green spiral wound round the tower down to the splash basin.
func _ip_slide(g: float) -> void:
	var c := IP_SPIRAL
	var h := 6.5
	for k in 4:
		var p := c + Vector2(cos(TAU * k / 4.0 + 0.4), sin(TAU * k / 4.0 + 0.4)) * 1.3
		_beam(Vector3(p.x, g, p.y), Vector3(p.x, g + h + 1.0, p.y), 0.2, IP_STEEL)
	_prism(_ip_circle(c, 1.6, 8), g + h - 0.15, g + h, IP_STEEL, IP_STEEL.darkened(0.1), M_STONE, M_STONE)
	# The red straight chute.
	var top := c + (IP_CHUTE_END - c).normalized() * 1.6
	_beam(Vector3(top.x, g + h, top.y), Vector3(IP_CHUTE_END.x, g + 0.6, IP_CHUTE_END.y), 1.0, IP_RED)
	# The green spiral: 1.5 turns at 3.3 m, from the deck down to 1 m.
	var steps := 18
	var prev := Vector3.INF
	for k in steps + 1:
		var t := float(k) / steps
		var ang := 0.4 + t * TAU * 1.5
		var p := c + Vector2(cos(ang), sin(ang)) * 3.3
		var y := g + lerpf(h, 1.0, t)
		var here := Vector3(p.x, y, p.y)
		if prev != Vector3.INF:
			_beam(prev, here, 0.9, IP_GREEN)
		prev = here
	_cap(_ip_circle(c + Vector2(cos(0.4 + TAU * 1.5), sin(0.4 + TAU * 1.5)) * 5.0, 1.6, 12), g + IP_DECK_H + 0.06, IP_WATER)
	_collide(_ip_circle(c, 3.7, 8))  # round the spiral, not only its posts


## The air dome over the indoor pool: a concrete kerb round OSM's outline, then a cushion over
## the outline's turned rectangle, rising IP_DOME_H with rounded shoulders (a superellipse).
func _ip_dome(outline: PackedVector2Array) -> void:
	var poly := _simplify(outline, 1.0)
	if poly.size() < 3:
		return
	_g = _ground_under(poly)
	var g := _g
	var axis := Vector2.ZERO
	for i in poly.size():
		var e := poly[(i + 1) % poly.size()] - poly[i]
		if e.length() > axis.length():
			axis = e
	axis = axis.normalized()
	var across := Vector2(-axis.y, axis.x)
	var c := _centre(poly)
	var hu := 0.0
	var hv := 0.0
	for q in poly:
		hu = maxf(hu, absf((q - c).dot(axis)))
		hv = maxf(hv, absf((q - c).dot(across)))
	hu -= 0.4
	hv -= 0.4
	var ring := PackedVector2Array([c - axis * hu - across * hv, c + axis * hu - across * hv, c + axis * hu + across * hv,
			c - axis * hu + across * hv])
	_prism(ring, g - 0.3, g + IP_DOME_WALL, IP_DOME_BASE, Color(0, 0, 0, 0), M_STONE)
	var nu := 20
	var nv := 14
	var base := g + IP_DOME_WALL
	var pts: Array = []
	for i in nu + 1:
		var row: Array = []
		var s := -1.0 + 2.0 * i / nu
		for j in nv + 1:
			var t := -1.0 + 2.0 * j / nv
			var hgt := IP_DOME_H * pow(maxf(0.0, 1.0 - pow(absf(s), 4.0)), 0.25) * pow(maxf(0.0, 1.0 - pow(absf(t), 3.0)), 0.33)
			var p := c + axis * hu * s + across * hv * t
			row.append(Vector3(p.x, base + hgt, p.y))
		pts.append(row)
	for i in nu:
		for j in nv:
			var a: Vector3 = pts[i][j]
			var b: Vector3 = pts[i + 1][j]
			var d: Vector3 = pts[i + 1][j + 1]
			var e: Vector3 = pts[i][j + 1]
			var nrm := (d - a).cross(b - e).normalized()
			if nrm.y < 0.0:
				nrm = -nrm
			# A faint quilting: every other cell a shade darker.
			var col := IP_DOME.darkened(0.035) if j % 2 == 0 else IP_DOME
			_quad(a, b, d, e, nrm, col)
	_ip_entrance(ring, g)
	_collide_tall(ring)


## The outdoor deck remains dark when closed. Low metal rails all round stop the deck edge reading as
## paving, and stop a car.
func _ip_deck_edges(leisure: PackedVector2Array, lap: PackedVector2Array, top: float) -> void:
	for deck: PackedVector2Array in [leisure, lap]:
		for i in deck.size():
			var a := deck[i]
			var b := deck[(i + 1) % deck.size()]
			var width := kit_front_out(a, b, _out(deck, a, b))
			kit_face(-0.22)
			kit_railing(0.42, width - 0.42, top, top + 0.95, IP_STEEL.darkened(0.34), 1.75, 0.045)
		_collide_span(deck, top - 1.5, top + 0.95)


## The doors and small air plant sit on the dome's low curb, keeping the fabric crown clear.
func _ip_entrance(ring: PackedVector2Array, g: float) -> void:
	var face := _edge_facing(ring, Vector2(1.0, 0.75).normalized(), 5.0)
	var a := ring[face]
	var b := ring[(face + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	var u := width * 0.58
	var shell := _rect(u, 1.26, 2.96, 1.5)
	_prism(shell, g - 0.25, g + 2.9, IP_DOME_BASE, PAL_ROOF_GREY, M_STONE, M_STONE)
	kit_face(2.76)
	kit_display_window(u, g + 0.16, g + 2.62, 1.92, PAL_DARK_STEEL, PAL_GLASS_PALE, true, true)
	kit_canopy(u, g + 2.65, 2.34, 0.9, IP_RIM, IP_DOME_BASE, false, false)
	kit_face(2.81)
	kit_edge_line(Vector2(u - 1.71, g + 2.58), Vector2(u + 1.71, g + 2.58), Color("#bbb9a7"), 0.072)
	kit_face(0.0)
	_collide(shell)
	kit_cooling_row(width * 0.25, 0.96, g + 0.04, 2, 1.6, Vector2(1.25, 0.95), IP_STEEL)
	_collide_low(_rect(width * 0.25, 0.96, 1.5, 0.5), 1.1)

