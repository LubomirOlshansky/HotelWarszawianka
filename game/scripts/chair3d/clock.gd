extends RefCounted
## Circle Back's one clock (padel retrospective P3 to P5, P10, P17): the race advances only here, in fixed
## 1/120 s ticks from an accumulator, local to the minigame (the city's physics tick is untouched).
## Controls arrive as time-stamped changes in race time (`push`); each tick applies the changes due by
## its end, so the same stamped actions give the same race at 30, 60 or 120 frames a second, on uneven
## frames and across dropped ones. Item, recover and nitro are edges: each press is used by exactly one
## tick. Pause stops time; resume throws away the time that passed meanwhile (never a burst of ticks),
## and every held action is released on a screen change (`release_all`), so a release never becomes a
## press on the next screen. The view reads `alpha()` to blend the last two ticks: the only owner of
## interpolation.

const Race := preload("res://scripts/chair3d/race.gd")

const TICK := 1.0 / 120.0
## The longest frame counted (the original's 0.18 s): a longer stall loses time instead of jumping.
const MAX_FRAME := 0.18
const HELD := ["gas", "brake", "drift", "back", "sustain", "coast"]
const EDGES := ["item", "recover", "nitro"]

var race: RefCounted
var paused := false
## Ticks the race has taken since GO.
var ticks := 0
var _acc := 0.0
var _queue: Array = []
var _held := {"steer": 0.0, "gas": false, "brake": false, "drift": false, "back": false, "sustain": false, "coast": false}
## The touch COAST button (controls.js `read`): held, it lifts the gas and every swivel; held past
## COAST_BRAKE s it brakes, except in the inspection zone where coasting is the point.
const COAST_BRAKE := 1.55
var _coast_t := 0.0
var _edges := {"item": 0, "recover": 0, "nitro": 0}
## Called after every tick with the command it used (the replay tape, the HUD's held buttons).
var on_tick: Callable = Callable()
## Called before every tick (the view keeps the pose it blends from).
var before_tick: Callable = Callable()
## A test pilot (pilots.gd `command(race, tick)`) in place of the stamped controls; unset, the player.
var pilot: Callable = Callable()
## When false the player's command has no separate kick button (back = -1, the bots' single swivel).
var split_back := true


func _init(r: RefCounted) -> void:
	race = r


## Race time now, for stamping a control change that happens this frame.
func now() -> float:
	return ticks * TICK + _acc


## A control change at race time `at` (default: now). Held names take a value; edges count presses.
func push(name: String, value: Variant = true, at := -1.0) -> void:
	_queue.append([now() if at < 0.0 else at, name, value])


## Advance by a frame of `dt` seconds; returns the ticks taken. `stop_at` (tests) caps the tick count.
func advance(dt: float, stop_at := -1) -> int:
	if paused or race == null:
		return 0
	_acc += clampf(dt, 0.0, MAX_FRAME)
	var n := 0
	while _acc + 1e-9 >= TICK:
		_acc -= TICK
		var cmd := _command((ticks + 1) * TICK)
		if pilot.is_valid():
			cmd = pilot.call(race, ticks)
		if before_tick.is_valid():
			before_tick.call()
		race.step(TICK, cmd)
		ticks += 1
		n += 1
		if on_tick.is_valid():
			on_tick.call(cmd)
		if race.complete or (stop_at >= 0 and ticks >= stop_at):
			break
	return n


## Race time of the last tick a frame of `dt` will take: changes stamped up to it belong in this frame.
func horizon(dt: float) -> float:
	var n := int(floor((_acc + clampf(dt, 0.0, MAX_FRAME) + 1e-9) / TICK))
	return (ticks + n) * TICK + 1e-9


## Blend factor between the previous and the current tick, for the view.
func alpha() -> float:
	return clampf(_acc / TICK, 0.0, 1.0)


func pause() -> void:
	paused = true
	release_all()


## Back from a pause: the time that passed is dropped, the next frame starts a fresh tick.
func resume() -> void:
	paused = false
	_acc = 0.0


## Every held action off and every pending press dropped (screen change, focus loss, pause).
func release_all() -> void:
	_queue.clear()
	for k in _held:
		_held[k] = 0.0 if k == "steer" else false
	_coast_t = 0.0
	for k in _edges:
		_edges[k] = 0


## The inspection stretch where a held COAST never turns into a brake (main.js: lap 2 on, or Appeal).
static func inspection(r: RefCounted) -> bool:
	if r == null or r.riders.is_empty():
		return false
	var p: RefCounted = r.riders[0]
	var s: float = r.track.wrap_s(p.s)
	return (p.lap > 1 or r.appeal) and s > 278.0 and s < 314.0


func held(name: String) -> Variant:
	return _held.get(name)


func _command(until: float) -> RefCounted:
	var keep: Array = []
	for e: Array in _queue:
		if e[0] <= until + 1e-9:
			var name: String = e[1]
			if name in EDGES:
				if bool(e[2]):
					_edges[name] += 1
			elif name == "steer":
				_held["steer"] = clampf(float(e[2]), -1.0, 1.0)
			elif _held.has(name):
				_held[name] = bool(e[2])
		else:
			keep.append(e)
	_queue = keep
	var c: RefCounted = Race.Cmd.new()
	c.steer = _held["steer"]
	c.gas = _held["gas"]
	c.brake = _held["brake"]
	c.drift = _held["drift"]
	c.back = (1 if _held["back"] else 0) if split_back else -1
	c.sustain = _held["sustain"]
	if _held["coast"]:
		_coast_t += TICK
		c.gas = false
		c.drift = false
		c.back = 0 if split_back else -1
		c.brake = c.brake or (_coast_t > COAST_BRAKE and not inspection(race))
	else:
		_coast_t = 0.0
	for k in EDGES:
		if _edges[k] > 0:
			_edges[k] -= 1
			c.set(k, true)
	return c
