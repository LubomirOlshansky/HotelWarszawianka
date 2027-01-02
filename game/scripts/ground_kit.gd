extends "res://scripts/shop_dress.gd"
## Ground floors for the street cameras: whole rows of shops, doors, gates and windows in six kinds of Warsaw house
## (docs/design/shopfronts.md). Not a link in the landmarks' chain: a building part makes one on its own front,
## `GroundKit.on(self).kit_ground_row(...)`, and the row goes into the same mesh, picking grid and wall list.

## What a ground kit takes over from the building part it draws for.
const GF_SHARED: Array[StringName] = [&"_lamp_uv", &"_lamp_floor", &"map", &"st", &"_pick", &"_id", &"_g", &"_walls", &"_caps", &"_holes", &"site_lights",
	&"_light_count", &"_o", &"_a", &"_b", &"_squeeze", &"_front_w", &"_face", &"_no_roof", &"_night", &"_night_top", &"_night_use",
	&"_legacy_night_panes", &"_night_site", &"_flood", &"_flood_frac", &"_flood_top", &"_reel", &"_reel_tag"]
const GF_CANVAS := ["#993e32", "#276055", "#bc8030", "#395579", "#873849"]
const GF_GLASS := Color("#466471")
const GF_BRASS := Color("#d4a75f")
const GF_GRANITE := Color("#3f3833")


## Pre-war tenements give way to functionalism, then reconstruction, large panels and glass.
## Low retail had its own pavilion building programme across the two post-war periods.
func kit_ground_kind(year: int, floors: int, use: String) -> String:
	if year >= 1955 and year <= 1980 and floors <= 2 and use in ["retail", "shop", "shops"]:
		return "pawilon"
	if year >= 1995:
		return "biuro"
	if year >= 1960:
		return "blok"
	if year >= 1945:
		return "mdm"
	if year >= 1928:
		return "interwar"
	return "kamienica"


func _gf_family(spec: Dictionary) -> String:
	var family := str(spec.get("kit", "kamienica"))
	return family if family in ["interwar", "blok", "biuro", "mdm", "pawilon"] else "kamienica"


## Reserve a real carriage opening and a narrower stair bay before distributing the shop widths.
func _gf_deal(width: float, family: String, seed: int) -> Array[Dictionary]:
	var units: Array[Dictionary] = []
	if family in ["interwar", "blok", "biuro"]:
		var office := family == "biuro"
		var entry := 0.0
		if width >= 8.0:
			entry = minf(7.9, width * 0.61) if office else 4.25 if family == "blok" else 2.7
		elif office and width >= 4.0:
			return [{"k": "door", "w": width}]
		var bays := maxi(1, roundi((width - entry) / (6.1 if office else 5.4)))
		var cafe := posmod(seed, bays)
		for i in bays:
			var unit := {"k": "shop", "w": (width - entry) / bays}
			if office and bays > 1 and i == cafe:
				unit.trade = "kawa"
			units.append(unit)
		if entry > 0.0:
			units.insert(bays / 2 if office else posmod(seed, bays + 1), {"k": "door", "w": entry})
		return units
	var old := family == "kamienica"
	var gate := old and width >= 16.0
	var door := family != "pawilon" and width >= 8.0
	var shops := width - (3.65 if gate else 0.0) - (2.6 if door and old else 0.0)
	# With a gate and a stair already in the row, allow a full display per tenancy.
	var pitch := 4.1 if family == "mdm" else 5.65 if gate else 4.9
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
	var data := kit_shop_trade(unit.trade)
	var names: Array = data.names
	var index := (s >> 5) % names.size()
	# For short shop bays prefer a complete short name to a clipped long one. Reserve
	# room for the projecting sign and the display, including the heaviest goods.
	if not unit.has("name") and unit.w <= 5.0 and family in ["interwar", "blok", "biuro"]:
		var limit := 30 if family == "blok" else 35
		var best := INF
		for i in names.size():
			var j := ((s >> 5) + i) % names.size()
			var runs := _shop_label_size(names[j]).y
			if runs < best:
				best = runs
				index = j
			if runs <= limit:
				break
		if best > 40:
			unit.name = _shop_label(names[index], 40, 90)
	unit.get_or_add("name", names[index])
	var paints: Array = data.paints
	var p := (s >> 8) % paints.size()
	if paints[p][0] == prev.get("paint", ""):
		p = (p + 1) % paints.size()
	unit.get_or_add("paint", paints[p][0])
	var styles := ["painted", "glass", "box"]
	if family in ["interwar", "biuro"]:
		styles = ["letters"]
	elif family == "blok":
		styles = ["box"]
	elif family == "mdm":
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
	if family in ["kamienica", "mdm"] and not arcade and (s >> 16) % (2 if family == "kamienica" else 5) == 0:
		var c := (s >> 19) % GF_CANVAS.size()
		if GF_CANVAS[c] == prev.get("awning", ""):
			c = (c + 1) % GF_CANVAS.size()
		cloth = GF_CANVAS[c]
	var blade: String = data.blade if (s >> 22) % 3 != 0 and family in ["kamienica", "mdm"] else ""
	if family == "biuro" and unit.trade == "kawa":
		cloth = "#b35a37"
	# Only a short word fits whole on an upright board; the others hang out their trade's sign.
	if family == "interwar" or (family == "biuro" and unit.trade == "kawa"):
		blade = "board" if str(unit.name).length() <= 4 else str(data.blade)
	unit.get_or_add("awning", cloth)
	unit.get_or_add("blade", blade)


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
	# Reserve even the last authored tenancy before drawing without replacement.
	var pool := _shop_trades.keys()
	var total := 0.0
	for unit in units:
		if unit.get("k", "shop") == "shop" and unit.has("trade"):
			pool.erase(unit.trade)
		unit.w = maxf(0.1, float(unit.get("w", 5.0)))
		total += unit.w
	# Replaying the dealt widths must preserve the exact positions, including gate springs.
	var scale := 1.0 if absf(width - total) < 1.0e-9 else width / total
	var prev := {}
	var used := 0.0
	for i in units.size():
		var unit := units[i]
		unit.w = width - used if i == units.size() - 1 else unit.w * scale
		used += unit.w
		unit.get_or_add("k", "shop")
		if unit.k == "shop":
			var s := hash([seed, i])
			if not unit.has("trade"):
				if pool.is_empty():
					pool = _shop_trades.keys()
				unit.trade = pool.pop_at(s % pool.size())
			_gf_choose(unit, family, s, prev, spec.get("arcade", false))
			prev = unit
	return units


## A row shares one fascia datum, even on a hill. Only the step, joinery and plinth follow the pavement.
class GroundRow:
	var family: String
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
	## Height of a board on a measured house.
	var sign_h := 0.52
	var slab: bool
	var measured := false
	var framed := false
	var split := INF
	var second: Color
	var commercial := false
	var pair_right := false
	var street_row := false
	var wall_paints: Array = []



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
	if row.family in ["interwar", "blok", "biuro"]:
		return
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
	if row.family == "interwar":
		_kquad(l, r, row.foot, row.top, f, row.stone)
		return
	if row.family == "blok":
		_kquad(l, r, row.foot, y, f, row.base)
		_kquad(l, r, y, row.top, f, row.stone)
		if not row.commercial and r - l < 2.0:
			return
		var panels := maxi(1, roundi((r - l) / 2.8))
		for i in panels:
			var x := lerpf(l, r, (i + 0.5) / panels)
			_kquad(x - 0.025, x + 0.025, y, row.top, f + 0.03, row.stone.darkened(0.42))
		return
	if row.family == "biuro":
		_kquad(l, r, row.foot, y, f, row.base)
		_kquad(l, r, y, row.top, f, row.trim)
		return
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
		if not row.wall_paints.is_empty():
			for paint: Array in row.wall_paints:
				var lo := maxf(a.x, paint[0])
				var hi := minf(b.x, paint[1])
				if hi <= lo:
					continue
				var low := lerpf(a.y, b.y, (lo - a.x) / (b.x - a.x))
				var high := lerpf(a.y, b.y, (hi - a.x) / (b.x - a.x))
				_ktrap(lo, low, row.top, hi, high, row.top, f, paint[2])
		elif row.split > a.x and row.split < b.x:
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
	_kquad(l, r, row.foot, sill, v, frame)
	if row.old:
		var panels := maxi(1, roundi((r - l) / 1.2))
		for i in panels:
			var x := lerpf(l, r, float(i) / panels)
			_kquad(x + 0.11, x + (r - l) / panels - 0.11, sill - 0.37, sill - 0.095, v + 0.035, frame.lightened(0.15))
		_kquad(l, r, sill - 0.075, sill, v + 0.065, frame.lightened(0.3))
	kit_shop_display(l, r, sill, rail, v, trade, s, mode)


## The case fits inside a measured opening, with a floor and a lit wall behind the goods.
func kit_shop_display(l: float, r: float, sill: float, rail: float, v: float,
		trade: String, s: int, mode: float, wall := GF_GLASS) -> void:
	var back := v - 0.45
	var lining := Color("#8b8173")
	_kquad(l, r, sill, rail, back, wall, mode)
	_gf_shelf(l, r, back, v, sill, 0, lining)
	_gf_shelf(l, r, back, v, rail, 0, lining.darkened(0.23), false)
	_gf_side(l, back, v, sill, rail, 1, lining)
	_gf_side(r, back, v, sill, rail, -1, lining)
	_gf_goods(l, r, sill, rail, back, v, trade, s)


## Seat the large clock exactly on its plinth. The catalogue's compact clock overlaps
## its support by 3 cm at full scale, with only 14 mm between their front faces.
func _gf_goods(l: float, r: float, sill: float, rail: float, back: float, v: float, trade: String, s: int) -> void:
	if trade != "zegarmistrz":
		kit_shop_goods(l, r, sill, rail, back, v, trade, s)
		return
	var size := minf(1.0, minf((r - l) / 2.5, (rail - sill) / 1.65))
	var u := (l + r) * 0.5
	var at := v - 0.15
	var top := sill + 0.34 * size
	_shop_goods_box(u - 0.52 * size, 0.54 * size, sill, top - sill, at, 0.21, GF_IRON)
	_shop_clock(u - 0.52 * size, top, at + 0.03, 0.44 * size, 1.0, GF_BRASS, true)
	_shop_clock(u + 0.55 * size, sill, at, 0.31 * size, 1.0, GF_CREAM, true)
	_shop_display_lamp(u + 0.55 * size, rail - 0.2 * size, rail, back + 0.18, 0.3 * size, GF_BRASS, true)


## The return walls of the shop entrance are deeper than the joinery, with a separate stone tread.
func _gf_shop_door(row: GroundRow, l: float, r: float, step: float, rail: float, frame: Color, mode: float) -> void:
	var v := row.glass
	var d := v - (0.5 if row.old else 0.12)
	var u := (l + r) * 0.5
	_kquad(l, r, row.foot, rail, d, frame)
	_kquad(l + 0.085, r - 0.085, step + 0.27, rail - 0.08, d + 0.03, GF_GLASS.darkened(0.23), mode)
	_gf_glint(l + 0.085, r - 0.085, step + 0.27, rail - 0.08, d + 0.055, mode)
	for x: float in [l, r]:
		_gf_side(x, d, v, row.foot, rail, 1 if x == l else -1, frame.darkened(0.21))
	_gf_shelf(l, r, d, v, rail, 0, frame.darkened(0.34), false)
	if row.strip:
		_kquad(u - 0.05, u + 0.05, step, rail, d + 0.085, frame)
		_kquad(l, r, step + 1.0, step + 1.09, d + 0.115, frame)
	elif row.old:
		_kquad(r - 0.23, r - 0.16, step + 0.86, step + 1.31, d + 0.085, GF_BRASS)
	else:
		_kquad(l, r, step + 0.95, step + 1.06, d + 0.085, GF_BRASS)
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
	var panel := row.stone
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
		panel = GF_GRANITE if ink.get_luminance() > 0.3 else row.stone.lightened(0.12)
		_kquad(l + 0.09, r - 0.09, start, row.sign_top, f + 0.06, panel)
		kit_face(f + 0.06)
	kit_shop_sign(l, r, start, row.sign_top, unit.name, unit.sign, paint, ink, lit, panel)
	kit_face(f)
	var shaded: bool = unit.awning != "" and row.head - g >= 3.1 and not (row.strip and row.slab)
	if shaded:
		_gf_awning(l, r, row.head, Color(unit.awning))
	if unit.blade != "":
		var half := 1.1 if unit.blade == "board" else 0.5
		# Below the names where there is headroom: at their height it hides the next shop's from the car.
		var y := minf(row.top - half, maxf(g + 2.34 + half, row.head - (0.36 if row.old else 0.68)))
		# Mount on the lintel instead if the pavement leaves no space below the capital.
		if not row.old and not row.strip and absf(row.head - y) < 0.62:
			y = minf(row.top - half, row.head + 0.12)
		if shaded:
			y = minf(row.top - half, row.head + 0.42)  # over the awning, which hides anything lower from the car
		if y - half >= g + 2.32:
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
	var centre := row.old and w > 3.65 and w < 5.5 and s % 4 == 0 and is_equal_approx(h, row.head)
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


## Narrow highlights on broad roller slats read at a distance without individual corrugations.
func _gf_shutter(l: float, r: float, y: float, h: float, v: float, metal := Color("#889497")) -> void:
	_kquad(l, r, y, h, v, metal)
	var n := maxi(1, roundi((h - y) / 0.24))
	for i in n:
		var at := lerpf(y, h, float(i) / n)
		_kquad(l, r, at, at + 0.065, v + 0.03, metal.darkened(0.34))


func _gf_garage(row: GroundRow, l: float, r: float, g: float, h: float) -> void:
	var v := row.glass
	_gf_lintel(row, l, r, h, v, row.base)
	var jamb := row.face - 0.6 if row.arcade else row.face
	_gf_side(l, v, jamb, row.foot, h, 1, row.base)
	_gf_side(r, v, jamb, row.foot, h, -1, row.base)
	_kquad(l, r, row.foot, g, v, row.base)
	_gf_shutter(l, r, g, h, v)
	if not row.arcade:
		_gf_shelf(l, r, v, row.face, g, 0, row.base)
	for x: float in [l, r - 0.1]:
		_kquad(x, x + 0.1, row.foot, h, v + 0.065, GF_IRON)


## A vertical facet along an arbitrary chord in the plan. Left to right faces the street.
func _gf_facet(a: Vector2, b: Vector2, y: float, h: float, col: Color, mode := M_STONE) -> void:
	if h - y < 0.005:
		return
	var n := (_b * (b.x - a.x) - _a * (b.y - a.y)).normalized()
	var keep := _mode
	_mode = mode
	_quad(_gf_point(a.x, y, a.y), _gf_point(b.x, y, b.y), _gf_point(b.x, h, b.y),
			_gf_point(a.x, h, a.y), Vector3(n.x, 0.0, n.y), col)
	_mode = keep


## Two clipped corners soften the terrazzo treads. Separate risers keep their tops off one another.
func _gf_stairs(row: GroundRow, l: float, r: float, y: float, step: float, rounded: bool) -> void:
	var stone := Color("#c7bbae") if rounded else Color("#b0aea6")
	var v := row.face
	var nose := v + 0.67
	var cut := 0.13 if rounded else 0.0
	for i in 2:
		var front := nose - 0.32 * i
		var back := front - 0.32 if i == 0 else row.glass
		var h := lerpf(y, step, (i + 1) * 0.5)
		var low := row.foot if i == 0 else (y + step) * 0.5
		_kquad(l + cut, r - cut, low, h, front, stone.darkened(0.19))
		_gf_shelf(l, r, back, front - cut, h, 0, stone)
		if rounded:
			_gf_shelf(l + cut, r - cut, front - cut, front, h, 0, stone)
		for x: float in [l, r]:
			var side := -1 if x == l else 1
			_gf_side(x, maxf(v, back), front - cut, row.foot, h, side, stone)
			if rounded:
				var a := Vector2(x, front - cut)
				var b := Vector2(x - side * cut, front)
				_gf_facet(a if side < 0 else b, b if side < 0 else a, row.foot, h, stone)
				var uv := Vector2(-1, -1)
				_tri(_gf_point(x, h, a.y), _gf_point(b.x, h, b.y), _gf_point(b.x, h, a.y),
						Vector3.UP, stone, uv, uv, uv, -1)
	var rail := Color("#99adb2") if rounded else row.trim
	var u := l + 0.09
	for x: float in [v + 0.07, nose - 0.09]:
		_kquad(u - 0.035, u + 0.035, step if x < v + 0.2 else (step + y) * 0.5, step + 0.84, x, rail)
		_gf_side(u, x - 0.04, x + 0.04, (step + y) * 0.5, step + 0.84, -1, rail)
	_gf_shelf(u - 0.035, u + 0.035, v, nose, step + 0.91, 0.0, rail)
	for side: float in [-1, 1]:
		_gf_side(u + side * 0.035, v, nose, step + 0.84, step + 0.91, side, rail)


## A stacked neon projects beside the canopy. Use the same shortened word as the blade builder
## to fit the actual board below the first floor and clear the uphill pavement.
func _gf_blade(row: GroundRow, x: float, ground: float, unit: Dictionary) -> void:
	if unit.blade == "":
		return
	var half := 0.5
	if unit.blade == "board":
		half = clampf(str(unit.name).length() * 0.36 + 0.23, 0.62, 2.2) * 0.5
	# A drawn figure hangs a little higher than a board, clear of the name on a lower shop next door.
	var board: bool = unit.blade == "board"
	var y := minf(row.top - (0.15 if board else 0.0) - half, ground + (3.33 if board else 3.5) + half)
	if y - half < ground + 2.5:
		return
	# Lane B builds the arm from local v = 0.
	var origin := _o
	_o += _b * row.face
	var neon: bool = row.family == "interwar" and unit.blade == "board"
	var paint := Color(unit.paint)
	var ink := Color(unit.ink)
	if neon:
		paint = paint.darkened(0.56)
		ink = Color("#ff906c") if paint.r > paint.b else Color("#79ffec")
	if neon and unit.w <= 5.0:
		# Two bent neon strokes on a folded metal blade leave the shop name on the fascia.
		var top := row.top - 0.18
		var low := maxf(ground + 2.53, top - 1.32)
		_gf_lip(x - 0.05, x + 0.05, 0.0, 0.74, low, top, paint)
		_mode = M_LAMP
		for side: float in [-1, 1]:
			_gf_side(x + 0.08 * side, 0.49, 0.59, low + 0.12, top - 0.12, side, ink)
			_gf_side(x + 0.08 * side, 0.27, 0.37, low + 0.12, top - 0.37, side, ink)
		_mode = M_STONE
	else:
		kit_shop_blade(x, y, unit.blade, unit.name, paint, ink, true)
	_o = origin


## A single polished surround, with three long lights in the oak leaf and fluting on both jambs.
func _gf_oak(row: GroundRow, l: float, r: float, g: float, unit: Dictionary) -> Vector2:
	var u := (l + r) * 0.5
	var v := row.glass
	var step := minf(g + 0.24, row.head - 2.06)
	var h := minf(row.head, step + 2.42)
	var oak := Color("#905332")
	_kquad(l, r, row.foot, row.head, v, oak)
	_kquad(l, r, h, row.head, v + 0.03, GF_GLASS, _lit_flat(u, h))
	for i in 3:
		var x := lerpf(l, r, 0.32 + 0.18 * i)
		_kquad(x - 0.07, x + 0.07, step + 0.32, h - 0.18, v + 0.03, GF_GLASS, _lit_flat(u, g))
		for edge: float in [l, r]:
			var jamb := edge + (-1 if edge == l else 1) * (0.05 + 0.105 * i)
			_kquad(jamb - 0.035, jamb + 0.035, g, row.head, row.face + 0.04, row.trim)
	_kquad(r - 0.17, r - 0.1, step + 0.85, step + 1.35, v + 0.06, GF_BRASS)
	_gf_disc(u, minf(row.head + 0.18, row.top - 0.15), row.face + 0.04)
	if row.top - row.head > 0.8:
		_gf_word(str(unit.get("number", "")), u, row.head + 0.58, row.face, r - l, 0.29, _gf_contrast(row.stone))
	_gf_stairs(row, l, r, g, step, true)
	return Vector2(g, h)


## The display turns through 45 degrees to meet the recessed leaf. The splayed pane, threshold
## and soffit all use the same two corners, so the recess stays closed from either approach.
func _gf_interwar(row: GroundRow, l: float, r: float, g: float, grade: float, unit: Dictionary, s: int) -> Vector2:
	if unit.k == "door":
		return _gf_oak(row, l, r, g, unit)
	var v := row.glass
	var h := row.head
	var w := r - l
	# Reflect only the joinery. The sign and merchandise still read left to right.
	var reverse := s % 4 < 2
	var origin := _o
	if reverse:
		_o += _a * (l + r)
		_a = -_a
		grade = -grade
	var d := minf(1.13, w * 0.42)
	var turn := minf(0.68, w * 0.22)
	var deep := v - turn
	var step := g + 0.12 + grade * (d - w) * 0.5
	var sill := g + 0.43 + absf(grade) * w * 0.5
	var rail := minf(h - 0.06, maxf(step + 2.12, h - 0.51))
	var door := l + d
	var bend := door + turn
	var mode := kit_shop_glass(unit.trade, s)
	var frame := row.trim
	_kquad(l, door, row.foot, h, deep, frame)
	_kquad(l + 0.08, door - 0.08, step + 0.17, rail - 0.08, deep + 0.03, GF_GLASS.darkened(0.32), mode)
	_kquad(door - 0.21, door - 0.14, step + 0.83, step + 1.45, deep + 0.065, frame)
	_gf_side(l, deep, v, row.foot, h, 1, row.stone)
	_gf_shelf(l, door, deep, v, h, 0, row.stone, false)
	_gf_shelf(l, door, deep, row.face, step, 0, row.base)
	_kquad(l, door, row.foot, step, row.face, row.base)
	_gf_side(door, v, row.face, row.foot, step, 1, row.base)
	_kquad(door, bend, row.foot, step, v, row.base)
	var a := Vector2(door, deep)
	var b := Vector2(bend, v)
	_gf_facet(a, b, row.foot, sill, row.stone)
	_gf_facet(a, b, sill, rail, Color("#83bcc4"), mode)
	var offset := Vector2(-0.03, 0.03)
	for y: float in [sill, rail]:
		_gf_facet(a + offset, b + offset, y - 0.075, y, frame)
	_gf_facet(a + offset, a + offset + Vector2(0.065, 0.065), sill, rail - 0.075, frame)
	var uv := Vector2(-1, -1)
	for y: float in [step, h]:
		_tri(_gf_point(door, y, deep), _gf_point(door, y, v), _gf_point(bend, y, v),
				Vector3.UP if y == step else Vector3.DOWN, row.base, uv, uv, uv, -1)
	_kquad(l, door, rail, h, deep + 0.03, GF_GLASS, mode)
	_gf_facet(a, b, rail, h, GF_GLASS, mode)
	_kquad(bend, r, rail, h, v, GF_GLASS, mode)
	_kquad(bend, r, rail - 0.07, rail, v + 0.04, frame)
	_kquad(bend - 0.04, bend + 0.04, sill, h, v + 0.07, frame)
	_kquad(bend, r, sill - 0.075, sill, v + 0.04, frame)
	var end := r if s % 3 == 0 and unit.awning == "" else bend + 0.12
	_gf_lip(l, end, row.face, row.face + 0.9, h, h + 0.12, frame.lightened(0.32))
	_gf_lamp(l + d * 0.5, row.face + 0.48, h, 0.16, 0.07)
	if reverse:
		_a = -_a
		_o = origin
		grade = -grade
	var split := l + r - bend if reverse else bend
	_gf_case(row, l if reverse else bend, split if reverse else r, sill, rail, row.stone, unit.trade, s, mode)
	var ink := Color(unit.ink)
	if unit.sign == "letters":   # cut metal on polished stone: cream or brass on a dark slab, iron on a pale one
		ink = GF_IRON if row.stone.get_luminance() > 0.45 else GF_BRASS if s % 2 == 0 else GF_CREAM
	kit_shop_sign(l, r, h + 0.14, row.top - 0.04, unit.name, unit.sign,
			row.stone if unit.sign == "letters" else Color(unit.paint), ink, true, row.stone)
	if unit.awning != "" and h - g >= 3.17 and r - bend > 0.48:
		_gf_awning(l if reverse else bend + 0.18, split - 0.18 if reverse else r, h, Color(unit.awning))
	_gf_blade(row, l - 0.11, g - grade * w * 0.5, unit)
	return Vector2(sill, rail)


## The stair number and a single panel of coloured ceramic triangles identify the klatka
## from the road. Put the planter below the mosaic, clear of both leaves.
func _gf_klatka(row: GroundRow, l: float, r: float, g: float, unit: Dictionary, s: int) -> Vector2:
	var v := row.glass
	var f := row.face
	var mid := (l + r) * 0.5
	var h := row.head
	var step := minf(g + 0.32, h - 2.06)
	var frame := row.trim
	_kquad(l, r, row.foot, h, v, frame)
	for x: float in [l, mid]:
		var end := x + (r - l) * 0.5
		_kquad(x + 0.075, end - 0.075, step + 0.25, h - 0.09, v + 0.03, Color("#96b3ae"), _lit_flat(mid, g))
		_kquad((x + end) * 0.5 - 0.03, (x + end) * 0.5 + 0.03, step + 0.25, h - 0.09, v + 0.06, frame)
	for i in 3:
		var y := lerpf(step + 0.25, h - 0.09, (i + 1) * 0.25)
		_kquad(l + 0.075, r - 0.075, y - 0.03, y + 0.03, v + 0.09, frame)
	_kquad(mid - 0.18, mid + 0.18, step + 1.0, step + 1.08, v + 0.12, GF_CREAM)
	_gf_stairs(row, l, r, g, step, false)
	var room := (float(unit.w) - (r - l)) * 0.5
	var wing := minf(0.91, room - 0.05)
	_gf_lip(l - 0.22, r + wing, f, f + 1.2, h, h + 0.15, row.stone.darkened(0.29))
	_gf_lamp(mid, f + 0.64, h, 0.22, 0.075)
	_gf_lip(l - 0.2, l - 0.04, f, f + 1.12, row.foot, h, row.stone.darkened(0.24), false)
	_kquad(l - 0.38, l - 0.22, step + 1.07, step + 1.43, f + 0.06, GF_IRON)
	_kquad(l - 0.35, l - 0.25, step + 1.27, step + 1.38, f + 0.09, GF_CREAM)
	if wing > 0.28:
		var a := r + 0.04
		var b := r + wing
		var top := h - 0.84
		var tile := Color("#f4b648")
		_kquad(a, b, step, h, f + 0.06, frame)
		for i in 3:
			var y := lerpf(step, top, i / 3.0)
			var end := lerpf(step, top, (i + 1) / 3.0)
			_ktri(a, y, b, y, a if i % 2 else b, end, f + 0.09, tile if i != 1 else row.base)
		_gf_word(str(unit.get("number", 1 + s % 9)), (a + b) * 0.5, h - 0.46, f + 0.06, b - a, 0.55, GF_CREAM)
		_gf_lip(a, b, f, f + 0.56, row.foot, g + 0.47, row.stone, false)
		_gf_lip(a + 0.06, b - 0.06, f + 0.13, f + 0.49, g + 0.47, g + 0.72, Color("#779340"), false)
	return Vector2(g, h)


## The landing is above street level, with steps up to the door.
func _gf_blok(row: GroundRow, l: float, r: float, g: float, grade: float, unit: Dictionary, s: int) -> Vector2:
	if unit.k == "door":
		return _gf_klatka(row, l, r, g, unit, s)
	var w := r - l
	var f := row.face
	var v := row.glass
	var h := row.head
	var door := l + minf(w * 0.44, 1.09)
	var ground := g + grade * ((door - r) * 0.5)
	var step := minf(h - 2.06, ground + clampf(h - ground - 2.11, 0.3, 0.44))
	var sill := g + 0.69 + absf(grade) * w * 0.5
	var paint := Color(unit.paint)
	var frame := Color("#f1ebdc")
	var mode := kit_shop_glass(unit.trade, s)
	_kquad(l, door, row.foot, h, v, frame)
	_kquad(l + 0.085, door - 0.085, step + 0.26, h - 0.07, v + 0.035, GF_GLASS, mode)
	_kquad(door - 0.21, door - 0.14, step + 0.92, step + 1.27, v + 0.08, row.trim)
	_gf_stairs(row, l, door, ground, step, false)
	var shut: bool = unit.shutter
	var full := shut and s % 2 == 0
	if full:
		_kquad(door, r, row.foot, h, v, row.base)
	else:
		_gf_case(row, door, r, sill, h, row.base, unit.trade, s, mode)
		_kquad(door, r, sill - 0.085, sill, v + 0.04, frame)
		var bars := maxi(1, roundi((r - door) / 0.58))
		for i in range(1, bars):
			var x := lerpf(door, r, float(i) / bars)
			_kquad(x - 0.035, x + 0.035, sill, h, v + 0.07, row.trim)
		_kquad(door, r, sill + 0.72, sill + 0.79, v + 0.1, row.trim)
	if shut:
		_gf_shutter(door, r, sill if full else (sill + h) * 0.5, h, v + 0.15)
	if w > 2.8 and (unit.w > 5.0 or not shut):
		_gf_lip(r - 0.47, r + 0.23, f, f + 0.32, h - 0.52, h - 0.08, frame)
		_kquad(r - 0.38, r - 0.06, h - 0.46, h - 0.14, f + 0.35, row.trim)
		for i in 2:
			_kquad(r - 0.38, r - 0.06, h - 0.39 + 0.12 * i, h - 0.33 + 0.12 * i, f + 0.38, frame)
	var sign_edge := minf(0.3, (float(unit.w) - w) * 0.42)
	kit_shop_sign(l - sign_edge, r + sign_edge, h + 0.025, row.top - 0.035, unit.name, unit.sign, paint, Color(unit.ink), true)
	_gf_blade(row, l - 0.33, g - grade * w * 0.5, unit)
	return Vector2(sill, h)


## Clear centres in the curved panes show all four radial leaves with the opaque building
## shader. Model the glass at its tinted edges and the two stationary side screens.
func _gf_drum(u: float, v: float, radius: float, y: float, h: float, frame: Color) -> void:
	var steel := Color("#a9bcbe")
	var glass := Color("#609099")
	var hub := Vector2(u, v)
	for i in 12:
		var a := hub + Vector2.from_angle(i * PI / 6.0) * radius
		var b := hub + Vector2.from_angle((i + 1) * PI / 6.0) * radius
		_gf_facet(b, a, h, h + 0.22, frame)
		_gf_facet(b, a, y, y + 0.1, steel)
		if i in [0, 5, 6, 11]:
			_gf_facet(b, a, y + 0.1, h, glass)
		elif i < 6:
			_gf_facet(b, a, h - 0.18, h, glass)
		var uv := Vector2(-1, -1)
		_tri(_gf_point(u, h + 0.22, v), _gf_point(a.x, h + 0.22, a.y), _gf_point(b.x, h + 0.22, b.y),
				Vector3.UP, steel, uv, uv, uv, -1)
	_kquad(u - 0.05, u + 0.05, y, h, v, frame)
	for i in 4:
		var dir := Vector2.from_angle(0.47 + i * PI * 0.5)
		var tip := hub + dir * (radius - 0.06)
		var start := hub + dir * 0.06
		var colour := steel if i < 2 else frame
		for j in 2:
			var a := start if j == 0 else tip
			var b := tip if j == 0 else start
			_gf_facet(a, b, y + 0.12, y + 0.38, glass)
			_gf_facet(a, b, y + 1.06, y + 1.14, colour)
			_gf_facet(a, b, h - 0.1, h, colour)
		_kquad(tip.x - 0.04, tip.x + 0.04, y + 0.12, h, tip.y, colour)


## In a deep portal the floor reaches a warm timber wall. Leave a view of the desk and
## pendant through the fixed lights beside the drum. Narrow infill bays take the side door alone.
func _gf_lobby(row: GroundRow, l: float, r: float, g: float, grade: float, unit: Dictionary) -> Vector2:
	var w := r - l
	var v := row.glass
	var back := v - 2.65
	var y := g + 0.09 + absf(grade) * w * 0.5
	var h := minf(row.head - 0.52, y + 2.68)
	var frame := row.trim
	var stone := row.stone
	var post := minf(0.36, w * 0.12)
	var a := l + post
	var b := r - post
	var front := row.face + 0.5
	# The drum projects 57 cm past the glass. Continue the lobby floor beneath it.
	_kquad(a, b, row.foot, y, front, row.base)
	_gf_shelf(l, r, back, v, y, 0, Color("#b5aaa1"))
	_gf_shelf(a, b, v, front, y, 0, row.base)
	_gf_shelf(l, r, back, v, row.head, 0, frame, false)
	_gf_side(l, back, v, y, row.head, 1, frame)
	_gf_side(r, back, v, y, row.head, -1, frame)
	_kquad(l, r, y, row.head, back, Color("#bc8155"), M_PAVILION + 0.90625)
	for i in range(1, 6):
		var x := lerpf(l, r, i / 6.0)
		_kquad(x - 0.04, x + 0.04, y, row.head, back + 0.04, Color("#894e32"))
	for x: float in [l, b]:
		_gf_lip(x, x + post, v, front, row.foot, row.head - 0.48, stone, false)
	_gf_lip(l, r, v, front, row.head - 0.48, row.head, stone)
	var side := b - minf(1.08, (b - a) * 0.75)
	_kquad(side, b, y, h, v, frame)
	_kquad(side + 0.08, b - 0.08, y + 0.14, h - 0.08, v + 0.03, GF_GLASS, M_PAVILION + 0.9375)
	_kquad(side + 0.17, side + 0.24, y + 0.81, y + 1.52, v + 0.07, GF_CREAM)
	_kquad(a, b, h + 0.22, h + 0.33, v, frame)
	if side - a >= 1.6:
		var radius := minf(1.13, (side - a - 0.12) * 0.5)
		var centre := side - radius - 0.08
		_gf_drum(centre, v - 0.56, radius, y, h, frame)
		var space := centre - radius - a
		var desk := a + maxf(space * 0.5, 0.59)
		var breadth := clampf(space - 0.22, 0.85, 1.64)
		_shop_goods_box(desk, breadth, y, 1.01, back + 0.91, 0.63, frame)
		_shop_goods_box(desk, breadth + 0.14, y + 1.01, 0.13, back + 1.02, 0.77, stone)
		var drop := back + 0.69
		_kquad(desk - 0.04, desk + 0.04, h, row.head, drop, frame)
		_gf_lamp(desk, drop, h, 0.32, 0.21)
		_gf_lamp(desk, drop, h - 0.21, 0.53, 0.16)
		# Keep the planting in the fixed light, clear of the leaf and the approach.
		var pots: Array[float] = []
		if space > 1.4:
			pots = [a + 0.36, centre - radius - 0.39]
		for x in pots:
			_shop_goods_box(x, 0.45, y, 0.62, back + 1.53, 0.46, stone)
			_shop_goods_box(x, 0.55, y + 0.62, 0.87, back + 1.58, 0.54, Color("#45785d"))
			_shop_goods_box(x + 0.08, 0.32, y + 1.49, 0.39, back + 1.48, 0.33, Color("#77954a"))
		var lights := roundi((b - a) / 1.5)
		for i in range(1, lights):
			var x := lerpf(a, b, float(i) / lights)
			_kquad(x - 0.04, x + 0.04, h + 0.33, row.head - 0.48, v, frame)
	if unit.has("number"):
		_gf_word(str(unit.number), (a + b) * 0.5, row.head - 0.26, front, b - a, 0.32, GF_CREAM, M_LAMP)
	return Vector2(g, h)


## Curtain wall modules continue up past the shop fascia. One deeper fin every three lights
## casts a long shadow without putting a masonry pier between tenants.
func _gf_biuro(row: GroundRow, l: float, r: float, g: float, grade: float, unit: Dictionary, s: int) -> Vector2:
	if unit.k == "door":
		return _gf_lobby(row, l, r, g, grade, unit)
	var w := r - l
	var v := row.glass
	var n := maxi(2, roundi(w / 1.5))
	var door := l + w / n
	var y := g + 0.085 + grade * (door - r) * 0.5
	var sill := g + 0.23 + absf(grade) * w * 0.5
	var rail := minf(row.head - 0.87, y + 2.85)
	var mode := M_PAVILION + 0.875 if unit.trade == "kawa" else kit_shop_glass(unit.trade, s)
	var frame := row.trim
	_kquad(l, door, row.foot, rail, v, frame)
	_kquad(l + 0.075, door - 0.075, y, rail - 0.08, v + 0.03, GF_GLASS, mode)
	_kquad(door - 0.2, door - 0.13, y + 0.77, y + 1.46, v + 0.065, GF_CREAM)
	_gf_case(row, door, r, sill, rail, row.base, unit.trade, s, mode)
	_kquad(l, r, rail, row.head, v, Color("#436172"), GF_DARK)
	_kquad(l, r, rail, rail + 0.09, v + 0.04, frame)
	for i in range(1, n):
		var x := l + i * w / n
		if i % 3 == 0:
			# The fin ends under the name, or from the car it hides the last letter.
			_gf_lip(x - 0.07, x + 0.07, v, row.face + 0.36, sill, row.head - 0.98, frame)
			_kquad(x - 0.045, x + 0.045, row.head - 0.98, row.head, v + 0.075, frame)
		else:
			_kquad(x - 0.045, x + 0.045, sill, row.head, v + 0.075, frame)
	var at := row.head - 0.64
	if unit.sign == "letters":
		var fascia := minf(w, 3.0 * w / n)
		_gf_word(_shop_label(unit.name, 68, 96), l + fascia * 0.5, at, row.face, fascia - 0.22, 0.45, GF_CREAM, M_LAMP)
	else:
		kit_shop_sign(l, r, at - 0.38, at + 0.38, unit.name, unit.sign, Color(unit.paint), Color(unit.ink), true)
	if unit.awning != "":
		_gf_lip(l, r, v, row.face + 1.13, rail + 0.15, rail + 0.28, Color(unit.awning))
	var fin := l + minf(3.0, n - 1) * w / n
	_gf_blade(row, fin, g + grade * (fin - (l + r) * 0.5), unit)
	return Vector2(sill, rail)


## Return the aperture in the same coordinates used to draw it, including a gate's lower spring.
func _gf_opening(row: GroundRow, unit: Dictionary, kind: String, l: float, r: float, g: float,
		mid: float, grade: float, s: int) -> Dictionary:
	var h := row.head
	var sill := g
	var clear := h
	if kind == "garage":
		kind = "gate"
		h = row.head if row.arcade or row.old else minf(row.head, g + 3.15)
		clear = h
		_gf_garage(row, l, r, g, h)
	elif kind == "gate" and row.family in ["interwar", "blok", "biuro"]:
		_gf_gate(row, l, r, g, h, 0.0)
	elif kind == "gate":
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
			_kquad(l, r, h, row.top, row.face, row.trim if row.family == "biuro" else row.stone)
			_gf_shelf(l, r, row.glass, row.face, h, 0, row.stone.darkened(0.23), false)
		if not row.arcade:
			for edge: float in [l, r]:
				_gf_side(edge, row.glass, row.face, row.foot, clear, 1 if edge == l else -1, row.stone.darkened(0.2))
		else:
			_gf_lamp(mid, row.face - 1.28, h, 0.23, 0.09)
		if kind in ["door", "shop"] and row.family in ["interwar", "blok", "biuro"]:
			var opening: Vector2
			match row.family:
				"interwar": opening = _gf_interwar(row, l, r, g, grade, unit, s)
				"blok": opening = _gf_blok(row, l, r, g, grade, unit, s)
				"biuro": opening = _gf_biuro(row, l, r, g, grade, unit, s)
			sill = g if kind == "door" else opening.x
			clear = opening.y
		elif kind == "shop":
			var shop := _gf_shop(row, l, r, g, clear, unit, s, grade, mid)
			sill = shop.sill
			clear = shop.clear_head
		elif kind == "door":
			_gf_entry(row, l, r, g, h, s, str(unit.get("number", "")))
			clear = minf(h - 0.13, g + 2.64)
		else:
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
	row.family = family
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
	match family:
		"interwar":
			var slabs := ["#1c222a", "#682d32", "#285049", "#d8bf92"]
			row.stone = Color(spec.get("stone", slabs[posmod(seed, slabs.size())]))
			row.trim = Color(spec.get("frame", "#e4bb77" if seed % 2 else "#c4cecf"))
			row.glass = _face - 0.17
			row.head = minf(top - 0.24, maxf(highest + 2.48, top - 1.02))
		"blok":
			row.stone = Color(spec.get("stone", "#e0ddd0"))
			row.trim = Color(spec.get("frame", "#245665"))
			row.base = Color(spec.get("plinth", "#388681"))
			row.glass = _face - 0.27
			row.head = minf(top - 0.15, maxf(highest + 2.49, top - 0.58))
		"biuro":
			row.stone = Color(spec.get("stone", "#dccfba" if seed % 2 else "#a55637"))
			row.trim = Color(spec.get("frame", "#25333e"))
			row.base = Color(spec.get("plinth", "#696767"))
			row.glass = _face - 0.11
			row.head = top - 0.12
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
	var shop_index := 0
	var joints := 2 + posmod(seed, 3)
	for i in units.size():
		var unit := units[i]
		var s := hash([seed, i])
		var w := float(unit.w)
		var mid := x + w * 0.5
		var g := levels[i] if i < levels.size() else _g
		var grade := _gf_grade(units, levels, i, x)
		var kind: String = unit.k
		var pier := 0.55 + s % 36 * 0.01 if row.old else 0.9 + s % 41 * 0.01
		match family:
			"interwar": pier = 0.38
			"blok": pier = 0.74
			"biuro": pier = 0.13
		var span := w - minf(w * 0.4, 0.09 if row.strip else pier)
		match kind:
			"garage": span = minf(4.1, w - 0.42)
			"gate": span = minf(2.9, w - 0.54)
			"door":
				if family == "interwar" or family == "blok":
					span = minf(span, 1.68)
				elif family != "biuro":
					span = minf(span, 1.82 if row.old else 2.22)
			"window": span = minf(span, 1.76)
			"shop":
				if family == "mdm":
					span = clampf(span, minf(2.6, w - 0.65), 3.4)
		var l := mid - span * 0.5
		var r := mid + span * 0.5
		if i == ceramic and kind == "shop" and span > 3.4:
			l += 0.48
			_gf_ceramic(row, l - 0.47, l)
		if (row.strip or row.arcade) and row.commercial and kind != "gate" and (row.arcade or kind != "garage"):
			_gf_walk(row, x, x + w, g, grade)
		last_level = g + grade * w * 0.5
		x += w
		if kind == "blank" or span < 0.8 or row.head - g < 2.27:
			continue
		_gf_pier(row, last, l, g - grade * w * 0.5, joints)
		last = r
		if kind == "shop":
			if family == "blok":
				unit.get_or_add("shutter", posmod(seed + shop_index, 5) == 0)
			shop_index += 1
		records.append(_gf_opening(row, unit, kind, l, r, g, mid, grade, s))
	_gf_pier(row, last, u1, last_level, joints)
	_mode = keep
	return records


## Survey vocabulary is independent of the shop catalogue. Already-localised trades pass through.
const GF_SURVEY_TRADES := {
	"sweets": "czekolada", "chocolate": "czekolada", "cake": "cukiernia", "bakery": "piekarnia", "icecream": "lody",
	"cafe": "kawa", "coffee": "kawa", "tea": "herbata", "restaurant": "restauracja", "kebab": "kebab",
	"market": "spozywczy", "fish": "ryby", "pharmacy": "apteka", "bookshop": "ksiazki", "toys": "zabawki", "music": "instrumenty",
	"fashion": "moda", "hats": "kapelusze", "jeweller": "antyki", "auction": "antyki",
	"phones": "foto", "souvenirs": "foto", "flowers": "kwiaty"
}
const GF_IRON := Color("#302928")
const GF_CREAM := Color("#fff3dc")
const GF_DARK := M_PAVILION + 0.96875
const GF_ROW_BOARDS := ["#773743", "#265e52", "#324a77", "#c7a057", "#5d4267"]
const GF_ROW_LININGS := ["#ba8862", "#70958b", "#ae777a"]
const GF_ROW_GLASS := [M_PAVILION + 0.875, M_PAVILION + 0.9375, M_PAVILION + 0.90625]
const GF_BOARD_MARGIN := 0.25  # each board gives half a metre of clear pier with its neighbour


func _gf_wall_paint(row: GroundRow, u: float) -> Color:
	for paint: Array in row.wall_paints:
		if u >= float(paint[0]) and u < float(paint[1]):
			return paint[2]
	return row.second if u >= row.split else row.stone


## Split the masonry itself so the second paint never covers a reveal or fights the first.
func _gf_plaster(row: GroundRow, l: float, r: float, y: float, h: float) -> void:
	if not row.wall_paints.is_empty():
		for paint: Array in row.wall_paints:
			_kquad(maxf(l, paint[0]), minf(r, paint[1]), y, h, row.face, paint[2])
		return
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
	var col := _gf_wall_paint(row, (l + r) * 0.5)
	var v := row.face + 0.024
	var bed := row.head - pitch
	var i := 0
	while bed > plinth + 0.06:
		_kquad(l, r, bed - 0.03, bed, v, col.darkened(spec.get("course_shade", 0.35)))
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
		_kquad(l, r, row.foot, foot if row.street_row else y, row.face, row.base)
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
		var pane := Color("#bd9c76") if row.street_row else Color("#32414a")
		_kquad(l + 0.1, r - 0.1, y + 0.35, rail, v + 0.035, pane if glazed else paint.darkened(0.4), mode if glazed else M_STONE)
		_kquad(l + 0.1, r - 0.1, y + 0.09, y + 0.26, v + 0.035, paint.lightened(0.14))
	if glazed and not canopy and mode != GF_DARK:
		_gf_glint(l + 0.1, r - 0.1, y + 0.35, rail, v + 0.06, mode)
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
		_kquad(mid - 0.045, mid + 0.045, y, rail, v + 0.085, paint)
		pull = mid + 0.21 if gate else mid - 0.14
	_kquad(pull - 0.035, pull + 0.035, y + 0.91, y + 1.31, v + 0.11, GF_BRASS)


## Keep the display box behind the sash. Papered or shuttered bays without a tenant need no box.
func _gf_display(row: GroundRow, l: float, r: float, y: float, h: float, unit: Dictionary,
		trade: String, mode: float, s: int) -> void:
	var v := row.glass
	var mid := (l + r) * 0.5
	var paint := Color(unit.get("paint", "#302829"))
	var shut: Variant = unit.get("closed", false)
	if row.street_row and shut:
		_gf_shutter(l, r, y, h, v, Color(shut) if shut is String else paint)
		return
	var transom: bool = unit.get("transom", s % 2 == 0) or unit.has("band") or unit.has("neon")
	var rail := h - 0.49 if transom else h
	if row.street_row and unit.get("dark", false):
		_kquad(l, r, y, h, v, Color("#1c191e"), GF_DARK)
	elif row.street_row:
		_gf_row_interior(row, l, r, y, rail, h, unit, trade, s, transom)
	elif trade.is_empty() and unit.has("poster"):
		_kquad(l - 0.04, r + 0.04, y - 0.04, h + 0.04, v - 0.03, Color(unit.poster))
		_gf_poster(l + 0.09, r - 0.09, y + 0.05, h - 0.09, v - 0.03, Color(unit.poster), s)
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
		_gf_goods(l, r, y, rail, back, v, trade, s)
		if unit.has("poster"):
			# Paper inside the sash leaves a glimpse of merchandise along the bottom.
			_kquad(l + 0.08, r - 0.08, y + 0.25, h - 0.08, v - 0.03, Color(unit.poster))
			_gf_poster(l + 0.09, r - 0.09, y + 0.27, h - 0.09, v - 0.03, Color(unit.poster), s)
		elif transom and not unit.has("band") and not unit.has("neon"):
			_kquad(l, r, rail, h, v, GF_GLASS.lightened(0.3), mode)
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


## A single coloured backing and a handful of large shapes read through the opening at driving distance.
func _gf_row_interior(row: GroundRow, l: float, r: float, y: float, rail: float, head: float,
		unit: Dictionary, trade: String, seed: int, transom: bool) -> void:
	var v := row.glass
	var w := r - l
	var high := rail - y
	var variant := int(unit.get("interior", 0))
	var mode: float = GF_ROW_GLASS[variant % 3]
	if not trade.is_empty():
		var back := v - 0.45
		var lining := Color(GF_ROW_LININGS[variant % 3])
		_kquad(l, r, y, head, back, lining, mode)
		_gf_shelf(l, r, back, v, head, 0.0, GF_IRON, false)
		_gf_goods(l, r, y, rail, back, v, trade, seed)
		if transom:
			_kquad(l, r, rail, head, v, lining.darkened(0.33), mode)
		if unit.has("poster") or variant == 1:
			# Hang the paper at the back so it can't cover the merchandise.
			var paper := Color(unit.get("poster", "#e7bd80"))
			var a := l + w * 0.10
			var b := l + w * 0.44
			_kquad(a, b, y + high * 0.50, rail - 0.06, back + 0.025, paper, M_STONE_LIT)
			_gf_poster(a, b, y + high * 0.50, rail - 0.06, back + 0.025, paper, seed)
		elif variant == 0:
			_gf_row_lamp(l + w * 0.72, rail, high, w, v - 0.12)
		return
	var paper := Color(unit.get("poster", "#d7af83"))
	var backdrop := Color(["#9b776b", "#80958d", "#907d8f", "#aa875c"][variant])
	_kquad(l, r, y, head, v, backdrop, mode)
	if variant % 2 == 0:
		var cloth := Color("#f1d6af") if variant == 0 else Color("#dfd9bf")
		var low := y + high * (0.26 if variant == 0 else 0.53)
		var a := l + w * 0.08
		var b := r - w * 0.08
		_kquad(a, b, low, rail - 0.055, v + 0.035, cloth, M_STONE_LIT)
		if variant == 0:
			_kquad(l + w * 0.32, l + w * 0.40, low, rail - 0.055, v + 0.051, cloth.darkened(0.21))
		else:
			_kquad(a, b, low, low + 0.075, v + 0.051, cloth.darkened(0.28))
		var u := l + w * (0.72 if variant == 0 else 0.29)
		var spread := minf(w * 0.14, 0.19)
		var pot := y + minf(high * 0.15, 0.18)
		_kquad(u - spread * 0.55, u + spread * 0.55, y, pot, v + 0.07, Color("#b4573c"))
		_ktri(u, pot - 0.02, u - spread, pot + 0.28, u + spread * 0.18, pot + 0.23, v + 0.075, Color("#467447"))
		_ktri(u, pot - 0.02, u + spread, pot + 0.36, u - spread * 0.33, pot + 0.26, v + 0.082, Color("#739451"))
	elif variant == 1 or unit.has("poster"):
		var a := l + w * 0.19
		var b := r - w * 0.16
		_kquad(a, b, y + high * 0.20, rail - 0.065, v + 0.025, paper, M_STONE_LIT)
		_gf_poster(a, b, y + high * 0.20, rail - 0.065, v + 0.025, paper, seed)
	else:
		_gf_row_lamp(l + w * 0.33, rail, high, w, v + 0.035)


func _gf_row_lamp(u: float, top: float, height: float, width: float, v: float) -> void:
	var drop := minf(height * 0.23, 0.32)
	var half := minf(width * 0.15, 0.24)
	_kquad(u - 0.028, u + 0.028, top - drop, top - 0.035, v, GF_IRON)
	_kquad(u - half, u + half, top - drop, top - drop + 0.10, v + 0.02, GF_CREAM, M_LAMP)


## Fit a short inscription to the glass, enamel or canvas available, including accented capitals.
func _gf_word(word: String, u: float, y: float, v: float, width: float, height: float, ink: Color, mode := M_STONE) -> void:
	if word.is_empty():
		return
	var label := " ".join(_shop_sign_words(word))
	if label.is_empty():
		return
	# `height` is that of a capital; accents stand above it.
	var cell := _shop_cell(width / maxi(1, _shop_label_size(label).x), height / 7.0)
	var keep := _face
	kit_face(v)
	_shop_draw_label(label, u, y + (PixelFont.BODY + 3.5) * cell.y, cell, 0.0, ink, mode, false)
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
			kit_shop_sign(l + 0.08, r - 0.08, spring - 0.45, spring - 0.07, strip[1], "band", col, _gf_contrast(col), not unit.get("dark", false))
			kit_face(row.face)
	if unit.has("letters"):
		_gf_word(unit.letters[1], u, h + 0.27, row.face + 0.05, r - l, 0.28, Color(unit.letters[0]))


## The two fabric skins are visible from Behind and Inside. Only the iron arms close their ends.
func _gf_canvas(row: GroundRow, x: float, awning: Dictionary, y: float, ground: float) -> void:
	var l: float = x + awning.span[0]
	var r: float = x + awning.span[1]
	var f := row.face
	var short: bool = awning.get("short", false)
	var v := f + (0.7 if short else 1.5)
	var drop := 0.29 if short else 0.53
	var cloth := Color(awning.color)
	_gf_shelf(l, r, f, v, y, -drop, cloth)
	_gf_shelf(l, r, f, v, y - 0.035, -drop, cloth.darkened(0.22), false)
	# Pale letters are lit at night, or they sink into dark cloth.
	var ink := _shop_sign_ink(cloth.darkened(0.1), _gf_contrast(cloth))
	# The valance is as deep as the headroom allows, so that its name reads from the road.
	var deep := clampf(y - drop - ground - 2.12, 0.28, 0.46)
	_kquad(l, r, y - drop - deep, y - drop, v, cloth.darkened(0.1))
	_gf_word(awning.get("text", ""), (l + r) * 0.5, y - drop - deep * 0.5, v, r - l - 0.24, deep * 0.78, ink,
			M_LAMP if ink.get_luminance() > 0.4 else M_STONE)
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


## Landmark boards can fill an authored span. Ordinary street rows use the separate bay boards below.
func _gf_boards(row: GroundRow, l: float, r: float, spec: Dictionary, records: Array[Dictionary], highest: float) -> void:
	for signboard: Dictionary in spec.get("signs", []):
		var words := str(signboard.get("style", "")).to_lower()
		var word := str(signboard.get("text", ""))
		if signboard.has("blade"):
			var y := row.top - 0.76
			if y >= highest + 3.0:
				kit_shop_blade(l + signboard.blade, y, signboard.get("kind", "disc"), word, _gf_colour(words, GF_IRON), GF_CREAM, true)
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
		var wall: Color = row.second if u >= row.split else row.stone
		# The surveyed span is the sign's width, but never too narrow to read from the road. A point only says where the middle is.
		var span: float = (signboard.over[1] - signboard.over[0]) * 0.5
		var half := minf(minf(u - l, r - u) - 0.08, maxf(span, 0.13 * word.length()) if span > 0.5 else 0.24 + 0.19 * word.length())
		# Leave the next board its own half of the space between them.
		for other: Dictionary in spec.get("signs", []):
			if other.has("over"):
				var gap := absf(l + (other.over[0] + other.over[1]) * 0.5 - u)
				if gap > 0.4:
					half = minf(half, gap * 0.5 - 0.04)
		if "square" in words:
			half = minf(half, 0.28)
		var y := row.sign_top - (0.18 if "garland" in words else 0.0)
		var h := row.sign_h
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
			kit_shop_sign(u - half, cut, y - h, y, word.get_slice(" ", 0), style, paint, ink, true, wall)
			kit_shop_sign(cut, u + half, y - h, y, word.substr(word.find(" ") + 1), style, paint, second, true, wall)
		else:
			kit_shop_sign(u - half, u + half, y - h, y, word, style, paint, ink,
					style != "letters" or "lit" in words, wall)
		kit_face(row.face)
		if "green cross" in words:
			for x: float in [u - half - 0.34, u + half + 0.34]:
				if x - 0.27 < l or x + 0.27 > r:
					continue
				_kquad(x - 0.08, x + 0.08, y - h, y, v + 0.04, Color("#1aaa61"), M_LAMP)
				_kquad(x - 0.26, x + 0.26, y - 0.34, y - 0.18, v + 0.07, Color("#1aaa61"), M_LAMP)
		if "garland" in words:
			_gf_garland(row, u - half, u + half, highest, y, Color("#d53162"))


## A surveyed span identifies a tenancy. Its endpoints never set the size of a drawn board.
func _gf_row_sign_sources(units: Array[Dictionary], signs: Array) -> Dictionary:
	var sources := {}
	for source: Dictionary in signs:
		if str(source.get("text", "")).is_empty():
			continue
		var from := float(source.blade) if source.has("blade") else float(source.over[0])
		var to := float(source.blade) if source.has("blade") else float(source.over[1])
		var centre := (from + to) * 0.5
		var best := -INF
		var pick := -1
		for i in units.size():
			var unit := units[i]
			if sources.has(i) or unit.k not in ["shop", "window", "door"]:
				continue
			var mid := float(unit.at)
			var half := float(unit.w) * 0.5
			var overlap := minf(to, mid + half) - maxf(from, mid - half)
			if overlap < (-0.8 if source.has("blade") else 0.0) or (is_zero_approx(overlap) and from != to):
				continue
			var score := overlap + (0.75 if unit.k == "shop" else 0.0) - absf(mid - centre) * 0.15
			if score > best:
				best = score
				pick = i
		if pick >= 0:
			sources[pick] = source
	return sources


func _gf_row_board(row: GroundRow, span: Vector2, unit: Dictionary, source: Dictionary, seed: int,
		previous: Color) -> Dictionary:
	var trade := str(unit.get("trade", ""))
	var catalogue := kit_shop_trade(trade)
	var names: Array = catalogue["names"]
	var paints: Array = catalogue["paints"]
	var pair: Array = paints[posmod(seed, paints.size())]
	var paint := Color(unit.get("paint", pair[0]))
	var ink := Color(pair[1])
	var word := str(unit.get("name", ""))
	if unit.has("band") or unit.has("neon"):
		var band: Array = unit.get("band", unit.get("neon", []))
		word = str(band[1])
		if unit.has("band"):
			paint = Color(band[0])
		else:
			ink = Color(band[0])
	if not source.is_empty():
		word = str(source.text)
		var style := str(source.get("style", "")).to_lower()
		var phrase := style.get_slice(",", 0)
		if "letters" in phrase or "neon" in phrase:
			ink = _gf_colour(phrase, ink)
		elif not phrase.is_empty():
			paint = _gf_colour(phrase, paint)
			ink = _gf_colour(style.get_slice(",", 1), ink)
	if word.is_empty():
		var short: Array[String] = []
		for name: String in names:
			if name.replace(" ", "").length() <= 12:
				short.append(name)
		word = short[posmod(seed, short.size())]
	if previous.a > 0.0 and _gf_paints_close(previous, paint):
		for i in GF_ROW_BOARDS.size():
			paint = Color(GF_ROW_BOARDS[posmod(seed + i, GF_ROW_BOARDS.size())])
			if not _gf_paints_close(previous, paint):
				break
	var v := row.face + 0.045
	var lo := span.x + GF_BOARD_MARGIN
	var hi := span.y - GF_BOARD_MARGIN
	ink = _shop_sign_ink(paint, ink)
	kit_face(v)
	kit_shop_sign(lo, hi, row.sign_top - row.sign_h, row.sign_top, word, "band", paint, ink, true)
	kit_face(row.face)
	return {"u": Vector2(lo, hi), "paint": paint, "ink": ink, "v": v + 0.055, "text": word}


static func _gf_paints_close(a: Color, b: Color) -> bool:
	return Vector3(a.r - b.r, a.g - b.g, a.b - b.b).length_squared() < 0.035


## Turn the craft silhouette into an enamel badge inside the sash. All of its faces
## sit behind the common board plane, so a view from either end cannot put it over lettering.
func _gf_row_emblem(row: GroundRow, rec: Dictionary, unit: Dictionary, source: Dictionary, seed: int) -> void:
	if not unit.get("blade", false) and not source.has("blade"):
		return
	var span: Vector2 = rec.u
	var width := span.y - span.x
	if width < 1.4 or rec.spring - rec.sill < 1.05:
		return
	var kind := str(unit.get("blade", "disc"))
	if kind == "true":
		kind = str(kit_shop_trade(str(unit.get("trade", ""))).get("blade", "disc"))
	if kind == "board" or kind == "cube":
		kind = "disc"
	var side := 1.0 if posmod(seed, 2) == 0 else -1.0
	var mid := (span.x + span.y) * 0.5 + side * minf(width * 0.27, (width - 1.25) * 0.5)
	var origin := _o
	var axis := _a
	var out := _b
	_o = _w(mid - 0.625, row.glass + 0.19)
	_a = -out
	_b = axis
	kit_shop_blade(0.0, rec.spring - 0.51, kind, "", Color("#703943"), GF_CREAM, false, true)
	_o = origin
	_a = axis
	_b = out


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
	if kind == "poster_case":
		var v := row.face + 0.075
		var y := g + 0.83
		var h := minf(row.top - 0.3, y + 1.38)
		_gf_plaster(row, l, r, g + 0.49, row.top)
		_kquad(l, r, row.foot, g + 0.49, row.face, row.base)
		_kquad(l, r, y, h, v, GF_IRON)
		var paper := Color("#e6c699")
		_kquad(l + 0.07, r - 0.07, y + 0.07, h - 0.07, v + 0.018, paper)
		_gf_poster(l + 0.07, r - 0.07, y + 0.07, h - 0.07, v + 0.018, paper, s)
		return {"u": Vector2(l, r), "kind": kind, "threshold": g, "sill": y, "head": h, "clear_head": h, "spring": h}
	if kind == "garage":
		var height := minf(row.head, g + 3.15)
		_gf_garage(row, l, r, g, height)
		return {"u": Vector2(l, r), "kind": "gate", "threshold": g, "sill": g, "head": height,
				"clear_head": height, "spring": height}
	var gate := kind == "gate"
	var entry := gate or kind == "door"
	var sill := g if entry else g + float(unit.get("sill", 0.59))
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
		var wall := _gf_wall_paint(row, l)
		var mode := _lit_flat((l + r) * 0.5, y) if trade.is_empty() else kit_shop_glass(trade, s)
		if unit.get("dark", false) or unit.get("closed", false):
			mode = GF_DARK
		elif row.street_row:
			mode = GF_ROW_GLASS[int(unit.get("interior", 0)) % 3]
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
	if not row.street_row:
		_gf_inscriptions(row, l, r, spring, h, unit)
	if unit.has("garland"):
		# On a gate the leaves start over the corner guards, which stand as far out as the petals.
		_gf_balloons(row, l, r, sill + (0.66 if gate else 0.0), spring, rise, Color(unit.garland))
	if unit.get("bulbs", false):
		_gf_bulbs(row, l, r, sill, spring, rise)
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
	row.street_row = spec.get("street_row", false)
	row.wall_paints = spec.get("wall_paints", [])
	row.framed = spec.has("frame") or spec.get("white_frames", false)
	if spec.get("white_frames", false):
		row.trim = Color("#fff8ea")
	var highest: float = levels.max() if not levels.is_empty() else _g
	row.sign_top = row.top - 0.21
	row.head = minf(row.top - 0.36, maxf(row.top - 0.94, highest + 2.56))
	row.sign_h = clampf(row.sign_top - row.head - 0.02, 0.52, 0.69)
	# Short of both ends, or the lip flickers against a neighbour that stands further out.
	if row.street_row and not row.wall_paints.is_empty():
		for paint: Array in row.wall_paints:
			_gf_lip(maxf(l + 0.006, paint[0]), minf(r - 0.006, paint[1]), row.face, row.face + 0.12,
					row.top - 0.135, row.top, (paint[2] as Color).lightened(0.14))
	else:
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
	var sources := _gf_row_sign_sources(units, spec.get("signs", [])) if row.street_row else {}
	var previous := Color.TRANSPARENT
	var flat := posmod(seed, 4)
	var retail := posmod(seed, 3)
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
		if row.street_row:
			if unit.k == "shop" or (unit.k == "window" and not trade.is_empty()):
				unit.interior = retail % 3
				retail += 1
			elif unit.k == "window":
				unit.interior = flat % 4
				flat += 1
			else:
				unit.interior = posmod(s, 3)
		_gf_ashlar(row, last, a, g if last == l else (g + last_g) * 0.5, spec)
		var rec := _gf_bay(row, a, b, g, unit, spec.get("head", "flat"), trade, s)
		if row.street_row:
			var source: Dictionary = sources.get(i, {})
			if unit.has("venue_sign"):
				var sign_width := float(unit.venue_sign.w)
				var sign_height := minf(row.sign_h, row.sign_top - row.head - 0.025)
				rec.venue_sign = {"id": unit.venue_sign.id,
						"box": Rect2(u - sign_width * 0.5, row.sign_top - sign_height, sign_width, sign_height)}
			elif unit.k == "shop" or not source.is_empty():
				var board := _gf_row_board(row, rec.u, unit, source, s, previous)
				rec.board = board
				previous = board.paint
				_gf_row_emblem(row, rec, unit, source, s)
			if unit.k in ["shop", "window"]:
				rec.interior = Vector2i(0 if trade.is_empty() else 1, unit.interior)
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
	if not number.is_empty():
		_gf_number(row, (last + r) * 0.5, last_g + 2.12, number, maxf(r - last - 0.05, 0.35))
	if not row.street_row:
		_gf_boards(row, l, r, spec, records, highest)
	_gf_extras(row, l, r, spec, records)
	# A pair of matching awnings shares the lower rail even when the sign sits over just one.
	var awnings: Array = spec.get("awnings", [])
	if row.street_row:
		for awning: Dictionary in awnings:
			for rec in records:
				if rec.kind not in ["window", "shop", "door"]:
					continue
				var from := maxf(float(awning.span[0]), rec.u.x - l)
				var to := minf(float(awning.span[1]), rec.u.y - l)
				var y := row.sign_top - row.sign_h - 0.06
				if to - from >= 0.65 and y - highest >= 2.72:
					var cloth := awning.merged({"span": [from, to], "short": true}, true)
					_gf_canvas(row, l, cloth, y, highest)
		awnings = []
	var lowered := {}
	for awning: Dictionary in awnings:
		for board: Dictionary in spec.get("signs", []):
			if board.has("over") and board.over[0] < awning.span[1] and board.over[1] > awning.span[0]:
				lowered[[awning.color, awning.get("text", "")]] = true
	for awning: Dictionary in awnings:
		var low := lowered.has([awning.color, awning.get("text", "")])
		_gf_canvas(row, l, awning, row.sign_top - row.sign_h - 0.06 if low else row.top - 0.22, highest)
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


## A balloon arch in two shades, or thick greenery where the colour is a green. Neighbours overlap on two depths, so no wall shows between them.
func _gf_balloons(row: GroundRow, l: float, r: float, y: float, spring: float, rise: float, col: Color) -> void:
	var path := PackedVector2Array([Vector2(l - 0.12, y + 0.2), Vector2(l - 0.12, spring + 0.12)])
	for i in range(1, 6):
		path.append(Vector2(lerpf(l - 0.12, r + 0.12, i / 6.0), spring + 0.12 + rise * sin(PI * i / 6.0)))
	path.append_array(PackedVector2Array([Vector2(r + 0.12, spring + 0.12), Vector2(r + 0.12, y + 0.2)]))
	var leaves := col.g > col.r and col.g > col.b
	var along := 0.0
	var i := 0
	for leg in path.size() - 1:
		var length := path[leg].distance_to(path[leg + 1])
		while along <= length:
			var p := path[leg].lerp(path[leg + 1], along / length)
			var size := 0.25 if i % 3 == 0 else 0.2
			var v := row.face + (0.13 if i % 2 else 0.17)   # clear of the hours plate and small letters at 0.08 to 0.095
			var shade := col.lightened(0.12 if i % 2 else 0.5)
			if leaves:
				shade = col.darkened(0.42 if i % 2 else 0.15)
			# Six sides in two pieces: round enough from the road.
			for side: float in [-1.0, 1.0]:
				_quad(_gf_point(p.x - size, p.y, v), _gf_point(p.x + size, p.y, v),
						_gf_point(p.x + size * 0.5, p.y + side * size * 0.87, v),
						_gf_point(p.x - size * 0.5, p.y + side * size * 0.87, v), Vector3(_b.x, 0.0, _b.y), shade)
			along += 0.31
			i += 1
		along -= length


## Flat shapes that read as a printed poster: a picture, a sun or a plate on it, and two lines of text.
func _gf_poster(l: float, r: float, y: float, h: float, v: float, paper: Color, s: int) -> void:
	var inks := [Color("#c8452f"), Color("#1f5f74"), Color("#d99a2b"), Color("#3f6b45"), Color("#7b3f63")]
	var ink: Color = inks[posmod(s, 5)]
	if absf(ink.get_luminance() - paper.get_luminance()) < 0.12:
		ink = GF_CREAM if paper.get_luminance() < 0.4 else GF_IRON
	var w := r - l
	var tall := h - y
	var u := (l + r) * 0.5
	var low := y + tall * 0.36
	_kquad(l + w * 0.1, r - w * 0.1, low, h - tall * 0.08, v + 0.03, ink)
	var size := minf(w * 0.24, tall * 0.17)
	_kquad(u - size, u + size, low + tall * 0.12, low + tall * 0.12 + size * 2.0, v + 0.06, inks[posmod(s, 5) - 2].lightened(0.35))
	for i in 2:
		_kquad(l + w * 0.1, r - w * (0.1 + 0.25 * i), y + tall * (0.22 - 0.1 * i), y + tall * (0.27 - 0.1 * i), v + 0.03, _gf_contrast(paper))


## A string of warm bulbs round an opening: dots that stay lit, no leaves.
func _gf_bulbs(row: GroundRow, l: float, r: float, y: float, spring: float, rise: float) -> void:
	var v := row.face + 0.09
	var spots := PackedVector2Array()
	var side := maxi(2, roundi((spring - y) / 0.42))
	for i in side:
		var at := lerpf(y + 0.12, spring, (i + 0.5) / side)
		spots.append(Vector2(l - 0.1, at))
		spots.append(Vector2(r + 0.1, at))
	var over := maxi(3, roundi((r - l + rise) / 0.38))
	for i in over + 1:
		var t := float(i) / over
		if rise > 0.0:
			spots.append(Vector2(lerpf(l - 0.1, r + 0.1, (1.0 - cos(PI * t)) * 0.5), spring + (rise + 0.1) * sin(PI * t)))
		else:
			spots.append(Vector2(lerpf(l - 0.1, r + 0.1, t), spring + 0.1))
	for p in spots:
		_kquad(p.x - 0.06, p.x + 0.06, p.y - 0.06, p.y + 0.06, v, Color("#ffe29a"), M_LAMP)


## One slanted pale streak: by day it tells glass from a painted board.
func _gf_glint(l: float, r: float, y: float, h: float, v: float, mode: float) -> void:
	var w := (r - l) * 0.24
	var lean := minf((r - l) * 0.4, (h - y) * 0.45)
	var x := l + (r - l) * 0.24
	var pale := Color("#8fa9b5")
	_ktri(x, y, x + w, y, x + w + lean, h, v, pale, mode)
	_ktri(x, y, x + w + lean, h, x + lean, h, v, pale, mode)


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
