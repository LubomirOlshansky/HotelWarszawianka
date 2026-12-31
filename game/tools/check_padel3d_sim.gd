## Run the standalone deterministic simulation checks without loading the game.
extends SceneTree

const Bench := preload("res://tools/padel3d_bench_input.gd")
const Match := preload("res://scripts/padel3d/match_sim.gd")
const Score := preload("res://scripts/padel3d/score.gd")
const Lesson := preload("res://scripts/padel3d/lesson.gd")
const Player := preload("res://scripts/padel3d/player.gd")
const Tally := preload("res://scripts/padel3d/tally.gd")
const Stroke := preload("res://scripts/padel3d/stroke.gd")
const Ball := preload("res://scripts/padel3d/ball.gd")
const Yardstick := preload("res://tools/yardstick.gd")
const Guest := preload("res://scripts/padel3d/guest3d.gd")
## The original's recorded shots, packed by tools/padel3d_fixtures.py; a missing one fails the check.
const TRACES: String = "res://tools/fixtures/padel3d_traces/"
const AI_ERROR_REASONS: Array[StringName] = [&"Net", &"Out of court", &"Long", &"Glass first", &"Fence first"]
## How the original's computer players play, counted on 600 points a level: the share of balls met off
## the glass, the share met in the air, the share of lobs answered in the air, seconds between hits.
const PLAY: Array[Array] = [[0.270, 0.504, 0.97, 1.19], [0.262, 0.542, 0.97, 1.14], [0.265, 0.582, 0.97, 1.08]]
## From the same 600 points a level (a first sample of about 200 said 80.8, 84.5 and 87.0).
const REFERENCE_DOUBLE_BOUNCE: Array[float] = [80.1, 84.0, 83.2]
## What p99.9 of one step with its forecast may cost, in yardsticks (yardstick.gd); it was 4 ms on the
## clock until 2026-12-23. Measured: 4.4 on every level after six passes.
const COST_YARDS: float = 6.0
var failures: PackedStringArray = []


func _initialize() -> void:
	_tally_sequences()
	_timing_boundaries()
	_flights()
	_strikes("feeds")
	_strikes("rallies")
	_movement_and_rules()
	_gameplay_correctness()
	_interception_intent()
	_service_drop()
	_point_breaks()
	_boar_visit()
	_serve_returns()
	_missed_serves()
	_power_and_pairs()
	_presentation_predictions()
	_forecast_and_cost()
	_replay()
	_matches()
	_walls_as_drawn()
	_with_a_person()
	_soak()
	for failure: String in failures:
		printerr(failure)
	if failures.is_empty():
		print("padel3d sim: OK")
	quit(0 if failures.is_empty() else 1)


func _expect(condition: bool, failure: String) -> void:
	if not condition:
		failures.append(failure)


func _interception_intent() -> void:
	var accurate: int = 0
	for direction: Vector2 in [Vector2.RIGHT, Vector2.DOWN, Vector2(0.8, 0.6)]:
		for speed: float in [-3.2, -1.6, 0.0, 1.6]:
			for distance: float in [0.75, 1.8]:
				var runner := Player.new()
				runner.position = Vector2(0.0, 4.0)
				runner.velocity = direction * speed
				runner.effort = 0.25
				var goal: Vector2 = runner.position + direction * distance
				var tolerance: float = 0.10
				var predicted: float = runner.arrival_time(goal, 1, false, runner.top_speed(0.96),
					1.0, tolerance) / Ball.TICK
				var elapsed: int = 0
				while elapsed < 120 and runner.position.distance_to(goal) > tolerance:
					runner.move(1, goal, false, 0.96)
					elapsed += 1
				accurate += int(absf(predicted - elapsed) <= 4.0)
	_expect(accurate >= 22, "Arrival estimator: only %d/%d unobstructed runs within four ticks" % [accurate, 24])
	print("Arrival estimate: %d/24 unobstructed runs within four ticks" % accurate)

	var pair := Match.new()
	pair.ball.position = Vector3(0.0, 0.92, 5.85)
	pair.ball.velocity = Vector3(0.0, 0.0, 5.5)
	pair.players[0].position = Vector2(0.62, 6.52)
	pair.players[1].position = Vector2(-0.62, 6.52)
	pair.players[0].recovery_until = 80
	pair.start_rally(2, 1)
	pair.tick = 1
	pair._plan()
	_expect(pair.receiver == 1, "A recovering receiver displaced a teammate with a legal contact")
	pair._support_lane = -1.0
	pair._plan_position.x = -0.01
	var left: Vector2 = pair._support_target(1)
	pair._plan_position.x = 0.01
	_expect(left.distance_to(pair._support_target(1)) < 0.25, "A centre contact flipped the support lane")
	pair.ball.position = Vector3(0.0, 0.80, 6.0)
	pair.players[0].position = Vector2(0.60, 6.43)
	pair.players[1].position = Vector2(-0.60, 6.43)
	pair._set_intent({"receiver": 0, "slack": -3.0, "feet": pair.players[0].position})
	_expect(pair._return_reachable(1, pair.ball.position), "A reachable partner could not cover an infeasible receiver")
	pair._service_receiver = 0
	_expect(not pair._return_reachable(1, pair.ball.position), "Cover intercepted a designated service return")
	pair._service_receiver = -1
	pair.players[0].recovery_until = 0
	pair.players[0].input({"seq": 1, "shot": &"drive"}, pair.tick)
	_expect(not pair._return_reachable(1, pair.ball.position), "Cover stole a reachable buffered human shot")
	var rivals := Match.new(&"quick", 42, 1, [false, false, true, false])
	rivals.ball.position = pair.ball.position
	rivals.players[0].position = pair.players[0].position
	rivals.players[1].position = pair.players[1].position
	rivals.start_rally(2, 1)
	rivals._set_intent({"receiver": 0, "slack": -3.0, "feet": rivals.players[0].position})
	_expect(not rivals._return_reachable(1, rivals.ball.position),
		"Cover displaced the designated rival with a reachable contact")

	var committed := Match.new()
	committed.ball.position = Vector3(0.0, 0.92, 4.0)
	committed.ball.velocity = Vector3(0.0, 1.0, 6.0)
	committed.players[0].position = Vector2(0.60, 6.7)
	committed.players[1].position = Vector2(-0.60, 5.0)
	committed.start_rally(2, 1)
	committed.tick = 1
	committed._plan()
	_expect(committed.receiver == 1, "Commitment fixture needs a quicker alternate receiver")
	committed._set_intent({"receiver": 0, "feet": committed.players[0].position,
		"tick": 20, "slack": 8.0, "floors": 1, "glass": -1})
	committed._plan()
	_expect(committed.receiver == 0, "Replanning displaced a viable receiver inside its commitment window")

	var incoming: Array[Array] = [
		[&"sprint", Vector3(0.4, 1.25, 3.9), Vector3(4.0, 0.8, 6.0), Vector2(1.7, 6.3), Vector2.ZERO, 0],
		[&"reverse", Vector3(1.4, 1.28, 4.2), Vector3(-3.0, 0.8, 5.0), Vector2(0.35, 6.8), Vector2(2.5, 0.0), 0],
		[&"overhead", Vector3(0.7, 2.16, 4.2), Vector3(0.0, -1.0, 6.0), Vector2(1.13, 5.1), Vector2.ZERO, 0],
		[&"drop", Vector3(0.5, 0.9, 2.1), Vector3(0.0, -1.0, 4.0), Vector2(1.1, 3.2), Vector2.ZERO, 0],
		[&"lob", Vector3(0.4, 3.5, 4.4), Vector3(0.0, -0.5, 5.0), Vector2(0.82, 6.9), Vector2.ZERO, 0],
		[&"recovery", Vector3(0.0, 0.92, 5.85), Vector3(0.0, 0.0, 5.5), Vector2(-0.62, 6.52), Vector2.ZERO, 1],
	]
	var rebounds: Array[Array] = [
		[Vector3(1.25, 0.8, 9.65), Vector3(0.0, 0.0, 7.0), Vector2(1.85, 9.18), 1],
		[Vector3(4.65, 0.8, 7.8), Vector3(8.0, 0.0, -0.5), Vector2(3.75, 8.21), 1],
		[Vector3(4.65, 0.8, 9.55), Vector3(7.0, 0.0, 11.0), Vector2(3.86, 9.23), 2],
	]
	for direction: float in [-1.0, 1.0]:
		for flight: Array in incoming:
			for height: float in [-0.1, 0.1]:
				_interception_case(flight, direction, height)
		for flight: Array in rebounds:
			for height: float in [-0.1, 0.0, 0.1]:
				_glass_intent_case(flight, direction, height)
	_glass_planning_edges()
	_visible_ai_mistake()


func _interception_case(flight: Array, direction: float, height: float) -> void:
	var sim := Match.new(&"quick", 42, 1)
	var mirror := Vector3(direction, 1.0, 1.0)
	sim.ball.position = Vector3(flight[1]) * mirror + Vector3(0.0, height, 0.0)
	sim.ball.velocity = Vector3(flight[2]) * mirror
	sim.players[0].position = Vector2(-3.85 * direction, 4.0)
	sim.players[0].movement_assist = 0.0
	sim.players[1].position = Vector2(flight[3]) * Vector2(direction, 1.0)
	sim.players[1].velocity = Vector2(flight[4]) * Vector2(direction, 1.0)
	if flight[0] == &"recovery":
		sim.players[0].position = Vector2(0.62 * direction, 6.52)
		sim.players[0].recovery_until = 80
	sim.start_rally(2, flight[5])
	if flight[0] in [&"lob", &"drop"]:
		sim.last_stroke = flight[0]
	sim.step()
	_expect(sim.receiver == 1, "%s chose an unavailable receiver" % flight[0])
	for frame: int in range(120):
		if sim.phase != &"rally" or sim.last_player == 1:
			break
		sim.step()
	_expect(sim.last_player == 1, "%s did not produce a legal interception" % flight[0])


func _glass_intent_case(flight: Array, direction: float, height: float) -> void:
	var sim := Match.new(&"quick", 42, 1)
	var mirror := Vector3(direction, 1.0, 1.0)
	sim.ball.position = Vector3(flight[0]) * mirror + Vector3(0.0, height, 0.0)
	sim.ball.velocity = Vector3(flight[1]) * mirror
	sim.players[0].position = Vector2(-direction * 3.85, 4.0)
	sim.players[0].movement_assist = 0.0
	sim.players[1].position = Vector2(flight[2]) * Vector2(direction, 1.0)
	sim.start_rally(2, 1)
	var branch: Match = sim.copy()
	var wall_count: int = 0
	var wall_tick: int = -1
	var return_tick: int = -1
	for frame: int in range(60):
		var events: Array[Dictionary] = sim.step()
		_expect(events == branch.step(), "A copied glass plan changed the return")
		if frame == 0:
			branch = sim.copy()
		for event: Dictionary in events:
			if event.type == &"glass":
				wall_tick = event.tick
				wall_count += 1
			elif event.type == &"hit" and event.player == 1:
				return_tick = event.tick
		if sim.phase != &"rally" or return_tick >= 0:
			break
	_expect(wall_count == int(flight[3]) and return_tick >= wall_tick,
		"Glass return at %s missed its %d-wall sequence (walls %d, return %d)" %
			[flight[0], flight[3], wall_count, return_tick])


func _glass_planning_edges() -> void:
	var sim := Match.new(&"quick", 42, 1)
	sim.ball.position = Vector3(0.0, 0.84, 7.0)
	sim.ball.velocity = Vector3(0.0, 0.0, 6.0)
	sim.players[1].position = Vector2(-0.60, 7.43)
	sim.start_rally(2, 1)
	sim.tick = 1
	sim._set_intent({"receiver": 1, "feet": sim.players[1].position, "glass": 12,
		"tick": 20, "slack": 8.0, "floors": 1, "height": 0.84})
	_expect(sim._return_reachable(1, sim.ball.position) and not sim._try_return(sim.ball.position),
		"AI struck an available ball before its planned glass")
	var human: Match = sim.copy()
	human.players[0].position = Vector2(0.6, 7.43)
	human.players[0].input({"seq": 1, "shot": &"drive"}, human.tick)
	human._set_intent({"receiver": 0, "feet": human.players[0].position, "glass": 12,
		"tick": 20, "slack": 8.0, "floors": 1, "height": 0.84})
	_expect(human._try_return(human.ball.position) and human.last_player == 0,
		"Glass intent delayed a legal human release")
	var fallback: Match = sim.copy()
	fallback._set_intent({"receiver": 1, "feet": Vector2(-3.95, 8.5), "glass": 12,
		"tick": 20, "slack": 8.0, "floors": 1, "height": 0.84})
	_expect(fallback._try_return(fallback.ball.position), "AI let a legal fallback go when the planned slot became unreachable")
	sim.tick = 17
	sim._apply_contact({"type": &"glass", "position": Vector3(4.966, 1.0, 7.8)})
	var fence: Match = sim.copy()
	fence._set_intent({"receiver": 1, "feet": sim.players[1].position, "glass": 12,
		"tick": 20, "slack": 8.0, "floors": 1, "walls": 2, "height": 0.84})
	_expect(not fence._try_return(fence.ball.position), "Glass alone unlocked a glass-then-fence plan")
	fence._apply_contact({"type": &"fence", "position": Vector3(4.966, 1.0, 5.8)})
	_expect(fence._try_return(fence.ball.position), "A legal fence after glass did not unlock the planned window")
	_expect(sim._try_return(sim.ball.position), "A legal side glass did not unlock the planned contact window")

	var illegal := Match.new()
	illegal.ball.position = Vector3(4.92, 1.0, 8.3)
	illegal.ball.velocity = Vector3(10.0, 0.0, 0.0)
	illegal.start_rally(2)
	var events: Array[Dictionary] = illegal.step()
	_expect(_has(events, &"point", &"Glass first") and not _has(events, &"hit"),
		"A first-wall fault allowed a glass return")


func _visible_ai_mistake() -> void:
	var singles := Match.new(&"training", 42, 2)
	var moved: Match = singles.copy()
	moved.players[1].position.x = 90.0
	_expect(singles._open_target(2, &"drive") == moved._open_target(2, &"drive"),
		"Shot targeting counted the absent singles defender")
	var targets: Dictionary = {}
	var elite := Match.new(&"quick", 42, 2)
	for draw: int in range(24):
		targets[elite._open_target(2, &"drive")] = true
	_expect(targets.size() >= 2 and targets.size() <= 3, "Elite did not vary among its ranked targets")
	var sim := Match.new(&"quick", 42, 0)
	sim.ball.position = Vector3(4.10, 0.84, 7.0)
	sim.players[1].position = Vector2(3.50, 7.43)
	sim.start_rally(2, 1)
	sim.receiver = 1
	sim._service_receiver = 1
	sim.last_stroke = &"serve"
	sim._serve_placement = 3.9
	for draw: int in range(1, 100):
		sim._ai_read = float(draw) / 100.0
		if sim._misses_serve(1):
			break
	_expect(not sim._try_return(sim.ball.position) and _has(sim._events, &"swing") and not _has(sim._events, &"hit"),
		"A pressured service misread did not produce a visible missed swing")
	var event_count: int = sim._events.size()
	sim._try_return(sim.ball.position)
	_expect(sim._events.size() == event_count, "A single service misread produced repeated swings")

func _tally_sequences() -> void:
	var serve := {"type": &"hit", "stroke": &"serve", "player": 0, "velocity": Vector3.ONE}
	var drive := {"type": &"hit", "stroke": &"drive", "player": 2, "velocity": Vector3.ONE}
	var feed := {"type": &"hit", "stroke": &"feed", "player": 0, "velocity": Vector3.ONE}
	var glass := {"type": &"glass"}
	var fault := {"type": &"fault", "player": 0}
	var let := {"type": &"call", "reason": &"let"}
	var point := {"type": &"point", "player": 0, "team": 1, "reason": &"Double bounce"}
	var sequences: Array = [
		["first fault", [serve, glass, fault, serve], Vector2i.ZERO],
		["let", [serve, {"type": &"floor"}, glass, let, serve], Vector2i.ZERO],
		["two panes, one return", [drive, glass, glass, drive], Vector2i(0, 1)],
		["dead ball after point", [drive, glass, point, glass, serve], Vector2i.ZERO],
		["fence", [drive, {"type": &"fence"}, drive], Vector2i.ZERO],
		["fault clears pending", [serve, glass, fault, drive], Vector2i.ZERO],
		["let dead ball", [serve, glass, let, glass, drive], Vector2i.ZERO],
		["feed", [drive, glass, feed, drive], Vector2i.ZERO],
		["serve", [drive, glass, serve, drive], Vector2i.ZERO],
		["dead ball before first hit", [glass, drive], Vector2i.ZERO],
		["ordinary call", [drive, glass, {"type": &"call", "reason": &"receiver"}, drive], Vector2i(0, 1)],
	]
	for row: Array in sequences:
		var tally := Tally.new()
		for event: Dictionary in row[1]:
			tally.take(event, false, 1)
		_expect(tally.glass == row[2], "glass tally %s got %s, expected %s" % [row[0], tally.glass, row[2]])


func _timing_boundaries() -> void:
	# Test volley, bounced drive and overhead releases against their actual ideal lead.
	for kind: Array in [[14, 1.0, false], [17, 1.0, true], [21, 1.55, false]]:
		for test: Array in [[-7, 0.35, false], [-6, 0.30, true], [8, -8.0 / 28.0, true],
				[9, -9.0 / 28.0, true], [10, -10.0 / 28.0, false]]:
			var timing := Stroke.timing_for(kind[0] + test[0], kind[1], kind[2])
			var tag := "ideal %d, offset %+d" % [kind[0], test[0]]
			_expect(is_equal_approx(timing, test[1]), "timing error at " + tag)
			_expect(Stroke.is_clean(timing) == test[2], "feedback threshold at " + tag)
			var tally := Tally.new()
			tally.take({"type": &"hit", "player": 0, "stroke": &"drive", "velocity": Vector3.ONE, "timing": timing}, false, 1)
			_expect((tally.clean.x == 1) == test[2], "clean tally at " + tag)
			var lesson := Lesson.new()
			lesson.step = 1
			lesson.struck(&"drive", timing, {})
			_expect((lesson.count == 1) == test[2], "timing lesson at " + tag)


func _trace_json(filename: String) -> Variant:
	var path: String = TRACES + filename + ".json"
	if not FileAccess.file_exists(path):
		_expect(false, "the recorded trace %s is missing (tools/padel3d_fixtures.py)" % path)
		return null
	var value: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	_expect(value != null, "Invalid JSON in " + filename)
	return value


func _xyz(row: Array, offset: int = 0) -> Vector3:
	return Vector3(row[offset], row[offset + 1], row[offset + 2])


## Measure the apex of the first rebound until its next floor contact.
func _flights() -> void:
	var drop := Ball.new()
	drop.position = Vector3(0.0, 2.5735, 5.0)
	var first: int = 0
	var peak: float = 0.0
	for tick: int in range(1, 200):
		var contacts: Array[Dictionary] = drop.advance()
		if first == 0 and not contacts.is_empty():
			first = tick
		if first > 0:
			peak = maxf(peak, drop.position.y)
	print("Drop tick %d, apex %.5f m" % [first, peak])
	_expect(first == 88 and absf(peak - 1.3865) <= 0.02, "Drop outside calibration")
	var data: Variant = _trace_json("flights")
	if data == null:
		return
	for flight: Dictionary in data:
		var ball := Ball.new()
		ball.load_sample(flight.start)
		var expected: Array = flight.ev[0]
		var measured: Dictionary = {}
		var floor_end: int = 0
		for row: Array in flight.ev.slice(1):
			if row[1] == "floor":
				floor_end = int(row[0])
				break
		var heights: Array[float] = []
		var hit_tick: int = 0
		var apex_done: bool = false
		for tick: int in range(1, flight.path.size() + 1):
			for contact: Dictionary in ball.advance(1):
				if measured.is_empty():
					measured = contact
					hit_tick = tick
				elif contact.type == &"floor":
					apex_done = true
			if not measured.is_empty() and not apex_done:
				heights.append(ball.position.y)
		_expect(not measured.is_empty(), "%s: no first impact" % flight.name)
		if measured.is_empty():
			continue
		var tick_error: int = absi(hit_tick - int(expected[0]))
		var xyz_error: float = _xyz(expected, 2).distance_to(measured.position)
		var reference_peak: float = 0.0
		for row: Array in flight.path.slice(int(expected[0]) - 1, floor_end - 1):
			reference_peak = maxf(reference_peak, float(row[1]))
		var peak_error: float = absf(float(heights.max()) - reference_peak)
		# Check the wire's speed without comparing its seed-dependent direction.
		if expected[1] == "fence":
			var expected_speed: float = _xyz(flight.path[expected[0]]).distance_to(
				_xyz(flight.path[int(expected[0]) - 1])) / Ball.TICK
			print("Flight %s dt %d dx %.4f peak %.4f, speed %.3f / %.3f m/s" %
				[flight.name, tick_error, xyz_error, peak_error, measured.rebound_speed, expected_speed])
			_expect(absf(float(measured.rebound_speed) - expected_speed) <= 0.10,
				"Wire rebound speed outside 0.10 m/s")
		else:
			print("Flight %s dt %d dx %.4f peak %.4f (%.4f / %.4f)" %
				[flight.name, tick_error, xyz_error, peak_error, heights.max(), reference_peak])
		_expect(peak_error <= 0.02, "%s: rebound apex error %.4f m" % [flight.name, peak_error])
		_expect(measured.type == expected[1] and tick_error <= 1 and xyz_error <= 0.03,
			"%s: first impact %s tick error %d, position error %.4f m" %
			[flight.name, measured.type, tick_error, xyz_error])


func _percentile(samples: Array[float], q: float) -> float:
	if samples.is_empty():
		return INF
	samples.sort()
	return samples[clampi(ceili(q * samples.size()) - 1, 0, samples.size() - 1)]


## Restore only incoming state. Recorded hit times are used exclusively for comparison.
func _strikes(name: String) -> void:
	var samples: Variant = _trace_json(name)
	if samples == null:
		return
	var errors: Array[float] = []
	var central: Array[float] = []
	var contact_errors: Array[float] = []
	var by_lead: Dictionary = {}
	var by_aim: Dictionary = {}
	var no_hit: int = 0
	var no_floor: int = 0
	var central_missing: int = 0
	var late: int = 0
	for sample: Dictionary in samples:
		var feed: bool = name == "feeds"
		var rel: Dictionary = sample.rel
		var sim := Match.new(&"quick", int(sample.seed), int(sample.get("d", 1)),
			[true, true, true, true])
		sim.tick = int(rel.tick)
		for index: int in range(4):
			sim.players[index].movement_assist = 1.0 if index == 0 else 0.0
		if feed:
			var start: Array = rel.start
			sim.ball.position = _xyz(start, 1)
			sim.ball.velocity = _xyz(start, 4)
			for index: int in range(4):
				sim.players[index].position = Vector2(start[7 + 2 * index], start[8 + 2 * index])
		else:
			sim.ball.load_sample(rel.ball)
			for index: int in range(4):
				var player: Array = rel.players[index]
				sim.players[index].position = Vector2(player[0], player[1])
				sim.players[index].velocity = Vector2(player[2], player[3])
				sim.players[index].effort = player[4]
		sim.start_rally(int(rel.get("last", 2)), int(rel.get("bounces", 0)), bool(rel.glass))
		var command: Dictionary = {"seq": 0, "shot": sample.shot,
			"aim_x": float(sample.get("ax", 0.5)), "power": float(sample.get("power", 0.66)),
			"depth": 0.5}
		var expected_floor: Array = []
		for row: Array in sample.ev:
			if row[1] == "floor":
				expected_floor = row
				break
		var clean: bool = int(sample.lead) == 17 and is_zero_approx(float(command.aim_x))
		var hit: Dictionary = {}
		for frame: int in range(Player.BUFFER_TICKS + 2):
			var events: Array[Dictionary] = sim.step({0: command} if frame == 0 else {})
			for event: Dictionary in events:
				if event.type == &"hit" and event.player == 0:
					hit = event
			if not hit.is_empty() or sim.phase != &"rally":
				break
		if hit.is_empty():
			no_hit += 1
			if clean and not expected_floor.is_empty():
				central_missing += 1
			continue
		var difference: int = absi(int(hit.tick) - int(sample.hit.tick))
		contact_errors.append(float(difference))
		if difference > 2:
			late += 1
		if expected_floor.is_empty():
			continue
		var outgoing: Ball = sim.ball.copy()
		var landed: bool = false
		for flight_tick: int in range(450):
			for event: Dictionary in outgoing.advance(int(sample.seed)):
				if event.type == &"floor":
					var error: float = _xyz(expected_floor, 3 if feed else 2).distance_to(event.position)
					errors.append(error)
					if feed:
						_group_error(by_lead, int(sample.lead), error)
						_group_error(by_aim, float(sample.ax), error)
					if clean:
						central.append(error)
					landed = true
					break
			if landed:
				break
		if not landed:
			no_floor += 1
			if clean:
				central_missing += 1
	print("%s strike: %d samples, %d no hit, %d outside 2 ticks, tick median/p90 %.0f/%.0f" %
		[name, samples.size(), no_hit, late, _percentile(contact_errors, 0.5), _percentile(contact_errors, 0.9)])
	print("%s first bounce: n=%d median/p90 %.3f/%.3f m (%d hit but no floor)" %
		[name, errors.size(), _percentile(errors, 0.5), _percentile(errors, 0.9), no_floor])
	_expect(no_hit == 0 and late == 0, "%s: contact missed tolerance in %d of %d cases" %
		[name, no_hit + late, samples.size()])
	if name == "feeds":
		_print_groups("Lead", by_lead)
		_print_groups("Aim", by_aim)
		print("Lead 17, aim 0: n=%d median/p90 %.3f/%.3f m (%d missing)" %
			[central.size(), _percentile(central, 0.5), _percentile(central, 0.9), central_missing])
		_expect(central_missing == 0 and _percentile(central, 0.9) <= 0.10,
			"Lead 17 aim 0: first bounce p90 exceeds 10 cm or is missing")


## Print each feed subgroup with its denominator so sparse tails are visible.
func _group_error(groups: Dictionary, key: Variant, error: float) -> void:
	if not groups.has(key):
		var values: Array[float] = []
		groups[key] = values
	groups[key].append(error)


func _print_groups(label: String, groups: Dictionary) -> void:
	var keys: Array = groups.keys()
	keys.sort()
	for key: Variant in keys:
		var values: Array[float] = groups[key]
		print("  %s %s: n=%d median/p90 %.3f/%.3f m" %
			[label, key, values.size(), _percentile(values, 0.5), _percentile(values, 0.9)])


## Exercise the scoring edges independently of which shots a seeded AI selects.
func _movement_and_rules() -> void:
	var runner := Player.new()
	runner.position = Vector2(0.0, 3.0)
	runner.velocity = Vector2(4.2, 0.0)
	var ticks: int = 0
	while runner.velocity.length_squared() > 0.000001 and ticks < 50:
		runner.move(1, runner.position, false)
		ticks += 1
	print("Braking: %d ticks, %.4f m" % [ticks, runner.position.x])
	_expect(ticks == 16 and absf(runner.position.x - 0.26) < 0.015, "Braking calibration")
	var manual := Player.new()
	manual.position = Vector2(0.0, 3.0)
	manual.input({"stick_x": -1.0, "seq": 0, "shot": &"drop"}, 0)
	manual.input({"stick_x": -1.0, "seq": 0, "shot": &"drive"}, 1)
	manual.move(1, Vector2(4.0, 3.0), true)
	_expect(manual.velocity.x < 0 and manual.releases.size() == 1
		and manual.valid_release(2).shot == &"drop", "Stick takeover or sequence deduplication")
	_expect(not manual.valid_release(Player.BUFFER_TICKS).is_empty()
		and manual.valid_release(Player.BUFFER_TICKS + 1).is_empty() and manual.releases.size() == 1,
		"PA9: release query must respect the expiry boundary without changing the queue")
	var reach := Match.new()
	reach.ball.position = Vector3(3.0, 1.0, 2.3)
	reach.ball.velocity = Vector3(0, 0, 5)
	reach.players[0].position = Vector2(0, 3)
	reach.start_rally(2)
	var untouched: Match = reach.copy()
	var released: Array[Dictionary] = reach.step({0: {"seq": 0, "shot": &"lob",
		"power": 1.0, "aim_x": 1.0, "depth": 1.0}})
	untouched.step()
	_expect(not _has(released, &"hit") and reach.ball.velocity == untouched.ball.velocity
		and reach.ball.position == untouched.ball.position, "A release extended reach or changed incoming flight")
	_expect(Stroke.timing_for(14, 1.0, false) == 0.0 and Stroke.timing_for(17, 1.0, true) == 0.0
		and Stroke.timing_for(21, 1.55, false) == 0.0, "Release sweet spots")

	var scoring := Score.new()
	for n: int in range(3):
		scoring.award(0)
		scoring.award(1)
	scoring.award(0)
	_expect(scoring.games == Vector2i.ZERO, "Quick mode ended a deuce game at advantage")
	scoring.award(0)
	_expect(scoring.games.x == 1 and scoring.ends == -1 and scoring.server() == 2,
		"Quick game failed end change or service rotation")
	scoring = Score.new()
	scoring.mode = &"story"
	for n: int in range(3):
		scoring.award(0)
		scoring.award(1)
	scoring.award(1)
	_expect(scoring.games.y == 1, "Story golden point")
	_expect(scoring.points == Vector2i.ONE, "A story game did not open at 15:15")
	for n: int in range(3):
		scoring.award(1)
	_expect(scoring.finished and scoring.winner == 1, "Three points from 15:15 did not win the story match")
	var story := Match.new(&"story")
	_expect(story.score.points == Vector2i.ONE and story.score.service_box() == 1, "The story match did not open at 15:15 from the right")
	story.resume(Vector2i(1, 0))
	_expect(story.score.points == Vector2i.ONE, "A resumed story game did not open at 15:15")
	scoring = Score.new()
	scoring.mode = &"full"
	scoring.games = Vector2i(6, 6)
	scoring.service_game = 12
	_expect(scoring.server() == 0, "Tiebreak first server")
	for n: int in range(6):
		scoring.award(0)
		scoring.award(1)
	_expect(scoring.is_tiebreak() and scoring.sets == Vector2i.ZERO and scoring.server() == 1,
		"Tiebreak at six-all finished early or broke rotation")
	scoring.award(1)
	scoring.award(1)
	_expect(scoring.sets.y == 1 and scoring.games == Vector2i.ZERO and scoring.server() == 2,
		"Full set tiebreak score or next server")

	var sim := Match.new(&"quick", 1, 1, [true, true, true, true])
	_fixture(sim, Vector3(2.0, 0.04, -3.0), Vector3(0, -3, -2))
	_expect(_has(sim.step(), &"fault", &"Service box") and sim.serve_attempt == 2,
		"Wrong service box failed to grant a second serve")
	_fixture(sim, Vector3(2.0, 0.04, -3.0), Vector3(0, -3, -2))
	_expect(_has(sim.step(), &"point", &"Double fault"), "Second service fault awarded no point")
	_fixture(sim, Vector3(-2.0, 0.04, -3.0), Vector3(0, -3, -2))
	sim.touched_net = true
	sim.bounces = 1
	_expect(_has(sim.step(), &"call", &"let") and sim.serve_attempt == 1, "Legal service let")
	_fixture(sim, Vector3(4.95, 1.0, -2.0), Vector3(10, 0, 0))
	sim.bounces = 1
	_expect(_has(sim.step(), &"fault", &"Fence first"), "Serve bounced into fence was legal")
	_fixture(sim, Vector3(4.95, 1.0, -9.0), Vector3(10, 0, 0))
	sim.bounces = 1
	_expect(_has(sim.step(), &"glass") and sim.phase == &"rally", "Serve bounced into glass was illegal")
	_fixture(sim, Vector3(4.95, 1.0, -9.0), Vector3(10, 0, 0))
	sim.serving = false
	_expect(_has(sim.step(), &"point", &"Glass first"), "Direct opposing glass was legal")
	_fixture(sim, Vector3(-0.02, 1.0, -5.0), Vector3(7, 0, 0))
	sim.serving = false
	sim.players[2].position = Vector2(0.05, -5)
	sim.players[2].movement_assist = 0.0
	_expect(_has(sim.step(), &"point", &"Body contact"), "Torso contact went uncalled")


func _gameplay_correctness() -> void:
	# The same three overhead slots are in a running human's reach and above an AI's ceiling.
	for human: bool in [true, false]:
		var reach := Match.new(&"training", 42, 1, [human, false, false, false])
		reach.ball.position = Vector3(0.0, 2.36, 4.57)
		reach.players[0].position = Vector2(1.0 if human else 0.43, 4.845)
		reach.start_rally(2)
		for frame: int in range(1, 5):
			reach._flight.positions.append(reach.ball.position)
			reach._flight.velocities.append(Vector3.ZERO)
		reach._flight.contacts[5] = [{"type": &"out"}]
		reach.tick = 1
		reach._plan()
		_expect(reach.receiver == (0 if human else -1),
			"PA6: overhead planner disagrees with the human or AI contact ceiling")
		reach.players[0].position.x = 0.43
		reach.receiver = 0
		_expect(reach._return_reachable(0, reach.ball.position) == human,
			"PA6: actual overhead contact disagrees with the actor's height limit")

	for seed_value: int in [7, 31, 918]:
		var training := Match.new(&"training", seed_value, 1, [false, false, false, false])
		var moved: Match = training.copy()
		moved.players[1].position = Vector2(-80.0, -80.0)
		moved.players[3].position = Vector2(80.0, 80.0)
		for index: int in [0, 2]:
			_expect(training._ai_command(index) == moved._ai_command(index),
				"PA7: an inactive training opponent changed shot choice or aim")
		var same: bool = true
		while training.phase != &"over" and training.tick < 400000 and same:
			same = training.step() == moved.step() and training.ball.position == moved.ball.position
			moved.players[1].position = Vector2(-80.0, -80.0)
			moved.players[3].position = Vector2(80.0, 80.0)
		_expect(same and training.phase == &"over" and training.score.winner == moved.score.winner,
			"PA7: absent athletes changed a seeded training match")

	var queue := Match.new()
	queue.phase = &"point"
	queue._ready_at = 1000
	queue.players[0].input({"seq": 1, "shot": &"lob"}, 0)
	queue.tick = Player.BUFFER_TICKS - 1
	queue.step()
	_expect(queue.players[0].releases.size() == 1, "PA9: age 58 should still be ready")
	queue.step()
	_expect(queue.players[0].releases.is_empty(), "PA9: expired release survived a simulation tick")

	var sim := Match.new()
	sim.ball.position = Vector3(0.60, 1.0, 4.50)
	sim.ball.velocity = Vector3(0.0, 0.0, 8.4)
	sim.players[0].position = Vector2(0.0, 5.0)
	sim.players[0].movement_assist = 0.0
	sim.start_rally(2)
	sim.players[0].input({"seq": 1, "aim_x": -0.6, "power": 0.5}, sim.tick - 13)
	var lesson := Lesson.new()
	lesson.step = 2
	var contact: Dictionary = {}
	for event: Dictionary in sim.step({0: {"seq": 2, "aim_x": 0.8, "power": 1.0}}):
		if event.type == &"hit" and event.player == 0:
			contact = event
	_expect(contact.get("seq") == 1 and is_equal_approx(float(contact.get("aim_x", 0.0)), -0.6)
		and contact.get("power") == 0.5, "PA10: hit did not carry the oldest consumed release")
	_expect(not lesson.struck(contact.get("stroke", &"drive"), float(contact.get("timing", 0)), contact),
		"PA10: the weak first release advanced the power lesson")


func _fixture(sim: Match, position: Vector3, velocity: Vector3) -> void:
	sim.ball.position = position
	sim.ball.velocity = velocity
	sim.ball.spin = Vector3.ZERO
	sim.start_rally(0)
	sim.serving = true


func _has(events: Array[Dictionary], type: StringName, reason: StringName = &"") -> bool:
	for event: Dictionary in events:
		if event.type == type and (reason == &"" or event.get("reason") == reason):
			return true
	return false


## Check readiness, mirrored service roles (the ball is always on the server's right), contact calibration and replay during the drop.
func _service_drop() -> void:
	var sim := Match.new()
	for box: int in [1, -1]:
		for end: int in [1, -1]:
			sim.score.points.x = 0 if box == 1 else 1
			sim.score.ends = end
			sim._setup_positions()
			var receiver: int = 2 if box == 1 else 3
			_expect(sim.players[0].position.is_equal_approx(Vector2(1.94 * box * end, 7.88 * end))
				and sim.players[1].position.is_equal_approx(Vector2(-2.45 * box * end, 3.34 * end))
				and sim.players[receiver].position.is_equal_approx(Vector2(-2.52 * box * end, -8.15 * end))
				and sim.players[5 - receiver].position.is_equal_approx(Vector2(2.45 * box * end, -7.54 * end))
				and sim.ball.position.is_equal_approx(Vector3((1.94 * box + 0.52) * end, 1.22, 7.4 * end)),
				"Service roles or ball hand position failed for box %d, end %d" % [box, end])
	sim = Match.new()
	var hand: Vector3 = sim.ball.position
	for wait: int in range(120):
		sim.step()
	_expect(sim.phase == &"ready" and sim.ball.position == hand and sim.ball.velocity == Vector3.ZERO,
		"Human serve started without a release")
	var events: Array[Dictionary] = sim.step({0: {"seq": 0, "aim_x": -0.5, "power": 0.62}})
	var toss_tick: int = sim.tick
	_expect(events.size() == 1 and _has(events, &"toss") and sim.phase == &"serve"
		and sim.contact_eta(0) == 84 and sim.contact_eta(2) == -1 and not sim.is_high(0),
		"First release did not start a single 84-tick serve drop")
	sim.step()
	_expect(sim.ball.position.y < hand.y and sim.ball.velocity.y < 0.0, "Toss did not fall")
	var branch: Match = sim.copy()
	var floor_tick: int = -1
	var replay: bool = true
	var struck: Dictionary = {}
	for elapsed: int in range(2, 85):
		var ignored: Dictionary = {0: {"seq": 1, "aim_x": 1.0, "power": 1.0}} if elapsed == 30 else {}
		events = sim.step(ignored)
		replay = replay and events == branch.step() and sim.ball.position == branch.ball.position
		for event: Dictionary in events:
			if event.type == &"floor":
				floor_tick = sim.tick - toss_tick
			elif event.type == &"hit":
				struck = event
		if elapsed < 84:
			_expect(sim.phase == &"serve" and struck.is_empty() and sim.contact_eta(0) == 84 - elapsed,
				"Serve struck early or exposed an incorrect countdown")
	var contact: Vector3 = struck.get("position", Vector3.INF)
	print("Serve: floor tick %d, strike tick %d, position %s" %
		[floor_tick, int(struck.get("tick", -1)) - toss_tick, contact])
	_expect(floor_tick > 0 and floor_tick < 84 and sim.phase == &"rally"
		and int(struck.get("tick", -1)) == toss_tick + 84 and absf(contact.y - 0.60) <= 0.02
		and Vector2(contact.x, contact.z).is_equal_approx(Vector2(hand.x, hand.z)),
		"Serve struck outside the measured contact slot")
	_expect(replay and sim.players[0].releases.is_empty(), "A second release changed the drop or queued a return")
	sim.step({0: {"seq": 1}})
	_expect(sim.players[0].releases.is_empty(), "An ignored release was accepted when resent during the rally")
	var ai := Match.new(&"quick", 1, 1, [false, false, false, false])
	while ai.phase == &"ready" and ai.tick <= Match.READY_TICKS:
		events = ai.step()
	_expect(ai.phase == &"serve" and _has(events, &"toss"), "AI did not start its own service drop")
	_fixture(sim, Vector3(2.0, 0.04, -3.0), Vector3(0, -3, -2))
	sim.step()
	for elapsed: int in range(1, Match.RETRY_TICKS):
		_expect(not _has(sim.step(), &"toss") and sim.phase == &"point",
			"Second service started before the fault interval elapsed")
	events = sim.step({0: {"seq": 2}})
	_expect(sim.serve_attempt == 2 and _has(events, &"toss") and sim.contact_eta(0) == 84,
		"Second service did not start a fresh drop")


## A dead ball and moving athletes stay visible while the next service is prepared.
func _point_breaks() -> void:
	var sim := Match.new(&"quick", 7, 1, [false, false, false, false])
	sim.score.points.x = 3
	sim.players[0].velocity.x = 2.5
	_fixture(sim, Vector3(0.0, 0.04, -3.0), Vector3(0, -3, -2))
	sim.serving = false
	sim.bounces = 1
	var events: Array[Dictionary] = sim.step()
	_expect(_has(events, &"point", &"Double bounce") and sim.phase == &"point"
		and sim.score.games.x == 1 and sim.score.ends == -1 and sim.score.server() == 2,
		"Point phase did not expose the new score and service roles immediately")
	var at: Vector2 = sim.players[0].position
	var velocity: Vector2 = sim.players[0].velocity
	var ball: Vector3 = sim.ball.position
	events = sim.step()
	_expect(sim.ball.position != ball and sim.players[0].position != at
		and sim.players[0].velocity.length() < velocity.length()
		and sim.players[0].position.y > 0.0 and sim.contact_eta(0) == -1
		and sim.landing() == Vector3.INF, "Point break froze or snapped an athlete or the ball")
	var branch: Match = sim.copy()
	var same: bool = true
	var smooth: bool = true
	var bounced: bool = false
	var duration: int = 0
	for elapsed: int in range(2, Match.POINT_TICKS + 1):
		at = sim.players[0].position
		events = sim.step()
		same = same and events == branch.step() and sim.ball.position == branch.ball.position \
			and sim.players[0].position == branch.players[0].position
		# As measured: they brake, stand where they stopped, and the next point opens with them in place.
		if sim.phase == &"point":
			smooth = smooth and sim.players[0].position.distance_to(at) < (0.05 if elapsed < 60 else 0.00001)
		bounced = bounced or _has(events, &"floor")
		if elapsed < Match.POINT_TICKS and sim.phase == &"point" and not _has(events, &"point"):
			duration = elapsed
	_expect(duration == Match.POINT_TICKS - 1 and sim.phase == &"serve" and _has(events, &"toss")
		and sim.players[0].position.is_equal_approx(Vector2(-2.52, -8.15)) and smooth and same and bounced,
		"End change did not brake, stand and open in the new service formation, or copy cleanly")

	for reason: StringName in [&"let", &"Double fault"]:
		sim = Match.new(&"quick", 7, 1, [false, false, false, false])
		var is_let: bool = reason == &"let"
		_fixture(sim, Vector3(-2.0 if is_let else 2.0, 0.04, -3.0), Vector3(0, -3, -2))
		sim.serve_attempt = 2
		sim.touched_net = is_let
		sim.bounces = int(is_let)
		events = sim.step()
		_expect(_has(events, &"call" if is_let else &"point", reason) and sim.phase == &"point"
			and sim.serve_attempt == (2 if is_let else 1)
			and sim.score.points == (Vector2i.ZERO if is_let else Vector2i(0, 1)),
			"Incorrect score or attempt at the start of the %s break" % reason)
		var waiting: bool = true
		for elapsed: int in range(1, Match.RETRY_TICKS + 1):
			events = sim.step()
			if elapsed < Match.RETRY_TICKS:
				waiting = waiting and sim.phase == &"point" and not _has(events, &"toss")
		_expect(waiting and sim.phase == &"serve" and _has(events, &"toss"),
			"Incorrect %s break" % reason)
	_expect(Match.POINT_TICKS <= 120 and Match.RETRY_TICKS <= 72, "The wait between points grew past a second")
	# A tap ends a break early, but never before the player has seen the point, nor the last one.
	sim = Match.new(&"quick", 7, 1, [false, false, false, false])
	sim._point(0, &"Out of court", Vector3.ZERO)
	_expect(not sim.skip_break(), "A break could be skipped before it was seen")
	for elapsed: int in range(Match.SKIP_AFTER_TICKS):
		sim.step()
	_expect(sim.skip_break() and _has(sim.step(), &"toss"), "A tap did not open the next point")
	sim._point(0, &"Out of court", Vector3.ZERO)
	sim.score.finished = true
	for elapsed: int in range(Match.SKIP_AFTER_TICKS):
		sim.step()
	_expect(not sim.skip_break(), "The last point of a match could be skipped")
	print("Point breaks: %d ticks for a point, %d for a fault or let" % [Match.POINT_TICKS, Match.RETRY_TICKS])


## Replay the recorded power, aim and depth grid through the human release path.
## The boar (guest3d.gd): she comes only into a rally that counts for one plain point, a ball she stops costs
## nobody anything and the same server opens again, and she always goes home.
func _boar_visit() -> void:
	var idle: Match = Match.new(&"quick", 5, 1, [false, false, false, false])
	_expect(not idle.let_again() and idle.phase == &"ready", "A let was given with no ball in play")
	for golden: bool in [false, true]:
		var sim: Match = Match.new(&"quick", 5, 1, [false, false, false, false])
		var points: Vector2i = Vector2i(3, 3) if golden else Vector2i(1, 2)
		sim.score.points = points
		var server: int = sim.score.server()
		var ball: MeshInstance3D = MeshInstance3D.new()
		var boar: Guest = Guest.new(ball)
		boar.reset(5)
		for i: int in 3:
			boar.point()
		_fixture(sim, Vector3(1.0, 0.4, 3.0), Vector3(0.0, 0.0, 0.1))
		sim.rally_hits = Guest.HITS
		var news: PackedStringArray = []
		for tick: int in 120 * 20:
			boar.step(1.0 / 120.0, sim)
			if boar.news != "":
				news.append(boar.news)
			if boar.news == "take":
				_expect(sim.let_again(), "The boar's let was refused in a rally")
				_expect(sim.phase == &"point" and sim.score.points == points and sim.score.server() == server and sim.serve_attempt == 1,
					"The boar's let changed the score, the server or the serve")
			if not boar.here() and not news.is_empty():
				break
		if golden:
			_expect(news.is_empty(), "The boar came into a deciding point")
		else:
			_expect(news == PackedStringArray(["in", "take"]) and not boar.here(), "The boar's visit went %s, still here %s" % [news, boar.here()])
			for tick: int in Match.STOLEN_TICKS + 2:
				sim.step()
			_expect(sim.phase == &"ready" or sim.phase == &"serve", "No serve after the boar's let")
		boar.free()
		ball.free()


func _serve_returns() -> void:
	const TARGET: Array[float] = [78.0, 94.0, 98.0]
	var trace: Variant = _trace_json("serves")
	if trace == null:
		return
	var placement: Array[float] = []
	var flight_ticks: Array[float] = []
	var totals: Array[int] = [0, 0, 0]
	var returns: Array[int] = [0, 0, 0]
	var misses: Array[Dictionary] = [{}, {}, {}]
	var powers: Array[Dictionary] = [{}, {}, {}]
	var illegal: int = 0
	for row: Dictionary in trace:
		var level: int = int(row.d)
		var trial: Dictionary = Bench.serve_trial(row)
		var struck: Dictionary = trial.struck
		var floor_event: Dictionary = trial.floor
		var returned: bool = trial.returned
		var legal: bool = trial.legal
		var ended: bool = trial.ended
		var reason: StringName = trial.reason
		totals[level] += 1
		returns[level] += int(returned)
		var counts: Vector2i = powers[level].get(row.power, Vector2i.ZERO)
		powers[level][row.power] = counts + Vector2i(int(returned), 1)
		if not returned:
			misses[level][reason] = int(misses[level].get(reason, 0)) + 1
		if floor_event.is_empty() or not legal or not ended:
			illegal += 1
			continue
		var elapsed: int = floor_event.tick - struck.tick
		if level == 0 and row.seed == 1 and row.power == 0.62 and row.ax == 0.0 and row.depth == 0.69:
			print("Centre serve: velocity %s, spin %s, floor %s at tick %d" %
				[struck.velocity, struck.spin, floor_event.position, elapsed])
		for event: Array in row.ev:
			if event[1] == "floor":
				placement.append(Vector3(floor_event.position).distance_to(_xyz(event, 2)))
				flight_ticks.append(absf(float(elapsed) - float(event[0])))
				break
	var median: float = _percentile(placement, 0.5)
	var max_ticks: float = _percentile(flight_ticks, 1.0)
	print("Serve placement: %d/%d legal, median/p90 %.3f/%.3f m, tick median/p90/max %.0f/%.0f/%.0f" %
		[placement.size(), trace.size(), median, _percentile(placement, 0.9),
		_percentile(flight_ticks, 0.5), _percentile(flight_ticks, 0.9), max_ticks])
	_expect(not trace.is_empty() and illegal == 0 and placement.size() == trace.size(),
		"The serve grid contained %d illegal or incomplete serves or missing floor samples" % illegal)
	_expect(median <= 0.25 and max_ticks <= 3.0, "Serve placement or bounce timing missed its tolerance")
	var prior_rate: float = -1.0
	for level: int in range(3):
		var rate: float = 100.0 * returns[level] / maxf(totals[level], 1.0)
		print("Serve returns, level %d: %d/%d (%.1f%%), by power %s, misses %s" %
			[level, returns[level], totals[level], rate, powers[level], misses[level]])
		_expect(absf(rate - TARGET[level]) <= 10.0,
			"Level %d serve returns %.1f%% are outside 10 points of %.0f%%" % [level, rate, TARGET[level]])
		_expect(rate > prior_rate, "Serve return rate did not increase at level %d" % level)
		prior_rate = rate


## Rivals miss a serve now and then, in both ways a person does, less often at a higher level and
## less often on the second try. The court's own rules call the fault.
func _missed_serves() -> void:
	const AIProfile := preload("res://scripts/padel3d/ai_profile.gd")
	var prior: float = 1.0
	for level: int in range(3):
		var rates: Array[float] = []
		var reasons: Dictionary = {}
		for attempt: int in [1, 2]:
			var faults: int = 0
			for trial: int in range(300):
				var sim := Match.new(&"quick", 7919 * trial + 17 * level + attempt, level)
				sim.score.service_game = 1
				sim.score.points.x = trial % 2
				sim.serve_attempt = attempt
				sim._setup_positions()
				sim.ball.position.y = 0.60
				sim._launch_point({})
				for wait: int in range(200):
					var events: Array[Dictionary] = sim.step()
					if sim.phase == &"point":
						for event: Dictionary in events:
							if event.type == &"fault":
								faults += 1
								reasons[event.reason] = int(reasons.get(event.reason, 0)) + 1
						break
					if sim.bounces > 0:
						break
			rates.append(faults / 300.0)
		var profile: Dictionary = AIProfile.RIVALS[level]
		print("Missed serves, level %d: first %.1f%%, second %.1f%%, %s" % [level, 100.0 * rates[0], 100.0 * rates[1], reasons])
		_expect(absf(rates[0] - float(profile.first_fault)) <= 0.06 and absf(rates[1] - float(profile.second_fault)) <= 0.04,
			"Level %d serves are not missed as often as the profile says" % level)
		_expect(rates[0] < prior and rates[1] < rates[0], "Level %d misses more serves than the one below, or more on the second try" % level)
		_expect(reasons.has(&"Net") and reasons.has(&"Service box"), "Level %d misses its serves in one way only: %s" % [level, reasons])
		prior = rates[0]


## The flame fills on clean hits only, is spent by one PETARDA that flies faster than the same stroke, and
## is not there at all when it is off; a pair of the cup changes what it is asked to and no more.
func _power_and_pairs() -> void:
	const Power := preload("res://scripts/padel_power.gd")
	const Pairs := preload("res://scripts/padel_pairs.gd")
	const Hand := preload("res://tools/padel3d_bench_input.gd")
	_expect(Power.fill(0.5, 0.9, Stroke.CLEAN, true, true) == 0.5, "a late ball filled the flame")
	_expect(Power.fill(0.0, 0.05, Stroke.CLEAN, false, false) > Power.fill(0.0, Stroke.CLEAN * 0.9, Stroke.CLEAN, false, false),
		"a sweet hit fills no more than a clean one")
	_expect(Power.fill(0.95, 0.0, Stroke.CLEAN, true, true) == 1.0, "the flame runs over")
	var fired: int = 0
	var fastest := [0.0, 0.0]
	for on: bool in [true, false]:
		for seed_value: int in [3, 11, 27]:
			var sim := Match.new(&"quick", seed_value, 1, [true, false, false, false])
			sim.power_on = on
			var hand := Hand.new("timed", seed_value)
			while sim.phase != &"over" and sim.tick < 60000:
				var before: Array[float] = sim.bars.duplicate()
				for event: Dictionary in sim.step(hand.next(sim)):
					if event.type != &"hit":
						continue
					var team: int = int(event.player) / 2
					var speed: float = (event.velocity as Vector3).length()
					if event.get("petarda", false):
						fired += 1
						_expect(on and Power.ready(before[team]) and sim.bars[team] == 0.0, "a PETARDA without a full flame, or one that left it full")
						_expect(event.stroke in Match.PETARDA_KINDS, "a %s was a PETARDA" % event.stroke)
						fastest[0] = maxf(fastest[0], speed)
					elif event.player == 0:
						fastest[1] = maxf(fastest[1], speed)
			_expect(on or sim.bars == ([0.0, 0.0] as Array[float]), "the flame filled while it was off")
	_expect(fired >= 6, "only %d PETARDA in three matches" % fired)
	_expect(fastest[0] > fastest[1], "a PETARDA (%.1f m/s) is no faster than a hit (%.1f)" % fastest)
	var base := Match.new(&"quick", 3, 1, [true, false, false, false])
	for index: int in Pairs.PAIRS.size():
		var sim := Match.new(&"quick", 3, 1, [true, false, false, false])
		sim.set_rivals(Pairs.pair(index).d3)
		_expect(sim._profiles[1] == base._profiles[1], "%s changed your partner" % Pairs.pair(index).id)
		for key: String in Pairs.pair(index).d3.profile:
			_expect(is_equal_approx(sim._profiles[2][key], base._profiles[2][key] * Pairs.pair(index).d3.profile[key]), "%s lost its %s" % [Pairs.pair(index).id, key])
	_expect(Pairs.after({}, true) == {"round": 1, "titles": 0} and Pairs.after({"round": 3}, false) == {"round": 3, "titles": 0}
		and Pairs.after({"round": Pairs.FINAL, "titles": 2}, true) == {"round": 0, "titles": 3}, "the cup counts its rounds wrong")


func _presentation_predictions() -> void:
	for height: float in [1.0, 2.0]:
		var sim := Match.new(&"quick", 7, 1, [true, true, true, true])
		sim.players[0].position = Vector2(0.0, 4.0)
		for player: Player in sim.players:
			player.movement_assist = 0.0
		sim.ball.position = Vector3(0.60 if height < 1.55 else 0.29, height, 2.8)
		sim.ball.velocity = Vector3(0, 0, 8)
		sim.start_rally(2)
		var untouched: Match = sim.copy()
		var eta: int = sim.contact_eta(0)
		var high: bool = sim.is_high(0)
		var forecast: Vector3 = sim.landing()
		var pass_through: Ball = sim.ball.copy()
		var floor: Vector3 = Vector3.INF
		for frame: int in range(90):
			for event: Dictionary in pass_through.advance(sim.seed_value):
				if event.type == &"floor":
					floor = event.position
					break
			if floor.is_finite():
				break
		var hit: int = -1
		var unchanged: bool = sim.tick == 0 and sim.ball.position == untouched.ball.position \
			and sim.players[0].position == untouched.players[0].position
		_expect(sim.contact_eta(2) == -1 and sim.contact_eta(-1) == -1, "Forecast projected an ineligible return")
		for frame: int in range(1, 50):
			var input: Dictionary = {0: {"seq": 0}} if frame == 1 else {}
			var events: Array[Dictionary] = sim.step(input)
			unchanged = unchanged and events == untouched.step(input) and sim.ball.position == untouched.ball.position
			if _has(events, &"hit"):
				hit = frame
				break
		_expect(eta == hit and eta > 0 and high == (height >= 1.55)
			and floor.is_finite() and forecast.is_equal_approx(floor) and unchanged,
			"Presentation prediction disagrees with live flight or changed live state")
		print("Prediction %.1f m start: contact %d ticks, high %s, landing %s" % [height, eta, high, forecast])
	var idle := Match.new()
	_expect(idle.landing() == Vector3.INF and idle.contact_eta(0) == -1 and not idle.is_high(0),
		"Idle match has a ghost trajectory")
	idle.ball.position = Vector3(0, 0.4, -0.15)
	idle.ball.velocity = Vector3(0, 0, 15)
	idle.start_rally(2)
	_expect(idle.landing() == Vector3.INF and idle.contact_eta(0) == -1,
		"Prediction continued through a terminal net contact")
	idle.ball.position = Vector3(4.95, 0.90, -8.8)
	idle.ball.velocity = Vector3(10, -1, -0.5)
	idle.start_rally(0, 1)
	var after_glass: Vector3 = idle.landing()
	_expect(after_glass.is_finite() and after_glass.z < 0.0 and after_glass.x < 4.8,
		"Landing forecast did not follow a legal glass rebound")


## The match `_forecast_and_cost` plays, afresh: the Callable plays one frame and returns its µs.
func _cost_match(level: int) -> Callable:
	var sim := Match.new(&"full", 7, level)
	# A captured int would stay the closure's own copy; an array is shared.
	var sequence: Array[int] = [0]
	return func(frame: int) -> int:
		if frame % 36 == 0 or (sim.phase == &"ready" and sim.score.server() == 0):
			sequence[0] += 1
		var command: Dictionary = {0: {"seq": sequence[0], "shot": &"drive", "power": 0.62, "depth": 0.69}}
		var start: int = Time.get_ticks_usec()
		sim.step(command)
		sim.contact_eta(0)
		sim.landing()
		return Time.get_ticks_usec() - start


## Measure the step and HUD queries together and compare against an unqueried
## branch. Keep a release buffered independently of the ETA being validated.
func _forecast_and_cost() -> void:
	var errors: Array[float] = []
	var missing: int = 0
	var at_sixty: int = 0
	for level: int in range(3):
		var sim := Match.new(&"full", 7, level)
		var unqueried: Match = sim.copy()
		var sequence: int = 0
		var flight_start: int = 0
		var offers: PackedInt32Array = []
		var same: bool = true
		var copied_in_flight: bool = false
		for frame: int in range(16000):
			# Send the next serve promptly and refresh the buffer at a fixed cadence.
			if frame % 36 == 0 or (sim.phase == &"ready" and sim.score.server() == 0):
				sequence += 1
			var command: Dictionary = {0: {"seq": sequence, "shot": &"drive", "power": 0.62, "depth": 0.69}}
			var events: Array[Dictionary] = sim.step(command)
			var eta: int = sim.contact_eta(0)
			var mark: Vector3 = sim.landing()
			# Vary the number of reads without giving the replay branch any reads.
			if frame % 3 == 0:
				same = same and sim.landing() == mark and sim.contact_eta(0) == eta
				sim.is_high(0)
			same = same and events == unqueried.step(command) and sim.phase == unqueried.phase \
				and sim.ball.position == unqueried.ball.position and sim.score.points == unqueried.score.points
			for index: int in range(4):
				same = same and sim.players[index].position == unqueried.players[index].position
			if not copied_in_flight and sim.phase == &"rally" and eta >= 0:
				unqueried = unqueried.copy()
				copied_in_flight = true
			for event: Dictionary in events:
				if event.type != &"hit":
					continue
				if event.player == 0 and event.stroke != &"serve":
					var first: int = maxi(6, sim.tick - flight_start - 60)
					for elapsed: int in range(first, offers.size()):
						var expected: int = sim.tick - flight_start - elapsed
						if expected == 60:
							at_sixty += 1
						if offers[elapsed] < 0:
							missing += 1
						else:
							errors.append(absf(float(offers[elapsed] - expected)))
				flight_start = sim.tick
				offers.clear()
			if sim.phase == &"rally":
				offers.append(eta)
			if sim.phase == &"over":
				break
		var cost := Yardstick.new().measure("Level %d combined step, ETA and landing" % level,
			_cost_match.bind(level), 16000, INF, COST_YARDS)
		print("Combined cost: " + cost.text)
		_expect(cost.fault == "", cost.fault)
		_expect(same, "Level %d diverged when one replay branch queried the forecast" % level)
	var worst: float = 0.0 if errors.is_empty() else errors.max()
	print("Forecast: %d samples, %d from 60 ticks, %d missing, max error %.0f ticks" %
		[errors.size(), at_sixty, missing, worst])
	_expect(at_sixty >= 10 and missing == 0 and worst <= 2.0,
		"Contact ETA did not stay within two ticks from 60 ticks out")


## Branch with a queued release and compare events, state, RNG-dependent play and scoring.
func _replay() -> void:
	var original := Match.new(&"quick", 1992, 2)
	original.players[0].input({"seq": 1, "shot": &"drive"}, original.tick)
	var clone: Match = original.copy()
	var fresh := Match.new(&"quick", 1992, 2)
	fresh.players[0].input({"seq": 1, "shot": &"drive"}, fresh.tick)
	var same: bool = fresh.ball.position == original.ball.position and fresh.players[0].releases == original.players[0].releases
	clone.players[0].releases[0].power = 0.1
	_expect(original.players[0].releases[0].power != 0.1, "Replay branch shares the release dictionary")
	clone = original.copy()
	for index: int in range(4000):
		var input: Dictionary = {}
		if index % 20 == 0:
			input[0] = {"seq": index / 20 + 2, "shot": &"drive", "power": 0.62, "aim_x": -0.4,
				"stick_x": sin(index * 0.01) if index % 200 < 20 else 0.0}
		if original.step(input) != clone.step(input) or original.ball.position != clone.ball.position 				or original.ball.velocity != clone.ball.velocity or original.ball.spin != clone.ball.spin 				or original.score.points != clone.score.points or original.score.games != clone.score.games:
			same = false
			break
		for player: int in range(4):
			if original.players[player].position != clone.players[player].position 					or original.players[player].effort != clone.players[player].effort:
				same = false
	_expect(same, "Replay branch diverged under identical timed inputs")
	print("Replay: ", "identical" if same else "diverged")


## Bench matches at their normal entry point and report AI-only distributions by level.
func _matches() -> void:
	var baseline: Variant = _trace_json("baseline")
	for mode: StringName in Score.MODES:
		var sim := Match.new(mode, 23, 1, [false, false, false, false])
		var finite: bool = true
		var start: int = Time.get_ticks_usec()
		while sim.phase != &"over" and sim.tick < 450000 and finite:
			sim.step()
			finite = sim.ball.position.is_finite() and sim.ball.velocity.is_finite() and sim.ball.spin.is_finite()
		print("Mode %s: ticks %d winner %d games %s sets %s feeds %d, %.2f us/tick" %
			[mode, sim.tick, sim.score.winner, sim.score.games, sim.score.sets, sim.practice_feeds,
			float(Time.get_ticks_usec() - start) / maxf(sim.tick, 1.0)])
		_expect(finite and sim.phase == &"over" and _legal_finish(sim),
			"%s did not end legally" % mode)

	var prior_mean: float = 0.0
	for level: int in range(3):
		var samples: Array[float] = []
		var reasons: Dictionary = {}
		var total: int = 0
		var near: int = 0
		var first_faults: int = 0
		var lets: int = 0
		var double_faults: int = 0
		var met: Dictionary = {&"glass": 0, &"air": 0, &"all": 0, &"lobs": 0, &"lobs_air": 0, &"ticks": 0}
		for seed_value: int in range(1, 61):
			if samples.size() >= 400:
				break
			var sim := Match.new(&"quick", seed_value, level, [false, false, false, false])
			var last: Dictionary = {}
			var bounced: bool = false
			var off_glass: bool = false
			while sim.phase != &"over" and sim.tick < 150000:
				for event: Dictionary in sim.step():
					match event.type:
						&"floor":
							bounced = true
						&"glass", &"fence":
							off_glass = bounced
						&"point":
							last = {}
						&"hit":
							if not last.is_empty():
								met.all += 1
								met.ticks += sim.tick - int(last.tick)
								met.glass += int(off_glass)
								met.air += int(not bounced)
								met.lobs += int(last.stroke == &"lob")
								met.lobs_air += int(last.stroke == &"lob" and not bounced)
							last = {"tick": sim.tick, "stroke": event.stroke}
							bounced = false
							off_glass = false
					if event.type == &"fault" and event.attempt == 1:
						first_faults += 1
					elif event.type == &"call" and event.reason == &"let":
						lets += 1
					if event.type == &"point":
						if event.reason == &"Double fault":
							double_faults += 1
						total += int(event.hits)
						samples.append(float(event.hits))
						reasons[event.reason] = int(reasons.get(event.reason, 0)) + 1
						if event.team == 0:
							near += 1
		var count: int = samples.size()
		var per_hundred: float = 100.0 / maxf(count, 1.0)
		var mean: float = float(total) / maxf(count, 1.0)
		var p90: float = _percentile(samples, 0.9)
		var double_bounce: float = float(reasons.get(&"Double bounce", 0)) * per_hundred
		var error_reasons: int = 0
		for reason: StringName in AI_ERROR_REASONS:
			error_reasons += int(reasons.has(reason))
		print("AI %d n=%d mean %.3f p50 %.0f p90 %.0f near %.1f%% reasons %s" %
			[level, count, mean, _percentile(samples, 0.5), _percentile(samples, 0.9),
			near * 100.0 / maxf(count, 1.0), _shares(reasons, count)])
		var glass: float = float(met.glass) / met.all
		var air: float = float(met.air) / met.all
		var lobs: float = float(met.lobs_air) / met.lobs
		var gap: float = met.ticks * Ball.TICK / met.all
		print("  met off the glass %.1f%% (%.1f%%), in the air %.1f%% (%.1f%%), lobs in the air %.0f%% (%.0f%%), %.2f s a hit (%.2f)" %
			[glass * 100.0, PLAY[level][0] * 100.0, air * 100.0, PLAY[level][1] * 100.0, lobs * 100.0, PLAY[level][2] * 100.0, gap, PLAY[level][3]])
		_expect(absf(glass - PLAY[level][0]) <= 0.11 and absf(air - PLAY[level][1]) <= 0.08 and lobs >= 0.65
			and absf(gap - PLAY[level][3]) <= 0.22, "AI level %d does not play the original's pattern (glass, air, lobs, pace)" % level)
		print("  serve per 100 points: %.1f first faults, %.1f lets, %.1f double faults" %
			[first_faults * per_hundred, lets * per_hundred, double_faults * per_hundred])
		_expect(count >= 30, "AI level %d produced only %d rallies" % [level, count])
		_expect(mean > prior_mean, "Mean rally length did not increase at level %d" % level)
		prior_mean = mean
		_expect(absf(double_bounce - REFERENCE_DOUBLE_BOUNCE[level]) <= 6.0,
			"AI level %d double bounce %.1f%% is more than 6 points from %.1f%%" %
			[level, double_bounce, REFERENCE_DOUBLE_BOUNCE[level]])
		_expect(error_reasons >= 3, "AI level %d produced only %d distinct court errors" % [level, error_reasons])
		if level == 2:
			_expect(absf(p90 - 17.0) <= 4.0, "AI level 2 p90 %.0f is more than 4 hits from 17" % p90)
		if baseline != null:
			var ai: Dictionary = baseline["%da" % level]
			var clean: Dictionary = baseline["%dh" % level]
			print("  baseline AI mean %.3f p50 %s p90 %s near %.1f%% reasons %s" %
				[ai.meanHits, ai.p50, ai.p90, ai.nearWins * 100.0, _shares(ai.why, int(ai.rallies))])
			print("  baseline clean hand mean %.3f p50 %s p90 %s near %.1f%% reasons %s" %
				[clean.meanHits, clean.p50, clean.p90, clean.nearWins * 100.0,
				_shares(clean.why, int(clean.rallies))])
			_expect(absf(mean / float(ai.meanHits) - 1.0) <= 0.20,
				"AI level %d mean %.3f exceeds 20%% deviation from %.3f" % [level, mean, ai.meanHits])


func _shares(reasons: Dictionary, count: int) -> String:
	var keys: Array = reasons.keys()
	keys.sort()
	var shares: PackedStringArray = []
	for key: StringName in keys:
		shares.append("%s %.1f%%" % [key, float(reasons[key]) * 100.0 / maxf(count, 1.0)])
	return ", ".join(shares)


func _legal_finish(sim: Match) -> bool:
	var score: Score = sim.score
	if score.mode == &"practice":
		return sim.practice_feeds == Match.PRACTICE_FEEDS and score.winner == -1
	if score.winner < 0 or score.winner > 1:
		return false
	var team: int = score.winner
	if score.mode == &"tiebreak":
		return score.points[team] >= 7 and score.points[team] - score.points[1 - team] >= 2
	if score.mode == &"full":
		return score.sets[team] == 2 and score.sets_played.size() == score.sets.x + score.sets.y
	return score.games[team] == (2 if score.mode == &"story" else 3)


## High-speed broad coverage including seams, the net, exposed edges and high exits.
## A steady hand (each ball released 17 ticks early) must get the original's long rallies: 10.9, 16.4
## and 18.6 hits. Ours are still about a quarter shorter; the floor keeps them from shrinking again.
func _with_a_person() -> void:
	for level: int in range(3):
		var hits: int = 0
		var points: int = 0
		for seed_value: int in range(1, 13):
			var sim := Match.new(&"quick", seed_value, level)
			var hand := Bench.new("steady", seed_value)
			while sim.phase != &"over" and sim.tick < 400000:
				for event: Dictionary in sim.step(hand.next(sim)):
					if event.type == &"point":
						points += 1
						hits += Bench.point_hits(event).x
		var mean: float = float(hits) / points
		print("With a person, level %d: %d points, %.1f hits a rally (%.1f)" % [level, points, mean, [10.9, 16.4, 18.6][level]])
		_expect(mean >= [6.5, 9.5, 11.5][level], "Rallies with a person are too short at level %d: %.1f" % [level, mean])


## The ball meets the side walls exactly where the court draws them: glass, mesh, or nothing above.
func _walls_as_drawn() -> void:
	const Court := preload("res://scripts/padel3d/court.gd")
	var from: float = Court.HALF_L
	for part: Array in Court.SIDE:
		var z: float = (from + float(part[0])) * 0.5
		for y: float in [0.5, 1.5, 2.5, 3.5, 4.5]:
			var drawn: StringName = &"" if y > float(part[2]) else (&"glass" if y < float(part[1]) else &"fence")
			var met: Dictionary = Ball._wall(Vector3(4.9, y, z), Vector3(0.2, 0.0, 0.0), 0)
			_expect(StringName(met.get("type", &"")) == drawn, "Side wall at z %.1f, height %.1f: drawn '%s', the ball meets '%s'" % [z, y, drawn, met.get("type", &"")])
		from = part[0]


func _soak() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 225049
	var unreported: int = 0
	var invalid: int = 0
	var steps: int = 0
	var exits: int = 0
	var max_contacts: int = 0
	var start: int = Time.get_ticks_usec()
	var ball := Ball.new()
	for launch: int in range(20000):
		ball.escaped = false
		ball.position = Vector3(rng.randf_range(-4.965, 4.965), rng.randf_range(0.034, 4.7),
			rng.randf_range(-9.965, 9.965))
		ball.velocity = Vector3(rng.randf_range(-55, 55), rng.randf_range(-22, 18), rng.randf_range(-55, 55))
		ball.spin = Vector3(rng.randf_range(-550, 550), rng.randf_range(-550, 550), rng.randf_range(-550, 550))
		for duration: int in range(96):
			var contacts: Array[Dictionary] = ball.advance(launch)
			steps += 1
			max_contacts = maxi(max_contacts, contacts.size())
			if not ball.position.is_finite() or not ball.velocity.is_finite() or not ball.spin.is_finite():
				invalid += 1
				break
			if _has(contacts, &"out"):
				exits += 1
				break
			if absf(ball.position.x) > Ball.HALF_WIDTH + Ball.RADIUS or 					absf(ball.position.z) > Ball.HALF_LENGTH + Ball.RADIUS or ball.position.y < Ball.RADIUS - 0.002:
				unreported += 1
				break
	print("Soak: 20000 launches, %d ticks, %d exits, %d unreported, %d nonfinite, %d max contacts, %.2f us/tick" %
		[steps, exits, unreported, invalid, max_contacts, float(Time.get_ticks_usec() - start) / steps])
	_expect(unreported == 0 and invalid == 0, "Ball soak found unreported exits or nonfinite state")
