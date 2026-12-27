extends Node3D
## The 3D padel court's fixed geometry: turf, lines, net, glass, mesh and frame, shared by both
## venues (a venue passes its colours and adds what stands around it). Metres, y up, the net at
## z = 0, the court inside |x| < 5 and |z| < 10: the same frame as the match simulation, so the
## ball bounces on what you see. The side walls share a batch per material. Travelling replays
## swap in the far side alone.

const Art := preload("res://scripts/threaded_art.gd")
const MATCH_ART := "res://scripts/padel3d/match3d.gd"
const MeshKit := preload("res://scripts/padel3d/mesh_kit.gd")
const TURF := preload("res://shaders/padel3d_turf.gdshader")
const GLASS := preload("res://shaders/padel3d_glass.gdshader")
const WIRE := preload("res://shaders/padel3d_mesh.gdshader")
const DESKA_BOARDS := preload("res://art/padel3d/signs/deska_court.png")
const HALF_W := 5.0
const HALF_L := 10.0
const GLASS_H := 3.0
const MESH_H := 4.0
const BOARD_H := 0.2
## The side walls step down from the corner: [to |z|, glass height, frame height].
## ball.gd bounces the ball off these same steps.
const SIDE := [[8.0, 3.0, 4.0], [6.0, 2.0, 3.0], [0.0, 0.0, 3.0]]

## Set before the court enters the tree.
var turf := Color("#1f5f9e")
var steel := Color("#0d1318")
var glass := Color(0.42, 0.72, 0.74, 0.045)
var sheen := Color(1.0, 0.86, 0.68, 0.3)
var board_texture: Texture2D = DESKA_BOARDS
## The back walls by end: [0] at -z, [1] at +z.
var _backs: Array[Node3D] = []
# Each batch has three meshes: both sides, negative X only, and positive X only.
var _side_batches: Dictionary[MeshInstance3D, Array] = {}
var _side_view := 0


func _ready() -> void:
	for i in 2:
		var back := Node3D.new()
		back.name = ["BackNegativeZ", "BackPositiveZ"][i]
		add_child(back)
		_backs.append(back)
	_turf()
	_net()
	_frame()
	_walls()
	_boards()


## Clear the back wall in every view, and the near side only in the travelling replay.
func watch_from(eye: Vector3, outside_replay := false) -> void:
	_backs[0].visible = eye.z > -HALF_L
	_backs[1].visible = eye.z < HALF_L
	var side_view := 0
	if outside_replay and absf(eye.x) >= HALF_W:
		side_view = 1 if eye.x > 0.0 else 2
	if side_view != _side_view:
		for batch: MeshInstance3D in _side_batches:
			batch.mesh = _side_batches[batch][side_view]
		_side_view = side_view


func _add_side_batch(negative: MeshInstance3D, positive: MeshInstance3D, label: String) -> void:
	var tool := SurfaceTool.new()
	tool.append_from(negative.mesh, 0, Transform3D.IDENTITY)
	tool.append_from(positive.mesh, 0, Transform3D.IDENTITY)
	var both := tool.commit()
	_side_batches[negative] = [both, negative.mesh, positive.mesh]
	negative.mesh = both
	positive.free()
	_add_batch(self, negative, label)


func _shade(shader: Shader, values: Dictionary) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = shader
	for k: String in values:
		m.set_shader_parameter(k, values[k])
	return m


## Tiling noise: r fibres, g worn patches, b sand.
static func grain() -> ImageTexture:
	var generated := Art.generated_for(MATCH_ART)
	if not generated.has("grain"):
		generated["grain"] = _make_grain()
	return generated["grain"]


static func _make_grain() -> ImageTexture:
	var size := 256
	var parts: Array[Image] = []
	for part: Array in [[0.32, 3, 3], [0.012, 3, 11], [0.45, 1, 29]]:
		var n := FastNoiseLite.new()
		n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		n.frequency = part[0]
		n.fractal_octaves = part[1]
		n.seed = part[2]
		parts.append(n.get_seamless_image(size, size))
	var data := PackedByteArray()
	data.resize(size * size * 3)
	var raw: Array[PackedByteArray] = []
	for p in parts:
		p.convert(Image.FORMAT_L8)
		raw.append(p.get_data())
	for i in size * size:
		data[i * 3] = raw[0][i]
		data[i * 3 + 1] = raw[1][i]
		data[i * 3 + 2] = raw[2][i]
	var img := Image.create_from_data(size, size, false, Image.FORMAT_RGB8, data)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


func _turf() -> void:
	var p := PlaneMesh.new()
	p.size = Vector2(HALF_W, HALF_L) * 2.0
	var n := MeshInstance3D.new()
	n.mesh = p
	n.material_override = _shade(TURF, {"turf": turf, "grain": grain()})
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add_batch(self, n, "Turf")


## Flat panels sharing one material, with UV in metres.
func _panels(list: Array[PackedVector3Array], mat: Material) -> MeshInstance3D:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var uv := PackedVector2Array()
	for q in list:
		var along := (q[1] - q[0])
		var up := (q[3] - q[0])
		var normal := along.cross(up).normalized()
		for i: int in [0, 1, 2, 0, 2, 3]:
			v.append(q[i])
			n.append(normal)
			uv.append(Vector2(0.0 if i == 0 or i == 3 else along.length(), q[i].y))
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	a[Mesh.ARRAY_TEX_UV] = uv
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var node := MeshInstance3D.new()
	node.mesh = m
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node


func _add_batch(parent: Node3D, node: MeshInstance3D, label: String) -> void:
	node.name = label
	parent.add_child(node)


static func _wall(x0: float, z0: float, x1: float, z1: float, y0: float, y1: float) -> PackedVector3Array:
	return PackedVector3Array([Vector3(x0, y0, z0), Vector3(x1, y0, z1), Vector3(x1, y1, z1), Vector3(x0, y1, z0)])


func _net() -> void:
	# 0.88 m in the middle, 0.92 m at the posts.
	var k := MeshKit.new()
	var tape := Color("#c9ccc8")
	var n := 20
	var cloth: Array[PackedVector3Array] = []
	for i in n:
		var x0 := lerpf(-HALF_W, HALF_W, float(i) / n)
		var x1 := lerpf(-HALF_W, HALF_W, float(i + 1) / n)
		var y := 0.88 + 0.04 * pow((x0 + x1) * 0.5 / HALF_W, 2.0)
		k.box(Vector3(x0, y - 0.05, -0.012), Vector3(x1, y, 0.012), tape)
		cloth.append(_wall(x0, 0.0, x1, 0.0, 0.02, y - 0.05))
	k.box(Vector3(-HALF_W, 0.015, -0.006), Vector3(HALF_W, 0.035, 0.006), Color("#1a2026"))
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(s * HALF_W, 0.0, -0.07), Vector3(s * (HALF_W + 0.12), 1.05, 0.07), steel)
		k.tube(Vector3(s * (HALF_W + 0.06), 0.82, 0.07), Vector3(s * (HALF_W + 0.06), 0.82, 0.13), 0.05, 0.05, 8, Color("#3b4650"))
	_add_batch(self, k.done(), "NetFrame")
	_add_batch(self, _panels(cloth, _shade(WIRE, {"wire": Color(0.02, 0.05, 0.09, 0.62), "cell": 0.045, "thick": 0.0045})), "NetWire")


func _frame() -> void:
	var w := 0.04
	var sides: Array[MeshKit] = [MeshKit.new(), MeshKit.new()]
	var dark := steel.darkened(0.35)
	for s: float in [-1.0, 1.0]:
		var z := s * (HALF_L + w)
		var b := MeshKit.new()
		for i in 6:
			var x := lerpf(-HALF_W, HALF_W, i / 5.0)
			b.box(Vector3(x - w, 0.0, z - w), Vector3(x + w, MESH_H, z + w), steel)
			b.box(Vector3(x - 0.1, 0.0, z - 0.1), Vector3(x + 0.1, 0.015, z + 0.1), dark)
			if i > 0 and i < 5:
				# The clamps that hold two panes to a post.
				for y: float in [0.45, 1.5, 2.6]:
					b.box(Vector3(x - 0.05, y, z - s * 0.06), Vector3(x + 0.05, y + 0.035, z - s * 0.03), Color("#2b343b"))
		for y: float in [GLASS_H, MESH_H]:
			b.box(Vector3(-HALF_W, y - w, z - w), Vector3(HALF_W, y + w, z + w), steel)
		_add_batch(_backs[int(s > 0.0)], b.done(true, 0.45), "Frame")
		for side: float in [-1.0, 1.0]:
			var frame := sides[int(side > 0.0)]
			var x := side * (HALF_W + w)
			var from := HALF_L
			for part: Array in SIDE:
				var to: float = part[0]
				for y: float in ([part[1], part[2]] if part[1] > 0.0 else [1.0, part[2]]):
					frame.box(Vector3(x - w, y - w, s * to), Vector3(x + w, y + w, s * from), steel)
				var zz := from
				while zz > to - 0.01:
					frame.box(Vector3(x - w, 0.0, s * zz - w), Vector3(x + w, part[2], s * zz + w), steel)
					frame.box(Vector3(x - 0.1, 0.0, s * zz - 0.1), Vector3(x + 0.1, 0.015, s * zz + 0.1), dark)
					if part[1] > 0.0:
						for y: float in [0.45, part[1] * 0.5, part[1] - 0.35]:
							frame.box(Vector3(side * (HALF_W - 0.03), y, s * zz - 0.045), Vector3(side * (HALF_W + 0.01), y + 0.035, s * zz + 0.045), Color("#2b343b"))
					zz -= 2.0
				from = to
	_add_side_batch(sides[0].done(true, 0.45), sides[1].done(true, 0.45), "SideFrame")


func _walls() -> void:
	var clear := _shade(GLASS, {"tint": glass, "sheen": sheen})
	var wire := _shade(WIRE, {"wire": Color(steel, 0.5), "cell": 0.05, "thick": 0.0032})
	for s: float in [-1.0, 1.0]:
		var back := _backs[int(s > 0.0)]
		var z := s * HALF_L
		_add_batch(back, _panels([_wall(-HALF_W, z, HALF_W, z, 0.0, GLASS_H)], clear), "Glass")
		_add_batch(back, _panels([_wall(-HALF_W, z, HALF_W, z, GLASS_H, MESH_H)], wire), "Wire")
	var glasses: Array[MeshInstance3D] = []
	var wires: Array[MeshInstance3D] = []
	for side: float in [-1.0, 1.0]:
		var side_glass: Array[PackedVector3Array] = []
		var side_wire: Array[PackedVector3Array] = []
		var x := side * HALF_W
		for s: float in [-1.0, 1.0]:
			var from := HALF_L
			for part: Array in SIDE:
				var to: float = part[0]
				if part[1] > 0.0:
					side_glass.append(_wall(x, s * from, x, s * to, 0.0, part[1]))
				side_wire.append(_wall(x, s * from, x, s * to, part[1], part[2]))
				from = to
		glasses.append(_panels(side_glass, clear))
		wires.append(_panels(side_wire, wire))
	_add_side_batch(glasses[0], glasses[1], "SideGlass")
	_add_side_batch(wires[0], wires[1], "SideWire")


## The black boards at the foot of the glass, with the club's name.
func _boards() -> void:
	var m := StandardMaterial3D.new()
	m.albedo_texture = board_texture
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	# Anisotropic only with clamp: the anisotropic repeat sampler is past the A13's 16 (black court).
	m.texture_repeat = false
	m.roughness = 0.6
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var sides: Array[MeshInstance3D] = []
	for side: float in [-1.0, 1.0]:
		var strip := SurfaceTool.new()
		strip.begin(Mesh.PRIMITIVE_TRIANGLES)
		for s: float in [-1.0, 1.0]:
			var a := Vector3(side * (HALF_W - 0.012), 0.0, side * (10.0 if s < 0.0 else -0.9))
			var b := Vector3(a.x, 0.0, side * (0.9 if s < 0.0 else -10.0))
			_strip(strip, a, b)
		sides.append(_board_mesh(strip, m))
	_add_side_batch(sides[0], sides[1], "SideBoards")
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		var back := SurfaceTool.new()
		back.begin(Mesh.PRIMITIVE_TRIANGLES)
		_strip(back, Vector3(-s * HALF_W, 0.0, s * (HALF_L - 0.012)), Vector3(s * HALF_W, 0.0, s * (HALF_L - 0.012)))
		_add_batch(_backs[i], _board_mesh(back, m), "Boards")


## One board strip from a to b, the sign once per 3.2 m piece (U 0..1 from b's end, the piece at a cut
## short): the sign material clamps (anisotropic repeat is past the A13's samplers), so the repeat is
## in the geometry, not the sampler.
func _strip(t: SurfaceTool, a: Vector3, b: Vector3) -> void:
	var up := Vector3(0.0, BOARD_H, 0.0)
	var n := (b - a).cross(up).normalized()
	var reps := a.distance_to(b) / (BOARD_H * 16.0)
	var u := 0.0
	while u < reps - 0.001:
		var w := minf(1.0, reps - u)
		var p := b.lerp(a, u / reps)
		var q := b.lerp(a, (u + w) / reps)
		for v: Array in [[q, w, 1.0], [q + up, w, 0.0], [p + up, 0.0, 0.0], [q, w, 1.0], [p + up, 0.0, 0.0], [p, 0.0, 1.0]]:
			t.set_normal(n)
			t.set_uv(Vector2(v[1], v[2]))
			t.add_vertex(v[0])
		u += w


func _board_mesh(t: SurfaceTool, m: Material) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = t.commit()
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n
