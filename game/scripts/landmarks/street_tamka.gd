extends "res://scripts/landmarks/shared.gd"
## Street-specific geometry on the shared Tamka shells.

const TamkaGround := preload("res://scripts/ground_kit.gd")
const TAMKA_37_STARTS := [0.0, 4.0, 7.9, 11.6]
const TAMKA_37_WINDOW_HEIGHTS := [2.2, 2.2, 1.9, 1.5]
const TAMKA_33_SIDE := Vector2(48.3, -302.5)
const TAMKA_33_WEST := Vector2(46.0, -313.7)
const TAMKA_33_BEND := Vector2(46.6, -316.3)
const TAMKA_33_EAST := Vector2(56.5, -321.6)
const TAMKA_33_TIP := Vector2(60.9, -318.1)


## Draw the different window heights and string courses on the three public faces.
func _tamka_37(site: Dictionary) -> void:
	var look: Dictionary = site["look"]
	var part: Dictionary = site["parts"][0]
	var ring := _mf_outline(part, look)
	var first := _g + float(look["ground"])
	var top := _g + float(part["eave"])
	var trim: Color = look["trim"]
	var frame: Color = look["frame"]
	kit_night("flats_warm", top - _g)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		for face: Dictionary in look["facades"]:
			if not face.has("window_axes"):
				continue
			var at := Vector2(face["at"][0], face["at"][1])
			if at.distance_to(Geometry2D.get_closest_point_to_segment(at, a, b)) > 0.2:
				continue
			kit_flat(6.0)
			var main: bool = face.has("oriel")
			var axes: Array = face["window_axes"]
			for floor_i in TAMKA_37_STARTS.size():
				var y := first + float(TAMKA_37_STARTS[floor_i])
				var pane_h: float = TAMKA_37_WINDOW_HEIGHTS[floor_i]
				for u: float in axes:
					kit_casement(u, y + 0.99, pane_h, 0.55, frame, PAL_GLASS_DARK, Bars.MULLION)
					if main and floor_i < 2:
						kit_ledge(u - 0.55, u + 0.55, y + 0.16, 0.7, trim, 0.09)
				for balcony: Array in face.get("balconies", []):
					if floor_i in balcony[1]:
						var u := float(balcony[0])
						var half := float(balcony[2]) * 0.5
						kit_balcony_run(u - half, u + half, y + 0.12, Rail.IRON, look["accent"], trim.darkened(0.17), 0.7)
			# Keep the eave over the wall and leave the two angled face returns clear.
			kit_ledge(0.015, width - 0.015, top - 0.34, 0.24, trim, 0.30)
			kit_ledge(0.015, width - 0.015, top - 0.47, 0.13, trim.darkened(0.09), 0.16)
			kit_ledge(0.015, width - 0.015, _g + 12.4, 0.19, trim, 0.18)
			kit_ledge(0.015, width - 0.015, _g + 12.32, 0.08, trim.darkened(0.09), 0.11)
			kit_ledge(0.015, width - 0.015, first - 0.16, 0.095, trim, 0.25)
			_tamka_37_granite(site["key"], width)
			for board: Array in face.get("boards", []):
				_tamka_board(board, _tamka_board_datum(site["key"], board, first))
			if main:
				_tamka_37_main(face, first, top, look)
				_tamka_37_joinery(site["key"])
			break


## Follow the pavement on the piers. The shared row already closes the wall under each display.
func _tamka_37_granite(key: String, width: float) -> void:
	var left := 0.0
	for opening: Dictionary in fp_openings:
		if opening["site"] != key or not (opening["face"] as PackedVector2Array)[0].is_equal_approx(_o):
			continue
		var span: Vector2 = opening["u"]
		_tamka_37_plinth_strip(left, span.x)
		left = span.y
	_tamka_37_plinth_strip(left, width)


func _tamka_37_plinth_strip(left: float, right: float) -> void:
	if right - left < 0.1:
		return
	var a := _w(left, 0.061)
	var b := _w(right, 0.061)
	var a_sample := _w(left, 0.5)
	var b_sample := _w(right, 0.5)
	var low := _g - 0.39
	var top_a := float(map.terrain_height(a_sample.x, a_sample.y)) + 0.9
	var top_b := float(map.terrain_height(b_sample.x, b_sample.y)) + 0.9
	_quad(Vector3(a.x, low, a.y), Vector3(b.x, low, b.y), Vector3(b.x, top_b, b.y), Vector3(a.x, top_a, a.y),
			Vector3(_b.x, 0.0, _b.y), Color("#9a968e"))


## The first floor's corbel and three-sided oriel carry the second-floor terrace.
func _tamka_37_main(face: Dictionary, first: float, top: float, look: Dictionary) -> void:
	var origin := _o
	var end := _w(_front_w, 0.0)
	var frame: Color = look["frame"]
	var wall: Color = look["wall"]
	var trim: Color = look["trim"]
	var iron: Color = look["accent"]
	var axis := float(face["oriel"])
	var terrace := first + 4.0
	var oriel := PackedVector2Array([_w(axis - 2.2, -0.04), _w(axis - 1.1, 1.1),
			_w(axis + 1.1, 1.1), _w(axis + 2.2, -0.04)])
	var corbel := PackedVector2Array([_w(axis - 1.63, -0.04), _w(axis - 1.02, 0.13),
			_w(axis + 1.02, 0.13), _w(axis + 1.63, -0.04)])
	for i in 3:
		_tamka_sloping_face(corbel[i], corbel[i + 1], oriel[i], oriel[i + 1], first - 0.46, first + 0.15, trim)
	_prism(kit_ccw(oriel), first + 0.15, terrace, wall, trim.darkened(0.16))
	for i in 3:
		var a := oriel[i]
		var b := oriel[i + 1]
		var width := kit_front_out(a, b, _out(oriel, a, b))
		kit_flat(6.0)
		kit_casement(width * 0.5, first + 0.99, 2.2, 0.55 if i == 1 else 0.35,
				frame, PAL_GLASS_DARK, Bars.MULLION if i == 1 else Bars.NONE)
		kit_railing(0.036, width - 0.036, terrace, terrace + 0.96, iron, 0.23, 0.06)
	kit_front(origin, end)
	kit_flat(6.0)
	for floor_i in range(1, 4):
		var y := first + float(TAMKA_37_STARTS[floor_i])
		kit_casement(axis, y + 0.14, float(TAMKA_37_WINDOW_HEIGHTS[floor_i]) + 0.63,
				0.55, frame, PAL_GLASS_DARK, Bars.MULLION, false)
	for u: float in face["pipes"]:
		var p := _w(u, 0.125)
		var foot := float(map.terrain_height(p.x, p.y))
		_lbox(u, 0.14, 0.105, 0.09, foot, top - 0.045, Color("#c4c5c3"))
	var axes: Array = face["window_axes"].duplicate()
	axes.append(axis)
	axes.sort()
	var shadow := wall.darkened(0.23)
	for i in range(1, axes.size()):
		var left := float(axes[i - 1]) + (2.25 if axes[i - 1] == axis else 0.69)
		var right := float(axes[i]) - (2.25 if axes[i] == axis else 0.69)
		for j in 3:
			var y := first + 3.06 + j * 0.15
			_kquad(left, right, y, y + 0.037, 0.031, shadow)


## The closed carriage gate has applied ironwork, and the bakery has a painted portal.
func _tamka_37_joinery(key: String) -> void:
	for opening: Dictionary in fp_openings:
		if opening["site"] != key or not (opening["face"] as PackedVector2Array)[0].is_equal_approx(_o):
			continue
		var span: Vector2 = opening["u"]
		if opening["kind"] == "gate":
			for bar in range(1, 8):
				var u := lerpf(span.x, span.y, bar / 8.0)
				_kquad(u - 0.032, u + 0.032, float(opening["sill"]) + 0.36,
						float(opening["clear_head"]) - 0.12, -0.14, Color("#535250"))
		elif is_equal_approx(span.x, 22.9):
			var low := float(opening["sill"])
			var high := float(opening["head"])
			var pink := Color("#d98aa8")
			_kquad(span.x - 0.12, span.x, low, high, 0.087, pink)
			_kquad(span.y, span.y + 0.12, low, high, 0.087, pink)
			_kquad(span.x - 0.12, span.y + 0.12, high, high + 0.043, 0.087, pink)


## Measured shop signs sit on the lintels, so their baseline follows the display on a slope.
func _tamka_board_datum(key: String, board: Array, first: float) -> float:
	if board.size() < 8:
		return first
	var head := -INF
	for opening: Dictionary in fp_openings:
		if opening["site"] == key and (opening["face"] as PackedVector2Array)[0].is_equal_approx(_o):
			var span: Vector2 = opening["u"]
			if span.x < float(board[1]) and span.y > float(board[0]):
				head = maxf(head, float(opening["head"]))
	return head if is_finite(head) else first


## Enamel or painted fascia with the kit's lit lettering, set 4 cm in front of the board.
func _tamka_board(board: Array, datum: float) -> void:
	var span := Vector2(board[0], board[1])
	var bottom := datum + float(board[2])
	var h := float(board[3])
	kit_face(0.09)
	_kbox(span.x, span.y, -0.02, 0.09, bottom, bottom + h, Color(board[4]))
	kit_letters(board[5], (span.x + span.y) * 0.5, bottom + (h - 0.36) * 0.5,
			0.36, Color(board[6]), M_LAMP)
	kit_face(0.0)


## A solid balcony wraps the three surveyed corner faces. Each mitre offsets the same chamfer.
func _tamka_33(site: Dictionary) -> void:
	var look: Dictionary = site["look"]
	var first := _g + float(look["ground"])
	var accent: Color = look["accent"]
	var frame: Color = look["frame"]
	var corner := PackedVector2Array([TAMKA_33_BEND.move_toward(TAMKA_33_EAST, 2.6),
			TAMKA_33_BEND, TAMKA_33_WEST, TAMKA_33_WEST.move_toward(TAMKA_33_SIDE, 2.6)])
	var front := _tamka_corner_offset(corner, 1.3)
	var inner := _tamka_corner_offset(corner, 1.16)
	var back := _tamka_corner_offset(corner, -0.05)
	var arc := _tamka_east_arc(2.62)
	var arc_inside := _tamka_east_arc(2.48)
	kit_night("flats_warm", 20.2)
	for level in 4:
		var y := first + level * float(look["floor"])
		var deck := y + 0.055
		_tamka_33_deck_and_parapet(front, inner, back, deck, accent)
		_tamka_33_deck_and_parapet(arc, arc_inside, PackedVector2Array([arc[0], arc[-1]]), deck, accent)
		for edge in [Vector2i(0, 1), Vector2i(2, 3)]:
			var a := corner[edge.x]
			var b := corner[edge.y]
			var width := kit_front(a, b)
			kit_flat(6.0)
			kit_casement(width * 0.5, y + 0.07, 2.35, 0.53, frame, PAL_GLASS_DARK, Bars.MULLION, false)
		# The upper floor's window is on the mapped wing behind each balcony.
		var width := kit_front(Vector2(59.5, -321.0), TAMKA_33_TIP)
		kit_flat(6.0)
		kit_casement(width * 0.49, y + 0.07, 2.35, 0.60, frame, PAL_GLASS_DARK, Bars.MULLION, false)
		kit_front(TAMKA_33_EAST, TAMKA_33_BEND)
		kit_flat(6.0)
		var main: Dictionary = look["facades"][0]
		kit_casement(float(main["narrow_axis"]), y + 0.88, 1.5, 0.375, frame, PAL_GLASS_DARK, Bars.NONE, false)
	_tamka_33_drum(site, first - 0.195, _tamka_east_arc(2.02))
	_tamka_33_fittings(site, first)


## Positive offsets run outside the house. The two middle points are the mitres of the chamfer.
func _tamka_corner_offset(line: PackedVector2Array, distance: float) -> PackedVector2Array:
	var result := PackedVector2Array()
	var previous := (line[1] - line[0]).normalized()
	result.append(line[0] + previous.orthogonal() * -distance)
	for i in range(1, line.size() - 1):
		var next := (line[i + 1] - line[i]).normalized()
		var a := line[i] + previous.orthogonal() * -distance
		var b := line[i] + next.orthogonal() * -distance
		var intersection: Vector2 = Geometry2D.line_intersects_line(a, previous, b, next)
		result.append(intersection)
		previous = next
	result.append(line[-1] + previous.orthogonal() * -distance)
	return result


## A clipped circle of radius 2.5 m. The shoulders return into the surveyed wing outline.
func _tamka_east_arc(apex: float) -> PackedVector2Array:
	var direction := (TAMKA_33_TIP - TAMKA_33_EAST).normalized()
	var out := direction.orthogonal()
	var mid := (TAMKA_33_TIP + TAMKA_33_EAST) * 0.5 + out * (apex - 2.5)
	var arc := PackedVector2Array([TAMKA_33_EAST - out * 0.06])
	for angle: float in [-1.18, -0.78, -0.43, 0.43, 0.78, 1.18]:
		arc.append(mid + 2.5 * (direction * sin(angle) + out * cos(angle)))
	arc.append(TAMKA_33_TIP - out * 0.06)
	return arc


## The concrete deck and its thick coping follow the same polygon. The wing already provides
## closure at the back, so its return runs only along the outside of the deck.
func _tamka_33_deck_and_parapet(outer: PackedVector2Array, inner: PackedVector2Array, back: PackedVector2Array,
		y: float, col: Color) -> void:
	var ring := outer.duplicate()
	for i in range(back.size() - 1, -1, -1):
		if back[i] != outer[0] and back[i] != outer[-1]:
			ring.append(back[i])
	var slab := col.darkened(0.17)
	_cap(kit_ccw(ring), y, slab)
	_soffit(kit_ccw(ring), y - 0.25, slab.darkened(0.17))
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		_wall(a, b, y - 0.25, y, _out(ring, a, b), slab)
	for i in outer.size() - 1:
		var a := outer[i]
		var b := outer[i + 1]
		var c := inner[i]
		var d := inner[i + 1]
		var out := _out(ring, a, b)
		_wall(a, b, y, y + 1.0, out, col)
		_wall(c, d, y, y + 1.0, -out, col.darkened(0.11))
		_cap(kit_ccw(PackedVector2Array([a, b, d, c])), y + 1.0, col.lightened(0.10))
	for i in [0, outer.size() - 1]:
		var a := outer[i]
		var b := inner[i]
		if a.distance_to(b) > 0.01:
			_wall(a, b, y, y + 1.0, _out(ring, a, b), col)


## Close the rounded ground-floor skin and fit its one opening with the shared measured row.
func _tamka_33_drum(site: Dictionary, top: float, ring: PackedVector2Array) -> void:
	var wall: Color = site["look"]["wall"]
	for i in ring.size() - 1:
		var a := ring[i]
		var b := ring[i + 1]
		var out := _out(ring, a, b)
		if i != 3:
			_wall(a, b, _g - 0.4, top, out, wall)
			continue
		var width := kit_front_out(a, b, out)
		var span := Vector2(width * 0.5 - 0.9, width * 0.5 + 0.9)
		var samples: Array[float] = []
		for u: float in [span.x, width * 0.5, span.y]:
			var p := _w(u, 0.5)
			samples.append(map.terrain_height(p.x, p.y))
		var levels: Array[float] = [samples.max()]
		var spec := {"kit": "interwar", "stone": wall, "plinth": wall, "seed": 11,
				"units": [{"at": width * 0.5, "w": 1.8, "k": "window", "paint": site["look"]["frame"], "transom": false}]}
		for record: Dictionary in TamkaGround.on(self).kit_ground_row(0.0, width, _g - 0.4, top, levels, spec):
			record.merge({"site": site["key"], "face": PackedVector2Array([_o, _w(width, 0.0)]),
					"first": top, "samples": samples, "auto": true})
			fp_openings.append(record)


## Fit the service boxes to the local pavement and carry the cafe fascia across the chamfer.
func _tamka_33_fittings(site: Dictionary, first: float) -> void:
	var look: Dictionary = site["look"]
	kit_front(TAMKA_33_EAST, TAMKA_33_BEND)
	var p := _w(1.5, 0.5)
	var foot := float(map.terrain_height(p.x, p.y))
	_kbox(1.11, 1.66, -0.03, 0.21, foot, foot + 0.92, Color("#e8e8e1"))
	_kbox(1.58, 2.31, -0.03, 0.30, foot + 2.83, foot + 3.25, Color("#e1e0d8"))
	for row in 3:
		var y := foot + 2.9 + row * 0.085
		_kquad(1.65, 2.24, y, y + 0.045, 0.327, Color("#707477"))
	_lbox(0.2, 0.1, 0.10, 0.06, foot, _g + 20.15, Color("#b1b0a5"))
	_tamka_board([2.48, 3.30, 1.94, 0.49, "#153d78", "33", "#f5f0e3"], foot)
	# The cafe glazing is recessed behind its additional slim steel mullions.
	for opening: Dictionary in fp_openings:
		if opening["site"] != site["key"] or opening["kind"] != "shop":
			continue
		var span: Vector2 = opening["u"]
		if span.y - span.x < 2.3:
			continue
		var edge: PackedVector2Array = opening["face"]
		kit_front(edge[0], edge[1])
		var bays := maxi(2, roundi((span.y - span.x) / 1.2))
		for bay in range(1, bays):
			var u := lerpf(span.x, span.y, float(bay) / bays)
			_kquad(u - 0.035, u + 0.035, opening["sill"], opening["head"], -0.21, Color("#34373a"))
	for face: Dictionary in look["facades"]:
		if face.has("boards"):
			var ends: Array = face["sign_face"]
			kit_front(Vector2(ends[0], ends[1]), Vector2(ends[2], ends[3]))
			for board: Array in face["boards"]:
				_tamka_board(board, first)


## One tapering side of the stone corbel.
func _tamka_sloping_face(a: Vector2, b: Vector2, c: Vector2, d: Vector2, low: float, high: float, col: Color) -> void:
	var foot_a := Vector3(a.x, low, a.y)
	var foot_b := Vector3(b.x, low, b.y)
	var head_a := Vector3(c.x, high, c.y)
	var head_b := Vector3(d.x, high, d.y)
	var normal := (foot_b - foot_a).cross(head_a - foot_a).normalized()
	_quad(foot_a, foot_b, head_b, head_a, normal, col)
