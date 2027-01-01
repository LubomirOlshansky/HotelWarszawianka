extends Node
## Cars that come out of yards and car parks (F 2026-12-23, docs/design/parking-cars.md step 1).
##
## A pool car stands in a driveway ahead of the player, out of view. As they come near it rolls to
## the street, stops with its nose at the lane, indicates and waits for a gap. It turns out with the
## traffic, onto the nearest lane, and drives off as ordinary traffic. A player who slows for it
## lets it out and is thanked with the hazard lamps; one who honks or drives on makes it wait.
##
## Where, and along what path, is game/data/parking_moves.json (tools/parking_moves.py makes it from
## the map and explains the fields); nothing is searched for here. This script decides and steers.
## traffic.gd still owns the car (`add_yard_car`, `steer_parked`, `hold_lane`, `hand_over`).
##
## The player is never surprised: the car goes only when they have passed, are slow with room to
## stop, or need longer to arrive than the whole move, the pull away and SPARE. Whatever is in the
## next metres of its path stops it.
##
## Cost: a choice twice a second and at most MOVERS cars steered; ordinary cars get no new test.

const FollowCamera := preload("res://scripts/follow_camera.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const RouteAhead := preload("res://scripts/route_ahead.gd")
const Traffic := preload("res://scripts/traffic.gd")

const DATA := "res://data/parking_moves.json"
## The switch: false ships the game without them (over +0.25 ms of scripts on the A56, or F's word).
const ON := true
const MOVERS := 2
const TICK := 0.5
const LOOK := 0.1
## Moving seconds between one car seen going out and the next one placed.
const GAP := Vector2(18.0, 40.0)
## And after a look at the road ahead that found no place.
const RETRY := 1.0
## Rear axle to tail (tools/parking_moves.py REAR), and the path's sample length.
const TAIL := 1.0
const PIECE := 0.25
## m/s and m/s²: down the drive, round the turn, off along the lane; brakes, brakes for a person.
const ROLL_V := 3.4
const TURN_V := 4.2
const PULL := 1.9
const BRAKE := 2.4
const HARD := 7.0
## The car starts to roll when the player is this many seconds, or metres, from it.
const ROLL_ETA := 11.0
const ROLL_NEAR := 75.0
## The player's spare time over the whole move, and the time the pull up to town speed costs them.
const SPARE := 2.0
const PULL_AWAY := 3.0
## In the other lane they only need the swing of its nose to be over.
const SWING := 3.0
## Slowing for it: under this speed, with room to stop, this near, for this long.
const LET_V := 6.0
const LET_NEAR := 40.0
const LET_FOR := 0.4
## After a honk, and after a touch, it stands this long.
const HONK_HOLD := 6.0
## (Further than LET_NEAR, so that a honk always beats slowing for it.)
const HONK_REACH := 50.0
const TOUCH_HOLD := 2.5
## It takes a gap that makes the car behind brake this hard; after PATIENCE s, a tighter one.
const GAP_BRAKE := 1.6
const GAP_BRAKE_LATE := 2.2
const PATIENCE := 8.0
## Out of view and this far off, or this far behind the player, it is taken away.
const FAR := 220.0
const LEFT_BEHIND := 60.0
const QUIET_REACH := 30.0

enum Stage { YARD, ROLL, WAIT, GO }


## One car on its way out.
class Mover:
	var row := {}
	var d: Traffic.Driver
	var path := PackedVector3Array()
	var ys := PackedFloat32Array()
	## Metres of the rear axle along the path, and where it waits and hands over.
	var at := 0.0
	var stop := 0.0
	var end := 0.0
	var v := 0.0
	var stage := Stage.YARD
	var waited := 0.0
	var hold := 0.0
	var let := 0.0
	var let_out := false
	var blocked := false
	## Film: the second it starts at, else -1.
	var film := -1.0
	var seen := false


var traffic: Traffic
var graph: LaneGraph
var map: Node3D
## [position, km/h, flying, forward m/s] of the player's vehicle.
var vehicle: Callable
## True while nothing new may start (a race, a chase, the first lesson, a story scene).
var hushed: Callable
## (Vector2, reach) -> bool: a story's entrance is near.
var entrance_near: Callable
## () -> Vector2: the active target (INF: none).
var target: Callable
## () -> Dictionary: the route shown to the player (target_route.gd `route_snapshot`).
var route: Callable
var log_on := false

var rows: Array = []
## Edge -> indexes into `rows`.
var _by_edge := {}
var movers: Array[Mover] = []
## This session: placed, seen, gone out, let out by the player, stopped by a touch.
var placed := 0
var seen := 0
var gone := 0
var let_out := 0
var touches := 0
var spent_usec := 0
var _request := RouteAhead.Request.new()
var _rng := RandomNumberGenerator.new()
var _wait := 4.0
var _t := 0.0
var _look := 0.0
var _clock := 0.0
var _last := {}
var _auto := true
var _films: Array = []


## Under `parent`, or null: no traffic, switched off, or a test run that did not ask for it.
## `flag` is --parking=: 0 (none), on, or a film's X,Z@T[;X,Z@T].
static func make(parent: Node, with: Dictionary, flag: String, normal: bool) -> Node:
	if flag == "0" or flag == "" and not (ON and normal):
		return null
	var node: Node = (load("res://scripts/parking_moves.gd") as GDScript).new()
	node.name = "ParkingMoves"
	for key: String in with:
		node.set(key, with[key])
	# Before the traffic's step, which reads where the car is.
	node.process_priority = -1
	parent.add_child(node)
	node.setup(-1, flag)
	return node


func setup(seed_value := -1, flag := "") -> void:
	if seed_value >= 0:
		_rng.seed = seed_value
	else:
		_rng.randomize()
	if rows.is_empty():
		rows = (JSON.parse_string(FileAccess.get_file_as_string(DATA)) as Dictionary)["moves"]
	for i in rows.size():
		var e := int(rows[i]["e"])
		if not _by_edge.has(e):
			_by_edge[e] = PackedInt32Array()
		_by_edge[e].append(i)
	_request.arrival = Vector2(3.0, 14.0)
	traffic.bumped_driver.connect(_on_touch)
	_auto = flag == "" or flag == "on"
	if not _auto:
		for part in flag.split(";"):
			var bits := part.split("@")
			var xz := bits[0].split(",")
			_films.append([Vector2(float(xz[0]), float(xz[1])), float(bits[1]) if bits.size() > 1 else 0.0])
		_rng.seed = 7


func _process(dt: float) -> void:
	if dt <= 0.0:
		return
	var t0 := Time.get_ticks_usec()
	step(dt)
	spent_usec += Time.get_ticks_usec() - t0


func step(dt: float) -> void:
	_clock += dt
	if movers.is_empty() and _wait > 0.0 and _films.is_empty():
		if traffic.player_vel.length_squared() > 4.0:
			_wait -= dt
		return
	_t += dt
	_look += dt
	var look := _look >= LOOK
	if look:
		_look = 0.0
	for i in range(movers.size() - 1, -1, -1):
		var m := movers[i]
		_steer(m, dt, look)
		if m.d == null:
			movers.remove_at(i)
	traffic.across.clear()
	for m in movers:
		if m.stage != Stage.YARD:
			traffic.across.append(m.d)
	traffic.people_wanted = not traffic.across.is_empty()
	if _t < TICK:
		return
	_t = 0.0
	while not _films.is_empty():
		var film: Array = _films.pop_front()
		_place(nearest(film[0]), film[1])
	if not _auto:
		return
	if traffic.player_vel.length_squared() > 4.0:
		_wait -= TICK
	if _wait <= 0.0 and movers.size() < MOVERS and not _quiet() and choose() < 0:
		_wait = RETRY


func _quiet() -> bool:
	return not traffic.player_on_road or (hushed.is_valid() and bool(hushed.call()))


## The place whose mouth is nearest to `p`.
func nearest(p: Vector2) -> int:
	var best := -1
	var near := INF
	for i in rows.size():
		var d := p.distance_squared_to(mouth(rows[i]))
		if d < near:
			near = d
			best = i
	return best


## Where the drive meets the lane.
static func mouth(row: Dictionary) -> Vector2:
	var v: Array = row["v"]
	return Vector2(v[v.size() - 6], v[v.size() - 5])


## A free place on the player's way, on either side of the street; one that was not used just now.
func choose() -> int:
	var vel := traffic.player_vel
	var heading := Vector2(vel.x, vel.z)
	var speed := maxf(heading.length(), 6.0)
	if heading.length_squared() < 1.0:
		return -1
	var snapshot: Dictionary = route.call() if route.is_valid() else {}
	for spot in RouteAhead.candidates(graph, snapshot, traffic.player_pos, heading, speed, _request):
		for e: int in [spot["edge"], graph.e_reverse[spot["edge"]]]:
			for i: int in _by_edge.get(e, PackedInt32Array()):
				if mouth(rows[i]).distance_squared_to(spot["point"]) < 144.0 and _free(i):
					_place(i)
					return i
	return -1


## A driveway can appear within the clear view if a building covers the car's start.
func _seen(p: Vector3) -> bool:
	if not traffic.birth_visible(p, 1.6):
		return false
	if map == null or not traffic.through_lens():
		return true
	return not FollowCamera.screened(map, p + Vector3.UP * 1.6, traffic.cam.global_position)


func _free(i: int) -> bool:
	var row: Dictionary = rows[i]
	if _clock - float(_last.get(i, -INF)) < 240.0:
		return false
	for m in movers:
		if mouth(m.row).distance_to(mouth(row)) < 40.0:
			return false
	var v: Array = row["v"]
	var e := int(row["e"])
	var y := graph.height(e, float(row["s"]))
	var from := Vector2(v[0], v[1])
	var to := mouth(row)
	if graph.closed_at(e, float(row["s"])) or _seen(Vector3(from.x, y, from.y)):
		return false
	if traffic.keep_out.is_valid() and traffic.keep_out.call(to):
		return false
	var goal: Vector2 = target.call() if target.is_valid() else Vector2.INF
	return goal.distance_to(to) > QUIET_REACH and not (entrance_near.is_valid() and bool(entrance_near.call(to, QUIET_REACH)))


## The path of a row's vertices (x, z, r each) every PIECE metres: x, z and the car's yaw.
## `beyond` metres go on straight, for the ground under its nose.
static func trace(v: Array, beyond := 4.0) -> PackedVector3Array:
	var out := PackedVector3Array()
	var from := Vector2(v[0], v[1])
	var count := v.size() / 3
	var carry := 0.0
	for k in range(1, count):
		var b := Vector2(v[k * 3], v[k * 3 + 1])
		var dir := (b - Vector2(v[k * 3 - 3], v[k * 3 - 2])).normalized()
		var h := dir.angle()
		var turn := 0.0
		var r := float(v[k * 3 + 2])
		if k < count - 1 and r > 0.0:
			turn = wrapf((Vector2(v[k * 3 + 3], v[k * 3 + 4]) - b).angle() - h, -PI, PI)
		var straight := from.distance_to(b) - r * tan(absf(turn) * 0.5)
		if k == count - 1:
			straight += beyond
		while carry < straight:
			var p := from + dir * carry
			out.append(Vector3(p.x, p.y, -h - PI * 0.5))
			carry += PIECE
		carry -= straight
		if turn != 0.0:
			var p0 := from + dir * straight
			var centre := p0 + dir.orthogonal() * -r * signf(turn)
			var length := r * absf(turn)
			while carry < length:
				var a := carry / r * signf(turn)
				var p := centre + (p0 - centre).rotated(a)
				out.append(Vector3(p.x, p.y, -(h + a) - PI * 0.5))
				carry += PIECE
			carry -= length
			from = centre + (p0 - centre).rotated(turn)
		else:
			from = b
	return out


func _place(i: int, film := -1.0) -> void:
	var row: Dictionary = rows[i]
	var m := Mover.new()
	m.row = row
	m.path = trace(row["v"])
	m.stop = float(row["stop"])
	m.end = float(row["n"])
	m.film = film
	m.ys = heights(row, m.path)
	var e := int(row["e"])
	m.d = traffic.add_yard_car(e, int(row["l"]), float(row["s"]), Vector3(m.path[0].x, m.ys[0], m.path[0].y), m.path[0].z, _rng)
	if m.d == null:
		return
	_put(m)
	movers.append(m)
	_last[i] = _clock
	placed += 1
	if film < 0.0:
		_wait = _rng.randf_range(GAP.x, GAP.y)
	_log("placed at %s, %s" % [mouth(row), graph.e_name[e]])


## The ground under each metre of the path (one per four samples), walked back from the lane so a
## bridge over the yard is never mistaken for it.
func heights(row: Dictionary, path: PackedVector3Array) -> PackedFloat32Array:
	var n := (path.size() - 1) / 4 + 2
	var ys := PackedFloat32Array()
	ys.resize(n)
	var y := graph.height(int(row["e"]), float(row["s"]))
	for k in range(n - 1, -1, -1):
		var p := path[mini(k * 4, path.size() - 1)]
		y = map.drive_height(p.x, p.y, y)
		ys[k] = y
	return ys


func _y(m: Mover, at: float) -> float:
	var k := clampi(int(at), 0, m.ys.size() - 2)
	return lerpf(m.ys[k], m.ys[k + 1], clampf(at - k, 0.0, 1.0))


## Rear axle at metre `at` of the path -> the car's centre and yaw.
func pose(m: Mover, at: float) -> Transform3D:
	var f := clampf(at / PIECE, 0.0, m.path.size() - 1.001)
	var a := m.path[int(f)]
	var b := m.path[int(f) + 1]
	var yaw := lerp_angle(a.z, b.z, f - int(f))
	var p := a.lerp(b, f - int(f))
	var ahead := m.d.length * 0.5 - TAIL
	return Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x - sin(yaw) * ahead, _y(m, at + ahead), p.y - cos(yaw) * ahead))


func _put(m: Mover) -> void:
	var pose_now := pose(m, m.at)
	traffic.steer_parked(m.d, pose_now.origin, pose_now.basis.get_euler().y, m.v)


func _steer(m: Mover, dt: float, look: bool) -> void:
	var d := m.d
	if not d.active:
		m.d = null
		return
	if d.visible and not m.seen and m.stage != Stage.YARD:
		m.seen = true
		seen += 1
	m.hold = maxf(m.hold - dt, 0.0)
	if look:
		m.blocked = m.stage != Stage.YARD and _path_blocked(m)
	match m.stage:
		Stage.YARD:
			if m.film >= 0.0:
				if _clock >= m.film:
					m.stage = Stage.ROLL
			elif look:
				if _away(m):
					return
				if _player_due(m):
					m.stage = Stage.ROLL
		Stage.ROLL:
			_roll(m, dt, m.stop, ROLL_V)
			if m.stop - m.at < 8.0:
				d.indicator = Traffic.Indicator.LEFT if _turns_left(m) else Traffic.Indicator.RIGHT
			if m.stop - m.at < 0.05:
				m.at = m.stop
				m.v = 0.0
				m.stage = Stage.WAIT
				_put(m)
			elif look:
				_away(m)
		Stage.WAIT:
			m.waited += dt
			if look:
				if _away(m):
					return
				_watch_player(m)
				if may_go(m):
					m.stage = Stage.GO
					m.let_out = m.let > 0.0
					_log("goes after %.1f s%s" % [m.waited, ", let out" if m.let_out else ""])
		Stage.GO:
			_roll(m, dt, INF, TURN_V)
			if m.at >= m.end:
				_hand_over(m)
			else:
				_hold(m)
				if look and m.v <= 0.0:
					_away(m)


## Moves it towards metre `to` of the path, never faster than `top`.
func _roll(m: Mover, dt: float, to: float, top: float) -> void:
	var want := top if to == INF else minf(top, sqrt(2.0 * BRAKE * maxf(to - m.at, 0.0)) + 0.05)
	if m.blocked or m.hold > 0.0:
		m.v = maxf(m.v - HARD * dt, 0.0)
	else:
		m.v = minf(m.v + PULL * dt, want)
	m.d.brake_lamp = m.blocked or m.hold > 0.0 or m.v >= want and want < top
	# Also once when it has just stopped: whoever follows or touches it reads the speed on the driver.
	if m.v > 0.0 or m.d.v > 0.0:
		m.at = minf(m.at + m.v * dt, to)
		_put(m)


## The followers' leader stands where its tail is: on the street from the moment its nose is in.
func _hold(m: Mover) -> void:
	var row := m.row
	var tail := lerpf(float(row["a"]), float(row["s"]) - TAIL, clampf((m.at - m.stop) / maxf(m.end - m.stop, 0.1), 0.0, 1.0))
	traffic.hold_lane(m.d, int(row["e"]), int(row["l"]), tail + m.d.length * 0.5)


func _hand_over(m: Mover) -> void:
	var d := m.d
	var row := m.row
	traffic.hand_over(d, int(row["e"]), int(row["l"]), float(row["s"]) + d.length * 0.5 - TAIL + m.at - m.end)
	gone += 1
	if m.let_out:
		let_out += 1
		traffic.thank(d)
	_log("out on %s at %.1f m/s" % [graph.e_name[d.edge], d.v])
	m.d = null


## Out of view and far away, or behind: back to the pool.
func _away(m: Mover) -> bool:
	if m.film >= 0.0 or m.d.visible:
		return false
	var rel := mouth(m.row) - Vector2(traffic.player_pos.x, traffic.player_pos.z)
	var leaving := rel.length() > LEFT_BEHIND and Vector2(traffic.player_vel.x, traffic.player_vel.z).dot(rel) < 0.0
	if not leaving and rel.length() < FAR and not (m.stage == Stage.YARD and _quiet()):
		return false
	if _seen(m.d.pos):
		return false
	_log("taken away at %s, %s after %.1f s%s" % [mouth(m.row), Stage.keys()[m.stage], m.waited, ", blocked" if m.blocked else ""])
	traffic.drop_parked(m.d)
	m.d = null
	return true


func _player_due(m: Mover) -> bool:
	var rel := mouth(m.row) - Vector2(traffic.player_pos.x, traffic.player_pos.z)
	var vel := Vector2(traffic.player_vel.x, traffic.player_vel.z)
	var far := rel.length()
	return m.d.visible or far < ROLL_NEAR or (vel.dot(rel) > 0.0 and far < ROLL_ETA * vel.length())


func _turns_left(m: Mover) -> bool:
	return angle_difference(m.path[int(m.stop / PIECE)].z, m.path[int(m.end / PIECE)].z) > 0.0


## The player slows for it: on its lane's way, coming, slow, with room to stop.
func _watch_player(m: Mover) -> void:
	var way := _player_way(m)
	var slow: bool = way["same"] and way["gap"] > 0.0 and way["gap"] < LET_NEAR and way["v"] < LET_V \
			and way["gap"] > way["v"] * way["v"] / 4.0 + 2.0
	m.let = m.let + LOOK if slow else 0.0
	m.let_out = m.let >= LET_FOR


## The player against the piece of street it needs: `gap` metres before it (0: in it, negative:
## past), the speed towards it, and whether they drive its way.
func _player_way(m: Mover) -> Dictionary:
	var e := int(m.row["e"])
	var p := Vector2(traffic.player_pos.x, traffic.player_pos.z)
	var s := float(m.row["s"])
	var dir := graph.direction(e, s)
	var rel := p - graph.point_at(e, s, graph.lane_offset(e, int(m.row["l"])))
	var along := rel.dot(dir)
	var vel := Vector2(traffic.player_vel.x, traffic.player_vel.z)
	var facing := Vector2(-sin(traffic.player_yaw), -cos(traffic.player_yaw)).dot(dir)
	var half := Traffic.PLAYER_LONG * 0.5
	var first := float(m.row["a"]) - s
	var last := m.d.length
	var far := rel.length() - half - last
	if facing > 0.5 and along + half < first and absf(rel.dot(dir.orthogonal())) < 30.0:
		return {"gap": first - along - half, "v": maxf(vel.dot(dir), 0.0), "same": true, "past": false}
	if along - half > last and vel.dot(dir) >= -0.5 or along + half < first and vel.dot(dir) <= 0.5 and facing < 0.0:
		return {"gap": -1.0, "v": 0.0, "same": facing > 0.0, "past": true}
	return {"gap": maxf(far, 0.0), "v": maxf(-vel.dot(rel.normalized()), 0.0), "same": false, "past": false}


## Seconds from its start to the lane's speed of the turn at the path's end.
static func go_time(metres: float) -> float:
	var ramp := TURN_V * TURN_V / (2.0 * PULL)
	return TURN_V / PULL + (metres - ramp) / TURN_V if metres > ramp else sqrt(2.0 * metres / PULL)


## The rules of going out (docs/design/parking-cars.md section 2).
func may_go(m: Mover) -> bool:
	if m.hold > 0.0 or m.blocked:
		return false
	if m.film < 0.0:
		if hushed.is_valid() and bool(hushed.call()):
			return false
		if absf(traffic.player_pos.y - m.d.pos.y) < Traffic.BODY_LEVEL_GAP and traffic.player_on_road:
			var way := _player_way(m)
			if not way["past"] and not m.let_out:
				if way["gap"] <= 0.5:
					return false
				var need := go_time(m.end - m.stop) + PULL_AWAY + SPARE
				if not way["same"] and way["v"] > 0.5 and graph.e_reverse[int(m.row["e"])] >= 0:
					need = SWING
				if way["gap"] < way["v"] * need or (way["v"] < 0.5 and way["gap"] < 3.0):
					return false
	return traffic.pull_out_clear(m.d, int(m.row["e"]), int(m.row["l"]), float(m.row["a"]), float(m.row["s"]) + m.d.length,
			GAP_BRAKE if m.waited < PATIENCE else GAP_BRAKE_LATE)


## Somebody in the next metres of the path: the player, a car, a person on the pavement.
func _path_blocked(m: Mover) -> bool:
	var reach := 0.8 + m.v * m.v / (2.0 * HARD) + m.v * LOOK * 2.0
	var top := m.stop if m.stage == Stage.ROLL else m.end + 1.0
	if m.stage == Stage.WAIT:
		reach = 2.5
	var next := pose(m, minf(m.at + reach, top))
	var size := Vector3(m.d.size.x, m.d.size.y, m.d.length)
	var yaw := next.basis.get_euler().y
	var fwd := Vector2(-sin(yaw), -cos(yaw))
	if absf(traffic.player_pos.y - next.origin.y) < 2.5:
		var rel := Vector2(traffic.player_pos.x - next.origin.x, traffic.player_pos.z - next.origin.z)
		if rel.length_squared() < 100.0 and Traffic._sat(fwd, size.z, size.x + 0.3,
				Vector2(-sin(traffic.player_yaw), -cos(traffic.player_yaw)), Traffic.PLAYER_LONG, Traffic.PLAYER_WIDE, rel, 0.0):
			return true
	if traffic.body_in(m.d, next.origin, yaw, size):
		return true
	var nose := m.d.length * 0.5
	var here := m.d.pos
	var from := Vector2(here.x - sin(m.d.yaw) * nose, here.z - cos(m.d.yaw) * nose)
	var to := Vector2(next.origin.x, next.origin.z) + fwd * (nose + 0.6)
	return traffic.walker_index.first_hit(from, to, here.y, next.origin.y, 1.2) < INF


## The player's horn: whoever waits near stays where it is a while.
func honk(at: Vector3) -> void:
	for m in movers:
		if m.stage == Stage.WAIT and m.d.pos.distance_to(at) < HONK_REACH:
			m.hold = HONK_HOLD
			m.let = 0.0
			m.let_out = false


func _on_touch(d: Traffic.Driver) -> void:
	for m in movers:
		if m.d == d:
			m.hold = TOUCH_HOLD
			m.v = 0.0
			m.let_out = false
			touches += 1


func _exit_tree() -> void:
	if log_on:
		_log("end (%d placed, %d seen, %d out, %d let out, %d touched), %d us" % [placed, seen, gone, let_out, touches, spent_usec])


func _log(text: String) -> void:
	if log_on:
		print("parking: %.1f s: %s" % [_clock, text])
