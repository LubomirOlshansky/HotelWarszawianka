extends RefCounted
## Town driver profiles and decisions about a single obstruction. Traffic owns the lane
## cursor, computes the binding gaps and commits any lane change through its usual clearance.

const Traffic := preload("res://scripts/traffic.gd")
const Models := preload("res://scripts/models.gd")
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
## The signal and opposing-lane manoeuvre have their own hooks in S5c and S5d.
const SIGNAL_LEAD := [1.5, 1.3, 1.1, 1.6]
const OPPOSING_WAIT := [7.0, 5.0, 3.5, INF]

const STOPPED_V := 0.5
const STALL_SECONDS := 0.5
const VIEW_RANGE_SQ := 60.0 * 60.0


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
		if d.manner_profile:
			reset(d, true)


static func speed_factor(d: Traffic.Driver, road_class: int) -> float:
	# LaneGraph groups unclassified with residential, and service with living streets.
	return minf(d.speed_factor, 1.10 if road_class == 2 else 1.00)


static func reset(d: Traffic.Driver, keep_profile: bool) -> void:
	if not keep_profile:
		d.manner_profile = false
		d.temperament = Temperament.NORMAL
		d.manner_headway = Traffic.HEADWAY
		d.manner_base_speed = 1.0
		d.manner_base_accel = 1.0
		d.politeness = 0.35
		d.decision_phase = 0.0
	d.manner_stop_reason = Stop.FREE
	d.horn_ready_at = 0.0
	d.attempt_ready_at = 0.0
	clear_obstruction(d)


static func clear_obstruction(d: Traffic.Driver) -> void:
	d.obstruction_reason = Obstruction.NONE
	d.obstruction_generation = -1
	d.obstruction_edge = -1
	d.obstruction_lane = -1
	d.blocked = 0.0
	d.obstruction_horn_state = Horn.UNCHECKED
	d.reverse_used = false


## The gap inputs are from the same look that feeds IDM.
static func observe(traffic: Traffic, d: Traffic.Driver, lead: Traffic.Driver, gap: float,
		leader_gap: float, player_gap: float, controlled: bool, dt: float) -> void:
	if controlled or d.held or d.stun > 0.0 or d.daze > 0.0 or d.arrived or d.halting \
			or d.yield_t > 0.0 or d.in_conn or d.back != Traffic.BACK_NONE \
			or not d.visible or d.clip <= 0.0 or d.pos.distance_squared_to(traffic.player_pos) > VIEW_RANGE_SQ \
			or absf(d.pos.y - traffic.player_pos.y) > Traffic.BODY_LEVEL_GAP:
		if d.obstruction_reason != Obstruction.NONE:
			clear_obstruction(d)
		return

	var player_blocks := player_gap < 30.0 and player_gap == gap and player_gap < leader_gap \
			and Vector2(traffic.player_vel.x, traffic.player_vel.z).length_squared() < STOPPED_V * STOPPED_V
	if d.v >= STOPPED_V and player_blocks:
		# Keep the clear-start lane change while a car is still rolling up to a standing player.
		if _try_lane(traffic, d, 14.0, false):
			return
	var reason := Obstruction.NONE
	var generation := -1
	if player_blocks and player_gap < 10.0:
		reason = Obstruction.PLAYER
	elif lead != null and leader_gap == gap and gap < Traffic.PARKED_LOOK and lead.edge == d.edge \
			and lead.lane == d.lane and not lead.in_conn:
		if lead.parked:
			reason = Obstruction.PARKED
		elif _free_stall(lead):
			reason = Obstruction.STALL
		generation = lead.generation
	if reason == Obstruction.NONE:
		if d.obstruction_reason != Obstruction.NONE:
			clear_obstruction(d)
		return
	if reason != d.obstruction_reason or generation != d.obstruction_generation \
			or d.edge != d.obstruction_edge or d.lane != d.obstruction_lane:
		clear_obstruction(d)
		d.obstruction_reason = reason
		d.obstruction_generation = generation
		d.obstruction_edge = d.edge
		d.obstruction_lane = d.lane
	if d.v >= STOPPED_V:
		return
	d.blocked += dt
	var profile := d.temperament
	if d.obstruction_horn_state == Horn.UNCHECKED and d.blocked >= HORN_WAIT[profile]:
		_obstruction_horn(traffic, d, lead if reason != Obstruction.PLAYER else null)
	var wait: float = Traffic.PARKED_WAIT if reason == Obstruction.PARKED else PASS_WAIT[profile]
	if d.blocked >= wait:
		var room := 12.0
		if reason == Obstruction.PLAYER:
			room = 14.0 if d.blocked < 6.0 else 9.0
		_try_lane(traffic, d, room, true)


## The first chance to honk spends this episode's decision, including during a
## cooldown. Only a fresh obstruction can make another ordinary request.
static func _obstruction_horn(traffic: Traffic, d: Traffic.Driver, lead: Traffic.Driver) -> void:
	d.obstruction_horn_state = Horn.DECLINED
	var now := traffic.graph.clock
	if now < d.horn_ready_at or not can_horn(traffic, d):
		return
	if lead != null and (not _ordinary_horn_driver(lead) or lead.halting or lead.manner_stop_reason == Stop.CONTROL \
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


## A red can be just past the binding physical gap, e.g. beyond a stopped player.
## Check the local approach only when a horn is considered.
## Connects traffic's horn signals to the sound owner. Kept here (not in main.gd) so the
## horn rules stay with the town manners that decide them.
static func wire_sound(traffic: Traffic, sfx: Sfx) -> void:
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


static func can_horn(traffic: Traffic, d: Traffic.Driver) -> bool:
	return d.edge >= 0 and _ordinary_horn_driver(d) and d.visible and d.clip > 0.0 and not d.parked and not d.in_conn \
			and not d.held and not d.halting and not d.arrived and d.stun <= 0.0 and d.daze <= 0.0 \
			and d.yield_t <= 0.0 and d.back == Traffic.BACK_NONE and d.manner_stop_reason != Stop.CONTROL \
			and absf(d.pos.y - traffic.player_pos.y) <= Traffic.BODY_LEVEL_GAP \
			and traffic._red_gap(d) > Traffic.PARKED_LOOK + d.length


static func _ordinary_horn_driver(d: Traffic.Driver) -> bool:
	return d.active and d.kind in [Traffic.Kind.CAR, Traffic.Kind.TAXI, Traffic.Kind.VAN, Traffic.Kind.BUS] \
			and not d.ghost and not d.chase and not d.loud and d.crazy == 0 \
			and d.race_accel <= 0.0 and d.dress != Traffic.DRESS_WEDDING \
			and (d.kind != Traffic.Kind.BUS or d.shape != Models.BUS_FIRE)


## Road life owns the joke at a green. It can spend the same episode's one request
## if the driver has not already honked at the player.
static func claim_green_horn(traffic: Traffic, d: Traffic.Driver) -> bool:
	var now := traffic.graph.clock
	if traffic._race_traffic_owner != null or d.v >= STOPPED_V or d.obstruction_reason != Obstruction.PLAYER \
			or d.obstruction_horn_state == Horn.REQUESTED or now < d.horn_ready_at or not can_horn(traffic, d):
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


static func _try_lane(traffic: Traffic, d: Traffic.Driver, room: float, wait_on_failure: bool) -> bool:
	var now := traffic.graph.clock
	if now < d.attempt_ready_at or not d.route.is_empty():
		return false
	if traffic._change_lane(d, room):
		d.attempt_ready_at = now + MOVE_COOLDOWN[d.temperament]
		return true
	if wait_on_failure:
		d.attempt_ready_at = now + 0.25 + 0.15 * d.decision_phase
	return false
