class_name SnowSurface
extends Node3D
## The island's snow, cut asphalt and banks in one opaque batch. The blade heap and the
## last-patch markers each add one surface. Ground heights and instance slots are set up once.

const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
const UPDATE_INTERVAL := 0.1
const ASPHALT_LIFT := 0.065  # above the lot and road overlays, below the street markings
const FRESH_HEIGHT := 0.20
const BANK_RISE := 0.46
const TOP := 0
const EAST := 1
const SOUTH := 2
const FACES_PER_CELL := 3

var _field: SnowField
var _ground: Callable
var _size: Vector2i
var _cell: float
var _heights: PackedFloat32Array
var _cover: MultiMeshInstance3D
var _batch: MultiMesh
var _face_slot: PackedInt32Array
var _slot_face: PackedInt32Array
var _visible_faces: int
var _heap: MeshInstance3D
var _markers: MultiMeshInstance3D
var _marker_points: PackedVector2Array
var _cooldown: float


## The callable returns the road height in world metres at (x, z).
func setup(field: SnowField, ground: Callable) -> void:
	_field = field
	_ground = ground
	_size = field.grid_size
	_cell = field.cell_size
	if _cover == null:
		_build_nodes()
	top_level = true
	transform = Transform3D.IDENTITY
	_heap.hide()
	highlight([])
	_cover.visible = _size.x > 2 and _size.y > 2
	if not _cover.visible:
		set_process(false)
		return
	var count := _size.x * _size.y
	var corner_stride := _size.x + 1
	_heights.resize(corner_stride * (_size.y + 1))
	var low := INF
	var high := -INF
	for i in _heights.size():
		var p := field.grid_origin + Vector2(i % corner_stride, i / corner_stride) * _cell
		var y: float = ground.call(p.x, p.y)
		_heights[i] = y
		low = minf(low, y)
		high = maxf(high, y)

	# Each active cell has a top. Give every shared edge touching the mask one
	# optional slot for the face between the two heights.
	var capacity := 0
	for z in range(_size.y - 1):
		for x in range(_size.x - 1):
			var i := z * _size.x + x
			if field.cell_amount(i) >= 0.0:
				capacity += 3
			else:
				capacity += int(field.cell_amount(i + 1) >= 0.0) + int(field.cell_amount(i + _size.x) >= 0.0)
	_batch.instance_count = capacity
	InstanceBuffers.whiten(_batch)
	var origin := field.grid_origin
	_batch.custom_aabb = AABB(Vector3(origin.x, low - 0.03, origin.y),
		Vector3(float(_size.x) * _cell, high - low + 0.8, float(_size.y) * _cell))
	_face_slot.resize(count * FACES_PER_CELL)
	_slot_face.resize(capacity)
	reset()
	set_process(true)


## Upload a fresh field into the same slots and keep its sampled ground.
func reset() -> void:
	_heap.hide()
	highlight([])
	if not _cover.visible:
		return
	_face_slot.fill(-1)
	_visible_faces = 0
	for z in range(_size.y - 1):
		for x in range(_size.x - 1):
			var i := z * _size.x + x
			if _field.cell_amount(i) >= 0.0:
				_update_top(i)
			_update_edge(i, EAST)
			_update_edge(i, SOUTH)
	_finish_update()


## Update only the edited tops and their adjacent faces. Empty or flat edges
## use no draw slots. The packed buffers and meshes stay resident.
func _process(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)
	if not _field.dirty or _cooldown > 0.0:
		return
	for slot in _field.changed_count:
		var i := _field.changed_cell(slot)
		_update_top(i)
		_update_edge(i, EAST)
		_update_edge(i - 1, EAST)
		_update_edge(i, SOUTH)
		_update_edge(i - _size.x, SOUTH)
	_finish_update()
	_update_markers()


func _finish_update() -> void:
	_batch.visible_instance_count = _visible_faces
	_field.acknowledge_changes()
	_cooldown = UPDATE_INTERVAL


## Mark the centres of leftover patches with gold in one instanced batch.
func highlight(points: Array) -> void:
	_marker_points.resize(points.size())
	for i in points.size():
		_marker_points[i] = points[i]
	if _markers != null:
		_update_markers()


func _update_markers() -> void:
	var batch := _markers.multimesh
	if batch.instance_count < _marker_points.size():
		batch.instance_count = _marker_points.size()
	var slot := 0
	for p: Vector2 in _marker_points:
		var amount := _field.snow_at(p)
		if not _field.needs_cut(p):
			continue
		var at := Vector3(p.x, _ground_at(p) + _height(amount) + 0.06, p.y)
		batch.set_instance_transform(slot, Transform3D(Basis.IDENTITY, at))
		slot += 1
	batch.visible_instance_count = slot


## Spread and raise the heap as the blade fills. Left to right across the blade
## points across the tractor, so the clockwise perpendicular points ahead in X/Z.
func load_wall(left: Vector2, right: Vector2, load: float) -> void:
	if _heap == null:
		return
	var span := right - left
	if load <= 0.0 or span.length_squared() < 0.0001:
		_heap.hide()
		return
	var fullness := sqrt(minf(load, 1.0))
	var forward := Vector2(span.y, -span.x).normalized()
	var depth := lerpf(0.19, 1.05, fullness)
	var centre := (left + right) * 0.5
	var y_left := _ground_at(left)
	var y_right := _ground_at(right)
	var y_centre := (y_left + y_right) * 0.5
	var front := forward * depth
	_heap.transform = Transform3D(
		Vector3(span.x, y_right - y_left, span.y),
		Vector3.UP * lerpf(0.07, 0.72, fullness),
		Vector3(front.x, _ground_at(centre + front) - y_centre, front.y),
		Vector3(centre.x, y_centre + ASPHALT_LIFT, centre.y))
	_heap.show()


func _ground_at(p: Vector2) -> float:
	var cell := (p - _field.grid_origin) / _cell
	var xy := Vector2i(cell.floor())
	if xy.x < 0 or xy.y < 0 or xy.x >= _size.x or xy.y >= _size.y:
		return _ground.call(p.x, p.y)
	var stride := _size.x + 1
	var i := xy.y * stride + xy.x
	var uv := cell - Vector2(xy)
	# Split along the same diagonal as the drawn top.
	if uv.x >= uv.y:
		return _heights[i] + (_heights[i + 1] - _heights[i]) * uv.x + (_heights[i + stride + 1] - _heights[i + 1]) * uv.y
	return _heights[i] + (_heights[i + stride] - _heights[i]) * uv.y + (_heights[i + stride + 1] - _heights[i + stride]) * uv.x


static func _height(amount: float) -> float:
	if amount < 0.0:
		return -0.025
	return ASPHALT_LIFT + FRESH_HEIGHT * minf(amount, 1.0) + BANK_RISE * (1.0 - exp(-maxf(amount - 1.0, 0.0) * 0.55))


func _update_top(i: int) -> void:
	var amount := _field.cell_amount(i)
	var stride := _size.x + 1
	var corner := i + i / _size.x
	var y := _heights[corner]
	var y_x := _heights[corner + 1] - y
	var y_z := _heights[corner + stride] - y
	var twist := _heights[corner + stride + 1] - y - y_x - y_z
	var p := _field.grid_origin + Vector2(i % _size.x, i / _size.x) * _cell
	var pose := Transform3D(Vector3(_cell, y_x, 0.0), Vector3.UP, Vector3(0.0, y_z, _cell),
		Vector3(p.x, y + _height(amount), p.y))
	_put_face(i * FACES_PER_CELL + TOP, pose, Color(twist, 1.0, minf(amount, 1.0), 0.0))


func _update_edge(i: int, side: int) -> void:
	var neighbour := i + (1 if side == EAST else _size.x)
	var amount := _field.cell_amount(i)
	var other := _field.cell_amount(neighbour)
	var face := i * FACES_PER_CELL + side
	if amount == other:
		_remove_face(face)
		return
	var bottom := _height(minf(amount, other))
	var rise := _height(maxf(amount, other)) - bottom
	if rise < 0.0001:
		_remove_face(face)
		return
	var stride := _size.x + 1
	var corner := i + i / _size.x + (1 if side == EAST else stride)
	var y := _heights[corner]
	var dy := _heights[corner + (stride if side == EAST else 1)] - y
	var start := _field.grid_origin + Vector2(corner % stride, corner / stride) * _cell
	var edge := Vector3(0.0, dy, _cell) if side == EAST else Vector3(_cell, dy, 0.0)
	var across := Vector3.RIGHT if side == EAST else Vector3.FORWARD
	var pose := Transform3D(edge, across, Vector3.UP * rise, Vector3(start.x, y + bottom, start.y))
	var shade := 0.61 if (side == EAST) == (amount > other) else 0.74
	_put_face(face, pose, Color(0.0, shade, minf(maxf(amount, other), 1.0), 1.0))


func _put_face(face: int, pose: Transform3D, data: Color) -> void:
	var slot := _face_slot[face]
	if slot < 0:
		slot = _visible_faces
		_visible_faces += 1
		_slot_face[slot] = face
		_face_slot[face] = slot
	_batch.set_instance_transform(slot, pose)
	_batch.set_instance_custom_data(slot, data)


func _remove_face(face: int) -> void:
	var slot := _face_slot[face]
	if slot < 0:
		return
	_face_slot[face] = -1
	_visible_faces -= 1
	if slot == _visible_faces:
		return
	var moved := _slot_face[_visible_faces]
	_slot_face[slot] = moved
	_face_slot[moved] = slot
	_batch.set_instance_transform(slot, _batch.get_instance_transform(_visible_faces))
	_batch.set_instance_custom_data(slot, _batch.get_instance_custom_data(_visible_faces))


func _build_nodes() -> void:
	# The instances are written from _process, not from physics steps: nothing to interpolate.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_cover = MultiMeshInstance3D.new()
	_cover.name = "SnowCover"
	_cover.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_cover.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	_cover.material_override = _snow_material()
	_batch = MultiMesh.new()
	_batch.transform_format = MultiMesh.TRANSFORM_3D
	_batch.use_custom_data = true
	InstanceBuffers.prepare(_batch)
	_batch.mesh = _quad()
	_cover.multimesh = _batch
	add_child(_cover)

	_heap = MeshInstance3D.new()
	_heap.name = "BladeHeap"
	_heap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_heap.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var material := _snow_material()
	material.set_shader_parameter(&"blade_heap", true)
	_heap.material_override = material
	_heap.mesh = _heap_mesh()
	add_child(_heap)

	_markers = MultiMeshInstance3D.new()
	_markers.name = "SnowPatches"
	_markers.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_markers.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var gold := _snow_material()
	gold.set_shader_parameter(&"patch_marker", true)
	_markers.material_override = gold
	_markers.multimesh = MultiMesh.new()
	_markers.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_markers.multimesh.mesh = _marker_mesh()
	_markers.multimesh.instance_count = 12
	add_child(_markers)


static func _snow_material() -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = load("res://shaders/snow_field.gdshader")
	return material


static func _quad() -> ArrayMesh:
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3.ZERO, Vector3.RIGHT, Vector3(1.0, 0.0, 1.0), Vector3.BACK])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## A low, wide faceted wedge, with a crest tucked against the middle of the blade.
static func _heap_mesh() -> ArrayMesh:
	var rim := PackedVector2Array([Vector2(-0.52, 0.02), Vector2(0.52, 0.02), Vector2(0.57, 0.42),
		Vector2(0.27, 1.0), Vector2(-0.29, 0.94), Vector2(-0.56, 0.38)])
	var crest := Vector3(-0.04, 1.0, 0.29)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in rim.size():
		var a := rim[i]
		var b := rim[(i + 1) % rim.size()]
		var shade := 0.74 + float(i % 3) * 0.085
		tool.set_color(Color(shade, shade, shade))
		tool.add_vertex(Vector3(a.x, 0.0, a.y))
		tool.add_vertex(Vector3(b.x, 0.0, b.y))
		tool.add_vertex(crest)
	return tool.commit()


## A flat diamond brackets the patch from above, with a small upright apex for Behind.
static func _marker_mesh() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var a := Vector3.RIGHT * 0.51
	for i in 4:
		var b := Vector3(-a.z, 0.0, a.x)
		tool.add_vertex(a)
		tool.add_vertex(b)
		tool.add_vertex(a * 0.72)
		tool.add_vertex(b)
		tool.add_vertex(b * 0.72)
		tool.add_vertex(a * 0.72)
		tool.add_vertex(a * 0.30)
		tool.add_vertex(b * 0.30)
		tool.add_vertex(Vector3.UP * 0.37)
		a = b
	return tool.commit()
