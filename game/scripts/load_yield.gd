class_name LoadYield
extends RefCounted
## The loading bar's frames (F, 2026-11-08: "the loading animation lags"; on a Nothing Phone the
## build's steps took 1.8-4.5 s each, so the title froze for seconds between two frames).
## The build runs on the main thread, so the title (bar, prompt) only moves in the frames the
## build lets through. `tick` is the one place to let one through: a long setup calls
## `await LoadYield.tick("what")` between its parts or every few loop turns, and it shows a frame
## when `GAP_MS` have passed since the last one. Off (a plain return) unless main.gd turns it on
## for the title's build: test runs and the game at play build as before.
const GAP_MS := 12
## Slices over this are printed ("loading bar: slice ...") so a phone's log names the next call to split.
const SLOW_MS := 150
static var on := false
static var _last_ms := 0


## Start the clock of a build under the title.
static func begin() -> void:
	on = true
	_last_ms = Time.get_ticks_msec()


static func finish() -> void:
	on = false


## A frame was shown by someone else (main.gd's own steps): the clock starts again.
static func mark() -> void:
	_last_ms = Time.get_ticks_msec()


## A frame for the title, if the last one was GAP_MS or more ago. `what` names the work just done.
static func tick(what: String = "") -> void:
	if not on:
		return
	var now := Time.get_ticks_msec()
	if now - _last_ms < GAP_MS:
		return
	if now - _last_ms >= SLOW_MS and what != "":
		print("loading bar: slice %d ms, up to %s" % [now - _last_ms, what])
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return
	await tree.process_frame
	_last_ms = Time.get_ticks_msec()


## When the city was first shown (ticks; main.gd sets it as the title's view opens), until the next
## frame prints how long that frame took (moved from main.gd for its line band, #1434).
static var launch_mark := -1
static var _launch_frame_at := -1


## The first frame that shows the city, timed: `launch: first city frame N ms` (check_phone_bench.py
## fails a launch log over its budget), with the pipelines compiled so far.
static func launch_frame() -> void:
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
	launch_mark = -1
