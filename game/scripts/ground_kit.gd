extends "res://scripts/shop_dress.gd"
## Ground floors for the street cameras: whole rows of shops, doors, gates and windows in six kinds of Warsaw house
## (docs/design/shopfronts.md). Not a link in the landmarks' chain: a building part makes one on its own front,
## `GroundKit.on(self).kit_ground_row(...)`, and the row goes into the same mesh, picking grid and wall list.

## What a ground kit takes over from the building part it draws for.
const GF_SHARED: Array[StringName] = [&"map", &"st", &"_pick", &"_id", &"_g", &"_walls", &"_caps", &"_holes", &"site_lights",
	&"_light_count", &"_o", &"_a", &"_b", &"_squeeze", &"_front_w", &"_face", &"_no_roof", &"_night", &"_night_top", &"_night_use",
	&"_legacy_night_panes", &"_night_site", &"_flood", &"_flood_frac", &"_flood_top", &"_reel", &"_reel_tag"]
const GF_TRADES := ["piekarnia", "kwiaty", "ksiazki", "kawa", "bar_mleczny", "pierogi", "szewc",
		"apteka", "cukiernia", "optyk", "spozywczy", "plyty", "wino", "foto", "lampy", "moda"]
const GF_CANVAS := ["#993e32", "#276055", "#bc8030", "#395579", "#873849"]
const GF_GLASS := Color("#466471")
const GF_BRASS := Color("#d4a75f")
const GF_GRANITE := Color("#3f3833")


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
	elif units[0].has("at"):
		# Survey widths are clear openings, not weights. An absent trade is deliberate.
		return units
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
	var measured := false
	var framed := false
	var split := INF
	var second: Color
	var commercial := false
	var pair_right := false



## A ground kit that draws on `host`'s current front (after kit_front, kit_night, kit_flood). The mesh, the grids and the
## lists are the host's own; the frame is a copy, so make a new one for the next front.
static func on(host: Object) -> RefCounted:
	var kit: RefCounted = new()
	for key: StringName in GF_SHARED:
		kit.set(key, host.get(key))
	return kit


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
	var wall := row.stone
	var rim := row.framed if row.measured else gate
	var soffit := wall.darkened(0.76 if gate else 0.43)
	var parts := 6 if rise > 0.5 else 4
	var a := Vector2(l, spring)
	for i in range(1, parts + 1):
		var angle := PI * i / parts
		var b := Vector2(lerpf(l, r, (1.0 - cos(angle)) * 0.5), spring + rise * sin(angle))
		if i == parts:
			b = Vector2(r, spring)
		if row.split > a.x and row.split < b.x:
			var cut := lerpf(a.y, b.y, (row.split - a.x) / (b.x - a.x))
			_ktrap(a.x, a.y, row.top, row.split, cut, row.top, f, wall)
			_ktrap(row.split, cut, row.top, b.x, b.y, row.top, f, row.second)
		else:
			_ktrap(a.x, a.y, row.top, b.x, b.y, row.top, f, row.second if a.x >= row.split else wall)
		var normal := (b - a).orthogonal().normalized()
		_quad(_gf_point(a.x, a.y, f), _gf_point(b.x, b.y, f), _gf_point(b.x, b.y, v),
				_gf_point(a.x, a.y, v), Vector3(_a.x * normal.x, normal.y, _a.y * normal.x), soffit)
		_ktri((l + r) * 0.5, spring, a.x, a.y, b.x, b.y, v, col, mode)
		if rim:
			# The stone archivolt follows exactly the same chords as the soffit.
			var start := PI * (i - 1) / parts
			var width := 0.14 if row.measured else 0.155
			var edge := f + (0.05 if row.measured else 0.035)
			var outer_a := a + Vector2(-cos(start), sin(start)) * width
			var outer_b := b + Vector2(-cos(angle), sin(angle)) * width
			_ktri(a.x, a.y, b.x, b.y, outer_a.x, outer_a.y, edge, row.trim)
			_ktri(outer_a.x, outer_a.y, outer_b.x, outer_b.y, b.x, b.y, edge, row.trim)
		a = b
	if row.measured:
		return
	var u := (l + r) * 0.5
	var y := spring + rise
	var cap := y + (0.21 if gate else 0.03)
	if not gate:
		_kquad(l, r, spring - 0.07, spring, v + 0.035, row.trim)
		_kquad(u - 0.04, u + 0.04, spring, y, v + 0.065, row.trim)
	_ktri(u - 0.115, y - 0.15, u + 0.115, y - 0.15, u + 0.185, cap, f + 0.07, row.trim)
	_ktri(u - 0.115, y - 0.15, u - 0.185, cap, u + 0.185, cap, f + 0.07, row.trim)


## A dark carriage passage, with a sunlit patch of courtyard beyond the second arch.
## The small far opening and the folded leaves give a depth cue even from straight ahead.
func _gf_gate(row: GroundRow, l: float, r: float, g: float, spring: float, rise: float) -> void:
	var f := row.face
	var v := f - 3.85
	var u := (l + r) * 0.5
	var shade := Color("#302829")
	if rise > 0.0:
		_gf_arch(row, l, r, spring, rise, v, shade, M_STONE)
	else:
		_gf_lintel(row, l, r, spring, v, shade)
	_kquad(l, r, row.foot, spring, v, shade)
	var half := (r - l) * 0.22
	var end := minf(spring - 0.3, g + 2.19)
	_kquad(u - half, u + half, g + 0.11, end, v + 0.04, Color("#efd5a5"))
	_kquad(u - half, u + half, g + 0.11, g + 0.55, v + 0.08, Color("#96a657"))
	_kquad(u + 0.09, u + 0.18, g + 0.36, end - 0.21, v + 0.12, Color("#614731"))
	_ktrap(u - half * 0.56, end - 0.37, end, u + half, end - 0.73, end, v + 0.16, Color("#709347"))
	for x: float in [u - half * 0.62, u + half * 0.38]:
		_kquad(x, x + 0.06, g + 0.11, end, v + 0.19, Color("#201d1a"))
	_gf_shelf(l, r, v, f, g + 0.11, 0, Color("#574d49"))
	_kquad(l, r, row.foot, g + 0.11, f, row.base)
	for side: float in [-1, 1]:
		var x := l if side < 0 else r
		# In an arcade the column already supplies the front 60 cm of each jamb.
		var front := f - 0.6 if row.arcade else f
		_gf_side(x, v, front, row.foot, spring, -side, row.stone.darkened(0.64))
		if row.arcade and spring > row.head:
			_gf_side(x, front, f, row.head, spring, -side, row.stone.darkened(0.64))
		_gf_side(x - side * 0.08, f - 1.5, f - 0.16, g + 0.11, spring, -side, Color("#493128"))
		var leaf := x - side * 0.115
		for y: float in [g + 0.57, spring - 0.38]:
			_gf_side(leaf, f - 1.5, f - 0.16, y, y + 0.105, -side, Color("#241e1a"))
	_gf_guards(row, l, r, g)
	_gf_lamp(u, f - 0.65, spring + rise, 0.13, 0.19)


func _gf_guards(row: GroundRow, l: float, r: float, g: float) -> void:
	for guard: float in [l + 0.15, r - 0.15]:
		_gf_lip(guard - 0.12, guard + 0.12, row.face - 0.22, row.face + 0.16, g - 0.22, g + 0.54, row.base, false)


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
		# Light letters get a dark granite panel: cream on limestone can't be read from the car.
		_kquad(l + 0.09, r - 0.09, start, row.sign_top, f + 0.06, GF_GRANITE if ink.get_luminance() > 0.3 else row.stone.lightened(0.12))
		kit_face(f + 0.06)
	kit_shop_sign(l, r, start, row.sign_top, unit.name, unit.sign, paint, ink, lit)
	kit_face(f)
	var shaded: bool = unit.awning != "" and row.head - g >= 3.1 and not (row.strip and row.slab)
	if shaded:
		_gf_awning(l, r, row.head, Color(unit.awning))
	if unit.blade != "":
		var half := 1.1 if unit.blade == "board" else 0.5
		var y := minf(row.top - half, maxf(g + 2.68 + half, row.head - (0.36 if row.old else 0.68)))
		# Mount on the lintel instead if the pavement leaves no space below the capital.
		if not row.old and not row.strip and absf(row.head - y) < 0.62:
			y = minf(row.top - half, row.head + 0.12)
		if shaded:
			y = minf(row.top - half, row.head + 0.42)  # over the awning, which hides anything lower from the car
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
	if units[0].has("at"):
		records = _gf_measured(row, u0, u1, levels, spec, units, seed)
		_mode = keep
		return records
	if row.commercial:
		_gf_crown(row, u0, u1)
		# End returns face into the recess. They close the open ends of the V cuts or
		# the walk behind the last column when looking almost parallel to the facade.
		for edge: float in [u0, u1]:
			var side := 1 if edge == u0 else -1
			if row.arcade:
				_gf_side(edge, row.glass, row.face - 0.6, bottom, row.head, side, row.stone)
			elif row.old:
				_gf_side(edge, row.face - 0.05, row.face, bottom, row.head, side, row.stone)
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


## Survey vocabulary is independent of the shop catalogue. Already-localised trades pass through.
const GF_SURVEY_TRADES := {
	"sweets": "cukiernia", "chocolate": "cukiernia", "cake": "cukiernia", "bakery": "piekarnia",
	"cafe": "kawa", "coffee": "kawa", "tea": "kawa", "restaurant": "kawa", "kebab": "kawa",
	"market": "spozywczy", "fish": "spozywczy", "pharmacy": "apteka", "bookshop": "ksiazki",
	"fashion": "moda", "hats": "moda", "jeweller": "antyki", "auction": "antyki",
	"phones": "foto", "souvenirs": "foto", "flowers": "kwiaty"
}
const GF_IRON := Color("#302928")
const GF_CREAM := Color("#fff3dc")
const GF_DARK := M_PAVILION + 0.96875


## Split the masonry itself so the second paint never covers a reveal or fights the first.
func _gf_plaster(row: GroundRow, l: float, r: float, y: float, h: float) -> void:
	if l < row.split:
		_kquad(l, minf(r, row.split), y, h, row.face, row.stone)
	if r > row.split:
		_kquad(maxf(l, row.split), r, y, h, row.face, row.second)


func _gf_lintel(row: GroundRow, l: float, r: float, h: float, v: float, shade: Color) -> void:
	_gf_plaster(row, l, r, h, row.top)
	_gf_shelf(l, r, v, row.face, h, 0, shade, false)


## Start each bed from the same upper datum. Only the lowest course steps with the pavement.
func _gf_ashlar(row: GroundRow, l: float, r: float, g: float, spec: Dictionary) -> void:
	if l >= r:
		return
	var plinth := g + 0.49
	_kquad(l, r, row.foot, plinth, row.face, row.base)
	_gf_plaster(row, l, r, plinth, row.top)
	var pitch := float(spec.get("courses", 0.0))
	if pitch < 0.14:
		return
	var col := row.second if (l + r) * 0.5 >= row.split else row.stone
	var v := row.face + 0.024
	var bed := row.head - pitch
	var i := 0
	while bed > plinth + 0.06:
		_kquad(l, r, bed - 0.03, bed, v, col.darkened(0.35))
		if spec.get("blocks", false):
			var x := l + (0.36 if i % 2 else 0.83)
			while x < r - 0.06:
				_kquad(x, x + 0.03, maxf(plinth, bed - pitch), bed - 0.03, v, col.darkened(0.24))
				x += 0.94
		bed -= pitch
		i += 1


## A stone sill or step closes the front down to the foundation. The horizontal return reaches
## right back to the sash, including on a slope where the downhill corner is exposed.
func _gf_sill(row: GroundRow, l: float, r: float, y: float, entry: bool, back: float) -> void:
	var v := row.face + (0.12 if entry else 0.07)
	var foot := row.foot if entry else y - 0.1
	var stone := row.trim if row.framed else row.base.lightened(0.27)
	if not entry:
		_kquad(l, r, row.foot, y, row.face, row.base)
	_kquad(l, r, foot, y, v, stone)
	_gf_side(l, row.face, v, foot, y, -1, stone)
	_gf_side(r, row.face, v, foot, y, 1, stone)
	_gf_shelf(l, r, back, v, y, 0, stone)


## Inset glass with a painted kick panel, or stout timber leaves with an inset wicket.
func _gf_leaf(row: GroundRow, l: float, r: float, y: float, h: float, unit: Dictionary, mode: float, gate: bool) -> void:
	var v := row.glass
	var mid := (l + r) * 0.5
	var shut: Variant = unit.get("closed", false)
	var paint := Color(shut) if shut is String else Color(unit.get("paint", "#50362a"))
	var canopy := "fan canopy" in str(unit.get("note", ""))
	var glazed: bool = not shut and (unit.get("glazed", false) or unit.has("trade") or unit.has("band") or canopy)
	var rail := minf(h - 0.1, y + 2.32)
	_kquad(l, r, y, h, v, paint)
	if gate:
		for x: float in [l, mid]:
			_kquad(x + 0.09, x + (r - l) * 0.5 - 0.09, y + 0.17, rail, v + 0.035, paint.darkened(0.34))
		_kquad(mid + 0.14, r - 0.14, y + 0.22, minf(rail - 0.05, y + 2.12), v + 0.07, paint.lightened(0.14))
		_gf_guards(row, l, r, y - 0.12)
	else:
		_kquad(l + 0.1, r - 0.1, y + 0.35, rail, v + 0.035,
				Color("#32414a") if glazed else paint.darkened(0.4), mode if glazed else M_STONE)
		_kquad(l + 0.1, r - 0.1, y + 0.09, y + 0.26, v + 0.035, paint.lightened(0.14))
	if canopy:
		# The two glazed leaves below the fan canopy have small panes and a compass panel.
		for x: float in [lerpf(l, r, 0.25), lerpf(l, r, 0.75)]:
			_kquad(x - 0.035, x + 0.035, y + 0.35, rail, v + 0.075, GF_IRON)
		for i in range(1, 4):
			var crossbar := lerpf(y + 0.35, rail, i * 0.25)
			_kquad(l + 0.1, r - 0.1, crossbar, crossbar + 0.065, v + 0.14, GF_IRON)
		_kquad(l + 0.1, r - 0.1, rail + 0.09, h - 0.08, v + 0.035, row.stone)
		var centre := (rail + h) * 0.5
		for side: float in [-1, 1]:
			_ktri(mid - 0.05, centre, mid + 0.05, centre, mid, centre + side * 0.24, v + 0.105, GF_IRON)
			_ktri(mid, centre - 0.05, mid, centre + 0.05, mid + side * 0.24, centre, v + 0.14, GF_IRON)
	else:
		_kquad(l + 0.1, r - 0.1, rail + 0.09, h - 0.08, v + 0.035, GF_IRON, mode if glazed else M_STONE)
	var pull := r - 0.19
	if r - l >= 1.65 or gate:
		_kquad(mid - 0.045, mid + 0.045, y, rail, v + 0.075, paint)
		pull = mid + 0.21 if gate else mid - 0.14
	_kquad(pull - 0.035, pull + 0.035, y + 0.91, y + 1.31, v + 0.11, GF_BRASS)


## Keep the display box behind the sash. Papered or shuttered bays without a tenant need no box.
func _gf_display(row: GroundRow, l: float, r: float, y: float, h: float, unit: Dictionary,
		trade: String, mode: float, s: int) -> void:
	var v := row.glass
	var mid := (l + r) * 0.5
	var paint := Color(unit.get("paint", "#302829"))
	var transom: bool = unit.get("transom", s % 2 == 0) or unit.has("band") or unit.has("neon")
	var rail := h - 0.49 if transom else h
	if trade.is_empty() and unit.has("poster"):
		_kquad(l, r, y, h, v, Color(unit.poster))
	elif trade.is_empty() and unit.get("dark", false):
		_kquad(l, r, y, h, v, Color("#1c191e"), GF_DARK)
	elif trade.is_empty():
		_kquad(l, r, y, h, v, Color("#46515b"), mode)
		var blind := y + 0.19 if not unit.has("neon") else rail - 0.41
		_kquad(l + 0.09, r - 0.09, blind, rail - 0.08, v + 0.03, Color("#c8c4b8"), mode)
	else:
		var back := v - 0.45
		var lining := Color("#1c191e") if unit.get("dark", false) else Color("#303940")
		_kquad(l, r, y, h, back, lining, mode)
		_gf_shelf(l, r, back, v, h, 0, GF_IRON, false)
		kit_shop_goods(l, r, y, rail, back, v, trade, s)
		if unit.has("poster"):
			# Paper inside the sash leaves a glimpse of merchandise along the bottom.
			_kquad(l + 0.08, r - 0.08, y + 0.25, h - 0.08, v, Color(unit.poster))
		elif transom and not unit.has("band") and not unit.has("neon"):
			_kquad(l, r, rail, h, v, GF_GLASS, mode)
	for x: float in [l, r - 0.075]:
		_kquad(x, x + 0.075, y, h, v + 0.06, paint)
	_kquad(l + 0.075, r - 0.075, h - 0.07, h, v + 0.06, paint)
	if transom:
		_kquad(l + 0.075, r - 0.075, rail - 0.04, rail + 0.04, v + 0.06, paint)
	else:
		_kquad(mid - 0.035, mid + 0.035, y, h - 0.07, v + 0.06, paint)
	if unit.get("grille", false):
		for i in range(1, 6):
			var x := lerpf(l, r, i / 6.0)
			_kquad(x - 0.03, x + 0.03, y, h, v + 0.15, GF_IRON)
		_kquad(l, r, y + 1.02, y + 1.09, v + 0.18, GF_IRON)


## Fit a short inscription to the glass, enamel or canvas available, including accented capitals.
func _gf_word(word: String, u: float, y: float, v: float, width: float, height: float, ink: Color, mode := M_STONE) -> void:
	if word.is_empty():
		return
	word = word.to_upper().replace("Ö", "O").replace("É", "E")
	var h := minf(height, width * 7.0 / maxi(1, PixelFont.width(word)))
	var keep := _face
	kit_face(v)
	kit_letters(word, u, y - h * 0.5, h, ink, mode)
	kit_face(keep)


func _gf_contrast(col: Color) -> Color:
	return GF_IRON if col.get_luminance() > 0.58 else GF_CREAM


## Keep the fascia inside the window. Neon sits on a dark transom, even in a lit display.
func _gf_inscriptions(row: GroundRow, l: float, r: float, spring: float, h: float, unit: Dictionary) -> void:
	var u := (l + r) * 0.5
	if unit.has("band") or unit.has("neon"):
		var neon := unit.has("neon")
		var strip: Array = unit.neon if neon else unit.band
		var col := Color(strip[0])
		var v := row.glass + 0.14
		if neon or strip[1] == "":
			_kquad(l + 0.075, r - 0.075, spring - 0.45, spring - 0.07, v, GF_IRON if neon else col)
			if neon:
				if strip[1] == "":
					_kquad(u - 0.28, u + 0.28, spring - 0.3, spring - 0.22, v + 0.04, col, M_LAMP)
				else:
					_gf_word(strip[1], u, spring - 0.26, v, r - l - 0.23, 0.21, col, M_LAMP)
		else:
			kit_face(v)
			kit_shop_sign(l + 0.08, r - 0.08, spring - 0.45, spring - 0.07, strip[1], "band", col, _gf_contrast(col), false)
			kit_face(row.face)
	if unit.has("letters"):
		_gf_word(unit.letters[1], u, h + 0.27, row.face + 0.05, r - l, 0.28, Color(unit.letters[0]))


## The two fabric skins are visible from Behind and Inside. Only the iron arms close their ends.
func _gf_canvas(row: GroundRow, x: float, awning: Dictionary, y: float) -> void:
	var l: float = x + awning.span[0]
	var r: float = x + awning.span[1]
	var f := row.face
	var short: bool = awning.get("short", false)
	var v := f + (0.7 if short else 1.5)
	var drop := 0.29 if short else 0.53
	var cloth := Color(awning.color)
	_gf_shelf(l, r, f, v, y, -drop, cloth)
	_gf_shelf(l, r, f, v, y - 0.035, -drop, cloth.darkened(0.22), false)
	_kquad(l, r, y - drop - 0.28, y - drop, v, cloth.darkened(0.1))
	_gf_word(awning.get("text", ""), (l + r) * 0.5, y - drop - 0.15, v, r - l - 0.24, 0.17, _gf_contrast(cloth))
	for end: float in [l, r]:
		var n := _a if end == r else -_a
		_quad(_gf_point(end, y, f), _gf_point(end, y - drop, v),
				_gf_point(end, y - drop - 0.06, v), _gf_point(end, y - 0.06, f), Vector3(n.x, 0, n.y), GF_IRON)


const GF_INKS := {
	"black": "#221f21", "navy": "#20325c", "blue": "#16469a", "dark red": "#872430", "red": "#e53e38",
	"white": "#fffaf0", "cream": "#fff0cd", "green": "#14703d", "bronze": "#67422e", "gold": "#dda647",
	"turquoise": "#15bdb6", "yellow": "#ffbd39", "metal": "#ac9e94", "pink": "#de5685"
}


## Take the first colour in each phrase, so "white box, navy letters" stays a white box.
func _gf_colour(words: String, fallback: Color) -> Color:
	var best := words.length()
	for key: String in GF_INKS:
		var at := words.find(key)
		if at >= 0 and at < best:
			best = at
			fallback = Color(GF_INKS[key])
	return fallback


## Spans locate the centre. The word determines the board length, even over several shops.
func _gf_boards(row: GroundRow, l: float, r: float, spec: Dictionary, records: Array[Dictionary], highest: float) -> void:
	for signboard: Dictionary in spec.get("signs", []):
		var words := str(signboard.get("style", "")).to_lower()
		var word := str(signboard.get("text", ""))
		if signboard.has("blade"):
			var y := row.top - 0.76
			if y >= highest + 3.0:
				kit_shop_blade(l + signboard.blade, y, "disc", word, _gf_colour(words, GF_IRON), GF_CREAM, true)
			continue
		var u: float = l + (signboard.over[0] + signboard.over[1]) * 0.5
		var style := "painted"
		var phrase := words.get_slice(",", 0)
		if "box" in phrase or "square" in phrase:
			style = "box"
		elif "neon" in words or "script" in words:
			style = "neon"
		elif "glass" in words or "fanlight" in words:
			style = "glass"
		elif "letters" in words:
			style = "letters"
		var board := style in ["box", "painted"]
		var paint := _gf_colour(words, GF_IRON) if board else GF_IRON
		var ink := _gf_colour(words, GF_CREAM if style == "glass" else GF_IRON)
		if board:
			ink = _gf_contrast(paint)
			if "letters" in words:
				ink = _gf_colour(words.get_slice(",", 1), ink)
		var half := minf(minf(u - l, r - u) - 0.08, 0.24 + 0.16 * word.length())
		if "square" in words:
			half = minf(half, 0.28)
		var y := row.sign_top - (0.18 if "garland" in words else 0.0)
		var h := 0.52
		var v := row.face + 0.035
		if style == "glass":
			for rec in records:
				if u > rec.u.x and u < rec.u.y:
					half = minf(half, minf(u - rec.u.x, rec.u.y - u) - 0.09)
					y = rec.spring - 0.11
					v = row.glass + 0.09
					h = 0.38
					break
		if half < 0.1:
			continue
		kit_face(v)
		if "second " in words and " " in word:
			var cut := lerpf(u - half, u + half, float(word.find(" ")) / word.length())
			var second := _gf_colour(words.substr(words.find("second ")), ink)
			kit_shop_sign(u - half, cut, y - h, y, word.get_slice(" ", 0), style, paint, ink, false)
			kit_shop_sign(cut, u + half, y - h, y, word.substr(word.find(" ") + 1), style, paint, second, false)
		else:
			kit_shop_sign(u - half, u + half, y - h, y, word, style, paint, ink,
					style in ["box", "neon"] or "lit" in words)
		kit_face(row.face)
		if "green cross" in words:
			for x: float in [u - half - 0.34, u + half + 0.34]:
				if x - 0.27 < l or x + 0.27 > r:
					continue
				_kquad(x - 0.08, x + 0.08, y - h, y, v + 0.04, Color("#1aaa61"), M_LAMP)
				_kquad(x - 0.26, x + 0.26, y - 0.34, y - 0.18, v + 0.07, Color("#1aaa61"), M_LAMP)
		if "garland" in words:
			_gf_garland(row, u - half, u + half, highest, y, Color("#d53162"))


## Number plates belong to the entrance, never to the shop sign band.
func _gf_number(row: GroundRow, u: float, y: float, number: String, room: float) -> void:
	var half := minf(room * 0.5, maxf(0.2, 0.09 * number.length() + 0.04))
	_kquad(u - half, u + half, y - 0.18, y + 0.18, row.face + 0.08, Color("#153d78"))
	_gf_word(number, u, y, row.face + 0.08, 2.0 * half - 0.05, 0.2, Color.WHITE)


## Choose a clear pier below the sign line. Reserve narrow ones for brass rather than a menu case.
func _gf_fittings(row: GroundRow, l: float, r: float, g: float, trade: String, s: int) -> void:
	var u := (l + r) * 0.5
	var v := row.face
	if r - l < 0.82:
		return
	if trade == "kawa" and r - l > 1.03 and s % 2 == 0:
		_gf_lip(u - 0.26, u + 0.26, v, v + 0.09, g + 1.16, g + 1.87, GF_IRON)
		_kquad(u - 0.21, u + 0.21, g + 1.22, g + 1.81, v + 0.12, GF_CREAM)
		for i in 3:
			_kquad(u - 0.14, u + 0.14, g + 1.33 + i * 0.12, g + 1.38 + i * 0.12, v + 0.15, GF_IRON)
	elif s % 7 == 0 and row.head > g + 2.95:
		_gf_lip(u - 0.04, u + 0.04, v, v + 0.44, g + 2.74, g + 2.82, GF_IRON)
		_gf_lamp(u, v + 0.35, g + 2.74, 0.12, 0.27)
	elif s % 5 == 1:
		_kquad(u - 0.19, u + 0.19, g + 1.56, g + 1.79, v + 0.06, GF_BRASS)


## A plain wall is pierced at measured centres. Trim and jambs stop at the spring of the arch.
func _gf_bay(row: GroundRow, l: float, r: float, g: float, unit: Dictionary, head: String, trade: String, s: int) -> Dictionary:
	var kind: String = unit.get("k", "shop")
	if kind == "garage":
		kind = "gate"
	var gate := kind == "gate"
	var entry := gate or kind == "door"
	var sill := g if entry else g + 0.59
	var y := g + 0.12 if entry else sill
	var h := minf(row.head, g + 3.49)
	var rise := 0.0
	if unit.get("arch", head != "flat"):
		rise = (r - l) * (0.14 if head == "segment" and not gate else 0.5)
		rise = clampf(rise, 0.0, maxf(0.0, h - y - (2.18 if entry else 1.73)))
	if rise < 0.05:
		rise = 0.0
	var spring := h - rise
	var clear := spring
	if gate and not unit.get("closed", false):
		_gf_gate(row, l, r, g, spring, rise)
	else:
		var wall := row.second if l >= row.split else row.stone
		var mode := _lit_flat((l + r) * 0.5, y) if trade.is_empty() else kit_shop_glass(trade, s)
		if unit.get("dark", false) or unit.get("closed", false):
			mode = GF_DARK
		if rise > 0.0:
			_gf_arch(row, l, r, spring, rise, row.glass, GF_IRON, mode)
		else:
			_gf_lintel(row, l, r, h, row.glass, wall.darkened(0.42))
		# A single return serves both the reveal and the inside of the display box.
		var display := not entry and not trade.is_empty()
		var back := row.glass - 0.45 if display else row.glass
		_gf_side(l, back, row.face, y, spring, 1, wall.darkened(0.36))
		_gf_side(r, back, row.face, y, spring, -1, wall.darkened(0.36))
		_gf_sill(row, l, r, y, entry, back)
		if entry:
			_gf_leaf(row, l, r, y, spring, unit, mode, gate)
			clear = minf(spring - 0.1, y + 2.32)
		else:
			_gf_display(row, l, r, y, spring, unit, trade, mode, s)
	if row.framed:
		var v := row.face + 0.05
		_kquad(l - 0.14, l, sill, spring, v, row.trim)
		_kquad(r, r + 0.14, sill, spring, v, row.trim)
		if rise == 0.0:
			_kquad(l - 0.14, r + 0.14, h, h + 0.14, v, row.trim)
		if not entry:
			# The sill slab itself supplies the upper ten centimetres of the lower frame.
			_kquad(l - 0.14, r + 0.14, sill - 0.14, sill - 0.1, v, row.trim)
	_gf_inscriptions(row, l, r, spring, h, unit)
	if unit.has("garland"):
		_gf_garland(row, l, r, sill, h, Color(unit.garland), rise)
	if unit.has("roundel"):
		for i in 6:
			var a := PI * i / 3.0
			var b := a + PI / 3.0
			var u := (l + r) * 0.5
			_ktri(u, y + 1.32, u + cos(a) * 0.38, y + 1.32 + sin(a) * 0.38,
					u + cos(b) * 0.38, y + 1.32 + sin(b) * 0.38, row.glass + 0.1, Color(unit.roundel))
	if "fan canopy" in unit.get("note", ""):
		_gf_lip(l - 0.68, r + 0.68, row.face, row.face + 1.21, h, h + 0.1, GF_IRON)
		for x: float in [l - 0.32, r + 0.32]:
			_gf_lip(x - 0.19, x + 0.19, row.face, row.face + 0.21, row.foot, h, row.base, false)
			_gf_disc(x, h - 0.49, row.face + 0.25)
	return {"u": Vector2(l, r), "kind": kind, "threshold": g, "sill": sill, "head": h, "clear_head": clear, "spring": spring}


## Surveyed openings are in metres from the left party wall. Keep the order of levels even
## when the survey lists shops by tenancy rather than from left to right.
func _gf_measured(row: GroundRow, l: float, r: float, levels: Array[float], spec: Dictionary,
		units: Array[Dictionary], seed: int) -> Array[Dictionary]:
	var records: Array[Dictionary] = []
	row.measured = true
	row.glass = row.face - 0.32
	row.stone = Color(spec.get("base", row.stone))
	row.second = Color(spec.get("base2", row.stone))
	row.split = l + float(spec.get("split", INF))
	row.framed = spec.has("frame") or spec.get("white_frames", false)
	if spec.get("white_frames", false):
		row.trim = Color("#fff8ea")
	var highest: float = levels.max() if not levels.is_empty() else _g
	row.sign_top = row.top - 0.21
	row.head = minf(row.top - 0.36, maxf(row.top - 0.94, highest + 2.56))
	_gf_lip(l + 0.006, r - 0.006, row.face, row.face + 0.19, row.top - 0.135, row.top, row.stone.lightened(0.32))
	# Carry the top bed across the lintels. The courses below break at each opening.
	if float(spec.get("courses", 0.0)) >= 0.14:
		_kquad(l, r, row.head + 0.035, row.head + 0.065, row.face + 0.024, row.stone.darkened(0.31))
		_kquad(l, r, row.head + 0.005, row.head + 0.035, row.face + 0.024, row.stone.lightened(0.33))
	var order := range(units.size())
	order.sort_custom(func(a: int, b: int) -> bool: return units[a].at < units[b].at)
	var last := l
	var last_g := highest
	var number := str(spec.get("number", ""))
	for i: int in order:
		var unit := units[i]
		var g := levels[i] if i < levels.size() else _g
		var u := l + float(unit.at)
		var a := u - float(unit.w) * 0.5
		var b := u + float(unit.w) * 0.5
		if a < last - 0.0001 or b > r + 0.0001 or b - a < 0.5 or unit.get("k") == "blank":
			continue
		var s := hash([seed, i])
		var trade := str(unit.get("trade", ""))
		trade = GF_SURVEY_TRADES.get(trade, trade)
		_gf_ashlar(row, last, a, g if last == l else (g + last_g) * 0.5, spec)
		var rec := _gf_bay(row, a, b, g, unit, spec.get("head", "flat"), trade, s)
		records.append(rec)
		var plate := str(unit.get("number", number if rec.kind in ["door", "gate"] else ""))
		if not plate.is_empty():
			if a - last >= 0.38:
				_gf_number(row, (last + a) * 0.5, g + 2.13, plate, a - last - 0.08)
			else:
				_gf_number(row, u, rec.head + 0.21, plate, b - a)
			number = ""
		else:
			_gf_fittings(row, last, a, g, trade, s)
		last = b
		last_g = g
	_gf_ashlar(row, last, r, last_g, spec)
	if r - last > 0.43 and posmod(seed, 3) == 0 and number.is_empty():
		_gf_lip(r - 0.21, r - 0.08, row.face, row.face + 0.15, row.foot, row.top - 0.135, GF_IRON, false)
	if not number.is_empty():
		_gf_number(row, (last + r) * 0.5, last_g + 2.12, number, maxf(r - last - 0.05, 0.35))
	_gf_boards(row, l, r, spec, records, highest)
	_gf_extras(row, l, r, spec, records)
	# A pair of matching awnings shares the lower rail even when the sign sits over just one.
	var awnings: Array = spec.get("awnings", [])
	var lowered := {}
	for awning: Dictionary in awnings:
		for board: Dictionary in spec.get("signs", []):
			if board.has("over") and board.over[0] < awning.span[1] and board.over[1] > awning.span[0]:
				lowered[[awning.color, awning.get("text", "")]] = true
	for awning: Dictionary in awnings:
		var low := lowered.has([awning.color, awning.get("text", "")])
		_gf_canvas(row, l, awning, row.sign_top - 0.58 if low else row.top - 0.22)
	for rec in records:
		rec.erase("spring")
	return records


## Only interpret details with an unambiguous attachment on the ground floor.
func _gf_extras(row: GroundRow, l: float, r: float, spec: Dictionary, records: Array[Dictionary]) -> void:
	for extra: String in spec.get("extras", []):
		if "bulbs" in extra:
			var count := ceili((r - l) / 0.94)
			for i in count:
				var x := lerpf(l, r, (i + 0.5) / count)
				_kquad(x - 0.055, x + 0.055, row.top - 0.13, row.top - 0.025, row.face + 0.23, Color("#ffeeb6"), M_LAMP)
		elif "flags" in extra:
			for rec in records:
				if rec.kind == "gate":
					_gf_flags(row, rec.u, rec.spring)
					break
		elif _shop_words.has("to_let") and _shop_words["to_let"] in extra:
			for rec in records:
				if rec.kind == "shop":
					var u: float = rec.u.x + (rec.u.y - rec.u.x) * 0.5
					_kquad(u - 0.53, u + 0.53, rec.sill + 0.9, rec.sill + 1.27, row.glass + 0.1, GF_CREAM)
					_gf_word(_shop_words["to_let"], u, rec.sill + 1.08, row.glass + 0.1, 0.99, 0.16, GF_IRON)
					break


## A dark leafy backing keeps the alternating clusters readable as a continuous garland.
func _gf_garland(row: GroundRow, l: float, r: float, y: float, h: float, col: Color, rise := 0.0) -> void:
	var v := row.face + 0.10
	var green := Color("#385439")
	var spring := h - rise
	if rise > 0.0:
		kit_archivolt((l + r) * 0.5, spring, spring, (r - l) * 0.5, 0.16, 0.1, green)
	else:
		_kquad(l - 0.16, r + 0.16, h, h + 0.16, v, green)
	for x: float in [l - 0.08, r + 0.08]:
		_kquad(x - 0.08, x + 0.08, y, spring, v, green)
		var count := maxi(1, floori((spring - y) / 0.32))
		for i in count:
			var u := x + (0.045 if i % 2 else -0.045)
			var mid := lerpf(y, spring, (i + 0.7) / count)
			_kquad(u - 0.115, u + 0.115, mid - 0.13, mid + 0.13, v + 0.04, col.lightened(0.31 * (i % 2)))
	var buds := maxi(1, floori((r - l) / 0.26))
	for i in buds:
		var t := (i + 0.5) / buds
		var x := lerpf(l, r, t)
		var top := h + 0.08
		if rise > 0.0:
			x = lerpf(l - 0.08, r + 0.08, (1.0 - cos(PI * t)) * 0.5)
			top = spring + (rise + 0.08) * sin(PI * t)
		_kquad(x - 0.11, x + 0.11, top - 0.11, top + 0.11, v + 0.11, col.lightened(0.31 * (i % 2)))

## Two wall-mounted flags by the central arch, turned slightly towards the street.
func _gf_flags(row: GroundRow, span: Vector2, spring: float) -> void:
	for side: float in [-1, 1]:
		var x := span.x - 0.43 if side < 0 else span.y + 0.43
		var f := row.face
		var y := spring + 0.94
		var u := x + side * 0.34
		var normal := Vector3(_a.x * -side, 0, _a.y * -side)
		var out := Vector3(_b.x, 0, _b.y)
		var fabric := (normal + out * 0.74).normalized()
		for face: float in [-1, 1]:
			var dx := 0.025 * face * side
			var a := x + dx
			var b := u + dx
			_quad(_gf_point(a, spring, f), _gf_point(a, spring + 0.08, f),
					_gf_point(b, y + 0.08, f + 0.75), _gf_point(b, y, f + 0.75),
					(normal + out * (0.34 / 0.75)).normalized() * face, GF_IRON)
			var stripes := [Color("#c32641"), Color.WHITE] if side < 0 else [Color("#254975"), Color.WHITE, Color("#c32641")]
			for i in stripes.size():
				var back := f + 0.75 + (i * 0.18 if side > 0 else 0.0)
				var front := back + (0.18 if side > 0 else 0.54)
				var foot := y - 0.43 + (i * 0.23 if side < 0 else 0.0)
				var top := foot + (0.23 if side < 0 else 0.46)
				var start := b + side * 0.74 * (back - f - 0.75)
				var end := b + side * 0.74 * (front - f - 0.75)
				_quad(_gf_point(start, foot, back), _gf_point(start, top, back),
						_gf_point(end, top, front), _gf_point(end, foot, front), fabric * face, stripes[i])
