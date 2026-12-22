extends RefCounted
## Read-only, per-rival diagnostics for the real-car bench.

const RaceSession := preload("res://scripts/race_session.gd")
const Traffic := preload("res://scripts/traffic.gd")
const RacePlanner := preload("res://scripts/race_planner.gd")

enum Reason { TRAFFIC_CAR, PLAYER, TRAM, WALKER_CUT_WAIT, SIGNAL, NO_PLAN, OTHER }

const PERIOD := 0.2
const STALL_SAMPLES := 5
const STALL_SPEED := 1.0
const LEAD_MARGIN := 8.0 ## The production margin in rivals.gd.
const BYPASSES := [&"cross_ignore", &"squeeze", &"shoulder"]


class Sample:
	var name: String
	var last_pos := Vector3.INF
	var pending: Array[Reason] = []
	var waiting := false
	var episode := false
	var episodes: Dictionary[Reason, int] = {}
	var stopped: Dictionary[Reason, int] = {}
	var sampled := 0
	var bypasses := {}
	var uturn_exits := 0
	var uturn_from := -1
	var uturn_to := -1
	var route_replacements := 0
	var leg := -1
	var plan: RacePlanner.Plan
	var route := PackedFloat32Array()
	var lead := 0
	var lead_changes := 0

	func _init(rival_name: String) -> void:
		name = rival_name
		for kind: StringName in BYPASSES:
			bypasses[kind] = {"visible": 0, "unseen": 0}


var _session: WeakRef
var _samples: Dictionary[int, Sample] = {}
var _drivers: Dictionary[int, Sample] = {}
var _next_sample := -INF
var _lead_closed := false


func begin(session: RaceSession) -> void:
	_session = weakref(session)


func watch(racer: RaceSession.Racer) -> void:
	var driver: Traffic.Driver = racer.d
	var sample := _sample_for(racer)
	sample.leg = racer.leg
	sample.plan = driver.plan
	sample.route = driver.route
	_drivers[driver.get_instance_id()] = sample
	driver.trace = event


func unwatch(driver: Traffic.Driver) -> void:
	_drivers.erase(driver.get_instance_id())
	if driver.trace == event:
		driver.trace = Callable()


func event(kind: StringName, driver: Traffic.Driver) -> void:
	var sample := _drivers.get(driver.get_instance_id()) as Sample
	if sample != null and sample.bypasses.has(kind):
		var counts: Dictionary = sample.bypasses[kind]
		var visibility := "visible" if driver.visible else "unseen"
		counts[visibility] += 1


## Call after movement and finish checks. Observe transitions every frame, and measure
## stalls and lead changes at 5 Hz. Player distance is supplied on the matching rank tick.
func observe(clock: float, player_left := INF, player_home := false) -> void:
	var session := _session.get_ref() as RaceSession
	var traffic := session.traffic as Traffic
	var sampling := clock + 0.00001 >= _next_sample
	if sampling:
		_next_sample = clock + PERIOD
	_lead_closed = _lead_closed or player_home
	for racer: RaceSession.Racer in session.racers:
		_lead_closed = _lead_closed or racer.home
	for racer: RaceSession.Racer in session.racers:
		var sample := _sample_for(racer)
		var d := racer.d as Traffic.Driver
		if not racer.started or d == null or not d.active:
			continue
		if sample.uturn_to >= 0 and d.edge == sample.uturn_to and d.prev_edge == sample.uturn_from:
			sample.uturn_exits += 1
		var turning := d.back == Traffic.BACK_UTURN or (d.in_conn and d.back == Traffic.BACK_NONE
				and d.next_edge >= 0 and d.next_edge == traffic.graph.e_reverse[d.edge])
		sample.uturn_to = d.next_edge if turning else -1
		sample.uturn_from = d.edge
		if racer.home:
			continue
		# A new leg has its own route. Count changes to the plan or distance table on the same leg.
		if sample.leg == racer.leg and (sample.plan != d.plan or not is_same(sample.route, d.route)):
			sample.route_replacements += 1
		sample.leg = racer.leg
		sample.plan = d.plan
		sample.route = d.route
		if sampling:
			_stall(sample, d, traffic)
			var margin := racer.left - player_left
			if not _lead_closed and is_finite(margin) and absf(margin) > LEAD_MARGIN:
				var side := 1 if margin > 0.0 else -1
				sample.lead_changes += int(sample.lead != 0 and sample.lead != side)
				sample.lead = side


func _sample_for(racer: RaceSession.Racer) -> Sample:
	var id := racer.get_instance_id()
	if not _samples.has(id):
		_samples[id] = Sample.new(racer.name)
	return _samples[id]


static func _stall(sample: Sample, d: Traffic.Driver, traffic: Traffic) -> void:
	var was := sample.last_pos
	sample.last_pos = Vector3.INF if d.held or d.arrived else d.pos
	var eligible := was.is_finite() and sample.last_pos.is_finite()
	sample.sampled += int(eligible)
	if not eligible or d.v >= STALL_SPEED or was.distance_to(d.pos) >= STALL_SPEED * PERIOD:
		sample.pending.clear()
		sample.episode = false
		return
	var reason := _reason(d, traffic)
	var waiting := _mandatory(reason)
	if waiting != sample.waiting:
		sample.pending.clear()
		sample.episode = false
		sample.waiting = waiting
	if sample.episode:
		sample.stopped[reason] = sample.stopped.get(reason, 0) + 1
		return
	sample.pending.append(reason)
	if sample.pending.size() == STALL_SAMPLES:
		var cause := sample.pending[0]
		sample.episodes[cause] = sample.episodes.get(cause, 0) + 1
		for tick_reason: Reason in sample.pending:
			sample.stopped[tick_reason] = sample.stopped.get(tick_reason, 0) + 1
		sample.pending.clear()
		sample.episode = true


static func _reason(d: Traffic.Driver, traffic: Traffic) -> Reason:
	if d.cut_wait > 0.0 or d.cut_reversing or (d.on_cut and d.cut_pending):
		return Reason.WALKER_CUT_WAIT
	if d.tram_gap <= 2.0:
		return Reason.TRAM
	if not d.in_conn and traffic._red_ahead(d) <= 2.0:
		return Reason.SIGNAL
	if d.held_up > 0.0 or (d.back == Traffic.BACK_NONE and d.back_wait > 0.0):
		var rel := Vector2(traffic.player_pos.x - d.pos.x, traffic.player_pos.z - d.pos.z)
		var forward := Vector2(-sin(d.yaw), -cos(d.yaw))
		if traffic._player_on_level(d) and rel.dot(forward) > 0.0 and rel.length_squared() < 144.0 and absf(rel.cross(forward)) < 2.5:
			return Reason.PLAYER
	if d.held_up > 0.0 or d.cross_wait > 0.0:
		return Reason.TRAFFIC_CAR
	if d.plan == null and (d.route.is_empty() or d.next_edge < 0):
		return Reason.NO_PLAN
	return Reason.OTHER


static func _mandatory(reason: Reason) -> bool:
	return reason in [Reason.TRAM, Reason.WALKER_CUT_WAIT, Reason.SIGNAL]


func summary() -> Dictionary:
	var rivals: Array[Dictionary] = []
	for sample: Sample in _samples.values():
		var reasons := {}
		var stalls := 0
		var stuck := 0
		var waits := 0
		var waited := 0
		for reason: Reason in Reason.values():
			var episodes: int = sample.episodes.get(reason, 0)
			var ticks: int = sample.stopped.get(reason, 0)
			reasons[Reason.keys()[reason].to_lower()] = {"episodes": episodes, "seconds": ticks * PERIOD}
			if _mandatory(reason):
				waits += episodes
				waited += ticks
			else:
				stalls += episodes
				stuck += ticks
		rivals.append({"name": sample.name, "sampled_s": sample.sampled * PERIOD,
				"stall_episodes": stalls, "stuck_s": stuck * PERIOD, "wait_episodes": waits,
				"wait_s": waited * PERIOD, "reasons": reasons, "bypasses": sample.bypasses.duplicate(true),
				"uturn_exits": sample.uturn_exits, "route_replacements": sample.route_replacements,
				"lead_changes": sample.lead_changes})
	return {"sample_hz": 5, "rivals": rivals}
