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


func _init(traffic: Traffic, walkers: Pedestrians = null, trams: Trams = null) -> void:
	_traffic = traffic
	_walkers = walkers
	_trams = trams
	_route_rerolls_at_start = traffic.route_rerolls_from_lane_change
	_stale_at_start = traffic._lane_moves.stale_records


func advance(dt: float) -> void:
	_elapsed += dt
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
	if not _in_view(d.pos, d.size.y):
		return
	_move_starts += 1
	var lead := _traffic.graph.clock - d.move_signalled_at
	if lead > EPS and d.indicator != Traffic.Indicator.OFF:
		_signal_leads.append(lead)


## Measure actual lateral travel. One manoeuvre can contribute at most once per window.
func move_step(d: Traffic.Driver, along: float, off: float) -> void:
	if absf(off - d.off) <= EPS or not _in_view(d.pos, d.size.y):
		return
	if along <= EPS:
		_stationary_slides[d.generation] = d.move_signalled_at
	var half := Manners.LaneMoves._nose(d)
	if d.in_conn or Manners.LaneMoves.in_junction(_traffic.graph, d.edge, Vector2(d.s - half, d.s + along + half)):
		_junction_moves[d.generation] = d.move_signalled_at


## Count protected sweeps at admission even if the driver later cancels its move.
func reservation_accepted(d: Traffic.Driver) -> void:
	if not _traffic._lane_moves.claims_clear(d.move_edge, d.move_from_lane, d.move_to_lane, d.move_span, d):
		_conflicting_gaps += 1
	if not _traffic.graph.lateral_move_allowed(d.move_edge, d.move_from_lane, d.move_to_lane,
			d.move_span.x, d.move_span.y, Manners.LaneMoves.vehicle_class(d)):
		_protected_moves += 1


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


func _sample() -> void:
	var graph := _traffic.graph
	var moves := _traffic._lane_moves
	for i in moves.owner_count:
		var d := moves.owners[i]
		if not d.active or d.parked or d.in_conn or d.move_generation != d.generation \
				or d.move_edge != d.edge or d.move_reservation != i or d.move_state < Manners.Move.SIGNAL_AND_CHECK \
				or d.reg != graph.e_lane0[d.edge] + d.lane or not _traffic._lane_cars[d.reg].has(d):
			_stale_reservations += 1
		if d.move_state != Manners.Move.CROSS:
			continue
		for j in range(i + 1, moves.owner_count):
			var o := moves.owners[j]
			if o.move_state == Manners.Move.CROSS and o.move_edge == d.move_edge \
					and d.move_span.x <= o.move_span.y and d.move_span.y >= o.move_span.x \
					and moves.lanes_conflict(o, d.move_from_lane if d.move_source_held else d.move_to_lane, d.move_to_lane):
				_conflicting_gaps += 1
	for d in _traffic.drivers():
		if d.move_state >= Manners.Move.SIGNAL_AND_CHECK and (d.move_reservation < 0 or d.move_reservation >= moves.owner_count \
				or moves.owners[d.move_reservation] != d):
			_stale_reservations += 1
		if _traffic._race_traffic_owner == null and _brake_visible(d):
			_brake_samples += 1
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
		"route_rerolls_from_lane_change": _traffic.route_rerolls_from_lane_change - _route_rerolls_at_start,
		"accepted_moves_crossing_protected_intervals": _protected_moves,
		"lane_changes_per_car_minute": (_lane_changes + _siren_lane_changes) / car_minutes if n > 0 else null,
		"town_overtakes": 0,  # Ordinary traffic has no slower-town-car pass policy yet.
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
	_conflicting_gaps = 0
	_stale_reservations = 0
	_stale_at_start = _traffic._lane_moves.stale_records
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
