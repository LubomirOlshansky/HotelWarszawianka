extends RefCounted
## Beta values (2026-11-04): the way to a goal by road, as a polyline for the minimap's dotted
## route (hud.gd set_minimap_route), the one Łuber's app draws. The kebab and słoiki deliveries,
## the way to the next kebab stand and the street races use it: the edge arrow alone points
## straight at the goal, through blocks and against one-way streets.
##
## The off-map links (LaneGraph portals) are left out: the edge roadworks close every road out, so
## the player can't drive them.
##
## The distances to the goal are worked out once (one LaneGraph.distances_to per goal); after
## that, every REFRESH s the line is walked again from the lane the car is on (a greedy walk
## down those distances, no new search), so it follows the car after a wrong turn.

const LaneGraph := preload("res://scripts/lane_graph.gd")

## Seconds between two walks of the line from the car.
const REFRESH := 1.0
## The car's lane is looked for this far out (m), first along the car's heading.
const SNAP := 40.0
## The longest walk (junctions), a guard against a loop in the distances.
const MAX_STEPS := 600
## The road arrow (2026-12-03): the car's lane is looked for first this far ahead (m) along its way.
const AHEAD := 8.0

var graph: LaneGraph
## The distances to `_node` (LaneGraph.distances_to), the goal's lane point (`_e`, `_s`; -1: none,
## the line ends at `_node`), and the last stretch off the roads to `_tail` (INF: none).
var _dist := PackedFloat32Array()
var _node := -1
var _e := -1
var _s := 0.0
var _tail := Vector2.INF
## A goal that is a circle round `_node` (a street race's finish): the roads that run through it,
## {edge: Vector2(the s where it enters, the s where it leaves)} (race_planner.gd `ends`; none:
## the line ends at the node). The line ends where the road it comes by enters the circle.
var _ends := {}
var _t := 0.0
var points := PackedVector2Array()
## The road arrow (2026-12-03): the lane edge of each point of the last `candidate` / `from_lane`
## (-1: the car's own spot off the roads, the goal's tail), for the turn hint's street names.
var ids := PackedInt32Array()


func _init(lane_graph: LaneGraph) -> void:
	graph = lane_graph


## A goal on lane point (e, s), the polyline ending at `tail` (the ring; INF: the lane point).
## `dist` may be passed when the caller already has distances_to(e_a[e]).
func to_lane(e: int, s: float, tail := Vector2.INF, dist := PackedFloat32Array()) -> void:
	_e = e
	_s = s
	_node = graph.e_a[e]
	_dist = dist if not dist.is_empty() else graph.distances_to(_node, INF, false)
	_tail = tail
	_ends = {}
	_t = REFRESH


## A goal at node `node` (with its distances, or worked out here), then straight to `tail`. With
## `ends` the goal is a circle round the node and `dist` holds the links of the roads through it
## (race_planner.gd `ends` and `links`): the line ends where its road enters the circle.
func to_node(node: int, tail := Vector2.INF, dist := PackedFloat32Array(), ends := {}) -> void:
	_e = -1
	_s = 0.0
	_node = node
	_dist = dist if not dist.is_empty() else graph.distances_to(node, INF, false)
	_tail = tail
	_ends = ends
	_t = REFRESH


func clear() -> void:
	_node = -1
	_dist = PackedFloat32Array()
	_ends = {}
	points = PackedVector2Array()
	ids = PackedInt32Array()


func active() -> bool:
	return _node >= 0


## Where the line ends (the ring it was asked for; INF: the lane point). Lets a caller check that the
## line is for its own goal before it trusts `road_left`.
func goal_tail() -> Vector2:
	return _tail


## Walks the line again from the car every REFRESH s; true when `points` changed (send it to the hud).
func update(car_at: Vector2, heading: Vector2, dt: float, height := INF) -> bool:
	if _node < 0:
		return false
	_t += dt
	if _t < REFRESH:
		return false
	_t = 0.0
	points = candidate(car_at, heading, height)
	return true


## The line from the car now (no timer, no search): from the lane the car is on, looked for first a
## lane running along `heading` (the road arrow, 2026-12-03: a re-plan starts on the lane in the
## travel direction, never the one the other way), then AHEAD m on, then round the car.
func candidate(car_at: Vector2, heading: Vector2, height := INF) -> PackedVector2Array:
	var hit := snap_car(car_at, heading, height)
	if hit.is_empty():
		# Off the roads: leave the line at the car until there is a lane to follow.
		return from_lane(-1, 0.0, PackedVector2Array([car_at]))
	return from_lane(int(hit[0]), float(hit[2]))


## The lane point under the car (the lookup `candidate` uses), or empty off the roads.
func snap_car(car_at: Vector2, heading: Vector2, height := INF) -> Array:
	var hit: Array = []
	heading = heading.normalized()
	if heading != Vector2.ZERO:
		hit = graph.snap(car_at, SNAP, heading, true, false, false, false, height)
		if hit.is_empty():
			hit = graph.snap(car_at + heading * AHEAD, SNAP, heading, true, false, false, false, height)
	if hit.is_empty():
		hit = graph.snap(car_at, SNAP * 1.5, Vector2.ZERO, true, false, false, false, height)
	return hit


## The road metres left to the goal from where the car is (INF: no route, or the car is off the
## roads). The drop rules measure progress by this, not by the straight line: a one-way detour
## that leads away from the door in a straight line is still progress (PT-87).
func road_left(car_at: Vector2, heading: Vector2, height := INF) -> float:
	if _node < 0:
		return INF
	var hit := snap_car(car_at, heading, height)
	if hit.is_empty():
		return INF
	return remaining(int(hit[0]), float(hit[2]))


## The line from lane point (e, s) (e -1: none) after the points `lead` (the car's spot off the
## roads), to the goal; `ids` gets each point's edge.
## `uturn`: walk's cost of turning back (a walk that loops is made again without it). A supplied
## `clear_link` checks the tail from the actual endpoint. Without it only a completed walk can use
## the caller's planned tail.
func from_lane(e: int, s: float, lead := PackedVector2Array(), uturn := 0.0, clear_link := Callable()) -> PackedVector2Array:
	var out := lead.duplicate()
	ids = PackedInt32Array()
	ids.resize(lead.size())
	ids.fill(-1)
	var reached := e >= 0 and walk(e, s, out, ids, uturn)
	if not reached and e >= 0 and uturn > 0.0:
		out.resize(lead.size())
		ids.resize(lead.size())
		reached = walk(e, s, out, ids)
	if _tail.is_finite() and not out.is_empty() and out[-1] != _tail \
			and (bool(clear_link.call(out[-1], _tail)) if clear_link.is_valid() else reached):
		out.append(_tail)
		ids.append(-1)
	return out


## The road metres left to the goal from lane point (e, s) (INF: no way from there).
func remaining(e: int, s: float) -> float:
	if _node < 0:
		return INF
	if _e >= 0 and e == _e and _s >= s:
		return _s - s
	var d := graph.remaining(_dist, e, s)
	return d + (_s if _e >= 0 else 0.0)


## The polyline from lane point (e, s) to the goal (appended to `out`).
## `edges` (optional) gets the lane edge of each point appended. The road arrow (2026-12-03):
## `uturn` m are added to turning back at a node (the arrow's route goes round by the next turn
## rather than send the car back where it came from, guidance-edge-cases.md 13); the walk then may
## leave the distance field's downhill way, so it stops on a road taken twice and returns false.
func walk(e: int, s: float, out: PackedVector2Array, edges := PackedInt32Array(), uturn := 0.0) -> bool:
	if _e >= 0 and e == _e and _s >= s:
		out.append(graph.point_at(e, s, graph.guide_offset(e)))
		edges.append(e)
		_edge_points(e, s, _s, out, edges)
		return true
	out.append(graph.point_at(e, s, graph.guide_offset(e)))
	edges.append(e)
	if _ends.has(e) and s <= _ends[e].y:
		# On a road through the goal's circle: to where it enters (or here, inside it already).
		_edge_points(e, s, maxf(_ends[e].x, s), out, edges)
		return true
	_edge_points(e, s, graph.e_len[e], out, edges)
	var n: int = graph.e_b[e]
	var steps := 0
	var prev := e
	var taken := {}
	while n != _node and steps < MAX_STEPS:
		steps += 1
		var best := -1
		var best_d := INF
		var best_to := -1.0
		for f in graph.node_out[n]:
			var c: float = graph.e_len[f] + _dist[graph.e_b[f]]
			if uturn > 0.0 and f == graph.e_reverse[prev]:
				c += uturn
			var to := -1.0
			if _ends.has(f) and _ends[f].x < c:
				# This road runs through the goal's circle: its metres end where it enters.
				c = _ends[f].x
				to = c
			if c < best_d:
				best_d = c
				best = f
				best_to = to
		if best < 0 or best_d >= INF or (uturn <= 0.0 and best_d > _dist[n] + 1.0):
			break
		if uturn > 0.0:
			if taken.has(best):
				return false
			taken[best] = true
		if best_to >= 0.0:
			_edge_points(best, 0.0, best_to, out, edges)
			return true
		_edge_points(best, 0.0, graph.e_len[best], out, edges)
		prev = best
		n = graph.e_b[best]
	if _e >= 0 and n == _node:
		_edge_points(_e, 0.0, _s, out, edges)
	return n == _node


func _edge_points(e: int, a: float, b: float, out: PackedVector2Array, edges := PackedInt32Array()) -> void:
	var i0: int = graph.e_first[e]
	var off := graph.guide_offset(e)
	if off != 0.0 and (out.is_empty() or not out[-1].is_equal_approx(graph.point_at(e, a, off))):
		out.append(graph.point_at(e, a, off))
		edges.append(e)
	for k in graph.e_count[e]:
		var c: float = graph.cum[i0 + k]
		if c > a and c < b:
			out.append(graph.pts[i0 + k] + graph.nrm[i0 + k] * off if off != 0.0 else graph.pts[i0 + k])
			edges.append(e)
	out.append(graph.point_at(e, b, off))
	edges.append(e)
