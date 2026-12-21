## Turns touch, mouse, keyboard and gamepad events into the one command per tick the padel
## simulation reads (player.gd input()). Built for the 3D padel loop; touches and keys are
## measured against the reference's behaviour (BRIEF-hud.md), the code is original.
## A new `seq` in the command is a release (a swing); held controls only steer.
extends RefCounted

## Emitted by Esc/P, C and R so the match can act without polling keys.
signal pause_requested
signal camera_requested
signal replay_requested

## Tap or hold power: 0.62 for the first 55 ms, then +0.82 per second, capped at 1.
const TAP_POWER: float = 0.62
const TAP_GRACE: float = 0.055
const HOLD_RATE: float = 0.82
## A drag longer than this (screen px at scale 1) is a swipe, not a tap.
const SWIPE_MIN_PX: float = 10.0
## dx at which a swipe aims fully left or right.
const AIM_FULL_PX: float = 65.2
const DEPTH_BASE: float = 0.69
const DEPTH_UP_PER_PX: float = 0.00361
const DEPTH_DOWN_PER_PX: float = 0.00711
const DEPTH_LOW_KEY: float = 0.14
const DROP_MIN_PX: float = 25.0
const STICK_FULL_PX: float = 49.0
const STICK_DEAD: float = 0.12
const STICK_STEP: float = 1.0 / 24.0
const PAD_DEAD: float = 0.2

## Monotonic microseconds at input dispatch. Tests supply the same timestamps at each frame rate.
var pointer_clock: Callable = Time.get_ticks_usec
var high_ball: bool = false
var movement_assist: float = 1.0
var aim_assist: float = 1.0
## Stick state for the HUD to draw: the base centre where the thumb landed, the knob offset in px.
var stick_active: bool = false
var stick_origin: Vector2 = Vector2.ZERO
var stick_offset: Vector2 = Vector2.ZERO
## Names of the on-screen buttons currently held (&"swing", &"lob", &"special"), for the pressed look.
var pressed: Dictionary = {}

var _cmd: Dictionary = {"seq": -1, "stick_x": 0.0, "stick_z": 0.0, "shot": &"drive", "aim_x": 0.0,
	"depth": DEPTH_BASE, "power": TAP_POWER, "movement_assist": 1.0, "aim_assist": 1.0}
var _clock: float = 0.0
var _stick_touch: int = -2
var _stick_vec: Vector2 = Vector2.ZERO
var _scale: float = 1.0
var _hold_src: Variant = null
var _hold_button: StringName = &""  # Set for pointer holds, including taps in the court.
var _hold_start: Vector2 = Vector2.ZERO
var _hold_pos: Vector2 = Vector2.ZERO
var _hold_t0: float = 0.0
var _pointer_pressed_usec: int = 0
var _hold_swipe: bool = false
var _hold_kind: StringName = &"drive"
var _keys: Dictionary = {}
var _pad_move: Vector2 = Vector2.ZERO
var _pad_aim: Vector2 = Vector2.ZERO


## Routes one event. Returns true when it was used (the caller then stops passing it on).
func feed(event: InputEvent, layout: Dictionary) -> bool:
	_scale = maxf(0.01, float(layout.get("scale", 1.0)))
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		return _pointer(st.index, st.position, st.pressed, layout, true)
	if event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		return _pointer_move(sd.index, sd.position)
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.device == InputEvent.DEVICE_ID_EMULATION or mb.button_index != MOUSE_BUTTON_LEFT:
			return false
		return _pointer(-1, mb.position, mb.pressed, layout, false)
	if event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if mm.device == InputEvent.DEVICE_ID_EMULATION:
			return false
		return _pointer_move(-1, mm.position)
	if event is InputEventKey:
		return _key(event as InputEventKey)
	if event is InputEventJoypadButton:
		return _pad_button(event as InputEventJoypadButton)
	if event is InputEventJoypadMotion:
		return _pad_axis(event as InputEventJoypadMotion)
	return false


## The command for this tick. `dt` advances the keyboard and gamepad hold clock.
## Read the reused Dictionary during the tick it is returned.
func command(dt: float) -> Dictionary:
	_clock += dt
	var move: Vector2 = _stick_vec
	var kb := Vector2(float(_down(KEY_D)) - float(_down(KEY_A)), float(_down(KEY_S)) - float(_down(KEY_W)))
	if kb != Vector2.ZERO:
		move = kb.limit_length(1.0)
	elif _pad_move != Vector2.ZERO and not stick_active:
		move = _pad_move
	_cmd.stick_x = move.x
	_cmd.stick_z = move.y
	_cmd.movement_assist = movement_assist
	_cmd.aim_assist = aim_assist
	return _cmd


## Power ring value 0.62..1 while a tap or key is held, 0 when nothing is held or a swipe is under way.
func charge() -> float:
	if _hold_src == null or _hold_swipe:
		return 0.0
	return _hold_power(_pointer_seconds() if _hold_button != &"" else _clock - _hold_t0)


## Drops every held control without a release (pause, lost focus, a new match). The sequence
## number is kept: the player ignores a sequence that goes backwards.
func cancel() -> void:
	_hold_src = null
	_hold_swipe = false
	_hold_button = &""
	pressed.clear()
	_stick_touch = -2
	_stick_vec = Vector2.ZERO
	stick_active = false
	stick_offset = Vector2.ZERO
	_keys.clear()
	_pad_move = Vector2.ZERO
	_pad_aim = Vector2.ZERO


## Everything back to idle for a new match, whose players have heard no release yet: the last one of
## the match before must not serve for them.
func reset() -> void:
	cancel()
	high_ball = false
	_cmd.stick_x = 0.0
	_cmd.stick_z = 0.0
	_cmd.seq = -1


func _down(code: Key) -> bool:
	return _keys.get(code, false)


func _hold_power(t: float) -> float:
	return minf(1.0, TAP_POWER + HOLD_RATE * maxf(0.0, t - TAP_GRACE))


func _pointer(index: int, pos: Vector2, is_down: bool, layout: Dictionary, touch: bool) -> bool:
	if not is_down:
		if index == _stick_touch:
			_stick_touch = -2
			_stick_vec = Vector2.ZERO
			stick_active = false
			stick_offset = Vector2.ZERO
			return true
		if _hold_button != &"" and int(_hold_src) == index:
			_release_pointer(pos)
			return true
		return false
	for key: String in ["camera_hit", "pause_hit"]:
		var r: Rect2 = layout.get(key, Rect2())
		if r.has_point(pos):
			return false
	var buttons_on: bool = layout.get("buttons", true)
	if buttons_on:
		for name: StringName in [&"swing", &"lob", &"special"]:
			var rb: Rect2 = layout.get(String(name), Rect2())
			var centre: Vector2 = rb.get_center()
			if rb.size.x > 0.0 and pos.distance_to(centre) <= maxf(rb.size.x, 44.0 * _scale) * 0.5:
				return _begin_hold(index, name, pos)
		var zone: Rect2 = layout.get("stick_zone", Rect2())
		if touch and zone.has_point(pos):
			if _stick_touch == -2:
				_stick_touch = index
				stick_active = true
				stick_origin = pos
				stick_offset = Vector2.ZERO
				_stick_vec = Vector2.ZERO
			return true
	return _begin_hold(index, &"court", pos)


func _begin_hold(index: int, button: StringName, pos: Vector2) -> bool:
	if _hold_src != null:
		return true
	_hold_src = index
	_hold_button = button
	_hold_start = pos
	_hold_pos = pos
	_pointer_pressed_usec = int(pointer_clock.call())
	_hold_swipe = false
	if button != &"court":
		pressed[button] = true
	return true


func _pointer_move(index: int, pos: Vector2) -> bool:
	if index == _stick_touch and stick_active:
		var full: float = STICK_FULL_PX * _scale
		var d: Vector2 = (pos - stick_origin)
		stick_offset = d.limit_length(full)
		var v: Vector2 = d / full
		var len: float = v.length()
		if len < STICK_DEAD:
			_stick_vec = Vector2.ZERO
		else:
			# In steps too fine to feel: a resting thumb trembles, and every change costs a new forecast.
			_stick_vec = (v.normalized() * minf(1.0, (len - STICK_DEAD) / (1.0 - STICK_DEAD))).snappedf(STICK_STEP)
		return true
	if _hold_button != &"" and int(_hold_src) == index:
		_hold_pos = pos
		if pos.distance_to(_hold_start) > SWIPE_MIN_PX * _scale:
			_hold_swipe = true
		return true
	return false


func _pointer_seconds() -> float:
	return (int(pointer_clock.call()) - _pointer_pressed_usec) / 1000000.0


func _release_pointer(pos: Vector2) -> void:
	var button: StringName = _hold_button
	# A press and release can arrive together. Keep the existing minimum swipe duration.
	var held: float = maxf(1.0 / 60.0, _pointer_seconds())
	var swiped: bool = _hold_swipe or pos.distance_to(_hold_start) > SWIPE_MIN_PX * _scale
	var delta: Vector2 = (pos - _hold_start) / _scale
	pressed.erase(button)
	_hold_src = null
	_hold_swipe = false
	_hold_button = &""
	var shot: StringName = &"drive"
	match button:
		&"lob":
			shot = &"lob"
		&"special":
			shot = &"bandeja" if high_ball else &"slice"
		_:
			shot = &"smash" if high_ball else &"drive"
	if not swiped:
		_fire(shot, 0.0, DEPTH_BASE, _hold_power(held))
		return
	var down: float = maxf(0.0, delta.y)
	var up: float = maxf(0.0, -delta.y)
	var depth: float = clampf(DEPTH_BASE + DEPTH_UP_PER_PX * up - DEPTH_DOWN_PER_PX * down, 0.0, 1.0)
	if button == &"special":
		if down > DROP_MIN_PX:
			shot = &"drop"
		elif high_ball and absf(delta.x) > DROP_MIN_PX and absf(delta.x) > absf(delta.y):
			shot = &"vibora"
	var speed: float = delta.length() / (held * 1000.0)
	var power: float = clampf(0.43 + 0.0029 * delta.length() + 0.124 * speed, 0.35, 1.0)
	_fire(shot, clampf(delta.x / AIM_FULL_PX, -1.0, 1.0), depth, power)


func _fire(shot: StringName, aim: float, depth: float, power: float) -> void:
	_cmd.seq = int(_cmd.seq) + 1
	_cmd.shot = shot
	_cmd.aim_x = aim
	_cmd.depth = depth
	_cmd.power = power


## Aim and depth from the arrow keys or the right stick (keys win when any is held).
func _aim_now() -> Vector2:
	var ax: float = float(_down(KEY_RIGHT)) - float(_down(KEY_LEFT))
	var depth: float = DEPTH_BASE
	if _down(KEY_UP):
		depth = 1.0
	elif _down(KEY_DOWN):
		depth = DEPTH_LOW_KEY
	if ax != 0.0 or depth != DEPTH_BASE:
		return Vector2(ax, depth)
	if _pad_aim == Vector2.ZERO:
		return Vector2(0.0, DEPTH_BASE)
	var d: float = DEPTH_BASE + (1.0 - DEPTH_BASE) * -_pad_aim.y if _pad_aim.y < 0.0 \
		else DEPTH_BASE - (DEPTH_BASE - DEPTH_LOW_KEY) * _pad_aim.y
	return Vector2(clampf(_pad_aim.x, -1.0, 1.0), d)


func _shot_for(kind: StringName) -> StringName:
	match kind:
		&"hit":
			return &"smash" if high_ball else &"drive"
		&"slice":
			return &"bandeja" if high_ball else &"slice"
	return kind


func _begin_key_hold(src: Variant, kind: StringName) -> void:
	if _hold_src != null:
		return
	_hold_src = src
	_hold_kind = _shot_for(kind)
	_hold_t0 = _clock
	_hold_swipe = false
	_hold_button = &""


func _release_key(src: Variant) -> void:
	if _hold_src == null or _hold_button != &"" or _hold_src != src:
		return
	var aim: Vector2 = _aim_now()
	var power: float = _hold_power(_clock - _hold_t0)
	var shot: StringName = _hold_kind
	_hold_src = null
	_fire(shot, aim.x, aim.y, power)


func _key(ev: InputEventKey) -> bool:
	var code: Key = ev.physical_keycode if ev.physical_keycode != KEY_NONE else ev.keycode
	var shot_map: Dictionary = {KEY_SPACE: &"hit", KEY_J: &"hit", KEY_L: &"lob", KEY_K: &"slice",
		KEY_I: &"drop", KEY_B: &"bandeja", KEY_V: &"vibora"}
	if ev.echo:
		return shot_map.has(code) or code in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]
	if code in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]:
		_keys[code] = ev.pressed
		return true
	if shot_map.has(code):
		if ev.pressed:
			_begin_key_hold(code, shot_map[code])
		else:
			_release_key(code)
		return true
	if not ev.pressed:
		return code in [KEY_C, KEY_R, KEY_ESCAPE, KEY_P]
	match code:
		KEY_C:
			camera_requested.emit()
			return true
		KEY_R:
			replay_requested.emit()
			return true
		KEY_ESCAPE, KEY_P:
			cancel()
			pause_requested.emit()
			return true
	return false


func _pad_button(ev: InputEventJoypadButton) -> bool:
	var map: Dictionary = {JOY_BUTTON_A: &"hit", JOY_BUTTON_Y: &"lob", JOY_BUTTON_B: &"slice",
		JOY_BUTTON_X: &"drop", JOY_BUTTON_LEFT_SHOULDER: &"bandeja", JOY_BUTTON_RIGHT_SHOULDER: &"vibora"}
	var src: String = "pad%d" % ev.button_index
	if map.has(ev.button_index):
		if ev.pressed:
			_begin_key_hold(src, map[ev.button_index])
		else:
			_release_key(src)
		return true
	if ev.button_index == JOY_BUTTON_START and ev.pressed:
		cancel()
		pause_requested.emit()
		return true
	return false


func _pad_axis(ev: InputEventJoypadMotion) -> bool:
	var v: float = ev.axis_value if absf(ev.axis_value) > PAD_DEAD else 0.0
	match ev.axis:
		JOY_AXIS_LEFT_X:
			_pad_move.x = v
		JOY_AXIS_LEFT_Y:
			_pad_move.y = v
		JOY_AXIS_RIGHT_X:
			_pad_aim.x = v
		JOY_AXIS_RIGHT_Y:
			_pad_aim.y = v
		_:
			return false
	return true
