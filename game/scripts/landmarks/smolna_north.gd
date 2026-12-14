extends "res://scripts/landmarks/shared.gd"
## Parcels on the north side of Smolna, from No. 38's eastern party wall to the parking strip.
## Local u runs east along Smolna, v south toward the street. Dimensions are metres.
const SN_ORIGIN := Vector2(-140.7, 149.9)
const SN_ALONG := Vector2(0.9448, -0.3276)
const SN_SOUTH := Vector2(0.3276, 0.9448)
const SN_CLEAR := Color(0, 0, 0, 0)
const SN_FRAME := Color("#e5e3d8")
const SN_IRON := Color("#343434")
const SN_GLASS := Color("#455059")
const SN_COURT_GLASS := Color("#53595c")
const SN_SCHOOL := Color("#9f9a92")

## Each entry has its street or courtyard range first; joins meet edge to edge.
## Range rows are [footprint, eaves, rise, optional ground reference range].
const SN_RANGES := {
	"smolna_36": [
		[Rect2(0.0, -14.6, 25.1, 14.6), 12.8, 2.65],
		[Rect2(0.12, -29.0, 6.5, 14.4), 11.6, 1.45],
		[Rect2(19.5, -28.4, 5.6, 13.8), 11.6, 1.35],
		[Rect2(0.20, -32.0, 24.8, 3.6), 5.8, 0.65],
		[Rect2(5.0, -43.0, 14.6, 11.0), 4.8, 0.85],
	],
	"smolna_34": [
		[Rect2(25.1, -14.7, 25.0, 14.7), 16.4, 2.7],
		[Rect2(25.1, -27.9, 6.0, 13.2), 15.0, 2.75],
		[Rect2(43.4, -27.9, 6.7, 13.2), 14.8, 2.65],
		[Rect2(25.1, -32.4, 25.0, 4.5), 14.7, 1.75],
		[Rect2(29.9, -42.7, 14.4, 10.3), 14.9, 2.1],
	],
	"smolna_32": [
		[Rect2(50.1, -14.6, 25.0, 14.6), 16.5, 2.65],
		[Rect2(50.1, -32.0, 6.0, 17.4), 15.0, 2.6],
		[Rect2(68.1, -36.2, 6.9, 21.6), 15.9, 2.6],
		[Rect2(56.1, -32.0, 12.0, 4.6), 15.7, 1.7],
		[Rect2(55.2, -42.45, 13.75, 10.45), 16.25, 2.05],
	],
	"smolna_30": [
		[Rect2(75.1, -14.8, 43.5, 14.8), 20.4, 0.0],
		[Rect2(107.3, -36.1, 11.3, 21.3), 20.4, 0.0, 0],
		[Rect2(74.8, -36.1, 10.7, 21.3), 20.4, 0.0, 0],
		[Rect2(74.5, -54.65, 44.1, 18.55), 20.4, 0.0, 0],
		[Rect2(50.7, -54.65, 23.8, 12.25), 19.0, 0.0],
		[Rect2(25.9, -60.5, 24.8, 11.3), 8.2, 0.0],
		[Rect2(26.3, -66.0, 24.4, 5.5), 5.9, 0.0],
	],
	"smolna_20": [
		[Rect2(146.0, -73.7, 14.6, 14.15), 23.25, 3.0],
		[Rect2(160.6, -73.7, 9.85, 7.7), 21.8, 2.4],
	],
	"smolna_18": [
		[Rect2(146.85, -59.55, 14.8, 20.85), 23.4, 2.8],
		[Rect2(161.65, -47.85, 10.1, 9.15), 20.9, 2.2],
	],
	"smolna_16": [
		[Rect2(147.0, -38.7, 14.1, 20.65), 21.9, 2.4],
		[Rect2(161.1, -39.05, 11.45, 8.0), 18.45, 1.35],
	],
	"smolna_14": [
		[Rect2(147.9, -14.65, 26.55, 14.25), 21.6, 2.3],
		[Rect2(147.9, -18.05, 13.2, 3.4), 20.8, 0.9],
		[Rect2(167.5, -17.25, 6.7, 3.4), 19.9, 1.6],
	],
	"smolna_12": [
		[Rect2(174.45, -13.7, 20.45, 12.9), 21.75, 0.0],
		[Rect2(188.0, -30.8, 5.9, 17.1), 12.0, 0.0],
		[Rect2(172.75, -47.9, 20.05, 8.9), 10.1, 0.0],
		[Rect2(186.1, -61.1, 5.0, 13.2), 12.5, 0.0],
		[Rect2(185.45, -68.5, 5.3, 7.4), 14.0, 0.0],
	],
	"smolna_10": [
		[Rect2(194.9, -17.75, 9.8, 16.55), 27.8, 0.0],
		[Rect2(193.7, -35.8, 10.0, 18.05), 27.8, 0.0, 0],
		[Rect2(192.3, -45.7, 10.0, 9.9), 27.8, 0.0, 0],
		[Rect2(204.7, -17.85, 10.0, 15.0), 4.4, 0.0],
	],
}

const SN_LOOK := {
	"smolna_36": [Color("#b6b0a4"), Color("#d9d3c4"), Color("#515257"), "flats_warm"],
	"smolna_34": [Color("#d8d1b9"), Color("#f0e6cb"), Color("#56595c"), "flats_warm"],
	"smolna_32": [Color("#dfd7c3"), Color("#f1e9d2"), Color("#55585b"), "flats_warm"],
	"smolna_30": [SN_SCHOOL, Color("#c7c1b7"), Color("#565a60"), "public_dark"],
	"smolna_20": [Color("#bfb39c"), Color("#ded3bd"), Color("#656366"), "flats_warm"],
	"smolna_18": [Color("#d4c9b4"), Color("#efe4cd"), Color("#656262"), "flats_warm"],
	"smolna_16": [Color("#c6bba5"), Color("#e2d7c2"), Color("#606267"), "flats_warm"],
	"smolna_14": [Color("#e0d6c4"), Color("#f4ead4"), Color("#6c6a66"), "hotel_grid"],
	"smolna_12": [Color("#aba79c"), Color("#6a675f"), Color("#54595b"), "office_rows"],
	"smolna_10": [Color("#b2aca1"), Color("#d9d1c3"), Color("#6b605b"), "flats_warm"],
}

## Surveyed map outlines used as ownership zones, including the centres LoD2 tests for its runs.
## The zones cover court centres as well as buildings; the emitted volumes leave the courts open.
func _find_smolna_north() -> void:
	_find_smolna_parcel("smolna_36", [Vector2(-133.5, 126.8)])
	_find_smolna_parcel("smolna_34", [Vector2(-110.2, 118.7)])
	_find_smolna_parcel("smolna_32", [Vector2(-86.4, 110.7)])
	_find_smolna_parcel("smolna_30", [Vector2(-58.0, 92.7), Vector2(-96.9, 83.7), Vector2(-122.1, 83.4)])
	_find_smolna_parcel("smolna_20", [Vector2(-12.9, 35.6)])
	_find_smolna_parcel("smolna_18", [Vector2(-5.4, 53.3)])
	_find_smolna_parcel("smolna_16", [Vector2(-0.7, 70.7)])
	_find_smolna_parcel("smolna_14", [Vector2(8.8, 88.9)], "b299")
	_find_smolna_parcel("smolna_12", [Vector2(31.8, 81.1), Vector2(21.7, 51.3), Vector2(16.4, 27.2)])
	_find_smolna_parcel("smolna_10", [Vector2(45.1, 75.8), Vector2(54.4, 71.9)], "", [Vector2(36.5, 55.3)])


func _find_smolna_parcel(key: String, anchors: Array, photo_front := "", runs: Array = []) -> void:
	var zones: Array = []
	for at: Vector2 in anchors:
		var ring := _tallest_at(at)
		if ring.size() < 3:
			return
		zones.append(ring)
		# OSM suppression uses the vertex mean, which can fall in an open courtyard.
		var centre := _centre(ring)
		if not Geometry2D.is_point_in_polygon(centre, ring):
			zones.append(_square(centre, 0.35))
	for at: Vector2 in runs:
		zones.append(_square(at, 0.35))
	_add_site(key, zones)
	var pick_rings: Array[PackedVector2Array] = []
	for range_data: Array in SN_RANGES[key]:
		pick_rings.append(_sn_footprint(range_data[0]))
	sites[-1]["pick_rings"] = pick_rings
	if not photo_front.is_empty():
		sites[-1]["replaces_photo_front"] = photo_front


func _sn_point(u: float, v: float) -> Vector2:
	return SN_ORIGIN + SN_ALONG * u + SN_SOUTH * v


func _sn_footprint(r: Rect2) -> PackedVector2Array:
	return PackedVector2Array([
		_sn_point(r.position.x, r.end.y), _sn_point(r.end.x, r.end.y),
		_sn_point(r.end.x, r.position.y), _sn_point(r.position.x, r.position.y),
	])


## Keep eaves on connected school ranges level, while seating each shell on its own ground.
func _sn_masses(key: String, recesses := {}) -> Array[Vector2]:
	var look: Array = SN_LOOK[key]
	var levels: Array[Vector2] = []
	for range_data: Array in SN_RANGES[key]:
		var r: Rect2 = range_data[0]
		var ring := _sn_footprint(r)
		_g = _ground_under(ring)
		var base := levels[range_data[3]].x if range_data.size() == 4 else _g
		var top: float = base + range_data[1]
		var rise: float = range_data[2]
		var wall: Color = look[0]
		var roof: Color = look[2]
		if recesses.has(levels.size()):
			var face: Array = recesses[levels.size()]
			_sn_recessed_shell(ring, top, wall, roof if rise == 0.0 else SN_CLEAR, face[0], face[1])
		else:
			_prism(ring, _g - 0.8, top, wall, roof if rise == 0.0 else SN_CLEAR, M_STONE, M_STONE)
			_collide(ring)
		if rise > 0.0:
			kit_front(SN_ORIGIN, SN_ORIGIN + SN_ALONG)
			_hip(r.get_center().x, r.get_center().y, r.size.x * 0.5, r.size.y * 0.5, top, rise, roof)
		levels.append(Vector2(_g, top))
	return levels


enum Side { SOUTH, EAST, NORTH, WEST }


## A front can have multiple rectangular openings. Each cut gives the left and right jamb,
## head above ground, and depth. The collision ring follows the recessed walls at car height.
func _sn_recessed_shell(ring: PackedVector2Array, top: float, wall: Color, roof: Color,
		side: int, cuts: Array) -> void:
	var collision := PackedVector2Array()
	var base := _g - 0.8
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		collision.append(a)
		if i != side:
			_wall(a, b, base, top, _out(ring, a, b), wall)
			continue
		kit_front(a, b)
		var start := a
		var reveal := wall.darkened(0.17)
		for cut: Vector4 in cuts:
			var left := _w(cut.x, 0.0)
			var right := _w(cut.y, 0.0)
			var back_left := _w(cut.x, -cut.w)
			var back_right := _w(cut.y, -cut.w)
			var head := _g + cut.z
			_wall(start, left, base, top, _b, wall)
			_wall(left, right, head, top, _b, wall, cut.x)
			_wall(left, back_left, base, head, _a, reveal)
			_wall(back_left, back_right, base, head, _b, reveal.darkened(0.38))
			_wall(back_right, right, base, head, -_a, reveal)
			_quad(Vector3(left.x, head, left.y), Vector3(right.x, head, right.y),
					Vector3(back_right.x, head, back_right.y), Vector3(back_left.x, head, back_left.y),
					Vector3.DOWN, reveal)
			collision.append_array(PackedVector2Array([left, back_left, back_right, right]))
			start = right
		_wall(start, b, base, top, _b, wall, a.distance_to(start))
	if roof.a > 0.0:
		_cap(ring, top, roof)
	_collide(collision)


## Set the kit's outward direction and put heights on the same datum as the range's base.
func _sn_face(r: Rect2, side: int, ground: float, look: Array) -> float:
	_g = ground
	var corners := _sn_footprint(r)
	var width := kit_front(corners[side], corners[(side + 1) % 4])
	var profile: String = look[3]
	kit_night(profile)
	# Profile: flats_warm for tenements, hotel_grid for No. 14, office_rows/public_dark for work and school.
	kit_flat(6.0 if profile == "flats_warm" else 0.0)
	return width


func _sn_rows(sills: Array, base: float) -> Array:
	var rows: Array = []
	for sill: float in sills:
		rows.append(base + sill)
	return rows


## On private court walls, bare panes leave the roof and the party-wall steps legible.
func _sn_court(r: Rect2, side: int, ground: float, look: Array, sills: Array) -> void:
	var width := _sn_face(r, side, ground, look)
	if width < 3.0:
		return
	var bays := maxi(1, roundi(width / 3.8))
	kit_panes(_spread(0.4, width - 0.4, bays), _sn_rows(sills, ground), 1.15, 1.70,
			SN_COURT_GLASS, 0.05, look[3] != "public_dark")


func _sn_coping(r: Rect2, top: float, colour: Color) -> void:
	kit_ledge_ring(_sn_footprint(r), top - 0.10, 0.26, colour, 0.09)


func _sn_chimneys(r: Rect2, top: float, rise: float, count: int, colour: Color) -> void:
	kit_front(SN_ORIGIN, SN_ORIGIN + SN_ALONG)
	for k in count:
		var u := r.position.x + r.size.x * (float(k) + 0.6) / (float(count) + 0.25)
		var v := r.get_center().y + (0.6 if k % 2 == 0 else -0.45)
		kit_chimney(u, v, top + rise * 0.56 - 0.3, 1.2 + rise * 0.12, colour, 0.72)


func _sn_tenement(key: String, lower: Color, gate_bay: int, gable_bay: int,
		stone_runs: Array, iron_runs: Array) -> void:
	var ranges: Array = SN_RANGES[key]
	var look: Array = SN_LOOK[key]
	var street: Rect2 = ranges[0][0]
	var paired := gable_bay >= 0
	var west := key == "smolna_34"
	var width := street.size.x
	var rhythm := [1, 1, 1, 1, 1, 1, 1, 1] if paired else [1, 1, 1, 1, 1.12, 1, 1, 1, 1]
	var cols := kit_rhythm(0.38, width - 0.38, rhythm)
	var gate := cols[gate_bay]
	var hw := 1.25 if paired else 1.10
	var depth := 3.1 if west else 1.23
	var gate_head := 3.65 if paired else 3.5
	var levels := _sn_masses(key, {0: [Side.SOUTH, [Vector4(gate - hw, gate + hw, gate_head, depth)]]})
	_sn_face(street, Side.SOUTH, levels[0].x, look)
	var base := _g
	var top := levels[0].y
	var wall: Color = look[0]
	var trim: Color = look[1]
	var roof: Color = look[2]
	var band_top := 8.80 if paired else 4.65
	var plinth := lower.darkened(0.13)
	for span: Vector2 in [Vector2(0.025, gate - hw), Vector2(gate + hw, width - 0.025)]:
		_kquad(span.x, span.y, base - 0.08, base + 0.88, 0.055, plinth)
		_kquad(span.x, span.y, base + 0.88, base + gate_head, 0.055, lower)
		for y: float in [1.45, 2.02, 2.59, 3.16]:
			kit_shade(span.x, span.y, base + y, 0.055, lower, 0.084)
	_kquad(0.025, width - 0.025, base + gate_head, base + band_top, 0.055, lower)
	kit_ledge(0.04, width - 0.04, base + 4.52, 0.16, trim, 0.15)
	if paired:
		kit_ledge(0.04, width - 0.04, base + band_top, 0.22, trim, 0.21)
	kit_face(0.092)
	kit_casements(cols, [base + 1.38], 1.98, 0.66, SN_FRAME, SN_GLASS,
			Bars.TEE, true, trim, [Vector2i(gate_bay, 0)])
	kit_casements(cols, [base + 0.13], 0.43, 0.42, plinth.lightened(0.12), Color("#3d403e"),
			Bars.THIRDS if paired else Bars.NONE, false, SN_CLEAR, [Vector2i(gate_bay, 0)], false)
	kit_face(0.0)
	kit_ledge(gate - hw - 0.21, gate + hw + 0.21, base + gate_head, 0.24, trim, 0.18)
	_kquad(gate - 0.19, gate + 0.19, base + gate_head + 0.24, base + gate_head + 0.46,
			0.174, trim.lightened(0.10))
	if not west:
		kit_face(-depth + 0.055)
		var timber := Color("#392e29")
		for leaf: float in [-0.50, 0.50]:
			kit_door(gate + leaf * hw, base + 0.06, gate_head - 0.88, hw * 0.47, timber.lightened(0.22), timber)
			kit_ledge(gate + leaf * hw - 0.31, gate + leaf * hw + 0.31,
					base + 0.41, 1.69, timber.lightened(0.09), 0.077)
		kit_casement(gate, base + gate_head - 0.72, 0.50, hw * 0.88, timber,
				Color("#36383a"), Bars.MULLION, false, SN_CLEAR, false)
		kit_face(0.0)
	var upper_sills := [5.46, 9.37, 13.10] if paired else [5.35, 9.19]
	for bay in cols.size():
		for row in upper_sills.size():
			var head := Head.HOOD if row == 0 else Head.LINTEL
			if paired and row == 1 and absi(bay - gable_bay) == 1:
				head = Head.GABLE
			if not paired and bay in [gate_bay - 1, gate_bay, gate_bay + 1]:
				head = Head.GABLE if row == 0 else Head.HOOD
				if bay == gate_bay:
					kit_face(0.42)
			var sill: float = base + upper_sills[row]
			if paired and row == 0:
				kit_face(0.06)
			kit_tenement_window(cols[bay], sill, 2.03 if row < 2 else 1.84,
					0.68, SN_FRAME, trim, head, SN_GLASS)
			kit_face(0.0)
	for run: Vector2i in stone_runs:
		var u := cols[run.x]
		var half_span := 1.48 if paired else 1.22
		kit_balcony_run(u - half_span, u + half_span, base + upper_sills[run.y] - 0.36,
				Rail.STONE_BALUSTERS, trim.darkened(0.13), trim.darkened(0.10), 1.01)
		kit_shade(u - half_span, u + half_span, base + upper_sills[run.y] - 0.54, 0.31, wall, 0.084)
	for run: Vector2i in iron_runs:
		var u := cols[run.x]
		var floor_y: float = base + upper_sills[run.y] - 0.34
		kit_balcony_run(u - 1.14, u + 1.14, floor_y, Rail.PICKET, SN_IRON,
				trim.darkened(0.17), 1.13)
		kit_shade(u - 1.14, u + 1.14, floor_y - 0.18, 0.29, wall, 0.084)
		kit_ledge(u - 1.10, u + 1.10, floor_y - 0.32, 0.12, trim.darkened(0.19), 0.98)
	kit_shade(0.04, width - 0.04, top - 0.27, 0.20, wall)
	kit_cornice(0.54, width - 0.54, top - 0.10, trim, 0.23, 0.23)
	if paired:
		var ped_u := cols[gable_bay]
		# Seated on the cornice (its top is at top + 0.13): no sky slit under the pediment.
		kit_pediment(ped_u, 4.68, top + 0.11, 1.62, trim, roof, 0.42, trim.darkened(0.15))
		kit_curved_balcony_run(ped_u, base + 12.76, 0.95, 0.90, SN_IRON, trim.darkened(0.10))
		for bay in [gable_bay - 1, gable_bay, gable_bay + 1]:
			var edge := cols[bay] - 1.37
			kit_pilaster(edge, base + 8.97, top - 0.46, trim, 0.30, 0.18)
		var centre := Vector2(width - 3.08, width) if west else Vector2(0.0, 3.08)
		# Tie the coping to No. 34's eaves. The two parts start on their own roof levels.
		var west_eaves := top
		if not west:
			var west_range: Array = SN_RANGES["smolna_34"][0]
			west_eaves = _ground_under(_sn_footprint(west_range[0])) + float(west_range[1])
		var coping := west_eaves + 1.09
		var parapet_foot := minf(top + 0.10, coping - 0.34)
		kit_attic(centre.x, centre.y, parapet_foot, trim, coping - parapet_foot, Attic.WALL)
	else:
		kit_face(0.39)
		kit_wall(gate - 1.09, gate + 1.09, base + 4.55, top - 0.48, trim.darkened(0.13))
		kit_face(0.40)
		kit_ledge(gate - 1.28, gate + 1.28, base + 4.31, 0.20, trim, 0.13)
		kit_ledge(gate - 1.28, gate + 1.28, top - 0.64, 0.22, trim, 0.24)
		kit_face(0.0)
		kit_ledge(0.06, width - 0.06, top - 0.77, 0.22, Color("#9d6e59"), 0.025)
	for face: Vector2i in [Vector2i(0, Side.NORTH), Vector2i(1, Side.EAST),
			Vector2i(2, Side.WEST), Vector2i(3, Side.SOUTH), Vector2i(4, Side.NORTH)]:
		var sills := [1.15, 4.7, 8.25, 11.7] if paired else [1.1, 4.5, 8.0]
		if levels[face.x].y - levels[face.x].x < 7.0:
			sills = [1.05]
		_sn_court(ranges[face.x][0], face.y, levels[face.x].x, look, sills)
	for index in ranges.size():
		var r: Rect2 = ranges[index][0]
		_sn_chimneys(r, levels[index].y, ranges[index][2], 3 if index == 0 else 1, trim.darkened(0.2))


func _build_smolna_34(site: Dictionary) -> void:
	_sn_tenement(site["key"], Color("#b7ad87"), 4, 1,
			[Vector2i(1, 0), Vector2i(1, 1), Vector2i(6, 0)],
			[Vector2i(6, 1), Vector2i(6, 2)])


func _build_smolna_32(site: Dictionary) -> void:
	_sn_tenement(site["key"], Color("#b9ad89"), 4, 6, [],
			[Vector2i(1, 0), Vector2i(1, 1), Vector2i(1, 2), Vector2i(6, 0), Vector2i(6, 1)])


func _build_smolna_36(site: Dictionary) -> void:
	_sn_tenement(site["key"], Color("#cbc5bb"), 4, -1,
			[Vector2i(1, 0), Vector2i(1, 1), Vector2i(7, 0), Vector2i(7, 1)], [])


func _build_smolna_30(site: Dictionary) -> void:
	var key: String = site["key"]
	var ranges: Array = SN_RANGES[key]
	var look: Array = SN_LOOK[key]
	var street: Rect2 = ranges[0][0]
	var turn: Rect2 = ranges[1][0]
	var east_cols := kit_rhythm(0.62, 53.92, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1])
	var entry_bays := [7, 8, 9]
	var cuts: Array = []
	for bay: int in entry_bays:
		var u := east_cols[bay] - street.size.y
		cuts.append(Vector4(u - 1.19, u + 1.19, 3.95, 1.12))
	var levels := _sn_masses(key, {1: [Side.EAST, cuts]})
	var width := _sn_face(street, Side.SOUTH, levels[0].x, look)
	var sills := [2.08, 6.75, 11.11, 16.12]
	var cols := kit_rhythm(0.75, width - 0.65, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -1.23])
	# The plinth stops either side of the Smolna door so the leaf is not buried in it.
	kit_ledge(0.03, cols[1] - 1.09, _g - 0.10, 1.16, Color("#79746e"), 0.027)
	kit_ledge(cols[1] + 1.09, width - 0.03, _g - 0.10, 1.16, Color("#79746e"), 0.027)
	kit_casements(cols, _sn_rows(sills.slice(0, 3), _g), 2.65, 0.81, SN_FRAME, SN_GLASS,
			Bars.CROSS, true, SN_CLEAR, [Vector2i(1, 0)], false)
	kit_casements(cols, [_g + sills[3]], 1.37, 0.81, SN_FRAME, SN_GLASS,
			Bars.CROSS, true, SN_CLEAR, [], false)
	kit_door(cols[1], _g - 0.06, 3.28, 0.87, Color("#b9b2a7"), Color("#4e412f"))
	kit_casements(cols, [_g + 0.57], 0.38, 0.53, Color("#8b857b"), Color("#4c4a47"),
			Bars.GRID, false, SN_CLEAR, [Vector2i(1, 0)], false)
	kit_ledge(0.0, width, levels[0].y - 0.39, 0.19, look[1], 0.14)

	# The two teaching levels and the short top lights run through the tall pier frame.
	var east := Rect2(turn.position.x, ranges[3][0].position.y, turn.size.x, 54.65)
	width = _sn_face(east, Side.EAST, levels[0].x, look)
	var east_base := _g
	var entry_base := levels[1].x
	var stair := east_cols[11]
	for bay in east_cols.size():
		var u := east_cols[bay]
		for row in sills.size():
			if row == 0 and bay in entry_bays:
				continue
			var in_frame := bay in entry_bays
			var y: float = east_base + sills[row]
			kit_casement(u, y, 1.47 if row == 3 else 2.58, 0.90 if in_frame else 0.72,
					SN_FRAME, SN_GLASS, Bars.CROSS, true, SN_CLEAR, false)
			if bay == 11:
				kit_face(0.047)
				kit_crown_band(y + 0.46, y + 0.97, Color("#d7e8ff"), stair - 0.49, stair + 0.49)
				kit_face(0.0)
		if bay not in entry_bays:
			kit_casement(u, east_base + 0.56, 0.49, 0.49, Color("#8b857b"),
					Color("#41413e"), Bars.THIRDS, false, SN_CLEAR, false)
		else:
			kit_face(-1.02)
			kit_casement(u, entry_base + 0.15, 3.50, 1.10,
					Color("#51504b"), Color("#303334"), Bars.THIRDS, false, SN_CLEAR, false)
			kit_face(0.0)
	var left := east_cols[7] - 1.63
	var right := east_cols[9] + 1.63
	var pier: Color = look[1].darkened(0.11)
	for i in 4:
		var u := lerpf(left, right, float(i) / 3.0)
		kit_pilaster(u, entry_base + 4.27, levels[0].y - 0.51, pier, 0.44, 0.30)
		kit_wall(u - 0.23, u + 0.23, entry_base + 0.04, entry_base + 3.92, pier.darkened(0.19))
	kit_ledge(left - 0.28, right + 0.28, entry_base + 3.99, 0.52, pier, 0.76)
	kit_shade(left - 0.28, right + 0.28, entry_base + 3.97, 0.23, look[0], 0.09)
	kit_ledge(0.0, width, levels[0].y - 0.39, 0.19, look[1], 0.14)
	for face: Vector2i in [Vector2i(0, Side.NORTH), Vector2i(1, Side.WEST), Vector2i(2, Side.EAST),
			Vector2i(3, Side.SOUTH), Vector2i(3, Side.NORTH), Vector2i(4, Side.NORTH),
			Vector2i(4, Side.SOUTH), Vector2i(5, Side.SOUTH)]:
		var rows := [1.25, 4.1] if face.x >= 5 else sills
		_sn_court(ranges[face.x][0], face.y, levels[face.x].x, look, rows)
	# Parapets follow the exposed roof edges and the four inner court walls.
	for face: Vector2i in [Vector2i(0, Side.SOUTH), Vector2i(0, Side.EAST), Vector2i(0, Side.NORTH),
			Vector2i(1, Side.EAST), Vector2i(1, Side.WEST), Vector2i(2, Side.EAST), Vector2i(2, Side.WEST),
			Vector2i(3, Side.EAST), Vector2i(3, Side.NORTH), Vector2i(4, Side.NORTH),
			Vector2i(5, Side.SOUTH)]:
		width = _sn_face(ranges[face.x][0], face.y, levels[face.x].x, look)
		kit_attic(0.0, width, levels[face.x].y - 0.05, look[0], 0.46, Attic.WALL)
	for i in [0, 1, 3, 4]:
		_sn_chimneys(ranges[i][0], levels[i].y, 0.0, 3 if i == 3 else 2, look[0])

	# Small roof vents repeat in groups behind the Smolna parapet.
	kit_front(SN_ORIGIN, SN_ORIGIN + SN_ALONG)
	for u: float in [79.0, 87.2, 95.4, 103.6, 111.8]:
		for v: float in [-5.3, -7.4]:
			kit_chimney(u, v, levels[0].y - 0.06, 0.58, look[2].lightened(0.12), 0.52)


func _build_smolna_14(site: Dictionary) -> void:
	var key: String = site["key"]
	var ranges: Array = SN_RANGES[key]
	var look: Array = SN_LOOK[key]
	var street: Rect2 = ranges[0][0]
	var cols := kit_rhythm(0.55, street.size.x - 0.45, [1.3, 1.15, 1, 1, 1, 1, 1.1])
	var door := cols[4]
	var cuts := [Vector4(0.37, 3.34, 3.29, 0.74), Vector4(door - 1.08, door + 1.08, 3.48, 1.36)]
	var levels := _sn_masses(key, {0: [Side.SOUTH, cuts]})
	var width := _sn_face(street, Side.SOUTH, levels[0].x, look)
	var sills := [4.69, 8.15, 11.67, 15.17, 18.65]
	var trim: Color = look[1]
	var wall: Color = look[0]
	var foot := Color("#a59b8e")
	var glass := Color("#44464b")
	for span: Vector2 in [Vector2(3.35, door - 1.09), Vector2(door + 1.09, width - 0.04)]:
		kit_ledge(span.x, span.y, _g - 0.07, 0.79, foot, 0.055)
		kit_shade(span.x, span.y, _g + 3.75, 0.11, wall, 0.052)
	kit_face(-0.65)
	kit_ribbon(0.43, 3.27, _g + 0.17, 2.92, 0.68, Color("#544941"), glass)
	kit_face(-1.25)
	kit_ribbon(door - 1.01, door + 1.01, _g + 0.13, 3.10, 0.72, Color("#62574b"), glass)
	kit_face(0.02)
	kit_ledge(0.27, 3.44, _g + 3.27, 0.26, Color("#665e51"), 0.26)
	kit_ledge(door - 1.31, door + 1.31, _g + 3.48, 0.23, trim, 0.19)
	for side: float in [-1.0, 1.0]:
		var u := door + side * 0.88
		_kdiag(u, _g + 2.14, u + side * 0.55, _g + 3.73, 0.037, 0.28, SN_IRON)
		_kquad(u + side * 0.67 - 0.34, u + side * 0.67 + 0.34,
				_g + 2.73, _g + 3.44, 0.31, Color("#294777"))
		_kquad(u + side * 0.67 - 0.34, u + side * 0.67 + 0.34,
				_g + 2.73, _g + 3.04, 0.342, Color("#d9ba51") if side > 0.0 else Color("#263d6b"))
	kit_face(0.0)
	kit_casements(cols, [_g + 1.15], 2.06, 0.67, SN_FRAME, SN_GLASS, Bars.CROSS, true,
			trim, [Vector2i(0, 0), Vector2i(4, 0)])
	# The bay is continuous around the corner above the shop.
	kit_face(0.42)
	kit_wall(0.0, 4.74, _g + 4.22, levels[0].y - 0.37, wall)
	for bay in cols.size():
		kit_face(0.42 if bay == 0 else 0.0)
		for row in sills.size():
			kit_tenement_window(cols[bay], _g + sills[row], 1.90, 0.69, SN_FRAME, trim,
					Head.HOOD if row in [1, 2] else Head.LINTEL, SN_GLASS)
	kit_face(0.0)
	for row in [0, 1]:
		kit_balcony_run(-1.14, 4.80, _g + sills[row] - 0.32, Rail.STONE_BALUSTERS,
				trim.darkened(0.18), trim.darkened(0.12), 1.22)
	for row in [0, 1]:
		kit_balcony_run(cols[3] - 1.12, cols[3] + 1.12, _g + sills[row] - 0.33,
				Rail.PICKET, SN_IRON, trim.darkened(0.16), 0.82, wall)
	kit_ledge(0.02, width - 0.02, _g + 4.03, 0.21, trim, 0.18)
	kit_cornice(0.54, width - 0.54, levels[0].y - 0.20, trim, 0.28, 0.28)

	width = _sn_face(street, Side.WEST, levels[0].x, look)
	cols = kit_rhythm(0.22, width - 0.21, [1, 1, 1, 1.05, 1.2])
	kit_face(0.41)
	kit_wall(width - 4.10, width + 0.42, _g + 4.22, levels[0].y - 0.37, wall)
	for bay in cols.size():
		kit_face(0.41 if bay == 4 else 0.0)
		kit_casements([cols[bay]], _sn_rows(sills, _g), 1.89, 0.64, SN_FRAME, SN_GLASS, Bars.TEE)
	kit_face(0.0)
	kit_casements(cols, [_g + 1.17], 2.04, 0.64, SN_FRAME, SN_GLASS, Bars.CROSS)
	for row in [0, 1]:
		kit_balcony_run(width - 4.19, width - 0.015, _g + sills[row] - 0.32,
				Rail.STONE_BALUSTERS, trim.darkened(0.18), trim.darkened(0.12), 1.14)
	for row in [1, 2, 3]:
		kit_balcony_run(cols[1] - 0.97, cols[1] + 0.97, _g + sills[row] - 0.32,
				Rail.PICKET, SN_IRON, trim.darkened(0.16), 0.94, wall)
	kit_ledge(0.04, width, _g + 4.03, 0.21, trim, 0.15)
	kit_cornice(0.54, width - 0.54, levels[0].y - 0.20, trim, 0.28, 0.28)
	_sn_court(street, Side.NORTH, levels[0].x, look, sills)
	for i in ranges.size():
		_sn_chimneys(ranges[i][0], levels[i].y, ranges[i][2], 4 if i == 0 else 1, trim.darkened(0.22))


func _build_smolna_10(site: Dictionary) -> void:
	var key: String = site["key"]
	var ranges: Array = SN_RANGES[key]
	var look: Array = SN_LOOK[key]
	var levels := _sn_masses(key)
	var rows := [2.33, 5.53, 8.73, 11.93, 15.13, 18.33, 21.53, 24.73]
	var street: Rect2 = ranges[0][0]
	var width := _sn_face(street, Side.SOUTH, levels[0].x, look)
	var cols := kit_rhythm(0.40, width - 0.30, [1, -6])
	kit_casements(cols, _sn_rows(rows.slice(1), _g), 0.84, 0.39, SN_FRAME, SN_GLASS, Bars.MULLION)
	var shop_frame := Color("#37383b")
	var shop_glass := Color("#344047")
	kit_night("retail_podium")
	kit_curtain(0.11, width - 0.03, _g + 0.07, _g + 3.31, 2.30, 4.0, shop_glass, shop_frame, shop_frame)
	kit_ledge(0.02, width, _g + 3.29, 0.61, shop_frame, 0.24)
	var rhythms := [[1.16, 1, 1.12], [1, 1.19, 1, 1.19], [1, 1]]
	for i in 3:
		width = _sn_face(ranges[i][0], Side.EAST, levels[i].x, look)
		cols = kit_rhythm(0.21, width - 0.18, rhythms[i])
		var sills := _sn_rows(rows, levels[0].x)
		for bay in cols.size():
			var u := cols[bay]
			var end_run := i == 0 and bay == 0
			var narrow_run := (i == 0 and bay == 2) or (i == 1 and bay in [1, 3])
			var bay_rows := sills.slice(1) if i == 0 else sills
			kit_casements([u], bay_rows, 1.40, 1.73 if narrow_run else 1.78,
					SN_FRAME, SN_GLASS, Bars.THIRDS, false)
			if end_run or narrow_run:
				var hw := 1.74 if end_run else 0.62
				var shift := 0.60 if narrow_run else 0.0
				for y: float in sills.slice(1):
					kit_balcony_run(u - hw + shift, u + hw + shift, y - 0.48, Rail.SOLID,
							Color("#7b7670"), look[1].darkened(0.17), 0.93 if end_run else 0.72, look[0])
		kit_ledge(0.04, width - 0.04, levels[i].y - 0.20, 0.22, look[1], 0.08)
	for side in [Side.SOUTH, Side.EAST]:
		width = _sn_face(ranges[3][0], side, levels[3].x, look)
		kit_night("retail_podium")
		kit_curtain(0.04, width - 0.04, _g + 0.07, _g + 3.31, 2.15, 4.0, shop_glass, shop_frame, shop_frame)
		kit_ledge(0.01, width - 0.01, _g + 3.29, 0.61, shop_frame, 0.26)
	_sn_coping(Rect2(194.9, -17.75, 9.8, 16.55), levels[0].y, look[1])
	_sn_coping(Rect2(193.7, -35.8, 10.0, 18.05), levels[1].y, look[1])
	_sn_coping(Rect2(192.3, -45.7, 10.0, 9.9), levels[2].y, look[1])
	_sn_coping(ranges[3][0], levels[3].y, look[1])
	kit_front(SN_ORIGIN, SN_ORIGIN + SN_ALONG)
	_lbox(198.7, -26.7, 4.30, 4.11, levels[0].y - 0.04, levels[0].y + 1.22,
			look[1], M_STONE, look[2])


func _build_smolna_16(site: Dictionary) -> void:
	var key: String = site["key"]
	var ranges: Array = SN_RANGES[key]
	var look: Array = SN_LOOK[key]
	var street: Rect2 = ranges[0][0]
	var cols := kit_rhythm(0.48, street.size.y - 0.45, [1, 1.23, 1, 1.14, 1, 1.23, 1])
	var gate := cols[3]
	var levels := _sn_masses(key, {0: [Side.WEST, [Vector4(gate - 1.15, gate + 1.15, 3.59, 1.33)]]})
	var width := _sn_face(street, Side.WEST, levels[0].x, look)
	var upper := [5.00, 9.16, 13.30, 17.48]
	var trim: Color = look[1]
	var wall: Color = look[0]
	var skip: Array = []
	for bay in [1, 5]:
		for row in upper.size():
			skip.append(Vector2i(bay, row))
		var u := cols[bay]
		kit_face(0.64)
		_kbox(u - 1.18, u + 1.18, 0.015, 0.64, _g + 4.39, _g + 19.94, wall.lightened(0.08))
		kit_casements([u - 0.50, u + 0.50], _sn_rows(upper, _g), 2.00, 0.38,
				SN_FRAME, SN_GLASS, Bars.TEE)
		kit_ledge(u - 1.23, u + 1.23, _g + 19.94, 0.18, trim, 0.13)
		kit_face(0.0)
		kit_ledge(u - 1.20, u + 1.20, _g + 4.19, 0.21, trim, 0.70)
	kit_casements(cols, _sn_rows(upper, _g), 2.01, 0.62, SN_FRAME, SN_GLASS, Bars.CROSS,
			true, trim, skip)
	kit_casements(cols, [_g + 1.03], 2.16, 0.65, SN_FRAME, SN_GLASS,
			Bars.CROSS, true, trim, [Vector2i(3, 0)])
	kit_face(-1.22)
	kit_door(gate, _g + 0.05, 3.16, 1.04, trim.darkened(0.33), Color("#493e36"))
	kit_face(0.0)
	kit_ledge(gate - 1.30, gate + 1.30, _g + 3.59, 0.24, trim, 0.21)
	kit_ledge(0.03, gate - 1.16, _g - 0.12, 0.74, Color("#878178"), 0.045)
	kit_ledge(gate + 1.16, width - 0.03, _g - 0.12, 0.74, Color("#878178"), 0.045)
	kit_ledge(0.04, width - 0.04, _g + 4.00, 0.16, trim, 0.12)
	kit_cornice(0.53, width - 0.53, levels[0].y - 0.2, trim, 0.28, 0.24)
	_sn_court(street, Side.EAST, levels[0].x, look, upper)
	_sn_court(ranges[1][0], Side.SOUTH, levels[1].x, look, [1.1, 4.8, 8.4, 12.1, 15.8])
	for i in ranges.size():
		_sn_chimneys(ranges[i][0], levels[i].y, ranges[i][2], 3 if i == 0 else 2, trim.darkened(0.18))


func _build_smolna_12(site: Dictionary) -> void:
	var key: String = site["key"]
	var ranges: Array = SN_RANGES[key]
	var look: Array = SN_LOOK[key]
	var street: Rect2 = ranges[0][0]
	var door := street.size.x - 2.22
	var cuts := [Vector4(0.45, 4.18, 5.03, 2.16), Vector4(door - 1.58, door + 1.58, 3.42, 1.55)]
	var levels := _sn_masses(key, {0: [Side.SOUTH, cuts]})
	var width := _sn_face(street, Side.SOUTH, levels[0].x, look)
	var groups := kit_rhythm(0.55, width - 0.52, [1.65, 1.65, 1.65, 1, 1])
	var sill_heights := [1.18, 4.42, 8.12, 11.83, 15.58, 19.14]
	for j in sill_heights.size():
		var sill := _g + float(sill_heights[j])
		if j > 1:
			kit_face(0.20)
			kit_wall(0.05, width - 0.05, sill - 0.13, sill + 1.54, look[0])
		for group in groups.size():
			if (group == 0 and j < 2) or (group == 4 and j == 0):
				continue
			var u := groups[group]
			var half_width := 1.92 if group < 3 else 1.28
			var right := u + half_width
			if j < 2:
				right = minf(right, door - 1.58 - 0.12)  # stops short of the stair recess's jamb
			kit_ribbon(u - half_width, right, sill, 1.40,
					0.99, Color("#b9b4a4"), SN_GLASS)
		kit_face(0.0)
		if j > 1:
			kit_ledge(0.05, width - 0.05, sill - 0.34, 0.21, look[1], 0.49)
			kit_shade(0.05, width - 0.05, sill - 0.35, 0.22, look[0], 0.086)
	kit_face(-2.07)
	kit_door(2.315, _g + 0.02, 4.56, 1.80, Color("#514f4b"), Color("#3f4244"))
	kit_face(-1.45)
	kit_ribbon(door - 1.53, door + 1.53, _g + 0.73, 2.60, 0.91,
			Color("#615c55"), Color("#3e454a"))
	kit_face(0.0)
	for step in 4:
		_kbox(door - 1.48, door + 1.48, -1.49, 0.90 - float(step) * 0.36,
				_g + step * 0.18, _g + (step + 1) * 0.18, look[0].darkened(0.13))
	for offset: float in [-1.22, 1.22]:
		var u := street.position.x + door + offset
		kit_front(_sn_point(u, street.end.y + 0.80), _sn_point(u, street.end.y - 1.33))
		_kdiag(0.0, _g + 0.97, 1.0, _g + 1.57, 0.039, 0.0, SN_IRON)
		_kdiag(1.0, _g + 1.57, 2.10, _g + 1.57, 0.039, 0.0, SN_IRON)
		for post: Vector2 in [Vector2(0.04, 0.97), Vector2(1.04, 1.57), Vector2(2.00, 1.57)]:
			_kbox(post.x - 0.027, post.x + 0.027, -0.028, 0.028,
					_g + post.y - 0.80, _g + post.y, SN_IRON)
	_sn_face(street, Side.SOUTH, levels[0].x, look)
	kit_ledge(0.04, width - 0.04, _g + 6.54, 0.26, look[1], 0.57)
	kit_shade(0.04, width - 0.04, _g + 6.54, 0.19, look[0], 0.115)
	_sn_court(street, Side.NORTH, levels[0].x, look, [1.25, 4.8, 8.35, 12.0, 15.7, 19.25])
	for i in ranges.size():
		_sn_coping(ranges[i][0], levels[i].y, look[1])
	_sn_chimneys(street, levels[0].y, 0.0, 3, look[0])


func _build_smolna_20(site: Dictionary) -> void:
	var key: String = site["key"]
	var ranges: Array = SN_RANGES[key]
	var look: Array = SN_LOOK[key]
	var levels := _sn_masses(key)
	var width := _sn_face(ranges[0][0], Side.WEST, levels[0].x, look)
	var sills := [1.23, 4.72, 8.41, 12.08, 15.76, 19.42]
	var cols := kit_rhythm(0.55, width - 0.55, [1, 1, 1, 1.1])
	var skip := [Vector2i(2, 0), Vector2i(0, 4), Vector2i(1, 3), Vector2i(2, 5)]
	kit_casements(cols, _sn_rows(sills, _g), 2.0, 0.63, SN_FRAME, SN_GLASS, Bars.CROSS, true, SN_CLEAR, skip)
	kit_gateway(cols[2], _g + 0.03, 3.12, 0.96, look[1], false)
	kit_ledge(0.14, width - 0.14, _g + 3.98, 0.27, look[1], 0.21)
	kit_shade(0.13, width - 0.13, _g + 3.94, 0.28, look[0])
	kit_cornice(0.55, width - 0.55, levels[0].y - 0.32, look[1], 0.24, 0.27)
	_sn_court(ranges[0][0], Side.NORTH, levels[0].x, look, sills)
	_sn_court(ranges[1][0], Side.SOUTH, levels[1].x, look, [1.15, 4.75, 8.42, 12.08, 15.76])
	for i in ranges.size():
		_sn_chimneys(ranges[i][0], levels[i].y, ranges[i][2], 3 if i == 0 else 2, look[1].darkened(0.18))


func _build_smolna_18(site: Dictionary) -> void:
	var key: String = site["key"]
	var ranges: Array = SN_RANGES[key]
	var look: Array = SN_LOOK[key]
	var levels := _sn_masses(key)
	var width := _sn_face(ranges[0][0], Side.WEST, levels[0].x, look)
	var sills := [1.16, 4.83, 8.5, 12.17, 15.84, 19.51]
	var cols := kit_rhythm(0.45, width - 0.45, [1, 1, 1, 1.2, 1, 1.2])
	var skip := [Vector2i(1, 0)]
	for bay in [3, 5]:
		for i in range(1, sills.size()):
			skip.append(Vector2i(bay, i))
		kit_oriel(cols[bay], _g + 4.08, _g + 22.44, 1.22, look[1], SN_FRAME, SN_GLASS, 3.67, 0.88)
	kit_casements(cols, _sn_rows(sills, _g), 2.08, 0.67, SN_FRAME, SN_GLASS, Bars.CROSS, true, SN_CLEAR, skip)
	kit_gateway(cols[1], _g + 0.04, 3.18, 1.01, look[1], false)
	for y: float in [12.42, 16.09, 19.76]:
		for bay in [0, 1, 2, 4]:
			var u := cols[bay] + 1.09
			kit_ledge(u - 0.26, u + 0.26, _g + y, 1.65, Color("#905b51"), 0.033)
	for i in [1, 2]:
		kit_balcony_run(cols[0] - 1.01, cols[2] + 1.00, _g + sills[i] - 0.44,
				Rail.PICKET, SN_IRON, look[1], 0.78, look[0])
	for i in [3, 4, 5]:
		kit_balcony_run(cols[1] - 1.14, cols[1] + 1.14, _g + sills[i] - 0.43,
				Rail.PICKET, SN_IRON, look[1], 0.69, look[0])
	kit_ledge(0.10, cols[1] - 1.33, _g - 0.10, 0.75, Color("#77716b"), 0.067)
	kit_ledge(cols[1] + 1.33, width - 0.10, _g - 0.10, 0.75, Color("#77716b"), 0.067)
	kit_cornice(0.53, width - 0.53, levels[0].y - 0.25, look[1], 0.24, 0.28)
	_sn_court(ranges[0][0], Side.EAST, levels[0].x, look, sills)
	_sn_court(ranges[1][0], Side.NORTH, levels[1].x, look, [1.22, 4.68, 8.15, 11.63, 15.1, 18.6])
	for i in ranges.size():
		_sn_chimneys(ranges[i][0], levels[i].y, ranges[i][2], 4 if i == 0 else 2, look[1].darkened(0.15))
