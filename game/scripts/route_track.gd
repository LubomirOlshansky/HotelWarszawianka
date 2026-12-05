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
const UTURN_DEG := 150.0
## A roundabout's ring: route edges whose name starts with this (lower case).
const RING := "rondo "

var graph: LaneGraph
## The polyline and each point's lane edge (empty: not known, another owner's route).
var pts := PackedVector2Array()
var ids := PackedInt32Array()
## The distance along it at each point.
var cum := PackedFloat32Array()
## Its turns: {"at" (m along where it starts), "end" (where it ends), "side" (-1 left, +1 right, 0 a
## U-turn or straight over a roundabout), "deg", "i" (the point after it), "exit" (a roundabout's
## exit, 0 none), "street" (null until asked)}.
var turns: Array[Dictionary] = []
## The car's spot: the segment, the metres along, the distance from the route.
var seg := 0
var along := 0.0
var off_d := INF
var _key := ""


func _init(lane_graph: LaneGraph) -> void:
	graph = lane_graph


## Takes a polyline (and its edges); works it out again only when it changed.
func set_route(route: PackedVector2Array, edges: PackedInt32Array) -> void:
	var key := "%d %s %s" % [route.size(), route[0], route[route.size() - 1]]
	if key == _key:
		return
	_key = key
	pts = route
	ids = edges if edges.size() == route.size() else PackedInt32Array()
	seg = 0
	cum = PackedFloat32Array()
	cum.resize(route.size())
	var l := 0.0
	for k in route.size():
		if k > 0:
			l += route[k - 1].distance_to(route[k])
		cum[k] = l
	_find_turns()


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


## The first turn not yet passed (5 m past its end), -1 none.
func next_turn() -> int:
	for i in turns.size():
		if float(turns[i]["end"]) + 5.0 > along:
			return i
	return -1


## The street the route takes after turn `t`: its edge's name ("" unnamed), or, without edges (another
## owner's route), the lane found just past the turn.
func street_of(t: Dictionary, past: float) -> String:
	if t["street"] != null:
		return str(t["street"])
	var name_ := ""
	if not ids.is_empty():
		for k in range(int(t["i"]), pts.size()):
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


func _find_turns() -> void:
	turns = []
	var l := total()
	var ring_from := -1
	for k in range(1, pts.size() - 1):
		if not ids.is_empty():
			# A roundabout's ring (Rondo ...): one turn at its entry with the exit's number.
			var on_ring := _is_ring(ids[k])
			if on_ring and ring_from < 0:
				ring_from = k
			elif not on_ring and ring_from >= 0:
				turns.append(_ring_turn(ring_from, k))
				ring_from = -1
			if on_ring:
				continue
		if cum[k] < TURN_ARM or l - cum[k] < 1.0:
			continue
		var deg := _bend(k, k)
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
		turns.append({"at": cum[k], "end": cum[k], "side": _side(deg), "deg": deg, "i": k, "first": k, "exit": 0, "street": null})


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
	return e >= 0 and graph.e_name[e].to_lower().begins_with(RING)


## The ring from point `from` to `to` (the first point off it): its exits (the junctions where a road
## leaves the ring) counted to the one the route takes.
func _ring_turn(from: int, to: int) -> Dictionary:
	var ring := PackedInt32Array()
	for k in range(from, to):
		if ids[k] >= 0 and _is_ring(ids[k]) and not ids[k] in ring:
			ring.append(ids[k])
	var exits := 1  # the one the route takes
	for j in ring.size() - 1:
		for f in graph.node_out[graph.e_b[ring[j]]]:
			if not _is_ring(f) and graph.node_scc[graph.e_b[f]] != 0 and f != graph.e_reverse[ring[j]]:
				exits += 1
				break
	var deg := _bend(from, to)
	return {"at": cum[from], "end": cum[to], "side": _side(deg), "deg": deg, "i": to, "first": from, "exit": exits, "street": null}
