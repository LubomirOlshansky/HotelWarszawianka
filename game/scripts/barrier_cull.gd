extends RefCounted
## The city camera's coarse visibility test for the static Panels and Slogans batches.

const META := &"barrier_bounds"
const CELL_SIZE := 64.0
## A camera that slid less than this since the last test keeps its answer (audit of #1753: the
## per-frame cost); the planes are widened by the same amount so a skipped frame never hides a
## batch that is in view (orthographic: a slide of d m moves each plane at most d m).
const MOVE_SKIP := 1.0
const PLANE_TOLERANCE := 0.01 + MOVE_SKIP
## The cost of each update that ran a test, in µs (the last 600, for --probe).
var spent_usec := PackedFloat32Array()


## Filled in the city build, including on the worker. Pack the parent and each occupied cell as
## position/size pairs. Each box owns the entire geometry assigned by its midpoint.
class OccupiedCells:
	var _boxes: Dictionary[Vector2i, AABB] = {}

	func add(mid: Vector3, bounds: AABB) -> void:
		var key := Vector2i(floori(mid.x / CELL_SIZE), floori(mid.z / CELL_SIZE))
		_boxes[key] = _boxes[key].merge(bounds) if _boxes.has(key) else bounds

	func packed(parent: AABB, tolerance: float = 0.0) -> PackedVector3Array:
		var bounds := PackedVector3Array([parent.position, parent.size])
		var keys := _boxes.keys()
		keys.sort()
		for key: Vector2i in keys:
			var box := _boxes[key].grow(tolerance)
			bounds.append(box.position)
			bounds.append(box.size)
		return bounds


## Static node -> world-space center/half-extent pairs, parent first. Prepared on arrival.
var _batches: Dictionary[GeometryInstance3D, PackedVector3Array] = {}
## The batches this test hid. A batch something else hid (--exp=noprops) is never shown from here.
var _culled: Dictionary[GeometryInstance3D, bool] = {}
var _dirty := false
var _view_valid := false
var _camera: Camera3D
var _transform := Transform3D.IDENTITY
var _projection := Vector4.ZERO
var _viewport_size := Vector2.ZERO


func add_sector(sector: Node3D) -> void:
	# The streamer also sends sector_ready before mounting the root and its children.
	if not sector.is_inside_tree():
		return
	for child in sector.get_children():
		var batch := child as GeometryInstance3D
		if batch == null or not batch.has_meta(META) or _batches.has(batch):
			continue
		var bounds: Variant = batch.get_meta(META)
		if not bounds is PackedVector3Array or bounds.size() < 4 or bounds.size() % 2 != 0:
			continue
		var world := PackedVector3Array()
		var xf := batch.global_transform
		for i in range(0, bounds.size(), 2):
			var box := xf * AABB(bounds[i], bounds[i + 1])
			world.append(box.get_center())
			world.append(box.size * 0.5)
		_batches[batch] = world
		batch.tree_exiting.connect(_remove.bind(batch), CONNECT_ONE_SHOT)
		_dirty = true


func _remove(batch: GeometryInstance3D) -> void:
	_batches.erase(batch)
	_set_seen(batch, true)


func _set_seen(batch: GeometryInstance3D, seen: bool) -> void:
	if seen:
		if _culled.erase(batch):
			batch.show()
	elif batch.visible:
		_culled[batch] = true
		batch.hide()


func update(camera: Camera3D) -> void:
	if _batches.is_empty():
		return
	if camera == null or not camera.is_inside_tree() or not camera.is_current() \
			or camera.projection != Camera3D.PROJECTION_ORTHOGONAL \
			or camera.physics_interpolation_mode != Node.PHYSICS_INTERPOLATION_MODE_OFF \
			or camera.h_offset != 0.0 or camera.v_offset != 0.0:
		show_all()
		return
	var xf := camera.global_transform
	var projection := Vector4(camera.size, camera.near, camera.far, float(camera.keep_aspect))
	var viewport_size := camera.get_viewport().get_visible_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		show_all()
		return
	if not _dirty and _view_valid and camera == _camera and xf.basis == _transform.basis \
			and xf.origin.distance_squared_to(_transform.origin) < MOVE_SKIP * MOVE_SKIP \
			and projection == _projection and viewport_size == _viewport_size:
		return
	var t0 := Time.get_ticks_usec()
	var planes := camera.get_frustum()
	if planes.size() != 6:
		show_all()
		return
	_camera = camera
	_transform = xf
	_projection = projection
	_viewport_size = viewport_size
	_view_valid = true
	_dirty = false
	var abs_normals := PackedVector3Array()
	for plane: Plane in planes:
		abs_normals.append(plane.normal.abs())
	for batch: GeometryInstance3D in _batches:
		_set_seen(batch, _intersects(_batches[batch], planes, abs_normals))
	if spent_usec.size() >= 600:
		spent_usec.remove_at(0)
	spent_usec.append(float(Time.get_ticks_usec() - t0))


func show_all() -> void:
	# Also called before Fotka takes over the camera, including while main's process is paused.
	if not _view_valid:
		return
	for batch: GeometryInstance3D in _batches:
		_set_seen(batch, true)
	_view_valid = false
	_camera = null


static func _intersects(boxes: PackedVector3Array, planes: Array[Plane], abs_normals: PackedVector3Array) -> bool:
	if _outside(boxes[0], boxes[1], planes, abs_normals):
		return false
	for i in range(2, boxes.size(), 2):
		if not _outside(boxes[i], boxes[i + 1], planes, abs_normals):
			return true
	return false


## As in dev_harness.gd's view census, a box is outside if all its corners are in front of a
## single plane. The projection radius gives the nearest point's distance without enumerating corners.
static func _outside(center: Vector3, half: Vector3, planes: Array[Plane], abs_normals: PackedVector3Array) -> bool:
	for i in planes.size():
		if planes[i].distance_to(center) > abs_normals[i].dot(half) + PLANE_TOLERANCE:
			return true
	return false
