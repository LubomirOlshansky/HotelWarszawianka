## Competitive simulator benchmark. Fast mode plays one scored point per seed.
## --extended finishes every started match and gates the full balance ranges; --mode=quick or --mode=story
## plays only that mode's cells, so the nightly runs the two as separate steps. No range compares across modes.
extends SceneTree

const Match := preload("res://scripts/padel3d/match_sim.gd")
const Bench := preload("res://tools/padel3d_bench_input.gd")
const Stats := preload("res://tools/padel3d_balance_stats.gd")
const Profile := preload("res://scripts/padel3d/ai_profile.gd")
const MODES := [&"quick", &"story"]
const POLICIES := ["bots", "steady", "timed", "casual", "aggressive"]
## Whoever lobs every ball deep into one corner: with nobody to smash them it won 93 % of the points on Tour
## (measured 2026-12-24). Three cells after the matrix, one a level, and the most points it may win.
const LOBBER := "lobber"
const LOBBER_WINS := [0.74, 0.60, 0.50]
const LEVELS := ["Club", "Tour", "Elite"]
const TICK_CAP: int = 400000
const CELL_ARG := "--balance-cell="
const MODE_ARG := "--mode="
const CELL_RESULT := "balance cell "
const COMFORTABLE_AI_MISS_LIMIT: float = 0.01
# Re-measured 2026-12-22 with the faster ball and the missed serves: 9.9, 12.9 and 15.8 hits a rally.
const STEADY_HITS := [Vector2(8.4, 11.4), Vector2(11.0, 14.8), Vector2(13.4, 18.2)]
const STEADY_MEDIAN := [Vector2(5, 9), Vector2(7, 12), Vector2(9, 15)]
## Club from 16 since 2026-12-24: the PETARDA ends the longest easy rallies (17 and 18 measured).
const STEADY_P90 := [Vector2(16, 27), Vector2(23, 34), Vector2(27, 41)]
const STEADY_WINS := [Vector2(0.66, 0.82), Vector2(0.57, 0.73), Vector2(0.53, 0.70)]
const WIDE_SERVES := [Vector2(0.46, 0.66), Vector2(0.75, 0.95), Vector2(0.86, 1.0)]
const ALL_SERVES := [Vector2(0.73, 0.84), Vector2(0.89, 0.99), Vector2(0.94, 1.0)]
const NEUTRAL_SERVES := [0.95, 0.97, 0.97]
## Easy balls put out, per stroke. About 80 a cell, so levels a tenth of a percent apart are noise: the
## levels are told apart by the points won, and this only holds the mistakes to a small share.
const OPPONENT_ERRORS: float = 0.014
const PARTNER_ERRORS: float = 0.012
## Points the missed serves of 2026-12-22 give away, over the baseline from before them.
const FREE_SERVES: float = 0.03
## And what the flame of 2026-12-24 adds to a casual hand, over a baseline without one: up to 1 point in 100
## was measured beyond the serves, 1.6 is the standard error of a cell.
const FLAME: float = 0.03
const COSTA_BOTS := [4.661, 7.299, 9.735]
const COSTA_HUMAN_SHARE := [0.635, 0.570, 0.548]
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
## Extend the baseline seed order far enough to reach 1,000 points in story matches from 15:15, which can
## be over in six points.
const RESERVE_SEEDS: Array[int] = [
	741295177, 1560328811, 1442485022, 814324028, 1595812283, 179293493, 1058341728, 101554326,
	1046084941, 1615312799, 59516610, 1824878736, 1294438655, 1978868649, 2001116996, 1576229674,
	1090508497, 1430412115, 1309945574, 879768164, 1740759235, 364202141, 179287976, 465924158,
	671408341, 216364423, 752958346, 1944530616, 764029191, 2085620753, 12573836, 596518866,
	1070640233, 1981076273, 417376086, 205465078, 1121323735, 471702050, 1035246059, 1126629107,
	1181554524, 336628357, 1390627433, 835151504, 215178126, 1825164111, 1433081667, 363940035,
	740662346, 1772756969, 2136391637, 1310420880, 1671183156, 360161203, 1423354488, 1041147650,
	505861620, 1509726994, 210381670, 1815152466, 107882755, 931755134, 1732708487, 222754251,
]

var failed: bool = false
var _result_lock := Mutex.new()
## The modes this run plays and judges: both, or the one --mode= names.
var _modes: Array = MODES


func _initialize() -> void:
	var start: int = Time.get_ticks_usec()
	var args: PackedStringArray = OS.get_cmdline_user_args()
	for arg: String in args:
		if arg.begins_with(CELL_ARG):
			_run_worker(arg.trim_prefix(CELL_ARG))
			return
		if arg.begins_with(MODE_ARG):
			var only := StringName(arg.trim_prefix(MODE_ARG))
			if only not in MODES:
				_fail("Unknown mode " + only)
				quit(1)
				return
			_modes = [only]
	var extended: bool = "--extended" in args or "--gate-comfortable" in args
	var serves: Array = _serve_grid(extended)
	_check_profiles()
	_check_serve_ranges(serves, extended)
	_check_replay(extended)
	if failed:
		quit(1)
		return
	var matrix: Array[Dictionary] = []
	matrix.resize(_cells() if extended else _cells() - LEVELS.size())
	if extended:
		# Separate engine processes avoid shared GDScript runtime contention between simulations.
		var cells: Array = range(matrix.size()).filter(func(index: int) -> bool: return _mode_of(index) in _modes)
		var group: int = WorkerThreadPool.add_group_task(
			func(at: int) -> void: _run_subprocess(cells[at], matrix), cells.size(), 4, true)
		WorkerThreadPool.wait_for_group_task_completion(group)
	else:
		for index: int in range(matrix.size()):
			if _mode_of(index) not in _modes:
				continue
			matrix[index] = _matrix_cell(index, false)
			if failed:
				break
	if failed:
		quit(1)
		return
	if extended:
		for row: Dictionary in matrix:
			if not row.is_empty():
				_check_comfortable(row)
		for level: int in range(LEVELS.size()):
			var lobber: Dictionary = matrix.pop_at(_cells() - LEVELS.size())
			if not lobber.is_empty():
				_range(_near_win_rate(lobber), Vector2(0.0, LOBBER_WINS[level]), LEVELS[level] + " points won by lobbing everything")
		_check_balance_ranges(matrix)
	else:
		var total: Dictionary = {"mode": "quick+story", "level": "all", "policy": "human",
			"comfortable_ai_no_swing": 0, "comfortable_ai_flights": 0}
		for row: Dictionary in matrix:
			if not row.is_empty() and row.policy != "bots":
				total.comfortable_ai_no_swing += row.comfortable_ai_no_swing
				total.comfortable_ai_flights += row.comfortable_ai_flights
		_check_comfortable(total)
	var assistance: Array[Dictionary] = []
	for level: int in range(3):
		for assist: float in [0.0, 0.5, 1.0]:
			assistance.append(_cell(&"quick", level, "timed", assist, false))
	var summary: Dictionary = {"schema": 1, "seed_version": SEED_VERSION, "seed_list": SEEDS,
		"extended": extended, "seconds": (Time.get_ticks_usec() - start) / 1000000.0,
		"matrix": matrix, "assistance": assistance, "serves_by_aim": serves, "reserve_seeds": RESERVE_SEEDS}
	print("balance summary ", JSON.stringify(summary))
	if not failed:
		print("padel3d balance: OK (%.2f s)" % summary.seconds)
	quit(int(failed))


## Review OP21-E3: the fast mode plays too few points to see a broken AI, so the profile itself is held to its
## shape. Each level reads and frames the ball better than the one below and aims better; mistakes stay a
## minority (a read_error of 1.0 everywhere, the review's broken AI, fails here); the partner is no worse
## than Club and no better than Elite.
func _check_profiles() -> void:
	var rivals: Array[Dictionary] = Profile.RIVALS
	for key: String in ["read_error", "frame_error", "first_fault"]:
		for level: int in range(rivals.size()):
			var value: float = float(rivals[level][key])
			if value <= 0.0 or value > 0.5:
				_fail("profile: %s %s %.3f is outside (0, 0.5]" % [LEVELS[level], key, value])
			if level > 0 and value >= float(rivals[level - 1][key]):
				_fail("profile: %s %s %.3f is not below %s's" % [LEVELS[level], key, value, LEVELS[level - 1]])
		var partner: float = float(Profile.PARTNER[key])
		if partner > float(rivals[0][key]) or partner < float(rivals[-1][key]):
			_fail("profile: the partner's %s %.3f is outside Club..Elite" % [key, partner])
	for level: int in range(1, rivals.size()):
		if float(rivals[level].aim) <= float(rivals[level - 1].aim):
			_fail("profile: %s aims no better than %s" % [LEVELS[level], LEVELS[level - 1]])


func _new_match(mode: StringName, seed_value: int, level: int, policy: String) -> Match:
	var sim := Match.new(mode, seed_value, level, [policy != "bots", false, false, false])
	sim.power_on = policy != "bots"  # as every match a player meets
	return sim


## Every cell of the matrix, then the lobber's three.
func _cells() -> int:
	return MODES.size() * LEVELS.size() * POLICIES.size() + LEVELS.size()


## The lobber's cells after the matrix are quick matches.
func _mode_of(index: int) -> StringName:
	var mode: int = index / (POLICIES.size() * LEVELS.size())
	return MODES[mode] if mode < MODES.size() else &"quick"


func _matrix_cell(index: int, extended: bool) -> Dictionary:
	var past: int = index - (_cells() - LEVELS.size())
	if past >= 0:
		return _cell(&"quick", past, LOBBER, 1.0, extended)
	var policy: String = POLICIES[index % POLICIES.size()]
	var level: int = (index / POLICIES.size()) % LEVELS.size()
	return _cell(_mode_of(index), level, policy, 1.0, extended)


func _run_worker(index_arg: String) -> void:
	var index: int = index_arg.to_int()
	if not index_arg.is_valid_int() or index < 0 or index >= _cells():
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
	stats.review_misses = extended and policy == "steady"
	var seeds_used: int = 0
	var raw_tally := Vector2i.ZERO
	var raw_points: int = 0
	var fast_seeds: int = (12 if mode == &"quick" else 6) if policy in ["bots", "steady"] else 1
	var start: int = Time.get_ticks_usec()
	var seeds: Array[int] = SEEDS + RESERVE_SEEDS
	if not extended:
		# The fast sample is one point a seed: hands that share a seed share its miss, and one miss would
		# count five times. Each hand starts at its own place in the list.
		var cell: int = (MODES.find(mode) * LEVELS.size() + level) * POLICIES.size() + POLICIES.find(policy)
		seeds = seeds.slice(cell * 5) + seeds.slice(0, cell * 5)
	for seed_value: int in seeds:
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


func _serve_grid(extended: bool = true) -> Array:
	var trace: Variant = JSON.parse_string(FileAccess.get_file_as_string(Bench.TRACES + "serves.json"))
	var levels: Array = [{}, {}, {}]
	if not trace is Array or trace.size() != 648:
		_fail("Expected all 648 recorded serves")
		return levels
	for row: Dictionary in trace:
		# Fast CI covers every power, depth and aim on two dispersed trace seeds.
		if not extended and int(row.seed) not in [1, 4]:
			continue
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


func _check_replay(extended: bool) -> void:
	for config: Array in [[&"quick", 0, "bots"], [&"story", 2, "timed"]]:
		var seed_value: int = SEEDS[0]
		var live := _new_match(config[0], seed_value, config[1], config[2])
		var hand := Bench.new(config[2], seed_value)
		var recorded: Array[Dictionary] = []
		var commands: Array[Dictionary] = []
		var points: int = 0
		while live.phase != &"over" and live.tick < TICK_CAP and (extended or points < 3):
			var input: Dictionary = hand.next(live).duplicate(true)
			commands.append(input)
			for event: Dictionary in live.step(input):
				recorded.append(event)
				points += int(event.type == &"point")
		if live.phase != &"over" and (extended or points < 3):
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
			or a._intent != b._intent or a._human_window_owner != b._human_window_owner \
			or a._receiver_since != b._receiver_since or a._support_lane != b._support_lane \
			or a._missed_swing != b._missed_swing or a._serve_placement != b._serve_placement \
			or a.bars != b.bars or a.petarda != b.petarda or a._glass_at != b._glass_at or a._wall_contacts != b._wall_contacts \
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


func _check_serve_ranges(serves: Array, extended: bool) -> void:
	if failed:
		return
	for level: int in range(LEVELS.size()):
		var bins: Dictionary = serves[level]
		var neutral: Dictionary = bins["0.0"]
		var wide: Dictionary = bins["-0.8"]
		var inside: Dictionary = bins["0.8"]
		_range(neutral.returns / float(neutral.trials), Vector2(NEUTRAL_SERVES[level], 1.0),
			LEVELS[level] + " neutral serve returns")
		var rate: float = wide.returns / float(wide.trials)
		if extended:
			_range(rate, WIDE_SERVES[level], LEVELS[level] + " wide serve returns")
			_range((neutral.returns + wide.returns + inside.returns) /
				float(neutral.trials + wide.trials + inside.trials), ALL_SERVES[level],
				LEVELS[level] + " aggregate serve returns")
		elif level == 0 and rate >= neutral.returns / float(neutral.trials):
			_fail("Club must be more vulnerable to wide serves than neutral serves")


func _check_balance_ranges(matrix: Array[Dictionary]) -> void:
	var baseline: Variant = JSON.parse_string(FileAccess.get_file_as_string(Bench.TRACES + "balance_baseline.json"))
	if not baseline is Dictionary or baseline.matrix.size() != matrix.size():
		_fail("Missing extended balance baseline")
		return
	for mode: int in range(MODES.size()):
		if MODES[mode] not in _modes:
			continue
		var prior_hits: float = 0.0
		var prior_wins: float = 1.0
		for level: int in range(LEVELS.size()):
			var first: int = (mode * LEVELS.size() + level) * POLICIES.size()
			var bots: Dictionary = matrix[first]
			var steady: Dictionary = matrix[first + 1]
			var who: String = "%s/%s" % [steady.mode, steady.level]
			var wins: float = _near_win_rate(steady)
			_range(bots.hits_mean / COSTA_BOTS[level], Vector2(0.80, 1.20), who + " bot mean vs Costa")
			_range(steady.hits_mean, STEADY_HITS[level], who + " steady mean hits")
			_range(steady.hits_median, STEADY_MEDIAN[level], who + " steady median")
			_range(steady.hits_p90, STEADY_P90[level], who + " steady p90")
			_range(wins, STEADY_WINS[level], who + " steady point wins")
			if steady.hits_mean <= prior_hits or wins >= prior_wins:
				_fail(who + " steady rallies must lengthen and near-team wins must fall as difficulty increases")
			prior_hits = steady.hits_mean
			prior_wins = wins
			var before: Dictionary = baseline.matrix[first + 1]
			_range(steady.glass_share, Vector2(float(before.glass_share) + 0.03, 0.32),
				who + " steady glass share")
			var near_hits: float = steady.hits_by_player[0] + steady.hits_by_player[1]
			var share: float = COSTA_HUMAN_SHARE[level]
			_range(float(steady.hits_by_player[0]) / maxf(1.0, near_hits),
				Vector2(share - 0.1, share + 0.1), who + " human share of near-team hits")
			var previous_changes: float = float(before.late_receiver_changes) / float(before.points)
			_range(float(steady.late_receiver_changes) / float(steady.points),
				Vector2(0.0, previous_changes * 0.5), who + " late receiver changes per point")
			_range(float(steady.contradicted_calls) / maxf(1.0, steady.called_returns),
				Vector2(0.0, 0.02), who + " contradicted receiver calls")
			var unforced: Array = steady.unforced_errors
			var contacts: Array = steady.hits_by_player
			var opponent_error_rate: float = float(unforced[2] + unforced[3]) / maxf(1.0, contacts[2] + contacts[3])
			var partner_error_rate: float = float(unforced[1]) / maxf(1.0, contacts[1])
			_range(opponent_error_rate, Vector2(0.0, OPPONENT_ERRORS), who + " opponent unforced errors per contact")
			if level > 0:
				_range(partner_error_rate, Vector2(0.0, PARTNER_ERRORS),
					who + " partner unforced errors per contact")
				var casual: Dictionary = matrix[first + 3]
				var old_casual: Dictionary = baseline.matrix[first + 3]
				_range(_near_win_rate(casual), Vector2(0.0, _near_win_rate(old_casual) + FREE_SERVES + FLAME),
					who + " casual point wins vs baseline")
		for policy_index: int in [1, 2, 3]:
			var club: int = mode * LEVELS.size() * POLICIES.size() + policy_index
			var elite: int = club + 2 * POLICIES.size()
			_range(_near_win_rate(matrix[club]) - _near_win_rate(matrix[elite]), Vector2(0.08, 1.0),
				"%s/%s Club–Elite separation" % [MODES[mode], POLICIES[policy_index]])


func _near_win_rate(row: Dictionary) -> float:
	return float(row.point_wins[0]) / maxf(1.0, row.points)


func _range(value: float, bounds: Vector2, label: String) -> void:
	if value < bounds.x - 0.000001 or value > bounds.y + 0.000001:
		_fail("%s %.3f outside %.3f–%.3f" % [label, value, bounds.x, bounds.y])


func _fail(message: String) -> void:
	_result_lock.lock()
	failed = true
	_result_lock.unlock()
	printerr("FAIL: ", message)
