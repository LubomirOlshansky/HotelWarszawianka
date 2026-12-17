extends SceneTree
## An evening at the 3D padel club, played by touching the buttons: title and its views, the
## introduction, a match to its end, pause, replay, result, highlight, rematch, the ball machine, the
## target challenge and back to the city. Guards that every stage leads to the next, that a pause
## stops the clock, that a replay changes nothing in the match, that each match is reported once, and
## that nothing is left behind on the audio server.
##   godot --headless --path game --fixed-fps 30 --script res://tools/check_padel3d_flow.gd -- --nosave
## With --shots=DIR (and a window) it saves a picture of every stage instead of hurrying.

const Match := preload("res://scripts/padel3d/match3d.gd")

var _m: Match
var _bad := 0
var _shots := ""
var _ended := 0
var _left := 0


func _init() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			_shots = a.get_slice("=", 1)
	_go.call_deferred()


func _go() -> void:
	root.size = Vector2i(1688, 780)
	var buses := AudioServer.bus_count
	_m = Match.new()
	root.add_child(_m)
	_m.finished.connect(func(_a: int, _b: int, _s: Dictionary) -> void: _ended += 1)
	_m.done.connect(func(_a: int, _b: int, _s: Dictionary) -> void: _left += 1)
	_m.enter({"menus": true, "seed": 5, "touch": true, "auto_play": true, "stay_on": true, "quality": 2,
		"indoor": "--hall" in OS.get_cmdline_user_args()})
	await _wait(1.0)
	_is("title", &"title", &"title")
	await _shot("1-title")
	await _tap(&"camera")
	await _shot("2-sideline")
	await _tap(&"camera")
	await _shot("3-club")
	await _tap(&"camera")
	await _tap(&"match")
	await _tap(&"tiebreak")
	await _shot("4-match")
	await _tap(&"start")
	_is("introduction", &"intro", &"intro")
	await _wait(0.8)
	await _shot("5-intro")
	await _tap(&"skip")
	_is("skipped", &"play", &"none")
	await _until(func() -> bool: return _m.sim.rally_hits >= 4, 60.0)
	await _shot("6-play")
	_m.toggle_pause()
	_is("pause", &"pause", &"pause")
	var tick := _m.sim.tick
	var ball := _m.sim.ball.position
	await _wait(0.5)
	await _shot("7-pause")
	await _tap(&"replay")
	_is("replay", &"replay", &"replay")
	await _wait(1.5)
	await _tap(&"freeze")
	var held := _m._take_t
	await _shot("8-replay")
	_want(held > 0.5 and _m._take_t == held, "the replay did not hold still")
	await _tap(&"replay_cam")
	await _wait(0.5)
	await _shot("9-replay-2")
	await _tap(&"replay_cam")
	await _wait(0.5)
	await _shot("10-replay-3")
	await _tap(&"exit")
	_is("after the replay", &"pause", &"pause")
	_want(_m.sim.tick == tick and _m.sim.ball.position == ball, "the match moved while it was paused")
	await _wait(0.3)
	await _shot("11-back")
	await _tap(&"resume")
	_is("resumed", &"play", &"none")
	await _until(func() -> bool: return _m.stage == &"result", 600.0)
	_is("result", &"result", &"result")
	_want(_ended == 1, "the match was reported %d times" % _ended)
	_want(_m.tally.points.x + _m.tally.points.y >= 7, "points were not counted")
	_want(_m.tally.longest > 1 and _m.tally.your_hits > 0, "hits were not counted")
	await _wait(0.4)
	await _shot("12-result")
	await _tap(&"analysis")
	await _shot("13-analysis")
	await _tap(&"highlight")
	_is("highlight", &"replay", &"replay")
	await _until(func() -> bool: return _m.stage == &"result", 90.0)
	_is("highlight over", &"result", &"result")
	await _tap(&"rematch")
	_want(_m.sim.score.points == Vector2i.ZERO and _m.tally.longest == 0, "a rematch did not start from zero")
	await _tap(&"skip")
	await _wait(1.0)
	_m.toggle_pause()
	await _tap(&"quit")
	_is("one tap on Leave match only asks", &"pause", &"pause")
	await _tap(&"quit")
	_is("left the match", &"title", &"title")
	_want(_ended == 1, "an abandoned match was reported")
	await _practice(&"target", "14-target", 12)
	await _practice(&"practice", "16-machine", 20)
	await _tap(&"leave")
	_want(_left == 1, "back to the city was sent %d times" % _left)
	_m.queue_free()
	await _wait(0.3)
	_want(AudioServer.bus_count == buses, "audio buses were left behind")
	print("padel3d flow: ", "OK" if _bad == 0 else "%d FAILED" % _bad)
	# The sound server lets go of the last sounds on its own clock.
	for i in 12:
		OS.delay_msec(25)
		await process_frame
	quit(0 if _bad == 0 else 1)


func _practice(kind: StringName, shot: String, balls: int) -> void:
	await _tap(&"practice")
	await _tap(kind)
	await _tap(&"start")
	_is("practice", &"play", &"none")
	_want(not _m._athletes[1].visible and not _m._athletes[2].visible, "others stand on the practice court")
	await _until(func() -> bool: return _m.tally.fed >= 2, 30.0)
	await _shot(shot)
	await _until(func() -> bool: return _m.stage == &"result", 300.0)
	_is("practice over", &"result", &"result")
	_want(_m.tally.fed == balls, "%s fed %d balls" % [kind, _m.tally.fed])
	_want(_m.tally.returned > 0, "no %s ball came back" % kind)
	await _wait(0.4)
	await _shot(shot + "-result")
	await _tap(&"to_title")
	_is("back at the club", &"title", &"title")


func _tap(id: StringName) -> void:
	await _wait(0.3)
	_m._menus.reveal(id)
	var rects: Dictionary = _m._menus.hit_rects()
	if not rects.has(id):
		_want(false, "no button '%s' on %s" % [id, _m._menus.screen()])
		return
	for down: bool in [true, false]:
		var t := InputEventScreenTouch.new()
		t.position = (rects[id] as Rect2).get_center()
		t.pressed = down
		Input.parse_input_event(t)
		await process_frame
	await _wait(0.3)


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout
	await process_frame


func _until(ready: Callable, seconds: float) -> void:
	var end := seconds
	while end > 0.0 and not ready.call():
		await process_frame
		end -= root.get_process_delta_time()
	_want(end > 0.0, "waited %d s for nothing" % int(seconds))


func _is(what: String, stage: StringName, screen: StringName) -> void:
	_want(_m.stage == stage and _m._menus.screen() == screen,
			"%s: stage %s, screen %s" % [what, _m.stage, _m._menus.screen()])


func _want(good: bool, why: String) -> void:
	if not good:
		_bad += 1
		print("padel3d flow: ", why)


func _shot(name: String) -> void:
	if _shots == "":
		return
	await process_frame
	RenderingServer.force_draw(false)
	root.get_texture().get_image().save_png(_shots.path_join(name + ".png"))
