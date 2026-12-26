extends "res://scripts/landmarks/shared.gd"
## The two residential slabs across Wspólna and the office behind No. 85. The plans live here
## because No. 87 is missing from the map and the prebuilt city needs the same shapes as runtime.

## The measured outline, starting at the Żurawia end. The last
## point moves 0.81 m to the seam at 11145. The other yard parts stand across open gaps.
const M87_PLAN: Array[Vector2] = [
	Vector2(-801.1, 689.4), Vector2(-784.4, 685.2), Vector2(-755.9, 764.1), Vector2(-774.0, 769.6),
	Vector2(-777.6, 759.0), Vector2(-771.3, 756.3), Vector2(-778.2, 742.0), Vector2(-777.2, 738.6),
	Vector2(-780.7, 734.7), Vector2(-786.8, 719.6), Vector2(-791.3, 702.4), Vector2(-798.36, 704.77),
]
## Building 1567, retaining the street setbacks and the party-wall cuts around part 1573.
const M85_PLAN: Array[Vector2] = [
	Vector2(-768.0, 788.0), Vector2(-749.8, 782.5), Vector2(-732.8, 825.4), Vector2(-733.8, 825.9),
	Vector2(-730.0, 836.0), Vector2(-728.5, 835.5), Vector2(-721.5, 854.8), Vector2(-722.9, 855.6),
	Vector2(-718.8, 867.1), Vector2(-735.0, 872.7), Vector2(-739.3, 860.9), Vector2(-734.3, 858.9),
	Vector2(-735.2, 856.4), Vector2(-731.2, 855.0), Vector2(-740.3, 830.0), Vector2(-744.6, 831.4),
	Vector2(-752.2, 810.8), Vector2(-757.0, 798.1), Vector2(-763.6, 800.4),
]
const SLAB_BASE := 4.05
const SLAB_FLOOR := 2.64
const SLAB_ROWS := 10
const SLAB_TOP := 30.9
## Paint and rails from the avenue street photos. Neutral felt comes from the roof views.
const M87_WALL := Color("#c7c3b7")
const M85_WALL := Color("#d4d0c4")
const SLAB_WHITE := Color("#eceae2")
const SLAB_FOOT := Color("#a5a39a")
const SLAB_FELT := Color("#777a7b")
const SLAB_RAILS: Array[Color] = [
	Color("#7c8981"), Color("#9b9e92"), Color("#6c838d"), Color("#aaa698"), Color("#68756d"),
]
## From Wspólna toward Żurawia: repeated narrow casements beside wider balcony bays.
const M87_STREET: Array[float] = [
	1.15, 0.8, 0.8, 1.15, 1.05, 0.8, 1.2, 0.85, 1.12, 0.85, 0.85, 1.16,
	1.06, 0.82, 1.18, 0.85, 0.84, 1.18, 0.86, 1.1, 0.85, 0.85, 1.15, 0.86,
]
const M85_STREET: Array[float] = [1.05, 0.85, 0.85, 1.17, 1.15, 0.8, 1.09, 0.8, 1.15, 0.82, 0.82, 1.16, 0.88]
const M85_SHORT_STREET: Array[float] = [1.05, 0.88, 1.15]
const M87_BALCONY_AXES: Array[int] = [0, 1, 3, 4, 5, 7, 8, 9, 10, 12, 13, 14, 15, 17, 18, 19, 20, 22, 23]
const M85_BALCONY_AXES: Array[int] = [0, 1, 3, 4, 5, 6, 7, 8, 9, 11, 12]
const M87_SHOPS: Array[int] = [1, 2, 3, 4, 5]
const M85_SHOPS: Array[int] = [1, 3, 5, 7]
const M87_HATCH_AXES: Array[float] = [7.1, 15.1, 23.6, 31.2, 39.4, 47.6, 56.0, 65.9, 75.7]
const M85_HATCH_AXES: Array[float] = [5.8, 13.4, 21.4, 30.6, 38.7, 46.8, 56.1, 64.6, 72.2, 82.5, 87.4]

## Office plans in metres along and across Wspólna, aligned to the long walls of building 416.
## A low curved sweep faces the yard, below the two stepped office levels.
const WSP_ORIGIN := Vector2(-812.0, 817.0)
const WSP_EAST := Vector2(0.956, -0.293)
const WSP_SOUTH := Vector2(0.293, 0.956)
const WSP_BASE: Array[Vector2] = [
	Vector2(0.4, 0.2), Vector2(29.55, 0.55), Vector2(29.55, 33.08), Vector2(23.09, 33.12),
	Vector2(23.28, 42.47), Vector2(-15.72, 41.86), Vector2(-15.72, 33.44), Vector2(1.07, 33.64),
	Vector2(0.14, 30.0), Vector2(-0.47, 25.95), Vector2(-0.35, 21.73), Vector2(-0.02, 17.84),
	Vector2(0.74, 13.87), Vector2(1.37, 11.62), Vector2(0.36, 11.61),
]
const WSP_MIDDLE: Array[Vector2] = [
	Vector2(0.55, 0.42), Vector2(29.34, 0.78), Vector2(29.35, 32.82), Vector2(22.84, 32.86),
	Vector2(23.0, 42.17), Vector2(-15.47, 41.58), Vector2(-15.47, 33.70), Vector2(5.58, 33.94),
	Vector2(5.58, 11.28), Vector2(0.55, 11.28),
]
const WSP_LOW := 6.5
const WSP_MID := 22.95
const WSP_TOP := 29.45
## Light grey wings and dark ribbons from the street approach, with green-grey deck felt
## and a slightly darker plant roof from the orbits.
const WSP_PLINTH := Color("#969999")
const WSP_WALL := Color("#c7c8c3")
const WSP_EDGE := Color("#e4e4dd")
const WSP_GLASS := Color("#353f48")
const WSP_FELT := Color("#53716b")


## Join the street roof's two ends to the upper outline so the shop base has one closed perimeter.
func _m87_base(shop: bool) -> PackedVector2Array:
	var a := M87_PLAN[1]
	var b := M87_PLAN[2]
	var start := a.lerp(b, 0.17)
	var end := a.lerp(b, 0.84)
	var out := Vector2(b.y - a.y, a.x - b.x).normalized() * 3.0
	var strip := PackedVector2Array([start, start + out, end + out, end])
	if shop:
		return strip
	var foot := PackedVector2Array(M87_PLAN.slice(0, 2))
	foot.append_array(strip)
	foot.append_array(PackedVector2Array(M87_PLAN.slice(2)))
	return foot


## The office frame makes the three terrace levels and the plant independent of map data.
func _wsp_ring(plan: Array[Vector2]) -> PackedVector2Array:
	var ring := PackedVector2Array()
	for p: Vector2 in plan:
		ring.append(WSP_ORIGIN + p.x * WSP_EAST + p.y * WSP_SOUTH)
	return ring


func _wsp_rect(e0: float, s0: float, e1: float, s1: float) -> PackedVector2Array:
	return _wsp_ring([Vector2(e0, s0), Vector2(e1, s0), Vector2(e1, s1), Vector2(e0, s1)])


func _wsp_drum() -> PackedVector2Array:
	return _circle(WSP_ORIGIN - 14.50 * WSP_EAST + 35.30 * WSP_SOUTH, 2.38, 16)


## These are quiet houses. Their exact plans remove the two old geometry runs while
## keeping the courtyard neighbors. The footprint of the missing slab also excludes ground clutter.
func _find_marszalkowska_slabs() -> void:
	var foot := _m87_base(false)
	_add_site("marszalkowska_87", [foot])
	sites[-1]["quiet"] = true
	var box := _box_of([foot])
	tree_free.append([foot, 0.0, box])
	parked_free.append([foot, box])
	prop_free.append([foot, box])
	site_free.append([foot, box])

	_add_site("marszalkowska_85", [PackedVector2Array(M85_PLAN)])
	sites[-1]["quiet"] = true
	sites[-1]["replaces_photo_fronts"] = ["b1567"]

	_add_site("wspolna_47", [_wsp_ring(WSP_BASE), _wsp_drum()])
	sites[-1]["quiet"] = true
	sites[-1]["replaces_photo_fronts"] = ["30241272"]


## The same floor heights and kit parts give the two houses their family resemblance.
## The avenue rhythm, passage ends, yard returns and roof equipment follow each house.
func _build_marsz_slab(north: bool) -> void:
	var ring := PackedVector2Array(M87_PLAN if north else M85_PLAN)
	var foot := _m87_base(false) if north else ring
	var wall := M87_WALL if north else M85_WALL
	_g = _ground_under(foot)
	var base := _g + SLAB_BASE
	var top := _g + SLAB_TOP
	_prism(foot, _g - 0.85, base, SLAB_FOOT, Color.TRANSPARENT, M_STONE)
	_collide_span(foot, _g - 1.0, base)
	_collide_span(ring, base, top + 0.30)
	if north:
		_cap(_m87_base(true), base, SLAB_FELT)
	_slab_shops(foot, M87_SHOPS if north else M85_SHOPS)

	for edge: int in ring.size():
		var width := _mh_front(ring, edge)
		kit_flat(6.0)
		if (north and edge == 2) or (not north and edge == 5):
			_slab_gallery(width, wall, north)
			continue
		_wall(_o, _w(width, 0.0), base, top, _b, wall)
		if edge == 1:
			_slab_avenue(width, wall, M87_STREET if north else M85_STREET,
					M87_BALCONY_AXES if north else M85_BALCONY_AXES)
		elif not north and edge in [3, 7]:
			_slab_avenue(width, wall, M85_SHORT_STREET, [])
		elif edge == 0 or (not north and edge == 8):
			var bays := kit_rhythm(1.2, width - 1.2, [1.0, 0.95, 1.0, -0.35, 1.0])
			for floor_index: int in SLAB_ROWS:
				var sill := base + floor_index * SLAB_FLOOR + 0.91
				for u: float in bays:
					kit_casement(u, sill, 1.22, 0.58, SLAB_WHITE, PAL_GLASS_DARK, Bars.MULLION, false)
		else:
			_slab_court(width, wall, edge, north)
	_cap(ring, top, SLAB_FELT)
	_ring_slab(ring, top - 0.32, top + 0.02, 0.12, SLAB_WHITE.darkened(0.10))
	_slab_roof(ring, north)


## The stores below No. 87 turn onto the faces of the projection. The shops at No. 85
## stay in the line of the wall. A few lit bays remain after the other stores close.
func _slab_shops(foot: PackedVector2Array, edges: Array[int]) -> void:
	for edge: int in edges:
		var width := _mh_front(foot, edge, "retail_podium")
		kit_use(Use.RETAIL)
		kit_shop_band(0.23, width - 0.23, _g + 0.42, _g + 3.21, 2.87, PAL_GLASS_STEEL, 0.23)
		kit_ledge(0.10, width - 0.10, _g + 3.27, 0.49, SLAB_WHITE.darkened(0.18), 0.10)
		kit_ledge(0.10, width - 0.10, _g + 0.16, 0.19, PAL_GREY_GRANITE, 0.08)


## Small casements above the shops, with balcony doors and rails alternating by floor and bay.
func _slab_avenue(width: float, wall: Color, rhythm: Array[float], balcony_axes: Array[int]) -> void:
	var bays := kit_rhythm(0.76, width - 0.76, rhythm)
	for floor_index: int in SLAB_ROWS:
		var y := _g + SLAB_BASE + floor_index * SLAB_FLOOR
		for i: int in bays.size():
			var u := bays[i]
			if i in balcony_axes and (i + floor_index) % 2 == 0:
				var rail := SLAB_RAILS[(i + 3 * floor_index) % SLAB_RAILS.size()]
				kit_casement(u, y + 0.12, 2.0, 0.56, SLAB_WHITE, PAL_GLASS_DARK, Bars.MULLION, false)
				kit_balcony_run(u - 0.99, u + 0.99, y + 0.06, Rail.SCREEN, rail, SLAB_WHITE.darkened(0.09), 0.87)
			else:
				var bars := Bars.MULLION if rhythm[i] >= 1.0 else Bars.NONE
				kit_casement(u, y + 0.94, 1.16, 0.63, SLAB_WHITE, PAL_GLASS_DARK, bars, false)
	kit_shade(0.16, width - 0.16, _g + SLAB_TOP - 0.35, 0.23, wall)


## Keep the empty width of the Wspólna end strip and the white piers of the south loggia tower.
## Each recess has cheeks, a ceiling and a floor, visible even from above at the driving camera.
func _slab_gallery(width: float, wall: Color, north: bool) -> void:
	var count := 2 if north else 3
	var start := width * (0.12 if north else 0.16)
	var end := width * (0.68 if north else 0.85)
	var step := (end - start) / count
	var base := _g + SLAB_BASE
	var top := _g + SLAB_TOP
	var deep := -1.50
	_wall(_o, _w(start, 0.0), base, top, _b, SLAB_WHITE if north else wall)
	_wall(_w(end, 0.0), _w(width, 0.0), base, top, _b, SLAB_WHITE if north else wall)
	_wall(_w(start, 0.0), _w(end, 0.0), base + SLAB_ROWS * SLAB_FLOOR, top, _b, SLAB_WHITE)
	for col: int in count:
		var u0 := start + col * step
		var u1 := u0 + step - 0.21
		_wall(_w(u1, 0.0), _w(u0 + step, 0.0), base, base + SLAB_ROWS * SLAB_FLOOR, _b, SLAB_WHITE)
		for floor_index: int in SLAB_ROWS:
			var y := base + floor_index * SLAB_FLOOR
			var ceil_y := y + SLAB_FLOOR - 0.20
			_wall(_w(u0, 0.0), _w(u1, 0.0), ceil_y, y + SLAB_FLOOR, _b, SLAB_WHITE)
			var soffit := PackedVector2Array([_w(u0, deep), _w(u1, deep), _w(u1, 0.0), _w(u0, 0.0)])
			_soffit(soffit, ceil_y, wall.darkened(0.26))
			var mid := (u0 + u1) * 0.5
			kit_deep_loggia(u0, u1, y, ceil_y, 0.0, deep, wall.darkened(0.30),
					SLAB_WHITE.darkened(0.15), PAL_GLASS_DARK, _lit_flat(mid, y + 0.24))
			kit_face(deep - 0.025)
			var rail := SLAB_RAILS[(col + floor_index * 2) % SLAB_RAILS.size()]
			kit_balcony_run(u0 + 0.03, u1 - 0.03, y, Rail.SCREEN, rail, SLAB_WHITE, -deep + 0.065)
			kit_face(0.0)
	if not north:
		for floor_index: int in SLAB_ROWS:
			var sill := base + floor_index * SLAB_FLOOR + 0.91
			for u: float in [start * 0.49, lerpf(end, width, 0.51)]:
				kit_casement(u, sill, 1.19, 0.63, SLAB_WHITE, PAL_GLASS_DARK, Bars.MULLION, false)


## Courtyard glazing has less trim than the street face. Only the open lengths carry projecting
## stacks, and the middle of each long wall is kept clear for a vertical stair strip.
func _slab_court(width: float, wall: Color, edge: int, north: bool) -> void:
	if width < 4.1:
		return
	var stacked := edge in ([5, 8, 9] if north else [9, 15, 16])
	var stair := edge in ([8, 9] if north else [15, 16])
	var bays := kit_rhythm(0.75, width - 0.75, [1.09, 0.87, -0.72, 0.88, 1.03] if stair else
			([1.04, 0.87, 1.16, 0.9] if width > 11.0 else [1.0, 0.96]))
	var base := _g + SLAB_BASE
	for floor_index: int in SLAB_ROWS:
		var y := base + floor_index * SLAB_FLOOR
		kit_panes(bays, [y + 0.91], 1.19, 1.19, PAL_GLASS_DARK)
		if stacked:
			var u := bays[0]
			kit_balcony_run(u - 0.99, u + 0.99, y + 0.06, Rail.SCREEN, SLAB_RAILS[1],
					SLAB_WHITE.darkened(0.11), 1.03)
	if stair:
		kit_use(Use.LOBBY)
		var u := width * 0.503
		kit_stair_strip(u, base + 0.63, _g + SLAB_TOP - 0.55, 0.40, wall.darkened(0.13),
				PAL_GLASS_STEEL, SLAB_FLOOR, true)
		kit_lobby(u - 0.63, u + 0.63, 2.65, PAL_GLASS_STEEL)


## Short transverse hatch housings break up the long felt roofs, with a few squat access boxes.
func _slab_roof(ring: PackedVector2Array, north: bool) -> void:
	var origin := ring[1]
	var along := (ring[2 if north else 8] - origin).normalized()
	var across := Vector2(-along.y, along.x)
	var top := _g + SLAB_TOP
	var rows: Array = []
	var vents := M87_HATCH_AXES if north else M85_HATCH_AXES
	for i: int in vents.size():
		rows.append(["box", vents[i], 6.65 + 0.52 * (i % 3), 0.46, 2.25 + 0.27 * (i % 2), 0.46])
	rows.append(["pale", 27.9 if north else 43.9, 7.65, 1.25, 1.52, 0.87])
	rows.append(["box", 70.9 if north else 76.8, 6.0, 1.02, 1.31, 0.72])
	_roof_rows(ring, origin, along, across, func(_p: Vector2) -> float: return top, rows)


## The low volume preserves the curved court edge. Each higher ring steps back to leave a green
## terrace, and the broad main bar finishes above the rounded stair wing.
func _build_wspolna_47(_site: Dictionary) -> void:
	var foot := _wsp_ring(WSP_BASE)
	var mid := _wsp_ring(WSP_MIDDLE)
	var head := _wsp_rect(5.76, 1.01, 29.13, 32.54)
	_g = _ground_under(foot)
	_prism(foot, _g - 0.85, _g + WSP_LOW, WSP_PLINTH, WSP_FELT, M_STONE, M_STONE)
	_collide_span(foot, _g - 1.0, _g + WSP_LOW + 0.31)
	_wsp_base(foot)
	_wsp_tier(mid, WSP_LOW, WSP_MID, 5, true)
	_wsp_tier(head, WSP_MID, WSP_TOP, 2, false)
	_wsp_stair()
	_wsp_roof(head)


## Keep the lower ribbons in shade, with a larger opening to the Wspólna lobby.
func _wsp_base(foot: PackedVector2Array) -> void:
	for edge: int in foot.size():
		var width := _mh_front(foot, edge, "office_rows")
		if width > 1.7:
			kit_ribbon(0.26, width - 0.26, _g + 4.13, 1.46, 2.74, WSP_GLASS, WSP_GLASS)
		if edge == 0:
			kit_ribbon(0.48, width * 0.42, _g + 0.89, 2.11, 2.83, WSP_GLASS, WSP_GLASS)
			kit_ribbon(width * 0.58, width - 0.48, _g + 0.89, 2.11, 2.83, WSP_GLASS, WSP_GLASS)
			kit_lobby(width * 0.43, width * 0.57, 2.73, PAL_GLASS_STEEL, true)
		elif width > 7.0:
			kit_ribbon(0.48, width - 0.48, _g + 0.89, 2.11, 2.83, WSP_GLASS, WSP_GLASS)
	_ring_slab(foot, _g + WSP_LOW - 0.24, _g + WSP_LOW + 0.03, 0.09, WSP_EDGE)


## The light bands wrap the terraces. The broad east return has individual punched panes under
## the top terrace while the front and west wing read as horizontal dark ribbons.
func _wsp_tier(ring: PackedVector2Array, low: float, high: float, floors: int, middle: bool) -> void:
	var y0 := _g + low
	var top := _g + high
	var step := (high - low) / floors
	_prism(ring, y0, top, WSP_WALL, WSP_FELT, M_STONE, M_STONE)
	_collide_span(ring, y0, top + 0.30)
	if middle:
		var width := _mh_front(ring, 0, "office_rows")
		kit_proud_block(0.18, 4.17, 0.19, y0 + 0.04, top - 0.33, WSP_WALL.lerp(SLAB_FOOT, 0.35))
		kit_proud_block(width - 4.62, width - 0.18, 0.19, y0 + 0.04, top - 0.33, WSP_WALL.lerp(SLAB_FOOT, 0.29))
	for floor_index: int in floors:
		var y := y0 + floor_index * step
		_ring_slab(ring, y + 0.23, y + 0.60, 0.13, WSP_EDGE)
		for edge: int in ring.size():
			var width := _mh_front(ring, edge, "office_rows")
			var left := 0.45
			var right := width - 0.45
			if middle and edge == 4:
				right -= 2.75
			if middle and edge == 6:
				left += 2.75
			if edge == 0:
				var jamb := 4.22 if middle else 3.07
				kit_ribbon(jamb + 0.43, width - jamb - 0.60, y + 0.98, 1.57, 2.28, WSP_GLASS, WSP_GLASS)
				kit_face(0.19 if middle else 0.0)
				kit_panes([left + 0.89, left + 2.42, right - 0.84, right - 2.37],
						[y + 1.06], 0.96, 1.38, WSP_GLASS)
			elif middle and edge == 1:
				kit_panes(kit_rhythm(left, right, [1, 0.92, 1, 0.92, 1, 0.92, 1, 0.92, 1]),
						[y + 0.99], 1.46, 1.43, WSP_GLASS)
			else:
				kit_ribbon(left, right, y + 0.98, 1.57, 2.28, WSP_GLASS, WSP_GLASS)
	_ring_slab(ring, top - 0.28, top + 0.02, 0.15, WSP_EDGE)
	_parapet(ring, top + 0.02, 0.26, WSP_EDGE)


## The round stair rises above the end of the west wing. Its small windows face the open court.
func _wsp_stair() -> void:
	var drum := _wsp_drum()
	var top := _g + 25.25
	_prism(drum, _g - 0.85, top, WSP_EDGE, WSP_FELT.darkened(0.30), M_STONE, M_STONE)
	_collide_span(drum, _g - 0.80, top + 0.24)
	_ring_slab(drum, top - 0.13, top + 0.02, 0.10, WSP_EDGE)
	_parapet(drum, top + 0.02, 0.20, WSP_EDGE)
	for edge: int in [7, 11]:
		var width := _mh_front(drum, edge, "office_rows")
		kit_use(Use.LOBBY)
		var u := width * 0.5
		var centre := _w(u, 0.047)
		var normal := Vector3(_b.x, 0.0, _b.y)
		var keep := _mode
		for floor_index: int in 5:
			var y := _g + 8.07 + floor_index * 3.28
			_mode = _lit(u, y)
			_disc(Vector3(centre.x, y, centre.y), normal, 0.32, 10, WSP_GLASS)
		_mode = keep


## A long green service enclosure sits between shorter housings, vents and a pale maintenance walk.
func _wsp_roof(head: PackedVector2Array) -> void:
	var top := _g + WSP_TOP
	var plant := _wsp_rect(13.80, 10.25, 21.45, 30.70)
	_prism(plant, top, top + 2.75, WSP_WALL, WSP_FELT.darkened(0.09), M_STONE, M_STONE)
	_collide_span(plant, top, top + 2.75)
	_ring_slab(plant, top + 2.51, top + 2.77, 0.12, WSP_EDGE)
	_roof_rows(head, WSP_ORIGIN, WSP_EAST, WSP_SOUTH, func(_p: Vector2) -> float: return top, [
		["pale", 10.11, 5.25, 2.78, 1.27, 1.03],
		["fans", 25.87, 10.89, 1.03, 2.07, 0.62],
		["box", 25.20, 21.7, 1.24, 2.72, 1.21],
		["box", 10.1, 24.0, 0.83, 2.21, 0.71],
		["seam", 22.68, 20.5, 0.24, 9.80, 0.065],
	])
