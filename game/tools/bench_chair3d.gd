extends SceneTree
## Circle Back's bench: one race of floor 38 alone (no city), driven by the `fast` test pilot from the lobby
## menu, uncapped; prints the frame times and the draw calls and triangles per pass over the race.
##   godot --path game --rendering-method mobile --disable-vsync --resolution 1920x1080 --script res://tools/bench_chair3d.gd -- --nosave
## Prints `bench_chair3d: frames N, p50 .. ms, p95 .., p99 .., draws 3D/shadow/2D (max total), triangles M`.

const Floor := preload("res://scripts/chair3d/floor.gd")

var _floor: CanvasLayer
var _ms := PackedFloat32Array()
var _draws := {"3d": 0.0, "shadow": 0.0, "2d": 0.0}
var _max_total := 0
var _tris := 0.0
var _n := 0
var _t := 0.0
var _last := 0


func _init() -> void:
	_floor = Floor.new()
	_floor.auto = "fast"
	_floor.pause_on_focus = false
	_floor.hold_card = true
	root.add_child(_floor)
	_floor.open()
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)


func _process(dt: float) -> bool:
	_t += dt
	var now := Time.get_ticks_usec()
	if _floor.phase == Floor.Phase.RACE:
		if _last > 0:
			_ms.append((now - _last) / 1000.0)
		var vp: RID = (_floor.get("_vp") as SubViewport).get_viewport_rid()  # the stage's own World3D
		var info := func(t: int, kind: int) -> int:
			return RenderingServer.viewport_get_render_info(vp, t, kind)
		var d3: int = info.call(RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
		var ds: int = info.call(RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
		var d2: int = RenderingServer.viewport_get_render_info(root.get_viewport_rid(), RenderingServer.VIEWPORT_RENDER_INFO_TYPE_CANVAS,
			RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
		_draws["3d"] += d3
		_draws["shadow"] += ds
		_draws["2d"] += d2
		_max_total = maxi(_max_total, d3 + ds + d2)
		_tris += info.call(RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME) \
			+ info.call(RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)
		_n += 1
	_last = now
	if (_floor.phase == Floor.Phase.CARD and _n > 0) or _t > 180.0:
		var a := _ms.duplicate()
		a.sort()
		var q := func(f: float) -> float: return a[mini(a.size() - 1, int(f * a.size()))] if not a.is_empty() else 0.0
		var n := maxf(1.0, _n)
		print("bench_chair3d: frames %d, p50 %.2f ms, p95 %.2f, p99 %.2f, worst %.2f; draws 3D %.0f / shadow %.0f / 2D %.0f (max total %d), triangles %.2f M (%s)" % [
			a.size(), q.call(.5), q.call(.95), q.call(.99), a[a.size() - 1] if not a.is_empty() else 0.0,
			_draws["3d"] / n, _draws["shadow"] / n, _draws["2d"] / n, _max_total, _tris / n / 1e6,
			RenderingServer.get_video_adapter_name()])
		quit(0 if _n > 0 else 1)
		return true
	return false
