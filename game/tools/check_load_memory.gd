## The script-load memory gate (Android crash fix, 2026-12-06): loading main.tscn compiles every
## script it preloads at once, and Godot keeps each one's parse tree (~5 KB a source line) until
## the whole set is compiled. Up to #1348 the landmarks were one 38-deep `extends` chain of
## ~170k lines, all in that set: 1.3 GB on the desktop, past 4 GB on Android, and every Android
## phone was killed at launch. Now the landmark parts load one after another (landmarks.gd
## `part_scripts`), each freeing its tree before the next. This check loads main.tscn and then the
## parts, and covers the HUD script deferred from main.tscn. It fails when either peak passes its
## budget, so a new chain, a part preloaded from the game or a hub of big preloads cannot creep back in.
##
## It also fails when the loaded game KEEPS parse trees (2026-12-27: 108 MB of the 183 MB of code on a
## phone). Godot frees a script's tree after compiling unless the trees hold each other in a ring, and
## then never. Two habits make one:
##   1. a script that others extend names its own inner class in code (`Racer.new()`, `Racer.of(x)`):
##      give the class a file of its own (racer.gd, car_contact.gd);
##   2. two scripts name each other's types in fields, field defaults or signatures that both use
##      (traffic.gd's Driver and race_commit.gd): leave one side untyped, or move the shared enum to a
##      third file (lane_move.gd). `const A := preload(...)` both ways alone is fine, and so is naming
##      each other inside function bodies, unless one of the two is extended.
## A ring keeps everything it reaches too, so one line costs 5 to 50 MB. To find it: load the scripts
## one by one and print the static memory after each; a small file that adds megabytes extends or uses
## the culprit.
##
## Usage: godot --headless --path game --script res://tools/check_load_memory.gd
## Prints `check_load_memory: OK (...)` and exits 0, or the problems and exits 1. Needs a debug
## (editor) build: release templates do not count memory.
extends SceneTree

## Budgets in MB of the engine's static memory peak, measured with Godot 4.7.2 on Linux on
## 2026-12-06: landmarks.gd and its 35 parts alone 213 MB (the old chain: 916 MB), then main.tscn
## 525 MB (1,333 MB before the fix). The parts load first, in a fresh process, because the peak
## only grows. Room for growth, far under the old numbers.
const PARTS_PEAK_MB := 350
const MAIN_PEAK_MB := 800
## KB kept for each source line of the scripts the game loads at startup: 0.52 on 2026-12-27, 0.98 with the
## rings. New code alone does not move it; the room is a ring of about 13 MB.
const KEPT_KB_A_LINE := 0.57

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
	var before := _cached_scripts()
	var static_before := OS.get_static_memory_usage()
	var t1 := Time.get_ticks_msec()
	var main_scene: Resource = load("res://main.tscn")
	var main_script := load("res://scripts/main.gd") as Script
	var hud_path := str(main_script.get_script_constant_map().get("HUD", "")) if main_script != null else ""
	# The title requests this separately. Keep both script sets resident for the peak and kept-byte samples.
	var hud_script: Script = load(hud_path) as Script if not hud_path.is_empty() else null
	if hud_script == null or not ResourceLoader.has_cached(hud_path):
		problems.append("the startup sample must hold the HUD script alongside main.tscn")
	var main_peak := OS.get_static_memory_peak_usage() / 1048576
	var main_ms := Time.get_ticks_msec() - t1
	var kept := OS.get_static_memory_usage() - static_before
	var lines := 0
	for path: String in _cached_scripts():
		if not before.has(path):
			lines += FileAccess.get_file_as_string(path).count("\n")
	var kb_a_line := kept / 1024.0 / maxi(lines, 1)
	if kb_a_line > KEPT_KB_A_LINE:
		problems.append("the loaded scripts keep %.2f KB a source line (%d MB for %d lines), over %.2f: Godot holds parse trees it should have freed (this file's header says what does it and how to find it)" % [
				kb_a_line, kept / 1048576, lines, KEPT_KB_A_LINE])
	if main_scene == null:
		problems.append("main.tscn did not load")
	if main_peak > MAIN_PEAK_MB:
		problems.append("loading main.tscn and HUD peaks at %d MB, over %d MB: a script chain or a hub of preloads too big to compile at once (see this file's header)" % [main_peak, MAIN_PEAK_MB])
	if problems.is_empty():
		print("check_load_memory: OK (%d landmark parts %d MB peak in %d ms, main.tscn and HUD %d MB in %d ms, %.2f KB kept a line)" % [
				scripts.size(), parts_peak, parts_ms, main_peak, main_ms, kb_a_line])
		quit(0)
	else:
		print("check_load_memory: %d problems" % problems.size())
		for p in problems:
			print("  " + p)
		quit(1)


func _cached_scripts() -> Dictionary:
	var found := {}
	var folders := ["res://scripts"]
	while not folders.is_empty():
		var folder: String = folders.pop_back()
		for sub in DirAccess.get_directories_at(folder):
			folders.append(folder.path_join(sub))
		for file in DirAccess.get_files_at(folder):
			if file.ends_with(".gd") and ResourceLoader.has_cached(folder.path_join(file)):
				found[folder.path_join(file)] = true
	return found
