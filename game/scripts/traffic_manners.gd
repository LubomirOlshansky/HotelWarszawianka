extends RefCounted
## Town driver profiles, obstruction decisions and braking. Traffic owns the lane cursor,
## computes the binding gaps and commits any lane change through its usual clearance.

const Traffic := preload("res://scripts/traffic.gd")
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
	clear_brake(d)
	d.skid_ready_at = 0.0
	d.hazard_lamp_until = 0.0
	d.nervous_stop_until = 0.0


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
				_try_bypass(traffic, d, leader_gap, 12.0)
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
		var room := 12.0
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


## A red can be just past the binding physical gap, e.g. beyond a stopped player.
## Check the local approach only when a horn is considered.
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


static func can_horn(traffic: Traffic, d: Traffic.Driver) -> bool:
	return d.edge >= 0 and LaneMoves._ordinary_horn_driver(d) and d.visible and d.clip > 0.0 and not d.parked and not d.in_conn \
			and not d.held and not d.halting and not d.arrived and d.stun <= 0.0 and d.daze <= 0.0 \
			and d.yield_t <= 0.0 and d.back == Traffic.BACK_NONE and d.manner_stop_reason != Stop.CONTROL \
			and absf(d.pos.y - traffic.player_pos.y) <= Traffic.BODY_LEVEL_GAP \
			and traffic._red_gap(d) > Traffic.PARKED_LOOK + d.length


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


## The rolling approach and the stopped negotiation use the same intention.
static func _try_bypass(traffic: Traffic, d: Traffic.Driver, gap: float, room: float) -> void:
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
	if d.move_state < Move.COMMIT and absf(d.s + gap - d.move_obstacle_at) < 1.5:
		return maxf(0.0, gap - LaneMoves.APPROACH_GAP + Traffic.MIN_GAP)
	return gap


## Once the driver starts the verified arc, let it use the room reserved
## for steering. The committed step still checks the actual body clearance.
static func bypass_minimum(d: Traffic.Driver, gap: float) -> float:
	if d.move_source_held and d.move_state == Move.CROSS and d.move_reason == MoveReason.OBSTACLE \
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
	if traffic._race_traffic_owner == null and not traffic.brake_lane_movers.has(d):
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
			var moves := traffic._lane_moves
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
static func brake_feedback(traffic: Traffic, d: Traffic.Driver, speed_before: float, waiting: bool, dt: float) -> void:
	var braking := d.accel_now <= BRAKE_THRESHOLD
	var stopped := d.v <= BRAKE_STOPPED and waiting
	if not braking and not stopped and not d.town_brake_lamp and d.brake_pitch == 0.0:
		return
	var now := traffic.graph.clock
	if braking:
		d.brake_lamp_hold = now + BRAKE_HOLD
	d.town_brake_lamp = braking or now < d.brake_lamp_hold or stopped
	if d.brake_lamp != d.town_brake_lamp:
		d.brake_lamp = d.town_brake_lamp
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


## A queued intention owns no space. A signal owns a gap, a move owns that gap
## and its swept body, and a recovery keeps the body visible until it is back in lane.
enum Move { FOLLOW, PREPARE, SIGNAL_AND_CHECK, COMMIT, CROSS, SETTLE, RECOVER, DISPLACED }
## Higher values win. A committed owner is checked before any of these intentions.
enum MoveReason { BLOCKED, OBSTACLE, MERGE, BUS_STOP, SIREN }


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
	const YAW := 8.0 * PI / 180.0

	var requests: Array[Traffic.Driver] = []
	var owners: Array[Traffic.Driver] = []
	var request_count := 0
	var owner_count := 0
	var warm_peak_usec := 0
	var stale_records := 0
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
		if now < d.move_retry or not _eligible(traffic, d):
			return false
		if d.move_request >= 0:
			if reason < d.move_reason:
				return false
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

	func _eligible(traffic: Traffic, d: Traffic.Driver) -> bool:
		return d.active and d.reg >= 0 and not d.parked and not d.in_conn and not d.on_cut and not d.held \
				and not d.arrived and not d.halting and d.back == Traffic.BACK_NONE and d.daze <= 0.0 \
				and d.stun <= 0.0 and d.nervous_stop_until <= traffic.graph.clock \
				and traffic.graph.e_lanes[d.edge] > 1 and in_brake_view(traffic, d) \
				and absf(d.off - d.off_target) < 0.04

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

	func _cancel(traffic: Traffic, d: Traffic.Driver) -> void:
		_drop(d)
		d.move_retry = traffic.graph.clock + lerpf(1.0, 2.2, d.decision_phase)

	## Call before the drive loop. Resolve a common snapshot in priority, waiting
	## time and generation order, independent of driver array order.
	func step(traffic: Traffic) -> void:
		if traffic._race_traffic_owner == null and traffic.player_on_road:
			_warm(traffic.graph, Vector2(traffic.player_pos.x, traffic.player_pos.z))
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
			if not uses_lane_reservation(traffic, first) or not _eligible(traffic, first):
				continue
			# Cold tables get one warmup frame. Rejected intentions get a staggered retry.
			if not traffic.graph.road_rules_ready(first.edge):
				if _wanted_edge < 0:
					_wanted_edge = first.edge
				continue
			_cancel(traffic, first)
			_admit(traffic, first)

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
		var target := d.move_request_lane
		var start := d.lane - 1 if target < 0 else d.lane + signi(target - d.lane)
		var end := d.lane + 1 if target < 0 else start
		var best := -1
		var best_room := maxf(0.0, d.move_request_room)
		var best_span := Vector2.ZERO
		var best_duration := 0.0
		var can_steer := false
		var lead: float = SIGNAL_LEAD[d.temperament]
		var distance := lerpf(8.0, 12.0, d.decision_phase) if d.move_reason == MoveReason.OBSTACLE else 0.0
		# An already stopped driver needs enough road to steer forward and clear
		# the blocker. Leave a close, infeasible start for reverse recovery in S5d.
		if distance > 0.0:
			var runway := minf(d.move_obstacle_at - d.s, APPROACH_GAP)
			distance = minf(distance, (runway - MIN_BYPASS_GAP) / CLOSE_ARC)
			if distance < 8.0:
				d.move_obstacle_at = INF
				return
		for lane in range(maxi(0, start), mini(graph.e_lanes[e] - 1, end) + 1):
			if lane == d.lane or (d.next_edge >= 0 and not graph.lane_allows(e, lane, d.next_edge)):
				continue
			var target_off := graph.lane_offset(e, lane)
			var duration := _duration(d, absf(d.off - target_off))
			var forecast := maxf(duration, distance / BYPASS_SPEED)
			var horizon := lead + forecast
			var span := _span(graph, d, lead, forecast, distance)
			if not _legal(graph, d, d.lane, lane, span) or traffic._red_gap(d) + d.length * 0.5 <= span.y - d.s:
				continue
			can_steer = true
			if not claims_clear(e, d.lane, lane, span, d):
				continue
			var room := _target_room(traffic, d, lane, horizon, span.y - _nose(d))
			if room <= best_room or not non_lane_clear(traffic, d, target_off, lead, forecast, horizon, true, span.y - _nose(d)):
				continue
			best = lane
			best_room = room
			best_span = span
			best_duration = duration
		if best < 0:
			if not can_steer:
				d.move_obstacle_at = INF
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
		d.move_side = Vector2(d.off, d.off)
		d.move_duration = best_duration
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

	static func _span(graph: LaneGraph, d: Traffic.Driver, lead: float, duration: float, distance: float) -> Vector2:
		var nose := _nose(d)
		var forward := maxf(_civilian_travel(graph, d, lead + duration), _civilian_travel(graph, d, lead) + 8.1)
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
			return
		if d.move_state == Move.DISPLACED:
			return
		if not uses_lane_reservation(traffic, d) or d.daze > 0.0 or d.back != Traffic.BACK_NONE:
			interrupt(traffic, d, true)
			return
		if d.move_state != Move.SIGNAL_AND_CHECK:
			return
		var lead := maxf(0.0, d.move_started_at - graph.clock)
		var duration := maxf(d.move_duration, d.move_distance / BYPASS_SPEED)
		var horizon := lead + duration
		var span := _span(graph, d, lead, duration, d.move_distance)
		if d.next_edge != d.move_next_edge or not _legal(graph, d, d.move_from_lane, d.move_to_lane, span) \
				or traffic._red_gap(d) + d.length * 0.5 <= span.y - d.s:
			d.move_obstacle_at = INF
			_cancel(traffic, d)
			return
		if d.stun > 0.0 or d.held or d.halting or d.arrived \
				or not claims_clear(d.edge, d.move_from_lane, d.move_to_lane, span, d) \
				or _target_room(traffic, d, d.move_to_lane, horizon, span.y - _nose(d)) <= 0.0 \
				or not non_lane_clear(traffic, d, d.move_to_off, lead, duration, horizon, true, span.y - _nose(d)):
			_cancel(traffic, d)
		else:
			d.move_span = span
			if lead == 0.0:
				d.move_state = Move.COMMIT

	## Check the complete body span against the box margins and the graph's lane rules.
	static func _legal(graph: LaneGraph, d: Traffic.Driver, from: int, to: int, span: Vector2) -> bool:
		if in_junction(graph, d.edge, span):
			return false
		var ahead := graph.next_restriction(d.edge, from, span.x)
		if ahead.x <= span.y - span.x and ahead.y == LaneGraph.Restriction.JUNCTION_APPROACH:
			return false
		return graph.lateral_move_allowed(d.edge, from, to, span.x, span.y, vehicle_class(d))

	static func in_junction(graph: LaneGraph, e: int, span: Vector2) -> bool:
		return e < 0 or span.x <= graph.e_s0[e] + JUNCTION_BUFFER or span.y >= graph.e_s1[e] - JUNCTION_BUFFER

	## Target lane lists supply the leader and follower. The second interval includes
	## acceleration from the follower and hard braking from the lead during signalling.
	func _target_room(traffic: Traffic, d: Traffic.Driver, lane: int, horizon: float, front: float) -> float:
		var room := 60.0
		var lane_id := traffic.graph.e_lane0[d.edge] + lane
		for o: Traffic.Driver in traffic._lane_cars[lane_id]:
			if o == d:
				continue
			var delta := o.ls - d.s
			var half := (d.length + o.length) * 0.5 + BODY
			if delta >= 0.0:
				room = minf(room, delta - half)
				if delta < half + front - d.s - _min_travel(o, horizon):
					return 0.0
			else:
				var catch_up := _max_travel(o, horizon) if o.race_accel > 0.0 else _civilian_travel(traffic.graph, o, horizon)
				if -delta < half + maxf(0.0, catch_up - _min_travel(d, horizon)):
					return 0.0
		var graph := traffic.graph
		var off := graph.lane_offset(d.edge, lane)
		for o in traffic.brake_lane_movers:
			if o == d or o.reg == lane_id or o.edge != d.edge or o.in_conn:
				continue
			if _side_conflict(d, o, off, front, horizon, o.s, o.off, o.off_target, false):
				return 0.0
		var opposite := graph.e_reverse[d.edge]
		if opposite >= 0 and mini(d.lane, lane) == 0:
			for o: Traffic.Driver in traffic._lane_cars[graph.e_lane0[opposite]]:
				if o.in_conn or o.ghost:
					continue
				var station := graph.e_len[d.edge] - o.s
				var lat := traffic._lat_at(d.edge, station, Vector2(o.pos.x, o.pos.z))
				if _side_conflict(d, o, graph.lane_offset(d.edge, 0), front, horizon, station, lat, lat + o.off - o.off_target, true):
					return 0.0
		# Racers can be off their registered rail during a pass, including on the
		# reverse edge. This list comes from the traffic snapshot, not a town search.
		for o in traffic._racers_out:
			if o == d or o.reg == lane_id or o.in_conn:
				continue
			var reverse := o.edge == graph.e_reverse[d.edge]
			if o.edge != d.edge and not reverse:
				continue
			var station := graph.e_len[d.edge] - o.s if reverse else o.s
			var lat := traffic._lat_of(o, d.edge) if not reverse else traffic._lat_at(d.edge, station, Vector2(o.pos.x, o.pos.z))
			var target := o.pass_off if o.pass_t > 0.0 and not o.pass_back else o.off_target
			var end := lat + (o.off - target if reverse else target - o.off)
			if _side_conflict(d, o, off, front, horizon, station, lat, end, reverse):
				return 0.0
		return room

	func _side_conflict(d: Traffic.Driver, o: Traffic.Driver, off: float, front: float, horizon: float,
			station: float, lat: float, target: float, reverse: bool) -> bool:
		var width := (d.size.x + o.size.x) * 0.5 + SIDE
		if minf(lat, target) > off + width or maxf(lat, target) < off - width:
			return false
		var length := (d.length + o.length) * 0.5 + BODY
		var travel := _max_travel(o, horizon)
		var rear := station - length - (travel if reverse else 0.0)
		var nose := station + length + (0.0 if reverse else travel)
		return rear <= front and nose >= d.s

	## The owner holds to this longitudinal limit during signalling and crossing.
	## Its free-road pull falls with speed, so use the initial pull and the pace
	## ceiling to bound the plan. Keep the wider envelope for other road users.
	static func _civilian_travel(graph: LaneGraph, d: Traffic.Driver, seconds: float) -> float:
		if d.parked:
			return 0.0
		var desired := d.v_cap if d.v_cap > 0.0 else graph.e_speed[d.edge] * d.speed_factor
		var ratio := minf(d.v / maxf(desired, 0.1), 1.0)
		var pull := Traffic.ACCEL * d.accel_factor * (1.0 - ratio * ratio * ratio * ratio)
		var travel := (d.v + 0.5 * pull * seconds) * seconds
		return minf(travel, maxf(d.v, desired) * seconds)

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
		for i in owner_count:
			var o := owners[i]
			if o == ignore or o.move_edge != e:
				continue
			var s := o.move_span
			if o.move_state == Move.DISPLACED:
				var half := o.length * 0.5 + BODY
				s = Vector2(o.s - half, o.s + half)
			if s.x <= span.y and s.y >= span.x and lanes_conflict(o, from, to):
				return false
		return true

	func lanes_conflict(o: Traffic.Driver, from: int, to: int) -> bool:
		var a := o.move_from_lane if o.move_source_held or o.move_state == Move.RECOVER else o.move_to_lane
		return mini(a, o.move_to_lane) <= maxi(from, to) and maxi(a, o.move_to_lane) >= mini(from, to)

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
			if o == d or o.move_edge != e or o.reg == lane_id or o.move_state < Move.CROSS or o.s <= d.ls:
				continue
			if o.move_side.x >= off + graph.e_lw[e] * 0.5 or o.move_side.y <= off - graph.e_lw[e] * 0.5:
				continue
			var room := o.s - d.ls - (o.length + d.length) * 0.5
			if room < gap:
				best = o
				gap = room
		return best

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
					d.move_retry = traffic.graph.clock + cooldown
					d.move_obstacle_at = INF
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
		if step <= 0.0:
			return 0.0
		var remaining := 1.0 - d.move_progress
		var timed := minf(minf(dt, 0.10) / d.move_duration, remaining)
		var along := minf(step, maxf(0.0, limit - d.s) * timed / remaining)
		var progress := minf(1.0, d.move_progress + minf(timed, along / maxf(8.0, d.move_distance)))
		var off := lerpf(d.move_curve_from, d.off_target, quintic(progress))
		var span := Vector2(d.s - _nose(d), d.s + along + _nose(d))
		var legal := _legal(traffic.graph, d, d.move_from_lane, d.move_to_lane, span)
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
		if not _legal(g, d, d.move_to_lane, d.move_from_lane, span) \
				or not claims_clear(d.edge, d.move_to_lane, d.move_from_lane, span, d) \
				or _target_room(traffic, d, d.move_from_lane, duration, span.y - _nose(d)) <= 0.0 \
				or not non_lane_clear(traffic, d, d.move_from_off, 0.0, duration, duration, true, span.y - _nose(d), false):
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
		var at := g.point_at(d.edge, d.s + along, off)
		var delta := at - Vector2(d.pos.x, d.pos.z)
		if traffic.player_on_road:
			var heading := Vector2(-sin(traffic.player_yaw), -cos(traffic.player_yaw))
			if _step_hits(d, axis, delta, dt, traffic.player_pos, traffic.player_vel, heading,
					Vector2(Traffic.PLAYER_LONG, Traffic.PLAYER_WIDE) * 0.5):
				return false
		for i in _near_count:
			var slot := _near_slots[i]
			if _near_driver[slot] != d and _step_hits(d, axis, delta, dt, _near_at[slot], _near_velocity[slot],
					_near_axis[slot], _near_half[slot]):
				return false
		var base := g.e_lane0[d.edge]
		for lane in range(mini(d.move_from_lane, d.move_to_lane), maxi(d.move_from_lane, d.move_to_lane) + 1):
			for o: Traffic.Driver in traffic._lane_cars[base + lane]:
				if o != d and o.near_occupant < 0 and _step_hits_driver(d, o, axis, delta, dt):
					return false
		var reverse := g.e_reverse[d.edge]
		if reverse >= 0 and mini(d.move_from_lane, d.move_to_lane) == 0:
			for o: Traffic.Driver in traffic._lane_cars[g.e_lane0[reverse]]:
				if _step_hits_driver(d, o, axis, delta, dt):
					return false
		for o in traffic.brake_lane_movers:
			if o != d and o.edge == d.edge and (o.lane < mini(d.move_from_lane, d.move_to_lane) \
					or o.lane > maxi(d.move_from_lane, d.move_to_lane)) and _step_hits_driver(d, o, axis, delta, dt):
				return false
		for o in traffic._racers_out:
			if o != d and _step_hits_driver(d, o, axis, delta, dt):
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

	## Non-lane bodies provide their own pose, size and velocity. A continuous SAT
	## sweep in each time slice catches actors that cross it completely between frames.
	func non_lane_clear(traffic: Traffic, d: Traffic.Driver, to: float, lead: float, duration: float,
			horizon: float, include_player := true, front := INF, source_can_brake := true) -> bool:
		if include_player and traffic.player_on_road:
			var axis := Vector2(-sin(traffic.player_yaw), -cos(traffic.player_yaw))
			var half := Vector2(Traffic.PLAYER_LONG, Traffic.PLAYER_WIDE) * 0.5
			if _crosses(traffic.graph, d, to, lead, duration, horizon, traffic.player_pos, traffic.player_vel,
					axis, half, source_can_brake, front):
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
					_near_axis[slot], _near_half[slot], source_can_brake and actor != null and actor.reg == source, front):
				return false
		return true

	func _crosses(graph: LaneGraph, d: Traffic.Driver, to: float, lead: float, duration: float, horizon: float,
			at: Vector3, velocity: Vector3, axis: Vector2, half: Vector2, source_lead: bool, front: float) -> bool:
		var reach := minf(front - d.s, _max_travel(d, horizon)) + velocity.length() * horizon + d.length + half.length() + 6.0
		if Vector2(at.x - d.pos.x, at.z - d.pos.z).length_squared() > reach * reach:
			return false
		var e := d.edge
		var last_s := minf(front, graph.e_s1[e])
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
			var hi := minf(last_s, d.s + _max_travel(d, next))
			if smooth:
				lo = minf(lo, hi)
			var u0 := clampf((t - lead) / maxf(duration, 0.001), 0.0, 1.0)
			var u1 := clampf((next - lead) / maxf(duration, 0.001), 0.0, 1.0)
			var off0 := lerpf(d.off, to, quintic(u0) if smooth else u0)
			var off1 := lerpf(d.off, to, quintic(u1) if smooth else u1)
			if (off0 - d.off) * toward < side_clear:
				hi = minf(hi, park_limit)
				lo = minf(lo, hi)
			var i := graph.seek(e, lo, d.seg)
			var last := graph.seek(e, hi, i)
			# Split at every centreline knot. On each straight piece, the four offset
			# endpoints bound the lane ribbon even where its width direction rotates.
			for seg in range(i, last + 1):
				var a := maxf(lo, graph.cum[seg])
				var b := minf(hi, graph.cum[seg + 1])
				var from := at + velocity * t
				var till := at + velocity * next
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
				if _overlap_time(rel, Vector2(velocity.x, velocity.z) * (next - t), fwd, axis, box, half, 0.0, 0.0) < INF:
					return true
			t = next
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
			half: Vector2, other_half: Vector2, y0: float, y1: float) -> float:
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
		return enter if enter <= leave else INF

	static func _slab(at: float, delta: float, half: float) -> Vector2:
		if absf(delta) < 0.00001:
			return Vector2(0.0, 1.0) if absf(at) <= half else Vector2(1.0, 0.0)
		var t0 := (-half - at) / delta
		var t1 := (half - at) / delta
		return Vector2(minf(t0, t1), maxf(t0, t1))

	## Only the existing civilian callers participate. Future kinds opt into their own policy.
	static func uses_lane_reservation(traffic: Traffic, d: Traffic.Driver) -> bool:
		return traffic._race_traffic_owner == null and _ordinary_horn_driver(d)

	static func vehicle_class(d: Traffic.Driver) -> LaneGraph.VehicleClass:
		return LaneGraph.VehicleClass.BUS if d.kind == Traffic.Kind.BUS else LaneGraph.VehicleClass.ORDINARY

static func known_kind(kind: int) -> bool:
	return kind == Traffic.Kind.CAR or kind == Traffic.Kind.TAXI or kind == Traffic.Kind.VAN \
			or kind == Traffic.Kind.BUS or kind == Traffic.Kind.POLICE or kind == Traffic.Kind.NODE
