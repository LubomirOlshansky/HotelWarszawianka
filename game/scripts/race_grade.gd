extends RefCounted
## The pace of a closed race's whole field (F 2026-12-26, "the rivals' AI feels kind of dumb";
## docs/plans/2026-12-26-race-rivals-smarter.md). Before, each rival slowed down the further it was ahead of the
## player: against an average driver the field spent half the race under 70 % of its pace, lifting on empty straights.
##
## Now the race has one grade: the share of its own pace the field drives, set by how fast this player drives and
## moved so slowly that nobody sees it. Every rival keeps its own place round it (`script`), in the bends, on the brakes and on
## the straights alike, so a slower race is the same race driven by slower drivers. The grade stands still for
## the last quarter: a mistake there counts, theirs and the player's.
##
## It reads where the player's car is and how fast it goes, never the controls. closed_race_session.gd owns it.

## The grade's bounds, and what a first race of the session starts from.
const LEAST := 0.62
const MOST := 1.16
const START := 0.8
## The rivals' level (settings: easier, normal, harder) puts the field this much off the player's own pace.
const LEVEL := [-0.06, 0.0, 0.04]
## ... and so much more for how good the player is: under it at a pace of EASE_AT.x or less, over it from EASE_AT.y on. Who drives
## for fun beats somebody; who drives well has to fight for it.
const EASE := Vector2(-0.06, 0.04)
const EASE_AT := Vector2(0.75, 1.05)
## The player's pace: from FROM s on (the launch says nothing), over the race so far and the last WINDOW s, half each.
const FROM := 6.0
const WINDOW := 30.0
const SAMPLE := 1.0
## It rises by at most UP a second and falls by DOWN (a field that gets quicker is nothing odd, one that slows down is), and
## only when it is DEAD or more off.
const UP := 0.06
const DOWN := 0.015
const DEAD := 0.03
## A car slower than STOOD m/s, or put somewhere else (over JUMP m in a tick), has had an accident: nothing is counted
## until AGAIN s after it.
const STOOD := 3.0
const JUMP := 25.0
const AGAIN := 6.0
## Off the line the field drives OPEN over its grade, let go between OPEN_S.x and OPEN_S.y s: somebody to chase.
const OPEN := 0.1
const OPEN_S := Vector2(8.0, 20.0)
## The grade stands from this share of the race on.
const HOLD := 0.75
## The first of the field on the grid drives so much over the grade, the last so much under it.
const SCRIPT := Vector2(0.03, -0.05)
## The gap to the player trims it by up to TRIM, from TRIM_S.x s to TRIM_S.y s off; gone between TRIM_END.x and .y of the race.
const TRIM := 0.05
const TRIM_S := Vector2(1.5, 5.0)
const TRIM_END := Vector2(0.8, 0.95)
## A driver's pace is set in steps of this: each makes its racing line's speeds anew.
const STEP := 0.02
## The rival on the clock: its pull sideways, on the brakes and on the gas (m/s2), its top (m/s). Fitted to the cast's
## own times with nobody to race (check_closed_race C5d holds them together).
const LAT := 12.0
const BRAKE := 8.0
const PULL := 6.0
const TOP := 24.0
## A bend is looked at over this many points either way: the racing line takes it wider than the road's middle.
const SPAN := 4

## The next race of this session starts where the last one ended.
static var last := START

var now := START
var level := 1

var _ref := PackedFloat32Array()
var _lap := 0.0
var _total := 0.0
var _marks: Array[Vector2] = []  # (counted seconds, seconds of the clock's rival)
var _counted := 0.0
var _gained := 0.0
var _was := -1.0
var _pause := 0.0
var _sample := 0.0
var _held := false  # past HOLD once: for good, also when the player turns back


## The rival on the clock's seconds to each metre of a lap, from the road's middle `at` with `m` metres to each point.
func lay(at: PackedVector2Array, m: PackedFloat32Array, length: float, laps: int, rivals_level := 1) -> void:
	level = clampi(rivals_level, 0, LEVEL.size() - 1)
	now = last
	_total = length * laps
	_lap = length
	_marks.clear()
	_counted = 0.0
	_gained = 0.0
	_was = -1.0
	_pause = 0.0
	_sample = 0.0
	_held = false
	var n := at.size()
	var v := PackedFloat32Array()
	v.resize(n)
	for i in n:
		var a := at[posmod(i - SPAN, n)]
		var b := at[(i + SPAN) % n]
		var turn := absf((at[i] - a).angle_to(b - at[i]))
		v[i] = minf(TOP, sqrt(LAT * (a.distance_to(at[i]) + at[i].distance_to(b)) * 0.5 / maxf(turn, 0.001)))
	for twice in 2:
		for i in range(n - 1, -1, -1):
			v[i] = minf(v[i], sqrt(v[(i + 1) % n] ** 2 + 2.0 * BRAKE * at[i].distance_to(at[(i + 1) % n])))
		for i in n:
			var k := posmod(i - 1, n)
			v[i] = minf(v[i], sqrt(v[k] ** 2 + 2.0 * PULL * at[k].distance_to(at[i])))
	_ref.resize(int(length) + 2)
	var t := 0.0
	var j := 0
	for metre in _ref.size():
		while j < n - 1 and m[j + 1] <= metre:
			j += 1
		_ref[metre] = t
		t += 1.0 / maxf(v[j], 1.0)


## The seconds the rival on the clock takes for a lap from a flying start.
func lap_time() -> float:
	return _ref[-1]


## ... for the first `metres` of the race.
func ref(metres: float) -> float:
	var laps := floorf(maxf(metres, 0.0) / _lap)
	return laps * _ref[int(_lap)] + _ref[clampi(int(metres - laps * _lap), 0, _ref.size() - 1)]


## Every `dt` s: the player has `left` m to go at `clock` s, driving `v` m/s.
func tick(clock: float, dt: float, left: float, v: float) -> void:
	var at := _total - left
	var was := _was
	_was = at
	_held = _held or at > _total * HOLD
	if clock < FROM or was < 0.0 or not is_finite(left):
		return
	_pause -= dt
	if v < STOOD or absf(at - was) > JUMP:
		_pause = AGAIN
	if _pause > 0.0:
		return
	_counted += dt
	_gained += ref(at) - ref(was)
	_sample -= dt
	if _sample <= 0.0:
		_sample = SAMPLE
		_marks.append(Vector2(_counted, _gained))
		while _marks.size() > 2 and _counted - _marks[1].x > WINDOW:
			_marks.pop_front()
	if _held or _counted < 4.0:
		return
	var whole := _gained / _counted
	var from := _marks[0]
	var late := (_gained - from.y) / (_counted - from.x) if _counted - from.x > 8.0 else whole
	var pace := (whole + late) * 0.5
	var to := clampf(pace + lerpf(EASE.x, EASE.y, smoothstep(EASE_AT.x, EASE_AT.y, pace)) + float(LEVEL[level]), LEAST, MOST)
	if absf(to - now) > DEAD:
		now = move_toward(now, to, (UP if to > now else DOWN) * dt)
		last = now


## The pace of the rival at `share` of the grid (0 its front, 1 its end), `lead_s` seconds ahead of the player (under 0:
## behind), the player `left` m from home.
func of(share: float, lead_s: float, left: float, clock: float) -> float:
	var trim := -TRIM * signf(lead_s) * smoothstep(TRIM_S.x, TRIM_S.y, absf(lead_s))
	trim *= 1.0 - smoothstep(TRIM_END.x, TRIM_END.y, 1.0 - left / maxf(_total, 1.0))
	var open := OPEN * (1.0 - smoothstep(OPEN_S.x, OPEN_S.y, clock))
	return clampf(now * (1.0 + lerpf(SCRIPT.x, SCRIPT.y, clampf(share, 0.0, 1.0))) + trim + open, LEAST * 0.94, MOST)
