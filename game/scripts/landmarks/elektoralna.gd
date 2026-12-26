extends "res://scripts/landmarks/shared.gd"
## Główny Urząd Miar, Elektoralna 2. The plan and roof break lines come from the north-up
## 3D Tiles view. The 35 street bays follow the h330 Street Views and the oblique entrances.

const GUM_O := Vector2(-1514.8, -855.2)
const GUM_U := Vector2(-0.8659, 0.5002)
const GUM_V := Vector2(-0.5002, -0.8659)
const GUM_CENTRE := Vector2(-1577.3, -866.3)  # centre of the filled, unnamed OSM office
const GUM_STREET_BOUNDS := [0.0, 20.9, 41.0, 61.7, 81.0, 101.1]
const GUM_STREET_RHYTHM := [1, 1, 1, 1, 1, 1, 1]
const GUM_STREET_REAR := 18.0
const GUM_STREET_RIDGE := 8.5
const GUM_STREET_EAVE := 15.2
const GUM_RECESS_EAVE := 14.6
const GUM_RECESS_DEPTH := 1.6
const GUM_CROSS_EAST := 21.3
const GUM_CROSS_WEST := 40.6
const GUM_CROSS_END := 19.4

# Roof vertices use (u, height above the street datum, v).
const GUM_EAST_EDGE := [
	Vector3(6.0, 18.0, GUM_STREET_REAR), Vector3(6.0, 18.0, 19.2),
	Vector3(2.0, 18.0, 21.3), Vector3(2.0, 18.0, 23.0),
	Vector3(0.0, 18.0, 23.0), Vector3(0.0, 18.0, 66.2),
]
const GUM_EAST_RIDGE := Vector3(7.4, 21.6, 24.0)
const GUM_EAST_JOINT := Vector3(7.4, 21.6, 58.0)
const GUM_MID_RIDGE := Vector3(53.0, 21.6, 26.0)
const GUM_MID_JOINT := Vector3(53.0, 21.6, 58.0)
const GUM_WEST_JOINT := Vector3(99.2, 21.6, 58.0)
const GUM_EAST_COURT_CORNER := Vector3(15.6, 18.0, 49.0)
const GUM_MID_EAST_CORNER := Vector3(45.4, 18.0, 49.0)
const GUM_MID_WEST_CORNER := Vector3(60.2, 18.0, 49.0)
const GUM_WEST_COURT_CORNER := Vector3(90.5, 18.0, 49.0)
const GUM_MID_CHAMFER := [
	Vector3(55.8, 18.0, GUM_STREET_REAR), Vector3(55.8, 18.0, 21.0),
	Vector3(57.4, 18.0, 21.0), Vector3(60.2, 18.0, 24.0),
]
const GUM_WEST_FRONT := Vector3(100.4, 18.0, GUM_STREET_REAR)
const GUM_PARTY_LOW := Vector3(99.9, 18.0, 32.0)
const GUM_PARTY_HIGH := Vector3(99.9, 21.6, 32.0)
const GUM_PARTY_BACK := Vector3(98.4, 21.27, 64.1)
const GUM_TAIL_JOINT := Vector3(90.5, 18.0, 64.1)
const GUM_TAIL_EAST := Vector3(88.4, 17.0, 83.7)
const GUM_TAIL_WEST := Vector3(97.2, 17.0, 84.2)

const GUM_EAST_COURT := [
	[15.6, GUM_STREET_REAR], [GUM_CROSS_EAST, GUM_STREET_REAR], [GUM_CROSS_EAST, GUM_CROSS_END],
	[GUM_CROSS_WEST, GUM_CROSS_END], [GUM_CROSS_WEST, GUM_STREET_REAR], [45.4, GUM_STREET_REAR],
	[45.4, 49.0], [15.6, 49.0],
]
const GUM_WEST_COURT := [
	[55.8, GUM_STREET_REAR], [90.5, GUM_STREET_REAR], [90.5, 49.0], [60.2, 49.0],
	[60.2, 24.0], [57.4, 21.0], [55.8, 21.0],
]

# Street View h330: cream upper plaster, ochre ashlar, ivory dressings and white joinery.
const GUM_WALL := Color("#e8dfc2")
const GUM_RUSTIC := Color("#dcc592")
const GUM_BASE := Color("#c4b498")
const GUM_TRIM := Color("#f1ede0")
const GUM_FRAME := Color("#f4f2ea")
const GUM_EAVE := Color("#8f8678")
const GUM_CANOPY := Color("#50483e")
# 3D Tiles top: patinated copper close to the bank's, pale setts around a dark planter.
const GUM_COPPER := Color("#7fae97")
const GUM_SETTS := Color("#a9a395")
const GUM_HEDGE := Color("#454b35")
const GUM_SOIL := Color("#5d5545")

var _gum_bottom := 0.0


func _gum_point(u: float, v: float) -> Vector2:
	return GUM_O + u * GUM_U + v * GUM_V


func _gum_plan(p: Vector3) -> Vector2:
	return _gum_point(p.x, p.z)


func _gum_frame() -> void:
	_o = GUM_O
	_a = GUM_U
	_b = GUM_V
	kit_face(0.0)


func _find_urzad_miar() -> void:
	var outline := _tallest_at(GUM_CENTRE)
	if outline.is_empty():
		return
	var parts := _parts_in(outline, func(b: Dictionary) -> bool: return str(b.get("name", "")) == "")
	var zone: Array = [outline]
	var found_office := false
	for bld: Dictionary in parts:
		var ring := _pts(bld["p"])
		if ring == outline:
			found_office = bld.get("kind", "") == "office"
		else:
			zone.append(ring)
	if not found_office:
		return
	_add_site("urzad_miar", zone)
	sites[-1]["pick_rings"] = zone
	_gum_frame()
	for court: Array in [GUM_EAST_COURT, GUM_WEST_COURT]:
		var ring := _lpoly(court)
		tree_free.append([ring, 0, _box_of([ring])])


func _build_urzad_miar(site: Dictionary) -> void:
	var datum := _gum_point(51.0, 0.0)
	_g = map.terrain_height(datum.x, datum.y)
	_gum_bottom = _ground_under(site["zone"][0]) - 0.5
	kit_lights_reset("urzad_miar")
	kit_use(Use.OFFICE)
	kit_night("public_dark")

	_gum_frame()
	_gum_street_roofs()
	_gum_high_roofs()
	_gum_roof_plant()
	_gum_courts()

	kit_flood(FLOOD_SOFT)
	for i in 5:
		_gum_street_front(i)
	_flood = false
	kit_flood_wall(0.0)
	_gum_wing_walls()


## The junction of a pavilion hip and the lower recess meets the ridge 4 2/3 m
## inside the pavilion. At the street end of the valley the recess reaches 15.2 m.
func _gum_street_roofs() -> void:
	var valley_inset := (18.0 - GUM_STREET_EAVE) / 0.6
	var valley_foot := lerpf(GUM_RECESS_DEPTH, GUM_STREET_RIDGE,
			(GUM_STREET_EAVE - GUM_RECESS_EAVE) / (18.0 - GUM_RECESS_EAVE))
	var cross_y := 16.7
	var cross_v := lerpf(GUM_STREET_REAR, GUM_STREET_RIDGE,
			(cross_y - GUM_STREET_EAVE) / (18.0 - GUM_STREET_EAVE))
	var cross_u := (GUM_CROSS_EAST + GUM_CROSS_WEST) * 0.5
	var cross_ridge := Vector3(cross_u, cross_y, cross_v)
	var cross_hip := Vector3(cross_u, cross_y, GUM_CROSS_END - 2.0)
	var cross_east := Vector3(GUM_CROSS_EAST, GUM_STREET_EAVE, GUM_STREET_REAR)
	var cross_west := Vector3(GUM_CROSS_WEST, GUM_STREET_EAVE, GUM_STREET_REAR)
	var cross_end_east := Vector3(GUM_CROSS_EAST, GUM_STREET_EAVE, GUM_CROSS_END)
	var cross_end_west := Vector3(GUM_CROSS_WEST, GUM_STREET_EAVE, GUM_CROSS_END)

	for i in 5:
		var left: float = GUM_STREET_BOUNDS[i]
		var right: float = GUM_STREET_BOUNDS[i + 1]
		var back_left := Vector3(left, GUM_STREET_EAVE, GUM_STREET_REAR)
		var back_right := Vector3(right if i < 4 else GUM_WEST_FRONT.x, GUM_STREET_EAVE, GUM_STREET_REAR)
		if i % 2 == 0:
			var front_left := Vector3(left, GUM_STREET_EAVE, 0.0)
			var front_right := Vector3(right, GUM_STREET_EAVE, 0.0)
			var ridge_left := Vector3(left + 6.0, 18.8, GUM_STREET_RIDGE)
			var ridge_right := Vector3(right - 6.0, 18.8, GUM_STREET_RIDGE)
			_gum_seamed(front_left, front_right, ridge_left, ridge_right)
			_gum_seamed(back_left, back_right, ridge_left, ridge_right)
			var left_hip := [front_left, back_left, ridge_left]
			var right_hip := [front_right, back_right, ridge_right]
			if i > 0:
				left_hip.insert(1, Vector3(left, GUM_STREET_EAVE, valley_foot))
				left_hip.insert(2, Vector3(left + valley_inset, 18.0, GUM_STREET_RIDGE))
			if i < 4:
				right_hip.insert(1, Vector3(right, GUM_STREET_EAVE, valley_foot))
				right_hip.insert(2, Vector3(right - valley_inset, 18.0, GUM_STREET_RIDGE))
			_gum_pitch(left_hip)
			_gum_pitch(right_hip)
		else:
			var ridge_left := Vector3(left - valley_inset, 18.0, GUM_STREET_RIDGE)
			var ridge_right := Vector3(right + valley_inset, 18.0, GUM_STREET_RIDGE)
			_gum_pitch([
				Vector3(left, GUM_RECESS_EAVE, GUM_RECESS_DEPTH),
				Vector3(right, GUM_RECESS_EAVE, GUM_RECESS_DEPTH),
				Vector3(right, GUM_STREET_EAVE, valley_foot), ridge_right, ridge_left,
				Vector3(left, GUM_STREET_EAVE, valley_foot),
			])
			if i == 1:
				_gum_pitch([ridge_left, ridge_right, back_right, cross_west, cross_ridge, cross_east, back_left])
			else:
				_gum_seamed(back_left, back_right, ridge_left, ridge_right)

	_gum_pitch([cross_east, cross_ridge, cross_hip, cross_end_east])
	_gum_pitch([cross_west, cross_end_west, cross_hip, cross_ridge])
	_gum_pitch([cross_end_east, cross_hip, cross_end_west])


func _gum_high_roofs() -> void:
	var east_tip := Vector3(15.6, 18.0, GUM_STREET_REAR)
	# East wing hip towards Elektoralna, then its long pitches into the rear roof.
	_gum_pitch([GUM_EAST_EDGE[0], east_tip, GUM_EAST_RIDGE, GUM_EAST_EDGE[4],
		GUM_EAST_EDGE[3], GUM_EAST_EDGE[2], GUM_EAST_EDGE[1]])
	_gum_seamed(GUM_EAST_EDGE[4], GUM_EAST_EDGE[5], GUM_EAST_RIDGE, GUM_EAST_JOINT)
	_gum_seamed(east_tip, GUM_EAST_COURT_CORNER, GUM_EAST_RIDGE, GUM_EAST_JOINT)

	# Middle wing. Its tapered foot is visible in the west court. Both valleys meet one ridge.
	var mid_tip := Vector3(45.4, 18.0, GUM_STREET_REAR)
	_gum_pitch([mid_tip, GUM_MID_CHAMFER[0], GUM_MID_CHAMFER[1], GUM_MID_CHAMFER[2],
		GUM_MID_CHAMFER[3], GUM_MID_RIDGE])
	_gum_seamed(mid_tip, GUM_MID_EAST_CORNER, GUM_MID_RIDGE, GUM_MID_JOINT)
	_gum_seamed(GUM_MID_CHAMFER[3], GUM_MID_WEST_CORNER, GUM_MID_RIDGE, GUM_MID_JOINT)

	# Rear range: the two court slopes and the hipped outside corner. Shorten the north slope
	# at the two slots between pavilions. Its last bay turns into the west wing and tail.
	_gum_seamed(GUM_EAST_COURT_CORNER, GUM_MID_EAST_CORNER, GUM_EAST_JOINT, GUM_MID_JOINT)
	_gum_seamed(GUM_MID_WEST_CORNER, GUM_WEST_COURT_CORNER, GUM_MID_JOINT, GUM_WEST_JOINT)
	var eaves := _gum_rear_eaves()
	var rear_turn := Vector3(80.0, 21.6, 58.0)
	var pavilion_east := Vector3(22.5, 18.0, 66.2)
	var pavilion_west := Vector3(39.9, 18.0, 66.2)
	var pavilion_hip := Vector3(31.2, 19.05, 64.85)
	var valley_v := lerpf(66.2, 58.0, (pavilion_hip.y - 18.0) / 3.6)
	var pavilion_valley := Vector3(pavilion_hip.x, pavilion_hip.y, valley_v)
	var north: Array = [GUM_EAST_JOINT, rear_turn]
	for i in range(eaves.size() - 2, -1, -1):
		north.append(eaves[i])
		if i == 5:
			north.append_array([pavilion_west, pavilion_valley, pavilion_east])
	_gum_pitch(north)
	_gum_pitch([pavilion_west, pavilion_hip, pavilion_valley])
	_gum_pitch([pavilion_east, pavilion_valley, pavilion_hip])
	_gum_pitch([pavilion_east, pavilion_hip, pavilion_west])
	_gum_pitch([rear_turn, eaves[-2], eaves[-1]])
	_gum_pitch([rear_turn, GUM_WEST_JOINT, GUM_TAIL_JOINT, eaves[-1]])

	# The west wing is a single pitch up to the tenement's stepped party wall.
	var west_tip := Vector3(90.5, GUM_STREET_EAVE, GUM_STREET_REAR)
	var low_step := Vector3(90.5, GUM_STREET_EAVE, 32.0)
	var high_step := Vector3(90.5, 18.0, 32.0)
	_gum_pitch([west_tip, low_step, GUM_PARTY_LOW, GUM_WEST_FRONT])
	_gum_pitch([high_step, GUM_WEST_COURT_CORNER, GUM_WEST_JOINT, GUM_PARTY_HIGH])
	_gum_pitch([GUM_WEST_JOINT, GUM_TAIL_JOINT, GUM_PARTY_BACK])

	var tail_east := Vector3(GUM_TAIL_JOINT.x, 17.0, GUM_TAIL_JOINT.z)
	var tail_west := Vector3(GUM_PARTY_BACK.x, 17.0, GUM_PARTY_BACK.z)
	var tail_ridge_a := Vector3(94.1, 19.6, 69.0)
	var tail_ridge_b := Vector3(93.1, 19.6, 79.1)
	_gum_pitch([tail_east, tail_west, tail_ridge_a])
	_gum_seamed(tail_east, GUM_TAIL_EAST, tail_ridge_a, tail_ridge_b)
	_gum_seamed(tail_west, GUM_TAIL_WEST, tail_ridge_a, tail_ridge_b)
	_gum_pitch([GUM_TAIL_EAST, tail_ridge_b, GUM_TAIL_WEST])


func _gum_rear_eaves() -> Array[Vector3]:
	var slot := 18.0 + 3.6 * (66.2 - 63.6) / (66.2 - 58.0)
	return [
		GUM_EAST_EDGE[-1], Vector3(16.1, 18.0, 66.2), Vector3(16.1, slot, 63.6),
		Vector3(20.3, slot, 63.6), Vector3(20.3, 18.0, 66.2), Vector3(42.2, 18.0, 66.2),
		Vector3(42.2, slot, 63.6), Vector3(46.5, slot, 63.6), Vector3(46.5, 18.0, 66.2),
		Vector3(86.0, 18.0, 66.2), Vector3(86.0, 18.0, 64.1),
	]


func _gum_pitch(corners: Array) -> void:
	var points := PackedVector3Array()
	for p: Vector3 in corners:
		points.append(p + Vector3.UP * _g)
	kit_pitch_polygon(points, GUM_COPPER)


func _gum_seamed(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	var lift := Vector3.UP * _g
	kit_seamed_pitch(a + lift, b + lift, c + lift, d + lift, GUM_COPPER, 1.9)


func _gum_roof_plant() -> void:
	var lead := BANK_ROOF.lerp(GUM_TRIM, 0.53)
	for i in 5:
		var left: float = GUM_STREET_BOUNDS[i]
		var right: float = GUM_STREET_BOUNDS[i + 1]
		var y := 18.1 if i % 2 == 0 else 17.3
		kit_chimney((left + right) * 0.5, 7.3, _g + y - 0.25, 1.45, GUM_BASE, 1.12, lead)
	for u: float in [10.0, 26.0, 34.0, 52.0, 69.0, 74.0, 89.0, 94.5]:
		var raised := u < 20.9 or (u > 41.0 and u < 61.7) or u > 81.0
		kit_chimney(u, 10.1, _g + (18.0 if raised else 17.3), 0.69, lead, 0.66)
	for u: float in [20.0, 28.0, 36.0, 44.0, 57.0, 65.0, 73.0, 81.0]:
		kit_chimney(u, 56.3, _g + 20.65, 0.75, lead, 0.68)
	for v: float in [28.0, 34.0, 40.0, 46.0]:
		kit_chimney(9.2, v, _g + 20.56, 0.78, lead, 0.61)
		kit_chimney(51.3, v, _g + 20.54, 0.76, lead, 0.66)
	for v: float in [39.0, 46.0]:
		kit_chimney(95.0, v, _g + 19.59, 0.73, lead, 0.67)


func _gum_courts() -> void:
	for court: Array in [GUM_EAST_COURT, GUM_WEST_COURT]:
		var plan := PackedVector2Array()
		for p: Array in court:
			plan.append(Vector2(p[0], p[1]))
		kit_terrain_paving(plan, GUM_SETTS)
	var east := _gum_point(32.2, 32.6)
	var west := _gum_point(74.5, 35.7)
	var y: float = map.terrain_height(east.x, east.y) + 0.12
	var outer := _circle(east, 7.2, 24)
	var inner := _circle(east, 6.1, 24)
	_prism(outer, _ground_under(outer) - 0.14, y + 0.8, GUM_HEDGE, Color.TRANSPARENT, M_STONE)
	_mode = M_STONE
	for i in inner.size():
		var a := inner[i]
		var b := inner[(i + 1) % inner.size()]
		_wall(a, b, y, y + 0.8, (east - (a + b) * 0.5).normalized(), GUM_HEDGE.darkened(0.14))
	_strip(inner, outer, y + 0.8, GUM_HEDGE.lightened(0.08))
	_cap(inner, y + 0.14, GUM_SOIL)
	_collide_low(outer, 0.9)
	_varso_tree(east, y + 0.14, 8.0, 4.4)
	_varso_tree(west, map.terrain_height(west.x, west.y) + 0.08, 11.4, 6.1)


func _gum_street_front(i: int) -> void:
	var left: float = GUM_STREET_BOUNDS[i]
	var right: float = GUM_STREET_BOUNDS[i + 1]
	var recess := i % 2 == 1
	var v := GUM_RECESS_DEPTH if recess else 0.0
	var eave := GUM_RECESS_EAVE if recess else GUM_STREET_EAVE
	var a := _gum_point(right, v)
	var b := _gum_point(left, v)
	var width := kit_front(a, b)
	var cols := kit_rhythm(1.0, width - 1.0, GUM_STREET_RHYTHM)
	kit_flood_wall(eave)

	kit_joints(0.12, width - 0.12, _g + 0.18, _g + 1.63, 1.36, 0.55, GUM_BASE)
	kit_joints(0.12, width - 0.12, _g + 1.90, _g + 4.44, 2.65, 0.67, GUM_RUSTIC)
	var plinth := [Vector2(0.06, width - 0.06)]
	if recess:
		plinth = [Vector2(0.06, cols[3] - 1.05), Vector2(cols[3] + 1.05, width - 0.06)]
	for span: Vector2 in plinth:
		kit_ledge(span.x, span.y, _g + 0.13, 0.17, GUM_EAVE, 0.13)
		kit_ledge(span.x, span.y, _g + 1.64, 0.23, GUM_BASE.darkened(0.08), 0.24)
	kit_ledge(0.06, width - 0.06, _g + 6.06, 0.18, GUM_EAVE, 0.34)
	kit_ledge(0.06, width - 0.06, _g + 6.24, 0.22, GUM_TRIM, 0.27)
	kit_ledge(0.06, width - 0.06, _g + 10.53, 0.23, GUM_EAVE, 0.28)
	kit_ledge(0.06, width - 0.06, _g + 10.76, 0.20, GUM_TRIM, 0.19)
	kit_ledge(0.06, width - 0.06, _g + eave - 0.34, 0.34, GUM_EAVE, 0.82)
	kit_ledge(0.06, width - 0.06, _g + eave - 0.79, 0.18, GUM_TRIM, 0.23)
	kit_shade(0.0, width, _g + eave - 0.36, 0.38, GUM_WALL)
	kit_corbel_run(_spread(0.63, width - 0.63, 22), _g + eave - 0.34, 0.62, GUM_TRIM)

	var hw := 0.63 if recess else 0.74
	var impost_from := 0.06
	for j in cols.size():
		var u := cols[j]
		var door_bay := recess and j == 3
		var opening := 1.07 if door_bay else hw + 0.24
		kit_shade(impost_from, u - opening, _g + 4.58, 0.14, GUM_EAVE.lightened(0.42), 0.09)
		impost_from = u + opening
		if door_bay:
			var door := _gum_point((left + right) * 0.5, v)
			var foot: float = map.terrain_height(door.x, door.y)
			kit_face(0.035)
			kit_door(u, foot, 4.2, 0.95, GUM_TRIM, BANK_BROWN, true, BANK_WARM)
			kit_light("urzad_miar/fanlight", u, foot + 3.285, foot + 4.135, 0.85, 0.11, true)
		else:
			kit_panes([u], [_g + 0.63], 1.14, 0.43, BANK_DARK, 0.055, false)
			kit_face(0.08)
			kit_railing(u - 0.57, u + 0.57, _g + 0.64, _g + 1.05, GUM_EAVE, 0.28, 0.046)
			kit_face(0.035)  # lift the pale archivolt clear of the ashlar joints
			kit_tenement_window(u, _g + 2.04, 2.47, hw, GUM_FRAME, GUM_TRIM, Head.ARCH_HOOD, BANK_DARK, Bars.CROSS)
			kit_face(0.105)
			kit_lesenes(u - 0.12, u + 0.12, _g + 4.48 + hw, _g + 4.87 + hw, 1, GUM_TRIM, 0.24)
		kit_face(0.0)
		var head := Head.GABLE if recess else Head.BRACKET_HOOD
		kit_tenement_window(u, _g + 7.01, 2.43, 0.65, GUM_FRAME, GUM_TRIM, head, BANK_DARK, Bars.CROSS)
		kit_casement(u, _g + 11.23, 2.19, 0.60, GUM_FRAME, BANK_DARK, Bars.CROSS)
	kit_shade(impost_from, width - 0.06, _g + 4.58, 0.14, GUM_EAVE.lightened(0.42), 0.09)

	if recess:
		kit_sloped_canopy(0.27, width - 0.27, _g + 6.30, 1.61, GUM_CANOPY, GUM_WALL, PAL_SIGNAL_RED)
		kit_corbel_run(_spread(0.72, width - 0.72, 13), _g + 6.34, 1.43, GUM_CANOPY)
	kit_wall_profile(0.0, width, Vector2.ONE * _gum_bottom, Vector2.ONE * (_g + 1.85), GUM_BASE)
	kit_wall_profile(0.0, width, Vector2.ONE * (_g + 1.85), Vector2.ONE * (_g + 4.47), GUM_RUSTIC)
	kit_wall_profile(0.0, width, Vector2.ONE * (_g + 4.47), Vector2.ONE * (_g + eave), GUM_WALL)
	_collide(PackedVector2Array([a, b]), false)


func _gum_wing_walls() -> void:
	# Street returns at the stepped recesses, with a short flashing wall up to each valley.
	var valley_v := lerpf(GUM_RECESS_DEPTH, GUM_STREET_RIDGE,
			(GUM_STREET_EAVE - GUM_RECESS_EAVE) / (18.0 - GUM_RECESS_EAVE))
	for i in range(1, 5):
		var u: float = GUM_STREET_BOUNDS[i]
		var front := Vector3(u, GUM_STREET_EAVE, 0.0)
		var back := Vector3(u, GUM_STREET_EAVE, GUM_RECESS_DEPTH)
		var valley := Vector3(u, GUM_STREET_EAVE, valley_v)
		if i % 2 == 1:
			_gum_wing_face(back, front)
			_gum_step(valley, back, GUM_STREET_EAVE, GUM_RECESS_EAVE)
		else:
			_gum_wing_face(front, back)
			_gum_step(back, valley, GUM_RECESS_EAVE, GUM_STREET_EAVE)
	var street_east := Vector3(0.0, GUM_STREET_EAVE, GUM_STREET_REAR)
	var street_west := Vector3(GUM_WEST_FRONT.x, GUM_STREET_EAVE, GUM_STREET_REAR)
	_gum_wing_face(Vector3(0.0, GUM_STREET_EAVE, 0.0), street_east, 4, 3)
	_gum_wing_face(street_east, Vector3(GUM_EAST_EDGE[0].x, GUM_STREET_EAVE, GUM_STREET_REAR), 1, 3)
	_gum_wing_face(street_west, Vector3(GUM_STREET_BOUNDS[-1], GUM_STREET_EAVE, 0.0))

	# The outer east and rear walls. The two recessed slots are blind on their returns.
	for i in GUM_EAST_EDGE.size() - 1:
		var bays := 13 if i == 4 else (1 if i == 1 else 0)
		_gum_wing_face(GUM_EAST_EDGE[i], GUM_EAST_EDGE[i + 1], bays)
	var eaves := _gum_rear_eaves()
	eaves.append(GUM_TAIL_JOINT)
	var rear_bays := [4, 0, 1, 0, 7, 0, 1, 0, 13, 0, 1]
	for i in rear_bays.size():
		var width := _gum_wing_face(eaves[i], eaves[i + 1], rear_bays[i])
		if i == 4:
			kit_pediment(width * 0.5, 4.4, _g + 16.53, 1.12, GUM_TRIM, GUM_COPPER.darkened(0.08))

	# Court facades. Three rows on the street range and low west wing, four on the other walls.
	var court_east := GUM_EAST_COURT
	for i in 5:
		var a: Array = court_east[i]
		var b: Array = court_east[i + 1]
		var bays := [2, 0, 8, 0, 2]
		var width := _gum_wing_face(Vector3(a[0], GUM_STREET_EAVE, a[1]),
				Vector3(b[0], GUM_STREET_EAVE, b[1]), bays[i], 3)
		if i == 2:
			# The low cross roof ends above a shallow triangular field and one small arch.
			var mid := width * 0.5
			kit_face(0.035)
			kit_wall_profile(0.38, mid, Vector2.ONE * (_g + 13.32), Vector2(_g + 13.32, _g + 14.90), GUM_TRIM)
			kit_wall_profile(mid, width - 0.38, Vector2.ONE * (_g + 13.32), Vector2(_g + 14.90, _g + 13.32), GUM_TRIM)
			kit_round_window(_w(mid, _face), _a, _b, _g + 13.55, _g + 13.99, 0.35, GUM_BASE, BANK_DARK, 0.12)
			kit_face(0.0)
	var east_tip := Vector3(15.6, 18.0, GUM_STREET_REAR)
	var mid_tip := Vector3(45.4, 18.0, GUM_STREET_REAR)
	_gum_wing_face(mid_tip, GUM_MID_EAST_CORNER, 9)
	_gum_wing_face(GUM_MID_EAST_CORNER, GUM_EAST_COURT_CORNER, 9)
	_gum_wing_face(GUM_EAST_COURT_CORNER, east_tip, 9)
	_gum_step(GUM_EAST_EDGE[0], east_tip, GUM_STREET_EAVE, GUM_STREET_EAVE, -GUM_V)
	_gum_step(mid_tip, GUM_MID_CHAMFER[0], GUM_STREET_EAVE, GUM_STREET_EAVE, -GUM_V)

	var west_tip := Vector3(90.5, GUM_STREET_EAVE, GUM_STREET_REAR)
	var low_step := Vector3(90.5, GUM_STREET_EAVE, 32.0)
	var high_step := Vector3(90.5, 18.0, 32.0)
	_gum_wing_face(Vector3(GUM_MID_CHAMFER[0].x, GUM_STREET_EAVE, GUM_STREET_REAR), west_tip, 12, 3)
	_gum_wing_face(west_tip, low_step, 4, 3)
	_gum_wing_face(high_step, GUM_WEST_COURT_CORNER, 5)
	_gum_wing_face(GUM_WEST_COURT_CORNER, GUM_MID_WEST_CORNER, 9)
	_gum_wing_face(GUM_MID_WEST_CORNER, GUM_MID_CHAMFER[-1], 7)
	for i in range(GUM_MID_CHAMFER.size() - 1, 0, -1):
		_gum_wing_face(GUM_MID_CHAMFER[i], GUM_MID_CHAMFER[i - 1], 1 if i == 3 else 0)
	_gum_step(west_tip, GUM_WEST_FRONT, GUM_STREET_EAVE, GUM_STREET_EAVE, -GUM_V)
	_gum_step(high_step, GUM_PARTY_HIGH, low_step.y, GUM_PARTY_LOW.y, -GUM_V)

	# The five small windows on the largely blank party wall and the four-storey tail.
	var width := _gum_wing_face(GUM_PARTY_LOW, GUM_WEST_FRONT)
	kit_panes([width * 0.55], [_g + 13.65], 0.52, 0.85, BANK_DARK)
	width = _gum_wing_face(GUM_WEST_JOINT, GUM_PARTY_HIGH)
	kit_panes([width * 0.20, width * 0.48, width * 0.55, width * 0.62], [_g + 15.6], 0.49, 0.83, BANK_DARK)
	_gum_wing_face(GUM_PARTY_BACK, GUM_WEST_JOINT)
	_gum_wing_face(Vector3(GUM_TAIL_WEST.x, 17.0, GUM_TAIL_WEST.z),
			Vector3(GUM_PARTY_BACK.x, 17.0, GUM_PARTY_BACK.z))
	_gum_wing_face(GUM_TAIL_EAST, GUM_TAIL_WEST, 3)
	_gum_wing_face(Vector3(GUM_TAIL_JOINT.x, 17.0, GUM_TAIL_JOINT.z), GUM_TAIL_EAST, 6)
	_gum_step(GUM_TAIL_JOINT, GUM_PARTY_BACK, 17.0, 17.0, GUM_V)


## The edge is walked with the outside on the left. Each wing supplies its own collision
## edges, sharing the open joins to adjoining wings. The thin eave stripe follows the roof.
func _gum_wing_face(a: Vector3, b: Vector3, bays := 0, floors := 4) -> float:
	var from := _gum_plan(a)
	var to := _gum_plan(b)
	var width := kit_front(from, to)
	var top := Vector2(a.y, b.y) + Vector2.ONE * _g
	var body_top := top - Vector2.ONE * 0.24
	var base := Vector2.ONE * _gum_bottom
	if bays > 0:
		var centres := _spread(width / (2.0 * bays), width - width / (2.0 * bays), bays)
		var sills := [1.82, 6.15, 10.22, 14.52] if floors == 4 else [1.82, 6.99, 11.06]
		var heights := [2.38, 2.35, 2.22, 1.48] if floors == 4 else [2.38, 2.34, 2.05]
		for i in floors:
			kit_panes(centres, [_g + sills[i]], minf(1.28, width / bays * 0.49), heights[i], BANK_DARK)
		var belt := Vector2.ONE * (_g + 5.45)
		kit_wall_profile(0.0, width, base, belt, GUM_WALL)
		kit_wall_profile(0.0, width, belt, belt + Vector2.ONE * 0.15, GUM_EAVE.lightened(0.18))
		base = belt + Vector2.ONE * 0.15
	kit_wall_profile(0.0, width, base, body_top, GUM_WALL)
	kit_wall_profile(0.0, width, body_top, top, GUM_EAVE)
	_collide(PackedVector2Array([from, to]), false)
	return width


func _gum_step(a: Vector3, b: Vector3, bottom_a: float, bottom_b: float, out := Vector2.ZERO) -> void:
	var from := _gum_plan(a)
	var to := _gum_plan(b)
	var width := kit_front(from, to)
	var low := Vector2(bottom_a, bottom_b) + Vector2.ONE * _g
	var top := Vector2(a.y, b.y) + Vector2.ONE * _g
	if out.dot(_b) < 0.0:
		kit_front(to, from)
		low = Vector2(low.y, low.x)
		top = Vector2(top.y, top.x)
	var fascia := Vector2(maxf(low.x, top.x - 0.19), maxf(low.y, top.y - 0.19))
	kit_wall_profile(0.0, width, low, fascia, GUM_WALL)
	kit_wall_profile(0.0, width, fascia, top, GUM_EAVE)
