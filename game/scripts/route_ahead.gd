extends RefCounted
## Bounded placement geometry. Navigation owns the optional snapshot. Callers own retries,
## visibility tests and occupancy. Distances are metres, speeds m/s, arrival times seconds.

const LaneGraph := preload("res://scripts/lane_graph.gd")

const MAX_EDGES := 8
const MAX_CANDIDATES := 8
const MAX_DISTANCE := 180.0
const SAMPLE_DISTANCE := 15.0
const SNAP_DISTANCE := 8.0
const RETRY_SECONDS := 3.0
const JOIN_DISTANCE := 2.0

enum Side { ANY, LEFT, RIGHT }
enum Surface { GROUND = 1, DECK = 2, TUNNEL = 4 }

## Any side uses the reachable travel lane. LEFT/RIGHT select a lane on this carriageway.
## The minimum span starts at the sample and extends forward unless before is specified.
class Request:
	var arrival := Vector2(6.0, 12.0)
	## Look at least this far ahead however slow the car (m): a street-level view sees a straight street's first 120 m.
	var reach := 0.0
	## No farther than this (m); only what may stand far up the street asks for more.
	var limit := MAX_DISTANCE
	## How far apart the samples are (m), and how many places at most.
	var sample := SAMPLE_DISTANCE
	var most := MAX_CANDIDATES
	var span := 0.0
	var before := 0.0
	var end_room := 0.0
	var side := Side.ANY
	var classes := 0b1111
	var surfaces := Surface.GROUND
	var min_lanes := 1
	var route_distance := 12.0
	## Optional pure geometry predicate. Return true for points suitable for placement.
	var suitable: Callable


## Current, directed carriageway at the player's own elevation. Useful on its own for callers
## which also need a lane under the driver. Velocity heading is preferred when available.
static func current_road(graph: LaneGraph, player_at: Vector3, heading: Vector2) -> Array:
	if graph == null or not player_at.is_finite() or not heading.is_finite():
		return []
	var hit := graph.snap(Vector2(player_at.x, player_at.z), SNAP_DISTANCE,
			heading.normalized(), true, false, false, true, player_at.y)
	if not hit.is_empty() and (not _drivable(graph, hit[0]) or graph.closed_at(hit[0], hit[2])):
		return []
	return hit


## Results are ordered by arrival. An empty snapshot uses the likely continuation of the
## current road. A supplied but unverified path yields only candidates before the break.
static func candidates(graph: LaneGraph, route_snapshot: Dictionary, player_at: Vector3,
		heading: Vector2, speed: float, request: Request) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if not is_finite(speed) or speed <= 0.0 or not player_at.is_finite():
		return result
	var first := maxf(0.0, request.arrival.x * speed)
	var end := minf(request.limit, maxf(request.arrival.y * speed, request.reach))
	if first > end:
		return result
	var road := current_road(graph, player_at, heading)
	if road.is_empty():
		return result
	if not route_snapshot.is_empty():
		_guided(graph, route_snapshot, road, player_at, speed, request, Vector2(first, end), result)
	else:
		_unguided(graph, road, speed, request, Vector2(first, end), result)
	return result


static func _unguided(g: LaneGraph, road: Array, speed: float, req: Request,
		window: Vector2, result: Array[Dictionary]) -> void:
	var edge: int = road[0]
	var lane: int = road[1]
	var s: float = road[2]
	var walked := 0.0
	var sample := window.x
	var visited := PackedInt32Array()
	for hop in MAX_EDGES:
		visited.append(edge)
		var finish := minf(g.e_s1[edge], g.e_shut[edge])
		var room := maxf(0.0, finish - s)
		while sample <= minf(window.y, walked + room):
			var at := s + sample - walked
			var travel := g.point_at(edge, at, g.lane_offset(edge, lane))
			_add(g, edge, lane, at, sample / speed, travel, req, {}, result)
			if result.size() >= req.most:
				return
			sample += req.sample
		walked += room
		if walked >= window.y:
			return
		var next := _continuation(g, edge, visited, false)
		if next < 0:
			return
		walked += g.point_at(edge, g.e_s1[edge]).distance_to(g.point_at(next, g.e_s0[next]))
		lane = _landing(g, edge, lane, next)
		if lane < 0:
			return
		edge = next
		s = g.e_s0[edge]
		if sample < walked:
			sample = walked


## Guided distances come from the displayed polyline, including its junctions. Check intervening
## segments as well as sample points so a long step cannot skip a closure or an off-map link.
static func _guided(g: LaneGraph, snapshot: Dictionary, road: Array, player: Vector3, speed: float,
		req: Request, window: Vector2, result: Array[Dictionary]) -> void:
	if float(snapshot["off_route"]) > req.route_distance:
		return
	var pts: PackedVector2Array = snapshot["points"]
	var ids: PackedInt32Array = snapshot["edges"]
	var cum: PackedFloat32Array = snapshot["distances"]
	var start: float = snapshot["along"]
	var limit := minf(cum[-1], start + window.y)
	var sample := start + window.x
	var prev: int = road[0]
	var lane: int = road[1]
	var prev_s: float = road[2]
	for i in pts.size() - 1:
		var a := pts[i]
		var b := pts[i + 1]
		var length := cum[i + 1] - cum[i]
		if length < 0.001:
			continue
		var d := maxf(start, cum[i])
		if d >= limit:
			break
		var way := (b - a).normalized()
		while d < minf(limit, cum[i + 1]):
			var next_d := minf(d + SAMPLE_DISTANCE, minf(limit, cum[i + 1]))
			var mid := a.lerp(b, ((d + next_d) * 0.5 - cum[i]) / length)
			var edge := -1
			if ids.is_empty():
				# Other route owners can publish a polyline without IDs. Snap each step and
				# require the same directed connectivity as a route with IDs.
				var hit := g.snap(mid, minf(req.route_distance, SNAP_DISTANCE), way,
						true, false, false, true, g.height(prev, prev_s))
				if not hit.is_empty():
					edge = hit[0]
			else:
				edge = ids[i + 1]
				if ids[i] != edge and prev != edge:
					if not _joins(g, prev, edge, false):
						return
					if g.project(edge, mid) <= g.e_s0[edge]:
						if g.closed_at(prev, g.e_s1[prev]):
							return
						# The displayed connector has no lane span of its own.
						while sample < next_d:
							sample += req.sample
						d = next_d
						continue
			if edge < 0 or not _drivable(g, edge):
				return
			var s0 := g.project(edge, a.lerp(b, (d - cum[i]) / length))
			var s1 := g.project(edge, a.lerp(b, (next_d - cum[i]) / length))
			if g.closed_at(edge, s0) or g.closed_at(edge, s1) or s1 < s0 					or g.direction(edge, (s0 + s1) * 0.5).dot(way) < 0.5:
				return
			if edge != prev:
				if not _joins(g, prev, edge, false):
					return
				lane = _landing(g, prev, lane, edge)
				if lane < 0:
					return
			elif d == start and absf(s0 - prev_s) > req.route_distance + SNAP_DISTANCE:
				return
			if d == start and absf(g.height(edge, s0) - player.y) > LaneGraph.ROAD_LEVEL_GAP:
				return
			prev = edge
			prev_s = s1
			while sample <= next_d:
				var p := a.lerp(b, (sample - cum[i]) / length)
				var s := g.project(edge, p)
				_add(g, edge, lane, s, (sample - start) / speed, p, req, snapshot, result)
				if result.size() == req.most:
					return
				sample += req.sample
			d = next_d


static func _add(g: LaneGraph, e: int, lane: int, s: float, eta: float, travel: Vector2,
		req: Request, snapshot: Dictionary, result: Array[Dictionary]) -> void:
	if not (req.classes & (1 << g.e_class[e])) or g.e_lanes[e] < req.min_lanes:
		return
	var surface := Surface.TUNNEL if g.e_tn[e] >= 0 else Surface.DECK if g.e_dk[e] >= 0 or g.e_bridge[e] != 0 else Surface.GROUND
	var lo := maxf(g.e_s0[e] + req.end_room, g.e_open[e])
	var hi := minf(g.e_s1[e] - req.end_room, g.e_shut[e])
	if not (req.surfaces & surface) or s - req.before < lo or s + req.span > hi:
		return
	if not g.in_play(g.point_at(e, s - req.before)) or not g.in_play(g.point_at(e, s + req.span)):
		return
	lane = g.e_lanes[e] - 1 if req.side == Side.RIGHT else 0 if req.side == Side.LEFT else lane
	if g.lane_closed(e, lane, s - req.before, s + req.span):
		return
	var point := g.point_at(e, s, g.lane_offset(e, lane))
	if travel.distance_squared_to(point) > req.route_distance * req.route_distance:
		return
	var height := g.height(e, s)
	if req.suitable.is_valid() and not req.suitable.call(Vector3(point.x, height, point.y)):
		return
	result.append({"edge": e, "lane": lane, "s": s, "point": point, "height": height,
			"side": req.side, "arrival": eta, "usable_span": hi - s + req.before,
			"route_generation": snapshot.get("generation", 0), "route_revision": snapshot.get("revision", 0)})


static func _drivable(g: LaneGraph, e: int) -> bool:
	return e >= 0 and e < g.e_a.size() and g.e_cf[e] == 0 and g.e_access[e] == 0 			and g.e_lanes[e] > 0


static func _joins(g: LaneGraph, e: int, f: int, legacy: bool) -> bool:
	if not _drivable(g, f) or g.e_b[e] != g.e_a[f] or f == g.e_reverse[e]:
		return false
	if g.closed_at(e, g.e_len[e]) or g.closed_at(f, 0.0):
		return false
	# Only physical nodes join. A grade-separated crossing or road-edge portal is not a turn.
	return g.point_at(e, g.e_len[e]).distance_to(g.point_at(f, 0.0)) <= JOIN_DISTANCE 			and (legacy or absf(g.height(e, g.e_len[e]) - g.height(f, 0.0)) <= LaneGraph.ROAD_LEVEL_GAP)


## A painted lane restriction can require moving within this carriageway before the junction.
## If every lane forbids the turn, the displayed polyline cannot verify it.
static func _landing(g: LaneGraph, e: int, lane: int, f: int) -> int:
	if g.lane_allows(e, lane, f):
		return g.next_lane(e, lane, f)
	var approach := -1
	var distance := g.e_lanes[e]
	for k in g.e_lanes[e]:
		if absi(lane - k) < distance and g.lane_allows(e, k, f):
			approach = k
			distance = absi(lane - k)
	return g.next_lane(e, approach, f) if approach >= 0 else -1


static func _continuation(g: LaneGraph, e: int, visited: PackedInt32Array, wedding: bool) -> int:
	var best := -1
	var score := -INF
	var heading := g.direction(e, g.e_s1[e])
	for f in g.node_out[g.e_b[e]]:
		if visited.has(f) or not _joins(g, e, f, wedding):
			continue
		if wedding and (g.e_tn[f] >= 0 or g.e_dk[f] >= 0):
			continue
		var straight := g.direction(f, g.e_s0[f]).dot(heading)
		var k := straight - 0.4 * g.e_class[f]
		if (wedding or straight >= 0.35) and k > score:
			best = f
			score = k
	return best


## Wedding's legacy distance leaves four metres at every outgoing end and gives road class
## precedence even at sharp joins. The convoy owner still fits the entire column onto the edge.
static func wedding_start(g: LaneGraph, e: int, s: float, ahead: float) -> Dictionary:
	for hop in MAX_EDGES:
		var room := minf(g.e_s1[e] - 4.0, g.e_shut[e]) - s
		if room >= ahead and not g.closed_at(e, s):
			return {"e": e, "s": s + ahead}
		ahead -= maxf(room, 0.0)
		e = _continuation(g, e, PackedInt32Array(), true)
		if e < 0:
			break
		s = g.e_s0[e]
	return {}
