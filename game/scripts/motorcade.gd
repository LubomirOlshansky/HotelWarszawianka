extends RefCounted
## A Warsaw column in road life's emergency slot. Five registered traffic cars use the town's
## ordinary car batch and give-way rules. The silver escorts are traffic drivers, with no police role.

const Traffic := preload("res://scripts/traffic.gd")
const Models := preload("res://scripts/models.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Rules := preload("res://scripts/road_rules.gd")
const Exposure := preload("res://scripts/street_exposure.gd")

const KIND := &"motorcade"
const SHARE := 0.25
const COUNT := 5
const LAST_LIMO := 3
const GAP := 14.0
const TOP := 19.0
const LIFE := 42.0
const COLOUR := Color("#a9c9f6")
enum Ending { KEBAB, BUS }

var life: Node
var on := true
var ready_at := 0.0
var sent := 0
var cars: Array[Traffic.Driver] = []
var stands := PackedVector2Array()
var _generations := PackedInt32Array()
var _bag: Array[int] = []
var _ending := {}
var _bus: Traffic.Driver
var _bus_generation := -1
var _age := 0.0
var _stopped_for := 0.0
var _whoop := false
var _spoke := false
var _answered := false


func _init(owner: Node) -> void:
	life = owner


func active() -> bool:
	return not cars.is_empty()


func rested() -> bool:
	return life._clock >= ready_at


func send(v: Array, near: bool) -> bool:
	if not on or life._big_out() or life._peer_active() or not rested() or life._quiet_new(v):
		return false
	var road: Dictionary = life._player_road()
	if road.is_empty():
		return false
	var graph: LaneGraph = life.graph
	var traffic: Traffic = life.traffic
	var me: Vector3 = v[0]
	var way: Vector2 = road["fwd"]
	var opposite := graph.snap(_flat(me), 17.0, -way, true, false, true, true, me.y)
	var ways: Array[Dictionary] = [road]
	if not opposite.is_empty() and graph.direction(opposite[0], opposite[2]).dot(way) < -0.85:
		ways.append({"e": opposite[0], "s": opposite[2], "fwd": -way})
		if life._rng.randf() < (0.65 if near else 0.5):
			ways.reverse()
	var first_ending: int
	if _bag.is_empty():
		_bag = [Ending.KEBAB, Ending.BUS]
		if life._rng.randf() < 0.5:
			_bag.reverse()
	first_ending = _bag[0]
	for way_road in ways:
		var e: int = way_road["e"]
		var s: float = way_road["s"]
		if not _wide(graph, e):
			continue
		var spots := _start_spots(e, s, near)
		if spots.size() != COUNT:
			continue
		var front: Dictionary = spots[0]
		var goal := _goal(graph, way_road, front)
		if goal.is_empty():
			continue
		var gag := _kebab(graph, traffic, way_road, goal) if first_ending == Ending.KEBAB 				else _bus_spot(graph, traffic, way_road, goal)
		if gag.is_empty():
			gag = _bus_spot(graph, traffic, way_road, goal) if first_ending == Ending.KEBAB 					else _kebab(graph, traffic, way_road, goal)
		if gag.is_empty() or not _stage(traffic, spots, goal, gag):
			continue
		_bag.erase(int(gag["kind"]))
		gag["goal"] = goal
		_ending = gag
		_age = 0.0
		_stopped_for = 0.0
		_whoop = false
		_spoke = false
		_answered = false
		life._recency.reset_action()
		sent += 1
		_report(Exposure.Stage.PLACED)
		var serial := sent
		_report(Exposure.Stage.ACTION, func() -> Array[Vector3]: return _points() if active() and sent == serial else [])
		life._log("kolumna %d on %s, %s" % [sent, graph.e_name[e], "kebab" if gag["kind"] == Ending.KEBAB else "bus"])
		return true
	return false


func _start_spots(e: int, s: float, near: bool) -> Array[Dictionary]:
	var graph: LaneGraph = life.graph
	var traffic: Traffic = life.traffic
	for back: float in ([40.0, 55.0, 72.0] if near else [75.0, 98.0, 123.0]):
		var spot: Dictionary = life._behind(e, s, back)
		var spots: Array[Dictionary] = []
		for i in COUNT:
			if spot.is_empty():
				break
			var edge: int = spot["e"]
			var at: float = spot["s"]
			var p := graph.point_at(edge, at, graph.lane_offset(edge, 1)) if _wide(graph, edge) else Vector2.INF
			if not p.is_finite() or graph.closed_at(edge, at - 3.5) or graph.closed_at(edge, at + 3.5) 					or not traffic.lane_free(edge, 1, at - 6.0, at + 6.0, 0.0) 					or (not near and traffic.moment_visible(Vector3(p.x, graph.height(edge, at), p.y), life.car.global_position.y)):
				break
			if not spots.is_empty() and (spots[-1]["p"] as Vector2).distance_to(p) < 11.0:
				break
			spot["p"] = p
			spots.append(spot)
			spot = life._behind(edge, at, GAP)
		if spots.size() == COUNT:
			return spots
	return []


## A bounded route through the player's carriageway and out beyond the viewing distance.
func _goal(graph: LaneGraph, road: Dictionary, front: Dictionary) -> Dictionary:
	for ahead: float in [150.0, 110.0, 80.0]:
		var point: Dictionary = life._ahead(road["e"], road["s"], ahead)
		if point.is_empty() or not _wide(graph, point["e"]):
			continue
		var e: int = point["e"]
		var node := graph.e_b[e]
		var dist := graph.distances_to(node, 1000.0, false)
		if life.passes(front["e"], front["s"], dist, road, ahead - 10.0, 2):
			return {"node": node, "dist": dist}
	return {}


## The last saloon peels off after the pass. Look for a stand on a side street along
## the column's route, then use traffic's kerb stop to pull in where it can be seen.
func _kebab(g: LaneGraph, traffic: Traffic, road: Dictionary, goal: Dictionary) -> Dictionary:
	var e: int = road["e"]
	var s: float = road["s"]
	var dist: PackedFloat32Array = goal["dist"]
	var ahead := g.e_s1[e] - s
	for hop in 6:
		if ahead > 155.0:
			break
		var next := _on_route(g, e, dist)
		if ahead >= 16.0:
			for side: int in g.node_out[g.e_b[e]]:
				if side == next or side == g.e_reverse[e] or g.e_cf[side] != 0 or g.e_access[side] != 0 \
						or g.e_tn[side] >= 0 or g.e_dk[side] >= 0 or g.e_lanes[side] <= 0:
					continue
				var stop := _stand_stop(g, traffic, side)
				if stop.is_empty():
					continue
				var diversion := g.distances_to(g.e_b[side], 650.0, false)
				if life.passes(e, g.e_s1[e] - 5.0, diversion, stop, 1.0):
					stop.merge({"kind": Ending.KEBAB, "fork": e, "dist": diversion})
					return stop
		if next < 0 or not _wide(g, next) or not is_finite(dist[g.e_b[next]]):
			break
		e = next
		ahead += g.e_s1[e] - g.e_s0[e]
	return {}


func _stand_stop(g: LaneGraph, traffic: Traffic, e: int) -> Dictionary:
	var lane := g.e_lanes[e] - 1
	for stand in stands:
		if stand.distance_squared_to(g.node_pos[g.e_a[e]]) > 100.0 * 100.0:
			continue
		var at := g.project(e, stand)
		var kerb := g.point_at(e, at, g.lane_offset(e, lane) + g.e_lw[e] * 0.5)
		if stand.distance_squared_to(kerb) <= 24.0 * 24.0 and at >= g.e_s0[e] + 8.0 \
				and at <= minf(g.e_s0[e] + 75.0, g.e_s1[e] - 7.0) and not g.closed_at(e, at) \
				and traffic.lane_free(e, lane, at - 7.0, at + 5.0, 0.0):
			return {"e": e, "s": at}
	return {}


static func _on_route(g: LaneGraph, e: int, dist: PackedFloat32Array) -> int:
	var best := -1
	var cost := INF
	for f: int in g.node_out[g.e_b[e]]:
		if f == g.e_reverse[e] or g.closed.has(f):
			continue
		var score := g.e_len[f] + dist[g.e_b[f]]
		if score < cost:
			cost = score
			best = f
	return best


## A bus with its hazards on, in the column's lane near the encounter. Real traffic queues behind it.
func _bus_spot(g: LaneGraph, traffic: Traffic, road: Dictionary, goal: Dictionary) -> Dictionary:
	var dist: PackedFloat32Array = goal["dist"]
	for ahead: float in [61.0, 68.0, 76.0, 48.0]:
		var spot: Dictionary = life._ahead(road["e"], road["s"], ahead)
		if spot.is_empty() or not _wide(g, spot["e"]):
			continue
		var e: int = spot["e"]
		var s: float = spot["s"]
		if s - 12.0 < g.e_s0[e] or s + 13.0 > g.e_s1[e] or g.closed_at(e, s) 				or not g.crossing_site_clear(e, s, 8.0) or not traffic.lane_free(e, 1, s - 15.0, s + 10.0, 0.0) 				or not life.passes(road["e"], road["s"], dist, spot, 10.0, 2):
			continue
		return {"kind": Ending.BUS, "e": e, "s": s}
	return {}


func _stage(traffic: Traffic, spots: Array[Dictionary], goal: Dictionary, gag: Dictionary) -> bool:
	var dist: PackedFloat32Array = goal["dist"]
	var road := {"e": spots[0]["e"], "s": spots[0]["s"]}
	for spot: Dictionary in spots:
		if not life.passes(spot["e"], spot["s"], dist, road, 10.0, 2):
			return false
	for i in COUNT:
		var escort := i == 0 or i == COUNT - 1
		var e: int = spots[i]["e"]
		var s: float = spots[i]["s"]
		var dress := Traffic.DRESS_ESCORT if escort else Traffic.DRESS_LIMO
		var paint := Models.POLICE_SILVER if escort else Color("#151821")
		var d := traffic.add_car(e, 1, s, 2 if escort else 1, paint, dress)
		if d == null:
			_release(traffic, true)
			return false
		if not escort:
			d.size.z *= 1.12
			d.length = d.size.z
		life._arm(d)
		d.race_top = TOP
		d.cuts.clear()
		d.race_wrong = 0
		d.race_headway = 0.35
		traffic.race_to(d, goal["node"], dist)
		d.v = TOP - 1.0
		traffic.set_lights(d, escort)
		cars.append(d)
		_generations.append(d.generation)
	if gag["kind"] == Ending.BUS:
		_bus = traffic.add_car(gag["e"], 1, gag["s"], Models.BUS_SOLO, Color.WHITE, Traffic.DRESS_NONE, Traffic.Kind.BUS)
		if _bus == null:
			_release(traffic, true)
			return false
		_bus_generation = _bus.generation
		var front := cars[0]
		traffic.send_to_stop(front, gag["e"], float(gag["s"]) - 8.5, dist, INF, 0.0)
		_bus.held = true
		_bus.flees = true  # a stopped bus cannot pull over when the siren reaches it
		_bus.indicator = Traffic.Indicator.HAZARDS
	return true


func step(dt: float, v: Array) -> void:
	var traffic: Traffic = life.traffic
	_age += dt
	if life._quiet_new(v) or _age >= LIFE:
		end()
		return
	for i in COUNT:
		if not cars[i].active or cars[i].generation != _generations[i] or life.graph.closed_at(cars[i].edge, cars[i].s):
			end()
			return
	var front := cars[0]
	var tail := cars[-1]
	var me: Vector3 = v[0]
	var seen := traffic.moment_visible(front.pos, me.y) or traffic.moment_visible(cars[1].pos, me.y)
	var visible_pair := traffic.moment_visible(cars[1].pos, me.y) and traffic.moment_visible(cars[2].pos, me.y)
	life._recency.observe(visible_pair, dt, KIND, _flat(cars[1].pos), true)
	if not _whoop and front.pos.distance_squared_to(me) < 65.0 * 65.0:
		_whoop = true
		if life.sfx != null:
			life.sfx.play_at("police_whoop", front.pos)
	if not _spoke and seen:
		var speaker := traffic.yielding_near(front.edge, front.s, me)
		if speaker != null:
			life._street_line(speaker, "motorcade", COLOUR)
			_spoke = true
	_pace(traffic)
	if _ending["kind"] == Ending.BUS:
		_bus_step(dt, front)
	else:
		_kebab_step(dt, traffic, cars[LAST_LIMO])
	var finished: bool = _answered and (_ending["kind"] == Ending.BUS or _stopped_for >= 5.0)
	if finished and (tail.arrived or tail.pos.distance_squared_to(me) > 105.0 * 105.0) 			and not traffic.on_screen(tail.pos, tail.size.y):
		end()


func _pace(traffic: Traffic) -> void:
	for i in COUNT:
		var car := cars[i]
		car.away_debt = 0.0
		if car.halt_e >= 0:
			continue
		if i == 0:
			car.race_top = TOP
			continue
		var ahead := cars[i - 1]
		if ahead.halt_e >= 0 or ahead.dress == Traffic.DRESS_LIMO_PARKED:
			ahead = cars[i - 2]
		var gap := traffic.remaining(car) - traffic.remaining(ahead)
		if not is_finite(gap):
			gap = ahead.pos.distance_to(car.pos)
		var spacing := GAP * 2.0 if ahead != cars[i - 1] else GAP
		car.race_top = clampf(ahead.v + (gap - spacing) * 0.55, 3.0, TOP + 1.0)


func _bus_step(dt: float, front: Traffic.Driver) -> void:
	if _bus == null or not _bus.active or _bus.generation != _bus_generation:
		_answered = true
		return
	if front.edge == _bus.edge and not front.in_conn and _bus.s - front.s < 20.0 and front.v < 1.1:
		_stopped_for += dt
	if _stopped_for >= 2.5 or _age >= 25.0:
		_report(Exposure.Stage.RESPONDED)
		var main: Dictionary = _ending["goal"]
		var traffic: Traffic = life.traffic
		traffic.let_go(front)
		front.persistent = true
		traffic.race_to(front, main["node"], main["dist"])
		_release_bus(traffic, false)
		_answered = true


func _kebab_step(dt: float, traffic: Traffic, limo: Traffic.Driver) -> void:
	if not _ending.get("sent", false) and not limo.in_conn and limo.edge == int(_ending["fork"]):
		traffic.send_to_stop(limo, _ending["e"], _ending["s"], _ending["dist"], INF, 0.65)
		_ending["sent"] = true
	if limo.halting and not _answered:
		limo.dress = Traffic.DRESS_LIMO_PARKED
		limo.indicator = Traffic.Indicator.HAZARDS
		life._street_line(limo, "motorcade", COLOUR, "kebab")
		_report(Exposure.Stage.RESPONDED)
		_answered = true
	if limo.halting:
		_stopped_for += dt


func end() -> void:
	_report(Exposure.Stage.CLEARED)
	_release(life.traffic, false)
	life._rest_motorcade()


func _release(traffic: Traffic, drop: bool) -> void:
	for i in cars.size():
		var d := cars[i]
		if d.generation != _generations[i]:
			continue
		if drop or not d.active or not traffic.on_screen(d.pos, d.size.y):
			traffic.drop_parked(d)
		else:
			traffic.set_lights(d, false)
			if d.halt_e >= 0:
				traffic.let_go(d)
			traffic.to_town(d)
			d.persistent = false
			d.dress = Traffic.DRESS_NONE
			d.indicator = Traffic.Indicator.OFF
	cars.clear()
	_generations.clear()
	_release_bus(traffic, drop)


func _release_bus(traffic: Traffic, drop: bool) -> void:
	if _bus != null and _bus.generation == _bus_generation:
		if drop or not _bus.active:
			traffic.drop_parked(_bus)
		else:
			_bus.held = false
			_bus.flees = false
			_bus.persistent = false
			_bus.indicator = Traffic.Indicator.OFF
	_bus = null


func _points() -> Array[Vector3]:
	var out: Array[Vector3] = []
	for i in cars.size():
		var d := cars[i]
		out.append(d.pos if d.active and d.generation == _generations[i] else Vector3.INF)
	return out


func _report(stage: Exposure.Stage, anchor: Variant = null) -> void:
	Exposure.report(&"road_life", KIND, sent, stage, anchor, false, "", Exposure.Moment.MAJOR, 2)


static func _wide(g: LaneGraph, e: int) -> bool:
	return g.e_lanes[e] == 2 and g.e_tn[e] < 0 and g.e_dk[e] < 0 and g.e_bridge[e] == 0 and g.e_cf[e] == 0


static func _flat(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)
