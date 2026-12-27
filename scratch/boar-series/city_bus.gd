extends RefCounted
## An ordinary 12 m low-floor Warsaw city bus for the film, drawn to be seen from above and from the
## front: red skirt, yellow top, dark window band, route sign, big mirrors, roof hatches, cooling unit.
## Built with the game's own vehicle kit (Models.Shape). No maker's badge. Its front is -z, metres.
const M := preload("res://scripts/models.gd")
const Px := preload("res://scripts/pixel_font.gd")
const W := 1.27
const ROOF := 3.06

static func letters(s: M.Shape, text: String, at: Vector3, px: float, right: Vector3, down: Vector3, out: Vector3, f: Array) -> void:
	var x := -Px.width(text) * 0.5
	for ch: String in text:
		for p: Vector2i in Px.pixels(ch):
			var o := at + right * (x + p.x) * px + down * p.y * px
			s.quad(o, o + right * px, o + (right + down) * px, o + down * px, f, out)
		x += Px.width(ch) + 1

static func build() -> ArrayMesh:
	var s := M.Shape.new()
	var red := M.fin(Color("#c9262b"))
	var yellow := M.fin(Color("#f6c62f"))
	var pale := M.fin(Color("#fad768"))
	var glass := M.fin(Color("#2b3742"))
	var sky := M.fin(Color("#6d8798"))
	var black := M.fin(Color("#1b1c20"))
	var grey := M.fin(Color("#8f949a"))
	var white := M.fin(Color("#eceae4"))
	# The skirt, and the body over it with a chamfer to the roof.
	var low := PackedVector2Array([Vector2(-5.95, 0.32), Vector2(-6.02, 0.55), Vector2(-6.0, 1.12), Vector2(6.0, 1.12), Vector2(6.02, 0.5), Vector2(5.95, 0.32)])
	s.loft(low, PackedFloat32Array([W, W, W, W, W, W]), [red, red, red, red, red, null], red)
	var body := PackedVector2Array([Vector2(-6.0, 1.12), Vector2(-5.86, 2.82), Vector2(5.94, 2.82), Vector2(6.0, 1.12)])
	var hw := PackedFloat32Array([W, W - 0.03, W - 0.03, W])
	s.loft(body, hw, [yellow, yellow, yellow, null], yellow)
	var cap := PackedVector2Array([Vector2(-5.86, 2.82), Vector2(-5.6, ROOF), Vector2(5.75, ROOF), Vector2(5.94, 2.82)])
	s.loft(cap, PackedFloat32Array([W - 0.03, W - 0.24, W - 0.24, W - 0.03]), [yellow, yellow, yellow, null], [])
	for sgn: float in [-1.0, 1.0]:
		s.quad(Vector3(sgn * (W - 0.03), 2.82, -5.86), Vector3(sgn * (W - 0.03), 2.82, 5.94), Vector3(sgn * (W - 0.24), ROOF, 5.75),
				Vector3(sgn * (W - 0.24), ROOF, -5.6), pale, Vector3(sgn, 1.0, 0.0))
	# The front: windscreen in two panes, the route sign over it, wipers, lamps, plate.
	var front := s.edge_face(body, hw, 0)
	s.pane(front, 0.02, 0.98, 0.02, 0.98, black)
	s.pane(front, 0.05, 0.492, 0.07, 0.74, sky, 0.02)
	s.pane(front, 0.508, 0.95, 0.07, 0.74, sky, 0.02)
	s.pane(front, 0.05, 0.492, 0.07, 0.34, glass, 0.026)
	s.pane(front, 0.508, 0.95, 0.07, 0.34, glass, 0.026)
	letters(s, "180 WILANÓW", Vector3(0.0, 2.73, -5.93), 0.031, Vector3.LEFT, Vector3(0, -1, -0.08), Vector3(0, 0, -1), M.fin(Color("#ffb52e"), M.LIT_SIGN))
	for x: float in [-0.75, 0.35]:
		s.quad(Vector3(x, 1.2, -6.04), Vector3(x + 0.03, 1.2, -6.04), Vector3(x + 0.43, 1.75, -6.0), Vector3(x + 0.4, 1.75, -6.0), black, Vector3(0, 0, -1))
	var face := s.edge_face(low, PackedFloat32Array([W, W, W, W, W, W]), 1)
	for u: Vector2 in [Vector2(0.05, 0.2), Vector2(0.8, 0.95)]:
		s.pane(face, u.x - 0.01, u.y + 0.01, 0.25, 0.85, black)
		s.pane(face, u.x, u.y, 0.34, 0.76, M.fin(Color("#fff3d0")), 0.02)
	s.pane(face, 0.38, 0.62, 0.12, 0.38, white, 0.02)
	s.box(Vector3(0.0, 0.34, -5.95), Vector3(2.5, 0.18, 0.2), black)
	# The mirrors on arms, like ears.
	for sgn: float in [-1.0, 1.0]:
		s.box(Vector3(sgn * 1.22, 2.78, -6.12), Vector3(0.09, 0.09, 0.5), black)
		s.box(Vector3(sgn * 1.32, 2.42, -6.32), Vector3(0.26, 0.62, 0.14), black)
	# The sides: one dark band with panes between slim posts; doors on the right.
	for sgn: float in [-1.0, 1.0]:
		s.side_rect(sgn * (W + 0.004), sgn, 1.2, 2.62, -5.7, 5.75, black)
		for k in 8:
			var z := -5.6 + k * 1.41
			s.side_rect(sgn * (W + 0.012), sgn, 1.28, 2.54, z, z + 1.31, sky if k % 3 == 1 else glass)
	for z: float in [-4.95, -0.35, 4.15]:
		s.side_rect(W + 0.02, 1.0, 0.36, 2.66, z - 0.68, z + 0.68, black)
		for o: float in [-0.33, 0.33]:
			s.side_rect(W + 0.028, 1.0, 0.5, 2.56, z + o - 0.27, z + o + 0.27, sky)
	letters(s, "180", Vector3(-W - 0.03, 2.5, -4.0), 0.05, Vector3.BACK, Vector3.DOWN, Vector3.LEFT, M.fin(Color("#ffb52e"), M.LIT_SIGN))
	# The back: window, lamps.
	var back := s.edge_face(body, hw, 2)
	s.pane(back, 0.12, 0.88, 0.14, 0.62, glass)
	for x: float in [-1.0, 1.0]:
		s.box(Vector3(x, 0.86, 6.02), Vector3(0.24, 0.34, 0.06), M.fin(Color("#e23a2e")))
	# The roof, front to back: clean for the riders, two hatches, seams, the cooling unit with its fans.
	for z: float in [-4.6, -1.95, 0.9, 3.1]:
		s.box(Vector3(0.0, ROOF + 0.004, z), Vector3(2.02, 0.014, 0.05), M.fin(Color("#d9a81f")))
	for z: float in [-5.05, 1.3]:
		s.box(Vector3(0.0, ROOF + 0.03, z), Vector3(0.72, 0.09, 0.62), grey)
		s.box(Vector3(0.0, ROOF + 0.085, z), Vector3(0.56, 0.03, 0.46), white)
	s.box(Vector3(0.0, ROOF + 0.15, 4.35), Vector3(1.75, 0.3, 2.1), white)
	for z: float in [3.8, 4.9]:
		for x: float in [-0.42, 0.42]:
			s.box(Vector3(x, ROOF + 0.31, z), Vector3(0.6, 0.02, 0.6), grey)
			s.box(Vector3(x, ROOF + 0.325, z), Vector3(0.4, 0.02, 0.4), black)
	# The fleet number, read from above and from behind.
	letters(s, "8180", Vector3(0.0, ROOF + 0.012, -3.75), 0.075, Vector3.LEFT, Vector3.FORWARD, Vector3.UP, black)
	# Wheels.
	for z: float in [-3.25, 2.75]:
		for sgn: float in [-1.0, 1.0]:
			s.arch(sgn * (W + 0.024), sgn, z, 0.46, 0.58, 0.32, M.fin(M.WELL), 6)
			s.wheel(Vector3(sgn * (W - 0.1), 0.46, z), 0.48, 0.3, 10, sgn, M.fin(M.TYRE), M.fin(M.HUB))
	return s.mesh(true)
