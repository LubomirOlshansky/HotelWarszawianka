extends SceneTree
## Circle Back's clock (padel retrospective P3, P5, P10, P17): one list of time-stamped actions driven
## through chair3d/clock.gd at 30, 60 and 120 frames a second, on uneven frames, with dropped frames and
## with a pause whose wall time is thrown away, must give the same race to the bit: the player's and
## every bot's state, and the same events on the same ticks. A press is used once; a release across a
## pause never comes back as a press. Also times one eight-chair tick against a yardstick, a fixed piece
## of script timed between the ticks (the median under TYPICAL_YARDS of it,
## p99.9 under TICK_YARDS), over several identical runs.
##
##   godot --headless --path game --quit-after 600 --script res://tools/check_chair3d_clock.gd -- --nosave
## Prints `chair3d clock: OK` and exits 0, or the failures and exits 1.

const Race := preload("res://scripts/chair3d/race.gd")
const Clock := preload("res://scripts/chair3d/clock.gd")
const CupRules := preload("res://scripts/chair3d/cup_rules.gd")
const RACE_SECONDS := 24.0
## What a tick may cost, in yardsticks (see Yard): the median tick and p99.9, the 6th worst of
## COST_TICKS. Until 2026-12-23 p99.9 was held under 1.5 ms on the clock, and CI, which runs three
## checks on one machine, read up to 1.68 ms for the same work. Measured after enough passes: median 2.2 to 2.7,
## p99.9 2.9 with the reference rules and 3.4 with v2 (0.6 to 1.1 ms; the phone has ~5 ms of
## game script a frame).
const TYPICAL_YARDS := 3.2
const TICK_YARDS := 4.5
const YARD_EVERY := 10
const COST_TICKS := 6000
## The race is deterministic, so every pass does the same work on the same tick: a costly tick is costly
## in all of them, a shared machine stalling the process is not. So more passes only take noise away,
## and they stop as soon as the cost is under the limit.
const COST_PASSES_MIN := 2
const COST_PASSES_MAX := 6

## The yardstick: script like a tick's (method calls, properties, arrays, dictionaries, float math) that
## no game change touches, so its time says only how fast this machine runs script right now.
class Yard:
	class Dot:
		var at := Vector2.ZERO
		var v := 1.0
		func move(dt: float) -> float:
			v = clampf(v + sin(at.x) * dt, 0.5, 2.0)
			at += Vector2(v, -v) * dt
			return at.length()

	var dots: Array[Dot] = []
	var near := {}

	func _init() -> void:
		for i in 32:
			dots.append(Dot.new())

	func run() -> void:
		for k in 16:
			for i in dots.size():
				var d := dots[i].move(0.016)
				near[i] = minf(float(near.get(i, INF)), absf(d - dots[(i + k) % 32].v))


# Time the production pre-move work, including the single shared snapshot.
class TimedRace extends Race:
	var bots_usec := 0

	func _prepare_bots(by_slot: Array) -> void:
		var start := Time.get_ticks_usec()
		super(by_slot)
		bots_usec = Time.get_ticks_usec() - start


var _fail: Array[String] = []
var _costs: PackedStringArray = []


## The script: [race time, action, value]. Gas from GO, a bend's steering, a drift, a held back kick in
## the window, a nitro tap, a nitro hold, a document, a recover.
func _script() -> Array:
	var a: Array = [[0.0, "gas", true], [0.0, "back", false]]
	var t := 0.0
	while t < RACE_SECONDS:
		a.append([t, "steer", sin(t * 1.3) * 0.7])
		t += 0.137
	a.append_array([[2.0, "nitro", true], [2.0, "sustain", true], [2.01, "sustain", false],
		[4.0, "drift", true], [5.1, "drift", false], [7.0, "back", true], [7.7, "back", false],
		[9.0, "nitro", true], [9.0, "sustain", true], [9.6, "sustain", false], [11.0, "item", true],
		[13.0, "recover", true], [15.0, "drift", true], [16.3, "drift", false], [18.2, "item", true]])
	a.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	return a


## Runs the script with frames from `frames` (a Callable returning the next dt) and optional pause at
## race time `pause_at` lasting `pause_wall` seconds of wall time. Returns [race, events].
func _run(frames: Callable, pause_at := -1.0, pause_wall := 0.0, race: Race = null) -> Array:
	if race == null:
		race = Race.new({"id": 8, "chair": 0, "seed": 2008})
	var clock: RefCounted = Clock.new(race)
	var actions := _script()
	var i := 0
	var events: Array = []
	var paused_once := false
	var last_steer := 0.0
	var frame := 0
	var last_tick := int(RACE_SECONDS * 120.0)
	while clock.ticks < last_tick and frame < 100000:
		frame += 1
		var dt: float = frames.call(frame)
		# changes that "happened" during this frame are stamped at their own race time
		var end: float = clock.horizon(dt)
		while i < actions.size() and actions[i][0] <= end:
			clock.push(actions[i][1], actions[i][2], actions[i][0])
			if actions[i][1] == "steer":
				last_steer = actions[i][2]
			i += 1
		clock.advance(dt, last_tick)
		for e: Dictionary in race.events:
			if e["type"] != "step":
				events.append([e["tick"], e["slot"], e["type"]])
		race.events.clear()
		if pause_at >= 0.0 and not paused_once and clock.now() >= pause_at - 1e-6:
			paused_once = true
			var held_before: Variant = clock.held("gas")
			clock.pause()
			clock.advance(pause_wall)
			clock.resume()
			if clock.held("gas") != false or held_before != true:
				_fail.append("pause did not release the held gas")
			# a person still holding gas and the stick after the pause presses again (new events)
			clock.push("gas", true, clock.now())
			clock.push("steer", last_steer, clock.now())
	return [race, events]


func _signature(race: Race) -> Array:
	var parts := [race.tick, race.time, race._rng, race._streams.duplicate()]
	for r: RefCounted in race.riders:
		parts.append([r.id, r.chair, r.kit, r.delay, r.s, r.x, r.v, r.yaw, r.lap, r.nitro, r.item, r.item_wait])
	for tray: Race.Tray in race.trays:
		parts.append([tray.active, tray.item, tray.respawn])
	return parts


func _init() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 17
	var uneven: Array = []
	for n in 20000:
		uneven.append(rng.randf_range(1.0 / 200.0, 1.0 / 20.0))
	var cases := {
		"30 fps": func(_f: int) -> float: return 1.0 / 30.0,
		"60 fps": func(_f: int) -> float: return 1.0 / 60.0,
		"120 fps": func(_f: int) -> float: return 1.0 / 120.0,
		"uneven": func(f: int) -> float: return uneven[f % uneven.size()],
		"drops": func(f: int) -> float: return 0.15 if f % 37 == 0 else 1.0 / 60.0,
	}
	var base: Array = _run(cases["60 fps"])
	var want := _signature(base[0])
	for name: String in cases:
		var got: Array = _run(cases[name])
		if _signature(got[0]) != want:
			_fail.append("%s: the race differs from 60 fps" % name)
		elif got[1] != base[1]:
			_fail.append("%s: events differ from 60 fps" % name)
		else:
			print("chair3d clock: %-8s same race, %d events" % [name, got[1].size()])
	# a pause: the wall time is thrown away; the gas comes back only as a new press at resume
	var p1: Array = _run(cases["60 fps"], 10.0, 3.0)
	var p2: Array = _run(cases["30 fps"], 10.0, 0.5)
	if _signature(p1[0]) != _signature(p2[0]):
		_fail.append("pause: the race depends on how long the pause lasted or the frame rate")
	else:
		print("chair3d clock: pause    same race after 3 s and 0.5 s pauses")
	_cup_restart(cases)
	_cost(CupRules.REFERENCE)
	_cost(CupRules.V2)
	_touch_commands()
	if _fail.is_empty():
		print("chair3d clock: OK (tick in yardsticks: %s passes)" % " passes, ".join(_costs))
		quit(0)
	else:
		for f in _fail:
			print("chair3d clock: FAIL ", f)
		quit(1)


func _cup_restart(frames: Dictionary) -> void:
	var opts := {"id": 8, "chair": 2, "kit": 3, "seed": 2008, "rules": "v2", "level": "director", "duel": true}
	var live := Race.new(opts)
	var config := live.cup_config
	var initial_streams := live._streams.duplicate()
	if not config.is_read_only() or not config.revisions.is_read_only() or config.revisions.cup_field != 2:
		_fail.append("Cup configuration or revisions were not frozen")
	opts.merge({"seed": 123, "id": 0, "chair": 0, "kit": 0, "level": "intern", "duel": false}, true)
	var original := _run(frames["60 fps"], -1, 0, live)
	for name in ["30 fps", "120 fps", "drops"]:
		var restart := Race.new({"cup_config": config})
		var got := _run(frames[name], -1, 0, restart)
		if restart.cup_config != config or _signature(restart) != _signature(live) or got[1] != original[1]:
			_fail.append("v2 Restart changed state or events at %s" % name)
	var rematch_opts := config.duplicate()
	rematch_opts.seed = CupRules.rematch_seed(live.seed)
	var again := Race.new(rematch_opts)
	if again.seed != 106737 or again.riders[1].id == live.riders[1].id or again._streams == initial_streams:
		_fail.append("Race Again did not vary the seed, grid and streams")
	if CupRules.rematch_seed(1000000) != 104729 or CupRules.rematch_seed(895272) != 1:
		_fail.append("Race Again did not wrap into the allowed seed range")


## Floor-flow tests the finger events. The clock must preserve both hands and each stamped
## edge across different display frames, then discard pending presses when input is interrupted.
func _touch_commands() -> void:
	for frame_ticks in [1, 2, 4]:
		var race := Race.new({"seed": 2008, "trial": true})
		var clock := Clock.new(race)
		var commands: Array = []
		clock.on_tick = func(c: Race.Cmd) -> void:
			commands.append([c.steer, c.drift, c.back, c.item, c.recover, c.nitro])
		clock.push("steer", -.8, 0.0)
		clock.push("drift", true, 0.0)
		clock.push("steer", 0.0, 3 * Clock.TICK)
		clock.push("drift", false, 4 * Clock.TICK)
		clock.push("back", true, 5 * Clock.TICK)
		clock.push("back", false, 6 * Clock.TICK)
		for edge: String in Clock.EDGES:
			clock.push(edge, true, 7 * Clock.TICK)
			clock.push(edge, false, 7 * Clock.TICK)
			clock.push(edge, true, 7 * Clock.TICK)
		for i in 8 / frame_ticks:
			clock.advance(frame_ticks * Clock.TICK)
		var expected := [
			[-.8, true, 0, false, false, false], [-.8, true, 0, false, false, false],
			[0.0, true, 0, false, false, false], [0.0, false, 0, false, false, false],
			[0.0, false, 1, false, false, false], [0.0, false, 0, false, false, false],
			[0.0, false, 0, true, true, true], [0.0, false, 0, true, true, true],
		]
		if commands != expected:
			_fail.append("touch command sequence changed at %d ticks per frame: %s" % [frame_ticks, commands])
		for edge: String in Clock.EDGES:
			clock.push(edge, true)
		clock.push("steer", .8)
		clock.push("drift", true)
		clock.pause()
		var paused_ticks := clock.advance(3.0)
		clock.resume()
		clock.advance(Clock.TICK)
		if paused_ticks != 0 or commands.back() != expected[5]:
			_fail.append("pause retained touch steering, drift or pending presses")


func _cost(rules: String) -> void:
	var costs: Array[float] = []
	costs.resize(COST_TICKS)
	costs.fill(INF)
	var yard := Yard.new()
	var passes := 0
	var p50 := INF
	var p999 := INF
	while passes < COST_PASSES_MAX and (passes < COST_PASSES_MIN or p50 > TYPICAL_YARDS or p999 > TICK_YARDS):
		passes += 1
		var race := TimedRace.new({"id": 8, "chair": 0, "seed": 2008, "rules": rules})
		var c := Race.Cmd.new()
		c.gas = true
		c.back = 0
		var ticks: Array[float] = []
		var bots: Array[float] = []
		var yards: Array[float] = []
		for t in COST_TICKS:
			if t % YARD_EVERY == 0:
				var y0 := Time.get_ticks_usec()
				yard.run()
				yards.append((Time.get_ticks_usec() - y0) / 1000.0)
			c.steer = clampf((race.track.curve_at(race.player().s + 2.0) * 7.0 - race.player().x) * .78, -1.0, 1.0)
			var t0 := Time.get_ticks_usec()
			race.step(Race.TICK, c)
			ticks.append((Time.get_ticks_usec() - t0) / 1000.0)
			bots.append(race.bots_usec / 1000.0)
			race.events.clear()
		var shares: Array[float] = []
		shares.resize(COST_TICKS)
		for t in COST_TICKS:
			# The median of the yardsticks around this tick: one that was stalled itself doesn't count.
			var y := t / YARD_EVERY
			var near := yards.slice(maxi(y - 3, 0), y + 4)
			near.sort()
			shares[t] = ticks[t] / near[near.size() / 2]
			costs[t] = minf(costs[t], shares[t])
		var sorted := costs.duplicate()
		sorted.sort()
		# Stalls don't move a median, so the typical tick is the best pass's own (the fastest of several
		# runs, tick by tick, would read lower with every pass).
		shares.sort()
		p50 = minf(p50, shares[COST_TICKS / 2])
		p999 = sorted[int(COST_TICKS * 0.999)]
		for list: Array[float] in [ticks, bots, yards]:
			list.sort()
		print("chair3d clock: %s pass %d: tick p50 %.2f yardsticks, %.3f ms, p99.9 %.3f ms, bots and snapshot p50 %.3f ms, yardstick %.3f ms" %
				[rules, passes, shares[COST_TICKS / 2], ticks[COST_TICKS / 2], ticks[int(COST_TICKS * 0.999)], bots[COST_TICKS / 2], yards[yards.size() / 2]])
	print("chair3d clock: %s eight-chair tick p50 %.2f yardsticks (under %.1f), p99.9 %.2f (under %.1f), %d passes" % [rules, p50, TYPICAL_YARDS, p999, TICK_YARDS, passes])
	_costs.append("%s p50 %.2f p99.9 %.2f in %d" % [rules, p50, p999, passes])
	if p50 > TYPICAL_YARDS:
		_fail.append("%s median tick costs %.2f yardsticks, over %.1f" % [rules, p50, TYPICAL_YARDS])
	if p999 > TICK_YARDS:
		_fail.append("%s tick p99.9 costs %.2f yardsticks, over %.1f" % [rules, p999, TICK_YARDS])
