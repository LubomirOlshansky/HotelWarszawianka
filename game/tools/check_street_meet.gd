extends SceneTree
## Nocny spot (scripts/street_meet.gd, F's ask 2026-11-06): the WARSAW NIGHT RACING CLUB's rules
## headless, from the committed map data (map/centrum.json: the lane graph and the origin):
##   1. the meshes: the club's five cars and the donut marks one surface each (one draw call apiece);
##   2. the lines: every meet, raid, race and drag line in Polish and English, under 90 characters,
##      no real brand (brand_denylist.json), the parody names only;
##   3. the clock: the club meets from 21:00 to 04:00, never by day;
##   4. the pay: the race's places pay less with each place; the boundaries of each shift grade;
##   5. the drag: the "ok" run, Tadek's and a perfect one in that order of time, all under 30 s,
##      nitro faster still; Tadek beatable by a perfect run, not by a lazy one (shifts 0.9 s late,
##      a slow start); the profile rises and reaches 402 m;
##   6. the live car and meet on a flat floor: earliest yellow, GOOD, PERFECT, late, missed shifts,
##      no input and the night-four bottle. Perfect runs stay within 0.3 s of the simulator.
##      Use --drag-only with a different fixed frame rate for the input balance rows alone;
##   7. the real lane graph: both meets found with a door on a ground road within 160 m, the ring's
##      slots clear of the gap, the strip found and long enough, straight on the southbound lane;
##      the questline's start found on Parkingowa, past the start beacon's reach from the spawn
##      (out of the first view) and under 700 m from it;
##   8. the rings clear (F 2026-11-08, meet 2 stood among fences): no fence, wall, guard rail,
##      building, landmark or Christmas market chalet or ride within RING_R + 4 m of a meet's middle;
##   9. the drag's tacho dial rises with the revs and the gate mesh is one surface; the count reads
##      3, 2, 1, START!;
##  10. the play: a real Meet on the real lane graph, a fixed seed, driven a frame at a time against
##      stand-ins (the HUD, the traffic, the police, the car): Darek's clock, the call and the offer
##      (missed, declined), JADĘ!, the meet, both raids, the race and its places, meet 2, the pin to the
##      drag, the optional exhibition, the line, the launch, the shifts, every end of the drag (win, loss,
##      false start, off the strip, the card left), REWANŻ and KONIEC, the ✕ in every stage, in person,
##      the director, that each end puts everything down, and the script's dice at every point where
##      it draws (the first call, a missed call, the crowd and the parked cars at JADĘ!, meet 2's
##      crowd, the tree, the next call after a night: once, and twice when the call came by the clock).
## Prints "check_street_meet: OK (...)" or the problems (exit 1).
##   godot --headless --path game --fixed-fps 60 --script res://tools/check_street_meet.gd --quit-after 40000 -- --nosave

const GameTime := preload("res://scripts/game_time.gd")
const Meet := preload("res://scripts/street_meet.gd")
const Traffic := preload("res://scripts/traffic.gd")
const Tajny := preload("res://scripts/tajny_klient.gd")
const Upgrades := preload("res://scripts/upgrades.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const Story := preload("res://scripts/story_quests.gd")
const Market := preload("res://scripts/landmarks/jarmark.gd")
const Car := preload("res://scripts/car.gd")
const Heli := preload("res://scripts/heli.gd")
const Activity := preload("res://scripts/activity.gd")
const Activities := preload("res://scripts/activities.gd")
const Fakes := preload("res://tools/fakes.gd")
const Access := preload("res://scripts/access.gd")
const RealWallet := preload("res://scripts/wallet.gd")
const Police := preload("res://scripts/police.gd")
const BAWARKA_OPEN := Upgrades.OPEN_KEY + Upgrades.MEET_CAR
const QuestBook := preload("res://scripts/quest_book.gd")
const BUBBLE := 90
const DT := 1.0 / 60.0
## The stadium tick's mean cost, headless: about 10 times the usual 16-18 us, so only a real slowdown trips it.
const STADIUM_MEAN_CAP_USEC := 200.0


class FakeMap extends Node3D:
	func ground_height(_x: float, _z: float) -> float:
		return 0.0
	func terrain_height(_x: float, _z: float) -> float:
		return 0.0
	func deck_height(_g: int, _x: float, _z: float, _lanes := false) -> float:
		return 0.0
	func tunnel_height(_t: int, _x: float, _z: float) -> float:
		return 0.0


## The play's map: the ground is not the terrain, so a height taken from the wrong one shows (the
## arrow leads to the spot's own height, the kit's target sits on the ground).
class PlayMap extends FakeMap:
	func ground_height(_x: float, _z: float) -> float:
		return 0.5

	func top_height(_x: float, _z: float, _radius: float) -> float:
		return 0.5

	func in_water(_x: float, _z: float, _y: float) -> bool:
		return false

	func shore_distance(_x: float, _z: float) -> float:
		return 0.0

	func drive_height(_x: float, _z: float, _near_y: float) -> float:
		return 0.5


## traffic.gd's Driver, as much of it as the meet and its race session (race_session.gd: the
## fields `arm_racer` sets, the street a plan is searched from, in view) read and write.
class Driver extends RefCounted:
	var id := 0
	var pos := Vector3.ZERO
	var yaw := 0.0
	var edge := 0
	var visible := false
	var parked := false
	var persistent := false
	var ghost := false
	var active := true
	var arrived := false
	var cuts: Variant = null
	var plan: Variant = null
	var race_top := 0.0
	var race_share := 0.0
	var race_accel := 0.0
	var race_brake := 0.0
	var race_lat := 0.0
	var race_effort := 0.0
	var race_corner := 0.0
	var race_boost := 1.0
	var race_still := 0.0
	var race_passes := 0
	var race_mistake := 0.0
	var race_wrong := 0
	var race_block := 0.0
	var race_dare := 1.0
	var race_knot := 30.0
	var race_cross_wait := 6.0
	var race_rng: RandomNumberGenerator
	var cuts_taken := 0
	var links_taken := 0
	var mistakes := 0
	var wrong_turns := 0
	var blocks := 0
	var speed_factor := 1.0
	var accel_factor := 1.0
	## The stand-in's own: racing to a node, the road left to it (m), a patrol car.
	var racing := false
	## Returned to the driver pool (traffic.gd _release: only when not persistent and not a ghost).
	var pooled := false
	var left := 99999.0
	var patrol := false
	var lights := false
	## What race_signals.gd reads of a racer in view (traffic.gd's defaults; B23_audio puts one
	## in view for the lead horn).
	var s := 0.0
	var v := 0.0
	var accel_now := 0.0
	var back := 0
	var wrong_t := 0.0
	var in_conn := false
	var block_t := 0.0
	var daze := 0.0
	var pass_off := 0.0
	var pass_t := 0.0
	var pass_back := false
	var off_target := 0.0
	var off := 0.0
	var conn := PackedVector2Array()
	var next_edge := -1
	var on_cut := false
	var held_up := 0.0


## traffic.gd as the meet uses it: every call remembered by name in `calls`.
class PlayTraffic extends Node3D:
	signal turned_back(d: Driver)
	signal hop_refused(d: Driver)
	var calls: Array[String] = []
	var all: Array = []
	var cars: Array = []
	var graph: LaneGraph
	var releases := PackedVector3Array()
	var blocked := false
	## on_screen's answer.
	var seen := true

	func make(at: Vector3, yaw: float) -> Driver:
		var d := Driver.new()
		d.id = all.size()
		d.pos = at
		d.yaw = yaw
		all.append(d)
		return d

	## An ordinary car in traffic (the check places these, on the strip for one).
	func spawn(at: Vector3) -> Driver:
		var d := make(at, 0.0)
		cars.append(d)
		return d

	func add_parked_car(e: int, _s: float, at: Vector3, yaw: float, _block_lane: int, _shape: int, _paint: Color) -> Driver:
		var d := make(at, yaw)
		d.edge = e
		d.parked = true
		d.persistent = true  # as traffic.gd add_parked_car: kept until drop_parked()
		cars.append(d)
		calls.append("add_parked_car")
		return d

	func park(d: Driver, e: int, _s: float, at: Vector3, yaw: float, _block_lane := -1) -> void:
		d.edge = e
		d.pos = at
		d.yaw = yaw
		d.parked = true
		calls.append("park")

	func unpark(d: Driver, e: int, lane: int, s: float) -> void:
		d.edge = e
		d.parked = false
		var p := graph.point_at(e, s, graph.lane_offset(e, lane))
		d.pos = Vector3(p.x, graph.height(e, s), p.y)
		releases.append(d.pos)
		calls.append("unpark")

	func lane_free(_e: int, _lane: int, _s0: float, _s1: float, _room: float) -> bool:
		return not blocked

	## As traffic.gd: a persistent driver is not returned to the pool by remove().
	func remove(d: Driver) -> void:
		d.active = false
		d.racing = false
		d.pooled = not d.persistent and not d.ghost
		cars.erase(d)
		calls.append("remove")

	## traffic.gd drop_parked: clears persistence, then the release returns the driver to the pool.
	func drop_parked(d: Driver) -> void:
		if d == null or not d.active:
			return
		d.persistent = false
		d.parked = false
		d.active = false
		d.pooled = true
		cars.erase(d)
		calls.append("drop_parked")

	func stop_racing(d: Driver) -> void:
		d.racing = false
		calls.append("stop_racing")

	func race_to(d: Driver, _finish: int, _dist: PackedFloat32Array, plan: Variant = null) -> void:
		d.racing = true
		d.plan = plan
		calls.append("race_to")

	func reroute(_d: Driver, _dist: PackedFloat32Array) -> void:
		calls.append("reroute")

	## No town cars on the stand-in's roads (the plans count none).
	func race_density() -> float:
		return 0.0

	func remaining(d: Driver) -> float:
		return d.left

	func on_screen(_p: Vector3, _height: float) -> bool:
		return seen

	func drivers() -> Array:
		return cars

	func add_node_driver(node: Node3D, _size: Vector3, e: int, _lane: int, _s: float) -> Driver:
		var d := make(node.global_position, node.global_rotation.y)
		d.edge = e
		cars.append(d)
		calls.append("add_node_driver")
		return d

	func count(what: String) -> int:
		return calls.count(what)


## police.gd as the meet uses it: the raid's arguments, the cordon's cars, the stand-downs.
class PlayPolice extends Node:
	signal chase_ended(how: String)
	var sfx: PlaySfx
	var gentle := false
	var drag_active := false
	var flying := false
	var chase := false
	var chase_pullover := true
	var patrols_available := true
	var raid_attempts := 0
	var traffic: PlayTraffic
	## Every raid as [at, cars, level]; the cordon's patrol cars asked for and sent away; how
	## often the chase was called off.
	var raids: Array = []
	var cordon: Array = []
	var chasers: Array = []
	var left := 0
	var stood_down := 0

	func raid(at: Vector3, n: int, lvl := 2, _hold := 15.0, allow_pullover := true) -> int:
		raid_attempts += 1
		if flying or not patrols_available:
			return 0
		raids.append([at, n, lvl])
		if not allow_pullover:
			chase = true
			chase_pullover = false
		return n

	func scene_to_chaser(d: Driver) -> bool:
		if not chase:
			return false
		chasers.append(d)
		return true

	func chasing() -> bool:
		return chase

	func can_stage_drag() -> bool:
		return not chase or not chase_pullover

	func scene_car(_e: int, _lane: int, _s: float, at: Vector3, yaw: float, _shape: int, reserved_scene := false) -> Driver:
		var d := traffic.make(at, yaw)
		d.patrol = true
		d.parked = true
		d.lights = true
		if not reserved_scene:
			cordon.append(d)
		return d

	func scene_leave(d: Driver) -> void:
		d.active = false
		d.lights = false
		d.parked = false
		d.pooled = true
		left += 1

	func stand_down() -> void:
		chase = false
		chase_pullover = true
		stood_down += 1


## The positional siren stays on until its owner releases it.
class PlaySfx extends Fakes.Sfx:
	var warning := Vector3.INF

	func police_siren(at: Vector3) -> void:
		siren = at

	func meet_warning_siren(at: Vector3) -> void:
		warning = at


## The play drives this car frame by frame. Use the real bottle even on the scripted drive.
class PlayCar extends Car:
	func _ready() -> void:
		super._ready()
		set_process(false)
		set_physics_process(false)
		high_mult = 0.75
		nitro_charge = 0.4


## Use the real wallet for the drag settlement, with the existing checks' payment labels.
class MeetWallet extends RealWallet:
	var kinds: Array[String] = []
	var file_writes := 0

	func _init() -> void:
		persistent = false
		path = "user://check_street_meet_%d.cfg" % OS.get_process_id()

	func pay(amount: int, gain := 0, kind := "") -> void:
		kinds.append(kind)
		super(amount, gain, kind)

	func _write_config(cfg: ConfigFile) -> void:
		super(cfg)
		if save_error == OK:
			file_writes += 1


class PlayHud extends Fakes.Hud:
	var search_prompt: Array = []

	func set_flying(_on: bool) -> void:
		pass

	func toast(a: String, b := "", priority := 2, objective_id := "", resume_reading := false) -> void:
		super(a, b, priority, objective_id, resume_reading)
		if objective_id == Meet.SEARCH_OBJECTIVE:
			search_prompt = [a, b, priority]

	func withdraw(id: String) -> void:
		super(id)
		if id == Meet.SEARCH_OBJECTIVE:
			search_prompt.clear()


## Time only due stadium ticks, including the tick that retires the scene.
class TimedMeet extends Meet:
	var stadium_ticks := 0
	var stadium_spent_usec := 0
	var stadium_max_usec := 0

	func _tick(dt: float) -> void:
		if not _stadium_cast or _step_t + dt < TICK:
			super(dt)
			return
		var started := Time.get_ticks_usec()
		super(dt)
		var elapsed := Time.get_ticks_usec() - started
		stadium_ticks += 1
		stadium_spent_usec += elapsed
		stadium_max_usec = maxi(stadium_max_usec, elapsed)


var problems: Array[String] = []
var verbose := false
var _drag_only := false
## The play's stand-ins and inputs.
var _m: TimedMeet
var _hud: PlayHud
var _bubbles: Fakes.Bubbles
var _wallet: MeetWallet
var _calls: Fakes.Calls
var _traffic: PlayTraffic
var _police: PlayPolice
var _car: PlayCar
var _director: Activities
var _other: Activity
var _hour := 12.0
var _world_free := true
var _airborne := false
## How often the meet put the car back on the line, the checks made, the nights played.
var _placed := 0
var _plays := 0
var _nights := 0


func _initialize() -> void:
	_drag_only = "--drag-only" in OS.get_cmdline_user_args()
	if not _drag_only:
		Fakes.require_fixed_fps(self, "check_street_meet")
	verbose = "--verbose" in OS.get_cmdline_user_args()
	_run()


## The wallet fixtures' scratch saves (pot and rematch cases) go even when a case failed half way:
## each case removes its own, and this sweep runs before either quit.
func _clear_tmp() -> void:
	for f in ["check_street_meet_%d", "check_street_meet_rematch_%d"]:
		for suffix: String in [".cfg", ".bak.cfg"]:
			var path: String = ProjectSettings.globalize_path("user://" + f % OS.get_process_id() + suffix)
			if FileAccess.file_exists(path):
				DirAccess.remove_absolute(path)


func _run() -> void:
	await process_frame
	var digest := PackedStringArray()
	await _check_drag_inputs()
	if _drag_only:
		for problem in problems:
			print("FAIL: " + problem)
		print("check_street_meet: %s (drag inputs)" % ("OK" if problems.is_empty() else "FAIL"))
		quit(0 if problems.is_empty() else 1)
		return
	_check_meshes(digest)
	_check_lines(digest)
	_check_rules(digest)
	_check_meet_status_language()
	_check_pack_pace()
	_check_drag(digest)
	await _check_real_car(digest)
	_check_nitro_restore()
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var map := FakeMap.new()
	root.add_child(map)
	var g := LaneGraph.new(data["graph"], map)
	var sp: Dictionary = data.get("spawn", {})
	_check_map(g, map, data.get("origin", [52.234, 21.024]), digest, Vector2(float(sp.get("x", 0.0)), float(sp.get("z", 0.0))))
	_check_live_bodies(g, map, digest)
	_check_finish_map(data, digest)
	_check_clear(data, digest)
	_check_drag_hud(digest)
	_check_locked_chapter()
	await _play(g, data.get("origin", [52.234, 21.024]), digest)
	_clear_tmp()
	if problems.is_empty():
		print("check_street_meet: OK (%s)" % " · ".join(digest))
		quit(0)
	else:
		for p in problems:
			print("FAIL: " + p)
		print("check_street_meet: %d problems" % problems.size())
		quit(1)


## One staged drag on flat ground through the real car and meet, with a no-mistake Tadek.
func _input_run(pattern: String, night := 1, handling := Car.Handling.CRUISE, car_id := "hatch") -> Dictionary:
	var world := Node3D.new()
	root.add_child(world)
	var floor_body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(60, 1, 1200)
	shape.shape = box
	floor_body.add_child(shape)
	floor_body.position = Vector3(0, -0.5, -500)
	world.add_child(floor_body)
	var car := Car.new()
	car.set_handling(handling)
	world.add_child(car)
	var st := Upgrades.stats(car_id, {})
	car.feel = car.FEEL_PLAIN.merged(Upgrades.feel(car_id), true)
	car.set_tuning(float(st["top_mult"]), float(st["pull"]), float(st["grip"]), float(st["high"]), float(st["turn"]))
	var hud := PlayHud.new()
	world.add_child(hud)
	var meet := Meet.new()
	meet.car = car
	meet.hud = hud
	meet.strip = {"ok": true, "start": Vector2.ZERO, "dir": Vector2(0, -1), "right": Vector2.RIGHT, "lane_gap": 4.0}
	meet.place_car = func(at: Vector3, yaw: float) -> void:
		car.relocate(Transform3D(Basis(Vector3.UP, yaw), at + Vector3.UP * 0.05))
	world.add_child(meet)
	meet.setup(world, 7)
	meet.set_process(false)
	meet._night = night
	meet._stage()
	var shots: Array[int] = []
	meet.car.nitro_started.connect(func() -> void: shots.append(meet._gear + 1))
	var rival := Meet.rival_run(car.accel * meet._accel_was, car.max_speed * meet._top_was * Meet.DRAG_TOP, night)
	meet._rival_profile = rival[0]
	var zone := Meet.launch_zone(night)
	var launch_at := meet._green_at - (zone.x + zone.y) * 0.5 / Meet.REV_UP
	var grades: Array[String] = []
	var dt := 0.0
	var max_side := 0.0
	while meet.stage in [Meet.Stage.LINE, Meet.Stage.DRAG]:
		await process_frame
		dt = meet.get_process_delta_time()
		car.throttle = 0.75 if pattern != "unattended" and (meet.stage == Meet.Stage.DRAG or meet._tree_t >= launch_at) else 0.0
		car.target_dir = Vector3(sin(0.3), 0.0, -cos(0.3))
		meet.hold_car(car)
		meet._drag_frame(dt)
		max_side = maxf(max_side, absf(car.global_position.x))
		if car.nitro_on:
			car.nitro_hold = false
		if meet.stage != Meet.Stage.DRAG or meet._gear >= Meet.GEARS.size() - 1:
			continue
		var tap := false
		match pattern:
			"yellow": tap = meet._tacho.k >= Meet.SHIFT_SHOW
			"good": tap = meet._shift_w >= 0.22
			"perfect", "bottle": tap = meet._shift_w >= 0.0
			"late": tap = meet._shift_w >= 0.5
		if tap:
			grades.append(meet._tacho.grade)
			meet._tacho.shift.emit()
			if pattern == "bottle" and meet._gear == 2:
				car.nitro_hold = true
	var sim := Meet.sim_run(car.accel * meet._accel_was, car.max_speed * meet._top_was * Meet.DRAG_TOP,
			0.0, 0.0, true, 0.0, 0.0, Meet.NITRO_CAP, Meet.NITRO_PULL, [], true)
	var result := {"time": meet.drag_time, "rival": meet._rival_finish_time(),
		"won": meet.drag_won, "grades": grades, "launch": Meet.launch_grade(meet._revs, night), "hz": roundi(1.0 / dt),
		"elapsed": meet._drag_t, "sim": float(sim[0]), "shots": shots}
	_ok(max_side <= 3.0, "%s %s stayed in its lane (%.2f m sideways)" % [car_id, pattern, max_side])
	world.free()
	return result


## Input patterns keep the launch constant so shift timing accounts for the change in pace.
func _check_drag_inputs() -> void:
	var rows: Dictionary[String, Dictionary] = {}
	var expected := {"yellow": "short", "good": "good", "perfect": "perfect", "late": "late", "bottle": "perfect"}
	for pattern: String in ["yellow", "good", "perfect", "no shifts", "late", "unattended", "bottle"]:
		var row := await _input_run(pattern, 4 if pattern == "bottle" else 1)
		rows[pattern] = row
		var grades: Array = row["grades"]
		if expected.has(pattern):
			_ok(grades.size() == 4 and grades.count(expected[pattern]) == 4, "%s earns four %s shifts" % [pattern, expected[pattern]])
		_ok(row["launch"] == ("bog" if pattern == "unattended" else "perfect"), "%s uses the intended launch grade" % pattern)
		print("drag inputs %d Hz %s: %.4f s (elapsed %.4f), Tadek %.4f s, %s, launch %s, shifts %s" % [
			row["hz"], pattern, row["time"], row["elapsed"], row["rival"], "won" if row["won"] else "lost", row["launch"], row["grades"]])
	var good := float(rows["good"]["time"])
	var perfect := float(rows["perfect"]["time"])
	var yellow := float(rows["yellow"]["time"])
	_ok(bool(rows["good"]["won"]) and float(rows["good"]["rival"]) - good >= 0.20, "four GOOD shifts beat Tadek by at least 0.20 s")
	_ok(not bool(rows["yellow"]["won"]) and yellow - float(rows["yellow"]["rival"]) >= 0.10, "first-yellow taps lose by at least 0.10 s")
	_ok(perfect > 0.0 and good - perfect >= 0.60, "four PERFECT shifts beat four GOOD shifts by at least 0.60 s")
	_ok(not bool(rows["no shifts"]["won"]) and not bool(rows["unattended"]["won"]), "missed shifts and unattended runs both lose")
	_ok(bool(rows["bottle"]["won"]) and rows["bottle"]["shots"] == [3],
			"four PERFECT shifts and one bottle into third beat night-four Tadek")


func _check_meshes(digest: PackedStringArray) -> void:
	var caps := [244, 224, 228, 204, 204]
	var counts := PackedStringArray()
	for i in Meet.SHOW_MODELS.size():
		var kind: String = Meet.SHOW_MODELS[i]
		var lean := Meet.car_mesh(kind, false)
		var full := Meet.car_mesh(kind, true)
		_ok(full != lean and full.surface_get_array_index_len(0) - lean.surface_get_array_index_len(0) <= 64 * 3,
				kind + ": rich geometry adds at most 64 triangles")
		var variants := PackedStringArray()
		for rich: bool in [false, true]:
			var m := Meet.car_mesh(kind, rich)
			var tris := m.surface_get_array_index_len(0) / 3
			var limit: int = caps[i] + (64 if rich else 0)
			var arrays := m.surface_get_arrays(0)
			var pos: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
			var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			var winding := true
			for j in range(0, indices.size(), 3):
				var cross := (pos[indices[j + 1]] - pos[indices[j]]).cross(pos[indices[j + 2]] - pos[indices[j]])
				winding = winding and normals[indices[j]].is_finite() and cross.dot(normals[indices[j]]) < 0.0
			_ok(m.get_surface_count() == 1 and tris > 0 and tris <= limit, "%s: %d/%d triangles in one surface" % [kind, tris, limit])
			_ok(m == Meet.car_mesh(kind, rich) and winding, kind + ": cached body with outward winding")
			_ok(Fakes.sporting_wheel_order(m, Meet.car_profile(kind), rich),
					"%s: side, well, tyre and hub have outward clearance at both axles (%s)" % [kind, rich])
			variants.append(str(tris))
			if kind == "show_b":
				_check_show_wing(arrays)
		counts.append(kind + " " + "/".join(variants))
	_ok(Meet.marks_mesh().get_surface_count() == 1, "one skid-mark surface")
	digest.append("bodies lean/rich tris " + ", ".join(counts))


func _check_show_wing(arrays: Array) -> void:
	var pos: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var colour: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	for side: float in [-1, 1]:
		var feet := 0
		var tops := 0
		for j in pos.size():
			var v := pos[j]
			if colour[j].r > 0.3 or signf(v.x) != side or absf(v.x) < 0.40 or absf(v.x) > 0.60:
				continue
			if absf(v.z - 1.98) > 0.081:
				continue
			if is_equal_approx(v.y, 1.0):
				feet += 1
			elif is_equal_approx(v.y, 1.29):
				tops += 1
		_ok(feet >= 4 and tops >= 4, "Show B upright reaches the deck and underside on side %d" % side)
	# The two mount points sit on the painted deck, below a continuous blade underside.
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	for x: float in [-0.51, 0.51]:
		var from := Vector3(x, 1.12, 1.98)
		var deck := false
		var blade := false
		for j in range(0, indices.size(), 3):
			var a := pos[indices[j]]
			var b := pos[indices[j + 1]]
			var c := pos[indices[j + 2]]
			var hit: Variant = Geometry3D.segment_intersects_triangle(from, Vector3(x, 0.95, 1.98), a, b, c)
			deck = deck or (hit != null and is_equal_approx(hit.y, 1.0))
			hit = Geometry3D.segment_intersects_triangle(from, Vector3(x, 1.31, 1.98), a, b, c)
			blade = blade or (hit != null and is_equal_approx(hit.y, 1.29))
		_ok(deck and blade, "Show B blade and rear deck meet the upright on side %.2f" % x)


func _check_live_bodies(g: LaneGraph, map: Node3D, digest: PackedStringArray) -> void:
	var traffic := Traffic.new()
	var cam := Camera3D.new()
	root.add_child(cam)
	root.add_child(traffic)
	traffic.setup(g, map, cam, {})
	traffic.set_process(false)
	traffic.set_physics_process(false)
	traffic.request_body_detail(false)
	traffic.request_body_detail(true)
	var meet := Meet.new()
	meet.traffic = traffic
	var nodes: Array[Node3D] = []
	var beams: Array[Mesh] = []
	for kind: String in Meet.SHOW_MODELS:
		var node := meet._car_node(kind)
		nodes.append(node)
		_ok(node.get_child_count() == 2, kind + ": body and beam only")
		var beam: Mesh = node.get_child(1).mesh
		beams.append(beam)
		var data := beam.surface_get_arrays(0)
		var positions: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var colours: PackedColorArray = data[Mesh.ARRAY_COLOR]
		var start := INF
		for j in positions.size():
			if colours[j].g < 0.2 and colours[j].a > 0.0:
				start = minf(start, positions[j].z)
		var model_bounds := Meet.car_mesh(kind, false).get_aabb()
		_ok(absf(start - model_bounds.end.z) < 0.02, "%s: beam root %.3f follows rear %.3f" % [kind, start, model_bounds.end.z])

	var quest := Tajny.new()
	quest.hud = PlayHud.new()
	quest.add_child(quest.hud)
	quest.traffic = traffic
	quest.setup(map)
	var porsze: MeshInstance3D = quest._porsza.get_child(0)
	_ok(quest._porsza.get_child_count() == 1, "quest Porsze has a single body draw")
	var driver_sizes := [Meet.BAWARKA_SIZE, Meet.PORSZE_SIZE]
	traffic.refresh_body_detail(false)
	for i in nodes.size():
		_ok(nodes[i].get_child(0).mesh == Meet.car_mesh(Meet.SHOW_MODELS[i], false), "moving upgrade holds meet body")
	_ok(porsze.mesh == nodes[1].get_child(0).mesh, "quest Porsze shares the live lean meet mesh")
	for i in driver_sizes.size():
		var body: Mesh = nodes[i].get_child(0).mesh
		_ok(Fakes.body_fits_driver(body, driver_sizes[i]), "%s's lean body fits its meet driver box: %s"
				% [nodes[i].name, body.get_aabb()])
	_ok(Fakes.body_fits_driver(porsze.mesh, Tajny.PORSZA_SIZE), "lean quest Porsze fits its driver box")
	traffic.refresh_body_detail(true)
	for i in nodes.size():
		_ok(nodes[i].get_child(0).mesh == Meet.car_mesh(Meet.SHOW_MODELS[i], true), "stopped upgrade swaps meet body")
		_ok(nodes[i].get_child(1).mesh == beams[i], "the original beam survives the body swap")
	_ok(porsze.mesh == nodes[1].get_child(0).mesh, "quest Porsze shares the live rich meet mesh")
	for i in driver_sizes.size():
		var body: Mesh = nodes[i].get_child(0).mesh
		_ok(Fakes.body_fits_driver(body, driver_sizes[i]), "%s's rich body fits its meet driver box: %s"
				% [nodes[i].name, body.get_aabb()])
	_ok(Fakes.body_fits_driver(porsze.mesh, Tajny.PORSZA_SIZE), "rich quest Porsze fits its driver box")
	traffic.request_body_detail(false)
	_ok(porsze.mesh == Meet.car_mesh("porsze", false), "quest Porsze downgrades immediately")
	for i in nodes.size():
		_ok(nodes[i].get_child(0).mesh == Meet.car_mesh(Meet.SHOW_MODELS[i], false), "meet body downgrades immediately")
		nodes[i].free()
	quest._porsza.free()
	quest._beacon.free()
	quest.free()
	meet.free()
	traffic.free()
	cam.free()
	digest.append("beam roots, wing contacts and live meet/quest swaps")


func _check_lines(digest: PackedStringArray) -> void:
	var deny: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/brand_denylist.json"))
	var banned: Array = []
	for k in ["names", "rejected"]:
		banned.append_array(deny.get(k, []))
	banned.append_array(["BMW", "Porsche", "Nissan", "Skyline", "Toretto", "Fast & Furious", "Furious", "Need for Speed",
			"NFS", "Telegram", "Brian", "Dom ", "family", "rodzina"])
	var lines: Array = []
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	for row: Array in data["night_meet"]:
		lines.append([row[2].get("who", ""), row[0], row[1]])
	for line: Array in Meet.MEET_LINES + Meet.MEET2_LINES:
		var words := Meet.DialogueTable.words("night_meet", line[1])
		_ok(words[0] != line[1] and words[1] != line[1], "approach line has authored Polish and English")
	lines.append_array(Meet.RAID_LINES)
	lines.append_array(Meet.RACE_LINES)
	lines.append_array(Meet.DRAG_LINES.values())
	for l: Array in lines:
		if l.size() != 3 or String(l[1]).is_empty() or String(l[2]).is_empty():
			problems.append("line not [who, pl, en]: %s" % str(l))
			continue
		for k in [1, 2]:
			var t := String(l[k])
			if t.length() > BUBBLE:
				problems.append("line over %d characters: %s" % [BUBBLE, t])
			for b in banned:
				if t.to_lower().contains(String(b).to_lower()):
					problems.append("brand or film name '%s' in: %s" % [b, t])
	digest.append("%d lines" % lines.size())


func _check_rules(digest: PackedStringArray) -> void:
	for h: float in [21.0, 23.5, 0.5, 3.9]:
		if not Meet.night_on(h):
			problems.append("no meet at %.1f h" % h)
	for h: float in [4.0, 9.0, 13.0, 20.9]:
		if Meet.night_on(h):
			problems.append("a meet at %.1f h" % h)
	var last := 1 << 20
	for p in range(1, 6):
		var pay: Array = Meet.place_pay(p)
		if int(pay[0]) > last or int(pay[1]) <= 0:
			problems.append("place %d pays %s" % [p, str(pay)])
		last = int(pay[0])
	if Meet.PERFECT < 0.12:
		problems.append("PERFECT window is shorter than 120 ms")
	# Check both time boundaries and the yellow threshold used by the dial and the shift input.
	var grades := [Meet.shift_grade_at(Meet.SHIFT_SHOW - 0.001, -1.0), Meet.shift_grade_at(Meet.SHIFT_SHOW, -1.0),
			Meet.shift_grade_at(Meet.SHIFT_AT, 0.0), Meet.shift_grade_at(1.0, Meet.PERFECT),
			Meet.shift_grade_at(1.0, Meet.PERFECT + 0.001), Meet.shift_grade_at(1.0, Meet.GOOD_LATE),
			Meet.shift_grade_at(1.0, Meet.GOOD_LATE + 0.001)]
	if grades != ["early", "short", "perfect", "perfect", "good", "good", "late"]:
		problems.append("shift grades at the needle wrong: %s" % str(grades))
	var launches := [Meet.launch_grade(0.2), Meet.launch_grade((Meet.LAUNCH.x + Meet.LAUNCH.y) * 0.5), Meet.launch_grade(1.0)]
	if launches != ["bog", "perfect", "spin"]:
		problems.append("launch grades wrong: %s" % str(launches))
	# The blue zone narrows by night; the short shift's pull climbs from SHORT_MIN to 1 across the yellow.
	if Meet.launch_zone(1) != Meet.LAUNCH or Meet.launch_zone(4).y - Meet.launch_zone(4).x >= Meet.LAUNCH.y - Meet.LAUNCH.x \
			or Meet.launch_zone(9) != Meet.launch_zone(4):
		problems.append("the launch zone doesn't narrow by night")
	if not is_equal_approx(Meet.short_mult(Meet.SHIFT_SHOW), Meet.SHORT_MIN) or not is_equal_approx(Meet.short_mult(Meet.SHIFT_AT), 1.0):
		problems.append("the short shift's pull is wrong")
	# Holding the gas from the first amber overshoots the launch zone by green: the launch is a skill.
	var revs_at_green := minf(1.0, Meet.REV_UP * (3.0 * Meet.TREE_STEP + 0.5))
	if Meet.launch_grade(revs_at_green) != "spin":
		problems.append("gas held from the first amber lands a %s launch" % Meet.launch_grade(revs_at_green))
	for st: int in Meet.Stage.values():
		var want: bool = not (st in [Meet.Stage.NONE, Meet.Stage.RESULT])
		if Meet.can_quit(st) != want:
			problems.append("quit in %s: %s (PT-52)" % [Meet.STAGES[st], Meet.can_quit(st)])
	digest.append("clock, pay, shifts, quit")


## A club racer eases its lead and repays less simulated traffic delay only when chasing.
func _check_pack_pace() -> void:
	const Session := Meet.RaceSession
	var pack := Meet.PackRace.new()
	var r := Session.Racer.new()
	var d := Session.Traffic.Driver.new()
	r.d = d
	r.stats = Meet.Ladder.club(0)
	d.race_top = r.top
	d.race_share = r.stats["share"]
	r.left = 100.0
	var gap := 20.0 * Session.own_pace(r.top, d.race_share)
	for tick in 60:
		pack.pace_racer(r, r.left + gap)
	_ok(d.race_effort > 0.0 and d.race_effort < Session.effort_of(20.0) and d.race_boost == 1.0,
			"the pack eases a big lead while continuing to race")
	r.left += gap
	d.away_debt = 10.0
	for tick in 60:
		pack.pace_racer(r, 100.0)
	_ok(d.race_boost > 1.0 and d.race_boost <= Session.catch_of(r.stats) and d.away_debt < 10.0,
			"a trailing club racer gets capped catch-up and less offscreen traffic delay")
	d.away_debt = 10.0
	for tick in 60:
		pack.pace_racer(r, r.left)
	_ok(is_equal_approx(d.race_effort, 1.0) and d.race_boost == 1.0 and d.away_debt == 10.0,
			"a club racer level with the player returns to its own pace")


func _check_drag(digest: PackedStringArray) -> void:
	# The hatch: accel 15, top 30 m/s, the drag tune on top.
	var accel := 15.0
	var top := 30.0 * Meet.DRAG_TOP
	var rr: Array = Meet.rival_run(accel, top, 1)
	var ok := float(rr[3])
	var best := float(rr[4])
	var tadek := float(rr[2])
	# Tadek by night (critique 3.5, the hatch car): about 13.2, 12.5, 11.4, 10.8 s, each ±0.2.
	var want := [13.2, 12.5, 11.4, 10.8]
	var times: Array[float] = []
	for n in 4:
		times.append(float(Meet.rival_run(accel, top, n + 1)[2]))
		if absf(times[n] - float(want[n])) > 0.25:
			problems.append("Tadek on night %d takes %.2f s, not about %.1f" % [n + 1, times[n], want[n]])
	if not (times[0] > times[1] and times[1] > times[2] and times[2] > times[3]):
		problems.append("Tadek's nights don't get faster: %s" % str(times))
	var lazy: Array = Meet.sim_run(accel, top, 0.6, 0.9, false)
	var dobrze: Array = Meet.sim_run(accel, top, 0.35, 0.3, true, 0.0, 0.0, Meet.NITRO_CAP, Meet.NITRO_PULL, [], true)
	var bare: Array = Meet.sim_run(accel, top, 0.35, 0.1, true, 0.0, 0.0, Meet.NITRO_CAP, Meet.NITRO_PULL, [], true)
	var third: Array = Meet.sim_run(accel, top, 0.35, 0.1, true, 0.0, 0.0, Meet.NITRO_CAP, Meet.NITRO_PULL, [], true, 2)
	var fifth: Array = Meet.sim_run(accel, top, 0.35, 0.1, true, 0.0, 0.0, Meet.NITRO_CAP, Meet.NITRO_PULL, [], true, 4)
	if not (best < tadek and tadek < ok):
		problems.append("times out of order: perfect %.2f, Tadek %.2f, ok %.2f" % [best, tadek, ok])
	if float(lazy[0]) <= tadek:
		problems.append("a lazy run (%.2f s) beats Tadek (%.2f s)" % [lazy[0], tadek])
	# Timing is worth it: four IDEALNIE beat four DOBRZE by over a second.
	if float(dobrze[0]) - float(bare[0]) < 0.8:
		problems.append("four IDEALNIE (%.2f s) vs four DOBRZE (%.2f s): timing is worth under 0.8 s" % [bare[0], dobrze[0]])
	# The bottle: into third is the best place, into fifth the weakest; the win over Tadek's night 3 needs it.
	if not (float(third[0]) < float(fifth[0]) and float(fifth[0]) < float(bare[0])):
		problems.append("the bottle's place: third %.2f, fifth %.2f, none %.2f" % [third[0], fifth[0], bare[0]])
	if float(third[0]) >= times[2]:
		problems.append("four IDEALNIE and the bottle into third (%.2f s) don't beat Tadek's night 3 (%.2f s)" % [third[0], times[2]])
	# PT-63: night 2 can be won: four IDEALNIE and the bottle into third beat Tadek's night 2 by over a second.
	if float(third[0]) >= times[1] - 1.0:
		problems.append("night 2 is not winnable by a clean run: %.2f s against Tadek's %.2f s" % [third[0], times[1]])
	if float(bare[0]) <= times[3] - 1.0:
		problems.append("no bottle beats night 4's Tadek (%.2f s) by over a second" % times[3])
	if ok > 30.0:
		problems.append("the ok run takes %.1f s" % ok)
	var prof: PackedFloat32Array = rr[0]
	for i in range(1, prof.size()):
		if prof[i] < prof[i - 1]:
			problems.append("profile goes back at %d" % i)
			break
	if Meet.profile_at(prof, ok) < Meet.QUARTER - 1.0:
		problems.append("profile ends short: %.1f m" % Meet.profile_at(prof, ok))
	if verbose:
		print("drag: perfect %.2f, bottle %.2f, Tadek %s, ok %.2f, lazy %.2f" % [best, third[0], str(times), ok, lazy[0]])
	digest.append("drag: perfect %.2f < Tadek %.2f < ok %.2f s" % [best, tadek, ok])


## Cruise and Grounded use the same drag pull for every shop car, including retired models.
func _check_real_car(digest: PackedStringArray) -> void:
	for row: Dictionary in Upgrades.CARS:
		var id := str(row["id"])
		var clean := await _input_run("perfect", 1, Car.Handling.CRUISE, id)
		var missed := await _input_run("no shifts", 1, Car.Handling.CRUISE, id)
		if not bool(clean["won"]) or bool(missed["won"]):
			problems.append("%s: clean %.2f s and missed %.2f s should straddle its Tadek %.2f s"
					% [id, clean["time"], missed["time"], clean["rival"]])
		if absf(float(clean["time"]) - float(clean["sim"])) > 0.3:
			problems.append("%s: live perfect run %.2f s and sim_run %.2f s differ by over 0.30 s"
					% [id, clean["time"], clean["sim"]])
		if verbose:
			print("drag %s: perfect %.2f, sim %.2f, Tadek %.2f, missed %.2f" %
					[id, clean["time"], clean["sim"], clean["rival"], missed["time"]])
	var grounded := await _input_run("perfect", 1, Car.Handling.GROUNDED)
	var grounded_missed := await _input_run("no shifts", 1, Car.Handling.GROUNDED)
	_ok(bool(grounded["won"]) and not bool(grounded_missed["won"]), "Grounded perfect and missed runs straddle Tadek")
	_ok(absf(float(grounded["time"]) - float(grounded["sim"])) <= 0.3, "Grounded perfect run stays within 0.30 s of its simulator")
	digest.append("real cars: %d Cruise, Grounded hatch" % Upgrades.CARS.size())


func _check_map(g: LaneGraph, map: Node3D, origin: Array, digest: PackedStringArray, spawn: Vector2) -> void:
	var meets := Meet.find_meets(g, map, origin)
	if meets.size() != Meet.MEETS.size():
		problems.append("%d of %d meets found on the map" % [meets.size(), Meet.MEETS.size()])
	for m in meets:
		var d3: Vector3 = m["door"]["at"]
		var c: Vector3 = m["at"]
		var gap: Vector3 = m["gap"]
		for s: Vector3 in m["slots"]:
			if s.distance_to(gap) < 5.0:
				problems.append("%s: a slot on the gap" % m["id"])
		if verbose:
			print("meet %s at %.0f, %.0f, door %.0f m away on %s" % [m["id"], c.x, c.z, c.distance_to(d3), m["door"]["street"]])
	var strip := Meet.find_strip(g, map, origin)
	if not bool(strip.get("ok", false)):
		problems.append("the strip isn't on the map (or too short): %s" % str(strip.get("start")))
	else:
		# Straight: the lane graph under the line, the finish and halfway lies within 2 m of the strip's line.
		var dir: Vector2 = strip["dir"]
		for s: float in [0.0, Meet.QUARTER * 0.5, Meet.QUARTER]:
			var p: Vector2 = strip["start"] + dir * s
			var hit: Array = g.snap(p, 2.0, dir, false, false, true)
			if hit.is_empty() or g.direction(int(hit[0]), float(hit[2])).dot(dir) < 0.999:
				problems.append("no lane straight under the strip at %.0f m" % s)
		# The run belongs to the two cars (F 2026-12-21, the flyover): both lanes all the way, and no light,
		# junction or road of the same level between the line and the finish.
		var e: int = strip["e"]
		var run := g.e_s1[e] - float(g.snap(strip["start"], 2.0, dir, false, false, true)[2])
		while run < Meet.QUARTER and run > 0.0:
			var next := g.e_b[e]
			if g.node_in[next].size() != 1 or g.node_out[next].size() != 1:
				problems.append("a junction on the strip %.0f m past the line" % run)
				break
			e = g.node_out[next][0]
			run += g.e_len[e]
			if g.e_lanes[e] < 2:
				problems.append("the strip narrows to one lane %.0f m past the line" % run)
		e = strip["e"]
		while e >= 0 and g.e_stops[e].is_empty() and g.node_out[g.e_b[e]].size() == 1 and g.e_dk[g.node_out[g.e_b[e]][0]] >= 0:
			e = g.node_out[g.e_b[e]][0]
		if not g.e_stops[e].is_empty():
			problems.append("a traffic light on the strip (road %d)" % e)
		digest.append("strip %.0f m, lanes %.1f m apart" % [float(strip["length"]), float(strip["lane_gap"])])
	digest.append("%d meets" % meets.size())
	# The start (F 2026-11-11): Darek on Parkingowa by Rondo Dmowskiego, past the start beacon's
	# reach from the spawn (so nothing of it is in the first view) and a short drive from it.
	var st := Meet.find_start(g, origin)
	if st.is_empty():
		problems.append("the start isn't on the map (no kerb on %s)" % Meet.START["street"])
	else:
		var sd := spawn.distance_to(Vector2(st["at"].x, st["at"].z))
		if sd <= Story.BEACON_R + 20.0 or sd > 700.0:
			problems.append("the start is %.0f m from the spawn (want %.0f..700 m)" % [sd, Story.BEACON_R + 20.0])
		digest.append("start on %s %.0f m from the spawn" % [st["street"], sd])


func _check_finish_map(data: Dictionary, digest: PackedStringArray) -> void:
	var map := MapBuilder.new()
	map._setup(data, null, null)
	var g := LaneGraph.new(data["graph"], map)
	var meets := Meet.find_meets(g, map, data["origin"])
	var finish: Dictionary = meets[1]["finish"] if meets.size() == 2 else {}
	_ok(not finish.is_empty(), "NM01: the stadium access junction resolves on the terrain")
	if finish.is_empty():
		map.free()
		return
	var goal: Vector3 = finish["at"]
	var p := Vector2(goal.x, goal.z)
	var node: int = finish["node"]
	var approach: int = finish["approach"]
	var exit_edge: int = finish["exit"]
	# Horizontal only: CI without GUGiK terrain has the ground at 0 (the level assert below covers height).
	_ok(g.e_name[approach] == Meet.FINISH["name"][0] and p.distance_to(Vector2(-1146.8, 558.9)) < 1.0,
			"NM01: the finish resolves on Aleje at (-1146.8, 558.9) within 1 m (got %s at %s)" % [g.e_name[approach], goal])
	var gate_at: Vector3 = finish["gate_at"]
	_ok(Vector2(gate_at.x, gate_at.z).distance_to(Vector2(-1405.2, -919.2)) < 1.0, "the gate resolves on Plac Bankowy (got %s)" % gate_at)
	var start: int = meets[0]["door"]["e"]
	var roads := g.distances_from(g.e_b[start], false)
	_ok(g.in_play(p) and g.node_scc[node] != 0 and roads[g.e_a[approach]] < INF
			and approach in g.node_in[node] and exit_edge in g.node_out[node]
			and g.node_scc[g.e_b[exit_edge]] != 0, "NM01: the finish is in play with a main-component road in and out")
	_ok(g.e_dk[approach] < 0 and g.e_tn[approach] < 0 and g.e_bridge[approach] == 0
			and absf(goal.y - g.height(approach, g.e_s1[approach])) < Meet.RacePlanner.END_LEVEL
			and is_equal_approx(goal.y, map.terrain_height(p.x, p.y)), "NM01: the finish is level with the ground approach")
	var railway := INF
	var rail_clear := true
	var cuts := Meet.RaceCuts.new()
	cuts.load_cuts(g)
	var session := Meet.PackRace.new()
	session.setup(g, null, Meet.RacePlanner.new(g), cuts)
	session.stadium_course(node, goal, finish["gate"])
	session.gate_passed = true
	for rail: Dictionary in data["rails"]:
		var line: Array = rail["p"]
		for i in range(2, line.size(), 2):
			var a := Vector2(line[i - 2], line[i - 1])
			var b := Vector2(line[i], line[i + 1])
			var q := Geometry2D.get_closest_point_to_segment(p, a, b)
			railway = minf(railway, q.distance_to(p))
			# A nearby rail clips the circle. Even at the finish's height it cannot qualify.
			for sample in [a, q, b]:
				rail_clear = rail_clear and not session.at_finish(Vector3(sample.x, goal.y, sample.y))
	_ok(is_finite(railway) and rail_clear, "NM01: the finish rejects the railway side (nearest %.1f m)" % railway)
	_check_gate_race(g, cuts, meets)
	digest.append("finish (%.1f, %.1f, %.1f), rail rejected at %.1f m" % [goal.x, goal.y, goal.z, railway])
	map.free()


## The town's traffic for a plan searched off the road.
class StillTown extends RefCounted:
	func race_density() -> float:
		return 0.4


## A pack's plans for the leg after the gate are searched on the way to it: no racer arrives without one.
func _check_plans_ahead(g: LaneGraph, planner: Meet.RacePlanner, cuts: Meet.RaceCuts, goal: Vector3, start: int, home: int, gate: int) -> void:
	var pack := Meet.PackRace.new()
	pack.setup(g, StillTown.new(), planner, cuts)
	pack.stadium_course(home, goal, gate)
	for i in 8:
		pack.add(null, "club%d" % i, Meet.Ladder.club(i), Meet.Ladder.CLUB_PACE).from_e = start
	pack.prepare()
	var ready := func() -> bool:
		return pack.racers.all(func(r: Meet.RaceSession.Racer) -> bool:
			return r.plans[1] != null and Array(g.node_in[gate]).all(func(e: int) -> bool: return r.plans[1].step(e, 0)))
	var frames := 0
	while frames < 1200 and not ready.call():
		pack.plan_tick(false)
		frames += 1
	print("street_meet: 8 next-leg plans ready after %d frames" % frames)
	_ok(ready.call(), "gate race: every racer has its plan for the leg after the gate before the pack gets there (20 s)")


## The race through a gate (the left-bank route, 21 Dec): the club's way from the theatre to the
## avenue by itself crosses Plac Piłsudskiego, past the Tomb, where the race never goes. With the
## gate on Plac Bankowy every leg stays off the square, the finish does not count before the gate,
## and the metres left run on through it, so the gaps and places compare on both sides of it.
func _check_gate_race(g: LaneGraph, cuts: Meet.RaceCuts, meets: Array[Dictionary]) -> void:
	const SQUARE := "Plac marszałka Józefa Piłsudskiego"
	var gate: int = meets[1]["finish"]["gate"]
	var home: int = meets[1]["finish"]["node"]
	var start: int = meets[0]["door"]["e"]
	_ok(g.e_name[start] == "Senatorska" and g.e_lanes[start] == 3,
			"gate race: the club leaves by the far side of Senatorska, towards Bankowy (got %s, %d lanes)" % [g.e_name[start], g.e_lanes[start]])
	var goal := Vector3(g.node_pos[home].x, 0.0, g.node_pos[home].y)
	var at_gate := Vector3(g.node_pos[gate].x, 0.0, g.node_pos[gate].y)
	var session := Meet.PackRace.new()
	session.setup(g, null, Meet.RacePlanner.new(g), cuts)
	session.stadium_course(home, goal, gate)
	var racer := session.add(null, "club0", Meet.Ladder.club(0), Meet.Ladder.CLUB_PACE)
	session.prepare()
	var straight := _streets(g, start, home, session.distances(racer, 1))
	var ways := _streets(g, start, gate, session.distances(racer, 0))
	var last: int = ways.pop_back()
	ways += _streets(g, last, home, session.distances(racer, 1))
	var names := ways.map(func(e: int) -> String: return g.e_name[e])
	_ok(straight.any(func(e: int) -> bool: return g.e_name[e] == SQUARE), "gate race: without the gate the shortest way crosses the square (the gate is needed)")
	_ok(not SQUARE in names and "Plac Bankowy" in names and "Marszałkowska" in names and g.e_b[ways[-1]] == home,
			"gate race: through Bankowy the pack stays off the square all the way home")
	var before := session.left_at(at_gate)
	_ok(not session.player_gate(goal) and not session.gate_passed, "gate race: the finish does not count before the gate")
	_ok(not session.player_gate(at_gate + Vector3(Meet.PackRace.GATE_R + 1.0, 0.0, 0.0)) and session.player_gate(at_gate + Vector3(Meet.PackRace.GATE_R - 1.0, 0.0, 0.0))
			and session.player_gate(goal), "gate race: the gate opens inside its circle and stays open")
	_ok(absf(before - session.left_at(at_gate)) < 30.0 and before > 1000.0,
			"gate race: the metres left run on through the gate (%.0f before, %.0f after)" % [before, session.left_at(at_gate)])
	_check_plans_ahead(g, session.planner, cuts, goal, start, home, gate)
	var far := goal + Vector3(5000.0, 0.0, 5000.0)
	var past := session.fell_back(far, session.left_at(far))
	session.gate_passed = false
	_ok(past and session.fell_back(far, session.left_at(far)) and not session.fell_back(at_gate, session.left_at(at_gate)),
			"gate race: a number off the roads is not a gap, before the gate or after it")
	var plain := Meet.PackRace.new()
	plain.setup(g, null, session.planner, cuts)
	plain.stadium_course(home, goal)
	_ok(plain.legs.size() == 1 and plain.player_gate(far), "gate race: a course without a gate has one leg and nothing to pass")


## The roads a car on `from` takes to junction `node` by the metres `dist`, `from` first.
static func _streets(g: LaneGraph, from: int, node: int, dist: PackedFloat32Array) -> Array:
	var out: Array = [from]
	while g.e_b[out[-1]] != node and out.size() < 400:
		var next := -1
		for e in g.node_out[g.e_b[out[-1]]]:
			if next < 0 or g.e_len[e] + dist[g.e_b[e]] < g.e_len[next] + dist[g.e_b[next]]:
				next = e
		if next < 0:
			break
		out.append(next)
	return out


static func _seg_dist(p: Vector2, a: Vector2, b: Vector2) -> float:
	return p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b))


func _check_clear(data: Dictionary, digest: PackedStringArray) -> void:
	var origin: Array = data.get("origin", [52.234, 21.024])
	var reach := Meet.RING_R + 4.0
	for row: Dictionary in Meet.MEETS:
		var ll: Array = row["ll"]
		var c := Meet.Notebook.project(origin, float(ll[0]), float(ll[1]))
		var near := INF
		var what := ""
		for key: String in ["lines", "guards", "walls", "buildings", "landmarks"]:
			for item: Variant in data.get(key, []):
				var p: Array = item["p"] if item is Dictionary else item
				if p.size() < 4 or absf(float(p[0]) - c.x) > 600.0 or absf(float(p[1]) - c.y) > 600.0:
					continue
				for i in range(0, p.size() - 3, 2):
					var dd := _seg_dist(c, Vector2(p[i], p[i + 1]), Vector2(p[i + 2], p[i + 3]))
					if dd < near:
						near = dd
						what = "%s %s" % [key, item.get("k", item.get("kind", "")) if item is Dictionary else ""]
		# The Christmas market by the Palace (landmarks/jarmark.gd, always up): its chalets and rides
		# (F 2026-11-22: meet 1's ring had stood among its chalets since the market was built).
		for h: Array in Market._jm_huts():
			var dd := c.distance_to(Market._jm_world(float(h[0]), float(h[1]))) - 2.8
			if dd < near:
				near = dd
				what = "Jarmark chalet"
		for ride: Vector2 in [Market.JM_TREE, Market.JM_CAROUSEL, Market.JM_TOWER, Market.JM_TEACUPS, Market.JM_SANTA,
				Market.JM_KURANT, Market.JM_STAGE, Market.JM_FOODZONE]:
			var dd := c.distance_to(Market._jm_world(ride.x, ride.y)) - 8.0
			if dd < near:
				near = dd
				what = "Jarmark ride or stage"
		# The market's festive props (F 2026-12-21: meet 1's middle stood 7 m from the crystal entry
		# tree, "right inside the Christmas tree"): the entry tree's foot (6 m) and every lit tree,
		# sign and light arch of JM_ANCHORS (5 m) keep the ring clear too.
		var ec: Vector2 = Market._jm_world(Market.JM_ENTRY_TREE.x, Market.JM_ENTRY_TREE.y)
		var ed := c.distance_to(ec) - 6.0
		if ed < near:
			near = ed
			what = "Jarmark entry tree"
		for key: String in Market.JM_ANCHORS:
			var row_a: Array = Market.JM_ANCHORS[key]
			var kind := String(row_a[0])
			if not (kind.contains("tree") or kind.contains("arch") or kind.contains("ornament") or kind.contains("gift")):
				continue
			var dd := c.distance_to(Market._jm_world(float(row_a[1]), float(row_a[2]))) - 5.0
			if dd < near:
				near = dd
				what = "Jarmark festive prop %s" % key
		if near < reach:
			problems.append("meet %s: a %s %.1f m from the middle (want %.0f m clear)" % [row["id"], what, near, reach])
	digest.append("rings clear")


func _check_drag_hud(digest: PackedStringArray) -> void:
	var last := -1.0
	for i in 11:
		var f := Meet.DragTacho.dial(i / 10.0)
		if f <= last:
			problems.append("the tacho's dial doesn't rise at %.1f" % (i / 10.0))
		last = f
	if Meet.DragTacho.dial(Meet.SHIFT_AT) >= Meet.DragTacho.dial(1.0) or Meet.DragTacho.dial(1.0) >= 1.0:
		problems.append("the tacho's green zone or limiter doesn't fit the dial")
	var tacho := Meet.DragTacho.new()
	tacho.k = 1.0
	var calm_was := Access.calm
	Access.calm = false
	var bounces := tacho.limiter_offset() > 0.0
	Access.calm = true
	_ok(bounces and tacho.limiter_offset() == 0.0, "NM15: the limiter needle holds steady in Calm")
	Access.calm = calm_was
	tacho.free()
	if Meet.gate_mesh(8.4).get_surface_count() != 1:
		problems.append("the start gate isn't one surface")
	var tree := Meet.DragTree.new()
	var words := PackedStringArray()
	for a in 4:
		tree.ambers = a
		words.append(tree.count_text())
	tree.green = true
	words.append(tree.count_text())
	tree.free()
	if words != PackedStringArray(["", "3", "2", "1", "START!"]):
		problems.append("the count reads %s" % str(words))
	digest.append("tacho, gate, count")


# --- the play ---------------------------------------------------------------------------------

## One frame of the car on the strip: the player's gas (0..1) and nitro, held as main.gd holds
## them through the meet's `hold_car`, then the car moves by its own tune. Call it before the
## meet's `_process` on every frame from the line to the result card.
func _drive(meet: Node, car: PlayCar, gas: float, nitro: bool, dt: float) -> void:
	car.throttle = gas
	car.nitro_hold = nitro
	car.target_dir = Vector3(sin(0.3), 0.0, -cos(0.3))
	car.steer = 0.4
	meet.hold_car(car)
	if meet.stage in [Meet.Stage.LINE, Meet.Stage.DRAG]:
		car._nitro_tick(dt)
	var cap: float = car.max_speed * car.top_mult
	var speed := car.vel.length()
	if car.throttle > 0.0 and speed < cap:
		speed = minf(cap, speed + car.accel * car.accel_mult * (1.5 if car.nitro_on else 1.0) * car.throttle * dt)
	elif speed > cap:
		speed = maxf(cap, speed - 30.0 * dt)
	elif car.throttle <= 0.0:
		speed = maxf(0.0, speed - 4.0 * dt)
	car.vel = car.target_dir * speed
	car.global_position += car.vel * dt


## One frame of the racers on the road: each loses road at its own pace; one with none left has
## arrived. Set `d.left` yourself to decide who gets there first.
func _roll(traffic: PlayTraffic, dt: float) -> void:
	for d: Driver in traffic.all:
		if d.racing and d.active:
			d.left -= (14.0 + d.id * 1.5) * dt
			if d.left <= 0.0:
				d.arrived = true


func _ok(cond: bool, what: String) -> void:
	_plays += 1
	if not cond:
		problems.append("the play: " + what)


func _make(g: LaneGraph, origin: Array) -> void:
	var world := Node3D.new()
	root.add_child(world)
	var map := PlayMap.new()
	world.add_child(map)
	_hud = PlayHud.new()
	_bubbles = Fakes.Bubbles.new()
	var talk := Fakes.Dialogue.new()
	talk.bubbles = _bubbles
	_wallet = MeetWallet.new()
	_calls = Fakes.Calls.new()
	_traffic = PlayTraffic.new()
	_traffic.graph = g
	_police = PlayPolice.new()
	_police.sfx = PlaySfx.new()
	_police.add_child(_police.sfx)
	_police.traffic = _traffic
	_car = PlayCar.new()
	for node: Node in [_hud, _bubbles, talk, _wallet, _calls, _traffic, _police, _car]:
		world.add_child(node)
	_m = TimedMeet.new()
	_m.hud = _hud
	_m.dialogue = talk
	_m.wallet = _wallet
	_m.map = map
	_m.graph = g
	_m.traffic = _traffic
	_m.police = _police
	_m.car = _car
	_m.origin = origin
	_m.vehicle = _vehicle
	_m.calendar = _calendar
	_m.place_car = _place
	world.add_child(_m)
	_m.setup(world, 7)
	_m.set_process(false)
	_director = Activities.new()
	_director.world_free = func() -> bool: return _world_free
	_director.add(_m)
	_other = Activity.new()
	_director.add(_other)
	_director.add(_calls)  # the rescue line joins last, as in main.gd (M1)


func _vehicle() -> Array:
	return [_car.global_position, _car.vel.length() * 3.6, _airborne]


func _calendar() -> Dictionary:
	return {"hour": _hour, "weekday": 5}


## main.gd's `_place_car`: the car at `at`, standing; counted.
func _place(at: Vector3, yaw: float) -> void:
	_car.global_position = at
	_car.rotation.y = yaw
	_car.vel = Vector3.ZERO
	_placed += 1


func _park_at(at: Vector3) -> void:
	_car.global_position = at
	_car.vel = Vector3.ZERO


## `seconds` of frames with the car standing (the racers rolling).
func _frames(seconds: float) -> void:
	for i in roundi(seconds / DT):
		_roll(_traffic, DT)
		_m._process(DT)


## Frames with real engine frames in between, for the script's own timers.
func _real(seconds: float) -> void:
	for i in roundi(seconds / DT):
		await process_frame
		_roll(_traffic, DT)
		_m._process(DT)


## Frames until `cond` holds (checked after each frame); false when `limit` s ran out.
func _until(cond: Callable, limit: float) -> bool:
	if cond.call():
		return true
	for i in roundi(limit / DT):
		_roll(_traffic, DT)
		_m._process(DT)
		if cond.call():
			return true
	return false


## The same with the player's gas held through the meet's `hold_car` (from the line to the card).
func _driven(seconds: float, gas: float, nitro := false) -> void:
	for i in roundi(seconds / DT):
		_drive(_m, _car, gas, nitro, DT)
		_roll(_traffic, DT)
		_m._process(DT)


func _drive_until(cond: Callable, limit: float, gas: float, nitro := false) -> bool:
	if cond.call():
		return true
	for i in roundi(limit / DT):
		_drive(_m, _car, gas, nitro, DT)
		_roll(_traffic, DT)
		_m._process(DT)
		if cond.call():
			return true
	return false


func _in(stage: int) -> bool:
	return _m.phase == Activity.Phase.RUN and _m.stage == stage


func _toast(text: String) -> bool:
	for t in _hud.toasts:
		if text in t:
			return true
	return false


func _said(pl: String) -> bool:
	return pl in _bubbles.said


func _visible_show_cars() -> Array[Node3D]:
	return _m._show_cars.filter(func(c: Node3D) -> bool: return c.visible)


func _glided() -> bool:
	for r in _m._racers:
		if not (r["glide"] as Dictionary).is_empty():
			return false
	return true


## The dice `_show_meet` draws for the crowd: where the ring of people starts, then each one's
## angle and distance.
func _crowd_dice(dice: RandomNumberGenerator) -> void:
	dice.randf()
	for k in Meet.CROWD:
		dice.randf_range(-0.12, 0.12)
		dice.randf_range(-0.8, 0.8)


## The call answered and JADĘ! pressed.
func _accept() -> void:
	_hud.toasts.clear()
	_m.ring()
	_hud.press(0)
	_hud.press(0)
	_nights += 1


## A night begun at `beat` by the test flag's jump.
func _jump(beat: String) -> void:
	_director.release_calls("bench")
	_hud.toasts.clear()
	_m.jump(beat)
	_nights += 1


## Everything put down: idle, nothing up, the dice drawn.
func _clean(what: String) -> void:
	var m := _m
	_ok(m.phase == Activity.Phase.IDLE and m.stage == Meet.Stage.NONE and m.idle() and not m.busy() and not m.under_way(), what + ": idle")
	_ok(_hud.card == "" and _hud.status == "" and _hud.pill == "", what + ": no card, status line or pill")
	_ok(not m.has_target() and not m._beacon.visible and _director.targeted() == null, what + ": no target, no ring")
	_ok(not m._scene.visible and not m._gate.visible and not m._tree.visible and not m._tacho.visible, what + ": scene, gate, tree, tacho down")
	_ok(m._show_profile.is_empty() and _visible_show_cars().is_empty(), what + ": exhibition down")
	_ok(m._racers.is_empty() and m._cordon.is_empty() and _hud.dots == 0 and not _hud.hush, what + ": racers, cordon, dots, hush gone")
	_ok(m.call_in >= Meet.NEXT_CALL.x - 1.0 and m.call_in <= Meet.NEXT_CALL.y, what + ": the next call drawn (%.0f s)" % m.call_in)


## The car's own tune and nitro given back.
func _tune(what: String) -> void:
	_ok(is_equal_approx(_car.top_mult, 1.0) and is_equal_approx(_car.accel_mult, 1.0) and is_equal_approx(_car.high_mult, 0.75) and not _car.nitro_owned and not _car.nitro_on \
			and is_equal_approx(_car.nitro_charge, 0.4) and not _car.has_event_nitro() and not _police.gentle,
			what + ": the car's tune, nitro (no strip loan left) and the police back")


## The ✕ in `label`'s stage: the words, the stand-down, everything down.
func _quit(label: String) -> void:
	var m := _m
	var down := _police.stood_down
	_hud.toasts.clear()
	_traffic.releases.clear()
	_hud.abort_pressed.emit()
	_check_releases(label + " quit")
	_ok(_toast("Spoko, następnym razem"), "the ✕ in %s: the quit toast" % label)
	_ok(_police.stood_down == down + 1, "the ✕ in %s: the chase called off" % label)
	_clean("the ✕ in " + label)
	_tune("the ✕ in " + label)
	_ok(not _calls._held(), "the ✕ in %s: the rescue calls back" % label)
	_ok(m._cordon.is_empty(), "the ✕ in %s: the cordon gone" % label)


func _check_releases(trigger: String) -> void:
	var points := _traffic.releases
	var closest := INF
	for i in points.size():
		for j in i:
			closest = minf(closest, points[i].distance_to(points[j]))
	_ok(closest >= 7.0, "NM08: %s releases are at least 7 m apart (closest %.1f m)" % [trigger, closest])


## Count the active pool cars themselves so a missing driver cannot pass the cast check.
func _stadium_ring() -> Array[Driver]:
	var ring: Array[Driver] = []
	for r: Dictionary in _m._racers:
		var d: Driver = r["d"]
		if d != null and d.active and d.parked and d.persistent and d in _traffic.cars:
			ring.append(d)
	return ring


func _check_stadium_recovered(ring: Array[Driver], when: String) -> void:
	_ok(ring.size() == Meet.RING_CARS and ring.all(func(d: Driver) -> bool: return d.pooled and not d.active and not d.persistent and d not in _traffic.cars),
			"NM08: all stadium cars are back in the pool " + when)
	_ok(not _m._stadium_cast and not _m._scene.visible and _m._racers.is_empty()
			and _m._parked_to_release.is_empty() and not _m._bawarka.visible and not _m._porsze.visible
			and _m._stadium_patrol == null,
			"NM08: the stadium scene and actors are retired " + when)


func _check_race_rules(goal: Vector3) -> void:
	var m := _m
	var session := m._race
	var rr := session.racers[0]
	# The first leg: the arrow stands on the gate, and the finish itself counts for nobody yet.
	var gate_at: Vector3 = m.meets[1]["finish"]["gate_at"]
	var start_at: Vector3 = _car.global_position
	_ok(session.legs.size() == 2 and m.target_position() == gate_at and _hud.status_title.begins_with("BANKOWY"),
			"the race leads to the gate on Plac Bankowy first (status %s)" % _hud.status_title)
	_park_at(goal)
	_ok(m._race_frame(0.0) == 0 and m.target_position() == gate_at, "the finish does not count before the gate")
	_park_at(gate_at + Vector3(3.0, 0.0, 0.0))
	_ok(m._race_frame(0.0) == 0 and session.gate_passed and m.target_position() == goal, "through the gate the arrow moves on to the finish")
	_park_at(start_at)
	for rival in session.racers:
		rival.leg = session.legs.size() - 1  # the rules below are the last leg's
	_ok(session.at == Vector2(goal.x, goal.z) and is_equal_approx(session.radius, 16.0),
			"NM01: the player's navigation target is the rivals' 16 m finish")
	var before: Vector3 = _car.global_position
	var rival_before: Vector3 = rr.d.pos
	_park_at(goal + Vector3.UP * 8.0)
	rr.d.pos = _car.global_position
	rr.d.arrived = true
	_ok(m._race_frame(0.0) == 0 and not rr.home, "NM01: neither driver finishes on a different level")
	rr.d.arrived = false
	rr.home = false
	rr.d.pos = rival_before
	var g := m.graph
	var node := session.legs[-1]
	var approaches := {}
	for e in g.node_in[node]:
		approaches[e] = g.e_s1[e] - 5.0
	for e in session.ends:
		var stretch: Vector2 = session.ends[e]
		approaches[e] = (stretch.x + stretch.y) * 0.5
	for e: int in approaches:
		var s: float = approaches[e]
		var q := g.point_at(e, s, g.lane_offset(e, 0))
		var at := Vector3(q.x, g.height(e, s), q.y)
		_park_at(at)
		var all_home := true
		for rival in session.racers:
			var old: Vector3 = rival.d.pos
			rival.d.pos = at
			all_home = all_home and session.arrived(rival)
			rival.d.pos = old
		_ok(all_home and session.at_finish(_car.global_position), "NM01: all nine drivers share the finish on %s (edge %d)" % [g.e_name[e], e])
	_ok(approaches.size() >= 1, "NM01: Aleje reaches the finish")
	_park_at(m.meets[1]["door"]["at"])
	rr.d.pos = _car.global_position
	rr.d.arrived = true
	_ok(m._race_frame(0.0) == 0 and not rr.home, "NM01: the ring's own road, 50 m past the finish, cannot place either driver")
	rr.d.arrived = false
	rr.d.pos = rival_before
	var dist := session.distances(rr, session.legs.size() - 1)
	var comparable := true
	for e in range(0, g.e_a.size(), 29):
		var s := (g.e_s0[e] + g.e_s1[e]) * 0.5
		var p := g.point_at(e, s, g.lane_offset(e, 0))
		_park_at(Vector3(p.x, g.height(e, s), p.y))
		rr.d.pos = _car.global_position
		var expected := Meet.RaceSession.remaining_from(g, dist, p, goal, session.ends)
		comparable = comparable and is_equal_approx(m._player_left(), expected) \
				and is_equal_approx(session.metres_left(rr), expected)
	_ok(comparable, "NM19: player rank reads the session's shortcut-aware distance field")
	rr.d.pos = rival_before
	_park_at(before)


## The second meet's driving status uses the player's language.
func _check_meet_status_language() -> void:
	var meet := Meet.new()
	var hud := PlayHud.new()
	meet.hud = hud
	meet.meets.assign(Meet.MEETS.duplicate(true))
	meet.meets[1]["gap"] = Vector3(100.0, 0.0, 100.0)
	meet.meet_i = 1
	meet.stage = Meet.Stage.TO_MEET
	meet._due = DT
	var language := Meet.Lang.code
	Meet.Lang.set_code(Meet.Lang.EN)
	meet._run_tick(DT)
	_ok(hud.status_title.begins_with("THE LAWN BY ALEJE"), "LANG-04: the second meet uses its English status title")
	Meet.Lang.set_code(language)
	meet.free()
	hud.free()


func _play(g: LaneGraph, origin: Array, digest: PackedStringArray) -> void:
	_make(g, origin)
	var m := _m
	var dice := RandomNumberGenerator.new()
	dice.seed = 7
	var first := dice.randf_range(Meet.FIRST_CALL.x, Meet.FIRST_CALL.y)
	_ok(m.call_in == first and m._rng.state == dice.state, "setup draws the first call from the seed")
	_ok(m.idle() and not m.busy() and not m.under_way() and not m.has_target() and m.target_position() == Vector3.INF and m.stop_spot() == Vector3.INF, "at rest: idle, not busy, no target")
	_ok(m.meets.size() == 2 and bool(m.strip.get("ok", false)) and _director.list.has(m) and m.free_now.is_valid(), "the real graph gives both meets and the strip; the director has it")

	# 1. Darek's clock.
	_hour = 12.0
	var t0: float = m.call_in
	_frames(2.0)
	_ok(m.call_in < t0 - 1.5, "by day (12 h) with time.by_day the clock stands (F 2026-11-19: Darek calls by day too)")
	GameTime.BY_DAY = 0.0  # the hours rule alone, to the end of this block
	t0 = m.call_in
	_frames(2.0)
	_ok(m.call_in == t0, "by day (12 h) the clock stands")
	_hour = 23.0
	_world_free = false
	_frames(2.0)
	_ok(m.call_in == t0, "the director says not free: the clock stands")
	_world_free = true
	m.auto = false
	_frames(2.0)
	_ok(m.call_in == t0, "auto off: the clock stands")
	m.auto = true
	_frames(2.0)
	_ok(m.call_in < t0 - 1.5 and m.call_in > t0 - 2.5, "at night (23 h), free and auto: the clock counts (%.2f s of 2)" % (t0 - m.call_in))
	_hour = 12.0
	m.force = true
	t0 = m.call_in
	_frames(2.0)
	_ok(m.call_in < t0 - 1.5, "with force it counts by day")
	m.force = false
	GameTime.BY_DAY = 1.0  # pacing.json's (check_game_time)
	_hour = 23.0
	m.call_in = 0.4
	_hud.toasts.clear()
	_frames(1.0)
	_ok(m.phase == Activity.Phase.RING and _hud.card.contains("DZWONI") and m.call_in <= 0.0, "the clock runs out: the phone rings")
	_hour = 12.0
	_ok(not m.ring() and not m.meet_in_person(), "while it rings, ring() and meet_in_person() say no")
	_ok(not m.busy() and not m.idle(), "a ringing phone is not busy, and not idle")

	# 2. The call and the offer.
	_hud.abort_pressed.emit()
	_ok(m.phase == Activity.Phase.RING and _hud.card.contains("DZWONI"), "the ✕ does nothing on a call")
	_frames(Meet.RING_LIFE + 0.5)
	var drawn := dice.randf_range(Meet.NEXT_CALL.x, Meet.NEXT_CALL.y)
	_ok(m.phase == Activity.Phase.IDLE and _toast("Nieodebrane") and _hud.card == "", "a call nobody answers goes after RING_LIFE: the missed-call toast, idle")
	_ok(m._rng.state == dice.state and m.call_in <= drawn and m.call_in > drawn - 40.0, "the dice: the missed call draws call_in once (%.0f s)" % m.call_in)
	m.call_in = 900.0
	var state: int = m._rng.state
	_hud.toasts.clear()
	_ok(m.ring() and m.phase == Activity.Phase.RING, "ring() rings (--meet-call)")
	_hud.press(1)
	_ok(m.idle() and _toast("Odrzucono") and _hud.card == "" and m._rng.state == state, "a declined call: its toast, idle, no dice")
	_hud.toasts.clear()
	m.ring()
	_hud.press(0)
	_ok(m.phase == Activity.Phase.OFFER and m.busy() and not m.idle() and _hud.card.contains("DAREK"), "the offer card: busy from here")
	_ok(not m.under_way(), "the offer card: the night is not under way yet (the clock jumps at JADĘ!)")
	_hud.abort_pressed.emit()
	_ok(m.phase == Activity.Phase.OFFER and _hud.card.contains("DAREK"), "the ✕ does nothing on an offer")
	_hud.press(1)
	_ok(m.idle() and _toast("Dobra. Lena zrobi") and _hud.card == "" and m._rng.state == state, "a declined offer: its toast, idle, no dice")
	_hud.toasts.clear()
	m.ring()
	_hud.press(0)
	_frames(Meet.RING_LIFE + 0.5)
	_ok(m.idle() and _hud.toasts.is_empty() and _director.inbox().is_empty() and _hud.card == "" and m._rng.state == state,
			"an answered call with an expired offer leaves no missed call")
	var saved: Array[Dictionary] = m.meets.duplicate()
	var one: Array[Dictionary] = [saved[0]]
	m.meets = one
	_ok(not m.ring() and not m.meet_in_person(), "with one meet there is no call and no meeting")
	m.meets = saved
	var strip_saved: Dictionary = m.strip
	m.strip = {"ok": false}
	_ok(not m.ring() and not m.meet_in_person(), "with no strip there is no call and no meeting")
	m.strip = strip_saved
	_ok(m.idle() and _hud.card == "", "refused rings left nothing up")

	# 3. JADĘ!: night 1.
	var gap: Vector3 = m.meets[0]["gap"]
	_park_at(Vector3(400.0, 0.0, 400.0))
	_director.release_calls("bench")
	_accept()
	_ok(m.phase == Activity.Phase.RUN and m.stage == Meet.Stage.TO_MEET and m.under_way() and m.busy() and _director.busy(), "JADĘ!: the night is under way")
	_crowd_dice(dice)
	for k in Meet.RING_CARS:
		dice.randi()
	_ok(m._rng.state == dice.state, "the dice: JADĘ! draws the crowd's places and a shape for each parked car")
	_ok(_calls._held() and m.run_serial == 1, "the rescue calls held, the night counted")
	_ok(_toast("Jedź na spot") and _hud.card == "", "the toast, the cards down")
	_ok(m._scene.visible and _traffic.count("add_parked_car") == Meet.RING_CARS and m._racers.size() == Meet.RING_CARS + 2, "the scene is up with RING_CARS parked cars from the traffic, Darek and Lena")
	_ok(m._bawarka.visible and m._porsze.visible and m._crowd.visible, "Darek's Bawarka, Lena's Porszę and the crowd are up")
	var person: Node3D = m._beacon.get("_person")
	_ok(m._beacon.visible and is_equal_approx(float(m._beacon.get("_ring_radius")), Meet.MEET_R * 0.7) and not person.visible \
			and m._beacon.global_position.is_equal_approx(gap), "the ring in the gap, MEET_R * 0.7, nobody in it")
	_ok(not bool(m._beacon.get("waving")), "the club's ring does not wave")
	_ok(m.has_target() and m.target_position() == gap and m.target_colour() == Meet.COLOUR and _director.targeted() == m and m.stop_spot() == Vector3.INF, "the arrow's target is the gap itself; no stop assist")
	_frames(0.6)
	_ok(_hud.status_title.begins_with("PLAC TEATRALNY") and _hud.status_title.contains("SPOT") and _hud.status == "Stań w luce między autami" and _hud.tint == Meet.COLOUR, "the status line: PLAC TEATRALNY · SPOT")
	_ok(_hud.distance == "%d m" % roundi(Vector2(400.0, 400.0).distance_to(Vector2(gap.x, gap.z))) and _hud.progress == 0.0 and _hud.badge == "", "the status line: the metres to the gap, an empty bar, no badge (%s)" % _hud.distance)
	var drawn0: int = _hud.lines
	_frames(1.0)
	_ok(_hud.lines - drawn0 >= 3 and _hud.lines - drawn0 <= 5, "the stages run on the quarter-second step (%d status lines in a second)" % (_hud.lines - drawn0))
	_ok(not _director.may_start(_other) and not _other.free_now.call(), "under way: the director refuses another activity")

	# 4. The conversation starts while driving in and the stop cues the warning.
	var greeting: String = Meet.DialogueTable.words("night_meet", Meet.MEET_LINES[0][1])[0]
	var approach1 := m._run_t
	_park_at(gap + Vector3(70.0, 0.0, 0.0))
	_car.vel = Vector3(-10.0, 0.0, 0.0)
	_frames(0.4)
	_ok(not _said(greeting), "meet 1 is quiet beyond the approach radius")
	for i in 300:
		_car.global_position += _car.vel * DT
		_frames(DT)
	_ok(_in(Meet.Stage.TO_MEET) and _said(greeting), "meet 1 greeting plays on the drive within 60 m")
	for line: Array in Meet.MEET_LINES:
		_ok(_said(Meet.DialogueTable.words("night_meet", line[1])[0]), "meet 1 approach line: " + String(line[1]))
	var meet1_arrival := m._run_t
	_park_at(gap)
	_frames(0.6)
	_ok(_in(Meet.Stage.TO_MEET) and _hud.progress > 0.2 and _hud.progress < 1.0 and _hud.distance == "0 m", "standing in the gap fills the status line's bar (%.2f)" % _hud.progress)
	_ok(_until(_in.bind(Meet.Stage.MEET), 3.0), "stopped in the gap: the club is at the meet")
	_ok(not m.has_target() and not m._beacon.visible and _hud.status == "", "at the meet: no target, no status line")
	var cleared0: int = _bubbles.cleared
	_ok(_until(func() -> bool: return m._tell_t >= 0.0, 3.0) and m._run_t - meet1_arrival <= 3.0,
			"meet 1 warning begins within 3 s of reaching the gap")
	var warning1 := m._run_t
	_ok(_bubbles.cleared == cleared0 + 1, "PT-64: the warning clears the meet bubbles")
	_ok(_until(_in.bind(Meet.Stage.RAID), 3.0), "the warning leads into raid 1")
	var raid1 := m._run_t
	_ok(_hud.banners.has("NALOT!") and _police.raids.size() == 1 and int(_police.raids[0][1]) == Meet.RAID_CARS and int(_police.raids[0][2]) == Meet.RAID_LEVEL, "the banner NALOT!, police.raid once with RAID_CARS at RAID_LEVEL")
	_ok(_police.cordon.size() == Meet.CORDON and m._cordon.size() == Meet.CORDON, "CORDON patrol cars asked for")
	_ok(m._crowd_run > 0.0 and not m._drifting and not m._tandem and not _glided(), "the crowd runs, the drift stops, every racer starts to glide")
	_frames(0.1)
	_ok(_hud.dots == m._racers.size(), "the racers show on the minimap")
	await _real(1.8)
	_ok(_hud.banner == "", "the banner goes after 1.6 s")
	# The night's pot: the siren tell came, the player parked in the ring is boxed (no CZYSTO), a clean
	# player is 22 m out; a caution halves the pot, never to nothing by itself.
	_ok(m._tell_t < 0.0 and not m.raid_clean, "the siren tell came first and the player in the ring is boxed (no CZYSTO)")
	var pot_save: int = m.pot
	# PT-64: a bonus is a quest toast (not the dropped ambient kind), and the tell clears Lena's subtitle.
	var toasts0: int = _hud.toasts.size()
	var amb0: int = _hud.ambient.size()
	m._pot_add(60, "CZYSTO!", "CLEAN!")
	_ok(_hud.toasts.size() == toasts0 + 1 and _hud.ambient.size() == amb0 and String(_hud.toasts[-1]).contains("60"), "PT-64: +60 CZYSTO! is a normal-priority toast")
	m.pot = pot_save
	m.pot_parts.pop_back()
	_ok(m._punctual >= Meet.POT_PUNCTUAL, "NA CZAS allows at least POT_PUNCTUAL s, more for a long way (%.0f s, PT-59)" % m._punctual)
	m.pot = 100
	_wallet.cautions_today += 1
	m._mandat_poll()
	_ok(m.pot == 50, "a caution halves the pot (MANDAT)")
	m._mandat_poll()
	_ok(m.pot == 50, "one halving per caution")
	_ok(m.night_bar() == "●●○○○ · 50 zł", "the night bar: the second beat and the pot (%s)" % m.night_bar())
	m.pot = pot_save
	# Critique 3.3: CHASER_AT s after NALOT! two of the four become chasers, the other two stay boxed.
	_ok(_police.chasers.is_empty(), "no cordon car chases before CHASER_AT")
	_police.chase = true
	_ok(_until(func() -> bool: return m._chasers_sent, Meet.CHASER_AT), "the cordon sends chasers during the raid")
	_ok(_police.chasers.size() == Meet.CHASERS and m._cordon.size() == Meet.CORDON - Meet.CHASERS and _in(Meet.Stage.RAID), "CHASERS cordon cars join the chase, the rest stay")
	_police.chase = false

	# 5. The pin, the race.
	_ok(_until(_in.bind(Meet.Stage.RACE), 10.0), "PIN_AFTER s after the sirens the race begins")
	var race_start := m._run_t
	_ok(m.race_most_usec > 0, "the race timing peak includes work during the raid")
	_ok(_hud.notes.size() == 1 and _hud.notes[0].begins_with("COTAM · WNRC"), "the COTAM note")
	var goal: Vector3 = m.meets[1]["finish"]["at"]
	_ok(m.has_target() and m.target_position() == m.meets[1]["finish"]["gate_at"] and m.target_colour() == Meet.PIN_COLOUR and _director.targeted() == m, "the race targets the gate on Plac Bankowy in PIN_COLOUR")
	_ok(Color(m._beacon.get("_colour")) == Meet.PIN_COLOUR and is_equal_approx(float(m._beacon.get("_ring_radius")), Meet.PackRace.GATE_R), "the beacon marks the gate's circle")
	_ok(_until(_glided, 40.0), "every racer reaches the road")
	# Racer AI step 6b part 1b: each racer drives its own CLUB profile (ladder.gd) on the race
	# session, with a plan, in the player's own car (its top, never over it).
	var handed := true
	var lamps := 0
	# (The pack's class top: the hatch's on the shared speed curve, pull_curve.gd TOP.)
	var top: float = _car.max_speed * _car.top_mult * preload("res://scripts/pull_curve.gd").TOP
	for r in m._racers:
		var d: Driver = r["d"]
		var club := Meet.Ladder.club(int(r["glow"]))
		handed = handed and d != null and d.persistent and not d.parked and d.racing and d.plan != null and is_equal_approx(d.race_top, top) \
				and d.race_share == float(club["share"]) and is_equal_approx(d.race_accel, preload("res://scripts/pull_curve.gd").racer_pull(float(club["race_accel"]), float(club["share"]), top)) and d.race_lat == float(club["lat"]) \
				and d.race_brake == float(club["brake"]) and d.race_block == float(club["block"]) \
				and d.speed_factor == Meet.Ladder.CLUB_PACE.x and d.accel_factor == Meet.Ladder.CLUB_PACE.y and d.cuts is Dictionary and not (d.cuts as Dictionary).is_empty()
		if r.get("lamps") is Node3D and (r["lamps"] as Node3D).get_node_or_null("brake") != null:
			lamps += 1
	_ok(handed, "the racers are in traffic: unparked, persistent, racing with a plan, each its CLUB profile at the player's top, the club's pace, every shortcut")
	_ok(lamps == m._racers.size(), "every racer has its race lights (%d of %d)" % [lamps, m._racers.size()])
	_ok(_traffic.count("unpark") == Meet.RING_CARS and _traffic.count("add_node_driver") == 2 and _traffic.count("race_to") == Meet.RING_CARS + 2, "pool cars unparked, Darek and Lena node drivers, race_to for all")
	_check_race_rules(goal)
	_ok(is_equal_approx(float(m._beacon.get("_ring_radius")), Meet.ARRIVE_R), "past the gate the beacon marks the shared finish circle")
	# On the last leg (the rules left the player and the pack there), alone in front on Aleje.
	var last_road: int = m.meets[1]["finish"]["approach"]
	var alone := g.point_at(last_road, g.e_s1[last_road] - 60.0, g.lane_offset(last_road, 0))
	_park_at(Vector3(alone.x, g.height(last_road, g.e_s1[last_road] - 60.0), alone.y))
	_frames(1.5)  # a jump across town is not a gap: the line drops the old names first
	# A4: first, the gap line names only those behind (or the plain hint before two samples settle).
	_ok(_hud.badge.begins_with("1/") and _hud.status_title.contains("WYŚCIG") and not _hud.status.contains("Z PRZODU")
			and (_hud.status == "Bądź pierwszy na miejscu" or _hud.status.begins_with("Z TYŁU ")), "nobody ahead: the badge 1/n (%s)" % _hud.status)
	_ok(_hud.tint == Meet.PIN_COLOUR, "the race's status line is in the pin's colour")
	# The race lasts longer than a raid's PIN_AFTER: the second raid must count its own time.
	_frames(Meet.PIN_AFTER)
	var ahead0: Driver = m._racers[0]["d"]
	var ahead1: Driver = m._racers[1]["d"]
	var finish_edge: int = m.meets[1]["finish"]["approach"]
	var lead_s := g.e_s1[finish_edge] - 25.0
	var lead_at := g.point_at(finish_edge, lead_s, g.lane_offset(finish_edge, 0))
	ahead0.pos = Vector3(lead_at.x, g.height(finish_edge, lead_s), lead_at.y)
	ahead1.pos = ahead0.pos
	_frames(0.6)
	_ok(_hud.badge == "3/9", "two ahead: the badge 3/9 (%s)" % _hud.badge)
	ahead0.pos = goal
	m._race_frame(DT)
	ahead1.active = false
	m._racer_dots()
	_ok(m._racers[0].get("there", false) and _hud.dots == m._racers.size() - 2,
			"NM01: finished racers and inactive drivers leave the minimap")
	ahead1.active = true
	var money: int = _wallet.zl
	var respect: int = _wallet.respect
	var pot0: int = m.pot
	_hud.toasts.clear()
	dice.state = m._rng.state
	_park_at(goal)
	ahead0.pos = goal
	ahead1.pos = goal
	m._step_t = 0.0
	var peak_before_finish := m.race_most_usec
	# OP21-A1 (Opus 5.6 review): a racer the camera sees at the finish keeps its place; it is not
	# parked straight into the stadium ring 190 m away (`_ring_late` takes it there out of view).
	var seen_was: bool = _traffic.seen
	_traffic.seen = true
	var before_finish: Array[Vector3] = []
	for r: Dictionary in m._racers:
		before_finish.append(m._racer_pos(r))
	_frames(DT)
	var jumped := 0
	for i in mini(before_finish.size(), m._racers.size()):
		if m._racer_pos(m._racers[i]).distance_to(before_finish[i]) > 3.0:
			jumped += 1
	_ok(m.place > 0 and jumped == 0 and m._ring_late.size() > 0 and not m._drifting,
			"OP21-A1: no racer in view jumps at the finish (%d jumped, %d on their way to the ring)" % [jumped, m._ring_late.size()])
	# The two at the line drive into their slots in view; the ones out of view are put there.
	_frames(Meet.TICK + DT * 2.0)
	_traffic.seen = false
	var longest := 0.0
	var steps := 0
	var was0: Vector3 = ahead0.pos
	while (not m._ring_late.is_empty() or steps < 20) and steps < 600:
		_frames(DT)
		steps += 1
		longest = maxf(longest, ahead0.pos.distance_to(was0))
		was0 = ahead0.pos
	_ok(m._ring_late.is_empty() and longest < 1.0 and steps > 40 and ahead0.pos.is_equal_approx(m.meets[1]["slots"][0]),
			"a rival in view at the finish drives into its slot (%d frames, %.2f m at most in one)" % [steps, longest])
	_traffic.seen = seen_was
	var race_finish := m._run_t
	var stadium_gap: Vector3 = m.meets[1]["gap"]
	_ok(_in(Meet.Stage.TO_MEET) and m.target_position() == stadium_gap, "S3-37: the first grounded finish frame settles and targets the plaza gap")
	_ok(m.race_most_usec >= peak_before_finish, "the race timing peak persists through the finish")
	digest.append("race frame peak %d us, rank branch peak %d us, gap sample max %d mean %.1f us (%d)" % [peak_before_finish,
			m.rank_most_usec, m.gap_most_usec, m.gap_spent_usec / maxf(m.gap_samples, 1.0), m.gap_samples])
	_frames(Meet.HOLD + 0.5)
	_ok(_in(Meet.Stage.TO_MEET), "NM01: waiting at the finish keeps the approach to meet 2 open")
	var second_greeting: String = Meet.DialogueTable.words("night_meet", Meet.MEET2_LINES[0][1])[0]
	_ok(_said(second_greeting), "meet 2's first line starts just past the race finish")
	_car.vel = (stadium_gap - goal) / 8.0
	for i in 450:
		_car.global_position += _car.vel * DT
		_frames(DT)
	for line: Array in Meet.MEET2_LINES:
		_ok(_said(Meet.DialogueTable.words("night_meet", line[1])[0]), "meet 2 approach line: " + String(line[1]))
	_ok(_in(Meet.Stage.TO_MEET), "the club talks on the drive before the plaza stop")
	var meet2_arrival := m._run_t
	_park_at(stadium_gap)
	_ok(_until(_in.bind(Meet.Stage.MEET2), 3.0), "NM01: stopping in the plaza ring starts meet 2")
	_crowd_dice(dice)
	_ok(m._rng.state == dice.state, "the dice: meet 2 draws its crowd's places and no cars")
	var pay: Array = Meet.place_pay(3)
	_ok(m.place == 3 and m.last_pay == pay and _wallet.zl == money and m.pot == pot0 + int(pay[0]) and _wallet.respect == respect + int(pay[1]) and "meet_race" in _wallet.kinds, "third place: the money into the pot, the respect paid (the night's pot %d zł)" % m.pot)
	_ok(_toast("3. MIEJSCE") and not m.has_target() and _hud.status == "", "the toast, no target, no status line")
	_ok(m.meet_i == 1 and m._tandem and m._drifting and m._skajlajner.visible and m._scene.visible, "meet 2 is up with the tandem and Tadek's car")
	var stadium_ring := _stadium_ring()
	_ok(stadium_ring.size() == Meet.RING_CARS and m._bawarka.visible and m._porsze.visible,
			"NM08: six active persistent parked cars and both actors before raid 2")
	var lamps_left := 0
	for r in m._racers:
		lamps_left += 1 if r.has("lamps") or r.has("r") else 0
	_ok(m._race == null and lamps_left == 0, "the race is over: its session and every racer's lights gone")

	# 6. Meet 2, the second raid, the pin to the drag.
	_ok(_until(func() -> bool: return m._tell_t >= 0.0, 3.0) and m._run_t - meet2_arrival <= 3.0,
			"meet 2 warning begins within 3 s of reaching the gap")
	var warning2 := m._run_t
	var warning_ring := _stadium_ring()
	_ok(warning_ring == stadium_ring and m._bawarka.visible and m._porsze.visible,
			"NM08: the stadium cast stays through the warning")
	_ok(_until(_in.bind(Meet.Stage.RAID2), 3.0), "the warning leads into raid 2")
	var raid2 := m._run_t
	var stadium_positions := PackedVector3Array()
	for d: Driver in stadium_ring:
		stadium_positions.append(d.pos)
	var darek_at := m._bawarka.global_transform
	var lena_at := m._porsze.global_transform
	var stadium_patrol: Driver = m._stadium_patrol
	_ok(stadium_patrol != null and stadium_patrol.active and stadium_patrol.parked
			and stadium_patrol.lights and stadium_patrol.pos.is_equal_approx(m._exit_b),
			"NM04: NALOT puts a lit parked patrol at exit B before a search verdict")
	_ok(_hud.banners.count("NALOT!") == 2 and _police.raids.size() == 1 and _police.cordon.size() == Meet.CORDON
			and m._search_t >= 0.0 and m._pool.visible, "NM04: raid 2 starts the search without a chase or second cordon")
	var search_words := Meet.DialogueTable.words("night_meet", "searchlight_objective")
	_ok(search_words[0] != search_words[1] and _hud.search_prompt == search_words + [Meet.Messages.QUEST_LINE],
			"NM04: the search starts with the bilingual quest instruction")
	_ok(m.search_pos(0.0) == m._exit_a and m.search_pos(Meet.SEARCH_LIT) == m._exit_a and m.search_pos(Meet.SEARCH_T) == m._exit_b \
			and m.search_pos((Meet.SEARCH_LIT + Meet.SEARCH_T) * 0.5).is_equal_approx(m._exit_a.lerp(m._exit_b, 0.5)), "the light sits on exit A for SEARCH_LIT s, then crosses to exit B by SEARCH_T")
	_frames(Meet.PIN_AFTER - 1.5)
	_ok(_in(Meet.Stage.RAID2), "the second raid counts its own PIN_AFTER s (not on from the race's)")
	_traffic.releases.clear()
	_ok(_until(_in.bind(Meet.Stage.TO_DRAG), 2.0), "the pin to the drag")
	var strip_pin := m._run_t
	var positions_at_pin := PackedVector3Array()
	for d: Driver in stadium_ring:
		positions_at_pin.append(d.pos)
	var ring_at_pin := _stadium_ring()
	if verbose:
		print("NM08 stadium active parked cars: MEET2 arrival %d, MEET2 warning %d, TO_DRAG pin %d"
				% [stadium_ring.size(), warning_ring.size(), ring_at_pin.size()])
	_ok(_traffic.releases.is_empty() and positions_at_pin == stadium_positions and ring_at_pin == stadium_ring
			and m._scene.visible and m._bawarka.visible and m._bawarka.global_transform == darek_at
			and m._porsze.visible and m._porsze.global_transform == lena_at and m._crowd.is_visible_in_tree()
			and m._smoke.is_visible_in_tree() and stadium_patrol != null and stadium_patrol.active,
			"NM08: the pin leaves the visible stadium cast in place")
	_ok(m._search_t < Meet.SEARCH_T and _hud.search_prompt == search_words + [Meet.Messages.QUEST_LINE],
			"NM04: the drag pin arrives during the search without withdrawing the instruction")
	var pot_lit: int = m.pot
	_ok(_until(func() -> bool: return m.search_found, Meet.SEARCH_T + 2.0) and _police.raids.size() == 2
			and not m.search_clear and not m._pool.visible and _hud.search_prompt.is_empty() and m.pot == maxi(pot_lit / 2, 1),
			"NM04: timeout after the pin dispatches once, clears the instruction and halves the pot")
	var line_at := m.strip_at(0.0)
	_ok(_hud.notes.size() == 2 and m._gate.visible and m._gate.mesh != null and _hud.dots == 0, "the note and gate are up")
	_ok(m.has_target() and m.target_position() == line_at and m._beacon.global_position.is_equal_approx(line_at)
			and is_equal_approx(float(m._beacon.get("_ring_radius")), Meet.LINE_R * 0.6), "the pin targets the staging marker")
	_traffic.seen = false
	_frames(0.6)
	_ok(m._cordon.is_empty() and not m._flash.visible, "the cordon leaves once out of sight")
	_ok(_stadium_ring() == stadium_ring, "NM08: the stadium cast stays while the player is nearby")
	_traffic.seen = true
	_park_at(m.meets[1]["at"] + Vector3(200.0, 0.0, 0.0))
	_frames(Meet.TICK * 2.0)
	_ok(_stadium_ring() == stadium_ring and m._porsze.visible, "NM08: the cast stays while the camera still sees it")
	_traffic.seen = false
	_frames(Meet.TICK * 2.0)
	_check_stadium_recovered(stadium_ring, "off-screen beyond 150 m")
	_ok(stadium_patrol != null and stadium_patrol.pooled and not stadium_patrol.active
			and stadium_patrol not in _police.chasers, "NM04: the lit patrol returns to its pool without joining the pursuit")
	_ok(_police.raids.size() == 2 and m.pot == maxi(pot_lit / 2, 1), "NM04: timeout gives only one verdict and fine")
	_traffic.seen = true
	var on_strip := _traffic.spawn(m.strip_at(60.0))
	var off_strip := _traffic.spawn(Vector3(5000.0, 0.0, 5000.0))
	# F 2026-12-03: START DRAG and ⬆ BIEG are for the pad and the keys only (on touch the line and the
	# rev counter do it); this run is a pad player's, the touch one is below.
	_hud.pad_mode = true
	var strip_arrival := m._run_t
	_park_at(m.strip_at(-30.0))
	_car.vel = Vector3(0.0, 0.0, -8.0)
	_ok(_until(func() -> bool: return _hud.pill == "drag", 0.3), "START DRAG is ready on the moving approach")
	var staging_ready := m._run_t
	_ok(not m._show_profile.is_empty() and _said(String(Meet.DRAG_LINES["watch"][1])), "the optional exhibition starts on approach")
	_ok(_hud.pill_word == "START DRAG" and m._beacon.visible and m.target_position().is_equal_approx(line_at),
			"the staging marker and START DRAG stay active during the exhibition")

	# 7. On the line (the pill's button), the launch, the shifts.
	var placed0 := _placed
	var nitro_before: bool = _car.nitro_owned
	_hud.toasts.clear()
	dice.state = m._rng.state
	_hud.context_pressed.emit("drag")
	_ok(m.stage == Meet.Stage.LINE and _hud.pill == "" and not m.has_target() and _placed == placed0 + 1,
			"START DRAG: on the line, the car put there once")
	_ok(_police.chasing() and _police.can_stage_drag(), "NM04: a late found chase leaves drag staging available")
	_ok(m._show_profile.is_empty() and _visible_show_cars().is_empty(), "staging stops and hides the exhibition before placing the player")
	dice.randf_range(0.0, Meet.TREE_JITTER)
	_ok(m._rng.state == dice.state, "the dice: the tree draws its jitter once")
	_ok(m._tree.visible and m._tacho.visible and m._tacho.staging and m._gate.visible, "the tree and the tacho are up")
	_ok(not nitro_before and not _car.nitro_owned and _car.nitro_bottles == 1 and m.drag_night() == 1, "night 1: no bottle on the car")
	_ok(is_equal_approx(_car.top_mult, Meet.DRAG_TOP * float(Meet.GEARS[0])), "the car's top held to first gear")
	_ok(_hud.hush and _bubbles.cleared >= 1 and _bubbles.quiet_all and _police.gentle, "the quiet screen on, the bubbles cleared, the police gentle")
	_ok(_police.drag_active, "S3-33: staging tells police that the drag owns the controls")
	_ok(not on_strip.active and off_strip.active, "the traffic on the strip is cleared, the rest stays")
	var staged := m._run_t
	# Coast, then gas for the last 0.52 s: the revs land in the launch zone at green.
	_driven(2.88, 0.0)
	_ok(_car.vel == Vector3.ZERO and m.stage == Meet.Stage.LINE, "on the line the car stays (no false start by gas)")
	_ok(_drive_until(func() -> bool: return m.stage == Meet.Stage.DRAG, 3.0, 1.0), "green after TREE_PRE + 3 * TREE_STEP")
	var green := m._run_t
	_ok(m._tree.green and not m._tacho.staging and m._boost_t > 0.0 and Meet.launch_grade(m._revs) == "perfect", "the revs in the launch zone (%.2f): a perfect launch, a burst" % m._revs)
	# PT-63: a car that turns onto the strip 12 m ahead mid-run is gone within a frame, not at the next tick.
	var late_car := _traffic.spawn(m.strip_at(m._player_s + 12.0))
	_driven(0.05, 1.0)
	_ok(not late_car.active, "PT-63: a car on the strip 12 m ahead is swept within a few frames")
	var gears_ok := true
	for k in 3:
		var top_before := _car.top_mult
		var reached := _drive_until(func() -> bool: return m._shift_w >= 0.0, 12.0, 1.0)
		var pill_up := _hud.pill == "drag_shift"
		_hud.context_pressed.emit("drag_shift")
		_driven(0.05, 1.0)
		gears_ok = gears_ok and reached and pill_up and m._gear == k + 1 and m._boost_t > 0.0 and _hud.pill == "" \
				and is_equal_approx(_car.top_mult, Meet.DRAG_TOP * float(Meet.GEARS[k + 1])) and _car.top_mult > top_before
	_ok(gears_ok, "three perfect shifts: the pill, the gear, a burst, the car's tune with the gear")
	_hud.pad_mode = false
	money = _wallet.zl
	respect = _wallet.respect
	var pot_win: int = m.pot

	# 8. The ends: the win.
	_wallet.persistent = true
	var writes := _wallet.write_count()
	var file_writes := _wallet.file_writes
	_ok(_drive_until(_in.bind(Meet.Stage.RESULT), 30.0, 1.0), "across 402 m")
	print("check_street_meet beat seconds: approach 1 %.2f, gap 1 to warning %.2f, warning 1 %.2f, raid 1 %.2f, race %.2f" % [
		meet1_arrival - approach1, warning1 - meet1_arrival, raid1 - warning1, race_start - raid1, race_finish - race_start])
	print("check_street_meet beat seconds: finish to gap 2 %.2f, gap 2 to warning %.2f, warning 2 %.2f, raid 2 %.2f, pin to strip %.2f, staging ready %.2f, tree %.2f, drag %.2f" % [
		meet2_arrival - race_finish, warning2 - meet2_arrival, raid2 - warning2, strip_pin - raid2,
		strip_arrival - strip_pin, staging_ready - strip_arrival, green - staged, m._run_t - green])
	_ok(m.drag_won and _hud.card == "RESPEKT!" and _hud.buttons == 1 and m.drag_time > 0.0, "before Tadek: RESPEKT!, one button (%.2f s)" % m.drag_time)
	_ok(_wallet.zl == money + pot_win * 2 and _wallet.respect == respect + int(Meet.DRAG_PAY[1]) and "meet_drag" in _wallet.kinds and m.pot == 0, "a win pays the pot doubled (%d × 2 zł)" % pot_win)
	_ok(bool(_wallet.keep.get("wnrc_member", false)) and int(_wallet.keep.get("wnrc_wins", 0)) == 1 and is_equal_approx(float(_wallet.best.get("drag_402", -1.0)), snappedf(m.drag_time, 0.1)), "the club card kept, the record (snapped to 0.1 s, as wallet.gd keeps it)")
	_ok(_wallet.write_count() == writes + 1, "the drag win is one save write")
	_ok(_wallet.file_writes == file_writes + 1, "the drag win writes the save file exactly once")
	var bank := RealWallet.new()
	bank.path = _wallet.path
	bank.load_save()
	_ok(bank.zl == money + pot_win * 2 and bank.respect == _wallet.respect and not bank.keep.has(RealWallet.MEET_POT_KEY)
			and bank.cars.has(Upgrades.MEET_CAR) and bank.keep.get(BAWARKA_OPEN, false)
			and bank.keep.get("wnrc_member", false) and bank.keep.get("wnrc_wins", 0) == 1
			and bank.best_time("drag_402") == _wallet.best_time("drag_402"), "the win reloads with pay, prize, club card and record before OK")
	bank.free()
	_wallet.persistent = false
	_tune("the win")
	_ok(not _police.drag_active, "S3-33: the drag result releases police controls")
	_ok(not m._tacho.visible and not m._tree.visible and not _hud.hush and _hud.pill == "", "the tacho, tree, pill and quiet screen down")
	_hud.abort_pressed.emit()
	_ok(m.stage == Meet.Stage.RESULT and _hud.card == "RESPEKT!", "the ✕ does nothing on the result card")
	dice.state = m._rng.state
	_hud.press(0)
	_clean("OK after the win")
	var next_call := dice.randf_range(Meet.NEXT_CALL.x, Meet.NEXT_CALL.y)
	_ok(m._rng.state == dice.state and m.call_in == next_call, "the dice: the night's end draws the next call once (%.0f s)" % m.call_in)
	_ok(not _calls._held() and _wallet.keep.has("wnrc_member"), "the rescue calls as they were")
	_ok(_director.may_start(_other), "after the night the director lets another start")
	_ok(_hud.broadcast == 0, "no press went unowned")

	# Night 2: in person, held calls (main.gd's own hold, through the director); the loss, REWANŻ, the
	# false start, off the strip.
	var finished: Array[String] = []
	m.invites["meet"] = ["Nocny spot", "Night meet"]
	m.story_finished = func(id: String) -> void:
		if id not in finished:
			finished.append(id)
	_director.hold_calls("bench", Activity.RescueCalls.HOLD)
	_park_at(Vector3(400.0, 0.0, 400.0))
	var shown: int = _hud.shown
	_ok(m.meet_in_person() and m.stage == Meet.Stage.TO_MEET and m.phase == Activity.Phase.RUN and _hud.shown == shown and _hud.card == "", "meet_in_person() starts the night with no call")
	_nights += 1
	_ok(not _director.may_start(_other) and not m.meet_in_person() and not m.ring(), "the director refuses a second while the night is on; no second start")
	var approach := "Drive to the meet: Plac Teatralny"
	_ok(_hud.toasts_en.back() == approach, "the normal approach gives directions to Plac Teatralny")
	m.jump("drag")
	_ok(_hud.dismissed_toasts.has(approach), "PT-73: jumping to the drag retires the skipped approach's toast")
	_park_at(m.strip_at(0.0))
	_ok(_until(_in.bind(Meet.Stage.LINE), 3.0) and _hud.pill == "", "stopping on the line stages the run")
	var tadek_wins := int(_wallet.keep.get("wnrc_wins", 0))
	m.pot = 100
	money = _wallet.zl
	respect = _wallet.respect
	_wallet.cars.erase(Upgrades.MEET_CAR)
	_wallet.keep.erase(BAWARKA_OPEN)
	_wallet.persistent = true
	writes = _wallet.write_count()
	file_writes = _wallet.file_writes
	_ok(_drive_until(_in.bind(Meet.Stage.RESULT), 45.0, 1.0), "gas and no shifts reach the end")
	_ok(not m.drag_won and _hud.card == "TADEK WYGRAŁ" and _hud.buttons == 2, "after Tadek: TADEK WYGRAŁ, two buttons")
	_ok(_wallet.zl == money + int(Meet.DRAG_LOSE[0]) and _wallet.respect == respect + int(Meet.DRAG_LOSE[1]) and int(_wallet.keep.get("wnrc_wins", 0)) == tadek_wins, "DRAG_LOSE paid, no new win")
	_ok(_wallet.write_count() == writes + 1, "the drag loss is one save write")
	_ok(_wallet.file_writes == file_writes + 1, "the drag loss writes the save file exactly once")
	for launch in 2:
		bank = RealWallet.new()
		bank.path = _wallet.path
		bank.load_save()
		_ok(bank.zl == money + 50, "closing on a lost drag's card banks the 50 zł halved pot once (launch %d)" % (launch + 1))
		_ok(bank.keep.get(BAWARKA_OPEN, false) and not bank.cars.has(Upgrades.MEET_CAR), "the loss reloads with the Bawarka for sale")
		bank.free()
	_wallet.persistent = false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(_wallet.path))
	_tune("the loss")
	placed0 = _placed
	_hud.press(0)
	_ok(m.stage == Meet.Stage.LINE and _hud.card == "" and _placed == placed0 + 1 and m._tree.visible and _car.nitro_owned \
			and is_equal_approx(_car.top_mult, Meet.DRAG_TOP * float(Meet.GEARS[0])), "REWANŻ: the car back on the line, the tree, the loan, first gear")
	var dir: Vector2 = m.strip["dir"]
	var right: Vector2 = m.strip["right"]
	money = _wallet.zl
	respect = _wallet.respect
	_car.global_position += Vector3(dir.x, 0.0, dir.y) * 2.0
	_frames(0.1)
	_ok(m.stage == Meet.Stage.RESULT and _hud.card == "FALSTART" and m._tree.visible and m._tree.red and _hud.buttons == 2, "a false start: FALSTART, the tree still up")
	_ok(_wallet.zl == money and _wallet.respect == respect, "a false start pays nothing (no respect to farm with REWANŻ)")
	_tune("the false start")
	_hud.press(0)
	await _real(2.1)
	_ok(m.stage == Meet.Stage.LINE and not m._tree.green and m._tree.visible,
			"E21 the false-start timer hid the rematch lights before green")
	_car.global_position += Vector3(dir.x, 0.0, dir.y) * 2.0
	_frames(0.1)
	await _real(2.1)
	_ok(not m._tree.visible, "the tree goes 2 s later")
	_hud.press(0)
	_ok(m.stage == Meet.Stage.LINE, "REWANŻ again")
	_ok(_drive_until(_in.bind(Meet.Stage.DRAG), 5.0, 0.0) and m._bog_t > 0.0 and Meet.launch_grade(m._revs) == "bog", "no gas: a bogged launch")
	_car.global_position += Vector3(right.x, 0.0, right.y) * 12.0
	_driven(0.1, 1.0)
	_ok(m.stage == Meet.Stage.RESULT and _hud.card == "POZA PASEM" and _hud.buttons == 2, "off the strip: POZA PASEM")
	_tune("off the strip")
	var half_pot: int = m.pot
	_hud.press(1)
	_clean("KONIEC")
	_ok(m.ended_result == Activity.Result.SILVER and finished == ["meet"] and _wallet.zl == money + half_pot and m.pot == 0,
			"KONIEC after an off-strip rematch keeps the earlier silver and pays the real loss's halved pot (got %d of %d)" % [_wallet.zl - money, half_pot])
	_ok(_calls._held(), "the rescue calls held before the night stay held")

	# Night 3: the spin, the nitro, the card nobody presses.
	_director.release_calls("bench")
	_car.nitro_owned = true
	_car.nitro_charge = 0.4
	_jump("stage")
	_ok(_in(Meet.Stage.LINE), "(the jump to the stage) on the line")
	_ok(_drive_until(_in.bind(Meet.Stage.DRAG), 5.0, 1.0) and m._spin_t > 0.0 and Meet.launch_grade(m._revs) == "spin", "gas held from the start: wheelspin")
	_driven(DT, 1.0, true)
	_ok(m._gear == 0 and m._spin_t > 0.0 and _car.nitro_charge == 0.0 and not _car.nitro_on,
			"NM17: a first-gear tap wastes the event bottle")
	_driven(Car.NITRO_REFILL + 1.0, 0.0)
	_driven(DT, 1.0, true)
	_ok(_in(Meet.Stage.DRAG) and not _car.nitro_on and _car.nitro_charge == 0.0,
			"NM17: a second tap after the road refill interval still has no strip bottle")
	_car.global_position += Vector3(right.x, 0.0, right.y) * 12.0
	_driven(0.1, 1.0)
	_ok(m.stage == Meet.Stage.RESULT and _hud.card == "POZA PASEM", "off the strip again")
	_ok(_car.nitro_owned and is_equal_approx(_car.nitro_charge, 0.4),
			"E22: the drag leaves owned nitro at the event's charge")
	_car.nitro_owned = false
	_car.nitro_charge = 0.4
	_tune("the nitro run")
	placed0 = _placed
	_hud.abort_pressed.emit()
	_ok(m.stage == Meet.Stage.RESULT, "the ✕ does nothing on the result card")
	_frames(Meet.RESULT_LIFE - 1.0)
	_ok(m.stage == Meet.Stage.RESULT and _hud.card == "POZA PASEM", "the card waits")
	_frames(2.0)
	_clean("the card left")
	_ok(_placed == placed0 and not _calls._held(), "the card nobody presses ends the night and does not rematch")

	# 9. The ✕ in every stage under way.
	_director.release_calls("bench")
	m.start()
	_nights += 1
	_quit("TO_MEET")
	for beat: String in ["meet", "raid", "race", "meet2", "drag", "stage"]:
		_jump(beat)
		if beat == "raid":
			_ok(m._cordon.size() == Meet.CORDON, "the jump to the raid boxes the player in")
		_frames(0.3)
		_quit(beat)
	_jump("stage")
	_ok(_drive_until(_in.bind(Meet.Stage.DRAG), 5.0, 1.0), "(the jump to the stage) green")
	_driven(1.0, 1.0)
	_ok(_car.vel.length() > 1.0 and not is_equal_approx(_car.top_mult, 1.0), "(a run past green) the car runs on the drag tune")
	_ok(_drive_until(func() -> bool: return m._shift_w >= 0.0, 12.0, 1.0) and _hud.pill == "",
			"(touch, a run past green) the shift is due and no ⬆ BIEG on the top button: %s" % _hud.pill)
	_hud.pad_mode = true
	_ok(_drive_until(func() -> bool: return _hud.pill == "drag_shift", 2.0, 1.0), "(the pad) the shift button comes up")
	_quit("DRAG, the shift button up")
	_hud.pad_mode = false
	_jump("drag")
	_ok(m.has_target() and _hud.pill == "", "(touch, the jump to the drag) the arrow to the line, no START DRAG")
	_hud.pad_mode = true
	_ok(_until(func() -> bool: return _hud.pill == "drag", 2.0), "(the pad) START DRAG comes up: %s, stage %d" % [_hud.pill, m.stage])
	_hud.pad_mode = false
	_quit("WATCH, START DRAG up")

	_jump("meet")
	_traffic.blocked = true
	_quit("meet with an occupied release lane")
	_ok(_traffic.releases.is_empty() and m._parked_to_release.size() == Meet.RING_CARS,
			"NM08: visible parked cars wait while the lane is occupied")
	_traffic.blocked = false
	_frames(Meet.TICK * 2.0)
	_check_releases("quit after the lane clears")
	_ok(_traffic.releases.size() == Meet.RING_CARS and m._parked_to_release.is_empty(),
			"NM08: queued cars merge when the lane clears")
	_jump("meet")
	_traffic.seen = false
	var removed := _traffic.count("remove") + _traffic.count("drop_parked")
	var ring: Array = _traffic.cars.filter(func(c): return c.parked and c.persistent)
	_quit("meet offscreen")
	_ok(_traffic.releases.is_empty() and _traffic.count("remove") + _traffic.count("drop_parked") == removed + Meet.RING_CARS
			and m._parked_to_release.is_empty(), "NM08: offscreen pool cars retire without merging")
	_ok(ring.size() == Meet.RING_CARS and ring.all(func(c): return c.pooled),
			"NM08: offscreen ring cars go back to the driver pool, not out of it for good")
	_traffic.seen = true

	# The chapter stays manual after exposure. Check the dice with a fresh eligible invitation.
	_hour = 23.0
	var saved_intro := _wallet.intro
	_ok(QuestBook.StoryArc.presented(saved_intro, "meet"), "the completed fixture runs have exposed Darek's invitation")
	_wallet.intro = {"tajny": 3, "qdone_tesla": 1, "qdone_padel": 1, "qdone_chairs": 1, "qdone_smola": 1,
			QuestBook.StoryArc.PRESENTED_KEY + "meet": 1}
	m.call_in = 0.3
	_frames(0.6)
	_ok(m.idle(), "Darek stays silent after the invitation even when his chapter is next")
	_wallet.intro.erase(QuestBook.StoryArc.PRESENTED_KEY + "meet")
	m.call_in = 0.3
	_frames(0.6)
	_ok(m.phase == Activity.Phase.RING and m.call_in <= 0.0, "Darek's clock rings for the first eligible invitation")
	_hud.press(0)
	_hud.press(0)
	_nights += 1
	_ok(_in(Meet.Stage.TO_MEET), "(JADĘ! again)")
	dice.state = m._rng.state
	_hud.abort_pressed.emit()
	dice.randf_range(Meet.NEXT_CALL.x, Meet.NEXT_CALL.y)
	var again := dice.randf_range(Meet.NEXT_CALL.x, Meet.NEXT_CALL.y)
	_ok(m.idle() and m._rng.state == dice.state and m.call_in == again, "the dice: after a night whose call came by the clock, the next call is drawn twice (%.0f s)" % m.call_in)
	_wallet.intro = saved_intro
	finished.clear()
	for how: String in ["false", "off"]:
		for expired: bool in [false, true]:
			_jump("stage")
			m.pot = 100
			money = _wallet.zl
			var jobs := _wallet.kinds.count("meet_drag")
			if how == "false":
				_car.global_position += Vector3(dir.x, 0.0, dir.y) * 2.0
				_frames(0.1)
			else:
				_drive_until(_in.bind(Meet.Stage.DRAG), 5.0, 0.0)
				_car.global_position += Vector3(right.x, 0.0, right.y) * 12.0
				_driven(0.1, 1.0)
			_ok(m.stage == Meet.Stage.RESULT, "%s: the result card is up" % how)
			if expired:
				_frames(Meet.RESULT_LIFE + 0.1)
			else:
				_hud.press(1)
			_ok(m.idle() and m.ended_result == Activity.Result.NONE and finished.is_empty(),
					"%s after %s leaves Darek's chapter open" % ["expiry" if expired else "KONIEC", how])
			_ok(_wallet.zl == money and _wallet.kinds.count("meet_drag") == jobs and m.pot == 100,
					"%s after %s pays nothing and leaves the pot untouched" % ["expiry" if expired else "KONIEC", how])
	_ok(_hud.broadcast == 0, "no press went unowned in the whole play")
	_check_takeoff()
	_check_airborne()
	_check_lost_replay(false, 100, "win")
	_check_lost_replay(true, 100, "false")
	_check_lost_replay(false, 0, "off")
	_check_lost_replay(true, 100, "abort")
	_check_lost_replay(false, 100, "loss")
	_check_first_false_rematch()
	_check_searchlight()
	await _check_stadium_reserve_lifecycle()
	await _check_touch_shifts()
	await _check_a1()
	await _check_a3()
	_check_b23_neighbours()
	_check_b23_audio()
	_check_close_finishes()
	_check_ring_late_exits()
	_other.free()
	# The mean, not the slowest tick: one tick timed by the wall clock also counts the time a busy
	# runner gave to another process (27,664 us once on main, against a usual mean of 16-18 us).
	var tick_mean := float(_m.stadium_spent_usec) / maxi(1, _m.stadium_ticks)
	_ok(_m.stadium_ticks > 0 and tick_mean < STADIUM_MEAN_CAP_USEC,
			"stadium quarter-second tick sampled and its mean below the headless sanity cap (mean %.1f us, max %d us)"
			% [tick_mean, _m.stadium_max_usec])
	digest.append("stadium tick spent_usec max %d, mean %.2f (%d ticks)" % [_m.stadium_max_usec,
			float(_m.stadium_spent_usec) / maxi(1, _m.stadium_ticks), _m.stadium_ticks])
	digest.append("the play: %d nights, %d checks" % [_nights, _plays])


## A running or queued road bottle is paused while staging and stays separate from the strip input.
func _check_nitro_restore() -> void:
	var car := Car.new()
	car.nitro_owned = true
	car.nitro_charge = 0.8
	car.nitro_fire()
	car._nitro_tick(DT)
	car.nitro_fire()
	var road_charge := car.nitro_charge
	var road_queue := car.nitro_queued
	var road_burn := car._nitro_burn
	car.begin_event_nitro(true, Meet.NITRO_PULL, Meet.NITRO_CAP, Meet.NITRO_S)
	car.nitro_fire()
	car._nitro_tick(DT)
	_ok(car.nitro_wait and not car.nitro_on and car.nitro_charge == 1.0 and is_inf(car.nitro_queued),
			"NM17: a staging tap waits for green")
	car.nitro_wait = false
	car.nitro_started.connect(func() -> void: car.nitro_extend(Meet.STRZAL_S))
	car._nitro_tick(DT)
	_ok(car.nitro_on and car.nitro_charge < 1.0 and car._nitro_burn > 3.0,
			"NM17: the staged tap fires at green and can extend into a STRZAŁ")
	car.nitro_hold = true
	car.end_event_nitro()
	_ok(car.nitro_on and car.nitro_owned and is_equal_approx(car.nitro_charge, road_charge)
			and car._nitro_burn == road_burn and car.nitro_queued == road_queue and car.nitro_bottles == Car.NITRO_BOTTLES
			and car.nitro_accel_scale == Car.NITRO_ACCEL and car.nitro_top_scale == Car.NITRO_TOP and car.nitro_burn_s == Car.NITRO_BURN,
			"NM17: road charge, burn, pending tap and kit return")
	car.nitro_queued = 0.0
	car._nitro_tick(DT)
	_ok(car.nitro_queued == 0.0, "NM17: holding a strip tap through the exit creates no road tap")
	car.free()


## Cross on either side of the rival, including ties that span two sampled frames.
func _check_close_finishes() -> void:
	var meet := _m
	var cases: Array[Vector2] = [Vector2(0.009, 0.009), Vector2(0.009, 0.006), Vector2(0.006, 0.009),
		Vector2(0.009, 0.003), Vector2(0.003, 0.009), Vector2(0.018, 0.015), Vector2(0.015, 0.018)]
	for offsets: Vector2 in cases:
		_jump("stage")
		_drive_until(_in.bind(Meet.Stage.DRAG), 5.0, 0.0)
		var clock := 10.0
		var speed := 30.0
		var player_at := clock + offsets.x
		var rival_at := clock + offsets.y
		meet._drag_t = clock
		meet._player_s = Meet.QUARTER - offsets.x * speed
		meet._rival_profile.resize(302)
		for i in meet._rival_profile.size():
			meet._rival_profile[i] = Meet.QUARTER + (i / 30.0 - rival_at) * speed
		meet._rival_s = Meet.profile_at(meet._rival_profile, clock)
		meet.wallet = null
		for i in range(1, 3):
			_car.global_position = meet.strip_at(Meet.QUARTER + (clock + i * DT - player_at) * speed)
			meet._drag_frame(DT)
			if meet.stage == Meet.Stage.RESULT:
				break
		var close := absf(offsets.x - offsets.y) < Meet.FINISH_TIE_S
		var won := offsets.x < offsets.y or close
		var label := "NM16: player %+.0f ms from Tadek" % ((offsets.x - offsets.y) * 1000.0)
		_ok(meet.stage == Meet.Stage.RESULT and meet.drag_won == won and ("Close finish!" in _hud.body_en) == close,
				label + " gets the right result and card")
		_ok(absf(meet.drag_time - player_at) < 0.0001 and (meet._rival_done < 0.0 or absf(meet._rival_done - rival_at) < 0.0001),
				label + " interpolates the crossing times")
		_ok("launch bogged down" in _hud.body_en, label + " shows the launch grade")
		_hud.press(0 if won else 1)
		meet.wallet = _wallet


func _check_takeoff() -> void:
	var m := _m
	var game: Node = load("res://scripts/main.gd").new()
	game.car = _car
	game.hud = _hud
	game.map = m.map
	game.activities = _director
	var heli := Heli.new()
	game.heli = heli
	var flight_map: PlayMap = m.map
	heli.ground_height = flight_map.ground_height
	heli.top_height = flight_map.top_height
	m.get_parent().add_child(heli)
	heli.landed.connect(game._on_heli_landed)
	m.vehicle = func() -> Array: return [game._vehicle_position(), _car.vel.length() * 3.6, game.flying]
	var finish: Vector3 = m.meets[1]["finish"]["at"]
	var finish_xz := Vector2(finish.x, finish.z)
	var raids_before := _police.raids.size()
	var respect_before := _wallet.respect
	_jump("meet")
	var start := Vector2(_car.global_position.x, _car.global_position.z)
	heli.bounds = Rect2(start, Vector2.ZERO).expand(finish_xz).grow(100.0)
	heli.auto_to = finish_xz
	game._toggle_vehicle()
	_ok(not game.flying, "S2-4: the vehicle action refuses takeoff as soon as the meet is armed")
	if game.flying:
		_police.flying = true
		for i in roundi(2.0 / DT):
			heli._step(DT)
			_frames(DT)
	_ok(_until(_in.bind(Meet.Stage.RAID), 45.0) and _police.raids.size() == raids_before + 1 and not m.raid_clean,
			"S2-4: trying to leave by helicopter before the sirens cannot skip the raid or earn CLEAN")
	if not game.flying:
		game._toggle_vehicle()
		_ok(not game.flying, "S2-4: the vehicle action refuses takeoff during the raid")
	_ok(_until(_in.bind(Meet.Stage.RACE), 30.0), "S2-4 setup: the road race starts after the raid")
	if not game.flying:
		game._toggle_vehicle()
		_ok(not game.flying, "S2-4: the vehicle action refuses takeoff during the road race")
	var pot_before := m.pot
	if not game.flying:
		_hud.abort_pressed.emit()
		game._toggle_vehicle()  # Free driving still allows the same flight after giving up the race.
	_ok(game.flying, "S2-4 setup: the helicopter can take off in free play")
	if game.flying:
		for i in roundi(120.0 / DT):
			heli._step(DT)
			_frames(DT)
			if Vector2(heli.global_position.x, heli.global_position.z).distance_to(finish_xz) < Meet.ARRIVE_R * 0.5:
				break
		_ok(heli.height_above > 20.0 and Vector2(heli.global_position.x, heli.global_position.z).distance_to(finish_xz) < Meet.ARRIVE_R,
				"S2-4 setup: the helicopter flies above the finish")
		game._toggle_vehicle()
		_ok(heli.landing, "S2-4: the vehicle action still lets an airborne pilot land")
		for i in roundi(10.0 / DT):
			if not game.flying:
				break
			heli._step(DT)
			_frames(DT)
	var landed_at := Vector2(_car.global_position.x, _car.global_position.z)
	_ok(not game.flying and landed_at.distance_to(finish_xz) < Meet.ARRIVE_R and not _in(Meet.Stage.MEET2)
			and _wallet.respect == respect_before and m.pot == pot_before,
			"S2-4: taking off, flying to the finish and landing inside it earns no race result or pay")
	if m.under_way():
		_hud.abort_pressed.emit()
	m.vehicle = _vehicle
	_police.flying = false
	heli.free()
	game.free()


func _check_airborne() -> void:
	var m := _m
	_jump("race")
	_ok(m.race_most_usec == 0, "a new race starts with a fresh timing peak")
	_ok(not m.grounded().is_empty(), "S2-4: the road race keeps a driver in the car")
	var pot_before := m.pot
	var respect_before := _wallet.respect
	_airborne = true
	_park_at(m.target_position() + Vector3.UP * 40.0)
	_frames(Meet.TICK * 2.0)
	_ok(_in(Meet.Stage.RACE) and _wallet.respect == respect_before and m.pot == pot_before and m.grounded().is_empty(),
			"S2-4: hovering over the finish gives no result or pay and the player can land")
	_hud.abort_pressed.emit()
	_airborne = false
	_jump("meet2")
	_ok(_until(_in.bind(Meet.Stage.TO_DRAG), 45.0), "S2-5 setup: the raid opens the route to the strip")
	_airborne = true
	_park_at(m.target_position() + Vector3.UP * 40.0)
	_frames(3.0)
	_ok(_in(Meet.Stage.TO_DRAG), "S2-5: a helicopter above the drag does not start the strip approach")
	_hud.abort_pressed.emit()
	for manual: bool in [false, true]:
		_airborne = false
		_jump("drag")
		_airborne = true
		_park_at(m.strip_at(0.0) + Vector3.UP * 40.0)
		var placed_before := _placed
		if manual:
			_hud.pad_mode = true
			_hud.context_pressed.emit("drag")
			_hud.pad_mode = false
		else:
			_frames(3.0)
		_ok(_in(Meet.Stage.WATCH) and _placed == placed_before,
				"S2-5: %s requires landing" % ("START DRAG" if manual else "arrival at the line"))
		_hud.abort_pressed.emit()
	_airborne = false


## OP21-A1 (audit, 21 Dec): every exit of the racers still on their way to the stadium ring. A quit
## mid-way empties the list and gives them back to traffic; reopening the paid race puts the whole
## cast in the ring with the drift on (`_show_second_meet` without `after_race`).
func _check_ring_late_exits() -> void:
	var m := _m
	var seen_was: bool = _traffic.seen
	_traffic.seen = true
	_jump("race")
	_until(func() -> bool: return m._racers.any(func(r: Dictionary) -> bool: return r["d"] != null and r["d"].active and not r["d"].parked), 12.0)
	m._race_done(2)
	var late: Array = []
	for l: Dictionary in m._ring_late:
		late.append((l["r"] as Dictionary)["d"])
	_ok(late.size() > 0 and not m._drifting, "OP21-A1 exits: racers in view at the finish wait for their ring slots, the drift with them")
	_hud.abort_pressed.emit()
	_ok(m._ring_late.is_empty() and not m._stadium_cast and late.all(func(d: Variant) -> bool: return d == null or not d.active or not d.persistent),
			"OP21-A1 exits: a quit mid-way empties the list and gives the waiting racers back to traffic")
	var bank := _rematch_bank(false)
	_jump("race")
	_until(func() -> bool: return m._racers.any(func(r: Dictionary) -> bool: return r["d"] != null and r["d"].active and not r["d"].parked), 12.0)
	m._race_done(2)
	_ok(not m._ring_late.is_empty(), "OP21-A1 exits: the restore case starts with racers on their way")
	var reboot := _reload_rematch(bank)
	_until(func() -> bool: return m.busy(), Activity.RESUME_SETTLE + 2.0)
	_ok(m.meet_i == 1 and m._stadium_cast and m._ring_late.is_empty() and m._drifting,
			"OP21-A1 exits: reopening the paid race puts the whole cast in the ring with the drift on")
	_traffic.seen = seen_was
	if m.busy():
		_hud.abort_pressed.emit()
	_director.wallet = _wallet
	m.wallet = _wallet
	DirAccess.remove_absolute(ProjectSettings.globalize_path(bank.path))
	reboot.free()
	bank.free()


## A night race lost off the podium eases the next one, as on the street ladder; a win puts it back.
func _race_ease_follows(bank: Node) -> void:
	var m := _m
	var eases := []
	for p in [5, 4, 2, 1, 5]:
		_jump("race")
		eases.append(m._race.racers[0].ease)
		m._race_done(p)
		m._race_done(p)  # the finish counts once
		_hud.abort_pressed.emit()
	var base := Meet.Ladder.race_ease(Meet.Ladder.level_of(m.settings), 0)
	var want := [0, 1, 2, 2, 0].map(func(n: int) -> float: return base + Meet.Ladder.ease_of(n))
	for i in want.size():
		_ok(is_equal_approx(eases[i], want[i]), "night race %d: the pack's ease is %.2f, want %.2f" % [i, eases[i], want[i]])
	_ok(bank.meet_races_lost() == 1, "the streak starts again after a win (%d)" % bank.meet_races_lost())


## Reopening before and after the stadium fine keeps the current route, stake and one race payment.
func _check_race_restart() -> void:
	var m := _m
	var bank := _rematch_bank(false)
	_jump("race")
	m.pot = 80
	var writes := bank.write_count()
	m._race_done(2)
	var before_restore := _stadium_ring()
	var stake := m.pot
	var respect := bank.respect
	var races := int(bank.jobs.get("meet_race", 0))
	_ok(bank.write_count() == writes + 1, "NM06: the race payment and its checkpoint use one write")
	bank.keep["wnrc_wins"] = 3
	bank.save()
	var reboot := _reload_rematch(bank)
	_check_stadium_recovered(before_restore, "before reopening after the race")
	_ok(bank.meet_races_lost() == 0, "a podium leaves the night races lost in a row alone")
	_until(func() -> bool: return m.busy(), Activity.RESUME_SETTLE + 2.0)
	_ok(m.meet_i == 1 and m.pot == stake
			and reboot.respect == respect and int(reboot.jobs.get("meet_race", 0)) == races,
			"NM06: reopening after the race restores the next meet and the paid race's stake")
	_ok(m.target_position() == m.meets[1]["gap"] and m.drag_night() == 1,
			"NM02/NM06: the restored route targets the second gap and keeps the accepted tier")
	if m.meet_i == 0 and m.busy():
		m.jump("meet2")
	elif m.meet_i == 1:
		_park_at(m.meets[1]["gap"])
		_ok(_until(_in.bind(Meet.Stage.MEET2), 3.0) and m.pot == stake,
				"NM06: reaching the resumed meet keeps the saved stake")
	_ok(reboot.respect == respect and int(reboot.jobs.get("meet_race", 0)) == races,
			"NM06: reopening and continuing cannot collect a second race payment")
	_ok(_until(_in.bind(Meet.Stage.RAID2), 20.0), "stadium restart setup: the second raid begins")
	var restored_ring := _stadium_ring()
	var restored_patrol: Driver = m._stadium_patrol
	_ok(restored_ring.size() == Meet.RING_CARS and m._bawarka.visible and m._porsze.visible,
			"NM08: the restored stadium has a full cast")
	_park_at(m.meets[1]["at"])
	_ok(_until(func() -> bool: return m.search_found, Meet.SEARCH_T + 2.0) and m.pot == maxi(stake / 2, 1),
			"stadium restart setup: the searchlight finds the car and fines the stake")
	var fined_stake := m.pot
	var after_fine := _reload_rematch(reboot)
	_check_stadium_recovered(restored_ring, "before reopening after the verdict")
	_ok(restored_patrol != null and restored_patrol.pooled and not restored_patrol.active,
			"NM04: restoring a verdict releases the old scene patrol")
	_until(func() -> bool: return m.busy(), Activity.RESUME_SETTLE + 2.0)
	_ok(_in(Meet.Stage.TO_DRAG) and m.target_position() == m.strip_at(0.0),
			"stadium restart: the searchlight verdict resumes at the drag approach")
	_ok(m.pot == fined_stake, "stadium restart: the fined stake stays at %d, got %d" % [fined_stake, m.pot])
	_ok(not m._pool.visible and _hud.search_prompt.is_empty() and m._search_t < 0.0,
			"NM04: a saved verdict does not start a second search or show its instruction")
	_ok(after_fine.respect == respect and int(after_fine.jobs.get("meet_race", 0)) == races,
			"stadium restart: the searchlight verdict keeps the single race payment")
	_hud.abort_pressed.emit()
	var fresh := _reload_rematch(bank)
	_jump("race")
	m._race_done(2)
	_ok(fresh.respect == respect + int(Meet.place_pay(2)[1]),
			"NM06: after an explicit quit, a new night can pay its race")
	_hud.abort_pressed.emit()
	_race_ease_follows(fresh)
	_director.wallet = _wallet
	m.wallet = _wallet
	fresh.free()
	after_fine.free()
	reboot.free()
	bank.free()


## Drive the activity tick with both crossing endpoints outside the searchlight.
func _check_searchlight() -> void:
	var m := _m
	var centre: Vector3 = m.meets[1]["at"]
	var calm_was := Access.calm
	for scenario: String in ["escape", "crossing", "moving beam", "abort"]:
		_jump("meet2")
		var ring := _stadium_ring()
		var raids := _police.raid_attempts
		var sent := _police.raids.size()
		var withdrawals := _hud.withdrawn.count(Meet.SEARCH_OBJECTIVE)
		Access.calm = scenario == "moving beam"
		_police.patrols_available = not Access.calm
		m._step_t = 0.0
		_park_at(centre)
		m._raid()
		var patrol: Driver = m._stadium_patrol
		_ok(patrol != null and patrol.parked and patrol.lights, "NM04: the lit stadium patrol is present for " + scenario)
		m.pot = 160
		var towards := (m._exit_a - centre).slide(Vector3.UP).normalized()
		var sideways := towards.cross(Vector3.UP) * (Meet.SEARCH_R + 2.0)
		match scenario:
			"abort":
				_hud.abort_pressed.emit()
			"escape":
				_park_at(centre - towards * (Meet.SEARCH_LEAVE + 1.0))
				m._process(Meet.TICK)
				_ok(m.search_clear and not m.search_found, "NM04: clear immediately on the safe side of the plaza")
			"crossing":
				_park_at(m._exit_a + sideways)
				m._process(Meet.TICK)
				_ok(m._pool.visible, "NM04: the car beside exit A is outside the pool")
				_park_at(m._exit_a - sideways)
				m._process(Meet.TICK)
				_ok(m.search_found and not m.search_clear and _police.raids.size() == sent + 1,
						"NM04: crossing the stationary pool between ticks dispatches once")
			"moving beam":
				var t := Meet.SEARCH_LIT + 2.0 * Meet.TICK
				var beam_start := m.search_pos(t)
				var advance := (m.search_pos(t + Meet.TICK) - beam_start).slide(Vector3.UP)
				var axis := advance.normalized()
				var cross_at := beam_start + axis * (Meet.SEARCH_R + advance.length() * 0.25)
				sideways = axis.cross(Vector3.UP) * (Meet.SEARCH_R + 2.0)
				_park_at(cross_at + sideways)
				for i in roundi(t / Meet.TICK):
					m._process(Meet.TICK)
				# The dummy renderer cannot read back MultiMesh colours. Check the draw input at both phases.
				var calm_colour := Meet._search_colour(0.0, Access.calm)
				_ok(m._pool.visible and is_equal_approx(calm_colour.a, 0.55)
						and Meet._search_colour(0.125, Access.calm).is_equal_approx(calm_colour)
						and not Meet._search_colour(0.0, false).is_equal_approx(Meet._search_colour(0.125, false)),
						"NM04: Calm keeps a visible steady pool throughout the sweep")
				_park_at(cross_at - sideways)
				m._process(Meet.TICK)
				_ok(m.search_found and not m.search_clear and _police.raids.size() == sent,
						"NM04: the moving pool catches a crossing that misses the old pool, even with zero patrols")
		_frames(Meet.SEARCH_T + Meet.TICK)
		var fined := scenario in ["crossing", "moving beam"]
		_ok(_police.raid_attempts - raids == int(fined) and m.pot == (80 if fined else 160)
				and not m._pool.visible and _hud.search_prompt.is_empty()
				and _hud.withdrawn.count(Meet.SEARCH_OBJECTIVE) == withdrawals + 1,
				"NM04: %s ends once and charges at most one fine" % scenario)
		if scenario != "abort":
			_hud.abort_pressed.emit()
		else:
			_ok(not m.search_found and not m.search_clear, "NM04: abort has no search verdict")
		_check_stadium_recovered(ring, "after " + scenario)
		_ok(patrol != null and patrol.pooled and not patrol.active, "NM04: the scene patrol returns to its pool after " + scenario)
	Access.calm = calm_was
	_police.patrols_available = true


## Drive quit and checkpoint restore through the activity with the real police and traffic pools.
func _check_stadium_reserve_lifecycle() -> void:
	var m := _m
	var rig := Node3D.new()
	m.get_parent().add_child(rig)
	var road := Traffic.new()
	var police := Police.new()
	var police_hud := preload("res://scripts/hud.gd").new()
	for node: Node in [road, police, police_hud]:
		rig.add_child(node)
		node.set_process(false)
	await road.setup(m.graph, m.map, null, {})
	police.setup({"graph": m.graph, "map": m.map, "traffic": road,
			"car": _car, "hud": police_hud, "wallet": _wallet}, {}, rig)
	m.police = police

	var bank := _rematch_bank(false)
	_jump("meet2")
	_ok(_until(_in.bind(Meet.Stage.RAID2), 8.0), "NM04 audit: the first night reaches NALOT")
	var reserve: Traffic.Driver = m._stadium_patrol
	_ok(reserve != null and reserve.active and police._unit_of.get(reserve) == police._scene_reserve
			and police._scene_reserve in police._units, "NM04 audit: the first raid binds the reserve")
	_hud.abort_pressed.emit()
	_check_stadium_reserve_idle(police, road, reserve, "after quit")

	var reboot := _reload_rematch(bank)
	_frames(Activity.RESUME_SETTLE + 1.0)
	_ok(m.idle(), "NM04 audit: reopening after explicit quit leaves the night closed")
	_check_stadium_reserve_idle(police, road, reserve, "after reopening the quit night")

	_jump("meet2")
	_ok(_until(_in.bind(Meet.Stage.RAID2), 8.0), "NM04 audit: the second night reaches NALOT")
	_ok(reserve != null and m._stadium_patrol == reserve and reserve.active
			and police._unit_of.get(reserve) == police._scene_reserve and police._units.count(police._scene_reserve) == 1,
			"NM04 audit: the second raid binds the same reserve exactly once")
	var centre: Vector3 = m.meets[1]["at"]
	var safe_side := (centre - m._exit_a).slide(Vector3.UP).normalized()
	_park_at(centre + safe_side * (Meet.SEARCH_LEAVE + 1.0))
	_ok(_until(func() -> bool: return m.search_clear, Meet.TICK * 2.0),
			"NM04 audit: clearing the search saves the second night's verdict")
	var restored := _reload_rematch(reboot)
	_ok(_until(_in.bind(Meet.Stage.TO_DRAG), Activity.RESUME_SETTLE + 2.0),
			"NM04 audit: the saved verdict restores to the drag approach")
	_check_stadium_reserve_idle(police, road, reserve, "after restoring the second night's verdict")
	_hud.abort_pressed.emit()
	_director.wallet = _wallet
	m.wallet = _wallet
	m.police = _police
	restored.free()
	reboot.free()
	bank.free()
	rig.free()


## The shared dispatch pool stays full and the unbound reserve belongs to neither police list.
func _check_stadium_reserve_idle(police: Police, road: Traffic, reserve: Traffic.Driver, when: String) -> void:
	var unit := police._scene_reserve
	_ok(_m._stadium_patrol == null and reserve != null and not reserve.active and reserve.slot == -1
			and reserve not in road.drivers() and unit.driver == null and unit not in police._units
			and unit not in police._free and police._unit_of.is_empty() and police._units.size() == Police.POOL
			and police._free.size() == Police.POOL and road._free_slots[Traffic.Kind.POLICE].size() == Police.POOL,
			"NM04 audit: no reserve or shared pool leak " + when)


## Use the real viewport input path with a gas finger owned by the real Classic HUD.
func _check_touch_shifts() -> void:
	var m := _m
	var view := SubViewport.new()
	view.size = Vector2i(640, 360)
	view.disable_3d = true
	root.add_child(view)
	var touch_hud := preload("res://scripts/hud.gd").new()
	view.add_child(touch_hud)
	touch_hud.set_scheme(touch_hud.CLASSIC)
	touch_hud.set_nitro(true, 1.0)
	var language := Meet.Lang.code
	for left_handed: bool in [false, true]:
		Meet.Lang.set_code("en" if left_handed else "pl")
		_jump("stage")
		touch_hud.set_left_handed(left_handed)
		touch_hud._layout()
		m._tacho.reparent(touch_hud, false)
		await process_frame
		var dial := m._tacho.centre()
		var gas := touch_hud._gas_centre()
		var gas_rect := touch_hud.spotlight_target_rect("gas")
		_ok(gas_rect.has_point(gas) and not gas_rect.intersects(m._tacho._touch_hint.get_global_rect()),
				"NM05: the instruction leaves GAZ clear in each handed layout")
		_touch(view, 0, gas, true)
		_touch(view, 1, dial, true)
		_touch(view, 1, dial, false)
		_ok(m._gear == 0 and not m._tacho._touch_hint.visible and touch_hud.gas,
				"NM05: a second finger on the dial cannot shift in staging")
		_ok(_drive_until(_in.bind(Meet.Stage.DRAG), 5.0, float(touch_hud.gas)), "NM05: touch launches the drag")
		_driven(DT, float(touch_hud.gas))
		var hint := m._tacho._touch_hint
		var words := Meet.DialogueTable.words("night_meet", "drag_touch_shift")
		var far := Vector2(dial.x, view.size.y * 0.42)
		_touch(view, 0, gas, false)
		_touch(view, 0, gas, true)
		_ok(m._gear == 0 and touch_hud.gas, "NM05: GAZ holds throttle without shifting in a live drag")
		var brake := touch_hud._brake_centre()
		_touch(view, 1, brake, true)
		_ok(m._gear == 0 and touch_hud.brake and touch_hud.gas, "NM05: HAMULEC brakes without shifting while GAZ is held")
		_touch(view, 1, brake, false)
		var nitro := touch_hud._nitro_centre()
		_touch(view, 1, nitro, true)
		_ok(m._gear == 0 and touch_hud.nitro_held, "NM05: the nitro button keeps its own touch")
		_touch(view, 1, nitro, false)
		# OP21-A2: the default sliding strip is the steering thumb's; putting it down never shifts.
		var strip := touch_hud._strip_hint_centre()
		_touch(view, 2, strip, true)
		_ok(m._gear == 0 and touch_hud.stick_active(), "OP21-A2: the steering strip keeps its own touch in a live drag")
		_touch(view, 2, strip, false)
		_ok(m._gear == 0 and m._tacho.k < Meet.SHIFT_SHOW
				and hint.visible and words[0] != words[1]
				and hint.text == Meet.Lang.pick(words[0], words[1]) and touch_hud.gas,
				"NM05: the screen-tap instruction is visible below yellow")
		_ok(far.distance_to(dial) > m._tacho.radius() * 1.2, "NM05: the touch fixture reaches beyond the dial")
		for gear in range(1, Meet.GEARS.size()):
			_ok(hint.visible, "NM05: the touch instruction stays up through gear %d" % gear)
			var shift_at := far if gear % 2 == 1 else dial
			_touch(view, 1, shift_at, true)
			_ok(m._gear == gear and touch_hud.gas and _hud.banner != "",
					"NM05: one press on free screen space shifts once with GAZ held and shows its grade")
			_touch(view, 1, shift_at, false)
			_ok(m._gear == gear and touch_hud.gas, "NM05: release changes neither gear nor gas")
		_touch(view, 1, dial, true)
		_touch(view, 1, dial, false)
		_ok(m._gear == 4 and not hint.visible and touch_hud.gas, "NM05: fifth has no further shift or instruction")
		_touch(view, 0, gas, false)
		_ok(not touch_hud.gas, "NM05: releasing the gas finger ends the hold")
		m._tacho.reparent(_hud, false)
		_hud.abort_pressed.emit()
	Meet.Lang.set_code(language)
	view.free()


func _touch(view: Viewport, index: int, at: Vector2, pressed: bool) -> void:
	var tap := InputEventScreenTouch.new()
	tap.index = index
	tap.position = at
	tap.pressed = pressed
	view.push_input(tap, true)


## The live night guards cover acceptance, fines, and presentation crossing beat boundaries.
func _check_a1() -> void:
	var m := _m
	_wallet.keep.erase("wnrc_member")
	_wallet.keep["wnrc_wins"] = 0
	for i in 4:
		_accept()
		_hud.abort_pressed.emit()
	_accept()
	var rookie_top := Meet.Ladder.class_top(Meet.Ladder.club_class(1), 0)
	_ok(is_equal_approx(m._pack_top(), rookie_top), "NM02: accepting and quitting cannot promote the pack")
	_wallet.keep["wnrc_wins"] = 3
	m.jump("stage")
	_ok(m._night == 1, "NM02: Tadek uses the tier frozen when the night was accepted")
	_hud.abort_pressed.emit()
	_accept()
	var veteran_top := Meet.Ladder.class_top(Meet.Ladder.club_class(4), 0)
	_ok(is_equal_approx(m._pack_top(), veteran_top), "NM02: saved wins promote the pack on the next acceptance")
	_hud.abort_pressed.emit()
	_check_race_restart()

	_wallet.add_caution(20261219)
	_accept()
	m.pot = 160
	_wallet.add_caution(20261220)
	m._mandat_poll()
	_ok(m.pot == 80, "NM11: the first caution on a new date halves the pot")
	m._mandat_poll()
	_ok(m.pot == 80, "NM11: reading that caution again leaves the pot alone")
	_hud.abort_pressed.emit()

	_jump("meet2")
	_park_at(m.meets[1]["gap"])
	_until(_in.bind(Meet.Stage.RAID2), 20.0)
	m.pot = 160
	_police.chase = true
	m._search_found()
	_wallet.add_caution(20261220)
	_police.chase = false
	_police.chase_ended.emit("pullover")
	m._mandat_poll()
	_ok(m.pot == 80, "NM12: raid detection and its pursuit caution share one fine")
	_wallet.add_caution(20261220)
	m._mandat_poll()
	_ok(m.pot == 40, "NM12: a later unrelated caution still fines the pot")
	_hud.abort_pressed.emit()

	_jump("meet")
	var chase_siren := Vector3(30.0, 0.0, 30.0)
	_police.sfx.police_siren(chase_siren)
	m._tell()
	_ok(_police.sfx.warning != Vector3.INF, "NM13: the warning starts a siren")
	_hud.abort_pressed.emit()
	_ok(_police.sfx.warning == Vector3.INF and _police.sfx.siren == chase_siren,
			"NM13: quitting during the warning stops its siren and preserves chase audio")
	_police.sfx.police_siren(Vector3.INF)

	_bubbles.said.clear()
	_jump("raid")
	_hud.abort_pressed.emit()
	_accept()
	_hud.show_banner("new banner", Color.WHITE)
	await _real(1.7)
	_ok(not _said(Meet.RAID_LINES[1][1]), "NM14: an ended raid cannot speak in a newer run")
	_ok(_hud.banner == "new banner", "NM14: an ended raid cannot hide a newer banner")
	_hud.hide_banner()
	_hud.abort_pressed.emit()

	_jump("raid")
	await _real(0.9)
	_hud.show_banner("new banner in the same run", Color.WHITE)
	await _real(0.8)
	_ok(_hud.banner == "new banner in the same run",
			"NM14: a raid timer leaves a replacement HUD banner up within the same run")
	_hud.abort_pressed.emit()
	_hud.hide_banner()

	_jump("stage")
	_drive_until(_in.bind(Meet.Stage.DRAG), 5.0, 0.0)
	m._shift("early")
	await _real(0.4)
	m._shift("good")
	var grade := _hud.banner
	await _real(0.4)
	_ok(not grade.is_empty() and _hud.banner == grade, "NM14: an earlier shift cannot hide a newer grade")
	await _real(0.4)
	_ok(_hud.banner.is_empty(), "NM14: the latest grade still expires")
	_hud.abort_pressed.emit()


## Escape credit and optional exhibition on the live beat transitions.
func _check_a3() -> void:
	var m := _m
	for beat: String in ["meet", "meet2"]:
		var raid := Meet.Stage.RAID if beat == "meet" else Meet.Stage.RAID2
		for early: bool in [true, false]:
			_jump(beat)
			var gap: Vector3 = m.meets[m.meet_i]["gap"]
			var outside := gap + Vector3(Meet.CLEAN_M + 1.0, 0.0, 0.0)
			var stake := m.pot
			if early:
				_ok(m._tell_t < 0.0, "NM03: the warning has not started on arrival")
				_park_at(outside)
				_frames(DT)
				_ok(m._tell_t >= 0.0, "NM03: leaving before the cue starts the warning immediately")
			else:
				_ok(_until(func() -> bool: return m._tell_t >= 0.0, 2.0), "NM03: wait in the gap for the cue")
				_park_at(outside)
			_ok(_until(_in.bind(raid), 3.0), "NM03: the warning runs into " + beat + "'s raid")
			_ok(m.raid_clean == (not early) and m.pot == stake + (0 if early else Meet.POT_CLEAN),
					"NM03: an outward crossing pays only after the cue at " + beat)
			_quit(beat + " crossing")

	_wallet.keep.erase("wnrc_member")
	_wallet.keep["wnrc_wins"] = 0
	_jump("drag")
	var separated := true
	_hud.pad_mode = true
	_ok(_until(func() -> bool: return _hud.pill == "drag", 0.3), "the pad can stage during the countdown")
	_hud.pad_mode = false
	for i in 180:
		var cars := _visible_show_cars()
		separated = separated and cars.size() == 2 and cars[0].position.distance_to(cars[1].position) >= float(m.strip["lane_gap"]) - 0.01
		_frames(DT)
	_ok(separated, "NM10: one pair in separate lanes throughout the countdown and launch")
	_ok(_hud.pill == "" and m.has_target(), "NM09: the touch staging marker is active with an empty top row")
	_park_at(m.strip_at(-7.0))
	var dir: Vector2 = m.strip["dir"]
	_car.vel = Vector3(dir.x, 0.0, dir.y) * 4.0
	for i in 45:
		if _in(Meet.Stage.LINE):
			break
		_car.global_position += _car.vel * DT
		_frames(DT)
	_ok(_in(Meet.Stage.LINE) and _visible_show_cars().is_empty(),
			"NM09: crossing the marker slowly on touch stages during the exhibition")
	_quit("touch staging")

	_jump("drag")
	_bubbles.forgotten.clear()
	_quit("first-night exhibition")
	var lines_after_quit := _bubbles.said.size()
	await _real(5.2)
	_ok(_bubbles.said.size() == lines_after_quit and "Start" in _bubbles.forgotten and Meet.BOSS in _bubbles.forgotten,
			"NM09: quitting clears the exhibition's bubbles and prevents delayed lines")

	_accept()
	_park_at((m.meets[0]["gap"] as Vector3) + Vector3(50.0, 0.0, 0.0))
	_frames(0.3)
	_bubbles.forgotten.clear()
	_quit("rolling welcome")
	lines_after_quit = _bubbles.said.size()
	_frames(Meet.MEET_LINE_S + Meet.TICK * 2.0)
	_ok(_bubbles.said.size() == lines_after_quit and Meet.FRIEND in _bubbles.forgotten and Meet.DRIFTER in _bubbles.forgotten,
			"quitting on the drive clears the welcome and prevents the second line")

	for wins in range(1, 4):
		_wallet.keep["wnrc_wins"] = wins
		_jump("meet2")
		_ok(_until(_in.bind(Meet.Stage.TO_DRAG), 10.0), "night %d reaches the strip approach" % (wins + 1))
		_park_at(m.strip_at(-30.0))
		var lines_before := _bubbles.said.size()
		_ok(_until(_in.bind(Meet.Stage.WATCH), 0.3) and m._night == wins + 1,
				"night %d can stage as soon as it approaches" % (wins + 1))
		_frames(5.2)
		_ok(m._show_profile.is_empty() and _visible_show_cars().is_empty() and _bubbles.said.size() == lines_before,
				"night %d has no exhibition or exhibition lines" % (wins + 1))
		_quit("later-night strip approach")


## The locked race row's explanation follows the story order in both locales.
func _check_locked_chapter() -> void:
	var tabs := QuestBook.tabs({"stories": [{"id": "bokiem", "pl": "Bokiem", "en": "Sideways", "locked": true}]})
	var chapter := str(QuestBook.StoryArc.number("meet"))
	var about: Array = []
	for tab: Dictionary in tabs:
		for item: Dictionary in tab["items"]:
			if item["id"] == "race_bokiem":
				about = item["about"]
	_ok(about.size() == 2 and str(about[0]).contains("rozdział " + chapter)
			and str(about[1]).contains("chapter " + chapter),
			"NM20: Bokiem's locked row names the meet's chapter in both languages")


## Back the rematch fixture with a real save and the story director's normal run marks.
func _rematch_bank(already_done: bool) -> RealWallet:
	var bank := RealWallet.new()
	bank.path = "user://check_street_meet_rematch_%d.cfg" % OS.get_process_id()
	if already_done:
		QuestBook.mark_done(bank.intro, "meet")
	_director.wallet = bank
	_m.wallet = bank
	_m.story_closed = func(chapter: String) -> bool: return _director.wallet != null and QuestBook.is_done(_director.wallet.intro, chapter)
	_m.story_finished = func(chapter: String) -> void:
		if _director.wallet != null and QuestBook.mark_result(_director.wallet.intro, chapter, false):
			_director.wallet.save()
	return bank


## Simulate a fresh launch from elsewhere in the city, leaving the accepted rematch on disk.
func _reload_rematch(bank: RealWallet) -> RealWallet:
	var reboot := RealWallet.new()
	reboot.path = bank.path
	reboot.load_save()
	_director.wallet = null
	_m.wallet = null
	if _m.stage == Meet.Stage.RESULT:
		_hud.press(0 if _m.drag_won else 1)
	elif _m.busy():
		_hud.abort_pressed.emit()
	_director.wallet = reboot
	_m.wallet = reboot
	_m.resume_rings["meet"] = _m.ring
	_m._resume_seen = false
	_m.resume_due = false
	_m._resume_free = 0.0
	_m._session = 0.0
	_park_at(_m.strip_at(0.0) + Vector3(130.0, 0.0, 130.0))
	return reboot


## Reload an accepted rematch, then reopen after its win, void result or abort.
func _check_lost_replay(already_done: bool, pot_before: int, rematch_end: String) -> void:
	var m := _m
	var id := "meet"
	var stake := pot_before / 2
	var bank := _rematch_bank(already_done)
	_jump("stage")
	_ok(QuestBook.cut_short(bank.intro, id), "a drag in progress can resume (previously done: %s)" % already_done)
	m.pot = pot_before
	m._drag_end(false, "line")
	var saved := ConfigFile.new()
	_ok(m.stage == Meet.Stage.RESULT and saved.load(bank.path) == OK
			and saved.has_section_key("intro", QuestBook.DONE_KEY + id)
			and not saved.has_section_key("intro", QuestBook.GOLD_KEY + id)
			and not saved.has_section_key("intro", QuestBook.RUN_KEY + id)
			and int(saved.get_value("keep", RealWallet.MEET_POT_KEY, 0)) == stake,
			"a valid loss banks silver and its owed pot and clears the run mark (previously done: %s)" % already_done)
	var writes := bank.write_count()
	_airborne = true
	_hud.press(0)
	_ok(m.stage == Meet.Stage.RESULT and _hud.card == "TADEK WYGRAŁ"
			and int(bank.keep.get(RealWallet.MEET_POT_KEY, 0)) == stake and bank.write_count() == writes,
			"S2-5: an airborne rematch leaves the result card and its payout available")
	_airborne = false
	_hud.press(0)
	saved.clear()
	_ok(m.stage == Meet.Stage.LINE and m.pot == stake and bank.write_count() == writes + 1
			and saved.load(bank.path) == OK and not saved.has_section_key("keep", RealWallet.MEET_POT_KEY)
			and int(saved.get_value("intro", QuestBook.RUN_KEY + id, 0)) == QuestBook.RUN_REPLAY,
			"S3-10: accepting REMATCH re-stakes the pot and marks the replay in one save")
	var reboot := _reload_rematch(bank)
	_ok(QuestBook.cut_short(reboot.intro, id) and reboot.zl == bank.zl
			and reboot.meet_rematch() == {"stake": stake, "earned": true},
			"reloading the countdown finds the rematch and pays no re-staked pot (previously done: %s)" % already_done)
	var places := _placed
	_ok(_until(_in.bind(Meet.Stage.LINE), Activity.RESUME_SETTLE + 2.0) and m.pot == stake
			and _placed == places + 1 and _car.global_position.is_equal_approx(m.strip_at(0.0))
			and m._tree.visible and not m._tree.green and m.tuned(),
			"reopen after accepting a rematch: the countdown starts at the strip with its %d zł stake" % stake)
	var resumed_balance := reboot.zl
	var resumed_respect := reboot.respect
	var drag_jobs := int(reboot.jobs.get("meet_drag", 0))
	var resumed_writes := reboot.write_count()
	var receipts: Array[Dictionary] = []
	var record_receipt := func(event: String, data: Dictionary) -> void:
		if event == "bank":
			receipts.append(data)
	m.attempt.connect(record_receipt)
	match rematch_end:
		"win":
			m._drag_end(true, "line")
		"false":
			var dir: Vector2 = m.strip["dir"]
			_car.global_position += Vector3(dir.x, 0.0, dir.y) * 2.0
			_frames(0.1)
			_ok(m.stage == Meet.Stage.RESULT and _hud.card == "FALSTART", "false-start result is up before closing")
		"off":
			m._drag_end(false, "off")
		"loss":
			m._drag_end(false, "line")
			_ok(reboot.respect == resumed_respect, "NM07: a valid loss after reloading REMATCH pays no extra respect")
			_hud.press(1)
		"abort":
			m._fine_pot()
			saved.clear()
			_ok(saved.load(reboot.path) == OK and saved.get_value("keep", RealWallet.MEET_REMATCH_KEY, {}) == {
				"stake": stake / 2, "earned": true}, "a fine updates the staked pot on disk")
			_hud.abort_pressed.emit()
	m.attempt.disconnect(record_receipt)
	var payout := 0
	if rematch_end == "win":
		payout = stake * 2
	elif rematch_end == "loss":
		payout = stake / 2
	elif rematch_end in ["false", "off"]:
		payout = stake
		_ok(reboot.write_count() == resumed_writes + 1 and reboot.zl == resumed_balance
				and reboot.respect == resumed_respect and int(reboot.jobs.get("meet_drag", 0)) == drag_jobs
				and receipts.is_empty(), "a void rematch settles once with no payment, job count or race receipt")
	for launch: int in range(2):
		var restored := _reload_rematch(bank)
		_frames(Activity.RESUME_SETTLE + 0.5)
		_ok(restored.zl == resumed_balance + payout and not QuestBook.cut_short(restored.intro, id)
				and restored.meet_rematch().is_empty() and m.idle() and not m.resume_due,
				"%s with %d zł staked: launch %d has one payout of %d zł and no run to resume" % [rematch_end, stake, launch + 1, payout])
		_director.wallet = null
		m.wallet = null
		restored.free()
	if m.busy():
		_hud.abort_pressed.emit()
	_director.wallet = _wallet
	m.wallet = _wallet
	DirAccess.remove_absolute(ProjectSettings.globalize_path(bank.path))
	reboot.free()
	bank.free()


## A rematch explicitly accepted after the first false start still resumes after a late landing.
func _check_first_false_rematch() -> void:
	var m := _m
	var bank := _rematch_bank(false)
	_jump("stage")
	m.pot = 100
	m._drag_end(false, "false")
	_hud.press(0)
	_ok(m.stage == Meet.Stage.LINE and not QuestBook.is_done(bank.intro, "meet"),
			"a first false start leaves the chapter open and REMATCH starts a new countdown")
	m._drag_end(false, "off")
	var reboot := _reload_rematch(bank)
	_ok(reboot.meet_rematch() == {"stake": 100, "earned": false} and QuestBook.cut_short(reboot.intro, "meet")
			and not QuestBook.is_done(reboot.intro, "meet"), "CH-05 the unearned rematch stays saved after its second void")
	_airborne = true
	_frames(0.2)
	m._session = Activity.RESUME_GIVE_UP + 1.0
	_frames(0.2)
	_ok(m.idle() and m.resume_due, "the accepted rematch is still pending past the first-run deadline in flight")
	_airborne = false
	_ok(_until(_in.bind(Meet.Stage.LINE), Activity.RESUME_SETTLE + 2.0) and m.pot == 100 and reboot.zl == bank.zl,
			"landing after the deadline restarts the countdown with the full stake")
	if m.stage == Meet.Stage.LINE:
		m._drag_end(false, "off")
		_hud.press(1)
		_ok(reboot.meet_rematch().is_empty() and reboot.meet_night().is_empty()
				and not QuestBook.cut_short(reboot.intro, "meet") and reboot.zl == 0,
				"CH-05 DONE closes the void rematch, night and run mark without a payout")
	_director.wallet = _wallet
	m.wallet = _wallet
	DirAccess.remove_absolute(ProjectSettings.globalize_path(bank.path))
	reboot.free()
	bank.free()


## A4 (night meet B23): GapTrack's samples [player metres, sure, {slot: metres}] one after another.
func _gap_feed(t: Meet.GapTrack, samples: Array) -> bool:
	var dropped := false
	for smp: Array in samples:
		var lefts := PackedFloat32Array()
		lefts.resize(Meet.GapTrack.SLOTS)
		lefts.fill(INF)
		var here := PackedByteArray()
		here.resize(Meet.GapTrack.SLOTS)
		var by: Dictionary = smp[2]
		for k: int in by:
			lefts[k] = float(by[k])
			here[k] = 1
		dropped = t.sample(float(smp[0]), bool(smp[1]), lefts, here) or dropped
	return dropped


## B23_neighbours: the named nearest rival ahead and behind from one snapshot: the roster by glow
## slot (internal names, order and colours untouched), missing slots, signs, the tie band, jitter,
## a stale (finished) name, first, last, uncertain numbers, both languages and the narrow screen.
func _check_b23_neighbours() -> void:
	var roster := ["Bąbel", "Kombi", "Żaba", "Iskra", "Kosa", "Szefowa", "Darek", "Lena"]
	var named := true
	for k in roster.size():
		named = named and Meet.rival_name(k) == [roster[k], roster[k]]
	_ok(named, "B23_neighbours: the roster names by glow slot 0..7 in both languages")
	_jump("race")
	var glows := []
	var internal := []
	for r in _m._racers:
		glows.append(int(r["glow"]))
		internal.append(String(r["name"]))
	_ok(glows == [0, 1, 2, 3, 4, 5, 6, 7] and internal.slice(0, 6) == ["racer 0", "racer 1", "racer 2", "racer 3", "racer 4", "racer 5"]
			and internal[6] == Meet.FRIEND and internal[7] == Meet.DRIFTER and Meet.GLOWS.size() == 8,
			"B23_neighbours: the racers keep their internal names, order and glow slots (%s)" % str(internal))
	var dots := {}
	for c: Color in Meet.GLOWS:
		dots[c.to_html()] = true
	_ok(dots.size() == Meet.GLOWS.size(), "every racer has a colour of its own on the maps")
	# remaining_from's fallback (no lane within its snap) is told from a real gap.
	var race: Meet.PackRace = _m._race
	var far := race.goal + Vector3(5000.0, 0.0, 5000.0)
	var lane: Vector3 = _m.meets[0]["door"]["at"]
	_ok(race != null and race.fell_back(far, race.left_at(far)) and not race.fell_back(lane, race.left_at(lane)),
			"B23_neighbours: the off-graph fallback of remaining_from is not taken for a gap")
	_hud.abort_pressed.emit()

	var t := Meet.GapTrack.new()
	# Missing slots and the first sample: nothing shows until a side holds two samples.
	_gap_feed(t, [[500.0, true, {3: 480.0, 6: 530.0}]])
	_ok(t.ahead == -1 and t.behind == -1, "B23_neighbours: one sample shows no side (two needed)")
	_gap_feed(t, [[500.0, true, {3: 482.0, 6: 531.0}]])
	_ok(t.ahead == 3 and t.behind == 6 and t.metres(3) == 18 and t.metres(6) == 31,
			"B23_neighbours: ahead is the negative gap, behind the positive (%d %d)" % [t.ahead, t.behind])
	# Ties: within ±2 m a rival is on neither side.
	_gap_feed(t, [[500.0, true, {3: 498.5, 6: 531.0}], [500.0, true, {3: 498.5, 6: 531.0}]])
	_ok(t.ahead == -1 and t.behind == 6, "B23_neighbours: a rival within the tie band is on neither side")
	# Jitter: a gap that crosses sides every sample never moves the name.
	_gap_feed(t, [[500.0, true, {3: 495.0, 6: 531.0}], [500.0, true, {3: 495.0, 6: 531.0}]])
	var flips := 0
	for i in 8:
		var before := t.ahead
		_gap_feed(t, [[500.0, true, {3: 505.0 if i % 2 == 0 else 495.0, 6: 531.0}]])
		flips += 1 if t.ahead != before else 0
	_ok(flips == 0 and t.ahead == 3, "B23_neighbours: a side flipping every sample keeps its name (%d changes)" % flips)
	# Two rivals a metre apart swapping order keep the one shown.
	var u := Meet.GapTrack.new()
	_gap_feed(u, [[500.0, true, {0: 510.0, 1: 511.0}], [500.0, true, {0: 510.0, 1: 511.0}]])
	var swaps := 0
	for i in 6:
		var shown := u.behind
		_gap_feed(u, [[500.0, true, {0: 510.0 + (1.0 if i % 2 == 0 else 0.0), 1: 511.0 - (1.0 if i % 2 == 0 else 0.0)}]])
		swaps += 1 if u.behind != shown else 0
	_ok(swaps == 0 and u.behind == 0, "B23_neighbours: two rivals within the tie band of each other do not swap the name")
	# A stale home: a shown rival that finishes goes at once, and says so (published at once).
	var gone := _gap_feed(t, [[500.0, true, {3: 495.0}]])
	_ok(gone and t.behind == -1 and t.ahead == 3, "B23_neighbours: a finished rival's name leaves in the same sample")
	# First and last.
	var first := Meet.gap_line([], 0, ["Darek", "Darek"], 9)
	var last := Meet.gap_line(["Lena", "Lena"], 18, [], 0)
	_ok(first == ["Z TYŁU Darek 9 m", "BEHIND Darek 9 m"] and last == ["Z PRZODU Lena 18 m", "AHEAD Lena 18 m"] and Meet.gap_line([], 0, [], 0).is_empty(),
			"B23_neighbours: first shows only behind, last only ahead, alone nothing (%s / %s)" % [str(first), str(last)])
	var both := Meet.gap_line(["Lena", "Lena"], 18, ["Darek", "Darek"], 9)
	_ok(both == ["Z PRZODU Lena 18 m · Z TYŁU Darek 9 m", "AHEAD Lena 18 m · BEHIND Darek 9 m"],
			"B23_neighbours: both sides in Polish and English (%s)" % str(both))
	var worst := Meet.gap_line(["Szefowa", "Szefowa"], 888, ["Szefowa", "Szefowa"], 888)
	_ok(Meet.gap_fits(worst[0]) and Meet.gap_fits(worst[1]), "B23_neighbours: the longest roster line fits one line at 640x360")
	var long := "Ł".repeat(40)
	var narrow := Meet.gap_line([long, long], 30, ["Kosa", "Kosa"], 12)
	_ok(narrow == ["Z TYŁU Kosa 12 m", "BEHIND Kosa 12 m"], "B23_neighbours: when both do not fit, only the nearer side (%s)" % str(narrow))
	# Uncertain numbers: a jump holds the last number; an unsure player holds all, then clears.
	var v := Meet.GapTrack.new()
	_gap_feed(v, [[500.0, true, {2: 520.0}], [500.0, true, {2: 520.0}]])
	_gap_feed(v, [[500.0, true, {2: 640.0}]])
	_ok(v.behind == 2 and v.metres(2) == 20, "B23_neighbours: a rival's jump of over JUMP m keeps the last number (%d m)" % v.metres(2))
	_gap_feed(v, [[499.0, false, {2: 640.0}]])
	_ok(v.behind == 2 and v.metres(2) == 20, "B23_neighbours: a player number off the graph shows no new number")
	_gap_feed(v, [[499.0, false, {2: 640.0}], [499.0, false, {2: 640.0}]])
	_ok(v.behind == -1, "B23_neighbours: STALE unsure samples take the line down")
	_gap_feed(v, [[INF, true, {2: 520.0}]])
	_ok(v.behind == -1, "B23_neighbours: a non-finite player number shows nothing")
	# The lead event: never for a grid that starts first, never for a removal, once for a pass.
	var e := Meet.GapTrack.new()
	var fired := 0
	for i in 6:
		_gap_feed(e, [[500.0, true, {0: 520.0}]])
		fired += 1 if e.settle_place(1) >= 0 else 0
	_ok(fired == 0, "B23_neighbours: first from the start (an empty grid ahead) is no lead event")
	var rm := Meet.GapTrack.new()
	for i in 3:
		_gap_feed(rm, [[500.0, true, {0: 480.0}]])
		rm.settle_place(2)
	fired = 0
	for i in 4:
		_gap_feed(rm, [[500.0, true, {}]])
		fired += 1 if rm.settle_place(1) >= 0 else 0
	_ok(fired == 0, "B23_neighbours: first because the rival ahead left is no lead event")
	var passing := Meet.GapTrack.new()
	for i in 3:
		_gap_feed(passing, [[500.0, true, {4: 480.0}]])
		passing.settle_place(2)
	var who := []
	for i in 12:
		var ahead := i % 6 < 3  # passes, falls back, passes again
		_gap_feed(passing, [[500.0, true, {4: 520.0 if ahead else 480.0}]])
		var k := passing.settle_place(1 if ahead else 2)
		if k >= 0:
			who.append(k)
	_ok(who == [4], "B23_neighbours: a real pass into first is one lead event, from the passed rival, even when it flips back (%s)" % str(who))


## Everybody past the gate: the race's last leg, for a case played near the finish.
func _last_leg() -> void:
	_m._race.gate_passed = true
	for racer in _m._race.racers:
		racer.leg = _m._race.legs.size() - 1


## B23_audio: the lead horn and the crowd's answer through the sound owner: one lead event a race,
## nothing with no sound node, muted effects, a siren or a rival out of view; the crowd once on the
## way to meet 2 (a cheer for first, a groan for another place), never on a restored night.
func _check_b23_audio() -> void:
	var m := _m
	var snd := PlaySfx.new()
	root.add_child(snd)
	var horns := func() -> int: return snd.played.filter(func(p: Array) -> bool: return p[0] == "horn_double").size()
	var sounds := func(n: String) -> int: return snd.played.filter(func(p: Array) -> bool: return p[0] == n).size()
	# One race per case: a lead taken by passing rival 0 near the finish, with what the case sets.
	for case: String in ["sound", "null", "mute", "siren", "offscreen"]:
		snd.played.clear()
		m.sfx = null if case == "null" else snd
		var muted: float = Meet.Sfx.user_db["SFX"]
		if case == "mute":
			Meet.Sfx.user_db["SFX"] = -80.0
		_jump("race")
		_until(_glided, 40.0)
		var events0 := m.lead_events
		_last_leg()
		var g := m.graph
		var e: int = m.meets[1]["finish"]["approach"]
		var rival: Driver = m._racers[0]["d"]
		var at := func(s: float) -> Vector3:
			var q := g.point_at(e, s, g.lane_offset(e, 0))
			return Vector3(q.x, g.height(e, s), q.y)
		var s1 := g.e_s1[e] - 25.0
		rival.pos = at.call(maxf(g.e_s0[e], s1 - 20.0))
		rival.visible = case != "offscreen"
		_police.chase = case == "siren"
		_car.vel = Vector3.ZERO
		_car.global_position = at.call(maxf(g.e_s0[e], s1 - 45.0))
		_frames(1.2)
		var behind_place := m._gaps.place if m._gaps != null else 0
		var hint_behind := [_hud.status, _hud.hint_en]
		_car.global_position = at.call(s1)
		_frames(1.2)
		var horn_n: int = horns.call()
		var first_place := m._gaps.place if m._gaps != null else 0
		if case == "sound":
			_ok(hint_behind[0].begins_with("Z PRZODU Bąbel ") and hint_behind[1].begins_with("AHEAD Bąbel "),
					"B23_neighbours live: second, the race hint names the rival ahead in both languages (%s / %s)" % hint_behind)
			_ok(_hud.status.begins_with("Z TYŁU Bąbel ") and _hud.hint_en.begins_with("BEHIND Bąbel ") and _hud.badge.begins_with("1/"),
					"B23_neighbours live: first, only the rival behind, the place kept (%s / %s, %s)" % [_hud.status, _hud.hint_en, _hud.badge])
		# Flip back and take it again: still the one event.
		_car.global_position = at.call(maxf(g.e_s0[e], s1 - 45.0))
		_frames(0.7)
		_car.global_position = at.call(s1)
		_frames(0.7)
		var want := 1 if case == "sound" else 0
		_ok(behind_place > 1 and first_place == 1, "B23_audio %s: the pass settles behind then first (%d then %d)" % [case, behind_place, first_place])
		_ok(m.lead_events - events0 == 1, "B23_audio %s: one lead event in the race (%d)" % [case, m.lead_events - events0])
		_ok(horn_n == want and horns.call() == want, "B23_audio %s: %d double horn (%d)" % [case, want, horns.call()])
		if case == "sound" and horn_n == 1:
			var h: Array = snd.played.filter(func(p: Array) -> bool: return p[0] == "horn_double")[0]
			_ok((h[1] as Vector3).distance_to(rival.pos) < 0.01, "B23_audio: the horn sounds at the passed rival")
		Meet.Sfx.user_db["SFX"] = muted
		_police.chase = false
		_hud.abort_pressed.emit()
	# Restore: a race that starts with the player first is never a lead.
	snd.played.clear()
	m.sfx = snd
	_jump("race")
	_until(_glided, 40.0)
	var events1 := m.lead_events
	_last_leg()
	m._gaps = Meet.GapTrack.new()  # nothing sampled yet
	_car.global_position = m.meets[1]["finish"]["at"] + Vector3(0.0, 0.0, 0.0)
	var e2: int = m.meets[1]["finish"]["approach"]
	var q2 := m.graph.point_at(e2, m.graph.e_s1[e2] - 25.0, m.graph.lane_offset(e2, 0))
	_car.global_position = Vector3(q2.x, m.graph.height(e2, m.graph.e_s1[e2] - 25.0), q2.y)
	_frames(1.2)
	_ok(m.lead_events == events1 and horns.call() == 0, "B23_audio restore: first from the race's first sample is no lead")
	# The crowd: a raced win cheers once near meet 2, the spectators by the gap turn to it.
	m._race_done(1)
	var gap: Vector3 = m.meets[1]["gap"]
	var reacted0 := m.crowd_reactions
	_car.global_position = gap + Vector3(0.0, 0.0, Meet.MEET_APPROACH_R - 10.0)
	_frames(0.6)
	_ok(m.crowd_reactions - reacted0 == 1 and sounds.call("crowd_cheer") == 1 and sounds.call("crowd_eee") == 0,
			"B23_audio crowd: a win cheers once on the second approach")
	var g2 := gap - m._scene.position
	var turned := 0
	for k in m._crowd_at.size():
		var p: Vector3 = m._crowd_at[k]
		if not Meet.by_gap(p, g2):
			continue
		# (The function's own answer: a headless MultiMesh gives every instance back as identity.)
		var f := Meet.facing(p, g2).basis * Vector3.FORWARD
		turned += 1 if f.dot(((g2 - p) * Vector3(1, 0, 1)).normalized()) > 0.99 else 0
	_ok(turned > 0 and turned < m._crowd_at.size(), "B23_audio crowd: the spectators on the gap's side face it (%d of %d)" % [turned, m._crowd_at.size()])
	_frames(1.0)
	_ok(sounds.call("crowd_cheer") == 1, "B23_audio crowd: once, not again on the next ticks")
	_hud.abort_pressed.emit()
	# Another place groans; muted effects and no sound node are quiet; a restored night is silent.
	for case: String in ["place", "mute", "null", "restore"]:
		snd.played.clear()
		m.sfx = null if case == "null" else snd
		var muted: float = Meet.Sfx.user_db["SFX"]
		if case == "mute":
			Meet.Sfx.user_db["SFX"] = -80.0
		var reacted := m.crowd_reactions
		if case == "restore":
			_jump("meet2")
		else:
			_jump("race")
			m._race_done(3)
		_car.global_position = gap + Vector3(0.0, 0.0, Meet.MEET_APPROACH_R - 10.0)
		_frames(0.6)
		var crowd: int = sounds.call("crowd_cheer") + sounds.call("crowd_eee")
		match case:
			"place":
				_ok(m.crowd_reactions - reacted == 1 and sounds.call("crowd_eee") == 1 and crowd == 1, "B23_audio crowd: another place groans once")
			"mute", "null":
				_ok(m.crowd_reactions - reacted == 1 and crowd == 0, "B23_audio crowd %s: the spectators answer, no sound" % case)
			"restore":
				_ok(m.crowd_reactions == reacted and crowd == 0, "B23_audio crowd: a restored night does not answer")
		Meet.Sfx.user_db["SFX"] = muted
		_hud.abort_pressed.emit()
	m.sfx = null
	snd.free()
