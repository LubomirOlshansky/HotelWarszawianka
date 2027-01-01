extends RefCounted
## The street lens's bus family. Keep the two-section bus's axle layout and the lorry's tagged variants.

const Models := preload("res://scripts/models.gd")
const Traffic := preload("res://scripts/traffic.gd")
const LorryModel := preload("res://scripts/lorry_model.gd")
const Body := preload("res://scripts/street_services.gd")

const W := 1.25
const UPPER := 1.20
const SILL := 0.35
const BELT := 1.06
const WINDOW := 1.53
const EAVE := 2.88
const RED := [Color("#bc292e"), Vector2(Models.FIXED, 0)]
const YELLOW := [Color("#eac23d"), Vector2(Models.FIXED, 0)]
const FIRE := [Models.FIRE_RED, Vector2(Models.FIXED, 0)]
const AC := [Color("#d2d0c7"), Vector2(Models.FIXED, 0)]
const GLASS := [Models.PANE_BLUE, Vector2(Models.LIT_WINDOW, 0)]
const ROUTE := [Color("#ffb21e"), Vector2(Models.LIT_SIGN, 0)]
const VENT := [Color("#59616a"), Vector2(Models.FIXED, 0)]
const SHUTTER := [Color("#9ba1a5"), Vector2(Models.FIXED, 0)]
const STEEL := [Color("#c9cdd0"), Vector2(Models.FIXED, 0)]


## Same indices for both route schedules, including the tagged tractor and trailer as shape 3.
static func shapes(night: bool) -> Array[Models.Shape]:
	return [_city_bus(false, night), _city_bus(true, night), _fire_engine(), _lorry()]


## Keep the axle and door locations on the 12 m and 18 m bodies.
static func _city_bus(solo: bool, night: bool) -> Models.Shape:
	var s := Models.Shape.new()
	var front := -6.0 if solo else -9.0
	var back := -front
	var route := "180" if solo else "175"
	var axles := PackedFloat32Array([-3.3, 2.6] if solo else [-6.9, 0.4])
	var doors := PackedFloat32Array([-5.0, -0.6, 4.25] if solo else [-8.0, -3.6])
	_bus_section(s, front, back if solo else 3.0, axles, doors)
	if not solo:
		_bus_section(s, 3.7, back, PackedFloat32Array([7.4]), PackedFloat32Array([4.8]))
		_bellows(s)
	_bus_front(s, front, route, night)
	_bus_back(s, back, route, night)
	for side: float in [-1.0, 1.0]:
		_route_plate(s, Body.side_face(side * W, front + 1.94, front + 2.96, 2.29, 2.62, side), route, night)
	Body.mirrors(s, UPPER, 1.78, front + 0.20, 0.29)
	return s


## A pleated sleeve follows the joint from the skirt over the roof.
static func _bellows(s: Models.Shape) -> void:
	var finish := Models.fin(Color("#676361"))
	var rim := PackedVector2Array([Vector2(1.11, 0.39), Vector2(1.11, 2.72), Vector2(0.99, 2.87),
		Vector2(-0.99, 2.87), Vector2(-1.11, 2.72), Vector2(-1.11, 0.39)])
	for i in 14:
		var z0 := 3.0 + i * 0.05
		var z1 := z0 + 0.05
		var a := 1.0 if i % 2 == 0 else 0.96
		var b := 1.96 - a
		for k in rim.size():
			var p := rim[k]
			var q := rim[(k + 1) % rim.size()]
			var out := Vector3(q.y - p.y, p.x - q.x, 0)
			s.quad(Vector3(p.x * a, lerpf(1.60, p.y, a), z0), Vector3(q.x * a, lerpf(1.60, q.y, a), z0),
					Vector3(q.x * b, lerpf(1.60, q.y, b), z1), Vector3(p.x * b, lerpf(1.60, p.y, b), z1), finish, out)


## The same sill, waist and glass heights carry around the chamfered plan. The two
## yellow stripes and the black window band are the shell itself.
static func _bus_section(s: Models.Shape, front: float, back: float, axles: PackedFloat32Array,
		doors: PackedFloat32Array) -> void:
	Body.base(s, W, front, back, SILL, BELT, axles, 0.48, 0.33, RED, Vector2.ZERO, doors)
	var corner := Body.CORNER
	var plan := PackedVector2Array([Vector2(-W + corner.x, front), Vector2(W - corner.x, front),
			Vector2(W, front + corner.y), Vector2(W, back - corner.y), Vector2(W - corner.x, back),
			Vector2(-W + corner.x, back), Vector2(-W, back - corner.y), Vector2(-W, front + corner.y)])
	var top := plan.duplicate()
	for k in plan.size():
		top[k] -= Vector2(signf(plan[k].x) * 0.083, signf(plan[k].y - (front + back) * 0.5) * 0.083)
	for k in plan.size():
		if k != 2:
			var face := Models._tram_face(plan, plan, k, BELT, WINDOW)
			s.pane(face, 0, 1, 0, 1, YELLOW, 0.0)
			face = Models._tram_face(plan, plan, k, WINDOW, EAVE)
			if k == 6:
				s.pane(face, 0, 1, 0, 1, GLASS, 0.0)
			else:
				Models._windscreen(s, face, Body.UNIT, WINDOW, EAVE)
				if k == 0 or k == 4:
					for u: float in [0.023, 0.977]:
						s.pane(face, u - 0.010, u + 0.010, 0, 1, Body.DARK, 0.024)
		var shoulder := Models._tram_face(plan, top, k, EAVE, 2.98)
		s.pane(shoulder, 0, 1, 0, 1, YELLOW, 0.0)
	for k in range(1, top.size() - 1):
		s.tri(Models._tram_at(top[0], 2.98), Models._tram_at(top[k], 2.98),
				Models._tram_at(top[k + 1], 2.98), YELLOW, Vector3.UP)
	var from := front + corner.y
	for z in doors:
		_window_bays(s, from, z - Body.BUS_DOOR)
		_bus_door(s, z)
		from = z + Body.BUS_DOOR
	_window_bays(s, from, back - corner.y)
	var start := front + corner.y
	var end := back - corner.y
	var count := roundi((end - start) / 2.0)
	for k in range(1, count):
		var z := lerpf(start, end, float(k) / count)
		s.side_rect(-W - 0.023, -1, WINDOW, EAVE, z - 0.016, z + 0.016, Body.DARK)
	_roof_air(s, lerpf(front, back, 0.54), minf(3.5, (back - front) * 0.53))


## Thin mullions belong to the dark band. Full-height doors replace the waist on the boarding side.
static func _window_bays(s: Models.Shape, from: float, to: float) -> void:
	s.side_rect(W, 1, BELT, WINDOW, from, to, YELLOW)
	s.side_rect(W, 1, WINDOW, EAVE, from, to, GLASS)
	var count := roundi((to - from) / 2.0)
	for k in range(1, count):
		var z := lerpf(from, to, float(k) / count)
		s.side_rect(W + 0.023, 1, WINDOW, EAVE, z - 0.016, z + 0.016, Body.DARK)


static func _bus_door(s: Models.Shape, z: float) -> void:
	s.side_rect(W, 1, SILL, EAVE, z - Body.BUS_DOOR, z - 0.018, GLASS)
	s.side_rect(W, 1, SILL, EAVE, z - 0.018, z + 0.018, Body.DARK)
	s.side_rect(W, 1, SILL, EAVE, z + 0.018, z + Body.BUS_DOOR, GLASS)


## The front lenses wrap the lower corners. The display rests within the black windscreen.
static func _bus_front(s: Models.Shape, z: float, route: String, night: bool) -> void:
	var screen := Body.end_face(z, W - Body.CORNER.x, WINDOW, EAVE, -1.0)
	_route_plate(s, Body.subface(screen, Rect2(0.18, 0.74, 0.64, 0.23)), route, night)
	Models._windscreen_wiper(s, screen, 0.39, 0.10, 0.32, 0.15)
	var apron := Body.end_face(z, W - Body.CORNER.x, SILL + 0.20, BELT, -1.0)
	Body.patch(s, apron, Rect2(0.30, 0.30, 0.40, 0.24), Body.DARK, 0.024)
	Body.clusters(s, W, z, Vector2(0.74, 0.24), 0.29, true, Body.CORNER)


## The rear is read from the glass down to the plate. Each outer lamp is a vertical stack.
static func _bus_back(s: Models.Shape, z: float, route: String, night: bool) -> void:
	var edge := W - Body.CORNER.x
	var screen := Body.end_face(z, edge, WINDOW, EAVE, 1.0)
	Models._windscreen(s, screen, Rect2(0.075, 0.075, 0.85, 0.40), WINDOW, EAVE, true, 0.024)
	_route_plate(s, Body.subface(screen, Rect2(0.24, 0.76, 0.52, 0.22)), route, night)
	Body.word(s, Body.subface(screen, Rect2(0.76, 0.80, 0.16, 0.12), 0.010),
			"2416" if route == "180" else "5162", 0.86, 0.67, YELLOW)
	var hatch := Body.end_face(z, edge, BELT, WINDOW, 1.0)
	Body.patch(s, hatch, Rect2(0.21, 0.12, 0.58, 0.024), VENT, 0.024)
	var tail := Body.end_face(z, edge, 0.63, 1.43, 1.0)
	for u: float in [0.055, 0.945]:
		var lamp := Body.subface(tail, Rect2(u - 0.031, 0.0, 0.062, 1.0), 0.022)
		Body.patch(s, lamp, Body.UNIT, Body.DARK)
		var indicator := Models.fin(Models.HAZARD.darkened(0.22), Models.TRAFFIC_SIGNAL, 3 if u < 0.5 else 4)
		for cell: int in 3:
			Body.patch(s, lamp, Rect2(0.15, 0.055 + cell * 0.31, 0.7, 0.26),
					[Body.TAIL, indicator, Body.BACKUP][cell], 0.024)


## The night schedule retains its N mask. Day uses the same amber pixel lettering.
static func _route_plate(s: Models.Shape, face: Array, route: String, night: bool) -> void:
	var sign := Body.subface(face, Body.UNIT, 0.010)
	if night:
		var edge: Vector3 = sign[1] - sign[0]
		var glyph: Array[Rect2i] = []
		glyph.assign(Traffic.N_GLYPH)
		Body.glyphs(s, sign, glyph, Vector2(4, 5), 0, Rect2(0.39, 0.12, 0.22, 0.76),
				ROUTE, edge.dot(Vector3.UP.cross(Models.Shape.face_normal(sign))) < 0.0)
	else:
		Body.word(s, sign, route, 0.52, 0.76, ROUTE)


## A low cooling box follows the length of the flat roof.
static func _roof_air(s: Models.Shape, z: float, length: float) -> void:
	var points := PackedVector2Array([Vector2(z - length * 0.5, 2.98), Vector2(z - length * 0.43, 3.16),
			Vector2(z + length * 0.43, 3.16), Vector2(z + length * 0.5, 2.98)])
	var widths := PackedFloat32Array([0.76, 0.69, 0.69, 0.76])
	s.loft(points, widths, [AC, AC, AC, null], AC)
	s.pane(s.edge_face(points, widths, 2), 0.14, 0.86, 0.26, 0.73, VENT, 0.024)


## The apparatus body sits higher than the cab; its shutter and steps carry the rear composition.
static func _fire_engine() -> Models.Shape:
	var s := Models.Shape.new()
	const FRONT := -4.20
	const BACK := 4.20
	const CAB_END := -2.24
	const FIRE_BELT := 1.42
	const FIRE_EAVE := 3.10
	Body.base(s, W, FRONT, BACK, 0.35, FIRE_BELT, PackedFloat32Array([-2.90, 2.0, 3.25]), 0.50, 0.34, FIRE)
	for side: float in [-1.0, 1.0]:
		var cab := Body.side_face(side * UPPER, FRONT + 0.08, CAB_END, FIRE_BELT, 2.84, side)
		var glass := Body.recess(s, cab, Rect2(0.075, 0.21, 0.77, 0.68), FIRE, 0.031, 0.022)
		Body.glaze(s, glass, Body.GLASS, Body.SKY)
		var stripe := Body.blink(Models.POLICE_WHITE, 6.0 if side < 0.0 else 6.5)
		s.side_rect(side * (W + Body.LIFT), side, 1.23, 1.36, FRONT + Body.CORNER.y, BACK - Body.CORNER.y, stripe)
		for lock: Vector2 in [Vector2(CAB_END, -0.15), Vector2(-0.15, 1.93), Vector2(1.93, BACK - 0.08)]:
			var locker := Body.side_face(side * UPPER, lock.x, lock.y, FIRE_BELT, FIRE_EAVE, side)
			_shutter(s, locker, Rect2(0.050, 0.08, 0.90, 0.86))
	var outfacing := Body.end_face(CAB_END, UPPER, 2.84, FIRE_EAVE, -1.0)
	Body.patch(s, outfacing, Body.UNIT, FIRE)
	Body.roof(s, UPPER, FRONT + 0.08, CAB_END, 2.84, 2.95, 0.082, FIRE)
	Body.roof(s, UPPER, CAB_END, BACK - 0.08, FIRE_EAVE, 3.21, 0.083, FIRE)
	_fire_front(s)
	_fire_back(s)
	_ladder(s)
	Body.mirrors(s, UPPER, 1.88, FRONT + 0.21, 0.27)
	Body.beacons(s, Vector3(0, 2.95, -3.55), Models.BEACON_BLUE, Models.BEACON_BLUE)
	return s


static func _fire_front(s: Models.Shape) -> void:
	var front := Body.end_face(-4.12, UPPER, 1.42, 2.84, -1.0)
	var glass := Body.recess(s, front, Rect2(0.059, 0.10, 0.882, 0.82), FIRE, 0.041, 0.027)
	Body.glaze(s, glass, Body.GLASS, Body.SKY)
	var face := Body.end_face(-4.20, W - Body.CORNER.x, 0.55, 1.42, -1.0)
	var grille := Body.recess(s, face, Rect2(0.24, 0.27, 0.52, 0.46), FIRE, 0.044, 0.027)
	Body.patch(s, grille, Body.UNIT, Body.DARK)
	Body.patch(s, grille, Rect2(0.10, 0.18, 0.80, 0.11), VENT, Body.LIFT)
	Body.patch(s, face, Rect2(0.0, 0.79, 1.0, 0.14), Body.WHITE, Body.LIFT)
	Body.clusters(s, W, -4.20, Vector2(0.72, 0.29), 0.25, true, Body.CORNER)
	Body.aux_lights(s, -4.17, 0.30, 0.97, -1.0, 0.19, Models.BEACON_BLUE)


static func _fire_back(s: Models.Shape) -> void:
	var back := Body.end_face(4.12, UPPER, 1.42, 3.10, 1.0)
	_shutter(s, back, Rect2(0.18, 0.085, 0.64, 0.86))
	Body.aux_lights(s, 4.12 + Body.LIFT, 1.015, 2.93, 1.0, 0.22, Models.BEACON_BLUE)
	var below := Body.end_face(4.20, W - Body.CORNER.x, 0.55, 1.42, 1.0)
	var steps := Body.recess(s, below, Rect2(0.27, 0.17, 0.46, 0.79), FIRE, 0.12, 0.033)
	Body.patch(s, steps, Body.UNIT, Body.DARK)
	for y: float in [0.72, 1.05]:
		s.box(Vector3(0, y, 4.15), Vector3(0.85, 0.06, 0.15), STEEL, true)
	Body.clusters(s, W, 4.20, Vector2(0.68, 0.42), 0.23, false, Body.CORNER)


## Coarse slats and a dark handle read as roller shutters from the chase camera.
static func _shutter(s: Models.Shape, face: Array, opening: Rect2) -> void:
	var inside := Body.recess(s, face, opening, FIRE, 0.045, 0.032)
	Body.patch(s, inside, Body.UNIT, SHUTTER)
	for y: float in [0.29, 0.48, 0.67, 0.86]:
		Body.patch(s, inside, Rect2(0.025, y, 0.95, 0.026), VENT, Body.LIFT)
	Body.patch(s, inside, Rect2(0.39, 0.105, 0.22, 0.048), Body.TRIM, Body.LIFT)


static func _ladder(s: Models.Shape) -> void:
	for z: float in [-1.45, 3.38]:
		s.box(Vector3(0, 3.26, z), Vector3(1.02, 0.14, 0.155), Body.TRIM)
	for x: float in [-0.44, 0.44]:
		s.box(Vector3(x, 3.36, 0.96), Vector3(0.063, 0.075, 5.63), STEEL)
	for i in 9:
		var z := -1.72 + i * 0.67
		s.quad(Vector3(-0.435, 3.38, z), Vector3(0.435, 3.38, z),
				Vector3(0.435, 3.38, z + 0.058), Vector3(-0.435, 3.38, z + 0.058), STEEL, Vector3.UP)


## Leave the tractor, chassis, wheels and variant skins in Models.bus_shape. Replace only the
## rear hardware, whose positions are all on the trailer side of the shader's hitch test.
static func _lorry() -> Models.Shape:
	var s := Models.bus_shape(Models.BUS_LORRY, true)
	var rear := LorryModel.REAR
	var box_paint := Vector2(Models.PAINT, LorryModel._tag(LorryModel.PART, LorryModel.BOXES))
	for t in s.solid.size():
		if s.solid[t] == 0:
			continue
		var i := t * 3
		var uv := s.uv[i]
		var colour := s.col[i]
		## The white trailer skin and the white cab paint otherwise have the same integer finish
		## key in NearCars.align (0, -47 and 1, -111). Keep both UVs and the shader-visible RGB.
		if uv == box_paint:
			for v in range(i, i + 3):
				s.col[v] = Color(colour, 254.0 / 255.0)
		var a := s.pos[i]
		var b := s.pos[i + 1]
		var c := s.pos[i + 2]
		var min_z := minf(a.z, minf(b.z, c.z))
		var min_y := minf(a.y, minf(b.y, c.y))
		var max_y := maxf(a.y, maxf(b.y, c.y))
		var lamp := uv.x == Models.TAIL_LAMP and min_z >= rear
		var indicator := uv.x == Models.TRAFFIC_SIGNAL and uv.y >= 3.0
		var bar := colour == Models.TRIM and uv == Vector2(Models.FIXED, 0) 				and min_z > rear - 0.20 and min_y >= 0.53 and max_y <= 0.79
		var door := colour == Color("#5b6066") and uv.y <= -40.0 and min_z > rear
		if lamp or indicator or bar or door:
			s.solid[t] = 0
			for v in range(i, i + 3):
				s.pos[v] = Vector3.ZERO
	_lorry_hardware(s, rear)
	return s


static func _lorry_hardware(s: Models.Shape, z: float) -> void:
	var thin_corner := Vector2(0.10, 0.15)
	var bar := Body.end_face(z, 1.10, 0.54, 0.79, 1.0)
	Body.plate_bumper(s, bar, 1.0)
	var profile := PackedVector2Array([Vector2(z - 0.17, 0.51), Vector2(z - 0.17, 0.79),
			Vector2(z, 0.79), Vector2(z, 0.54)])
	s.loft(profile, PackedFloat32Array([1.20, 1.20, 1.10, 1.10]),
			[Body.TRIM, Body.TRIM, null, Body.TRIM], Body.TRIM)
	for x: float in [-0.77, 0.77]:
		s.box(Vector3(x, 0.89, z - 0.13), Vector3(0.10, 0.26, 0.085), Body.TRIM, true)
	Body.patch(s, Body.end_face(z, 1.10, 0.83, 1.06, 1.0), Body.UNIT, Body.TRIM)
	for side: float in [-1.0, 1.0]:
		var inner := Vector3(side * 1.10, 0.83, z)
		var edge := Vector3(side * 1.20, 0.83, z - thin_corner.y)
		s.quad(inner, edge, edge + Vector3.UP * 0.23, inner + Vector3.UP * 0.23,
				Body.TRIM, Vector3(side, 0, 1))
	Body.clusters(s, 1.20, z, Vector2(0.85, 0.23), 0.31, false, thin_corner)
	## Aged steel on the two doors, with their variant-specific masks and a single central seam.
	var doors := Body.end_face(z, LorryModel.HALF, LorryModel.FLOOR, LorryModel.TOP, 1.0)
	for variant: int in [LorryModel.CURTAIN, LorryModel.FRIDGE, LorryModel.CONTAINER]:
		var tag := LorryModel._tag(LorryModel.PART, variant)
		var seam := Models.fin(Color("#5b6066"), Models.FIXED, tag)
		var rail := Models.fin(Color("#a6aaaf"), Models.FIXED, tag)
		Body.patch(s, doors, Rect2(0.489, 0.044, 0.022, 0.90), seam, Body.LIFT)
		for y: float in [0.041, 0.936]:
			Body.patch(s, doors, Rect2(0.036, y, 0.928, 0.021), rail, Body.LIFT * 2.0)
		for u: float in [0.33, 0.67]:
			Body.patch(s, doors, Rect2(u - 0.011, 0.11, 0.022, 0.78), rail, Body.LIFT)
			var handle := Rect2(u if u < 0.5 else u - 0.079, 0.23, 0.079, 0.026)
			Body.patch(s, doors, handle, seam, Body.LIFT * 2.0)
