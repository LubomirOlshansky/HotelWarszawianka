extends "res://scripts/landmarks/shared.gd"
## Holy Cross, Krakowskie Przedmieście 3. The mapped south tower corner starts the front.
## u runs north along the street, v points into it. See docs/landmarks/specs/sw_krzyz.md.
const KRZYZ := Vector2(-456.0, -510.1)
const KRZYZ_AXIS := Vector2(-0.28, -0.96)
const KRZYZ_MID := 19.9
const KRZYZ_WALL := PAL_WHITE_STONE
const KRZYZ_TRIM := PAL_CREAM_STONE
const KRZYZ_COPPER := PAL_PATINA_COPPER
var _krzyz_dark := PAL_PATINA_COPPER.darkened(0.14)


## An 8-point chamfered-square ring in local (u, v) centred on (cu, cv), aligned with the church's
## cardinal axes: matches the square-with-chamfered-corners plan of Holy Cross's baroque helms.
func _krzyz_chamfer(cu: float, cv: float, r: float, cut: float) -> PackedVector2Array:
	var c := r * cut
	return PackedVector2Array([
		_w(cu - r + c, cv - r), _w(cu + r - c, cv - r),
		_w(cu + r, cv - r + c), _w(cu + r, cv + r - c),
		_w(cu + r - c, cv + r), _w(cu - r + c, cv + r),
		_w(cu - r, cv + r - c), _w(cu - r, cv - r + c),
	])


## Keep the surveyed twin helmets. The square lantern flares under the ogee and the
## smaller upper bell carries a tapered needle, gilded ball and cross.
func _krzyz_helm(cu: float, cv: float, g: float) -> void:
	_mode = M_STONE
	# 1. Wide square-chamfered copper skirt covering the tower roof (33.4..35.8)
	_frustum(_krzyz_chamfer(cu, cv, 4.25, 0.12), g + 33.4, _krzyz_chamfer(cu, cv, 3.35, 0.18), g + 34.6, KRZYZ_COPPER)
	_frustum(_krzyz_chamfer(cu, cv, 3.35, 0.18), g + 34.6, _krzyz_chamfer(cu, cv, 2.8, 0.22), g + 35.8, KRZYZ_COPPER.lightened(0.03), _krzyz_dark)
	# Four corner urn finials on the tower roof corners
	for qu: float in [-1.0, 1.0]:
		for qv: float in [-1.0, 1.0]:
			_pinnacle(cu + qu * 3.7, cv + qv * 3.7, 0.65, g + 33.4, 1.9, KRZYZ_COPPER)
	var lan := _krzyz_chamfer(cu, cv, 2.65, 0.22)
	_prism(lan, g + 35.8, g + 41.4, _krzyz_dark, Color.TRANSPARENT, M_STONE)
	# 3. Overhanging baroque bell cornice (41.4..42.35)
	_frustum(_krzyz_chamfer(cu, cv, 2.75, 0.22), g + 41.4, _krzyz_chamfer(cu, cv, 3.4, 0.24), g + 41.95, _krzyz_dark)
	_prism(_krzyz_chamfer(cu, cv, 3.4, 0.24), g + 41.95, g + 42.35, KRZYZ_COPPER.lightened(0.06), KRZYZ_COPPER, M_STONE, M_STONE)
	# 4. Fat bulbous ogee bell cupola (42.35..48.0, swells to 6.9 m wide!)
	var bell := [[3.15, 42.35], [3.46, 43.45], [3.26, 44.85], [2.58, 46.2], [1.68, 47.2], [1.22, 48.0]]
	for k in bell.size() - 1:
		var r0: float = bell[k][0]
		var y0: float = bell[k][1]
		var r1: float = bell[k + 1][0]
		var y1: float = bell[k + 1][1]
		var col := KRZYZ_COPPER.lightened(0.02 * k)
		_frustum(_krzyz_chamfer(cu, cv, r0, 0.34), g + y0, _krzyz_chamfer(cu, cv, r1, 0.34), g + y1, col)
	# 5. Upper neck collar + smaller baroque bell bulb (48.0..51.8)
	_prism(_krzyz_chamfer(cu, cv, 1.3, 0.36), g + 48.0, g + 48.9, _krzyz_dark, Color.TRANSPARENT, M_STONE)
	_prism(_krzyz_chamfer(cu, cv, 1.55, 0.36), g + 48.9, g + 49.2, KRZYZ_COPPER.lightened(0.06), KRZYZ_COPPER, M_STONE, M_STONE)
	var top_bell := [[1.45, 49.2], [1.82, 50.0], [1.32, 50.9], [0.48, 51.8]]
	for k in top_bell.size() - 1:
		var r0: float = top_bell[k][0]
		var y0: float = top_bell[k][1]
		var r1: float = top_bell[k + 1][0]
		var y1: float = top_bell[k + 1][1]
		_frustum(_krzyz_chamfer(cu, cv, r0, 0.38), g + y0, _krzyz_chamfer(cu, cv, r1, 0.38), g + y1, KRZYZ_COPPER.lightened(0.06))
	# 6. Tapered green copper finial spire + gilt ball + tall gilt cross (51.8..57.8)
	_frustum(_krzyz_chamfer(cu, cv, 0.45, 0.38), g + 51.8, _krzyz_chamfer(cu, cv, 0.14, 0.38), g + 54.5, KRZYZ_COPPER.lightened(0.08), KRZYZ_COPPER)
	var c_w := _w(cu, cv)
	_frustum(_circle(c_w, 0.2, 8), g + 54.5, _circle(c_w, 0.44, 8), g + 54.9, PAL_GOLD)
	_frustum(_circle(c_w, 0.44, 8), g + 54.9, _circle(c_w, 0.18, 8), g + 55.3, PAL_GOLD, PAL_GOLD)
	_lbox(cu, cv, 0.13, 0.13, g + 55.3, g + 57.8, PAL_GOLD, M_STONE, PAL_GOLD)
	_lbox(cu, cv, 0.85, 0.16, g + 56.45, g + 56.78, PAL_GOLD, M_STONE, PAL_GOLD)


## The crossing is a single point shared by four roof runs. Each aisle flattens
## below the choir eave and stops at the back of its tower.
func _krzyz_roof(g: float) -> void:
	var m := KRZYZ_MID
	var high := g + 29.0
	var e := g + 23.2
	var low := g + 20.4
	var copper := KRZYZ_COPPER.lightened(0.22)
	var crossing := Vector3(m, high, -34.75)
	var west := Vector3(m, high, -56.55)
	## The little rectangular hoods follow the slope, well below the ridge.
	for vent: Vector2 in [Vector2(3.1, -13.1), Vector2(3.1, -22.7), Vector2(-5.9, -11.6),
			Vector2(-5.9, -21.2), Vector2(5.8, -48.2), Vector2(-4.1, -46.5)]:
		var y := high - absf(vent.x) * 5.8 / 7.6
		var hw := 0.51 if is_equal_approx(vent.x, 3.1) else 0.34
		_lbox(m + vent.x, vent.y, hw, 0.37, y - 0.45, y + 0.52, _krzyz_dark, M_STONE, copper)
		_lbox(m + vent.x, vent.y, hw + 0.1, 0.47, y + 0.52, y + 0.67, copper)
	var front := Vector3(m, high, -1.6)
	for side: float in [-1.0, 1.0]:
		var shoulder := m + side * 7.6
		var end := m + side * 17.9
		var aisle := m + side * 14.25
		var hip := Vector3(end - side * 7.6, high, -34.75)
		var bend := Vector3(shoulder, e, -27.15)
		var back := Vector3(shoulder, e, -42.35)
		var toe := Vector3(shoulder, e, front.z)
		kit_seamed_pitch(crossing, front, bend, toe, copper, NO_SEAMS)
		kit_seamed_pitch(Vector3(aisle, low, bend.z), Vector3(aisle, low, -9.0),
				bend, Vector3(shoulder, e, -9.0), copper.darkened(0.04), NO_SEAMS)
		var inner := m + side * 10.9
		var meet := e - 3.3 * 2.8 / 6.65
		kit_seamed_pitch(Vector3(inner, meet, -9.0), Vector3(inner, meet, front.z),
				Vector3(shoulder, e, -9.0), toe, copper.darkened(0.04), NO_SEAMS)
		var east_corner := Vector3(end, e, bend.z)
		var west_corner := Vector3(end, e, back.z)
		kit_seamed_pitch(crossing, hip, bend, east_corner, copper, NO_SEAMS)
		kit_seamed_pitch(crossing, hip, back, west_corner, copper, NO_SEAMS)
		kit_seamed_pitch(east_corner, west_corner, hip, hip, copper, NO_SEAMS)
		kit_seamed_pitch(back, Vector3(shoulder, e, -64.15), crossing, west, copper, NO_SEAMS)
	kit_seamed_pitch(Vector3(m - 7.6, e, -64.15), Vector3(m + 7.6, e, -64.15), west, west, copper, NO_SEAMS)


## The two end points on the north boundary are shared with building 5803.
## Keep the low court between the transverse gable and the transept open to the sky.
func _krzyz_choir_wings(g: float) -> void:
	var p := Vector2(-506.6, -534.4)
	var q := Vector2(-518.1, -531.0)
	var seam := p.lerp(q, 0.56)
	var north := PackedVector2Array([_w(27.15, -63.75), _w(37.45, -63.75), q, p, _w(27.15, -41.77)])
	_prism(north, g - 2.2, g + 14.2, KRZYZ_WALL, PAL_ROOF_DARK)
	var wing := PackedVector2Array([_w(27.1, -56.5), _w(37.45, -56.5), q, seam, _w(27.1, -48.48)])
	_prism(wing, g + 14.2, g + 19.2, KRZYZ_WALL, Color.TRANSPARENT)
	_gable(37.48, 27.1, -52.49, 4.01, g + 19.2, 2.45, KRZYZ_WALL, KRZYZ_COPPER, false)
	var rear := _rect(32.325, -60.125, 5.125, 3.625)
	_frustum(rear, g + 14.2, _rect(32.325, -56.55, 5.125, 0.05), g + 16.3, _krzyz_dark, _krzyz_dark)
	var south := _lpoly([[8.0,-55.6],[12.7,-55.6],[12.7,-41.85],[2.15,-41.85],[2.15,-45.55],[8.0,-45.55]])
	_prism(south, g - 2.2, g + 10.5, KRZYZ_WALL, KRZYZ_COPPER)
	_frustum(_rect(10.35, -48.85, 2.35, 6.95), g + 10.5,
			_rect(12.6, -48.85, 0.1, 6.95), g + 13.0, KRZYZ_COPPER, KRZYZ_COPPER)
	var chapel := _krzyz_chamfer(9.5, -59.25, 3.32, 0.48)
	_prism(chapel, g - 2.2, g + 12.4, KRZYZ_WALL, Color.TRANSPARENT)
	kit_moulded_cornice_ring(chapel, g + 11.85, 0.55, 0.25, PAL_WARM_GRANITE, KRZYZ_TRIM, PAL_ROOF_GREY)
	var cap := _krzyz_chamfer(9.5, -59.25, 0.83, 0.48)
	_frustum(chapel, g + 12.4, cap, g + 15.15, PAL_ROOF_GREY, PAL_ROOF_DARK)
	_prism(cap, g + 15.15, g + 16.1, PAL_ROOF_DARK, Color.TRANSPARENT)
	_pyramid(_krzyz_chamfer(9.5, -59.25, 1.0, 0.48), g + 16.1, g + 16.95, PAL_ROOF_GREY)


## The curved attic stands just ahead of the ridge. Its shoulders return to the towers.
func _krzyz_crown(g: float) -> void:
	var m := KRZYZ_MID
	var arc: Array[Vector2] = [Vector2(9.0, g + 24.4)]
	for i in 13:
		var t := PI * i / 12.0
		arc.append(Vector2(m - 5.35 * cos(t), g + 24.4 + 4.85 * sin(t)))
	arc.append(Vector2(30.8, g + 24.4))
	kit_face(-1.06)
	kit_silhouette(arc, g + 22.0, 0.68, KRZYZ_WALL, KRZYZ_COPPER)
	for i in arc.size() - 1:
		var l := arc[i]
		var r := arc[i + 1]
		_ktrap(l.x, l.y - 0.85, l.y, r.x, r.y - 0.85, r.y, -0.97, PAL_SANDSTONE)
		_ktrap(l.x, l.y - 0.34, l.y, r.x, r.y - 0.34, r.y, -0.9, KRZYZ_TRIM)
	for side: float in [-1.0, 1.0]:
		_pinnacle(m + side * 7.42, -1.4, 0.69, g + 24.4, 1.52, PAL_SANDSTONE)
		kit_finial_ball(m + side * 7.42, -1.4, g + 25.68, 0.37, KRZYZ_TRIM)
	_lbox(m, -1.38, 0.82, 0.45, g + 29.0, g + 30.05, KRZYZ_TRIM)
	_lbox(m, -1.38, 0.14, 0.12, g + 30.05, g + 32.45, PAL_GOLD)
	_lbox(m, -1.38, 0.78, 0.15, g + 31.4, g + 31.66, PAL_GOLD)


## The lower church opens between two lateral flights. Their upper treads meet
## the continuous platform across the recessed three central doors.
func _krzyz_terrace(g: float) -> void:
	var m := KRZYZ_MID
	var deck := _lpoly([[7.8,0.0],[9.0,0.0],[9.0,-1.3],[30.8,-1.3],
			[30.8,0.0],[32.0,0.0],[32.0,4.0],[7.8,4.0]])
	_prism(deck, g - 2.2, g + 2.4, PAL_WARM_GRANITE, KRZYZ_TRIM)
	_collide(deck)
	for s: float in [-1.0, 1.0]:
		var foot := _w(m + s * 17.4, 1.85)
		var top := _w(m + s * 12.1, 1.85)
		var y := float(map.terrain_height(foot.x, foot.y))
		kit_stair_flight(foot, top, y, g + 2.4, 3.3, ceili((g + 2.4 - y) / 0.165),
				PAL_WARM_GRANITE, StairSide.CLOSED, StairSide.CLOSED, 0.95, KRZYZ_TRIM, g - 2.2)
		## Balusters stand on the treads. Both copings return to the landing.
		for v: float in [0.36, 3.34]:
			var rise := g + 2.4 - y
			var count := ceili(rise / 0.165)
			for j in count:
				var pos := m + s * (17.4 - 5.3 * (j + 0.5) / count)
				var base := y + rise * (j + 1) / count
				_lbox(pos, v, 0.096, 0.108, base, base + 0.99, KRZYZ_TRIM)
			var a := _w(m + s * 17.4, v)
			var b := _w(m + s * 12.1, v)
			_beam(Vector3(a.x, y + 1.04, a.y), Vector3(b.x, g + 3.44, b.y), 0.26, KRZYZ_TRIM)
		var left := m + s * 6.98
		kit_face(4.0)
		kit_bands(left - 5.0, left + 5.0, g, g + 2.22, 0.53, PAL_WARM_GRANITE)
		_stone_baluster_panel(_w(left - 5.1, 3.83), _w(left + 5.1, 3.83), _b, g + 2.4, KRZYZ_TRIM)
		_lbox(left, 3.83, 5.1, 0.18, g + 2.4, g + 2.58, PAL_SANDSTONE)
		_lbox(left, 3.83, 5.1, 0.21, g + 3.31, g + 3.48, KRZYZ_TRIM)
		for dx: float in [-4.94, -1.67, 1.67, 4.94]:
			_lbox(left + dx, 3.8, 0.22, 0.27, g + 2.58, g + 3.31, KRZYZ_TRIM)
		_collide(_rect(m + s * 14.75, 1.85, 2.65, 1.65))
	_lbox(m, 3.94, 1.78, 0.65, g - 2.2, g + 3.85, PAL_IRON)
	_lbox(m, 3.94, 1.92, 0.75, g + 3.85, g + 4.15, PAL_DARK_GRANITE)
	_frustum(_rect(m, 3.94, 1.82, 0.56), g + 4.15, _rect(m, 3.94, 1.42, 0.4), g + 4.55, PAL_IRON, PAL_IRON)
	_collide(_rect(m, 3.94, 1.78, 0.65))


func _build_krzyz(site: Dictionary) -> void:
	kit_front(KRZYZ, KRZYZ + KRZYZ_AXIS * 39.8)
	kit_flat(0.0)  # Profile: public_dark
	kit_night("public_dark")
	kit_flood(FLOOD_CREAM)
	var at := _w(KRZYZ_MID, 3.0)
	_g = map.terrain_height(at.x, at.y)
	var g := _g
	_mode = M_STONE
	var crossing := _lpoly([[2.0,-42.0],[12.6,-42.0],[12.6,-63.85],[27.2,-63.85],
			[27.2,-42.0],[37.5,-41.77],[37.5,-27.5],[2.0,-27.5]])
	var nave := _rect(19.85, -18.25, 13.95, 9.25)
	_prism(crossing, g - 2.2, g + 23.2, KRZYZ_WALL, Color.TRANSPARENT)
	_prism(nave, g - 2.2, g + 20.4, KRZYZ_WALL, Color.TRANSPARENT)
	_prism(_rect(KRZYZ_MID, -5.15, 10.9, 3.85), g - 2.2, g + 22.0, KRZYZ_WALL, Color.TRANSPARENT)
	for ring: PackedVector2Array in [crossing, nave]:
		var e := 23.2 if ring == crossing else 20.4
		kit_moulded_cornice_ring(ring, g + e - 0.65, 0.65, 0.32, PAL_WARM_GRANITE, KRZYZ_TRIM, _krzyz_dark)
	_krzyz_roof(g)
	_krzyz_choir_wings(g)
	for cu: float in [4.5, 35.3]:
		var tower := _rect(cu, -4.5, 4.5, 4.5)
		var bell := _rect(cu, -4.5, 4.1, 4.1)
		_prism(tower, g - 2.2, g + 22.4, KRZYZ_WALL, KRZYZ_TRIM)
		_prism(bell, g + 22.4, g + 33.4, KRZYZ_WALL, _krzyz_dark)
		kit_moulded_cornice_ring(tower, g + 21.6, 0.85, 0.55, PAL_SANDSTONE, KRZYZ_TRIM, PAL_WARM_GRANITE)
		kit_moulded_cornice_ring(bell, g + 32.4, 1.0, 0.68, PAL_SANDSTONE, KRZYZ_TRIM, _krzyz_dark)
		_krzyz_helm(cu, -4.5, g)
	_krzyz_crown(g)
	_krzyz_terrace(g)
	_collide(site["zone"][0])
	_krzyz_front(g)
	_krzyz_sculpture(g)
	_krzyz_bells(g)
	_krzyz_flanks(g)


## The lower order runs across all five bays, stepping forward at each tower.
## Fluted strips on the band give the triglyphs their three dark cuts.
func _krzyz_front(g: float) -> void:
	var m := KRZYZ_MID
	var stone := PAL_SANDSTONE
	for bay: Vector3 in [Vector3(0, 9, 0), Vector3(9, 30.8, -1.3), Vector3(30.8, 39.8, 0)]:
		kit_face(bay.z)
		var marks := kit_rhythm(bay.x, bay.y, [1,1,1,1,1,1,1,1,1,1,1] if bay.z < 0.0 else [1,1,1,1,1])
		kit_ledge(bay.x, bay.y, g + 11.15, 1.35, KRZYZ_TRIM, 0.15)
		kit_face(bay.z + 0.15)
		kit_fluted_lesenes(marks, g + 11.15, g + 12.5, 0.76, stone, 3, 0.0, PAL_WARM_GRANITE.darkened(0.2))
		kit_face(bay.z)
		kit_ledge(bay.x, bay.y, g + 12.5, 0.43, KRZYZ_WALL, 0.52)
		kit_shade(bay.x, bay.y, g + 11.15, 0.24, KRZYZ_WALL)
	kit_face(-1.3)
	kit_cornice(9.55, 30.25, g + 21.85, KRZYZ_TRIM, 0.55, 0.73)
	for s: float in [-1.0, 1.0]:
		for offset: float in [3.52, 4.63, 9.92]:
			var u := m + s * offset
			kit_pilaster(u, g + 2.4, g + 11.15, stone, 0.85, 0.28)
			kit_pilaster(u, g + 12.93, g + 21.5, stone, 0.85, 0.28)
		var axis := m + 7.23 * s
		kit_door(axis, g + 2.4, 2.75, 0.9, stone, PAL_OAK)
		kit_round_window(_w(axis, -1.3), _a, _b, g + 5.85, g + 8.45, 1.11,
				stone, PAL_WARM_GRANITE.darkened(0.25), 0.22, M_STONE)
		kit_ledge(axis - 1.4, axis + 1.4, g + 5.5, 0.35, KRZYZ_TRIM, 0.46)
		_kp_figure(axis, -0.99, g + 5.85, 3.0, KRZYZ_TRIM)
		kit_tenement_window(axis, g + 13.95, 4.5, 1.03, PAL_IRON, stone, Head.SEGMENTAL, PAL_GLASS_STEEL, Bars.GRID)
		kit_column(m + s * 2.32, 0.12, g + 2.4, g + 10.0, KRZYZ_TRIM, 0.44, Order.CORINTHIAN)
		kit_pilaster(m + s * 2.32, g + 2.4, g + 10.0, stone, 0.85, 0.2)
		_lbox(m + s * 2.32, -0.25, 0.7, 1.05, g + 10.0, g + 10.85, KRZYZ_TRIM)
	kit_door(m, g + 2.4, 4.55, 1.43, stone, PAL_OAK)
	_kquad(m - 1.6, m + 1.6, g + 7.65, g + 9.28, -1.18, PAL_DARK_GRANITE)
	kit_ledge(m - 1.65, m + 1.65, g + 10.0, 0.85, stone, 0.63)
	kit_pediment(m, 3.35, g + 10.85, 1.6, KRZYZ_TRIM, PAL_ROOF_GREY, 2.25, PAL_WARM_GRANITE, 0.2)
	kit_tenement_window(m, g + 13.26, 6.03, 2.02, PAL_IRON, stone, Head.ARCH_HOOD, PAL_GLASS_STEEL, Bars.GRID)
	var normal := Vector3(_b.x, 0, _b.y)
	var p := _w(m, -0.94)
	var eye := Vector3(p.x, g + 24.5, p.y)
	_disc(eye, normal, 1.29, 16, stone)
	_disc(eye + normal * 0.06, normal, 0.89, 16, PAL_GLASS_DARK)
	kit_face(4.59)
	var sill := _w(m, 4.59)
	var low := float(map.terrain_height(sill.x, sill.y)) - 0.06
	kit_door(m, low, g + 3.04 - low, 0.98, PAL_DARK_GRANITE, PAL_OAK, true)
	kit_letters("SVRSVM CORDA", m, g + 3.45, 0.27, PAL_GOLD)


## Each tower has a single louvred arch on each belfry face, above two
## hooded windows towards the street. The copper lantern has smaller arches.
func _krzyz_bells(g: float) -> void:
	var along := _a
	var out := _b
	var centre := _w(KRZYZ_MID, -4.5)
	for s: float in [-1.0, 1.0]:
		var c := centre + s * along * 15.4
		for direction: Vector2 in [out, along * s, -out, -along * s]:
			var tangent := Vector2(direction.y, -direction.x)
			kit_front(c, c + tangent * 9.0)
			kit_face(4.5)
			if direction == out or direction == along * s:
				for u: float in [-3.88, 3.88]:
					kit_pilaster(u, g + 2.4, g + 11.15, PAL_SANDSTONE, 0.91, 0.26)
					kit_pilaster(u, g + 12.93, g + 21.6, PAL_SANDSTONE, 0.91, 0.26)
				kit_tenement_window(0.0, g + 13.95, 4.5, 1.12, PAL_IRON, PAL_SANDSTONE,
						Head.SEGMENTAL, PAL_GLASS_STEEL, Bars.GRID)
				if direction == out:
					kit_tenement_window(0.0, g + 5.0, 4.0, 1.02, PAL_IRON, PAL_SANDSTONE,
							Head.GABLE, PAL_GLASS_STEEL, Bars.GRID)
			if direction != out:
				kit_ledge(-4.5, 4.5, g + 12.52, 0.38, KRZYZ_TRIM, 0.46)
			kit_face(4.1)
			kit_proud_lesenes([-3.62, 3.62], g + 22.4, g + 32.45, 0.86, 0.29, PAL_SANDSTONE)
			kit_round_window(_w(0, 4.1), _a, _b, g + 24.4, g + 29.2, 1.23,
					PAL_SANDSTONE, PAL_IRON, 0.28, M_STONE)
			for k in 13:
				var y := g + 24.57 + k * 0.39
				_kquad(-1.2, 1.2, y, y + 0.09, 4.24, PAL_ROOF_GREY)
			kit_ledge(-1.57, 1.57, g + 24.05, 0.29, KRZYZ_TRIM, 0.33)
			kit_round_window(_w(0, 2.65), _a, _b, g + 36.22, g + 39.52, 0.9,
					KRZYZ_COPPER, PAL_DARK_STEEL, 0.24, M_STONE)
			kit_face(2.65)
			kit_proud_lesenes([-1.81, 1.81], g + 35.8, g + 41.4, 0.35, 0.13, KRZYZ_COPPER)
			kit_face(2.78)
			kit_railing(-1.09, 1.09, g + 36.01, g + 36.78, PAL_IRON, 0.32, 0.06)
			for edge: float in [-2.38, 2.38]:
				_kquad(edge - 0.63, edge + 0.63, g + 23.92, g + 31.37, 4.14, PAL_SANDSTONE)
				_kquad(edge - 0.49, edge + 0.49, g + 24.06, g + 31.23, 4.17, KRZYZ_WALL)
			var d := _w(0, 3.54)
			var n := Vector3(_b.x, 0.0, _b.y)
			var eye := Vector3(d.x, g + 44.1, d.y)
			## Short returns tie the dark eye to the sloping bell.
			for j in 12:
				var t := TAU * j / 12.0
				var t1 := TAU * (j + 1) / 12.0
				var right := Vector3(_a.x, 0, _a.y)
				var v0 := right * cos(t) + Vector3.UP * sin(t)
				var v1 := right * cos(t1) + Vector3.UP * sin(t1)
				var x := eye + v0 * 0.99
				var y := eye + v1 * 0.99
				_quad(x, y, y - n * 0.54, x - n * 0.54, (v0 + v1).normalized(), KRZYZ_COPPER)
			_disc(eye, n, 0.99, 12, KRZYZ_COPPER.lightened(0.2))
			_disc(eye + n * 0.05, n, 0.69, 12, PAL_IRON)


## The court shares the garden's high rhythm. The transverse sacristy gable
## hides the middle of the north choir wall, so leave the masonry behind it plain.
func _krzyz_flanks(g: float) -> void:
	var a := KRZYZ_AXIS
	var b := Vector2(-a.y, a.x)
	for s: float in [-1.0, 1.0]:
		var u := 5.9 if s < 0.0 else 33.8
		var t := 2.0 if s < 0.0 else 37.5
		var h := 12.6 if s < 0.0 else 27.2
		for wall: Vector3 in [Vector3(u, -27.5, -9.0), Vector3(t, -42, -27.5), Vector3(h, -63.85, -42)]:
			var origin := KRZYZ + a * wall.x
			var w := kit_front_out(origin + b * wall.y, origin + b * wall.z, a * s)
			var nave := is_equal_approx(wall.x, u)
			var choir := is_equal_approx(wall.x, h)
			var e := 19.75 if nave else 22.55
			var sill := 14.22 if nave else 16.6
			var start := 0.4 if not choir else 15.6
			kit_proud_lesenes([0.65, w - 0.65], g + start, g + e, 0.78, 0.2, PAL_SANDSTONE)
			kit_shade(0, w, g + e, 0.32, KRZYZ_WALL)
			if not nave and not choir:
				kit_tenement_window(w / 2, g + 14.5, 5.2, 1.68, PAL_IRON, KRZYZ_TRIM,
						Head.ARCH_HOOD, PAL_GLASS_DARK, Bars.GRID)
				continue
			if nave:
				kit_proud_lesenes([w / 2], g + start, g + e, 0.68, 0.18, PAL_SANDSTONE)
			for axis: float in kit_rhythm(0, w, [1,1]):
				if choir and s > 0:
					axis = 3.0 if axis < w / 2 else w - 3.0
				kit_tenement_window(axis, g + sill, 3.1, 1.16, PAL_IRON, KRZYZ_TRIM,
						Head.ARCH_HOOD, PAL_GLASS_DARK, Bars.GRID)
				kit_ledge(axis - 1.38, axis + 1.38, g + sill - 0.18, 0.18, PAL_ROOF_TILE, 0.32)
	kit_front(KRZYZ + a * 27.2, KRZYZ + a * 12.6)
	kit_face(63.85)
	kit_proud_lesenes([0.85, 2.0, 12.6, 13.75], g + 0.35, g + 22.55, 0.81, 0.23, KRZYZ_TRIM)
	kit_ledge(0, 14.6, g + 0.08, 0.58, PAL_WARM_GRANITE, 0.2)
	_kquad(4.54, 10.06, g + 16.4, g + 20.4, 63.94, PAL_WARM_GRANITE)
	_kquad(4.86, 9.74, g + 16.72, g + 20.08, 63.99, KRZYZ_WALL)
	kit_front(KRZYZ + a * 37.45, KRZYZ + a * 27.2)
	kit_face(63.75)
	kit_casements([2.1, 5.1, 8.1], [g + 1.6, g + 6.4, g + 11.13], 2.07, 0.63, PAL_IRON,
			PAL_GLASS_DARK, Bars.CROSS, true, KRZYZ_TRIM)
	kit_ledge(0, 10.25, g + 10.2, 0.41, KRZYZ_TRIM, 0.25)
	kit_face(56.5)
	kit_casements([2.5, 7.65], [g + 16.75], 1.7, 0.59, PAL_IRON, PAL_GLASS_DARK, Bars.CROSS, true, KRZYZ_TRIM)
	kit_front(KRZYZ - b * 48.48, KRZYZ - b * 56.5)
	kit_face(37.48)
	kit_casements([2.5, 5.52], [g + 15.88], 1.9, 0.55, PAL_IRON, PAL_GLASS_DARK, Bars.CROSS, true, KRZYZ_TRIM)


## Commons 1 looks past the raised hand to the inscription tablet. The long
## member rests on the pedestal, crossing behind the leaning shoulders.
func _krzyz_sculpture(g: float) -> void:
	var m := KRZYZ_MID
	var bronze := PAL_BRONZE.darkened(0.38)
	var at := func(u: float, v: float, h: float) -> Vector3:
		var p := _w(m + u, v)
		return Vector3(p.x, g + h, p.y)
	var foot := _circle(_w(m - 0.24, 3.96), 0.51, 8)
	var waist := _circle(_w(m, 4.02), 0.32, 8)
	var shoulder := _circle(_w(m + 0.33, 4.14), 0.43, 8)
	_frustum(foot, g + 4.55, waist, g + 5.84, bronze)
	_frustum(waist, g + 5.84, shoulder, g + 6.64, bronze.lightened(0.04), bronze)
	kit_finial_ball(m + 0.43, 4.34, g + 6.57, 0.26, bronze)
	_beam(at.call(-0.02, 4.18, 6.45), at.call(-0.32, 4.68, 6.73), 0.28, bronze)
	_beam(at.call(-0.32, 4.68, 6.73), at.call(0.14, 4.97, 7.46), 0.2, bronze)
	_beam(at.call(0.58, 4.17, 6.44), at.call(0.99, 4.14, 6.08), 0.26, bronze)
	_beam(at.call(0.99, 4.14, 6.08), at.call(1.15, 3.89, 6.51), 0.18, bronze)
	_beam(at.call(-1.35, 3.72, 4.55), at.call(0.67, 3.95, 7.65), 0.26, bronze)
	_beam(at.call(-0.97, 3.87, 7.42), at.call(1.25, 3.9, 5.97), 0.24, bronze)
	for s: float in [-1.0, 1.0]:
		## The four stone figures sit on the portal rakes and the curved attic.
		_kp_figure(m + s * 2.5, 0.19, g + 11.14, 1.65, PAL_WARM_GRANITE)
		_kp_figure(m + s * 4.17, -1.37, g + 26.95, 2.1, PAL_SANDSTONE)
		_beam(at.call(s * 4.17, -1.42, 28.44), at.call(s * 4.86, -1.24, 28.89), 0.21, PAL_SANDSTONE)
		_beam(at.call(s * 7.08, -0.86, 7.92), at.call(s * 7.74, -0.68, 7.22), 0.22, KRZYZ_TRIM)
		_beam(at.call(s * 7.74, -0.68, 7.22), at.call(s * 7.12, -0.57, 7.47), 0.18, KRZYZ_TRIM)
