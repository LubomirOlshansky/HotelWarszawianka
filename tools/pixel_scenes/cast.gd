extends RefCounted
## People for pixel scenes: big heads, clear shapes, few colours, jointed. Facing +z, feet on y=0.
const Models := preload("res://scripts/models.gd")
const Cow := preload("res://scripts/cow.gd")
const SKIN := Color("#eeb48c")


static func tube(s, rings: Array, n: int, c: Color, caps := true) -> void:
	Cow._tube(s, rings, n, func(_p: Vector3) -> Color: return c, caps)


## vertical tube: rings [y, x, half x, half z]
static func vtube(s, rings: Array, n: int, c: Color) -> void:
	var f: Transform3D = s.xform
	s.xform = f * Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3.ZERO)
	var r := []
	for a: Array in rings:
		r.append([a[0], 0.0, a[2], a[3]])
	tube(s, r, n, c)
	s.xform = f


static func ball(s, at: Vector3, r: Vector3, c: Color, n := 10) -> void:
	var f: Transform3D = s.xform
	s.xform = f * Transform3D(Basis(), at)
	var rings := []
	for i in 7:
		var a := lerpf(-PI * 0.47, PI * 0.47, i / 6.0)
		rings.append([sin(a) * r.z, 0.0, cos(a) * r.x, cos(a) * r.y])
	tube(s, rings, n, c)
	s.xform = f


static func part(parent: Node3D, at: Vector3, s) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = s.mesh()
	m.material_override = Models.material()
	m.position = at
	parent.add_child(m)
	return m


static func b(s, c: Vector3, size: Vector3, col: Color) -> void:
	s.box(c, size, Models.fin(col), true)


## o: {top, sleeve, legs, shoe, skin, head: Callable(Shape), torso: Callable(Shape), hand_r/hand_l: Callable}
static func person(o: Dictionary) -> Dictionary:
	var root := Node3D.new()
	var hip := Node3D.new()
	hip.position.y = 0.82
	root.add_child(hip)
	var s = Models.Shape.new()
	var w: float = o.get("w", 1.0)
	vtube(
		s,
		[
			[-0.06, 0, 0.17 * w, 0.13 * w],
			[0.05, 0, 0.21 * w, 0.16 * w],
			[0.3, 0, 0.21 * w, 0.16 * w],
			[0.5, 0, 0.23, 0.15],
			[0.58, 0, 0.15, 0.11],
			[0.62, 0, 0.08, 0.08]
		],
		12,
		o.top
	)
	if o.has("torso"):
		o.torso.call(s)
	var torso := part(hip, Vector3.ZERO, s)
	s = Models.Shape.new()
	vtube(s, [[-0.04, 0, 0.075, 0.075], [0.1, 0, 0.075, 0.075]], 8, o.skin)
	ball(s, Vector3(0, 0.27, 0.02), Vector3(0.235, 0.26, 0.235), o.skin, 14)
	o.head.call(s)
	var head := part(torso, Vector3(0, 0.62, 0), s)
	var arms := []
	for sg: float in [1.0, -1.0]:
		s = Models.Shape.new()
		vtube(s, [[-0.3, 0, 0.055, 0.055], [0.0, 0, 0.075, 0.075], [0.05, 0, 0.05, 0.05]], 8, o.sleeve)
		var up := part(torso, Vector3(0.265 * sg, 0.49, 0), s)
		s = Models.Shape.new()
		vtube(s, [[-0.26, 0, 0.05, 0.05], [0.02, 0, 0.058, 0.058]], 8, o.sleeve)
		ball(s, Vector3(0, -0.31, 0), Vector3(0.065, 0.075, 0.065), o.skin, 8)
		var k := "hand_l" if sg > 0 else "hand_r"
		if o.has(k):
			o[k].call(s)
		var lo := part(up, Vector3(0, -0.3, 0), s)
		arms.append([up, lo])
	var legs := []
	for sg: float in [1.0, -1.0]:
		s = Models.Shape.new()
		vtube(s, [[-0.4, 0, 0.07, 0.075], [0.0, 0, 0.1, 0.11]], 8, o.legs)
		var up := part(hip, Vector3(0.11 * sg, 0.0, 0), s)
		s = Models.Shape.new()
		vtube(s, [[-0.36, 0, 0.065, 0.07], [0.02, 0, 0.07, 0.078]], 8, o.legs)
		b(s, Vector3(0, -0.385, 0.05), Vector3(0.14, 0.09, 0.28), o.shoe)
		var lo := part(up, Vector3(0, -0.38, 0), s)
		legs.append([up, lo])
	return {
		"root": root, "hip": hip, "torso": torso, "head": head, "l": arms[0], "r": arms[1], "ll": legs[0], "rl": legs[1]
	}


static func eyes(s, y := 0.29) -> void:
	for sg: float in [1.0, -1.0]:
		b(s, Vector3(0.09 * sg, y, 0.245), Vector3(0.05, 0.075, 0.03), Color("#1b1a20"))


static func sylwia() -> Dictionary:
	var hair := Color("#f0d490")
	var hair2 := Color("#d3a95f")
	var blk := Color("#26242c")
	var den := Color("#5aa0dc")
	var torso_ := func(s) -> void:
		b(s, Vector3(0, 0.27, 0.15), Vector3(0.28, 0.3, 0.06), den)
		b(s, Vector3(0, 0.28, 0.185), Vector3(0.14, 0.1, 0.02), Color("#3f7fbd"))
		vtube(s, [[-0.08, 0, 0.21, 0.17], [0.15, 0, 0.225, 0.175]], 12, den)
		for sg: float in [1.0, -1.0]:
			b(s, Vector3(0.12 * sg, 0.48, 0.14), Vector3(0.05, 0.16, 0.05), den)
			b(s, Vector3(0.12 * sg, 0.41, 0.19), Vector3(0.05, 0.05, 0.02), Color("#ffd23f"))
	var head_ := func(s) -> void:
		for sg: float in [1.0, -1.0]:
			b(s, Vector3(0.105 * sg, 0.29, 0.245), Vector3(0.17, 0.16, 0.04), Color("#e4f5ff"))
			b(s, Vector3(0.095 * sg, 0.285, 0.265), Vector3(0.06, 0.085, 0.03), Color("#1b1a20"))
			for q: Array in [
				[0.0, 0.09, 0.17, 0.035], [0.0, -0.09, 0.17, 0.035], [0.1, 0, 0.035, 0.17], [-0.09, 0, 0.035, 0.17]
			]:
				b(s, Vector3(0.105 * sg + q[0], 0.29 + q[1], 0.27), Vector3(q[2], q[3], 0.03), Color("#2f86d6"))
		b(s, Vector3(0, 0.135, 0.235), Vector3(0.21, 0.1, 0.03), Color("#b5393f"))
		b(s, Vector3(0, 0.145, 0.25), Vector3(0.17, 0.05, 0.02), Color("#ffffff"))
		var rng := RandomNumberGenerator.new()
		rng.seed = 5
		for i in 60:
			var a := rng.randf() * TAU
			var e := rng.randf_range(-0.5, 1.5)
			var d := Vector3(cos(a) * cos(e), sin(e), sin(a) * cos(e))
			if d.z > 0.45 and d.y < 0.62:
				continue
			ball(
				s,
				Vector3(0, 0.3, -0.01) + d * Vector3(0.25, 0.25, 0.24),
				Vector3.ONE * rng.randf_range(0.07, 0.1),
				hair if i % 3 else hair2,
				7
			)
		for sg: float in [1.0, -1.0]:
			ball(s, Vector3(0.3 * sg, 0.26, 0.02), Vector3(0.05, 0.09, 0.08), blk, 8)
		b(s, Vector3(0.21, 0.09, 0.24), Vector3(0.14, 0.03, 0.03), blk)
	return person(
		{"top": blk, "sleeve": blk, "legs": den, "shoe": Color("#f4f0e6"), "skin": SKIN, "torso": torso_, "head": head_}
	)


const GOLD := Color("#ffc72e")


static func chain(s, at: Vector3, rx: float, ry: float, thick: float, tilt := 0.0) -> void:
	for i in 18:
		var a := TAU * i / 18.0
		b(
			s,
			at + Vector3(cos(a) * rx, sin(a) * tilt, sin(a) * ry),
			Vector3.ONE * thick,
			GOLD if i % 2 else GOLD.darkened(0.18)
		)


## the Warsaw Mermaid on a gold medal: sword up, shield, the tail curled
const SYRENA := [
	"......#", ".##...#", ".##..#.", "#####..", "####...", "#.##...", "..##...", "..###..", "...##.#", "...####"
]


static func mermaid(s, at: Vector3, r: float) -> void:
	for i in 9:
		var y := lerpf(-1.0, 1.0, (i + 0.5) / 9.0)
		b(s, at + Vector3(0, y * r, 0), Vector3(2.0 * r * sqrt(1.0 - y * y), r * 0.225, 0.05), GOLD)
	var u := r * 0.155
	for j in SYRENA.size():
		for i in 7:
			if SYRENA[j][i] == "#":
				b(s, at + Vector3((i - 3.0) * u, (4.5 - j) * u, 0.035), Vector3(u, u, 0.03), Color("#7a3f12"))


static func fur(s, at: Vector3, r: Vector3, n: int, sd: int, lim := 9.0) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = sd
	for i in n:
		var a := rng.randf() * TAU
		var y := rng.randf_range(-1.0, 1.0)
		var p := at + Vector3(cos(a) * r.x, y * r.y, sin(a) * r.z)
		if p.z > lim and absf(p.x) < 0.1:
			continue
		var dark := sin(p.x * 13.0 + sd) + sin(p.y * 11.0 + sd * 2.0) + sin(p.z * 12.0) > 0.75
		ball(s, p, Vector3.ONE * rng.randf_range(0.07, 0.095), Color("#26242c") if dark else Color("#f7f3ea"), 6)


## Młody Pyza, an invented rapper from Praga (no real person): a cow-print fur, a red tracksuit, the
## Mermaid on a gold chain, a bucket hat in the city's colours, socks in sliders.
static func pyza() -> Dictionary:
	var red := Color("#d8362f")
	var yel := Color("#ffc72e")
	var wh := Color("#f7f3ea")
	var pink := Color("#ff5fa2")
	var torso_ := func(s) -> void:
		b(s, Vector3(0, 0.25, 0.165), Vector3(0.03, 0.5, 0.03), wh)
		fur(s, Vector3(0, 0.2, -0.02), Vector3(0.27, 0.34, 0.2), 110, 3, 0.09)
		fur(s, Vector3(0, 0.54, 0.0), Vector3(0.25, 0.07, 0.19), 44, 8)
		for i in 9:
			var a := lerpf(-1.25, 1.25, i / 8.0)
			b(s, Vector3(sin(a) * 0.15, 0.47 - cos(a) * 0.17, 0.225), Vector3.ONE * 0.05, GOLD)
		mermaid(s, Vector3(0, 0.2, 0.27), 0.145)
	var head_ := func(s) -> void:
		b(s, Vector3(0, 0.3, 0.245), Vector3(0.36, 0.085, 0.05), Color("#1b1a20"))
		for sg: float in [1.0, -1.0]:
			b(s, Vector3(0.09 * sg, 0.3, 0.265), Vector3(0.13, 0.055, 0.03), pink)
		ball(s, Vector3(0, 0.22, 0.26), Vector3(0.04, 0.045, 0.05), Color("#e0a07a"), 8)
		b(s, Vector3(0, 0.14, 0.24), Vector3(0.16, 0.06, 0.03), Color("#7a2a30"))
		b(s, Vector3(0, 0.155, 0.255), Vector3(0.14, 0.03, 0.02), Color("#ffffff"))
		b(s, Vector3(0.035, 0.155, 0.262), Vector3(0.035, 0.032, 0.02), GOLD)
		for sg: float in [1.0, -1.0]:
			b(s, Vector3(0.245 * sg, 0.2, 0.0), Vector3(0.03, 0.05, 0.05), GOLD)
		vtube(s, [[0.36, 0, 0.35, 0.35], [0.45, 0, 0.27, 0.27]], 16, yel)
		vtube(s, [[0.45, 0, 0.265, 0.265], [0.53, 0, 0.255, 0.255]], 16, red)
		vtube(s, [[0.53, 0, 0.255, 0.255], [0.62, 0, 0.235, 0.235], [0.64, 0, 0.15, 0.15]], 16, yel)
	var hand_r_ := func(s) -> void:
		b(s, Vector3(0, -0.33, 0.08), Vector3(0.05, 0.05, 0.2), Color("#26242c"))
		ball(s, Vector3(0, -0.33, 0.21), Vector3.ONE * 0.065, Color("#c3c9cf"), 8)
	var p := person(
		{
			"top": red,
			"sleeve": wh,
			"legs": red,
			"shoe": Color("#f7f3ea"),
			"skin": Color("#f0b890"),
			"w": 1.1,
			"torso": torso_,
			"head": head_,
			"hand_r": hand_r_,
		}
	)
	for q: Array in [[p.l, 3], [p.r, 5]]:
		for i in 2:
			var s = Models.Shape.new()
			fur(s, Vector3(0, -0.13 - 0.02 * i, 0), Vector3(0.075, 0.15, 0.075), 34, q[1] + i)
			part(q[0][i], Vector3.ZERO, s)
	for l: Array in [p.ll, p.rl]:
		var s = Models.Shape.new()
		b(s, Vector3(0, -0.27, 0), Vector3(0.16, 0.14, 0.17), Color("#ffffff"))
		b(s, Vector3(0, -0.36, 0.09), Vector3(0.17, 0.07, 0.12), Color("#2f86d6"))
		for sg: float in [1.0, -1.0]:
			b(s, Vector3(0.085 * sg, -0.08, 0), Vector3(0.02, 0.24, 0.04), wh)
		part(l[1], Vector3.ZERO, s)
	return p


## Vika: the camera on her shoulder
static func vika() -> Dictionary:
	var hair := Color("#e0567f")
	var top := Color("#2f9e8f")
	var blk := Color("#26242c")
	var torso_ := func(s) -> void: b(s, Vector3(0, 0.12, 0.15), Vector3(0.26, 0.14, 0.05), top.darkened(0.2))
	var head_ := func(s) -> void:
		eyes(s)
		b(s, Vector3(0, 0.15, 0.245), Vector3(0.1, 0.03, 0.03), Color("#b5393f"))
		ball(s, Vector3(0, 0.36, -0.05), Vector3(0.265, 0.2, 0.25), hair, 14)
		b(s, Vector3(0, 0.45, 0.17), Vector3(0.38, 0.09, 0.12), hair)
		for sg: float in [1.0, -1.0]:
			ball(s, Vector3(0.24 * sg, 0.16, -0.06), Vector3(0.09, 0.22, 0.12), hair, 8)
			ball(s, Vector3(0.265 * sg, 0.28, 0.03), Vector3(0.045, 0.085, 0.08), blk, 8)
		vtube(s, [[0.53, 0, 0.12, 0.05], [0.57, 0, 0.1, 0.05]], 8, blk)
	return person(
		{
			"top": top,
			"sleeve": top,
			"legs": Color("#3b3f55"),
			"shoe": Color("#f4f0e6"),
			"skin": SKIN,
			"w": 0.95,
			"torso": torso_,
			"head": head_
		}
	)


static func camera() -> MeshInstance3D:
	var s = Models.Shape.new()
	var blk := Color("#2b2a33")
	b(s, Vector3(0, 0, 0), Vector3(0.2, 0.22, 0.42), blk)
	b(s, Vector3(0, 0, 0.29), Vector3(0.15, 0.15, 0.2), Color("#4a4b57"))
	b(s, Vector3(0, 0, 0.4), Vector3(0.19, 0.19, 0.05), blk)
	b(s, Vector3(0, 0, 0.43), Vector3(0.11, 0.11, 0.02), Color("#8fd6ff"))
	b(s, Vector3(0, 0.17, 0.0), Vector3(0.05, 0.06, 0.3), blk)
	b(s, Vector3(0.07, 0.15, 0.17), Vector3(0.05, 0.05, 0.05), Color("#ff3b30"))
	b(s, Vector3(0.12, 0.04, -0.05), Vector3(0.04, 0.12, 0.18), Color("#8fd6ff"))
	var m := MeshInstance3D.new()
	m.mesh = s.mesh()
	m.material_override = Models.material()
	return m
