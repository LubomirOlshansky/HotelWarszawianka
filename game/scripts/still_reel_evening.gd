extends RefCounted
## The props of a summer evening in a still-shot reel (still_reel.gd): the painted concrete blocks that close a lane for
## cafe tables, the tables and those who sit at them, people who toast, dance and play records, strings of bulbs and the
## warm light they throw on the ground. Videos only, like the rig itself. F 2026-12-24: the evening at Plac Zbawiciela.
##
## A figure faces -z with the ground at y 0. PAINT parts take the mover's own "paint". LIT_SIGN parts glow from dusk on.

const Models := preload("res://scripts/models.gd")
const PeopleModels := preload("res://scripts/people_models.gd")
const RiderModels := preload("res://scripts/rider_models.gd")
const YELLOW := Color("#f2c21c")
const BULB := Color("#ffd58a")
const IDS := ["barrier0", "barrier1", "barrier2", "cafe_table", "cafe_sitter", "cafe_chair", "toaster", "dancer", "decks", "speaker", "festoon", "parked_bike", "club_flag", "candles", "glow_pool", "glow_beam", "stall", "wurst"]
## Drawn with the game's additive light material, only from dusk on.
const GLOWS := ["glow_pool", "glow_beam"]


static func mesh(id: String) -> ArrayMesh:
	var s := Models.Shape.new()
	match id:
		"barrier0", "barrier1", "barrier2": _barrier(s, int(id.right(1)))
		"cafe_table":
			_disc(s, Vector3(0.0, 0.76, 0.0), 0.42, 0.05, Models.fin(Color("#f4f1e8")))
			s.box(Vector3(0.0, 0.38, 0.0), Vector3(0.09, 0.74, 0.09), Models.fin(Color("#d9d5ca")))
			_disc(s, Vector3(0.0, 0.03, 0.0), 0.24, 0.05, Models.fin(Color("#d9d5ca")))
			s.box(Vector3(0.0, 0.88, 0.0), Vector3(0.13, 0.18, 0.13), Models.fin(BULB, Models.LIT_SIGN))
			for g: Array in [[0.22, 0.1, "#e9a32b"], [-0.2, -0.14, "#c9433a"]]:
				s.box(Vector3(g[0], 0.88, g[1]), Vector3(0.1, 0.2, 0.1), Models.fin(Color(g[2])))
		"cafe_chair": _chair(s, Models.fin(Color.WHITE, Models.PAINT))
		"cafe_sitter": return _figure([Vector3(0.13, 0.68, -0.22), Vector3(-0.14, 0.68, -0.2)], PeopleModels.Pose.CHAIR)
		"toaster": return _figure([], PeopleModels.Pose.STAND, true)
		"dancer": return _dancer()
		"decks":  # a table with two turntables, a mixer and a lamp
			s.box(Vector3(0.0, 0.5, 0.0), Vector3(2.0, 0.95, 0.75), Models.fin(Color("#2b2430")))
			s.box(Vector3(0.0, 0.5, -0.4), Vector3(1.7, 0.6, 0.06), Models.fin(Color("#ff5f9e"), Models.LIT_SIGN))
			for x: float in [-0.62, 0.62]:
				_disc(s, Vector3(x, 1.02, 0.0), 0.3, 0.07, Models.fin(Color("#101014")))
				_disc(s, Vector3(x, 1.06, 0.0), 0.1, 0.05, Models.fin(Color("#e8283c")))
			s.box(Vector3(0.0, 1.04, 0.0), Vector3(0.36, 0.12, 0.5), Models.fin(Color("#7fe0d2"), Models.LIT_SIGN))
		"speaker":
			s.box(Vector3(0.0, 0.85, 0.0), Vector3(0.7, 1.7, 0.6), Models.fin(Color("#1d1c22")))
			for y: float in [0.5, 1.2]:
				s.box(Vector3(0.0, y, -0.31), Vector3(0.44, 0.44, 0.04), Models.fin(Color("#5a5a66")))
		"festoon": _festoon(s)
		"parked_bike": _bike(s)
		"club_flag":
			s.box(Vector3(0.24, 1.9, 0.0), Vector3(0.05, 2.4, 0.05), Models.fin(Color("#e8e2d2")))
			s.box(Vector3(0.24, 2.7, 0.55), Vector3(0.04, 0.7, 1.1), Models.fin(Color.WHITE, Models.PAINT))
		"candles":
			for k in 5:
				s.box(Vector3(cos(k * 1.9) * 0.3, 0.12, sin(k * 1.9) * 0.3), Vector3(0.1, 0.2, 0.1), Models.fin(BULB, Models.LIT_SIGN))
		"stall": _stall(s)
		"wurst":  # a string of sausages from a mouth at +1.1 m down to the ground behind (+z)
			for k in 8:
				var at := Vector3(0.22 * sin(k * 1.9), maxf(1.1 - 0.22 * k, 0.12), 0.34 * k)
				s.box(at, Vector3(0.24, 0.24, 0.36), Models.fin(Color("#d8301c")))
				s.box(at + Vector3(0.0, -0.05, 0.19), Vector3(0.09, 0.09, 0.07), Models.fin(Color("#f6ead0")))
		"glow_pool": return _pool()
		"glow_beam": return ArrayMesh.new()  # `light` builds it with its instance
	return s.mesh()


## A fair stall 3.2 m along x, its counter towards +z: a striped awning in the instance's paint and white, which is
## most of what a reel sees of it, and goods in bright heaps (St Florian's fair on Floriańska).
static func _stall(s: Models.Shape) -> void:
	var post := Models.fin(Color("#5a4632"))
	for x: float in [-1.5, 1.5]:
		for z: float in [-0.9, 0.9]:
			s.box(Vector3(x, 1.2, z), Vector3(0.09, 2.4, 0.09), post)
	s.box(Vector3(0.0, 0.45, 0.65), Vector3(3.0, 0.9, 0.6), Models.fin(Color("#d8c9a6")))
	var goods := ["#c8432c", "#f2b32a", "#7a9c3c", "#8a4a82", "#f4efe2", "#2f7fa8"]
	for k in 6:
		s.box(Vector3(-1.25 + 0.5 * k, 1.02, 0.65), Vector3(0.36, 0.24, 0.42), Models.fin(Color(goods[k])))
	for k in 8:  # stripes from front to back, each a little roof of two slopes
		var x := -1.47 + 0.42 * k
		var f := Models.fin(Color.WHITE, Models.PAINT) if k % 2 == 0 else Models.fin(Color("#f8f6ee"))
		s.box(Vector3(x, 2.62, -0.52), Vector3(0.42, 0.1, 1.04), f)
		s.box(Vector3(x, 2.5, 0.52), Vector3(0.42, 0.1, 1.04), f)
		s.box(Vector3(x, 2.26, 1.07), Vector3(0.38, 0.36, 0.06), f)


## Draws a pool of light: the glow material, no shadow, and for a car's beam the traffic's own smooth fan.
static func light(mmi: MultiMeshInstance3D, mm: MultiMesh, id: String) -> void:
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if id == "glow_beam":
		mm.mesh = Models.headlight_pools(2.0, 0.6, 13.0, true, 0.42, null, true)
		mmi.multimesh = mm
		mmi.set_instance_shader_parameter(&"soft_fan", true)


## A concrete block of the summer closure, 4 m along x: wide foot, narrow top, yellow, painted on the side to the road (-z).
static func _barrier(s: Models.Shape, which: int) -> void:
	var f := Models.fin(YELLOW)
	s.box(Vector3(0.0, 0.16, 0.0), Vector3(3.94, 0.32, 0.62), f)
	s.box(Vector3(0.0, 0.64, 0.0), Vector3(3.94, 0.66, 0.3), f)
	var inks: Array = [["#2456a6", "#f4f4f0", "#e8483c"], ["#f4f4f0", "#1d1c22", "#37b3c4"], ["#e8483c", "#f7b7c8", "#2456a6"]][which]
	for side: float in [-1.0, 1.0]:
		s.box(Vector3(0.0, 0.66, side * 0.155), Vector3(3.5, 0.5, 0.03), Models.fin(Color(inks[0])))
		for k in 6:  # big loose shapes, no letters: ours, not the city contest's
			var x := -1.45 + k * 0.58
			s.box(Vector3(x, 0.66 + 0.1 * sin(k * 2.4 + which), side * 0.18), Vector3(0.22 + 0.16 * ((k + which) % 3), 0.16 + 0.12 * ((k * 2 + which) % 3), 0.03), Models.fin(Color(inks[1 + (k + which) % 2])))


static func _disc(s: Models.Shape, at: Vector3, r: float, h: float, f: Array) -> void:
	for k in 8:
		var u := Vector3(cos(TAU * k / 8.0), 0.0, sin(TAU * k / 8.0)) * r
		var v := Vector3(cos(TAU * (k + 1) / 8.0), 0.0, sin(TAU * (k + 1) / 8.0)) * r
		var up := Vector3.UP * h * 0.5
		s.tri(at + u + up, at + v + up, at + up, f, Vector3.UP)
		s.quad(at + u - up, at + v - up, at + v + up, at + u + up, f, u + v)


static func _chair(s: Models.Shape, f: Array) -> void:
	s.box(Vector3(0.0, 0.45, 0.1), Vector3(0.48, 0.06, 0.46), f)
	s.box(Vector3(0.0, 0.72, 0.35), Vector3(0.48, 0.46, 0.06), f)
	for x: float in [-0.2, 0.2]:
		for z: float in [-0.08, 0.3]:
			s.box(Vector3(x, 0.22, z), Vector3(0.05, 0.44, 0.05), f)


static func _figure(_hands: Array, pose: int, glass := false) -> ArrayMesh:
	var b := RiderModels.Body.new()
	if pose == PeopleModels.Pose.CHAIR:
		_chair(b.s, Models.fin(Color("#2f8f6f")))
	PeopleModels._person(b, pose, 0)
	if glass:  # the raised arm and its glass of beer
		b.s.box(Vector3(0.3, 1.62, -0.12), Vector3(0.1, 0.52, 0.1), Models.fin(Color.WHITE, Models.PAINT))
		b.s.box(Vector3(0.3, 1.98, -0.14), Vector3(0.15, 0.24, 0.15), Models.fin(Color("#f0a92c"), Models.LIT_SIGN))
	return b.s.mesh()


static func _dancer() -> ArrayMesh:
	var b := RiderModels.Body.new()
	PeopleModels._person(b, PeopleModels.Pose.STAND, 0)
	for x: float in [-0.32, 0.32]:
		b.s.box(Vector3(x, 1.7, -0.06), Vector3(0.1, 0.62, 0.1), Models.fin(Color.WHITE, Models.PAINT))
		b.s.box(Vector3(x * 1.05, 2.04, -0.06), Vector3(0.11, 0.12, 0.11), Models.fin(Color("#e2b48c")))
	return b.s.mesh()


## Eight metres of warm bulbs along x between two posts, sagging in the middle.
static func _festoon(s: Models.Shape) -> void:
	for x: float in [-4.0, 4.0]:
		s.box(Vector3(x, 1.7, 0.0), Vector3(0.08, 3.4, 0.08), Models.fin(Color("#2b2c2f")))
	for k in 13:
		var x := -4.0 + k * 8.0 / 12.0
		s.box(Vector3(x, 3.35 - 0.55 * (1.0 - pow(x / 4.0, 2.0)), 0.0), Vector3.ONE * 0.2, Models.fin(BULB, Models.LIT_SIGN))


static func _bike(s: Models.Shape) -> void:
	var ink := Models.fin(Color("#22242a"))
	for z: float in [-0.52, 0.52]:
		for k in 8:
			var a := TAU * k / 8.0
			s.box(Vector3(0.0, 0.34 + 0.31 * sin(a), z + 0.31 * cos(a)), Vector3(0.06, 0.2, 0.2), ink)
	var paint := Models.fin(Color.WHITE, Models.PAINT)
	s.box(Vector3(0.0, 0.72, 0.0), Vector3(0.06, 0.07, 0.95), paint)
	s.box(Vector3(0.0, 0.52, 0.1), Vector3(0.06, 0.42, 0.07), paint)
	s.box(Vector3(0.0, 0.98, -0.45), Vector3(0.52, 0.05, 0.06), ink)
	s.box(Vector3(0.0, 0.92, 0.24), Vector3(0.16, 0.07, 0.26), ink)


## A round warm patch of light on the ground, 1 m in radius: "scale" makes it bigger.
static func _pool() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_uv(Vector2.ZERO)
	var warm := Color(1.0, 0.5, 0.14)
	var rings := []
	for i in 9:
		rings.append([i / 8.0, 0.3 * pow(cos(i / 8.0 * PI * 0.5), 2.0)])
	for i in 8:
		for k in 20:
			var u := Vector3(cos(TAU * k / 20.0), 0.0, sin(TAU * k / 20.0))
			var v := Vector3(cos(TAU * (k + 1) / 20.0), 0.0, sin(TAU * (k + 1) / 20.0))
			var lift := Vector3.UP * 0.12
			for p: Array in [[u, 0], [v, 0], [v, 1], [u, 0], [v, 1], [u, 1]]:
				var ring: Array = rings[i + p[1]]
				Models._glow_vertex(st, (p[0] as Vector3) * ring[0] + lift, Color(warm, ring[1]))
	return st.commit()
