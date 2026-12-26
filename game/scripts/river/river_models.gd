extends RefCounted
## Race models have their own waterline at y = 0. Long axes and the direction of travel
## are +Z, except for the boom (+X). A boat approaching a sign sees its -Z face.
const Boats := preload("res://scripts/river/river_model_boats.gd")
const Parts := preload("res://scripts/river/river_model_parts.gd")
const Fleet := preload("res://scripts/river/river_model_fleet.gd")
const Spectators := preload("res://scripts/river/river_model_spectators.gd")
const Marks := preload("res://scripts/river/river_model_marks.gd")


static func boat(kind: String) -> Node3D:
	return Boats.new().build(kind)


static func spectator_boat(i: int) -> Mesh:
	return Spectators.new().build(i)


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


static func pennant(i: int = 0) -> Mesh:
	var m := Parts.new()
	m.beam(Vector3.ZERO, Vector3.UP * 2.2, 0.052, m.INK)
	for s: float in [-1, 1]:
		m.t(Vector3.UP * 2.2, Vector3.UP * 1.4, Vector3(0.8, 1.86, 0.12),
			m.WHITE if i % 2 == 0 else m.RED, Vector3.BACK * s)
	return m.finish()


static func board(kind: String) -> Mesh:
	var m := Parts.new()
	m.b(Vector3(0, 0.09, 0.34), Vector3(4.1, 0.48, 1.88), m.RED)
	m.b(Vector3(0, 2.21, 0), Vector3(3.6, 3.6, 0.145), m.WHITE)
	for s: float in [-1, 1]:
		# Keep the stays on the edges so both faces are legible.
		m.beam(Vector3(s * 1.75, 0.3, 1.21), Vector3(s * 1.75, 2.63, 0.072), 0.093, m.WOOD)
		m.beam(Vector3(s, 0.3, 0), Vector3(s, 0.43, 0), 0.125, m.STEEL)
	for face: float in [-1, 1]:
		var n := Vector3.BACK * face
		var right := Vector3.RIGHT * face
		m.panel(Vector3.UP * 2.21 + n * 0.085, right * 1.68, Vector3.UP * 1.68, Color.BLACK, n)
		for s: float in [-1, 1]:
			var direction := s if kind == "fork" else (-1.0 if kind == "left" else 1.0)
			var center := Vector3.UP * 2.21 + n * 0.105 + right * s * 0.793
			var tip := center + right * 0.73 * direction
			var stroke := -right * direction * 0.67
			for dy: float in [-1, 1]:
				var end := center - right * 0.053 * direction + Vector3.UP * dy * 1.365
				m.q(tip, tip + stroke, end + stroke, end, Color("#ffffad"), n)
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
