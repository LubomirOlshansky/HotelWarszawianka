extends RefCounted
## Race craft: how the rivals of a closed race fight one another and the player for places (F 2026-12-24,
## "work on the intelligence of these AI rivals"; docs/design/race-craft.md). traffic.gd drives a racer along
## its racing line and knows the road by its lanes; on a course of one-lane streets nobody could ever pass
## (18 bench races, not one change of the lead). Here the road is as wide as it is: each car has a
## place along the lap and across it, looks at the cars round it, and picks where across the road to drive.
##
## - it tucks in behind the car ahead (the tow makes it faster), pulls out to the side with room, for the
##   inside of the next bend first, holds that side, and gives up when the gap closes;
## - with a car on its tail it covers that side, once before each bend, and never moves into a car beside it;
## - pressed for long it makes more mistakes (traffic.gd's own: too fast into a bend, wide out of it);
## - its form comes and goes, so two equal drivers change places.
## How much of each is the driver's character (race_cast.gd `TRAITS`).
##
## It reads places and speeds only, the player's as any other car's, never the player's controls. The result is
## six numbers on the traffic's Driver (`craft_*`), which `Traffic._drive` steers and brakes by. No scene, no HUD:
## closed_race_session.gd steps it, on any course of closed_courses.json.

const Traffic := preload("res://scripts/traffic.gd")

## The road's middle is kept a point every so many metres; a car is looked for this many points round the last.
const STEP := 2.0
const NEAR := 14
## A bend is a turn of at least this (rad) within BEND_SPAN points either way.
const BEND := 0.5
const BEND_SPAN := 5
## Each driver thinks so often (s); between, it only keeps clear of the cars beside it.
const THINK := 0.1
## Kept to the road's edge, and between two bodies side by side: a bold driver's and a careful one's (m).
const EDGE := 0.15
const CLEAR := Vector2(0.35, 0.6)
## The player's car gets this much more (m): nobody knows where it goes next.
const PLAYER_ROOM := 0.15
const PLAYER_SIZE := Vector2(1.9, 4.5)
## Cars are side by side when their bodies are within this many metres along the road.
const BESIDE := 1.0
## It looks for a way past from so many m plus so many seconds behind the car ahead.
const LOOK := Vector2(5.0, 0.7)
## An attack holds its side at least so long (s); given up, the next waits so long (bold, careful).
const HOLD := 1.0
const AGAIN := Vector2(0.8, 3.0)
## Held up so long (s) it tries also without more speed (bold, careful).
const PATIENCE := Vector2(0.3, 1.8)
## The inside of the bend is worth going for from this far (m).
const INSIDE := 70.0
## A car this near behind (m) is on the tail: covered for COVER s, by at most COVER_MOST m, and it presses
## the driver, in full after PRESS s.
const TAIL := 12.0
const COVER := 1.8
const COVER_MOST := 1.6
const PRESS := 3.0
## Under full pressure a driver without nerve makes so many times its mistakes.
const PRESS_MISTAKES := 5.0
## The tow: straight behind a car within so many m, over TOW_V m/s, up to this much faster, coming and going
## over TOW_S s.
const TOW := 16.0
const TOW_V := 12.0
const TOW_MOST := 0.07
const TOW_S := 1.2
## Form: the straight-line speed goes up and down by this share over FORM_S s.
const FORM := 0.02
const FORM_S := 24.0
## The pack keeps together: with the car ahead or behind this far off (s, from x on, in full at y) the one behind is
## faster and the one in front slower by up to PACK.
const PACK_GAP := Vector2(0.8, 3.0)
const PACK := 0.04
## The way into a bend: out to the far side of the road from SET_UP.x m before it (done by SET_UP.y), back to the
## racing line over the last SET_UP.z m, by at most SET_UP_MOST m. This opens the inside, where the next car goes.
const SET_UP := Vector3(80.0, 50.0, 16.0)
const SET_UP_MOST := 2.2
## The headway (s) behind the car ahead (bold, careful). traffic.gd's 0.6 strings the field out.
const HEADWAY := Vector2(0.12, 0.35)
## The side step a driver counts on, m/s across the road (traffic.gd SIDE_SPEED at the most).
const SIDE := 2.6
## A car that stands (m/s) is gone round, close by it (m) and with a wheel over the kerb (m) when it must; behind
## one the driver stops this much further off (m, least and most), or there would be no room to steer out, and in the
## queue behind that one QUEUE_OFF.
const STANDS := 0.7
const STANDS_CLEAR := 0.12
## A car that stands within RUB_ON m and RUB_S s of the driver, in its way: behind another car it brakes for real.
const RUB_ON := 6.0
const RUB_S := 2.0
const KERB := 0.4
const STAND_OFF := Vector2(4.5, 9.0)
const QUEUE_OFF := 1.0
## Past a car that stands, the bodywork it gives for not lifting (m).
const SCRAPE := 0.15
## Twice the brakes it stops short with (m/s2).
const STOP := 16.0
## Held up by it so long (s) with no way round, the first in the queue pushes past on the side with more room: at this
## share of its speed while it is still in its way, at the other once it is clear of it. The rest wait in one file and
## follow: two abreast in a narrow street each keep the other from steering out, for good.
const STUCK := 1.5
const SQUEEZE := Vector2(0.2, 0.5)
## A car that is home rolls on at a low top speed: below this one (m/s) the shares grow, or it would crawl past.
const SQUEEZE_TOP := 40.0

## Two cars side by side into a bend of a road narrower than NARROW (half, m): from TURN_IN (m + s) before it the one
## whose nose is more than YIELD m behind lets the other go first, by YIELD_V m/s.
const NARROW := 3.4
## A kink (a turn of KINK rad or more, no bend within KINK_FREE points): the narrow street goes on a few metres to
## the side, and the racing line sweeps across all of it. From TURN_IN before it nobody goes alongside.
const KINK := 0.2
const KINK_FREE := 15
const TURN_IN := Vector2(6.0, 1.4)
const YIELD := 0.4
const YIELD_V := 4.0

enum Mode { LINE, ATTACK, COVER }

## The mean of every trait: a driver without a character.
const PLAIN := {"bold": 0.5, "guard": 0.4, "nerve": 0.6, "straight": 1.0}


class Car:
	## Its traffic Driver; null for a car somebody else drives.
	var d
	var traits := PLAIN
	## The player's car as `see` last gave it.
	var at := Vector2.ZERO
	var on := false
	## Along the lap and across the road (m, + to the right of its middle), half the road's width there.
	var i := -1
	var m := 0.0
	var lat := 0.0
	var half := 0.0
	var v := 0.0
	var size := Vector2(1.8, 4.3)
	var mode := Mode.LINE
	var side := 0.0
	var foe: Car = null
	## It pushes past `foe`, which stands.
	var through := false
	## The one it brakes for.
	var lead: Car = null
	## The one that stands in its way and keeps it from going on.
	var block: Car = null
	var want := 0.0
	var hold := 0.0
	var wait := 0.0
	var held := 0.0
	var stuck := 0.0
	var tow := 0.0
	var press := 0.0
	var pack := 0.0
	var phase := 0.0
	var think := 0.0
	## The bend (its point) it has covered already on the way to.
	var covered := -1
	## For the checks and the race's log.
	var attacks := 0
	var passes := 0
	var covers := 0


var cars: Array[Car] = []
var length := 0.0
var clock := 0.0

var _at := PackedVector2Array()
var _dir := PackedVector2Array()
var _half := PackedFloat32Array()
var _m := PackedFloat32Array()
## For each point: the point of the next bend from there on, and the side it turns to.
var _bend := PackedInt32Array()
var _bend_side := PackedFloat32Array()
## For each point: the point of the next kink from there on.
var _kink := PackedInt32Array()
var _rng := RandomNumberGenerator.new()


## The road of `course` (closed_course.gd), both ways of a two-way street together: its other way is shut.
func lay(course) -> void:
	cars.clear()
	clock = 0.0
	_at.clear()
	_half.clear()
	for row: Array in course.driven(STEP):
		if _at.is_empty() or _at[-1].distance_to(row[0]) > 0.3:
			_at.append(row[0])
			_half.append(row[1])
	var n := _at.size()
	_dir.resize(n)
	_m.resize(n)
	_bend.resize(n)
	_bend_side.resize(n)
	_kink.resize(n)
	length = 0.0
	for k in n:
		_m[k] = length
		length += _at[k].distance_to(_at[(k + 1) % n])
		_dir[k] = (_at[(k + 1) % n] - _at[posmod(k - 1, n)]).normalized()
	var next := -1
	var turn := 0.0
	for k in range(2 * n - 1, -1, -1):  # twice round, so that the last points know the first bend
		var j := k % n
		var by := _dir[posmod(j - BEND_SPAN, n)].angle_to(_dir[(j + BEND_SPAN) % n])
		if absf(by) > BEND:
			next = j
			turn = signf(by)
		_bend[j] = next
		_bend_side[j] = turn
	next = -1
	for k in range(2 * n - 1, -1, -1):
		var j := k % n
		if absf(_dir[posmod(j - BEND_SPAN, n)].angle_to(_dir[(j + BEND_SPAN) % n])) > KINK and _bend_far(j):
			next = j
		_kink[j] = next


## The road's middle, a point every STEP m, and the metres to each.
func points() -> PackedVector2Array:
	return _at


func metres() -> PackedFloat32Array:
	return _m


## No bend within KINK_FREE points of point `j`.
func _bend_far(j: int) -> bool:
	var n := _at.size()
	var next := _bend[posmod(j - KINK_FREE, n)]
	return next < 0 or posmod(next - j + KINK_FREE, n) > KINK_FREE * 2


## `c` is within TURN_IN of the point its entry of `next` names.
func _due(c: Car, next: PackedInt32Array) -> bool:
	return next[c.i] >= 0 and fposmod(_m[next[c.i]] - c.m, length) < TURN_IN.x + TURN_IN.y * c.v


## Driver `d` of the traffic, with a character (PLAIN's keys) and its own dice.
func enter(d, traits: Dictionary, dice: int) -> Car:
	var c := Car.new()
	c.d = d
	c.traits = PLAIN.merged(traits, true)
	c.size = Vector2(d.size.x, d.size.z)
	_rng.seed = dice
	c.phase = _rng.randf() * TAU
	c.think = _rng.randf() * THINK
	d.craft = true
	d.race_headway = _by(HEADWAY, c)
	cars.append(c)
	return c


## A car somebody else drives: `see` says where it is.
func enter_player() -> Car:
	var c := Car.new()
	c.size = PLAYER_SIZE
	cars.append(c)
	return c


## The car is at `p` now, its nose turned `yaw`. Standing across the road it is as wide as it is long.
func see(c: Car, p: Vector2, dt: float, yaw := NAN) -> void:
	if c.on and dt > 0.0:
		var by := p - c.at
		# (Put back on the course it has not driven there.)
		c.v = lerpf(c.v, by.dot(_dir[c.i]) / dt, 0.3) if by.length() < 5.0 else 0.0
	c.at = p
	_locate(c, p)
	c.on = true
	c.size = PLAYER_SIZE
	if not is_nan(yaw) and absf(c.v) < STANDS:
		var turned := absf(Vector2(-sin(yaw), -cos(yaw)).dot(_dir[c.i]))
		var across := sqrt(maxf(1.0 - turned * turned, 0.0))
		c.size = Vector2(PLAYER_SIZE.x * turned + PLAYER_SIZE.y * across, PLAYER_SIZE.y * turned + PLAYER_SIZE.x * across)


func leave(c: Car) -> void:
	if c.d != null:
		c.d.craft = false
	cars.erase(c)


func end() -> void:
	for c in cars:
		if c.d != null:
			c.d.craft = false
		c.foe = null  # (two cars that hold each other are never freed)
		c.lead = null
		c.block = null
	cars.clear()


## Every frame, before the traffic's own step.
func step(dt: float) -> void:
	clock += dt
	for c in cars:
		if c.d != null:
			c.on = c.d.active
			c.v = c.d.v
			_locate(c, Vector2(c.d.pos.x, c.d.pos.z))
	for c in cars:
		if c.d == null or not c.on:
			continue
		c.think -= dt
		if c.think <= 0.0:
			c.think += THINK
			_think(c)
		_steer(c, dt)


## A character's value between a bold driver's (x) and a careful one's (y).
func _by(range: Vector2, c: Car) -> float:
	return lerpf(range.y, range.x, float(c.traits["bold"]))


func _locate(c: Car, p: Vector2) -> void:
	var n := _at.size()
	var best := -1
	var least := INF
	if c.i >= 0:
		# A car goes less than a point a frame: a wide look only when it is far from where it was.
		var far := NEAR if _at[c.i].distance_squared_to(p) > 100.0 else 2
		for k in range(c.i - far, c.i + far + 1):
			var j := posmod(k, n)
			var g := _at[j].distance_squared_to(p)
			if g < least:
				least = g
				best = j
	if best < 0 or least > 400.0:
		for j in n:
			var g := _at[j].distance_squared_to(p)
			if g < least:
				least = g
				best = j
	var rel := p - _at[best]
	var way := _dir[best]
	c.i = best
	c.m = fposmod(_m[best] + rel.dot(way), length)
	c.lat = way.cross(rel)
	c.half = _half[best]


## The metres from `c` on to `o` along the lap, under 0 behind it.
func ahead(c: Car, o: Car) -> float:
	return wrapf(o.m - c.m, -length * 0.5, length * 0.5)


## Where the driver's racing line lies across the road here: its place less how far it is beside the line.
func _line(c: Car) -> float:
	return c.lat - _beside(c.d)


static func _beside(d) -> float:
	return d.line_dyn if d.in_conn else d.off - d.off_target


## Where it drives with nobody to fight: the racing line, and the far side of the road on the way into a bend.
func _home(c: Car, line: float, room: float) -> float:
	if _bend[c.i] < 0:
		return line
	var to_bend := fposmod(_m[_bend[c.i]] - c.m, length)
	var share := smoothstep(SET_UP.x, SET_UP.y, to_bend) * smoothstep(0.0, SET_UP.z, to_bend)
	var out := clampf(-_bend_side[c.i] * room * 0.85, line - SET_UP_MOST, line + SET_UP_MOST)
	return lerpf(line, out, share)


## The room across the road between the middle and either edge for `c`'s middle, over the next `far` m.
func _room(c: Car, far: float) -> float:
	var least := c.half
	for k in range(1, int(far / STEP) + 1):
		least = minf(least, _half[(c.i + k) % _half.size()])
	return maxf(least - c.size.x * 0.5 - EDGE, 0.0)


func _gap(c: Car, o: Car) -> float:
	return absf(ahead(c, o)) - (c.size.y + o.size.y) * 0.5


func _clear(c: Car, o: Car) -> float:
	if o.v < STANDS and c.mode != Mode.LINE:
		return (c.size.x + o.size.x) * 0.5 + STANDS_CLEAR
	return (c.size.x + o.size.x) * 0.5 + _by(CLEAR, c) + (PLAYER_ROOM if o.d == null else 0.0)


# --- the decisions, ten times a second -----------------------------------------------------------

func _think(c: Car) -> void:
	var front: Car = null
	var back: Car = null
	var way := _home(c, _line(c), _room(c, 6.0))
	for o in cars:
		if o == c or not o.on:
			continue
		var by := ahead(c, o)
		if by > 0.0:
			# (One that is beside its way, now and where it wants to be, is nobody to go past.)
			var wide := (c.size.x + o.size.x) * 0.5 + 0.1
			if (front == null or by < ahead(c, front)) and (absf(o.lat - c.lat) < wide or absf(o.lat - way) < wide or signf(o.lat - way) != signf(o.lat - c.lat)):
				front = o
		elif by <= 0.0 and (back == null or by > ahead(c, back)):
			back = o
	c.hold -= THINK
	c.wait -= THINK
	var near := front != null and _gap(c, front) < LOOK.x * (2.0 if front.v < STANDS else 1.0) + LOOK.y * c.v
	c.held = c.held + THINK if near and front.v < c.v + 1.0 else 0.0
	_press(c, back)
	_tow(c, front)
	c.pack = _apart(c, front) - _apart(c, back)
	if c.through:
		if c.foe.on and c.foe.v < STANDS and not _waits(c.foe) and ahead(c, c.foe) > -(c.size.y + c.foe.size.y) * 0.5:
			return
		c.through = false
		c.mode = Mode.LINE
		c.foe = null
	if c.stuck > STUCK and _first(c, c.block):
		_push_past(c, c.block)
		return
	if c.mode == Mode.ATTACK:
		if _still_on(c):
			return
	if near and _waits(front) and c.half < NARROW:
		c.mode = Mode.LINE
		return
	if near and c.wait <= 0.0 and (c.v > 4.0 or front.v < STANDS) and (c.v > front.v + 1.0 or c.held > _by(PATIENCE, c)) and _go_for(c, front):
		return
	if c.mode == Mode.COVER and c.hold > 0.0:
		return
	c.mode = Mode.LINE
	if back != null:
		_cover(c, back)


## The attack goes on: its side still open, the other car not left behind yet.
func _still_on(c: Car) -> bool:
	var by := ahead(c, c.foe)
	if c.v < STANDS and c.hold <= 0.0:
		c.wait = 0.0  # it has come to a stand: look again
	elif by < -(c.size.y + c.foe.size.y) * 0.5 - BESIDE:
		c.passes += 1
		c.wait = 0.4
	elif not c.foe.on or (c.hold <= 0.0 and by > LOOK.x * 2.0 + LOOK.y * c.v):
		c.wait = 0.4
	else:
		var to := c.foe.lat + c.side * _clear(c, c.foe)
		if absf(to) <= _room(c, 12.0) + 0.1 + (KERB if c.foe.v < STANDS else 0.0) or by < (c.size.y + c.foe.size.y) * 0.5:
			if by > 0.0 and not _free(c, c.foe, to):
				c.wait = _by(AGAIN, c)
				c.mode = Mode.LINE
				c.foe = null
				return false
			c.want = to
			return true
		c.wait = _by(AGAIN, c)
	c.mode = Mode.LINE
	c.foe = null
	return false


## Out to the better side of `o`, when a car fits there: more room, the inside of the bend that comes, the side
## it is on already. False: no way past.
func _go_for(c: Car, o: Car) -> bool:
	var stands := o.v < STANDS
	var room := _room(c, 12.0 + c.v) + (KERB if stands else 0.0)
	var clear := (c.size.x + o.size.x) * 0.5 + STANDS_CLEAR if stands else _clear(c, o)
	var to_bend := fposmod(_m[_bend[c.i]] - c.m, length) if _bend[c.i] >= 0 else INF
	var best := -INF
	for side: float in [-1.0, 1.0]:
		var to := o.lat + side * clear
		if absf(to) > room or not _free(c, o, to):
			continue
		var worth := room - absf(to) - 0.3 * absf(to - c.lat)
		if to_bend < INSIDE and side == _bend_side[c.i]:
			worth += 1.2
		if worth > best:
			best = worth
			c.side = side
			c.want = to
	if best == -INF:
		return false
	c.mode = Mode.ATTACK
	c.foe = o
	c.hold = HOLD
	c.attacks += 1
	return true


## `o` stands because of a car that stands: it is in the queue, not what the queue is for.
func _waits(o: Car) -> bool:
	return o.d != null and o.v < STANDS and (o.through or o.block != null)


## Nobody else is nearer behind `o`, which stands in the way of all.
func _first(c: Car, o: Car) -> bool:
	if o == null or o.v >= STANDS or _waits(o):
		return false
	var by := ahead(c, o)
	for k in cars:
		if k != c and k != o and k.d != null and k.on:
			var its := ahead(k, o)
			if its > -(k.size.y + o.size.y) * 0.5 and its < by:
				return false
	return true


## How far (m) `c` has to move over to get past `o`, which stands; INF where no side has the room.
func _aside(c: Car, o: Car) -> float:
	var clear := (c.size.x + o.size.x) * 0.5 + STANDS_CLEAR
	var room := c.half - c.size.x * 0.5 - EDGE + KERB
	var least := INF
	for to: float in [o.lat - clear, o.lat + clear]:
		if absf(to) <= room:
			least = minf(least, absf(to - c.lat))
	return least


## Past `o` on the side with more room, whether there is enough or not.
func _push_past(c: Car, o: Car) -> void:
	var room := _room(c, ahead(c, o) + o.size.y) + KERB
	var clear := (c.size.x + o.size.x) * 0.5 + STANDS_CLEAR
	var best := -INF
	for side: float in [-1.0, 1.0]:
		var to := o.lat + side * clear
		var worth := -3.0 * maxf(absf(to) - room, 0.0) - 0.3 * absf(to - c.lat)
		if worth > best:
			best = worth
			c.side = side
			c.want = clampf(to, -room, room)
	c.through = true
	c.mode = Mode.ATTACK
	c.foe = o
	c.hold = HOLD
	c.attacks += 1


## No third car where it wants to go: beside it on the way over, or beside the one it passes.
func _free(c: Car, foe: Car, to: float) -> bool:
	for o in cars:
		if o == c or o == foe or not o.on:
			continue
		var by := ahead(c, o)
		if foe.v < STANDS and o.v > STANDS and by > (c.size.y + o.size.y) * 0.5:
			continue  # on its way past the same car: after it
		if by > -(c.size.y + o.size.y) * 0.5 - BESIDE and by < ahead(c, foe) + c.size.y + 4.0 and absf(o.lat - to) < _clear(c, o):
			return false
	return true


## Moves over in front of the car on its tail: one move on the way to each bend, and only while it is clear of it.
func _cover(c: Car, o: Car) -> void:
	var gap := _gap(c, o)
	if gap > TAIL or gap < BESIDE * 1.5 or o.v < c.v - 0.5 or _bend[c.i] == c.covered:
		return
	c.covered = _bend[c.i]
	if _rng.randf() >= float(c.traits["guard"]):
		return
	var line := _line(c)
	# The side the other is out on already, else the inside of the bend.
	var side := o.lat if absf(o.lat - c.lat) > 0.6 else _bend_side[c.i] * _room(c, 12.0) * 0.6
	c.want = clampf(side, line - COVER_MOST, line + COVER_MOST)
	if absf(c.want - c.lat) < 0.3:
		return
	c.mode = Mode.COVER
	c.hold = COVER
	c.covers += 1


func _press(c: Car, back: Car) -> void:
	var on := back != null and _gap(c, back) < TAIL and c.v > 6.0
	c.press = clampf(c.press + THINK * (1.0 if on else -1.0) / PRESS, 0.0, 1.0)


## The driver's form now, -1..1.
func form(c: Car) -> float:
	return sin(c.phase + clock * TAU / FORM_S)


## How many times its usual mistakes the driver makes now.
func mistakes(c: Car) -> float:
	return 1.0 + (PRESS_MISTAKES - 1.0) * c.press * (1.0 - float(c.traits["nerve"]))


## How far off `o` is, 0 in the pack to 1 left behind.
func _apart(c: Car, o: Car) -> float:
	return 0.0 if o == null else smoothstep(PACK_GAP.x, PACK_GAP.y, _gap(c, o) / maxf(c.v, 8.0))


func _tow(c: Car, front: Car) -> void:
	var on := front != null and _gap(c, front) < TOW and front.v > TOW_V and absf(front.lat - c.lat) < 1.2
	c.tow = move_toward(c.tow, 1.0 if on else 0.0, THINK / TOW_S)


## How far off `o` it stops (m, over traffic.gd's own gap): behind one that stands far enough to steer out past it,
## behind the queue close up, and on its way out no further than it takes to finish that. Never so far that it would have
## to stop dead.
func _off(c: Car, o: Car) -> float:
	if o.v >= STANDS:
		return 0.0
	if c.mode == Mode.ATTACK and c.foe == o:
		# (Somebody beside it keeps it from steering out: it waits while it still has the metres to do it.)
		return clampf(((c.size.x + o.size.x) * 0.5 + STANDS_CLEAR - c.side * (c.lat - o.lat)) / Traffic.SIDE_SLOPE, 0.0, STAND_OFF.y)
	if _waits(o):
		return QUEUE_OFF
	var least := _aside(c, o)
	return clampf(least / Traffic.SIDE_SLOPE, STAND_OFF.x, STAND_OFF.y) if least < INF else STAND_OFF.x


# --- every frame ---------------------------------------------------------------------------------

## The driver's place across the road and the car it has to brake for.
func _steer(c: Car, dt: float) -> void:
	var d = c.d
	var line := _line(c)
	var room := _room(c, 6.0) + (KERB if c.mode == Mode.ATTACK and c.foe.v < STANDS else 0.0)
	# (Its line may use a little more of a corner than the room says.)
	var lo := minf(-room, line)
	var hi := maxf(room, line)
	var to := _home(c, line, room) if c.mode == Mode.LINE else c.want
	var left := -INF
	var right := INF
	var moving := false
	for o in cars:
		if o == c or not o.on or _gap(c, o) > BESIDE or (c.through and o == c.foe):
			continue
		moving = moving or o.v > STANDS
		var clear := _clear(c, o)
		if o.lat > c.lat or (o.lat == c.lat and c.lat < 0.0):
			right = minf(right, o.lat - clear)
		else:
			left = maxf(left, o.lat + clear)
	to = clampf(to, lo, hi)
	to = (left + right) * 0.5 if left > right else clampf(to, left, right)
	to = clampf(to, lo, hi)
	d.craft_beside = to - line
	d.craft_span = Vector2(lo - line, hi - line)
	c.lead = null
	var file := c.half < NARROW and _due(c, _kink)
	var tight := c.half < NARROW and (file or _due(c, _bend))
	d.craft_gap = INF
	d.craft_v = 0.0
	var stands := false
	for o in cars:
		if o == c or not o.on or (c.through and o == c.foe):
			continue
		var by := ahead(c, o)
		if by <= 0.0 or by > 60.0:
			continue
		var gap := by - (c.size.y + o.size.y) * 0.5
		var wide := (c.size.x + o.size.x) * 0.5
		stands = stands or (o.v < STANDS and gap < RUB_ON + c.v * RUB_S and absf(o.lat - c.lat) < wide + 0.1)
		if gap >= d.craft_gap:
			continue
		var now := wide - absf(o.lat - c.lat)
		if gap < 0.0:
			# Bodies into each other after a touch: the one behind lets go; a mere rub parts sideways.
			if now < 0.05:
				if tight and by > YIELD and o.v > STANDS and d.craft_gap == INF:
					d.craft_gap = YIELD_V
					d.craft_v = maxf(o.v - YIELD_V, 2.0)
				continue
		elif not file or o.v < STANDS:
			if now < -0.1 and wide - absf(o.lat - to) < -0.1 and signf(o.lat - to) == signf(o.lat - c.lat):
				continue  # beside its way
			if c.mode == Mode.ATTACK and c.foe == o and o.v < STANDS and now < SCRAPE:
				continue  # out beside it but for a scrape: no reason to stop dead at its corner
			# On its way out: it is clear by the time it gets there.
			if wide - absf(o.lat - to) < -0.1 and (now + 0.1) / minf(SIDE, Traffic.SIDE_SLOPE * maxf(c.v, 1.0)) < gap / maxf(c.v - o.v, 0.1):
				continue
		d.craft_gap = maxf(gap - _off(c, o), minf(gap, c.v * c.v / STOP))
		d.craft_v = maxf(o.v, 0.0)
		c.lead = o
	d.craft_rub = c.lead != null and c.lead.v >= STANDS and not stands
	d.craft_pace = float(c.traits["straight"]) * (1.0 + FORM * form(c)) * (1.0 + TOW_MOST * c.tow) * (1.0 + PACK * c.pack)
	# What stands in its way; an attack on it that only creeps on counts as held up too.
	var block := c.lead
	if block == null and c.mode == Mode.ATTACK and ahead(c, c.foe) > 0.0:
		block = c.foe
	var stops := block != null and block.v < STANDS and c.v < 2.0
	c.block = block if stops else null
	c.stuck = minf(c.stuck + dt, STUCK * 2.0) if stops else maxf(c.stuck - dt, 0.0)
	if c.through:
		var clear := absf(c.foe.lat - c.lat) > (c.size.x + c.foe.size.x) * 0.5
		d.craft_pace *= minf((SQUEEZE.y if clear else SQUEEZE.x) * maxf(SQUEEZE_TOP / maxf(d.race_top, 1.0), 1.0), 1.0)
		if not clear and moving and absf(to - c.want) > 0.2:
			d.craft_gap = 0.0  # somebody is just going past where it wants to go
