extends "res://scripts/landmarks/shared.gd"
## Whole sites on Wierzbowa, Niecała and Fredry. The position probes identify the mapped
## volumes. The dressed plans omit survey jogs smaller than a window bay.

const WW_STUCCO := Color("#e9e2d0")
const WW_TRIM := Color("#f3eee0")
const WW_JOINERY := Color("#6b4a34")
const WW_COPPER := Color("#8fb09b")
const WW_SHOP := Color("#a56832")
const WW_GLASS := Color("#3d4548")

const FD_STONE := Color("#ddd6c6")
const FD_FRAME := Color("#2f3336")
const FD_FELT := Color("#55585a")
const FD_MINT := Color("#9cbfa6")
const FD_ZINC := Color("#b8bcbe")
const FD_ROOF := Color("#ab887a")

const NB_WALL := Color("#dcd3c4")
const NB_RAIL := Color("#8a4f40")
const NB_ROOF := Color("#86b096")
const NB_HUT := Color("#c9c9c6")
const NB_NORTH := Color("#c5ccd4")  # the street side and the ends: pale blue-grey plaster
const NB_BRICK := Color("#a3a8ad")  # and a grey brick pier round each stair
const NB_AWNING := Color("#8f3636")

# Clockwise around the outside and back round the open Ratusz yard.
const WW_PLAN: Array[Vector2] = [
	Vector2(-1028.4, -1020.3), Vector2(-998.1, -997.2), Vector2(-1024.0, -963.7),
	Vector2(-1047.2, -974.1), Vector2(-1041.7, -985.6), Vector2(-1028.6, -978.7),
	Vector2(-1015.7, -995.2), Vector2(-1036.9, -1011.8),
]

const FD_NORTH: Array[Vector2] = [
	Vector2(-1015.2, -932.4), Vector2(-964.7, -914.7), Vector2(-973.1, -891.4),
	Vector2(-990.2, -897.0), Vector2(-985.9, -909.9), Vector2(-997.4, -913.8),
	Vector2(-1002.0, -901.0), Vector2(-1012.7, -904.6), Vector2(-1008.0, -918.4),
	Vector2(-1019.3, -927.3),
]
const FD_SOUTH: Array[Vector2] = [
	Vector2(-973.1, -891.4), Vector2(-980.5, -869.1), Vector2(-1016.7, -881.3),
	Vector2(-1020.0, -883.1), Vector2(-1016.7, -892.6), Vector2(-1012.5, -891.1),
	Vector2(-990.9, -883.8), Vector2(-986.5, -895.8),
]

const NB_PLAN: Array[Vector2] = [
	Vector2(-1136.5, -996.3), Vector2(-1045.1, -950.1), Vector2(-1050.9, -940.0),
	Vector2(-1133.5, -982.4), Vector2(-1137.7, -975.4), Vector2(-1147.0, -981.1),
]


func _find_wierzbowa_ratusz() -> void:
	# The centre of the U is out in the yard. Probe inside its Wierzbowa range.
	_ww_add("wierzbowa_ratusz", [Vector2(-1011.0, -991.0)])


func _find_wierzbowa_houses() -> void:
	_ww_add("fredry6", [Vector2(-980.0, -910.0), Vector2(-995.0, -885.0), Vector2(-997.0, -894.0)], true)
	_ww_add("niecala_blok", [Vector2(-1098.0, -971.0)], true)
	_ww_add("ratusz_biuro", [Vector2(-1063.0, -1000.0)], true)


func _ww_add(key: String, probes: Array[Vector2], quiet := false) -> void:
	var zone: Array[PackedVector2Array] = []
	var points := PackedVector2Array()
	for probe: Vector2 in probes:
		var ring := _tallest_at(probe)
		if ring.size() < 3:
			return
		zone.append(ring)
		points.append_array(ring)
	var hull := Geometry2D.convex_hull(points)
	hull.remove_at(hull.size() - 1) # convex_hull repeats its first point
	zone.append(hull)
	_add_site(key, zone)
	if quiet:
		sites[-1]["quiet"] = true


## Sample the whole wall line so a local dip under a long face cannot expose its foundation.
func _ww_foot(ring: PackedVector2Array) -> float:
	var lowest := INF
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var steps := maxi(1, ceili(a.distance_to(b) / 3.0))
		for j in steps:
			var p := a.lerp(b, float(j) / steps)
			lowest = minf(lowest, map.terrain_height(p.x, p.y))
	return lowest - 0.65


func _ww_front(ring: PackedVector2Array, i: int) -> float:
	var a := ring[i]
	var b := ring[(i + 1) % ring.size()]
	return kit_front_out(a, b, _out(ring, a, b))


func _ww_datum(at: Vector2) -> float:
	_mode = M_STONE
	return map.terrain_height(at.x, at.y)


func _build_wierzbowa_ratusz(_site: Dictionary) -> void:
	var ring := PackedVector2Array(WW_PLAN)
	_g = _ww_datum(Vector2(-998.0, -1002.0))
	var eave := _g + 17.0
	_prism(ring, _ww_foot(ring), eave, WW_STUCCO, Color.TRANSPARENT, M_STONE)
	kit_moulded_cornice_ring(kit_ccw(ring), eave - 0.42, 0.42, 0.28, WW_STUCCO, WW_TRIM, WW_TRIM)
	kit_night("office_rows")
	kit_use(Use.OFFICE)
	for i in ring.size() - 1: # the last edge shares the wall of Wierzbowa 9
		var width := _ww_front(ring, i)
		var street := i <= 3
		var count: int = [12, 11, 7, 3, 4, 5, 6][i]
		var bays := _spread(0.25, width - 0.25, count)
		kit_flat(width / count) # Profile: office_rows
		if not street:
			kit_panes(bays, [_g + 1.35, _g + 5.9, _g + 10.0], 1.38, 1.92, WW_GLASS)
			kit_panes(bays, [_g + 14.65], 1.0, 0.86, WW_GLASS)
			continue
		kit_ledge(0.03, width - 0.03, _g + 0.51, 0.22, WW_TRIM, 0.10)
		for course in 9:
			kit_shade(0.04, width - 0.04, _g + 1.12 + 0.45 * course, 0.072, WW_STUCCO, 0.035)
		kit_ledge(0.03, width - 0.03, _g + 4.98, 0.24, WW_TRIM, 0.19)
		kit_ledge(0.03, width - 0.03, _g + 9.02, 0.22, WW_TRIM, 0.15)
		kit_ledge(0.03, width - 0.03, _g + 13.49, 0.32, WW_TRIM, 0.20)
		kit_lesenes(0.32, width - 0.32, _g + 5.27, _g + 13.45, 2, WW_TRIM, 0.32)
		for j in bays.size():
			var u: float = bays[j]
			kit_use(Use.RETAIL)
			# Grooves and the shop surround have their own planes.
			kit_face(0.035)
			if j % 2 == 0:
				kit_shop_pane(u, _g + 1.0, _g + 3.42, 0.94, WW_JOINERY, WW_GLASS, WW_SHOP, true)
				kit_ledge(u - 1.03, u + 1.03, _g + 3.42, 0.17, WW_TRIM, 0.19)
				kit_blind_lunette(u, _g + 3.59, 0.89, WW_TRIM, WW_STUCCO.darkened(0.12))
			else:
				kit_shop_pane(u, _g + 0.77, _g + 3.38, 0.61, WW_JOINERY, WW_GLASS)
				kit_ledge(u - 0.80, u + 0.80, _g + 3.40, 0.27, WW_TRIM, 0.20)
				kit_proud_block(u - 0.61, u + 0.61, 0.08, _g + 3.88, _g + 4.22, WW_STUCCO.darkened(0.13))
			kit_face(0.0)
			kit_use(Use.OFFICE)
			kit_tenement_window(u, _g + 5.65, 2.5, 0.65, WW_TRIM, WW_TRIM,
					Head.BRACKET_HOOD, WW_GLASS, Bars.CROSS)
			kit_casement(u, _g + 10.02, 2.2, 0.65, WW_TRIM, WW_GLASS, Bars.MULLION)
			kit_panes([u], [_g + 14.55], 1.08, 0.94, WW_GLASS)
	_ww_ratusz_roof(ring, eave)
	_collide(ring)


## The three folded ranges meet on mitred ridges. The dark tray interrupts the Niecała pitch.
func _ww_ratusz_roof(ring: PackedVector2Array, eave: float) -> void:
	var head := ring[0].lerp(ring[7], 0.5)
	var corner := ring[1].lerp(ring[6], 0.47)
	var turn := ring[2].lerp(ring[5], 0.52)
	var hip := ring[3].lerp(ring[4], 0.5).move_toward(turn, 5.5)
	var ridges: Array[Vector2] = [head, corner, turn, hip, hip, turn, corner, head]
	for i in ring.size():
		var j := (i + 1) % ring.size()
		var a := _ww_point(ring[i], eave)
		var b := _ww_point(ring[j], eave)
		var c := _ww_point(ridges[j], eave + 3.0)
		var d := _ww_point(ridges[i], eave + 3.0)
		if i == 1:
			_ww_tray_pitch(a, b, c, d)
		else:
			_ww_pitch(a, b, c, d, WW_COPPER, 1.54)
		if i == 0:
			_ww_rooflights(a, b, c, d, 12, 0.38, Vector2(0.76, 0.82), WW_TRIM, WW_GLASS)
	kit_front(head, corner)
	kit_chimney(9.0, 0.0, eave + 2.76, 1.12, WW_STUCCO.darkened(0.23), 0.53)
	kit_front(turn, hip)
	kit_chimney(5.0, 0.0, eave + 2.76, 1.0, WW_STUCCO.darkened(0.23), 0.48)


func _ww_tray_pitch(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	var left := 0.13
	var right := 0.32
	var front := 0.47
	var back := 0.88
	var e := a.lerp(b, left)
	var f := a.lerp(b, right)
	var h := d.lerp(c, left)
	var k := d.lerp(c, right)
	_ww_pitch(a, e, h, d, WW_COPPER, 1.3)
	_ww_pitch(f, b, c, k, WW_COPPER, 1.3)
	_ww_pitch(e, f, f.lerp(k, front), e.lerp(h, front), WW_COPPER, 1.3)
	_ww_pitch(e.lerp(h, back), f.lerp(k, back), k, h, WW_COPPER, 1.3)
	var rim: Array[Vector3] = [e.lerp(h, front), f.lerp(k, front), f.lerp(k, back), e.lerp(h, back)]
	var floor_y := rim[0].y - 0.36
	var floor_ring := PackedVector2Array()
	for p in rim:
		floor_ring.append(Vector2(p.x, p.z))
	for i in rim.size():
		var j := (i + 1) % rim.size()
		var p := floor_ring[i]
		var q := floor_ring[j]
		var out := _out(floor_ring, p, q)
		_quad(_ww_point(p, floor_y), _ww_point(q, floor_y), rim[j], rim[i],
				Vector3(-out.x, 0.0, -out.y), FD_FELT)
	_cap(kit_ccw(floor_ring), floor_y, FD_FELT.darkened(0.24))


func _ww_point(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)


## Use a world-aligned kit frame so ridge nodes can be shared by all incident slopes.
func _ww_pitch(a: Vector3, b: Vector3, c: Vector3, d: Vector3, colour: Color, spacing: float) -> void:
	kit_front(Vector2.ZERO, Vector2.RIGHT)
	kit_seamed_pitch(a, b, d, c, colour, spacing)


func _ww_rooflights(a: Vector3, b: Vector3, c: Vector3, d: Vector3, count: int, across: float,
		size: Vector2, frame: Color, glass: Color) -> void:
	kit_front(Vector2(a.x, a.z), Vector2(b.x, b.z))
	# The gradient comes from the triangle at each light's patch, expressed along u and v.
	for i in count:
		var t := lerpf(0.09, 0.91, float(i) / maxi(1, count - 1))
		var toe := a.lerp(b, t)
		var rise := d.lerp(c, t) - toe
		var centre := toe + rise * across
		var local := Vector2(centre.x, centre.z) - _o
		var n := (b - a).cross(rise).normalized()
		var n2 := Vector2(n.x, n.z)
		kit_pitch_rooflight(Vector3(local.dot(_a), centre.y, local.dot(_b)), size,
				-Vector2(n2.dot(_a), n2.dot(_b)) / n.y, frame, glass)


func _build_fredry6(site: Dictionary) -> void:
	_g = _ww_datum(Vector2(-968.5, -890.4))
	kit_night("office_rows")
	kit_use(Use.OFFICE)
	_ww_fredry_house(PackedVector2Array(FD_NORTH), _g + 19.0, true)
	_ww_fredry_house(PackedVector2Array(FD_SOUTH), _g + 17.8, false)
	var service: PackedVector2Array = site["zone"][2]
	var low := _g + 11.0
	_prism(service, _ww_foot(service), low, FD_STONE.darkened(0.07), FD_FELT, M_STONE, M_STONE)
	kit_ledge_ring(kit_ccw(service), low - 0.21, 0.21, FD_FELT.lightened(0.14), 0.09)
	var left := Vector2(-1010.3, -894.5)
	var right := Vector2(-992.5, -888.1)
	kit_rooflight(PackedVector2Array([left, right]), low, 0.80, 0.46, 2.6, Color("#718692"), FD_FRAME)
	_collide(service)


func _ww_fredry_house(ring: PackedVector2Array, eave: float, north: bool) -> void:
	var plaster := FD_STONE.lightened(0.22) if north else FD_STONE
	var foot := _ww_foot(ring)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var yard := i in [3, 4, 5, 6, 7] if north else i in [4, 5, 6]
		var mint := north and yard
		var out := _out(ring, a, b)
		var top := eave - 2.28 if mint else eave
		_wall(a, b, foot, top, out, plaster)
		if mint:
			_wall(a, b, top, eave, out, FD_MINT)
		var width := kit_front_out(a, b, out)
		kit_flat(width / 7.0) # Profile: office_rows
		if (north and i == 1) or (not north and i == 0):
			_ww_fredry_street(width, eave, north, plaster)
		elif not north and i in [1, 2, 3]:
			_ww_fredry_party(width, i, eave)
		elif yard:
			var bays := _spread(0.4, width - 0.4, maxi(1, roundi(width / 2.5)))
			kit_casements(bays, [eave - 11.7, eave - 8.3, eave - 4.9], 1.54, 0.75,
					FD_FRAME, WW_GLASS, Bars.CROSS, false, Color.TRANSPARENT)
			if mint:
				var top_bays := _spread(0.3, width - 0.3, mini(7, maxi(2, roundi(width / 1.65))))
				kit_panes(top_bays, [eave - 1.6], 0.76, 0.76, FD_FRAME)
		elif north and i in [8, 9]:
			kit_panes(_spread(0.3, width - 0.3, maxi(1, roundi(width / 2.9))),
					[eave - 11.7, eave - 8.3, eave - 4.9], 1.22, 1.82, WW_GLASS)
	if north:
		_ww_fredry_north_roof(ring, eave)
	else:
		_ww_fredry_south_roof(ring, eave)
	_collide(ring)


func _ww_fredry_street(width: float, eave: float, north: bool, plaster: Color) -> void:
	kit_ledge(0.03, width - 0.03, eave - 0.38, 0.38, plaster.lightened(0.18), 0.29)
	kit_ledge(0.03, width - 0.03, eave - 15.57, 0.19, plaster.darkened(0.09), 0.11)
	if north:
		kit_ledge(0.03, width - 0.03, eave - 11.78, 0.15, plaster.lightened(0.17), 0.13)
		kit_lesenes(0.37, width - 0.37, eave - 15.2, eave - 0.45, 2, plaster.lightened(0.24), 0.31)
	var centres := kit_rhythm(0.22, width - 0.22, [1.12, 1, 1, 1.05, 1, 1, 1.12])
	for row in 5:
		var y := eave - 15.25 + row * 3.04
		for u: float in centres:
			if north and row == 1:
				kit_tenement_window(u, y, 1.93, 0.78, FD_FRAME, plaster.lightened(0.27),
						Head.LINTEL, WW_GLASS, Bars.MULLION)
			else:
				kit_casement(u, y, 1.86, 0.76, FD_FRAME, WW_GLASS, Bars.MULLION, true,
						plaster.lightened(0.2) if north else Color.TRANSPARENT)


func _ww_fredry_party(width: float, edge: int, eave: float) -> void:
	kit_shade(0.03, width - 0.03, eave - 5.8, 0.10, FD_STONE, 0.04)
	kit_shade(0.03, width - 0.03, eave - 12.1, 0.15, FD_STONE, 0.04)
	if edge == 1:
		var group := _spread(width * 0.09, width * 0.43, 4)
		kit_panes(group, [eave - 9.35, eave - 6.44], 0.64, 0.89, WW_GLASS, 0.075)
		for j in 4:
			var u := width * (0.52 + 0.10 * j)
			kit_shade(u, u + width * 0.07, eave - 2.1 - 0.38 * j, 1.9 + 0.36 * j,
					FD_STONE.lightened(0.22), 0.070)


func _ww_fredry_north_roof(ring: PackedVector2Array, eave: float) -> void:
	var crest := eave + 3.4
	var ridge := _ring_out(ring, -3.35)
	for i in ring.size():
		var j := (i + 1) % ring.size()
		var a := _ww_point(ring[i], eave)
		var b := _ww_point(ring[j], eave)
		var c := _ww_point(ridge[j], crest)
		var d := _ww_point(ridge[i], crest)
		_ww_pitch(a, b, c, d, FD_ZINC if i < 2 else FD_MINT, 1.30)
		if i == 1:
			_ww_rooflights(a, b, c, d, 5, 0.47, Vector2(1.30, 1.45), WW_TRIM, WW_GLASS)
	_cap(kit_ccw(ridge), crest, FD_MINT.darkened(0.13))


func _ww_fredry_south_roof(ring: PackedVector2Array, eave: float) -> void:
	var east := ring[7].lerp(ring[0], 0.52)
	var elbow := Vector2(-985.5, -878.4)
	var west := Vector2(-1013.4, -885.7)
	var ridge: Array[Vector2] = [east, elbow, west, west, west, west, elbow, east]
	for i in ring.size() - 1:
		var j := i + 1
		_ww_pitch(_ww_point(ring[i], eave), _ww_point(ring[j], eave),
				_ww_point(ridge[j], eave + 3.6), _ww_point(ridge[i], eave + 3.6), FD_ROOF, 0.98)
	var out := _out(ring, ring[7], ring[0])
	_tri(_ww_point(ring[7], eave), _ww_point(ring[0], eave), _ww_point(east, eave + 3.6),
			Vector3(out.x, 0.0, out.y), FD_STONE, Vector2.ZERO, Vector2.RIGHT, Vector2.UP, eave + 3.6 - _g)


func _build_niecala_blok(_site: Dictionary) -> void:
	var ring := PackedVector2Array(NB_PLAN)
	_g = _ww_datum(Vector2(-1095.0, -979.4))
	var roof := _g + 18.0
	var foot := _ww_foot(ring)
	_prism(ring, foot, roof, NB_NORTH, NB_ROOF, M_STONE, M_STONE)
	kit_ledge_ring(kit_ccw(ring), roof - 0.20, 0.20, NB_NORTH.lightened(0.30), 0.12)
	var west := ring[0].lerp(ring[1], 0.11)
	var west_ring := PackedVector2Array([ring[0], west, ring[3].lerp(ring[2], 0.08), ring[3], ring[4], ring[5]])
	var west_roof := roof + 2.72
	_prism(west_ring, roof, west_roof, NB_NORTH, NB_ROOF.darkened(0.06), M_STONE, M_STONE)
	kit_ledge_ring(kit_ccw(west_ring), west_roof - 0.22, 0.22, NB_NORTH.lightened(0.30), 0.12)
	kit_use(Use.FLAT)
	kit_night("panel_estate", 18.0)
	_ww_block_north(ring, roof)
	_ww_block_garden(ring)
	var end_width := _ww_front(ring, 1)
	kit_flat(3.7, true) # Profile: panel_estate
	for u: float in _spread(0.0, end_width, 2):
		for row in 6:
			_ww_flat_pair(u, _g + 1.12 + 2.67 * row, 0.64)
	var west_rows: Array = []
	for row in 7:
		west_rows.append(_g + 1.12 + 2.67 * row)
	for i in [3, 4, 5]:
		var width := _ww_front(ring, i)
		kit_flat(3.7, true) # Profile: panel_estate
		kit_panes(_spread(0.0, width, 2), west_rows, 1.18, 1.27, WW_GLASS)
	_collide(ring)


func _ww_block_north(ring: PackedVector2Array, roof: float) -> void:
	# Starts at the Niecała end. One stair and two pairs of windows per entrance unit.
	var width := _ww_front(ring, 0)
	var pitch := (width * 0.86 - 3.0) / 7.0
	kit_flat(pitch * 0.5, true) # Profile: panel_estate
	for j in 7:
		var axis := 3.0 + pitch * (float(j) + 0.5)
		_kquad(axis - 1.05, axis + 1.05, _g + 0.1, roof - 0.24, _face + 0.08, NB_BRICK)
		_face += 0.08
		kit_stair_strip(axis, _g + 3.05, roof - 0.54, 0.43, WW_TRIM, WW_GLASS, 2.67)
		_kquad(axis - 0.6, axis + 0.6, _g + 0.1, _g + 2.35, _face + 0.03, WW_JOINERY)
		_kquad(axis - 1.0, axis + 1.0, _g + 2.5, _g + 2.78, _face + 0.09, NB_AWNING)
		_face -= 0.08
		for row in 6:
			for side in [-1.0, 1.0]:
				_ww_flat_pair(axis + side * pitch * 0.29, _g + 1.10 + row * 2.67, 0.96)
		# A white coping follows the long cross-roof wall on each stair enclosure.
		_lbox(axis, -5.60, 3.50, 5.44, roof - 0.08, roof + 0.75, NB_HUT)
		_lbox(axis, -5.60, 3.59, 5.52, roof + 0.75, roof + 0.94, WW_TRIM, M_STONE, NB_HUT)
	for row in 7:
		for u: float in [width - 3.0, width - 8.0]:
			_ww_flat_pair(u, _g + 1.10 + row * 2.67, 0.94)


## Give both casements the flat's panel-estate rank while keeping the lived-in room glazing.
func _ww_flat_pair(u: float, y: float, half_width: float) -> void:
	var rank := unpack_pane(_lit_flat(u, y)).y
	kit_home_window(u, y, 1.26, half_width, [1, 1], WW_TRIM, WW_GLASS, rank)


func _ww_block_garden(ring: PackedVector2Array) -> void:
	var width := _ww_front(ring, 2)
	var bays := _spread(0.22, width - 0.22, 16)
	kit_flat(width / 16.0, true) # Profile: panel_estate
	for j in bays.size():
		var u: float = bays[j]
		for row in 6:
			var y := _g + 0.78 + row * 2.67
			var rail := NB_RAIL if j % 2 == 0 else WW_TRIM
			kit_loggia(u, y, 2.19, 1.60, Rail.SOLID, rail, NB_WALL, WW_GLASS)
			if j == 7:
				kit_balcony_run(u - 1.6, u + 1.6, y - 0.08, Rail.SOLID, rail, WW_TRIM, 0.42)
	var posts: Array = []
	for j in range(1, bays.size()):
		posts.append((float(bays[j - 1]) + float(bays[j])) * 0.5)
	kit_proud_lesenes(posts, _g + 0.67, _g + 17.72, 0.29, 0.16, WW_TRIM)


func _build_ratusz_biuro(_site: Dictionary) -> void:
	var a := Vector2(-1075.3, -1013.3)
	var b := Vector2(-1051.0, -1001.9)
	var c := Vector2(-1056.4, -990.3)
	var d := Vector2(-1080.5, -1001.5)
	var left := a.lerp(b, 0.41)
	var right := a.lerp(b, 0.55)
	var axis := (b - a).normalized()
	var push := Vector2(axis.y, -axis.x) * 0.82
	var ring := PackedVector2Array([a, left, left + push, right + push, right, b, c, d])
	_g = _ww_datum(a + push * 3.5)
	var roof := _g + 16.3
	var plaster := Color("#bdb5a7")
	var felt := Color("#766e67")
	_prism(ring, _ww_foot(ring), roof, plaster, felt, M_STONE, M_STONE)
	kit_ledge_ring(kit_ccw(ring), roof - 0.52, 0.64, WW_TRIM, 0.26)
	kit_use(Use.OFFICE)
	kit_night("office_rows")
	for i in ring.size():
		var width := _ww_front(ring, i)
		kit_flat(2.2) # Profile: office_rows
		if i == 2:
			kit_stair_strip(width * 0.5, _g + 1.3, roof - 0.6, 0.24, WW_TRIM, WW_GLASS, 2.85)
		elif i in [0, 4, 6]:
			for row in 5:
				var y := _g + 1.56 + 2.85 * row
				kit_ribbon(0.38, width - 0.38, y, 1.31, 1.40, FD_FRAME, WW_GLASS)
				kit_ledge(0.27, width - 0.27, y - 0.20, 0.11, plaster.lightened(0.23), 0.13)
		elif i in [5, 7]:
			kit_panes([width * 0.42, width * 0.58], [_g + 1.56, _g + 4.41, _g + 7.26,
					_g + 10.11, _g + 12.96], 0.69, 1.31, WW_GLASS)
	kit_front_out(a, b, push)
	_lbox(2.8, -2.3, 1.0, 0.83, roof - 0.06, roof + 0.91, Color("#875a4c"))
	for u: float in [8.0, 13.4, 20.8]:
		kit_chimney(u, -6.2, roof - 0.03, 0.42, Color("#a19e96"), 0.57)
	_collide(ring)
