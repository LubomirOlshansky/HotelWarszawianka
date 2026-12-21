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
## The signal and opposing-lane manoeuvre have their own hooks in S5c and S5d.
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


## Visit a bounded number of slots in rotation. A car entering the registered
## lane becomes a leader immediately through the normal lane look.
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
		if not in_brake_view(traffic, d) or not _can_predict(d):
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
	if not _can_predict(d) or not in_brake_view(traffic, d):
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
		var first := _overlap_time(rel, delta, axis, other_axis, Vector2(d.length, d.size.x) * 0.5,
				Vector2(length, width) * 0.5, other_from.y - from.y, other_to.y - to.y)
		if first <= 1.0 and (first > 0.0 or rel.dot(delta) < 0.0):
			return (i + first) * dt
		from = to
		other_from = other_to
	return INF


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
	if not in_brake_view(traffic, d):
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
