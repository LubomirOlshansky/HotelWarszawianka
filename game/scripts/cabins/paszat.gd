extends RefCounted
## Paszat's square grey estate dash, with fake burl and a tall centre stack.
## The owner fitted a CB radio and has made peace with the glowing engine light.

const Cabin := preload("res://scripts/cabin.gd")
const Shape := Cabin.Models.Shape
const LOOK := {
	"pad": Color("#505865"), "trim": Color("#aab6c2"), "light": Color("#519cff"),
	"pillar": 0.049, "header": [0.36, 0.38, 0.38, 0.38, 0.36],
}
const DARK := Color("#323944")
const LOWER := Color("#908780")
const WOOD := Color("#79513e")
const BLACK := Color("#22262b")


static func build(c: Cabin, s: Shape, paint: Color, _stripe: Color) -> void:
	c.bonnet(s, [-1.0, -0.7, 0.7, 1.0],
			[c.finish(paint.darkened(0.15)), c.finish(paint), c.finish(paint.darkened(0.15))],
			[0.18, 0.193, 0.193, 0.18])
	## The wood caps the upper brow. A recessed seam separates it from the warmer lower moulding.
	var rows: Array = []
	for x: float in [-0.57, -0.34, 0.18, 0.49, 0.84, 1.26]:
		var end := 0.018 if x < -0.5 or x > 1.2 else 0.0
		rows.append([x, [-0.224, -1.04], [-0.193, -0.86], [-0.193, -0.738 - end], [-0.208, -0.709 - end],
				[-0.242, -0.709 - end], [-0.254, -0.710 - end], [-0.264, -0.745 - end], [-0.282, -0.745 - end],
				[-0.286, -0.733 - end], [-0.358, -0.766 - end], [-0.386, -0.822 - end], [-0.69, -0.822 - end]])
	c.fascia(s, rows, [c.finish(DARK), c.finish(LOOK.pad), c.finish(LOOK.pad), c.finish(DARK), c.finish(WOOD),
			c.finish(BLACK), c.finish(BLACK), c.finish(DARK), c.finish(LOWER), c.finish(DARK),
			c.finish(DARK.darkened(0.24))], 3)
	_instruments(c, s)
	_stack(c, s)
	_passenger(c, s)
	_door(c, s)
	_gear(c, s)
	_radio(c, s)
	var ahead := c.eye.z - c.mirror.z
	s.box(c.mirror + Vector3.FORWARD * 0.013, Vector3(0.40, 0.128, 0.05) * ahead, c.finish(DARK), true)
	c.mirror_glass(s)


## Each square pocket funnels down to a circular dial. The visor runs back into the shelf.
static func _instruments(c: Cabin, s: Shape) -> void:
	var at := c.eye + Vector3(0, -0.129, -0.685)
	var half := Vector3.RIGHT * 0.125
	var top := at + Vector3.UP * 0.067
	var tail := Vector3(0, -0.146, -0.221)
	var heel := Vector3.DOWN * 0.136
	s.quad(top - half, top + half, top + half + tail, top - half + tail, c.finish(LOOK.pad), Vector3.UP)
	c.panel(s, top + Vector3(0, -0.002, 0.001), 0.25, 0.004, c.finish(LOOK.pad))
	for side: float in [-1.0, 1.0]:
		var edge := top + half * side
		s.tri(edge, edge + tail, edge + heel, c.finish(DARK), Vector3.RIGHT * side)
		var dial := at + Vector3(0.069 * side, -0.001, 0)
		_recess(c, s, dial, Vector2(0.112, 0.134), Vector2(0.101, 0.115), 0.036)
		c.clock(s, dial + Vector3.FORWARD * 0.034, 0.047, DARK, c.lamp(LOOK.light, 0.95), c.finish(BLACK), side < 0, 10)
	c.panel(s, at, 0.026, 0.134, c.finish(DARK))
	_display(c, s, at + Vector3(0, 0.023, 0.002), 0.023)
	var warning := at + Vector3(0, -0.032, 0.003)
	var amber := c.lamp(Color("#ffb549"), 0.95)
	c.panel(s, warning, 0.019, 0.010, amber)
	c.panel(s, warning + Vector3(-0.002, 0.007, 0), 0.012, 0.004, amber)
	c.panel(s, warning + Vector3(0.002, -0.008, 0), 0.013, 0.006, amber)
	c.panel(s, warning + Vector3(0.011, -0.001, 0), 0.004, 0.016, amber)
	c.panel(s, warning + Vector3(-0.011, 0, 0), 0.004, 0.013, amber)


## The pocket's four angled walls catch light along the edge of its dark floor.
static func _recess(c: Cabin, s: Shape, at: Vector3, outer: Vector2, inner: Vector2, depth: float) -> void:
	var floor := at + Vector3.FORWARD * depth
	var corners: Array[Vector3] = [Vector3(-0.5, -0.5, 0), Vector3(0.5, -0.5, 0),
			Vector3(0.5, 0.5, 0), Vector3(-0.5, 0.5, 0)]
	for i in corners.size():
		var a := corners[i]
		var b := corners[(i + 1) % corners.size()]
		s.quad(at + a * Vector3(outer.x, outer.y, 0), at + b * Vector3(outer.x, outer.y, 0),
				floor + b * Vector3(inner.x, inner.y, 0), floor + a * Vector3(inner.x, inner.y, 0),
				c.finish(DARK), Vector3.BACK)
	c.panel(s, floor, inner.x, inner.y, c.finish(BLACK))


static func _display(c: Cabin, s: Shape, at: Vector3, width: float) -> void:
	c.panel(s, at, width, 0.020, c.finish(Color("#263b58")))
	for i in 5:
		var x := (i - 2) * width * 0.151
		c.panel(s, at + Vector3(x, 0.001, 0.001), width * 0.09, 0.010 if i % 2 == 0 else 0.007,
				c.lamp(LOOK.light, 0.85))


## The vent and radio frames sit vertically in the same raised stack.
static func _stack(c: Cabin, s: Shape) -> void:
	var at := c.eye + Vector3(0.358, -0.305, -0.695)
	s.box(at + Vector3.FORWARD * 0.038, Vector3(0.285, 0.194, 0.076), c.finish(DARK), true)
	for side: float in [-1.0, 1.0]:
		c.slats(s, at + Vector3(side * 0.067, 0.061, 0.001), 0.125, LOOK.pad)
	c.panel(s, at + Vector3(0, 0.023, 0.001), 0.259, 0.008, c.finish(LOOK.pad))
	var radio := at + Vector3(0, -0.005, 0.002)
	c.panel(s, radio, 0.246, 0.042, c.finish(BLACK))
	_display(c, s, radio + Vector3(0.025, 0.005, 0.001), 0.093)
	for i in 4:
		c.panel(s, radio + Vector3(0.022 * i - 0.011, -0.012, 0.001), 0.015, 0.005, c.finish(LOOK.pad))
	var climate := at + Vector3(0, -0.057, 0.002)
	c.panel(s, climate, 0.248, 0.053, c.finish(BLACK))
	for i in 3:
		var knob := climate + Vector3((i - 1) * 0.076, 0, 0.003)
		c.pod(s, knob, 0.023, LOOK.pad, c.finish(DARK), 8)
		c.panel(s, knob + Vector3(0, 0.011, 0.006), 0.003, 0.009, c.finish(LOOK.trim))


static func _passenger(c: Cabin, s: Shape) -> void:
	var front: Vector3 = c.sills[1][0]
	var back: Vector3 = c.sills[1][1]
	s.quad(front, back, back + Vector3.DOWN * 0.61, front + Vector3.DOWN * 0.61, c.finish(DARK), Vector3.LEFT)
	_end_vent(c, s, c.eye + Vector3(0.648, -0.225, -0.707), 0.138)
	_end_vent(c, s, c.eye + Vector3(-0.313, -0.227, -0.709), 0.122)
	var seam := c.eye + Vector3(0.835, -0.311, -0.743)
	c.panel(s, seam, 0.422, 0.004, c.finish(DARK))
	if c.rich:
		for i in 9:
			var p := c.eye + Vector3(0.518 + i * 0.034, -0.247 + 0.002 * float(i % 3 - 1), -0.709)
			s.tri(p, p + Vector3(0.023, 0.002, 0), p + Vector3(0.011, -0.0035, 0),
					c.finish(WOOD.lightened(0.11)), Vector3.BACK)


## Slim vents sit above the wood so the rail reads through to each door.
static func _end_vent(c: Cabin, s: Shape, at: Vector3, width: float) -> void:
	s.box(at + Vector3.FORWARD * 0.004, Vector3(width, 0.032, 0.018), c.finish(BLACK))
	for i in range(-1, 2):
		c.panel(s, at + Vector3(0, i * 0.007, 0.006), width - 0.020, 0.003, c.finish(LOOK.pad))
	c.panel(s, at + Vector3(0, 0, 0.007), 0.006, 0.024, c.finish(DARK))


## The door pull stands off the card so a hand could fit behind it.
static func _door(c: Cabin, s: Shape) -> void:
	var at := Vector3(c.sills[0][0].x, c.eye.y - 0.30, c.eye.z - 0.645)
	s.box(at + Vector3(0.010, 0.036, -0.051), Vector3(0.024, 0.013, 0.169), c.finish(WOOD))
	s.box(at + Vector3(0.034, -0.065, -0.012), Vector3(0.087, 0.04, 0.252), c.finish(DARK))
	var near := at + Vector3(0.056, -0.034, 0.039)
	var far := at + Vector3(0.056, 0.006, -0.072)
	c.beam(s, near, far, 0.024, c.finish(BLACK))
	s.box(near + Vector3.LEFT * 0.029, Vector3(0.060, 0.024, 0.025), c.finish(DARK))
	s.box(far + Vector3.LEFT * 0.029, Vector3(0.060, 0.024, 0.025), c.finish(DARK))
	s.box(at + Vector3(0.012, 0.052, -0.163), Vector3(0.033, 0.025, 0.065), c.finish(BLACK))
	s.box(at + Vector3(0.030, 0.056, -0.164), Vector3(0.010, 0.009, 0.042), c.finish(LOOK.trim))


## A short gear stick sits on a tunnel that leads back into the centre stack.
static func _gear(c: Cabin, s: Shape) -> void:
	var tunnel := c.eye + Vector3(0.324, -0.486, -0.595)
	s.box(tunnel, Vector3(0.23, 0.185, 0.36), c.finish(DARK))
	var boot := tunnel + Vector3(-0.032, 0.097, 0.077)
	s.box(boot, Vector3(0.119, 0.017, 0.127), c.finish(BLACK))
	var knob := boot + Vector3(-0.064, 0.056, -0.035)
	c.beam(s, boot, knob, 0.026, c.finish(LOOK.pad))
	s.box(knob, Vector3(0.057, 0.037, 0.047), c.finish(BLACK), true)
	s.box(knob + Vector3.UP * 0.019, Vector3(0.044, 0.005, 0.033), c.finish(LOWER))


## The bracket holds the CB below the seam and leaves the passenger controls clear.
static func _radio(c: Cabin, s: Shape) -> void:
	var at := c.eye + Vector3(0.625, -0.365, -0.745)
	c.beam(s, at + Vector3(0, 0.048, -0.017), at + Vector3(0, 0.018, 0.018), 0.029, c.finish(DARK))
	s.box(at, Vector3(0.145, 0.054, 0.072), c.finish(BLACK), true)
	var channel := at + Vector3(0, 0.003, 0.037)
	c.panel(s, channel, 0.052, 0.026, c.finish(Color("#151515")))
	var amber := c.lamp(Color("#ffb549"), 0.85)
	c.panel(s, channel + Vector3(-0.013, 0, 0.001), 0.003, 0.018, amber)
	c.panel(s, channel + Vector3(0.012, 0, 0.001), 0.003, 0.018, amber)
	c.panel(s, channel + Vector3(0, 0.0045, 0.001), 0.003, 0.009, amber)
	for i in 3:
		c.panel(s, channel + Vector3(0.006, (i - 1) * 0.009, 0.001), 0.012, 0.003, amber)
	for side: float in [-1.0, 1.0]:
		var knob := at + Vector3(side * 0.052, 0, 0.037)
		c.pod(s, knob, 0.016, LOOK.pad, c.finish(DARK), 6)
	var mic := c.eye + Vector3(0.757, -0.327, -0.708)
	_microphone(c, s, mic)
	var plug := at + Vector3(0.020, -0.025, 0.037)
	var tip := mic + Vector3(0, -0.078, 0.001)
	var half := Vector3.UP * 0.005
	var tail := plug
	for i in range(1, 9):
		var t := float(i) / 8.0
		var point := plug.lerp(tip, t)
		point.y -= sin(PI * t) * 0.026
		if i < 8:
			point.y += 0.010 if i % 2 == 0 else -0.010
		s.quad(tail - half, point - half, point + half, tail + half, c.finish(LOOK.trim.darkened(0.12)), Vector3.BACK)
		tail = point


## The hook cradles the wide head above the tapered grip and its thumb button.
static func _microphone(c: Cabin, s: Shape, at: Vector3) -> void:
	var mount := at + Vector3(-0.048, 0.047, -0.063)
	var bend := at + Vector3(-0.048, 0.047, 0.003)
	var lip := bend + Vector3.UP * 0.017
	var width := Vector3.RIGHT * 0.020
	var thick := Vector3.DOWN * 0.006
	s.quad(mount, bend, bend + width, mount + width, c.finish(DARK), Vector3.UP)
	s.quad(mount, bend, bend + thick, mount + thick, c.finish(BLACK), Vector3.LEFT)
	s.quad(bend + thick, lip, lip + width, bend + width + thick, c.finish(DARK), Vector3.BACK)
	var back := Vector3.FORWARD * 0.005
	s.quad(bend + thick, lip, lip + back, bend + thick + back, c.finish(BLACK), Vector3.LEFT)
	var front: Array[Vector3] = [Vector3(-0.051, 0.082, 0), Vector3(0.051, 0.082, 0),
			Vector3(0.046, 0.019, 0), Vector3(0.025, -0.078, 0),
			Vector3(-0.028, -0.078, 0), Vector3(-0.046, 0.019, 0)]
	var depth := Vector3.FORWARD * 0.032
	for i in front.size():
		var a := front[i]
		var b := front[(i + 1) % front.size()]
		s.quad(at + a, at + b, at + b + depth, at + a + depth, c.finish(BLACK), a + b)
	s.quad(at + front[0], at + front[1], at + front[2], at + front[5], c.finish(LOOK.trim.darkened(0.18)), Vector3.BACK)
	s.quad(at + front[5], at + front[2], at + front[3], at + front[4], c.finish(LOOK.trim.darkened(0.36)), Vector3.BACK)
	for i in 4:
		c.panel(s, at + Vector3(0, 0.032 + i * 0.010, 0.001), 0.074, 0.004, c.finish(BLACK))
	c.panel(s, at + Vector3(-0.026, -0.022, 0.001), 0.017, 0.029, c.finish(Cabin.RED.darkened(0.25)))


static func wheel(c: Cabin, w: Shape) -> void:
	var crest := c.rim(w, Cabin.round_rim(24 if c.rich else 16), 0.182, 0.031, BLACK)
	for angle: float in [14.0, 166.0, 237.0, 303.0]:
		c.spoke(w, crest, angle, 0.041, c.finish(DARK))
	## The padded airbag slopes into a smaller face so the four spoke roots stay visible.
	var rear: Array[Vector3] = [Vector3(-0.094, 0.047, 0), Vector3(0.094, 0.047, 0),
			Vector3(0.086, -0.048, 0), Vector3(-0.086, -0.048, 0)]
	for i in rear.size():
		var a := rear[i]
		var b := rear[(i + 1) % rear.size()]
		w.quad(a, b, b * 0.87 + Vector3.BACK * 0.037, a * 0.87 + Vector3.BACK * 0.037, c.finish(DARK), a + b)
	w.quad(rear[0] * 0.87 + Vector3.BACK * 0.037, rear[1] * 0.87 + Vector3.BACK * 0.037,
			rear[2] * 0.87 + Vector3.BACK * 0.037, rear[3] * 0.87 + Vector3.BACK * 0.037, c.finish(LOOK.pad), Vector3.BACK)
	c.panel(w, Vector3(0, -0.019, 0.038), 0.073, 0.005, c.finish(DARK))
