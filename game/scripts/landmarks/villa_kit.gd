extends "res://scripts/landmarks/shared.gd"
## Modernist houses in the shared street-front mesh. All positions are in the mapped plan.

func _build_villa_front(site: Dictionary) -> void:
	_mf_site(site, site["look"], _villa_part)


func _villa_part(ring: PackedVector2Array, g: float, foot: float, top: float, look: Dictionary, mapped_roof: Dictionary) -> void:
	var villa: Dictionary = look["villa"]
	_fp_local = "villa" if _mf_street_front() and foot <= g + 0.5 else ""
	var roof: Dictionary = villa.get("roof", {})
	_mode = M_STONE
	if villa.has("pavilion"):
		_villa_pavilion(ring, foot, top, look, villa["pavilion"])
		return
	var tiers := _mf_tiers(ring, top - g, look)
	var eave := top if tiers.is_empty() else g + float(tiers[0][1])
	var first := foot + 0.3 if foot > g + 0.5 else g + maxf(0.6, float(look["ground"]))
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		if width < 0.05:
			continue
		var profile: Dictionary = {}
		for row: Dictionary in villa.get("faces", []):
			if _mf_edge_at(a, b, [row["at"]]):
				profile = row
				break
		for curve: Array in villa.get("curves", []):
			var anchor := Vector2(curve[0], curve[1])
			if width < 2.5 and maxf(a.distance_to(anchor), b.distance_to(anchor)) <= float(curve[2]):
				profile = {"ribbon": [{"span": [0, 1]}], "cols": []}
				if float(look["ground"]) > 2.7:
					profile["ground"] = {"shops": [[0.03, 0.97, 1.05, 2.70]]}
				break
		_villa_face(width, foot, first, eave, look, profile)
		for balcony: Dictionary in villa.get("balconies", []):
			if balcony.get("arc", "half") == "half" and _mf_edge_at(a, b, [balcony["at"]]):
				_villa_round(ring, -1, first, eave, look, balcony)
	if foot > g + 0.5:
		_soffit(ring, foot, (look["wall"] as Color).darkened(0.2))
	for balcony: Dictionary in villa.get("balconies", []):
		if balcony.get("arc", "half") == "half":
			continue
		var at: Array = balcony["at"]
		for i in ring.size():
			if ring[i].distance_to(Vector2(at[0], at[1])) <= 0.35:
				_villa_round(ring, i, first, eave, look, balcony)
				break
	if tiers.is_empty():
		_villa_roof(ring, top, look, roof, mapped_roof)
		return

	var upper: Color = Color(roof.get("upper", look["wall"]))
	var upper_frame: Color = Color(roof.get("upper_frame", look["frame"]))
	_cap(ring, eave, look["roof"])
	_villa_terrace(ring, eave, roof, look)
	var parapet_edges: Array = roof.get("parapet_edges", [])
	if not parapet_edges.is_empty():
		_villa_parapet(ring, eave, parapet_edges, look["frame"])
	var setback_edges: Array = roof.get("setback_edges", [])
	for tier: Array in tiers:
		var upper_ring: PackedVector2Array = tier[0]
		var low := g + float(tier[1])
		var high := g + float(tier[2])
		_prism(upper_ring, low, high, upper, Color.TRANSPARENT)
		for i in upper_ring.size():
			var a := upper_ring[i]
			var b := upper_ring[(i + 1) % upper_ring.size()]
			var width := kit_front_out(a, b, _out(upper_ring, a, b))
			if roof.get("metal", false):
				kit_standing_seam(0.03, width - 0.03, low + 0.04, high - 0.03, upper, 0.72)
			if width > 2.2:
				var band := minf(float(roof.get("upper_band", 1.15)), high - low - 0.45)
				kit_face(0.06 if roof.get("metal", false) else 0.0)
				kit_ribbon(width * 0.1, width * 0.9, (low + high - band) * 0.5, band, 1.65, upper_frame)
		if is_equal_approx(high, top):
			_villa_roof(upper_ring, high, look, roof, {}, false)
		else:
			_cap(upper_ring, high, look["roof"])
			if not setback_edges.is_empty():
				_villa_parapet(upper_ring, high, setback_edges, look["frame"])


func _villa_face(width: float, foot: float, first: float, top: float, look: Dictionary, profile: Dictionary) -> void:
	var wall := Color(profile.get("wall", look["wall"]))
	var floor_h: float = look["floor"]
	var bottom := foot - 0.4 if foot <= _g + 0.5 else foot
	var plinth: Array = profile.get("plinth", look["villa"].get("plinth", []))
	kit_flat(5.5)
	if not plinth.is_empty():
		var plinth_top := minf(first, foot + float(plinth[0]))
		_wall(_o, _w(width, 0), bottom, plinth_top, _b, Color(plinth[1]))
		bottom = plinth_top
		for u: float in (plinth[2] if plinth.size() > 2 else []):
			_villa_casement(width * u, foot + 0.23, minf(0.55, plinth_top - foot - 0.39), 0.39,
					look["frame"], Bars.MULLION, false, first, true)
	_wall(_o, _w(width, 0), bottom, first, _b, wall)
	var stair: Dictionary = profile.get("stair", {})
	var levels := maxi(0, floori((top - first + 0.35) / floor_h))
	for level in levels:
		var y := first + floor_h * level
		var ceiling := minf(top, y + floor_h)
		_villa_storey(width, y, ceiling, level, look, profile, wall)
	_wall(_o, _w(width, 0), first + levels * floor_h, top, _b, wall)
	if not stair.is_empty() and int(stair.get("from", 0)) < levels:
		_villa_stair(width, first, top, floor_h, stair, look)
	if profile.has("ground"):
		_villa_ground(width, foot, first, profile["ground"], look)
	if profile.has("ivy"):
		_villa_ivy(width, foot, top, profile["ivy"])


func _villa_storey(width: float, y: float, high: float, level: int, look: Dictionary, profile: Dictionary, wall: Color) -> void:
	var reserved: Array[Vector2] = []
	var recesses: Array[Dictionary] = []
	for row: Dictionary in profile.get("loggia", []):
		if _villa_level(level, row):
			recesses.append(row)
	recesses.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["span"][0] < b["span"][0])
	var left := 0.0
	for row: Dictionary in recesses:
		var span := _villa_span(row, width, 0.08)
		if span.x < left or span.y - span.x < 1.3:
			continue
		_wall(_w(left, 0), _w(span.x, 0), y, high, _b, wall)
		_villa_loggia(span, y, high, row, look, wall, _fp_sill_sampler(level == 0 and not _fp_local.is_empty(), y))
		reserved.append(span)
		left = span.y
	_wall(_w(left, 0), _w(width, 0), y, high, _b, wall)
	var frame: Color = Color(profile.get("frame", look["frame"]))
	for row: Dictionary in profile.get("ribbon", []):
		if not _villa_level(level, row):
			continue
		var span := _villa_span(row, width, 0.0)
		var sill := y + float(row.get("sill", 0.83))
		var h := minf(float(row.get("height", 1.52)), high - sill - 0.24)
		if h < 0.2:
			continue
		# The narrow chords can carry one pane right up to a rebate at the next chord.
		_kquad(span.x, span.y, sill - 0.07, sill + h + 0.07, 0.055, frame)
		var count := maxi(1, roundi((span.y - span.x) / float(row.get("pane", 1.2))))
		for i in count:
			var u0 := lerpf(span.x, span.y, float(i) / count)
			var u1 := lerpf(span.x, span.y, float(i + 1) / count)
			var pane := Vector2(u0 + 0.045, u1 - 0.045)
			var lifted := _fp_grade_sill(pane, sill, sill + h, y) if level == 0 and not _fp_local.is_empty() else sill
			_kquad(pane.x, pane.y, lifted, sill + h, 0.09, PAL_GLASS_STEEL, _lit_flat((u0 + u1) * 0.5, sill))
		reserved.append(span)
	for row: Dictionary in profile.get("porthole", []):
		if _villa_level(level, row):
			var u := width * float(row["u"])
			var r := float(row.get("width", 0.8)) * 0.5
			var mid := y + float(row.get("sill", 1.2)) + r
			var glass_r := r * 0.76
			if level == 0 and not _fp_local.is_empty():
				var sill := mid - glass_r
				var lifted := _fp_grade_sill(Vector2(u - glass_r, u + glass_r), sill, mid + glass_r, y)
				if lifted > sill and mid + (lifted - sill) + r > high:
					continue
				mid += lifted - sill
			_villa_disk(u, mid, r, 0.07, frame, M_STONE)
			_villa_disk(u, mid, glass_r, 0.10, PAL_GLASS_STEEL, _lit_flat(u, mid))
			reserved.append(Vector2(u - r, u + r))
	var stair: Dictionary = profile.get("stair", {})
	if not stair.is_empty() and _villa_level(level, stair):
		var u := width * float(stair["u"])
		var half := float(stair.get("width", 1.1)) * 0.5 + 0.13
		reserved.append(Vector2(u - half, u + half))
	var cols: Array = profile.get("cols", [])
	if not profile.has("cols") and width > 2.8:
		var count := maxi(1, roundi(width / 3.8))
		for i in count:
			cols.append((i + 0.5) / count)
	var win: Array = profile.get("win", look.get("win", [0.73, 1.54, 0.86]))
	var sills: bool = look["villa"].get("sills", true)
	var ground: Dictionary = profile.get("ground", {})
	var door: Array = ground.get("door", [])
	if level == 0 and not door.is_empty() and y + float(win[2]) < _g + float(door[2]) + 2.57:
		var u := width * float(door[0])
		var half := float(door[1]) * 0.5
		reserved.append(Vector2(u - half, u + half))
	for col: float in cols:
		var u := width * col
		var half := minf(float(win[0]), minf(u, width - u) - 0.16)
		var sill := y + float(win[2])
		var h := minf(float(win[1]), high - sill - 0.24)
		if half < 0.22 or h < 0.25:
			continue
		if reserved.any(func(r: Vector2) -> bool: return u + half + 0.15 > r.x and u - half - 0.15 < r.y):
			continue
		_villa_casement(u, sill, h, half, frame, look["bars"], sills, y, level == 0)


func _villa_casement(u: float, sill: float, tall: float, half: float, frame: Color, bars: Bars,
		ledge: bool, first: float, ground: bool) -> void:
	if ground and not _fp_local.is_empty() and tall > 0.0:
		var lifted := _fp_grade_sill(Vector2(u - half, u + half), sill, sill + tall, first)
		if lifted >= sill + tall:
			return
		tall -= lifted - sill
		sill = lifted
	kit_casement(u, sill, tall, half, frame, PAL_GLASS_DARK, bars, ledge)


func _villa_level(level: int, row: Dictionary) -> bool:
	return level >= int(row.get("from", 0)) and level <= int(row.get("to", 99)) and level % maxi(1, int(row.get("every", 1))) == int(row.get("phase", 0))


func _villa_span(row: Dictionary, width: float, margin: float) -> Vector2:
	var span: Array = row.get("span", [0.08, 0.92])
	return Vector2(maxf(margin, width * float(span[0])), minf(width - margin, width * float(span[1])))


func _villa_stair(width: float, first: float, eave: float, floor_h: float, row: Dictionary, look: Dictionary) -> void:
	var u := width * float(row["u"])
	var half := float(row.get("width", 1.1)) * 0.5
	var low := first + int(row.get("from", 0)) * floor_h + 0.35
	var high := minf(eave - 0.2, first + (int(row.get("to", 2)) + 1) * floor_h - 0.28)
	var above := float(row.get("above", 0))
	var proud := float(row.get("proud", 0))
	if high - low < 0.5:
		return
	var frame := Color(row.get("color", look["frame"]))
	if above > 0.0 or proud > 0.0:
		proud = maxf(0.12, proud)
		var frame_top := eave + above if above > 0.0 else high + 0.12
		_kbox(u - half - 0.15, u + half + 0.15, -0.28, proud, low - 0.18, frame_top, look["wall"])
		high = maxf(high, eave + above - 0.2) if above > 0.0 else high
	kit_face(proud)
	match row.get("style", "ladder"):
		"strip":
			kit_stair_strip(u, low, high, half, frame, PAL_GLASS_STEEL, high - low, false,
					_fp_sill_sampler(not _fp_local.is_empty(), first))
		"block":
			_kquad(u - half - 0.08, u + half + 0.08, low, high, proud + 0.03, frame)
			var rows := maxi(1, roundi((high - low) / 0.42))
			for i in rows:
				var lo := lerpf(low, high, float(i) / rows) + 0.029
				var hi := lerpf(low, high, float(i + 1) / rows) - 0.029
				for j in 3:
					var tone := PAL_GLASS_STEEL.lightened(0.12 + 0.05 * ((i + j * 2) % 3))
					var left := u - half + half * j / 1.5 + 0.029
					var right := u - half + half * (j + 1) / 1.5 - 0.029
					var sill := _fp_grade_sill(Vector2(left, right), lo, hi, first) if not _fp_local.is_empty() and lo < first + floor_h else lo
					_kquad(left, right, sill, hi, proud + 0.065, tone, M_PAVILION + 0.5)
		_:
			kit_stair_strip(u, low, high, half, frame, PAL_GLASS_STEEL, 0.95, false,
					_fp_sill_sampler(not _fp_local.is_empty(), first))
	kit_face(0.0)


func _villa_disk(u: float, y: float, radius: float, v: float, col: Color, mode: float) -> void:
	for i in 10:
		var a := Vector2.from_angle(TAU * i / 10.0) * radius
		var b := Vector2.from_angle(TAU * (i + 1) / 10.0) * radius
		_ktri(u, y, u + a.x, y + a.y, u + b.x, y + b.y, v, col, mode)


func _villa_loggia(span: Vector2, y: float, high: float, row: Dictionary, look: Dictionary, wall: Color,
		ground_sill: Callable) -> void:
	var slab := float(row.get("slab", 0.24))
	var depth := clampf(float(row.get("depth", 0.27)), 0.08, 0.34)
	var front := float(row.get("projection", 0.72))
	var color := Color(row.get("color", look["accent"]))
	var low := y + slab
	var head := high - 0.23
	_wall(_w(span.x, 0), _w(span.y, 0), y, low, _b, wall)
	_wall(_w(span.x, 0), _w(span.y, 0), head, high, _b, wall)
	_villa_deck(span, -depth, 0.0, head, wall.darkened(0.33), true)
	kit_deep_loggia(span.x, span.y, low, head, 0.0, -depth, wall.darkened(0.4),
			look["frame"], PAL_GLASS_DARK, _lit_flat((span.x + span.y) * 0.5, low), ground_sill)
	var pane := float(row.get("pane", 0.0))
	if pane > 0.0:
		var count := maxi(1, roundi((span.y - span.x - 0.95) / pane))
		for i in range(1, count):
			var u := lerpf(span.x + 0.85, span.y - 0.15, float(i) / count)
			_kquad(u - 0.055, u + 0.055, low + 0.14, head - 0.10, 0.125 - depth, look["frame"])
	_kbox(span.x, span.y, -depth, front, y, low, wall)
	var path := PackedVector2Array([_w(span.y - 0.07, 0), _w(span.y - 0.07, front - 0.07),
			_w(span.x + 0.07, front - 0.07), _w(span.x + 0.07, 0)])
	var parapet := float(row.get("parapet", 0.78))
	_villa_guard(path, low, parapet, int(row.get("pipes", 0)), color)
	_collide_proud(span.x, span.y, front, y, low + parapet)
	if row.get("top_pipe", false):
		_villa_guard(path, low + parapet, 0.22, 1, look["accent"].darkened(0.55))
	if row.has("cheeks"):
		var cheek := Color(row["cheeks"])
		_kbox(span.x + 0.025, span.x + 0.17, -0.01, front - 0.09, low + 0.015, head - 0.025, cheek)
		_kbox(span.y - 0.17, span.y - 0.025, -0.01, front - 0.09, low + 0.015, head - 0.025, cheek)


func _villa_deck(span: Vector2, back: float, front: float, y: float, col: Color, underside: bool) -> void:
	_quad(_villa_v(_w(span.x, back), y), _villa_v(_w(span.y, back), y),
			_villa_v(_w(span.y, front), y), _villa_v(_w(span.x, front), y),
			Vector3.DOWN if underside else Vector3.UP, col)


func _villa_round(ring: PackedVector2Array, corner: int, first: float, top: float, look: Dictionary, row: Dictionary) -> void:
	var radius := float(row.get("radius", 1.45))
	var depth := float(row.get("depth", radius))
	var steps := clampi(int(row.get("segments", 8)), 6, 8)
	var arc: String = row.get("arc", "half")
	var centre := _w(_front_w * float(row.get("u", 0.5)), -0.08)
	var start := _a
	var angle := PI
	var right := _b
	var inside := Vector2.ZERO
	var ends := PackedVector2Array()
	if corner >= 0:
		var vertex := ring[corner]
		var before := ring[posmod(corner - 1, ring.size())]
		var after := ring[(corner + 1) % ring.size()]
		var incoming := (before - vertex).normalized()
		var outgoing := (after - vertex).normalized()
		if incoming.cross(outgoing) >= -0.05:
			return
		var quart := arc == "quarter"
		angle = absf(incoming.angle_to(outgoing))
		centre = vertex
		start = incoming
		inside = vertex + (incoming + outgoing).normalized() * 0.12
		if quart:
			var tangent := maxf(0.15, radius - depth)
			var inward := (incoming + outgoing).normalized() * tangent
			centre = vertex + inward
			start = incoming.rotated(PI * 0.5)
			angle = PI - angle
			ends.append(vertex + incoming * maxf(0.15, inward.dot(incoming)))
			ends.append(vertex + outgoing * maxf(0.15, inward.dot(outgoing)))
		else:
			angle = TAU - angle
		right = Vector2(-start.y, start.x)
	var walk := PackedVector2Array()
	for i in steps + 1:
		var t := angle * float(i) / steps
		walk.append(centre + start * (radius * cos(t)) + right * ((depth if corner < 0 else radius) * sin(t)))
	if not ends.is_empty():
		walk.insert(0, ends[0])
		walk.append(ends[1])
	var deck := walk.duplicate()
	if corner >= 0:
		deck.append(inside)
	deck = kit_ccw(deck)
	if Geometry2D.triangulate_polygon(deck).is_empty():
		return
	var slab := float(row.get("slab", 0.23))
	var floor_h: float = look["floor"]
	var finish: Color = Color(row.get("slab_color", look["wall"]))
	var rail: Color = Color(row.get("color", look["accent"]))
	for level in maxi(0, floori((top - first + 0.35) / floor_h)):
		if not _villa_level(level, row):
			continue
		var y := first + floor_h * level + float(row.get("lift", 0.08))
		_prism(deck, y - slab, y, finish, finish.darkened(0.08))
		_soffit(deck, y - slab, finish.darkened(0.22))
		_villa_guard(walk, y, float(row.get("parapet", 0.9)), int(row.get("pipes", 3)), rail)
		if y - slab < _g + 1.2:
			_collide(deck)


func _villa_guard(path: PackedVector2Array, y: float, h: float, pipes: int, col: Color) -> void:
	var inner := PackedVector2Array()
	if pipes == 0:
		for i in path.size():
			var before := (path[i] - path[maxi(0, i - 1)]).normalized()
			var after := (path[mini(path.size() - 1, i + 1)] - path[i]).normalized()
			if i == 0:
				before = after
			if i == path.size() - 1:
				after = before
			var sum := before + after
			inner.append(path[i] + Vector2(-sum.y, sum.x) * (0.12 / maxf(0.4, 1.0 + before.dot(after))))
		for i in [0, path.size() - 1]:
			var dir := (path[i] - path[1 if i == 0 else i - 1]).normalized()
			_wall(path[i], inner[i], y, y + h, dir, col)
	for i in range(1, path.size()):
		var a := path[i - 1]
		var b := path[i]
		var along := (b - a).normalized()
		var out := Vector2(along.y, -along.x)
		if pipes == 0:
			_wall(a, b, y, y + h, out, col)
			_wall(inner[i - 1], inner[i], y, y + h, -out, col.darkened(0.08))
			_quad(_villa_v(a, y + h), _villa_v(b, y + h), _villa_v(inner[i], y + h),
					_villa_v(inner[i - 1], y + h), Vector3.UP, col.lightened(0.08))
			continue
		var bands := 1 if pipes == 1 else clampi(pipes, 3, 4)
		for j in bands:
			var rail_y := y + h if bands == 1 else y + lerpf(0.25, h, float(j) / (bands - 1))
			_wall(a, b, rail_y - 0.038, rail_y + 0.038, out, col)
			_wall(a, b, rail_y - 0.038, rail_y + 0.038, -out, col)
		var count := maxi(1, ceili(a.distance_to(b) / 2.2))
		for j in count:
			var p := a.lerp(b, (j + 0.5) / count)
			_beam(_villa_v(p, y), _villa_v(p, y + h + 0.035), 0.064, col, false)


func _villa_ground(width: float, foot: float, first: float, spec: Dictionary, look: Dictionary) -> void:
	for shop: Array in spec.get("shops", []):
		var span := Vector2(width * float(shop[0]), width * float(shop[1]))
		var bays := maxi(1, roundi((span.y - span.x) / 1.35))
		var pitch := (span.y - span.x) / bays
		for i in bays:
			var u := span.x + (i + 0.5) * pitch
			var half := pitch * 0.5 - 0.04
			var head := foot + float(shop[3])
			kit_shop_pane(u, _villa_shop_foot(u, foot + float(shop[2]), head, half), head, half, look["frame"], PAL_GLASS_STEEL)
	for row: Array in spec.get("canopy", []):
		kit_canopy(width * float(row[0]), foot + float(row[2]), width * float(row[1]) * 0.5, float(row[3]), Color(row[4]), look["wall"])
	for row: Array in spec.get("awnings", []):
		var span := Vector2(width * float(row[0]), width * float(row[1]))
		var y := foot + float(row[2])
		var depth := float(row[3])
		var col := Color(row[4])
		var normal := (Vector3.UP * depth + _villa_v(_b, 0.0) * 0.33).normalized()
		_quad(_villa_v(_w(span.x, -0.01), y), _villa_v(_w(span.y, -0.01), y),
				_villa_v(_w(span.y, depth), y - 0.33), _villa_v(_w(span.x, depth), y - 0.33), normal, col)
		_wall(_w(span.x, depth), _w(span.y, depth), y - 0.51, y - 0.33, _b, col.darkened(0.08))
	if spec.has("door"):
		var row: Array = spec["door"]
		var u := width * float(row[0])
		var h := float(row[2])
		var reach := float(row[3])
		var col := Color(row[4])
		var height := minf(2.32, maxf(1.9, first - foot - h - 0.16))
		var half := float(row[1]) * 0.5
		var sill := foot + h
		if not _fp_local.is_empty():
			sill = _fp_unit_sill(Vector2(u - half, u + half), sill, sill + height, first, "door", 0.0)
		kit_door(u, sill, height, half, look["frame"], PAL_GLASS_DARK)
		if h > 0.05 and reach > 0.05:
			var stairs := kit_stair_flight(_w(u, reach), _w(u, -0.035), foot + (sill - (foot + h)), sill,
					float(row[1]) + 0.28, maxi(1, roundi(h / 0.17)), col, StairSide.CLOSED, StairSide.CLOSED)
			_collide(stairs["plan"])


## Where a shop pane's foot stands: `foot`, or higher where the pavement in front of it is higher.
func _villa_shop_foot(u: float, foot: float, head: float, half: float) -> float:
	if _fp_local.is_empty() or half <= 0.11:
		return foot
	return _fp_band_sill(Vector2(u - half + 0.11, u + half - 0.11), foot + 0.09, head - 0.11, head) - 0.09


func _villa_ivy(width: float, foot: float, top: float, row: Array) -> void:
	var span := Vector2(width * float(row[0]), width * float(row[1]))
	var low := foot + float(row[2])
	var high := minf(top - 0.12, foot + float(row[3]))
	var col := Color(row[4])
	var count := maxi(3, ceili((span.y - span.x) / 0.42))
	var a := Vector2(span.x, low + 0.55)
	var b := Vector2(span.x, high - 0.5)
	for i in range(1, count + 1):
		var u := lerpf(span.x, span.y, float(i) / count)
		var c := Vector2(u, low + 0.49 + sin(i * 2.1) * 0.39)
		var d := Vector2(u, high - 0.46 + cos(i * 1.8) * 0.39)
		var split := lerpf(a.y, b.y, 0.46 + sin(i * 1.2) * 0.14)
		var next_split := lerpf(c.y, d.y, 0.46 + sin((i + 1) * 1.2) * 0.14)
		_ktri(a.x, a.y, c.x, c.y, a.x, split, 0.10, col.darkened(0.04 * (i % 4)))
		_ktri(a.x, split, c.x, c.y, c.x, next_split, 0.10, col.darkened(0.02 * (i % 4)))
		_ktri(a.x, split, c.x, next_split, b.x, b.y, 0.10, col.lightened(0.02 * (i % 4)))
		_ktri(b.x, b.y, c.x, next_split, d.x, d.y, 0.10, col.lightened(0.035 * (i % 4)))
		a = c
		b = d


func _villa_v(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)


func _villa_roof(ring: PackedVector2Array, y: float, look: Dictionary, spec: Dictionary, mapped: Dictionary,
		terrace := true) -> void:
	var over := float(spec.get("eaves", 0.14))
	var thick := float(spec.get("thickness", 0.22))
	var col: Color = look["roof"]
	var outline := _ring_out(ring, over)
	_prism(outline, y, y + thick, Color(spec.get("fascia", col.darkened(0.13))), Color.TRANSPARENT)
	_soffit(outline, y, col.darkened(0.17))
	var top := y + thick
	var hip := float(spec.get("hip", 0.0))
	var slopes: Array[bool] = []
	for i in ring.size():
		slopes.append(hip > 0.0 or _mf_open(ring[i], ring[(i + 1) % ring.size()], mapped.get("open", [])))
	var rise := hip if hip > 0.0 else float(mapped.get("rise", 0.0))
	var ridge := _mf_slope_ring(outline, slopes, float(spec.get("inset", rise * 1.43))) if rise > 0.0 else PackedVector2Array()
	if ridge.is_empty():
		_cap(outline, top, col)
		ridge = outline
		rise = 0.0
		var seam_pitch := float(spec.get("seams", 0.0))
		if seam_pitch > 0.0:
			_villa_roof_seams(outline, top, seam_pitch, col.darkened(0.15))
	else:
		_mf_roof_faces(outline, ridge, slopes, top, top + rise, look)
	for row: Array in spec.get("fixtures", []):
		_villa_roof_fixture(ring, outline, ridge, top, rise, row)
	if terrace and rise == 0.0:
		_villa_terrace(ring, top, spec, look)
	if spec.has("drum"):
		_villa_drum(ring, top, col, spec["drum"])
	if look.has("flues"):
		_mf_flues(ring, top + rise, int(look["flues"]), look)


func _villa_terrace(ring: PackedVector2Array, y: float, spec: Dictionary, look: Dictionary) -> void:
	var rails: Variant = spec.get("rails", false)
	if rails is Array or rails == true:
		var inset := _ring_out(ring, -0.10)
		for i in ring.size():
			var j := (i + 1) % ring.size()
			if (rails is bool and rails) or (rails is Array and _mf_edge_at(ring[i], ring[j], rails)):
				_villa_guard(PackedVector2Array([inset[i], inset[j]]), y, 0.98, 3, look["accent"])
	for key: String in ["hut", "pergola"]:
		if not spec.has(key):
			continue
		var row: Array = spec[key]
		var plan := _villa_roof_frame(ring, row)
		if not Array(plan).all(func(p: Vector2) -> bool: return Geometry2D.is_point_in_polygon(p, ring)):
			continue
		var h := float(row[4])
		if key == "hut":
			_prism(plan, y, y + h, Color(row[5]) if row.size() > 5 else look["wall"], look["roof"])
			continue
		var col: Color = look["accent"]
		for i in 4:
			var a := _villa_v(plan[i], y + h)
			var b := _villa_v(plan[(i + 1) % 4], y + h)
			_beam(_villa_v(plan[i], y), a, 0.13, col, false)
			_beam(a, b, 0.16, col, false)
		var bars := maxi(2, roundi(plan[0].distance_to(plan[1]) / 0.66))
		for i in range(1, bars):
			var t := float(i) / bars
			_beam(_villa_v(plan[0].lerp(plan[1], t), y + h + 0.04),
					_villa_v(plan[3].lerp(plan[2], t), y + h + 0.04), 0.105, col, false)


## Solid terrace edges can be anchored near successive setback rings.
func _villa_parapet(ring: PackedVector2Array, y: float, edges: Array, col: Color) -> void:
	var inset := _ring_out(ring, -0.12)
	for i in ring.size():
		var j := (i + 1) % ring.size()
		if _mf_edge_at(ring[i], ring[j], edges):
			_villa_guard(PackedVector2Array([inset[i], inset[j]]), y, 1.0, 0, col)


func _villa_roof_axis(ring: PackedVector2Array) -> Vector2:
	var axis := Vector2.ZERO
	for i in ring.size():
		var edge := ring[(i + 1) % ring.size()] - ring[i]
		if edge.length_squared() > axis.length_squared():
			axis = edge
	return axis.normalized()


func _villa_roof_frame(ring: PackedVector2Array, row: Array) -> PackedVector2Array:
	var centre := Vector2(row[0], row[1])
	var axis := Vector2.from_angle(deg_to_rad(float(row[7]))) if row.size() > 7 else _villa_roof_axis(ring)
	axis *= float(row[2])
	var side := Vector2(-axis.y, axis.x).normalized() * float(row[3])
	return PackedVector2Array([centre - axis - side, centre + axis - side, centre + axis + side, centre - axis + side])


func _villa_roof_fixture(plan: PackedVector2Array, outline: PackedVector2Array, ridge: PackedVector2Array,
		y: float, rise: float, row: Array) -> void:
	var box := _villa_roof_frame(plan, row)
	if not Array(box).all(func(p: Vector2) -> bool: return Geometry2D.is_point_in_polygon(p, plan)):
		return
	var col := Color(row[5])
	var low := INF
	var high := -INF
	for p in box:
		var surface := _mf_roof_y(p, outline, ridge, y, rise)
		low = minf(low, surface)
		high = maxf(high, surface)
	var head := high + float(row[4])
	_prism(box, low - 0.08, head, col, col.darkened(0.17))
	if row.size() > 6 and row[6] == "skylight":
		var glazing := _ring_out(box, -0.095)
		_mode = M_GLASS
		_cap(glazing, head + 0.042, Color("#566b7a"))
		_mode = M_STONE


func _villa_roof_seams(ring: PackedVector2Array, y: float, pitch: float, col: Color) -> void:
	var axis := _villa_roof_axis(ring)
	var side := Vector2(-axis.y, axis.x)
	var origin := ring[0]
	var bounds := Rect2()
	for p in ring:
		var d := p - origin
		bounds = bounds.expand(Vector2(d.dot(axis), d.dot(side)))
	var inset := _ring_out(ring, -0.14)
	var spacing := maxf(0.6, pitch)
	for i in range(1, ceili(bounds.size.x / spacing)):
		var p := origin + axis * (bounds.position.x + i * spacing)
		var start := p + side * (bounds.position.y - 0.1)
		var end := p + side * (bounds.end.y + 0.1)
		for strip: PackedVector2Array in Geometry2D.intersect_polyline_with_polygon(PackedVector2Array([start, end]), inset):
			if strip.size() != 2 or strip[0].distance_to(strip[1]) < 0.1:
				continue
			var lip := axis * 0.027
			_quad(_villa_v(strip[0] - lip, y + 0.022), _villa_v(strip[1] - lip, y + 0.022),
					_villa_v(strip[1] + lip, y + 0.022), _villa_v(strip[0] + lip, y + 0.022), Vector3.UP, col)


func _villa_drum(ring: PackedVector2Array, y: float, col: Color, row: Array) -> void:
	var box := _villa_roof_frame(ring, row)
	var rise := float(row[4])
	var shoulder := float(row[5])
	var steps := 8
	if row.size() < 7 or row[6] == "half-drum":
		# A metal-clad half ellipse in plan, the upright drum above the corner shop.
		var centre := box[0].lerp(box[1], 0.5)
		var axis := (box[1] - box[0]) * 0.5
		var side := box[3] - box[0]
		var drum := PackedVector2Array()
		for i in steps + 1:
			var t := PI * i / steps
			drum.append(centre + axis * cos(t) + side * sin(t))
		drum = kit_ccw(drum)
		_prism(drum, y, y + shoulder + rise, col, col.lightened(0.09))
		for i in drum.size():
			var a := drum[i]
			var b := drum[(i + 1) % drum.size()]
			var width := kit_front_out(a, b, _out(drum, a, b))
			kit_standing_seam(0.025, width - 0.025, y, y + shoulder + rise - 0.12, col, 0.54, 0.06)
		return
	# A barrel in elevation, with closed end fans and a curb beneath the spring line.
	_prism(box, y, y + shoulder, col, Color.TRANSPARENT)
	var axis := (box[1] - box[0]).normalized()
	for i in steps:
		var lo := PI * i / steps
		var hi := PI * (i + 1) / steps
		var t0 := 0.5 - cos(lo) * 0.5
		var t1 := 0.5 - cos(hi) * 0.5
		var h0 := y + shoulder + rise * sin(lo)
		var h1 := y + shoulder + rise * sin(hi)
		var a := _villa_v(box[0].lerp(box[3], t0), h0)
		var b := _villa_v(box[1].lerp(box[2], t0), h0)
		var c := _villa_v(box[1].lerp(box[2], t1), h1)
		var d := _villa_v(box[0].lerp(box[3], t1), h1)
		var n := (d - a).cross(b - a).normalized()
		_quad(a, b, c, d, n, col.lightened(0.035 * (i % 2)))
		var left := _villa_v((box[0] + box[3]) * 0.5, y + shoulder)
		var right := _villa_v((box[1] + box[2]) * 0.5, y + shoulder)
		_tri(left, a, d, -_villa_v(axis, 0.0), col, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, -1.0)
		_tri(right, b, c, _villa_v(axis, 0.0), col, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, -1.0)


func _villa_pavilion(ring: PackedVector2Array, g: float, top: float, look: Dictionary, spec: Dictionary) -> void:
	var base := g + float(spec.get("base", 0.58))
	var head := top - 0.23
	var frame: Color = look["frame"]
	var glass := Color(spec.get("color", PAL_GLASS_STEEL))
	var wall: Color = look["wall"]
	_prism(ring, g - 0.4, base, wall, Color.TRANSPARENT)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		_wall(a, b, base, top, _b, frame)
		if width < 0.17:
			continue
		var num := maxi(1, roundi(width / float(spec.get("pane", 1.25))))
		for k in num:
			var pitch := width / num
			var u := (k + 0.5) * pitch
			var half := pitch * 0.5 - 0.018
			kit_shop_pane(u, _villa_shop_foot(u, base, head, half), head, half, frame, glass, Color("#ad8360"))
		kit_ledge(0.01, width - 0.01, base - 0.09, 0.09, frame, 0.085)
	var roof := {"eaves": spec.get("eaves", 0.22), "thickness": 0.26}
	_villa_roof(ring, top, look, roof.merged(look["villa"].get("roof", {}), true), {})
