extends RefCounted
## Opt-in bench and scene-check measurements. Times are monotonic elapsed milliseconds.

const PIPELINES := [Performance.PIPELINE_COMPILATIONS_MESH, Performance.PIPELINE_COMPILATIONS_SURFACE,
	Performance.PIPELINE_COMPILATIONS_DRAW, Performance.PIPELINE_COMPILATIONS_CANVAS,
	Performance.PIPELINE_COMPILATIONS_SPECIALIZATION]
const PIPELINE_NAMES := ["mesh", "surface", "draw", "canvas", "specialization"]
const DRAW := Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME
const PRIMITIVES := Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME
const VISIBLE := Viewport.RENDER_INFO_TYPE_VISIBLE
const SHADOW := Viewport.RENDER_INFO_TYPE_SHADOW
const CANVAS := Viewport.RENDER_INFO_TYPE_CANVAS

var stages := {}


func mark(stage: String, start: int) -> int:
	var now := Time.get_ticks_usec()
	stages[stage] = (now - start) / 1000.0
	return now


static func pipelines() -> PackedInt64Array:
	var counts := PackedInt64Array()
	for monitor: Performance.Monitor in PIPELINES:
		counts.append(int(Performance.get_monitor(monitor)))
	return counts


static func pipeline_delta(before: PackedInt64Array) -> Dictionary:
	if DisplayServer.get_name() == "headless":
		return {"status": "unavailable"}
	var after := pipelines()
	var delta := {}
	for i in PIPELINES.size():
		delta[PIPELINE_NAMES[i]] = after[i] - before[i]
	return delta


static func render_sample(view: Viewport, root: Viewport) -> Dictionary:
	if DisplayServer.get_name() == "headless":
		return {}
	var sample := {
		"court_draws": view.get_render_info(VISIBLE, DRAW),
		"court_primitives": view.get_render_info(VISIBLE, PRIMITIVES),
		"shadow_draws": view.get_render_info(SHADOW, DRAW),
		"shadow_primitives": view.get_render_info(SHADOW, PRIMITIVES),
		"canvas_draws": root.get_render_info(CANVAS, DRAW),
		"canvas_primitives": root.get_render_info(CANVAS, PRIMITIVES),
		"global_draws": int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		"global_primitives": int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
	}
	var render_ms := RenderingServer.viewport_get_measured_render_time_cpu(view.get_viewport_rid())
	if render_ms > 0.0:
		sample["court_render_cpu_ms"] = render_ms
	var setup_ms := RenderingServer.get_frame_setup_time_cpu()
	if setup_ms > 0.0:
		sample["frame_setup_cpu_ms"] = setup_ms
	return sample
