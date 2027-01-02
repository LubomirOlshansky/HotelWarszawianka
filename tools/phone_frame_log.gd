extends Node
## The frame log of a guided drive in the phones' test app: with `--frame-log` a line a frame in
## frames.txt (ticks_ms frame_ms scripts_ms gpu_ms submit_ms draws). Not part of the game:
## tools/phone_app.py copies it into the test app's source and fills in @FILES@.

var _last := 0
var _start := 0
var _script := 0.0
var _submit := 0.0
var _pre := 0
var _view := RID()
var _flushed := 0
var _file: FileAccess

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = -2147483648
	_file = FileAccess.open("@FILES@frames.txt", FileAccess.WRITE)
	RenderingServer.frame_pre_draw.connect(func() -> void:
		_pre = Time.get_ticks_usec()
		_script = (_pre - _start) / 1000.0)
	RenderingServer.frame_post_draw.connect(func() -> void: _submit = (Time.get_ticks_usec() - _pre) / 1000.0)
	print("framelog t0 ", Time.get_ticks_msec())

func _process(_delta: float) -> void:
	var now := Time.get_ticks_usec()
	var main := get_tree().current_scene
	if _last > 0 and _file != null:
		# The previous draw's benchmark sample includes physics ticks before _process.
		var stats: RefCounted = main.get("_stats") if main != null else null
		var scripts_ms: float = stats.last_cpu if stats != null else _script
		var gpu := 0.0
		var draws := 0
		if _view.is_valid():
			gpu = RenderingServer.viewport_get_measured_render_time_gpu(_view)
			for type: int in [RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW]:
				draws += RenderingServer.viewport_get_render_info(_view, type, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
		_file.store_line("%d %.2f %.2f %.2f %.2f %d" % [now / 1000, (now - _last) / 1000.0, scripts_ms, gpu, _submit, draws])
	_last = now
	_start = now
	if main != null and main.get("sv") is SubViewport:
		_view = (main.get("sv") as SubViewport).get_viewport_rid()
		RenderingServer.viewport_set_measure_render_time(_view, true)
	if now - _flushed > 5000000 and _file != null:
		_flushed = now
		_file.flush()
