extends RefCounted
## Picture offsets sampled on the physics clock, so both halves of an interpolated
## kick are removed and a render frame spanning several ticks keeps each impulse.

const KICK_TIME := 0.30
const UNSTICK_TIME := 0.50
const KERB_STEP := 0.03
const KERB_LIMIT := 0.16
const GRADE_TRAVEL := 0.02
const GRADE_MATCH := 0.015
const HEIGHT_RATE := 9.0
const BOUNCE_SHARE := 0.25
const FOV_RATE := 18.0

var fov := INF
var _tick := -1
var _chassis := Transform3D.IDENTITY
var _kicks := 0
var _unsticks := 0
var _grade := Vector2.ZERO
var _next_grade := Vector2.INF
var _turns: Array[Vector3] = []  ## tick, yaw change in radians, easing time
var _kerb := 0.0
var _step := 0.0
var _bounce := 0.0
var _next_bounce := 0.0


func reset() -> void:
	fov = INF
	_tick = -1
	_turns.clear()
	_grade = Vector2.ZERO
	_next_grade = Vector2.INF
	_kerb = 0.0
	_step = 0.0


## The callback before each physics step supplies the completed tick, even
## when its pose will never be rendered on its own.
func sample(tick: int, chassis: Transform3D, kicks: int, unsticks: int, bounce: float, steering: float, period: float) -> void:
	if tick <= _tick:
		return
	if _tick < 0:
		_bounce = bounce
		_next_bounce = bounce
	else:
		if kicks != _kicks or unsticks != _unsticks:
			var yaw := angle_difference(_chassis.basis.get_euler().y, chassis.basis.get_euler().y)
			_turns.append(Vector3(tick, yaw - steering, UNSTICK_TIME if unsticks != _unsticks else KICK_TIME))
		var decay := exp(-HEIGHT_RATE * period * (tick - _tick))
		_kerb = (_kerb - _step) * decay
		_bounce = lerpf(_next_bounce, _bounce, decay)
		var shift := chassis.origin - _chassis.origin
		var ground := Vector2(shift.x, shift.z)
		var distance := ground.length_squared()
		var grade := ground * (shift.y / distance) if distance > GRADE_TRAVEL * GRADE_TRAVEL else Vector2.INF
		var rise := shift.y - ground.dot(_grade)
		# A second matching step establishes a new grade, including a steep
		# ramp whose first tick looked like a kerb. A lone step keeps the old grade.
		var matching := grade != Vector2.INF and _next_grade != Vector2.INF and absf(shift.y - ground.dot(_next_grade)) <= GRADE_MATCH
		_step = 0.0
		if absf(rise) > KERB_STEP and not matching:
			_step = _kerb - clampf(_kerb - rise, -KERB_LIMIT, KERB_LIMIT)
			_next_grade = grade
		else:
			_next_grade = Vector2.INF
			if grade != Vector2.INF:
				_grade = grade
	_tick = tick
	_chassis = chassis
	_kicks = kicks
	_unsticks = unsticks
	_next_bounce = bounce


## Keep the sprung axes and turn about the chassis origin. On a grade the
## chassis passes through directly, while the bounce has its own small response.
func pose(body: Transform3D, chassis: Transform3D, bounce: float, fraction: float, period: float) -> Transform3D:
	var yaw := 0.0
	while not _turns.is_empty() and (_tick - _turns[0].x + fraction) * period >= _turns[0].z:
		_turns.pop_front()
	for turn in _turns:
		var ticks := _tick - turn.x + fraction
		yaw += turn.y * (smoothstep(0.0, turn.z, ticks * period) - minf(ticks, 1.0))
	var axes := Basis(Vector3.UP, yaw)
	var elapsed := fraction * period
	var decay := exp(-HEIGHT_RATE * elapsed)
	var height := (_kerb - _step) * decay + _step * (1.0 - fraction)
	height += BOUNCE_SHARE * lerpf(_next_bounce, _bounce, decay) - bounce
	return Transform3D(axes * body.basis, chassis.origin + axes * (body.origin - chassis.origin) + Vector3.UP * height)


func zoom(target: float, dt: float) -> float:
	fov = target if fov == INF else move_toward(fov, target, FOV_RATE * dt)
	return fov
