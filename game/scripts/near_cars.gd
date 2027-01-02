extends RefCounted
## Traffic's detailed street bodies. The simulation and its final body rows belong to traffic.gd.
## A lens gives at most twelve of those rows to three cabin batches. The rest keep the far mesh.

const Models := preload("res://scripts/models.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
const DIR := "res://data/street_cars/"
## Chassis order is Models.TRAFFIC[CAR]. Each row holds its three cabin looks.
const BODIES := [
	["compact_hatch", "city_car", "small_crossover"],
	["modern_saloon", "liftback", "older_saloon"],
	["modern_estate", "older_wagon", "pickup"],
	["compact_suv", "coupe_crossover", "mpv"],
]
const CABINS := 3
## Chassis and cabin of the pickup in BODIES.
const PICKUP := Vector2i(2, 2)
const LIMIT := 12
## Traffic.Kind.CAR. Row shares the render fields without importing traffic.gd.
const CAR := 0
const ENTER_SQ := 55.0 * 55.0
const KEEP_SQ := 62.0 * 62.0
## Metres past the edge of the picture: a car half inside it must not keep the plain body and then swap.
const EDGE := 2.6
const PICK_EVERY := 6

## The render fields of a Traffic.Driver. This keeps the selection typed without a script cycle.
class Row extends RefCounted:
	var active := false
	var generation := 0
	var kind := 0
	var slot := -1
	## This frame's render row only. The pool, AI and collision bodies keep slot.
	var row := -1
	var pos := Vector3.ZERO
	var hit_shift := Vector3.ZERO

## --near-cars=off (dev_flags.gd): measure the frame without the detailed bodies.
static var off := false
## --near-cars=log: every 600 uploads, how many detailed bodies were drawn (proof for a phone run).
static var log_on := false
static var _log := PackedInt32Array([0, 0, 0])
static var _meshes: Array[ArrayMesh] = []
## Chassis * CABINS + cabin: where the roof starts, metres up.
static var _roofs := {}

var batches: Array[MultiMesh] = []
## An empty batch still costs a draw in every pass, so its node hides.
var _nodes: Array[MultiMeshInstance3D] = []
var _rids: Array[RID] = []
var _buffers: Array[PackedFloat32Array] = []
var _counts := PackedInt32Array([0, 0, 0])
var _stride := 16
var _on := false
var _tick := 0
var _selected: Array[Row] = []
var _generation := PackedInt32Array()
var _distance: Array[float] = []
var _draw_at := PackedInt32Array()
var _kept := PackedInt32Array()
var _size := 0
## The level's share of LIMIT (tiers.gd `lens_cars`).
var _most := LIMIT


## Load one cabin at a time on the title's loading budget.
func setup(owner: Node3D, far: MultiMeshInstance3D, box: AABB) -> void:
	_kept.resize(far.multimesh.instance_count)
	_selected.resize(LIMIT)
	_generation.resize(LIMIT)
	_distance.resize(LIMIT)
	_draw_at.resize(LIMIT)
	_stride = 20 if InstanceBuffers.widen else 16
	for cabin in CABINS:
		await LoadYield.tick("street cars cabin %d" % cabin)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		InstanceBuffers.prepare(mm)
		mm.mesh = family_mesh(cabin)
		mm.instance_count = LIMIT
		mm.visible_instance_count = 0
		mm.custom_aabb = box
		var node := MultiMeshInstance3D.new()
		node.multimesh = mm
		node.material_override = Models.material()
		node.cast_shadow = far.cast_shadow
		node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		node.visible = false
		owner.add_child(node)
		_nodes.append(node)
		batches.append(mm)
		_rids.append(mm.get_rid())
		var buf := PackedFloat32Array()
		buf.resize(LIMIT * _stride)
		# Compatibility also reads the per-instance colour, kept white across every upload.
		if _stride == 20:
			buf.fill(1.0)
		_buffers.append(buf)


static func body(chassis: int, cabin: int) -> Models.Shape:
	var id: String = BODIES[chassis][cabin]
	var spec: Variant = JSON.parse_string(FileAccess.get_file_as_string(DIR + id + ".json"))
	if not spec is Dictionary:
		push_error("near_cars: missing street car %s" % id)
		return Models.Shape.new()
	# Loaded here and not preloaded: traffic.gd is in main.tscn's script chain (check_load_memory.gd).
	return load("res://scripts/show_cars.gd")._shape(spec, true)


static func roof(chassis: int, cabin: int) -> float:
	var key := chassis * CABINS + cabin
	if not _roofs.has(key):
		var spec: Variant = JSON.parse_string(FileAccess.get_file_as_string(DIR + String(BODIES[chassis][cabin]) + ".json"))
		## The cabin's rings from the front: the second is the roof's front edge, its last number the height.
		_roofs[key] = float(spec["cabin"][1][4]) if spec is Dictionary else 1.5
	return _roofs[key]


static func family_mesh(cabin: int) -> ArrayMesh:
	if _meshes.is_empty():
		_meshes.resize(CABINS)
	if _meshes[cabin] == null:
		var bodies: Array[Models.Shape] = []
		for chassis in BODIES.size():
			bodies.append(body(chassis, cabin))
		_meshes[cabin] = Models.family(align(bodies))
	return _meshes[cabin]


## Keep the full vertex-colour triplet as part of the finish so the sky reflection survives morphing.
## Shape.tri has already put every face in clockwise order. Preserve that order when pairing faces.
static func align(bodies: Array[Models.Shape]) -> Array[Models.Shape]:
	var palettes: Array[Dictionary] = []
	var counts := {}
	var finishes := {}
	for s in bodies:
		var by_finish := {}
		for t in s.solid.size():
			if s.solid[t] == 0:
				continue
			var b := t * 3
			var uv := s.uv[b]
			var key := Vector4i(s.col[b].to_rgba32(), s.col[b + 1].to_rgba32(),
					s.col[b + 2].to_rgba32(), int(uv.x) * 64 + int(uv.y))
			if not by_finish.has(key):
				by_finish[key] = []
				finishes[key] = [s.col[b], s.col[b + 1], s.col[b + 2], uv]
			var group: Array = by_finish[key]
			group.append(b)
			counts[key] = maxi(int(counts.get(key, 0)), group.size())
		palettes.append(by_finish)
	var aligned: Array[Models.Shape] = []
	for i in bodies.size():
		var src := bodies[i]
		var dst := Models.Shape.new()
		for key: Vector4i in counts:
			var group: Array = palettes[i].get(key, [])
			var finish: Array = finishes[key]
			for t in int(counts[key]):
				var real := t < group.size()
				var b: int = group[t] if real else 0
				dst.solid.append(int(real))
				dst.flip.append(0)
				for k in 3:
					dst.pos.append(src.pos[b + k] if real else Vector3.ZERO)
					dst.nrm.append(src.nrm[b + k] if real else Vector3.UP)
					dst.col.append(finish[k])
					dst.uv.append(finish[3])
		aligned.append(dst)
	return aligned


## Copy the final, possibly pitched row. Traffic has already sent its flat beam rows.
func upload(most: int, drivers: Array, camera: Camera3D, far: PackedFloat32Array) -> void:
	if log_on:
		_count_log()
	if most <= 0 or off:
		if _on:
			for bank in batches.size():
				batches[bank].visible_instance_count = 0
				_nodes[bank].visible = false
			_selected.fill(null)
			_size = 0
			_tick = 0
			_on = false
		return
	_on = true
	var cap := mini(most, LIMIT)
	if _tick == 0 or cap != _most:
		_most = cap
		_pick(drivers, camera)
	_tick = (_tick + 1) % PICK_EVERY
	_counts.fill(0)
	for i in _size:
		_draw_at[i] = -1
		var d := _selected[i]
		if not d.active or d.generation != _generation[i] or d.row < 0:
			continue
		var src := d.row * 16
		var bank := clampi(int(far[src + 12] * 0.5), 0, CABINS - 1)
		var index := _counts[bank]
		_counts[bank] = index + 1
		_draw_at[i] = bank * LIMIT + index
		var dst := index * _stride
		var buf := _buffers[bank]
		for k in 12:
			buf[dst + k] = far[src + k]
			far[src + k] = 0.0
		for k in 4:
			buf[dst + _stride - 4 + k] = far[src + 12 + k]
	for bank in CABINS:
		var count := _counts[bank]
		var mm := batches[bank]
		if mm.visible_instance_count != count:
			mm.visible_instance_count = count
			_nodes[bank].visible = count > 0
		if count > 0:
			RenderingServer.multimesh_set_buffer(_rids[bank], _buffers[bank])


## The bodies on the screen since the last upload.
func _count_log() -> void:
	var drawn := 0
	for mm in batches:
		drawn += mm.visible_instance_count
	_log[0] += 1
	_log[1] += drawn
	_log[2] = maxi(_log[2], drawn)
	if _log[0] == 600:
		print("near_cars: 600 frames, %.1f detailed cars on average, %d at most" % [_log[1] / 600.0, _log[2]])
		_log.fill(0)


## Drop the visible instance immediately if traffic frees its driver between submissions.
func drop(d: Row) -> void:
	var i := _selected.find(d)
	if i < 0:
		return
	var at := _draw_at[i]
	if at >= 0:
		var bank := at / LIMIT
		var mm := batches[bank]
		var index := at % LIMIT
		if index == mm.visible_instance_count - 1:
			mm.visible_instance_count = index
			_nodes[bank].visible = index > 0
		else:
			# Fold the row in our own copy: set_instance_transform would read the batch back from the GPU.
			var buf := _buffers[bank]
			for k in 12:
				buf[index * _stride + k] = 0.0
			RenderingServer.multimesh_set_buffer(_rids[bank], buf)
	_size -= 1
	_selected[i] = _selected[_size]
	_generation[i] = _generation[_size]
	_draw_at[i] = _draw_at[_size]
	_selected[_size] = null


func _pick(drivers: Array, camera: Camera3D) -> void:
	_kept.fill(-1)
	for i in _size:
		var d := _selected[i]
		if d.active and d.generation == _generation[i] and d.slot >= 0:
			_kept[d.slot] = d.generation
	_selected.fill(null)
	_size = 0
	var xf := camera.get_camera_transform()
	var inverse := xf.basis.transposed()
	var viewport := camera.get_viewport().get_visible_rect().size
	var aspect := viewport.x / maxf(viewport.y, 1.0)
	var tangent := tan(deg_to_rad(camera.fov) * 0.5)
	var slope_y := tangent if camera.keep_aspect == Camera3D.KEEP_HEIGHT else tangent / maxf(aspect, 0.001)
	var slope_x := slope_y * aspect
	var near := camera.near
	var far := camera.far
	var worst := 0
	for d: Row in drivers:
		if d.kind != CAR or d.row < 0 or not d.active:
			continue
		var offset := d.pos + d.hit_shift - xf.origin
		var dist := offset.length_squared()
		var threshold := KEEP_SQ if _kept[d.slot] == d.generation else ENTER_SQ
		if dist > threshold or (_size == _most and dist >= _distance[worst]):
			continue
		var lens := inverse * (offset + Vector3(0.0, 0.75, 0.0))
		var depth := -lens.z
		if depth < near - EDGE or depth > far or absf(lens.x) > maxf(depth, 0.0) * slope_x + EDGE \
				or absf(lens.y) > maxf(depth, 0.0) * slope_y + EDGE:
			continue
		var index := _size if _size < _most else worst
		_selected[index] = d
		_generation[index] = d.generation
		_distance[index] = dist
		if _size < _most:
			_size += 1
			if dist > _distance[worst]:
				worst = index
		else:
			worst = 0
			for k in range(1, _most):
				if _distance[k] > _distance[worst]:
					worst = k
