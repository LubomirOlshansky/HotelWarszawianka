extends RefCounted
## Sampled lane routes and Point drivers, including the careful driver from check_lane_drive. Sends screen-space stick
## input through DriveControls in Point mode. Classic is the game's default.
## The caller owns physics, finish checks and any recovery. This driver never places the car.

const Car := preload("res://scripts/car.gd")
const DriveControls := preload("res://scripts/drive_controls.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const RaceLine := preload("res://scripts/race_line.gd")

const STEP := 3.0
const LOOK := 5.0
const BEND_AHEAD := 35.0


## The lane and connector samples, tagged with their road for the contact log.
class Route:
	var points := PackedVector3Array()
	var edges := PackedInt32Array()
	var error := ""
	var links := 0

	## Sample the lane from s up to its end (or a finish on the edge).
	func road(graph: LaneGraph, edge: int, lane: int, s: float, end: float) -> void:
		var off := graph.lane_offset(edge, lane)
		while s < end:
			var q := graph.point_at(edge, s, off)
			points.append(Vector3(q.x, graph.height(edge, s), q.y))
			edges.append(edge)
			s += STEP

	## Sample the curve between two lane endpoints, excluding the endpoints themselves.
	func connector(graph: LaneGraph, from: int, to: int, curve: PackedVector2Array) -> void:
		var h0 := graph.height(from, graph.e_s1[from])
		var h1 := graph.height(to, graph.e_s0[to])
		var n := maxi(2, int(LaneGraph.bezier_length(curve) / STEP))
		for k in range(1, n):
			var u := float(k) / n
			var q := LaneGraph.bezier(curve, u)
			points.append(Vector3(q.x, lerpf(h0, h1, u), q.y))
			edges.append(to)


## The shortest lane path through a list of junctions, starting on lane 0.
static func through_nodes(graph: LaneGraph, stops: PackedInt32Array) -> Route:
	var route := Route.new()
	var prev := -1
	var lane := 0
	for i in stops.size() - 1:
		var goal := stops[i + 1]
		var dist := graph.distances_to(goal)
		var node := stops[i]
		var guard := 0
		while node != goal:
			var best := road_next(graph, node, dist)
			guard += 1
			if best < 0 or guard > 5000:
				route.error = "no lane path from node %d to %d" % [node, goal]
				return route
			if prev >= 0:
				var next := graph.next_lane(prev, lane, best)
				route.connector(graph, prev, best, graph.connector(prev, lane, best, next))
				lane = next
			route.road(graph, best, lane, graph.e_s0[best], graph.e_s1[best])
			prev = best
			node = graph.e_b[best]
	return route


## The shortest road out of a junction given the distances to the next target.
static func road_next(graph: LaneGraph, node: int, dist: PackedFloat32Array) -> int:
	var best := -1
	var cost := INF
	for e: int in graph.node_out[node]:
		var next_cost := graph.e_len[e] + dist[graph.e_b[e]]
		if next_cost < cost:
			cost = next_cost
			best = e
	return best


var index := 0
var offset := 0.0
var _path: PackedVector3Array
var _controls := DriveControls.new()
var _rng := RandomNumberGenerator.new()
var _cohort: String
var _react := 0.0
var _stick := Vector2.ZERO
var _brake := false
var _line := RaceLine.Path.new()


## The default cohort keeps the original lane check's steering and braking.
func _init(path: PackedVector3Array, cohort := "careful", seed := 0) -> void:
	_path = path
	_cohort = cohort
	_rng.seed = seed
	_controls.scheme = DriveControls.POINT


## Measure the sampled line in ground metres. The faster bots use the same corner speed and
## backward braking pass as the rival line, with the real player's steering and brakes.
func prepare(graph: LaneGraph, car: Car, cruise: float) -> void:
	var metres := 0.0
	for p: Vector3 in _path:
		var at := Vector2(p.x, p.z)
		if not _line.pt.is_empty():
			metres += at.distance_to(_line.pt[-1])
		_line.pt.append(at)
		_line.gm.append(metres)
	_line.turn = RaceLine.turns(_line.pt, _line.gm)
	if _cohort not in ["pro", "avg"]:
		return
	var lateral := cruise * car.max_turn(cruise)
	if car.weighty:
		lateral = minf(lateral, car.turn_pull * 1.08 * car.grip_mult * car.road_grip())
	# Realnie brakes as car.gd `grounded_brake` (the winter plan, 2026-12-22); its town-speed share,
	# the weakest on snow, plans the whole line (conservative above BRAKE_TAPER_FROM).
	var brake := Car.GR_BRAKE * car.grounded_brake(0.0) if car.weighty else car.brake_decel * car.road_brake(0.15)
	var yaw_limit := car.max_turn(2.0)
	for angle: float in _line.turn:
		# At low speed the steering's yaw cap can bind before its lateral limit.
		_line.fix.append(minf(cruise, yaw_limit * RaceLine.RUN / maxf(angle, 0.0001)))
	var average := _cohort == "avg"
	RaceLine.new(graph).speeds(_line, lateral * (0.7 if average else 1.0), brake * (0.65 if average else 1.0))


func route_length() -> float:
	return _line.gm[-1]


## Attribute time to corners of roughly 40 m radius or tighter on the planned line.
func in_corner() -> bool:
	return _line.turn[index] >= RaceLine.RUN / 40.0


func _approach_speed(pos: Vector3) -> float:
	# Project onto the nearby segment so braking follows distance within a sample as well.
	var point := Vector2(pos.x, pos.z)
	var at := _line.pt[index]
	var next := mini(index + 1, _path.size() - 1)
	if index > 0 and (point - at).dot(_line.pt[next] - at) <= 0.0:
		next = index - 1
	var delta := _line.pt[next] - at
	var u := clampf((point - at).dot(delta) / maxf(delta.length_squared(), 0.0001), 0.0, 1.0)
	return sqrt(lerpf(_line.v[index] * _line.v[index], _line.v[next] * _line.v[next], u))


## Progress is the nearest sample within a short window ahead of the last one.
func track(p: Vector3) -> void:
	var best := index
	offset = INF
	for j in range(index, mini(index + 20, _path.size())):
		var d := Vector2(_path[j].x - p.x, _path[j].z - p.z).length()
		if d < offset:
			offset = d
			best = j
	index = best


## Aim ahead down the lane and set the stick's radius and brake from the bend ahead.
## A fixed camera yaw lets a held Point input retain the same world bearing.
func drive(car: Car, v: float, cruise: float, yaw: float, dt: float) -> float:
	var want := cruise
	_react -= dt
	if _react <= 0.0:
		var look := LOOK + v * 0.3
		var ahead := mini(index + int(ceil(look / STEP)), _path.size() - 1)
		var aim := _path[ahead] - car.global_position
		aim.y = 0.0
		var brake_slack := 4.0
		if _cohort == "avg":
			aim = aim.rotated(Vector3.UP, deg_to_rad(_rng.randf_range(-2.0, 2.0)))
			_react = _rng.randf_range(0.07, 0.12)
		elif _cohort == "novice":
			brake_slack = 1.0
			aim = aim.rotated(Vector3.UP, deg_to_rad(_rng.randf_range(-5.0, 5.0)))
			_react = _rng.randf_range(0.12, 0.22)
		if not _line.v.is_empty():
			want = _approach_speed(car.global_position)
			brake_slack = 0.25 if _cohort == "pro" else 0.5
		else:
			var reach := BEND_AHEAD + v + (16.0 if _cohort == "novice" else 0.0)
			want = bend_speed(bend(index, reach + (v * v / 18.0 if car.weighty else 0.0)), cruise)
			if car.weighty:
				var curve := bend(index, reach)
				if curve > 0.02:
					want = minf(want, maxf(6.0, sqrt(0.8 * car.turn_pull * reach / curve)))
		var gas := clampf(want / car.top_speed(), 0.0, 1.0)
		var screen := Vector2(aim.x, aim.z).rotated(deg_to_rad(yaw))
		_stick = screen.normalized() * lerpf(DriveControls.DEAD, DriveControls.FULL, gas) if aim.length() > 0.5 else Vector2.ZERO
		_brake = v > want + brake_slack
	_controls.drive(car, _stick, _stick != Vector2.ZERO, {}, false, _brake, yaw, dt)
	return want


## The sharpest heading change in radians over the next ahead metres.
func bend(i: int, ahead: float) -> float:
	var worst := 0.0
	var steps := int(ahead / STEP)
	var j0 := mini(i + 1, _path.size() - 1)
	var d0 := Vector2(_path[j0].x - _path[i].x, _path[j0].z - _path[i].z)
	for k in range(2, steps):
		var j := i + k
		if j + 1 >= _path.size():
			break
		var d := Vector2(_path[j + 1].x - _path[j].x, _path[j + 1].z - _path[j].z)
		if d.length() > 0.01 and d0.length() > 0.01:
			worst = maxf(worst, absf(d0.angle_to(d)))
	return worst


## The careful driver's speed for the sharpest bend ahead, at most cruise.
static func bend_speed(angle: float, cruise: float) -> float:
	if angle > deg_to_rad(70.0):
		return 6.0
	if angle > deg_to_rad(40.0):
		return 9.0
	if angle > deg_to_rad(20.0):
		return minf(cruise, 14.0)
	return cruise
