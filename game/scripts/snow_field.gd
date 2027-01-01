class_name SnowField
extends RefCounted
## Deterministic snow mass on a cell-centred X/Z grid. The blade and the banks share one ledger.
## A cell's worth is the snow over one fresh cell at the chosen grid resolution.

const CAPACITY_AREA := 180.0  # 60 m of fresh snow with a 3 m blade
const EPS := 0.00001
const OUTSIDE := -1.0
const FRESH := 1

var load: float = 0.0
var dumped: float = 0.0
var dirty: bool = true
var fresh_cut: int = 0  ## Scored cells first cut by the last push.

## Read by SnowSurface. A one-cell gutter makes all of the field's outside faces addressable.
var grid_origin: Vector2
var grid_size: Vector2i
var cell_size: float
var changed_count: int = 0

var _snow: PackedFloat64Array
var _changes: PackedInt32Array
var _queued: PackedByteArray
var _spill_cells := PackedInt32Array()
var _unplowed: PackedByteArray
var _fresh_snow: PackedFloat64Array
var _fresh_mask: PackedByteArray
var _patches: Array[Vector2] = []
var _patches_valid := false
var _initial: int = 0
var _remaining: int = 0
var _capacity: float
var _carry: float = 0.0
var _dump_zone: PackedVector2Array
var _dump_bounds: Rect2
var _last_left: Vector2
var _last_right: Vector2
var _blade_down: bool = false


## Rasterize the work area once. The clearance leaves bare shoulders for the blade and its banks.
static func make(area: PackedVector2Array, holes: Array = [], cell := 0.5, clearance := 0.0) -> SnowField:
	var field := SnowField.new()
	field.cell_size = cell
	if cell <= 0.0 or not is_finite(cell) or area.size() < 3:
		push_warning("SnowField: expected a polygon and a positive finite cell size")
		return field
	var bounds := Rect2(area[0], Vector2.ZERO)
	for p: Vector2 in area:
		bounds = bounds.expand(p)
	var lo := Vector2i((bounds.position / cell).floor()) - Vector2i.ONE
	var hi := Vector2i((bounds.end / cell).ceil()) + Vector2i.ONE
	field.grid_origin = Vector2(lo) * cell
	field.grid_size = hi - lo
	field._capacity = CAPACITY_AREA / (cell * cell)
	var count := field.grid_size.x * field.grid_size.y
	field._snow.resize(count)
	field._snow.fill(OUTSIDE)
	field._changes.resize(count)
	field._queued.resize(count)
	field._spill_cells.resize(6)
	field._unplowed.resize(count)
	var inner: Array = Geometry2D.offset_polygon(area, -clearance) if clearance > 0.0 else [area]
	var setbacks: Array[PackedVector2Array] = []
	var footprints: Array[PackedVector2Array] = []
	for hole: PackedVector2Array in holes:
		if hole.size() < 3:
			continue
		footprints.append(hole)
		if clearance > 0.0:
			setbacks.append_array(Geometry2D.offset_polygon(hole, clearance, Geometry2D.JOIN_ROUND))
	for i in count:
		var point := field.cell_center(i)
		if not Geometry2D.is_point_in_polygon(point, area) or _in_polygons(point, footprints):
			continue
		field._snow[i] = 0.0
		if _in_polygons(point, inner) and not _in_polygons(point, setbacks):
			field._snow[i] = 1.0
			field._unplowed[i] = FRESH
			field._initial += 1
	field._remaining = field._initial
	field._fresh_snow = field._snow.duplicate()
	field._fresh_mask = field._unplowed.duplicate()
	return field


## AGAIN copies the rasterized starting cells without rebuilding the area, holes or dump.
func reset() -> void:
	acknowledge_changes()
	_snow = _fresh_snow.duplicate()
	_unplowed = _fresh_mask.duplicate()
	_remaining = _initial
	_patches_valid = false
	_carry = 0.0
	load = 0.0
	dumped = 0.0
	fresh_cut = 0
	dirty = true
	lift()


static func _in_polygons(point: Vector2, polygons: Array) -> bool:
	for polygon: PackedVector2Array in polygons:
		if Geometry2D.is_point_in_polygon(point, polygon):
			return true
	return false


## The heap empties as soon as the blade reaches this polygon.
func set_dump(zone: PackedVector2Array) -> void:
	_dump_zone = zone
	if zone.size() >= 3:
		_dump_bounds = Rect2(zone[0], Vector2.ZERO)
		for p: Vector2 in zone:
			_dump_bounds = _dump_bounds.expand(p)


## Clear each cell centre reached by the blade linearly moving between its two poses.
func push(left: Vector2, right: Vector2) -> void:
	fresh_cut = 0
	if grid_size == Vector2i.ZERO:
		return
	var cut := 0.0
	var last_cut := -1
	var at_dump := _segment_in_dump(left, right)
	if _blade_down and (left != _last_left or right != _last_right):
		var start := _last_right - _last_left
		var travel := left - _last_left
		var turn := (right - left) - start
		var lo := Vector2i(((left.min(right).min(_last_left).min(_last_right) - grid_origin) / cell_size).floor())
		var hi := Vector2i(((left.max(right).max(_last_left).max(_last_right) - grid_origin) / cell_size).floor())
		lo = lo.max(Vector2i.ONE)
		hi = hi.min(grid_size - Vector2i(2, 2))
		if not at_dump and _dump_zone.size() >= 3:
			at_dump = _sweep_in_dump(left, right, start, travel, turn)
		for z in range(lo.y, hi.y + 1):
			for x in range(lo.x, hi.x + 1):
				var i := z * grid_size.x + x
				var amount := _snow[i]
				if amount > 0.0 and _swept(cell_center(i) - _last_left, start, travel, turn):
					cut += amount
					last_cut = i
					fresh_cut += _unplowed[i]
					_unplowed[i] = 0
					_write(i, 0.0)
	_remaining -= fresh_cut
	if fresh_cut > 0:
		_patches_valid = false
	_carry += cut
	if at_dump:
		dumped += _carry
		_carry = 0.0
	elif _carry > _capacity:
		_spill(left, right, _carry - _capacity, last_cut)
		_carry = _capacity
	load = _carry / _capacity if _capacity > 0.0 else 0.0
	_last_left = left
	_last_right = right
	_blade_down = true


## Break the sweep across reversing, blade-up travel or a teleport. Keep the heap on the blade.
func lift() -> void:
	_blade_down = false


## A cell earns coverage once, even if a side bank later spills onto it.
func cleared_share() -> float:
	return float(_initial - _remaining) / float(_initial) if _initial > 0 else 0.0


func needs_cut(p: Vector2) -> bool:
	if not p.is_finite():
		return false
	var i := _index_at(p)
	return i >= 0 and _unplowed[i] == FRESH


## Snow mass at a point, in fresh cells' worth. The field's holes and exterior read as clear.
func snow_at(p: Vector2) -> float:
	var i := _index_at(p)
	return maxf(_snow[i], 0.0) if i >= 0 else 0.0


## Largest four-connected unplowed patches first. Side banks do not get a marker.
func leftovers(max_n := 12) -> Array:
	if max_n <= 0 or _remaining == 0:
		return []
	_update_patches()
	return _patches.slice(0, max_n)


func top_patch() -> Vector2:
	_update_patches()
	return _patches[0] if not _patches.is_empty() else Vector2.INF


func _update_patches() -> void:
	if _patches_valid:
		return
	_patches_valid = true
	_patches.clear()
	if _remaining == 0:
		return
	var seen := PackedByteArray()
	var queue := PackedInt32Array()
	seen.resize(_snow.size())
	queue.resize(_snow.size())
	var patches: Array[Vector3i] = []
	var stride := grid_size.x
	for i in _snow.size():
		if seen[i] != 0 or _unplowed[i] == 0:
			continue
		queue[0] = i
		seen[i] = 1
		var tail := 1
		var head := 0
		var sum := Vector2.ZERO
		while head < tail:
			var j := queue[head]
			sum += cell_center(j) - grid_origin
			head += 1
			for offset in 4:
				var neighbour := j + _neighbour_offset(offset, stride)
				if seen[neighbour] == 0 and _unplowed[neighbour] != 0:
					queue[tail] = neighbour
					seen[neighbour] = 1
					tail += 1
		var centre := grid_origin + sum / float(tail)
		var representative := i
		var best := INF
		for j in range(tail):
			var candidate := queue[j]
			var distance := centre.distance_squared_to(cell_center(candidate))
			if distance < best or (distance == best and candidate < representative):
				best = distance
				representative = candidate
		patches.append(Vector3i(tail, i, representative))
	patches.sort_custom(_larger_patch_first)
	for patch: Vector3i in patches:
		_patches.append(cell_center(patch.z))


## The renderer reads OUTSIDE for inactive cells, including the padded gutter.
func cell_amount(i: int) -> float:
	return _snow[i]


func cell_center(i: int) -> Vector2:
	return grid_origin + (Vector2(i % grid_size.x, i / grid_size.x) + Vector2(0.5, 0.5)) * cell_size


## Each changed cell is queued once between surface uploads.
func changed_cell(slot: int) -> int:
	return _changes[slot]


func acknowledge_changes() -> void:
	for slot in changed_count:
		_queued[_changes[slot]] = 0
	changed_count = 0
	dirty = false


func _index_at(p: Vector2) -> int:
	if grid_size == Vector2i.ZERO:
		return -1
	var xy := Vector2i(((p - grid_origin) / cell_size).floor())
	if xy.x < 0 or xy.y < 0 or xy.x >= grid_size.x or xy.y >= grid_size.y:
		return -1
	return xy.y * grid_size.x + xy.x


func _write(i: int, amount: float) -> void:
	_snow[i] = amount
	if _queued[i] == 0:
		_queued[i] = 1
		_changes[changed_count] = i
		changed_count += 1
	dirty = true


## Split overflow over a short strip at each tip. If the work boundary clips both strips,
## leave the excess on the last cell cut, so even at the boundary snow mass is conserved.
func _spill(left: Vector2, right: Vector2, overflow: float, last_cut: int) -> void:
	var axis := (right - left).normalized()
	var forward := Vector2(axis.y, -axis.x)
	var start := _last_right - _last_left
	var travel := left - _last_left
	var turn := (right - left) - start
	var count := 0
	for side in 2:
		var tip := left if side == 0 else right
		var outward := -axis if side == 0 else axis
		for row in range(-1, 2):
			for step in 2:
				var distance := 0.85 + 0.8 * float(step)
				var p := tip + (outward * distance + forward * float(row)) * cell_size
				var i := _index_at(p)
				if i < 0 or _snow[i] == OUTSIDE or _swept(cell_center(i) - _last_left, start, travel, turn):
					continue
				var duplicate := false
				for slot in count:
					if _spill_cells[slot] == i:
						duplicate = true
						break
				if not duplicate:
					_spill_cells[count] = i
					count += 1
					break
	if count == 0:
		_write(last_cut, overflow)
		return
	var share := overflow / float(count)
	for slot in count:
		var i := _spill_cells[slot]
		_write(i, _snow[i] + share)


func _segment_in_dump(left: Vector2, right: Vector2) -> bool:
	if _dump_zone.size() < 3 or not _bounds_overlap(left.min(right), left.max(right), _dump_bounds):
		return false
	if Geometry2D.is_point_in_polygon(left, _dump_zone) or Geometry2D.is_point_in_polygon(right, _dump_zone):
		return true
	for i in _dump_zone.size():
		if Geometry2D.segment_intersects_segment(left, right, _dump_zone[i], _dump_zone[(i + 1) % _dump_zone.size()]) != null:
			return true
	return false


func _sweep_in_dump(left: Vector2, right: Vector2, start: Vector2, travel: Vector2, turn: Vector2) -> bool:
	var lo := left.min(right).min(_last_left).min(_last_right)
	var hi := left.max(right).max(_last_left).max(_last_right)
	if not _bounds_overlap(lo, hi, _dump_bounds):
		return false
	if _segment_in_dump(_last_left, _last_right) or _segment_in_dump(_last_left, left) or _segment_in_dump(_last_right, right):
		return true
	for p: Vector2 in _dump_zone:
		if _swept(p - _last_left, start, travel, turn):
			return true
	return false


static func _bounds_overlap(lo: Vector2, hi: Vector2, rect: Rect2) -> bool:
	return lo.x <= rect.end.x and lo.y <= rect.end.y and hi.x >= rect.position.x and hi.y >= rect.position.y


## At a hit, p - travel*t is parallel to span + turn*t. Solve that cross product
## for t, then check the point is between the tips. The quadratic also handles a
## turn that folds the sweep, where filling a quad between the four tips overcuts.
static func _swept(p: Vector2, span: Vector2, travel: Vector2, turn: Vector2) -> bool:
	var a := -travel.cross(turn)
	var b := p.cross(turn) - travel.cross(span)
	var c := p.cross(span)
	if absf(a) <= EPS:
		if absf(b) > EPS:
			return _on_blade(-c / b, p, span, travel, turn)
		if absf(c) > EPS:
			return false
		# The point is on the infinite blade throughout. The endpoint trajectories
		# or an end pose tell whether it is ever between the tips.
		return _on_segment(p, span) or _on_segment(p - travel, span + turn) \
			or _on_segment(p, travel) or _on_segment(p - span, travel + turn)
	var discriminant := b * b - 4.0 * a * c
	if discriminant < 0.0:
		return false
	var root := sqrt(discriminant)
	var q := -0.5 * (b + (root if b >= 0.0 else -root))
	if q == 0.0:
		return _on_blade(-b / (2.0 * a), p, span, travel, turn)
	return _on_blade(q / a, p, span, travel, turn) or _on_blade(c / q, p, span, travel, turn)


static func _on_blade(t: float, p: Vector2, span: Vector2, travel: Vector2, turn: Vector2) -> bool:
	return t >= -EPS and t <= 1.0 + EPS and _on_segment(p - travel * t, span + turn * t)


static func _on_segment(p: Vector2, span: Vector2) -> bool:
	var length := span.length()
	if length <= EPS:
		return p.length_squared() <= EPS * EPS
	var along := p.dot(span) / length
	return absf(p.cross(span)) / length <= EPS and along >= -EPS and along <= length + EPS


static func _neighbour_offset(i: int, stride: int) -> int:
	match i:
		0: return -1
		1: return 1
		2: return -stride
		_: return stride


static func _larger_patch_first(a: Vector3i, b: Vector3i) -> bool:
	return a.x > b.x if a.x != b.x else a.y < b.y
