extends RefCounted
## The road arrow's view of one route polyline (F 2026-12-03, target_route.gd): the distance along it
## at each point, its turns (a bend sharper than TURN_DEG, bends close together as one, a roundabout's
## ring as one turn with its exit's number), the car's spot on it, and the next street's name after a
## turn. Worked out again only when the polyline changes (about once a second, when the route is
## walked again from the car); the car's spot is a short search from the last one, every frame.

const LaneGraph := preload("res://scripts/lane_graph.gd")

## A bend of the route sharper than this (degrees, measured TURN_ARM m before and after a point) is a
## turn; bends within TURN_MERGE m are one turn. Sharper than UTURN_DEG it is a U-turn (no glyph).
const TURN_DEG := 40.0
const TURN_ARM := 15.0
const TURN_MERGE := 25.0
const TURN_PAST := 8.0
## Metres into the chosen road from its junction.
const ENTRANCE_M := 5.0
const UTURN_DEG := 150.0
## A roundabout's ring: route edges whose name starts with this (lower case).
const RING := "rondo "

var graph: LaneGraph
## The polyline and each point's lane edge (empty when the owner has no lane ids).
var pts := PackedVector2Array()
var ids := PackedInt32Array()
## The distance along it at each point.
var cum := PackedFloat32Array()
## Its turns: {"at" and "end" (metres along), "junction" (map point), "side" (-1 left, +1 right,
## 0 a U-turn), "deg", "i" (the last point on the turn), "exit" (0 outside a roundabout),
## "street" (null until asked)}. A ring also keeps its exit edge and the edges counted toward it.
var turns: Array[Dictionary] = []
## The car's spot: the segment, the metres along, the distance from the route.
var seg := 0
var along := 0.0
var off_d := INF
## Changes when the path changes. Trimming geometry already behind the car preserves it.
var revision := 0


func _init(lane_graph: LaneGraph) -> void:
	graph = lane_graph


## Takes a polyline (and its edges); works it out again only when it changed.
func set_route(route: PackedVector2Array, edges: PackedInt32Array, sliding_start := false) -> void:
	var route_ids := edges if edges.size() == route.size() else PackedInt32Array()
	if (is_same(route, pts) or route == pts) and (is_same(route_ids, ids) or route_ids == ids):
		return
	if not sliding_start or not _same_forward_path(route, route_ids):
		revision += 1
	var previous := next_turn()
	var ring: Dictionary = turns[previous] if previous >= 0 and int(turns[previous]["exit"]) > 0 else {}
	pts = route.duplicate()
	ids = route_ids.duplicate()
	seg = 0
	along = 0.0
	off_d = INF
	cum = PackedFloat32Array()
	cum.resize(route.size())
	var l := 0.0
	for k in route.size():
		if k > 0:
			l += route[k - 1].distance_to(route[k])
		cum[k] = l
	_find_turns()
	# A refreshed route can start inside the ring. Preserve the entry and count if it still
	# follows that ring to the same exit.
	if not ring.is_empty() and not turns.is_empty() and int(turns[0]["exit"]) > 0 \
			and int(turns[0]["first"]) == 0 and turns[0]["exit_edge"] == ring["exit_edge"] \
			and ids[0] in ring["ring_edges"]:
		turns[0]["exit"] = ring["exit"]
		turns[0]["junction"] = ring["junction"]
		turns[0]["side"] = ring["side"]


## Provisional walks may start at a new point on the same road every refresh. Preserve identity
## when the new start lies on the old path and the entire remaining polyline and IDs agree.
func _same_forward_path(route: PackedVector2Array, edges: PackedInt32Array) -> bool:
	var start := pts.size() - route.size()
	if start < 0 or route.size() < 2 or edges.is_empty() != ids.is_empty():
		return false
	if route[0].distance_squared_to(Geometry2D.get_closest_point_to_segment(route[0], pts[start], pts[start + 1])) > 0.0004:
		return false
	for i in range(1, route.size()):
		if route[i] != pts[start + i]:
			return false
	for i in edges.size():
		if edges[i] != ids[start + i]:
			return false
	return true


func total() -> float:
	return cum[cum.size() - 1] if not cum.is_empty() else 0.0


## The way along the route at the car's spot.
func way() -> Vector2:
	var k := clampi(seg, 0, pts.size() - 2)
	return (pts[k + 1] - pts[k]).normalized()


## The car's spot: the nearest segment from the last one on (a short window: the route is trimmed
## to the car every second).
func project(car: Vector2) -> void:
	var best_d := INF
	var best_k := 0
	var best_a := 0.0
	for k in range(maxi(0, seg - 3), mini(pts.size() - 1, seg + 80)):
		var a := pts[k]
		var ab := pts[k + 1] - a
		var l2 := ab.length_squared()
		var t := 0.0 if l2 < 0.0001 else clampf((car - a).dot(ab) / l2, 0.0, 1.0)
		var d := car.distance_to(a + ab * t)
		if d < best_d - 0.01:
			best_d = d
			best_k = k
			best_a = cum[k] + t * sqrt(l2)
	seg = best_k
	off_d = best_d
	along = best_a


## The point `d` metres along the route (before its start: back along its first segment).
func point_along(d: float) -> Vector2:
	if d <= 0.0:
		return pts[0] + (pts[1] - pts[0]).normalized() * d
	var k := cum.bsearch(d)
	if k >= pts.size():
		return pts[pts.size() - 1]
	if k == 0:
		return pts[0]
	var s := cum[k] - cum[k - 1]
	return pts[k - 1].lerp(pts[k], 0.0 if s < 0.001 else (d - cum[k - 1]) / s)


## Copy only the nearby travel path. Encounter queries cannot mutate the display track.
func ahead_snapshot(distance: float) -> Dictionary:
	var end := mini(pts.size(), cum.bsearch(along + distance) + 1)
	return {"points": pts.slice(seg, end), "edges": ids.slice(seg, end) if not ids.is_empty() else ids,
			"distances": cum.slice(seg, end), "along": along, "off_route": off_d}


## The first turn not yet passed (8 m past its end), -1 none.
func next_turn() -> int:
	for i in turns.size():
		if float(turns[i]["end"]) + TURN_PAST > along:
			return i
	return -1


## Trim the displayed polyline at the car. Keep the active manoeuvre if its approach was trimmed
## away, so refreshing the map line cannot cancel the hint before the manoeuvre is passed.
func trim() -> void:
	if seg == 0:
		return
	var start := seg
	var offset := cum[start]
	var next := next_turn()
	var turn: Dictionary = turns[next].duplicate() if next >= 0 and float(turns[next]["at"]) - offset < TURN_ARM else {}
	if not turn.is_empty() and offset > float(turn["at"]):
		entrance_of(turn)
	var previous_revision := revision
	set_route(pts.slice(start), ids.slice(start))
	revision = previous_revision
	if turn.is_empty():
		return
	turn["at"] = float(turn["at"]) - offset
	turn["end"] = float(turn["end"]) - offset
	turn["i"] = maxi(0, int(turn["i"]) - start)
	turn["first"] = maxi(0, int(turn["first"]) - start)
	if turn.has("entrance_start"):
		turn["entrance_start"] = float(turn["entrance_start"]) - offset
	if turn.has("look_at"):
		turn["look_at"] = float(turn["look_at"]) - offset
		turn["look_end"] = float(turn["look_end"]) - offset
	if not turns.is_empty() and float(turns[0]["at"]) <= float(turn["end"]) + 1.0:
		turns[0] = turn
	else:
		turn["trimmed"] = true
		turns.push_front(turn)


## The street the route takes after turn `t`: its edge's name ("" unnamed), or, without edges (another
## owner's route), the lane found just past the turn.
func street_of(t: Dictionary, past: float) -> String:
	if t["street"] != null:
		return str(t["street"])
	var name_ := ""
	if not ids.is_empty():
		for k in range(int(t["i"]) + 1, pts.size()):
			if ids[k] >= 0 and cum[k] > float(t["end"]) + 1.0:
				name_ = graph.e_name[ids[k]]
				break
	else:
		var p := point_along(float(t["end"]) + past)
		var w := (p - point_along(float(t["end"]) + past - 5.0)).normalized()
		var hit := graph.snap(p, 12.0, w, true)
		if not hit.is_empty():
			name_ = graph.e_name[int(hit[0])]
	t["street"] = name_
	return name_


## The entrance follows the shown polyline onto the outgoing edge (the exit edge for a ring).
## Cache even an unknown entrance so only a changed route needs another lane lookup.
func entrance_of(t: Dictionary) -> Vector3:
	if t.has("entrance"):
		return t["entrance"]
	t["entrance"] = Vector3.INF
	var last := int(t["i"])
	if ids.is_empty() or last + 1 >= pts.size():
		return Vector3.INF
	var edge := ids[last + 1]
	if edge < 0 or (int(t["exit"]) > 0 and edge != int(t["exit_edge"])):
		return Vector3.INF
	# The bend detector can extend a turn into its outgoing edge. Measure the entrance
	# from the start of that part of the road, or from the ring's exit junction.
	var start := last
	while start > int(t["first"]) and ids[start] == edge:
		start -= 1
	var last_on_edge := last + 1
	while last_on_edge + 1 < ids.size() and ids[last_on_edge + 1] == edge:
		last_on_edge += 1
	# The route can bridge a small gap between centrelines. Measure from the
	# junction along the outgoing edge so that gap does not skew the marker.
	var entry_s := graph.project(edge, pts[start])
	var s := minf(entry_s + ENTRANCE_M, graph.project(edge, pts[last_on_edge]))
	if s - entry_s < 4.0:
		return Vector3.INF
	var p := graph.point_at(edge, s)
	t["entrance"] = Vector3(p.x, graph.height(edge, s), p.y)
	t["entrance_start"] = cum[start]
	t["entrance_street"] = graph.e_name[edge]
	return t["entrance"]


func _find_turns() -> void:
	turns = []
	var l := total()
	# A short tail to a kerbside stop is part of the arrival, outside the turn cues.
	var stop_edge := -1
	if ids.size() >= 2 and ids[-1] < 0 and ids[-2] >= 0 and l - cum[-2] < ENTRANCE_M:
		l = cum[-2]
		stop_edge = ids[-2]
	var ring_from := 0 if not ids.is_empty() and _is_ring(ids[0]) else -1
	for k in range(1, pts.size()):
		if not ids.is_empty():
			# A roundabout's ring (Rondo ...): one turn at its entry with the exit's number.
			var on_ring := _is_ring(ids[k])
			if on_ring and ring_from < 0:
				ring_from = maxi(0, k - 1)
			elif not on_ring and ring_from >= 0:
				turns.append(_ring_turn(ring_from, k - 1, ids[k]))
				ring_from = -1
				continue
			if on_ring:
				continue
		# The last points before the tail bend with it: still the stop, on the road the car is on.
		if l - cum[k] < (ENTRANCE_M if stop_edge >= 0 and ids[k] == stop_edge and ids[k - 1] == stop_edge else 1.0):
			continue
		var deg := _bend(k, k)
		if cum[k] < TURN_ARM:
			# An activity can refresh inside the 15 m sample window. The directed
			# edges still identify the turn while the route takes that same exit.
			if ids.is_empty() or ids[k] < 0 or ids[k + 1] < 0 or ids[k] == ids[k + 1]:
				continue
			var approach := ids[k]
			var exit := ids[k + 1]
			if graph.e_b[approach] != graph.e_a[exit]:
				continue
			deg = rad_to_deg(graph.direction(approach, graph.e_s1[approach]).angle_to(graph.direction(exit, graph.e_s0[exit])))
		if absf(deg) < TURN_DEG:
			continue
		if not turns.is_empty() and cum[k] - float(turns[-1]["end"]) < TURN_MERGE and int(turns[-1]["exit"]) == 0:
			var last: Dictionary = turns[-1]
			last["end"] = cum[k]
			last["i"] = k
			# Bends close together are one turn: the way in against the way out over all of them.
			last["deg"] = _bend(int(last["first"]), k)
			last["side"] = _side(float(last["deg"]))
			continue
		turns.append({"at": cum[k], "end": cum[k], "junction": pts[k], "side": _side(deg), "deg": deg,
				"i": k, "first": k, "exit": 0, "street": null})


## The way in (TURN_ARM m before point `a`) against the way out (TURN_ARM m after point `b`), degrees.
func _bend(a: int, b: int) -> float:
	var din := (pts[a] - point_along(cum[a] - TURN_ARM)).normalized()
	var dout := (point_along(cum[b] + TURN_ARM) - pts[b]).normalized()
	return rad_to_deg(din.angle_to(dout))


## Left (-1) or right (+1) on the map (x east, z south: a positive angle turns right); a U-turn none.
static func _side(deg: float) -> int:
	if absf(deg) >= UTURN_DEG:
		return 0
	return 1 if deg > 0.0 else -1


func _is_ring(e: int) -> bool:
	return e >= 0 and not graph.e_name[e].is_empty() and graph.e_name[e].to_lower().begins_with(RING)


## Count the road exits between the entry and the junction where the route leaves the ring.
func _ring_turn(from: int, to: int, exit_edge: int) -> Dictionary:
	var ring := PackedInt32Array()
	for k in range(from, to + 1):
		if ids[k] >= 0 and _is_ring(ids[k]) and not ids[k] in ring:
			ring.append(ids[k])
	var exits := 1  # the one the route takes
	for j in ring.size() - 1:
		for f in graph.node_out[graph.e_b[ring[j]]]:
			if not _is_ring(f) and graph.node_scc[graph.e_b[f]] != 0 and f != graph.e_reverse[ring[j]]:
				exits += 1
				break
	var deg := _bend(from, to)
	return {"at": cum[from], "end": cum[to], "junction": pts[from], "side": _side(deg), "deg": deg,
			"look_at": cum[mini(from + 1, to)], "look_end": cum[to + 1],
			"i": to, "first": from, "exit": exits, "exit_edge": exit_edge, "ring_edges": ring, "street": null}
