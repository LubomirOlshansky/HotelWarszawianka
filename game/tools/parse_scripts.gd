extends SceneTree
## Loads the scripts named after `--` (res:// paths, one argument each; none = every script of the
## game and its tools) and lists the ones that do not compile. tools/prepush.py runs it before a
## push: a script that doesn't parse failed dozens of CI steps at once (20 runs in the week to
## 2026-12-21).
##
## godot --headless --path game --script res://tools/parse_scripts.gd -- res://scripts/hud.gd


func _init() -> void:
	var paths := OS.get_cmdline_user_args()
	if paths.is_empty():
		for dir: String in ["res://scripts", "res://tools"]:
			_collect(dir, paths)
	var bad := 0
	for path in paths:
		var script := load(path) as GDScript
		if script == null or not script.can_instantiate():
			print("parse_scripts: FAIL: %s does not compile" % path)
			bad += 1
	print("parse_scripts: %s (%d scripts)" % ["OK" if bad == 0 else "FAIL", paths.size()])
	quit(1 if bad else 0)


func _collect(dir: String, out: PackedStringArray) -> void:
	for sub in DirAccess.get_directories_at(dir):
		_collect(dir.path_join(sub), out)
	for file in DirAccess.get_files_at(dir):
		if file.ends_with(".gd"):
			out.append(dir.path_join(file))
