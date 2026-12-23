extends RefCounted
## Oskar Spalony, the late striker of the footballer mission (F 2026-12-23, docs/design/heli-striker.md), and the
## white club sofa from THE WJU he refuses to get off: he flies to his match lying on it. An invented player: no
## real face, club, crest or number. Both are drawn SIZE times life so they read from the helicopter (the sofa is
## as long as a car); everybody on the pitch is drawn at the same size (stadium_match.gd), so he fits in there.
## A rig of rigid parts in the city's one actor material: sofa, body, two arms, two legs, ball = 7 draw calls,
## drawn only on a run. The sofa stands on y = 0 along its x, its seat facing +z.
##
## Striker.build() -> rig {root, sofa, oskar, body, arms[2], legs[2], ball}; `lounge` and `stand` pose it, the
## caller moves rig.root (the sofa) and, once he is on his feet, rig.oskar (top level).

const Models := preload("res://scripts/models.gd")

const SIZE := 1.8
## Legs of the sofa to the ring its straps meet in, as modelled and as drawn.
const TIE := 2.6
const TALL := TIE * SIZE

const LEATHER := Color("#f4f1ea")
const LEATHER_DARK := Color("#d3cdc1")
## The seat and the cushion under his head: darker than he is, so his white shorts and green shirt stand out.
const SEAT_TONE := Color("#b9a99a")
const VIOLET := Color("#7b4bc4")
const RUG := Color("#4a2f7a")
const GOLD := Color("#e0b04a")
const STRAP := Color("#ff7a2a")
const STEEL := Color("#c3c9cf")
const SHIRT := Color("#2bb365")
const COLLAR := Color("#f4f1ea")
const SHORTS := Color("#f4f1ea")
const SOCKS := Color("#2bb365")
const BOOTS := Color("#ff5a1f")
const SKIN := Color("#e9b48c")
const HAIR := Color("#9c4a22")
const SHADES := Color("#ff9a2e")
const DRINK := Color("#ff6fa3")
const BALL := Color("#f7f7f4")
const BALL_DARK := Color("#22242a")

## Heights on him (m, as modelled): the hip joint, the shoulders over it.
const HIP := 0.92
const SHOULDER := 0.52
## The seat of the sofa, and where his hip rests on it (x along it, his head towards -x).
const SEAT := 0.52
const LIE_AT := Vector3(-0.32, SEAT + 0.15, 0.06)
## How far he sits up against the armrest (rad).
const PROPPED := 0.62

static var _parts := {}


static func build() -> Dictionary:
	if _parts.is_empty():
		_parts = {"sofa": _sofa(), "body": _body(), "arm": _arm(false), "arm_drink": _arm(true), "leg": _leg(), "ball": ball_mesh()}
	var root := Node3D.new()
	root.name = "ClubSofa"
	root.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var sofa := _add(root, "sofa", Vector3.ZERO)
	sofa.scale = Vector3.ONE * SIZE
	var oskar := Node3D.new()
	oskar.name = "Oskar"
	root.add_child(oskar)
	var body := _add(oskar, "body", Vector3.ZERO)
	var arms: Array[MeshInstance3D] = [_add(body, "arm_drink", Vector3(-0.3, SHOULDER, 0)), _add(body, "arm", Vector3(0.3, SHOULDER, 0))]
	var legs: Array[MeshInstance3D] = [_add(oskar, "leg", Vector3(-0.12, 0, 0)), _add(oskar, "leg", Vector3(0.12, 0, 0))]
	var ball := _add(root, "ball", Vector3.ZERO)
	return {"root": root, "sofa": sofa, "oskar": oskar, "body": body, "arms": arms, "legs": legs, "ball": ball}


static func _add(parent: Node3D, part: String, at: Vector3) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = _parts[part]
	m.material_override = Models.material()
	m.position = at
	parent.add_child(m)
	return m


## Lying on the sofa at time `t`: one arm behind his head, a sip now and then, a foot that keeps the club's beat,
## the ball tossed and caught. `wild` 0..1: he holds on with both hands, his legs up.
static func lounge(rig: Dictionary, t: float, wild := 0.0) -> void:
	var oskar: Node3D = rig["oskar"]
	# Lying along the sofa: his up is its -x, his front is up; propped on the armrest.
	var lying := Basis(Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 1, 0)) * Basis(Vector3.RIGHT, PROPPED)
	oskar.top_level = false
	oskar.transform = Transform3D(lying.scaled(Vector3.ONE * SIZE), LIE_AT * SIZE)
	(rig["body"] as Node3D).rotation = Vector3(0.0, 0.0, 0.06 * sin(t * 1.3))
	var arms: Array[MeshInstance3D] = rig["arms"]
	var legs: Array[MeshInstance3D] = rig["legs"]
	var sip := smoothstep(0.75, 0.95, sin(t * 0.7))
	arms[0].rotation = Vector3(lerpf(lerpf(-0.9, -2.3, sip), -0.3, wild), 0.0, lerpf(-0.35, -0.9, wild))
	arms[0].mesh = _parts["arm_drink"]
	arms[1].rotation = Vector3(lerpf(-3.63, -0.4, wild), 0.0, lerpf(-0.45, 1.0, wild))
	# The legs flat on the cushions and over the far armrest, crossed; kicking when it swings.
	var beat := 0.12 * absf(sin(t * 4.0))
	legs[0].rotation = Vector3(-PROPPED * 0.25 - beat - 0.5 * wild * (0.6 + 0.4 * sin(t * 9.0)), 0.0, 0.1)
	legs[1].rotation = Vector3(-PROPPED * 0.55 - 0.5 * wild * (0.6 - 0.4 * sin(t * 9.0)), 0.0, -0.12)
	var up := absf(sin(t * 2.4)) * (1.0 - wild)
	var ball: Node3D = rig["ball"]
	ball.top_level = false
	ball.transform = Transform3D(Basis(Vector3.BACK, t * 3.0).scaled(Vector3.ONE * SIZE), Vector3(-0.1, SEAT + 0.55 + 0.75 * up, 0.12) * SIZE)


## On his feet at `at`, facing `yaw`: `run` 0..1 swings arms and legs, `cheer` 0..1 throws both arms up, `dizzy`
## 0..1 sways him.
static func stand(rig: Dictionary, at: Vector3, yaw: float, t: float, run := 0.0, cheer := 0.0, dizzy := 0.0) -> void:
	var oskar: Node3D = rig["oskar"]
	oskar.top_level = true
	var sway := Basis(Vector3.BACK, 0.35 * dizzy * sin(t * 3.1)) * Basis(Vector3.RIGHT, 0.2 * dizzy * sin(t * 2.3) + 0.14 * run)
	var hop := absf(sin(t * 7.0)) * 0.45 * cheer + absf(sin(t * 9.0)) * 0.08 * run
	oskar.global_transform = Transform3D((Basis(Vector3.UP, yaw) * sway).scaled(Vector3.ONE * SIZE), at + Vector3(0, (HIP + hop) * SIZE, 0))
	(rig["body"] as Node3D).rotation = Vector3.ZERO
	var arms: Array[MeshInstance3D] = rig["arms"]
	var legs: Array[MeshInstance3D] = rig["legs"]
	arms[0].mesh = _parts["arm"]  # the smoothie stays behind
	var swing := 0.9 * run * sin(t * 9.0)
	for i in 2:
		var side := -1.0 if i == 0 else 1.0
		arms[i].rotation = Vector3(-swing * side - 0.2, 0.0, side * lerpf(0.12, 2.6 + 0.2 * sin(t * 12.0), cheer))
		legs[i].rotation = Vector3(swing * side, 0.0, side * 0.04)


# --- the parts ----------------------------------------------------------------------------------

## A box from `a` to `b`, `w` wide.
static func _bar(s: Models.Shape, a: Vector3, b: Vector3, w: float, c: Color) -> void:
	var y := (b - a).normalized()
	var x := y.cross(Vector3.RIGHT if absf(y.x) < 0.9 else Vector3.FORWARD).normalized()
	var frame := s.xform
	s.xform = frame * Transform3D(Basis(x, y, x.cross(y)), (a + b) * 0.5)
	s.box(Vector3.ZERO, Vector3(w, a.distance_to(b), w), Models.fin(c), true)
	s.xform = frame


## The sofa: a plinth on gold feet, two seat and two back cushions, fat armrests, buttons, a gold line, and the
## four orange lifting straps up to the steel ring at TIE.
static func _sofa() -> ArrayMesh:
	var s := Models.Shape.new()
	for x: float in [-1.35, 1.35]:
		for z: float in [-0.42, 0.42]:
			s.box(Vector3(x, 0.07, z), Vector3(0.12, 0.14, 0.12), Models.fin(GOLD), true)
	s.box(Vector3(0, 0.24, 0), Vector3(3.0, 0.2, 1.16), Models.fin(LEATHER_DARK), true)
	s.box(Vector3(0, 0.33, 0.585), Vector3(3.0, 0.04, 0.02), Models.fin(GOLD), true)
	for x: float in [-0.63, 0.63]:
		s.box(Vector3(x, 0.43, 0.1), Vector3(1.22, 0.2, 0.96), Models.fin(SEAT_TONE), true)
		s.box(Vector3(x, 0.8, -0.42), Vector3(1.22, 0.62, 0.3), Models.fin(LEATHER), true)
		for b: float in [-0.32, 0.0, 0.32]:
			s.box(Vector3(x + b, 0.86, -0.265), Vector3(0.05, 0.05, 0.03), Models.fin(GOLD), true)
	s.box(Vector3(0, 0.62, -0.6), Vector3(3.0, 1.0, 0.1), Models.fin(LEATHER_DARK), true)
	for x: float in [-1.4, 1.4]:
		s.box(Vector3(x, 0.55, 0.0), Vector3(0.32, 0.56, 1.2), Models.fin(LEATHER), true)
		s.box(Vector3(x, 0.86, 0.0), Vector3(0.4, 0.12, 1.24), Models.fin(LEATHER), true)
		for z: float in [-0.52, 0.52]:
			_bar(s, Vector3(x * 0.98, 0.3, z), Vector3(x * 0.98, 0.95, z * 1.12), 0.09, STRAP)
			_bar(s, Vector3(x * 0.98, 0.95, z * 1.12), Vector3(0, TIE - 0.14, 0), 0.07, STRAP)
	# A cushion behind his head.
	s.box(Vector3(-1.02, 0.76, 0.1), Vector3(0.3, 0.42, 0.66), Models.fin(VIOLET), true)
	s.box(Vector3(0, TIE - 0.08, 0), Vector3(0.26, 0.24, 0.1), Models.fin(STEEL), true)
	return s.mesh()


## The club's round rug the sofa stands on: it stays on the roof, and shows a white sofa on a white deck.
static func rug_mesh() -> ArrayMesh:
	var s := Models.Shape.new()
	var ring: Array = [[1.0, RUG, 0.03], [0.86, GOLD, 0.045], [0.8, RUG.lightened(0.12), 0.06]]
	for r: Array in ring:
		for i in 20:
			var a := TAU * i / 20.0
			var b := TAU * (i + 1) / 20.0
			var k: float = r[0]
			s.tri(Vector3(0, r[2], 0), Vector3(cos(a) * 3.2 * k, r[2], sin(a) * 2.0 * k), Vector3(cos(b) * 3.2 * k, r[2], sin(b) * 2.0 * k),
					Models.fin(r[1]), Vector3.UP)
	return s.mesh()


## Hips, shirt, neck and head; origin at the hip, facing +z.
static func _body() -> ArrayMesh:
	var s := Models.Shape.new()
	s.box(Vector3(0, 0.03, 0), Vector3(0.44, 0.24, 0.27), Models.fin(SHORTS), true)
	s.box(Vector3(0, 0.38, 0), Vector3(0.5, 0.5, 0.29), Models.fin(SHIRT), true)
	s.box(Vector3(0, 0.62, 0.01), Vector3(0.26, 0.06, 0.27), Models.fin(COLLAR), true)
	s.box(Vector3(0, 0.69, 0), Vector3(0.13, 0.1, 0.13), Models.fin(SKIN), true)
	s.box(Vector3(0, 0.87, 0.01), Vector3(0.31, 0.32, 0.31), Models.fin(SKIN), true)
	s.box(Vector3(0, 0.87, 0.19), Vector3(0.07, 0.07, 0.06), Models.fin(SKIN.darkened(0.08)), true)
	s.box(Vector3(0, 0.77, 0.165), Vector3(0.17, 0.035, 0.02), Models.fin(Color("#fffaf0")), true)
	# Tousled hair with a headband, the orange sunglasses.
	s.box(Vector3(0, 1.05, -0.02), Vector3(0.36, 0.12, 0.36), Models.fin(HAIR), true)
	s.box(Vector3(0, 0.92, -0.16), Vector3(0.36, 0.3, 0.1), Models.fin(HAIR), true)
	for h: Array in [[-0.12, 0.08, 0.3], [0.05, 0.12, -0.2], [0.13, 0.02, 0.4], [-0.03, -0.1, -0.35]]:
		s.xform = Transform3D(Basis(Vector3.BACK, h[2]), Vector3(h[0], 1.13, h[1]))
		s.box(Vector3.ZERO, Vector3(0.12, 0.12, 0.13), Models.fin(HAIR), true)
	s.xform = Transform3D.IDENTITY
	s.box(Vector3(0, 0.99, 0.0), Vector3(0.335, 0.045, 0.335), Models.fin(COLLAR), true)
	for x: float in [-0.085, 0.085]:
		s.box(Vector3(x, 0.9, 0.18), Vector3(0.14, 0.09, 0.03), Models.fin(SHADES), true)
	s.box(Vector3(0, 0.925, 0.175), Vector3(0.32, 0.025, 0.03), Models.fin(BALL_DARK), true)
	return s.mesh()


## An arm hanging from the shoulder; one holds the pink smoothie.
static func _arm(drink: bool) -> ArrayMesh:
	var s := Models.Shape.new()
	s.box(Vector3(0, -0.11, 0), Vector3(0.15, 0.27, 0.17), Models.fin(SHIRT), true)
	s.box(Vector3(0, -0.26, 0), Vector3(0.155, 0.04, 0.175), Models.fin(COLLAR), true)
	s.box(Vector3(0, -0.42, 0), Vector3(0.11, 0.34, 0.12), Models.fin(SKIN), true)
	if drink:
		s.box(Vector3(0, -0.6, 0.12), Vector3(0.15, 0.15, 0.24), Models.fin(DRINK), true)
		s.box(Vector3(0, -0.6, 0.245), Vector3(0.17, 0.17, 0.03), Models.fin(COLLAR), true)
		s.box(Vector3(0.02, -0.6, 0.33), Vector3(0.03, 0.03, 0.16), Models.fin(BALL_DARK), true)
	return s.mesh()


## A leg from the hip down: shorts, thigh, green sock, orange boot.
static func _leg() -> ArrayMesh:
	var s := Models.Shape.new()
	s.box(Vector3(0, -0.16, 0), Vector3(0.21, 0.3, 0.25), Models.fin(SHORTS), true)
	s.box(Vector3(0, -0.38, 0), Vector3(0.16, 0.2, 0.18), Models.fin(SKIN), true)
	s.box(Vector3(0, -0.63, 0), Vector3(0.165, 0.36, 0.18), Models.fin(SOCKS), true)
	s.box(Vector3(0, -0.47, 0), Vector3(0.175, 0.06, 0.19), Models.fin(COLLAR), true)
	s.box(Vector3(0, -0.86, 0.05), Vector3(0.17, 0.12, 0.32), Models.fin(BOOTS), true)
	return s.mesh()


## A football a little larger than life: a white cube-sphere with dark patches, origin in its middle.
static func ball_mesh() -> ArrayMesh:
	var s := Models.Shape.new()
	var r := 0.19
	var first := s.pos.size()
	for i in 4:
		for k in 8:
			var q: Array[Vector3] = []
			for e: Array in [[i, k], [i, k + 1], [i + 1, k + 1], [i + 1, k]]:
				var th := PI * float(e[0]) / 4.0
				var ph := TAU * float(e[1]) / 8.0
				q.append(Vector3(sin(th) * cos(ph), cos(th), sin(th) * sin(ph)) * r)
			var out := (q[0] + q[1] + q[2] + q[3]) * 0.25
			s.quad(q[0], q[1], q[2], q[3], Models.fin(BALL_DARK if (i * 3 + k) % 4 == 0 else BALL), out)
	s.smooth_from(first)
	return s.mesh()
