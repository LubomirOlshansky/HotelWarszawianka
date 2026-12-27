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
}

## Smolna 10 (the reel's second building): one straight slab, not three stepped ones. Rings run
## south-west, south-east, north-east, north-west, so an edge's index is its `Side`.
const S10_SLAB: PackedVector2Array = [Vector2(43.5, 85.0), Vector2(52.3, 81.1), Vector2(35.3, 40.4), Vector2(26.0, 44.2)]
## The one-storey shop in front of the slab's southern 16 m.
const S10_SHOP: PackedVector2Array = [Vector2(52.12, 80.6), Vector2(61.9, 76.7), Vector2(55.9, 62.3), Vector2(46.1, 66.2)]
## The east front's grid, for the windows here and for the reel's lights: window centres in metres
## north of the south-east corner, the first flat's sill and the storey height over the slab's
## lowest ground. Column 0 of the reel is the corner balcony stack, eight storeys high.
const S10_COLS: Array[float] = [6.62, 12.0, 18.2, 23.75, 29.9, 35.5, 41.6]
const S10_STACKS: Array[float] = [14.75, 26.5, 38.25]
const S10_SILL := 5.85
const S10_STOREY := 2.66
const S10_FLOORS := 8
const S10_TOP := 27.8
## The corner balconies glazed in by their owners, counted from the lowest.
const S10_GLAZED: Array[int] = [0, 2, 4, 6, 7]
const S10_WALL := Color("#bfbeb7")
const S10_COPING := Color("#e4e1d7")
const S10_ROOF := Color("#5d5250")
const S10_FASCIA := Color("#45454a")
const S10_RED := Color("#d5333c")
## The stair and lift room on the roof, in the east front's frame (north of the corner, back from the face).
const S10_ROOM := Rect2(13.5, -9.22, 9.6, 8.0)
const S10_ROOM_H := 2.3
const S10_VENTS: Array[Vector2] = [Vector2(7.5, -6.6), Vector2(28.0, -6.4), Vector2(36.5, -6.4)]
const S10_FLAT := 5.9
const S10_RAIL := Color("#8fa0a2")
const S10_SHOP_GLASS := Color("#4b5a63")
const S10_FILM := Color("#8c7440")
const S10_LETTER := Color("#f3f1ea")
const S10_STEP := Color("#a9a7a1")
const S10_EAVES := 0.9
const S10_FASCIA_LOW := 3.55
const S10_FASCIA_TOP := 4.9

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
	for range_data: Array in SN_RANGES.get(key, []):
		pick_rings.append(_sn_footprint(range_data[0]))
	if key == "smolna_10":
		pick_rings.assign([S10_SLAB, S10_SHOP])
		# The canopy, the steps and the sign stand past the mapped outline.
		sites[-1]["box"] = sites[-1]["box"].grow(1.5)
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


## Smolna 10: a plain 1960s slab with its flats facing the car park and a gym in the low shop that
## wraps its corner. The long back is a real windowless party wall. Every window, balcony and sign
## stands on the S10_* grid so that the reel's lights can address it by column and storey.
func _build_smolna_10(_site: Dictionary) -> void:
	var look: Array = [S10_WALL, S10_COPING, S10_ROOF, "flats_warm"]
	kit_reel_site("smolna_10")
	_g = _ground_under(S10_SLAB)
	var base := _g
	var top := base + S10_TOP
	_prism(S10_SLAB, base - 0.8, top - 0.45, S10_WALL, S10_ROOF, M_STONE, M_STONE)
	_collide(S10_SLAB)
	_s10_parapet(top)
	var sills: Array[float] = []
	for storey in S10_FLOORS:
		sills.append(base + S10_SILL + S10_STOREY * storey)
	_s10_front(Side.EAST, base, look)
	for storey in S10_FLOORS:
		var sill := sills[storey]
		for bay in S10_COLS.size():
			var u := S10_COLS[bay]
			kit_reel_tag("east", storey + 1, bay + 1)
			kit_home_window(u, sill, 1.27, 1.60, [1, 1, 1, 1], SN_FRAME, SN_GLASS, -1.0, HomeLight.AUTO, true)
	# The six upper flats of each middle pair have a small balcony and its door beside the window.
	for u: float in S10_STACKS:
		for storey in range(2, S10_FLOORS):
			var deck := sills[storey] - 0.86
			kit_reel_tag("east_door", storey + 1, 2 * S10_STACKS.find(u) + 2)
			kit_home_window(u - 0.35, deck + 0.10, 1.86, 0.40, [1], SN_FRAME, SN_GLASS)
			kit_balcony_run(u - 0.80, u + 0.80, deck, Rail.GLASS, S10_RAIL, S10_WALL.darkened(0.22), 0.95, S10_WALL)
	_s10_corner_stack(sills, look)
	_s10_street_side(base, sills, look)
	_s10_yard_sides(base, sills, look)
	_s10_shop(base)
	kit_reel_site("")


## One of the slab's fronts with its night profile, heights on the slab's own datum.
func _s10_front(side: int, base: float, look: Array) -> float:
	_g = base
	var width := kit_front(S10_SLAB[side], S10_SLAB[(side + 1) % 4])
	kit_night(look[3])
	kit_flat(S10_FLAT)
	return width


## A raised kerb round the roof, the stair and lift room and the vents.
func _s10_parapet(top: float) -> void:
	var inner := PackedVector2Array(_ring_out(S10_SLAB, -0.32))
	for side in 4:
		var next := (side + 1) % 4
		_wall(S10_SLAB[side], S10_SLAB[next], top - 0.45, top, _out(S10_SLAB, S10_SLAB[side], S10_SLAB[next]), S10_WALL)
		_wall(inner[next], inner[side], top - 0.45, top, -_out(S10_SLAB, S10_SLAB[side], S10_SLAB[next]), S10_WALL.darkened(0.12))
	_strip(inner, S10_SLAB, top, S10_COPING)
	kit_front(S10_SLAB[Side.EAST], S10_SLAB[Side.NORTH])
	var room := _lrect(S10_ROOM)
	_prism(room, top - 0.45, top + S10_ROOM_H, S10_WALL, S10_ROOF, M_STONE, M_STONE)
	kit_ledge_ring(room, top + S10_ROOM_H - 0.18, 0.22, S10_COPING, 0.07)
	for vent: Vector2 in S10_VENTS:
		_kbox(vent.x - 2.1, vent.x + 2.1, vent.y - 0.32, vent.y + 0.32, top - 0.45, top + 0.62, S10_WALL.darkened(0.08))


## The corner flats' deep balconies: plaster parapets, most of them glazed in later.
func _s10_corner_stack(sills: Array[float], look: Array) -> void:
	var from := 0.06
	var to := 3.42
	var depth := 1.10
	var base := _g
	for storey in S10_FLOORS:
		var deck := sills[storey] - 0.86
		_s10_front(Side.EAST, base, look)
		_kquad(from, to, deck, deck + 2.42, 0.03, S10_WALL.darkened(0.45))
		kit_reel_tag("east", storey + 1, 0)
		if storey not in S10_GLAZED:
			kit_face(0.03)
			kit_home_window((from + to) * 0.5, deck + 0.95, 1.35, 1.42, [1, 1, 1, 1], SN_FRAME, SN_GLASS)
			kit_face(0.0)
		kit_balcony_run(from, to, deck, Rail.SOLID, S10_WALL.darkened(0.05), S10_WALL.darkened(0.16), depth)
		if storey not in S10_GLAZED:
			continue
		var low := deck + 1.09
		var high := deck + S10_STOREY - 0.24
		var rank := _hash01(float(storey) * 3.3, 7.1)
		var light: HomeLight = [HomeLight.OPEN, HomeLight.SIDES, HomeLight.OPEN, HomeLight.DRAWN, HomeLight.SIDES][S10_GLAZED.find(storey)]
		kit_face(depth - 0.06)
		kit_home_window((from + to) * 0.5, low, high - low, (to - from) * 0.5 - 0.09, [1, 1, 1, 1, 1], SN_FRAME, SN_GLASS, rank, light, false, rank)
		# The enclosure's ends, seen along the street and from the car park.
		var out := _b
		var south_end := _w(from + 0.05, 0.0)
		var north_end := _w(to - 0.05, 0.0)
		kit_reel_tag("east_ends", storey + 1, 0)
		for end: Array in [[south_end, south_end + out * (depth - 0.03)], [north_end + out * (depth - 0.03), north_end]]:
			kit_front(end[0], end[1])
			kit_home_window((depth - 0.03) * 0.5, low, high - low, depth * 0.5 - 0.14, [1], SN_FRAME, SN_GLASS, rank, light, false, rank)
		if storey == S10_FLOORS - 1:
			_s10_front(Side.EAST, base, look)
			_kbox(from, to, 0.01, depth + 0.02, high + 0.07, high + 0.19, S10_WALL.darkened(0.12))
	_s10_front(Side.EAST, base, look)


## The narrow end on Smolna: one column of small stair windows over a dark shop with grey steps.
func _s10_street_side(base: float, sills: Array[float], look: Array) -> void:
	var width := _s10_front(Side.SOUTH, base, look)
	for storey in S10_FLOORS:
		kit_reel_tag("south", storey + 1, 0)
		kit_home_window(1.95, sills[storey], 0.82, 0.36, [1], SN_FRAME, SN_GLASS)
	var low := base + 0.75
	var high := base + S10_FASCIA_LOW
	kit_ledge(0.04, width, base - 0.6, 1.2, Color("#a5a199"), 0.10)
	_kquad(0.04, width, base + 0.6, high, 0.03, S10_FASCIA.lightened(0.06))
	kit_face(0.03)
	kit_reel_tag("shop_street", 0, 0)
	kit_curtain_grid(2.75, 5.55, [low + 0.12, low + 1.95, high - 0.12], 2, S10_SHOP_GLASS, S10_FASCIA.darkened(0.25),
			[Vector2i(0, 0), Vector2i(1, 0)], pack_pane(0, 0.0, HOME_PALE), 0.09, 0.10, false, pack_pane(0, 0.0, HOME_AMBER))
	kit_curtain_grid(7.05, 8.35, [low + 0.05, low + 1.95, high - 0.12], 1, S10_FILM, S10_FASCIA.darkened(0.25),
			[], pack_pane(0, 0.0, HOME_PALE), 0.09, 0.10, false, pack_pane(0, 0.0, HOME_AMBER))
	_kquad(7.12, 8.28, low + 0.12, low + 1.88, 0.12, S10_FILM, M_LAMP)
	kit_face(0.0)
	kit_ledge(0.02, width, base + S10_FASCIA_LOW, S10_FASCIA_TOP - S10_FASCIA_LOW, S10_FASCIA, 0.24)
	kit_face(0.24)
	kit_reel_tag("sign_street", 0, 0)
	kit_letters("FRYZJER  SAUNA", width * 0.5, base + S10_FASCIA_LOW + 0.42, 0.54, S10_LETTER, M_LAMP, true)


## The north end's two columns of windows, and the dark ground floor behind the shop.
func _s10_yard_sides(base: float, sills: Array[float], look: Array) -> void:
	_s10_front(Side.NORTH, base, look)
	for storey in S10_FLOORS:
		kit_reel_tag("north", storey + 1, 0)
		kit_home_window(1.75, sills[storey], 1.27, 0.72, [1, 1], SN_FRAME, SN_GLASS)
		kit_reel_tag("north", storey + 1, 1)
		kit_home_window(6.7, sills[storey], 1.27, 0.55, [1], SN_FRAME, SN_GLASS)
	var width := _s10_front(Side.EAST, base, look)
	_kquad(16.6, width, base - 0.1, base + 4.3, 0.03, S10_FASCIA.lightened(0.2))
	for bay in range(2, S10_COLS.size()):
		kit_reel_tag("east", 0, bay + 1)
		kit_face(0.03)
		kit_home_window(S10_COLS[bay], base + 2.2, 1.35, 1.60, [1, 1, 1, 1], SN_FRAME, SN_GLASS)
	kit_face(0.0)


## The corner shop: a pale plinth, dark-framed display glass, a deep recessed entrance beside the
## slab, and a heavy sign band that overhangs the pavement on both streets. The glass is lit all
## night in the homes' two warm tones: the pavilion glass burns out to plain white.
func _s10_shop(base: float) -> void:
	_g = base
	var low := base + 0.52
	var high := base + S10_FASCIA_LOW
	var frame := S10_FASCIA.darkened(0.22)
	var door_end := 3.55
	# The body, with the entrance cut back into its south side.
	var south := (S10_SHOP[1] - S10_SHOP[0]).normalized()
	var inward := (S10_SHOP[2] - S10_SHOP[1]).normalized()
	var body := PackedVector2Array([S10_SHOP[0] + inward * 2.1, S10_SHOP[0] + inward * 2.1 + south * door_end,
			S10_SHOP[0] + south * door_end, S10_SHOP[1], S10_SHOP[2], S10_SHOP[3]])
	_prism(body, _ground_under(S10_SHOP) - 0.8, high + 0.05, S10_WALL.darkened(0.08), SN_CLEAR, M_STONE)
	_collide(S10_SHOP)  # The whole block: the entrance recess is for people, not cars.
	# South: the entrance, three display bays, the lit steps.
	var width := kit_front(S10_SHOP[0], S10_SHOP[1])
	kit_reel_tag("shop_entrance", 0, 0)
	_kquad(0.0, door_end, base + 0.75, high, -2.06, S10_FASCIA)
	_kquad(door_end, door_end + 0.45, base + 0.5, high, 0.035, S10_FASCIA)
	kit_front(_w(door_end, -2.1), _w(door_end, 0.0))
	_kquad(0.0, 2.1, base + 0.75, high, 0.035, S10_FASCIA)
	kit_front(S10_SHOP[0], S10_SHOP[1])
	kit_face(-2.03)
	kit_curtain_grid(0.35, door_end - 0.2, [base + 0.78, base + 2.95, high - 0.06], 3, S10_SHOP_GLASS, frame,
			[], pack_pane(0, 0.0, HOME_PALE), 0.10, 0.12, false, pack_pane(0, 0.0, HOME_AMBER))
	kit_face(0.0)
	kit_reel_tag("shop_south", 0, 0)
	kit_curtain_grid(door_end + 0.45, width - 0.06, [low, base + 2.42, high], 3, S10_SHOP_GLASS, frame,
			[Vector2i(2, 0), Vector2i(4, 0), Vector2i(5, 0), Vector2i(1, 1), Vector2i(4, 1)], pack_pane(0, 0.0, HOME_PALE), 0.12, 0.13, false, pack_pane(0, 0.0, HOME_AMBER))
	_s10_posters(door_end + 0.45, width - 0.06, 3, base, [Color("#2f8f9c"), Color("#b5486b"), SN_CLEAR])
	_kbox(0.0, door_end, -2.1, 0.02, base - 0.9, base + 0.75, S10_STEP)
	kit_stair_flight(_w(door_end * 0.5, 1.72), _w(door_end * 0.5, 0.02), _s10_ground(_w(door_end * 0.5, 1.72)), base + 0.75,
			door_end - 0.2, 5, S10_STEP, StairSide.CLOSED, StairSide.CLOSED)
	_s10_rails(base, door_end)
	# East: five display bays facing the car park, the far three behind ochre film. North: a plain service wall with one window.
	width = kit_front(S10_SHOP[1], S10_SHOP[2])
	kit_reel_tag("shop_east", 0, 0)
	kit_curtain_grid(0.06, width - 0.25, [low, base + 2.42, high], 5, S10_SHOP_GLASS, frame,
			[Vector2i(1, 1), Vector2i(4, 1)], pack_pane(0, 0.0, HOME_PALE), 0.12, 0.13, false, pack_pane(0, 0.0, HOME_AMBER))
	_s10_posters(0.06, width - 0.25, 5, base, [Color("#8f86c4"), Color("#b5486b"), SN_CLEAR, SN_CLEAR, SN_CLEAR])
	kit_reel_tag("posters", 0, 2)
	for k in range(2, 5):
		var bay := (width - 0.31) / 5.0
		_kquad(0.06 + bay * k + 0.09, 0.06 + bay * (k + 1) - 0.09, base + 0.61, base + 2.34, 0.09, S10_FILM, M_LAMP)
	_s10_sign(base)


## The gym's window posters, backlit after dark: a plain colour with a pale band and a figure's bar
## bell, no brand. One per bay from u0 to u1; a clear colour leaves the bay's glass open.
func _s10_posters(u0: float, u1: float, bays: int, base: float, colours: Array[Color]) -> void:
	var bay := (u1 - u0) / bays
	for k in bays:
		if colours[k].a == 0.0:
			continue
		var c := u0 + bay * (k + 0.5)
		var hw := bay * 0.5 - 0.17
		kit_reel_tag("posters", 0, k)
		_kquad(c - hw, c + hw, base + 0.68, base + 2.28, 0.09, colours[k].darkened(0.25), M_LAMP)
		_kquad(c - hw * 0.62, c + hw * 0.62, base + 1.50, base + 1.60, 0.12, S10_LETTER.darkened(0.15), M_LAMP)
		for end: float in [-0.62, 0.62]:
			_kquad(c + hw * end - 0.13, c + hw * end + 0.13, base + 1.27, base + 1.83, 0.145, S10_LETTER.darkened(0.15), M_LAMP)


## Steel handrails either side of the entrance steps, on posts at the foot and on the landing.
func _s10_rails(base: float, door_end: float) -> void:
	for u: float in [0.30, door_end - 0.30]:
		var foot := _w(u, 1.55)
		var head := _w(u, 0.12)
		var low := _s10_ground(foot) + 0.15
		var high := base + 0.75
		_beam(Vector3(foot.x, low, foot.y), Vector3(foot.x, low + 0.90, foot.y), 0.05, PAL_IRON, false)
		_beam(Vector3(head.x, high, head.y), Vector3(head.x, high + 0.90, head.y), 0.05, PAL_IRON, false)
		_beam(Vector3(foot.x, low + 0.95, foot.y), Vector3(head.x, high + 0.95, head.y), 0.10, PAL_ALUMINIUM, false)


## The overhanging sign band and its letters: a gym called Dycha, "the tenner", after its number.
func _s10_sign(base: float) -> void:
	var low := base + S10_FASCIA_LOW
	var top := base + S10_FASCIA_TOP
	var east := (S10_SHOP[2] - S10_SHOP[1]).normalized()
	var out := Vector2(-east.y, east.x)
	var south := (S10_SHOP[1] - S10_SHOP[0]).normalized()
	var front := Vector2(-south.y, south.x)
	var band := PackedVector2Array([S10_SHOP[0] + front * S10_EAVES, S10_SHOP[1] + front * S10_EAVES + out * S10_EAVES,
			S10_SHOP[2] + out * S10_EAVES, S10_SHOP[3]])
	_prism(band, low, top, S10_FASCIA, Color("#5a5c5e"), M_STONE, M_STONE)
	_soffit(band, low, S10_FASCIA.darkened(0.3))
	kit_ledge_ring(band, top - 0.08, 0.13, S10_COPING.darkened(0.12), 0.05)
	var width := kit_front(band[1], band[2])
	kit_reel_tag("sign_east", 0, 0)
	kit_letters("DYCHA  FITNESS", width * 0.5, low + 0.21, 0.92, S10_LETTER, M_LAMP, true)
	width = kit_front(band[0], band[1])
	kit_reel_tag("sign_south", 0, 0)
	kit_letters("SIŁOWNIA", 2.1, low + 0.40, 0.56, S10_LETTER, M_LAMP, true)
	kit_reel_tag("sign_ten", 0, 0)
	_s10_ten(width - 2.2, low - 0.32, 2.8)
	kit_reel_tag("sign_name", 0, 0)
	kit_letters("DYCHA", width - 5.25, low + 0.36, 0.66, S10_LETTER, M_LAMP, true)


## The big red 10 that rises through the sign band: a bar and an oval ring, glowing after dark.
func _s10_ten(u: float, y: float, h: float) -> void:
	var v := 0.13
	_kquad(u - h * 0.42, u - h * 0.27, y, y + h, v, S10_RED, M_LAMP)
	var centre := Vector2(u + h * 0.16, y + h * 0.5)
	var outer := Vector2(h * 0.32, h * 0.5)
	var inner := outer - Vector2.ONE * h * 0.135
	var steps := 16
	var keep := _mode
	# The reel lists the ring as one pane, its bounding box, with the stroke's width.
	var left := _w(centre.x - outer.x, v)
	var right := _w(centre.x + outer.x, v)
	_mode = _reel_pane(Vector3(left.x, y, left.y), Vector3(right.x, y, right.y), Vector3(left.x, y + h, left.y), M_LAMP)
	if _reel != null:
		(_reel as Array)[-1]["ring"] = h * 0.135
	for k in steps:
		var ring: Array[Vector3] = []
		for p: Vector2 in [inner * Vector2.from_angle(TAU * k / steps), outer * Vector2.from_angle(TAU * k / steps),
				outer * Vector2.from_angle(TAU * (k + 1) / steps), inner * Vector2.from_angle(TAU * (k + 1) / steps)]:
			var at := _w(centre.x + p.x, v)
			ring.append(Vector3(at.x, centre.y + p.y, at.y))
		_quad(ring[0], ring[1], ring[2], ring[3], Vector3(_b.x, 0.0, _b.y), S10_RED)
	_mode = keep


func _s10_ground(at: Vector2) -> float:
	return map.terrain_height(at.x, at.y)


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
