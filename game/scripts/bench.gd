extends RefCounted
## Loop 2b: what a frame costs, for the `--bench` and `--probe` flags and the BENCH button
## on the performance overlay (the phone's own numbers). main.gd calls `sample()` once a
## frame while measuring; `report()` sums it up and `text()` writes it as plain lines (the
## console, the result card and the clipboard).
##
## Measured: wall-clock frame times (average, 1 % low = the slowest 1 % of frames, worst,
## late frames: loop G1, more than 1 ms over the frame interval; the refreshes missed, what the
## governor reads; fps in 10 s pieces for throttling); the main thread's
## frame split from the engine's own signals: physics (physics_frame -> process_frame:
## the scripts' _physics_process and the physics step), process (process_frame ->
## frame_pre_draw: every _process, the 2D redraws) and draw (frame_pre_draw ->
## frame_post_draw: building and submitting the frame; it grows when the GPU is behind,
## the only GPU hint on Metal); the 3D view's render CPU and GPU time (GPU only on Vulkan:
## Metal has no timestamps in Godot 4.7); draw calls / objects / triangles of the pixel
## image's main pass and its shadow pass and the 2D pass, the scripts' time by system,
## memory and the pipeline compilations during the run.

const Governor := preload("res://scripts/governor.gd")
const MB := 1048576.0

## The pixel image's viewport (main and shadow pass) and the screen's (the 2D pass).
var view_rid: RID
var screen_rid: RID
## label -> [object, property, reset]: per-frame script costs in µs (reset: an accumulator
## the bench zeroes after reading; else the value of the last frame).
var systems := {}
## Extra per-frame counts to average: label -> Callable returning a number.
var counts := {}
## Free text for the card's header lines (settings, device).
var header := PackedStringArray()
## Loop G1: lines for the card after the frame-time lines (the governor's state).
var notes := PackedStringArray()
## Loop G1: the last frame's wall-clock time and the main thread's CPU work in it (physics +
## process), in ms, for the governor (main.gd reads them once a frame).
var last_ms := 0.0
var last_cpu := 0.0
var _discard_draw_interval := false
## Loop G1: a frame is late when it is more than this past the frame interval (loop 2b counted
## 0.5 ms past it). The card also counts the refreshes the run missed against the display's
## clock (governor.gd miss_step), what the governor reads: on the iPhone 11 1.6–16 % of frames
## came 1–8 ms late and the next as much early, with every refresh drawn.
const LATE_MARGIN := 1.0
## Loop 2b's measure, still printed beside the new one so old cards compare.
const OLD_MARGIN := 0.5

var frames := PackedFloat32Array()
var _last_usec := 0
var _sum := {}
var _n := 0
var _t0 := 0
var _pipelines0 := 0
## The frame's phases on the main thread (µs ticks) and their sums while measuring.
var _phys0 := 0
var _proc0 := 0
var _pre := 0
var _last_post := 0
var _phase := {"physics": 0.0, "process": 0.0, "draw": 0.0}
var _measuring := false
## Opt in for the moving diagnostic only. The ordinary card keeps just its sums.
var profile := false
var _samples := {}
var _ticks := 0
var _ticks_at := 0
## The same split summed for the performance overlay since it last read it (`take_live`).
var _live := {"frames": 0, "ms": 0.0, "worst": 0.0, "physics": 0.0, "process": 0.0, "draw": 0.0}


var _tree: SceneTree


## Listen to the engine's frame signals (once); `unhook()` before the game quits (the
## RenderingServer outlives this object).
func hook(tree: SceneTree) -> void:
	_tree = tree
	for k: int in 2:
		var mark := Mark.new()
		mark.bench = self
		mark.key = ["first", "last"][k]
		mark.process_mode = Node.PROCESS_MODE_ALWAYS
		mark.process_priority = [-1000000, 1000000][k]
		mark.process_physics_priority = mark.process_priority
		tree.root.add_child.call_deferred(mark)
	tree.physics_frame.connect(_on_physics)
	tree.process_frame.connect(_on_process)
	RenderingServer.frame_pre_draw.connect(_on_pre_draw)
	RenderingServer.frame_post_draw.connect(_on_post_draw)


func unhook() -> void:
	if _tree == null:
		return
	_tree.physics_frame.disconnect(_on_physics)
	_tree.process_frame.disconnect(_on_process)
	RenderingServer.frame_pre_draw.disconnect(_on_pre_draw)
	RenderingServer.frame_post_draw.disconnect(_on_post_draw)
	_tree = null


func _on_physics() -> void:
	if _phys0 <= _last_post:
		_phys0 = Time.get_ticks_usec()


func _on_process() -> void:
	_proc0 = Time.get_ticks_usec()


func _on_pre_draw() -> void:
	_pre = Time.get_ticks_usec()


func _on_post_draw() -> void:
	_record_post_draw(Time.get_ticks_usec())


func _record_post_draw(post: int) -> void:
	if _proc0 > _last_post:
		var phys := (_proc0 - _phys0) / 1000.0 if _phys0 > _last_post else 0.0
		var proc := (_pre - _proc0) / 1000.0
		var draw := (post - _pre) / 1000.0
		if _measuring:
			_phase["physics"] += phys
			_phase["process"] += proc
			_phase["draw"] += draw
			if profile:
				_observe("physics_ms", phys)
				_observe("process_ms", proc)
				_observe("submit_ms", draw)
				if _mark.size() == 4:
					var had_tick := _phys0 > _last_post
					_observe("p1 before the physics scripts", (_mark["phys_first"] - _phys0) / 1000.0 if had_tick else 0.0)
					_observe("p2 physics scripts", (_mark["phys_last"] - _mark["phys_first"]) / 1000.0 if had_tick else 0.0)
					_observe("p3 physics engine and deferred calls", (_proc0 - _mark["phys_last"]) / 1000.0 if had_tick else 0.0)
					_observe("p4 before the process scripts", (_mark["proc_first"] - _proc0) / 1000.0)
					_observe("p5 process scripts", (_mark["proc_last"] - _mark["proc_first"]) / 1000.0)
					_observe("p6 deferred calls before the draw", (_pre - _mark["proc_last"]) / 1000.0)
					_observe("nodes", Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
					_observe("resources", Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT))
					_observe("static MB", Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0)
					_observe("video MB", Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0)
					_observe("canvas pipelines", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_CANVAS))
					var pipes := LoadYield.pipeline_counts()
					for pk: int in pipes.size():
						_observe("pipelines %d" % pk, pipes[pk])
		var frame := (post - _last_post) / 1000.0
		last_ms = frame if _last_post > 0 and not _discard_draw_interval else 0.0
		_discard_draw_interval = false
		last_cpu = phys + proc
		_live["frames"] += 1
		_live["ms"] += frame
		_live["worst"] = maxf(_live["worst"], frame)
		_live["physics"] += phys
		_live["process"] += proc
		_live["draw"] += draw
	_last_post = post


## A blocking load breaks continuity now and invalidates the draw interval still in progress.
func discard_load_frame() -> void:
	last_ms = 0.0
	_discard_draw_interval = true


## A second process tick without a new draw has no new wall interval.
func take_frame_ms() -> float:
	var ms := last_ms
	last_ms = 0.0
	return ms


## The overlay's numbers since it last asked: frames, average and worst frame (ms), and the
## main thread's physics / process / draw (ms a frame).
func take_live() -> Dictionary:
	var n := maxf(_live["frames"], 1)
	var out := {"frames": _live["frames"], "ms": _live["ms"] / n, "worst": _live["worst"],
			"physics": _live["physics"] / n, "process": _live["process"] / n, "draw": _live["draw"] / n}
	_live = {"frames": 0, "ms": 0.0, "worst": 0.0, "physics": 0.0, "process": 0.0, "draw": 0.0}
	return out


## The draw calls, objects and triangles of the last frame: the pixel image's main and shadow
## passes, the 2D pass, and the totals the engine counts.
func passes() -> Dictionary:
	var out := {}
	for pass_name in ["main", "shadow"]:
		var type := RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE if pass_name == "main" \
				else RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW
		out[pass_name + "_draws"] = RenderingServer.viewport_get_render_info(view_rid, type,
				RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
		out[pass_name + "_tris"] = RenderingServer.viewport_get_render_info(view_rid, type,
				RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)
	out["canvas_draws"] = RenderingServer.viewport_get_render_info(screen_rid,
			RenderingServer.VIEWPORT_RENDER_INFO_TYPE_CANVAS, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
	out["all_draws"] = int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	out["all_objects"] = int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))
	out["all_tris"] = int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	return out


func start() -> void:
	frames = PackedFloat32Array()
	_sum = {}
	_n = 0
	_resume_sampling()
	_t0 = _last_usec
	_pipelines0 = _pipelines()
	_phase = {"physics": 0.0, "process": 0.0, "draw": 0.0}
	_samples.clear()
	_ticks = 0


func _resume_sampling() -> void:
	_last_usec = Time.get_ticks_usec()
	_ticks_at = Engine.get_physics_frames()
	_measuring = true
	for k in systems:
		var s: Array = systems[k]
		if s[2] and is_instance_valid(s[0]):
			s[0].set(s[1], 0)


## The live drive scores moving intervals only. A parked car cannot earn
## refreshes or play time. Resume on a fresh wall and physics boundary.
const LIVE_CAP := 30
const LIVE_SPEED := 2.0


## The live drive will rebase both counters at its next moving frame.
func interrupt_live() -> void:
	_measuring = false


func sample_live(cap: int, speed: float) -> float:
	if cap != LIVE_CAP:
		return -1.0
	if speed < LIVE_SPEED:
		interrupt_live()
		return 0.0
	if not _measuring:
		_resume_sampling()
		return 0.0
	sample()
	return frames[-1] * 0.001


## Call once a frame (at the start of main.gd's _process) while measuring.
func sample() -> void:
	var now := Time.get_ticks_usec()
	frames.append((now - _last_usec) / 1000.0)
	_last_usec = now
	_n += 1
	if profile:
		var ticks := Engine.get_physics_frames()
		_observe("ticks", ticks - _ticks_at)
		_ticks += ticks - _ticks_at
		_ticks_at = ticks
	_add("gpu", RenderingServer.viewport_get_measured_render_time_gpu(view_rid))
	_add("render_cpu", RenderingServer.viewport_get_measured_render_time_cpu(view_rid)
			+ RenderingServer.get_frame_setup_time_cpu())
	for pass_name in ["main", "shadow"]:
		var type := RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE if pass_name == "main" \
				else RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW
		_add(pass_name + "_draws", RenderingServer.viewport_get_render_info(view_rid, type,
				RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME))
		_add(pass_name + "_objects", RenderingServer.viewport_get_render_info(view_rid, type,
				RenderingServer.VIEWPORT_RENDER_INFO_OBJECTS_IN_FRAME))
		_add(pass_name + "_tris", RenderingServer.viewport_get_render_info(view_rid, type,
				RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME))
	_add("canvas_draws", RenderingServer.viewport_get_render_info(screen_rid,
			RenderingServer.VIEWPORT_RENDER_INFO_TYPE_CANVAS, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME))
	# The totals the performance overlay shows (every viewport and pass, the 2D one too).
	_add("all_draws", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	_add("all_objects", Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))
	_add("all_tris", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	for k in systems:
		var s: Array = systems[k]
		if not is_instance_valid(s[0]):
			continue
		_add("us:" + k, float(s[0].get(s[1])))
		if s[2]:
			s[0].set(s[1], 0)
	for k in counts:
		_add("n:" + k, float((counts[k] as Callable).call()))


func _add(key: String, v: float) -> void:
	_sum[key] = _sum.get(key, 0.0) + v
	if profile:
		_observe(key, v)


func _observe(key: String, v: float) -> void:
	if not _samples.has(key):
		_samples[key] = PackedFloat32Array()
	_samples[key].append(v)


## What the slow frames have in common (a profile run only): the mean of every measured value over the
## slowest tenth of the frames and over the middle half, so a cost that only the slow ones carry shows. The
## physics step is measured at the end of the frame it opened, one entry later than the interval it is in.
func slow_frames() -> Dictionary:
	var order: Array = range(frames.size())
	order.sort_custom(func(a: int, b: int) -> bool: return frames[a] < frames[b])
	var n := order.size()
	var middle: Array = order.slice(n / 4, n - n / 4)
	var slow: Array = order.slice(n - maxi(1, n / 10))
	var out := {"frame_ms": [_mean_at(frames, middle), _mean_at(frames, slow)]}
	for key: String in _samples:
		var shift := 1 if key == "physics_ms" else 0
		var pair := [_mean_at(_samples[key], middle, shift), _mean_at(_samples[key], slow, shift)]
		if pair != [0.0, 0.0]:
			out[key] = pair
	return out


static func _mean_at(values: PackedFloat32Array, at: Array, shift := 0) -> float:
	var sum := 0.0
	var n := 0
	for i: int in at:
		if i + shift < values.size():
			sum += values[i + shift]
			n += 1
	return snappedf(sum / maxi(n, 1), 0.001)


## TEST ONLY (stall probe): the longest frames with everything sampled in them. Values of the row before and after
## are in the line too, as a sample can land one row off.
func long_frames(count: int) -> Array:
	var order := range(frames.size())
	order.sort_custom(func(a: int, b: int) -> bool: return frames[a] > frames[b])
	var out := []
	for i: int in order.slice(0, count):
		var t := 0.0
		for k: int in i:
			t += frames[k]
		var got := {}
		for key: String in _samples:
			var v: PackedFloat32Array = _samples[key]
			var near := []
			for k: int in [i - 1, i, i + 1]:
				near.append(snappedf(v[k], 0.1) if k >= 0 and k < v.size() else -1.0)
			var us := key.begins_with("us:")
			if (us and near.max() > 1500.0) or (not us and near.max() != near.min() and not key.begins_with("n:traffic")):
				got[key] = near
		out.append([i, snappedf(frames[i], 0.1), snappedf(t / 1000.0, 0.01), got])
	return out


## TEST ONLY: marks the first and last script of each phase, so that the engine's own part shows.
class Mark extends Node:
	var bench: Object
	var key := ""
	func _physics_process(_d: float) -> void:
		bench._mark["phys_" + key] = Time.get_ticks_usec()
	func _process(_d: float) -> void:
		bench._mark["proc_" + key] = Time.get_ticks_usec()


var _mark := {}


## Consecutive frames in order, short lines for a phone's log: interval, physics, process, submit, GPU (ms), ticks.
func frame_rows(count: int, per_line := 40) -> PackedStringArray:
	var out := PackedStringArray()
	var keys := ["physics_ms", "process_ms", "submit_ms", "gpu", "ticks"]
	var line := PackedStringArray()
	for i in mini(count, frames.size()):
		var row := PackedStringArray(["%.1f" % frames[i]])
		for key: String in keys:
			var values: PackedFloat32Array = _samples.get(key, PackedFloat32Array())
			var at := i + (1 if key == "physics_ms" else 0)
			row.append("%.1f" % values[at] if at < values.size() else "-")
		line.append("/".join(row))
		if line.size() == per_line:
			out.append(" ".join(line))
			line.clear()
	if not line.is_empty():
		out.append(" ".join(line))
	return out


static func distribution(values: PackedFloat32Array) -> Dictionary:
	if values.is_empty():
		return {}
	var sorted := values.duplicate()
	sorted.sort()
	return {"median": sorted[(sorted.size() - 1) / 2], "p95": sorted[ceili(sorted.size() * 0.95) - 1], "max": sorted[-1]}


func _avg(key: String) -> float:
	return _sum.get(key, 0.0) / maxf(_n, 1)


static func _pipelines() -> int:
	var n := 0
	for m in [Performance.PIPELINE_COMPILATIONS_CANVAS, Performance.PIPELINE_COMPILATIONS_MESH,
			Performance.PIPELINE_COMPILATIONS_SURFACE, Performance.PIPELINE_COMPILATIONS_DRAW,
			Performance.PIPELINE_COMPILATIONS_SPECIALIZATION]:
		n += int(Performance.get_monitor(m))
	return n


## The run summed up (times in ms, memory in MB).
func report(budget_ms := 1000.0 / 60.0) -> Dictionary:
	var r := {}
	var n := frames.size()
	var total := 0.0
	for f in frames:
		total += f
	var sorted := frames.duplicate()
	sorted.sort()
	var worst_n := maxi(1, n / 100)
	var slow := 0.0
	for i in worst_n:
		slow += sorted[n - 1 - i] if n > 0 else 0.0
	var over := 0
	var old_over := 0
	var missed := 0
	var debt := 0.0
	for f in frames:
		if f > budget_ms + LATE_MARGIN:
			over += 1
		if f > budget_ms + OLD_MARGIN:
			old_over += 1
		var step := Governor.miss_step(debt, f, budget_ms)
		debt = step.x
		missed += int(step.y)
	_measuring = false
	r["frames"] = n
	for k in _phase:
		r[k] = _phase[k] / maxf(n, 1)
	r["seconds"] = total / 1000.0
	r["ms"] = total / maxf(n, 1)
	r["fps"] = 1000.0 * n / maxf(total, 0.001)
	r["low1"] = 1000.0 / maxf(slow / worst_n, 0.001)
	r["worst"] = sorted[n - 1] if n > 0 else 0.0
	r["budget"] = budget_ms
	r["over"] = 100.0 * over / maxf(n, 1)
	r["old_over"] = 100.0 * old_over / maxf(n, 1)
	r["missed"] = missed
	r["missed_share"] = 100.0 * missed / maxf(n + missed, 1)
	# fps in 10 s pieces: a phone that warms up slows down over the run.
	var pieces := PackedFloat32Array()
	var acc := 0.0
	var count := 0
	for f in frames:
		acc += f
		count += 1
		if acc >= 10000.0:
			pieces.append(1000.0 * count / acc)
			acc = 0.0
			count = 0
	if count > 30:
		pieces.append(1000.0 * count / acc)
	r["pieces"] = pieces
	for key in _sum:
		r[key] = _avg(key)
	r["pipelines"] = _pipelines() - _pipelines0
	r["mem_static"] = Performance.get_monitor(Performance.MEMORY_STATIC) / MB
	r["mem_video"] = Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / MB
	r["mem_texture"] = Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / MB
	r["mem_buffer"] = Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED) / MB
	var scripts := 0.0
	for k in systems:
		scripts += _avg("us:" + k) / 1000.0
	r["scripts"] = scripts
	if profile:
		r["physics_ticks"] = _ticks
		var samples := {"frame_ms": distribution(frames)}
		for key: String in _samples:
			samples[key] = distribution(_samples[key])
		r["distribution"] = samples
	return r


## Loop G1, for the log: the late frames by how late (over the interval + LATE_MARGIN, a second
## interval, two more) and the slowest ones with when they came (s into the run), so a stutter
## can be told from a few hitches.
func late_detail(budget_ms: float) -> String:
	var edges := [budget_ms + LATE_MARGIN, budget_ms * 1.5, budget_ms * 2.0 + LATE_MARGIN, budget_ms * 3.0 + LATE_MARGIN]
	var counts := [0, 0, 0, 0]
	var slow: Array = []
	var t := 0.0
	for f in frames:
		t += f
		for k in range(edges.size() - 1, -1, -1):
			if f > edges[k]:
				counts[k] += 1
				break
		if f > budget_ms * 1.5:
			slow.append([f, t / 1000.0])
	slow.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	var worst := PackedStringArray()
	for s in slow.slice(0, 12):
		worst.append("%.0f ms at %.1f s" % [s[0], s[1]])
	return "late frames of %d: %.1f-%.1f ms %d · %.1f-%.1f ms %d · %.1f-%.1f ms %d · over %.1f ms %d · slowest: %s" % [
			frames.size(), edges[0], edges[1], counts[0], edges[1], edges[2], counts[1], edges[2], edges[3], counts[2],
			edges[3], counts[3], ", ".join(worst) if not worst.is_empty() else "none"]


## Plain lines: the console, the BENCH card and the clipboard.
func text(r: Dictionary) -> String:
	var out := PackedStringArray(header)
	out.append("fps %.1f avg · 1%% low %.1f · worst frame %.1f ms · late %.1f%% (over %.1f ms) · missed refreshes %d (%.1f%%) · %d frames in %.0f s" % [
			r["fps"], r["low1"], r["worst"], r["over"], r["budget"] + LATE_MARGIN, r["missed"], r["missed_share"],
			r["frames"], r["seconds"]])
	var pieces := PackedStringArray()
	for p in r["pieces"]:
		pieces.append("%.0f" % p)
	# Loop G1: the notes (the governor) share the fps-per-10-s line, so the card fits the SE.
	var tail := " · ".join(notes)
	if pieces.size() > 1:
		out.append("fps per 10 s: " + " ".join(pieces) + (" · " + tail if tail != "" else ""))
	elif tail != "":
		out.append(tail)
	var gpu := "%.2f ms" % r["gpu"] if r["gpu"] > 0.0 else "n/a (Metal)"
	out.append("frame %.2f ms · main thread: process %.2f, physics %.2f, draw %.2f · 3D view: render CPU %.2f, GPU %s" % [
			r["ms"], r["process"], r["physics"], r["draw"], r["render_cpu"], gpu])
	out.append("draw calls %.0f · objects %.0f · triangles %.2f M (all passes, as the overlay counts them)" % [
			r["all_draws"], r["all_objects"], r["all_tris"] / 1e6])
	out.append("main pass: %.0f draws, %.0f objects, %.2f M tris · shadow pass: %.0f draws, %.0f objects, %.2f M tris · 2D: %.0f draws" % [
			r["main_draws"], r["main_objects"], r["main_tris"] / 1e6, r["shadow_draws"], r["shadow_objects"],
			r["shadow_tris"] / 1e6, r["canvas_draws"]])
	var parts := PackedStringArray()
	for k in systems:
		parts.append("%s %.2f" % [k, _avg("us:" + k) / 1000.0])
	# Wrapped at ~100 characters, so the card stays readable on a phone.
	var line := "scripts %.2f ms:" % r["scripts"]
	for part in parts:
		if line.length() + part.length() > 100:
			out.append(line)
			line = "  "
		line += (" " if line.ends_with(":") or line == "  " else " · ") + part
	out.append(line)
	if not counts.is_empty():
		var c := PackedStringArray()
		for k in counts:
			c.append("%s %.0f" % [k, _avg("n:" + k)])
		out.append(" · ".join(c))
	out.append("memory: static %.0f MB · video %.0f MB (textures %.0f, buffers %.0f) · %d pipeline compilations" % [
			r["mem_static"], r["mem_video"], r["mem_texture"], r["mem_buffer"], r["pipelines"]])
	return "\n".join(out)


## Loop 2b: the bench's sources, read off the game (main.gd `_make_stats`, moved here 2026-12-07 to
## make room in main.gd): what each system's script costs a frame, how many cars and people there are.
func wire(m: Node) -> void:
	view_rid = m.sv.get_viewport_rid()
	screen_rid = m.get_viewport().get_viewport_rid()
	if m.streamer != null:
		m.streamer.blocking_load.connect(discard_load_frame)
	if m.traffic != null:
		systems["traffic"] = [m.traffic, "last_usec", false]
		systems["traffic bodies"] = [m.traffic, "spent_usec", true]
		if m.traffic.bikes != null:
			systems["bike crashes"] = [m.traffic.bikes, "spent_usec", true]  # F 2026-12-20
		if m.soft_things != null:
			systems["soft things"] = [m.soft_things, "spent_usec", true]  # step 7
		systems["trams"] = [m.trams, "last_usec", false]
		if m.trains != null:
			systems["trains"] = [m.trains, "last_usec", false]
		systems["people"] = [m.walkers, "last_usec", false]
		systems["rivals"] = [m.rivals, "spent_usec", true]
		counts["cars on screen"] = func() -> int: return m.traffic.visible_count
		counts["driving"] = func() -> int: return m.traffic.drivers().size()
		# The share of measured frames with the town's manners on: 0 while a race holds the traffic
		# or with the switch off.
		counts["town manners %"] = func() -> int:
			var held: WeakRef = m.traffic._race_traffic_owner
			return 100 if m.traffic.town_manners and (held == null or held.get_ref() == null) else 0
		counts["people"] = func() -> int: return m.walkers.alive_count()
	if m.jobs != null:
		systems["jobs+eggs"] = [m, "_jobs_usec", false]
		systems["jobs physics"] = [m.jobs, "spent_usec", true]
		systems["rides physics"] = [m.rides, "spent_usec", true]  # loop 2d-1
	if m.notes != null:
		systems["notebook"] = [m.notes, "spent_usec", true]  # loop MW-1
	if m.city_sounds != null:
		systems["city sounds"] = [m.city_sounds, "spent_usec", true]  # loop MW-5
	if m.traffic_sounds != null:
		systems["traffic sounds"] = [m.traffic_sounds, "spent_usec", true]
	if m.crowds != null:
		systems["crowds"] = [m.crowds, "spent_usec", true]  # loop MW-3
	if m.life != null:
		systems["city life"] = [m.life, "spent_usec", true]  # loop MW-4
	if m.street_records != null:
		systems["street records"] = [m.street_records, "spent_usec", true]
	if m.daring != null:
		systems["daring physics"] = [m.daring, "spent_usec", true]
	if m.buses != null:
		systems["buses"] = [m.buses, "spent_usec", true]  # the night-buses loop
	if m.crazy_drivers != null:
		systems["crazy drivers"] = [m.crazy_drivers, "spent_usec", true]  # racer AI step 6b part 3: their fares
	if m.place_scenes != null:
		systems["place scenes"] = [m.place_scenes, "spent_usec", true]
	if m.crash_scenes != null:
		systems["crash scenes"] = [m.crash_scenes, "spent_usec", true]
	if m.road_life != null:
		systems["road life"] = [m.road_life, "spent_usec", true]
	if m.old_tram != null:
		systems["old tram"] = [m.old_tram, "spent_usec", true]  # the vintage-tram loop
	if m.campus_cart != null:
		systems["campus cart"] = [m.campus_cart, "spent_usec", true]  # the University guards' cart
	if m.storefronts != null:
		systems["storefronts"] = [m.storefronts, "spent_usec", true]  # loop MW-2
	if m.packs != null:
		systems["packs"] = [m.packs, "spent_usec", true]  # running clubs, cycling packs, raves
	if m.meet != null:
		systems["meet"] = [m.meet, "spent_usec", true]  # the night racing club
	if m.fans != null:
		systems["fans"] = [m.fans, "spent_usec", true]  # the fans by Stadion Leguminy
	if m.wellness != null:
		systems["wellness"] = [m.wellness, "spent_usec", true]  # sound healing, techno yoga, 40+ club, kung-fu
	if m.egg_book != null:
		systems["eggs+tape"] = [m, "_moments_usec", false]  # loop MW-6
	if m.districts != null:
		systems["districts"] = [m.districts, "spent_usec", true]  # loop 3h slice 1
	if m.syrenki != null:
		systems["syrenki"] = [m.syrenki, "spent_usec", true]  # loop 3h slice 2
	if m.garage != null:
		systems["garage"] = [m.garage, "spent_usec", true]  # the garage loop
	if m.first10 != null:
		systems["first10"] = [m.first10, "spent_usec", true]  # loop 3h slice 4
	if m.cassettes != null:
		systems["cassettes"] = [m.cassettes, "spent_usec", true]  # the first-10 polish
	systems["sound"] = [m.sfx, "last_usec", false]
	systems["hud+minimap"] = [m.hud, "spent_usec", true]
	systems["bubbles"] = [m.bubbles, "spent_usec", true]
	systems["dialogue"] = [m.dialogue, "spent_usec", true]
	systems["weather+time"] = [m, "_sky_usec", false]
	systems["car physics"] = [m.car, "spent_usec", true]
	systems["heli"] = [m.heli, "spent_usec", true]
	systems["game loop"] = [m, "_main_usec", false]
