extends "res://scripts/landmarks/shared.gd"
## Nowy Świat's west side at Holy Cross. The palace and its flat south range share one mapped
## ring. The Filologii Klasycznej house has its own ring and party wall with the palace.

const PALACE_SITE := "Pałac Zamoyskich"
const HOUSE_SITE := "Instytut Filologii Klasycznej UW"
const HOUSE_KEY := "kp_nowy_swiat_69"

## The major wall planes of buildings[228], north to south. The 0.3 m jamb serrations in
## the mapped ring give way to kit reveals. Keep the deeper steps between the facade groups.
const ZAM_EAST: Array[Vector2] = [
	Vector2(-443.20, -468.30), Vector2(-441.50, -458.10),
	Vector2(-441.93, -458.00), Vector2(-437.61, -427.57),
	Vector2(-436.90, -427.60), Vector2(-435.00, -414.20),
	Vector2(-435.37, -414.10), Vector2(-431.61, -387.50),
	Vector2(-431.00, -387.51), Vector2(-429.82, -376.10),
]
const ZAM_WEST: Array[Vector2] = [
	Vector2(-458.90, -463.50), Vector2(-457.30, -452.90),
	Vector2(-456.80, -453.00), Vector2(-453.10, -428.10),
	Vector2(-453.90, -427.90), Vector2(-450.70, -406.00),
	Vector2(-449.90, -406.10), Vector2(-446.30, -382.40),
	Vector2(-446.80, -382.30), Vector2(-445.30, -372.10),
]
## The flat range continues to the oblique wall on Świętokrzyska.
const ZAM_END: Array[Vector2] = [Vector2(-425.40, -346.70), Vector2(-440.30, -342.90)]

const ZAM_EAVE := 18.10
const ZAM_RIDGE := 22.10
const ZAM_DECK := 16.90
const HOUSE_EAVE := 12.45
const HOUSE_RIDGE := 16.72

## Daylight colours read from the stone and roofs in the August 2021 and close orbit views.
const ZAM_STONE := Color("#aaa297")
const ZAM_BASE := Color("#989086")
const ZAM_TRIM := Color("#c4bbae")
const ZAM_SHEET := Color("#bdc3c7")
const HOUSE_STUCCO := Color("#dac089")
const HOUSE_BASE := Color("#cdb2a5")
const HOUSE_TRIM := Color("#a79478")
const HOUSE_TILE := Color("#76544b")


func _find_zamoyski() -> void:
	# A second Pałac Zamoyskich stands by Foksal. Pick the outline on this street.
	var ring := _landmark_near(PALACE_SITE, Vector2(-440.0, -413.0), 40.0)
	_add_site("zamoyski", [ring])


func _find_kp_nowy_swiat_69() -> void:
	var ring := _landmark_near(HOUSE_SITE, Vector2(-456.0, -485.0), 25.0)
	if ring.size() < 3:
		return
	_add_site(HOUSE_KEY, [ring])
	sites[-1]["quiet"] = true
	sites[-1]["replaces_photo_front"] = "b142"


func _build_zamoyski(site: Dictionary) -> void:
	var raw: PackedVector2Array = site["zone"][0]
	_g = _ground_under(raw)
	_mode = M_STONE
	kit_flood(FLOOD_SOFT)
	kit_flood_wall(ZAM_EAVE)
	var palace := PackedVector2Array(ZAM_EAST)
	var west := PackedVector2Array(ZAM_WEST)
	west.reverse()
	palace.append_array(west)
	palace = kit_ccw(palace)
	var south := kit_ccw(PackedVector2Array([ZAM_EAST[-1], ZAM_END[0], ZAM_END[1], ZAM_WEST[-1]]))

	for i in palace.size():
		var a := palace[i]
		var b := palace[(i + 1) % palace.size()]
		var out := _out(palace, a, b)
		var at_deck := (a == ZAM_EAST[-1] or a == ZAM_WEST[-1]) and (b == ZAM_EAST[-1] or b == ZAM_WEST[-1])
		if not at_deck:
			_wall(a, b, _g - 0.65, _g + 4.9, out, ZAM_BASE)
		_wall(a, b, _g + (ZAM_DECK + 0.62 if at_deck else 4.9), _g + ZAM_EAVE, out, ZAM_STONE)
	kit_flood_wall(ZAM_DECK)
	for i in south.size():
		var a := south[i]
		var b := south[(i + 1) % south.size()]
		var out := _out(south, a, b)
		if out.y > -0.65:
			_wall(a, b, _g - 0.65, _g + ZAM_DECK, out, ZAM_STONE.darkened(0.07))
	kit_moulded_cornice_ring(palace, _g + ZAM_EAVE - 0.90, 0.90, 0.70,
			ZAM_BASE.darkened(0.18), ZAM_TRIM, ZAM_TRIM.darkened(0.18), -0.48)
	kit_ledge_ring(south, _g + ZAM_DECK - 0.68, 0.34, ZAM_TRIM.darkened(0.10), 0.27)
	_flood = false  # Roof sheet and plant stay dark.
	_zamoyski_sheet()
	_zamoyski_deck(south)
	kit_flood(FLOOD_SOFT)
	kit_flood_wall(ZAM_EAVE)
	_zamoyski_fronts(palace)
	kit_flood_wall(ZAM_DECK)
	_zamoyski_south_fronts(south)

	# The internal join between the two roof volumes has no second run of collision.
	var exterior := PackedVector2Array(ZAM_EAST)
	exterior.append_array(PackedVector2Array(ZAM_END))
	exterior.append_array(west)
	kit_ledge_ring(kit_ccw(exterior), _g + 0.06, 0.57, ZAM_PLINTH, 0.12)
	_collide(exterior)


func _build_kp_nowy_swiat_69(site: Dictionary) -> void:
	var raw: PackedVector2Array = site["zone"][0]
	var ring := kit_ccw(_simplify(raw, 0.42))
	_g = _ground_under(raw)
	_mode = M_STONE
	_prism(ring, _g - 0.65, _g + 4.25, HOUSE_BASE, Color.TRANSPARENT)
	_prism(ring, _g + 4.25, _g + HOUSE_EAVE, HOUSE_STUCCO, Color.TRANSPARENT)
	kit_moulded_cornice_ring(ring, _g + HOUSE_EAVE - 0.62, 0.62, 0.42,
			HOUSE_TRIM, PAL_CREAM_STONE, HOUSE_TRIM, -0.23)

	# The house is a trapezoid. Put the hips along its two party ends so the slopes close
	# against the real angled walls rather than a rectangular roof overhanging the street.
	var eaves := _ring_out(ring, 0.23)
	kit_front(Vector2.ZERO, Vector2.RIGHT)
	kit_night("public_dark")
	for i in eaves.size():
		var a := eaves[i]
		var b := eaves[(i + 1) % eaves.size()]
		if a.distance_to(b) > 25.0:
			var opposite_a := eaves[(i + 3) % eaves.size()]
			var opposite_b := eaves[(i + 2) % eaves.size()]
			var start := a.lerp(opposite_a, 0.5).lerp(b.lerp(opposite_b, 0.5), 0.14)
			var finish := a.lerp(opposite_a, 0.5).lerp(b.lerp(opposite_b, 0.5), 0.86)
			kit_seamed_pitch(_zam_at(a, HOUSE_EAVE), _zam_at(b, HOUSE_EAVE), _zam_at(start, HOUSE_RIDGE),
					_zam_at(finish, HOUSE_RIDGE), HOUSE_TILE, NO_SEAMS)
			var normal := _zam_gradient(_zam_at(a, HOUSE_EAVE), _zam_at(b, HOUSE_EAVE), _zam_at(start, HOUSE_RIDGE))
			for bay in 9:
				var t := (float(bay) + 0.5) / 9.0
				var toe := a.lerp(b, t)
				var at := toe.lerp(start.lerp(finish, t), 0.24)
				var y := _g + HOUSE_EAVE + (at - a).dot(normal)
				kit_gabled_dormer(at, -normal.normalized(), y, 1.38, 1.12, normal.length(),
						PAL_CREAM_STONE, PAL_ROOF_DARK.lightened(0.10), PAL_WHITE_STONE)
			if normal.x > 0.0:
				for t: float in [0.27, 0.56, 0.80]:
					var at := start.lerp(finish, t).lerp(a.lerp(b, t), 0.18)
					kit_chimney(at.x, at.y, _g + HOUSE_EAVE + (at - a).dot(normal) - 0.18,
							0.97, PAL_CREAM_STONE, 0.61, HOUSE_TRIM)
		else:
			var start := a.lerp(b, 0.5)
			var finish := eaves[(i + 3) % eaves.size()].lerp(eaves[(i + 2) % eaves.size()], 0.5)
			var hip := _zam_at(start.lerp(finish, 0.14), HOUSE_RIDGE)
			kit_seamed_pitch(_zam_at(a, HOUSE_EAVE), _zam_at(b, HOUSE_EAVE), hip, hip, HOUSE_TILE.darkened(0.08), NO_SEAMS)
	_kp_house_fronts(ring)
	_collide(ring)


## Plan point to a roof point in the world frame used by kit_seamed_pitch.
func _zam_at(p: Vector2, height: float) -> Vector3:
	return Vector3(p.x, _g + height, p.y)


## Rise of a roof plane per metre of world x and z, used to seat flashings and dormers on it.
func _zam_gradient(a: Vector3, b: Vector3, c: Vector3) -> Vector2:
	var n := (b - a).cross(c - a)
	return Vector2(-n.x, -n.z) / n.y


## The eave has separate planes over the two end groups and the cross-gabled street risalit.
## Roof knots follow the broad plan breaks. The cornice sits beneath the overhang between knots.
func _zamoyski_sheet() -> void:
	kit_front(Vector2.ZERO, Vector2.RIGHT)
	var east: Array[Vector2] = [ZAM_EAST[0] + Vector2(0.48, -0.46),
			ZAM_EAST[1] + Vector2(0.48, 0), ZAM_EAST[4] + Vector2(0.48, 0),
			ZAM_EAST[5] + Vector2(0.48, 0), ZAM_EAST[8] + Vector2(0.48, 0),
			ZAM_EAST[-1] + Vector2(0.48, 0.46)]
	var west: Array[Vector2] = [ZAM_WEST[0] + Vector2(-0.48, -0.32),
			ZAM_WEST[1] + Vector2(-0.48, 0), ZAM_WEST[4] + Vector2(-0.48, 0),
			ZAM_WEST[4].lerp(ZAM_WEST[5], 0.63) + Vector2(-0.48, 0), ZAM_WEST[8] + Vector2(-0.48, 0),
			ZAM_WEST[-1] + Vector2(-0.48, 0.58)]
	var ridge: Array[Vector3] = []
	var crown := [0.27, 0.27, 0.0, 0.0, 0.27, 0.27]
	for i in east.size():
		var at := east[i].lerp(west[i], 0.5)
		if i == 0 or i == east.size() - 1:
			var next := 1 if i == 0 else i - 1
			at = at.lerp(east[next].lerp(west[next], 0.5), 0.62)
		ridge.append(_zam_at(at, ZAM_RIDGE + (0.27 if i == 0 or i == east.size() - 1 else 0.0)))
	for i in east.size() - 1:
		var a := _zam_at(east[i], ZAM_EAVE + float(crown[i]))
		var b := _zam_at(east[i + 1], ZAM_EAVE + float(crown[i + 1]))
		_zamoyski_eave_return(a, b, Vector2.RIGHT)
		if i == 2:
			# The valley lines meet the main roof at one ridge point. There is no hidden roof
			# under the cross-gable or doubled sheet surface along the two valleys.
			var meet := ridge[i].lerp(ridge[i + 1], 0.5)
			var apex := a.lerp(b, 0.5) + Vector3.UP * 2.68
			kit_seamed_pitch(a, apex, meet, meet, ZAM_SHEET.darkened(0.03), NO_SEAMS)
			kit_seamed_pitch(apex, b, meet, meet, ZAM_SHEET, NO_SEAMS)
			_zamoyski_rooflights(a, apex, meet, meet, [Vector2(0.40, 0.38), Vector2(0.87, 0.38)])
			kit_seamed_pitch(a, meet, ridge[i], ridge[i], ZAM_SHEET, NO_SEAMS)
			kit_seamed_pitch(meet, b, ridge[i + 1], ridge[i + 1], ZAM_SHEET, NO_SEAMS)
			var trim := kit_front_out(east[i], east[i + 1], Vector2.RIGHT)
			kit_pediment(trim * 0.5, trim * 0.5, _g + ZAM_EAVE, 2.68, ZAM_TRIM, ZAM_SHEET,
					0.15, ZAM_BASE.darkened(0.12), 0.24)
			kit_face(0.15)
			kit_cartouche(trim * 0.5, _g + ZAM_EAVE + 1.06, 1.32, 0.94, ZAM_TRIM.darkened(0.08))
			kit_front(Vector2.ZERO, Vector2.RIGHT)
		else:
			kit_seamed_pitch(a, b, ridge[i], ridge[i + 1], ZAM_SHEET, NO_SEAMS)
			if i == 1 or i == 3:
				var east_lights := [Vector2(0.30, 0.67), Vector2(0.39, 0.67), Vector2(0.62, 0.68)] if i == 1 else [Vector2(0.49, 0.60), Vector2(0.75, 0.65)]
				_zamoyski_rooflights(a, b, ridge[i], ridge[i + 1], east_lights)
		var wa := _zam_at(west[i], ZAM_EAVE + float(crown[i]))
		var wb := _zam_at(west[i + 1], ZAM_EAVE + float(crown[i + 1]))
		_zamoyski_eave_return(wa, wb, Vector2.LEFT)
		kit_seamed_pitch(wa, wb, ridge[i], ridge[i + 1], ZAM_SHEET.darkened(0.04), NO_SEAMS)
		if i > 0 and i < 4:
			_zamoyski_rooflights(wa, wb, ridge[i], ridge[i + 1], [Vector2(0.30, 0.69), Vector2(0.57, 0.71), Vector2(0.74, 0.69)])
	for end in [0, east.size() - 1]:
		var a := _zam_at(east[end], ZAM_EAVE + float(crown[end]))
		var b := _zam_at(west[end], ZAM_EAVE + float(crown[end]))
		_zamoyski_eave_return(a, b, Vector2.UP if end == 0 else Vector2.DOWN)
		kit_seamed_pitch(a, b, ridge[end], ridge[end], ZAM_SHEET.darkened(0.06), NO_SEAMS)
	for index in ridge.size():
		var at := ridge[index]
		kit_chimney(at.x - 0.22, at.z, at.y - 0.48, 1.85, ZAM_TRIM.lightened(0.10), 1.05, PAL_ROOF_GREY)


## Close the raised roof edge to the cornice, including the short falls to the lower runs.
func _zamoyski_eave_return(a: Vector3, b: Vector3, out: Vector2) -> void:
	var base := _g + ZAM_EAVE - 0.12
	var along := Vector2(b.x - a.x, b.z - a.z).normalized()
	var n := Vector2(-along.y, along.x)
	if n.dot(out) < 0.0:
		n = -n
	_quad(Vector3(a.x, base, a.z), Vector3(b.x, base, b.z), b, a,
			Vector3(n.x, 0.0, n.y), ZAM_TRIM)


## A skylight's centre follows the same two triangles as the kit's roof plane.
func _zamoyski_rooflights(a: Vector3, b: Vector3, d: Vector3, c: Vector3, places: Array) -> void:
	for p: Vector2 in places:
		var at := a.lerp(b, p.x).lerp(d.lerp(c, p.x), p.y)
		var second := (c - a).cross(at - a).y * (c - a).cross(b - a).y < 0.0 and not c.is_equal_approx(d)
		var gradient := _zam_gradient(a, c, d) if second else _zam_gradient(a, b, c)
		at.y = a.y + Vector2(at.x - a.x, at.z - a.z).dot(gradient)
		kit_pitch_rooflight(at, Vector2(1.15, 1.42), gradient, PAL_DARK_STEEL, PAL_GLASS_NAVY)


## The lower deck is set into the lip along four non-square sides, above the flat range.
func _zamoyski_deck(ring: PackedVector2Array) -> void:
	var inner := _ring_out(ring, -0.38)
	var y := _g + ZAM_DECK
	var top := y + 0.62
	_prism(ring, y, top, ZAM_TRIM.darkened(0.20), Color.TRANSPARENT)
	for i in inner.size():
		var a := inner[i]
		var b := inner[(i + 1) % inner.size()]
		_wall(a, b, y, top, -_out(inner, a, b), PAL_ROOF_DARK)
	_strip(inner, ring, top, ZAM_TRIM)
	_cap(inner, y, PAL_ROOF_DARK)
	kit_front(Vector2.ZERO, Vector2.RIGHT)
	for duct: Vector4 in [Vector4(-440.4, -369.1, 0.95, 1.45), Vector4(-437.5, -366.7, 0.78, 1.10),
			Vector4(-440.5, -363.4, 0.68, 1.60), Vector4(-436.0, -362.3, 0.54, 0.95),
			Vector4(-439.8, -358.8, 1.10, 1.60), Vector4(-434.1, -357.3, 0.70, 1.10),
			Vector4(-439.1, -355.2, 0.72, 1.24), Vector4(-434.2, -352.8, 0.55, 1.05)]:
		_lbox(duct.x, duct.y, duct.z * 0.55, duct.w * 0.55, y - 0.04, y + 0.52, PAL_ALUMINIUM.darkened(0.10))
		_lbox(duct.x + 0.24, duct.y, duct.z * 0.36, duct.w * 0.42, y + 0.52, y + 0.88, PAL_ALUMINIUM)


## Palace bays by facade group, in plan order. Only the constrained middle bay widths differ
## on the east, with taller door leaves behind the portico in the three central axes.
const ZAM_EAST_BAYS := [[1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1.22, 1, 1],
		[1, 1, 1, 1, 1, 1, 1], [1, 1, 1]]
const ZAM_WEST_BAYS := [[1, 1, 1], [1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1.25, 1, 1, 1],
		[1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1]]
const ZAM_SILLS := [5.83, 10.28, 14.34]
const ZAM_WINDOWS := [2.64, 2.28, 1.80]
const ZAM_SASH := Color("#504942")
const ZAM_WOOD := Color("#423830")
const ZAM_PLINTH := Color("#817b72")


## East and garden fronts turn at each risalit. Trim and base courses follow the same planes.
func _zamoyski_fronts(ring: PackedVector2Array) -> void:
	kit_night("public_dark")
	kit_ledge_ring(ring, _g + 4.55, 0.40, ZAM_TRIM.darkened(0.08), 0.36)
	kit_ledge_ring(ring, _g + 9.40, 0.24, ZAM_TRIM, 0.28)
	kit_ledge_ring(ring, _g + 13.49, 0.20, ZAM_TRIM.darkened(0.12), 0.22)
	for side in 2:
		var east := side == 0
		var points := ZAM_EAST if east else ZAM_WEST
		var rhythms := ZAM_EAST_BAYS if east else ZAM_WEST_BAYS
		for group in rhythms.size():
			var a := points[group * 2]
			var b := points[group * 2 + 1]
			var width := kit_front_out(a, b, Vector2.RIGHT if east else Vector2.LEFT)
			kit_flat(0.0)  # Profile: public_dark. Offices stay dark upstairs after hours.
			var bays := kit_rhythm(0.30, width - 0.30, rhythms[group])
			kit_shade(0.04, width - 0.04, _g + ZAM_EAVE - 0.86, 0.34, ZAM_STONE, 0.06)
			if east:
				if group != 2:
					kit_bands(0.08, width - 0.08, _g + 0.66, _g + 4.51, 0.48, ZAM_BASE)
				if group % 2 == 0:
					# The outer and centre pavilions have a deeper frieze, with consoles under the eave.
					kit_ledge(0.03, width - 0.03, _g + 16.86, 0.26, ZAM_TRIM.darkened(0.09), 0.34)
					kit_shade(0.17, width - 0.17, _g + 16.82, 0.18, ZAM_STONE, 0.16)
			else:
				for row in ZAM_SILLS.size():
					if group == 2 and row == 0:
						kit_casements(bays, [_g + float(ZAM_SILLS[row])], ZAM_WINDOWS[row], 0.58,
								ZAM_SASH, PAL_GLASS_DARK, Bars.MULLION, true, ZAM_TRIM)
						continue
					var y := _g + float(ZAM_SILLS[row])
					kit_panes(bays, [y], 1.16, ZAM_WINDOWS[row], PAL_GLASS_DARK.lightened(0.09), 0.075)
			for i in bays.size():
				var u: float = bays[i]
				if east:
					for row in ZAM_SILLS.size():
						var y := _g + float(ZAM_SILLS[row])
						var h: float = ZAM_WINDOWS[row]
						var head := Head.HOOD if row == 0 else (Head.LINTEL if row == 1 else Head.NONE)
						if row == 0 and group == 2:
							head = Head.BRACKET_HOOD
						kit_tenement_window(u, y, h, 0.61, ZAM_SASH, ZAM_TRIM, head, PAL_GLASS_DARK, Bars.TEE)
				if east and group == 2 and i > 0 and i < bays.size() - 1:
					continue
				if east and (group == 2 or (group == 1 and i == 0)):
					kit_round_window(_w(u, 0.055), _a, _b, _g + 0.75, _g + 2.87, 0.74, ZAM_TRIM, PAL_GLASS_DARK)
				elif east:
					kit_face(0.06)
					kit_casement(u, _g + 0.9, 2.46, 0.59, ZAM_SASH, PAL_GLASS_STEEL.darkened(0.22), Bars.TEE, true, ZAM_TRIM.darkened(0.10))
					kit_face(0.0)
				else:
					var door := group == 2 and i == 3
					kit_round_window(_w(u, 0.0), _a, _b, _g + (0.26 if door else 0.92), _g + 2.80,
							0.88 if door else 0.61, ZAM_BASE.lightened(0.14), ZAM_WOOD if door else PAL_GLASS_DARK,
							0.20, M_STONE if door else -1.0)
			if east and group == 2:
				_zamoyski_portal(width, bays)


## Four columns on high stone bases frame the three east doors. The centre arch is higher,
## with dark fanlights above the timber leaves and a continuous stone entablature.
func _zamoyski_portal(width: float, bays: Array[float]) -> void:
	var u0 := (bays[0] + bays[1]) * 0.5
	var u1 := (bays[3] + bays[4]) * 0.5
	var columns: Array[float] = [u0, (bays[1] + bays[2]) * 0.5, (bays[2] + bays[3]) * 0.5, u1]
	var plinth_y := _g + 1.13
	for u in columns:
		_lbox(u, 0.52, 0.55, 0.60, _g + 0.08, plinth_y - 0.16, ZAM_PLINTH)
		_lbox(u, 0.52, 0.60, 0.65, plinth_y - 0.16, plinth_y, ZAM_TRIM)
		kit_column(u, 0.58, plinth_y, _g + 4.52, ZAM_TRIM.darkened(0.11), 0.33)
	kit_ledge(u0 - 0.68, u1 + 0.68, _g + 4.48, 0.43, ZAM_TRIM, 1.14)
	kit_shade(u0 - 0.69, u1 + 0.69, _g + 4.46, 0.17, ZAM_BASE, 0.12)
	kit_ledge(0.19, width - 0.19, _g + 5.17, 0.28, ZAM_TRIM.darkened(0.10), 0.51)
	for i in range(1, 4):
		var u := bays[i]
		var hw := 0.99 if i == 2 else 0.71
		var spring := _g + (3.14 if i == 2 else 2.65)
		kit_round_window(_w(u, 0.04), _a, _b, _g + 0.32, spring, hw, ZAM_TRIM.darkened(0.06),
				PAL_GLASS_DARK, 0.24, M_PAVILION + 0.03125)
		kit_face(0.14)
		kit_proud_block(u - hw + 0.04, u + hw - 0.04, 0.04, _g + 0.16, spring - 0.04, ZAM_WOOD)
		kit_ledge(u - hw, u + hw, spring - 0.06, 0.11, PAL_OAK.darkened(0.15), 0.11)
		kit_arch_lattice(u, spring + 0.09, spring, hw - 0.08, 0.54, 0.85, 0.034, 0.03, PAL_IRON)
		kit_face(0.18)
		var rows := 4 if i == 2 else 3
		var bottom := _g + 0.28
		var step := (spring - bottom - 0.14) / rows
		for leaf: float in [-1.0, 1.0]:
			var mid := u + leaf * hw * 0.49
			for row in rows:
				var y := bottom + step * row
				kit_proud_block(mid - hw * 0.32, mid + hw * 0.32, 0.045, y + 0.07,
						y + step - 0.08, ZAM_WOOD.lightened(0.085))
		kit_face(0.0)
		if i != 2:
			kit_proud_block(u - 0.60, u + 0.60, 0.095, _g + 3.71, _g + 4.31, ZAM_TRIM.darkened(0.12))
			kit_face(0.095)
			kit_proud_block(u - 0.50, u + 0.50, 0.038, _g + 3.79, _g + 4.23, ZAM_BASE)
			kit_face(0.0)


## South range. Three axes face the crossing, with taller uprights around the upper windows.
## The short paired-column entry seen looking back up Nowy Świat is in the east flank.
func _zamoyski_south_fronts(ring: PackedVector2Array) -> void:
	kit_night("public_dark")
	kit_ledge_ring(ring, _g + 6.65, 0.30, ZAM_TRIM.darkened(0.15), 0.29)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		if out.y < -0.65:
			continue  # the joint below the main hip
		var width := kit_front_out(a, b, out)
		kit_flat(0.0)  # Profile: public_dark.
		var end := out.y > 0.65
		var east := out.x > 0.0 and not end
		var rhythm := [1, 1, 1] if end else [1, 1, 1, 1, 1, 1, 1, 1]
		var bays := kit_rhythm(0.63, width - 0.63, rhythm)
		if east:
			kit_bands(0.05, width - 0.05, _g + 0.65, _g + 4.30, 0.50, ZAM_BASE)
		if end:
			kit_proud_lesenes([bays[0] - 1.37, (bays[0] + bays[1]) * 0.5, (bays[1] + bays[2]) * 0.5,
					bays[2] + 1.37], _g + 6.95, _g + 16.13, 0.48, 0.22, ZAM_TRIM)
		if not east and not end:
			for levels: Vector2 in [Vector2(1.03, 2.16), Vector2(4.55, 1.36), Vector2(7.52, 2.38),
					Vector2(11.02, 1.74), Vector2(14.00, 1.74)]:
				kit_panes(bays, [_g + levels.x], 1.20, levels.y, PAL_GLASS_DARK.lightened(0.09), 0.075)
			continue
		for j in bays.size():
			var u := bays[j]
			for row in 3:
				var y := _g + float([7.52, 11.02, 14.00][row])
				var height := 2.38 if row == 0 else 1.74
				kit_casement(u, y, height, 0.63, ZAM_SASH, PAL_GLASS_DARK, Bars.MULLION, true, ZAM_TRIM)
			kit_face(0.05)
			var entry := east and j == 5
			if entry:
				kit_door(u, _g + 0.16, 3.33, 0.83, ZAM_TRIM, ZAM_WOOD)
				kit_colonnade(u - 1.15, u + 1.15, 2, 0.44, _g + 0.18, _g + 4.13, ZAM_TRIM, 0.27, Order.DORIC)
				kit_ledge(u - 1.55, u + 1.55, _g + 4.11, 0.37, ZAM_TRIM, 0.89)
			else:
				kit_casement(u, _g + 1.03, 2.16 if not end else 1.50, 0.59,
						ZAM_SASH, PAL_GLASS_DARK, Bars.TEE, true, ZAM_TRIM.darkened(0.09))
			kit_casement(u, _g + 4.55, 1.36, 0.55, ZAM_SASH, PAL_GLASS_DARK, Bars.MULLION, false, ZAM_TRIM)
			kit_face(0.0)


## The yellow house has one tall floor with stone hoods, a shorter top row and the pink
## incised shop base. Its two short sides meet the adjacent buildings at the party walls.
func _kp_house_fronts(ring: PackedVector2Array) -> void:
	kit_night("public_dark")
	kit_ledge_ring(ring, _g + 4.13, 0.38, HOUSE_TRIM, 0.26)
	kit_ledge_ring(ring, _g + 8.28, 0.20, HOUSE_TRIM.lightened(0.20), 0.19)
	kit_ledge_ring(ring, _g + 0.15, 0.56, PAL_GREY_GRANITE, 0.10)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		if a.distance_to(b) < 25.0:
			continue
		var out := _out(ring, a, b)
		var width := kit_front_out(a, b, out)
		var east := out.x > 0.0
		kit_flat(0.0)  # Profile: public_dark. Only the ground-floor workspaces and doors stay active.
		var bays := kit_rhythm(0.56, width - 0.56, [1.02, 1, 1, 1, 1, 1, 1.17, 1, 1])
		kit_bands(0.08, width - 0.08, _g + 0.74, _g + 4.10, 0.41, HOUSE_BASE)
		kit_shade(0.08, width - 0.08, _g + 11.88, 0.26, HOUSE_STUCCO, 0.06)
		for j in bays.size():
			var u := bays[j]
			var gate := j == (6 if east else 2)
			var hw := 0.99 if gate else 0.73
			var lit := east and (j == 3 or j == 4)
			kit_round_window(_w(u, 0.058), _a, _b, _g + (0.18 if gate else 0.70), _g + 2.78, hw,
					HOUSE_BASE.lightened(0.18), PAL_GLASS_STEEL.darkened(0.34) if not gate else ZAM_WOOD,
					0.21, M_PAVILION + 0.03125 if lit else (M_STONE if gate else -1.0))
			if not gate:
				kit_face(0.13)
				kit_ledge(u - hw, u + hw, _g + 2.57, 0.09, ZAM_SASH, 0.05)
				kit_face(0.0)
			kit_tenement_window(u, _g + 5.19, 2.49, 0.59, PAL_CREAM_STONE, HOUSE_TRIM,
					Head.BRACKET_HOOD if east else Head.LINTEL, PAL_GLASS_STEEL.darkened(0.25), Bars.CROSS)
			kit_casement(u, _g + 9.12, 1.58, 0.50, PAL_CREAM_STONE, PAL_GLASS_DARK,
					Bars.CROSS, true, HOUSE_TRIM)
