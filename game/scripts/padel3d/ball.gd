## Fixed-step swept sphere shared by the match, stroke planner and validation.
extends RefCounted

const RADIUS: float = 0.0335
const MASS: float = 0.058
const INERTIA: float = 0.55 * MASS * RADIUS * RADIUS
const TICK: float = 1.0 / 120.0
const SUBSTEP: float = TICK / 2.0
const NET_HEIGHT: float = 0.88
const TAPE_RADIUS: float = 0.012
const HALF_WIDTH: float = 5.0
const HALF_LENGTH: float = 10.0
const AIR: float = 0.5 * 1.21 * PI * RADIUS * RADIUS / MASS
const DRAG: float = 0.507
const SPIN_DECAY: float = 0.023
const SEAM: float = 0.00065
const CLEARANCE: float = 0.00001
const FREE: float = 2.0

var position: Vector3
var velocity: Vector3
var spin: Vector3
var escaped: bool = false


## Copy all state that can affect the next integration.
func copy() -> RefCounted:
	var result := new()
	result.position = position
	result.velocity = velocity
	result.spin = spin
	result.escaped = escaped
	return result


## Load the nine recorded quantities, also useful when resuming a prediction.
func load_sample(sample: Dictionary) -> void:
	position = Vector3(sample.x, sample.y, sample.z)
	velocity = Vector3(sample.vx, sample.vy, sample.vz)
	spin = Vector3(sample.wx, sample.wy, sample.wz)
	escaped = false


## Midpoint evaluation keeps drag and Magnus stable at both rally and smash speeds.
static func acceleration(v: Vector3, w: Vector3) -> Vector3:
	var speed: float = v.length()
	if speed < 0.0001:
		return Vector3(0.0, -9.81, 0.0)
	var cross: Vector3 = w.cross(v)
	var ratio: float = RADIUS * cross.length() / (speed * speed)
	var lift: float = ratio / (0.981 + 2.022 * ratio)
	return Vector3(0.0, -9.81, 0.0) + AIR * speed * (
		-DRAG * v + lift * speed * cross.normalized())


static func midpoint_acceleration(v: Vector3, w: Vector3, dt: float) -> Vector3:
	return acceleration(v + acceleration(v, w) * (0.5 * dt), w)


## Resolve a normal impulse and a slipping or gripping spherical contact patch.
func _impulse(normal: Vector3, restitution: float, friction: float, grip: float = 0.0) -> float:
	var normal_speed: float = -velocity.dot(normal)
	var arm: Vector3 = -RADIUS * normal
	var patch: Vector3 = velocity + spin.cross(arm)
	var tangent: Vector3 = patch - patch.dot(normal) * normal
	var slip: float = tangent.length()
	var normal_change: float = maxf(normal_speed, 0.0) * (1.0 + restitution)
	var tangent_change: float = minf(slip / (1.0 + MASS * RADIUS * RADIUS / INERTIA),
		friction * normal_change)
	var impulse: Vector3 = -tangent.normalized() * tangent_change
	velocity += normal * normal_change + impulse - tangent * grip
	spin += arm.cross(impulse) * (MASS / INERTIA)
	return slip


static func _plane(from: float, delta: float, boundary: float) -> float:
	if delta <= 0.0 or from + delta < boundary:
		return FREE
	return clampf((boundary - from) / delta, 0.0, 1.0)


## Swept sphere against a rounded line segment, including both exposed endpoints.
static func _edge(p: Vector3, d: Vector3, a: Vector3, b: Vector3, radius: float) -> Vector4:
	var axis: Vector3 = b - a
	var length: float = axis.length()
	axis /= length
	var offset: Vector3 = p - a
	var t: float = _sphere_time(offset.slide(axis), d.slide(axis), radius)
	if t <= 1.0:
		var along: float = (offset + d * t).dot(axis)
		if along >= 0.0 and along <= length:
			var n: Vector3 = (offset + d * t - axis * along).normalized()
			return Vector4(n.x, n.y, n.z, t)
	t = _sphere_time(p - a, d, radius)
	var centre: Vector3 = a
	var end_t: float = _sphere_time(p - b, d, radius)
	if end_t < t:
		t = end_t
		centre = b
	var n: Vector3 = (p + d * t - centre).normalized()
	return Vector4(n.x, n.y, n.z, t)


static func _sphere_time(offset: Vector3, d: Vector3, radius: float) -> float:
	var approach: float = offset.dot(d)
	if approach >= 0.0:
		return FREE
	var a: float = d.length_squared()
	var c: float = offset.length_squared() - radius * radius
	var discriminant: float = approach * approach - a * c
	if discriminant < 0.0:
		return FREE
	return maxf(0.0, (-approach - sqrt(discriminant)) / a)


static func _collision(fraction: float, kind: StringName, normal: Vector3,
		tape: bool = false) -> Dictionary:
	return {"fraction": fraction, "type": kind, "normal": normal, "tape": tape}


## Side glass steps from three metres in the last two metres to two in the next two.
static func _wall(p: Vector3, d: Vector3, axis: int) -> Dictionary:
	var wall: float = HALF_WIDTH if axis == 0 else HALF_LENGTH
	var other: int = 2 - axis
	var side: float = signf(d[axis])
	if absf(p[axis]) > wall + RADIUS or absf(p[axis] + d[axis]) < wall - RADIUS:
		return {}
	var fraction: float = _plane(p[axis] * side, d[axis] * side, wall - RADIUS)
	var at: Vector3 = p + d * minf(fraction, 1.0)
	var across: float = absf(at[other])
	var wire_top: float = 4.0 if axis == 2 or across >= 8.0 else 3.0
	if fraction <= 1.0 and at.y <= wire_top and across <= (HALF_LENGTH if axis == 0 else HALF_WIDTH):
		var glass_top: float = 3.0
		if axis == 0:
			glass_top = 3.0 if across >= 8.0 - CLEARANCE else (2.0 if across >= 6.0 else 0.0)
		var normal := Vector3.ZERO
		normal[axis] = -side
		return _collision(fraction, &"glass" if at.y <= glass_top else &"fence", normal)
	# Top rails and the exposed vertical edge at the side-wall height step.
	if maxf(p.y, p.y + d.y) < 3.0 - RADIUS or minf(p.y, p.y + d.y) > 4.0 + RADIUS:
		return {}
	var best := Vector4(0.0, 0.0, 0.0, FREE)
	if axis == 2:
		var z: float = signf(p.z) * wall
		best = _edge(p, d, Vector3(-5.0, 4.0, z), Vector3(5.0, 4.0, z), RADIUS)
	else:
		var x: float = signf(p.x) * wall
		best = _edge(p, d, Vector3(x, 3.0, -8.0), Vector3(x, 3.0, 8.0), RADIUS)
		for end: float in [-1.0, 1.0]:
			var rail: Vector4 = _edge(p, d, Vector3(x, 4.0, 8.0 * end),
				Vector3(x, 4.0, 10.0 * end), RADIUS)
			if rail.w < best.w:
				best = rail
			var edge: Vector4 = _edge(p, d, Vector3(x, 3.0, 8.0 * end),
				Vector3(x, 4.0, 8.0 * end), RADIUS)
			if edge.w < best.w:
				best = edge
	if best.w <= 1.0:
		return _collision(best.w, &"fence", Vector3(best.x, best.y, best.z))
	return {}


static func _net(p: Vector3, d: Vector3) -> Dictionary:
	if minf(absf(p.z), absf(p.z + d.z)) > RADIUS + TAPE_RADIUS and p.z * (p.z + d.z) > 0.0:
		return {}
	if minf(p.y, p.y + d.y) > NET_HEIGHT + TAPE_RADIUS + RADIUS:
		return {}
	var cable: Vector4 = _edge(p, d, Vector3(-5.0, NET_HEIGHT, 0.0),
		Vector3(5.0, NET_HEIGHT, 0.0), RADIUS + TAPE_RADIUS)
	var side: float = -signf(d.z)
	var fraction: float = _plane(-p.z * side, -d.z * side, -RADIUS)
	var at: Vector3 = p + d * minf(fraction, 1.0)
	if p.z * side >= 0.0 and fraction <= 1.0 and fraction < cable.w 			and at.y <= NET_HEIGHT and absf(at.x) <= HALF_WIDTH:
		return _collision(fraction, &"net", Vector3(0.0, 0.0, side))
	if cable.w <= 1.0:
		return _collision(cable.w, &"net", Vector3(cable.x, cable.y, cable.z), true)
	return {}


## Returns contact events in time order. Seeded wire scatter preserves rebound speed.
func advance(seed_value: int = 0) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	for sub: int in range(2):
		var left: float = SUBSTEP
		for impact: int in range(8):
			var a: Vector3 = midpoint_acceleration(velocity, spin, left)
			if position.y <= RADIUS + CLEARANCE and absf(velocity.y) < 0.12:
				position.y = RADIUS
				velocity.y = 0.0
				a.y = 0.0
			# Treat gentle mesh contact as a constraint while lift presses into it.
			if absf(absf(position.z) - RADIUS) <= 2.0 * CLEARANCE and absf(velocity.z) < 0.08 \
					and position.y < NET_HEIGHT - TAPE_RADIUS and a.z * position.z < 0.0 \
					and absf(position.x) <= HALF_WIDTH:
				velocity.z = 0.0
				a.z = 0.0
			var chord: Vector3 = (velocity + a * (0.5 * left)) * left
			var floor_time: float = _plane(-position.y, -chord.y, -RADIUS)
			var hit: Dictionary = {}
			var corner: Dictionary = {}
			if not escaped:
				hit = _wall(position, chord, 0)
				var end: Dictionary = _wall(position, chord, 2)
				if not end.is_empty():
					if not hit.is_empty() and hit.type == &"glass" and end.type == &"glass" 							and absf(float(end.fraction) - float(hit.fraction)) * chord.length() <= SEAM:
						corner = end
					elif end.fraction < hit.get("fraction", FREE):
						hit = end
				var net: Dictionary = _net(position, chord)
				if not net.is_empty() and net.fraction < hit.get("fraction", FREE):
					hit = net
					corner = {}
			if floor_time <= 1.0 and (floor_time - float(hit.get("fraction", FREE))) * chord.length() <= SEAM:
				hit = _collision(floor_time, &"floor", Vector3.UP)
				corner = {}
			var fraction: float = float(hit.get("fraction", 1.0))
			var elapsed: float = left * fraction
			position += chord * fraction
			velocity += a * elapsed
			spin *= exp(-SPIN_DECAY * elapsed)
			left -= elapsed
			var time: float = (sub * SUBSTEP + SUBSTEP - left) / TICK
			if not escaped and (absf(position.x) > HALF_WIDTH + RADIUS or absf(position.z) > HALF_LENGTH + RADIUS):
				escaped = true
				events.append({"type": &"out", "position": position, "time": time,
					"normal": Vector3.ZERO, "speed": velocity.length(), "slip": 0.0, "tape": false})
			if hit.is_empty():
				break
			if hit.type == &"floor":
				position.y = RADIUS
			if corner.is_empty():
				_resolve(hit, time, seed_value, events)
				position += Vector3(hit.normal) * CLEARANCE
			else:
				var prior_v: Vector3 = velocity
				var prior_w: Vector3 = spin
				_resolve(hit, time, seed_value, events)
				_resolve(corner, time, seed_value, events)
				var first_v: Vector3 = velocity
				var first_w: Vector3 = spin
				velocity = prior_v
				spin = prior_w
				_surface(corner, seed_value)
				_surface(hit, seed_value)
				velocity = (velocity + first_v) * 0.5
				spin = (spin + first_w) * 0.5
				position += (Vector3(hit.normal) + Vector3(corner.normal)) * CLEARANCE
			if left < 0.0000001:
				break
	return events


func _resolve(hit: Dictionary, time: float, seed_value: int, events: Array[Dictionary]) -> void:
	var normal: Vector3 = hit.normal
	var speed: float = maxf(0.0, -velocity.dot(normal))
	var slip: float = _surface(hit, seed_value)
	events.append({"type": hit.type, "position": position, "normal": normal, "speed": speed,
		"slip": slip, "time": time, "tape": hit.tape, "rebound_speed": velocity.length()})


func _surface(hit: Dictionary, seed_value: int) -> float:
	var normal: Vector3 = hit.normal
	var speed: float = maxf(0.0, -velocity.dot(normal))
	match hit.type:
		&"floor":
			var slip: float = _impulse(normal, clampf(0.814 - 0.0083 * speed, 0.60, 0.809), 0.40)
			if velocity.y < 0.12:
				velocity.y = 0.0
			return slip
		&"glass":
			return _impulse(normal, clampf(0.807 - 0.005 * speed, 0.61, 0.81), 0.0613)
		&"fence":
			var slip: float = _impulse(normal, 0.655, 0.19)
			var cell: Vector3i = Vector3i((position * 20.0).floor())
			var key: int = hash([seed_value, cell])
			var angle: float = (float(key & 255) / 255.0 - 0.5) * 0.16
			velocity = velocity.rotated(Vector3.UP, angle)
			var tangent: Vector3 = normal.cross(Vector3.UP).normalized()
			if tangent.length_squared() > 0.0:
				velocity = velocity.rotated(tangent, (float((key >> 8) & 255) / 255.0 - 0.5) * 0.16)
			if velocity.dot(normal) < 0.0:
				velocity = velocity.bounce(normal)
			return slip
		&"net":
			if hit.tape:
				return _impulse(normal, 0.178, 0.25, 0.081)
			return _impulse(normal, 0.034, 0.25, 0.44)
	return 0.0
