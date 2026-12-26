extends "res://scripts/landmarks/shared.gd"
## Street-front relief over the mapped shell. Measures on a face run in kit_front_out's frame.

func _build_profiled_front(site: Dictionary) -> void:
	_mf_site(site, site["look"].merged({"roof_seed": hash(site["key"])}, true))


func _mf_part(poly: PackedVector2Array, g: float, y0: float, top: float, look: Dictionary, roof := {}) -> void:
	for row: Dictionary in look.get("volume_looks", []):
		var at: Array = row["at"]
		if Geometry2D.is_point_in_polygon(Vector2(at[0], at[1]), poly):
			look = look.merged({
				"roof": Color(row["roof"]) if row.has("roof") else look["roof"],
				"floor": float(row.get("floor", look["floor"])),
			}, true)
			break
	var tiers := _mf_tiers(poly, top - g, look)
	if tiers.is_empty():
		super._mf_part(poly, g, y0, top, look, roof)
		return
	var equipment: Array = look.get("rooftop", [])
	var planters := equipment.filter(func(r): return r[0] == "planter")
	super._mf_part(poly, g, y0, g + float(tiers[0][1]), look.merged({"roof_shape": "flat", "chimneys": [], "rooftop": _fp_terrace_planters(planters, tiers[0][0])}, true))
	for i in tiers.size():
		var tier: Array = tiers[i]
		var ring: PackedVector2Array = tier[0]
		var low := g + float(tier[1])
		var high := g + float(tier[2])
		var glass: bool = tier[3] == "glass"
		_mode = M_STONE
		_prism(ring, low, high, look["frame" if glass else "wall"], look["roof"], M_STONE, M_STONE)
		for j in ring.size():
			var a := ring[j]
			var b := ring[(j + 1) % ring.size()]
			var w := kit_front_out(a, b, _out(ring, a, b))
			_fp_upper(w, low, high, look, glass)
		if i + 1 < tiers.size():
			kit_terrace_rail(ring, high, 0.85, look["accent"], look["frame"])
			_fp_rooftop(ring, ring, high, 0.0, {"rooftop": _fp_terrace_planters(planters, tiers[i + 1][0])})
		else:
			_fp_rooftop(ring, ring, high, 0.0, look.merged({"rooftop": equipment.filter(func(r): return r[0] != "planter")}, true))


func _fp_terrace_planters(planters: Array, setback: PackedVector2Array) -> Array:
	return planters.filter(func(r): return not Geometry2D.is_point_in_polygon(Vector2(r[1], r[2]), setback))


func _fp_match(rows: Array, width: float) -> Dictionary:
	var end := _w(width, 0)
	for row: Dictionary in rows:
		var at: Array = row["at"]
		var point := Vector2(at[0], at[1])
		if point.distance_to(Geometry2D.get_closest_point_to_segment(point, _o, end)) <= 0.85:
			return row
	return {}


func _mf_profile_face(width: float, g: float, foot: float, top: float, look: Dictionary, style: String, bridged: bool) -> bool:
	var profile := _fp_match(look.get("facades", []), width)
	if profile.is_empty() and style not in ["full", "windows"] and not look.has("yard"):
		return false
	if profile.has("wall"):
		look = look.merged({"wall": Color(profile["wall"])}, true)
	var wall: Color = look["wall"]
	_mode = M_STONE
	var bottom := foot if bridged else foot - 0.4
	var ground := float(look["ground"])
	var first := foot + 0.3 if bridged else g + maxf(0.6, ground)
	if profile.has("firewall"):
		_fp_firewall(width, bottom, top, profile["firewall"])
		return true
	var end := _w(width, 0)
	if profile.has("yard") or (profile.is_empty() and look.has("yard")):
		_wall(_o, end, bottom, top, _b, wall)
		var yard: Array = profile.get("yard", [])
		if not yard.is_empty():
			_fp_yard(width * float(yard[0]), width * float(yard[1]), first, top, look)
		_fp_panels(profile.get("panels", []), width, foot, top)
		return true
	var upper := g + float(look.get("upper_glass", INF))
	if style not in ["", "blank"] and top > upper + 1.0:
		_wall(_o, end, bottom, upper, _b, look["frame"])
		_wall(_o, end, upper, top, _b, wall)
		var ribs := maxi(1, roundi(width / 0.64))
		var pitch := width / ribs
		for i in ribs:
			var u := (i + 0.5) * pitch
			_kbox(u - pitch * 0.39, u + pitch * 0.39, -0.02, 0.16, upper + 0.16, top - 0.16, wall.darkened(0.22 + 0.035 * (i % 3)))
		return true
	if width < 2.6 and not profile.has("rhythm"):
		return false
	var floor_h := float(look["floor"])
	var floors := maxi(0, floori((top - first - 0.2) / floor_h))
	var base: Color = look.get("base", [wall])[0]
	var gate: Array = look.get("gate", []) if not bridged and width > 6.0 else []
	var rhythm: Array = profile.get("rhythm", _mf_units(width - 0.8, float(look["unit_w"]), look["unit"]))
	var cols := kit_rhythm(0.4, width - 0.4, rhythm)
	if profile.has("shops") and not bridged and ground > 2.0:
		var shops: Dictionary = profile["shops"]
		var span: Array = shops.get("span", [0.0, 1.0])
		var start := width * float(span[0])
		var finish := width * float(span[1])
		_fp_shops(start, finish, bottom, g, first, base, shops, look)
		_wall(_o, _w(start, 0), bottom, first, _b, base)
		_wall(_w(finish, 0), _w(width, 0), bottom, first, _b, base)
		for u: float in cols:
			var space := start - u if u < start else u - finish
			if space > 0.25:
				_fp_glaze_bay(u, g, ground, minf(space - 0.1, 0.85), 0, 1, look, {})
	else:
		_wall(_o, end, bottom, minf(first, top), _b, base)
		if ground > 2.0 and width > 8.0 and not profile.has("panels"):
			var mid := width * 0.5
			if gate.is_empty():
				kit_shop_band(0.38, width - 0.38, g + 0.6, first - 0.65, 4.25, PAL_GLASS_STEEL)
			else:
				kit_shop_band(0.38, mid - float(gate[0]) - 0.6, g + 0.6, first - 0.65, 4.25, PAL_GLASS_STEEL)
				kit_shop_band(mid + float(gate[0]) + 0.6, width - 0.38, g + 0.6, first - 0.65, 4.25, PAL_GLASS_STEEL)
	kit_flat(float(look["unit_w"]) * 0.67)
	if profile.get("ground_window", false):
		_fp_glaze_bay(width * 0.5, g, ground, width * 0.5 - 0.15, 0, 1, look, {})
	for k in floors:
		_fp_storey(width, first + k * floor_h, floor_h, top, k, floors, cols, look, profile)
	_wall(_o, end, minf(first + floors * floor_h, top), top, _b, wall)
	_mf_trimmings(width, g, top, look, bridged)
	if not gate.is_empty():
		kit_gateway(width * 0.5, g, float(gate[1]), float(gate[0]), wall.darkened(0.12))
	if profile.has("rustication"):
		var courses: Array = profile["rustication"]
		var step := float(courses[0])
		var gate_top := g if gate.is_empty() else g + float(gate[1]) + float(gate[0]) + 0.3
		for row in floori(float(courses[1]) / step):
			var y := g + (row + 1) * step
			var color := Color(courses[2])
			if y < gate_top:
				var middle := width * 0.5
				var half := float(gate[0]) + 0.34
				_kquad(0.04, middle - half, y, y + 0.045, 0.034, color)
				_kquad(middle + half, width - 0.04, y, y + 0.045, 0.034, color)
			else:
				_kquad(0.04, width - 0.04, y, y + 0.045, 0.034, color)
	if profile.has("pilasters"):
		_fp_pilasters(width, g, top, profile["pilasters"])
	if profile.has("gable"):
		_fp_gable(width, top, profile["gable"], look)
	if profile.has("duct"):
		_lbox(width * float(profile["duct"]), 0.21, 0.4, 0.37, first + 0.5, top + 0.94, Color("#aebac4"))
	_fp_panels(profile.get("panels", []), width, foot, top)
	return true


func _fp_panels(panels: Array, width: float, foot: float, top: float) -> void:
	for p: Array in panels:
		var u := width * float(p[0])
		var half := minf(float(p[1]) * 0.5, minf(u, width - u) - 0.06)
		var sill := foot + float(p[2])
		var head := minf(sill + float(p[3]), top - 0.05)
		if half < 0.06 or head - sill < 0.08:
			continue
		var arch := minf(half, (head - sill) * 0.45) if p.size() > 5 and p[5] else 0.0
		var spring := head - arch
		var color := Color(p[4])
		_kquad(u - half, u + half, sill, spring, 0.045, color)
		if arch > 0.0:
			for i in 4:
				var a := PI * float(i) / 4.0
				var b := PI * float(i + 1) / 4.0
				_ktri(u, spring, u + cos(a) * half, spring + sin(a) * arch,
						u + cos(b) * half, spring + sin(b) * arch, 0.045, color)


func _fp_pilasters(width: float, g: float, top: float, spec: Dictionary) -> void:
	var half := float(spec["width"]) * 0.5
	var low := g + float(spec["base"])
	var high := minf(top - 0.2, g + float(spec["top"]))
	var depth := float(spec["depth"])
	var color := Color(spec["color"])
	for at: float in spec["at"]:
		var u := width * at
		_kbox(u - half, u + half, -0.06, depth, low + 0.23, high - 0.28, color)
		_kbox(u - half - 0.1, u + half + 0.1, -0.06, depth + 0.1, low - 0.12, low + 0.23, color)
		_kbox(u - half - 0.13, u + half + 0.13, -0.06, depth + 0.13, high - 0.28, high + 0.08, color.lightened(0.08))


func _fp_yard(start: float, end: float, first: float, top: float, look: Dictionary) -> void:
	var cols := maxi(1, roundi((end - start) / 2.95))
	var floor_h := float(look["floor"])
	for level in maxi(0, floori((top - first - 2.41) / floor_h) + 1):
		var y := first + 0.66 + level * floor_h
		for i in cols:
			var u := lerpf(start, end, (i + 0.5) / cols)
			_kquad(u - 0.45, u + 0.45, y, y + 1.32, 0.035, look["frame"])
			_kquad(u - 0.38, u + 0.38, y + 0.07, y + 1.25, 0.07, PAL_GLASS_DARK, M_GLASS)


func _fp_storey(width: float, y: float, h: float, top: float, floor_i: int, floors: int, cols: Array,
		look: Dictionary, profile: Dictionary) -> void:
	var wall: Color = look["wall"]
	if look.has("base") and y + h * 0.5 < _g + float(look["base"][1]):
		wall = look["base"][0]
	var v := float(profile.get("relief", 0.0))
	var panel := _fp_floor(profile.get("arched", []), floor_i, floors) and profile.has("arch_panel")
	if panel:
		_kbox(0.12, width - 0.12, -0.06, 0.09, y + 0.23, y + h - 0.22, look["trim"])
	var runs: Array = []
	for row: Dictionary in profile.get("loggias", []):
		var span := _fp_span(width, row)
		if span.y - span.x >= 1.1 and _fp_interval(row, floor_i, floors):
			runs.append([span, row])
	if profile.has("band"):
		var band: Array = profile["band"]
		runs.append([Vector2(width * float(band[0]), width * float(band[1])), {"depth": band[2], "ribbon": true}])
	runs.sort_custom(func(a, b): return a[0].x < b[0].x)
	var left := 0.0
	for run: Array in runs:
		var span: Vector2 = run[0]
		if span.x < left:
			continue
		_wall(_w(left, v), _w(span.x, v), y, y + h, _b, wall)
		_fp_recess(span, y, h, v, run[1], look)
		left = span.y
	_wall(_w(left, v), _w(width, v), y, y + h, _b, wall)
	if v > 0.0:
		_wall(_w(0, 0), _w(0, v), y, y + h, -_a, wall)
		_wall(_w(width, v), _w(width, 0), y, y + h, _a, wall)
		if floor_i == 0:
			_fp_deck(0, width, 0.0, v, y, wall, Vector3.DOWN)
		if floor_i == floors - 1:
			_fp_deck(0, width, 0.0, v, y + h, wall, Vector3.UP)
	var course := float(profile.get("course_depth", 0.0))
	if course > 0.0:
		kit_ledge(0.0, width, y + 0.18, 0.18, look.get("course", wall.lightened(0.12)), v + course)
	for i in cols.size():
		var u := float(cols[i])
		if runs.any(func(run): return u >= run[0].x - 0.65 and u <= run[0].y + 0.65):
			continue
		if floor_i == 0 and look.has("gate") and absf(u - width * 0.5) < float(look["gate"][0]) + 0.75:
			continue
		var face := v + (0.09 if panel else 0.0)
		for bay: Dictionary in profile.get("bays", []):
			var span := _fp_span(width, bay)
			if u > span.x + 0.3 and u < span.y - 0.3 and _fp_interval(bay, floor_i, floors):
				face = v + float(bay["depth"])
		if profile.has("rustication"):
			face += 0.04
		kit_face(face)
		var space := minf(u, width - u) - 0.15
		for neighbor in [i - 1, i + 1]:
			if neighbor >= 0 and neighbor < cols.size():
				space = minf(space, absf(u - float(cols[neighbor])) * 0.5)
		_fp_glaze_bay(u, y, h, space, floor_i, floors, look, profile)
	kit_face(v)
	for bay: Dictionary in profile.get("bays", []):
		_fp_bay(width, y, h, top, floor_i, floors, bay, wall, look)
	for stack: Dictionary in profile.get("stacks", []):
		var span := _fp_span(width, stack)
		if span.y - span.x < 0.65 or not _fp_interval(stack, floor_i, floors):
			continue
		var depth := float(stack.get("depth", 1.05))
		var col := Color(stack.get("color", look["accent"]))
		var slab := Color(stack.get("slab", wall.darkened(0.12)))
		kit_balcony_run(span.x, span.y, y + 0.15, look["rail"], col, slab, depth)
		_mf_low_rail(span.x, span.y, y + 0.15, _g, depth)
	kit_face(0.0)


func _fp_span(width: float, row: Dictionary) -> Vector2:
	var half := minf(width * 0.5 - 0.12, float(row.get("width", width * float(row.get("share", 1.0)))) * 0.5)
	var u := clampf(width * float(row["at"]), half + 0.08, width - half - 0.08)
	return Vector2(u - half, u + half)


func _fp_glaze_bay(u: float, y: float, h: float, space: float, k: int, floors: int, look: Dictionary, p: Dictionary) -> void:
	var win: Array = look.get("win", [0.8, 1.5, 0.95])
	var alt: Array = p.get("win2", [])
	if not alt.is_empty() and _fp_floor(alt[0], k, floors):
		win = alt.slice(1)
	var bay := _face > float(p.get("relief", 0.0)) + 0.19
	var arched := _fp_floor(p.get("arched", []), k, floors)
	var count := 1 if bay else int(p.get("pair", 1))
	var gap := 0.51 if arched else 0.21
	var half := minf(float(win[0]) * (0.84 if bay else 1.0), space / count - gap * 0.5)
	if half < 0.15:
		return
	var sill := float(win[2])
	var tall := minf(h - sill - 0.44, float(win[1]) * (1.12 if k == 0 else (0.82 if k == floors - 1 and alt.is_empty() else 1.0)))
	var trim: Color = look.get("trim", look["wall"])
	for j in count:
		var x := u + (j - (count - 1) * 0.5) * (2.0 * half + gap)
		if arched:
			kit_tenement_window(x, y + sill, tall - half, half, look["frame"], trim, Head.ARCH_HOOD, PAL_GLASS_DARK, look["bars"])
		else:
			_kquad(x - half - 0.08, x + half + 0.08, y + sill - 0.07, y + sill + tall + 0.07, _face + 0.028, look["frame"])
			if p.get("flat_windows", false):
				_kquad(x - half, x + half, y + sill, y + sill + tall, _face + 0.065, PAL_GLASS_DARK, M_GLASS)
			else:
				kit_casement(x, y + sill, tall, half, look["frame"], PAL_GLASS_DARK, look["bars"], false)
			if _fp_floor(p.get("pediments", []), k, floors):
				var head := y + sill + tall + 0.15
				_ktri(x - half - 0.09, head, x + half + 0.09, head, x, head + 0.24, _face + 0.15, look.get("heads", trim))
			elif look.has("heads"):
				_kquad(x - half - 0.065, x + half + 0.065, y + sill + tall + 0.1, y + sill + tall + 0.24, _face + 0.135, look["heads"])


func _fp_floor(rows: Array, k: int, floors: int) -> bool:
	return rows.has(float(k)) or rows.has(float(k - floors))


func _fp_interval(row: Dictionary, k: int, floors: int) -> bool:
	var first := int(row.get("from", 0))
	var last := int(row.get("to", floors - 1))
	return k >= (first if first >= 0 else floors + first) and k <= (last if last >= 0 else floors + last) \
			and (k + int(row.get("phase", 0))) % maxi(1, int(row.get("every", 1))) == 0


func _fp_deck(u0: float, u1: float, v0: float, v1: float, y: float, color: Color, normal: Vector3, far_y := INF) -> void:
	var y1 := y if far_y == INF else far_y
	_quad(_fp_point(u0, v0, y), _fp_point(u1, v0, y), _fp_point(u1, v1, y1), _fp_point(u0, v1, y1), normal, color)


func _fp_point(u: float, v: float, y: float) -> Vector3:
	var p := _w(u, v)
	return Vector3(p.x, y, p.y)


func _fp_recess(span: Vector2, y: float, h: float, v: float, row: Dictionary, look: Dictionary) -> void:
	var wall: Color = look["wall"]
	var back := maxf(-0.27, v - float(row["depth"]))
	var u0 := span.x
	var u1 := span.y
	var low := y + 0.26
	var high := y + h - float(row.get("slab", 0.32))
	for limits: Vector2 in [Vector2(y, low), Vector2(high, y + h)]:
		_wall(_w(u0, v), _w(u1, v), limits.x, limits.y, _b, look["frame"] if row.has("slab") else wall)
	_fp_deck(u0, u1, back, v, low, wall.darkened(0.25), Vector3.UP)
	_fp_deck(u0, u1, back, v, high, wall.darkened(0.37), Vector3.DOWN)
	if row.get("ribbon", false):
		_wall(_w(u0, back), _w(u1, back), low, high, _b, PAL_GLASS_DARK)
		_wall(_w(u0, back), _w(u0, v), low, high, _a, wall)
		_wall(_w(u1, v), _w(u1, back), low, high, -_a, wall)
		var pairs := maxi(1, roundi((u1 - u0) / 3.1))
		for k in pairs * 2 - 1:
			var u := lerpf(u0, u1, float(k + 1) / (pairs * 2))
			var half := 0.19 if k % 2 else 0.035
			_kbox(u - half, u + half, back - 0.025, v - 0.045, low + 0.012, high - 0.012, look["accent"] if k % 2 else look["frame"])
	else:
		kit_deep_loggia(u0, u1, low, high, v, back, wall.darkened(0.48), look["frame"], PAL_GLASS_DARK, _lit_flat((u0 + u1) * 0.5, y))
		var front := Color(row["color"]) if row.has("color") else look["accent"] as Color
		_kbox(u0 + 0.035, u1 - 0.035, v - 0.12, v + 0.03, low, low + float(row.get("parapet", 0.78)), front)


func _fp_shops(start: float, end: float, bottom: float, g: float, top: float, base: Color, spec: Dictionary, look: Dictionary) -> void:
	var width := end - start
	var widths: Array = spec.get("widths", [1, 1.4, 0.85])
	var units := _mf_units(width - 0.6, float(spec.get("repeat", 10.0)), widths)
	var total: float = units.reduce(func(sum, w): return sum + float(w), 0.0)
	var u := start + 0.3
	var sill := g + 0.18
	var head := top - 0.78
	var arched: bool = spec.get("arches", false)
	var reveal := -0.245
	var dark := Color(spec.get("color", "#393637"))
	var signs: Array = spec.get("signs", [])
	_wall(_w(start, 0), _w(end, 0), bottom, sill, _b, base)
	_wall(_w(start, 0), _w(end, 0), head, top, _b, base)
	_wall(_w(start, 0), _w(u, 0), sill, head, _b, base)
	for k in units.size():
		var next := u + (width - 0.6) * float(units[k]) / total
		var half := (next - u) * 0.5
		var mid := u + half
		_wall(_w(u, reveal), _w(next, reveal), sill, head, _b, dark)
		_kbox(u, u + 0.18, reveal - 0.04, 0.15, sill - 0.025, head + 0.025, base)
		_kbox(next - 0.16, next - 0.04, reveal - 0.035, 0.11, sill - 0.018, head + 0.018, base)
		if arched:
			kit_face(reveal + 0.04)
			var arch := minf(0.94, half - 0.22)
			kit_tenement_window(mid, sill + 0.27, head - sill - arch - 0.42, arch, look["frame"],
					base.lightened(0.12), Head.ARCH_HOOD, PAL_GLASS_STEEL, Bars.MULLION)
			kit_face(0.0)
		else:
			_kquad(u + 0.22, next - 0.2, sill + 0.12, head - 0.12, reveal + 0.08, PAL_GLASS_STEEL, M_PAVILION)
			_kquad(mid - 0.045, mid + 0.045, sill + 0.12, head - 0.12, reveal + 0.105, look["frame"])
		if spec.has("awning") and k % 3 != 2:
			_kbox(u + 0.14, next - 0.12, -0.04, 0.96, head - 0.05, head + 0.17, Color(spec["awning"]))
		elif not arched:
			var fascia := dark.lightened(0.25 + 0.07 * (k % 3))
			if k < signs.size() and signs[k] != null:
				fascia = Color(signs[k])
			_kbox(u + 0.21, next - 0.2, -0.04, 0.34, head + 0.12, head + 0.52, fascia)
		u = next
	_wall(_w(end - 0.3, 0), _w(end, 0), sill, head, _b, base)
	_fp_deck(start + 0.3, end - 0.3, reveal, 0.0, sill, base, Vector3.UP)
	_fp_deck(start + 0.3, end - 0.3, reveal, 0.0, head, base, Vector3.DOWN)


func _fp_bay(width: float, y: float, h: float, top: float, k: int, floors: int, row: Dictionary,
		wall: Color, look: Dictionary) -> void:
	if not _fp_interval(row, k, floors):
		return
	var span := _fp_span(width, row)
	var depth := float(row["depth"])
	var last := not _fp_interval(row, k + 1, floors) or k == floors - 1
	var high := top if k == floors - 1 else y + h
	var base: bool = k == 0 and row.get("base", false)
	var low := _g - 0.4 if base else y
	_wall(_w(span.x, 0), _w(span.x, depth), low, high, -_a, wall)
	_wall(_w(span.x, depth), _w(span.y, depth), low, high, _b, wall)
	_wall(_w(span.y, depth), _w(span.y, 0), low, high, _a, wall)
	if base:
		_mf_low_rail(span.x, span.y, _g, _g, depth)
		kit_face(depth)
		kit_shop_band(span.x + 0.35, span.y - 0.35, _g + 0.6, y - 0.65, 4.25, PAL_GLASS_STEEL)
		kit_face(0.0)
	if last:
		_fp_deck(span.x, span.y, 0.0, depth, high, look["roof"], Vector3.UP)
	if not base and (not _fp_interval(row, k - 1, floors) or k == 0):
		_fp_deck(span.x, span.y, 0.0, depth, y, wall, Vector3.DOWN)
	if row.get("balcony", false):
		kit_face(depth)
		kit_balcony_run(span.x + 0.06, span.y - 0.06, y + 0.15, look["rail"], look["accent"], wall.darkened(0.12), 0.54)
		kit_face(0.0)


func _fp_gable(width: float, top: float, spec: Dictionary, look: Dictionary) -> void:
	var span := _fp_span(width, spec)
	var mid := (span.x + span.y) * 0.5
	var half := (span.y - span.x) * 0.5
	var rise := float(spec["rise"])
	var wall := Color(spec.get("color", look["wall"]))
	var rim := Color(spec.get("rim", look["roof"]))
	var face := float(spec.get("depth", 0.08))
	var triangular: bool = spec.get("shape", "round") == "triangle"
	var pts: Array[Vector2] = []
	if triangular:
		pts = [Vector2(span.x, top + 0.13), Vector2(mid, top + rise), Vector2(span.y, top + 0.13)]
	else:
		for i in 13:
			var angle := PI * float(i) / 12.0
			pts.append(Vector2(mid - half * cos(angle), top + rise * (0.13 + 0.87 * sin(angle))))
	kit_face(face)
	kit_silhouette(pts, top, float(spec.get("run", 3.0)) + face, wall, rim)
	if spec.has("rim"):
		for j in pts.size() - 1:
			var a := pts[j]
			var b := pts[j + 1]
			_kdiag(a.x, a.y - 0.10, b.x, b.y - 0.10, 0.15, face + 0.08, rim)
		if not triangular or not look.has("wrap"):
			kit_ledge(span.x, span.y, top - 0.32, 0.26, rim, 0.19)
	var windows := int(spec.get("windows", 0))
	for k in windows:
		var u := mid + (k - (windows - 1) * 0.5) * half * 1.52 / windows
		var hw := minf(0.39, half / maxf(windows, 1) * 0.6)
		kit_tenement_window(u, top + rise * 0.18, rise * 0.29, hw, look["frame"], wall.lightened(0.1), Head.ARCH_HOOD)
	kit_face(0.0)


func _fp_firewall(width: float, bottom: float, top: float, spec: Dictionary) -> void:
	var color := Color(spec["color"])
	var high := top + float(spec.get("above", 0.0))
	_wall(_o, _w(width, 0), bottom, top, _b, color)
	if high > top:
		_kbox(0.1, width - 0.1, -0.42, 0.065, top - 0.18, high, color)
	for at: float in spec.get("stripes", []):
		var mid := width * at
		_kbox(mid - 0.34, mid + 0.34, -0.31, 0.22, maxf(bottom, top - 9.0), high + 0.35, Color("#d4cbbc"))
		_kbox(mid - 0.44, mid + 0.44, -0.37, 0.29, high + 0.35, high + 0.48, color.darkened(0.18))


func _fp_upper(width: float, low: float, high: float, look: Dictionary, glass: bool) -> void:
	var count := roundi(width / (1.35 if glass else 2.95))
	for k in count:
		var pitch := width / count
		var u := (k + 0.5) * pitch
		if glass:
			_kquad(u - pitch * 0.43, u + pitch * 0.43, low + 0.32, high - 0.42, 0.085, Color("#283743"), M_GLASS)
			_kquad(u + pitch * 0.42, u + pitch * 0.49, low + 0.16, high - 0.22, 0.145, Color("#56626a"))
		else:
			for offset in [-0.215, 0.215]:
				kit_casement(u + offset * pitch, low + 0.48, high - low - 1.05, pitch * 0.16, look["frame"], PAL_GLASS_DARK, Bars.NONE, false)


func _mf_part_top(poly: PackedVector2Array, street: Array[bool], g: float, y0: float, top: float,
		look: Dictionary, roof: Dictionary, bridged: bool) -> void:
	var attic: Dictionary = look.get("attic", {})
	var step_rise := float(roof.get("rise", attic.get("rise", 0.0)))
	if step_rise > 0.12 and look.has("roof_step") and _fp_stepped_roof(poly, top, step_rise, look):
		if bridged:
			_soffit(poly, y0, (look["wall"] as Color).darkened(0.3))
		return
	var wall: Color = look["wall"]
	var slope := street.duplicate()
	var mansard: bool = look.get("roof_shape") == "mansard"
	var rise := float(attic.get("rise", roof.get("rise", look.get("roof_rise", 3.0) if mansard else 0.0)))
	var inset := float(attic.get("inset", look.get("roof_in", rise * 1.43)))
	if not roof.is_empty():
		for i in poly.size():
			slope[i] = _mf_open(poly[i], poly[(i + 1) % poly.size()], roof["open"])
	if attic.get("hip", false):
		slope.fill(true)
	var ring := poly
	if rise > 0.0 and slope.has(true):
		for factor: float in [1.0, 0.6, 0.36, 0.22, 0.13]:
			var inner := _mf_top_ring(poly, slope, inset * factor)
			if not inner.is_empty() and inner != poly:
				ring = inner
				break
	if ring == poly:
		rise = 0.0
		_cap(poly, top, look["roof"])
		if look.has("eaves"):
			var eaves: Array = look["eaves"]
			_ring_slab(poly, top - float(eaves[1]), top + 0.2, float(eaves[0]), eaves[2])
			_cap(poly, top + 0.2, look["roof"])
		elif not (look.get("setbacks", []) as Array).is_empty():
			kit_terrace_rail(poly, top, 0.91, look["accent"], look["frame"])
		else:
			_parapet(poly, top, 0.52, wall)
	else:
		var well := kit_ccw(_pts(attic.get("well", [])))
		var has_well := well.size() >= 3 and Array(well).all(func(p: Vector2): return Geometry2D.is_point_in_polygon(p, ring))
		var sag := float(attic.get("sag", 0.0))
		var has_deck := attic.has("deck")
		_mf_roof_faces(poly, ring, slope, top, top + rise, look, sag == 0.0 and not has_well and not has_deck)
		if has_well:
			_fp_roof_well(ring, well, top, top + rise, look)
		elif sag > 0.0:
			_fp_sag(ring, top + rise, sag, (look["roof"] as Color).darkened(0.06))
		elif has_deck:
			_cap(ring, top + rise, Color(attic["deck"]))
	if look.has("wrap"):
		var band: Array = look["wrap"]
		var y := top - float(band[0])
		var step := float(band[4]) if band.size() > 4 else top - g
		while y > g + 1.5:
			_ring_slab(poly, y - float(band[1]), y, float(band[2]), Color(band[3]))
			y -= step
	if bridged:
		_soffit(poly, y0, wall.darkened(0.3))
	if look.has("corner_rail"):
		_fp_corner_rail(poly, g, top, look)
	_fp_roof_rows(poly, ring, street, top, rise, look, attic)
	_fp_rooftop(poly, ring, top + (0.2 if ring == poly and look.has("eaves") else 0.0), rise, look)


func _fp_roof_well(ring: PackedVector2Array, well: PackedVector2Array, low: float, high: float, look: Dictionary) -> void:
	var roof: Color = look["roof"]
	_cap_holes(ring, [well], high, roof.darkened(0.06))
	_cap(well, low, roof.darkened(0.32))
	for i in well.size():
		var a := well[i]
		var b := well[(i + 1) % well.size()]
		var out := -_out(well, a, b)
		var width := kit_front_out(a, b, out)
		_wall(_o, _w(width, 0), low, high, out, (look["wall"] as Color).darkened(0.19))
		if width > 5.0:
			_fp_yard(0.38, width - 0.38, low + 0.15, high, look)


func _fp_stepped_roof(poly: PackedVector2Array, top: float, rise: float, look: Dictionary) -> bool:
	var step: Array = look["roof_step"]
	var out := Vector2(step[0][0], step[0][1]).normalized()
	var along := Vector2(-out.y, out.x)
	var centre := _centre(poly)
	var reach := 1.0
	var eave := -INF
	for p in poly:
		reach = maxf(reach, centre.distance_to(p) + 1.0)
		eave = maxf(eave, (p - centre).dot(out))
	var depth := float(step[1])
	var split := centre + out * (eave - depth)
	var side_a := split - along * reach
	var side_b := split + along * reach
	var strip := PackedVector2Array([side_a, side_a + out * reach * 2.0, side_b + out * reach * 2.0, side_b])
	var upper := Geometry2D.clip_polygons(poly, strip)
	var lower := Geometry2D.intersect_polygons(poly, strip)
	if upper.size() != 1 or lower.size() != 1 or _area(upper[0]) < 4.0 or _area(lower[0]) < 4.0:
		return false
	_prism(upper[0], top, top + rise, look["wall"], look["roof"])
	var low: PackedVector2Array = lower[0]
	var sheet := Color(step[3])
	var pitch := clampf(float(step[2]), 0.0, rise - 0.12) / depth
	var lifted := func(p: Vector2) -> Vector3:
		return Vector3(p.x, top + 0.06 + pitch * clampf(eave - (p - centre).dot(out), 0.0, depth), p.y)
	var normal := Vector3(out.x * pitch, 1.0, out.y * pitch).normalized()
	var indices := Geometry2D.triangulate_polygon(low)
	for i in range(0, indices.size(), 3):
		_tri(lifted.call(low[indices[i]]), lifted.call(low[indices[i + 1]]), lifted.call(low[indices[i + 2]]),
				normal, sheet, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	for i in low.size():
		var a := low[i]
		var b := low[(i + 1) % low.size()]
		if a.distance_to(b) < 0.05 or absf(((a + b) * 0.5 - split).dot(out)) < 0.015:
			continue
		var edge_out := _out(low, a, b)
		_quad(Vector3(a.x, top, a.y), Vector3(b.x, top, b.y), lifted.call(b), lifted.call(a),
				Vector3(edge_out.x, 0.0, edge_out.y), sheet)
	_fp_rooftop(upper[0], upper[0], top + rise, 0.0, look)
	return true


func _fp_corner_rail(poly: PackedVector2Array, g: float, top: float, look: Dictionary) -> void:
	var spec: Array = look["corner_rail"]
	var center := Vector2(spec[0], spec[1])
	var rim := PackedVector2Array()
	for i in poly.size():
		var p := poly[i]
		var prev := _out(poly, poly[posmod(i - 1, poly.size())], p)
		var next := _out(poly, p, poly[(i + 1) % poly.size()])
		rim.append(p + (prev + next).normalized() * 0.92)
	var first := g + float(look["ground"]) + 0.12
	var h := float(look["floor"])
	for k in maxi(0, floori((top - first) / h)):
		var y := first + k * h
		for i in poly.size():
			var j := (i + 1) % poly.size()
			if maxf(poly[i].distance_to(center), poly[j].distance_to(center)) > float(spec[2]):
				continue
			for face: Vector2 in [Vector2(y, 1.0), Vector2(y - 0.18, -1.0)]:
				_quad(Vector3(poly[i].x, face.x, poly[i].y), Vector3(poly[j].x, face.x, poly[j].y),
						Vector3(rim[j].x, face.x, rim[j].y), Vector3(rim[i].x, face.x, rim[i].y), Vector3.UP * face.y, look["frame"])
			var out := _out(poly, poly[i], poly[j])
			_wall(rim[i], rim[j], y - 0.18, y, out, look["frame"])
			_wall(rim[i], rim[j], y, y + 0.88, out, look["accent"])


## The folded panels sink inside the ridge ring, keeping the same shared roof edges.
func _fp_sag(ring: PackedVector2Array, y: float, sag: float, color: Color) -> void:
	var indices := Geometry2D.triangulate_polygon(ring)
	for i in range(0, indices.size(), 3):
		var points: Array[Vector3] = []
		for j in 3:
			var p := ring[indices[i + j]]
			points.append(Vector3(p.x, y, p.y))
		var middle := (points[0] + points[1] + points[2]) / 3.0 - Vector3.UP * sag
		var uv := Vector2(-1, -1)
		for j in 3:
			var a := points[j]
			var b := points[(j + 1) % 3]
			var n := (b - a).cross(middle - a).normalized()
			_tri(a, b, middle, n if n.y > 0.0 else -n, color, uv, uv, uv, -1.0)


## Height of the closed roof at a point inside its outline, including its inclined faces.
func _fp_roof_y(p: Vector2, poly: PackedVector2Array, ring: PackedVector2Array, top: float, rise: float) -> float:
	if rise == 0.0 or Geometry2D.is_point_in_polygon(p, ring):
		return top + rise
	for i in poly.size():
		var j := (i + 1) % poly.size()
		var a := poly[i]
		var out := _out(poly, a, poly[j])
		var d := (a - ring[i]).dot(out)
		if d > 0.04 and Geometry2D.is_point_in_polygon(p, PackedVector2Array([a, poly[j], ring[j], ring[i]])):
			return top + rise * clampf((a - p).dot(out) / d, 0.0, 1.0)
	return top


func _fp_roof_rows(poly: PackedVector2Array, ring: PackedVector2Array, street: Array[bool], top: float,
		rise: float, look: Dictionary, attic: Dictionary) -> void:
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var width := kit_front_out(a, b, _out(poly, a, b))
		var slope_run := absf((a - ring[i]).dot(_b))
		if width < 4.0:
			continue
		var lights := _fp_match(look.get("rooflights", []), width)
		if not lights.is_empty() and slope_run > 0.8:
			_fp_rooflights(lights, width, top, rise, slope_run)
		var facade := _fp_match(look.get("facades", []), width)
		var row: Dictionary = facade.get("dormers", attic)
		var belt: bool = row.has("belt")
		if not row.has("step") or not (street[i] or row.get("all", false)) or (not belt and rise > 0.0 and slope_run < 0.6):
			continue
		var count := maxi(1, roundi((width - 0.8) / float(row["step"])))
		if belt:
			kit_ledge(0.14, width - 0.14, top - 0.07, 0.24, Color(row["belt"]), 0.30)
		for r in int(row.get("rows", 1)):
			for k in count:
				var u := width * (k + 0.5) / count
				var depth := -0.10 if belt else lerpf(0.27, 0.67, float(r)) * slope_run if slope_run > 0.6 else 0.85
				var high := float(row.get("height", 1.45)) * (1.0 - 0.36 * r)
				var wide := float(row.get("width", 1.65)) * (1.0 - 0.33 * r)
				var style: String = row.get("style", "shed")
				if belt and (k == 0 or k == count - 1):
					style = "shed"
					wide *= 1.68
					high *= 1.35
				elif belt and k == count / 2:
					style = "round"
					wide *= 1.72
					high *= 1.60
				var half := minf(width / count * 0.46, wide * 0.5)
				var front := _w(u, -depth)
				if not belt and not Geometry2D.is_point_in_polygon(front, poly):
					continue
				var y := top if belt else _fp_roof_y(front, poly, ring, top, rise)
				_fp_dormer(u, half, depth, y, high, style, row, look)


func _fp_dormer(u: float, half: float, depth: float, y: float, h: float, style: String,
		attic: Dictionary, look: Dictionary) -> void:
	var front := -depth
	var run := float(attic.get("return", 0.93))
	var wall := Color(attic["color"]) if attic.has("color") else look["frame"] as Color
	var paint: Color = look["roof"]
	var foot := y - 0.32
	var closed := style in ["round", "gable"] and bool(attic.get("closed", false))
	if not closed:
		_lbox(u, front - run * 0.5, half, run * 0.5, foot, y + h, wall, M_STONE, paint)
	kit_face(front)
	var pts: Array[Vector2] = []
	if style == "round":
		kit_tenement_window(u, y + 0.12, h * 0.43, half * 0.51, look["frame"], wall, Head.ARCH_HOOD, PAL_GLASS_DARK, Bars.NONE)
		for i in 7:
			pts.append(Vector2(u - cos(PI * i / 6.0) * half, y + h + 0.06 + sin(PI * i / 6.0) * half * 0.5))
	else:
		if attic.get("flat_windows", false):
			_kquad(u - half * 0.67, u + half * 0.67, y + 0.15, y + 0.15 + h * 0.66,
					front + 0.045, PAL_GLASS_DARK, M_GLASS)
		else:
			kit_casement(u, y + 0.15, h * 0.66, half * 0.67, look["frame"], PAL_GLASS_DARK, Bars.MULLION, false)
		if style == "gable":
			pts = [Vector2(u - half, y + h + 0.048), Vector2(u, y + h + half * 0.61), Vector2(u + half, y + h + 0.048)]
	if not pts.is_empty():
		kit_face(front if closed else front + 0.027)
		kit_silhouette(pts, foot if closed else y + h, run if closed else run + 0.054, wall, paint)
		if closed:
			_fp_deck(u - half, u + half, front - run, front, foot, wall, Vector3.DOWN)
	kit_face(0.0)


func _fp_rooflights(row: Dictionary, width: float, top: float, rise: float, run: float) -> void:
	var at: Array = row["at"]
	var center := (Vector2(at[0], at[1]) - _o).dot(_a)
	var groups: Array = row["groups"]
	var pitch := float(row["width"]) + 0.2
	var total: float = groups.reduce(func(sum, count): return sum + float(count) * pitch, (groups.size() - 1) * pitch * 1.5)
	var u := clampf(center - total * 0.5, 0.35, maxf(0.35, width - total - 0.35))
	for group: float in groups:
		for k in int(group):
			if u + pitch > width - 0.15:
				return
			var near := run * 0.12
			var far := minf(run * 0.88, near + float(row["length"]))
			var y := top + near * rise / run + 0.085
			var y1 := top + far * rise / run + 0.085
			var normal := (Vector3.UP * (far - near) + Vector3(_b.x, 0.0, _b.y) * (y1 - y)).normalized()
			_fp_deck(u, u + pitch - 0.2, -near, -far, y, Color("#c0c8cf"), normal, y1)
			var lift := (y1 - y) * 0.065 / (far - near)
			_mode = M_GLASS
			_fp_deck(u + 0.09, u + pitch - 0.29, -near - 0.065, -far + 0.065, y + lift + 0.055, Color("#31495e"), normal, y1 - lift + 0.055)
			_mode = M_STONE
			u += pitch
		u += pitch * 1.5


func _fp_rooftop(poly: PackedVector2Array, ring: PackedVector2Array, top: float, rise: float, look: Dictionary) -> void:
	var longest := Vector2.RIGHT
	for i in poly.size():
		var d := poly[(i + 1) % poly.size()] - poly[i]
		if d.length_squared() > longest.length_squared():
			longest = d
	var along := longest.normalized()
	var across := Vector2(-along.y, along.x)
	var low := Vector2(INF, INF)
	var high := Vector2(-INF, -INF)
	var sag := float((look.get("attic", {}) as Dictionary).get("sag", 0.0)) if rise > 0.0 else 0.0
	var equipment: Array = look.get("rooftop", [])
	for row: Array in equipment:
		_a = along
		_b = across
		_fp_plant(row, poly, ring, top, rise, sag)
	var stacks: Array = look.get("chimneys", [])
	if stacks.is_empty():
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = int(look["roof_seed"]) ^ hash(poly[0])
	var placed: Array[Vector2] = []
	for p in poly:
		var uv := Vector2(p.dot(along), p.dot(across))
		low = low.min(uv)
		high = high.max(uv)
	for attempt in int(stacks[0]) * 20:
		var k := placed.size()
		if k >= int(stacks[0]):
			break
		var at := along * rng.randf_range(low.x, high.x) + across * rng.randf_range(low.y, high.y)
		if not Geometry2D.is_point_in_polygon(at, poly):
			continue
		var edge := _dist_to_ring(at, poly)
		var clustered := _fp_roof_y(at, poly, ring, top, rise) >= top + rise * 0.50 if rise > 0.0 else (edge <= 3.0 or k % 3 == 2)
		if edge < 0.36 or (attempt < int(stacks[0]) * 9 and not clustered):
			continue
		if placed.any(func(p: Vector2): return p.distance_to(at) < 1.60) or equipment.any(
				func(r): return Vector2(r[1], r[2]).distance_to(at) < maxf(r[3], r[4]) + 0.7):
			continue
		var kind := k % 6
		var hw := [1.25, 0.46, 0.64, 0.31, 1.14, 1.02][kind] as float * rng.randf_range(0.83, 1.15)
		var hd := [0.30, 0.44, 0.48, 0.30, 0.28, 0.66][kind] as float
		var h := float(stacks[2]) * ([0.96, 1.18, 0.14, 0.47, 0.78, 0.10][kind] as float)
		var color := Color(stacks[1]).lightened(rng.randf_range(-0.08, 0.13))
		if kind == 2 or kind == 5:
			color = Color("#3d424b") if kind == 2 else (look["roof"] as Color).lightened(0.24)
		_a = along.rotated((PI * 0.5 if kind == 0 or kind == 4 else 0.0) + rng.randf_range(-0.23, 0.23))
		_b = Vector2(-_a.y, _a.x)
		if _fp_plant(["box", at.x, at.y, hw, hd, h, color], poly, ring, top, rise, sag):
			placed.append(at)


func _fp_plant(row: Array, poly: PackedVector2Array, ring: PackedVector2Array, top: float, rise: float, sag: float) -> bool:
	_o = Vector2(row[1], row[2])
	var kind: String = row[0]
	var hw := float(row[3])
	var hd := float(row[4])
	var h := float(row[5])
	var color := Color(row[6] if row.size() > 6 else "#c3c5c3")
	var cap := Color(row[7]) if row.size() > 7 else Color.TRANSPARENT
	var rect := _rect(0.0, 0.0, hw + 0.09, (hw if kind == "ring" else hd) + 0.09)
	var y := _fp_roof_y(_o, poly, ring, top, rise)
	var base := y
	for p in rect:
		if not Geometry2D.is_point_in_polygon(p, poly):
			return false
		base = minf(base, _fp_roof_y(p, poly, ring, top, rise))
	if kind == "ring":
		var outer := _circle(_o, hw, 8)
		var inner := _circle(_o, hd, 8)
		var rim := y + h
		var well := y + h * 0.63
		_frustum(outer, base - 0.09, outer, rim, color)
		for i in inner.size():
			var a := inner[i]
			var b := inner[(i + 1) % inner.size()]
			_wall(a, b, well, rim, -_out(inner, a, b), color.darkened(0.28))
		_strip(inner, outer, rim, cap if cap.a > 0.0 else color.lightened(0.15))
		_cap(inner, well, cap.darkened(0.28) if cap.a > 0.0 else color.darkened(0.76))
		return true
	if kind == "monitor":
		_fp_monitor(hw, hd, base - 0.09, y, h, color, cap if cap.a > 0.0 else color)
		return true
	_lbox(0.0, 0.0, hw * (0.6 if kind in ["box", "lift", "chimney"] else 1.0), hd, base - 0.09 - sag, y + h, color, M_STONE, cap)
	match kind:
		"glass":
			var room := _rect(0, 0, hw, hd)
			for i in room.size():
				var a := room[i]
				var b := room[(i + 1) % room.size()]
				var width := kit_front_out(a, b, _out(room, a, b))
				_fp_upper(width, y, y + h, {}, true)
		"pit":
			for u in [-hw + 0.13, hw - 0.13]:
				_lbox(u, 0.0, 0.13, hd, y + h - 0.07, y + h + 0.38, color.lightened(0.19))
			for v in [-hd + 0.13, hd - 0.13]:
				_lbox(0.0, v, hw - 0.27, 0.13, y + h - 0.07, y + h + 0.38, color.lightened(0.19))
		"dish":
			var dish := _circle(_o + _b * hd * 0.62, hw, 9)
			_frustum(dish, y + h + 0.06, _circle(_o, hw * 0.31, 9), y + h - 0.48, color)
			_cap(dish, y + h + 0.06, color.lightened(0.24))
		"skylight":
			_frustum(_rect(0, 0, hw - 0.06, hd - 0.06), y + h - 0.06, _rect(0, 0, hw - 0.2, hd * 0.36), y + h + 0.58, Color("#54748b"))
			_cap(_rect(0, 0, hw - 0.2, hd * 0.36), y + h + 0.58, Color("#647e94"))
			for u: float in [-0.67, -0.33, 0.0, 0.33, 0.67]:
				_beam(_fp_point(hw * u, -hd + 0.07, y + h + 0.046), _fp_point(hw * u, -hd * 0.36, y + h + 0.61), 0.055, color)
		"ac":
			_mode = M_STONE
			_cap(_circle(_o, minf(hw, hd) * 0.73, 8), y + h + 0.028, color.darkened(0.57))
		"planter":
			var bush := _rect(0.0, 0.0, hw - 0.07, hd - 0.07)
			var green := Color("#597440")
			_frustum(bush, y + h - 0.035, _rect(0, 0, hw * 0.72, hd * 0.63), y + h + 0.44, green)
			_cap(_rect(0, 0, hw * 0.72, hd * 0.63), y + h + 0.44, green.lightened(0.18))
	return true


func _fp_monitor(hw: float, hd: float, base: float, y: float, h: float, wall: Color, roof: Color) -> void:
	var ring := _rect(0.0, 0.0, hw, hd)
	var eave := y + h * 0.36
	var peak := y + h
	var centre := Vector3(_o.x, peak, _o.y)
	var uv := Vector2(-1, -1)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var mid := (a + b) * 0.5
		var out := _out(ring, a, b)
		var normal := Vector3(out.x, 0.0, out.y)
		var left := Vector3(a.x, eave, a.y)
		var right := Vector3(b.x, eave, b.y)
		var ridge := Vector3(mid.x, peak, mid.y)
		_wall(a, b, base, eave, out, wall)
		_tri(left, right, ridge, normal, wall, uv, uv, uv, -1.0, false)
		var offset := normal * 0.045
		var vent_sill := Vector3(mid.x, eave + h * 0.045, mid.y) + offset
		var vent_half := (right - left) * 0.29
		_tri(vent_sill - vent_half, vent_sill + vent_half, vent_sill + Vector3.UP * h * 0.43,
				normal, PAL_GLASS_DARK, uv, uv, uv, -1.0, false)
		for corner: Vector3 in [left, right]:
			var roof_normal := (ridge - centre).cross(corner - centre).normalized()
			_tri(centre, ridge, corner, roof_normal if roof_normal.y > 0.0 else -roof_normal,
					roof, uv, uv, uv, -1.0)
