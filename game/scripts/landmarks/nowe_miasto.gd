extends "res://scripts/landmarks/old_town.gd"
## Nowe Miasto and the north of Muranów (the north-east area, 2026-12-05): St Casimir and the
## Visitation, the Stigmata church and Pałac Sapiehów on Zakroczymska, PWPW, St John of God and
## St Benon, and the 1950s and 1960s blocks of Bonifraterska and Konwiktorska. Moved as it was from
## old_town.gd, which is over the 10,000-line area limit. One link of landmarks.gd's base chain
## (TD-10): it may use this file, old_town.gd, common.gd and the facade kit, never another area.


# --- Nowe Miasto, the two churches ---------------------------------------------------------------

const KAZ_CROSSING := Vector2(-1035.8, -2123.4)
const KAZ_AXIS := Vector2(0.935, -0.355)
const KAZ_WALL := Color("#f4f4ef")
const KAZ_STONE := Color("#b3ad9e")
const KAZ_FRAME := Color("#55514c")
const KAZ_GLASS := Color("#51595a")
const KAZ_COPPER := Color("#a1c8b8")
const KAZ_CONVENT := Color("#ddd3bb")
const KAZ_TILE := Color("#a35a49")

const NAW_CENTRE := Vector2(-1022.0, -2247.0)
const NAW_AXIS := Vector2(0.943, -0.333)
const NAW_BRICK := Color("#a66b52")
const NAW_BUFF := Color("#d9c5ab")
const NAW_FRAME := Color("#4a3c35")
const NAW_GLASS := Color("#494d50")
const NAW_TILE := Color("#935449")
const NAW_PLASTER := Color("#e0ddd0")
const NAW_COPPER := Color("#73a99b")


func _find_nowemiasto_churches() -> void:
	var cross_plan := _landmark("Kościół pw. św. Kazimierza")
	if cross_plan.size() >= 3:
		var zones: Array = [cross_plan]
		var convent := _landmark("Klasztor Sióstr Sakramentek")
		if convent.size() >= 3:
			zones.append(convent)
			# The bent OSM shell and one LoD2 run have their centres in the open courts.
			# The four attached outlying parts also have centres outside the named outlines.
			for centre: Vector2 in [Vector2(-1000.31, -2100.67), Vector2(-1008.91, -2108.80),
					Vector2(-1008.08, -2115.07), Vector2(-1030.79, -2135.46),
					Vector2(-1020.41, -2128.08), Vector2(-1021.92, -2142.32)]:
				zones.append(_square(centre, 0.9))
		_add_site("kazimierz_sakramentki", zones)
		sites[-1]["quiet"] = true
	var visitation := _landmark("Kościół parafialny pw. Nawiedzenia Najświętszej Maryi Panny")
	if visitation.size() >= 3:
		_add_site("nawiedzenia_nmp", [visitation])
		sites[-1]["quiet"] = true


## The white Greek cross and its copper crown at Rynek Nowego Miasta.
func _build_kazimierz_sakramentki(site: Dictionary) -> void:
	var cross_plan: PackedVector2Array = site["zone"][0]
	_g = map.terrain_height(KAZ_CROSSING.x, KAZ_CROSSING.y)
	_mode = M_STONE
	kit_front(KAZ_CROSSING, KAZ_CROSSING + KAZ_AXIS)
	var eave := _g + 11.2
	_kazimierz_arms(cross_plan, _ground_under(cross_plan) - 0.6, eave)
	_collide(cross_plan)
	kit_front(KAZ_CROSSING, KAZ_CROSSING + KAZ_AXIS)
	kit_flood(FLOOD_CREAM)
	_gable(-12.24, -5.32, 0.81, 4.89, eave, 2.95, KAZ_WALL, KAZ_COPPER, false)
	_flood = false
	_gable(12.02, 5.22, 0.44, 5.48, eave, 2.92, KAZ_WALL, KAZ_COPPER, false)

	var north_south := _b
	kit_front(KAZ_CROSSING, KAZ_CROSSING + north_south)
	_gable(-11.09, -5.3, 0.01, 4.8, eave, 2.86, KAZ_WALL, KAZ_COPPER, false)
	_gable(12.25, 6.1, -0.39, 4.78, eave, 2.86, KAZ_WALL, KAZ_COPPER, false)

	kit_front(KAZ_CROSSING, KAZ_CROSSING + KAZ_AXIS)
	_kazimierz_crown(eave)
	if site["zone"].size() > 1:
		_kazimierz_convent()


## The market arm, its three shorter counterparts and the narrow Greek-cross returns.
func _kazimierz_arms(plan: PackedVector2Array, foot: float, eave: float) -> void:
	var axis := KAZ_AXIS.normalized()
	var across := Vector2(-axis.y, axis.x)
	for i in plan.size():
		var a := plan[i]
		var b := plan[(i + 1) % plan.size()]
		var out := _out(plan, a, b)
		var mid := (a + b) * 0.5 - KAZ_CROSSING
		var u := mid.dot(axis)
		var v := mid.dot(across)
		var width := kit_front_out(a, b, out)
		var end := width > 8.0 and maxf(absf(u), absf(v)) > 10.0
		var market := end and u < -11.0
		if market:
			kit_flood(FLOOD_CREAM)
		_wall(a, b, foot, eave, out, KAZ_WALL)
		kit_night("public_dark", 11.2)
		if end:
			var bay := kit_rhythm(0.0, width, [-0.65, 1.7, -0.65])[0]
			var pilaster := KAZ_STONE.lightened(0.24)
			kit_lesenes(0.28, bay - 1.76, _g + 0.8, eave - 0.65, 2, pilaster, 0.57)
			kit_lesenes(bay + 1.76, width - 0.28, _g + 0.8, eave - 0.65, 2, pilaster, 0.57)
			kit_shade(0.14, width - 0.14, eave - 0.34, 0.16, KAZ_WALL)
			if market:
				kit_ledge(0.12, bay - 1.27, _g + 0.15, 0.52, KAZ_STONE, 0.13)
				kit_ledge(bay + 1.27, width - 0.12, _g + 0.15, 0.52, KAZ_STONE, 0.13)
				kit_ledge(0.02, width - 0.02, eave - 0.32, 0.31, KAZ_STONE.lightened(0.43), 0.24)
				kit_tenement_window(bay, _g + 5.65, 1.86, 0.84, KAZ_FRAME, KAZ_STONE,
						Head.ARCH, KAZ_GLASS, Bars.CROSS)
				kit_gateway(bay, _g + 0.27, 3.28, 0.92, KAZ_STONE)
				kit_pediment(bay, 1.49, _g + 4.47, 0.66, KAZ_WALL, KAZ_STONE, 0.20)
				kit_pediment(bay, width * 0.46, eave - 0.12, 2.40, KAZ_WALL, KAZ_COPPER, 0.19,
						KAZ_STONE.lightened(0.23))
				var landing := _ground_under(PackedVector2Array([a, b]))
				_kbox(bay - 1.32, bay + 1.32, -0.10, 0.95, landing - 0.38, _g + 0.16, KAZ_STONE)
				_kbox(bay - 1.38, bay + 1.38, -0.09, 1.28, landing - 0.38, _g + 0.02, KAZ_STONE.darkened(0.05))
			else:
				kit_shade(0.13, width - 0.13, _g + 0.64, 0.36, KAZ_STONE.lightened(0.2))
				kit_casement(bay, _g + 5.65, 1.96, 0.84, KAZ_FRAME, KAZ_GLASS, Bars.CROSS, false, KAZ_STONE)
		elif width > 4.0 and u < 5.0:
			var bay := kit_rhythm(0.0, width, [-0.4, 1.0, -0.4])[0]
			kit_casement(bay, _g + 5.6, 1.72, 0.52, KAZ_FRAME, KAZ_GLASS, Bars.NONE, false)
		_flood = false


func _kazimierz_crown(eave: float) -> void:
	var core := _lpoly([[-5.97, -4.02], [-4.63, -5.96], [4.74, -6.10], [5.83, -4.94],
		[5.78, 5.69], [4.93, 6.89], [-4.32, 7.11], [-5.97, 5.31]])
	var drum := _ring_out(core, -0.28)
	var spring := _ring_out(drum, 0.42)
	_kazimierz_drum(core, eave, _g + 17.65, 13.0, 2.12)
	_strip(drum, core, _g + 17.65, KAZ_WALL.darkened(0.08))
	_kazimierz_drum(drum, _g + 17.65, _g + 21.1, 18.2, 1.65)
	kit_front(KAZ_CROSSING, KAZ_CROSSING + KAZ_AXIS)
	_frustum(drum, _g + 21.1, spring, _g + 21.4, KAZ_WALL)
	var centre := _centre(spring)
	var ring := spring
	var y := _g + 21.4
	# Each pair is the height and plan scale of a course of the copper dome.
	for course: Vector2 in [Vector2(23.8, 0.97), Vector2(26.6, 0.89), Vector2(29.3, 0.74),
			Vector2(31.5, 0.52)]:
		var next := PackedVector2Array()
		for p in spring:
			next.append(centre.lerp(p, course.y))
		_frustum(ring, y, next, _g + course.x, KAZ_COPPER)
		ring = next
		y = _g + course.x

	var lantern := PackedVector2Array()
	for i in 8:
		var angle := TAU * float(i) / 8.0 - PI * 0.875
		lantern.append(centre + (_a * cos(angle) + _b * sin(angle)) * 1.53)
	_frustum(ring, y, lantern, _g + 33.0, KAZ_COPPER)
	var cap := _ring_out(lantern, 0.22)
	_prism(lantern, _g + 33.0, _g + 37.8, KAZ_WALL, Color.TRANSPARENT)
	for i in range(1, lantern.size(), 2):
		var a := lantern[i]
		var b := lantern[(i + 1) % lantern.size()]
		var width := kit_front_out(a, b, _out(lantern, a, b))
		kit_night("public_dark", 37.8)
		_arch_panel(_w(width * 0.5, 0.0), _a, _b, 0.37, _g + 33.76, _g + 36.06,
				KAZ_FRAME, 0.055, _lit(width * 0.5, _g + 33.76))
	_frustum(lantern, _g + 37.8, cap, _g + 38.05, KAZ_COPPER.darkened(0.1))
	_pyramid(cap, _g + 38.05, _g + 39.22, KAZ_COPPER.darkened(0.1))
	kit_front(KAZ_CROSSING, KAZ_CROSSING + KAZ_AXIS)
	var local := _local(centre)
	var iron := Color("#5a5446")
	_lbox(local.x, local.y, 0.045, 0.045, _g + 39.14, _g + 40.4, iron)
	_lbox(local.x, local.y, 0.39, 0.038, _g + 39.91, _g + 40.00, iron)


func _kazimierz_drum(ring: PackedVector2Array, y0: float, y1: float, sill: float, height: float) -> void:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		if out.dot(-KAZ_AXIS.normalized()) > 0.75:
			kit_flood(FLOOD_CREAM)
		_wall(a, b, y0, y1, out, KAZ_WALL)
		var width := kit_front_out(a, b, out)
		kit_shade(0.06, width - 0.06, y1 - 0.06, 0.18, KAZ_WALL)
		if width > 5.0:
			var bay := kit_rhythm(0.0, width, [-1.0, 1.3, -1.0])[0]
			kit_night("public_dark", y1 - _g)
			if y1 - y0 > 5.0:
				kit_tenement_window(bay, _g + sill, height, 0.77, KAZ_FRAME, KAZ_STONE,
						Head.ARCH, KAZ_GLASS, Bars.MULLION)
				kit_lesenes(0.2, width - 0.2, y0 + 0.12, y1 - 0.26, 2, KAZ_STONE.lightened(0.2), 0.51)
			else:
				kit_casement(bay, _g + sill, height, 0.77, KAZ_FRAME, KAZ_GLASS, Bars.MULLION, false)
		_flood = false


func _kazimierz_convent() -> void:
	# Wall ranges follow the garden edges. The cross range and low walk leave two open courts.
	var grey := Color("#696b64")
	var ranges := [
		[Rect2(4.63, -18.7, 9.4, 12.7), 8.3, 4.0, KAZ_TILE.darkened(0.11)],
		[Rect2(12.03, -5.74, 6.45, 11.88), 7.9, 2.8, Color("#555f6b")],
		[Rect2(5.04, 7.35, 8.55, 16.05), 9.2, 4.2, KAZ_TILE],
		[Rect2(-4.01, 23.19, 9.14, 29.55), 10.3, 5.3, KAZ_TILE],
		[Rect2(5.13, 41.85, 34.65, 10.64), 9.5, 4.6, KAZ_TILE],
		[Rect2(39.78, 14.20, 12.24, 66.49), 8.7, 5.0, KAZ_TILE],
		[Rect2(13.59, 21.03, 26.19, 3.52), 3.2, 0.0, grey],
	]
	# Each row describes the occupied edge, its bay widths and whether it faces a street.
	var faces := [
		[[0, [1, 1.15, 1], true], [3, [1, 1, 1], false]],
		[[1, [1, -0.65, 1], false]],
		[[3, [1, 1, 1.15, 1], true], [1, [1, 1, 1, 1], false]],
		[[3, [1, 1, 1, 1.1, 1, 1, 1], true], [1, [1, 1, 1, 1, 1], false]],
		[[2, [1, 1, 1, 1, -0.55, 1, 1, 1, 1], true], [0, [1, 1, 1, 1, 1, 1, 1, 1], false]],
		[[1, [1, 1, 1, 1, 1, 1, -0.55, 1, 1, 1, 1, 1, 1, 1], true],
			[3, [1, 1, 1, 1, -1.65, 1, 1, 1, 1], false]],
		[],
	]
	for i in ranges.size():
		var part: Array = ranges[i]
		var plan: Rect2 = part[0]
		var ring := _lrect(plan)
		var eave: float = _g + part[1]
		var rise: float = part[2]
		var roof: Color = part[3]
		_prism(ring, _ground_under(ring) - 0.6, eave, KAZ_CONVENT, roof if rise == 0.0 else Color.TRANSPARENT)
		if rise > 0.0:
			var centre := plan.get_center()
			_hip(centre.x, centre.y, plan.size.x * 0.5 + 0.16, plan.size.y * 0.5 + 0.16, eave, rise, roof)
		_collide(ring)
		for front: Array in faces[i]:
			var edge: int = front[0]
			var a := ring[edge]
			var b := ring[(edge + 1) % ring.size()]
			var width := kit_front_out(a, b, _out(ring, a, b))
			var bays := kit_rhythm(0.70, width - 0.70, front[1])
			var rows := [eave - 5.13, eave - 2.12]
			kit_night("public_dark", eave - _g)
			if front[2]:
				var gateway := i == 3
				var bars := Bars.MULLION if i < 4 else Bars.NONE
				kit_casements(bays, rows, 1.62, 0.54, KAZ_FRAME, KAZ_GLASS,
						bars, false, Color.TRANSPARENT, [Vector2i(3, 0)] if gateway else [])
				kit_shade(0.21, width - 0.21, eave - 0.07, 0.19, KAZ_CONVENT)
				if gateway:
					kit_gateway(bays[3], _g + 0.03, 2.65, 0.82, KAZ_STONE, false)
			else:
				kit_panes(bays, rows, 0.93, 1.48, KAZ_GLASS, 0.06, false)
		kit_front(KAZ_CROSSING, KAZ_CROSSING + KAZ_AXIS)
	var north_return := _lpoly([[14.02, -18.73], [28.4, -18.74], [28.45, -13.8],
		[16.64, -13.68], [16.63, -5.77], [14.02, -5.77]])
	_prism(north_return, _ground_under(north_return) - 0.6, _g + 3.5, KAZ_CONVENT, grey)
	_collide(north_return)
	_kazimierz_convent_roofs()


## Chimney stacks on the ridges and the clearest dormers on the outward tile slopes.
func _kazimierz_convent_roofs() -> void:
	var stack := Color("#d3c6ae")
	for at: Vector3 in [Vector3(0.55, 15.12, 30.4), Vector3(0.55, 15.12, 45.5),
			Vector3(9.32, 12.86, 16.9), Vector3(16.1, 13.65, 47.2), Vector3(32.2, 13.65, 47.2),
			Vector3(45.9, 13.26, 25.1), Vector3(45.9, 13.26, 44.7), Vector3(45.9, 13.26, 65.7)]:
		kit_chimney(at.x, at.z, _g + at.y, 1.27, stack, 0.76)
	for side in [[-2.68, -0.55, 11.63, [30.5, 35.6, 40.8, 45.9]],
			[50.32, 47.84, 9.82, [25.0, 37.0, 54.6, 69.3]]]:
		for v: float in side[3]:
			var u: float = side[0]
			var back: float = side[1]
			var y: float = _g + side[2]
			var out := _a * signf(u - back)
			var a := _w(u, v - 0.53)
			var b := _w(u, v + 0.53)
			_wall(a, b, y - 0.30, y + 0.68, out, KAZ_CONVENT)
			_gable(u, back, v, 0.58, y + 0.68, 0.54, KAZ_CONVENT, KAZ_TILE.darkened(0.14), false)
			kit_front_out(a, b, out)
			kit_panes([0.53], [y + 0.04], 0.49, 0.51, KAZ_GLASS, 0.065, false)
			kit_front(KAZ_CROSSING, KAZ_CROSSING + KAZ_AXIS)


## The Gothic church on Przyrynek, with lower aisles, two copper helmets and its own belfry.
func _build_nawiedzenia_nmp(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = map.terrain_height(NAW_CENTRE.x, NAW_CENTRE.y)
	var foot := _ground_under(outline) - 0.65
	_mode = M_STONE
	kit_front(NAW_CENTRE, NAW_CENTRE + NAW_AXIS)
	var nave := _rect(-4.45, -0.82, 11.02, 6.43)
	for i in nave.size():
		var a := nave[i]
		var b := nave[(i + 1) % nave.size()]
		if i == 3:
			kit_flood(FLOOD_WARM)
		_wall(a, b, foot, _g + 11.4, _out(nave, a, b), NAW_BRICK)
		_flood = false
	_gable(-15.47, 6.57, -0.82, 6.52, _g + 11.4, 8.30, NAW_BRICK, NAW_TILE)
	kit_flood(FLOOD_WARM)
	_nawiedzenia_gable_steps(-15.64, -0.82, _g + 11.4, 6.49, 8.3, 7)
	_nawiedzenia_west_face(nave[3], nave[0])
	_flood = false
	kit_front(NAW_CENTRE, NAW_CENTRE + NAW_AXIS)
	_nawiedzenia_gable_steps(6.71, -0.82, _g + 11.4, 6.49, 8.3, 7)
	var aisle_tile := NAW_TILE.darkened(0.1)
	_nawiedzenia_lean_to(Rect2(-15.45, -12.60, 22.10, 5.55), -7.05, foot, 6.2, 9.1, NAW_BRICK, aisle_tile)
	_nawiedzenia_lean_to(Rect2(-15.44, 5.58, 22.08, 6.0), 5.58, foot, 6.2, 9.1, NAW_BRICK, aisle_tile)
	_nawiedzenia_aisle_faces()
	_nawiedzenia_choir(foot)
	_nawiedzenia_chapel(Vector2(10.75, -9.58), Vector2(4.73, 3.18), foot, 13.60, 19.0, 22.40)
	_nawiedzenia_chapel(Vector2(11.51, 8.30), Vector2(4.78, 3.88), foot, 10.80, 16.0, 18.00)
	_nawiedzenia_lean_to(Rect2(15.08, -12.62, 6.94, 7.17), -5.45, foot, 6.5, 9.2, NAW_PLASTER, NAW_COPPER.darkened(0.12))
	var service_a := _w(15.10, -12.62)
	var service_b := _w(22.02, -12.62)
	var service_width := kit_front_out(service_a, service_b, -_b)
	kit_night("public_dark", 6.5)
	kit_panes(kit_rhythm(0.65, service_width - 0.65, [1, 1.1]), [_g + 2.0, _g + 4.43],
			0.72, 1.04, NAW_GLASS, 0.055, false)
	kit_front(NAW_CENTRE, NAW_CENTRE + NAW_AXIS)

	# These are the projecting masonry supports that set the plan, under the aisle and choir roofs.
	for u: float in [-14.9, -9.48, -3.48, 1.48]:
		_frustum(_rect(u, -12.68, 0.54, 0.85), foot, _rect(u, -12.46, 0.43, 0.54), _g + 5.8, NAW_BRICK)
	for v: float in [-8.0, -3.46, 4.44, 10.18]:
		_frustum(_rect(-15.50, v, 1.35, 0.57), foot, _rect(-15.15, v, 0.83, 0.45), _g + 7.1, NAW_BRICK)
	_nawiedzenia_belfry(foot)
	_collide(outline)


func _nawiedzenia_west_face(a: Vector2, b: Vector2) -> void:
	var width := kit_front_out(a, b, -NAW_AXIS.normalized())
	kit_night("public_dark", 19.7)
	var axis := kit_rhythm(0.0, width, [-0.7, 1.4, -0.7])[0]
	var centre := _w(axis, 0.0)
	_lancet_panel(centre, _a, _b, 1.30, _g + 0.10, _g + 2.99, NAW_FRAME.lightened(0.17), 0.045, M_STONE)
	_lancet_panel(centre, _a, _b, 0.97, _g + 0.13, _g + 2.84, NAW_FRAME.darkened(0.39), 0.085, M_STONE)
	_lancet_panel(centre, _a, _b, 0.75, _g + 5.25, _g + 7.7, NAW_BUFF.darkened(0.1), 0.05, M_STONE)
	_lancet_panel(centre, _a, _b, 0.54, _g + 5.47, _g + 7.52, NAW_GLASS, 0.09, _lit(axis, _g + 5.47))
	kit_ledge(0.19, width - 0.19, _g + 11.08, 0.24, NAW_BRICK.lightened(0.18), 0.20)
	kit_shade(0.2, width - 0.2, _g + 11.08, 0.18, NAW_BRICK)
	var recesses := kit_rhythm(2.15, width - 2.15, [0.65, 1, 1.25, 1, 0.65])
	var heads := [12.94, 14.94, 16.55, 14.94, 12.94]
	for i in recesses.size():
		var recess := _w(recesses[i], 0.0)
		_lancet_panel(recess, _a, _b, 0.45, _g + 11.85, _g + heads[i], NAW_BUFF, 0.43, M_STONE)


func _nawiedzenia_aisle_faces() -> void:
	for side: float in [-1.0, 1.0]:
		var out := Vector2(-NAW_AXIS.y, NAW_AXIS.x).normalized() * side
		var v := -7.25 if side < 0.0 else 5.61
		var width := kit_front_out(_w(-15.46, v), _w(6.57, v), out)
		kit_night("public_dark", 11.4)
		for bay in kit_rhythm(1.8, width - 1.8, [1, 1, 1]):
			_lancet_panel(_w(bay, 0.0), _a, _b, 0.40, _g + 9.25, _g + 10.13,
					NAW_GLASS, 0.052, _lit(bay, _g + 9.25))
		kit_shade(0.14, width - 0.14, _g + 11.27, 0.13, NAW_BRICK)
		kit_front(NAW_CENTRE, NAW_CENTRE + NAW_AXIS)
		v = -12.60 if side < 0.0 else 11.58
		width = kit_front_out(_w(-15.44, v), _w(6.64, v), out)
		kit_night("public_dark", 6.2)
		var rhythm := [1, 1, 1] if side < 0.0 else [1, 0.8, -2.2, 0.63]
		for bay in kit_rhythm(0.60, width - 0.60, rhythm):
			var centre := _w(bay, 0.0)
			if side > 0.0:
				_lancet_panel(centre, _a, _b, 0.73, _g + 1.83, _g + 4.13,
						NAW_BRICK.darkened(0.24), 0.05, M_STONE)
			_lancet_panel(centre, _a, _b, 0.55, _g + 2.04, _g + 4.04,
					NAW_GLASS, 0.089, _lit(bay, _g + 2.04))
		kit_shade(0.14, width - 0.14, _g + 6.04, 0.13, NAW_BRICK)
		kit_front(NAW_CENTRE, NAW_CENTRE + NAW_AXIS)


func _nawiedzenia_choir(foot: float) -> void:
	var apse := _lpoly([[6.44, -6.52], [21.84, -5.68], [24.54, -2.97], [23.82, 0.74],
		[20.35, 4.45], [6.44, 5.56]])
	var ridge := _lpoly([[6.44, -1.02], [19.26, -1.03], [20.12, -0.96], [20.17, -0.73],
		[19.83, -0.61], [6.44, -0.60]])
	_prism(apse, foot, _g + 11.0, NAW_BRICK, Color.TRANSPARENT)
	_frustum(apse, _g + 11.0, ridge, _g + 17.8, NAW_TILE, NAW_TILE)
	for i in range(1, 4):
		var a := apse[i]
		var b := apse[i + 1]
		var width := kit_front_out(a, b, _out(apse, a, b))
		var bay := kit_rhythm(0.0, width, [-0.45, 1, -0.45])[0]
		kit_night("public_dark", 11.0)
		if i == 2:
			_lancet_panel(_w(bay, 0.0), _a, _b, 0.66, _g + 2.23, _g + 7.55,
					NAW_BRICK.darkened(0.25), 0.043, M_STONE)
		_lancet_panel(_w(bay, 0.0), _a, _b, 0.46, _g + 2.54, _g + 7.40,
				NAW_GLASS, 0.078, _lit(bay, _g + 2.54))
	kit_front(NAW_CENTRE, NAW_CENTRE + NAW_AXIS)


## The solid lower wall and one slope of an aisle or the north service annex.
func _nawiedzenia_lean_to(plan: Rect2, high_v: float, foot: float, low: float, high: float,
		wall: Color, roof: Color) -> void:
	var low_v := plan.end.y if is_equal_approx(high_v, plan.position.y) else plan.position.y
	var u0 := plan.position.x
	var u1 := plan.end.x
	var lo0 := _w(u0, low_v)
	var lo1 := _w(u1, low_v)
	var hi0 := _w(u0, high_v)
	var hi1 := _w(u1, high_v)
	var a := Vector3(lo0.x, _g + low, lo0.y)
	var b := Vector3(lo1.x, _g + low, lo1.y)
	var c := Vector3(hi1.x, _g + high, hi1.y)
	var d := Vector3(hi0.x, _g + high, hi0.y)
	_prism(_lrect(plan), foot, _g + low, wall, Color.TRANSPARENT)
	_quad(a, b, c, d, (Vector3.UP + Vector3(_b.x, 0.0, _b.y)
			* ((high - low) / (low_v - high_v))).normalized(), roof)
	var along := Vector3(_a.x, 0.0, _a.y)
	var plain := Vector2(-1, -1)
	_tri(a, d, Vector3(hi0.x, a.y, hi0.y), -along, wall, plain, plain, plain, high)
	_tri(b, Vector3(hi1.x, b.y, hi1.y), c, along, wall, plain, plain, plain, high)


## Heights for the two flared green helmet roofs and their narrow metal finials.
func _nawiedzenia_chapel(at: Vector2, half: Vector2, foot: float, eave: float, crown: float, tip: float) -> void:
	var centre := _wl(at)
	var inner_x := half.x - 0.55
	var inner_z := half.y - 0.55
	var ring := _lpoly([
		[at.x - inner_x, at.y - half.y], [at.x + inner_x, at.y - half.y],
		[at.x + half.x, at.y - inner_z], [at.x + half.x, at.y + inner_z],
		[at.x + inner_x, at.y + half.y], [at.x - inner_x, at.y + half.y],
		[at.x - half.x, at.y + inner_z], [at.x - half.x, at.y - inner_z],
	])
	var shoulder := PackedVector2Array()
	var neck := PackedVector2Array()
	for corner in ring:
		shoulder.append(centre.lerp(corner, 0.72))
		neck.append(centre.lerp(corner, 0.15))
	_prism(ring, foot, _g + eave, NAW_PLASTER, Color.TRANSPARENT)
	_frustum(ring, _g + eave, shoulder, _g + lerpf(eave, crown, 0.55), NAW_COPPER)
	_frustum(shoulder, _g + lerpf(eave, crown, 0.55), neck, _g + crown, NAW_COPPER)
	_pyramid(neck, _g + crown, _g + tip, NAW_COPPER.darkened(0.15))
	for i: int in [2, 0 if at.y < 0.0 else 4]:
		var a := ring[i]
		var b := ring[i + 1]
		var width := kit_front_out(a, b, _out(ring, a, b))
		var bays := kit_rhythm(0.0, width, [-0.9, 1, -0.9])
		kit_night("public_dark", eave)
		kit_casements(bays, [_g + 2.08, _g + eave - 4.25], 1.68, 0.58, NAW_FRAME, NAW_GLASS,
				Bars.MULLION if i == 4 else Bars.NONE, false)
		if at.y < 0.0:
			var at_face := _w(bays[0], 0.055)
			_mode = _lit(bays[0], _g + eave - 1.22)
			_disc(Vector3(at_face.x, _g + eave - 1.22, at_face.y), Vector3(_b.x, 0.0, _b.y), 0.43, 8, NAW_FRAME)
			_mode = M_STONE
	kit_front(NAW_CENTRE, NAW_CENTRE + NAW_AXIS)


func _nawiedzenia_belfry(foot: float) -> void:
	var plinth := _lpoly([[-6.20, 10.95], [3.47, 10.95], [3.37, 19.53],
		[2.95, 20.50], [-5.08, 20.59], [-6.13, 19.55]])
	var shaft := _lpoly([[-5.98, 10.98], [3.29, 10.98], [3.23, 19.57],
		[2.92, 19.88], [-5.31, 19.98], [-5.96, 19.59]])
	_prism(plinth, foot, _g + 1.3, NAW_BRICK, Color.TRANSPARENT)
	_frustum(plinth, _g + 1.3, shaft, _g + 4.0, NAW_BRICK)
	var south := _b
	var west := -_a
	for i in shaft.size():
		var a := shaft[i]
		var b := shaft[(i + 1) % shaft.size()]
		var out := _out(shaft, a, b)
		var lit_side := out.dot(south) > 0.75 or out.dot(west) > 0.75
		if lit_side:
			kit_flood(FLOOD_WARM)
		_wall(a, b, _g + 4.0, _g + 26.40, out, NAW_BRICK)
		var width := kit_front_out(a, b, out)
		if width > 6.5:
			_nawiedzenia_belfry_face(width, lit_side, out.dot(-south) > 0.75)
		_flood = false

	# The tower's saddle is transverse to the nave.
	kit_front(NAW_CENTRE, NAW_CENTRE + south)
	_gable(19.92, 10.98, 1.36, 4.72, _g + 26.4, 6.20, NAW_BRICK, NAW_TILE.darkened(0.14))
	kit_flood(FLOOD_WARM)
	_nawiedzenia_gable_steps(20.07, 1.36, _g + 26.4, 4.72, 6.20, 6)
	_flood = false
	_nawiedzenia_gable_steps(10.84, 1.36, _g + 26.4, 4.72, 6.20, 6)
	for side: float in [-1.0, 1.0]:
		var u := 20.30 if side > 0.0 else 10.61
		var out := south * side
		var width := kit_front_out(_w(u, -3.31), _w(u, 6.03), out)
		if side > 0.0:
			kit_flood(FLOOD_WARM)
		for bay in kit_rhythm(1.06, width - 1.06, [0.8, 1, 1.05, 1, 1.05, 1, 0.8]):
			var rise := 3.64 - absf(bay - width * 0.5) * 0.92
			kit_lesenes(bay - 0.23, bay + 0.23, _g + 26.7, _g + 26.7 + rise, 1, NAW_BUFF, 0.42)
		_flood = false
		kit_front(NAW_CENTRE, NAW_CENTRE + south)


func _nawiedzenia_belfry_face(width: float, street: bool, church_side: bool) -> void:
	var lower := kit_rhythm(0.0, width, [-0.82, 1, 1, -0.82])
	var middle := kit_rhythm(0.0, width, [-0.9, 1, -0.9])[0]
	# The openings in the bell stage are in shadow, even on the floodlit faces.
	var washed := _flood
	_flood = false
	var recess := NAW_FRAME.darkened(0.29)
	if church_side:
		for bay in lower:
			_kquad(bay - 0.41, bay + 0.41, _g + 12.1, _g + 16.0, 0.06, recess)
	else:
		for bay in lower:
			_lancet_panel(_w(bay, 0.0), _a, _b, 0.46, _g + 12.1, _g + 16.26,
					recess, 0.075, M_STONE)
	_lancet_panel(_w(middle, 0.0), _a, _b, 0.63, _g + 19.1, _g + 21.54,
			recess, 0.075, M_STONE)
	_flood = washed
	var vents := kit_rhythm(0.72, width - 0.72, [0.9, 0.82, -0.42, 0.93, 0.9])
	for i in vents.size():
		var fill := NAW_BUFF if i != 2 else NAW_FRAME
		var bay := vents[i]
		_kquad(bay - 0.40, bay + 0.40, _g + 24.4, _g + 25.68, 0.055, fill)
	kit_shade(0.09, width - 0.09, _g + 26.09, 0.20, NAW_BRICK)
	if street:
		kit_lesenes(0.55, width - 0.55, _g + 6.5, _g + 16.48, 2, NAW_BRICK.lightened(0.18), 0.43)
		kit_shade(0.09, width - 0.09, _g + 18.48, 0.16, NAW_BUFF)


## Stepped masonry end walls stand slightly beyond the sloping roof.
func _nawiedzenia_gable_steps(u: float, v: float, y: float, half: float, rise: float, count: int) -> void:
	var step := rise / float(count)
	for i in count:
		var y0 := y + i * step
		var width := half * (1.0 - (float(i) + 0.20) / float(count))
		_lbox(u, v, 0.22, width, y0, y0 + step + (0.18 if i == count - 1 else 0.0), NAW_BRICK)
# --- Zakroczymska 1: the Franciscan church and friary (spec stygmatow.md) -------------------

const STYGMATOW_ORIGIN := Vector2(-1204.5, -2164.65)
const STYGMATOW_AXIS := Vector2(0.976, -0.218)
const STYGMATOW_WALL := Color("#e3d4b6")
const STYGMATOW_FRONT := Color("#d9c49e")
const STYGMATOW_COPPER := Color("#7b9e8a")
const STYGMATOW_HELM := Color("#526c63")
const STYGMATOW_TRIM := Color("#a49a84")
const STYGMATOW_FRAME := Color("#53443a")
const STYGMATOW_GLASS := Color("#515e63")
const STYGMATOW_FRIARY := Color("#d6bf9a")
const STYGMATOW_SASH := Color("#eee6d3")
const STYGMATOW_EAVE := 22.0
const STYGMATOW_RIDGE := 26.3
const STYGMATOW_BELFRY_TOP := 26.6


func _find_stygmatow() -> void:
	var church := _landmark("Kościół pw. Stygmatów św. Franciszka")
	if church.size() < 3:
		return
	var friary := _landmark("Klasztor Ojców Franciszkanów Konwentualnych")
	var zone: Array = [church]
	if friary.size() >= 3:
		# The OSM vertex mean and the LoD2 run centre lie in the open court.
		zone.append_array([friary, _square(_centre(friary), 1.0), _square(Vector2(-1211.8, -2192.6), 1.0)])
	_add_site("stygmatow", zone)
	sites[-1]["quiet"] = true
	sites[-1]["friary"] = friary


func _build_stygmatow(site: Dictionary) -> void:
	kit_front(STYGMATOW_ORIGIN, STYGMATOW_ORIGIN + STYGMATOW_AXIS)
	var church: PackedVector2Array = site["zone"][0]
	_g = _ground_under(church)
	_mode = M_STONE
	var foot := _g - 0.8
	var eave := _g + STYGMATOW_EAVE
	var rise := STYGMATOW_RIDGE - STYGMATOW_EAVE
	_prism(_rect(-1.45, 0.0, 20.05, 5.6), foot, eave, STYGMATOW_WALL, Color.TRANSPARENT)
	_gable(18.6, -21.5, 0.0, 5.6, eave, rise, STYGMATOW_WALL, STYGMATOW_COPPER, false)
	_prism(_rect(-3.25, 0.25, 6.25, 11.85), foot, eave, STYGMATOW_WALL, Color.TRANSPARENT)
	_hip(-3.25, 0.25, 6.25, 11.85, eave, rise, STYGMATOW_COPPER)
	_stygmatow_apse(foot, eave, rise)

	# The four low ranges rise up to the high nave walls and end at the transept.
	for span: Vector2 in [Vector2(-21.5, -9.5), Vector2(3.0, 17.0)]:
		for side: float in [-1.0, 1.0]:
			var inner := side * 5.6
			var outer := -11.55 if side < 0.0 else 11.7
			var u := (span.x + span.y) * 0.5
			var half := (span.y - span.x) * 0.5
			var lip := _rect(u, (inner + outer) * 0.5, half, absf(outer - inner) * 0.5)
			var shoulder := _rect(u, inner + side * 0.1, half, 0.1)
			_prism(lip, foot, _g + 13.3, STYGMATOW_WALL, Color.TRANSPARENT)
			_frustum(lip, _g + 13.3, shoulder, _g + 16.0, STYGMATOW_COPPER, STYGMATOW_COPPER)

	var front := _lpoly([[17.0, -6.9], [20.0, -6.9], [20.0, -2.6], [19.2, -2.6],
			[19.2, 2.6], [20.2, 2.6], [20.2, 7.0], [17.0, 7.0]])
	kit_flood(FLOOD_CREAM)
	_prism(front, foot, _g + 23.5, STYGMATOW_FRONT, STYGMATOW_COPPER)
	_gable(20.05, 16.7, 0.0, 5.4, _g + 23.5, 3.0, STYGMATOW_FRONT, STYGMATOW_COPPER, false)
	for v: float in [-8.8, 9.15]:
		_stygmatow_belfry(v, foot)
	_stygmatow_zakroczymska()
	_flood = false
	_stygmatow_sides()
	_collide(church)
	var friary: PackedVector2Array = site["friary"]
	if friary.size() >= 3:
		kit_front(STYGMATOW_ORIGIN, STYGMATOW_ORIGIN + STYGMATOW_AXIS)
		_build_stygmatow_friary(friary)


## The apse roof is a half cone meeting the end of the nave ridge.
func _stygmatow_apse(foot: float, eave: float, rise: float) -> void:
	var arc := PackedVector2Array()
	for i in range(11):
		var angle := PI * float(i) / 10.0
		arc.append(_w(-21.5 - 6.2 * sin(angle), 5.6 * cos(angle)))
	_prism(arc, foot, eave, STYGMATOW_WALL, Color.TRANSPARENT)
	var spring := _w(-21.5, 0.0)
	var apex := Vector3(spring.x, eave + rise, spring.y)
	var uv := Vector2(-1.0, -1.0)
	for i in range(arc.size() - 1):
		var a := Vector3(arc[i].x, eave, arc[i].y)
		var b := Vector3(arc[i + 1].x, eave, arc[i + 1].y)
		var normal := (b - a).cross(apex - a).normalized()
		if normal.y < 0.0:
			normal = -normal
		_tri(a, b, apex, normal, STYGMATOW_COPPER, uv, uv, uv, -1.0)
	for i: int in [1, 4, 8]:
		var width := kit_front_out(arc[i], arc[i + 1], (arc[i].lerp(arc[i + 1], 0.5) - spring).normalized())
		kit_night("public_dark")
		kit_casement(width * 0.5, _g + 16.85, 3.1, 0.66, STYGMATOW_FRAME, STYGMATOW_GLASS, Bars.MULLION, false)
	kit_front(STYGMATOW_ORIGIN, STYGMATOW_ORIGIN + STYGMATOW_AXIS)


## Square belfry with the swollen copper helm, lantern and needle seen above Zakroczymska.
func _stygmatow_belfry(v: float, foot: float) -> void:
	var u := 19.0
	var top := _g + STYGMATOW_BELFRY_TOP
	var centre := _w(u, v)
	var lower := _rect(u, v, 2.4, 2.4)
	var upper := _rect(u, v, 2.16, 2.16)
	kit_flood(FLOOD_CREAM)
	_prism(lower, foot, _g + 16.4, STYGMATOW_FRONT, Color.TRANSPARENT)
	_frustum(lower, _g + 16.4, upper, _g + 16.8, STYGMATOW_FRONT)
	_prism(upper, _g + 16.8, top, STYGMATOW_FRONT, Color.TRANSPARENT)
	_prism(_rect(u, v, 2.32, 2.32), top, top + 0.45, STYGMATOW_WALL, STYGMATOW_HELM)
	_flood = false
	var base := _circle(centre, 2.48, 8)
	var belly := _circle(centre, 2.12, 8)
	var shoulder := _circle(centre, 1.68, 8)
	var neck := _circle(centre, 0.95, 8)
	_frustum(base, top + 0.45, belly, _g + 28.35, STYGMATOW_HELM)
	_frustum(belly, _g + 28.35, shoulder, _g + 29.85, STYGMATOW_HELM)
	_frustum(shoulder, _g + 29.85, neck, _g + 30.75, STYGMATOW_HELM)
	_prism(neck, _g + 30.75, _g + 33.1, STYGMATOW_HELM.darkened(0.25), Color.TRANSPARENT)
	var lantern_cap := _circle(centre, 1.28, 8)
	var spire := _circle(centre, 0.61, 8)
	_frustum(neck, _g + 33.1, lantern_cap, _g + 33.55, STYGMATOW_HELM)
	_frustum(lantern_cap, _g + 33.55, spire, _g + 34.55, STYGMATOW_HELM)
	_pyramid(spire, _g + 34.55, _g + 37.0, STYGMATOW_HELM)
	for edge: int in [0, 2, 4, 6]:
		var width := kit_front_out(neck[edge], neck[edge + 1], _out(neck, neck[edge], neck[edge + 1]))
		kit_lesenes(0.07, width - 0.07, _g + 30.82, _g + 33.05, 1, STYGMATOW_COPPER, 0.16)
	kit_flood(FLOOD_CREAM)
	# Rear and outer return of each belfry, above the nave-side sheds.
	for edge: int in [3, 0 if v < 0.0 else 2]:
		var next := (edge + 1) % upper.size()
		var width := kit_front_out(upper[edge], upper[next], _out(upper, upper[edge], upper[next]))
		kit_night("public_dark")
		kit_gateway(width * 0.5, _g + 18.3, 4.65, 1.02, STYGMATOW_TRIM)
	kit_front(STYGMATOW_ORIGIN, STYGMATOW_ORIGIN + STYGMATOW_AXIS)


## Two orders on the three street axes. The outer bays stand proud of the main portal.
func _stygmatow_zakroczymska() -> void:
	var front := _w(19.2, 12.175)
	kit_front(front, front - _b * 24.0)
	kit_flood(FLOOD_CREAM)
	kit_night("public_dark")
	var bays := kit_rhythm(0.0, 24.0, [1, 2, 1])
	var centre := bays[1]
	var order := STYGMATOW_TRIM.lightened(0.53)
	kit_door(centre, _g + 0.65, 4.1, 1.32, STYGMATOW_TRIM, STYGMATOW_FRAME, true)
	kit_pediment(centre, 1.84, _g + 5.55, 0.76, order, STYGMATOW_TRIM, 0.22)
	kit_tenement_window(centre, _g + 14.15, 5.15, 1.17, STYGMATOW_FRAME,
			STYGMATOW_TRIM, Head.ARCH, STYGMATOW_GLASS, Bars.MULLION)
	kit_ledge(centre - 2.42, centre + 2.08, _g + 12.15, 0.32, STYGMATOW_TRIM, 0.32)
	kit_face(0.85)
	kit_pediment(centre - 0.18, 5.35, _g + 23.5, 2.96, order, STYGMATOW_COPPER, 0.1, STYGMATOW_FRONT)
	kit_face(0.98)
	kit_casement(centre - 0.18, _g + 23.85, 0.97, 0.5, STYGMATOW_FRAME, STYGMATOW_GLASS, Bars.NONE, false)
	for panel: Vector3 in [Vector3(5.28, 9.55, 1.0), Vector3(14.79, 19.03, 0.8)]:
		kit_face(panel.z)
		kit_lesenes(panel.x + 0.13, panel.y - 0.13, _g + 1.5, _g + 12.0, 2, order, 0.53)
		kit_lesenes(panel.x + 0.23, panel.y - 0.23, _g + 12.72, _g + 22.7, 2, order, 0.43)
		kit_ledge(panel.x, panel.y, _g + 12.15, 0.32, STYGMATOW_TRIM, 0.32)
		kit_shade(panel.x, panel.y, _g + 23.35, 0.48, STYGMATOW_FRONT)
	for bay: float in [bays[0], bays[2]]:
		kit_face(2.2)
		kit_gateway(bay, _g + 0.62, 2.55, 0.72, STYGMATOW_TRIM)
		kit_gateway(bay, _g + 4.68, 3.25, 0.65, STYGMATOW_TRIM)
		kit_lesenes(bay - 2.25, bay + 2.25, _g + 1.5, _g + 12.0, 2, order, 0.47)
		kit_ledge(bay - 2.36, bay + 2.36, _g + 12.15, 0.32, STYGMATOW_TRIM, 0.32)
		kit_face(1.96)
		kit_tenement_window(bay, _g + 18.3, 4.65, 1.02, STYGMATOW_FRAME,
				STYGMATOW_TRIM, Head.ARCH, STYGMATOW_GLASS, Bars.NONE)
		kit_lesenes(bay - 1.91, bay + 1.91, _g + 17.1, _g + 25.6, 2, order, 0.42)
		kit_shade(bay - 2.04, bay + 2.04, _g + 26.46, 0.55, STYGMATOW_FRONT)


## Two clerestory bays, a wider transept opening, then two bays and a blind margin at the tower.
func _stygmatow_sides() -> void:
	kit_front(STYGMATOW_ORIGIN, STYGMATOW_ORIGIN + STYGMATOW_AXIS)
	var rows: Array = []
	for side: float in [-1.0, 1.0]:
		var nave := 5.6 * side
		var crossing := -11.6 if side < 0.0 else 12.1
		rows.append([_w(-21.15, nave), _w(-9.75, nave), _b * side, [1, 1], 2.9, 0.68])
		rows.append([_w(-9.25, crossing), _w(2.75, crossing), _b * side, [1.4], 3.1, 0.98])
		rows.append([_w(3.2, nave), _w(16.95, nave), _b * side,
				[1, 1, -0.65] if side > 0.0 else [-0.65, 1, 1], 2.9, 0.68])
	var south_aisles := _lpoly([[-21.25, 11.7], [-9.75, 11.7], [3.2, 11.7], [16.8, 11.7]])
	for row: Array in rows:
		var width := kit_front_out(row[0], row[1], row[2])
		kit_night("public_dark")
		kit_casements(kit_rhythm(0.0, width, row[3]), [_g + 16.7], row[4], row[5],
				STYGMATOW_FRAME, STYGMATOW_GLASS, Bars.MULLION, false)
		kit_shade(0.0, width, _g + STYGMATOW_EAVE - 0.06, 0.34, STYGMATOW_WALL)
	for i: int in [0, 2]:
		var width := kit_front(south_aisles[i], south_aisles[i + 1])
		kit_night("public_dark")
		for bay: float in kit_rhythm(0.0, width, [1, 1]):
			if i == 0:
				kit_casement(bay, _g + 8.55, 2.1, 0.74, STYGMATOW_FRAME,
						STYGMATOW_GLASS, Bars.MULLION, false)
			else:
				kit_gateway(bay, _g + 8.55, 1.8, 0.74, STYGMATOW_TRIM)
		kit_shade(0.0, width, _g + 13.25, 0.28, STYGMATOW_WALL)


func _build_stygmatow_friary(outline: PackedVector2Array) -> void:
	_g = _ground_under(outline)
	var wall := STYGMATOW_FRIARY
	var tile := Color("#a05a49")
	var eave := _g + 9.5
	var foot := _g - 0.8
	# The back and two side ranges leave the court open to the church's north wall.
	_prism(_rect(-1.1, -41.25, 20.45, 5.6), foot, eave, wall, Color.TRANSPARENT)
	_hip(-1.1, -41.25, 20.45, 5.6, eave, 4.3, tile)
	for range_plan: Vector4 in [Vector4(-16.05, -25.8, 5.5, 14.36), Vector4(13.65, -25.95, 5.75, 14.5)]:
		_prism(_rect(range_plan.x, range_plan.y, range_plan.z, range_plan.w), foot, eave, wall, Color.TRANSPARENT)
		_hip(range_plan.x, range_plan.y - 1.7, range_plan.z, range_plan.w + 1.7, eave, 4.3, tile)
	var court_cover := _rect(5.2, -31.8, 2.9, 4.6)
	var cover := Color("#737d73")
	_prism(court_cover, foot, _g + 8.6, wall.darkened(0.08), Color.TRANSPARENT)
	_hip(5.2, -31.8, 2.9, 4.6, _g + 8.6, 0.65, cover)
	_collide(outline)
	_stygmatow_friary_faces()


func _stygmatow_friary_faces() -> void:
	var outer := _lpoly([[19.4, -39.95], [19.4, -11.55], [-21.55, -11.44], [-21.55, -40.16],
			[-21.55, -46.85], [19.35, -46.85], [19.35, -40.0]])
	var court := _lpoly([[-10.55, -11.5], [-10.55, -35.65], [7.9, -35.65],
			[7.9, -27.15], [7.9, -11.55]])
	var width := kit_front(outer[1], outer[0])
	kit_night("public_dark")
	var street := kit_rhythm(0.55, width - 0.55, [1, 1.15, 1, 1, 1, 1, 1, 1])
	kit_casements(street, [_g + 2.1, _g + 5.55], 2.26, 0.59, STYGMATOW_SASH,
			STYGMATOW_GLASS, Bars.CROSS, false, Color.TRANSPARENT, [Vector2i(1, 0)])
	kit_gateway(street[1], _g + 0.55, 2.72, 0.76, STYGMATOW_TRIM)
	kit_shade(0.1, width - 0.1, _g + 9.42, 0.4, STYGMATOW_FRIARY)
	kit_shade(0.1, width - 0.1, _g + 5.2, 0.18, STYGMATOW_FRIARY)
	width = kit_front(outer[3], outer[2])
	kit_night("public_dark")
	var lane := kit_rhythm(0.5, width - 0.55, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1])
	kit_casements(lane, [_g + 2.0, _g + 5.46], 2.23, 0.59, STYGMATOW_SASH,
			STYGMATOW_GLASS, Bars.NONE, false)
	kit_shade(0.1, width - 0.1, _g + 9.42, 0.4, STYGMATOW_FRIARY)
	width = kit_front(outer[5], outer[4])
	kit_night("public_dark")
	kit_panes(_spread(1.5, width - 1.5, 12), [_g + 2.25, _g + 5.6], 1.12, 2.02, STYGMATOW_GLASS)
	kit_shade(0.1, width - 0.1, _g + 9.42, 0.4, STYGMATOW_FRIARY)
	width = kit_front(outer[6], outer[5])
	kit_night("public_dark")
	kit_panes(_spread(1.25, width - 1.25, 2), [_g + 2.25, _g + 5.6], 1.12, 2.02, STYGMATOW_GLASS)
	for edge: int in [0, 1, 3]:
		width = kit_front(court[edge], court[edge + 1])
		kit_night("public_dark")
		kit_panes(_spread(1.6, width - 1.6, roundi(width / 3.0)), [_g + 1.95, _g + 5.5],
				1.08, 2.0, STYGMATOW_GLASS)


# --- Zakroczymska 6: Pałac Sapiehów (spec palac_sapiehow.md) --------------------------------

const SAPIEHOW_ORIGIN := Vector2(-1209.0, -2280.0)
const SAPIEHOW_AXIS := Vector2(0.337, 0.942)
const SAPIEHOW_WALL := Color("#dcc2a6")
const SAPIEHOW_WING := Color("#d2b598")
const SAPIEHOW_METAL := Color("#818b84")
const SAPIEHOW_TILE := Color("#aa5947")
const SAPIEHOW_TRIM := Color("#ad947b")
const SAPIEHOW_FRAME := Color("#f4eee3")
const SAPIEHOW_GLASS := Color("#60717a")
const SAPIEHOW_ENTRY := Color("#634334")


func _find_palac_sapiehow() -> void:
	var outline := _landmark("Pałac Sapiehów")
	if outline.size() < 3:
		return
	# The concave palace outline excludes its own OSM centre and the north LoD2 run's centre.
	_add_site("palac_sapiehow", [outline, _square(_centre(outline), 1.0), _square(Vector2(-1191.0, -2277.8), 1.0)])
	sites[-1]["quiet"] = true


func _build_palac_sapiehow(site: Dictionary) -> void:
	kit_front(SAPIEHOW_ORIGIN, SAPIEHOW_ORIGIN + SAPIEHOW_AXIS)
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	var foot := _g - 0.8
	_sapiehow_corps(foot)
	var eave := _g + 10.4
	_sapiehow_north_range(foot, eave)
	# Tile roofs meet their crosswings above the eaves. The forecourt between the links stays open.
	# Each range is given as (u, v, half-length, half-depth).
	for wing: Vector4 in [Vector4(-41.9, -17.68, 5.5, 5.03),
			Vector4(17.2, -7.85, 4.65, 6.85), Vector4(60.4, -8.1, 4.6, 6.8),
			Vector4(76.3, -7.3, 11.25, 5.85)]:
		_prism(_rect(wing.x, wing.y, wing.z, wing.w), foot, eave, SAPIEHOW_WING, Color.TRANSPARENT)
		_hip(wing.x, wing.y, wing.z, wing.w, eave, 4.4, SAPIEHOW_TILE)
	var axis := _a
	_a = _b
	_b = -axis
	_gable(-0.52, -6.8, 2.6, 2.65, eave, 3.65, SAPIEHOW_WING, SAPIEHOW_TILE, false)
	for u: float in [65.85, 84.4]:
		_gable(-1.37, -6.1, -u, 2.8, eave, 3.95, SAPIEHOW_WING, SAPIEHOW_TILE, false)
	_a = axis
	_b = Vector2(-axis.y, axis.x)
	_collide(outline)
	_sapiehow_street_wings()
	kit_front(SAPIEHOW_ORIGIN, SAPIEHOW_ORIGIN + SAPIEHOW_AXIS)
	_sapiehow_garden_faces()
	kit_front(SAPIEHOW_ORIGIN, SAPIEHOW_ORIGIN + SAPIEHOW_AXIS)
	_sapiehow_court_front()
	_flood = false


## The street wall steps back before the north connector, under one continuous tile roof.
func _sapiehow_north_range(foot: float, eave: float) -> void:
	var body := _lpoly([[-47.35, -12.65], [12.65, -12.65], [12.65, -2.0], [-0.8, -2.0],
			[-0.8, -0.65], [-47.35, -0.65]])
	var ridge := _lpoly([[-41.3, -6.9], [7.1, -7.45], [7.1, -7.15], [-0.8, -7.15],
			[-0.83, -6.6], [-41.3, -6.6]])
	_prism(body, foot, eave, SAPIEHOW_WING, Color.TRANSPARENT)
	_slope(body, _inset_ring(body, -0.11), eave, ridge, eave + 4.4, SAPIEHOW_TILE)
	_cap(ridge, eave + 4.4, SAPIEHOW_TILE)
	kit_night("public_dark")
	kit_dormer(_w(-23.0, -10.9), -_b, eave + 1.34, SAPIEHOW_TILE, SAPIEHOW_FRAME, SAPIEHOW_GLASS)
	for u: float in [-32.2, -9.1]:
		kit_chimney(u, -6.92, eave + 3.95, 1.1, SAPIEHOW_TRIM, 0.7)


## A low mansard follows the recessed court line and the two projecting hipped end pavilions.
func _sapiehow_corps(foot: float) -> void:
	var body := _lpoly([[12.8, -30.7], [65.1, -30.7], [65.1, -14.8], [55.85, -14.8],
			[51.8, -14.8], [48.2, -18.5], [29.7, -18.5], [25.5, -14.5], [12.8, -14.5]])
	var eave := _g + 14.3
	var run := 0.0
	for i in body.size():
		var a := body[i]
		var b := body[(i + 1) % body.size()]
		if i >= 2 and i <= 7:
			kit_flood(FLOOD_CREAM)
		_wall(a, b, foot, eave, _out(body, a, b), SAPIEHOW_WALL, run)
		_flood = false
		run += a.distance_to(b)
	var skirt := _inset_ring(body, -0.16)
	var shoulder := _inset_ring(body, 0.85)
	var ridge := _lpoly([[19.0, -24.1], [59.1, -24.1], [59.1, -22.2], [55.8, -22.2],
			[53.0, -22.2], [49.5, -23.5], [28.4, -23.5], [24.5, -22.1], [19.0, -22.1]])
	_slope(body, skirt, eave, shoulder, _g + 15.3, SAPIEHOW_METAL.darkened(0.09))
	_slope(body, shoulder, _g + 15.3, ridge, _g + 17.4, SAPIEHOW_METAL)
	_cap(ridge, _g + 17.4, SAPIEHOW_METAL)

	var risalit := _rect(39.0, -18.5, 5.0, 0.68)
	kit_flood(FLOOD_CREAM)
	_prism(risalit, foot, eave, SAPIEHOW_WALL.lightened(0.05), Color.TRANSPARENT)
	# The front and garden crowns stand across the main roof axis.
	var axis := _a
	var cross := _b
	_a = cross
	_b = -axis
	_gable(-17.72, -21.4, -39.0, 5.25, eave, 3.5, SAPIEHOW_WALL, SAPIEHOW_METAL, false)
	_flood = false
	_gable(-30.82, -27.7, -39.0, 3.8, eave, 2.5, SAPIEHOW_WALL, SAPIEHOW_METAL, false)
	_a = axis
	_b = cross
	# The sculptural group is small at driving scale. Keep its three stone silhouettes.
	var crest := SAPIEHOW_TRIM.lightened(0.32)
	_lbox(39.0, -18.48, 0.45, 0.32, _g + 17.55, _g + 18.36, crest)
	_pyramid(_rect(39.0, -18.48, 0.4, 0.29), _g + 18.36, _g + 18.86, crest)
	for u: float in [34.38, 43.62]:
		_frustum(_rect(u, -18.08, 0.34, 0.26), eave + 0.1, _rect(u, -18.08, 0.2, 0.16),
				eave + 1.43, crest, crest)
	for u: float in [20.4, 29.1, 34.3, 45.3, 51.8, 59.0]:
		_lbox(u, -23.7, 0.38, 0.4, _g + 16.55, _g + 18.45, SAPIEHOW_WALL.darkened(0.18), M_STONE, SAPIEHOW_METAL)


## Five groups of three bays. The angled shoulders each take two bays and their recess takes one.
func _sapiehow_court_front() -> void:
	var edges := _lpoly([[12.95, -14.5], [25.4, -14.5], [25.55, -14.55], [29.65, -18.45],
			[29.85, -18.5], [34.0, -18.5], [34.02, -17.82], [43.98, -17.82],
			[44.0, -18.5], [48.1, -18.5], [48.25, -18.45], [51.75, -14.85],
			[51.9, -14.8], [64.95, -14.8]])
	var rhythms := [[1, 1, 1], [1, 1], [1], [1, 1.25, 1], [1], [1, 1], [1, 1, 1]]
	kit_flood(FLOOD_CREAM)
	for face in rhythms.size():
		var width := kit_front(edges[face * 2], edges[face * 2 + 1])
		kit_night("public_dark")
		var bays := kit_rhythm(0.42, width - 0.42, rhythms[face])
		var skip: Array = []
		if face == 0:
			skip = [Vector2i(0, 0), Vector2i(1, 0)]
		elif face == 3:
			skip = [Vector2i(1, 0)]
		elif face == 6:
			skip = [Vector2i(1, 0), Vector2i(2, 0)]
		kit_casements(bays, [_g + 1.65], 2.8, 0.72, SAPIEHOW_FRAME, SAPIEHOW_GLASS,
				Bars.CROSS, true, Color.TRANSPARENT, skip)
		kit_casements(bays, [_g + 11.07], 1.83, 0.62, SAPIEHOW_FRAME, SAPIEHOW_GLASS, Bars.MULLION)
		for i in bays.size():
			var head := Head.ARCH if face == 3 and i == 1 else Head.HOOD
			var half_window := 0.56 if face in [1, 5] else 0.77
			kit_tenement_window(bays[i], _g + 5.9, 3.0, half_window, SAPIEHOW_FRAME,
					SAPIEHOW_TRIM.lightened(0.10), head, SAPIEHOW_GLASS, Bars.CROSS)
		kit_shade(0.03, width - 0.03, _g + 4.98, 0.28, SAPIEHOW_WALL)
		kit_shade(0.03, width - 0.03, _g + 10.47, 0.25, SAPIEHOW_WALL)
		kit_shade(0.03, width - 0.03, _g + 14.12, 0.46, SAPIEHOW_WALL)
		if face in [0, 3, 6]:
			kit_lesenes(0.3, width - 0.3, _g + 5.13, _g + 10.21, 2, SAPIEHOW_TRIM, 0.46)
		if face == 3:
			_sapiehow_entrance(width, bays[1])


func _sapiehow_entrance(width: float, door: float) -> void:
	kit_door(door, _g + 1.0, 3.38, 1.14, SAPIEHOW_TRIM.lightened(0.14), SAPIEHOW_ENTRY, true)
	kit_ledge(door - 1.59, door + 1.59, _g + 0.49, 0.24, SAPIEHOW_TRIM, 1.05)
	kit_ledge(door - 1.42, door + 1.42, _g + 0.73, 0.23, SAPIEHOW_TRIM, 0.70)
	kit_balcony_run(door - 1.32, door + 1.32, _g + 5.54, Rail.SCREEN,
			Color("#53463b"), SAPIEHOW_TRIM, 0.92)
	kit_ledge(0.0, width, _g + 13.83, 0.32, SAPIEHOW_TRIM.lightened(0.18), 0.28)
	kit_face(0.1)
	kit_pediment(door, 5.23, _g + 14.31, 3.48, SAPIEHOW_TRIM.lightened(0.28),
			SAPIEHOW_METAL, 0.12, SAPIEHOW_WALL.darkened(0.14))


## Window groups along Zakroczymska. The six middle bays of the north range cross the wall jog.
func _sapiehow_street_wings() -> void:
	var edges := _lpoly([[-47.25, -0.65], [-33.05, -0.65], [-33.05, -0.65], [-8.0, -0.65],
			[-8.0, -0.65], [-0.9, -0.65], [-0.7, -2.0], [12.48, -2.0],
			[12.65, -1.0], [21.8, -1.0], [55.85, -1.3], [64.93, -1.3],
			[65.15, -1.45], [81.1, -1.45], [81.1, -1.45], [87.46, -1.45]])
	var rhythms := [[1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1], [1, 1, 1],
			[1, 1.25, 1], [1, 1.25], [1, 1, 1, 1, 1], [1, 1]]
	for face in rhythms.size():
		var width := kit_front(edges[face * 2], edges[face * 2 + 1])
		kit_night("public_dark")
		var bays := kit_rhythm(0.24, width - 0.24, rhythms[face])
		var door := 1 if face in [4, 5] else -1
		kit_casements(bays, [_g + 2.0, _g + 5.7], 2.37, 0.62, SAPIEHOW_FRAME, SAPIEHOW_GLASS,
				Bars.MULLION, true, Color.TRANSPARENT, [Vector2i(door, 0)])
		if door >= 0:
			kit_gateway(bays[door], _g + 0.86, 2.96, 0.86, SAPIEHOW_TRIM, false)
		kit_shade(0.013, width - 0.013, _g + 4.98, 0.21, SAPIEHOW_WING)
		kit_shade(0.013, width - 0.013, _g + 10.24, 0.38, SAPIEHOW_WING)
		if face in [2, 6, 7]:
			kit_face(0.15 if face == 2 else 0.1)
			var crown := bays[-1] if face == 2 else (0.85 if face == 6 else width * 0.55)
			kit_casement(crown, _g + 10.75, 1.32, 0.53, SAPIEHOW_FRAME, SAPIEHOW_GLASS,
					Bars.NONE, false, SAPIEHOW_TRIM)


## Smaller windows on the garden wall, wing returns and the short walls of the forecourt.
func _sapiehow_garden_faces() -> void:
	var garden := _lpoly([[65.1, -30.7], [12.8, -30.7], [12.8, -14.5], [65.1, -14.8]])
	var wings := _lpoly([[-0.85, -12.65], [-35.5, -12.65], [-36.4, -12.65], [-36.4, -22.71],
			[-47.4, -22.71], [-47.35, -0.65], [87.55, -1.45], [87.55, -13.15],
			[87.55, -13.15], [65.05, -13.15], [21.85, -1.0], [21.85, -14.7],
			[55.8, -14.9], [55.8, -1.30]])
	var width := kit_front(garden[0], garden[1])
	kit_night("public_dark")
	var rear := _spread(2.6, width - 2.6, 15)
	kit_panes(rear, [_g + 1.65, _g + 11.16], 1.34, 1.85, SAPIEHOW_GLASS)
	kit_casements(rear, [_g + 5.85], 3.15, 0.71, SAPIEHOW_FRAME, SAPIEHOW_GLASS, Bars.MULLION, true)
	for y: float in [4.98, 10.47, 14.12]:
		kit_shade(0.08, width - 0.08, _g + y, 0.28, SAPIEHOW_WALL)
	for face: int in [0, 1]:
		width = kit_front(garden[1 + 2 * face], garden[(2 + 2 * face) % garden.size()])
		kit_night("public_dark")
		kit_panes(_spread(2.1, width - 2.1, 4), [_g + 5.85, _g + 11.16], 1.13, 1.86, SAPIEHOW_GLASS)
		kit_shade(0.08, width - 0.08, _g + 14.12, 0.3, SAPIEHOW_WALL)
	for face in 7:
		width = kit_front(wings[2 * face], wings[2 * face + 1])
		kit_night("public_dark")
		var rows := [_g + 2.1, _g + 5.85]
		if face == 2:
			# The north street return has three sash axes and a blind stretch at the corner.
			var return_bays := kit_rhythm(0.65, width - 0.65, [-0.55, 1, 1, 1, -2.2])
			kit_casements(return_bays, rows, 2.18, 0.56, SAPIEHOW_FRAME, SAPIEHOW_GLASS, Bars.MULLION)
		else:
			kit_panes(_spread(1.65, width - 1.65, maxi(2, roundi(width / 3.15))), rows, 1.12, 2.18, SAPIEHOW_GLASS)
		kit_shade(0.06, width - 0.06, _g + 10.25, 0.3, SAPIEHOW_WING)
# --- Polska Wytwórnia Papierów Wartościowych (docs/landmarks/specs/pwpw.md) ------------------

const PWPW_ORIGIN := Vector2(-1246.0, -2420.0)
const PWPW_AXIS := Vector2(0.969, -0.247)
const PWPW_DATUM := Vector2(-1236.4, -2383.7)
const PWPW_WALL := Color("#d4ccba")  # warm stone in the Sanguszki street photos
const PWPW_ROOF := Color("#626870")  # grey membrane in the 3D top view
const PWPW_PLANT := Color("#92958e")
const PWPW_BARREL := Color("#46545e")
const PWPW_PLINTH := Color("#978074")
const PWPW_BASE := Color("#8d7e6d")  # dark brown-grey panels at the foot of the works
const PWPW_FRAME := Color("#434947")
const PWPW_GLASS := Color("#526571")
const PWPW_RECEPTION_GLOW := Color("#e5c996")
const PWPW_STAIR_GLOW := Color("#e6dac2")

## Mapped part centres from massing_parts.py. Roof datums are measured up from PWPW_DATUM so
## the roofs of joined wings stay aligned across the slope. The two detached parts use local grade.
const PWPW_EAVES := {
	Vector2i(-1213, -2412): 17.2,  # north-west street range
	Vector2i(-1236, -2384): 20.0,  # west return at Zakroczymska
	Vector2i(-1203, -2364): 20.3,  # south-west range with the lower street projection
	Vector2i(-1188, -2396): 12.4,  # low west service hall
	Vector2i(-1176, -2437): 15.1,  # north-west side of the centre projection
	Vector2i(-1153, -2450): 21.7,  # projecting Sanguszki range
	Vector2i(-1161, -2427): 21.4,  # west spine of the centre court
	Vector2i(-1153, -2403): 20.5,  # foot of the west spine
	Vector2i(-1132, -2426): 21.4,  # east spine of the centre court
	Vector2i(-1126, -2410): 20.5,  # foot of the east spine
	Vector2i(-1136, -2390): 20.5,  # Wójtowska range against the centre court
	Vector2i(-1112, -2393): 24.0,  # Wójtowska stair block
	Vector2i(-1108, -2404): 17.8,  # connector to the east hall
	Vector2i(-1083, -2410): 17.8,  # east hall supporting the setback roof
	Vector2i(-1101, -2458): 17.2,  # long north-east street range
	Vector2i(-1071, -2464): 13.5,  # north half of the east return
	Vector2i(-1062, -2427): 13.5,  # south half of the east return
	Vector2i(-1112, -2439): 14.2,  # two-level attachment at the north end of the east court
	Vector2i(-1121, -2423): 4.7,   # small east court lean-to
	Vector2i(-1121, -2477): 6.4,   # reception above its own grade
	Vector2i(-1055, -2422): 4.4,   # low shed above its own grade
}

## [lower roof datum, plan limits of the upper piece] for the mapped outlines with two levels.
const PWPW_STEPS := {
	Vector2i(-1203, -2364): [15.6, Rect2(-5.0, -66.4, 85.0, 22.0)],
	Vector2i(-1236, -2384): [17.6, Rect2(1.8, -49.0, 14.0, 23.0)],
	Vector2i(-1153, -2450): [8.2, Rect2(75.0, -0.1, 47.0, 15.0)],
	Vector2i(-1153, -2403): [5.0, Rect2(74.0, -46.0, 12.8, 14.0)],
	Vector2i(-1136, -2390): [5.0, Rect2(75.0, -65.0, 45.0, 20.6)],
	Vector2i(-1112, -2393): [17.8, Rect2(120.1, -63.0, 6.0, 12.0)],
	Vector2i(-1108, -2404): [5.0, Rect2(125.0, -62.0, 14.0, 22.0)],
	Vector2i(-1112, -2439): [5.0, Rect2(118.0, -11.5, 26.0, 10.0)],
}

const PWPW_DETACHED := [Vector2i(-1121, -2477), Vector2i(-1055, -2422)]

## Bay groups on the simplified OSM edges. A negative width reserves a blank pier.
## The stepped end walls have their own eaves where the high part is set back.
const PWPW_STREET_FACES := {
	Vector2i(-1213, -2412): [
		{"edge": 5, "bays": [-0.6, 1, 1, 1, 1, 1, 1, -0.38, 1, 1, 1, 1, 1, 1, -0.7],
			"tiers": 3, "attic": true, "dressed": true},
		{"edge": 3, "bays": [-0.65, 1, -0.45], "tiers": 3, "attic": true},
	],
	Vector2i(-1236, -2384): [
		{"edge": 3, "bays": [-0.5, 1, 1, 1, 1, 1, -0.65],
			"tiers": 3, "attic": true, "dressed": true, "eave": 17.6},
	],
	Vector2i(-1203, -2364): [
		{"edge": 2, "bays": [1, 1, 1, 1, 1, -0.55, 1, 1, 1, 1, 1, 1, 1], "tiers": 4},
		{"edge": 7, "bays": [-1.2, 0.8, -0.7], "tiers": 2, "eave": 15.6},
	],
	Vector2i(-1153, -2450): [
		{"edge": 5, "bays": [-1.35, 0.65, -0.55], "tiers": 3, "attic": true},
		{"edge": 6, "bays": [-0.3, 1, 1, 1, 1, -0.3],
			"tiers": 4, "attic": true, "dressed": true, "entry": true, "base_lights": true},
		{"edge": 8, "bays": [-1], "tiers": 0},
		{"edge": 10, "bays": [-0.25, 0.6, -0.25], "tiers": 3, "attic": true},
	],
	Vector2i(-1136, -2390): [
		{"edge": 14, "bays": [1, 1, 1, 1, 1, 1, 1, 1, -0.4], "tiers": 4, "base_lights": true},
	],
	Vector2i(-1108, -2404): [
		{"edge": 2, "bays": [1], "tiers": 3},
		{"edge": 6, "bays": [1], "tiers": 3},
	],
	Vector2i(-1083, -2410): [
		{"edge": 8, "bays": [-0.18, 1, -0.18], "tiers": 4, "ribbon": true},
		{"edge": 6, "bays": [-0.12, 1, -0.12], "tiers": 4, "ribbon": true},
		{"edge": 4, "bays": [-0.15, 1, -0.3], "tiers": 4, "ribbon": true},
		{"edge": 0, "bays": [-0.32, 1.2, 1, 1.15, -0.35], "tiers": 4, "ribbon": true},
	],
	Vector2i(-1101, -2458): [
		{"edge": 0, "bays": [-0.4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.48],
			"tiers": 4, "attic": true, "dressed": true},
	],
	Vector2i(-1071, -2464): [
		{"edge": 1, "bays": [-0.54, 0.48, -1], "tiers": 3, "attic": true},
		{"edge": 4, "bays": [-0.45, 1, 1, 1, 1, -0.28], "tiers": 3, "attic": true},
	],
	Vector2i(-1062, -2427): [
		{"edge": 2, "bays": [-0.34, 1, 1, 1, 1, 1, 1, -0.45], "tiers": 3, "attic": true},
	],
}

## Exposed court walls. The joined and roofed-over edges can stay plain.
const PWPW_COURT_FACES := {
	Vector2i(-1176, -2437): [3],
	Vector2i(-1161, -2427): [2, 4, 6],
	Vector2i(-1132, -2426): [3, 5],
	Vector2i(-1126, -2410): [0, 2],
	Vector2i(-1101, -2458): [4, 5],
	Vector2i(-1071, -2464): [6],
	Vector2i(-1062, -2427): [0],
	Vector2i(-1112, -2439): [8],
}


func _find_pwpw() -> void:
	var outlines := {}
	for bld: Dictionary in data.get("buildings", []):
		if bld.get("kind", "") not in ["industrial", "office", "outbuilding"]:
			continue
		var ring := _pts(bld["p"])
		var centre := Vector2i(_centre(ring).round())
		if ring.size() >= 3 and PWPW_EAVES.has(centre):
			outlines[centre] = ring
	# Earlier maps have no works here. The outline set comes through SITE_AREAS on a sector build.
	if outlines.is_empty():
		return
	var zone: Array[PackedVector2Array] = []
	var ranges := {}
	for centre: Vector2i in PWPW_EAVES:
		if not outlines.has(centre):
			continue
		var ring: PackedVector2Array = outlines[centre]
		ranges[centre] = kit_ccw(_simplify(ring, 0.85))
		zone.append(ring)
		var mid := _centre(ring)
		if not Geometry2D.is_point_in_polygon(mid, ring):
			zone.append(_square(mid, 0.35))
	# GUGiK's main run encloses a court, so its bounding-box centre is outside any mapped wing.
	if outlines.has(Vector2i(-1153, -2450)):
		zone.append(_square(Vector2(-1150.01, -2411.97), 1.0))
	_add_site("pwpw", zone)
	sites[-1]["ranges"] = ranges
	sites[-1]["quiet"] = true


func _build_pwpw(site: Dictionary) -> void:
	_g = map.terrain_height(PWPW_DATUM.x, PWPW_DATUM.y)
	_mode = M_STONE
	kit_front(PWPW_ORIGIN, PWPW_ORIGIN + PWPW_AXIS)
	_b = -_b  # The roof plan uses positive v uphill toward Sanguszki.
	var ranges: Dictionary = site["ranges"]
	var raised := {}
	var eaves := {}
	for centre: Vector2i in ranges:
		var ring: PackedVector2Array = ranges[centre]
		var foot := _ground_under(ring)
		var top: float = (_g if centre not in PWPW_DETACHED else foot) + PWPW_EAVES[centre]
		eaves[centre] = top
		if PWPW_STEPS.has(centre):
			var step: Array = PWPW_STEPS[centre]
			var lower := _g + float(step[0])
			_prism(ring, foot - 0.6, lower, PWPW_WALL, PWPW_ROOF)
			for upper: PackedVector2Array in Geometry2D.intersect_polygons(ring, _lrect(step[1])):
				var high := kit_ccw(upper)
				_prism(high, lower, top, PWPW_WALL, PWPW_ROOF)
				raised[centre] = high
		else:
			var roof := PWPW_ROOF.darkened(0.18) if centre == Vector2i(-1121, -2477) else PWPW_ROOF
			_prism(ring, foot - 0.6, top, PWPW_WALL, roof)
		_collide(ring)
	_pwpw_roof_masses(ranges)
	_pwpw_wall_foot()
	_pwpw_facades(ranges, raised, eaves)


## The shallow street ridges, roof plant, and the southeast hall's long barrel.
func _pwpw_roof_masses(ranges: Dictionary) -> void:
	if ranges.has(Vector2i(-1213, -2412)):
		_hip(35.2, -20.9, 37.8, 5.35, _g + 17.2, 0.8, PWPW_ROOF.lightened(0.05))
	if ranges.has(Vector2i(-1101, -2458)):
		_hip(147.9, 0.1, 25.0, 4.7, _g + 17.2, 0.75, PWPW_ROOF.lightened(0.06))
	if ranges.has(Vector2i(-1188, -2396)):
		for box: Vector4 in [
			Vector4(26.0, -39.0, 8.2, 6.6), Vector4(45.7, -33.6, 9.7, 3.4),
			Vector4(49.0, -43.4, 13.0, 3.8), Vector4(68.8, -36.9, 6.2, 6.8),
		]:
			_lbox(box.x, box.y, box.z, box.w, _g + 12.4, _g + 16.0, PWPW_PLANT)
		_lbox(36.0, -34.4, 7.5, 1.2, _g + 12.4, _g + 17.1, PWPW_BARREL)
		_lbox(58.7, -43.8, 6.1, 1.7, _g + 12.4, _g + 17.5, PWPW_PLANT.darkened(0.12))
		_lbox(67.0, -36.2, 2.5, 2.1, _g + 16.0, _g + 18.5, PWPW_PLANT.lightened(0.08))
	if ranges.has(Vector2i(-1153, -2450)):
		_lbox(86.1, 7.6, 2.0, 2.8, _g + 21.7, _g + 23.0, PWPW_PLANT)
		_lbox(111.3, 6.9, 1.7, 2.7, _g + 21.7, _g + 22.7, PWPW_PLANT)
	if ranges.has(Vector2i(-1126, -2410)):
		_lbox(116.3, -41.2, 1.75, 1.9, _g + 20.5, _g + 23.4, PWPW_PLANT)
	if ranges.has(Vector2i(-1083, -2410)):
		_lbox(153.7, -49.0, 13.6, 11.9, _g + 17.8, _g + 18.7, PWPW_PLANT.lightened(0.16))
		_lbox(145.4, -56.9, 3.0, 2.0, _g + 18.7, _g + 20.1, PWPW_PLANT)
		_lbox(146.7, -41.8, 4.1, 1.8, _g + 18.7, _g + 20.4, PWPW_PLANT)
		_lbox(158.7, -49.1, 6.4, 11.3, _g + 18.7, _g + 19.5, PWPW_PLANT)
		_pwpw_barrel(158.7, -49.1, 6.25, 11.15, _g + 19.5, 3.7)
		_lbox(168.3, -48.0, 1.65, 9.4, _g + 17.8, _g + 19.6, PWPW_PLANT)
	if ranges.has(Vector2i(-1112, -2439)):
		for u: float in [151.0, 155.2, 160.6]:
			var ring := _rect(u, -14.2, 1.45, 5.35)
			var ground := _ground_under(ring)
			_prism(ring, ground - 0.2, ground + 2.45, PWPW_BARREL, PWPW_BARREL.lightened(0.16))


## Six curved roof strips between two closed, low arched ends.
func _pwpw_barrel(u: float, v: float, half_width: float, half_depth: float, y: float, rise: float) -> void:
	var south := _w(u, v - half_depth)
	var north := _w(u, v + half_depth)
	var axis := (north - south).normalized()
	var toward_north := Vector3(axis.x, 0.0, axis.y)
	var south_base := Vector3(south.x, y, south.y)
	var north_base := Vector3(north.x, y, north.y)
	for i in 6:
		var a := PI * float(i) / 6.0
		var b := PI * float(i + 1) / 6.0
		var da := Vector3(_a.x * half_width * cos(a), rise * sin(a), _a.y * half_width * cos(a))
		var db := Vector3(_a.x * half_width * cos(b), rise * sin(b), _a.y * half_width * cos(b))
		var m := (a + b) * 0.5
		var n := Vector3(_a.x * cos(m) / half_width, sin(m) / rise, _a.y * cos(m) / half_width).normalized()
		_quad(south_base + da, south_base + db, north_base + db, north_base + da, n, PWPW_BARREL)
		_tri(south_base, south_base + da, south_base + db, -toward_north, PWPW_BARREL,
				Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, -1.0)
		_tri(north_base, north_base + da, north_base + db, toward_north, PWPW_BARREL,
				Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, -1.0)


## The public-side stone plinth follows the slope and turns back toward the reception forecourt.
func _pwpw_wall_foot() -> void:
	var runs := [
		_pts([-1255.2, -2396.0, -1259.2, -2405.9, -1226.0, -2427.4, -1195.2, -2447.2,
				-1155.0, -2472.7, -1142.7, -2480.8]),
		_pts([-1138.2, -2483.7, -1127.7, -2490.8, -1100.4, -2507.9, -1086.9, -2512.0,
				-1079.0, -2511.6, -1071.0, -2508.5, -1064.1, -2502.4, -1057.8, -2494.0]),
	]
	for run: PackedVector2Array in runs:
		var edge := PackedVector3Array()
		for i in run.size():
			var p := run[i]
			var before := run[maxi(i - 1, 0)]
			var after := run[mini(i + 1, run.size() - 1)]
			var side := (after - before).normalized().orthogonal() * 0.22
			var ground: float = map.terrain_height(p.x, p.y)
			edge.append(Vector3(p.x - side.x, ground, p.y - side.y))
			edge.append(Vector3(p.x + side.x, ground, p.y + side.y))
		for i in run.size() - 1:
			var a := edge[2 * i]
			var b := edge[2 * i + 1]
			var c := edge[2 * i + 2]
			var d := edge[2 * i + 3]
			var up := Vector3.UP * 0.82
			var down := Vector3.DOWN * 0.3
			var along := (run[i + 1] - run[i]).normalized()
			var n := Vector3(along.y, 0.0, -along.x)
			_quad(a + down, c + down, c + up, a + up, -n, PWPW_PLINTH)
			_quad(b + down, d + down, d + up, b + up, n, PWPW_PLINTH)
			_quad(a + up, b + up, d + up, c + up, Vector3.UP, PWPW_PLINTH.lightened(0.09))
			var start := (a + b) * 0.5 + up
			var end := (c + d) * 0.5 + up
			var cap := Vector3.UP * 1.08
			for rail: float in [0.14, 1.01]:
				var lift := Vector3.UP * rail + n * 0.045
				var depth := Vector3.UP * 0.065
				_quad(start + lift, end + lift, end + lift + depth, start + lift + depth, -n, PWPW_FRAME)
			var length := start.distance_to(end)
			var bars := maxi(1, roundi(length / 1.85))
			for j in bars:
				var t := float(j + 0.5) / bars
				var half := 0.055 / length
				var left := start.lerp(end, t - half)
				var right := start.lerp(end, t + half)
				_quad(left, right, right + cap, left + cap, -n, PWPW_FRAME)
			var ring := PackedVector2Array([Vector2(a.x, a.z), Vector2(b.x, b.z),
					Vector2(d.x, d.z), Vector2(c.x, c.z)])
			_collide_span(ring, minf(a.y, c.y) - 0.3, maxf(a.y, c.y) + 1.90)


func _pwpw_facades(ranges: Dictionary, raised: Dictionary, eaves: Dictionary) -> void:
	var datum := _g
	for centre: Vector2i in PWPW_STREET_FACES:
		if not ranges.has(centre):
			continue
		var ring: PackedVector2Array = ranges[centre]
		for face: Dictionary in PWPW_STREET_FACES[centre]:
			var top: float = datum + face["eave"] if face.has("eave") else eaves[centre]
			_pwpw_street(ring, face, top)
	for centre: Vector2i in PWPW_COURT_FACES:
		if not ranges.has(centre):
			continue
		for edge: int in PWPW_COURT_FACES[centre]:
			var top: float = datum + 5.0 if centre == Vector2i(-1112, -2439) else eaves[centre]
			_pwpw_court(ranges[centre], edge, top)
	# These two court faces stand on the real setback, inside their original plan edges.
	for centre: Vector2i in [Vector2i(-1153, -2450), Vector2i(-1136, -2390)]:
		if not raised.has(centre):
			continue
		var ring: PackedVector2Array = raised[centre]
		var inward := -PWPW_AXIS.normalized().orthogonal()
		if centre == Vector2i(-1136, -2390):
			inward = -inward
		var edge := _edge_facing(ring, inward, 18.0)
		if edge >= 0:
			_pwpw_court(ring, edge, eaves[centre])
	if ranges.has(Vector2i(-1213, -2412)):
		_pwpw_stair(ranges[Vector2i(-1213, -2412)], 0, eaves[Vector2i(-1213, -2412)], true)
	if ranges.has(Vector2i(-1112, -2393)):
		_pwpw_stair(ranges[Vector2i(-1112, -2393)], 0, eaves[Vector2i(-1112, -2393)], false)
	if ranges.has(Vector2i(-1121, -2477)):
		_pwpw_reception(ranges[Vector2i(-1121, -2477)], eaves[Vector2i(-1121, -2477)])
	_g = datum


## A street elevation uses the survey's bay widths, including spaces reserved for blank piers.
func _pwpw_street(ring: PackedVector2Array, face: Dictionary, top: float) -> void:
	var edge: int = face["edge"]
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	_g = _ground_under(PackedVector2Array([a, a.lerp(b, 0.5), b]))
	kit_night("industrial")
	kit_flat(0.0)  # Profile: industrial
	var rows: Array[float] = []
	for tier: int in range(int(face["tiers"]) - 1, -1, -1):
		var sill := top - 4.7 - 3.65 * tier
		if sill >= _g + 0.55:
			rows.append(sill)
	var base_top := minf(_g + 2.8, rows[0] - 0.33) if not rows.is_empty() else _g + 2.0
	_pwpw_bands(width, base_top, top)
	var rhythm: Array = face["bays"]
	var inset := minf(0.54, width * 0.12)
	var centres := kit_rhythm(inset, width - inset, rhythm)
	var units := 0.0
	for weight: float in rhythm:
		units += absf(weight)
	var unit := (width - 2.0 * inset) / units
	var index := 0
	var dressed: bool = face.get("dressed", false)
	var entry: bool = face.get("entry", false)
	var base_lights: bool = face.get("base_lights", false) and not rows.is_empty() and rows[0] >= base_top + 2.12
	for weight: float in rhythm:
		if weight <= 0.0:
			continue
		var at := centres[index]
		var bay := unit * weight
		if face.get("ribbon", false):
			for sill: float in rows:
				kit_ribbon(at - bay * 0.40, at + bay * 0.40, sill + 0.30, 1.42,
						2.15, PWPW_FRAME, PWPW_GLASS)
		else:
			var half := minf(bay * 0.35, 1.58)
			kit_casements([at], rows, 2.46, half, PWPW_FRAME, PWPW_GLASS,
					Bars.CROSS if dressed else Bars.MULLION, dressed)
			if face.get("attic", false):
				kit_casement(at, top - 1.94, 0.78, half * 0.72, PWPW_FRAME, PWPW_GLASS, Bars.NONE, false)
			if base_lights and (not entry or absf(at - width * 0.5) > 3.2):
				kit_casement(at, base_top + 0.37, 1.08, half * 0.69, PWPW_FRAME, PWPW_GLASS, Bars.NONE, false)
		if index + 1 < centres.size() and not face.get("ribbon", false):
			var pier := (at + centres[index + 1]) * 0.5
			kit_lesenes(pier, pier, base_top + 0.12, top - 0.93, 1, PWPW_WALL.lightened(0.17), 0.48)
		index += 1
	if entry:
		_pwpw_portal(width * 0.5, 2.2)


func _pwpw_bands(width: float, base_top: float, top: float) -> void:
	var margin := minf(0.16, width * 0.05)
	kit_shade(margin, width - margin, base_top, base_top - _g + 0.25, PWPW_BASE.lightened(0.24))
	kit_ledge(margin, width - margin, top - 0.57, 0.31, PWPW_BASE.lightened(0.19), 0.17)
	kit_shade(margin, width - margin, top - 0.59, 0.25, PWPW_WALL)


func _pwpw_portal(u: float, half_width: float) -> void:
	kit_face(0.10)
	kit_gateway(u, _g + 0.08, 2.88, half_width, PWPW_BASE.lightened(0.12), false)
	kit_canopy(u, _g + 3.80, half_width + 0.43, 0.93, PWPW_BASE, PWPW_WALL)
	kit_face(0.0)


func _pwpw_court(ring: PackedVector2Array, edge: int, top: float) -> void:
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	_g = _ground_under(PackedVector2Array([a, b]))
	kit_night("industrial")
	var count := maxi(1, roundi((width - 0.85) / 4.0))
	var rows: Array[float] = []
	for level in 4:
		var sill := top - 4.0 - 3.65 * level
		if sill > _g + 0.85:
			rows.append(sill)
	kit_panes(_spread(0.43, width - 0.43, count), rows, minf(1.9, (width - 0.85) / count * 0.59),
			1.62, PWPW_GLASS, 0.065)


## Upper stair panes follow the industrial profile. One work-rank landing stays lit past midnight.
func _pwpw_stair(ring: PackedVector2Array, edge: int, top: float, corner: bool) -> void:
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	_g = _ground_under(PackedVector2Array([a, b]))
	kit_night("industrial")
	_pwpw_bands(width, _g + 2.6, top)
	var u := width * 0.5
	var landing := _g + (4.2 if corner else 3.1)
	if corner:
		kit_lesenes(0.22, width - 0.22, _g + 2.68, top - 0.92, 2, PWPW_BASE.lightened(0.24), 0.65)
		_pwpw_portal(u, 1.26)
	kit_stair_strip(u, landing + 2.76, top - 1.75, 0.42, PWPW_FRAME, PWPW_GLASS, 3.55)
	_kquad(u - 0.50, u + 0.50, landing, landing + 2.40, 0.03, PWPW_FRAME)
	_kquad(u - 0.42, u + 0.42, landing + 0.08, landing + 2.32, 0.067, PWPW_STAIR_GLOW,
			pack_pane(1, 0.04 if corner else 0.16, 0.75))


## The separated reception's corner entrance reads in warm glass below its dark fascia.
func _pwpw_reception(ring: PackedVector2Array, top: float) -> void:
	for edge: int in [0, 2, 3, 4, 6, 8, 10]:
		var a := ring[edge]
		var b := ring[(edge + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		_g = _ground_under(PackedVector2Array([a, a.lerp(b, 0.5), b]))
		kit_night("industrial")
		_pwpw_bands(width, _g + 1.0, top)
		if edge in [2, 3]:
			var u := width * 0.5
			var half := width * 0.34
			_pwpw_portal(u, half)
			kit_face(0.12)
			kit_lobby(u - half + 0.28, u + half - 0.28, 2.80, PWPW_RECEPTION_GLOW)
		else:
			var centres := kit_rhythm(0.38, width - 0.38, [1, 1, 1] if width < 12.0 else [1, 1, 1.25, 1.25, 1])
			var half := minf(0.74, (width - 0.76) * 0.13)
			kit_casements(centres, [_g + 1.44], 1.81, half, PWPW_FRAME, PWPW_GLASS, Bars.MULLION, false)
# --- Nowe Miasto, Bonifraterska and Piesza (specs jana_bozego.md and benona.md) -----------------

const JANA_ORIGIN := Vector2(-1600.0, -2148.8)
const JANA_AXIS := Vector2(0.8526, -0.5226)
const JANA_WALL := Color("#e0d2b6")
const JANA_FRONT := Color("#eee9de")
const JANA_STONE := Color("#aea18e")
const JANA_FRAME := Color("#cdc4aa")
const JANA_GLASS := Color("#565a58")
const JANA_WING_WALL := Color("#c2b393")
const JANA_WING_FRAME := Color("#f3ead7")
const JANA_COPPER := Color("#78918a")
const JANA_LANTERN := Color("#526d64")
const JANA_CAP := Color("#465955")
const JANA_TILE := Color("#a76150")
const JANA_WINGS := [Rect2(-1.3, -26.5, 7.0, 16.7), Rect2(-1.3, 10.04, 7.55, 13.55)]

const BENONA_ORIGIN := Vector2(-991.5, -2162.4)
const BENONA_AXIS := Vector2(0.949, -0.315)
const BENONA_WALL := Color("#e6dcc8")
const BENONA_STONE := Color("#ab987e")
const BENONA_FRAME := Color("#c7bba4")
const BENONA_GLASS := Color("#555654")
const BENONA_TILE := Color("#765953")
const BENONA_COPPER := Color("#668c81")
const BENONA_HOUSE_WALL := Color("#c7bda8")
const BENONA_HOUSE_ROOF := Color("#79847c")


func _find_jana_bozego() -> void:
	var church := _landmark("Kościół Świętego Jana Bożego")
	if church.is_empty():
		return
	# Two unnamed plans abut the church on Bonifraterska. The named convent is across Dolańskiego.
	kit_front(JANA_ORIGIN, JANA_ORIGIN + JANA_AXIS)
	_add_site("jana_bozego", [church, _lrect(JANA_WINGS[0]), _lrect(JANA_WINGS[1])])


func _build_jana_bozego(site: Dictionary) -> void:
	kit_front(JANA_ORIGIN, JANA_ORIGIN + JANA_AXIS)
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var nave := _rect(9.38, -0.48, 11.43, 5.62)
	var low_body := _rect(16.42, -1.55, 10.93, 11.62)
	kit_flood(FLOOD_CREAM)
	_wall(nave[3], nave[0], _g - 0.8, _g + 13.7, -_a, JANA_FRONT)
	_flood = false
	_prism(nave, _g - 0.8, _g + 13.7, JANA_WALL, Color.TRANSPARENT)
	_gable(-2.05, 20.81, -0.48, 5.62, _g + 13.7, 4.4, JANA_WALL, JANA_COPPER)
	_prism(low_body, _g - 0.8, _g + 7.5, JANA_WALL, Color.TRANSPARENT)
	_hip(16.42, -1.55, 10.93, 11.62, _g + 7.5, 3.2, JANA_COPPER)
	# Two shoulders rise off the lower wrap, just behind the projecting main gable.
	var shoulders: Array[PackedVector2Array] = []
	for shoulder: Rect2 in [Rect2(-1.4, -10.0, 7.2, 4.0), Rect2(-1.4, 5.0, 7.2, 5.18)]:
		var c := shoulder.get_center()
		var h := shoulder.size * 0.5
		var ring := _lrect(shoulder)
		shoulders.append(ring)
		kit_flood(FLOOD_CREAM)
		_wall(ring[3], ring[0], _g - 0.8, _g + 11.4, -_a, JANA_FRONT)
		var outer_edge := 0 if c.y < 0.0 else 2
		_wall(ring[outer_edge], ring[outer_edge + 1], _g - 0.8, _g + 11.4,
				_out(ring, ring[outer_edge], ring[outer_edge + 1]), JANA_FRONT)
		_flood = false
		_prism(ring, _g - 0.8, _g + 11.4, JANA_WALL, Color.TRANSPARENT)
		_hip(c.x, c.y, h.x, h.y, _g + 11.4, 1.8, JANA_COPPER)
	_jana_bozego_lantern()
	_jana_bozego_front(nave, shoulders)
	_jana_bozego_courtyard(nave, low_body)
	for i in JANA_WINGS.size():
		kit_front(JANA_ORIGIN, JANA_ORIGIN + JANA_AXIS)
		var plan: Rect2 = JANA_WINGS[i]
		var c := plan.get_center()
		var h := plan.size * 0.5
		var ring: PackedVector2Array = site["zone"][i + 1]
		_g = _ground_under(ring)
		var eave := 7.5 if i == 0 else 7.2
		_prism(ring, _g - 0.8, _g + eave, JANA_WING_WALL, Color.TRANSPARENT)
		_hip(c.x, c.y, h.x, h.y, _g + eave, 2.6 if i == 0 else 2.5, JANA_TILE)
		var stacks := [-21.3, -14.6] if i == 0 else [18.0]
		for at: float in stacks:
			kit_chimney(c.x + 0.52, at, _g + eave + 1.85, 1.85, JANA_WING_FRAME, 0.82)
		_jana_bozego_wing(ring, eave, i == 0)
	for ring: PackedVector2Array in site["zone"]:
		_collide(ring)


## The narrow lantern and its bell-shaped copper cap sit on the street end of the ridge.
func _jana_bozego_lantern() -> void:
	var c := _w(0.9, -0.48)
	_prism(_circle(c, 1.58, 8), _g + 16.6, _g + 21.55, JANA_LANTERN, Color.TRANSPARENT)
	_frustum(_circle(c, 1.65, 8), _g + 21.55, _circle(c, 1.11, 8), _g + 22.75, JANA_CAP)
	_frustum(_circle(c, 1.11, 8), _g + 22.75, _circle(c, 0.46, 8), _g + 23.95, JANA_CAP)
	_pyramid(_circle(c, 0.46, 8), _g + 23.95, _g + 24.48, JANA_CAP)
	_lbox(0.9, -0.48, 0.065, 0.065, _g + 24.34, _g + 25.1, JANA_LANTERN)
	_lbox(0.9, -0.48, 0.053, 0.33, _g + 24.81, _g + 24.90, JANA_LANTERN)


## The white street order, with the working dial on the pediment above the choir window.
func _jana_bozego_front(nave: PackedVector2Array, shoulders: Array[PackedVector2Array]) -> void:
	var width := kit_front(nave[0], nave[3])
	var middle := kit_rhythm(0.0, width, [-0.7, 2.2, -0.7])[0]
	kit_night("public_dark", 13.7)
	kit_flood(FLOOD_CREAM)
	kit_gateway(middle, _g + 0.40, 3.05, 1.02, JANA_STONE, false)
	kit_tenement_window(middle, _g + 8.45, 2.95, 0.95, JANA_FRAME, JANA_STONE,
			Head.LINTEL, JANA_GLASS, Bars.TEE)
	for side: float in [-1.0, 1.0]:
		var start := 0.12 if side < 0.0 else middle + 1.40
		var end := middle - 1.40 if side < 0.0 else width - 0.12
		kit_ledge(start, end, _g + 0.12, 0.58, JANA_STONE, 0.13)
		for offset: float in [2.27, 4.89]:
			kit_pilaster(middle + offset * side, _g + 1.02, _g + 13.06,
					JANA_FRONT.darkened(0.055), 0.69, 0.24)
		var plaque := middle + side * 1.83
		_kquad(plaque - 0.22, plaque + 0.22, _g + 1.54, _g + 2.02, 0.05, JANA_STONE.darkened(0.29))
	kit_shade(0.15, width - 0.15, _g + 13.05, 0.14, JANA_FRONT)
	kit_cornice(0.43, width - 0.43, _g + 13.44, JANA_FRONT, 0.28, 0.37)
	kit_pediment(middle, width * 0.5, _g + 13.72, 4.28, JANA_FRONT, JANA_FRONT,
			0.29, Color("#ded6c9"))
	_dial(_w(middle, 0.34), _g + 15.60, _b, 0.64, Color("#e4ddd0"), Color("#5e5649"))
	_flood = false
	_kbox(middle - 1.66, middle + 1.66, -0.08, 0.95, _g - 0.14, _g + 0.18, JANA_STONE)
	_kbox(middle - 1.50, middle + 1.50, -0.06, 0.58, _g + 0.18, _g + 0.39, JANA_STONE)
	var cross_at := _w(middle + 0.58, 2.70)
	var cross_ground: float = map.terrain_height(cross_at.x, cross_at.y)
	_lbox(middle + 0.58, 2.70, 0.43, 0.30, cross_ground - 0.15, cross_ground + 0.36, JANA_STONE)
	var wood := Color("#523d31")
	_lbox(middle + 0.58, 2.70, 0.10, 0.09, cross_ground + 0.32, cross_ground + 4.06, wood)
	_lbox(middle + 0.58, 2.71, 0.65, 0.105, cross_ground + 2.95, cross_ground + 3.13, wood)
	for ring in shoulders:
		width = kit_front(ring[0], ring[3])
		var bay := kit_rhythm(0.35, width - 0.35, [1])[0]
		kit_night("public_dark", 11.4)
		kit_flood(FLOOD_CREAM)
		kit_casements([bay], [_g + 4.85, _g + 8.38], 1.88, 0.63, JANA_FRAME, JANA_GLASS, Bars.CROSS, true)
		kit_gateway(bay, _g + 0.21, 2.72, 0.64, JANA_STONE, false)
		kit_ledge(0.07, width - 0.07, _g + 7.22, 0.24, JANA_STONE, 0.17)
		kit_ledge(0.07, width - 0.07, _g + 11.10, 0.25, JANA_FRONT, 0.23)
		kit_shade(0.12, width - 0.12, _g + 11.08, 0.11, JANA_FRONT)
		_flood = false


func _jana_bozego_courtyard(nave: PackedVector2Array, low: PackedVector2Array) -> void:
	for edge: int in [0, 2]:
		var a := nave[edge]
		var b := nave[edge + 1]
		var width := kit_front_out(a, b, _out(nave, a, b))
		kit_night("public_dark", 13.7)
		var bays := kit_rhythm(3.1, width - 1.7, [1, 1, 1])
		kit_casements(bays, [_g + 10.38], 2.13, 0.61, JANA_FRAME, JANA_GLASS, Bars.MULLION, true)
		kit_shade(0.10, width - 0.10, _g + 13.65, 0.16, JANA_WALL)
	var rear_width := kit_front(nave[2], nave[1])
	var rear_vent := _w(rear_width * 0.5, 0.05)
	_disc(Vector3(rear_vent.x, _g + 14.87, rear_vent.y), Vector3(_b.x, 0.0, _b.y), 0.40, 10, JANA_GLASS)
	for edge: int in [0, 1, 2]:
		var a := low[edge]
		var b := low[edge + 1]
		var width := kit_front_out(a, b, _out(low, a, b))
		kit_night("public_dark", 7.5)
		kit_panes(_spread(1.55, width - 1.55, 4 if edge == 1 else 3),
				[_g + 1.07, _g + 4.45], 0.95, 1.46, JANA_GLASS, 0.05, false)
		if edge == 1:
			kit_ledge(0.12, width - 0.12, _g + 0.2, 0.40, JANA_STONE)
		kit_shade(0.12, width - 0.12, _g + 7.40, 0.14, JANA_WALL)


func _jana_bozego_wing(ring: PackedVector2Array, eave: float, north: bool) -> void:
	var rhythm := [1.08, 0.93, 1.13, 1.0, 0.85] if north else [1.05, 1.04, 0.92, 1.0]
	var width := kit_front(ring[0], ring[3])
	kit_night("public_dark", eave)
	var bays := kit_rhythm(0.18, width - 0.18, rhythm)
	var sills := [_g + 1.23, _g + 4.60]
	kit_casements(bays, sills, 1.70, 0.56, JANA_WING_FRAME, JANA_GLASS, Bars.CROSS, true)
	kit_ledge(0.12, width - 0.12, _g + 0.19, 0.46, JANA_STONE, 0.1)
	kit_shade(0.10, width - 0.10, _g + eave - 0.08, 0.16, JANA_WING_WALL)
	var edge := 0 if north else 2
	width = kit_front_out(ring[edge], ring[edge + 1], _out(ring, ring[edge], ring[edge + 1]))
	kit_night("public_dark", eave)
	kit_casements(kit_rhythm(0.0, width, [1]), sills,
			1.67, 0.53, JANA_WING_FRAME, JANA_GLASS, Bars.CROSS, true)
	width = kit_front(ring[2], ring[1])
	kit_night("public_dark", eave)
	kit_panes(_spread(1.45, width - 1.45, rhythm.size() - 1), [_g + 1.38, _g + 4.6],
			0.95, 1.45, JANA_GLASS, 0.05, false)


func _find_benona() -> void:
	var church := _landmark("Kościół pw. św. Benona")
	if church.is_empty():
		return
	_add_site("benona", [church, _landmark("Klasztor Ojców Redemptorystów")])


func _build_benona(site: Dictionary) -> void:
	kit_front(BENONA_ORIGIN, BENONA_ORIGIN + BENONA_AXIS)
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var nave := _rect(8.07, 0.47, 8.31, 6.04)
	kit_flood(FLOOD_CREAM)
	_wall(nave[3], nave[0], _g - 0.9, _g + 13.9, -_a, BENONA_WALL)
	_flood = false
	_prism(nave, _g - 0.9, _g + 13.9, BENONA_WALL, Color.TRANSPARENT)
	_gable(0.37, 16.38, 0.47, 6.04, _g + 13.9, 6.2, BENONA_WALL, BENONA_TILE)
	# The curved shoulders of the street gable narrow to a short upright attic and peak.
	kit_flood(FLOOD_CREAM)
	_frustum(_rect(0.23, 0.47, 0.56, 6.1), _g + 13.9,
			_rect(0.23, 0.47, 0.56, 4.03), _g + 16.2, BENONA_WALL)
	_frustum(_rect(0.23, 0.47, 0.56, 4.03), _g + 16.2,
			_rect(0.23, 0.47, 0.56, 3.62), _g + 17.65, BENONA_WALL)
	_gable(-0.33, 0.79, 0.47, 3.62, _g + 17.65, 2.55, BENONA_WALL, BENONA_COPPER, false)
	var chapel := _rect(7.94, 10.91, 4.19, 4.69)
	_wall(chapel[3], chapel[0], _g - 0.9, _g + 12.3, -_a, BENONA_WALL)
	_flood = false
	_prism(chapel, _g - 0.9, _g + 12.3, BENONA_WALL, Color.TRANSPARENT)
	# Carry the chapel ridge into the nave slope. Only the free south end shows a hip.
	_frustum(_rect(7.94, 9.34, 4.25, 6.32), _g + 12.3,
			_rect(7.94, 6.90, 0.12, 3.88), _g + 17.0, BENONA_TILE, BENONA_TILE)
	var sacristy := _rect(18.22, -5.52, 3.65, 2.89)
	_prism(sacristy, _g - 0.9, _g + 7.4, BENONA_WALL, Color.TRANSPARENT)
	_hip(18.22, -5.52, 3.65, 2.89, _g + 7.4, 2.4, BENONA_TILE.darkened(0.18))
	_benona_apse()
	_benona_lantern()
	_benona_front(nave)
	_benona_returns(nave, chapel, sacristy)
	_collide(site["zone"][0])
	if site["zone"].size() > 1:
		var ring: PackedVector2Array = site["zone"][1]
		_g = _ground_under(ring)
		_benona_house()
		_collide(ring)


## Short gable over the presbytery, followed by a fan over the rounded east wall.
func _benona_apse() -> void:
	var plan := _lpoly([[16.1, -2.6], [20.5, -2.6], [22.4, -2.13], [23.45, -1.0],
		[23.95, 0.95], [23.52, 2.65], [22.43, 3.86], [20.5, 4.8], [16.1, 4.8]])
	_prism(plan, _g - 0.9, _g + 11.5, BENONA_WALL, Color.TRANSPARENT)
	_gable(16.1, 20.5, 1.1, 3.7, _g + 11.5, 5.3, BENONA_WALL, BENONA_TILE, false)
	var ridge := _w(20.5, 1.1)
	var apex := Vector3(ridge.x, _g + 16.8, ridge.y)
	for i in range(1, plan.size() - 2):
		var a := Vector3(plan[i].x, _g + 11.5, plan[i].y)
		var b := Vector3(plan[i + 1].x, _g + 11.5, plan[i + 1].y)
		var normal := (apex - a).cross(b - a).normalized()
		var uv := Vector2(-1, -1)
		_tri(a, b, apex, normal, BENONA_TILE, uv, uv, uv, -1.0)
	for edge: int in [3, 5]:
		var a := plan[edge]
		var b := plan[edge + 1]
		var width := kit_front_out(a, b, _out(plan, a, b))
		kit_night("public_dark", 11.5)
		kit_tenement_window(width * 0.5, _g + 7.65, 1.32, 0.43, BENONA_FRAME, BENONA_STONE,
				Head.ARCH, BENONA_GLASS, Bars.MULLION)
	var a := plan[4]
	var b := plan[5]
	var out := _out(plan, a, b)
	_arch_panel(a.lerp(b, 0.57), (b - a).normalized(), out, _g + 2.4, _g + 3.43,
			0.35, BENONA_WALL.darkened(0.29), 0.06, M_STONE)
	kit_front(BENONA_ORIGIN, BENONA_ORIGIN + BENONA_AXIS)


## A faceted copper belfry with a narrow opening between four solid corner posts.
func _benona_lantern() -> void:
	var c := _w(3.39, 0.47)
	var base := _circle(c, 1.72, 8)
	var neck := _circle(c, 0.94, 8)
	_prism(base, _g + 18.8, _g + 23.4, BENONA_COPPER.darkened(0.2), Color.TRANSPARENT)
	_frustum(base, _g + 23.4, neck, _g + 24.65, BENONA_COPPER, BENONA_COPPER)
	for du: float in [-0.49, 0.49]:
		for dv: float in [-0.49, 0.49]:
			_prism(_rect(3.39 + du, 0.47 + dv, 0.20, 0.20), _g + 24.6, _g + 27.2,
					BENONA_COPPER.darkened(0.14), Color.TRANSPARENT)
	_frustum(_circle(c, 1.30, 8), _g + 27.2, _circle(c, 1.08, 8), _g + 28.05, BENONA_COPPER)
	_pyramid(_circle(c, 1.08, 8), _g + 28.05, _g + 29.62, BENONA_COPPER)
	var iron := Color("#4c5549")
	_lbox(3.39, 0.47, 0.058, 0.058, _g + 29.4, _g + 30.6, iron)
	_lbox(3.39, 0.47, 0.046, 0.37, _g + 30.13, _g + 30.25, iron)


## Two paired Tuscan pilasters frame the one axis on Piesza.
func _benona_front(nave: PackedVector2Array) -> void:
	var width := kit_front(nave[0], nave[3])
	kit_night("public_dark", 20.1)
	kit_flood(FLOOD_CREAM)
	var middle := kit_rhythm(0.0, width, [-0.7, 1.4, -0.7])[0]
	kit_gateway(middle, _g + 0.37, 3.10, 0.88, BENONA_STONE, false)
	kit_pediment(middle, 1.59, _g + 3.90, 0.92, BENONA_WALL, BENONA_STONE, 0.24)
	kit_tenement_window(middle, _g + 7.15, 2.31, 0.71, BENONA_FRAME, BENONA_STONE,
			Head.ARCH, BENONA_GLASS, Bars.TEE)
	for side: float in [-1.0, 1.0]:
		var inner := middle + 3.68 * side
		_kbox(inner - 0.28, inner + 0.28, -0.03, 0.13, _g + 1.12, _g + 13.34, BENONA_WALL.darkened(0.09))
		kit_pilaster(middle + 5.04 * side, _g + 1.12, _g + 13.34, BENONA_WALL.darkened(0.09), 0.57, 0.19)
		var start := 0.14 if side < 0.0 else middle + 1.27
		var end := middle - 1.27 if side < 0.0 else width - 0.14
		kit_ledge(start, end, _g + 0.18, 0.73, BENONA_STONE, 0.13)
	kit_shade(0.10, width - 0.10, _g + 13.23, 0.14, BENONA_WALL)
	kit_ledge(0.10, width - 0.10, _g + 13.43, 0.45, BENONA_WALL, 0.33)
	kit_face(0.095)
	kit_tenement_window(middle, _g + 14.86, 1.54, 0.46, BENONA_FRAME, BENONA_STONE,
			Head.ARCH, BENONA_GLASS, Bars.MULLION)
	kit_ledge(middle - 3.52, middle + 3.52, _g + 17.52, 0.16, BENONA_WALL, 0.13)
	var emblem := _w(middle, 0.19)
	_disc(Vector3(emblem.x, _g + 18.63, emblem.y), Vector3(_b.x, 0.0, _b.y), 0.38, 12, BENONA_STONE)
	var relief := BENONA_STONE.darkened(0.22)
	_kquad(middle - 0.045, middle + 0.045, _g + 18.42, _g + 18.87, 0.223, relief)
	_kquad(middle - 0.17, middle + 0.17, _g + 18.66, _g + 18.74, 0.250, relief)
	_flood = false
	_kbox(middle - 1.29, middle + 1.29, -0.04, 0.69, _g - 0.14, _g + 0.17, BENONA_STONE)
	_kbox(middle - 1.16, middle + 1.16, -0.03, 0.39, _g + 0.17, _g + 0.36, BENONA_STONE)


func _benona_returns(nave: PackedVector2Array, chapel: PackedVector2Array, sacristy: PackedVector2Array) -> void:
	var width := kit_front(nave[1], nave[0])
	kit_night("public_dark", 13.9)
	var bays := kit_rhythm(1.05, width - 0.75, [1, 1, 1])
	kit_casements(bays, [_g + 8.09], 2.08, 0.66, BENONA_FRAME, BENONA_GLASS, Bars.CROSS, true)
	kit_casement(bays[2], _g + 2.0, 1.44, 0.49, BENONA_FRAME, BENONA_GLASS, Bars.MULLION)
	kit_shade(0.12, width - 0.12, _g + 13.81, 0.15, BENONA_WALL)
	width = kit_front(nave[3], nave[2])
	kit_night("public_dark", 13.9)
	kit_casements(kit_rhythm(12.76, width - 0.18, [1]), [_g + 8.09], 2.08, 0.63,
			BENONA_FRAME, BENONA_GLASS, Bars.CROSS, true)
	kit_shade(0.12, width - 0.12, _g + 13.81, 0.15, BENONA_WALL)
	for edge: int in [1, 2, 3]:
		var a := chapel[edge]
		var b := chapel[(edge + 1) % chapel.size()]
		width = kit_front_out(a, b, _out(chapel, a, b))
		kit_night("public_dark", 12.3)
		if edge == 3:
			kit_flood(FLOOD_CREAM)
		var rhythm := [-1] if edge == 2 else [1]
		kit_casements(kit_rhythm(0.40, width - 0.40, rhythm), [_g + 2.12, _g + 6.45],
				1.75, 0.59, BENONA_FRAME, BENONA_GLASS, Bars.MULLION, true)
		kit_ledge(0.14, width - 0.14, _g + 12.00, 0.24, BENONA_WALL, 0.14)
		kit_shade(0.14, width - 0.14, _g + 11.95, 0.15, BENONA_WALL)
		_flood = false
	width = kit_front(sacristy[2], sacristy[1])
	kit_night("public_dark", 7.4)
	var bay := kit_rhythm(0.0, width, [1])[0]
	kit_tenement_window(bay, _g + 2.63, 1.64, 0.55, BENONA_FRAME, BENONA_STONE,
			Head.ARCH, BENONA_GLASS, Bars.MULLION)
	kit_shade(0.12, width - 0.12, _g + 7.33, 0.14, BENONA_WALL)


func _benona_house() -> void:
	kit_front(BENONA_ORIGIN, BENONA_ORIGIN + BENONA_AXIS)
	var house := _rect(15.45, -23.03, 5.05, 9.17)
	_prism(house, _g - 0.9, _g + 10.4, BENONA_HOUSE_WALL, Color.TRANSPARENT)
	_hip(15.45, -23.03, 5.05, 9.17, _g + 10.4, 3.0, BENONA_HOUSE_ROOF)
	var sash := Color("#eee6d4")
	for at: float in [-25.0, -21.7]:
		kit_chimney(15.39, at, _g + 13.18, 1.08, BENONA_HOUSE_WALL, 0.73)
	# Small metal dormers have flush sash instead of projecting stone surrounds.
	var dormers := [[_w(11.58, -26.25), -_a], [_w(11.58, -21.35), -_a], [_w(15.45, -15.12), _b]]
	for dormer: Array in dormers:
		var at: Vector2 = dormer[0]
		var out: Vector2 = dormer[1]
		var across := Vector2(out.y, -out.x) * 0.6
		kit_front(at - across, at + across)
		kit_night("public_dark", 13.4)
		_prism(_rect(0.6, -0.67, 0.55, 0.68), _g + 10.65, _g + 12.19, BENONA_HOUSE_ROOF, Color.TRANSPARENT)
		_hip(0.6, -0.67, 0.62, 0.76, _g + 12.19, 0.44, BENONA_HOUSE_ROOF)
		kit_face(0.01)
		kit_casement(0.6, _g + 11.20, 0.79, 0.35, sash, BENONA_GLASS, Bars.NONE, false)
	var sills := [_g + 1.12, _g + 4.60, _g + 7.19]
	for edge in house.size():
		var a := house[edge]
		var b := house[(edge + 1) % house.size()]
		var width := kit_front_out(a, b, _out(house, a, b))
		kit_night("public_dark", 10.4)
		if edge in [2, 3]:
			var rhythm := [1.0, 1.1, 1.1, 1.0] if edge == 3 else [1, 1]
			kit_casements(kit_rhythm(0.6, width - 0.6, rhythm), sills,
					1.52, 0.52, sash, BENONA_GLASS, Bars.CROSS if edge == 3 else Bars.MULLION, edge == 3)
			kit_ledge(0.12, width - 0.12, _g + 0.20, 0.47, BENONA_STONE, 0.10)
			kit_shade(0.12, width - 0.12, _g + 10.34, 0.15, BENONA_HOUSE_WALL)
		else:
			kit_panes(_spread(1.24, width - 1.24, 4 if edge == 1 else 2),
					sills, 0.91, 1.52, BENONA_GLASS, 0.05, false)


# --- Bonifraterska 10 at Sapieżyńska (N14) ---

func _find_bonifraterska_10() -> void:
	var outline := _tallest_at(Vector2(-1521.0, -2044.0))
	if outline.is_empty():
		return
	# The OSM mean and the LoD2 bounds centre both fall outside this concave footprint.
	_add_site("bonifraterska_10", [outline, _square(_centre(outline), 0.6),
			_square(Vector2(-1509.7, -2037.55), 0.85)])
	sites[-1]["quiet"] = true


func _build_bonifraterska_10(site: Dictionary) -> void:
	var ring := kit_ccw(site["zone"][0])
	_g = _ground_under(ring)
	_mode = M_STONE
	var deck := _g + 13.9
	_prism(ring, _g - 1.0, deck, Color("#d4cbb6"), Color("#636a76"))
	var coping := Color("#bdb6a6")
	var inner := _ring_out(ring, -0.34)
	_parapet(ring, deck, 0.4, coping)
	_parapet(inner, deck, 0.4, coping.darkened(0.18))
	_strip(inner, ring, deck + 0.4, coping)
	kit_front(Vector2(-1515.1, -2027.4), Vector2(-1524.7, -2049.2))
	_lbox(0.0, 0.0, 1.12, 1.23, deck, deck + 1.3, Color("#b7ad95"))
	for u: float in [4.0, 9.8, 15.3, 20.5]:
		_lbox(u, 0.0, 0.39, 0.94, deck, deck + 0.62, Color("#8e8e87"))
	kit_front(Vector2(-1510.7, -2028.5), Vector2(-1491.9, -2037.5))
	for u: float in [1.8, 7.6, 14.7]:
		_lbox(u, 0.0, 0.39, 1.02, deck, deck + 0.55, Color("#8e8e87"))
	_face_bonifraterska_10(ring)
	_collide(ring)


# --- Bonifraterska 10B and 16, the two 1968 corner blocks (N14) ---

const BONIF10B_WALL := Color("#d6cebc")
const BONIF16_WALL := Color("#b3a194")
const BONIF10B_BASE := Color("#625f5d")
const BONIF16_BASE := Color("#766d61")


func _find_bonifraterska_east() -> void:
	_bonifraterska_corner_site("bonifraterska_10b", Vector2(-1575, -2122), Vector2(-1563.20, -2136.75))
	_bonifraterska_corner_site("bonifraterska_16", Vector2(-1604, -2197), Vector2(-1590.90, -2193.05))


func _bonifraterska_corner_site(key: String, at: Vector2, lod2_centre: Vector2) -> void:
	var outline := _tallest_at(at)
	if outline.is_empty():
		return
	# Both bounds centres land just outside their L-shaped bodies.
	_add_site(key, [outline, _square(_centre(outline), 0.55), _square(lod2_centre, 0.65)])
	sites[-1]["quiet"] = true


func _build_bonifraterska_east(site: Dictionary) -> void:
	var ring := kit_ccw(_simplify(site["zone"][0], 0.44))
	var north: bool = site["key"] == "bonifraterska_16"
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var top := 16.4 if north else 16.3
	var wall := BONIF16_WALL if north else BONIF10B_WALL
	var base := BONIF16_BASE if north else BONIF10B_BASE
	_prism(ring, _g - 0.85, _g + 2.95, base, Color.TRANSPARENT)
	_prism(ring, _g + 2.95, _g + top, wall, Color("#666c76"))
	_parapet(ring, _g + top, 0.28, Color("#aaa597"))
	var roof_runs := [
		[Vector2(-1612.0, -2189.5), Vector2(-1588.0, -2203.0), 4],
		[Vector2(-1581.0, -2196.0), Vector2(-1576.0, -2186.0), 3],
	] if north else [
		[Vector2(-1574.0, -2119.5), Vector2(-1551.5, -2132.0), 3],
		[Vector2(-1556.2, -2137.3), Vector2(-1560.0, -2151.6), 3],
	]
	for run: Array in roof_runs:
		var span := kit_front(run[0], run[1])
		var vents := _spread(0.0, span, run[2])
		for i in vents.size():
			var long := i % 2 == 1
			var half_width := 0.91 if long else 0.48
			_lbox(vents[i], 0.0, half_width, 0.42, _g + top, _g + top + 0.57, Color("#818078"),
					M_STONE, Color("#565961"))
	_face_bonifraterska_east(ring, north, wall, base)
	_collide(site["zone"][0])


# --- Konwiktorska 7 and 9, Association of the Blind (N14) ---

const KONW7_WALL := Color("#e3ded3")
const KONW7_BASE := Color("#8c8a84")
const KONW7_TILE := Color("#a35b4a")
const KONW9_WALL := Color("#b8b5a9")
const KONW9_BASE := Color("#686b66")
const KONW9_DECK := Color("#656b73")


func _find_konwiktorska_association() -> void:
	var seven := _landmark("Polski Związek Niewidomych")
	if not seven.is_empty():
		_add_site("konwiktorska_7", [seven])
		sites[-1]["quiet"] = true
	var nine := _tallest_at(Vector2(-1474.0, -2253.0))
	if not nine.is_empty():
		_add_site("konwiktorska_9", [nine])
		sites[-1]["quiet"] = true


func _build_konwiktorska_7(site: Dictionary) -> void:
	var ring := kit_ccw(_simplify(site["zone"][0], 0.44))
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var eave := _g + 11.5
	_prism(ring, _g - 0.8, _g + 0.9, KONW7_BASE, Color.TRANSPARENT)
	_prism(ring, _g + 0.9, eave, KONW7_WALL, KONW7_TILE.darkened(0.16))
	var width := kit_front(Vector2(-1575.5, -2216.9), Vector2(-1521.5, -2247.4))
	_hip(width * 0.5, 6.87, width * 0.5, 6.87, eave, 4.4, KONW7_TILE)
	for u: float in [7.4, 14.9, 22.2, 30.0, 39.0, 48.0, 54.0]:
		_lbox(u, 6.57, 0.46, 0.43, eave + 3.02, eave + 5.12, Color("#ccc4ae"),
				M_STONE, Color("#767267"))
	_face_konwiktorska_7(ring)
	_collide(site["zone"][0])


func _build_konwiktorska_9(site: Dictionary) -> void:
	var ring := kit_ccw(_simplify(site["zone"][0], 0.44))
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	_prism(ring, _g - 0.8, _g + 0.65, KONW9_BASE, Color.TRANSPARENT)
	_prism(ring, _g + 0.65, _g + 11.2, KONW9_WALL, KONW9_DECK)
	var width := kit_front(Vector2(-1505.9, -2244.1), Vector2(-1458.8, -2270.8))
	var middle := 8.66
	var ridge := _g + 11.73
	var valley := _g + 11.35
	for side: float in [-1.0, 1.0]:
		var outer := middle + side * 8.6
		var a := _w(0.5, outer)
		var b := _w(width - 0.22, outer)
		var c := _w(width - 0.22, middle)
		var d := _w(0.5, middle)
		_quad(Vector3(a.x, ridge, a.y), Vector3(b.x, ridge, b.y), Vector3(c.x, valley, c.y),
				Vector3(d.x, valley, d.y), Vector3.UP, KONW9_DECK)
	_parapet(ring, _g + 11.2, 0.64, KONW9_WALL)
	_lbox(43.6, 9.3, 3.22, 2.35, _g + 11.27, _g + 14.0, KONW9_WALL,
			M_STONE, KONW9_DECK.darkened(0.06))
	for u: float in [8.4, 20.6, 28.0, 35.1, 48.0]:
		_lbox(u, 10.6, 0.43, 0.43, _g + 11.32, _g + 12.15, KONW9_BASE)
	_face_konwiktorska_9(ring)
	_collide(site["zone"][0])

# Street fronts at Bonifraterska 10 and the two 1968 corner blocks.

func _face_bonifraterska_10(ring: PackedVector2Array) -> void:
	var wall := Color("#d4cbb6")
	var base := Color("#8a8170")
	var frame := Color("#f1eee6")
	var glass := Color("#52575e")
	var fronts := {
		0: [0.8, 1.0, 1.0, 1.0],
		1: [1.0, 1.0, 1.0, 1.0, 0.8],
		2: [-1.2, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0],
		3: [1.0, 1.0, 1.0],
		5: [1.0, 0.8],
	}
	var rows := [_g + 1.46, _g + 4.60, _g + 7.79]
	for i in 7:
		var a := ring[i]
		var b := ring[i + 1]
		var span := kit_front_out(a, b, _out(ring, a, b))
		kit_night("flats_warm", 14.3)
		kit_flat(6.0)
		_kquad(0.10, span - 0.10, _g - 0.28, _g + 0.84, 0.026, base)
		kit_shade(0.12, span - 0.12, _g + 10.54, 0.22, wall)
		var columns: Array = kit_rhythm(0.45, span - 0.45, fronts[i]) if fronts.has(i) else _spread(0.55, span - 0.55, 7 if i == 4 else 3)
		if i == 4 or i == 6:
			var stair := float(columns.pop_at(2 if i == 4 else 1))
			kit_face(0.041)
			kit_stair_strip(stair, _g + 2.7, _g + 12.72, 0.47, frame, glass, 3.12)
			kit_face(0.0)
			kit_lobby(stair - 0.53, stair + 0.53, 2.53, Color("#947b58"))
			kit_panes(columns, rows + [_g + 11.12], 1.24, 1.44, glass)
			continue
		var skip: Array[Vector2i] = []
		if i == 2:
			var hinge := span * 0.070
			kit_face(0.041)
			kit_stair_strip(hinge, _g + 3.3, _g + 12.9, 0.42, base, glass, 3.14)
			kit_face(0.0)
			kit_lobby(hinge - 0.67, hinge + 0.67, 2.63, Color("#a58e6a"))
		if i == 1:
			skip.append(Vector2i(0, 0))
			kit_face(0.027)
			kit_shopfront(columns[0], _g + 0.16, _g + 2.44, 1.13, base.darkened(0.2), glass, base)
			kit_face(0.0)
		kit_casements(columns, rows, 1.63, 0.68, frame, glass, Bars.TEE, false, Color.TRANSPARENT, skip)
		kit_casements(columns, [_g + 11.05], 1.36, 0.64, frame, glass, Bars.MULLION, false)


func _face_bonifraterska_east(ring: PackedVector2Array, north: bool, wall: Color, base: Color) -> void:
	var frame := Color("#f3efe6")
	var glass := Color("#4e555f")
	var rail := Color("#d4cbbd")
	var fronts := {
		3: [1, 1.15, 1, 1],
		4: [1, 1, 1.15, 1],
		7: [0.9, 1, 0.85],
		8: [1.1],
		10: [1, 1.15, 1, 1, -0.8, 1, 1],
		11: [1, 1],
	} if north else {
		0: [1, 1],
		1: [1, 1],
		2: [1, 1, 1, 1.15, 1, 1, 1, 0.85],
		3: [0.8, -0.95, 1.2],
		5: [1, 1, -0.8, 1, 1],
		6: [1, 1, 1],
		7: [1, 1, 1, 1, 1],
	}
	var rows := [_g + 3.70, _g + 6.77, _g + 9.86, _g + 12.94]
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var span := kit_front_out(a, b, _out(ring, a, b))
		if span < 3.6:
			continue
		kit_night("flats_warm", 16.5)
		kit_flat(6.2)
		kit_shade(0.16, span - 0.16, _g + 3.12, 0.22, wall)
		var columns: Array = kit_rhythm(0.4, span - 0.4, fronts[i]) if fronts.has(i) else _spread(0.6, span - 0.6, maxi(1, roundi(span / 4.0)))
		var outer_stair := i == (10 if north else 3)
		var inner_stair := i == 5
		var stair := span * (0.653 if north and outer_stair else 0.445)
		if outer_stair or inner_stair:
			if north and inner_stair:
				stair = float(columns.pop_at(2))
			if outer_stair:
				if north:
					_kquad(stair - 0.72, stair + 0.72, _g + 3.17, _g + 15.65, 0.027, Color("#d1c6b7"))
					for seam: float in [6.56, 9.65, 12.73]:
						kit_shade(0.15, stair - 0.77, _g + seam, 0.09, wall)
						kit_shade(stair + 0.77, span - 0.15, _g + seam, 0.09, wall)
				else:
					_kquad(0.12, span - 0.12, _g + 3.17, _g + 15.96, 0.027, base.darkened(0.11))
			kit_face(0.035)
			kit_stair_strip(stair, _g + 3.33, _g + 15.47, 0.38, frame, glass, 3.04)
			kit_face(0.0)
			if inner_stair:
				kit_lobby(stair - 0.66, stair + 0.66, 2.56, Color("#9c825d"))
		var balcony_slots: Array = []
		if north and i in [4, 6]:
			balcony_slots = [0, columns.size() - 1]
		if not north and i in [3, 5]:
			balcony_slots = [0, columns.size() - 1]
		for index in columns.size():
			var u := float(columns[index])
			if index in balcony_slots:
				for y: float in rows:
					kit_casement(u, y - 0.31, 2.24, 0.71, frame, glass, Bars.MULLION, false)
					kit_face(0.025)
					kit_balcony_run(u - 1.09, u + 1.09, y - 0.32, Rail.SOLID, rail, base.lightened(0.17), 0.91)
					kit_face(0.0)
			elif fronts.has(i):
				kit_casements([u], rows, 1.6, 0.74, frame, glass, Bars.MULLION, false)
			else:
				kit_panes([u], rows, 1.45, 1.54, glass)
		if not north and i == 2:
			kit_shopfront(span * 0.23, _g + 0.08, _g + 2.2, 2.4, frame.darkened(0.3), glass, Color("#7c514b"))
			kit_shopfront(span * 0.46, _g + 0.08, _g + 2.2, 2.48, base.lightened(0.2), glass, Color("#657457"))
			kit_lobby(span * 0.76 - 0.77, span * 0.76 + 0.77, 2.72, Color("#9d8059"))
		elif north and i == 10:
			kit_shopfront(span * 0.83, _g + 0.12, _g + 2.13, 2.6, base.darkened(0.25), glass, Color("#943f39"))
		else:
			var ground: Array = []
			for u: float in columns:
				if not inner_stair or absf(u - stair) > 2.0:
					ground.append(u)
			kit_panes(ground, [_g + 0.75], 1.16, 1.13, glass)


func _face_konwiktorska_7(ring: PackedVector2Array) -> void:
	var frame := Color("#fffaf0")
	var glass := Color("#696766")
	var trim := Color("#bab1a2")
	var street := [0.9, 1, 1, 1, 1, 1, 1, 1, 1.1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0.9]
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var span := kit_front_out(a, b, _out(ring, a, b))
		kit_night("flats_warm", 11.5)
		kit_flat(6.3)
		kit_shade(0.10, span - 0.10, _g + 11.5, 0.23, KONW7_WALL)
		if i == 3:
			var columns := kit_rhythm(0.70, span - 0.70, street)
			var entry := columns[8]
			for u: float in columns:
				if u != entry:
					kit_casement(u, _g + 1.36, 1.86, 0.60, frame, glass, Bars.TEE)
				kit_tenement_window(u, _g + 4.86, 1.85, 0.58, frame, trim, Head.HOOD, glass)
				kit_casement(u, _g + 8.51, 1.70, 0.57, frame, glass, Bars.TEE)
			for y: float in [1.21, 2.18, 3.2, 4.0]:
				kit_shade(0.24, entry - 1.62, _g + y, 0.042, KONW7_WALL)
				kit_shade(entry + 1.62, span - 0.24, _g + y, 0.042, KONW7_WALL)
			kit_lobby(entry - 0.98, entry + 0.98, 2.76, Color("#947655"))
			kit_canopy(entry, _g + 3.21, 1.53, 1.4, trim, KONW7_WALL)
			_hip(entry, 0.60, 1.55, 0.81, _g + 3.39, 0.77, KONW7_TILE)
			continue
		if i == 1:
			kit_panes(_spread(0.8, span - 0.8, 18), [_g + 1.4, _g + 4.91, _g + 8.50], 1.24, 1.78, glass)
			continue
		var end := [1, 1.15, 1] if i == 2 else ([1, 1] if i == 0 else [1])
		kit_casements(kit_rhythm(0.36, span - 0.36, end), [_g + 1.42, _g + 4.91, _g + 8.50],
				1.75, 0.58, frame, glass, Bars.MULLION, false)


func _face_konwiktorska_9(ring: PackedVector2Array) -> void:
	var frame := Color("#e4e2d7")
	var glass := Color("#535a5c")
	var rows := [_g + 1.47, _g + 4.66, _g + 7.88]
	for i in range(1, ring.size()):
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var span := kit_front_out(a, b, _out(ring, a, b))
		kit_night("flats_warm", 11.8)
		kit_flat(5.6)
		kit_shade(0.12, span - 0.12, _g + 10.77, 0.24, KONW9_WALL)
		if i == 1 or i == 3:
			var counts := [7, 8, 7, 8] if i == 1 else [8, 8, 8, 8]
			var centres := kit_rhythm(0.88, span - 0.88, counts)
			var unit := (span - 1.76) / (30.0 if i == 1 else 32.0)
			for group in counts.size():
				var centre := centres[group]
				var half_width := (float(counts[group]) * unit - 0.34) * 0.5
				for y: float in rows:
					var low := centre - half_width
					var high := centre + half_width
					if i == 1 and group == 0 and y == rows[0]:
						low += 4.0
					kit_ribbon(low, high, y, 1.93, unit, frame, glass)
				if i == 3:
					kit_face(0.088)
					kit_lesenes(centre - half_width, centre + half_width, _g + 0.78, _g + 10.65,
							counts[group] + 1, KONW9_WALL.lightened(0.17), 0.25)
					kit_face(0.0)
			if i == 1:
				var entry := centres[0] - 3.45
				kit_lobby(entry - 1.17, entry + 1.17, 2.88, Color("#99815e"))
				kit_face(0.025)
				kit_canopy(entry + 0.58, _g + 4.02, 3.83, 1.65, KONW9_BASE, KONW9_WALL)
				kit_face(0.0)
		else:
			kit_casements(kit_rhythm(1.05, span - 1.05, [1, 1, 1, 1]), rows, 1.88, 0.63,
					frame, glass, Bars.MULLION, false)
