extends RefCounted
## What a tick of game code costs, for checks that run on shared CI machines. A limit in milliseconds
## fails there at random: CI runs three checks on one machine, so the same work reads up to three times
## slower and the process is stalled for whole ticks (check_delivery and check_chair3d_clock,
## 2026-12-23). So a tick is measured in yardsticks: a fixed piece of script timed between the ticks.
##
## The work must be deterministic: then every pass does the same on the same tick, a costly tick is
## costly in all of them and a stall is not. Another pass only takes noise away, and the passes stop as
## soon as the cost is under its limits.
##
##   var cost := Yardstick.new().measure("v2 tick", begin, 6000, 3.2, 4.5)
##   if cost.fault != "": fail(cost.fault)

const EVERY := 10
const PASSES_MIN := 2
const PASSES_MAX := 6


## Script like a tick's: method calls, properties, arrays, dictionaries, float math. No game change
## touches it, so its time says only how fast this machine runs script right now.
class Dot:
	var at := Vector2.ZERO
	var v := 1.0

	func move(dt: float) -> float:
		v = clampf(v + sin(at.x) * dt, 0.5, 2.0)
		at += Vector2(v, -v) * dt
		return at.length()


var _dots: Array[Dot] = []
var _near := {}


func _init() -> void:
	for i in 32:
		_dots.append(Dot.new())


func _run() -> int:
	var start := Time.get_ticks_usec()
	for k in 16:
		for i in _dots.size():
			var d := _dots[i].move(0.016)
			_near[i] = minf(float(_near.get(i, INF)), absf(d - _dots[(i + k) % 32].v))
	return Time.get_ticks_usec() - start


## Times `ticks` ticks. `begin` starts the work afresh and returns the Callable that does tick t and
## returns its µs. Returns {typical, tail, passes, text, fault}: the median tick and p99.9 in
## yardsticks, a line for the log and "" or what is over its limit.
func measure(what: String, begin: Callable, ticks: int, typical_max: float, tail_max: float) -> Dictionary:
	var best: Array[float] = []
	best.resize(ticks)
	best.fill(INF)
	var typical := INF
	var tail := INF
	var passes := 0
	var tick_ms := 0.0
	while passes < PASSES_MAX and (passes < PASSES_MIN or typical > typical_max or tail > tail_max):
		passes += 1
		var step: Callable = begin.call()
		var usec: Array[float] = []
		var yards: Array[float] = []
		for t in ticks:
			if t % EVERY == 0:
				yards.append(float(_run()))
			usec.append(float(step.call(t)))
		var shares: Array[float] = []
		for t in ticks:
			# The median of the yardsticks around this tick: one that was stalled itself doesn't count.
			var y := t / EVERY
			var around := yards.slice(maxi(y - 3, 0), y + 4)
			around.sort()
			shares.append(usec[t] / maxf(around[around.size() / 2], 1.0))
			best[t] = minf(best[t], shares[t])
		# Stalls don't move a median, so the typical tick is the best pass's own (the fastest of several
		# runs, tick by tick, would read lower with every pass).
		shares.sort()
		typical = minf(typical, shares[ticks / 2])
		var sorted := best.duplicate()
		sorted.sort()
		tail = sorted[int(ticks * 0.999)]
		usec.sort()
		tick_ms = usec[ticks / 2] / 1000.0
	var fault := ""
	if typical > typical_max:
		fault = "%s: the median costs %.2f yardsticks, over %.1f" % [what, typical, typical_max]
	elif tail > tail_max:
		fault = "%s: p99.9 costs %.2f yardsticks, over %.1f" % [what, tail, tail_max]
	return {"typical": typical, "tail": tail, "passes": passes, "fault": fault,
			"text": "%s: median %.2f yardsticks (under %.1f; %.3f ms), p99.9 %.2f (under %.1f), %d passes" % [
			what, typical, typical_max, tick_ms, tail, tail_max, passes]}
