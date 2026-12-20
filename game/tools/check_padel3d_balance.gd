## Competitive simulator benchmark. Fast mode plays one scored point per seed.
## --extended finishes every started match. --gate-comfortable also enforces the post-tuning AI target.
extends SceneTree

const Match := preload("res://scripts/padel3d/match_sim.gd")
const Bench := preload("res://tools/padel3d_bench_input.gd")
const Stats := preload("res://tools/padel3d_balance_stats.gd")
const MODES := [&"quick", &"story"]
const POLICIES := ["bots", "steady", "timed", "casual", "aggressive"]
const LEVELS := ["Club", "Tour", "Elite"]
const TICK_CAP: int = 400000
const CELL_ARG := "--balance-cell="
const CELL_RESULT := "balance cell "
const COMFORTABLE_AI_MISS_LIMIT: float = 0.01
const SEED_VERSION: int = 1
const SEEDS: Array[int] = [
	1304797486, 192787458, 1149745061, 2049454160, 204016648, 622763151, 2146365482, 830877061,
	1195197034, 631001812, 486207006, 1210339744, 759582540, 1300243243, 1916453168, 33370286,
	1294980868, 350533080, 1164433271, 51911614, 1563111569, 662453775, 2140603056, 504822835,
	385825041, 2076561039, 2090430923, 1590799202, 1017558149, 1175096072, 1701055350, 546834989,
	491865360, 363723191, 1042941936, 157191929, 531847218, 266434824, 1553286872, 2076734097,
	1176565776, 1916909600, 501582575, 488507766, 1993855757, 1708764412, 280107173, 56628381,
	89414877, 540184255, 1070019380, 149689292, 424490131, 116778452, 1422239072, 1999145329,
	1484849753, 291120736, 1911748501, 551889796, 1614507027, 69947998, 1920831732, 789326873,
	558028276, 433885073, 693809105, 329820085, 995341931, 1688612428, 25619854, 1183738221,
	1182884966, 959515756, 1559308997, 513415693, 1668190290, 957469043, 1886450590, 1907064416,
	206876953, 237155297, 650019721, 1806761218, 249182252, 380075097, 1700720889, 1005643280,
	594410189, 646618721, 1002977231, 57515777, 490852117, 925808694, 2123538798, 297916033,
]

var failed: bool = false
var _result_lock := Mutex.new()


func _initialize() -> void:
	var start: int = Time.get_ticks_usec()
	var args: PackedStringArray = OS.get_cmdline_user_args()
	for arg: String in args:
		if arg.begins_with(CELL_ARG):
			_run_worker(arg.trim_prefix(CELL_ARG))
			return
	var gate_comfortable: bool = "--gate-comfortable" in args
	var extended: bool = "--extended" in args or gate_comfortable
	var serves: Array = _serve_grid()
	_check_replay()
	if failed:
		quit(1)
		return
	var matrix: Array[Dictionary] = []
	matrix.resize(MODES.size() * LEVELS.size() * POLICIES.size())
	if extended:
		# Separate engine processes avoid shared GDScript runtime contention between simulations.
		var group: int = WorkerThreadPool.add_group_task(_run_subprocess.bind(matrix), matrix.size(), 4, true)
		WorkerThreadPool.wait_for_group_task_completion(group)
	else:
		for index: int in range(matrix.size()):
			matrix[index] = _matrix_cell(index, false)
			if failed:
				break
	if failed:
		quit(1)
		return
	if gate_comfortable:
		for row: Dictionary in matrix:
			_check_comfortable(row)
	var assistance: Array[Dictionary] = []
	for level: int in range(3):
		for assist: float in [0.0, 0.5, 1.0]:
			assistance.append(_cell(&"quick", level, "timed", assist, false))
	var summary: Dictionary = {"schema": 1, "seed_version": SEED_VERSION, "seed_list": SEEDS,
		"extended": extended, "seconds": (Time.get_ticks_usec() - start) / 1000000.0,
		"matrix": matrix, "assistance": assistance, "serves_by_aim": serves}
	print("balance summary ", JSON.stringify(summary))
	if not failed:
		print("padel3d balance: OK (%.2f s)" % summary.seconds)
	quit(int(failed))


func _new_match(mode: StringName, seed_value: int, level: int, policy: String) -> Match:
	return Match.new(mode, seed_value, level, [policy != "bots", false, false, false])


func _matrix_cell(index: int, extended: bool) -> Dictionary:
	var policy: String = POLICIES[index % POLICIES.size()]
	var level: int = (index / POLICIES.size()) % LEVELS.size()
	var mode: StringName = MODES[index / (POLICIES.size() * LEVELS.size())]
	return _cell(mode, level, policy, 1.0, extended)


func _run_worker(index_arg: String) -> void:
	var index: int = index_arg.to_int()
	if not index_arg.is_valid_int() or index < 0 or index >= MODES.size() * LEVELS.size() * POLICIES.size():
		_fail("Invalid matrix cell " + index_arg)
	else:
		print(CELL_RESULT, JSON.stringify(_matrix_cell(index, true)))
	quit(int(failed))


func _run_subprocess(index: int, matrix: Array[Dictionary]) -> void:
	var output: Array = []
	var log_file: String = "user://logs/padel-balance-%d-%d.log" % [OS.get_process_id(), index]
	var args := PackedStringArray(["--headless", "--path", ProjectSettings.globalize_path("res://"),
		"--quit-after", "12000", "--log-file", log_file,
		"--script", "res://tools/check_padel3d_balance.gd", "--", "--nosave", CELL_ARG + str(index)])
	var exit_code: int = OS.execute(OS.get_executable_path(), args, output, true)
	var result: Dictionary = {}
	if exit_code == 0 and not output.is_empty():
		for line: String in String(output[0]).split("\n", false):
			if line.begins_with(CELL_RESULT):
				var parsed: Variant = JSON.parse_string(line.trim_prefix(CELL_RESULT))
				if parsed is Dictionary:
					result = parsed
				break
	if result.is_empty():
		_fail("Extended cell %d exited %d: %s" % [index, exit_code, "\n".join(output)])
		return
	_result_lock.lock()
	matrix[index] = result
	_result_lock.unlock()
	print(CELL_RESULT, JSON.stringify(result))


func _cell(mode: StringName, level: int, policy: String, assist: float, extended: bool) -> Dictionary:
	var stats := Stats.new(policy != "bots")
	var seeds_used: int = 0
	var raw_tally := Vector2i.ZERO
	var raw_points: int = 0
	var fast_seeds: int = 12 if policy in ["bots", "steady"] else 1
	var start: int = Time.get_ticks_usec()
	for seed_value: int in SEEDS:
		var sim := _new_match(mode, seed_value, level, policy)
		if not extended and mode == &"story":
			# Exercise a deciding golden point in the one-point smoke sample.
			sim.resume(Vector2i(1, 1))
			sim.score.points = Vector2i(3, 3)
		var hand := Bench.new(policy, seed_value, assist)
		sim.diagnostics = stats
		seeds_used += 1
		var points: int = 0
		while sim.phase != &"over" and sim.tick < TICK_CAP and (extended or points == 0):
			for event: Dictionary in sim.step(hand.next(sim)):
				stats.take(sim, event)
				if event.type == &"point":
					raw_tally += Vector2i(int(event.hits), int(event.team == 0))
					points += 1
			if not _finite(sim):
				_fail("%s/%s/%s seed %d produced non-finite state at tick %d" %
					[mode, LEVELS[level], policy, seed_value, sim.tick])
				return {}
		var winner: int = sim.score.winner
		var legal_finish: bool = sim.phase == &"over" and winner in [0, 1] and sim.score.finished \
			and sim.score.games[winner] == (2 if mode == &"story" else 3)
		var golden_finished: bool = not extended and mode == &"story" and sim.score.finished and winner in [0, 1]
		if points < 1 or (extended and not legal_finish) or (not extended and mode == &"story" and not golden_finished):
			_fail("%s/%s/%s seed %d did not finish legally at tick %d" %
				[mode, LEVELS[level], policy, seed_value, sim.tick])
			return {}
		if legal_finish:
			stats.matches += 1
			stats.near_matches += int(winner == 0)
		stats.total_ticks += sim.tick
		raw_points += points
		if (extended and stats.samples.size() >= 1000) or (not extended and seeds_used >= fast_seeds):
			break
	if not _same_tally(stats, raw_tally, raw_points):
		_fail("Balance tally disagrees with the raw point events")
	if extended and stats.samples.size() < 1000:
		_fail("%s/%s/%s ran out of seeds before 1000 points" % [mode, LEVELS[level], policy])
	stats.sim_usec = Time.get_ticks_usec() - start
	var result: Dictionary = stats.summary()
	result.merge({"mode": mode, "policy": policy, "level": LEVELS[level],
		"movement_assist": assist, "seeds_used": seeds_used})
	return result


func _same_tally(stats: Stats, tally: Vector2i, points: int) -> bool:
	var classified: int = 0
	for count: int in stats.endings.values():
		classified += count
	var hits: int = 0
	for count: int in stats.samples:
		hits += count
	return classified == points and stats.samples.size() == points and Vector2i(hits, stats.near_points) == tally


func _finite(sim: Match) -> bool:
	if not sim.ball.position.is_finite() or not sim.ball.velocity.is_finite() or not sim.ball.spin.is_finite():
		return false
	for athlete in sim.players:
		if not athlete.position.is_finite() or not athlete.velocity.is_finite() or not is_finite(athlete.effort):
			return false
	return true


func _serve_grid() -> Array:
	var trace: Variant = JSON.parse_string(FileAccess.get_file_as_string(Bench.TRACES + "serves.json"))
	var levels: Array = [{}, {}, {}]
	if not trace is Array or trace.size() != 648:
		_fail("Expected all 648 recorded serves")
		return levels
	for row: Dictionary in trace:
		var trial: Dictionary = Bench.serve_trial(row)
		if not trial.legal or not trial.ended or trial.floor.is_empty():
			_fail("An illegal or incomplete recorded serve: level %s, aim %s, seed %s" % [row.d, row.ax, row.seed])
			break
		var bins: Dictionary = levels[int(row.d)]
		var key: String = "%.1f" % float(row.ax)
		var counts: Dictionary = bins.get_or_add(key, {"trials": 0, "returns": 0})
		counts.trials += 1
		counts.returns += int(trial.returned)
	return levels


func _check_replay() -> void:
	for config: Array in [[&"quick", 0, "bots"], [&"story", 2, "timed"]]:
		var seed_value: int = SEEDS[0]
		var live := _new_match(config[0], seed_value, config[1], config[2])
		var hand := Bench.new(config[2], seed_value)
		var recorded: Array[Dictionary] = []
		var commands: Array[Dictionary] = []
		while live.phase != &"over" and live.tick < TICK_CAP:
			var input: Dictionary = hand.next(live).duplicate(true)
			commands.append(input)
			recorded.append_array(live.step(input))
		if live.phase != &"over":
			_fail("Determinism sample timed out")
			return
		var reference_stats: Dictionary = {}
		for batch: int in [1, 2, 4]:
			var replay := _new_match(config[0], seed_value, config[1], config[2])
			var stats := Stats.new(config[2] != "bots")
			replay.diagnostics = stats
			var events: Array[Dictionary] = []
			for frame: int in range(0, commands.size(), batch):
				for tick: int in range(frame, mini(frame + batch, commands.size())):
					for event: Dictionary in replay.step(commands[tick]):
						events.append(event)
						stats.take(replay, event)
			if events != recorded or not _same_state(live, replay):
				_fail("Diagnostics or grouping ticks changed replay for %s/%s at %d fps" %
					[config[0], config[2], 120 / batch])
			var summary: Dictionary = stats.summary()
			if batch == 1:
				reference_stats = summary
			elif summary != reference_stats:
				_fail("Identical commands changed the diagnostic summary")


func _same_state(a: Match, b: Match) -> bool:
	if a.tick != b.tick or a.phase != b.phase or a._rng != b._rng or a.score.points != b.score.points \
			or a.score.games != b.score.games or a.score.winner != b.score.winner \
			or a.score.service_game != b.score.service_game or a.score.ends != b.score.ends \
			or a.bounces != b.bounces or a.serving != b.serving or a.receiver != b.receiver \
			or a.rally_hits != b.rally_hits or a.serve_attempt != b.serve_attempt \
			or a._plans != b._plans or a._service_command != b._service_command \
			or a.ball.position != b.ball.position or a.ball.velocity != b.ball.velocity or a.ball.spin != b.ball.spin:
		return false
	for index: int in range(4):
		var p = a.players[index]
		var q = b.players[index]
		if p.position != q.position or p.velocity != q.velocity or p.effort != q.effort \
				or p.seq != q.seq or p.releases != q.releases or p.recovery_until != q.recovery_until:
			return false
	return true


func _check_comfortable(row: Dictionary) -> void:
	if row.policy == "bots":
		return  # Keep the AI-only reference as a control.
	var rate: float = float(row.comfortable_ai_no_swing) / maxf(1.0, float(row.comfortable_ai_flights))
	if rate > COMFORTABLE_AI_MISS_LIMIT:
		_fail("%s/%s/%s: %.2f%% of comfortable AI receiving flights ended without a swing (limit %.1f%%)" %
			[row.mode, row.level, row.policy, rate * 100.0, COMFORTABLE_AI_MISS_LIMIT * 100.0])


func _fail(message: String) -> void:
	_result_lock.lock()
	failed = true
	_result_lock.unlock()
	printerr("FAIL: ", message)
