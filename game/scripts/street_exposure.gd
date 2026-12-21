## S2a street exposure (docs/design/chases-and-living-street.md). The debug harness owns one
## registry for its run. Street owners stay in charge of timing, placement and action.
extends RefCounted

const Rules := preload("res://scripts/road_rules.gd")
const Traffic := preload("res://scripts/traffic.gd")
const LEVEL_GAP := Traffic.BODY_LEVEL_GAP
const SAMPLE_PERIOD := 0.2
const READABLE_SECONDS := Rules.VISIBLE_SECONDS
enum Moment { BACKGROUND, NOTABLE, SMALL, MAJOR }
const MOMENTS := ["background", "notable_traffic", "small_authored", "major_authored"]
enum Stage { ELIGIBLE, PREPARED, PLACED, ACTION, RESPONDED, CLEARED }
const STAGES := ["eligible", "prepared", "placed", "action", "responded", "cleared"]

static var active: RefCounted
var elapsed := 0.0
var moving := 0.0
var pacing_moving := 0.0
var _curated_exposed := 0
var _curated_last := Vector2.ZERO
var _curated_gap := Vector2.ZERO
var _curated_first: Variant
var _wall_start := 0
var _last_event := Vector3.ZERO
var _longest_gap := Vector3.ZERO
var _first_event: Variant
var _events := {}
var _live := {}
var _pulses := {}
var _auto_clear := {}
var _next_pulse := 0
var _exposed := 0
var _provoked := 0
var _last_sample := 0.0


## Stable key within an owner's run. Anchor can be a ground-level point, several points
## representing one encounter, or a callable returning the current point(s). An empty/INF point
## is invisible. A transition into PLACED implies ELIGIBLE and PREPARED when they coincide.
## ACTION starts the exposure window. A response can happen before the instance has been seen.
## For a curated visual group, the first important points represent the required actors.
static func report(owner: StringName, family: StringName, id: Variant, stage: Stage,
		anchor: Variant = null, provoked := false, kind := "",
		moment := Moment.BACKGROUND, important := 1) -> void:
	if active == null:
		return
	active.record(owner, family, id, stage, anchor, provoked, kind, "", moment, important)


## A timed action with no owner-side clear transition (a line, gesture, or one group's reaction).
## A live encounter keeps each new participant from the same source within merge_gap.
static func pulse(owner: StringName, family: StringName, source: Variant, anchor: Variant,
		seconds: float, provoked := false, merge_gap := 0.0) -> String:
	if active == null:
		return ""
	return active.record_pulse(owner, family, source, anchor, seconds, provoked, merge_gap)


func begin() -> void:
	_wall_start = Time.get_ticks_usec()


func advance(dt: float, speed_kmh: float) -> void:
	elapsed += dt
	if speed_kmh > 3.0:
		moving += dt
	if speed_kmh > Rules.PACING_SPEED * 3.6:
		pacing_moving += dt


## Advance to the next poll on the same clock as the harness, including fixed-FPS runs.
func sample_due() -> bool:
	return elapsed - _last_sample + 0.000001 >= SAMPLE_PERIOD


func record(owner: StringName, family: StringName, id: Variant, stage: Stage,
		anchor: Variant = null, provoked := false, kind := "", cause := "",
		moment := Moment.BACKGROUND, important := 1) -> void:
	var key := "%s/%s/%s" % [owner, family, id]
	if not _events.has(key):
		if stage > Stage.ACTION:
			return
		_events[key] = {"owner": owner, "family": family, "id": id, "cues": [],
				"provoked": provoked, "seconds": 0.0, "times": {},
				"category": MOMENTS[moment], "moment_seconds": 0.0, "moment_times": {}}
	var event: Dictionary = _events[key]
	var times: Dictionary = event["times"]
	if times.has("cleared"):
		return  # Keep the identity for the run.
	if not kind.is_empty():
		event["cues"].append({"kind": kind, "cause": cause if cause != "" else ("player" if provoked else "independent"),
				"elapsed": elapsed})
	if stage <= Stage.ACTION:
		for i in range(stage + 1):
			if not times.has(STAGES[i]):
				times[STAGES[i]] = elapsed
	else:
		var label: String = STAGES[stage]
		if not times.has(label):
			times[label] = elapsed
	if stage == Stage.CLEARED:
		for part: Dictionary in _live.get(key, []):
			part["end"] = minf(part["end"], elapsed)
	elif stage == Stage.ACTION and anchor != null and not event.get("visual_started", false):
		event["visual_started"] = true
		_attach(key, anchor, INF, provoked, {}, important)


func _attach(key: String, anchor: Variant, seconds: float, provoked: bool, line := {}, important := 1) -> void:
	if not _live.has(key):
		_live[key] = []
	_live[key].append({"anchor": anchor, "start": elapsed, "end": elapsed + seconds,
			"seen": false, "sampled": false, "provoked": provoked, "line": line,
			"important": important, "moment_seen": false})


func _pulse_id(owner: StringName, family: StringName, source: Variant, merge_gap: float) -> String:
	var source_key := "%s/%s/%s" % [owner, family, source]
	if merge_gap > 0.0 and _pulses.has(source_key):
		var last: Array = _pulses[source_key]
		if elapsed - float(last[0]) < merge_gap:
			var key := "%s/%s/%s" % [owner, family, last[1]]
			if not _events[key]["times"].has("cleared"):
				last[0] = elapsed
				return last[1]
	_next_pulse += 1
	var id := "%s#%d" % [source, _next_pulse]
	if merge_gap > 0.0:
		_pulses[source_key] = [elapsed, id]
	return id


func record_pulse(owner: StringName, family: StringName, source: Variant, anchor: Variant,
		seconds: float, provoked: bool, merge_gap: float, moment := Moment.BACKGROUND) -> String:
	var id := _pulse_id(owner, family, source, merge_gap)
	record(owner, family, id, Stage.ACTION, null, provoked, "", "", moment)
	var key := "%s/%s/%s" % [owner, family, id]
	_auto_clear[key] = true
	_attach(key, anchor, seconds, provoked)
	return id


## Only callers with an accepted line and active measurement ask the bubble owner for its layout.
## An explicit ID allows several cues to share a single encounter.
func record_line(owner: StringName, family: StringName, source: Variant, dialogue: Node,
		anchor: Variant, provoked := false, cue := "", id := "", cause := "") -> void:
	if not dialogue.has_method("exposure_line"):
		return
	if not id.is_empty():
		var existing: Dictionary = _events.get("%s/%s/%s" % [owner, family, id], {})
		if not existing.is_empty() and existing["times"].has("cleared"):
			return
	var line: Dictionary = dialogue.exposure_line(anchor, func() -> float: return elapsed)
	if line.is_empty():
		return
	var automatic := id.is_empty()
	if automatic:
		id = _pulse_id(owner, family, source, 0.0)
	record(owner, family, id, Stage.ACTION, null, provoked, cue, cause)
	var key := "%s/%s/%s" % [owner, family, id]
	if automatic:
		_auto_clear[key] = true
	_attach(key, null, INF, provoked, line)


## A successful first observation reaches back to the action's start within the poll interval.
## A last successful observation reaches forward to a known end within that interval. Otherwise
## both observations must be visible. The union prevents simultaneous participants counting twice.
func sample(in_view: Callable) -> void:
	for key: String in _live.keys():
		var parts: Array = _live[key]
		var event: Dictionary = _events[key]
		var broad: bool = not event["times"].has("exposed")
		var curated: bool = event["category"] != MOMENTS[Moment.BACKGROUND] and not event["moment_times"].has("exposed")
		var spans: Array = []
		var visual: Array = []
		for i in range(parts.size() - 1, -1, -1):
			var part: Dictionary = parts[i]
			var end: float = part["end"]
			var line: Dictionary = part["line"]
			if not line.is_empty():
				_line_spans(part, spans)
				if line["ended"]:
					end = minf(end, line["end"])
			elif broad or curated or (end == INF and _auto_clear.has(key)):
				if not _anchor_span(part, spans, visual, in_view, broad or curated):
					end = elapsed
			if end <= elapsed:
				parts.remove_at(i)
		if broad:
			_credit(event, spans, false)
		if curated:
			_credit(event, visual, true)
		if parts.is_empty():
			_live.erase(key)
			if _auto_clear.erase(key):
				record(event["owner"], event["family"], event["id"], Stage.CLEARED)
	_last_sample = elapsed


func _anchor_span(part: Dictionary, spans: Array, visual: Array, in_view: Callable, measure: bool) -> bool:
	var end: float = part["end"]
	var expires := end <= elapsed
	var any_visible := false
	var important_visible := false
	if not expires:
		var anchor: Variant = part["anchor"]
		var points: Variant = anchor.call() if anchor is Callable else anchor
		if points == null:
			return false
		if not measure:
			return true
		var required: int = part["important"]
		if points is Vector3:
			any_visible = points.is_finite() and bool(in_view.call(points))
			important_visible = any_visible and required == 1
		elif points is Array or points is PackedVector3Array:
			var seen := 0
			for i in points.size():
				var p: Vector3 = points[i]
				if p.is_finite() and in_view.call(p):
					any_visible = true
					seen += int(i < required)
				if any_visible and i >= required - 1:
					break
			important_visible = seen == required
	var from := maxf(float(part["start"]), _last_sample)
	var to := minf(end, elapsed)
	if (any_visible and (part["seen"] or not part["sampled"])) or (expires and part["seen"]):
		spans.append([from, to, part["provoked"]])
	if (important_visible and (part["moment_seen"] or not part["sampled"])) or (expires and part["moment_seen"]):
		visual.append([from, to, part["provoked"]])
	part["sampled"] = true
	part["seen"] = any_visible
	part["moment_seen"] = important_visible
	return true


func _line_spans(part: Dictionary, spans: Array) -> void:
	var line: Dictionary = part["line"]
	for span: Vector2 in line["spans"]:
		spans.append([maxf(_last_sample, span.x), minf(part["end"], span.y), part["provoked"]])
	line["spans"].clear()
	if float(line["since"]) >= 0.0:
		spans.append([maxf(_last_sample, line["since"]), minf(part["end"], elapsed), part["provoked"]])


func _credit(event: Dictionary, spans: Array, curated: bool) -> void:
	spans.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var covered := _last_sample
	var seconds := "moment_seconds" if curated else "seconds"
	var times := "moment_times" if curated else "times"
	for span: Array in spans:
		var added := float(span[1]) - maxf(covered, span[0])
		if added <= 0.0:
			continue
		covered = span[1]
		event[seconds] += added
		if float(event[seconds]) + 0.000001 < READABLE_SECONDS:
			continue
		event[times]["exposed"] = elapsed
		if curated:
			_curated_exposed += 1
			var now := Vector2(pacing_moving, elapsed)
			if _curated_first == null:
				_curated_first = {"pacing_moving": now.x, "elapsed": now.y}
			_curated_gap = _curated_gap.max(now - _curated_last)
			_curated_last = now
		else:
			event["provoked"] = span[2]
			_exposed += 1
			_provoked += int(event["provoked"])
			var now := _clocks()
			if _first_event == null:
				_first_event = _clock_row(now)
			_longest_gap = _longest_gap.max(now - _last_event)
			_last_event = now
		break


## Projection and level are shared by the event and pedestrian censuses.
static func on_level(at: Vector3, player_y: float) -> bool:
	return at.is_finite() and absf(at.y - player_y) <= LEVEL_GAP


static func projected(at: Vector3, cam: Camera3D, rect: Rect2, player_y: float) -> bool:
	return Traffic.projected_moment(at, cam, rect, player_y)


func _clocks() -> Vector3:
	var wall := (Time.get_ticks_usec() - _wall_start) * 0.000001 if _wall_start != 0 else elapsed
	return Vector3(moving, elapsed, wall)


static func _clock_row(times: Vector3) -> Dictionary:
	return {"moving": times.x, "elapsed": times.y, "wall": times.z}


func summary() -> Dictionary:
	var totals := {}
	var outcomes := {}
	var moments := {}
	for category in MOMENTS:
		moments[category] = {"prepared": 0, "exposed": 0, "responded": 0, "cleared": 0}
	for event: Dictionary in _events.values():
		var owner: StringName = event["owner"]
		var family: StringName = event["family"]
		if not totals.has(owner):
			totals[owner] = {}
		if not totals[owner].has(family):
			totals[owner][family] = {"eligible": 0, "prepared": 0, "placed": 0, "action": 0,
					"exposed": 0, "responded": 0, "cleared": 0, "independent": 0, "provoked": 0}
		var counts: Dictionary = totals[owner][family]
		for stage: String in event["times"]:
			counts[stage] += 1
		if event["times"].has("exposed"):
			counts["provoked" if event["provoked"] else "independent"] += 1
		var curated_counts: Dictionary = moments[event["category"]]
		for stage in ["prepared", "responded", "cleared"]:
			curated_counts[stage] += int(event["times"].has(stage))
		curated_counts["exposed"] += int(event["moment_times"].has("exposed"))
		outcomes["%s/%s/%s" % [owner, family, event["id"]]] = event
	var now := _clocks()
	var quiet := _curated_gap.max(Vector2(pacing_moving, elapsed) - _curated_last)
	return {"pacing_moving_seconds": pacing_moving, "curated": {"exposed": _curated_exposed,
				"by_category": moments, "first_readable_seconds": _curated_first,
				"longest_quiet_seconds": {"pacing_moving": quiet.x, "elapsed": quiet.y},
				"events_per_pacing_minute": 60.0 * _curated_exposed / pacing_moving if pacing_moving > 0.0 else null},
			"moving_seconds": moving, "elapsed_seconds": elapsed, "wall_seconds": now.z,
			"exposed": _exposed, "independent": _exposed - _provoked, "provoked": _provoked,
			"events_per_moving_minute": 60.0 * _exposed / moving if moving > 0.0 else null,
			"first_readable_seconds": _first_event, "longest_quiet_seconds": _clock_row(_longest_gap.max(now - _last_event)),
			"by_owner_family": totals, "instances": outcomes}
