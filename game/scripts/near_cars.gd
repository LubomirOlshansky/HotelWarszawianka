extends RefCounted
## Three cabin batches share the street bodies. Traffic keeps twelve places of its own,
## and SoftThings can lend the batches fourteen more cars from the kerb.

const Models := preload("res://scripts/models.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const SoftThings := preload("res://scripts/soft_things.gd")
const FleetLooks := preload("res://scripts/fleet_looks.gd")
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
const PARKED_LIMIT := 14
const CAPACITY := LIMIT + PARKED_LIMIT
const PARKED_ENTER_SQ := 34.0 * 34.0
const PARKED_KEEP_SQ := 40.0 * 40.0
const PARKED_MOVE_SQ := 2.0 * 2.0
const PARKED_TURN_TRACE := 1.0 + 2.0 * cos(deg_to_rad(10.0))
const PARKED_EDGE := 1.5
## A bounded sort buffer for crowded streets, kept across picks. Each key holds a
## squared distance followed by a tile and slot, with room for 2²⁰ of each.
const PARKED_SORT_ROWS := 256
const PARKED_INDEX_BITS := 20
const PARKED_INDEX_MASK := (1 << PARKED_INDEX_BITS) - 1
const PARKED_DISTANCE_SHIFT := 2 * PARKED_INDEX_BITS
## Keep the distance at 40 m within the high signed bits of the key.
const PARKED_DISTANCE_SCALE := 1000.0
const PARKED_EMPTY := 0x7fffffffffffffff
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

## One loan of a parked row. Its place stays the same as its owner updates the pose.
class ParkedRow extends RefCounted:
	var tile: SoftThings.ParkedTile
	var slot := -1
	var cabin := 0
	var paint: Color
	var draw_at := -1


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
var _parking: SoftThings
var _parked: Array[ParkedRow] = []
var _parked_size := 0
var _parked_most := 0
var _parked_revision := -1
var _parked_camera: Transform3D
var _parked_lens := Vector4.ZERO
var _parked_slopes := Vector2.ZERO
var _candidates := PackedInt64Array()



## Load one cabin at a time on the title's loading budget.
func setup(owner: Node3D, far: MultiMeshInstance3D, box: AABB) -> void:
	_kept.resize(far.multimesh.instance_count)
	_selected.resize(LIMIT)
	_generation.resize(LIMIT)
	_distance.resize(LIMIT)
	_draw_at.resize(LIMIT)
	_parked.resize(PARKED_LIMIT)
	_candidates.resize(PARKED_SORT_ROWS)
	for i in PARKED_LIMIT:
		_parked[i] = ParkedRow.new()
	_stride = 20 if InstanceBuffers.widen else 16
	for cabin in CABINS:
		await LoadYield.tick("street cars cabin %d" % cabin)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		InstanceBuffers.prepare(mm)
		mm.mesh = family_mesh(cabin)
		mm.instance_count = CAPACITY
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
		buf.resize(CAPACITY * _stride)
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
func upload(most: int, drivers: Array, camera: Camera3D, far: PackedFloat32Array, parked_most := 0) -> void:
	if log_on:
		_count_log()
	if most <= 0 or off:
		_clear_parked()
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
	if _tick == 0:
		_most = mini(most, LIMIT)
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
		_draw_at[i] = bank * CAPACITY + index
		var dst := index * _stride
		var buf := _buffers[bank]
		for k in 12:
			buf[dst + k] = far[src + k]
			far[src + k] = 0.0
		for k in 4:
			buf[dst + _stride - 4 + k] = far[src + 12 + k]
	_write_parked(clampi(parked_most, 0, PARKED_LIMIT), camera)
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
	_fold_row(_draw_at[i])
	_size -= 1
	_selected[i] = _selected[_size]
	_generation[i] = _generation[_size]
	_draw_at[i] = _draw_at[_size]
	_selected[_size] = null


## Free either kind of row between uploads. Keeping the coordinates in our buffer
## avoids a driver readback when the vacancy is in the middle of the batch.
func _fold_row(at: int) -> void:
	if at < 0:
		return
	var bank := at / CAPACITY
	var mm := batches[bank]
	var index := at % CAPACITY
	var buf := _buffers[bank]
	if index == mm.visible_instance_count - 1:
		# Dropping a tile can empty a bank in any order. Skip holes already folded.
		while index > 0:
			var prev := (index - 1) * _stride
			if buf[prev] != 0.0 or buf[prev + 4] != 0.0 or buf[prev + 8] != 0.0:
				break
			index -= 1
		mm.visible_instance_count = index
		_nodes[bank].visible = index > 0
	else:
		for k in 12:
			buf[index * _stride + k] = 0.0
		RenderingServer.multimesh_set_buffer(_rids[bank], buf)


## Use the same owner that the streamer and the parked-car sweep already feed.
func bind_parking(parking: SoftThings) -> void:
	_clear_parked(true)
	if is_instance_valid(_parking):
		_parking.parked_tile_leaving.disconnect(_parked_tile_leaving)
		_parking.parked_slot_removed.disconnect(_parked_slot_removed)
	_parking = parking
	if parking != null:
		parking.parked_tile_leaving.connect(_parked_tile_leaving)
		parking.parked_slot_removed.connect(_parked_slot_removed)


func _clear_parked(fold := false) -> void:
	_parked_most = 0
	if _parked_size == 0:
		return
	while _parked_size > 0:
		_release_parked(_parked_size - 1, fold)
	if is_instance_valid(_parking):
		_parking.flush_parked_tiles()


## Unmask before forgetting the slot. A callback can also fold the old detail row
## immediately when a tow or a tile exit happens between frame submissions.
func _release_parked(i: int, fold: bool) -> void:
	var p := _parked[i]
	if fold:
		_fold_row(p.draw_at)
	if is_instance_valid(_parking):
		_parking.set_parked_detail(p.tile, p.slot, false)
	_parked_size -= 1
	_parked[i] = _parked[_parked_size]
	_parked[_parked_size] = p
	p.tile = null
	p.draw_at = -1


func _parked_tile_leaving(tile: SoftThings.ParkedTile) -> void:
	for i in range(_parked_size - 1, -1, -1):
		if _parked[i].tile == tile:
			_release_parked(i, true)


func _parked_slot_removed(tile: SoftThings.ParkedTile, slot: int) -> void:
	for i in _parked_size:
		var p := _parked[i]
		if p.tile == tile and p.slot == slot:
			_release_parked(i, true)
			return


## Keep selection on camera motion or a change in the tiles or lens. Just write the
## current poses into the tail of each traffic batch on ordinary frames.
func _write_parked(most: int, camera: Camera3D) -> void:
	if most == 0 or not is_instance_valid(_parking):
		if _parked_most > 0:
			_clear_parked()
		return
	var xf := camera.get_camera_transform()
	var b := xf.basis
	var last := _parked_camera.basis
	var viewport := camera.get_viewport().get_visible_rect().size
	var aspect := viewport.x / maxf(viewport.y, 1.0)
	var lens := Vector4(camera.fov if camera.keep_aspect == Camera3D.KEEP_HEIGHT else -camera.fov,
			aspect, camera.near, camera.far)
	if most != _parked_most or _parking.parked_revision != _parked_revision or lens != _parked_lens \
			or xf.origin.distance_squared_to(_parked_camera.origin) >= PARKED_MOVE_SQ \
			or b.x.dot(last.x) + b.y.dot(last.y) + b.z.dot(last.z) <= PARKED_TURN_TRACE:
		_parked_most = most
		_parked_revision = _parking.parked_revision
		_parked_camera = xf
		_parked_lens = lens
		_pick_parked(xf, lens)
	# A small camera move or a shove can take a loan out of the lens between picks.
	var check_view := xf != _parked_camera
	var inverse := b.transposed()
	var retired := false
	for i in range(_parked_size - 1, -1, -1):
		var p := _parked[i]
		var src := p.slot * MapBuilder.PARKED_ROW_SIZE
		var rows := p.tile.rows
		var world := p.tile.world
		if check_view or p.tile.moved:
			var pos := world * Vector3(rows[src + 3], rows[src + 7], rows[src + 11])
			var offset := pos - xf.origin
			var at := inverse * (offset + Vector3(0.0, 0.75, 0.0))
			var depth := -at.z
			if offset.length_squared() > PARKED_KEEP_SQ or depth < lens.z or depth > lens.w \
					or absf(at.x) > depth * _parked_slopes.x + PARKED_EDGE \
					or absf(at.y) > depth * _parked_slopes.y + PARKED_EDGE:
				_release_parked(i, false)
				retired = true
				continue
		var bank := p.cabin
		var index := _counts[bank]
		_counts[bank] = index + 1
		p.draw_at = bank * CAPACITY + index
		var dst := index * _stride
		var buf := _buffers[bank]
		if world == Transform3D.IDENTITY:
			for k in 12:
				buf[dst + k] = rows[src + k]
		else:
			MapBuilder.write_parked_pose(buf, dst, world * MapBuilder.parked_pose(rows, src))
		buf[dst + _stride - 4] = p.paint.r
		buf[dst + _stride - 3] = p.paint.g
		buf[dst + _stride - 2] = p.paint.b
		buf[dst + _stride - 1] = p.paint.a
	if retired:
		_parking.flush_parked_tiles()


## Find the closest eligible slots without making a list of all the cars near the lens.
func _pick_parked(xf: Transform3D, lens: Vector4) -> void:
	var inverse := xf.basis.transposed()
	var slope_y := tan(deg_to_rad(absf(lens.x)) * 0.5)
	if lens.x < 0.0:
		slope_y /= maxf(lens.y, 0.001)
	var slope_x := slope_y * lens.y
	_parked_slopes = Vector2(slope_x, slope_y)
	var count := 0
	var furthest := PARKED_KEEP_SQ
	var pruned := false
	var tiles := _parking.parked_tiles
	var candidates := _candidates
	candidates.fill(PARKED_EMPTY)
	for tile_id in tiles.size():
		var tile := tiles[tile_id]
		if not tile.ready or not tile.bounds.grow(40.0).has_point(xf.origin) \
				or not is_instance_valid(tile.node) or not tile.node.is_visible_in_tree() or not _parking.read_parked_rows(tile):
			continue
		var rows := tile.rows
		var world := tile.world
		var in_world := world == Transform3D.IDENTITY
		var visible := tile.mm.visible_instance_count
		if visible < 0:
			visible = tile.mm.instance_count
		var has_masks := not tile.masked.is_empty()
		for src in range(0, visible * MapBuilder.PARKED_ROW_SIZE, MapBuilder.PARKED_ROW_SIZE):
			if rows[src + 5] < 0.01:
				continue
			var pos := Vector3(rows[src + 3], rows[src + 7], rows[src + 11])
			var offset := (pos if in_world else world * pos) - xf.origin
			var dist := offset.length_squared()
			if dist > furthest:
				continue
			var slot := src / MapBuilder.PARKED_ROW_SIZE
			if dist > PARKED_ENTER_SQ and (not has_masks or tile.masked[slot] == 0):
				continue
			var at := inverse * (offset + Vector3(0.0, 0.75, 0.0))
			var depth := -at.z
			if depth < lens.z or depth > lens.w or absf(at.x) > depth * slope_x + PARKED_EDGE \
					or absf(at.y) > depth * slope_y + PARKED_EDGE:
				continue
			var rank := floori(dist * PARKED_DISTANCE_SCALE) << PARKED_DISTANCE_SHIFT
			candidates[count] = rank | (tile_id << PARKED_INDEX_BITS) | slot
			count += 1
			if count == PARKED_SORT_ROWS:
				candidates.sort()
				count = _parked_most
				furthest = float((candidates[count - 1] >> PARKED_DISTANCE_SHIFT) + 1) / PARKED_DISTANCE_SCALE
				pruned = true
	if pruned:
		for i in range(count, PARKED_SORT_ROWS):
			candidates[i] = PARKED_EMPTY
	candidates.sort()
	count = mini(count, _parked_most)
	for i in range(_parked_size - 1, -1, -1):
		var p := _parked[i]
		var keep := false
		for j in count:
			var candidate := candidates[j]
			if p.slot == (candidate & PARKED_INDEX_MASK) \
					and p.tile == tiles[(candidate >> PARKED_INDEX_BITS) & PARKED_INDEX_MASK]:
				keep = true
				break
		if not keep:
			_release_parked(i, false)
	for i in count:
		var candidate := candidates[i]
		var tile := tiles[(candidate >> PARKED_INDEX_BITS) & PARKED_INDEX_MASK]
		var slot := candidate & PARKED_INDEX_MASK
		if not tile.masked.is_empty() and tile.masked[slot] != 0:
			continue
		var p := _parked[_parked_size]
		_parked_size += 1
		p.tile = tile
		p.slot = slot
		var src := slot * MapBuilder.PARKED_ROW_SIZE
		var base := tile.base
		# The bay, rather than the shove, determines which cabin and finish it wears.
		var bay := tile.world * Vector3(base[src + 3], base[src + 7], base[src + 11])
		p.cabin = posmod(roundi(bay.x * 100.0) * 73856093 ^ roundi(bay.z * 100.0) * 19349663, CABINS)
		var preset := clampi(roundi((1.0 - base[src + 15]) * 255.0), 0, 15)
		var swatch := Color(base[src + 12], base[src + 13], base[src + 14], -1.0 - float(preset >> 2))
		p.paint = FleetLooks.pack(swatch, p.cabin, preset & 3)
		_parking.set_parked_detail(tile, slot, true)
	_parking.flush_parked_tiles()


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
