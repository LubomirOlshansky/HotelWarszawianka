extends RefCounted
## The street lens's bus family. Keep the two-section bus's axle layout and the lorry's tagged variants.

const Models := preload("res://scripts/models.gd")
const Traffic := preload("res://scripts/traffic.gd")
const LorryModel := preload("res://scripts/lorry_model.gd")
const Body := preload("res://scripts/street_services.gd")

const W := 1.25
const UPPER := 1.20
const SILL := 0.35
const BELT := 1.15
const EAVE := 2.88
const RED := [Color("#bc292e"), Vector2(Models.FIXED, 0)]
const YELLOW := [Color("#eac23d"), Vector2(Models.FIXED, 0)]
const FIRE := [Models.FIRE_RED, Vector2(Models.FIXED, 0)]
const AC := [Color("#d2d0c7"), Vector2(Models.FIXED, 0)]
const GLASS := [Color("#24313e"), Vector2(Models.LIT_WINDOW, 0)]
const SKY := Color("#5c6e7e")
const SIGN := [Color("#16171b"), Vector2(Models.FIXED, 0)]
const ROUTE := [Color("#ffb21e"), Vector2(Models.LIT_SIGN, 0)]
const VENT := [Color("#59616a"), Vector2(Models.FIXED, 0)]
const SHUTTER := [Color("#9ba1a5"), Vector2(Models.FIXED, 0)]
const STEEL := [Color("#c9cdd0"), Vector2(Models.FIXED, 0)]


## Same indices for both route schedules, including the tagged tractor and trailer as shape 3.
static func shapes(night: bool) -> Array[Models.Shape]:
	return [_city_bus(false, night), _city_bus(true, night), _fire_engine(), _lorry()]


## Both buses use the same street hardware and inset glass. The two bodies meet the bellows at 3.0/3.7 m.
static func _city_bus(solo: bool, night: bool) -> Models.Shape:
	var s := Models.Shape.new()
	var front := -6.0 if solo else -9.0
	var back := -front
	var first_end := back if solo else 3.0
	var route := "180" if solo else "175"
	var axles := PackedFloat32Array([-3.3, 2.6] if solo else [-6.9, 0.4])
	var doors := PackedFloat32Array([-5.0, -0.6, 4.25] if solo else [-8.0, -3.6])
	_bus_section(s, front, first_end, axles, doors, true, solo, route, night)
	if not solo:
		_bus_section(s, 3.7, back, PackedFloat32Array([7.4]), PackedFloat32Array([4.8]), false, true, route, night)
		_bellows(s)
	_bus_front(s, front, route, night)
	_bus_back(s, back, route, night)
	Body.mirrors(s, UPPER, 1.78, front + 0.20, 0.29)
	return s


## Keep the bend cover's original surfaces, finish and location so it still meets both body sections.
static func _bellows(s: Models.Shape) -> void:
	s.box(Vector3(0.0, 1.95, 3.35), Vector3(2.3, 2.1, 0.8), Models.fin(Color("#1c1d20")))
	s.box(Vector3(0.0, 0.62, 3.35), Vector3(2.3, 0.5, 0.8), Body.TRIM)
	for side: float in [-1.0, 1.0]:
		for z: float in [3.2, 3.5]:
			s.side_rect(side * 1.164, side, 0.88, 2.99, z, z + 0.045, Models.fin(Color("#34363b")))


## The glass band is recessed into each bay. Full-height doors interrupt it only on the boarding side.
static func _bus_section(s: Models.Shape, front: float, back: float, axles: PackedFloat32Array,
		doors: PackedFloat32Array, nose: bool, tail: bool, route: String, night: bool) -> void:
	Body.base(s, W, front, back, SILL, BELT, axles, 0.48, 0.33, RED)
	var z0 := front + 0.09 if nose else front
	var z1 := back - 0.09 if tail else back
	for side: float in [-1.0, 1.0]:
		var from := z0
		if side > 0.0:
			for z in doors:
				_window_bays(s, side, from, z - 0.59)
				_bus_door(s, z)
				from = z + 0.59
		_window_bays(s, side, from, z1)
		if nose:
			var sign := Body.side_face(side * (UPPER + Body.LIFT), front + 1.94, front + 2.96, 2.03, 2.43, side)
			_route_plate(s, sign, route, night)
	Body.roof(s, UPPER, z0, z1, EAVE, 2.98, 0.085, YELLOW)
	_roof_air(s, lerpf(front, back, 0.54), minf(2.8, (back - front) * 0.47))
	if not nose:
		Body.patch(s, Body.end_face(front, UPPER, BELT, EAVE, -1.0), Body.UNIT, YELLOW)
		Body.patch(s, Body.end_face(front, W - Body.CORNER.x, SILL + 0.2, BELT, -1.0), Body.UNIT, RED)
	if not tail:
		Body.patch(s, Body.end_face(back, UPPER, BELT, EAVE, 1.0), Body.UNIT, YELLOW)
		Body.patch(s, Body.end_face(back, W - Body.CORNER.x, SILL + 0.2, BELT, 1.0), Body.UNIT, RED)


static func _window_bays(s: Models.Shape, side: float, z0: float, z1: float) -> void:
	var count := maxi(1, roundi((z1 - z0) / 2.18))
	var face := Body.side_face(side * UPPER, z0, z1, BELT, EAVE, side)
	var margin := minf(0.08 / (z1 - z0), 0.08)
	var glass := Body.recess(s, face, Rect2(margin, 0.24, 1.0 - margin * 2.0, 0.62),
			YELLOW, 0.039, 0.019)
	Body.glaze(s, glass, GLASS, SKY)
	var pillar := 0.064 / (z1 - z0)
	for i in range(1, count):
		var u := float(i) / count - pillar * 0.5
		Body.patch(s, glass, Rect2(u, 0, pillar, 1), Body.TRIM, Body.LIFT)


static func _bus_door(s: Models.Shape, z: float) -> void:
	var frame := Body.side_face(UPPER, z - 0.59, z + 0.59, BELT, EAVE, 1.0)
	var leaves := Body.recess(s, frame, Rect2(0.032, 0.00, 0.936, 0.88), YELLOW, 0.027, 0.017)
	Body.patch(s, leaves, Rect2(0.46, 0, 0.08, 1), Body.DARK)
	for leaf: Rect2 in [Rect2(0, 0, 0.46, 1), Rect2(0.54, 0, 0.46, 1)]:
		var panel := Body.subface(leaves, leaf)
		var glass := Body.recess(s, panel, Rect2(0.064, 0.07, 0.872, 0.88), Body.TRIM, 0.020, 0.014)
		Body.glaze(s, glass, GLASS, SKY)
	var lower := Body.side_face(W + Body.LIFT, z - 0.55, z + 0.55, SILL + 0.08, BELT - 0.016, 1.0)
	Body.patch(s, lower, Body.UNIT, Body.DARK)
	for leaf: Rect2 in [Rect2(0.024, 0.05, 0.44, 0.92), Rect2(0.536, 0.05, 0.44, 0.92)]:
		Body.patch(s, lower, leaf, Body.TRIM, Body.LIFT)


## Separate destination glass, windscreen and intake into three calm front surfaces.
static func _bus_front(s: Models.Shape, z: float, route: String, night: bool) -> void:
	var main := z + 0.09
	var top := Body.end_face(main, UPPER, 2.54, EAVE, -1.0)
	var sign := Body.recess(s, top, Rect2(0.15, 0.10, 0.70, 0.81), YELLOW, 0.031, 0.014)
	_route_plate(s, sign, route, night)
	var screen := Body.end_face(main, UPPER, BELT, 2.54, -1.0)
	var glass := Body.recess(s, screen, Rect2(0.045, 0.045, 0.91, 0.91), YELLOW, 0.041, 0.025)
	Body.glaze(s, glass, Body.GLASS, Body.SKY)
	Body.patch(s, glass, Rect2(0.44, 0.061, 0.34, 0.029), Body.TRIM, Body.LIFT)
	var lower := Body.end_face(z, W - Body.CORNER.x, SILL + 0.2, BELT, -1.0)
	var intake := Body.recess(s, lower, Rect2(0.27, 0.26, 0.46, 0.44), RED, 0.048, 0.026)
	Body.patch(s, intake, Body.UNIT, Body.DARK)
	Body.patch(s, intake, Rect2(0.08, 0.42, 0.84, 0.15), VENT, Body.LIFT)
	Body.clusters(s, W, z, Vector2(0.76, 0.27), 0.30, true, Body.CORNER)


## A wide rear window and a lower engine hatch give the back a bus silhouette before the lamps read.
static func _bus_back(s: Models.Shape, z: float, route: String, night: bool) -> void:
	var main := z - 0.09
	var top := Body.end_face(main, UPPER, 2.51, EAVE, 1.0)
	var sign := Body.recess(s, top, Rect2(0.28, 0.11, 0.44, 0.79), YELLOW, 0.034, 0.015)
	_route_plate(s, sign, route, night)
	var rear := Body.end_face(main, UPPER, 1.75, 2.51, 1.0)
	var glass := Body.recess(s, rear, Rect2(0.085, 0.045, 0.83, 0.91), YELLOW, 0.043, 0.023)
	Body.glaze(s, glass, Body.GLASS, Body.SKY)
	Body.patch(s, glass, Rect2(0.40, 0.83, 0.20, 0.068), Body.TAIL, Body.LIFT)
	var hatch := Body.end_face(main, UPPER, BELT, 1.75, 1.0)
	var engine := Body.recess(s, hatch, Rect2(0.18, 0.13, 0.64, 0.74), YELLOW, 0.036, 0.028)
	Body.patch(s, engine, Body.UNIT, RED)
	Body.patch(s, engine, Rect2(0.075, 0.40, 0.85, 0.43), Body.DARK, Body.LIFT)
	for y: float in [0.49, 0.66]:
		Body.patch(s, engine, Rect2(0.11, y, 0.78, 0.08), VENT, Body.LIFT * 2.0)
	Body.patch(s, engine, Rect2(0.43, 0.15, 0.14, 0.085), Body.TRIM, Body.LIFT)
	var lower := Body.end_face(z, W - Body.CORNER.x, SILL + 0.2, BELT, 1.0)
	Body.patch(s, lower, Body.UNIT, RED)
	Body.patch(s, lower, Rect2(0.19, 0.68, 0.62, 0.068), Body.TRIM, Body.LIFT)
	Body.clusters(s, W, z, Vector2(0.72, 0.63), 0.185, false, Body.CORNER)
	## Above the lower skirt the upper body is inset 9 cm, so the tall lamps need a closed rear pillar.
	for side: float in [-1.0, 1.0]:
		var edge := side * (W - Body.CORNER.x)
		var inboard := edge - side * 0.28
		var a := Vector3(edge, BELT, z)
		var b := Vector3(side * W, BELT, z - Body.CORNER.y)
		var c := Vector3(side * UPPER, BELT, main)
		var d := Vector3(inboard, BELT, z)
		var up := Vector3.UP * 0.25
		s.quad(d, a, a + up, d + up, RED, Vector3.BACK)
		s.quad(a, b, b + up, a + up, RED, Vector3(side, 0, 1))
		s.quad(b, c, c + up, b + up, RED, Vector3(side, 0, -1))
		s.quad(d, d + up, d + up + Vector3.FORWARD * 0.09, d + Vector3.FORWARD * 0.09, RED, Vector3(-side, 0, 0))
		s.quad(d + up, a + up, b + up, c + up, RED, Vector3.UP)


## The four night signs use Traffic's existing N mask and lit tag. Day displays use the same type as the fleet lettering.
static func _route_plate(s: Models.Shape, face: Array, route: String, night: bool) -> void:
	Body.patch(s, face, Body.UNIT, SIGN)
	if night:
		var out: Vector3 = face[4]
		var glyph: Array[Rect2i] = []
		glyph.assign(Traffic.N_GLYPH)
		Body.glyphs(s, face, glyph, Vector2(4, 5), 0, Rect2(0.39, 0.12, 0.22, 0.76),
				ROUTE, out.x > 0.5 or out.z < -0.5)
	else:
		Body.word(s, face, route, 0.52, 0.76, ROUTE)


## One broad rooftop cooler per section, with a rake and rear vent instead of a square white lid.
static func _roof_air(s: Models.Shape, z: float, length: float) -> void:
	var points := PackedVector2Array([Vector2(z - length * 0.5, 2.963), Vector2(z - length * 0.38, 3.19),
			Vector2(z + length * 0.38, 3.19), Vector2(z + length * 0.5, 2.963)])
	var widths := PackedFloat32Array([0.79, 0.72, 0.72, 0.79])
	s.loft(points, widths, [AC, AC, AC, null], AC)
	s.pane(s.edge_face(points, widths, 2), 0.14, 0.86, 0.26, 0.73, VENT, Body.LIFT)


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
