extends RefCounted
## Competitive stall episodes. Traffic supplies executed cursor travel and owns all motion.

const Traffic := preload("res://scripts/traffic.gd")
const Manners := preload("res://scripts/traffic_manners.gd")
const RaceLine := preload("res://scripts/race_line.gd")
const RaceCommit := preload("res://scripts/race_commit.gd")

const SAMPLE := 0.2
const SAMPLE_EPS := 0.000001
const NOTICE := 2.0
const REVERSE_AT := 4.0
const RETRY_AT := 7.0
const REVERSE_SPEED := 1.5
const REVERSE_LIMIT := 4.0
const RETRY_INTERVAL := 3.0
## The ladder gets its own attempts first. A further 36 s stopped is longer
## than a town red phase, with mandatory yields excluded from the wait.
const GRIDLOCK_WAIT := 36.0
const HORIZON := 2.0
const CRAWL_SPEED := 2.0
const RACER_CRAWL_SPEED := 4.0
const CRAWL_LOOK := 3.0
const CRAWL_SAMPLE := 0.25
const CRAWL_MARGIN := 0.08
## How much deeper one sweep sample may slide along a contact, metres: the road bends a little
## under it. Driving into the other body deepens it by the whole CRAWL_SAMPLE.
const SCRAPE_SLACK := 0.01
const CRAWL_TRAFFIC_STEP := 0.05

var episodes := 0
var failed := false
var age := 0.0
var reverse_used := false
var reversing := false
var back_metres := 0.0
var _squeeze_spot := Vector3.INF
var lane_wait_until := 0.0
var notice_at := NOTICE
var reverse_at := REVERSE_AT
var retry_at := RETRY_AT
var short_waits: bool:
	get:
		return retry_at < RETRY_AT
var next_retry := RETRY_AT
var _honked := false
var _free := 0.0
var _forward := 0.0
var _metres := 0.0
var _sample_time := 0.0
var _samples := PackedFloat32Array()
var _head := 0
var _count := 0
var _contacts := PackedFloat64Array()
var _direction := 0
var _switches := 0
var _switch_point := Vector3.ZERO
var _probe_plan
var _probe_exit := -1
var _probe_time := INF
var _directed_probe := false
var _retry_obstacle := Vector2i(-1, 0)
var _lane_tried := false
var _departure_tried := false
var _gridlock_wait := -1.0
var _gridlock_at := Vector3.INF
var _gridlock_lead := 0
var _gridlock_lead_at := Vector3.INF
var _back_still := 0.0
var releasing := false
var waiting_for_control := false


func _init(knot := Traffic.RACE_KNOT_LAST) -> void:
	retry_at = clampf(knot, SAMPLE * 3.0, RETRY_AT)
	reverse_at = retry_at * (REVERSE_AT / RETRY_AT)
	notice_at = retry_at * (NOTICE / RETRY_AT)
	next_retry = retry_at


## A racer with a quick nerve (Kebabulo, `knot` 3 s) keeps the town's own way out of a knot, which
## his race is tuned on: with the ladder he stood nose to nose with a turning car for the whole
## race in most Busy draws (22 Dec 2026).
static func enabled(traffic: Traffic, d: Traffic.Driver) -> bool:
	return traffic.active_recovery and d.crazy == 0 and not d.ghost and Traffic.racing_mode(d) \
			and d.race_knot >= Traffic.RACE_KNOT_LAST


static func competitive(traffic: Traffic, d: Traffic.Driver) -> bool:
	return d != null and enabled(traffic, d)


static func bypass_protected(traffic: Traffic, d: Traffic.Driver) -> bool:
	return competitive(traffic, d) or (traffic.active_recovery and d != null and d.held and d.node != null and not d.ghost)


## A committed connector clears ahead of a rival still on the approach. Its
## normal look at that rival is replaced by a slow sweep of the actual bodies.
static func box_priority(traffic: Traffic, box: Traffic.Driver, approach: Traffic.Driver) -> bool:
	return box.in_conn and not Traffic.racing_mode(box) and box.v <= CRAWL_SPEED \
			and box.move_state < Manners.Move.SIGNAL_AND_CHECK and box.move_reservation < 0 \
			and competitive(traffic, approach) and not approach.in_conn and approach.v < 0.5 \
			and approach.recovery != null and approach.recovery.age >= approach.recovery.notice_at


## Let a town car that's already in the box clear a queue faster when it is
## blocking a short-wait racer. The caller replaces only its crossing look.
static func clearing_box(traffic: Traffic, box: Traffic.Driver, merging: bool) -> bool:
	if not traffic.active_recovery or box.back != Traffic.BACK_NONE or box.v > CRAWL_SPEED \
			or box.move_state >= Manners.Move.SIGNAL_AND_CHECK or box.move_reservation >= 0:
		return false
	var g := traffic.graph
	var in_box := box.in_conn or box.s - g.e_s0[box.edge] <= Traffic.PATH_EXIT
	for r in traffic._racers:
		if r.recovery == null or not r.recovery.short_waits or r.v >= 1.0 \
				or box.pos.distance_squared_to(r.pos) >= Traffic.OUT_NEAR * Traffic.OUT_NEAR:
			continue
		if (in_box or merging) and box.still >= r.race_cross_wait \
				and (box.in_conn or r.next_reg == box.reg or r.reg == box.reg):
			return true
		if r.reg == box.reg and r.ls < box.ls and g.e_lanes[box.edge] == 1 \
				and g.e_s1[box.edge] - box.s <= Traffic.PATH_EXIT and r.still >= RETRY_AT - r.race_cross_wait:
			return true
	return false


## Legacy town gridlock handling can already be active when a rival comes
## into view. Keep the rival's body in the town car's forward look too.
static func rival_in_sweep(traffic: Traffic, d: Traffic.Driver) -> bool:
	if not traffic.active_recovery or d.ghost or d.parked:
		return false
	for r in traffic._racers:
		if competitive(traffic, r) and absf(d.pos.y - r.pos.y) <= Traffic.BODY_LEVEL_GAP \
				and d.pos.distance_squared_to(r.pos) < Traffic.OUT_NEAR * Traffic.OUT_NEAR \
				and traffic._way_gap(d, r, Vector2(-sin(r.yaw), -cos(r.yaw))) < INF:
			return true
	return false


static func controlled_lead(traffic: Traffic, lead: Traffic.Driver) -> bool:
	return lead.tram_gap < INF or lead.manner_stop_reason == Manners.Stop.CONTROL \
			or (not lead.in_conn and traffic._red_ahead(lead) <= Traffic.MIN_GAP + 1.0)


## Follow the cars blocking a stationary queue until one reaches a stop line.
## This includes a car stopped across a connector by a queue on another road.
static func controlled_queue(traffic: Traffic, lead: Traffic.Driver) -> bool:
	var seen := {}
	while lead != null and lead.reg >= 0 and not lead.ghost and not lead.parked and not lead.held \
			and lead.v < 0.5 and not seen.has(lead):
		seen[lead] = true
		if lead.tram_gap <= Traffic.MIN_GAP + 1.0 \
				or (not lead.in_conn and traffic._red_ahead(lead) <= Traffic.MIN_GAP + 1.0):
			return true
		var front: Traffic.Driver = null
		var nearest := Traffic.MIN_GAP + 1.0
		for q: Traffic.Driver in traffic._lane_cars[lead.reg]:
			if q.ls <= lead.ls:
				continue
			var gap := q.ls - lead.ls - (q.length + lead.length) * 0.5
			if gap < nearest:
				nearest = gap
				front = q
		if not lead.in_conn and lead.next_reg >= 0:
			var g := traffic.graph
			var to_landing := g.e_s1[lead.edge] - lead.s + lead.conn_len - g.e_s0[lead.next_edge]
			for q: Traffic.Driver in traffic._lane_cars[lead.next_reg]:
				var distance := to_landing + q.ls
				var gap := distance - (q.length + lead.length) * 0.5
				if q != lead and distance > 0.0 and gap < nearest:
					nearest = gap
					front = q
		if lead.cross_gap < nearest and lead.cross_traffic != 0 and not Traffic.racing_mode(lead):
			front = instance_from_id(lead.cross_traffic) as Traffic.Driver
		lead = front
	return false


func can_crawl(d: Traffic.Driver, crossing: bool) -> bool:
	var wait := minf(reverse_at, d.race_cross_wait) if crossing and d.race_cross_wait < Traffic.RACE_CROSS_WAIT else reverse_at
	var committed_cut := short_waits and d.in_conn
	return (age >= wait or (short_waits and d.held_up >= wait)) \
			and d.v <= crawl_speed() and d.back == Traffic.BACK_NONE \
			and (not d.on_cut or committed_cut) and not d.cut_pending and d.pass_t <= 0.0 and d.move_state < Manners.Move.SIGNAL_AND_CHECK \
			and d.move_reservation < 0


func crawl_speed() -> float:
	return RACER_CRAWL_SPEED if short_waits else CRAWL_SPEED


## A red-light queue can still have an open lane for the same turn.
func wants_lane(d: Traffic.Driver) -> bool:
	return age >= retry_at or (short_waits and d.held_up >= notice_at)


static func queued_at_box(traffic: Traffic, d: Traffic.Driver, lead: Traffic.Driver) -> bool:
	if lead == null or lead.parked or lead.v >= 0.15 or controlled_lead(traffic, lead):
		return false
	var g := traffic.graph
	return d.in_conn or g.e_s1[d.edge] - d.s <= Traffic.PATH_AHEAD or d.s - g.e_s0[d.edge] <= Traffic.PATH_EXIT


## The usual player following gap can extend past a finish on this road.
## At a standstill the rival can close it using the same physical sweep.
static func crawl_to_finish(traffic: Traffic, d: Traffic.Driver) -> bool:
	return not d.chase and not d.in_conn and d.plan != null and d.plan.ends_on(d.edge, d.s) \
			and traffic.player_vel.length_squared() < 0.25


## Use the driver's path, including its current offset, to close up to a queue
## or get past a conservative crossing look. Keep room for each body's next
## step and stop before the first obstructed part of the sweep.
## Reused by `crawl_room` every frame a car crawls, so the sweep allocates nothing.
static var _crawl_near: Array[Traffic.Driver] = []


## A legacy shortcut can cross several occupied lanes before its landing.
## Refuse it from the road while normal routing can still choose another turn.
static func blocked_cut(traffic: Traffic, d: Traffic.Driver) -> bool:
	if d.conn.size() != 4:
		return false
	var base := traffic.graph.e_s1[d.edge] - d.s
	var a := traffic._cut_point(d, base, 0.0)
	var end := d.conn_len + d.length
	var s := 0.0
	while s < end:
		var to := minf(s + Traffic.CROSS_STEP, end)
		var b := traffic._cut_point(d, base, to)
		var axis := a.direction_to(b)
		var mid := (a + b) * 0.5
		var height := lerpf(d.conn_y0, d.conn_y1, minf(to / d.conn_len, 1.0))
		for q in traffic.drivers():
			if q == d or q.ghost or q.v > CRAWL_SPEED or absf(q.pos.y - height) > Traffic.BODY_LEVEL_GAP:
				continue
			var rel := Vector2(q.pos.x, q.pos.z) - mid
			if rel.length_squared() <= 100.0 and Traffic._sat(axis, d.length + a.distance_to(b),
					d.size.x, Vector2(-sin(q.yaw), -cos(q.yaw)), q.length, q.size.x, rel):
				return true
		s = to
		a = b
	return false


static func crawl_room(traffic: Traffic, d: Traffic.Driver, dt: float, yield_box := false, allow_separation := false) -> float:
	var here := Vector2(d.pos.x, d.pos.z)
	var nearby := _crawl_near
	nearby.clear()
	var look_time := maxf(dt, CRAWL_TRAFFIC_STEP)
	for q in traffic.drivers():
		if q == d or q.ghost or absf(d.pos.y - q.pos.y) > Traffic.BODY_LEVEL_GAP:
			continue
		var rel := Vector2(q.pos.x, q.pos.z) - here
		var reach := CRAWL_LOOK + (d.length + q.length) * 0.5 + 1.0 + q.v * maxf(look_time, 0.1)
		if rel.length_squared() > reach * reach:
			continue
		if yield_box and q.in_conn and not d.in_conn and q.v < 0.5 \
				and (not allow_separation or d.s - traffic.graph.e_s0[d.edge] > Traffic.PATH_EXIT) \
				and traffic._way_gap(q, d, Vector2(-sin(d.yaw), -cos(d.yaw))) <= Traffic.MIN_GAP:
			return 0.0
		nearby.append(q)
	var player_near := traffic._player_on_level(d) and here.distance_squared_to(
			Vector2(traffic.player_pos.x, traffic.player_pos.z)) < 144.0
	var offset := here - traffic._way_at(d, 0.0)
	var prev := here
	var axis := Vector2(-sin(d.yaw), -cos(d.yaw))
	var d_half := Vector2(d.length, d.size.x) * 0.5
	var room := 0.0
	while room < CRAWL_LOOK:
		var next := room + CRAWL_SAMPLE
		var at := traffic._way_at(d, next) + offset
		var step := at - prev
		var forward := step.normalized() if step != Vector2.ZERO else axis
		# Enclose the body while its nose turns between samples.
		var turning := axis.distance_to(forward) * d_half.length()
		var half := d_half + Vector2.ONE * (CRAWL_MARGIN + turning)
		var sweep_axis := forward
		var sharp_start := allow_separation and room == 0.0 and d.move_state < Manners.Move.SIGNAL_AND_CHECK \
				and absf(axis.angle_to(forward)) > deg_to_rad(20.0)
		if sharp_start:
			# A stopped body at a lane seam turns only partway on its first
			# frame. Sweep that turn and recheck from the new pose next frame.
			var turn := axis.angle_to(forward) * Traffic.POSE_TURN_BLEND
			forward = axis.rotated(turn)
			sweep_axis = axis.rotated(turn * 0.5)
			half = d_half + Vector2(d_half.y, d_half.x) * sin(absf(turn) * 0.5) + Vector2.ONE * CRAWL_MARGIN
		for q in nearby:
			var q_axis := Vector2(-sin(q.yaw), -cos(q.yaw))
			var travel := (q.v - q.back_v) * look_time
			var rel := Vector2(q.pos.x, q.pos.z) + q_axis * travel * 0.5 - prev
			var occupied := Vector2(q.length + absf(travel), q.size.x) * 0.5
			if Manners.LaneMoves._overlap_time(rel, -step, sweep_axis, q_axis, half, occupied, 0.0, 0.0) < INF:
				if not allow_separation or not _separating(rel, step, axis, forward, q_axis, d_half, occupied):
					return room
		if player_near:
			var p_axis := Vector2(-sin(traffic.player_yaw), -cos(traffic.player_yaw))
			var motion := Vector2(traffic.player_vel.x, traffic.player_vel.z) * look_time
			var rel := Vector2(traffic.player_pos.x, traffic.player_pos.z) + motion * 0.5 - prev
			var occupied := Vector2(Traffic.PLAYER_LONG + absf(motion.dot(p_axis)),
					Traffic.PLAYER_WIDE + absf(motion.cross(p_axis))) * 0.5
			if Manners.LaneMoves._overlap_time(rel, -step, sweep_axis, p_axis, half, occupied, 0.0, 0.0) < INF:
				return room
		if sharp_start:
			return next
		room = next
		prev = at
		axis = forward
	return room


## The turning margin can reach a car that's beside or behind this one.
## When bodies are already touching, use the shallowest contact axis to
## move them apart rather than keeping both cars pinned at the contact.
## Bodies already inside each other (a town car ran its nose into this one's side) may
## also slide along the contact, as long as the overlap gets no deeper: no step opens the
## shallowest axis there, and both cars would stand until the race ends.
static func _separating(rel: Vector2, step: Vector2, before: Vector2, after: Vector2,
		other: Vector2, half: Vector2, occupied: Vector2) -> bool:
	var closest := -INF
	var closest_after := -INF
	var separating := false
	for axis: Vector2 in [before, RaceLine.right(before), other, RaceLine.right(other)]:
		var side := signf(rel.dot(axis))
		var q_span := occupied.x * absf(other.dot(axis)) + occupied.y * absf(other.cross(axis))
		var start := side * rel.dot(axis) - q_span - half.x * absf(before.dot(axis)) - half.y * absf(before.cross(axis))
		var end := side * (rel - step).dot(axis) - q_span - half.x * absf(after.dot(axis)) - half.y * absf(after.cross(axis))
		closest_after = maxf(closest_after, end)
		if start > closest:
			closest = start
			separating = end > start and side * step.dot(axis) < 0.0
	return separating or (closest < 0.0 and closest_after >= closest - SCRAPE_SLACK)


## A boundary turn-back that cannot reverse retries from its current road. The
## usual connector and gap checks own the approach once a forward route exists.
func resume_turn_back(traffic: Traffic, d: Traffic.Driver) -> void:
	if d.edge_wait < Traffic.EDGE_TURN_WAIT + RETRY_INTERVAL or d.back_v > 0.15 \
			or d.held or d.arrived or d.stun > 0.0 or d.daze > 0.0 \
			or traffic.graph.e_shut[d.edge] < INF or d.plan == null:
		return
	var ahead := d.next_edge if d.in_conn else d.edge
	if ahead < 0 or (d.in_conn and d.back != Traffic.BACK_CURVE):
		return  # U-turns already reverse along their arc when obstructed.
	var station := traffic.graph.e_s0[ahead] if d.in_conn else d.s
	if not d.plan.step(ahead, Traffic.PLAN_SLICE) or not d.plan.has_way_from(ahead, station):
		return
	var back := d.back
	d.back = Traffic.BACK_NONE
	if not d.in_conn:
		d.plan_edge = -1
		d.wrong_edge = -1
		traffic._way_clear(d)
		traffic._choose_next(d)
		if d.next_edge < 0 and not d.plan.ends_on(d.edge, d.s):
			d.back = back
			return
	d.back_v = 0.0
	d.back_wait = 0.0
	d.edge_wait = -1.0
	d.edge_failed = false
	_retry_physical()


static func entered_race(d: Traffic.Driver, fresh: bool) -> void:
	if fresh or d.recovery == null:
		if d.recovery != null:
			d.recovery.pause(d)
		d.recovery = new(d.race_knot)
		d.squeeze = 0.0
		d.cross_ignore = 0.0
		d.cross_wait = 0.0
		d.shoulder = 0.0
		d.shoulder_t = 0.0


func gridlock_release_done() -> void:
	_clear_episode()
	releasing = false


func stalled_turn_back(dt: float, moved: bool) -> bool:
	_back_still = 0.0 if moved else _back_still + dt
	if _back_still >= Traffic.BACK_GIVE_UP:
		refused_turn_back()
	return not moved and _gridlock_wait >= 0.0


func refused_turn_back() -> void:
	_gridlock_wait = maxf(_gridlock_wait, 0.0)


## Only a stopped, physically blocked rival with an exhausted ladder can
## request the same release that town traffic uses.
func gridlocked(traffic: Traffic, d: Traffic.Driver, dt: float, gap: float, lead_v: float,
		lead: Traffic.Driver, player_gap: float, red: float, people: float, cut_wait: bool,
		crossing := false) -> bool:
	if _gridlock_wait < 0.0:
		return false
	if d.run_red and not d.in_conn:
		red = traffic._red_gap(d) - 0.5
	if d.pos.distance_squared_to(_gridlock_at) > 1.0:
		_gridlock_at = d.pos
		_gridlock_wait = 0.0
	var following := player_gap < INF and player_gap == gap
	if following or lead != null:
		var id := -1 if following else lead.get_instance_id()
		var at := traffic.player_pos if following else lead.pos
		if id != _gridlock_lead:
			_gridlock_lead = id
			_gridlock_lead_at = at
		elif at.distance_squared_to(_gridlock_lead_at) > 1.0:
			_gridlock_lead_at = at
			# A lane leader that moves on is the queue advancing. A car crossing the
			# rival's way that creeps through a knot is not: the rival's own gap is
			# the progress measure there (gap > HELD_GAP below stops the count).
			if not crossing:
				_gridlock_wait = 0.0
	if d.held or d.arrived or d.halting or d.stun > 0.0 or d.daze > 0.0 \
			or d.pass_t > 0.0 or d.move_state >= Manners.Move.SIGNAL_AND_CHECK or d.move_request >= 0 \
			or waiting_for_control or (lead != null and controlled_lead(traffic, lead)) \
			or (red < INF and red <= maxf(gap, Traffic.MIN_GAP + 0.5)) or people < INF or cut_wait \
			or (following and traffic._player_queues(d, player_gap)):
		_gridlock_wait = 0.0
		return false
	# Retries can rock back and forth within the gap. Still require a stopped
	# car with a binding obstacle on the frame that starts the release.
	if d.cut_pending or _probe_exit >= 0 or reversing or d.v >= 0.3 or d.back_v >= 0.15 \
			or gap > Traffic.HELD_GAP or (lead == null and not following) \
			or lead_v > 0.15 or (lead != null and maxf(lead.v, lead.back_v) > 0.15) \
			or (following and traffic.player_vel.length_squared() > 0.15 * 0.15):
		return false
	_gridlock_wait += dt
	return _gridlock_wait >= GRIDLOCK_WAIT


func record_contact(now: float) -> void:
	if not _contacts.is_empty() and now - _contacts[-1] < 0.25:
		return
	if _contacts.size() == 3:
		_contacts.remove_at(0)
	_contacts.append(now)


## Cursor metres already executed this frame, including movement through a connector.
func travel(d: Traffic.Driver, metres: float) -> void:
	if absf(metres) <= 0.0001:
		return
	_back_still = 0.0
	if metres > 0.0:
		_metres += metres
		if age > 0.0:
			_forward += metres
	if _direction == 0 or d.pos.distance_squared_to(_switch_point) > 16.0:
		_switches = 0
		_switch_point = d.pos
	var direction := 1 if metres > 0.0 else -1
	if _direction != 0 and _direction != direction:
		_switches += 1
	_direction = direction


func pause(d: Traffic.Driver) -> void:
	_cancel_departure_probe()
	if reversing:
		d.back_v = 0.0
		reversing = false
	_clear_samples()
	_free = 0.0


func _clear_samples() -> void:
	_head = 0
	_count = 0
	_sample_time = 0.0
	_metres = 0.0


func _clear_episode() -> void:
	age = 0.0
	_forward = 0.0
	_free = 0.0
	_honked = false
	_squeeze_spot = Vector3.INF
	reverse_used = false
	back_metres = 0.0
	next_retry = retry_at
	lane_wait_until = 0.0
	_retry_obstacle = Vector2i(-1, 0)
	_lane_tried = false
	_departure_tried = false
	_gridlock_wait = -1.0
	_gridlock_at = Vector3.INF
	_gridlock_lead = 0
	_gridlock_lead_at = Vector3.INF
	_back_still = 0.0
	_contacts.clear()
	_switches = 0
	_direction = 0
	_clear_samples()


func _observe(d: Traffic.Driver, now: float, dt: float, free: bool) -> void:
	if age > 0.0:
		_free = _free + dt if free and _metres > 0.0 else 0.0
		if _forward >= 5.0 or _free >= 3.0:
			_clear_episode()
		else:
			age += dt
		_metres = 0.0
		return
	if _samples.is_empty():
		_samples.resize(11)
	if _count == 0:
		_samples[0] = _metres
		_count = 1
	_sample_time += dt
	if _sample_time < SAMPLE - SAMPLE_EPS:
		return
	_sample_time = maxf(_sample_time - SAMPLE, 0.0)
	_head = (_head + 1) % _samples.size()
	_samples[_head] = _metres
	_count = mini(_count + 1, _samples.size())
	var hurry := (_contacts.size() == 3 and now - _contacts[0] <= NOTICE) or _switches >= 2
	var spans := roundi(notice_at / SAMPLE * (0.5 if hurry else 1.0))
	if _count > spans and _metres - _samples[posmod(_head - spans, _samples.size())] < 1.0:
		episodes += 1
		age = spans * SAMPLE
		_switch_point = d.pos


## Mandatory yields suspend a recovery, including active reverse.
func tick(traffic: Traffic, d: Traffic.Driver, dt: float, desired: float, gap: float,
		lead_v: float, lead: Traffic.Driver, player_gap: float, red: float, rail_or_walk: float,
		cut_wait: bool, departure: bool, obstacle: int, creeping := false) -> bool:
	var following := player_gap < INF and player_gap == gap
	var queue := gap <= Traffic.HELD_GAP and (waiting_for_control or lead_v > 0.15 or (lead != null and controlled_lead(traffic, lead)))
	if short_waits and queue and lead != null and lead.v < CRAWL_SPEED and wants_lane(d) \
			and not d.held and d.stun <= 0.0 and d.daze <= 0.0 and rail_or_walk == INF and not cut_wait \
			and not d.in_conn and not d.cut_pending and d.pass_t <= 0.0 and settled_in_lane(traffic, d):
		_try_lane(traffic, d)
	if d.held or d.arrived or d.stun > 0.0 or d.daze > 0.0 or d.halting or desired <= 0.1 \
			or (red < INF and red <= maxf(gap, Traffic.MIN_GAP + 0.5)) or rail_or_walk < INF \
			or cut_wait or d.cut_pending or (following and d.chase) \
			or (following and traffic._player_queues(d, player_gap)) or queue:
		pause(d)
		return false

	if _probe_exit >= 0:
		if (departure or d.in_conn) and _retry_obstacle == Vector2i(d.edge, obstacle) \
				and _probe_plan == d.plan and _probe_exit == d.next_edge:
			if not d.plan.step(d.edge, Traffic.PLAN_SLICE):
				return true
			var station := traffic.graph.e_s1[d.edge] if d.in_conn else d.s
			var retreat := d.cu / Traffic.BACK_TURN if d.in_conn else 0.0
			if d.plan.detour_beats_wait(_probe_exit, d.edge, station, _probe_time, retreat):
				var accepted := false
				if d.in_conn:
					accepted = traffic._curve_back(d, true)
				else:
					if _directed_probe:
						d.plan.block_movement(d.edge, _probe_exit)
					d.plan_edge = -1
					d.wrong_edge = -1
					d.way_rolled = true
					traffic._way_clear(d)
					traffic._choose_next(d)
					accepted = d.next_edge >= 0 and d.next_edge != _probe_exit
				if accepted:
					_probe_plan = null
					_probe_exit = -1
					if not _directed_probe or not d.in_conn:
						traffic.turned_back.emit(d)
					return true
			if d.in_conn:
				refused_turn_back()
		_cancel_departure_probe()
	var now := traffic.graph.clock
	_observe(d, now, dt, gap > Traffic.HELD_GAP and d.pass_t <= 0.0)
	if age <= 0.0:
		return false
	if not _honked:
		_honked = Manners.request_recovery_horn(traffic, d)
	if creeping and not reversing:
		return false
	var reverse_for_space := not short_waits or lead == null or lead.parked
	if reverse_for_space and age >= reverse_at and not reverse_used and d.v < 0.5 \
			and gap <= Traffic.HELD_GAP and not d.in_conn and not d.on_cut and settled_in_lane(traffic, d):
		# The only lane of a one-way street is blocked by the stopped player. The
		# short reverse cannot open a passing lane, so look for the full back-out now.
		# _retry still needs a viable landing, and the back-out sweeps the road as it drives.
		if d.commit != null and following and not departure and traffic.player_vel.length_squared() < 0.01 \
				and traffic.graph.e_lanes[d.edge] == 1 and traffic.graph.e_reverse[d.edge] < 0 \
				and traffic._room_behind(d).x >= REVERSE_LIMIT \
				and age < next_retry and _retry(traffic, d, dt, false, Vector2i(d.edge, obstacle), lead):
			d.v = 0.0
			d.accel_now = 0.0
			return true
		reverse_used = true
		if traffic._room_behind(d).x > 0.0:
			reversing = true
			d.back_v = 0.0
			traffic._line_drop(d)
	if reversing and _reverse_step(traffic, d, dt):
		return true
	# Keep the space just made while the same obstacle still binds the next move.
	if back_metres > 0.0 and age < retry_at and gap <= Traffic.HELD_GAP:
		d.v = 0.0
		d.accel_now = 0.0
		return true
	var wait_to_retreat := short_waits and d.in_conn and age < RETRY_AT
	if age >= next_retry and not wait_to_retreat and d.v < 0.5 and gap <= Traffic.HELD_GAP \
			and _retry(traffic, d, dt, departure, Vector2i(d.edge, obstacle), lead):
		d.v = 0.0
		d.accel_now = 0.0
		return true
	return d.back == Traffic.BACK_CURVE or d.cut_reversing


## Only driven forward travel can cross a finish during an active recovery.
func blocks_finish(d: Traffic.Driver) -> bool:
	return age > 0.0 and (_metres <= 0.0 or d.back != Traffic.BACK_NONE)


static func settled_in_lane(traffic: Traffic, d: Traffic.Driver) -> bool:
	return d.pass_t <= 0.0 and d.block_t <= 0.0 and d.move_state < Manners.Move.SIGNAL_AND_CHECK \
			and d.move_request < 0 and absf(d.off - traffic.graph.lane_offset(d.edge, d.lane)) < 0.04 \
			and absf(traffic._lat_at(d.edge, d.s, Vector2(d.pos.x, d.pos.z)) - d.off) < 0.12


func _reverse_step(traffic: Traffic, d: Traffic.Driver, dt: float) -> bool:
	if d.in_conn or d.on_cut or not settled_in_lane(traffic, d):
		pause(d)
		return false
	var before := d.pos
	var station := d.s
	var to := minf(d.s, traffic.graph.e_s0[d.edge] + d.length * 0.5)
	d.v = 0.0
	var stuck := traffic._back_along(d, dt, to, 0.0, REVERSE_LIMIT - back_metres)
	if stuck == 0:
		traffic._place(d)
		back_metres += before.distance_to(d.pos)
		travel(d, d.s - station)
	if stuck != 0 or back_metres >= REVERSE_LIMIT - 0.001:
		d.back_v = 0.0
		reversing = false
	return stuck == 0


## Reuses S5's request, clearance and centre-crossing commit. The pending window
## lets cold road rules warm and a competing claim resolve before requesting a route.
## While a route slice is pending, hold the space the short reverse just made.
func _retry(traffic: Traffic, d: Traffic.Driver, dt: float, departure: bool, obstacle: Vector2i, lead: Traffic.Driver) -> bool:
	if d.move_state >= Manners.Move.SIGNAL_AND_CHECK or d.move_request >= 0 or d.pass_t > 0.0:
		return false
	if _retry_obstacle != obstacle:
		_retry_obstacle = obstacle
		_lane_tried = false
		_departure_tried = false
	var now := traffic.graph.clock
	if not _lane_tried and not d.in_conn and (not d.on_cut or short_waits) and settled_in_lane(traffic, d):
		if lane_wait_until == 0.0:
			lane_wait_until = now + 0.8
		if now < lane_wait_until and _try_lane(traffic, d):
			_lane_tried = true
			_schedule_retry()
			return false
	if short_waits and lead != null and not lead.parked and (d.in_conn or not departure):
		_schedule_retry()
		return false
	if d.plan == null:
		refused_turn_back()
		_retry_physical()
		return false
	if d.in_conn:
		if d.on_cut and d.conn.size() == 4:
			_schedule_retry()
			traffic._retreat_from_cut(d, dt)
			return false
		if not _departure_tried and d.next_edge >= 0 and d.conn_end < 0.0:
			return _start_departure_probe(traffic, d, traffic.graph.e_s1[d.edge])
		refused_turn_back()
		_retry_physical()
	elif departure and not _departure_tried:
		if d.next_edge >= 0 and _has_other_departure(traffic, d):
			return _start_departure_probe(traffic, d, d.s)
		_departure_tried = true
		_retry_physical()
	elif d.finish_zone.z <= 0.0 or not d.plan.ends_on(d.edge, d.s):
		var g := traffic.graph
		var rev := g.e_reverse[d.edge]
		var wall := lead != null and lead.parked and traffic._walled(d.edge, lead.ls)
		_block(traffic, d, d.edge, wall)
		if d.commit != null and rev < 0 and traffic._room_behind(d).x <= 0.1:
			# A box on a one-way street can open forward before the queue
			# behind moves. Keep the observation and retry without entering reverse.
			refused_turn_back()
			_honked = false
			_schedule_retry()
			return false
		var landing := traffic._back_road(d, rev, false)
		if landing.x >= 0:
			if not d.plan.step(landing.x, Traffic.PLAN_SLICE):
				return true
			var station := traffic._uturn_landing(d) if landing.x == rev else g.e_s1[landing.x] - 0.1
			if d.plan.has_way_from(landing.x, station):
				_schedule_retry()
				traffic._begin_turn_back(d, landing)
				return false
		_lane_tried = false
		refused_turn_back()
		_retry_physical()
	else:
		refused_turn_back()
		_retry_physical()
	return false


func _start_departure_probe(traffic: Traffic, d: Traffic.Driver, station: float) -> bool:
	if not d.plan.step(d.edge, Traffic.PLAN_SLICE):
		return true
	_departure_tried = true
	_retry_physical()
	_probe_time = RaceCommit.wait_time(d, station)
	_directed_probe = d.commit != null
	var blocked: bool = d.plan.probe_movement(d.edge, d.next_edge) if _directed_probe \
			else d.plan.block(PackedInt32Array([d.next_edge]))
	if not blocked:
		if d.in_conn:
			refused_turn_back()
		return false
	_probe_plan = d.plan
	_probe_exit = d.next_edge
	return true


func _has_other_departure(traffic: Traffic, d: Traffic.Driver) -> bool:
	var g := traffic.graph
	for f: int in g.node_out[g.e_b[d.edge]]:
		if f != d.next_edge and g.e_shut[f] == INF and not d.edge_exits.has(f) and d.plan.movement_open(d.edge, f):
			return true
	return false


func _cancel_departure_probe() -> void:
	if _probe_exit >= 0:
		if _directed_probe:
			_probe_plan.cancel_movement_probe()
		else:
			_probe_plan.reopen(_probe_exit)
		_probe_plan = null
		_probe_exit = -1


func _block(traffic: Traffic, d: Traffic.Driver, edge: int, parked_wall := false) -> void:
	if d.plan.block(PackedInt32Array([edge]), parked_wall):
		traffic.turned_back.emit(d)


## With nowhere to turn back to, keep the episode and try the physical steps again.
## The shared horn cooldown and every per-step clearance check still apply.
func _retry_physical() -> void:
	_schedule_retry()
	_honked = false
	reverse_used = false
	back_metres = 0.0


func _schedule_retry() -> void:
	lane_wait_until = 0.0
	next_retry = age + RETRY_INTERVAL


## BLOCKED, not OBSTACLE: a bypass wants 7 m in front, and a rival can stand closer than that.
func _try_lane(traffic: Traffic, d: Traffic.Driver) -> bool:
	var g := traffic.graph
	for lane in [d.lane - 1, d.lane + 1]:
		if lane < 0 or lane >= g.e_lanes[d.edge]:
			continue
		var to := g.lane_offset(d.edge, lane)
		if traffic.lateral_occupancy_clear(d, lane, to, HORIZON) and lateral_people_clear(traffic, d, to):
			return traffic._lane_moves.request(traffic, d, Manners.MoveReason.BLOCKED, lane, 4.0)
	return false


static func lateral_people_clear(traffic: Traffic, d: Traffic.Driver, to: float) -> bool:
	if d.tram_gap < INF:
		return false
	var target := traffic.graph.point_at(d.edge, d.s, to)
	if traffic.trams != null and traffic._tram_at_spawn(target, d.pos.y):
		return false
	if traffic.walker_index.is_empty():
		return true
	var here := Vector2(d.pos.x, d.pos.z)
	return traffic.walker_index.first_hit(here, target, d.pos.y, d.pos.y, Vector2(d.length, d.size.x).length() * 0.5 + 0.5) == INF


## An abandoned pass can end only when its original lane can take the car again.
func can_end_pass(traffic: Traffic, d: Traffic.Driver) -> bool:
	if age < reverse_at or d.v >= 0.5 or d.in_conn or d.on_cut:
		return false
	var to := traffic.graph.lane_offset(d.edge, d.lane)
	var lat := traffic._lat_at(d.edge, d.s, Vector2(d.pos.x, d.pos.z))
	return is_equal_approx(to, traffic._side_room(d, lat, to)) \
			and traffic.lateral_occupancy_clear(d, d.lane, to, HORIZON) \
			and lateral_people_clear(traffic, d, to)


## Restrict the actual ground step even where the lane's offset or slope changes its length.
static func limit_reverse(traffic: Traffic, d: Traffic.Driver, dt: float, step: float, room: float) -> float:
	var limit := minf(REVERSE_SPEED * dt, room)
	var target := traffic._reverse_point(d, step)
	var travel := d.pos.distance_to(target)
	if travel > limit:
		# Search the small final step in station metres, using the actual offset pose.
		var lo := 0.0
		var hi := step
		for i in 12:
			var mid := (lo + hi) * 0.5
			if d.pos.distance_to(traffic._reverse_point(d, mid)) <= limit:
				lo = mid
			else:
				hi = mid
		step = lo
		target = traffic._reverse_point(d, step)
	d.back_v = minf(d.back_v, REVERSE_SPEED)
	if not traffic._lane_moves.reverse_clear(traffic, d, target, dt):
		return 0.0
	if traffic.trams != null and traffic.trams.overlaps_car_box(
			Transform3D(Basis(Vector3.UP, d.yaw), target + Vector3.UP * d.size.y * 0.5), d.size + Vector3(0.0, 0.0, 1.0)):
		return 0.0
	return step


## R0a uses the camera bounds grown by the whole footprint, also at the threatened spot.
func allow_squeeze(traffic: Traffic, d: Traffic.Driver, ahead: float) -> bool:
	# WORKAROUND(arch): allow the legacy squeeze only outside camera bounds after 30 s. TD-52.
	if age < 30.0 or d.in_conn or d.on_cut or not is_finite(ahead) or traffic._view.size == Vector2.ZERO:
		return false
	var reach := maxf(ahead, 0.0) + d.length
	var station := d.s + reach
	if station > traffic.graph.e_s1[d.edge]:
		return false
	var spot := traffic._way_at(d, reach)
	var at := Vector3(spot.x, traffic.graph.height(d.edge, station), spot.y)
	if traffic._edge_on_screen(d, d.pos) or traffic._edge_on_screen(d, at):
		return false
	_squeeze_spot = at
	return true


func check_bypass(traffic: Traffic, d: Traffic.Driver) -> void:
	if d.squeeze > 0.0 and (d.in_conn or _squeeze_spot == Vector3.INF or traffic._edge_on_screen(d, d.pos) \
			or traffic._edge_on_screen(d, _squeeze_spot)):
		d.squeeze = 0.0
