extends "res://scripts/landmarks/shared.gd"
## The two Praga houses that fill the upper left of the footbridge (kładka) reel, 2026-12-24:
## Kłopotowskiego 2 (the postwar slab with orange-red gables) and Okrzei 1A (the white tower with
## the green glass corner). Specs docs/landmarks/specs/klopotowskiego_2.md and okrzei_1a.md, from the
## 3D Tiles orbits and street photos (refs/kl_houses_a, kl_corner, kl_klop2, kl_okrzei1a; never
## shipped). Each is built on its own OSM outline (centrum.json), corners given here as points.

# --- Kłopotowskiego 2 ---------------------------------------------------------------------------
# Corners of the outline, going round: NW, NE, the east lift bay (BA..BD), the south end.
const K2_NW := Vector2(308.9, -1643.5)
const K2_NE := Vector2(326.4, -1640.9)
const K2_BA := Vector2(323.9, -1623.9)
const K2_BB := Vector2(328.3, -1623.2)
const K2_BC := Vector2(327.5, -1617.9)
const K2_BD := Vector2(323.1, -1618.5)
const K2_SE := Vector2(321.3, -1606.8)
const K2_SM := Vector2(313.3, -1608.0)   # the red part's west end; the notch follows
const K2_N1 := Vector2(313.4, -1608.9)
const K2_N2 := Vector2(312.0, -1609.1)
const K2_N3 := Vector2(311.5, -1606.0)
const K2_SW := Vector2(302.9, -1607.3)
const K2_W1 := Vector2(304.1, -1615.8)   # the west red gable ends here
const K2_W2 := Vector2(304.8, -1615.7)
const K2_RING: Array = [K2_NW, K2_NE, K2_BA, K2_BB, K2_BC, K2_BD, K2_SE, K2_SM, K2_N1, K2_N2,
		K2_N3, K2_SW, K2_W1, K2_W2]
const K2_FLOORS := 14
const K2_RED := Color("#bd4c34")
const K2_CREAM := Color("#d5c4a2")
const K2_PALE := Color("#d9d5cb")
const K2_FRAME := Color("#e9e6de")
const K2_ROOF := Color("#5b5e66")
const K2_COPING := Color("#b9bcc0")
const K2_PORCH := Color("#7d4536")

# --- Okrzei 1A ----------------------------------------------------------------------------------
const OK_T0 := Vector2(391.3, -1649.9)
const OK_T1 := Vector2(398.8, -1655.7)
const OK_T3 := Vector2(405.8, -1646.5)
const OK_T4 := Vector2(390.6, -1635.1)
const OK_T5 := Vector2(385.9, -1636.1)
const OK_T6 := Vector2(381.3, -1641.8)
const OK_FOOT := 5.5
const OK_STOREY := 3.2
const OK_FLOORS := 13
const OK_WHITE := Color("#e2e1dc")
const OK_GLASS := Color("#24352f")
const OK_GREEN := Color("#2c5c4e")
const OK_MULLION := Color("#1c3b32")
const OK_PANE := Color("#2b333c")
const OK_BROWN := Color("#7e5a44")
const OK_ROOF := Color("#9a9a96")


func _find_klopotowskiego_2() -> void:
	var outline := _tallest_at(Vector2(316.0, -1618.0))
	if outline.is_empty():
		return
	_add_site("klopotowskiego_2", [outline, _square(_centre(outline), 0.6)])
	sites[-1]["quiet"] = true


func _find_okrzei_1a() -> void:
	var outline := _tallest_at(Vector2(393.0, -1646.0))
	if outline.is_empty():
		return
	_add_site("okrzei_1a", [outline, _square(_centre(outline), 0.6)])
	sites[-1]["quiet"] = true


## The outward normal of a-b on `ring`, whichever way round the two ends are given.
func _kl_out(ring: PackedVector2Array, a: Vector2, b: Vector2) -> Vector2:
	var e := (b - a).normalized()
	var n := Vector2(e.y, -e.x)
	return -n if Geometry2D.is_point_in_polygon((a + b) * 0.5 + n * 0.2, ring) else n


## One front of a house: the frame runs along a-b with v out of the building; returns the
## local u of `a` and of `b` (u counts from whichever end puts the building behind).
func _kl_front(ring: PackedVector2Array, a: Vector2, b: Vector2) -> Vector2:
	kit_front_out(a, b, _kl_out(ring, a, b))
	return Vector2(_local(a).x, _local(b).x)


func _build_klopotowskiego_2(site: Dictionary) -> void:
	var ring := kit_ccw(PackedVector2Array(K2_RING))
	var g := _ground_under(ring)
	_g = g
	var top := g + 40.4
	var fh := (40.4 - 0.4) / K2_FLOORS
	var rows: Array = []
	for r in K2_FLOORS:
		rows.append(g + 0.9 + fh * r)
	kit_night("panel_estate", 40.4)
	# Walls: each stretch of the outline in its own colour (orange-red gables, cream long sides).
	var red: Array = [[K2_W1, K2_SW], [K2_W2, K2_W1], [K2_SE, K2_SM], [K2_BA, K2_BB], [K2_BB, K2_BC], [K2_BC, K2_BD]]
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var mid := (a + b) * 0.5
		var col := K2_CREAM
		for e: Array in red:
			if mid.distance_to((e[0] + e[1]) * 0.5) < 0.1:
				col = K2_RED
		if mid.distance_to((K2_SW + K2_N3) * 0.5) < 0.1:
			col = K2_PALE
		elif mid.distance_to((K2_NW + K2_NE) * 0.5) < 0.1:
			continue   # the north end is split in two below
		_mode = M_STONE
		_wall(a, b, g - 0.4, top, _kl_out(ring, a, b), col)
	# North end: the western part pale, the eastern red.
	var split := K2_NW.lerp(K2_NE, 0.46)
	var north_out := _kl_out(ring, K2_NW, K2_NE)
	_mode = M_STONE
	_wall(K2_NW, split, g - 0.4, top, north_out, K2_PALE)
	_wall(split, K2_NE, g - 0.4, top, north_out, K2_RED)
	_cap(ring, top, K2_ROOF)
	_parapet(ring, top, 0.55, K2_COPING)
	# The long sides: a wide window, then a loggia column, five pairs on the west.
	_k2_long(ring, K2_W2, K2_NW, 5, rows, fh, g, top)
	_k2_long(ring, K2_NE, K2_BA, 3, rows, fh, g, top)
	_k2_long(ring, K2_BD, K2_SE, 2, rows, fh, g, top)
	# The gables: one column of small white-framed windows.
	_k2_gable(ring, K2_W1, K2_SW, [0.5], rows)
	_k2_gable(ring, K2_SE, K2_SM, [0.3], rows)
	_k2_gable(ring, split, K2_NE, [0.35], rows, false)
	_k2_gable(ring, K2_NW, split, [0.7], rows, false)
	# The east lift bay: two columns of small windows.
	_k2_gable(ring, K2_BB, K2_BC, [0.28, 0.72], rows, false)
	# South end, west part: white panels with two windows and a balcony front on every floor.
	var ends := _kl_front(ring, K2_SW, K2_N3)
	var w := absf(ends.y - ends.x)
	kit_flat(w)
	var lo := minf(ends.x, ends.y)
	_kquad(lo + 0.35, lo + w - 0.35, g + 0.5, top - 0.6, 0.02, K2_CREAM.darkened(0.45))
	kit_casements([lo + w * 0.27, lo + w * 0.73], rows, 1.45, 1.1, K2_FRAME, PAL_GLASS_DARK,
			Bars.MULLION, false)
	for y: float in rows:
		_mode = M_STONE
		_prism(kit_ccw(PackedVector2Array([_w(lo + 0.3, 0.03), _w(lo + w - 0.3, 0.03), _w(lo + w - 0.3, 0.7), _w(lo + 0.3, 0.7)])),
				y - 0.85, y + 0.15, K2_PALE.lightened(0.1), K2_PALE.darkened(0.2), M_STONE, M_STONE)
	# The notch between the two south parts: a dark glazed stair.
	_kl_front(ring, K2_N2, K2_N3)
	_kquad(0.4, _front_w - 0.4, g + 0.6, top - 0.8, 0.05, PAL_GLASS_DARK)
	# The lift house on the roof over the east bay, orange-red with a dark lid.
	var bay := _centre(PackedVector2Array([K2_BA, K2_BB, K2_BC, K2_BD]))
	var house := PackedVector2Array([bay + Vector2(-4.2, -3.0), bay + Vector2(1.8, -3.0),
			bay + Vector2(1.8, 2.6), bay + Vector2(-4.2, 2.6)])
	_mode = M_STONE
	_prism(kit_ccw(house), top, top + 3.0, K2_RED, K2_ROOF, M_STONE, M_STONE)
	# Roof vents and the mast.
	for i in 7:
		var at := K2_NW.lerp(K2_SM, 0.1 + 0.12 * i) + Vector2(5.5 + 2.5 * float(i % 2), 0.0)
		_prism(_square(at, 0.35), top, top + 0.45, K2_ROOF.darkened(0.2), K2_ROOF.darkened(0.1), M_STONE, M_STONE)
	_beam(Vector3(bay.x - 2.0, top + 3.0, bay.y), Vector3(bay.x - 2.0, top + 7.5, bay.y), 0.14, K2_COPING)
	# The low brick entrance porch at the foot of the lift bay.
	var porch := PackedVector2Array([K2_BB + Vector2(0.02, 0.0), K2_BB + Vector2(2.6, 0.4),
			K2_BC + Vector2(2.6, 0.4), K2_BC + Vector2(0.02, 0.0)])
	porch = kit_ccw(porch)
	_prism(porch, g - 0.4, g + 3.4, K2_PORCH, K2_ROOF.lightened(0.1), M_STONE, M_STONE)
	_collide(ring)
	_collide(porch)


## A long side of the slab between `a` and `b`: `pairs` of a wide window and a loggia column
## (a dark strip the whole height, a glazed door and a pale parapet on each floor).
func _k2_long(ring: PackedVector2Array, a: Vector2, b: Vector2, pairs: int, rows: Array, fh: float,
		g: float, top: float) -> void:
	_kl_front(ring, a, b)
	var span := _front_w / pairs
	kit_flat(span)
	var wide: Array = []
	for k in pairs:
		var u := span * k
		wide.append(u + span * 0.3)
		var lu := u + span * 0.76
		var hw := span * 0.19
		_mode = M_STONE
		_kquad(lu - hw, lu + hw, g + 0.5, top - 0.5, 0.03, K2_CREAM.darkened(0.55))
		var doors: Array = [lu]
		kit_panes(doors, rows, hw * 1.2, fh - 1.0, PAL_GLASS_DARK, 0.06)
		for y: float in rows:
			_kquad(lu - hw, lu + hw, y - 0.55, y + 0.35, 0.09, K2_PALE)
	kit_casements(wide, rows, 1.45, span * 0.24, K2_FRAME, PAL_GLASS_DARK, Bars.MULLION, false)


## Small windows up a gable at the given shares of its width; framed where the camera looks.
func _k2_gable(ring: PackedVector2Array, a: Vector2, b: Vector2, at: Array, rows: Array, framed := true) -> void:
	var ends := _kl_front(ring, a, b)
	var cols: Array = []
	for t: float in at:
		cols.append(lerpf(ends.x, ends.y, t))
	if framed:
		kit_casements(cols, rows, 1.2, 0.55, K2_FRAME, PAL_GLASS_DARK, Bars.NONE, false)
	else:
		kit_panes(cols, rows, 1.1, 1.2, PAL_GLASS_DARK)


func _build_okrzei_1a(site: Dictionary) -> void:
	var glass_col: Array[Vector2] = []
	var out4 := _kl_out(kit_ccw(PackedVector2Array([OK_T0, OK_T1, OK_T3, OK_T4, OK_T5, OK_T6])), OK_T4, OK_T5)
	for k in 6:
		var t := float(k) / 5.0
		glass_col.append(OK_T4.lerp(OK_T5, t) + out4 * sin(PI * t) * 2.1)
	var pts: Array = [OK_T0, OK_T1, OK_T3]
	pts.append_array(glass_col)
	pts.append(OK_T6)
	var ring := kit_ccw(PackedVector2Array(pts))
	var g := _ground_under(ring)
	_g = g
	var top := g + OK_FOOT + OK_STOREY * OK_FLOORS + 0.9   # 48.0
	var rows: Array = []
	for r in OK_FLOORS:
		rows.append(g + OK_FOOT + OK_STOREY * r + 0.95)
	kit_night("office_rows")
	var faces: Array = [[OK_T0, OK_T1], [OK_T1, OK_T3], [OK_T3, OK_T4], [OK_T5, OK_T6], [OK_T6, OK_T0]]
	for f: Array in faces:
		var n := _kl_out(ring, f[0], f[1])
		_mode = M_STONE
		_wall(f[0], f[1], g - 0.4, g + OK_FOOT, n, OK_GLASS)
		_wall(f[0], f[1], g + OK_FOOT, top, n, OK_WHITE)
	# The glass foot's white mullions and lit lobby panes.
	for f: Array in faces:
		_kl_front(ring, f[0], f[1])
		var cols: Array = []
		for k in maxi(1, int(_front_w / 2.4)):
			cols.append((k + 0.5) * _front_w / maxi(1, int(_front_w / 2.4)))
		kit_panes(cols, [g + 0.3], 1.9, 3.9, OK_GREEN, 0.04)
		_kquad(0.0, _front_w, g + OK_FOOT - 0.5, g + OK_FOOT, 0.08, OK_GREEN)
	# The green glass corner: curved panes lit by floors, a dark frame behind.
	for k in 5:
		var a := glass_col[k]
		var b := glass_col[k + 1]
		var n := _kl_out(ring, a, b)
		_mode = M_STONE
		_wall(a, b, g - 0.4, top + 0.6, n, OK_MULLION)
		_kl_front(ring, a, b)
		var all: Array = [g + 0.3, g + 2.9]
		for r in OK_FLOORS:
			all.append(g + OK_FOOT + OK_STOREY * r + 0.15)
		all.append(g + OK_FOOT + OK_STOREY * OK_FLOORS + 0.1)
		kit_panes([_front_w * 0.5], all, _front_w - 0.18, 2.4, OK_GREEN, 0.04)
	# South-east front (on Okrzei): a ribbon of dark glass and brown panels per floor, and one
	# small square window near the far end.
	var e := _kl_front(ring, OK_T4, OK_T3)
	var span := e.y - e.x
	kit_flat(5.0)
	var panes: Array = []
	var brown: Array = []
	for k in 6:
		var from := 0.05 + 0.11 * k
		panes.append(e.x + span * (from + 0.04))
		brown.append(e.x + span * (from + 0.095))
	var ribbon: Array = []
	for y: float in rows:
		ribbon.append(y - 0.1)
	kit_panes(panes, ribbon, absf(span) * 0.08, 1.4, OK_PANE, 0.06)
	kit_panes(brown, ribbon, absf(span) * 0.03, 1.4, OK_BROWN, 0.06, false)
	for y: float in rows:
		_kquad(minf(e.x + span * 0.05, e.x + span * 0.7), maxf(e.x + span * 0.05, e.x + span * 0.7),
				y - 0.28, y - 0.12, 0.1, OK_WHITE.darkened(0.2))
	kit_panes([e.x + span * 0.86], rows, 1.1, 1.1, OK_PANE, 0.06)
	# South-west and north-west ends: the regular grid of small square windows.
	for f: Array in [[OK_T5, OK_T6, [0.27, 0.71]], [OK_T0, OK_T1, [0.28, 0.72]]]:
		var u := _kl_front(ring, f[0], f[1])
		var cols: Array = []
		for t: float in f[2]:
			cols.append(lerpf(u.x, u.y, t))
		kit_flat(u.y - u.x)
		kit_casements(cols, rows, 1.25, 0.95, OK_MULLION, OK_PANE, Bars.NONE, false)
	# North-west middle: the dark green strip up the blank wall.
	var s := _kl_front(ring, OK_T0, OK_T6)
	var strip := lerpf(s.x, s.y, 0.24)
	_kquad(strip - 1.3, strip + 1.3, g + OK_FOOT, top - 0.6, 0.04, OK_GREEN)
	for r in OK_FLOORS:
		_kquad(strip - 1.3, strip + 1.3, g + OK_FOOT + OK_STOREY * r, g + OK_FOOT + OK_STOREY * r + 0.12, 0.09, OK_MULLION)
	# North-east: white and blank but for one narrow black slit.
	var ne := _kl_front(ring, OK_T1, OK_T3)
	var mid := (ne.x + ne.y) * 0.5
	_kquad(mid - 0.45, mid + 0.45, g + OK_FOOT + 1.0, top - 1.5, 0.05, Color("#15191c"))
	# Green coping round the roof, the white stepped crown and the plant on it.
	_cap(ring, top, OK_ROOF)
	_mode = M_STONE
	_parapet(ring, top, 0.5, OK_GREEN)
	var house := Geometry2D.offset_polygon(ring, -2.4, Geometry2D.JOIN_MITER)
	if house.size() > 0:
		var plant := kit_ccw(_simplify(house[0], 0.5))
		_prism(plant, top, top + 4.2, OK_WHITE, OK_ROOF, M_STONE, M_STONE)
		# The plant storey's dark openings, all round.
		for i in plant.size():
			_kl_front(plant, plant[i], plant[(i + 1) % plant.size()])
			if _front_w > 3.0:
				_kquad(0.7, _front_w - 0.7, top + 2.1, top + 3.5, 0.05, OK_PANE)
		_prism(_square(_centre(ring) + Vector2(1.5, -2.5), 1.8), top + 4.2, top + 7.0, OK_WHITE, OK_ROOF.darkened(0.2), M_STONE, M_STONE)
		_prism(_square(_centre(ring) + Vector2(-2.5, 1.5), 1.0), top + 4.2, top + 5.1, OK_ROOF.darkened(0.3), OK_ROOF, M_STONE, M_STONE)
	_beam(Vector3(_centre(ring).x + 4.0, top, _centre(ring).y), Vector3(_centre(ring).x + 4.0, top + 9.0, _centre(ring).y), 0.12, OK_ROOF)
	# The step in the crown at the south-west corner: green glass cut into the white wall, three
	# floors by the corner and one floor further in.
	var sw := _kl_front(ring, OK_T5, OK_T6)
	var c0 := lerpf(sw.x, sw.y, 0.0)
	var c1 := lerpf(sw.x, sw.y, 0.45)
	_kquad(minf(c0, c1), maxf(c0, c1), top - 8.8, top - 2.6, 0.16, OK_GREEN.darkened(0.25))
	for k in 2:
		_kquad(minf(c0, c1), maxf(c0, c1), top - 6.0 + OK_STOREY * k, top - 5.8 + OK_STOREY * k, 0.2, OK_WHITE)
	_collide(ring)
