extends RefCounted
## Behind-lens vans, in traffic order. The loaded laweta shares the same truck and deck.

const Models := preload("res://scripts/models.gd")
const Coach := preload("res://scripts/street_taxis.gd")
const PAINT := Coach.PAINT
const PLASTIC := Coach.PLASTIC
const SEAM := Coach.SEAM
const CLEAR := Coach.CLEAR
const ALLOY := [Models.TOW_PLATFORM, Vector2(Models.FIXED, 0.0)]
const TRACK := [Color("#939a9e"), Vector2(Models.FIXED, 0.0)]
const SIDES := Coach.SIDES
## The actor material reads -32 as courier colour and -33 as its name plate.
const BAND := [Color.WHITE, Vector2(Models.FIXED, -32.0)]
const NAME := [Color.WHITE, Vector2(Models.FIXED, -33.0)]


static func shapes(_night: bool) -> Array[Models.Shape]:
	var out: Array[Models.Shape] = [_panel(), _box(), _tow(false), _tow(true)]
	return out


## The upright windowed barn doors sit between the tall brake lamp pillars.
static func _panel() -> Models.Shape:
	var s := Models.Shape.new()
	var p := Models.spec("panel van")
	p.merge({"belt_z": 2.52, "roof_z1": 2.40, "gw1": 0.895}, true)
	Coach.body(s, p, Vector2(0.68, 0.865), Vector2.ZERO, true)
	var rear := Coach.cabin(s, p, PackedFloat32Array([0.0, 0.30, 0.72, 1.0]), true, true)
	for side: float in SIDES:
		var u := 0.116 if side < 0.0 else 0.884
		for v: float in [0.15, 0.87]:
			s.pane(rear, u - 0.039, u + 0.039, v, v + 0.039, CLEAR, 0.016)
		_panel_side(s, p, side)
	_roof_bands(s, 0.83, p["roof_y"])
	return s


## The rail and sliding door run along the same side plane as the courier graphics.
static func _panel_side(s: Models.Shape, p: Dictionary, side: float) -> void:
	var x := func(y: float, lift: float) -> float:
		var rise := inverse_lerp(p["belt_y"], p["roof_y"] - 0.065, y)
		return side * (lerpf(p["W"] - 0.075, p["gw1"], rise) + lift)
	var y0 := 1.458
	var y1 := 1.942
	s.quad(Vector3(x.call(y0, 0.016), y0, -0.258), Vector3(x.call(y0, 0.016), y0, 2.51),
			Vector3(x.call(y1, 0.016), y1, 2.51), Vector3(x.call(y1, 0.016), y1, 0.015),
			NAME, Vector3(side, 0, 0))
	if side > 0.0:
		var low := 1.32
		var high := 1.367
		s.quad(Vector3(x.call(low, 0.014), low, 0.18), Vector3(x.call(low, 0.014), low, 2.32),
				Vector3(x.call(high, 0.014), high, 2.27), Vector3(x.call(high, 0.014), high, 0.18),
				SEAM, Vector3.RIGHT)
		var foot := Vector3(x.call(1.38, 0.016), 1.38, 0.21)
		var crown := Vector3(x.call(2.13, 0.016), 2.13, 0.26)
		for span: Vector2 in [Vector2(0, 0.10), Vector2(0.77, 1.0)]:
			var a := foot.lerp(crown, span.x)
			var b := foot.lerp(crown, span.y)
			s.quad(a, a + Vector3.BACK * 0.022, b + Vector3.BACK * 0.022, b, SEAM, Vector3.RIGHT)
		s.side_rect(x.call(1.408, 0.016), side, 1.39, 1.426, 0.32, 0.47, PLASTIC)
	_side_band(s, side, p["W"], 2.43)


## The short cab tucks under the box's reinforced overhang.
static func _box() -> Models.Shape:
	var s := Models.Shape.new()
	var p := Models.spec("box van")
	Coach.body(s, p, Vector2(0.70, 0.865), Vector2(0.62, 0.805), true)
	Coach.cabin(s, p, PackedFloat32Array([0.0, 1.0]), true, false, true)
	var z0 := -1.25
	var z1 := -0.36
	var tail := 2.70
	var corners := [Vector2(z0, 0.975), Vector2(z0 + 0.075, 1.045),
			Vector2(z1, 1.045), Vector2(tail - 0.075, 1.045), Vector2(tail, 0.975)]
	var lows := [2.10, 2.10, 1.079, 0.995, 0.995]
	for i in corners.size() - 1:
		_box_section(s, corners[i], corners[i + 1], lows[i], lows[i + 1] if i != 1 else 2.10, i)
	var front := [Vector3(-0.975, 2.10, z0), Vector3(0.975, 2.10, z0),
			Vector3(0.975, 2.72, z0), Vector3(-0.975, 2.72, z0), Vector3.FORWARD]
	s.pane(front, 0, 1, 0, 1, PAINT, 0.0)
	var step := [Vector3(-1.045, lows[2], z1), Vector3(1.045, lows[2], z1),
			Vector3(1.045, 2.10, z1), Vector3(-1.045, 2.10, z1), Vector3.FORWARD]
	s.pane(step, 0, 1, 0, 1, PAINT, 0.0)
	_box_doors(s, tail)
	for side: float in SIDES:
		s.side_rect(side * 1.061, side, 1.778, 2.262, -0.228, 2.55, NAME)
		_side_band(s, side, p["W"], 2.52)
	_roof_bands(s, 0.95, 2.78)
	return s


## Between the upright corner profiles, the sides and roof remain single broad panels.
static func _box_section(s: Models.Shape, a: Vector2, b: Vector2, y0: float, y1: float, i: int) -> void:
	var corner := i == 0 or i == 3
	for side: float in SIDES:
		var n := Vector3(side, 0, -1.0 if i == 0 else 1.0 if i == 3 else 0.0)
		var x0 := side * a.y
		var x1 := side * b.y
		s.quad(Vector3(x0, y0, a.x), Vector3(x1, y1, b.x), Vector3(x1, 2.72, b.x),
				Vector3(x0, 2.72, a.x), CLEAR if corner else PAINT, n)
		s.quad(Vector3(x0, 2.72, a.x), Vector3(x1, 2.72, b.x), Vector3(x1 - side * 0.052, 2.78, b.x),
				Vector3(x0 - side * 0.052, 2.78, a.x), ALLOY, n + Vector3.UP)
	s.quad(Vector3(-a.y + 0.052, 2.78, a.x), Vector3(a.y - 0.052, 2.78, a.x),
			Vector3(b.y - 0.052, 2.78, b.x), Vector3(-b.y + 0.052, 2.78, b.x), PAINT, Vector3.UP)
	s.quad(Vector3(-a.y, y0, a.x), Vector3(a.y, y0, a.x), Vector3(b.y, y1, b.x),
			Vector3(-b.y, y1, b.x), PLASTIC, Vector3.DOWN)
	if i in [0, 3]:
		var end := a if i == 0 else b
		s.quad(Vector3(-end.y, 2.72, end.x), Vector3(end.y, 2.72, end.x),
				Vector3(end.y - 0.052, 2.78, end.x), Vector3(-end.y + 0.052, 2.78, end.x), ALLOY,
				Vector3.FORWARD if i == 0 else Vector3.BACK)


## A shallow cargo-door rebate holds the lock bars, their brackets and four hinges.
static func _box_doors(s: Models.Shape, z: float) -> void:
	var rear := [Vector3(-0.975, 0.995, z), Vector3(0.975, 0.995, z),
			Vector3(0.975, 2.72, z), Vector3(-0.975, 2.72, z), Vector3.BACK]
	var frame := Coach.recess(s, rear, Rect2(0.026, 0.035, 0.948, 0.93), 0.035, ALLOY, [], false, 0.018)
	for i in 2:
		var half := Coach.subface(frame, Rect2(0.5 * i, 0, 0.5, 1))
		var door := Coach.recess(s, half, Rect2(0.018, 0.029, 0.964, 0.942), 0.022, SEAM, PAINT, false, 0.022)
		var lock := 0.79 if i == 0 else 0.21
		s.pane(door, lock - 0.025, lock + 0.025, 0.08, 0.92, ALLOY, 0.015)
		for v: float in [0.10, 0.81]:
			s.pane(door, lock - 0.066, lock + 0.066, v, v + 0.039, PLASTIC, 0.030)
			var hinge := 0.14 if i == 0 else 0.86
			s.pane(door, hinge - 0.093, hinge + 0.093, v, v + 0.047, CLEAR, 0.015)
		var latch := lock - 0.21 if i == 0 else lock
		s.pane(door, latch, latch + 0.21, 0.37, 0.416, PLASTIC, 0.030)


static func _roof_bands(s: Models.Shape, w: float, y: float) -> void:
	for span: Vector2 in [Vector2(0.15, 1.05), Vector2(1.3, 1.55)]:
		s.quad(Vector3(-w, y + 0.016, span.x), Vector3(w, y + 0.016, span.x),
				Vector3(w, y + 0.016, span.y), Vector3(-w, y + 0.016, span.y), BAND, Vector3.UP)


static func _side_band(s: Models.Shape, side: float, w: float, rear: float) -> void:
	s.side_rect(side * (w + 0.016), side, 0.765, 0.90, -1.15, rear, BAND)


## The loaded version adds the very same fixed hatch the far mesh uses, at the handoff origin.
static func _tow(loaded: bool) -> Models.Shape:
	var s := Models.Shape.new()
	var p := Models.spec("tow truck")
	Coach.body(s, p, Vector2(0.72, 0.865), Vector2.ZERO, true, false, false, false, true)
	Coach.cabin(s, p, PackedFloat32Array([0.0, 1.0]), true, false, true)
	var top := Models.TOW_LOAD_AT.y
	_platform(s, top)
	_tow_tail(s)
	_beacon(s, p)
	if loaded:
		s.xform = Transform3D(Basis.IDENTITY, Models.TOW_LOAD_AT)
		Models._tow_cargo(s, true)
		s.xform = Transform3D.IDENTITY
	return s


## The tracks are part of the deck at its handoff height. The folded ramps sit behind the
## hatch's footprint, and the headboard and kerbs hold the load in the frame.
static func _platform(s: Models.Shape, top: float) -> void:
	var z0 := -0.95
	var z1 := 3.40
	var w := 1.12
	var y0 := top - 0.14
	var edges := [-w, -0.91, -0.48, 0.48, 0.91, w]
	for i in edges.size() - 1:
		var a: float = edges[i]
		var b: float = edges[i + 1]
		s.quad(Vector3(a, top, z0), Vector3(b, top, z0), Vector3(b, top, z1), Vector3(a, top, z1),
				TRACK if i in [1, 3] else ALLOY, Vector3.UP)
	s.quad(Vector3(-w, y0, z0), Vector3(w, y0, z0), Vector3(w, y0, z1), Vector3(-w, y0, z1),
			PLASTIC, Vector3.DOWN)
	for dir: float in SIDES:
		var z := z1 if dir > 0.0 else z0
		s.quad(Vector3(-w, y0, z), Vector3(w, y0, z), Vector3(w, top, z), Vector3(-w, top, z),
				ALLOY, Vector3(0, 0, dir))
		s.side_rect(dir * w, dir, y0, top, z0, z1, ALLOY)
		s.box(Vector3(dir * 1.087, top + 0.026, (z0 + z1) * 0.5 - 0.055),
				Vector3(0.064, 0.052, z1 - z0 - 0.11), SEAM)
		s.side_rect(dir * (w + 0.014), dir, y0 + 0.044, top - 0.031, z0 + 0.12, z1 - 0.11,
				Models.fin(Models.TOW_BEACON))
		s.side_rect(dir * 1.007, dir, 0.75, 1.04, -0.98, 3.06, PLASTIC)
		s.box(Vector3(dir * 1.008, top + 0.48, z0 + 0.04), Vector3(0.082, 0.98, 0.09), SEAM)
		_ramp(s, dir, top)
	s.box(Vector3(0, top + 0.96, z0 + 0.04), Vector3(2.098, 0.072, 0.09), SEAM)
	s.box(Vector3(0, top + 0.55, z0 + 0.04), Vector3(2.00, 0.066, 0.07), SEAM)


static func _ramp(s: Models.Shape, side: float, top: float) -> void:
	s.xform = Transform3D(Basis.IDENTITY, Vector3(side * 0.82, 0, 0))
	var p := PackedVector2Array([Vector2(3.335, top - 0.012), Vector2(3.40, top + 0.004),
			Vector2(3.447, top + 0.50), Vector2(3.382, top + 0.49)])
	s.loft(p, PackedFloat32Array([0.252, 0.252, 0.219, 0.219]),
			[SEAM, ALLOY, TRACK, TRACK], ALLOY)
	var rear := s.edge_face(p, PackedFloat32Array([0.252, 0.252, 0.219, 0.219]), 1)
	for u: float in [0.18, 0.82]:
		s.pane(rear, u - 0.040, u + 0.040, 0.15, 0.82, TRACK, 0.014)
	s.xform = Transform3D.IDENTITY


## The low light bar projects just past the ramp hinges so the lamps stay visible from behind.
static func _tow_tail(s: Models.Shape) -> void:
	var lo := 0.61
	var hi := 1.055
	var z := 3.435
	var p := PackedVector2Array([Vector2(z, lo), Vector2(z, hi),
			Vector2(3.15, hi), Vector2(3.15, lo)])
	s.loft(p, PackedFloat32Array([1.03, 1.03, 1.03, 1.03]),
			[null, PLASTIC, PLASTIC, PLASTIC], PLASTIC)
	var rear := s.edge_face(p, PackedFloat32Array([1.03, 1.03, 1.03, 1.03]), 0)
	var middle := Coach.subface(rear, Rect2(0.24, 0.0, 0.52, 1))
	Coach.rear_plate(s, middle, lo + 0.155, SEAM)
	for side: float in SIDES:
		var u := 0.0 if side < 0.0 else 0.76
		var end := Coach.subface(rear, Rect2(u, 0.0, 0.24, 1))
		var lamp := Coach.recess(s, end, Rect2(0.08, 0.43, 0.84, 0.45), 0.024, PLASTIC, [], false, 0.05)
		var amber := Coach.indicator_finish(side, false, true)
		s.pane(lamp, 0.0, 1.0, 0.38, 1.0, Coach.TAIL, 0.0)
		s.pane(lamp, 0.0, 0.30, 0.0, 0.38, CLEAR, 0.0)
		s.pane(lamp, 0.30, 0.70, 0.0, 0.38, amber, 0.0)
		s.pane(lamp, 0.70, 1.0, 0.0, 0.38, Coach.TAIL, 0.0)
		s.pane(end, 0.23, 0.77, 0.17, 0.27, Coach.REFLECTOR, 0.014)


## The centre of the bar retains its yellow night emission. Its end lenses use the actor's
## amber hazard beat when a roadside tow flashes, on the same mode as the truck's indicators.
static func _beacon(s: Models.Shape, p: Dictionary) -> void:
	var z := (float(p["roof_z0"]) + float(p["roof_z1"])) * 0.5
	var y: float = p["roof_y"]
	s.box(Vector3(0, y + 0.025, z), Vector3(1.26, 0.072, 0.23), PLASTIC)
	var steady := Models.fin(Models.TOW_BEACON, Models.LIT_SIGN)
	var blink := Models.fin(Models.TOW_BEACON, Models.BLINK, 10.0)
	for side: float in SIDES:
		s.box(Vector3(side * 0.49, y + 0.10, z), Vector3(0.20, 0.095, 0.18), blink, true)
	var shell := PackedVector2Array([Vector2(z - 0.09, y + 0.0525), Vector2(z - 0.09, y + 0.1475),
			Vector2(z + 0.09, y + 0.1475), Vector2(z + 0.09, y + 0.0525)])
	s.loft(shell, PackedFloat32Array([0.39, 0.39, 0.39, 0.39]), [steady, steady, steady, null], [])
