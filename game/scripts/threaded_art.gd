extends RefCounted
## The one owner for loading a 3D mode's art off the main thread (3D padel's court and athletes; the chair
## race's floor 38 can queue here too), one file at a time, and holding it for the rest of the game.
##
## Why: Godot 4.7.2's Mobile renderer can deadlock while a scene loads on the main thread
## (godotengine/godot#123060, fixed in 4.8 by #123312; the A56 froze on floor 38 on 2026-12-18). Building a
## mesh's pipelines holds the renderer's shader lock while it waits for a new shader to compile, and when the
## worker pool is full of pipeline compiles that wait on that same lock, the compile never gets a thread. A
## load on a worker thread waits for each mesh's pipelines before the next mesh, so the pool is empty when the
## next shader compiles. One file at a time and without sub-threads, for every mode together: two loads in
## parallel would fill the pool again. Held files are in the resource cache, so a later `load` of the same
## path on the main thread is a cache hit and builds nothing.

## The files waiting their turn, in order.
static var _queue := PackedStringArray()
## The file loading now on a worker thread ("" when none).
static var _asked := ""
## Path -> the loaded resource (null when it could not load).
static var _held := {}
## Loads that ran on the main thread because a mode asked for a file before it was in (`take`): checks want none.
static var main_loads := 0


## Queues `paths` (already held or queued ones are skipped) and starts the next load when none runs.
static func request(paths: PackedStringArray) -> void:
	for p in paths:
		if not _held.has(p) and p != _asked and not _queue.has(p):
			_queue.append(p)
	_next()


## Collects a finished load and starts the next; call it once a frame while waiting. Returns how much of
## `paths` is in, 0..1.
static func poll(paths: PackedStringArray) -> float:
	if _asked != "":
		var status := ResourceLoader.load_threaded_get_status(_asked)
		if status != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			_held[_asked] = ResourceLoader.load_threaded_get(_asked) if status == ResourceLoader.THREAD_LOAD_LOADED else null
			_asked = ""
	_next()
	if paths.is_empty():
		return 1.0
	var done := 0
	for p in paths:
		if _held.has(p):
			done += 1
	return float(done) / float(paths.size())


## True once every one of `paths` is held.
static func ready(paths: PackedStringArray) -> bool:
	for p in paths:
		if not _held.has(p):
			return false
	return true


## The held resource at `path`; before it is in, a main-thread load counted in `main_loads` (the deadlock
## above), so a mode waits for `ready` first.
static func take(path: String) -> Resource:
	if _held.has(path):
		return _held[path]
	main_loads += 1
	push_warning("threaded_art: %s loaded on the main thread before it was in" % path)
	if _queue.has(path):
		_queue.remove_at(_queue.find(path))
	_held[path] = load(path) if ResourceLoader.exists(path) else null
	return _held[path]


static func _next() -> void:
	while _asked == "" and not _queue.is_empty():
		var p := _queue[0]
		_queue.remove_at(0)
		if _held.has(p):
			continue
		if ResourceLoader.exists(p) and ResourceLoader.load_threaded_request(p, "", false) == OK:
			_asked = p
		else:
			_held[p] = null
