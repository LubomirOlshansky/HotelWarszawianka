extends SceneTree
## Renders Circle Back's floor at chosen race times to PNG, for side-by-side checks against the reference's
## captures (the race driven by the `fast` test pilot from the grid, seed fixed).
##   godot --path game --resolution 1440x810 --script res://tools/shot_chair3d.gd -- --nosave --out=DIR [--at=0,2.5,9] [--seed=N] [--pilot=fast]
##   ... --fixed-fps 60 ... -- --nosave --out=DIR --view [--at=...] [--touch] [--menu] [--lang=en] [--hold] [--clean] [--promo]: the whole floor view (--menu: the lobby menu, no pilot) (floor.gd: HUD,
##   countdown, card) in wall time from its start, the pilot on slot 0; --touch shows the touch pads.
## Prints `shot_chair3d: <file>` for each frame and `shot_chair3d: OK`.

const Race := preload("res://scripts/chair3d/race.gd")
const Pilots := preload("res://scripts/chair3d/pilots.gd")
const Stage := preload("res://scripts/chair3d/stage.gd")
const Floor := preload("res://scripts/chair3d/floor.gd")

var _race: RefCounted
var _pilot: RefCounted
var _stage: Node3D
var _times: Array = [0.0]
var _out := ""
var _tick := 0
var _next := 0
var _wait := 0
var _floor: CanvasLayer
var _clock := 0.0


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
		elif a.begins_with("--lang="):
			load("res://scripts/lang.gd").set_code(a.trim_prefix("--lang="))  # pl or en on every word
	if "--view" in OS.get_cmdline_user_args():
		_floor = Floor.new()
		_floor.auto = mode
		_floor.pause_on_focus = false
		root.add_child(_floor)
		if "--menu" in OS.get_cmdline_user_args():
			_floor.auto = ""
			_floor.open()
		else:
			_floor.start(seed)
		_floor.hold_card = "--hold" in OS.get_cmdline_user_args()
		_floor.clean = "--clean" in OS.get_cmdline_user_args()  # the HUD's reel frame (hud.gd `clean`)
		if _floor.hud != null:
			_floor.hud.clean = _floor.clean  # the promotion and the card stay up (reels)
		if "--touch" in OS.get_cmdline_user_args():
			_floor.device = "touch"
		return
	_race = Race.new({"id": 8, "chair": 0, "kit": 0, "seed": seed})
	_pilot = Pilots.new(mode)
	_stage = Stage.new()
	root.add_child(_stage)
	_stage.build(_race)


func _process(dt: float) -> bool:
	if _next >= _times.size():
		print("shot_chair3d: OK")
		return true
	if _floor != null:
		if "--promo" in OS.get_cmdline_user_args() and _floor.phase == _floor.Phase.RACE:
			_floor._promote()  # straight to the promotion (framing it without a whole race)
		_clock += dt
		if _clock + 1e-6 < float(_times[_next]):
			return false
		_save(float(_times[_next]))
		return false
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
	_save(float(_times[_next]))
	return false


func _save(t: float) -> void:
	var img := root.get_viewport().get_texture().get_image()
	var f := _out.path_join("%s_%05.2f.png" % ["view" if _floor != null else "godot", t])
	img.save_png(f)
	print("shot_chair3d: ", f)
	_next += 1
