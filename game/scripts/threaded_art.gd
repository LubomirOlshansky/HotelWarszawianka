extends RefCounted
## The one owner for loading a 3D mode's art off the main thread (3D padel's court and athletes, Circle Back's
## floor 38 through chair3d/shared_art.gd), one file at a time for all of them, held for the rest of the game.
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
## Path -> the loaded resource (possibly null) and any generated resources it owns.
static var _held := {}
## Loads that ran on the main thread because a mode asked for a file before it was in (`take`): checks want none.
static var main_loads := 0


## Queues `paths` (already held or queued ones are skipped) and starts the next load when none runs.
# WORKAROUND(arch): worker-thread loads exist for Godot 4.7.2's deadlock; at Godot 4.8 the art can load on the
# main thread again (tech-debt TD-50).
static func request(paths: PackedStringArray) -> void:
	for p in paths:
		if not _held.has(p) and p != _asked and not _queue.has(p):
			_queue.append(p)
	_next()


## Collects a finished load and starts the next; call it once a frame while waiting. Returns how much of
## `paths` is in, 0..1.
static func poll(paths: PackedStringArray) -> float:
	var part := 0.0
	if _asked != "" and not on_worker():
		_hold(_asked, load(_asked))
		_asked = ""
	elif _asked != "":
		var progress := []
		var status := ResourceLoader.load_threaded_get_status(_asked, progress)
		if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			part = float(progress[0]) if not progress.is_empty() and paths.has(_asked) else 0.0
		else:
			# Collect failed worker requests too, so a retry gets a fresh loader token.
			_hold(_asked, ResourceLoader.load_threaded_get(_asked) if status != ResourceLoader.THREAD_LOAD_INVALID_RESOURCE else null)
			_asked = ""
	_next()
	if ready(paths):
		return 1.0
	var done := 0
	for p in paths:
		if _held.has(p):
			done += 1
	return (float(done) + part) / float(paths.size())


## True once every path has finished, including any failed attempts.
static func ready(paths: PackedStringArray) -> bool:
	for p in paths:
		if not _held.has(p):
			return false
	return true


## Paths with a completed, unsuccessful attempt. Queued and pending paths are excluded.
static func failed(paths: PackedStringArray, expected_class := "") -> PackedStringArray:
	var failures := PackedStringArray()
	for p in paths:
		if _held.has(p) and (_held[p].resource == null or (expected_class != "" and not _held[p].resource.is_class(expected_class))):
			failures.append(p)
	return failures


## Explicit retry leaves successful, queued and in-flight requests alone.
static func retry(paths: PackedStringArray, expected_class := "") -> void:
	var failures := failed(paths, expected_class)
	for p in failures:
		_held.erase(p)
	request(failures)


## The held resource at `path`; before it is in, a main-thread load counted in `main_loads` (the deadlock
## above), so a mode waits for `ready` first.
static func take(path: String) -> Resource:
	if _held.has(path):
		return _held[path].resource
	if not ResourceLoader.exists(path):
		return null
	main_loads += 1
	push_warning("threaded_art: %s loaded on the main thread before it was in" % path)
	if _queue.has(path):
		_queue.remove_at(_queue.find(path))
	var resource := load(path)
	_hold(path, resource)
	return resource


## Generated resources have the same lifetime as their threaded owner. An unheld owner gets
## a temporary dictionary, so isolated scenes can still build without retaining their art.
static func generated_for(path: String) -> Dictionary:
	if _held.has(path) and _held[path].resource != null:
		return _held[path].generated
	return {}


static func _hold(path: String, resource: Resource) -> void:
	_held[path] = {"resource": resource, "generated": {}}


## The headless renderer (checks, CI) gives out mesh RIDs without a lock, so a file loading on a worker while
## the game frees or makes a mesh corrupts both ("Initializing already initialized RID", decision 0005; two
## pull requests failed on it, 2026-12-23). It compiles no shader, so it cannot deadlock: `poll` loads there.
## Whoever loads art by itself (speaker_lift.gd) asks here first.
static func on_worker() -> bool:
	return DisplayServer.get_name() != "headless"


static func _next() -> void:
	while _asked == "" and not _queue.is_empty():
		var p := _queue[0]
		_queue.remove_at(0)
		if _held.has(p):
			continue
		if ResourceLoader.exists(p) and (not on_worker() or ResourceLoader.load_threaded_request(p, "", false) == OK):
			_asked = p
		else:
			_hold(p, null)
