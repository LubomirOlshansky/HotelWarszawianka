extends "res://scripts/shop_dress.gd"
## Ground floors for the street cameras: whole rows of shops, doors, gates and windows in six kinds of Warsaw house.

const GF_TRADES := ["piekarnia", "kwiaty", "ksiazki", "kawa", "bar_mleczny", "pierogi", "szewc",
		"apteka", "cukiernia", "optyk", "spozywczy", "plyty", "wino", "foto", "lampy", "moda"]
const GF_CANVAS := ["#993e32", "#276055", "#bc8030", "#395579", "#873849"]
const GF_GLASS := Color("#466471")
const GF_BRASS := Color("#d4a75f")


## These are the three independent rhythms. Keep the remaining families explicit for the next pass.
func _gf_family(spec: Dictionary) -> String:
	match spec.get("kit", "kamienica"):
		"interwar": return "kamienica"
		"blok": return "pawilon"
		"biuro": return "mdm"
		"pawilon": return "pawilon"
		"mdm": return "mdm"
	return "kamienica"


## Reserve a real carriage opening and a narrower stair bay before distributing the shop widths.
func _gf_deal(width: float, family: String, seed: int) -> Array[Dictionary]:
	var units: Array[Dictionary] = []
	var old := family == "kamienica"
	var gate := old and width >= 16.0
	var door := family != "pawilon" and width >= 8.0
	var shops := width - (3.65 if gate else 0.0) - (2.6 if door and old else 0.0)
	var pitch := 4.1 if family == "mdm" else 4.9
	var count := maxi(1, roundi(shops / pitch))
	for i in count:
		units.append({"k": "shop", "w": shops / count})
	if door:
		var stair := posmod(seed, count)
		if old:
			units.insert(stair, {"k": "door", "w": 2.6})
		else:
			units[stair]["k"] = "door"
	if gate:
		units.insert(1 + posmod(seed / 2, count - 1), {"k": "gate", "w": 3.65})
	return units


## Fill only missing choices, so a row returned to us as spec.units keeps the same shop names and colours.
func _gf_choose(unit: Dictionary, family: String, s: int, prev: Dictionary, arcade: bool) -> void:
	var trade: String = GF_TRADES[s % GF_TRADES.size()]
	if trade == prev.get("trade", ""):
		trade = GF_TRADES[(s + 1) % GF_TRADES.size()]
	unit.get_or_add("trade", trade)
	var data := kit_shop_trade(unit.trade)
	var names: Array = data.names
	unit.get_or_add("name", names[(s >> 5) % names.size()])
	var paints: Array = data.paints
	var p := (s >> 8) % paints.size()
	if paints[p][0] == prev.get("paint", ""):
		p = (p + 1) % paints.size()
	unit.get_or_add("paint", paints[p][0])
	var styles := ["painted", "glass", "box"]
	if family == "mdm":
		styles = ["letters", "neon"]
	elif family == "pawilon":
		styles = ["band", "box", "band", "glass"]
	var style := (s >> 11) % styles.size()
	if styles[style] == prev.get("sign", ""):
		style = (style + 1) % styles.size()
	unit.get_or_add("sign", styles[style])
	var ink := Color(paints[p][1])
	if family == "mdm" and unit.sign == "letters" and ink.get_luminance() > 0.5:
		ink = Color("#49382b")
	unit.get_or_add("ink", "#" + ink.to_html(false))
	var cloth := ""
	if family != "pawilon" and not arcade and (s >> 16) % (2 if family == "kamienica" else 5) == 0:
		var c := (s >> 19) % GF_CANVAS.size()
		if GF_CANVAS[c] == prev.get("awning", ""):
			c = (c + 1) % GF_CANVAS.size()
		cloth = GF_CANVAS[c]
	unit.get_or_add("awning", cloth)
	unit.get_or_add("blade", data.blade if (s >> 22) % 3 != 0 and family != "pawilon" else "")


## Scale authored weights without modifying the caller's dictionaries. Derive every choice from the row seed
## and index, independent of the order in which the city worker builds neighbouring houses.
func kit_ground_units(width: float, spec: Dictionary) -> Array[Dictionary]:
	var units: Array[Dictionary] = []
	if width <= 0.0:
		return units
	var seed := int(spec.get("seed", 7))
	var family := _gf_family(spec)
	for item: Dictionary in spec.get("units", []):
		units.append(item.duplicate())
	if units.is_empty():
		units = _gf_deal(width, family, seed)
	var total := 0.0
	for unit in units:
		unit.w = maxf(0.1, float(unit.get("w", 5.0)))
		total += unit.w
	var prev := {}
	var used := 0.0
	for i in units.size():
		var unit := units[i]
		unit.w = width - used if i == units.size() - 1 else width * unit.w / total
		used += unit.w
		unit.get_or_add("k", "shop")
		if unit.k == "shop":
			_gf_choose(unit, family, hash([seed, i]), prev, spec.get("arcade", false))
			prev = unit
	return units


## A row shares one fascia datum, even on a hill. Only the step, joinery and plinth follow the pavement.
class GroundRow:
	var old: bool
	var strip: bool
	var arcade: bool
	var stone: Color
	var base: Color
	var trim: Color
	var foot: float
	var top: float
	var head: float
	var face: float
	var glass: float
	var sign_top: float
	var slab: bool
	var commercial := false
	var pair_right := false


func _gf_point(u: float, y: float, v: float) -> Vector3:
	var p := _w(u, v)
	return Vector3(p.x, y, p.y)


## A tread or soffit. The two depths can also have different heights, for chamfers and canvas.
func _gf_shelf(l: float, r: float, back: float, front: float, y: float, rise: float, col: Color, up := true) -> void:
	var n := Vector3(-_b.x * rise, front - back, -_b.y * rise).normalized()
	_quad(_gf_point(l, y, back), _gf_point(r, y, back), _gf_point(r, y + rise, front),
			_gf_point(l, y + rise, front), n if up else -n, col)


func _gf_side(x: float, back: float, front: float, y: float, h: float, side: float, col: Color) -> void:
	var keep := _face
	kit_face(back)
	_kcheek(x, y, h, front, side, col)
	kit_face(keep)


## A projecting strip with no hidden back. Exposed ends matter when seen from the car.
func _gf_lip(l: float, r: float, back: float, front: float, y: float, h: float, col: Color, underside := true) -> void:
	_kquad(l, r, y, h, front, col)
	_gf_side(l, back, front, y, h, -1, col)
	_gf_side(r, back, front, y, h, 1, col)
	_gf_shelf(l, r, back, front, h, 0, col)
	if underside:
		_gf_shelf(l, r, back, front, y, 0, col.darkened(0.22), false)


## The string course is a single stepped profile, so adjacent shops never stack end caps.
func _gf_crown(row: GroundRow, l: float, r: float) -> void:
	var f := row.face
	var t := row.top
	if row.old:
		_gf_lip(l, r, f, f + 0.28, t - 0.16, t, row.trim)
		_kquad(l, r, t - 0.32, t - 0.16, f + 0.13, row.stone)
		_gf_shelf(l, r, f, f + 0.13, t - 0.32, 0, row.base, false)
		for x: float in [l, r]:
			_gf_side(x, f, f + 0.13, t - 0.32, t - 0.16, -1 if x == l else 1, row.stone)
	elif row.strip and row.slab:
		_gf_lip(l, r, f, f + 1.3, row.head, row.head + 0.18, Color("#f8edd6"))
	elif not row.strip:
		_gf_lip(l, r, f, f + 0.31, t - 0.19, t, row.trim)


## Each solid between two reveals belongs to the row once. V-cut beds read in shadow from both directions.
func _gf_pier(row: GroundRow, l: float, r: float, level: float, joints: int) -> void:
	if r - l < 0.005:
		return
	var f := row.face
	var y := level + 0.45
	# On a purely residential wall spend the small allowance on the opening itself.
	if not row.commercial:
		_kquad(l, r, row.foot, y, f, row.base)
		_kquad(l, r, y, row.top, f, row.stone)
		return
	if row.strip:
		_kquad(l, r, row.foot, row.top, f, row.trim)
		return
	if row.old:
		_kquad(l, r, row.foot, y, f, row.base)
		# End strips are half piers. Keep two strong cuts on these narrow returns.
		if r - l < 0.54:
			joints = 2
		var pitch := (row.head - y) / (joints + 1)
		for j in joints:
			var bed := level + 0.45 + pitch * (j + 1)
			_kquad(l, r, y, bed - 0.055, f, row.stone)
			_gf_shelf(l, r, f - 0.05, f, bed, -0.055, row.stone)
			_gf_shelf(l, r, f - 0.05, f, bed, 0.055, row.stone.darkened(0.25), false)
			y = bed + 0.055
		_kquad(l, r, y, row.top, f, row.stone)
		return
	_kquad(l, r, row.head, row.top, f, row.stone)
	var behind := f - 0.6 if row.arcade else f
	var cap := row.head - 0.24
	_kquad(l, r, row.foot, y, f + 0.23, row.base)
	_gf_shelf(l, r, f + 0.18, f + 0.23, y, 0, row.trim)
	_kquad(l, r, y, cap, f + 0.18, row.stone)
	_kquad(l, r, cap, row.head, f + 0.28, row.trim)
	_gf_shelf(l, r, f + 0.18, f + 0.28, cap, 0, row.base, false)
	for x: float in [l, r]:
		var side := -1 if x == l else 1
		_gf_side(x, behind, f + 0.23, row.foot, y, side, row.base)
		_gf_side(x, behind, f + 0.18, y, cap, side, row.stone.darkened(0.12))
		_gf_side(x, behind, f + 0.28, cap, row.head, side, row.trim)
	_gf_shelf(l, r, f, f + 0.28, row.head, 0, row.trim)
	if row.arcade:
		_ktrap(l, row.foot, row.head, r, row.foot, row.head, behind, row.stone, false)
		_gf_shelf(l, r, row.glass, behind, row.head, 0, row.stone.darkened(0.23), false)
		_kquad(l, r, row.foot, row.head, row.glass, row.stone.darkened(0.27))


## The aperture has real jambs and a faceted vault. Project each segment down the opening to
## the fanlight or courtyard. The top strip closes the wall even above the arch's highest point.
func _gf_arch(row: GroundRow, l: float, r: float, spring: float, rise: float, v: float, col: Color, mode: float) -> void:
	var f := row.face
	var gate := v < f - 1.0
	var parts := 6 if rise > 0.5 else 4
	var a := Vector2(l, spring)
	for i in range(1, parts + 1):
		var angle := PI * i / parts
		var b := Vector2(lerpf(l, r, (1.0 - cos(angle)) * 0.5), spring + rise * sin(angle))
		if i == parts:
			b = Vector2(r, spring)
		_ktrap(a.x, a.y, row.top, b.x, b.y, row.top, f, row.stone)
		var normal := (b - a).orthogonal().normalized()
		_quad(_gf_point(a.x, a.y, f), _gf_point(b.x, b.y, f), _gf_point(b.x, b.y, v),
				_gf_point(a.x, a.y, v), Vector3(_a.x * normal.x, normal.y, _a.y * normal.x), row.stone.darkened(0.43))
		_ktri((l + r) * 0.5, spring, a.x, a.y, b.x, b.y, v, col, mode)
		if gate:
			# The stone archivolt follows exactly the same chords as the soffit.
			var start := PI * (i - 1) / parts
			var outer_a := a + Vector2(-cos(start), sin(start)) * 0.155
			var outer_b := b + Vector2(-cos(angle), sin(angle)) * 0.155
			_ktri(a.x, a.y, b.x, b.y, outer_a.x, outer_a.y, f + 0.035, row.trim)
			_ktri(outer_a.x, outer_a.y, outer_b.x, outer_b.y, b.x, b.y, f + 0.035, row.trim)
		a = b
	var u := (l + r) * 0.5
	var y := spring + rise
	var cap := y + (0.21 if gate else 0.03)
	if not gate:
		_kquad(l, r, spring - 0.07, spring, v + 0.035, row.trim)
		_kquad(u - 0.04, u + 0.04, spring, y, v + 0.065, row.trim)
	_ktri(u - 0.115, y - 0.15, u + 0.115, y - 0.15, u + 0.185, cap, f + 0.07, row.trim)
	_ktri(u - 0.115, y - 0.15, u - 0.185, cap, u + 0.185, cap, f + 0.07, row.trim)


## Folded leaves, two stone wheel guards, a warm light and a glimpse of the brighter courtyard.
func _gf_gate(row: GroundRow, l: float, r: float, g: float, spring: float, rise: float) -> void:
	var f := row.face
	var v := f - 1.4
	var u := (l + r) * 0.5
	var yard := Color("#e9cf9c")
	_gf_arch(row, l, r, spring, rise, v, yard, M_STONE)
	_kquad(l, r, row.foot, spring, v, yard)
	_kquad(l, r, g, g + 0.62, v + 0.035, row.base)
	var lintel := minf(g + 2.48, spring - 0.18)
	_kquad(u - 0.55, u + 0.55, g + 0.78, lintel, v + 0.035, row.trim)
	_kquad(u - 0.43, u + 0.43, g + 0.88, lintel - 0.1, v + 0.065, GF_GLASS, _lit_flat(u, g + 1.0))
	_kquad(u - 0.04, u + 0.04, g + 0.88, lintel - 0.1, v + 0.095, row.trim)
	_kquad(u - 0.62, u + 0.62, g + 0.76, g + 0.86, v + 0.095, row.trim)
	_gf_shelf(l, r, v, f, g + 0.11, 0, row.base)
	_kquad(l, r, row.foot, g + 0.11, f, row.base)
	for side: float in [-1, 1]:
		var x := l if side < 0 else r
		_gf_side(x, v, f, row.foot, spring, -side, row.stone.darkened(0.4))
		_gf_side(x - side * 0.08, v, f - 0.16, g + 0.11, spring, -side, Color("#53362a"))
		var leaf := x - side * 0.115
		for y: float in [g + 0.57, spring - 0.38]:
			_gf_side(leaf, v, f - 0.16, y, y + 0.105, -side, Color("#362923"))
		var guard := x - side * 0.14
		_gf_lip(guard - 0.12, guard + 0.12, f - 0.22, f + 0.16, g - 0.22, g + 0.54, row.base, false)
	_gf_lamp(u, f - 0.65, spring + rise, 0.15, 0.25)


## Ceiling fittings only need sides and the glowing underside, visible to a driver under the vault.
func _gf_lamp(u: float, v: float, h: float, radius: float, drop: float) -> void:
	var lamp := Color("#ffdb90")
	_mode = M_LAMP
	_kquad(u - radius, u + radius, h - drop, h, v + 0.14, lamp, M_LAMP)
	_gf_side(u - radius, v - 0.14, v + 0.14, h - drop, h, -1, lamp)
	_gf_side(u + radius, v - 0.14, v + 0.14, h - drop, h, 1, lamp)
	_gf_shelf(u - radius, u + radius, v - 0.14, v + 0.14, h - drop, 0, lamp, false)
	_mode = M_STONE


## A hexagonal opal disc costs four triangles. The surrounding stone supplies its back.
func _gf_disc(u: float, y: float, v: float) -> void:
	for i in 4:
		var a := PI * (i + 1) / 3.0
		var b := PI * (i + 2) / 3.0
		_ktri(u + 0.15, y, u + cos(a) * 0.15, y + sin(a) * 0.15,
				u + cos(b) * 0.15, y + sin(b) * 0.15, v, Color("#ffdf9b"), M_LAMP)


## Centre the two pulls on the meeting stile. Keep an unbroken fanlight over the leaves.
func _gf_entry(row: GroundRow, l: float, r: float, g: float, h: float, s: int, number: String) -> void:
	var v := row.glass
	var u := (l + r) * 0.5
	var oak: Color = [Color("#234437"), Color("#652d2c"), Color("#543827")][s % 3] if row.old else Color("#68422a")
	var rail := minf(h - 0.13, g + 2.64)
	_kquad(l, r, row.foot, h, v, oak)
	_kquad(l + 0.1, r - 0.1, rail + 0.07, h - 0.08, v + 0.035, GF_GLASS, _lit_flat(u, rail))
	_kquad(u - 0.038, u + 0.038, g + 0.14, h, v + 0.065, oak.lightened(0.17))
	var tread := v + 0.4 if row.arcade else row.face + 0.24
	_kquad(l, r, row.foot, g + 0.14, tread, row.base)
	_gf_shelf(l, r, v, tread, g + 0.14, 0, row.base)
	for x: float in [l, r]:
		_gf_side(x, v if row.arcade else row.face, tread, row.foot, g + 0.14, -1 if x == l else 1, row.base)
	if not row.old:
		_kquad(l + 0.12, r - 0.12, g + 0.32, g + 0.83, v + 0.035, oak.lightened(0.12))
	for x: float in [l, u]:
		var end := x + (r - l) * 0.5
		if row.old:
			_kquad(x + 0.12, end - 0.12, g + 0.32, g + 0.83, v + 0.035, oak.lightened(0.12))
		_kquad(x + 0.12, end - 0.12, g + 0.96, rail - 0.1, v + 0.035,
				oak.darkened(0.29) if row.old else GF_GLASS, M_STONE if row.old else _lit_flat(u, g + 1.0))
		var handle := u + (-0.15 if x == l else 0.15)
		_kquad(handle - 0.04, handle + 0.04, g + 1.06, g + 1.42, v + 0.095, GF_BRASS)
		if not row.old:
			_kquad(x + 0.12, end - 0.12, g + 1.66, g + 1.74, v + 0.065, oak)
			_kquad((x + end) * 0.5 - 0.035, (x + end) * 0.5 + 0.035, g + 0.96, rail - 0.1, v + 0.095, oak)
	var f := row.face + (0.18 if row.commercial and not row.old and not row.strip else 0.0)
	for x: float in [l, r]:
		var jamb := x + (-0.11 if x == l else 0.11)
		_kquad(jamb - 0.11, jamb + 0.11, g, h, f + 0.03, row.trim)
		if not row.old:
			_gf_disc(jamb, g + 2.1, f + 0.065)
	if row.old:
		_gf_lip(l - 0.26, r + 0.26, f, f + 0.28, h, h + 0.18, row.trim)
	if not number.is_empty():
		kit_face(v + 0.1)
		kit_letters(number, u, rail - 0.43, 0.24, GF_BRASS)
		kit_face(row.face)


## A display is an open-fronted case. Its lit plane is behind the goods so their silhouettes
## survive at night. Split the case only for a central doorway.
func _gf_case(row: GroundRow, l: float, r: float, sill: float, rail: float, frame: Color,
		trade: String, s: int, mode: float) -> void:
	if r - l < 0.1:
		return
	var v := row.glass
	var back := v - 0.45
	var lining := Color("#8b8173")
	_kquad(l, r, row.foot, sill, v, frame)
	_kquad(l, r, sill, rail, back, GF_GLASS, mode)
	_gf_shelf(l, r, back, v, sill, 0, lining)
	_gf_shelf(l, r, back, v, rail, 0, lining.darkened(0.23), false)
	_gf_side(l, back, v, sill, rail, 1, lining)
	_gf_side(r, back, v, sill, rail, -1, lining)
	if row.old:
		var panels := maxi(1, roundi((r - l) / 1.2))
		for i in panels:
			var x := lerpf(l, r, float(i) / panels)
			_kquad(x + 0.11, x + (r - l) / panels - 0.11, sill - 0.37, sill - 0.095, v + 0.035, frame.lightened(0.15))
		_kquad(l, r, sill - 0.075, sill, v + 0.065, frame.lightened(0.3))
	kit_shop_goods(l, r, sill, rail, back, v, trade, s)


## The return walls of the shop entrance are deeper than the joinery, with a separate stone tread.
func _gf_shop_door(row: GroundRow, l: float, r: float, step: float, rail: float, frame: Color, mode: float) -> void:
	var v := row.glass
	var d := v - (0.5 if row.old else 0.12)
	var u := (l + r) * 0.5
	_kquad(l, r, row.foot, rail, d, frame)
	_kquad(l + 0.085, r - 0.085, step + 0.27, rail - 0.08, d + 0.03, GF_GLASS.darkened(0.23), mode)
	for x: float in [l, r]:
		_gf_side(x, d, v, row.foot, rail, 1 if x == l else -1, frame.darkened(0.21))
	_gf_shelf(l, r, d, v, rail, 0, frame.darkened(0.34), false)
	if row.strip:
		_kquad(u - 0.05, u + 0.05, step, rail, d + 0.06, frame)
		_kquad(l, r, step + 1.0, step + 1.09, d + 0.09, frame)
	elif row.old:
		_kquad(r - 0.23, r - 0.16, step + 0.86, step + 1.31, d + 0.065, GF_BRASS)
	else:
		_kquad(l, r, step + 0.95, step + 1.06, d + 0.065, GF_BRASS)
	var front := row.face + 0.28 if row.strip else v + 0.18 if row.arcade else row.face + 0.19
	_kquad(l, r, row.foot, step, front, row.base)
	_gf_shelf(l, r, d, front, step, 0, row.base)
	for x: float in [l, r]:
		_gf_side(x, v, front, row.foot, step, -1 if x == l else 1, row.base)


## A folded, solid-colour canvas with a deep valance. Two skins keep the fabric visible from below.
func _gf_awning(l: float, r: float, y: float, col: Color) -> void:
	var f := _face
	_gf_shelf(l, r, f, f + 1.18, y, -0.44, col)
	_gf_shelf(l, r, f, f + 1.18, y - 0.06, -0.44, col.darkened(0.18), false)
	_kquad(l, r, y - 0.67, y - 0.44, f + 1.18, col.darkened(0.13))
	for x: float in [l, r]:
		var n := _a if x == r else -_a
		_quad(_gf_point(x, y, f), _gf_point(x, y - 0.44, f + 1.18), _gf_point(x, y - 0.67, f + 1.18),
				_gf_point(x, y - 0.06, f), Vector3(n.x, 0, n.y), col)


## Lane B gets the mounting plane, including the offset of the stone coffer or projecting pier.
func _gf_signs(row: GroundRow, l: float, r: float, g: float, unit: Dictionary, mode: float) -> void:
	var paint := Color(unit.paint)
	var ink := Color(unit.ink)
	var lit := mode != M_PAVILION + 0.96875
	var f := row.face
	var start := row.head + (0.22 if row.strip and row.slab else 0.035 if row.old else 0.08)
	if row.old:
		_gf_lip(l, r, f, f + 0.16, row.sign_top, row.sign_top + 0.09, paint.lightened(0.16))
	elif not row.strip:
		_kquad(l, r, row.head, row.sign_top + 0.08, f + 0.03, row.trim)
		_kquad(l + 0.09, r - 0.09, start, row.sign_top, f + 0.06, row.stone.darkened(0.18))
		kit_face(f + 0.06)
	kit_shop_sign(l, r, start, row.sign_top, unit.name, unit.sign, paint, ink, lit)
	kit_face(f)
	if unit.awning != "" and row.head - g >= 3.1 and not (row.strip and row.slab):
		_gf_awning(l, r, row.head, Color(unit.awning))
	if unit.blade != "":
		var half := 1.1 if unit.blade == "board" else 0.5
		var y := minf(row.top - half, maxf(g + 2.68 + half, row.head - (0.36 if row.old else 0.68)))
		# Mount on the lintel instead if the pavement leaves no space below the capital.
		if not row.old and not row.strip and absf(row.head - y) < 0.62:
			y = minf(row.top - half, row.head + 0.12)
		if y - half >= g + 2.65:
			if not row.old and not row.strip and y < row.head - 0.62:
				kit_face(f + 0.18)
			kit_shop_blade(l - 0.19 if not row.strip else l + 0.16, y, unit.blade, unit.name, paint, ink, lit)
			kit_face(f)


## The door occupies a whole grid cell on MDM and aluminium fronts. The oldest shops have
## individual timber pilasters and a lower rail below a divided fanlight.
func _gf_shop(row: GroundRow, l: float, r: float, g: float, h: float, unit: Dictionary, s: int,
		grade: float, mid: float) -> Dictionary:
	var frame := Color(unit.paint) if row.old else row.trim if row.strip else Color("#554133")
	var mode := kit_shop_glass(unit.trade, s)
	var v := row.glass
	var w := r - l
	var cells := maxi(2, roundi(w / (2.08 if row.strip else 1.06)))
	var door := minf(w * 0.48, 1.09) if row.old else w / cells
	if row.strip:
		door = clampf(door, minf(w * 0.5, 1.8), 2.4)
	# A right-hand pair followed by a left-hand pair looks like a single four-leaf door.
	var side := int(row.pair_right) if row.strip else (s >> 4) % 2
	var centre := row.old and w > 3.65 and s % 4 == 0 and is_equal_approx(h, row.head)
	var a := l + (w - door) * (0.5 if centre else float(side))
	var b := a + door
	var step := g + (0.22 if row.strip else 0.145) + grade * ((a + b) * 0.5 - mid)
	var sill := g + (0.55 if row.old else 0.24 + absf(grade) * w * 0.5)
	var rail := minf(h - 0.12, maxf(step + 2.12, minf(g + 2.83, h - 0.59)))
	# Keep the two case sides off the door returns. The intervening post closes the gap.
	var post := 0.065 if row.old else 0.06
	var left := a - post if a > l + 0.1 else l
	var right := b + post if b < r - 0.1 else r
	_kquad(left, a, row.foot, rail, v, frame)
	_kquad(b, right, row.foot, rail, v, frame)
	_kquad(l, r, rail, h, v, GF_GLASS.lightened(0.12), mode)
	_kquad(l, r, rail - 0.045, rail + 0.045, v + 0.04, frame)
	_gf_case(row, l, left, sill, rail, frame, unit.trade, s, mode)
	_gf_case(row, right, r, sill, rail, frame, unit.trade, s, mode)
	_gf_shop_door(row, a, b, step, rail, frame, mode)
	for i in range(1, cells):
		var x := l + i * w / cells
		if row.strip:
			x = lerpf(b, r, float(i - 1) / (cells - 1)) if side == 0 else lerpf(l, a, float(i) / (cells - 1))
		_kquad(x - 0.04, x + 0.04, rail + 0.045 if row.old else sill, h, v + 0.07, frame)
	if row.old:
		for x: float in [a, b]:
			if x > l + 0.1 and x < r - 0.1:
				_kquad(x - 0.065, x + 0.065, step, rail - 0.045, v + 0.07, frame)
		for x: float in [l + 0.075, r - 0.075]:
			_kquad(x - 0.075, x + 0.075, row.foot, h, v + 0.095, frame.lightened(0.08))
			_kquad(x - 0.075, x + 0.075, h - 0.18, h, v + 0.13, frame.lightened(0.27))
	_gf_signs(row, l, r, g, unit, mode)
	if mode != M_PAVILION + 0.96875:
		kit_paving_spill(l, r, row.face + 0.26, row.face + 1.85, Color("#edc583"))
	return {"sill": sill, "clear_head": rail}


## One terrazzo nosing follows the street across shop boundaries. Behind the columns the same
## ruled surface is the arcade pavement, continuing past the end of the map's sidewalk mesh.
func _gf_walk(row: GroundRow, l: float, r: float, level: float, grade: float) -> void:
	var y := level + (0.11 if row.strip else 0.03)
	var dy := grade * (r - l) * 0.5
	var f := row.face + (0.46 if row.strip else 0.0)
	var n := Vector3(-_a.x * grade, 1.0, -_a.y * grade).normalized()
	_quad(_gf_point(l, y - dy, row.glass), _gf_point(r, y + dy, row.glass),
			_gf_point(r, y + dy, f), _gf_point(l, y - dy, f), n, row.base.lightened(0.36))
	_ktrap(l, row.foot, y - dy, r, row.foot, y + dy, f, row.base)


## A single turquoise ceramic pilaster breaks the aluminium rhythm. Folded ribs catch low side light.
func _gf_ceramic(row: GroundRow, l: float, r: float) -> void:
	var f := row.face
	var tile := Color("#238581")
	_gf_lip(l, r, f, f + 0.09, row.foot, row.head - 0.03, tile, false)
	for i in 3:
		var x := l + 0.05 + i * 0.15
		_gf_lip(x, x + 0.07, f + 0.09, f + 0.14, row.foot, row.head - 0.03, tile.lightened(0.29), false)


## Interpolate only the pavement. A long shop on a slope still has a level door threshold.
func _gf_grade(units: Array[Dictionary], levels: Array[float], i: int, x: float) -> float:
	if units.size() == 1 and map != null:
		var p := _w(x, _face)
		var q := _w(x + units[i].w, _face)
		return clampf((map.terrain_height(q.x, q.y) - map.terrain_height(p.x, p.y)) / units[i].w, -0.12, 0.12)
	var a := maxi(0, i - 1)
	var b := mini(mini(levels.size(), units.size()) - 1, i + 1)
	if b <= a:
		return 0.0
	var run: float = (units[a].w + units[b].w) * 0.5
	if b - a == 2:
		run += units[i].w
	return (levels[b] - levels[a]) / run


## Return the aperture in the same coordinates used to draw it, including a gate's lower spring.
func _gf_opening(row: GroundRow, unit: Dictionary, kind: String, l: float, r: float, g: float,
		mid: float, grade: float, s: int) -> Dictionary:
	var h := row.head
	var sill := g
	var clear := h
	if kind == "gate":
		var rise := maxf(0.14, minf((r - l) * 0.5, row.top - g - 2.95))
		clear = row.top - 0.66 - rise
		h = clear + rise
		_gf_gate(row, l, r, g, clear, rise)
	else:
		var rise := 0.0
		if row.old and kind == "shop" and s % 3 != 0 and unit.awning == "":
			rise = minf(h - g - 2.63, 0.27 if s % 3 == 1 else 0.61)
		clear = h - maxf(0.0, rise)
		if rise > 0.08:
			_gf_arch(row, l, r, clear, rise, row.glass, GF_GLASS, kit_shop_glass(unit.trade, s))
		else:
			clear = h
			_kquad(l, r, h, row.top, row.face, row.stone)
			_gf_shelf(l, r, row.glass, row.face, h, 0, row.stone.darkened(0.23), false)
		if not row.arcade:
			for edge: float in [l, r]:
				_gf_side(edge, row.glass, row.face, row.foot, clear, 1 if edge == l else -1, row.stone.darkened(0.2))
		else:
			_gf_lamp(mid, row.face - 1.28, h, 0.23, 0.09)
		match kind:
			"shop":
				var shop := _gf_shop(row, l, r, g, clear, unit, s, grade, mid)
				sill = shop.sill
				clear = shop.clear_head
			"door":
				_gf_entry(row, l, r, g, h, s, str(unit.get("number", "")))
				clear = minf(h - 0.13, g + 2.64)
			_:
				kind = "window"
				sill = g + 0.91
				_kquad(l, r, row.foot, sill, row.glass, row.stone)
				_kquad(l, r, sill, h, row.glass, GF_GLASS, _lit_flat(mid, sill))
				_kquad(mid - 0.04, mid + 0.04, sill, h, row.glass + 0.04, row.trim)
				_kquad(l, r, h - 0.51, h - 0.43, row.glass + 0.07, row.trim)
	return {"u": Vector2(l, r), "kind": kind, "threshold": g, "sill": sill, "head": h, "clear_head": clear}


## Emit one continuous front. A record describes the actual aperture between masonry jambs.
## head includes the arch while clear_head stops at the spring or first obstructing rail.
func kit_ground_row(u0: float, u1: float, bottom: float, top: float, levels: Array[float], spec: Dictionary) -> Array[Dictionary]:
	var records: Array[Dictionary] = []
	var units := kit_ground_units(u1 - u0, spec)
	if units.is_empty():
		return records
	var seed := int(spec.get("seed", 7))
	var family := _gf_family(spec)
	var row := GroundRow.new()
	row.old = family == "kamienica"
	row.strip = family == "pawilon"
	row.arcade = family == "mdm" and spec.get("arcade", false)
	row.commercial = row.arcade or units.any(func(item: Dictionary) -> bool: return item.k == "shop")
	row.pair_right = posmod(seed, 2) == 1
	row.stone = Color(spec.get("stone", "#e1c49c" if row.old else "#d6c6ad"))
	row.base = Color(spec.get("plinth", "#877d73" if row.old else "#a49a8c"))
	row.trim = Color(spec.get("frame", "#f4dfbb" if row.old else "#ccd4d1" if row.strip else "#efe1c9"))
	row.face = _face
	row.glass = _face - (2.2 if row.arcade else 0.35 if row.old else 0.08 if row.strip else 0.5)
	row.foot = bottom
	row.top = top
	row.slab = spec.get("slab", true)
	var highest: float = levels.max() if not levels.is_empty() else _g
	row.sign_top = top - (0.52 if row.old else 0.07 if row.strip else 0.33)
	row.head = minf(row.sign_top - 0.48, maxf(highest + 2.56, row.sign_top - (0.76 if row.old else 0.94)))
	# At the uphill end of a low storey compress the fascia before taking door clearance.
	if row.old and row.head < highest + 2.46:
		row.sign_top = top - 0.44
		row.head = minf(top - 0.72, highest + 2.46)
	if row.strip:
		row.head = minf(row.sign_top - (0.64 if row.slab else 0.42), highest + (3.14 if row.slab else 4.64))
	var keep := _mode
	_mode = M_STONE
	if row.commercial:
		_gf_crown(row, u0, u1)
		if row.arcade:
			for edge: float in [u0, u1]:
				_gf_side(edge, row.glass, row.face - 0.6, bottom, row.head, -1 if edge == u0 else 1, row.stone)
	var x := u0
	var last := u0
	var last_level := _g
	var ceramic := -1
	if row.strip:
		for offset in units.size():
			var slot := posmod(seed + offset, units.size())
			if units[slot].k == "shop" and units[slot].w > 3.5:
				ceramic = slot
				break
	var joints := 2 + posmod(seed, 3)
	for i in units.size():
		var unit := units[i]
		var s := hash([seed, i])
		var w := float(unit.w)
		var mid := x + w * 0.5
		var g := levels[i] if i < levels.size() else _g
		var grade := _gf_grade(units, levels, i, x)
		var kind: String = unit.k
		if kind == "garage":
			kind = "gate"
		var pier := 0.55 + s % 36 * 0.01 if row.old else 0.9 + s % 41 * 0.01
		var span := w - minf(w * 0.4, 0.09 if row.strip else pier)
		match kind:
			"gate": span = minf(2.9, w - 0.54)
			"door": span = minf(span, 1.82 if row.old else 2.22)
			"window": span = minf(span, 1.76)
			"shop":
				if family == "mdm":
					span = clampf(span, minf(2.6, w - 0.65), 3.4)
		var l := mid - span * 0.5
		var r := mid + span * 0.5
		if i == ceramic and kind == "shop" and span > 3.4:
			l += 0.48
			_gf_ceramic(row, l - 0.47, l)
		if (row.strip or row.arcade) and row.commercial and kind != "gate":
			_gf_walk(row, x, x + w, g, grade)
		last_level = g + grade * w * 0.5
		x += w
		if kind == "blank" or span < 0.8 or row.head - g < 2.27:
			continue
		_gf_pier(row, last, l, g - grade * w * 0.5, joints)
		last = r
		records.append(_gf_opening(row, unit, kind, l, r, g, mid, grade, s))
	_gf_pier(row, last, u1, last_level, joints)
	_mode = keep
	return records
