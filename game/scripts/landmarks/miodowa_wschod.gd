extends "res://scripts/landmarks/shared.gd"
## Miodowa east. Roof breaklines are fitted in street coordinates to the one-metre survey.
## Heights in the builders are metres above each outline's lowest surveyed ground.

const MW_AXIS := Vector2(0.856, 0.517)
const MW_GLASS := Color("#454951")
const MW_CREAM := Color("#f1e9da")
const MW_COPPER := Color("#7fa58f")
const MW_DORMER := Color("#83928a")
const MW_BR_WALL := Color("#f0e3bd")
const MW_BR_PINK := Color("#d99c8d")
const MW_BR_STONE := Color("#aaa598")
const MW_BR_LEAD := Color("#565c5a")
const MW_BR_YARD := Color("#d9b98a")
const MW_BR_TILE := Color("#a8513f")
const MW_SZ_WHITE := Color("#f2efe6")
const MW_SZ_TILE := Color("#b9553d")
const MW_ML_CREAM := Color("#ece6d8")
const MW_ML_TILE := Color("#b5503a")
const MW_BK_WALL := Color("#e3d3c4")
const MW_ROOF_MODE := 0.3  # rynek_houses.gd RH_ROOF_MODE
const MW_OLD_TILE := Color("#96584a")
const MW_BK_TILE := Color("#b4553f")
const MW_BK_SAND := Color("#cdb58f")
const MW_SR_STONE := Color("#e9e7e1")
const MW_SR_METAL := Color("#aeb9c1")
const MW_SR_GLASS := Color("#202931")
const MW_SR_ORIGIN := Vector2(-802.2, -1371.5)

# b1853 is unnamed and absent from the sector index's site_parts.
const MW_SR_OUTLINE := [
	-784.5, -1457.3, -779.9, -1454.4, -780.1, -1454.2, -766.5, -1445.8,
	-769.1, -1440.1, -771.1, -1441.0, -772.5, -1437.9, -770.5, -1437.0,
	-773.0, -1431.3, -773.5, -1431.6, -773.8, -1430.8, -774.8, -1431.2,
	-776.0, -1428.4, -775.1, -1428.0, -775.4, -1427.2, -774.9, -1427.0,
	-775.5, -1425.5, -777.5, -1426.3, -779.1, -1422.7, -777.1, -1421.8,
	-779.9, -1415.5, -781.3, -1416.1, -782.9, -1412.5, -781.5, -1411.9,
	-784.4, -1405.6, -785.8, -1406.1, -787.4, -1402.5, -786.0, -1401.9,
	-788.9, -1395.5, -790.3, -1396.1, -791.9, -1392.5, -790.5, -1391.9,
	-791.2, -1390.4, -791.8, -1390.7, -792.6, -1389.5, -793.5, -1390.0,
	-795.1, -1387.3, -794.2, -1386.8, -794.9, -1385.5, -794.1, -1385.0,
	-797.3, -1379.7, -799.2, -1380.8, -801.0, -1377.9, -799.1, -1376.8,
	-802.2, -1371.5, -811.8, -1377.2, -811.5, -1377.6, -814.4, -1379.4,
	-814.7, -1378.9, -815.3, -1379.3, -815.8, -1379.6, -815.7, -1379.8,
	-817.4, -1380.9, -817.1, -1381.4, -820.1, -1383.1, -820.4, -1382.7,
	-826.3, -1386.2, -818.5, -1399.3, -807.8, -1392.9, -807.6, -1393.1,
	-807.3, -1392.9, -805.1, -1396.5, -805.7, -1396.9, -805.4, -1397.6,
	-812.2, -1401.7, -792.8, -1433.8, -789.8, -1432.5, -789.4, -1433.4,
	-788.8, -1433.2, -786.9, -1437.5, -787.5, -1437.7, -785.3, -1442.5,
	-790.6, -1445.5, -783.9, -1456.6, -784.7, -1457.1,
]


func _find_miodowa_wschod() -> void:
	_mw_register("senatorska_srebrny", _pts(MW_SR_OUTLINE), "b1853")
	_mw_register("branickich", _landmark_near("Pałac Branickich", Vector2(-852.0, -1425.0), 60.0), "", [Vector2(-846.85, -1430.49)])
	_mw_register("szaniawski", _landmark("Pałac Szaniawskich"))
	_mw_register("mlodziejowski", _landmark("Pałac Młodziejowskiego"), "", [Vector2(-901.58, -1485.11)])
	_mw_register("biskupow_krakowskich", _landmark("Pałac Biskupów Krakowskich"), "b822",
			[Vector2(-831.85, -1342.59)])


func _mw_register(key: String, raw: PackedVector2Array, photo := "", runs: Array = []) -> void:
	if raw.size() < 3:
		return
	var zone: Array = [raw]
	var centre := _centre(raw)
	if not Geometry2D.is_point_in_polygon(centre, raw):
		runs.append(centre)
	# The renderer identifies each outlying laser run by its bounds centre.
	for at: Vector2 in runs:
		if not Geometry2D.is_point_in_polygon(at, raw):
			zone.append(_box_poly(Rect2(at - Vector2.ONE * 0.35, Vector2.ONE * 0.7)))
	_add_site(key, zone)
	sites[-1]["raw"] = raw
	if not photo.is_empty():
		sites[-1]["replaces_photo_front"] = photo


func _build_miodowa_wschod(site: Dictionary) -> void:
	var raw: PackedVector2Array = site["raw"]
	_g = _ground_under(raw)
	_mode = M_STONE
	match site["key"]:
		"senatorska_srebrny":
			_mw_srebrny()
		"branickich":
			_mw_branickich(raw)
		"szaniawski":
			_mw_szaniawski(raw)
		"mlodziejowski":
			_mw_mlodziejowski(raw)
		"biskupow_krakowskich":
			_mw_biskupow(raw)
	_collide(raw)


func _mw_frame(origin: Vector2, axis := MW_AXIS) -> void:
	_o = origin
	_a = axis.normalized()
	_b = Vector2(_a.y, -_a.x)


func _mw_plan(raw: PackedVector2Array, corners: Array = []) -> PackedVector2Array:
	var ring := PackedVector2Array()
	if corners.is_empty():
		for p in raw:
			ring.append(_local(p))
	else:
		for i: int in corners:
			ring.append(_local(raw[i]))
	return ring


func _mw_rect(u0: float, v0: float, u1: float, v1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1), Vector2(u0, v1)])


# Each pitch carries its plan and its surveyed plane y = dx*u + dz*v + intercept.
func _mw_patch(patches: Array, poly: PackedVector2Array, plane: Vector3, colour: Color) -> void:
	patches.append({"plan": poly, "plane": plane, "colour": colour})


func _mw_flat(patches: Array, poly: PackedVector2Array, y: float, colour: Color) -> void:
	_mw_patch(patches, poly, Vector3(0, 0, y), colour)


# Opposite equal points in the crown make a ridge. A four-corner crown gives a truncated hip.
func _mw_hip(patches: Array, eaves: PackedVector2Array, crown: PackedVector2Array,
		eave: float, ridge: float, colour: Color) -> void:
	for i in 4:
		var j := (i + 1) % 4
		var a := eaves[i]
		var b := eaves[j]
		var inward := Vector2(-(b - a).y, (b - a).x).normalized()
		var run := inward.dot(crown[i] - a)
		if run < 0.02:  # Full-height gable at this end.
			continue
		var gradient := inward * ((ridge - eave) / run)
		var plane := Vector3(gradient.x, gradient.y, eave - gradient.dot(a))
		if absf(_mw_y(plane, crown[j]) - ridge) > 0.006:
			_mw_facet(patches, a, b, crown[i], Vector3(eave, eave, ridge), colour)
			_mw_facet(patches, b, crown[j], crown[i], Vector3(eave, ridge, ridge), colour)
		else:
			var face := PackedVector2Array([a, b, crown[j]])
			if crown[i].distance_to(crown[j]) > 0.02:
				face.append(crown[i])
			_mw_patch(patches, face, plane, colour)
	if crown[0].distance_to(crown[3]) > 0.02 and crown[0].distance_to(crown[1]) > 0.02:
		_mw_flat(patches, crown, ridge, colour)


func _mw_range(patches: Array, bounds: Rect2, heights: Vector2, ends: Vector2, along_u: bool,
		colour: Color) -> void:
	var a := bounds.position
	var b := bounds.end
	var m := bounds.get_center()
	var r0 := Vector2(a.x + ends.x, m.y) if along_u else Vector2(m.x, a.y + ends.x)
	var r1 := Vector2(b.x - ends.y, m.y) if along_u else Vector2(m.x, b.y - ends.y)
	var ridge := PackedVector2Array([r0, r1, r1, r0] if along_u else [r0, r0, r1, r1])
	_mw_hip(patches, _mw_rect(a.x, a.y, b.x, b.y), ridge, heights.x, heights.y, colour)


func _mw_facet(patches: Array, a: Vector2, b: Vector2, c: Vector2, y: Vector3, colour: Color) -> void:
	var u := b - a
	var v := c - a
	var det := u.cross(v)
	var dx := ((y.y - y.x) * v.y - (y.z - y.x) * u.y) / det
	var dz := (u.x * (y.z - y.x) - v.x * (y.y - y.x)) / det
	_mw_patch(patches, kit_ccw(PackedVector2Array([a, b, c])), Vector3(dx, dz, y.x - dx * a.x - dz * a.y), colour)


func _mw_cross_gable(patches: Array, centre: float, half_width: float, eave: float,
		stations: Array[Vector2], colour: Color) -> void:
	for i in stations.size() - 1:
		var first := stations[i]
		var last := stations[i + 1]
		var ridge0 := Vector2(centre, first.x)
		var ridge1 := Vector2(centre, last.x)
		for sign_u: float in [-1.0, 1.0]:
			var edge0 := ridge0 + Vector2(half_width * sign_u, 0)
			var edge1 := ridge1 + Vector2(half_width * sign_u, 0)
			_mw_facet(patches, edge0, edge1, ridge0, Vector3(eave, eave, first.y), colour)
			_mw_facet(patches, edge1, ridge1, ridge0, Vector3(eave, last.y, first.y), colour)


func _mw_y(plane: Vector3, p: Vector2) -> float:
	return plane.x * p.x + plane.y * p.y + plane.z


# Clips the higher pitch to the part of its plane that actually covers the lower pitch.
func _mw_half_plane(poly: PackedVector2Array, plane: Vector3) -> PackedVector2Array:
	var result := PackedVector2Array()
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var da := _mw_y(plane, a)
		var db := _mw_y(plane, b)
		if da >= 0.0:
			result.append(a)
		if (da < 0.0) != (db < 0.0):
			result.append(a.lerp(b, da / (da - db)))
	return result


func _mw_cut_hole(poly: PackedVector2Array, mask: PackedVector2Array) -> Array[PackedVector2Array]:
	# Clipper returns a reversed ring for a hole. Split the convex mask into half-planes
	# so the visible pieces have simple boundaries even when a higher roof is wholly inside.
	var remainder: Array[PackedVector2Array] = [poly]
	var visible: Array[PackedVector2Array] = []
	for i in mask.size():
		var a := mask[i]
		var b := mask[(i + 1) % mask.size()]
		var n := Vector2(a.y - b.y, b.x - a.x).normalized()
		var half := Vector3(n.x, n.y, -n.dot(a))
		var next: Array[PackedVector2Array] = []
		for piece in remainder:
			var outside := _mw_half_plane(piece, -half)
			var inside := _mw_half_plane(piece, half)
			if outside.size() >= 3:
				visible.append(outside)
			if inside.size() >= 3:
				next.append(inside)
		remainder = next
	return visible


func _mw_subtract(poly: PackedVector2Array, mask: PackedVector2Array) -> Array[PackedVector2Array]:
	var pieces := Geometry2D.clip_polygons(poly, mask)
	for p in pieces:
		if Geometry2D.is_polygon_clockwise(p):
			var split: Array[PackedVector2Array] = []
			var triangles := Geometry2D.triangulate_polygon(poly)
			for i in range(0, triangles.size(), 3):
				var tri := PackedVector2Array([poly[triangles[i]], poly[triangles[i + 1]], poly[triangles[i + 2]]])
				split.append_array(_mw_cut_hole(tri, kit_ccw(mask)))
			return split
	return pieces


func _mw_top(patches: Array, p: Vector2) -> Vector3:
	var best := -INF
	var plane := Vector3(0, 0, -INF)
	for patch: Dictionary in patches:
		if Geometry2D.is_point_in_polygon(p, patch["plan"]):
			var candidate: Vector3 = patch["plane"]
			var y := _mw_y(candidate, p)
			if y > best:
				best = y
				plane = candidate
	return plane


func _mw_point(p: Vector2, y: float) -> Vector3:
	var w := _wl(p)
	return Vector3(w.x, _g + y, w.y)


func _mw_roofs(key: String, outline: PackedVector2Array, patches: Array) -> void:
	_mode = M_STONE
	for i in patches.size():
		var patch: Dictionary = patches[i]
		var plane: Vector3 = patch["plane"]
		var pieces := Geometry2D.intersect_polygons(outline, patch["plan"])
		for j in patches.size():
			if i == j or pieces.is_empty():
				continue
			var other: Dictionary = patches[j]
			var higher: Vector3 = other["plane"] - plane
			if higher.length_squared() < 0.000001 and j > i:
				continue
			var mask := _mw_half_plane(other["plan"], higher)
			if mask.size() < 3:
				continue
			var next: Array[PackedVector2Array] = []
			for piece in pieces:
				next.append_array(_mw_subtract(piece, mask))
			pieces = next
		for piece in pieces:
			_mw_roof_face(piece, plane, patch["colour"])
			_mw_roof_walls(key, outline, piece, plane, patches)
			if patch["colour"] == MW_SR_METAL:
				_mw_seams(piece, plane)


func _mw_roof_face(plan: PackedVector2Array, plane: Vector3, colour: Color) -> void:
	var gradient := _a * plane.x + _b * plane.y
	var normal := Vector3(-gradient.x, 1, -gradient.y).normalized()
	var triangles := Geometry2D.triangulate_polygon(plan)
	var keep := _mode
	if colour in [MW_BR_TILE, MW_SZ_TILE, MW_ML_TILE, MW_BK_TILE]:
		_mode = MW_ROOF_MODE  # the shader's tile courses, as on the houses beside
		colour = colour.lerp(MW_OLD_TILE, 0.32)
	for i in range(0, triangles.size(), 3):
		var a := plan[triangles[i]]
		var b := plan[triangles[i + 1]]
		var c := plan[triangles[i + 2]]
		if absf((b - a).cross(c - a)) > 0.0003:
			_tri(_mw_point(a, _mw_y(plane, a)), _mw_point(b, _mw_y(plane, b)),
					_mw_point(c, _mw_y(plane, c)), normal, colour, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_mode = keep


func _mw_roof_walls(key: String, outline: PackedVector2Array, plan: PackedVector2Array,
		plane: Vector3, patches: Array, wall_base := -0.6) -> void:
	for i in plan.size():
		var a := plan[i]
		var b := plan[(i + 1) % plan.size()]
		if a.distance_squared_to(b) < 0.0025:
			continue
		var out := _out(plan, a, b)
		var midpoint := (a + b) * 0.5
		var probe := midpoint + out * 0.004
		var exterior := false
		for j in outline.size():
			var nearest := Geometry2D.get_closest_point_to_segment(midpoint, outline[j], outline[(j + 1) % outline.size()])
			if midpoint.distance_squared_to(nearest) < 0.000001:
				exterior = true
				break
		var under := Vector3(0, 0, wall_base) if exterior else _mw_top(patches, probe)
		if not is_finite(under.z):
			continue
		var lo0 := _mw_y(under, a)
		var lo1 := _mw_y(under, b)
		var hi0 := _mw_y(plane, a)
		var hi1 := _mw_y(plane, b)
		if maxf(hi0 - lo0, hi1 - lo1) < 0.10:
			continue
		var world_out := _a * out.x + _b * out.y
		var col := _mw_wall_colour(key, midpoint, out)
		if key == "biskupow_krakowskich" and exterior and _mw_bishop_street(midpoint, out):
			var ground_top := 5.05 if out.y > 0.6 else 4.90
			_mw_trapezoid(a, b, world_out, Vector2(lo0, lo1), Vector2(ground_top, ground_top), MW_BK_SAND)
			lo0 = ground_top
			lo1 = ground_top
		_mw_trapezoid(a, b, world_out, Vector2(lo0, lo1), Vector2(hi0, hi1), col)


func _mw_trapezoid(a: Vector2, b: Vector2, out: Vector2, low: Vector2, high: Vector2, col: Color) -> void:
	var normal := Vector3(out.x, 0, out.y)
	var uv := Vector2(-1, -1)
	if high.x > low.x + 0.014:
		_tri(_mw_point(a, low.x), _mw_point(b, low.y), _mw_point(a, high.x), normal, col, uv, uv, uv, -1.0)
	if high.y > low.y + 0.014:
		_tri(_mw_point(a, high.x), _mw_point(b, low.y), _mw_point(b, high.y), normal, col, uv, uv, uv, -1.0)


func _mw_wall_colour(key: String, p: Vector2, out: Vector2) -> Color:
	match key:
		"branickich":
			return MW_BR_WALL if _mw_bran_street(p, out) else MW_BR_YARD
		"szaniawski":
			return MW_SZ_WHITE
		"mlodziejowski":
			return MW_ML_CREAM
		"biskupow_krakowskich":
			return MW_BK_WALL if _mw_bishop_street(p, out) else MW_ML_CREAM
	return MW_SR_STONE


# Narrow raised standing seams in the steepest direction of each polygon.
func _mw_seams(plan: PackedVector2Array, plane: Vector3) -> void:
	var uphill := Vector2(plane.x, plane.y).normalized()
	if uphill.is_zero_approx():
		uphill = Vector2.DOWN
	var across := Vector2(uphill.y, -uphill.x)
	var left := INF
	var right := -INF
	for p in plan:
		left = minf(left, p.dot(across))
		right = maxf(right, p.dot(across))
	for k in range(ceili(left / 1.15), ceili(right / 1.15)):
		var offset := k * 1.15
		var hits: Array[float] = []
		for i in plan.size():
			var a := plan[i]
			var b := plan[(i + 1) % plan.size()]
			var x := a.dot(across)
			var y := b.dot(across)
			if (x < offset) != (y < offset):
				hits.append(a.lerp(b, (offset - x) / (y - x)).dot(uphill))
		hits.sort()
		for i in range(0, hits.size() - 1, 2):
			if hits[i + 1] - hits[i] < 0.24:
				continue
			var a := across * offset + uphill * (hits[i] + 0.08)
			var b := across * offset + uphill * (hits[i + 1] - 0.08)
			var side := across * 0.026
			var p := _mw_point(a, _mw_y(plane, a) + 0.062)
			var q := _mw_point(b, _mw_y(plane, b) + 0.062)
			for s: float in [-1.0, 1.0]:
				var l := a + side * s
				var r := b + side * s
				var u := _mw_point(l, _mw_y(plane, l))
				var v := _mw_point(r, _mw_y(plane, r))
				var n := (v - u).cross(p - u).normalized()
				_quad(u, v, q, p, n if n.y > 0.0 else -n, MW_SR_METAL.darkened(0.16 if s < 0 else 0.07))


func _mw_world(plan: PackedVector2Array) -> PackedVector2Array:
	var world := PackedVector2Array()
	for p in plan:
		world.append(_wl(p))
	return world


func _mw_front(ring: PackedVector2Array, i: int) -> float:
	var a := ring[i]
	var b := ring[(i + 1) % ring.size()]
	return kit_front_out(a, b, _out(ring, a, b))


func _mw_cols(width: float, count: int, half_window: float, surround := 0.0) -> Array:
	var margin := maxf(half_window + surround + 0.35, width * 0.5 / count)
	return _spread(margin, width - margin, count) if width > margin * 2.0 else []


func _mw_sills(rows: Array) -> Array:
	return rows.map(func(y: float) -> float: return _g + y)


func _mw_plain(width: float, count: int, rows: Array, window_w: float, window_h: float,
		trim: Color = Color.TRANSPARENT) -> void:
	var centres := _mw_cols(width, count, window_w * 0.5, 0.14 if trim.a > 0 else 0.0)
	if trim.a == 0.0:
		kit_panes(centres, _mw_sills(rows), window_w, window_h, MW_GLASS)
	else:
		kit_casements(centres, _mw_sills(rows), window_h, window_w * 0.5, trim, MW_GLASS, Bars.MULLION)


func _mw_cornice(width: float, eave: float, trim: Color, sturdy := false) -> void:
	if width < 0.8:
		return
	var y := _g + eave
	if sturdy:
		kit_cornice(0.52, width - 0.52, y - 0.29, trim, 0.28, 0.34)
	else:
		kit_ledge(0.13, width - 0.13, y - 0.28, 0.22, trim, 0.16)


func _mw_segment(u: float, hw: float, y: float, rise: float, wall: Color, coping: Color,
		depth := 0.56) -> void:
	var profile: Array[Vector2] = []
	for i in 9:
		var t := float(i) * 0.25 - 1.0
		profile.append(Vector2(u + hw * t, y + 0.10 + rise * sqrt(maxf(0.0, 1.0 - t * t))))
	kit_silhouette(profile, y, depth, wall, coping)


func _mw_vase(u: float, v: float, y: float, col: Color) -> void:
	_lbox(u, v, 0.23, 0.23, y - 0.10, y + 0.16, col)
	var at := _w(u, v)
	for band: Vector4 in [Vector4(0.16, 0.32, 0.13, 0.22), Vector4(0.32, 0.57, 0.22, 0.14),
			Vector4(0.57, 0.66, 0.14, 0.18)]:
		_frustum(_circle(at, band.z, 6), y + band.x, _circle(at, band.w, 6), y + band.y, col)
	_cap(_circle(at, 0.18, 6), y + 0.66, col.lightened(0.04))


enum MWDormer { BOX, GABLE, SCROLL, OVAL }


func _mw_dormer(patches: Array, l: Vector2, out: Vector2, size: Vector3,
		body: Color, roof: Color, kind: MWDormer, glass := MW_GLASS, panes := 1) -> void:
	var plane := _mw_top(patches, l)
	if not is_finite(plane.z):
		return
	var y := _g + _mw_y(plane, l)
	var at := _wl(l)
	var normal := _a * out.x + _b * out.y
	var along := Vector2(normal.y, -normal.x)
	var origin := _o
	var axis := _a
	var depth_axis := _b
	kit_front_out(at - along, at + along, normal)
	_o = at
	var hw := size.x * 0.5
	var back := -size.z
	var top := y + size.y
	var bottom := y - 0.26
	var back_top := top + (0.40 if kind == MWDormer.BOX else 0.0)
	var shell := _rect(0.0, back * 0.5, hw, -back * 0.5)
	_prism(shell, bottom, top, body, Color.TRANSPARENT)
	if kind != MWDormer.OVAL:
		kit_panes([0.0] if panes == 1 else [-hw * 0.43, hw * 0.43], [y + 0.18],
				hw * (1.38 if panes == 1 else 0.76), size.y - 0.36, glass, 0.073)
	if kind == MWDormer.BOX:
		_mw_dormer_pitch(hw, 0.03, back, top, back_top, roof)
		for s: float in [-1.0, 1.0]:
			var a := _w(s * hw, 0.0)
			var b := _w(s * hw, back)
			_tri(Vector3(a.x, top, a.y), Vector3(b.x, top, b.y), Vector3(b.x, back_top, b.y),
					Vector3(_a.x * s, 0, _a.y * s), body, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, -1.0)
	elif kind == MWDormer.OVAL:
		# The hood is a low copper arch and the oval is inset in a white stone surround.
		kit_face(0.05)
		_mw_segment(0.0, hw + 0.11, top - 0.04, hw * 0.58, body, roof, -back)
		kit_cartouche(0.0, y + 0.11, hw * 1.65, size.y - 0.16, body.darkened(0.12))
		kit_face(0.12)
		_mode = _lit(0.0, y)
		kit_cartouche(0.0, y + 0.21, hw * 1.29, size.y - 0.36, glass)
		_mode = M_STONE
	else:
		var peak := top + hw * 0.55
		kit_pediment(0.0, hw + 0.12, top - 0.015, peak - top, body, roof, 0.14, body.darkened(0.12), 0.11)
		_mw_dormer_pitch(hw, 0.0, back, top, top, roof, peak)
		if kind == MWDormer.SCROLL:
			for s: float in [-1.0, 1.0]:
				kit_face(0.09)
				var roll: Array[Vector2] = [Vector2(s * hw, y + 0.79),
						Vector2(s * (hw + 0.25), y + 0.55), Vector2(s * (hw + 0.44), y + 0.24),
						Vector2(s * (hw + 0.67), y + 0.14)]
				if s < 0.0:
					roll.reverse()
				kit_silhouette(roll, y + 0.06, 0.30, body, body.darkened(0.09))
	_o = origin
	_a = axis
	_b = depth_axis
	kit_face(0.0)


func _mw_dormer_pitch(hw: float, front: float, back: float, y0: float, y1: float, col: Color,
		peak := -INF) -> void:
	var l := _w(-hw - 0.04, front)
	var r := _w(hw + 0.04, front)
	var lb := _w(-hw - 0.04, back)
	var rb := _w(hw + 0.04, back)
	var a := Vector3(l.x, y0, l.y)
	var b := Vector3(r.x, y0, r.y)
	var c := Vector3(rb.x, y1, rb.y)
	var d := Vector3(lb.x, y1, lb.y)
	if is_finite(peak):
		var f := _w(0.0, front)
		var k := _w(0.0, back)
		var p := Vector3(f.x, peak, f.y)
		var q := Vector3(k.x, peak, k.y)
		_mw_up_quad(a, p, q, d, col)
		_mw_up_quad(p, b, c, q, col)
	else:
		_mw_up_quad(a, b, c, d, col)


func _mw_up_quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
	var n := (b - a).cross(c - a).normalized()
	_quad(a, b, c, d, n if n.y >= 0.0 else -n, col)


func _mw_rooflight(patches: Array, p: Vector2, size: Vector2, frame: Color, glass: Color) -> void:
	var plane := _mw_top(patches, p)
	if not is_finite(plane.z):
		return
	var a := p - size * 0.5
	var b := p + size * 0.5
	var curb := _mw_rect(a.x, a.y, b.x, b.y)
	# The frame and the glass stay 3 cm apart measured across the pitch, also on a steep mansard.
	var up := Vector3(-(_a.x * plane.x + _b.x * plane.y), 1.0, -(_a.y * plane.x + _b.y * plane.y))
	for layer in 2:
		var inset := 0.12 * layer
		var lift := 0.10 + 0.03 * layer * up.length()
		var c := _mw_rect(a.x + inset, a.y + inset, b.x - inset, b.y - inset)
		_quad(_mw_point(c[0], _mw_y(plane, c[0]) + lift), _mw_point(c[1], _mw_y(plane, c[1]) + lift),
				_mw_point(c[2], _mw_y(plane, c[2]) + lift), _mw_point(c[3], _mw_y(plane, c[3]) + lift),
				up.normalized(), frame if layer == 0 else glass)
	for i in 4:
		var l := curb[i]
		var r := curb[(i + 1) % 4]
		var yl := _mw_y(plane, l)
		var yr := _mw_y(plane, r)
		var out := _out(curb, l, r)
		_mw_trapezoid(l, r, _a * out.x + _b * out.y, Vector2(yl - 0.04, yr - 0.04),
				Vector2(yl + 0.10, yr + 0.10), frame.darkened(0.12))


# Pałac Branickich. The street range and two hipped returns share valleys. The south
# pavilion has its own lower eave. The shallow central break is the courtyard portico.
func _mw_bran_street(p: Vector2, out: Vector2) -> bool:
	return (p.y < 1.0 and out.y < -0.6) or p.y > 57.4 or (p.y < 17.0 and (p.x > 48.0 and out.x > 0.6 \
			or p.x < 0.3 and out.x < -0.6))


func _mw_branickich(raw: PackedVector2Array) -> void:
	_mw_frame(raw[12])
	var plan := _mw_plan(raw, [12, 11, 10, 8, 6, 5, 4, 3, 0, 26, 25, 22, 21, 20, 19, 17, 16, 15, 14, 13])
	var world := _mw_world(plan)
	var roof: Array = []
	_mw_flat(roof, _mw_rect(-7, -1, 61, 60), 10.15, MW_BR_TILE)
	_mw_range(roof, Rect2(-0.65, -0.18, 60.70, 12.50), Vector2(10.9, 15.85), Vector2(6.0, 9.0), true, MW_BR_TILE)
	_mw_range(roof, Rect2(-3.8, 4.1, 13.1, 54.6), Vector2(10.75, 15.55), Vector2(0, 6.5), false, MW_BR_TILE)
	_mw_range(roof, Rect2(37.8, 4.0, 12.6, 54.9), Vector2(10.85, 15.68), Vector2(0, 6.5), false, MW_BR_TILE)
	_mw_range(roof, Rect2(49.8, 0, 10.45, 16.45), Vector2(10.15, 13.75), Vector2(4.8, 4.8), false, MW_BR_TILE)
	_mw_range(roof, Rect2(-6.4, 13.7, 6.2, 7.0), Vector2(10.2, 12.8), Vector2(2.0, 2.0), false, MW_BR_TILE)
	_mw_flat(roof, _mw_rect(19.5, 11.6, 26.7, 16.7), 10.9, MW_BR_TILE)
	_mw_roofs("branickich", plan, roof)
	kit_night("office_rows", 10.8)
	for i in world.size():
		var a := plan[i]
		var b := plan[(i + 1) % plan.size()]
		var p := (a + b) * 0.5
		var out := _out(plan, a, b)
		var street := _mw_bran_street(p, out)
		var width := _mw_front(world, i)
		if width < 1.45:
			continue
		var trim := MW_BR_PINK if street else Color("#b4aca0")
		var eave := 10.8 if p.x < 50.3 else 10.15
		_mw_cornice(width, eave, MW_CREAM, i == 0)
		kit_ledge(0.15, width - 0.15, _g + 1.0, 0.36, trim.darkened(0.18), 0.075)
		if i == 0:
			_mw_bran_miodowa(width)
		elif p.y > 15.0 and p.y < 17.4 and p.x > 20.0 and p.x < 26.0 and out.y > 0.7:
			_mw_bran_portico(width)
		else:
			var bays := maxi(1, roundi(width / (3.25 if street else 3.65)))
			var rows := [2.55, 6.25] if p.y < 45.0 else [1.72, 5.65]
			_mw_plain(width, bays, rows, 1.1, 1.91, trim if street else Color.TRANSPARENT)
			var axes := _mw_cols(width, bays, 0.55, 0.14)
			for k in range(1, axes.size(), 2 if street else 3):
				if float(axes[k]) - float(axes[k - 1]) > 2.0:
					kit_pilaster((float(axes[k]) + float(axes[k - 1])) * 0.5, _g + 1.38, _g + eave - 0.38, trim, 0.39, 0.115)
		if p.y > 57.4:
			_mw_vase(0.70, 0.02, _g + eave - 0.16, trim)
			_mw_vase(width - 0.70, 0.02, _g + eave - 0.16, trim)
	_mw_frame(raw[12])
	for u: float in [7.2, 18.4, 29.9, 41.6, 53.0]:
		_mw_dormer(roof, Vector2(u, 1.85), Vector2.UP, Vector3(1.7, 2.0, 2.7),
				MW_BR_STONE, MW_BR_LEAD, MWDormer.SCROLL)
	for u: float in [-0.9, 2.9, 6.6, 40.1, 44.2, 48.4]:
		_mw_dormer(roof, Vector2(u, 56.50), Vector2.DOWN, Vector3(1.32, 1.41, 2.30),
				MW_CREAM, MW_BR_TILE, MWDormer.GABLE)


## The street front: cream plaster, pink pilasters and frames only in the end and middle bays,
## a stone balustrade with groups of figures over a strip of tiles (photo of 2017, 3D view).
func _mw_bran_miodowa(width: float) -> void:
	var cols := _mw_cols(width, 21, 0.56, 0.23)
	for i in cols.size():
		var u: float = cols[i]
		var rich := i < 3 or i > 17 or (i > 7 and i < 13)
		if i == 10:
			kit_door(u, _g + 1.85, 3.7, 1.15, MW_BR_STONE, Color("#3a2c2a"), true)
		else:
			kit_casement(u, _g + 2.3, 2.75, 0.54, MW_BR_PINK, MW_GLASS, Bars.GRID)
		kit_casement(u, _g + 6.5, 2.1, 0.5, MW_CREAM, MW_GLASS, Bars.TEE, true, MW_BR_PINK)
		if i in [1, 8, 10, 12, 19]:
			kit_balcony(u, _g + 6.18, 0.95, Balcony.IRON, Color("#3d3b3a"), MW_BR_STONE, 0.62)
		if i < cols.size() - 1 and rich:
			kit_pilaster((u + float(cols[i + 1])) * 0.5, _g + 1.38, _g + 10.22, MW_BR_PINK, 0.62)
	kit_ledge(0.36, width - 0.36, _g + 10.86, 0.115, MW_BR_TILE, 0.31)
	# The balustrade: a base, dark gaps behind square posts, a rail.
	_kbox(0.3, width - 0.3, -0.1, 0.16, _g + 11.0, _g + 11.25, MW_BR_STONE)
	_kbox(0.3, width - 0.3, -0.02, 0.08, _g + 11.25, _g + 11.85, MW_BR_STONE.darkened(0.42))
	_kbox(0.3, width - 0.3, -0.1, 0.16, _g + 11.85, _g + 12.02, MW_BR_STONE.lightened(0.08))
	for k in 60:
		_kquad(0.72 + (width - 1.5) * k / 59.0 - 0.2, 0.72 + (width - 1.5) * k / 59.0 + 0.2,
				_g + 11.25, _g + 11.85, 0.115, MW_BR_STONE)
	for u: float in [3.4, 12.9, 24.2, 26.6, 33.2, 35.6, 47.0, 56.6]:
		_mw_figure(u, u in [24.2, 35.6])


## A stone figure on the balustrade's post; `group` adds a second one, sitting.
func _mw_figure(u: float, group: bool) -> void:
	_lbox(u, 0.03, 0.42, 0.34, _g + 11.0, _g + 12.2, MW_BR_STONE)
	for one: Vector3 in ([Vector3(-0.18, 1.0, 1.0), Vector3(0.36, 0.62, 0.86)] if group else [Vector3(0, 1.0, 1.0)]):
		var at := _w(u + one.x, 0.03)
		var y := _g + 12.2
		var col := MW_BR_STONE.darkened(0.12)
		_frustum(_circle(at, 0.34 * one.z, 6), y, _circle(at, 0.2 * one.z, 6), y + 1.05 * one.y, col)
		_frustum(_circle(at, 0.3 * one.z, 6), y + 1.05 * one.y, _circle(at, 0.12, 6), y + 1.5 * one.y, col.lightened(0.05))
		_pyramid(_circle(at, 0.17, 6), y + 1.5 * one.y, y + 1.5 * one.y + 0.34, col)


func _mw_bran_portico(width: float) -> void:
	var u := width * 0.5
	kit_door(u, _g + 1.67, 3.45, 0.97, MW_CREAM, Color("#6a5340"), true)
	kit_round_window(_w(u, 0.0), _a, _b, _g + 6.0, _g + 7.63, 0.62, MW_CREAM)
	_lbox(u, 0.97, width * 0.51, 1.08, _g + 1.39, _g + 1.74, MW_CREAM.darkened(0.10))
	kit_colonnade(u - width * 0.43, u + width * 0.43, 4, 1.78, _g + 1.74, _g + 9.46,
			MW_CREAM, 0.35, Order.CORINTHIAN)
	_lbox(u, 0.98, width * 0.52, 1.14, _g + 9.46, _g + 9.94, MW_CREAM)
	_lbox(u, 0.98, width * 0.47, 0.99, _g + 9.94, _g + 11.05, MW_CREAM.darkened(0.08))
	_hip(u, 0.98, width * 0.49, 1.04, _g + 11.05, 0.91, Color("#594642"))


# Pałac Szaniawskich. The cross gable continues to the little projection on the back.
func _mw_szaniawski(raw: PackedVector2Array) -> void:
	_mw_frame(raw[18])
	var plan := _mw_plan(raw, [18, 17, 16, 14, 13, 12, 11, 10, 9, 6, 5, 4, 3, 2, 1, 0, 20])
	var world := _mw_world(plan)
	var roof: Array = []
	_mw_flat(roof, _mw_rect(-0.45, -0.7, 30.8, 24.95), 8.95, MW_SZ_TILE)
	_mw_range(roof, Rect2(5.85, 0.10, 24.8, 16.75), Vector2(9.15, 15.55), Vector2(4.35, 5.2), true, MW_SZ_TILE)
	_mw_range(roof, Rect2(0, -0.1, 6.37, 24.95), Vector2(9.0, 13.25), Vector2(3.7, 3.0), false, MW_SZ_TILE)
	_mw_cross_gable(roof, 15.34, 4.34, 9.3, [Vector2(-0.65, 12.05), Vector2(3.0, 15.70),
			Vector2(13.4, 15.70), Vector2(17.45, 13.1)], MW_SZ_TILE)
	_mw_roofs("szaniawski", plan, roof)
	kit_night("flats_warm", 9.2)
	for i in world.size():
		var width := _mw_front(world, i)
		if width < 1.35:
			continue
		_mw_cornice(width, 9.08, MW_SZ_WHITE.lightened(0.16))
		kit_ledge(0.13, width - 0.13, _g + 0.09, 0.55, MW_SZ_WHITE.darkened(0.19), 0.095)
		match i:
			0:
				# First three bays belong to the narrow house.
				for u: float in [0.91, 2.87, 4.83, 6.65, 7.77, 8.89, 10.01]:
					kit_casements([u], _mw_sills([1.45, 4.75]), 1.87, 0.32, MW_SZ_WHITE, MW_GLASS,
							Bars.MULLION, true, MW_SZ_WHITE.darkened(0.11))
				kit_face(0.18)
				_mw_segment(2.95, 2.72, _g + 8.99, 1.47, MW_SZ_WHITE, MW_COPPER)
				kit_face(0.0)
			2:
				_mw_sz_risalit(width)
			4:
				_mw_plain(width, 4, [1.45, 4.75], 1.03, 1.94, MW_SZ_WHITE.darkened(0.11))
			_:
				_mw_plain(width, maxi(1, roundi(width / 3.1)), [1.45, 4.75], 1.0, 1.82)
	_mw_frame(raw[18])
	for u: float in [8.5, 24.7]:
		_mw_dormer(roof, Vector2(u, 3.40), Vector2.UP, Vector3(1.39, 1.95, 2.30),
				MW_DORMER, MW_SZ_TILE, MWDormer.GABLE)


func _mw_sz_risalit(width: float) -> void:
	var u := width * 0.5
	var pale := MW_SZ_WHITE.lightened(0.15)
	kit_door(u, _g + 0.24, 3.49, 1.37, pale, Color("#413332"), true)
	kit_balcony(u, _g + 4.16, 1.78, Balcony.IRON, Color("#73777c"), MW_SZ_WHITE, 0.76)
	kit_round_window(_w(u, 0.0), _a, _b, _g + 4.33, _g + 6.06, 0.98, pale, MW_GLASS, 0.17)
	kit_panes([u - 1.65, u, u + 1.65], [_g + 7.76], 0.54, 0.68, MW_GLASS)
	for x: float in [0.31, width - 0.31]:
		for row in 14:
			var y := _g + 0.62 + row * 0.59
			kit_ledge(x - 0.23, x + 0.23, y, 0.40, pale, 0.085 + 0.06 * (row % 2))
	kit_pediment(u, width * 0.49, _g + 9.12, 3.00, pale, MW_SZ_TILE, 0.29, MW_SZ_WHITE.darkened(0.10), 0.28)


# Pałac Młodziejowskiego. Both courts are cuts in the wall outline. The two Podwale
# ends widen and rise independently. The western end turns once more along Podwale.
func _mw_mlodziejowski(raw: PackedVector2Array) -> void:
	_mw_frame(raw[38])
	# Shallow pilaster offsets are built separately to keep each three-bay head legible.
	var plan := _mw_plan(raw, [0, 1, 3, 5, 12, 14, 15, 17, 18, 21, 22, 23, 38, 39, 40, 41, 42, 43,
			44, 45, 49, 50, 51, 52, 53, 55, 57, 59, 60, 61, 62, 63, 64, 65, 66, 68, 71, 73, 74, 75, 77, 78, 80])
	var world := _mw_world(plan)
	var roof: Array = []
	_mw_flat(roof, _mw_rect(-3.5, -0.3, 39.3, 96.7), 10.28, MW_ML_TILE)
	_mw_range(roof, Rect2(-0.18, -0.23, 14.61, 13.0), Vector2(11.12, 14.85), Vector2(5.2, 4.5), true, MW_ML_TILE)
	_mw_range(roof, Rect2(28.38, 0.24, 8.65, 20.5), Vector2(11.05, 14.95), Vector2(4.0, 3.9), false, MW_ML_TILE)
	_mw_range(roof, Rect2(5.12, 9.1, 9.37, 39.5), Vector2(10.9, 14.64), Vector2(2.2, 0.0), false, MW_ML_TILE)
	_mw_range(roof, Rect2(27.9, 15.1, 9.3, 59.9), Vector2(11.08, 14.26), Vector2(0.0, 0.0), false, MW_ML_TILE)
	_mw_range(roof, Rect2(5.1, 18.55, 32.08, 21.18), Vector2(12.15, 18.15), Vector2(8.4, 7.7), true, MW_ML_TILE)
	_mw_cross_gable(roof, 21.55, 5.45, 11.55, [Vector2(18.48, 14.70), Vector2(22.8, 18.40),
			Vector2(35.7, 18.40), Vector2(40.58, 14.85)], MW_ML_TILE)
	_mw_range(roof, Rect2(1.74, 46.10, 13.65, 38.1), Vector2(11.0, 16.15), Vector2(5.0, 0.0), false, MW_ML_TILE)
	_mw_range(roof, Rect2(-3.18, 82.45, 20.61, 14.03), Vector2(12.2, 18.05), Vector2(6.4, 5.4), true, MW_ML_TILE)
	_mw_range(roof, Rect2(1.93, 71.65, 15.46, 24.12), Vector2(11.85, 18.35), Vector2(6.1, 6.2), false, MW_ML_TILE)
	_mw_range(roof, Rect2(27.15, 71.63, 11.94, 22.63), Vector2(12.12, 18.02), Vector2(7.1, 4.9), false, MW_ML_TILE)
	_mw_roofs("mlodziejowski", plan, roof)
	kit_night("office_rows", 12.0)
	for i in world.size():
		var a := plan[i]
		var b := plan[(i + 1) % plan.size()]
		var p := (a + b) * 0.5
		var out := _out(plan, a, b)
		var width := _mw_front(world, i)
		if width < 1.38:
			continue
		var street_head := p.y < 1.0 and out.y < -0.65
		var risalit := p.x > 17.0 and p.x < 26.0 and absf(out.y) > 0.65 and p.y > 17.5 and p.y < 41.0
		var podwale := p.y > 92.2 and out.y > 0.35
		var eave := 11.10
		if risalit or podwale:
			eave = 12.05
		_mw_cornice(width, eave, MW_CREAM.lightened(0.09), (street_head or risalit or podwale) and width > 3.0)
		kit_ledge(0.14, width - 0.14, _g + (0.45 if p.y > 64 else 1.60), 0.33, MW_ML_CREAM.darkened(0.15), 0.08)
		if street_head:
			_mw_ml_street_head(width)
		elif risalit:
			_mw_ml_risalit(width)
		else:
			var sills := [1.45, 4.80, 8.02] if p.y > 66.0 else [2.72, 5.66, 8.53]
			var bays := maxi(1, roundi(width / 3.53))
			if i == 2:
				bays = 16
			_mw_plain(width, bays, sills, 1.08, 1.70, MW_CREAM if podwale else Color.TRANSPARENT)
	_mw_frame(raw[38])
	var frame := Color("#675d54")
	var glass := Color("#5a6265")
	for v: float in [48.5, 52.1, 55.7, 59.3, 62.9, 66.5, 70.1]:
		for u: float in [4.3, 6.3, 10.65, 12.52, 29.55, 31.24, 34.46, 35.86]:
			_mw_rooflight(roof, Vector2(u, v + (0.6 if u > 28 else 0.0)), Vector2(0.65, 1.10), frame, glass)
	for u: float in [3.95, 10.85, 30.85, 35.45]:
		_mw_dormer(roof, Vector2(u, 91.35 if u > 20 else 92.87), Vector2.DOWN,
				Vector3(1.46, 1.62, 2.35), MW_DORMER, MW_ML_TILE, MWDormer.GABLE)


func _mw_ml_street_head(width: float) -> void:
	_mw_plain(width, 3, [2.75, 6.27], 1.14, 2.0, MW_CREAM.lightened(0.11))
	kit_face(0.18)
	_mw_segment(width * 0.5, width * 0.40, _g + 11.00, 1.75, MW_ML_CREAM, MW_CREAM.darkened(0.06))
	kit_face(0.0)


func _mw_ml_risalit(width: float) -> void:
	_mw_plain(width, 3, [2.67, 5.70, 9.08], 1.12, 1.95, MW_CREAM.lightened(0.10))
	for u: float in [0.42, width - 0.42]:
		kit_pilaster(u, _g + 2.1, _g + 11.70, MW_CREAM.lightened(0.10), 0.57)
	kit_pediment(width * 0.5, width * 0.48, _g + 11.78, 3.1, MW_CREAM.lightened(0.11),
			MW_ML_TILE, 0.29, MW_ML_CREAM.darkened(0.10), 0.28)


# Pałac Biskupów Krakowskich. Copper turns the corner over the five Senatorska bays.
# The continuation on this mapped L has a lower red roof. Its west-side neighbour is separate.
func _mw_bishop_street(p: Vector2, out: Vector2) -> bool:
	return (p.y > 13.7 and out.y > 0.65) or (p.x > 46.6 and p.y > -3.6 and out.x > 0.65)


func _mw_biskupow(raw: PackedVector2Array) -> void:
	_mw_frame(raw[12], Vector2(0.854, 0.520))
	var plan := _mw_plan(raw, [12, 14, 0, 1, 3, 6, 7, 8, 9, 10])
	plan.insert(5, plan[4].lerp(plan[5], 0.329))
	var world := _mw_world(plan)
	var roof: Array = []
	_mw_flat(roof, _mw_rect(-0.5, -41.7, 47.45, 15.10), 13.36, MW_BK_TILE)
	_mw_range(roof, Rect2(31.30, -41.5, 15.96, 43.5), Vector2(13.75, 19.17), Vector2(1.0, 0.0), false, MW_BK_TILE)
	_mw_range(roof, Rect2(-0.22, -0.32, 47.55, 15.22), Vector2(14.23, 20.67), Vector2(7.2, 7.55), true, MW_COPPER)
	_mw_range(roof, Rect2(31.51, -3.62, 15.82, 18.5), Vector2(14.16, 19.95), Vector2(0.0, 7.0), false, MW_COPPER)
	_mw_roofs("biskupow_krakowskich", plan, roof)
	kit_night("office_rows", 14.3)
	for i in world.size():
		var a := plan[i]
		var b := plan[(i + 1) % plan.size()]
		var p := (a + b) * 0.5
		var out := _out(plan, a, b)
		var width := _mw_front(world, i)
		if width < 1.40:
			continue
		_mw_cornice(width, 14.12 if p.y > -3.6 else 13.60, MW_CREAM, width > 3.0)
		if _mw_bishop_street(p, out):
			var bays := 5 if out.x > 0.65 else (5 if i == 1 else (2 if i == 2 else 4))
			_mw_bk_street_face(width, bays, out.y > 0.65, i == 2)
		else:
			_mw_plain(width, maxi(1, roundi(width / 3.65)), [1.65, 4.73, 7.44, 10.22], 1.04, 1.56,
					MW_CREAM if out.x > 0.65 else Color.TRANSPARENT)
			kit_ledge(0.14, width - 0.14, _g + 4.31, 0.17, MW_ML_CREAM.darkened(0.12), 0.12)
	_mw_frame(raw[12], Vector2(0.854, 0.520))
	for u: float in [6.6, 11.6, 16.6, 28.5, 34.0, 39.3]:
		_mw_dormer(roof, Vector2(u, 13.39), Vector2.DOWN, Vector3(1.18, 1.10, 1.68), MW_CREAM, MW_COPPER, MWDormer.OVAL)
	for u: float in [4.2, 7.72, 11.25, 14.78, 18.31, 21.84, 25.37, 28.90]:
		_mw_dormer(roof, Vector2(u, 1.64), Vector2.UP, Vector3(1.12, 1.22, 1.73), MW_DORMER, MW_COPPER, MWDormer.GABLE)
	for v: float in [-33.2, -27.5, -21.8, -16.1, -10.4]:
		_mw_dormer(roof, Vector2(33.15, v), Vector2.LEFT, Vector3(1.03, 1.19, 1.82), MW_CREAM,
				MW_BK_TILE, MWDormer.GABLE)


func _mw_bk_street_face(width: float, count: int, miodowa: bool, arms: bool) -> void:
	var trim := MW_CREAM.lightened(0.17)
	var y := _g + (5.05 if miodowa else 4.90)
	var centres := _mw_cols(width, count, 0.63, 0.41)
	kit_bands(0.16, width - 0.16, _g + 0.33, y - 0.20, 0.57, MW_BK_SAND)
	kit_ledge(0.14, width - 0.14, y - 0.16, 0.23, trim, 0.19)
	for i in centres.size():
		var u: float = centres[i]
		kit_casement(u, _g + 1.59, 2.03, 0.59, MW_BK_SAND.lightened(0.17), MW_GLASS, Bars.TEE)
		_kquad(u - 0.94, u + 0.94, y + 0.52, _g + 12.83, 0.026, trim)
		kit_casement(u, y + 0.91, 2.52, 0.64, trim.darkened(0.12), MW_GLASS, Bars.TEE)
		kit_casement(u, _g + 10.24, 2.13, 0.62, trim.darkened(0.12), MW_GLASS, Bars.MULLION)
		if i % 2 == 0:
			kit_pediment(u, 0.94, _g + 8.86, 0.45, trim, trim.darkened(0.07), 0.23)
		else:
			kit_face(0.23)
			_mw_segment(u, 0.94, _g + 8.86, 0.42, trim, trim.darkened(0.07), 0.16)
			kit_face(0.0)
		if i < centres.size() - 1:
			kit_pilaster((u + float(centres[i + 1])) * 0.5, y + 0.10, _g + 13.69, trim, 0.49, 0.15)
	if arms:
		_mw_bk_arms(width * 0.5, trim)


func _mw_bk_arms(u: float, col: Color) -> void:
	var y := _g + 14.10
	kit_ledge(u - 2.15, u + 2.15, y - 0.05, 0.23, col, 0.29)
	kit_face(0.21)
	_mw_segment(u, 1.56, y + 0.14, 1.20, col, col.darkened(0.06), 0.63)
	kit_cartouche(u, y + 0.23, 1.06, 1.04, col.lightened(0.13))
	kit_face(0.17)
	for s: float in [-1.0, 1.0]:
		var plume: Array[Vector2] = [Vector2(u + s * 0.61, y + 1.26), Vector2(u + s * 1.12, y + 0.89),
				Vector2(u + s * 1.59, y + 0.66), Vector2(u + s * 2.10, y + 0.44)]
		if s < 0.0:
			plume.reverse()
		kit_silhouette(plume, y + 0.17, 0.49, col, col.darkened(0.10))
	kit_finial_ball(u, -0.02, y + 1.33, 0.23, col)
	kit_face(0.0)


# Senatorska. The historic laser tiles predate most of this building. The street heads
# bracket a set-back roof, and the smaller Miodowa pavilion stands beyond the narrow slot.
func _mw_srebrny() -> void:
	_mw_frame(MW_SR_ORIGIN, Vector2(0.429, -0.903))
	kit_night("office_rows", 13.3)
	var head0 := PackedVector2Array([Vector2(0, 0), Vector2(18.2, -0.74),
			Vector2(18.2, 13.76), Vector2(1.32, 14.72)])
	var head1 := PackedVector2Array([Vector2(67.8, -0.71), Vector2(82.4, -0.38),
			Vector2(85.0, 20.67), Vector2(70.4, 21.31)])
	_mw_sr_head(head0, Vector2(9.30, 6.80), 13.1, 20.1)
	_mw_sr_head(head1, Vector2(76.42, 10.30), 12.65, 19.7)

	var middle := _mw_rect(19.50, 0.38, 67.56, 14.17)
	var sr_roof: Array = []
	_mw_range(sr_roof, Rect2(Vector2(19.50, 0.38), Vector2(48.06, 13.79)), Vector2(10.2, 17.85),
			Vector2(0, 0), true, MW_SR_METAL)
	_mw_sr_shell(middle, sr_roof, 10.2, 3, MW_SR_STONE, 0.80)
	var slope := (17.85 - 10.2) / (13.79 * 0.5)
	for u: float in _spread(23.1, 63.8, 7):
		var p := Vector2(u, 0.83)
		kit_peak_dormer(_wl(p), -_b, _g + 10.2 + (p.y - 0.38) * slope,
				1.75, 1.92, slope, MW_SR_METAL, MW_SR_GLASS)
		_mw_rooflight(sr_roof, Vector2(u, 4.61), Vector2(2.12, 2.20), MW_SR_METAL.darkened(0.25), MW_SR_GLASS)
		_mw_rooflight(sr_roof, Vector2(u, 9.89), Vector2(1.65, 1.86), MW_SR_METAL.darkened(0.25), MW_SR_GLASS)
	for u: float in _spread(22.1, 65.0, 8):
		_mw_dormer(sr_roof, Vector2(u, 12.85), Vector2.DOWN, Vector3(1.32, 1.54, 2.21),
				MW_SR_METAL, MW_SR_METAL, MWDormer.BOX, MW_SR_GLASS)
	var north_joint := PackedVector2Array([Vector2(67.51, 1.52), Vector2(68.12, 1.52),
			Vector2(69.17, 10.77), Vector2(67.51, 10.77)])
	for joint: PackedVector2Array in [_mw_rect(18.15, 1.66, 19.55, 12.72), north_joint]:
		var link: Array = []
		_mw_flat(link, joint, 9.95, MW_SR_METAL.darkened(0.25))
		_mw_sr_shell(joint, link, 9.95, 3, Color("#444b50"), 0.84)

	var annex := PackedVector2Array([Vector2(22.75, 14.42), Vector2(60.06, 14.42),
			Vector2(60.27, 18.17), Vector2(23.04, 22.02)])
	var flat: Array = []
	_mw_flat(flat, annex, 12.85, MW_SR_STONE)
	_mw_sr_shell(annex, flat, 12.85, 3, Color("#a4a9aa"), 0.37, true)

	var small := PackedVector2Array([Vector2(1.94, 15.68), Vector2(17.06, 14.64),
			Vector2(18.02, 26.63), Vector2(2.89, 28.08)])
	var small_roof: Array = []
	var spine := PackedVector2Array([Vector2(7.6, 21.25), Vector2(12.7, 21.25),
			Vector2(12.7, 21.25), Vector2(7.6, 21.25)])
	_mw_hip(small_roof, small, spine, 10.40, 15.75, MW_SR_METAL)
	_mw_sr_shell(small, small_roof, 10.40, 3, MW_SR_STONE, 0.70, false, [3])
	for v: float in [20.10, 21.55, 23.00]:
		_mw_rooflight(small_roof, Vector2(5.90, v), Vector2(0.85, 1.03),
				MW_SR_METAL.darkened(0.23), MW_SR_GLASS)
	_mw_dormer(small_roof, Vector2(3.98, 21.55), Vector2.LEFT, Vector3(2.58, 1.56, 1.90),
			MW_SR_METAL, MW_SR_METAL, MWDormer.BOX, MW_SR_GLASS, 2)


func _mw_sr_head(plan: PackedVector2Array, centre: Vector2, eave: float, top: float) -> void:
	var crown := PackedVector2Array()
	for p in plan:
		crown.append(centre.lerp(p, 0.34))
	var roof: Array = []
	_mw_hip(roof, plan, crown, eave, top, MW_SR_METAL)
	_mw_sr_shell(plan, roof, eave, 4, MW_SR_STONE, 0.77, false, [0, 3])
	_mw_rooflight(roof, centre, Vector2(4.05, 3.05), MW_SR_METAL.darkened(0.28), MW_SR_GLASS)
	for i in 4:
		var j := (i + 1) % 4
		var out := _out(plan, plan[i], plan[j])
		if i == 0:
			for t: float in [0.27, 0.50, 0.73]:
				var p := plan[i].lerp(plan[j], t).lerp(crown[i].lerp(crown[j], t), 0.24)
				_mw_dormer(roof, p, out, Vector3(1.22, 1.49, 1.98),
						MW_SR_METAL, MW_SR_METAL, MWDormer.BOX, MW_SR_GLASS)
		else:
			for t: float in [0.37, 0.65]:
				var p := plan[i].lerp(plan[j], t).lerp(crown[i].lerp(crown[j], t), 0.55)
				_mw_rooflight(roof, p, Vector2(1.55, 1.48), MW_SR_METAL.darkened(0.25), MW_SR_GLASS)


func _mw_sr_shell(plan: PackedVector2Array, roof: Array, eave: float, storeys: int,
		stone: Color, datum: float, tall_slots := false, deep := [0]) -> void:
	var origin := _o
	var axis := _a
	var depth_axis := _b
	var world := _mw_world(plan)
	_collide(world)
	var patches_pitched: bool = roof.size() > 1  # a flat link has no gutter of its own
	for patch: Dictionary in roof:
		_mw_roof_face(patch["plan"], patch["plane"], patch["colour"])
		_mw_seams(patch["plan"], patch["plane"])
	for i in world.size():
		var width := _mw_front(world, i)
		var bays := maxi(1, roundi(width / (1.65 if tall_slots else 2.55)))
		var hw := minf(0.50 if not tall_slots else 0.43, (width - 0.70) * 0.5)
		var centres := _mw_cols(width, bays, hw)
		if tall_slots:
			_mw_sr_wall(width, centres, hw, _g - 0.6, _g + datum + 0.68,
					_g + eave - 0.25, _g + eave, stone, i in deep)
		else:
			var storey := (eave - datum) / storeys
			for row in storeys:
				var level := datum + row * storey
				var bottom := -0.6 if row == 0 else level
				_mw_sr_wall(width, centres, hw, _g + bottom, _g + level + 0.40,
						_g + level + 2.60, _g + level + storey, stone, i in deep)
		if not tall_slots and patches_pitched:
			kit_ledge(0.07, width - 0.07, _g + eave - 0.10, 0.10, MW_SR_METAL, 0.055)
	_o = origin
	_a = axis
	_b = depth_axis
	kit_face(0.0)
	# The gabled middle terminates above its glazed joints.
	for patch: Dictionary in roof:
		_mw_roof_walls("senatorska_srebrny", plan, patch["plan"], patch["plane"], roof, eave)


func _mw_sr_wall(width: float, centres: Array, hw: float, bottom: float, sill: float,
		head: float, top: float, stone: Color, deep: bool) -> void:
	if not deep:  # yard sides: one wall, the slots as panes on it
		_kquad(0.0, width, bottom, top, 0.0, stone)
		kit_panes(centres, [sill], hw * 2.0, head - sill, MW_SR_GLASS, 0.04)
		return
	var depth := 0.16
	_kquad(0.0, width, bottom, sill, 0.0, stone)
	_kquad(0.0, width, head, top, 0.0, stone)
	var cursor := 0.0
	for u: float in centres:
		var left := u - hw
		var right := u + hw
		_kquad(cursor, left, sill, head, 0.0, stone)
		var a := _w(left, 0.0)
		var b := _w(right, 0.0)
		var c := _w(right, -depth)
		var d := _w(left, -depth)
		var l := Vector3(a.x, sill, a.y)
		var r := Vector3(b.x, sill, b.y)
		var lb := Vector3(d.x, sill, d.y)
		var rb := Vector3(c.x, sill, c.y)
		var up := Vector3.UP * (head - sill)
		var face := Vector3(_a.x, 0, _a.y)
		_quad(l, lb, lb + up, l + up, face, stone.darkened(0.23))
		_quad(r, rb, rb + up, r + up, -face, stone.darkened(0.18))
		_quad(l, r, rb, lb, Vector3.UP, stone.darkened(0.12))
		_quad(l + up, r + up, rb + up, lb + up, Vector3.DOWN, stone.darkened(0.28))
		kit_panes([u], [sill], hw * 2.0, head - sill, MW_SR_GLASS, -depth)
		cursor = right
	_kquad(cursor, width, sill, head, 0.0, stone)
