extends SceneTree
## Cars that come out of driveways (scripts/parking_moves.gd, tools/parking_moves.py;
## docs/design/parking-cars.md), headless, from the committed list and lane graph:
##   1. every place of data/parking_moves.json: its path is one piece, ends on its lane heading the
##      traffic's way, and waits before it touches the street;
##   2. on a straight two-way street with the real traffic script: a car comes out, takes the lane
##      without a jump and is ordinary traffic afterwards, and the pool has every driver it had;
##   3. with a stream of cars behind, nobody touches it and nobody brakes harder than HARDEST;
##   4. a player who drives by at 50 km/h is never cut off; one who slows down lets it out and is
##      thanked; a honk holds it; a car across the driveway stops it;
##      a walker on the pavement waits beside a car that stands across it, and holds nothing up;
##   5. nothing starts while the street is hushed, and one already turning finishes;
##   6. one is placed ahead of a driving player, out of view, and goes back to the pool behind them.
## Prints "check_parking_moves: OK (...)" or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_parking_moves.gd [-- --verbose]

const Fakes := preload("res://tools/fakes.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const ParkingMoves := preload("res://scripts/parking_moves.gd")
const Pedestrians := preload("res://scripts/pedestrians.gd")
const Tiers := preload("res://scripts/tiers.gd")
const Traffic := preload("res://scripts/traffic.gd")

const DT := 1.0 / 60.0
const HARDEST := 4.0
## A town car's length, and how far it may move sideways or along when the traffic takes it over (m).
const CAR_LONG := 4.4
const JOIN_JUMP := 0.3
## The test street's driveway: from the south onto the eastbound lane, 3.25 m wide.
const ROW := {"e": 0, "l": 0, "s": 607.0, "a": 599.0, "stop": 19.4, "n": 29.82,
		"v": [600.0, 27.0, 0.0, 600.0, 1.6, 6.0, 607.0, 1.6, 0.0]}


class FlatMap extends Fakes.FlatMap:
	var roof_strip := Rect2()

	func roof_height(x: float, z: float) -> float:
		return 8.0 if roof_strip.has_point(Vector2(x, z)) else super.roof_height(x, z)

	func drive_height(_x: float, _z: float, _near_y: float) -> float:
		return 0.0


var problems: Array[String] = []
var verbose := false


func _initialize() -> void:
	verbose = "--verbose" in OS.get_cmdline_user_args()
	_run()


func _run() -> void:
	await process_frame
	var map := FlatMap.new()
	root.add_child(map)
	await _check_driveway_depth(map)
	var places := _check_list(map)
	var out := PackedStringArray()
	for test: Callable in [_goes_out, _in_a_stream, _player_passes, _player_lets_out, _honked, _blocked, _hushed, _chosen, _walker_waits]:
		out.append(await test.call(map))
		if verbose:
			print(out[-1])
	for p in problems.slice(0, 30):
		print("check_parking_moves: ", p)
	if problems.is_empty():
		print("check_parking_moves: OK (%d places; %s)" % [places, "; ".join(out)])
	quit(0 if problems.is_empty() else 1)


func _want(ok: bool, problem: String) -> void:
	if not ok:
		problems.append(problem)


## A driveway in the clear part of the lens can still appear behind a building.
func _check_driveway_depth(map: FlatMap) -> void:
	var bits := _street(map, false)
	var traffic: Traffic = bits[1]
	var cam: Camera3D = bits[2]
	var moves: ParkingMoves = bits[3]
	await process_frame
	var level := Tiers.level
	Tiers.level = Tiers.HIGH
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.rotation = Vector3(0.0, -PI * 0.5, 0.0)
	cam.position = Vector3(450.0, 2.0, 27.0)
	traffic.street_view = true
	traffic._update_view()
	_want(not moves._free(0), "driveway: a start 150 m away was free in the open street")
	map.roof_strip = Rect2(525.0, 20.0, 10.0, 12.0)
	_want(moves._free(0), "driveway: a building did not cover the start")
	map.roof_strip = Rect2()
	Tiers.level = level
	var neighbor := traffic.add_car(0, 0, 607.0, 0, Color.WHITE)
	var size := Vector3(1.8, 1.5, 4.4)
	neighbor.size = size
	var at := neighbor.pos + Vector3(0.0, 0.0, 2.6)
	_want(not traffic.body_in(null, at, neighbor.yaw, size), "driveway: the unshifted car overlaps")
	neighbor.hit_shift = Vector3(0.0, 0.0, 1.2)
	_want(traffic.body_in(null, at, neighbor.yaw, size), "driveway: a displaced car was missed")
	traffic.drop_parked(neighbor)
	_end(bits, "street view")
	await process_frame


func _check_list(map: Node3D) -> int:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var g := LaneGraph.new(data["graph"], map)
	var rows: Array = (JSON.parse_string(FileAccess.get_file_as_string(ParkingMoves.DATA)) as Dictionary)["moves"]
	var worst := 0.0
	_want(rows.size() > 300, "only %d places in the list" % rows.size())
	for row: Dictionary in rows:
		var e := int(row["e"])
		var at := "the place at %s" % ParkingMoves.mouth(row)
		if e >= g.e_len.size() or int(row["l"]) >= g.e_lanes[e]:
			problems.append(at + " is on a lane that is gone")
			continue
		var path := ParkingMoves.trace(row["v"], 0.0)
		var end := path[path.size() - 1]
		var length := (path.size() - 1) * ParkingMoves.PIECE
		_want(absf(length - float(row["n"])) < 0.5, "%s: the path is %.1f m, the list says %.1f" % [at, length, row["n"]])
		for k in range(1, path.size()):
			var step := Vector2(path[k].x - path[k - 1].x, path[k].y - path[k - 1].y).length()
			if step > ParkingMoves.PIECE * 1.05 or absf(angle_difference(path[k].z, path[k - 1].z)) > 0.09:
				problems.append("%s: the path jumps at metre %.1f" % [at, k * ParkingMoves.PIECE])
				break
		var s := float(row["s"]) - float(row["n"]) + length
		var lane := g.point_at(e, s, g.lane_offset(e, int(row["l"])))
		var dir := g.direction(e, s)
		if verbose and lane.distance_to(Vector2(end.x, end.y)) > 0.3:
			print(at, " lane ", lane, " end ", end, " s ", s, " len ", g.e_len[e], " p0 ", g.point_at(e, 0.0), " off ", g.lane_offset(e, 0))
		_want(lane.distance_to(Vector2(end.x, end.y)) < 0.35, "%s ends %.2f m off its lane" % [at, lane.distance_to(Vector2(end.x, end.y))])
		_want(absf(angle_difference(end.z, atan2(-dir.x, -dir.y))) < 0.2, at + " ends across its lane")
		# The car's middle where the path leaves it, against where the traffic puts it (`_hand_over`).
		var ahead := CAR_LONG * 0.5 - ParkingMoves.TAIL
		var left := Vector2(end.x - sin(end.z) * ahead, end.y - cos(end.z) * ahead)
		var taken := g.point_at(e, s + ahead, g.lane_offset(e, int(row["l"])))
		worst = maxf(worst, left.distance_to(taken))
		_want(left.distance_to(taken) < JOIN_JUMP, "%s: the car jumps %.2f m when it joins the traffic" % [at, left.distance_to(taken)])
		_want(float(row["stop"]) > 4.0 and float(row["stop"]) < float(row["n"]) - 5.0, at + " has no room to wait")
	if verbose:
		print("the largest jump on joining: %.2f m" % worst)
	return rows.size()


## The street, its traffic and one car in the driveway: [graph, traffic, camera, moves].
func _street(map: Node3D, place := true) -> Array:
	var side := {"k": "residential", "n": 1, "lw": 3.25, "o": 1.6, "v": 13.9, "s0": 1.0, "s1": 1199.0, "name": "Testowa"}
	var g := LaneGraph.new({"nodes": [0.0, 0.0, 1200.0, 0.0], "scc": [1, 1], "ctrl": [], "poles": [], "portals": [],
			"edges": [{"a": 0, "b": 1, "p": [0.0, 0.0, 1200.0, 0.0]}.merged(side), {"a": 1, "b": 0, "p": [1200.0, 0.0, 0.0, 0.0]}.merged(side)]}, map)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 40.0
	root.add_child(cam)
	cam.global_transform = Transform3D(Basis(Vector3.RIGHT, -PI * 0.25), Vector3(600.0, 50.0, 50.0))
	var traffic := Traffic.new()
	root.add_child(traffic)
	traffic.setup(g, map, cam, {})
	traffic.spawning = false
	traffic.player_on_road = false
	traffic.player_pos = Vector3(-500.0, 0.0, 0.0)
	traffic.set_process(false)
	traffic.set_physics_process(false)
	traffic.set_meta(&"pool", _drivers(traffic))
	var moves := ParkingMoves.new()
	moves.traffic = traffic
	moves.graph = g
	moves.map = map
	moves.rows = [ROW]
	root.add_child(moves)
	moves.set_process(false)
	moves.setup(5, "on")
	if place:
		moves._place(0)
	return [g, traffic, cam, moves]


func _drivers(traffic: Traffic) -> int:
	return traffic._free.size() + traffic._active.size()


func _end(bits: Array, what: String) -> void:
	var traffic: Traffic = bits[1]
	_want(_drivers(traffic) == int(traffic.get_meta(&"pool")), "%s: %d drivers, %d before" % [what, _drivers(traffic), traffic.get_meta(&"pool")])
	for n: Node in [bits[3], traffic, bits[2]]:
		n.free()


func _tick(bits: Array) -> void:
	bits[3].step(DT)
	bits[1]._process(DT)


## The player's car on the eastbound lane at x, driving at v.
func _player(traffic: Traffic, x: float, v: float) -> void:
	traffic.player_on_road = true
	traffic.player_pos = Vector3(x, 0.0, 1.6)
	traffic.player_vel = Vector3(v, 0.0, 0.0)
	traffic.player_yaw = -PI * 0.5


func _goes_out(map: Node3D) -> String:
	var bits := _street(map)
	var moves: ParkingMoves = bits[3]
	var d: Traffic.Driver = moves.movers[0].d
	var last := d.pos
	var last_yaw := d.yaw
	var jump := 0.0
	var twist := 0.0
	var t := 0.0
	while t < 40.0 and (moves.gone == 0 or d.pos.x < 680.0):
		_tick(bits)
		t += DT
		if d.visible:  # (out of view traffic moves every other frame)
			jump = maxf(jump, d.pos.distance_to(last) - maxf(d.v, 1.0) * DT)
		twist = maxf(twist, absf(angle_difference(d.yaw, last_yaw)))
		last = d.pos
		last_yaw = d.yaw
	_want(moves.gone == 1, "alone on the street it never came out (stage %d)" % (moves.movers[0].stage if moves.movers.size() > 0 else -1))
	_want(jump < 0.12, "it jumps %.2f m in one frame" % jump)
	_want(twist < 0.06, "it turns %.2f rad in one frame" % twist)
	_want(not d.persistent and not d.parked and d.near_occupant < 0 and d.v > 6.0, "after coming out it is not ordinary traffic")
	_end(bits, "coming out")
	return "out in %.1f s" % t


func _in_a_stream(map: Node3D) -> String:
	var worst := 0.0
	var overlaps := 0
	var waited := 0.0
	for gap: float in [22.0, 34.0, 48.0, 62.0, 80.0]:
		var bits := _street(map)
		var traffic: Traffic = bits[1]
		var moves: ParkingMoves = bits[3]
		var cars: Array = []
		for k in 12:
			var d := traffic.add_car(0, 0, 560.0 - k * gap, k % 4, Color.WHITE) if 560.0 - k * gap > 5.0 else null
			if d != null:
				d.v = 12.0
				d.persistent = false
				cars.append(d)
		var was := cars.map(func(c: Traffic.Driver) -> float: return c.v)
		var t := 0.0
		var mover: Traffic.Driver = moves.movers[0].d
		while t < 70.0 and moves.gone == 0 or t < 10.0:
			_tick(bits)
			t += DT
			for k in cars.size():
				if cars[k].s < 600.0:  # (past it they brake for the end of the test street)
					worst = maxf(worst, (float(was[k]) - cars[k].v) / DT)
				was[k] = cars[k].v
				if cars[k].active and traffic.body_in(cars[k], cars[k].pos, cars[k].yaw, Vector3(cars[k].size.x, 1.5, cars[k].length)) \
						and cars[k].pos.distance_to(mover.pos) < 8.0:
					overlaps += 1
		waited = maxf(waited, t)
		_want(moves.gone == 1, "cars %.0f m apart: it never got out" % gap)
		_end(bits, "a stream")
	_want(overlaps == 0, "in a stream it touched a car in %d frames" % overlaps)
	_want(worst < HARDEST, "a car behind it braked at %.1f m/s²" % worst)
	return "a stream brakes at %.1f m/s², it waits %.0f s at most" % [worst, waited]


func _player_passes(map: Node3D) -> String:
	var near := INF
	for start: float in [330.0, 420.0, 480.0, 520.0]:
		for v: float in [8.0, 13.9, 25.0]:
			var bits := _street(map)
			var moves: ParkingMoves = bits[3]
			var x := start
			var d: Traffic.Driver = moves.movers[0].d
			for k in int(45.0 / DT):
				x += v * DT
				_player(bits[1], x, v)
				_tick(bits)
				# In the player's lane ahead of them: how long until they are there?
				if d.active and d.pos.z < 4.5 and d.pos.x > x and moves.let_out == 0 and (moves.movers.is_empty() or not moves.movers[0].let_out):
					near = minf(near, (d.pos.x - x - 4.5) / maxf(v - d.v, 0.1))
			_want(moves.gone == 1, "after a player at %.0f m/s it never came out" % v)
			_end(bits, "a player passing")
	_want(near > 2.5, "a player who drives on has %.1f s before they hit it" % near)
	return "a passing player keeps %.1f s" % near


func _player_lets_out(map: Node3D) -> String:
	var bits := _street(map)
	var traffic: Traffic = bits[1]
	var moves: ParkingMoves = bits[3]
	var d: Traffic.Driver = moves.movers[0].d
	var x := 520.0
	var v := 13.9
	var t := 0.0
	while t < 30.0 and moves.gone == 0:
		v = maxf(v - 4.0 * DT, 0.0) if x > 545.0 else v
		x += v * DT
		_player(traffic, x, v)
		_tick(bits)
		t += DT
	_want(moves.gone == 1 and moves.let_out == 1, "a player who stopped for it was not thanked (%d out, %d let out)" % [moves.gone, moves.let_out])
	_want(d.hazard_lamp_until > traffic.graph.clock, "no hazard lamps for the player who let it out")
	_end(bits, "letting it out")
	return "let out after %.1f s" % t


func _honked(map: Node3D) -> String:
	var bits := _street(map)
	var moves: ParkingMoves = bits[3]
	_player(bits[1], 580.0, 0.0)
	var t := 0.0
	while moves.movers[0].stage != ParkingMoves.Stage.WAIT and t < 20.0:
		_tick(bits)
		t += DT
	moves.honk(bits[1].player_pos)
	for k in int((ParkingMoves.HONK_HOLD - 0.5) / DT):
		_tick(bits)
	_want(moves.gone == 0 and moves.movers[0].stage == ParkingMoves.Stage.WAIT, "it went although the player honked")
	moves.traffic.drop_parked(moves.movers[0].d)
	_end(bits, "a honk")
	return "a honk holds it"


func _blocked(map: Node3D) -> String:
	var bits := _street(map)
	var traffic: Traffic = bits[1]
	var moves: ParkingMoves = bits[3]
	var m: ParkingMoves.Mover = moves.movers[0]
	# The player stands across the driveway, then drives into its way while it turns.
	traffic.player_on_road = true
	traffic.player_pos = Vector3(600.0, 0.0, 9.0)
	traffic.player_yaw = PI * 0.5
	var touched := 0
	for k in int(12.0 / DT):
		_tick(bits)
		touched += int(_touches(traffic, m.d))
	_want(touched == 0 and m.d.pos.z > 11.5, "it drove into the car across its driveway")
	traffic.player_pos = Vector3(-500.0, 0.0, 0.0)
	while m.stage != ParkingMoves.Stage.GO or m.at < m.stop + 2.5:
		_tick(bits)
	_player(traffic, 607.0, 0.0)
	for k in int(4.0 / DT):
		_tick(bits)
		touched += int(_touches(traffic, m.d))
	_want(touched == 0, "turning out it drove into the player (%d frames)" % touched)
	traffic.bumped_driver.emit(m.d)
	_want(m.v == 0.0 and moves.touches == 1, "a touch does not stop it")
	_tick(bits)
	_want(m.d.v == 0.0, "stopped by a touch, its driver still says %.1f m/s" % m.d.v)
	traffic.player_pos = Vector3(-500.0, 0.0, 0.0)
	for k in int(10.0 / DT):
		_tick(bits)
	_want(moves.gone == 1, "it stayed in the lane after the way was free")
	_end(bits, "a blocked way")
	_touched_moving(map)
	return "stops for the player"


## Touched while it turns out: the speed on its driver is the speed it really moves at, before and after
## (the cars behind and the contact with the player's car read it, not the mover's own).
func _touched_moving(map: Node3D) -> void:
	var bits := _street(map)
	var moves: ParkingMoves = bits[3]
	var m: ParkingMoves.Mover = moves.movers[0]
	var t := 0.0
	while t < 40.0 and (m.stage != ParkingMoves.Stage.GO or m.v < 3.0):
		_tick(bits)
		t += DT
	_want(m.v >= 3.0, "it never drove out to be touched")
	for k in 40:
		if k == 10:
			bits[1].bumped_driver.emit(m.d)
		var from := m.d.pos
		_tick(bits)
		var went := m.d.pos.distance_to(from) / DT
		_want(absf(m.d.v - went) < 0.6, "%s the touch it moves at %.1f m/s and its driver says %.1f" % ["after" if k >= 10 else "before", went, m.d.v])
	_end(bits, "a touch while it turns out")


## It stands across the footway for 20 s: the walker stops short of it, and goes on once it has gone.
func _walker_waits(map: Node3D) -> String:
	var bits := _street(map)
	var moves: ParkingMoves = bits[3]
	var m: ParkingMoves.Mover = moves.movers[0]
	var d := m.d
	var people := Pedestrians.new()
	root.add_child(people)
	people.set_process(false)
	await people.setup(map, bits[2], bits[1], {"paths": [{"k": "foot", "p": [580, 7, 640, 7], "w": 2.0}]})
	people._hi[0] = 60.0
	people._place_walker(0, 0, 4.0, 0.0, Vector3(584.0, 0.0, 7.0), 1.0, 1.3)
	var look: float = people._buf[15]
	var stood := 0.0
	var inside := 0
	var t := 0.0
	while t < 60.0 and people._pos[0].x < 606.0:
		if t < 30.0:
			m.hold = 0.5 if m.stage == ParkingMoves.Stage.WAIT else 0.0
		_tick(bits)
		for n in people.MAX:
			if people._alive[n] == 1:
				people._walk(n, DT)
				people._walker_index.clear(people.WalkerIndex.Layer.PAVEMENT)
				people._walker_index.add(people.WalkerIndex.Layer.PAVEMENT, people._pos[n])
		stood += DT * people._waits[0]
		var rel := Vector2(people._pos[0].x - d.pos.x, people._pos[0].z - d.pos.z).rotated(d.yaw)
		inside += int(absf(rel.x) < d.size.x * 0.5 and absf(rel.y) < d.length * 0.5)
		t += DT
	_want(stood > 10.0, "a walker did not wait beside the car across the pavement (%.1f s)" % stood)
	_want(inside == 0, "a walker was inside the car for %d frames" % inside)
	_want(moves.gone == 1, "the waiting walker held the car up")
	_want(people._pos[0].x >= 606.0 and is_equal_approx(people._buf[15], look), "the walker did not go on afterwards")
	people.free()
	_end(bits, "a walker beside it")
	return "a walker waits %.0f s beside it" % stood


func _touches(traffic: Traffic, d: Traffic.Driver) -> bool:
	return Traffic._sat(Vector2(-sin(d.yaw), -cos(d.yaw)), d.length, d.size.x,
			Vector2(-sin(traffic.player_yaw), -cos(traffic.player_yaw)), Traffic.PLAYER_LONG, Traffic.PLAYER_WIDE,
			Vector2(traffic.player_pos.x - d.pos.x, traffic.player_pos.z - d.pos.z), 0.0)


func _hushed(map: Node3D) -> String:
	var bits := _street(map)
	var moves: ParkingMoves = bits[3]
	moves.hushed = func() -> bool: return true
	for k in int(20.0 / DT):
		_tick(bits)
	_want(moves.gone == 0 and moves.movers.size() == 1 and moves.movers[0].stage < ParkingMoves.Stage.GO, "it went out in a hushed street")
	moves.hushed = Callable()
	while moves.movers[0].stage != ParkingMoves.Stage.GO:
		_tick(bits)
	moves.hushed = func() -> bool: return true
	for k in int(8.0 / DT):
		_tick(bits)
	_want(moves.gone == 1, "a chase left it standing in the lane")
	_end(bits, "a hushed street")
	return "hushed"


func _chosen(map: Node3D) -> String:
	var bits := _street(map, false)
	var traffic: Traffic = bits[1]
	var cam: Camera3D = bits[2]
	var moves: ParkingMoves = bits[3]
	var x := 200.0
	var seen_new := false
	moves.hushed = func() -> bool: return x > 560.0  # it stays where it is: only passed
	while x < 900.0:
		x += 12.0 * DT
		_player(traffic, x, 12.0)
		cam.global_position = Vector3(x, 50.0, 50.0)
		var had := moves.placed
		_tick(bits)
		if moves.placed > had and moves.movers[0].d.visible:
			seen_new = true
	_want(moves.placed == 1, "%d cars placed on the way past one driveway" % moves.placed)
	_want(not seen_new, "it appeared in view")
	_want(moves.seen == 1, "the player passed and never saw it")
	_want(moves.movers.is_empty(), "it is still kept behind the player")
	_end(bits, "a drive past")
	return "placed out of view and taken away"
