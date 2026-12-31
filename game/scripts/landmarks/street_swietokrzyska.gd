extends "res://scripts/landmarks/shared.gd"
## Marszałkowska 138, past the first left turn. Two recessed porticos and a lit theatre
## marquee distinguish the weathered limestone house from its pale neighbour at no. 136.

## Building 202, from the party wall at no. 136 along the street and back round the yard.
## Edges 5 and 9 are the projecting porticos. The link ends at the seam from 4 to 22.
const M138_OUTLINE: Array[Vector2] = [
	Vector2(-1031.1, -190.5), Vector2(-1041.5, -187.0), Vector2(-1045.7, -198.8),
	Vector2(-1046.2, -198.7), Vector2(-1047.1, -201.4), Vector2(-1049.3, -200.6),
	Vector2(-1052.7, -210.1), Vector2(-1051.9, -210.5), Vector2(-1062.7, -240.2),
	Vector2(-1063.6, -239.9), Vector2(-1067.2, -249.5), Vector2(-1065.0, -250.2),
	Vector2(-1065.9, -253.2), Vector2(-1061.8, -254.7), Vector2(-1050.9, -258.7),
	Vector2(-1050.1, -255.9), Vector2(-1048.7, -256.3), Vector2(-1044.3, -244.3),
	Vector2(-1049.8, -242.2), Vector2(-1048.3, -237.6), Vector2(-1048.9, -237.4),
	Vector2(-1042.0, -219.1), Vector2(-1036.1, -204.1),
]
const M138_WEST := Vector2(-0.94, 0.35)
const M138_STONE := Color("#b9b7ae")
const M138_LINK := Color("#d6d0c0")
const M138_BASE := Color("#a4a29a")
const M138_TRIM := Color("#55584f")
const M138_FRAME := Color("#e6e3d8")
const M138_ROOF := Color("#686b6c")
const M138_IRON := Color("#373a38")
const M138_RED := Color("#ed2923")
const M138_BULB := Color("#ffd596")
const M138_FOOT := 8.4
const M138_MID := 15.0
const M138_TERRACE := 21.7
const M138_LINK_TOP := 21.5
const M138_TOP := 27.4
const M138_RECESS := 1.48
const M138_CHEEK := 0.54
const M138_CORNICE := 0.36
const M138_MARQUEE_DEPTH := 0.90


## The same outline owns the replacement and car walls in either city path.
func _find_marsz138() -> void:
	_add_site("marsz138", [PackedVector2Array(M138_OUTLINE)])
	sites[-1]["quiet"] = true


## Lay the base, the link and the recessed shell as one perimeter. Cap the two roofs
## separately so the join above the link has only the exposed part of the wall.
func _build_marsz138(_site: Dictionary) -> void:
	var outline := PackedVector2Array(M138_OUTLINE)
	var main := PackedVector2Array(M138_OUTLINE.slice(4))
	var link := PackedVector2Array(M138_OUTLINE.slice(0, 5) + M138_OUTLINE.slice(22))
	_g = _ground_under(outline)
	_mode = M_STONE
	_collide(outline)
	for i in outline.size():
		var a := outline[i]
		var b := outline[(i + 1) % outline.size()]
		var out := _out(outline, a, b)
		var is_link := i < 4 or i == 22
		_wall(a, b, _g - 0.45, _g + M138_FOOT, out,
				M138_BASE.lightened(0.14) if is_link else M138_BASE)
		if i == 5 or i == 9:
			_m138_portico(i)
		else:
			var top := M138_LINK_TOP if is_link else M138_TERRACE - M138_CORNICE
			_wall(a, b, _g + M138_FOOT, _g + top, out, M138_LINK if is_link else M138_STONE)
	_cap(link, _g + M138_LINK_TOP, M138_ROOF)
	_roof_plant(link, func(_p: Vector2) -> float: return _g + M138_LINK_TOP, 138, 2.2, 2)

	# The dark terrace slab follows the unrecessed outline, including both portico heads.
	var lip := _ring_out(main, 0.12)
	_prism(lip, _g + M138_TERRACE - M138_CORNICE, _g + M138_TERRACE,
			M138_TRIM, M138_ROOF, M_STONE, M_STONE)
	_strip(main, lip, _g + M138_TERRACE - M138_CORNICE, M138_TRIM, true)
	_m138_terrace()
	_m138_link_front()
	_m138_main_front()
	_m138_ends_and_yard()
	_m138_theatre()
	var w := kit_front_out(outline[9], outline[10], M138_WEST)
	_m138_mezzanine(w, _spread(0.0, w, 3))
	_m138_shop(w * 0.5, w * 0.42, "24H", Color("#34383a"), Color("#ebe6ce"), Color.TRANSPARENT)


## A recessed wall between two stone cheeks, with the stair-height deck shared by both tiers.
## The three French-window bays keep their own open iron rail between each pair of columns.
func _m138_portico(edge: int) -> void:
	var w := kit_front_out(M138_OUTLINE[edge], M138_OUTLINE[edge + 1], M138_WEST)
	var low := _g + M138_FOOT
	var mid := _g + M138_MID
	var head := _g + M138_TERRACE - M138_CORNICE
	var l := M138_CHEEK
	var r := w - M138_CHEEK
	var back := -M138_RECESS
	kit_wall(0.0, l, low, head, M138_STONE, 0.0)
	kit_wall(r, w, low, head, M138_STONE, 0.0)
	_wall(_w(l, 0.0), _w(l, back), low, head, _a, M138_STONE.darkened(0.03))
	_wall(_w(r, back), _w(r, 0.0), low, head, -_a, M138_STONE.darkened(0.08))
	kit_face(back)
	kit_wall(l, r, low, head, M138_STONE.darkened(0.12), 0.0)
	var bay_floor := _rect(w * 0.5, back * 0.5, (r - l) * 0.5, -back * 0.5)
	_cap(bay_floor, low, M138_STONE)
	_soffit(bay_floor, head, M138_TRIM)
	kit_face(0.0)
	var deck := _rect(w * 0.5, (back + 0.12) * 0.5, w * 0.5 - 0.05, (0.12 - back) * 0.5)
	_prism(deck, mid - 0.40, mid, M138_TRIM, M138_STONE, M_STONE, M_STONE)
	_soffit(deck, mid - 0.40, M138_TRIM)

	var rhythm := kit_rhythm(0.0, w, [1.0, 1.0, 1.0])
	var step := w / 3.0
	for tier: int in 2:
		var floor_y := low if tier == 0 else mid
		var ceiling := mid - 0.40 if tier == 0 else head
		kit_face(back)
		kit_night("flats_warm", M138_TOP)
		for u in rhythm:
			kit_casement(u, floor_y + 0.19, 2.48, 0.89, M138_FRAME, PAL_GLASS_DARK, Bars.MULLION, false)
			kit_casement(u, floor_y + 3.42, 2.34, 0.89, M138_FRAME, PAL_GLASS_DARK, Bars.CROSS, false)
		kit_face(-0.10)
		for u in rhythm:
			kit_railing(u - step * 0.5 + 0.54, u + step * 0.5 - 0.54, floor_y + 0.02,
					floor_y + 0.98, M138_IRON, 0.25, 0.044)
		for k in 4:
			var u := clampf(k * step, 0.28, w - 0.28)
			# The deck and cornice already close the tops where the columns meet them.
			_prism(_rect(u, -0.14, 0.225, 0.25), floor_y, ceiling,
					M138_STONE.lightened(0.14), Color.TRANSPARENT, M_STONE)


## The setback follows the main wall's axis. Two cuts at the ends leave open corner rooms
## under the full cornice. Each has a corner post, two stone returns and a real soffit.
func _m138_terrace() -> void:
	kit_front_out(M138_OUTLINE[7], M138_OUTLINE[8], M138_WEST)
	kit_face(-1.0)
	var south := _w(39.4, _face)
	var north := _w(-9.95, _face)
	var roof := kit_ccw(PackedVector2Array([
		south, north, _w(-12.4, -3.6),
		M138_OUTLINE[13] + _a * 0.96, M138_OUTLINE[14] + _a * 0.96,
		M138_OUTLINE[15], M138_OUTLINE[16],
		M138_OUTLINE[17], M138_OUTLINE[18], M138_OUTLINE[19], M138_OUTLINE[20],
		M138_OUTLINE[21], _w(39.4, -11.52),
	]))
	var body := roof
	var deck_y := _g + M138_TERRACE
	var ceiling := _g + M138_TOP - 0.25
	for end: Vector2 in [north, south]:
		var u := _local(end).x
		var into := 1.0 if end == north else -1.0
		var cut := _rect(u - 0.55 * into, -1.0, 3.75, 3.2)
		for piece: PackedVector2Array in Geometry2D.intersect_polygons(body, cut):
			_soffit(piece, ceiling, M138_STONE.darkened(0.14))
		body = Geometry2D.clip_polygons(body, cut)[0]
		var post := u + into * 0.37
		_prism(_rect(post, -1.25, 0.22, 0.22), deck_y, ceiling,
				M138_STONE.lightened(0.09), Color.TRANSPARENT, M_STONE)
	_prism(kit_ccw(body), deck_y, ceiling, M138_STONE, Color.TRANSPARENT, M_STONE)
	var cornice := _ring_out(roof, 0.14)
	var trim := M138_STONE.darkened(0.12)
	_prism(cornice, ceiling, _g + M138_TOP, trim,
			M138_ROOF, M_STONE, M_STONE)
	_strip(roof, cornice, ceiling, trim, true)
	_roof_plant(roof, func(_p: Vector2) -> float: return _g + M138_TOP, 139, 2.5, 2)

	kit_night("flats_warm", M138_TOP)
	var doors: Array[float] = [-4.9, -1.65]
	for u in kit_rhythm(0.0, _front_w, [1, 1, 1, 1, 1, 1, 1, 1, 1]):
		doors.append(u)
	doors.append_array([33.35, 35.45])
	for u in doors:
		kit_casement(u, deck_y + 0.24, 2.13, 0.53, M138_FRAME, PAL_GLASS_DARK, Bars.MULLION, false)
		kit_casement(u, deck_y + 3.59, 0.82, 0.42, M138_FRAME, PAL_GLASS_DARK, Bars.NONE, true)

	# Set the rail near the outer edge of the original terrace, including its short returns.
	var outline := PackedVector2Array(M138_OUTLINE)
	for i in range(4, 14):
		var a := outline[i]
		var b := outline[i + 1]
		var w := kit_front_out(a, b, _out(outline, a, b))
		kit_face(-0.04)
		kit_railing(0.025, w - 0.025, deck_y, deck_y + 0.96, M138_IRON, 0.28, 0.045, true)

	# Above the yard, two plain rows. The open corners are left clear of glass.
	for i in body.size():
		var a := body[i]
		var b := body[(i + 1) % body.size()]
		var out := _out(body, a, b)
		if a.distance_to(b) < 5.0 or out.dot(M138_WEST) > 0.75:
			continue
		var w := kit_front_out(a, b, out)
		kit_night("flats_warm", M138_TOP)
		kit_panes(_spread(0.4, w - 0.4, maxi(1, roundi(w / 3.6))),
				[deck_y + 0.67, deck_y + 3.59], 0.94, 0.84, PAL_GLASS_DARK)


## Square mezzanine openings and joints above the shop level of the two-storey stone base.
func _m138_mezzanine(w: float, centres: Array) -> void:
	kit_bands(0.11, w - 0.11, _g + 3.18, _g + 8.22, 2.2, M138_BASE, true)
	kit_ledge(0.08, w - 0.08, _g + M138_FOOT - 0.19, 0.19, M138_TRIM, 0.095)
	kit_night("flats_warm", M138_TOP)
	kit_casements(centres, [_g + 5.95], 1.08, 0.59, M138_FRAME, PAL_GLASS_DARK, Bars.MULLION)


## The pale link keeps its three measured axes and a fourth on the short step into the theatre.
func _m138_link_front() -> void:
	var w := kit_front_out(M138_OUTLINE[1], M138_OUTLINE[2], M138_WEST)
	var cols: Array[float] = [w - 10.0, w - 6.5, w - 1.8]
	_m138_mezzanine(w, cols)
	_m138_flats(cols, [1])
	kit_ledge(0.06, w - 0.06, _g + M138_LINK_TOP - 0.22, 0.22, M138_TRIM, 0.13)
	_m138_shop(w - 5.2, 3.65, "KURTYNA", Color("#3b3431"), Color("#f4ddbd"), Color.TRANSPARENT)

	w = kit_front_out(M138_OUTLINE[3], M138_OUTLINE[4], M138_WEST)
	_m138_mezzanine(w, [w * 0.5])
	_m138_flats([w * 0.5], [])
	_m138_house_door(w * 0.5)


## Four floors with deeper French windows on the balcony axes of the first and third floors.
func _m138_flats(cols: Array[float], balconies: Array[int]) -> void:
	kit_night("flats_warm", M138_TOP)
	for i in cols.size():
		var u := cols[i]
		kit_flat(3.45)
		for tier: float in [M138_FOOT, M138_MID]:
			var y := _g + tier
			if i in balconies:
				kit_balcony_run(u - 1.03, u + 1.03, y + 0.20, Rail.PICKETS, M138_IRON, M138_STONE, 0.89)
				kit_casement(u, y + 0.28, 2.13, 0.62, M138_FRAME, PAL_GLASS_DARK, Bars.MULLION, false)
			else:
				kit_casement(u, y + 0.79, 1.57, 0.61, M138_FRAME)
			kit_casement(u, y + 3.87, 1.55, 0.61, M138_FRAME)


## The long face reads as nine axes, with four shop/house entries laid out independently below.
func _m138_main_front() -> void:
	var w := kit_front_out(M138_OUTLINE[7], M138_OUTLINE[8], M138_WEST)
	var cols := kit_rhythm(0.0, w, [1, 1, 1, 1, 1, 1, 1, 1, 1])
	_m138_mezzanine(w, cols)
	_m138_flats(cols, [1, 3, 5, 7])
	kit_ledge(0.08, w - 0.08, _g + M138_MID - 0.19, 0.19, M138_TRIM, 0.13)
	_m138_shop(w - 5.3, 4.64, "ANTRAKT", Color("#4b473b"), Color("#fff0cb"), Color.TRANSPARENT)
	var awning_y := _m138_pavement(w - 5.3) + 2.68
	for u: float in [w - 3.15, w - 7.45]:
		var cloth := _rect(u, 0.78, 1.88, 0.86)
		_pyramid(cloth, awning_y, awning_y + 0.63, Color("#f4f1e7"))
		_prism(cloth, awning_y - 0.12, awning_y, Color("#e4ded0"), Color.TRANSPARENT, M_STONE)
		_soffit(cloth, awning_y - 0.12, Color("#d6d0c2"))
	_m138_shop(w - 13.0, 2.74, "PRASA I LOTTO", Color("#2e4965"), Color("#f5f0dd"), Color("#3b6690"))
	_m138_shop(w - 20.6, 3.70, "WIELKI SZEF", Color("#292625"), Color("#efdfc4"), Color.TRANSPARENT)
	_m138_house_door(w - 27.9)


## On the north return, dress the street windows. The yard's walls over five metres have only panes.
func _m138_ends_and_yard() -> void:
	var outline := PackedVector2Array(M138_OUTLINE)
	for i in range(11, outline.size()):
		var a := outline[i]
		var b := outline[(i + 1) % outline.size()]
		var w := kit_front_out(a, b, _out(outline, a, b))
		if i < 14:
			var cols := kit_rhythm(0.0, w, [1, 1, 1] if i == 13 else [1])
			_m138_mezzanine(w, cols)
			_m138_flats(cols, [])
		elif w > 5.0:
			kit_night("flats_warm", M138_TOP)
			kit_paired_panes(_spread(0.38, w - 0.38, maxi(1, roundi(w / 3.5))),
					[_g + 1.8, _g + 5.6, _g + 9.25, _g + 12.35, _g + 15.85, _g + 19.05],
					1.25, 1.38, PAL_GLASS_DARK)


## Sample the pavement half a metre out at each entrance, independently of the roof datum.
func _m138_pavement(u: float) -> float:
	var at := _w(u, 0.5)
	return map.terrain_height(at.x, at.y)


## Shop glass and transoms in three framed bays around a door that starts at local grade.
func _m138_shop(u: float, hw: float, label: String, frame: Color, letters: Color, awning: Color) -> void:
	var foot := _m138_pavement(u)
	var head := foot + 3.12
	var door_hw := 0.69
	var pane_hw := (hw - door_hw - 0.08) * 0.5
	kit_display_window(u, foot, head, door_hw, frame, PAL_GLASS_DARK, true, true)
	for s: float in [-1.0, 1.0]:
		var centre := u + s * (hw - pane_hw)
		kit_display_window(centre, _m138_pavement(centre) + 0.19, head, pane_hw, frame, PAL_GLASS_DARK, true)
	_kbox(u - hw - 0.09, u + hw + 0.09, 0.01, 0.15, head + 0.05, head + 0.61, frame)
	kit_face(0.15)
	var letter_h := minf(0.35, (hw * 2.0 - 0.26) * 7.0 / float(PixelFont.width(label)))
	kit_letters(label, u, head + 0.16, letter_h, letters)
	kit_face(0.0)
	if awning.a > 0.0:
		kit_shop_awning(u, head + 0.045, hw, awning)


## Plain recessed residential door and fanlight, with the stone landing at pavement height.
func _m138_house_door(u: float) -> void:
	var foot := _m138_pavement(u)
	var surround := M138_STONE.lightened(0.06)
	for s: float in [-1.0, 1.0]:
		var jamb := u + s * 0.79
		_kquad(jamb - 0.11, jamb + 0.11, foot, foot + 2.70, 0.08, surround)
	_kquad(u - 0.90, u + 0.90, foot + 2.70, foot + 2.92, 0.08, surround)
	kit_display_window(u, foot, foot + 2.70, 0.68, M138_TRIM, PAL_GLASS_DARK, false, true)


## Theatre doors and two poster cases below the projected lightbox. The local front runs
## north to south so the kit font reads left to right when seen from Marszałkowska.
func _m138_theatre() -> void:
	var w := kit_front_out(M138_OUTLINE[5], M138_OUTLINE[6], M138_WEST)
	var u := w * 0.5
	var foot := _m138_pavement(u)
	_m138_mezzanine(w, _spread(0.0, w, 3))
	kit_display_window(u, foot, foot + 3.10, 1.20, M138_IRON, Color("#677177"), true, true)
	for side: int in [-1, 1]:
		var at := u + side * 2.66
		_m138_poster(at, _m138_pavement(at) + 0.73, side)
	_m138_marquee(u, foot + 3.3)
	kit_face(0.83)
	var name := "TEATR TRÓJKĄT"
	var h := 0.90
	var name_u := u + 0.48
	var tip := Vector2(name_u - float(PixelFont.width(name)) * h / 14.0 - 0.62, foot + 5.95)
	var a := tip + Vector2(-0.49, -0.90)
	var b := tip + Vector2(0.49, -0.90)
	var c := tip + Vector2(0.0, -0.17)
	var d := tip + Vector2(-0.35, -0.82)
	var e := tip + Vector2(0.35, -0.82)
	var v := _face + 0.04
	_ktri(a.x, a.y, b.x, b.y, e.x, e.y, v, M138_RED, M_LAMP)
	_ktri(a.x, a.y, e.x, e.y, d.x, d.y, v, M138_RED, M_LAMP)
	_ktri(b.x, b.y, tip.x, tip.y, c.x, c.y, v, M138_RED, M_LAMP)
	_ktri(b.x, b.y, c.x, c.y, e.x, e.y, v, M138_RED, M_LAMP)
	_ktri(tip.x, tip.y, a.x, a.y, d.x, d.y, v, M138_RED, M_LAMP)
	_ktri(tip.x, tip.y, d.x, d.y, c.x, c.y, v, M138_RED, M_LAMP)
	kit_letters(name, name_u, foot + 5.03, h, M138_RED, M_LAMP, true)
	# A small steel carrier ties the projected letters back to the lightbox.
	_kbox(u - 5.41, u + 5.39, 0.71, 0.79, foot + 5.02, foot + 5.11, M138_IRON)
	for x: float in [u - 4.28, u, u + 4.28]:
		_kbox(x - 0.045, x + 0.045, 0.72, 0.77, foot + 4.58, foot + 5.02, M138_IRON)


## Three lit vertical faces with a dark top and soffit. The two small returns carry
## the bulb lines around the ends; the street-facing face has room for the full play title.
func _m138_marquee(u: float, low: float) -> void:
	var o := _o
	var end := _w(_front_w, 0.0)
	var left := u - 5.0
	var right := u + 5.0
	var depth := M138_MARQUEE_DEPTH
	var box := _rect(u, depth * 0.5, 5.0, depth * 0.5)
	_cap(box, low + 1.30, M138_IRON)
	_soffit(box, low, M138_IRON.darkened(0.15))
	_m138_lightbox_face(left, right, low, depth)
	kit_face(depth)
	var ink := Color("#222020")
	kit_letters("DZIŚ GRAMY", u, low + 0.73, 0.37, ink)
	kit_letters("KEBAB W TRZECH AKTACH", u, low + 0.20, 0.48, ink)

	var along := _a
	var left_back := _w(left, 0.0)
	var left_front := _w(left, depth)
	var right_back := _w(right, 0.0)
	var right_front := _w(right, depth)
	kit_front_out(left_back, left_front, -along)
	_m138_lightbox_face(0.0, depth, low, 0.0)
	kit_front_out(right_back, right_front, along)
	_m138_lightbox_face(0.0, depth, low, 0.0)
	kit_front(o, end)


## A dimmer white face and brighter warm bulbs share the building's existing emission family.
func _m138_lightbox_face(u0: float, u1: float, low: float, v: float) -> void:
	_kquad(u0, u1, low, low + 1.3, v, Color("#d9d7ce"), M_LAMP)
	var count := roundi((u1 - u0) / 0.35)
	for row: float in [low + 0.095, low + 1.205]:
		for u: float in _spread(u0, u1, count):
			_kquad(u - 0.047, u + 0.047, row - 0.047, row + 0.047, v + 0.052, M138_BULB, M_LAMP)


## The two backlit poster cases have warm bulb borders and simple original play graphics.
func _m138_poster(u: float, y: float, side: int) -> void:
	var paper := Color("#b9a58a") if side < 0 else Color("#ad7c65")
	_kbox(u - 0.72, u + 0.72, 0.0, 0.14, y, y + 1.72, M138_IRON)
	_kquad(u - 0.54, u + 0.54, y + 0.17, y + 1.55, 0.175, paper, M_LAMP)
	_ktri(u - 0.47, y + 0.30, u + 0.47, y + 0.30, u + side * 0.24, y + 1.13,
			0.212, Color("#633e35"))
	_kquad(u - 0.36, u + 0.36, y + 1.25, y + 1.33, 0.215, Color("#432a27"))
	for dx: float in [-0.63, 0.63]:
		for i in 6:
			var bulb := y + 0.11 + i * 0.30
			_kquad(u + dx - 0.027, u + dx + 0.027, bulb - 0.027, bulb + 0.027, 0.192, M138_BULB, M_LAMP)
	for dx: float in [-0.32, 0.0, 0.32]:
		for dy: float in [0.11, 1.61]:
			_kquad(u + dx - 0.027, u + dx + 0.027, y + dy - 0.027, y + dy + 0.027,
					0.192, M138_BULB, M_LAMP)
