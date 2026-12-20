## Live-only observer and accumulator for the competitive benchmark.
extends RefCounted

const Match := preload("res://scripts/padel3d/match_sim.gd")
const Ball := preload("res://scripts/padel3d/ball.gd")
const Player := preload("res://scripts/padel3d/player.gd")
const Bench := preload("res://tools/padel3d_bench_input.gd")

const MISS_REASONS := ["misread", "human_input", "ownership", "recovery", "other"]

var uncached_plans: int = 0
var body_player: int = -1
var samples: Array[int] = []
var near_points: int = 0
var matches: int = 0
var near_matches: int = 0
var hits_by_player: Array[int] = [0, 0, 0, 0]
var last_hitter_winners: Array[int] = [0, 0, 0, 0]
var clean_winners: Array[int] = [0, 0, 0, 0]
var unforced_errors: Array[int] = [0, 0, 0, 0]
var forced_errors: Array[int] = [0, 0, 0, 0]
var no_swing_by_player: Array[int] = [0, 0, 0, 0]
var comfortable_no_swing_by_player: Array[int] = [0, 0, 0, 0]
var endings: Dictionary = {}
var misses: Dictionary = {}
var contact_windows: int = 0
var comfortable_windows: int = 0
var no_swing: int = 0
var comfortable_no_swing: int = 0
var comfortable_ai_flights: int = 0
var comfortable_ai_no_swing: int = 0
var _ai_mask: int
var returns: int = 0
var glass_opportunities: int = 0
var glass_returns: int = 0
var fence_opportunities: int = 0
var fence_returns: int = 0
var wall_returns: int = 0
var first_serves: int = 0
var first_serve_returns: int = 0
var _serve_returns: int = 0
var receiver_changes: int = 0
var late_changes: int = 0
var called_flights: int = 0
var contradicted_calls: int = 0
var emergency_saves: int = 0
var contact_ticks: int = 0
var launch_speed: float = 0.0
var launch_count: int = 0
var point_ticks: int = 0
var total_ticks: int = 0
var sim_usec: int = 0
var position_samples: int = 0
var separation: float = 0.0
var one_lane: int = 0
var net_samples: int = 0
var arrival_samples: int = 0
var estimated_slack: float = 0.0
var actual_slack: float = 0.0
var review_misses: bool = false
var worst_misses: Array[Dictionary] = []

var _flight: Dictionary = {}
var _window_causes: Array[int] = [-1, -1, -1, -1]
var _comfortable: int = 0
var _plan_tick: int = -1
var _planned_slack: float = 0.0
var _first_windows: Array[int] = [-1, -1, -1, -1]
var _window_ticks: int = 0
var _receiver_ticks: Array[int] = []
var _point_start: int = -1
var _settled: bool = false


func _init(human_entry: bool = false) -> void:
	_ai_mask = 0b1110 if human_entry else 0b1111


func observe(sim: Match, before: Vector3) -> void:
	if _flight.is_empty():
		return
	if sim.tick % 12 == 0:
		for first: int in [0, 2]:
			var a: Vector2 = sim.players[first].position
			var b: Vector2 = sim.players[first + 1].position
			separation += a.distance_to(b)
			one_lane += int(a.x * b.x > 0.0)
			net_samples += int(absf(a.y) < Match.HOLDS_NET) + int(absf(b.y) < Match.HOLDS_NET)
			position_samples += 1
	if (sim.serving and (sim.bounces == 0 or sim.touched_net)) or ball_outside_window(sim):
		return
	var first: int = 2 - 2 * (sim.last_player / 2)
	for index: int in range(first, first + 2):
		if sim._service_receiver >= 0 and index != sim._service_receiver:
			continue
		if not sim._return_reachable(index, before, true):
			continue
		var athlete: Player = sim.players[index]
		var cause: int = 4
		if sim.tick < athlete.recovery_until:
			cause = 3
		elif not sim.humans[index] and index != sim.receiver:
			cause = 2
		elif sim.humans[index]:
			cause = 1
		elif sim._misread():
			cause = 0
		# Preserve the best window seen for each player. Eligibility outranks recovery and ownership.
		if _window_causes[index] < 0 or cause == 4 or (_window_causes[index] != 4 and cause < _window_causes[index]):
			_window_causes[index] = cause
		_window_ticks += 1
		if _first_windows[index] < 0 and cause != 2 and cause != 3:
			_first_windows[index] = sim.tick
		var lateral: float = absf(sim.ball.position.x - athlete.position.x)
		var off_centre: float = absf(lateral - Match._slot(sim.ball.position.y).x)
		var stretch: float = maxf(0.0, off_centre - 0.07) * 2.5 + athlete.effort * 0.25
		if cause != 2 and cause != 3 and athlete.velocity.length_squared() <= 2.25 and stretch <= 0.30:
			_comfortable |= 1 << index


func ball_outside_window(sim: Match) -> bool:
	var p: Vector3 = sim.ball.position
	return p.z * -sim.side_of(sim.last_player) < -Ball.RADIUS or p.y < 0.19 or p.y > 2.45


func plan(sim: Match, choice: int, destination: Vector2) -> void:
	if _flight.is_empty() or choice < 0:
		return
	if _flight.receiver >= 0 and choice != _flight.receiver:
		_receiver_ticks.append(sim.tick)
	_flight.receiver = choice
	if not sim._intent.is_empty():
		_planned_slack = float(sim._intent.slack)
		_plan_tick = sim.tick if is_finite(_planned_slack) else -1
		return
	# Pair the latest live plan with its forecast contact, when one is available.
	var eta: int = sim.contact_eta(choice)
	if eta > 0:
		var distance: float = sim.players[choice].position.distance_to(destination)
		var arrival: float = maxf(0.0, distance - 0.04) / (Player.TOP_SPEED * 0.88) / Ball.TICK
		_planned_slack = eta - arrival
		_plan_tick = sim.tick
	elif choice != sim.receiver:
		_plan_tick = -1


func contact(speed: float, stretch: float, timing: float) -> void:
	_settled = speed <= 1.5 and stretch <= 0.30 and absf(timing) <= 0.34


func point(sim: Match) -> void:
	if _point_start >= 0:
		point_ticks += sim.tick - _point_start
	_point_start = -1


func take(sim: Match, event: Dictionary) -> void:
	match event.type:
		&"hit":
			var incoming_settled: bool = _settled
			if event.stroke == &"serve":
				incoming_settled = false
			else:
				_finish(event, true)
			# Use the first attempted serve for point duration, including retries and lets.
			if _point_start < 0:
				_point_start = event.tick
			_flight = {"hitter": event.player, "stroke": event.stroke, "tick": event.tick,
				"side": -sim.side_of(event.player), "receiver": -1, "floor": -1, "walls": [],
				"glass": false, "fence": false, "attempt": event.get("attempt", 0),
				"settled": incoming_settled, "swung": false, "called": -1, "seed": sim.seed_value}
			hits_by_player[event.player] += 1
			launch_count += 1
			launch_speed += Vector3(event.velocity).length()
			_settled = false
		&"floor", &"glass", &"fence":
			if _flight.is_empty() or Vector3(event.position).z * int(_flight.side) <= 0.0:
				return
			if event.type == &"floor" and _flight.floor < 0:
				_flight.floor = event.tick
			elif event.type != &"floor" and _flight.floor >= 0:
				# A fence on a serve is a fault, never a legal return opportunity.
				if event.type == &"glass" or _flight.stroke != &"serve":
					_flight.walls.append(event.type)
					_flight[event.type] = true
		&"fault":
			_reset_flight()
		&"swing":
			if not _flight.is_empty():
				_flight.swung = true
		&"call":
			if event.reason == &"let":
				_reset_flight()
			elif event.reason == &"receiver" and not _flight.is_empty():
				_flight.called = event.player
		&"point":
			var tally: Vector2i = Bench.point_hits(event)
			samples.append(tally.x)
			near_points += tally.y
			if int(event.player) / 2 == int(event.team):
				last_hitter_winners[event.player] += 1
			_finish(event, false)


func _finish(event: Dictionary, returned: bool) -> void:
	if not _flight.is_empty():
		var wall: bool = _flight.glass or _flight.fence
		var serve: bool = _flight.stroke == &"serve"
		var called: bool = _flight.called >= 0
		receiver_changes += _receiver_ticks.size()
		for tick: int in _receiver_ticks:
			late_changes += int(int(event.tick) - tick <= 24)
		if serve and _flight.floor >= 0 and _flight.attempt == 1:
			first_serves += 1
			first_serve_returns += int(returned)
		if not serve:
			glass_opportunities += int(_flight.glass)
			fence_opportunities += int(_flight.fence)
		if returned:
			_serve_returns += int(serve)
			if called:
				called_flights += 1
				if not event.get("emergency", false):
					contradicted_calls += int(event.player != _flight.called)
			emergency_saves += int(event.get("emergency", false))
			var first_window: int = _first_windows[event.player]
			if _plan_tick >= 0 and first_window >= 0 and event.player == _flight.receiver:
				arrival_samples += 1
				estimated_slack += _planned_slack
				actual_slack += int(event.tick) - maxi(first_window, _plan_tick)
			if not serve:
				returns += 1
				glass_returns += int(_flight.glass)
				fence_returns += int(_flight.fence)
				wall_returns += int(wall)
			contact_ticks += int(event.tick) - int(_flight.tick)
		var any_window: bool = _window_causes.any(func(cause: int) -> bool: return cause >= 0)
		contact_windows += int(any_window)
		comfortable_windows += int(_comfortable != 0)
		comfortable_ai_flights += int((_comfortable & _ai_mask) != 0)
		if not returned:
			_classify(event, any_window)
	elif not returned:
		_count(endings, "double_fault" if event.reason == &"Double fault" else "other")
	_reset_flight()


func _classify(event: Dictionary, any_window: bool) -> void:
	var hitter: int = _flight.hitter
	var won: bool = hitter / 2 == int(event.team)
	var legal_end: bool = won and (event.reason == &"Double bounce" or
		(event.reason == &"Out of court" and _flight.floor >= 0))
	if any_window and not _flight.swung:
		no_swing += 1
		comfortable_no_swing += int(_comfortable != 0)
		comfortable_ai_no_swing += int((_comfortable & _ai_mask) != 0)
		for index: int in range(4):
			var cause: int = _window_causes[index]
			if cause >= 0:
				no_swing_by_player[index] += 1
				comfortable_no_swing_by_player[index] += int((_comfortable & (1 << index)) != 0)
				_count(misses, MISS_REASONS[cause])
		if review_misses:
			_keep_miss(event)
	if legal_end and not any_window:
		clean_winners[hitter] += 1
		_count(endings, "clean_winner")
	elif not won and event.reason in [&"Net", &"Short", &"Out of court", &"Glass first", &"Fence first"]:
		if _flight.settled:
			unforced_errors[hitter] += 1
		else:
			forced_errors[hitter] += 1
		_count(endings, "unforced_error" if _flight.settled else "forced_error")
	elif _flight.swung:
		_count(endings, "missed_swing")
	elif any_window:
		_count(endings, "returnable_miss")
	elif body_player >= 0:
		_count(endings, "body_contact")
	else:
		_count(endings, "other")


func _keep_miss(event: Dictionary) -> void:
	var priority: int = _window_ticks + (1000 if (_comfortable & _ai_mask) != 0 else 0)
	if worst_misses.size() == 20 and priority <= int(worst_misses.back().priority):
		return
	var record: Dictionary = {"seed": _flight.seed, "launch_tick": _flight.tick, "end_tick": event.tick,
		"reason": event.reason, "stroke": _flight.stroke, "receiver": _flight.receiver, "called": _flight.called,
		"causes": _window_causes.map(func(cause: int) -> String: return MISS_REASONS[cause] if cause >= 0 else ""),
		"comfortable_ai": (_comfortable & _ai_mask) != 0, "priority": priority}
	worst_misses.append(record)
	worst_misses.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.priority > b.priority)
	if worst_misses.size() > 20:
		worst_misses.pop_back()


func _reset_flight() -> void:
	_flight = {}
	body_player = -1
	_settled = false
	_window_causes = [-1, -1, -1, -1]
	_first_windows = [-1, -1, -1, -1]
	_window_ticks = 0
	_comfortable = 0
	_plan_tick = -1
	_receiver_ticks.clear()


static func _count(counts: Dictionary, key: String) -> void:
	counts[key] = int(counts.get(key, 0)) + 1


func summary() -> Dictionary:
	samples.sort()
	var total: int = 0
	var bands: Array[int] = [0, 0, 0, 0, 0]
	for hits: int in samples:
		total += hits
		bands[int(hits >= 2) + int(hits >= 4) + int(hits >= 8) + int(hits >= 16)] += 1
	return {"matches": matches, "points": samples.size(), "hits_mean": _rate(total, samples.size()),
		"hits_median": _quantile(0.5), "hits_p90": _quantile(0.9), "hits_p99": _quantile(0.99),
		"hit_bands_1_2to3_4to7_8to15_16plus": bands,
		"hit_band_shares": bands.map(func(count: int) -> float: return _rate(count, samples.size())),
		"point_wins": [near_points, samples.size() - near_points],
		"match_wins": [near_matches, matches - near_matches], "point_endings": endings,
		"last_hitter_winners": last_hitter_winners, "clean_winners": clean_winners,
		"unforced_errors": unforced_errors, "forced_errors": forced_errors,
		"returnable_flights": contact_windows, "returnable_no_swing": no_swing,
		"comfortable_flights": comfortable_windows, "comfortable_no_swing": comfortable_no_swing,
		"comfortable_ai_flights": comfortable_ai_flights, "comfortable_ai_no_swing": comfortable_ai_no_swing,
		"no_swing_by_player": no_swing_by_player, "comfortable_no_swing_by_player": comfortable_no_swing_by_player,
		"no_swing_causes_by_player_window": misses, "non_serve_returns": returns,
		"glass_returns": glass_returns, "glass_share": _rate(glass_returns, returns),
		"glass_opportunities": glass_opportunities, "glass_conversion": _rate(glass_returns, glass_opportunities),
		"fence_returns": fence_returns, "fence_share": _rate(fence_returns, returns),
		"fence_opportunities": fence_opportunities, "fence_conversion": _rate(fence_returns, fence_opportunities),
		"wall_share": _rate(wall_returns, returns), "hits_by_player": hits_by_player,
		"receiver_changes": receiver_changes, "late_receiver_changes": late_changes,
		"called_returns": called_flights, "contradicted_calls": contradicted_calls, "emergency_saves": emergency_saves,
		"mean_partner_distance_m": _rate(separation, position_samples), "same_lane_share": _rate(one_lane, position_samples),
		"net_position_share": _rate(net_samples, 2 * position_samples), "arrival_samples": arrival_samples,
		"mean_estimated_slack_ticks": _rate(estimated_slack, arrival_samples),
		"mean_actual_slack_ticks": _rate(actual_slack, arrival_samples),
		"seconds_between_hits": Ball.TICK * _rate(contact_ticks, returns + _serve_returns),
		"launch_speed_mps": _rate(launch_speed, launch_count), "first_serves": first_serves,
		"first_serve_returns": first_serve_returns, "mean_point_seconds": Ball.TICK * _rate(point_ticks, samples.size()),
		"uncached_plans": uncached_plans, "sim_ticks": total_ticks, "sim_usec_per_tick": _rate(sim_usec, total_ticks),
		"worst_missed_windows": worst_misses}


func _quantile(q: float) -> int:
	return 0 if samples.is_empty() else samples[ceili(q * samples.size()) - 1]


static func _rate(total: float, count: int) -> float:
	return total / maxf(count, 1.0)
