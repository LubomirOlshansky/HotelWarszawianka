extends RefCounted
## The film crew of the cow's music video, on the roof of Chałubińskiego 8 (cow_lift.gd, F 2026-12-23,
## docs/design/heli-carry.md): Młody Pyza, a rapper from Praga named after the dumplings of Bazar Różyckiego
## (cow-print fur, red tracksuit, bucket hat in the city's colours, pink shades, a Mermaid medal), Vika with her
## camera, and their set: a carpet, a lamp, two speakers and a chair for the star. Invented people: no real
## artist's face, name or line. Drawn SIZE times life, as Mućka is, so they read from the helicopter.
## The same two people as in the mission's pixel scenes, with fewer boxes.
## In the city's one actor material: set, Pyza, his two arms, Vika, Mućka's chain = 6 draw calls, only on a run.
##
## ClipCrew.build() -> rig {root, pyza, arms[2], vika}; the root stands on the roof, the star's place is its
## origin and the crew looks at it. ClipCrew.pose(rig, t, show) moves them; ClipCrew.chain_mesh() goes on Mućka.

const Models := preload("res://scripts/models.gd")

const SIZE := 2.0
## Where each one stands round the star's place (m, as drawn), for the usual view from the east: the tall things behind
## her, the people in front. All of it outside where she comes down.
const PYZA_AT := Vector3(1.6, 0, 6.4)
const VIKA_AT := Vector3(4.0, 0, -6.8)
const LAMP_AT := Vector3(-4.6, 0, -5.8)
const SPEAKERS_AT := Vector3(-6.4, 0, 3.4)
const CHAIR_AT := Vector3(-1.6, 0, -8.0)
## Nothing of the set or the crew is nearer the star's place than this: half of her length and Sling.WAIT_IN (check_cow_lift.gd).
const CLEAR := 6.4

const SKIN := Color("#f0b890")
const RED := Color("#d8362f")
const YELLOW := Color("#ffc72e")
const GOLD := Color("#ffc72e")
const FUR := Color("#f7f3ea")
const FUR_DARK := Color("#26242c")
const PINK := Color("#ff5fa2")
const HAIR := Color("#e0567f")
const TEAL := Color("#2f9e8f")
const JEANS := Color("#3b3f55")
const BLACK := Color("#2b2a33")
const LAMP := Color("#fff6d8")
const WOOD := Color("#c98a4a")
const CARPET := Color("#b3264a")

## His shoulders (as modelled).
const SHOULDER := Vector3(0.34, 1.36, 0.0)

enum Show { WAIT, WAVE, RAP }

static var _parts := {}


static func build() -> Dictionary:
	if _parts.is_empty():
		_parts = {"set": _set_mesh(), "pyza": _pyza(), "arm": _arm(false), "arm_mic": _arm(true), "vika": _vika()}
	var root := Node3D.new()
	root.name = "ClipCrew"
	root.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_add(root, "set", Vector3.ZERO)
	var pyza := _add(root, "pyza", PYZA_AT)
	var vika := _add(root, "vika", VIKA_AT)
	for m: MeshInstance3D in [pyza, vika]:
		m.scale = Vector3.ONE * SIZE
		m.rotation.y = atan2(-m.position.x, -m.position.z)
	var arms: Array[MeshInstance3D] = [_add(pyza, "arm", SHOULDER), _add(pyza, "arm_mic", Vector3(-SHOULDER.x, SHOULDER.y, 0))]
	return {"root": root, "pyza": pyza, "arms": arms, "vika": vika}


static func _add(parent: Node3D, part: String, at: Vector3) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = _parts[part]
	m.material_override = Models.material()
	m.position = at
	parent.add_child(m)
	return m


## At time `t` (s): he waits with a tapping foot, waves the helicopter in with both arms, or raps to the star.
static func pose(rig: Dictionary, t: float, show: Show) -> void:
	var pyza: Node3D = rig["pyza"]
	var arms: Array[MeshInstance3D] = rig["arms"]
	var beat := sin(t * 9.0)
	match show:
		Show.WAVE:
			pyza.position = PYZA_AT + Vector3(0, 0.35 * absf(beat), 0)
			arms[0].rotation = Vector3(0, 0, 2.6 + 0.35 * beat)
			arms[1].rotation = Vector3(0, 0, -2.6 + 0.35 * beat)
		Show.RAP:
			pyza.position = PYZA_AT + Vector3(0, 0.3 * absf(beat), 0)
			arms[0].rotation = Vector3(-1.5 + 0.5 * beat, 0, 0.5)
			arms[1].rotation = Vector3(-2.2, 0, 0.5)  # the microphone at his mouth
		_:
			pyza.position = PYZA_AT
			arms[0].rotation = Vector3(0, 0, 0.25 + 0.05 * sin(t * 2.0))
			arms[1].rotation = Vector3(-0.25, 0, -0.25)
	(rig["vika"] as Node3D).rotation.z = 0.03 * sin(t * 1.4)


# --- the parts ----------------------------------------------------------------------------------

static func _b(s: Models.Shape, at: Vector3, size: Vector3, c: Color) -> void:
	s.box(at, size, Models.fin(c), true)


## Tufts of cow-print fur over a box of half size `r` round `at`: fixed places, so every build is the same.
static func _fur(s: Models.Shape, at: Vector3, r: Vector3, rows: int, around: int, open_front: bool) -> void:
	for j in rows:
		var y := lerpf(-1.0, 1.0, (j + 0.5) / rows)
		for k in around:
			var a := TAU * (k + 0.5 * (j % 2)) / around
			var d := Vector3(cos(a), 0, sin(a))
			if open_front and d.z > 0.8:
				continue
			var p := at + Vector3(d.x * r.x, y * r.y, d.z * r.z)
			var dark := sin(p.x * 7.0 + 1.3) + sin(p.y * 6.0 + 0.4) + sin(p.z * 9.0 + a) > 0.7
			s.xform = Transform3D(Basis(Vector3.UP, -a + 0.4 * (j % 2)) * Basis(Vector3.BACK, 0.3), p)
			_b(s, Vector3.ZERO, Vector3(0.2, 2.1 * r.y / rows, 0.24), FUR_DARK if dark else FUR)
	s.xform = Transform3D.IDENTITY


## Legs, body and head in one; feet on y 0, facing +z.
static func _pyza() -> ArrayMesh:
	var s := Models.Shape.new()
	for x: float in [-0.14, 0.14]:
		_b(s, Vector3(x, 0.05, 0.05), Vector3(0.2, 0.1, 0.36), Color("#2f86d6"))   # the sliders
		_b(s, Vector3(x, 0.16, 0.0), Vector3(0.18, 0.16, 0.2), FUR)                 # the socks
		_b(s, Vector3(x, 0.5, 0.0), Vector3(0.21, 0.56, 0.23), RED)
		_b(s, Vector3(x * 1.8, 0.5, 0.0), Vector3(0.02, 0.56, 0.07), FUR)
	_b(s, Vector3(0, 1.08, 0), Vector3(0.52, 0.66, 0.34), RED)
	_b(s, Vector3(0, 1.08, 0.175), Vector3(0.05, 0.62, 0.02), FUR)
	_fur(s, Vector3(0, 1.08, -0.02), Vector3(0.32, 0.38, 0.22), 4, 12, true)
	_fur(s, Vector3(0, 1.45, -0.02), Vector3(0.3, 0.08, 0.2), 1, 10, true)
	_medal(s, Vector3(0, 1.1, 0.24), 0.17)
	for x: float in [-0.13, 0.13]:
		s.xform = Transform3D(Basis(Vector3.BACK, 0.5 * signf(x)), Vector3(x, 1.33, 0.22))
		_b(s, Vector3.ZERO, Vector3(0.07, 0.3, 0.07), GOLD)
	s.xform = Transform3D.IDENTITY
	_b(s, Vector3(0, 1.72, 0.0), Vector3(0.44, 0.42, 0.42), SKIN)
	_b(s, Vector3(0, 1.76, 0.22), Vector3(0.46, 0.13, 0.05), BLACK)
	for x: float in [-0.115, 0.115]:
		_b(s, Vector3(x, 1.76, 0.25), Vector3(0.18, 0.085, 0.03), PINK)
	_b(s, Vector3(0, 1.6, 0.215), Vector3(0.22, 0.07, 0.03), FUR)
	_b(s, Vector3(0.05, 1.6, 0.225), Vector3(0.06, 0.07, 0.03), GOLD)
	_b(s, Vector3(0, 1.9, 0), Vector3(0.76, 0.07, 0.76), YELLOW)
	_b(s, Vector3(0, 1.98, 0), Vector3(0.53, 0.1, 0.53), RED)
	_b(s, Vector3(0, 2.09, 0), Vector3(0.5, 0.13, 0.5), YELLOW)
	return s.mesh()


## A sleeve of fur from the shoulder down and a hand; the right one holds the microphone.
static func _arm(mic: bool) -> ArrayMesh:
	var s := Models.Shape.new()
	_b(s, Vector3(0, -0.25, 0), Vector3(0.17, 0.5, 0.17), FUR)
	_fur(s, Vector3(0, -0.25, 0), Vector3(0.08, 0.27, 0.08), 3, 5, false)
	_b(s, Vector3(0, -0.58, 0), Vector3(0.15, 0.16, 0.15), SKIN)
	if mic:
		_b(s, Vector3(0, -0.6, 0.12), Vector3(0.07, 0.07, 0.26), BLACK)
		_b(s, Vector3(0, -0.6, 0.29), Vector3(0.14, 0.14, 0.13), Color("#c3c9cf"))
	return s.mesh()


## Vika: pink hair, headphones, and the camera at her eye with its red light on.
static func _vika() -> ArrayMesh:
	var s := Models.Shape.new()
	for x: float in [-0.12, 0.12]:
		_b(s, Vector3(x, 0.06, 0.05), Vector3(0.18, 0.12, 0.34), FUR)
		_b(s, Vector3(x, 0.46, 0.0), Vector3(0.18, 0.7, 0.2), JEANS)
	_b(s, Vector3(0, 1.08, 0), Vector3(0.44, 0.6, 0.28), TEAL)
	_b(s, Vector3(0, 1.62, 0.02), Vector3(0.38, 0.4, 0.36), SKIN)
	_b(s, Vector3(0, 1.8, -0.03), Vector3(0.48, 0.2, 0.46), HAIR)
	_b(s, Vector3(0, 1.56, -0.18), Vector3(0.5, 0.58, 0.18), HAIR)
	for x: float in [-0.25, 0.25]:
		_b(s, Vector3(x, 1.62, 0.0), Vector3(0.1, 0.2, 0.18), BLACK)
		# Both forearms up to the camera.
		s.xform = Transform3D(Basis(Vector3.RIGHT, -0.5), Vector3(x * 1.05, 1.33, 0.24))
		_b(s, Vector3.ZERO, Vector3(0.13, 0.14, 0.5), TEAL)
		s.xform = Transform3D.IDENTITY
	_b(s, Vector3(0, 1.93, -0.02), Vector3(0.5, 0.05, 0.1), BLACK)
	_b(s, Vector3(-0.1, 1.62, 0.42), Vector3(0.26, 0.28, 0.5), BLACK)
	_b(s, Vector3(-0.1, 1.62, 0.74), Vector3(0.2, 0.2, 0.18), Color("#4a4b57"))
	_b(s, Vector3(-0.1, 1.62, 0.84), Vector3(0.14, 0.14, 0.03), Color("#8fd6ff"))
	s.box(Vector3(-0.1, 1.8, 0.3), Vector3(0.1, 0.09, 0.1), Models.fin(Color("#ff3b30"), Models.LIT_SIGN), true)
	return s.mesh()


## The gold medal with the Warsaw Mermaid as five dark strokes: sword, arm and head, body, shield, tail.
static func _medal(s: Models.Shape, at: Vector3, r: float) -> void:
	_b(s, at, Vector3(2.0 * r, 1.3 * r, 0.05), GOLD)
	_b(s, at, Vector3(1.3 * r, 2.0 * r, 0.05), GOLD)
	var dark := Color("#7a3f12")
	for q: Array in [[0.5, 0.62, 0.16, 0.6], [0.0, 0.5, 0.36, 0.34], [0.0, 0.02, 0.28, 0.7], [-0.42, 0.1, 0.34, 0.4], [0.24, -0.5, 0.6, 0.24]]:
		_b(s, at + Vector3(float(q[0]) * r, float(q[1]) * r, 0.035), Vector3(float(q[2]) * r, float(q[3]) * r, 0.02), dark)


## Mućka's own chain, in her body's frame (cow.gd): round her neck, the medal on her chest.
static func chain_mesh() -> ArrayMesh:
	var s := Models.Shape.new()
	for i in 16:
		var a := TAU * i / 16.0
		_b(s, Vector3(cos(a) * 0.44, 1.62 - 0.32 * sin(a), 1.42 + 0.34 * sin(a)), Vector3.ONE * 0.15, GOLD if i % 2 == 0 else GOLD.darkened(0.2))
	_medal(s, Vector3(0, 1.1, 1.84), 0.32)
	return s.mesh()


## The set, as drawn (not scaled): the round carpet the star stands on, the lamp, two speakers and her chair.
static func _set_mesh() -> ArrayMesh:
	var s := Models.Shape.new()
	for r: Array in [[4.4, YELLOW, 0.05], [4.0, CARPET, 0.07]]:
		for i in 24:
			var a := TAU * i / 24.0
			var b := TAU * (i + 1) / 24.0
			s.tri(Vector3(0, r[2], 0), Vector3(cos(a) * r[0], r[2], sin(a) * r[0]), Vector3(cos(b) * r[0], r[2], sin(b) * r[0]), Models.fin(r[1]), Vector3.UP)
	# The lamp on its stand, its face to the star.
	s.xform = Transform3D(Basis(Vector3.UP, atan2(-LAMP_AT.x, -LAMP_AT.z)), LAMP_AT)
	_b(s, Vector3(0, 0.06, 0), Vector3(1.6, 0.12, 0.2), BLACK)
	_b(s, Vector3(0, 0.06, 0), Vector3(0.2, 0.12, 1.6), BLACK)
	_b(s, Vector3(0, 2.2, 0), Vector3(0.18, 4.4, 0.18), BLACK)
	_b(s, Vector3(0, 4.7, 0.1), Vector3(2.0, 1.6, 0.4), BLACK)
	s.box(Vector3(0, 4.7, 0.34), Vector3(1.76, 1.36, 0.1), Models.fin(LAMP, Models.LIT_SIGN), true)
	# Two speakers on each other.
	s.xform = Transform3D(Basis(Vector3.UP, atan2(-SPEAKERS_AT.x, -SPEAKERS_AT.z)), SPEAKERS_AT)
	for j in 2:
		var y := 0.8 + 1.6 * j
		_b(s, Vector3(0, y, 0), Vector3(1.7, 1.54, 1.3), BLACK.lightened(0.06 * j))
		_b(s, Vector3(0, y, 0.67), Vector3(1.1, 1.1, 0.06), Color("#6b6d7a"))
		_b(s, Vector3(0, y, 0.72), Vector3(0.5, 0.5, 0.06), YELLOW)
	# The star's folding chair, far too small for her.
	s.xform = Transform3D(Basis(Vector3.UP, atan2(-CHAIR_AT.x, -CHAIR_AT.z)), CHAIR_AT)
	for x: float in [-0.75, 0.75]:
		_b(s, Vector3(x, 1.0, -0.4), Vector3(0.14, 2.0, 0.14), WOOD)
		_b(s, Vector3(x, 0.5, 0.4), Vector3(0.14, 1.0, 0.14), WOOD)
		_b(s, Vector3(x, 1.04, 0.0), Vector3(0.18, 0.1, 1.0), WOOD)
	_b(s, Vector3(0, 0.72, 0), Vector3(1.5, 0.1, 0.8), FUR_DARK)
	_b(s, Vector3(0, 1.7, -0.4), Vector3(1.5, 0.6, 0.1), FUR_DARK)
	_b(s, Vector3(0, 1.7, -0.34), Vector3(0.9, 0.16, 0.04), FUR)
	s.xform = Transform3D.IDENTITY
	return s.mesh()
