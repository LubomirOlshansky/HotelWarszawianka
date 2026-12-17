## Deterministic 120 Hz court, rules and athlete simulation for the 3D presentation.
extends RefCounted

const Ball := preload("res://scripts/padel3d/ball.gd")
const Stroke := preload("res://scripts/padel3d/stroke.gd")
const Player := preload("res://scripts/padel3d/player.gd")
const Score := preload("res://scripts/padel3d/score.gd")
const PRACTICE_FEEDS: int = 20
const READY_TICKS: int = 42
const SERVE_DROP_TICKS: int = 84
const SERVE_HAND_HEIGHT: float = 1.22
const SERVE_DROP_SPEED: float = -0.12
const PREDICTION_TICKS: int = 480

var ball: Ball = Ball.new()
var score: Score = Score.new()
var players: Array[Player] = []
var humans: Array[bool] = []
var tick: int = 0
var seed_value: int
var difficulty: int
var phase: StringName = &"ready"
var serve_attempt: int = 1
var last_player: int = -1
var bounces: int = 0
var rally_hits: int = 0
var practice_feeds: int = 0
var last_stroke: StringName = &""
var serving: bool = false
var touched_net: bool = false
var after_glass: bool = false
var receiver: int = -1
var _ready_at: int = READY_TICKS
var _last_hit_tick: int = -100
var _service_command: Dictionary = {}
var _serve_at: int = 0
var _service_receiver: int = -1
var _plan_at: int = 0
var _plan_position: Vector2
var _ai_read: float = 1.0
var _rng: int
var _events: Array[Dictionary] = []
var _forecasting: bool = false
var _contact_ticks: PackedInt32Array = [-1, -1, -1, -1]
var _contact_heights: PackedFloat32Array = [0.0, 0.0, 0.0, 0.0]
var _contact_forecast_tick: int = -1
var _landing_forecast_tick: int = -1
var _landing_point: Vector3 = Vector3.INF


func _init(mode: StringName = &"quick", initial_seed: int = 1, level: int = 1,
		human_players: Array[bool] = [true, false, false, false]) -> void:
	score.mode = mode if Score.MODES.has(mode) else &"quick"
	seed_value = initial_seed
	_rng = initial_seed & 0x7fffffff
	difficulty = clampi(level, 0, 2)
	for index: int in range(4):
		players.append(Player.new())
		humans.append(human_players[index] if index < human_players.size() else false)
	_setup_positions()


func _team(index: int) -> int:
	return index / 2


## Team identities remain stable when their physical ends change.
func side_of(index: int) -> int:
	return (1 if index < 2 else -1) * score.ends


func _active(index: int) -> bool:
	return (score.mode != &"training" and score.mode != &"practice") or index == 0 		or (score.mode == &"training" and index == 2)


func _random() -> float:
	_rng = (1103515245 * _rng + 12345) & 0x7fffffff
	return float(_rng) / 2147483648.0


func _event(kind: StringName, at: Vector3, index: int, stroke: StringName,
		detail: Dictionary = {}) -> void:
	var event: Dictionary = {"type": kind, "tick": tick, "position": at,
		"player": index, "stroke": stroke}
	event.merge(detail)
	_events.append(event)


## A complete state branch, including buffered inputs and the private random stream.
func copy() -> RefCounted:
	var result := new(score.mode, seed_value, difficulty, humans)
	result.ball = ball.copy()
	result.score = score.copy()
	for index: int in range(4):
		result.players[index] = players[index].copy()
	result.tick = tick
	result.phase = phase
	result.serve_attempt = serve_attempt
	result.last_player = last_player
	result.bounces = bounces
	result.rally_hits = rally_hits
	result.practice_feeds = practice_feeds
	result.last_stroke = last_stroke
	result.serving = serving
	result.touched_net = touched_net
	result.after_glass = after_glass
	result.receiver = receiver
	result._ready_at = _ready_at
	result._last_hit_tick = _last_hit_tick
	result._service_command = _service_command.duplicate(true)
	result._serve_at = _serve_at
	result._service_receiver = _service_receiver
	result._plan_at = _plan_at
	result._plan_position = _plan_position
	result._ai_read = _ai_read
	result._rng = _rng
	return result


## Resume a live feed at an externally supplied ball and player state.
func start_rally(last: int, floor_count: int = 0, glass_seen: bool = false) -> void:
	_contact_forecast_tick = -1
	_landing_forecast_tick = -1
	phase = &"rally"
	last_player = last
	_last_hit_tick = tick - 4
	bounces = floor_count
	rally_hits = 1
	last_stroke = &""
	_service_receiver = -1
	serving = false
	touched_net = false
	after_glass = glass_seen
	receiver = -1
	_plan_at = tick
	_ai_read = 1.0


## Advance exactly one tick. Input maps use stable player indices as keys.
func step(inputs: Dictionary = {}) -> Array[Dictionary]:
	_events = []
	tick += 1
	if phase == &"over":
		return _events
	for index: int in range(4):
		if humans[index] and _active(index) and inputs.has(index):
			var athlete: Player = players[index]
			var prior_stick: Vector2 = athlete.stick
			var prior_assist: float = athlete.movement_assist
			athlete.input(inputs[index], tick - 1,
				phase != &"serve" and (phase != &"ready" or index == score.server()))
			if athlete.stick != prior_stick or athlete.movement_assist != prior_assist:
				_contact_forecast_tick = -1

	if phase == &"ready":
		if tick >= _ready_at or (score.mode != &"practice" and humans[score.server()]):
			_open_point()
		return _events

	if phase == &"serve":
		_serve_toss()
		return _events

	_move_players()
	var before: Vector3 = ball.position
	var contacts: Array[Dictionary] = ball.advance(seed_value)
	var segment_start: Vector3 = before
	for contact: Dictionary in contacts:
		if contact.type == &"floor":
			_landing_forecast_tick = -1
		if _body_contact(segment_start, contact.position):
			return _events
		segment_start = contact.position
		_event(contact.type, contact.position, last_player, last_stroke, contact)
		_apply_contact(contact)
		if phase != &"rally":
			return _events
	# A return is evaluated at the end of the fixed tick, after any court contacts.
	var struck: bool = false
	if _forecasting:
		_observe_contacts(before)
	else:
		struck = _try_return(before)
	if not struck:
		_body_contact(segment_start, ball.position)
	if phase == &"rally" and bounces > 0 and ball.position.y <= Ball.RADIUS + Ball.CLEARANCE \
			and absf(ball.velocity.y) < 0.001:
		if serving and touched_net:
			_let(ball.position)
		else:
			_point(_team(last_player), &"Double bounce", ball.position)
	return _events


## Predict the next floor contact on the receiving side if the ball goes unreturned.
func landing() -> Vector3:
	if phase != &"rally":
		return Vector3.INF
	if _landing_forecast_tick >= 0 and tick - _landing_forecast_tick < PREDICTION_TICKS:
		return _landing_point
	_landing_forecast_tick = tick
	_landing_point = Vector3.INF
	var probe: RefCounted = copy()
	var side: int = -side_of(last_player)
	for horizon: int in range(PREDICTION_TICKS):
		for contact: Dictionary in probe.ball.advance(seed_value):
			var at: Vector3 = contact.position
			if contact.type == &"floor" and at.z * side > 0.0:
				_landing_point = at
				return _landing_point
			probe._apply_contact(contact)
			if probe.phase != &"rally":
				return _landing_point
		if probe.ball.velocity.is_zero_approx():
			break
	return _landing_point


## Count future ticks to the first reachable contact under the current controls.
func contact_eta(player: int) -> int:
	if player < 0 or player >= players.size() or not _active(player):
		return -1
	if phase == &"serve":
		return _serve_at - tick if player == score.server() else -1
	if phase != &"rally" or side_of(player) == side_of(last_player) \
			or (_service_receiver >= 0 and player != _service_receiver):
		return -1
	if _contact_forecast_tick < 0 or tick - _contact_forecast_tick >= PREDICTION_TICKS \
			or (_contact_ticks[player] >= 0 and _contact_ticks[player] <= tick):
		_forecast_contacts()
	return _contact_ticks[player] - tick if _contact_ticks[player] >= 0 else -1


## Use the same height threshold as the racket slot and the overhead timing window.
func is_high(player: int) -> bool:
	return phase == &"rally" and contact_eta(player) >= 0 and _contact_heights[player] >= 1.55


## Run the same movement and court rules on a private branch without hitting the ball.
func _forecast_contacts() -> void:
	var probe: RefCounted = copy()
	probe._forecasting = true
	var remaining: int = 1 if _service_receiver >= 0 or score.mode in [&"practice", &"training"] else 2
	for horizon: int in range(PREDICTION_TICKS):
		probe.step()
		if probe.phase != &"rally" or probe._contact_ticks.count(-1) <= 4 - remaining:
			break
	_contact_forecast_tick = tick
	_contact_ticks = probe._contact_ticks
	_contact_heights = probe._contact_heights


func _observe_contacts(before: Vector3) -> void:
	for index: int in range(4):
		if _contact_ticks[index] < 0 and (_service_receiver < 0 or index == _service_receiver) \
				and _return_reachable(index, before):
			_contact_ticks[index] = tick
			_contact_heights[index] = ball.position.y


func _setup_positions() -> void:
	var server: int = score.server()
	var box: int = score.service_box()
	var side: int = side_of(server)
	for index: int in range(4):
		players[index].velocity = Vector2.ZERO
		players[index].releases.clear()
		players[index].recovery_until = 0
		if index == server:
			players[index].position = Vector2(1.94 * box * side, 7.88 * side)
		elif _team(index) == _team(server):
			players[index].position = Vector2(-2.45 * box * side, 3.34 * side)
		elif index == _receiving_player():
			players[index].position = Vector2(-2.52 * box * side, -8.15 * side)
		else:
			players[index].position = Vector2(2.45 * box * side, -7.54 * side)
	ball = Ball.new()
	ball.position = Vector3(players[server].position.x + 0.52 * box * side, SERVE_HAND_HEIGHT,
		players[server].position.y - 0.48 * side)
	if score.mode == &"practice":
		players[0].position = Vector2(0.0, 6.0)
		ball.position = Vector3(0.0, 1.20, -7.0)


## The diagonal receiver's identity follows the service box, even after changing ends.
func _receiving_player() -> int:
	var receiver_team: int = 1 - _team(score.server())
	return receiver_team * 2 + int(score.mode != &"training" and score.service_box() < 0)


func _open_point() -> void:
	var server: int = score.server()
	var athlete: Player = players[server]
	var command: Dictionary = {}
	if score.mode != &"practice" and humans[server]:
		command = athlete.next_release(tick)
		if command.is_empty():
			return
		athlete.releases.pop_front()
	if score.mode == &"practice":
		_launch_point(command)
	else:
		_service_command = command
		_serve_at = tick + SERVE_DROP_TICKS
		ball.velocity.y = SERVE_DROP_SPEED
		phase = &"serve"
		_event(&"toss", ball.position, server, &"serve", {"attempt": serve_attempt})


## The server drops the ball behind the line and strikes its rise below waist height.
func _serve_toss() -> void:
	var server: int = score.server()
	for contact: Dictionary in ball.advance(seed_value):
		_event(contact.type, contact.position, server, &"serve", contact)
	if tick == _serve_at:
		_launch_point(_service_command)
		_service_command = {}


func _launch_point(command: Dictionary) -> void:
	_contact_forecast_tick = -1
	_landing_forecast_tick = -1
	var server: int = score.server()
	phase = &"rally"
	bounces = 0
	touched_net = false
	after_glass = false
	receiver = -1
	_plan_at = tick + 1
	_ai_read = _random()
	rally_hits = 1
	if score.mode == &"practice":
		last_player = 2
		last_stroke = &"feed"
		serving = false
		practice_feeds += 1
		var feed_kind: StringName = &"lob" if practice_feeds % 4 == 0 else &"drive"
		Stroke.strike(ball, feed_kind, Vector2(6.6 * (_random() - 0.5), 4.1 + 3.3 * _random()),
			-1, 1, 0.55, 1.0, 0.0, 0.0, Vector2.ZERO, seed_value + tick)
	else:
		last_player = server
		last_stroke = &"serve"
		serving = true
		var side: int = side_of(server)
		var box: int = score.service_box()
		_service_receiver = _receiving_player()
		var aim: float = float(command.get("aim", 2.0 * _random() - 1.0))
		var depth: float = float(command.get("depth", 0.7))
		if humans[server]:
			Stroke.serve(ball, side, box, aim, depth, float(command.power))
		else:
			var wide: float = lerpf(0.25, 1.55, (aim + 1.0) * 0.5)
			var target := Vector2(-side * box * wide, -side * lerpf(3.1, 6.4, depth))
			Stroke.strike(ball, &"serve", target, side, box, 0.15,
				1.0, 0.0, 0.0, Vector2.ZERO, seed_value + tick)
	_last_hit_tick = tick
	_event(&"hit", ball.position, last_player, last_stroke,
		{"velocity": ball.velocity, "spin": ball.spin, "attempt": serve_attempt})
	_event(&"call", ball.position, last_player, last_stroke, {"reason": last_stroke})


func _apply_contact(contact: Dictionary) -> void:
	var at: Vector3 = contact.position
	var side: int = side_of(last_player)
	var team: int = _team(last_player)
	match contact.type:
		&"out":
			if serving:
				_fault(&"Out of court", at)
			else:
				_point(team if bounces > 0 else 1 - team, &"Out of court", at)
		&"net":
			touched_net = true
			if not contact.tape and at.z * side >= 0.0 and bounces == 0:
				if serving:
					_fault(&"Net", at)
				else:
					_point(1 - team, &"Net", at)
		&"floor":
			if serving:
				if bounces > 0:
					if touched_net:
						_let(at)
					else:
						_point(team, &"Double bounce", at)
					return
				var opposite: bool = at.z * side < 0 and absf(at.z) <= 6.95 + Ball.RADIUS
				var diagonal: bool = at.x * side * score.service_box() <= Ball.RADIUS
				if not opposite or not diagonal:
					_fault(&"Net" if touched_net else &"Service box", at)
				else:
					bounces = 1
					_plan_at = tick + 1
				return
			if bounces > 0:
				_point(team, &"Double bounce", at)
			elif at.z * side >= 0.0:
				_point(1 - team, &"Net" if touched_net else &"Short", at)
			else:
				bounces = 1
		&"glass", &"fence":
			after_glass = true
			if serving:
				if bounces == 0 or contact.type == &"fence":
					_fault(&"Fence first" if contact.type == &"fence" else &"Glass first", at)
				elif touched_net:
					_let(at)
				else:
					serving = false
			elif bounces == 0 and (contact.type == &"fence" or at.z * side < 0.0):
				_point(1 - team, &"Fence first" if contact.type == &"fence" else &"Glass first", at)


func _fault(reason: StringName, at: Vector3) -> void:
	_event(&"fault", at, last_player, last_stroke, {"reason": reason, "attempt": serve_attempt})
	if serve_attempt == 1:
		serve_attempt = 2
		_reset_point()
	else:
		_point(1 - _team(last_player), &"Double fault", at)


func _let(at: Vector3) -> void:
	_event(&"call", at, last_player, last_stroke, {"reason": &"let", "attempt": serve_attempt})
	_reset_point()


func _point(winner: int, reason: StringName, at: Vector3) -> void:
	_event(&"point", at, last_player, last_stroke, {"team": winner, "reason": reason, "hits": rally_hits})
	serve_attempt = 1
	for call: StringName in score.award(winner):
		_event(&"call", at, last_player, last_stroke, {"reason": call, "team": winner})
	if score.mode == &"practice" and practice_feeds >= PRACTICE_FEEDS:
		score.finished = true
		_event(&"call", at, last_player, last_stroke, {"reason": &"practice_complete"})
	if score.finished:
		phase = &"over"
	else:
		_reset_point()


func _reset_point() -> void:
	phase = &"ready"
	_ready_at = tick + READY_TICKS
	_setup_positions()


## Contact slots are in front of the athlete. A volley and an overhead share the
## same interception logic, with different preparation angles and heights.
static func _slot(height: float) -> Vector2:
	return Vector2(0.60, 0.43) if height < 1.55 else Vector2(0.29, 0.275)


func _move_players() -> void:
	if tick >= _plan_at:
		_plan_at = tick + (12 - 2 * difficulty)
		_plan()
	for index: int in range(4):
		if not _active(index):
			continue
		var side: int = side_of(index)
		var target := Vector2((2.3 if index % 2 == 0 else -2.3) * side,
			side * (6.45 if _team(index) != _team(last_player) else 4.35))
		if index == receiver:
			target = _plan_position
		elif receiver >= 0 and _team(index) == _team(receiver):
			var other: float = _plan_position.x
			var lane: float = -1.0 if other > 0.0 else 1.0
			target = Vector2(clampf(other + lane * 4.2, -3.2, 3.2),
				side * clampf(absf(_plan_position.y) + 0.8, 3.5, 7.75))
		elif score.mode == &"training":
			target.x = 0.0
		players[index].move(side, target, humans[index], 1.0 if humans[index] else
			[0.87, 0.96, 1.05][difficulty])


## Plan interception from the same swept physics used for the real ball.
func _plan() -> void:
	var side: int = -side_of(last_player)
	var probe: Ball = ball.copy()
	var best: float = INF
	var choice: int = -1
	var destination: Vector2
	var predicted_bounces: int = bounces
	var minimum_z: float = 0.60
	var stationary_cost: float = INF
	var stationary_player: int = -1
	for horizon: int in range(1, 193 if serving else 133):
		var probe_events: Array[Dictionary] = probe.advance(seed_value)
		for contact: Dictionary in probe_events:
			if contact.type == &"floor" and Vector3(contact.position).z * side > 0.0:
				predicted_bounces += 1
		if predicted_bounces > 1 or probe.escaped:
			break
		if serving and predicted_bounces == 0:
			continue
		var p: Vector3 = probe.position
		if p.z * side < minimum_z or p.y < 0.24 or p.y > 2.40:
			continue
		var slot: Vector2 = _slot(p.y)
		for index: int in range(4):
			if not _active(index) or side_of(index) != side \
					or (_service_receiver >= 0 and index != _service_receiver):
				continue
			var athlete: Player = players[index]
			var rest: Vector2 = athlete.position
			var speed: float = athlete.velocity.length()
			var braking_time: float = speed / Player.BRAKING
			var coast: float = minf(braking_time, horizon * Ball.TICK)
			if humans[index] and braking_time > 0.0:
				rest += athlete.velocity * coast * (1.0 - 0.5 * coast / braking_time)
			var front: float = absf((p.z - rest.y) * side + slot.y)
			var lateral: float = absf(absf(p.x - rest.x) - slot.x)
			if (humans[index] or speed < 1.42) \
					and front <= maxf(0.030, absf(probe.velocity.z) * Ball.TICK * 0.55) and lateral <= 0.18:
				var wait: float = horizon * Ball.TICK + front * 0.5 + lateral * 0.4
				if wait < stationary_cost:
					stationary_cost = wait
					stationary_player = index
			if horizon % 3 != 0:
				continue
			for hand: float in [-1.0, 1.0]:
				var goal := Vector2(clampf(p.x - hand * slot.x, -4.74, 4.74),
					side * minf(9.4, p.z * side + slot.y))
				var available: float = horizon * Ball.TICK
				var drift: Vector2 = athlete.velocity * minf(available, 0.12) * 0.5
				var distance: float = goal.distance_to(athlete.position + drift)
				var reach_time: float = maxf(0.0, distance - 0.04) / (Player.TOP_SPEED * 0.88)
				var late: float = maxf(0.0, reach_time - available)
				var cost: float = available * 0.87 + distance * 0.15 + late * 3.6
				if humans[index]:
					var anchor: float = athlete.position.y + athlete.velocity.y * minf(available * 0.75, 0.18)
					cost += maxf(0.0, absf(goal.y - anchor) - 0.05) * 0.92
				if index != receiver:
					cost += 0.038
				if p.y > 1.55:
					cost += absf(p.y - 2.19) * 0.15
				if cost < best:
					best = cost
					choice = index
					destination = goal
	if stationary_player >= 0 and stationary_cost <= best + 0.16:
		choice = stationary_player
		destination = players[choice].position
	if choice != receiver and choice >= 0:
		_event(&"call", ball.position, choice, last_stroke, {"reason": &"receiver"})
	receiver = choice
	_plan_position = destination


## Share the exact return window with the presentation forecast.
func _return_reachable(index: int, before: Vector3) -> bool:
	var side: int = -side_of(last_player)
	var p: Vector3 = ball.position
	if p.z * side < -Ball.RADIUS or p.y < 0.19 or p.y > 2.45:
		return false
	if not _active(index) or side_of(index) != side or tick < players[index].recovery_until \
			or (serving and (bounces == 0 or (_forecasting and touched_net))):
		return false
	var slot: Vector2 = _slot(p.y)
	var athlete: Player = players[index]
	var lateral: float = absf(p.x - athlete.position.x)
	if lateral > slot.x + (0.25 if p.y < 1.55 else 0.24):
		return false
	var z: float = (p.z - athlete.position.y) * side + slot.y
	if humans[index]:
		var prev_z: float = (before.z - athlete.position.y) * side + slot.y
		var tolerance: float = maxf(0.025, absf(p.z - before.z) * 0.52)
		return absf(z) <= tolerance or z * prev_z <= 0.0
	var planar: float = Vector2(maxf(0.0, lateral - slot.x), z).length()
	return index == receiver and planar <= [0.15, 0.21, 0.27][difficulty]


func _try_return(before: Vector3) -> bool:
	for index: int in range(4):
		if not _return_reachable(index, before):
			continue
		var athlete: Player = players[index]
		var command: Dictionary
		if humans[index]:
			command = athlete.next_release(tick)
			if command.is_empty():
				continue
			athlete.releases.pop_front()
		elif _ai_has_time(athlete):
			command = _ai_command(index)
		else:
			continue
		var relative := Vector2(ball.position.x, ball.position.z) - athlete.position
		_return_ball(index, command, relative, _slot(ball.position.y))
		return true
	return false


## The serve drop gives the designated receiver time to set their racket.
## Late reads and running leave less time to swing on any return.
func _ai_has_time(athlete: Player) -> bool:
	var run: float = athlete.velocity.length() / Player.TOP_SPEED
	var prepared: float = [0.045, 0.110, 0.090][difficulty] if last_stroke == &"serve" else 0.0
	var required: float = [0.225, 0.138, 0.108][difficulty] + 0.085 * run
	return _ai_read + prepared >= required


func _ai_command(index: int) -> Dictionary:
	var roll: float = _random()
	var kind: StringName = &"drive"
	if roll < 0.14:
		kind = &"lob"
	elif roll < 0.29:
		kind = &"slice"
	elif roll < 0.41 and absf(ball.position.z) < 5.3:
		kind = &"drop"
	elif difficulty == 2 and roll < 0.46 and ball.position.y >= 1.55:
		kind = &"vibora"
	var side: int = side_of(index)
	var opponents: Vector2 = players[2 if index < 2 else 0].position
	var open_lane: float = -signf(opponents.x * side)
	var preferred: float = open_lane * _random() * (0.25 + 0.13 * difficulty)
	var aim: float = clampf(preferred + (_random() - 0.5) * 1.92, -1.10, 1.10)
	if kind == &"drop":
		# Short angles trade sideline margin for extra distance from a deep defender.
		aim = signf(aim) * lerpf(1.05 - 0.055 * difficulty, 1.145, minf(absf(aim), 1.0))
	var depth: float = lerpf(0.36, [1.12, 1.08, 1.06][difficulty], _random())
	var power: float = 0.39 + 0.20 * _random() + 0.035 * difficulty
	var sweet_spot: int = 21 if ball.position.y >= 1.55 else (17 if bounces > 0 else 14)
	var run: float = players[index].velocity.length() / Player.TOP_SPEED
	var read_error: float = (_ai_read - 0.5) * (26.0 - 2.0 * difficulty)
	var lead: int = sweet_spot + roundi(read_error - 4.5 * run)
	return {"tick": tick - lead, "shot": kind, "aim": aim, "depth": depth, "power": power}


func _return_ball(index: int, command: Dictionary, relative: Vector2, slot: Vector2) -> void:
	if serving and touched_net:
		_let(ball.position)
		return
	if _service_receiver >= 0 and index != _service_receiver:
		_point(_team(last_player), &"Wrong receiver", ball.position)
		return
	_service_receiver = -1
	var athlete: Player = players[index]
	var side: int = side_of(index)
	var hand: int = 1 if relative.x * side >= 0.0 else -1
	var kind: StringName = Stroke.kind_for(command.shot, ball.position.y, bounces > 0)
	var timing: float = Stroke.timing_for(tick - int(command.tick), ball.position.y, bounces > 0)
	var off_centre: float = absf(absf(relative.x) - slot.x)
	var stretch: float = clampf((off_centre - 0.07) * 2.5 + athlete.effort * 0.25, 0.0, 1.0)
	var assist: float = athlete.aim_assist if humans[index] else 0.72 + 0.10 * difficulty
	var quality: float = clampf(0.95 - absf(timing) * (0.7 - 0.36 * assist) - stretch * 0.30,
		0.15, 1.0)
	var target: Vector2 = Stroke.target_for(kind, side, float(command.aim), float(command.depth))
	if after_glass and kind == &"smash":
		target.y -= side * 0.6
	var face_error := Vector2.ZERO
	if not humans[index]:
		# A rushed swing comes through flatter. Lateral momentum and reach open the face.
		var run: Vector2 = athlete.velocity / Player.TOP_SPEED
		var reach: float = clampf((absf(relative.x) - slot.x) / 0.25, -1.0, 1.0)
		face_error.x = -side * (run.x * 0.039 + signf(relative.x) * reach * 0.038)
		face_error.y = -[0.145, 0.105, 0.085][difficulty] * timing - 0.027 * run.length() - 0.018 * stretch
		if kind == &"drop":
			# A late brush opens the face toward the sideline on an acute angle.
			var open_face: float = maxf(0.0, timing) * [0.26, 0.20, 0.19][difficulty]
			face_error.x -= side * signf(target.x) * open_face
	var pose: Dictionary = Stroke.strike(ball, kind, target, side, hand, float(command.power),
		quality, timing, stretch, athlete.velocity, seed_value + tick, face_error)
	_contact_forecast_tick = -1
	_landing_forecast_tick = -1
	last_player = index
	_last_hit_tick = tick
	last_stroke = kind
	serving = false
	touched_net = false
	bounces = 0
	after_glass = false
	rally_hits += 1
	athlete.recovery_until = tick + 20
	receiver = -1
	_plan_at = tick + 1
	_ai_read = _random()
	_event(&"hit", ball.position, index, kind, {"velocity": ball.velocity, "spin": ball.spin,
		"timing": timing, "racket": pose})


## Sweep the torso separately so absent or missed releases can lose a point.
func _body_contact(before: Vector3, end: Vector3) -> bool:
	var chord: Vector3 = end - before
	var ground := Vector2(chord.x, chord.z)
	for index: int in range(4):
		if not _active(index) or (index == last_player and tick - _last_hit_tick <= 3):
			continue
		var target: Vector2 = players[index].position
		var relative: Vector2 = Vector2(before.x, before.z) - target
		var fraction: float = 0.0
		if ground.length_squared() > 0.000001:
			fraction = clampf(-relative.dot(ground) / ground.length_squared(), 0.0, 1.0)
		var closest: Vector3 = before + chord * fraction
		if closest.y < 0.18 or closest.y > 1.80 or (relative + ground * fraction).length() > 0.25:
			continue
		if serving and bounces == 0 and _team(index) == _team(last_player):
			_fault(&"Body contact", closest)
		elif serving and touched_net and bounces > 0:
			_let(closest)
		else:
			_point(1 - _team(index), &"Body contact", closest)
		return true
	return false
