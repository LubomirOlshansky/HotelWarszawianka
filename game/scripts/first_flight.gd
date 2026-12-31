extends RefCounted
## The first flight (F 2026-12-24, docs/plans/2026-12-24-first-flight.md; since 2026-12-26 it is the way home
## from the Palm): Kebabulo takes the player back to Kemal's in his helicopter. It heads there by itself at about half speed; the thumb turns it
## as in normal flight, inside a corridor read from the roof grid at take-off, so the tallest towers
## (Złota 44, Varso) stand beside the player and are never climbed; near Kemal's it lands by itself.
##
## heli.gd asks `guide` for the wanted direction once a step (`Heli.guide`); this never moves the
## helicopter. tajny_klient.gd owns it: it starts the flight, says the lines and opens Kemal's window.

const Heli := preload("res://scripts/heli.gd")

## m/s: hands off, the thumb up, the thumb down. Never less: a player who does nothing still arrives.
const SPEED := 22.0
const FAST := 28.0
const SLOW := 15.0
## The take-off: this slow (m/s) until it is over the roofs it may fly over, for at most RISE_MAX s.
const RISE := 3.0
const RISE_MAX := 6.0
## The height held over the ground, and the roofs the corridor may lead over (m over the ground).
const HEIGHT := 75.0
const LOW_ROOF := 60.0
## Hands off it steers for the corridor's middle this far ahead (m).
const LOOK := 120.0
## The thumb's furthest course off the way to Kemal's, and how fast the course turns (rad, rad/s).
const LEAN := deg_to_rad(35.0)
const TURN := deg_to_rad(60.0)
## The corridor: a slice every SLICE m of the way, the roofs read every CELL m to REACH m on each side,
## each read a square of READ m round the point (so nothing between two reads is missed); the room
## kept on one side of its middle is at most ROOM m.
const SLICE := 25.0
const CELL := 10.0
const REACH := 200.0
const READ := 18.0
const ROOM := 70.0
## The middle may move this many cells from one slice to the next.
const SHIFT := 1
## An edge may come in this much from one slice to the next (m): 31 degrees off the way, inside LEAN.
const CLOSES := 15.0
## What a cell under a tall roof costs the middle's search, against 1 a metre off the straight line.
const BLOCKED := 100000.0
## The thumb is held inside the corridor this far ahead (m).
const HOLD_AT := [25.0, 50.0, 75.0]
## The game takes over this far (m, flat) from the landing place; touch does nothing from there.
const TAKE_OVER := 65.0
## Closer than this and slower than this the descent goes straight down.
const OVER_IT := 4.0
const STILL := 3.0
## The approach sinks to this height over the ground, never nearer than Heli.LIFT_CLEAR over a roof on the way.
const APPROACH := 28.0

enum Leg {OFF, FLY, LAND}

var leg := Leg.OFF
var heli: Heli
## The places to come down on, the best first (Kemal's kerb, then along it), and the one tried now.
var spots: Array[Vector3] = []
var tries := 0
## For the play stats: seconds flown, seconds with a thumb on, when the first touch came (-1: never).
var flown_s := 0.0
var steered_s := 0.0
var first_touch := -1.0
## How far along the way (0..1).
var progress := 0.0

var _from := Vector2.ZERO
var _along := Vector2.RIGHT
var _right := Vector2.DOWN
var _length := 1.0
## Per slice: x the corridor's left edge, y its right one, z its middle (m right of the straight line),
## w the lowest height over the ground that clears it (HEIGHT unless the way itself is under a tower).
var _room: Array[Vector4] = []
## The course now, radians to the right of the straight line.
var _course := 0.0


## The helicopter `h` is in the air over `from`: fly it to the first of `places`.
func start(h: Heli, places: Array[Vector3]) -> void:
	heli = h
	spots = places
	tries = 0
	flown_s = 0.0
	steered_s = 0.0
	first_touch = -1.0
	progress = 0.0
	_from = Vector2(h.global_position.x, h.global_position.z)
	var to := Vector2(places[0].x, places[0].z) - _from
	_length = maxf(to.length(), 1.0)
	_along = to / _length
	_right = Vector2(-_along.y, _along.x)
	_read_room()
	_course = 0.0
	leg = Leg.FLY
	h.alt_target = _room[0].w
	h.auto_lift = false  # the corridor keeps it off the towers; the lift would carry the player over them
	h.guide = guide


## The helicopter is the player's (or the garage's) again.
func stop() -> void:
	if leg == Leg.OFF:
		return
	leg = Leg.OFF
	if is_instance_valid(heli):
		heli.auto_lift = true
		heli.guide = Callable()


func flying() -> bool:
	return leg != Leg.OFF


## heli.gd, at the top of its step: the wanted direction (world, 1 = full speed) for the thumb `stick`
## (x right, y down).
func guide(stick: Vector2, dt: float) -> Vector3:
	flown_s += dt
	var p := Vector2(heli.global_position.x, heli.global_position.z)
	if leg == Leg.FLY:
		if p.distance_to(_spot()) <= TAKE_OVER or (p - _from).dot(_along) >= _length:
			leg = Leg.LAND
	if leg == Leg.LAND:
		return _land(p)
	if stick != Vector2.ZERO:
		steered_s += dt
		if first_touch < 0.0:
			first_touch = flown_s
	return _fly(p, stick, dt)


func _fly(p: Vector2, stick: Vector2, dt: float) -> Vector3:
	var s := (p - _from).dot(_along)
	var x := (p - _from).dot(_right)
	progress = clampf(s / _length, 0.0, 1.0)
	var want := atan2(_at(s + LOOK).z - x, LOOK)
	if stick.x != 0.0:
		want = stick.x * LEAN
	# Inside the corridor whatever the thumb says: the course that would cross an edge is bent back.
	var least := -INF
	var most := INF
	for ahead: float in HOLD_AT:
		var room := _at(s + ahead)
		least = maxf(least, atan2(room.x - x, ahead))
		most = minf(most, atan2(room.y - x, ahead))
	want = clampf(want, least, most) if least <= most else (least + most) * 0.5
	_course = move_toward(_course, want, TURN * dt)
	heli.alt_target = maxf(_at(s).w, maxf(_at(s + SLICE * 2.0).w, _at(s + SLICE * 4.0).w))
	var speed := SPEED
	if stick.y < 0.0:
		speed = lerpf(SPEED, FAST, -stick.y)
	elif stick.y > 0.0:
		speed = lerpf(SPEED, SLOW, stick.y)
	if heli.above_ground < LOW_ROOF and flown_s < RISE_MAX:
		speed = RISE  # straight up between the houses, the nose coming round to the way
	var way := _along * cos(_course) + _right * sin(_course)
	return Vector3(way.x, 0.0, way.y) * (speed / Heli.MAX_SPEED)


## The last metres: over the place, sinking on the way in, then straight down. main.gd refuses a touchdown
## where the car can't stand and lifts it off again: the next place is tried.
func _land(p: Vector2) -> Vector3:
	progress = 1.0
	if heli.landing:
		return Vector3.ZERO
	var to := _spot() - p
	var d := to.length()
	if d < OVER_IT and heli.speed() < STILL:
		heli.landing = true
		tries += 1
		return Vector3.ZERO
	var ground: float = heli.ground_height.call(p.x, p.y)
	var clear := ground + APPROACH
	var step := 0.0
	while step <= d:
		var q := p + to * (step / maxf(d, 0.001))
		clear = maxf(clear, float(heli.top_height.call(q.x, q.y, Heli.RADIUS + 2.0)) + Heli.LIFT_CLEAR)
		step += 6.0
	heli.alt_target = clear - ground
	if d < 0.5:
		return Vector3.ZERO
	return Vector3(to.x, 0.0, to.y) / d * clampf(d * 0.9, 1.0, SPEED) / Heli.MAX_SPEED


func _spot() -> Vector2:
	var at := spots[tries % spots.size()]
	return Vector2(at.x, at.z)


## The corridor `s` metres along the way.
func _at(s: float) -> Vector4:
	var k := clampf(s / SLICE, 0.0, _room.size() - 1.0)
	var i := int(k)
	return _room[i].lerp(_room[mini(i + 1, _room.size() - 1)], k - i)


## Reads the roofs once and lays the corridor: the cheapest line of low cells from here to Kemal's
## (the straight one where it is free), then the low room on each side of it.
func _read_room() -> void:
	var slices := int(ceilf(_length / SLICE)) + 1
	var side := int(REACH / CELL)
	var wide := side * 2 + 1
	var tops: Array[PackedFloat32Array] = []
	var cost := PackedFloat32Array()
	cost.resize(wide)
	var came: Array[PackedInt32Array] = []
	for i in slices:
		var mid := _from + _along * minf(i * SLICE, _length)
		var row := PackedFloat32Array()
		var next := PackedFloat32Array()
		var back := PackedInt32Array()
		for j in wide:
			var q := mid + _right * ((j - side) * CELL)
			var top := float(heli.tallest_near.call(q.x, q.y, READ)) - float(heli.ground_height.call(q.x, q.y))
			row.append(top)
			var best := INF
			var from := j
			if i == 0:
				best = 0.0 if j == side else INF
			else:
				for m in range(maxi(j - SHIFT, 0), mini(j + SHIFT, wide - 1) + 1):
					var c := cost[m] + absf(m - j) * CELL
					if c < best:
						best = c
						from = m
			next.append(best + absf(j - side) * CELL + (BLOCKED if top > LOW_ROOF else 0.0))
			back.append(from)
		tops.append(row)
		came.append(back)
		cost = next
	_room.resize(slices)
	var j := side
	for i in range(slices - 1, -1, -1):
		var row := tops[i]
		var left := j
		var right := j
		while left > 0 and (j - left) * CELL < ROOM and row[left - 1] <= LOW_ROOF:
			left -= 1
		while right < wide - 1 and (right - j) * CELL < ROOM and row[right + 1] <= LOW_ROOF:
			right += 1
		var a := (left - side) * CELL
		var b := (right - side) * CELL
		if i < slices - 1:
			# It closes on a tower ahead no faster than the helicopter can turn away from it.
			a = maxf(a, _room[i + 1].x - CLOSES)
			b = minf(b, _room[i + 1].y + CLOSES)
		_room[i] = Vector4(a, b, (a + b) * 0.5, maxf(HEIGHT, row[j] + HEIGHT - LOW_ROOF))
		j = came[i][j]
