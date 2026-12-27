extends RefCounted
## Where the police look once they have lost the player (F 2026-12-22, "smarter police" item 2): the
## junctions the car could have driven to from the place they last saw it. Nothing here knows where
## the car is now.
##
## police.gd starts one search when nobody sees the car any more (`start`) and gives each unit that
## has come to the place a junction to drive to (`spot_for`): inside the circle the car can have
## reached by then (`radius`), on the side it was heading for, near the unit, and not one another
## unit has looked at or is on its way to.

const LaneGraph := preload("res://scripts/lane_graph.gd")

## The circle: START m round the place, growing at the speed the car was lost at (at least SPEED_LEAST
## m/s: one that stood still can drive off), up to REACH m.
const START := 40.0
const SPEED_LEAST := 10.0
const REACH := 250.0
## The other way counts as this much farther (m): it would have had to turn round.
const TURNED_BACK := 60.0
## A junction this near a unit has been looked at (m).
const LOOKED := 20.0
## A junction's worth: its share of the way the car was heading (FORWARD), less the unit's way to it by
## the metre, and up to CHANCE at random (two searches of one street are not the same).
const FORWARD := 120.0
const CHANCE := 30.0

var graph: LaneGraph
## The place, the heading (zero: it stood) and the speed (m/s) the car was lost with.
var place := Vector2.INF
var heading := Vector2.ZERO
var speed := SPEED_LEAST
## Junction -> metres by road from the place, REACH m at most.
var spots := {}
var _looked := {}
var _taken := {}


## A new search: the car was lost at `p` on street `street` (-1: off the roads), `s` m along it.
func start(lane_graph: LaneGraph, street: int, s: float, p: Vector2, velocity: Vector2) -> void:
	graph = lane_graph
	place = p
	speed = maxf(velocity.length(), SPEED_LEAST)
	heading = velocity.normalized() if velocity.length() > 1.0 else Vector2.ZERO
	_looked.clear()
	_taken.clear()
	var first := {}
	if street >= 0:
		first[graph.e_b[street]] = maxf(graph.e_len[street] - s, 0.0)
		var rev := graph.e_reverse[street]
		if rev >= 0:
			first[graph.e_b[rev]] = minf(s + TURNED_BACK, float(first.get(graph.e_b[rev], INF)))
	else:
		var n := graph.nearest_node(p)
		if n >= 0:
			first[n] = graph.node_pos[n].distance_to(p)
	_spread(first)


## The metres by road from the place to every junction within REACH m of driving (the nearest one
## always: a long street has no other).
func _spread(first: Dictionary) -> void:
	spots.clear()
	var open := first
	while not open.is_empty():
		var n := -1
		var m := INF
		for k: int in open:
			if open[k] < m:
				m = open[k]
				n = k
		open.erase(n)
		if m > REACH and not spots.is_empty():
			break
		spots[n] = m
		for e in graph.node_out[n]:
			var to := graph.e_b[e]
			if spots.has(to) or graph.e_access[e] != 0 or graph.e_shut[e] < INF or graph.node_scc[to] == 0:
				continue
			var there := m + graph.e_len[e]
			if there <= REACH and there < float(open.get(to, INF)):
				open[to] = there


## How far from the place the car can be, `t` s after it was lost (m).
func radius(t: float) -> float:
	return minf(START + speed * t, REACH)


## The junction `key` (a unit) at `at` looks at next, `t` s into the search; -1: there is none.
func spot_for(key, at: Vector2, t: float) -> int:
	_taken.erase(key)
	var best := _best(at, radius(t))
	if best < 0 and not _looked.is_empty():
		_looked.clear()  # all looked at: round once more
		best = _best(at, radius(t))
	if best >= 0:
		_taken[key] = best
	return best


func _best(at: Vector2, reach: float) -> int:
	var best := -1
	var best_worth := -INF
	var nearest := -1
	for n: int in spots:
		if _looked.has(n) or _taken.values().has(n) or graph.node_pos[n].distance_to(at) < LOOKED:
			continue
		if nearest < 0 or spots[n] < spots[nearest]:
			nearest = n
		if spots[n] > reach:
			continue
		var worth := (graph.node_pos[n] - place).normalized().dot(heading) * FORWARD \
				- graph.node_pos[n].distance_to(at) + randf() * CHANCE
		if worth > best_worth:
			best_worth = worth
			best = n
	return best if best >= 0 else nearest


## `key`'s junction has been looked at (or could not be reached): another one next.
func looked(key) -> void:
	if _taken.has(key):
		_looked[_taken[key]] = true
		_taken.erase(key)


func forget(key) -> void:
	_taken.erase(key)
