extends SceneTree
## An evening at the 3D padel club, played by touching the buttons: title and its views, the
## introduction, a match to its end, pause, replay, result, highlight, rematch, the ball machine, the
## target challenge and back to the city. Guards that every stage leads to the next, that a pause
## stops the clock, that a replay changes nothing in the match, that each match is reported once, and
## that nothing is left behind on the audio server. Then the first-time lesson: a first visit opens it,
## every step has its words for touch, keys and pad in both languages, a normal Skip saves progress
## and leads to the club, and How to play brings the lesson back.
##   godot --headless --path game --fixed-fps 30 --script res://tools/check_padel3d_flow.gd -- --nosave
## With --shots=DIR (and a window) it saves a picture of every stage instead of hurrying.

const Match := preload("res://scripts/padel3d/match3d.gd")
const Stroke := preload("res://scripts/padel3d/stroke.gd")
const Lang := preload("res://scripts/lang.gd")

var _m: Match
var _bad := 0
var _shots := ""
var _size := Vector2i(1688, 780)
var _ended := 0
var _left := 0


## The padel art in, the way padel_door.gd waits for it in the game: worker-thread loads through
## threaded_art.gd, so nothing here loads on the main thread (the 4.7.2 shader-lock deadlock).
func _art_in() -> void:
	var art := preload("res://scripts/threaded_art.gd")
	var files: PackedStringArray = preload("res://scripts/padel_door.gd").ART_3D
	art.request(files)
	while not art.ready(files):
		art.poll(files)
		await process_frame


func _init() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			_shots = a.get_slice("=", 1)
		elif a.begins_with("--size="):
			_size = Vector2i(int(a.get_slice("=", 1).get_slice("x", 0)), int(a.get_slice("=", 1).get_slice("x", 1)))
	_go.call_deferred()


func _go() -> void:
	await _art_in()
	root.size = _size
	var buses := AudioServer.bus_count
	_m = Match.new()
	root.add_child(_m)
	_m.finished.connect(func(_a: int, _b: int, _s: Dictionary) -> void: _ended += 1)
	_m.done.connect(func(_a: int, _b: int, _s: Dictionary) -> void: _left += 1)
	_m.enter({"menus": true, "seed": 5, "touch": true, "auto_play": true, "stay_on": true, "quality": 2,
		"indoor": "--hall" in OS.get_cmdline_user_args()})
	await _wait(1.0)
	_is("title", &"title", &"title")
	_a13_samplers()
	await _shot("1-title")
	_fingers("title")
	# The side screens of the club: each opens, shows only fingertip-sized buttons and closes again.
	for side: Array in [[&"venues", &"back", "1b-venues"], [&"settings", &"done", "1c-settings"], [&"help", &"done", "1d-help"]]:
		await _tap(side[0])
		_is("%s opens" % side[0], &"title", side[0])
		await _wait(0.3)
		await _shot(side[2])
		_fingers(String(side[0]))
		await _tap(side[1])
		_is("%s closes" % side[0], &"title", &"title")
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
	_m.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_is("Android Back pauses", &"pause", &"pause")
	_m.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_is("Android Back resumes", &"play", &"none")
	_m.toggle_pause()
	_is("pause", &"pause", &"pause")
	var tick := _m.sim.tick
	var ball := _m.sim.ball.position
	await _wait(0.5)
	await _shot("7-pause")
	_want(_m._menus.scroll_max() == 0.0, "Pause scrolls: its actions must be one page")
	_fingers("pause")
	await _tap(&"replay")
	_is("replay", &"replay", &"replay")
	await _wait(1.5)
	await _tap(&"freeze")
	var held := _m._take_t
	_replay_walls(false, true)
	await _shot("8-replay")
	_want(held > 0.5 and _m._take_t == held, "the replay did not hold still")
	await _tap(&"replay_cam")
	await _wait(0.5)
	_replay_walls(true, false)
	await _shot("9-replay-2")
	await _tap(&"replay_cam")
	await _wait(0.5)
	_replay_walls(false, false)
	await _shot("10-replay-3")
	await _tap(&"exit")
	_is("after the replay", &"pause", &"pause")
	_want(_m.sim.tick == tick and _m.sim.ball.position == ball, "the match moved while it was paused")
	await _wait(0.3)
	_replay_walls(false, false)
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
	_fingers("result")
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
	# The boar is on the court when the match is left: she must not stay on the title.
	_m._guest.come(_m.sim)
	await _wait(0.5)
	_want(_m._guest.visible, "the boar on the court isn't drawn")
	_m.toggle_pause()
	await _tap(&"quit")
	_is("one tap on Leave match only asks", &"pause", &"pause")
	await _tap(&"quit")
	_is("left the match", &"title", &"title")
	_want(not _m._guest.here() and not _m._guest.visible, "the boar stayed on the title")
	_want(_ended == 1, "an abandoned match was reported")
	_m.stage = &"result"
	_m._menus.show_screen(&"result")
	_m.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_is("Android Back leaves the result", &"title", &"title")
	await _practice(&"target", "14-target", 12)
	await _practice(&"practice", "16-machine", 20)
	await _tap(&"leave")
	_want(_left == 1, "back to the city was sent %d times" % _left)
	_m.queue_free()
	await _wait(0.3)
	await _score_feedback()
	await _cup()
	await _lesson()
	_want(AudioServer.bus_count == buses, "audio buses were left behind")
	print("padel3d flow: ", "OK" if _bad == 0 else "%d FAILED" % _bad)
	# The sound server lets go of the last sounds on its own clock.
	for i in 12:
		OS.delay_msec(25)
		await process_frame
	quit(0 if _bad == 0 else 1)


func _replay_walls(hide_left: bool, hide_right: bool) -> void:
	var frame := _m._court.get_node("SideFrame") as MeshInstance3D
	var bounds := frame.mesh.get_aabb()
	_want((bounds.position.x >= 0.0) == hide_left and (bounds.end.x <= 0.0) == hide_right,
		"replay or pause has the wrong side-wall visibility")


func _practice(kind: StringName, shot: String, balls: int) -> void:
	await _tap(&"practice")
	await _tap(kind)
	await _tap(&"start")
	_is("practice", &"play", &"none")
	var parked: Array[PackedFloat32Array] = []
	for i in range(1, 4):
		_want(not _m._athletes[i].visible, "others stand on the practice court")
		var pose := PackedFloat32Array()
		_m._athletes[i].save_pose(pose)
		parked.append(pose)
	_want((_m._drill != null) == (kind == &"target") and _m._lesson == null, "%s runs the wrong drill" % kind)
	await _until(func() -> bool: return _m.tally.fed >= 2, 30.0)
	for i in range(1, 4):
		var pose := PackedFloat32Array()
		_m._athletes[i].save_pose(pose)
		_want(pose == parked[i - 1], "practice moved an invisible athlete")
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


## Every button on show has a touch area of at least 44 pt (the UI kit's HIT_MIN).
func _fingers(what: String) -> void:
	var u := maxf(float(_size.y) / 390.0, 0.85)
	var rects: Dictionary = _m._menus.hit_rects()
	_want(not rects.is_empty(), "%s shows no buttons" % what)
	for id: Variant in rects:
		var r: Rect2 = rects[id]
		_want(r.size.x >= 43.5 * u and r.size.y >= 43.5 * u, "%s: '%s' is smaller than a finger (%s)" % [what, id, r.size / u])


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout
	await process_frame


func _until(ready: Callable, seconds: float) -> void:
	var end := seconds
	while end > 0.0 and not ready.call():
		await process_frame
		end -= root.get_process_delta_time()
	_want(end > 0.0, "waited %d s for nothing" % int(seconds))


## No surface of the built court samples anisotropically with repeat: the iPhone 11's GPU has no
## sampler slot for it, and its pipelines then fail to build and draw black (check_shader_budget.gd
## `aniso_repeat` has the why).
func _a13_samplers() -> void:
	var budget := preload("res://tools/check_shader_budget.gd")
	var seen := 0
	for g: Node in _m.find_children("*", "GeometryInstance3D", true, false):
		var mats: Array[Material] = [(g as GeometryInstance3D).material_override]
		if g is MeshInstance3D and (g as MeshInstance3D).mesh != null:
			var mi := g as MeshInstance3D
			for i in mi.mesh.get_surface_count():
				mats.append(mi.get_surface_override_material(i))
				mats.append(mi.mesh.surface_get_material(i))
		for mat in mats:
			var bad := ""
			if mat is BaseMaterial3D:
				var b := mat as BaseMaterial3D
				var aniso := b.texture_filter in [BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC, BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS_ANISOTROPIC]
				if aniso and b.texture_repeat:
					bad = "a material with an anisotropic filter and texture_repeat (the A13 has no sampler slot for it)"
				elif not b.texture_repeat and b.albedo_texture != null and g is MeshInstance3D:
					bad = _uv_past_clamp(g as MeshInstance3D, b)
			elif mat is ShaderMaterial and (mat as ShaderMaterial).shader != null:
				var u: String = budget.aniso_repeat((mat as ShaderMaterial).shader.code)
				if u != "":
					bad = "shader %s's %s, anisotropic with repeat_enable (the A13 has no sampler slot for it)" % [(mat as ShaderMaterial).shader.resource_path, u]
			if mat != null:
				seen += 1
			if bad != "":
				print("padel3d flow: FAIL %s on %s" % [bad, g.get_path()])
				_bad += 1
				return
	if seen < 20:
		print("padel3d flow: FAIL the sampler walk saw only %d materials" % seen)
		_bad += 1


## A clamped texture shows only U and V 0..1: a surface of that material with UVs past it smears the
## edge texel over the rest (the board signs once did, repeated by UV after they lost repeat).
func _uv_past_clamp(mi: MeshInstance3D, mat: Material) -> String:
	for i in mi.mesh.get_surface_count():
		if mi.get_surface_override_material(i) != mat and mi.mesh.surface_get_material(i) != mat and mi.material_override != mat:
			continue
		var uvs: Variant = mi.mesh.surface_get_arrays(i)[Mesh.ARRAY_TEX_UV]
		if uvs == null:
			continue
		for uv: Vector2 in uvs as PackedVector2Array:
			if uv.x < -0.001 or uv.x > 1.001 or uv.y < -0.001 or uv.y > 1.001:
				return "a clamped texture with UV %s past 0..1 (its edge texel smears)" % uv
	return ""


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


## Deliver simulator events to the match and check the live score and queued umpire audio.
func _score_feedback() -> void:
	var language: String = Lang.code
	for row: Array in [["en", "Golden point"], ["pl", "Złoty punkt"]]:
		Lang.code = row[0]
		_m = Match.new()
		root.add_child(_m)
		_m.enter({"mode": &"story", "story": true, "stay_on": true,
			"settings": {"lesson": true, "swipe_seen": true, "intro": false}})
		_m.sim.score.points = Vector2i(3, 2)
		_score_point(1)
		_m.sound.step(2.0)
		_want(_m._hud._card_title == row[1], "story at 40–40 did not show %s" % row[1])
		_want(not _m.sound.heard.has("say_deuce"), "story at 40–40 announced deuce in %s" % row[0])
		_score_point(0)
		_want(_m.sim.score.games == Vector2i(1, 0), "the golden point did not decide the game")
		_m.queue_free()
		await _wait(0.2)
	Lang.code = language

	# A tap between points opens the next one, and letting go of that tap must not serve it.
	_m = Match.new()
	root.add_child(_m)
	_m.enter({"mode": &"story", "story": true, "stay_on": true, "settings": {"lesson": true, "swipe_seen": true, "intro": false}})
	_score_point(0)
	for tick: int in range(Match.Sim.SKIP_AFTER_TICKS + 1):
		_m.sim.step()
	var finger := InputEventScreenTouch.new()
	finger.position = Vector2(root.size) * Vector2(0.6, 0.4)
	finger.pressed = true
	_m._unhandled_input(finger)
	_m.sim.step()
	_want(_m.sim.phase == &"ready", "a tap did not end the break: %s" % _m.sim.phase)
	var lift := finger.duplicate() as InputEventScreenTouch
	lift.pressed = false
	_m._unhandled_input(lift)
	for tick: int in range(4):
		_m.sim.step({0: _m._controls.command(1.0 / 60.0)})
	_want(_m.sim.phase == &"ready", "letting go of the tap that ended the break served the ball")
	_m.queue_free()
	await _wait(0.2)

	_m = Match.new()
	root.add_child(_m)
	_m.enter({"mode": &"full", "stay_on": true, "settings": {"intro": false}})
	for sample: Array in [[-7, "late"], [-6, "perfect"], [8, "perfect"], [9, "perfect"], [10, "early"]]:
		var timing := Stroke.timing_for(17 + sample[0], 1.0, true)
		_m._show_shot({"velocity": Vector3.ONE, "stroke": &"drive", "timing": timing})
		var caption := _m._menus.words("w_" + sample[1])
		_want(_m._hud._shot.begins_with(caption + " · "), "wrong HUD timing feedback at offset %d" % sample[0])
	# Review OP21-E2: a fault's advice only when the player made it; the partner's net ball is not the player's.
	_want(_m._tip("Net", 0) != "", "the player's own net ball gave no tip")
	for other: int in [1, 2, 3]:
		_want(_m._tip("Net", other) == "", "player %d's net ball told the player how to swing" % other)
	_m.sim.resume(Vector2i(5, 0), Vector2i.ZERO, 5, -1)
	_m.sim.score.points = Vector2i(3, 0)
	_score_point(0)
	_want(_m._hud.get("_sets") == Vector2i(1, 0) and _m._hud._games_us == 0,
		"full scoreboard did not show the set won as games returned to 0–0")
	_m.queue_free()
	await _wait(0.2)

	_m = Match.new()
	root.add_child(_m)
	_m.enter({"settings": {"intro": false}, "stay_on": true,
		"resume": {"mode": &"full", "games": [2, 2], "sets": [1, 0]}})
	_m.toggle_pause()
	_m.toggle_pause()
	_want(_m._hud.get("_sets") == Vector2i(1, 0) and _m._hud._games_us == 2 and _m._hud._games_them == 2,
		"resumed full scoreboard did not show sets 1–0 and games 2–2")
	_m.queue_free()
	await _wait(0.2)


## The cup from its last round: the final's pair on court, a loss that keeps the round, a win that gives
## the title and starts again; and the flame, tapped with a finger, only when it is full.
func _cup() -> void:
	const Pairs := preload("res://scripts/padel_pairs.gd")
	var kept := {}
	_m = Match.new()
	root.add_child(_m)
	_m.keep.connect(func(k: String, v: Variant) -> void: kept[k] = v)
	_m.enter({"menus": true, "touch": true, "stay_on": true, "fixed_venue": true, "cup": {"round": Pairs.FINAL, "titles": 0},
		"settings": {"lesson": true, "swipe_seen": true, "intro": false}})
	await _tap(&"match")
	await _shot("18-cup")
	await _tap(&"start")
	_want(_m.mode == &"cup" and _m._cast.slice(2) == Array(Pairs.pair(Pairs.FINAL)["players"], TYPE_STRING, "", null) and _m._them().contains("Zbyszek"),
		"the final does not stand Prezes and Zbyszek on the court: %s, %s" % [_m._cast, _m._them()])
	_m.auto_play = true
	for won: bool in [false, true]:
		_want(_m.sim.power_on and not bool(_m._hud.layout()["power_hit"].size.x < 43.5 * _m._hud.layout()["scale"]), "the flame is missing or smaller than a finger")
		if won:
			_touch_flame()
			_want(not _m._armed, "an empty flame armed a PETARDA")
			_m.sim.bars[0] = 1.0
			_m._show_play()
			_touch_flame()
			_want(_m._armed and _m._turned(_m._controls.command(0.0))["petarda"], "a full flame did not arm the PETARDA")
		_m.sim.resume(Vector2i(2, 2))
		_m.sim.score.points = Vector2i(3, 0) if won else Vector2i(0, 3)
		_score_point(0 if won else 1)
		var cup: Dictionary = kept.get("cup", {})
		_want(cup == ({"round": 0, "titles": 1} if won else {"round": Pairs.FINAL, "titles": 0}), "after %s the final the cup is %s" % ["winning" if won else "losing", cup])
		await _until(func() -> bool: return _m.stage == &"result", 8.0)
		await _wait(0.4)
		await _shot("19-cup-%s" % ("won" if won else "lost"))
		_fingers("cup result")
		await _tap(&"rematch")
	_want(_m._pair == 0 and _m._cast[2] == "kasia", "a won cup did not start again with the first pair")
	var open: Dictionary = _m._open_match()
	_want(open["mode"] == "cup" and open["pair"] == 0, "an open cup match forgot its pair: %s" % open)
	for pair: Dictionary in Pairs.PAIRS:
		for line: String in ["_d", "_won", "_lost"]:
			_want(_m._menus.words(str(pair["id"]) + line) != str(pair["id"]) + line, "no words for %s%s" % [pair["id"], line])
	_m.queue_free()
	await _wait(0.2)


func _touch_flame() -> void:
	for down: bool in [true, false]:
		var t := InputEventScreenTouch.new()
		t.position = (_m._hud.layout()["power_hit"] as Rect2).get_center()
		t.pressed = down
		_m._unhandled_input(t)
	_want(not _m._controls.holding(), "a tap on the flame also began a swing")


func _score_point(team: int) -> void:
	_m.sim._events.clear()
	_m.sim._point(team, &"Double bounce", Vector3.ZERO)
	for event: Dictionary in _m.sim._events:
		_m._on_event(event)


## Drags a finger from the middle of the court by `by` HUD units; `lift` lets it go there.
func _swipe_to(by: Vector2, lift: bool) -> void:
	var at := Vector2(root.size) * Vector2(0.55, 0.4)
	var to: Vector2 = at + by * float(_m._hud.layout()["scale"])
	if not lift:
		var press := InputEventScreenTouch.new()
		press.position = at
		press.pressed = true
		_m._unhandled_input(press)
		for part: float in [0.3, 0.6, 1.0]:
			var drag := InputEventScreenDrag.new()
			drag.position = at.lerp(to, part)
			_m._unhandled_input(drag)
	else:
		var up := InputEventScreenTouch.new()
		up.position = to
		_m._unhandled_input(up)


func _lesson() -> void:
	const Lesson := preload("res://scripts/padel3d/lesson.gd")
	var kept := {}
	for round in 2:
		_m = Match.new()
		root.add_child(_m)
		_m.keep.connect(func(k: String, v: Variant) -> void: kept[k] = v)
		_m.enter({"menus": true, "seed": 5, "touch": true, "stay_on": true, "quality": 0, "settings": kept.duplicate()})
		await _wait(0.5)
		if round == 1:
			_is("a second visit opens on the title", &"title", &"title")
			await _tap(&"help")
			await _tap(&"lesson")
			_want(_m.mode == &"lesson" and _m._lesson != null and _m._lesson.total() == Lesson.STEPS.size(), "How to play did not start the full lesson again")
			_m.queue_free()
			await _wait(0.2)
			break
		_want(_m.mode == &"lesson" and _m.stage == &"play" and not _m._hud._lesson_text.is_empty(), "a first visit did not open the lesson")
		# F 2026-12-20: no serve or hit hint under the lesson's card (it stood under it on the phone).
		await _wait(0.5)
		_want(_m.lesson_card_up() and str(_m._hud._hint).is_empty(), "a hint (%s) shows under the lesson's card" % _m._hud._hint)
		# Every step's words in both languages for each kind of input.
		for st: Dictionary in Lesson.STEPS:
			for how in ["touch", "keys", "pad"]:
				var key := "lesson_%s_%s" % [st["key"], how]
				var row: Array = _m._menus._words.get(key, [[""]])[0]
				_want(row.size() == 2 and str(row[0]).length() > 8 and str(row[1]).length() > 8, "no Polish and English words for %s" % key)
		# The steps end on what the player does, one at a time.
		var l: RefCounted = _m._lesson
		_want(l.total() == 3 and l.key() == "aim", "a first visit's lesson does not start with the swipe (%s, %d steps)" % [l.key(), l.total()])
		var timed := Lesson.new(&"first")
		_want(not timed.waited(19.0) and timed.waited(1.1) and timed.finished, "the lesson before a first match can hold the player past 20 seconds")
		var again := Lesson.new(&"swipe")
		_want(again.total() == 1 and again.key() == "aim" and again.waited(10.1), "a player from an older build does not get the short swipe demo")
		l = Lesson.new()
		_want(l.total() == Lesson.STEPS.size() and not l.waited(600.0), "the full lesson lost a step or ends by itself")
		l.struck(&"drive", 0.0, {"aim_x": 0.8})
		l.struck(&"drive", 0.0, {"aim_x": 0.9})
		_want(l.key() == "aim", "aiming twice to one side ended the aiming step")
		l.struck(&"drive", 0.0, {"aim_x": -0.7})
		_want(l.key() == "hit", "aiming to both sides did not end the aiming step")
		l.struck(&"drive", 0.9, {})
		_want(l.key() == "hit", "a late shot counted as on time")
		l.struck(&"drive", 0.1, {})
		l.struck(&"drive", 0.0, {})
		_want(l.key() == "power" and l.struck(&"drive", 0.0, {"power": 0.95}), "the hitting or power step did not end")
		_want(not l.struck(&"drive", 0.0, {}) and l.key() == "move", "a shot ended the moving step")
		_want(l.walked(3.0) and l.key() == "lob", "walking did not end the moving step")
		_want(not l.struck(&"drive", 0.0, {}) and l.struck(&"lob", 0.0, {}), "the lob step took a drive")
		_want(not l.struck(&"slice", 0.0, {}) and l.struck(&"drop", 0.0, {}) and l.finished, "the drop-shot step took a slice")
		# A swipe shows itself: the gold ring on the far court on the side it points to, and its trail.
		for way: float in [-1.0, 1.0]:
			_swipe_to(Vector2(way * 60.0, 0.0), false)
			_m._show_play()
			var side: int = _m.sim.side_of(0)
			_want(_m._aim_spot.visible and _m._aim_spot.position.x * side * way > 1.0 and _m._aim_spot.position.z * side < -1.0,
				"a swipe to %s shows its spot at %s" % ["the right" if way > 0.0 else "the left", _m._aim_spot.position])
			_want(_m._hud._trail.size() > 1 and _m._hud._trail_left > 0.0 and _m._hud._charge > 0.0, "a swipe left no trail or lost its power ring")
			var shown: Dictionary = _m._controls.preview()
			_swipe_to(Vector2(way * 60.0, 0.0), true)
			var played: Dictionary = _m._controls.command(0.0)
			_want(is_equal_approx(shown.aim, played.aim_x) and is_equal_approx(shown.depth, played.depth) and shown.shot == played.shot,
				"the swipe played %s after showing %s" % [played, shown])
			_m._show_play()
			_want(not _m._aim_spot.visible, "the aim stayed on the court after the swipe")
		# Skip from the card's own button: the lesson is seen and the club opens.
		_m._lesson = Lesson.new()
		_m._show_lesson()
		var r: Rect2 = _m._hud.layout()["lesson_skip_hit"]
		_want(r.size.x >= 43.5 * _m._hud.layout()["scale"] and r.size.y >= 43.5 * _m._hud.layout()["scale"], "the lesson's Skip is smaller than a finger")
		var touch := InputEventScreenTouch.new()
		touch.position = r.get_center()
		touch.pressed = true
		_m._unhandled_input(touch)
		touch.pressed = false
		touch.canceled = true
		_m._unhandled_input(touch)
		_want(_m._lesson != null and _m.stage == &"play" and _m.lesson_card_up(), "canceling Skip closed the lesson")
		_want(not kept.has("lesson") and not kept.has("swipe_seen"), "canceling Skip saved lesson progress")
		touch.canceled = false
		_m._unhandled_input(touch)
		_want(_m._lesson != null, "releasing after a canceled Skip still closed the lesson")
		for down: bool in [true, false]:
			touch.pressed = down
			_m._unhandled_input(touch)
		_want(kept.get("lesson", false) and kept.get("swipe_seen", false) and _m.stage == &"title" and _m._hud._lesson_text.is_empty(), "Skip did not save the lesson and open the club")
		_m.queue_free()
		await _wait(0.2)
