## Deterministic 120 Hz court, rules and athlete simulation for the 3D presentation.
extends RefCounted

const Ball := preload("res://scripts/padel3d/ball.gd")
const Stroke := preload("res://scripts/padel3d/stroke.gd")
const Player := preload("res://scripts/padel3d/player.gd")
const Score := preload("res://scripts/padel3d/score.gd")
const AIProfile := preload("res://scripts/padel3d/ai_profile.gd")
const Power := preload("res://scripts/padel_power.gd")
const PRACTICE_FEEDS: int = 20
## The machine stands here and throws these in turn: velocity and spin, as measured from the original.
const MACHINE := Vector3(0.0, 1.28, -8.92)
const FEEDS: Array[Array] = [
	[Vector3(0.45, 5.94, 13.34), Vector3(35.3, -7.4, 2.1)], [Vector3(-1.55, 4.80, 14.31), Vector3(-92.1, -33.1, 1.1)],
	[Vector3(1.83, 5.55, 16.88), Vector3(88.6, -5.8, -7.8)], [Vector3(-0.47, 8.77, 10.88), Vector3(-20.5, -2.5, 1.2)],
	[Vector3(2.97, 5.95, 13.01), Vector3(35.0, -7.4, -4.6)], [Vector3(-2.30, 5.98, 16.82), Vector3(87.9, -5.7, 14.0)]]
const FEED_PAUSE_TICKS: int = 98
const READY_TICKS: int = 42
const POINT_TICKS: int = 108
const RETRY_TICKS: int = 60
## Long enough to see who ran off with the ball.
const STOLEN_TICKS: int = 160
## A tap may end a break once this much of it has been seen.
const SKIP_AFTER_TICKS: int = 42
const POINT_BRAKE_TICKS: int = 18
const SERVE_DROP_TICKS: int = 84
const SERVE_HAND_HEIGHT: float = 1.22
const SERVE_DROP_SPEED: float = -0.12
const PREDICTION_TICKS: int = 480
## As far ahead as the timing bar shows (match3d.gd BAR_TICKS), and a little more.
const ETA_LOOKAHEAD: int = 112
const ETA_STEPS: int = 12
const LAUNCH_PATH_TICKS: int = 72
const NO_CONTACTS: Array[Dictionary] = []
## A pair holds the net or the back of the court together, in metres from the net. Where it goes
## after its own shot, how the computer picks a shot and where it aims were counted on a couple of
## thousand points of the original.
const NET_POST: float = 2.8
const BACK_POST: float = 7.5
const POST_WIDTH: float = 2.2
## From this close to the net a pair stays up after a flat or sliced ball.
const HOLDS_NET: float = 5.0
## A lob met this deep was good: the pair that hit it comes up behind it.
const GOOD_LOB: float = 6.4
## A ball that lands deeper than this is better played off the back glass than on the rise.
const LEAVES_DEEP: float = 3.5
## Under less pressure than this a player has the time to set up an overhead.
const PREPARED: float = 0.62
## A lob hangs in the air: whoever waits for it misses it less often than a ball struck at them.
const LOB_ERRORS: float = 0.6
const HALF_VOLLEY: float = 1.6
## What a PETARDA does to the player who has to return it.
const PETARDA_PRESSURE: float = 0.30
const PETARDA_ERRORS: float = 2.8
## And how far a late or early answer to one opens the racket (radians at the edge of the window).
const PETARDA_FACE: float = 0.16
const PETARDA_KINDS: Array[StringName] = [&"drive", &"volley", &"smash"]
const STEP_ASIDE: float = 0.55
## The part of a misread that ends on the player's own body.
const INTO_BODY: float = 0.012
## How far from the ball's line a player has to stand not to be hit by it.
const CLEAR_OF_BODY: float = 0.34
## A lob is met in the air whenever it can be, with the arm not quite at its full reach.
const LOB_BOUNCES: float = 0.9
const AI_HIGHEST: float = 2.28
const HUMAN_HIGHEST: float = 2.45
const LOWEST_CONTACT: float = 0.19
## And from the back of the court a low ball is left to bounce.
const BACK_VOLLEY: float = 0.8
const SETTLE_TICKS: int = 6
const COMMIT_TICKS: int = 24
const SWITCH_TICKS: int = 8
const CALL_TICKS: int = 6
const CONTACT_WINDOW: int = 3
const HUMAN_HANDOFF: float = 0.035
const GLASS_DEPTH: float = 4.5
const HUMAN_GLASS_PREFERENCE: float = 0.29
## The share of each shot where the ball is met: in the air or after its bounce, above or below the
## shoulder, the hitter up or back, the other pair up or back.
const CHOICES: Dictionary = {
	&"high_net": {&"smash": 0.59, &"bandeja": 0.26, &"vibora": 0.15},
	&"high_ready": {&"smash": 0.80, &"vibora": 0.12, &"bandeja": 0.08},
	&"high_back": {&"bandeja": 0.40, &"smash": 0.39, &"vibora": 0.21},
	&"high_passed": {&"bandeja": 0.50, &"vibora": 0.30, &"smash": 0.20},
	&"volley_net": {&"drive": 0.81, &"drop": 0.19},
	&"volley_duel": {&"drive": 0.98, &"slice": 0.02},
	&"volley_back": {&"drive": 0.45, &"lob": 0.44, &"slice": 0.11},
	&"low": {&"lob": 0.43, &"drive": 0.30, &"slice": 0.27},
	&"low_open": {&"drive": 0.58, &"slice": 0.20, &"drop": 0.12, &"lob": 0.10},
}
## Costa bot control. Serve odds, rally odds, increment per hit and maximum rally odds.
const MISREADS: Array[Array] = [[0.17, 0.02, 0.029, 0.31], [0.12, 0.01, 0.021, 0.22], [0.06, 0.0, 0.012, 0.12]]
const SERVE_POWER: Array[float] = [0.62, 0.70, 0.74]
const SECOND_SERVE_POWER: float = 0.8
## A missed serve: how far the face turns down (radians), and how deep a long one is aimed (the line is at 6.95 m).
const SERVE_DUMP: float = 0.14
const SERVE_LONG: float = 8.2
const AIMS: Dictionary = {
	&"drive": [0.14, 5.6, 7.9, [0.78, 0.88, 0.97]],
	&"volley": [0.56, 3.8, 8.0, [1.0, 1.0, 1.0]],
	&"slice": [0.17, 4.9, 7.6, [0.36, 0.38, 0.40]],
	&"lob": [0.55, 4.2, 8.2, [0.78, 0.78, 0.78]],
	&"drop": [0.72, 1.9, 2.9, [0.24, 0.26, 0.28]],
	&"smash": [0.13, 2.8, 5.6, [0.66, 0.78, 0.94]],
	&"bandeja": [0.27, 6.8, 8.5, [0.42, 0.56, 0.72]],
	&"vibora": [0.79, 6.7, 8.3, [0.42, 0.58, 0.75]],
}


## All branches of one unreturned flight use the same swept positions and contacts.
## Samples only depend on the ball at launch and the court seed.
class Flight:
	var probe: Ball
	var origin: int
	var seed_value: int
	var positions: PackedVector3Array = []
	var velocities: PackedVector3Array = []
	var contacts: Dictionary = {}
	var impact_ticks: Array[int] = []

	func _init(launch: Ball, at: int, court_seed: int) -> void:
		probe = launch.copy()
		origin = at
		seed_value = court_seed
		positions.append(launch.position)
		velocities.append(launch.velocity)

	func extend() -> void:
		var at: int = origin + positions.size()
		var impacts: Array[Dictionary] = probe.advance(seed_value)
		if not impacts.is_empty():
			contacts[at] = impacts
			impact_ticks.append(at)
		positions.append(probe.position)
		velocities.append(probe.velocity)

	func copy() -> Flight:
		var result := Flight.new(probe, origin, seed_value)
		result.positions = positions.duplicate()
		result.velocities = velocities.duplicate()
		result.contacts = contacts.duplicate()
		result.impact_ticks.assign(impact_ticks)
		return result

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
## How many balls the machine holds (the target challenge takes fewer).
var practice_balls: int = PRACTICE_FEEDS
var last_stroke: StringName = &""
var serving: bool = false
var touched_net: bool = false
var after_glass: bool = false
var _glass_at: int = -1
var _wall_contacts: int
var receiver: int = -1
var _ready_at: int = READY_TICKS
var _last_hit_tick: int = -100
var _service_command: Dictionary = {}
var _serve_at: int = 0
var _service_receiver: int = -1
var _plan_at: int = 0
var _plan_position: Vector2
var _intent: Dictionary = {}
var _receiver_since: int
var _announced: int = -1
var _support_lane: float
var _human_window_owner: int = -1
var _human_match: bool
var _assisted_pair: bool
var _ai_read: float = 1.0
var _missed_swing: int
var _serve_placement: float
var _profiles: Array[Dictionary] = []
## The power bar and its PETARDA (padel_power.gd). Off, the match is plain padel.
var power_on: bool = false
## How full each pair's bar is, and whether the ball in the air is a PETARDA.
var bars: Array[float] = [0.0, 0.0]
var petarda: bool = false
## What the rival pair likes to play: factors on the shares of CHOICES (padel_pairs.gd).
var _tastes: Dictionary = {}
## They come up to the net behind every ball and leave the back of the court open.
var _love_net: bool = false
var _speeds: PackedFloat64Array = [1.0, 1.0, 1.0, 1.0]
var _reaches: PackedFloat64Array = [0.0, 0.0, 0.0, 0.0]
## Where each pair stands when it is not playing the ball.
var _post: Array[float] = [BACK_POST, BACK_POST]
var _ai_speed: float
var _ai_reach: float
var _rng: int
var _events: Array[Dictionary] = []
var _flight: Flight
var _forecasting: bool = false
var _shadow: RefCounted
var _plans: Dictionary = {}
## Coming contacts per player: tick, ball height, then how far right and forward of the player it is.
var _contacts: Array[PackedVector4Array] = [[], [], [], []]
## The same from before the stick last moved, for the HUD and the rackets only.
var _kept: Array[PackedVector4Array] = [[], [], [], []]
var _landing_rules: RefCounted
var _landing_index: int = 0
var _landing_done: bool = false
var _landing_point: Vector3 = Vector3.INF
var _point_start: int
## Optional live-only observer. Copies and forecast branches have no observer.
var diagnostics: RefCounted


func _init(mode: StringName = &"quick", initial_seed: int = 1, level: int = 1,
		human_players: Array[bool] = [true, false, false, false]) -> void:
	score.mode = mode if Score.MODES.has(mode) else &"quick"
	score.points = score.opening()
	seed_value = initial_seed
	_rng = initial_seed & 0x7fffffff
	difficulty = clampi(level, 0, 2)
	_ai_speed = [0.87, 0.96, 1.05][difficulty]
	_ai_reach = [0.15, 0.18, 0.20][difficulty]
	for index: int in range(4):
		players.append(Player.new())
		humans.append(human_players[index] if index < human_players.size() else false)
		_human_match = _human_match or (humans[index] and _active(index))
	for index: int in range(4):
		_assisted_pair = _assisted_pair or (_human_match and _active(index) and not humans[index])
		var teammate: bool = humans[index ^ 1] and _active(index ^ 1)
		var profile: Dictionary = AIProfile.PARTNER if teammate else AIProfile.RIVALS[difficulty]
		_profiles.append(profile)
		_speeds[index] = 1.0 if humans[index] else (float(profile.speed) if _human_match else _ai_speed)
		_reaches[index] = float(profile.reach) if _human_match else _ai_reach
	_setup_positions()


## Start from a match that is already some games old.
## `served` (games served in the whole match) and `ends` can't be told from the score once a set is
## over, so the save carries them; without them they follow from the games.
func resume(games: Vector2i, sets: Vector2i = Vector2i.ZERO, served: int = -1, ends: int = 0) -> void:
	var played: int = games.x + games.y
	score.games = games
	score.sets = sets
	score.service_game = served if served >= 0 else played
	score.points = score.opening()
	# The ends change after the first game and then after every second one.
	score.ends = ends if ends != 0 else (1 if ((played + 1) / 2) % 2 == 0 else -1)
	_setup_positions()


## Give the pair across the net its own way of playing on top of the level: factors for its profile
## (`speed`, `aim`, `read_error`...), for the shots it picks (`tastes`), and how full its bar starts.
func set_rivals(style: Dictionary) -> void:
	for index: int in [2, 3]:
		var own: Dictionary = _profiles[index].duplicate()
		for key: String in style.get("profile", {}):
			own[key] = float(own[key]) * float(style.profile[key])
		_profiles[index] = own
		_speeds[index] = float(own.speed) if _human_match and not humans[index] else _speeds[index]
	_tastes = style.get("tastes", {})
	_love_net = bool(style.get("net", false))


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
	if _forecasting:
		return
	var event: Dictionary = {"type": kind, "tick": tick, "position": at,
		"player": index, "stroke": stroke}
	event.merge(detail)
	_events.append(event)


## A complete state branch, including buffered inputs and the private random stream.
func copy() -> RefCounted:
	var result: RefCounted = _copy_state()
	result._flight = _flight.copy() if _flight != null else null
	result._plans = _plans.duplicate()
	result._contacts = _contacts.duplicate(true)
	result._kept = _kept.duplicate(true)
	result._landing_point = _landing_point
	result._landing_done = _landing_done
	result._landing_index = _landing_index
	if _landing_rules != null:
		result._landing_rules = _landing_rules._copy_state()
		result._landing_rules._forecasting = true
	if _shadow != null:
		result._shadow = _shadow._copy_state()
		result._shadow._forecasting = true
		result._shadow._flight = result._flight
		result._shadow._plans = result._plans
		result._shadow._contacts = result._contacts
	return result


func _copy_state() -> RefCounted:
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
	result.practice_balls = practice_balls
	result.last_stroke = last_stroke
	result.serving = serving
	result.touched_net = touched_net
	result.after_glass = after_glass
	result._glass_at = _glass_at
	result._wall_contacts = _wall_contacts
	result.receiver = receiver
	result._ready_at = _ready_at
	result._last_hit_tick = _last_hit_tick
	result._service_command = _service_command.duplicate(true)
	result._serve_at = _serve_at
	result._service_receiver = _service_receiver
	result._plan_at = _plan_at
	result._plan_position = _plan_position
	result._intent = _intent
	result._receiver_since = _receiver_since
	result._announced = _announced
	result._support_lane = _support_lane
	result._human_window_owner = _human_window_owner
	result._ai_read = _ai_read
	result._missed_swing = _missed_swing
	result._serve_placement = _serve_placement
	result._post.assign(_post)
	result._profiles = _profiles
	result._speeds = _speeds
	result._tastes = _tastes
	result._love_net = _love_net
	result.power_on = power_on
	result.bars.assign(bars)
	result.petarda = petarda
	result._rng = _rng
	result._point_start = _point_start
	return result


## Resume a live feed at an externally supplied ball and player state.
func start_rally(last: int, floor_count: int = 0, glass_seen: bool = false) -> void:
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
	_glass_at = tick if glass_seen else -1
	receiver = -1
	_plan_at = tick
	_ai_read = 1.0
	_begin_flight()
	# A resumed state has no preceding flight ticks in which to prepare the HUD.
	# Prime a separate branch so callers may still complete the fixture before stepping.
	var probe: RefCounted = _copy_state()
	probe._begin_flight()
	probe._prepare_eta(PREDICTION_TICKS, PREDICTION_TICKS)
	probe._prepare_landing(PREDICTION_TICKS)
	_contacts = probe._contacts
	_landing_point = probe._landing_point


## Advance exactly one tick. Input maps use stable player indices as keys.
func step(inputs: Dictionary = {}) -> Array[Dictionary]:
	_events = []
	tick += 1
	if phase == &"over":
		return _events
	var steering_changed: bool = false
	for index: int in range(4):
		if humans[index] and _active(index) and inputs.has(index):
			var athlete: Player = players[index]
			var prior_stick: Vector2 = athlete.stick
			var prior_assist: float = athlete.movement_assist
			athlete.input(inputs[index], tick - 1, phase == &"rally" or (
				(phase == &"ready" or phase == &"point") and not score.finished and index == score.server()))
			var manual: bool = athlete.stick.length_squared() >= Player.STICK_DEADZONE_SQUARED
			var was_manual: bool = prior_stick.length_squared() >= Player.STICK_DEADZONE_SQUARED
			if manual != was_manual or (manual and athlete.stick != prior_stick) \
					or (not manual and athlete.movement_assist != prior_assist):
				# What was forecast under the old stick is shown until the new forecast gets that far.
				for who: int in range(4):
					if not _contacts[who].is_empty():
						_kept[who] = _contacts[who]
				_reset_eta()
				if _assisted_pair and phase == &"rally" and (manual != was_manual or not manual):
					_plan_at = mini(_plan_at, tick)
				steering_changed = steering_changed or manual
		if humans[index]:
			players[index].expire_releases(tick)

	if phase == &"point":
		_between_points()
		return _events

	if phase == &"ready":
		if tick >= _ready_at or (score.mode != &"practice" and humans[score.server()]):
			_open_point()
		return _events

	if phase == &"serve":
		_serve_toss()
		return _events

	_step_rally()
	if phase == &"rally" and _last_hit_tick != tick:
		# The first live plan follows a hit. Give it part of this tick's budget.
		# A changing stick invalidates projected movement. Build the landing anyway.
		var budget: int = 6 if tick - _last_hit_tick == 1 else ETA_STEPS
		if not steering_changed:
			_prepare_eta(ETA_LOOKAHEAD, budget)
		_prepare_landing(budget)
	return _events


func _step_rally() -> void:
	_move_players()
	var before: Vector3 = ball.position
	var contacts: Array[Dictionary]
	if _forecasting:
		_extend_flight(tick)
		ball.position = _flight.positions[tick - _flight.origin]
		ball.velocity = _flight.velocities[tick - _flight.origin]
		contacts = _flight.contacts.get(tick, NO_CONTACTS)
	else:
		contacts = ball.advance(seed_value)
	var segment_start: Vector3 = before
	for contact: Dictionary in contacts:
		if not _forecasting and contact.type == &"floor":
			_reset_landing()
		if _body_contact(segment_start, contact.position):
			return
		segment_start = contact.position
		_event(contact.type, contact.position, last_player, last_stroke, contact)
		_apply_contact(contact)
		if phase != &"rally":
			return
	# A return is evaluated at the end of the fixed tick, after any court contacts.
	if _assisted_pair and receiver >= 0 and humans[receiver] and (
			_service_receiver < 0 or _service_receiver == receiver) and not (serving and touched_net) \
			and _return_reachable(receiver, before):
		_human_window_owner = receiver
	var struck: bool = false
	if _forecasting:
		struck = _observe_contacts(before)
		if struck:
			phase = &"point"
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


## Predict the next floor contact on the receiving side if the ball goes unreturned.
func landing() -> Vector3:
	return _landing_point if phase == &"rally" else Vector3.INF


## Count future ticks to the first reachable contact under the current controls.
func contact_eta(player: int) -> int:
	if player < 0 or player >= players.size() or not _active(player):
		return -1
	if phase == &"serve":
		return _serve_at - tick if player == score.server() else -1
	var contact: Vector4 = _next_contact(player)
	return int(contact.x) - tick if contact.x >= 0 else -1


## Whether the ball touches glass or mesh in the next `ticks` ticks if nobody plays it.
func wall_before(ticks: int) -> bool:
	if _flight == null:
		return false
	_extend_flight(tick + ticks)
	for at: int in _flight.impact_ticks:
		if at > tick and at <= tick + ticks:
			for contact: Dictionary in _flight.contacts.get(at, NO_CONTACTS):
				if contact.type == &"glass" or contact.type == &"fence":
					return true
	return false


## Where the ball meets the player's racket next, from their feet: right, up, forward; INF if unknown.
## The animation aims the racket with it; the rules never read it.
func contact_reach(player: int) -> Vector3:
	if player < 0 or player >= players.size() or not _active(player):
		return Vector3.INF
	var contact: Vector4 = _next_contact(player)
	if contact.x < 0:
		return Vector3.INF
	return Vector3(contact.z, contact.y, contact.w)


## Use the same height threshold as the racket slot and the overhead timing window.
func is_high(player: int) -> bool:
	return player >= 0 and player < players.size() and _next_contact(player).y >= 1.55


func _next_contact(player: int) -> Vector4:
	if phase == &"rally":
		for contact: Vector4 in _contacts[player]:
			if contact.x > tick:
				return contact
		for contact: Vector4 in _kept[player]:
			if contact.x > tick and (_shadow == null or contact.x > _shadow.tick):
				return contact
	return Vector4(-1, 0, 0, 0)


func _begin_flight() -> void:
	_intent = {}
	_missed_swing = 0
	_serve_placement = 0.0
	_wall_contacts = int(_glass_at >= 0)
	_announced = -1
	_support_lane = 0.0
	_human_window_owner = -1
	_kept = [[], [], [], []]
	_flight = Flight.new(ball, tick, seed_value)
	_reset_eta()
	_reset_landing()


func _reset_eta() -> void:
	_shadow = null
	_plans = {}
	_contacts = [[], [], [], []]


func _reset_landing() -> void:
	_landing_rules = null
	_landing_done = false
	_landing_point = Vector3.INF
	_landing_index = _flight.impact_ticks.bsearch(tick + 1)


func _extend_flight(until: int) -> void:
	while _flight.origin + _flight.positions.size() <= until:
		_flight.extend()


## Advance a no-return branch under the current movement controls. Its plans can
## be used by the live match because releases do not change movement until a hit.
func _prepare_eta(lookahead: int, budget: int) -> void:
	if _shadow == null:
		_contacts = [[], [], [], []]
		_shadow = _copy_state()
		_shadow._forecasting = true
		_shadow._flight = _flight
		_shadow._plans = _plans
		_shadow._contacts = _contacts
	for frame: int in range(budget):
		if _shadow.phase != &"rally" or _shadow.tick >= tick + lookahead:
			break
		_shadow.tick += 1
		_shadow._step_rally()


func _prepare_landing(budget: int) -> void:
	if _landing_done:
		return
	_scan_landing()
	var end: int = _flight.origin + _flight.positions.size() - 1
	if not _landing_done and end < _flight.origin + PREDICTION_TICKS:
		_extend_flight(mini(end + budget, _flight.origin + PREDICTION_TICKS))
		_scan_landing()


## Use the same court rules as a live rally, with no athlete interceptions.
func _scan_landing() -> void:
	var side: int = -side_of(last_player)
	while _landing_index < _flight.impact_ticks.size():
		var at: int = _flight.impact_ticks[_landing_index]
		_landing_index += 1
		for contact: Dictionary in _flight.contacts[at]:
			if contact.type == &"floor" and Vector3(contact.position).z * side > 0.0:
				_landing_point = contact.position
				_landing_done = true
				return
			if _landing_rules == null:
				_landing_rules = _copy_state()
				_landing_rules._forecasting = true
			_landing_rules._apply_contact(contact)
			if _landing_rules.phase != &"rally":
				_landing_done = true
				return


func _observe_contacts(before: Vector3) -> bool:
	var ai_contact: bool = false
	var first: int = 2 - 2 * _team(last_player)
	for index: int in range(first, first + 2):
		if (_service_receiver < 0 or index == _service_receiver) and _return_reachable(index, before):
			if not humans[index]:
				if not _ai_contact_ready(index, before):
					continue
				if _misses_serve(index):
					_missed_swing |= 1 << index
				else:
					ai_contact = ai_contact or not _misread()
			var away: Vector2 = Vector2(ball.position.x, ball.position.z) - players[index].position
			away *= side_of(index)
			_contacts[index].append(Vector4(tick, ball.position.y, away.x, -away.y))
	return ai_contact


func _setup_positions() -> void:
	for index: int in range(4):
		players[index].velocity = Vector2.ZERO
		players[index].releases.clear()
		players[index].recovery_until = 0
		players[index].position = _starting_position(index)
	_hold_ball()


func _starting_position(index: int) -> Vector2:
	if score.mode == &"practice" and index == 0:
		return Vector2(0.0, 6.0)
	var server: int = score.server()
	var box: int = score.service_box()
	var side: int = side_of(server)
	if index == server:
		return Vector2(1.94 * box * side, 7.88 * side)
	if _team(index) == _team(server):
		return Vector2(-2.45 * box * side, 3.34 * side)
	if index == _receiving_player():
		return Vector2(-2.52 * box * side, -8.15 * side)
	return Vector2(2.45 * box * side, -7.54 * side)


func _hold_ball() -> void:
	petarda = false
	var server: int = score.server()
	var box: int = score.service_box()
	var side: int = side_of(server)
	ball = Ball.new()
	ball.position = Vector3(players[server].position.x + 0.52 * side, SERVE_HAND_HEIGHT,
		players[server].position.y - 0.48 * side)
	if score.mode == &"practice":
		ball.position = MACHINE


## The diagonal receiver's identity follows the service box, even after changing ends.
func _receiving_player() -> int:
	var receiver_team: int = 1 - _team(score.server())
	return receiver_team * 2 + int(score.mode != &"training" and score.service_box() < 0)


func _open_point() -> void:
	var server: int = score.server()
	var athlete: Player = players[server]
	var command: Dictionary = {}
	if score.mode != &"practice" and humans[server]:
		command = athlete.valid_release(tick)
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
	var server: int = score.server()
	phase = &"rally"
	bounces = 0
	touched_net = false
	after_glass = false
	_glass_at = -1
	receiver = -1
	_plan_at = tick + 1
	_ai_read = _random()
	rally_hits = 1
	if score.mode == &"practice":
		last_player = 2
		last_stroke = &"feed"
		serving = false
		practice_feeds += 1
		var feed: Array = FEEDS[(practice_feeds - 1) % FEEDS.size()]
		ball.velocity = feed[0] + Vector3(0.36 * (_random() - 0.5), 0.0, 0.0)
		ball.spin = feed[1]
	else:
		last_player = server
		last_stroke = &"serve"
		serving = true
		_post[1 - _team(server)] = BACK_POST
		_take_post(server, &"serve")
		var side: int = side_of(server)
		var box: int = score.service_box()
		_service_receiver = _receiving_player()
		var aim: float = float(command.get("aim", 2.0 * _random() - 1.0))
		var depth: float = float(command.get("depth", 0.7))
		if humans[server]:
			Stroke.serve(ball, side, box, aim, depth, float(command.power))
		else:
			# Two serves in three go for the glass, the rest down the middle.
			var across: float = lerpf(3.0, 4.35, _random()) if aim > -0.4 else lerpf(0.4, 1.3, _random())
			var target := Vector2(-side * box * across, -side * lerpf(5.0, 6.7, _random()))
			var power_level: int = _profiles[server].power_level if _human_match else difficulty
			var serve_power: float = SERVE_POWER[power_level]
			var face := Vector2.ZERO
			if _human_match:
				if serve_attempt == 2:
					# The second serve is slower and stays away from the lines.
					target = Vector2(-side * box * lerpf(1.6, 3.1, _random()), -side * lerpf(5.1, 5.9, _random()))
					serve_power *= SECOND_SERVE_POWER
				if _random() < float(_profiles[server]["first_fault" if serve_attempt == 1 else "second_fault"]):
					# A real miss of the ball, left to the court's own rules: half dumped into the net, half long.
					if _random() < 0.5:
						face.y = -SERVE_DUMP
					else:
						target.y = -side * SERVE_LONG
			Stroke.strike(ball, &"serve", target, side, box, serve_power,
				1.0, 0.0, 0.0, Vector2.ZERO, seed_value + tick, face)
	_last_hit_tick = tick
	_begin_flight()
	_extend_flight(tick + LAUNCH_PATH_TICKS)
	_hit_event(last_player, last_stroke, command,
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
					_serve_placement = absf(at.x)
					_plan_at = tick + 1
				return
			if bounces > 0:
				_point(team, &"Double bounce", at)
			elif at.z * side >= 0.0:
				_point(1 - team, &"Net" if touched_net else &"Short", at)
			else:
				bounces = 1
				if score.mode == &"practice" and last_player == 0:
					_point(0, &"In", at)
		&"glass", &"fence":
			after_glass = true
			if bounces > 0 and at.z * side < 0.0:
				_wall_contacts += 1
				if contact.type == &"glass":
					_glass_at = tick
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
	if _forecasting:
		phase = &"point"
		return
	_event(&"fault", at, last_player, last_stroke, {"reason": reason, "attempt": serve_attempt})
	if serve_attempt == 1:
		serve_attempt = 2
		_start_break(RETRY_TICKS)
	else:
		_point(1 - _team(last_player), &"Double fault", at, RETRY_TICKS)


func _let(at: Vector3) -> void:
	if _forecasting:
		phase = &"point"
		return
	_event(&"call", at, last_player, last_stroke, {"reason": &"let", "attempt": serve_attempt})
	_start_break(RETRY_TICKS)


## Something that isn't padel stopped the ball in a rally (guest3d.gd's boar): the point is played again
## by the same server, from the first serve. False when no ball is in play.
func let_again() -> bool:
	if phase != &"rally":
		return false
	serve_attempt = 1
	_start_break(STOLEN_TICKS)
	return true


func _point(winner: int, reason: StringName, at: Vector3, delay: int = POINT_TICKS) -> void:
	if _forecasting:
		phase = &"point"
		return
	if diagnostics != null:
		diagnostics.point(self)
	_event(&"point", at, last_player, last_stroke, {"team": winner, "reason": reason, "hits": rally_hits})
	serve_attempt = 1
	for call: StringName in score.award(winner):
		_event(&"call", at, last_player, last_stroke, {"reason": call, "team": winner})
	if score.mode == &"practice" and practice_feeds >= practice_balls:
		score.finished = true
		_event(&"call", at, last_player, last_stroke, {"reason": &"practice_complete"})
	_start_break(delay)


## Keep the dead ball in play visually while the new score and service roles are set.
func _start_break(duration: int) -> void:
	phase = &"point"
	_point_start = tick
	_ready_at = tick + duration
	for index: int in range(4):
		players[index].releases.clear()
		players[index].recovery_until = 0
	_flight = null
	_reset_eta()
	_landing_rules = null


## The player has seen enough of the dead ball: open the next point now. False while it is too early.
func skip_break() -> bool:
	if phase != &"point" or tick - _point_start < SKIP_AFTER_TICKS or score.finished:
		return false
	_ready_at = mini(_ready_at, tick + 1)
	return true


func _between_points() -> void:
	for contact: Dictionary in ball.advance(seed_value):
		_event(contact.type, contact.position, last_player, last_stroke, contact)
	var elapsed: int = tick - _point_start
	for index: int in range(4):
		if not _active(index):
			continue
		var athlete: Player = players[index]
		if elapsed <= POINT_BRAKE_TICKS:
			athlete.velocity = athlete.velocity.move_toward(Vector2.ZERO, Player.BRAKING * Ball.TICK)
			athlete.position += athlete.velocity * Ball.TICK
			athlete.position = athlete.position.clamp(Vector2(-4.74, -9.4), Vector2(4.74, 9.4))
		else:
			# Everyone stands where they stopped; the next point opens with them in place.
			athlete.velocity = Vector2.ZERO
	if tick < _ready_at:
		return
	if score.finished:
		phase = &"over"
		return
	for index: int in range(4):
		players[index].velocity = Vector2.ZERO
		players[index].position = _starting_position(index)
	_hold_ball()
	phase = &"ready"
	if score.mode == &"practice":
		_ready_at = tick + FEED_PAUSE_TICKS
	else:
		_open_point()


## Contact slots are in front of the athlete. A volley and an overhead share the
## same interception logic, with different preparation angles and heights.
static func _slot(height: float) -> Vector2:
	return Vector2(0.60, 0.43) if height < 1.55 else Vector2(0.29, 0.275)


func _move_players() -> void:
	if tick >= _plan_at:
		var planning_index: int = receiver if receiver >= 0 else (1 - _team(last_player)) * 2 + 1
		_plan_at = tick + (int(_profiles[planning_index].interval) if _assisted_pair else 12 - 2 * difficulty)
		if not _forecasting and _plans.has(tick):
			var plan: Variant = _plans[tick]
			_plans.erase(tick)
			if _assisted_pair:
				_set_intent(plan)
			else:
				_set_plan(int(plan.x), Vector2(plan.y, plan.z))
		else:
			_plan()
			if _forecasting:
				_plans[tick] = _intent if _assisted_pair else Vector3(receiver, _plan_position.x, _plan_position.y)
	if _assisted_pair and receiver >= 0 and receiver != _announced and tick - _receiver_since >= CALL_TICKS:
		_announced = receiver
		_event(&"call", ball.position, receiver, last_stroke, {"reason": &"receiver"})
	for index: int in range(4):
		if not _active(index):
			continue
		var side: int = side_of(index)
		var target := Vector2((POST_WIDTH if index % 2 == 0 else -POST_WIDTH) * side, side * _post[_team(index)])
		if index == receiver:
			target = _out_of_the_way(index)
		elif receiver >= 0 and _team(index) == _team(receiver):
			target = _support_target(side)
		elif score.mode == &"training":
			target.x = 0.0
		players[index].move(side, target, humans[index], _speeds[index])


func _support_target(side: int) -> Vector2:
	var other: float = _plan_position.x
	var depth: float = clampf(absf(_plan_position.y) + 0.4, NET_POST, BACK_POST)
	if not _assisted_pair:
		return Vector2(clampf(other + (-4.2 if other > 0.0 else 4.2), -3.2, 3.2), side * depth)
	var lane: float = _support_lane
	var x: float = clampf(other + lane * 4.0, -3.4, 3.4)
	var cover: Vector4 = _intent.get("cover", Vector4(0, 0, -1, -INF))
	if _human_window_owner < 0 and cover.z >= tick and cover.w >= -4.0 and _intent.slack < 0.0:
		return Vector2(cover.x, cover.y)
	if absf(x - other) < 1.35 or (last_stroke == &"lob" and absf(ball.position.z) > 5.2):
		depth = clampf(maxf(depth, absf(_plan_position.y) + 1.35), 5.2 if last_stroke == &"lob" else NET_POST, 8.7)
	return Vector2(x, side * depth)


## A player who lets the ball go to the glass first steps out of its line.
func _out_of_the_way(index: int) -> Vector2:
	var target: Vector2 = _plan_position
	var at: Vector2 = players[index].position
	var overhead: bool = last_stroke == &"smash" or last_stroke == &"vibora" or last_stroke == &"bandeja"
	var waiting: bool = _intent.get("glass", -1) > _glass_at
	if absf(ball.velocity.z) < 1.0 or (not waiting and (
			serving or not (overhead or bounces > 0) or (humans[index] and (after_glass or bounces == 0))
			or (_human_match and not humans[index]))):
		return target
	var until: float = (at.y - ball.position.z) / ball.velocity.z
	if until <= 0.0 or until > 0.6 or ball.position.y + ball.velocity.y * until - 4.9 * until * until > 1.75:
		return target
	var line: float = ball.position.x + ball.velocity.x * until
	if absf(line - target.x) < STEP_ASIDE:
		target.x = line + (STEP_ASIDE if at.x >= line else -STEP_ASIDE)
		if absf(target.x) > 4.7:
			target.x = line - signf(line) * STEP_ASIDE
	return target


## Plan interception from the same swept physics used for the real ball.
func _plan() -> void:
	if diagnostics != null:
		diagnostics.uncached_plans += 1
	if _assisted_pair:
		_plan_pair()
	else:
		_plan_bots()


## Preserve the four-bot Costa control and its random draw order.
func _plan_bots() -> void:
	var side: int = -side_of(last_player)
	var candidates: Array[int] = []
	var brake_times: PackedFloat64Array = [0.0, 0.0, 0.0, 0.0]
	var can_wait: Array[bool] = [false, false, false, false]
	for index: int in range(4):
		if _active(index) and side_of(index) == side \
				and (_service_receiver < 0 or index == _service_receiver):
			candidates.append(index)
			var speed: float = players[index].velocity.length()
			brake_times[index] = speed / Player.BRAKING if humans[index] else 0.0
			can_wait[index] = humans[index] or speed < 1.42
	var best: float = INF
	var choice: int = -1
	var destination: Vector2
	var met: float = 0.0
	var stationary_met: float = 0.0
	var predicted_bounces: int = bounces
	var stationary_cost: float = INF
	var stationary_player: int = -1
	var rushed: bool = not serving and bounces > 0 and not after_glass and absf(ball.position.z) > LEAVES_DEEP
	# Planning runs before the current tick's sweep.
	var offset: int = tick - 1 - _flight.origin
	for horizon: int in range(1, 193 if serving else 133):
		var available: float = horizon * Ball.TICK
		# Both costs increase by at least their time term, even if a slot is perfect.
		if available * 0.87 >= best and available >= minf(stationary_cost, best + 0.16):
			break
		var frame: int = offset + horizon
		var at: int = _flight.origin + frame
		if frame == _flight.positions.size():
			_flight.extend()
		if _flight.contacts.has(at):
			var escaped: bool = false
			for contact: Dictionary in _flight.contacts[at]:
				if contact.type == &"floor" and Vector3(contact.position).z * side > 0.0:
					predicted_bounces += 1
					rushed = not serving and Vector3(contact.position).z * side > LEAVES_DEEP
				elif contact.type == &"glass" or contact.type == &"fence":
					rushed = false
				escaped = escaped or contact.type == &"out"
			if predicted_bounces > 1 or escaped:
				break
		if serving and predicted_bounces == 0:
			continue
		var p: Vector3 = _flight.positions[frame]
		if p.z * side < 0.60 or p.y < LOWEST_CONTACT or p.y > HUMAN_HIGHEST:
			continue
		var slot: Vector2 = _slot(p.y)
		var consider_run: bool = horizon % 3 == 0 and available * 0.87 < best
		var travel_z: float = (p.z - _flight.positions[frame - 1].z) * side
		var front_limit: float = maxf(0.030, absf(travel_z) * 0.55)
		var goal_z: float = side * minf(9.4, p.z * side + slot.y)
		var height_cost: float = absf(p.y - 2.19) * 0.15 if p.y > 1.55 else 0.0
		for index: int in candidates:
			if not _contact_height(index, p.y):
				continue
			var athlete: Player = players[index]
			if can_wait[index] and available < stationary_cost and not rushed:
				var rest: Vector2 = athlete.position
				var braking_time: float = brake_times[index]
				if braking_time > 0.0:
					var coast: float = minf(braking_time, available)
					rest += athlete.velocity * coast * (1.0 - 0.5 * coast / braking_time)
				var z: float = (p.z - rest.y) * side + slot.y
				var lateral: float = absf(p.x - rest.x)
				if absf(z) <= front_limit and _in_contact_slot(index, p.y, slot.x, lateral, z, travel_z):
					var off_centre: float = absf(lateral - slot.x)
					var wait: float = available + absf(z) * 0.5 + off_centre * 0.4
					if off_centre <= 0.18 and wait < stationary_cost and lateral > CLEAR_OF_BODY:
						stationary_cost = wait
						stationary_player = index
						stationary_met = p.x
			if not consider_run:
				continue
			var drift: Vector2 = athlete.velocity * minf(available, 0.12) * 0.5
			var start: Vector2 = athlete.position + drift
			var arm: float = maxf(slot.x, CLEAR_OF_BODY + 0.08)
			var goal := Vector2(clampf(p.x + arm, -4.74, 4.74), goal_z)
			var other := Vector2(clampf(p.x - arm, -4.74, 4.74), goal_z)
			var z: float = (p.z - goal_z) * side + slot.y
			var distance: float = goal.distance_to(start) if _in_contact_slot(
				index, p.y, slot.x, absf(p.x - goal.x), z, travel_z) else INF
			var other_distance: float = other.distance_to(start) if _in_contact_slot(
				index, p.y, slot.x, absf(p.x - other.x), z, travel_z) else INF
			if distance == INF and other_distance == INF:
				continue
			# The hands have the same depth and time costs, so the shorter run wins.
			if other_distance < distance:
				goal = other
				distance = other_distance
			var reach_time: float = maxf(0.0, distance - 0.04) / (Player.TOP_SPEED * 0.88)
			var late: float = maxf(0.0, reach_time - available)
			var anchor: float = athlete.position.y + athlete.velocity.y * minf(available * 0.75, 0.18)
			var anchor_cost: float = maxf(0.0, absf(goal.y - anchor) - 0.05) * 0.92
			# Everyone runs back under a lob and lets a deep ball come off the glass.
			anchor_cost = anchor_cost * (0.0 if last_stroke == &"drop" or (p.y > 1.55 and predicted_bounces == 0) else 0.5) \
				+ (HALF_VOLLEY if rushed else 0.0)
			if last_stroke == &"lob" and predicted_bounces > 0:
				anchor_cost += LOB_BOUNCES
			if p.y < 1.55 and predicted_bounces == 0 and absf(athlete.position.y) > HOLDS_NET:
				anchor_cost += BACK_VOLLEY
			var switch_cost: float = 0.038 if index != receiver else 0.0
			var cost: float = available * 0.87 + distance * 0.15 + late * 3.6 \
				+ anchor_cost + switch_cost + height_cost
			if cost < best:
				best = cost
				choice = index
				destination = goal
				met = p.x
	if stationary_player >= 0 and stationary_cost <= best + 0.16:
		choice = stationary_player
		destination = players[choice].position
		met = stationary_met
	if choice >= 0 and not humans[choice] and _misread():
		# Comes up half a step short of the ball's line, or now and then runs right into it.
		destination.x = met if difficulty < 2 and _ai_read < INTO_BODY and not humans.has(true) else destination.x + signf(destination.x - met) * 0.5
	_set_plan(choice, destination)


func _plan_pair() -> void:
	var side: int = -side_of(last_player)
	var first: int = (1 - _team(last_player)) * 2
	var slots: Array[int] = []
	var speeds: PackedFloat64Array = [0.0, 0.0, 0.0, 0.0]
	var glass_costs: PackedFloat64Array = [0.0, 0.0, 0.0, 0.0]
	var handoff: int = -1
	for index: int in range(first, first + 2):
		if _active(index) and (_service_receiver < 0 or index == _service_receiver):
			slots.append(index)
			speeds[index] = players[index].top_speed(_speeds[index])
			glass_costs[index] = HUMAN_GLASS_PREFERENCE if humans[index] else float(_profiles[index].glass)
			if _service_receiver < 0 and humans[index] and players[index].movement_assist > 0.0:
				handoff = index ^ 1 if not humans[index ^ 1] else -1
	var goals: Array[Vector4] = [Vector4(0, 0, -1, -INF), Vector4(0, 0, -1, -INF)]
	var glass_goals: Array[int] = [-1, -1]
	var floor_goals: Array[int] = [0, 0]
	var wall_goals: Array[int] = [0, 0]
	var costs: Array[float] = [INF, INF]
	var floor_count: int = bounces
	var glass_at: int = _glass_at
	var wall_count: int = _wall_contacts
	var net_seen: bool = touched_net
	var rushed: bool = not serving and bounces > 0 and not after_glass and absf(ball.position.z) > GLASS_DEPTH
	var offset: int = tick - 1 - _flight.origin
	var limit: int = 192 if _service_receiver >= 0 else 132
	for horizon: int in range(1, limit + 1):
		var available: float = horizon * Ball.TICK
		if available >= maxf(costs[0] if first in slots else 0.0,
				costs[1] if first + 1 in slots else 0.0):
			break
		var frame: int = offset + horizon
		var at: int = _flight.origin + frame
		if frame == _flight.positions.size():
			_flight.extend()
		var dead: bool = false
		if _flight.contacts.has(at):
			for impact: Dictionary in _flight.contacts[at]:
				var kind: StringName = impact.type
				var on_side: bool = Vector3(impact.get("position", Vector3.ZERO)).z * side > 0.0
				if kind == &"floor":
					floor_count += 1
					dead = not on_side or floor_count > 1
					var landing_at: Vector3 = impact.position
					if serving:
						dead = dead or absf(landing_at.z) > 6.95 + Ball.RADIUS \
							or landing_at.x * -side * score.service_box() > Ball.RADIUS
					rushed = not serving and landing_at.z * side > GLASS_DEPTH
				elif kind == &"glass" or kind == &"fence":
					dead = (floor_count == 0 and (on_side or kind == &"fence" or serving)) \
						or (serving and (kind == &"fence" or net_seen))
					if floor_count > 0 and on_side and not dead:
						wall_count += 1
						if kind == &"glass":
							glass_at = at
					rushed = false
				elif kind == &"net":
					net_seen = true
					dead = not impact.tape and not on_side and floor_count == 0
				elif kind == &"out":
					dead = true
				if dead:
					break
		if dead:
			break
		if serving and (floor_count == 0 or net_seen):
			continue
		var p: Vector3 = _flight.positions[frame]
		if p.z * side < 0.60 or p.y < LOWEST_CONTACT or p.y > HUMAN_HIGHEST:
			continue
		var slot: Vector2 = _slot(p.y)
		var travel_z: float = (p.z - _flight.positions[frame - 1].z) * side
		var target_z: float = side * minf(9.4, p.z * side + slot.y)
		var arm: float = maxf(slot.x, CLEAR_OF_BODY + 0.08)
		for index: int in slots:
			var local: int = index - first
			var athlete: Player = players[index]
			if available >= costs[local] or not _contact_height(index, p.y):
				continue
			var stationary: bool = athlete.velocity.length_squared() < 2.02 and (
				not humans[index] or athlete.stick.length_squared() < Player.STICK_DEADZONE_SQUARED)
			var rest: Vector2 = athlete.position
			if stationary and humans[index]:
				var braking: float = athlete.velocity.length() / Player.BRAKING
				var coast: float = minf(available, braking)
				if braking > 0.0:
					rest += athlete.velocity * coast * (1.0 - 0.5 * coast / braking)
			var lateral: float = absf(p.x - rest.x)
			var stay: bool = stationary and lateral > CLEAR_OF_BODY and absf(lateral - slot.x) < 0.18 \
				and _in_contact_slot(index, p.y, slot.x, lateral, (p.z - rest.y) * side + slot.y, travel_z)
			if not stay and horizon % 3 != 0:
				continue
			var goal: Vector2 = athlete.position
			var arrival: float = 0.0
			if not stay:
				var hand: float = 1.0 if athlete.position.x + athlete.velocity.x * 0.08 >= p.x else -1.0
				var x: float = clampf(p.x + hand * arm, -4.74, 4.74)
				if absf(x - p.x) <= CLEAR_OF_BODY:
					x = clampf(p.x - hand * arm, -4.74, 4.74)
				if not _in_contact_slot(index, p.y, slot.x, absf(p.x - x),
						(p.z - target_z) * side + slot.y, travel_z):
					continue
				goal = Vector2(x, target_z)
				arrival = athlete.arrival_time(goal, side, humans[index], speeds[index], available,
					0.035 if humans[index] else 0.09)
			var slack: float = minf(horizon - arrival / Ball.TICK, at - athlete.recovery_until)
			var tactical: float = glass_costs[index] if rushed else 0.0
			if last_stroke == &"lob" and floor_count > 0:
				tactical += LOB_BOUNCES
			elif p.y < 1.55 and floor_count == 0 and absf(athlete.position.y) > HOLDS_NET:
				tactical += BACK_VOLLEY
			var cost: float = available + tactical + goal.distance_to(athlete.position) * 0.10 \
				+ (HUMAN_HANDOFF if index == handoff else 0.0) \
				+ maxf(0.0, SETTLE_TICKS - slack) * Ball.TICK * (2.0 if slack >= 0.0 else 6.0)
			if goals[local].z < 0 or (goals[local].w < 0.0 and slack >= 0.0) \
					or (goals[local].w < 0.0) == (slack < 0.0) and cost < costs[local]:
				costs[local] = cost
				goals[local] = Vector4(goal.x, goal.y, at, slack)
				glass_goals[local] = glass_at
				floor_goals[local] = floor_count
				wall_goals[local] = wall_count
	var choice: int = -1
	for index: int in slots:
		var candidate: Vector4 = goals[index - first]
		var incumbent: Vector4 = goals[choice - first] if choice >= 0 else Vector4(0, 0, -1, -INF)
		if candidate.z >= 0 and (choice < 0 or (candidate.w >= 0.0 and incumbent.w < 0.0)
				or (candidate.w < 0.0) == (incumbent.w < 0.0) and costs[index - first] < costs[choice - first]):
			choice = index
	if receiver in slots and choice != receiver:
		var prior: Vector4 = goals[receiver - first]
		var next: Vector4 = goals[choice - first] if choice >= 0 else Vector4(0, 0, -1, -INF)
		var committed_at: int = _intent.get("tick", -1)
		var committed: bool = (committed_at >= tick and committed_at - tick <= COMMIT_TICKS) \
			or (next.z >= tick and next.z - tick <= COMMIT_TICKS) \
			or (prior.z >= tick and prior.z - tick <= COMMIT_TICKS)
		if (committed or choice < 0) and prior.z < 0:
			# Keep the call. The covering player can still take an otherwise lost ball.
			var cover_intent: Dictionary = _intent.duplicate()
			cover_intent["slack"] = -INF
			cover_intent["cover"] = next
			_set_intent(cover_intent)
			return
		if committed or (prior.z >= 0 and prior.w >= 0.0 and (
				next.w < 0.0 or costs[receiver - first] - costs[choice - first] < SWITCH_TICKS * Ball.TICK)):
			choice = receiver
	if _human_window_owner in slots:
		choice = _human_window_owner
		if goals[choice - first].z < 0:
			return
	if choice < 0:
		_set_intent({})
		return
	var selected: Vector4 = goals[choice - first]
	var destination := Vector2(selected.x, selected.y)
	_set_intent({"receiver": choice, "feet": destination, "tick": int(selected.z), "slack": selected.w,
		"cover": goals[1 - (choice - first)], "glass": glass_goals[choice - first],
		"floors": floor_goals[choice - first], "walls": wall_goals[choice - first],
		"height": _flight.positions[int(selected.z) - _flight.origin].y})


func _set_intent(intent: Dictionary) -> void:
	# Live and forecast branches can share cached decisions by value.
	intent.make_read_only()
	_intent = intent
	var choice: int = intent.get("receiver", -1)
	var destination: Vector2 = intent.get("feet", Vector2.ZERO)
	if choice >= 0:
		if choice != receiver:
			_receiver_since = tick
		var other: int = choice ^ 1
		if _active(other):
			var separation: float = players[other].position.x - players[choice].position.x
			if _support_lane == 0.0 or choice != receiver or separation * _support_lane < -1.35:
				_support_lane = signf(separation) if absf(separation) > 0.65 else (
					1.0 if destination.x < -0.65 else (-1.0 if destination.x > 0.65 else
						(1.0 if (other % 2 == 0) == (side_of(choice) > 0) else -1.0)))
	_set_plan(choice, destination)


func _set_plan(choice: int, destination: Vector2) -> void:
	if diagnostics != null:
		diagnostics.plan(self, choice, destination)
	if not _assisted_pair and choice != receiver and choice >= 0:
		_event(&"call", ball.position, choice, last_stroke, {"reason": &"receiver"})
	receiver = choice
	_plan_position = destination
	if choice >= 0 and last_stroke == &"lob":
		_post[_team(last_player)] = NET_POST if absf(destination.y) >= GOOD_LOB else BACK_POST


func _contact_height(index: int, height: float) -> bool:
	return height >= LOWEST_CONTACT and height <= (HUMAN_HIGHEST if humans[index] else AI_HIGHEST)


func _in_contact_slot(index: int, height: float, arm: float, lateral: float, z: float, travel_z: float) -> bool:
	if lateral > arm + (0.25 if height < 1.55 else 0.24):
		return false
	if humans[index]:
		var tolerance: float = maxf(0.025, absf(travel_z) * 0.52)
		return absf(z) <= tolerance or z * (z - travel_z) <= 0.0
	return Vector2(maxf(0.0, lateral - arm), z).length_squared() <= _reaches[index] * _reaches[index]


## Share the contact rules across interception, presentation forecast and the real return.
func _return_reachable(index: int, before: Vector3, geometry_only: bool = false) -> bool:
	var side: int = -side_of(last_player)
	var p: Vector3 = ball.position
	if p.z * side < -Ball.RADIUS or not _contact_height(index, p.y):
		return false
	if not _active(index) or side_of(index) != side or (not geometry_only and tick < players[index].recovery_until) \
			or (serving and (bounces == 0 or (_forecasting and touched_net))):
		return false
	if not geometry_only and (_missed_swing & (1 << index)) != 0:
		return false
	if not humans[index] and index != receiver and not geometry_only:
		if not _assisted_pair or _service_receiver >= 0 or _human_window_owner >= 0 or (receiver >= 0 and
				_intent.get("slack", -INF) >= 0.0 and int(_intent.tick) >= tick):
			return false
		if receiver >= 0 and _return_reachable(receiver, before):
			return false
		var teammate: int = index ^ 1
		if humans[teammate] and _active(teammate) and not players[teammate].valid_release(tick).is_empty() \
				and _return_reachable(teammate, before):
			return false
	var slot: Vector2 = _slot(p.y)
	var at: Vector2 = players[index].position
	return _in_contact_slot(index, p.y, slot.x, absf(p.x - at.x),
		(p.z - at.y) * side + slot.y, (p.z - before.z) * side)


## Fall back at a legal opportunity if the intended slot is no longer reachable.
func _ai_contact_ready(index: int, before: Vector3) -> bool:
	if not _human_match or index != receiver or _intent.is_empty():
		return true
	var remaining: int = int(_intent.tick) - tick
	var pending_glass: bool = int(_intent.glass) > _glass_at
	var pending_impact: bool = pending_glass or int(_intent.get("walls", 0)) > _wall_contacts \
		or int(_intent.floors) > bounces
	if remaining <= CONTACT_WINDOW and not pending_impact:
		return true
	if remaining <= 0 or float(_intent.slack) < 0.0:
		return true
	var athlete: Player = players[index]
	if not pending_impact and athlete.velocity.length_squared() <= 2.25 \
			and absf(absf(ball.position.x - athlete.position.x) - _slot(ball.position.y).x) < 0.14:
		return true
	var side: int = side_of(index)
	var available: float = remaining * Ball.TICK
	var arriving: float = athlete.arrival_time(_intent.feet, side, false,
		athlete.top_speed(_speeds[index]), available, 0.09)
	# A last available swing outranks stepping around a ball already on the body line.
	return arriving > available + Ball.TICK or _would_hit_body(index, before, ball.position)


func _try_return(before: Vector3) -> bool:
	if diagnostics != null:
		diagnostics.observe(self, before)
	var first: int = 2 - 2 * _team(last_player)
	for index: int in range(first, first + 2):
		if not _return_reachable(index, before):
			continue
		var athlete: Player = players[index]
		var command: Dictionary
		if humans[index]:
			command = athlete.valid_release(tick)
			if command.is_empty():
				continue
			athlete.releases.pop_front()
		else:
			if not _ai_contact_ready(index, before) or _misread():
				continue
			if _misses_serve(index):
				_missed_swing |= 1 << index
				_event(&"swing", ball.position, index, Stroke.kind_for(&"drive", ball.position.y, true))
				continue
			command = _ai_command(index)
		var relative := Vector2(ball.position.x, ball.position.z) - athlete.position
		_return_ball(index, command, relative, _slot(ball.position.y))
		return true
	return false


## Nobody returns everything: a ball is misread more often the longer the rally goes on, and more
## often by weaker players. A serve is read by its own chance. It is settled when the ball is struck,
## so a player who misreads it can be seen running to the wrong place.
func _misread() -> bool:
	if _human_match:
		return false
	var odds: Array = MISREADS[difficulty]
	return _ai_read < (float(odds[0]) if last_stroke == &"serve"
		else minf(float(odds[1]) + float(odds[2]) * (rally_hits - 2), float(odds[3])))


## One reproducible read per player and flight, independent of racket timing and target choice.
func _read_roll(index: int) -> float:
	return float(hash(Vector2i(int(_ai_read * 2147483648.0), index)) & 0xffffff) / 16777216.0


func _misses_serve(index: int) -> bool:
	if not _human_match or last_stroke != &"serve" or touched_net:
		return false
	var profile: Dictionary = _profiles[index]
	var wide: float = smoothstep(2.85, 3.65, _serve_placement)
	var inside: float = 1.0 - smoothstep(1.20, 2.10, _serve_placement)
	return _read_roll(index) < wide * float(profile.wide_serve) + inside * float(profile.inside_serve)


func _return_pressure(index: int) -> float:
	var athlete: Player = players[index]
	var slot: Vector2 = _slot(ball.position.y)
	var lateral: float = absf(absf(ball.position.x - athlete.position.x) - slot.x)
	var settle: float = 1.0 - clampf(float(_intent.get("slack", 0.0)) / 18.0, 0.0, 1.0)
	var reversal: float = maxf(0.0, -athlete.velocity.dot((_plan_position - athlete.position).normalized())) \
		if index == receiver else 0.0
	var movement: float = clampf((athlete.velocity.length() * 0.65 + reversal * 0.30) /
		Player.TOP_SPEED + lateral * 2.0, 0.0, 1.0)
	var pace: float = smoothstep(8.0, 24.0, ball.velocity.length())
	var wall: float = clampf(0.30 + 0.25 * (_wall_contacts - 1), 0.0, 1.0) \
		if _glass_at >= 0 else (0.8 if _wall_contacts > 0 else 0.0)
	var height: float = smoothstep(0.0, 0.95, absf(ball.position.y - 1.12))
	return 0.40 * settle + 0.20 * movement + 0.15 * pace + 0.15 * wall + 0.10 * height


func _ai_command(index: int) -> Dictionary:
	if _human_match:
		return _competitive_command(index)
	var kind: StringName = _ai_shot(index)
	var stroke: StringName = Stroke.kind_for(kind, ball.position.y, bounces > 0)
	var plan: Array = AIMS[stroke]
	var wide: bool = _random() < float(plan[0])
	var across: float = lerpf(3.3, 4.35, _random()) if wide else 1.3 * _random()
	var side: int = side_of(index)
	# Wide means away from the opponent who stands nearer to that line, more often than not.
	var opponents: Vector2i = _active_opponents(index)
	var x: float = players[opponents.x].position.x
	if opponents.x != opponents.y:
		x += players[opponents.y].position.x
	var gap: float = signf(x) * side
	var way: float = -gap if gap != 0.0 and _random() < 0.62 else (1.0 if _random() < 0.5 else -1.0)
	var deep: float = lerpf(float(plan[1]), float(plan[2]), _random())
	var power: float = float(plan[3][difficulty]) + 0.16 * (_random() - 0.5)
	var sweet_spot: int = 21 if ball.position.y >= 1.55 else (17 if bounces > 0 else 14)
	var run: float = players[index].velocity.length() / Player.TOP_SPEED
	var read_error: float = (_ai_read - 0.5) * (26.0 - 2.0 * difficulty)
	var lead: int = sweet_spot + roundi(read_error - 4.5 * run)
	return {"tick": tick - lead, "shot": kind, "aim": way * across / Stroke.AIM_WIDTH,
		"depth": Stroke.depth_for(stroke, deep), "power": clampf(power, 0.0, 1.0)}


func _competitive_command(index: int) -> Dictionary:
	var profile: Dictionary = _profiles[index]
	var pressure: float = _return_pressure(index)
	if petarda:
		pressure = minf(1.0, pressure + PETARDA_PRESSURE)
	var error_odds: float = float(profile.read_error) * pressure
	if petarda:
		error_odds *= PETARDA_ERRORS
	elif last_stroke == &"lob":
		error_odds *= LOB_ERRORS
	var read: float = _read_roll(index)
	var reading_error: bool = read < error_odds
	var kind: StringName = _ai_shot(index)
	var deep: bool = absf(players[index].position.y) > 5.0
	if pressure > 0.73 or reading_error:
		kind = &"bandeja" if ball.position.y >= 1.55 else &"slice"
	elif deep and pressure > 0.38 and kind == &"smash" and last_stroke != &"lob":
		kind = &"bandeja"
	var stroke: StringName = Stroke.kind_for(kind, ball.position.y, bounces > 0)
	var plan: Array = AIMS[stroke]
	var side: int = side_of(index)
	var target := Vector2(lerpf(-1.8, 1.8, _random()), -side * lerpf(float(plan[1]), float(plan[2]), _random()))
	if not reading_error and _random() < float(profile.aim) * (1.0 - 0.6 * pressure):
		target = _open_target(index, stroke)
	elif reading_error:
		target.y = -side * lerpf(float(Stroke.DEPTHS[stroke][0]), absf(target.y), 0.40)
	var sweet_spot: int = 21 if ball.position.y >= 1.55 else (17 if bounces > 0 else 14)
	var timing: float = (_random() - 0.5) * float(profile.timing) - 6.0 * pressure
	var power: float = float(plan[3][profile.power_level]) + 0.16 * (_random() - 0.5)
	if reading_error:
		timing -= 8.0 + 12.0 * pressure
		power *= 0.63
	var frame: float = float(profile.frame_error) if read < error_odds * 0.74 else 0.0
	return {"tick": tick - sweet_spot - roundi(timing), "shot": kind,
		"aim": side * target.x / Stroke.AIM_WIDTH,
		"depth": clampf(Stroke.depth_for(stroke, absf(target.y)), 0.0, 1.0),
		"power": clampf(power, 0.0, 1.0), "frame_error": frame,
		"petarda": index >= 2 and not reading_error and pressure < 0.55}


## Score a few reachable landing requests by the best-positioned active defender.
func _open_target(index: int, stroke: StringName) -> Vector2:
	var side: int = side_of(index)
	var opponents: Vector2i = _active_opponents(index)
	var across: float = 3.0 if stroke == &"drop" else 3.6
	var depth: float = 2.75 if stroke == &"drop" else (8.3 if stroke == &"lob" else 7.55)
	var depths: Array = Stroke.DEPTHS[stroke]
	var ranked: Array[Vector3] = []
	for x: float in [-across, 0.0, across]:
		var target := Vector2(x, -side * clampf(depth + (0.25 if x == 0.0 else 0.0),
			float(depths[0]), float(depths[1])))
		var space: float = INF
		for opponent: int in range(opponents.x, opponents.y + 1):
			var defender: Player = players[opponent]
			space = minf(space, target.distance_to(defender.position + defender.velocity * 0.18))
		var margin: float = absf(x) * 0.14 + absf(x - ball.position.x) * 0.08
		ranked.append(Vector3(target.x, target.y, space - margin))
	ranked.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.z > b.z)
	var best: int = 0
	if _profiles[index].power_level == 2:
		# The third target is an option when its coverage is close to the first two.
		var count: int = 3 if ranked[0].z - ranked[2].z < 0.75 else 2
		best = mini(count - 1, floori(_random() * _random() * count))
	return Vector2(ranked[best].x, ranked[best].y)


## First and last active opponent. In singles both refer to the same player.
func _active_opponents(index: int) -> Vector2i:
	var first: int = 2 if index < 2 else 0
	return Vector2i(first, first + int(_active(first + 1)))


## One roll against the shares of this situation.
func _ai_shot(index: int) -> StringName:
	var opponents: Vector2i = _active_opponents(index)
	var up: bool = absf(players[index].position.y) < HOLDS_NET
	var they_up: bool = absf(players[opponents.x].position.y) + absf(players[opponents.y].position.y) < 2.0 * HOLDS_NET
	var where: StringName
	if ball.position.y >= 1.55:
		where = &"high_passed" if they_up else (&"high_net" if up else &"high_back")
	elif bounces == 0:
		where = &"volley_back" if not up else (&"volley_duel" if they_up else &"volley_net")
	else:
		where = &"low" if they_up else &"low_open"
	# A lob met with time to spare is there to be put away, wherever it is met.
	if _human_match and ball.position.y >= 1.55 and last_stroke == &"lob" and _return_pressure(index) < PREPARED:
		where = &"high_ready" if up or absf(players[index].position.y) < GOOD_LOB else &"high_net"
	var roll: float = _random()
	var shares: Dictionary = CHOICES[where]
	if index >= 2 and not _tastes.is_empty():
		var whole: float = 0.0
		for kind: StringName in shares:
			whole += float(shares[kind]) * float(_tastes.get(kind, 1.0))
		roll *= whole
	for kind: StringName in shares:
		roll -= float(shares[kind]) * (float(_tastes.get(kind, 1.0)) if index >= 2 else 1.0)
		if roll < 0.0:
			return kind
	return &"drive"


## The pair goes up behind a serve, a drop or an overhead and stays up after a ball played at the
## net; a ball from the back keeps it back. A lob waits to see how deep it is met (_set_plan).
func _take_post(index: int, kind: StringName) -> void:
	var up: bool = absf(players[index].position.y) < HOLDS_NET
	if kind == &"serve" or kind == &"drop" or kind == &"bandeja" or kind == &"vibora":
		up = true
	elif kind == &"smash":
		up = absf(players[index].position.y) < GOOD_LOB
	if index >= 2 and _love_net:
		up = true
	_post[_team(index)] = NET_POST if up else BACK_POST


func _return_ball(index: int, command: Dictionary, relative: Vector2, slot: Vector2) -> void:
	if serving and touched_net:
		_let(ball.position)
		return
	if _service_receiver >= 0 and index != _service_receiver:
		_point(_team(last_player), &"Wrong receiver", ball.position)
		return
	_service_receiver = -1
	var emergency: bool = _assisted_pair and not humans[index] and receiver != index
	var athlete: Player = players[index]
	var side: int = side_of(index)
	var hand: int = 1 if relative.x * side >= 0.0 else -1
	var kind: StringName = Stroke.kind_for(command.shot, ball.position.y, bounces > 0)
	var timing: float = Stroke.timing_for(tick - int(command.tick), ball.position.y, bounces > 0)
	var off_centre: float = absf(absf(relative.x) - slot.x)
	var stretch: float = clampf((off_centre - 0.07) * 2.5 + athlete.effort * 0.25, 0.0, 1.0)
	if diagnostics != null:
		diagnostics.contact(athlete.velocity.length(), stretch, timing)
	var power_level: int = _profiles[index].power_level if _human_match else difficulty
	var assist: float = athlete.aim_assist if humans[index] else 0.72 + 0.10 * power_level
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
		face_error.y = -(float(_profiles[index].face) if _human_match else [0.085, 0.035, 0.005][difficulty]) \
			* timing - 0.005 * run.length() - 0.005 * stretch
		if _human_match:
			face_error.y -= float(command.frame_error)
		if kind == &"drop":
			# A late brush opens the face toward the sideline on an acute angle.
			var open_face: float = maxf(0.0, timing) * [0.26, 0.20, 0.19][power_level]
			face_error.x -= side * signf(target.x) * open_face
	var tempo: float = Stroke.TEMPO if _human_match else 1.0
	var power: float = float(command.power)
	var perks: Dictionary = {}
	if power_on:
		perks = _use_power(index, kind, command, timing)
		if petarda:
			power = 1.0
			tempo *= Power.PACE
		elif perks.has("glass"):
			tempo *= Power.GLASS_PACE
		if perks.has("beaten"):
			# The ball bursts off an untimed racket: up and slow, there to be smashed.
			face_error.y += PETARDA_FACE * absf(timing)
			power *= 0.6
	var pose: Dictionary = Stroke.strike(ball, kind, target, side, hand, power,
		quality, timing, stretch, athlete.velocity, seed_value + tick, face_error, tempo)
	_take_post(index, kind)
	last_player = index
	_last_hit_tick = tick
	last_stroke = kind
	serving = false
	touched_net = false
	bounces = 0
	after_glass = false
	_glass_at = -1
	rally_hits += 1
	athlete.recovery_until = tick + 20
	receiver = -1
	_plan_at = tick + 1
	_ai_read = _random()
	_begin_flight()
	_extend_flight(tick + LAUNCH_PATH_TICKS)
	var detail: Dictionary = {"velocity": ball.velocity, "spin": ball.spin, "timing": timing, "racket": pose}
	if emergency:
		detail["emergency"] = true
	detail.merge(perks)
	_hit_event(index, kind, command, detail)


## The bar and the PETARDA at one return. Says what happened, for the event: `petarda` (this one),
## `block` or `beaten` (the answer to theirs), `glass` (clean off the back glass).
func _use_power(index: int, kind: StringName, command: Dictionary, timing: float) -> Dictionary:
	var out: Dictionary = {}
	var team: int = _team(index)
	var clean: bool = Stroke.is_clean(timing)
	var answers: bool = petarda
	petarda = Power.ready(bars[team]) and bool(command.get("petarda", false)) and kind in PETARDA_KINDS
	if humans[index]:
		if answers:
			out["block" if clean else "beaten"] = true
		if after_glass and clean:
			out["glass"] = true
		if not petarda:
			bars[team] = Power.fill(bars[team], timing, Stroke.CLEAN, after_glass, answers)
	elif team == 1 and not petarda:
		bars[team] = minf(1.0, bars[team] + Power.GAIN_COMPUTER)
	if petarda:
		bars[team] = 0.0
		out["petarda"] = true
	return out


func _hit_event(index: int, kind: StringName, command: Dictionary, detail: Dictionary) -> void:
	if command.has("seq"):
		detail["seq"] = command.seq
		detail["aim_x"] = command.aim
		detail["power"] = command.power
	_event(&"hit", ball.position, index, kind, detail)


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
		if diagnostics != null:
			diagnostics.body_player = index
		if serving and bounces == 0 and _team(index) == _team(last_player):
			_fault(&"Body contact", closest)
		elif serving and touched_net and bounces > 0:
			_let(closest)
		else:
			_point(1 - _team(index), &"Body contact", closest)
		return true
	return false


func _would_hit_body(index: int, before: Vector3, end: Vector3) -> bool:
	var chord: Vector3 = end - before
	var ground := Vector2(chord.x, chord.z)
	var relative: Vector2 = Vector2(before.x, before.z) - players[index].position
	var fraction: float = clampf(-relative.dot(ground) / ground.length_squared(), 0.0, 1.0) \
		if ground.length_squared() > 0.000001 else 0.0
	var height: float = before.y + chord.y * fraction
	return height >= 0.18 and height <= 1.80 and (relative + ground * fraction).length_squared() <= 0.0625
