extends "res://scripts/landmarks/shared.gd"
## Street-front relief over the mapped shell. Measures on a face run in kit_front_out's frame.

## Roof pieces whose eighth value is their own (rows, storeys, a height), not a heading in degrees.
const FP_OWN_EIGHTH := ["solar", "party_stack", "ridge_stack", "lattice"]


const FP_PAVEMENT_CLEAR := 0.45
const FP_SHOP_ROOM := 2.6
const FP_GRADE_EPS := 0.005

var _fp_auto := false
var _fp_first := NAN
var _fp_face_auto := false
var _fp_shift := 0.0


## Find one level through the whole house before drawing any of its faces. Only the dressed
## ground-level faces contribute to it. The roof, wall foot and terrain-relative UVs keep _g.
func _mf_begin_faces(site: Dictionary, look: Dictionary, masses: Array[Array]) -> void:
	_fp_auto = str(site["key"]).begins_with("sf_") and look.has("profiled") \
			and not look.has("openings") and not look.has("own")
	for row: Dictionary in look.get("facades", []):
		_fp_auto = _fp_auto and not row.has("openings") and not row.has("ground_row")
	_fp_first = NAN
	if not _fp_auto:
		return
	var first := -INF
	var graded := false
	for part: Array in masses:
		if float(part[1]) > 6.0:
			continue
		for vol: Array in part[2]:
			var ring: PackedVector2Array = vol[0]
			var height := float(vol[1])
			var finish: Dictionary = vol[2]
			var tiers := _mf_tiers(ring, height, finish)
			if not tiers.is_empty():
				height = float(tiers[0][1])
			for i in ring.size():
				var a := ring[i]
				var b := ring[(i + 1) % ring.size()]
				if a.distance_to(b) < 0.05:
					continue
				var out := _out(ring, a, b)
				var width := kit_front_out(a, b, out)
				var rondo := _fp_rondo_span(width, height, finish)
				if rondo != Vector2.ZERO:
					if rondo.x > 0.0:
						var samples := _fp_pavement(Vector2(0.0, width), maxi(2, ceili(width / 0.5)))
						var hi: float = samples.max()
						graded = graded or hi > _g + FP_GRADE_EPS or float(samples.min()) < _g - FP_GRADE_EPS
						first = maxf(first, maxf(_g + rondo.x, hi + rondo.y))
					continue
				var dress := _mf_face_look(a, b, out, height, finish, vol[3] if tiers.is_empty() else {})
				var face_look: Dictionary = dress[1]
				var profile := _fp_profile(face_look, width, height)
				if not _fp_dressed(width, face_look, dress[0], profile):
					continue
				var ground := float(profile.get("ground", face_look["ground"]))
				var nominal := _g + maxf(0.6, ground)
				first = maxf(first, nominal)
				if not _fp_has_ground_row(width, height, ground, face_look, profile):
					continue
				var samples := _fp_pavement(Vector2(0.0, width), maxi(2, ceili(width / 0.5)))
				var hi: float = samples.max()
				graded = graded or hi > _g + FP_GRADE_EPS or float(samples.min()) < _g - FP_GRADE_EPS
				first = maxf(first, _fp_first_needed(width, nominal, hi, ground, face_look, profile))
	if graded and is_finite(first):
		_fp_first = first


## These anchored fronts have their own floor counts, but use the same house datum.
## A negative nominal marks a blank end or billboard without a ground row.
func _fp_rondo_span(width: float, height: float, look: Dictionary) -> Vector2:
	var rondo: Dictionary = look.get("rondo", {})
	if rondo.is_empty() or height < float(rondo.get("min_height", 0.0)):
		return Vector2.ZERO
	var row := _mf_rondo_row(width, rondo)
	if row.has("gallery"):
		return Vector2(1.65, FP_PAVEMENT_CLEAR - 0.21)
	if row.has("ribbon"):
		return Vector2(5.03, FP_SHOP_ROOM + 0.56)
	if not row.is_empty():
		return Vector2(-1.0, 0.0)
	if not rondo.has("arc"):
		return Vector2.ZERO
	return Vector2(float(look["ground"]), FP_SHOP_ROOM + 0.68) if _mf_rondo_inner(rondo["arc"]) else Vector2(2.66, 2.2)


func _mf_rondo_grade(nominal: float, pitch: float, floors: int, top: float, bridged: bool) -> Dictionary:
	_fp_face_auto = _fp_auto and not bridged
	if not _fp_face_auto:
		return super._mf_rondo_grade(nominal, pitch, floors, top, bridged)
	var first := nominal if is_nan(_fp_first) else minf(_fp_first, top)
	_fp_shift = first - nominal
	if first > nominal:
		floors = clampi(floori((top - first) / pitch), 0, floors)
	_fp_storey_record(first, floors, top)
	return {"first": first, "floors": floors, "shop": _fp_band_sill.bind(first), "window": _fp_grade_sill.bind(first),
			"door": _fp_rondo_door.bind(first)}


func _fp_storey_record(first: float, floors: int, top: float) -> void:
	fp_storeys.append({"site": _r2["site"], "first": first, "floors": floors, "has_line": first < top - 0.01})


func _fp_rondo_door(span: Vector2, sill: float, head: float, bottom: float, first: float) -> Array[float]:
	var samples := _fp_pavement(span)
	if _fp_on_grade():
		sill = samples.max()
		head = minf(first - 0.12, maxf(head + _fp_shift, sill + 2.05))
		_fp_threshold_step(span, bottom, sill, samples.min())
	_fp_record(span, "door", samples, sill, sill, head, head, first)
	return [sill, head]


func _fp_profile(look: Dictionary, width: float, height: float) -> Dictionary:
	var profile := _fp_match(look.get("facades", []), width)
	return {} if height < float(profile.get("min_height", 0.0)) else profile


func _fp_dressed(width: float, look: Dictionary, style: String, profile: Dictionary) -> bool:
	if profile.has("firewall") or profile.has("yard") or (profile.is_empty() and look.has("yard")):
		return false
	if profile.is_empty() and style not in ["full", "windows"]:
		return false
	return width >= 2.6 or profile.has("rhythm") or profile.has("axes")


func _fp_has_ground_row(width: float, height: float, ground: float, look: Dictionary, profile: Dictionary) -> bool:
	if height > float(look.get("upper_glass", INF)) + 1.0:
		return false
	if look.has("curtain_wall") or profile.has("panels") or not _fp_gate(width, look, profile).is_empty():
		return true
	if profile.get("ground_window", false):
		return true
	if ground <= 2.0:
		return height > maxf(0.6, ground) + float(profile.get("floor", look["floor"])) + 0.2
	return profile.has("shops") or (width > 8.0 and not profile.get("solid_base", false))


func _fp_first_needed(width: float, nominal: float, hi: float, ground: float, look: Dictionary, profile: Dictionary) -> float:
	var needed := nominal
	var shops: Dictionary = profile.get("shops", {})
	if ground > 2.0 and profile.has("shops"):
		var head_drop := 0.79 if shops.get("shallow", false) else 0.9
		needed = maxf(needed, hi + FP_SHOP_ROOM + head_drop)
	elif ground > 2.0 and width > 8.0 and not profile.has("solid_base") and not profile.has("panels"):
		needed = maxf(needed, hi + FP_SHOP_ROOM + 0.65)
	if ground <= 2.0:
		var win: Array = look.get("win", [0.8, 1.5, 0.95])
		var sill := float(win[2])
		var alt: Array = profile.get("win2", [])
		if not alt.is_empty() and _fp_floor(alt[0], 0, 1):
			sill = minf(sill, float(alt[3]))
		if (profile.get("stacks", []) as Array).any(func(row: Dictionary) -> bool: return row.get("french", false)):
			sill = minf(sill, 0.16)
		if profile.has("band") or not (profile.get("loggias", []) as Array).is_empty() or not (profile.get("panel_loggias", []) as Array).is_empty():
			sill = minf(sill, 0.26)
		if profile.has("curtain"):
			var curtain: Array = profile["curtain"]
			sill = minf(sill, float(curtain[4]) if curtain.size() > 5 else 0.32)
		needed = maxf(needed, hi + FP_PAVEMENT_CLEAR - sill)
	if profile.get("ground_window", false) or (ground > 2.0 and profile.has("shops")):
		needed = maxf(needed, hi + FP_PAVEMENT_CLEAR + 0.9)
	var gate: Array = _fp_gate(width, look, profile)
	if not gate.is_empty():
		var half := float(gate[0])
		var pavement: float = _fp_pavement(Vector2(width * 0.5 - half, width * 0.5 + half)).max()
		needed = maxf(needed, nominal + pavement - _g + maxf(0.0, 2.05 - float(gate[1])))
	for bay: Dictionary in profile.get("bays", []):
		if bay.get("base", false) and not bay.get("round", false) and not bay.get("bowed", false):
			needed = maxf(needed, hi + FP_SHOP_ROOM + 0.65)
	return needed


func _fp_gate(width: float, look: Dictionary, profile: Dictionary) -> Array:
	return profile.get("gate", look.get("gate", [])) if width > 6.0 else []


func _fp_on_grade() -> bool:
	return _fp_face_auto and not is_nan(_fp_first)


func _build_profiled_front(site: Dictionary) -> void:
	var look: Dictionary = site["look"]
	if look.has("night"):
		kit_night(look["night"])
	_mf_site(site, look.merged({"roof_seed": hash(site["key"])}, true))
	if look.has("crown"):
		_fp_crown(look["crown"], look)


## A roof no eave line can give, as data over the flat top of the house: `faces` ([[x, z, height], ...]
## round each sloping piece), a set-back `body` ({"ring", "from", "to", "glazed": how many of its first
## edges are a ribbed glass wall}) and `lights` ([face, share along, share up, half width, half height]).
func _fp_crown(crown: Dictionary, look: Dictionary) -> void:
	_mode = M_STONE
	var roof: Color = look["roof"]
	var none := Vector2(-1, -1)
	var faces: Array = []
	for row: Array in crown["faces"]:
		var points: Array[Vector3] = []
		for c: Array in row:
			points.append(Vector3(c[0], _g + float(c[2]), c[1]))
		faces.append(points)
		var n := (points[1] - points[0]).cross(points[2] - points[0]).normalized()
		n = n if n.y > 0.0 else -n
		for i in range(1, points.size() - 1):
			_tri(points[0], points[i], points[i + 1], n, roof.darkened(0.05 * (faces.size() % 3)), none, none, none, -1.0)
	var body: Dictionary = crown["body"]
	var ring := _pts(body["ring"])
	var low := _g + float(body["from"])
	var high := _g + float(body["to"])
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var glazed := i < int(body["glazed"])
		_wall(a, b, low, high, out, Color("#46535f") if glazed else look["wall"])
		if glazed:
			var ribs := maxi(1, roundi(a.distance_to(b) / 1.3))
			for k in ribs:
				var p := a.lerp(b, (k + 0.5) / ribs) + out * 0.1
				_beam(Vector3(p.x, low, p.y), Vector3(p.x, high, p.y), 0.24, look["frame"].darkened(0.3))
	_cap(ring, high, Color(body["roof"]))
	_parapet(ring, high, 0.45, look["wall"])
	for row: Array in body.get("plant", []):   # [x, z, half length, half depth, height, colour]
		_o = Vector2(row[0], row[1])
		_a = (ring[ring.size() - 4] - ring[ring.size() - 5]).normalized()
		_b = Vector2(-_a.y, _a.x)
		_lbox(0.0, 0.0, row[2], row[3], high - 0.1, high + float(row[4]), Color(row[5]))
	for row: Array in crown["lights"]:
		var f: Array = faces[int(row[0])]
		var foot := (f[0] as Vector3).lerp(f[1], float(row[1]))
		var head := (f[3] as Vector3).lerp(f[2], float(row[1]))
		var u: Vector3 = ((f[1] as Vector3) - f[0]).normalized() * float(row[3])
		var v := (head - foot).normalized() * float(row[4])
		var n: Vector3 = u.cross(v).normalized()
		n = n if n.y > 0.0 else -n
		var at: Vector3 = foot.lerp(head, float(row[2])) + n * 0.09
		_quad(at - u - v, at + u - v, at + u + v, at - u + v, n, Color("#8fa3b4"))


func _mf_part(poly: PackedVector2Array, g: float, y0: float, top: float, look: Dictionary, roof := {}) -> void:
	for row: Dictionary in look.get("volume_looks", []):
		var at: Array = row["at"]
		if Geometry2D.is_point_in_polygon(Vector2(at[0], at[1]), poly):
			look = look.merged({
				"roof": Color(row["roof"]) if row.has("roof") else look["roof"],
				"floor": float(row.get("floor", look["floor"])),
			}, true)
			break
	for spec: Dictionary in look.get("roof_parts", []):
		var at: Array = spec["at"]
		if Geometry2D.is_point_in_polygon(Vector2(at[0], at[1]), poly):
			look = look.merged({"roof": Color(spec["color"]), "attic": spec["attic"]}, true)
			break
	var tiers := _mf_tiers(poly, top - g, look)
	if tiers.is_empty():
		super._mf_part(poly, g, y0, top, look, roof)
		return
	var equipment: Array = look.get("rooftop", [])
	var planters := equipment.filter(func(r): return r[0] == "planter")
	var upper_attic: bool = (look.get("attic", {}) as Dictionary).get("on_setback", false)
	var base_look := look.merged({"roof_shape": "flat", "chimneys": [], "rooftop": _fp_terrace_planters(planters, tiers[0][0])}, true)
	if upper_attic:
		base_look["attic"] = {}
	super._mf_part(poly, g, y0, g + float(tiers[0][1]), base_look)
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
			_fp_upper(w, low, high, look, glass, tier[3] == "arched")
		if i + 1 < tiers.size():
			kit_terrace_rail(ring, high, 0.85, look["accent"], look["frame"])
			_fp_rooftop(ring, ring, high, 0.0, {"rooftop": _fp_terrace_planters(planters, tiers[i + 1][0])})
		elif upper_attic:
			var sloped: Array[bool] = []
			sloped.resize(ring.size())
			sloped.fill(false)
			_mf_part_top(ring, sloped, g, low, high, look, {}, false)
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
	var profile := _fp_profile(look, width, top - g)
	_fp_face_auto = _fp_auto and not bridged and _fp_dressed(width, look, style, profile)
	_fp_shift = 0.0
	if profile.is_empty() and style not in ["full", "windows"] and not look.has("yard"):
		return false
	if profile.has("wall"):
		look = look.merged({"wall": Color(profile["wall"])}, true)
	if profile.has("floor"):
		look = look.merged({"floor": float(profile["floor"])}, true)
	if profile.has("ground"):
		look = look.merged({"ground": float(profile["ground"])}, true)
	if profile.has("rail"):
		look = look.merged({"rail": Rail[profile["rail"]]}, true)
	if look.has("night"):
		kit_night(look["night"], top - g)
	var wall: Color = look["wall"]
	_mode = M_STONE
	var bottom := foot if bridged else foot - 0.4
	var ground := float(profile.get("ground", look["ground"]))
	var nominal := foot + 0.3 if bridged else g + maxf(0.6, ground)
	var first := nominal if bridged or is_nan(_fp_first) else _fp_first
	_fp_shift = first - nominal
	var trim_g := g + _fp_shift
	if profile.has("firewall"):
		_fp_firewall(width, bottom, top, profile["firewall"])
		# stair_light: [face fraction, half width, drop below eave, height]
		if profile.has("stair_light"):
			var light: Array = profile["stair_light"]
			kit_casement(width * float(light[0]), top - float(light[2]), float(light[3]),
					float(light[1]), look["frame"], PAL_GLASS_DARK, Bars.CROSS, false)
		return true
	var end := _w(width, 0)
	if look.has("curtain_wall"):
		# The closed shell carries the kit's white mullions, vision panes and spandrels in one surface.
		var curtain: Array = look["curtain_wall"]
		_wall(_o, end, bottom, top, _b, wall)
		var curtain_top := top - float(curtain[2])
		var curtain_start := foot + _fp_shift + float(curtain[1])
		var displays: Array[int] = []
		kit_curtain(0.16, width - 0.16, curtain_start, curtain_top, float(curtain[0]), float(look["floor"]),
				Color(curtain[3]), Color(curtain[4]), look["frame"], displays, _fp_sill_sampler(_fp_face_auto, first))
		if curtain.size() > 5 and (not _fp_on_grade() or curtain_top > curtain_start):
			# Broad pale uprights: a sixth number is their width.
			kit_face(0.08)
			var bays := maxi(1, roundi((width - 0.32) / float(curtain[0])))
			kit_lesenes(0.16, width - 0.16, curtain_start, curtain_top, bays + 1,
					look["frame"], float(curtain[5]))
			kit_face(0.0)
		return true
	if profile.has("yard") or (profile.is_empty() and look.has("yard")):
		_wall(_o, end, bottom, top, _b, wall)
		var yard: Array = profile.get("yard", [])
		if not yard.is_empty():
			_fp_yard(width * float(yard[0]), width * float(yard[1]), first, top, look, str(yard[2]) if yard.size() > 2 else "",
					profile.get("stair_glass", []))
		_fp_panels(profile.get("panels", []), width, foot + _fp_shift, top)
		return true
	var upper := trim_g + float(look.get("upper_glass", INF))
	if style not in ["", "blank"] and top > upper + 1.0:
		_wall(_o, end, bottom, upper, _b, look["frame"])
		_wall(_o, end, upper, top, _b, wall)
		var ribs := maxi(1, roundi(width / 0.64))
		var pitch := width / ribs
		for i in ribs:
			var u := (i + 0.5) * pitch
			_kbox(u - pitch * 0.39, u + pitch * 0.39, -0.02, 0.16, upper + 0.16, top - 0.16, wall.darkened(0.22 + 0.035 * (i % 3)))
		return true
	var stepped := (profile.has("openings") or profile.has("ground_row")) and not bridged
	if width < 2.6 and not profile.has("rhythm") and not profile.has("axes") and not stepped:
		return false
	var floor_h := float(look["floor"])
	var floors := maxi(0, floori((top - first - 0.2) / floor_h))
	if _fp_on_grade():
		first = minf(first, top)
	if _fp_face_auto:
		_fp_storey_record(first, floors, top)
	var base: Color = look.get("base", [wall])[0]
	var gate := [] if bridged else _fp_gate(width, look, profile)
	var rhythm: Array = profile.get("rhythm", _mf_units(width - 0.8, float(look["unit_w"]), look["unit"]))
	var cols := kit_rhythm(0.4, width - 0.4, rhythm)
	if profile.has("axes"):
		cols.clear()
		for at: float in profile["axes"]:
			cols.append(width * at)
	if profile.has("openings") and stepped:
		_fp_ground_openings(width, bottom, minf(first, top), profile, look, Color(profile.get("base_color", base)))
	elif stepped:
		_fp_ground_row(width, bottom, g, minf(first, top), profile["ground_row"], base)
	elif profile.has("shops") and not bridged and ground > 2.0:
		var shops: Dictionary = profile["shops"]
		var span: Array = shops.get("span", [0.0, 1.0])
		var start := width * float(span[0])
		var finish := width * float(span[1])
		_fp_shops(start, finish, bottom, g, first, base, shops, look, top)
		_wall(_o, _w(start, 0), bottom, first, _b, base)
		_wall(_w(finish, 0), _w(width, 0), bottom, first, _b, base)
		for u: float in cols:
			var space := start - u if u < start else u - finish
			if space > 0.25:
				_fp_glaze_bay(u, g, first - g if _fp_on_grade() else ground, minf(space - 0.1, 0.85), 0, 1, look, {}, first if _fp_face_auto else NAN)
	elif profile.get("solid_base", false):
		_wall(_o, end, bottom, minf(first, top), _b, base)
	else:
		_wall(_o, end, bottom, minf(first, top), _b, base)
		if ground > 2.0 and width > 8.0 and not profile.has("panels"):
			# Put the glass ahead of the grooves so they stop at the piers.
			if profile.has("grooves"):
				kit_face(0.03)
			if profile.get("retail", false):
				kit_night("retail")
			var mid := width * 0.5
			if gate.is_empty():
				_fp_shop_band(0.38, width - 0.38, g + 0.6, first - 0.65, 4.25, first)
			else:
				_fp_shop_band(0.38, mid - float(gate[0]) - 0.6, g + 0.6, first - 0.65, 4.25, first)
				_fp_shop_band(mid + float(gate[0]) + 0.6, width - 0.38, g + 0.6, first - 0.65, 4.25, first)
			if profile.get("retail", false):
				kit_night(str(profile.get("night", look.get("night", "flats_warm"))), top - g)
			kit_face(0.0)
	# Curtain wall [divisions, fin projection, glass colour, fin half width, sill?, head gap?].
	if profile.has("curtain"):
		var curtain: Array = profile["curtain"]
		var divisions := int(curtain[0])
		var proud := float(curtain[1])
		var half := float(curtain[3])
		var margins: Array = curtain.slice(4) if curtain.size() > 5 else [0.32, 0.27]
		_wall(_o, end, first, top, _b, wall)
		for k in floors:
			var y := first + k * floor_h
			var sill := y + float(margins[0])
			var head := y + floor_h - float(margins[1])
			if _fp_face_auto and ground <= 2.0 and k == 0:
				sill = _fp_grade_sill(Vector2(0.15, width - 0.15), sill, head, first)
			_kquad(0.15, width - 0.15, sill, head, 0.025, Color(curtain[2]), M_GLASS)
			if proud == 0.0:
				for i in range(1, divisions):
					var u := width * i / divisions
					_kquad(u - half, u + half, y + margins[0], y + floor_h - margins[1], 0.06, look["frame"])
		for k in range(1, divisions if proud > 0.0 else 1):
			var u := width * k / divisions
			_kbox(u - half, u + half, -0.04, proud, first + 0.04, top - 0.08, look["frame"])
		return true
	var lowest_row := _fp_face_auto and ground <= 2.0
	var ground_sill := _fp_sill_sampler(lowest_row, first)
	var grooves: Array = profile.get("grooves", [])
	var banded_base := grooves.size() > 2 and bool(grooves[2])
	kit_flat(float(look["unit_w"]) * 0.67)
	var prior_night := [_night, _night_top, _night_use]
	if profile.has("night"):
		kit_night(str(profile["night"]), top - g)
	var panel_stacks: Array = profile.get("panel_loggias", [])
	var stair: Array = profile.get("stair", [])
	if floors > 0 and (not panel_stacks.is_empty() or not stair.is_empty()):
		kit_face(float(profile.get("relief", 0.0)))
		for row: Dictionary in panel_stacks:
			var span := _fp_span(width, row)
			kit_panel_loggia_stack(span.x, span.y, first, floors, floor_h, float(row["depth"]),
					wall, look["frame"], Color(row.get("color", look["accent"])), ground_sill)
		if not stair.is_empty():
			kit_stair_strip(width * float(stair[0]), first + 0.28, first + floors * floor_h - 0.32,
					float(stair[1]), look["frame"], PAL_GLASS_STEEL, floor_h, true, ground_sill)
		kit_face(0.0)
	if profile.get("ground_window", false) and not stepped:
		kit_face(0.05 if banded_base else 0.0)
		_fp_glaze_bay(width * 0.5, g, first - g if _fp_on_grade() else ground, width * 0.5 - 0.15, 0, 1, look, {}, first if _fp_face_auto else NAN)
		kit_face(0.0)
	for k in floors:
		_fp_storey(width, first + k * floor_h, floor_h, top, k, floors, cols, look, profile, lowest_row)
	if profile.has("stairs") and floors > 0:
		kit_face(float(profile.get("relief", 0.0)) + 0.03)
		for bay: Array in profile["stairs"]:
			kit_stair_strip(width * float(bay[0]), first + 0.3, first + floors * floor_h - 0.28,
					float(bay[1]) * 0.5, look["accent"], PAL_GLASS_STEEL, floor_h, true, ground_sill)
		kit_face(0.0)
	if profile.has("night"):
		_night = prior_night[0]
		_night_top = prior_night[1]
		_night_use = prior_night[2]
	if floors > 0:
		for bay: Array in profile.get("stair_strips", []):
			kit_stair_strip(width * float(bay[0]), first + 0.48, first + floors * floor_h - 0.35,
					float(bay[1]), look["accent"], PAL_GLASS_STEEL, floor_h, true, ground_sill)
	_wall(_o, end, minf(first + floors * floor_h, top), top, _b, wall)
	if profile.has("folds"):
		_fp_folds(width, first, floor_h, floors, profile["folds"])
	if not grooves.is_empty() and not bridged:
		var limit := top if banded_base else minf(first, top)
		kit_bands(0.05, width - 0.05, trim_g, minf(trim_g + float(grooves[1]), limit), float(grooves[0]), base)
	var trim_look := look
	if stepped and look.has("base"):
		trim_look = look.duplicate()
		trim_look.erase("base")
	_mf_trimmings(width, trim_g, top, trim_look, bridged)
	if profile.has("cornice_brackets") and look.has("cornice"):
		var cornice: Array = look["cornice"]
		var pitch := maxf(0.35, float(profile["cornice_brackets"]))
		var count := maxi(1, roundi((width - 0.5) / pitch))
		var head := top - float(cornice[1]) - 0.06
		for u: float in _spread(0.25, width - 0.25, count):
			kit_proud_block(u - 0.13, u + 0.13, float(cornice[0]) * 0.72, head - 0.41, head, cornice[2], -1)
	if not gate.is_empty():
		if profile.has("gate"):
			kit_face(0.18)
		var mid := width * 0.5
		var arch := _fp_gateway(mid, g, trim_g + float(gate[1]), float(gate[0]), bottom, first, top)
		kit_gateway(mid, arch[0], arch[1] - arch[0] if _fp_on_grade() else float(gate[1]),
				float(gate[0]), wall.darkened(0.12))
		kit_face(0.0)
	if profile.has("rustication"):
		var courses: Array = profile["rustication"]
		var step := float(courses[0])
		var gate_top := trim_g if gate.is_empty() else trim_g + float(gate[1]) + float(gate[0]) + 0.3
		for row in floori(float(courses[1]) / step):
			var y := trim_g + (row + 1) * step
			if _fp_on_grade() and y + 0.045 > top:
				break
			var color := Color(courses[2])
			if y < gate_top:
				var middle := width * 0.5
				var half := float(gate[0]) + 0.34
				_kquad(0.04, middle - half, y, y + 0.045, 0.034, color)
				_kquad(middle + half, width - 0.04, y, y + 0.045, 0.034, color)
			else:
				_kquad(0.04, width - 0.04, y, y + 0.045, 0.034, color)
	if profile.has("pilasters"):
		var piers: Dictionary = profile["pilasters"]
		for at: float in piers["at"]:
			kit_pilaster(width * at, trim_g + float(piers["base"]) - 0.12, minf(top - 0.12, trim_g + float(piers["top"]) + 0.08),
					Color(piers["color"]), piers["width"], piers["depth"])
		kit_face(0.0)
	if profile.has("gable"):
		var gables: Variant = profile["gable"]
		for crown: Dictionary in gables if gables is Array else [gables]:
			_fp_gable(width, top, crown, look)
	for gable: Dictionary in profile.get("gables", []):
		_fp_gable(width, top, gable, look)
	if profile.has("columns"):
		var order: Dictionary = profile["columns"]
		var reach: Array = order["span"]
		kit_order(width * float(reach[0]), width * float(reach[1]), int(order["count"]), first + 0.16,
				top - float(order.get("drop", 0.47)), Color(order.get("color", look.get("trim", look["wall"]))),
				float(order.get("radius", 0.32)), float(order.get("depth", 0.18)), order.get("round", false))
	if profile.has("pediment"):
		var crown: Dictionary = profile["pediment"]
		var across := _fp_span(width, crown)
		var mid := (across.x + across.y) * 0.5
		var sill := top - 0.18
		var rise := float(crown["rise"])
		var run := float(crown["run"])
		var face := float(crown.get("depth", 0.24))
		var rim := Color(crown.get("rim", look.get("trim", look["wall"])))
		kit_face(face - run)
		kit_pediment(mid, (across.y - across.x) * 0.5, sill, rise, rim, look["roof"], run, look["wall"], 0.30)
		kit_face(0.0)
		kit_ledge(across.x - 0.1, across.y + 0.1, sill - 0.19, 0.19, rim, face + 0.07)
		kit_oculus(mid, sill + rise * 0.49, float(crown.get("oculus", 0.29)), rim, face + 0.061)
	if profile.has("duct"):
		_lbox(width * float(profile["duct"]), 0.21, 0.4, 0.37, first + 0.5, top + 0.94, Color("#aebac4"))
	_fp_panels(profile.get("panels", []), width, foot + _fp_shift, top)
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


func _fp_yard(start: float, end: float, first: float, top: float, look: Dictionary, glazing := "", stairs := []) -> void:
	var cols := maxi(1, roundi((end - start) / 2.95))
	var floor_h := float(look["floor"])
	var lit := look.has("night")
	if lit:
		kit_flat(float(look["unit_w"]) * 0.67)
	for level in maxi(0, floori((top - first - 2.41) / floor_h) + 1):
		var y := first + 0.66 + level * floor_h
		for i in cols:
			var u := lerpf(start, end, (i + 0.5) / cols)
			if stairs.any(func(s): return absf(u - lerpf(start, end, float(s))) < 1.7):
				continue
			if glazing == "sash":
				kit_casement(u, y, 1.48, 0.46, look["frame"], PAL_GLASS_DARK, Bars.CROSS, true)
				continue
			if glazing == "bare":
				kit_panes([u], [y], 0.84, 1.32, PAL_GLASS_DARK)
				continue
			_kquad(u - 0.45, u + 0.45, y, y + 1.32, 0.035, look["frame"])
			_kquad(u - 0.38, u + 0.38, y + 0.07, y + 1.25, 0.07, PAL_GLASS_DARK, _lit_flat(u, y) if lit else M_GLASS)
	for at: float in stairs:
		var u := lerpf(start, end, at)
		var y0 := first + 0.35
		var y1 := top - 0.53
		var rows := maxi(1, roundi((y1 - y0) / 0.69))
		_kquad(u - 0.95, u + 0.95, y0, y1, 0.055, look["frame"])
		for r in rows:
			for c in 3:
				var left := u - 0.9 + c * 0.6
				_kquad(left + 0.035, left + 0.56, lerpf(y0, y1, float(r) / rows) + 0.045,
						lerpf(y0, y1, float(r + 1) / rows) - 0.045, 0.11, Color("#46565d"), M_GLASS)


func _fp_storey(width: float, y: float, h: float, top: float, floor_i: int, floors: int, cols: Array,
		look: Dictionary, profile: Dictionary, ground_row: bool) -> void:
	var wall: Color = look["wall"]
	if look.has("base") and y + h * 0.5 < _g + _fp_shift + float(look["base"][1]):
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
	for row: Dictionary in profile.get("panel_loggias", []):
		runs.append([_fp_span(width, row), {}])
	if profile.has("band"):
		var band: Array = profile["band"]
		runs.append([Vector2(width * float(band[0]), width * float(band[1])), {"depth": band[2], "ribbon": true}])
	runs.sort_custom(func(a, b): return a[0].x < b[0].x)
	var left := 0.0
	var ground_sill := _fp_sill_sampler(ground_row and floor_i == 0, y)
	for run: Array in runs:
		var span: Vector2 = run[0]
		if span.x < left:
			continue
		_wall(_w(left, v), _w(span.x, v), y, y + h, _b, wall)
		_fp_recess(span, y, h, v, run[1], look, ground_sill)
		left = span.y
	_wall(_w(left, v), _w(width, v), y, y + h, _b, wall)
	if v > 0.0:
		_mf_low_rail(0.0, width, y - _fp_shift, y + h - _fp_shift, v)
		_wall(_w(0, 0), _w(0, v), y, y + h, -_a, wall)
		_wall(_w(width, v), _w(width, 0), y, y + h, _a, wall)
		if floor_i == 0:
			_fp_deck(0, width, 0.0, v, y, wall, Vector3.DOWN)
		if floor_i == floors - 1:
			_fp_deck(0, width, 0.0, v, y + h, wall, Vector3.UP)
	var course := float(profile.get("course_depth", 0.0))
	if course > 0.0:
		kit_ledge(0.0, width, y + 0.18, 0.18, look.get("course", wall.lightened(0.12)), v + course)
	var strip: Array = profile.get("strip", [])
	if not strip.is_empty():
		kit_face(v)
		_fp_ribbon(width, strip, y + 0.85, float(strip[2]), float(strip[3]), look["frame"], y, ground_row and floor_i == 0)
	var shallow: Array[Vector2] = []
	for stack: Dictionary in profile.get("stacks", []):
		if stack.get("recess", false) and _fp_interval(stack, floor_i, floors):
			shallow.append(_fp_span(width, stack))
	var grooves: Array = profile.get("grooves", [])
	var bands := grooves.size() > 2 and bool(grooves[2]) and y < _g + _fp_shift + float(grooves[1])
	var window_half := float((look.get("win", [0.8]) as Array)[0])
	for i in cols.size():
		if profile.get("blind_axes", []).has(float(i)):
			continue
		var u := float(cols[i])
		var stair: Array = profile.get("stair", [])
		if not stair.is_empty() and absf(u - width * float(stair[0])) < float(stair[1]) + maxf(0.7, window_half + 0.18) \
				or not strip.is_empty() or (profile.get("stair_strips", []) as Array).any(
				func(row: Array) -> bool: return absf(u - width * float(row[0])) < float(row[1]) + 0.92):
			continue
		if runs.any(func(run): return u >= run[0].x - 0.65 and u <= run[0].y + 0.65):
			continue
		if shallow.any(func(span: Vector2) -> bool: return u >= span.x - 0.95 and u <= span.y + 0.95):
			continue
		if floor_i == 0 and look.has("gate") and absf(u - width * 0.5) < float(look["gate"][0]) + 0.75:
			continue
		var face := v + (0.09 if panel else (0.05 if bands else 0.0))
		var bowed := false
		for bay: Dictionary in profile.get("bays", []):
			var span := _fp_span(width, bay)
			if u > span.x + 0.3 and u < span.y - 0.3 and _fp_interval(bay, floor_i, floors):
				face = v + float(bay["depth"])
				bowed = bool(bay.get("bowed", false))
		if profile.has("rustication"):
			face += 0.04
		if bowed:
			continue
		kit_face(face)
		var space := minf(u, width - u) - 0.15
		for neighbor in [i - 1, i + 1]:
			if neighbor >= 0 and neighbor < cols.size():
				space = minf(space, absf(u - float(cols[neighbor])) * 0.5)
		_fp_glaze_bay(u, y, h, space, floor_i, floors, look, profile, y if ground_row and floor_i == 0 else NAN)
	kit_face(v)
	if profile.has("ribbon"):
		var ribbon: Array = profile["ribbon"]
		var window: Array = look["win"]
		kit_face(v + 0.03)
		kit_ribbon(width * float(ribbon[0]), width * float(ribbon[1]), y + float(window[2]),
				float(window[1]), float(ribbon[2]), look["frame"])
		kit_face(v)
	for bay: Dictionary in profile.get("bays", []):
		_fp_bay(width, y, h, top, floor_i, floors, bay, wall, look, ground_sill)
	for stack: Dictionary in profile.get("stacks", []):
		var span := _fp_span(width, stack)
		if span.y - span.x < 0.65 or not _fp_interval(stack, floor_i, floors):
			continue
		var col := Color(stack.get("color", look["accent"]))
		if stack.get("recess", false):
			kit_loggia((span.x + span.y) * 0.5, y + 0.15, h - 0.36, (span.y - span.x) * 0.5,
					look["rail"], col, wall, PAL_GLASS_DARK, 0.42, true, ground_sill)
			continue
		var depth := float(stack.get("depth", 1.05))
		var slab := Color(stack.get("slab", wall.darkened(0.12)))
		if stack.get("stone", false):
			kit_balcony((span.x + span.y) * 0.5, y + 0.15, (span.y - span.x) * 0.5, Balcony.STONE, col, slab, depth)
		elif stack.get("curved", false):
			kit_curved_balcony_run((span.x + span.y) * 0.5, y + 0.15, (span.y - span.x) * 0.5, depth, col, slab)
		else:
			kit_balcony_run(span.x, span.y, y + 0.15, look["rail"], col, slab, depth)
		_mf_low_rail(span.x, span.y, y - 0.03 - _fp_shift, y + 1.15 - _fp_shift, depth)
	kit_face(0.0)


func _fp_ribbon(width: float, spec: Array, sill: float, h: float, pitch: float, frame: Color, first: float, ground_row: bool) -> void:
	var u0 := width * float(spec[0])
	var u1 := width * float(spec[1])
	if ground_row and u1 - u0 >= 0.6:
		var head := sill + h
		if _fp_on_grade():
			var samples := _fp_pavement(Vector2(u0, u1), maxi(2, ceili((u1 - u0) / 0.5)))
			sill = maxf(sill, float(samples.max()) + FP_PAVEMENT_CLEAR)
			h = head - sill
		if h <= 0.05:
			return
		var n := maxi(1, roundi((u1 - u0) / maxf(pitch, 0.5)))
		var bay := (u1 - u0) / n
		for i in n:
			var span := Vector2(u0 + i * bay + 0.04, u0 + (i + 1) * bay - 0.04)
			var samples := _fp_pavement(span)
			_fp_record(span, "window", samples, samples.max(), sill, head, head, first)
	kit_ribbon(u0, u1, sill, h, pitch, frame)


func _fp_span(width: float, row: Dictionary) -> Vector2:
	var half := minf(width * 0.5 - 0.12, float(row.get("width", width * float(row.get("share", 1.0)))) * 0.5)
	var u := clampf(width * float(row["at"]), half + 0.08, width - half - 0.08)
	return Vector2(u - half, u + half)


func _fp_glaze_bay(u: float, y: float, h: float, space: float, k: int, floors: int, look: Dictionary, p: Dictionary, ground_first := NAN) -> void:
	for stack: Dictionary in p.get("stacks", []):
		if stack.get("french", false) and _fp_interval(stack, k, floors) and is_equal_approx(u, _front_w * float(stack["at"])):
			var half := minf(space - 0.1, 0.71)
			var sill := y + 0.16
			var tall := minf(h - 0.42, 2.44)
			if not is_nan(ground_first) and half > 0.0 and tall > 0.0:
				var adjusted := _fp_grade_sill(Vector2(u - half, u + half), sill, sill + tall, ground_first)
				tall -= adjusted - sill
				sill = adjusted
			if tall > 0.0:
				kit_casement(u, sill, tall, half, look["frame"], PAL_GLASS_DARK, Bars.MULLION, false)
			return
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
	var nominal := float(win[2])
	var height := minf(h - nominal - 0.44, float(win[1]) * (1.12 if k == 0 else (0.82 if k == floors - 1 and alt.is_empty() else 1.0)))
	var trim: Color = look.get("trim", look["wall"])
	for j in count:
		var x := u + (j - (count - 1) * 0.5) * (2.0 * half + gap)
		var sill := nominal
		var tall := height
		if not is_nan(ground_first) and height > 0.0:
			var absolute := _fp_grade_sill(Vector2(x - half, x + half), y + nominal, y + nominal + height, ground_first)
			if absolute > y + nominal:
				sill = absolute - y
				tall -= sill - nominal
				if tall <= (half if arched else 0.05):
					continue
		if arched:
			kit_tenement_window(x, y + sill, tall - half, half, look["frame"], trim, Head.ARCH_HOOD, PAL_GLASS_DARK, look["bars"])
		elif p.get("panes", false):
			kit_panes([x], [y + sill], half * 2.0, tall, PAL_GLASS_DARK, 0.06)
		elif p.get("lean", false):
			var bottom := y + sill
			var head := bottom + tall
			_kquad(x - half - 0.09, x + half + 0.09, bottom - 0.09, head + 0.09, _face + 0.038, look["frame"])
			_kquad(x - half, x + half, bottom, head, _face + 0.068, PAL_GLASS_DARK, _lit_flat(x, bottom))
			if p.get("mullion", look["bars"] == Bars.MULLION):
				_kquad(x - 0.033, x + 0.033, bottom, head, _face + 0.095, look["frame"])
		elif p.get("plain", false):
			_kquad(x - half - 0.08, x + half + 0.08, y + sill - 0.08, y + sill + tall + 0.08, _face + 0.035, look["frame"])
			_kquad(x - half, x + half, y + sill, y + sill + tall, _face + 0.07, Color(p.get("glass", PAL_GLASS_DARK)), M_GLASS)
		elif p.has("dress"):
			var foot := y + sill
			var head := foot + tall
			var proud := float(p["dress"])
			kit_casement(x, foot, tall, half, look["frame"], PAL_GLASS_DARK, look["bars"], false)
			for side: float in [-1.0, 1.0]:
				var jamb := x + side * (half + 0.12)
				_kbox(jamb - 0.10, jamb + 0.10, _face - 0.04, _face + proud, foot - 0.06, head + 0.08, trim)
			kit_ledge(x - half - 0.28, x + half + 0.28, foot - 0.21, 0.15, trim, proud + 0.09)
			kit_ledge(x - half - 0.22, x + half + 0.22, head + 0.08, 0.11, trim, proud)
			var hood: Dictionary = p.get("hoods", {})
			var tri := _fp_floor(hood.get("triangular", p.get("pediments", [])), k, floors)
			if tri or _fp_floor(hood.get("straight", []), k, floors):
				var cap := minf(half + 0.37, space - 0.04)
				kit_ledge(x - cap, x + cap, head + 0.19, 0.16, trim, proud + 0.21)
				if tri:
					kit_pediment(x, cap, head + 0.35, minf(0.35, cap * 0.44), trim, trim, proud + 0.14)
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


## Staggered, folded metal panels on a glazed street front.
func _fp_folds(width: float, first: float, floor_h: float, floors: int, spec: Array) -> void:
	var count := int(spec[0])
	var pitch := width / count
	for floor_i in floors:
		var y := first + floor_i * floor_h
		for column in range(floor_i % 2, count, 2):
			var u := (column + 0.5) * pitch
			var a := _fp_point(u - pitch * 0.43, 0.18, y + floor_h * 0.10)
			var b := _fp_point(u + pitch * 0.42, 0.18, y + floor_h * 0.32)
			var c := _fp_point(u + pitch * 0.32, 0.22, y + floor_h * 0.94)
			var d := _fp_point(u - pitch * 0.37, 0.22, y + floor_h * 0.74)
			var seam := _fp_point(u, 0.56, y + floor_h * 0.51)
			var corners := [a, b, c, d]
			var outward := Vector3(_b.x, 0, _b.y)
			for i in corners.size():
				var from: Vector3 = corners[i]
				var to: Vector3 = corners[(i + 1) % corners.size()]
				var normal := (to - from).cross(seam - from).normalized()
				var paint := Color(spec[1 if i < 2 else 2])
				_tri(from, to, seam, normal if normal.dot(outward) > 0 else -normal, paint,
						Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, y + floor_h - _g, false)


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


func _fp_recess(span: Vector2, y: float, h: float, v: float, row: Dictionary, look: Dictionary, ground_sill: Callable) -> void:
	if row.is_empty():
		return  # The full-height panel column already fills this opening.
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
	var french := int(row.get("french", 0))
	if row.get("ribbon", false) or french > 0:
		var glass_sill := low
		if french == 0 and ground_sill.is_valid():
			glass_sill = float(ground_sill.call(span, low, high))
			_wall(_w(u0, back), _w(u1, back), low, glass_sill, _b, wall.darkened(0.25))
		_wall(_w(u0, back), _w(u1, back), glass_sill, high, _b, wall.darkened(0.25) if french > 0 else PAL_GLASS_DARK)
		_wall(_w(u0, back), _w(u0, v), low, high, _a, wall)
		_wall(_w(u1, v), _w(u1, back), low, high, -_a, wall)
		if french > 0:
			var pitch := (u1 - u0) / french
			kit_face(back)
			for i in french:
				var u := u0 + (i + 0.5) * pitch
				var sill := low + 0.08
				var height := minf(2.36, high - low - 0.23)
				if ground_sill.is_valid():
					var adjusted := float(ground_sill.call(Vector2(u - pitch * 0.39, u + pitch * 0.39), sill, sill + height))
					height -= adjusted - sill
					sill = adjusted
				kit_casement(u, sill, height, pitch * 0.39, look["frame"], PAL_GLASS_DARK, Bars.MULLION, false)
			_picket_panel(_w(u0, v - 0.04), _w(u1, v - 0.04), _b, low, low + 1.02, Color(row.get("color", look["accent"])))
			kit_face(0.0)
			return
		var pairs := maxi(1, roundi((u1 - u0) / 3.1))
		for k in pairs * 2 - 1:
			var u := lerpf(u0, u1, float(k + 1) / (pairs * 2))
			var half := 0.19 if k % 2 else 0.035
			_kbox(u - half, u + half, back - 0.025, v - 0.045, low + 0.012, high - 0.012, look["accent"] if k % 2 else look["frame"])
	else:
		kit_deep_loggia(u0, u1, low, high, v, back, wall.darkened(0.48), look["frame"], PAL_GLASS_DARK, _lit_flat((u0 + u1) * 0.5, y), ground_sill)
		var front := Color(row["color"]) if row.has("color") else look["accent"] as Color
		var rail_top := low + float(row.get("parapet", 0.78))
		if row.get("flat_panel", false):
			_kquad(u0 + 0.035, u1 - 0.035, low, rail_top, v + 0.03, front)
		else:
			_kbox(u0 + 0.035, u1 - 0.035, v - 0.12, v + 0.03, low, rail_top, front)


## Lit shops and entrances sit on the high point of their own pavement span. The upper wall
## still starts at the single first-floor datum, and each reveal has a solid back.
func _fp_ground_openings(width: float, bottom: float, first: float, profile: Dictionary, look: Dictionary, base: Color) -> void:
	var openings: Array[Dictionary] = []
	var cuts: Array[float] = [0.0, width]
	var default_frame := Color(profile.get("opening_frame", look["frame"]))
	for row: Dictionary in profile["openings"]:
		var u := width * float(row["at"])
		var half := float(row["half"])
		var span := Vector2(u - half, u + half)
		var samples := _fp_pavement(span)
		var threshold: float = samples.max()
		var kind: String = row["kind"]
		var sill := threshold + float(row["sill"])
		var head := first - float(row["head"])
		if kind == "vent":
			head = minf(first - 0.08, threshold + float(row["head"]))
		elif kind == "door":
			head = minf(first - 0.08, maxf(head, sill + OPENING_DOOR_CLEARANCE + OPENING_DOOR_FRAME))
		if span.x < 0.03 or span.y > width - 0.03 or half < 0.10 or head - sill < 0.10 or head >= first:
			continue  # The guard accounts for every data row, including any that cannot fit.
		var frame := Color(row.get("frame", default_frame))
		var clear_head := kit_recessed_opening(span, sill, head, base, frame, row)
		if kind in ["door", "shop"]:
			_fp_threshold_step(span, bottom, threshold, samples.min())
		_fp_opening_signs(row, span, sill, head, first)
		var record := {"site": _r2["site"], "u": span, "kind": kind, "threshold": threshold, "sill": sill, "head": head,
				"clear_head": clear_head, "first": first, "face": PackedVector2Array([_o, _w(width, 0.0)]),
				"samples": samples}
		openings.append(record)
		fp_openings.append(record)
		if not cuts.has(span.x):
			cuts.append(span.x)
		if not cuts.has(span.y):
			cuts.append(span.y)
	cuts.sort()
	openings.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["sill"] < b["sill"])
	var plinth: Array = profile.get("plinth", [])
	for i in range(1, cuts.size()):
		var span := Vector2(cuts[i - 1], cuts[i])
		var y := bottom
		var course: float = bottom if plinth.is_empty() else float(_fp_pavement(span).max()) + float(plinth[0])
		var pale := base if plinth.is_empty() else Color(plinth[1])
		for opening: Dictionary in openings:
			var cut: Vector2 = opening["u"]
			if cut.x <= span.x and cut.y >= span.y:
				_fp_ground_infill(span, y, opening["sill"], course, base, pale)
				y = maxf(y, opening["head"])
		_fp_ground_infill(span, y, first, course, base, pale)


func _fp_pavement(span: Vector2, intervals := 2) -> Array[float]:
	var samples: Array[float] = []
	for i in intervals + 1:
		var u := (span.x + span.y) * 0.5 if intervals == 2 and i == 1 else lerpf(span.x, span.y, float(i) / intervals)
		var p := _w(u, 0.5)
		samples.append(map.terrain_height(p.x, p.y))
	return samples


## The pilot's opening record, with the finished glass or clear portal span for generated units.
func _fp_record(span: Vector2, kind: String, samples: Array[float], threshold: float, sill: float,
		head: float, clear_head: float, first: float) -> void:
	fp_openings.append({"site": _r2["site"], "u": span, "kind": kind, "threshold": threshold, "sill": sill,
			"head": head, "clear_head": clear_head, "first": first, "face": PackedVector2Array([_o, _w(_front_w, 0.0)]),
			"samples": samples, "auto": true})


func _fp_sill_sampler(ground_row: bool, first: float) -> Callable:
	return _fp_grade_sill.bind(first) if ground_row else Callable()


func _fp_grade_sill(span: Vector2, nominal: float, head: float, first: float) -> float:
	var samples := _fp_pavement(span)
	var pavement: float = samples.max()
	var sill := maxf(nominal, pavement + FP_PAVEMENT_CLEAR) if _fp_on_grade() else nominal
	if head > sill:
		_fp_record(span, "window", samples, pavement, sill, head, head, first)
	return sill


func _fp_band_sill(span: Vector2, nominal: float, head: float, first: float) -> float:
	var samples := _fp_pavement(span)
	var pavement: float = samples.max()
	var sill := maxf(nominal, pavement) if _fp_on_grade() else nominal
	_fp_record(span, "shop", samples, pavement, sill, head, head, first)
	return sill


func _fp_shop_band(u0: float, u1: float, sill: float, head: float, step: float, first: float, late := -1.0) -> void:
	var grade := _fp_band_sill.bind(first) if _fp_face_auto else Callable()
	kit_shop_band(u0, u1, sill, head, step, PAL_GLASS_STEEL, late, grade)


## Keep the spring level with its trim and let the feet reach their own pavement.
func _fp_gateway(mid: float, g: float, spring: float, half: float, bottom: float, first: float,
		top: float, arched := true) -> Array[float]:
	var threshold := g
	# A walker passes under the middle half of an arch, which stands this far over its springing.
	var crown := half * 0.866 if arched else 0.0
	if _fp_face_auto:
		var span := Vector2(mid - half, mid + half)
		var samples := _fp_pavement(span)
		if _fp_on_grade():
			threshold = samples.max()
			spring = minf(top - (half + 0.35 if arched else 0.31), maxf(spring, threshold + 2.05 - crown))
			_fp_threshold_step(span, bottom, threshold, samples.min())
		_fp_record(span, "portal", samples, threshold, threshold, spring + (half if arched else 0.0), spring + crown, first)
	return [threshold, spring]


func _fp_ground_infill(span: Vector2, bottom: float, top: float, course: float, base: Color, pale: Color) -> void:
	_wall(_w(span.x, 0), _w(span.y, 0), bottom, minf(top, course), _b, pale)
	_wall(_w(span.x, 0), _w(span.y, 0), maxf(bottom, course), top, _b, base)


## A dark stone tread reaches the pavement sample line. Its skirt runs down into the terrain.
func _fp_threshold_step(span: Vector2, bottom: float, threshold: float, low: float) -> void:
	if threshold - low < 0.005:
		return
	var foot := minf(bottom, low - 0.10)
	var stone := PAL_GREY_STONE   # a dark step read as a hole under the door
	_fp_deck(span.x, span.y, 0.0, 0.5, threshold, stone, Vector3.UP)
	_wall(_w(span.x, 0.5), _w(span.y, 0.5), foot, threshold, _b, stone)
	_wall(_w(span.x, 0), _w(span.x, 0.5), foot, threshold, -_a, stone)
	_wall(_w(span.y, 0.5), _w(span.y, 0), foot, threshold, _a, stone)


func _fp_opening_signs(row: Dictionary, span: Vector2, sill: float, head: float, first: float) -> void:
	var sign: Dictionary = row.get("sign", {})
	var centre := (span.x + span.y) * 0.5
	if not sign.is_empty() and head + 0.25 < first:
		var low := head + 0.05
		var high := minf(low + float(sign.get("tall", 0.38)), first - 0.04)
		var reach := float(sign.get("half", (span.y - span.x) * 0.5))
		_kbox(centre - reach, centre + reach, -0.02, 0.055, low, high, Color(sign["panel"]))
		var label: String = sign["text"]
		var h := minf(high - low - 0.10, (2.0 * reach - 0.10) * 7.0 / maxf(1.0, PixelFont.width(label)))
		kit_face(0.04)
		kit_letters(label, centre, (low + high - h) * 0.5, h, Color(sign["letters"]), M_LAMP)
		kit_face(0.0)
	if row.has("plate"):
		var u := span.x - 0.29
		if row.get("plate_right", false):
			u = span.y + 0.29
		var y := minf(head - 0.32, sill + 2.22)
		_kbox(u - 0.19, u + 0.19, -0.02, 0.045, y, y + 0.24, Color("#284e80"))
		kit_face(0.022)
		kit_letters(str(row["plate"]), u, y + 0.06, 0.12, Color("#f2f5f7"))
		kit_face(0.0)


func _fp_shops(start: float, end: float, bottom: float, g: float, top: float, base: Color, spec: Dictionary, look: Dictionary, eave: float) -> void:
	var width := end - start
	if spec.get("shallow", false):
		_fp_shop_strip(start, end, bottom, g, top, base, spec, look)
		return
	var widths: Array = spec.get("widths", [1, 1.4, 0.85])
	var units := widths if spec.get("fixed", false) else _mf_units(width - 0.6, float(spec.get("repeat", 10.0)), widths)
	var total: float = units.reduce(func(sum, w): return sum + float(w), 0.0)
	var u := start + 0.3
	var plinth := g + 0.18
	var head := top - 0.78
	var arched: bool = spec.get("arches", false)
	var flush: bool = spec.get("flush", false)
	var mesh_signs: bool = spec.get("mesh_signs", false)
	var portals: Dictionary = spec.get("portals", {})
	var masonry := float(spec.get("masonry", 0.0))
	var reveal := -0.245
	var dark := Color(spec.get("color", "#393637"))
	var frieze := Color(spec.get("frieze", base))
	var signs: Array = spec.get("signs", [])
	var ends := PackedFloat64Array()
	var sills := PackedFloat64Array()
	var left := u
	var terraced := false
	var high_sill := plinth
	for k in units.size():
		var right := left + (width - 0.6) * float(units[k]) / total
		var sill := plinth
		if _fp_on_grade() and not portals.has(str(k)) and not spec.get("blind", []).has(float(k)):
			sill = maxf(sill, float(_fp_pavement(Vector2(left, right)).max()))
		ends.append(right)
		sills.append(sill)
		terraced = terraced or sill - plinth > FP_GRADE_EPS
		high_sill = maxf(high_sill, sill)
		left = right
	# A low single-storey pavilion can need the depth of its fascia for the glazing.
	var lean := terraced and not arched and masonry <= 0.0
	var compact := false
	if _fp_on_grade() and not sills.is_empty():
		var raised_head := minf(top - 0.06, high_sill + (2.42 if arched else 2.12))
		if raised_head > head:
			head = raised_head
			compact = true
	var glazing_gap := 0.025 if compact else 0.12
	if flush:
		_wall(_w(start, 0), _w(end, 0), bottom, top, _b, base)
	else:
		_wall(_w(start, 0), _w(end, 0), bottom, plinth, _b, base)
		_wall(_w(start, 0), _w(end, 0), head, top, _b, frieze)
		_wall(_w(start, 0), _w(u, 0), plinth, head, _b, base)
	var previous_sill := plinth
	for k in units.size():
		var next := ends[k]
		var sill := sills[k] if terraced or flush else plinth
		if not flush and terraced:
			_wall(_w(u, 0), _w(next, 0), plinth, sill, _b, base)
			if not lean:
				_wall(_w(u, reveal), _w(u, 0), minf(previous_sill, sill), maxf(previous_sill, sill),
						_a if previous_sill > sill else -_a, base)
				_fp_deck(u, next, reveal, 0.0, sill, base, Vector3.UP)
				previous_sill = sill
		var half := (next - u) * 0.5
		var mid := u + half
		if portals.has(str(k)):
			var portal: Array = portals[str(k)]
			var hw := minf(half - 0.12, float(portal[0]))
			var arch: bool = portal[2]
			_wall(_w(u, 0), _w(next, 0), sill, head, _b, base)
			var arch_levels := _fp_gateway(mid, g, g + _fp_shift + float(portal[1]), hw, bottom, top, eave, arch)
			var foot := arch_levels[0]
			var spring := arch_levels[1]
			kit_gateway(mid, foot, spring - foot if _fp_on_grade() else float(portal[1]), hw, base.darkened(0.12), arch, 8)
			for side: float in [-1.0, 1.0]:
				var jamb := mid + side * (hw + 0.19)
				_kbox(jamb - 0.10, jamb + 0.10, -0.04, 0.25, foot, spring, base.lightened(0.11))
			if not arch:
				kit_ledge(mid - hw - 0.34, mid + hw + 0.34, spring, 0.25, base.lightened(0.12), 0.34)
			u = next
			continue
		if spec.get("blind", []).has(float(k)):
			_wall(_w(u, 0), _w(next, 0), sill, head, _b, base)
			u = next
			continue
		var pier := clampf(half * 0.32, 0.18, 0.6) if masonry > 0.0 else 0.18
		var sign := str(signs[k]) if k < signs.size() and signs[k] != null else ""
		var painted := sign.begins_with("#")
		var has_sign := sign != "" and not painted
		if flush:
			_fp_shop_band(u, next, sill + glazing_gap, head - glazing_gap, next - u, top, 1.0)
		elif lean:
			# A stepped masonry reveal closes the bay with two cheeks. The continuous frieze
			# and the bay's floor close the ends of the old projecting pier boxes.
			var reveal_left := u + 0.20
			var reveal_right := next - 0.18
			_wall(_w(u, 0), _w(reveal_left, 0), sill, head, _b, base)
			_wall(_w(reveal_right, 0), _w(next, 0), sill, head, _b, base)
			_wall(_w(reveal_left, 0), _w(reveal_left, reveal), sill, head, _a, base)
			_wall(_w(reveal_right, reveal), _w(reveal_right, 0), sill, head, -_a, base)
			_wall(_w(reveal_left, reveal), _w(reveal_right, reveal), sill, head, _b, dark)
			_fp_deck(reveal_left, reveal_right, reveal, 0.0, sill, base, Vector3.UP)
		else:
			_wall(_w(u, reveal), _w(next, reveal), sill, head, _b, dark)
			_kbox(u, u + pier, reveal - 0.04, 0.15, sill - 0.025, head + 0.025, base)
			_kbox(next - (pier - 0.02), next - 0.04, reveal - 0.035, 0.11, sill - 0.018, head + 0.018, base)
			if masonry > 0.0:
				for joint in int((head - sill) / masonry):
					var line_y := sill + (joint + 0.7) * masonry
					_kquad(u, u + pier, line_y, line_y + 0.055, 0.18, base.darkened(0.15))
					_kquad(next - pier + 0.02, next - 0.04, line_y, line_y + 0.055, 0.14, base.darkened(0.15))
		if not flush and arched:
			kit_face(reveal + 0.04)
			var arch := minf(0.94, half - pier - 0.04)
			if _fp_face_auto:
				var span := Vector2(mid - arch, mid + arch)
				_fp_record(span, "shop", _fp_pavement(span), sill + 0.27, sill + 0.27, head - 0.15, head - 0.15, top)
			kit_tenement_window(mid, sill + 0.27, head - sill - arch - 0.42, arch, look["frame"],
					base.lightened(0.12), Head.ARCH_HOOD, PAL_GLASS_STEEL, Bars.GRID if spec.get("grilles", false) else Bars.MULLION)
			kit_face(0.0)
		elif not flush:
			if _fp_face_auto:
				var span := Vector2(u + 0.22, next - 0.2)
				_fp_record(span, "shop", _fp_pavement(span), sill + glazing_gap, sill + glazing_gap, head - glazing_gap, head - glazing_gap, top)
			_kquad(u + 0.22, next - 0.2, sill + glazing_gap, head - glazing_gap, reveal + 0.08, PAL_GLASS_STEEL, M_PAVILION)
			_kquad(mid - 0.045, mid + 0.045, sill + glazing_gap, head - glazing_gap, reveal + 0.105, look["frame"])
		var on_awning: bool = not compact and spec.has("awning") and k % 3 != 2
		if on_awning:
			var awning_top := head + (0.27 if mesh_signs else 0.17)
			_kbox(u + 0.14, next - 0.12, -0.04, 0.96, head - 0.05, awning_top, Color(spec["awning"]))
			_mf_low_rail(u + 0.14, next - 0.12, head - 0.05 - _fp_shift, awning_top - _fp_shift, 0.96)
		elif not compact and not arched and (not flush or sign != ""):
			var fascia := Color(sign) if painted else dark.lightened(0.25 + 0.07 * (k % 3))
			_kbox(u + 0.21, next - 0.2, -0.04, 0.34, head + 0.12, head + 0.52, fascia)
		if has_sign and not compact:
			var word := sign
			var tube := Color(spec.get("lettering", "#f2d8b4"))
			if mesh_signs and (on_awning or not arched):
				var letter_h := minf(0.25, (next - u - 0.56) * 7.0 / PixelFont.width(word))
				kit_face(0.97 if on_awning else 0.35)
				kit_letters(word, mid, head - 0.02 if on_awning else head + 0.18, letter_h, tube, M_LAMP)
				kit_face(0.0)
			elif on_awning:
				_usign(word, mid, 0.575, head - 0.035, _b, next - u - 0.48, 0.19, tube)
			elif not arched:
				_usign(word, mid, -0.045, head + 0.16, _b, next - u - 0.56, 0.29, tube)
		u = next
	if not flush:
		_wall(_w(end - 0.3, 0), _w(end, 0), plinth, head, _b, base)
		if terraced and not lean:
			_wall(_w(u, reveal), _w(u, 0), plinth, previous_sill, _a, base)
		elif not terraced:
			_fp_deck(start + 0.3, end - 0.3, reveal, 0.0, plinth, base, Vector3.UP)
		_fp_deck(start + 0.3, end - 0.3, reveal, 0.0, head, base, Vector3.DOWN)
	var posts: Array = spec.get("posts", []) # [radius, colour, face fractions, optional "square"]
	if not posts.is_empty():
		var radius := float(posts[0])
		var paint := Color(posts[1])
		var post_top := minf(head + 0.28, top) if compact else head + 0.28
		for at: float in posts[2]:
			var post_x := start + width * at
			if posts.size() > 3 and posts[3] == "square":
				_kbox(post_x - radius, post_x + radius, -0.10, 0.64, g, post_top, paint)
			else:
				kit_column(post_x, 0.56, g, post_top, paint, radius)
		if not compact:
			kit_ledge(start, end, head + 0.26, top - head - 0.22, frieze, 1.05)


## The shallow glazing and continuous fascia of postwar shop pavilions.
func _fp_shop_strip(start: float, end: float, bottom: float, g: float, top: float, base: Color,
		spec: Dictionary, look: Dictionary) -> void:
	_wall(_w(start, 0), _w(end, 0), bottom, top, _b, base)
	var head := top - 0.72
	var fascia := Color(spec["color"])
	_kquad(start + 0.24, end - 0.24, head, top - 0.10, 0.06, fascia)
	var bays := kit_rhythm(start + 0.3, end - 0.3, spec["widths"])
	var widths: Array = spec["widths"]
	var total: float = widths.reduce(func(sum, value): return sum + float(value), 0.0)
	var letters: Array = spec.get("lit_letters", [])
	for i in bays.size():
		var u := bays[i]
		var half := (end - start - 0.6) * float(widths[i]) / (2.0 * total) - 0.14
		var sill := g + 0.24
		if _fp_face_auto:
			var span := Vector2(u - half, u + half)
			var samples := _fp_pavement(span)
			if _fp_on_grade():
				sill = maxf(sill, float(samples.max()))
			_fp_record(span, "shop", samples, sill, sill, head - 0.07, head - 0.18, top)
		kit_display_window(u, sill, head - 0.07, half, look["frame"], PAL_GLASS_STEEL, true, i % 3 == 0)
		if spec.has("awning") and i % 4 == 0:
			kit_ledge(u - half + 0.08, u + half - 0.08, head - 0.16, 0.25, Color(spec["awning"]), 0.95)
		if i < letters.size() and not str(letters[i]).is_empty():
			var word := str(letters[i])
			var h := minf(0.30, (half * 2.0 - 0.2) * 7.0 / PixelFont.width(word))
			if h >= 0.25:
				kit_face(0.07)
				kit_letters(word, u, head + 0.20, h, Color(spec.get("lettering", "#f2d8b4")), M_LAMP)
				kit_face(0.0)


func _fp_bay(width: float, y: float, h: float, top: float, k: int, floors: int, row: Dictionary,
		stone: Color, look: Dictionary, ground_sill: Callable) -> void:
	if not _fp_interval(row, k, floors):
		return
	var span := _fp_span(width, row)
	var wall := Color(row.get("color", stone))
	var depth := float(row["depth"])
	wall = Color(row.get("color", wall))
	var last := not _fp_interval(row, k + 1, floors) or k == floors - 1
	var high := top if k == floors - 1 else y + h
	var first := k == 0 or not _fp_interval(row, k - 1, floors)
	if row.get("bowed", false):
		kit_bowed_oriel((span.x + span.y) * 0.5, y, high, (span.y - span.x) * 0.5, depth,
				wall, look["frame"], look["bars"], first, last, ground_sill)
		return
	var base: bool = k == 0 and row.get("base", false)
	var low := _g - 0.4 if base else y
	# A round bay is faceted at the shoulders, with a flat center for the sash.
	if row.get("round", false):
		var shoulder := (span.y - span.x) * 0.17
		var ring := PackedVector2Array([_w(span.x, -0.03), _w(span.x + shoulder * 0.30, depth * 0.58),
				_w(span.x + shoulder, depth), _w(span.y - shoulder, depth),
				_w(span.y - shoulder * 0.30, depth * 0.58), _w(span.y, -0.03)])
		for i in ring.size() - 1:
			_wall(ring[i], ring[i + 1], low, high, -(ring[i + 1] - ring[i]).normalized().orthogonal(), wall)
		if last:
			_cap(ring, high, look["roof"])
		if not base and (not _fp_interval(row, k - 1, floors) or k == 0):
			_soffit(ring, y, wall)
		return
	_wall(_w(span.x, 0), _w(span.x, depth), low, high, -_a, wall)
	_wall(_w(span.x, depth), _w(span.y, depth), low, high, _b, wall)
	_wall(_w(span.y, depth), _w(span.y, 0), low, high, _a, wall)
	_mf_low_rail(span.x, span.y, low if base else low - _fp_shift, high - _fp_shift if not is_equal_approx(high, top) else top, depth)
	if base:
		kit_face(depth)
		_fp_shop_band(span.x + 0.35, span.y - 0.35, _g + 0.6, y - 0.65, 4.25, y)
		kit_face(0.0)
	if last:
		_fp_deck(span.x, span.y, 0.0, depth, high, look["roof"], Vector3.UP)
	if not base and first:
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
	var glass: bool = spec.get("glass", false)
	var pts: Array[Vector2] = []
	var scrolled: bool = spec.get("scrolled", false)
	if triangular:
		pts = [Vector2(span.x, top + 0.13), Vector2(mid, top + rise), Vector2(span.y, top + 0.13)]
	elif scrolled:
		for point: Vector2 in [Vector2(-1, 0.16), Vector2(-0.82, 0.16), Vector2(-0.70, 0.38),
				Vector2(-0.53, 0.44), Vector2(-0.38, 0.78), Vector2(-0.20, 0.94), Vector2(0, 1),
				Vector2(0.20, 0.94), Vector2(0.38, 0.78), Vector2(0.53, 0.44), Vector2(0.70, 0.38),
				Vector2(0.82, 0.16), Vector2(1, 0.16)]:
			pts.append(Vector2(mid + half * point.x, top + rise * point.y))
	else:
		for i in 13:
			var angle := PI * float(i) / 12.0
			pts.append(Vector2(mid - half * cos(angle), top + rise * (0.13 + 0.87 * sin(angle))))
	kit_face(face)
	kit_silhouette(pts, top, float(spec.get("run", 3.0)) + face, PAL_GLASS_STEEL if glass else wall, rim)
	if spec.has("rim"):
		for j in pts.size() - 1:
			var a := pts[j]
			var b := pts[j + 1]
			if scrolled:
				_ktrap(a.x, a.y - 0.19, a.y, b.x, b.y - 0.19, b.y, face + 0.08, rim)
			else:
				_kdiag(a.x, a.y - 0.10, b.x, b.y - 0.10, 0.15, face + 0.08, rim)
		if scrolled:
			kit_ledge(span.x, span.y, top + 0.02, 0.15, rim, 0.19)
		elif not triangular or not look.has("wrap"):
			kit_ledge(span.x, span.y, top - 0.32, 0.26, rim, 0.19)
	var windows := int(spec.get("windows", 0))
	for k in windows:
		var u := mid + (k - (windows - 1) * 0.5) * half * 1.52 / windows
		var hw := minf(0.57 if scrolled else 0.39, half / windows * 0.6)
		kit_tenement_window(u, top + rise * 0.16 if scrolled else top + rise * 0.18, rise * (0.38 if scrolled else 0.29),
				hw, look["frame"], wall.lightened(0.1), Head.ARCH_HOOD)
	kit_face(0.0)


func _fp_firewall(width: float, bottom: float, top: float, spec: Dictionary) -> void:
	var color := Color(spec["color"])
	var high := top + float(spec.get("above", 0.0))
	_wall(_o, _w(width, 0), bottom, top, _b, color)
	var paint_depth := 0.036
	for layer: Array in spec.get("mural", []):
		var points: Array = layer[1]
		var ink := Color(layer[0])
		for i in range(1, points.size() - 1):
			var a: Array = points[0]
			var b: Array = points[i]
			var c: Array = points[i + 1]
			_ktri(width * a[0], lerpf(bottom, top, a[1]), width * b[0], lerpf(bottom, top, b[1]),
					width * c[0], lerpf(bottom, top, c[1]), paint_depth, ink)
		paint_depth += 0.025
	for patch: Array in spec.get("patches", []):
		_kquad(width * float(patch[0]), width * float(patch[1]), lerpf(bottom, top, float(patch[2])),
				lerpf(bottom, top, float(patch[3])), 0.045, Color(patch[4]))
	if high > top:
		_kbox(0.1, width - 0.1, -0.42, 0.065, top - 0.18, high, color)
	for at: float in spec.get("stripes", []):
		var mid := width * at
		_kbox(mid - 0.34, mid + 0.34, -0.31, 0.22, maxf(bottom, top - 9.0), high + 0.35, Color("#d4cbbc"))
		_kbox(mid - 0.44, mid + 0.44, -0.37, 0.29, high + 0.35, high + 0.48, color.darkened(0.18))


func _fp_upper(width: float, low: float, high: float, look: Dictionary, glass: bool, arched := false) -> void:
	var count := roundi(width / (1.35 if glass else 2.95))
	for k in count:
		var pitch := width / count
		var u := (k + 0.5) * pitch
		if glass:
			_kquad(u - pitch * 0.43, u + pitch * 0.43, low + 0.32, high - 0.42, 0.085, Color("#283743"), M_GLASS)
			_kquad(u + pitch * 0.42, u + pitch * 0.49, low + 0.16, high - 0.22, 0.145, Color("#56626a"))
		elif arched:
			kit_tenement_window(u, low + 0.47, (high - low) * 0.43, pitch * 0.23,
					look["frame"], look["wall"], Head.ARCH_HOOD, PAL_GLASS_DARK, Bars.NONE)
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
	if attic.has("slopes"):
		for i in poly.size():
			var width := kit_front_out(poly[i], poly[(i + 1) % poly.size()], _out(poly, poly[i], poly[(i + 1) % poly.size()]))
			slope[i] = not _fp_match(attic["slopes"], width).is_empty()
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
		if attic.has("rim"):
			var rim: Array = attic["rim"]
			var inner := _ring_out(poly, -float(rim[1]))
			var stone := Color(rim[2])
			_prism(poly, top, top + float(rim[0]), stone, Color.TRANSPARENT)
			for i in inner.size():
				var j := (i + 1) % inner.size()
				_wall(inner[i], inner[j], top, top + float(rim[0]), -_out(inner, inner[i], inner[j]), stone.darkened(0.22))
			_strip(inner, poly, top + float(rim[0]), stone)
		elif look.has("eaves"):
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
		if has_deck and attic.has("slopes"):  # each sloped edge in its own colour, the party walls plain
			for i in poly.size():
				var j := (i + 1) % poly.size()
				var out := _out(poly, poly[i], poly[j])
				var width := kit_front_out(poly[i], poly[j], out)
				if width < 0.05:
					continue
				var face := _fp_match(attic.get("slopes", []), width)
				var color := Color(face.get("color", look["roof"])) if slope[i] else look.get("party", wall) as Color
				var a := Vector3(poly[i].x, top, poly[i].y)
				var b := Vector3(poly[j].x, top, poly[j].y)
				var c := Vector3(ring[j].x, top + rise, ring[j].y)
				var d := Vector3(ring[i].x, top + rise, ring[i].y)
				var normal := (b - a).cross(d - a).normalized()
				_quad(a, b, c, d, normal if normal.dot(Vector3(out.x, 0, out.y)) > 0.0 else -normal, color)
		else:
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
		if not is_nan(_fp_first) and y - g < float(look["ground"]) + 1.0:
			y += _fp_first - (g + maxf(0.6, float(look["ground"])))   # a canopy over the shops rises with them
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


func _fp_roof_rows(poly: PackedVector2Array, ring: PackedVector2Array, street: Array[bool], top: float,
		rise: float, look: Dictionary, attic: Dictionary) -> void:
	for i in poly.size():
		var a := poly[i]
		var j := (i + 1) % poly.size()
		var b := poly[j]
		var width := kit_front_out(a, b, _out(poly, a, b))
		var slope_run := absf((a - ring[i]).dot(_b))
		if width < 4.0:
			continue
		if attic.has("finish") and slope_run > 0.8:
			var face := _fp_match(attic.get("slopes", []), width) if attic.has("deck") else {}
			var finish := attic.merged(face, true)
			_fp_roof_finish(a, b, ring[i], ring[(i + 1) % poly.size()], top, rise, finish, Color(face.get("color", look["roof"])))
		var facade := _fp_match(look.get("facades", []), width)
		if facade.has("parapet"):
			kit_attic(0.06, width - 0.06, top - 0.08, Color(facade.get("wall", look["wall"])),
					float(facade["parapet"]), Attic.WALL)
		var lights := _fp_match(look.get("rooflights", []), width)
		var light_run := slope_run if slope_run > 0.8 else float(lights.get("flat_run", 0.0))
		if not lights.is_empty() and light_run > 0.8:
			var light_rise := rise if slope_run > 0.8 else 0.0
			_fp_rooflights(lights, width, top, light_rise, light_run, attic.has("finish"))
			# Additional rows inherit the first row's anchor and spacing unless overridden.
			for extra: Dictionary in lights.get("rows", []):
				_fp_rooflights(lights.merged(extra, true), width, top, light_rise, light_run, attic.has("finish"))
		if slope_run > 0.04 and facade.has("roof_panels"):
			var left := i if _o == a else j
			var right := j if left == i else i
			var eave_left := Vector3(poly[left].x, top, poly[left].y)
			var eave_right := Vector3(poly[right].x, top, poly[right].y)
			var ridge_left := Vector3(ring[left].x, top + rise, ring[left].y)
			var ridge_right := Vector3(ring[right].x, top + rise, ring[right].y)
			_fp_roof_panels(eave_left, eave_right, ridge_left, ridge_right, facade["roof_panels"])
		var row: Dictionary = facade.get("dormers", attic)
		var belt: bool = row.has("belt")
		if not (row.has("step") or row.has("at_fractions")) or not (street[i] or row.get("all", false)) or (not belt and rise > 0.0 and slope_run < 0.6):
			continue
		var positions: Array = row.get("at_fractions", [])
		var count := positions.size() if not positions.is_empty() else maxi(1, roundi((width - 0.8) / float(row["step"])))
		if belt:
			kit_ledge(0.14, width - 0.14, top - 0.07, 0.24, Color(row["belt"]), 0.30)
		var skip: Array = row.get("skip", [])
		for r in int(row.get("rows", 1)):
			for k in count:
				if skip.has(float(k)):
					continue
				var u := width * (float(positions[k]) if not positions.is_empty() else (k + 0.5) / count)
				var depth := -0.10 if belt else lerpf(float(row.get("position", 0.27)), 0.67, float(r)) * slope_run if slope_run > 0.6 else 0.85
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
				var y := top if belt else _mf_roof_y(front, poly, ring, top, rise)
				_fp_dormer(u, half, depth, y, high, style, row, look)


## A repair sheet follows the roof's eave and ridge instead of standing on it as equipment.
func _fp_roof_panels(a: Vector3, b: Vector3, c: Vector3, d: Vector3, rows: Array) -> void:
	var n := (b - a).cross(c - a).normalized()
	if n.y < 0.0:
		n = -n
	var seam := n * 0.055
	for row: Array in rows:
		var left := a.lerp(b, float(row[0]))
		var right := a.lerp(b, float(row[1]))
		var far_left := c.lerp(d, float(row[0]))
		var far_right := c.lerp(d, float(row[1]))
		var near := float(row[2])
		var far := float(row[3])
		_quad(left.lerp(far_left, near) + seam, right.lerp(far_right, near) + seam,
				right.lerp(far_right, far) + seam, left.lerp(far_left, far) + seam, n, Color(row[4]))


func _fp_dormer(u: float, half: float, depth: float, y: float, h: float, style: String,
		attic: Dictionary, look: Dictionary) -> void:
	var front := -depth
	var run := float(attic.get("return", 0.93))
	var wall := Color(attic["color"]) if attic.has("color") else look["frame"] as Color
	var paint := Color(attic.get("paint", look["roof"]))
	var foot := y - 0.32
	var closed := style in ["round", "gable"] and bool(attic.get("closed", false))
	if not closed:
		_lbox(u, front - run * 0.5, half, run * 0.5, foot, y + h, wall, M_STONE, paint)
	if style == "pavilion":
		var base := _rect(u, front - run * 0.5, half + 0.12, run * 0.5 + 0.09)
		var crest := _rect(u, front - run * 0.5, half * 0.14, run * 0.24)
		var high := y + h + half * 0.66
		_frustum(base, y + h, crest, high, paint)
		_cap(crest, high, paint)
	kit_face(front)
	var pts: Array[Vector2] = []
	if style == "round":
		kit_tenement_window(u, y + 0.12, h * 0.43, half * 0.51, look["frame"], wall, Head.ARCH_HOOD, PAL_GLASS_DARK, Bars.NONE)
		for i in 7:
			pts.append(Vector2(u - cos(PI * i / 6.0) * half, y + h + 0.06 + sin(PI * i / 6.0) * half * 0.5))
	else:
		var windows := int(attic.get("window_count", 1))
		for k in windows:
			var center := u + half * (2.0 * (k + 0.5) / windows - 1.0)
			var sash := half * 0.67 / windows
			if attic.get("flat_windows", false):
				_kquad(center - sash, center + sash, y + 0.15, y + 0.15 + h * 0.66, front + 0.045, PAL_GLASS_DARK, M_GLASS)
			elif attic.get("plain", false):
				_kquad(center - sash - 0.07, center + sash + 0.07, y + 0.10, y + h * 0.75, front + 0.04, look["frame"])
				_kquad(center - sash, center + sash, y + 0.15, y + h * 0.68, front + 0.075, PAL_GLASS_DARK, M_GLASS)
			else:
				kit_casement(center, y + 0.15, h * 0.66, sash, look["frame"], PAL_GLASS_DARK, Bars.MULLION, false)
		if style == "gable":
			pts = [Vector2(u - half, y + h + 0.048), Vector2(u, y + h + half * 0.61), Vector2(u + half, y + h + 0.048)]
	if not pts.is_empty():
		kit_face(front if closed else front + 0.027)
		kit_silhouette(pts, foot if closed else y + h, run if closed else run + 0.054, wall, paint)
		if closed:
			_fp_deck(u - half, u + half, front - run, front, foot, wall, Vector3.DOWN)
	kit_face(0.0)


func _fp_roof_finish(a: Vector2, b: Vector2, c: Vector2, d: Vector2, top: float, rise: float,
		attic: Dictionary, color: Color) -> void:
	var finish: String = attic["finish"]
	var zinc := finish == "zinc"
	var pitch: Array = attic.get("finish_pitch", [0.55, 2.0] if zinc else [0.95, 0.62])
	var rows := maxi(1, roundi(absf((a - c).dot(_b)) / float(pitch[1])))
	var cols := maxi(2, roundi(a.distance_to(b) / float(pitch[0])))
	var normal := (Vector3.UP * absf((a - c).dot(_b)) + Vector3(_b.x, 0, _b.y) * rise).normalized()
	for j in rows:
		for k in cols:
			var tone := posmod(k * 13 + j * 31 + k * j * 3 + roundi(a.x), 19)
			if finish == "tile" and tone > 11:
				continue
			var left := (k + (0.48 if j % 2 and not zinc else 0.06)) / cols
			var right := minf(0.988, left + (0.11 if zinc else 0.88) / cols)
			var low := (j + 0.05) / rows
			var high := (j + 0.93) / rows
			var pts: Array[Vector3] = []
			for uv: Vector2 in [Vector2(left, low), Vector2(right, low), Vector2(right, high), Vector2(left, high)]:
				var p := a.lerp(b, uv.x).lerp(c.lerp(d, uv.x), uv.y)
				pts.append(Vector3(p.x, top + rise * uv.y, p.y) + normal * 0.030)
			var fade := 0.035 if finish == "tile" else 0.15
			var tint := color.darkened(0.15) if finish == "zinc" else color.lightened((tone - 8) * fade / 9.0)
			if attic.has("rust") and tone < 5:
				tint = color.lerp(Color(attic["rust"]), 0.22 + tone * 0.08)
			_quad(pts[0], pts[1], pts[2], pts[3], normal, tint)

func _fp_rooflights(row: Dictionary, width: float, top: float, rise: float, run: float, over_finish := false) -> void:
	var at: Array = row["at"]
	var center := (Vector2(at[0], at[1]) - _o).dot(_a)
	var groups: Array = row["groups"]
	var pitch := float(row["width"]) + 0.2
	var gap := float(row.get("gap", pitch * 1.5))
	var total: float = groups.reduce(func(sum, count): return sum + float(count) * pitch, (groups.size() - 1) * gap)
	var u := clampf(center - total * 0.5, 0.35, maxf(0.35, width - total - 0.35))
	var near := run * clampf(float(row.get("offset", 0.12)), 0.05, 0.72)
	var far := minf(run * 0.88, near + float(row["length"]))
	for group: float in groups:
		for k in int(group):
			if u + pitch > width - 0.15:
				return
			var lift_above := 0.09 * Vector2(run, rise).length() / run if over_finish else 0.085
			var y := top + near * rise / run + lift_above
			var y1 := top + far * rise / run + lift_above
			var normal := (Vector3.UP * (far - near) + Vector3(_b.x, 0.0, _b.y) * (y1 - y)).normalized()
			_fp_deck(u, u + pitch - 0.2, -near, -far, y, Color("#c0c8cf"), normal, y1)
			var lift := (y1 - y) * 0.065 / (far - near)
			var glass_lift := maxf(0.055, lift_above * 0.5)
			_mode = M_GLASS
			_fp_deck(u + 0.09, u + pitch - 0.29, -near - 0.065, -far + 0.065, y + lift + glass_lift, Color("#31495e"), normal, y1 - lift + glass_lift)
			_mode = M_STONE
			u += pitch
		u += gap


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
		# deck: [kind, flat x/z outline, height, wall, roof, true for glass or "stone" for sashes]
		if row[0] == "deck":
			var deck := kit_ccw(_pts(row[1]))
			if rise == 0.0 and deck.size() >= 3 and Array(deck).all(
					func(p): return Geometry2D.is_point_in_polygon(p, poly)):
				var high_y := top + float(row[2])
				_prism(deck, top - 0.06, high_y, Color(row[3]), Color(row[4]), M_STONE, M_STONE)
				if row.size() > 5 and row[5]:
					for i in deck.size():
						var a := deck[i]
						var b := deck[(i + 1) % deck.size()]
						_fp_upper(kit_front_out(a, b, _out(deck, a, b)), top, high_y,
								{"frame": Color(row[3])}, row[5] != "stone")
			continue
		# A ridge stack runs with the longest edge, across the ridge on a perpendicular wing.
		_a = across if row[0] == "party_stack" else along
		if row.size() > 7 and row[7] is float and row[0] not in FP_OWN_EIGHTH:
			_a = Vector2.from_angle(deg_to_rad(float(row[7])))
		_b = Vector2(-_a.y, _a.x)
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
		var clustered := _mf_roof_y(at, poly, ring, top, rise) >= top + rise * 0.50 if rise > 0.0 else (edge <= 3.0 or k % 3 == 2)
		if edge < 0.36 or (attempt < int(stacks[0]) * 9 and not clustered):
			continue
		if placed.any(func(p: Vector2): return p.distance_to(at) < 1.60) or equipment.any(
				func(r): return r[0] != "deck" and Vector2(r[1], r[2]).distance_to(at) < maxf(r[3], r[4]) + 0.7):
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
	var cap := Color(row[7]) if row.size() > 7 and row[7] is String else Color.TRANSPARENT
	var rect := _circle(_o, minf(hw, hd), 16) if kind == "glass_dome" else _rect(0.0, 0.0, hw + 0.09, (hw if kind == "ring" else hd) + 0.09)
	var y := _mf_roof_y(_o, poly, ring, top, rise)
	var base := y
	for p in rect:
		if not Geometry2D.is_point_in_polygon(p, poly):
			return false
		base = minf(base, _mf_roof_y(p, poly, ring, top, rise))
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
	if kind == "solar":
		if not is_equal_approx(base, y):
			return false
		kit_solar_rack(-hw, hw, -hd, hd, y - 0.04, int(row[7]), color, PAL_ALUMINIUM, h, 0.2)
		return true
	if kind == "lantern":
		# Lanterns supply the open storey height, cap rise and cap colour.
		_fp_lantern(minf(hw, hd), base - 0.09 - sag, y + h, color, row[7])
		return true
	if kind == "glass_dome":
		var radius := minf(hw, hd)
		var foot := _circle(_o, radius, 16)
		var glass := Color("#5d7983")
		_prism(foot, base - 0.08, y + 0.25, color, Color.TRANSPARENT)
		var lower := _circle(_o, radius - 0.24, 16)
		_strip(lower, foot, y + 0.25, color)
		var shoulder := _circle(_o, radius * 0.8, 16)
		_mode = M_GLASS
		_frustum(lower, y + 0.25, shoulder, y + h * 0.65, glass)
		_pyramid(shoulder, y + h * 0.65, y + h, glass.lightened(0.12))
		_mode = M_STONE
		for i in lower.size():
			var a := Vector3(lower[i].x, y + 0.29, lower[i].y)
			var b := Vector3(shoulder[i].x, y + h * 0.65 + 0.045, shoulder[i].y)
			_beam(a, b, 0.077, color)
			_beam(b, Vector3(_o.x, y + h + 0.045, _o.y), 0.077, color)
		return true
	if kind == "pergola":
		for u: float in [-hw + 0.18, 0.0, hw - 0.18]:
			for v: float in [-hd + 0.18, hd - 0.18]:
				_lbox(u, v, 0.11, 0.11, base - 0.08, y + h, color)
			_lbox(u, 0.0, 0.10, hd, y + h - 0.04, y + h + 0.12, color)
		for v: float in [-hd, 0.0, hd]:
			_lbox(0.0, v, hw - 0.17, 0.09, y + h + 0.02, y + h + 0.18, color)
		var glass := Color("#81939d")
		_prism(_rect(0.0, 0.0, hw - 0.12, hd - 0.10), y + h - 0.025, y + h + 0.045, glass, glass, M_GLASS, M_GLASS)
		return true
	# An open rooftop frame, with an optional minimum roof height above ground in entry 8.
	if kind == "lattice":
		if y - _g < float(row[7] if row.size() > 7 else 0.0):
			return false
		var corner := _rect(0.0, 0.0, hw, hd)
		for i in corner.size():
			var a := corner[i]
			var b := corner[(i + 1) % corner.size()]
			var bays := maxi(1, roundi(a.distance_to(b) / 2.7))
			var trim := (b - a).normalized() * 0.12
			for k in bays:
				var p := a.lerp(b, float(k) / bays)
				_beam(Vector3(p.x, base - 0.06, p.y), Vector3(p.x, y + h, p.y), 0.23, color)
			for level in [0.27, 0.58, 0.96]:
				var high := y + h * float(level)
				_beam(Vector3(a.x + trim.x, high, a.y + trim.y), Vector3(b.x - trim.x, high, b.y - trim.y), 0.23, color)
		for u in [-hw * 0.75, 0.0, hw * 0.75]:
			_beam(_fp_point(u, -hd, y + h), _fp_point(u, hd, y + h), 0.32, color)
		return true
	_lbox(0.0, 0.0, hw * (0.6 if kind in ["box", "lift", "chimney"] else 1.0), hd, base - 0.09 - sag, y + h, color, M_STONE, cap)
	match kind:
		"glass_vault":
			var foot := _rect(0.0, 0.0, hw - 0.04, hd - 0.04)
			var shoulder := _rect(0.0, 0.0, hw * 0.96, hd * 0.78)
			var crest := _rect(0.0, 0.0, hw * 0.92, hd * 0.27)
			_mode = M_GLASS
			_frustum(foot, y + h, shoulder, y + h + 0.24, Color("#63808a"))
			_frustum(shoulder, y + h + 0.24, crest, y + h + 0.39, Color("#78929c"), Color("#8b9fa5"))
			_mode = M_STONE
		"dome":
			var foot := _circle(_o, minf(hw, hd) * 0.96, 12)
			var shoulder := _circle(_o, minf(hw, hd) * 0.82, 12)
			var crest := _circle(_o, minf(hw, hd) * 0.28, 12)
			var spring := y + h
			_frustum(foot, spring, shoulder, spring + h * 0.55, color)
			_frustum(shoulder, spring + h * 0.55, crest, spring + h * 0.85, color.lightened(0.07))
			_cap(crest, spring + h * 0.85, color.lightened(0.12))
		"party_stack", "ridge_stack":
			_lbox(0.0, 0.0, hw + 0.08, hd + 0.08, y + h, y + h + 0.14, color.darkened(0.17))
			# An optional count turns the capped stack into a shared plinth with individual flues.
			if row.size() > 7 and int(row[7]) > 0:
				var count := int(row[7])
				var pitch := 2.0 * hw / count
				for i in count:
					var u := -hw + (i + 0.5) * pitch
					var crown := y + h + 0.49 + 0.09 * (i % 3)
					_lbox(u, 0.0, pitch * 0.29, hd * 0.70, y + h + 0.08, crown, color)
					_lbox(u, 0.0, pitch * 0.37, hd * 0.84, crown - 0.035, crown + 0.075, color.lightened(0.13))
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


func _fp_lantern(radius: float, foot: float, shoulder: float, stone: Color, crown: Array) -> void:
	var opening := float(crown[0])
	var cap_y := shoulder + opening
	var cap_rise := float(crown[1])
	var zinc := Color(crown[2])
	var drum := _circle(_o, radius, 8)
	_prism(drum, foot, shoulder - 0.17, stone, Color.TRANSPARENT, M_STONE)
	_prism(_circle(_o, radius * 1.10, 8), shoulder - 0.17, shoulder, stone, stone)
	if opening > 0.0:
		for corner: Vector2 in drum:
			var at := _o.lerp(corner, 0.78)
			_prism(_circle(at, radius * 0.11, 6), shoulder, cap_y, stone, Color.TRANSPARENT, M_STONE)
	var brim := _circle(_o, radius * 1.17, 8)
	if opening > 0.0:
		_soffit(brim, cap_y, zinc.darkened(0.14))
	_pyramid(brim, cap_y, cap_y + cap_rise, zinc)


const GroundKit := preload("res://scripts/ground_kit.gd")


## A ground floor from the shared shopfront set (docs/design/shopfronts.md) in place of the ordinary
## bays: the row is the whole wall up to the first-floor line, and every unit stands on the high
## point of its own pavement. `spec.units` are measured (`at`, the centre in metres from the face's
## start, and `w`), left to right, so each one's pavement is known before the row is drawn.
func _fp_ground_row(width: float, bottom: float, g: float, first: float, spec: Dictionary, base: Color) -> void:
	# `top`: the row's own height, where a mezzanine stands between it and the first-floor line.
	var line := minf(first, g + float(spec.get("top", INF)))
	if line < first:
		_wall(_o, _w(width, 0.0), line, first, _b, base)
	var levels: Array[float] = []
	for unit: Dictionary in spec["units"]:
		var half := float(unit["w"]) * 0.5
		levels.append(_fp_pavement(Vector2(float(unit["at"]) - half, float(unit["at"]) + half)).max())
	for record: Dictionary in GroundKit.on(self).kit_ground_row(0.0, width, bottom, line, levels, spec):
		record.merge({"site": _r2["site"], "first": first, "face": PackedVector2Array([_o, _w(width, 0.0)]),
				"samples": _fp_pavement(record["u"])})
		fp_openings.append(record)
