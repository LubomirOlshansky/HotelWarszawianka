extends RefCounted
## Local button capture and animation. Geometry passed to input is always the settled layout.

const PRESS := .065
const RELEASE := .105
const ENTRY := .160
const EXIT := .120
const TAB := .130
const DRIVER := .180
const COUNT := .180
const COUNT_FADE := .070
const GO_IN := .100
const GO_HOLD := .180
const GO_OUT := .140

var button := ""
var source := ""
var amount := 0.0
var _from := 0.0
var _button_t := 0.0
var card_t := ENTRY
var pending := ""
var _exit_from := Vector2(0, 1)


static func out_cubic(t: float) -> float:
	return 1.0 - pow(1.0 - clampf(t, 0.0, 1.0), 3.0)


func clear() -> void:
	button = ""
	source = ""
	amount = 0.0
	card_t = ENTRY
	pending = ""


func enter() -> void:
	clear()
	card_t = 0.0


func exit(action: String) -> void:
	_exit_from = card_pose(false)
	pending = action
	card_t = 0.0
	source = ""


func card_pose(calm: bool) -> Vector2:
	if calm:
		return Vector2(0, 1)
	if not pending.is_empty():
		var f := pow(clampf(card_t / EXIT, 0.0, 1.0), 2.0)
		return _exit_from.lerp(Vector2(8, 0), f)
	var f := out_cubic(card_t / ENTRY)
	return Vector2(12.0 * (1.0 - f), f)


func step(dt: float, calm: bool) -> String:
	card_t = minf(ENTRY, card_t + dt)
	if not button.is_empty():
		_button_t += dt
		var down := not source.is_empty()
		var duration := PRESS if down else RELEASE
		var progress := clampf(_button_t / duration, 0.0, 1.0)
		var eased := 1.0 - pow(1.0 - progress, 2.0 if down else 3.0)
		amount = lerpf(_from, 1.0 if down else 0.0, eased)
		if not down and _button_t >= duration:
			button = ""
	if not pending.is_empty() and (calm or card_t >= EXIT):
		var action := pending
		clear()
		return action
	return ""


func press(action: String, by: String) -> bool:
	if action.is_empty() or not source.is_empty() or not pending.is_empty():
		return false
	_from = amount if button == action else 0.0
	_button_t = 0.0
	button = action
	source = by
	return true


func release(by: String, inside: bool) -> String:
	if source.is_empty() or source != by:
		return ""
	source = ""
	_from = amount
	_button_t = 0.0
	return button if inside else ""


func inset(action: String, calm: bool) -> float:
	return amount * 2.0 if action == button and not calm else 0.0


func pointer(ev: InputEvent, hits: Dictionary[String, Rect2]) -> String:
	var by := ""
	var down := ev.is_pressed()
	var at: Vector2
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		by = "mouse"
		at = ev.position
	elif ev is InputEventScreenTouch and not ProjectSettings.get_setting("input_devices/pointing/emulate_mouse_from_touch", true):
		by = "touch%d" % ev.index
		at = ev.position
	else:
		return ""
	if down and not ev.is_canceled():
		for action: String in hits:
			if hits[action].has_point(at):
				press(action, by)
				break
		return ""
	return release(by, not ev.is_canceled() and hits.get(button, Rect2()).has_point(at))


## Countdown letters stay on one baseline. These values animate the surrounding plate.
static func cue_pose(age: float, counting: bool, calm: bool) -> Vector2:
	if counting:
		var f := clampf(age / COUNT, 0.0, 1.0)
		return Vector2(1.0 if calm else lerpf(1.12, 1.0, out_cubic(f)),
			1.0 if calm else minf(1.0, (1.0 - f) * COUNT / COUNT_FADE))
	var alpha := clampf(minf(age / GO_IN, (GO_IN + GO_HOLD + GO_OUT - age) / GO_OUT), 0.0, 1.0)
	return Vector2(1.0 if calm else lerpf(.96, 1.0, out_cubic(age / GO_IN)), 1.0 if calm else alpha)
