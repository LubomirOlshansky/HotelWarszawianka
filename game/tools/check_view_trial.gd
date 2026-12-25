extends SceneTree
## The view test (view_trial.gd, F 2026-12-25), without the city:
##   - when: never before a delivery, not in a DEV view, not on a phone that is too slow or capped under 40
##     fps, once a session, twice in all, never after a pick;
##   - the minute: the view behind the car is only lent (nothing saved), standing still does not count, HELI
##     waits, the ✕ gives the view back;
##   - the pick: two buttons, each side first in some runs, the pick saved, the car held under the card, a chase
##     finished first;
##   - after it: the camera button, back to the player's own view from above (Rising stays Rising); a phone too
##     slow behind the car goes back to the view from above and loses the button;
##   - the words: every line there, in both languages, short enough.
## Prints `check_view_trial: OK` (exit 0) or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_view_trial.gd

const Fakes := preload("res://tools/fakes.gd")
const Trial := preload("res://scripts/view_trial.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
const FollowCamera := preload("res://scripts/follow_camera.gd")
const Pacer := preload("res://scripts/pacer.gd")
const WORDS := ["title", "ask", "status", "hint", "which", "which_more", "above", "behind", "slow", "quit", "grounded"]


class FakeWallet extends Node:
	var keep := {}
	var intro := {}
	var jobs := {}
	var done := 1

	func jobs_done() -> int:
		return done

	func keep_set(key: String, value: Variant) -> void:
		keep[key] = value


class FakeSettings:
	var camera_view := FollowCamera.VIEW_NORMAL


class FakeCar extends Node3D:
	var target_dir := Vector3.ONE
	var steer := 1.0
	var throttle := 1.0
	var nitro_on := true
	var braking := false
	var parked := false


var problems: Array[String] = []
var hud: Node
var wallet: FakeWallet
var settings: FakeSettings
var view := FollowCamera.VIEW_NORMAL  ## the one on the screen
var kmh := 50.0
var flying := false
var free := true
var chase := false
var steps: Array = []


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	Engine.max_fps = 60
	_words()
	_when()
	_minute()
	_picks()
	_button()
	_new_game()
	_slow()
	for p in problems:
		print("check_view_trial: ", p)
	if problems.is_empty():
		print("check_view_trial: OK (when, the minute, the pick, the button, slow phones, %d lines)" % WORDS.size())
	quit(mini(problems.size(), 1))


func _expect(what: String, ok: bool) -> void:
	if not ok:
		problems.append(what)


## A session's activity, on `saved` (a wallet's keep) with `jobs` delivered.
func _new(saved := {}, jobs := 1, cam := FollowCamera.VIEW_NORMAL) -> Node:
	for n in root.get_children():
		n.free()
	hud = Fakes.Hud.new()
	root.add_child(hud)
	wallet = FakeWallet.new()
	wallet.keep = saved
	wallet.done = jobs
	root.add_child(wallet)
	settings = FakeSettings.new()
	settings.camera_view = cam
	view = cam
	kmh = 50.0
	flying = false
	free = true
	chase = false
	steps = []
	var talk := Dialogue.new()
	root.add_child(talk)
	var world := Node3D.new()
	root.add_child(world)
	var t := Trial.new()
	t.hud = hud
	t.wallet = wallet
	t.dialogue = talk
	t._settings = settings
	t._lend = func(v: int) -> void: view = v if v >= 0 else settings.camera_view
	t._keep_view = func(v: int) -> void:
		settings.camera_view = v
		view = v
	t._chasing = func() -> bool: return chase
	t._was_new = jobs == 0
	t.tag = "view_test"
	t.card_life = Pacer.num("view_test", "offer_life")
	t.vehicle = func() -> Array: return [Vector3.ZERO, kmh, flying, kmh / 3.6]
	t.free_now = func() -> bool: return free
	t.view_test.connect(func(f: Dictionary) -> void: steps.append(f))
	root.add_child(t)
	t.setup(world)
	t.set_process(false)
	hud.view_pressed.connect(t.switch_view)
	return t


func _play(t: Node, seconds: float, fps := 60.0) -> void:
	for i in roundi(seconds * fps):
		t._process(1.0 / fps)


func _steps() -> Array:
	return steps.map(func(f: Dictionary) -> String: return f["step"])


func _words() -> void:
	var talk := Dialogue.new()
	root.add_child(talk)
	for w: String in WORDS:
		var l := talk.line("view_test", w, true)
		_expect("words: %s is missing" % w, l.size() >= 2 and str(l[0]) != "" and str(l[1]) != "" and str(talk.notes(l).get("only", "")) == w)
		_expect("words: %s is over 75 letters" % w, l.size() < 2 or maxi(str(l[0]).length(), str(l[1]).length()) <= 75)
	talk.free()


func _when() -> void:
	var t := _new({}, 0)
	_play(t, 40.0)
	_expect("when: asked before a delivery", hud.shown == 0)
	wallet.done = 1
	free = false  # the receipt is up
	_play(t, 5.0)
	_expect("when: asked over the receipt", hud.shown == 0)
	free = true
	_play(t, 4.0)
	_expect("when: a new player isn't asked within 4 s of the first receipt", hud.shown == 1 and t.phase == t.Phase.OFFER)
	hud.press(1)
	_expect("when: a no starts the test or saves nothing", t.idle() and _steps() == ["offered", "refused"])
	_play(t, 60.0)
	_expect("when: asked twice in a session", hud.shown == 1)
	t = _new(wallet.keep)
	_play(t, 10.0)
	_expect("when: a returning player is asked at once", hud.shown == 0)
	_play(t, 20.0)
	_expect("when: a second session doesn't ask again", hud.shown == 1)
	_play(t, 20.0)
	_expect("when: an unanswered card stays up", t.idle() and hud.card == "")
	t = _new(wallet.keep)
	_play(t, 60.0)
	_expect("when: asked a third time", hud.shown == 0)
	t = _new({}, 1, FollowCamera.VIEW_HIGH)
	_play(t, 60.0)
	_expect("when: asked with the view behind the car on already", hud.shown == 0)
	t = _new()
	_play(t, 60.0, 45.0)
	_expect("when: asked on a phone with 45 fps from above", hud.shown == 0)
	Engine.max_fps = 30
	t = _new()
	_play(t, 60.0, 30.0)
	_expect("when: asked under a 30 fps cap", hud.shown == 0)
	Engine.max_fps = 60


## Offered and taken.
func _started(saved := {}, cam := FollowCamera.VIEW_NORMAL) -> Node:
	var t := _new(saved, 1, cam)
	_play(t, 22.0)
	hud.press(0)
	_expect("start: TAKE doesn't start the test", t.phase == t.Phase.RUN and view == FollowCamera.VIEW_HIGH)
	return t


func _minute() -> void:
	var t := _started()
	_expect("minute: the lent view is saved", settings.camera_view == FollowCamera.VIEW_NORMAL)
	_expect("minute: HELI doesn't wait", not t.grounded().is_empty())
	kmh = 0.0
	_play(t, 60.0)
	_expect("minute: standing still counts as driving", hud.card == "")
	_expect("minute: the camera button or the zoom is up during it", hud.view_state == -2)
	t.abort()
	_expect("minute: the ✕ doesn't give the view back", t.idle() and view == FollowCamera.VIEW_NORMAL and t.picked() == "")
	_play(t, 60.0)
	_expect("minute: asked again after the ✕", hud.shown == 1)
	t = _started()
	kmh = 0.0
	_play(t, 101.0)
	_expect("minute: a parked car never gets to the question", hud.card != "")


func _picks() -> void:
	var firsts := {}
	for i in 40:
		var t := _started({}, FollowCamera.VIEW_RISING if i % 2 == 1 else FollowCamera.VIEW_NORMAL)
		var own: int = settings.camera_view
		chase = i == 0
		_play(t, 52.0)
		if chase:
			_expect("pick: the question interrupts a chase", hud.card == "")
			chase = false
		_expect("pick: the card stops a fast car", hud.card == "")
		kmh = 10.0
		_play(t, 0.2)
		_expect("pick: no question at a slow moment", hud.buttons == 2 and hud.stacked)
		var car := FakeCar.new()
		t.hold_car(car)
		_expect("pick: the car isn't held under the card", car.parked and car.braking and car.throttle == 0.0)
		car.free()
		var first: String = t._first
		firsts[first] = true
		var press := i % 4 / 2
		var pick := first if press == 0 else ("behind" if first == "above" else "above")
		hud.press(press)
		_expect("pick: %s is not kept" % pick, t.idle() and t.picked() == pick)
		_expect("pick: the view after %s" % pick, view == settings.camera_view and view == (FollowCamera.VIEW_HIGH if pick == "behind" else own))
		var last: Dictionary = steps.back()
		_expect("pick: not told: %s" % last, last["step"] == "picked" and last["pick"] == pick and last["first"] == first and int(last["seconds"]) >= 49)
		var again := _new(wallet.keep, 1, settings.camera_view)
		_play(again, 60.0)
		_expect("pick: asked again after a pick", hud.shown == 0)
	_expect("pick: one view always stands first", firsts.size() == 2)


func _button() -> void:
	var t := _new({"view_test": {"pick": "above", "above": FollowCamera.VIEW_NORMAL}}, 1, FollowCamera.VIEW_RISING)
	_play(t, 1.0)
	_expect("button: not up after a pick", hud.view_state == 0)
	hud.view_pressed.emit()
	_expect("button: doesn't change the view", settings.camera_view == FollowCamera.VIEW_HIGH)
	t = _new(wallet.keep, 1, settings.camera_view)  # the next launch
	_play(t, 1.0)
	_expect("button: doesn't know the view is behind the car", hud.view_state == 1)
	hud.view_pressed.emit()
	_expect("button: the player's own view from above is lost over a launch", settings.camera_view == FollowCamera.VIEW_RISING)
	flying = true
	_play(t, 0.1)
	_expect("button: up in the air", hud.view_state == -1)
	t = _new()
	_play(t, 1.0)
	_expect("button: up before a pick", hud.view_state == -1)
	hud.view_pressed.emit()
	_expect("button: works while hidden", settings.camera_view == FollowCamera.VIEW_NORMAL)


## NEW GAME wipes the pick but not the settings: the next first delivery is driven from above.
func _new_game() -> void:
	var rising := {"view_test": {"pick": "behind", "above": FollowCamera.VIEW_RISING}}
	_expect("new game: starts behind the car", Trial.first_view(FollowCamera.VIEW_HIGH, rising) == FollowCamera.VIEW_RISING)
	_expect("new game: starts behind the car with nothing kept", Trial.first_view(FollowCamera.VIEW_HIGH, {}) == FollowCamera.VIEW_NORMAL)
	_expect("new game: changes another view", Trial.first_view(FollowCamera.VIEW_RISING, {}) == FollowCamera.VIEW_RISING)
	var main := FileAccess.get_file_as_string("res://scripts/main.gd")
	var at := main.find("first_view(settings.camera_view, wallet.keep)")
	_expect("new game: main.gd doesn't ask first_view before the wallet is wiped", at > 0 and at < main.find("wallet.start_over()")
			and main.contains("settings.camera_view = first_view\n\t\tsettings.save()"))


func _slow() -> void:
	var t := _started()
	_play(t, 20.0, 35.0)
	_expect("slow: a 35 fps phone keeps the view", t.idle() and view == FollowCamera.VIEW_NORMAL and "slow" in _steps())
	t = _started()
	_play(t, 5.0)
	_play(t, 2.0, 20.0)
	_play(t, 15.0)
	_expect("slow: a 2 s stall ends the test", t.phase == t.Phase.RUN)
	var kept := {"view_test": {"pick": "behind", "above": FollowCamera.VIEW_RISING}}
	t = _new(kept, 1, FollowCamera.VIEW_HIGH)
	_play(t, 20.0, 35.0)
	_expect("slow: a kept view stays on a slow phone", settings.camera_view == FollowCamera.VIEW_RISING and hud.view_state == -1)
	t = _new(wallet.keep, 1, settings.camera_view)
	_play(t, 1.0)
	_expect("slow: one bad session takes the button for good", hud.view_state == 0)
	hud.race_view = true  # a race's own camera: not this one's business
	settings.camera_view = FollowCamera.VIEW_HIGH
	_play(t, 20.0, 35.0)
	_expect("slow: a race's camera is taken away", settings.camera_view == FollowCamera.VIEW_HIGH)
	hud.race_view = false
	Engine.max_fps = 30  # Battery saver
	_play(t, 1.0, 30.0)
	_expect("slow: the view stays under a 30 fps cap, or the cap counts against the phone",
			settings.camera_view == FollowCamera.VIEW_RISING and int(wallet.keep["view_test"].get("slow", 0)) == 1)
	Engine.max_fps = 60
