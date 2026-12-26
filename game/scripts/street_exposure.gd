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
var run_seed := -1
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
var _no_room := {}


## Stable key within an owner's run. Anchor can be a ground-level point, several points
## representing one encounter, or a callable returning the current point(s). An empty/INF point
## is invisible. A transition into PLACED implies ELIGIBLE and PREPARED when they coincide.
## ACTION starts the exposure window. A response can happen before the instance has been seen.
## For a curated visual group, the first important points represent the required actors. A group that
## reads only together (a club) also sets how many of its points must be visible at once, and an
## `important` of 0 when any of them will do.
static func report(owner: StringName, family: StringName, id: Variant, stage: Stage,
		anchor: Variant = null, provoked := false, kind := "",
		moment := Moment.BACKGROUND, important := 1,
		minimum_visible := 1) -> void:
	if active == null:
		return
	active.record(owner, family, id, stage, anchor, provoked, kind, "", moment, important, minimum_visible)


## A timed action with no owner-side clear transition (a line, gesture, or one group's reaction).
## A live encounter keeps each new participant from the same source within merge_gap.
static func pulse(owner: StringName, family: StringName, source: Variant, anchor: Variant,
		seconds: float, provoked := false, merge_gap := 0.0, moment := Moment.BACKGROUND) -> String:
	if active == null:
		return ""
	return active.record_pulse(owner, family, source, anchor, seconds, provoked, merge_gap, moment)


## An owner was due, its kind was free, and no spot on the way could hold it.
static func no_room(owner: StringName, family: StringName) -> void:
	if active != null:
		var key := "%s/%s" % [owner, family]
		active._no_room[key] = int(active._no_room.get(key, 0)) + 1


## Only explicit sample seeds override the two event schedulers' ordinary randomized seeds.
static func seed_for(requested: int, offset: int) -> int:
	if requested >= 0 or active == null or active.run_seed < 0:
		return requested
	return active.run_seed + offset


## Owner setup arguments use the explicitly selected place stream or the owner's normal default.
static func place_owner_seed(default_seed: int, offset: int) -> int:
	if active == null or not active.place_mode or active.place_seed < 0:
		return default_seed
	return active.place_seed + offset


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
		moment := Moment.BACKGROUND, important := 1,
		minimum_visible := 1) -> void:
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
		_attach(key, anchor, INF, provoked, {}, important, minimum_visible)


func _attach(key: String, anchor: Variant, seconds: float, provoked: bool, line := {}, important := 1,
		minimum_visible := 1) -> void:
	if not _live.has(key):
		_live[key] = []
	_live[key].append({"anchor": anchor, "start": elapsed, "end": elapsed + seconds,
			"seen": false, "sampled": false, "provoked": provoked, "line": line,
			"important": important, "minimum_visible": minimum_visible, "moment_seen": false})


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
func sample(in_view: Callable, place_window := false) -> Array:
	var cues: Array = []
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
			elif place_window or broad or curated or (end == INF and _auto_clear.has(key)):
				if not _anchor_span(part, spans, visual, in_view, place_window or broad or curated):
					end = elapsed
			if end <= elapsed:
				parts.remove_at(i)
		if place_window and not spans.is_empty():
			cues.append({"key": key, "owner": event["owner"], "spans": spans})
		if broad:
			_credit(event, spans, false)
		if curated:
			_credit(event, visual, true)
		if parts.is_empty():
			_live.erase(key)
			if _auto_clear.erase(key):
				record(event["owner"], event["family"], event["id"], Stage.CLEARED)
	_last_sample = elapsed
	return cues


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
		var needed: int = part["minimum_visible"]
		if points is Vector3:
			any_visible = needed <= 1 and points.is_finite() and bool(in_view.call(points))
			important_visible = any_visible and required == 1
		elif points is Array or points is PackedVector3Array:
			var count := 0
			var seen := 0
			for i in points.size():
				var p: Vector3 = points[i]
				if p.is_finite() and in_view.call(p):
					count += 1
					any_visible = count >= needed
					seen += int(i < required)
				if any_visible and i >= required - 1:
					break
			important_visible = seen == required and any_visible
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
			"no_room": _no_room, "by_owner_family": totals, "instances": outcomes}


## Place windows use their own observations. The street route's elapsed-time credit is unchanged.
var place_mode := false
var place_seed := -1
var _window := {}
var _window_actions := {}
var _window_start := 0.0


func window_begin(id: String) -> void:
	_window = {"id": id, "seconds": 0.0, "frontage_seconds": 0.0, "samples": []}
	_window_actions.clear()
	_window_start = elapsed


## One observation per interval. Each registered identity contributes at most once per interval.
func window_sample(dt: float, actors: Array, cues: Array) -> void:
	var end := float(_window["seconds"]) + dt
	var groups := {}
	var totals := Vector4i.ZERO
	for actor: Dictionary in actors:
		var counts: Vector4i = actor["counts"]
		groups[actor["group"]] = counts
		totals += counts
	var spans_by_key := {}
	for cue: Dictionary in cues:
		var key: String = cue["key"]
		if not _window_actions.has(key):
			_window_actions[key] = {"owner": cue["owner"], "seconds": 0.0, "run": 0.0,
					"last_end": -INF, "longest": 0.0, "readable_spans": []}
		if not spans_by_key.has(key):
			spans_by_key[key] = []
		if not cue.has("spans"):
			spans_by_key[key].append(Vector2(end - dt, end))
		else:
			# Registry timestamps are on its elapsed clock. Rebase to this poll's window interval.
			for span: Array in cue["spans"]:
				var a := maxf(end - dt, end + float(span[0]) - elapsed)
				var b := minf(end, end + float(span[1]) - elapsed)
				if b > a:
					spans_by_key[key].append(Vector2(a, b))
	for key: String in spans_by_key:
		var spans: Array = spans_by_key[key]
		spans.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
		var action: Dictionary = _window_actions[key]
		for span: Vector2 in spans:
			_window_credit(action, span)
	_window["seconds"] = end
	var sample := {"groups": {}, "total": _place_counts(totals)}
	for group: String in groups:
		sample["groups"][group] = _place_counts(groups[group])
	_window["samples"].append(sample)


func window_frontage(visible: bool, dt: float, forecourt_visible := false, forecourt_people := 0,
		pending_sectors := 0) -> void:
	if visible:
		_window["frontage_seconds"] += dt
	var sample: Dictionary = _window["samples"].back()
	sample["frontage_projected"] = visible
	sample["forecourt_projected"] = forecourt_visible
	sample["forecourt_people"] = forecourt_people
	sample["pending_sectors"] = pending_sectors


## Merge overlapping participant spans and restart continuity after each visibility miss.
func _window_credit(action: Dictionary, span: Vector2) -> void:
	var start := maxf(span.x, float(action["last_end"]))
	if span.y <= start:
		return
	var previous := float(action["run"]) if start <= float(action["last_end"]) + 0.00001 else 0.0
	var added := span.y - start
	action["seconds"] += added
	action["run"] = previous + added
	action["last_end"] = span.y
	action["longest"] = maxf(action["longest"], action["run"])
	if float(action["run"]) + 0.000001 >= READABLE_SECONDS:
		var readable: Array = action["readable_spans"]
		if previous + 0.000001 < READABLE_SECONDS:
			readable.append(Vector2(span.y - float(action["run"]), span.y))
		else:
			var last: Vector2 = readable.back()
			readable[-1] = Vector2(last.x, span.y)


func window_report() -> Dictionary:
	var owners := {}
	for key: String in _events:
		var event: Dictionary = _events[key]
		var times: Dictionary = event["times"]
		# An action already live at entry is eligible. Retain stage transitions within the window.
		var overlaps := times.has("action") and float(times["action"]) <= elapsed \
				and float(times.get("cleared", INF)) >= _window_start
		var owner := _window_owner(owners, event["owner"])
		for stage: String in ["eligible", "placed", "action", "responded"]:
			if times.has(stage) and (float(times[stage]) >= _window_start \
					or (overlaps and stage != "responded")):
				owner[stage] += 1
	var continuous := 0
	var exposed := 0
	var readable_spans: Array[Vector2] = []
	var actions := {}
	for key: String in _window_actions:
		var action: Dictionary = _window_actions[key]
		var owner := _window_owner(owners, action["owner"])
		if float(action["seconds"]) + 0.000001 >= READABLE_SECONDS:
			owner["exposed"] += 1
			exposed += 1
		if not action["readable_spans"].is_empty():
			owner["continuous"] += 1
			continuous += 1
			readable_spans.append_array(action["readable_spans"])
		actions[key] = {"owner": action["owner"], "visible_seconds": action["seconds"],
				"longest_continuous_seconds": action["longest"]}
	readable_spans.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	var covered := 0.0
	var gap := 0.0
	for span: Vector2 in readable_spans:
		gap = maxf(gap, span.x - covered)
		covered = maxf(covered, span.y)
	var out := _window.duplicate()
	out["actions"] = actions
	out["by_owner"] = owners
	out["exposed"] = exposed
	out["continuous"] = continuous
	out["longest_quiet_seconds"] = maxf(gap, float(_window["seconds"]) - covered)
	return out


static func _window_owner(owners: Dictionary, owner: String) -> Dictionary:
	if not owners.has(owner):
		owners[owner] = {"eligible": 0, "placed": 0, "action": 0, "exposed": 0, "responded": 0, "continuous": 0}
	return owners[owner]


static func _place_counts(counts: Vector4i) -> Dictionary:
	return {"view": counts.x, "ahead": counts.y, "visible_ahead": counts.z, "local": counts.w}


## Same-level projected and forward half-disc counts share a single set of people.
static func place_person(at: Vector3, player: Vector3, ahead: Vector2, seen: bool,
		frontage: Vector3, radius: float) -> Vector4i:
	if not on_level(at, player.y):
		return Vector4i.ZERO
	var delta := Vector2(at.x - player.x, at.z - player.z)
	var front := delta.dot(ahead) > 0.0 and delta.length_squared() <= 900.0
	var local := seen and on_level(at, frontage.y) \
			and Vector2(at.x - frontage.x, at.z - frontage.z).length_squared() <= radius * radius
	return Vector4i(int(seen), int(front), int(seen and front), int(local))


## Read the submitted transform records of a visible human batch at the current camera.
static func exposure_points(node: MultiMeshInstance3D, buf: PackedFloat32Array, camera_at: Vector3,
		first := 0, last := -1, excluded_shape := -1) -> PackedVector3Array:
	var points := PackedVector3Array()
	if node == null or not node.is_inside_tree() or not node.is_visible_in_tree() or node.multimesh == null:
		return points
	var world := node.global_transform
	if node.visibility_range_begin > 0.0 or node.visibility_range_end > 0.0:
		var distance := camera_at.distance_to(world * node.multimesh.get_aabb().get_center())
		if (node.visibility_range_begin > 0.0 and distance < node.visibility_range_begin - node.visibility_range_begin_margin) \
				or (node.visibility_range_end > 0.0 and distance > node.visibility_range_end + node.visibility_range_end_margin):
			return points
	var count := node.multimesh.visible_instance_count
	if count < 0:
		count = node.multimesh.instance_count
	if last >= 0:
		count = last  # named slots: the people's set draws its living ones only (instance_buffers.gd `living`)
	for i in range(first * 16, mini(count * 16, buf.size()), 16):
		if Vector3(buf[i], buf[i + 4], buf[i + 8]).is_zero_approx() \
				or Vector3(buf[i + 1], buf[i + 5], buf[i + 9]).is_zero_approx() \
				or Vector3(buf[i + 2], buf[i + 6], buf[i + 10]).is_zero_approx():
			continue
		if excluded_shape >= 0 and is_equal_approx(buf[i + 15], float(excluded_shape)):
			continue
		points.append(world * Vector3(buf[i + 3], buf[i + 7], buf[i + 11]))
	return points
