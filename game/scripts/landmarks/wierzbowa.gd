extends "res://scripts/landmarks/shared.gd"
## Whole sites on Wierzbowa, Niecała and Fredry. The theatre uses its mapped outline.
## The neighbouring sites simplify survey jogs smaller than a window bay.

const WW_STUCCO := Color("#e9e2d0")
const WW_TRIM := Color("#f3eee0")
const WW_JOINERY := Color("#6b4a34")
const WW_COPPER := Color("#8fb09b")
const WW_SHOP := Color("#a56832")
const WW_GLASS := Color("#3d4548")

const FD_STONE := Color("#ddd6c6")
const FD_FRAME := Color("#2f3336")
const FD_ASHLAR := Color("#d3c9b2")  # the north house: dressed stone
const FD_BRICK := Color("#aea28b")  # the south house: grey-buff brick
const FD_DRESSING := Color("#c4b99f")  # and its stone
const FD_WHITE := Color("#ece8dd")
const FD_DOOR := Color("#5c3a2c")
const FD_PARTY := Color("#d8cdb0")  # the bare wall towards the garden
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
	_ww_fredry_house(PackedVector2Array(FD_NORTH), _g + 20.3, true)
	_ww_fredry_house(PackedVector2Array(FD_SOUTH), _g + 21.3, false)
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
	var street := 1 if north else 0
	var foot := _ww_foot(ring)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var yard := i in [3, 4, 5, 6, 7] if north else i in [4, 5, 6]
		var mint := north and yard
		var out := _out(ring, a, b)
		var top := eave - 2.28 if mint else eave
		var skin := plaster if i != street else (FD_ASHLAR if north else FD_BRICK)
		if not north and i in [1, 2, 3]:
			skin = FD_PARTY
		_wall(a, b, foot, top, out, skin)
		if mint:
			_wall(a, b, top, eave, out, FD_MINT)
		var width := kit_front_out(a, b, out)
		kit_flat(width / 7.0) # Profile: office_rows
		if i == street:
			_ww_fredry_street(width, eave, north, skin)
		elif not north and i in [1, 2, 3]:
			_ww_fredry_party(width, i, eave)
		elif yard:
			var bays := _spread(0.4, width - 0.4, maxi(1, roundi(width / 2.5)))
			kit_casements(bays, [eave - 11.7, eave - 8.3, eave - 4.9], 1.54, 0.75,
					FD_FRAME, WW_GLASS, Bars.CROSS, false, Color.TRANSPARENT)
			kit_panes(bays, [eave - 14.3], 1.3, 1.5, WW_GLASS)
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


## Both street fronts from the street photo of 2019: four tall storeys over a stone plinth. The
## north house is dressed stone with a gate bay at each end, the south one grey-buff brick with
## its entrance bay against the north house.
func _ww_fredry_street(width: float, eave: float, north: bool, plaster: Color) -> void:
	var stone := FD_ASHLAR if north else FD_DRESSING
	_ww_fredry_ground(0.0, width, stone)
	kit_ledge(0.0, width, _g + 1.62, 0.18, stone.lightened(0.1), 0.14)
	kit_ledge(0.0, width, _g + 7.3, 0.34, stone.lightened(0.16), 0.26)
	kit_ledge(0.0, width, eave - 0.95, 0.35, stone.darkened(0.06), 0.30)
	kit_ledge(0.0, width, eave - 0.60, 0.60, stone.lightened(0.12), 0.72)
	if north:
		_ww_fredry_stone(width, eave, stone)
	else:
		_ww_fredry_brick(width, eave, stone, plaster)


## The rusticated ground floor: a stone skin 4 cm proud with its course lines. Parts on it stand on
## a face of 0.07, clear of the lines.
func _ww_fredry_ground(u0: float, u1: float, stone: Color) -> void:
	var keep := _face
	_kquad(u0, u1, _g - 0.5, _g + 7.3, keep + 0.04, stone.darkened(0.05))
	kit_face(keep + 0.035)
	kit_joints(u0, u1, _g + 1.8, _g + 7.2, 99.0, 1.0, stone)
	kit_face(keep)


func _ww_fredry_stone(width: float, eave: float, stone: Color) -> void:
	var pale := stone.lightened(0.18)
	kit_ledge(0.0, width, _g + 12.75, 0.22, pale, 0.14)
	kit_ledge(0.0, width, _g + 17.35, 0.20, pale, 0.14)
	var axes := kit_rhythm(4.6, width - 4.6, [1, 1, 1, 1, 1])
	kit_face(0.07)
	kit_panes(axes, [_g + 0.95], 1.1, 0.75, WW_GLASS, 0.05, false)
	for u: float in axes:
		kit_tenement_window(u, _g + 2.75, 2.75, 1.02, FD_WHITE, pale, Head.ARCH, WW_GLASS, Bars.CROSS)
	kit_face(0.0)
	for u: float in axes:
		_kquad(u - 1.0, u + 1.0, _g + 7.7, _g + 8.3, 0.03, pale)
		kit_tenement_window(u, _g + 8.6, 2.65, 0.66, FD_WHITE, pale, Head.GABLE, WW_GLASS, Bars.MULLION)
		kit_tenement_window(u, _g + 13.45, 2.35, 0.64, FD_WHITE, pale, Head.SEGMENTAL, WW_GLASS, Bars.MULLION)
	# The deep brackets under the cornice throw the dark row that the view from above shows.
	kit_shade(0.0, width, eave - 1.62, 0.66, stone, 0.03)
	for j in 8:
		var u := width * (j + 0.5) / 8.0
		kit_proud_block(u - 0.17, u + 0.17, 0.42, eave - 1.72, eave - 0.95, pale)
	for mid: float in [2.3, width - 2.3]:
		kit_face(0.0)
		kit_proud_block(mid - 2.15, mid + 2.15, 0.32, _g - 0.5, eave - 0.95, stone)
		kit_face(0.32)
		_ww_fredry_ground(mid - 2.15, mid + 2.15, stone)
		for side: float in [-1.75, 1.75]:
			_kquad(mid + side - 0.24, mid + side + 0.24, _g + 7.7, eave - 1.0, 0.35, pale)
		kit_face(0.39)
		kit_gateway(mid, _g, 3.95, 1.22, pale)
		_kquad(mid - 1.0, mid + 1.0, _g, _g + 3.3, 0.47, WW_JOINERY.darkened(0.45))
		kit_face(0.32)
		kit_balcony_run(mid - 1.95, mid + 1.95, _g + 7.75, Rail.SOLID, pale, stone, 1.15)
		for side: float in [-1.6, 1.6]:
			kit_proud_block(mid + side - 0.16, mid + side + 0.16, 0.7, _g + 6.75, _g + 7.57, pale)
		kit_tenement_window(mid, _g + 8.0, 2.85, 0.78, FD_WHITE, pale, Head.ARCH, WW_GLASS, Bars.CROSS)
		kit_balcony_run(mid - 1.35, mid + 1.35, _g + 13.1, Rail.SOLID, pale, stone, 0.72)
		kit_tenement_window(mid, _g + 13.4, 2.4, 0.72, FD_WHITE, pale, Head.ARCH, WW_GLASS, Bars.CROSS)
	kit_face(0.0)


func _ww_fredry_brick(width: float, eave: float, stone: Color, brick: Color) -> void:
	# The entrance bay stands at the end that touches the north house.
	var from_joint := _w(0.0, 0.0).distance_to(FD_SOUTH[0]) < width * 0.5
	var bay := 2.1 if from_joint else width - 2.1
	var pale := stone.lightened(0.14)
	kit_ledge(0.0, width, _g + 13.05, 0.16, stone, 0.10)
	kit_ledge(0.0, width, _g + 17.15, 0.20, stone, 0.12)
	var axes := kit_rhythm(4.3, width - 0.4, [1, 1, 1, 1, 1]) if from_joint \
			else kit_rhythm(0.4, width - 4.3, [1, 1, 1, 1, 1])
	for j in 5:
		var u: float = axes[j]
		if j == 2:
			kit_face(0.14)
			kit_gateway(u, _g + 0.3, 4.25, 0.95, pale)
			_kquad(u - 0.8, u + 0.8, _g + 0.3, _g + 4.0, 0.23, FD_DOOR)
		else:
			kit_face(0.07)
			kit_tenement_window(u, _g + 2.45, 2.65, 0.92, FD_FRAME, pale, Head.ARCH, WW_GLASS, Bars.CROSS)
			kit_panes([u], [_g + 0.95], 0.95, 0.7, WW_GLASS, 0.05, false)
		kit_face(0.0)
		_ww_fredry_brick_rows(u, pale)
	kit_proud_block(bay - 2.0, bay + 2.0, 0.17, _g - 0.5, eave - 0.95, brick)
	kit_face(0.17)
	_ww_fredry_ground(bay - 2.0, bay + 2.0, stone)
	kit_face(0.24)
	kit_door(bay, _g + 0.1, 3.3, 1.05, pale, FD_DOOR)
	kit_tenement_window(bay, _g + 4.05, 1.0, 0.86, FD_WHITE, pale, Head.ARCH, WW_GLASS, Bars.MULLION)
	kit_face(0.17)
	_ww_fredry_brick_rows(bay, pale)
	kit_balcony_run(bay - 1.45, bay + 1.45, _g + 13.3, Rail.SOLID, stone, stone.darkened(0.12), 1.05)
	kit_face(0.0)
	# The drainpipe beside the entrance bay is dark in every view.
	var pipe := bay + (2.15 if from_joint else -2.15)
	_kbox(pipe - 0.07, pipe + 0.07, 0.0, 0.17, _g + 0.4, eave - 0.95, FD_FRAME)


func _ww_fredry_brick_rows(u: float, pale: Color) -> void:
	kit_tenement_window(u, _g + 8.25, 2.85, 0.68, FD_WHITE, pale, Head.SEGMENTAL, WW_GLASS, Bars.MULLION)
	kit_tenement_window(u, _g + 13.6, 2.15, 0.66, FD_WHITE, pale, Head.LINTEL, WW_GLASS, Bars.MULLION)
	kit_tenement_window(u, _g + 17.75, 1.75, 0.60, FD_WHITE, pale, Head.NONE, WW_GLASS, Bars.MULLION)


func _ww_fredry_party(width: float, edge: int, eave: float) -> void:
	kit_shade(0.03, width - 0.03, eave - 5.8, 0.10, FD_PARTY, 0.04)
	kit_shade(0.03, width - 0.03, eave - 12.1, 0.15, FD_PARTY, 0.04)
	if edge == 1:
		var group := _spread(width * 0.09, width * 0.43, 4)
		kit_panes(group, [eave - 9.35, eave - 6.44], 0.64, 0.89, WW_GLASS, 0.075)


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
	for along: float in [0.22, 0.46]:
		var stack := elbow.lerp(west, along)
		_prism(_circle(stack, 0.62, 4), eave + 2.9, eave + 4.7, FD_PARTY, FD_FELT, M_STONE, M_STONE)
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


# Scena przy Wierzbowej, OSM building 6912. Edge indices below refer to the 52-point outline
# of the named theatre in centrum.json, also carried in the baked sector index.
const TN_WALL := Color("#eceae5")
const TN_STONE := Color("#ddd8cc")
const TN_ROOF := Color("#555859")
const TN_FRAME := Color("#343536")
const TN_GLASS := Color("#3e464b")
const TN_END := Color("#d1d0cb")
const TN_EAVE := 20.8
const TN_STRING := 6.85
const TN_COURT: Array[Vector2] = [
	Vector2(-1002.4, -933.5), Vector2(-986.1, -938.0), Vector2(-979.6, -932.9),
	Vector2(-983.8, -926.7), Vector2(-988.5, -925.1), Vector2(-998.4, -929.1),
]
# Plan centre, width, depth, height above the deck, from the LoD2 roof clusters.
const TN_PLANT := [
	[Vector2(-986.4, -958.0), 12.0, 8.5, 2.0], [Vector2(-977.7, -951.0), 6.4, 4.8, 1.25],
	[Vector2(-980.5, -965.5), 6.3, 4.6, 1.7], [Vector2(-965.1, -953.1), 9.0, 3.5, 1.35],
	[Vector2(-975.5, -939.4), 7.8, 5.1, 1.6], [Vector2(-998.4, -945.5), 6.5, 3.6, 1.25],
	[Vector2(-1000.0, -935.5), 3.4, 2.0, 2.1], [Vector2(-989.0, -942.3), 3.7, 2.4, 1.05],
]
# Positive entries are window bays, negative entries are blank widths. Seams and small
# survey jogs in the outline separate the runs. Each list starts at the front's local u=0.
const TN_PORTICO_BAYS := {33: [1], 37: [1], 38: [1], 40: [1], 41: [1, 1, 1, 1]}
const TN_REAR_BAYS := {9: 4, 10: 4, 11: 2, 17: 2, 18: 1}
const TN_STREET_BAYS := {
	3: [1, 1], 4: [1], 5: [1, 1, 1, -0.6, 1, 1, 1], 7: [1],
	22: [1, 1, -2.0, 1], 24: [1, 1, 1],
	26: [1, 1, 1, -0.55, 1, 1, 1], 28: [1, 1],
}


func _find_teatr_narodowy() -> void:
	_add_site("teatr_narodowy", [_landmark("Teatr Narodowy")])


func _build_teatr_narodowy(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["zone"][0]
	_g = _ww_datum(Vector2(-986.0, -981.0))
	var foot := _ww_foot(ring)
	var roof := _g + TN_EAVE
	kit_night("public_dark")
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var outward := _out(ring, a, b)
		var span := kit_front_out(a, b, outward)
		match i:
			33, 37, 38, 40, 41:
				_tn_portico(span, foot, roof, TN_PORTICO_BAYS[i])
				continue
			21:
				_kquad(0.0, span, foot, roof, 0.0, TN_END)
				kit_ledge(span - 0.38, span - 0.05, foot, roof - foot, Color("#775f52"), 0.05)
			30:
				_wall(a, b, foot, roof, outward, TN_WALL)
				_tn_grid_block(span, roof)
			39:
				_wall(a, b, foot, roof, outward, TN_WALL)
				kit_curtain_grid(0.38, span - 0.38, [_g + 0.55, _g + 4.4, _g + 8.3, _g + 12.2,
						_g + 16.2, _g + 19.0], 2, TN_GLASS, TN_FRAME)
			_:
				if TN_STREET_BAYS.has(i):
					_tn_street(span, foot, roof, TN_STREET_BAYS[i], i)
				else:
					_wall(a, b, foot, roof, outward, TN_END if i in [19, 20] else TN_WALL)
					if TN_REAR_BAYS.has(i):
						kit_panes(_spread(0.6, span - 0.6, TN_REAR_BAYS[i]),
								[_g + 7.9, _g + 11.5, _g + 15.3, _g + 18.4], 0.85, 1.42, TN_GLASS)
					if i >= 42 or i <= 2:
						kit_ledge(0.08, span - 0.08, _g + TN_STRING, 0.18, TN_STONE, 0.14)
						if span >= 1.15:
							kit_casements([span * 0.5], [_g + 9.4, _g + 13.7], 1.6, minf(0.48, span * 0.29),
									TN_FRAME, TN_GLASS, Bars.NONE, false)
		_collide(PackedVector2Array([a, b]), false)
	_tn_roof(ring, roof)


func _tn_portico(span: float, foot: float, roof: float, rhythm: Array) -> void:
	var sill := _g + TN_STRING + 0.36
	var loggia_head := sill + 3.3
	var ground_head := _g + TN_STRING - 0.12
	var depth := 2.15
	_kquad(0.0, span, ground_head, sill, 0.0, TN_STONE)
	_kquad(0.0, span, loggia_head, roof, 0.0, TN_WALL)
	kit_ledge(0.07, span - 0.07, sill - 0.28, 0.22, TN_STONE, 0.25)
	kit_shade(0.08, span - 0.08, sill - 0.29, 0.13, TN_STONE)
	var step := span / rhythm.size()
	var half_pier := minf(0.62, step * 0.17)
	var pier_depth := half_pier * 2.0
	for j in range(rhythm.size() + 1):
		var lo := maxf(0.0, j * step - half_pier)
		var hi := minf(span, j * step + half_pier)
		_kbox(lo, hi, -pier_depth, 0.0, foot, ground_head, TN_STONE)
		_collide(_lrect(Rect2(lo, -pier_depth, hi - lo, pier_depth)))
		_kquad(lo, hi, sill, loggia_head, 0.0, TN_WALL)
	# The gallery is continuous behind the piers. The foyer glass sits against its back wall.
	var back := PackedVector2Array([_w(0.0, -pier_depth), _w(0.0, -depth),
			_w(span, -depth), _w(span, -pier_depth)])
	_collide(back, false)
	_wall(back[0], back[1], foot, ground_head, _a, TN_STONE.darkened(0.17))
	_wall(back[2], back[3], foot, ground_head, -_a, TN_STONE.darkened(0.17))
	_kquad(0.0, span, foot, ground_head, -depth, TN_STONE.darkened(0.17))
	_tn_recess_surfaces(0.0, span, foot, ground_head, depth, half_pier)
	for u: float in kit_rhythm(0.0, span, rhythm):
		var lo := u - step * 0.5 + half_pier
		var hi := u + step * 0.5 - half_pier
		kit_face(-depth)
		kit_curtain_grid(lo + 0.14, hi - 0.14, [_g + 0.16, _g + 2.65, ground_head - 0.20], 2,
				TN_GLASS, TN_FRAME, [], pack_pane(PANE_LOBBY, 0.25, 0.70), 0.12, 0.14, true)
		kit_face(0.0)
		kit_deep_loggia(lo, hi, sill, loggia_head, 0.0, -depth, TN_STONE.darkened(0.17),
				TN_FRAME, TN_GLASS, pack_pane(PANE_HOME, 0.99, 0.5))
		_tn_recess_surfaces(lo, hi, sill, loggia_head, depth)
		_stone_baluster_panel(_w(lo, -0.13), _w(hi, -0.13), _b, sill, TN_STONE)
		kit_casement(u, _g + 13.5, 2.35, minf(1.06, step * 0.30), TN_FRAME, TN_GLASS, Bars.CROSS, true)


func _tn_recess_surfaces(lo: float, hi: float, floor_y: float, head: float, depth: float, back_inset := 0.0) -> void:
	# The back edge tapers at the ends of adjoining galleries to clear the bend in plan.
	var floor_plan := PackedVector2Array([_w(lo + back_inset, -depth), _w(hi - back_inset, -depth),
			_w(hi, 0.0), _w(lo, 0.0)])
	_cap(floor_plan, floor_y, TN_STONE.darkened(0.09))
	_quad(_ww_point(floor_plan[0], head), _ww_point(floor_plan[1], head),
			_ww_point(floor_plan[2], head), _ww_point(floor_plan[3], head), Vector3.DOWN, TN_STONE.darkened(0.22))


func _tn_street(span: float, foot: float, roof: float, rhythm: Array, edge: int) -> void:
	var string_y := _g + TN_STRING
	_kquad(0.0, span, string_y, roof, 0.0, TN_WALL)
	var centres := kit_rhythm(0.24, span - 0.24, rhythm)
	var slots: Array = []
	var ground_hw := minf(0.69, span * 0.32)
	for u: float in centres:
		slots.append([u - ground_hw, u + ground_hw])
	# Loading doors visible from opposite ends of Niecała.
	if edge == 22 or edge == 28:
		var opening := Vector2(span * 0.29, span * 0.64) if edge == 22 else Vector2(0.55, 4.50)
		slots = slots.filter(func(slot: Array) -> bool: return slot[1] < opening.x - 0.25 or slot[0] > opening.y + 0.25)
		slots.append([opening.x, opening.y])
		slots.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	# Keep the reveal returns off the perpendicular survey jogs at the ends.
	var margin := 0.08
	_kquad(0.0, margin, foot, string_y, 0.0, TN_STONE)
	_kquad(span - margin, span, foot, string_y, 0.0, TN_STONE)
	kit_face(-0.48)
	kit_slotted_wall(margin, span - margin, foot, string_y, slots, TN_STONE, TN_FRAME,
			M_STONE, 1.15, 0.60, 0.48)
	# Separate the sash from the backing at v=-0.44, within the stone reveal.
	kit_face(-0.445)
	for slot: Array in slots:
		var opening_hw := (float(slot[1]) - float(slot[0])) * 0.5
		if opening_hw > 1.2:
			continue
		kit_casement(float(slot[0]) + opening_hw, maxf(foot + 0.75, _g + 0.24), 5.05, opening_hw - 0.13,
				TN_FRAME, TN_GLASS, Bars.MULLION, false)
	kit_face(0.0)
	kit_ledge(0.07, span - 0.07, string_y, 0.18, TN_STONE, 0.16)
	kit_shade(0.08, span - 0.08, string_y - 0.06, 0.14, TN_STONE)
	var hw := minf(0.78, span * 0.25)
	kit_casements(centres, [_g + 8.25, _g + 12.7], 2.75, hw, TN_FRAME, TN_GLASS, Bars.CROSS, true)
	for u: float in centres:
		var half_pair := minf(0.48, hw * 0.72)
		kit_casements([u - half_pair, u + half_pair], [_g + 17.25], 0.87, half_pair * 0.62,
				TN_FRAME, TN_GLASS, Bars.NONE, false)


func _tn_grid_block(span: float, roof: float) -> void:
	var width := 6.4
	_kbox(0.24, 0.24 + width, -4.4, 0.48, _g + TN_STRING, roof + 1.6, TN_WALL)
	kit_face(0.48)
	kit_curtain_grid(0.79, width - 0.18, [_g + 15.55, _g + 17.05, _g + 18.55, _g + 20.05, _g + 21.55],
			4, TN_GLASS.darkened(0.2), TN_STONE, [], M_PAVILION, 0.25, 0.25)
	kit_face(0.0)
	kit_ledge(width + 0.35, span - 0.09, _g + TN_STRING, 0.18, TN_STONE, 0.16)
	kit_casements([span - 2.5], [_g + 8.25, _g + 12.7, _g + 17.25], 2.15, 0.57, TN_FRAME, TN_GLASS,
			Bars.CROSS, true)


func _tn_roof(ring: PackedVector2Array, roof: float) -> void:
	var court := PackedVector2Array(TN_COURT)
	var court_floor := _g + 5.25
	_cap_holes(ring, [court], roof, TN_ROOF)
	_cap(court, court_floor, TN_ROOF.lightened(0.15))
	for i in court.size():
		var a := court[i]
		var b := court[(i + 1) % court.size()]
		var inward := -_out(court, a, b)
		_wall(a, b, court_floor, roof, inward, TN_END)
		var span := kit_front_out(a, b, inward)
		kit_panes(_spread(0.55, span - 0.55, maxi(1, roundi(span / 3.1))),
				[_g + 8.0, _g + 11.8, _g + 15.55, _g + 18.55], 0.89, 1.55, TN_GLASS)
	kit_ledge_ring(kit_ccw(ring), roof - 0.54, 0.32, TN_STONE.darkened(0.09), 0.24)
	kit_ledge_ring(kit_ccw(ring), roof - 0.21, 0.25, TN_WALL, 0.40)
	var corner_span := _ww_front(ring, 37)
	kit_silhouette([Vector2(0.38, roof + 0.12), Vector2(0.38 + 1.1, roof + 0.82),
			Vector2(corner_span - 1.15, roof + 0.82), Vector2(corner_span - 0.34, roof + 0.12)],
			roof + 0.03, 0.44, TN_STONE, TN_ROOF)
	var axis := _a
	for plant: Array in TN_PLANT:
		var centre: Vector2 = plant[0]
		kit_front(centre, centre + axis)
		_lbox(0.0, 0.0, float(plant[1]) * 0.5, float(plant[2]) * 0.5, roof,
				roof + float(plant[3]), TN_END.darkened(0.22), M_STONE, TN_ROOF.lightened(0.12))
	kit_front(Vector2(-986.4, -958.0), Vector2(-986.4, -958.0) + axis)
	_lbox(-0.45, 0.15, 4.6, 2.9, roof + 2.0, roof + 3.35, TN_END, M_STONE, TN_ROOF)
