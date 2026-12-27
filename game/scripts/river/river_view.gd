extends RefCounted
## Low and close behind the hull, so it jumps against the skyline and the quay flies past at eye height.
## eye_view.gd owns the projection, tier distance and the return to the city lens.

const BACK := 8.4
const UP := 3.3
const DOWN := 7.5
## Seconds of course the lens looks into, and how far it may turn from the bow.
const LOOK := 0.65
const LIMIT := 13.0
const LENS := 58.0
const LENS_BOOST := 70.0
## The share of the hull's height the camera follows, slowly: the rest is the jump one sees.
const HEAVE := 0.42

var turn := 0.0
var lens := LENS
var pullback := 0.0
var height := 0.0
var heading := NAN
var lean := 0.0
var dip := 0.0
var _shake := 0.0
var _clock := 0.0


## A landing or a knock: metres a second of it.
func jolt(hard: float) -> void:
	dip = maxf(dip, clampf(hard * 0.035, 0.0, 0.34))
	_shake = maxf(_shake, clampf(hard * 0.05, 0.0, 0.5))


## `at`: the hull on the still water. `lift`: how high it rides over it. `travel`: the way it moves.
func pose(at: Vector3, yaw: float, travel: Vector2, next: Vector2, steering: float, boost: bool, lift: float,
		dt: float, aspect: float, opening := 0.0) -> Transform3D:
	_clock += dt
	var follow := 1.0 - exp(-7.0 * dt)
	var moving := yaw + wrapf(atan2(travel.x, travel.y) - yaw, -PI, PI) * 0.45 if travel.length_squared() > 25.0 else yaw
	heading = moving if is_nan(heading) else heading + wrapf(moving - heading, -PI, PI) * (1.0 - exp(-10.0 * dt))
	var limit := minf(deg_to_rad(LIMIT), atan(tan(deg_to_rad(lens * 0.5)) * minf(aspect, 1.0) * 0.36))
	turn = lerpf(turn, clampf(wrapf(atan2(next.x, next.y) - heading, -PI, PI), -limit, limit), follow)
	lens = lerpf(lens, LENS_BOOST if boost else LENS, 1.0 - exp(-(6.0 if boost else 3.0) * dt))
	pullback = lerpf(pullback, 1.3 if boost else 0.0, follow)
	# A high jump would leave the picture: past two metres the lens goes up with it, and never falls far behind.
	var rise := lift * HEAVE + maxf(0.0, lift - 2.0) * (0.95 - HEAVE)
	height = maxf(lerpf(height, rise, 1.0 - exp(-(11.0 if rise > height and lift > 1.6 else 5.0) * dt)), lift - 3.1)
	lean = lerpf(lean, steering * 2.6, 1.0 - exp(-5.0 * dt))
	dip *= exp(-9.0 * dt)
	_shake *= exp(-6.0 * dt)
	var forward := Vector3(sin(heading), 0.0, cos(heading))
	var buzz := Vector2(sin(_clock * 61.0), sin(_clock * 47.0 + 1.0)) * (_shake + (0.05 if boost else 0.0)) * 0.09
	var basis := Basis.from_euler(Vector3(-deg_to_rad(DOWN), heading + turn + PI, deg_to_rad(lean)))
	at.y += UP + height - dip
	# While the count runs the lens comes down to the boat from behind the field.
	var early := smoothstep(0.0, 1.0, opening)
	at.y += 1.7 * early
	return Transform3D(basis, at - forward * (BACK + pullback + 4.5 * early) + basis * Vector3(buzz.x + 3.0 * early, buzz.y, 0.0))
