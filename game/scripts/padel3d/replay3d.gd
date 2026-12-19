extends RefCounted
## Remembers how a rally looked, and shows it again: thirty pictures a second of every athlete's bones,
## the ball at sixty, and the sounds. Playing it back poses the same athletes, so a replay is the rally
## itself and can be wound to any moment at no cost. The last finished point and the longest rally of
## the match are kept; the rest is forgotten.

const Athlete := preload("res://scripts/padel3d/athlete.gd")

const STEP := 1.0 / 30.0
const BALL_STEP := 1.0 / 60.0
## Longer rallies keep their last part.
const MOST := 40.0

class Take extends RefCounted:
	var bodies := PackedFloat32Array()
	var ball := PackedVector3Array()
	## [seconds, kind, what, position, speed]
	var sounds: Array[Array] = []
	var seconds := 0.0
	var hits := 0

	func length() -> float:
		return maxf(0.0, ball.size() * BALL_STEP - BALL_STEP)


var now := Take.new()
var last: Take
var best: Take

var _size := 0
var _t := 0.0
var _body_at := 0.0
var _ball_at := 0.0
var _ball_was := Vector3.ZERO


func setup(athletes: Array[Athlete]) -> void:
	_size = 0
	for a in athletes:
		_size += a.pose_size()


## A new rally begins.
func start() -> void:
	now = Take.new()
	_t = 0.0
	_body_at = 0.0
	_ball_at = 0.0


## After the picture of this frame is posed; `ball` is where it was drawn.
func keep(dt: float, athletes: Array[Athlete], ball: Vector3) -> void:
	var was := _t
	_t += dt
	# At 30 frames a second two ball places fall in one frame: the first lies between two pictures.
	if now.ball.is_empty() or _ball_was.distance_to(ball) > 1.5:
		_ball_was = ball
	while _ball_at <= _t:
		now.ball.append(_ball_was.lerp(ball, clampf((_ball_at - was) / maxf(dt, 0.0001), 0.0, 1.0)))
		_ball_at += BALL_STEP
	_ball_was = ball
	while _body_at <= _t:
		for a in athletes:
			a.save_pose(now.bodies)
		_body_at += STEP
	if now.length() > MOST:
		# Drop the oldest second.
		now.ball = now.ball.slice(60)
		now.bodies = now.bodies.slice(30 * _size)
		_t -= 1.0
		_ball_at -= 1.0
		_body_at -= 1.0
		for s in now.sounds:
			s[0] -= 1.0
		while not now.sounds.is_empty() and float(now.sounds[0][0]) < 0.0:
			now.sounds.remove_at(0)


func heard(kind: StringName, what: StringName, at: Vector3, speed: float) -> void:
	now.sounds.append([_t, kind, what, at, speed])


## The point is over: this rally is the last one, and maybe the best.
func finish(hits: int) -> void:
	now.hits = hits
	last = now
	if best == null or hits > best.hits:
		best = now


func forget() -> void:
	now = Take.new()
	last = null
	best = null


## Poses the athletes as they were `t` seconds into `take` and returns the ball.
func show(take: Take, t: float, athletes: Array[Athlete]) -> Vector3:
	var frames := take.bodies.size() / maxi(_size, 1)
	var f := clampf(t / STEP, 0.0, maxf(frames - 1.001, 0.0))
	var i := int(f)
	var from := i * _size
	var to := mini(i + 1, frames - 1) * _size
	for a in athletes:
		a.load_pose(take.bodies, from, to, f - i)
		from += a.pose_size()
		to += a.pose_size()
	var g := clampf(t / BALL_STEP, 0.0, maxf(take.ball.size() - 1.001, 0.0))
	var k := int(g)
	var a0 := take.ball[k]
	var a1 := take.ball[mini(k + 1, take.ball.size() - 1)]
	return a0 if a0.distance_to(a1) > 1.5 else a0.lerp(a1, g - k)
