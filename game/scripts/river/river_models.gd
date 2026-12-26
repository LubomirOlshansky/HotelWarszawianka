extends RefCounted
## Race models have their own waterline at y = 0. Long axes and the direction of travel
## are +Z, except for the boom (+X). A boat approaching a sign sees its -Z face.
const Boats := preload("res://scripts/river/river_model_boats.gd")
const Parts := preload("res://scripts/river/river_model_parts.gd")
const Fleet := preload("res://scripts/river/river_model_fleet.gd")
const Marks := preload("res://scripts/river/river_model_marks.gd")


static func boat(kind: String) -> Node3D:
	return Boats.new().build(kind)


static func float_piece() -> Mesh:
	var m := Parts.new()
	# Six flats, a vermilion belly and cream shoulders. The coupling is shared
	# by the ends, so there needn't be a cap hidden inside every colour change.
	m.xform.basis = Basis(Vector3.RIGHT, PI / 6)
	m.pipe(Vector3(-0.57, 0, 0), Vector3(0.57, 0, 0), 0.325, m.RED, 6, -1, false)
	for s: float in [-1, 1]:
		m.pipe(Vector3(0.57 * s, 0, 0), Vector3(1.08 * s, 0, 0), 0.325, m.WHITE, 6, -1, false)
		m.disk(Vector3(1.08 * s, 0, 0), Vector3.RIGHT * s, 0.325, m.WHITE, 6)
	m.pipe(Vector3(-1.2, 0, 0), Vector3(1.2, 0, 0), 0.11, m.INK, 5, -1, false)
	return m.finish()


static func pennant() -> Mesh:
	var m := Parts.new()
	m.beam(Vector3.UP * 0.2, Vector3.UP * 1.66, 0.048, m.INK)
	for s: float in [-1, 1]:
		m.t(Vector3.UP * 1.64, Vector3.UP * 1.12, Vector3(0.87, 1.42, 0.19), m.RED, Vector3.BACK * s)
	return m.finish()


static func board(kind: String) -> Mesh:
	var m := Parts.new()
	m.b(Vector3(0, 0.09, 0.34), Vector3(4.1, 0.48, 1.88), m.RED)
	m.b(Vector3(0, 2.21, 0), Vector3(3.6, 3.6, 0.145), m.WOOD)
	m.panel(Vector3(0, 2.21, -0.08), Vector3.RIGHT * 1.8, Vector3.UP * 1.8, m.WHITE, Vector3.FORWARD)
	m.panel(Vector3(0, 2.21, -0.09), Vector3.RIGHT * 1.68, Vector3.UP * 1.68, m.INK, Vector3.FORWARD)
	for s: float in [-1, 1]:
		m.beam(Vector3(s, 0.3, 0.14), Vector3(s, 3.93, 0.14), 0.129, m.ROPE)
		m.beam(Vector3(s, 0.3, 1.21), Vector3(s, 2.63, 0.16), 0.124, m.WOOD)
		var sign_dir := s if kind == "fork" else (1.0 if kind == "left" else -1.0)
		var center := Vector3(0.793 * s, 2.21, -0.105)
		var tip := center + Vector3.RIGHT * 0.73 * sign_dir
		var stroke := Vector3.LEFT * sign_dir * 0.67
		for dy: float in [-1, 1]:
			var end := center + Vector3(-0.053 * sign_dir, dy * 1.365, 0)
			m.q(tip, tip + stroke, end + stroke, end, m.GOLD, Vector3.FORWARD)
	return m.finish()


static func sprat() -> Node3D:
	return Marks.new().fish()


static func jetty() -> Node3D:
	return Marks.new().ramp()


static func dredger() -> Node3D:
	return Fleet.new().dredge()


static func water_tram() -> Node3D:
	return Fleet.new().tram()


static func pontoon() -> Node3D:
	return Fleet.new().platform()


static func start_pontoon() -> Node3D:
	return Fleet.new().officials()


static func sandbank() -> Node3D:
	return Marks.new().island()
