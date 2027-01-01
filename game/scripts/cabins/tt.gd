extends RefCounted
## A round design coupe inside: a bowed leather dash, twin clock hood and bare aluminium braces.
## The passenger gets a tiny barrel cactus in an aluminium pot, complete with a pink flower.

const Cabin := preload("res://scripts/cabin.gd")
const Shape := Cabin.Models.Shape
const LOOK := {
	"pad": Color("#353339"), "trim": Cabin.SILVER, "light": Color("#c6edff"),
	"pillar": 0.055, "left_pillar": 0.042, "sill_drop": 0.055,
	"header": [0.27, 0.36, 0.39, 0.36, 0.27],
}
const LEATHER := Color("#504e54")
const DARK := Color("#252429")
const TAN := Color("#956742")
const STITCH := Color("#e5be93")
const STATIONS := [-0.43, -0.29, -0.09, 0.12, 0.32, 0.51, 0.70, 0.87, 1.05]

static func build(c: Cabin, s: Shape, paint: Color, _stripe: Color) -> void:
	c.bonnet(s, [-1.0, -0.72, 0.72, 1.0], [c.finish(paint.darkened(0.12)), c.finish(paint),
			c.finish(paint.darkened(0.12))], [0.204, 0.206, 0.206, 0.204])
	_dash(c, s)
	_clocks(c, s)
	s.xform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), c.eye + Vector3(0, -0.301, -0.712))
	_band(s, Vector3.ZERO, 0.059, 0.039, 0.112, 10, c.finish(DARK))
	s.xform = Transform3D.IDENTITY
	for x: float in [0.240, 0.339, 0.438]:
		_air(c, s, c.eye + Vector3(x, -0.267, -0.651 + _seam(x)))
	_console(c, s)
	_glovebox(c, s)
	_doors(c, s)
	_cactus(c, s, c.eye + Vector3(0.650, -0.193, -0.827))
	_mirror(c, s)

static func _bow(x: float) -> float:
	return -0.20 * pow((x - 0.12) / 0.93, 2)


## The lip bows toward the driver while the top stays flat under the boar and the pot.
static func _dash(c: Cabin, s: Shape) -> void:
	var rows: Array = []
	for x: float in STATIONS:
		var bow := _bow(x)
		rows.append([x, [-0.211, -1.06], [-0.193, -0.86], [-0.193, -0.704 + bow],
				[-0.204, -0.675 + bow], [-0.230, -0.660 + bow], [-0.269, -0.658 + bow],
				[-0.337, -0.689 + bow], [-0.343, -0.696 + bow], [-0.445, -0.753 + bow], [-0.82, -0.760 + bow]])
	c.fascia(s, rows, [c.finish(DARK), c.finish(LEATHER), c.finish(LEATHER), c.finish(TAN),
			c.finish(LOOK.pad), c.finish(DARK), c.finish(Cabin.INK), c.finish(LEATHER), c.finish(LOOK.pad)], 3)
	if c.rich:
		for i in 39:
			var x := -0.344 + i * 0.031
			var p := c.eye + Vector3(x, -0.217, -0.664 + _seam(x))
			for side: float in [-1.0, 1.0]:
				var end := p + Vector3(0.010, side * 0.005, -0.001 if side > 0 else 0.003)
				s.quad(p, end, end + Vector3.RIGHT * 0.004, p + Vector3.RIGHT * 0.004,
						c.finish(STITCH), Vector3.BACK)

static func _seam(x: float) -> float:
	for i in range(1, STATIONS.size()):
		var lo: float = STATIONS[i - 1]
		var hi: float = STATIONS[i]
		if x <= hi:
			return lerpf(_bow(lo), _bow(hi), inverse_lerp(lo, hi, x))
	return _bow(x)


## Each lobe ends on the same centre chord, so the hood reads as one moulded piece.
static func _clocks(c: Cabin, s: Shape) -> void:
	var mid := c.eye + Vector3(0, -0.137, -0.741)
	var radius := 0.075
	var offset := 0.064
	var join := asin(offset / radius)
	var steps := 16 if c.rich else 12
	for side: float in [-1.0, 1.0]:
		var hub := mid + Vector3.RIGHT * side * offset
		for i in steps:
			var a := Cabin.circle(lerpf(-join, PI + join, float(i) / steps)) * radius
			var b := Cabin.circle(lerpf(-join, PI + join, float(i + 1) / steps)) * radius
			a.x *= side
			b.x *= side
			var back := Vector3(0, -0.063, -0.148)
			var lip := Vector3.BACK * 0.016
			s.quad(hub + a + back, hub + b + back, hub + b + lip, hub + a + lip,
					c.finish(LOOK.pad), a + b)
			s.quad(hub + a + lip, hub + b + lip, hub + b * 0.89, hub + a * 0.89,
					c.finish(LOOK.pad), Vector3.BACK)
			s.tri(hub, hub + a, hub + b, c.finish(DARK), Vector3.BACK)
		c.clock(s, hub + Vector3.BACK * 0.012, 0.056, LOOK.trim, c.lamp(LOOK.light, 0.68),
				c.finish(Cabin.INK), side < 0, 10 if c.rich else 8)
	var bridge := mid + Vector3(0, -0.038, 0.010)
	c.panel(s, bridge, 0.041, 0.039, c.finish(DARK))
	for x: float in [-0.006, 0.006]:
		c.panel(s, bridge + Vector3(x, 0.010, 0.002), 0.005, 0.004, c.lamp(LOOK.light, 0.55))


## A bevel catches light around each vent. The grip cuts and vanes sit inside its rim.
static func _air(c: Cabin, s: Shape, at: Vector3) -> void:
	var silver := c.finish(LOOK.trim)
	var face := c.finish(Cabin.INK)
	var n := 16 if c.rich else 12
	for i in n:
		var a := Cabin.circle(TAU * i / n)
		var b := Cabin.circle(TAU * (i + 1) / n)
		var rim := at + Vector3.BACK * 0.010
		var well := at + Vector3.BACK * 0.003
		var seat := at + Vector3.FORWARD * 0.039
		s.quad(seat + a * 0.046, seat + b * 0.046, rim + b * 0.044, rim + a * 0.044,
				c.finish(LOOK.trim.darkened(0.22)), a + b)
		s.quad(rim + a * 0.044, rim + b * 0.044, well + b * 0.031, well + a * 0.031,
				silver, Vector3.BACK)
		s.tri(well, well + a * 0.031, well + b * 0.031, face, Vector3.BACK)
		if c.rich:
			var grip := a.lerp(b, 0.36)
			var edge := a.lerp(b, 0.51)
			var cut := rim + Vector3.BACK * 0.001
			s.quad(cut + grip * 0.043, cut + edge * 0.043,
					cut + edge * 0.037 + Vector3.FORWARD * 0.0038,
					cut + grip * 0.037 + Vector3.FORWARD * 0.0038, c.finish(LOOK.pad), Vector3.BACK)
	for i in range(-1, 2):
		c.panel(s, at + Vector3(0, i * 0.014, 0.005), 0.055 - absf(i) * 0.006, 0.004,
				c.finish(LOOK.trim.darkened(0.44)))


## The tunnel slopes up to the radio. The two braces bear on its sides.
static func _console(c: Cabin, s: Shape) -> void:
	var at := c.eye + Vector3(0.348, -0.354, -0.680)
	var slope := Basis(Vector3.RIGHT, 0.26)
	var lining := c.finish(LEATHER)
	var lower := c.finish(DARK)
	var a := at + slope * Vector3(-0.140, 0, -0.184)
	var b := at + slope * Vector3(0.140, 0, -0.184)
	var d := at + slope * Vector3(-0.105, 0, 0.184)
	var e := at + slope * Vector3(0.105, 0, 0.184)
	s.quad(a, b, e, d, c.finish(LOOK.pad), Vector3.UP)
	s.quad(a, d, d + Vector3.DOWN * 0.35, a + Vector3.DOWN * 0.35, lining, Vector3.LEFT)
	s.quad(b, e, e + Vector3.DOWN * 0.35, b + Vector3.DOWN * 0.35, lining, Vector3.RIGHT)
	c.beam(s, a, d, 0.008, c.finish(DARK))
	c.beam(s, b, e, 0.008, c.finish(DARK))
	var radio := c.eye + Vector3(0.342, -0.325, -0.694)
	s.box(radio, Vector3(0.171, 0.025, 0.043), lower)
	c.panel(s, radio + Vector3(0, 0.004, 0.022), 0.087, 0.012, c.lamp(LOOK.light, 0.20))
	for side: float in [-1.0, 1.0]:
		c.pod(s, radio + Vector3(side * 0.064, 0, 0.023), 0.012, LOOK.trim, lower, 6)
		var x := at.x + side * 0.172
		var top := Vector3(x, c.eye.y - 0.275, c.eye.z - 0.676 + _seam(x - c.eye.x))
		var foot := at + slope * Vector3(side * 0.116, -0.008, 0.09)
		c.beam(s, foot, top, 0.021, c.finish(LOOK.trim))
	var gate := at + slope * Vector3(0, 0.002, 0.036)
	s.xform = Transform3D(slope * Basis(Vector3.RIGHT, -PI * 0.5), gate)
	c.pod(s, Vector3.ZERO, 0.039, LOOK.trim, c.finish(Cabin.INK), 10)
	s.xform = Transform3D.IDENTITY
	var knob := gate.lerp(c.eye, 0.075) + Vector3.UP * 0.003
	c.beam(s, gate, knob, 0.013, c.finish(LOOK.trim))
	_band(s, knob + Vector3.DOWN * 0.015, 0.008, 0.016, 0.009, 10, lower)
	_band(s, knob + Vector3.DOWN * 0.006, 0.016, 0.018, 0.008, 10, c.finish(LOOK.trim))
	_band(s, knob + Vector3.UP * 0.002, 0.018, 0.012, 0.010, 10, lining)
	_band(s, knob + Vector3.UP * 0.012, 0.012, 0.0, 0.005, 10, lining)


## The lid follows the bend in the dash and picks up the curve of the passenger door.
static func _glovebox(c: Cabin, s: Shape) -> void:
	var outline := PackedVector2Array([Vector2(0.54, -0.330), Vector2(0.57, -0.292),
			Vector2(0.70, -0.292), Vector2(0.87, -0.292), Vector2(0.93, -0.304), Vector2(0.96, -0.348)])
	for i in range(1, outline.size()):
		var a := _lid_point(c, outline[i - 1])
		var b := _lid_point(c, outline[i])
		s.quad(a, b, b + Vector3.DOWN * 0.005, a + Vector3.DOWN * 0.005, c.finish(Cabin.INK), Vector3.BACK)
	var catch_at := _lid_point(c, Vector2(0.714, -0.322)) + Vector3.BACK * 0.002
	c.beam(s, catch_at + Vector3.LEFT * 0.029, catch_at + Vector3.RIGHT * 0.029, 0.011, c.finish(LOOK.trim))

static func _lid_point(c: Cabin, p: Vector2) -> Vector3:
	var z := -0.658 + (p.y + 0.269) * 0.46
	return c.eye + Vector3(p.x, p.y, z + _seam(p.x) + 0.002)

static func _doors(c: Cabin, s: Shape) -> void:
	for i in 2:
		var side := 1.0 if i == 0 else -1.0
		var far: Vector3 = c.sills[i][0]
		var near: Vector3 = c.sills[i][1]
		var card := Vector3(side * 0.002, -0.070, 0)
		var low := Vector3(side * 0.002, -0.64, 0)
		s.quad(far + card, near + card, near + low, far + low, c.finish(LEATHER), Vector3.RIGHT * side)
		if i == 1:
			s.quad(far, near, near + card, far + card, c.finish(LOOK.pad), Vector3.LEFT)
		var at := far.lerp(near, 0.42) + Vector3(side * 0.017, -0.104, 0)
		c.beam(s, at, near + Vector3(side * 0.025, -0.103, 0), 0.028, c.finish(LOOK.pad))
		var door := Basis(Vector3.UP, side * PI * 0.5)
		var handle := far.lerp(near, 0.43) + Vector3(side * 0.004, -0.056, 0)
		s.xform = Transform3D(door, handle)
		c.pod(s, Vector3.ZERO, 0.028, LOOK.trim, c.finish(DARK), 8)
		c.panel(s, Vector3.BACK * 0.007, 0.030, 0.007, c.finish(LOOK.trim))
		if i == 0:
			s.xform.origin = far.lerp(near, 0.33) + Vector3(0.004, -0.176, 0)
			c.pod(s, Vector3.ZERO, 0.045, LOOK.trim, c.finish(DARK), 8)
			c.pod(s, Vector3.BACK * 0.005, 0.023, LOOK.pad, c.finish(Cabin.INK), 6)
			s.xform = Transform3D(Basis(Vector3.UP, 1.24), far.lerp(near, 0.35) + Vector3(0.018, -0.060, 0))
			_air(c, s, Vector3.ZERO)
		s.xform = Transform3D.IDENTITY

static func _band(s: Shape, foot: Vector3, r0: float, r1: float, h: float, n: int, f: Array, flute := 1.0) -> void:
	for i in n:
		var a := Vector3.BACK.rotated(Vector3.UP, TAU * i / n)
		var b := Vector3.BACK.rotated(Vector3.UP, TAU * (i + 1) / n)
		a *= flute if i % 2 == 0 else 1.0
		b *= flute if i % 2 != 0 else 1.0
		var top := foot + Vector3.UP * h
		if r1 == 0.0:
			s.tri(foot + a * r0, foot + b * r0, top, f, a + b + Vector3.UP)
		else:
			s.quad(foot + a * r0, foot + b * r0, top + b * r1, top + a * r1, f, a + b + Vector3.UP)


## The ribs shade the round cactus without needing painted needles.
static func _cactus(c: Cabin, s: Shape, at: Vector3) -> void:
	_band(s, at, 0.026, 0.036, 0.037, 8, c.finish(LOOK.trim))
	_band(s, at + Vector3.UP * 0.037, 0.036, 0.033, 0.002, 8, c.finish(LOOK.trim.lightened(0.2)))
	_band(s, at + Vector3.UP * 0.039, 0.033, 0.0, -0.005, 8, c.finish(Color("#403529")))
	_band(s, at + Vector3.UP * 0.031, 0.022, 0.035, 0.033, 12, c.finish(Color("#438059")), 0.79)
	_band(s, at + Vector3.UP * 0.064, 0.035, 0.024, 0.027, 12, c.finish(Color("#48885d")), 0.79)
	_band(s, at + Vector3.UP * 0.091, 0.024, 0.0, 0.008, 12, c.finish(Color("#70ac71")), 0.79)
	for x: float in [-0.024, 0.0, 0.024]:
		var rib := at + Vector3(x, 0.069, sqrt(0.035 * 0.035 - x * x))
		s.tri(rib - Vector3.RIGHT * 0.002, rib + Vector3.RIGHT * 0.002,
				rib + Vector3(0.003, 0.006, 0.001), c.finish(Color("#aec482")), Vector3.BACK)
	var bud := at + Vector3(0.010, 0.101, 0.019)
	for i in 5:
		var a := Cabin.circle(TAU * i / 5.0)
		var t := Vector3(a.y, -a.x, 0)
		var tip := bud + a * 0.020 + Vector3.FORWARD * 0.004
		s.quad(bud, tip + t * 0.006 - a * 0.005, tip, tip - t * 0.006 - a * 0.005,
				c.finish(Color("#e57aab")), Vector3.BACK)
	c.panel(s, bud + Vector3.BACK * 0.001, 0.010, 0.009, c.finish(Color("#f8c4a2")))

static func _mirror(c: Cabin, s: Shape) -> void:
	c.mirror += Vector3(0, -0.018, 0)
	var depth := c.eye.z - c.mirror.z
	var frame := c.finish(LEATHER)
	var mid := c.mirror + Vector3.FORWARD * 0.001
	var edge := Vector3.RIGHT * depth * 0.131
	var rad := depth * 0.063
	c.panel(s, mid, edge.x * 2.0, rad * 2.0, frame)
	for side: float in [-1.0, 1.0]:
		var end := mid + edge * side
		for i in 8:
			var a := Cabin.circle(PI * i / 8) * rad
			var b := Cabin.circle(PI * (i + 1) / 8) * rad
			a.x *= side
			b.x *= side
			s.tri(end, end + a, end + b, frame, Vector3.BACK)
	c.beam(s, mid + Vector3.FORWARD * 0.009, mid + Vector3(0, 0.031, -0.049), 0.020, frame)
	c.mirror_glass(s, Vector2(0.153, 0.043))

static func wheel(c: Cabin, w: Shape) -> void:
	var n := 32 if c.rich else 24
	var crest := c.rim(w, Cabin.round_rim(n), 0.111, 0.036, LOOK.pad, [n - 2, n - 1, 0, 1], TAN)
	for angle: float in [13.0, 167.0, 270.0]:
		c.spoke(w, crest, angle, 0.032, c.finish(LOOK.trim))
	c.pod(w, Vector3.BACK * 0.022, 0.049, LOOK.pad, c.finish(LEATHER), 10)
	c.pod(w, Vector3.BACK * 0.028, 0.022, LOOK.trim, c.finish(DARK), 8)
