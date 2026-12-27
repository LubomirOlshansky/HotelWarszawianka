extends SceneTree
## One isolated floor 38 Cup, from the lobby through the incident replay when the Cup records one.
##   godot --path game --rendering-method mobile --disable-vsync --resolution 1920x1080 --quit-after 1800000 --script res://tools/bench_chair3d.gd -- --nosave
## --seed=N (default 2008), --pilot=fast|drift|ordinary (default fast), --off=shadow+fog+… mirror the phone bench.
## --tier=low|medium|high|ultra selects the floor profile (default high).
## --rules=reference|v2 and --level=intern|specialist|director select the Cup setup.
## --refresh-hz=N overrides the display rate for the cadence estimate. --timeout=SECONDS defaults to 180.
## Compare the RACE wall p50 across identical runs. The world and parent viewport timings are reported separately.

const Floor := preload("res://scripts/chair3d/floor.gd")
const Tiers := preload("res://scripts/tiers.gd")
const SharedArt := preload("res://scripts/chair3d/shared_art.gd")
const CupRules := preload("res://scripts/chair3d/cup_rules.gd")

const PHASES: Array[Floor.Phase] = [Floor.Phase.MENU, Floor.Phase.COUNT, Floor.Phase.RACE,
	Floor.Phase.PROMO, Floor.Phase.REPLAY]
const SWITCHES := ["scale", "msaa", "shadow", "fog", "cloth", "anim", "view", "tape", "floor", "office", "city", "dynamic", "props"]
## Give render counters and buffered GPU timestamps time to catch up after a phase transition.
const RENDER_WARMUP_FRAMES := 3

var _floor: Floor
var _course: RID
var _parent: RID
var _phases: Dictionary[Floor.Phase, PhaseSamples] = {}
var _last_phase := Floor.Phase.OFF
var _phase_frames := 0
var _last_draw_usec := 0
var _opened_usec := 0
var _deadline_usec := 0
var _first_playable_usec := 0
var _refresh_hz := 0.0
var _checked_art := false
var _incident_requested := false


func _initialize() -> void:
	call_deferred("_setup")


func _finalize() -> void:
	if _deadline_usec > 0:
		_fail("engine quit before the benchmark finished")


func _setup() -> void:
	var seed := 2008
	var pilot := "fast"
	var rules := CupRules.REFERENCE
	var level := CupRules.DEFAULT_LEVEL
	var tier := Tiers.HIGH
	var off := PackedStringArray()
	var refresh := DisplayServer.screen_get_refresh_rate()
	var timeout := 180.0
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--seed="):
			var value := arg.trim_prefix("--seed=")
			if not value.is_valid_int() or int(value) <= 0 or int(value) > 0xffffffff:
				_fail("expected --seed=N in 1..4294967295")
				return
			seed = int(value)
		elif arg.begins_with("--pilot="):
			pilot = arg.trim_prefix("--pilot=")
		elif arg.begins_with("--rules="):
			rules = CupRules.rules_name(arg.trim_prefix("--rules="))
		elif arg.begins_with("--level="):
			level = arg.trim_prefix("--level=")
		elif arg.begins_with("--tier="):
			tier = Tiers.floor38_flag(arg.trim_prefix("--tier="))
			if tier < 0:
				_fail("expected --tier=low|medium|high|ultra")
				return
		elif arg.begins_with("--off="):
			off = arg.trim_prefix("--off=").split("+", false)
		elif arg.begins_with("--refresh-hz=") or arg.begins_with("--timeout="):
			var value := arg.get_slice("=", 1)
			if not value.is_valid_float() or not is_finite(float(value)) or float(value) <= 0.0:
				_fail("expected a positive number in %s" % arg)
				return
			if arg.begins_with("--refresh-hz="):
				refresh = float(value)
			else:
				timeout = float(value)
	if pilot not in ["fast", "drift", "ordinary"]:
		_fail("expected --pilot=fast|drift|ordinary")
		return
	if rules not in CupRules.FIELD_REVISIONS or level not in CupRules.LEVELS:
		_fail("expected --rules=reference|v2 and --level=intern|specialist|director")
		return
	for feature: String in off:
		if feature not in SWITCHES:
			_fail("unknown feature in --off: %s" % feature)
			return
	_refresh_hz = refresh
	_floor = Floor.new()
	_floor.auto = pilot
	_floor.auto_seed = seed
	_floor.cup_rules = rules
	_floor.cup_level = level
	_floor.off = off
	_floor.forced_tier = tier
	_floor.pause_on_focus = false
	_floor.hold_card = true
	root.add_child(_floor)
	for phase: Floor.Phase in PHASES:
		_phases[phase] = PhaseSamples.new()
	_opened_usec = Time.get_ticks_usec()
	_deadline_usec = _opened_usec + roundi(timeout * 1000000.0)
	_floor.open()
	_course = _floor._vp.get_viewport_rid()
	_parent = root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(_course, true)
	RenderingServer.viewport_set_measure_render_time(_parent, true)
	RenderingServer.frame_post_draw.connect(_sample)
	print("bench_chair3d: renderer=%s cap_fps=%d (0=uncapped) vsync_mode=%d refresh_hz=%s" % [
		RenderingServer.get_current_rendering_method(), Engine.max_fps, DisplayServer.window_get_vsync_mode(),
		"%.2f" % _refresh_hz if _refresh_hz > 0.0 else "unmeasured"])


func _process(_dt: float) -> bool:
	if _deadline_usec == 0:
		return false
	if Time.get_ticks_usec() >= _deadline_usec:
		_report()
		return _fail("timed out in %s" % Floor.Phase.keys()[_floor.phase])
	if not _checked_art and SharedArt.settled():
		var failures := SharedArt.failed()
		if not failures.is_empty():
			return _fail("missing art: %s" % ", ".join(failures))
		_checked_art = true
	if _floor.phase == Floor.Phase.PROMO and _floor.promo_t >= Floor.AUTO_PROMO_S:
		_floor.end_promotion()
	elif _floor.phase == Floor.Phase.CARD:
		if not _incident_requested:
			_incident_requested = true
			_floor.press("incident")
			if _floor.phase == Floor.Phase.REPLAY:
				return false
		_report()
		if not bool(_floor.result.get("finished", false)) or _phases[Floor.Phase.RACE].wall_ms.is_empty():
			return _fail("no completed, measured Cup")
		_deadline_usec = 0
		print("bench_chair3d: OK")
		quit(0)
		return true
	return false


## Measure completed draws so phase labels match the scene that was drawn. Keep wall intervals within
## a phase and omit the loading menu from the settled MENU samples. Startup is timed separately.
func _sample() -> void:
	var now := Time.get_ticks_usec()
	var phase := _floor.phase
	if phase != _last_phase:
		_phase_frames = 0
		_last_draw_usec = 0
		_last_phase = phase
	if not _phases.has(phase) or _floor._loading or _floor.menu.preparing:
		return
	if phase == Floor.Phase.RACE and _first_playable_usec == 0:
		_first_playable_usec = now - _opened_usec
	var sample := _phases[phase]
	if _last_draw_usec > 0:
		sample.wall_ms.append((now - _last_draw_usec) / 1000.0)
	_last_draw_usec = now
	_phase_frames += 1
	if _phase_frames <= RENDER_WARMUP_FRAMES:
		return
	var total := sample.parent.record(_parent)
	if _floor._view.is_visible_in_tree():
		total += sample.course.record(_course)
	sample.max_draws = maxi(sample.max_draws, total)


func _report() -> void:
	_report_viewport("course", _floor._vp)
	_report_viewport("parent", root)
	print("bench_chair3d: art_load_ms=%s stage_build_ms=%s first_playable_ms=%s (open to first GO draw)" % [
		"%.2f" % (_floor.art_load_usec / 1000.0) if not _floor._loading else "unmeasured",
		"%.2f" % (_floor.stage_build_usec / 1000.0) if _floor.stage_build_usec > 0 else "unmeasured",
		"%.2f" % (_first_playable_usec / 1000.0) if _first_playable_usec > 0 else "unmeasured"])
	for phase: Floor.Phase in PHASES:
		var sample := _phases[phase]
		var label: String = Floor.Phase.keys()[phase]
		var wall := sample.wall_ms
		if wall.is_empty():
			print("bench_chair3d: %s no frame intervals" % label)
			continue
		wall.sort()
		print("bench_chair3d: %s intervals=%d wall_ms p50=%.2f p95=%.2f p99=%.2f worst=%.2f estimated_missed_refreshes=%s max_sampled_draws=%d" % [
			label, wall.size(), _percentile(wall, .50), _percentile(wall, .95), _percentile(wall, .99),
			wall[-1], _missed_refreshes(wall), sample.max_draws])
		sample.course.report(label, "course")
		sample.parent.report(label, "parent")


func _report_viewport(label: String, viewport: Viewport) -> void:
	var size := Vector2i(viewport.get_texture().get_size())
	print("bench_chair3d: %s rid=%s size=%dx%d scale_3d=%.3f" % [
		label, viewport.get_viewport_rid(), size.x, size.y, viewport.scaling_3d_scale])


func _percentile(sorted: PackedFloat32Array, q: float) -> float:
	return sorted[ceili(q * sorted.size()) - 1]


## Estimate missed display slots from wall cadence, rounded to the nearest refresh interval.
func _missed_refreshes(wall: PackedFloat32Array) -> String:
	if _refresh_hz <= 0.0:
		return "unmeasured"
	var missed := 0
	for ms: float in wall:
		missed += maxi(0, roundi(ms * _refresh_hz / 1000.0) - 1)
	var slots := wall.size() + missed
	return "%d/%d (%.2f%%)" % [missed, slots, 100.0 * missed / slots]


func _fail(reason: String) -> bool:
	_deadline_usec = 0
	printerr("bench_chair3d: FAIL ", reason)
	quit(1)
	return true


class PhaseSamples:
	var wall_ms := PackedFloat32Array()
	var max_draws := 0
	var course := ViewportSamples.new()
	var parent := ViewportSamples.new()


class ViewportSamples:
	const PASSES: Array[RenderingServer.ViewportRenderInfoType] = [
		RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE,
		RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW,
		RenderingServer.VIEWPORT_RENDER_INFO_TYPE_CANVAS,
	]

	var _frames := 0
	var _draws := PackedInt64Array([0, 0, 0])
	var _primitives := PackedInt64Array([0, 0])
	var _cpu_ms := 0.0
	var _cpu_frames := 0
	var _gpu_ms := 0.0
	var _gpu_frames := 0

	func record(rid: RID) -> int:
		var total := 0
		for i in PASSES.size():
			var draws := RenderingServer.viewport_get_render_info(rid, PASSES[i], RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
			total += draws
			_draws[i] += draws
			if i < _primitives.size():
				_primitives[i] += RenderingServer.viewport_get_render_info(rid, PASSES[i], RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)
		var cpu := RenderingServer.viewport_get_measured_render_time_cpu(rid)
		var gpu := RenderingServer.viewport_get_measured_render_time_gpu(rid)
		if cpu > 0.0:
			_cpu_ms += cpu
			_cpu_frames += 1
		if gpu > 0.0:
			_gpu_ms += gpu
			_gpu_frames += 1
		_frames += 1
		return total

	func report(phase: String, label: String) -> void:
		if _frames == 0:
			print("bench_chair3d: %s %s render samples=0" % [phase, label])
			return
		var n := float(_frames)
		print("bench_chair3d: %s %s render samples=%d mean_draws visible=%.1f shadow=%.1f canvas=%.1f mean_primitives visible=%.0f shadow=%.0f render_cpu_ms=%s render_gpu_ms=%s" % [
			phase, label, _frames, _draws[0] / n, _draws[1] / n, _draws[2] / n,
			_primitives[0] / n, _primitives[1] / n, _timing(_cpu_ms, _cpu_frames), _timing(_gpu_ms, _gpu_frames)])

	func _timing(sum_ms: float, frames: int) -> String:
		return "%.3f (%d/%d measured)" % [sum_ms / frames, frames, _frames] if frames > 0 else "unmeasured"
