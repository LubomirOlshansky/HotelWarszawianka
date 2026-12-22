## Plans an outgoing shot and applies a bounded impulse at racket contact.
extends RefCounted

const Ball := preload("res://scripts/padel3d/ball.gd")
const KINDS: Array[StringName] = [&"drive", &"lob", &"slice", &"drop", &"smash", &"bandeja", &"vibora"]
const RACKET_MASS: float = 0.290
const RACKET_RESTITUTION: float = 0.57
const BRUSH_FRICTION: float = 0.46
## Absolute timing error below which a release is clean.
const CLEAN := 0.34


static func is_clean(timing: float) -> bool:
	return absf(timing) < CLEAN


## How much faster than the reference a match with a person plays its flat strokes. Lobs, drops and
## serves keep their flight, and the timing window is counted in ticks before contact, so it keeps
## its length however fast the ball comes.
const TEMPO: float = 1.15
const TEMPO_KINDS: Array[StringName] = [&"drive", &"volley", &"slice", &"bandeja", &"vibora"]


## Overhead commands fall back to a playable stroke below shoulder height.
static func kind_for(request: StringName, height: float, bounced: bool) -> StringName:
	if request == &"lob" or request == &"drop" or request == &"slice":
		return request
	if height >= 1.55:
		return request if request == &"bandeja" or request == &"vibora" else &"smash"
	if request == &"bandeja" or request == &"vibora":
		return &"slice"
	return &"drive" if bounced else &"volley"


## Mode-independent sweet spot for a buffered release. A positive timing error is late.
static func timing_for(lead: int, height: float, bounced: bool) -> float:
	var best: int = 21 if height >= 1.55 else (17 if bounced else 14)
	return clampf(float(best - lead) / (20.0 if lead < best else 28.0), -1.0, 1.0)


## The nearest and the farthest each stroke can be asked to land, in metres from the net.
const DEPTHS: Dictionary = {&"drive": [4.65, 9.0], &"volley": [5.85, 9.05], &"drop": [1.65, 4.40], &"lob": [6.9, 9.5],
	&"smash": [4.35, 8.15], &"slice": [5.55, 9.25], &"bandeja": [5.55, 9.25], &"vibora": [5.55, 9.25]}
const AIM_WIDTH: float = 4.3


## Convert normalized court controls to a world-space landing request.
static func target_for(kind: StringName, side: int, aim: float, depth: float) -> Vector2:
	var reach: Array = DEPTHS.get(kind, DEPTHS[&"drive"])
	return Vector2(side * AIM_WIDTH * aim, -side * lerpf(float(reach[0]), float(reach[1]), depth))


## The depth control that lands a stroke this far from the net.
static func depth_for(kind: StringName, metres: float) -> float:
	var reach: Array = DEPTHS.get(kind, DEPTHS[&"drive"])
	return inverse_lerp(float(reach[0]), float(reach[1]), metres)


## A fixed horizon lets the solver correct for drag and lift before the hit.
static func _flight(p: Vector3, v: Vector3, w: Vector3, time: float, net_fraction: float) -> Vector4:
	var dt: float = time / 16.0
	var net_height: float = INF
	for index: int in range(16):
		var a: Vector3 = Ball.midpoint_acceleration(v, w, dt)
		var chord: Vector3 = (v + a * (0.5 * dt)) * dt
		if p.z * (p.z + chord.z) <= 0.0 and absf(chord.z) > 0.00001:
			net_height = p.y - chord.y * p.z / chord.z
		p += chord
		v += a * dt
		w *= exp(-Ball.SPIN_DECAY * dt)
	if not is_finite(net_height):
		net_height = p.y + net_fraction
	return Vector4(p.x, p.y, p.z, net_height)


## Where a serve asked for like this is meant to land.
static func serve_target(side: int, box: int, aim: float, depth: float, power: float) -> Vector2:
	return Vector2(-side * box * (2.43 - 1.815 * aim - 0.025 * (power - 0.62)),
		-side * (5.562 + 2.344 * (depth - 0.69) - 0.064 * (power - 0.62)))


## A dropped serve uses a diagonal target and a controlled, sliced swing.
static func serve(ball: Ball, side: int, box: int, aim: float, depth: float, power: float) -> void:
	var pace_control: float = power - 0.62
	var depth_control: float = depth - 0.69
	var spot: Vector2 = serve_target(side, box, aim, depth, power)
	var goal := Vector3(spot.x, Ball.RADIUS, spot.y)
	var delta: Vector3 = goal - ball.position
	# The shallow arc gives net clearance. Deep, wide serves at low power take longer.
	var arc_ticks: float = 108.1 - 5.9 * depth_control + 1.8 * pace_control + 3.0 * maxf(0.0, -depth_control)
	var pace: float = 16.22 + 7.83 * pace_control
	var time: float = maxf(arc_ticks * Ball.TICK, Vector2(delta.x, delta.z).length() / pace)
	# Spin is an axial vector, so reflecting the service box also flips its handedness.
	var brush := Vector3(
		side * (54.8 + 39.4 * pace_control + 1.8 * aim),
		box * (35.8 + 26.1 * pace_control + 0.64 * depth_control),
		side * box * (-14.85 - 11.6 * pace_control + (6.7 + 5.7 * pace_control) * aim + 2.1 * depth_control))
	var planned: Vector3 = delta / time + Vector3.UP * (4.905 * time)
	for correction: int in range(5):
		var result: Vector4 = _flight(ball.position, planned, brush, time, 0.0)
		planned += (goal - Vector3(result.x, result.y, result.z)) / time
	_impulse(ball, planned, brush, Vector3.ZERO, delta.normalized(), power, 0.0, 0.0, 0.0)


## Return the actual face pose and impulse for the animation and replay.
static func strike(ball: Ball, kind: StringName, target: Vector2, side: int, hand: int,
		power: float, quality: float, timing: float, stretch: float, player_velocity: Vector2,
		seed_value: int, face_error: Vector2 = Vector2.ZERO, tempo: float = 1.0) -> Dictionary:
	var p: Vector3 = ball.position
	var pace: float = lerpf(11.0, 19.0, power)
	var brush: float = -90.0
	var sidespin: float = 22.0
	var loft: float = 0.58
	var net_margin: float = 0.15
	match kind:
		&"serve":
			pace = lerpf(13.0, 19.0, power)
			brush = 25.0
			loft = 0.52
		&"volley":
			pace = lerpf(13.3, 15.7, power)
			brush = 30.0 + 26.0 * power
			loft = 0.54
		&"slice":
			pace = lerpf(12.0, 19.5, power)
			brush = 58.0 + 90.0 * power
			sidespin = 55.0
			loft = 0.48
		&"lob":
			pace = lerpf(11.0, 8.0, power)
			brush = 15.0 + 15.0 * power
			loft = lerpf(1.48, 2.15, power)
			net_margin = 0.45
		&"drop":
			pace = lerpf(7.5, 11.8, power)
			brush = 55.0 + 65.0 * power
			loft = 0.46
		&"smash":
			pace = lerpf(23.0, 41.0, power)
			brush = -100.0 - 125.0 * power
			loft = 0.30
		&"bandeja":
			pace = lerpf(16.0, 27.0, power)
			brush = 63.0 + 42.0 * power
			sidespin = 65.0
		&"vibora":
			pace = lerpf(18.5, 31.0, power)
			brush = 47.0 + 40.0 * power
			sidespin = 140.0
	var jitter: float = float(hash([seed_value, hand]) & 1023) / 511.5 - 1.0
	var offset_x: float = hand * (timing * 0.039 + jitter * (1.0 - quality) * 0.039)
	var offset_y: float = stretch * 0.043 + absf(timing) * 0.014

	var timing_yaw: float = timing * (0.26 + 0.15 * absf(timing))
	if kind == &"drop":
		timing_yaw *= 0.63
	var goal := Vector3(target.x + side * (hand * timing_yaw + offset_x * 0.65),
		Ball.RADIUS, target.y)
	var timing_depth: float = timing * (0.09 + 0.27 * maxf(0.0, timing))
	if kind == &"volley":
		timing_depth += 0.28 * timing * timing
	elif kind == &"drop":
		timing_depth *= 0.1
	goal.z += side * (timing_depth + (1.0 - quality) * 0.26)
	var delta: Vector3 = goal - p
	var flat := Vector3(delta.x, 0.0, delta.z)
	var along: Vector3 = flat.normalized()
	var spin_goal: Vector3 = along.cross(Vector3.UP) * brush + Vector3.UP * hand * sidespin
	var run: Vector3 = Vector3(player_velocity.x, 0.0, player_velocity.y)
	pace = maxf(3.0, pace * (0.94 + 0.06 * quality - 0.13 * stretch) + 0.24 * run.dot(along))
	# A drive from the back is hit harder than one at the net; a volley is punched at any range.
	if kind == &"drive":
		pace *= clampf(1.0 + 0.042 * (flat.length() - 10.2), 0.95, 1.25)
	elif kind == &"volley":
		pace *= 1.13
	if kind in TEMPO_KINDS:
		pace *= tempo
	var time: float = maxf(0.20, flat.length() / (pace * 0.92))
	if kind == &"lob":
		time = maxf(time, loft - 0.095 * p.y)
	var net_fraction: float = clampf(-p.z / delta.z, 0.05, 0.95) if absf(delta.z) > 0.001 else 0.5
	var planned := Vector3.ZERO
	for attempt: int in range(5):
		planned = delta / time + Vector3.UP * (4.905 * time)
		var result := Vector4.ZERO
		for correction: int in range(4):
			result = _flight(p, planned, spin_goal, time, net_fraction)
			planned += (goal - Vector3(result.x, result.y, result.z)) / time
		if result.w >= Ball.NET_HEIGHT + Ball.RADIUS + net_margin:
			break
		var required: float = sqrt(maxf(0.0,
			(Ball.NET_HEIGHT + Ball.RADIUS + net_margin - lerpf(p.y, goal.y, net_fraction)) /
			(4.905 * net_fraction * (1.0 - net_fraction))))
		time = maxf(time + 0.06, required + 0.02)
	planned.y = minf(planned.y, flat.length() / time * loft)
	if not face_error.is_zero_approx() and not along.is_zero_approx():
		planned = planned.rotated(Vector3.UP, face_error.x).rotated(along.cross(Vector3.UP).normalized(), face_error.y)

	return _impulse(ball, planned, spin_goal, run, along, power, stretch, offset_x, offset_y)


## Convert intended velocity and spin into a bounded normal and brush impulse.
static func _impulse(ball: Ball, planned: Vector3, spin_goal: Vector3, run: Vector3, along: Vector3,
		power: float, stretch: float, offset_x: float, offset_y: float) -> Dictionary:
	var incoming: Vector3 = ball.velocity
	var effective_mass: float = 1.0 / (1.0 / RACKET_MASS +
		offset_x * offset_x / 0.0028 + offset_y * offset_y / 0.0052)
	var dv: Vector3 = planned - incoming
	var normal: Vector3 = dv.normalized() if dv.length_squared() > 0.000001 else along
	var tangential: Vector3 = Vector3.ZERO
	for iteration: int in range(4):
		tangential = normal.cross(spin_goal - ball.spin) * (Ball.INERTIA / (Ball.MASS * Ball.RADIUS))
		normal = (dv - tangential).normalized()
	var normal_gain: float = maxf(0.0, dv.dot(normal))
	var mass_factor: float = (1.0 + RACKET_RESTITUTION) * effective_mass / (effective_mass + Ball.MASS)
	var racket_normal_speed: float = incoming.dot(normal) + normal_gain / mass_factor
	var swing_limit: float = lerpf(24.0, 38.0, power) * (1.0 - 0.20 * stretch)
	racket_normal_speed = minf(racket_normal_speed, swing_limit + run.dot(normal))
	normal_gain = maxf(0.0, (racket_normal_speed - incoming.dot(normal)) * mass_factor)
	tangential = tangential.slide(normal).limit_length(BRUSH_FRICTION * normal_gain)
	var arm: Vector3 = -normal * Ball.RADIUS
	var racket_velocity: Vector3 = normal * racket_normal_speed + (incoming + ball.spin.cross(arm)).slide(normal) + tangential * (
		1.0 + Ball.MASS / effective_mass + Ball.MASS * Ball.RADIUS * Ball.RADIUS / Ball.INERTIA)
	ball.velocity += normal * normal_gain + tangential
	ball.spin += arm.cross(tangential) * (Ball.MASS / Ball.INERTIA)
	return {"normal": normal, "velocity": racket_velocity, "offset_x": offset_x, "offset_y": offset_y,
		"offset": Vector2(offset_x, offset_y).length() / 0.10,
		"effective_mass": effective_mass, "impulse": normal_gain * Ball.MASS}
