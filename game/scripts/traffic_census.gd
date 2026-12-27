extends RefCounted
## T0, owned by the debug harness. Sample occupancy at 2 Hz and count discrete events at source.

const Traffic := preload("res://scripts/traffic.gd")
const Manners := preload("res://scripts/traffic_manners.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Pedestrians := preload("res://scripts/pedestrians.gd")
const Trams := preload("res://scripts/trams.gd")
const Sfx := preload("res://scripts/sfx.gd")
const SAMPLE_SECONDS := 0.5
const WINDOW_SECONDS := 60.0
const EPS := 0.00001

signal window_ready(row: Dictionary)

var _traffic: Traffic
var _walkers: Pedestrians
var _trams: Trams
var _elapsed := 0.0
var _moving := 0.0
var _window := 1
var _samples := 0
var _speed := PackedFloat32Array()
var _seen: Dictionary[int, bool] = {}
var _stopped: Dictionary[int, bool] = {}
var _held_trams: Dictionary[Trams.Tram, bool] = {}
var _lane_changes := 0
var _eligible_multilane_samples := 0
var _completed_moves := 0
var _completed_changes := 0
var _in_view_changes := 0
var _in_view_passes := 0
var _player_move_contacts: Dictionary[int, float] = {}
var _reversals := 0
var _overtake_events := PackedInt32Array([0, 0, 0, 0, 0])
var _overtake_brakes := 0
var _overtake_funnel := PackedInt32Array()
var _overtake_look_details := Vector4i.ZERO
var _overtake_road_rejections: Dictionary[String, int] = {}
var _overtake_sweep_rejections: Array[Dictionary] = []
var _moving_leads: Dictionary[Traffic.Driver, Vector3] = {}
var _last_moves: Dictionary[Traffic.Driver, Array] = {}
var _last_move_starts: Dictionary[Traffic.Driver, float] = {}
var _last_overtake_brake: Dictionary[Traffic.Driver, Array] = {}
var _siren_lane_changes := 0
var _box_changes := 0
var _move_starts := 0
var _signal_leads := PackedFloat32Array()
var _junction_moves: Dictionary[int, float] = {}
var _stationary_slides: Dictionary[int, float] = {}
var _horns := 0
var _horns_by_reason: Dictionary[int, Vector3i] = {}
var _walkers_on_road := 0
var _brake_samples := 0
var _hard_brakes := 0
var _hard_braking: Dictionary[Traffic.Driver, int] = {}
var _conflicting_gaps := 0
var _stale_reservations := 0
var _protected_moves := 0
var _route_rerolls_at_start := 0
var _stale_at_start := 0
var _seams_at_start := 0

## One entry per occurrence and generation. Unfinished approaches remain in the
## denominator, including any queue held until the incident clears.
var _scene_runs := {}
var _scene_glances := {}
var _scene_min_pace := 1.0
var _scene_overlaps := {}
var _scene_incursions := {}
var _scene_follower_brakes := {}
var _scene_emergences := 0
var _scene_releases := 0


func _init(traffic: Traffic, walkers: Pedestrians = null, trams: Trams = null) -> void:
	_traffic = traffic
	_walkers = walkers
	_trams = trams
	_route_rerolls_at_start = traffic.route_rerolls_from_lane_change
	_stale_at_start = traffic._lane_moves.stale_records
	_seams_at_start = traffic._lane_moves.seam_crossings
	_overtake_funnel.resize(Manners.OvertakeStage.size())


func advance(dt: float) -> void:
	_sample_scene()
	_elapsed += dt
	_check_player_contact()
	var vel := _traffic.player_vel
	if vel.x * vel.x + vel.z * vel.z > (3.0 / 3.6) ** 2:
		_moving += dt
	while _elapsed + EPS >= (_samples + 1) * SAMPLE_SECONDS:
		_samples += 1
		_sample()
		if _samples * SAMPLE_SECONDS == _window * WINDOW_SECONDS:
			_emit_window(WINDOW_SECONDS)


func finish() -> void:
	var remainder := _elapsed - (_window - 1) * WINDOW_SECONDS
	if remainder > EPS:
		_emit_window(remainder)


func lane_changed(d: Traffic.Driver, siren: bool) -> void:
	if not _town(d) or not _in_view(d.pos, d.size.y):
		return
	_seen[d.generation] = true
	if siren:
		_siren_lane_changes += 1
	else:
		_lane_changes += 1
	# The box includes the connector and the first metres of the road it enters.
	if d.in_conn or d.s - _traffic.graph.e_s0[d.edge] < Traffic.PATH_EXIT:
		_box_changes += 1


## Observe the first actual lateral step, including moves that never cross the centreline.
func move_started(d: Traffic.Driver) -> void:
	_last_move_starts[d] = _traffic.graph.clock
	if not _in_view(d.pos, d.size.y):
		return
	_move_starts += 1
	var lead := _traffic.graph.clock - d.move_signalled_at
	if lead > EPS and d.indicator != Traffic.Indicator.OFF:
		_signal_leads.append(lead)


## Measure actual lateral travel. One manoeuvre can contribute at most once per window.
func move_step(d: Traffic.Driver, along: float, off: float) -> void:
	if absf(off - d.off) <= EPS:
		return
	if along <= EPS:
		_stationary_slides[d.generation] = d.move_signalled_at
	var half := Manners.LaneMoves._nose(d)
	var g := _traffic.graph
	var pad := 0.0 if Manners.LaneMoves.town_approach(d) else Manners.LaneMoves.JUNCTION_BUFFER
	if d.in_conn or (d.move_before.x < 0 and d.s - half <= g.e_s0[d.edge] + pad) \
			or (d.move_after.x < 0 and d.s + along + half >= g.e_s1[d.edge] - pad):
		_junction_moves[d.generation] = d.move_signalled_at


## Count protected sweeps at admission even if the driver later cancels its move.
func reservation_accepted(d: Traffic.Driver) -> void:
	if not _traffic._lane_moves.corridor_claims_clear(_traffic.graph, d, d.move_from_lane, d.move_to_lane,
			d.move_span, d.move_before, d.move_after):
		_conflicting_gaps += 1
	if not Manners.LaneMoves._corridor_legal(_traffic.graph, d, d.move_from_lane, d.move_to_lane,
			d.move_span, d.move_before, d.move_after):
		_protected_moves += 1


## A centreline commit can still recover to its source. Count a completed ordinary
## move when the owner settles, and compare the directions of consecutive moves.
func move_completed(d: Traffic.Driver) -> void:
	if d.move_reason == Manners.MoveReason.SIREN or not Manners.LaneMoves.overtake_driver(_traffic, d):
		return
	if _traffic.player_on_road and Manners.LaneMoves.player_body_contact(_traffic, d):
		_player_move_contacts[d.generation] = d.move_signalled_at
	if d.move_reason != Manners.MoveReason.OVERTAKE and d.move_reason != Manners.MoveReason.RETURN:
		_completed_changes += 1
		_in_view_changes += int(_in_move_view(d))
	var now := _traffic.graph.clock
	if _last_moves.has(d):
		var previous: Array = _last_moves[d]
		var started: float = _last_move_starts.get(d, d.move_started_at)
		if previous[0] == d.generation and started >= previous[4] and started - previous[4] < 2.0:
			var edge: int = previous[1]
			var from: int = previous[2]
			var to: int = previous[3]
			if edge != d.edge and edge == d.prev_edge:
				from = _traffic.graph.next_lane(edge, from, d.edge)
				to = _traffic.graph.next_lane(edge, to, d.edge)
				edge = d.edge
			if edge == d.edge and from == d.move_to_lane and to == d.move_from_lane:
				_reversals += 1
	_last_moves[d] = [d.generation, d.edge, d.move_from_lane, d.move_to_lane, now, d.move_signalled_at]
	_completed_moves += 1


func overtake_event(d: Traffic.Driver, event: Manners.OvertakeEvent) -> void:
	if event == Manners.OvertakeEvent.PASSED:
		_overtake_events[event] += 1
		_in_view_passes += int(_in_move_view(d))
	elif _in_view(d.pos, d.size.y):
		_overtake_events[event] += 1


## Sample the real decision input at its driving phase. Track the moving leader
## independently of the speed threshold and admission radius so either can be diagnosed.
func overtake_look(d: Traffic.Driver, lead: Traffic.Driver, gap: float, pace: float, following: bool) -> void:
	var g := _traffic.graph
	var stage := Manners.OvertakeStage.ELIGIBLE
	if not d.visible or d.clip <= 0.0 or d.in_conn or d.parked or d.move_state != Manners.Move.FOLLOW \
			or d.ovt_leader_id != 0 or g.e_lanes[d.edge] < 2 or not Manners.LaneMoves.overtake_driver(_traffic, d) \
			or not _in_view(d.pos, d.size.y):
		_moving_leads.erase(d)
		return
	if following and lead != null and lead.edge == d.edge and lead.lane == d.lane and not lead.in_conn \
			and lead.v >= Manners.STOPPED_V and pace > lead.v and gap <= maxf(28.0, 2.5 * pace) \
			and Manners.LaneMoves._ordinary_horn_driver(lead):
		stage = Manners.OvertakeStage.MOVING_SLOWER_LEADER
		var observed: Vector3 = _moving_leads.get(d, Vector3(-1.0, -1.0, 0.0))
		if int(observed.x) != d.generation or int(observed.y) != lead.generation:
			observed = Vector3(d.generation, lead.generation, g.clock)
			_moving_leads[d] = observed
		var near := Manners.LaneMoves.in_brake_view(_traffic, d)
		var advantage: bool = pace - lead.v >= Manners.OVT_ADVANTAGE[d.temperament]
		_overtake_look_details.x += int(near)
		_overtake_look_details.y += int(advantage)
		if g.clock - observed.z >= Manners.OVT_OBSERVE[d.temperament]:
			stage = Manners.OvertakeStage.OBSERVED
			_overtake_look_details.z += int(near)
			if advantage:
				stage = Manners.OvertakeStage.SPEED_ADVANTAGE
				_overtake_look_details.w += int(Manners.LaneMoves._obeys_control(_traffic, lead))
	else:
		_moving_leads.erase(d)
	for i in int(stage) + 1:
		_overtake_funnel[i] += 1


## Count each request once at its deepest gate across both adjacent lanes.
## Acceptance means the reserved gap survived the signal and reached commitment.
func overtake_admission(stage: Manners.OvertakeStage) -> void:
	if stage == Manners.OvertakeStage.ACCEPTED:
		_overtake_funnel[stage] += 1
	else:
		for i in range(Manners.OvertakeStage.PERMITTED_LANE, int(stage) + 1):
			_overtake_funnel[i] += 1


## Record overlapping reasons separately so an edge end cannot hide a crossing.
func overtake_road(reasons: PackedStringArray) -> void:
	for reason in reasons:
		_overtake_road_rejections[reason] = _overtake_road_rejections.get(reason, 0) + 1


func overtake_sweep(d: Traffic.Driver, actor: Traffic.Driver, term: String, lane: int, values: Dictionary) -> void:
	var blocker := "protected_interval"
	if term == "player_body":
		blocker = "player"
	elif actor != null and actor.kind == Traffic.Kind.BUS:
		blocker = "bus"
	elif term == "near_body":
		blocker = "near_occupant"
	elif actor != null:
		blocker = "lane_car"
	values.merge({"time": _traffic.graph.clock, "edge": d.edge, "s": d.s, "speed": d.v,
			"driver": d.generation, "source_lane": d.lane, "target_lane": lane, "term": term, "blocker": blocker,
			"during_signal": d.move_state == Manners.Move.SIGNAL_AND_CHECK,
			"move_reason": String(Manners.MoveReason.find_key(d.move_reason)).to_lower()})
	if actor != null:
		values.merge({"actor": actor.generation, "kind": actor.kind, "actor_edge": actor.edge,
				"actor_lane": actor.lane, "actor_s": actor.s, "actor_speed": actor.v,
				"source_leader": actor.generation == d.ovt_leader_generation})
	_overtake_sweep_rejections.append(values)


## Count a hard brake with the inserter as the binding leader, once per crossing.
## Keep observing for a second after settle while the follower adjusts its gap.
func overtake_brake(d: Traffic.Driver, inserter: Traffic.Driver) -> void:
	var hint: Manners.SceneHint = _traffic.scene_hint
	var now := _traffic.graph.clock
	if not inserter.parked and _in_view(inserter.pos, inserter.size.y) \
			and ((inserter.edge == hint.edge and (inserter.scene_bypass == hint.generation \
				and inserter.lane != hint.lane and inserter.s < hint.span.y + 6.0 \
				or inserter.scene_glance == hint.generation and inserter.scene_glance_until > now)) \
				or now - inserter.scene_departure_at < 1.3):
		_scene_follower_brakes[Vector3i(hint.generation, d.generation, inserter.generation)] = true
	if inserter.move_reason == Manners.MoveReason.SIREN or inserter.move_to_lane != d.lane \
			or inserter.move_edge != d.edge or not Manners.LaneMoves.overtake_driver(_traffic, inserter):
		return
	var crossing := inserter.move_generation == inserter.generation \
			and (inserter.move_state == Manners.Move.CROSS or inserter.move_state == Manners.Move.SETTLE)
	if not crossing:
		if not _last_moves.has(inserter):
			return
		var last: Array = _last_moves[inserter]
		if last[0] != inserter.generation or last[5] != inserter.move_signalled_at or _traffic.graph.clock - last[4] > 1.0:
			return
	if _last_overtake_brake.has(inserter):
		var last: Array = _last_overtake_brake[inserter]
		if last[0] == inserter.generation and last[1] == inserter.move_signalled_at:
			return
	_last_overtake_brake[inserter] = [inserter.generation, inserter.move_signalled_at]
	_overtake_brakes += 1


## The street rig disables collisions. Check the actual oriented footprints
## each frame so it still registers a lane mover touching the player.
func _check_player_contact() -> void:
	if not _traffic.player_on_road:
		return
	var moves: Manners.LaneMoves = _traffic._lane_moves
	for i in moves.owner_count:
		var d := moves.owners[i]
		if d.move_state < Manners.Move.CROSS or d.move_state == Manners.Move.DISPLACED \
				or _player_move_contacts.get(d.generation, -INF) == d.move_signalled_at:
			continue
		if Manners.LaneMoves.player_body_contact(_traffic, d):
			_player_move_contacts[d.generation] = d.move_signalled_at


func horn(at: Vector3, reason: int, admitted: bool, played: bool) -> void:
	# Retain the C1 in-view count at the pre-playback admission point.
	if admitted and _in_view(at, 0.0):
		_horns += 1
	var counts: Vector3i = _horns_by_reason.get(reason, Vector3i.ZERO)
	_horns_by_reason[reason] = counts + Vector3i(1, int(admitted), int(played))


## Count the onset of braking harder than 7.5 m/s² above 9 m/s, including by IDM.
## A car braking down below 9 m/s stays in the same episode until it eases off.
func brake(d: Traffic.Driver, speed_before: float) -> void:
	if d.accel_now >= Manners.HARD_BRAKE or not _brake_visible(d):
		_hard_braking.erase(d)
	elif speed_before > Manners.SKID_SPEED and _hard_braking.get(d, -1) != d.generation:
		_hard_braking[d] = d.generation
		_hard_brakes += 1


func _brake_visible(d: Traffic.Driver) -> bool:
	return d.manner_profile and not d.parked and d.clip > 0.0 and _traffic.player_on_road \
			and d.pos.distance_squared_to(_traffic.player_pos) <= Manners.VIEW_RANGE_SQ \
			and absf(d.pos.y - _traffic.player_pos.y) <= Traffic.BODY_LEVEL_GAP \
			and _traffic.on_screen(d.pos, d.size.y)


func _town(d: Traffic.Driver) -> bool:
	return d.kind <= Traffic.Kind.VAN and not d.parked and d.clip > 0.0 \
			and _traffic._town_car(d, Traffic.racing_mode(d))


func _in_view(at: Vector3, height: float) -> bool:
	return absf(at.y - _traffic.player_pos.y) <= LaneGraph.ROAD_LEVEL_GAP and _traffic.on_screen(at, height)


func scene_glance(d: Traffic.Driver, pace: float) -> void:
	_scene_glances[Vector2i(d.scene_glance, d.generation)] = true
	_scene_min_pace = minf(_scene_min_pace, pace)


func scene_release(d: Traffic.Driver) -> void:
	_scene_releases += 1
	var p := _traffic.player_pos
	var axis := Vector2(-sin(d.yaw), -cos(d.yaw))
	var player_axis := Vector2(-sin(_traffic.player_yaw), -cos(_traffic.player_yaw))
	var half := Vector2(Traffic.PLAYER_LONG, Traffic.PLAYER_WIDE) * 0.5
	if absf(d.pos.y - p.y) <= Traffic.BODY_LEVEL_GAP and Manners.LaneMoves._overlap_time(
			Vector2(p.x - d.pos.x, p.z - d.pos.z), Vector2.ZERO, axis, player_axis,
			Vector2(d.length, d.size.x) * 0.5, half, 0.0, 0.0) < INF:
		_scene_emergences += 1


func scene_summary() -> Dictionary:
	var passed := 0
	for value: bool in _scene_runs.values():
		passed += int(value)
	return {"eligible_approaches": _scene_runs.size(), "negotiated": passed,
			"glances": _scene_glances.size(), "min_voluntary_pace": _scene_min_pace if not _scene_glances.is_empty() else null,
			"overlaps": _scene_overlaps.size(), "incursions": _scene_incursions.size(),
			"follower_brakes_below_minus_4": _scene_follower_brakes.size(),
			"releases": _scene_releases, "emerging_through_player": _scene_emergences}


func _sample_scene() -> void:
	var hint: Manners.SceneHint = _traffic.scene_hint
	if hint.edge < 0:
		return
	var g := _traffic.graph
	var actors: Array[Traffic.Driver] = _traffic.drivers()
	var parked: Array[Traffic.Driver] = []
	for d in _traffic._lane_cars[g.e_lane0[hint.edge] + hint.lane]:
		if d.parked and d.s >= hint.span.x and d.s <= hint.span.y:
			parked.append(d)
	if parked.is_empty():
		return
	var lo := INF
	var hi := -INF
	for d in parked:
		lo = minf(lo, d.s - d.length * 0.5)
		hi = maxf(hi, d.s + d.length * 0.5)
	var lane_off := g.lane_offset(hint.edge, hint.lane)
	for d in actors:
		if not d.visible or d.clip < 1.0 or d.parked or d.ghost or d.edge != hint.edge \
				or d.s < lo - 45.0 or d.s > hi + 20.0:
			continue
		var key := Vector2i(hint.generation, d.generation)
		# A measured driver has seen the parked leader directly and is in the
		# shared lane-move policy's scope. General queue followers qualify when
		# they reach the obstruction in turn.
		if d.scene_bypass == hint.generation and d.lane == hint.lane \
				and d.s < lo - d.length * 0.5 and d.s >= lo - 32.0 \
				and _traffic._lane_moves._eligible(_traffic, d) \
				and (d.next_edge < 0 or g.lane_allows(d.edge, hint.lane - 1, d.next_edge)):
			if not _scene_runs.has(key):
				_scene_runs[key] = false
		if _scene_runs.has(key) and d.lane != hint.lane and d.s - d.length * 0.5 > hi:
			_scene_runs[key] = true
		if d.s + d.length * 0.5 > lo and d.s - d.length * 0.5 < hi \
				and absf(d.off - lane_off) < (g.e_lw[d.edge] + d.size.x) * 0.5 - 0.15:
			_scene_incursions[key] = true
		var reacting := d.scene_bypass == hint.generation and (d.lane != hint.lane \
				or d.move_state == Manners.Move.CROSS and d.move_reason == Manners.MoveReason.OBSTACLE) \
				or (d.scene_glance == hint.generation and d.scene_glance_until > g.clock)
		for o in (actors if reacting else parked):
			if o == d or not o.visible or o.clip < 1.0 or o.ghost or absf(o.pos.y - d.pos.y) > Traffic.BODY_LEVEL_GAP:
				continue
			var rel := Vector2(o.pos.x - d.pos.x, o.pos.z - d.pos.z)
			var reach := (d.length + o.length) * 0.5 + 1.0
			if rel.length_squared() < reach * reach and Traffic._boxes_overlap(d, o, rel):
				_scene_overlaps[Vector3i(hint.generation, mini(d.generation, o.generation),
						maxi(d.generation, o.generation))] = true


func _in_move_view(d: Traffic.Driver) -> bool:
	return d.pos.distance_squared_to(_traffic.player_pos) <= Manners.VIEW_RANGE_SQ and _in_view(d.pos, d.size.y)


func _sample() -> void:
	var graph := _traffic.graph
	var moves: Manners.LaneMoves = _traffic._lane_moves
	for i in moves.owner_count:
		var d := moves.owners[i]
		if not d.active or d.parked or d.in_conn or d.move_generation != d.generation \
				or d.move_edge != d.edge or d.move_reservation != i or d.move_state < Manners.Move.SIGNAL_AND_CHECK \
				or d.reg != graph.e_lane0[d.edge] + d.lane or not _traffic._lane_cars[d.reg].has(d):
			_stale_reservations += 1
		if d.move_state != Manners.Move.CROSS:
			continue
		var from := d.move_from_lane if d.move_source_held else d.move_to_lane
		var before := d.move_before if d.move_source_held else Vector3i(d.move_before.x, d.move_before.z, d.move_before.z)
		var after := d.move_after if d.move_source_held else Vector3i(d.move_after.x, d.move_after.z, d.move_after.z)
		if not moves.corridor_claims_clear(graph, d, from, d.move_to_lane, d.move_span, before, after):
			_conflicting_gaps += 1
	for d in _traffic.drivers():
		if d.move_state >= Manners.Move.SIGNAL_AND_CHECK and (d.move_reservation < 0 or d.move_reservation >= moves.owner_count \
				or moves.owners[d.move_reservation] != d):
			_stale_reservations += 1
		if _traffic.town_manners and _traffic._race_traffic_owner == null and _brake_visible(d):
			_brake_samples += 1
			if not d.in_conn and graph.e_lanes[d.edge] > 1 and Manners.LaneMoves.overtake_driver(_traffic, d):
				_eligible_multilane_samples += 1
		if not _town(d) or not _in_view(d.pos, d.size.y):
			continue
		_seen[d.generation] = true
		_speed.append(d.v / graph.e_speed[d.edge])
		if d.v < 0.3 and d.still > LaneGraph.CYCLE:
			_stopped[d.generation] = true
	if _walkers != null and _walkers.visible:
		_sample_walkers(graph)
	if _trams != null:
		for tram in _trams.trams:
			if tram.road_held and _in_view(tram.pos, 3.0):
				_held_trams[tram] = true


func _sample_walkers(graph: LaneGraph) -> void:
	# The same ordinary walker slots as the street report. The nearest same-level lane,
	# up to 3 m away, is the carriageway proxy.
	var buf := _walkers._buf
	for i in range(0, mini(Pedestrians.MAX * 16, buf.size()), 16):
		if is_zero_approx(absf(buf[i]) + absf(buf[i + 1]) + absf(buf[i + 2])):
			continue
		var at := Vector3(buf[i + 3], buf[i + 7], buf[i + 11])
		if not _in_view(at, 1.7):
			continue
		var p := Vector2(at.x, at.z)
		var lane := graph.snap(p, 3.0, Vector2.ZERO, false, false, false, false, at.y)
		if not lane.is_empty():
			var e: int = lane[0]
			var centre := graph.point_at(e, lane[2], graph.lane_offset(e, lane[1]))
			if p.distance_to(centre) < graph.e_lw[e] * 0.5:
				_walkers_on_road += 1


func _emit_window(seconds: float) -> void:
	_speed.sort()
	_signal_leads.sort()
	var signals := _signal_leads.size()
	var n := _speed.size()
	var car_minutes := n * SAMPLE_SECONDS / 60.0
	var multilane_minutes := _eligible_multilane_samples * SAMPLE_SECONDS / 60.0
	var passed := _overtake_events[Manners.OvertakeEvent.PASSED]
	var return_opportunities := _overtake_events[Manners.OvertakeEvent.RETURN_OPPORTUNITY]
	var returned := _overtake_events[Manners.OvertakeEvent.RETURNED]
	var brake_minutes := _brake_samples * SAMPLE_SECONDS / 60.0
	var samples := _samples - (_window - 1) * roundi(WINDOW_SECONDS / SAMPLE_SECONDS)
	var horns := {}
	for reason: int in Sfx.HornReason.values():
		var counts: Vector3i = _horns_by_reason.get(reason, Vector3i.ZERO)
		horns[Sfx.HornReason.find_key(reason).to_lower()] = {
			"requested": counts.x, "admitted": counts.y, "played": counts.z,
		}
	var npc: Vector3i = _horns_by_reason.get(Sfx.HornReason.NPC_STALL, Vector3i.ZERO)
	var player: Vector3i = _horns_by_reason.get(Sfx.HornReason.PLAYER_BLOCK, Vector3i.ZERO)
	var green: Vector3i = _horns_by_reason.get(Sfx.HornReason.GREEN_WAIT, Vector3i.ZERO)
	var driver_playbacks := npc.z + player.z + green.z
	var funnel := {}
	for label: String in Manners.OvertakeStage.keys():
		funnel[label.to_lower()] = _overtake_funnel[Manners.OvertakeStage[label]]
	window_ready.emit({
		"minute": _window, "seconds": seconds, "samples": samples,
		"moving_seconds": _moving,
		"town_cars_seen": _seen.size(), "car_minutes": car_minutes, "speed_samples": n,
		"brake_car_minutes": brake_minutes, "hard_brakes": _hard_brakes,
		"hard_brakes_per_car_minute": _hard_brakes / brake_minutes if brake_minutes > 0.0 else null,
		"speed_ratio": {"p10": _percentile(0.1), "p50": _percentile(0.5), "p90": _percentile(0.9)},
		"lane_changes": _lane_changes, "siren_lane_changes": _siren_lane_changes,
		"ordinary_move_starts": _move_starts, "signalled_ordinary_moves": signals,
		"signalled_ordinary_share": float(signals) / _move_starts if _move_starts > 0 else null,
		"signal_lead_median_s": (_signal_leads[(signals - 1) >> 1] + _signal_leads[signals >> 1]) * 0.5 if signals > 0 else null,
		"junction_box_lateral_moves": _junction_moves.size(),
		"stationary_sideways_slides": _stationary_slides.size(),
		"multiple_owners_of_one_gap": _conflicting_gaps,
		"stale_reservations": _stale_reservations + _traffic._lane_moves.stale_records - _stale_at_start,
		"moves_across_road_splits": _traffic._lane_moves.seam_crossings - _seams_at_start,
		"route_rerolls_from_lane_change": _traffic.route_rerolls_from_lane_change - _route_rerolls_at_start,
		"accepted_moves_crossing_protected_intervals": _protected_moves,
		"lane_changes_per_car_minute": (_lane_changes + _siren_lane_changes) / car_minutes if n > 0 else null,
		"eligible_multilane_car_minutes": multilane_minutes,
		"overtake_opportunities": _overtake_events[Manners.OvertakeEvent.OPPORTUNITY],
		"overtake_funnel": funnel,
		"overtake_road_rejections": _overtake_road_rejections.duplicate(),
		"overtake_sweep_rejections": _overtake_sweep_rejections.duplicate(),
		"overtake_look_details": {"moving_within_60m": _overtake_look_details.x,
				"advantage_before_observation_gate": _overtake_look_details.y,
				"observed_within_60m": _overtake_look_details.z,
				"observed_with_advantage_under_control": _overtake_look_details.w},
		"accepted_overtakes": _overtake_events[Manners.OvertakeEvent.ACCEPTED],
		"town_overtakes": passed,
		"town_overtakes_per_eligible_multilane_car_minute": passed / multilane_minutes if multilane_minutes > 0.0 else null,
		"town_overtakes_in_view": _in_view_passes,
		"completed_lane_moves": _completed_moves,
		"completed_ordinary_lane_changes": _completed_changes,
		"completed_ordinary_lane_changes_in_view": _in_view_changes,
		"completed_ordinary_lane_changes_per_eligible_multilane_car_minute": _completed_changes / multilane_minutes if multilane_minutes > 0.0 else null,
		"lane_move_player_contacts": _player_move_contacts.size(),
		"return_opportunities": return_opportunities, "safe_returns": returned,
		"immediate_lane_reversals": _reversals,
		"immediate_lane_reversal_share": float(_reversals) / _completed_moves if _completed_moves > 0 else null,
		"overtake_follower_brakes_below_minus_4": _overtake_brakes,
		"horn_requests": _horns, "horns_per_minute": _horns * 60.0 / seconds,
		"horns_by_reason": horns,
		"npc_horn_admissions_per_moving_minute": npc.y * 60.0 / _moving if _moving > EPS else null,
		"npc_horn_playbacks_per_moving_minute": npc.z * 60.0 / _moving if _moving > EPS else null,
		"npc_horn_share": float(npc.z) / driver_playbacks if driver_playbacks > 0 else null,
		"cars_stopped_over_cycle": _stopped.size(), "lane_changes_in_junction": _box_changes,
		"walkers_on_carriageway_mean": float(_walkers_on_road) / samples if samples > 0 else null,
		"trams_held": _held_trams.size(),
	})
	_window += 1
	_moving = 0.0
	_speed.clear()
	_seen.clear()
	_stopped.clear()
	_brake_samples = 0
	_hard_brakes = 0
	_held_trams.clear()
	_lane_changes = 0
	_eligible_multilane_samples = 0
	_completed_moves = 0
	_completed_changes = 0
	_in_view_changes = 0
	_in_view_passes = 0
	_player_move_contacts.clear()
	_reversals = 0
	_overtake_events.fill(0)
	_overtake_funnel.fill(0)
	_overtake_road_rejections.clear()
	_overtake_sweep_rejections.clear()
	_overtake_look_details = Vector4i.ZERO
	_overtake_brakes = 0
	_conflicting_gaps = 0
	_stale_reservations = 0
	_stale_at_start = _traffic._lane_moves.stale_records
	_seams_at_start = _traffic._lane_moves.seam_crossings
	_protected_moves = 0
	_route_rerolls_at_start = _traffic.route_rerolls_from_lane_change
	_siren_lane_changes = 0
	_box_changes = 0
	_move_starts = 0
	_signal_leads.clear()
	_junction_moves.clear()
	_stationary_slides.clear()
	_horns = 0
	_horns_by_reason.clear()
	_walkers_on_road = 0


func _percentile(p: float) -> Variant:
	return _speed[ceili(_speed.size() * p) - 1] if not _speed.is_empty() else null
