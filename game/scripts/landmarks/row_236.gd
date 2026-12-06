extends "res://scripts/landmarks/wola_offices.gd"
## Whole buildings on the five unnamed outlines surveyed in the m31–m35 specs.

const M31_WALL := Color("#d6d2c7")
const M31_ROOF := Color("#606166")
const M31_STRIP := Color("#64879d")
const M31_FRAME := Color("#454644")
const M32_WALL := Color("#a6a6a3")
const M32_TOP := Color("#d0c9b9")
const M32_FRAME := Color("#4c4b49")
const M32_ROOF := Color("#65666a")
const M33_WALL := Color("#c4bfb3")
const M33_ACCENT := Color("#ab8659")
const M33_FRAME := Color("#454848")
const M33_ROOF := Color("#626467")
const M34_WALL := Color("#424850")
const M34_ACCENT := Color("#85807a")
const M34_FRAME := Color("#262c32")
const M34_GLASS := Color("#364653")
const M34_ROOF := Color("#898079")
const M35_WALL := Color("#c9c4b6")
const M35_ACCENT := Color("#827a6c")
const M35_FRAME := Color("#403e3b")
const M35_ROOF := Color("#6d6d70")


func _find_row_236() -> void:
	# Interior points select the same OSM records in centrum.json and the sector index.
	_add_site("m31", [_outline_at(Vector2(-2065, -1918))])  # Dubois 5A, b1237.
	_add_site("m32", [_outline_at(Vector2(-2273, -35))])  # The low Żelazna wing, b7456.
	var bar := _outline_at(Vector2(-377, 530))
	var wing := _outline_at(Vector2(-327, 506))
	if bar.size() >= 3 and wing.size() >= 3:
		_add_site("m33", [bar, wing])  # Both Żurawia runs, b443 and b8484.
	_add_site("m34", [_outline_at(Vector2(-2994, 158))])  # Grzybowska 81, b4209.
	_add_site("m35", [_outline_at(Vector2(1796, -1451))])  # The factory street range, b10258.


## Muranów: Dubois 5A at the Zygielbojm square.
func _build_m31(site: Dictionary) -> void:
	var foot: PackedVector2Array = site["zone"][0]
	_g = _ground_under(foot)
	_mode = M_STONE
	kit_front(Vector2(-2081.5, -1941.6), Vector2(-2044.9, -1931.2))
	_prism(kit_ccw(foot), _g - 1.0, _g + 24.0, M31_WALL, M31_ROOF)
	_collide(foot)

	# The blue roof strip rises from the north eave onto the main membrane deck.
	var roof := foot.duplicate()
	roof[5] = _w(0.0, 2.3)
	roof[6] = _w(38.0, 2.3)
	_prism(kit_ccw(roof), _g + 24.0, _g + 25.7, M31_WALL, M31_ROOF)
	_ring_slab(_ring_out(roof, -0.25), _g + 25.7, _g + 25.88, 0.25, M31_WALL)
	var eave_w := Vector3(foot[5].x, _g + 24.0, foot[5].y)
	var eave_e := Vector3(foot[6].x, _g + 24.0, foot[6].y)
	var deck_w := Vector3(roof[5].x, _g + 25.7, roof[5].y)
	var deck_e := Vector3(roof[6].x, _g + 25.7, roof[6].y)
	var normal := (deck_w - eave_w).cross(eave_e - eave_w).normalized()
	_quad(eave_w, eave_e, deck_e, deck_w, normal, M31_STRIP)
	var uv := Vector2(-1, -1)
	_tri(eave_w, Vector3(deck_w.x, eave_w.y, deck_w.z), deck_w,
			Vector3(-_a.x, 0.0, -_a.y), M31_WALL, uv, uv, uv, -1.0)
	_tri(eave_e, deck_e, Vector3(deck_e.x, eave_e.y, deck_e.z),
			Vector3(_a.x, 0.0, _a.y), M31_WALL, uv, uv, uv, -1.0)

	var yard := kit_ccw(_lpoly([[8.0, 8.0], [29.0, 8.0], [24.7, 33.4]]))
	var inside := _ring_out(yard, -0.72)
	_prism(yard, _g + 25.7, _g + 29.1, M31_WALL, Color.TRANSPARENT)
	for j in inside.size():
		var a := inside[j]
		var b := inside[(j + 1) % inside.size()]
		_wall(a, b, _g + 25.7, _g + 29.1, -_out(inside, a, b), M31_WALL.darkened(0.12))
	_strip(inside, yard, _g + 29.1, M31_WALL)
	_lbox(18.4, 8.35, 9.4, 0.31, _g + 29.1, _g + 30.5, M31_WALL)
	_lbox(14.6, 13.0, 1.55, 1.35, _g + 25.7, _g + 27.2, M31_WALL)
	_lbox(21.3, 13.0, 1.6, 1.45, _g + 25.7, _g + 27.0, M31_WALL)
	_lbox(23.4, 22.1, 1.3, 1.65, _g + 25.7, _g + 27.25, M31_ROOF)
	_m31_fronts(foot)


## Mirów: the outer wing of Centrum Żelazna III, beside the JM shaft.
func _build_m32(site: Dictionary) -> void:
	var raw: PackedVector2Array = site["zone"][0]
	_g = _ground_under(raw)
	_mode = M_STONE
	var foot := kit_ccw(_simplify(raw, 0.58))
	var base := _ring_out(foot, -1.15)
	var top := _ring_out(foot, -0.48)
	var plinth := Color("#555653")
	_prism(base, _g - 1.0, _g + 5.3, plinth, Color.TRANSPARENT)
	_soffit(foot, _g + 5.3, plinth)
	_prism(foot, _g + 5.3, _g + 23.3, M32_WALL, M32_ROOF)
	_prism(top, _g + 23.3, _g + 27.8, M32_TOP, M32_ROOF)
	_collide(base)

	kit_front(Vector2(-2274.2, -47.7), Vector2(-2260.0, -11.9))
	_lbox(2.2, 10.8, 2.6, 2.2, _g + 27.8, _g + 30.1, M32_TOP)
	_lbox(12.8, 10.1, 3.0, 2.45, _g + 27.8, _g + 30.7, M32_TOP)
	_lbox(25.2, 8.6, 9.2, 4.45, _g + 27.8, _g + 28.25, M32_ROOF.lightened(0.10))
	_lbox(21.1, 8.05, 1.25, 1.2, _g + 28.25, _g + 29.15, M32_TOP)
	_lbox(24.5, 8.35, 1.1, 1.1, _g + 28.25, _g + 29.05, M32_TOP)
	_m32_fronts(foot, base, top, plinth)


## Śródmieście Południowe: the two connected Żurawia ranges.
func _build_m33(site: Dictionary) -> void:
	var west: PackedVector2Array = site["zone"][0]
	var east: PackedVector2Array = site["zone"][1]
	_g = minf(_ground_under(west), _ground_under(east))
	_mode = M_STONE
	west = kit_ccw(_simplify(west, 0.37))
	kit_front(Vector2(-427.9, 539.3), Vector2(-342.2, 511.8))
	var base := kit_ccw(_lpoly([[0.08, 0.25], [89.9, 0.25], [90.2, 14.0],
			[49.5, 14.0], [49.5, 15.9], [0.08, 15.9]]))
	_prism(base, _g - 1.0, _g + 5.4, M33_WALL.darkened(0.13), Color.TRANSPARENT)
	_soffit(west, _g + 5.4, M33_WALL.darkened(0.13))
	_prism(west, _g + 5.4, _g + 21.6, M33_WALL, M33_ROOF)
	var deck := _ring_out(west, -0.42)
	_prism(deck, _g + 21.6, _g + 25.3, M33_WALL, M33_ROOF)
	_ring_slab(_ring_out(deck, -0.25), _g + 25.3, _g + 25.52, 0.25, M33_WALL)
	_collide(base)
	_lbox(25.5, 8.15, 2.55, 2.75, _g + 25.3, _g + 27.1, M33_WALL)
	for u: float in [7.6, 12.4, 17.2, 20.0, 30.8, 34.5, 38.3, 44.0, 49.1, 56.0, 66.0, 74.4, 82.3]:
		kit_chimney(u, 4.6, _g + 25.3, 0.32, M33_WALL.darkened(0.13), 0.55)
	for u: float in [11.7, 16.0, 19.2, 31.5, 36.3, 42.8, 48.8, 54.3, 61.6, 68.3, 79.7, 85.1]:
		kit_chimney(u, 10.6, _g + 25.3, 0.27, M33_WALL.darkened(0.18), 0.52)

	east = kit_ccw(_simplify(east, 0.23))
	kit_front(Vector2(-342.2, 511.8), Vector2(-306.5, 499.8))
	# The rear return changes from the ochre street cladding to pale render.
	for j in east.size():
		var a := east[j]
		var b := east[(j + 1) % east.size()]
		var wall := M33_WALL if _local((a + b) * 0.5).y < -0.5 else M33_ACCENT
		_wall(a, b, _g - 1.0, _g + 24.0, _out(east, a, b), wall)
	_cap(east, _g + 24.0, M33_ROOF)
	_collide(east)
	var ret := _lrect(Rect2(4.85, -12.75, 13.75, 21.95))
	_prism(kit_ccw(ret), _g + 24.0, _g + 27.3, M33_WALL, M33_ROOF.lightened(0.1))
	_lbox(10.6, -0.6, 2.1, 4.15, _g + 27.3, _g + 30.1, M33_WALL)
	_m33_bar_fronts(west, base, deck)
	_m33_wing_fronts(east, ret)


## Wola: Grzybowska 81, facing the museum across Przyokopowa.
func _build_m34(site: Dictionary) -> void:
	var raw: PackedVector2Array = site["zone"][0]
	_g = _ground_under(raw)
	_mode = M_STONE
	var foot := kit_ccw(_simplify(raw, 0.43))
	var base := _ring_out(foot, -1.7)
	_prism(base, _g - 1.0, _g + 5.0, M34_WALL.darkened(0.18), Color.TRANSPARENT)
	_soffit(foot, _g + 5.0, M34_WALL.darkened(0.18))
	_prism(foot, _g + 5.0, _g + 12.8, M34_WALL, Color.TRANSPARENT)
	var middle := _ring_out(foot, -0.38)
	_strip(middle, foot, _g + 12.8, M34_WALL.lightened(0.1))
	_prism(middle, _g + 12.8, _g + 19.4, M34_WALL.lightened(0.07), Color.TRANSPARENT)
	var upper := _ring_out(middle, -0.27)
	_strip(upper, middle, _g + 19.4, M34_WALL.lightened(0.1))
	_prism(upper, _g + 19.4, _g + 25.7, M34_WALL, Color.TRANSPARENT)
	var rim := _ring_out(upper, -0.48)
	var deck := _ring_out(upper, -0.93)
	_strip(rim, upper, _g + 25.7, M34_ROOF)
	_strip(deck, rim, _g + 25.7, Color("#856359"))
	_cap(deck, _g + 25.7, M34_ROOF)
	_collide(base)

	kit_front(Vector2(-3016.5, 138.6), Vector2(-2985.4, 130.4))
	var plant := _lpoly([[5.6, 6.7], [17.5, 6.7], [17.5, 20.0], [21.3, 20.0],
			[21.3, 31.0], [23.0, 31.0], [23.0, 49.0], [5.6, 49.0]])
	_prism(kit_ccw(plant), _g + 25.7, _g + 28.7, M34_WALL, Color("#696b69"))
	_lbox(12.1, 26.0, 2.65, 13.1, _g + 28.7, _g + 30.5, Color("#9b9e9c"))
	_lbox(19.1, 34.6, 1.4, 8.4, _g + 28.7, _g + 29.6, Color("#797a76"))
	_lbox(13.4, 44.6, 6.75, 1.3, _g + 28.7, _g + 29.7, Color("#8c8b82"))
	_m34_terraces(foot, middle, upper)
	_m34_street_base(base)


## Praga, Kamionek: the factory range on Zamoyskiego.
func _build_m35(site: Dictionary) -> void:
	var foot: PackedVector2Array = site["zone"][0]
	_g = _ground_under(foot)
	_mode = M_STONE
	_prism(kit_ccw(foot), _g - 1.0, _g + 22.2, M35_WALL, M35_ROOF)
	_collide(foot)
	kit_front(Vector2(1771.3, -1464.7), Vector2(1811.6, -1461.3))
	_gable(5.9, 33.2, 7.0, 6.55, _g + 22.2, 0.6, M35_WALL, M35_ROOF.lightened(0.07))
	_lbox(3.05, 6.95, 2.85, 6.6, _g + 22.2, _g + 23.25, M35_WALL, M_STONE, M35_ROOF.darkened(0.1))
	_lbox(3.1, 3.9, 2.05, 2.85, _g + 23.25, _g + 24.6, M35_WALL, M_STONE, M35_ROOF)
	_lbox(36.45, 7.95, 3.25, 7.43, _g + 22.2, _g + 23.3, M35_WALL, M_STONE, M35_ROOF)
	_m35_fronts(foot)


## The long limestone cheeks, clipped nose and blue-eaved north face.
func _m31_fronts(foot: PackedVector2Array) -> void:
	for side: int in [1, 8]:
		var a := foot[side]
		var b := foot[(side + 1) % foot.size()]
		var width := kit_front_out(a, b, _out(foot, a, b))
		kit_night("office_rows", 25.7)
		var rhythm := [1, 1, 1, 1, 1, 1, -2, 1, 1, 1, 1, 1]
		if side == 8:
			rhythm.append(1)
		var cols := kit_rhythm(1.15, width - 1.15, rhythm)
		kit_casements(cols, [_g + 4.45, _g + 8.05, _g + 11.65, _g + 15.25, _g + 18.85],
				1.52, 0.83, M31_FRAME, PAL_GLASS_STEEL.darkened(0.19), Bars.MULLION, false)
		var narrow := kit_rhythm(0.85, width - 0.85,
				[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1])
		kit_casements(narrow, [_g + 22.3], 1.05, 0.47, M31_FRAME, PAL_GLASS_DARK, Bars.NONE, false)
		var unit := (width - 2.3) / (13.0 if side == 1 else 14.0)
		var stairs := 1.15 + unit * 7.0
		kit_curtain(stairs - unit + 0.14, stairs + unit - 0.14, _g + 0.45, _g + 20.95,
				unit * 0.5, 3.45, Color("#465765"), M31_STRIP.darkened(0.26), M31_FRAME)
		kit_shade(0.25, width - 0.25, _g + 23.75, 0.26, M31_WALL)
		for u: float in [width * 0.11, width * 0.23, width * 0.85]:
			kit_shopfront(u, _g + 0.22, _g + 2.95, 1.32, M31_FRAME, PAL_GLASS_STEEL, M31_STRIP)

	var nose := kit_front_out(foot[0], foot[1], _out(foot, foot[0], foot[1]))
	kit_night("office_rows", 25.7)
	_r236_ribbon_groups(0.12, nose - 0.12, [1, 2, 1],
			[_g + 4.6, _g + 8.2, _g + 11.8, _g + 15.4, _g + 19.0],
			1.55, M31_FRAME, PAL_GLASS_STEEL.darkened(0.23), 1)
	kit_lobby(0.63, nose - 0.63, 3.2, Color("#dfc49c"))
	kit_shade(0.3, nose - 0.3, _g + 3.55, 0.32, M31_WALL)

	var north := kit_front_out(foot[6], foot[5], _out(foot, foot[5], foot[6]))
	kit_night("office_rows", 24.0)
	var north_cols := kit_rhythm(2.0, north - 2.0, [1, 1, 1, 1, 1, 1, -0.65, 1, 1, 1, 1])
	kit_casements(north_cols, [_g + 4.75, _g + 8.4, _g + 12.05, _g + 15.7, _g + 19.45],
			1.42, 0.76, M31_FRAME, PAL_GLASS_STEEL, Bars.MULLION, false)
	kit_shade(0.35, north - 0.35, _g + 23.82, 0.4, M31_WALL)
	var north_shops := kit_rhythm(2.8, north - 2.8, [2, 2, -1.4, 1.5, 2, -1.0])
	for u: float in north_shops:
		kit_shopfront(u, _g + 0.22, _g + 3.1, 1.86, M31_FRAME, PAL_GLASS_STEEL, M31_STRIP)
	for side: int in [2, 6, 7]:
		var a := foot[side]
		var b := foot[(side + 1) % foot.size()]
		var width := kit_front_out(a, b, _out(foot, a, b))
		kit_night("office_rows", 24.0)
		for y: float in [4.6, 8.2, 11.8, 15.4, 19.0]:
			kit_ribbon(0.17, width - 0.17, _g + y, 1.52, width, M31_FRAME, PAL_GLASS_STEEL.darkened(0.23))


## The Żelazna wing has punched bays below a narrower, pale window tier.
func _m32_fronts(foot: PackedVector2Array, base: PackedVector2Array, top: PackedVector2Array, plinth: Color) -> void:
	var rhythms := {1: [1, 1, 1, 1], 2: [1, 1],
			3: [1, 1, 1, -0.35, 1, 1, 1, -0.35, 1, 1, 1, -0.35, 1, 1, 1, -0.35, 1, 1, 1],
			4: [1, 1, -0.7, 1, 1]}
	for i: int in [1, 2, 3, 4]:
		var n := (i + 1) % foot.size()
		var out := _out(foot, foot[i], foot[n])
		var width := kit_front_out(foot[i], foot[n], out)
		kit_night("office_rows", 23.3)
		var cols := kit_rhythm(0.45, width - 0.45, rhythms[i])
		kit_casements(cols, [_g + 6.4, _g + 9.95, _g + 13.5, _g + 17.05, _g + 20.6],
				1.28, 0.62, M32_FRAME, PAL_GLASS_STEEL.darkened(0.13), Bars.NONE, true)
		kit_shade(0.16, width - 0.16, _g + 22.92, 0.26, M32_WALL)
		width = kit_front_out(top[i], top[n], out)
		kit_night("office_rows", 27.8)
		var narrow: Array = rhythms[i]
		if i == 3:
			narrow = [1, 1, 1, 1, -0.35, 1, 1, 1, 1, -0.35, 1, 1, 1, 1, -0.35, 1, 1, 1, 1]
		cols = kit_rhythm(0.28, width - 0.28, narrow)
		kit_casements(cols, [_g + 24.45], 2.25, 0.47, M32_FRAME, PAL_GLASS_STEEL.darkened(0.16),
				Bars.NONE, false)
		if i == 4:
			continue
		width = kit_front_out(base[i], base[n], out)
		kit_night("office_rows", 5.3)
		var shops := [1, 1, 1] if i == 1 else ([1.0] if i == 2 else [1, 1, 1, 1, 1, 1])
		cols = kit_rhythm(0.4, width - 0.4, shops)
		for k in cols.size():
			if i == 3 and k == cols.size() - 1:
				kit_lobby(cols[k] - 1.7, cols[k] + 1.7, 3.95, Color("#dfc8a4"))
			else:
				kit_shopfront(cols[k], _g + 0.35, _g + 3.75,
						minf(2.4, (width - 0.8) / shops.size() * 0.43), M32_FRAME, PAL_GLASS_STEEL, plinth)


## Square panes and the crown ribbon in the long Żurawia bar.
func _m33_bar_fronts(west: PackedVector2Array, base: PackedVector2Array, deck: PackedVector2Array) -> void:
	var out := _out(west, west[2], west[3])
	var width := kit_front_out(west[2], west[3], out)
	kit_night("office_rows", 25.3)
	var rhythm := [1, 1, 1, 1, 1, 1, 1, -0.4, 1, 1, 1, 1, 1, 1, 1, 1, -0.4,
			1, 1, 1, 1, 1, 1, 1, 1, -0.4, 1, 1, 1, 1, 1, 1]
	var cols: Array = kit_rhythm(1.1, width - 1.1, rhythm)
	kit_casements(cols, [_g + 6.35, _g + 10.1, _g + 13.85, _g + 17.6],
			1.65, 0.78, M33_FRAME, PAL_GLASS_STEEL.darkened(0.14), Bars.MULLION, false)
	for y: float in [8.65, 12.4, 16.15, 19.9, 21.4]:
		kit_shade(0.38, width - 0.38, _g + y, 0.24, M33_WALL)
	kit_face(0.16)
	for u: float in cols:
		kit_lesenes(u + 1.05, u + 1.05, _g + 5.65, _g + 21.0, 1, M33_WALL.darkened(0.14), 0.14)
	width = kit_front_out(deck[2], deck[3], out)
	kit_night("office_rows", 25.3)
	_r236_ribbon_groups(0.75, width - 0.75, [7, -0.4, 8, -0.4, 8, -0.4, 6],
			[_g + 22.13], 2.5, M33_FRAME, PAL_GLASS_DARK, 2)
	kit_shade(0.28, width - 0.28, _g + 25.05, 0.27, M33_WALL)

	# Plinth geometry is deliberately kept behind the upper east street edge.
	width = kit_front_out(base[4], base[5], _out(base, base[4], base[5]))
	kit_night("office_rows", 5.4)
	cols = kit_rhythm(0.7, width - 0.7, [1, 1, 1.2, 1, 1, 1.1, 1])
	for i in cols.size():
		if i == 2 or i == 3:
			kit_lobby(cols[i] - 2.6, cols[i] + 2.6, 3.95, Color("#c09a67"), true)
		else:
			kit_shopfront(cols[i], _g + 0.23, _g + 3.9, 2.65, M33_FRAME, PAL_GLASS_STEEL, M33_ACCENT)
	kit_face(0.18)
	kit_lesenes(0.55, width - 0.45, _g + 0.15, _g + 5.25, 8, M33_WALL, 0.48)
	width = kit_front_out(base[2], base[3], _out(base, base[2], base[3]))
	kit_night("office_rows", 5.4)
	kit_arcade(0.3, width - 0.3, _g + 0.08, _g + 5.35, 9, M33_WALL,
			M33_WALL, PAL_GLASS_DARK, false, false)
	var bay := (width - 1.4) / 9.0
	kit_lobby(1.35 + 3.0 * bay, 0.12 + 4.0 * bay, 4.03, Color("#e1c397"))

	for i: int in [0, 3, 4]:
		var j := (i + 1) % west.size()
		width = kit_front_out(west[i], west[j], _out(west, west[i], west[j]))
		kit_night("office_rows", 25.3)
		cols = _spread(0.45, width - 0.45, maxi(1, roundi(width / 3.1)))
		kit_panes(cols, [_g + 6.35, _g + 10.1, _g + 13.85, _g + 17.6], 1.52, 1.65, PAL_GLASS_STEEL)
		width = kit_front_out(deck[i], deck[j], _out(deck, deck[i], deck[j]))
		kit_night("office_rows", 25.3)
		kit_ribbon(0.44, width - 0.44, _g + 22.13, 2.5, 1.55, M33_FRAME, PAL_GLASS_DARK)


## The five horizontal strips carry across the ochre wing and its pale return.
func _m33_wing_fronts(east: PackedVector2Array, ret: PackedVector2Array) -> void:
	for i: int in [0, 1, 2, 5, 6, 7]:
		var j := (i + 1) % east.size()
		var width := kit_front_out(east[i], east[j], _out(east, east[i], east[j]))
		kit_night("office_rows", 24.0)
		# Contiguous narrow openings share a ribbon and the wider modules keep their separation.
		var rhythm := [2, 2, -0.55, 2]
		if i == 2:
			rhythm = [4, -0.5, 2, 5]
		_r236_ribbon_groups(0.55, width - 0.55, rhythm,
				[_g + 4.9, _g + 8.55, _g + 12.2, _g + 15.85, _g + 19.5],
				1.42, M33_FRAME, PAL_GLASS_STEEL, 1)
	for i in ret.size():
		var j := (i + 1) % ret.size()
		var width := kit_front_out(ret[i], ret[j], _out(ret, ret[i], ret[j]))
		kit_night("office_rows", 27.3)
		var cols := kit_rhythm(0.55, width - 0.55, [1, 1, -0.65, 1, 1])
		kit_casements(cols, [_g + 24.55], 1.72, 0.75, M33_FRAME, PAL_GLASS_STEEL, Bars.NONE, false)


## Repeated narrow panes within each observed ribbon group, with room for solid breaks.
func _r236_ribbon_groups(u0: float, u1: float, rhythm: Array, rows: Array, height: float,
		frame: Color, glass: Color, subdivisions: int) -> void:
	var cols := kit_rhythm(u0, u1, rhythm)
	var total := 0.0
	for span: float in rhythm:
		total += absf(span)
	var unit := (u1 - u0) / total
	var k := 0
	for span: float in rhythm:
		if span < 0.0:
			continue
		var half := unit * span * 0.5 - 0.1
		for y: float in rows:
			kit_ribbon(cols[k] - half, cols[k] + half, y, height, unit / subdivisions, frame, glass)
		k += 1


## Curtain bands follow the three surveyed slabs and the angled Przyokopowa edge.
func _m34_terraces(foot: PackedVector2Array, middle: PackedVector2Array, upper: PackedVector2Array) -> void:
	var grid := {0: [2, 2, -0.6, 2, 2], 2: [2, -0.5, 2, 2],
			3: [-0.5, 2, 2, 2, -0.45, 2, 2, 1.5],
			4: [1.5, 2, 2, -0.45, 2, 2], 5: [2, 2, 2, 2, -0.35, 2, 2, 2],
			6: [1, 2, 2, 2, -0.45, 2, 1]}
	var rings: Array[PackedVector2Array] = [foot, middle, upper]
	var heights := [Vector2(5.35, 12.3), Vector2(13.0, 18.9), Vector2(19.68, 25.14)]
	for band in rings.size():
		var ring := rings[band]
		var y: Vector2 = heights[band]
		for i: int in [0, 2, 3, 4, 5, 6]:
			var j := (i + 1) % ring.size()
			var width := kit_front_out(ring[i], ring[j], _out(ring, ring[i], ring[j]))
			kit_night("office_rows", 25.7)
			var rhythm: Array = grid[i]
			var cols := kit_rhythm(0.44, width - 0.44, rhythm)
			var total := 0.0
			for span: float in rhythm:
				total += absf(span)
			var unit := (width - 0.88) / total
			var k := 0
			for span: float in rhythm:
				if span < 0.0:
					continue
				var half := span * unit * 0.5 - 0.035
				kit_curtain(cols[k] - half, cols[k] + half, _g + y.x, _g + y.y,
						unit * 0.85, (y.y - y.x) * 0.5, M34_GLASS, M34_WALL.darkened(0.15), M34_FRAME)
				k += 1
			if band < 2:
				kit_ledge(0.24, width - 0.24, _g + y.y + 0.17, 0.15, M34_ACCENT, 0.09)
			elif i == 4:
				kit_letters("BANK 81", width * 0.68, _g + 25.14, 0.54, Color("#e2e2da"), M_LAMP)


## Garage opening at the south of the dark plinth and a glazed lobby near the corner.
func _m34_street_base(base: PackedVector2Array) -> void:
	for i: int in [3, 4, 5, 6]:
		var j := (i + 1) % base.size()
		var width := kit_front_out(base[i], base[j], _out(base, base[i], base[j]))
		kit_night("office_rows", 5.0)
		var rhythm := [2, 1, 2, -2.8, 1] if i == 5 else [1.3, 2, 1, -0.8, 2]
		var cols := kit_rhythm(0.5, width - 0.5, rhythm)
		for k in cols.size():
			if i == 4 and k == 1:
				kit_lobby(cols[k] - 2.5, cols[k] + 2.5, 3.88, Color("#e2caaa"))
			else:
				var half := 2.12 if i == 4 or i == 5 else 1.7
				kit_shopfront(cols[k], _g + 0.22, _g + 3.85, half, M34_FRAME, M34_GLASS, M34_WALL)
		if i == 4:
			kit_edge_line(Vector2(width - 9.2, _g + 4.38), Vector2(width - 1.0, _g + 4.38),
					Color("#427054"), 0.13)
		kit_shade(0.35, width - 0.35, _g + 4.94, 0.23, M34_WALL)


## Tall paired panes along the tram street, with a blank east pier and narrow attic ribbon.
func _m35_fronts(foot: PackedVector2Array) -> void:
	var width := kit_front_out(foot[0], foot[1], _out(foot, foot[0], foot[1]))
	kit_night("industrial", 22.2)
	var cols: Array = kit_rhythm(0.6, width - 0.65, [-1.8, 1, 1, 1, 1, 1, 1, 1, 1, 1])
	kit_casements(cols, [_g + 4.34, _g + 7.92, _g + 11.5, _g + 15.08],
			2.17, 1.03, M35_FRAME, PAL_GLASS_STEEL.darkened(0.13), Bars.THIRDS, true)
	kit_ribbon(6.65, width - 1.22, _g + 19.02, 1.68, (width - 7.87) / 17.0, M35_FRAME, PAL_GLASS_STEEL)
	kit_shade(0.35, width - 0.35, _g + 21.6, 0.27, M35_WALL)
	kit_shade(0.35, width - 0.35, _g + 3.82, 0.25, M35_ACCENT)
	for i: int in [0, 2, 3, 5, 7]:
		kit_shopfront(cols[i], _g + 0.2, _g + 2.82, 1.03, M35_FRAME, PAL_GLASS_STEEL, M35_ACCENT)

	width = kit_front_out(foot[1], foot[2], _out(foot, foot[1], foot[2]))
	kit_night("industrial", 22.2)
	_r236_ribbon_groups(0.48, width - 0.48, [-0.9, 2, 2, -0.5],
			[_g + 4.34, _g + 7.92, _g + 11.5, _g + 15.08, _g + 18.9], 1.84,
			M35_FRAME, PAL_GLASS_STEEL, 2)
	kit_lobby(width * 0.52, width * 0.74, 3.24, Color("#d9a975"))
	kit_shade(0.34, width - 0.34, _g + 21.8, 0.25, M35_WALL)

	for i: int in [3, 5, 7]:
		var j := (i + 1) % foot.size()
		width = kit_front_out(foot[i], foot[j], _out(foot, foot[i], foot[j]))
		kit_night("industrial", 22.2)
		cols = _spread(0.38, width - 0.38, maxi(1, roundi(width / 3.5)))
		kit_panes(cols, [_g + 4.34, _g + 7.92, _g + 11.5, _g + 15.08, _g + 18.9],
				1.94, 1.89, PAL_GLASS_STEEL)
