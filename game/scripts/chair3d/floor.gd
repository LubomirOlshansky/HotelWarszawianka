extends CanvasLayer
## Circle Back's floor 38 (docs/design/chair3d-spec.md): the 3D race the Spire's lift opens beside the
## pixel race on 45. One full-screen view with the same contract as chair_match.gd, so chair_race.gd stays
## the one host: `start(seed, again)`, `leave()`, `inside`, `slip` (the host's payslip, set on `finished`),
## and the signals `started(again)` at GO (the day's slot is taken there, never at the countdown),
## `finished(result)` once when the player crosses the line, and `closed` when the view hands back.
## The race runs only through clock.gd (fixed 1/120 s ticks); this view reads input, stamps it into the
## clock, draws the stage (stage.gd, its own World3D in a SubViewport) and the HUD. chair_race.gd loads this
## script with `load()` only when the `chairs_3d` setting is on, so the gate off loads no 3D asset.

signal started(again: bool)
signal finished(result: Dictionary)
signal closed

const Race := preload("res://scripts/chair3d/race.gd")
const Clock := preload("res://scripts/chair3d/clock.gd")
const Stage := preload("res://scripts/chair3d/stage.gd")
const Pilots := preload("res://scripts/chair3d/pilots.gd")
const Hud := preload("res://scripts/chair3d/hud.gd")
const Lang := preload("res://scripts/lang.gd")
const Sfx := preload("res://scripts/sfx.gd")
const Access := preload("res://scripts/access.gd")
const Sound := preload("res://scripts/chair3d/sound.gd")

enum Phase {OFF, COUNT, RACE, COAST, CARD, PAUSED}

## The countdown before GO (main.js `count`: three).
const COUNT_S := 3.0
## After the line the race runs on this long before the card (main.js `finish`: 1.12 s).
const COAST_S := 1.12
## A test pilot's card stays this long before LIFT DOWN.
const AUTO_CARD_S := 2.0
## Denis Litvinov, the player's own colleague on the menu (people[8]).
const DENIS := 8

var inside := false
## A visit through the staff door (the host's payslip on the card) rather than a DEV race.
var visit := false
## The host's payslip for the card: {"rows": [[pl, en, zł]], "total": int, "record": String}; {} none.
var slip: Dictionary = {}
## The player's colleague, chair (0..5) and kit (0..3).
var rider_id := DENIS
var chair := 0
var kit := 0
## A test pilot for slot 0 (pilots.gd mode: "fast", "drift", "ordinary"); "" the player's hands.
var auto := ""
## A scripted card stays up (shots) instead of waiting for a button.
var hold_card := false

var race: RefCounted
var clock: RefCounted
var stage: Node3D
var hud: Control
var sound_fx: Node
var phase := Phase.OFF
var count := 0.0
var seed := 0
var result: Dictionary = {}

var _root: Control
var _view: SubViewportContainer
var _vp: SubViewport
var _pilot: RefCounted
var _coast := 0.0
var _was: Phase = Phase.OFF
var _again := false
## Keyboard and gamepad state as last stamped into the clock.
var _sent := {}
var _keys := {}
var _pad := {}
## Which hands the player uses now ("touch", "keyboard", "pad"): touch rides with the gas on.
var device := "keyboard"
## Losing focus pauses the race (a phone call, the app switcher); off for tools that render unfocused.
var pause_on_focus := true


func _ready() -> void:
	layer = 40


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_view = SubViewportContainer.new()
	_view.stretch = true
	_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_view)
	_vp = SubViewport.new()
	_vp.own_world_3d = true
	_vp.msaa_3d = Viewport.MSAA_2X
	_vp.handle_input_locally = false
	_view.add_child(_vp)
	sound_fx = Sound.new()
	add_child(sound_fx)
	sound_fx.caption = func(text: String, who: String, t: float) -> void: hud.caption(text, who, t)
	hud = Hud.new()
	hud.view = self
	hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(hud)


## A race begins: a fresh grid, the countdown, then GO. `again` is a rematch from the card.
func start(seed_value := 0, again := false) -> void:
	if _root == null:
		_build()
	seed = seed_value if seed_value != 0 else randi() % 1000000 + 1
	_again = again
	race = Race.new({"id": rider_id, "chair": chair, "kit": kit, "seed": seed})
	clock = Clock.new(race)
	if auto != "":
		_pilot = Pilots.new(auto)
		clock.pilot = _pilot.command
	clock.before_tick = func() -> void: stage.remember(race)
	if stage != null:
		stage.queue_free()
	stage = Stage.new()
	_vp.add_child(stage)
	stage.build(race)
	result = {}
	slip = {}
	if DisplayServer.is_touchscreen_available():
		device = "touch"
	count = COUNT_S
	_coast = 0.0
	_release()
	hud.reset()
	sound_fx.reset()
	if not inside:
		Sfx.duck("chairs3d")
		Sfx.scene_hold("chairs3d", true)
	inside = true
	visible = true
	phase = Phase.COUNT
	set_process(true)
	_cue("count", {"n": 3})


## The ✕ or LIFT DOWN: the race ends at once, unfinished if it was running, and the view hands back.
func leave() -> void:
	if not inside:
		return
	_close()


func _close() -> void:
	Sfx.release("chairs3d")
	Sfx.scene_hold("chairs3d", false)
	if sound_fx != null:
		sound_fx.stop()
	inside = false
	phase = Phase.OFF
	set_process(false)
	_release()
	if stage != null:
		stage.queue_free()
		stage = null
	race = null
	clock = null
	visible = false
	closed.emit()


func pause() -> void:
	if phase == Phase.COUNT or phase == Phase.RACE:
		_was = phase
		phase = Phase.PAUSED
		clock.pause()
		sound_fx.pause(true)
		_release()


func resume() -> void:
	if phase == Phase.PAUSED:
		phase = _was
		clock.resume()
		sound_fx.pause(false)


func again() -> void:
	if phase == Phase.CARD:
		start(seed + 1, true)


func _process(dt: float) -> void:
	if race == null:
		return
	match phase:
		Phase.COUNT:
			var before := ceili(count)
			count -= dt
			if count <= 0.0:
				count = 0.0
				phase = Phase.RACE
				_cue("go")
				started.emit(_again)
			elif ceili(count) < before:
				_cue("count", {"n": ceili(count)})
		Phase.RACE:
			_controls()
			_advance(dt)
			if race.done:
				_finished()
		Phase.COAST:
			_advance(dt)
			_coast += dt
			if _coast >= COAST_S:
				phase = Phase.CARD
				_release()
				_cue("verdict")
		Phase.CARD:
			# A test pilot's card closes by itself (the visit's goodbye follows), unless it is held for shots.
			_coast += dt
			if _pilot != null and not hold_card and _coast >= COAST_S + AUTO_CARD_S:
				leave()
				return
	var alpha: float = clock.alpha() if phase == Phase.RACE or phase == Phase.COAST else 1.0
	var mode := "count" if phase == Phase.COUNT else "race"
	stage.draw(race, alpha, dt if phase != Phase.PAUSED else 0.0, mode)
	if phase != Phase.PAUSED:
		sound_fx.update(race, dt)
	hud.queue_redraw()


func _advance(dt: float) -> void:
	clock.advance(dt)
	for e: Dictionary in race.events:
		hud.event(e)
		sound_fx.event(e, race)
		_event(e)
	race.events.clear()


## The player crossed the line: the result goes to the host once, before the card, and the race
## runs on a moment so the line is seen.
func _finished() -> void:
	var me: RefCounted = race.player()
	var best := INF
	for t: float in me.laps:
		best = minf(best, t)
	result = {"place": me.rank, "finished": me.finish > 0.0, "time": me.finish, "best_lap": best,
			"track": "floor38", "floor": 38, "n": race.riders.size(), "seed": seed, "again": _again,
			"bonus": int(me.stats.get("bonus", 0)), "passes": int(me.stats.get("passes", 0))}
	phase = Phase.COAST
	_coast = 0.0
	_release()
	finished.emit(result)


func _event(e: Dictionary) -> void:
	if int(e.get("slot", -1)) != 0:
		return
	match str(e["type"]):
		"bump", "hit", "flip":
			Access.buzz(25, 0.6)


## A sound cue of the view's own (the countdown, GO, the card's verdict) for the player's chair.
func _cue(type: String, extra := {}) -> void:
	var e := extra.duplicate()
	e["type"] = type
	e["slot"] = 0
	sound_fx.event(e, race)


# --- input -------------------------------------------------------------------------------------------

## Every held control off, stamped and local (screen changes, pause, focus loss).
func _release() -> void:
	_keys.clear()
	_pad.clear()
	_sent.clear()
	if hud != null:
		hud.release()
	if clock != null:
		clock.release_all()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		if pause_on_focus and (phase == Phase.RACE or phase == Phase.COUNT):
			pause()
		_release()


const KEYS := {
	KEY_UP: "gas", KEY_W: "gas", KEY_DOWN: "brake", KEY_S: "brake", KEY_LEFT: "left", KEY_A: "left",
	KEY_RIGHT: "right", KEY_D: "right", KEY_SPACE: "drift", KEY_B: "back", KEY_SHIFT: "nitro",
	KEY_E: "item", KEY_R: "recover",
}


func _unhandled_input(ev: InputEvent) -> void:
	if not inside:
		return
	if ev is InputEventKey:
		var k := ev as InputEventKey
		if k.echo:
			return
		var code := k.physical_keycode if k.physical_keycode != 0 else k.keycode
		if k.pressed and (code == KEY_ESCAPE or code == KEY_P):
			get_viewport().set_input_as_handled()
			if phase == Phase.PAUSED:
				resume()
			elif phase == Phase.CARD:
				leave()
			else:
				pause()
			return
		if phase == Phase.CARD and k.pressed and (code == KEY_ENTER or code == KEY_SPACE):
			get_viewport().set_input_as_handled()
			again()
			return
		if KEYS.has(code):
			get_viewport().set_input_as_handled()
			device = "keyboard"
			var act: String = KEYS[code]
			_keys[act] = k.pressed
			if k.pressed and phase == Phase.RACE and act in ["item", "recover", "nitro"]:
				clock.push(act, true)
	elif ev is InputEventJoypadButton or ev is InputEventJoypadMotion:
		device = "pad"


## The held state from every hand this frame, stamped into the clock where it changed.
func _controls() -> void:
	_poll_pad()
	var touch := device == "touch"
	var h: Dictionary = hud.held() if hud != null else {}
	var steer := 0.0
	if touch:
		steer = float(h.get("steer", 0.0))
	elif device == "pad":
		steer = float(_pad.get("steer", 0.0))
	else:
		steer = float(int(bool(_keys.get("right", false)))) - float(int(bool(_keys.get("left", false))))
	var want := {
		"steer": steer,
		"gas": touch or bool(_keys.get("gas", false)) or bool(_pad.get("gas", false)),
		"brake": bool(_keys.get("brake", false)) or bool(_pad.get("brake", false)),
		"drift": bool(_keys.get("drift", false)) or bool(_pad.get("drift", false)) or bool(h.get("drift", false)),
		"back": bool(_keys.get("back", false)) or bool(_pad.get("back", false)) or bool(h.get("back", false)),
		"sustain": bool(_keys.get("nitro", false)) or bool(_pad.get("nitro", false)) or bool(h.get("nitro", false)),
		"coast": touch and bool(h.get("brake", false)),
	}
	for k: String in want:
		if not _sent.has(k) or _sent[k] != want[k]:
			_sent[k] = want[k]
			clock.push(k, want[k])


func _poll_pad() -> void:
	var pads := Input.get_connected_joypads()
	if pads.is_empty():
		_pad.clear()
		return
	var p: int = pads[0]
	var ax := Input.get_joy_axis(p, JOY_AXIS_LEFT_X)
	var dpad := float(int(Input.is_joy_button_pressed(p, JOY_BUTTON_DPAD_RIGHT))) - float(int(Input.is_joy_button_pressed(p, JOY_BUTTON_DPAD_LEFT)))
	var was := _pad.duplicate()
	var now := {
		"steer": ax if absf(ax) > .13 else dpad,
		"gas": Input.get_joy_axis(p, JOY_AXIS_TRIGGER_RIGHT) > .23 or Input.is_joy_button_pressed(p, JOY_BUTTON_A),
		"brake": Input.get_joy_axis(p, JOY_AXIS_TRIGGER_LEFT) > .23 or Input.is_joy_button_pressed(p, JOY_BUTTON_B),
		"drift": Input.is_joy_button_pressed(p, JOY_BUTTON_RIGHT_SHOULDER),
		"back": Input.is_joy_button_pressed(p, JOY_BUTTON_X),
		"nitro": Input.is_joy_button_pressed(p, JOY_BUTTON_Y),
		"item": Input.is_joy_button_pressed(p, JOY_BUTTON_LEFT_SHOULDER),
		"recover": Input.is_joy_button_pressed(p, JOY_BUTTON_BACK),
		"pause": Input.is_joy_button_pressed(p, JOY_BUTTON_START),
	}
	var any := false
	for k: String in now:
		if k == "steer":
			any = any or absf(float(now[k])) > 0.0
		else:
			any = any or bool(now[k])
	if any:
		device = "pad"
	_pad = now
	if bool(now["pause"]) and not bool(was.get("pause", false)):
		pause()
	for k in ["item", "recover", "nitro"]:
		if bool(now[k]) and not bool(was.get(k, false)):
			clock.push(k, true)


## The touch HUD's edge buttons (item, recover, nitro) arrive here as presses.
func press(what: String) -> void:
	device = "touch"
	if phase == Phase.RACE and what in ["item", "recover", "nitro"]:
		clock.push(what, true)
	elif what == "pause":
		if phase == Phase.PAUSED:
			resume()
		else:
			pause()
	elif what == "resume":
		resume()
	elif what == "leave":
		leave()
	elif what == "again":
		again()


func pl(p: String, e: String) -> String:
	return Lang.pick(p, e)
