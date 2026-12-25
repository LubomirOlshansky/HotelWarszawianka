extends "res://scripts/activity.gd"
## The view test (F 2026-12-25: "After the first delivery, testers try both views and pick which to keep"):
## once the player has paid for a first delivery, a small card asks for about a minute of driving with the
## camera behind the car (follow_camera.gd VIEW_HIGH, eye_view.gd), then two equal buttons ask which view
## stays. After the pick a camera button by the minimap (hud.gd `set_view_button`) changes it any time.
## Plan: docs/plans/2026-12-25-view-test.md.
##
## When: a moment after the first receipt closes (Kebabulo's call waits for the run and rings after it), or
## after some free driving for a player who has delivered before. Never twice in a session, at most `offers`
## times in all, and never again after a pick. During the minute nothing is saved: the ✕, a closed app or a
## slow phone leaves the player with the view they had.
##
## Phones: the view behind the car draws more, so it is only for a phone that holds 40 fps in it. Before the
## offer the view from above must run with room to spare (READY_FPS); in the test, and after a pick for it, a
## stretch under HOLD_FPS puts the view from above back, says why, and hides the button.
##
## Kept in wallet `keep.view_test`: "offers" (cards shown), "pick" ("above", "behind"), "above" (the player's
## own view from above, for the button) and "slow" (sessions in which the phone could not hold it).

const FollowCamera := preload("res://scripts/follow_camera.gd")
const Lang := preload("res://scripts/lang.gd")

const KEY := "view_test"
const BEHIND := FollowCamera.VIEW_HIGH
const ABOVE := [FollowCamera.VIEW_NORMAL, FollowCamera.VIEW_RISING]

## The frame rates (fps), each asked of whole seconds: the view behind the car costs about 4.3 ms a frame
## more (A56, High, 2026-12-24), so 48 from above leaves 40 behind the car.
const HOLD_FPS := 40.0
const READY_FPS := 48.0
## READY_OF of the last READY_S seconds from above; SLOW_OF of the last SLOW_S seconds behind the car.
const READY_S := 10
const READY_OF := 8
const SLOW_S := 8
const SLOW_OF := 5
## Seconds after the camera changed that do not count: the first frames of a view build what it shows.
const SETTLE := 3.0
## A phone that was too slow in this many sessions is not asked again.
const SLOW_MAX := 2
## km/h: the car is driven above the first, slow enough to be stopped for a card under the second.
const DRIVEN := 5.0
const CALM := 25.0
const LOOK_EVERY := 0.25

## A step of the test for play_stats.gd (`view_test`): "offered", "refused", "started", "quit", "slow",
## "picked" and "switched" (the button), with what is known then.
signal view_test(facts: Dictionary)

enum Stage { DRIVE, PICK }

var stage := Stage.DRIVE
var _lend: Callable
var _keep_view: Callable
var _settings: Variant
var _flag := ""
var _police: Node
var _chasing: Callable = func() -> bool: return false

var _asked := false
var _slow_now := false  ## the phone was too slow in this session
var _was_new := false  ## no delivery yet when the session began: the offer follows the first receipt
var _free := 0.0
var _look := 0.0
var _driven := 0.0
var _first := "above"  ## the pick card's first button
var _fps := PackedFloat32Array()  ## the last whole seconds in the view on now
var _frames := 0
var _second := 0.0
var _settling := SETTLE
var _fps_behind := false
var _button := -1
var _lent := false


func _init() -> void:
	commit_on_start = false


func install(ctx: GameCtx) -> bool:
	_flag = str(ctx.flags.view_trial_flag) if "view_trial_flag" in ctx.flags else ""
	# A test run's own driver never meets it unless asked: its recorded drives stay what they were.
	if _flag == "0" or (ctx.flags.autopilot and _flag == "") or ctx.wallet == null or not ctx.lend_view.is_valid():
		return false
	super(ctx)
	name = "ViewTrial"
	tag = "view_test"
	colour = Color("#35c8ff")
	rescue_calls = RescueCalls.HOLD
	card_life = Pacer.num("view_test", "offer_life")
	vehicle = ctx.vehicle
	dialogue = ctx.dialogue
	car = ctx.car
	autopilot = ctx.flags.autopilot
	_settings = ctx.settings
	_lend = ctx.lend_view
	_keep_view = ctx.keep_view
	_police = ctx.police
	if _police != null and _police.has_method("chasing"):
		_chasing = _police.chasing
	_was_new = not _delivered()
	return true


func joined(_ctx: GameCtx) -> void:
	if hud.has_signal("view_pressed"):
		hud.view_pressed.connect(switch_view)


# --- what is kept --------------------------------------------------------------------------------

func _kept(key: String, unset: Variant) -> Variant:
	var all: Variant = wallet.keep.get(KEY, {})
	return (all as Dictionary).get(key, unset) if all is Dictionary else unset


func _put(facts: Dictionary) -> void:
	var all: Variant = wallet.keep.get(KEY, {})
	var next: Dictionary = (all as Dictionary).duplicate() if all is Dictionary else {}
	next.merge(facts, true)
	wallet.keep_set(KEY, next)


func picked() -> String:
	return str(_kept("pick", ""))


## The player's own view from above: what the button and a pick for it go back to.
func above() -> int:
	var now := int(_settings.camera_view)
	if now in ABOVE:
		return now
	var kept := int(_kept("above", FollowCamera.VIEW_NORMAL))
	return kept if kept in ABOVE else FollowCamera.VIEW_NORMAL


## The view a new game starts in: from above, whatever the old one's pick was. The pick goes with the old
## game's wallet, and the view behind the car without one has no button and no watch on the frame rate.
static func first_view(now: int, keep: Dictionary) -> int:
	if now != BEHIND:
		return now
	var all: Variant = keep.get(KEY, {})
	var kept := int((all as Dictionary).get("above", FollowCamera.VIEW_NORMAL)) if all is Dictionary else FollowCamera.VIEW_NORMAL
	return kept if kept in ABOVE else FollowCamera.VIEW_NORMAL


func _delivered() -> bool:
	return wallet.jobs_done() > 0


# --- the phone -----------------------------------------------------------------------------------

## The frames a second the game may draw now (a 30 fps setting or the Low level caps it).
static func frame_cap() -> int:
	return Engine.max_fps if Engine.max_fps > 0 else 60


## Of `seconds` (each its own fps), the last `last`: at least `need` at `least` or more.
static func ready_in(seconds: PackedFloat32Array) -> bool:
	return seconds.size() >= READY_S and _count(seconds, READY_S, READY_FPS, true) >= READY_OF


static func slow_in(seconds: PackedFloat32Array) -> bool:
	return seconds.size() >= SLOW_S and _count(seconds, SLOW_S, HOLD_FPS, false) >= SLOW_OF


static func _count(seconds: PackedFloat32Array, last: int, line: float, over: bool) -> int:
	var n := 0
	for i in range(seconds.size() - last, seconds.size()):
		n += int((seconds[i] >= line) == over)
	return n


## The phone may have the view behind the car at all (the test flag asks no phone).
func able() -> bool:
	return _flag != "" or (not _slow_now and int(_kept("slow", 0)) < SLOW_MAX and float(frame_cap()) >= HOLD_FPS)


## The lens behind the car is on because of this test: its minute, or the player's pick.
func _behind_now() -> bool:
	return phase == Phase.RUN or (picked() != "" and int(_settings.camera_view) == BEHIND)


func _tick(dt: float) -> void:
	var there: Array = vehicle.call() if vehicle.is_valid() else [Vector3.ZERO, 0.0, false]
	var ground := not bool(there[2])
	_measure(dt, ground and float(there[1]) > DRIVEN)
	_show_button(ground)
	if not ground or not _behind_now() or bool(hud.race_view):
		return
	if _flag == "" and (slow_in(_fps) or float(frame_cap()) < HOLD_FPS):
		_too_slow()


## A whole second's frame rate joins the list while the player drives; a change of view empties it.
func _measure(dt: float, driving: bool) -> void:
	var behind := _behind_now() and not bool(hud.race_view)
	if behind != _fps_behind:
		_fps_behind = behind
		_fps.clear()
		_settling = SETTLE
	if not driving or bool(hud.race_view):
		_frames = 0
		_second = 0.0
		return
	if _settling > 0.0:
		_settling -= dt
		return
	_frames += 1
	_second += dt
	if _second >= 1.0:
		_fps.append(_frames / _second)
		if _fps.size() > READY_S:
			_fps.remove_at(0)
		_frames = 0
		_second = 0.0


## The view from above again: this phone draws the other one too slowly. A frame cap the player or the
## quality level set says nothing about the phone, so it is not held against it.
func _too_slow() -> void:
	if float(frame_cap()) >= HOLD_FPS:
		_slow_now = true
		_put({"slow": int(_kept("slow", 0)) + 1})
	view_test.emit({"step": "slow", "seconds": int(_driven), "pick": picked()})
	if phase == Phase.RUN:
		finish("failed")
	else:
		_keep_view.call(above())
	_say("slow")


# --- the button ----------------------------------------------------------------------------------

## The camera button: once the player has picked, on the ground, on a phone that holds the view.
func _show_button(ground: bool) -> void:
	if picked() != "" and int(_settings.camera_view) in ABOVE and above() != int(_kept("above", -1)):
		_put({"above": above()})  # Settings changed it
	var state := -2 if phase == Phase.RUN else -1  # the minute: no button, and no zoom behind the car
	if picked() != "" and ground and phase != Phase.RUN and able():
		state = int(int(_settings.camera_view) == BEHIND)
	if state != _button:
		_button = state
		hud.set_view_button(state)


func switch_view() -> void:
	if _button < 0:
		return
	var behind := int(_settings.camera_view) != BEHIND
	_keep_view.call(BEHIND if behind else above())
	view_test.emit({"step": "switched", "pick": "behind" if behind else "above"})


# --- when ----------------------------------------------------------------------------------------

func due() -> bool:
	if _asked or picked() != "" or not _delivered() or int(_kept("offers", 0)) >= int(Pacer.num("view_test", "offers")):
		return false
	return able() and int(_settings.camera_view) in ABOVE


func _idle_tick(dt: float) -> void:
	_look += dt
	if _look < LOOK_EVERY:
		return
	var step := _look
	_look = 0.0
	if not due() or not free_now.call():
		_free = 0.0
		return
	_free += step
	var wait := Pacer.num("view_test", "after_first") if _was_new else Pacer.num("view_test", "free")
	if _flag != "now" and (_free < wait or (_flag == "" and not ready_in(_fps))):
		return
	_asked = true
	_offer()


# --- the words -----------------------------------------------------------------------------------

## dialogue.json "view_test", by its `only`.
func _w(t: String) -> Array:
	var l: Array = dialogue.line(KEY, t, true) if dialogue != null else []
	return [str(l[0]), str(l[1])] if l.size() >= 2 else ["", ""]


func _button_words(t: String) -> String:
	return "%s|%s" % _w(t)


func _say(t: String) -> void:
	var l := _w(t)
	hud.toast(str(l[0]), str(l[1]))


func _offer_card() -> Dictionary:
	return {"title": _w("title"), "body": _w("ask")}


func _offer() -> void:
	super()
	if phase == Phase.OFFER:
		_put({"offers": int(_kept("offers", 0)) + 1})
		view_test.emit({"step": "offered"})


func _refused(_timed_out: bool) -> void:
	view_test.emit({"step": "refused"})


# --- the minute ----------------------------------------------------------------------------------

func _begin() -> void:
	stage = Stage.DRIVE
	_driven = 0.0
	_first = "above" if randf() < 0.5 else "behind"
	_put({"above": above()})
	_lent = true
	_lend.call(BEHIND)
	view_test.emit({"step": "started"})
	_log("behind the car")


func _run_tick(dt: float) -> void:
	var there: Array = vehicle.call()
	var kmh := float(there[1])
	if kmh > DRIVEN:
		_driven += dt
	var whole := Pacer.num("view_test", "drive")
	var left := maxf(whole - _driven, 0.0)
	var name_now := _w("status")
	status(Lang.pick(name_now[0], name_now[1]), "", "%d s" % ceili(left), _w("hint"), clampf(_driven / whole, 0.0, 1.0))
	var longest := _run_t >= Pacer.num("view_test", "longest")
	if (left > 0.0 and not longest) or bool(_chasing.call()) or bool(there[2]):
		return
	# The card stops the car, so it waits for a slow moment, though not for ever.
	if kmh > CALM and _run_t < Pacer.num("view_test", "longest") + Pacer.num("view_test", "calm_wait") \
			and _driven < whole + Pacer.num("view_test", "calm_wait"):
		return
	_ask_pick()


## Two buttons of the same weight (a stacked card has no gold one), in a random order that is recorded.
func _ask_pick() -> void:
	stage = Stage.PICK
	hide_status()
	show_card(_w("which"), _w("which_more"), PackedStringArray([_button_words(_first), _button_words("behind" if _first == "above" else "above")]), 0.0, true)


func _card_pressed(index: int) -> void:
	if stage != Stage.PICK:
		return
	var pick := _first if index == 0 else ("behind" if _first == "above" else "above")
	_put({"pick": pick})
	view_test.emit({"step": "picked", "pick": pick, "first": _first, "seconds": int(_driven)})
	_log("picked %s" % pick)
	finish()
	if pick == "behind":
		_keep_view.call(BEHIND)


## The car waits while the player chooses.
func hold_car(c: Node) -> void:
	if c == null or phase != Phase.RUN or stage != Stage.PICK:
		return
	c.target_dir = Vector3.ZERO
	c.steer = 0.0
	c.throttle = 0.0
	c.nitro_on = false
	c.braking = true
	c.parked = true  # a held brake at a standstill reverses (car.gd)


func grounded() -> Array:
	return _w("grounded") if phase == Phase.RUN else []


func drop(by_player: bool) -> void:
	view_test.emit({"step": "quit", "seconds": int(_driven)})
	super(by_player)


func _quit_words() -> Array:
	return _w("quit")


## Whatever ended the run, the borrowed view goes back.
func _ended() -> void:
	if _lent:
		_lent = false
		_lend.call(-1)
	stage = Stage.DRIVE
	_look = 0.0
