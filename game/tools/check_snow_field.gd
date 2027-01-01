extends SceneTree
## Exercises the snow ledger and the surface's mesh, update and pose contracts without a city.

const Fakes := preload("res://tools/fakes.gd")
const CELL := 0.5
const CAPACITY := SnowField.CAPACITY_AREA / (CELL * CELL)
const FULL_AT := SnowField.CAPACITY_AREA / 2.0  # the spill fixture's 2 m blade
const DUMP_AT := FULL_AT + 6.0

var _failures: int = 0


class SlopingMap extends Fakes.FlatMap:
	var samples := 0

	func ground_height(x: float, z: float) -> float:
		samples += 1
		return 0.03 * x - 0.02 * z


func _initialize() -> void:
	_straight_sweep()
	_clearance()
	_folded_sweep()
	_patch_centres()
	_spill_and_dump()
	_surface()
	if _failures == 0:
		print("check_snow_field: OK")
	quit(0 if _failures == 0 else 1)


func _clearance() -> void:
	var field := SnowField.make(_rect(0.0, 0.0, 12.0, 12.0), [_rect(5.0, 5.0, 7.0, 7.0)], CELL, 1.5)
	_expect(not field.needs_cut(Vector2(0.75, 9.25)) and not field.needs_cut(Vector2(4.25, 6.25)),
		"the border and shoulder around an obstacle are excluded from the score")
	_expect(field.needs_cut(Vector2(1.75, 9.25)) and field.needs_cut(Vector2(3.25, 6.25)),
		"snow beyond the clearance still counts")
	_pass(field, 1.5, 10.5, 1.5, 10.5)
	_expect(field.cleared_share() == 1.0 and field.leftovers().is_empty(), "the inset cut can earn all available coverage")


func _straight_sweep() -> void:
	var field := SnowField.make(_rect(-4.0, -4.0, 4.0, 4.0), [_rect(-0.5, -1.5, 0.5, -0.5)])
	field.acknowledge_changes()
	field.push(Vector2(-1.0, -3.0), Vector2(1.0, -3.0))
	_expect(field.load == 0.0 and not field.dirty, "first blade pose changed the field")
	field.push(Vector2(-1.0, 1.0), Vector2(1.0, 1.0))
	var cleared := 0
	for z in range(-8, 8):
		for x in range(-8, 8):
			var p := (Vector2(x, z) + Vector2(0.5, 0.5)) * CELL
			var hole := absf(p.x) < 0.5 and p.y > -1.5 and p.y < -0.5
			var swept := absf(p.x) < 1.0 and p.y > -3.0 and p.y < 1.0
			_expect(field.snow_at(p) == (0.0 if hole or swept else 1.0), "straight sweep at %s" % p)
			cleared += int(swept and not hole)
	_expect(field.snow_at(Vector2(6.0, 0.0)) == 0.0, "snow outside the mask")
	_near(field.cleared_share(), float(cleared) / 252.0, "holes excluded from cleared share")
	_near(field.load * CAPACITY, float(cleared), "whole straight cut went onto the blade")
	_expect(field.dirty and field.changed_count == cleared, "changed cells queued once")
	field.acknowledge_changes()
	field.lift()
	field.push(Vector2(-1.0, 3.0), Vector2(1.0, 3.0))
	_expect(not field.dirty and field.snow_at(Vector2(0.25, 2.25)) == 1.0, "lift bridged a jump")
	_near(field.load * CAPACITY, float(cleared), "lifting kept the heap")


func _folded_sweep() -> void:
	var field := SnowField.make(_rect(-3.0, -1.0, 3.0, 5.0))
	field.push(Vector2(-2.0, 0.0), Vector2(2.0, 0.0))
	field.push(Vector2(2.0, 4.0), Vector2(-2.0, 4.0))
	for z in range(-2, 10):
		for x in range(-6, 6):
			var p := (Vector2(x, z) + Vector2(0.5, 0.5)) * CELL
			var swept := p.y > 0.0 and p.y < 4.0 and absf(p.x) <= absf(p.y - 2.0)
			_expect(field.snow_at(p) == (0.0 if swept else 1.0), "folded sweep at %s" % p)
	field = SnowField.make(_rect(-3.0, -1.0, 3.0, 1.0))
	field.push(Vector2(-2.0, 0.25), Vector2(-1.0, 0.25))
	field.push(Vector2(1.0, 0.25), Vector2(2.0, 0.25))
	_expect(field.snow_at(Vector2(0.25, 0.25)) == 0.0, "blade sliding along its own axis missed its track")
	_expect(field.snow_at(Vector2(0.25, -0.25)) == 1.0, "collinear sweep cleared an adjacent row")


func _patch_centres() -> void:
	var field := SnowField.make(_rect(0.0, 0.0, 10.0, 3.0),
		[_rect(2.0, 0.0, 3.0, 3.0), _rect(5.0, 1.0, 8.0, 2.0)])
	var points := field.leftovers()
	_expect(points.size() == 2, "four-connected leftovers should make two patches")
	_expect(field.top_patch() == points[0] and field._patches_valid, "the arrow shares the cached patch search")
	field.push(Vector2(0.0, 9.0), Vector2(3.0, 9.0))
	field.push(Vector2(0.0, 8.0), Vector2(3.0, 8.0))
	_expect(field._patches_valid and field.leftovers() == points, "passing outside snow keeps the patch cache")
	_pass(field, 3.0, 10.0, 0.0, 3.0)
	_expect(not field._patches_valid and field.top_patch() == points[1], "a fresh cut invalidates the cached patches")
	field.reset()
	_expect(field.leftovers() == points and field.cleared_share() == 0.0, "reset restores the original scored mask")
	if points.size() == 2:
		var first: Vector2 = points[0]
		var second: Vector2 = points[1]
		_expect(first.x > 3.0 and second.x < 2.0, "patches are ordered by area")
		_expect(field.snow_at(first) > 0.0 and field.snow_at(second) > 0.0, "patch marker landed in a hole")
		_expect(field.leftovers(1) == [first] and field.leftovers(0).is_empty(), "leftover count limit")
	var small := SnowField.make(_rect(0.0, 0.0, 2.0, 2.0))
	small.push(Vector2(-1.0, -1.0), Vector2(3.0, -1.0))
	small.push(Vector2(-1.0, 3.0), Vector2(3.0, 3.0))
	_expect(small.cleared_share() == 1.0 and small.leftovers().is_empty(), "last cut reaches exactly 100 percent")


func _spill_and_dump() -> void:
	var field := _spilling_run(true)
	var again := _spilling_run(true)
	_expect(field.load == again.load and field.dumped == again.dumped
		and field.cleared_share() == again.cleared_share() and field.leftovers() == again.leftovers(),
		"repeated sweep has different totals or patch order")
	for i in field.grid_size.x * field.grid_size.y:
		_expect(field.cell_amount(i) == again.cell_amount(i), "repeated sweep changed cell %d" % i)

	var fresh := _spilling_run(false)
	_expect(fresh.snow_at(Vector2(-1.25, FULL_AT + 0.25)) > 1.0 and fresh.snow_at(Vector2(1.25, FULL_AT + 0.75)) > 1.0,
		"overflow did not build banks on both sides")
	var before_dump := fresh.dumped
	fresh.lift()
	fresh.push(Vector2(-1.0, DUMP_AT - 1.0), Vector2(1.0, DUMP_AT - 1.0))
	fresh.push(Vector2(-1.0, DUMP_AT + 1.0), Vector2(1.0, DUMP_AT + 1.0))
	_expect(fresh.load == 0.0, "sweep across a thin dump did not empty the blade")
	_near(fresh.dumped - before_dump, CAPACITY, "all of the full blade went to the dump")
	fresh.push(Vector2(-1.0, DUMP_AT + 1.0), Vector2(1.0, DUMP_AT + 1.0))
	_near(fresh.dumped - before_dump, CAPACITY, "an empty blade dumped twice")

	var narrow := SnowField.make(_rect(-1.0, 0.0, 1.0, FULL_AT + 2.0))
	var initial := _mass(narrow)
	_pass(narrow, -1.0, 1.0, 0.0, FULL_AT + 2.0)
	_near(narrow.load, 1.0, "narrow field filled the blade before the boundary")
	_near(_mass(narrow) + narrow.load * CAPACITY, initial, "overflow has nowhere beside a narrow field")


func _spilling_run(clear_shoulders: bool) -> SnowField:
	var field := SnowField.make(_rect(-3.0, 0.0, 3.0, FULL_AT + 3.0))
	var initial := _mass(field)
	field.set_dump(_rect(-0.25, DUMP_AT - 0.25, 0.25, DUMP_AT + 0.25))
	if clear_shoulders:
		_pass(field, -3.0, -1.0, FULL_AT - 2.0, FULL_AT + 3.0)
		_pass(field, 1.0, 3.0, FULL_AT - 2.0, FULL_AT + 3.0)
		var carried := field.load * CAPACITY
		field.lift()
		field.push(Vector2(-1.0, DUMP_AT), Vector2(1.0, DUMP_AT))
		_near(field.dumped, carried, "blade straddling a dump with both tips outside")
		_expect(field.load == 0.0, "a lifted blade carried into the dump stayed full")
	_pass(field, -1.0, 1.0, 0.0, FULL_AT)
	_near(field.load, 1.0, "blade reaches capacity")
	var before := field.cleared_share()
	field.push(Vector2(-1.0, FULL_AT + 0.5), Vector2(1.0, FULL_AT + 0.5))
	_expect(field.snow_at(Vector2(0.25, FULL_AT + 0.25)) == 0.0, "full blade covered the cut it just made")
	_near(field.load, 1.0, "spill keeps load within capacity")
	_near(_mass(field) + field.load * CAPACITY + field.dumped, initial, "spill and dump conserve mass")
	_near((field.cleared_share() - before) * initial, 4.0, "the full blade still earns coverage for all fresh cells cut")
	if clear_shoulders:
		var bank := Vector2(-1.25, FULL_AT + 0.25)
		_expect(field.snow_at(bank) > 0.0 and not field.needs_cut(bank), "a bank on cleared snow is never scored again")
	return field


func _surface() -> void:
	var field := SnowField.make(_rect(0.0, 0.0, 130.0, 40.0))
	var map := SlopingMap.new()
	var surface := SnowSurface.new()
	root.add_child(map)
	map.add_child(surface)
	surface.setup(field, map.ground_height)
	_expect(surface.get_child_count() == 3, "surface exceeded three draw batches")
	var cover: MultiMeshInstance3D = surface.get_node("SnowCover")
	var heap: MeshInstance3D = surface.get_node("BladeHeap")
	var marks: MultiMeshInstance3D = surface.get_node("SnowPatches")
	var depth: Shader = (cover.material_override as ShaderMaterial).shader
	_expect(depth.code.contains("view.z += ground_bias * (1.0 - lens)")
		and depth.code.contains("POSITION = PROJECTION_MATRIX * view")
		and depth.code.contains("uniform float ground_bias = 0.32")
		and (marks.material_override as ShaderMaterial).shader == depth,
		"the cover and marker use the same orthographic depth ordering above the road's 0.30 bias")
	var samples := map.samples
	var batch := cover.multimesh
	_expect(cover.multimesh.mesh.get_surface_count() == 1 and heap.mesh.get_surface_count() == 1
		and marks.multimesh.mesh.get_surface_count() == 1, "each draw batch needs one surface")
	_expect(cover.multimesh.visible_instance_count == 21480, "fresh 130 x 40 m field draws only tops and its outer faces")
	_expect(not heap.visible and not field.dirty, "setup hides the empty heap and uploads the field")
	var left := Vector2(6.0, 7.0)
	var right := Vector2(9.0, 7.0)
	surface.load_wall(left, right, 0.1)
	var low := heap.basis.y.length()
	surface.load_wall(left, right, 1.0)
	_expect(heap.visible and heap.basis.y.length() > low and heap.basis.z.z < 0.0,
		"heap grows forward of the blade")
	_near(heap.position.y, map.ground_height(7.5, 7.0) + SnowSurface.ASPHALT_LIFT,
		"heap base follows the sloping ground")
	surface.load_wall(left, right, 0.0)
	_expect(not heap.visible, "empty blade still draws a heap")
	var p := Vector2(7.25, 6.25)
	surface.highlight([p])
	_expect(marks.multimesh.visible_instance_count == 1, "patch marker did not appear")
	field.push(left, right)
	field.push(left + Vector2(0.0, -1.0), right + Vector2(0.0, -1.0))
	surface._process(0.05)
	_expect(field.dirty and cover.multimesh.visible_instance_count == 21480, "field uploaded before its 10 Hz tick")
	surface._process(0.05)
	_expect(not field.dirty and cover.multimesh.visible_instance_count > 21480, "the cut did not open bank faces")
	_expect(marks.multimesh.visible_instance_count == 0, "cleared patch kept its marker")
	var cell := field._index_at(p)
	var slot: int = surface._face_slot[cell * SnowSurface.FACES_PER_CELL]
	_expect(slot >= 0 and is_zero_approx(batch.get_instance_custom_data(slot).b),
		"cleared cell keeps an asphalt top in the biased batch")
	field.reset()
	surface.reset()
	_expect(cover.multimesh == batch and map.samples == samples + 1 and field.snow_at(p) == 1.0
		and is_zero_approx(field.load) and batch.visible_instance_count == 21480,
		"reset restores fresh snow with the existing batch and cached heights")
	map.free()


static func _rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)])


static func _pass(field: SnowField, left: float, right: float, start: float, end: float) -> void:
	field.lift()
	field.push(Vector2(left, start), Vector2(right, start))
	field.push(Vector2(left, end), Vector2(right, end))


static func _mass(field: SnowField) -> float:
	var total := 0.0
	for i in field.grid_size.x * field.grid_size.y:
		total += maxf(field.cell_amount(i), 0.0)
	return total


func _near(actual: float, expected: float, message: String) -> void:
	_expect(absf(actual - expected) < 0.00001, "%s (got %f, wanted %f)" % [message, actual, expected])


func _expect(ok: bool, message: String) -> void:
	if not ok:
		_failures += 1
		printerr("FAIL: ", message)
