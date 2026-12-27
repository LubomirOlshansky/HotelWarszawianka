extends "res://scripts/landmarks/shared.gd"
## Ministerstwo Finansów at Świętokrzyska 12. The mapped comb carries a flat roof on
## each wing and a raised entrance block between the south and garden courts.

const MF_ORIGIN := Vector2(-525.0, -362.0)
const MF_ALONG := Vector2(0.954, -0.300)
const MF_SOUTH := Vector2(0.300, 0.954)

## Corners of the 213-point OSM outline in map order. The small steps on the long
## walls are pilasters and are dressed separately from the walls and roof.
const MF_CORNERS := [
	0, 5, 23, 29, 32, 35, 39, 42, 45, 51, 52, 55, 68, 71, 72, 78, 81, 84, 89, 92,
	109, 116, 120, 123, 128, 131, 135, 142, 156, 158, 160, 163, 164, 173, 196, 205, 208,
]

# Heights over the low ground, checked against the LoD2 eaves and roof lifts.
const MF_STRING := 7.60
const MF_EAVE := 19.72
const MF_ROOF_STRIP := 21.10
const MF_NORTH_TOP := 22.12
const MF_SOUTH_TOP := 25.04

# Pink-beige base, light warm walls and two shades of flat roofing from the ortho.
const MF_SANDSTONE := Color("#d4bca4")
const MF_DECK := Color("#c8c7c2")
const MF_MEMBRANE := Color("#efeee9")
const MF_LIGHT := Color("#e8c59b")


func _find_mf() -> void:
	var outline := _landmark("Ministerstwo Finansów")
	if outline.size() < 3:
		return
	if outline.size() != 213 or not outline[0].is_equal_approx(Vector2(-517.1, -422.8)):
		push_error("mf: the mapped outline changed; check the façade corners against the new ring")
		return
	_add_site("mf", [outline])


## Ground stays with the map. Both the open courts and the enclosed garden have
## wall collision only at the walls.
func _build_mf(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	var outer := PackedVector2Array()
	for corner: int in MF_CORNERS:
		outer.append(outline[corner])

	_g = _ground_under(outline)
	_mode = M_STONE
	_o = MF_ORIGIN
	_a = MF_ALONG
	_b = MF_SOUTH

	# The LoD2 courtyard anchors, squared to the actual building lines. The south edge
	# is the back of the raised entrance block.
	var garden := _lpoly([[-31.55, -55.25], [11.45, -55.42], [9.44, -99.03], [-29.31, -99.16]])
	var entrance := kit_ccw(PackedVector2Array([outline[55], outline[68], garden[0], garden[1]]))
	var north := _lrect(Rect2(-28.1, -116.0, 36.4, 16.6))
	_mf_shell(outer, garden)
	_mf_roof(outer, garden, entrance, north)
	_mf_plant()
	_mf_elevations(outline, outer, garden)
	_collide(outer)
	_collide(garden)


## One exterior comb and four inward-facing walls around the garden.
func _mf_shell(outer: PackedVector2Array, garden: PackedVector2Array) -> void:
	var bottom := _g - 0.45
	var spring := _g + MF_STRING
	var eave := _g + MF_EAVE
	_prism(outer, bottom, spring, MF_SANDSTONE, Color.TRANSPARENT)
	_prism(outer, spring, eave, MF_WALL, Color.TRANSPARENT)
	kit_ledge_ring(outer, _g + 0.62, 0.30, PAL_WARM_GRANITE, 0.12)
	kit_ledge_ring(outer, spring - 0.18, 0.34, PAL_SANDSTONE, 0.25)
	kit_moulded_cornice_ring(outer, eave - 0.76, 0.76, 0.58, PAL_SANDSTONE, PAL_WHITE_STONE, MF_DECK, 0.0)

	for i in garden.size():
		var a := garden[i]
		var b := garden[(i + 1) % garden.size()]
		var inward := -_out(garden, a, b)
		_wall(a, b, bottom, spring, inward, MF_SANDSTONE)
		_wall(a, b, spring, eave, inward, MF_WALL)


## A low rim around each setback roof, and a second, higher flat strip following the wings.
func _mf_roof(outer: PackedVector2Array, garden: PackedVector2Array, entrance: PackedVector2Array,
		north: PackedVector2Array) -> void:
	var eave := _g + MF_EAVE
	var strip := _g + MF_ROOF_STRIP
	_cap_holes(outer, [garden], eave, MF_DECK)

	var coping := _ring_out(outer, -0.39)
	_prism(outer, eave, eave + 0.40, PAL_CREAM_STONE, Color.TRANSPARENT)
	for i in coping.size():
		var a := coping[i]
		var b := coping[(i + 1) % coping.size()]
		_wall(a, b, eave, eave + 0.40, -_out(coping, a, b), PAL_PALE_CONCRETE)
	_strip(coping, outer, eave + 0.40, PAL_WHITE_STONE)

	var inner := _ring_out(garden, 0.38)
	_prism(inner, eave, eave + 0.40, PAL_PALE_CONCRETE, Color.TRANSPARENT)
	for i in garden.size():
		var a := garden[i]
		var b := garden[(i + 1) % garden.size()]
		_wall(a, b, eave, eave + 0.40, -_out(garden, a, b), PAL_CREAM_STONE)
	_strip(garden, inner, eave + 0.40, PAL_WHITE_STONE)

	var light := _largest(Geometry2D.offset_polygon(outer, -3.2, Geometry2D.JOIN_MITER))
	var cut := _ring_out(garden, 2.9)
	_prism(light, eave, strip, MF_DECK, Color.TRANSPARENT)
	for i in cut.size():
		var a := cut[i]
		var b := cut[(i + 1) % cut.size()]
		_wall(a, b, eave, strip, -_out(cut, a, b), MF_DECK)
	_cap_holes(light, [cut], strip, MF_MEMBRANE)

	# The crossbars are wider roof decks. The southern crown adds the sixth storey.
	var north_top := _g + MF_NORTH_TOP
	_prism(north, eave + 0.41, north_top, PAL_PALE_CONCRETE, MF_MEMBRANE)
	kit_moulded_cornice_ring(entrance, _g + MF_SOUTH_TOP - 0.66, 0.66, 0.48,
			MF_SANDSTONE, PAL_WHITE_STONE, MF_DECK, 0.0)
	_prism(entrance, eave, _g + MF_SOUTH_TOP - 0.05, MF_SANDSTONE, Color.TRANSPARENT)
	_cap(entrance, _g + MF_SOUTH_TOP, MF_DECK)
	var deck := _lrect(Rect2(-28.8, -52.7, 37.4, 6.0))
	_prism(deck, _g + MF_SOUTH_TOP, _g + MF_SOUTH_TOP + 0.62, PAL_PALE_CONCRETE, MF_MEMBRANE)


## Lift heads sit at the crossbar junctions. Smaller vents cluster on the two
## higher decks and at the ends of the arms, as in the orthophoto.
func _mf_plant() -> void:
	var wing := _g + MF_ROOF_STRIP
	for u: float in [-44.7, 22.9]:
		_lbox(u, -47.9, 3.65, 2.0, wing, wing + 2.05, PAL_PALE_CONCRETE, M_STONE, MF_DECK)
		_lbox(u + 1.6, -47.9, 1.19, 1.42, wing + 2.05, wing + 2.33, MF_DECK, M_STONE, MF_MEMBRANE)
	for at: Vector2 in [Vector2(40.2, 21.9), Vector2(40.5, 25.4), Vector2(-55.9, -162.0),
			Vector2(-56.5, -145.5), Vector2(-37.6, -84.0), Vector2(16.7, -70.6),
			Vector2(33.0, -108.2), Vector2(36.0, -108.6)]:
		_lbox(at.x, at.y, 0.62, 0.62, wing, wing + 0.64, PAL_GREY_STONE, M_STONE, MF_MEMBRANE)
	var north := _g + MF_NORTH_TOP
	for u: float in [-24.9, -22.8, 5.1, 7.0]:
		_lbox(u, -105.5, 0.71, 0.86, north, north + 0.88, PAL_GREY_STONE, M_STONE, PAL_WHITE_STONE)
	var south := _g + MF_SOUTH_TOP
	_lbox(1.0, -43.9, 2.7, 0.79, south, south + 0.94, PAL_GREY_STONE, M_STONE, MF_MEMBRANE)
	for u: float in [-21.1, -15.3, -8.2, -3.8, 4.9, 6.5]:
		_lbox(u, -43.7, 0.52, 0.53, south, south + 0.62, PAL_GREY_STONE, M_STONE, MF_MEMBRANE)


## The front data follows MF_CORNERS. Counts include the wider three-light stair
## bays. A door index reserves its ground-floor bay and a drive takes both rows.
enum Front { RETURN, COURT, STREET, PAVILION }
const MF_FRONTS := {
	0: [5, -1, Front.RETURN],
	5: [22, 8, Front.STREET],
	29: [3, -1, Front.PAVILION],
	32: [9, -1, Front.PAVILION],
	39: [3, -1, Front.PAVILION],
	42: [5, -1, Front.COURT],
	45: [18, 8, Front.COURT],
	51: [5, -1, Front.COURT],
	71: [5, -1, Front.COURT],
	72: [18, 9, Front.COURT],
	78: [5, -1, Front.COURT],
	81: [3, -1, Front.PAVILION],
	89: [9, -1, Front.PAVILION],
	92: [22, 9, Front.STREET, 9],
	109: [3, -1, Front.STREET],
	120: [5, -1, Front.RETURN],
	123: [12, 5, Front.RETURN],
	128: [5, -1, Front.RETURN],
	135: [3, -1, Front.STREET],
	142: [22, 13, Front.STREET],
	156: [8, -1, Front.PAVILION, 4],
	160: [3, -1, Front.RETURN],
	163: [5, -1, Front.RETURN],
	164: [18, 9, Front.RETURN],
	196: [4, -1, Front.RETURN],
	205: [5, -1, Front.RETURN],
	208: [12, 5, Front.RETURN],
}

const MF_SILLS := [1.52, 4.79, 7.99, 12.90, 16.11]
const MF_OPENINGS := [1.95, 1.94, 3.81, 2.18, 2.04]
const MF_FRAME := Color("#67594b")
const MF_PANE := Color("#3f4c50")
const MF_RAIL := Color("#46584f")


## Walk the wall planes from the outline. Shallow joints, bevels and pilaster
## returns are blind; each bay on the long runs and the short ends is accounted for.
func _mf_elevations(outline: PackedVector2Array, outer: PackedVector2Array, garden: PackedVector2Array) -> void:
	kit_night("office_late")
	for i in outer.size():
		var a := outer[i]
		var b := outer[(i + 1) % outer.size()]
		var corner: int = MF_CORNERS[i]
		if not MF_FRONTS.has(corner) and corner != 55 and corner != 173:
			continue
		var width := kit_front_out(a, b, _out(outer, a, b))
		kit_flat(0.0)  # Profile: office_late
		if corner == 55:
			_mf_south_order(width)
		elif corner == 173:
			var first := (outline[174] - _o).dot(_a)
			var last := (outline[191] - _o).dot(_a)
			var lo := minf(first, last)
			var hi := maxf(first, last)
			_mf_regular(0.0, lo, 9, -1, Front.RETURN)
			_mf_north_order(lo, hi, false)
			_mf_regular(hi, width, 6, -1, Front.RETURN)
		else:
			var face: Array = MF_FRONTS[corner]
			_mf_regular(0.0, width, face[0], face[1], face[2], face[3] if face.size() > 3 else -1)
			if width > 10.0 and face[0] == 3:
				kit_proud_lesenes([0.43, width - 0.43], _g + MF_STRING + 0.20,
						_g + MF_EAVE - 0.78, 0.64, 0.26, PAL_WHITE_STONE)

	for i in garden.size():
		var a := garden[i]
		var b := garden[(i + 1) % garden.size()]
		var width := kit_front_out(a, b, -_out(garden, a, b))
		kit_flat(0.0)  # Profile: office_late
		if i == 2:
			_mf_north_order(0.4, width - 0.4, true)
		else:
			_mf_regular(0.0, width, 12, -1, Front.RETURN)
		if i == 0:
			_mf_attic(0.9, width - 0.9)


## Most openings are paired lights. At a stair bay the stone spacing broadens
## to a set of three. The rusticated courses sit under the upper plaster.
func _mf_regular(lo: float, hi: float, count: int, triple: int, kind: int, door := -1) -> void:
	var widths: Array[float] = []
	for bay in count:
		widths.append(1.45 if bay == triple else 1.0)
	var pitch := (hi - lo) / (float(count) + (0.45 if triple >= 0 else 0.0))
	var cols := kit_rhythm(lo + 0.48, hi - 0.48, widths)
	var street := kind >= Front.STREET
	var ashlar := MF_SANDSTONE.lightened(0.28)
	if door >= 0:
		var skip := 2.72 if door == triple else 1.04
		kit_joints(lo + 0.18, float(cols[door]) - skip, _g + 0.94, _g + MF_STRING - 0.21, 17.0, 1.26, ashlar)
		kit_joints(float(cols[door]) + skip, hi - 0.18, _g + 0.94, _g + MF_STRING - 0.21, 17.0, 1.26, ashlar)
	elif kind >= Front.COURT:
		var spacing := pitch if kind == Front.PAVILION else hi - lo
		kit_joints(lo + 0.18, hi - 0.18, _g + 0.94, _g + MF_STRING - 0.21, spacing, 1.26, ashlar)
	if kind >= Front.COURT:
		kit_shade(lo + 0.22, hi - 0.22, _g + MF_EAVE - 0.94, 0.19, MF_WALL)
	for bay in count:
		var u: float = cols[bay]
		var wide := bay == triple
		var hw := minf(pitch * 0.34, 1.13) * (1.40 if wide else 1.0)
		var leaves := [u - hw * 0.53, u, u + hw * 0.53] if wide else [u - hw * 0.55, u + hw * 0.55]
		var leaf_width := hw * (0.46 if wide else 0.82)
		for floor in 5:
			var y := _g + float(MF_SILLS[floor])
			var h: float = MF_OPENINGS[floor]
			if bay == door and (floor == 0 or (floor == 1 and wide)):
				continue
			if floor < 2 and kind != Front.RETURN:
				kit_panes(leaves, [y], leaf_width, h, MF_PANE, 0.073)
			elif floor == 2 and street and not wide:
				var trim := PAL_WHITE_STONE if kind == Front.PAVILION else Color.TRANSPARENT
				kit_french_balcony(u, y, h, hw, MF_FRAME, MF_RAIL, MF_PANE, trim)
			elif (floor == 2 and street) or (floor == 3 and kind == Front.PAVILION and count == 9):
				kit_casement(u, y, h, hw, MF_FRAME, MF_PANE, Bars.THIRDS if wide else Bars.MULLION, false)
			elif floor == 2 and kind == Front.COURT:
				kit_casement(u, y, h, hw, MF_FRAME, MF_PANE, Bars.NONE, true)
			elif floor >= 3 and street:
				kit_panes(leaves, [y], leaf_width * 1.08, h, MF_PANE, 0.073)
			else:
				kit_panes([u], [y], hw * 1.84, h, MF_PANE, 0.073)
	if door >= 0:
		var u: float = cols[door]
		if door == triple:
			kit_gateway(u, _g + 0.27, 6.76, 2.34, PAL_SANDSTONE, false)
		else:
			kit_door(u, _g + 0.64, 2.88, 0.92, PAL_SANDSTONE, PAL_OAK)


## Four fluted piers and three window fields below the south attic. The middle
## field has the three glass doors of the main entrance.
func _mf_south_order(width: float) -> void:
	var axes := [1.18, width * 0.343, width * 0.657, width - 1.18]
	kit_fluted_lesenes(axes, _g + 5.05, _g + 20.08, 2.28, PAL_WHITE_STONE, 4, 1.12, PAL_SANDSTONE)
	kit_ledge(0.35, width - 0.35, _g + 20.10, 0.45, PAL_WHITE_STONE, 0.82)
	for field in 3:
		var lo: float = axes[field] + 1.73
		var hi: float = axes[field + 1] - 1.73
		var centres := kit_rhythm(lo, hi, [1, 1, 1])
		for u: float in centres:
			for floor in range(1 if field == 1 else 0, 5):
				var y := _g + float(MF_SILLS[floor])
				var h: float = MF_OPENINGS[floor]
				if floor == 2:
					kit_french_balcony(u, y, h, 0.91, MF_FRAME, MF_RAIL, MF_PANE, PAL_WHITE_STONE)
				elif field != 1 or floor > 1:
					kit_casement(u, y, h, 0.85, MF_FRAME, MF_PANE, Bars.MULLION, true)
		_mf_attic(lo, hi)

	_mf_portal(width, float(axes[1]) + 1.73, float(axes[2]) - 1.73)
	kit_face(-0.45)
	kit_railing(0.9, width - 0.9, _g + MF_SOUTH_TOP, _g + MF_SOUTH_TOP + 0.75, PAL_PALE_CONCRETE, 2.25, 0.10)
	kit_face(0.0)


## The stone flight belongs to the entrance. The three door leaves have their
## own warm glass and short lamps below the relief panels.
func _mf_portal(width: float, lo: float, hi: float) -> void:
	var mid := width * 0.5
	var foot := _w(mid, 4.75)
	var top := _w(mid, 2.15)
	var foot_y: float = map.terrain_height(foot.x, foot.y)
	var landing := foot_y + 0.82
	kit_stair_flight(foot, top, foot_y, landing, 18.4, 5, PAL_WARM_GRANITE, StairSide.CLOSED, StairSide.CLOSED)
	_prism(_rect(mid, 1.05, 9.2, 1.10), foot_y - 0.29, landing,
			PAL_WARM_GRANITE, PAL_PALE_CONCRETE)
	# The flight stops a car like the wall behind it: five steps would lift it to the doors.
	_collide(PackedVector2Array([_w(mid - 9.2, 0.0), _w(mid - 9.2, 4.2), _w(mid + 9.2, 4.2), _w(mid + 9.2, 0.0)]), false)
	for u: float in kit_rhythm(lo, hi, [1, 1, 1]):
		kit_door(u, landing, 3.32, 1.30, PAL_WHITE_STONE, MF_FRAME)
		kit_face(0.08)
		kit_curtain_grid(u - 1.18, u + 1.18, [landing + 0.25, landing + 2.67, landing + 3.23],
				2, MF_PANE, MF_FRAME, [], M_PAVILION + 0.90625, 0.11, 0.14, true)
		kit_edge_line(Vector2(u - 0.18, landing + 3.72), Vector2(u + 0.18, landing + 3.72), MF_LIGHT, 0.10)
		kit_face(0.0)
		kit_proud_block(u - 1.26, u + 1.26, 0.19, landing + 3.87, landing + 5.21, PAL_SANDSTONE, 1)
	kit_letters("MINISTERSTWO FINANSÓW", mid, landing + 5.48, 0.52, PAL_BRONZE, M_STONE, true)


## The north order has two large bands above its square lower openings.
## The garden side keeps the taller openings at the foot of its pilasters.
func _mf_north_order(lo: float, hi: float, garden_side: bool) -> void:
	var span := hi - lo
	var axes := [lo + 0.85, lo + span / 3.0, hi - span / 3.0, hi - 0.85]
	var shaft := _g + (5.30 if garden_side else 7.69)
	if not garden_side:
		kit_proud_lesenes(axes, _g + 0.46, shaft, 1.59, 0.92, MF_SANDSTONE)
		for u: float in axes:
			_collide(PackedVector2Array([_w(u - 0.795, 0.0), _w(u - 0.795, 0.92),
					_w(u + 0.795, 0.92), _w(u + 0.795, 0.0)]), false)
	kit_fluted_lesenes(axes, shaft, _g + MF_EAVE - 0.62, 1.34, PAL_WHITE_STONE, 0, 0.82)
	var upper := [_g + 13.36, _g + 16.30] if garden_side else [_g + 14.95]
	for field in 3:
		var a: float = axes[field] + 1.16
		var b: float = axes[field + 1] - 1.16
		var cols := kit_rhythm(a, b, [1, 1, 1])
		for u: float in cols:
			kit_panes([u], [_g + 1.52], 1.35, 1.94, MF_PANE, 0.073)
			kit_panes([u], [_g + 5.02], 1.34, 4.14 if garden_side else 2.0, MF_PANE, 0.073)
			kit_casement(u, _g + (9.94 if garden_side else 8.25), 2.75 if garden_side else 4.64,
					0.68, MF_FRAME, MF_PANE, Bars.NONE, false)
			kit_panes([u], upper, 1.33, 1.91 if garden_side else 2.58, MF_PANE, 0.073)


## Short attic lights are closely spaced and split into three sets on the main front.
func _mf_attic(lo: float, hi: float) -> void:
	var widths: Array[int] = [1, 1, 1, 1, 1, 1, 1]
	if hi - lo > 20.0:
		widths = [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]
	kit_panes(kit_rhythm(lo, hi, widths), [_g + 21.45], 0.74, 1.38, MF_PANE, 0.075)
