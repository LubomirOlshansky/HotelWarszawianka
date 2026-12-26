extends RefCounted
## The low chase camera follows the hull slowly in height and looks down the next bend.
## eye_view.gd owns the projection, tier distance and the return to the city lens.

const BACK := 8.2
const UP := 3.6
const DOWN := 10.0
const LOOK := 0.9
const LIMIT := 16.0
const ROLL := 1.5

var height := INF
var turn := 0.0
var lens := 56.0


func pose(at: Vector3, heading: float, next: Vector2, steering: float, boost: bool, dt: float) -> Transform3D:
	height = at.y if absf(height - at.y) > 4.0 else lerpf(height, at.y, 1.0 - exp(-3.0 * dt))
	turn = lerpf(turn, steering, 1.0 - exp(-5.0 * dt))
	lens = move_toward(lens, 64.0 if boost else 56.0, 22.0 * dt)
	var forward := Vector3(sin(heading), 0.0, cos(heading))
	var look := heading + clampf(wrapf(atan2(next.x, next.y) - heading, -PI, PI), -deg_to_rad(LIMIT), deg_to_rad(LIMIT))
	var basis := Basis.from_euler(Vector3(-deg_to_rad(DOWN), look + PI, deg_to_rad(ROLL) * turn))
	at.y = height + UP
	return Transform3D(basis, at - forward * BACK)
