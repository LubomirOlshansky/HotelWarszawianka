extends Node3D
## The 3D padel court's fixed geometry: turf, lines, net, glass, mesh and frame, shared by both
## venues (a venue passes its colours and adds what stands around it). Metres, y up, the net at
## z = 0, the court inside |x| < 5 and |z| < 10: the same frame as the match simulation, so the
## ball bounces on what you see. Plain materials for now (plan phase 2); phase 4 dresses them.
## Cost: every repeated part is one MultiMesh, so the court is under 15 draw calls.
## Each back wall is its own node: watch_from() hides the one between the camera and the players.

const HALF_W := 5.0
const HALF_L := 10.0
const SERVICE := 6.95
const LINE := 0.05
const GLASS_H := 3.0
const MESH_H := 4.0
## The side walls step down from the corner: [to |z|, glass height, frame height].
const SIDE := [[8.0, 3.0, 4.0], [6.0, 2.0, 4.0], [0.8, 0.0, 3.0]]

var turf := Color("#1b5c93")
var steel := Color("#1c313d")
## The back walls by end: [0] at -z, [1] at +z.
var _backs: Array[Node3D] = []


func _ready() -> void:
	for i in 2:
		var back := Node3D.new()
		add_child(back)
		_backs.append(back)
	_plane(Vector2(HALF_W * 2.0, HALF_L * 2.0), Vector3.ZERO, _mat(turf, 0.95))
	_lines()
	_net()
	_frame()
	_glass()


## Hide the back wall the camera looks through; call it whenever the camera has moved.
func watch_from(eye: Vector3) -> void:
	_backs[0].visible = eye.z > -HALF_L
	_backs[1].visible = eye.z < HALF_L


func _mat(c: Color, rough := 0.6) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	if c.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


func _plane(size: Vector2, at: Vector3, mat: Material) -> void:
	var p := PlaneMesh.new()
	p.size = size
	var n := MeshInstance3D.new()
	n.mesh = p
	n.position = at
	n.material_override = mat
	add_child(n)


func _many(list: Array[Transform3D], mat: Material, shadows := true, parent: Node3D = self) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = BoxMesh.new()
	mm.instance_count = list.size()
	for i in list.size():
		mm.set_instance_transform(i, list[i])
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = mat
	if not shadows:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(n)


static func _box(a: Vector3, b: Vector3) -> Transform3D:
	return Transform3D(Basis.from_scale((b - a).abs()), (a + b) * 0.5)


func _lines() -> void:
	var l: Array[Transform3D] = []
	for s: float in [-1.0, 1.0]:
		l.append(_box(Vector3(-HALF_W, 0.0, s * SERVICE - LINE * 0.5), Vector3(HALF_W, 0.004, s * SERVICE + LINE * 0.5)))
	# The centre line runs 20 cm past each service line.
	l.append(_box(Vector3(-LINE * 0.5, 0.0, -SERVICE - 0.2), Vector3(LINE * 0.5, 0.004, SERVICE + 0.2)))
	_many(l, _mat(Color("#eef1ec"), 0.9), false)


func _net() -> void:
	# 0.88 m in the middle, 0.92 m at the posts: the tape is cut in short straight pieces.
	var tape: Array[Transform3D] = []
	var n := 20
	for i in n:
		var x0 := lerpf(-HALF_W, HALF_W, float(i) / n)
		var x1 := lerpf(-HALF_W, HALF_W, float(i + 1) / n)
		var y := 0.88 + 0.04 * pow((x0 + x1) * 0.5 / HALF_W, 2.0)
		tape.append(_box(Vector3(x0, y - 0.05, -0.012), Vector3(x1, y, 0.012)))
	_many(tape, _mat(Color("#f2f2ea"), 0.8), false)
	_many([_box(Vector3(-HALF_W, 0.0, -0.004), Vector3(HALF_W, 0.84, 0.004))], _mat(Color(0.05, 0.08, 0.1, 0.45)), false)
	_many([_box(Vector3(-HALF_W - 0.1, 0.0, -0.06), Vector3(-HALF_W, 1.05, 0.06)),
			_box(Vector3(HALF_W, 0.0, -0.06), Vector3(HALF_W + 0.1, 1.05, 0.06))], _mat(steel))


func _frame() -> void:
	var f: Array[Transform3D] = []
	var w := 0.04
	for s: float in [-1.0, 1.0]:
		var z := s * (HALF_L + w)
		var b: Array[Transform3D] = []
		for i in 6:
			var x := lerpf(-HALF_W, HALF_W, i / 5.0)
			b.append(_box(Vector3(x - w, 0.0, z - w), Vector3(x + w, MESH_H, z + w)))
		for y: float in [GLASS_H, MESH_H]:
			b.append(_box(Vector3(-HALF_W, y - w, z - w), Vector3(HALF_W, y + w, z + w)))
		_many(b, _mat(steel, 0.45), true, _backs[int(s > 0.0)])
		for side: float in [-1.0, 1.0]:
			var x := side * (HALF_W + w)
			var from := HALF_L
			for part: Array in SIDE:
				var to: float = part[0]
				for y: float in ([part[1], part[2]] if part[1] > 0.0 else [1.0, part[2]]):
					f.append(_box(Vector3(x - w, y - w, s * to), Vector3(x + w, y + w, s * from)))
				var zz := from
				while zz > to - 0.01:
					f.append(_box(Vector3(x - w, 0.0, s * zz - w), Vector3(x + w, part[2], s * zz + w)))
					zz -= 2.0
				from = to
	_many(f, _mat(steel, 0.45))


func _glass() -> void:
	var g: Array[Transform3D] = []
	var mat := _mat(Color(0.62, 0.8, 0.84, 0.14), 0.05)
	for s: float in [-1.0, 1.0]:
		_many([_box(Vector3(-HALF_W, 0.0, s * HALF_L), Vector3(HALF_W, GLASS_H, s * (HALF_L + 0.012)))], mat, false, _backs[int(s > 0.0)])
		for side: float in [-1.0, 1.0]:
			var from := HALF_L
			for part: Array in SIDE:
				if part[1] > 0.0:
					g.append(_box(Vector3(side * HALF_W, 0.0, s * float(part[0])), Vector3(side * (HALF_W + 0.012), part[1], s * from)))
				from = part[0]
	_many(g, mat, false)
