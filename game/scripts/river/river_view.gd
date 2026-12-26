extends RefCounted
## Chase the hull at a steady waterline height. Only the large jumps lift the lens.
## eye_view.gd owns the projection, tier distance and the return to the city lens.

const BACK := 10.5
const UP := 4.6
const DOWN := 11.0
const LOOK := 0.9
const LIMIT := 16.0

var turn := 0.0
var lens := 56.0
var pullback := 0.0
var rise := 0.0


func pose(at: Vector3, heading: float, next: Vector2, steering: float, boost: bool, jump: float,
		dt: float, aspect: float) -> Transform3D:
	var follow := 1.0 - exp(-7.0 * dt)
	var limit := minf(deg_to_rad(LIMIT), atan(tan(deg_to_rad(lens * 0.5)) * minf(aspect, 1.0) * 0.36))
	var bend := clampf(wrapf(atan2(next.x, next.y) - heading, -PI, PI), -limit, limit)
	turn = lerpf(turn, bend, follow)
	lens = move_toward(lens, 65.0 if boost else 56.0, 24.0 * dt)
	pullback = lerpf(pullback, 2.4 if boost else 0.0, follow)
	rise = lerpf(rise, jump * 0.72, 1.0 - exp(-12.0 * dt))
	var forward := Vector3(sin(heading), 0.0, cos(heading))
	var basis := Basis.from_euler(Vector3(-deg_to_rad(DOWN), heading + turn + PI, deg_to_rad(steering)))
	at.y += UP + rise
	return Transform3D(basis, at - forward * (BACK + pullback))
