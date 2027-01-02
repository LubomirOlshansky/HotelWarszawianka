extends SceneTree
## The pixel-art scenes of the quests (pixel_scene.gd, activity.gd `play_scenes`):
##  1. what is stored: every scene of data/pixel_scenes.json has its pictures, they all unpack inside the
##     frame, its words (and the cards of `notes`) are in both languages and fit one line on the narrowest phone, and it is small;
##  2. playing: the game is paused, the city not drawn and the HUD away while a scene is up; the scenes
##     follow each other to the end, then `then` comes once and all three are back, the HUD as it was;
##  3. a tap: nothing in the first moment, then it ends them all; what goes up is never swallowed,
##     what goes down is; a pedal held into a scene is let go;
##  4. `then` still comes when there is nothing to show or nobody to show it to.
##  5. a quest's own film (activity.gd `_intro_film`) comes once the run has begun, and never in a run played again; the
##     opening's (`PixelScene.play`) holds the game and lets go of it, and goes straight on without a picture.
##   godot --headless --path game --script res://tools/check_pixel_scenes.gd -- --nosave
const Fakes := preload("res://tools/fakes.gd")
const Activity := preload("res://scripts/activity.gd")
const GameCtx := preload("res://scripts/game_ctx.gd")
const PauseReasons := preload("res://scripts/pause_reasons.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const DialogueLines := preload("res://scripts/dialogue.gd")

## One scene's file, at most (KB): they ship inside the app.
const KB := 600
## The caption's room on the narrowest phone the game runs on (points), at its size in pixel_scene.gd.
const ROOM := 520.0
const CAPTION := 20

var bad: Array[String] = []
var _job: Activity
var _hud: Fakes.Hud
var _pause: PauseReasons
var _drawn := true
var _thens := 0


func _init() -> void:
	_run.call_deferred()


func _ok(good: bool, what: String) -> void:
	if not good:
		bad.append(what)


func _run() -> void:
	await process_frame
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PixelScene.DATA))
	var ids: Array[String] = []
	for k: String in data:
		if not k.begins_with("_"):
			ids.append(k)
			_stored(k, data[k])
	_make()
	_plays(ids)
	await process_frame
	_taps(ids)
	await process_frame
	_nothing(ids)
	await process_frame
	_quest()
	await process_frame
	await _opening()
	await _paired_reels()
	if bad.is_empty():
		print("check_pixel_scenes: OK (%d scenes)" % ids.size())
	for b in bad:
		print("check_pixel_scenes: " + b)
	quit(0 if bad.is_empty() else 1)


func _stored(id: String, row: Dictionary) -> void:
	var path := PixelScene.ART % id
	var reel := load(path) as PixelReel
	_ok(reel != null and reel.frames.size() > 1, "%s has no pictures" % id)
	if reel == null:
		return
	_ok(FileAccess.get_file_as_bytes(path).size() < KB * 1024, "%s takes more than %d KB" % [id, KB])
	_ok(reel.at.size() == reel.frames.size() * 2, "%s: places and pictures don't match" % id)
	var first := Image.new()
	_ok(first.load_webp_from_buffer(reel.first) == OK and first.get_size() == reel.size, "%s: the first picture is not %s" % [id, reel.size])
	for i in reel.frames.size():
		if reel.frames[i].is_empty():
			continue
		var img := Image.new()
		var good := img.load_webp_from_buffer(reel.frames[i]) == OK
		var box := Rect2i(Vector2i(reel.at[i * 2], reel.at[i * 2 + 1]), img.get_size() if good else Vector2i.ZERO)
		_ok(good and Rect2i(Vector2i.ZERO, reel.size).encloses(box), "%s: picture %d does not fit the frame" % [id, i])
	var talk := DialogueLines.new()
	talk.lines = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	var font := UiKit.font_for(600)
	var before := -1.0
	for s: Array in row["says"]:
		_ok(float(s[0]) > before and float(s[0]) < reel.frames.size() / reel.fps, "%s: '%s' comes out of turn or after the end" % [id, s[2]])
		before = float(s[0])
		for tag: String in ([s[2], "who_" + str(s[1])] if s[2] != "" else []):
			var l: Array = talk.line(PixelScene.WORDS, tag, true)
			_ok(l.size() >= 2 and str(l[0]) != "" and str(l[1]) != "", "%s: no words for '%s'" % [id, tag])
			for text: String in l.slice(0, 2):
				_ok(font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, CAPTION).x <= ROOM, "%s: '%s' is too long for a small phone" % [id, text])
	for n: Array in row.get("notes", []):
		_ok(0.0 <= float(n[0]) and float(n[0]) < float(n[1]) and float(n[1]) <= reel.frames.size() / reel.fps, "%s: the card '%s' has no time of its own in the scene" % [id, n[3]])
		for tag: String in ([n[3]] if n[2] == "" else [n[3], "who_" + str(n[2])]):
			var l: Array = talk.line(PixelScene.WORDS, tag, true)
			_ok(l.size() >= 2 and str(l[0]) != "" and str(l[1]) != "", "%s: no words for '%s'" % [id, tag])
			for text: String in l.slice(0, 2):
				_ok(font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, CAPTION).x <= ROOM, "%s: '%s' is too long for a small phone" % [id, text])
	talk.free()


func _make() -> void:
	_hud = Fakes.Hud.new()
	root.add_child(_hud)
	_pause = PauseReasons.new(self)
	_pause.city_drawn_changed.connect(func(on: bool) -> void: _drawn = on)
	var ctx := GameCtx.new()
	ctx.pause = _pause
	_job = Activity.new()
	_job.hud = _hud
	_job.set("_scene_up", ctx.scene_up)
	# In a viewport of its own that nobody sees, as main.gd's city is under a scene: an activity may live there.
	var city := SubViewport.new()
	root.add_child(city)
	city.add_child(_job)
	_job.set_process(false)


func _show(ids: Array[String]) -> PixelScene:
	_thens = 0
	_job.play_scenes(ids, func() -> void: _thens += 1)
	if _job.pixel_scenes != null:
		_job.pixel_scenes.set_process(false)
	return _job.pixel_scenes


func _back_to_the_game(when: String) -> void:
	_ok(_thens == 1, "%s: what comes after was called %d times" % [when, _thens])
	_ok(not paused and _drawn and _hud.visible and _job.pixel_scenes == null, "%s: the pause, the city or the HUD did not come back" % when)


func _plays(ids: Array[String]) -> void:
	_hud.held = true
	var s := _show(ids)
	_ok(not _hud.held, "a pedal held into a scene stays pressed: the HUD hears no finger go up under the pause")
	_ok(s != null and paused and not _drawn and not _hud.visible, "a scene is up, but the game runs, the city is drawn or the HUD shows")
	_ok(s != null and s.get_viewport() == _hud.get_viewport(), "the scene is drawn into the city's hidden viewport: a grey screen")
	var seen: Array[String] = []
	for i in ids.size() * 1200:  # a minute a scene: a stuck one still ends the check, more scenes don't
		if _thens > 0:
			break
		if s.id not in seen:
			seen.append(s.id)
		s._process(0.05)
	_ok(seen == ids, "the scenes that played: %s, not %s" % [seen, ids])
	_back_to_the_game("played to the end")
	_hud.visible = false
	_show(ids)._age = 1.0
	_job.pixel_scenes.skip()
	_ok(not _hud.visible, "a HUD that was hidden before the scene shows after it")
	_hud.visible = true


func _taps(ids: Array[String]) -> void:
	var pedals := Pedals.new()
	pedals.process_mode = Node.PROCESS_MODE_ALWAYS
	root.add_child(pedals)
	var s := _show(ids)
	var down := InputEventScreenTouch.new()
	down.pressed = true
	var up := InputEventScreenTouch.new()
	root.push_input(down)
	_ok(_thens == 0, "a tap in the first moment lost the scenes")
	s._process(0.1)
	root.push_input(up)
	_ok(pedals.ups == 1, "a finger going up is swallowed")
	for i in 10:
		s._process(0.1)
	root.push_input(down)
	_ok(pedals.downs == 0, "a tap on the scenes also reaches the game")
	_back_to_the_game("skipped")
	pedals.free()


func _nothing(ids: Array[String]) -> void:
	_show(["no_such_scene"] as Array[String])
	_back_to_the_game("no such scene")
	_job.autopilot = true
	_show(ids)
	_back_to_the_game("the autopilot plays")
	_job.autopilot = false
	_job.set("_scene_up", Callable())
	_show(ids)
	_back_to_the_game("a game without the hold")


func _quest() -> void:
	for again: bool in [false, true]:
		var q := Quest.new()
		q.hud = _hud
		q.set("_scene_up", func(_on: bool) -> void: pass)
		q.intent = "replay" if again else ""
		root.add_child(q)
		q.set_process(false)
		q.start()
		_ok(q.begun == 1, "a quest with a film did not begin")
		_ok((q.pixel_scenes != null) == (not again), "a quest's film: %s" % ("a run played again has it too" if again else "a new run has none"))
		if q.pixel_scenes != null:
			_ok(q.pixel_scenes.id == "tajny_intro", "a quest plays another's film: %s" % q.pixel_scenes.id)
			q.pixel_scenes._age = 1.0
			q.pixel_scenes.skip()
			_ok(q.pixel_scenes == null and q.phase == Activity.Phase.RUN and q.begun == 1, "after its film the quest is not on, or began twice")
		q.free()


func _opening() -> void:
	var after := [0, false]
	var then := func(skipped: bool) -> void:
		after[0] += 1
		after[1] = skipped
	var rows: Array[Array] = []
	PixelScene.play(root, ["no_such_scene"], null, _pause, then)
	_ok(after[0] == 1 and not after[1] and not paused, "the opening without a picture does not go on")
	PixelScene.play(root, ["hero_fired"], null, _pause, then)
	var film := root.get_child(-1) as PixelScene
	# As in the game: the session, and with it `report`, begins after the film is up.
	PixelScene.report = func(id: String, how: String, ms: int) -> void: rows.append([id, how, ms])
	await process_frame
	_ok(film != null and film.id == "hero_fired" and paused and after[0] == 1, "the opening's film is not up over a stopped game")
	if film != null:
		film._age = 1.0
		film._t = 1.0
		film.skip()
	PixelScene.report = Callable()
	_ok(rows == [["hero_fired", "shown", 0], ["hero_fired", "skipped", 1000]], "the stats of a skipped film: %s" % [rows])
	_ok(after[0] == 2 and after[1] and not paused, "the opening's film ended: %d times on, paused %s" % [after[0], paused])


## The cow's two-reel introduction reports each reel's life and times the skip from the second.
func _paired_reels() -> void:
	var rows: Array[Array] = []
	PixelScene.report = func(id: String, how: String, ms: int) -> void: rows.append([id, how, ms])
	var film := PixelScene.new(["cow_roof", "cow_beach"])
	root.add_child(film)
	film.set_process(false)
	await process_frame
	var steps := 0
	while film.id == "cow_roof" and steps < 1000:
		film._process(0.1)
		steps += 1
	await process_frame
	film._process(0.08)
	film.skip()
	PixelScene.report = Callable()
	_ok(rows == [["cow_roof", "shown", 0], ["cow_roof", "done", steps * 100],
			["cow_beach", "shown", 0], ["cow_beach", "skipped", 80]], "each reel reports its own time and outcome: %s" % [rows])


class Quest extends Activity:
	var begun := 0

	func _intro_film() -> String:
		return "tajny_intro" if begun == 0 else ""

	func _begin() -> void:
		begun += 1


## What the game under a scene hears of the fingers.
class Pedals extends Node:
	var downs := 0
	var ups := 0

	func _unhandled_input(event: InputEvent) -> void:
		if event.is_pressed():
			downs += 1
		else:
			ups += 1
