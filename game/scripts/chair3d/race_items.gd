extends RefCounted
## Floor 38's live document trays and hazards. Four opaque single-surface batches share their
## meshes between races. Stage builds the pools once and presents the simulation's current state.

const Race := preload("res://scripts/chair3d/race.gd")
const Track := preload("res://scripts/chair3d/track.gd")
const INK := Color("#07392f")
const PAPER := Color("#fff9e8")
const YELLOW := Color("#ffca32")
## At most eight riders may use a hazard every .42 s: four three-wing casts over a mail
## lifetime (1.65 s), or thirteen signs over a wet-floor lifetime (5.25 s), per rider.
const MAIL_CAPACITY := 8 * 4 * 3
const WET_CAPACITY := 8 * 13
## 8 × 8 stamps in the document order of Race._use: cup, envelope, caution, door,
## dossier, three shots, key, plane and handshake. The atlas is created with the shared meshes.
const STAMPS := [
	[0x10, 0x08, 0x7c, 0x46, 0x46, 0x7c, 0x38, 0x7e],
	[0x00, 0x7e, 0x66, 0x5a, 0x42, 0x42, 0x7e, 0x00],
	[0x18, 0x18, 0x3c, 0x34, 0x76, 0x66, 0xef, 0xff],
	[0x7e, 0x42, 0x42, 0x4a, 0x4e, 0x42, 0x42, 0x7e],
	[0x78, 0x4c, 0x7e, 0x42, 0x5a, 0x42, 0x7e, 0x00],
	[0x00, 0xa8, 0xa8, 0xa8, 0xa8, 0xa8, 0xf8, 0x00],
	[0x38, 0x44, 0x54, 0x38, 0x10, 0x1c, 0x10, 0x1c],
	[0x10, 0x10, 0x38, 0x7c, 0xfe, 0x10, 0x38, 0x00],
	[0x00, 0x66, 0x9f, 0xb1, 0x6e, 0x34, 0x18, 0x00],
]

static var _tray_mesh: ArrayMesh
static var _stamp_mesh: PlaneMesh
static var _mail_mesh: ArrayMesh
static var _wet_mesh: ArrayMesh

var _track: Track
var _trays: MultiMesh
var _stamps: MultiMesh
var _mail: MultiMesh
var _wet: MultiMesh
var _tray_poses: Array[Transform3D] = []
var _tray_slots := PackedInt32Array()
var _tray_items := PackedInt32Array()
var _mail_poses: Array[Transform3D] = []
var _wet_poses: Array[Transform3D] = []
var _sample := PackedFloat64Array([0.0, 0.0, 0.0, 0.0, 0.0])


func _init(stage: Node3D, race: Race) -> void:
	if race.trays.is_empty():
		return
	_track = race.track as Track
	if _tray_mesh == null:
		_build_meshes()
	var bounds := AABB()
	for point: Vector2 in Track.POINTS:
		bounds = bounds.expand(Vector3(point.x, 0.0, point.y))
	bounds = bounds.grow(9.0)  # lane width, spline overshoot and the item's own geometry
	_trays = _batch(stage, "Trays", _tray_mesh, race.trays.size(), bounds)
	_stamps = _batch(stage, "TrayStamps", _stamp_mesh, race.trays.size(), bounds, true)
	_mail = _batch(stage, "Mail", _mail_mesh, MAIL_CAPACITY, bounds)
	_wet = _batch(stage, "WetFloor", _wet_mesh, WET_CAPACITY, bounds)
	for tray: Race.Tray in race.trays:
		_tray_poses.append(_pose(tray.s, tray.x, 0.0))
	_tray_slots.resize(_tray_poses.size())
	_tray_slots.fill(-1)
	_tray_items.resize(_tray_poses.size())
	_tray_items.fill(-1)
	var unused_pose := Transform3D(Basis.IDENTITY, Vector3.INF)
	_mail_poses.resize(MAIL_CAPACITY)
	_mail_poses.fill(unused_pose)
	_wet_poses.resize(WET_CAPACITY)
	_wet_poses.fill(unused_pose)


## Keep only live objects in the visible prefix. Tray transforms change only when that prefix
## changes. Hazards use the same track sample as riders, with a reusable five-value buffer.
func draw(race: Race, show_items: bool) -> void:
	if _trays == null:
		return
	var nt := 0
	var nm := 0
	var nw := 0
	if show_items:
		for i in race.trays.size():
			var tray: Race.Tray = race.trays[i]
			if not tray.active:
				continue
			if _tray_slots[nt] != i:
				_tray_slots[nt] = i
				_trays.set_instance_transform(nt, _tray_poses[i])
				_stamps.set_instance_transform(nt, _tray_poses[i].translated(Vector3(0, .162, 0)))
			if _tray_items[nt] != tray.item:
				_tray_items[nt] = tray.item
				_stamps.set_instance_custom_data(nt, Color(float(tray.item), 0, 0, 0))
			nt += 1
		for hazard: Race.Hazard in race.hazards:
			if hazard.mail:
				# Mail drifts backwards and fans out toward its wing.
				_place_hazard(_mail, _mail_poses, nm, _pose(hazard.s, hazard.x, hazard.wing * .42))
				nm += 1
			else:
				_place_hazard(_wet, _wet_poses, nw, _pose(hazard.s, hazard.x, 0.0))
				nw += 1
	_trays.visible_instance_count = nt
	_stamps.visible_instance_count = nt
	_mail.visible_instance_count = nm
	_wet.visible_instance_count = nw


## Avoid repeating unchanged instance writes, including the stationary signs during a race.
static func _place_hazard(batch: MultiMesh, poses: Array[Transform3D], index: int, pose: Transform3D) -> void:
	if poses[index] != pose:
		poses[index] = pose
		batch.set_instance_transform(index, pose)


func _pose(s: float, lane: float, yaw: float) -> Transform3D:
	_track.at(s, lane, _sample)
	return Transform3D(Basis(Vector3.UP, _sample[4] + yaw), Vector3(_sample[0], 0.0, _sample[1]))


static func _batch(stage: Node3D, label: String, mesh: Mesh, count: int, bounds: AABB, custom := false) -> MultiMesh:
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_custom_data = custom
	batch.mesh = mesh
	batch.instance_count = count
	batch.visible_instance_count = 0
	batch.custom_aabb = bounds
	var node := MultiMeshInstance3D.new()
	node.name = label
	node.multimesh = batch
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	stage.add_child(node)
	return batch


static func _build_meshes() -> void:
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = .85
	var surface := SurfaceTool.new()
	# A shallow letter tray with a low front lip and a raised document stack.
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	_box(surface, Vector3(0, .057, 0), Vector3(.84, .10, .64), INK)
	_box(surface, Vector3(0, .131, -.29), Vector3(.84, .05, .06), INK)
	for side: float in [-1.0, 1.0]:
		_box(surface, Vector3(side * .39, .128, 0), Vector3(.06, .044, .54), INK)
	_box(surface, Vector3(0, .133, .015), Vector3(.55, .054, .46), PAPER)
	_tray_mesh = _commit(surface, material)
	_stamp_mesh = _stamped_paper()
	# A sealed ivory envelope with a dark folded flap, tilted toward the chase camera.
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var envelope := Transform3D(Basis(Vector3.RIGHT, .36), Vector3(0, .42, 0))
	_box(surface, Vector3.ZERO, Vector3(.72, .045, .48), PAPER, envelope)
	_triangle(surface, envelope * Vector3(-.35, .024, -.22), envelope * Vector3(.35, .024, -.22), envelope * Vector3(0, .024, .10), INK)
	_triangle(surface, envelope * Vector3(-.32, .025, -.22), envelope * Vector3(.32, .025, -.22), envelope * Vector3(0, .025, .07), Color("#d8c6a0"))
	_mail_mesh = _commit(surface, material)
	# A folding yellow sign, with a caution triangle and exclamation mark facing either direction.
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side: float in [-1.0, 1.0]:
		var panel := Transform3D(Basis(Vector3.UP, 0.0 if side > 0.0 else PI) * Basis(Vector3.RIGHT, -.32), Vector3(0, .33, side * .115))
		_box(surface, Vector3.ZERO, Vector3(.64, .69, .05), YELLOW, panel)
		_triangle(surface, panel * Vector3(-.24, -.205, .027), panel * Vector3(0, .233, .027), panel * Vector3(.24, -.205, .027), INK)
		_box(surface, Vector3(0, .009, .028), Vector3(.039, .15, .002), YELLOW, panel)
		_box(surface, Vector3(0, -.107, .028), Vector3(.039, .042, .002), YELLOW, panel)
	_wet_mesh = _commit(surface, material)


static func _stamped_paper() -> PlaneMesh:
	var atlas := Image.create_empty(24, 24, false, Image.FORMAT_RGB8)
	atlas.fill(PAPER)
	for i in STAMPS.size():
		for y in 8:
			for x in 8:
				if (int(STAMPS[i][y]) & (1 << (7 - x))) != 0:
					atlas.set_pixel((i % 3) * 8 + x, (i / 3) * 8 + y, INK)
	var shader := Shader.new()
	shader.code = """shader_type spatial;
uniform sampler2D stamps : source_color, filter_nearest, repeat_disable;
varying flat float stamp;
void vertex() {
	stamp = INSTANCE_CUSTOM.r;
}
void fragment() {
	vec2 cell = vec2(mod(stamp, 3.0), floor(stamp / 3.0));
	ALBEDO = texture(stamps, (cell * 8.0 + UV * 7.0 + 0.5) / 24.0).rgb;
	ROUGHNESS = 0.9;
}"""
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("stamps", ImageTexture.create_from_image(atlas))
	var paper := PlaneMesh.new()
	paper.size = Vector2(.28, .28)
	paper.material = material
	return paper


## PrimitiveMesh produces the box arrays on the CPU. Merge them into one coloured surface.
static func _box(surface: SurfaceTool, centre: Vector3, size: Vector3, colour: Color, pose := Transform3D.IDENTITY) -> void:
	var box := BoxMesh.new()
	box.size = size
	var arrays := box.get_mesh_arrays()
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	surface.set_color(colour)
	for i in indices:
		surface.add_vertex(pose * (centre + vertices[i]))


static func _triangle(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, colour: Color) -> void:
	surface.set_color(colour)
	surface.add_vertex(a)
	surface.add_vertex(b)
	surface.add_vertex(c)


static func _commit(surface: SurfaceTool, material: Material) -> ArrayMesh:
	surface.generate_normals()
	surface.set_material(material)
	return surface.commit()
