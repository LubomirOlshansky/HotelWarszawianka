extends RefCounted
## A cherry and cream land yacht with a jukebox dash, a jet on the bonnet and pink fuzzy dice under the mirror.

const Cabin := preload("res://scripts/cabin.gd")
const Shape := Cabin.Models.Shape
const CHROME := Color("#e0e7ea")
const CREAM := Color("#f1d9ac")
const CHERRY := Color("#9d304b")
const WINE := Color("#702238")
const LOOK := {
	"pad": WINE, "trim": CREAM, "light": Color("#f6df98"),
	"pillar": 0.047, "header": [0.31, 0.385, 0.385, 0.385, 0.31],
}

static func build(c: Cabin, s: Shape, paint: Color, _stripe: Color) -> void:
	_windscreen_trim(c, s)
	_bonnet(c, s, paint)
	_dash(c, s)
	_speedometer(c, s)
	_fittings(c, s)
	_column(c, s)
	_doors(c, s)
	var depth := c.eye.z - c.mirror.z
	var mount := c.mirror + Vector3(0, 0.017, -0.019)
	c.beam(s, mount, mount + Vector3(0, 0.048, -0.027), 0.012, c.finish(CHROME.darkened(0.25)))
	s.box(c.mirror + Vector3.FORWARD * 0.014, Vector3(0.396, 0.140, 0.052) * depth, c.finish(CHROME.darkened(0.29)), true)
	c.panel(s, c.mirror + Vector3.FORWARD * 0.0015, depth * 0.390, depth * 0.133, c.finish(CHROME))
	c.mirror_glass(s, Vector2(0.181, 0.053))


## One ribbon turns down both pillars so the bright edge has no exposed ends at the roof.
static func _windscreen_trim(c: Cabin, s: Shape) -> void:
	var edge := c.glass_opening
	var high := c.glass_high
	var foot := c.glass_low + Vector3(-0.039, 0, 0.039)
	var left := edge[0].lerp(edge[1], inverse_lerp(edge[0].x, edge[1].x, -high.x + 0.037))
	var points := PackedVector3Array([foot * Vector3(-1, 1, 1), left, edge[1], edge[3], edge[4],
			Vector3(high.x - 0.037, edge[4].y, edge[4].z), foot])
	for i in range(1, points.size() - 1):
		points[i] = Vector3(points[i].x, minf(points[i].y - 0.009, high.y - 0.018), points[i].z + 0.026)
	var side := Vector3.ZERO
	for i in points.size():
		var along := points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]
		var half := Vector3(-along.y, along.x, 0).normalized() * 0.0055
		if i > 0:
			s.quad(points[i - 1] - side, points[i] - half, points[i] + half, points[i - 1] + side, c.finish(CHROME), Vector3.BACK)
		side = half


## The padded crown sweeps toward the driver at the ends; the cream band dips into a waterfall in the middle.
static func _dash(c: Cabin, s: Shape) -> void:
	var rows: Array = []
	for station: Vector4 in [
			Vector4(-0.56, -0.654, -0.187, -0.318), Vector4(-0.42, -0.677, -0.167, -0.331),
			Vector4(-0.25, -0.727, -0.175, -0.346), Vector4(-0.18, -0.753, -0.185, -0.349),
			Vector4(0.17, -0.753, -0.193, -0.349), Vector4(0.32, -0.750, -0.193, -0.369),
			Vector4(0.55, -0.716, -0.185, -0.378), Vector4(0.64, -0.749, -0.176, -0.352),
			Vector4(0.96, -0.749, -0.172, -0.352), Vector4(1.12, -0.698, -0.176, -0.333),
			Vector4(1.33, -0.656, -0.199, -0.313)]:
		var z := station.y
		var top := station.z
		var bottom := station.w
		rows.append([station.x, [-0.209, -1.018], [-0.193, -0.86], [-0.193, -0.74],
				[top, minf(-0.734, z - 0.021)], [top - 0.013, z + 0.010], [top - 0.037, z + 0.022],
				[top - 0.047, z + 0.024], [bottom + 0.017, z + 0.028], [bottom + 0.009, z + 0.030],
				[bottom, z + 0.026], [bottom - 0.031, z - 0.014], [-0.85, z - 0.062]])
	c.fascia(s, rows, [c.finish(WINE), c.finish(CHERRY), c.finish(CHERRY), c.finish(CHERRY.lightened(0.10)),
			c.finish(CHERRY), c.finish(CHROME), c.finish(CREAM), c.finish(CHROME),
			c.finish(CHROME.darkened(0.35)), c.finish(WINE), c.finish(WINE.darkened(0.39))], 4)


## The metal eyebrow crowns the strip and shades the amber scale like a jukebox.
static func _speedometer(c: Cabin, s: Shape) -> void:
	var dial := c.eye + Vector3(-0.026, -0.124, -0.751)  # left of the middle: the boar needs the passenger end
	var edge := PackedVector2Array([Vector2(-0.172, -0.044), Vector2(-0.172, -0.022),
			Vector2(-0.106, 0.038), Vector2(-0.080, 0.057), Vector2(0.080, 0.057), Vector2(0.106, 0.038),
			Vector2(0.172, -0.022), Vector2(0.172, -0.044), Vector2(0.144, -0.059), Vector2(-0.144, -0.059)])
	for i in edge.size():
		var a := Vector3(edge[i].x, edge[i].y, 0)
		var b := Vector3(edge[(i + 1) % edge.size()].x, edge[(i + 1) % edge.size()].y, 0)
		var back := Vector3(0, -0.080, -0.107)
		var inset_a := Vector3(a.x * 0.92, a.y * 0.83, -0.004)
		var inset_b := Vector3(b.x * 0.92, b.y * 0.83, -0.004)
		s.quad(dial + a, dial + b, dial + b * 0.93 + back, dial + a * 0.93 + back,
				c.finish(CHERRY), (a + b).normalized())
		s.quad(dial + a, dial + b, dial + inset_b, dial + inset_a,
				c.finish(CHROME if i < 7 else CHROME.darkened(0.30)), Vector3.BACK)
		s.tri(dial + Vector3.FORWARD * 0.004, dial + inset_a, dial + inset_b, c.finish(Cabin.INK), Vector3.BACK)
	var ticks := 24 if c.rich else 12
	for i in ticks + 1:
		var x := lerpf(-0.112, 0.112, float(i) / ticks)
		var major := i % (ticks / 6) == 0
		c.panel(s, dial + Vector3(x, 0.001, 0), 0.0038, 0.027 if major else 0.012, c.lamp(LOOK.light, 0.96))
	c.panel(s, dial + Vector3(0, -0.019, 0), 0.290, 0.003, c.lamp(LOOK.light, 0.8))
	for i in 3:
		c.panel(s, dial + Vector3((i - 1) * 0.014, -0.036, 0), 0.009, 0.005,
				c.lamp(Cabin.RED if i == 0 else LOOK.light, 0.72))
	c.strip_hand(dial, 0.112, 0.315, 0.100, 0.033)


static func _fittings(c: Cabin, s: Shape) -> void:
	var ink := c.finish(Cabin.INK)
	var silver := c.finish(CHROME)
	var grille := c.eye + Vector3(0.454, -0.254, -0.682)
	s.box(grille + Vector3.FORWARD * 0.012, Vector3(0.222, 0.076, 0.03), silver)
	c.panel(s, grille + Vector3.BACK * 0.004, 0.205, 0.064, ink)
	var bars := 15 if c.rich else 9
	for i in bars:
		var x := lerpf(-0.094, 0.094, float(i) / (bars - 1))
		c.panel(s, grille + Vector3(x, 0, 0.005), 0.0045, 0.061 - absf(x) * 0.20, silver)
	var radio := grille + Vector3(0, -0.075, 0.008)
	s.box(radio + Vector3.FORWARD * 0.017, Vector3(0.222, 0.066, 0.035), silver)
	c.panel(s, radio + Vector3.BACK * 0.002, 0.203, 0.055, ink)
	c.panel(s, radio + Vector3(0, 0.014, 0.003), 0.121, 0.010, c.lamp(LOOK.light, 0.54))
	for i in 5:
		s.box(radio + Vector3((i - 2) * 0.024, -0.012, 0.005), Vector3(0.019, 0.012, 0.012), c.finish(CREAM))
	for side: float in [-1, 1]:
		c.pod(s, radio + Vector3(side * 0.083, 0, 0.009), 0.013, CHROME, c.finish(WINE), 6)
	for vent: Vector3 in [Vector3(-0.345, -0.275, -0.658), Vector3(1.038, -0.274, -0.692)]:
		c.panel(s, c.eye + vent - Vector3.BACK * 0.001, 0.114, 0.071, silver)
		c.slats(s, c.eye + vent, 0.105, CHROME)
	var glove := c.eye + Vector3(0.775, -0.288, -0.719)
	c.panel(s, glove, 0.251, 0.086, c.finish(CREAM.darkened(0.55)))
	c.panel(s, glove + Vector3.BACK * 0.001, 0.244, 0.079, c.finish(CREAM.darkened(0.09)))
	c.clock(s, glove + Vector3(0.008, 0, 0.010), 0.036, CHROME, c.lamp(LOOK.light, 0.60), ink, false, 10)
	s.box(glove + Vector3(-0.073, 0.022, 0.006), Vector3(0.041, 0.012, 0.011), silver)


## The selector starts at the fixed column ahead of the wheel, above a broad transmission hump.
static func _column(c: Cabin, s: Shape) -> void:
	var column := c.eye + Vector3(0, -0.303, -0.626)
	var root := column + Vector3(0, -0.016, -0.131)
	for i in 10:
		var a := Cabin.circle(TAU * i / 10.0)
		var b := Cabin.circle(TAU * (i + 1) / 10.0)
		s.quad(root + a * 0.051, root + b * 0.051, column + b * 0.036, column + a * 0.036,
				c.finish(WINE), a + b)
	var bend := column + Vector3(0.167, 0.041, 0.013)
	var knob := column + Vector3(0.251, 0.055, 0.047)
	c.beam(s, column + Vector3(0.035, 0.019, 0), bend, 0.011, c.finish(CHROME))
	c.beam(s, bend - Vector3.RIGHT * 0.003, knob, 0.010, c.finish(CHROME))
	for i in 8:
		var a := Cabin.circle(TAU * i / 8.0) * 0.020
		var b := Cabin.circle(TAU * (i + 1) / 8.0) * 0.020
		s.quad(knob + a * 0.64 + Vector3.FORWARD * 0.015, knob + b * 0.64 + Vector3.FORWARD * 0.015,
				knob + b, knob + a, c.finish(CHERRY), a + b)
		s.tri(knob + a, knob + b, knob + Vector3.BACK * 0.010, c.finish(CHERRY.lightened(0.10)), a + b + Vector3.BACK * 0.026)
	var console := c.eye + Vector3(0.455, -0.506, -0.649)
	s.box(console + Vector3.FORWARD * 0.040, Vector3(0.243, 0.274, 0.300), c.finish(WINE.darkened(0.25)))
	s.box(console + Vector3.UP * 0.095, Vector3(0.175, 0.083, 0.172), c.finish(CHERRY))
	c.panel(s, console + Vector3(0, 0.095, 0.087), 0.130, 0.037, c.finish(CHROME.darkened(0.24)))


## The padded roll and the chrome piping continue along the doors.
static func _doors(c: Cabin, s: Shape) -> void:
	for i in 2:
		var inside := Vector3.RIGHT if i == 0 else Vector3.LEFT
		var far: Vector3 = c.sills[i][0]
		var near: Vector3 = c.sills[i][1]
		var a := far.lerp(near, 0.35) + inside * 0.036 + Vector3.UP * 0.041
		var b := near + inside * 0.036 + Vector3.DOWN * 0.062
		s.quad(far, near, b, a, c.finish(CHERRY), Vector3.UP + inside)
		s.quad(a, b, b + Vector3.DOWN * 0.097, a + Vector3.DOWN * 0.097, c.finish(CREAM), inside)
		s.quad(a + Vector3.DOWN * 0.097, b + Vector3.DOWN * 0.097, b + Vector3.DOWN * 0.63,
				a + Vector3.DOWN * 0.63, c.finish(WINE), inside)
		c.beam(s, a + inside * 0.003, b + inside * 0.003, 0.009, c.finish(CHROME))
		var pull := a.lerp(b, 0.12) + inside * 0.014 + Vector3.DOWN * 0.051
		c.beam(s, pull - Vector3.BACK * 0.036, pull + Vector3.BACK * 0.07, 0.012, c.finish(CHROME))
		c.beam(s, pull - Vector3.BACK * 0.036, pull - Vector3.BACK * 0.036 - inside * 0.018, 0.012, c.finish(CHROME))
		c.beam(s, pull + Vector3.BACK * 0.07, pull + Vector3.BACK * 0.07 - inside * 0.018, 0.012, c.finish(CHROME))
		s.box(pull + inside * 0.012 + Vector3(0, -0.073, -0.035), Vector3(0.060, 0.036, 0.190), c.finish(CHERRY))


## The rocket's pedestal straddles the bonnet shoulder at the nose section.
static func _bonnet(c: Cabin, s: Shape, paint: Color) -> void:
	c.bonnet(s, [-1.0, -0.80, -0.20, 0.20, 0.80, 1.0], [c.finish(paint.darkened(0.19)), c.finish(paint),
			c.finish(paint.lightened(0.19)), c.finish(paint), c.finish(paint.darkened(0.19))],
			[0.203, 0.169, 0.166, 0.166, 0.169, 0.203])
	var nose: Array = Cabin.Models.SCULPT.player_kadilak.lower[1]
	var foot := Vector3(0.80 * float(nose[4]), c.eye.y - (c.eye.z - float(nose[0])) * 0.169, nose[0])
	s.box(foot + Vector3.UP * 0.004, Vector3(0.052, 0.032, 0.074), c.finish(CHROME.darkened(0.23)))
	c.beam(s, foot, foot + Vector3(0, 0.087, 0.020), 0.028, c.finish(CHROME.darkened(0.23)))
	var tail := foot + Vector3(0, 0.073, 0.113)
	var tip := foot + Vector3(0, 0.126, -0.160)
	var waist := foot + Vector3(0, 0.096, 0.009)
	for i in 4:
		var a := Cabin.circle(TAU * (i + 0.5) / 4.0) * 0.040
		var b := Cabin.circle(TAU * (i + 1.5) / 4.0) * 0.040
		s.quad(tail + a * 0.65, tail + b * 0.65, waist + b, waist + a, c.finish(CHROME), a + b)
		s.tri(waist + a, waist + b, tip, c.finish(CHROME), a + b)
		s.tri(tail + a * 0.65, tail + b * 0.65, tail + Vector3.FORWARD * 0.005,
				c.finish(CHROME.darkened(0.48)), Vector3.BACK)
	for side: float in [-1, 1]:
		s.tri(waist, tail + Vector3(side * 0.121, 0.008, -0.021), tail, c.finish(CHROME), Vector3.UP)
		s.tri(waist + Vector3.UP * 0.018, tail + Vector3.UP * 0.075, tail + Vector3.UP * 0.016,
				c.finish(CHROME), Vector3.RIGHT * side)


static func wheel(c: Cabin, w: Shape) -> void:
	var crest := c.rim(w, Cabin.round_rim(40 if c.rich else 24), 0.214, 0.018, CREAM.lightened(0.42))
	for angle: float in [-9.0, 189.0]:
		c.spoke(w, crest, angle, 0.027, c.finish(CREAM))
		c.spoke(w, crest, angle, 0.008, c.finish(CHROME), 0.015, 0.88)
	var steps := 18 if c.rich else 10
	for i in steps:
		var a := Cabin.circle(PI * (0.5 + float(i) / steps)) * Vector3(1, 0.67, 0)
		var b := Cabin.circle(PI * (0.5 + float(i + 1) / steps)) * Vector3(1, 0.67, 0)
		var offset := Vector3(0, -0.016, 0.021)
		w.quad(offset + a * 0.164, offset + b * 0.164, offset + b * 0.156, offset + a * 0.156,
				c.finish(CHROME), Vector3.BACK)
		w.quad(offset + a * 0.156, offset + b * 0.156, offset + b * 0.151, offset + a * 0.151,
				c.finish(CHROME.darkened(0.26)), Vector3.BACK)
	w.box(Vector3.BACK * 0.011, Vector3(0.137, 0.069, 0.035), c.finish(CREAM))
	c.pod(w, Vector3.BACK * 0.034, 0.034, CHROME, c.finish(WINE), 10)
	c.panel(w, Vector3.BACK * 0.040, 0.037, 0.008, c.finish(CHROME))


static func charm(c: Cabin, h: Shape) -> void:
	for side: float in [-1, 1]:
		var at := Vector3(side * 0.031, -0.092 - side * 0.024, 0)
		var tilt := Basis.from_euler(Vector3(-0.12, -0.30 + side * 0.11, side * 0.21))
		var top := Vector3(side * 0.022, 0.004, 0)
		var end := at + tilt * (Vector3.UP * 0.018)
		var hem := Vector3.RIGHT * 0.0011
		h.quad(top - hem, top + hem, end + hem, end - hem, c.finish(CREAM), Vector3.BACK)
		_die(c, h, at, tilt, side < 0)


static func _die(c: Cabin, h: Shape, at: Vector3, tilt: Basis, five: bool) -> void:
	var axes: Array[Vector3] = [tilt.x, tilt.y, tilt.z]
	for i in 3:
		for sign_value: float in [-1, 1]:
			var n := axes[i] * sign_value
			var u := axes[(i + 1) % 3]
			var v := axes[(i + 2) % 3]
			var face := at + n * 0.019
			h.quad(face + (u + v) * 0.014, face + (u - v) * 0.014, face - (u + v) * 0.014,
					face + (v - u) * 0.014, c.finish(Color("#ee75ad")), n)
			for edge_sign: float in [-1, 1]:
				var a := n * 0.019 + u * edge_sign * 0.014
				var b := n * 0.014 + u * edge_sign * 0.019
				h.quad(at + a + v * 0.014, at + a - v * 0.014, at + b - v * 0.014, at + b + v * 0.014,
						c.finish(Color("#d9679b")), a + b)
			var dots: Array[Vector2] = []
			if sign_value > 0 and i == 2:
				dots = [Vector2(-1, -1), Vector2.ZERO, Vector2(1, 1)]
				if five:
					dots.append_array([Vector2(-1, 1), Vector2(1, -1)])
			elif sign_value < 0 and i == 0:
				dots.append(Vector2.ZERO)
			for dot: Vector2 in dots:
				var pip := face + (u * dot.x + v * dot.y) * 0.008 + n * 0.0003
				h.quad(pip + u * 0.0037, pip + v * 0.0037, pip - u * 0.0037, pip - v * 0.0037, c.finish(Color.WHITE), n)
	for x: float in [-1, 1]:
		for y: float in [-1, 1]:
			for z: float in [-1, 1]:
				var corner := at + tilt * Vector3(x, y, z) * 0.014
				h.tri(corner + axes[0] * x * 0.005, corner + axes[1] * y * 0.005, corner + axes[2] * z * 0.005,
						c.finish(Color("#d9679b")), corner - at)
