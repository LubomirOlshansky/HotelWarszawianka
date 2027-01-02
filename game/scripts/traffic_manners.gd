extends RefCounted
## Town driver profiles, obstruction decisions and braking. Traffic owns the lane cursor,
## computes the binding gaps and commits any lane change through its usual clearance.

const Traffic := preload("res://scripts/traffic.gd")
const LaneMove := preload("res://scripts/lane_move.gd")
const Models := preload("res://scripts/models.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Sfx := preload("res://scripts/sfx.gd")

enum Temperament { PATIENT, NORMAL, IMPATIENT, NERVOUS }
enum Obstruction { NONE, PLAYER, PARKED, STALL }
enum Stop { FREE, TRAFFIC, CONTROL }
enum Horn { UNCHECKED, DECLINED, REQUESTED }

const SEED := 2033
const HORN_SEED := 2034
## Cumulative shares in Patient, Normal, Impatient, Nervous order.
const CAR_SHARES := Vector3(0.25, 0.75, 0.90)
const TAXI_SHARES := Vector3(0.12, 0.58, 0.95)
const VAN_SHARES := Vector3(0.18, 0.66, 0.94)
const LAWETA_SHARES := Vector3(0.65, 1.0, 1.0)
const SPEED := [Vector2(0.80, 0.95), Vector2(0.92, 1.07), Vector2(1.08, 1.22), Vector2(0.74, 0.91)]
const ACCEL := [Vector2(0.84, 0.98), Vector2(0.94, 1.08), Vector2(1.08, 1.23), Vector2(0.68, 0.88)]
const HEADWAY := [1.45, 1.12, 0.90, 1.70]
const POLITENESS := [0.50, 0.32, 0.12, 0.65]
const HORN_WAIT := [4.5, 2.5, 1.2, 3.5]
const PASS_WAIT := [4.0, 2.5, 1.8, 4.5]
const HORN_COOLDOWN := [15.0, 12.0, 8.0, 14.0]
const STALL_HORN_CHANCE := [0.18, 0.42, 0.80, 0.12]
const PLAYER_HORN_CHANCE := [0.40, 0.65, 0.90, 0.30]
const MOVE_COOLDOWN := [7.0, 5.0, 3.5, 9.0]
## Town lane moves use the profile lead. Opposing-lane negotiation is reserved for S5d.
const SIGNAL_LEAD := [1.5, 1.3, 1.1, 1.6]
const OPPOSING_WAIT := [7.0, 5.0, 3.5, INF]

const STOPPED_V := 0.5
const STALL_SECONDS := 0.5
const VIEW_RANGE_SQ := 60.0 * 60.0
const BRAKE_HORIZON := 2.0
const HAZARD_HOLD := 0.18
const CROSS_LOOKS := 4
const CROSS_SLOTS := 8
const BRAKE_THRESHOLD := -2.0
const BRAKE_HOLD := 0.25
const BRAKE_STOPPED := 0.30
const MAX_PITCH := [2.4, 2.2, 1.8, 0.7]
const HARD_BRAKE := -7.5
const SKID_SPEED := 9.0
const SKID_COOLDOWN := 8.0
const BUMP_HAZARDS := 2.5
const GLANCE_CHANCE := [0.35, 0.25, 0.10, 0.45]
const GLANCE_SPEED := Vector2(0.85, 0.93)
const GLANCE_DURATION := Vector2(1.5, 2.8)
const GLANCE_RANGE := Vector2(12.0, 18.0)
const GLANCE_DECEL := 1.5
const SCENE_APPROACH := 55.0
const SCENE_PASS_SPEED := 7.5
const SCENE_GAP_ROOM := 8.0

## CrashScenes owns the occurrence. Traffic reads only this directed lane span.
class SceneHint:
	var edge := -1
	var lane := -1
	var span := Vector2.ZERO
	var generation := 0

const OVT_ADVANTAGE := [3.2, 2.2, 1.25, 3.8]
const OVT_OBSERVE := [2.4, 1.5, 0.65, 3.0]
const OVT_INCENTIVE := [0.65, 0.40, 0.18, 0.90]
const OVT_BRAKING := [-2.0, -2.5, -3.0, -1.8]
const OVT_REAR_TIME := [1.25, 1.05, 0.95, 1.45]
const OVT_FRONT_TIME := [1.30, 1.05, 0.90, 1.50]
const OVT_ROLLING_FRONT_TIME := [1.30, 1.00, 0.80, 1.50]
const OVT_LOOK_PHASES := 8
const OVT_LOOK_INTERVAL := 0.25
const OVT_FREE_SECONDS := 3.0
const OVT_DEADLINE := 18.0
const OVT_SETTLED_SECONDS := 0.8
const OVT_NEXT_SLOW := 25.0
const OVT_CROSS_SPEED_MARGIN := 0.5


static func assign(d: Traffic.Driver, rng: RandomNumberGenerator) -> void:
	if d.ghost or d.parked or d.race_accel > 0.0 or d.loud or d.crazy > 0 or d.dress == Traffic.DRESS_WEDDING:
		return
	var shares: Vector3
	var laweta := false
	match d.kind:
		Traffic.Kind.CAR:
			shares = CAR_SHARES
		Traffic.Kind.TAXI:
			shares = TAXI_SHARES
		Traffic.Kind.VAN:
			laweta = d.shape == Models.VAN_TOW or d.shape == Models.VAN_TOW_LOADED
			shares = LAWETA_SHARES if laweta else VAN_SHARES
		Traffic.Kind.BUS:
			if d.shape == Models.BUS_FIRE:
				return
		_:
			return
	d.manner_base_speed = d.speed_factor
	d.manner_base_accel = d.accel_factor
	var profile := Temperament.PATIENT
	if d.dress == Traffic.DRESS_ELKA:
		profile = Temperament.NERVOUS
	elif d.kind != Traffic.Kind.BUS:
		var roll := rng.randf()
		profile = Temperament.PATIENT if roll < shares.x else Temperament.NORMAL if roll <= shares.y \
				else Temperament.IMPATIENT if roll < shares.z else Temperament.NERVOUS
		var speed: Vector2 = SPEED[profile]
		var accel: Vector2 = ACCEL[profile]
		d.speed_factor = rng.randf_range(speed.x, speed.y)
		if laweta:
			d.speed_factor = minf(d.speed_factor, 1.0)
		d.accel_factor = rng.randf_range(accel.x, accel.y)
	d.temperament = profile
	d.manner_profile = true
	d.manner_headway = HEADWAY[profile]
	d.politeness = POLITENESS[profile]
	d.decision_phase = rng.randf()


## Keep the race kit's traffic assumptions through the lead-in and the finish.
## The weak owner also covers a session discarded without starting.
static func race_traffic(traffic: Traffic, session: RefCounted, on: bool) -> void:
	var owner := traffic._race_traffic_owner
	if on:
		if owner != null and owner.get_ref() == session:
			return
		traffic._race_traffic_owner = weakref(session)
	else:
		if owner == null or owner.get_ref() != session:
			return
		traffic._race_traffic_owner = null
	for d in traffic.drivers():
		if on and (d.move_request >= 0 or d.move_reservation >= 0):
			traffic._lane_moves.interrupt(traffic, d, true)
		if d.manner_profile:
			reset(d, true)


static func speed_factor(d: Traffic.Driver, road_class: int) -> float:
	return LaneMoves.speed_factor(d, road_class)


static func reset(d: Traffic.Driver, keep_profile: bool) -> void:
	if not keep_profile:
		d.manner_profile = false
		d.temperament = Temperament.NORMAL
		d.manner_headway = Traffic.HEADWAY
		d.manner_base_speed = 1.0
		d.manner_base_accel = 1.0
		d.politeness = 0.35
		d.decision_phase = 0.0
	if not keep_profile:
		d.scene_glance = 0
		d.scene_departure_at = -INF
	d.scene_glance_until = 0.0
	d.scene_home = -1
	d.scene_bypass = 0
	d.manner_stop_reason = Stop.FREE
	d.horn_ready_at = 0.0
	d.attempt_ready_at = 0.0
	clear_obstruction(d)
	clear_brake(d)
	d.skid_ready_at = 0.0
	d.hazard_lamp_until = 0.0
	d.nervous_stop_until = 0.0
	d.slow_leader_generation = -1
	d.ovt_check_at = 0.0
	d.balance_check_at = 0.0
	LaneMoves.clear_overtake(d)


static func clear_obstruction(d: Traffic.Driver) -> void:
	d.obstruction_reason = Obstruction.NONE
	d.obstruction_generation = -1
	d.obstruction_edge = -1
	d.obstruction_lane = -1
	d.blocked = 0.0
	d.obstruction_horn_state = Horn.UNCHECKED
	d.reverse_used = false


## A long wait behind an authored obstruction is still solid traffic. A racer keeps the squeeze
## that takes it out of a queue: a scene placed before the race can stand in its way for minutes.
static func scene_queue(hint: SceneHint, d: Traffic.Driver) -> bool:
	return d.kind <= Traffic.Kind.VAN and d.edge == hint.edge and d.lane == hint.lane \
			and not Traffic.racing_mode(d) \
			and d.s >= hint.span.x - SCENE_APPROACH and d.s < hint.span.y


## Existing parked-obstruction negotiation owns the pull-out. The scene hint
## supplies advance warning, the far end for returning, and optional glances.
static func scene_accel(traffic: Traffic, d: Traffic.Driver, lead: Traffic.Driver,
		physical_gap: float, gap: float, pace: float, controlled: bool, dt: float) -> float:
	var hint: SceneHint = traffic.scene_hint
	if d.edge != hint.edge or d.in_conn or d.kind > Traffic.Kind.VAN or not d.route.is_empty() \
			or not LaneMoves.uses_lane_reservation(traffic, d):
		return INF
	var before := hint.span.x - d.s
	var after := d.s - hint.span.y - d.length * 0.5
	if before > SCENE_APPROACH or after > 28.0 or not in_brake_view(traffic, d):
		return INF
	var blocked_lane := d.lane == hint.lane
	if blocked_lane and after < 0.0 and lead != null and physical_gap <= SCENE_APPROACH \
			and scene_leader(hint, lead):
		# Brake into the existing signal hold, allowing for the space needed to turn out.
		# Ordinary collision braking remains binding if a closer hazard appears.
		d.scene_bypass = hint.generation
		d.scene_home = d.lane
		if not controlled and gap == physical_gap and physical_gap > 30.0 and physical_gap <= 36.0:
			_try_bypass(traffic, d, physical_gap, SCENE_GAP_ROOM)
		if d.move_state >= Move.COMMIT:
			return INF
		var room := maxf(0.0, physical_gap - LaneMoves.APPROACH_GAP)
		var approach := sqrt(2.0 * 2.0 * room)
		if d.move_state != Move.SIGNAL_AND_CHECK:
			approach = maxf(2.0, approach)
		return maxf(-2.0, (approach - d.v) / dt)
	if d.scene_bypass == hint.generation and d.scene_home != d.lane:
		if after >= 6.0 and after < 22.0 and not controlled and d.yield_t <= 0.0 \
				and d.move_state == Move.FOLLOW and d.lane + signi(d.scene_home - d.lane) == d.scene_home:
			traffic._lane_moves.request(traffic, d, MoveReason.SCENE_RETURN, d.scene_home, 0.0)
		return maxf(-GLANCE_DECEL, (SCENE_PASS_SPEED - d.v) / dt) if after < 0.0 else INF
	if blocked_lane or absi(d.lane - hint.lane) != 1:
		return INF
	return _scene_glance(traffic, d, hint, before, gap, pace, controlled, dt)


static func scene_leader(hint: SceneHint, lead: Traffic.Driver) -> bool:
	return lead != null and lead.parked and lead.edge == hint.edge and lead.lane == hint.lane \
			and lead.s >= hint.span.x and lead.s <= hint.span.y


static func _scene_glance(traffic: Traffic, d: Traffic.Driver, hint: SceneHint, before: float,
		gap: float, pace: float, controlled: bool, dt: float) -> float:
	var now := traffic.graph.clock
	var glancing := d.scene_glance == hint.generation and d.scene_glance_until > now
	if not glancing and (d.scene_glance == hint.generation or before < 0.0 \
			or before > lerpf(GLANCE_RANGE.x, GLANCE_RANGE.y, d.decision_phase)):
		return INF
	if controlled or d.yield_t > 0.0 or d.held or d.stun > 0.0 \
			or d.halting or d.daze > 0.0 or d.squeeze > 0.0 or d.move_state != Move.FOLLOW \
			or gap < maxf(18.0, d.v * 2.6) or d.v < pace * GLANCE_SPEED.x:
		d.scene_glance_until = 0.0
		return INF
	for siren: Traffic.Driver in traffic._sirens:
		if siren.active and not siren.parked and (siren.edge == d.edge or siren.next_edge == d.edge) \
				and siren.pos.distance_squared_to(d.pos) < Traffic.YIELD_REACH * Traffic.YIELD_REACH:
			d.scene_glance_until = 0.0
			return INF
	var factor := lerpf(GLANCE_SPEED.x, GLANCE_SPEED.y, d.decision_phase)
	for rear: Traffic.Driver in traffic._lane_cars[d.reg]:
		var back := d.s - rear.ls
		if back > 0.0 and back < maxf(14.0, rear.v * 2.4) and rear.v > pace * factor - 0.5:
			d.scene_glance_until = 0.0
			return INF
	if not glancing:
		d.scene_glance = hint.generation
		var roll := posmod(d.generation * 7853 + hint.generation * 5147, 10007) / 10007.0
		if roll >= GLANCE_CHANCE[d.temperament]:
			return INF
		d.scene_glance_until = now + lerpf(GLANCE_DURATION.x, GLANCE_DURATION.y, d.decision_phase)
	var a := maxf(-GLANCE_DECEL, (pace * factor - d.v) / dt)
	if a < 0.0 and traffic.census_scene_glance.is_valid():
		traffic.census_scene_glance.call(d, (d.v + a * dt) / pace)
	return a


## The gap inputs are from the same look that feeds IDM.
static func observe(traffic: Traffic, d: Traffic.Driver, lead: Traffic.Driver, gap: float,
		leader_gap: float, player_gap: float, controlled: bool, dt: float) -> float:
	if controlled or d.held or d.stun > 0.0 or d.daze > 0.0 or d.arrived or d.halting \
			or d.yield_t > 0.0 or d.in_conn or d.back != Traffic.BACK_NONE \
			or not d.visible or d.clip <= 0.0 or d.pos.distance_squared_to(traffic.player_pos) > VIEW_RANGE_SQ \
			or absf(d.pos.y - traffic.player_pos.y) > Traffic.BODY_LEVEL_GAP:
		if d.obstruction_reason != Obstruction.NONE:
			clear_obstruction(d)
		return gap

	var player_blocks := player_gap < 30.0 and player_gap == gap and player_gap < leader_gap \
			and Vector2(traffic.player_vel.x, traffic.player_vel.z).length_squared() < STOPPED_V * STOPPED_V
	if d.v >= STOPPED_V and player_blocks:
		_try_bypass(traffic, d, player_gap, 14.0)
	var reason := Obstruction.NONE
	var generation := -1
	if player_blocks and player_gap < 10.0:
		reason = Obstruction.PLAYER
	elif lead != null and leader_gap == gap and lead.edge == d.edge and lead.lane == d.lane and not lead.in_conn:
		if lead.parked and gap < 30.0:
			reason = Obstruction.PARKED
			if d.v >= STOPPED_V:
				var room := SCENE_GAP_ROOM if scene_leader(traffic.scene_hint, lead) else 12.0
				_try_bypass(traffic, d, leader_gap, room)
		elif gap < Traffic.PARKED_LOOK and _free_stall(lead):
			reason = Obstruction.STALL
		generation = lead.generation
	var approach := _bypass_gap(d, gap) if player_blocks or reason == Obstruction.PARKED else gap
	if reason == Obstruction.NONE:
		if d.obstruction_reason != Obstruction.NONE:
			clear_obstruction(d)
		return approach
	if reason != d.obstruction_reason or generation != d.obstruction_generation \
			or d.edge != d.obstruction_edge or d.lane != d.obstruction_lane:
		clear_obstruction(d)
		d.obstruction_reason = reason
		d.obstruction_generation = generation
		d.obstruction_edge = d.edge
		d.obstruction_lane = d.lane
	if d.v >= STOPPED_V:
		return approach
	d.blocked += dt
	var profile := d.temperament
	if d.obstruction_horn_state == Horn.UNCHECKED and d.blocked >= HORN_WAIT[profile]:
		_obstruction_horn(traffic, d, lead if reason != Obstruction.PLAYER else null)
	var wait: float = PASS_WAIT[profile]
	if d.blocked >= wait:
		var room := SCENE_GAP_ROOM if scene_leader(traffic.scene_hint, lead) else 12.0
		if reason == Obstruction.PLAYER:
			room = 14.0 if d.blocked < 6.0 else 9.0
		_try_bypass(traffic, d, gap, room)
		approach = _bypass_gap(d, gap)
	return approach


## The first chance to honk spends this episode's decision, including during a
## cooldown. Only a fresh obstruction can make another ordinary request.
static func _obstruction_horn(traffic: Traffic, d: Traffic.Driver, lead: Traffic.Driver) -> void:
	d.obstruction_horn_state = Horn.DECLINED
	var now := traffic.graph.clock
	if now < d.horn_ready_at or not can_horn(traffic, d):
		return
	if lead != null and (not LaneMoves._ordinary_horn_driver(lead) or lead.halting or lead.manner_stop_reason == Stop.CONTROL \
			or absf(lead.pos.y - d.pos.y) > Traffic.BODY_LEVEL_GAP):
		return
	var player := d.obstruction_reason == Obstruction.PLAYER
	var chances := PLAYER_HORN_CHANCE if player else STALL_HORN_CHANCE
	if traffic._horn_rng.randf() >= chances[d.temperament]:
		return
	_request_horn(d, now)
	if player:
		traffic.blocked_by_player.emit(d)
	else:
		traffic.obstruction_horn.emit(d)


## Connects traffic's horn and hard-brake signals to the sound owner. Kept here (not in main.gd) so the
## horn rules stay with the town manners that decide them.
static func wire_sound(traffic: Traffic, sfx: Sfx) -> void:
	traffic.hard_braked.connect(sfx.try_traffic_brake)
	traffic.blocked_by_player.connect(func(d: Traffic.Driver) -> void:
		if d.obstruction_reason == Obstruction.PLAYER:
			sfx.try_traffic_horn(d.pos, d.temperament == Temperament.IMPATIENT,
					-1.5, Sfx.HornReason.PLAYER_BLOCK)
		elif can_horn(traffic, d):
			sfx.horn(d.pos, Sfx.HornReason.PLAYER_BLOCK))
	traffic.obstruction_horn.connect(func(d: Traffic.Driver) -> void:
		var impatient := d.temperament == Temperament.IMPATIENT
		sfx.try_traffic_horn(d.pos, impatient, -2.0 if impatient else -4.0, Sfx.HornReason.NPC_STALL))
	traffic.bumped_driver.connect(func(d: Traffic.Driver) -> void: sfx.horn(d.pos, Sfx.HornReason.BUMP))


## A red can be just past the binding physical gap, e.g. beyond a stopped player.
## Check the local approach only when a horn is considered.
static func can_horn(traffic: Traffic, d: Traffic.Driver, recovery := false) -> bool:
	var eligible := LaneMoves._ordinary_horn_driver(d) or (recovery and d.active and traffic.recovery_on(d))
	return d.edge >= 0 and eligible and d.visible and d.clip > 0.0 and not d.parked and not d.in_conn \
			and not d.held and not d.halting and not d.arrived and d.stun <= 0.0 and d.daze <= 0.0 \
			and d.yield_t <= 0.0 and d.back == Traffic.BACK_NONE and d.manner_stop_reason != Stop.CONTROL \
			and absf(d.pos.y - traffic.player_pos.y) <= Traffic.BODY_LEVEL_GAP \
			and traffic._red_gap(d) > Traffic.PARKED_LOOK + d.length


## Competitive recovery spends the same horn cooldown and emits only the ambient sound.
static func request_recovery_horn(traffic: Traffic, d: Traffic.Driver) -> bool:
	var now := traffic.graph.clock
	if now < d.horn_ready_at or not can_horn(traffic, d, true):
		return false
	_request_horn(d, now)
	traffic.obstruction_horn.emit(d)
	return true


## Road life owns the joke at a green. It can spend the same episode's one request
## if the driver has not already honked at the player.
static func claim_green_horn(traffic: Traffic, d: Traffic.Driver) -> bool:
	var now := traffic.graph.clock
	if traffic._race_traffic_owner != null or d.v >= STOPPED_V or now < d.horn_ready_at or not can_horn(traffic, d):
		return false
	if not traffic.town_manners:
		# Nobody notes what holds a car up with the living town off: the driver's cooldown alone decides.
		d.horn_ready_at = now + HORN_COOLDOWN[d.temperament]
		return true
	if d.obstruction_reason != Obstruction.PLAYER or d.obstruction_horn_state == Horn.REQUESTED:
		return false
	_request_horn(d, now)
	return true


static func _request_horn(d: Traffic.Driver, now: float) -> void:
	d.obstruction_horn_state = Horn.REQUESTED
	d.horn_ready_at = now + HORN_COOLDOWN[d.temperament]


static func _free_stall(lead: Traffic.Driver) -> bool:
	return lead.manner_profile and lead.v < STOPPED_V and lead.still >= STALL_SECONDS \
			and lead.manner_stop_reason == Stop.FREE and lead.obstruction_reason == Obstruction.NONE \
			and not lead.held and lead.stun <= 0.0 \
			and lead.daze <= 0.0 and not lead.arrived and not lead.halting and lead.yield_t <= 0.0 \
			and lead.route.is_empty() and lead.race_accel <= 0.0 and not lead.chase


## The rolling approach and the stopped negotiation use the same intention.
static func _try_bypass(traffic: Traffic, d: Traffic.Driver, gap: float, room: float) -> void:
	# Everybody waits for the animals: nobody swings out round the car that stopped for them.
	if traffic.crossing_ahead(d):
		return
	if traffic.graph.clock >= d.attempt_ready_at and d.route.is_empty():
		traffic._lane_moves.request(traffic, d, MoveReason.OBSTACLE, -1, room, gap)


## A scripted civilian without a profile can still negotiate a stopped obstacle.
## The legacy driver keeps its own decisions when this returns -INF.
static func plain_bypass(traffic: Traffic, d: Traffic.Driver, parked: bool, leader_gap: float,
		player_gap: float, gap: float, controlled: bool, dt: float) -> float:
	if not LaneMoves.uses_lane_reservation(traffic, d):
		return -INF
	if controlled or d.in_conn or d.yield_t > 0.0:
		return gap
	var player := player_gap == gap and Vector2(traffic.player_vel.x, traffic.player_vel.z).length_squared() \
			< STOPPED_V * STOPPED_V
	if player or (parked and leader_gap == gap):
		if d.v < STOPPED_V:
			d.blocked += dt
		if d.v >= STOPPED_V or d.blocked >= PASS_WAIT[d.temperament]:
			_try_bypass(traffic, d, gap, 14.0 if player else 12.0)
		return _bypass_gap(d, gap)
	d.blocked = 0.0
	return gap


## An available arc can close temporarily while the driver is approaching.
## Keep the steering room while its recorded obstacle still binds the gap.
static func _bypass_gap(d: Traffic.Driver, gap: float) -> float:
	return LaneMoves.bypass_gap(d, gap)


## Once the driver starts the verified arc, let it use the room reserved
## for steering. The committed step still checks the actual body clearance.
static func bypass_minimum(d: Traffic.Driver, gap: float) -> float:
	if d.move_source_held and d.move_state == Move.CROSS and LaneMoves._is_bypass(d) \
			and absf(d.s + gap - d.move_obstacle_at) < 1.5:
		return LaneMoves.MIN_BYPASS_GAP
	return Traffic.MIN_GAP


## Visit a bounded number of slots in rotation. A car entering the registered
## lane becomes a leader immediately through the normal lane look.
## The same scope applies to the predictive look, visual feedback and skid request.
static func in_brake_view(traffic: Traffic, d: Traffic.Driver) -> bool:
	return LaneMoves.in_brake_view(traffic, d)


static func look_crossings(traffic: Traffic) -> void:
	var movers := traffic.brake_lane_movers
	for i in range(movers.size() - 1, -1, -1):
		var d := movers[i]
		if not d.active or d.parked or d.in_conn or (d.off == d.off_target and d.slide == 0.0):
			movers.remove_at(i)
	var cars := traffic._active
	var count := cars.size()
	var cursor := traffic.brake_look_cursor
	var looks := 0
	var player_speed := traffic.player_vel.length()
	for i in mini(count, CROSS_SLOTS):
		if cursor >= count:
			cursor = 0
		var d := cars[cursor]
		cursor += 1
		if not d.visible or not d.manner_profile or d.race_accel > 0.0 or d.parked or d.v <= STOPPED_V:
			continue
		if not LaneMoves.in_brake_view(traffic, d) or not _can_predict(d):
			continue
		_look_crossing(traffic, d, player_speed)
		looks += 1
		if looks == CROSS_LOOKS:
			break
	traffic.brake_look_cursor = cursor


static func note_lane_mover(traffic: Traffic, d: Traffic.Driver) -> void:
	if traffic.town_manners and traffic._race_traffic_owner == null and not traffic.brake_lane_movers.has(d):
		traffic.brake_lane_movers.append(d)


static func _can_predict(d: Traffic.Driver) -> bool:
	return d.v > STOPPED_V and not d.held and d.stun <= 0.0 and not d.arrived \
			and d.back == Traffic.BACK_NONE and d.squeeze <= 0.0 and d.daze <= 0.0


static func _look_crossing(traffic: Traffic, d: Traffic.Driver, player_speed: float) -> void:
	var best := INF
	var generation := -1
	var player_reach := (d.v + player_speed) * BRAKE_HORIZON + (d.length + Traffic.PLAYER_LONG) * 0.5 + 1.0
	if d.pos.distance_squared_to(traffic.player_pos) <= player_reach * player_reach:
		best = _swept_ttc(traffic, d, null)
	if not d.in_conn:
		var g := traffic.graph
		var e := d.edge
		var moving_across := absf(d.off_target - d.off) > 0.02
		if moving_across:
			for lane in range(maxi(d.lane - 1, 0), mini(d.lane + 2, g.e_lanes[e])):
				if lane == d.lane:
					continue
				for other: Traffic.Driver in traffic._lane_cars[g.e_lane0[e] + lane]:
					var ttc := _neighbor_ttc(traffic, d, other)
					if ttc < best:
						best = ttc
						generation = other.generation
		else:
			for other in traffic.brake_lane_movers:
				if other.edge == e and other.lane != d.lane:
					var ttc := _neighbor_ttc(traffic, d, other)
					if ttc < best:
						best = ttc
						generation = other.generation
			var moves: LaneMoves = traffic._lane_moves
			for i in moves.owner_count:
				var other := moves.owners[i]
				if other.edge == e and other.lane != d.lane and other.move_state >= Move.CROSS:
					var ttc := _neighbor_ttc(traffic, d, other)
					if ttc < best:
						best = ttc
						generation = other.generation
		# Reversed graph edges can share a carriageway. Only their closest lane can
		# intrude in our lane through a lane change or shove.
		var reverse := g.e_reverse[e]
		if reverse >= 0 and (d.lane == 0 or moving_across):
			for other: Traffic.Driver in traffic._lane_cars[g.e_lane0[reverse]]:
				if other.in_conn or other.ghost or other.parked or other.v <= STOPPED_V:
					continue
				if not moving_across and absf(other.off_target - other.off) <= 0.02 \
						and absf(d.off + other.off) > (d.size.x + other.size.x) * 0.5 + 0.35:
					continue
				var reach := (d.v + other.v) * BRAKE_HORIZON + (d.length + other.length) * 0.5 + 1.0
				if d.pos.distance_squared_to(other.pos) > reach * reach:
					continue
				var ttc := _swept_ttc(traffic, d, other)
				if ttc < best:
					best = ttc
					generation = other.generation
	if best <= BRAKE_HORIZON:
		_mark_hazard(traffic, d, best, generation)


static func _neighbor_ttc(traffic: Traffic, d: Traffic.Driver, other: Traffic.Driver) -> float:
	var reach := d.v * BRAKE_HORIZON + (d.length + other.length) * 0.5 + 1.0
	if other.s < d.s or other.s - d.s > reach or other.ghost or other.parked or other.in_conn:
		return INF
	return _swept_ttc(traffic, d, other)


## Read the physical gap from the existing lane look, ahead of the stop gaps.
## Holds last 0.18 s so a briefly absent crossing cannot release the brakes.
static func brake_limit(traffic: Traffic, d: Traffic.Driver, lead: Traffic.Driver, gap: float) -> float:
	if not _can_predict(d) or not LaneMoves.in_brake_view(traffic, d):
		_clear_hazard(d)
		return INF
	if lead != null and gap <= (d.v - lead.v) * BRAKE_HORIZON:
		var ttc := _leader_ttc(traffic.graph, d, lead, gap)
		if ttc <= BRAKE_HORIZON:
			_mark_hazard(traffic, d, ttc, lead.generation)
	if traffic.graph.clock >= d.hazard_until:
		_clear_hazard(d)
		return INF
	return -8.0 if d.hazard_ttc < 1.2 else -5.0


static func _mark_hazard(traffic: Traffic, d: Traffic.Driver, ttc: float, generation: int) -> void:
	var now := traffic.graph.clock
	if generation == d.hazard_generation or ttc <= d.hazard_ttc or now >= d.hazard_until:
		d.hazard_generation = generation
		d.hazard_ttc = ttc
		d.hazard_until = now + HAZARD_HOLD


static func _clear_hazard(d: Traffic.Driver) -> void:
	d.hazard_ttc = INF
	d.hazard_generation = -1
	d.hazard_until = 0.0


static func _leader_ttc(graph: LaneGraph, d: Traffic.Driver, lead: Traffic.Driver, gap: float) -> float:
	var closing := d.v - lead.v
	if gap > d.v * BRAKE_HORIZON:
		return INF
	var same_road := d.edge == lead.edge and d.in_conn == lead.in_conn \
			and (not d.in_conn or (d.next_edge == lead.next_edge and d.lane == lead.lane))
	if not same_road or lead.parked or absf(lead.off_target - lead.off) > 0.02 \
			or absf(d.off_target - d.off) > 0.02 or absf(lead.slide) > 0.02:
		# Cars on a connector can register on a lane before their bodies are in it.
		# A parked car can also be registered with an angle or lateral offset.
		return _swept_ttc_for_leader(graph, d, lead)
	if closing <= 0.5 or gap > closing * BRAKE_HORIZON:
		return INF
	if not d.in_conn and absf(lead.pos.y - graph.height(d.edge, lead.s)) > Traffic.BODY_LEVEL_GAP:
		return INF
	if lead.v < STOPPED_V and not lead.parked \
			and (lead.manner_stop_reason != Stop.FREE or lead.held or lead.halting or lead.still >= STALL_SECONDS) \
			and gap >= Traffic.MIN_GAP + closing * closing / (2.0 * Traffic.DECEL):
		return INF  # Enough room for the normal approach to a stationary queue.
	return maxf(gap, 0.0) / closing


static func _swept_ttc_for_leader(graph: LaneGraph, d: Traffic.Driver, lead: Traffic.Driver) -> float:
	return _trajectory_ttc(graph, d, lead, lead.pos, Vector3.ZERO, lead.yaw, lead.length, lead.size.x)


static func _swept_ttc(traffic: Traffic, d: Traffic.Driver, other: Traffic.Driver) -> float:
	if other != null:
		return _swept_ttc_for_leader(traffic.graph, d, other)
	return _trajectory_ttc(traffic.graph, d, null, traffic.player_pos, traffic.player_vel,
			traffic.player_yaw, Traffic.PLAYER_LONG, Traffic.PLAYER_WIDE)


## Sweep the rectangles in the local road axes. Straight trajectories need one interval.
## Subdivide connectors, bends and lateral moves to account for changing heading and speed.
static func _trajectory_ttc(graph: LaneGraph, d: Traffic.Driver, other: Traffic.Driver,
		at: Vector3, velocity: Vector3, yaw: float, length: float, width: float) -> float:
	var way := Vector2(-sin(d.yaw), -cos(d.yaw))
	var rel := Vector2(at.x - d.pos.x, at.z - d.pos.z)
	if rel.dot(way) < -0.5:
		return INF  # A car arriving from behind should brake for us.
	var other_moving := other != null and not other.parked
	var steps := 1
	if _curved(graph, d) or (other_moving and _curved(graph, other)):
		steps = 4
	var dt := BRAKE_HORIZON / steps
	var from := d.pos
	var other_from := at
	for i in steps:
		var t := dt * (i + 1)
		var to := _road_position(graph, d, t)
		var other_to := _road_position(graph, other, t) if other_moving else at + velocity * t
		var advance := Vector2(to.x - from.x, to.z - from.z)
		var other_advance := Vector2(other_to.x - other_from.x, other_to.z - other_from.z)
		var axis := advance.normalized() if advance.length_squared() > 0.0001 else way
		var other_axis := other_advance.normalized() if other_moving and other_advance.length_squared() > 0.0001 \
				else Vector2(-sin(yaw), -cos(yaw))
		rel = Vector2(other_from.x - from.x, other_from.z - from.z)
		var delta := other_advance - advance
		var first := LaneMoves._overlap_time(rel, delta, axis, other_axis, Vector2(d.length, d.size.x) * 0.5,
				Vector2(length, width) * 0.5, other_from.y - from.y, other_to.y - to.y)
		if first <= 1.0 and (first > 0.0 or rel.dot(delta) < 0.0):
			return (i + first) * dt
		from = to
		other_from = other_to
	return INF


static func _curved(g: LaneGraph, d: Traffic.Driver) -> bool:
	var end := d.s + d.v * BRAKE_HORIZON
	return d.in_conn or absf(d.off_target - d.off) > 0.02 or absf(d.slide) > 0.02 \
			or (d.next_edge >= 0 and end > g.e_s1[d.edge]) \
			or g.seek(d.edge, end, d.seg) != d.seg


## Read the same rail and connector as _place. The sample never moves a lane cursor.
static func _road_position(g: LaneGraph, d: Traffic.Driver, t: float) -> Vector3:
	var e := d.edge
	var s := d.s + d.v * t
	var off := d.off
	if d.daze > 0.0 and d.slide != 0.0:
		var speed := absf(d.slide)
		var sliding := minf(t, minf(d.daze, speed / Traffic.SLIDE_DECEL))
		var drift := signf(d.slide) * sliding * (speed - Traffic.SLIDE_DECEL * sliding * 0.5)
		off = clampf(off + drift, minf(off, d.off_target - Traffic.SHOVE_ACROSS),
				maxf(off, d.off_target + Traffic.SHOVE_ACROSS))
	if d.move_state == Move.CROSS or d.move_state == Move.RECOVER:
		var progress := minf(1.0, d.move_progress + minf(t / d.move_duration, d.v * t / maxf(8.0, d.move_distance)))
		off = lerpf(d.move_curve_from, d.off_target, LaneMoves.quintic(progress))
	else:
		off = move_toward(off, d.off_target, Traffic.TOWN_LANE_SPEED * maxf(t - maxf(d.daze, 0.0), 0.0))
	if d.in_conn or (d.next_edge >= 0 and s >= g.e_s1[e]):
		var cu := d.cu + d.v * t * d.conn_pace if d.in_conn \
				else (s - g.e_s1[e]) * d.conn_pace
		if cu < d.conn_len:
			var fraction := cu / d.conn_len
			var p := LaneGraph.bezier(d.conn, fraction)
			return Vector3(p.x, lerpf(d.conn_y0, d.conn_y1, fraction), p.y)
		e = d.next_edge
		s = g.e_s0[e] + cu - d.conn_len
		off = g.lane_offset(e, d.next_lane)
	var p := g.point_at(e, s, off)
	return Vector3(p.x, g.height(e, s), p.y)


static func clear_brake(d: Traffic.Driver) -> void:
	_clear_hazard(d)
	clear_brake_visuals(d)


static func clear_brake_visuals(d: Traffic.Driver) -> void:
	if d.brake_lamp_hold > 0.0 or d.town_brake_lamp:
		d.brake_lamp = false
	d.town_brake_lamp = false
	d.brake_lamp_hold = 0.0
	d.brake_pitch = 0.0
	d.hard_brake_active = false


static func visible_brake(traffic: Traffic, d: Traffic.Driver, speed_before: float, waiting: bool, dt: float) -> void:
	if not LaneMoves.in_brake_view(traffic, d):
		clear_brake_visuals(d)
	elif not d.town_brake_lamp or not waiting or d.v > BRAKE_STOPPED or d.brake_pitch > 0.0 \
			or d.accel_now <= BRAKE_THRESHOLD:
		brake_feedback(traffic, d, speed_before, waiting, dt)


## A stopped car holds its brake at a signal, in a queue, or during crash recovery.
static func brake_lights(d: Traffic.Driver, now: float, braking: bool, stopped: bool) -> void:
	if braking:
		d.brake_lamp_hold = now + BRAKE_HOLD
	d.town_brake_lamp = braking or now < d.brake_lamp_hold or stopped
	if d.brake_lamp != d.town_brake_lamp:
		d.brake_lamp = d.town_brake_lamp


static func brake_feedback(traffic: Traffic, d: Traffic.Driver, speed_before: float, waiting: bool, dt: float) -> void:
	var braking := d.accel_now <= BRAKE_THRESHOLD
	var stopped := d.v <= BRAKE_STOPPED and waiting
	if not braking and not stopped and not d.town_brake_lamp and d.brake_pitch == 0.0:
		return
	var now := traffic.graph.clock
	brake_lights(d, now, braking, stopped)
	if braking or d.brake_pitch > 0.0:
		var max_pitch := deg_to_rad(MAX_PITCH[d.kind])
		var target := max_pitch * clampf(d.accel_now / -8.0, 0.0, 1.0) if braking else 0.0
		if d.brake_pitch == 0.0 and not traffic._brake_visuals.has(d):
			traffic._brake_visuals.append(d)
		d.brake_pitch = move_toward(d.brake_pitch, target, max_pitch * dt / (0.10 if target > d.brake_pitch else 0.28))
	var hard := d.accel_now < HARD_BRAKE
	if hard and not d.hard_brake_active and speed_before > SKID_SPEED and now >= d.skid_ready_at:
		d.skid_ready_at = now + SKID_COOLDOWN
		traffic.hard_braked.emit(d.pos)
	d.hard_brake_active = hard


## Existing shove and daze run first. One substantial hit opens a bounded recovery episode.
static func bump(traffic: Traffic, d: Traffic.Driver, speed: float) -> void:
	var now := traffic.graph.clock
	if now < d.hazard_lamp_until or speed < Traffic.FULL_HIT:
		return
	d.hazard_lamp_until = now + BUMP_HAZARDS
	if not traffic._brake_visuals.has(d):
		traffic._brake_visuals.append(d)
	clear_obstruction(d)
	if d.temperament == Temperament.NERVOUS:
		var braking_time := maxf(d.daze, d.v / Traffic.DAZE_DECEL)
		d.nervous_stop_until = now + minf(braking_time + 0.75, 3.0)


const Move := LaneMove.Move
const MoveReason := LaneMove.MoveReason
enum OvertakeEvent { OPPORTUNITY, ACCEPTED, PASSED, RETURN_OPPORTUNITY, RETURNED }
enum OvertakeStage {
	ELIGIBLE, MOVING_SLOWER_LEADER, OBSERVED, SPEED_ADVANTAGE, PERMITTED_LANE,
	SERVES_EXIT, FREE_TRAVEL, GAP_INCENTIVE, SAFETY, ACCEPTED,
}


class LaneMoves:
	const CAPACITY := 192
	const TAIL := 0.35
	const JUNCTION_BUFFER := 6.0
	const APPROACH_GAP := 9.7
	const MIN_BYPASS_GAP := 0.85
	const BYPASS_SPEED := 4.5
	const PEAK_SLOPE := 1.875
	const CLOSE_ARC := 0.78
	const SLICE := 0.25
	const SIDE := 0.30
	const BODY := 0.50
	const NO_SEAM := Vector3i(-1, -1, -1)
	const YAW := 8.0 * PI / 180.0

	var requests: Array[Traffic.Driver] = []
	var owners: Array[Traffic.Driver] = []
	var request_count := 0
	var owner_count := 0
	var warm_peak_usec := 0
	var stale_records := 0
	## Number of reservations carried across an ordinary road split.
	var seam_crossings := 0
	var _warm_cell := -1
	var _warm_queue := PackedInt32Array()
	var _warm_seen := PackedInt32Array()
	var _warm_epoch := 0
	var _warm_head := 0
	var _warm_end := 0
	var _wanted_edge := -1

	# Only off-rail actors have entries here. Handle slots stay stable while the
	# packed active list can swap entries on removal. The player supplies its live pose.
	var _near_slots := PackedInt32Array()
	var _near_reverse := PackedInt32Array()
	var _near_at := PackedVector3Array()
	var _near_velocity := PackedVector3Array()
	var _near_axis := PackedVector2Array()
	var _near_half := PackedVector2Array()
	var _near_driver: Array[Traffic.Driver] = []
	var _near_count := 0

	func setup(graph: LaneGraph) -> void:
		requests.resize(CAPACITY)
		owners.resize(CAPACITY)
		_warm_queue.resize(graph.e_lanes.size())
		_warm_seen.resize(graph.e_lanes.size())
		_grow_near(32)

	func _grow_near(capacity: int) -> void:
		var first := _near_reverse.size()
		_near_slots.resize(capacity)
		_near_reverse.resize(capacity)
		_near_at.resize(capacity)
		_near_velocity.resize(capacity)
		_near_axis.resize(capacity)
		_near_half.resize(capacity)
		_near_driver.resize(capacity)
		for i in range(first, capacity):
			_near_slots[i] = i
			_near_reverse[i] = -1

	## Register at actor creation or parking. Refresh its pose and velocity in place.
	func add_near(d: Traffic.Driver = null) -> int:
		if _near_count == _near_slots.size():
			_grow_near(maxi(32, _near_count * 2))
		var slot := _near_slots[_near_count]
		_near_reverse[slot] = _near_count
		_near_count += 1
		_near_driver[slot] = d
		return slot

	func update_near(slot: int, at: Vector3, velocity: Vector3, yaw: float, size: Vector2) -> void:
		_near_at[slot] = at
		_near_velocity[slot] = velocity
		_near_axis[slot] = Vector2(-sin(yaw), -cos(yaw))
		_near_half[slot] = size * 0.5

	func drop_near(slot: int) -> void:
		if slot < 0:
			return
		var i := _near_reverse[slot]
		_near_count -= 1
		var last := _near_slots[_near_count]
		_near_slots[i] = last
		_near_reverse[last] = i
		_near_slots[_near_count] = slot
		_near_reverse[slot] = -1
		_near_driver[slot] = null

	func has_near_occupants() -> bool:
		return _near_count > 0

	## Existing call sites submit intentions during their drive step. All are tested
	## against the next frame's poses, before any driver advances on that frame.
	func request(traffic: Traffic, d: Traffic.Driver, reason: MoveReason, lane: int, room: float,
			obstacle_gap := INF) -> bool:
		var now := traffic.graph.clock
		if d.move_state >= Move.SIGNAL_AND_CHECK:
			return d.move_reason == reason and d.move_state <= Move.SETTLE
		var works := reason == MoveReason.WORKS_RETURN or (reason == MoveReason.MERGE and _ends_at_works(traffic.graph, d, d.lane))
		if now < d.move_retry or not _eligible(traffic, d, works):
			return false
		if d.move_request >= 0:
			if reason < d.move_reason:
				return false
			if d.move_reason == MoveReason.OVERTAKE and reason != MoveReason.OVERTAKE:
				clear_overtake(d)
		else:
			if request_count == requests.size():
				return false
			d.move_request = request_count
			requests[request_count] = d
			request_count += 1
		# Keep the waiting age across the longest gap retry.
		if now - d.move_requested_at > 2.3 or d.move_reason != reason or d.move_request_lane != lane:
			d.move_wait_since = now - maxf(d.blocked, d.still)
		d.move_requested_at = now
		d.move_reason = reason
		d.move_request_lane = lane
		d.move_request_room = room
		d.move_obstacle_at = d.s + obstacle_gap
		d.move_state = Move.PREPARE
		return true

	func _eligible(traffic: Traffic, d: Traffic.Driver, works := false) -> bool:
		return d.active and d.reg >= 0 and not d.parked and not d.in_conn and not d.held \
				and (not d.on_cut or traffic.recovery_lane_in_view(d)) \
				and not d.arrived and not d.halting and d.back == Traffic.BACK_NONE and d.daze <= 0.0 \
				and d.stun <= 0.0 and d.nervous_stop_until <= traffic.graph.clock \
				and traffic.graph.e_lanes[d.edge] > 1 \
				and (works or in_brake_view(traffic, d) or traffic.recovery_lane_in_view(d)) \
				and absf(d.off - d.off_target) < 0.04

	## The observed episode can outlive a rejected gap. The passing objective cannot.
	static func clear_overtake(d: Traffic.Driver) -> void:
		d.ovt_leader_id = 0
		d.ovt_leader_generation = -1
		d.ovt_home_lane = -1
		d.ovt_previous_home_lane = -1
		d.ovt_deadline = 0.0
		d.ovt_return_ready_at = INF
		d.ovt_completed = false
		d.ovt_return_offered = false
		d.ovt_service = false


	static func overtake_driver(traffic: Traffic, d: Traffic.Driver) -> bool:
		return d.manner_profile and d.kind != Traffic.Kind.BUS and d.route.is_empty() \
				and uses_lane_reservation(traffic, d)

	## A view change can trigger a population cull midway through a committed
	## crossing. Let the placed body settle within its reserved time window.
	static func finishing_overtake(traffic: Traffic, d: Traffic.Driver) -> bool:
		return d.move_reason == MoveReason.OVERTAKE and not d.ovt_service and d.move_progress > 0.0 \
				and (d.move_state == Move.CROSS or d.move_state == Move.SETTLE) \
				and traffic.graph.clock < d.move_started_at + d.move_duration + TAIL


	## Both lanes must keep their order and separate landings across the same-level connector.
	static func overtake_landing(g: LaneGraph, d: Traffic.Driver, edge: int, lane: int) -> int:
		var from := d.edge
		var home := d.ovt_home_lane
		if home < 0 or d.move_state != Move.FOLLOW or edge != d.next_edge or d.on_cut \
				or not _straight_continuation(g, from, edge) \
				or not g.lane_allows(from, home, edge) or not g.lane_allows(from, d.lane, edge) \
				or g.next_lane(from, d.lane, edge) != lane:
			return -1
		var landing := g.next_lane(from, home, edge)
		if landing - lane != home - d.lane or not g.lane_available_for(edge, landing, LaneGraph.VehicleClass.ORDINARY) \
				or not g.lane_available_for(edge, lane, LaneGraph.VehicleClass.ORDINARY):
			return -1
		return landing


	static func _straight_continuation(g: LaneGraph, from: int, to: int) -> bool:
		return to >= 0 and g.e_bridge[from] == g.e_bridge[to] and g.e_dk[from] == g.e_dk[to] and g.e_tn[from] == g.e_tn[to] \
				and absf(g.direction(from, g.e_s1[from]).angle_to(g.direction(to, g.e_s0[to]))) < 0.25


	static func continue_overtake(g: LaneGraph, d: Traffic.Driver, edge: int, lane: int) -> void:
		var landing := overtake_landing(g, d, edge, lane)
		if landing < 0:
			clear_overtake(d)
		else:
			d.ovt_previous_home_lane = d.ovt_home_lane
			d.ovt_home_lane = landing

	## Follow the binding lead from IDM. Only the staggered look can submit a request.
	func consider_overtake(traffic: Traffic, d: Traffic.Driver, lead: Traffic.Driver, gap: float,
			pace: float, following: bool) -> float:
		var now := traffic.graph.clock
		if d.ovt_leader_id != 0:
			if d.move_state == Move.FOLLOW and not d.in_conn and now >= d.ovt_check_at:
				d.ovt_check_at = now + OVT_LOOK_INTERVAL
				_track_overtake(traffic, d, pace)
			if d.ovt_service and d.move_reason == MoveReason.OVERTAKE and following and lead != null \
					and lead.generation == d.ovt_leader_generation:
				return bypass_gap(d, gap)
			return gap
		if not following or lead == null or d.kind > Traffic.Kind.VAN or not d.visible \
				or traffic.graph.e_lanes[d.edge] < 2 or gap > maxf(28.0, 2.5 * pace) or lead.edge != d.edge \
				or lead.lane != d.lane or lead.in_conn or d.in_conn or d.move_state != Move.FOLLOW \
				or pace <= lead.v:
			d.slow_leader_generation = -1
			return gap
		if d.slow_leader_generation != lead.generation:
			d.slow_leader_generation = lead.generation
			d.slow_leader_since = now
			d.ovt_check_at = now + OVT_LOOK_INTERVAL * d.decision_phase
			d.ovt_opportunity_seen = false
		if now < d.ovt_check_at:
			return gap
		d.ovt_check_at = now + OVT_LOOK_INTERVAL
		if not overtake_driver(traffic, d) or d.yield_t > 0.0 or d.squeeze > 0.0:
			d.slow_leader_generation = -1
			return gap
		var service := _stopped_bus(lead)
		if not service and (not _ordinary_horn_driver(lead) or lead.v < STOPPED_V):
			d.slow_leader_since = now
			return gap
		if not _eligible(traffic, d) or pace - lead.v < OVT_ADVANTAGE[d.temperament]:
			return gap
		if not service and (now - d.slow_leader_since < OVT_OBSERVE[d.temperament] or _obeys_control(traffic, lead)):
			return gap
		if not d.ovt_opportunity_seen:
			d.ovt_opportunity_seen = true
			_overtake_event(traffic, d, OvertakeEvent.OPPORTUNITY)
		if request(traffic, d, MoveReason.OVERTAKE, -1, 0.0, gap if service else INF):
			# An instance ID avoids retaining pooled Drivers. The generation guards reuse.
			d.ovt_leader_id = lead.get_instance_id()
			d.ovt_leader_generation = lead.generation
			d.ovt_home_lane = d.lane
			d.ovt_service = service
		return gap

	static func _stopped_bus(lead: Traffic.Driver) -> bool:
		return lead.kind == Traffic.Kind.BUS and lead.shape != Models.BUS_FIRE and lead.halting and lead.halt_e == lead.edge

	## Prepare for the exit or distribute a rolling queue. An active pass
	## owns its return, and a pace advantage belongs to the pass policy.
	func consider_balance(traffic: Traffic, d: Traffic.Driver, lead: Traffic.Driver, gap: float, pace: float) -> void:
		var g := traffic.graph
		var e := d.edge
		if g.clock < d.balance_check_at or g.clock < d.move_retry or d.move_state != Move.FOLLOW \
				or d.ovt_leader_id != 0 or d.in_conn or g.e_lanes[e] < 2 or d.next_edge < 0 \
				or d.v < 4.0 or d.yield_t > 0.0 or d.squeeze > 0.0 or (lead != null and _stationary(lead)):
			return
		if not overtake_driver(traffic, d) or not _eligible(traffic, d):
			return
		d.balance_check_at = g.clock + lerpf(0.9, 1.6, d.decision_phase)
		if not g.lane_allows(e, d.lane, d.next_edge):
			request(traffic, d, MoveReason.BALANCE, -1, 0.0)
			return
		var turn := g.direction(e, g.e_s1[e]).angle_to(g.direction(d.next_edge, g.e_s0[d.next_edge]))
		if absf(turn) >= 2.5:
			return
		var preparing := absf(turn) >= 0.38 and g.e_s1[e] - d.s <= 95.0
		if not preparing and lead != null and pace - lead.v >= OVT_ADVANTAGE[d.temperament]:
			return
		if not preparing and lead != null and gap <= d.v * 1.6 + Traffic.MIN_GAP:
			# Require materially more room before leaving a rolling queue.
			request(traffic, d, MoveReason.BALANCE, -1, gap + 8.0)
			return
		var lane := d.lane + (-1 if preparing and turn < 0.0 else 1)
		if lane < 0 or lane >= g.e_lanes[e] or not g.lane_allows(e, lane, d.next_edge) \
				or not g.lane_available_for(e, lane, LaneGraph.VehicleClass.ORDINARY):
			return
		request(traffic, d, MoveReason.BALANCE, lane, 0.0)

	## The destination must support cruising after the crossing. Give a target
	## follower both its own comfort gap and the mover's braking limit.
	func _balance_room(traffic: Traffic, d: Traffic.Driver, lane: int, horizon: float, forward: float,
			before: Vector3i, after: Vector3i) -> bool:
		var g := traffic.graph
		return _balance_slice(traffic, d, g.e_lane0[d.edge] + lane, d.s, horizon, forward) \
				and (before.x < 0 or _balance_slice(traffic, d, g.e_lane0[before.x] + before.z,
					d.s + g.e_len[before.x], horizon, forward)) \
				and (after.x < 0 or _balance_slice(traffic, d, g.e_lane0[after.x] + after.z,
					d.s - g.e_len[d.edge], horizon, forward))

	func _balance_slice(traffic: Traffic, d: Traffic.Driver, rail: int, station: float,
			horizon: float, forward: float) -> bool:
		var profile := d.temperament
		var pace := _pace(traffic, d)
		for o: Traffic.Driver in traffic._lane_cars[rail]:
			var delta := o.ls - station
			var half := (d.length + o.length) * 0.5
			if delta >= 0.0:
				var front_speed := 0.0 if _stationary(o) else o.v
				var gap := Traffic.MIN_GAP + d.v * float(OVT_FRONT_TIME[profile])
				gap += maxf(0.0, forward - front_speed * horizon) + maxf(0.0, pace - front_speed) * 1.25
				if delta - half < gap:
					return false
			elif not o.parked:
				var rear_speed := o.v
				var gap := -delta - half - maxf(0.0, rear_speed - d.v) * horizon
				var comfortable := maxf(Traffic.MIN_GAP + rear_speed * float(OVT_REAR_TIME[profile]),
						_comfortable_gap(rear_speed, d.v, _headway(traffic, o)))
				if gap < comfortable or _following_acceleration(traffic, o, rear_speed, _pace(traffic, o),
						gap, d.v) < OVT_BRAKING[profile]:
					return false
		return true

	static func _stationary(o: Traffic.Driver) -> bool:
		return o.v < STOPPED_V or o.parked or o.held or o.halting

	static func _is_bypass(d: Traffic.Driver) -> bool:
		return d.move_reason == MoveReason.OBSTACLE or (d.move_reason == MoveReason.OVERTAKE and d.ovt_service) \
				or (d.move_reason == MoveReason.MERGE and d.move_obstacle_at < INF)

	static func _obeys_control(traffic: Traffic, d: Traffic.Driver) -> bool:
		var look := maxf(10.0, d.v * OVT_FREE_SECONDS)
		return d.held or d.halting or (d.v < STOPPED_V and d.manner_stop_reason == Stop.CONTROL) \
				or minf(d.cross_gap, d.tram_gap) < look or traffic._red_gap(d) < look

	static func _tracked_leader(d: Traffic.Driver) -> Traffic.Driver:
		var lead := instance_from_id(d.ovt_leader_id) as Traffic.Driver
		if lead == null or lead.generation != d.ovt_leader_generation or lead.parked or not _ordinary_horn_driver(lead):
			return null
		return lead

	static func _overtake_event(traffic: Traffic, d: Traffic.Driver, event: OvertakeEvent) -> void:
		if traffic.census_overtake.is_valid():
			traffic.census_overtake.call(d, event)

	## Count the pass once both bodies have cleared. Return only after settled travel
	## and leave the usual gap checks to the same reservation used on the way out.
	func _track_overtake(traffic: Traffic, d: Traffic.Driver, pace: float) -> void:
		var g := traffic.graph
		var lead := _tracked_leader(d)
		if lead == null or g.clock >= d.ovt_deadline or not overtake_driver(traffic, d) \
				or d.lane == d.ovt_home_lane or d.daze > 0.0 or d.back != Traffic.BACK_NONE \
				or (not d.ovt_completed and lead.v >= pace - 0.5):
			clear_overtake(d)
			return
		var home := lead.reg == g.e_lane0[d.edge] + d.ovt_home_lane and (lead.edge == d.edge \
				or (lead.in_conn and lead.edge == d.prev_edge and lead.lane == d.ovt_previous_home_lane))
		if not home:
			# Either car may get to the compatible connector first. While they are
			# on different edges, defer returning until the home lane is comparable.
			var ahead := d.next_edge >= 0 and ((not lead.in_conn and lead.edge == d.next_edge) \
					or (lead.in_conn and lead.edge == d.edge and lead.next_edge == d.next_edge)) \
					and overtake_landing(g, d, d.next_edge, d.next_lane) == (lead.next_lane if lead.in_conn else lead.lane)
			var behind := not lead.in_conn and lead.edge == d.prev_edge and lead.lane == d.ovt_previous_home_lane \
					and lead.next_edge == d.edge and lead.next_lane == d.ovt_home_lane
			if not ahead and not behind:
				clear_overtake(d)
			return
		var behind_gap := d.s - lead.ls - (d.length + lead.length) * 0.5
		if not d.ovt_completed and behind_gap >= Traffic.MIN_GAP:
			d.ovt_completed = true
			_overtake_event(traffic, d, OvertakeEvent.PASSED)
		if behind_gap >= maxf(6.0, 0.8 * lead.v) and g.clock >= d.ovt_return_ready_at \
				and d.yield_t <= 0.0 and d.squeeze <= 0.0:
			request(traffic, d, MoveReason.RETURN, d.ovt_home_lane, 0.0)

	## A rightward move can go around a bus at its stop or balance a rolling platoon.
	func _right_overtake(traffic: Traffic, d: Traffic.Driver, lead: Traffic.Driver, pace: float) -> bool:
		if d.ovt_service:
			return true
		for o: Traffic.Driver in traffic._lane_cars[d.reg]:
			var gap := o.ls - lead.s - (o.length + lead.length) * 0.5
			if o.ls > lead.s and gap < OVT_NEXT_SLOW and not o.in_conn and o.v >= STOPPED_V \
					and pace - o.v >= OVT_ADVANTAGE[d.temperament] and not _obeys_control(traffic, o):
				return true
		return false

	static func speed_factor(d: Traffic.Driver, road_class: int) -> float:
		# LaneGraph groups unclassified with residential, and service with living streets.
		return minf(d.speed_factor, 1.10 if road_class == 2 else 1.00)

	static func bypass_gap(d: Traffic.Driver, gap: float) -> float:
		if d.move_state < Move.COMMIT and absf(d.s + gap - d.move_obstacle_at) < 1.5:
			return maxf(0.0, gap - APPROACH_GAP + Traffic.MIN_GAP)
		return gap

	## Predict the ordinary IDM pull and braking from the same bumper-gap model as `_drive`.
	static func _pace(traffic: Traffic, d: Traffic.Driver) -> float:
		var g := traffic.graph
		var factor := d.speed_factor
		if d.manner_profile and d.temperament == Temperament.IMPATIENT and g.e_class[d.edge] >= 2:
			factor = speed_factor(d, g.e_class[d.edge])
		var pace := g.e_speed[d.edge] * factor
		if traffic.snow > 0.0 and traffic._town_car(d, Traffic.racing_mode(d)):
			pace *= 1.0 - Traffic.SNOW_SLOW * traffic.snow
		return d.v_cap if d.v_cap > 0.0 else pace

	static func _headway(traffic: Traffic, d: Traffic.Driver) -> float:
		if Traffic.racing_mode(d):
			return Traffic.RACE_HEADWAY
		var head := d.manner_headway if d.manner_profile else Traffic.HEADWAY
		return head * (1.0 + Traffic.SNOW_HEADWAY * traffic.snow) if traffic._town_car(d, false) else head

	static func _comfortable_gap(speed: float, lead_speed: float, head: float) -> float:
		return Traffic.MIN_GAP + maxf(0.0, speed * head + speed * (speed - lead_speed) \
				/ (2.0 * sqrt(Traffic.ACCEL * Traffic.DECEL)))

	static func _following_acceleration(traffic: Traffic, d: Traffic.Driver, speed: float, pace: float,
			gap: float, lead_speed: float) -> float:
		var ratio := minf(speed / maxf(pace, 0.1), 2.0)
		var a := Traffic.ACCEL * d.accel_factor * (1.0 - ratio * ratio * ratio * ratio)
		if gap < INF:
			var q := _comfortable_gap(speed, lead_speed, _headway(traffic, d)) / maxf(gap, 0.05)
			a -= Traffic.ACCEL * q * q
		return a

	## Look through a compatible lane link when the useful travel extends past
	## the edge. A lane drop, turning connector or standing queue ends the runway.
	static func _runway_clear(traffic: Traffic, d: Traffic.Driver, lane: int, needed: float) -> bool:
		if minf(traffic._red_gap(d), minf(d.tram_gap, d.cross_gap)) < needed:
			return false
		var g := traffic.graph
		var e := d.edge
		var runway := g.e_s1[e] - d.s
		if g.e_shut[e] - d.s < needed:
			return false
		if runway >= needed:
			return true
		var next := d.next_edge
		if not _straight_continuation(g, e, next):
			return false
		var landing := g.next_lane(e, lane, next)
		if landing == g.next_lane(e, d.lane, next) or not g.lane_available_for(next, landing, LaneGraph.VehicleClass.ORDINARY):
			return false
		# Omit the connector's length from the runway so the look is conservative.
		var end := g.e_s0[next] + needed - runway
		if end >= minf(g.e_s1[next], g.e_shut[next]):
			return false
		var stops := g.e_stops[next]
		for i in range(0, stops.size(), 3):
			if stops[i] > end:
				break
			if g.light(int(stops[i + 1]), int(stops[i + 2])) != LaneGraph.GREEN:
				return false
		for o: Traffic.Driver in traffic._lane_cars[g.e_lane0[next] + landing]:
			if o.ls - o.length * 0.5 < end and _stationary(o):
				return false
		return true

	## Check comfort and useful travel before paying for the full swept-body test.
	func _overtake_room(traffic: Traffic, d: Traffic.Driver, lane: int, horizon: float, span: Vector2,
			before := NO_SEAM, after := NO_SEAM) -> OvertakeStage:
		var g := traffic.graph
		var source := _tracked_leader(d)
		if source == null or not overtake_driver(traffic, d):
			return OvertakeStage.SERVES_EXIT
		var returning := d.move_reason == MoveReason.RETURN
		var source_s := source.s
		var source_lane := d.lane if not returning else lane
		var source_rail := g.e_lane0[d.edge] + source_lane
		var same_rail := source.reg == source_rail
		if not same_rail and after.x >= 0 and source.reg == g.e_lane0[after.x] + (after.z if returning else after.y):
			source_s = source.ls + g.e_len[d.edge]
			same_rail = true
		if not same_rail and before.x >= 0 and source.reg == g.e_lane0[before.x] + (before.z if returning else before.y):
			source_s = source.ls - g.e_len[before.x]
			same_rail = true
		var source_gap := source_s - d.s - (d.length + source.length) * 0.5
		var pace := _pace(traffic, d)
		var profile := d.temperament
		if returning:
			if (d.move_reservation < 0 and g.clock >= d.ovt_deadline) or g.clock < d.ovt_return_ready_at \
					or not same_rail or d.s - source_s - (d.length + source.length) * 0.5 < maxf(6.0, 0.8 * source.v):
				return OvertakeStage.SERVES_EXIT
		elif not same_rail or source_gap < 0.0 \
				or pace - source.v < OVT_ADVANTAGE[profile] \
				or (not _stopped_bus(source) if d.ovt_service else (source.v < STOPPED_V or _obeys_control(traffic, source))):
			return OvertakeStage.SERVES_EXIT
		var forward := span.y - d.s - _nose(d)
		var useful := OVT_FREE_SECONDS * pace
		if not returning and not d.ovt_service:
			# After a capped outward crossing, free-road pull brings the car up
			# to pace. Use that travel for the three-second look.
			var crossing_speed := minf(pace, maxf(d.v, source.v) + OVT_CROSS_SPEED_MARGIN)
			useful = _bounded_travel(d, crossing_speed, pace, OVT_FREE_SECONDS)
		if not _runway_clear(traffic, d, lane, forward + useful):
			return OvertakeStage.SERVES_EXIT
		if not returning and not d.ovt_service:
			var time_left := d.ovt_deadline - g.clock if d.ovt_deadline > 0.0 else OVT_DEADLINE
			if source.edge == d.edge and (d.next_edge != source.next_edge or not _straight_continuation(g, d.edge, d.next_edge)):
				time_left = minf(time_left, (g.e_s1[d.edge] - source.s) / source.v)
			# An open lane is useful for a pass only if there is time to gain
			# both vehicle lengths before the deadline or the streets diverge.
			var to_clear := source_gap + d.length + source.length + Traffic.MIN_GAP
			var gain := maxf(0.0, d.v - source.v) * horizon + (pace - source.v) * maxf(0.0, time_left - horizon)
			if gain < to_clear:
				return OvertakeStage.SERVES_EXIT
			# A moving lead can still be rolling up to a wreck or a stopped queue.
			# Leave that corridor to the obstacle policy before it traps a car mid-arc.
			for o: Traffic.Driver in traffic._lane_cars[d.reg]:
				if o.ls > source.ls and o.ls - d.s - (o.length + d.length) * 0.5 < forward + useful and _stationary(o):
					return OvertakeStage.SERVES_EXIT
		var front: Traffic.Driver
		var rear: Traffic.Driver
		var front_s := INF
		var rear_s := -INF
		for part in range(-1, 2):
			var slice := before if part < 0 else after if part > 0 else Vector3i(d.edge, source_lane, lane)
			if slice.x < 0:
				continue
			var base := -g.e_len[before.x] if part < 0 else g.e_len[d.edge] if part > 0 else 0.0
			for o: Traffic.Driver in traffic._lane_cars[g.e_lane0[slice.x] + slice.z]:
				if o == d:
					continue
				var station := base + o.ls
				if station >= d.s:
					var bumper := station - d.s - (o.length + d.length) * 0.5
					if bumper < forward + useful + Traffic.MIN_GAP and _stationary(o):
						return OvertakeStage.SERVES_EXIT
					if station < front_s:
						front = o
						front_s = station
				elif station > rear_s:
					rear = o
					rear_s = station
		var front_gap := INF
		var front_speed := pace
		if front != null:
			front_gap = front_s - d.s - (d.length + front.length) * 0.5
			# Red and stopped queues already bound the runway. A rolling leader
			# still has its measured speed for the incentive and comfort look.
			front_speed = 0.0 if _stationary(front) else front.v
			var headway: float = OVT_FRONT_TIME[profile]
			if not returning and not d.ovt_service and front_speed >= STOPPED_V and d.v - front_speed < 3.0:
				headway = OVT_ROLLING_FRONT_TIME[profile]
			var comfortable := Traffic.MIN_GAP + d.v * headway
			var closing := forward - front_speed * horizon
			var post_cross_closing := maxf(0.0, useful - front_speed * OVT_FREE_SECONDS)
			if front_gap < comfortable + maxf(0.0, closing + post_cross_closing) \
					or (returning and front_gap < OVT_NEXT_SLOW and pace - front_speed >= OVT_ADVANTAGE[profile]):
				return OvertakeStage.FREE_TRAVEL
		var cost := 0.0
		var rear_gap := d.s - rear_s - (d.length + rear.length) * 0.5 if rear != null else INF
		if rear_gap < Traffic.MIN_GAP:
			return OvertakeStage.FREE_TRAVEL
		if rear != null and not rear.parked:
			var rear_speed := rear.v
			var ego_speed := minf(d.v, source.v) if not returning else d.v
			var projected_gap := rear_gap - maxf(0.0, rear_speed - ego_speed) * horizon
			var comfortable := maxf(Traffic.MIN_GAP + rear_speed * float(OVT_REAR_TIME[profile]),
					_comfortable_gap(rear_speed, ego_speed, _headway(traffic, rear)))
			if projected_gap < comfortable:
				return OvertakeStage.FREE_TRAVEL
			var rear_pace := _pace(traffic, rear)
			var rear_after := _following_acceleration(traffic, rear, rear_speed, rear_pace, projected_gap, ego_speed)
			if rear_after < OVT_BRAKING[profile]:
				return OvertakeStage.FREE_TRAVEL
			var before_gap := front_s - rear_s - (rear.length + front.length) * 0.5 if front != null else INF
			var rear_before := _following_acceleration(traffic, rear, rear_speed, rear_pace, before_gap, front_speed)
			cost = maxf(0.0, rear_before - rear_after)
		if returning:
			return OvertakeStage.GAP_INCENTIVE
		var following_gap := bypass_gap(d, source_gap) if d.ovt_service else source_gap
		var current := _following_acceleration(traffic, d, d.v, pace, following_gap, source.v)
		var target := _following_acceleration(traffic, d, d.v, pace, front_gap, front_speed)
		return OvertakeStage.GAP_INCENTIVE if target - current - d.politeness * cost >= OVT_INCENTIVE[profile] \
				else OvertakeStage.FREE_TRAVEL

	static func _ends_at_works(g: LaneGraph, d: Traffic.Driver, lane: int) -> bool:
		return g.lane_end(d.edge, lane, d.s - d.length * 0.5) < INF

	## A part-lane ending uses the same swept gap and reservation as a baked lane reduction, and the
	## same steering arc as a way round a parked car: a car that stood still for a gap can still get out.
	## The first in the queue goes first: one behind it that took the gap would stand across both lanes,
	## held up by the first one, whose own way out it had reserved.
	func offer_works_merge(traffic: Traffic, d: Traffic.Driver, end: float) -> void:
		if end - d.s > maxf(45.0, d.v * 5.0 + 15.0) or d.move_state != Move.FOLLOW:
			return
		var g := traffic.graph
		for o: Traffic.Driver in traffic._lane_cars[g.e_lane0[d.edge] + d.lane]:
			if o != d and not o.parked and o.s > d.s and o.s < end and o.edge == d.edge and o.move_state < Move.CROSS:
				return
		var lane := g.open_lane(d.edge, d.lane, d.s - d.length * 0.5, g.e_s1[d.edge], vehicle_class(d))
		if lane >= 0 and absi(lane - d.lane) == 1:
			request(traffic, d, MoveReason.MERGE, lane, 0.0, end - d.s - d.length * 0.5)

	## Past the obstruction, fill the reopened kerb lane through the ordinary gap check.
	func offer_works_return(traffic: Traffic, d: Traffic.Driver) -> void:
		var g := traffic.graph
		var e := d.edge
		var kerb := g.e_lanes[e] - 1
		var rear := d.s - d.length * 0.5
		if d.lane == kerb - 1 and d.move_state == Move.FOLLOW and d.route.is_empty() and _ordinary_horn_driver(d) \
				and g.lane_closed(e, kerb, rear - 46.0, rear - 2.0) and not g.lane_closed(e, kerb, rear - 2.0, d.s + 8.0):
			request(traffic, d, MoveReason.WORKS_RETURN, kerb, 0.0)

	## How near its nose may come to the works: room for the arc, and less once it steers.
	static func works_gap(d: Traffic.Driver) -> float:
		return MIN_BYPASS_GAP if d.move_state >= Move.CROSS and d.move_state <= Move.SETTLE else APPROACH_GAP

	## S5m supplies the verified outgoing landing. Use the aligned adjacent lane
	## which feeds that same landing and leave the selected road to the connector.
	func offer_merge(traffic: Traffic, d: Traffic.Driver) -> void:
		var g := traffic.graph
		var e := d.edge
		var next := d.next_edge
		if next < 0 or d.in_conn or d.move_state != Move.FOLLOW or g.clock < d.move_retry \
				or g.e_s1[e] - d.s > maxf(60.0, d.v * 5.0 + 15.0) or not uses_lane_reservation(traffic, d):
			return
		if not g.road_rules_ready(e):
			if _wanted_edge < 0 and _eligible(traffic, d):
				_wanted_edge = e
			return
		var landing := g.merge_target(e, d.lane, next)
		if landing < 0:
			d.move_merge_possible = false
			return
		if not _eligible(traffic, d):
			return
		var target := g.point_at(next, 0.0, g.lane_offset(next, landing))
		var best := -1
		var error := 0.4 * minf(g.e_lw[e], g.e_lw[next])
		for lane in range(maxi(0, d.lane - 1), mini(g.e_lanes[e] - 1, d.lane + 1) + 1):
			if lane == d.lane or not g.lane_allows(e, lane, next) or g.next_lane(e, lane, next) != landing:
				continue
			var distance := g.point_at(e, g.e_len[e], g.lane_offset(e, lane)).distance_to(target)
			if distance <= error:
				error = distance
				best = lane
		if best >= 0:
			request(traffic, d, MoveReason.MERGE, best, 0.0)

	func _remove_request(d: Traffic.Driver) -> void:
		var i := d.move_request
		if i < 0:
			return
		request_count -= 1
		var last := requests[request_count]
		requests[i] = last
		last.move_request = i
		requests[request_count] = null
		d.move_request = -1
		d.move_state = Move.FOLLOW

	## A relocation and release remove claims synchronously, before the slot can be reused.
	func detach(d: Traffic.Driver) -> void:
		_remove_request(d)
		_drop(d)
		drop_near(d.near_occupant)
		d.near_occupant = -1
		d.move_retry = 0.0
		d.move_requested_at = -INF
		d.move_wait_since = -1.0
		d.move_obstacle_at = INF
		if d.ovt_leader_id != 0:
			clear_overtake(d)
		d.slow_leader_generation = -1

	func _drop(d: Traffic.Driver) -> void:
		var i := d.move_reservation
		if i < 0:
			return
		owner_count -= 1
		var last := owners[owner_count]
		owners[i] = last
		last.move_reservation = i
		owners[owner_count] = null
		d.move_reservation = -1
		d.move_generation = -1
		d.move_state = Move.FOLLOW
		d.move_source_held = false
		d.move_before = NO_SEAM
		d.move_after = NO_SEAM
		d.indicator = Traffic.Indicator.OFF

	## Shoves retain their existing physical recovery. Pre-commit invalidation
	## releases the intention immediately, including the indicator.
	func interrupt(traffic: Traffic, d: Traffic.Driver, displaced := false) -> void:
		_remove_request(d)
		if d.move_state == Move.SIGNAL_AND_CHECK or d.move_state == Move.COMMIT:
			_cancel(traffic, d)
		elif displaced and d.move_state >= Move.CROSS:
			d.move_state = Move.DISPLACED
			d.off_target = traffic.graph.lane_offset(d.edge, d.lane)
			d.indicator = Traffic.Indicator.OFF
		if d.ovt_leader_id != 0:
			clear_overtake(d)
		d.slow_leader_generation = -1

	func _cancel(traffic: Traffic, d: Traffic.Driver) -> void:
		if d.move_reservation >= 0 and d.move_reason == MoveReason.OVERTAKE:
			clear_overtake(d)
		_drop(d)
		# A failed discretionary gap must leave the approach to a wreck, stop
		# or lane ending free to request its own move immediately.
		if d.move_reason <= MoveReason.RETURN:
			var retry := lerpf(1.0, 2.2, d.decision_phase)
			if d.temperament == Temperament.NORMAL or d.temperament == Temperament.IMPATIENT:
				retry = lerpf(0.65, 1.1, d.decision_phase)
			d.ovt_check_at = traffic.graph.clock + retry
		elif d.move_reason != MoveReason.BALANCE:
			d.move_retry = traffic.graph.clock + lerpf(1.0, 2.2, d.decision_phase)

	## Call before the drive loop. Resolve a common snapshot in priority, waiting
	## time and generation order, independent of driver array order.
	func step(traffic: Traffic) -> void:
		if (_wanted_edge >= 0 or (traffic.town_manners and traffic._race_traffic_owner == null)) and traffic.player_on_road:
			_warm(traffic.graph, Vector2(traffic.player_pos.x, traffic.player_pos.z))
		elif _wanted_edge >= 0:
			traffic.graph.warm_road_rules(_wanted_edge)
			_wanted_edge = -1
		for i in range(owner_count - 1, -1, -1):
			_refresh(traffic, owners[i])
		while request_count > 0:
			var first := requests[0]
			for i in range(1, request_count):
				var d := requests[i]
				if d.move_reason > first.move_reason or (d.move_reason == first.move_reason \
						and (d.move_wait_since < first.move_wait_since \
						or (d.move_wait_since == first.move_wait_since and d.generation < first.generation))):
					first = d
			_remove_request(first)
			var works := first.move_reason == MoveReason.WORKS_RETURN \
					or (first.move_reason == MoveReason.MERGE and _ends_at_works(traffic.graph, first, first.lane))
			if (works or uses_lane_reservation(traffic, first)) and _eligible(traffic, first, works):
				# Cold tables get one warmup frame. Rejected intentions get a staggered retry.
				if traffic.graph.road_rules_ready(first.edge):
					_cancel(traffic, first)
					_admit(traffic, first)
				elif _wanted_edge < 0:
					_wanted_edge = first.edge
			if first.move_reason == MoveReason.OVERTAKE and first.move_reservation < 0:
				clear_overtake(first)

	func _warm(graph: LaneGraph, at: Vector2) -> void:
		var cell := LaneGraph.cell_key(at)
		if cell == _warm_cell and _warm_head == _warm_end and _wanted_edge < 0:
			return
		var started := Time.get_ticks_usec()
		if cell != _warm_cell:
			_warm_cell = cell
			_warm_epoch += 1
			_warm_end = 0
			_warm_head = 0
			_queue_cell(graph, cell)
			for x in range(-1, 2):
				for z in range(-1, 2):
					if x != 0 or z != 0:
						_queue_cell(graph, cell + x * 1024 + z)
		var edge := _wanted_edge
		_wanted_edge = -1
		while (edge < 0 or graph.road_rules_ready(edge)) and _warm_head < _warm_end:
			edge = _warm_queue[_warm_head]
			_warm_head += 1
		if edge >= 0:
			graph.warm_road_rules(edge)
		warm_peak_usec = maxi(warm_peak_usec, Time.get_ticks_usec() - started)

	func _queue_cell(graph: LaneGraph, cell: int) -> void:
		if not graph.grid.has(cell):
			return
		var edges: PackedInt32Array = graph.grid[cell]
		for edge in edges:
			if graph.e_lanes[edge] > 1 and _warm_seen[edge] != _warm_epoch and not graph.road_rules_ready(edge):
				_warm_seen[edge] = _warm_epoch
				_warm_queue[_warm_end] = edge
				_warm_end += 1

	func _admit(traffic: Traffic, d: Traffic.Driver) -> void:
		if owner_count == owners.size():
			return
		var graph := traffic.graph
		var e := d.edge
		var passing := d.move_reason == MoveReason.OVERTAKE
		var returning := d.move_reason == MoveReason.RETURN
		var balancing := d.move_reason == MoveReason.BALANCE
		var audit := (passing and not d.ovt_service or balancing) and traffic.census_overtake_sweep.is_valid()
		var source := _tracked_leader(d) if passing else null
		if passing and source == null:
			return
		var target := d.move_request_lane
		var start := d.lane - 1 if target < 0 else d.lane + signi(target - d.lane)
		var end := d.lane + 1 if target < 0 else start
		var best := -1
		var best_room := maxf(0.0, d.move_request_room)
		var best_span := Vector2.ZERO
		var best_duration := 0.0
		var best_before := NO_SEAM
		var best_after := NO_SEAM
		var can_steer := false
		var lead: float = SIGNAL_LEAD[d.temperament]
		var distance := lerpf(8.0, 12.0, d.decision_phase) if _is_bypass(d) else 0.0
		# Hold a moving pass to traffic pace until its tail clears the source lane.
		# The reservation can therefore use that enforced bound instead of free pull.
		var speed_limit := INF
		if passing and not d.ovt_service:
			speed_limit = maxf(BYPASS_SPEED, maxf(d.v, source.v) + OVT_CROSS_SPEED_MARGIN)
		elif balancing:
			speed_limit = d.v + OVT_CROSS_SPEED_MARGIN
		var stage := OvertakeStage.SPEED_ADVANTAGE
		var adjacent := false
		# An already stopped driver needs enough road to steer forward and clear
		# the blocker. Leave a close, infeasible start for reverse recovery in S5d.
		if distance > 0.0:
			var runway := minf(d.move_obstacle_at - d.s, APPROACH_GAP)
			distance = minf(distance, (runway - MIN_BYPASS_GAP) / CLOSE_ARC)
			if distance < 8.0:
				d.move_obstacle_at = INF
				return
		for lane in range(maxi(0, start), mini(graph.e_lanes[e] - 1, end) + 1):
			if lane == d.lane:
				continue
			if passing and lane > d.lane and not _right_overtake(traffic, d, source, _pace(traffic, d)):
				continue
			adjacent = true
			var target_off := graph.lane_offset(e, lane)
			var duration := _duration(d, absf(d.off - target_off))
			var forecast := maxf(duration, distance / BYPASS_SPEED)
			var horizon := lead + forecast
			var span := _span(graph, d, lead, forecast, distance, speed_limit)
			var before := NO_SEAM
			var after := NO_SEAM
			if (passing and not d.ovt_service) or returning or balancing:
				if span.x <= graph.e_s0[e] + JUNCTION_BUFFER:
					before = _preceding_seam(graph, d, lane)
				if span.y >= graph.e_s1[e] - JUNCTION_BUFFER:
					after = graph.lateral_seam(e, d.lane, lane, d.next_edge)
			if not _corridor_legal(graph, d, d.lane, lane, span, before, after):
				if passing and audit and traffic.census_overtake_road.is_valid():
					traffic.census_overtake_road.call(_road_rejections(graph, d, lane, span, before, after))
				if audit:
					_audit_protection(traffic, d, lane, span, before, after)
				continue
			stage = maxi(stage, OvertakeStage.PERMITTED_LANE) as OvertakeStage
			# Out of a lane that ends at works a car may turn from the lane that is left.
			if d.next_edge >= 0 and not graph.lane_allows(e, lane, d.next_edge) \
					and not (d.move_reason == MoveReason.MERGE and _ends_at_works(graph, d, d.lane)):
				if passing and audit and traffic.census_overtake_road.is_valid():
					traffic.census_overtake_road.call(PackedStringArray(["turn_only_lane"]))
				continue
			stage = maxi(stage, OvertakeStage.SERVES_EXIT) as OvertakeStage
			var red_margin := span.y - d.s - (traffic._red_gap(d) + d.length * 0.5)
			if red_margin >= 0.0:
				if audit:
					traffic.census_overtake_sweep.call(d, null, "red_signal", lane, {"margin_missed_m": red_margin})
				continue
			can_steer = true
			if passing or returning:
				var room_stage := _overtake_room(traffic, d, lane, horizon, span, before, after)
				stage = maxi(stage, room_stage) as OvertakeStage
				if room_stage < OvertakeStage.GAP_INCENTIVE:
					continue
			elif balancing and not _balance_room(traffic, d, lane, horizon, span.y - _nose(d) - d.s, before, after):
				continue
			var claim_audit: Variant = {} if audit else null
			var blocker := _corridor_blocker(graph, d, d.lane, lane, span, before, after, claim_audit)
			if blocker != null:
				if audit:
					traffic.census_overtake_sweep.call(d, blocker, "reservation", lane, claim_audit)
				continue
			var pending_signal := lead if passing and not d.ovt_service or balancing else 0.0
			var room := _target_room(traffic, d, lane, horizon, span.y - _nose(d), audit, before, after, pending_signal)
			if room <= best_room or not non_lane_clear(traffic, d, target_off, lead, forecast, horizon, true,
					span.y - _nose(d), true, lane if audit else -1, after, speed_limit, passing or returning or balancing):
				continue
			best = lane
			best_room = room
			best_span = span
			best_duration = duration
			best_before = before
			best_after = after
			if passing:
				stage = OvertakeStage.SAFETY
				break  # left wins as soon as it has a safe, useful gap
		if passing and not d.ovt_service and traffic.census_overtake_admission.is_valid():
			traffic.census_overtake_admission.call(stage)
		if passing and audit and not adjacent and traffic.census_overtake_road.is_valid():
			traffic.census_overtake_road.call(PackedStringArray(["no_adjacent_lane"]))
		if best < 0:
			if not can_steer:
				d.move_obstacle_at = INF
			if passing and stage < OvertakeStage.FREE_TRAVEL:
				# Recheck geometric windows more often than rejected body sweeps.
				d.ovt_check_at = graph.clock + lerpf(0.45, 0.75, d.decision_phase)
			return
		d.move_from_lane = d.lane
		d.move_to_lane = best
		d.move_from_off = graph.lane_offset(e, d.lane)
		d.move_to_off = graph.lane_offset(e, best)
		d.move_curve_from = d.off
		d.move_edge = e
		d.move_next_edge = d.next_edge
		d.move_generation = d.generation
		d.move_span = best_span
		d.move_before = best_before
		d.move_after = best_after
		d.move_before_length = graph.e_len[best_before.x] if best_before.x >= 0 else 0.0
		d.move_edge_length = graph.e_len[e]
		d.move_side = Vector2(d.off, d.off)
		d.move_duration = best_duration
		d.move_speed_limit = speed_limit
		d.move_distance = distance
		d.move_progress = 0.0
		d.move_signalled_at = graph.clock
		d.move_started_at = graph.clock + lead
		d.move_source_held = true
		d.move_state = Move.SIGNAL_AND_CHECK
		d.move_reservation = owner_count
		owners[owner_count] = d
		owner_count += 1
		d.indicator = Traffic.Indicator.LEFT if best < d.lane else Traffic.Indicator.RIGHT
		if passing:
			d.ovt_deadline = graph.clock + OVT_DEADLINE
			_overtake_event(traffic, d, OvertakeEvent.ACCEPTED)
		elif returning:
			if not d.ovt_return_offered:
				d.ovt_return_offered = true
				_overtake_event(traffic, d, OvertakeEvent.RETURN_OPPORTUNITY)
		elif d.ovt_leader_id != 0:
			clear_overtake(d)
		if traffic.census_reservation.is_valid():
			traffic.census_reservation.call(d)

	## Widen the duration if the quintic peak would exceed the lateral speed cap.
	static func _duration(d: Traffic.Driver, width: float) -> float:
		var bounds := Vector2(2.2, 2.7)
		var cap := 2.6
		if d.kind == Traffic.Kind.BUS:
			bounds = Vector2(3.0, 3.8)
			cap = 1.7
		elif d.kind == Traffic.Kind.VAN:
			bounds = Vector2(2.6, 3.2)
			cap = 2.3
		elif d.temperament == Temperament.NERVOUS:
			bounds = Vector2(2.6, 3.1)
		elif d.temperament == Temperament.IMPATIENT:
			cap = 3.0
			if d.kind == Traffic.Kind.TAXI:
				bounds = Vector2(1.9, 2.3)
		return maxf(lerpf(bounds.x, bounds.y, d.decision_phase), width * PEAK_SLOPE / cap)

	static func _nose(d: Traffic.Driver) -> float:
		return Vector2(d.length, d.size.x).length() * 0.5 + BODY

	static func _span(graph: LaneGraph, d: Traffic.Driver, lead: float, duration: float, distance: float, speed_limit := INF) -> Vector2:
		var nose := _nose(d)
		# Keep one bounded drive step beyond the theoretical finish. A pass or
		# return can otherwise exhaust the span and brake on its last lateral step.
		var settle := 0.10 if d.move_reason <= MoveReason.BALANCE else 0.0
		var forward := maxf(_civilian_travel(graph, d, lead + duration + settle), _civilian_travel(graph, d, lead) + 8.1)
		forward = minf(forward, (lead + duration + settle) * speed_limit)
		if distance > 0.0:
			var approach := minf(_civilian_travel(graph, d, lead), maxf(d.move_obstacle_at - APPROACH_GAP - d.s, 0.0))
			forward = approach + maxf(distance, BYPASS_SPEED * duration)
		return Vector2(d.s - nose, d.s + nose + forward)

	static func quintic(u: float) -> float:
		return u * u * u * (10.0 + u * (-15.0 + 6.0 * u))

	func _refresh(traffic: Traffic, d: Traffic.Driver) -> void:
		var graph := traffic.graph
		if not d.active or d.generation != d.move_generation or d.parked or d.in_conn or d.edge != d.move_edge:
			stale_records += 1
			_drop(d)
			if d.ovt_leader_id != 0:
				clear_overtake(d)
			return
		if d.move_state == Move.DISPLACED:
			return
		var works := d.move_reason == MoveReason.WORKS_RETURN \
				or (d.move_reason == MoveReason.MERGE and _ends_at_works(graph, d, d.move_from_lane))
		if not (works or uses_lane_reservation(traffic, d)) or d.daze > 0.0 or d.back != Traffic.BACK_NONE:
			interrupt(traffic, d, true)
			return
		if d.move_state != Move.SIGNAL_AND_CHECK:
			return
		var lead := maxf(0.0, d.move_started_at - graph.clock)
		var duration := maxf(d.move_duration, d.move_distance / BYPASS_SPEED)
		var horizon := lead + duration
		var span := _span(graph, d, lead, duration, d.move_distance, d.move_speed_limit)
		var pending_signal := lead if (d.move_reason == MoveReason.OVERTAKE and not d.ovt_service) \
				or d.move_reason == MoveReason.BALANCE else 0.0
		var discretionary := d.move_reason <= MoveReason.BALANCE
		var audit := discretionary and traffic.census_overtake_sweep.is_valid()
		var legal := _corridor_legal(graph, d, d.move_from_lane, d.move_to_lane, span, d.move_before, d.move_after)
		var red_margin := span.y - d.s - (traffic._red_gap(d) + d.length * 0.5)
		if d.next_edge != d.move_next_edge or not legal or red_margin >= 0.0:
			if audit and d.next_edge == d.move_next_edge:
				if not legal:
					_audit_protection(traffic, d, d.move_to_lane, span, d.move_before, d.move_after)
				else:
					traffic.census_overtake_sweep.call(d, null, "red_signal", d.move_to_lane, {"margin_missed_m": red_margin})
			d.move_obstacle_at = INF
			_cancel(traffic, d)
			return
		if d.stun > 0.0 or d.held or d.halting or d.arrived:
			_cancel(traffic, d)
			return
		var claim_audit: Variant = {} if audit else null
		var blocker := _corridor_blocker(graph, d, d.move_from_lane, d.move_to_lane, span, d.move_before, d.move_after, claim_audit)
		if blocker != null:
			if audit:
				traffic.census_overtake_sweep.call(d, blocker, "reservation", d.move_to_lane, claim_audit)
			_cancel(traffic, d)
			return
		if (d.move_reason <= MoveReason.RETURN and _overtake_room(traffic, d, d.move_to_lane, horizon, span,
					d.move_before, d.move_after) < OvertakeStage.GAP_INCENTIVE) \
				or (d.move_reason == MoveReason.BALANCE and not _balance_room(traffic, d, d.move_to_lane,
					horizon, span.y - _nose(d) - d.s, d.move_before, d.move_after)) \
				or _target_room(traffic, d, d.move_to_lane, horizon, span.y - _nose(d), audit,
					d.move_before, d.move_after, pending_signal) <= 0.0 \
				or not non_lane_clear(traffic, d, d.move_to_off, lead, duration, horizon, true, span.y - _nose(d),
					true, d.move_to_lane if audit else -1, d.move_after, d.move_speed_limit, discretionary) \
				or (traffic.recovery_on(d) and not traffic.recovery_people_clear(d, d.move_to_off)):
			_cancel(traffic, d)
		else:
			d.move_span = span
			if lead == 0.0:
				d.move_state = Move.COMMIT
				if d.move_reason == MoveReason.OVERTAKE and not d.ovt_service and traffic.census_overtake_admission.is_valid():
					traffic.census_overtake_admission.call(OvertakeStage.ACCEPTED)

	## Check the complete body span against the box margins and the graph's lane rules.
	static func _legal(graph: LaneGraph, d: Traffic.Driver, from: int, to: int, span: Vector2) -> bool:
		if graph.lane_closed(d.edge, to, span.x, graph.e_s1[d.edge]):
			return false
		if town_approach(d):
			return graph.lateral_move_allowed(d.edge, from, to, span.x, span.y, vehicle_class(d), false, false, d.v)
		if in_junction(graph, d.edge, span):
			return false
		if d.move_reason == MoveReason.MERGE and _ends_at_works(graph, d, from):
			return graph.lateral_move_allowed(d.edge, from, to, span.x, span.y, vehicle_class(d), false, false, -1.0, true)
		var ahead := graph.next_restriction(d.edge, from, span.x)
		if ahead.x <= span.y - span.x and ahead.y == LaneGraph.Restriction.JUNCTION_APPROACH:
			return false
		return graph.lateral_move_allowed(d.edge, from, to, span.x, span.y, vehicle_class(d))

	static func in_junction(graph: LaneGraph, e: int, span: Vector2) -> bool:
		return e < 0 or span.x <= graph.e_s0[e] + JUNCTION_BUFFER or span.y >= graph.e_s1[e] - JUNCTION_BUFFER

	static func town_approach(d: Traffic.Driver) -> bool:
		return d.move_reason <= MoveReason.BALANCE and not d.ovt_service

	static func _preceding_seam(g: LaneGraph, d: Traffic.Driver, lane: int) -> Vector3i:
		var e := d.prev_edge
		if e < 0 or g.e_b[e] != g.e_a[d.edge]:
			return NO_SEAM
		for from in g.e_lanes[e]:
			var to := from + lane - d.lane
			if to < 0 or to >= g.e_lanes[e]:
				continue
			if g.lateral_seam(e, from, to, d.edge) == Vector3i(d.edge, d.lane, lane):
				return Vector3i(e, from, to)
		return NO_SEAM

	## A swept interval uses the current edge's raw station. Clip each piece to
	## its own edge and keep the buffer at the outer ends of the corridor.
	static func _corridor_legal(g: LaneGraph, d: Traffic.Driver, from: int, to: int, span: Vector2,
			before: Vector3i, after: Vector3i) -> bool:
		if before == NO_SEAM and after == NO_SEAM:
			return _legal(g, d, from, to, span)
		var e := d.edge
		var length := g.e_len[e]
		var speed := d.v if town_approach(d) else -1.0
		var pad := 0.0 if speed >= 0.0 else JUNCTION_BUFFER
		if before == NO_SEAM and span.x <= g.e_s0[e] + pad:
			return false
		if after == NO_SEAM and span.y >= g.e_s1[e] - pad:
			return false
		if not g.lateral_move_allowed(e, from, to, maxf(0.0, span.x), minf(length, span.y),
				vehicle_class(d), before != NO_SEAM, after != NO_SEAM, speed):
			return false
		if span.x < 0.0:
			var tail := g.e_len[before.x] + span.x
			if tail <= g.e_s0[before.x] + pad or not g.lateral_move_allowed(before.x,
					before.y, before.z, tail, g.e_len[before.x], vehicle_class(d), false, true, speed):
				return false
		if span.y > length:
			var nose := span.y - length
			if nose >= g.e_s1[after.x] - pad or not g.lateral_move_allowed(after.x,
					after.y, after.z, 0.0, nose, vehicle_class(d), true, false, speed):
				return false
		return true

	## Carry the existing reservation and quintic progress onto its mapped rails.
	func cross_seam(g: LaneGraph, d: Traffic.Driver) -> int:
		seam_crossings += 1
		var landing := d.move_after
		var lane := landing.y if d.lane == d.move_from_lane else landing.z
		var from_off := g.lane_offset(landing.x, landing.y)
		var to_off := g.lane_offset(landing.x, landing.z)
		d.off = remap(d.off, d.move_from_off, d.move_to_off, from_off, to_off)
		d.off_target = from_off if d.move_state == Move.RECOVER else to_off if d.move_state >= Move.CROSS else d.off
		d.move_curve_from = remap(d.move_curve_from, d.move_from_off, d.move_to_off, from_off, to_off)
		d.move_from_off = from_off
		d.move_to_off = to_off
		if d.ovt_home_lane >= 0:
			d.ovt_previous_home_lane = d.ovt_home_lane
			d.ovt_home_lane = landing.y if d.ovt_home_lane == d.move_from_lane else landing.z
		d.move_before = Vector3i(d.edge, d.move_from_lane, d.move_to_lane)
		d.move_before_length = g.e_len[d.edge]
		d.move_edge_length = g.e_len[landing.x]
		d.move_after = NO_SEAM
		d.move_span -= Vector2.ONE * g.e_len[d.edge]
		d.move_from_lane = landing.y
		d.move_to_lane = landing.z
		d.move_edge = landing.x
		return lane

	## The diagnostic lists every relevant restriction, including paint hidden by
	## an earlier edge-end rejection in the production check.
	static func _road_rejections(g: LaneGraph, d: Traffic.Driver, lane: int, span: Vector2,
			before: Vector3i, after: Vector3i) -> PackedStringArray:
		var e := d.edge
		var reasons := PackedStringArray(["rejected_candidates"])
		if not g.lane_available_for(e, lane, LaneGraph.VehicleClass.ORDINARY):
			var bus_lane := e < g.bus_mask.size() and (g.bus_mask[e] & (1 << lane)) != 0
			reasons.append("bus_lane" if bus_lane else "lane_access")
		if d.next_edge >= 0 and not g.lane_allows(e, lane, d.next_edge):
			reasons.append("turn_only_lane")
		g.warm_road_rules(e)
		var approach := g.town_approach_end(e, maxi(d.lane, lane), d.v)
		if (before == NO_SEAM and span.x <= g.e_s0[e]) or (after == NO_SEAM and span.y >= approach):
			reasons.append("protected_junction_approach")
		var earliest := g.e_s0[e] if before == NO_SEAM else g.e_s0[before.x] - g.e_len[before.x]
		var latest := approach if after == NO_SEAM else g.e_len[e] + g.town_approach_end(after.x, maxi(after.y, after.z), d.v)
		if span.y - span.x >= latest - earliest:
			reasons.append("edge_too_short")
		if span.x <= g.e_s0[e] or span.y >= g.e_s1[e]:
			reasons.append("span_past_trim")
		if span.x < 0.0 or span.y > g.e_len[e]:
			reasons.append("span_past_edge")
		if span.x <= g.e_s0[e] + JUNCTION_BUFFER or span.y >= g.e_s1[e] - JUNCTION_BUFFER:
			if (span.x <= g.e_s0[e] + JUNCTION_BUFFER and g._road_junction(g.e_a[e])) \
					or (span.y >= g.e_s1[e] - JUNCTION_BUFFER and g._road_junction(g.e_b[e])):
				reasons.append("real_junction_buffer")
			if (span.x <= g.e_s0[e] + JUNCTION_BUFFER and g.road_degree(g.e_a[e]) == 2) \
					or (span.y >= g.e_s1[e] - JUNCTION_BUFFER and g.road_degree(g.e_b[e]) == 2):
				reasons.append("degree_2_buffer")
		if span.x < g.e_open[e] or span.y > g.e_shut[e]:
			reasons.append("road_closure")
		if span.y >= g.e_s1[e] - JUNCTION_BUFFER and d.next_edge >= 0 \
				and (g.merge_target(e, lane, d.next_edge) >= 0 \
				or g.next_lane(e, d.lane, d.next_edge) == g.next_lane(e, lane, d.next_edge)):
			reasons.append("merge_or_lane_end")
		var boundary := maxi(d.lane, lane)
		if g._move_first.is_empty():
			return reasons
		for i in range(g._move_first[e], g._move_first[e] + g._move_count[e]):
			if g.move_exclusions[2 * i] > span.y:
				break
			if g.move_exclusions[2 * i + 1] < span.x or (g._move_boundary[i] != 0 and g._move_boundary[i] != boundary):
				continue
			var kind := String(LaneGraph.Restriction.find_key(g._move_type[i])).to_lower()
			if g._move_type[i] != LaneGraph.Restriction.JUNCTION_APPROACH and kind not in reasons:
				reasons.append(kind)
		return reasons

	## The signal has run while stationary. Require an open rail and a short
	## forward corridor before that same body can begin moving.
	func parked_release_clear(traffic: Traffic, d: Traffic.Driver) -> bool:
		var g := traffic.graph
		var front := d.s + 4.0
		var span := Vector2(d.s - _nose(d), front + _nose(d))
		if span.y >= minf(g.e_shut[d.edge], g.e_s1[d.edge]) or not claims_clear(d.edge, d.lane, d.lane, span, d) \
				or _target_room(traffic, d, d.lane, 1.3, front) <= Traffic.MIN_GAP:
			return false
		var off := g.lane_offset(d.edge, d.lane)
		var axis := Vector2(-sin(traffic.player_yaw), -cos(traffic.player_yaw))
		var half := Vector2(Traffic.PLAYER_LONG, Traffic.PLAYER_WIDE) * 0.5
		var at := traffic.player_pos
		var reach := 13.0 + traffic.player_vel.length() * 1.3
		var parked_off := traffic._lat_at(d.edge, d.s, Vector2(d.pos.x, d.pos.z))
		if at.distance_squared_to(d.pos) < reach * reach \
				and _sweep_ribbon(g, d, d.edge, Vector2(d.s, front), Vector2(parked_off, off),
					at, at + traffic.player_vel * 1.3, axis, half):
			return false
		return not has_near_occupants() or non_lane_clear(traffic, d, off, 0.0, 1.3, 1.3, false)

	static func _audit_protection(traffic: Traffic, d: Traffic.Driver, lane: int, span: Vector2,
			before: Vector3i, after: Vector3i) -> void:
		var g := traffic.graph
		var adaptive := town_approach(d)
		if not g.lane_available_for(d.edge, lane, vehicle_class(d)):
			var bus_lane := d.edge < g.bus_mask.size() and (g.bus_mask[d.edge] & (1 << lane)) != 0
			var term := "bus_lane" if bus_lane else "lane_access"
			traffic.census_overtake_sweep.call(d, null, term, lane, {"margin_missed_m": null})
		for slice in [before, Vector3i(d.edge, d.lane, lane), after]:
			var e: int = slice.x
			if e < 0:
				continue
			var local := span
			var open_start := e == after.x or (e == d.edge and before.x >= 0)
			var open_end := e == before.x or (e == d.edge and after.x >= 0)
			if e == before.x:
				local += Vector2.ONE * g.e_len[e]
			elif e == after.x:
				local -= Vector2.ONE * g.e_len[d.edge]
			if (open_end and local.x > g.e_len[e]) or (open_start and local.y < 0.0):
				continue
			var from := maxf(0.0, local.x)
			var to := minf(g.e_len[e], local.y)
			g.warm_road_rules(e)
			var box_start := g.e_s0[e] if adaptive else g.e_s0[e] + JUNCTION_BUFFER
			var box_end := g.town_approach_end(e, maxi(slice.y, slice.z), d.v) if adaptive else g.e_s1[e] - JUNCTION_BUFFER
			var missed := maxf(box_start - local.x if not open_start else -INF,
					local.y - box_end if not open_end else -INF)
			if missed >= 0.0:
				traffic.census_overtake_sweep.call(d, null, "junction_buffer", lane,
						{"actor_edge": e, "margin_missed_m": missed})
			missed = maxf(g.e_open[e] - from, to - g.e_shut[e])
			if missed > 0.0:
				traffic.census_overtake_sweep.call(d, null, "road_closure", lane,
						{"actor_edge": e, "margin_missed_m": missed})
			if g._move_first.is_empty():
				continue
			for i in range(g._move_first[e], g._move_first[e] + g._move_count[e]):
				var lo := g.move_exclusions[2 * i]
				var hi := g.move_exclusions[2 * i + 1]
				if lo > to:
					break
				if hi < from or (g._move_boundary[i] != 0 and g._move_boundary[i] != maxi(slice.y, slice.z)):
					continue
				if g._move_type[i] == LaneGraph.Restriction.JUNCTION_APPROACH and (adaptive or (open_start and hi <= g.e_s0[e])
						or (open_end and lo >= g.e_s1[e]) or (open_start and open_end)):
					continue
				var term := String(LaneGraph.Restriction.find_key(g._move_type[i])).to_lower()
				traffic.census_overtake_sweep.call(d, null, term, lane,
						{"actor_edge": e, "margin_missed_m": minf(to, hi) - maxf(from, lo)})

	## A rolling driver may signal on a conditional lane gap. Refresh checks
	## the actual gap at commitment with emergency braking from the start.
	func _target_room(traffic: Traffic, d: Traffic.Driver, lane: int, horizon: float, front: float, audit := false,
			before := NO_SEAM, after := NO_SEAM, pending_signal := 0.0) -> float:
		var g := traffic.graph
		var room := _target_slice(traffic, d, d.edge, d.lane, lane, horizon, d.s, front, audit, pending_signal)
		if room > 0.0 and before.x >= 0:
			var origin := g.e_len[before.x]
			room = minf(room, _target_slice(traffic, d, before.x, before.y, before.z,
					horizon, d.s + origin, front + origin, audit, pending_signal))
		if room > 0.0 and after.x >= 0:
			var origin := g.e_len[d.edge]
			room = minf(room, _target_slice(traffic, d, after.x, after.y, after.z,
					horizon, d.s - origin, front - origin, audit, pending_signal))
		return room

	func _target_slice(traffic: Traffic, d: Traffic.Driver, e: int, source_lane: int, lane: int,
			horizon: float, station: float, front: float, audit: bool, pending_signal: float) -> float:
		var room := 60.0
		var lane_id := traffic.graph.e_lane0[e] + lane
		for o: Traffic.Driver in traffic._lane_cars[lane_id]:
			if o == d:
				continue
			var delta := o.ls - station
			var half := (d.length + o.length) * 0.5 + BODY
			if delta >= 0.0:
				room = minf(room, delta - half)
				var leader_run := pending_signal * maxf(0.0, o.v) + _min_travel(o, horizon - pending_signal)
				var required := half + maxf(0.0, front - station - leader_run)
				if delta < required:
					if audit:
						traffic.census_overtake_sweep.call(d, o, "lead_braking" if delta >= half else ("body_clearance" if absf(delta) < half - BODY else "tail_margin"),
								lane, {"delta": delta, "half_with_margin": half, "ego_run": front - station,
								"actor_min_run": leader_run, "signal": pending_signal, "horizon": horizon,
								"margin_missed_m": required - delta})
					return 0.0
			else:
				var catch_up := _max_travel(o, horizon) if o.race_accel > 0.0 else _civilian_travel(traffic.graph, o, horizon)
				# The mover is still in its lane during the signal. Credit its
				# measured roll until commitment, which rechecks with zero lead.
				var ego_run := pending_signal * maxf(0.0, d.v) + _min_travel(d, horizon - pending_signal)
				var required := half + maxf(0.0, catch_up - ego_run)
				if -delta < required:
					if audit:
						traffic.census_overtake_sweep.call(d, o, "follower_closing" if -delta >= half else ("body_clearance" if absf(delta) < half - BODY else "tail_margin"),
								lane, {"delta": delta, "half_with_margin": half, "actor_max_run": catch_up,
								"ego_min_run": ego_run, "signal": pending_signal, "horizon": horizon,
								"margin_missed_m": required + delta})
					return 0.0
		var graph := traffic.graph
		var off := graph.lane_offset(e, lane)
		for o in traffic.brake_lane_movers:
			if o == d or o.reg == lane_id or o.edge != e or o.in_conn:
				continue
			var missed := _side_intrusion(d, o, off, front, horizon, station, o.s, o.off, o.off_target, false)
			if missed >= 0.0:
				if audit:
					traffic.census_overtake_sweep.call(d, o, "side_clearance", lane, {"margin_missed_m": missed})
				return 0.0
		var opposite := graph.e_reverse[e]
		if opposite >= 0 and mini(source_lane, lane) == 0:
			for o: Traffic.Driver in traffic._lane_cars[graph.e_lane0[opposite]]:
				if o.in_conn or o.ghost:
					continue
				var other_s := graph.e_len[e] - o.s
				var lat := traffic._lat_at(e, other_s, Vector2(o.pos.x, o.pos.z))
				var missed := _side_intrusion(d, o, graph.lane_offset(e, 0), front, horizon, station, other_s, lat, lat + o.off - o.off_target, true)
				if missed >= 0.0:
					if audit:
						traffic.census_overtake_sweep.call(d, o, "opposing_side_clearance", lane, {"margin_missed_m": missed})
					return 0.0
		# Racers can be off their registered rail during a pass, including on the
		# reverse edge. This list comes from the traffic snapshot, not a town search.
		for o in traffic._racers_out:
			if o == d or o.reg == lane_id or o.in_conn:
				continue
			var reverse := o.edge == graph.e_reverse[e]
			if o.edge != e and not reverse:
				continue
			var other_s := graph.e_len[e] - o.s if reverse else o.s
			var lat := traffic._lat_of(o, e) if not reverse else traffic._lat_at(e, other_s, Vector2(o.pos.x, o.pos.z))
			var target := o.pass_off if o.pass_t > 0.0 and not o.pass_back else o.off_target
			var end := lat + (o.off - target if reverse else target - o.off)
			var missed := _side_intrusion(d, o, off, front, horizon, station, other_s, lat, end, reverse)
			if missed >= 0.0:
				if audit:
					traffic.census_overtake_sweep.call(d, o, "racer_side_clearance", lane, {"margin_missed_m": missed})
				return 0.0
		return room

	func _side_intrusion(d: Traffic.Driver, o: Traffic.Driver, off: float, front: float, horizon: float,
			ego_s: float, station: float, lat: float, target: float, reverse: bool) -> float:
		var width := (d.size.x + o.size.x) * 0.5 + SIDE
		var side := minf(off + width - minf(lat, target), maxf(lat, target) - off + width)
		if side < 0.0:
			return side
		var length := (d.length + o.length) * 0.5 + BODY
		var travel := _max_travel(o, horizon)
		var rear := station - length - (travel if reverse else 0.0)
		var nose := station + length + (0.0 if reverse else travel)
		return minf(side, minf(front - rear, nose - ego_s))

	## The owner holds to this longitudinal limit during signalling and crossing.
	## Its free-road pull falls with speed, so use the initial pull and the pace
	## ceiling to bound the plan. Keep the wider envelope for other road users.
	static func _civilian_travel(graph: LaneGraph, d: Traffic.Driver, seconds: float) -> float:
		if d.parked:
			return 0.0
		var desired := d.v_cap if d.v_cap > 0.0 else graph.e_speed[d.edge] * d.speed_factor
		return _bounded_travel(d, d.v, desired, seconds)

	static func _bounded_travel(d: Traffic.Driver, speed: float, desired: float, seconds: float) -> float:
		var ratio := minf(speed / maxf(desired, 0.1), 1.0)
		var pull := Traffic.ACCEL * d.accel_factor * (1.0 - ratio * ratio * ratio * ratio)
		var travel := (speed + 0.5 * pull * seconds) * seconds
		return minf(travel, maxf(speed, desired) * seconds)

	func _max_travel(d: Traffic.Driver, seconds: float) -> float:
		if d.parked:
			return 0.0
		var pull := maxf(3.0, maxf(Traffic.ACCEL * d.accel_factor, d.race_accel * d.race_boost))
		return maxf(d.v, 0.0) * seconds + 0.5 * pull * seconds * seconds

	func _min_travel(d: Traffic.Driver, seconds: float) -> float:
		var t := minf(seconds, maxf(0.0, d.v) / 10.0)
		return maxf(d.v, 0.0) * t - 5.0 * t * t

	## Immutable gap claims, plus the live physical interval during shove recovery.
	## A one-lane query is also used by spawning and by scene placement.
	func claims_clear(e: int, from: int, to: int, span: Vector2, ignore: Traffic.Driver = null) -> bool:
		return _claim_blocker(e, from, to, span, ignore) == null

	func _claim_blocker(e: int, from: int, to: int, span: Vector2, ignore: Traffic.Driver, audit: Variant = null) -> Traffic.Driver:
		for i in owner_count:
			var o := owners[i]
			if o == ignore:
				continue
			var s := o.move_span
			var a := o.move_from_lane
			var b := o.move_to_lane
			if o.move_state == Move.DISPLACED:
				if o.move_edge != e:
					continue
				var half := o.length * 0.5 + BODY
				s = Vector2(o.s - half, o.s + half)
			elif e == o.move_before.x:
				a = o.move_before.y
				b = o.move_before.z
				s += Vector2.ONE * o.move_before_length
			elif e == o.move_after.x:
				a = o.move_after.y
				b = o.move_after.z
				s -= Vector2.ONE * o.move_edge_length
			elif e != o.move_edge:
				continue
			if not o.move_source_held and o.move_state != Move.RECOVER:
				a = b
			if s.x <= span.y and s.y >= span.x and mini(a, b) <= maxi(from, to) and maxi(a, b) >= mini(from, to):
				if audit != null:
					audit["margin_missed_m"] = minf(s.y, span.y) - maxf(s.x, span.x)
				return o
		return null

	func corridor_claims_clear(g: LaneGraph, d: Traffic.Driver, from: int, to: int, span: Vector2,
			before: Vector3i, after: Vector3i) -> bool:
		return _corridor_blocker(g, d, from, to, span, before, after) == null

	func _corridor_blocker(g: LaneGraph, d: Traffic.Driver, from: int, to: int, span: Vector2,
			before: Vector3i, after: Vector3i, audit: Variant = null) -> Traffic.Driver:
		var blocker := _claim_blocker(d.edge, from, to, Vector2(maxf(0.0, span.x), minf(g.e_len[d.edge], span.y)), d, audit)
		if blocker == null and before.x >= 0 and span.x < 0.0:
			var length := g.e_len[before.x]
			blocker = _claim_blocker(before.x, before.y, before.z, Vector2(length + span.x, length), d, audit)
		if blocker == null and after.x >= 0 and span.y > g.e_len[d.edge]:
			blocker = _claim_blocker(after.x, after.y, after.z, Vector2(0.0, span.y - g.e_len[d.edge]), d, audit)
		return blocker

	## A follower in the other lane sees a body as soon as it overlaps that lane,
	## including the tail left behind after its owner is registered in the target.
	func physical_lead(traffic: Traffic, d: Traffic.Driver, lane_id: int, gap: float) -> Traffic.Driver:
		var best: Traffic.Driver
		var graph := traffic.graph
		var e := d.next_edge if d.in_conn else d.edge
		var lane := lane_id - graph.e_lane0[e]
		var off := graph.lane_offset(e, lane)
		for i in owner_count:
			var o := owners[i]
			if o == d or o.reg == lane_id or o.move_state < Move.CROSS:
				continue
			var side := o.move_side
			if o.move_edge != e:
				var slice := o.move_before if o.move_before.x == e and o.s < _nose(o) else NO_SEAM
				if o.move_after.x == e and o.move_edge_length - o.s < _nose(o):
					slice = o.move_after
				if slice == NO_SEAM or o.move_state == Move.DISPLACED:
					continue
				side.x = _mapped_offset(graph, o.edge, o.move_from_lane, o.move_to_lane, slice, side.x)
				side.y = _mapped_offset(graph, o.edge, o.move_from_lane, o.move_to_lane, slice, side.y)
			var station := mover_station(o, graph, lane_id)
			if station <= d.ls or side.x >= off + graph.e_lw[e] * 0.5 or side.y <= off - graph.e_lw[e] * 0.5:
				continue
			var room := station - d.ls - (o.length + d.length) * 0.5
			if room < gap:
				best = o
				gap = room
		return best

	static func mover_station(o: Traffic.Driver, graph: LaneGraph, lane_id: int) -> float:
		if o.move_before.x >= 0 and lane_id >= graph.e_lane0[o.move_before.x] \
				and lane_id < graph.e_lane0[o.move_before.x] + graph.e_lanes[o.move_before.x]:
			return o.s + o.move_before_length
		if o.move_after.x >= 0 and lane_id >= graph.e_lane0[o.move_after.x] \
				and lane_id < graph.e_lane0[o.move_after.x] + graph.e_lanes[o.move_after.x]:
			return o.s - o.move_edge_length
		return o.s

	static func _mapped_offset(g: LaneGraph, e: int, from: int, to: int, slice: Vector3i, off: float) -> float:
		return remap(off, g.lane_offset(e, from), g.lane_offset(e, to),
				g.lane_offset(slice.x, slice.y), g.lane_offset(slice.x, slice.z))

	## Update the owner's physical interval using the placed body's oriented width.
	func placed(traffic: Traffic, d: Traffic.Driver) -> void:
		var axis := traffic.graph.direction(d.edge, d.s)
		var heading := Vector2(-sin(d.yaw), -cos(d.yaw))
		var half := (absf(axis.dot(heading)) * d.size.x + absf(axis.cross(heading)) * d.length) * 0.5
		d.move_side = Vector2(d.off - half, d.off + half)
		var mid := (d.move_from_off + d.move_to_off) * 0.5
		var right := d.move_to_off > d.move_from_off
		if d.move_state < Move.DISPLACED:
			d.move_source_held = d.move_side.x < mid if right else d.move_side.y > mid
			if d.move_state == Move.SETTLE:
				if d.lane == d.move_from_lane:
					var boundary := traffic.graph.e_lw[d.edge] * 0.5
					if d.move_side.x < d.move_from_off - boundary or d.move_side.y > d.move_from_off + boundary:
						return
				elif d.move_source_held:
					return
				if d.lane == d.move_from_lane:
					_cancel(traffic, d)
				else:
					var cooldown := float(MOVE_COOLDOWN[d.temperament]) if d.move_reason <= MoveReason.OBSTACLE else TAIL
					if d.move_reason == MoveReason.OVERTAKE:
						cooldown = maxf(OVT_SETTLED_SECONDS, 2.0 - float(SIGNAL_LEAD[d.temperament]))
						d.ovt_return_ready_at = traffic.graph.clock + cooldown
					elif d.move_reason == MoveReason.RETURN:
						_overtake_event(traffic, d, OvertakeEvent.RETURNED)
						clear_overtake(d)
					elif d.move_reason == MoveReason.OBSTACLE and d.edge == traffic.scene_hint.edge \
							and d.scene_bypass == traffic.scene_hint.generation:
						cooldown = OVT_SETTLED_SECONDS
					if traffic.census_move_completed.is_valid():
						traffic.census_move_completed.call(d)
					d.move_retry = traffic.graph.clock + cooldown
					d.move_obstacle_at = INF
					d.slow_leader_generation = -1
					_drop(d)
		elif d.off == d.off_target and d.daze <= 0.0:
			var offset := traffic.graph.lane_offset(d.edge, d.lane)
			var edge := traffic.graph.e_lw[d.edge] * 0.5
			if d.move_side.x >= offset - edge and d.move_side.y <= offset + edge:
				_drop(d)

	## Keep the longitudinal advance inside the reserved space. A bypass holds
	## room in front of its obstacle during the signal so there is a steering arc left.
	func advance(traffic: Traffic, d: Traffic.Driver, step: float, dt: float) -> float:
		var limit := d.move_span.y - _nose(d)
		step = minf(step, d.move_speed_limit * dt)
		if d.move_state == Move.SIGNAL_AND_CHECK:
			limit = minf(limit, d.move_obstacle_at - APPROACH_GAP)
			return minf(step, maxf(0.0, limit - d.s))
		if d.move_state == Move.COMMIT:
			d.move_state = Move.CROSS
			d.off_target = d.move_to_off
		if d.move_state == Move.SETTLE:
			return minf(step, maxf(0.0, limit - d.s))
		if d.move_state == Move.CROSS and d.next_edge != d.move_next_edge:
			if d.next_edge >= 0 and not traffic.graph.lane_allows(d.edge, d.move_to_lane, d.next_edge):
				_offer_return(traffic, d)
				return 0.0
			d.move_next_edge = d.next_edge
		# A rival getting out from behind a car keeps moving over while it has no road ahead
		# (the recovery ladder's rule). It still waits for people and for every body beside it.
		var getting_out: bool = traffic.recovery_on(d)
		if (step <= 0.0 and not getting_out) or (getting_out and not traffic.recovery_people_clear(d, d.move_to_off)):
			return 0.0
		var remaining := 1.0 - d.move_progress
		var timed := minf(minf(dt, 0.10) / d.move_duration, remaining)
		var along := minf(step, maxf(0.0, limit - d.s) * timed / remaining)
		var progress := minf(1.0, d.move_progress + (timed if getting_out else minf(timed, along / maxf(8.0, d.move_distance))))
		var off := lerpf(d.move_curve_from, d.off_target, quintic(progress))
		var span := Vector2(d.s - _nose(d), d.s + along + _nose(d))
		var legal := _corridor_legal(traffic.graph, d, d.move_from_lane, d.move_to_lane, span, d.move_before, d.move_after)
		if not legal or not _immediate_clear(traffic, d, along, off, dt):
			if legal and d.move_state == Move.CROSS:
				_offer_return(traffic, d)
			return 0.0
		if d.move_progress == 0.0 and progress > 0.0 and d.move_state == Move.CROSS and traffic.census_move_start.is_valid():
			traffic.census_move_start.call(d)
		d.move_progress = progress
		if traffic.census_move_step.is_valid():
			traffic.census_move_step.call(d, along, off)
		d.off = off
		var centre := (d.move_from_off + d.move_to_off) * 0.5
		var target := d.move_to_lane if (d.off >= centre) == (d.move_to_off > d.move_from_off) else d.move_from_lane
		if d.lane != target:
			traffic._commit_lane(d, target, d.move_reason == MoveReason.SIREN)
		if progress >= 1.0:
			d.move_state = Move.SETTLE
		return along

	## Only a physical hazard during CROSS can trigger a return. Verify the full
	## arc back to the source before releasing any forward motion on that arc.
	func _offer_return(traffic: Traffic, d: Traffic.Driver) -> void:
		var width := absf(d.off - d.move_from_off)
		if width == 0.0:
			_cancel(traffic, d)
			d.off_target = d.move_from_off
			return
		var g := traffic.graph
		var duration := _duration(d, width)
		var span := _span(g, d, 0.0, duration, 0.0)
		var before := Vector3i(d.move_before.x, d.move_before.z, d.move_before.y)
		var after := Vector3i(d.move_after.x, d.move_after.z, d.move_after.y)
		if not _corridor_legal(g, d, d.move_to_lane, d.move_from_lane, span, before, after) \
				or not corridor_claims_clear(g, d, d.move_to_lane, d.move_from_lane, span, before, after) \
				or _target_room(traffic, d, d.move_from_lane, duration, span.y - _nose(d), false, before, after) <= 0.0 \
				or not non_lane_clear(traffic, d, d.move_from_off, 0.0, duration, duration, true, span.y - _nose(d), false, -1, after):
			return
		d.move_span = span
		d.move_state = Move.RECOVER
		d.move_curve_from = d.off
		d.off_target = d.move_from_off
		d.move_duration = duration
		d.move_progress = 0.0
		d.move_distance = 0.0
		d.indicator = Traffic.Indicator.OFF

	## The committed step uses the actual station and offset delta, including
	## actors already crossing out of either lane. A blocked step advances neither axis.
	func _immediate_clear(traffic: Traffic, d: Traffic.Driver, along: float, off: float, dt: float) -> bool:
		var g := traffic.graph
		var axis := g.direction(d.edge, d.s)
		var station := d.s + along
		var at := g.point_at(d.edge, station, off)
		if d.move_after.x >= 0 and station >= d.move_edge_length:
			var landing_off := _mapped_offset(g, d.edge, d.move_from_lane, d.move_to_lane, d.move_after, off)
			at = g.point_at(d.move_after.x, station - d.move_edge_length, landing_off)
		var delta := at - Vector2(d.pos.x, d.pos.z)
		if traffic.player_on_road:
			var heading := Vector2(-sin(traffic.player_yaw), -cos(traffic.player_yaw))
			var player := traffic.player_pos
			var half := Vector2(Traffic.PLAYER_LONG, Traffic.PLAYER_WIDE) * 0.5
			if d.move_state == Move.CROSS and d.lane == d.move_from_lane and d.move_reason <= MoveReason.BALANCE:
				var extension := _player_rear_gap(traffic, d, d.move_to_off, heading, axis) * 0.5
				player += Vector3(heading.x, 0.0, heading.y) * extension
				half.x += extension
			if _step_hits(d, axis, delta, dt, player, traffic.player_vel, heading, half):
				return false
		for i in _near_count:
			var slot := _near_slots[i]
			if _near_driver[slot] != d and _step_hits(d, axis, delta, dt, _near_at[slot], _near_velocity[slot],
					_near_axis[slot], _near_half[slot]):
				return false
		if not _step_lane_clear(traffic, d, Vector3i(d.edge, d.move_from_lane, d.move_to_lane), axis, delta, dt) \
				or (d.move_before.x >= 0 and not _step_lane_clear(traffic, d, d.move_before, axis, delta, dt)) \
				or (d.move_after.x >= 0 and not _step_lane_clear(traffic, d, d.move_after, axis, delta, dt)):
			return false
		for o in traffic._racers_out:
			if o != d and _step_hits_driver(d, o, axis, delta, dt):
				return false
		return true

	func _step_lane_clear(traffic: Traffic, d: Traffic.Driver, slice: Vector3i,
			axis: Vector2, delta: Vector2, dt: float) -> bool:
		var g := traffic.graph
		var base := g.e_lane0[slice.x]
		var low := mini(slice.y, slice.z)
		var high := maxi(slice.y, slice.z)
		for lane in range(low, high + 1):
			for o: Traffic.Driver in traffic._lane_cars[base + lane]:
				if o != d and o.near_occupant < 0 and _step_hits_driver(d, o, axis, delta, dt):
					return false
		var reverse := g.e_reverse[slice.x]
		if reverse >= 0 and low == 0:
			for o: Traffic.Driver in traffic._lane_cars[g.e_lane0[reverse]]:
				if _step_hits_driver(d, o, axis, delta, dt):
					return false
		for o in traffic.brake_lane_movers:
			if o != d and o.edge == slice.x and (o.lane < low or o.lane > high) and _step_hits_driver(d, o, axis, delta, dt):
				return false
		return true

	static func _step_hits_driver(d: Traffic.Driver, o: Traffic.Driver, axis: Vector2, delta: Vector2, dt: float) -> bool:
		if o.ghost or absf(o.pos.y - d.pos.y) > Traffic.BODY_LEVEL_GAP:
			return false
		var fwd := Vector2(-sin(o.yaw), -cos(o.yaw))
		var speed := -o.back_v if o.back_v > 0.0 else o.v
		var velocity := Vector3(fwd.x, 0.0, fwd.y) * speed + Vector3(-fwd.y, 0.0, fwd.x) * o.slide
		return _step_hits(d, axis, delta, dt, o.pos, velocity, fwd, Vector2(o.length, o.size.x) * 0.5)

	static func _step_hits(d: Traffic.Driver, axis: Vector2, delta: Vector2, dt: float,
			at: Vector3, velocity: Vector3, heading: Vector2, half: Vector2) -> bool:
		if absf(at.y - d.pos.y) > Traffic.BODY_LEVEL_GAP + absf(velocity.y) * dt:
			return false
		var rel := Vector2(at.x - d.pos.x, at.z - d.pos.z)
		var travel := Vector2(velocity.x, velocity.z) * dt - delta
		var reach := d.length * 0.5 + half.length() + travel.length() + BODY
		if rel.length_squared() > reach * reach:
			return false
		var box := Vector2(d.length * 0.5 + d.size.x * 0.5 * sin(YAW),
				d.size.x * 0.5 + d.length * 0.5 * sin(YAW))
		return _overlap_time(rel, travel, axis, heading, box, half, 0.0, 0.0) < INF

	static func player_body_contact(traffic: Traffic, d: Traffic.Driver) -> bool:
		var rel := traffic.player_pos - d.pos
		if absf(rel.y) > Traffic.BODY_LEVEL_GAP or Vector2(rel.x, rel.z).length_squared() > 160.0:
			return false
		var heading := Vector2(-sin(traffic.player_yaw), -cos(traffic.player_yaw))
		var axis := Vector2(-sin(d.yaw), -cos(d.yaw))
		return _overlap_time(Vector2(rel.x, rel.z), Vector2.ZERO, axis, heading,
				Vector2(d.length, d.size.x) * 0.5, Vector2(Traffic.PLAYER_LONG, Traffic.PLAYER_WIDE) * 0.5,
				rel.y, rel.y) < INF

	## Non-lane bodies provide their own pose, size and velocity. A continuous SAT
	## sweep in each time slice catches actors that cross it completely between frames.
	func non_lane_clear(traffic: Traffic, d: Traffic.Driver, to: float, lead: float, duration: float,
			horizon: float, include_player := true, front := INF, source_can_brake := true, audit_lane := -1,
			after := NO_SEAM, speed_limit := INF, player_headway := false) -> bool:
		var detail: Variant = {} if audit_lane >= 0 else null
		if include_player and traffic.player_on_road:
			var axis := Vector2(-sin(traffic.player_yaw), -cos(traffic.player_yaw))
			var half := Vector2(Traffic.PLAYER_LONG, Traffic.PLAYER_WIDE) * 0.5
			var at := traffic.player_pos
			var heading := Vector3(axis.x, 0.0, axis.y)
			var way := traffic.graph.direction(d.edge, d.s) if player_headway or audit_lane >= 0 else Vector2.ZERO
			var clearance := _player_rear_gap(traffic, d, to, axis, way) if player_headway else 0.0
			# Extend only the player's nose when a manoeuvre would cut in front.
			at += heading * (clearance * 0.5)
			half.x += clearance * 0.5
			if _crosses(traffic.graph, d, to, lead, duration, horizon, at, traffic.player_vel,
					axis, half, source_can_brake and clearance == 0.0, front, after, detail, speed_limit):
				if audit_lane >= 0:
					var rel := Vector2(traffic.player_pos.x - d.pos.x, traffic.player_pos.z - d.pos.z)
					detail.merge({"relative_pos": traffic.player_pos - d.pos, "along_m": rel.dot(way),
							"across_m": way.cross(rel), "actor_speed": traffic.player_vel.length(),
							"rear_headway_m": clearance, "signal_s": lead, "horizon": horizon})
					traffic.census_overtake_sweep.call(d, null, "player_body", audit_lane, detail)
				return false
		for i in _near_count:
			var slot := _near_slots[i]
			var actor := _near_driver[slot]
			if actor == d:
				continue
			var source := d.reg
			if d.move_state >= Move.CROSS and d.move_state < Move.DISPLACED and d.move_source_held:
				source = traffic.graph.e_lane0[d.edge] + d.move_from_lane
			if _crosses(traffic.graph, d, to, lead, duration, horizon, _near_at[slot], _near_velocity[slot],
					_near_axis[slot], _near_half[slot], source_can_brake and actor != null and actor.reg == source,
					front, after, detail, speed_limit):
				if audit_lane >= 0:
					detail.merge({"near_slot": slot, "horizon": horizon})
					traffic.census_overtake_sweep.call(d, actor, "near_body", audit_lane, detail)
				return false
		return true

	## A short reverse sweeps the lane bikes and off-rail footprints against its step.
	func reverse_clear(traffic: Traffic, d: Traffic.Driver, target: Vector3, dt: float) -> bool:
		var axis := Vector2(-sin(d.yaw), -cos(d.yaw))
		var half := Vector2(d.length, d.size.x) * 0.5 + Vector2(0.5, 0.5)
		var delta := Vector2(target.x - d.pos.x, target.z - d.pos.z)
		if traffic.player_on_road and absf(traffic.player_pos.y - target.y) <= Traffic.BODY_LEVEL_GAP:
			var player_axis := Vector2(-sin(traffic.player_yaw), -cos(traffic.player_yaw))
			var rel := Vector2(traffic.player_pos.x - d.pos.x, traffic.player_pos.z - d.pos.z)
			var motion := Vector2(traffic.player_vel.x, traffic.player_vel.z) * dt - delta
			if _overlap_time(rel, motion, axis, player_axis, half,
					Vector2(Traffic.PLAYER_LONG, Traffic.PLAYER_WIDE) * 0.5, 0.0, 0.0) < INF:
				return false
		var lane0 := traffic.graph.e_lane0[d.edge]
		for lane in traffic.graph.e_lanes[d.edge]:
			for q: Traffic.Driver in traffic._lane_cars[lane0 + lane]:
				if q == d or q.ghost or absf(q.pos.y - target.y) > Traffic.BODY_LEVEL_GAP:
					continue
				var q_axis := Vector2(-sin(q.yaw), -cos(q.yaw))
				var rel := Vector2(q.pos.x - d.pos.x, q.pos.z - d.pos.z)
				var motion := q_axis * (q.v - q.back_v) * dt - delta
				if _overlap_time(rel, motion, axis, q_axis, half, Vector2(q.length, q.size.x) * 0.5, 0.0, 0.0) < INF:
					return false
		for i in _near_count:
			var slot := _near_slots[i]
			var at := _near_at[slot]
			if _near_driver[slot] == d or absf(at.y - target.y) > Traffic.BODY_LEVEL_GAP:
				continue
			var rel := Vector2(at.x - d.pos.x, at.z - d.pos.z)
			var vel := _near_velocity[slot]
			var motion := Vector2(vel.x, vel.z) * dt - delta
			if _overlap_time(rel, motion, axis, _near_axis[slot], half, _near_half[slot], 0.0, 0.0) < INF:
				return false
		return true

	static func _player_rear_gap(traffic: Traffic, d: Traffic.Driver, to: float, axis: Vector2, way: Vector2) -> float:
		var rel := traffic.player_pos - d.pos
		if absf(rel.y) > Traffic.BODY_LEVEL_GAP or rel.length_squared() > VIEW_RANGE_SQ:
			return 0.0
		var delta := Vector2(rel.x, rel.z)
		var alignment := way.dot(axis)
		if alignment < 0.95 or way.dot(delta) >= 0.0 \
				or absf(way.cross(delta) - (to - d.off)) > traffic.graph.e_lw[d.edge] * 0.5:
			return 0.0
		var speed := maxf(0.0, Vector2(traffic.player_vel.x, traffic.player_vel.z).dot(way))
		var gap := Traffic.MIN_GAP + speed * maxf(OVT_FRONT_TIME[d.temperament], OVT_REAR_TIME[d.temperament])
		return gap / alignment

	func _crosses(graph: LaneGraph, d: Traffic.Driver, to: float, lead: float, duration: float, horizon: float,
			at: Vector3, velocity: Vector3, axis: Vector2, half: Vector2, source_lead: bool, front: float,
			after := NO_SEAM, audit: Variant = null, speed_limit := INF) -> bool:
		var reach := minf(front - d.s, _max_travel(d, horizon)) + velocity.length() * horizon + d.length + half.length() + 6.0
		if Vector2(at.x - d.pos.x, at.z - d.pos.z).length_squared() > reach * reach:
			return false
		var e := d.edge
		var last_s := minf(front, graph.e_s1[e]) if after == NO_SEAM else front
		var smooth := front < INF
		var park_limit := INF
		var side_clear := INF
		var toward := signf(to - d.off)
		if source_lead and velocity.length_squared() < 0.00001:
			# A standing source-lane blocker is already handled by IDM. Its body can
			# still veto the move when it sticks out over the line into the next lane.
			var p := Vector2(at.x, at.z)
			var s := graph.project(e, p)
			var forward := graph.direction(e, s)
			var width := absf(forward.dot(axis)) * half.y + absf(forward.cross(axis)) * half.x
			var rel := p - graph.point_at(e, s, d.off)
			var other_side := forward.cross(rel) * toward + width
			var boundary := toward * (graph.lane_offset(e, d.lane) - d.off) + graph.e_lw[e] * 0.5
			if toward != 0.0 and other_side + SIDE < boundary:
				return false
			if s > d.s and (not smooth \
					or absf(forward.cross(rel) + d.off - graph.lane_offset(e, d.lane)) < graph.e_lw[e] * 0.5):
				# The existing source-lane gap solver brakes for this blocker. Model
				# that stop until the lateral part of the sweep has cleared its side.
				var nose := absf(forward.dot(axis)) * half.x + absf(forward.cross(axis)) * half.y
				var longitudinal := d.length * 0.5 + d.size.x * 0.5 * sin(YAW) + BODY
				park_limit = maxf(d.s, s - nose - longitudinal - 0.02)
				side_clear = other_side + d.size.x * 0.5 + d.length * 0.5 * sin(YAW) + SIDE
		var t := 0.0
		while t < horizon:
			var next := minf(t + SLICE, horizon)
			var lo := d.s + _min_travel(d, t)
			# The reservation's speed cap holds from the first signal frame.
			# Enforce it in each slice as well as at the far end of the ribbon.
			var hi := minf(last_s, d.s + minf(_max_travel(d, next), speed_limit * next))
			if smooth:
				lo = minf(lo, hi)
			var u0 := clampf((t - lead) / maxf(duration, 0.001), 0.0, 1.0)
			var u1 := clampf((next - lead) / maxf(duration, 0.001), 0.0, 1.0)
			var off0 := lerpf(d.off, to, quintic(u0) if smooth else u0)
			var off1 := lerpf(d.off, to, quintic(u1) if smooth else u1)
			if (off0 - d.off) * toward < side_clear:
				hi = minf(hi, park_limit)
				lo = minf(lo, hi)
			var from := at + velocity * t
			var till := at + velocity * next
			var end := graph.e_len[e]
			if lo <= end and _sweep_ribbon(graph, d, e, Vector2(lo, minf(hi, end)), Vector2(off0, off1),
					from, till, axis, half, audit):
				if audit != null:
					audit["slice_s"] = t
				return true
			if after.x >= 0 and hi > end:
				var scale := graph.e_lw[after.x] / graph.e_lw[e]
				var offsets := (Vector2(off0, off1) - Vector2.ONE * to) * scale \
						+ Vector2.ONE * graph.lane_offset(after.x, after.z)
				if _sweep_ribbon(graph, d, after.x, Vector2(maxf(0.0, lo - end), hi - end), offsets,
						from, till, axis, half, audit):
					if audit != null:
						audit["slice_s"] = t
					return true
			t = next
		return false

	func _sweep_ribbon(graph: LaneGraph, d: Traffic.Driver, e: int, span: Vector2, offsets: Vector2,
			from: Vector3, till: Vector3, axis: Vector2, half: Vector2, audit: Variant = null) -> bool:
		var lo := span.x
		var hi := span.y
		var off0 := offsets.x
		var off1 := offsets.y
		var i := graph.seek(e, lo, d.seg if e == d.edge else graph.e_first[e])
		var last := graph.seek(e, hi, i)
		# Split at every centreline knot. On each straight piece, the four offset
		# endpoints bound the lane ribbon even where its width direction rotates.
		for seg in range(i, last + 1):
			var a := maxf(lo, graph.cum[seg])
			var b := minf(hi, graph.cum[seg + 1])
			var y0 := graph.height(e, a)
			var y1 := graph.height(e, b)
			if minf(from.y, till.y) > maxf(y0, y1) + Traffic.BODY_LEVEL_GAP \
					or maxf(from.y, till.y) < minf(y0, y1) - Traffic.BODY_LEVEL_GAP:
				continue
			var p0 := graph.point(e, a, off0, seg)
			var p1 := graph.point(e, a, off1, seg)
			var p2 := graph.point(e, b, off0, seg)
			var p3 := graph.point(e, b, off1, seg)
			var fwd := (graph.pts[seg + 1] - graph.pts[seg]).normalized()
			var right := Vector2(-fwd.y, fwd.x)
			var r0 := Vector2(p0.dot(fwd), p0.dot(right))
			var r1 := Vector2(p1.dot(fwd), p1.dot(right))
			var r2 := Vector2(p2.dot(fwd), p2.dot(right))
			var r3 := Vector2(p3.dot(fwd), p3.dot(right))
			var corner := r0.min(r1).min(r2).min(r3)
			var far := r0.max(r1).max(r2).max(r3)
			var mid := (corner + far) * 0.5
			var box := (far - corner) * 0.5 + Vector2(d.length * 0.5 + d.size.x * 0.5 * sin(YAW) + BODY,
					d.size.x * 0.5 + d.length * 0.5 * sin(YAW) + SIDE)
			var rel := Vector2(from.x, from.z) - fwd * mid.x - right * mid.y
			if _overlap_time(rel, Vector2(till.x - from.x, till.z - from.z), fwd, axis, box, half, 0.0, 0.0, audit) < INF:
				return true
		return false


	static func _ordinary_horn_driver(d: Traffic.Driver) -> bool:
		return d.active and (d.kind == Traffic.Kind.CAR or d.kind == Traffic.Kind.TAXI \
				or d.kind == Traffic.Kind.VAN or d.kind == Traffic.Kind.BUS) \
				and not d.ghost and not d.chase and not d.loud and d.crazy == 0 \
				and d.race_accel <= 0.0 and d.dress != Traffic.DRESS_WEDDING \
				and (d.kind != Traffic.Kind.BUS or d.shape != Models.BUS_FIRE)

	## The same scope applies to the predictive look, visual feedback and skid request.
	static func in_brake_view(traffic: Traffic, d: Traffic.Driver) -> bool:
		if not d.visible or d.clip <= 0.0 or not traffic.player_on_road or d.ghost \
				or d.pos.distance_squared_to(traffic.player_pos) > VIEW_RANGE_SQ:
			return false
		if absf(d.pos.y - traffic.player_pos.y) <= Traffic.BODY_LEVEL_GAP:
			return true
		# A ramp can put two points on the same lane more than BODY_LEVEL_GAP apart.
		var forward := Vector2(-sin(d.yaw), -cos(d.yaw))
		var rel := Vector2(traffic.player_pos.x - d.pos.x, traffic.player_pos.z - d.pos.z)
		return traffic._player_level_ahead(d, rel.dot(forward))

	## Each axis gives an interval on the segment (0–1). Their intersection is the overlap.
	static func _overlap_time(rel: Vector2, delta: Vector2, axis: Vector2, other: Vector2,
			half: Vector2, other_half: Vector2, y0: float, y1: float, audit: Variant = null) -> float:
		var side := Vector2(-axis.y, axis.x)
		var other_side := Vector2(-other.y, other.x)
		var dot := absf(axis.dot(other))
		var cross := absf(axis.cross(other))
		var along := _slab(rel.dot(axis), delta.dot(axis), half.x + dot * other_half.x + cross * other_half.y)
		var across := _slab(rel.dot(side), delta.dot(side), half.y + cross * other_half.x + dot * other_half.y)
		var enter := maxf(0.0, maxf(along.x, across.x))
		var leave := minf(1.0, minf(along.y, across.y))
		if enter > leave:
			return INF
		# The other rectangle's axes reject corner misses from the road-axis projections.
		var end := _slab(rel.dot(other), delta.dot(other), other_half.x + dot * half.x + cross * half.y)
		var flank := _slab(rel.dot(other_side), delta.dot(other_side), other_half.y + cross * half.x + dot * half.y)
		var level := _slab(y0, y1 - y0, Traffic.BODY_LEVEL_GAP)
		enter = maxf(enter, maxf(level.x, maxf(end.x, flank.x)))
		leave = minf(leave, minf(level.y, minf(end.y, flank.y)))
		if audit != null and enter <= leave:
			var at := rel + delta * ((enter + leave) * 0.5)
			audit["margin_missed_m"] = maxf(0.0, minf(
					minf(half.x + dot * other_half.x + cross * other_half.y - absf(at.dot(axis)),
					half.y + cross * other_half.x + dot * other_half.y - absf(at.dot(side))),
					minf(other_half.x + dot * half.x + cross * half.y - absf(at.dot(other)),
					other_half.y + cross * half.x + dot * half.y - absf(at.dot(other_side)))))
		return enter if enter <= leave else INF

	static func _slab(at: float, delta: float, half: float) -> Vector2:
		if absf(delta) < 0.00001:
			return Vector2(0.0, 1.0) if absf(at) <= half else Vector2(1.0, 0.0)
		var t0 := (-half - at) / delta
		var t1 := (half - at) / delta
		return Vector2(minf(t0, t1), maxf(t0, t1))

	## Only the existing civilian callers participate. Future kinds opt into their own policy.
	static func uses_lane_reservation(traffic: Traffic, d: Traffic.Driver) -> bool:
		return (traffic.town_manners and traffic._race_traffic_owner == null and _ordinary_horn_driver(d)) \
				or traffic.recovery_wants_lane(d)

	static func vehicle_class(d: Traffic.Driver) -> LaneGraph.VehicleClass:
		return LaneGraph.VehicleClass.BUS if d.kind == Traffic.Kind.BUS and not d.lorry else LaneGraph.VehicleClass.ORDINARY

static func known_kind(kind: int) -> bool:
	return kind == Traffic.Kind.CAR or kind == Traffic.Kind.TAXI or kind == Traffic.Kind.VAN \
			or kind == Traffic.Kind.BUS or kind == Traffic.Kind.POLICE or kind == Traffic.Kind.NODE
