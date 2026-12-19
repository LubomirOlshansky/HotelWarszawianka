extends RefCounted
## Test drivers for Circle Back's measurements (never in a player's race): the three policies the
## original's paired cups were measured with, rebuilt from their description (traces README) so the
## native race can be compared on the same footing. `ordinary` keeps a racing line and gasses,
## `drift` also swivels through the bends, `fast` (the release pilot) adds the back kick on straights,
## nitro, documents and decides every tick. The two slower ones decide every sixth tick and hold.
## Steering is quantised to 1/127 like the recordings. They decide in race ticks only (retrospective P5).

const Race := preload("res://scripts/chair3d/race.gd")

## The racing line: lane by distance (m).
const LINE := [[40, -.85], [56, .15], [86, .13], [98, -1.31], [106, -1.44], [130, .33], [152, 1.39], [166, 2.99],
	[181, 0.0], [207, -2.33], [247, -1.52], [320, .32], [348, -.76], [99999, .33]]

var policy := "ordinary"
var _held: RefCounted = null


func _init(p := "ordinary") -> void:
	policy = p


static func _lane(s: float) -> float:
	for row: Array in LINE:
		if s < row[0]:
			return row[1]
	return .33


## The Cup line follower; `mode` is ordinary, drift or expert.
static func drive(race: RefCounted, r: RefCounted, mode: String) -> RefCounted:
	var c: RefCounted = Race.Cmd.new()
	var s: float = race.track.wrap_s(r.s)
	var k: float = race.track.curve_at(s + 2.0)
	var expert := mode == "expert"
	var slide := mode == "drift" or expert
	var coast: bool = r.lap > 1 and s > 301.0 and s < 314.0
	var steer := clampf((_lane(s) - r.x - r.vx * .24 + k * 7.0) * .78, -1.0, 1.0)
	var back := expert and not coast and (s < 32.0 or s > 366.0 or (s > 112.0 and s < 131.0) or (s > 273.0 and s < 332.0))
	var drift := slide and not coast and ((s > 39.0 and s < 63.0) or (s > 133.0 and s < 153.0) or (s > 181.0 and s < 205.0) \
		or (s > 211.0 and s < 236.0) or (s > 330.0 and s < 357.0))
	if back and not r.drift_held:
		steer = 0.0
	if drift and not r.drift_held and absf(steer) < .15:
		var sk := signf(k)
		steer = (sk if sk != 0.0 else 1.0) * .52
	c.steer = steer
	c.gas = not coast
	c.drift = back or drift
	c.back = 0
	c.item = expert and r.item >= 0 and r.cool <= 0.0
	return c


static func quantise(x: float) -> float:
	return floor(x * 127.0 + 0.5) / 127.0


## The command for the tick about to run (`tick` counts from 0 before the first step).
func command(race: RefCounted, tick: int) -> RefCounted:
	var r: RefCounted = race.player()
	if policy == "fast":
		var c: RefCounted = drive(race, r, "drift")
		var s: float = race.track.wrap_s(r.s)
		c.back = 1 if (c.gas and ((s < 18.0 and s > 5.0) or (s >= 111.0 and s < 126.0))) else 0
		c.nitro = tick % 6 == 0 and r.v > 10.0 and r.nitro >= 1.0 and (s < 36.0 or (s > 264.0 and s < 276.0) or s > 369.0)
		c.sustain = s < 36.0 or s > 369.0
		c.item = r.item >= 0 and r.cool <= 0.0 and tick % 6 == 0
		c.steer = quantise(c.steer)
		return c
	if tick % 6 == 0 or _held == null:
		_held = drive(race, r, policy)
		_held.steer = quantise(_held.steer)
	var h: RefCounted = Race.Cmd.new()
	h.steer = _held.steer
	h.gas = _held.gas
	h.drift = _held.drift
	h.back = _held.back
	return h
