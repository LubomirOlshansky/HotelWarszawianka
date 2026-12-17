## Run the standalone deterministic simulation checks without loading the game.
extends SceneTree

const Match := preload("res://scripts/padel3d/match_sim.gd")
const Score := preload("res://scripts/padel3d/score.gd")
const Player := preload("res://scripts/padel3d/player.gd")
const Stroke := preload("res://scripts/padel3d/stroke.gd")
const Ball := preload("res://scripts/padel3d/ball.gd")
const TRACES: String = "../build/padel3d-ref/traces/"
var failures: PackedStringArray = []


func _initialize() -> void:
	_flights()
	_strikes("feeds")
	_strikes("rallies")
	_movement_and_rules()
	_replay()
	_matches()
	_soak()
	for failure: String in failures:
		printerr(failure)
	if failures.is_empty():
		print("padel3d sim: OK")
	quit(0 if failures.is_empty() else 1)


func _expect(condition: bool, failure: String) -> void:
	if not condition:
		failures.append(failure)


func _trace_json(filename: String) -> Variant:
	var path: String = ProjectSettings.globalize_path("res://" + TRACES + filename + ".json")
	if not FileAccess.file_exists(path):
		print("SKIP ", filename, " (trace absent)")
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
		print("Lead 17, aim 0: n=%d median/p90 %.3f/%.3f m (%d missing)" %
			[central.size(), _percentile(central, 0.5), _percentile(central, 0.9), central_missing])
		_expect(central_missing == 0 and _percentile(central, 0.9) <= 0.10,
			"Lead 17 aim 0: first bounce p90 exceeds 10 cm or is missing")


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
		and manual.next_release(2).shot == &"drop", "Stick takeover or sequence deduplication")
	_expect(manual.next_release(Player.BUFFER_TICKS + 1).is_empty(), "Release buffer did not expire")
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


## Branch with a queued release and compare events, state, RNG-dependent play and scoring.
func _replay() -> void:
	var original := Match.new(&"quick", 1992, 2)
	original.step({0: {"seq": 1, "shot": &"drive"}})
	var clone: Match = original.copy()
	var fresh := Match.new(&"quick", 1992, 2)
	fresh.step({0: {"seq": 1, "shot": &"drive"}})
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
		while not sim.score.finished and sim.tick < 250000 and finite:
			sim.step()
			finite = sim.ball.position.is_finite() and sim.ball.velocity.is_finite() and sim.ball.spin.is_finite()
		print("Mode %s: ticks %d winner %d games %s sets %s feeds %d, %.2f us/tick" %
			[mode, sim.tick, sim.score.winner, sim.score.games, sim.score.sets, sim.practice_feeds,
			float(Time.get_ticks_usec() - start) / maxf(sim.tick, 1.0)])
		_expect(finite and sim.phase == &"over" and _legal_finish(sim),
			"%s did not end legally" % mode)

	for level: int in range(3):
		var samples: Array[float] = []
		var reasons: Dictionary = {}
		var total: int = 0
		var near: int = 0
		for seed_value: int in range(1, 13):
			if samples.size() >= 96:
				break
			var sim := Match.new(&"quick", seed_value, level, [false, false, false, false])
			while not sim.score.finished and sim.tick < 150000:
				for event: Dictionary in sim.step():
					if event.type == &"point":
						total += int(event.hits)
						samples.append(float(event.hits))
						reasons[event.reason] = int(reasons.get(event.reason, 0)) + 1
						if event.team == 0:
							near += 1
		var count: int = samples.size()
		var mean: float = float(total) / maxf(count, 1.0)
		print("AI %d n=%d mean %.3f p50 %.0f p90 %.0f near %.1f%% reasons %s" %
			[level, count, mean, _percentile(samples, 0.5), _percentile(samples, 0.9),
			near * 100.0 / maxf(count, 1.0), _shares(reasons, count)])
		_expect(count >= 30, "AI level %d produced only %d rallies" % [level, count])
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
