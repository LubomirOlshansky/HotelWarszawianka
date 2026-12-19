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
const LobbyRoom := preload("res://scripts/chair3d/lobby_room.gd")
const SharedArt := preload("res://scripts/chair3d/shared_art.gd")
const RiderRig := preload("res://scripts/chair3d/rider_rig.gd")
const Menu := preload("res://scripts/chair3d/menu.gd")

enum Phase {OFF, MENU, COUNT, RACE, COAST, CARD, PAUSED, PROMO}

## The countdown before GO (main.js `count`: three).
const COUNT_S := 3.0
## After the line the race runs on this long before the card (main.js `finish`: 1.12 s).
const COAST_S := 1.12
## A test pilot's card stays this long before LIFT DOWN.
const AUTO_CARD_S := 2.0
## The promotion (ui.js `promote`, F 2026-12-18): after the line the lobby comes back with the player's
## manager in the front chair, and the decision card says who got promoted. A test pilot's stays this long.
const AUTO_PROMO_S := 3.0
## A test pilot waits this long on the menu before it presses RACE (or leaves after its race).
const AUTO_MENU_S := 1.5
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
## Features turned off by the `--chairs=...:off:a+b` dev flag, to find what a phone's GPU driver chokes on
## (the A56 freeze, 2026-12-18): msaa, shadow, fog, cloth, anim (the lobby stands still), view (no 3D drawn).
var off := PackedStringArray()
## A scripted card stays up (shots) instead of waiting for a button.
var hold_card := false
## The HUD's reel frame (hud.gd `clean`), set before the floor is built.
var clean := false

var race: RefCounted
var clock: RefCounted
var stage: Node3D
var hud: Control
var sound_fx: Node
var phase := Phase.OFF
var count := 0.0
var seed := 0
var result: Dictionary = {}
## The fastest floor 38 lap on this phone (the host's records), shown on the menu's board.
var best_lap := INF
var lobby: Node3D
var menu: Control
## A race has run since the lift came up: the next one from the menu is a rematch.
var _raced := false
var _menu_t := 0.0
var _menu_frames := 0
## The art is loading on worker threads (open); the lobby and races wait for it.
var _loading := false
## A start asked for while the art loaded: [seed, again].
var _start_after := []
var _beat := 0
## Frame times (ms) and draw calls of the race's frames, for the result's `frames` (the bench line).
var _frame_ms := PackedFloat32Array()
var _draws := 0

var _root: Control
var _view: SubViewportContainer
var _vp: SubViewport
var _pilot: RefCounted
var _coast := 0.0
## Seconds since the promotion came up (hud.gd draws the stamp and the punch line on it).
var promo_t := 0.0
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
	hud.clean = clean
	hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(hud)
	menu = Menu.new()
	menu.view = self
	menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu.visible = false
	_root.add_child(menu)


## Starts loading the art while the lift panel offers floor 38 (chair_race.gd), so the lobby is usually
## ready when the lift arrives.
func warm() -> void:
	SharedArt.request_all()
	if phase == Phase.OFF and not SharedArt.ready():
		set_process(true)


## The lift opens on floor 38: the lobby with the menu, where RACE starts a race and LIFT DOWN leaves.
## The first visit loads the art on worker threads first (shared_art.gd `request_all`: on the main thread
## Godot 4.7.2 can deadlock); the menu shows the loading and RACE waits for it.
func open() -> void:
	if _root == null:
		_build()
	_drop_race()
	SharedArt.request_all()
	_loading = not SharedArt.ready()
	menu.loading = SharedArt.poll() if _loading else -1.0
	if not _loading:
		_show_lobby()
	menu.rider_id = rider_id
	menu.chair = chair
	menu.best_lap = best_lap
	menu.visible = true
	hud.visible = false
	if not inside:
		_raced = false
		Sfx.duck("chairs3d")
		Sfx.scene_hold("chairs3d", true)
	inside = true
	visible = true
	phase = Phase.MENU
	_menu_t = 0.0
	_menu_frames = 0
	_release()
	set_process(true)
	menu.queue_redraw()


## The `off` flag's features, applied to what the viewport holds now (the lobby, or the race's stage).
func _apply_off() -> void:
	if off.is_empty():
		return
	if "msaa" in off:
		_vp.msaa_3d = Viewport.MSAA_DISABLED
	if "view" in off:
		_view.visible = false
	for n: Node in _vp.find_children("*", "Light3D", true, false):
		if "shadow" in off:
			(n as Light3D).shadow_enabled = false
	for n: Node in _vp.find_children("*", "WorldEnvironment", true, false):
		if "fog" in off and (n as WorldEnvironment).environment != null:
			(n as WorldEnvironment).environment.fog_enabled = false
	RiderRig.cloth_off = "cloth" in off
	print("chairs3d: off %s" % ",".join(off))


## The lobby's room, built once the art is held.
func _show_lobby() -> void:
	if lobby == null:
		lobby = LobbyRoom.new()
		_vp.add_child(lobby)
	lobby.t = 0.0
	lobby.opening = 0.0
	lobby.seat(rider_id, chair)
	_apply_off()


func _drop_race() -> void:
	if stage != null:
		stage.queue_free()
		stage = null
	if sound_fx != null:
		sound_fx.stop()
	race = null
	clock = null


func _drop_lobby() -> void:
	if lobby != null:
		lobby.queue_free()
		lobby = null
	if menu != null:
		menu.visible = false


## A race begins: a fresh grid, the countdown, then GO. `again` is a rematch from the card.
func start(seed_value := 0, again := false) -> void:
	if _root == null:
		_build()
	if not SharedArt.ready():
		# The art is still loading (open): the race starts when it is in.
		if phase == Phase.OFF:
			open()
		_start_after = [seed_value, again]
		return
	seed = seed_value if seed_value != 0 else randi() % 1000000 + 1
	_again = again or _raced
	_raced = true
	_drop_lobby()
	hud.visible = true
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
	_apply_off()
	var t0 := Time.get_ticks_msec()
	stage.trace = auto != ""
	stage.skip = off
	stage.build(race)
	if auto != "":
		print("chairs3d: stage built in %d ms" % (Time.get_ticks_msec() - t0))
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
	_frame_ms.clear()
	_draws = 0
	set_process(true)
	_cue("count", {"n": 3})


## The ✕ or LIFT DOWN: the race ends at once, unfinished if it was running, and the view hands back.
func leave() -> void:
	if not inside:
		return
	_close()


func _close() -> void:
	_loading = false
	_start_after = []
	_drop_lobby()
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
	if phase == Phase.OFF:
		# Warming (`warm`): the art loads while the lift panel is up.
		SharedArt.poll()
		if SharedArt.ready():
			set_process(false)
		return
	if auto != "":
		_beat += 1
		if _beat % 120 == 0:
			print("chairs3d: frame %d, phase %d, %.1f ms" % [_beat, phase, dt * 1000.0])  # the test pilot's heartbeat
	if phase == Phase.MENU:
		_menu_step(dt)
		return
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
			_frame_ms.append(dt * 1000.0)
			_draws = maxi(_draws, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
			_controls()
			_advance(dt)
			if race.done:
				_finished()
		Phase.COAST:
			_advance(dt)
			_coast += dt
			if _coast >= COAST_S:
				_cue("verdict")
				_promote()
				return  # the stage has left the viewport: no draw this frame (look_at needs the tree)
		Phase.PROMO:
			promo_t += dt
			if lobby != null and not "anim" in off:
				lobby.step(dt, _vp.size.x / maxf(1.0, float(_vp.size.y)))
			if _pilot != null and not hold_card and promo_t >= AUTO_PROMO_S:
				end_promotion()
			hud.queue_redraw()
			return
		Phase.CARD:
			# A test pilot's card closes by itself (the visit's goodbye follows), unless it is held for shots.
			_coast += dt
			if _pilot != null and not hold_card and _coast >= COAST_S + AUTO_CARD_S:
				open()
				return
	var alpha: float = clock.alpha() if phase == Phase.RACE or phase == Phase.COAST else 1.0
	var mode := "count" if phase == Phase.COUNT else "race"
	stage.draw(race, alpha, dt if phase != Phase.PAUSED else 0.0, mode)
	if phase != Phase.PAUSED:
		sound_fx.update(race, dt)
	hud.queue_redraw()


## The player's manager (ui.js `promote`: Martin Hale, or Bea Costa when the player rides as Martin).
func manager_id() -> int:
	return 4 if rider_id == 3 else 3


## The promotion: the race's stage leaves the viewport (kept, the review card is drawn over it next) and
## the lobby stands with the manager in the front chair.
func _promote() -> void:
	phase = Phase.PROMO
	promo_t = 0.0
	_release()
	if stage != null and stage.get_parent() == _vp:
		_vp.remove_child(stage)
	_show_lobby()
	lobby.seat(manager_id(), 4)  # Partner Reserve, the boss's chair
	lobby.t = 2.0  # no intro sweep: the room is already there
	hud.queue_redraw()


## A tap on the promotion (or its time for a test pilot): the stage comes back and the review card shows.
func end_promotion() -> void:
	if phase != Phase.PROMO:
		return
	if lobby != null:
		lobby.queue_free()
		lobby = null
	if stage != null and stage.get_parent() == null:
		_vp.add_child(stage)
		stage.camera.current = true
	phase = Phase.CARD
	_release()
	hud.queue_redraw()


## The lobby turns while the menu waits; a test pilot races once from it, then takes the lift down.
func _menu_step(dt: float) -> void:
	if _loading:
		_menu_t += dt
		menu.loading = SharedArt.poll()
		menu.queue_redraw()
		if not SharedArt.ready():
			return
		_loading = false
		menu.loading = -1.0
		if auto != "":
			print("chairs3d: art in after %d ms in the lobby" % roundi(_menu_t * 1000.0))
		_show_lobby()
		_menu_t = 0.0
		if not _start_after.is_empty():
			start(_start_after[0], _start_after[1])
			_start_after = []
			return
	_menu_t += dt
	_menu_frames += 1
	if auto != "" and _menu_frames <= 5:
		print("chairs3d: menu frame %d" % _menu_frames)  # a test pilot's heartbeat (a phone that hangs stops here)
	if lobby != null and not "anim" in off:
		var aspect := _vp.size.x / maxf(1.0, float(_vp.size.y))
		lobby.step(dt, aspect)
	if auto != "" and _menu_t >= AUTO_MENU_S:
		if _raced:
			leave()
		else:
			start(0, false)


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
			"bonus": int(me.stats.get("bonus", 0)), "passes": int(me.stats.get("passes", 0)), "frames": frames()}
	phase = Phase.COAST
	_coast = 0.0
	_release()
	finished.emit(result)


## The race's frames so far: {n, p50, p95, p99 (ms), draws (the most in one frame)}; the bench line the
## host logs with `--chairs-log` (a phone run reads it from the engine log).
func frames() -> Dictionary:
	var a := _frame_ms.duplicate()
	a.sort()
	if a.is_empty():
		return {"n": 0}
	var at := func(q: float) -> float: return snappedf(a[mini(a.size() - 1, int(q * a.size()))], .01)
	return {"n": a.size(), "p50": at.call(.5), "p95": at.call(.95), "p99": at.call(.99), "draws": _draws}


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
		if phase == Phase.MENU:
			if k.pressed:
				var what := {KEY_ENTER: "race", KEY_SPACE: "race", KEY_ESCAPE: "leave", KEY_LEFT: "prev", KEY_A: "prev",
					KEY_RIGHT: "next", KEY_D: "next"}.get(code, "") as String
				if what != "":
					get_viewport().set_input_as_handled()
					press(what)
			return
		if k.pressed and (code == KEY_ESCAPE or code == KEY_P):
			get_viewport().set_input_as_handled()
			if phase == Phase.PAUSED:
				resume()
			elif phase == Phase.CARD:
				open()
			else:
				pause()
			return
		if phase == Phase.PROMO:
			if k.pressed:
				get_viewport().set_input_as_handled()
				end_promotion()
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
		if phase == Phase.MENU and ev is InputEventJoypadButton and ev.pressed:
			var what := {JOY_BUTTON_A: "race", JOY_BUTTON_START: "race", JOY_BUTTON_B: "leave",
				JOY_BUTTON_DPAD_LEFT: "prev", JOY_BUTTON_DPAD_RIGHT: "next"}.get((ev as InputEventJoypadButton).button_index, "") as String
			if what != "":
				get_viewport().set_input_as_handled()
				press(what)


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
	if phase == Phase.MENU:
		match what:
			"race":
				start(0, false)
			"leave":
				leave()
			"prev", "next":
				rider_id = posmod(rider_id + (1 if what == "next" else -1), 10)
				if lobby != null:
					lobby.seat(rider_id, chair)
				menu.rider_id = rider_id
				menu.queue_redraw()
		return
	device = "touch"
	if what == "promo":
		end_promotion()
		return
	if what == "menu":
		if phase == Phase.CARD:
			open()
		return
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
