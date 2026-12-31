extends SceneTree
## Works that take one lane of a street for a while (lane_graph.gd `close_lane`, `reopen_lane`,
## `works_fit`): what the graph refuses, what keeps out of the closed stretch (targets, the drawn
## route, lane changes, parked cars), and cars on four real streets that merge past it, none inside,
## none stuck, and use the lane again once it is open.
##   godot --headless --path game --script res://tools/check_lane_works.gd -- --nosave

const LaneGraph := preload("res://scripts/lane_graph.gd")
const Traffic := preload("res://scripts/traffic.gd")
const TargetRoute := preload("res://scripts/target_route.gd")
const Jobs := preload("res://scripts/jobs.gd")
const Models := preload("res://scripts/models.gd")
const DT := 1.0 / 60.0
const LONG := 30.0
const STREETS := 4
const CARS := 10
## A car may wait this long for a gap, no more.
const PATIENCE := 20.0


class Ground extends Node3D:
	func top_height(_x: float, _z: float, _r := 0.0) -> float:
		return 0.0

	func ground_height(_x: float, _z: float) -> float:
		return 0.0

	func terrain_height(_x: float, _z: float) -> float:
		return 0.0


var failures: Dictionary[String, bool] = {}
var graph: LaneGraph


func _initialize() -> void:
	_run.call_deferred()


func _expect(ok: bool, problem: String) -> void:
	if not ok:
		failures[problem] = true


func _run() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var map := Ground.new()
	root.add_child(map)
	graph = LaneGraph.new(data["graph"], map, data)
	var fit := PackedInt32Array()
	for e in graph.e_len.size():
		var from := graph.e_s0[e] + LaneGraph.WORKS_CLEAR + 5.0
		if graph.works_fit(e, from, from + LONG):
			fit.append(e)
	_expect(fit.size() >= 20, "only %d streets have room for passing works" % fit.size())
	_rules(fit)
	var town := Traffic.new()
	var cam := Camera3D.new()
	root.add_child(cam)
	root.add_child(town)
	town.set_process(false)
	town.set_physics_process(false)
	town.spawning = false
	town.player_on_road = false
	Models.rich_road = false
	await town.setup(graph, map, cam, data)
	var longest := 0.0
	for i in STREETS:
		longest = maxf(longest, await _drive(town, cam, fit[(fit.size() - 1) * i / (STREETS - 1)]))
	town.queue_free()
	cam.queue_free()
	map.queue_free()
	await process_frame
	for p in failures:
		print("check_lane_works: ", p)
	if failures.is_empty():
		print("check_lane_works: OK (%d streets fit, longest wait %.1f s)" % [fit.size(), longest])
	quit(0 if failures.is_empty() else 1)


func _rules(fit: PackedInt32Array) -> void:
	var one := graph.e_lanes.find(1)
	_expect(not graph.close_lane(one, 0, graph.e_s0[one], graph.e_s1[one]), "the only lane of a street was closed")
	for e in fit:
		var kerb := graph.e_lanes[e] - 1
		var from := graph.e_s0[e] + LaneGraph.WORKS_CLEAR + 5.0
		var to := from + LONG
		var mid := (from + to) * 0.5
		_expect(not graph.close_lane(e, kerb, to, from) and not graph.close_lane(e, kerb + 1, from, to), "nonsense was closed")
		_expect(graph.close_lane(e, kerb, from, to), "edge %d fits but did not close" % e)
		_expect(not graph.works_fit(e, from, to), "edge %d takes works twice" % e)
		if kerb == 1:
			_expect(not graph.close_lane(e, 0, from, to), "both lanes of edge %d were closed" % e)
		var inside := graph.point_at(e, mid, graph.lane_offset(e, kerb))
		var hit := graph.snap(inside, graph.e_lw[e] + 1.5, graph.direction(e, mid))
		_expect(not hit.is_empty() and not (hit[0] == e and hit[1] == kerb), "a target snaps into the works on edge %d" % e)
		_expect(graph.works_at(inside) and not graph.works_at(graph.point_at(e, mid, graph.lane_offset(e, 0))),
				"works_at is wrong on edge %d" % e)
		_expect(not graph.lateral_move_allowed(e, kerb - 1, kerb, mid - 3.0, mid + 3.0),
				"a lane change enters the works on edge %d" % e)
		_expect(absf(graph.guide_offset(e) - graph.lane_offset(e, kerb)) > 0.5,
				"the drawn route runs through the works on edge %d" % e)
		for node_in in graph.node_in[graph.e_a[e]]:
			for lane in graph.e_lanes[node_in]:
				if graph.lane_allows(node_in, lane, e):
					_expect(graph.next_lane(node_in, lane, e) in range(0, kerb),
							"a turn from %d lands in the works' lane of %d" % [node_in, e])
		_expect(graph.reopen_lane(e, kerb, from, to) and not graph.has_lane_works(e), "edge %d stayed closed" % e)
		_expect(not graph.reopen_lane(e, kerb, from, to), "edge %d opened twice" % e)
	# The first delivery's customer who comes to meet the player, and the drawn guide's end.
	var e := fit[0]
	var kerb := graph.e_lanes[e] - 1
	var at := graph.e_s0[e] + LaneGraph.WORKS_CLEAR + 5.0
	graph.close_lane(e, kerb, at, at + LONG)
	var ring := Jobs.closer_spot(graph, e, at + 5.0 - Jobs.COME_NEAR) if at + 5.0 >= Jobs.COME_NEAR else {}
	_expect(ring.is_empty() or not graph.works_at(ring["ring"]), "the customer waits in the works")
	var guide := TargetRoute.new(null, graph)
	guide._search(graph.point_at(e, at + 15.0, graph.lane_offset(e, kerb)), 0.0, true)
	var tail := guide._line.goal_tail()
	_expect(tail.is_finite() and not graph.works_at(tail), "the guide ends in the works")
	guide.free()
	graph.reopen_lane(e, kerb, at, at + LONG)


## Cars in every lane of one street. The works appear before them, stay until all are past, then go.
func _drive(town: Traffic, cam: Camera3D, e: int) -> float:
	var kerb := graph.e_lanes[e] - 1
	var from := graph.e_s0[e] + LaneGraph.WORKS_CLEAR + 5.0
	var to := from + LONG
	var m := graph.point_at(e, from)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 160.0
	cam.look_at_from_position(Vector3(m.x + 5.0, 140, m.y), Vector3(m.x, 0, m.y))
	town.player_pos = Vector3(m.x + 40.0, 0, m.y + 40.0)
	graph.close_lane(e, kerb, from, to)
	var active: Dictionary[Traffic.Driver, float] = {}
	var sent := 0
	var past := 0
	var longest := 0.0
	for tick in 90 * 60:
		if tick % 70 == 0 and sent < CARS:
			var lane := kerb - sent % 2
			var s := graph.e_s0[e] + 5.0
			var d := town.add_car(e, lane, s, 0, Color.WHITE) if _room(active, e, s) else null
			if d != null:
				d.v = 7.0
				active[d] = 0.0
				sent += 1
		town._process(DT)
		for d: Traffic.Driver in active.keys():
			if not d.active:
				_expect(false, "a car vanished before the works on edge %d" % e)
				active.erase(d)
			elif d.edge != e or d.s > to + 6.0:
				past += 1
				town.remove(d)
				active.erase(d)
			else:
				_expect(not graph.works_at(Vector2(d.pos.x, d.pos.z)), "a car drove into the works on edge %d" % e)
				active[d] = active[d] + DT if d.v < 0.3 else 0.0
				longest = maxf(longest, active[d])
		if sent == CARS and active.is_empty():
			break
		if tick % 240 == 0:
			await process_frame
	_expect(past == CARS, "%d of %d cars passed the works on edge %d" % [past, CARS, e])
	_expect(longest <= PATIENCE, "a car waited %.1f s at the works on edge %d" % [longest, e])
	graph.reopen_lane(e, kerb, from, to)
	var again := town.add_car(e, kerb, from + 5.0, 0, Color.WHITE)
	_expect(again != null and again.lane == kerb, "the lane of edge %d is not used again" % e)
	if again != null:
		town.remove(again)
	# Works that appear in front of cars already in that lane, one behind the other, others beside them.
	for shift in 3:
		var there: Array[Traffic.Driver] = []
		for i in 4:
			var at := graph.e_s0[e] + 7.0 + 12.0 * int(i / 2) + shift
			# (The last time round it is one long bus. It needs WORKS_ROOM before the works.)
			var bus := shift == 2 and i == 0
			if shift == 2 and i == 2:
				continue
			var d := town.add_bus(e, kerb, from - LaneGraph.WORKS_ROOM) if bus else town.add_car(e, kerb - i % 2, at, 0, Color.WHITE)
			if d != null:
				d.v = 7.0
				there.append(d)
		_expect(there.size() >= 3 and there[0].lane == kerb and graph.close_lane(e, kerb, from, to),
				"no cars before new works on edge %d" % e)
		for tick in 40 * 60:
			town._process(DT)
			for d: Traffic.Driver in there.duplicate():
				if d.active and d.edge == e and d.s <= to + 6.0:
					_expect(not graph.works_at(Vector2(d.pos.x, d.pos.z)), "a car before new works drove into them on edge %d" % e)
				else:
					_expect(d.active, "a car before new works vanished on edge %d" % e)
					town.remove(d)
					there.erase(d)
			if there.is_empty():
				break
		for d in there:
			_expect(false, "a car before new works on edge %d never passed (lane %d, s %.1f of %.1f)" % [e, d.lane, d.s, from])
			town.remove(d)
		graph.reopen_lane(e, kerb, from, to)
	print("  edge %d: %d lanes, %d cars past, longest wait %.1f s" % [e, kerb + 1, past, longest])
	return longest


func _room(active: Dictionary[Traffic.Driver, float], e: int, s: float) -> bool:
	for d: Traffic.Driver in active:
		if d.edge == e and absf(d.s - s) < 10.0:
			return false
	return true
