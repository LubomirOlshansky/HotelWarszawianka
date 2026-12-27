## Athlete state, release buffer and acceleration shared by humans and AI.
extends RefCounted

const Ball := preload("res://scripts/padel3d/ball.gd")
const Stroke := preload("res://scripts/padel3d/stroke.gd")
const TOP_SPEED: float = 4.2
const BRAKING: float = 31.5
const ACCELERATION: float = 16.8
const BUFFER_TICKS: int = 58
const STICK_DEADZONE_SQUARED: float = 0.0144

var position: Vector2
var velocity: Vector2
var effort: float = 0.0
var stick: Vector2
var movement_assist: float = 1.0
var aim_assist: float = 1.0
var seq: int = -1
var releases: Array[Dictionary] = []
var recovery_until: int = 0


func top_speed(scale_factor: float) -> float:
	return TOP_SPEED * scale_factor * (1.0 - 0.13 * effort)


## Project the current stick briefly, then estimate the assisted run from that state.
func arrival_time(target: Vector2, side: int, human: bool, speed: float, available: float,
		tolerance: float) -> float:
	var start: Vector2 = position
	var motion: Vector2 = velocity
	var elapsed: float = 0.0
	if human and stick.length_squared() >= STICK_DEADZONE_SQUARED:
		elapsed = minf(available, 12.0 * Ball.TICK)
		var desired: Vector2 = stick * speed
		var rate: float = BRAKING if desired.dot(motion) < motion.length_squared() else ACCELERATION
		var transition: float = motion.distance_to(desired) / rate
		var blend: float = minf(elapsed, transition)
		var steered: Vector2 = motion.move_toward(desired, rate * blend)
		start += (motion + steered) * (0.5 * blend) + steered * (elapsed - blend)
		start = start.clamp(Vector2(-4.74, minf(0.38 * side, 9.4 * side)),
			Vector2(4.74, maxf(0.38 * side, 9.4 * side)))
		motion = steered
		if elapsed >= available:
			return elapsed if target.distance_to(start) <= tolerance else INF
	if human:
		speed *= movement_assist
	var delta: Vector2 = target - start
	var length: float = delta.length()
	if length <= tolerance:
		return elapsed
	var direction: Vector2 = delta / length
	var forward: float = motion.dot(direction)
	if speed <= 0.001:
		var coast: float = clampf(available - elapsed, 0.0, motion.length() / BRAKING)
		var rest: Vector2 = start + motion.normalized() * (motion.length() * coast - 0.5 * BRAKING * coast * coast)
		return elapsed + coast if target.distance_to(rest) <= tolerance else INF
	var distance: float = length - tolerance
	if forward < 0.0:
		elapsed -= forward / BRAKING
		distance += forward * forward / (2.0 * BRAKING)
		forward = 0.0
	elif forward > speed:
		var slowing: float = (forward - speed) / BRAKING
		var closing: float = (forward + speed) * 0.5 * slowing
		if distance <= closing:
			return elapsed + (forward - sqrt(forward * forward - 2.0 * BRAKING * distance)) / BRAKING
		elapsed += slowing
		distance -= closing
		forward = speed
	# Lateral motion must also be redirected before the player can settle in the slot.
	elapsed += (motion - direction * motion.dot(direction)).length() / (2.0 * BRAKING)
	var ramp: float = maxf(0.0, speed - forward) / ACCELERATION
	var ramp_distance: float = (forward + speed) * 0.5 * ramp
	if distance <= ramp_distance:
		return elapsed + (sqrt(forward * forward + 2.0 * ACCELERATION * distance) - forward) / ACCELERATION
	return elapsed + ramp + (distance - ramp_distance) / maxf(speed, forward)


## A new sequence number queues a release. Held controls alone only steer.
func input(command: Dictionary, tick: int, queue_release: bool = true) -> void:
	stick = Vector2(command.get("stick_x", stick.x), command.get("stick_z", stick.y)).limit_length()
	movement_assist = clampf(float(command.get("movement_assist", movement_assist)), 0.0, 1.0)
	aim_assist = clampf(float(command.get("aim_assist", aim_assist)), 0.0, 1.0)
	var next_seq: int = int(command.get("seq", seq))
	if next_seq <= seq:
		return
	seq = next_seq
	if not queue_release:
		return
	var shot: StringName = StringName(command.get("shot", &"drive"))
	if not Stroke.KINDS.has(shot):
		shot = &"drive"
	if releases.size() == 8:
		releases.pop_front()
	releases.append({"tick": tick, "seq": seq, "shot": shot,
		"aim": clampf(float(command.get("aim_x", 0.0)), -1.0, 1.0),
		"depth": clampf(float(command.get("depth", 0.5)), 0.0, 1.0),
		"power": clampf(float(command.get("power", 0.55)), 0.0, 1.0), "petarda": bool(command.get("petarda", false))})


func expire_releases(tick: int) -> void:
	while not releases.is_empty() and tick - int(releases[0].tick) > BUFFER_TICKS:
		releases.pop_front()


## The oldest still-playable release. Presentation can read it without changing the queue.
func valid_release(tick: int) -> Dictionary:
	for release: Dictionary in releases:
		if tick - int(release.tick) <= BUFFER_TICKS:
			return release
	return {}


## Use a stopping-distance cap so small target corrections do not overshoot.
func move(side: int, target: Vector2, human: bool, speed_scale: float = 1.0) -> void:
	var delta: Vector2 = target - position
	var speed: float = top_speed(speed_scale)
	var desired: Vector2 = delta.normalized() * minf(speed,
		sqrt(2.0 * BRAKING * maxf(0.0, delta.length() - 0.018)))
	if human:
		desired *= movement_assist
		if stick.length_squared() >= STICK_DEADZONE_SQUARED:
			desired = stick * speed
	var slowing: bool = desired.dot(velocity) < velocity.length_squared()
	velocity = velocity.move_toward(desired, (BRAKING if slowing else ACCELERATION) * Ball.TICK)
	position += velocity * Ball.TICK
	position.x = clampf(position.x, -4.74, 4.74)
	position.y = side * clampf(position.y * side, 0.38, 9.40)
	var workload: float = minf(1.0, velocity.length_squared() / (TOP_SPEED * TOP_SPEED))
	effort = clampf(effort + (0.32 * workload - 0.13 * (1.0 - workload)) * Ball.TICK, 0.0, 1.0)


func copy() -> RefCounted:
	var result := new()
	result.position = position
	result.velocity = velocity
	result.effort = effort
	result.stick = stick
	result.movement_assist = movement_assist
	result.aim_assist = aim_assist
	result.seq = seq
	result.releases.assign(releases.duplicate(true))
	result.recovery_until = recovery_until
	return result
