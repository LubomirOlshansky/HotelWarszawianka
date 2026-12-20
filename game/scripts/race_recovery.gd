extends RefCounted
## Competitive stall episodes. Traffic supplies executed cursor travel and owns all motion.

const Traffic := preload("res://scripts/traffic.gd")
const Manners := preload("res://scripts/traffic_manners.gd")

const SAMPLE := 0.2
const SAMPLE_EPS := 0.000001
const NOTICE := 2.0
const REVERSE_AT := 4.0
const RETRY_AT := 7.0
const REVERSE_SPEED := 1.5
const REVERSE_LIMIT := 4.0
const RETRY_INTERVAL := 3.0
const HORIZON := 2.0

var episodes := 0
var age := 0.0
var reverse_used := false
var reversing := false
var back_metres := 0.0
var _squeeze_spot := Vector3.INF
var lane_wait_until := 0.0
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


static func enabled(traffic: Traffic, d: Traffic.Driver) -> bool:
	return traffic.active_recovery and d.crazy == 0 and not d.ghost and Traffic.racing_mode(d)


static func entered_race(d: Traffic.Driver, fresh: bool) -> void:
	if fresh or d.recovery == null:
		if d.recovery != null:
			d.recovery.pause(d)
		d.recovery = new()
		d.squeeze = 0.0
		d.cross_ignore = 0.0
		d.cross_wait = 0.0
		d.shoulder = 0.0
		d.shoulder_t = 0.0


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
	next_retry = RETRY_AT
	lane_wait_until = 0.0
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
	var spans := 5 if hurry else 10
	if _count > spans and _metres - _samples[posmod(_head - spans, _samples.size())] < 1.0:
		episodes += 1
		age = spans * SAMPLE
		_switch_point = d.pos


## Mandatory yields suspend a recovery, including active reverse.
func tick(traffic: Traffic, d: Traffic.Driver, dt: float, desired: float, gap: float,
		lead_v: float, lead: Traffic.Driver, player_gap: float, red: float, rail_or_walk: float,
		cut_wait: bool, crossing: bool, binding_next: bool) -> bool:
	var following := player_gap < INF and player_gap == gap
	var queue := gap <= Traffic.HELD_GAP and (lead_v > 0.15 or (lead != null and (
			lead.tram_gap < INF or lead.manner_stop_reason == Manners.Stop.CONTROL
			or (not lead.in_conn and traffic._red_ahead(lead) <= Traffic.MIN_GAP + 1.0))))
	if d.held or d.arrived or d.stun > 0.0 or d.daze > 0.0 or d.halting or desired <= 0.1 \
			or (red < INF and red <= maxf(gap, Traffic.MIN_GAP + 0.5)) or rail_or_walk < INF \
			or cut_wait or d.cut_pending or (following and d.chase) \
			or (following and traffic._player_queues(d, player_gap)) or queue:
		pause(d)
		return false

	var now := traffic.graph.clock
	_observe(d, now, dt, gap > Traffic.HELD_GAP and d.pass_t <= 0.0)
	if age <= 0.0:
		return false
	if not _honked:
		_honked = Manners.request_recovery_horn(traffic, d)
	if age >= REVERSE_AT and not reverse_used and d.v < 0.5 \
			and gap <= Traffic.HELD_GAP and not d.in_conn and not d.on_cut and settled_in_lane(traffic, d):
		reverse_used = true
		if traffic._room_behind(d).x > 0.0:
			reversing = true
			d.back_v = 0.0
			traffic._line_drop(d)
	if reversing and _reverse_step(traffic, d, dt):
		return true
	# Keep the space just made while the same obstacle still binds the next move.
	if back_metres > 0.0 and age < RETRY_AT and gap <= Traffic.HELD_GAP:
		d.v = 0.0
		d.accel_now = 0.0
		return true
	if age >= next_retry and d.v < 0.5 and gap <= Traffic.HELD_GAP and _retry(traffic, d, dt, crossing, binding_next):
		d.v = 0.0
		d.accel_now = 0.0
		return true
	return d.back == Traffic.BACK_CURVE or d.cut_reversing


## Only driven forward travel can cross a finish during an active recovery.
func blocks_finish(d: Traffic.Driver) -> bool:
	return age > 0.0 and (_metres <= 0.0 or d.back != Traffic.BACK_NONE)


static func settled_in_lane(traffic: Traffic, d: Traffic.Driver) -> bool:
	return d.pass_t <= 0.0 and d.block_t <= 0.0 and d.move_state == Manners.Move.IDLE \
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
func _retry(traffic: Traffic, d: Traffic.Driver, dt: float, crossing: bool, binding_next: bool) -> bool:
	if d.move_state != Manners.Move.IDLE or d.move_request >= 0 or d.pass_t > 0.0:
		return false
	var now := traffic.graph.clock
	if not d.in_conn and not d.on_cut and settled_in_lane(traffic, d):
		if lane_wait_until == 0.0:
			lane_wait_until = now + 0.8
		if now < lane_wait_until and _try_lane(traffic, d):
			return false
	if d.plan == null:
		_retry_physical()
		return false
	if d.in_conn:
		if d.on_cut and d.conn.size() == 4:
			_schedule_retry()
			traffic._retreat_from_cut(d, dt)
			return false
		elif d.next_edge >= 0 and d.conn_end < 0.0:
			_block(traffic, d, d.next_edge)
			if not d.plan.step(d.edge, Traffic.PLAN_SLICE):
				return true
			if d.plan.has_way_from(d.edge, traffic.graph.e_s1[d.edge]) and traffic._curve_back(d, true):
				_schedule_retry()
				return false
		_retry_physical()
	elif (crossing or binding_next) and d.next_edge >= 0 and d.plan.block(PackedInt32Array([d.next_edge])):
		_retry_physical()
		d.plan_edge = -1
		d.wrong_edge = -1
		traffic._way_clear(d)
		traffic.turned_back.emit(d)
		traffic._choose_next(d)
	else:
		_block(traffic, d, d.edge)
		var g := traffic.graph
		var rev := g.e_reverse[d.edge]
		var landing := traffic._back_road(d, rev, false)
		if landing.x >= 0:
			if not d.plan.step(landing.x, Traffic.PLAN_SLICE):
				return true
			var station := traffic._uturn_landing(d) if landing.x == rev else g.e_s1[landing.x] - 0.1
			if d.plan.has_way_from(landing.x, station):
				_schedule_retry()
				traffic._begin_turn_back(d, landing)
				return false
		_retry_physical()
	return false


func _block(traffic: Traffic, d: Traffic.Driver, edge: int) -> void:
	if d.plan.block(PackedInt32Array([edge])):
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


func _try_lane(traffic: Traffic, d: Traffic.Driver) -> bool:
	var g := traffic.graph
	for lane in [d.lane - 1, d.lane + 1]:
		if lane < 0 or lane >= g.e_lanes[d.edge]:
			continue
		var to := g.lane_offset(d.edge, lane)
		if traffic.lateral_occupancy_clear(d, lane, to, HORIZON) and lateral_people_clear(traffic, d, to):
			traffic._lane_moves.request(traffic, d, Manners.MoveReason.BLOCKED, lane, 4.0, 5.0, 0.0)
			return true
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
	if age < REVERSE_AT or d.v >= 0.5 or d.in_conn or d.on_cut:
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
