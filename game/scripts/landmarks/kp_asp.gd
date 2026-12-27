extends "res://scripts/landmarks/shared.gd"
## Krakowskie Przedmieście 5 and 3. The palace closes the Academy court and the Missionaries'
## house turns into Traugutta beside Holy Cross. The cloister remains its own mapped site.

## Mapped footprints 474, 6663 and 7087 are absent from older streaming indexes.
## Keep the same site ownership while a city pack built before this model is in use.
const ASP_NORTH_OUTLINE := [
	-508.2, -638.6, -526.1, -633.9, -524.1, -626.1, -532.7, -623.6,
	-535.0, -631.5, -538.2, -630.9, -537.9, -629.7, -578.4, -620.2,
	-580.5, -629.1, -581.2, -632.2, -572.9, -634.4, -572.5, -632.6,
	-528.8, -642.9, -529.2, -644.7, -521.2, -646.7, -506.3, -650.7,
	-502.3, -640.1,
]
const ASP_SOUTH_LINK := [
	-500.7, -619.6, -496.3, -620.9, -495.6, -621.1, -494.8, -619.0,
	-493.2, -614.7, -492.6, -613.0, -499.0, -611.2, -501.7, -619.3,
]
const ASP_NORTH_LINK := [
	-502.3, -640.1, -500.5, -634.7, -499.6, -632.0, -500.3, -631.8,
	-504.8, -630.7, -505.7, -630.5, -508.2, -638.6,
]
const ASP_WINGS := [
	{"key": "asp_south", "at": Vector2(-520.9, -599.0), "link": Vector2(-496.7, -617.4),
			"fallback": [], "link_fallback": ASP_SOUTH_LINK},
	{"key": "asp_north", "at": Vector2(-539.7, -634.6), "link": Vector2(-503.1, -634.1),
			"fallback": ASP_NORTH_OUTLINE, "link_fallback": ASP_NORTH_LINK},
]
const KP_ASP_PLASTER := Color("#e6d6bc")  ## Cream-yellow in Krakowskie photo 19.
const ASP_BASE := Color("#cfb594")  ## Warm rustication below the string course in photo 19.
const ASP_METAL := Color("#d9dde0")  ## Near-white sheet in the mid-area top view.
const CZ_RED := Color("#c75b45")  ## Brick-red plaster in photo 18.
const CZ_TRIM := Color("#f2efe8")  ## Painted pilasters and frames in photo 18.
const CZ_TILE := Color("#ce6748")  ## Orange tile in the close orbit.
const CZ_ZINC := Color("#9faebf")  ## Blue-grey helms in the close orbit.
const CZ_ORIGIN := Vector2(-599.3, -600.5)
const CZ_AXIS := Vector2(-0.266, -0.964)
const CZ_BODY := 13.4
const CZ_PAV := 16.4
const CZ_RISALIT := 16.4
const MSZ_WALL := Color("#ded1b5")  ## Cream wall in Street View 2021-08.
const MSZ_BASE := Color("#c9b596")  ## Warm rusticated street base in Street View 2021-08.
const MSZ_METAL := Color("#7e90a6")  ## Blue-grey sheet in the close orbit.
const MSZ_EAVE := 12.4
## The main hips meet inside the width of both wings; the inner eave corner is the valley foot.
const MSZ_CORNERS := [
	Vector2(-536.8, -572.5), Vector2(-483.3, -588.2), Vector2(-469.2, -549.9),
	Vector2(-482.8, -545.0), Vector2(-492.2, -570.7), Vector2(-532.6, -559.0),
]


## Exact source footprints claim the OSM and LoD2 geometry in both city paths.
func _find_kp_asp() -> void:
	var palace := _landmark("Pałac Czapskich")
	if palace.size() >= 3:
		_add_site("czapski", [_largest(Geometry2D.offset_polygon(palace, 0.6, Geometry2D.JOIN_MITER))])
		sites[-1]["ring"] = palace
	for wing: Dictionary in ASP_WINGS:
		var ring := _outline_at(wing["at"])
		var link := _outline_at(wing["link"])
		if ring.size() < 3:
			ring = _pts(wing["fallback"])
		if ring.size() < 3:
			continue
		if link.size() < 3:
			link = _pts(wing["link_fallback"])
		_add_site(wing["key"], [ring, link])
		sites[-1]["ring"] = ring
		sites[-1]["link"] = link
	var house := _landmark("Wydział Filozofii UW")
	if house.size() >= 3:
		# The LoD2 run's box centre is 1.33 m inside the open yard, off the OSM wall ring.
		_add_site("kp_misjonarze_dom", [_largest(Geometry2D.offset_polygon(house, 2.0, Geometry2D.JOIN_MITER))])
		sites[-1]["ring"] = house


## The mapped projections set all four pavilion roofs and the two centre gables.
func _build_czapski(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	_g = _ground_under(ring)
	_mode = M_STONE
	kit_flood(FLOOD_CREAM)
	kit_night("palace_warm")
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var risalit := i in [2, 3, 4, 17, 18, 19]
		var pavilion := i in [0, 6, 7, 8, 9, 13, 14, 15, 21, 22, 23, 24, 26, 27, 28]
		var eave := _g + (CZ_RISALIT if risalit else CZ_PAV if pavilion else CZ_BODY)
		kit_flood_wall(eave - _g)
		_wall(a, b, _g - 0.7, _g + 0.42, out, PAL_WARM_GRANITE)
		_wall(a, b, _g + 0.42, eave, out, CZ_RED)
		var width := kit_front_out(a, b, out)
		kit_flat(0.0, true)  # Profile: palace_warm
		_cz_facade(i, width, eave - _g, risalit, pavilion)
	_flood = false  # the floodlights stop at the cornice: a lit tile roof outshone the windows
	_cz_roofs()
	_collide(ring)


## The orange central hip has a continuous ridge between the four independent metal caps.
func _cz_roofs() -> void:
	kit_front(CZ_ORIGIN, CZ_ORIGIN + CZ_AXIS)
	var base := _g + CZ_BODY
	_hip(0.16, -10.1, 24.93, 9.86, base, 8.1, CZ_TILE)
	for u: float in [-11.8, -4.1, 4.0, 11.7]:
		kit_chimney(u, -10.1, base + 7.55, 2.2, CZ_TRIM, 1.06, CZ_TRIM.darkened(0.16))
	for u: float in [-9.8, 10.6]:
		for side: float in [-1.0, 1.0]:
			kit_dormer(_w(u, -10.1 + 8.62 * side), _b * side, base + 1.03, CZ_ZINC, CZ_TRIM, PAL_GLASS_STEEL)
	for side: float in [-1.0, 1.0]:
		kit_peak_dormer(_w(0.16 + 23.48 * side, -10.1), _a * side, base + 1.18,
				1.64, 1.26, 0.84, CZ_ZINC, PAL_GLASS_STEEL)
	for bounds: Rect2 in [
		Rect2(-25.15, -2.16, 10.82, 6.83), Rect2(15.04, -1.44, 10.56, 6.31),
		Rect2(-24.97, -27.95, 10.93, 9.27), Rect2(15.44, -27.77, 10.27, 9.14),
	]:
		var c := bounds.get_center()
		var half := bounds.size * 0.5
		var eave := _g + CZ_PAV
		## The inner half of each tower is visible above the adjoining red main roof.
		_prism(_rect(c.x, c.y, half.x - 0.14, half.y - 0.14), base - 0.24, eave, CZ_RED, Color.TRANSPARENT)
		var skirt := _rect(c.x, c.y, half.x + 0.38, half.y + 0.38)
		var shoulder := _rect(c.x, c.y, half.x * 0.56, half.y * 0.56)
		_frustum(skirt, eave, shoulder, eave + 2.45, CZ_ZINC)
		_hip(c.x, c.y, half.x * 0.56, half.y * 0.56, eave + 2.45, 1.9, CZ_ZINC.lightened(0.08))
		var outward := 1.0 if c.y > -10.1 else -1.0
		var pitch := 2.45 / (half.y * 0.44 + 0.38)
		kit_peak_dormer(_w(c.x, c.y + outward * (half.y * 0.72 + 0.14)), _b * outward,
				eave + 1.46, 1.44, 1.34, pitch, CZ_ZINC, PAL_GLASS_STEEL)


## Dress each mapped front by its role in the plan. The narrow reveals between wings are blind.
func _cz_facade(edge: int, width: float, height: float, risalit: bool, pavilion: bool) -> void:
	if width < 1.7:
		return
	var centre := width * 0.5
	var tall := risalit or pavilion
	var eave := _g + height
	kit_ledge(0.07, width - 0.07, _g + 5.42, 0.18, CZ_TRIM, 0.11)
	if edge in [1, 3, 5, 7, 16, 18, 20, 28]:
		kit_cornice(0.51, width - 0.51, eave - 0.36, CZ_TRIM, 0.36, 0.32)
	else:
		kit_ledge(0.01, width - 0.01, eave - 0.36, 0.36, CZ_TRIM, 0.32)
	var bays := 3
	if edge == 10:
		bays = 1
	elif edge in [0, 6, 8, 15, 21, 23, 27]:
		bays = maxi(1, roundi(width / 4.0))
	elif edge in [11, 12, 25]:
		bays = maxi(2, roundi(width / 3.2))
	var cols := kit_rhythm(0.24, width - 0.24, _asp_bay_weights(bays))
	var central := edge in [3, 18]
	var hero := edge in [1, 3, 5, 7, 28, 18]
	var sash := Bars.CROSS if hero else Bars.NONE
	for i in cols.size():
		var u: float = cols[i]
		var entrance := central and i == 1
		var hw := clampf(width / (float(bays) * 4.2), 0.62, 0.94)
		if entrance:
			kit_door(u, _g + 0.18, 4.38, 1.12, CZ_TRIM, PAL_OAK)
			if edge == 3:
				kit_balcony_run(u - 2.00, u + 2.00, _g + 5.72, Rail.PICKET, PAL_IRON, CZ_TRIM, 1.10)
			kit_tenement_window(u, _g + 5.99, 4.11, hw, CZ_TRIM, CZ_TRIM,
					Head.ARCH, PAL_GLASS_STEEL, Bars.CROSS)
		else:
			kit_casement(u, _g + 1.22, 3.57, hw, CZ_TRIM, PAL_GLASS_STEEL, sash, hero, CZ_TRIM)
			if hero and tall:
				kit_tenement_window(u, _g + 6.24, 4.02, hw, CZ_TRIM, CZ_TRIM,
						Head.SEGMENTAL, PAL_GLASS_STEEL, sash)
			else:
				kit_casement(u, _g + 6.24, 4.02, hw, CZ_TRIM, PAL_GLASS_STEEL, sash, hero, CZ_TRIM)
		if central:
			kit_tenement_window(u, _g + 12.50, 1.66, hw, CZ_TRIM, CZ_TRIM,
					Head.ARCH, PAL_GLASS_STEEL, Bars.MULLION)
		elif tall:
			kit_casement(u, _g + 12.50, 1.66, hw, CZ_TRIM, PAL_GLASS_STEEL, Bars.MULLION, false)
		elif edge in [1, 5, 16, 20]:
			kit_proud_block(u - hw, u + hw, 0.08, _g + 10.78, _g + 11.24, CZ_TRIM)
	if tall:
		var axes: Array[float] = []
		for i in bays + 1:
			axes.append(lerpf(0.43, width - 0.43, float(i) / float(bays)))
		if central:
			for u in axes:
				kit_pilaster(u, _g + 0.40, eave - 0.62, CZ_TRIM, 0.53, 0.15)
		else:
			kit_fluted_lesenes(axes, _g + 0.40, eave - 0.78, 0.52, CZ_TRIM, 0, 0.13)
			if pavilion and edge in [7, 8, 14, 22, 23, 28]:
				kit_face(0.17)
				for u: float in [axes.front(), axes.back()]:
					kit_joints(u - 0.25, u + 0.25, _g + 0.5, _g + 5.33, 0.5, 0.70, CZ_TRIM)
				kit_face(0.0)
	elif edge in [1, 5, 16, 20]:
		kit_attic(0.13, width - 0.13, eave, CZ_TRIM, 0.73)
	if central:
		kit_pediment(centre, width * 0.5, eave, 3.02, CZ_TRIM, CZ_ZINC, 0.32, CZ_RED, 0.24)
		# The sheet gable meets the back edge of the raking cornice and dies into the tile.
		var ridge := Vector3(centre, eave + 3.02, 0.0)
		var ridge_back := Vector3(centre, eave + 3.02, -6.6)
		for u: float in [0.0, width]:
			kit_seamed_pitch(Vector3(u, eave, 0.0), Vector3(u, eave, -6.6),
					ridge, ridge_back, CZ_ZINC, NO_SEAMS)
		var cartouche := _w(centre, 0.44)
		_disc(Vector3(cartouche.x, eave + 1.13, cartouche.y),
				Vector3(_b.x, 0.0, _b.y), 0.57, 10, CZ_TRIM)
		if edge == 3:
			kit_stone_ball(centre, 0.26, eave + 3.02, 0.25, CZ_TRIM)
			for side: float in [-1.0, 1.0]:
				var leaf := _w(centre + side * 0.66, 0.395)
				_disc(Vector3(leaf.x, eave + 0.93, leaf.y), Vector3(_b.x, 0.0, _b.y),
						0.34, 6, CZ_TRIM.darkened(0.08))


## Uniform bays on each measured facade segment, with margins set by the caller.
func _asp_bay_weights(count: int) -> Array:
	var weights: Array = []
	weights.resize(count)
	weights.fill(1)
	return weights


## The studios step up into the high street block and its cross pavilion. The street corner
## and entrance link meet on the shared OSM edge; the wall over the studio is an attic return.
func _build_asp_wing(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["ring"]
	var link: PackedVector2Array = site["link"]
	var south: bool = site["key"] == "asp_south"
	_g = _ground_under(outline)
	_mode = M_STONE
	kit_night("public_dark")
	var west_outer: Vector2 = outline[15] if south else outline[9]
	var west_court: Vector2 = outline[16] if south else outline[7]
	var street_out: Vector2 = outline[3] if south else outline[15]
	var street_in: Vector2 = outline[1] if south else outline[16]
	var cross_in: Vector2 = outline[20] if south else outline[1]
	var cross_east: Vector2 = outline[19] if south else outline[2]
	var axis := (street_out - west_outer).normalized()
	var cross_west: Vector2 = outline[18] if south else outline[3]
	var seam_court: Vector2 = outline[17] if south else outline[4]
	var split := (seam_court - west_outer).dot(axis) / west_outer.distance_to(street_out)
	var seam_out := west_outer.lerp(street_out, split)
	var rear_y := _g + 14.95
	var street_y := _g + (19.15 if south else 18.65)
	var rear := PackedVector2Array([west_outer, seam_out, seam_court, west_court])
	if not south:
		rear = PackedVector2Array([west_outer, outline[10], outline[11], seam_out,
				seam_court, outline[5], outline[6], west_court])
	var rear_join := 1 if south else 3
	var high := PackedVector2Array([seam_out, street_out, street_in, cross_in, cross_east, cross_west, seam_court])
	var link_y := _g + 5.05
	for i in rear.size():
		if i != rear_join:
			_asp_wing_face(rear, i, rear_y, _g - 1.15, false, false, south and i == 0)
	for i in high.size():
		if i == 6:
			_wall(high[i], high[0], rear_y, street_y, _out(high, high[i], high[0]), KP_ASP_PLASTER)
		else:
			_asp_wing_face(high, i, street_y, _g - 1.15, true, i == 1, i in [1, 2, 3, 4] or south and i == 0)
	var rear_eave := _ring_out(rear, 0.22)
	var high_eave := _ring_out(high, 0.22)
	_cap(rear_eave, rear_y, ASP_METAL)
	_cap(high_eave, street_y, ASP_METAL)
	kit_front(west_outer, seam_out)
	var towards_court := -1.0 if south else 1.0
	_asp_roof_fittings(rear_y, street_y, west_outer.distance_to(seam_out), towards_court, south)
	if not south:
		var studio_edge := rear[2]
		var north_width := kit_front_out(studio_edge, seam_out, _out(rear, studio_edge, seam_out))
		kit_face(0.055)
		kit_ribbon(0.95, north_width - 0.95, rear_y - 1.25, 0.99, 1.55, ASP_METAL, PAL_GLASS_STEEL)
	if south:
		_collide(outline)
	else:  # drawn straight past the map's small steps in this one, so the drawn plan is the solid one
		_collide(rear)
		_collide(high)
	if link.size() >= (8 if south else 7):
		var deck := PackedVector2Array([link[0], link[2], link[5], link[6]])
		if south:
			deck[0] = link[7]
		_asp_link(deck, link_y, south)
		_collide(link)


## The rooflights sit on low sheet upstands, in three banks on the Traugutta studios.
func _asp_roof_fittings(low: float, high: float, length: float, court: float, south: bool) -> void:
	if south:
		for u: float in [12.0, 23.0, 34.0]:
			kit_pitch_rooflight(Vector3(u, low, court * 8.06), Vector2(9.25, 2.92),
					Vector2.ZERO, PAL_ALUMINIUM, PAL_GLASS_STEEL)
			for j: float in [-3.12, 0.0, 3.12]:
				_lbox(u + j, court * 8.06, 0.038, 1.41, low + 0.10, low + 0.17, ASP_METAL)
	else:
		kit_pitch_rooflight(Vector3(23.0, low, court * 1.90), Vector2(24.0, 1.05),
				Vector2.ZERO, PAL_ALUMINIUM, PAL_GLASS_STEEL)
	for u: float in [5.7, 12.6, 22.1, 33.6, length - 2.5]:
		_lbox(u, court * 3.5, 0.56, 0.39, low, low + 0.36, PAL_ROOF_GREY,
				M_STONE, PAL_ROOF_PALE)
	for du: float in [6.0, 13.1, 23.9]:
		_lbox(length + du, court * 5.55, 0.57, 0.35, high, high + 0.42, PAL_ROOF_GREY,
				M_STONE, PAL_ROOF_PALE)
	kit_chimney(length + 19.0, court * 6.95, high, 1.15, PAL_CREAM_STONE, 1.0)


## Each range has the same tall piano nobile, with an attic band on the street block.
func _asp_wing_face(ring: PackedVector2Array, i: int, top: float, foot: float,
		tall: bool, street: bool, dressed: bool) -> void:
	var a := ring[i]
	var b := ring[(i + 1) % ring.size()]
	var out := _out(ring, a, b)
	var width := kit_front_out(a, b, out)
	kit_flat(0.0)  # Profile: public_dark
	_wall(a, b, foot, _g + 0.50, out, PAL_WARM_GRANITE)
	_wall(a, b, _g + 0.50, _g + 5.25, out, ASP_BASE)
	_wall(a, b, _g + 5.25, top, out, KP_ASP_PLASTER)
	if width < 2.0:
		return
	kit_joints(0.07, width - 0.07, _g + 0.52, _g + 5.06, width, 0.65, ASP_BASE)
	kit_ledge(0.03, width - 0.03, _g + 5.10, 0.35, PAL_CREAM_STONE, 0.27)
	var cornice := top - (2.95 if tall else 0.31)
	kit_ledge(0.04, width - 0.04, cornice, 0.31, PAL_WHITE_STONE, 0.37)
	if dressed:
		kit_metope_frieze(0.12, width - 0.12, cornice - 0.53, 0.50, 0.62,
				KP_ASP_PLASTER.darkened(0.13), PAL_CREAM_STONE)
	else:
		kit_shade(0.07, width - 0.07, cornice, 0.44, KP_ASP_PLASTER)
	if tall:
		kit_ledge(0.03, width - 0.03, top - 0.30, 0.29, PAL_WHITE_STONE, 0.25)
	var count := 3 if street or tall and width < 10.0 and i == 4 else maxi(1, roundi(width / 3.84))
	var cols := kit_rhythm(0.45, width - 0.45, _asp_bay_weights(count))
	var day_glass := PAL_GLASS_STEEL
	for j in cols.size():
		var u: float = cols[j]
		var mid := street and j == 1
		kit_face(0.035)
		if mid:
			kit_tenement_window(u, _g + 1.02, 2.65, 0.94, PAL_WHITE_STONE, PAL_CREAM_STONE,
					Head.ARCH_HOOD, day_glass, Bars.CROSS)
		elif street:
			kit_casement(u, _g + 1.10, 2.86, 0.68, PAL_WHITE_STONE, day_glass, Bars.CROSS, false)
		elif dressed and i == 0:
			kit_slot_window(u, _g + 1.10, _g + 3.82, 0.64, PAL_WHITE_STONE, day_glass, true)
		else:
			kit_panes([u], [_g + 1.1], 1.28, 2.7, day_glass)
		kit_face(0.0)
		if dressed:
			var head := Head.GABLE if mid else Head.LEAN_BRACKET_HOOD
			kit_tenement_window(u, _g + 6.17, 3.04, 0.68, PAL_WHITE_STONE, PAL_CREAM_STONE,
					head, day_glass, Bars.CROSS)
		else:
			kit_slot_window(u, _g + 6.17, _g + 9.21, 0.68, PAL_CREAM_STONE, day_glass)
		if street:
			kit_tenement_window(u, _g + 10.80, 2.60, 0.64, PAL_WHITE_STONE,
					PAL_CREAM_STONE, Head.LINTEL, day_glass, Bars.CROSS)
		else:
			kit_slot_window(u, _g + 10.80, _g + 13.40, 0.64, PAL_WHITE_STONE, day_glass)
		if street:
			kit_slot_window(u, top - 2.03, top - 0.77, 0.62, PAL_WHITE_STONE, day_glass)
		elif tall:
			kit_panes([u], [top - 2.03], 1.23, 1.26, day_glass, 0.08, false)
	if street:
		for u: float in [0.42, width - 0.42]:
			kit_proud_block(u - 0.31, u + 0.31, 0.12, _g + 5.45, cornice - 0.08, PAL_CREAM_STONE)


## The low links share a wall with the street pavilions; the three street bays face east.
func _asp_link(ring: PackedVector2Array, top: float, south: bool) -> void:
	var shared := 2 if south else 3
	var street := 1 if south else 0
	_cap(ring, top, ASP_METAL)
	for i in ring.size():
		if i == shared:
			continue
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var width := kit_front_out(a, b, out)
		_wall(a, b, _g - 0.65, top, out, ASP_BASE)
		if width < 1.8:
			continue
		kit_flat(0.0)  # Profile: public_dark
		kit_joints(0.08, width - 0.08, _g + 0.43, top - 0.28, width, 0.65, ASP_BASE)
		kit_ledge(0.08, width - 0.08, top - 0.29, 0.29, PAL_CREAM_STONE, 0.28)
		kit_attic(0.16, width - 0.16, top, PAL_WHITE_STONE, 0.86)
		var count := 3 if i == street else 1
		var cols := kit_rhythm(0.35, width - 0.35, _asp_bay_weights(count))
		kit_face(0.035)
		for u: float in cols:
			kit_casement(u, _g + 1.08, 2.40, minf(0.58, width / (count * 3.1)),
					PAL_WHITE_STONE, PAL_GLASS_STEEL, Bars.CROSS, false)


## Six eave points, two ridge ends and one ridge junction form the L's connected roof.
func _build_kp_misjonarze_dom(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	_g = _ground_under(ring)
	_mode = M_STONE
	kit_night("public_dark")
	var eave := _g + MSZ_EAVE
	for i in ring.size():
		_msz_face(ring, i, eave)
	var plan := _ring_out(PackedVector2Array(MSZ_CORNERS), 0.32)
	kit_front(Vector2.ZERO, Vector2.RIGHT)
	var west := plan[0].lerp(plan[5], 0.5) + (plan[1] - plan[0]).normalized() * 6.5
	var south := plan[2].lerp(plan[3], 0.5) + (plan[1] - plan[2]).normalized() * 6.45
	var corner: Vector2 = Geometry2D.line_intersects_line(west, plan[1] - plan[0], south, plan[1] - plan[2])
	var ridge_y := eave + 3.7
	var west_ridge := Vector3(west.x, ridge_y, west.y)
	var joint_ridge := Vector3(corner.x, ridge_y, corner.y)
	var south_ridge := Vector3(south.x, ridge_y, south.y)
	var foot: Array[Vector3] = []
	for p in plan:
		foot.append(Vector3(p.x, eave, p.y))
	kit_seamed_pitch(foot[0], foot[1], west_ridge, joint_ridge, MSZ_METAL, NO_SEAMS)
	kit_seamed_pitch(foot[1], foot[2], joint_ridge, south_ridge, MSZ_METAL, NO_SEAMS)
	kit_seamed_pitch(foot[2], foot[3], south_ridge, south_ridge, MSZ_METAL, NO_SEAMS)
	kit_seamed_pitch(foot[3], foot[4], south_ridge, joint_ridge, MSZ_METAL.lightened(0.11), NO_SEAMS)
	kit_seamed_pitch(foot[4], foot[5], joint_ridge, west_ridge, MSZ_METAL.lightened(0.11), NO_SEAMS)
	kit_seamed_pitch(foot[5], foot[0], west_ridge, west_ridge, MSZ_METAL, NO_SEAMS)
	_cap(ring.slice(2, 8), eave, MSZ_METAL)
	for pair: Array in [[west.lerp(corner, 0.29), 1.12], [west.lerp(corner, 0.63), 1.24],
			[corner.lerp(south, 0.26), 1.16], [corner.lerp(south, 0.78), 1.23]]:
		var at: Vector2 = pair[0]
		kit_chimney(at.x, at.y, ridge_y - 0.28, pair[1], MSZ_WALL, 0.91)
	for j in 4:
		var at := plan[0].lerp(plan[1], 0.22 + 0.16 * j)
		var crest := west.lerp(corner, 0.16 + 0.20 * j)
		var centre := at.lerp(crest, 0.38)
		kit_front(at, at + (plan[1] - plan[0]))
		var local := _local(centre)
		var slope := 3.7 / absf(_local(crest).y)
		var rise := slope * signf(local.y)
		kit_pitch_rooflight(Vector3(local.x, eave + 3.7 * 0.38, local.y),
				Vector2(0.95, 1.30), Vector2(0.0, rise), PAL_ALUMINIUM, PAL_GLASS_STEEL)
	_collide(ring)


## Blind stone arches wrap the square street glazing. The Traugutta row carries small gables;
## the yard has simpler hoods and the same three window levels.
func _msz_face(ring: PackedVector2Array, i: int, eave: float) -> void:
	var a := ring[i]
	var b := ring[(i + 1) % ring.size()]
	var out := _out(ring, a, b)
	var width := kit_front_out(a, b, out)
	kit_flat(0.0)  # Profile: public_dark
	var street := i in [0, 1]
	var traugutta := i in [13, 14, 16, 17]
	var base := MSZ_BASE if street or traugutta else MSZ_WALL.darkened(0.08)
	_wall(a, b, _g - 0.65, _g + 4.2, out, base)
	_wall(a, b, _g + 4.2, eave, out, MSZ_WALL)
	if width < 1.8:
		return
	kit_ledge(0.06, width - 0.06, _g - 0.34, 0.87, PAL_WARM_GRANITE, 0.10)
	kit_ledge(0.04, width - 0.04, _g + 4.15, 0.35, PAL_CREAM_STONE, 0.23)
	kit_ledge(0.08, width - 0.08, _g + 8.63, 0.14, PAL_CREAM_STONE, 0.12)
	kit_cornice(0.51, width - 0.51, eave - 0.37, PAL_CREAM_STONE, 0.37, 0.33)
	if street:
		kit_joints(0.04, width - 0.04, _g + 0.56, _g + 4.18, width, 0.48, base)
	var count := 9 if i == 13 else roundi(width / (2.44 if street else 3.35))
	var cols := kit_rhythm(0.13, width - 0.13, _asp_bay_weights(maxi(1, count)))
	for j in cols.size():
		var u: float = cols[j]
		var hw := clampf(width / (maxi(1, count) * 3.85), 0.47, 0.70)
		if street:
			var door := i == 0 and j == 8
			var foot := _g + (0.18 if door else 0.83)
			_arch_panel(_w(u, 0.0), _a, _b, hw + 0.28, foot, _g + 3.14,
					PAL_CREAM_STONE.darkened(0.09), 0.058, M_STONE)
			kit_face(0.10)
			if door:
				kit_door(u, foot, 2.83, hw, PAL_OAK, PAL_OAK)
			else:
				kit_shop_pane(u, foot + 0.08, _g + 2.87, hw, PAL_OAK, PAL_GLASS_STEEL)
			kit_face(0.0)
		elif traugutta:
			kit_casement(u, _g + 1.01, 2.47, hw, PAL_WHITE_STONE, PAL_GLASS_STEEL, Bars.CROSS, false)
		else:
			kit_panes([u], [_g + 1.01], 2.0 * hw, 2.47, PAL_GLASS_STEEL, 0.07)
		if street or i == 13:
			kit_tenement_window(u, _g + 5.10, 2.40, hw, PAL_WHITE_STONE, PAL_CREAM_STONE,
					Head.LEAN_BRACKET_HOOD if street else Head.GABLE, PAL_GLASS_STEEL, Bars.MULLION)
		else:
			kit_slot_window(u, _g + 5.10, _g + 7.50, hw, PAL_CREAM_STONE, PAL_GLASS_STEEL)
		kit_slot_window(u, _g + 9.28, _g + 11.12, hw * 0.93, PAL_WHITE_STONE, PAL_GLASS_STEEL)
