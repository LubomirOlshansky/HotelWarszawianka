extends RefCounted
## Behind-lens taxis, in traffic order. The shell, glazing and lamp cuts also fit the vans.

const Models := preload("res://scripts/models.gd")
const ShowCars := preload("res://scripts/show_cars.gd")
const INKS := ShowCars.STREET_INKS
const PAINT := [Color.WHITE, Vector2(Models.PAINT, -16.0)]
const ROOF := [Color.WHITE, Vector2(Models.PAINT, -17.0)]
const PLASTIC := [INKS["plastic"], Vector2(Models.FIXED, 0.0)]
const SEAM := [INKS["seam"], Vector2(Models.FIXED, 0.0)]
const CLEAR := [INKS["clear"], Vector2(Models.FIXED, 0.0)]
const GLASS := [INKS["glass"], Vector2(Models.FIXED, 0.0)]
const WELL := [Models.WELL, Vector2(Models.FIXED, 0.0)]
const HEAD := [Models.HEADLIGHT, Vector2(Models.HEAD_LAMP, Models.ROAD_LAMP_FACE)]
const TAIL := [Models.TAIL, Vector2(Models.TAIL_LAMP, Models.ROAD_LAMP_FACE)]
const SHUT_LINE := [Color("#a4a7aa"), Vector2(Models.PAINT, -16.0)]
const REFLECTOR := [INKS["reflector"], Vector2(Models.FIXED, 0.0)]
const YELLOW := Color("#f3c72b")
const SIDES := [-1.0, 1.0]


## Each roofline, face and axle follows its own road spec. The podwozka has a shorter bonnet and
## an upright third window, so the phone is only its second cue from behind.
static func shapes(_night: bool) -> Array[Models.Shape]:
	var city := Models.spec("liftback")
	city.merge({"roof_z1": 0.51, "roof_y": 1.45, "gw1": 0.72}, true)
	var app := Models.spec("crossover")
	app.merge({"cowl_z": -1.28, "roof_z0": -0.51, "roof_z1": 1.69, "roof_y": 1.70,
			"gw1": 0.80, "belt_y": 1.08, "tail_y": 1.08, "sill": 0.34}, true)
	var wedge := Models.spec("supercar")
	wedge.merge({"gw1": 0.57, "belt_z": 1.19, "tail_y": 0.84}, true)
	var estate := Models.spec("estate")
	estate.merge({"sill": 0.21, "gw1": 0.75, "r": 0.32, "belt_z": 2.00, "tail_in": 0.11,
			"sun_strip": true}, true)
	var out: Array[Models.Shape] = []
	for i in Models.TRAFFIC[1].size():
		var p: Dictionary = [city, app, wedge, estate][i]
		var s := Models.Shape.new()
		var is_wedge := i == Models.TAXI_SUPERCAR
		body(s, p, Vector2(p["bump_f"] + 0.04, p["nose"] - 0.09),
				Vector2(p["bump_r"] + 0.035, p["tail_y"] - (0.16 if is_wedge else 0.085)),
				false, i == Models.TAXI_CITY, is_wedge, i == Models.TAXI_APP)
		var panes := PackedFloat32Array([0.0, 1.0]) if is_wedge else PackedFloat32Array([0.0, 0.46, 0.76, 1.0])
		var rear := cabin(s, p, panes)
		s.pane(rear, 0.39, 0.61, 0.82, 0.87, TAIL, 0.016)
		match i:
			Models.TAXI_CITY: _city_sign(s, p)
			Models.TAXI_APP: _phone(s, p)
			Models.TAXI_SUPERCAR: _wedge(s, p)
			Models.TAXI_PASAT: _estate(s, p)
		out.append(s)
	return out


## A central painted tub, separate bumper finishes and an arch cut into each wing.
static func body(s: Models.Shape, p: Dictionary, head: Vector2, tail: Vector2, van: bool,
		checks := false, wedge := false, smooth_nose := false, tow := false) -> void:
	var half: float = p["L"] * 0.5
	var w: float = p["W"]
	var sill: float = p["sill"]
	var front := Vector2(-half + (0.23 if wedge else 0.17), float(p["nose"]) - 0.045)
	var rear := Vector2(half - 0.17, float(p["tail_y"]) - 0.045)
	var profile := PackedVector2Array([front, Vector2(p["cowl_z"], p["cowl_y"] - 0.045),
			Vector2(p["belt_z"], p["belt_y"] - 0.045), rear])
	var front_width := w - (0.22 if wedge else 0.14)
	var rear_width := w - 0.13
	var ends := [Vector2(-half, front.y - 0.025), Vector2(half, rear.y - 0.005)]
	for i in profile.size() - 1:
		_deck(s, profile[i], profile[i + 1], w, w)
	_deck(s, ends[0], front, front_width, w)
	_deck(s, rear, ends[1], w, rear_width)
	_end(s, ends[0], front, front_width, w, sill, Vector2(head.x - (head.y - head.x) * 0.30, head.y),
			true, van, smooth_nose, false, false)
	_end(s, ends[1], rear, rear_width, w, sill, tail, false, van, false, tow, wedge)
	for side: float in SIDES:
		_flank(s, p, profile, side, checks, van, wedge, tow)
	var under := w - 0.14
	_sill(s, under, -under, sill, front.x, rear.x)
	for i in 2:
		var edge: Vector2 = ends[i]
		var join := front if i == 0 else rear
		var width := front_width if i == 0 else rear_width
		s.quad(Vector3(width, sill, edge.x), Vector3(-width, sill, edge.x),
				Vector3(-w, sill, join.x), Vector3(w, sill, join.x), PLASTIC, Vector3.DOWN)


## The bonnet and deck meet a narrower glasshouse at the top of the shoulder facet.
static func _deck(s: Models.Shape, a: Vector2, b: Vector2, wa: float, wb: float) -> void:
	var left_a := Vector3(-wa + 0.07, a.y + 0.045, a.x)
	var left_b := Vector3(-wb + 0.07, b.y + 0.045, b.x)
	var right_a := Vector3(-left_a.x, left_a.y, left_a.z)
	var right_b := Vector3(-left_b.x, left_b.y, left_b.z)
	s.quad_flat(left_a, right_a, right_b, left_b, PAINT, Vector3.UP)
	for side: float in SIDES:
		var crown_a := right_a if side > 0.0 else left_a
		var crown_b := right_b if side > 0.0 else left_b
		s.quad_flat(crown_a, Vector3(side * wa, a.y, a.x), Vector3(side * wb, b.y, b.x),
				crown_b, PAINT, Vector3(side, 1.0, 0.0))


## The same lens and the two bezel lines turn across the corner together.
static func _end(s: Models.Shape, edge: Vector2, join: Vector2, inner: float, outer: float,
		sill: float, lamp: Vector2, front: bool, van: bool, smooth: bool, bare: bool, wedge: bool) -> void:
	var sign_z := -1.0 if front else 1.0
	var out := Vector3(0, 0, sign_z)
	var split := sill + 0.14 if lamp == Vector2.ZERO else minf(sill + 0.14, lamp.x - 0.060)
	var inner_lamp := inner - (0.24 if bare else 0.31)
	var base := _end_quad(-inner, inner, edge.x, sill, split, out)
	s.pane(base, 0, 1, 0, 1, PLASTIC, 0.0)
	if not front and not bare:
		for u: float in [0.125, 0.875]:
			s.pane(base, u - 0.058, u + 0.058, 0.39, 0.66, REFLECTOR, 0.014)
	var lip := split + 0.023
	s.pane(_end_quad(-inner, inner, edge.x, split, lip, out), 0, 1, 0, 1, SEAM, 0.0)
	var middle := _end_quad(-inner_lamp, inner_lamp, edge.x, lip, edge.y, out)
	if front:
		_front_panel(s, middle, smooth)
	elif bare:
		s.pane(middle, 0, 1, 0, 1, PLASTIC, 0.0)
	elif wedge:
		var y := lip + 0.247
		rear_plate(s, _end_quad(-inner_lamp, inner_lamp, edge.x, lip, y, out), lip + 0.124, PAINT)
		_wedge_grille(s, _end_quad(-inner_lamp, inner_lamp, edge.x, y, edge.y, out))
	else:
		rear_plate(s, middle, lip + 0.133, PAINT)
		if not van:
			s.pane(middle, 0.0, 1.0, 0.91, 0.944, SHUT_LINE, 0.014)
	for side: float in SIDES:
		var lens := HEAD if front else TAIL
		var face := _end_quad(side * inner_lamp, side * inner, edge.x, lip, edge.y, out)
		var corner := [Vector3(side * inner, sill, edge.x), Vector3(side * outer, sill, join.x),
				Vector3(side * outer, join.y, join.x), Vector3(side * inner, edge.y, edge.x),
				Vector3(side, 0.0, sign_z)]
		var c_split := inverse_lerp(sill, edge.y, split)
		var c_lip := inverse_lerp(sill, edge.y, lip)
		s.pane(corner, 0, 1, 0, c_split, PLASTIC, 0.0)
		s.pane(corner, 0, 1, c_split, c_lip, SEAM, 0.0)
		if lamp == Vector2.ZERO:
			s.pane(face, 0, 1, 0, 1, PAINT, 0.0)
			s.pane(corner, 0, 1, c_lip, 1, PAINT, 0.0)
			continue
		var bezel := Vector2(lamp.x - 0.018, lamp.y + 0.018)
		var low := inverse_lerp(lip, edge.y, lamp.x)
		var high := inverse_lerp(lip, edge.y, lamp.y)
		_lamp_surround(s, face, Vector2(low, high),
				Vector2(inverse_lerp(lip, edge.y, bezel.x), inverse_lerp(lip, edge.y, bezel.y)), 0.0)
		s.pane(face, 0, 0.064, low, high, PLASTIC, 0.0)
		var band := lerpf(low, high, 0.34 if front else 0.44)
		s.pane(face, 0.064, 1, band, high, lens, 0.0)
		var amber := indicator_finish(side, front, van)
		if front:
			s.pane(face, 0.064, 0.40, low, band, amber, 0.0)
			s.pane(face, 0.40, 1.0, low, band, HEAD, 0.0)
		else:
			s.pane(face, 0.064, 0.39, low, band, CLEAR, 0.0)
			s.pane(face, 0.39, 0.77, low, band, amber, 0.0)
			s.pane(face, 0.77, 1.0, low, band, TAIL, 0.0)
		var turn := Vector2(inverse_lerp(sill, edge.y, lamp.x), inverse_lerp(sill, edge.y, lamp.y))
		_lamp_surround(s, corner, turn,
				Vector2(inverse_lerp(sill, edge.y, bezel.x), inverse_lerp(sill, edge.y, bezel.y)), c_lip)
		s.pane(corner, 0, 1, turn.x, turn.y, lens, 0.0)
	s.quad(Vector3(-inner, edge.y, edge.x), Vector3(inner, edge.y, edge.x),
			Vector3(inner - 0.07, edge.y + 0.045, edge.x), Vector3(-inner + 0.07, edge.y + 0.045, edge.x),
			PAINT, out)


static func _lamp_surround(s: Models.Shape, face: Array, lens: Vector2, bezel: Vector2, bottom: float) -> void:
	s.pane(face, 0, 1, bottom, bezel.x, PAINT, 0.0)
	s.pane(face, 0, 1, bezel.x, lens.x, PLASTIC, 0.0)
	s.pane(face, 0, 1, lens.y, bezel.y, PLASTIC, 0.0)
	s.pane(face, 0, 1, bezel.y, 1, PAINT, 0.0)


## The shader uses signed rear and front IDs to select the correct indicator and van hazard beat.
static func indicator_finish(side: float, front: bool, van: bool) -> Array:
	var id := (1.0 if side < 0.0 else 2.0) + (0.0 if front else 2.0)
	return Models.fin(Models.HAZARD, Models.TRAFFIC_SIGNAL, -id if van else id)


static func _end_quad(x0: float, x1: float, z: float, y0: float, y1: float, out: Vector3) -> Array:
	return [Vector3(x0, y0, z), Vector3(x1, y0, z), Vector3(x1, y1, z), Vector3(x0, y1, z), out]


static func _front_panel(s: Models.Shape, face: Array, smooth: bool) -> void:
	var intake := Rect2(0.02, 0.37, 0.96, 0.34) if not smooth else Rect2(0.06, 0.12, 0.88, 0.28)
	var grille := recess(s, face, intake, 0.035, PAINT, PLASTIC)
	if smooth:
		plate(s, face, Rect2(0.19, 0.49, 0.62, 0.20), 0.016)
	else:
		plate(s, grille, Rect2(0.19, 0.18, 0.62, 0.64), 0.016)


## Cut out an opening and return the panel that sits inside it. The bevel closes the perimeter.
static func recess(s: Models.Shape, face: Array, opening: Rect2, depth: float, surround: Array,
		floor: Array, glass := false, bevel := 0.035) -> Array:
	var lo := opening.position
	var hi := opening.end
	s.pane(face, 0, 1, 0, lo.y, surround, 0.0)
	s.pane(face, 0, 1, hi.y, 1, surround, 0.0)
	s.pane(face, 0, lo.x, lo.y, hi.y, surround, 0.0)
	s.pane(face, hi.x, 1, lo.y, hi.y, surround, 0.0)
	var out: Vector3 = face[4]
	var inner := opening.grow(-bevel)
	var outer_points := _corners(face, opening)
	var points := _corners(face, inner, -depth)
	for i in 4:
		var j := (i + 1) % 4
		var inward := (points[(j + 1) % 4] + points[(j + 2) % 4] - points[i] - points[j]).normalized()
		s.quad_flat(outer_points[i], outer_points[j], points[j], points[i],
				SEAM, inward + Models.Shape.face_normal(face))
	var panel := [points[0], points[1], points[2], points[3], out]
	if glass:
		_glass(s, panel)
	elif not floor.is_empty():
		s.pane(panel, 0, 1, 0, 1, floor, 0.0)
	return panel


static func _corners(face: Array, area: Rect2, lift := 0.0) -> PackedVector3Array:
	var lo := area.position
	var hi := area.end
	return PackedVector3Array([Models.Shape.face_point(face, lo, lift),
			Models.Shape.face_point(face, Vector2(hi.x, lo.y), lift),
			Models.Shape.face_point(face, hi, lift), Models.Shape.face_point(face, Vector2(lo.x, hi.y), lift)])


## The reflection grades into the dark glass using the same vertex colours as the accepted cars.
static func _glass(s: Models.Shape, face: Array) -> void:
	s.pane(face, 0, 1, 0, 0.72, GLASS, 0.0)
	var start := s.pos.size()
	s.pane(face, 0, 1, 0.72, 1, GLASS, 0.0)
	for i in range(start, s.pos.size()):
		if s.pos[i].is_equal_approx(face[2]) or s.pos[i].is_equal_approx(face[3]):
			s.col[i] = ShowCars.SKY


## A plate uses adjacent white and blue faces, with a single spacing from its backing.
static func plate(s: Models.Shape, face: Array, r: Rect2, lift: float) -> void:
	var out: Vector3 = face[4]
	var front := out.z < 0.0
	var stripe := r.position.x + r.size.x * (0.918 if front else 0.082)
	var blue := Models.fin(INKS["blue"])
	var white := Models.fin(Models.PLATE)
	s.pane(face, r.position.x, stripe, r.position.y, r.end.y, white if front else blue, lift)
	s.pane(face, stripe, r.end.x, r.position.y, r.end.y, blue if front else white, lift)


## The rear pocket is cut to metric dimensions in the fascia. Its charcoal floor stays
## dark on white paint and the lettering clears the plate face by 14 mm.
static func rear_plate(s: Models.Shape, face: Array, y: float, surround: Array) -> void:
	var bottom: Vector3 = face[0]
	var top: Vector3 = face[3]
	var width: float = face[1].x - bottom.x
	var height := top.y - bottom.y
	var mouth := Rect2((1.0 - 0.592 / width) * 0.5, (y - bottom.y - 0.094) / height,
			0.592 / width, 0.188 / height)
	var tray := recess(s, face, mouth, 0.046, surround, PLASTIC, false, 0.022)
	var inside_w: float = tray[1].x - tray[0].x
	var inside_h: float = tray[3].y - tray[0].y
	var size := Vector2(0.52 / inside_w, 0.12 / inside_h)
	var rect := Rect2((Vector2.ONE - size) * 0.5, size)
	plate(s, tray, rect, 0.014)
	var letters := subface(tray, rect)
	for pos: Vector2 in [Vector2(0.16, 0.085), Vector2(0.28, 0.075), Vector2(0.45, 0.078),
			Vector2(0.565, 0.069), Vector2(0.675, 0.087), Vector2(0.80, 0.076)]:
		s.pane(letters, pos.x, pos.x + pos.y, 0.26, 0.76, PLASTIC, 0.028)


## A wide dark grille and its horizontal blade sit above the plate, between the rear lamps.
static func _wedge_grille(s: Models.Shape, face: Array) -> void:
	var grille := recess(s, face, Rect2(0.02, 0.05, 0.96, 0.82), 0.026, PAINT, WELL)
	s.pane(grille, 0.028, 0.972, 0.40, 0.57, SEAM, 0.014)


static func _height(profile: PackedVector2Array, z: float) -> float:
	for i in profile.size() - 1:
		if z <= profile[i + 1].x:
			return lerpf(profile[i].y, profile[i + 1].y, inverse_lerp(profile[i].x, profile[i + 1].x, z))
	return profile[-1].y


## The opening and its return are cut together, keeping the dark inner well behind the tread.
static func _flank(s: Models.Shape, p: Dictionary, profile: PackedVector2Array, side: float,
		checks: bool, van: bool, wedge: bool, tow: bool) -> void:
	var sill: float = p["sill"]
	var w: float = p["W"]
	var r: float = p["r"]
	var out := Vector3(side, 0, 0)
	var skin := w * side
	var inner := (w - 0.14) * side
	var mid := Vector2(float(p["axle_f"]) + r + 0.09, float(p["axle_r"]) - r - 0.09)
	for i in 2:
		var axle: float = p["axle_f"] if i == 0 else p["axle_r"]
		var radius := r + 0.060
		var hub := r * cos(PI / 8.0)
		var arc := PackedVector2Array()
		var start := asin(clampf((sill - hub) / radius, -0.95, 0.95))
		for k in 7:
			var a := lerpf(PI - start, start, float(k) / 6.0)
			var z := axle + cos(a) * radius
			arc.append(Vector2(z, sill if k == 0 or k == 6 else minf(hub + sin(a) * radius, _height(profile, z) - 0.026)))
		var z0 := profile[0].x if i == 0 else mid.y
		var z1 := mid.x if i == 0 else profile[-1].x
		var panel := PackedVector2Array([Vector2(z0, sill)])
		panel.append_array(arc)
		panel.append(Vector2(z1, sill))
		var rim := _upper_edge(profile, z0, z1)
		rim.reverse()
		panel.append_array(rim)
		_side_poly(s, panel, skin, PAINT, out)
		_side_poly(s, arc, inner, WELL, out)
		for k in arc.size() - 1:
			var a := arc[k]
			var b := arc[k + 1]
			s.quad(_at_x(a, skin), _at_x(b, skin), _at_x(b, inner), _at_x(a, inner),
					WELL, Vector3(0.0, hub - (a.y + b.y) * 0.5, axle - (a.x + b.x) * 0.5))
		_sill(s, skin, inner, sill, z0, arc[0].x)
		_sill(s, skin, inner, sill, arc[-1].x, z1)
		var width := (0.30 if i == 0 else 0.34) if wedge else (0.245 if van else 0.235)
		var tyre_edge := w + (0.024 if wedge else 0.018)
		_wheel(s, side, tyre_edge, width, axle, r, hub, 0.71 if van else 0.73)
	var door_top := minf(_height(profile, mid.x), _height(profile, mid.y)) - 0.035
	var upper := _upper_edge(profile, mid.x, mid.y)
	upper.reverse()
	var strip := PackedVector2Array([Vector2(mid.x, door_top), Vector2(mid.y, door_top)])
	strip.append_array(upper)
	_side_poly(s, strip, skin, PAINT, out)
	_sill(s, skin, inner, sill, mid.x, mid.y)
	var split := lerpf(mid.x, mid.y, 0.49)
	var doors := [mid] if wedge or tow else [Vector2(mid.x, split), Vector2(split, mid.y)]
	for j in doors.size():
		var span: Vector2 = doors[j]
		var face := [Vector3(skin, sill, span.x), Vector3(skin, sill, span.y),
				Vector3(skin, door_top, span.y), Vector3(skin, door_top, span.x), out]
		if tow and span.y - span.x > 2.0:
			s.pane(face, 0, 1, 0, 1, PAINT, 0.0)
			continue
		var door := recess(s, face, Rect2(0.018, 0.13, 0.964, 0.81), 0.019, PAINT, [] if checks else PAINT, false, 0.024)
		if checks:
			s.pane(door, 0, 1, 0, 0.41, PAINT, 0.0)
			s.pane(door, 0, 1, 0.73, 1, PAINT, 0.0)
			for row in 2:
				for k in 4:
					var yellow := (k + row + j) % 2 == 0
					s.pane(door, float(k) / 4.0, float(k + 1) / 4.0, 0.41 + row * 0.16, 0.57 + row * 0.16,
							Models.fin(YELLOW) if yellow else PLASTIC, 0.0)
		s.pane(door, 0.73, 0.88, 0.85, 0.91, SEAM, 0.016)


## Deep tread and a dished metal face read as two broad facets. The inside closes the wheel
## where it can be seen below the sill from behind.
static func _wheel(s: Models.Shape, side: float, edge: float, width: float, axle: float,
		r: float, hub: float, rim: float) -> void:
	var tyre := Models.fin(Models.TYRE)
	var alloy := Models.fin(Models.HUB)
	var out := Vector3(side, 0, 0)
	var centre := Vector3(side * edge, hub, axle)
	var inside := centre - out * width
	var dish := centre - out * 0.021
	var ring := PackedVector3Array()
	for i in 8:
		var angle := TAU * (float(i) - 0.5) / 8.0 - PI * 0.5
		ring.append(Vector3(0, sin(angle), cos(angle)) * r)
	for i in 8:
		var a := ring[i]
		var b := ring[(i + 1) % 8]
		s.quad(inside + a, inside + b, centre + b, centre + a, tyre, a + b)
		s.quad(centre + a, centre + b, dish + b * rim, dish + a * rim, tyre, out)
	for i in range(1, 7):
		s.tri(inside + ring[0], inside + ring[i], inside + ring[i + 1], tyre, -out)
		s.tri(dish + ring[0] * rim, dish + ring[i] * rim, dish + ring[i + 1] * rim, alloy, out)


static func _upper_edge(profile: PackedVector2Array, z0: float, z1: float) -> PackedVector2Array:
	var pts := PackedVector2Array([Vector2(z0, _height(profile, z0))])
	for point: Vector2 in profile:
		if point.x > z0 and point.x < z1:
			pts.append(point)
	pts.append(Vector2(z1, _height(profile, z1)))
	return pts


static func _at_x(p: Vector2, x: float) -> Vector3:
	return Vector3(x, p.y, p.x)


static func _side_poly(s: Models.Shape, points: PackedVector2Array, x: float, ink: Array, out: Vector3) -> void:
	var tris := Geometry2D.triangulate_polygon(points)
	for i in range(0, tris.size(), 3):
		s.tri(_at_x(points[tris[i]], x), _at_x(points[tris[i + 1]], x), _at_x(points[tris[i + 2]], x), ink, out)


static func _sill(s: Models.Shape, x: float, inner: float, y: float, z0: float, z1: float) -> void:
	s.quad(Vector3(x, y, z0), Vector3(x, y, z1), Vector3(inner, y, z1), Vector3(inner, y, z0),
			PLASTIC, Vector3.DOWN)


## Raked glass meets the chamfer at a continuous perimeter. The four roof corners sit above and
## inside that perimeter so the roof edge and roof catch different light.
static func cabin(s: Models.Shape, p: Dictionary, panes: PackedFloat32Array, van := false,
		twin := false, blank_rear := false) -> Array:
	var fw := minf(p["gw0"], float(p["W"]) - 0.075)
	var rw: float = p["gw1"]
	var top_f := Vector3(rw, float(p["roof_y"]) - 0.065, float(p["roof_z0"]) - 0.052)
	var top_r := Vector3(rw, top_f.y, float(p["roof_z1"]) + 0.052)
	var low := minf(p["cowl_y"], p["belt_y"])
	var rake := (fw - rw) / (top_f.y - low)
	var bot_f := Vector3(fw - (float(p["cowl_y"]) - low) * rake, p["cowl_y"], p["cowl_z"])
	var bot_r := Vector3(fw - (float(p["belt_y"]) - low) * rake, p["belt_y"], p["belt_z"])
	var roof_f := Vector3(rw - 0.055, p["roof_y"], p["roof_z0"])
	var roof_r := Vector3(roof_f.x, roof_f.y, p["roof_z1"])
	var front := [_mirror(bot_f), bot_f, top_f, _mirror(top_f), Vector3.FORWARD]
	var rear := [_mirror(bot_r), bot_r, top_r, _mirror(top_r), Vector3.BACK]
	var screen := recess(s, front, Rect2(0.050, 0.07, 0.90, 0.87), 0.022, PAINT, [], true, 0.023)
	if p.get("sun_strip", false):
		s.pane(screen, 0.035, 0.965, 0.84, 0.99, PLASTIC, 0.014)
	s.quad(_mirror(top_f), top_f, roof_f, _mirror(roof_f), PAINT, Vector3.UP + Vector3.FORWARD)
	s.quad(_mirror(top_r), top_r, roof_r, _mirror(roof_r), PAINT, Vector3.UP + Vector3.BACK)
	s.quad(_mirror(roof_f), roof_f, roof_r, _mirror(roof_r), ROOF, Vector3.UP)
	for side: float in SIDES:
		var f := bot_f if side > 0.0 else _mirror(bot_f)
		var r := bot_r if side > 0.0 else _mirror(bot_r)
		var tf := top_f if side > 0.0 else _mirror(top_f)
		var tr := top_r if side > 0.0 else _mirror(top_r)
		var cf := roof_f if side > 0.0 else _mirror(roof_f)
		var cr := roof_r if side > 0.0 else _mirror(roof_r)
		var out := Vector3(side, 0, 0)
		var flank := [f, r, tr, tf, out]
		s.quad(tf, tr, cr, cf, PAINT, out + Vector3.UP)
		for i in panes.size() - 1:
			var a := panes[i]
			var b := panes[i + 1]
			var face := [f.lerp(r, a), f.lerp(r, b), tf.lerp(tr, b), tf.lerp(tr, a), out]
			if twin and i == panes.size() - 2:
				var pillar := subface(face, Rect2(0.94, 0, 0.06, 1))
				s.pane(face, 0, 0.94, 0, 1, PAINT, 0.0)
				_pillar_shoulder(s, pillar)
				_panel_lamp(s, pillar, rear, side)
			elif van and i > 0:
				s.pane(face, 0, 1, 0, 1, PAINT, 0.0)
			else:
				recess(s, face, Rect2(0.038, 0.08, 0.924, 0.86), 0.020, PAINT, [], true, 0.030)
		_mirror_housing(s, flank, side, van)
	if blank_rear:
		s.pane(rear, 0, 1, 0, 1, PAINT, 0.0)
	elif twin:
		for side: float in SIDES:
			var left := side < 0.0
			var pillar := subface(rear, Rect2(0.0 if left else 0.925, 0, 0.075, 1))
			_pillar_shoulder(s, pillar)
			var face := subface(rear, Rect2(0.075 if left else 0.50, 0, 0.425, 1))
			var door := recess(s, face, Rect2(0.10, 0.045, 0.80, 0.90), 0.026, PAINT, [], false, 0.025)
			recess(s, door, Rect2(0.095, 0.42, 0.81, 0.49), 0.025, PAINT, [], true, 0.04)
			s.pane(door, 0.42, 0.60, 0.25, 0.30, PLASTIC, 0.017)
	else:
		return recess(s, rear, Rect2(0.065, 0.075, 0.87, 0.855), 0.024, PAINT, [], true, 0.025)
	return rear


const PILLAR_BOTTOM := 0.024
const PILLAR_TOP := 0.432


static func _pillar_shoulder(s: Models.Shape, face: Array) -> void:
	s.pane(face, 0, 1, 0, PILLAR_BOTTOM, PAINT, 0.0)
	s.pane(face, 0, 1, PILLAR_TOP, 1, PAINT, 0.0)


## Cut away the fold through the lamp and bridge it with one continuous vertical lens face.
static func _panel_lamp(s: Models.Shape, flank: Array, rear: Array, side: float) -> void:
	var u := 0.075 if side < 0.0 else 0.925
	var a := Models.Shape.face_point(rear, Vector2(u, PILLAR_BOTTOM))
	var b := Models.Shape.face_point(flank, Vector2(0.0, PILLAR_BOTTOM))
	var c := Models.Shape.face_point(flank, Vector2(0.0, PILLAR_TOP))
	var d := Models.Shape.face_point(rear, Vector2(u, PILLAR_TOP))
	var corner_bottom := Models.Shape.face_point(flank, Vector2(1.0, PILLAR_BOTTOM))
	var corner_top := Models.Shape.face_point(flank, Vector2(1.0, PILLAR_TOP))
	s.tri(a, b, corner_bottom, PAINT, Vector3.UP)
	s.tri(d, c, corner_top, PAINT, Vector3.DOWN)
	var pillar := [a, b, c, d, Vector3(side, 0.0, 1.0)]
	var lamp := recess(s, pillar, Rect2(0.08, 0.018, 0.84, 0.964), 0.014, PLASTIC, [], false, 0.025)
	s.pane(lamp, 0, 1, 0.0, 0.18, TAIL, 0.0)
	s.pane(lamp, 0, 1, 0.18, 0.34, CLEAR, 0.0)
	s.pane(lamp, 0, 1, 0.34, 0.54, indicator_finish(side, false, true), 0.0)
	s.pane(lamp, 0, 1, 0.54, 1.0, TAIL, 0.0)


static func subface(face: Array, area: Rect2) -> Array:
	var p := _corners(face, area)
	return [p[0], p[1], p[2], p[3], face[4]]


static func _mirror(p: Vector3) -> Vector3:
	return Vector3(-p.x, p.y, p.z)


## A compact housing with a visible dark stalk that plants it into the door.
static func _mirror_housing(s: Models.Shape, face: Array, side: float, van: bool) -> void:
	var root := Models.Shape.face_point(face, Vector2(0.09, 0.13))
	s.box(root + Vector3(side * 0.055, -0.030, 0.005), Vector3(0.17, 0.045, 0.075), PLASTIC, true)
	var at := root + Vector3(side * (0.145 if van else 0.097), 0.012, 0.005)
	s.box(at, Vector3(0.13 if van else 0.103, 0.15 if van else 0.085, 0.16), PLASTIC, true)
	var back_y := 0.058 if van else 0.030
	s.pane(_end_quad(at.x - 0.05, at.x + 0.05, at.z + 0.08, at.y - back_y, at.y + back_y,
			Vector3.BACK), 0, 1, 0, 1, CLEAR, 0.014)


## The taxi's yellow sign is a trapezoid on an inset black mount.
static func _city_sign(s: Models.Shape, p: Dictionary) -> void:
	var y: float = p["roof_y"]
	var sign_finish := Models.fin(YELLOW, Models.LIT_SIGN)
	s.box(Vector3(0, y + 0.015, -0.06), Vector3(0.59, 0.065, 0.24), PLASTIC)
	var profile := PackedVector2Array([Vector2(-0.212, y + 0.040), Vector2(-0.163, y + 0.168),
			Vector2(0.050, y + 0.168), Vector2(0.088, y + 0.040)])
	s.loft(profile, PackedFloat32Array([0.36, 0.30, 0.30, 0.36]),
			[sign_finish, sign_finish, sign_finish, sign_finish], sign_finish)


## The lit phone faces forward and aft. The short dark bars suggest app controls at street scale.
static func _phone(s: Models.Shape, p: Dictionary) -> void:
	var y: float = p["roof_y"]
	var z := 0.15
	s.box(Vector3(0, y + 0.043, z), Vector3(0.40, 0.10, 0.24), PLASTIC)
	s.box(Vector3(0, y + 0.239, z), Vector3(0.32, 0.42, 0.145), PLASTIC, true)
	var lit := Models.fin(Color("#e8f4ff"), Models.LIT_SIGN)
	for side: float in SIDES:
		var out := Vector3(0, 0, side)
		var screen := _end_quad(-0.128, 0.128, z + side * 0.0725, y + 0.077, y + 0.414, out)
		s.pane(screen, 0, 1, 0, 1, lit, 0.014)
		for k in 5:
			var u := 0.11 + 0.17 * k
			s.pane(screen, u, u + 0.11, 0.15, 0.25, PLASTIC, 0.028)


## Dark intakes, wide rubber and four metal tips frame the back of the low wedge.
static func _wedge(s: Models.Shape, p: Dictionary) -> void:
	var z: float = p["L"] * 0.5
	Models.sport_wing(s, z - 0.40, 0.81, 1.035, 1.87, PLASTIC)
	Models.sport_endplates(s, z - 0.40, 1.035, 1.80, PLASTIC)
	for side: float in SIDES:
		var x: float = side * (p["W"] + 0.014)
		s.tri(Vector3(x, 0.40, 0.43), Vector3(x, 0.71, 0.95), Vector3(x, 0.38, 0.92),
				WELL, Vector3(side, 0, 0))
	var blade := PackedVector2Array([Vector2(z - 0.23, 0.115), Vector2(z + 0.063, 0.148),
			Vector2(z + 0.020, 0.215), Vector2(z - 0.23, 0.215)])
	s.loft(blade, PackedFloat32Array([0.66, 0.76, 0.81, 0.79]), [WELL, SEAM, PLASTIC, null], PLASTIC)
	for x: float in [-0.28, 0.0, 0.28]:
		s.box(Vector3(x, 0.135, z - 0.025), Vector3(0.044, 0.088, 0.172), SEAM, true)
	for x: float in [-0.68, -0.51, 0.51, 0.68]:
		_pipe(s, x, 0.245, z + 0.037)


## A wide visor and twin left pipes give the tired estate its tuned silhouette.
static func _estate(s: Models.Shape, p: Dictionary) -> void:
	var y: float = p["roof_y"]
	var z: float = p["roof_z1"]
	s.box(Vector3(0, y + 0.015, z + 0.10), Vector3(1.55, 0.10, 0.47), PLASTIC, true)
	for side: float in SIDES:
		s.box(Vector3(side * 0.54, y + 0.024, 0.67), Vector3(0.054, 0.068, 1.93), SEAM)
	for x: float in [-0.65, -0.47]:
		_pipe(s, x, 0.29, p["L"] * 0.5 + 0.037)


## The rim is a single faceted return into the pipe opening.
static func _pipe(s: Models.Shape, x: float, y: float, z: float) -> void:
	var at := Vector3(x, y, z)
	var ring := PackedVector2Array([Vector2(-0.075, -0.033), Vector2(0.075, -0.033),
			Vector2(0.066, 0.034), Vector2(-0.066, 0.034)])
	for i in 4:
		var a := Vector3(ring[i].x, ring[i].y, 0)
		var b := Vector3(ring[(i + 1) % 4].x, ring[(i + 1) % 4].y, 0)
		s.quad(at + a, at + b, at + b * 0.70 - Vector3.BACK * 0.031,
				at + a * 0.70 - Vector3.BACK * 0.031, CLEAR, Vector3.BACK)
		s.quad(at + a, at + b, at + b - Vector3.BACK * 0.050, at + a - Vector3.BACK * 0.050,
				SEAM, a + b)
	at += Vector3.FORWARD * 0.034
	s.quad(at + Vector3(-0.055, -0.024, 0), at + Vector3(0.055, -0.024, 0),
			at + Vector3(0.049, 0.024, 0), at + Vector3(-0.049, 0.024, 0), WELL, Vector3.BACK)
