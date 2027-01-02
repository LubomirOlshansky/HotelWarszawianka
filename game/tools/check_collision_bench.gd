extends SceneTree
## Collision-enabled drive through Książęca at Kruczkowskiego on the committed lane graph.
## Uses the real car, traffic AI and body pool on flat ground, without the rendered city.
## godot --headless --path game --fixed-fps 60 --quit-after 4200 --script res://tools/check_collision_bench.gd -- --nosave

const Car := preload("res://scripts/car.gd")
const Fakes := preload("res://tools/fakes.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Traffic := preload("res://scripts/traffic.gd")
const BenchStats := preload("res://scripts/bench.gd")
const DT := 1.0 / 60.0
const TRAFFIC_SEED := 2026
const START := Vector3(389.0, 0.0, 431.8)
const HEADING := -1.36
const PASSES := 5
const WARMUP := 600
## End tick, throttle, steering and brake for each span of the tape.
const TAPE := [
	[240, 0.85, 0.0, false],
	[300, 0.0, 0.0, true],
	[480, 0.75, 0.0, false],
	[540, 0.0, 0.0, true],
]
const TICKS := 540

var _bumps := 0
var _pressure := 0
var _impacts := 0


func _initialize() -> void:
	Fakes.require_fixed_fps(self, "check_collision_bench")
	_run()


func _run() -> void:
	await process_frame
	if not _phone_script_cost():
		print("check_collision_bench: FAIL (phone frame log must include physics and process in scripts_ms)")
		quit(1)
		return
	seed(TRAFFIC_SEED)
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var map := Fakes.FlatMap.new()
	root.add_child(map)
	var graph := LaneGraph.new(data["graph"], map)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 90.0
	root.add_child(cam)
	var traffic := Traffic.new()
	root.add_child(traffic)
	traffic.set_process(false)
	traffic.set_physics_process(false)
	await traffic.setup(graph, map, cam, data)
	traffic._rng.seed = TRAFFIC_SEED
	traffic.police_target = 0
	traffic.density = 1.0
	traffic.collide = Car.CollideRules.MID
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--collide="):
			traffic.collide = Car.CollideRules.parse(arg.trim_prefix("--collide="))
	var car := Car.new()
	car.collide = traffic.collide
	root.add_child(car)
	car.set_process(false)
	car.set_physics_process(false)
	car.relocate(Transform3D(Basis(Vector3.UP, HEADING), START))
	traffic.bind_player_contacts(car)
	car.bumped.connect(func(_body: Object, _speed: float) -> void: _bumps += 1)
	car.bump_pressure.connect(func(_body: Object, _speed: float) -> void: _pressure += 1)
	car.impact.connect(func(_body: Object, _speed: float) -> void: _impacts += 1)
	var hit_times: Array[int] = []
	var contacts := 0
	var car_us := 0
	var bodies_us := 0
	var tape := 0
	var junction_passes := 0
	for tick in range(-WARMUP, TICKS * PASSES):
		await physics_frame
		var leg_tick := tick % TICKS
		if tick >= 0 and leg_tick == 0:
			if car.global_position.x > 444.0:
				junction_passes += 1
			car.relocate(Transform3D(Basis(Vector3.UP, HEADING), START))
			tape = 0
		var p := car.global_position
		cam.global_transform = Transform3D(Basis.IDENTITY, p + Vector3(0.0, 80.0, 60.0)).looking_at(p, Vector3.UP)
		traffic.player_pos = p
		traffic.player_vel = car.vel
		traffic._process(DT)
		if tick < 0:
			continue
		if leg_tick >= int(TAPE[tape][0]):
			tape += 1
		car.throttle = float(TAPE[tape][1])
		car.steer = float(TAPE[tape][2])
		car.braking = bool(TAPE[tape][3])
		car.spent_usec = 0
		traffic.spent_usec = 0
		# Car runs before the body-pool update, like the nodes in the game.
		car._physics_process(DT)
		traffic._physics_process(DT)
		car_us += car.spent_usec
		bodies_us += traffic.spent_usec
		var hits := car.get_slide_collision_count()
		if hits > 0:
			hit_times.append(car.spent_usec + traffic.spent_usec)
			for k in hits:
				contacts += car.get_slide_collision(k).get_collision_count()
	if car.global_position.x > 444.0:
		junction_passes += 1
	var ticks := TICKS * PASSES
	hit_times.sort()
	var p99 := hit_times[ceili(hit_times.size() * 0.99) - 1] if not hit_times.is_empty() else 0
	var ok := contacts >= 20 and junction_passes > 0 and car.nan_recoveries == 0
	print("check_collision_bench: %s (%s, %d ticks, car %.2f us/tick, traffic bodies %.2f us/tick, hit-frame p99 %d us, %d hit frames, %d contacts, %d pressure, %d bumps, %d impacts, %d junction passes)" % [
		"OK" if ok else "FAIL", traffic.collide, ticks, float(car_us) / ticks, float(bodies_us) / ticks, p99,
		hit_times.size(), contacts, _pressure, _bumps, _impacts, junction_passes])
	quit(0 if ok else 1)


class PhoneScene extends Node:
	var _stats := BenchStats.new()
	var sv: SubViewport


## Feed separate physics and process intervals to the game's real frame timer, then read the
## phone logger's actual output for that frame.
func _phone_script_cost() -> bool:
	var path := "user://check-phone-frames-%d-" % Time.get_ticks_usec()
	var source := ProjectSettings.globalize_path("res://").path_join("../tools/phone_frame_log.gd")
	var script := GDScript.new()
	script.source_code = FileAccess.get_file_as_string(source).replace("@FILES@", path)
	if script.reload() != OK:
		return false
	var previous := current_scene
	var scene := PhoneScene.new()
	root.add_child(scene)
	current_scene = scene
	var stats := scene._stats
	stats._last_post = 1000
	stats._phys0 = 2000
	stats._proc0 = 6500
	stats._pre = 8000
	stats._record_post_draw(10000)
	var logger: Node = script.new()
	root.add_child(logger)
	logger._process(0.0)
	logger._process(0.0)
	logger._file.flush()
	logger.free()
	var file := path + "frames.txt"
	var row := FileAccess.get_file_as_string(file).strip_edges().split(" ", false)
	DirAccess.remove_absolute(file)
	current_scene = previous
	scene.free()
	return row.size() == 6 and is_equal_approx(float(row[2]), 6.0)
