extends RefCounted
## An anthracite sports saloon with the radio and heater turned toward the driver.
## The indicator stalk has sat untouched long enough to collect a web, a spider and its original price tag.

const Cabin := preload("res://scripts/cabin.gd")
const Shape := Cabin.Models.Shape
const LOOK := {
	"pad": Color("#32303a"), "trim": Color("#548bff"), "light": Color("#ffa340"),
	"pillar": 0.046, "left_pillar": 0.038, "header": [0.36, 0.38, 0.40, 0.40, 0.36],
}
const TOP := Color("#484852")
const UPPER := Color("#5b5b65")
const LOWER := Color("#24252d")
const DARK := Cabin.INK
const SATIN := Color("#3f62a5")
const STITCHES: Array[Color] = [Color("#78c9f4"), Color("#3655ac"), Color("#e55259")]

static func build(c: Cabin, s: Shape, _paint: Color, _stripe: Color) -> void:
	var bonnet := c.finish(Color("#a3abb6"))
	c.bonnet(s, [-1.0, -0.66, -0.46, -0.42, -0.36, 1.0],
			[bonnet, c.finish(STITCHES[1]), bonnet, c.finish(STITCHES[0]), bonnet],
			[0.234, 0.22, 0.22, 0.22, 0.22, 0.234])
	_dash(c, s)
	_clocks(c, s)
	_stack(c, s)
	_gear(c, s)
	_door(c, s)
	_column(c, s)
	_indicator(c, s)
	var depth := c.eye.z - c.mirror.z
	c.beam(s, c.mirror + Vector3(0, 0.012, -0.015), c.mirror + Vector3(0, 0.082, -0.05), 0.021, c.finish(DARK))
	s.box(c.mirror + Vector3.FORWARD * 0.009, Vector3(0.401 * depth, 0.13 * depth, 0.016), c.finish(LOWER), true)
	c.mirror_glass(s)

## The shelf holds its height over the toy. The knee panel folds away under the passenger's blue trim.
static func _dash(c: Cabin, s: Shape) -> void:
	var rows: Array = [
		[-0.60, [-0.208, -1.015], [-0.193, -0.86], [-0.201, -0.719], [-0.237, -0.675], [-0.253, -0.673], [-0.371, -0.652], [-0.49, -0.76], [-0.82, -0.76]],
		[-0.22, [-0.207, -1.015], [-0.193, -0.86], [-0.193, -0.752], [-0.234, -0.71], [-0.25, -0.705], [-0.363, -0.662], [-0.49, -0.765], [-0.82, -0.765]],
		[0.16, [-0.207, -1.015], [-0.193, -0.86], [-0.193, -0.74], [-0.228, -0.68], [-0.245, -0.676], [-0.346, -0.658], [-0.48, -0.73], [-0.82, -0.73]],
		[0.34, [-0.207, -1.015], [-0.193, -0.86], [-0.193, -0.74], [-0.222, -0.66], [-0.238, -0.66], [-0.35, -0.69], [-0.49, -0.81], [-0.82, -0.81]],
		[0.53, [-0.21, -1.015], [-0.199, -0.86], [-0.203, -0.787], [-0.235, -0.771], [-0.252, -0.77], [-0.372, -0.788], [-0.49, -0.87], [-0.82, -0.87]],
		[0.62, [-0.211, -1.015], [-0.199, -0.86], [-0.203, -0.791], [-0.235, -0.771], [-0.252, -0.77], [-0.372, -0.788], [-0.49, -0.87], [-0.82, -0.87]],
		[0.95, [-0.214, -1.015], [-0.199, -0.86], [-0.203, -0.8], [-0.235, -0.771], [-0.252, -0.77], [-0.372, -0.788], [-0.49, -0.87], [-0.82, -0.87]],
		[1.3, [-0.226, -1.015], [-0.219, -0.86], [-0.226, -0.804], [-0.251, -0.767], [-0.266, -0.761], [-0.374, -0.777], [-0.49, -0.87], [-0.82, -0.87]],
	]
	var surfaces := [c.finish(TOP), c.finish(UPPER), c.finish(TOP), c.finish(SATIN),
			c.finish(LOOK.pad), c.finish(LOWER), c.finish(LOWER)]
	c.fascia(s, rows.slice(0, 3), surfaces)
	c.fascia(s, rows.slice(5), surfaces)
	surfaces[3] = c.finish(LOOK.pad)
	c.fascia(s, rows.slice(2, 6), surfaces)
	s.xform = Transform3D(Basis(Vector3.UP, 0.10) * Basis(Vector3.RIGHT, -0.19), c.eye + Vector3(-0.383, -0.284, -0.665))
	_vents(c, s, 0.087, 0.044, false)
	var lights := Vector3(0.014, -0.058, 0.005)
	c.pod(s, lights, 0.018, LOWER, c.finish(DARK), 6)
	c.panel(s, lights + Vector3.BACK * 0.006, 0.004, 0.014, c.finish(TOP.lightened(0.40)))
	s.xform = Transform3D(Basis(Vector3.RIGHT, 0.15), c.eye + Vector3(0.709, -0.313, -0.778))
	s.box(Vector3.FORWARD * 0.006, Vector3(0.309, 0.094, 0.025), c.finish(TOP), true)
	c.panel(s, Vector3.BACK * 0.007, 0.302, 0.085, c.finish(DARK))
	c.panel(s, Vector3.BACK * 0.008, 0.289, 0.074, c.finish(Color("#46454e")))
	c.panel(s, Vector3(0.012, 0.014, 0.009), 0.097, 0.028, c.finish(DARK))
	for x: float in [-0.027, 0.051]:
		s.box(Vector3(x, 0.016, 0.013), Vector3(0.011, 0.015, 0.013), c.finish(TOP))
	c.beam(s, Vector3(-0.03, 0.018, 0.02), Vector3(0.054, 0.018, 0.02), 0.009, c.finish(UPPER.lightened(0.20)))
	s.xform = Transform3D(Basis(Vector3.RIGHT, 0.15), c.eye + Vector3(0.916, -0.292, -0.773))
	_vents(c, s, 0.105, 0.049, false)
	s.xform = Transform3D.IDENTITY

## The open visor overhangs the recessed faces. Its right shoulder drops into the canted stack.
static func _clocks(c: Cabin, s: Shape) -> void:
	var lip := PackedVector3Array([Vector3(-0.198, -0.192, -0.725), Vector3(-0.171, -0.102, -0.676),
			Vector3(-0.117, -0.068, -0.67), Vector3(0.026, -0.063, -0.663), Vector3(0.122, -0.084, -0.638),
			Vector3(0.157, -0.124, -0.644), Vector3(0.187, -0.207, -0.69)])
	for i in lip.size() - 1:
		var a := c.eye + lip[i]
		var b := c.eye + lip[i + 1]
		var deep_a := c.eye + Vector3(lip[i].x, lip[i].y - 0.002, -0.755)
		var deep_b := c.eye + Vector3(lip[i + 1].x, lip[i + 1].y - 0.002, -0.755)
		var foot_a := c.eye + Vector3(lip[i].x, -0.194, -0.897)
		var foot_b := c.eye + Vector3(lip[i + 1].x, -0.194, -0.897)
		var out := Vector3(lip[i].y - lip[i + 1].y, lip[i + 1].x - lip[i].x, 0)
		s.quad(a, b, deep_b, deep_a, c.finish(LOOK.pad if i in [0, 5] else TOP), out)
		s.quad(deep_a, deep_b, foot_b, foot_a, c.finish(TOP), out)
		var edge := out.normalized() * 0.01
		s.quad(a, a - edge, b - edge, b, c.finish(LOWER), Vector3.BACK)
		s.quad(a - edge, deep_a - edge, deep_b - edge, b - edge, c.finish(DARK), -out)
		s.quad(c.eye + Vector3(lip[i].x, -0.225, -0.755), deep_a, deep_b,
				c.eye + Vector3(lip[i + 1].x, -0.225, -0.755), c.finish(DARK), Vector3.BACK)
	var marks := c.lamp(LOOK.light, 1.05)
	var face := c.finish(DARK.darkened(0.38))
	c.clock(s, c.eye + Vector3(-0.067, -0.141, -0.729), 0.063, TOP, marks, face, true, 12)
	c.clock(s, c.eye + Vector3(0.07, -0.151, -0.712), 0.047, TOP, marks, face, false, 10)
	c.panel(s, c.eye + Vector3(-0.067, -0.169, -0.722), 0.037, 0.009, c.lamp(LOOK.light, 0.66))
	c.panel(s, c.eye + Vector3(0.011, -0.178, -0.708), 0.007, 0.005, c.lamp(LOOK.light, 0.75))

## The outer flank runs back into the dash. Every control shares the same driver-facing plane.
static func _stack(c: Cabin, s: Shape) -> void:
	s.xform = Transform3D(Basis(Vector3.UP, deg_to_rad(-23.0)), c.eye + Vector3(0.332, -0.282, -0.638))
	var front := PackedVector3Array([Vector3(-0.145, 0.064, 0), Vector3(-0.124, 0.086, 0), Vector3(0.124, 0.086, 0),
			Vector3(0.145, 0.062, 0), Vector3(0.124, -0.103, 0), Vector3(0.093, -0.175, 0),
			Vector3(-0.125, -0.175, 0), Vector3(-0.145, -0.096, 0)])
	for i in front.size():
		var a := front[i]
		var b := front[(i + 1) % front.size()]
		var out := Vector3(b.y - a.y, a.x - b.x, 0)
		var back_a := a + Vector3(0, -0.053 if a.y > 0 else 0, -0.24)
		var back_b := b + Vector3(0, -0.053 if b.y > 0 else 0, -0.24)
		s.quad(a, back_a, back_b, b, c.finish(TOP if i < 3 else LOWER), out)
		s.tri(Vector3.ZERO, a, b, c.finish(LOOK.pad), Vector3.BACK)
	c.panel(s, Vector3(0, 0.052, 0.001), 0.258, 0.048, c.finish(TOP))
	_vents(c, s, 0.242, 0.039, true)
	c.panel(s, Vector3(0, 0.001, 0.002), 0.253, 0.04, c.finish(DARK))
	c.panel(s, Vector3(0.019, 0.006, 0.003), 0.132, 0.017, c.finish(LOWER))
	c.panel(s, Vector3(0.019, 0.006, 0.004), 0.112, 0.010, c.lamp(LOOK.light, 0.88))
	for i in 6:
		c.panel(s, Vector3(-0.025 + 0.016 * i, 0.006, 0.005), 0.003, 0.009, c.finish(DARK))
	for x: float in [-0.101, 0.105]:
		c.pod(s, Vector3(x, 0.001, 0.006), 0.014, TOP, c.finish(LOWER), 6)
	c.panel(s, Vector3(0, -0.033, 0.002), 0.24, 0.023, c.finish(DARK))
	for i in 5:
		var key := Vector3((i - 2) * 0.044, -0.033, 0.005)
		s.box(key, Vector3(0.037, 0.017, 0.006), c.finish(LOWER), true)
		c.panel(s, key + Vector3(0, 0.002, 0.004), 0.011 if i == 2 else 0.005, 0.003, c.lamp(LOOK.light, 0.9))
	c.panel(s, Vector3(0, -0.069, 0.002), 0.223, 0.038, c.finish(DARK))
	c.panel(s, Vector3(0, -0.069, 0.003), 0.216, 0.031, c.finish(LOWER))
	c.panel(s, Vector3(0, -0.063, 0.004), 0.07, 0.006, c.finish(TOP))
	s.xform = Transform3D.IDENTITY

static func _vents(c: Cabin, s: Shape, width: float, height: float, split: bool) -> void:
	var y := 0.052 if split else 0.0
	c.panel(s, Vector3(0, y, 0.003), width, height, c.finish(DARK))
	for i in range(-1, 2):
		c.panel(s, Vector3(0, y + i * height * 0.24, 0.005), width - 0.012, 0.004, c.finish(TOP))
	if split:
		c.panel(s, Vector3(0, y, 0.006), 0.014, height, c.finish(LOWER))
		for x: float in [-0.063, 0.057]:
			c.panel(s, Vector3(x, y, 0.007), 0.024, 0.009, c.finish(TOP))

## The short shift lever comes out of a tapered boot in the transmission tunnel.
static func _gear(c: Cabin, s: Shape) -> void:
	var at := c.eye + Vector3(0.453, -0.362, -0.554)
	s.box(at + Vector3(0, -0.065, -0.024), Vector3(0.237, 0.131, 0.29), c.finish(LOWER))
	var knob := at + Vector3(0.002, 0.085, 0.009)
	var crown := c.finish(Color("#64534b"))
	for i in 8:
		var a := Vector3.BACK.rotated(Vector3.UP, TAU * (i - 0.5) / 8.0)
		var b := Vector3.BACK.rotated(Vector3.UP, TAU * (i + 0.5) / 8.0)
		s.quad(at + a * 0.071, at + b * 0.071, at + b * 0.018 + Vector3.UP * 0.057,
				at + a * 0.018 + Vector3.UP * 0.057, c.finish(LOOK.pad), a + b)
		for side: float in [-1.0, 1.0]:
			s.quad(knob + a * 0.029, knob + b * 0.029, knob + b * 0.016 + Vector3.UP * side * 0.025,
					knob + a * 0.016 + Vector3.UP * side * 0.025, crown if side > 0 else c.finish(LOWER), a + b + Vector3.UP * side)
		s.tri(knob + a * 0.016 + Vector3.UP * 0.025, knob + b * 0.016 + Vector3.UP * 0.025,
				knob + Vector3.UP * 0.029, crown, Vector3.UP)
	c.beam(s, at + Vector3.UP * 0.05, knob, 0.019, c.finish(LOWER))
	s.xform = Transform3D(Basis(Vector3.RIGHT, -0.447), knob + Vector3(0, 0.014, 0.021))
	c.panel(s, Vector3.ZERO, 0.018, 0.019, c.finish(LOWER))
	c.panel(s, Vector3.BACK * 0.001, 0.014, 0.003, c.lamp(LOOK.light, 0.9))
	for x: float in [-0.006, 0.0, 0.006]:
		c.panel(s, Vector3(x, 0, 0.001), 0.0025, 0.014, c.lamp(LOOK.light, 0.9))
	s.xform = Transform3D.IDENTITY

static func _door(c: Cabin, s: Shape) -> void:
	var right: PackedVector3Array = c.sills[1]
	s.quad(right[0], right[1], right[1] + Vector3.DOWN, right[0] + Vector3.DOWN, c.finish(LOWER), Vector3.LEFT)
	var front: Vector3 = c.sills[0][0]
	var rear: Vector3 = c.sills[0][1]
	var a := front.lerp(rear, 0.19) + Vector3(0.009, -0.104, 0)
	var b := front.lerp(rear, 0.71) + Vector3(0.009, -0.11, 0)
	c.beam(s, a, b, 0.022, c.finish(SATIN))
	var pull := a.lerp(b, 0.32) + Vector3(0.008, -0.052, 0)
	s.box(pull, Vector3(0.026, 0.043, 0.14), c.finish(DARK), true)
	c.beam(s, pull + Vector3(0.015, 0.005, -0.047), pull + Vector3(0.021, 0.006, 0.035), 0.011, c.finish(TOP.lightened(0.45)))
	var rest := Vector3(0.028, -0.098, 0)
	c.beam(s, a + rest, b + rest, 0.059, c.finish(LOOK.pad))

## The stalk enters the column cover behind the hub and above the driver's knees.
static func _column(c: Cabin, s: Shape) -> void:
	var at := c.eye + Vector3(0.0, -0.305, -0.626)
	for i in 8:
		var a := Cabin.circle(TAU * (i - 0.5) / 8.0) * Vector3(0.077, 0.046, 1)
		var b := Cabin.circle(TAU * (i + 0.5) / 8.0) * Vector3(0.077, 0.046, 1)
		var back := at + Vector3(0, 0.008, -0.086)
		s.quad(at + a, at + b, back + b * 1.29, back + a * 1.29, c.finish(LOWER if i in [0, 1, 7] else DARK), a + b)
		s.tri(at, at + a, at + b, c.finish(DARK), Vector3.BACK)
	c.beam(s, at + Vector3(-0.069, 0.013, -0.059), at + Vector3(-0.213, 0.037, -0.008), 0.037, c.finish(LOWER))

## Flat strands face the seat so the three-millimetre silk stays readable in a small picture.
static func _thread(s: Shape, a: Vector3, b: Vector3, width: float, f: Array) -> void:
	var edge := Vector3(-(b - a).y, (b - a).x, 0).normalized() * width * 0.5
	s.quad(a - edge, b - edge, b + edge, a + edge, f, Vector3.BACK)

static func _indicator(c: Cabin, s: Shape) -> void:
	s.xform = Transform3D(Basis.IDENTITY, c.eye)
	var silk := c.finish(Color("#faf5e9"))
	var stalk := Vector3(-0.325, -0.261, -0.630)
	var steel := c.finish(Color("#a8a9ae"))
	c.beam(s, Vector3(-0.214, -0.268, -0.635), stalk, 0.020, steel)
	s.box(stalk, Vector3(0.048, 0.029, 0.025), steel, true)
	var arrow := stalk + Vector3.BACK * 0.013
	c.panel(s, arrow + Vector3.RIGHT * 0.006, 0.019, 0.0045, silk)
	s.tri(arrow + Vector3(-0.016, 0, 0), arrow + Vector3(-0.002, 0.009, 0),
			arrow + Vector3(-0.002, -0.009, 0), silk, Vector3.BACK)
	var hub := Vector3(-0.273, -0.215, -0.651)
	var drop := Vector3(-0.273, -0.254, -0.621)
	var tips := PackedVector3Array([Vector3(-0.341, -0.217, -0.726), Vector3(-0.324, -0.194, -0.79),
			Vector3(-0.198, -0.181, -0.734), Vector3(-0.23, -0.244, -0.694),
			drop, stalk + Vector3(-0.016, 0.014, 0.01)])
	for i in tips.size():
		_thread(s, hub, tips[i], 0.003, silk)
		for radius: float in [0.39, 0.74]:
			var a := hub.lerp(tips[i], radius)
			var b := hub.lerp(tips[(i + 1) % tips.size()], radius)
			var bend := a.lerp(b, 0.5).lerp(hub, 0.10)
			var curved := c.rich and radius > 0.5
			_thread(s, a, bend if curved else b, 0.003, silk)
			if curved:
				_thread(s, bend, b, 0.003, silk)
	var spider := Vector3(-0.265, -0.296, -0.608)
	_thread(s, drop, spider, 0.0022, silk)
	var black := c.finish(Color("#1c1a1e"))
	for side: float in [-1.0, 1.0]:
		for i in 4:
			var foot := spider + Vector3(side * (0.023 - absf(i - 1.5) * 0.003), 0.016 - i * 0.011, 0)
			_thread(s, spider + Vector3.UP * (0.008 - i * 0.004), foot, 0.003, black)
	c.panel(s, spider + Vector3(0, 0.006, 0.003), 0.010, 0.010, black)
	var cross := spider + Vector3(0, -0.006, 0.005)
	for i in 6:
		var a := Cabin.circle(TAU * i / 6) * Vector3(0.011, 0.013, 0) + Vector3.FORWARD * 0.004
		var b := Cabin.circle(TAU * (i + 1) / 6) * Vector3(0.011, 0.013, 0) + Vector3.FORWARD * 0.004
		s.tri(cross + a, cross + b, cross - Vector3.BACK * 0.001, black, Vector3.BACK)
	c.panel(s, cross, 0.011, 0.0027, silk)
	c.panel(s, cross + Vector3.BACK * 0.0003, 0.0027, 0.013, silk)
	var tag := stalk + Vector3(-0.013, -0.053, 0.020)
	_thread(s, stalk + Vector3(-0.012, -0.014, 0.008), tag + Vector3(-0.004, 0.011, 0), 0.0025, silk)
	s.quad(tag + Vector3(-0.017, -0.019, 0), tag + Vector3(0.022, -0.011, 0),
			tag + Vector3(0.016, 0.019, 0), tag + Vector3(-0.023, 0.011, 0), c.finish(Color("#f1dfb8")), Vector3.BACK)
	c.panel(s, tag + Vector3(-0.004, 0.011, 0.001), 0.004, 0.004, c.finish(LOWER))
	c.panel(s, tag + Vector3(0.002, -0.007, 0.001), 0.019, 0.003, c.finish(LOWER))
	s.xform = Transform3D.IDENTITY

static func wheel(c: Cabin, w: Shape) -> void:
	var crest := c.rim(w, Cabin.round_rim(28 if c.rich else 20, 1.0, 0.94), 0.174, 0.040, DARK)
	for angle: float in [9.0, 171.0, 270.0]:
		c.spoke(w, crest, angle, 0.054 if angle == 270.0 else 0.061, c.finish(LOOK.pad))
		c.spoke(w, crest, angle, 0.027, c.finish(TOP), 0.03, 0.78)
	var boss := PackedVector3Array([Vector3(-0.089, 0.018, 0.023), Vector3(-0.061, 0.048, 0.023),
			Vector3(0.061, 0.048, 0.023), Vector3(0.089, 0.018, 0.023),
			Vector3(0.048, -0.066, 0.023), Vector3(-0.048, -0.066, 0.023)])
	for i in boss.size():
		var a := boss[i]
		var b := boss[(i + 1) % boss.size()]
		var face_a := a * Vector3(0.82, 0.80, 0) + Vector3.BACK * 0.055
		var face_b := b * Vector3(0.82, 0.80, 0) + Vector3.BACK * 0.055
		w.quad(a, b, face_b, face_a, c.finish(TOP if i < 3 else LOWER), Vector3.BACK)
		w.tri(Vector3.BACK * 0.055, face_a, face_b, c.finish(LOOK.pad), Vector3.BACK)
	for i in STITCHES.size():
		c.panel(w, Vector3((i - 1) * 0.011, 0.174, 0.0215), 0.006, 0.022, c.finish(STITCHES[i]))
