extends RefCounted
## The street lens's four service vehicles, in the order used by Models.police_mesh.

const Models := preload("res://scripts/models.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")

const UNIT := Rect2(0, 0, 1, 1)
const PAINT := [Color.WHITE, Vector2(Models.PAINT, -16)]
const TRIM := [Models.TRIM, Vector2(Models.FIXED, 0)]
const DARK := [Models.GRILLE, Vector2(Models.FIXED, 0)]
const WELL := [Models.WELL, Vector2(Models.FIXED, 0)]
const TYRE := [Models.TYRE, Vector2(Models.FIXED, 0)]
const HUB := [Models.HUB, Vector2(Models.FIXED, 0)]
const GLASS := [Color("#24313e"), Vector2(Models.FIXED, 0)]
const SKY := Color("#596e81")
const BLUE := [Color("#214fa6"), Vector2(Models.FIXED, 0)]
const GUARD_BAND := [Color("#752934"), Vector2(Models.FIXED, 0)]
const MEDIC_BAND := [Models.AMBULANCE_RED, Vector2(Models.FIXED, 0)]
const WHITE := [Models.POLICE_WHITE, Vector2(Models.FIXED, 0)]
const REFLECTOR := [Color("#8e2430"), Vector2(Models.FIXED, 0)]
const PLATE := [Models.PLATE, Vector2(Models.FIXED, 0)]
const PLATE_BLUE := [Models.L_BLUE, Vector2(Models.FIXED, 0)]
const HEAD := [Models.HEADLIGHT, Vector2(Models.HEAD_LAMP, Models.ROAD_LAMP_FACE)]
const TAIL := [Models.TAIL, Vector2(Models.TAIL_LAMP, Models.ROAD_LAMP_FACE)]
const BACKUP := [Color("#bbc4c7"), Vector2(Models.FIXED, 0)]
const CORNER := Vector2(0.10, 0.16)
const LIFT := 0.014
const BUS_DOOR := 0.54


## Only the buses change with the route schedule. Service liveries come from the instance paint.
static func shapes(_night: bool) -> Array[Models.Shape]:
	return [_service(0), _service(1), _service(2), _service(3)]


## Keep the axle and lamp levels close to the stock fleet and give the estate and vans distinct roofs.
static func _service(kind: int) -> Models.Shape:
	var s := Models.Shape.new()
	var guard := kind == 1
	var medic := kind == 2
	var van := kind >= 2
	if guard:
		s.xform = Transform3D(Basis.from_scale(Vector3.ONE * 0.88), Vector3.ZERO)
	var spec := Models.spec("panel van" if van else "estate")
	var w: float = spec["W"]
	var half := 2.60 if van else 2.35
	var belt := 1.12 if van else (0.96 if guard else 0.93)
	var sill := 0.31 if van else 0.23
	var axles := PackedFloat32Array([spec["axle_f"], spec["axle_r"]])
	var radius: float = spec["r"]
	var doors := Vector2(axles[0] + radius + 0.14, axles[1] - radius - 0.13)
	base(s, w, -half, half, sill, belt, axles, radius, 0.25 if van else 0.215, PAINT, doors)
	var band := GUARD_BAND if guard else (MEDIC_BAND if medic else BLUE)
	var caption := "" if guard else ("AMBULANS" if medic else "POLICJA")
	_service_lower(s, w, half, belt, sill, doors, van, kind, band, caption)
	if kind == 0:
		_patrol_bonnet(s, belt)
	var cowl := -1.72 if van else (-1.03 if guard else -1.10)
	var roof_front := -0.96 if van else (-0.38 if guard else -0.18)
	var roof_back := 2.43 if van else (1.69 if guard else 1.84)
	var tail_foot := 2.56 if van else 2.24
	var roof_y := (2.48 if medic else 2.42) if van else (1.54 if guard else 1.49)
	_service_cabin(s, w, belt, cowl, roof_front, roof_back, tail_foot, roof_y, kind, band, caption)
	mirrors(s, w - 0.035, belt + (0.30 if van else 0.08), cowl + 0.12, 0.16 if van else 0.11)
	var bar_z := -0.72 if van else -0.06
	var left := Models.BEACON_AMBER if guard else Models.BEACON_BLUE
	var right := left if guard or medic else Models.BEACON_RED
	beacons(s, Vector3(0, roof_y, bar_z), left, right, guard)
	s.xform = Transform3D.IDENTITY
	return s


## Keep the patrol estate's bonnet marking, facing the driver looking back at it.
static func _patrol_bonnet(s: Models.Shape, y: float) -> void:
	y += LIFT
	var bonnet := [Vector3(0.58, y, -2.03), Vector3(-0.58, y, -2.03),
			Vector3(-0.58, y, -1.44), Vector3(0.58, y, -1.44), Vector3.UP]
	patch(s, bonnet, UNIT, BLUE)
	word(s, bonnet, "POLICJA", 0.84, 0.60, WHITE)


## Door skins and livery follow the wheel openings, leaving a continuous painted shoulder.
static func _service_lower(s: Models.Shape, w: float, half: float, belt: float, sill: float,
		doors: Vector2, van: bool, kind: int, band: Array, caption: String) -> void:
	var guard := kind == 1
	var medic := kind == 2
	var band_y := 0.69 if van else 0.56
	var band_h := 0.23 if guard else (0.28 if van else 0.26)
	for side: float in [-1.0, 1.0]:
		var flank := side_face(w * side, doors.x, doors.y, sill, belt, side)
		var door := recess(s, flank, Rect2(0.014, 0.11, 0.972, 0.85), PAINT, 0.033, 0.012)
		patch(s, door, UNIT, PAINT)
		var x := (w - 0.033 + LIFT) * side
		var stripe := side_face(x, doors.x + 0.048, doors.y - 0.048, band_y, band_y + band_h, side)
		patch(s, stripe, UNIT, band)
		if not caption.is_empty():
			word(s, stripe, caption, 0.82, 0.73, WHITE)
		if kind == 0 or kind == 3:
			for i in 5:
				var z := lerpf(doors.x, doors.y, (i + 0.45) / 5.0)
				s.side_rect(x, side, band_y - 0.057, band_y - 0.012, z, z + 0.13, WHITE)
		var handle_z := lerpf(doors.x, doors.y, 0.68)
		s.side_rect(x, side, band_y - 0.105, band_y - 0.080, handle_z, handle_z + 0.13, TRIM)

	var face_w := w - CORNER.x
	var front := end_face(-half, face_w, sill + 0.20, belt, -1.0)
	var grille := recess(s, front, Rect2(0.24, 0.18, 0.52, 0.55), PAINT, 0.033, 0.022)
	patch(s, grille, UNIT, DARK)
	patch(s, grille, Rect2(0.08, 0.36, 0.84, 0.16), TRIM, LIFT)
	var back := end_face(half, face_w, sill + 0.20, belt, 1.0)
	patch(s, back, UNIT, PAINT)
	var front_cluster := Vector2(0.71, 0.23) if van else Vector2(0.54, 0.18)
	var rear_cluster := Vector2(0.65, 0.39) if van else Vector2(0.51, 0.27)
	clusters(s, w, -half, front_cluster, 0.28 if van else 0.25, true, CORNER)
	clusters(s, w, half, rear_cluster, 0.22 if van else 0.25, false, CORNER)
	if not guard:
		var right := Models.BEACON_BLUE if medic else Models.BEACON_RED
		aux_lights(s, -half - LIFT, 0.33, belt - 0.077, -1.0, 0.12, right)
		aux_lights(s, half + LIFT, 0.35, sill + 0.045, 1.0, 0.12, right)


## The estate's glass follows the pillars. The vans use upright split rear doors with a deep centre seam.
static func _service_cabin(s: Models.Shape, w: float, belt: float, cowl: float, roof_front: float,
		roof_back: float, foot: float, roof_y: float, kind: int, band: Array, caption: String) -> void:
	var van := kind >= 2
	var edge_y := roof_y - (0.085 if van else 0.062)
	var low_w := w - 0.036
	var top_w := low_w - (0.042 if van else 0.105)
	var points := PackedVector2Array([Vector2(cowl, belt), Vector2(roof_front, edge_y),
			Vector2(roof_back, edge_y), Vector2(foot, belt)])
	var widths := PackedFloat32Array([low_w, top_w, top_w, low_w])
	var screen := recess(s, s.edge_face(points, widths, 0), Rect2(0.055, 0.10, 0.89, 0.81), PAINT, 0.027, 0.016)
	glaze(s, screen, GLASS, SKY)

	for side: float in [-1.0, 1.0]:
		var flank := s.side_face(points, widths, side)
		var opening := Rect2(0.052, 0.13, 0.89, 0.78) if not van else Rect2(0.037, 0.15, 0.93, 0.73)
		var inset := recess(s, flank, opening, PAINT, 0.029, 0.018)
		if van:
			glaze(s, subface(inset, Rect2(0, 0, 0.235, 1)), GLASS, SKY)
			patch(s, inset, Rect2(0.235, 0, 0.765, 1), PAINT, LIFT)
			if kind == 3:
				_mesh_window(s, subface(inset, Rect2(0.296, 0.18, 0.49, 0.70), LIFT * 2.0))
			else:
				var side_glass := subface(inset, Rect2(0.42, 0.36, 0.36, 0.51), LIFT * 2.0)
				glaze(s, side_glass, GLASS, SKY)
				patch(s, inset, Rect2(0.26, 0.04, 0.72, 0.11), band, LIFT * 2.0)
		else:
			glaze(s, subface(inset, Rect2(0, 0, 0.365, 1)), GLASS, SKY)
			glaze(s, subface(inset, Rect2(0.395, 0, 0.36, 1)), GLASS, SKY)
			glaze(s, subface(inset, Rect2(0.783, 0, 0.217, 1)), GLASS, SKY)
			for pillar: Rect2 in [Rect2(0.365, 0, 0.030, 1), Rect2(0.755, 0, 0.028, 1)]:
				patch(s, inset, pillar, TRIM)

	var rear := [Vector3(-low_w, belt, foot), Vector3(low_w, belt, foot),
			Vector3(top_w, edge_y, roof_back), Vector3(-top_w, edge_y, roof_back), Vector3.BACK]
	if van:
		var inset := recess(s, rear, Rect2(0.055, 0.035, 0.89, 0.925), PAINT, 0.028, 0.016)
		patch(s, inset, Rect2(0.483, 0, 0.034, 1), DARK)
		for door: Rect2 in [Rect2(0, 0, 0.483, 1), Rect2(0.517, 0, 0.483, 1)]:
			var panel := subface(inset, door)
			var pane := recess(s, panel, Rect2(0.09, 0.42, 0.82, 0.49), PAINT, 0.024, 0.012)
			if kind == 3:
				_mesh_window(s, pane)
			else:
				glaze(s, pane, GLASS, SKY)
		var stripe := subface(inset, Rect2(0.025, 0.103, 0.95, 0.19), LIFT)
		patch(s, stripe, Rect2(0, 0, 0.483, 1), band)
		patch(s, stripe, Rect2(0.517, 0, 0.483, 1), band)
		word(s, subface(stripe, Rect2(0.02, 0, 0.92, 1)), caption, 0.76, 0.72, WHITE)
		patch(s, inset, Rect2(0.56, 0.33, 0.14, 0.027), TRIM, LIFT)
	else:
		var window := recess(s, subface(rear, Rect2(0, 0.35, 1, 0.65)),
				Rect2(0.075, 0, 0.85, 0.9), PAINT, 0.027, 0.016)
		glaze(s, window, GLASS, SKY)
		var hatch := recess(s, subface(rear, Rect2(0, 0, 1, 0.35)),
				Rect2(0.08, 0.10, 0.84, 0.76), PAINT, 0.023, 0.012)
		patch(s, hatch, UNIT, band)
		if not caption.is_empty():
			word(s, hatch, caption, 0.79, 0.70, WHITE)
		patch(s, window, Rect2(0.38, 0.82, 0.24, 0.10), TAIL, LIFT)
	roof(s, top_w, roof_front, roof_back, edge_y, roof_y, 0.055, PAINT)


## Wide setbacks and two grille ribs give a covered patrol window its own reading at road distance.
static func _mesh_window(s: Models.Shape, pane: Array) -> void:
	patch(s, pane, UNIT, DARK)
	for y: float in [0.28, 0.62]:
		patch(s, pane, Rect2(0, y, 1, 0.065), TRIM, LIFT)
	for x: float in [0.22, 0.48, 0.74]:
		for span: Vector2 in [Vector2(0.0, 0.28), Vector2(0.345, 0.62), Vector2(0.685, 1.0)]:
			patch(s, pane, Rect2(x, span.x, 0.035, span.y - span.x), TRIM, LIFT)


## Shared coachwork for the two street families. A face is the same four corners and outward
## direction as Shape.edge_face; subfaces retain that direction through a recess.
static func end_face(z: float, w: float, low: float, high: float, end: float) -> Array:
	return [Vector3(-w, low, z), Vector3(w, low, z), Vector3(w, high, z), Vector3(-w, high, z), Vector3(0, 0, end)]


static func side_face(x: float, from: float, to: float, low: float, high: float, side: float) -> Array:
	return [Vector3(x, low, from), Vector3(x, low, to), Vector3(x, high, to), Vector3(x, high, from), Vector3(side, 0, 0)]


static func subface(face: Array, r: Rect2, lift := 0.0) -> Array:
	return [Models.Shape.face_point(face, r.position, lift),
		Models.Shape.face_point(face, Vector2(r.end.x, r.position.y), lift),
		Models.Shape.face_point(face, r.end, lift),
		Models.Shape.face_point(face, Vector2(r.position.x, r.end.y), lift), face[4]]


static func patch(s: Models.Shape, face: Array, r: Rect2, finish: Array, lift := 0.0) -> void:
	s.pane(face, r.position.x, r.end.x, r.position.y, r.end.y, finish, lift)


## Cut the opening out of the face and return the inset backing plane for glazing, signage or a plate.
static func recess(s: Models.Shape, face: Array, opening: Rect2, frame: Array, depth: float, bevel: float) -> Array:
	for r: Rect2 in [Rect2(0, 0, 1, opening.position.y), Rect2(0, opening.end.y, 1, 1.0 - opening.end.y),
			Rect2(0, opening.position.y, opening.position.x, opening.size.y),
			Rect2(opening.end.x, opening.position.y, 1.0 - opening.end.x, opening.size.y)]:
		if r.has_area():
			patch(s, face, r, frame)
	var mouth := subface(face, opening)
	var border := Vector2(bevel / mouth[0].distance_to(mouth[1]), bevel / mouth[0].distance_to(mouth[3]))
	var inset := subface(mouth, Rect2(border, Vector2.ONE - border * 2.0), -depth)
	for i in 4:
		var j := (i + 1) % 4
		s.quad(mouth[i], mouth[j], inset[j], inset[i], frame, face[4])
	return inset


## Tint only the upper vertices of the last band so the sky fades into the dark pane.
static func glaze(s: Models.Shape, face: Array, finish: Array, sky: Color) -> void:
	const SKY_START := 0.73
	patch(s, face, Rect2(0, 0, 1, SKY_START), finish)
	var upper := subface(face, Rect2(0, SKY_START, 1, 1.0 - SKY_START))
	var first := s.pos.size()
	patch(s, upper, UNIT, finish)
	var top_left := s.xform * (upper[3] as Vector3)
	var top_right := s.xform * (upper[2] as Vector3)
	for i in range(first, s.pos.size()):
		if s.pos[i].is_equal_approx(top_left) or s.pos[i].is_equal_approx(top_right):
			s.col[i] = sky


## The polygonal wheel opening is part of the side skin. The returns and backing hide the inner bay.
static func base(s: Models.Shape, w: float, z0: float, z1: float, sill: float, belt: float,
		axles: PackedFloat32Array, radius: float, tyre_width: float, finish: Array, doors := Vector2.ZERO, bus_doors := PackedFloat32Array()) -> void:
	var bumper := TRIM if bus_doors.is_empty() else finish
	var start := z0 + CORNER.y
	var stop := z1 - CORNER.y
	for side: float in [-1.0, 1.0]:
		var opening := PackedVector2Array([Vector2(start, sill)])
		for axle in axles.size():
			var z := axles[axle]
			var yc := radius * cos(PI / 8.0)
			var arch_radius := radius + 0.068
			var angle := asin((sill - yc) / arch_radius)
			var arc: Array[Vector3] = []
			for step in 7:
				var a := lerpf(PI - angle, angle, step / 6.0)
				var y := sill if step == 0 or step == 6 else yc + arch_radius * sin(a)
				arc.append(Vector3(side * w, y, z + arch_radius * cos(a)))
				opening.append(Vector2(arc[-1].z, y))
			var inset := Vector3(-side * (tyre_width + 0.035), 0, 0)
			for i in arc.size() - 1:
				var a := arc[i]
				var b := arc[i + 1]
				var inside := Vector3(0, yc - (a.y + b.y) * 0.5, z - (a.z + b.z) * 0.5)
				s.quad(a, a + inset, b + inset, b, WELL, inside)
			s.side_rect(side * w + inset.x, side, sill, belt, arc[0].z, arc[-1].z, WELL)
			s.wheel(Vector3(side * (w - 0.021 - tyre_width * 0.5), yc, z), radius, tyre_width,
					8, side, TYRE, HUB, 0, false, 0.54, LIFT)
			if axle == 0 and doors != Vector2.ZERO:
				_skin(s, opening, doors.x, side * w, sill, belt, finish)
				opening = PackedVector2Array([Vector2(doors.y, sill)])
		if side > 0 and not bus_doors.is_empty():
			var bay := PackedVector2Array([opening[0]])
			var first := 1
			for door in bus_doors:
				while first < opening.size() and opening[first].x < door - BUS_DOOR:
					bay.append(opening[first])
					first += 1
				_skin(s, bay, door - BUS_DOOR, w, sill, belt, finish)
				bay = PackedVector2Array([Vector2(door + BUS_DOOR, sill)])
			bay.append_array(opening.slice(first))
			_skin(s, bay, stop, w, sill, belt, finish)
		else:
			_skin(s, opening, stop, side * w, sill, belt, finish)
		for end: float in [-1.0, 1.0]:
			var z := z0 if end < 0.0 else z1
			var a := Vector3(side * (w - CORNER.x), sill, z)
			var b := Vector3(side * w, sill, z - end * CORNER.y)
			var cap := sill + 0.20
			var out := Vector3(side, 0, end)
			s.quad(a, b, b + Vector3.UP * 0.20, a + Vector3.UP * 0.20, bumper, out)
			s.quad(Vector3(a.x, cap, a.z), Vector3(b.x, cap, b.z),
					Vector3(b.x, belt, b.z), Vector3(a.x, belt, a.z), finish, out)
			if bus_doors.is_empty():
				s.tri(Vector3(a.x, belt, a.z), Vector3(b.x, belt, b.z), Vector3(0, belt, z), finish, Vector3.UP)
	for end: float in [-1.0, 1.0]:
		var z := z0 if end < 0.0 else z1
		plate_bumper(s, end_face(z, w - CORNER.x, sill, sill + 0.20, end), end, bumper)
		if not bus_doors.is_empty():
			patch(s, end_face(z, w - CORNER.x, sill + 0.20, belt, end), UNIT, finish)
	if bus_doors.is_empty():
		s.quad(Vector3(0, belt, z0), Vector3(w, belt, start), Vector3(w, belt, stop), Vector3(0, belt, z1), finish, Vector3.UP)
		s.quad(Vector3(0, belt, z1), Vector3(-w, belt, stop), Vector3(-w, belt, start), Vector3(0, belt, z0), finish, Vector3.UP)
	var floor := w - tyre_width - 0.035
	s.quad(Vector3(-floor, sill, start), Vector3(floor, sill, start),
			Vector3(floor, sill, stop), Vector3(-floor, sill, stop), TRIM, Vector3.DOWN)


## Continuously triangulate the sheet above the wheel cuts, leaving any door bay out of the skin.
static func _skin(s: Models.Shape, outline: PackedVector2Array, end: float, x: float, sill: float, belt: float, finish: Array) -> void:
	outline.append_array(PackedVector2Array([Vector2(end, sill), Vector2(end, belt), Vector2(outline[0].x, belt)]))
	var order := Geometry2D.triangulate_polygon(outline)
	for i in range(0, order.size(), 3):
		var a := outline[order[i]]
		var b := outline[order[i + 1]]
		var c := outline[order[i + 2]]
		s.tri(Vector3(x, a.y, a.x), Vector3(x, b.y, b.x), Vector3(x, c.y, c.x), finish, Vector3(signf(x), 0, 0))


## Split the EU stripe and plate edge-to-edge on a backing within the bumper.
static func plate_bumper(s: Models.Shape, face: Array, end: float, finish := TRIM) -> void:
	var width: float = face[0].distance_to(face[1])
	var half := 0.31 / width
	patch(s, face, Rect2(0, 0.94, 1, 0.06), DARK)
	var opening := Rect2(0.5 - half, 0.16, half * 2.0, 0.68)
	var well := recess(s, subface(face, Rect2(0, 0, 1, 0.94)), opening, finish, 0.044, 0.025)
	patch(s, well, UNIT, DARK)
	var split := 0.13 if end > 0.0 else 0.87
	patch(s, well, Rect2(0.04, 0.13, split - 0.04, 0.74), PLATE_BLUE if end > 0.0 else PLATE, LIFT if finish == TRIM else 0.024)
	patch(s, well, Rect2(split, 0.13, 0.96 - split, 0.74), PLATE if end > 0.0 else PLATE_BLUE, LIFT if finish == TRIM else 0.024)
	for u: float in [0.11, 0.89]:
		patch(s, face, Rect2(u - 0.095 / width, 0.30, 0.19 / width, 0.21),
				REFLECTOR if end > 0.0 else DARK, LIFT)


## Chamfer all four roof edges. The lip and the crown share vertices so the facet changes with the sun.
static func roof(s: Models.Shape, w: float, z0: float, z1: float, low: float, top: float,
		inset: float, finish: Array) -> void:
	var lip := [Vector3(-w, low, z0), Vector3(w, low, z0), Vector3(w, low, z1), Vector3(-w, low, z1)]
	var cap := [Vector3(-w + inset, top, z0 + inset), Vector3(w - inset, top, z0 + inset),
		Vector3(w - inset, top, z1 - inset), Vector3(-w + inset, top, z1 - inset)]
	var directions := [Vector3.FORWARD, Vector3.RIGHT, Vector3.BACK, Vector3.LEFT]
	for i in 4:
		var j := (i + 1) % 4
		s.quad(lip[i], lip[j], cap[j], cap[i], finish, directions[i] + Vector3.UP)
	s.quad(cap[0], cap[1], cap[2], cap[3], finish, Vector3.UP)


## A lens is one wraparound cluster, with the indicator inside the dark bezel and between clear/red cells.
static func clusters(s: Models.Shape, w: float, z: float, y: Vector2, breadth: float, front: bool, corner: Vector2) -> void:
	var end := -1.0 if front else 1.0
	var lens := HEAD if front else TAIL
	for side: float in [-1.0, 1.0]:
		var id := (1.0 if side < 0.0 else 2.0) + (0.0 if front else 2.0)
		var indicator := Models.fin(Models.HAZARD.darkened(0.22), Models.TRAFFIC_SIGNAL, id)
		_corner_patch(s, w, z, Vector2(y.x - 0.02, y.x + y.y + 0.02), breadth + 0.028, end, side, corner, LIFT, DARK)
		_corner_patch(s, w, z, Vector2(y.x, y.x + y.y * 0.49), breadth, end, side, corner, LIFT * 2.0, lens)
		var a := y.x + y.y * 0.49
		var b := y.x + y.y * 0.72
		_corner_patch(s, w, z, Vector2(a, b), breadth, end, side, corner, LIFT * 2.0, indicator)
		_corner_patch(s, w, z, Vector2(b, y.x + y.y), breadth, end, side, corner, LIFT * 2.0, HEAD if front else BACKUP)


## Three points follow the bumper's flat end and the swept corner on the very same height lines.
static func _corner_patch(s: Models.Shape, w: float, z: float, y: Vector2, breadth: float,
		end: float, side: float, corner: Vector2, lift: float, finish: Array) -> void:
	var inner := Vector3(side * (w - corner.x - breadth), y.x, z + end * lift)
	var heel := Vector3(side * (w - corner.x + lift * 0.45), y.x, inner.z)
	var tip := Vector3(side * (w - corner.x * 0.15 + lift), y.x, z - end * (corner.y * 0.85 - lift))
	var up := Vector3.UP * (y.y - y.x)
	s.quad(inner, heel, heel + up, inner + up, finish, Vector3(0, 0, end))
	s.quad(heel, tip, tip + up, heel + up, finish, Vector3(side, 0, end))


## Keep the same lens phases, including the high-intensity core. Only the unused colour alpha
## distinguishes opposite phases of the same colour because NearCars.align rounds UV.y to an integer.
static func blink(colour: Color, phase: float) -> Array:
	var marked := Color(colour, 254.0 / 255.0) if fposmod(phase, 1.0) > 0.25 else colour
	return Models.fin(marked, Models.BLINK, phase)


static func beacons(s: Models.Shape, at: Vector3, left: Color, right: Color, together := false) -> void:
	s.box(at + Vector3.UP * 0.025, Vector3(1.32, 0.074, 0.25), DARK)
	for side: float in [-1.0, 1.0]:
		var colour := left if side < 0.0 else right
		var phase := 0.0 if together or side < 0.0 else 0.5
		var centre := at + Vector3(side * 0.33, 0.099, 0)
		s.box(centre, Vector3(0.58, 0.086, 0.21), blink(colour, phase), true)
		for end: float in [-1.0, 1.0]:
			var core := end_face(centre.z + end * (0.105 + LIFT), 0.16, centre.y - 0.01, centre.y + 0.024, end)
			for i in 4:
				core[i].x += centre.x
			patch(s, core, UNIT, blink(colour, 4.0 + phase))
		var y := centre.y + 0.043 + LIFT
		s.quad(Vector3(centre.x - 0.16, y, at.z - 0.075), Vector3(centre.x + 0.16, y, at.z - 0.075),
				Vector3(centre.x + 0.16, y, at.z + 0.075), Vector3(centre.x - 0.16, y, at.z + 0.075),
				blink(colour, 4.0 + phase), Vector3.UP)


static func aux_lights(s: Models.Shape, z: float, x: float, y: float, end: float, width: float, right: Color) -> void:
	for side: float in [-1.0, 1.0]:
		var lens := end_face(z, width * 0.5, y, y + 0.046, end)
		for i in 4:
			lens[i].x += side * x
		patch(s, lens, UNIT, blink(Models.BEACON_BLUE if side < 0.0 else right, 2.0 if side < 0.0 else 2.5))


static func mirrors(s: Models.Shape, w: float, y: float, z: float, height: float) -> void:
	for side: float in [-1.0, 1.0]:
		var at := Vector3(side * (w + 0.062), y, z)
		s.box(at + Vector3(side * 0.029, height * 0.31, 0.038), Vector3(0.13, height, 0.14), TRIM, true)
		s.box(at - Vector3(side * 0.05, 0.012, 0), Vector3(0.14, 0.040, 0.068), DARK, true)


## Keep the existing merged PixelFont rectangles. Reverse u where the outward viewer reads the other way.
static func word(s: Models.Shape, face: Array, label: String, width: float, height: float, finish: Array) -> void:
	var ink := Rect2((1.0 - width) * 0.5, (1.0 - height) * 0.5, width, height)
	var out: Vector3 = face[4]
	var reverse := out.x > 0.5 or out.z < -0.5
	glyphs(s, face, Models._text_rects(label), Vector2(PixelFont.width(label), 7), PixelFont.BODY, ink, finish, reverse)


static func glyphs(s: Models.Shape, face: Array, rects: Array[Rect2i], grid: Vector2, first_row: int,
		ink: Rect2, finish: Array, reverse: bool) -> void:
	var step := ink.size / grid
	for r in rects:
		var col := grid.x - r.end.x if reverse else float(r.position.x)
		var y := grid.y - float(r.end.y - first_row)
		patch(s, face, Rect2(ink.position + Vector2(col, y) * step, Vector2(r.size) * step), finish, LIFT)
