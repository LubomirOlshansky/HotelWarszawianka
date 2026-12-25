extends RefCounted
## The night rally of a still-shot reel (still_reel.gd): Rajd Barbórka's evening stage on Karowa, which really turns round a
## barrel at the top of the bend, between fans behind fences. The second car's colours, the barrel, the fences, flags,
## floodlights, the snow the wheels throw and the fans' camera flashes. Videos only, like the rig itself. F 2026-12-25.
##
## A figure faces -z with the ground at y 0. PAINT parts take the mover's own "paint". No real sponsor stands anywhere.

const Models := preload("res://scripts/models.gd")
const Winter := preload("res://scripts/still_reel_winter.gd")
const ShowCars := preload("res://scripts/show_cars.gd")
const LAMP := Color("#fff1cf")
const RED := Color("#d8262e")
const WHITE := Color("#f4f4f0")
const IDS := ["show_rally_blue", "rally_barrel", "rally_fence", "rally_fence_b", "flood", "flash", "rally_flag", "spray", "flood_pool"]
## Drawn with the game's additive light material, only from dusk on.
const GLOWS := ["flood_pool"]


static func mesh(id: String) -> ArrayMesh:
	var s := Models.Shape.new()
	match id:
		"show_rally_blue": return _car()
		"rally_barrel": _barrel(s)
		"rally_fence", "rally_fence_b": _fence(s, id == "rally_fence_b")
		"flood": _flood(s)
		"flash": s.box(Vector3.ZERO, Vector3.ONE * 0.3, Models.fin(Color.WHITE, Models.LIT_SIGN))
		"rally_flag":  # white and red on a pole, held up over the heads
			s.box(Vector3(0.0, 1.9, 0.0), Vector3(0.05, 2.2, 0.05), Models.fin(Color("#d8d2c4")))
			s.box(Vector3(0.0, 2.8, 0.62), Vector3(0.05, 0.42, 1.2), Models.fin(WHITE))
			s.box(Vector3(0.0, 2.38, 0.62), Vector3(0.05, 0.42, 1.2), Models.fin(RED))
		"spray": Winter._lump(s, Vector3.ZERO, 0.5, Models.fin(Color("#8f8488"), Models.LIT_SIGN))  # lit by the lamps: in its own shadow it looks like coal
		"flood_pool": return _pool()
	return s.mesh()


## The rally car (data/show_cars/rajdowka.json) of the other crew: deep blue with yellow.
static func _car() -> ArrayMesh:
	var spec: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/show_cars/rajdowka.json"))
	spec["inks"].merge({"paint": "#1d4f9e", "stripe": "#f2c21c", "stripe2": "#eceae3", "seam": "#12315f", "alloy": "#f2c21c"}, true)
	return ShowCars._build(spec)


static func _drum(s: Models.Shape, low: float, top: float, r: float, f: Array) -> void:
	for k in 10:
		var u := Vector3(cos(TAU * k / 10.0), 0.0, sin(TAU * k / 10.0)) * r
		var v := Vector3(cos(TAU * (k + 1) / 10.0), 0.0, sin(TAU * (k + 1) / 10.0)) * r
		s.quad(u + Vector3.UP * low, v + Vector3.UP * low, v + Vector3.UP * top, u + Vector3.UP * top, f, u + v)
		s.tri(u + Vector3.UP * top, v + Vector3.UP * top, Vector3.UP * top, f, Vector3.UP)


## The barrel everyone comes for: red and white, on a ring of tyres.
static func _barrel(s: Models.Shape) -> void:
	for k in 7:
		var at := Vector3(cos(TAU * k / 7.0), 0.0, sin(TAU * k / 7.0)) * 0.82
		s.box(at + Vector3.UP * 0.2, Vector3(0.6, 0.4, 0.6), Models.fin(Color("#17181b") if k % 2 == 0 else WHITE))
	for k in 4:
		_drum(s, 0.1 + 0.42 * k, 0.52 + 0.42 * k, 0.52, Models.fin(RED if k % 2 == 0 else WHITE))
	s.box(Vector3(0.0, 1.95, 0.0), Vector3(0.3, 0.26, 0.3), Models.fin(Color("#ffb52e"), Models.LIT_SIGN))


## 2.5 m of crowd fence along x with a cloth on the road's side (-z): red and white, or yellow and dark.
static func _fence(s: Models.Shape, other: bool) -> void:
	var steel := Models.fin(Color("#b9bec4"))
	s.box(Vector3(0.0, 1.08, 0.0), Vector3(2.46, 0.06, 0.06), steel)
	for x: float in [-1.2, 1.2]:
		s.box(Vector3(x, 0.55, 0.0), Vector3(0.06, 1.1, 0.06), steel)
		s.box(Vector3(x, 0.04, 0.0), Vector3(0.08, 0.07, 0.7), steel)
	for k in 4:
		var f := Models.fin((Color("#f2c21c") if k % 2 == 0 else Color("#1d1c22")) if other else (RED if k % 2 == 0 else WHITE))
		s.box(Vector3(-0.9 + 0.6 * k, 0.58, 0.0), Vector3(0.6, 0.8, 0.09), f)


## A mobile lighting mast: a trailer, a 7 m pole and four lamps that look down at the road (-z).
static func _flood(s: Models.Shape) -> void:
	s.box(Vector3(0.0, 0.6, 0.0), Vector3(1.3, 0.9, 1.8), Models.fin(Color("#f2c21c")))
	s.box(Vector3(0.0, 4.0, 0.0), Vector3(0.16, 6.4, 0.16), Models.fin(Color("#6b7078")))
	s.box(Vector3(0.0, 7.2, 0.0), Vector3(1.9, 0.1, 0.1), Models.fin(Color("#6b7078")))
	for x: float in [-0.72, -0.24, 0.24, 0.72]:
		s.box(Vector3(x, 7.25, -0.12), Vector3(0.42, 0.5, 0.2), Models.fin(LAMP, Models.LIT_SIGN))


## A round patch of light on the ground, 1 m in radius, ahead of its mast (-z; behind it the shader takes light for
## tail lamps): "scale" makes it bigger.
static func _pool() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_uv(Vector2.ZERO)
	var warm := Color(1.0, 0.86, 0.66)
	for i in 12:
		for k in 24:
			for p: Array in [[k, i], [k + 1, i], [k + 1, i + 1], [k, i], [k + 1, i + 1], [k, i + 1]]:
				var r: float = p[1] / 12.0
				var a := TAU * float(p[0]) / 24.0
				Models._glow_vertex(st, Vector3(cos(a) * r, -0.012, sin(a) * r - 1.01), Color(warm, 0.3 * pow(cos(r * PI * 0.5), 1.5)))
	return st.commit()
