extends RefCounted
## Mjata is a bare little roadster with a painted dash and a wooden wheel.
## The roof never goes up, so a rubber duck has a cup full of rainwater to itself.

const Cabin := preload("res://scripts/cabin.gd")
const Shape := Cabin.Models.Shape
const LOOK := {
	"pad": Color("#292736"), "trim": Color("#c9b593"), "light": Color("#ecf6d3"),
	"pillar": 0.026, "sill_drop": 0.020, "painted": true, "open": true,
}
const RUBBER := Color("#24232b")
const WOOD := Color("#bb7844")
const CUP := Vector3(0.535, -0.193, -0.854)

static func build(c: Cabin, s: Shape, paint: Color, _stripe: Color) -> void:
	_windscreen(c, s, paint)
	_bonnet(c, s, paint)
	_dash(c, s, paint)
	_clocks(c, s)
	_controls(c, s)
	_console(c, s)
	_doors(c, s)
	_mirror(c, s)
	_duck(c, s)

## Shave the inside edge of the windscreen bar along the glass to clear the road.
static func _windscreen(c: Cabin, s: Shape, paint: Color) -> void:
	const CLEAR := 0.242
	for i in s.pos.size():
		var point := s.pos[i]
		if is_equal_approx(point.y, c.glass_high.y - 0.005) and absf(point.z - c.glass_high.z) < 0.018:
			point.y = c.eye.y + (c.eye.z - point.z) * CLEAR
			s.pos[i] = point
			if s.nrm[i].y < -0.9:
				s.nrm[i] = Vector3(0, -1, -CLEAR).normalized()
	for side: float in [-1.0, 1.0]:
		var joint := Vector3(side * c.glass_high.x, c.glass_high.y + 0.002, c.glass_high.z + 0.004)
		s.box(joint, Vector3(0.030, 0.029, 0.028), c.finish(paint))

## The passenger lid follows the bonnet slope, with a bevel inside its panel gap.
static func _bonnet(c: Cabin, s: Shape, paint: Color) -> void:
	const SLOPE := 0.150
	const DROP := 0.038
	s.xform.origin.y = -DROP
	c.bonnet(s, [-1.0, -0.58, 0.58, 1.0],
			[c.finish(paint.darkened(0.07)), c.finish(paint), c.finish(paint.darkened(0.07))], [SLOPE, SLOPE, SLOPE, SLOPE])
	s.xform = Transform3D.IDENTITY
	var outline := Cabin.round_rim(8, 0.85, 0.91, 0.91)
	var gap := c.finish(paint.darkened(0.56))
	var lid := c.finish(paint.lightened(0.06))
	var at := Vector3(0.607, c.eye.y - (c.eye.z + 1.26) * SLOPE - DROP + 0.001, -1.26)
	var plane := Basis(Vector3.RIGHT * 0.151, Vector3(0, SLOPE, 1) * 0.167, Vector3.UP)
	for i in outline.size():
		var u := plane * outline[i]
		var v := plane * outline[(i + 1) % outline.size()]
		var top_a := u * 0.86 + Vector3.UP * (0.012 + u.z * 0.044)
		var top_b := v * 0.86 + Vector3.UP * (0.012 + v.z * 0.044)
		s.quad(at + u, at + v, at + v * 0.94, at + u * 0.94, gap, Vector3.UP)
		s.quad(at + u * 0.94, at + v * 0.94, at + top_b, at + top_a, lid, Vector3.UP)
		s.tri(at + Vector3.UP * 0.012, at + top_a, at + top_b, lid, Vector3.UP)

## A rolled brow over a painted face that swells into the radio and sweeps back at both doors.
static func _dash(c: Cabin, s: Shape, paint: Color) -> void:
	var rows: Array = []
	var shelf: Array = []
	var cowl: Array = []
	for profile: Vector3 in [Vector3(-0.47, -0.78, -0.013), Vector3(-0.34, -0.735, -0.004),
			Vector3(-0.18, -0.705, 0), Vector3(0.18, -0.705, 0), Vector3(0.26, -0.677, 0),
			Vector3(0.445, -0.677, 0), Vector3(0.49, -0.677, 0), Vector3(0.59, -0.742, 0),
			Vector3(0.625, -0.742, 0), Vector3(0.83, -0.742, 0), Vector3(1.13, -0.80, -0.012)]:
		var front := profile.y
		var drop := profile.z
		var shelf_edge := minf(-0.737, front - 0.029)
		cowl.append([profile.x, [-0.209, -1.012], [-0.193, -0.935]])
		shelf.append([profile.x, [-0.193, -0.935], [-0.193, shelf_edge]])
		rows.append([profile.x, [-0.193, shelf_edge], [-0.206 + drop, front - 0.012],
				[-0.228 + drop, front], [-0.322 + drop, front - 0.006],
				[-0.367 + drop, front - 0.066], [-0.70, front - 0.085]])
	c.fascia(s, cowl, [c.finish(Cabin.INK)])
	var pad := c.finish(LOOK.pad)
	c.fascia(s, shelf.slice(0, 6), [pad])
	c.fascia(s, shelf.slice(8), [pad])
	var below_cup := shelf.slice(5, 9)
	for row: Array in below_cup:
		row[1] = [-0.193, -0.773]
	c.fascia(s, below_cup, [pad])
	c.fascia(s, rows, [pad, c.finish(RUBBER), c.finish(paint), c.finish(paint.darkened(0.23)), c.finish(RUBBER)], 2)
	# The kick panel steps inward from the driver's door under the outer vent.
	var a := c.eye + Vector3(-0.429, -0.365, -0.804)
	var b := c.eye + Vector3(-0.224, -0.372, -0.784)
	var d := c.eye + Vector3(-0.429, -0.67, -0.676)
	var heel := c.eye + Vector3(-0.295, -0.62, -0.702)
	s.quad(a, b, heel, d, c.finish(LOOK.pad.lightened(0.08)), Vector3.BACK)
	s.quad(b, heel, heel + Vector3(0.012, 0, -0.044), b + Vector3(0.012, 0, -0.026), pad, Vector3.RIGHT)

## The hood is a half cylinder with a recessed face. Its lip hides the clock barrels.
static func _clocks(c: Cabin, s: Shape) -> void:
	var centre := c.eye + Vector3(0, -0.204, -0.651)
	var pad := c.finish(LOOK.pad)
	var first := s.pos.size()
	var sides := 14 if c.rich else 10
	var arc: Array[Vector3] = []
	for i in sides + 1:
		arc.append(Cabin.circle(PI * (float(i) / sides - 0.5)) * Vector3(0.164, 0.144, 0))
	var back := Vector3.FORWARD * 0.20
	var inset := Vector3.FORWARD * 0.015
	for i in sides:
		var a := arc[i]
		var b := arc[i + 1]
		s.quad(centre + a, centre + b, centre + b + back, centre + a + back, pad, a + b)
		s.tri(centre + back, centre + b + back, centre + a + back, pad, Vector3.FORWARD)
		s.quad(centre + a, centre + b, centre + inset + b * 0.91, centre + inset + a * 0.91, pad, Vector3.BACK)
		s.tri(centre + inset, centre + inset + a * 0.91, centre + inset + b * 0.91, c.finish(Cabin.INK), Vector3.BACK)
	s.smooth_from(first)
	var marks := c.lamp(LOOK.light, 0.85)
	var dial := c.finish(Color("#111219"))
	for side: float in [-1.0, 1.0]:
		c.clock(s, centre + Vector3(side * 0.072, 0.063, -0.010), 0.052,
				LOOK.trim.darkened(0.2), marks, dial, side > 0.0, 10)
	var oil := centre + Vector3(0, 0.091, -0.010)
	c.pod(s, oil, 0.019, LOOK.trim, dial, 8)
	c.panel(s, oil + Vector3(0.003, 0.005, 0.006), 0.009, 0.003, marks)
	c.beam(s, oil + Vector3.BACK * 0.006, oil + Vector3(-0.009, 0.007, 0.006), 0.002, c.finish(Cabin.RED))

static func _controls(c: Cabin, s: Shape) -> void:
	for at: Vector3 in [Vector3(-0.315, -0.278, -0.725), Vector3(0.283, -0.277, -0.677),
			Vector3(0.427, -0.277, -0.677), Vector3(0.778, -0.274, -0.739)]:
		c.pod(s, c.eye + at, 0.043, Cabin.SILVER, c.finish(Cabin.INK), 10)
		for i in range(-1, 2):
			c.panel(s, c.eye + at + Vector3(0, i * 0.013, 0.006), 0.056 - absf(i) * 0.009,
					0.005, c.finish(LOOK.pad.lightened(0.16)))
		if c.rich:
			s.box(c.eye + at + Vector3(0.012, 0, 0.007), Vector3(0.008, 0.019, 0.004), c.finish(RUBBER))
	var radio := c.eye + Vector3(0.343, -0.347, -0.657)
	s.box(radio + Vector3.FORWARD * 0.031, Vector3(0.214, 0.054, 0.060), c.finish(RUBBER))
	c.pod(s, radio + Vector3(-0.078, 0, 0.003), 0.024, Cabin.SILVER, c.finish(Cabin.INK), 8)
	c.panel(s, radio + Vector3(0.022, 0.011, 0.001), 0.107, 0.012, c.lamp(LOOK.light, 0.34))
	for i in 3:
		c.panel(s, radio + Vector3(i * 0.038 - 0.004, -0.015, 0.001), 0.023, 0.009, c.finish(LOOK.pad.lightened(0.18)))
	var glove := c.eye + Vector3(0.678, -0.304, -0.744)
	c.panel(s, glove, 0.169, 0.004, c.finish(RUBBER))
	for side: float in [-1.0, 1.0]:
		var edge := glove + Vector3(side * 0.0825, 0, 0)
		var drop := Vector3(0, -0.017, -0.001)
		s.quad(edge, edge + Vector3.RIGHT * 0.004, edge + drop + Vector3.RIGHT * 0.004,
				edge + drop, c.finish(RUBBER), Vector3.BACK)
	s.box(glove + Vector3(0, -0.009, 0.004), Vector3(0.034, 0.010, 0.012), c.finish(RUBBER))

## The short lever rises out of a recessed boot in the sloping transmission tunnel.
static func _console(c: Cabin, s: Shape) -> void:
	var at := c.eye + Vector3(0.487, -0.320, -0.583)
	var dark := c.finish(RUBBER)
	var moulded := c.finish(LOOK.pad)
	var left := at + Vector3(-0.093, 0, -0.075)
	var right := at + Vector3(0.093, 0, -0.075)
	var nose := Vector3(0, -0.096, -0.103)
	s.quad(left, right, right + nose, left + nose, moulded, Vector3.UP)
	for side: float in [-1.0, 1.0]:
		var corner := left if side < 0.0 else right
		s.quad(corner + nose, corner, corner + Vector3.DOWN * 0.24,
				corner + nose + Vector3.DOWN * 0.24, dark, Vector3.RIGHT * side)
	var steel := c.finish(Cabin.SILVER.darkened(0.24))
	for i in 12:
		var u := Vector3.RIGHT.rotated(Vector3.UP, TAU * (i + 0.5) / 12.0)
		var v := Vector3.RIGHT.rotated(Vector3.UP, TAU * (i + 1.5) / 12.0)
		var a := at + u * Vector3(0.093, 0, 0.075) / maxf(absf(u.x), absf(u.z))
		var b := at + v * Vector3(0.093, 0, 0.075) / maxf(absf(v.x), absf(v.z))
		var outer := Vector3(0.063, 0, 0.052)
		var inner := Vector3(0.053, 0, 0.043)
		s.quad(a, b, at + v * outer, at + u * outer, moulded, Vector3.UP)
		s.quad(a, b, b + Vector3.DOWN * 0.24, a + Vector3.DOWN * 0.24, dark, u + v)
		s.quad(at + u * outer, at + v * outer, at + v * inner, at + u * inner, steel, Vector3.UP)
		s.tri(at - Vector3.UP * 0.031, at + u * inner, at + v * inner, dark, Vector3.UP)
	var knob := at + Vector3(0, 0.049, 0.012)
	c.beam(s, at + Vector3.DOWN * 0.031, knob, 0.012, c.finish(Cabin.SILVER))
	_ball(s, knob, Vector3.ONE * 0.020, c.finish(WOOD.lightened(0.10)), 10 if c.rich else 8)

## The padded door cards follow the painted sills and meet the dash at the windscreen foot.
static func _doors(c: Cabin, s: Shape) -> void:
	for i in 2:
		var into := Vector3.RIGHT if i == 0 else Vector3.LEFT
		var far := c.sills[i][0] + into * 0.003
		var near := c.sills[i][1] + into * 0.003
		s.quad(far, near, near + Vector3.DOWN * 0.69, far + Vector3.DOWN * 0.69, c.finish(RUBBER), into)
		var grip := far.lerp(near, 0.42) + Vector3.DOWN * 0.092
		var a := grip + Vector3(0, 0.014, -0.10)
		var b := grip + Vector3(0, 0.021, 0.13)
		var inner := b + into * 0.042
		var d := a + into * 0.024
		var drop := Vector3.DOWN * 0.026
		s.quad(a, b, inner, d, c.finish(LOOK.pad.lightened(0.23)), Vector3.UP)
		s.quad(d, inner, inner + drop, d + drop, c.finish(LOOK.pad), into)
		s.quad(a, d, d + drop, a + drop, c.finish(LOOK.pad), Vector3.FORWARD)
		s.box(grip + Vector3(0, 0.048, -0.068) + into * 0.006, Vector3(0.019, 0.025, 0.07), c.finish(Cabin.INK))
		s.box(grip + Vector3(0, 0.048, -0.068) + into * 0.018, Vector3(0.008, 0.008, 0.045), c.finish(Cabin.SILVER))

static func _mirror(c: Cabin, s: Shape) -> void:
	c.mirror.y -= 0.099
	var depth := c.eye.z - c.mirror.z
	var at := c.mirror + Vector3.FORWARD * 0.001
	var edge := Cabin.round_rim(8, 0.85, 0.88, 0.88)
	var case_finish := c.finish(RUBBER)
	for i in edge.size():
		var a := edge[i] * Vector3(0.236, 0.078, 0) * depth
		var b := edge[(i + 1) % edge.size()] * Vector3(0.236, 0.078, 0) * depth
		s.tri(at, at + a, at + b, case_finish, Vector3.BACK)
		s.quad(at + a, at + b, at + b + Vector3.FORWARD * 0.022,
				at + a + Vector3.FORWARD * 0.022, case_finish, a + b)
	c.beam(s, at + Vector3(0, 0.02, -0.010), Vector3(at.x, c.glass_high.y + 0.008, c.glass_high.z),
			0.022, case_finish)
	c.mirror_glass(s, Vector2(0.155, 0.043))

## The pad closes around the cup's chrome lip, just above the rainwater.
static func _duck(c: Cabin, s: Shape) -> void:
	var cup := c.eye + CUP
	var water := cup - Vector3.UP * 0.006
	var pad := c.finish(LOOK.pad)
	var chrome := c.finish(Cabin.SILVER)
	var blue := c.finish(Color("#69acce"))
	var rim := cup + Vector3.UP * 0.002
	for i in 12:
		var a := Vector3.RIGHT.rotated(Vector3.UP, TAU * (i + 0.5) / 12.0)
		var b := Vector3.RIGHT.rotated(Vector3.UP, TAU * (i + 1.5) / 12.0)
		var u := cup + a * Vector3(0.09, 0, 0.081) / maxf(absf(a.x), absf(a.z))
		var v := cup + b * Vector3(0.09, 0, 0.081) / maxf(absf(b.x), absf(b.z))
		s.quad(u, v, rim + b * 0.075, rim + a * 0.075, pad, Vector3.UP)
		s.quad(rim + a * 0.075, rim + b * 0.075, rim + b * 0.064, rim + a * 0.064, chrome, Vector3.UP)
		s.quad(rim + a * 0.064, rim + b * 0.064, water + b * 0.064, water + a * 0.064, c.finish(RUBBER), -a - b)
		s.tri(water, water + a * 0.064, water + b * 0.064, blue, Vector3.UP)
	s.xform = Transform3D(Basis(Vector3.UP, -0.91), water + Vector3.UP * 0.011)
	var yellow := c.finish(Color("#ffd33b"))
	_ball(s, Vector3.ZERO, Vector3(0.032, 0.025, 0.055), yellow, 6)
	_ball(s, Vector3(0, 0.039, 0.023), Vector3(0.022, 0.024, 0.022), yellow, 6)
	s.box(Vector3(0, 0.033, 0.047), Vector3(0.032, 0.011, 0.028), c.finish(Color("#ff862a")))
	for side: float in [-1.0, 1.0]:
		var eye := Vector3(side * 0.017, 0.044, 0.034)
		s.tri(eye + Vector3(0, 0.006, 0), eye + Vector3(0, -0.004, 0.006),
				eye + Vector3(0, -0.005, -0.005), c.finish(Cabin.INK), Vector3.RIGHT * side)
	s.xform = Transform3D.IDENTITY

## A ball with a broad belt and a smaller crown reads as round under a low sun.
static func _ball(s: Shape, at: Vector3, radii: Vector3, f: Array, sides: int) -> void:
	for i in sides:
		var a := Vector3.RIGHT.rotated(Vector3.UP, TAU * i / sides) * radii
		var b := Vector3.RIGHT.rotated(Vector3.UP, TAU * (i + 1) / sides) * radii
		var high := Vector3.UP * radii.y
		var crown := high * 0.66
		s.tri(at + a, at + b, at - high, f, a + b - high)
		s.quad(at + a, at + b, at + b * 0.74 + crown, at + a * 0.74 + crown, f, a + b)
		s.tri(at + a * 0.74 + crown, at + b * 0.74 + crown, at + high, f, Vector3.UP)

static func wheel(c: Cabin, w: Shape) -> void:
	var crest := c.rim(w, Cabin.round_rim(32 if c.rich else 20), 0.125, 0.018, WOOD)
	for angle: float in [14.0, 166.0, 270.0]:
		c.spoke(w, crest, angle, 0.032, c.finish(Cabin.SILVER))
		var along := Vector3(cos(deg_to_rad(angle)), sin(deg_to_rad(angle)), 0)
		for radius: float in [0.064, 0.094]:
			c.pod(w, along * radius + Vector3.BACK * 0.011, 0.009, LOOK.trim.darkened(0.2), c.finish(Cabin.INK), 6)
	c.pod(w, Vector3.BACK * 0.027, 0.041, Cabin.SILVER, c.finish(RUBBER), 10)
