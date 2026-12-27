extends "res://scripts/landmarks/shared.gd"
## Warszawa Gdańska. The street bar runs ENE. The hall swings out of its
## back until it meets the railway almost square. See specs/dworzec_gdanski.md.
const ORIGIN := Vector2(-2023.1, -2683.1)
const AXIS := Vector2(0.932, -0.362)
const SOFFIT := 3.58
const DECK := 8.48
# Pale concrete and the recessed stone from map_1951715252056948 and map_1170419788345860.
const WALL := Color("#d0cec8")
const STONES := [Color("#e1cdb5"), Color("#d5b59f"), Color("#c0927e"),
		Color("#d7bda7"), Color("#e4d5c3"), Color("#cfad93"), Color("#ad806b")]
const FRAME := Color("#414b52")
const GLASS := Color("#627882")
const FELT := Color("#535961")

## The two levels have separate curves. The lower pair turns into the passage
## all the way to the hall. The upper ribbon only bows back over its mouth.
const STREET := [[0, -9.75], [45, -9.32], [45, -1.5], [44.89, -0.93], [44.56, -0.44],
		[44.07, -0.11], [43.5, 0], [31, 0], [29.4, -0.07], [28, -0.23], [26.8, -0.47],
		[25.9, -0.7], [25.2, -0.82], [24, -0.82], [23.3, -0.7], [22.4, -0.47],
		[21.2, -0.23], [19.8, -0.07], [18.2, 0], [1.5, 0], [0.93, -0.11],
		[0.44, -0.44], [0.11, -0.93], [0, -1.5]]
const SHOP_W := [[0.55, -9.8], [20.8, -9.63], [20.8, -7.1], [20.65, -5.58], [20.19, -4.21],
		[19.4, -3.1], [18.32, -2.28], [16.95, -1.77], [15.4, -1.6], [0.55, -1.6]]
const SHOP_E := [[28.4, -9.55], [44.45, -9.4], [44.45, -1.6], [33.8, -1.6], [32.25, -1.77],
		[30.88, -2.28], [29.8, -3.1], [29.01, -4.21], [28.55, -5.58], [28.4, -7.1]]


## The named outline omits the track stair. Keep the six actual part rings
## and cover the vertex mean and bounds centre even in the west courtyard.
func _find_dworzec_gdanski(outline: PackedVector2Array) -> void:
	if outline.size() < 3:
		return
	var zones: Array = [outline]
	var parts: Array[PackedVector2Array] = []
	for at: Vector2 in [Vector2(-2009, -2695), Vector2(-2008, -2718), Vector2(-2024, -2705),
			Vector2(-1991, -2720), Vector2(-2001.5, -2732), Vector2(-2028, -2726)]:
		var ring := _tallest_at(at)
		if ring.size() < 3:
			return
		parts.append(ring)
		zones.append(ring)
		for centre: Vector2 in [_centre(ring), _box_of([ring]).get_center()]:
			if not Geometry2D.is_point_in_polygon(centre, ring):
				zones.append(_square(centre, 0.6))
	_add_site("dworzec_gdanski", zones)
	var site := sites[-1]
	site["pick_rings"] = parts
	site["box"] = _box_of([outline, parts[5], _square(GDANSKA_CLASSIC, 1.0), _square(GDANSKA_MODERN, 1.0)])


func _gdanska_frame() -> void:
	kit_front(ORIGIN, ORIGIN + AXIS * 45.0)


func _build_dworzec_gdanski(site: Dictionary, sign_text: String) -> void:
	_gdanska_frame()
	# Take the entrance level. The service yard dips half a metre below it.
	var door := _w(24.6, 0.0)
	_g = map.terrain_height(door.x, door.y)
	_mode = M_STONE
	kit_night("public_dark", DECK)
	var bar := _lpoly(STREET)
	var west := _lpoly(SHOP_W)
	var east := _lpoly(SHOP_E)
	for shop: PackedVector2Array in [west, east]:
		_prism(shop, _g - 1.0, _g + SOFFIT, PAL_WARM_GRANITE, Color.TRANSPARENT)
		_collide(shop)
	_prism(bar, _g + SOFFIT, _g + DECK, WALL, FELT)
	_soffit(bar, _g + SOFFIT, PAL_OAK)
	kit_ledge_ring(bar, _g + DECK - 0.09, 0.21, PAL_ROOF_GREY, 0.11)
	for u: float in [1.6, 6.4, 11.2, 16.0, 33.2, 38.0, 42.8]:
		var pier := _rect(u, -1.0, 0.26, 0.29)
		_prism(pier, _g - 0.7, _g + SOFFIT, PAL_GREY_STONE, Color.TRANSPARENT)
		_collide(pier)
	var parts: Array = site["pick_rings"]
	for index in [2, 3, 4]:
		var wing := kit_ccw(parts[index])
		var top := _g + (4.2 if index == 4 else 4.68)
		_prism(wing, _g - 1.0, _g + 0.5, PAL_RED_BRICK, Color.TRANSPARENT)
		_prism(wing, _g + 0.5, top, PAL_WHITE_STONE, PAL_ROOF_DARK)
		kit_ledge_ring(wing, top - 0.18, 0.3, PAL_ROOF_GREY, 0.14)
		_collide(wing)
	# The short porch at the east ticket windows and the red loading canopy.
	_hang(_rect(32.4, 0.76, 3.4, 1.08), _g + 3.42, _g + 3.65, FRAME, PAL_ROOF_GREY, PAL_DARK_STEEL)
	_hang(_rect(3.75, -25.64, 2.38, 1.24), _g + 3.12, _g + 3.34, PAL_DARK_BRICK, PAL_ROOF_TILE, PAL_OAK)
	_gdanska_hall()
	_gdanska_track_access()
	# The glass itself is poured with the four other street wedges.
	var down := Vector2(sin(GDANSKA_YAW), cos(GDANSKA_YAW))
	kit_front(GDANSKA_ACCESS, GDANSKA_ACCESS + down)
	_collide(_rect(0, 0, 5.5, 2.4))
	_gdanska_posters(GDANSKA_CLASSIC, true)
	_gdanska_posters(GDANSKA_MODERN, false)
	_gdanska_roofs(bar)
	_gdanska_lamp()
	_gdanska_bar(bar, sign_text)
	_gdanska_passage(west, east)
	_gdanska_services(parts[2], parts[3])


## Camber over the swept footprint. Each cross section has one height, but
## its ends turn independently. The west cheek steps out beside the lift.
func _gdanska_hall() -> void:
	var left: PackedVector2Array = [Vector2(-2010.8, -2698.2), Vector2(-2012.6, -2703.2),
			Vector2(-2013.7, -2706.8), Vector2(-2015, -2713.4), Vector2(-2015.8, -2720.1),
			Vector2(-2016.1, -2725.6), Vector2(-2016.1, -2731.75)]
	var right: PackedVector2Array = [Vector2(-1991.7, -2705.3), Vector2(-1992.7, -2708.1),
			Vector2(-1993.9, -2711.9), Vector2(-1994.7, -2715.6), Vector2(-1995.3, -2718.9),
			Vector2(-1995.9, -2727.1), Vector2(-1995.8, -2731.0)]
	var heights := [8.04, 8.48, 8.83, 9.12, 9.2, 9.11, 8.85]
	var ring := left.duplicate()
	for i in range(right.size() - 1, -1, -1):
		ring.append(right[i])
	_collide(ring)
	_prism(ring, _g - 1.0, _g + 7.95, WALL, Color.TRANSPARENT)
	# Close the strip between the horizontal wall and the rolling eave.
	for i in left.size() - 1:
		var j := i + 1
		var a := Vector3(left[i].x, _g + heights[i], left[i].y)
		var b := Vector3(right[i].x, a.y, right[i].y)
		var c := Vector3(right[j].x, _g + heights[j], right[j].y)
		var d := Vector3(left[j].x, c.y, left[j].y)
		var uv := Vector2(-1, -1)
		_tri(a, b, c, (b - a).cross(c - a).normalized(), FELT, uv, uv, uv, -1)
		_tri(a, c, d, (c - a).cross(d - a).normalized(), FELT, uv, uv, uv, -1)
		for t: float in [0.28, 0.72]:
			var p := a.lerp(d, t) + Vector3.UP * 0.055
			var q := b.lerp(c, t) + Vector3.UP * 0.055
			_beam(p, q, 0.085, FELT.lightened(0.1))
		for pair: Array in [[d, a], [b, c]]:
			var p: Vector3 = pair[0]
			var q: Vector3 = pair[1]
			var width := kit_front(Vector2(p.x, p.z), Vector2(q.x, q.z))
			_ktrap(0, _g + 7.95, p.y, width, _g + 7.95, q.y, 0, WALL)
			_beam(p, q, 0.19, PAL_ROOF_GREY)
	for i: int in [0, left.size() - 1]:
		var end := kit_front_out(left[i], right[i], Vector2.DOWN if i == 0 else Vector2.UP)
		_kquad(0, end, _g + 7.95, _g + heights[i], 0, WALL)
	var cheek: PackedVector2Array = [Vector2(-2020.8, -2725.6), Vector2(-2020.6, -2731.9),
			Vector2(-2016.05, -2731.75), Vector2(-2016.05, -2725.6)]
	_prism(cheek, _g - 1.0, _g + 8.81, WALL, FELT)
	_collide(cheek)
	_gdanska_glazing(left, right)


## Roof pitch follows the covered stair, on a third axis between bar and tracks.
func _gdanska_track_access() -> void:
	kit_front(Vector2(-2034.4, -2728.0), Vector2(-2023.8, -2730.7))
	var stair := _lrect(Rect2(-1.1, 0, 14.6, 4.08))
	var tower := _lrect(Rect2(0.25, 4.08, 3.82, 2.95))
	_prism(tower, _g - 0.8, _g + 6.05, PAL_GREY_STONE, PAL_ROOF_GREY)
	_collide(tower)
	_prism(stair, _g - 0.8, _g + 0.48, PAL_GREY_GRANITE, PAL_DARK_GRANITE)
	_collide(stair)
	var low := _g + 2.25
	var high := _g + 4.45
	var a := _mon_p(-1.1, -0.12, low)
	var b := _mon_p(-1.1, 4.2, low)
	var c := _mon_p(13.5, 4.2, high)
	var d := _mon_p(13.5, -0.12, high)
	_mode = M_GLASS_ROOF
	_quad(a, b, c, d, (b - a).cross(d - a).normalized(), PAL_GLASS_PALE)
	_mode = M_STONE
	for i in 4:
		var t := i / 3.0
		_beam(a.lerp(b, t), d.lerp(c, t), 0.13, PAL_ALUMINIUM)
	for i in 9:
		var t := i / 8.0
		_beam(a.lerp(d, t), b.lerp(c, t), 0.12, FRAME)
		for v: float in [0.0, 4.08]:
			var u := lerpf(-1.1, 13.5, t)
			_beam(_mon_p(u, v, _g + 0.46), _mon_p(u, v, lerpf(low, high, t)), 0.115, PAL_ALUMINIUM)
	# A solid steel skirt above the glazed lower band, following the rake.
	kit_night("public_dark", 6.05)
	for side: int in [0, 2]:
		var length := kit_front(stair[side + 1], stair[side])
		var y0 := high if side == 0 else low
		var y1 := low if side == 0 else high
		kit_face(-0.055)
		kit_curtain_grid(0, length, [_g + 0.48, _g + 1.1, _g + 2.0], 8, GLASS, FRAME,
				[], M_PAVILION + 0.5, 0.11, 0.1, true)
		_ktrap(0, _g + 2.0, y0, length, _g + 2.0, y1, 0.0, PAL_ROOF_PALE)
		kit_face(0)
		kit_crown_band(_g + 1.87, _g + 1.97, Color("#ead497"), 0.12, length - 0.12, true)
	kit_front(stair[0], stair[3])
	kit_face(-0.055)
	kit_curtain_grid(0, 4.08, [_g + 0.48, _g + 1.3, low], 3, GLASS, FRAME,
			[], M_PAVILION + 0.5, 0.1, 0.1, true)
	kit_front(stair[2], stair[1])
	kit_face(-0.055)
	kit_curtain_grid(0, 4.08, [_g + 0.48, _g + 2.6, high], 4, PAL_GLASS_NAVY, PAL_ALUMINIUM,
			[], M_PAVILION, 0.11, 0.12, true)
	# Glass to the west and a recessed pair of steel leaves facing the yard.
	kit_ledge_ring(tower, _g + 5.89, 0.21, WALL, 0.09)
	kit_front(tower[0], tower[3])
	kit_curtain_grid(0.15, 2.8, [_g + 0.82, _g + 2.4, _g + 3.86, _g + 5.8],
			3, GLASS, PAL_ALUMINIUM, [], M_PAVILION + 0.5, 0.09, 0.11, true)
	kit_front(tower[3], tower[2])
	kit_door(1.91, _g - 0.22, 2.64, 0.91, PAL_DARK_STEEL, PAL_GREY_GRANITE)
	kit_proud_lesenes([0.8, 3.02], _g - 0.22, _g + 2.7, 0.36, 0.34, PAL_GREY_STONE)
	kit_ledge(0.62, 3.2, _g + 2.7, 0.22, PAL_GREY_STONE, 0.34)
	_kquad(1.88, 1.94, _g, _g + 2.4, 0.095, FRAME)
	kit_face(0.28)
	kit_crown_band(_g + 2.76, _g + 2.86, PAL_CREAM_STONE, 1.49, 2.33, true)


## The city's two poster points. A continuous zigzag and a band of colour wrap
## the drum, so the art reads from the viaduct as well as from the ticket hall.
func _gdanska_posters(at: Vector2, classic: bool) -> void:
	var y: float = map.terrain_height(at.x, at.y)
	var metal := Color("#1d4845") if classic else PAL_DARK_STEEL
	var ink := Color("#b44e49") if classic else Color("#316785")
	var paper := PAL_CREAM_STONE if classic else PAL_ALUMINIUM
	var body := _circle(at, 0.63, 12)
	var rim := _circle(at, 0.74, 12)
	_prism(rim, y - 0.45, y + 0.6, metal, metal)
	_collide(rim)
	_prism(body, y + 0.6, y + 3.4, metal, Color.TRANSPARENT)
	for i in body.size():
		var w := kit_front(body[(i + 1) % body.size()], body[i])
		_kquad(0, w, y + 0.8, y + 3.18, 0.04, paper)
		var a := y + (1.35 if i % 2 == 0 else 2.28)
		var b := y + (2.28 if i % 2 == 0 else 1.35)
		_ktrap(0, a, a + 0.4, w, b, b + 0.4, 0.075, ink)
		_kquad(0, w, y + 0.89, y + 1.1, 0.075, PAL_GOLD)
	_prism(rim, y + 3.4, y + 3.57, metal, metal.lightened(0.15))
	if classic:
		var neck := _circle(at, 0.54, 12)
		_prism(neck, y + 3.57, y + 3.75, metal, Color.TRANSPARENT)
		_frustum(rim, y + 3.75, neck, y + 4.05, metal)
		_frustum(neck, y + 4.05, _circle(at, 0.23, 12), y + 4.2, metal, metal)


## The low hoods on the bar form two broken lines. The hall has fewer,
## larger upstands off the centreline and transverse laps across the pitch.
func _gdanska_roofs(bar: PackedVector2Array) -> void:
	_gdanska_frame()
	var deck := _g + DECK
	_roof_rows(bar, _o, _a, _b, func(_p: Vector2) -> float: return deck, [
			["pale", 2.5, -1.3, 1.25, 0.54, 0.24], ["box", 4.3, -4.8, 0.46, 0.32, 0.55],
			["box", 6.5, -6.3, 0.45, 0.3, 0.42], ["fans", 9.6, -4.1, 0.74, 0.41, 0.58],
			["box", 14.6, -4.3, 0.49, 0.34, 0.58], ["pale", 19.6, -3.45, 0.68, 0.41, 0.44],
			["box", 20.5, -6, 0.48, 0.35, 0.58], ["box", 21.5, -4.55, 0.41, 0.43, 0.38],
			["box", 27.4, -5, 0.77, 0.34, 0.46], ["box", 35.8, -5.0, 0.54, 0.39, 0.61],
			["fans", 41.9, -4.8, 0.77, 0.54, 0.59]])
	for p: Vector2 in [Vector2(24.6, -29.2), Vector2(26.2, -27.1), Vector2(24.7, -15.1)]:
		var top := _g + (10.14 if p.y < -28 else 9.66)
		var hood := _rect(p.x, p.y, 1.28 if p.y < -28 else 0.52, 0.58)
		_prism(hood, _g + 8.35, top, PAL_ROOF_PALE, PAL_ALUMINIUM)
		_louvres(hood, top - 0.39, top, 0.15, 0.065, FRAME)
	for p: Vector2 in [Vector2(2.7, -13.7), Vector2(4.8, -18.6), Vector2(8, -21.7),
			Vector2(15.9, -23.3), Vector2(42.2, -15.8), Vector2(43.2, -22.6), Vector2(44.6, -31.4)]:
		var cap := _g + 5.52 + 0.56 * _hash01(p.x, p.y)
		_prism(_circle(_wl(p), 0.14, 6), _g + 4.66, cap, PAL_ALUMINIUM, Color.TRANSPARENT)
		_prism(_circle(_wl(p), 0.23, 6), cap, cap + 0.13, FRAME, PAL_ROOF_GREY)
	# The aerial just inside the west parapet.
	_beam(_mon_p(1.05, -8.4, deck), _mon_p(1.05, -8.4, deck + 3.4), 0.076, FRAME)
	for y: float in [1.86, 2.5, 2.86]:
		_beam(_mon_p(0.52, -8.4, deck + y), _mon_p(1.58, -8.4, deck + y), 0.045, PAL_ALUMINIUM)


## The twin black saucers beside the green drum (map_2155887318271657).
func _gdanska_lamp() -> void:
	_gdanska_frame()
	var at := _w(28.3, 4.2)
	var y: float = map.terrain_height(at.x, at.y)
	var post := _circle(at, 0.085, 6)
	_prism(post, y - 0.3, y + 5.1, PAL_GREY_GRANITE, PAL_GREY_GRANITE)
	for s: float in [-1.0, 1.0]:
		var top := _mon_p(28.3 + s * 0.52, 4.2, y + 5.35)
		var tip := _mon_p(28.3 + s * 1.15, 4.2, y + 5.1)
		_beam(Vector3(at.x, y + 5.05, at.y), top, 0.075, FRAME)
		_beam(top, tip, 0.075, FRAME)
		var centre := Vector2(tip.x, tip.z)
		var rim := _circle(centre, 0.33, 10)
		_frustum(rim, tip.y - 0.1, _circle(centre, 0.2, 10), tip.y, PAL_IRON, PAL_IRON)
		_mode = M_LAMP
		_soffit(rim, tip.y - 0.1, Color("#fbe2b6"))
		_mode = M_STONE


## Follow the actual lip through all eleven short chords. One ribbon with a
## high transom, a taller east run over the porch, a single slot in each end.
func _gdanska_bar(bar: PackedVector2Array, sign_text: String) -> void:
	kit_night("public_dark", DECK)
	var bays := [11, 2, 2, 1, 1, 1, 1, 1, 1, 1, 2, 2, 15]
	for i in range(6, 19):
		var length := kit_front(bar[i + 1], bar[i])
		var start := 3.1 if i == 18 else 0.012
		var finish := length - (1.8 if i == 6 else 0.012)
		var bottom := _g + (3.84 if i == 6 else 4.99)
		kit_curtain_grid(start, finish, [bottom, _g + 6.79, _g + 7.6], bays[i - 6],
				GLASS if i == 6 else PAL_GLASS_NAVY, PAL_ALUMINIUM, [], M_PAVILION, 0.12, 0.1)
		kit_shade(start, finish, _g + 7.57, 0.13, FRAME, 0.09)
		kit_ledge(start, finish, bottom - 0.12, 0.1, PAL_GREY_GRANITE, 0.13)
	for i: int in [1, 23]:
		var length := kit_front(bar[(i + 1) % bar.size()], bar[i])
		var u := 0.48 if i == 1 else length - 4.35
		kit_ribbon(u, u + 3.87, _g + 6.34, 0.85, 0.77, FRAME, PAL_GLASS_STEEL)
	# The yard side seen above the west service arm.
	var back := kit_front(bar[1], bar[0])
	kit_ribbon(back - 4.5, back - 1.35, _g + 6.0, 1.48, 0.79, PAL_ALUMINIUM, GLASS)
	kit_ledge(back - 16.3, back - 0.8, _g + 7.93, 0.12, PAL_GREY_GRANITE, 0.11)
	_gdanska_frame()
	var y := _g + DECK
	# Raised place name on a light steel rack behind the coping.
	for u: float in [24.8, 28.0, 31.2, 34.4, 37.6, 40.8]:
		_beam(_mon_p(u, -1.22, y), _mon_p(u, -1.22, y + 1.59), 0.082, FRAME)
		_beam(_mon_p(u, -2.2, y), _mon_p(u, -1.22, y + 1.28), 0.072, FRAME)
	for h: float in [0.42, 1.33]:
		_beam(_mon_p(24.6, -1.16, y + h), _mon_p(41, -1.16, y + h), 0.086, FRAME)
	kit_face(-1.05)
	kit_letters(sign_text, 32.8, y + 0.29, 1.23, PAL_CREAM_STONE, M_LAMP)


## Joinery follows the flaring walls, with larger unbroken stone fields at
## the two ends. The seam strips below the ceiling stop inside its curved lip.
func _gdanska_passage(west: PackedVector2Array, east: PackedVector2Array) -> void:
	kit_night("public_dark", SOFFIT)
	for side: PackedVector2Array in [west, east]:
		var is_west := side == west
		var end := 9 if is_west else 1
		var width := kit_front(side[(end + 1) % 10], side[end])
		var door := width - 1.36 if is_west else 1.36
		kit_flagstones(0, door - 0.59, _g - 0.1, _g + SOFFIT, STONES)
		kit_flagstones(door - 0.59, door + 0.59, _g + 2.48, _g + SOFFIT, STONES)
		kit_flagstones(door + 0.59, width, _g - 0.1, _g + SOFFIT, STONES)
		kit_door(door, _g, 2.23, 0.53, PAL_GREY_GRANITE, PAL_DARK_DOOR)
		var long_edge := 8 if is_west else 2
		width = kit_front(side[long_edge + 1], side[long_edge])
		var x0 := 3.92 if is_west else 0.08
		var x1 := width - (0.08 if is_west else 3.14)
		kit_flagstones(0 if is_west else x1, x0 if is_west else width, _g, _g + SOFFIT, STONES)
		var groups := [2, 2, 1, 2, 2] if is_west else [2, 1, 2, 2]
		var unit := (x1 - x0) / (9.0 if is_west else 7.0)
		var centres := kit_rhythm(x0, x1, groups)
		for k in groups.size():
			kit_display_window(centres[k], _g + 0.08, _g + 3.39, unit * groups[k] * 0.5 - 0.015,
					PAL_ALUMINIUM, PAL_GLASS_DARK, k != 0, groups[k] == 1)
		kit_shade(0, width, _g + SOFFIT, 0.17, PAL_OAK, 0.115)
		for i in range(1, 8) if is_west else range(3, 10):
			var w := kit_front(side[(i + 1) % 10], side[i])
			if i == (6 if is_west else 4):
				kit_flagstones(0, w, _g, _g + SOFFIT, STONES)
			else:
				kit_display_window(w * 0.5, _g + 0.06, _g + 3.42, w * 0.5 - 0.018,
						PAL_ALUMINIUM, PAL_GLASS_NAVY, true, w > 2.0)
	_gdanska_frame()
	var under := _g + SOFFIT - 0.04
	for i in 22:
		var v := -1.0 - 0.39 * i
		var x0 := 1.5 if i < 3 else 15.4
		var x1 := 43.5 if i < 3 else 33.8
		_soffit(_lrect(Rect2(x0, v - 0.35, x1 - x0, 0.35)), under, PAL_OAK.lightened(0.12 + 0.025 * (i % 3)))
	for i in 2:
		var v := -0.29 - i * 0.36
		for run: Vector2 in [Vector2(1.5, 21.1), Vector2(28.1, 43.5)]:
			_soffit(_lrect(Rect2(run.x, v - 0.31, run.y - run.x, 0.31)), under, PAL_OAK.lightened(0.13))
	for u: float in [21.7, 27.5]:
		_beam(_mon_p(u, -8.9, under - 0.09), _mon_p(u, -3.1, under - 0.09), 0.11, PAL_CREAM_STONE, false, M_LAMP)


## Windows only on exposed edges of the two mapped service arms. The west
## bank has three pairs by the bar, a long blank end and the loading door
## round the corner. The small yard behind the bar stays open to the sky.
func _gdanska_services(west: PackedVector2Array, east: PackedVector2Array) -> void:
	kit_night("public_dark", 4.8)
	for face: Array in [
			[west, 9, 10, [-3.2, 1, 1, -0.45, 1, 1, -0.45, 1, 1]],
			[west, 10, 11, [1, 1, 1, 1, 1, -3]],
			[west, 11, 13, [1, 1]], [west, 13, 15, [1, 1]], [west, 15, 17, [1, 1]],
			[west, 17, 19, [1]], [west, 6, 7, [1, 1, -1, 1]], [west, 7, 8, [1, 1, -1, 1]],
			[east, 0, 1, [1, 1]], [east, 2, 3, [1]], [east, 5, 6, [1, 1, -1]],
			[east, 6, 7, [1, 1, -0.4, 1, 1]], [east, 7, 8, [1]], [east, 16, 0, [1, 1, -1]]]:
		var ring: PackedVector2Array = face[0]
		var a := ring[face[1]]
		var b := ring[face[2]]
		var w := kit_front_out(a, b, _out(ring, a, b))
		var cols := kit_rhythm(0.16, w - 0.16, face[3])
		kit_casements(cols, [_g + 1.74], 1.28, 0.49, PAL_ALUMINIUM, PAL_GLASS_DARK,
				Bars.NONE, true, Color.TRANSPARENT, [], false)
		kit_face(0.15)
		for u: float in cols:
			kit_railing(u - 0.45, u + 0.45, _g + 1.76, _g + 2.91, FRAME, 0.18, 0.036)
		kit_face(0)
		kit_shade(0, w, _g + 4.49, 0.17, PAL_WHITE_STONE, 0.07)
	kit_front(west[11], west[10])
	kit_door(8.65, _g - 0.2, 2.74, 0.67, PAL_GREY_GRANITE, PAL_DARK_DOOR)
	kit_door(11.3, _g - 0.2, 2.74, 0.58, PAL_GREY_GRANITE, PAL_PALE_CONCRETE)


## Long clerestories above the low roofs. A curtain at the track end and a
## lit entrance recessed the whole depth of the front bar.
func _gdanska_glazing(left: PackedVector2Array, right: PackedVector2Array) -> void:
	kit_night("public_dark", 9.2)
	for edge: PackedVector2Array in [left, right]:
		var counts := [3, 2, 3, 3, 3, 0] if edge == left else [2, 2, 2, 2, 4, 2]
		for i in counts.size():
			var n: int = counts[i]
			if n == 0:
				continue
			var w := kit_front_out(edge[i], edge[i + 1], Vector2.LEFT if edge == left else Vector2.RIGHT)
			var cols: Array[float] = []
			for j in n:
				cols.append(w * (j + 0.5) / n)
			kit_casements(cols, [_g + 5.4], 2.01, w / n * 0.37, PAL_ALUMINIUM, PAL_GLASS_NAVY,
					Bars.MULLION, true)
			kit_ledge(0, w, _g + 7.73, 0.1, PAL_GREY_STONE, 0.13)
	var length := kit_front(right[-1], left[-1])
	kit_curtain_grid(0.46, length - 0.46, [_g + 0.69, _g + 3.51, _g + 6.85, _g + 7.94],
			16, GLASS, FRAME, [Vector2i(7, 0), Vector2i(8, 0), Vector2i(9, 0), Vector2i(10, 0)])
	var fins: Array[float] = []
	for i in 17:
		fins.append(0.46 + i * (length - 0.92) / 16)
	kit_proud_lesenes(fins, _g + 0.64, _g + 8.1, 0.11, 0.24, PAL_ALUMINIUM)
	kit_ledge(0, length, _g + 8.27, 0.16, PAL_GREY_STONE, 0.25)
	kit_front(left[0], right[0])
	kit_lobby(4.1, 11.23, 3.34, Color("#928675"))
	kit_face(0.13)
	kit_lesenes(4.1, 11.23, _g + 0.08, _g + 3.39, 7, FRAME, 0.085)
	kit_face(0.17)
	kit_crown_band(_g + 3.23, _g + 3.34, PAL_CREAM_STONE, 4.1, 11.23, true)
