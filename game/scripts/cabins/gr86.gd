extends RefCounted
## A garage-built drift coupe with a folded carbon dash and bolt-on controls.
## The passenger is an orange traffic cone wearing a seat belt.

const Cabin := preload("res://scripts/cabin.gd")
const Shape := Cabin.Models.Shape
const LOOK := {
	"pad": Color("#242531"), "trim": Color("#dc3534"), "light": Color("#fff5ef"),
	"pillar": 0.042, "header": [0.30, 0.40, 0.43, 0.40, 0.30],
}
const GRAPHITE := Color("#393c47")
const STEEL := Color("#939ca5")
const RUBBER := Color("#15161c")
const RED := Color("#dc3534")


static func build(c: Cabin, s: Shape, paint: Color, _stripe: Color) -> void:
	var hood := c.finish(paint.darkened(0.48))
	c.bonnet(s, [-1.0, -0.69, 0.69, 1.0], [hood, c.finish(RUBBER), hood], [0.188, 0.193, 0.193, 0.188])
	_dash(c, s)
	_instruments(c, s)
	_switches(c, s)
	_console(c, s)
	_doors(c, s)
	_cone(c, s)
	var size := c.eye.z - c.mirror.z
	s.box(c.mirror + Vector3.FORWARD * 0.006, Vector3(0.398, 0.132, 0.028) * size, c.finish(GRAPHITE), true)
	c.mirror_glass(s)


## The wide cap overhangs the recessed knees; only the bolt-on centre drops into the tunnel.
static func _dash(c: Cabin, s: Shape) -> void:
	var rows: Array = []
	for at: Vector3 in [
		Vector3(-0.60, -0.89, -0.88), Vector3(-0.30, -0.79, -0.83), Vector3(0.15, -0.754, -0.86),
		Vector3(0.47, -0.754, -0.65), Vector3(0.55, -0.79, -0.87), Vector3(0.88, -0.81, -0.90),
		Vector3(1.22, -0.89, -0.94),
	]:
		var edge := at.y
		rows.append([at.x, [-0.216, -1.02], [-0.193, -0.86], [-0.193, edge],
				[-0.211, edge + 0.029], [-0.253, edge + 0.033], [-0.285, at.z], [-0.67, at.z - 0.025]])
	c.fascia(s, rows, [c.finish(RUBBER), c.finish(GRAPHITE), c.finish(LOOK.pad), c.finish(GRAPHITE),
			c.finish(LOOK.pad), c.finish(RUBBER)], 3)
	_vent(c, s, c.eye + Vector3(-0.215, -0.232, -0.748), 0.128)
	_vent(c, s, c.eye + Vector3(0.620, -0.233, -0.761), 0.138)
	# A shallow glovebox door follows the angle under the cap.
	var a := c.eye + Vector3(0.55, -0.285, -0.868)
	var b := c.eye + Vector3(1.07, -0.285, -0.92)
	var drop := Vector3(0, -0.13, -0.007)
	s.quad(a, b, b + drop, a + drop, c.finish(LOOK.pad), Vector3.BACK)
	c.beam(s, a + drop, b + drop, 0.006, c.finish(GRAPHITE))
	c.panel(s, a.lerp(b, 0.32) + Vector3(0, -0.023, 0.004), 0.066, 0.014, c.finish(GRAPHITE))


static func _vent(c: Cabin, s: Shape, at: Vector3, width: float) -> void:
	s.box(at + Vector3.FORWARD * 0.006, Vector3(width + 0.016, 0.048, 0.024), c.finish(GRAPHITE))
	c.panel(s, at + Vector3.BACK * 0.007, width, 0.033, c.finish(RUBBER))
	for i: int in [-1, 0, 1]:
		c.panel(s, at + Vector3(0, 0.009 * i, 0.008), width - 0.014, 0.0035, c.finish(STEEL.darkened(0.35)))
	c.panel(s, at + Vector3(0.017, 0, 0.009), 0.014, 0.022, c.finish(GRAPHITE))


## The round white face stays above the rim. The small display sits on the same bracket.
static func _instruments(c: Cabin, s: Shape) -> void:
	var at := c.eye + Vector3(0, -0.145, -0.72)
	var dark := c.finish(RUBBER)
	s.box(at + Vector3(0.017, -0.067, -0.040), Vector3(0.233, 0.077, 0.068), dark)
	c.clock(s, at, 0.068, STEEL, c.finish(RUBBER), c.pale(LOOK.light), true, 12)
	var shift := at + Vector3(0, 0.069, -0.013)
	s.box(shift, Vector3(0.105, 0.020, 0.035), c.finish(LOOK.pad), true)
	for i in 5:
		c.panel(s, shift + Vector3((i - 2) * 0.018, 0, 0.018), 0.010, 0.007,
				c.lamp(RED, 0.95) if i < 2 else c.finish(RED.darkened(0.56)))
	var display := at + Vector3(0.108, -0.032, -0.009)
	s.box(display, Vector3(0.072, 0.052, 0.038), c.finish(GRAPHITE), true)
	c.panel(s, display + Vector3.BACK * 0.020, 0.060, 0.040, dark)
	var lcd := c.lamp(LOOK.light, 0.56)
	for side: float in [-1.0, 1.0]:
		var front := display + Vector3(side * 0.012, 0.002, 0.021)
		for edge: float in [-1.0, 1.0]:
			c.panel(s, front + Vector3(0, edge * 0.010, 0), 0.010, 0.0028, lcd)
			c.panel(s, front + Vector3(edge * 0.005, 0, 0), 0.0028, 0.017, lcd)
	var boost := c.eye + Vector3(-0.386, -0.172, -0.81)
	s.box(boost + Vector3(0, -0.028, -0.035), Vector3(0.057, 0.039, 0.057), dark)
	c.clock(s, boost, 0.037, GRAPHITE, c.lamp(LOOK.light, 0.48), dark, false, 8)


## Pairs of folded guards leave the toggle tips exposed; the cut-off has a broad red paddle.
static func _switches(c: Cabin, s: Shape) -> void:
	var plate := c.eye + Vector3(0.394, -0.275, -0.642)
	var left := plate + Vector3(-0.123, 0.038, 0)
	var right := left + Vector3.RIGHT * 0.246
	var back := Vector3(0, 0.009, -0.103)
	var down := Vector3.DOWN * 0.079
	s.quad(left, right, right + back, left + back, c.finish(LOOK.pad), Vector3.UP)
	s.quad(left, left + back, left + back + down, left + down, c.finish(GRAPHITE), Vector3.LEFT)
	s.quad(right, right + down, right + back + down, right + back, c.finish(LOOK.pad), Vector3.RIGHT)
	s.box(plate + Vector3.BACK * 0.007, Vector3(0.240, 0.074, 0.013), c.finish(STEEL))
	var front := plate + Vector3.BACK * 0.014
	for i in 5:
		var tip := front + Vector3(-0.081 + i * 0.032, 0, 0)
		for side: float in [-1.0, 1.0]:
			var guard := tip + Vector3.RIGHT * side * 0.010
			c.beam(s, guard + Vector3.UP * 0.015, guard + Vector3(0, -0.012, 0.019), 0.005, c.finish(GRAPHITE))
		c.panel(s, tip + Vector3.BACK * 0.001, 0.013, 0.016, c.finish(RUBBER))
		c.beam(s, tip, tip + Vector3(0, 0.013, 0.023), 0.008, c.finish(STEEL.lightened(0.32)))
	var kill := front + Vector3(0.084, 0, 0.003)
	c.pod(s, kill, 0.019, RUBBER, c.finish(RED), 6)
	s.box(kill + Vector3.BACK * 0.010, Vector3(0.028, 0.010, 0.018), c.finish(RED))
	for x: float in [-0.108, 0.108]:
		for y: float in [-0.026, 0.026]:
			var bolt := front + Vector3(x, y, 0.001)
			c.panel(s, bolt, 0.009, 0.009, c.finish(GRAPHITE))
			if c.rich:
				c.panel(s, bolt + Vector3.BACK * 0.001, 0.006, 0.002, c.finish(STEEL))


## A folded tunnel ties both levers back to the dash.
static func _console(c: Cabin, s: Shape) -> void:
	var mid := c.eye + Vector3(0.347, -0.41, -0.53)
	var a := mid + Vector3(-0.13, 0.082, -0.19)
	var b := a + Vector3.RIGHT * 0.25
	var d := mid + Vector3(-0.10, -0.020, 0.19)
	var e := d + Vector3.RIGHT * 0.23
	s.quad(a, b, e, d, c.finish(GRAPHITE), Vector3.UP)
	s.quad(d, a, a + Vector3.DOWN * 0.28, d + Vector3.DOWN * 0.28, c.finish(LOOK.pad), Vector3.LEFT)
	s.quad(b, e, e + Vector3.DOWN * 0.28, b + Vector3.DOWN * 0.28, c.finish(LOOK.pad), Vector3.RIGHT)
	var brake := c.eye + Vector3(0.231, -0.377, -0.539)
	var grip := brake + Vector3(-0.030, 0.170, 0.036)
	s.box(brake + Vector3.DOWN * 0.010, Vector3(0.046, 0.045, 0.083), c.finish(RUBBER))
	c.beam(s, brake, grip, 0.019, c.finish(STEEL))
	s.box(grip + Vector3(0.004, -0.016, -0.003), Vector3(0.030, 0.060, 0.030), c.finish(RED), true)
	if c.rich:
		s.box(grip + Vector3(0.004, -0.039, -0.003), Vector3(0.032, 0.010, 0.032), c.finish(RED.darkened(0.28)), true)
	var gear := c.eye + Vector3(0.353, -0.308, -0.53)
	s.box(gear + Vector3(0, -0.076, -0.012), Vector3(0.064, 0.031, 0.064), c.finish(RUBBER))
	c.beam(s, gear + Vector3(0, -0.067, -0.012), gear + Vector3(0, 0.024, 0.01), 0.014, c.finish(STEEL))
	var crown := gear + Vector3(0, 0.036, 0.010)
	for i in 6:
		var u := Vector3.BACK.rotated(Vector3.UP, TAU * i / 6.0)
		var v := Vector3.BACK.rotated(Vector3.UP, TAU * (i + 1) / 6.0)
		var shoulder := crown + Vector3.DOWN * 0.010
		var neck := crown + Vector3.DOWN * 0.045
		s.quad(neck + u * 0.012, neck + v * 0.012, shoulder + v * 0.024, shoulder + u * 0.024,
				c.finish(GRAPHITE), u + v)
		s.quad(shoulder + u * 0.024, shoulder + v * 0.024, crown + v * 0.016, crown + u * 0.016,
				c.finish(GRAPHITE), u + v + Vector3.UP)
		s.tri(crown, crown + u * 0.016, crown + v * 0.016, c.finish(STEEL), Vector3.UP)


## Pull loops and armrests are fixed to the cards. The passenger cage mounts low outboard.
static func _doors(c: Cabin, s: Shape) -> void:
	for i in 2:
		var side := 2.0 * i - 1.0
		var far := c.sills[i][0]
		var near := c.sills[i][1]
		var drop := Vector3.DOWN * 0.68
		if i == 1:
			s.quad(far, near, near + drop, far + drop, c.finish(LOOK.pad), Vector3.LEFT)
		var inset := Vector3(-side * 0.009, -0.053, 0)
		var a := far.lerp(near, 0.14) + inset
		var b := far.lerp(near, 0.71) + inset
		var lower := Vector3(-side * 0.014, -0.118, 0)
		s.quad(a, b, b + lower, a + lower, c.finish(GRAPHITE), -side * Vector3.RIGHT)
		c.beam(s, a + lower, b + lower, 0.030, c.finish(RUBBER))
		var lug := a.lerp(b, 0.09) + Vector3(-side * 0.010, -0.044, 0)
		var loop: Array[Vector3] = [
			lug, lug + Vector3(-side * 0.048, 0, 0.078), lug + Vector3(-side * 0.081, -0.016, 0.065),
			lug + Vector3(-side * 0.055, -0.032, 0.030), lug + Vector3(0, -0.029, -0.004),
		]
		for j in loop.size() - 1:
			c.beam(s, loop[j], loop[j + 1], 0.013, c.finish(RED if j < 2 else RED.darkened(0.15)))
		if c.rich:
			s.box(lug + Vector3(0, -0.013, 0), Vector3(0.016, 0.050, 0.032), c.finish(GRAPHITE))
	var foot := c.sills[1][0] + Vector3(-0.033, -0.16, 0.064)
	var roof := Vector3(c.glass_high.x - 0.031, c.glass_high.y, c.glass_high.z + 0.041)
	var bar := c.finish(STEEL.darkened(0.34))
	c.beam(s, roof, foot, 0.033, bar)
	c.beam(s, foot, c.sills[1][1] + Vector3(-0.042, -0.37, 0), 0.036, bar)


## Six flat sides make the bands readable. The black belt crosses the cone and goes under its base.
static func _cone(c: Cabin, s: Shape) -> void:
	var at := c.eye + Vector3(0.557, -0.415, -0.567)
	var orange := c.finish(Color("#ff8738"))
	var white := c.finish(LOOK.light)
	s.box(at + Vector3.DOWN * 0.036, Vector3(0.245, 0.051, 0.263), c.finish(LOOK.pad))
	s.box(at + Vector3.DOWN * 0.009, Vector3(0.180, 0.019, 0.177), orange)
	var rings: Array[Vector2] = [
		Vector2(0, 0.076), Vector2(0.137, 0.053), Vector2(0.184, 0.044),
		Vector2(0.218, 0.037), Vector2(0.260, 0.028), Vector2(0.326, 0.012),
	]
	var top := at + Vector3(-0.022, rings[-1].x, -0.010)
	for i in 6:
		var a := Vector3.BACK.rotated(Vector3.UP, TAU * (i + 0.5) / 6.0)
		var b := Vector3.BACK.rotated(Vector3.UP, TAU * (i + 1.5) / 6.0)
		for j in rings.size() - 1:
			var low := at.lerp(top, rings[j].x / rings[-1].x)
			var high := at.lerp(top, rings[j + 1].x / rings[-1].x)
			s.quad(low + a * rings[j].y, low + b * rings[j].y,
					high + b * rings[j + 1].y, high + a * rings[j + 1].y,
					white if j in [1, 3] else orange, a + b)
		s.tri(top, top + a * rings[-1].y, top + b * rings[-1].y, orange, Vector3.UP)
	var belt: Array[Vector3] = [
		at + Vector3(-0.109, -0.017, 0.067), at + Vector3(-0.080, 0.092, 0.015),
		at + Vector3(-0.045, 0.166, 0.036), at + Vector3(-0.019, 0.201, 0.040),
		at + Vector3(0.008, 0.237, 0.027), at + Vector3(0.093, 0.264, -0.020),
	]
	c.beam(s, at + Vector3(0.104, -0.025, -0.048), belt[-1], 0.025, c.finish(LOOK.pad))
	var edge := Vector3(0.012, -0.009, 0)
	for i in belt.size() - 1:
		s.quad(belt[i] - edge, belt[i] + edge, belt[i + 1] + edge, belt[i + 1] - edge, c.finish(RUBBER), Vector3.BACK)
	var buckle := belt[1] + Vector3.BACK * 0.005
	s.box(buckle, Vector3(0.031, 0.032, 0.012), c.finish(GRAPHITE))
	c.panel(s, buckle + Vector3.BACK * 0.007, 0.016, 0.011, c.finish(RED))


static func wheel(c: Cabin, w: Shape) -> void:
	var count := 32 if c.rich else 24
	var rim := c.rim(w, Cabin.round_rim(count, 0.99, 0.64), 0.159, 0.029, GRAPHITE, [0, count - 1], RED)
	for angle: float in [6.0, 174.0, 270.0]:
		c.spoke(w, rim, angle, 0.035, c.finish(GRAPHITE))
		if c.rich:
			c.spoke(w, rim, angle, 0.010, c.finish(STEEL.darkened(0.32)), 0.019, 0.77)
	w.box(Vector3.ZERO, Vector3(0.103, 0.082, 0.058), c.finish(LOOK.pad), true)
	c.pod(w, Vector3.BACK * 0.030, 0.037, GRAPHITE, c.finish(RUBBER), 8)
	c.panel(w, Vector3.BACK * 0.035, 0.024, 0.007, c.finish(RED))
