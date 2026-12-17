extends SceneTree
## Renders Circle Back's floor at chosen race times to PNG, for side-by-side checks against the reference's
## captures (the race driven by the `fast` test pilot from the grid, seed fixed).
##   godot --path game --resolution 1440x810 --script res://tools/shot_chair3d.gd -- --nosave --out=DIR [--at=0,2.5,9] [--seed=N] [--pilot=fast]
## Prints `shot_chair3d: <file>` for each frame and `shot_chair3d: OK`.

const Race := preload("res://scripts/chair3d/race.gd")
const Pilots := preload("res://scripts/chair3d/pilots.gd")
const Stage := preload("res://scripts/chair3d/stage.gd")

var _race: RefCounted
var _pilot: RefCounted
var _stage: Node3D
var _times: Array = [0.0]
var _out := ""
var _tick := 0
var _next := 0
var _wait := 0


func _init() -> void:
	var seed := 1
	var mode := "fast"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			_out = a.trim_prefix("--out=")
		elif a.begins_with("--at="):
			_times = Array(a.trim_prefix("--at=").split(",")).map(func(t: String) -> float: return float(t))
		elif a.begins_with("--seed="):
			seed = int(a.trim_prefix("--seed="))
		elif a.begins_with("--pilot="):
			mode = a.trim_prefix("--pilot=")
	_race = Race.new({"id": 8, "chair": 0, "kit": 0, "seed": seed})
	_pilot = Pilots.new(mode)
	_stage = Stage.new()
	root.add_child(_stage)
	_stage.build(_race)


func _process(dt: float) -> bool:
	if _next >= _times.size():
		print("shot_chair3d: OK")
		return true
	var goal := int(round(float(_times[_next]) * 120.0))
	if _tick < goal:
		while _tick < goal and not _race.done:
			_stage.remember(_race)
			_race.step(Race.TICK, _pilot.command(_race, _tick))
			_tick += 1
		_race.events.clear()
		_wait = 0
	_stage.draw(_race, 1.0, 1.0 / 60.0)
	_wait += 1
	if _wait < 8:
		return false
	var img := root.get_viewport().get_texture().get_image()
	var f := _out.path_join("godot_%05.2f.png" % float(_times[_next]))
	img.save_png(f)
	print("shot_chair3d: ", f)
	_next += 1
	return false
