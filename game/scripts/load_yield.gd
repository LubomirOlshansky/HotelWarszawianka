class_name LoadYield
extends RefCounted
## The loading bar's frames (F, 2026-11-08: "the loading animation lags"; on a Nothing Phone the
## build's steps took 1.8-4.5 s each, so the title froze for seconds between two frames).
## The build runs on the main thread, so the title (bar, prompt) only moves in the frames the
## build lets through. `tick` is the one place to let one through: a long setup calls
## `await LoadYield.tick("what")` between its parts or every few loop turns, and it shows a frame
## when `GAP_MS` have passed since the last one. Off (a plain return) unless main.gd turns it on
## for the title's build: test runs and the game at play build as before.
##
## The frames have a price (2026-12-21, docs/changes/2026-12-21-faster-places.md): at 12 ms of work a
## frame, a 60 Hz screen kept the build waiting for the display a quarter of the time or more, and
## every one of those ~400 frames drew the whole hidden city as well (ADR-0028's warm-up). So the
## title moves at about 30 frames a second, and a frame that took long buys the build `WORK_SHARE`
## times as long before the next (at most GAP_MAX_MS): the frames take about a quarter of the
## load on a slow phone too. The hidden city draws once in WARM_EVERY_MS.
const GAP_MS := 28
const GAP_MAX_MS := 120
const WORK_SHARE := 3
## Slices over this are printed ("loading bar: slice ...") so a phone's log names the next call to split.
const SLOW_MS := 150
## A frame over this is printed: on a first launch it is the time the driver's shaders took.
const SLOW_FRAME_MS := 1000
static var on := false
static var _last_ms := 0
static var _gap_ms := GAP_MS
## The hidden 3D view the warm-up draws (main.gd `_warm_under_title`), null when there is none.
static var warm_view: SubViewport
## How often the build's frames draw it: often enough that each part's pipelines compile while the
## build goes on, seldom enough that the city is not drawn hundreds of times unseen.
const WARM_EVERY_MS := 500
static var _warm_at_ms := 0
## A first launch only (`_first`): until the build's last steps (`warm_look`), the warm-up draws this small
## view with an empty world of its own instead. The engine asks its worker threads for the pipelines of every
## new surface when any 3D view is about to be drawn, whatever world the surface is in, but a surface that IS
## seen makes the frame wait for them: the first one stood still for 10 s on the Samsung A56's first launch
## while the build could have gone on beside the workers (4.6 s this way, 2026-12-23). An empty world, not a
## camera off the map in the city's own (until 2026-12-31): the engine sorts out what is seen in a world of
## over a thousand things with the same busy workers, and that frame waited 4.0 to 4.4 s for them.
static var _away: SubViewport
## The step whose own frame is the first to draw the city itself: the last but one.
const LOOK_AFTER := "build7"
## Nothing is compiled yet on this phone (`first_launch`, read as the build begins). With the pipelines
## kept, the empty view cost the same phone 5.5 s a launch, so later launches draw the city itself.
static var _first := false


## The activities' and places' scripts, in the order main.gd's prebuilt city loads them. They are not among its preloads, since
## all of those are held in memory at once as the game's scene loads (check_load_memory.gd), and read one by
## one on the main thread they stopped the title 20 times on every launch: 3.4 s in the cloud, about 6 s on the
## Nothing Phone (2026-12-31). So from the title on they are read on a worker, LATE_AT_ONCE at a time; a
## `load` that comes before its script is in waits for it as it always did. A script missing here is only slower.
const LATE: Array[String] = ["missions", "promo_mode", "rivals", "rides", "eggs", "plac_zamkowy_life",
		"napkin", "tape", "landmarks/jarmark", "trend_job", "tajny_klient", "old_tram", "campus_cart", "street_meet", "boat_race",
		"shisha", "ev_tow", "striker_lift", "cow_lift", "speaker_lift", "drift_event", "chair_race", "river_race",
		"vipkac_shop", "vipkac_drop", "closed_race", "rally", "wedding", "bus_tour", "boar_rush", "toilet_run", "taken_way",
		"story_quests", "bar_crawl", "roundup_job", "packs", "fans", "event_day", "wellness", "crash_scenes", "daring", "roof_cargo", "kamikaze_taxi", "road_life"]
## Two, so that the next is under way when the title's frame comes that asks for more; not all, as each
## would hold a worker while it waits for the one the engine compiles.
const LATE_AT_ONCE := 2
static var _late_left: Array[String] = []
static var _late_coming: Array[String] = []
## Those of them that were in a frame ago.
static var _late_done := {}
## Held until the build is done, or a script would be let go before the build asks for it.
static var _late_in: Array[Resource] = []


## Start reading them: main.gd, with the map's big files.
static func late_start() -> void:
	_late_left = LATE.duplicate()
	late_more()


## Take what came in and ask for more: every frame of the title. A script is taken a frame after it is in: the
## engine's worker lets go of its note of the request (a load token) a moment after it says so, and when the build
## had waited for that script too, the worker was sometimes the last to let go and the note stayed in memory for good
## (Godot 4.7.2 `_run_load_task`; 16 of 1,200 on a busy machine, none of 1,200 a frame later; tech-debt TD-22).
static func late_more() -> void:
	for path: String in _late_coming.duplicate():
		if _late_done.has(path):
			_late_done.erase(path)
			_late_coming.erase(path)
			_late_in.append(ResourceLoader.load_threaded_get(path))
		elif ResourceLoader.load_threaded_get_status(path) != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			_late_done[path] = true
	while not _late_left.is_empty() and _late_coming.size() - _late_done.size() < LATE_AT_ONCE:
		var path := "res://scripts/%s.gd" % _late_left.pop_front()
		if ResourceLoader.load_threaded_request(path) == OK:
			_late_coming.append(path)


## The engine draws a surface with a large all-purpose pipeline until the small one made for the scene's own
## lights is ready, and compiles the small ones on the few workers it lends to unhurried work, in the order
## they were asked for. On the Nothing Phone's Adreno the large one of the ground's shader for the view behind
## the car draws nothing and reports nothing: whoever skipped the opening looked at the sky where the street
## should be for 4.5 s (2026-12-31). So eye_view.gd changes to those shaders once `settled`: all that was asked
## for before `settle` is compiled. It is told by as many tasks of our own as there are such workers: they
## leave only when all of them run at once, and then no compilation from before them can.
const SETTLE_MOST_MS := 20000
static var _settling := 0
static var _settlers := PackedInt64Array()
static var _settle_from := 0
static var _settle_lock := Mutex.new()


static func settle() -> void:
	if RenderingServer.get_rendering_device() == null or not _settlers.is_empty():
		return  # nothing compiles without a renderer
	var threads := OS.get_processor_count()
	var lent := clampi(int(threads * float(ProjectSettings.get_setting("threading/worker_pool/low_priority_thread_ratio", 0.3))), 1, maxi(threads - 1, 1))
	_settling = lent
	_settle_from = Time.get_ticks_msec()
	for i in lent:
		_settlers.append(WorkerThreadPool.add_task(_settle_one, false, "pipelines settle"))


static func _settle_one() -> void:
	_settle_lock.lock()
	_settling -= 1
	var last := _settling == 0
	_settle_lock.unlock()
	if last:
		print("pipelines: all asked for so far compiled after %d ms" % (Time.get_ticks_msec() - _settle_from))
	while _settling > 0 and Time.get_ticks_msec() - _settle_from < SETTLE_MOST_MS:
		OS.delay_msec(5)


static func settled() -> bool:
	if _settlers.is_empty():
		return true
	if _settling > 0:
		if Time.get_ticks_msec() - _settle_from <= SETTLE_MOST_MS:
			return false
		for task in _settlers:
			if not WorkerThreadPool.is_task_completed(task):
				return true  # the limit: whoever waits goes on, `after_build` collects them later
	for task in _settlers:
		WorkerThreadPool.wait_for_task_completion(task)  # each has only its last 5 ms to go
	_settlers.clear()
	return true


## One small copy of every kind of thing in the city, drawn before the drive. A kind is what the engine makes a
## pipeline for: a shader, its mesh's vertex layout and what each instance carries. The engine makes one the first
## time a kind is SEEN, so a joke poster, a bench and a shop's screen each made theirs in the middle of a drive, and
## the Nothing Phone stood still for 78 to 173 ms at the poster (2026-12-31). The city has far more kinds than the
## start's view shows; hidden things count too, as most only wait to be near.
## Under the title's build, and in the phones' measured drives, which start without one.
static func draw_kinds(view: SubViewport, flags: RefCounted) -> void:
	if DisplayServer.get_name() == "headless" or flags.no_kinds or not (on or flags.view_bench != ""):
		return
	var from := Time.get_ticks_msec()
	var before := pipeline_counts()
	var cam := view.get_camera_3d()
	var stand := Node3D.new()
	for copy in kinds_in(view):
		stand.add_child(copy)
	cam.add_child(stand)
	stand.position.z = -maxf(1.0, cam.near * 2.0)
	stand.scale = Vector3.ONE * KIND_SCALE
	var mode := view.render_target_update_mode
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS  # drawn even while nothing shows the view
	await (Engine.get_main_loop() as SceneTree).process_frame
	await RenderingServer.frame_post_draw
	view.render_target_update_mode = mode
	print("pipelines: %d kinds drawn in %d ms · %s" % [stand.get_child_count(), Time.get_ticks_msec() - from, pipelines_line("with them", before)])
	stand.queue_free()


## Even a 512 m sector is then smaller than a pixel of it.
const KIND_SCALE := 0.0001


## A copy of the first of each kind under `root`, shown or not. Skinned meshes are left out: a copy would need
## its skeleton.
static func kinds_in(root: Node) -> Array[GeometryInstance3D]:
	var out: Array[GeometryInstance3D] = []
	var seen := {}
	for node: GeometryInstance3D in root.find_children("*", "GeometryInstance3D", true, false):
		var single := node as MeshInstance3D
		var many: MultiMesh = (node as MultiMeshInstance3D).multimesh if node is MultiMeshInstance3D else null
		var mesh: Mesh = many.mesh if many != null else (single.mesh if single != null and single.skin == null else null)
		if mesh == null:
			continue
		var fresh := false
		for i in mesh.get_surface_count():
			var mat: Material = node.material_override
			if mat == null and single != null:
				mat = single.get_surface_override_material(i)
			if mat == null:
				mat = mesh.surface_get_material(i)
			var look: Object = (mat as ShaderMaterial).shader if mat is ShaderMaterial else mat
			var kind := [look, (mesh as ArrayMesh).surface_get_format(i) if mesh is ArrayMesh else 0, node.cast_shadow,
					many != null, many != null and many.use_colors, many != null and many.use_custom_data]
			fresh = fresh or not seen.has(kind)
			seen[kind] = true
		if not fresh:
			continue
		var copy: GeometryInstance3D
		if many != null:
			var one := MultiMesh.new()
			one.transform_format = many.transform_format
			one.use_colors = many.use_colors
			one.use_custom_data = many.use_custom_data
			one.mesh = mesh
			one.instance_count = 1
			if one.transform_format == MultiMesh.TRANSFORM_3D:
				one.set_instance_transform(0, Transform3D.IDENTITY)
			copy = MultiMeshInstance3D.new()
			(copy as MultiMeshInstance3D).multimesh = one
		else:
			copy = MeshInstance3D.new()
			(copy as MeshInstance3D).mesh = mesh
			for i in mesh.get_surface_count():
				(copy as MeshInstance3D).set_surface_override_material(i, single.get_surface_override_material(i))
		copy.material_override = node.material_override
		copy.cast_shadow = node.cast_shadow
		copy.extra_cull_margin = 16.0
		out.append(copy)
	return out


## Whether the engine started with no saved pipelines: `driver` is the rendering driver, `noted` whether
## the last launch left a file the engine takes (`KEPT_NOTE`). Vulkan only: Metal's are kept by the
## system, where the game can't see them.
static func first_launch(driver: String, noted: bool) -> bool:
	return driver == "vulkan" and not noted


## The warm-up may start: `view` is the hidden 3D view, its camera, level and light as at play.
static func warm_start(view: SubViewport) -> void:
	warm_view = view
	if not _first:
		return
	_away = SubViewport.new()
	_away.own_world_3d = true
	_away.size = Vector2i(16, 16)
	# Scaled and sampled as the city's view: with other settings the engine asks for a second set of pipelines.
	_away.scaling_3d_scale = 0.25
	_away.msaa_3d = view.msaa_3d
	_away.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_away.add_child(Camera3D.new())
	view.add_child(_away)


## Whether the warm-up draws nothing of the city yet, so what is asked for now compiles beside the build.
static func beside() -> bool:
	return _away != null


## The build is nearly done: from here the warm-up draws the city itself, so what only a real draw
## compiles (the specializations) is made under the title too.
static func warm_look() -> void:
	if _away != null:
		_away.queue_free()
	_away = null


## The frames this build let through and the time they took: the loading bar's own price (main.gd
## prints it, so a phone's log says how much of the wait was work and how much was drawing).
static var frames := 0
static var waited_ms := 0


## The engine's saved pipelines (Vulkan only; none on Metal, where the system keeps them), in bytes: what
## the engine can load, so a file it turns away (`left_over` not 0) counts as none.
## The engine writes them when they have grown by the project's `save_chunk_size_mb`, else only when the
## game quits, and a phone's app never quits, it is killed: at the engine's 3 MB the Samsung A56 built
## the same 68 in an 8.5 s frame on every launch (2026-12-22). project.godot sets 0.25 MB.
const PIPES_DIR := "user://vulkan"
static func kept_bytes(dir: String = PIPES_DIR) -> int:
	var total := 0
	for path: String in _pipe_files(dir):
		var file := FileAccess.open(path, FileAccess.READ)
		if file != null and left_over(file) == 0:
			total += file.get_length()
	return total


static func _pipe_files(dir: String) -> PackedStringArray:
	var out := PackedStringArray()
	if DirAccess.dir_exists_absolute(dir):
		for f: String in DirAccess.get_files_at(dir):
			if f.ends_with(".cache"):
				out.append(dir.path_join(f))
	return out


## The engine's own header in that file (4.7.2, rendering_device_driver_vulkan.h `PipelineCacheHeader`):
## its size, and the mark it starts with; the length of the data follows the mark.
const PIPES_HEADER := 48
const PIPES_MAGIC := 869


## Bytes at the end of a saved pipelines file that its header doesn't count. The engine asks the driver
## for the size, then for the data; when a worker adds a pipeline in between, the data comes out shorter
## than the file made for it, and the next launch turns the whole file away for that ("data_size" is not
## the file's) and compiles everything again (the A56's second launch, 9.8 s in one frame, 2026-12-23).
## Below 0: the bytes still missing of a file the engine is just writing.
static func left_over(file: FileAccess) -> int:
	if file.get_length() <= PIPES_HEADER:
		return -1
	file.seek(0)
	if file.get_32() != PIPES_MAGIC:
		return 0
	return int(file.get_length()) - PIPES_HEADER - int(file.get_32())


## Mend a file with such an end. Cutting it off is not enough: when the driver finds its data grown since
## it was asked for the size, it may hand over next to none (the Samsung A56, 2026-12-25: 1.97 MB of
## 1.98 MB missing, and the next launch had all its pipelines to compile). So the last whole save is put back
## (`GOOD_COPY`); without one the cut file stays if it holds the larger part, else it goes. A file
## shorter than its header says is one the engine is just writing, or, SETTLED_S later, one it never finished.
## The engine's file is never changed in place, only replaced: a save under way then writes on into the
## file that is gone, and the whole one stays.
const SETTLED_S := 5
static func mend_pipelines(dir: String = PIPES_DIR) -> void:
	for path: String in _pipe_files(dir):
		var file := FileAccess.open(path, FileAccess.READ)
		if file == null:
			continue
		var extra := left_over(file)
		if extra == 0 or (extra < 0 and int(Time.get_unix_time_from_system()) - FileAccess.get_modified_time(path) < SETTLED_S):
			continue
		_save_owed = true
		var whole := maxi(file.get_length() - extra, 0) if extra > 0 else 0
		var how := "thrown away"
		var good := path + GOOD_COPY
		if _size(good) > whole and (file.get_length() < PIPES_HEADER or _same_driver(file, good)):
			how = "the last whole save put back (%s)" % error_string(_copy(good, path))
		elif whole > extra:
			how = "cut off (%s)" % error_string(_copy(path, path, whole))
		else:
			DirAccess.remove_absolute(path)
		print("pipelines: %d bytes too many in the saved file, %d good ones: %s" % [extra, whole, how])


## The last whole save of a file, beside it.
const GOOD_COPY := ".good"
## Where the header names the driver (vendor, device, version, UUID): behind mark, length and hash.
const PIPES_DRIVER_AT := 16


static func _same_driver(file: FileAccess, other: String) -> bool:
	var good := FileAccess.open(other, FileAccess.READ)
	if good == null:
		return false
	file.seek(PIPES_DRIVER_AT)
	good.seek(PIPES_DRIVER_AT)
	return file.get_buffer(PIPES_HEADER - PIPES_DRIVER_AT) == good.get_buffer(PIPES_HEADER - PIPES_DRIVER_AT)


## The first `size` bytes (all, below 0) of a file, written beside and renamed once they are whole, so
## that neither an app killed in the middle nor a save under way leaves half a file.
static func _copy(from: String, to: String, size: int = -1) -> Error:
	var data := FileAccess.get_file_as_bytes(from)
	if size >= 0:
		data = data.slice(0, size)
	var part := to + ".part"
	var file := FileAccess.open(part, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_buffer(data)
	file.close()
	file = FileAccess.open(part, FileAccess.READ)
	if file == null or file.get_length() != data.size() or left_over(file) != 0:
		if file != null:
			file.close()
		DirAccess.remove_absolute(part)
		return ERR_FILE_CORRUPT
	file.close()
	return DirAccess.rename_absolute(part, to)


## A file beside the engine's, there while the engine's last save is one the next start takes. The build
## can't ask the engine's file itself: the engine reads it as the app starts and may write it again before
## the build begins, so what lies there then says little of what was loaded.
const KEPT_NOTE := "kept"
## How often the engine's file is looked over: a phone kills the app without a word, so this is how long
## a save that needs mending can lie there.
const LOOK_EVERY_S := 1.0
## The engine's files as they were last looked over: size and time of each.
static var _looked := ""
## The look at work on a worker thread, -1 for none: a copy of 2 MB would show in a frame.
static var _look_task := -1
## The looks go on for as long as the app runs, one chain of them: a scene loaded again builds again.
static var _looking := false


static func _size(path: String) -> int:
	return FileAccess.get_size(path) if FileAccess.file_exists(path) else 0


static func noted(dir: String = PIPES_DIR) -> bool:
	return FileAccess.file_exists(dir.path_join(KEPT_NOTE))


## Whether the engine turned its file away at this start: not whole, and not written since.
static func turned_away(before_start_s: int, extra: int) -> bool:
	return before_start_s > 1 and extra != 0


## The engine's files changed since the last look (their size and time only: cheap enough for a frame).
static func _changed(dir: String) -> bool:
	var now := int(Time.get_unix_time_from_system())
	var seen := ""
	var fresh := false
	for path: String in _pipe_files(dir):
		var at := FileAccess.get_modified_time(path)
		seen += "%d %d " % [at, FileAccess.get_size(path)]
		fresh = fresh or now - at <= SETTLED_S + 1  # it may be written again in the same second, or never be finished
	var changed := seen != _looked or fresh
	_looked = seen
	return changed


## Mend what the engine saved since the last look, keep a copy of a whole save, and leave the note right
## for the next start.
static func look_over(dir: String = PIPES_DIR) -> void:
	_files.lock()
	_look(dir)
	_files.unlock()


## One look at a time: the app can go to the background in the middle of one.
static var _files := Mutex.new()
static func _look(dir: String) -> void:
	mend_pipelines(dir)
	for path: String in _pipe_files(dir):
		var file := FileAccess.open(path, FileAccess.READ)
		var good := path + GOOD_COPY
		if file != null and left_over(file) == 0 \
				and (_size(good) != file.get_length() or FileAccess.get_modified_time(good) < FileAccess.get_modified_time(path)):
			file.close()
			_copy(path, good)
	var note := dir.path_join(KEPT_NOTE)
	if kept_bytes(dir) == 0:
		DirAccess.remove_absolute(note)
	elif not noted(dir):
		FileAccess.open(note, FileAccess.WRITE)


static func _keep_looking() -> void:
	if _look_task >= 0 and WorkerThreadPool.is_task_completed(_look_task):
		WorkerThreadPool.wait_for_task_completion(_look_task)
		_look_task = -1
	var counts := pipeline_counts()
	_quiet = _quiet + 1 if counts == _counts and not on else 0
	_counts = counts
	if _look_task < 0:
		# First the save: a file just written counts as changed for some seconds, and it is replaced here anyway.
		if save_now(_save_owed, _quiet, _saves):
			_saves += 1
			_saved_counts = counts
			_save_owed = false  # the next looks tell whether it came out whole
			_look_task = WorkerThreadPool.add_task(_save_pipelines.bind("all quiet"), false, "pipelines save")
		elif _changed(PIPES_DIR):
			_look_task = WorkerThreadPool.add_task(look_over.bind(PIPES_DIR), false, "pipelines file")
	(Engine.get_main_loop() as SceneTree).create_timer(LOOK_EVERY_S).timeout.connect(_keep_looking)


## The engine saves only while it compiles, just when a save can come out short, and then not again until
## there are another 0.25 MB: on the A56 the last whole save of a first launch was once 1.0 of 1.8 MB, and
## the next launch compiled the rest in a frame of 5 s (2026-12-26). So after a first build or a short save
## the game has the engine save everything: once nothing has been compiled for QUIET_LOOKS looks, again
## when that came out short too, and when the app goes to the background (`Watch`), as a player may leave
## before a quiet moment comes (16 s after the city, the same day).
const QUIET_LOOKS := 1
## At most so many in one run, should a driver never hand over a whole one.
const SAVES_MAX := 10
## How long to wait at most for the file the engine was asked for, before it is looked over.
const WRITE_MS := 2000
static var _save_owed := false
static var _saves := 0
static var _quiet := 0
static var _counts := PackedInt32Array()
## What was compiled as the last save was asked for.
static var _saved_counts := PackedInt32Array()


static func save_now(owed: bool, quiet: int, saves: int) -> bool:
	return owed and quiet >= QUIET_LOOKS and saves < SAVES_MAX


## Have the engine save everything and look the file over, up to `tries` times until it is whole and
## bigger (a save of the engine's own under way swallows the request). It waits for the pool, so
## it must not run in it.
static func _save_whole(why: String, tries: int) -> void:
	for i: int in tries:
		_save_owed = false
		var before := _stamp()
		var had := kept_bytes()
		_save_pipelines(why)
		var until := Time.get_ticks_msec() + WRITE_MS
		while Time.get_ticks_msec() < until and _stamp() == before:
			OS.delay_msec(50)
		OS.delay_msec(100)  # the rest of the file
		look_over(PIPES_DIR)
		if not _save_owed and kept_bytes() > had:
			return
	_save_owed = true  # none came: the looks try again once the app is back


## Size and time of the engine's files, to see a new save by.
static func _stamp() -> String:
	var out := ""
	for path: String in _pipe_files(PIPES_DIR):
		out += "%d %d " % [FileAccess.get_modified_time(path), FileAccess.get_size(path)]
	return out


## The app goes to the background: Android may kill it there without a word, and nothing new is compiled
## meanwhile, so what the last save doesn't have is saved now.
## Several tries: soon after the build the pool still works at the crowd's routes and the minimap, and the
## shaders begun before must finish. A thread of its own, as this waits for work in the pool.
const LEAVE_TRIES := 8
static var _leaving: Thread
static func leave() -> void:
	if (_save_owed or pipeline_counts() != _saved_counts) and (_leaving == null or not _leaving.is_alive()):
		_saved_counts = pipeline_counts()
		if _leaving != null:
			_leaving.wait_to_finish()
		_leaving = Thread.new()
		_leaving.start(_save_whole.bind("the app is left", LEAVE_TRIES))


## Tells `leave` of it: a static script gets no notifications.
class Watch extends Node:
	func _notification(what: int) -> void:
		if what == NOTIFICATION_APPLICATION_PAUSED:
			LoadYield.leave()


## The engine looks whether to save as it makes a pipeline, so it is given a tiny one to make, a new one
## each time (one it knows from an earlier launch would not make the cache grow), with the size it waits
## for at nothing. On a worker thread, as the driver's compiler would show in a frame: only the freeing has
## to be on the render thread.
const SAVE_SIZE := "rendering/rendering_device/pipeline_cache/save_chunk_size_mb"
## The project's own size, read once before any save starts: two saves can overlap (a quiet one and the one
## on leaving), and one that read it in between would put the other's nothing back for good.
static var _save_size := 0.25
static func _save_pipelines(why: String) -> void:
	var rd := RenderingServer.get_rendering_device()
	if rd == null:
		return
	var source := RDShaderSource.new()
	source.source_compute = "#version 450\nlayout(local_size_x = 1) in;\nlayout(set = 0, binding = 0, std430) buffer B { uint n; } b;\nvoid main() { b.n += %du; }\n" % (Time.get_ticks_usec() + int(Time.get_unix_time_from_system()) * 1000 & 0x7fffffff)
	var shader := rd.shader_create_from_spirv(rd.shader_compile_spirv_from_source(source))
	if not shader.is_valid():
		return
	ProjectSettings.set_setting(SAVE_SIZE, 0.0)
	var pipe := rd.compute_pipeline_create(shader)
	ProjectSettings.set_setting(SAVE_SIZE, _save_size)
	print("pipelines: %s, the engine asked to save them" % why)
	for rid: RID in [pipe, shader]:
		if rid.is_valid():
			RenderingServer.call_on_render_thread(rd.free_rid.bind(rid))


## Start the clock of a build under the title.
static func begin() -> void:
	on = true
	var driver := RenderingServer.get_current_rendering_driver_name()
	var start := int(Time.get_unix_time_from_system() - Time.get_ticks_msec() / 1000.0)
	var written := ""
	var away := false
	for path: String in _pipe_files(PIPES_DIR):
		var file := FileAccess.open(path, FileAccess.READ)
		var before := start - FileAccess.get_modified_time(path)
		away = away or file == null or turned_away(before, left_over(file))
		written = " (written %d s %s this start)" % [absi(before), "before" if before > 0 else "after"]
	_first = first_launch(driver, noted() and not away)
	print("pipelines: %d KB kept from earlier launches%s%s" % [kept_bytes() / 1024, written,
			", the first launch: compiled beside the build" if _first else ""])
	_save_owed = _save_owed or _first
	if driver == "vulkan" and not _looking:
		_looking = true
		_save_size = ProjectSettings.get_setting(SAVE_SIZE)
		(Engine.get_main_loop() as SceneTree).root.add_child.call_deferred(Watch.new())
		_keep_looking()
	frames = 0
	waited_ms = 0
	_gap_ms = GAP_MS
	_last_ms = Time.get_ticks_msec()


## Vulkan hands graphics memory to the engine in blocks of up to 256 MB, and a phone clears each one as it gives it. The
## city after a launch fills its blocks nearly to the brim, so the next block came with the first map sectors of the
## drive, and the game stood still until it was there: the likely cause of the 65 to 150 ms stop about 4 s in on the
## Nothing Phone (2027-01-02). Room for that growth is asked for here, under the loading bar, and given back,
## all but the last piece: an empty block would go back too. Only what a drive takes in its first seconds anyway.
const ROOM_MB := 64
static var _room := RID()
static func make_room() -> void:
	var rd := RenderingServer.get_rendering_device()
	if rd == null or _room.is_valid() or RenderingServer.get_current_rendering_driver_name() != "vulkan":
		return
	var t0 := Time.get_ticks_msec()
	var held: Array[RID] = []
	for i: int in ROOM_MB:
		held.append(rd.vertex_buffer_create(1 << 20))
	_room = held.pop_back()
	for rid: RID in held:
		if rid.is_valid():
			RenderingServer.call_on_render_thread(rd.free_rid.bind(rid))
	print("graphics memory: room for %d MB in %d ms" % [ROOM_MB, Time.get_ticks_msec() - t0])


static func finish(room := true) -> void:
	on = false
	if room:
		make_room()
	if not _late_left.is_empty() or not _late_coming.is_empty():
		print("loading bar: %d scripts still to be read beside the build" % (_late_left.size() + _late_coming.size()))
	_late_left.clear()
	late_more()
	_late_in.clear()
	print("pipelines: %d KB on disk for the next launch" % (kept_bytes() / 1024))
	print("loading bar: %d frames let through, %d ms in them" % [frames, waited_ms])


## A frame for the title, if the last one was GAP_MS or more ago. `what` names the work just done. With `scripts`, as
## many as it takes until LATE is read up to that one: the build asks for the next ones with `load`, which holds the
## title still for as long as the worker is behind (1.7 s in the cloud with nine more in the list, 2027-01-01).
static func tick(what: String = "", scripts: String = "") -> void:
	if not on:
		return
	var names := LATE.slice(0, LATE.find(scripts) + 1)
	while names.any(func(late: String) -> bool: return late in _late_left or "res://scripts/%s.gd" % late in _late_coming):
		if DisplayServer.get_name() == "headless":
			OS.delay_msec(8)  # nothing paces its frames (boot.gd `wait_frame`)
		await _frame(Engine.get_main_loop() as SceneTree, what, Time.get_ticks_msec() - _warm_at_ms >= WARM_EVERY_MS)
	var now := Time.get_ticks_msec()
	if now - _last_ms < _gap_ms:
		return
	if now - _last_ms >= SLOW_MS and what != "":
		print("loading bar: slice %d ms, up to %s" % [now - _last_ms, what])
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return
	await _frame(tree, what, now - _warm_at_ms >= WARM_EVERY_MS)
	_gap_ms = gap_after(_last_ms - now)


## A frame at the end of one of main.gd's own steps: always shown, and the hidden city is drawn in
## it, so each step ends with its parts seen.
static func step(what: String) -> void:
	if what == LOOK_AFTER:
		warm_look()
	await _frame(Engine.get_main_loop() as SceneTree, what, true)


static func _frame(tree: SceneTree, what: String, draw_city: bool) -> void:
	var t0 := Time.get_ticks_msec()
	if draw_city and warm_view != null:
		_warm_at_ms = t0
		(_away if _away != null else warm_view).render_target_update_mode = SubViewport.UPDATE_ONCE
	late_more()
	var pipes := pipeline_counts()
	await tree.process_frame
	_last_ms = Time.get_ticks_msec()
	frames += 1
	waited_ms += _last_ms - t0
	if _last_ms - t0 >= SLOW_FRAME_MS:
		print("loading bar: a frame of %d ms after %s · %s" % [_last_ms - t0, what, pipelines_line("in it", pipes)])


## The work before the next frame, after a frame that took `frame_ms`.
static func gap_after(frame_ms: int) -> int:
	return clampi(frame_ms * WORK_SHARE, GAP_MS, GAP_MAX_MS)


## When the city was first shown (ticks; main.gd sets it as the title's view opens), until the next
## frame prints how long that frame took (moved from main.gd for its line band, #1434).
static var launch_mark := -1
static var _launch_frame_at := -1


## Every frame after the build: what `settle` and `late_start` left running is collected as it ends, for a player
## who never turns to the view behind the car too.
static func after_build() -> void:
	if not _settlers.is_empty():
		settled()
	if not _late_coming.is_empty() and not on:
		late_more()
		_late_in.clear()


## The game goes (a quit, a restart of its scene; the streamer says so): nothing of ours is left on the workers.
static func let_go() -> void:
	if _room.is_valid():
		RenderingServer.call_on_render_thread(RenderingServer.get_rendering_device().free_rid.bind(_room))
		_room = RID()
	_settling = 0
	for task in _settlers:
		WorkerThreadPool.wait_for_task_completion(task)
	_settlers.clear()
	_late_left.clear()
	for path: String in _late_coming:
		ResourceLoader.load_threaded_get(path)
	_late_coming.clear()
	_late_done.clear()
	_late_in.clear()


## The first frame that shows the city, timed: `launch: first city frame N ms` (check_phone_bench.py
## fails a launch log over its budget), with the pipelines compiled so far.
static func launch_frame() -> void:
	after_build()
	if launch_mark < 0 or Engine.get_process_frames() == _launch_frame_at:
		return
	if _launch_frame_at < 0:
		_launch_frame_at = Engine.get_process_frames()  # the frame that made it visible; the draw comes after it
		return
	var pipes := 0
	for m in [Performance.PIPELINE_COMPILATIONS_SURFACE, Performance.PIPELINE_COMPILATIONS_DRAW, Performance.PIPELINE_COMPILATIONS_MESH]:
		pipes += int(Performance.get_monitor(m))
	print("launch: first city frame %d ms · %d pipelines (%d compiled on draw)" % [Time.get_ticks_msec() - launch_mark, pipes,
			int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_DRAW))])
	print(pipelines_line("first city frame", _warm_pipes))
	launch_mark = -1


## Launch time PR 1 (2026-12-20, docs/changes/2026-12-20-keep-warmed-pipelines.md): the engine's
## pipeline compilations by source, printed at the warm-up's end and on the first city frame (its own
## `pipelines:` line, so the `launch:` line check_phone_bench.py reads stays as it was). The first city
## frame's growth over the warm-up's end is what the city recompiled after it.
const PIPE_MONITORS: Array[int] = [Performance.PIPELINE_COMPILATIONS_MESH, Performance.PIPELINE_COMPILATIONS_SURFACE,
		Performance.PIPELINE_COMPILATIONS_DRAW, Performance.PIPELINE_COMPILATIONS_SPECIALIZATION]
const PIPE_NAMES: Array[String] = ["mesh", "surface", "draw", "specialization"]
## The counters at the warm-up's end (empty until main.gd calls warm_end).
static var _warm_pipes := PackedInt32Array()


static func pipeline_counts() -> PackedInt32Array:
	var out := PackedInt32Array()
	for m: int in PIPE_MONITORS:
		out.append(int(Performance.get_monitor(m as Performance.Monitor)))
	return out


## `pipelines: WHEN · mesh N · surface N · draw N · specialization N`, each with its growth since
## `since` when that is given.
static func pipelines_line(when: String, since: PackedInt32Array = PackedInt32Array()) -> String:
	var now := pipeline_counts()
	var parts := PackedStringArray()
	for i: int in now.size():
		var part := "%s %d" % [PIPE_NAMES[i], now[i]]
		if since.size() == now.size():
			part += " (+%d)" % (now[i] - since[i])
		parts.append(part)
	return "pipelines: %s · %s" % [when, " · ".join(parts)]


## The build under the title is done (main.gd): the counters the warm-up left.
static func warm_end() -> void:
	_warm_pipes = pipeline_counts()
	print(pipelines_line("warm end"))
