extends Node
## Sector-owned trunks and roadside posts. The builder files geometry and draw slots in "posts".
## This node indexes loaded rows, lends six wall bodies to the car's immediate route, and remembers
## fallen props across sector unloads. SoftThings owns the switch, the sweep and impact feedback.

enum { FALL_TREE, FALL_METAL, FALL_LOW, HOLD_TREE, HOLD_MAST }
const META := &"posts"
const BATCH_META := &"post_batch"
## What a batch draws (trunk, crown, lamp, signal), so that nothing has to tell it by its mesh.
const KIND_META := &"post_kind"
const STRIDE := 7  # x, y, z, drawn radius, contact height, class, first draw link (-1 for holds)
const LINK := 4  # batch, slot, next link, wet-lamp offset (-1 for the prop itself)
const CELL := 8.0
const POOL := 6
const SOLID_HIGH := 2.5
const SOLID_SCALE := 0.85
const FALL_TIME := 0.4
const LOW_POST := 1.5  # lower than the bonnet and bumper: the car itself pushes it flat
const LOW_LEAST := 0.05
const ROAD_MARGIN := 0.3
const PAD := 0.85
const SKIN := 0.02
const JUMP := 4.0
const DARK_GROUP := &"post_lamp_reflections"
const BOLLARD_HIGH := 0.9
const BOLLARD_RADIUS := 0.08
## The bollards and sign poles of street_details.gd, and the bollards the street rules add.
const DETAILS := "res://data/street_details.json"
const PLATES := "res://data/street_plates.json"
const MORE_BOLLARDS := ["res://data/powisle_bollards.json", "res://data/street_bollards.json"]


## Build-time geometry and slots. Batch IDs survive scene packing and the streamer renaming nodes.
## The road index uses the same ground polygons and round patches the road builder actually draws.
class Layout extends RefCounted:
	var rows := PackedFloat32Array()
	var links := PackedInt32Array()
	var batches := 0
	var roads := {}
	var lamps := {}

	func road(poly: PackedVector2Array) -> void:
		if poly.size() < 3:
			return
		var bounds := Rect2(poly[0], Vector2.ZERO)
		for p in poly:
			bounds = bounds.expand(p)
		_road_cells(bounds.grow(ROAD_MARGIN + PAD), poly)

	func road_disc(at: Vector2, radius: float) -> void:
		var reach := radius + ROAD_MARGIN
		_road_cells(Rect2(at - Vector2.ONE * reach, Vector2.ONE * (reach * 2.0)).grow(PAD), Vector3(at.x, at.y, reach))

	## Whether the drawn carriageway itself (not its margin) lies under `at`.
	func on_road(at: Vector2) -> bool:
		for piece: Variant in roads.get(Vector2i(floori(at.x / CELL), floori(at.y / CELL)), []):
			if piece is Vector3:
				if at.distance_to(Vector2(piece.x, piece.y)) < float(piece.z) - ROAD_MARGIN:
					return true
			elif Geometry2D.is_point_in_polygon(at, piece):
				return true
		return false


	func _road_cells(bounds: Rect2, geometry: Variant) -> void:
		for z in range(floori(bounds.position.y / CELL), floori(bounds.end.y / CELL) + 1):
			for x in range(floori(bounds.position.x / CELL), floori(bounds.end.x / CELL) + 1):
				var key := Vector2i(x, z)
				if not roads.has(key):
					roads[key] = []
				(roads[key] as Array).append(geometry)

	static func tree_class(top: float, lane: bool) -> int:
		return HOLD_TREE if top >= 9.0 and not lane else FALL_TREE


	static func near_carriageway(at: Vector2, poly: PackedVector2Array, radius: float) -> bool:
		if Geometry2D.is_point_in_polygon(at, poly):
			return true
		var a := poly[-1]
		var reach := ROAD_MARGIN + radius
		for b in poly:
			if at.distance_squared_to(Geometry2D.get_closest_point_to_segment(at, a, b)) <= reach * reach:
				return true
			a = b
		return false


	func tree(foot: Vector3, top: float, radius: float, trunk_height: float) -> int:
		var at := Vector2(foot.x, foot.z)
		var lane := false
		if top >= 9.0:
			var nearby: Array = roads.get(Vector2i(floori(at.x / CELL), floori(at.y / CELL)), [])
			for piece: Variant in nearby:
				if piece is Vector3:
					lane = at.distance_squared_to(Vector2(piece.x, piece.y)) <= (piece.z + radius) * (piece.z + radius)
				else:
					lane = near_carriageway(at, piece, radius)
				if lane:
					break
		return add(foot, radius, trunk_height, tree_class(top, lane))

	func add(foot: Vector3, radius: float, height: float, kind: int) -> int:
		var offset := rows.size()
		rows.append_array([foot.x, foot.y, foot.z, radius, height, kind, -1])
		return offset

	func draw(batch: MultiMeshInstance3D, members: Array, slots: PackedInt32Array,
			wet_offsets: PackedInt32Array) -> void:
		var id := -1
		for slot in members.size():
			var source: int = members[slot]
			var row := slots[source]
			if row < 0 or rows[row + 5] >= HOLD_TREE:
				continue
			if id < 0:
				id = batches
				batches += 1
				batch.set_meta(BATCH_META, id)
			var next := int(rows[row + 6])
			rows[row + 6] = links.size()
			var wet := wet_offsets[source] if not wet_offsets.is_empty() else (-2 if rows[row + 5] == FALL_METAL else -1)
			links.append_array([id, slot, next, wet])

	func save(root: Node3D) -> void:
		if not rows.is_empty():
			root.set_meta(META, {"rows": rows, "links": links, "batches": batches})


class Sector extends RefCounted:
	var root: Node3D
	var rows: PackedFloat32Array
	var links: PackedInt32Array
	var batch_count: int
	var batches: Array[MultiMeshInstance3D] = []
	var copies: Dictionary[int, MultiMesh] = {}
	var cells: Array[Vector2i] = []
	var down: Dictionary[int, Fall]


class Cell extends RefCounted:
	var sector: Sector
	var holds := PackedInt32Array()
	var falls := PackedInt32Array()


class Fall extends RefCounted:
	var at: Vector3
	var axis: Vector3
	var time: float
	var lasts := FALL_TIME
	var low := false
	var dawn: int
	var draws: Array = []  # [private MultiMesh, slot, standing transform, wet-lamp offset]


## The bollards that fall, as [x, z]. A stone ball or cone (a "granite" or "hemisphere" one) is a
## knee-high lump, drawn with the other details and driven over like a kerb stone.
static func bollard_spots() -> PackedVector2Array:
	var spots := PackedVector2Array()
	for item: Array in _items(DETAILS):
		var at := Vector2(item[1], item[2])
		if falls_apart(item[0], str(item[4])):
			if item[0] == "bollards":
				var along := Vector2.RIGHT.rotated(-float(item[3]))
				for k in 4:
					spots.append(at + along * (k - 1.5) * 1.5)
			else:
				spots.append(at)
	# Two rules can line the same kerb: the second one's bollard beside a first is left out.
	var cells := {}
	for path: String in MORE_BOLLARDS:
		var added := PackedVector2Array()
		for item: Array in _items(path):
			var at := Vector2(item[0], item[1])
			if not cells.has(Vector2i(roundi(at.x / 1.5), roundi(at.y / 1.5))):
				added.append(at)
		for at in added:
			for i in [-1, 0, 1]:
				for j in [-1, 0, 1]:
					cells[Vector2i(roundi(at.x / 1.5) + i, roundi(at.y / 1.5) + j)] = true
		spots.append_array(added)
	return spots


## What street_details.gd leaves to the falling bollards.
static func falls_apart(kind: String, look: String) -> bool:
	return kind == "bollards" or (kind == "ball_bollard" and look == "")


## The poles of the stop and parking signs: [x, z, radius].
static func sign_poles() -> PackedVector3Array:
	var poles := PackedVector3Array()
	for item: Array in _items(DETAILS):
		if item[0] in ["post", "parking_sign"]:
			poles.append(Vector3(item[1], item[2], 0.04))
	return poles


## The poles of the junctions' street name plates, which street_plates.gd draws: nothing solid, but a place taken.
static func plate_poles() -> PackedVector3Array:
	var poles := PackedVector3Array()
	for row: Dictionary in _items(PLATES, "plates"):
		poles.append(Vector3(row["at"][0], row["at"][1], 0.06))
	return poles


static func _items(path: String, key := "items") -> Array:
	if not FileAccess.file_exists(path):
		return []
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return (parsed as Dictionary).get(key, []) if parsed is Dictionary else []


## A black cast-iron bollard: foot, shaft, collar and ball in six sides, 0.9 m.
static func bollard_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_color(Color("#2b2f36"))
	var rings := [Vector2(0.0, 0.1), Vector2(0.16, 0.1), Vector2(0.2, 0.06), Vector2(0.72, 0.05),
			Vector2(0.8, 0.075), Vector2(0.86, 0.06), Vector2(BOLLARD_HIGH, 0.0)]
	for side in 6:
		var a := Vector3(cos(TAU * side / 6.0), 0, sin(TAU * side / 6.0))
		var b := Vector3(cos(TAU * (side + 1) / 6.0), 0, sin(TAU * (side + 1) / 6.0))
		for i in rings.size() - 1:
			var low: Vector2 = rings[i]
			var high: Vector2 = rings[i + 1]
			var p := [a * low.y + Vector3.UP * low.x, b * low.y + Vector3.UP * low.x,
					b * high.y + Vector3.UP * high.x, a * high.y + Vector3.UP * high.x]
			st.set_normal((p[2] - p[0]).cross(p[1] - p[0]).normalized())
			for k: int in ([0, 1, 2] if high.y == 0.0 else [0, 1, 2, 0, 2, 3]):
				st.add_vertex(p[k])
	return st.commit()


# The owner's repair and cost callbacks are shared with fences. Only pool preparation runs before
# the car. Falls use its actual motion, after the car has run.
var hull_for: Callable
var hit: Callable
var enabled := false
var car: CharacterBody3D
var _shape: CollisionShape3D
var _roots: Dictionary[StringName, Node3D] = {}
var _sectors: Dictionary[StringName, Sector] = {}
var _cells: Dictionary[Vector2i, Array] = {}
var _memory: Dictionary[StringName, Dictionary] = {}
var _tipping: Array[Fall] = []
var _bodies: Array[StaticBody3D] = []
var _cylinders: Array[CylinderShape3D] = []
var _body_sector: Array[Sector] = []
var _body_row := PackedInt32Array()
var _best_cell: Array[Cell] = []
var _best_row := PackedInt32Array()
var _best_score := PackedFloat32Array()
var _solid_dirty := true
var _solid_pose := Transform3D.IDENTITY
var _solid_size := Vector3.ZERO
var _prev := Transform3D.IDENTITY
var _have_prev := false
var _driving := false
var _empty_hull := PackedVector2Array()


## -1 follows the owner's switch. The last explicit, valid posts flag wins.
static func flag_override(args: PackedStringArray) -> int:
	var mode := -1
	for arg in args:
		if arg == "--posts=on":
			mode = 1
		elif arg == "--posts=off":
			mode = 0
	return mode


static func trunk_radius(below: float, above: float, height: float) -> float:
	return lerpf(below, above, clampf(0.8 / maxf(height, 0.01), 0.0, 1.0))


static func _xz(v: Vector3) -> Vector2:
	return Vector2(v.x, v.z)


static func _in_height(bottom: float, top: float, foot: float, height: float) -> bool:
	return top >= foot and bottom <= foot + height


## Distance from the horizontal oriented box to the post axis.
static func _box_distance(delta: Vector2, right: Vector2, back: Vector2, half: Vector2) -> float:
	var dx := maxf(absf(delta.dot(right)) - half.x, 0.0)
	var dz := maxf(absf(delta.dot(back)) - half.y, 0.0)
	return dx * dx + dz * dz


static func circle_meets_hull(at: Vector2, radius: float, hull: PackedVector2Array) -> bool:
	# Geometry2D.convex_hull repeats the first point at the end.
	var inside := true
	for i in hull.size() - 1:
		var a := hull[i]
		var b := hull[i + 1]
		if at.distance_squared_to(Geometry2D.get_closest_point_to_segment(at, a, b)) <= radius * radius:
			return true
		if (b - a).cross(at - a) < 0.0:
			inside = false
	return inside and hull.size() > 3


static func tip_transform(xf: Transform3D, foot: Vector3, axis: Vector3, progress: float) -> Transform3D:
	var turn := Basis(axis, (PI * 0.5) * progress * progress)
	return Transform3D(turn * xf.basis, foot + turn * (xf.origin - foot))


## Seconds a fall takes. A slow start left a bollard standing inside the car for a few metres, so
## a low post lies down within its own height of the car's way: its tip stays ahead of the bumper.
static func fall_lasts(high: float, speed: float) -> float:
	return clampf(high / maxf(speed, 0.1), LOW_LEAST, FALL_TIME) if high <= LOW_POST else FALL_TIME


func _ready() -> void:
	process_physics_priority = -10
	set_physics_process(enabled)


func set_enabled(on: bool) -> void:
	if enabled == on:
		return
	enabled = on
	set_physics_process(on)
	if on:
		for key in _roots:
			_index(key, _roots[key])
	else:
		reset()
		_cells.clear()
		_sectors.clear()
		for body in _bodies:
			body.free()
		_bodies.clear()
		_cylinders.clear()
		_body_sector.clear()
		_best_cell.clear()


func watch_car(body: CharacterBody3D) -> void:
	if is_instance_valid(car) and car.has_signal(&"relocated") and car.is_connected(&"relocated", reset_motion):
		car.disconnect(&"relocated", reset_motion)
	car = body
	_shape = null
	if car != null and car.has_signal(&"relocated"):
		car.connect(&"relocated", reset_motion)
	reset_motion()


func add_sector(root: Node3D) -> void:
	# sector_ready also fires before the streamer installs the children under a hidden root.
	if not root.visible or not root.is_inside_tree() or not root.has_meta(META):
		return
	var key := root.name
	if _roots.get(key) == root:
		return
	if _roots.has(key):
		remove_sector(key)
	_roots[key] = root
	root.tree_exiting.connect(_root_gone.bind(key, root), CONNECT_ONE_SHOT)
	if enabled:
		_index(key, root)


func _index(key: StringName, root: Node3D) -> void:
	var meta: Dictionary = root.get_meta(META)
	var sec := Sector.new()
	sec.root = root
	sec.rows = meta["rows"]
	sec.links = meta["links"]
	sec.batch_count = meta["batches"]
	if _memory.has(key):
		sec.down = _memory[key]
	var chunks: Dictionary[Vector2i, Cell] = {}
	for row in range(0, sec.rows.size(), STRIDE):
		var key_cell := Vector2i(floori(sec.rows[row] / CELL), floori(sec.rows[row + 2] / CELL))
		var chunk: Cell = chunks.get(key_cell)
		if chunk == null:
			chunk = Cell.new()
			chunk.sector = sec
			chunks[key_cell] = chunk
			sec.cells.append(key_cell)
			if not _cells.has(key_cell):
				_cells[key_cell] = []
			(_cells[key_cell] as Array).append(chunk)
		if sec.rows[row + 5] >= HOLD_TREE:
			chunk.holds.append(row)
		else:
			chunk.falls.append(row)
	_sectors[key] = sec
	for row in sec.down:
		var fall := sec.down[row]
		_bind_draws(sec, row, fall)
		_draw(fall, 1.0)
	_solid_dirty = true


func _root_gone(key: StringName, root: Node3D) -> void:
	if _roots.get(key) == root:
		remove_sector(key)


func remove_sector(key: StringName) -> void:
	_roots.erase(key)
	var sec: Sector = _sectors.get(key)
	if sec == null:
		return
	for k in sec.cells:
		var chunks: Array = _cells[k]
		for i in chunks.size():
			if (chunks[i] as Cell).sector == sec:
				chunks.remove_at(i)
				break
		if chunks.is_empty():
			_cells.erase(k)
	for i in _bodies.size():
		if _body_sector[i] == sec:
			_clear_body(i)
	for fall: Fall in sec.down.values():
		_tipping.erase(fall)
		_draw(fall, 0.0)
		_dark(sec, fall, false)
		fall.draws.clear()
	_sectors.erase(key)
	_solid_dirty = true


func reset_motion() -> void:
	_have_prev = false
	_solid_dirty = true
	for i in _bodies.size():
		_clear_body(i)


func _clear_body(i: int) -> void:
	_bodies[i].collision_layer = 0
	_body_sector[i] = null


func _make_pool() -> void:
	_body_sector.resize(POOL)
	_body_row.resize(POOL)
	_best_cell.resize(POOL)
	_best_row.resize(POOL)
	_best_score.resize(POOL)
	for i in POOL:
		var body := StaticBody3D.new()
		body.name = "RoadPost%d" % i
		body.collision_layer = 0
		body.collision_mask = 0
		var slot := CollisionShape3D.new()
		var cylinder := CylinderShape3D.new()
		cylinder.height = SOLID_HIGH
		slot.shape = cylinder
		body.add_child(slot)
		add_child(body)
		_bodies.append(body)
		_cylinders.append(cylinder)


func _box_ready() -> bool:
	if not is_instance_valid(car) or car.collision_mask == 0:
		return false
	if is_instance_valid(_shape):
		return true
	# The car adds its box in _ready and refits the same shape for larger rides.
	for child in car.get_children():
		if child is CollisionShape3D and child.shape is BoxShape3D:
			_shape = child
			return true
	return false


func _physics_process(dt: float) -> void:
	sync_solids(dt)


## Prepare only the closest six reachable holds before CharacterBody3D moves. New bodies must
## clear the actual car box, including after a relocation or the return from a boat/helicopter.
func sync_solids(dt: float) -> void:
	if not enabled or _cells.is_empty():
		return
	if not _box_ready():
		if _driving:
			reset_motion()
		_driving = false
		return
	_driving = true
	var pose := _shape.global_transform
	var size := (_shape.shape as BoxShape3D).size
	var v := _xz(car.vel)
	if not _solid_dirty and v.length_squared() < 0.0001 and pose == _solid_pose and size == _solid_size:
		return
	_solid_dirty = false
	_solid_pose = pose
	_solid_size = size
	if _bodies.is_empty():
		_make_pool()
	_best_cell.fill(null)
	_best_score.fill(INF)
	var centre := _xz(pose.origin)
	var travel := v * (3.0 * dt)
	var end := centre + travel
	var projection := travel / travel.length_squared() if travel != Vector2.ZERO else Vector2.ZERO
	var half := Vector2(size.x, size.z) * 0.5
	var reach := half.length() + 1.25
	var bounds := Rect2(centre, Vector2.ZERO).expand(end).grow(reach)
	var right := _xz(pose.basis.x).normalized()
	var back := _xz(pose.basis.z).normalized()
	var half_y := size.y * 0.5
	var bottom := pose.origin.y - half_y - SKIN
	var top := pose.origin.y + half_y + SKIN
	for z in range(floori(bounds.position.y / CELL), floori(bounds.end.y / CELL) + 1):
		for x in range(floori(bounds.position.x / CELL), floori(bounds.end.x / CELL) + 1):
			var key := Vector2i(x, z)
			if not _cells.has(key):
				continue
			for cell: Cell in _cells[key]:
				var rows := cell.sector.rows
				for row in cell.holds:
					if not _in_height(bottom, top, rows[row + 1], SOLID_HIGH):
						continue
					var delta := Vector2(rows[row], rows[row + 2]) - centre
					var distance := delta.length_squared()
					var gap := delta - travel * clampf(delta.dot(projection), 0.0, 1.0)
					var near := gap.length_squared()
					if near > reach * reach:
						continue
					var radius := rows[row + 3] * SOLID_SCALE + SKIN
					if _box_distance(delta, right, back, half) <= radius * radius and not _armed(cell.sector, row):
						continue
					# A predicted contact takes priority over posts along the sides of the sweep.
					var contact := radius + 0.15
					var score := near + distance * 0.25
					if _box_distance(gap, right, back, half) <= contact * contact:
						score = -1.0 / (1.0 + distance)
					if score >= _best_score[POOL - 1]:
						continue
					var i := POOL - 1
					while i > 0 and score < _best_score[i - 1]:
						_best_score[i] = _best_score[i - 1]
						_best_cell[i] = _best_cell[i - 1]
						_best_row[i] = _best_row[i - 1]
						i -= 1
					_best_score[i] = score
					_best_cell[i] = cell
					_best_row[i] = row
	_place_pool()


## The spawn clearance veto applies before arming. A body already blocking the car
## must stay armed when the box reaches the clearance margin.
func _armed(sector: Sector, row: int) -> bool:
	for i in POOL:
		if _body_sector[i] == sector and _body_row[i] == row:
			return true
	return false


func _place_pool() -> void:
	# Keep matching bodies in place so a continued contact has the same collider.
	for i in POOL:
		if _body_sector[i] == null:
			continue
		var found := false
		for j in POOL:
			var cell := _best_cell[j]
			if cell != null and cell.sector == _body_sector[i] and _best_row[j] == _body_row[i]:
				_best_cell[j] = null
				found = true
				break
		if not found:
			_clear_body(i)
	var next := 0
	for j in POOL:
		var cell := _best_cell[j]
		if cell == null:
			continue
		while _body_sector[next] != null:
			next += 1
		var row := _best_row[j]
		var rows := cell.sector.rows
		var body := _bodies[next]
		_cylinders[next].radius = rows[row + 3] * SOLID_SCALE
		body.global_position = Vector3(rows[row], rows[row + 1] + SOLID_HIGH * 0.5, rows[row + 2])
		body.set_meta(&"solid", &"trunk" if rows[row + 5] == HOLD_TREE else &"mast")
		body.collision_layer = 1
		_body_sector[next] = cell.sector
		_body_row[next] = row


## Sweep only on actual driving motion. The hull is allocated only after a candidate in the
## bounding box passes the height test. Clip the motion in time for a change of level.
func step(now: float, dawn: int) -> void:
	if not enabled:
		return
	for i in range(_tipping.size() - 1, -1, -1):
		var fall := _tipping[i]
		var progress := clampf((now - fall.time) / fall.lasts, 0.0, 1.0)
		_draw(fall, sqrt(progress) if fall.low else progress)  # undoes tip_transform's slow start
		if progress >= 1.0:
			_tipping.remove_at(i)
	if _cells.is_empty() or not _box_ready():
		_have_prev = false
		return
	var pose := _shape.global_transform
	var previous := _prev
	_prev = pose
	if not _have_prev:
		_have_prev = true
		return
	var delta := pose.origin - previous.origin
	if delta.length_squared() > JUMP * JUMP or pose == previous:
		return
	if car.parked:
		return
	var size := (_shape.shape as BoxShape3D).size
	var half := Vector2(size.x, size.z) * 0.5
	# The union of the boxes' bounds is also the hull's bounds. A tight test here keeps
	# the hull unallocated when the car passes near a post without reaching its circle.
	var a2 := _xz(previous.origin)
	var b2 := _xz(pose.origin)
	var ea := _xz(previous.basis.x).normalized().abs() * half.x + _xz(previous.basis.z).normalized().abs() * half.y
	var eb := _xz(pose.basis.x).normalized().abs() * half.x + _xz(pose.basis.z).normalized().abs() * half.y
	var low := (a2 - ea).min(b2 - eb)
	var high := (a2 + ea).max(b2 + eb)
	var bounds := Rect2(low, high - low).grow(PAD)
	var bottom := minf(previous.origin.y, pose.origin.y) - size.y * 0.5
	var top := maxf(previous.origin.y, pose.origin.y) + size.y * 0.5
	var full_hull := _empty_hull
	var direction := Vector3(delta.x, 0.0, delta.z).normalized()
	var speed: float = _xz(car.vel).length()
	for z in range(floori(bounds.position.y / CELL), floori(bounds.end.y / CELL) + 1):
		for x in range(floori(bounds.position.x / CELL), floori(bounds.end.x / CELL) + 1):
			var key := Vector2i(x, z)
			if not _cells.has(key):
				continue
			for cell: Cell in _cells[key]:
				var sec := cell.sector
				var rows := sec.rows
				for row in cell.falls:
					if sec.down.has(row):
						continue
					var at := Vector2(rows[row], rows[row + 2])
					var radius := rows[row + 3]
					if at.x < low.x - radius or at.x > high.x + radius or at.y < low.y - radius or at.y > high.y + radius:
						continue
					if not _in_height(bottom, top, rows[row + 1], rows[row + 4]):
						continue
					var hull := full_hull
					if absf(delta.y) > 0.0001:
						var a := (rows[row + 1] - size.y * 0.5 - previous.origin.y) / delta.y
						var b := (rows[row + 1] + rows[row + 4] + size.y * 0.5 - previous.origin.y) / delta.y
						var t0 := maxf(0.0, minf(a, b))
						var t1 := minf(1.0, maxf(a, b))
						if t0 > 0.0 or t1 < 1.0:
							hull = hull_for.call(previous.interpolate_with(pose, t0), previous.interpolate_with(pose, t1), half)
					if hull.is_empty():
						full_hull = hull_for.call(previous, pose, half)
						hull = full_hull
					if circle_meets_hull(at, radius, hull):
						var away := at - _xz(previous.origin)
						var tip := Vector3(away.x, 0.0, away.y).normalized()
						_fall(sec, row, tip if tip != Vector3.ZERO else direction, now, dawn, speed)


func _fall(sec: Sector, row: int, direction: Vector3, now: float, dawn: int, speed: float) -> void:
	var fall := Fall.new()
	fall.at = Vector3(sec.rows[row], sec.rows[row + 1], sec.rows[row + 2])
	fall.axis = Vector3.UP.cross(direction if direction != Vector3.ZERO else Vector3.FORWARD)
	fall.time = now
	var high := sec.rows[row + 4]
	fall.low = high <= LOW_POST
	fall.lasts = fall_lasts(high, speed)
	fall.dawn = dawn
	sec.down[row] = fall
	_memory[sec.root.name] = sec.down
	_bind_draws(sec, row, fall)
	_draw(fall, 0.0, true)
	_tipping.append(fall)
	hit.call(fall.at, direction, int(sec.rows[row + 5]), speed)


## Resolve IDs after the streamer installs its children. Nested halo batches carry the same tags.
static func draw_batches(root: Node3D, count: int) -> Array[MultiMeshInstance3D]:
	var batches: Array[MultiMeshInstance3D] = []
	batches.resize(count)
	for child in root.find_children("*", "MultiMeshInstance3D", true, false):
		var id := int(child.get_meta(BATCH_META, -1))
		if id >= 0 and id < count:
			batches[id] = child
	return batches


## On first write, clone even an external prebuilt batch. Scenes can reuse its cached resource.
## Instance transforms are read only on a hit or when a fallen instance streams back in.
func _bind_draws(sec: Sector, row: int, fall: Fall) -> void:
	var link := int(sec.rows[row + 6])
	if link >= 0 and sec.batches.is_empty():
		sec.batches = draw_batches(sec.root, sec.batch_count)
	while link >= 0:
		var id := sec.links[link]
		var mm: MultiMesh = sec.copies.get(id)
		if mm == null:
			var mmi := sec.batches[id]
			if mmi != null:
				mm = _copy_batch(mmi.multimesh)
				mmi.multimesh = mm
				sec.copies[id] = mm
		if mm != null:
			var slot := sec.links[link + 1]
			var wet := sec.links[link + 3]
			var glow := mm.get_instance_custom_data(slot) if wet == -2 and mm.use_custom_data else Color.BLACK
			fall.draws.append([mm, slot, mm.get_instance_transform(slot), wet, glow])
		link = sec.links[link + 2]
	_dark(sec, fall, true)


## Copy the buffer once, keeping the original mesh and its shared detail levels. The dummy
## renderer keeps the instance layout but has no buffer to copy.
static func _copy_batch(source: MultiMesh) -> MultiMesh:
	var copy := MultiMesh.new()
	copy.transform_format = source.transform_format
	copy.use_colors = source.use_colors
	copy.use_custom_data = source.use_custom_data
	copy.mesh = source.mesh
	copy.instance_count = source.instance_count
	copy.visible_instance_count = source.visible_instance_count
	copy.custom_aabb = source.custom_aabb
	var buffer := source.buffer
	if not buffer.is_empty():
		copy.buffer = buffer
	return copy


func _dark(sec: Sector, fall: Fall, hidden: bool) -> void:
	for draw in fall.draws:
		var wet: int = draw[3]
		if wet >= 0 and is_inside_tree():
			get_tree().call_group(DARK_GROUP, &"set_post_head_hidden", sec.root, wet, hidden)


func _draw(fall: Fall, progress: float, dark := false) -> void:
	for draw in fall.draws:
		var mm: MultiMesh = draw[0]
		var xf: Transform3D = draw[2]
		if int(draw[3]) >= 0:
			if progress == 0.0 and not dark:
				mm.set_instance_transform(draw[1], xf)
			elif dark or progress >= 1.0:
				mm.set_instance_transform(draw[1], Transform3D(Basis.from_scale(Vector3.ONE * 0.001), fall.at - Vector3.UP * 30.0))
		else:
			mm.set_instance_transform(draw[1], tip_transform(xf, fall.at, fall.axis, progress))
			if int(draw[3]) == -2 and mm.use_custom_data and (progress == 0.0 or progress >= 1.0):
				mm.set_instance_custom_data(draw[1], draw[4] if progress == 0.0 and not dark else Color.BLACK)


func _restore(key: StringName, row: int, fall: Fall) -> void:
	_tipping.erase(fall)
	_draw(fall, 0.0)
	if _sectors.has(key):
		_dark(_sectors[key], fall, false)
	var down := _memory[key]
	down.erase(row)
	if down.is_empty():
		_memory.erase(key)


func has_fallen() -> bool:
	return not _memory.is_empty()


## Rule B uses SoftThings' clock, dawn, distance and visibility, also for unloaded sectors.
func repair_old(now: float, dawn: int, player: Vector3, seen: Callable, age: float, far: float) -> void:
	for key in _memory.keys():
		var down := _memory[key]
		for row in down.keys():
			var fall: Fall = down[row]
			if now - fall.time < age and dawn <= fall.dawn:
				continue
			if player != Vector3.INF and _xz(player).distance_squared_to(_xz(fall.at)) <= far * far:
				continue
			if not seen.call(fall.at):
				_restore(key, row, fall)


func repair_near(point: Vector3, radius: float) -> int:
	var count := 0
	for key in _memory.keys():
		var down := _memory[key]
		for row in down.keys():
			var fall: Fall = down[row]
			if _xz(point).distance_squared_to(_xz(fall.at)) <= radius * radius:
				_restore(key, row, fall)
				count += 1
	return count


func reset() -> void:
	repair_near(Vector3.ZERO, INF)
	reset_motion()
