extends RefCounted
## A violet wedge with a fighter's centre console. The instruments have cat ears, and the passenger dash bears their claws.

const Cabin := preload("res://scripts/cabin.gd")
const Shape := Cabin.Models.Shape
const LOOK := {
	"pad": Color("#332639"), "trim": Color("#fb529f"), "light": Color("#ff99ce"),
	"header": [0.26, 0.33, 0.37, 0.33, 0.26], "pillar": 0.049,
	"left_pillar": 0.045, "sill_drop": 0.055,
}
const RIDGE := Color("#594760")
const DARK := Color("#211a2b")
const METAL := Color("#aca3b0")
const AMBER := Color("#f2a71b")


static func build(c: Cabin, s: Shape, paint: Color, _stripe: Color) -> void:
	c.bonnet(s, [-1.0, -0.67, 0.67, 1.0], [c.finish(paint), c.finish(paint.darkened(0.47)), c.finish(paint)],
			[0.186, 0.207, 0.207, 0.186])
	## A light ridge hangs over the recessed knee panel. The passenger wedge meets it at the brace.
	var join := [0.45, [-0.223, -1.016], [-0.201, -0.88], [-0.207, -0.726], [-0.212, -0.625],
			[-0.280, -0.555], [-0.359, -0.518], [-0.82, -0.61]]
	c.fascia(s, [
		[-0.57, [-0.183, -1.016], [-0.211, -0.87], [-0.221, -0.79], [-0.257, -0.733], [-0.277, -0.801], [-0.377, -0.72], [-0.82, -0.76]],
		[-0.26, [-0.217, -1.016], [-0.201, -0.87], [-0.202, -0.75], [-0.244, -0.636], [-0.271, -0.707], [-0.377, -0.649], [-0.82, -0.73]],
		[0.07, [-0.218, -1.016], [-0.193, -0.88], [-0.193, -0.73], [-0.216, -0.623], [-0.264, -0.698], [-0.375, -0.661], [-0.82, -0.73]],
		[0.32, [-0.218, -1.016], [-0.193, -0.88], [-0.193, -0.73], [-0.238, -0.651], [-0.280, -0.720], [-0.378, -0.642], [-0.82, -0.71]],
		join,
	], [c.finish(RIDGE), c.finish(RIDGE.darkened(0.34)), c.finish(RIDGE.lightened(0.10)),
			c.finish(DARK.darkened(0.30)), c.finish(DARK.lightened(0.025)), c.finish(DARK.darkened(0.12))], 3)
	c.fascia(s, [join,
		[0.55, [-0.228, -1.016], [-0.205, -0.88], [-0.201, -0.743], [-0.211, -0.703], [-0.288, -0.650], [-0.365, -0.597], [-0.82, -0.69]],
		[0.95, [-0.228, -1.016], [-0.205, -0.88], [-0.201, -0.743], [-0.211, -0.703], [-0.288, -0.650], [-0.365, -0.597], [-0.82, -0.69]],
		[1.24, [-0.185, -1.016], [-0.217, -0.91], [-0.228, -0.80], [-0.233, -0.766], [-0.298, -0.692], [-0.356, -0.62], [-0.82, -0.65]],
	], [c.finish(RIDGE), c.finish(LOOK.pad), c.finish(RIDGE.lightened(0.08)),
			c.finish(RIDGE.darkened(0.14)), c.finish(RIDGE.darkened(0.14)), c.finish(DARK)], 3)
	_cluster(c, s)
	var inlet := c.eye + Vector3(-0.285, -0.320, -0.682)
	s.xform = Transform3D(Basis(Vector3.RIGHT, -0.51), inlet)
	_vent(c, s, Vector3.ZERO, 0.035)
	s.xform = Transform3D.IDENTITY
	_passenger(c, s)
	_console(c, s, paint)
	_doors(c, s)
	var mirror_scale := c.eye.z - c.mirror.z
	var frame := PackedVector2Array([Vector2(-0.202, 0.034), Vector2(-0.162, 0.075), Vector2(0.165, 0.075),
			Vector2(0.202, 0.036), Vector2(0.202, -0.039), Vector2(0.159, -0.073),
			Vector2(-0.173, -0.073), Vector2(-0.202, -0.038)])
	for i in frame.size():
		frame[i] *= mirror_scale
	_plate(s, c.mirror + Vector3.FORWARD * 0.002, frame, Vector3.FORWARD * 0.017, c.finish(DARK), c.finish(RIDGE))
	c.beam(s, c.mirror + Vector3(0, 0.015, -0.008), c.mirror + Vector3(0, 0.032, -0.05), 0.014, c.finish(DARK))
	c.mirror_glass(s, Vector2(0.178, 0.053))


## A wide cluster on its own cowl leaves space between the wheel and the windscreen.
static func _cluster(c: Cabin, s: Shape) -> void:
	var at := c.eye + Vector3(0, -0.147, -0.746)
	var outline := PackedVector2Array([Vector2(-0.177, 0.013), Vector2(-0.120, 0.069), Vector2(0.120, 0.069),
			Vector2(0.177, 0.013), Vector2(0.137, -0.062), Vector2(-0.137, -0.062)])
	_plate(s, at, outline, Vector3(0, -0.040, -0.168), c.finish(RIDGE), c.finish(LOOK.pad))
	var recess := PackedVector2Array(outline)
	for i in recess.size():
		recess[i] *= 0.91
	_plate(s, at + Vector3.BACK * 0.006, recess, Vector3.FORWARD * 0.006, c.finish(DARK), c.finish(LOOK.trim))
	var marks := c.lamp(LOOK.light, 0.79)
	for side: float in [-1.0, 1.0]:
		c.clock(s, at + Vector3(side * 0.106, -0.006, 0.009), 0.047, RIDGE, marks, c.finish(Cabin.INK), false, 6)
		## The teeth of the cowl project forward so the full pink triangles show above the dials.
		var outer := at + Vector3(side * 0.134, 0.037, 0.018)
		var inner := at + Vector3(side * 0.012, 0.073, 0.018)
		var tip := at + Vector3(side * 0.116, 0.100, -0.011)
		var heel := at + Vector3(side * 0.112, 0.039, -0.049)
		var ear: Array[Vector3] = [outer, inner, tip]
		var inset := (outer + inner + tip) / 3.0 + Vector3.FORWARD * 0.003
		var lip: Array[Vector3] = []
		for point: Vector3 in ear:
			lip.append(inset.lerp(point, 0.81))
		for i in ear.size():
			var j := (i + 1) % ear.size()
			s.quad(ear[i], ear[j], lip[j], lip[i], c.finish(LOOK.pad), Vector3.BACK)
			s.tri(ear[i], heel, ear[j], c.finish(DARK), (ear[i] + ear[j]) * 0.5 - inset)
		s.tri(lip[0], lip[1], lip[2], c.finish(LOOK.trim), Vector3.BACK)
	c.clock(s, at + Vector3(0, 0.011, 0.010), 0.059, LOOK.trim, marks, c.finish(Cabin.INK), true, 6)


static func _vent(c: Cabin, s: Shape, at: Vector3, radius: float) -> void:
	c.pod(s, at, radius, LOOK.trim, c.finish(Cabin.INK), 6)
	for i in range(-1, 2):
		c.panel(s, at + Vector3(0, i * 0.010, 0.005), radius, 0.003, c.finish(METAL.darkened(0.35)))


## The glovebox trim and torn vinyl follow the passenger cheek's slope.
static func _passenger(c: Cabin, s: Shape) -> void:
	var at := c.eye + Vector3(0.659, -0.288, -0.650)
	s.xform = Transform3D(Basis(Vector3.RIGHT, -atan2(0.106, 0.154)), at)
	_vent(c, s, Vector3(-0.058, 0.043, 0.001), 0.036)
	var seam := PackedVector2Array([Vector2(-0.107, -0.041), Vector2(0.139, -0.041),
			Vector2(0.126, -0.069), Vector2(-0.090, -0.069)])
	_plate(s, Vector3.BACK * 0.005, seam, Vector3.FORWARD * 0.005, c.finish(DARK), c.finish(LOOK.pad))
	c.panel(s, Vector3(0.037, -0.049, 0.006), 0.077, 0.009, c.finish(METAL.darkened(0.16)))
	for i in 3:
		_slash(c, s, Vector3(0.027 + i * 0.028, 0.074 - i * 0.002, 0.002))
	s.xform = Transform3D.IDENTITY


## A curved rip exposes pale foam beside the lifted edge of the vinyl.
static func _slash(c: Cabin, s: Shape, tip: Vector3) -> void:
	var foam := c.finish(Color("#dfc9be"))
	var lip := c.finish(DARK)
	var steps := 6 if c.rich else 4
	var prev := PackedVector3Array()
	for i in steps + 1:
		var t := float(i) / steps
		var bow := sin(PI * t)
		var middle := tip + Vector3(-0.078 * t + 0.013 * bow, -0.092 * t, 0)
		var width := Vector3(0.009, -0.008, 0) * bow
		var edge := PackedVector3Array([middle - width * 0.5, middle + width * 0.19,
				middle + width * 0.5 + Vector3.BACK * (0.002 * bow)])
		if i > 0:
			s.quad(prev[0], prev[1], edge[1], edge[0], foam, Vector3.BACK)
			s.quad(prev[1], prev[2], edge[2], edge[1], lip, Vector3.BACK)
		prev = edge


## The metal Y ties the two dash wings to the raised tunnel under the radio.
static func _console(c: Cabin, s: Shape, paint: Color) -> void:
	var at := c.eye + Vector3(0.397, -0.270, -0.571)
	var metal := c.finish(METAL)
	var throat := at + Vector3(0, -0.015, 0.023)
	for side: float in [-1.0, 1.0]:
		var wing := at + Vector3(side * (0.135 if side < 0 else 0.113), 0.057, -0.049)
		var join := throat + Vector3(side * 0.019, -0.007, 0.002)
		s.quad(wing, wing + Vector3(side * 0.012, -0.023, -0.007),
				join, throat, metal, Vector3.BACK)
		s.quad(wing, wing + Vector3.FORWARD * 0.092, throat + Vector3.FORWARD * 0.038,
				throat, c.finish(RIDGE), Vector3.UP)
		var foot := at + Vector3(-0.036 + side * 0.016, -0.029, 0.069)
		var spine := at + Vector3(-0.036, -0.025, 0.068)
		s.quad(throat, join, foot, spine, c.finish(METAL.darkened(0.14) if side < 0 else METAL), Vector3.UP)
		s.quad(join, join + Vector3.DOWN * 0.016, foot + Vector3.DOWN * 0.009, foot,
				c.finish(RIDGE), Vector3(side, 0, 0))
	var radio := at + Vector3(0.012, 0.042, -0.047)
	var bezel := PackedVector2Array([Vector2(-0.062, 0.009), Vector2(-0.046, 0.025), Vector2(0.046, 0.025),
			Vector2(0.062, 0.009), Vector2(0.049, -0.022), Vector2(-0.049, -0.022)])
	_plate(s, radio, bezel, Vector3.FORWARD * 0.081, c.finish(DARK), c.finish(LOOK.pad))
	c.panel(s, radio + Vector3(0, 0.008, 0.002), 0.090, 0.012, c.lamp(LOOK.light, 0.55))
	for i in range(4 if c.rich else 2):
		c.panel(s, radio + Vector3(i * 0.025 - 0.038, -0.013, 0.004), 0.013, 0.007, c.finish(AMBER))
	_tunnel(c, s, at, paint)


## A short shifter and a sprung red safety cover sit on the same tunnel.
static func _tunnel(c: Cabin, s: Shape, at: Vector3, paint: Color) -> void:
	var prev: Array[Vector3] = []
	for row: Vector3 in [Vector3(-0.135, -0.038, 0.096), Vector3(0.044, -0.032, 0.118),
			Vector3(0.125, -0.045, 0.110), Vector3(0.33, -0.118, 0.128)]:
		var line: Array[Vector3] = [at + Vector3(-row.z - 0.026, -0.43, row.x),
				at + Vector3(-row.z, row.y - 0.041, row.x), at + Vector3(-row.z + 0.014, row.y, row.x),
				at + Vector3(row.z - 0.030, row.y, row.x), at + Vector3(row.z, row.y - 0.041, row.x),
				at + Vector3(row.z + 0.026, -0.43, row.x)]
		if not prev.is_empty():
			for i in line.size() - 1:
				var colour := DARK if i in [0, 4] else LOOK.pad if i == 2 else RIDGE
				s.quad_flat(prev[i], prev[i + 1], line[i + 1], line[i], c.finish(colour),
						Vector3.UP + Vector3.RIGHT * signf(i - 2))
		prev = line
	var start := at + Vector3(-0.104, -0.028, 0.029)
	var hinge := start + Vector3(0, 0.010, -0.029)
	c.beam(s, hinge + Vector3.LEFT * 0.032, hinge + Vector3.RIGHT * 0.032, 0.009, c.finish(METAL))
	s.xform = Transform3D(Basis(Vector3.RIGHT, -0.42), hinge)
	s.box(Vector3(0, 0.020, 0), Vector3(0.051, 0.041, 0.004), c.finish(Color("#cf3344")), true)
	c.panel(s, Vector3(0, 0.032, 0.003), 0.031, 0.003, c.finish(Color("#f5737c")))
	s.xform = Transform3D(Basis(Vector3.RIGHT, -0.92), start + Vector3(0, 0.009, 0.012))
	s.box(Vector3.FORWARD * 0.009, Vector3(0.053, 0.049, 0.020), c.finish(DARK), true)
	c.pod(s, Vector3.BACK * 0.002, 0.021, paint.lerp(AMBER, 0.70), c.lamp(Color("#ff683d"), 0.68))
	s.xform = Transform3D.IDENTITY
	var gear := at + Vector3(0.081, 0.017, 0.053)
	s.box(gear + Vector3(0, -0.050, -0.017), Vector3(0.051, 0.013, 0.040), c.finish(Cabin.INK))
	c.beam(s, gear + Vector3(0, -0.055, -0.018), gear, 0.014, c.finish(METAL))
	var grip := PackedVector2Array([Vector2(-0.028, 0.001), Vector2(-0.014, 0.020), Vector2(0.014, 0.020),
			Vector2(0.028, 0.001), Vector2(0.014, -0.020), Vector2(-0.014, -0.020)])
	_plate(s, gear, grip, Vector3.FORWARD * 0.029, c.finish(DARK), c.finish(RIDGE))
	c.panel(s, gear + Vector3(0, 0.003, 0.001), 0.020, 0.006, c.finish(AMBER))


## Both handles stand off the door card on short feet.
static func _doors(c: Cabin, s: Shape) -> void:
	for i in 2:
		var inward := Vector3.RIGHT if i == 0 else Vector3.LEFT
		var far := Vector3(c.sills[i][0])
		var near := Vector3(c.sills[i][1])
		var low := Vector3.DOWN * 0.64
		var offset := inward * 0.004 + Vector3.DOWN * 0.045
		s.quad(far + offset, near + offset, near + offset + low, far + offset + low, c.finish(LOOK.pad), inward)
		var a := far.lerp(near, 0.27) + Vector3.DOWN * 0.107
		var b := far.lerp(near, 0.65) + Vector3.DOWN * 0.15
		c.beam(s, a, b, 0.036, c.finish(RIDGE))
		c.beam(s, a - Vector3.UP * 0.011 + inward * 0.018, b - Vector3.UP * 0.011 + inward * 0.018, 0.007, c.finish(LOOK.trim))
		var pull := a.lerp(b, 0.3) + Vector3.UP * 0.037
		var end := pull + Vector3(0, -0.015, 0.122)
		c.beam(s, pull + inward * 0.019, end + inward * 0.019, 0.016, c.finish(METAL))
		c.beam(s, pull, pull + inward * 0.028, 0.014, c.finish(DARK))
		c.beam(s, end, end + inward * 0.028, 0.014, c.finish(DARK))


## Extrude the clockwise cut corners toward the panel's mounting surface.
static func _plate(s: Shape, at: Vector3, outline: PackedVector2Array, back: Vector3, face: Array, edge: Array) -> void:
	for i in outline.size():
		var j := (i + 1) % outline.size()
		var a := Vector3(outline[i].x, outline[i].y, 0)
		var b := Vector3(outline[j].x, outline[j].y, 0)
		s.quad(at + a, at + b, at + b + back, at + a + back, edge, Vector3(a.y - b.y, b.x - a.x, 0))
		if i > 0 and j > 0:
			s.tri(at + Vector3(outline[0].x, outline[0].y, 0), at + a, at + b, face, Vector3.BACK)


static func wheel(c: Cabin, w: Shape) -> void:
	var outline: Array[Vector3] = [Vector3(-0.38, 0.83, 0), Vector3(0.38, 0.83, 0), Vector3(0.85, 0.49, 0),
			Vector3(1, 0.03, 0), Vector3(0.86, -0.33, 0), Vector3(0.50, -0.50, 0), Vector3(-0.50, -0.50, 0),
			Vector3(-0.86, -0.33, 0), Vector3(-1, 0.03, 0), Vector3(-0.85, 0.49, 0)]
	var radius := 0.151
	var grip := 0.028
	var black := Color("#17151d")
	var crest := c.rim(w, outline, radius, grip, black)
	for i in outline.size():
		var j := (i + 1) % outline.size()
		for side: float in [-1.0, 1.0]:
			var a := outline[i] * (radius + grip * side * 0.5)
			var b := outline[j] * (radius + grip * side * 0.5)
			var back := Vector3.FORWARD * 0.013
			w.quad(a, b, b + back, a + back, c.finish(Color("#302735") if side > 0 else black), (a + b) * side)
			if side > 0 and i in [0, 2, 3, 5, 7, 8]:
				for t: float in ([0.22, 0.41, 0.59, 0.78] if c.rich else [0.27, 0.52, 0.77]):
					var edge := a.lerp(b, t)
					var peak := crest[i].lerp(crest[j], t)
					var start := edge.lerp(peak, 0.42) + Vector3.BACK * 0.001
					var end := edge.lerp(peak, 0.91) + Vector3.BACK * 0.001
					var narrow := (b - a).normalized() * 0.0013
					w.quad(start - narrow, start + narrow, end + narrow, end - narrow, c.finish(LOOK.trim), Vector3.BACK)
	for angle: float in [9.0, 171.0, 270.0]:
		c.spoke(w, crest, angle, 0.033, c.finish(RIDGE))
		c.spoke(w, crest, angle, 0.011, c.finish(METAL), 0.016, 0.79)
	var hub := PackedVector2Array([Vector2(-0.067, 0.019), Vector2(-0.036, 0.040), Vector2(0.036, 0.040),
			Vector2(0.067, 0.019), Vector2(0.041, -0.037), Vector2(0, -0.046), Vector2(-0.041, -0.037)])
	_plate(w, Vector3.BACK * 0.030, hub, Vector3.FORWARD * 0.046, c.finish(LOOK.pad), c.finish(RIDGE))
	w.tri(Vector3(-0.013, 0.010, 0.031), Vector3(0.013, 0.010, 0.031),
			Vector3(0, -0.014, 0.031), c.finish(LOOK.trim), Vector3.BACK)
	for side: float in [-1.0, 1.0]:
		var ear := PackedVector2Array([Vector2(-0.020, -0.011), Vector2(side * 0.010, 0.028), Vector2(0.020, -0.011)])
		_plate(w, Vector3(side * 0.040, 0.042, 0.029), ear, Vector3.FORWARD * 0.029, c.finish(LOOK.pad), c.finish(RIDGE))
		for i in 2:
			var a := Vector3(side * 0.021, -0.006 + i * 0.015, 0.031)
			var b := a + Vector3(side * 0.031, -0.009 + i * 0.018, 0)
			w.quad(a, b, b + Vector3.UP * 0.003, a + Vector3.UP * 0.003, c.finish(METAL), Vector3.BACK)
