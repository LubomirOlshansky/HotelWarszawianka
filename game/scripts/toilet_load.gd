extends RefCounted
## How twelve portable toilets stand on an open trailer: numbers only (F 2026-12-26;
## docs/plans/2026-12-26-toilet-truck.md). Each is a damped spring that leans against the truck's push and goes over the side
## past FALL. There is no chance in it: the same drive gives the same result, and a player who brakes before the bend keeps
## them all. Drawn and brought back by toilet_crew.gd.

const COUNT := 12
## The gold one, the star's: the last, and the loosest.
const GOLD := 11
## A steady push of TIP (m/s²) times its LOOSE brings a toilet to FALL (radians), where it goes over. Full lock at any speed
## is about 14 m/s²: held, it empties half the trailer; a quick change of lane at 90 km/h throws nobody.
const TIP := 9.4
const FALL := 0.42
const LOOSE: Array[float] = [1.55, 1.47, 1.39, 1.32, 1.25, 1.19, 1.13, 1.07, 1.01, 0.96, 0.91, 0.86]
## The spring that brings it upright (1/s², 1/s).
const K := 38.0
const C := 6.5
## How much of the push counts: sideways all of it, braking and pulling away less, or five fell off at every start.
const BRAKE := 0.3
const PULL := 0.25
## A truck that crawls is safe: turning on the spot, backing out of a corner or touching a kerb pushes as hard as a fast
## bend, and a play test lost all six at 10 km/h. So the push counts CRAWL of itself up to SLOW.x m/s and in full from
## SLOW.y. After a crash the speed before it counts: it is forgotten at FORGET m/s².
const CRAWL := 0.35
const SLOW := Vector2(4.0, 8.0)
const FORGET := 12.0
## The push comes through the truck's own springs (1/s). A crash takes one frame: it is felt as no more than MOST (m/s²), and
## goes on until its speed is used up, CARRY of it at most (m/s), so that it is the same at any frame rate.
const SOFT := 14.0
const MOST := 25.0
const CARRY := 6.0
## One that has just landed in its place can't go over for so long (s): its landing would begin the next fall.
const HOLD := 2.0
const HELD := 0.8
## Over a bump (`hop`) all of them fly up at so many m/s, under so much gravity (m/s²), each a little later than the one in
## front. In the air nothing holds them: the push counts AFLOAT times, so a truck that turns lands them beside their places.
const HOP_V := 7.0
const HOP_G := 13.0
const HOP_EACH := 0.035
const AFLOAT := 1.9
## A rough bump throws them outwards at so much (radians/s): the loose ones go over.
const OUTWARD := 5.0
## A jolt (`jolt`) dies away at this rate (m/s² each s).
const BUMP_FADES := 22.0
## The spring is worked out in steps of this (s), so that the frame rate changes nothing.
const STEP := 1.0 / 120.0

## Per place: how it leans (radians: to the truck's right, to its back), how fast that changes, whether it stands there,
## and for how long it still can't fall (s).
var lean := PackedVector2Array()
var aboard: Array[bool] = []
## How high each is over the boards (m).
var high := PackedFloat32Array()
## How many have landed since `landed` was last read.
var landed := 0
var _v := PackedVector2Array()
var _up := PackedFloat32Array()
var _late := PackedFloat32Array()
var _hold := PackedFloat32Array()
var _push := Vector2.ZERO
var _carry := Vector3.ZERO
var _pace := 0.0
var _rest := 0.0
var _clock := 0.0
var _bump := Vector3.ZERO


func _init() -> void:
	reset()


func reset() -> void:
	lean.resize(COUNT)
	_v.resize(COUNT)
	_hold.resize(COUNT)
	aboard.resize(COUNT)
	high.resize(COUNT)
	_up.resize(COUNT)
	_late.resize(COUNT)
	aboard.fill(true)
	settle()
	_clock = 0.0


## Everybody upright and still: the truck was put somewhere, not driven there.
func settle() -> void:
	lean.fill(Vector2.ZERO)
	_v.fill(Vector2.ZERO)
	_hold.fill(HOLD)
	high.fill(0.0)
	_up.fill(0.0)
	_late.fill(-1.0)
	landed = 0
	_push = Vector2.ZERO
	_carry = Vector3.ZERO
	_pace = 0.0
	_rest = 0.0
	_bump = Vector3.ZERO


## The truck ran into something light: it bucks for a moment by `push` (as in `step`) at whatever speed.
func jolt(push: Vector3) -> void:
	_bump = push


## The truck has gone over a bump: everybody flies up. Whoever is still in the air doesn't fly twice. `rough`: the second bump
## in a row, at speed, which also throws them outwards.
func hop(rough := false) -> void:
	for i in COUNT:
		if rough and aboard[i]:
			_v[i].x += (1.0 if i % 2 == 0 else -1.0) * OUTWARD / LOOSE[i]
		if aboard[i] and high[i] <= 0.0 and _up[i] == 0.0:
			_late[i] = HOP_EACH * (i / 2)


## Nobody goes over for so long (s): the last braking belongs to the show, not to the player.
func hold_all(seconds: float) -> void:
	for i in COUNT:
		_hold[i] = maxf(_hold[i], seconds)


## `push`: the truck's own acceleration in its frame (x: right, z: back; m/s²), `speed` in m/s. Returns who goes over.
func step(dt: float, push: Vector3, speed: float) -> PackedInt32Array:
	var over := PackedInt32Array()
	if dt <= 0.0:
		return over
	_carry += push * dt
	push = (_carry / dt).limit_length(MOST)
	_carry = (_carry - push * dt).limit_length(CARRY)
	_pace = maxf(speed, _pace - FORGET * dt)
	var want := Vector2(push.x, push.z * (BRAKE if push.z > 0.0 else PULL)) * lerpf(CRAWL, 1.0, smoothstep(SLOW.x, SLOW.y, _pace))
	want += Vector2(_bump.x, _bump.z)
	_bump = _bump.move_toward(Vector3.ZERO, BUMP_FADES * dt)
	_rest += dt
	while _rest >= STEP:
		_rest -= STEP
		_clock += STEP
		_push = _push.lerp(want, 1.0 - exp(-SOFT * STEP))
		for i in COUNT:
			if not aboard[i]:
				continue
			_fly(i)
			var felt := _push * (AFLOAT if high[i] > 0.0 else 1.0)
			_v[i] += ((-felt * (FALL / (TIP * LOOSE[i])) - lean[i]) * K - _v[i] * C) * STEP
			# The road's own shaking: never enough for a fall.
			_v[i] += Vector2(sin(_clock * 11.0 + i * 1.7), cos(_clock * 9.0 + i)) * 0.25 * STEP * clampf(speed / 8.0, 0.0, 1.0)
			lean[i] += _v[i] * STEP
			if _hold[i] > 0.0:
				_hold[i] -= STEP
				lean[i] = lean[i].limit_length(FALL * HELD)
			elif lean[i].length() > FALL:
				aboard[i] = false
				over.append(i)
	return over


func _fly(i: int) -> void:
	if _late[i] >= 0.0:
		_late[i] -= STEP
		if _late[i] < 0.0:
			_up[i] = HOP_V * (0.88 + 0.12 * LOOSE[i])
			high[i] = 0.001
	if high[i] > 0.0:
		_up[i] -= HOP_G * STEP
		high[i] += _up[i] * STEP
		if high[i] <= 0.0:
			high[i] = 0.0
			_up[i] = 0.0
			landed += 1


## Back in its place, still swinging from the leap.
func land(i: int) -> void:
	aboard[i] = true
	high[i] = 0.0
	_up[i] = 0.0
	_late[i] = -1.0
	lean[i] = Vector2.ZERO
	_v[i] = Vector2(0.9 if i % 2 == 0 else -0.9, -0.6)
	_hold[i] = HOLD


func count() -> int:
	return aboard.count(true)


## The one nearest to going over: 0 upright, 1 over the side.
func worst() -> float:
	var most := 0.0
	for i in COUNT:
		if aboard[i]:
			most = maxf(most, lean[i].length() / FALL)
	return most
