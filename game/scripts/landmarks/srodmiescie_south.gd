extends "res://scripts/landmarks/shared.gd"
## Landmark area: Aleje Jerozolimskie 2 to 6 by the Palm, the Chemistry building and the ITC of the
## Politechnika. Split off srodmiescie.gd, whose chain had grown past 30,000 lines (2026-12-27).
## Uses only itself, `shared.gd`, `common.gd` and the kit.

# --- Aleje 2 and the two houses between the culture centre and No. 6 --------------------------
# Local coordinates follow the avenue, with the west datum on the adjoining No. 6 parcel.
const ALEJE2_STONE := Color("#b5aa94")
const ALEJE2_PLASTER := Color("#dddcd1")
const ALEJE2_GREY := Color("#9c9589")
const ALEJE2_TRIM := Color("#e6e4db")
const ALEJE2_FRAME := Color("#272b2f")
const ALEJE2_GLASS := Color("#3d5265")
const ALEJE2_ROOF := Color("#505257")
const ALEJE2_BLUE_ROOF := Color("#647786")
const ALEJE2_CLEAR := Color(0, 0, 0, 0)
const ALEJE2_RECESS := 1.36
const ALEJE4_LOGGIA := 1.42
const ALEJE4_ENTRY := 1.23
const ALEJE4_PUB_HALF := 1.45
const ALEJE4_PUB_GOLD := Color("#ffcf8c")
const ALEJE4A_GALLERY := 1.30


func _find_aleje2() -> void:
	_aleje6_frame()
	var slab := _outline_at(_w(126.0, 8.0))
	var podium := _outline_at(_w(131.0, 16.5))
	_add_site("aleje2", [slab, podium])
	var white_front := _outline_at(_w(84.0, 9.0))
	var white_back := _outline_at(_w(84.0, 3.5))
	# The vertex means of the U-shaped OSM returns fall in their shallow rear notches.
	_add_site("aleje4", [white_front, white_back, Geometry2D.convex_hull(white_back)])
	# The umbrellas and stair occupy the avenue terrace beyond the mapped wall.
	sites[-1]["box"] = _box_of([white_front, white_back, _lrect(Rect2(69.7, 13.37, 15.0, 4.1))])
	var grey_front := _outline_at(_w(58.0, 9.0))
	var grey_back := _outline_at(_w(58.0, 2.0))
	_add_site("aleje4a", [grey_front, grey_back, Geometry2D.convex_hull(grey_back)])


func _build_aleje2(_site: Dictionary) -> PackedVector2Array:
	_aleje6_frame()
	var podium := _lpoly([[98.19, 2.2], [141.6, 2.96], [141.6, -2.88], [162.16, -2.63],
			[161.87, 18.74], [98.08, 17.56]])
	var slab := _lpoly([[98.2, 2.21], [141.65, 2.98], [141.65, -2.85], [154.24, -2.7],
			[153.99, 14.91], [98.1, 13.53]])
	var floor := _ground_under(podium)
	_g = floor
	var roof := floor + 24.35
	var deck := floor + 6.65
	kit_front_out(slab[5], slab[4], Vector2(-ALEJE6_A.y, ALEJE6_A.x))
	var cols := kit_rhythm(0.36, _front_w - 0.28,
			[1.12, 1, 1.08, 1, 1.12, 1, 1.1, 1, 1.08, 1, 1.08, 1, 1.08, -0.72])
	var recesses: Array[Vector2] = [
		Vector2(cols[5] - 1.60, cols[5] + 1.60), Vector2(cols[11] - 1.60, cols[11] + 1.60)]
	var shaft := _aleje_front_recesses(slab, recesses, ALEJE2_RECESS)
	_prism(podium, floor - 0.65, deck, ALEJE2_STONE.darkened(0.16), ALEJE2_ROOF, M_STONE, M_STONE)
	_prism(shaft, deck, roof, ALEJE2_STONE, ALEJE2_ROOF, M_STONE, M_STONE)
	_collide(podium)
	kit_ledge_ring(slab, roof - 0.28, 0.28, ALEJE2_STONE.lightened(0.13), 0.21)
	_aleje2_roof(roof)
	_aleje2_slab_facades(slab, floor, roof, cols, recesses)
	_aleje2_podium(podium, floor, deck)
	_aleje2_smolna(slab, floor, roof)
	return podium


func _aleje2_roof(y: float) -> void:
	_aleje6_frame()
	for r: Rect2 in [Rect2(99.2, 3.05, 16.9, 9.15), Rect2(116.42, 3.32, 13.4, 9.12),
			Rect2(130.25, 3.62, 10.4, 9.12), Rect2(142.35, -1.73, 10.67, 14.72)]:
		var upper := r.position.x >= 142.0
		_prism(_lrect(r), y, y + (1.88 if upper else 1.18), ALEJE2_ROOF.lightened(0.16),
				ALEJE2_ROOF.darkened(0.10), M_STONE, M_STONE)
	var stair := _lpoly([[145.0, 0.0], [151.95, 0.0], [151.95, 6.95], [149.95, 6.95],
			[149.95, 9.05], [145.0, 9.05]])
	_prism(stair, y + 1.88, y + 2.68, ALEJE2_STONE, ALEJE2_ROOF, M_STONE, M_STONE)
	for flue: Vector2 in [Vector2(105.2, 5.8), Vector2(111.0, 8.5), Vector2(120.7, 5.8),
			Vector2(127.2, 8.5), Vector2(135.9, 5.8), Vector2(147.0, 11.0)]:
		kit_chimney(flue.x, flue.y, y + (1.88 if flue.x > 142.0 else 1.18),
				0.55, ALEJE2_ROOF.lightened(0.22), 0.53)
	for run: Vector3 in [Vector3(106.65, 11.29, 12.4), Vector3(131.41, 11.76, 11.5)]:
		_aleje_house_dormer(run.x, run.y, run.z, y + 1.25, 8, ALEJE2_ROOF)
	for u: float in [114.75, 118.7, 122.5]:
		_aleje_house_dormer(u, 11.35, 1.70, y + 1.25, 1, ALEJE2_ROOF)


## Return a body with its straight avenue edge indented at the given openings.
func _aleje_front_recesses(block: PackedVector2Array, openings: Array[Vector2], depth: float) -> PackedVector2Array:
	var west := block[-1]
	var east := block[-2]
	kit_front_out(west, east, Vector2(-ALEJE6_A.y, ALEJE6_A.x))
	var ring := block.slice(0, block.size() - 1)
	for i in range(openings.size() - 1, -1, -1):
		var span := openings[i]
		ring.append_array(PackedVector2Array([
			_w(span.y, 0.0), _w(span.y, -depth), _w(span.x, -depth), _w(span.x, 0.0)]))
	ring.append(west)
	return ring


## The reveal walls close the sides of a loggia. Its front needs only the slab and the open rail.
func _aleje_loggia_rail(u: float, hw: float, y: float, lip: float, rail: Color, slab: Color) -> void:
	var back := _face
	var left := u - hw
	var right := u + hw
	kit_ledge(left, right, y - 0.15, 0.15, slab, lip - back)
	var posts := roundi((right - left) / 0.46)
	for i in posts + 1:
		var x := lerpf(left + 0.03, right - 0.03, float(i) / posts)
		_kquad(x - 0.024, x + 0.024, y, y + 0.98, lip, rail)
	_kquad(left, right, y + 0.92, y + 0.99, lip + 0.03, rail)


func _build_aleje4(_site: Dictionary) -> PackedVector2Array:
	_aleje6_frame()
	var block := _lpoly([[69.64, -5.48], [80.32, -5.05], [80.32, -0.04], [82.1, 1.36],
			[85.65, 1.45], [87.51, 0.43], [87.83, -4.8], [98.19, -4.39], [98.2, 13.54],
			[69.74, 13.36]])
	var floor := _ground_under(block)
	_g = floor
	var eave := floor + 22.0
	var rear_eave := floor + 12.65
	var upper := _lpoly([[69.68, 2.20], [81.96, 2.29], [82.1, 1.36], [85.65, 1.45],
			[85.83, 2.36], [98.19, 2.48], [98.2, 13.54], [69.74, 13.36]])
	kit_front_out(block[9], block[8], Vector2(-ALEJE6_A.y, ALEJE6_A.x))
	var cols := kit_rhythm(0.28, _front_w - 0.28, [1.3, 1, 1.05, 1, 1.05, 1, 1.3])
	var entry := _aleje_front_recesses(block, [
		Vector2(cols[2] - ALEJE4_PUB_HALF, cols[2] + ALEJE4_PUB_HALF),
		Vector2(cols[3] - 1.24, cols[3] + 1.24)], ALEJE4_ENTRY)
	var loggias: Array[Vector2] = [
		Vector2(cols[0] - 1.83, cols[0] + 1.83), Vector2(cols[6] - 1.83, cols[6] + 1.83)]
	var lower := _aleje_front_recesses(block, loggias, ALEJE4_LOGGIA)
	var house := _aleje_front_recesses(upper, loggias, ALEJE4_LOGGIA)
	_prism(entry, floor - 0.62, floor + 3.2, ALEJE2_PLASTER, ALEJE2_CLEAR, M_STONE)
	# Cap the ground floor where the upper walls step back into the end loggias.
	for span: Vector2 in loggias:
		_cap(PackedVector2Array([_w(span.x, 0.0), _w(span.y, 0.0),
				_w(span.y, -ALEJE4_LOGGIA), _w(span.x, -ALEJE4_LOGGIA)]),
				floor + 3.2, ALEJE2_PLASTER.darkened(0.12))
	_prism(lower, floor + 3.2, rear_eave, ALEJE2_PLASTER, ALEJE2_ROOF, M_STONE, M_STONE)
	_prism(house, rear_eave, eave, ALEJE2_PLASTER, ALEJE2_ROOF, M_STONE, M_STONE)
	_collide(entry)
	kit_ledge_ring(upper, eave - 0.16, 0.16, ALEJE2_PLASTER.darkened(0.18), 0.1)
	_aleje4_roof(eave, rear_eave)
	_aleje4_smolna(block, upper, floor, rear_eave, eave)
	_aleje4_south(block, floor, eave, cols)
	return block


func _aleje4_roof(y: float, rear_eave: float) -> void:
	_aleje6_frame()
	var roof := _lrect(Rect2(69.77, 2.2, 28.35, 11.21))
	_frustum(roof, y, _lrect(Rect2(70.73, 5.0, 26.54, 4.65)), y + 2.48, ALEJE2_BLUE_ROOF,
			ALEJE2_BLUE_ROOF.darkened(0.14))
	for r: Rect2 in [Rect2(69.80, -5.04, 10.25, 7.24), Rect2(88.07, -4.39, 9.95, 6.69)]:
		_frustum(_lrect(r), rear_eave, _lrect(r.grow(-1.22)), rear_eave + 1.32,
				Color("#685e59"), ALEJE2_BLUE_ROOF.darkened(0.08))
	var stair := _lrect(Rect2(82.2, 1.50, 3.36, 3.75))
	_prism(stair, y, y + 1.1, ALEJE2_PLASTER, ALEJE2_CLEAR, M_STONE, M_STONE)
	_hip(83.88, 3.375, 1.68, 1.875, y + 1.1, 1.89, ALEJE2_BLUE_ROOF)
	for run: Vector3 in [Vector3(72.06, 3.9, 2), Vector3(83.81, 17.1, 10), Vector3(95.83, 3.8, 2)]:
		_aleje_house_dormer(run.x, 11.53, run.y, y + 0.88, int(run.z), ALEJE2_BLUE_ROOF)


func _build_aleje4a(_site: Dictionary) -> PackedVector2Array:
	_aleje6_frame()
	var block := _lpoly([[49.48, -5.94], [54.84, -5.78], [54.77, -1.87], [64.64, -1.78],
			[64.64, -5.51], [69.64, -5.48], [69.74, 13.36], [49.60, 13.56]])
	var floor := _ground_under(block)
	_g = floor
	var eave := floor + 21.15
	var gallery_floor := floor + 17.87
	kit_front_out(block[7], block[6], Vector2(-ALEJE6_A.y, ALEJE6_A.x))
	var cols := kit_rhythm(0.48, _front_w - 0.48, [1.25, 0.94, 0.95, 0.94, 1.25])
	var gallery := Vector2(cols[1] - 1.50, cols[3] + 1.50)
	var crown := _aleje_front_recesses(block, [gallery], ALEJE4A_GALLERY)
	_prism(block, floor - 0.62, gallery_floor, ALEJE2_GREY, ALEJE2_ROOF, M_STONE, M_STONE)
	_prism(crown, gallery_floor, eave, ALEJE2_GREY, ALEJE2_ROOF, M_STONE, M_STONE)
	_collide(block)
	kit_ledge_ring(block, eave - 0.24, 0.24, ALEJE2_GREY.darkened(0.26), 0.13)
	_aleje4a_roof(eave)
	_aleje4a_smolna(block, floor, eave)
	_aleje4a_south(block, floor, eave, cols, gallery, gallery_floor)
	return block


func _aleje4a_roof(y: float) -> void:
	_aleje6_frame()
	_frustum(_lrect(Rect2(49.61, 3.08, 20.08, 10.43)), y,
			_lrect(Rect2(50.65, 4.85, 17.8, 3.65)), y + 2.58, ALEJE2_ROOF, ALEJE2_ROOF.darkened(0.14))
	_hip(52.19, -0.63, 2.45, 4.97, y, 1.55, ALEJE2_ROOF.darkened(0.08))
	_hip(67.15, -0.52, 2.42, 4.62, y, 1.55, ALEJE2_ROOF.darkened(0.08))
	_frustum(_lrect(Rect2(54.85, -1.75, 9.8, 4.65)), y,
			_lrect(Rect2(55.58, -0.35, 8.43, 2.19)), y + 1.35, Color("#6f5555"), ALEJE2_ROOF)
	for u: float in [52.4, 67.75]:
		kit_chimney(u, 6.35, y + 2.58, 0.51, ALEJE2_GREY.darkened(0.29), 0.55)
	for u: float in [51.72, 54.82, 57.92, 61.04, 64.19, 67.3]:
		_aleje_house_dormer(u, 11.62, 1.27, y + 0.72, 1, ALEJE2_ROOF)


func _aleje2_slab_facades(slab: PackedVector2Array, floor: float, roof: float, cols: Array[float],
		recesses: Array[Vector2]) -> void:
	var rows := [floor + 8.05, floor + 11.35, floor + 14.65, floor + 17.95, floor + 21.25]
	kit_front_out(slab[5], slab[4], Vector2(-ALEJE6_A.y, ALEJE6_A.x))
	kit_flat(6.0, true)  # Profile: flats_warm
	kit_night("flats_warm")
	for span: Vector2 in [Vector2(0.12, recesses[0].x), Vector2(recesses[0].y, recesses[1].x),
			Vector2(recesses[1].y, _front_w - 0.14)]:
		kit_joints(span.x + 0.02, span.y - 0.02, floor + 6.88, roof - 0.33, 1.62, 0.82, ALEJE2_STONE)
		kit_ledge(span.x, span.y, floor + 7.2, 0.115, ALEJE2_STONE.darkened(0.11), 0.09)
		for y: float in [floor + 10.69, floor + 13.97, floor + 17.27, floor + 20.55]:
			_kquad(span.x, span.y, y, y + 0.115, 0.09, ALEJE2_STONE.darkened(0.11))
	for index in cols.size():
		var u := cols[index]
		if index in [5, 11]:
			kit_face(-ALEJE2_RECESS)
			kit_casements([u], rows, 2.14, 1.13, ALEJE2_TRIM, ALEJE2_GLASS, Bars.THIRDS, false)
			for y: float in rows:
				var lip := -0.18 if y == rows[0] else 0.10
				_aleje_loggia_rail(u, 1.57, y - 0.15, lip, ALEJE2_FRAME, ALEJE2_STONE.darkened(0.18))
			_kbox(u - 1.62, u + 1.62, -ALEJE2_RECESS - 0.04, 0.12, roof - 0.48, roof - 0.05, ALEJE2_STONE)
			continue
		kit_face(0.04)
		kit_casements([u], rows, 1.53, 1.20, ALEJE2_TRIM, ALEJE2_GLASS, Bars.THIRDS)
		if index in [1, 3, 7, 9]:
			for y: float in rows.slice(1):
				kit_balcony_run(u - 1.38, u + 1.38, y - 0.32, Rail.SCREEN, ALEJE2_FRAME,
						ALEJE2_STONE.darkened(0.15), 0.83, ALEJE2_STONE)
	kit_face(0.045)
	kit_shade(0.08, _front_w - 0.08, roof - 0.38, 0.28, ALEJE2_STONE)

	kit_front_out(slab[4], slab[3], ALEJE6_A)
	kit_flat(6.0, true)
	kit_night("flats_warm")
	kit_joints(0.12, _front_w - 0.12, floor + 6.86, roof - 0.35, 1.55, 0.81, ALEJE2_STONE)
	kit_face(0.04)
	var east_cols := kit_rhythm(0.08, _front_w - 0.08, [-0.62, 1.02, 1.1, 1.05, 1, -0.38])
	kit_casements(east_cols, rows, 1.52, 1.13, ALEJE2_TRIM, ALEJE2_GLASS, Bars.THIRDS)
	kit_face(0.0)
	for y: float in [floor + 7.2, floor + 10.69, floor + 13.97, floor + 17.27, floor + 20.55]:
		kit_ledge(0.06, _front_w - 0.06, y, 0.11, ALEJE2_STONE.darkened(0.12), 0.08)
	kit_face(0.045)
	kit_shade(0.08, _front_w - 0.08, roof - 0.38, 0.28, ALEJE2_STONE)


func _aleje2_podium(podium: PackedVector2Array, floor: float, deck: float) -> void:
	var colours: Array[Color] = [Color("#3856a4"), Color("#50a792"), Color("#c34851"),
			Color("#dc844b"), Color("#dbc16a")]
	var glass := Color("#0c1014")
	var frame := Color("#22272c")
	var lit_leaf: Array[Vector2i] = [Vector2i.ZERO]
	var head := deck - 1.47
	var south := Vector2(-ALEJE6_A.y, ALEJE6_A.x)
	var out: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO, -south, ALEJE6_A, south, -ALEJE6_A]
	for face: int in [4, 3, 2, 5]:
		if face == 2:
			kit_front_out(podium[3], podium[3].lerp(podium[2], 0.37), out[face])
		elif face == 5:
			kit_front_out(podium[5], podium[5].lerp(podium[0], 0.26), out[face])
		else:
			kit_front_out(podium[face], podium[(face + 1) % podium.size()], out[face])
		var bays := 16 if face == 4 else (6 if face == 3 else (2 if face == 2 else 1))
		var plinth := maxf(floor + 0.21, _ground_under(PackedVector2Array([_w(0, 0), _w(_front_w, 0)])) + 0.12)
		var transom := deck - 3.80
		kit_curtain_grid(0.035, _front_w - 0.035, [plinth, transom],
				bays, glass, frame, [], M_PAVILION, 0.44, 0.22, false, M_STONE)
		kit_curtain_grid(0.035, _front_w - 0.035, [transom, head],
				bays, glass, frame, [], M_PAVILION, 0.44, 0.22, false, M_STEEL)
		# The podium prism already supplies the deck and closes the returns.
		_kquad(0.025, _front_w - 0.025, head, deck - 0.04, 0.12, ALEJE2_STONE)
		_kquad(0.03, _front_w - 0.03, deck - 0.04, deck + 0.08, 0.15, frame)
		if face in [4, 3]:
			var bay := (_front_w - 0.07) / bays
			var doors := [4, 10, 13] if face == 4 else [2]
			for column: int in doors:
				var u := 0.035 + (column + 0.5) * bay
				var hw := bay * 0.37
				var low := plinth + 0.14
				kit_face(0.075)
				kit_curtain_grid(u - hw, u + hw, [low, transom - 0.12], 2, glass, frame,
						lit_leaf, M_PAVILION, 0.15, 0.20, false, M_STONE)
				_kquad(u - 0.28, u + 0.28, low + 0.91, low + 0.99, 0.16, ALEJE2_TRIM.darkened(0.34))
			if face == 4:
				var foyer := 0.035 + 7.5 * bay
				kit_face(0.055)
				kit_curtain_grid(foyer - 0.76, foyer + 0.76, [plinth + 0.66, plinth + 1.94], 1,
						glass, frame, lit_leaf)
				var poster_bays: Array[int] = [0, 1, 2, 5, 6, 8, 11, 14]
				for i in poster_bays.size():
					var u := 0.035 + (poster_bays[i] + 0.5) * bay
					_aleje2_exhibition_poster(u, plinth + 0.75, i, frame)
				kit_face(0.105)
				kit_letters("SPOKO", 0.035 + 3.5 * bay, plinth + 1.02, 0.66,
						Color("#fff0d2"), M_LAMP)
			# The rail follows the deck edge and turns the corner with the glazing.
			var posts := ceili(_front_w / 2.35)
			for y: float in [deck + 0.31, deck + 0.62, deck + 0.99]:
				_kquad(0.04, _front_w - 0.04, y - 0.046, y, -0.18, frame)
			for i in posts + 1:
				var u := lerpf(0.08, _front_w - 0.08, float(i) / posts)
				_kquad(u - 0.04, u + 0.04, deck, deck + 0.99, -0.215, frame)
		if face in [4, 3, 2]:
			var segments := 18 if face == 4 else (5 if face == 3 else 2)
			var span := _front_w / float(segments)
			kit_face(0.075)
			for k in segments:
				var x := k * span
				kit_edge_line(Vector2(x + 0.03, head + 0.08),
						Vector2(x + span - 0.03, head + 0.08), colours[(k + face) % colours.size()], 0.105)
			kit_face(0.17)
			if face == 4:
				kit_letters("DOM KULTURY ŚRÓDMIEŚCIE", _front_w * 0.56,
						head + 0.29, 0.84, frame)
			elif face == 3:
				kit_letters("DKŚ", _front_w * 0.44, head + 0.29, 0.84, frame)
		kit_face(0.0)


## Pale paper in slim frames. The original geometric prints read at the driving zoom.
func _aleje2_exhibition_poster(u: float, y: float, index: int, frame: Color) -> void:
	var paper: Array[Color] = [Color("#e8dec7"), Color("#bbb8c4"), Color("#d7c3a6")]
	var ink: Array[Color] = [Color("#547c87"), Color("#a5525c"), Color("#b67a43")]
	var swatch := index % paper.size()
	_kquad(u - 0.58, u + 0.58, y, y + 1.31, 0.085, frame)
	_kquad(u - 0.51, u + 0.51, y + 0.07, y + 1.24, 0.11, paper[swatch])
	var slant := -1.0 if index % 2 == 0 else 1.0
	var left := _w(u - 0.40, 0.135)
	var right := _w(u + 0.40, 0.135)
	var peak := _w(u + slant * 0.22, 0.135)
	var uv := Vector2(-1.0, -1.0)
	_tri(Vector3(left.x, y + 0.23, left.y), Vector3(right.x, y + 0.38, right.y),
			Vector3(peak.x, y + 1.12, peak.y), Vector3(_b.x, 0.0, _b.y), ink[swatch],
			uv, uv, uv, -1.0, false)


func _aleje2_smolna(slab: PackedVector2Array, floor: float, roof: float) -> void:
	var north := Vector2(ALEJE6_A.y, -ALEJE6_A.x)
	var rows := [floor + 1.78, floor + 5.08, floor + 8.37, floor + 11.67, floor + 14.97,
			floor + 18.27, floor + 21.57]
	kit_front_out(slab[1], slab[0], north)
	kit_flat(6.0, true)
	kit_night("flats_warm")
	kit_joints(0.08, _front_w - 0.08, floor + 6.76, roof - 0.32, 4.15, 3.30, ALEJE2_STONE)
	var group := kit_rhythm(0.24, _front_w - 0.24, [-0.55, 1.2, 1.16, 1.14, -0.72,
			1.15, 1.15, 1.14, -0.8, 1.13, 1.2, 1.16, -0.36])
	var piers := [group[2] + 2.32, group[5] + 2.32]
	kit_panes(group, rows.slice(1), 1.8, 1.44, ALEJE2_GLASS, 0.095)
	kit_panes([group[1], group[2], group[3], group[4], group[5], group[7], group[8]],
			[rows[0]], 1.73, 1.25, ALEJE2_GLASS, 0.095)
	for u: float in piers:
		_kbox(u - 1.22, u + 1.22, -0.07, 0.69, floor - 0.3, roof - 0.40, ALEJE2_STONE)
	kit_face(0.72)
	kit_stair_strip(piers[1], floor + 4.2, roof - 0.85, 0.32, ALEJE2_TRIM,
			Color("#d7e8ff"), 3.25, true)
	for door: float in [group[0], piers[1], group[6]]:
		var pier_entry := is_equal_approx(door, piers[1])
		var face := 0.69 if pier_entry else 0.0
		var hw := 1.42 if pier_entry else 1.60
		var ground := _ground_under(PackedVector2Array([_w(door, 0.8), _w(door, 1.75)]))
		var sill := ground + 0.94
		kit_face(face)
		kit_door(door, sill, 2.33, 0.68, ALEJE2_STONE.lightened(0.1), Color("#51443f"))
		var lip := 1.15 if pier_entry else 0.94
		var stone := ALEJE2_STONE.darkened(0.23)
		_kbox(door - hw, door + hw, -0.04, lip, ground - 0.36, sill, stone)
		# The flight occupies one end of the landing, leaving the basement grille exposed.
		var step_left := door - hw
		var step_right := step_left + (1.38 if pier_entry else 1.07)
		for step in 3:
			var tread := lip + 0.78 - 0.26 * step
			_kbox(step_left, step_right, tread - 0.27, tread, ground - 0.16,
					ground + 0.235 * (step + 1), stone)
		var grille := Color("#24282a")
		var left := step_right + 0.13
		var right := door + hw - 0.22
		_kquad(left, right, ground + 0.12, sill - 0.16, lip + 0.035, grille)
		for division in 4:
			var u := lerpf(left, right, float(division + 1) / 5.0)
			_kquad(u - 0.018, u + 0.018, ground + 0.12, sill - 0.16, lip + 0.065, grille.lightened(0.15))
		_collide(PackedVector2Array([_w(door - hw, 0.0), _w(door - hw, lip + 0.78),
			_w(step_right, lip + 0.78), _w(step_right, lip),
			_w(door + hw, lip), _w(door + hw, 0.0)]), false)
	kit_face(0.0)
	kit_ledge(0.05, _front_w - 0.05, floor + 3.75, 0.25, ALEJE2_STONE.darkened(0.2), 0.09)
	for edge: int in [1, 2]:
		kit_front_out(slab[edge], slab[edge + 1], -ALEJE6_A if edge == 1 else north)
		kit_panes(kit_rhythm(0.15, _front_w - 0.15, [1, 1, -0.65]), rows.slice(2),
				1.35, 1.43, ALEJE2_GLASS, 0.075)


func _aleje4_south(block: PackedVector2Array, floor: float, eave: float, cols: Array[float]) -> void:
	kit_front_out(block[9], block[8], Vector2(-ALEJE6_A.y, ALEJE6_A.x))
	kit_flat(6.0, true)  # Profile: flats_warm
	kit_night("flats_warm")
	var rail := Color("#42474b")
	var rows := [floor + 4.05, floor + 7.13, floor + 10.21, floor + 13.29, floor + 16.37, floor + 19.45]
	kit_face(-ALEJE4_LOGGIA)
	for u: float in [cols.front(), cols.back()]:
		kit_casements([u], rows, 2.26, 1.25, ALEJE2_TRIM, ALEJE2_GLASS, Bars.THIRDS, false)
		for y: float in rows:
			_aleje_loggia_rail(u, 1.80, y - 0.18, 0.15, rail, ALEJE2_PLASTER.darkened(0.12))
		_kbox(u - 1.86, u + 1.86, -ALEJE4_LOGGIA - 0.05, 0.08, eave - 0.34, eave - 0.04,
				ALEJE2_PLASTER)
	kit_face(0.0)
	kit_casements(cols.slice(1, -1), rows, 1.56, 0.98, ALEJE2_TRIM, ALEJE2_GLASS, Bars.MULLION)
	for u: float in cols.slice(1, -1):
		kit_balcony_run(u - 1.14, u + 1.14, rows[0] - 0.17, Rail.PICKETS, rail, ALEJE2_PLASTER, 0.54)
	kit_balcony_run(cols[2] - 1.33, cols[4] + 1.33, rows[-1] - 0.26, Rail.PICKETS,
			rail, ALEJE2_PLASTER, 1.02, ALEJE2_PLASTER)
	kit_casements([cols[0], cols[1], cols[4], cols[5], cols[6]], [floor + 1.54], 1.49, 1.03,
			ALEJE2_TRIM, ALEJE2_GLASS, Bars.THIRDS)
	kit_shade(0.1, _front_w - 0.1, eave - 0.04, 0.18, ALEJE2_PLASTER)
	kit_ledge(0.03, _front_w - 0.03, floor + 3.2, 0.27, ALEJE2_PLASTER.darkened(0.18), 0.13)
	_aleje4_lobby(cols[3], floor)
	_aleje4_pub(cols[2], floor)
	_aleje4_pub_terrace(cols[0], cols[1], cols[2])


## The lobby transom is wider than its paired doors, with the address on the glass.
func _aleje4_lobby(u: float, floor: float) -> void:
	var ground := _ground_under(_rect(u, -0.45, 1.18, 0.70))
	var frame := Color("#353d40")
	var glass := Color("#7d888b")
	var transom_base := floor + 1.97
	var transom_top := floor + 2.65
	var sign_y := floor + 2.24
	kit_face(-ALEJE4_ENTRY)
	kit_curtain_grid(u - 1.21, u + 1.21, [ground + 0.08, floor + 0.73, transom_base], 1,
			glass, frame, [Vector2i(0, 1)], M_PAVILION, 0.13, 0.12)
	kit_curtain_grid(u - 1.21, u + 1.21, [transom_base, transom_top], 1,
			Color("#cfcdc3"), frame, [Vector2i.ZERO], M_PAVILION + 0.90625, 0.13, 0.12)
	kit_curtain_grid(u - 1.21, u + 1.21, [transom_top, floor + 3.19], 1,
			glass, frame, [Vector2i.ZERO], M_PAVILION, 0.13, 0.12)
	_kquad(u - 0.036, u + 0.036, ground + 0.08, transom_base, -ALEJE4_ENTRY + 0.085, frame)
	_kquad(u - 0.19, u + 0.19, floor + 1.03, floor + 1.08, -ALEJE4_ENTRY + 0.12, Color("#b5ac8f"))
	kit_face(-ALEJE4_ENTRY + 0.052)
	kit_letters("SMOLNA 11", u, sign_y, 0.26, Color("#49443e"))
	kit_face(0.0)


## An awning of black slats above the pub recess, with the sign on its fascia.
func _aleje4_pub(u: float, floor: float) -> void:
	var grade := _ground_under(_rect(u, 0.35, ALEJE4_PUB_HALF, 1.50))
	var roof_head := floor + 2.31
	var dark := Color("#293139")
	var span := ALEJE4_PUB_HALF + 0.14
	_kquad(u - ALEJE4_PUB_HALF, u + ALEJE4_PUB_HALF, roof_head - 0.04, floor + 3.2,
			0.0, ALEJE2_PLASTER)
	kit_casement(u, roof_head + 0.13, 0.57, 1.04, ALEJE2_TRIM, ALEJE2_GLASS, Bars.THIRDS)
	for slat in 6:
		var back := 0.08 + slat * 0.18
		var front := back + 0.18
		var top := roof_head - slat * 0.06
		_cap(_rect(u, (back + front) * 0.5, span, 0.09), top, dark.lightened(slat * 0.015))
		_kquad(u - span, u + span, top - 0.06, top, front, dark.darkened(0.30))
	var lip := 1.16
	var sign_top := roof_head - 0.36
	var sign_base := sign_top - 0.38
	_kquad(u - span, u + span, sign_base, sign_top, lip, Color("#201d1a"))
	for y: float in [sign_base + 0.023, sign_top - 0.023]:
		_kquad(u - span + 0.026, u + span - 0.026, y - 0.014, y + 0.014, lip + 0.025, Color("#b48d57"))
	kit_face(lip + 0.022)
	kit_letters("SZMARAGD PUB", u, sign_base + 0.055, 0.267, ALEJE4_PUB_GOLD, M_LAMP)
	kit_edge_line(Vector2(u - 0.19, sign_base - 0.055), Vector2(u + 0.19, sign_base - 0.055),
			Color("#ffe2bc"), 0.052)
	kit_face(-ALEJE4_ENTRY)
	kit_door(u, grade + 0.10, sign_base - grade - 0.15, 0.83, Color("#302b24"), Color("#303638"))
	kit_face(0.0)
	_aleje4_pub_steps(u, grade)


## The outer landing is raised locally so the descent stays visible above the shared pavement.
func _aleje4_pub_steps(u: float, grade: float) -> void:
	var half := ALEJE4_PUB_HALF - 0.06
	var tread := Color("#6d6159")
	var nose := Color("#9a8a7d")
	var rise := 0.075
	var bottom := -ALEJE4_ENTRY + 0.03
	var v := bottom
	for step in 5:
		var length := 0.48 if step < 4 else 0.57
		var y := grade + 0.10 + step * rise
		_cap(_rect(u, v + 0.045, half, 0.045), y, nose)
		var start := v + 0.09
		var end := v + length
		_cap(_rect(u, (start + end) * 0.5, half, (end - start) * 0.5), y, tread)
		if step > 0:
			_wall(_w(u + half, v), _w(u - half, v), y - rise, y, -_b, tread.darkened(0.30))
		v += length
	var near_left := _w(u - half, v + 1.15)
	var near_right := _w(u + half, v + 1.15)
	var a := Vector3(near_left.x, map.terrain_height(near_left.x, near_left.y) + 0.09, near_left.y)
	var b := Vector3(near_right.x, map.terrain_height(near_right.x, near_right.y) + 0.09, near_right.y)
	var c := _aleje4_point(u + half, v, grade + 0.10 + 4 * rise)
	var d := _aleje4_point(u - half, v, grade + 0.10 + 4 * rise)
	_quad(a, b, c, d, (b - a).cross(d - a).normalized(), Color("#746e67"))


## One lean terrace assembly on the western half of the avenue facade.
func _aleje4_pub_terrace(west: float, next: float, u: float) -> void:
	var was_roof := _no_roof
	_no_roof = true
	var canvas := Color("#f2ece0")
	for umbrella: float in [west + 0.23, next - 0.15]:
		var v := 2.23
		var ground := _ground_under(_rect(umbrella, v, 0.1, 0.1))
		var ring := _rect(umbrella, v, 1.51, 1.45)
		_beam(_aleje4_point(umbrella, v, ground), _aleje4_point(umbrella, v, ground + 2.63),
				0.085, PAL_TIMBER, false)
		_pyramid(ring, ground + 2.22, ground + 2.69, canvas)
		for edge in ring.size():
			var a := ring[edge]
			var b := ring[(edge + 1) % ring.size()]
			_wall(a, b, ground + 2.08, ground + 2.22, _out(ring, a, b), canvas.darkened(0.12))
	var plant := u + 1.89
	var planter := _rect(plant, 0.87, 0.43, 1.15)
	var soil := _ground_under(planter) + 0.86
	_prism(planter, soil - 1.03, soil, Color("#8a5140"), Color("#554338"), M_STONE, M_STONE)
	for row in 5:
		var y := soil - 0.13 - 0.14 * row
		_kquad(plant - 0.43, plant + 0.43, y, y + 0.018, 2.044, Color("#bea692"))
		_wall(_w(plant - 0.454, 2.02), _w(plant - 0.454, 0.05), y, y + 0.018, -_a,
				Color("#b49d89"))
		if row > 0:
			var joint := plant + (0.10 if row % 2 == 0 else -0.10)
			_kquad(joint - 0.009, joint + 0.009, y + 0.018, y + 0.14, 2.044, Color("#bea692"))
	_collide_span(planter, soil - 1.03, soil)
	var base := _circle(_w(plant, 0.82), 0.38, 7)
	var crown := _circle(_w(plant - 0.10, 0.78), 0.71, 7)
	var tip := _circle(_w(plant - 0.22, 0.74), 0.40, 7)
	_frustum(base, soil, crown, soil + 0.62, Color("#385035"), Color.TRANSPARENT)
	_frustum(crown, soil + 0.62, tip, soil + 1.40, Color("#516b44"), Color.TRANSPARENT)
	_pyramid(tip, soil + 1.40, soil + 1.69, Color("#668258"))
	for chair: float in [u + 1.94, u + 2.65]:
		_aleje4_pub_chair(chair, 2.72)
	var board := u - 1.91
	var y := _ground_under(_rect(board, 2.06, 0.29, 0.22))
	var top := y + 0.82
	_two_sided(_aleje4_point(board - 0.30, 2.29, y), _aleje4_point(board + 0.30, 2.29, y),
			_aleje4_point(board + 0.30, 2.07, top), _aleje4_point(board - 0.30, 2.07, top), PAL_OAK)
	_two_sided(_aleje4_point(board - 0.26, 2.272, y + 0.12), _aleje4_point(board + 0.26, 2.272, y + 0.12),
			_aleje4_point(board + 0.26, 2.103, top - 0.04), _aleje4_point(board - 0.26, 2.103, top - 0.04),
			Color("#282c2b"))
	for row in 3:
		var line := top - 0.20 - row * 0.13
		_kquad(board - 0.19, board + 0.17 - row * 0.035, line, line + 0.016, 2.166 + row * 0.035, canvas)
	_no_roof = was_roof


## Three stripes of canvas on an X-shaped timber frame.
func _aleje4_pub_chair(u: float, v: float) -> void:
	var y := _ground_under(_rect(u, v, 0.30, 0.49))
	var wood := Color("#ac784c")
	for side: float in [u - 0.31, u + 0.31]:
		_two_sided(_aleje4_point(side, v + 0.44, y), _aleje4_point(side, v + 0.51, y),
				_aleje4_point(side, v - 0.48, y + 0.94), _aleje4_point(side, v - 0.55, y + 0.88), wood)
		_two_sided(_aleje4_point(side, v - 0.50, y), _aleje4_point(side, v - 0.42, y),
				_aleje4_point(side, v + 0.44, y + 0.47), _aleje4_point(side, v + 0.41, y + 0.53), wood)
	for stripe in 3:
		var a := u - 0.27 + stripe * 0.18
		var b := a + 0.18
		var cloth := Color("#ece1c4") if stripe == 1 else Color("#6d2f35")
		_two_sided(_aleje4_point(a, v + 0.41, y + 0.47), _aleje4_point(b, v + 0.41, y + 0.47),
				_aleje4_point(b, v - 0.03, y + 0.28), _aleje4_point(a, v - 0.03, y + 0.28), cloth)
		_two_sided(_aleje4_point(a, v - 0.03, y + 0.28), _aleje4_point(b, v - 0.03, y + 0.28),
				_aleje4_point(b, v - 0.49, y + 0.87), _aleje4_point(a, v - 0.49, y + 0.87), cloth)


func _aleje4_point(u: float, v: float, y: float) -> Vector3:
	var p := _w(u, v)
	return Vector3(p.x, y, p.y)


func _aleje4_smolna(block: PackedVector2Array, upper: PackedVector2Array, floor: float,
		rear_eave: float, eave: float) -> void:
	var north := Vector2(ALEJE6_A.y, -ALEJE6_A.x)
	var rows := [floor + 4.65, floor + 7.72, floor + 10.80]
	for edge: int in [0, 1, 2, 4, 5, 6]:
		var a := block[edge]
		var b := block[edge + 1]
		kit_front_out(a, b, _out(block, a, b))
		kit_flat(6.0, true)
		kit_night("flats_warm")
		if edge == 0 or edge == 6:
			kit_panes(kit_rhythm(0.72, _front_w - 0.72, [1.12, 1, 1.12]), rows, 1.76, 1.30,
					ALEJE2_GLASS, 0.077)
			var ground := _ground_under(PackedVector2Array([a, b]))
			kit_curtain_grid(0.60, _front_w - 0.60, [ground + 0.24, ground + 2.25, ground + 2.98],
					3 if edge == 0 else 2, Color("#283944"), ALEJE2_FRAME, [], M_PAVILION, 0.20, 0.13)
			kit_ledge(0.16, _front_w - 0.16, ground + 3.03, 0.35, ALEJE2_GREY.lightened(0.12), 0.11)
		elif edge in [1, 5]:
			kit_panes([_front_w * 0.52], rows, 1.02, 1.28, ALEJE2_GLASS, 0.077)
	for edge: int in [0, 4]:
		kit_front_out(upper[edge], upper[edge + 1], north)
		kit_flat(6.0, true)
		kit_night("flats_warm")
		kit_panes(kit_rhythm(0.66, _front_w - 0.66, [1.12, 1, 1.12]),
				[floor + 14.04, floor + 17.12, floor + 20.2], 1.65, 1.29, ALEJE2_GLASS, 0.077)
	kit_front_out(block[3], block[4], north)
	kit_stair_strip(_front_w * 0.5, floor + 3.35, rear_eave, 0.40,
			ALEJE2_TRIM, Color("#d7e8ff"), 3.05, true)
	kit_stair_strip(_front_w * 0.5, rear_eave + 0.035, eave + 0.94, 0.40,
			ALEJE2_TRIM, Color("#d7e8ff"), 3.05, true)
	var ground := _ground_under(PackedVector2Array([block[3], block[4]]))
	var gate := Color("#303136")
	var mid := _front_w * 0.5
	kit_gateway(mid, ground + 0.10, 2.68, 0.94, ALEJE2_PLASTER.darkened(0.16), false)
	kit_face(0.09)
	kit_curtain_grid(mid - 0.80, mid + 0.80, [ground + 0.28, ground + 2.56], 2,
			Color("#272e33"), gate, [], M_PAVILION, 0.11, 0.19)
	for k in range(-7, 8):
		var u := mid + k * 0.15
		_kquad(u - 0.023, u + 0.023, ground + 0.11, ground + 2.48, 0.23, gate)
	for y: float in [ground + 0.18, ground + 1.13, ground + 2.43]:
		_kquad(mid - 1.12, mid + 1.12, y, y + 0.065, 0.255, gate)


func _aleje4a_south(block: PackedVector2Array, floor: float, eave: float, cols: Array[float],
		gallery: Vector2, gallery_floor: float) -> void:
	kit_front_out(block[7], block[6], Vector2(-ALEJE6_A.y, ALEJE6_A.x))
	kit_flat(6.0, true)  # Profile: flats_warm
	kit_night("flats_warm")
	var rows := [floor + 4.2, floor + 7.1, floor + 10.0, floor + 12.9, floor + 15.8, floor + 18.7]
	var rail := Color("#4b4d4b")
	kit_joints(0.1, _front_w - 0.1, floor + 3.51, gallery_floor - 0.10, 1.64, 0.74, ALEJE2_GREY)
	kit_face(0.038)
	kit_casements([cols[0], cols[4]], rows, 1.53, 1.24, ALEJE2_TRIM, ALEJE2_GLASS, Bars.THIRDS)
	kit_casements(cols.slice(1, 4), rows.slice(0, -1), 1.78, 0.91, ALEJE2_TRIM, ALEJE2_GLASS, Bars.MULLION, false)
	for c: int in [1, 2, 3]:
		for n in range(rows.size() - 1):
			var u := cols[c]
			kit_balcony_run(u - 1.19, u + 1.19, rows[n] - 0.32, Rail.SOLID if n % 3 == 1 else Rail.SCREEN,
					rail, ALEJE2_GREY.darkened(0.19), 0.77, ALEJE2_GREY)
	kit_face(-ALEJE4A_GALLERY)
	kit_casements(cols.slice(1, 4), [gallery_floor + 0.38], 1.95, 0.91,
			ALEJE2_TRIM, ALEJE2_GLASS, Bars.MULLION, false)
	kit_balcony_run(gallery.x + 0.045, gallery.y - 0.045, gallery_floor + 0.075,
			Rail.PICKETS, rail, ALEJE2_GREY.darkened(0.24), ALEJE4A_GALLERY - 0.13)
	_kbox(gallery.x - 0.025, gallery.y + 0.025, -ALEJE4A_GALLERY - 0.035, 0.11,
			eave - 0.31, eave - 0.035, ALEJE2_GREY.darkened(0.14))
	kit_face(0.0)
	kit_shade(0.08, _front_w - 0.08, eave - 0.24, 0.21, ALEJE2_GREY)
	var g := _ground_under(PackedVector2Array([block[7], block[6]]))
	kit_curtain_grid(0.18, _front_w - 0.18, [g + 0.32, g + 2.61], 7,
			Color("#303840"), ALEJE2_FRAME, [], M_PAVILION, 0.32)
	kit_ledge(0.04, _front_w - 0.04, g + 2.61, 0.67, ALEJE2_FRAME, 0.32)
	_g = g
	kit_lobby(cols[1] - 0.47, cols[1] + 0.47, 2.23, Color("#ffe2bd"))
	kit_face(0.15)
	kit_door(cols[3] + 0.28, g + 0.13, 2.37, 0.59, Color("#433c3c"), Color("#72473e"))


func _aleje4a_smolna(block: PackedVector2Array, floor: float, eave: float) -> void:
	var rows := [floor + 4.2, floor + 7.1, floor + 10.0, floor + 12.9, floor + 15.8, floor + 18.7]
	for edge: int in 5:
		var a := block[edge]
		var b := block[edge + 1]
		kit_front_out(a, b, _out(block, a, b))
		kit_flat(6.0, true)
		kit_night("flats_warm")
		if edge in [1, 3]:
			continue
		var g := _ground_under(PackedVector2Array([a, b]))
		if edge == 2:
			kit_panes([_front_w * 0.23, _front_w * 0.75], rows, 1.65, 1.40, ALEJE2_GLASS)
			kit_stair_strip(_front_w * 0.5, floor + 3.37, eave - 0.64, 0.37,
					ALEJE2_TRIM, Color("#d7e8ff"), 2.90, true)
			var u := _front_w * 0.5
			kit_door(u, g + 0.35, 2.32, 0.61, ALEJE2_GREY.lightened(0.13), Color("#453b37"))
			_kbox(u - 0.88, u + 0.88, -0.03, 0.48, g - 0.22, g + 0.35, ALEJE2_GREY.darkened(0.19))
			_kbox(u - 0.88, u + 0.88, 0.45, 0.78, g - 0.15, g + 0.17, ALEJE2_GREY.darkened(0.19))
		else:
			kit_panes([_front_w * 0.48], rows, 1.84, 1.51, ALEJE2_GLASS)
			for y: float in rows:
				kit_balcony_run(_front_w * 0.13, _front_w * 0.86, y - 0.26, Rail.SCREEN,
						Color("#4f5355"), ALEJE2_GREY.darkened(0.2), 0.76, ALEJE2_GREY)
			var left := 0.12
			var right := _front_w - 0.12
			var front := 1.65
			var shop_ground := _ground_under(PackedVector2Array([_w(left, front), _w(right, front)]))
			var head := shop_ground + 3.13
			_kbox(left, right, -0.05, front, shop_ground - 0.44, head, ALEJE2_GREY.darkened(0.15))
			kit_face(front)
			kit_curtain_grid(left + 0.19, right - 0.19, [shop_ground + 0.19, head - 0.25], 2,
					Color("#28343d"), Color("#493d39"), [], M_PAVILION, 0.20)
			kit_ledge(left - 0.06, right + 0.06, head - 0.26, 0.32, ALEJE2_GREY.darkened(0.30), 0.13)
			_collide(PackedVector2Array([_w(left, 0.0), _w(left, front), _w(right, front), _w(right, 0.0)]),
					false)


func _aleje_house_dormer(u: float, v: float, width: float, y: float, panes: int, roof: Color) -> void:
	_aleje6_frame()
	var dormer := _rect(u, v, width * 0.5, 0.72)
	_prism(dormer, y - 0.34, y + 0.97, roof.darkened(0.2), roof, M_STONE, M_STONE)
	kit_front_out(dormer[3], dormer[2], Vector2(-ALEJE6_A.y, ALEJE6_A.x))
	kit_ribbon(0.20, _front_w - 0.20, y + 0.085, 0.67, (_front_w - 0.4) / panes,
			ALEJE2_TRIM.darkened(0.1), ALEJE2_GLASS)


# --- SOWA CLUB and the Aleje 6 end block ----------------------------------------------------
# The OSM commercial ring encloses both sites. The seam follows the western LoD2 wall of No. 6.
const ALEJE6_O := Vector2(-78.3, 150.6)
const ALEJE6_A := Vector2(0.929, -0.370)
const ALEJE6_SEAM := 36.85
const SOWA_HALL := Rect2(0.0, 0.0, 23.0, 16.67)
const SOWA_UPPER := Rect2(0.0, 6.4, 23.0, 10.27)
const SOWA_REAR := Rect2(7.0, -5.4, 16.0, 5.4)
const SOWA_LINK := Rect2(23.0, -5.4, ALEJE6_SEAM - 23.0, 22.7)
const SOWA_ANNEX := Rect2(-6.6, 3.96, 6.6, 12.71)
const SOWA_ENTRY := Rect2(-6.6, 3.96, 6.6, 5.7)
const SOWA_STONE := Color("#a5a096")
const SOWA_CREAM := Color("#d6d3c9")
const SOWA_GREEN := Color("#526f61")
const SOWA_REAR_ROOF := Color("#617970")
const SOWA_DARK_ROOF := Color("#4b4d53")
const SOWA_GLASS := Color("#4b687a")
const SOWA_FRAME := Color("#21292e")
const ALEJE6_WALL := Color("#d6d2c6")
const ALEJE6_ROOF := Color("#535357")
const ALEJE6_TOP := 26.3
const ALEJE6_EAVE := 24.95
const SOWA_PINK := Color("#e23cf5")
const SOWA_RED := Color("#ff441e")
const SOWA_BLUE := Color("#428eff")
const SOWA_TUBE := Color("#9ccaff")
const ALEJE6_FRAME := Color("#f2efe6")
const ALEJE6_RAIL := Color("#51585d")
const ALEJE6_GLASS := Color("#5f7181")
const ALEJE6_STREET_STONE := Color("#aeada7")
const ALEJE6_CLUB_BLACK := Color("#202127")
const ALEJE6_CLUB_BLUE := Color("#123f93")
const ALEJE6_CLUB_RED := Color("#cb262d")
const ALEJE6_DOOR_U := 6.2
## How far past the door's apron the pavement wordmark is cast, onto the lawn.
const ALEJE6_CAST := 3.6


func _aleje6_frame() -> void:
	_o = ALEJE6_O
	_a = ALEJE6_A.normalized()
	_b = Vector2(-_a.y, _a.x)


func _find_sowa() -> void:
	var outline := _outline_at(Vector2(-55.2, 145.6))
	if outline.is_empty():
		return
	var annex := _outline_at(Vector2(-77.55, 161.4))
	_aleje6_frame()
	var west := Geometry2D.intersect_polygons(outline, _lrect(Rect2(-10, -10, ALEJE6_SEAM + 10, 35)))
	if not annex.is_empty():
		west.append(annex)
	_add_site("sowa", west)
	_find_jerozolimskie6(outline)


func _find_jerozolimskie6(outline: PackedVector2Array) -> void:
	var east := Geometry2D.intersect_polygons(outline, _lrect(Rect2(ALEJE6_SEAM, -10, 20, 35)))
	_add_site("jerozolimskie6", east)


func _build_sowa(_site: Dictionary) -> void:
	_aleje6_frame()
	var hall := _lrect(SOWA_HALL)
	var upper := _lrect(SOWA_UPPER)
	var rear := _lrect(SOWA_REAR)
	var annex := _lrect(SOWA_ANNEX)
	var entry := _lrect(SOWA_ENTRY)
	var link := _lrect(SOWA_LINK)
	var f := _ground_under(hall)
	var a := _ground_under(annex)
	var l := _ground_under(link)
	_prism(hall, f - 0.55, f + 3.65, SOWA_STONE, SOWA_STONE, M_STONE, M_STONE)
	_prism(hall, f + 3.65, f + 7.9, SOWA_CREAM, SOWA_REAR_ROOF, M_STONE, M_STONE)
	_prism(rear, _ground_under(rear) - 0.55, f + 7.9, SOWA_CREAM, SOWA_REAR_ROOF, M_STONE, M_STONE)
	_prism(upper, f + 7.9, f + 9.55, SOWA_CREAM, SOWA_GREEN, M_STONE, M_STONE)
	_prism(annex, a - 0.55, a + 3.85, SOWA_CREAM, SOWA_DARK_ROOF, M_STONE, M_STONE)
	_prism(entry, a + 3.85, a + 8.5, SOWA_CREAM, SOWA_CREAM.darkened(0.2), M_STONE, M_STONE)
	# The dark retaining stone also keeps the existing curb lamp's wash below the glass.
	_prism(link, l - 0.55, l + 2.8, Color("#827e73"), Color(0, 0, 0, 0), M_STONE, M_STONE)
	_prism(link, l + 2.8, l + 5.45, SOWA_CREAM, SOWA_DARK_ROOF, M_STONE, M_STONE)
	_lbox(29.9, 13.3, 6.9, 3.95, l + 5.45, l + 5.8, SOWA_STONE, M_STONE, SOWA_GREEN)
	_collide(_lpoly([[ALEJE6_SEAM, -5.4], [7.0, -5.4], [7.0, 0.0], [0.0, 0.0], [0.0, 3.96],
			[-6.6, 3.96], [-6.6, 16.67], [23.0, 16.67], [23.0, 17.3], [ALEJE6_SEAM, 17.3]]), false)
	kit_ledge_ring(hall, f + 0.75, 0.22, SOWA_STONE.darkened(0.24), 0.045)
	_sowa_hall(hall, upper, f)
	_sowa_entrance(annex, entry, a)
	_sowa_link(link, l)
	_sowa_roofs_and_plinth(f, l)


func _build_jerozolimskie6(_site: Dictionary) -> void:
	_aleje6_frame()
	var block := _lpoly([[ALEJE6_SEAM, -1.7], [49.43, -1.7], [49.65, 13.62], [ALEJE6_SEAM, 13.62]])
	var podium := _lpoly([[ALEJE6_SEAM, -5.4], [49.42, -5.9], [49.65, 17.38], [ALEJE6_SEAM, 17.3]])
	var g := _ground_under(block)
	var p := _ground_under(podium)
	_g = g
	_prism(podium, p - 0.55, g + 3.2, ALEJE6_WALL, ALEJE6_ROOF, M_STONE, M_STONE)
	var keep := _mode
	_mode = M_STONE
	for i in block.size():
		var a := block[i]
		var b := block[(i + 1) % block.size()]
		if i == 2:
			kit_flood(FLOOD_RED)
		_wall(a, b, g + 3.2, g + ALEJE6_EAVE, _out(block, a, b),
				ALEJE6_STREET_STONE if i == 2 else ALEJE6_WALL)
		_flood = false
	_mode = keep
	# Sample the grade halfway along each street wall. The west edge meets the link.
	_collide(PackedVector2Array([podium[0], podium[0].lerp(podium[1], 0.5), podium[1],
			podium[2], podium[2].lerp(podium[3], 0.5), podium[3]]), false)
	_aleje6_facade(block, podium, g, p)
	_aleje6_roof(block, g)


func _sowa_hall(hall: PackedVector2Array, upper: PackedVector2Array, f: float) -> void:
	var west := -ALEJE6_A
	var south := Vector2(-ALEJE6_A.y, ALEJE6_A.x)
	_g = f
	kit_front_out(hall[2], hall[3], south)
	kit_flat(0.0)  # Profile: glass_lantern
	kit_night("glass_lantern")
	var transom := f + 6.59
	var sill := f + 3.76
	var cuts := [f + 3.76, transom, f + 9.42]
	var mullions := Color("#13191d")
	# Fourteen full bays, with a narrow final pane where the hall meets the link.
	kit_curtain_grid(0.0, 22.28, cuts, 14, SOWA_GLASS, mullions, [], M_CLUB_GLASS, 0.22, 0.24, true)
	kit_curtain_grid(22.28, 23.0, cuts, 1, SOWA_GLASS, mullions, [], M_CLUB_GLASS, 0.22, 0.24, true)
	kit_curtain_grid(0.0, 23.0, [f + 2.1, f + 3.65], 13, SOWA_GLASS.darkened(0.3),
			SOWA_FRAME, [], M_CLUB_GLASS, 0.084, 0.11, true)
	kit_shade(0.0, 23.0, f + 3.72, 0.07, SOWA_STONE)
	kit_edge_line(Vector2(0, f + 9.48), Vector2(23, f + 9.48), SOWA_PINK, 0.19)
	# Night photo 2020-06-22: the neon frames the glazing as two rectangles (roof, sill and three posts).
	kit_edge_line(Vector2(0, sill), Vector2(23, sill), SOWA_PINK, 0.14)
	kit_edge_line(Vector2(0, transom), Vector2(23, transom), SOWA_PINK.darkened(0.2), 0.09, M_NIGHT_LAMP)
	kit_scalloped_line(0.22, 22.78, f + 9.21, 12, SOWA_PINK)
	for u: float in [0.08, 11.14, 22.92]:
		# The posts stop short of the two rails: lines crossing at one depth flicker.
		kit_edge_line(Vector2(u, sill + 0.07), Vector2(u, f + 9.385), SOWA_PINK, 0.14)
	# Stand the word above the west quarter, on an open rail above the roof.
	_kbox(0.38, 5.73, -0.47, -0.35, f + 10.91, f + 11.02, SOWA_FRAME)
	for u: float in [0.63, 3.05, 5.48]:
		_kbox(u - 0.035, u + 0.035, -0.48, -0.36, f + 9.55, f + 11.68, SOWA_FRAME)
	kit_face(-0.32)
	kit_letters("SOWA", 3.05, f + 11.02, 1.61, SOWA_RED, M_LAMP, true)
	_kquad(5.64, 11.27, f + 10.93, f + 12.49, -0.35, Color("#111421"), M_NIGHT_LAMP)
	kit_letters("CLUB", 8.45, f + 11.02, 1.44, SOWA_BLUE, M_NIGHT_LAMP)
	kit_front_out(upper[0], upper[3], west)
	kit_curtain_grid(0.0, _front_w, [f + 3.76, f + 6.15, f + 9.42], 7, SOWA_GLASS, SOWA_FRAME,
			[], M_CLUB_GLASS, 0.084, 0.11, true)
	_sowa_return_edges(sill, f + 9.48)
	_kbox(5.15, 9.8, -0.28, -0.17, f + 9.93, f + 10.04, SOWA_FRAME)
	for u: float in [5.3, 9.65]:
		_kbox(u - 0.035, u + 0.035, -0.28, -0.17, f + 9.55, f + 10.53, SOWA_FRAME)
	kit_face(-0.14)
	kit_letters("CLUB", 7.48, f + 10.05, 1.14, Color("#edf4ff"), M_LAMP + 0.5)
	kit_front_out(upper[1], upper[2], ALEJE6_A)
	kit_curtain_grid(0.0, _front_w, [f + 5.85, f + 7.4, f + 9.42], 6, SOWA_GLASS, SOWA_FRAME,
			[], M_CLUB_GLASS, 0.084, 0.11, true)
	_sowa_return_edges(f + 5.85, f + 9.48)
	# The north shoulder is solid below the roof strip.
	kit_front_out(upper[0], upper[1], -south)
	kit_edge_line(Vector2(0.04, f + 9.48), Vector2(_front_w - 0.04, f + 9.48),
			SOWA_PINK, 0.14, M_NIGHT_LAMP)


func _sowa_return_edges(sill: float, eave: float) -> void:
	kit_edge_line(Vector2(0, eave), Vector2(_front_w, eave), SOWA_PINK, 0.19)
	kit_edge_line(Vector2(0, sill), Vector2(_front_w, sill), SOWA_PINK, 0.14, M_NIGHT_LAMP)
	for u: float in [0.075, _front_w - 0.075]:
		kit_edge_line(Vector2(u, sill + 0.073), Vector2(u, eave - 0.098),
				SOWA_PINK, 0.14, M_NIGHT_LAMP)


func _sowa_entrance(annex: PackedVector2Array, entry: PackedVector2Array, a: float) -> void:
	_g = a
	kit_front_out(annex[0], annex[3], -ALEJE6_A)
	kit_door(3.1, a + 0.1, 2.7, 1.15, SOWA_FRAME, SOWA_GLASS.darkened(0.32))
	kit_canopy(3.1, a + 2.94, 2.44, 1.64, SOWA_CREAM, SOWA_CREAM)
	# The short rail starts beyond the door swing on the lawn side of the approach.
	var rail_ground := _ground_under(PackedVector2Array([_w(4.95, 1.28), _w(7.85, 1.28)]))
	for u: float in [4.95, 6.4, 7.85]:
		_kbox(u - 0.027, u + 0.027, 1.245, 1.315, rail_ground - 0.18, rail_ground + 0.86, SOWA_FRAME)
	for y: float in [rail_ground + 0.42, rail_ground + 0.88]:
		_kbox(4.89, 7.91, 1.25, 1.31, y - 0.03, y + 0.03, SOWA_FRAME)
	kit_curtain_grid(5.76, _front_w, [a + 0.72, a + 1.86, a + 3.0], 5,
			SOWA_GLASS.darkened(0.35), SOWA_FRAME)
	kit_shade(5.76, _front_w, a + 3.18, 0.15, SOWA_STONE)
	_kbox(0.35, 5.5, -0.25, -0.12, a + 8.74, a + 9.62, Color("#263441"))
	for u: float in [0.53, 5.3]:
		_kbox(u - 0.035, u + 0.035, -0.23, -0.15, a + 8.5, a + 9.55, SOWA_FRAME)
	kit_face(-0.09)
	kit_letters("CITY 25", 2.92, a + 8.93, 0.52, Color("#e7ae97"))
	kit_front_out(annex[2], annex[3], Vector2(-ALEJE6_A.y, ALEJE6_A.x))
	kit_curtain_grid(0.0, _front_w, [a + 0.72, a + 1.86, a + 3.0], 4,
			SOWA_GLASS.darkened(0.35), SOWA_FRAME)
	# The tower's sign faces the approach. The old small daytime plate stays on its lawn return.
	kit_front_out(entry[2], entry[3], Vector2(-ALEJE6_A.y, ALEJE6_A.x))
	_kquad(0.42, 6.18, a + 8.42, a + 10.06, 0.04, Color("#111421"), M_NIGHT_LAMP)
	kit_face(0.04)
	kit_letters("RESTAURANT", 3.3, a + 9.56, 0.42, SOWA_PINK, M_NIGHT_LAMP)
	kit_letters("CITY", 2.42, a + 8.56, 0.86, SOWA_TUBE, M_NIGHT_LAMP)
	kit_letters("25", 4.81, a + 8.56, 0.86, SOWA_RED, M_NIGHT_LAMP)
	kit_face(0.0)
	kit_edge_line(Vector2(0.44, a + 8.35), Vector2(6.16, a + 8.35), SOWA_PINK, 0.13, M_NIGHT_LAMP)
	for u: float in [0.48, 6.12]:
		kit_edge_line(Vector2(u, a + 4.0), Vector2(u, a + 8.27), SOWA_PINK, 0.11, M_NIGHT_LAMP)
	kit_letters("GRILL", 2.06, a + 7.55, 0.37, SOWA_RED, M_NIGHT_LAMP)
	kit_letters("BAR", 4.56, a + 7.14, 0.37, Color("#6bf1a4"), M_NIGHT_LAMP)
	kit_letters("MENU", 1.97, a + 6.85, 0.34, Color("#ffc975"), M_NIGHT_LAMP)
	_kquad(2.08, 4.52, a + 5.16, a + 6.47, 0.04, Color("#171d80"), M_NIGHT_LAMP)
	kit_face(0.035)
	kit_letters("PEPSZI", 3.3, a + 5.58, 0.4, SOWA_TUBE, M_NIGHT_LAMP)


func _sowa_link(link: PackedVector2Array, l: float) -> void:
	_g = l
	var south := Vector2(-ALEJE6_A.y, ALEJE6_A.x)
	kit_front_out(link[2], link[3], south)
	kit_curtain_grid(0.0, _front_w, [l + 2.8, l + 5.3], 8, SOWA_GLASS.darkened(0.28),
			SOWA_FRAME, [], M_CLUB_GLASS, 0.084, 0.11, true)
	kit_ledge(0.0, _front_w, l + 2.48, 0.23, SOWA_STONE, 0.15)
	var door := _front_w - 3.05
	kit_edge_line(Vector2(0.04, l + 5.3), Vector2(_front_w - 0.04, l + 5.3), SOWA_PINK, 0.16)
	kit_edge_line(Vector2(0.04, l + 2.8), Vector2(door - 1.16, l + 2.8), SOWA_PINK, 0.16)
	kit_edge_line(Vector2(door + 1.16, l + 2.8), Vector2(_front_w - 0.04, l + 2.8), SOWA_PINK, 0.16)
	for u: float in [0.075, _front_w - 0.075]:
		kit_edge_line(Vector2(u, l + 2.89), Vector2(u, l + 5.21), SOWA_PINK, 0.13, M_NIGHT_LAMP)
	var approach := _w(door, 0.3)
	var grade: float = map.terrain_height(approach.x, approach.y)
	kit_door(door, grade + 0.045, 2.62, 0.91, SOWA_FRAME, SOWA_GLASS.darkened(0.48))
	kit_raked_lattice_canopy(door - 0.65, grade + 2.82, 2.64, 2.95, Color("#516173"), SOWA_TUBE)
	# The diagonal sign is mounted to the front rib with a narrow raked fascia.
	kit_face(2.89)
	kit_edge_line(Vector2(door - 3.43, grade + 5.12), Vector2(door + 3.79, grade + 3.17),
			Color("#111421"), 0.73, M_NIGHT_LAMP)
	kit_face(3.02)
	kit_letters("SOWA", door - 2.19, grade + 4.45, 0.57, SOWA_RED, M_NIGHT_LAMP, false, -0.27)
	kit_letters("NIGHT CLUB", door + 1.43, grade + 3.47, 0.55, SOWA_BLUE, M_NIGHT_LAMP, false, -0.27)
	kit_face(0.055)
	var base := grade + 0.78
	kit_edge_line(Vector2(0.25, base), Vector2(door - 1.03, base), SOWA_PINK, 0.17, M_NIGHT_LAMP)
	kit_edge_line(Vector2(door + 1.03, base), Vector2(_front_w - 0.2, base), SOWA_PINK, 0.17, M_NIGHT_LAMP)
	kit_front_out(link[0], link[1], -south)
	var cols := kit_rhythm(1.0, 11.8, [1, 1, 1, -0.6, 1, 1, 1])
	kit_casements(cols, [l + 2.65], 1.44, 0.53, SOWA_FRAME, SOWA_GLASS.darkened(0.22),
			Bars.THIRDS, true, SOWA_STONE)
	kit_door(12.65, l + 0.1, 2.09, 0.62, SOWA_STONE, Color("#77796b"))
	kit_shade(0.0, _front_w, l + 5.42, 0.22, SOWA_CREAM)


func _sowa_roofs_and_plinth(f: float, l: float) -> void:
	_aleje6_frame()
	var coping := Color("#a9ae9e")
	# Low perimeter coping follows the two roof steps.
	for r: Rect2 in [Rect2(0.18, 6.62, 22.64, 9.82), Rect2(7.3, -5.14, 15.47, 11.26)]:
		var y := f + (9.55 if r.position.y > 0.0 else 7.9)
		_lbox(r.get_center().x, r.position.y, r.size.x * 0.5, 0.13, y, y + 0.31, coping)
		_lbox(r.get_center().x, r.end.y, r.size.x * 0.5, 0.13, y, y + 0.31, coping)
		for u: float in [r.position.x, r.end.x]:
			_lbox(u, r.get_center().y, 0.13, r.size.y * 0.5 - 0.13, y, y + 0.31, coping)
	var duct_wall := Color("#aaa99b")
	var duct_top := Color("#ced0c3")
	var duct := _lpoly([[2.96, 8.0], [16.8, 8.0], [16.8, 15.85], [16.16, 15.85],
			[16.16, 8.64], [3.6, 8.64], [3.6, 9.96], [2.96, 9.96]])
	_prism(duct, f + 9.55, f + 10.08, duct_wall, duct_top, M_STONE, M_STONE)
	var return_duct := _lpoly([[4.08, 10.04], [4.72, 10.04], [4.72, 11.52], [16.27, 11.52],
			[16.27, 12.16], [4.08, 12.16]])
	_prism(return_duct, f + 9.55, f + 9.95, duct_wall, duct_top, M_STONE, M_STONE)
	_lbox(3.55, 9.92, 1.04, 0.79, f + 9.55, f + 10.33, SOWA_CREAM)
	for u: float in [3.13, 3.93]:
		for v: float in [9.58, 10.26]:
			_lbox(u, v, 0.19, 0.18, f + 10.33, f + 10.56, SOWA_FRAME)
	_lbox(16.48, 15.54, 0.69, 0.5, f + 9.55, f + 10.22, SOWA_CREAM)
	for u: float in [16.13, 16.83]:
		_lbox(u, 15.55, 0.15, 0.22, f + 10.22, f + 10.43, SOWA_FRAME)
	_lbox(27.7, -2.3, 4.2, 1.4, l + 5.45, l + 5.64, Color("#586c77"))
	_lbox(32.45, 13.6, 0.27, 3.2, l + 5.8, l + 5.98, coping)
	_lbox(29.55, 16.85, 6.25, 0.12, l + 5.8, l + 6.0, coping)
	var bed := _lpoly([[0.9, 16.67], [22.9, 16.67], [20.7, 19.8], [3.7, 20.4]])
	var soil := _ground_under(bed)
	_prism(bed, soil - 0.45, soil + 0.7, SOWA_STONE, Color("#47563b"), M_STONE, M_STONE)
	_collide(PackedVector2Array([bed[1], bed[2], bed[3], bed[0]]), false)
	var previous_mode := _mode
	_mode = M_STONE
	_no_roof = true
	for i in 16:
		var u := 3.5 + float(i % 8) * 2.45 + (0.55 if i >= 8 else 0.0)
		var v := 17.39 if i < 8 else 18.86
		var crown := lerpf(1.22, 2.75, _hash01(u, v)) if i < 8 else lerpf(0.62, 1.65, _hash01(u, v))
		var col := Color("#40532f").lerp(Color("#64794a"), _hash01(v, u))
		var base := PackedVector2Array()
		var middle := PackedVector2Array()
		var top := PackedVector2Array()
		for j in 7:
			var angle := TAU * j / 7.0 + i * 0.5
			var offset := Vector2(cos(angle) * 1.47, sin(angle) * 1.02)
			base.append(_wl(Vector2(u, v) + offset * 0.68))
			middle.append(_wl(Vector2(u, v) + offset))
			top.append(_wl(Vector2(u + 0.1, v) + offset * 0.43))
		_frustum(base, soil + 0.67, middle, soil + 0.7 + crown * 0.42, col.darkened(0.12))
		_frustum(middle, soil + 0.7 + crown * 0.42, top, soil + 0.7 + crown, col, col.lightened(0.06))
	_no_roof = false
	_mode = previous_mode


func _aleje6_facade(block: PackedVector2Array, podium: PackedVector2Array, g: float, p: float) -> void:
	var south := Vector2(-ALEJE6_A.y, ALEJE6_A.x)
	var rows := [g + 4.45, g + 7.7, g + 10.95, g + 14.2, g + 17.45, g + 20.7]
	_g = g
	kit_front_out(block[0], block[3], -ALEJE6_A)
	kit_flat(0.0)  # Profile: office_rows
	kit_night("office_rows")
	kit_joints(0.0, _front_w, g + 3.25, g + 24.35, 1.12, 0.69, ALEJE6_WALL)
	kit_face(0.045)
	var cols := kit_rhythm(0.65, _front_w - 0.65, [1.15, 0.85, 1.15])
	kit_casements([cols[0], cols[2]], rows, 1.55, 1.12, ALEJE6_FRAME, ALEJE6_GLASS, Bars.THIRDS)
	for y: float in rows:
		kit_loggia(cols[1], y - 0.52, 2.34, 0.77, Rail.SCREEN, ALEJE6_RAIL, ALEJE6_WALL, ALEJE6_GLASS)
	kit_ledge(0, _front_w, g + 24.3, 0.3, ALEJE6_FRAME, 0.2)
	kit_shade(0, _front_w, g + 24.3, 0.28, ALEJE6_WALL)
	_kbox(0.24, _front_w - 0.24, -0.48, -0.11, g + 25.95, g + 27.85, ALEJE6_FRAME)
	kit_face(-0.08)
	kit_letters("JETLAG", _front_w / 2.0, g + 26.42, 1.03, Color("#365365"))
	kit_front_out(block[3], block[2], south)
	kit_flat(0.0)  # Profile: public_dark on the red-washed avenue face.
	kit_night("public_dark")
	kit_flood(FLOOD_RED)
	kit_joints(0.0, _front_w, g + 3.25, g + 24.35, 1.25, 0.69, ALEJE6_STREET_STONE)
	kit_face(0.045)
	cols = kit_rhythm(0.35, _front_w - 0.3, [1, 1.25, 1.1])
	for y: float in rows:
		for u: float in [cols[0], cols[1]]:
			kit_casement(u, y, 1.62, 0.95, ALEJE6_FRAME, ALEJE6_GLASS, Bars.MULLION, true, Color.TRANSPARENT, false)
		kit_loggia(cols[2], y - 0.55, 2.5, 1.27, Rail.SCREEN, ALEJE6_RAIL, ALEJE6_STREET_STONE,
				ALEJE6_GLASS.darkened(0.62), 0.8, false)
	kit_shade(0.08, _front_w - 0.08, g + ALEJE6_EAVE - 0.1, 0.35, ALEJE6_STREET_STONE)
	_flood = false
	kit_front_out(block[0], block[1], -south)
	kit_night("office_rows")
	kit_joints(0.0, _front_w, g + 3.25, g + 24.35, 1.25, 0.69, ALEJE6_WALL)
	kit_face(0.045)
	cols = kit_rhythm(0.25, _front_w - 0.15, [-0.65, 1.35, 1.15])
	kit_casements([cols[1]], rows, 1.53, 1.04, ALEJE6_FRAME, ALEJE6_GLASS, Bars.THIRDS)
	for y: float in rows:
		kit_loggia(cols[0], y - 0.62, 2.65, 1.44, Rail.SCREEN, ALEJE6_RAIL, ALEJE6_WALL, ALEJE6_GLASS)
		kit_balcony_run(cols[0] - 1.43, cols[0] + 1.43, y - 0.58, Rail.SCREEN,
				ALEJE6_RAIL, ALEJE6_WALL, 0.61)
	kit_front_out(podium[2], podium[3], south)
	_aleje6_club_entry(g + 3.2)
	kit_front_out(podium[0], podium[1], -south)
	_g = p
	var lobby := _front_w - 3.5
	kit_wall(lobby - 1.16, lobby + 1.16, p + 0.05, p + 2.8, ALEJE6_RAIL)
	for side: float in [-1.0, 1.0]:
		var leaf := lobby + side * 0.55
		kit_lobby(leaf - 0.51, leaf + 0.51, 2.75, Color("#8eabc6"))
	kit_ledge(lobby - 1.46, lobby + 1.46, p + 2.83, 0.22, ALEJE6_WALL, 0.3)
	kit_door(lobby + 2.1, p + 0.08, 2.09, 0.5, SOWA_STONE, Color("#77796b"))


func _aleje6_club_entry(top: float) -> void:
	var u := ALEJE6_DOOR_U
	var at := _w(u, 0.075)
	_g = map.terrain_height(at.x, at.y)
	var y := _g
	kit_flood(FLOOD_RED)
	_kquad(0.0, _front_w, y - 0.42, top, 0.035, ALEJE6_CLUB_BLACK)
	kit_ledge(0.0, _front_w, top - 0.42, 0.43, ALEJE6_CLUB_BLACK, 0.16)
	kit_face(0.045)
	var dark_glass := ALEJE6_GLASS.darkened(0.64)
	kit_curtain_grid(0.18, u - 1.47, [y + 0.24, y + 1.56, top - 0.49], 3, dark_glass, ALEJE6_CLUB_BLACK)
	kit_curtain_grid(u + 1.16, 10.43, [y + 0.28, y + 1.55], 2, dark_glass, ALEJE6_CLUB_BLACK)
	_kquad(u - 1.42, u - 0.86, y + 0.04, y + 1.99, 0.076, Color("#38363b"))
	_kquad(u - 0.77, u + 0.77, y + 0.045, top - 0.45, 0.08, ALEJE6_CLUB_BLUE)
	for leaf: float in [u - 0.37, u + 0.37]:
		_kquad(leaf - 0.268, leaf + 0.268, y + 1.05, y + 2.21, 0.106, Color("#293952"),
				M_PAVILION + 0.96875)
		_kquad(leaf - 0.13, leaf + 0.13, y + 0.94, y + 1.03, 0.107, Color("#a7afb6"), M_STEEL)
	kit_face(0.113)
	kit_letters("6", u + 0.4, y + 2.29, 0.29, Color("#ddebff"))
	kit_face(0.035)
	var zinc := Color("#a6acb3")
	kit_bent_duct(u + 0.95, y + 0.09, 0.76, top - y - 0.72, 0.127, zinc)
	kit_bent_duct(u - 1.8, top - 0.94, 0.75, 0.33, 0.082, zinc.darkened(0.15))
	for i in 2:
		var box := u + 2.32 + i * 1.08
		var h := top - 0.88 - i * 0.03
		_kbox(box - 0.35, box + 0.35, 0.055, 0.29, h - 0.25, h + 0.25, zinc)
		_kquad(box - 0.194, box + 0.194, h - 0.153, h + 0.153, 0.324, Color("#353739"))
		for k in 3:
			var grille := h + (k - 1) * 0.079
			_kquad(box - 0.19, box + 0.19, grille - 0.012, grille + 0.012, 0.353, zinc, M_STEEL)
	_aleje6_hello(11.13, y, top - 0.44)
	_flood = false
	_aleje6_projection(u)


func _aleje6_hello(u: float, y: float, top: float) -> void:
	var ink := Color("#2a1720")
	_kquad(u - 0.64, u + 0.64, y + 0.02, top, 0.073, ALEJE6_CLUB_RED)
	var shapes: Array = [
		[[0.51, 0.96], [0.75, 0.99], [0.87, 0.89], [0.76, 0.65], [0.54, 0.55], [0.69, 0.72], [0.71, 0.87]],
		[[0.16, 0.88], [0.34, 0.92], [0.45, 0.85], [0.32, 0.88], [0.22, 0.83]],
		[[0.5, 0.86], [0.63, 0.91], [0.7, 0.84], [0.61, 0.86], [0.53, 0.82]],
		[[0.45, 0.85], [0.42, 0.75], [0.52, 0.74], [0.49, 0.78]],
		[[0.28, 0.68], [0.43, 0.72], [0.57, 0.68], [0.49, 0.62], [0.34, 0.63]],
	]
	var normal := Vector3(_b.x, 0, _b.y)
	for shape: Array in shapes:
		var outline := PackedVector2Array()
		for q: Array in shape:
			outline.append(Vector2(u - 0.61 + q[0] * 1.22, lerpf(y, top, q[1])))
		var tris := Geometry2D.triangulate_polygon(outline)
		for i in range(0, tris.size(), 3):
			var points: Array[Vector3] = []
			for j in 3:
				var q := outline[tris[i + j]]
				var xz := _w(q.x, 0.103)
				points.append(Vector3(xz.x, q.y, xz.y))
			_tri(points[0], points[1], points[2], normal, ink, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, top - y)
	kit_face(0.07)
	kit_letters("HELLO", u, y + 0.52, 0.27, ink)


func _aleje6_projection(u: float) -> void:
	# Squared, slightly slanted strokes echo the pavement wordmark in the night reference. Cast
	# past the footway onto the lawn (F, 2026-12-14): under the door the queue hid it.
	var letters: Array = [
		[[[0, 1], [0, 0], [0.56, 0]]],
		[[[0, 1], [0, 0.13], [0.12, 0], [0.48, 0], [0.6, 0.13], [0.6, 1]]],
		[[[0.6, 1], [0.10, 1], [0, 0.86], [0, 0.60], [0.1, 0.5], [0.5, 0.5], [0.6, 0.4], [0.6, 0.14], [0.5, 0], [0, 0]]],
		[[[0, 1], [0.6, 1]], [[0.30, 0.94], [0.30, 0]]],
		[[[0.6, 1], [0, 1], [0, 0], [0.60, 0]], [[0.07, 0.5], [0.49, 0.5]]],
		[[[0, 0], [0, 1], [0.48, 1], [0.6, 0.85], [0.6, 0.65], [0.48, 0.49], [0.07, 0.49]], [[0.23, 0.43], [0.6, 0]]],
		[[[0, 0], [0, 1]], [[0.56, 1], [0.08, 0.50], [0.6, 0]]],
		[[[0, 0.47], [0, 0.84], [0.13, 1], [0.47, 1], [0.6, 0.84], [0.6, 0.16],
			[0.47, 0], [0.13, 0], [0, 0.16], [0, 0.47]]],
	]
	var white := Color("#b9cdc5")
	var green := Color("#7fad84")
	var left := u - 3.28
	for i in letters.size():
		for stroke: Array in letters[i]:
			var path := PackedVector2Array()
			for q: Array in stroke:
				path.append(Vector2(left + i * 0.83 + q[0] + q[1] * 0.16, ALEJE6_CAST + 2.10 - q[1] * 1.24))
			kit_paving_trace(path, 0.14, white)
	kit_paving_trace(PackedVector2Array([
		Vector2(left + 1.08, ALEJE6_CAST + 2.26), Vector2(left - 0.26, ALEJE6_CAST + 2.26), Vector2(left - 0.44, ALEJE6_CAST + 2.06),
		Vector2(left - 0.24, ALEJE6_CAST + 0.84), Vector2(left - 0.02, ALEJE6_CAST + 0.64), Vector2(left + 1.3, ALEJE6_CAST + 0.64),
	]), 0.091, green)
	kit_paving_trace(PackedVector2Array([
		Vector2(left + 5.29, ALEJE6_CAST + 0.64), Vector2(left + 6.77, ALEJE6_CAST + 0.64), Vector2(left + 6.95, ALEJE6_CAST + 0.84),
		Vector2(left + 6.75, ALEJE6_CAST + 2.06), Vector2(left + 6.53, ALEJE6_CAST + 2.26), Vector2(left + 5.1, ALEJE6_CAST + 2.26),
	]), 0.091, green)


func _aleje6_roof(block: PackedVector2Array, g: float) -> void:
	_aleje6_frame()
	var y := g + ALEJE6_TOP
	var deck := block.duplicate()
	var shoulder_depth := 3.03
	deck[2] = block[2].move_toward(block[1], shoulder_depth)
	deck[3] = block[3].move_toward(block[0], shoulder_depth)
	var eave := g + ALEJE6_EAVE
	var rise := y - eave
	var west := Vector3(-_a.x, 0.0, -_a.y)
	var east := Vector3(_a.x, 0.0, _a.y)
	var n := Vector3(_b.x * rise, shoulder_depth, _b.y * rise).normalized()
	var keep := _mode
	_mode = M_STONE
	for i: int in [0, 1, 3]:
		var j := (i + 1) % deck.size()
		_wall(deck[i], deck[j], eave, y, _out(deck, deck[i], deck[j]), ALEJE6_WALL)
	_cap(deck, y, ALEJE6_ROOF)
	var west_eave := Vector3(block[3].x, eave, block[3].y)
	var east_eave := Vector3(block[2].x, eave, block[2].y)
	var west_ridge := Vector3(deck[3].x, y, deck[3].y)
	var east_ridge := Vector3(deck[2].x, y, deck[2].y)
	_quad(west_eave, east_eave, east_ridge, west_ridge, n, ALEJE6_ROOF)
	_tri(west_eave, Vector3(deck[3].x, eave, deck[3].y), west_ridge, west, ALEJE6_WALL,
			Vector2(0.0, ALEJE6_EAVE), Vector2(shoulder_depth, ALEJE6_EAVE),
			Vector2(shoulder_depth, ALEJE6_TOP), ALEJE6_TOP)
	_tri(east_eave, Vector3(deck[2].x, eave, deck[2].y), east_ridge, east, ALEJE6_WALL,
			Vector2(0.0, ALEJE6_EAVE), Vector2(shoulder_depth, ALEJE6_EAVE),
			Vector2(shoulder_depth, ALEJE6_TOP), ALEJE6_TOP)
	# Two low dark roof openings, set into pale rims on the south-facing slope.
	for u: float in [42.6, 46.8]:
		for rim: bool in [true, false]:
			var half_width := 0.78 if rim else 0.64
			var start := 0.62 if rim else 0.72
			var end := 1.64 if rim else 1.52
			var offset := 0.03 if rim else 0.06
			var corners: Array[Vector3] = []
			for p: Vector2 in [Vector2(u - half_width, start), Vector2(u + half_width, start),
					Vector2(u + half_width, end), Vector2(u - half_width, end)]:
				var q := _w(p.x, 13.62 - p.y)
				corners.append(Vector3(q.x, eave + rise * p.y / shoulder_depth, q.y) + n * offset)
			_quad(corners[0], corners[1], corners[2], corners[3], n,
					Color("#a5a39b") if rim else Color("#30383e"))
	_mode = keep
	kit_ledge_ring(deck, y - 0.2, 0.2, ALEJE6_WALL, 0.08)
	for r: Rect2 in [Rect2(37.1, -1.42, 12.18, 11.76), Rect2(40.6, 0.8, 6.15, 1.85),
			Rect2(39.55, 9.08, 4.2, 1.56), Rect2(46.55, 6.15, 1.3, 1.1), Rect2(42.3, 4.02, 0.82, 0.89)]:
		if r.size.x > 10.0:
			for v: float in [r.position.y, r.end.y]:
				_lbox(r.get_center().x, v, r.size.x * 0.5, 0.12, y, y + 0.48, ALEJE6_WALL)
			for u: float in [r.position.x, r.end.x]:
				_lbox(u, r.get_center().y, 0.12, r.size.y * 0.5 - 0.12, y, y + 0.48, ALEJE6_WALL)
		else:
			_lbox(r.get_center().x, r.get_center().y, r.size.x * 0.5, r.size.y * 0.5,
					y, y + 0.37 + r.size.x * 0.1, Color("#79797a"))


const GC_WALL := Color("#b3a27f")          # dark ochre sandstone front (spec)
const GC_BASE := Color("#8f8c85")          # grey rusticated ground floor (spec)
const GC_TRIM := Color("#efece4")          # white frames, string courses and cornice (spec)
const GC_COURT := Color("#c9bd9f")         # courtyard render (spec)
const GC_ROOF := Color("#5b5f63")          # dark grey hipped roofs (spec)
const GC_GLASS := Color("#4a5660")         # window glass (spec)
const GC_GLASSES := [Color("#4a5660"), Color("#536068"), Color("#434e57"), Color("#59656c")]  # glass tones
const GC_DOOR := Color("#5a3e2a")          # wooden entrance doors (spec)
const GC_GLOW := Color("#ffd9a0")          # warm night entrance glow (M_LAMP / M_PAVILION)
const GC_BASE_H := 5.5                     # rusticated ground floor height
const GC_WALL_H := 17.0                    # top of upper storeys
const GC_EAVE_H := 18.0                    # top of frieze and main cornice
const GC_ATTIC_H := 1.0                    # attic height over risalits and corner pavilions
const GC_ROOF_H := 1.4                     # low flat-ish dark grey roof rise over wings (3D Tiles)


## Builds Gmach Chemii from its mapped outline: four 18 m neo-Renaissance wings round an inner
## courtyard, rusticated grey base, three-part central entrance risalit with steps, three wooden
## doors, warm night lanterns and giant columns, four corner pavilions with paired pilasters and
## attics, round-top upper windows, crowning cornice, hipped roofs, and outline collision.
func _build_gmach_chemii(site: Dictionary) -> void:
	var raw: PackedVector2Array = site.get("raw", PackedVector2Array())
	if raw.size() < 3:
		return
	var m := _gc_frame(raw)
	if m.is_empty():
		return
	var g := _ground_under(raw)
	_g = g
	_mode = M_STONE
	_gc_set_frame(m)
	var outer := _gc_outer_ring(m)
	var court := kit_ccw(_urect(m["cu0"], m["cu1"], m["cv0"], m["cv1"]))
	_gc_main_walls(m, outer, court, g)
	_gc_risalit(m, g)
	_gc_dress_outer(m, g)
	_gc_dress_court(m, g)
	_gc_roofs(m, g)
	_collide(raw)
	_mode = M_STONE


## Restores Gmach Chemii's main local frame (+u SE->NW along Noakowskiego, +v outward NE).
func _gc_set_frame(m: Dictionary) -> void:
	_o = m["o"]
	_a = m["a"]
	_b = m["b"]
	kit_face(0.0)


## Derives Gmach Chemii's local symmetry frame and wing/risalit/pavilion bounds directly from
## its 56-node OSM outline, discarding sub-1.5 m corner wiggles.
func _gc_frame(raw: PackedVector2Array) -> Dictionary:
	var poly := kit_ccw(raw)
	var n := poly.size()
	var want_ne := Vector2(0.743, -0.669).normalized()
	var front_pts: Array[Vector2] = []
	for i in n:
		var a := poly[i]
		var b := poly[(i + 1) % n]
		if a.distance_to(b) > 15.0 and _out(poly, a, b).dot(want_ne) > 0.90:
			front_pts.append(a)
			front_pts.append(b)
	if front_pts.size() < 2:
		return {}
	# Extreme NW and SE endpoints of the Noakowskiego front line (smaller x+z is NW).
	var p_nw := front_pts[0]
	var p_se := front_pts[0]
	for p in front_pts:
		if p.x + p.y < p_nw.x + p_nw.y:
			p_nw = p
		if p.x + p.y > p_se.x + p_se.y:
			p_se = p
	var axis_a := (p_nw - p_se).normalized()
	var out_b := Vector2(-axis_a.y, axis_a.x)
	var origin := (p_nw + p_se) * 0.5
	_o = origin
	_a = axis_a
	_b = out_b
	var front_hw := p_nw.distance_to(p_se) * 0.5
	var u_min := INF
	var u_max := -INF
	var v_min := INF
	var ris_u0 := INF
	var ris_u1 := -INF
	var ris_v_tower := 3.6
	var ris_v_mid := 2.8
	var mid_u0 := -4.9
	var mid_u1 := 4.9
	var v_fpav_front := -6.75
	var v_fpav_back := -16.25
	var v_rpav_front := -54.95
	var v_back_wing := -63.30
	var side_se := -42.30
	var side_nw := 42.50
	var rpav_se_u := -29.10
	var rpav_nw_u := 29.50
	for p in poly:
		var l := _local(p)
		u_min = minf(u_min, l.x)
		u_max = maxf(u_max, l.x)
		v_min = minf(v_min, l.y)
		if l.y > 1.5:
			ris_u0 = minf(ris_u0, l.x)
			ris_u1 = maxf(ris_u1, l.x)
			ris_v_tower = maxf(ris_v_tower, l.y)
	# Refine side-wing, rear-wing and recessed central entrance coordinates from long edges.
	for i in n:
		var a := poly[i]
		var b := poly[(i + 1) % n]
		var ln := a.distance_to(b)
		var out := _out(poly, a, b)
		var ml := _local((a + b) * 0.5)
		if ln > 25.0 and out.dot(-out_b) > 0.90:
			v_back_wing = ml.y
		elif ln > 25.0 and out.dot(-axis_a) > 0.90:
			side_se = ml.x
		elif ln > 25.0 and out.dot(axis_a) > 0.90:
			side_nw = ml.x
		elif ln > 6.0 and ln < 12.0 and out.dot(out_b) > 0.90 and ml.y < -4.0 and ml.y > -10.0:
			v_fpav_front = ml.y
		elif ln > 4.0 and ln < 8.0 and out.dot(out_b) > 0.90 and absf(ml.x) < 5.5 and ml.y > 2.0 and ml.y < 3.3:
			ris_v_mid = minf(ml.y, ris_v_tower - 0.80)
	if ris_u0 >= ris_u1:
		ris_u0 = -10.9
		ris_u1 = 10.9
	mid_u0 = ris_u0 + 6.0
	mid_u1 = ris_u1 - 6.0
	var cv0 := v_back_wing + 13.3
	var cv1 := v_fpav_back
	var uc := (rpav_se_u + rpav_nw_u) * 0.5
	return {
		"o": origin, "a": axis_a, "b": out_b,
		"front_hw": front_hw,
		"u_se": u_min, "u_nw": u_max,
		"side_se": side_se, "side_nw": side_nw,
		"ris_u0": ris_u0, "ris_u1": ris_u1,
		"mid_u0": mid_u0, "mid_u1": mid_u1,
		"ris_v_tower": ris_v_tower, "ris_v_mid": ris_v_mid,
		"v_fpav_front": v_fpav_front, "v_fpav_back": v_fpav_back,
		"v_rpav_front": v_rpav_front,
		"v_back_wing": v_back_wing, "v_back_pav": v_min,
		"rpav_se_u": rpav_se_u, "rpav_nw_u": rpav_nw_u,
		"cu0": rpav_se_u, "cu1": rpav_nw_u,
		"cv0": cv0, "cv1": cv1,
		# Central inner courtyard block (3D Tiles 2026-11-28): T-wing projecting from front wing,
		# dividing the courtyard into two large SE/NW light wells and a narrow SW passage.
		"in_nu0": uc - 7.0, "in_nu1": uc + 7.0,
		"in_u0": uc - 12.8, "in_u1": uc + 12.8,
		"in_v_join": cv1 - 6.0, "in_v0": cv0 + 6.0,
	}


## Builds the clean orthogonal 28-vertex outer plan ring of Gmach Chemii matching all four wings,
## four corner pavilions and the three-part central entrance risalit (no sub-1.5 m wiggles).
func _gc_outer_ring(m: Dictionary) -> PackedVector2Array:
	var fhw: float = m["front_hw"]
	var u_se: float = m["u_se"]
	var u_nw: float = m["u_nw"]
	var s_se: float = m["side_se"]
	var s_nw: float = m["side_nw"]
	var ru0: float = m["ris_u0"]
	var ru1: float = m["ris_u1"]
	var mu0: float = m["mid_u0"]
	var mu1: float = m["mid_u1"]
	var rvt: float = m["ris_v_tower"]
	var rvm: float = m["ris_v_mid"]
	var fpf: float = m["v_fpav_front"]
	var fpb: float = m["v_fpav_back"]
	var rpf: float = m["v_rpav_front"]
	var vbw: float = m["v_back_wing"]
	var vbp: float = m["v_back_pav"]
	var rse: float = m["rpav_se_u"]
	var rnw: float = m["rpav_nw_u"]
	return kit_ccw(_lpoly([
		[u_se, fpf], [-fhw, fpf], [-fhw, 0.0],
		[ru0, 0.0], [ru0, rvt], [mu0, rvt], [mu0, rvm],
		[mu1, rvm], [mu1, rvt], [ru1, rvt], [ru1, 0.0],
		[fhw, 0.0], [fhw, fpf], [u_nw, fpf],
		[u_nw, fpb], [s_nw, fpb], [s_nw, rpf], [u_nw, rpf], [u_nw, vbp],
		[rnw, vbp], [rnw, vbw], [rse, vbw], [rse, vbp],
		[u_se, vbp], [u_se, rpf], [s_se, rpf], [s_se, fpb], [u_se, fpb],
	]))


## A row of `n` dressed casements between u0 and u1 on the current front (sill at y, glass `h`
## tall, half-width `hw`), white frames with a cross, glass in four close tones (lean-kit refit
## 2026-11-28). Returns the centres, as kit_window_grid did, for the rustication and pilasters.
func _gc_casement_row(u0: float, u1: float, n: int, y: float, h: float, hw: float, sill: bool) -> Array[float]:
	var cols: Array[float] = []
	for u: float in _spread(u0, u1, n):
		cols.append(u)
	for c in cols.size():
		kit_casement(cols[c], y, h, hw, GC_TRIM, _gc_glass(c, int(y)), Bars.CROSS, sill)
	return cols


## One of four close glass tones for a window, by a stable hash of its column and floor.
func _gc_glass(c: int, r: int) -> Color:
	return GC_GLASSES[absi(hash(Vector2i(c, r))) % GC_GLASSES.size()]


## Draws horizontal rustication bands (kit_bands) only on ground-floor piers between openings
## so grooves never overlap window panes or doors.
func _gc_rusticate_piers(u0: float, u1: float, centres: Array, gap_hw: float, y0: float, y1: float) -> void:
	var cur := u0
	for c_var in centres:
		var c := float(c_var)
		var stop := c - gap_hw
		if stop - cur > 0.35:
			kit_bands(cur + 0.08, stop - 0.08, y0, y1, 1.25, GC_BASE)
		cur = maxf(cur, c + gap_hw)
	if u1 - cur > 0.35:
		kit_bands(cur + 0.08, u1 - 0.08, y0, y1, 1.25, GC_BASE)


## Builds Gmach Chemii's outer perimeter walls, inward-facing courtyard walls, roof deck with
## open courtyard hole, plinth, string courses and crowning cornice ring.
func _gc_main_walls(m: Dictionary, outer: PackedVector2Array, court: PackedVector2Array, g: float) -> void:
	var none := Color(0, 0, 0, 0)
	_prism(outer, g - 0.5, g + GC_BASE_H, GC_BASE, none, M_STONE)
	_prism(outer, g + GC_BASE_H, g + GC_WALL_H, GC_WALL, none, M_STONE)
	_prism(outer, g + GC_WALL_H, g + GC_EAVE_H, GC_WALL.lightened(0.05), none, M_STONE)
	# Inner courtyard walls facing inward toward the open court.
	var run := 0.0
	for i in court.size():
		var a := court[i]
		var b := court[(i + 1) % court.size()]
		var inward := -_out(court, a, b)
		_wall(a, b, g - 0.5, g + GC_WALL_H, inward, GC_COURT, run)
		_wall(a, b, g + GC_WALL_H, g + GC_EAVE_H, inward, GC_COURT.lightened(0.05), run)
		run += a.distance_to(b)
	_holes = [court]
	_cap(outer, g + GC_EAVE_H - 0.05, GC_ROOF.darkened(0.22))
	_holes = []
	# Courtyard ground paving inside the light wells and the central inner courtyard block (3D Tiles).
	_cap(court, g + 0.04, Color("#6e7174"))
	var nu0: float = m["in_nu0"]
	var nu1: float = m["in_nu1"]
	var iu0: float = m["in_u0"]
	var iu1: float = m["in_u1"]
	var nv_j: float = m["in_v_join"]
	var iv0: float = m["in_v0"]
	var cv1: float = m["cv1"]
	var inner_ring := kit_ccw(_lpoly([
		[nu0, cv1], [nu1, cv1], [nu1, nv_j], [iu1, nv_j],
		[iu1, iv0], [iu0, iv0], [iu0, nv_j], [nu0, nv_j],
	]))
	_prism(inner_ring, g - 0.5, g + GC_WALL_H, GC_COURT, none, M_STONE)
	_prism(inner_ring, g + GC_WALL_H, g + GC_EAVE_H, GC_COURT.lightened(0.05), none, M_STONE)
	_cap(inner_ring, g + GC_EAVE_H - 0.05, GC_ROOF.darkened(0.22))
	# Continuous ground plinth, floor string courses and crowning cornice around the outer ring.
	kit_ledge_ring(outer, g - 0.4, 1.35, GC_BASE.darkened(0.08), 0.12)
	kit_ledge_ring(outer, g + 5.45, 0.28, GC_TRIM, 0.14)
	kit_ledge_ring(outer, g + 11.20, 0.26, GC_TRIM, 0.15)
	kit_cornice_ring(outer, g + 17.48, GC_TRIM, 0.52, 0.52)


## Builds Gmach Chemii's projecting three-part central entrance risalit on Noakowskiego: broad
## stone steps, three wooden double doors with warm night lanterns and transoms, four giant
## Corinthian columns, six round-arched upper windows, flanking projecting piers with paired
## giant pilasters, round-arched first-floor windows and flat-topped attics.
func _gc_risalit(m: Dictionary, g: float) -> void:
	_gc_set_frame(m)
	var ru0: float = m["ris_u0"]
	var ru1: float = m["ris_u1"]
	var mu0: float = m["mid_u0"]
	var mu1: float = m["mid_u1"]
	var rvt: float = m["ris_v_tower"]
	var rvm: float = m["ris_v_mid"]
	var out_ne: Vector2 = m["b"]
	# Recessed central 3-bay entrance loggia (steps, 3 doors, 4 Corinthian columns, 6 arched windows).
	var wm := kit_front_out(_w(mu0, rvm), _w(mu1, rvm), out_ne)
	var step_top := g + 0.66
	for k in 3:
		var run_d := 0.52 * float(3 - k)
		_kbox(-0.08, wm + 0.08, 0.0, run_d, g - 0.4 + k * 0.22, g + 0.22 * float(k + 1), GC_BASE.lightened(0.14))
	var door_cs := _spread(0.35, wm - 0.35, 3)
	for du_var in door_cs:
		var du := float(du_var)
		kit_door(du, step_top, 3.85, 1.00, GC_TRIM, GC_DOOR, false)
		# Warm night glow in the entrance transom over each wooden double door.
		_kbox(du - 0.90, du + 0.90, 0.04, 0.09, step_top + 3.15, step_top + 3.75, GC_GLOW, M_PAVILION)
	_gc_rusticate_piers(0.10, wm - 0.10, door_cs, 1.18, g + 0.95, g + 5.25)
	# Four giant Corinthian columns standing on the rusticated ground floor, plus wall lanterns.
	var col_us: Array[float] = [0.42, (float(door_cs[0]) + float(door_cs[1])) * 0.5,
			(float(door_cs[1]) + float(door_cs[2])) * 0.5, wm - 0.42]
	for cu_c in col_us:
		kit_column(cu_c, 0.48, g + 5.75, g + 17.0, GC_WALL.lightened(0.14), 0.42, Order.CORINTHIAN)
		_kbox(cu_c - 0.10, cu_c + 0.10, 0.08, 0.24, g + 3.55, g + 4.10, GC_GLOW, M_LAMP)
	for du_var in door_cs:
		var du := float(du_var)
		kit_round_window(_w(du, 0.0), _a, _b, g + 6.30, g + 9.10, 0.78, GC_TRIM, GC_GLASS)
		kit_round_window(_w(du, 0.0), _a, _b, g + 12.15, g + 14.55, 0.75, GC_TRIM, GC_GLASS)
	kit_attic(0.0, wm, g + GC_EAVE_H, GC_WALL, 0.85, Attic.WALL)
	# Two projecting flanking risalit towers (paired giant pilasters, arched 1st floor, framed 2nd).
	_gc_set_frame(m)
	for span: Array in [[ru0, mu0], [mu1, ru1]]:
		var u0: float = span[0]
		var u1: float = span[1]
		var wt := kit_front_out(_w(u0, rvt), _w(u1, rvt), out_ne)
		var tc := wt * 0.5
		kit_window(tc - 0.52, g + 1.45, 2.75, Win.PLAIN, GC_TRIM, GC_GLASS, 0.34)
		kit_window(tc + 0.52, g + 1.45, 2.75, Win.PLAIN, GC_TRIM, GC_GLASS, 0.34)
		_gc_rusticate_piers(0.08, wt - 0.08, [tc], 1.12, g + 0.95, g + 5.25)
		kit_round_window(_w(tc, 0.0), _a, _b, g + 6.30, g + 9.25, 0.84, GC_TRIM, GC_GLASS)
		kit_window(tc, g + 12.15, 2.95, Win.FRAMED, GC_TRIM, GC_GLASS, 0.84)
		for pu: float in [0.42, 1.05, wt - 1.05, wt - 0.42]:
			kit_pilaster(pu, g + 5.75, g + 17.0, GC_WALL.lightened(0.06), 0.48, 0.14)
		kit_attic(0.0, wt, g + GC_EAVE_H, GC_WALL, GC_ATTIC_H, Attic.WALL)
		_gc_set_frame(m)
	# Side return attics on the flanking risalit towers (so the attic wraps cleanly back to v = 0).
	for side_cfg: Array in [[ru0, 0.0, rvt, -(m["a"] as Vector2)], [ru1, 0.0, rvt, m["a"] as Vector2]]:
		var su: float = side_cfg[0]
		var out_s: Vector2 = side_cfg[3]
		var ws := kit_front_out(_w(su, side_cfg[1]), _w(su, side_cfg[2]), out_s)
		kit_attic(0.0, ws, g + GC_EAVE_H, GC_WALL, GC_ATTIC_H, Attic.WALL)
		_gc_set_frame(m)


## Dresses every outer facade of Gmach Chemii: Noakowskiego main wings with rusticated ground
## floors and arched upper windows, four corner pavilions with paired giant pilasters and attics,
## and side and rear wings with regular window grids.
func _gc_dress_outer(m: Dictionary, g: float) -> void:
	_gc_set_frame(m)
	var fhw: float = m["front_hw"]
	var u_se: float = m["u_se"]
	var u_nw: float = m["u_nw"]
	var s_se: float = m["side_se"]
	var s_nw: float = m["side_nw"]
	var ru0: float = m["ris_u0"]
	var ru1: float = m["ris_u1"]
	var fpf: float = m["v_fpav_front"]
	var fpb: float = m["v_fpav_back"]
	var rpf: float = m["v_rpav_front"]
	var vbw: float = m["v_back_wing"]
	var vbp: float = m["v_back_pav"]
	var rse: float = m["rpav_se_u"]
	var rnw: float = m["rpav_nw_u"]
	var a_nw: Vector2 = m["a"]
	var b_ne: Vector2 = m["b"]
	# Front Noakowskiego main wings (6 bays each, ~3.8 m spacing, round-top upper windows between giant pilasters).
	for span: Array in [[-fhw, ru0], [ru1, fhw]]:
		var wf := kit_front_out(_w(span[0], 0.0), _w(span[1], 0.0), b_ne)
		var g_cs := _gc_casement_row(0.95, wf - 0.95, 6, g + 1.45, 2.90, 0.74, true)
		_gc_rusticate_piers(0.12, wf - 0.12, g_cs, 1.06, g + 0.95, g + 5.25)
		for wu: float in g_cs:
			kit_round_window(_w(wu, 0.0), _a, _b, g + 6.30, g + 9.05, 0.78, GC_TRIM, GC_GLASS)
			kit_round_window(_w(wu, 0.0), _a, _b, g + 12.10, g + 14.65, 0.76, GC_TRIM, GC_GLASS)
		for k in g_cs.size() - 1:
			var pu := (g_cs[k] + g_cs[k + 1]) * 0.5
			kit_pilaster(pu, g + 5.75, g + 17.0, GC_WALL.lightened(0.08), 0.48, 0.14)
		_gc_set_frame(m)
	# Front wing side returns stepping back to the front corner pavilions.
	for ret: Array in [[-fhw, fpf, 0.0, -a_nw], [fhw, fpf, 0.0, a_nw]]:
		var wr := kit_front_out(_w(ret[0], ret[1]), _w(ret[0], ret[2]), ret[3])
		kit_window_grid(1.1, wr - 1.1, 1, [g + 1.45, g + 6.30, g + 12.05], [2.8, 3.1, 3.1], Win.SILL, GC_TRIM, GC_GLASS, 0.74)
		_gc_set_frame(m)
	# Front corner pavilions (NE street-facing fronts with paired giant pilasters, round-top windows, attic).
	for fp: Array in [[u_se, -fhw], [fhw, u_nw]]:
		var wfp := kit_front_out(_w(fp[0], fpf), _w(fp[1], fpf), b_ne)
		var fp_cs := _gc_casement_row(1.45, wfp - 1.45, 2, g + 1.45, 2.85, 0.72, true)
		_gc_rusticate_piers(0.12, wfp - 0.12, fp_cs, 1.04, g + 0.95, g + 5.25)
		for wu: float in fp_cs:
			kit_round_window(_w(wu, 0.0), _a, _b, g + 6.30, g + 9.05, 0.74, GC_TRIM, GC_GLASS)
			kit_round_window(_w(wu, 0.0), _a, _b, g + 12.10, g + 14.65, 0.72, GC_TRIM, GC_GLASS)
		for pu: float in [0.42, 1.02, wfp - 1.02, wfp - 0.42]:
			kit_pilaster(pu, g + 5.75, g + 17.0, GC_WALL.lightened(0.06), 0.46, 0.14)
		kit_attic(0.0, wfp, g + GC_EAVE_H, GC_WALL, GC_ATTIC_H, Attic.WALL)
		_gc_set_frame(m)
	# Front corner pavilions (NW & SE outer side faces with corner pilasters and attic).
	for fs: Array in [[u_se, fpb, fpf, -a_nw], [u_nw, fpb, fpf, a_nw]]:
		var wfs := kit_front_out(_w(fs[0], fs[1]), _w(fs[0], fs[2]), fs[3])
		var fs_cs := _gc_casement_row(1.55, wfs - 1.55, 2, g + 1.45, 2.80, 0.72, false)
		_gc_casement_row(1.55, wfs - 1.55, 2, g + 6.30, 3.05, 0.74, true)
		for wu: float in fs_cs:
			kit_casement(wu, g + 12.05, 3.00, 0.72, GC_TRIM, _gc_glass(int(wu * 3.0), 2), Bars.CROSS, false, GC_TRIM)
		for pu: float in [0.45, wfs - 0.45]:
			kit_pilaster(pu, g + 5.75, g + 17.0, GC_WALL.lightened(0.06), 0.48, 0.13)
		kit_attic(0.0, wfs, g + GC_EAVE_H, GC_WALL, GC_ATTIC_H, Attic.WALL)
		_gc_set_frame(m)
	# Side wings (SE and NW outer flanks, 9 bays each).
	for sw: Array in [[s_se, rpf, fpb, -a_nw], [s_nw, rpf, fpb, a_nw]]:
		var wsw := kit_front_out(_w(sw[0], sw[1]), _w(sw[0], sw[2]), sw[3])
		var sw_cs := _gc_casement_row(1.1, wsw - 1.1, 9, g + 1.45, 2.75, 0.72, false)
		_gc_casement_row(1.1, wsw - 1.1, 9, g + 6.35, 3.00, 0.74, true)
		for wu: float in sw_cs:
			kit_casement(wu, g + 12.10, 2.95, 0.72, GC_TRIM, _gc_glass(int(wu * 3.0), 2), Bars.CROSS, false, GC_TRIM)
		_gc_set_frame(m)
	# Rear corner pavilions (side faces and rear SW faces, corner pilasters and attic).
	for rs: Array in [[u_se, vbp, rpf, -a_nw], [u_nw, vbp, rpf, a_nw]]:
		var wrs := kit_front_out(_w(rs[0], rs[1]), _w(rs[0], rs[2]), rs[3])
		var rs_cs := _gc_casement_row(1.5, wrs - 1.5, 2, g + 1.45, 2.75, 0.72, false)
		_gc_casement_row(1.5, wrs - 1.5, 2, g + 6.35, 3.00, 0.74, true)
		for wu: float in rs_cs:
			kit_casement(wu, g + 12.10, 2.95, 0.72, GC_TRIM, _gc_glass(int(wu * 3.0), 2), Bars.CROSS, false, GC_TRIM)
		for pu: float in [0.45, wrs - 0.45]:
			kit_pilaster(pu, g + 5.75, g + 17.0, GC_WALL.lightened(0.06), 0.50, 0.13)
		kit_attic(0.0, wrs, g + GC_EAVE_H, GC_WALL, GC_ATTIC_H, Attic.WALL)
		_gc_set_frame(m)
	for rb: Array in [[u_se, rse], [rnw, u_nw]]:
		var wrb := kit_front_out(_w(rb[0], vbp), _w(rb[1], vbp), -b_ne)
		var rb_cs := _gc_casement_row(1.5, wrb - 1.5, 3, g + 1.45, 2.75, 0.72, false)
		_gc_casement_row(1.5, wrb - 1.5, 3, g + 6.35, 3.00, 0.74, true)
		for wu: float in rb_cs:
			kit_casement(wu, g + 12.10, 2.95, 0.72, GC_TRIM, _gc_glass(int(wu * 3.0), 2), Bars.CROSS, false, GC_TRIM)
		for pu: float in [0.45, wrb - 0.45]:
			kit_pilaster(pu, g + 5.75, g + 17.0, GC_WALL.lightened(0.06), 0.50, 0.13)
		kit_attic(0.0, wrb, g + GC_EAVE_H, GC_WALL, GC_ATTIC_H, Attic.WALL)
		_gc_set_frame(m)
	# Rear SW main wing (14 bays).
	var wrw := kit_front_out(_w(rse, vbw), _w(rnw, vbw), -b_ne)
	var rw_cs := _gc_casement_row(1.2, wrw - 1.2, 14, g + 1.45, 2.75, 0.72, false)
	_gc_casement_row(1.2, wrw - 1.2, 14, g + 6.35, 3.00, 0.74, true)
	for wu: float in rw_cs:
		kit_casement(wu, g + 12.10, 2.95, 0.72, GC_TRIM, _gc_glass(int(wu * 3.0), 2), Bars.CROSS, false, GC_TRIM)
	_gc_set_frame(m)


## Dresses the inner courtyard walls and central inner courtyard block of Gmach Chemii with
## kit_panes and bold floor ledges.
func _gc_dress_court(m: Dictionary, g: float) -> void:
	_gc_set_frame(m)
	var cu0: float = m["cu0"]
	var cu1: float = m["cu1"]
	var cv0: float = m["cv0"]
	var cv1: float = m["cv1"]
	var nu0: float = m["in_nu0"]
	var nu1: float = m["in_nu1"]
	var iu0: float = m["in_u0"]
	var iu1: float = m["in_u1"]
	var nv_j: float = m["in_v_join"]
	var iv0: float = m["in_v0"]
	var a_nw: Vector2 = m["a"]
	var b_ne: Vector2 = m["b"]
	# Outer courtyard perimeter walls (front wing split around the inner block's connecting neck).
	var faces := [
		[_w(cu0, cv1), _w(nu0, cv1), -b_ne, 4, true],   # back of front wing SE of neck
		[_w(nu1, cv1), _w(cu1, cv1), -b_ne, 4, true],   # back of front wing NW of neck
		[_w(cu0, cv0), _w(cu1, cv0), b_ne, 13, true],   # inner face of rear wing (facing NE)
		[_w(cu0, cv0), _w(cu0, cv1), a_nw, 8, true],    # inner face of SE wing (facing NW)
		[_w(cu1, cv0), _w(cu1, cv1), -a_nw, 8, true],   # inner face of NW wing (facing SE)
		# Central inner courtyard block faces (plain courtyard panes + cornice/string courses).
		[_w(iu0, iv0), _w(iu1, iv0), -b_ne, 6, true],   # SW face of inner block
		[_w(iu0, iv0), _w(iu0, nv_j), -a_nw, 5, true],  # SE face of inner block
		[_w(iu1, iv0), _w(iu1, nv_j), a_nw, 5, true],   # NW face of inner block
		[_w(iu0, nv_j), _w(nu0, nv_j), b_ne, 1, false], # SE neck shoulder (facing NE)
		[_w(nu1, nv_j), _w(iu1, nv_j), b_ne, 1, false], # NW neck shoulder (facing NE)
		[_w(nu0, nv_j), _w(nu0, cv1), -a_nw, 1, false], # SE flank of connecting neck
		[_w(nu1, nv_j), _w(nu1, cv1), a_nw, 1, false],  # NW flank of connecting neck
	]
	var rows: Array = [g + 1.45, g + 6.40, g + 12.10]
	for cf: Array in faces:
		var wc := kit_front_out(cf[0], cf[1], cf[2])
		var cols := _spread(minf(1.2, wc * 0.25), wc - minf(1.2, wc * 0.25), int(cf[3]))
		var major: bool = cf[4]
		if major:
			kit_ledge(0.2, wc - 0.2, g + 5.45, 0.24, GC_TRIM, 0.13)
			kit_ledge(0.2, wc - 0.2, g + 11.20, 0.22, GC_TRIM, 0.13)
		kit_ledge(0.15, wc - 0.15, g + GC_EAVE_H - 0.35, 0.35, GC_TRIM, 0.24)
		kit_panes(cols, rows, 1.40, 2.70, GC_GLASS, 0.06)
		_gc_set_frame(m)


## Builds Gmach Chemii's flat-ish low dark grey roofs over all four outer wings and the central
## inner courtyard block, plus low flat attic tops over the central risalit and four corner pavilions.
func _gc_roofs(m: Dictionary, g: float) -> void:
	_gc_set_frame(m)
	var y0 := g + GC_EAVE_H
	var fhw: float = m["front_hw"]
	var u_se: float = m["u_se"]
	var u_nw: float = m["u_nw"]
	var s_se: float = m["side_se"]
	var s_nw: float = m["side_nw"]
	var ru0: float = m["ris_u0"]
	var ru1: float = m["ris_u1"]
	var mu0: float = m["mid_u0"]
	var mu1: float = m["mid_u1"]
	var rvt: float = m["ris_v_tower"]
	var rvm: float = m["ris_v_mid"]
	var fpf: float = m["v_fpav_front"]
	var fpb: float = m["v_fpav_back"]
	var rpf: float = m["v_rpav_front"]
	var vbw: float = m["v_back_wing"]
	var vbp: float = m["v_back_pav"]
	var cu0: float = m["cu0"]
	var cu1: float = m["cu1"]
	var cv0: float = m["cv0"]
	var cv1: float = m["cv1"]
	var nu0: float = m["in_nu0"]
	var nu1: float = m["in_nu1"]
	var iu0: float = m["in_u0"]
	var iu1: float = m["in_u1"]
	var nv_j: float = m["in_v_join"]
	var iv0: float = m["in_v0"]
	# Four outer wing flat-ish low dark grey roofs (low pitched frustum with broad flat top).
	_mode = M_STONE
	var roof_top := GC_ROOF.darkened(0.06)
	var wing_rects := [
		[-fhw + 0.25, fhw - 0.25, cv1 + 0.25, -0.25],
		[s_se + 0.25, cu0 - 0.25, rpf + 0.25, fpb - 0.25],
		[cu1 + 0.25, s_nw - 0.25, rpf + 0.25, fpb - 0.25],
		[cu0 + 0.25, cu1 - 0.25, vbw + 0.25, cv0 - 0.25],
	]
	for wr: Array in wing_rects:
		var r0 := kit_ccw(_urect(float(wr[0]), float(wr[1]), float(wr[2]), float(wr[3])))
		var r1 := kit_ccw(_urect(float(wr[0]) + 2.0, float(wr[1]) - 2.0, float(wr[2]) + 2.0, float(wr[3]) - 2.0))
		_frustum(r0, y0, r1, y0 + GC_ROOF_H, GC_ROOF, roof_top)
	# Central inner courtyard block flat-ish dark grey roof, connecting neck roof, and central skylight box.
	var in_r0 := kit_ccw(_urect(iu0 + 0.25, iu1 - 0.25, iv0 + 0.25, nv_j - 0.25))
	var in_r1 := kit_ccw(_urect(iu0 + 2.2, iu1 - 2.2, iv0 + 2.2, nv_j - 2.2))
	_frustum(in_r0, y0, in_r1, y0 + GC_ROOF_H, GC_ROOF, roof_top)
	_ubox(nu0 + 0.25, nu1 - 0.25, nv_j - 0.35, cv1 + 0.65, y0, y0 + GC_ROOF_H * 0.85, GC_ROOF, M_STONE, roof_top)
	_lbox((iu0 + iu1) * 0.5, (iv0 + nv_j) * 0.5, 1.95, 1.40, y0 + GC_ROOF_H - 0.05,
			y0 + GC_ROOF_H + 0.90, GC_ROOF.lightened(0.08), M_STONE, PAL_GLASS_PALE)
	# Small pale-grey rooftop chimney/vent stacks along the SW rear wing and NE front wing (3D Tiles).
	var vent_col := GC_TRIM.darkened(0.10)
	for vu: float in [-20.0, -7.0, 7.0, 20.0]:
		_lbox(vu, (vbw + cv0) * 0.5, 0.70, 0.55, y0 + GC_ROOF_H - 0.05, y0 + GC_ROOF_H + 1.05,
				vent_col, M_STONE, GC_ROOF)
	for vu: float in [-22.0, 22.0]:
		_lbox(vu, (cv1 + 0.0) * 0.5, 0.75, 0.55, y0 + GC_ROOF_H - 0.05, y0 + GC_ROOF_H + 0.95,
				vent_col, M_STONE, GC_ROOF)
	# Flat attic coping roofs over the projecting central risalit and four corner pavilions.
	var coping := GC_WALL.darkened(0.06)
	var flat_top := GC_ROOF.darkened(0.14)
	_ubox(ru0 + 0.22, mu0 - 0.22, 0.20, rvt - 0.22, y0, y0 + 0.82, coping, M_STONE, flat_top)
	_ubox(mu1 + 0.22, ru1 - 0.22, 0.20, rvt - 0.22, y0, y0 + 0.82, coping, M_STONE, flat_top)
	_ubox(mu0 + 0.15, mu1 - 0.15, 0.20, rvm - 0.22, y0, y0 + 0.72, coping, M_STONE, flat_top)
	# Four corner pavilion flat attic tops (each inset 0.22 m inside its attic parapet).
	_ubox(u_se + 0.22, -fhw - 0.22, fpb + 0.22, fpf - 0.22, y0, y0 + 0.82, coping, M_STONE, flat_top)
	_ubox(fhw + 0.22, u_nw - 0.22, fpb + 0.22, fpf - 0.22, y0, y0 + 0.82, coping, M_STONE, flat_top)
	_ubox(u_se + 0.22, cu0 - 0.22, vbp + 0.22, rpf - 0.22, y0, y0 + 0.82, coping, M_STONE, flat_top)
	_ubox(cu1 + 0.22, u_nw - 0.22, vbp + 0.22, rpf - 0.22, y0, y0 + 0.82, coping, M_STONE, flat_top)


const ITC_WALL := Color("#d8cfb9")         # pale beige render (spec)
const ITC_BASE := Color("#e6e1d4")         # light stone ground floor (spec)
const ITC_PORTAL := Color("#ece8de")       # tall stone portal (spec)
const ITC_TRIM := Color("#f1eee6")         # white frames, ledges and cornice (spec)
const ITC_ROOF := Color("#5d6266")         # dark grey flat roofs and industrial hall roof (3D Tiles)
const ITC_ROOF_WEST := Color("#787c80")    # slightly paler grey flat membrane on west back wing (3D Tiles)
const ITC_SKYLIGHT := Color("#62717b")     # dark grey-blue glass roof strips over the hall (3D Tiles, F's photo)
const ITC_FRAME := Color("#3f4448")        # dark steel skylight framing and roof monitors
const ITC_GLASS := Color("#4a5660")        # window glass (spec)
const ITC_DOOR := Color("#6b4a32")         # wooden doors (spec)
const ITC_CANOPY := Color("#3e4448")       # dark grey-glass canopies (spec)
const ITC_GLOW := Color("#ffd9a0")         # warm night portal glow (M_LAMP / M_PAVILION)
const ITC_GLASSES := [Color("#4a5660"), Color("#536068"), Color("#434e57"), Color("#59656c")]  # window glass tones
const ITC_FRONT_H := 24.5                  # front block roof (6 storeys; LoD2 roof level 25 m)
const ITC_GF_H := 5.0                      # stone ground floor
const ITC_UPPER_SILLS := [5.95, 9.90, 13.85, 17.80, 21.70]  # four 3.95 m office storeys and the top storey
const ITC_BACK_H := 16.0                   # back wings roof (LoD2 roof level 16 m, monitors to 18 m)
const ITC_HALL_H := 6.0                    # courtyard hall eaves (LoD2 roof levels 5 and 7 m)


## Builds Instytut Techniki Cieplnej from its mapped outline: six-storey pale beige front block
## on Nowowiejska with strict window grid, central stone portal with three wooden doors, plain
## frieze and broad steps, two dark sloping canopies over side entrances, lower four-storey back
## wings round an inner courtyard under low grey hipped roofs, and outline collision.
func _build_itc(site: Dictionary) -> void:
	var raw: PackedVector2Array = site.get("raw", PackedVector2Array())
	if raw.size() < 3:
		return
	var m := _itc_frame(raw)
	if m.is_empty():
		return
	var g := _ground_under(raw)
	_g = g
	_mode = M_STONE
	_itc_set_frame(m)
	_itc_front_block(m, g)
	_itc_portal(m, g)
	_itc_canopies(m, g)
	_itc_back_wings(m, g)
	_collide(raw)
	_mode = M_STONE


## Restores ITC's main local frame (+u E->W along Nowowiejska, +v outward North).
func _itc_set_frame(m: Dictionary) -> void:
	_o = m["o"]
	_a = m["a"]
	_b = m["b"]
	kit_face(0.0)


## Derives ITC's local frame (+u along Nowowiejska E->W, +v outward North) and measures the front
## block, wider rear wings and recessed south wall directly from the 33-node OSM outline.
func _itc_frame(raw: PackedVector2Array) -> Dictionary:
	var poly := kit_ccw(raw)
	var n := poly.size()
	var want_n := Vector2(0.052, -0.999).normalized()
	var front_pts: Array[Vector2] = []
	for i in n:
		var a := poly[i]
		var b := poly[(i + 1) % n]
		if a.distance_to(b) > 20.0 and _out(poly, a, b).dot(want_n) > 0.90:
			front_pts.append(a)
			front_pts.append(b)
	if front_pts.size() < 2:
		return {}
	# Extreme West (smaller x) and East (larger x) ends of the Nowowiejska front run.
	var p_w := front_pts[0]
	var p_e := front_pts[0]
	for p in front_pts:
		if p.x < p_w.x:
			p_w = p
		if p.x > p_e.x:
			p_e = p
	var axis_a := (p_w - p_e).normalized()
	var out_b := Vector2(-axis_a.y, axis_a.x)
	var origin := (p_w + p_e) * 0.5
	_o = origin
	_a = axis_a
	_b = out_b
	var front_hw := p_w.distance_to(p_e) * 0.5
	var u_min := INF
	var u_max := -INF
	var v_min := INF
	var v_front_back := -15.35
	var south_rec_v := -74.70
	var rec_u0 := -13.80
	var rec_u1 := 13.75
	for p in poly:
		var l := _local(p)
		u_min = minf(u_min, l.x)
		u_max = maxf(u_max, l.x)
		v_min = minf(v_min, l.y)
		if l.y < -12.0 and l.y > -18.0 and absf(l.x) > front_hw - 1.0:
			v_front_back = minf(v_front_back, l.y)
	for i in n:
		var a := poly[i]
		var b := poly[(i + 1) % n]
		var ln := a.distance_to(b)
		var out := _out(poly, a, b)
		var ml := _local((a + b) * 0.5)
		if ln > 7.0 and out.dot(-out_b) > 0.90 and ml.y > v_min + 2.5 and ml.y < v_min + 7.5:
			south_rec_v = ml.y
	var cu0 := rec_u0
	var cu1 := rec_u1
	var cv0 := south_rec_v
	var cv1 := v_front_back
	return {
		"o": origin, "a": axis_a, "b": out_b,
		"front_hw": front_hw,
		"v_fb": v_front_back,
		"back_u_e": u_min, "back_u_w": u_max,
		"back_v_s": v_min,
		"south_rec_v": south_rec_v,
		"rec_u0": rec_u0, "rec_u1": rec_u1,
		"cu0": cu0, "cu1": cu1,
		"cv0": cv0, "cv1": cv1,
	}


## Draws horizontal stone cladding grooves (kit_bands) on ITC's ground-floor wall piers between
## window and door openings so grooves never overlap panes or portal surrounds.
func _itc_rusticate_piers(u0: float, u1: float, skips: Array, y0: float, y1: float) -> void:
	var cur := u0
	for sp: Vector2 in skips:
		if sp.x - cur > 0.35:
			kit_bands(cur + 0.08, sp.x - 0.08, y0, y1, 1.05, ITC_BASE)
		cur = maxf(cur, sp.y)
	if u1 - cur > 0.35:
		kit_bands(cur + 0.08, u1 - 0.08, y0, y1, 1.05, ITC_BASE)


## Builds ITC's six-storey Nowowiejska front block (0-24.5 m, the LoD2 roof is at 25 m): a light
## stone ground floor 5.0 m tall, four pale beige office storeys and a shorter top storey, 19 dressed
## bays in white cross casements (glass varied per window), shade under the cornice and over the
## ground-floor glass, dressed end faces and plain panes on the courtyard side.
func _itc_front_block(m: Dictionary, g: float) -> void:
	_itc_set_frame(m)
	var fhw: float = m["front_hw"]
	var v_fb: float = m["v_fb"]
	var cu0: float = m["cu0"]
	var cu1: float = m["cu1"]
	var out_n: Vector2 = m["b"]
	var a_w: Vector2 = m["a"]
	var none := Color(0, 0, 0, 0)
	var ring := kit_ccw(_urect(-fhw, fhw, v_fb, 0.0))
	var top := g + ITC_FRONT_H
	var gf := g + ITC_GF_H
	_prism(ring, g - 0.5, gf, ITC_BASE, none, M_STONE)
	_prism(ring, gf, top, ITC_WALL, ITC_ROOF, M_STONE, M_STONE)
	kit_ledge_ring(ring, g + 8.90, 0.28, ITC_TRIM, 0.15)
	kit_cornice_ring(ring, top - 0.60, ITC_TRIM, 0.60, 0.55)
	# Low perimeter parapet and small rooftop plant boxes on the flat front block roof (3D Tiles).
	var pw := 0.45
	var para_h := 0.55
	_ubox(-fhw, fhw, -pw, 0.0, top, top + para_h, ITC_TRIM)
	_ubox(-fhw, fhw, v_fb, v_fb + pw, top, top + para_h, ITC_TRIM)
	_ubox(-fhw, -fhw + pw, v_fb + pw, -pw, top, top + para_h, ITC_TRIM)
	_ubox(fhw - pw, fhw, v_fb + pw, -pw, top, top + para_h, ITC_TRIM)
	for ux: float in [-21.0, -10.5, 0.0, 10.5, 21.0]:
		_lbox(ux, v_fb * 0.5, 2.2, 1.3, top, top + 0.90, ITC_BASE.darkened(0.08), M_STONE, ITC_ROOF.lightened(0.10))
	# Nowowiejska north front: 19 equal bays (Street View, F's aerial photo).
	var wf := kit_front_out(_w(-fhw, 0.0), _w(fhw, 0.0), out_n)
	var cu := wf * 0.5
	# Split ground-floor string course around the 12 m central portal so nothing z-fights.
	kit_ledge(0.0, cu - 6.08, gf - 0.06, 0.28, ITC_TRIM, 0.14)
	kit_ledge(cu + 6.08, wf, gf - 0.06, 0.28, ITC_TRIM, 0.14)
	kit_shade(0.0, wf, top - 0.60, 0.45, ITC_WALL)
	kit_shade(0.0, cu - 6.2, gf - 0.20, 0.30, ITC_BASE)
	kit_shade(cu + 6.2, wf, gf - 0.20, 0.30, ITC_BASE)
	var ones: Array = []
	for k in 19:
		ones.append(1.0)
	var bays := kit_rhythm(0.0, wf, ones)
	# Ground floor: skip the 3 portal bays (8, 9, 10) and the 2 side-door bays (3, 15).
	var gf_skip: Array = [3, 8, 9, 10, 15]
	for c in bays.size():
		if not gf_skip.has(c):
			kit_casement(bays[c], g + 1.45, 2.60, 0.62, ITC_TRIM, _itc_glass(c, 0), Bars.CROSS, true)
	# Four office storeys (3.95 m) and a shorter top storey with smaller windows.
	for r in ITC_UPPER_SILLS.size():
		var sy: float = g + float(ITC_UPPER_SILLS[r])
		var wh := 1.85 if r == ITC_UPPER_SILLS.size() - 1 else 2.30
		for c in bays.size():
			kit_casement(bays[c], sy, wh, 0.62, ITC_TRIM, _itc_glass(c, r + 1), Bars.CROSS, true)
	# Rustication grooves on ground-floor stone piers between openings and outside the portal.
	var band_skips: Array = []
	for k in bays.size():
		if k == 8 or k == 9 or k == 10:
			continue
		var hw_gap := 1.15 if (k == 3 or k == 15) else 0.96
		band_skips.append(Vector2(bays[k] - hw_gap, bays[k] + hw_gap))
	band_skips.append(Vector2(cu - 6.15, cu + 6.15))
	band_skips.sort_custom(func(x: Vector2, y: Vector2) -> bool: return x.x < y.x)
	_itc_rusticate_piers(0.10, wf - 0.10, band_skips, g + 1.25, gf - 0.45)
	# Save the exact side-entrance bay u-positions in front-block coordinates for the two canopies.
	m["canopy_u_e"] = -fhw + bays[3]
	m["canopy_u_w"] = -fhw + bays[15]
	_itc_set_frame(m)
	# East and West ends of the front block (4 bays): side faces, dressed windows without sills.
	for end_cfg: Array in [[-fhw, -a_w], [fhw, a_w]]:
		var eu: float = end_cfg[0]
		var out_e: Vector2 = end_cfg[1]
		var we := kit_front_out(_w(eu, v_fb), _w(eu, 0.0), out_e)
		var e_cols := kit_rhythm(0.0, we, [1.0, 1.0, 1.0, 1.0])
		kit_ledge(0.0, we, gf - 0.06, 0.28, ITC_TRIM, 0.14)
		kit_shade(0.0, we, top - 0.60, 0.45, ITC_WALL)
		for c in e_cols.size():
			kit_casement(e_cols[c], g + 1.45, 2.60, 0.62, ITC_TRIM, _itc_glass(c + 20, 0), Bars.CROSS, false)
			for r in ITC_UPPER_SILLS.size():
				var wh := 1.85 if r == ITC_UPPER_SILLS.size() - 1 else 2.30
				kit_casement(e_cols[c], g + float(ITC_UPPER_SILLS[r]), wh, 0.62, ITC_TRIM,
						_itc_glass(c + 20, r + 1), Bars.CROSS, false)
		_itc_set_frame(m)
	# Courtyard (south) face of the front block: plain panes where it shows over the low hall
	# (from 6 m) and over the 16 m back wings (top two storeys).
	var wc := kit_front_out(_w(cu0, v_fb), _w(cu1, v_fb), -out_n)
	var c_cols := _spread(1.2, wc - 1.2, 8)
	kit_panes(c_cols, [g + 9.90, g + 13.85], 1.30, 2.30, ITC_GLASS, 0.06)
	_itc_set_frame(m)
	var w_back_top := kit_front_out(_w(-fhw, v_fb), _w(fhw, v_fb), -out_n)
	var top_cols := _spread(1.4, w_back_top - 1.4, 18)
	kit_panes(top_cols, [g + 17.80, g + 21.70], 1.30, 2.10, ITC_GLASS, 0.06)
	_itc_set_frame(m)


## One of four close glass tones for the window in column c, row r: a stable hash, so the front
## does not read as one printed sheet.
func _itc_glass(c: int, r: int) -> Color:
	return ITC_GLASSES[absi(hash(Vector2i(c, r))) % ITC_GLASSES.size()]


## Builds ITC's central 12 m pale stone portal on Nowowiejska (0-7.5 m, 0.6 m proud): broad
## steps rising 1.2 m over 4 m across ~30 m of the front with flanking plinth terraces, four
## stone piers, three tall wooden double doors, warm night lanterns and transoms, and a plain
## stone frieze (no lettering).
func _itc_portal(m: Dictionary, g: float) -> void:
	_itc_set_frame(m)
	var fhw: float = m["front_hw"]
	var wf := kit_front_out(_w(-fhw, 0.0), _w(fhw, 0.0), m["b"])
	var cu := wf * 0.5
	var proj := 0.60
	var hw := 6.0
	# Main stone portal surround box and projecting cornice cap (frieze stays completely plain).
	_kbox(cu - hw, cu + hw, -0.15, proj, g - 0.5, g + 7.05, ITC_PORTAL)
	_kbox(cu - hw - 0.22, cu + hw + 0.22, -0.15, proj + 0.32, g + 7.05, g + 7.52, ITC_TRIM)
	# Broad entrance steps rising 1.2 m over 4.0 m across the front, flanked by stone terraces.
	var step_top := g + 1.20
	for k in 6:
		var run_d := 4.0 * float(6 - k) / 6.0
		_kbox(cu - 8.2, cu + 8.2, proj - 0.05, proj + run_d, g - 0.35 + k * 0.20,
				g + 0.20 * float(k + 1), ITC_BASE.darkened(0.10))
	for s: float in [-1.0, 1.0]:
		var t0 := cu + s * 8.2
		var t1 := cu + s * 15.0
		_kbox(minf(t0, t1), maxf(t0, t1), -0.05, 3.10, g - 0.35, step_top, ITC_BASE.darkened(0.06))
		_kbox(minf(t0, t1), maxf(t0, t1), 2.85, 3.15, step_top, step_top + 0.22, ITC_TRIM)
	# Portal face: four stone piers, three tall wooden doors, warm night lanterns and transoms.
	kit_face(proj)
	for pu: float in [cu - 4.95, cu - 1.65, cu + 1.65, cu + 4.95]:
		kit_pilaster(pu, step_top, g + 5.75, ITC_PORTAL.lightened(0.03), 0.96, 0.22)
		_kbox(pu - 0.09, pu + 0.09, proj + 0.22, proj + 0.34, g + 3.70, g + 4.25, ITC_GLOW, M_LAMP)
	for du: float in [cu - 3.30, cu, cu + 3.30]:
		kit_door(du, step_top, 3.70, 0.96, ITC_TRIM, ITC_DOOR, false)
		_kbox(du - 0.86, du + 0.86, proj + 0.04, proj + 0.09, step_top + 3.05, step_top + 3.60, ITC_GLOW, M_PAVILION)
	kit_face(0.0)
	_itc_set_frame(m)


## Builds ITC's two dark sloping glass canopies (~8 x 4 m at 4.0-5.0 m) on slender steel posts
## over the side entrances near the front's ends.
func _itc_canopies(m: Dictionary, g: float) -> void:
	_itc_set_frame(m)
	var fhw: float = m["front_hw"]
	var wf := kit_front_out(_w(-fhw, 0.0), _w(fhw, 0.0), m["b"])
	var post_col := ITC_ROOF.darkened(0.18)
	var c_top := ITC_CANOPY.lightened(0.04)
	var c_bot := ITC_CANOPY.darkened(0.16)
	var c_edge := ITC_CANOPY.darkened(0.08)
	var out_n := Vector3(_b.x, 0.0, _b.y)
	var along_n := Vector3(_a.x, 0.0, _a.y)
	for key: String in ["canopy_u_e", "canopy_u_w"]:
		var cu_c: float = float(m.get(key, 0.0)) + fhw
		cu_c = clampf(cu_c, 5.0, wf - 5.0)
		# Stone landing slab grounding the side entrance door and the two canopy steel posts.
		_kbox(cu_c - 3.5, cu_c + 3.5, -0.05, 3.20, g - 0.35, g + 0.16, ITC_BASE.darkened(0.08))
		# Side entrance wooden door centred beneath the canopy.
		kit_door(cu_c, g + 0.16, 3.30, 0.88, ITC_TRIM, ITC_DOOR, false)
		# Thin sloping canopy slab: 8.0 m wide x 4.0 m deep, rising from 4.05 m at wall to 4.95 m out.
		var u0 := cu_c - 4.0
		var u1 := cu_c + 4.0
		var v0 := -0.05
		var v1 := 4.05
		var yb0 := g + 4.05
		var yt0 := g + 4.20
		var yb1 := g + 4.85
		var yt1 := g + 5.00
		var p_fn := func(u: float, v: float, y: float) -> Vector3:
			var q := _w(u, v)
			return Vector3(q.x, y, q.y)
		var b00: Vector3 = p_fn.call(u0, v0, yb0)
		var b10: Vector3 = p_fn.call(u1, v0, yb0)
		var b11: Vector3 = p_fn.call(u1, v1, yb1)
		var b01: Vector3 = p_fn.call(u0, v1, yb1)
		var t00: Vector3 = p_fn.call(u0, v0, yt0)
		var t10: Vector3 = p_fn.call(u1, v0, yt0)
		var t11: Vector3 = p_fn.call(u1, v1, yt1)
		var t01: Vector3 = p_fn.call(u0, v1, yt1)
		var n_top := (t10 - t00).cross(t01 - t00).normalized()
		if n_top.y < 0.0:
			n_top = -n_top
		_mode = M_STONE
		_quad(t00, t10, t11, t01, n_top, c_top)
		_quad(b00, b01, b11, b10, -n_top, c_bot)
		_quad(b01, b11, t11, t01, out_n, c_edge)
		_quad(b00, b01, t01, t00, -along_n, c_edge)
		_quad(b11, b10, t10, t11, along_n, c_edge)
		# Two slender steel posts standing cleanly on the entrance landing slab.
		for du: float in [-2.3, 2.3]:
			_lbox(cu_c + du, 2.55, 0.11, 0.11, g + 0.14, g + 4.62, post_col, M_STONE)
	_itc_set_frame(m)


## Builds ITC's flat-roofed East and West back wings (0-16.0 m, LoD2 roofs at 16 m) with tall hall
## windows over a ground-floor row (F's aerial photos), raised roof monitors to 18 m with a ribbon
## of small windows along each side, and the low glazed hall (0-6.0 m) between them.
func _itc_back_wings(m: Dictionary, g: float) -> void:
	_itc_set_frame(m)
	var fhw: float = m["front_hw"]
	var v_fb: float = m["v_fb"]
	var u_e: float = m["back_u_e"]
	var u_w: float = m["back_u_w"]
	var v_s: float = m["back_v_s"]
	var rec_v: float = m["south_rec_v"]
	var rec_u0: float = m["rec_u0"]
	var rec_u1: float = m["rec_u1"]
	var out_n: Vector2 = m["b"]
	var a_w: Vector2 = m["a"]
	var none := Color(0, 0, 0, 0)
	var btop := g + ITC_BACK_H
	var plinth := g + 4.6
	# Two flat-roofed flanking back wings (East and West), tucked 0.25 m into the front block.
	var east_ring := kit_ccw(_lpoly([
		[u_e, v_fb], [-fhw - 0.05, v_fb], [-fhw - 0.05, v_fb + 0.25], [rec_u0, v_fb + 0.25],
		[rec_u0, v_s], [u_e, v_s],
	]))
	var west_ring := kit_ccw(_lpoly([
		[rec_u1, v_fb + 0.25], [fhw + 0.05, v_fb + 0.25], [fhw + 0.05, v_fb], [u_w, v_fb],
		[u_w, v_s], [rec_u1, v_s],
	]))
	_prism(east_ring, g - 0.5, plinth, ITC_BASE, none, M_STONE)
	_prism(east_ring, plinth, btop, ITC_WALL, ITC_ROOF, M_STONE, M_STONE)
	_prism(west_ring, g - 0.5, plinth, ITC_BASE, none, M_STONE)
	_prism(west_ring, plinth, btop, ITC_WALL, ITC_ROOF_WEST, M_STONE, M_STONE)
	# Perimeter parapets and the long raised roof monitors (3D Tiles top view, F's hall photo):
	# 2.0 m tall, a ribbon of small windows down both long sides.
	var pw := 0.45
	var para_h := 0.52
	for wing_cfg: Array in [[u_e, rec_u0, ITC_FRAME, ITC_ROOF.darkened(0.08)],
			[rec_u1, u_w, ITC_WALL.darkened(0.06), ITC_ROOF_WEST.lightened(0.08)]]:
		var wu0: float = wing_cfg[0]
		var wu1: float = wing_cfg[1]
		var mon_wall: Color = wing_cfg[2]
		var mon_top: Color = wing_cfg[3]
		_ubox(wu0, wu0 + pw, v_s, v_fb, btop, btop + para_h, ITC_TRIM)
		_ubox(wu1 - pw, wu1, v_s, v_fb, btop, btop + para_h, ITC_TRIM)
		_ubox(wu0 + pw, wu1 - pw, v_s, v_s + pw, btop, btop + para_h, ITC_TRIM)
		var mu := (wu0 + wu1) * 0.5
		var mv := (v_s + v_fb) * 0.5
		var mhv := (v_fb - v_s) * 0.38
		_lbox(mu, mv, 3.1, mhv, btop, btop + 2.0, mon_wall, M_STONE, mon_top)
		for side: float in [-1.0, 1.0]:
			var mw := kit_front_out(_w(mu + side * 3.1, mv - mhv), _w(mu + side * 3.1, mv + mhv), a_w * side)
			kit_panes(_spread(0.9, mw - 0.9, 16), [btop + 0.60], 1.15, 0.95, ITC_GLASS, 0.04)
			_itc_set_frame(m)
	# Outer faces (side faces, no sills: budget): a ground-floor row and tall hall windows
	# through two storeys above it.
	var outer_faces := [
		[_w(u_e, v_s), _w(u_e, v_fb), -a_w, 17],         # East flank
		[_w(u_w, v_s), _w(u_w, v_fb), a_w, 17],          # West flank
		[_w(u_e, v_s), _w(rec_u0, v_s), -out_n, 5],      # South-East end face
		[_w(rec_u1, v_s), _w(u_w, v_s), -out_n, 5],      # South-West end face
		[_w(rec_u0, v_s), _w(rec_u0, rec_v), a_w, 1],    # Short inner SE south return
		[_w(rec_u1, v_s), _w(rec_u1, rec_v), -a_w, 1],   # Short inner SW south return
	]
	for of: Array in outer_faces:
		var wo := kit_front_out(of[0], of[1], of[2])
		var ones: Array = []
		for k in int(of[3]):
			ones.append(1.0)
		var cols := kit_rhythm(0.0, wo, ones)
		kit_ledge(0.0, wo, plinth - 0.04, 0.24, ITC_TRIM, 0.13)
		kit_cornice(minf(0.50, wo * 0.15), wo - minf(0.50, wo * 0.15), btop - 0.45, ITC_TRIM, 0.45, 0.42)
		kit_shade(0.0, wo, btop - 0.45, 0.40, ITC_WALL)
		var hw := minf(0.80, wo * 0.3)
		for c in cols.size():
			kit_casement(cols[c], g + 1.10, 2.80, hw, ITC_TRIM, _itc_glass(c + 40, 0), Bars.MULLION, false)
			kit_casement(cols[c], g + 5.40, 8.40, hw, ITC_TRIM, _itc_glass(c + 40, 1), Bars.GRID, false)
		_itc_set_frame(m)
	# Short North-facing shoulders where the wider back wings step out past the front block.
	for sh: Array in [[u_e, -fhw], [fhw, u_w]]:
		var wsh := kit_front_out(_w(sh[0], v_fb), _w(sh[1], v_fb), out_n)
		kit_ledge(0.0, wsh, plinth - 0.04, 0.24, ITC_TRIM, 0.13)
		kit_cornice(0.45, wsh - 0.45, btop - 0.45, ITC_TRIM, 0.45, 0.42)
		_itc_set_frame(m)
	# Inner courtyard walls above the 6 m hall: plain tall panes in the wings' rhythm.
	for cf: Array in [[_w(rec_u0, rec_v), _w(rec_u0, v_fb), a_w], [_w(rec_u1, rec_v), _w(rec_u1, v_fb), -a_w]]:
		var wc := kit_front_out(cf[0], cf[1], cf[2])
		var cols := _spread(1.4, wc - 1.4, 14)
		kit_ledge(0.2, wc - 0.2, btop - 0.32, 0.32, ITC_TRIM, 0.24)
		kit_panes(cols, [g + 7.00], 1.50, 6.60, ITC_GLASS, 0.06)
		_itc_set_frame(m)
	_itc_hall(m, g)


## Builds ITC's low hall (0-6.0 m, LoD2 roof levels 5 and 7 m) filling the courtyard between the
## back wings: parallel pitched glass roof strips in dark grey-blue (3D Tiles top view), a
## penthouse box, and a glazed south gable wall in a dark steel grid toward the yard (F's photo).
func _itc_hall(m: Dictionary, g: float) -> void:
	_itc_set_frame(m)
	var rec_u0: float = m["rec_u0"]
	var rec_u1: float = m["rec_u1"]
	var rec_v: float = m["south_rec_v"]
	var v_fb: float = m["v_fb"]
	var out_n: Vector2 = m["b"]
	var htop := g + ITC_HALL_H
	var hall_ring := kit_ccw(_urect(rec_u0, rec_u1, rec_v, v_fb))
	_prism(hall_ring, g - 0.5, htop, ITC_WALL, ITC_ROOF, M_STONE, M_STONE)
	# Low parapet along the south edge of the hall roof.
	_ubox(rec_u0, rec_u1, rec_v, rec_v + 0.45, htop, htop + 0.48, ITC_TRIM)
	# Glazed south wall: seven tall gridded bays in dark steel across the yard end.
	var ws := kit_front_out(_w(rec_u0, rec_v), _w(rec_u1, rec_v), -out_n)
	kit_ledge(0.1, ws - 0.1, htop - 0.34, 0.34, ITC_TRIM, 0.22)
	kit_shade(0.1, ws - 0.1, htop - 0.34, 0.30, ITC_WALL)
	var g_cols := kit_rhythm(0.6, ws - 0.6, [1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0])
	var g_hw := minf(1.55, (ws - 1.2) / 14.0 - 0.12)
	for c in g_cols.size():
		kit_casement(g_cols[c], g + 0.45, 4.85, g_hw, ITC_FRAME, _itc_glass(c + 60, 0), Bars.GRID, false)
	_itc_set_frame(m)
	# Seven long parallel glass roof strips running East-West across the hall.
	var su0 := rec_u0 + 1.20
	var su1 := rec_u1 - 1.20
	var n_strips := 7
	for k in n_strips:
		var cv := lerpf(rec_v + 5.6, rec_v + 35.6, float(k) / float(n_strips - 1))
		_itc_skylight_strip(su0, su1, cv, 1.62, htop, 1.50)
	# Raised plant penthouse in the northern half of the hall, flanked by two shorter strips.
	var cu := (rec_u0 + rec_u1) * 0.5
	var pent_v := rec_v + 41.6
	_lbox(cu, pent_v, 5.2, 3.8, htop, htop + 3.25, ITC_BASE.darkened(0.08), M_STONE, ITC_ROOF.lightened(0.06))
	_itc_skylight_strip(su0, cu - 6.0, pent_v, 1.48, htop, 1.30)
	_itc_skylight_strip(cu + 6.0, su1, pent_v, 1.48, htop, 1.30)
	# Two low plant units on the northern flat hall deck between the penthouse and the front block.
	for du: float in [-7.5, 7.5]:
		_lbox(cu + du, v_fb - 5.2, 2.8, 2.1, htop, htop + 1.15, ITC_FRAME.lightened(0.12), M_STONE, ITC_ROOF)


## Builds one pitched industrial skylight strip running East-West from u0 to u1 centred at cv,
## half-width hv, over a dark grey kerb at y0, rising `rise` m with glass #8fa3ad slopes and dark
## ridge/gable framing.
func _itc_skylight_strip(u0: float, u1: float, cv: float, hv: float, y0: float, rise: float) -> void:
	var kerb_h := 0.35
	var y_eave := y0 + kerb_h
	var y_top := y0 + rise
	_ubox(u0, u1, cv - hv, cv + hv, y0, y_eave, ITC_FRAME, M_STONE, ITC_ROOF)
	var at3 := func(u: float, v: float, y: float) -> Vector3:
		var p := _w(u, v)
		return Vector3(p.x, y, p.y)
	var p00: Vector3 = at3.call(u0, cv - hv, y_eave)
	var p10: Vector3 = at3.call(u1, cv - hv, y_eave)
	var p01: Vector3 = at3.call(u0, cv + hv, y_eave)
	var p11: Vector3 = at3.call(u1, cv + hv, y_eave)
	var r0: Vector3 = at3.call(u0, cv, y_top)
	var r1: Vector3 = at3.call(u1, cv, y_top)
	# Two smooth sloped glass planes (M_GLASS with roof UV = (-1,-1) so glass stays crisp #8fa3ad
	# without white diagonal shader lines, letting the parallel strips and dark ribs read cleanly).
	var keep := _mode
	_mode = M_GLASS
	var ns := (p10 - p00).cross(r0 - p00).normalized()
	if ns.y < 0.0:
		ns = -ns
	var nn := (p01 - p11).cross(r1 - p11).normalized()
	if nn.y < 0.0:
		nn = -nn
	_quad(p00, p10, r1, r0, ns, ITC_SKYLIGHT)
	_quad(p11, p01, r0, r1, nn, ITC_SKYLIGHT)
	# Dark grey gable end triangles and ridge cap beam.
	_mode = M_STONE
	var nw := Vector3(_a.x, 0.0, _a.y)
	_tri(p00, p01, r0, -nw, ITC_ROOF, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_tri(p10, p11, r1, nw, ITC_ROOF, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_beam(r0 + Vector3.UP * 0.04, r1 + Vector3.UP * 0.04, 0.14, ITC_FRAME)
	# Transverse dark framing ribs across the longer skylight strips.
	if u1 - u0 > 12.0:
		var n_ribs := 5
		for k in range(1, n_ribs):
			var u := lerpf(u0, u1, float(k) / float(n_ribs))
			var rp: Vector3 = at3.call(u, cv, y_top + 0.03)
			_beam(at3.call(u, cv - hv, y_eave + 0.03), rp, 0.09, ITC_FRAME)
			_beam(at3.call(u, cv + hv, y_eave + 0.03), rp, 0.09, ITC_FRAME)
	_mode = keep
