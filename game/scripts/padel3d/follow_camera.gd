extends RefCounted
## Padel match framing fitted to recorded court projections. Poses are in court metres.

enum View { FOLLOW, BROADCAST, COMPETITIVE }

const RESPONSE_RATE: float = 9.4
const FOLLOW_EYE: Vector3 = Vector3(0.0, 4.97, 15.82)
const FOLLOW_AIM: Vector3 = Vector3(0.0, 0.35, 2.45)

var view: View = View.FOLLOW
var eye: Vector3 = FOLLOW_EYE
## Set to +1.0 or -1.0. Reflect the filtered pose so it stays behind the watched end.
var end: float = 1.0:
	set(value):
		if value != end:
			eye.z = -eye.z
			_aim.z = -_aim.z
		end = value

var _aim: Vector3 = FOLLOW_AIM
var _cut_pending: bool = true


## Snap to the next pose when switching sides or cutting to a new shot.
func cut() -> void:
	_cut_pending = true


## Filter the eye and aim separately so the camera stays level as it tracks play.
func step(dt: float, player: Vector3, ball: Vector3) -> void:
	var lob_height: float = maxf(ball.y - 2.0, 0.0)
	var target_eye: Vector3
	var target_aim: Vector3
	match view:
		View.BROADCAST:
			target_eye = Vector3(5.58, 8.35, 17.24 * end)
			target_aim = Vector3(0.14 * ball.x, 0.23 + 0.24 * lob_height, 2.90 * end + 0.11 * ball.z)
		View.COMPETITIVE:
			target_eye = Vector3(0.0, 10.36, 16.54 * end)
			target_aim = Vector3(0.0, 0.25 + 0.14 * lob_height, 2.38 * end)
		_:
			var retreat: float = clampf(player.z * end - 6.0, 0.0, 3.0)
			target_eye = Vector3(
				0.48 * player.x + 0.068 * ball.x,
				FOLLOW_EYE.y + 0.17 * lob_height,
				(FOLLOW_EYE.z + 0.19 * retreat + 0.12 * lob_height) * end)
			target_aim = Vector3(
				0.265 * player.x + 0.073 * ball.x,
				FOLLOW_AIM.y + 0.215 * lob_height,
				FOLLOW_AIM.z * end + 0.03 * ball.z)

	if _cut_pending:
		eye = target_eye
		_aim = target_aim
		_cut_pending = false
		return

	# The exponential composes over any subdivision of dt for a held target.
	var weight: float = 1.0 - exp(-RESPONSE_RATE * maxf(dt, 0.0))
	eye = eye.lerp(target_eye, weight)
	_aim = _aim.lerp(target_aim, weight)


## Aim Godot's local -Z axis at the filtered target with world Y as up.
func transform() -> Transform3D:
	return Transform3D(Basis.looking_at(_aim - eye), eye)


## Return the view's vertical field of view in degrees.
func fov() -> float:
	match view:
		View.BROADCAST:
			return 44.0
		View.COMPETITIVE:
			return 47.0
		_:
			return 43.8
