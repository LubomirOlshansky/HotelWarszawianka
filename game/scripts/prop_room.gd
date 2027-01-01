extends RefCounted
## Who gives way when two pieces of street furniture want the same spot (F 2026-12-31: "провірь де ще таке може
## бути і поправ"). Benches, bins, bike racks, lamps, trees, fences and stops come from different sources that
## never looked at each other: a bin stood in a bench, another round a mast's foot, a third in a stop's railing.
## map_builder.gd `_build_props` puts what cannot move in first (`post`, `line`, `box`: trunks, lamps and masts,
## fences as drawn, shelters, columns), then asks `settle` for the rest in the order bench, rack, bin: a
## piece whose spot is taken steps to the nearest free one, at most STEP away, and is left out when there is
## none. A new source gets the same rule. `check_prop_room.gd` measures the built city.

const CELL := 4.0
## How far a piece may step. Farther, and it no longer stands where the map has it.
const STEP := 2.4
const RINGS: Array[float] = [0.3, 0.6, 0.9, 1.2, 1.6, 2.0, STEP]
## A step must end this far clear of everything, so that the two don't touch.
const GAP := 0.12
## Pieces this near still look stuck in each other from behind the car (two reviewers took a bin 0.3 m behind a
## bench for one in it), so these take that much air where there is room.
const AIR := {&"bin": 0.55, &"bench": 0.3}
## Pieces that only touch are not in each other.
const TOUCH := 0.03
## Half sizes as drawn (map_builder.gd `_make_shared`): x along the piece's own axis, y across.
const HALF := {&"bench": Vector2(0.9, 0.27), &"rack": Vector2(0.36, 0.95), &"bin": Vector2(0.3, 0.23),
		&"car": Vector2(0.9, 2.1), &"column": Vector2(0.66, 0.66), &"shelter": Vector2(2.15, 0.95), &"ad": Vector2(0.68, 0.11)}
## Half the thickness of what is drawn along a map line of this kind.
const THICK := {"hedge": 0.56, "wall": 0.25, "citywall": 0.5}
const THIN := 0.05

var moved := 0
var dropped := 0
var _cells := {}  # Vector2i -> the shapes there: PackedVector2Array corners, or Vector3(x, z, radius)


func post(at: Vector2, radius: float) -> void:
	_file(Rect2(at, Vector2.ZERO).grow(radius), Vector3(at.x, at.y, radius))


func line(pts: PackedVector2Array, kind: String) -> void:
	var half: float = THICK.get(kind, THIN)
	for i in pts.size() - 1:
		var run := pts[i + 1] - pts[i]
		if run.length() < 0.05:
			continue
		var pieces := ceili(run.length() / 8.0)  # short ones: a long line's box would fill whole blocks
		for k in pieces:
			var a := pts[i] + run * (float(k) / pieces)
			var b := pts[i] + run * (float(k + 1) / pieces)
			_shape(corners((a + b) * 0.5, -run.angle(), Vector2(a.distance_to(b) * 0.5, half)))


func box(kind: StringName, at: Vector2, yaw: float) -> void:
	_shape(corners(at, yaw, HALF[kind]))


## `rows` ([x, z, yaw] flat) of one kind with every piece on a free spot. `usable` (from, to) says whether the
## ground at `to` will do for a piece from `from`; it is asked only for a step.
func settle(kind: StringName, rows: Array, usable: Callable) -> Array:
	var out: Array = []
	for i in range(0, rows.size() - 2, 3):
		var at := Vector2(rows[i], rows[i + 1])
		var yaw := float(rows[i + 2])
		var to := place(kind, at, yaw, usable)
		if is_inf(to.x):
			dropped += 1
			continue
		if to != at:
			moved += 1
		box(kind, to, yaw)
		out.append_array([to.x, to.y, yaw])
	return out


## Where a piece that wants `at` can stand: there, a step away, or Vector2.INF.
func place(kind: StringName, at: Vector2, yaw: float, usable: Callable) -> Vector2:
	var half: Vector2 = HALF[kind]
	var fits := not taken(corners(at, yaw, half - Vector2.ONE * TOUCH))
	var air: float = AIR.get(kind, 0.0)
	if fits and (air == 0.0 or not taken(corners(at, yaw, half + Vector2.ONE * air))):
		return at
	for ring in RINGS:
		for k in 8:
			# Along its own axis and across it first: a bench keeps its row and its distance to the kerb.
			var way := Vector2.RIGHT.rotated(-yaw + [0.0, PI, PI * 0.5, -PI * 0.5, PI * 0.25, -PI * 0.25, PI * 0.75, -PI * 0.75][k])
			var to := at + way * ring
			if not taken(corners(to, yaw, half + Vector2.ONE * maxf(GAP, air + 0.02))) and usable.call(at, to):
				return to
	return at if fits else Vector2.INF


## The outline of a piece: Basis(UP, yaw) turns its x and z axes as here.
static func corners(at: Vector2, yaw: float, half: Vector2) -> PackedVector2Array:
	var x := Vector2(cos(yaw), -sin(yaw)) * half.x
	var z := Vector2(sin(yaw), cos(yaw)) * half.y
	return PackedVector2Array([at - x - z, at + x - z, at + x + z, at - x + z])


func taken(shape: PackedVector2Array) -> bool:
	var seen := _box_of(shape)
	for cx in range(floori(seen.position.x / CELL), floori(seen.end.x / CELL) + 1):
		for cz in range(floori(seen.position.y / CELL), floori(seen.end.y / CELL) + 1):
			for other: Variant in _cells.get(Vector2i(cx, cz), []):
				if other is Vector3 and _on_disc(shape, other) or other is PackedVector2Array and crossed(shape, other):
					return true
	return false


static func _on_disc(shape: PackedVector2Array, disc: Vector3) -> bool:
	var c := Vector2(disc.x, disc.y)
	if Geometry2D.is_point_in_polygon(c, shape):
		return true
	for i in 4:
		if Geometry2D.get_closest_point_to_segment(c, shape[i - 1], shape[i]).distance_to(c) < disc.z:
			return true
	return false


## Whether two rectangles overlap (their own sides are the only lines that can part them).
static func crossed(a: PackedVector2Array, b: PackedVector2Array) -> bool:
	for shape: PackedVector2Array in [a, b]:
		for i in 2:
			var axis := shape[i + 1] - shape[i]
			var a0 := INF
			var a1 := -INF
			var b0 := INF
			var b1 := -INF
			for k in 4:
				a0 = minf(a0, a[k].dot(axis))
				a1 = maxf(a1, a[k].dot(axis))
				b0 = minf(b0, b[k].dot(axis))
				b1 = maxf(b1, b[k].dot(axis))
			if a1 <= b0 or b1 <= a0:
				return false
	return true


static func _box_of(shape: PackedVector2Array) -> Rect2:
	var out := Rect2(shape[0], Vector2.ZERO)
	for p in shape:
		out = out.expand(p)
	return out


func _shape(shape: PackedVector2Array) -> void:
	_file(_box_of(shape), shape)


func _file(reach: Rect2, shape: Variant) -> void:
	for cx in range(floori(reach.position.x / CELL), floori(reach.end.x / CELL) + 1):
		for cz in range(floori(reach.position.y / CELL), floori(reach.end.y / CELL) + 1):
			_cells.get_or_add(Vector2i(cx, cz), []).append(shape)
