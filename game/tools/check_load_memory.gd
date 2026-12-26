## The script-load memory gate (Android crash fix, 2026-12-06): loading main.tscn compiles every
## script it preloads at once, and Godot keeps each one's parse tree (~5 KB a source line) until
## the whole set is compiled. Up to #1348 the landmarks were one 38-deep `extends` chain of
## ~170k lines, all in that set: 1.3 GB on the desktop, past 4 GB on Android, and every Android
## phone was killed at launch. Now the landmark parts load one after another (landmarks.gd
## `part_scripts`), each freeing its tree before the next. This check loads main.tscn and then the
## parts, as the game does, and fails when either peak passes its budget, so a new chain, a part
## preloaded from the game or a hub of big preloads cannot creep back in.
##
## Usage: godot --headless --path game --script res://tools/check_load_memory.gd
## Prints `check_load_memory: OK (...)` and exits 0, or the problems and exits 1. Needs a debug
## (editor) build: release templates do not count memory.
extends SceneTree

## Budgets in MB of the engine's static memory peak, measured with Godot 4.7.2 on Linux on
## 2026-12-06: landmarks.gd and its 35 parts alone 213 MB (the old chain: 916 MB), then main.tscn
## 525 MB (1,333 MB before the fix). The parts load first, in a fresh process, because the peak
## only grows. Room for growth, far under the old numbers. 2026-12-26, Godot 4.8: main.tscn 802 MB (4.7.2: 797 on the
## same commit; the rest of the growth is the game's own scripts), so 850: under two thirds of what killed the phones.
const PARTS_PEAK_MB := 350
const MAIN_PEAK_MB := 850

var problems: Array[String] = []


func _initialize() -> void:
	if OS.get_static_memory_peak_usage() == 0:
		print("check_load_memory: no memory counts in this build (a release template): skipped")
		quit(0)
		return
	var t0 := Time.get_ticks_msec()
	var scripts: Dictionary = load("res://scripts/landmarks.gd").part_scripts()
	var parts_peak := OS.get_static_memory_peak_usage() / 1048576
	var parts_ms := Time.get_ticks_msec() - t0
	var names: Array = load("res://scripts/landmarks.gd").PARTS
	for name: String in names:
		if scripts.get(name) == null:
			problems.append("landmark part %s did not load" % name)
	if parts_peak > PARTS_PEAK_MB:
		problems.append("loading landmarks.gd and its parts peaks at %d MB, over %d MB: a part too big, a chain, or parts that preload one another (landmarks.gd PARTS)" % [parts_peak, PARTS_PEAK_MB])
	var t1 := Time.get_ticks_msec()
	var main_scene: Resource = load("res://main.tscn")
	var main_peak := OS.get_static_memory_peak_usage() / 1048576
	var main_ms := Time.get_ticks_msec() - t1
	if main_scene == null:
		problems.append("main.tscn did not load")
	if main_peak > MAIN_PEAK_MB:
		problems.append("loading main.tscn peaks at %d MB, over %d MB: a script chain or a hub of preloads too big to compile at once (see this file's header)" % [main_peak, MAIN_PEAK_MB])
	if problems.is_empty():
		print("check_load_memory: OK (%d landmark parts %d MB peak in %d ms, main.tscn %d MB in %d ms)" % [
				scripts.size(), parts_peak, parts_ms, main_peak, main_ms])
		quit(0)
	else:
		print("check_load_memory: %d problems" % problems.size())
		for p in problems:
			print("  " + p)
		quit(1)
