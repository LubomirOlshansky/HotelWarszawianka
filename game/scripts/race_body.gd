extends RefCounted
## How a racer's body moves on its wheels in a closed race (F 2026-12-26): it rolls out of a bend, dives on the brakes, squats on the
## gas and points its nose a little into the bend. The traffic slides its cars along a line like beads; from
## behind, that is what one looks at. Only the drawn body moves, its signal lamps with it: the collider and the drive don't know.
## closed_race.gd steps one for each rival it draws.

## Roll (rad) a m/s2 sideways, at most; dive and squat a m/s2 along, at most; the nose into the bend.
const ROLL := 0.0042
const ROLL_MOST := 0.065
const PITCH := 0.0032
const PITCH_MOST := 0.035
const NOSE := 0.007
const NOSE_MOST := 0.11
## What it feels of a touch or a step in the line (m/s2), and how fast it follows (1/s).
const FEEL := 20.0
const FOLLOW := 7.0
## Its signal lamps (race_signals.gd) are this big: seen from right behind too, where the usual ones stand off the body as blocks.
const LAMP_SCALE := 0.85

var _yaw := NAN
var _side := 0.0
var _along := 0.0


## Where the indicators of a car `size` sit: inside its corners, the rear ones above its tail lamps.
static func lamps(size: Vector3) -> Dictionary:
	var at := Vector3(size.x * 0.5 - 0.17, minf(size.y * 0.42, 0.8), size.z * 0.5)
	return {"front_turn": Vector3(at.x, at.y, -at.z), "rear_turn": Vector3(at.x, at.y + 0.22, at.z), "side_turn": Vector3(size.x * 0.5 - 0.01, at.y + 0.12, -at.z * 0.35)}


## The body of Driver `d`, its half width `half` m, `wobble` its yaw from a mistake (race_signals.gd), after `dt` s.
func pose(d, half: float, wobble: float, dt: float) -> Transform3D:
	var turned: float = 0.0 if is_nan(_yaw) else angle_difference(_yaw, d.yaw)
	_yaw = d.yaw
	var share := minf(FOLLOW * dt, 1.0)
	_side = lerpf(_side, clampf(turned / maxf(dt, 0.001) * d.v, -FEEL, FEEL), share)
	_along = lerpf(_along, clampf(d.accel_now, -FEEL, FEEL), share)
	var roll := clampf(-_side * ROLL, -ROLL_MOST, ROLL_MOST)
	var basis := Basis.from_euler(Vector3(clampf(_along * PITCH, -PITCH_MOST, PITCH_MOST),
			clampf(_side * NOSE, -NOSE_MOST, NOSE_MOST) + wobble, roll))
	# (Up by what the low side would sink into the road.)
	return Transform3D(basis, Vector3(0.0, absf(roll) * half * 0.6, 0.0))
