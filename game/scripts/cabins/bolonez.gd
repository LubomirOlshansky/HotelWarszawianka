extends RefCounted
## The Bolonez from inside (cabin.gd has the kit): a brown slab of a dash from a state factory, a strip speedometer in a
## box of its own, blank switches nobody remembers, a cassette halfway in, and a gear knob with a rose in it.

const Cabin := preload("res://scripts/cabin.gd")
const Shape := Cabin.Models.Shape
const LOOK := {
	"pad": Color("#704833"), "trim": Color("#cf9859"), "light": Color("#ffe098"),
	"pillar": 0.043, "pillar_trim": Color("#cf9859"),
	"header": [0.36, 0.40, 0.40, 0.40, 0.36],
}
const DARK := Color("#3d2820")
const TAN := Color("#8d6044")


static func build(c: Cabin, s: Shape, paint: Color, _stripe: Color) -> void:
	var pad: Color = LOOK.pad
	var trim: Color = LOOK.trim
	var lit: Color = LOOK.light
	c.bonnet(s, [-1.0, -0.62, 0.62, 1.0], [c.finish(paint.darkened(0.12)), c.finish(paint), c.finish(paint.darkened(0.12))],
			[0.172, 0.184, 0.184, 0.172])
	# The slab: a shelf with a raised lip, a flat face with one line of wood, then it steps back over the knees.
	var rows := []
	for x: float in [-0.64, -0.2, 0.17, 0.52, 1.3]:
		rows.append([x, [-0.207, -1.015], [-0.193, -0.86], [-0.193, -0.70], [-0.205, -0.665], [-0.232, -0.66],
				[-0.25, -0.655], [-0.345, -0.65], [-0.36, -0.69], [-0.62, -0.69]])
	c.fascia(s, rows, [c.finish(Cabin.INK), c.finish(pad), c.finish(TAN), c.finish(pad), c.finish(trim), c.finish(pad),
			c.finish(DARK), c.finish(DARK.darkened(0.3))], 3)
	_speedometer(c, s)
	# Left of the wheel: the vent and the light switch.
	var left := c.eye + Vector3(-0.30, -0.298, -0.645)
	c.slats(s, left, 0.12, trim)
	# The middle: cassette radio with a tape left halfway in, and a row of blank switches under it.
	var radio := c.eye + Vector3(0.285, -0.292, -0.645)
	s.box(radio, Vector3(0.215, 0.07, 0.03), c.finish(Cabin.INK))
	for side: float in [-1.0, 1.0]:
		c.pod(s, radio + Vector3(side * 0.088, 0.004, 0.017), 0.014, trim, c.finish(Cabin.INK), 8)
	c.panel(s, radio + Vector3(0, -0.021, 0.0165), 0.12, 0.011, c.lamp(lit, 0.8))
	s.box(radio + Vector3(0.006, 0.014, 0.03), Vector3(0.1, 0.014, 0.045), c.finish(Color("#d8cfb8")))
	c.panel(s, radio + Vector3(0.006, 0.014, 0.0535), 0.06, 0.007, c.finish(Cabin.RED))
	# The open tray in front of the passenger, with a thermos that has been there since 1989.
	var tray := c.eye + Vector3(0.66, -0.300, -0.649)
	c.panel(s, tray, 0.42, 0.07, c.finish(DARK.darkened(0.45)))
	s.box(tray + Vector3(0, -0.037, 0.02), Vector3(0.44, 0.012, 0.05), c.finish(TAN))
	# A flask lying on its side: a green body, a steel cup.
	for i in 6:
		var a := Vector3.BACK.rotated(Vector3.RIGHT, TAU * i / 6.0) * 0.027
		var b := Vector3.BACK.rotated(Vector3.RIGHT, TAU * (i + 1) / 6.0) * 0.027
		var mid := tray + Vector3(-0.02, -0.004, 0.03)
		s.quad(mid + a + Vector3.LEFT * 0.1, mid + b + Vector3.LEFT * 0.1, mid + b + Vector3.RIGHT * 0.06,
				mid + a + Vector3.RIGHT * 0.06, c.finish(Color("#4a7d5b")), a + b)
		s.quad(mid + a * 0.8 + Vector3.RIGHT * 0.06, mid + b * 0.8 + Vector3.RIGHT * 0.06, mid + b * 0.8 + Vector3.RIGHT * 0.105,
				mid + a * 0.8 + Vector3.RIGHT * 0.105, c.finish(Cabin.SILVER), a + b)
	_gear(c, s)
	_door(c, s)
	# The mirror: a plain brown brick.
	s.box(c.mirror + Vector3.FORWARD * 0.013, Vector3(0.40, 0.14, 0.05) * (c.eye.z - c.mirror.z), c.finish(DARK), true)
	c.mirror_glass(s)


static func _speedometer(c: Cabin, s: Shape) -> void:
	var at := c.eye + Vector3(0, -0.139, -0.710)
	var front := at + Vector3(0, -0.012, 0.034)
	s.box(at + Vector3(0, -0.033, -0.033), Vector3(0.29, 0.124, 0.13), c.finish(DARK))
	c.panel(s, front, 0.258, 0.082, c.finish(Cabin.INK))
	var top := front + Vector3(0, 0.046, -0.009)
	var lip := Vector3.RIGHT * 0.146
	var back := Vector3(0, -0.047, -0.102)
	s.quad(top - lip, top + lip, top + lip + back, top - lip + back, c.finish(LOOK.pad), Vector3.UP)
	c.beam(s, top - lip, top + lip, 0.011, c.finish(LOOK.trim))
	for i in 4:
		c.panel(s, front + Vector3(0.016 * i - 0.024, -0.031, 0.001), 0.01, 0.007, c.lamp(LOOK.trim if i != 2 else Cabin.RED, 0.7))
	var n := 24 if c.rich else 12
	for i in n + 1:
		c.panel(s, front + Vector3(lerpf(-0.104, 0.104, float(i) / n), 0.006, 0.002), 0.004, 0.026 if i % 3 == 0 else 0.012,
				c.lamp(LOOK.light, 1.1))
	c.panel(s, front + Vector3(0, -0.018, 0.002), 0.223, 0.004, c.lamp(LOOK.light, 0.9))
	c.strip_hand(front, 0.104, 0.258, 0.082)


## A long bent lever and the glass ball with the rose.
static func _gear(c: Cabin, s: Shape) -> void:
	var knob := c.eye + Vector3(0.30, -0.268, -0.52)
	c.beam(s, knob + Vector3(0.03, -0.25, -0.07), knob, 0.014, c.finish(Cabin.SILVER))
	var ball := c.finish(Color("#a9cfd6"))
	for i in 6:
		var a := Vector3.BACK.rotated(Vector3.UP, TAU * i / 6.0)
		var b := Vector3.BACK.rotated(Vector3.UP, TAU * (i + 1) / 6.0)
		for side: float in [-1.0, 1.0]:
			s.quad(knob + a * 0.032, knob + b * 0.032, knob + b * 0.017 + Vector3.UP * side * 0.028,
					knob + a * 0.017 + Vector3.UP * side * 0.028, ball, a + b + Vector3.UP * side)
		s.tri(knob + a * 0.017 + Vector3.UP * 0.028, knob + b * 0.017 + Vector3.UP * 0.028, knob + Vector3.UP * 0.031, ball, Vector3.UP)
	c.panel(s, knob + Vector3(0, 0.003, 0.034), 0.026, 0.022, c.finish(Color("#d23a4c")))
	c.panel(s, knob + Vector3(0.001, 0.005, 0.035), 0.012, 0.010, c.finish(Color("#f08a8f")))
	c.panel(s, knob + Vector3(-0.006, -0.014, 0.034), 0.014, 0.006, c.finish(Color("#3f7a45")))


## A flat door card with a strap to pull it shut and the window crank.
static func _door(c: Cabin, s: Shape) -> void:
	var near: Vector3 = c.sills[0][1]
	var far: Vector3 = c.sills[0][0]
	var x := near.x + 0.006
	var mid := far.lerp(near, 0.52)
	c.beam(s, Vector3(x, far.y - 0.075, far.z + 0.2), Vector3(x, near.y - 0.075, near.z), 0.02, c.finish(LOOK.trim))
	c.beam(s, Vector3(x + 0.02, mid.y - 0.13, mid.z - 0.1), Vector3(x + 0.02, mid.y - 0.13, mid.z + 0.14), 0.026, c.finish(DARK))


static func wheel(c: Cabin, w: Shape) -> void:
	var crest := c.rim(w, Cabin.round_rim(16, 0.9), 0.18, 0.033, Cabin.INK)
	for angle: float in [13.0, 167.0]:
		c.spoke(w, crest, angle, 0.056, c.finish(TAN))
	w.box(Vector3.ZERO, Vector3(0.19, 0.092, 0.06), c.finish(LOOK.pad))
	c.panel(w, Vector3(0, 0.005, 0.032), 0.13, 0.026, c.finish(LOOK.trim))


## A paper tree that lost its smell long ago.
static func charm(c: Cabin, h: Shape) -> void:
	c.panel(h, Vector3(0, -0.012, 0), 0.002, 0.026, c.finish(Cabin.SILVER))
	var leaf := c.finish(Color("#3d8a4a"))
	for i in 3:
		var y := -0.024 - i * 0.013
		var wide := 0.010 + i * 0.005
		h.tri(Vector3(0, y, 0), Vector3(-wide, y - 0.018, 0), Vector3(wide, y - 0.018, 0), leaf, Vector3.BACK)
	c.panel(h, Vector3(0, -0.071, 0), 0.008, 0.008, c.finish(Color("#7a5230")))
