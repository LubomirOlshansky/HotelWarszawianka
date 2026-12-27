extends Node3D
## Loose boxes (docs/design/eventful-drives.md, pack 1 step 2): light things that lie about and fly off
## when a car goes through them. soft_things.gd owns the one node and steps it. A stage
## (pavement_scenes.gd) lends it a pile: held in somebody's hands, spilled onto spots the stage has
## already checked, then left for the traffic.
##
## No rigid bodies: a spill is a closed-form tumble that ends flat on its spot, so the boxes never leave the
## ground the stage cleared. Only a car sends one flying, and one ray ahead stops it at the first wall. A box
## costs the player no speed and pays nothing.
## A street race has piles of its own (race_things.gd): `most` things of another mesh (`thing_mesh`, 1 m a side,
## stretched to each one's size), stood on their spots by `stand`.
## The dig's cones (pavement_scenes.gd) are a pile of the shared node with a mesh of their own, stood the same way.
## One MultiMesh in the city's shared material, hidden while there is no pile (+1 draw call while there is);
## `step` returns at once then, and writes the buffer only while something moves.

## A box lands, or the player's car hits it (soft_things.gd makes the thump and the buzz of it).
signal knocked(at: Vector3, gain: float, by_car: bool)

const Models := preload("res://scripts/models.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")

const CAP := 8
const GRAVITY := 9.8
## The tumble's hops: the share of the way covered by the fall's end and by the first hop's, their heights
## (m) and times (s).
const FALL_SHARE := 0.72
const HOP_SHARE := 0.93
const HOPS := [[0.26, 0.34], [0.07, 0.2]]
## The pile topples from the top: each box lower down lets go this much later (s).
const LET_GO := 0.07
## A car's hit: the box leaves with this share of the car's speed, this fast sideways and up (m/s).
const KICK := 1.1
const KICK_SIDE := Vector2(1.0, 2.6)
const KICK_UP := Vector2(2.0, 3.8)
const KICK_LEAST := 1.0
## A flying box: what a bounce keeps, the slide's braking (m/s²), the farthest it goes (m), and when it rests.
const BOUNCE := 0.35
const SLIDE := 7.0
const FARTHEST := 16.0
const REST_SPEED := 0.4
const SETTLE := 0.16
## The traffic is asked for this often (s); its cars push a box along at this speed (m/s).
const TRAFFIC_EVERY := 0.1
const TRAFFIC_PUSH := 6.0

enum State { HELD, FALLING, RESTING, FLYING, SETTLING }


class Box:
	var size := Vector3.ONE
	var paint := Color.WHITE
	var state := State.HELD
	var at := Vector3.ZERO
	var turn := Basis.IDENTITY
	## FALLING: the clock (negative: not let go yet), the way, the tumble. SETTLING: the clock, the two poses.
	var t := 0.0
	var from := Vector3.ZERO
	var to := Vector3.ZERO
	var drop := 0.5
	var start := Basis.IDENTITY
	var flat := Basis.IDENTITY
	var axis := Vector3.RIGHT
	var quarters := 2
	var landed := false
	## FLYING.
	var vel := Vector3.ZERO
	var spin := Vector3.ZERO
	var gone := 0.0
	var limit := FARTHEST

	func half_height() -> float:
		return 0.5 * (absf(turn.x.y) * size.x + absf(turn.y.y) * size.y + absf(turn.z.y) * size.z)


## Ground height at (x, z), and the traffic's `overlaps_car_box(pose, size)`; either may be empty.
var ground_at := Callable()
var traffic_at := Callable()
var boxes: Array[Box] = []
## How many at most, and what one looks like (null: a carton). Set before the first pile.
var most := CAP
var thing_mesh: Mesh
## Boxes a car has sent flying (the checks, the log).
var hits := 0
## What this pile looks like, and the carton's mesh once it was needed.
var _look: Mesh
var _carton: Mesh
var _way := Vector2.RIGHT
var _dirty := false
var _traffic_t := 0.0
var _rng := RandomNumberGenerator.new()
var _mm: MultiMesh
var _mmi: MultiMeshInstance3D
var _buf := PackedFloat32Array()


func active() -> bool:
	return not boxes.is_empty()


## A pile of boxes, from the bottom up, on a street that runs along `way` (where the traffic pushes them), or of
## things that look like `look` (null: `thing_mesh`).
func pile(sizes: Array[Vector3], paints: Array[Color], way: Vector2, seed_value: int, look: Mesh = null) -> void:
	clear()
	_look = look if look != null else thing_mesh
	_rng.seed = seed_value
	_way = way
	for i in mini(sizes.size(), most):
		var b := Box.new()
		b.size = sizes[i]
		b.paint = paints[i % paints.size()]
		boxes.append(b)
	_draw_on()


## Box `i` upright and at rest on `foot` (on the ground), turned by `yaw`.
func stand(i: int, foot: Vector3, yaw: float) -> void:
	var b := boxes[i]
	b.state = State.RESTING
	b.turn = Basis(Vector3.UP, yaw)
	b.at = foot + Vector3.UP * b.size.y * 0.5
	b.vel = Vector3.ZERO
	b.spin = Vector3.ZERO
	_dirty = true


## A car that is not the player's, going `v` (m/s, on the ground) with its middle at `at`: what it touches
## flies on. `reach` is how near (m).
func hit_by(at: Vector3, v: Vector2, reach: float) -> void:
	if v.length() < KICK_LEAST:
		return
	for b in boxes:
		if b.state == State.HELD or absf(b.at.y - at.y) > 1.6 or Vector2(b.at.x - at.x, b.at.z - at.z).length_squared() > reach * reach:
			continue
		if (v - Vector2(b.vel.x, b.vel.z)).dot(v) > 0.5 * v.length():
			_kick(b, v * KICK + v.normalized().orthogonal() * _rng.randf_range(-1.0, 1.0), null)


## The held pile stands on `hands` and leans by `lean` (radians at the top) towards `side` (unit, on the
## ground): the higher the box, the more it hangs over.
func hold(hands: Transform3D, lean: float, side: Vector3) -> void:
	var up := 0.0
	var over := 0.0
	var axis := Vector3.UP.cross(side).normalized()
	for i in boxes.size():
		var b := boxes[i]
		if b.state != State.HELD:
			continue
		var tilt := lean * float(i + 1) / boxes.size()
		b.turn = Basis(axis, tilt) * hands.basis * Basis(Vector3.UP, 0.16 * sin(i * 2.4))
		up += b.size.y * 0.5
		over += sin(tilt) * b.size.y * 0.5
		b.at = hands.origin + Vector3.UP * up + side * over
		up += b.size.y * 0.5
		over += sin(tilt) * b.size.y * 0.5
	_dirty = true


## The pile goes over: each box tumbles to its own spot (on the ground) and ends flat, turned by its yaw.
func spill(spots: Array[Vector3], yaws: PackedFloat32Array) -> void:
	for i in boxes.size():
		var b := boxes[i]
		b.state = State.FALLING
		b.t = -LET_GO * (boxes.size() - 1 - i)
		b.from = b.at
		b.to = spots[i % spots.size()]
		b.start = b.turn
		b.landed = false
		b.quarters = 2 + i % 3
		b.flat = Basis(Vector3.UP, yaws[i % yaws.size()])
		var way := Vector3(b.to.x - b.from.x, 0.0, b.to.z - b.from.z)
		# The tumble turns about the flat pose's own side nearest to square across the way.
		var across := Vector3.UP.cross(way.normalized()) if way.length() > 0.05 else b.flat.x
		b.axis = b.flat.x if absf(across.dot(b.flat.x)) > absf(across.dot(b.flat.z)) else b.flat.z
		b.axis *= signf(across.dot(b.axis) + 0.0001)
		b.drop = sqrt(2.0 * maxf(b.from.y - b.to.y, 0.05) / GRAVITY)


func clear() -> void:
	boxes.clear()
	if _mmi != null:
		_mmi.visible = false


## The middle of every box (the stage's visibility and exposure tests).
func points() -> Array[Vector3]:
	var out: Array[Vector3] = []
	for b in boxes:
		out.append(b.at)
	return out


## One physics frame. `car` is the player's (null: none on the road), `half` its box.
func step(dt: float, car: Node3D, half: Vector2) -> void:
	if boxes.is_empty():
		return
	var moved := _dirty
	_dirty = false
	for b in boxes:
		match b.state:
			State.FALLING:
				_fall(b, dt)
				moved = true
			State.FLYING:
				_fly(b, dt)
				moved = true
			State.SETTLING:
				_settle(b, dt)
				moved = true
	if car != null:
		_meet_car(car, half)
	_traffic_t -= dt
	if _traffic_t <= 0.0 and traffic_at.is_valid():
		_traffic_t = TRAFFIC_EVERY
		_meet_traffic()
	if moved:
		_write()


func _fall(b: Box, dt: float) -> void:
	b.t += dt
	if b.t < 0.0:
		return
	var first: Array = HOPS[0]
	var second: Array = HOPS[1]
	var total: float = b.drop + first[1] + second[1]
	var share := 1.0
	var up := 0.0
	if b.t < b.drop:
		var u := b.t / b.drop
		share = FALL_SHARE * u
		up = (b.from.y - b.to.y) * (1.0 - u * u)
	elif b.t < b.drop + float(first[1]):
		var u := (b.t - b.drop) / float(first[1])
		share = lerpf(FALL_SHARE, HOP_SHARE, u)
		up = float(first[0]) * 4.0 * u * (1.0 - u)
		if not b.landed:
			b.landed = true
			knocked.emit(b.at, -6.0, false)
	elif b.t < total:
		var u := (b.t - b.drop - float(first[1])) / float(second[1])
		share = lerpf(HOP_SHARE, 1.0, u)
		up = float(second[0]) * 4.0 * u * (1.0 - u)
	var whole := clampf(b.t / total, 0.0, 1.0)
	var end := Basis(b.axis, b.quarters * PI * 0.5 * whole) * b.flat
	b.turn = b.start.slerp(end, minf(whole * 3.0, 1.0)).orthonormalized()
	b.at = b.from.lerp(b.to, share)
	# The fall starts from the box's middle, so its half height comes in as it lands.
	b.at.y = maxf(b.to.y + up, b.to.y + b.half_height())
	if b.t >= total:
		b.state = State.RESTING


func _fly(b: Box, dt: float) -> void:
	b.vel.y -= GRAVITY * dt
	b.at += b.vel * dt
	b.gone += Vector2(b.vel.x, b.vel.z).length() * dt
	if b.gone >= b.limit:
		b.vel = Vector3(b.vel.x * -0.15, b.vel.y, b.vel.z * -0.15)
		b.limit = INF
	if b.spin.length_squared() > 0.0001:
		b.turn = (Basis(b.spin.normalized(), b.spin.length() * dt) * b.turn).orthonormalized()
	var floor_y := _ground(b.at) + b.half_height()
	if b.at.y > floor_y:
		return
	b.at.y = floor_y
	if b.vel.y < -1.2:
		b.vel.y *= -BOUNCE
		b.spin *= 0.6
	else:
		b.vel.y = 0.0
		b.spin *= maxf(0.0, 1.0 - 6.0 * dt)
	var flat := Vector2(b.vel.x, b.vel.z)
	flat = flat.move_toward(Vector2.ZERO, SLIDE * dt)
	b.vel.x = flat.x
	b.vel.z = flat.y
	if flat.length() < REST_SPEED and b.vel.y <= 0.0:
		b.state = State.SETTLING
		b.t = 0.0
		b.start = b.turn
		b.flat = flattest(b.turn)


func _settle(b: Box, dt: float) -> void:
	b.t += dt
	b.turn = b.start.slerp(b.flat, minf(b.t / SETTLE, 1.0)).orthonormalized()
	b.at.y = _ground(b.at) + b.half_height()
	if b.t >= SETTLE:
		b.state = State.RESTING


## `turn` tipped the least so that one face lies on the ground.
static func flattest(turn: Basis) -> Basis:
	var best := turn.y
	for face: Vector3 in [turn.x, turn.y, turn.z]:
		if absf(face.y) > absf(best.y):
			best = face
	var up := Vector3.UP * (1.0 if best.y >= 0.0 else -1.0)
	return (Basis(Quaternion(best, up)) * turn).orthonormalized()


func _meet_car(car: Node3D, half: Vector2) -> void:
	var v := Vector2(car.vel.x, car.vel.z)
	if v.length() < KICK_LEAST:
		return
	var xf := car.global_transform
	var right := Vector2(xf.basis.x.x, xf.basis.x.z)
	var back := Vector2(xf.basis.z.x, xf.basis.z.z)
	for b in boxes:
		if b.state == State.HELD:
			continue
		var rel := Vector2(b.at.x - xf.origin.x, b.at.z - xf.origin.z)
		var r := maxf(b.size.x, b.size.z) * 0.5
		var across := rel.dot(right)
		if absf(across) > half.x + r or absf(rel.dot(back)) > half.y + r or absf(b.at.y - xf.origin.y) > 1.6:
			continue
		if (v - Vector2(b.vel.x, b.vel.z)).dot(v) <= 0.5 * v.length():
			continue  # already faster than the car
		_kick(b, v * KICK + right * signf(across + 0.0001) * _rng.randf_range(KICK_SIDE.x, KICK_SIDE.y), car)
		hits += 1
		knocked.emit(b.at, clampf(v.length() * 0.4 - 6.0, -5.0, 1.0), true)


func _meet_traffic() -> void:
	for b in boxes:
		if b.state != State.RESTING:
			continue
		if traffic_at.call(Transform3D(Basis.IDENTITY, b.at), b.size):
			_kick(b, _way * TRAFFIC_PUSH + _way.orthogonal() * _rng.randf_range(-1.0, 1.0), null)


func _kick(b: Box, v: Vector2, car: Node3D) -> void:
	b.state = State.FLYING
	b.vel = Vector3(v.x, _rng.randf_range(KICK_UP.x, KICK_UP.y), v.y)
	b.spin = Vector3(v.y, 0.0, -v.x) * 0.9 + Vector3.UP * _rng.randf_range(-3.0, 3.0)
	b.gone = 0.0
	b.limit = _clear_way(b.at, v.normalized(), car)


## Metres of free way from `at` towards `dir`, at most FARTHEST: one ray against the walls.
func _clear_way(at: Vector3, dir: Vector2, car: Node3D) -> float:
	if not is_inside_tree():
		return FARTHEST
	var from := at + Vector3.UP * 0.3
	var ray := PhysicsRayQueryParameters3D.create(from, from + Vector3(dir.x, 0.0, dir.y) * FARTHEST, 1)
	if car is CollisionObject3D:
		ray.exclude = [(car as CollisionObject3D).get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	return FARTHEST if hit.is_empty() else maxf(0.0, from.distance_to(hit["position"]) - 0.4)


func _ground(at: Vector3) -> float:
	return float(ground_at.call(at.x, at.z)) if ground_at.is_valid() else 0.0


func _draw_on() -> void:
	if _mm == null:
		_mm = MultiMesh.new()
		_mm.transform_format = MultiMesh.TRANSFORM_3D
		_mm.use_custom_data = true
		InstanceBuffers.prepare(_mm)
		_mm.instance_count = most
		_buf.resize(most * 16)
		_mmi = MultiMeshInstance3D.new()
		_mmi.name = "Boxes"
		_mmi.multimesh = _mm
		_mmi.material_override = Models.material()
		_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(_mmi)
	if _look == null:
		if _carton == null:
			_carton = box_mesh()
		_look = _carton
	if _mm.mesh != _look:
		_mm.mesh = _look
	_mmi.visible = true
	_dirty = true


func _write() -> void:
	var box := AABB(boxes[0].at, Vector3.ZERO)
	_buf.fill(0.0)
	for i in boxes.size():
		var b := boxes[i]
		var o := i * 16
		var bas := b.turn * Basis.from_scale(b.size)
		for r in 3:
			_buf[o + r * 4] = bas.x[r]
			_buf[o + r * 4 + 1] = bas.y[r]
			_buf[o + r * 4 + 2] = bas.z[r]
			_buf[o + r * 4 + 3] = b.at[r]
		_buf[o + 12] = b.paint.r
		_buf[o + 13] = b.paint.g
		_buf[o + 14] = b.paint.b
		_buf[o + 15] = 2.0
		box = box.expand(b.at)
	InstanceBuffers.send(_mm.get_rid(), _buf)
	_mm.custom_aabb = box.grow(1.0)


## `mesh`, standing on its foot and `size` big, as a pile wants it: 1 m a side round its middle.
static func unit(mesh: ArrayMesh, size: Vector3) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.append_from(mesh, 0, Transform3D(Basis.from_scale(Vector3.ONE / size), Vector3(0, -0.5, 0)))
	return st.commit()


## A unit carton: the instance's paint, a strip of bright tape over the top and round the ends, a label.
static func box_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	Models.box(st, Vector3.ZERO, Vector3.ONE, Color.WHITE, Models.PAINT)
	Models.box(st, Vector3.ZERO, Vector3(1.02, 1.02, 0.2), Color("#ffd23f"))
	Models.box(st, Vector3(0.22, 0.0, 0.3), Vector3(0.36, 1.02, 0.28), Color("#f6f3ea"))
	return st.commit()
