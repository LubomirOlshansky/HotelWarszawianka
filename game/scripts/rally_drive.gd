extends RefCounted
## How a rally car drives in our rally (rally.gd; docs/plans/2026-12-25-rally-stage.md "Handling"): it slides by
## itself when it is steered hard, holds the slide while the gas is on, and comes straight when the steering is let go.
## Pure numbers, no scene: car.gd `_step` asks `step` for the way the nose and the car go while `car.rally` is set, and
## does its walls, heights and looks as ever. The next step starts from what the walls left.
##
## The nose turns by the steering. The car's own way turns after the nose no faster than the tyres let it (GRIP over the
## speed), so a nose that turns faster than that slides the tail out; past SLIDE_MOST the nose waits for the car. In a
## slide the gas still pulls along the nose while the tyres scrub speed off, and the two meet at about 9 m/s: full lock
## with full gas is a circle of about 5 m round, which is what a barrel asks for, with nothing to balance.
## The brake held while steering is the handbrake: the tail comes round sooner and further.

## Top speed (m/s), the gas' pull (m/s²), the brake, and what rolling costs with neither.
const TOP := 27.0
const PULL := 10.0
const BRAKE := 13.0
const COAST := 2.0
## The most the nose turns (rad/s), and the share of it that speed leaves: TURN_V / speed.
const TURN := 2.7
const TURN_V := 36.0
## The nose takes the turn asked for after this long (s).
const TURN_LAG := 0.07
## The sideways pull of the tyres (m/s²), and how soon the car follows a small angle of the nose (1/s).
const GRIP := 15.5
const FOLLOW := 7.0
## The nose stands off the way by this at most (rad).
const SLIDE_MOST := deg_to_rad(46.0)
## What a slide costs: this share of the speed a second, times how far sideways it goes.
const SCRUB := 0.98
## Steering let go: the nose comes back to the way at this rate (1/s).
const ALIGN := 3.4
## The handbrake: steering at least this much with the brake on; its grip, its angle, its braking.
const HAND_STEER := 0.35
const HAND_GRIP := 9.5
const HAND_MOST := deg_to_rad(78.0)
const HAND_BRAKE := 6.5
const HAND_TURN := 1.25
## Under this speed (m/s) it is an ordinary car: it goes where the nose points.
const CRAWL := 3.0
const CRAWL_TURN := 2.2
const CRAWL_GRIP := 10.0
const REVERSE := 6.0
## A slide worth the name (rad): the fans' and the tyres' sounds' measure.
const SLIDING := deg_to_rad(15.0)

## The nose's turn rate (rad/s, to the left +), kept between the steps.
var yaw_rate := 0.0
## After `step`: the angle of the nose off the way (rad, to the left +), and whether the handbrake is on.
var slip := 0.0
var hand := false
## After `step`: the car's velocity on the ground.
var vel := Vector2.ZERO


func reset() -> void:
	yaw_rate = 0.0
	slip = 0.0
	hand = false
	vel = Vector2.ZERO


## One step from `heading` (a node's yaw) and velocity `v` with the steering (-1 .. 1, left +), the gas and the brake.
## Returns the new heading; the velocity is `vel`.
func step(heading: float, v: Vector2, steer: float, gas: float, brake: bool, dt: float) -> float:
	var speed := v.length()
	var nose := ahead(heading)
	if speed < CRAWL or v.dot(nose) < 0.0:
		return _crawl(heading, v, steer, gas, brake, dt)
	hand = brake and absf(steer) > HAND_STEER
	var way := atan2(-v.x, -v.y)
	slip = wrapf(heading - way, -PI, PI)
	var grip := HAND_GRIP if hand else GRIP
	var most := HAND_MOST if hand else SLIDE_MOST
	var path_most := grip / speed
	# The nose: what the steering asks, and back to the way by as much as the steering is let go.
	var want := steer * minf(TURN, TURN_V / speed) * (HAND_TURN if hand else 1.0)
	want -= slip * ALIGN * (1.0 - absf(steer))
	# At the most of its angle it turns only as fast as the way does.
	var room := (most - absf(slip)) * 6.0
	if want * slip > 0.0 and absf(want) > path_most + room:
		want = signf(want) * maxf(path_most + room, 0.0)
	yaw_rate = lerpf(yaw_rate, want, 1.0 - exp(-dt / TURN_LAG))
	heading += yaw_rate * dt
	slip = wrapf(heading - way, -PI, PI)
	# The way: after the nose, as fast as the tyres let it.
	way += clampf(slip * FOLLOW, -path_most, path_most) * dt
	slip = wrapf(heading - way, -PI, PI)
	# The speed.
	speed -= speed * SCRUB * absf(sin(slip)) * dt
	if brake:
		speed = maxf(speed - (HAND_BRAKE if hand else BRAKE) * dt, 0.0)
	elif gas > 0.0:
		speed += PULL * gas * maxf(1.0 - pow(speed / TOP, 2.0), 0.0) * cos(slip) * dt
	else:
		speed = maxf(speed - COAST * dt, 0.0)
	vel = ahead(way) * speed
	return heading


func _crawl(heading: float, v: Vector2, steer: float, gas: float, brake: bool, dt: float) -> float:
	hand = false
	var nose := ahead(heading)
	var along := v.dot(nose)
	var turn := steer * CRAWL_TURN * clampf(absf(along) / CRAWL + gas * 0.5, 0.0, 1.0) * (-1.0 if along < -0.3 else 1.0)
	yaw_rate = lerpf(yaw_rate, turn, 1.0 - exp(-dt / TURN_LAG))
	var across := v - nose * along
	heading += yaw_rate * dt
	nose = ahead(heading)
	if brake:
		along = move_toward(along, -REVERSE if along < 0.5 else 0.0, (BRAKE if along > 0.5 else PULL * 0.6) * dt)
	elif gas > 0.0:
		along += PULL * gas * dt
	else:
		along = move_toward(along, 0.0, COAST * 2.0 * dt)
	vel = nose * along + across * exp(-CRAWL_GRIP * dt)
	slip = 0.0 if vel.length() < 1.0 or along < 0.0 else wrapf(heading - atan2(-vel.x, -vel.y), -PI, PI)
	return heading


## The way a node turned `heading` looks, on the ground (x, z).
static func ahead(heading: float) -> Vector2:
	return Vector2(-sin(heading), -cos(heading))
