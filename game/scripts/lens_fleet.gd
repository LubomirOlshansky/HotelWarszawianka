extends RefCounted
## The street bodies of taxis, vans, buses, services and two-wheelers, for the nearest few of each kind through the street
## lens; the rest keep the plain ones. Every one of a kind wore them at first, at any distance: 1,300 to 1,600 vertices more
## each, +0.4 ms on the Galaxy A56 (2 January 2027). The cars, which share three batches with the parked ones, have near_cars.gd.
## A maker is one script per kind with `static func shapes(night: bool) -> Array[Models.Shape]`, in the order
## of Models.TRAFFIC[kind] (police: Models.police_mesh, two-wheelers: BikeRiders.shapes).

const Models := preload("res://scripts/models.gd")
const NearCars := preload("res://scripts/near_cars.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
## Traffic.Kind to its maker. Loaded when first drawn, so the launch doesn't carry their scripts.
const MAKERS := {
	1: "res://scripts/street_taxis.gd",
	2: "res://scripts/street_vans.gd",
	3: "res://scripts/street_buses.gd",
	4: "res://scripts/street_services.gd",
	5: "res://scripts/street_bikes.gd",
}
const BUS := 3
## Triangles of a whole family after padding.
const MOST := {1: 1400, 2: 1500, 3: 2600, 4: 1700, 5: 900}

static var _made := {}


static func has(kind: int) -> bool:
	return MAKERS.has(kind) and ResourceLoader.exists(MAKERS[kind])


static func shapes(kind: int, night := false) -> Array[Models.Shape]:
	return load(MAKERS[kind]).shapes(night)


## The family of a kind, made once; null for a kind without a maker. Only the bus has another sign at night.
static func mesh(kind: int, night := false) -> ArrayMesh:
	if not has(kind):
		return null
	var key := kind * 2 + int(night and kind == BUS)
	if not _made.has(key):
		_made[key] = Models.family(NearCars.align(shapes(kind, night)))
	return _made[key]


## The most of one kind with a street body; a level says how many (tiers.gd `lens_fleet`).
const LIMIT := 4
const ENTER_SQ := 45.0 * 45.0
const KEEP_SQ := 52.0 * 52.0
const PICK_EVERY := 6
## Half a long bus past the edge of the picture still counts as in it.
const EDGE := 7.0

## By kind: the batch, its node, its rows, and the drivers that have a body in it with the generation they had when picked.
var batches: Dictionary[int, MultiMesh] = {}
var _nodes: Dictionary[int, MultiMeshInstance3D] = {}
## Traffic's own node of the kind. Hidden by its layers, a film draws the kind itself (film_riders.gd).
var _far: Dictionary[int, MultiMeshInstance3D] = {}
var _rows: Dictionary[int, PackedFloat32Array] = {}
var _picked: Dictionary[int, Array] = {}
var _stride := 16
var _tick := 0
var _on := false


## The batch of one kind beside traffic's own `far` one. An empty batch still costs a draw in every pass, so its node hides.
func add(owner: Node3D, kind: int, far: MultiMeshInstance3D, box: AABB) -> void:
	var body := mesh(kind)
	if body == null:
		return
	_stride = 20 if InstanceBuffers.widen else 16
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	InstanceBuffers.prepare(mm)
	mm.mesh = body
	mm.instance_count = LIMIT
	mm.visible_instance_count = 0
	mm.custom_aabb = box
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.material_override = Models.material()
	node.cast_shadow = far.cast_shadow
	node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	node.visible = false
	for group in far.get_groups():
		node.add_to_group(group, true)
	owner.add_child(node)
	var rows := PackedFloat32Array()
	rows.resize(LIMIT * _stride)
	# Compatibility also reads the per-instance colour, kept white across every upload.
	if _stride == 20:
		rows.fill(1.0)
	batches[kind] = mm
	_nodes[kind] = node
	_far[kind] = far
	_rows[kind] = rows
	_picked[kind] = []


## Move the picked drivers' final rows from traffic's buffers `far` (by kind) into the street batches. Their headlight pools
## have been sent from the same rows before.
func upload(most: int, drivers: Array, camera: Camera3D, far: Array[PackedFloat32Array]) -> void:
	if most <= 0:
		if _on:
			_on = false
			_tick = 0
			for kind in batches:
				_picked[kind].clear()
				_show(kind, 0)
		return
	_on = true
	if _tick == 0:
		_pick(mini(most, LIMIT), drivers, camera)
	_tick = (_tick + 1) % PICK_EVERY
	for kind in batches:
		var picked := _picked[kind]
		if picked.is_empty() or _far[kind].layers == 0:
			_show(kind, 0)
			continue
		var rows := _rows[kind]
		var from := far[kind]
		var n := 0
		for pick: Array in picked:
			var d: NearCars.Row = pick[0]
			if not d.active or d.generation != pick[1] or d.row < 0:
				continue
			var src := d.row * 16
			var dst := n * _stride
			for k in 12:
				rows[dst + k] = from[src + k]
				from[src + k] = 0.0
			for k in 4:
				rows[dst + _stride - 4 + k] = from[src + 12 + k]
			n += 1
		_show(kind, n)
		if n > 0:
			RenderingServer.multimesh_set_buffer(batches[kind].get_rid(), rows)


func _show(kind: int, n: int) -> void:
	var mm := batches[kind]
	if mm.visible_instance_count != n:
		mm.visible_instance_count = n
		_nodes[kind].visible = n > 0


## A driver freed between two frames leaves its street body at once.
func drop(d: NearCars.Row) -> void:
	var picked: Array = _picked.get(d.kind, [])
	for i in picked.size():
		if picked[i][0] == d:
			picked.remove_at(i)
			_show(d.kind, 0)  # (the others of its kind come back with the frame's upload)
			_tick = 0
			return


## The bus's sign by day or by night.
func set_night(night: bool) -> void:
	if batches.has(BUS):
		batches[BUS].mesh = mesh(BUS, night)


func _pick(most: int, drivers: Array, camera: Camera3D) -> void:
	var xf := camera.get_camera_transform()
	var inverse := xf.basis.transposed()
	var size := camera.get_viewport().get_visible_rect().size
	var tangent := tan(deg_to_rad(camera.fov) * 0.5)
	var aspect := size.x / maxf(size.y, 1.0)
	var slope_x := tangent * aspect if camera.keep_aspect == Camera3D.KEEP_HEIGHT else tangent
	var was := _picked.duplicate()
	for kind in batches:
		_picked[kind] = []
	for d: NearCars.Row in drivers:
		if d.row < 0 or not d.active or not batches.has(d.kind):
			continue
		var offset := d.pos + d.hit_shift - xf.origin
		var far := offset.length_squared()
		if far > KEEP_SQ:
			continue
		if far > ENTER_SQ and not _has(was[d.kind], d):
			continue
		var at := inverse * offset
		if -at.z < -EDGE or absf(at.x) > maxf(-at.z, 0.0) * slope_x + EDGE:
			continue
		var picked := _picked[d.kind]
		var i := picked.size()
		while i > 0 and float(picked[i - 1][2]) > far:
			i -= 1
		if i < most:
			picked.insert(i, [d, d.generation, far])
			if picked.size() > most:
				picked.pop_back()


static func _has(picked: Array, d: NearCars.Row) -> bool:
	for pick: Array in picked:
		if pick[0] == d and pick[1] == d.generation:
			return true
	return false
