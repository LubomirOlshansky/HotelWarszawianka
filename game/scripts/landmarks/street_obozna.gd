extends "res://scripts/landmarks/shared.gd"
## Oboźna's own fronts: shapes no other house of the street sets has, drawn over the closed shell
## that `_build_profiled_front` made. A house names its function in its look's `own`
## (game/data/street_fronts/powisle_kopernika.json and powisle_lipowa.json). Heights are absolute:
## the street climbs 27 m, so every ground floor reads its own pavement.


const OBZ_FACULTY_STONE := Color("#c9c8c2")  ## Pale lower cladding in the Oboźna 6 survey.
const OBZ_CORNER_BASE := Color("#c9baa0")  ## Deeper sand on the rusticated corner base.
const OBZ_CANTEEN_STONE := Color("#aba79d")  ## The canteen's grey stone plinth.
const OBZ_HOTEL_GRANITE := Color("#a5a29a")  ## The hotel's warm grey base and ramp.
const OBZ_CANTEEN_QUOIN := Color("#e6dcc2")  ## Pale cream at the canteen's corners.
const OBZ_ADDRESS_BLUE := Color("#284e80")  ## Warsaw street and house plates in the survey.


## The pavement 0.5 m in front of a face at `u` metres along it (set the face with kit_front_out).
func _obz_pavement(u: float) -> float:
	var p := _w(u, 0.5)
	return map.terrain_height(p.x, p.y)


## Highest point below an opening or tread, including the two jambs.
func _obz_threshold(span: Vector2, depth := 0.5) -> float:
	var high := -INF
	for u: float in [span.x, (span.x + span.y) * 0.5, span.y]:
		var p := _w(u, depth)
		high = maxf(high, map.terrain_height(p.x, p.y))
	return high


## A cut in the masonry is left, right, sill, head in the current face frame.
func _obz_recesses() -> Array[Vector4]:
	var cuts: Array[Vector4] = []
	for opening: Dictionary in fp_openings:
		var face: PackedVector2Array = opening["face"]
		if opening["site"] == _r2["site"] and _o.distance_to(face[0]) < 0.03:
			var span: Vector2 = opening["u"]
			cuts.append(Vector4(span.x, span.y, opening["sill"], opening["head"]))
	return cuts


## Clip the face finish to the pavement profile itself. A high uphill jamb must not
## erase a whole joint on the downhill side.
func _obz_paving_edge(left: float, right: float, depth: float, lift: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	var count := maxi(1, ceili((right - left) / 0.85))
	for i in count + 1:
		var u := lerpf(left, right, float(i) / count)
		var p := _w(u, depth)
		var point := Vector2(u, map.terrain_height(p.x, p.y) + lift)
		if points.size() > 1 and absf((points[-1] - points[-2]).cross(point - points[-1])) < 0.0002:
			points[-1] = point
		else:
			points.append(point)
	return points


func _obz_rect_points(cut: Vector4) -> PackedVector2Array:
	return PackedVector2Array([Vector2(cut.x, cut.z), Vector2(cut.y, cut.z),
			Vector2(cut.y, cut.w), Vector2(cut.x, cut.w)])


## A finish rectangle clipped by its paving or coping outline.
func _obz_finish(cut: Vector4, field: PackedVector2Array, v: float, color: Color) -> void:
	if cut.y - cut.x < 0.008 or cut.w - cut.z < 0.008:
		return
	for poly: PackedVector2Array in Geometry2D.intersect_polygons(_obz_rect_points(cut), field):
		var indices := Geometry2D.triangulate_polygon(poly)
		for i in range(0, indices.size(), 3):
			var a := poly[indices[i]]
			var b := poly[indices[i + 1]]
			var c := poly[indices[i + 2]]
			if absf((b - a).cross(c - a)) >= 0.00004:
				_ktri(a.x, a.y, b.x, b.y, c.x, c.y, v, color)


## Split before clipping so a window can cut the middle of a strip without leaving
## a hole polygon or ending the joint somewhere in otherwise solid masonry.
func _obz_finish_around(rect: Vector4, field: PackedVector2Array, v: float, color: Color,
		cuts: Array[Vector4]) -> void:
	var pieces: Array[Vector4] = [rect]
	for cut: Vector4 in cuts:
		var next: Array[Vector4] = []
		for r: Vector4 in pieces:
			var left := maxf(r.x, cut.x)
			var right := minf(r.y, cut.y)
			var low := maxf(r.z, cut.z)
			var high := minf(r.w, cut.w)
			if right <= left or high <= low:
				next.append(r)
				continue
			next.append(Vector4(r.x, left, r.z, r.w))
			next.append(Vector4(right, r.y, r.z, r.w))
			next.append(Vector4(left, right, r.z, low))
			next.append(Vector4(left, right, high, r.w))
		pieces = next
	for piece: Vector4 in pieces:
		_obz_finish(piece, field, v, color)


func _obz_courses(width: float, first: float, top: float, pitch: float, stone: Color,
		cuts: Array[Vector4]) -> void:
	var field := _obz_paving_edge(0.0, width, _face + 0.035, 0.0)
	field.append(Vector2(width, top + 1.0))
	field.append(Vector2(0.0, top + 1.0))
	var y := first
	while y + 0.055 < top:
		_obz_finish_around(Vector4(0.0, width, y, y + 0.055), field,
				_face + 0.035, stone.darkened(0.12), cuts)
		y += pitch


## Same record as the profiled ground floor. The threshold is the highest street
## sample, while an existing raised entrance keeps its actual landing as its sill.
## `own` is false where the opening is also a row of the house's `openings` in the set file.
func _obz_record_opening(span: Vector2, sill: float, head: float, clear_head: float,
		first: float, kind: String, own := true) -> void:
	var samples: Array[float] = []
	for u: float in [span.x, (span.x + span.y) * 0.5, span.y]:
		samples.append(_obz_pavement(u))
	fp_openings.append({"own": own, "site": _r2["site"], "u": span, "kind": kind, "threshold": samples.max(),
			"sill": sill, "head": head, "clear_head": clear_head, "first": first,
			"face": PackedVector2Array([_o, _w(_front_w, 0.0)]), "samples": samples})


## A thin glazed hood in a metal perimeter. The glass is visible from above and below,
## and the narrow centre ribs and its wall tie use the same shared surface as the joinery.
func _obz_glass_hood(span: Vector2, y: float, depth: float, metal: Color, bays: int) -> void:
	var glass := PAL_GLASS_STEEL
	for v: float in [0.04, depth - 0.035]:
		_kbox(span.x, span.y, v - 0.04, v + 0.04, y - 0.025, y + 0.085, metal)
	for i in bays + 1:
		var u := lerpf(span.x, span.y, float(i) / bays)
		_kbox(u - 0.035, u + 0.035, 0.09, depth - 0.08, y - 0.025, y + 0.085, metal)
	for side: int in [-1, 1]:
		var h := y + (0.063 if side > 0 else 0.020)
		var a := _w(span.x, 0.08)
		var b := _w(span.y, 0.08)
		var c := _w(span.y, depth - 0.075)
		var d := _w(span.x, depth - 0.075)
		_mode = M_GLASS
		_quad(Vector3(a.x, h, a.y), Vector3(b.x, h, b.y), Vector3(c.x, h, c.y),
				Vector3(d.x, h, d.y), Vector3.UP * side, glass)
	_mode = M_STONE


## A landing and its short flight sit on the highest pavement along the foot and at the jambs.
## The skirt closes the edge on the downhill side.
func _obz_entry_steps(span: Vector2, sill: float, depth: float, stone: Color) -> void:
	var u := (span.x + span.y) * 0.5
	var foot := _obz_threshold(span, depth)
	var low := minf(foot, _obz_pavement(span.y)) - 0.28
	var rise := sill - foot
	if rise < 0.07:
		_kbox(span.x, span.y, 0.0, depth, low, sill, stone)
	else:
		var risers := ceili(rise / 0.18)
		kit_stair_flight(_w(u, depth), _w(u, 0.0), foot, sill, span.y - span.x, risers,
				stone, StairSide.CLOSED, StairSide.CLOSED, 0.95, stone, low)


## The first-floor line and both roofs come from the shell. The wide corner frames and the
## single tower loggia stack put the photograph's asymmetry back into the Oboźna elevation.
func _build_obz_corner(site: Dictionary) -> void:
	var look: Dictionary = site["look"]
	var part: Dictionary = site["parts"][0]
	# The profile shell has just set _g from the lowest vertex of this same part.
	var first := _g + float(look["ground"])
	var wall: Color = look["wall"]
	var frame: Color = look["frame"]
	var from := Vector2(-215.1, -591.4)
	var to := Vector2(-242.1, -579.5)
	var along := (to - from).normalized()
	kit_night("flats_warm", 21.9)
	for volume: Array in _mf_volumes(_mf_outline(part, look), float(part["h"]), look):
		var ring: PackedVector2Array = volume[0]
		var tower := float(volume[1]) > 20.0
		var top := _g + float(volume[1])
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			var out := _out(ring, a, b)
			var width := kit_front_out(a, b, out)
			var street := _a.dot(along) > 0.99 and absf((_o - from).dot(out)) < 0.08
			var side := tower and width > 50.0 and out.x < -0.8
			if not street and not side:
				continue
			kit_flat(3.8)
			var cuts := _obz_recesses()
			_obz_courses(width, first - 14 * 0.45, first - 0.12, 0.45, OBZ_CORNER_BASE, cuts)
			var foot := _obz_paving_edge(0.0, width, 0.075, -0.025)
			var plinth := foot.duplicate()
			for j in range(foot.size() - 1, -1, -1):
				plinth.append(foot[j] + Vector2(0.0, 0.50))
			_obz_finish_around(Vector4(0.0, width, _g - 0.40, first), plinth, 0.075,
					OBZ_CORNER_BASE.darkened(0.27), cuts)
			if side or not tower:
				var profile: Dictionary = look["facades"][2 if side else 0]
				for axis: float in profile["axes"]:
					for floor_i in (4 if side else 2):
						var sill := first + floor_i * 3.25 + 0.87
						var last := 3 if side else 1
						var tall := minf(1.94, 1.9 * (1.12 if floor_i == 0 else (0.82 if floor_i == last else 1.0)))
						_obz_surround(width * axis, sill, tall, 0.61, frame)
			kit_ledge(0.06, width - 0.06, first - 0.14, 0.15, wall.darkened(0.11), 0.17)
			if side:
				for u: float in [2.25, 6.0, 9.9, 13.8, 17.7, 21.6, 25.5, 29.4, 33.3, 37.2, 41.1, 45.0, 48.9, 52.8, 56.2]:
					kit_casement(u, first + 13.78, 1.83, 0.61, frame, PAL_GLASS_DARK, Bars.MULLION, false)
					_obz_surround(u, first + 13.78, 1.83, 0.61, frame)
				_obz_downpipe(0.58, top - 0.28)
				kit_round_sconce(3.14, first - 0.35, 0.14, PAL_IRON, PAL_CREAM_STONE)
				continue
			var offset := (_o - from).dot(along)
			if tower:
				for floor_i in 5:
					var y := first + floor_i * 3.25
					var mid := 21.7 - offset
					var sill := y + 0.21
					var head := minf(y + 2.91, top - 0.24)
					kit_deep_loggia(mid - 0.90, mid + 0.90, sill, head, 0.44, 0.045,
							wall.darkened(0.51), frame, PAL_GLASS_DARK, _lit_flat(mid, sill))
					kit_ledge(mid - 1.01, mid + 1.01, sill - 0.12, 0.12, frame, 0.54)
					kit_ledge(mid - 1.01, mid + 1.01, head, 0.10, frame, 0.47)
					for u: float in [mid - 0.95, mid + 0.95]:
						_kbox(u - 0.045, u + 0.045, 0.0, 0.44, sill + 0.035, head - 0.035, frame)
					kit_face(0.44)
					kit_railing(mid - 0.90, mid + 0.90, sill + 0.045, sill + 0.98, PAL_IRON, 0.15, 0.035)
					kit_face(0.0)
					if floor_i < 2:
						for u: float in [16.2, 18.6]:
							kit_casement(u - offset, y + 0.87, 1.9, 0.61, frame, PAL_GLASS_DARK, Bars.MULLION, false)
							_obz_surround(u - offset, y + 0.87, 1.9, 0.61, frame)
				kit_casement(24.6 - offset, first + 0.94, 1.65, 0.48, frame, PAL_GLASS_DARK, Bars.MULLION, false)
				_obz_surround(24.6 - offset, first + 0.94, 1.65, 0.48, frame)
				_obz_downpipe(0.18, _g + 12.65)
				kit_round_sconce(24.5 - offset, first - 0.28, 0.15, PAL_IRON, PAL_CREAM_STONE)
				_kbox(26.2 - offset, 27.4 - offset, -0.02, 0.11, first - 2.22, first - 0.96, PAL_OAK)
				_kquad(26.31 - offset, 27.29 - offset, first - 2.11, first - 1.07, 0.15, PAL_BRONZE)
				for poster: Vector4 in [Vector4(26.37, 26.81, -2.03, -1.18), Vector4(26.86, 27.23, -1.71, -1.14)]:
					_kquad(poster.x - offset, poster.y - offset, first + poster.z, first + poster.w, 0.185, PAL_WHITE_STONE)
					_kquad(poster.x + 0.04 - offset, poster.y - 0.04 - offset, first + poster.w - 0.15,
							first + poster.w - 0.08, 0.22, PAL_ROOF_TILE)
				kit_ledge(26.16 - offset, 27.44 - offset, first - 0.96, 0.08, PAL_OAK, 0.23)
				var plate := width - 1.10
				_kbox(plate - 0.85, plate + 0.85, -0.02, 0.08, first + 0.19, first + 0.55, OBZ_ADDRESS_BLUE)
				kit_face(0.08)
				kit_letters("OBOŹNA", plate, first + 0.29, 0.17, frame)
				kit_face(0.0)
			else:
				for floor_i in 2:
					var y := first + floor_i * 3.25
					kit_proud_block(0.31, 3.80, 0.30, y + 0.63, y + 2.90, wall.lightened(0.19), -1)
					kit_ledge(0.24, 3.89, y + 0.59, 0.17, frame, 0.46)
					kit_ledge(0.24, 3.89, y + 2.90, 0.14, frame, 0.46)
					kit_face(0.30)
					kit_casement(2.30, y + 0.80, 1.96, 1.15, frame, PAL_GLASS_DARK, Bars.THIRDS, false)
					kit_face(0.0)
				_obz_passage(first - 2.35, frame)
				kit_ledge(0.06, width - 0.06, top - 0.21, 0.18, wall, 0.40)
				kit_face(-0.15)
				kit_railing(0.27, width - 0.33, top + 0.50, top + 1.04, PAL_IRON, 0.28)
				for u: float in [0.83, 4.10, width - 0.70]:
					_kbox(u - 0.43, u + 0.43, -0.51, 0.01, top + 0.50, top + 0.99, wall)
				kit_face(0.0)
		if tower:
			kit_ledge_ring(ring, top - 0.24, 0.21, wall.darkened(0.17), 0.86)


## Slim plaster trim and a moulded stone sill around the existing casement.
func _obz_surround(u: float, sill: float, h: float, half: float, trim: Color) -> void:
	for side: float in [-1.0, 1.0]:
		var jamb := u + side * (half + 0.093)
		_kquad(jamb - 0.045, jamb + 0.045, sill - 0.05, sill + h + 0.09, 0.158,
				trim.darkened(0.07) if side < 0.0 else trim)
	_kquad(u - half - 0.14, u + half + 0.14, sill + h + 0.09, sill + h + 0.18, 0.158, trim)
	kit_ledge(u - half - 0.19, u + half + 0.19, sill - 0.115, 0.080, trim, 0.225)


func _obz_downpipe(u: float, top: float) -> void:
	var p := _w(u, 0.095)
	var sill := _obz_pavement(u) + 0.10
	_beam(Vector3(p.x, sill, p.y), Vector3(p.x, top, p.y), 0.105, PAL_DARK_STEEL)
	for y: float in [sill + 0.45, top - 0.55]:
		_kbox(u - 0.078, u + 0.078, 0.0, 0.165, y - 0.045, y + 0.045, PAL_IRON)


## The existing closed carriage recess has a shallow, visibly arched masonry soffit.
func _obz_passage(head: float, trim: Color) -> void:
	var spring := head - 0.57
	var lining := OBZ_CORNER_BASE.darkened(0.36)
	for i in 8:
		var u0 := 1.0 + i * 0.35
		var u1 := u0 + 0.35
		var y0 := spring + 0.52 * sin(PI * i / 8.0)
		var y1 := spring + 0.52 * sin(PI * (i + 1) / 8.0)
		var a := _w(u0, -0.045)
		var b := _w(u1, -0.045)
		var c := _w(u1, -0.29)
		var d := _w(u0, -0.29)
		var norm := Vector3(b.x - a.x, y1 - y0, b.y - a.y).cross(Vector3(d.x - a.x, 0, d.y - a.y)).normalized()
		_quad(Vector3(a.x, y0, a.y), Vector3(b.x, y1, b.y), Vector3(c.x, y1, c.y),
				Vector3(d.x, y0, d.y), norm if norm.y < 0.0 else -norm, lining)
		_ktrap(u0, y0, head - 0.025, u1, y1, head - 0.025, -0.045, lining.lightened(0.11))
	var sign := _w(2.4, 0.105)
	_disc(Vector3(sign.x, head + 0.265, sign.y), Vector3(_b.x, 0, _b.y), 0.225, 12, PAL_SIGNAL_RED)
	_kquad(2.235, 2.565, head + 0.227, head + 0.303, 0.145, trim)
	kit_round_sconce(4.27, head + 0.05, 0.15, PAL_IRON, PAL_CREAM_STONE)
	_kbox(4.09, 4.45, 0.0, 0.08, head + 0.28, head + 0.63, OBZ_ADDRESS_BLUE)
	kit_face(0.08)
	kit_letters("7", 4.27, head + 0.335, 0.23, trim)
	kit_face(0.0)


## Oboźna 6. The profiled stone base supplies the two lowest rows and their pavement-based
## recesses. The big stair light interrupts the courses and string course.
func _build_obz_faculty(site: Dictionary) -> void:
	var look: Dictionary = site["look"]
	var frame: Color = look["frame"]
	var plaster: Color = look["wall"]
	var stone := OBZ_FACULTY_STONE
	var y := _g - 3.53
	var a := Vector2(-262.8, -588.8)
	var b := Vector2(-234.6, -602.2)
	var width := kit_front_out(a, b, Vector2(0.429, 0.903))
	kit_night("flats_warm", 11.37)
	kit_flat(2.8)
	var stone_cuts := _obz_recesses()
	stone_cuts.append(Vector4(18.78, 23.12, y + 7.78, y + 13.72))
	for u: float in [2.2, 4.9, 7.6, 10.4, 13.2, 16.1]:
		kit_deep_window(u, y + 8.90, 1.50, 0.71, stone, PAL_GLASS_DARK, frame, 0.18)
		_kquad(u - 0.028, u + 0.028, y + 9.06, y + 10.24, 0.124, frame)
		stone_cuts.append(Vector4(u - 0.79, u + 0.79, y + 8.82, y + 10.48))
	_obz_courses(width, y + 3.85, y + 10.85, 0.49, stone, stone_cuts)
	for span: Vector2 in [Vector2(0.06, 18.72), Vector2(23.18, width - 0.06)]:
		kit_ledge(span.x, span.y, y + 10.90, 0.11, stone.darkened(0.17), 0.18)
	for u: float in [2.2, 4.9, 7.6, 10.4, 13.2, 16.1, 25.9, 28.9]:
		kit_french_balcony_glass(u, y + 11.5, 1.90, 0.66, frame, PAL_BRONZE, PAL_GLASS_DARK, PAL_GLASS_PALE)
		kit_ledge(u - 0.85, u + 0.85, y + 13.48, 0.10, plaster.darkened(0.16), 0.25)
	_kbox(18.78, 23.12, -0.025, 0.10, y + 7.78, y + 13.72, frame)
	_kquad(18.9, 23.0, y + 7.90, y + 13.60, 0.142, PAL_GLASS_DARK, M_PAVILION)
	for u: float in [19.55, 20.25, 20.95, 21.65, 22.35]:
		_kbox(u - 0.035, u + 0.035, 0.10, 0.29, y + 7.91, y + 13.59, frame)
	_kquad(18.90, 23.0, y + 10.87, y + 10.97, 0.187, frame)
	kit_oculus(21.30, y + 6.10, 0.65, frame, 0.09, PAL_GLASS_DARK)
	_kbox(27.65, 28.60, 0.0, 0.09, y + 5.28, y + 5.91, PAL_BRONZE)
	_kbox(29.03, 29.46, 0.0, 0.08, y + 5.48, y + 5.79, OBZ_ADDRESS_BLUE)
	kit_face(0.08)
	kit_letters("6", 29.245, y + 5.55, 0.18, PAL_WHITE_STONE)
	kit_face(0.0)
	kit_ledge(0.06, width - 0.06, y + 14.70, 0.15, plaster.darkened(0.16), 0.35)

	width = kit_front_out(b, Vector2(-238.9, -611.0), Vector2(0.898, -0.440))
	var sill := maxf(y + 4.9, _obz_threshold(Vector2(4.31, 5.69)) + 0.06)
	var head := maxf(y + 7.0, sill + 2.10)
	kit_face(0.07)
	kit_wall(0.0, width, _g - 0.37, y + 10.95, stone, 0.09)
	_obz_courses(width, y + 3.85, y + 10.85, 0.49, stone,
			[Vector4(1.51, 8.49, sill, head),
			Vector4(1.25, 2.75, y + 8.80, y + 10.51), Vector4(4.25, 5.75, y + 8.80, y + 10.51),
			Vector4(7.25, 8.75, y + 8.80, y + 10.51)])
	kit_ledge(0.07, width - 0.07, y + 10.90, 0.11, stone.darkened(0.17), 0.16)
	kit_face(0.13)
	for u: float in [2.0, 5.0, 8.0]:
		kit_casement(u, y + 8.9, 1.5, 0.61, frame, PAL_GLASS_DARK, Bars.CROSS)
	kit_casement(5.0, y + 11.5, 1.90, 0.66, frame, PAL_GLASS_DARK, Bars.MULLION)
	kit_face(0.07)
	var door := Vector2(4.25, 5.75)
	for k in 5:
		var u := 2.2 + 1.4 * k
		kit_shop_pane(u, sill, head, 0.69, frame, PAL_GLASS_DARK, PAL_OAK.darkened(0.20), k != 2)
		_obz_record_opening(Vector2(u - 0.69, u + 0.69), sill, head, head - (0.05 if k == 2 else 0.11),
				y + 10.95, "door" if k == 2 else "shop")
	_kbox(5.38, 5.43, 0.15, 0.34, sill + 0.86, sill + 1.16, PAL_ALUMINIUM)
	kit_face(0.0)
	_obz_entry_steps(door, sill, 1.48, PAL_GREY_GRANITE)
	_obz_glass_hood(Vector2(1.40, 8.60), y + 7.7, 1.23, frame, 4)
	kit_ledge(0.06, width - 0.06, y + 14.70, 0.15, plaster.darkened(0.16), 0.35)


## Square granite slabs read from their 5 cm joints on the actual wall plane.
func _obz_granite(left: float, right: float, datum: float, top: Vector2, depth: float,
		cuts: Array[Vector4]) -> void:
	var field := _obz_paving_edge(left, right, depth, 0.0)
	for x: float in [right, left]:
		field.append(Vector2(x, top.y if x == right else top.x))
	var floor_y := INF
	for point: Vector2 in field:
		floor_y = minf(floor_y, point.y)
	var ceiling := maxf(top.x, top.y)
	var v := depth + 0.035
	var joint := OBZ_HOTEL_GRANITE.darkened(0.19)
	var y := datum + floorf((floor_y - datum) / 0.90) * 0.90
	while y < ceiling:
		_obz_finish_around(Vector4(left, right, y, y + 0.05), field, v, joint, cuts)
		y += 0.90
	var x := left + 0.90
	while x + 0.04 < right:
		_obz_finish_around(Vector4(x - 0.025, x + 0.025, floor_y, ceiling), field, v + 0.035, joint, cuts)
		x += 0.90


## On the hotel the base ribbon and its dark overhang turn with each real wall rather than
## crossing the jog in plan. The set-back storeys and terrace rails belong to the shell.
func _build_obz_hotel(site: Dictionary) -> void:
	var look: Dictionary = site["look"]
	var ring := _mf_outline(site["parts"][0], look)
	var stone: Color = look["wall"]
	var frame: Color = look["frame"]
	var y := _g - 5.61
	var start := Vector2(-250.5, -560.8)
	var dir := (Vector2(-276.5, -550.5) - start).normalized()
	kit_night("hotel_grid", 23.49)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var width := kit_front_out(a, b, out)
		var street := out.y < -0.65
		var side := out.x > 0.8 and width > 20.0
		var jog := out.x < -0.8 and Geometry2D.is_point_in_polygon(
				(a + b) * 0.5 - out * 0.45, ring) and a.x < -274.0 and b.x < -274.0
		if not street and not side and not jog:
			continue
		var east := street and _o.distance_to(start) < 1.0
		var margin := 0.25 if width > 4.0 else 0.16
		kit_face(0.035)
		kit_wall(margin, width - margin, _g - 0.37, y + 9.95, OBZ_HOTEL_GRANITE, 0.0)
		kit_face(0.0)
		_kquad(0.10, width - 0.10, y + 9.96, y + 11.73, 0.045, frame)
		_kquad(0.14, width - 0.14, y + 10.0, y + 11.70, 0.087, PAL_GLASS_DARK, M_GLASS)
		_kquad(0.14, width - 0.14, y + 10.0, y + 11.70, 0.121, PAL_OCHRE, M_NIGHT_LAMP)
		var count := maxi(1, roundi(width / 1.48))
		for k in range(1, count):
			var u := width * k / count
			_kquad(u - 0.025, u + 0.025, y + 10.0, y + 11.70, 0.158, frame)
		kit_ledge(0.10, width - 0.10, y + 11.98, 0.22, PAL_DARK_STEEL, 0.73 if width > 5.0 else 0.43)
		kit_shade(0.10, width - 0.10, y + 11.98, 0.22, frame, 0.052)
		var base_cuts: Array[Vector4] = []
		if east:
			var shift := (start - _o).dot(dir)
			var cafe := Vector2(9.0, 12.0) + Vector2.ONE * shift
			var lobby := Vector2(13.0, 18.0) + Vector2.ONE * shift
			var cafe_sill := maxf(y + 6.60, _obz_threshold(cafe) + 0.10)
			var lobby_sill := maxf(y + 6.60, _obz_threshold(lobby) + 0.035)
			var lobby_head := maxf(y + 8.90, lobby_sill + 2.18)
			kit_face(0.10)
			for k in 2:
				var u := cafe.x + (k + 0.5) * 1.5
				var span := Vector2(u - 0.74, u + 0.74)
				kit_shop_pane(u, cafe_sill, y + 8.90, 0.74, frame, PAL_GLASS_DARK, PAL_OCHRE, true)
				_obz_record_opening(span, cafe_sill, y + 8.90, y + 8.79, y + 12.2, "shop")
			for k in 4:
				var u := lobby.x + (k + 0.5) * 1.25
				kit_shop_pane(u, lobby_sill, lobby_head, 0.62, frame, PAL_GLASS_DARK, PAL_OCHRE, k in [0, 3])
				if k in [0, 3]:
					_obz_record_opening(Vector2(u - 0.62, u + 0.62), lobby_sill, lobby_head,
							lobby_head - 0.11, y + 12.2, "shop")
			_obz_record_opening(Vector2(lobby.x + 1.255, lobby.y - 1.255), lobby_sill, lobby_head,
					lobby_head - 0.05, y + 12.2, "door")
			base_cuts = [Vector4(cafe.x, cafe.y, cafe_sill, y + 8.90),
					Vector4(lobby.x, lobby.y, lobby_sill, lobby_head)]
			var centre := (lobby.x + lobby.y) * 0.5
			for u: float in [centre - 0.14, centre + 0.14]:
				_kbox(u - 0.025, u + 0.025, 0.18, 0.31, lobby_sill + 0.84, lobby_sill + 1.15, PAL_ALUMINIUM)
			kit_face(0.0)
			_obz_entry_steps(Vector2(lobby.x + 1.10, lobby.y - 1.10), lobby_sill, 0.90, PAL_GREY_GRANITE)
			_obz_glass_hood(Vector2(lobby.x - 0.16, lobby.y + 0.16), y + 9.16, 1.12, frame, 3)
			_obz_ramp(20.0 + shift, width - 0.12, y + 7.20, y + 10.20)
		elif street or jog:
			_obz_ramp(0.12, width - 0.12, y + (10.20 if width < 3.0 else 10.50), y + 10.50)
		# The west retaining wall stands above this band and carries its own granite joints.
		if east or side:
			_obz_granite(margin, width - margin, y + 9.95, Vector2.ONE * (y + 9.95), 0.035, base_cuts)
		if width < 3.0:
			continue  # The narrow masonry jog carries the ribbon around the corner.
		var bays := maxi(1, roundi((width - margin * 2.0) / 3.22))
		var pitch := (width - margin * 2.0) / bays
		kit_flat(pitch)
		for storey in 4:
			var base := y + 12.2 + storey * float(look["floor"])
			var slots := []
			for bay in bays:
				var u := margin + pitch * (bay + 0.5)
				var half := pitch * (0.35 if (bay + storey * 2) % 7 == 3 else 0.28)
				slots.append([u - half, u + half])
			kit_slotted_wall(margin, width - margin, base + 0.035, base + 2.68, slots,
					stone, PAL_GLASS_DARK, M_GLASS, 0.27, 0.19, 0.46)
			for k in range(1, bays):
				var joint := margin + pitch * k
				_kquad(joint - 0.018, joint + 0.018, base + 0.08, base + 2.64, 0.497,
						stone.darkened(0.12))
			for span: Array in slots:
				var u := (float(span[0]) + float(span[1])) * 0.5
				var pane := _lit_flat(u, base)
				_kquad(span[0], span[1], base + 0.26, base + 2.38, 0.08, PAL_GLASS_DARK, pane)
				_kquad(u - 0.033, u + 0.033, base + 0.24, base + 2.40, 0.12, frame)
				var loggia := float(span[1]) - float(span[0]) > pitch * 0.66
				if loggia:
					_kquad(span[0], span[1], base + 0.31, base + 0.37, 0.43, frame)
				else:
					_kquad(span[0], span[1], base + 0.25, base + 1.20, 0.40, PAL_GLASS_PALE.darkened(0.14))
				_kquad(span[0], span[1], base + 1.16, base + 1.23, 0.435, PAL_ALUMINIUM)
		for band: float in [17.5, 23.3]:
			kit_ledge(0.08, width - 0.08, y + band - 0.13, 0.15, stone.lightened(0.12), 0.58)


## The smooth top and low skirt follow the road in short strips, including the bent west end.
func _obz_ramp(left: float, right: float, low_top: float, high_top: float) -> void:
	var count := maxi(1, ceili((right - left) / 2.0))
	var stone := OBZ_HOTEL_GRANITE
	var depth := 1.10
	_obz_granite(left, right, high_top, Vector2(low_top, high_top), depth, [])
	# The bank stands 1.1 m out of the outline, so it carries its own collider.
	_collide_proud(left, right, depth, _obz_grade((left + right) * 0.5, depth), minf(low_top, high_top))
	for k in count:
		var t0 := float(k) / count
		var t1 := float(k + 1) / count
		var u0 := lerpf(left, right, t0)
		var u1 := lerpf(left, right, t1)
		var a := _w(u0, depth)
		var b := _w(u1, depth)
		var bottom := Vector2(map.terrain_height(a.x, a.y), map.terrain_height(b.x, b.y)) - Vector2.ONE * 0.10
		var top := Vector2(lerpf(low_top, high_top, t0), lerpf(low_top, high_top, t1))
		kit_face(depth)
		kit_wall_profile(u0, u1, bottom, top, stone)
		kit_face(0.0)
		var c := _w(u1, 0.08)
		var d := _w(u0, 0.08)
		var up := (Vector3(b.x, top.y, b.y) - Vector3(a.x, top.x, a.y)).cross(
				Vector3(d.x, top.x, d.y) - Vector3(a.x, top.x, a.y)).normalized()
		_quad(Vector3(a.x, top.x, a.y), Vector3(b.x, top.y, b.y), Vector3(c.x, top.y, c.y),
				Vector3(d.x, top.x, d.y), up if up.y > 0.0 else -up, stone.lightened(0.07))
		if k == 0:
			_wall(d, a, bottom.x, top.x, -_a, stone.darkened(0.13))
		if k == count - 1:
			_wall(b, c, bottom.y, top.y, _a, stone.darkened(0.13))


## The canteen is a single floor of segmental casements above the visible grey basement.
func _build_obz_canteen(site: Dictionary) -> void:
	var look: Dictionary = site["look"]
	var wall: Color = look["wall"]
	var frame: Color = look["frame"]
	var y := _g - 0.16
	var corner := Vector2(-218.6, -611.4)
	var ring := _mf_outline(site["parts"][0], look)
	kit_moulded_cornice_ring(ring, y + 8.28, 0.44, 0.31, wall.darkened(0.14), wall, frame)
	kit_night("flats_warm", 8.6)
	for west: bool in [false, true]:
		var width := kit_front_out(Vector2(-224.9, -625.4), corner, Vector2(-0.912, 0.410)) if west else \
				kit_front_out(corner, Vector2(-204.6, -617.6), Vector2(0.405, 0.914))
		kit_flat(4.5)
		kit_ledge(0.06, width - 0.06, _g + float(look["ground"]) - 0.14, 0.14, OBZ_CANTEEN_STONE, 0.17)
		for u: float in ([2.1, 9.1] if west else [3.1, 7.6, 12.1]):
			var sill := y + 5.40
			kit_segmental_panel(u, sill, y + 7.13, 0.55, 0.27, frame, PAL_GLASS_DARK)
			_kquad(u - 0.028, u + 0.028, sill, y + 7.34, 0.116, frame)
			kit_ledge(u - 0.72, u + 0.72, sill - 0.12, 0.11, frame, 0.24)
			_kquad(u - 0.535, u + 0.535, sill + 1.04, sill + 1.10, 0.155, frame)
		for left: float in [0.05, width - 1.35]:
			var right := left + 1.30
			var course := _g + float(look["ground"]) + 0.04
			var pavement := _obz_threshold(Vector2(left, right))
			for bed in range(-13, 8):
				var low := course + bed * 0.39
				if low > pavement + 0.04:
					kit_ledge(left, right, low, 0.30, OBZ_CANTEEN_QUOIN, 0.06)
		if west:
			var door := Vector2(5.40, 6.80)
			var sill := maxf(y + 4.80, _obz_threshold(door) + 0.08)
			kit_door(6.10, sill, 2.29, 0.68, frame, PAL_DARK_DOOR)
			_obz_record_opening(Vector2(5.42, 6.78), sill, sill + 2.29, sill + 2.29, y + 8.75, "door")
			_obz_entry_steps(door, sill, 1.50, PAL_GREY_GRANITE)
			_obz_glass_hood(Vector2(5.10, 7.10), y + 7.60, 0.95, PAL_DARK_STEEL, 2)
			for u: float in [4.88, 7.32]:
				_kbox(u - 0.065, u + 0.065, -0.02, 0.14, y + 6.77, y + 7.08, PAL_IRON)
				_kbox(u - 0.105, u + 0.105, 0.12, 0.29, y + 6.78, y + 7.02,
						PAL_CREAM_STONE, M_LAMP)
				_kbox(u - 0.14, u + 0.14, 0.09, 0.32, y + 7.02, y + 7.10, PAL_IRON)
			var pipe := _w(11.3, 0.13)
			_beam(Vector3(pipe.x, _obz_pavement(11.3) + 0.05, pipe.y),
					Vector3(pipe.x, y + 8.29, pipe.y), 0.095, PAL_DARK_STEEL)


## Surveyed colours of the red office, stair tower and slab at the top of the block.
const OBZ_ENAMEL := [Color("#642a22"), Color("#6b2d24"), Color("#733127")]
const OBZ_OCHRE := Color("#a08c5a")
const OBZ_CREAM := Color("#e6e1d4")
const OBZ_PORCH := Color("#5f7480")
const OBZ_SLAB := Color("#e2dfd6")
const OBZ_BALCONY_LIGHT := Color("#ecebe6")
const OBZ_BALCONY_GREY := Color("#9a9c9b")
const OBZ_STOREFRONT := Color("#745238")

const OBZ_OFFICE_EAST := Vector2(-57.3, -630.4)
const OBZ_OFFICE_WEST := Vector2(-80.0, -619.1)
const OBZ_SLAB_EAST := Vector2(-79.5, -618.1)
const OBZ_SLAB_CORNER := Vector2(-90.5, -612.5)
const OBZ_CAFE_NOTCH := Vector2(-90.9, -613.2)
const OBZ_CAFE_CORNER := Vector2(-92.7, -612.2)
const OBZ_SLAB_WEST := Vector2(-86.1, -599.9)


## Ten red-glass bays, a separate stair entrance and the two axes of the lower cream wing.
## The shell has already set _g to the lowest mapped part vertex on this map.
func _build_obz_office(site: Dictionary) -> void:
	var datum := _g + 15.76
	var width := kit_front_out(OBZ_OFFICE_EAST, OBZ_OFFICE_WEST, Vector2(-0.45, -0.89))
	_obz_red_glass(datum)
	var stair_mid := 16.0
	kit_night("flats_warm")
	for y: float in [-9.45, -6.02, -2.66, 0.74, 5.05]:
		for offset: float in [-1.15, 0.0, 1.15]:
			kit_proud_window(stair_mid + offset, datum + y, 0.76, 0.34, [1.0],
					PAL_DARK_STEEL, PAL_GLASS_DARK, OBZ_OCHRE, 0.14)
	var cream_start := 18.7
	for u: float in [lerpf(cream_start, width, 0.28), lerpf(cream_start, width, 0.73)]:
		for y: float in [-8.4, -5.3, -2.0, 1.1]:
			kit_proud_window(u, datum + y, 1.38, 0.82, [1.15, 1.0],
					PAL_WHITE_STONE, PAL_GLASS_STEEL, OBZ_CREAM, 0.19)
	_obz_glazed_porch(stair_mid, datum - 10.3, datum - 9.45, _obz_opening_rows(site, "porch"))


## Opaque enamel and vision glass share the kit's 8 cm black grid. The occupied
## offices alternate warm-white and cool-white pavilion tones.
func _obz_red_glass(datum: float) -> void:
	var cuts := [-12.6, -10.9, -9.2, -7.3, -5.7, -3.7, -1.9, -0.1, 1.6, 3.5, 5.0, 7.0]
	var pitch := 1.268
	var inset := 0.31
	kit_face(0.025)
	for col in 10:
		var u0 := inset + col * pitch
		var u1 := u0 + pitch
		for row in cuts.size() - 1:
			var vision := row % 2 == 1 and col not in [2, 7]
			var tint: Color = PAL_GLASS_NAVY.lightened(0.055 * ((col + row) % 3)) if vision else OBZ_ENAMEL[(col * 2 + row) % 3]
			var lit := vision and (col + 2 * row) % 3 == 0
			var light := M_PAVILION + (0.90625 if (col + row) % 4 < 2 else 0.9375)
			var closed := M_PAVILION + 0.96875 if vision else M_STONE
			kit_curtain_grid(u0, u1, [datum + cuts[row], datum + cuts[row + 1]], 1,
					tint, PAL_IRON, [], light, 0.08, 0.08, lit, closed, 0.035)
	kit_face(0.0)
	var first := datum - 12.6
	kit_ledge(0.05, 13.28, first - 0.12, 0.12, PAL_IRON, 0.24)
	for pair: Vector2 in [Vector2(0.03, inset), Vector2(inset + pitch * 10, 13.29)]:
		kit_proud_block(pair.x, pair.y, 0.19, first - 0.12, datum + 7.0, PAL_PALE_CONCRETE)
	# The ribbon sits behind its lip and the tiled base. Follow the pavement at each tile.
	var head := first - 0.15
	var tiles := 22
	for i in tiles:
		var u0 := lerpf(0.03, 13.27, float(i) / tiles)
		var u1 := lerpf(0.03, 13.27, float(i + 1) / tiles)
		var pavement := Vector2(_obz_grade(u0, 0.15), _obz_grade(u1, 0.15))
		var cap := pavement + Vector2(0.43, 0.43)
		kit_face(0.085)
		kit_wall_profile(u0, u1, cap - Vector2(0.04, 0.04), Vector2(head, head), PAL_IRON)
		var sill := maxf(cap.x, cap.y) + 0.06
		_kquad(u0 + 0.025, u1 - 0.025, sill, head - 0.045, 0.12,
				PAL_GLASS_DARK, M_PAVILION + 0.96875)
		kit_face(0.17)
		kit_wall_profile(u0, u1, pavement - Vector2(0.05, 0.05), cap,
				PAL_DARK_BRICK.lightened(0.035 * (i % 3)))
	kit_face(0.0)


## The porch is a shallow glazed vestibule. The landing follows the full width of the
## pavement below it, so its downhill corner has a riser and the door sits on the landing.
func _obz_glazed_porch(u: float, apex: float, first: float, rows: Array) -> void:
	var half := 1.97
	var depth := 1.20
	var side0 := u - half
	var side1 := u + half
	var nose0 := _w(side0, depth)
	var nose1 := _w(side1, depth)
	var dock0 := _w(side0, 0.025)
	var dock1 := _w(side1, 0.025)
	var sill := float(_obz_opening_samples(Vector2(u - 0.67, u + 0.67), depth + 0.5).max())
	var spring := maxf(apex - 0.92, sill + 2.28)
	var out := _b
	var along := _a
	_obz_landing(side0, side1, depth + 0.20, sill)
	_collide_proud(side0, side1, depth, sill, spring)
	kit_glass_vault(_w(u, 0.0), _w(u, depth + 0.03), spring, half, apex - spring, 3,
			PAL_GLASS_STEEL, OBZ_PORCH, true)
	_kbox(side0, side1, 0.02, depth + 0.03, spring - 0.095, spring, OBZ_PORCH)

	var faces := [[nose0, nose1, out], [dock0, nose0, -along], [nose1, dock1, along]]
	for row: Dictionary in rows:
		var edge: Array = faces[int(row["edge"])]
		var width := kit_front_out(edge[0], edge[1], edge[2])
		var span := _obz_opening_span(row, width)
		var samples := _obz_opening_samples(span)
		var threshold: float = samples.max()
		var door: bool = row["kind"] == "door"
		var base := threshold if door else maxf(sill + 0.18, threshold + 0.06)
		var head := spring - 0.095
		var centre := (span.x + span.y) * 0.5
		if not door:
			_kquad(span.x, span.y, sill, base, 0.055, OBZ_PORCH)
		var glow := Color(0.30, 0.19, 0.11) if int(row["edge"]) == 0 else Color.TRANSPARENT
		kit_shop_pane(centre, base, head, float(row["half"]), OBZ_PORCH, PAL_GLASS_STEEL, glow)
		if door:
			kit_proud_block(centre + 0.42, centre + 0.47, 0.17, base + 0.91, base + 1.14, PAL_ALUMINIUM)
		_obz_slab_record(width, span, row["kind"], samples, base, head, head - 0.11, first)
	kit_front_out(nose0, nose1, out)
	_ktri(0.27, spring + 0.07, 3.67, spring + 0.07, half, apex - 0.14, 0.065,
			PAL_GLASS_STEEL, M_PAVILION + 0.96875)


## A stone tread with its exposed edge and returns closed down to the hill.
func _obz_landing(u0: float, u1: float, depth: float, top: float) -> void:
	var stone := PAL_GREY_GRANITE
	kit_pitch_polygon(PackedVector3Array([Vector3(u0, top, 0.0), Vector3(u1, top, 0.0),
			Vector3(u1, top, depth), Vector3(u0, top, depth)]), stone)
	kit_face(depth)
	var bottom := Vector2(minf(top, _obz_grade(u0, depth) - 0.04), minf(top, _obz_grade(u1, depth) - 0.04))
	kit_wall_profile(u0, u1, bottom, Vector2(top, top), stone.darkened(0.18))
	_obz_tread_end(u0, 0.0, depth, top, -1.0, stone)
	_obz_tread_end(u1, 0.0, depth, top, 1.0, stone)
	kit_face(0.0)


## A level tread end between the wall and its outer edge, closed down to local terrain.
func _obz_tread_end(u: float, near: float, far: float, top: float, side: float, stone: Color) -> void:
	var a := _w(u, near)
	var b := _w(u, far)
	var low_a := minf(top - 0.02, _obz_grade(u, near) - 0.04)
	var low_b := minf(top - 0.02, _obz_grade(u, far) - 0.04)
	_quad(Vector3(a.x, low_a, a.y), Vector3(b.x, low_b, b.y), Vector3(b.x, top, b.y),
			Vector3(a.x, top, a.y), Vector3(_a.x, 0.0, _a.y) * side, stone.darkened(0.18))


## Terrain at a feature's actual projection, where a step or ramp meets the ground.
func _obz_grade(u: float, v: float) -> float:
	var p := _w(u, v)
	return map.terrain_height(p.x, p.y)


## Dress the slab's closed shell with its lobby, corner cafe and panel joints.
func _build_obz_slab(site: Dictionary) -> void:
	var first := _g + 5.95
	var terrace := _g + 30.25
	kit_night("panel_estate", terrace - _g)
	var street := kit_front_out(OBZ_SLAB_EAST, OBZ_SLAB_CORNER, Vector2(-0.45, -0.89))
	kit_joints(0.10, street - 0.10, first, first + 9.0 * 2.75, 4.05, 2.75, OBZ_SLAB)
	for floor in 9:
		var sill := first + floor * 2.75 + 0.84
		kit_casement(street * 0.30, sill, 1.36, 1.38, PAL_WHITE_STONE, PAL_GLASS_STEEL, Bars.THIRDS, true)
		kit_casement(street * 0.73, sill, 1.36, 0.88, PAL_WHITE_STONE, PAL_GLASS_STEEL, Bars.MULLION, true)
	kit_ledge(0.05, street - 5.72, first, 0.10, OBZ_SLAB, 0.20)
	_obz_slab_openings(street, first, _obz_opening_rows(site, "street"))
	var pier_base := minf(_obz_grade(3.93, 0.1), _obz_grade(4.33, 0.1)) - 0.04
	kit_proud_block(3.93, 4.33, 0.085, pier_base, first - 0.14, PAL_GREY_STONE)
	kit_face(0.085)
	kit_lesenes(3.96, 4.30, pier_base, first - 0.14, 5, PAL_DARK_STEEL.lightened(0.18), 0.033)
	kit_face(0.0)
	var slat_base := maxf(_obz_pavement(4.37), _obz_pavement(7.72)) + 0.40
	_kquad(4.37, 7.72, slat_base, first - 0.19, 0.04, PAL_OAK.darkened(0.37))
	for i in 25:
		var u := 4.40 + i * 0.134
		kit_proud_block(u, u + 0.066, 0.11, slat_base, first - 0.19, OBZ_STOREFRONT.lightened(0.035 * (i % 3)))
	var planter_base := minf(_obz_grade(1.17, 0.52), _obz_grade(1.95, 0.86))
	kit_hedge_planter(1.56, 0.69, planter_base, Vector2(0.78, 0.46), PAL_GREY_GRANITE, Color("#596141"))
	_obz_cafe_canopy(first - 0.015)

	var notch := kit_front_out(OBZ_SLAB_CORNER, OBZ_CAFE_NOTCH, Vector2(0.87, -0.50))
	_obz_slab_openings(notch, first, _obz_opening_rows(site, "notch"))
	var return_bay := kit_front_out(OBZ_CAFE_NOTCH, OBZ_CAFE_CORNER, Vector2(-0.49, -0.87))
	_obz_slab_openings(return_bay, first, _obz_opening_rows(site, "corner"))
	var side := kit_front_out(OBZ_CAFE_CORNER, OBZ_SLAB_WEST, Vector2(-0.88, 0.47))
	_obz_slab_openings(side, first, _obz_opening_rows(site, "side"))
	_obz_slab_side([Vector2(0.32, 5.82), Vector2(6.22, 11.72)], first, side)
	kit_ledge(6.12, 8.28, first - 0.03, 0.14, PAL_DARK_STEEL, 0.83)

	var park := kit_front_out(Vector2(-82.5, -595.0), Vector2(-70.4, -601.1), Vector2(0.45, 0.89))
	_obz_slab_side([Vector2(0.65, 5.70), Vector2(6.30, 11.40)], first, park)
	var yard := kit_front_out(Vector2(-70.4, -601.1), OBZ_SLAB_EAST, Vector2(0.88, -0.47))
	_obz_slab_side([Vector2(0.55, 3.85), Vector2(4.26, 7.56)], first, yard)
	var return_width := kit_front_out(Vector2(-85.3, -600.3), Vector2(-82.5, -595.0), Vector2(-0.88, 0.47))
	_obz_slab_side([Vector2(0.50, 4.88)], first, return_width)


## Each exposed slab has French casements behind the projecting deck, with metal caps
## over alternating enamel panels. Joint runs fit the spaces between the balconies.
func _obz_slab_side(columns: Array, first: float, width: float) -> void:
	var cursor := 0.08
	for span: Vector2 in columns:
		var rail_y := first + 9.0 * 2.75
		if span.x - cursor > 0.24:
			kit_joints(cursor, span.x, first, rail_y, 2.40, 2.75, OBZ_SLAB)
		cursor = span.y
		for floor in 9:
			var y := first + floor * 2.75
			var panel := OBZ_BALCONY_LIGHT if floor % 2 == 0 else OBZ_BALCONY_GREY
			kit_balcony_run(span.x, span.y, y, Rail.SOLID, panel, OBZ_SLAB, 1.2)
			for fraction: float in [0.27, 0.73]:
				var u := lerpf(span.x, span.y, fraction)
				kit_casement(u, y + 0.13, 2.02, (span.y - span.x) * 0.19, PAL_WHITE_STONE,
						PAL_GLASS_DARK, Bars.MULLION, false)
			# Dark metal rail above the panel coping, with posts seated on the balcony front.
			for fraction: float in [0.05, 0.50, 0.95]:
				var u := lerpf(span.x, span.y, fraction)
				_kquad(u - 0.022, u + 0.022, y + 1.05, y + 1.19, 1.24, PAL_DARK_STEEL)
			_kquad(span.x, span.y, y + 1.19, y + 1.23, 1.24, PAL_IRON)
	if width - cursor > 0.34:
		kit_joints(cursor, width - 0.08, first, first + 9.0 * 2.75, 2.40, 2.75, OBZ_SLAB)


## Custom openings live in the same facade rows as profiled openings. The yard key
## tells the profile builder to leave those faces plain for the site's own work.
func _obz_opening_rows(site: Dictionary, face: String) -> Array:
	for row: Dictionary in site["look"]["facades"]:
		if row.get("own_face", "") == face:
			return row["openings"]
	return []


func _obz_opening_span(row: Dictionary, width: float) -> Vector2:
	var u := float(row["at"]) * width
	var half := float(row["half"])
	return Vector2(u - half, u + half)


func _obz_opening_samples(span: Vector2, depth := 0.5) -> Array[float]:
	return [_obz_grade(span.x, depth), _obz_grade((span.x + span.y) * 0.5, depth), _obz_grade(span.y, depth)]


## Same record as the profile builder, with world endpoints of the actual front.
func _obz_slab_record(width: float, span: Vector2, kind: String, samples: Array[float],
		sill: float, head: float, clear_head: float, first: float) -> void:
	fp_openings.append({"site": _r2["site"], "u": span, "kind": kind, "threshold": samples.max(),
			"sill": sill, "head": head, "clear_head": clear_head, "first": first,
			"face": PackedVector2Array([_o, _w(width, 0.0)]), "samples": samples})


## Tall single panes in 11 cm frames sit close to the pavement. The dark entrance
## has its own leaf and handrail, and the quieter lobby glazing has a dim room behind it.
func _obz_slab_openings(width: float, first: float, rows: Array) -> void:
	for row: Dictionary in rows:
		var span := _obz_opening_span(row, width)
		var samples := _obz_opening_samples(span)
		var threshold: float = samples.max()
		var kind: String = row["kind"]
		var use: String = row["use"]
		var sill := threshold + float(row.get("sill", 0.0))
		var head := first - float(row.get("head", 0.22))
		var centre := (span.x + span.y) * 0.5
		var timber := OBZ_STOREFRONT.lightened(0.13)
		kit_face(0.025)
		match use:
			"cafe":
				kit_curtain_grid(span.x, span.y, [sill, head], 1, Color("#4b4a45"), timber,
						[], M_PAVILION + 0.875, 0.22, 0.22, true, M_STONE, 0.035)
			"dark":
				kit_curtain_grid(span.x, span.y, [sill, head], 1, PAL_DARK_DOOR, PAL_DARK_STEEL,
						[], M_STONE, 0.22, 0.22, false, M_STONE, 0.035)
			_:
				kit_shop_pane(centre, sill, head, float(row["half"]), PAL_DARK_STEEL,
						Color("#62615a"), Color(0.16, 0.11, 0.065))
		kit_face(0.0)
		if kind == "door":
			kit_proud_block(span.y - 0.22, span.y - 0.17, 0.15, sill + 0.90, sill + 1.11, PAL_ALUMINIUM)
		if kind in ["door", "shop"]:
			var depth := 0.80 if use == "dark" else 0.45
			_obz_landing(span.x, span.y, depth, threshold)
			if use == "dark":
				_obz_entry_rail(span.x + 0.09, depth, threshold)
		_obz_slab_record(width, span, kind, samples, sill, head, head - 0.11, first)


## A short rail on the downhill cheek of the eastern entrance step.
func _obz_entry_rail(u: float, depth: float, step: float) -> void:
	var heel := _w(u, 0.14)
	var nose := _w(u, depth - 0.08)
	var a := Vector3(heel.x, step + 0.88, heel.y)
	var b := Vector3(nose.x, step + 0.81, nose.y)
	var side := Vector3(_a.x, 0.0, _a.y)
	kit_stay(a, b, side, 0.05, PAL_ALUMINIUM)
	_beam(a, a - Vector3.UP * 0.88, 0.048, PAL_DARK_STEEL)
	_beam(b, b - Vector3.UP * 0.81, 0.048, PAL_DARK_STEEL)


## The fascia on the balcony side stands beyond the balcony edge, so the deck
## cannot hide the name from the road. The white valance runs below the fascia.
func _obz_cafe_canopy(y: float) -> void:
	var street_dir := (OBZ_SLAB_CORNER - OBZ_SLAB_EAST).normalized()
	var side_dir := (OBZ_SLAB_WEST - OBZ_CAFE_CORNER).normalized()
	var inner := PackedVector2Array([OBZ_SLAB_CORNER - street_dir * 5.55, OBZ_SLAB_CORNER,
			OBZ_CAFE_NOTCH, OBZ_CAFE_CORNER, OBZ_CAFE_CORNER + side_dir * 5.02])
	var outer := PackedVector2Array()
	var depths := [0.90, 0.90, 1.27, 1.27]
	for i in inner.size():
		var in_dir := street_dir if i == 0 else (inner[i] - inner[i - 1]).normalized()
		var out_dir := side_dir if i == inner.size() - 1 else (inner[i + 1] - inner[i]).normalized()
		var a := inner[i] + Vector2(-in_dir.y, in_dir.x) * float(depths[maxi(0, i - 1)])
		var b := inner[i] + Vector2(-out_dir.y, out_dir.x) * float(depths[mini(i, depths.size() - 1)])
		var corner: Variant = Geometry2D.line_intersects_line(a, in_dir, b, out_dir)
		outer.append(b if corner == null else corner)
	var ring := inner.duplicate()
	var reversed := outer.duplicate()
	reversed.reverse()
	ring.append_array(reversed)
	ring = kit_ccw(ring)
	_prism(ring, y, y + 0.14, PAL_IRON, PAL_DARK_STEEL)
	_soffit(ring, y, PAL_DARK_STEEL)
	for i in outer.size() - 1:
		var direction := (outer[i + 1] - outer[i]).normalized()
		var span := kit_front_out(outer[i], outer[i + 1], Vector2(-direction.y, direction.x))
		kit_face(0.04)
		kit_wall(0.03, span - 0.03, y - 0.15, y + 0.40, PAL_IRON, 0.065)
		kit_face(0.075)
		kit_wall(0.03, span - 0.03, y - 0.28, y - 0.15, PAL_WHITE_STONE, 0.04)
		if i == 0 or i == outer.size() - 2:
			kit_face(0.04)
			kit_letters("PROCES KAWOWY", span * 0.5, y - 0.055, 0.36, Color("#f6c763"), M_LAMP)
	kit_face(0.0)


const OBZ_TENEMENT_STONE := Color("#c6bda9")  ## Pale ashlar and render at Oboźna 11.
const OBZ_TENEMENT_TIMBER := Color("#7a3f22")  ## Varnished doors in the day survey.
const OBZ_TENEMENT_ROOM := Color(0.28, 0.15, 0.07)  ## Amber glass behind the shop joinery.
const OBZ_TENEMENT_PLINTH := Color("#b4a694")  ## Warmer stone at the pavement.
const OBZ_TENEMENT_RELIEF := 0.22


## The profiled shell owns the plan, including the rounded corner and the metal roof.
## Lower masonry is a second surface with reveals that stop against that closed shell.
func _build_obz_tenement(site: Dictionary) -> void:
	var part: Dictionary = site["parts"][0]
	var look: Dictionary = site["look"]
	_g = _ground_under(_pts(part["p"]))
	var ring := _mf_outline(part, look)
	var first := _g + float(look["ground"])
	var floor_h := float(look["floor"])
	var belt := first + floor_h
	var eave := _g + float(look["rest"][0][1])
	var iron: Color = look["accent"]
	var sash: Color = look["frame"]
	var trim := OBZ_TENEMENT_STONE.lightened(0.13)
	kit_ledge_ring(ring, belt - 0.24, 0.24, OBZ_TENEMENT_STONE.darkened(0.12), 0.32)
	kit_ledge_ring(ring, belt, 0.14, trim, 0.43)
	kit_cornice_ring(ring, eave - 0.28, trim, 0.28, 0.52)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		var mid := a.lerp(b, 0.5)
		var facade: Dictionary = {}
		for row: Dictionary in look["facades"]:
			var at: Array = row["at"]
			if mid.distance_to(Vector2(at[0], at[1])) < 0.10:
				facade = row
				break
		kit_night("flats_warm", eave - _g)
		kit_flat(3.15, true)
		if facade.is_empty():
			var corner: Array = look["corners"][0]
			if mid.distance_to(Vector2(corner[0], corner[1])) < float(corner[2]):
				_obz_tenement_masonry(width, first, belt, [])
			else:
				_obz_tenement_yard(width, first, floor_h)
			continue
		if facade["own_face"] == "obozna":
			_obz_tenement_roof_laps(ring, width, eave, look["roof"])
		var cuts := _obz_tenement_ground(facade, width, first, sash, iron)
		_obz_tenement_upper(facade, width, first, floor_h, sash, iron, cuts)
		_obz_tenement_masonry(width, first, belt, cuts)


## The metal roof's sheet laps end inside the coping and stop at the open court.
func _obz_tenement_roof_laps(ring: PackedVector2Array, width: float, eave: float, metal: Color) -> void:
	for deck: PackedVector2Array in Geometry2D.offset_polygon(ring, -0.49):
		for i in range(1, floori(width / 1.72)):
			var u := i * 1.72
			var seam := _rect(u, -16.0, 0.052, 16.0)
			for patch: PackedVector2Array in Geometry2D.intersect_polygons(deck, seam):
				_roof_flat(patch, eave + 0.036, metal.darkened(0.13 + 0.025 * (i % 3)))


## A warm raked plinth and staggered ashlar joints on the raised masonry face.
## The stone and its joints stop at the reveals, including the cellar grilles.
func _obz_tenement_masonry(width: float, first: float, belt: float, cuts: Array[Vector4]) -> void:
	var field := _obz_paving_edge(0.0, width, OBZ_TENEMENT_RELIEF, 0.0)
	field.append(Vector2(width, belt))
	field.append(Vector2(0.0, belt))
	var plinth := _obz_paving_edge(0.0, width, OBZ_TENEMENT_RELIEF, 0.0)
	var grade_count := plinth.size()
	for i in range(grade_count - 1, -1, -1):
		plinth.append(plinth[i] + Vector2(0.0, 0.50))
	var low := _g - 0.30
	_obz_finish_around(Vector4(0.0, width, low, belt - 0.25), field, OBZ_TENEMENT_RELIEF,
			OBZ_TENEMENT_STONE, cuts)
	_obz_finish_around(Vector4(0.0, width, low, first), plinth, OBZ_TENEMENT_RELIEF + 0.075,
			OBZ_TENEMENT_PLINTH, cuts)
	var seam := OBZ_TENEMENT_RELIEF + 0.036
	var row_bottom := first - 8 * 0.55
	var course := 0
	while row_bottom < belt - 0.25:
		var row_top := minf(row_bottom + 0.55, belt - 0.25)
		var joint := 1.88 if course % 2 else 0.94
		while joint + 0.022 < width:
			_obz_finish_around(Vector4(joint - 0.022, joint + 0.022, row_bottom + 0.025,
					row_top - 0.025), field, seam, OBZ_TENEMENT_STONE.darkened(0.15), cuts)
			joint += 1.88
		_obz_finish_around(Vector4(0.0, width, row_top - 0.025, row_top + 0.025),
				field, seam, OBZ_TENEMENT_STONE.darkened(0.17), cuts)
		row_bottom += 0.55
		course += 1


## Lay out the recorded thresholds before adding surrounds, aprons and signs. The three
## narrow Oboźna sashes share a level sill, and the shop doors share heads with their sidelights.
func _obz_tenement_ground(facade: Dictionary, width: float, first: float, sash: Color, iron: Color) -> Array[Vector4]:
	var cuts: Array[Vector4] = []
	var rows: Array = facade["openings"]
	var triple_sill := -INF
	var triple := Vector2(INF, -INF)
	for row: Dictionary in rows:
		if row["use"] == "triple":
			var span := _obz_opening_span(row, width)
			triple_sill = maxf(triple_sill, _obz_threshold(span) + float(row["sill"]))
			triple = Vector2(minf(triple.x, span.x), maxf(triple.y, span.y))
	for row: Dictionary in rows:
		var span := _obz_opening_span(row, width)
		var u := (span.x + span.y) * 0.5
		var half := (span.y - span.x) * 0.5
		var use: String = row["use"]
		var kind: String = row["kind"]
		var threshold := _obz_threshold(span)
		var sill := threshold + float(row.get("sill", 0.0))
		if use == "corner":
			sill += 0.042  # The corner door has its own low stone riser.
		if use == "triple":
			sill = triple_sill
		var head := sill + float(row["height"])
		if row.has("group"):
			var group := float(row["group"]) * width
			head = _obz_threshold(Vector2(group - 0.65, group + 0.65)) + float(row["height"])
		head = minf(head, first - (0.09 if use == "portal" else 0.17))
		var clear_head := head - 0.13
		var cut_low := sill
		var cut_high := head
		var cut_left := span.x
		var cut_right := span.y
		if use in ["triple", "casement", "basement"]:
			var wood := sash if use != "basement" else iron
			kit_casement(u, sill + 0.08, head - sill - 0.16, half - 0.07, wood,
					PAL_GLASS_DARK, Bars.GRID if use == "basement" else Bars.TEE, false, Color.TRANSPARENT, false)
			if use != "triple":
				kit_ledge(span.x - 0.07, span.y + 0.07, sill - 0.06, 0.065, OBZ_TENEMENT_STONE, 0.34)
		elif use == "portal":
			_obz_tenement_portal(u, sill, head, half, iron)
			clear_head = head - half - 0.08
			cut_low = sill - 0.06
			cut_high = head + 0.27
			cut_left -= 0.12
			cut_right += 0.12
		elif use == "carved":
			_obz_tenement_carved_entry(u, sill, head, half, iron)
			clear_head = head - 0.49
		else:
			kit_face(0.015)
			var room := OBZ_TENEMENT_ROOM if use != "sidelight" else OBZ_TENEMENT_ROOM.darkened(0.24)
			kit_shop_pane(u, sill, head, half, OBZ_TENEMENT_TIMBER, PAL_GLASS_DARK, room, use != "corner")
			kit_face(0.0)
			if use == "display":
				for offset: float in ([-half / 3.0, half / 3.0] if half > 1.0 else [0.0]):
					_kquad(u + offset - 0.038, u + offset + 0.038, sill + 0.08, head - 0.06, 0.182, OBZ_TENEMENT_TIMBER)
			elif kind == "door":
				var top := sill + 0.58
				_kquad(span.x + 0.07, span.y - 0.07, sill + 0.05, top, 0.185, OBZ_TENEMENT_TIMBER)
				_kquad(span.x + 0.15, span.y - 0.15, sill + 0.14, top - 0.09, 0.22, OBZ_TENEMENT_TIMBER.darkened(0.25))
				_kquad(u + 0.19, u + 0.25, sill + 0.96, sill + 1.10, 0.22, PAL_BRONZE)
			if use == "corner":
				kit_ledge(span.x - 0.05, span.y + 0.05, head, 0.10, OBZ_TENEMENT_STONE, 0.34)
				_kquad(span.x + 0.06, span.y - 0.06, head - 0.43, head - 0.07, 0.185, PAL_WHITE_STONE)
				kit_night_pane(u, head - 0.40, head - 0.10, half - 0.09, 0.22, Color(0.49, 0.46, 0.40), false)
		if kind == "door":
			_obz_tenement_tread(span, sill, 0.62 if use == "corner" else 0.43)
		if use != "portal" and use != "triple":
			kit_face(OBZ_TENEMENT_RELIEF + 0.005)
			kit_arch_jambs(u, half, sill, head, OBZ_TENEMENT_RELIEF - 0.023, OBZ_TENEMENT_STONE.darkened(0.19))
			kit_face(0.0)
		cuts.append(Vector4(cut_left, cut_right, cut_low, cut_high))
		_obz_record_opening(span, sill, head, clear_head, first, kind, false)
		if use == "corner":
			fp_openings[-1]["threshold"] = sill
		if row.has("sign"):
			_obz_tenement_sign(u, head + 0.21, Vector2(1.09, 0.15), row["sign"], false)
		if row.get("plate", false):
			_obz_tenement_sign(u + width * 0.055, head - 0.45, Vector2(0.16, 0.13), "11", false)
	if facade["own_face"] == "obozna":
		kit_ledge(triple.x - 0.10, triple.y + 0.10, triple_sill - 0.12, 0.12, sash, 0.34)
		_obz_tenement_apron(triple.x - 0.10, triple.y + 0.10, triple_sill - 0.12, sash)
		var last: Dictionary = rows.back()
		var previous: Dictionary = rows[rows.size() - 2]
		var sign_u := width * (float(last["at"]) + float(previous["at"])) * 0.5
		_obz_tenement_sign(sign_u, first - 0.30, Vector2(1.44, 0.25), "ANTYKI U CIOCI", true)
		for at: float in facade["downpipes"]:
			var u := width * at
			var p := _w(u, 0.35)
			var low := _obz_pavement(u) + 0.10
			var high := first + 3.75 - 0.24
			_beam(Vector3(p.x, low, p.y), Vector3(p.x, high, p.y), 0.105, PAL_DARK_STEEL)
			for y: float in [low + 0.45, high - 0.55]:
				_kbox(u - 0.077, u + 0.077, 0.20, 0.43, y - 0.04, y + 0.04, PAL_IRON)
	return cuts


## Solid stone treads meet both the wall and the low side of the slope.
func _obz_tenement_tread(span: Vector2, sill: float, depth: float) -> void:
	var low := minf(_obz_threshold(span, depth), _obz_threshold(span, 0.0))
	low = minf(low, minf(_obz_pavement(span.x), _obz_pavement(span.y))) - 0.10
	_kbox(span.x, span.y, 0.0, depth, low, sill, OBZ_TENEMENT_PLINTH.darkened(0.17))


## Painted off-white below the three narrow sashes, starting at the raked plinth.
func _obz_tenement_apron(left: float, right: float, top: float, paint: Color) -> void:
	var edge := _obz_paving_edge(left, right, OBZ_TENEMENT_RELIEF + 0.112, 0.50)
	kit_face(OBZ_TENEMENT_RELIEF + 0.112)
	for i in edge.size() - 1:
		var a := edge[i]
		var b := edge[i + 1]
		kit_wall_profile(a.x, b.x, Vector2(a.y, b.y), Vector2(top, top), paint)
	kit_face(0.0)


## The Oboźna entry retains twin leaves, a shallow fanlight and two fluted stone pilasters.
func _obz_tenement_carved_entry(u: float, sill: float, head: float, half: float, iron: Color) -> void:
	var spring := head - 0.43
	_kquad(u - half, u + half, sill, spring, 0.055, OBZ_TENEMENT_TIMBER)
	for side: float in [-1.0, 1.0]:
		var leaf := u + side * half * 0.5
		for y: float in [sill + 0.17, sill + 1.18]:
			kit_proud_block(leaf - 0.40, leaf + 0.40, 0.10, y, y + 0.77, OBZ_TENEMENT_TIMBER.darkened(0.28), 1)
			_kquad(leaf - 0.30, leaf + 0.30, y + 0.10, y + 0.64, 0.135, OBZ_TENEMENT_TIMBER.lightened(0.14))
		_kquad(u + side * 0.12 - 0.025, u + side * 0.12 + 0.025, sill + 0.93, sill + 1.10, 0.10, PAL_BRONZE)
	kit_segmental_panel(u, spring + 0.015, spring + 0.09, half - 0.16, 0.27, OBZ_TENEMENT_TIMBER,
			PAL_GLASS_STEEL, 4)
	kit_face(0.24)
	kit_fluted_lesenes([u - half - 0.21, u + half + 0.21], sill, head - 0.015, 0.38,
			OBZ_TENEMENT_STONE.lightened(0.12), 3, 0.09, OBZ_TENEMENT_STONE.darkened(0.21))
	kit_ledge(u - half - 0.38, u + half + 0.38, head + 0.025, 0.12, OBZ_TENEMENT_STONE, 0.20)
	kit_face(0.0)
	_kquad(u - 0.023, u + 0.023, sill, spring - 0.025, 0.09, iron)


## Karasia's arch has glazed double leaves, radiating ironwork and alternating rough keys.
func _obz_tenement_portal(u: float, sill: float, head: float, half: float, iron: Color) -> void:
	var spring := head - half
	var stone := OBZ_TENEMENT_STONE
	kit_arch_glass(u, sill, spring, half, 0.055, OBZ_TENEMENT_TIMBER)
	kit_arch_glass(u, sill + 0.87, spring, half - 0.14, 0.091, PAL_GLASS_DARK, M_PAVILION + 0.96875)
	kit_night_pane(u, sill + 0.89, spring, half - 0.18, 0.126, OBZ_TENEMENT_ROOM)
	kit_face(OBZ_TENEMENT_RELIEF)
	kit_arch_wall([u], u - half - 0.12, u + half + 0.12, spring, head + 0.27, half,
			0.175, stone, stone.darkened(0.24), 8)
	kit_face(0.0)
	kit_archivolt(u, sill, spring, half, 0.20, 0.34, stone.darkened(0.08), 8)
	kit_face(0.34)
	kit_arch_jambs(u, half, sill, spring, 0.29, stone.darkened(0.25))
	kit_face(0.0)
	for side: float in [-1.0, 1.0]:
		for i in 5:
			var y := lerpf(sill + 0.12, spring - 0.42, i / 4.0)
			var mid := u + side * (half + 0.15)
			var key := 0.105 if i % 2 else 0.22
			kit_proud_block(mid - key, mid + key, 0.40 + 0.036 * (i % 2),
					y, y + 0.29, stone.darkened(0.045 * (i % 3)), 1)
	for i in 9:
		var angle := PI * (i + 0.5) / 9.0
		var r := half + (0.31 if i % 2 == 0 else 0.22)
		var a := Vector2(u + cos(angle - 0.145) * half, spring + sin(angle - 0.145) * half)
		var b := Vector2(u + cos(angle + 0.145) * half, spring + sin(angle + 0.145) * half)
		var c := Vector2(u + cos(angle + 0.13) * r, spring + sin(angle + 0.13) * r)
		var d := Vector2(u + cos(angle - 0.13) * r, spring + sin(angle - 0.13) * r)
		_ktri(a.x, a.y, b.x, b.y, c.x, c.y, 0.40, stone.darkened(0.04 * (i % 3)))
		_ktri(a.x, a.y, c.x, c.y, d.x, d.y, 0.40, stone.lightened(0.045 * (i % 2)))
		if i in [1, 2, 4, 6, 7]:
			_kdiag(u, spring, u + cos(angle) * (half - 0.19), spring + sin(angle) * (half - 0.19), 0.026, 0.165, iron)
	_kquad(u - half + 0.08, u + half - 0.08, spring - 0.05, spring + 0.05, 0.165, OBZ_TENEMENT_TIMBER)
	for offset: float in [-half * 0.49, 0.0, half * 0.49]:
		_kquad(u + offset - 0.04, u + offset + 0.04, sill, spring - 0.05, 0.165, OBZ_TENEMENT_TIMBER)


## The profile kit has a circular oculus and rectangular fascias. These two surveyed
## elliptical details use the same shared wall surface and lettering as the kit.
func _obz_tenement_oval(u: float, y: float, size: Vector2, v: float, col: Color, mode := M_STONE) -> void:
	for i in 12:
		var a := Vector2.from_angle(TAU * i / 12.0) * size
		var b := Vector2.from_angle(TAU * (i + 1) / 12.0) * size
		_ktri(u, y, u + a.x, y + a.y, u + b.x, y + b.y, v, col, mode)


func _obz_tenement_sign(u: float, y: float, size: Vector2, words: String, oval: bool) -> void:
	var face := OBZ_TENEMENT_RELIEF + 0.12
	var blue := OBZ_ADDRESS_BLUE.darkened(0.39 if oval else 0.11)
	if oval:
		_obz_tenement_oval(u, y, size, face, blue)
	else:
		kit_proud_block(u - size.x, u + size.x, face, y - size.y, y + size.y, blue, 1)
	kit_face(face)
	var h := 0.13 if words == "11" else 0.17
	kit_letters(words, u, y - h * 0.5, h, PAL_WHITE_STONE, M_LAMP)
	kit_face(0.0)


## Nine Oboźna axes and seven on Karasia. The brackets support the deep second-floor
## slabs, with shorter balconies above and almost flat lesenes between the bays.
func _obz_tenement_upper(facade: Dictionary, width: float, first: float, floor_h: float,
		sash: Color, iron: Color, cuts: Array[Vector4]) -> void:
	var columns: Array[float] = []
	for at: float in facade["axes"]:
		columns.append(width * at)
	var stacks: Array = facade.get("balconies", [])
	var corner: bool = facade["own_face"] == "corner"
	var karasia: bool = facade["own_face"] == "karasia"
	var stone := OBZ_TENEMENT_STONE
	for level in 5:
		var storey := first + level * floor_h
		for k in columns.size():
			var u := columns[k]
			var half := 0.31 if corner else (0.54 if level == 4 else 0.62)
			var balcony := corner and level == 0
			if level in [1, 2, 3]:
				for stack: Array in stacks:
					balcony = balcony or (k >= int(stack[0]) and k <= int(stack[1]) if level == 1 else k == int(stack[2]))
			var sill := storey + (0.27 if balcony else 0.83)
			var height := (2.48 if balcony else 2.05) if level < 4 else 1.59
			if karasia and k == 0 and level == 0:
				var y := storey + 1.75
				cuts.append(Vector4(u - 1.02, u + 1.02, y - 0.78, y + 0.78))
				_obz_tenement_oval(u, y, Vector2(1.04, 0.80), 0.29, stone.lightened(0.11))
				_obz_tenement_oval(u, y, Vector2(0.81, 0.60), 0.33, PAL_GLASS_DARK, M_GLASS)
				_kquad(u - 0.025, u + 0.025, y - 0.58, y + 0.58, 0.37, sash)
				continue
			if level == 0:
				cuts.append(Vector4(u - half - 0.09, u + half + 0.09, sill - 0.10, sill + height + 0.11))
				kit_face(OBZ_TENEMENT_RELIEF)
				kit_arch_jambs(u, half + 0.09, sill - 0.10, sill + height + 0.11, 0.17, stone.darkened(0.18))
				kit_face(0.0)
			kit_casement(u, sill, height, half, sash, PAL_GLASS_DARK, Bars.TEE, level > 1 and not balcony)
			var end := minf(u + half + 0.14, width + 0.05)
			var start := maxf(u - half - 0.14, -0.05)
			if level <= 1 and not balcony:
				kit_ledge(start, end, sill - 0.14, 0.10, stone.lightened(0.09), 0.29 if level == 0 else 0.18)
			if level == 0 or level == 4:
				kit_ledge(start, end, sill + height + 0.075, 0.105, stone.darkened(0.10), 0.27 if level == 0 else 0.16)
			if level == 4:
				_kquad(start + 0.10, end - 0.10, sill - 0.56, sill - 0.25, 0.10, stone.darkened(0.08))
				_kquad(start + 0.17, end - 0.17, sill - 0.49, sill - 0.32, 0.135, stone.lightened(0.13))
		if level in [1, 2, 3]:
			for stack: Array in stacks:
				var centre := columns[int(stack[2])]
				var deep := level == 1
				var left := columns[int(stack[0])] - 1.01 if deep else centre - 0.96
				var right := columns[int(stack[1])] + 1.01 if deep else centre + 0.96
				var y := storey + 0.22
				var depth := 1.20 if deep else 0.83
				kit_face(-0.04)
				kit_balcony_run(left, right, y, Rail.PICKETS, iron, stone.darkened(0.09), depth)
				if deep:
					var brackets: Array[float] = [left + 0.33, right - 0.33]
					if right - left > 4.0:
						brackets.insert(1, (left + right) * 0.5)
					kit_corbel_run(brackets, y - 0.18, depth - 0.06, stone.darkened(0.15))
				kit_face(0.0)
	if corner:
		kit_face(-0.09)
		kit_curved_balcony_run(width * 0.5, first + 0.21, 0.72, 0.68, iron, stone.darkened(0.08))
		kit_face(0.0)
	else:
		var piers: Array[float] = []
		for k in range(1, columns.size()):
			piers.append((columns[k] + columns[k - 1]) * 0.5)
		kit_proud_lesenes(piers, first + floor_h + 0.19, first + 5.0 * floor_h - 0.42,
				0.25, 0.085, stone.lightened(0.09))


## Court and side openings have the same floor lines and simple sashes. Omit a ground
## sash wherever there is insufficient wall above the local pavement for its frame.
func _obz_tenement_yard(width: float, first: float, floor_h: float) -> void:
	if width < 2.1:
		return
	var bays := maxi(1, roundi(width / 3.3))
	for k in bays:
		var u := width * (k + 0.5) / bays
		var threshold := _obz_threshold(Vector2(u - 0.48, u + 0.48))
		for level in range(-1, 5):
			var y := first + level * floor_h + 0.80
			if y > threshold + 0.17:
				if width >= 12.0:
					kit_paired_panes([u], [y], 0.96, 1.42, PAL_GLASS_DARK)
				else:
					kit_panes([u], [y], 0.92, 1.42, PAL_GLASS_DARK)
