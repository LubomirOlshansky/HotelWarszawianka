extends RefCounted
## The Porsza's five clocks sit above a narrow cognac leather dash between two rising front wings.
## The kebab-chain boss shifts gears with a tiny steel spit stacked with slices of meat.

const Cabin := preload("res://scripts/cabin.gd")
const Shape := Cabin.Models.Shape
const LOOK := {
	"pad": Color("#6a4a37"), "trim": Color("#e1af71"), "light": Color("#c0e9cb"),
	"pillar": 0.034, "header": [0.32, 0.40, 0.40, 0.40, 0.32],
}
const LEATHER := Color("#a96842")
const DARK := Color("#442c23")
const BLACK := Color("#21201f")
const CHROME := Color("#bdc2be")


static func build(c: Cabin, s: Shape, paint: Color, _stripe: Color) -> void:
	c.bonnet(s, [-0.52, -0.38, 0.38, 0.52],
			[c.finish(paint.darkened(0.10)), c.finish(paint), c.finish(paint.darkened(0.10))],
			[0.20, 0.20, 0.20, 0.20])
	_wings(c, s, paint)
	_dash(c, s)
	_clocks(c, s)
	_controls(c, s)
	_doors(c, s)
	_spit(c, s)
	var depth := c.eye.z - c.mirror.z
	c.beam(s, c.mirror + Vector3(0, 0.026, -0.013), c.mirror + Vector3(0, 0.044, 0.046), 0.010, c.finish(BLACK))
	s.box(c.mirror + Vector3.FORWARD * 0.012, Vector3(0.386, 0.123, 0.045) * depth, c.finish(BLACK), true)
	c.mirror_glass(s, Vector2(0.172, 0.043))


## Share the bonnet's inner edge, then lift the wing crests over the headlamps.
static func _wings(c: Cabin, s: Shape, paint: Color) -> void:
	var body: Dictionary = Cabin.Models.SCULPT[Cabin.Models.PLAYER_BODIES["porsza"]]
	var low := c.glass_low
	var profiles: Array = []
	for row: Array in body.lower:
		if row[0] < low.z - 0.04:
			profiles.append(row)
	profiles.append([low.z + 0.03, 0, low.y - 0.015, low.y, low.x + 0.04])
	var finishes := [c.finish(paint.darkened(0.07)), c.finish(paint.lightened(0.17)), c.finish(paint.darkened(0.06))]
	for side: float in [-1.0, 1.0]:
		var previous := PackedVector3Array()
		for row: Array in profiles:
			var line := PackedVector3Array()
			var depth := c.eye.z - float(row[0])
			var rise := 0.13 * smoothstep(0.96, 1.22, depth) * (1.0 - smoothstep(1.70, 2.42, depth))
			for i in 4:
				var x: float = [0.52, 0.73, 0.88, 1.0][i]
				var taper := 0.048 * absf(depth - 1.52)
				var drop: float = [0.20, 0.169 + taper, 0.15 + taper, 0.174 + taper][i]
				var scale: float = [0.0, 0.74, 1.0, 0.33][i]
				var y := minf(lerpf(row[3], row[2], x) + rise * scale, c.eye.y - depth * drop)
				line.append(Vector3(side * x * float(row[4]), y, row[0]))
			if not previous.is_empty():
				for i in 3:
					s.quad_flat(previous[i], previous[i + 1], line[i + 1], line[i], finishes[i], Vector3.UP)
			previous = line


## The shallow lip wraps toward the doors. The leather face stands upright over a folded knee bolster.
static func _dash(c: Cabin, s: Shape) -> void:
	var stations: Array = [[-0.40, -0.627, -0.664], [-0.23, -0.695, -0.752], [0.38, -0.695, -0.790],
			[0.58, -0.676, -0.765], [0.78, -0.642, -0.730], [0.86, -0.613, -0.703], [1.00, -0.575, -0.665]]
	var rows: Array = []
	var bright := c.finish(LEATHER)
	for station: Array in stations:
		var x: float = station[0]
		var lip: float = station[1]
		var tuck: float = station[2]
		var shelf := -0.164 if x > 0.95 else -0.193
		rows.append([x, [-0.219, -1.025], [shelf, -0.862], [shelf, -0.740], [shelf - 0.004, lip - 0.017],
				[-0.218, lip], [-0.225, lip + 0.002], [-0.301, lip + 0.004], [-0.326, lip + 0.015],
				[-0.362, tuck + 0.008], [-0.650, tuck]])
	c.fascia(s, rows, [c.finish(BLACK), c.finish(LOOK.pad), bright, c.finish(LOOK.pad), c.finish(CHROME),
			bright, c.finish(DARK), c.finish(LOOK.pad), c.finish(BLACK)], 3)


## An oval hood shades all five clocks. The tach takes the high point and leaves the toy's shelf clear.
static func _clocks(c: Cabin, s: Shape) -> void:
	var hood := c.eye + Vector3(0, -0.145, -0.688)
	var count := 24 if c.rich else 16
	var black := c.finish(BLACK)
	var vinyl := c.finish(BLACK.lightened(0.12))
	for i in count:
		var a := c.circle(TAU * i / count) * Vector3(0.183, 0.082, 0)
		var b := c.circle(TAU * (i + 1) / count) * Vector3(0.183, 0.082, 0)
		var face_a := hood + a * 0.93 + Vector3.BACK * 0.012
		var face_b := hood + b * 0.93 + Vector3.BACK * 0.012
		var back := Vector3(0, -0.084, -0.133)
		s.quad(hood + a, hood + b, hood + b * 0.94 + back, hood + a * 0.94 + back, black, a + b + Vector3.FORWARD)
		s.quad(hood + a, hood + b, face_b, face_a, vinyl, Vector3.BACK + a + b)
		s.tri(hood + Vector3.BACK * 0.012, face_a, face_b, black, Vector3.BACK)
	var dial := c.finish(Color("#111915"))
	var sides := 10 if c.rich else 8
	var marks := c.lamp(LOOK.light, 0.75)
	for i in range(-2, 3):
		var outer := absi(i)
		var radius: float = [0.049, 0.034, 0.024][outer]
		var x: float = [0.0, 0.086, 0.145][outer]
		var at := hood + Vector3(signf(i) * x, 0.026 - outer * 0.012, 0.014)
		c.clock(s, at, radius, CHROME.darkened(0.39), marks, dial, i == -1, sides)
		if i == 0:
			var line := at + Vector3.BACK * 0.007
			for j in 4:
				var a := c.circle(deg_to_rad(76 + j * 12))
				var b := c.circle(deg_to_rad(88 + j * 12))
				s.quad(line + a * 0.025, line + b * 0.025, line + b * 0.028, line + a * 0.028,
						c.lamp(Color("#e87149"), 0.62), Vector3.BACK)


## The thin vents and thumb controls sit in the leather with the ignition outboard of the wheel.
static func _controls(c: Cabin, s: Shape) -> void:
	var black := c.finish(BLACK)
	var metal := c.finish(CHROME)
	var key := c.eye + Vector3(-0.228, -0.268, -0.688)
	c.pod(s, key, 0.019, CHROME, black, 6)
	var blade := key + Vector3(-0.011, -0.009, 0.043)
	c.beam(s, key, blade, 0.010, metal)
	c.beam(s, blade, blade + Vector3(-0.014, -0.025, 0.003), 0.023, black)
	var fob := blade + Vector3(-0.018, -0.052, 0.006)
	c.beam(s, blade + Vector3(-0.012, -0.022, 0.004), fob, 0.010, metal)
	c.beam(s, fob + Vector3(0.001, 0.014, 0), fob + Vector3(-0.003, -0.023, 0.005), 0.030, c.finish(LOOK.trim))
	c.panel(s, fob + Vector3(0, -0.005, 0.019), 0.017, 0.027, c.finish(LOOK.pad))
	var radio := c.eye + Vector3(0.282, -0.270, -0.687)
	s.box(radio, Vector3(0.179, 0.057, 0.019), black)
	c.panel(s, radio + Vector3(0, 0.008, 0.010), 0.104, 0.014, c.lamp(LOOK.light, 0.37))
	c.panel(s, radio + Vector3(0, -0.010, 0.011), 0.092, 0.006, c.finish(CHROME.darkened(0.43)))
	for side: float in [-1.0, 1.0]:
		c.pod(s, radio + Vector3(side * 0.071, 0, 0.011), 0.013, CHROME, black, 6)
	for i in 3:
		var knob := radio + Vector3(0.040 * i - 0.064, -0.048, 0.008)
		s.box(knob + Vector3.FORWARD * 0.011, Vector3(0.021, 0.020, 0.032), black, true)
		if c.rich:
			c.panel(s, knob + Vector3.BACK * 0.006, 0.004, 0.011, metal)
	_glovebox(c, s)

## Inlay the glovebox seam along the bend in the leather.
static func _glovebox(c: Cabin, s: Shape) -> void:
	var seam := c.finish(DARK)
	var edge: Array[Vector2] = [Vector2(0.475, -0.682), Vector2(0.580, -0.671), Vector2(0.648, -0.659)]
	for y: float in [-0.029, 0.028]:
		for i in edge.size() - 1:
			var a := c.eye + Vector3(edge[i].x, -0.263 + y, edge[i].y - y * 0.026)
			var b := c.eye + Vector3(edge[i + 1].x, -0.263 + y, edge[i + 1].y - y * 0.026)
			s.quad(a, b, b + Vector3.UP * 0.003, a + Vector3.UP * 0.003, seam, Vector3.BACK)
	for corner: Vector2 in [edge[0], edge[-1]]:
		c.panel(s, c.eye + Vector3(corner.x, -0.262, corner.y), 0.003, 0.057, seam)
	var latch := c.eye + Vector3(0.566, -0.249, -0.673)
	s.box(latch, Vector3(0.063, 0.021, 0.018), c.finish(BLACK))
	c.panel(s, latch + Vector3(0, 0.002, 0.010), 0.041, 0.006, c.finish(CHROME))
	for side: float in [-1.0, 1.0]:
		var vent := c.eye + Vector3(-0.303 if side < 0 else 0.718, -0.258, -0.644 if side < 0 else -0.647)
		var half := 0.030 if side < 0 else 0.038
		s.box(vent + Vector3.FORWARD * 0.006, Vector3(half * 2.0, 0.047, 0.020), c.finish(BLACK))
		for i in range(-1, 2):
			c.panel(s, vent + Vector3(0, i * 0.012, 0.005), half * 1.68, 0.003, c.finish(CHROME.darkened(0.38)))

## Leather cards carry a padded pull and a slim latch lever.
static func _doors(c: Cabin, s: Shape) -> void:
	for i in 2:
		var sill := c.sills[i]
		var inset := Vector3.RIGHT * (0.004 if i == 0 else -0.004)
		var far := sill[0] + inset
		var near := sill[1] + inset
		var upper := Vector3.DOWN * 0.052
		var lower := Vector3.DOWN * 0.158
		s.quad(far + upper, near + upper, near + lower, far + lower, c.finish(LEATHER), inset)
		s.quad(far + lower, near + lower, near + Vector3.DOWN, far + Vector3.DOWN, c.finish(DARK), inset)
		if i == 1:
			s.quad(far, near, near + upper, far + upper, c.finish(LOOK.pad), inset)
		var pull := far.lerp(near, 0.56) + Vector3.DOWN * 0.126 + inset * 4.0
		c.beam(s, pull + Vector3.FORWARD * 0.16, pull + Vector3.BACK * 0.12, 0.039, c.finish(LOOK.pad))
		var latch := far.lerp(near, 0.37) + Vector3.DOWN * 0.068
		s.box(latch + inset, Vector3(0.007, 0.019, 0.071), c.finish(CHROME.darkened(0.57)), true)
		var pivot := latch + inset * 2.6 + Vector3.FORWARD * 0.024
		s.box(pivot, Vector3(0.012, 0.014, 0.013), c.finish(CHROME.darkened(0.22)), true)
		c.beam(s, pivot, pivot + Vector3(inset.x * 2.8, 0.005, 0.050), 0.007, c.finish(CHROME))

## The transmission tunnel carries the steel drip tray and the upright spit.
static func _spit(c: Cabin, s: Shape) -> void:
	var at := c.eye + Vector3(0.420, -0.339, -0.573)
	var half := Vector3.RIGHT * 0.110
	var front := Vector3(0, 0.005, -0.151)
	var rear := Vector3(0, -0.046, 0.242)
	s.quad(at + front - half * 0.80, at + front + half * 0.80, at + rear + half, at + rear - half, c.finish(LOOK.pad), Vector3.UP)
	for edge: Vector3 in [-half, half]:
		var a := at + front + edge * 0.8
		var b := at + rear + edge
		s.quad(a, b, b + Vector3.DOWN * 0.24, a + Vector3.DOWN * 0.24, c.finish(DARK), edge)
	var tray := at + Vector3(-0.015, -0.010, -0.045)
	var steel := c.finish(CHROME)
	for i in 8:
		var a := Vector3.BACK.rotated(Vector3.UP, TAU * i / 8.0) * 0.047
		var b := Vector3.BACK.rotated(Vector3.UP, TAU * (i + 1) / 8.0) * 0.047
		var rim := tray + Vector3.UP * 0.007
		s.tri(tray, rim + a, rim + b, steel, Vector3.UP)
		s.tri(tray + Vector3.DOWN * 0.012, rim + a, rim + b, c.finish(CHROME.darkened(0.4)), a + b)
	var foot := tray + Vector3.UP * 0.027
	var top := foot + Vector3.UP * 0.110
	var tip := top + Vector3.UP * 0.032
	c.beam(s, tray, tip, 0.008, steel)
	s.quad(tip + Vector3(-0.004, 0, -0.004), tip + Vector3(0.004, 0, -0.004),
			tip + Vector3(0.004, 0, 0.004), tip + Vector3(-0.004, 0, 0.004), steel, Vector3.UP)
	_roast(c, s, foot)
	_garnish(c, s, top)

## One broad, pale face is shaved flat. The other faces retain the roasted crust.
static func _roast(c: Cabin, s: Shape, foot: Vector3) -> void:
	var profile: Array[Vector3] = [Vector3(-0.87, 0, 0.47), Vector3(0.89, 0, 0.61),
			Vector3(1, 0, -0.24), Vector3(0.14, 0, -1), Vector3(-1, 0, -0.48)]
	var sizes: Array[float] = [0.023, 0.025, 0.024, 0.029, 0.027, 0.033, 0.031, 0.036]
	var roast: Array[Color] = [Color("#ae7749"), Color("#613224"), Color("#aa5837"), Color("#bb8856"),
			Color("#73392a"), Color("#b55d3c"), Color("#c68d58")]
	var prior := PackedVector3Array()
	for i in sizes.size():
		var ring := PackedVector3Array()
		var mid := foot + Vector3(0.0025 * sin(i * 2.3), i * (0.110 / 7), 0.0025 * cos(i * 2.1))
		for j in profile.size():
			var corner := profile[j].rotated(Vector3.UP, 0.080 * sin(i * 2.1))
			var ripple := float((j * 3 + i * 2) % 7 - 3) * 0.0012
			ring.append(mid + corner * (sizes[i] + ripple) + Vector3.UP * ripple)
		if i > 0:
			for j in profile.size():
				var k := (j + 1) % profile.size()
				var shade := roast[i - 1].lerp(Color("#ebbc84"), 0.47 if j == 0 else 0.0)
				s.quad_flat(prior[j], prior[k], ring[k], ring[j], c.finish(shade), profile[j] + profile[k])
		prior = ring
	for i in range(1, 4):
		s.tri(prior[0], prior[i], prior[i + 1], c.finish(roast[-1]), Vector3.UP)

## A red half tomato and a bent green pepper crown the spit.
static func _garnish(c: Cabin, s: Shape, top: Vector3) -> void:
	var tomato := top + Vector3(-0.017, 0.014, 0.014)
	var cut := Vector3(0, 0.76, 0.65)
	for i in 6:
		var a := tomato + Vector3.RIGHT.rotated(cut, TAU * i / 6.0) * 0.019
		var b := tomato + Vector3.RIGHT.rotated(cut, TAU * (i + 1) / 6.0) * 0.019
		s.tri(tomato, a, b, c.finish(Color("#ef5b3d") if i % 2 == 0 else Color("#e44b32")), cut)
		s.tri(tomato - cut * 0.017, b, a, c.finish(Color("#c03624")), (a + b) * 0.5 - tomato - cut)
	var pepper := top + Vector3(0.003, 0.014, -0.011)
	var bend := pepper + Vector3(0.019, 0.004, 0.015)
	for i in 3:
		var a := Vector3.UP.rotated(Vector3.FORWARD, TAU * i / 3.0)
		var b := Vector3.UP.rotated(Vector3.FORWARD, TAU * (i + 1) / 3.0)
		var skin := c.finish(Color("#91ad42") if i != 1 else Color("#4a722a"))
		s.quad(pepper + a * 0.006, pepper + b * 0.006, bend + b * 0.009, bend + a * 0.009, skin, a + b)
		s.tri(bend + a * 0.009, bend + b * 0.009, bend + Vector3(0.012, -0.020, 0.010), skin, a + b)

static func wheel(c: Cabin, w: Shape) -> void:
	var rim := c.rim(w, c.round_rim(32 if c.rich else 20), 0.183, 0.022, Color("#743e25"))
	for angle: float in [20.0, 160.0, 205.0, 335.0]:
		c.spoke(w, rim, angle, 0.019, c.finish(BLACK), 0.004)
		if c.rich:
			c.spoke(w, rim, angle, 0.006, c.finish(CHROME.darkened(0.25)), 0.014, 0.90)
	w.box(Vector3.ZERO, Vector3(0.113, 0.076, 0.053), c.finish(BLACK), true)
	c.panel(w, Vector3(0, 0, 0.027), 0.076, 0.041, c.finish(LOOK.pad))
