extends RefCounted
## The delivery hatch has a soft charcoal dash over red plastic, with white clocks and a clip-on phone.
## A foil-wrapped kebab and its sauce are riding in the passenger tray.

const Cabin := preload("res://scripts/cabin.gd")
const Shape := Cabin.Models.Shape
const LOOK := {
	"pad": Color("#3b4447"), "trim": Color("#d9c5a2"), "light": Color("#ffebbf"),
	"pillar": 0.037, "header": [0.23, 0.36, 0.40, 0.36, 0.23],
}
const RUBBER := Color("#272c30")
const RED := Color("#b43d35")
const GREEN := Color("#66df85")


static func build(c: Cabin, s: Shape, paint: Color, stripe: Color) -> void:
	var body := c.finish(paint)
	var bands := c.finish(stripe)
	## Lift the nose slightly while keeping the bonnet joined to the screen seal.
	var rise := 0.062
	var bonnet_basis := Basis(Vector3.RIGHT, Vector3.UP, Vector3(0, -rise, 1))
	s.xform = Transform3D(bonnet_basis, Vector3.UP * (rise * c.glass_low.z))
	c.bonnet(s, [-1.0, -0.40, -0.035, 0.035, 0.40, 1.0], [body, bands, body, bands, body],
			[0.191, 0.178, 0.178, 0.178, 0.178, 0.191])
	s.xform = Transform3D.IDENTITY
	_dash(c, s)
	var cluster := c.eye + Vector3(-0.013, -0.133, -0.716)
	for side: float in [-1.0, 1.0]:
		c.clock(s, cluster + Vector3.RIGHT * (side * 0.064), 0.0585, Cabin.SILVER,
				c.finish(RUBBER), c.pale(LOOK.light.lightened(0.42)), side > 0)
	c.vent(s, c.eye + Vector3(-0.282, -0.236, -0.707), Cabin.SILVER)
	var hazard := c.eye + Vector3(-0.382, -0.257, -0.716)
	s.box(hazard, Vector3(0.036, 0.025, 0.018), c.finish(RUBBER), true)
	s.tri(hazard + Vector3(-0.008, -0.005, 0.010), hazard + Vector3(0.008, -0.005, 0.010),
			hazard + Vector3(0, 0.008, 0.010), c.finish(Cabin.RED), Vector3.BACK)
	_controls(c, s)
	_phone(c, s)
	_delivery(c, s)
	_gear(c, s)
	_door(c, s)
	_mirror(c, s)


## The brow rolls over the clocks, then falls into the flat tray and turns down over the knees.
static func _dash(c: Cabin, s: Shape) -> void:
	var rows: Array = [
		[-0.52, [-0.235, -1.015], [-0.192, -0.84], [-0.182, -0.77], [-0.217, -0.721], [-0.295, -0.72], [-0.40, -0.79]],
		[-0.27, [-0.217, -1.015], [-0.165, -0.85], [-0.164, -0.774], [-0.200, -0.732], [-0.30, -0.722], [-0.41, -0.80]],
		[-0.21, [-0.215, -1.015], [-0.160, -0.86], [-0.143, -0.773], [-0.168, -0.736], [-0.30, -0.718], [-0.41, -0.80]],
		[-0.150, [-0.204, -1.015], [-0.140, -0.875], [-0.101, -0.768], [-0.111, -0.738], [-0.29, -0.705], [-0.43, -0.78]],
		[-0.084, [-0.204, -1.015], [-0.124, -0.88], [-0.067, -0.768], [-0.073, -0.737], [-0.29, -0.704], [-0.43, -0.77]],
		[0.044, [-0.204, -1.015], [-0.124, -0.88], [-0.067, -0.768], [-0.073, -0.737], [-0.29, -0.704], [-0.43, -0.77]],
		[0.121, [-0.204, -1.015], [-0.142, -0.88], [-0.100, -0.77], [-0.111, -0.739], [-0.29, -0.688], [-0.46, -0.75]],
		[0.169, [-0.206, -1.015], [-0.152, -0.89], [-0.139, -0.755], [-0.157, -0.717], [-0.314, -0.672], [-0.46, -0.73]],
		[0.183, [-0.207, -1.015], [-0.193, -0.89], [-0.193, -0.74], [-0.206, -0.687], [-0.334, -0.655], [-0.46, -0.71]],
		[0.405, [-0.207, -1.015], [-0.193, -0.89], [-0.193, -0.74], [-0.205, -0.687], [-0.329, -0.655], [-0.46, -0.71]],
		[0.48, [-0.211, -1.015], [-0.193, -0.90], [-0.193, -0.74], [-0.217, -0.705], [-0.346, -0.765], [-0.46, -0.81]],
		[0.83, [-0.217, -1.015], [-0.193, -0.90], [-0.193, -0.74], [-0.219, -0.72], [-0.349, -0.78], [-0.46, -0.82]],
		[1.02, [-0.235, -1.015], [-0.207, -0.89], [-0.195, -0.75], [-0.227, -0.751], [-0.338, -0.805], [-0.46, -0.83]],
		[1.25, [-0.249, -1.015], [-0.235, -0.89], [-0.231, -0.77], [-0.265, -0.78], [-0.347, -0.83], [-0.46, -0.86]],
	]
	for row: Array in rows:
		var shoulder: Array = row[4]
		var seam: Array = row[5]
		var return_edge: Array = row[6]
		var brow := 0.42 * (1.0 - smoothstep(0.114, 0.186, absf(row[0] + 0.013)))
		var end := 0.19 + brow
		row.insert(5, [lerpf(shoulder[0], seam[0], end), lerpf(shoulder[1], seam[1], end)])
		row.append([-0.70, return_edge[1] + 0.025])
	c.fascia(s, rows, [c.finish(RUBBER), c.finish(LOOK.pad), c.finish(LOOK.pad.lightened(0.09)),
			c.finish(RUBBER), c.finish(RED), c.finish(RED.darkened(0.40)), c.finish(RUBBER)], 3)
	var tray := c.eye + Vector3(0.668, -0.1915, -0.819)
	var corner := Vector3(0.182, 0, 0.059)
	s.quad(tray - corner, tray + Vector3(corner.x, 0, -corner.z), tray + corner,
			tray + Vector3(-corner.x, 0, corner.z), c.finish(RUBBER), Vector3.UP)
	var glove := c.eye + Vector3(0.655, -0.288, -0.741)
	var lid := c.finish(RED.darkened(0.10))
	var top := glove + Vector3(-0.154, 0.030, 0.019)
	var bottom := glove + Vector3(-0.148, -0.052, -0.017)
	s.quad(top, top + Vector3.RIGHT * 0.271, bottom + Vector3.RIGHT * 0.260, bottom, lid, Vector3.BACK)
	c.panel(s, glove + Vector3(-0.01, 0.011, 0.014), 0.066, 0.006, c.finish(RED.darkened(0.65)))
	s.box(glove + Vector3(-0.01, 0.001, 0.012), Vector3(0.048, 0.010, 0.010), c.finish(RUBBER), true)
	var vent := c.eye + Vector3(0.776, -0.247, -0.729)
	s.box(vent, Vector3(0.071, 0.027, 0.025), c.finish(RUBBER), true)
	c.panel(s, vent + Vector3.BACK * 0.013, 0.054, 0.004, c.finish(LOOK.pad.lightened(0.26)))


## The clip-in radio and rotary heater controls sit in one moulded centre console.
static func _controls(c: Cabin, s: Shape) -> void:
	var at := c.eye + Vector3(0.276, -0.277, -0.659)
	s.box(at + Vector3(0, -0.031, 0), Vector3(0.190, 0.132, 0.027), c.finish(RUBBER), true)
	c.panel(s, at + Vector3(0, 0.02, 0.014), 0.170, 0.037, c.finish(Cabin.INK))
	c.panel(s, at + Vector3(-0.014, 0.021, 0.015), 0.109, 0.020, c.lamp(GREEN, 0.74))
	for i in range(5 if c.rich else 3):
		c.panel(s, at + Vector3(i * 0.016 - 0.048, 0.021, 0.016), 0.008, 0.009, c.finish(RUBBER))
	c.pod(s, at + Vector3(0.064, 0.02, 0.015), 0.014, LOOK.trim, c.finish(RUBBER), 8)
	for i in range(-1, 2):
		var knob := at + Vector3(0.052 * i, -0.038, 0.018)
		c.pod(s, knob, 0.022, LOOK.pad.lightened(0.23), c.finish(Cabin.INK), 8)
		c.panel(s, knob + Vector3(0.004 * i, 0.008, 0.005), 0.003, 0.008, c.finish(LOOK.trim))


## The elbow bolts to the console shoulder and the jaws hold the phone at its sides.
static func _phone(c: Cabin, s: Shape) -> void:
	var foot := c.eye + Vector3(0.408, -0.259, -0.678)
	var elbow := foot + Vector3(0.021, -0.017, 0.037)
	var mount := foot + Vector3(0.025, 0.032, 0.052)
	c.beam(s, foot, elbow, 0.015, c.finish(RUBBER))
	c.beam(s, elbow, mount, 0.015, c.finish(RUBBER))
	s.xform = Transform3D(Basis.from_euler(Vector3(-0.1, -0.28, -0.13)), mount)
	s.box(Vector3.ZERO, Vector3(0.058, 0.100, 0.012), c.finish(LOOK.pad), true)
	c.panel(s, Vector3(0, 0.002, 0.0062), 0.048, 0.087, c.finish(Color("#202e32")))
	for side: float in [-1.0, 1.0]:
		s.box(Vector3(0.028 * side, -0.014, 0.003), Vector3(0.010, 0.020, 0.014), c.finish(RUBBER), true)
	if c.rich:
		for i in range(-2, 3):
			c.panel(s, Vector3(0, 0.014 * i, 0.0065), 0.043, 0.002, c.finish(LOOK.pad))
	var route := c.lamp(Color("#53d7df"), 0.66)
	c.panel(s, Vector3(-0.010, -0.014, 0.007), 0.004, 0.030, route)
	c.panel(s, Vector3(0, 0, 0.007), 0.024, 0.004, route)
	c.panel(s, Vector3(0.010, 0.013, 0.007), 0.004, 0.026, route)
	c.pod(s, Vector3(0.010, 0.026, 0.008), 0.006, LOOK.pad, c.lamp(Color("#ff9347"), 0.72), 6)
	s.xform = Transform3D.IDENTITY


## The open end faces the driver, with toasted bread around the meat and a lettuce leaf over the foil.
static func _delivery(c: Cabin, s: Shape) -> void:
	var mouth := c.eye + Vector3(0.527, -0.152, -0.782)
	var axis := Vector3(-0.979, 0, 0.204).normalized()
	var foil: Array = [c.finish(Cabin.SILVER), c.finish(Color("#9daab0")), c.finish(Color("#e3e8eb"))]
	var hem: Array[float] = [0.026, 0.033, 0.042, 0.026, 0.036, 0.032, 0.038, 0.043]
	var bread := c.finish(Color("#d6aa70"))
	var meat := Color("#81502e")
	var filling: Array[Color] = [meat, Color("#b35635"), meat, Color("#9d6944"), meat,
			Color("#774324"), Color("#65913f"), Color("#80a64b")]
	for i in 8:
		var a := Vector3.UP.rotated(axis, TAU * (i + 0.5) / 8)
		var b := Vector3.UP.rotated(axis, TAU * (i + 1.5) / 8)
		var a_foil := mouth - axis * hem[i] + a * 0.046
		var b_foil := mouth - axis * hem[(i + 1) % 8] + b * 0.046
		var tail := mouth - axis * 0.181 - Vector3.UP * 0.012
		var a_tail := tail + a * 0.031
		var b_tail := tail + b * 0.031
		var out := a + b
		## The foil creases catch the light along the driver-facing side.
		if i >= 5 and (c.rich or i == 6):
			var fold := a_tail.lerp(b_foil, 0.36) + out.normalized() * 0.008
			s.tri(a_tail, b_tail, fold, foil[1], out)
			s.tri(b_tail, b_foil, fold, foil[0], out)
			s.tri(b_foil, a_foil, fold, foil[2], out)
			s.tri(a_foil, a_tail, fold, foil[0], out)
		else:
			s.tri(a_tail, b_tail, b_foil, foil[i % 3], out)
			s.tri(a_tail, b_foil, a_foil, foil[(i + 1) % 3], out)
		s.tri(a_tail, b_tail, tail - axis * 0.012, foil[0], -axis)
		s.quad(a_foil, b_foil, mouth + b * 0.043, mouth + a * 0.043, bread, a + b)
		s.quad(mouth + a * 0.043, mouth + b * 0.043, mouth + b * 0.033, mouth + a * 0.033, bread, axis)
		s.tri(mouth - axis * 0.007, mouth + a * 0.033, mouth + b * 0.033, c.finish(filling[i]), axis)
	var leaf := mouth + Vector3(-0.008, 0.025, 0.007)
	var rib := leaf + Vector3(-0.014, 0.018, 0.013)
	var tip := leaf + Vector3(-0.045, 0.026, 0.016)
	var lime := c.finish(Color("#95ba48"))
	var green := c.finish(Color("#578238"))
	s.tri(leaf, rib, leaf + Vector3(0.016, 0.026, 0.015), lime, Vector3.BACK)
	s.tri(leaf, rib, leaf + Vector3(-0.025, 0.003, 0.024), green, Vector3.BACK)
	s.tri(tip, rib, leaf + Vector3(-0.014, 0.032, 0.008), lime, Vector3.BACK)
	s.tri(tip, rib, leaf + Vector3(-0.025, 0.003, 0.024), green, Vector3.BACK)
	var tomato := mouth + axis * 0.004 + Vector3(-0.006, -0.003, 0)
	s.tri(tomato + Vector3.UP * 0.008, tomato + Vector3(-0.015, -0.005, 0.002),
			tomato + Vector3(0.005, -0.010, 0.011), c.finish(Color("#c76340")), axis)
	var sauce := c.eye + Vector3(0.787, -0.191, -0.788)
	var cream := c.finish(Color("#f3efe3"))
	var cap := c.finish(Color("#dd4233"))
	for i in 6:
		var a := Vector3.BACK.rotated(Vector3.UP, TAU * i / 6)
		var b := Vector3.BACK.rotated(Vector3.UP, TAU * (i + 1) / 6)
		var shoulder := sauce + Vector3.UP * 0.053
		var neck := sauce + Vector3.UP * 0.071
		var top := sauce + Vector3.UP * 0.093
		s.quad(sauce + a * 0.022, sauce + b * 0.022, shoulder + b * 0.021, shoulder + a * 0.021, cream, a + b)
		s.quad(shoulder + a * 0.021, shoulder + b * 0.021, neck + b * 0.013, neck + a * 0.013, cream, a + b)
		s.quad(neck + a * 0.013, neck + b * 0.013, top + b * 0.010, top + a * 0.010, cap, a + b)
		s.tri(top, top + a * 0.010, top + b * 0.010, cap, Vector3.UP)


## The short stick comes out of a rubber gaiter in the sloping console.
static func _gear(c: Cabin, s: Shape) -> void:
	var boot := c.eye + Vector3(0.293, -0.388, -0.568)
	var knob := c.eye + Vector3(0.322, -0.283, -0.535)
	s.box(boot + Vector3(0, -0.025, -0.037), Vector3(0.162, 0.080, 0.218), c.finish(RED.darkened(0.40)), true)
	var neck := boot + Vector3.UP * 0.045
	for i in 8:
		var a := Vector3.BACK.rotated(Vector3.UP, TAU * i / 8)
		var b := Vector3.BACK.rotated(Vector3.UP, TAU * (i + 1) / 8)
		var leather := c.finish(RUBBER if i % 2 == 0 else LOOK.pad)
		s.quad(boot + a * 0.051, boot + b * 0.051, neck + b * 0.011, neck + a * 0.011, leather, a + b)
	c.beam(s, neck - Vector3.UP * 0.010, knob, 0.016, c.finish(Cabin.SILVER))
	var white := c.finish(Color("#eeeae0"))
	var n := 12 if c.rich else 8
	for i in n:
		var a := Vector3.BACK.rotated(Vector3.UP, TAU * i / n)
		var b := Vector3.BACK.rotated(Vector3.UP, TAU * (i + 1) / n)
		for side: float in [-1.0, 1.0]:
			var up := Vector3.UP * side
			var hi := knob + up * 0.020
			var aa := knob + 0.030 * a
			var bb := knob + 0.030 * b
			var cc := hi + 0.020 * b
			var dd := hi + 0.020 * a
			s.quad_flat(aa, bb, cc, dd, white, a + b + up)
			s.tri(dd, cc, knob + up * 0.028, white, up)
			if c.rich or side > 0:
				var p := (aa + bb + cc + dd) * 0.25 + (a + b) * 0.0008
				var u := (bb - aa).normalized() * 0.003
				var v := ((cc + dd) - (aa + bb)).normalized() * 0.003
				s.quad(p - u, p - v, p + u, p + v, c.finish(LOOK.pad), a + b)


## The door pull is recessed above the red insert and the armrest is clipped into it.
static func _door(c: Cabin, s: Shape) -> void:
	var right_far: Vector3 = c.sills[1][0]
	var right_near: Vector3 = c.sills[1][1]
	s.quad(right_far, right_near, right_near + Vector3.DOWN * 0.67,
			right_far + Vector3.DOWN * 0.67, c.finish(LOOK.pad), Vector3.LEFT)
	var far: Vector3 = c.sills[0][0]
	var near: Vector3 = c.sills[0][1]
	var end := far.lerp(near, 0.78) + Vector3(0.006, -0.13, 0)
	var start := far.lerp(near, 0.19) + Vector3(0.006, -0.084, 0)
	s.quad(start, end, end + Vector3.DOWN * 0.14, start + Vector3.DOWN * 0.11, c.finish(RED), Vector3.RIGHT)
	var pull := start.lerp(end, 0.27) + Vector3(0.006, 0.028, 0)
	s.box(pull, Vector3(0.018, 0.037, 0.104), c.finish(RUBBER), true)
	s.box(pull + Vector3(0.011, 0, 0.007), Vector3(0.008, 0.012, 0.069), c.finish(LOOK.trim), true)
	c.beam(s, start + Vector3(0.02, -0.054, 0.048), end + Vector3(0.02, -0.048, -0.078), 0.036, c.finish(RUBBER))


static func _mirror(c: Cabin, s: Shape) -> void:
	## Back the centre seam where the two halves of the header meet.
	c.panel(s, c.eye + Vector3(0, 0.188, -0.365), 0.49, 0.048, c.finish(LOOK.pad))
	var d := c.eye.z - c.mirror.z
	s.box(c.mirror + Vector3.FORWARD * 0.009, Vector3(0.403 * d, 0.127 * d, 0.016), c.finish(RUBBER), true)
	c.beam(s, c.mirror + Vector3(0, 0.052 * d, -0.008),
			c.mirror + Vector3(0, 0.115 * d, 0.007), 0.012, c.finish(RUBBER))
	c.mirror_glass(s)


static func wheel(c: Cabin, w: Shape) -> void:
	var crest := c.rim(w, Cabin.round_rim(24 if c.rich else 16), 0.174, 0.023, RUBBER)
	for angle: float in [-9.0, 189.0]:
		c.spoke(w, crest, angle, 0.029, c.finish(LOOK.pad))
		if c.rich:
			c.spoke(w, crest, angle, 0.009, c.finish(LOOK.trim), 0.013, 0.78)
	c.pod(w, Vector3.BACK * 0.017, 0.052, LOOK.pad, c.finish(RUBBER), 8)
	c.panel(w, Vector3(0, -0.005, 0.022), 0.031, 0.006, c.finish(RED))
