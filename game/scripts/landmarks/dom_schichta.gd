extends "res://scripts/landmarks/shared.gd"
## Nowy Zjazd 1. Building 80's main corners, in order from the west tip along the
## bridge, river and car park, then back around the court. The small OSM pilaster
## jogs are modelled by the facade kit. The fixed ring also serves older sector indices.
const SCHICHT_RING := [
	Vector2(-372.5, -1493.9), Vector2(-337.2, -1514.9), Vector2(-316.1, -1485.3),
	Vector2(-346.2, -1456.5), Vector2(-354.5, -1469.6), Vector2(-337.4, -1486.3),
	Vector2(-342.6, -1493.9), Vector2(-363.2, -1481.8),
]
const SCHICHT_GARAGE := [
	Vector2(-352.9, -1471.2), Vector2(-355.3, -1474.2), Vector2(-356.9, -1473.1),
	Vector2(-360.6, -1478.2), Vector2(-350.4, -1485.5), Vector2(-345.2, -1478.7),
]
const SCHICHT_BRICK := Color("#bd9670")
const SCHICHT_RED := Color("#98594d")
const SCHICHT_WHITE := Color("#f5eee2")
const SCHICHT_METAL := Color("#6f8291")
const SCHICHT_FLAT := Color("#4a4d52")
const SCHICHT_TERRACE := Color("#9c5344")
const SCHICHT_PARAPET := Color("#3b393b")
const SCHICHT_GLASS := Color("#414a54")
const SCHICHT_SILLS := [1.15, 4.3, 7.45, 10.55, 14.15, 17.8]
const SCHICHT_ROOF := 21.5
const SCHICHT_TERRACE_SIZE := 6.0


func _find_dom_schichta() -> void:
	var outline := _outline_at(Vector2(-329.0, -1493.0))
	if outline.is_empty():
		outline = PackedVector2Array(SCHICHT_RING)
	# The map tests an outline or LoD2 run by its centre, in this case in the court.
	var hull := Geometry2D.convex_hull(outline)
	hull.resize(hull.size() - 1)
	_add_site("dom_schichta", [hull], [PackedVector2Array(SCHICHT_GARAGE)])


func _build_dom_schichta(_site: Dictionary) -> void:
	var ring := PackedVector2Array(SCHICHT_RING)
	var entry := ring[1].lerp(ring[2], 0.5)
	_g = map.terrain_height(entry.x, entry.y)
	_mode = M_STONE
	var base := minf(_ground_under(ring), _g) - 1.0
	_prism(ring, base, _g + SCHICHT_ROOF, SCHICHT_BRICK, SCHICHT_FLAT)
	_collide(ring)
	_schicht_court_roof(ring, base)

	var rows: Array[float] = []
	for sill: float in SCHICHT_SILLS:
		rows.append(_g + sill)
	kit_night("office_rows")
	for side in ring.size():
		var next := (side + 1) % ring.size()
		var w := kit_front_out(ring[side], ring[next], _out(ring, ring[side], ring[next]))
		if side < 3:
			_schicht_outer(w, rows, side == 1, base)
			_schicht_attic(w)
		elif side == 3 or side == 7:
			_schicht_end(w, rows, side == 7, base)
		else:
			_schicht_court_front(w, rows, side == 5)
			_schicht_roof_plant(w)

	for corner in 4:
		_schicht_terrace(ring, corner)


func _schicht_outer(w: float, rows: Array[float], entrance: bool, base: float) -> void:
	var course := _g + 12.94
	var roof := _g + SCHICHT_ROOF
	var pitch := (w - 4.65) / 6.0
	var corner_width := 4.32
	kit_ledge(0.0, w, course, 0.48, SCHICHT_WHITE, 0.48, SCHICHT_TERRACE)
	kit_ledge(0.0, w, roof - 0.34, 0.34, SCHICHT_PARAPET, 0.28)
	kit_ledge(0.0, w, _g - 0.34, 0.24, SCHICHT_BRICK.darkened(0.2), 0.08)
	for edge: int in [0, 1]:
		var u := 0.0 if edge == 0 else w - corner_width
		kit_proud_block(u, u + corner_width, 0.18, base, course, SCHICHT_RED)
		kit_ledge(u, u + corner_width, course - 0.22, 0.63, SCHICHT_WHITE, 0.61)
		var strip := 0.0 if edge == 0 else w - 0.9
		kit_proud_block(strip, strip + 0.9, 0.095, course + 0.55, roof - 0.34, SCHICHT_RED)
	for gap in range(1, 5):
		kit_pilaster(2.325 + (gap + 0.5) * pitch, _g - 0.08, course, SCHICHT_RED, 0.95, 0.14)

	var skip := [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]
	for pair in 7:
		var u := 2.325 + pair * pitch
		var cols := [u - 0.82, u + 0.82]
		var corner := pair == 0 or pair == 6
		if corner:
			kit_face(0.18)
			kit_casements(cols, rows.slice(0, 4), 2.02, 0.53, SCHICHT_WHITE, SCHICHT_GLASS, Bars.MULLION)
			kit_face(0.0)
			kit_casements(cols, rows.slice(4), 2.02, 0.53, SCHICHT_WHITE, SCHICHT_GLASS, Bars.MULLION)
		else:
			kit_casements(cols, rows, 2.02, 0.53, SCHICHT_WHITE, SCHICHT_GLASS, Bars.MULLION, true,
					Color.TRANSPARENT, skip if entrance and pair == 3 else [])
		if entrance and pair == 3:
			continue
		kit_face(0.18 if corner else 0.0)
		kit_casement(u, _g + 0.14, 0.59, 0.33, SCHICHT_WHITE, SCHICHT_GLASS,
				Bars.NONE, false, Color.TRANSPARENT, false)
		kit_face(0.0)
	if entrance:
		_schicht_portal(w * 0.5, base)


func _schicht_end(w: float, rows: Array[float], outer_at_start: bool, base: float) -> void:
	var roof := _g + SCHICHT_ROOF
	var course := _g + 12.94
	var edge := 0.0 if outer_at_start else w
	var dir := 1.0 if outer_at_start else -1.0
	kit_ledge(0.0, w, course, 0.36, SCHICHT_WHITE, 0.40, SCHICHT_TERRACE)
	kit_ledge(0.0, w, roof - 0.34, 0.34, SCHICHT_PARAPET, 0.28)
	# Small projecting blocks break up the end quoin over the full wall height.
	var quoin := edge + dir * 0.92
	kit_proud_block(quoin - 0.92, quoin + 0.92, 0.18, base, course, SCHICHT_RED)
	kit_ledge(quoin - 0.92, quoin + 0.92, course - 0.22, 0.63, SCHICHT_WHITE, 0.61)
	for k in 35:
		var y := _g + k * 0.6
		if absf(y - course) < 0.65:
			continue
		var u := edge + dir * (0.39 if k % 2 == 0 else 0.64)
		var half := absf(u - edge)
		kit_proud_block(u - half, u + half, 0.23, y, y + 0.48, SCHICHT_RED.lightened(0.06))
	kit_casements([w * 0.39, w * 0.74] if outer_at_start else [w * 0.26, w * 0.61],
			rows, 2.02, 0.55, SCHICHT_WHITE, SCHICHT_GLASS, Bars.MULLION)
	# The lower hip sits on the inner part of the wing tip beside its open terrace.
	var start := 6.25 if outer_at_start else 0.45
	var end := w - 0.45 if outer_at_start else w - 6.25
	_schicht_hip(start, end, -5.85, -0.24, roof, 1.25)


func _schicht_court_front(w: float, rows: Array[float], stairs: bool) -> void:
	var bays := maxi(3, roundi(w / 3.0))
	var cols: Array[float] = []
	for bay in bays:
		cols.append(w * (bay + 0.5) / bays)
	# The garage deck covers the lowest row. Stair glazing follows its landings.
	if stairs:
		for row in range(1, rows.size()):
			kit_casement(w * 0.5, rows[row] - 0.37, 2.72, 0.6, SCHICHT_WHITE, SCHICHT_GLASS, Bars.CROSS)
		cols.remove_at(bays / 2)
	kit_casements(cols, rows.slice(1), 1.86, 0.51, SCHICHT_WHITE, SCHICHT_GLASS, Bars.MULLION)


func _schicht_court_roof(ring: PackedVector2Array, base: float) -> void:
	var court := ring.slice(4)
	var garage := PackedVector2Array(SCHICHT_GARAGE)
	var centre := _centre(garage)
	var y: float = map.terrain_height(centre.x, centre.y) + 4.3
	_cap_holes(court, [garage], y, SCHICHT_FLAT.lightened(0.12))
	# The open mouth is the new deck's only exposed wall. The three other sides
	# meet the body, and the separate map garage supplies its own walls.
	var a := ring[7]
	var b := ring[4]
	_wall(a, b, base, y, _out(court, a, b), SCHICHT_FLAT)
	var bottom_a := Vector3(a.x, base, a.y)
	var bottom_b := Vector3(b.x, base, b.y)
	var top_a := Vector3(a.x, y, a.y)
	var top_b := Vector3(b.x, y, b.y)
	map._solid(&"landmark", [bottom_a, bottom_b, top_b, bottom_a, top_b, top_a], _r2)


func _schicht_attic(w: float) -> void:
	var y := _g + SCHICHT_ROOF
	var u0 := SCHICHT_TERRACE_SIZE + 0.25
	var u1 := w - u0
	# The central wall follows the facade behind the ledge. Its ends return by
	# 2.2 m, exposing the corners to the sky.
	var attic := _lpoly([[u0, -5.2], [u1, -5.2], [u1, -2.46], [u1 - 2.2, -0.26],
			[u0 + 2.2, -0.26], [u0, -2.46]])
	_prism(attic, y, y + 2.76, SCHICHT_BRICK, Color.TRANSPARENT)
	var eaves := _ring_out(kit_ccw(attic), 0.18)
	_prism(eaves, y + 2.76, y + 3.0, SCHICHT_WHITE, Color.TRANSPARENT)
	# A single ridge serves the long slopes and the two chamfered hips.
	_schicht_seams(eaves, _w(u0 + 3.35, -2.93), _w(u1 - 3.35, -2.93), y + 3.0, 1.33)
	kit_face(-0.26)
	var bays := maxi(1, roundi((u1 - u0 - 5.0) / 3.1))
	kit_window_grid(u0 + 2.6, u1 - 2.6, bays, [y + 0.61], 1.56, Win.SILL,
			SCHICHT_WHITE, SCHICHT_GLASS, 0.51)
	kit_face(0.0)


func _schicht_hip(u0: float, u1: float, v0: float, v1: float, y: float, rise: float) -> void:
	var ring := kit_ccw(_lpoly([[u0, v0], [u1, v0], [u1, v1], [u0, v1]]))
	var middle := (v0 + v1) * 0.5
	var inset := minf((v1 - v0) * 0.5, (u1 - u0) * 0.39)
	_prism(ring, y, y + 0.22, SCHICHT_WHITE, Color.TRANSPARENT)
	_schicht_seams(ring, _w(u0 + inset, middle), _w(u1 - inset, middle), y + 0.22, rise)


func _schicht_seams(ring: PackedVector2Array, start: Vector2, end: Vector2, y: float, rise: float) -> void:
	# kit_seamed_pitch takes local coordinates. Use the current facade frame for
	# both eave and ridge; the long edges reach both ridge points.
	var axis := (end - start).normalized()
	var middle := start.lerp(end, 0.5)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var ra := start if (a - middle).dot(axis) < 0.0 else end
		var rb := start if (b - middle).dot(axis) < 0.0 else end
		kit_seamed_pitch(_schicht_roof_point(a, y), _schicht_roof_point(b, y),
				_schicht_roof_point(ra, y + rise), _schicht_roof_point(rb, y + rise), SCHICHT_METAL, 0.88)


func _schicht_roof_point(at: Vector2, y: float) -> Vector3:
	var offset := at - _o
	return Vector3(offset.dot(_a), y, offset.dot(_b))


func _schicht_terrace(ring: PackedVector2Array, corner: int) -> void:
	var at := ring[corner]
	var prev := ring[(corner + ring.size() - 1) % ring.size()]
	var next := ring[corner + 1]
	var left := at.direction_to(prev) * SCHICHT_TERRACE_SIZE
	var right := at.direction_to(next) * SCHICHT_TERRACE_SIZE
	var deck := kit_ccw(PackedVector2Array([at, at + left, at + left + right, at + right]))
	var y := _g + SCHICHT_ROOF
	_cap(deck, y + 0.048, SCHICHT_TERRACE)
	for along: Vector2 in [left, right]:
		kit_front_out(at, at + along, _out(deck, at + along, at) if along == left else _out(deck, at, at + along))
		kit_face(-0.13)
		kit_attic(0.14, along.length() - 0.08, y, SCHICHT_PARAPET, 0.92, Attic.WALL)


func _schicht_roof_plant(w: float) -> void:
	var y := _g + SCHICHT_ROOF
	var n := maxi(1, floori(w / 4.0))
	for k in n:
		var u := (k + 0.5) * w / n
		var h := 0.82 + (k % 3) * 0.15
		_lbox(u, -1.15, 0.38, 0.31, y, y + h, SCHICHT_FLAT)
		_lbox(u, -1.15, 0.47, 0.40, y + h, y + h + 0.18, SCHICHT_WHITE)
		if k % 2 == 0:
			_lbox(u + 1.08, -1.64, 0.19, 0.20, y, y + 0.30, SCHICHT_RED)
	_lbox(w * 0.5 + 0.72, -2.15, 0.065, 0.065, y, y + 2.12, SCHICHT_PARAPET)
	_lbox(w * 0.5 + 0.72, -2.15, 0.52, 0.045, y + 1.86, y + 1.96, SCHICHT_PARAPET)


func _schicht_portal(u: float, base: float) -> void:
	var foot := _w(u, 2.22)
	var low: float = map.terrain_height(foot.x, foot.y)
	var sill := maxf(_g + 0.43, low + 0.37)
	var head := _g + 6.3
	kit_proud_block(u - 1.82, u - 1.34, 0.38, sill, head, SCHICHT_WHITE)
	kit_proud_block(u + 1.34, u + 1.82, 0.38, sill, head, SCHICHT_WHITE)
	kit_ledge(u - 1.94, u + 1.94, head, 0.35, SCHICHT_WHITE, 0.48)
	kit_ledge(u - 1.34, u + 1.34, sill + 2.68, 0.27, SCHICHT_WHITE, 0.22)
	kit_casement(u, sill + 3.02, head - sill - 3.26, 1.18, SCHICHT_WHITE, SCHICHT_GLASS, Bars.GRID, false)
	kit_door(u, sill, 2.43, 1.30, SCHICHT_WHITE, SCHICHT_PARAPET)
	_kbox(u - 0.024, u + 0.024, 0.05, 0.08, sill, sill + 2.43, SCHICHT_WHITE.darkened(0.27))
	var steps := kit_stair_flight(foot, _w(u, -0.02), low, sill, 3.38, 4, SCHICHT_WHITE.darkened(0.20),
			StairSide.CLOSED, StairSide.PARAPET, 0.82, SCHICHT_WHITE.darkened(0.12), minf(low - 0.3, base),
			0, 0.9, 0.28)
	_collide_low(steps["plan"], sill - low + 0.82)
