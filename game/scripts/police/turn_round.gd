extends RefCounted
## The chasers turn round (F 2026-12-22, "smarter police" item 1): the player who turned back, or
## crossed over to the other carriageway, is followed at once and not by way of the next junctions
## (a chaser went on the wrong way for good: 400 m behind after 15 s on Wybrzeże Kościuszkowskie).
##
## police/chase_route.gd ticks it five times a second. For each chaser whose way on to the goal is
## GAIN m longer than the way back it picks the place: on one road (lanes side by side) where it can
## stop, across a strip between two carriageways the next place of `data/turn_gaps.json`, where
## nothing stands in the car's way (tools/bake_turn_gaps.py). The Driver brakes for it (`turn_v`,
## `turn_s`, traffic.gd `_drive`) and turns there when the lanes are free (`traffic.turn_round`).

const LaneGraph := preload("res://scripts/lane_graph.gd")
const Traffic := preload("res://scripts/traffic.gd")
const GAPS_PATH := "res://data/turn_gaps.json"

## The way back must save GAIN m of the way on (the turn itself costs about 5 s).
const GAIN := 80.0
## Asked for on TICKS ticks running before it brakes, and not again within REST s of a turn.
const TICKS := 2
const REST := 4.0
## A strip narrower than STRIP m between the two roads' lanes is no strip (tools/bake_turn_gaps.py).
const STRIP := 1.5
## It looks for a place this far on (m).
const AHEAD := 120.0
## The turn's speed by its width (m across): the tyres hold GRIP m/s² (m/s, least and most).
const GRIP := 8.0
const SPEED := Vector2(4.5, 9.0)
## The player still coming the other way is let past first: PAST m beyond the turn's far end.
const PAST := 5.0
## A place whose stored start lies further than this from the graph's is of another map (m).
const FITS := 2.0

var graph: LaneGraph
var traffic
## edge -> [s, edge it comes out on, m along it, ...] in order of s.
var _gaps := {}
var _asked := {}
var _rest := {}


func setup(lane_graph: LaneGraph, traffic_node) -> void:
	graph = lane_graph
	traffic = traffic_node
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(GAPS_PATH))
	if data is Dictionary:
		read_gaps(data.get("gaps", []))


## Keeps the places that fit the graph; returns how many do not (another map's file).
func read_gaps(rows: Array) -> int:
	_gaps.clear()
	var lost := 0
	for r: Array in rows:
		var e := int(r[0])
		var f := int(r[2])
		if e >= graph.e_len.size() or f >= graph.e_len.size() \
				or graph.point_at(e, r[1], graph.lane_offset(e, 0)).distance_to(Vector2(r[4], r[5])) > FITS:
			lost += 1
			continue
		var at: PackedFloat32Array = _gaps.get(e, PackedFloat32Array())
		at.append_array(PackedFloat32Array([r[1], f, r[3]]))
		_gaps[e] = at
	return lost


func forget(d) -> void:
	_asked.erase(d)
	_rest.erase(d)
	if d != null:
		d.turn_v = 0.0


## Every perception tick: `racers` (the chase's session's) after the player's car on street `street`
## (-1: on none) at `p`; `live` false: that is only where it was last seen, no car is coming by.
func tick(racers: Array, street: int, p: Vector2, clock: float, live := true) -> void:
	for r in racers:
		var d = r.d
		if d == null:
			continue
		var place := Vector3(-1.0, 0.0, 0.0)
		if street >= 0 and d.active and not d.parked and not d.held and not d.in_conn and d.back == Traffic.BACK_NONE \
				and d.edge != street and not d.route.is_empty() and clock >= float(_rest.get(d, -INF)):
			place = _place(d)
		if place.x < 0.0:
			_asked.erase(d)
			d.turn_v = 0.0
			continue
		_asked[d] = int(_asked.get(d, 0)) + 1
		if _asked[d] < TICKS:
			continue
		var f := int(place.x)
		var from := graph.point_at(d.edge, place.y, d.off_target)
		var over := graph.point_at(f, place.z, graph.lane_offset(f, 0))
		var speed := clampf(sqrt(GRIP * from.distance_to(over) * 0.5), SPEED.x, SPEED.y)
		d.turn_v = speed
		d.turn_s = place.y
		if d.s < place.y - 1.5 or d.v > speed + 1.0 or (live and _coming(f, place.z, street, p)):
			continue
		if traffic.turn_round(d, f, place.z, speed):
			_asked.erase(d)
			_rest[d] = clock + REST
			d.turn_v = 0.0


## The place chaser d turns round at: [edge it comes out on, m along its street, m along that
## edge]; x -1 when the way on is as good, or there is no place.
func _place(d) -> Vector3:
	var none := Vector3(-1.0, 0.0, 0.0)
	var e: int = d.edge
	var on: float = graph.e_len[e] - d.s + d.route[graph.e_b[e]]
	var stop: float = d.s + d.v * Traffic.TURN_LEAD + maxf(d.v * d.v - SPEED.x * SPEED.x, 0.0) / (2.0 * Traffic.TURN_BRAKE)
	if d.turn_v > 0.0:
		stop = minf(stop, d.turn_s)  # (it brakes for that place already)
	stop = maxf(stop, d.s)
	var rev := graph.e_reverse[e]
	if rev >= 0 and beside(graph, e):
		if stop > graph.e_s1[e] - 4.0:
			return none
		return _worth(on, d, rev, stop, graph.e_len[e] - stop)
	var at: PackedFloat32Array = _gaps.get(e, PackedFloat32Array())
	for i in range(0, at.size(), 3):
		if at[i] >= stop - 1.0 and at[i] < d.s + AHEAD:
			return _worth(on, d, int(at[i + 1]), at[i], at[i + 2])
	return none


func _worth(on: float, d, f: int, s: float, to_s: float) -> Vector3:
	var back: float = s - d.s + graph.e_len[f] - to_s + d.route[graph.e_b[f]]
	return Vector3(f, s, to_s) if back < INF and on - back > GAIN and graph.e_shut[f] == INF else Vector3(-1.0, 0.0, 0.0)


## The player's car, on the very road the turn comes out on, has not come by yet.
func _coming(f: int, to_s: float, street: int, p: Vector2) -> bool:
	if f != street:
		return false
	return (p - graph.point_at(f, to_s, 0.0)).dot(graph.direction(f, to_s)) < PAST


## Whether edge e and the road the other way are one road: no strip between their lanes.
static func beside(g: LaneGraph, e: int) -> bool:
	var rev := g.e_reverse[e]
	return g.lane_offset(e, 0) - g.e_lw[e] * 0.5 + g.lane_offset(rev, 0) - g.e_lw[rev] * 0.5 < STRIP
