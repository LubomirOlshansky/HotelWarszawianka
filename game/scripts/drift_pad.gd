extends "res://scripts/drift_ui.gd"
## The stadium's screen and controls (docs/plans/2026-12-26-drift-rebuild.md): drift_ui.gd's top strip, card,
## flashes and tips, with the big numbers a drifter watches and a thumb for each hand.
##   - One hand steers: a finger put down anywhere on its side is the middle, sliding it left or right turns the
##     wheels (the middle follows a finger that goes further, so turning back is quick). With Settings' arrows
##     layout two arrows stand there instead.
##   - The other hand: GAZ (anywhere on its side), RĘCZNY above it (the gas thumb slid onto it holds both), the brake next to it (it reverses from a stop).
##   - Settings' left-handed layout swaps the sides. A keyboard: WASD or the arrows, Space the handbrake, R again,
##     Esc out. A gamepad: the stick, the triggers, LB / RB the handbrake, A presses the card, B out.
##   - Numbers: the points and what waits with its multiplier at the top (in the final its bar has the totals, and the
##     multiplier says when you are close enough to Hrabia for more), the angle on its dial and the speed below.
## The game (drift_drive.gd) reads `steer`, `gas`, `brake`, `hand` each frame and writes the numbers.

const Gamepad := preload("res://scripts/gamepad.gd")
const Points := preload("res://scripts/drift_points.gd")
const Tandem := preload("res://scripts/drift_tandem.gd")

## The thumb's way from the middle to full steering (pt) and its curve's start (drive_controls.gd STRIP_CURVE's idea).
const THROW := 58.0
const CURVE := 0.6
const GAS_R := 46.0
const HAND_R := 36.0
const BRAKE_R := 32.0
const ARROW_R := 40.0
const DIAL := 74.0

var left_handed := false
var arrows := false
var safe := Rect2()
var deg := 0.0
var kmh := 0.0
var mult := 1.0
var waiting := 0
var points := 0
## The time left to link the next slide, 1..0: a strip under the multiplier.
var fuse := 0.0
## Close behind Hrabia: a metre pays more (drift_tandem.gd BOOST).
var near_him := false
## The test driver drives: the thumbs do nothing.
var driven := false

var _fingers := {}
var _mid := 0.0
var _at := 0.0
var _shown_deg := 0.0
var _big: Label
var _wait: Label
var _angle: Label
var _speed: Label


func build(points_: float) -> void:
	super(points_)
	_big = _number(UiKit.T_BANNER * 1.1)
	_wait = _number(UiKit.T_SCREEN)
	_wait.add_theme_color_override("font_color", UiKit.GOLD)
	_angle = _number(UiKit.T_BANNER * 1.25)
	_speed = _number(UiKit.T_SCREEN * 1.2)
	move_child(_card, -1)
	move_child(_flash, -1)


## The strip's words again: the language may have changed since it was built.
func reword() -> void:
	_retry_b.text = w("retry")


func _number(size_pt: float) -> Label:
	var l := _label(self, "title", size_pt)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_outline_color", UiKit.OUTLINE)
	l.add_theme_constant_override("outline_size", UiKit.px(5.0, pt))
	return l


## All fingers off (a new run, the card, leaving).
func let_go() -> void:
	_fingers.clear()


# --- what the player asks for ---------------------------------------------------------------------

func steer() -> float:
	if driven:
		return 0.0
	var keys := float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)) \
			- float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT))
	if keys != 0.0:
		return keys
	var stick := Gamepad.stick().x
	if absf(stick) > 0.01:
		return -stick
	if arrows:
		return float(_holds("left")) - float(_holds("right"))
	if not _holds("steer"):
		return 0.0
	var x := clampf((_mid - _at) / float(UiKit.px(THROW, pt)), -1.0, 1.0)
	return x * (CURVE + (1.0 - CURVE) * absf(x))


func gas() -> float:
	return float(not driven and (_holds("gas") or _holds("both") or Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP) or Gamepad.gas()))


func brake() -> float:
	return float(not driven and (_holds("brake") or Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN) or Gamepad.brake()))


func hand() -> bool:
	return not driven and (_holds("hand") or _holds("both") or Input.is_physical_key_pressed(KEY_SPACE) or Gamepad.nitro())


func _holds(what: String) -> bool:
	return _fingers.values().has(what)


# --- the places ------------------------------------------------------------------------------------

func _area() -> Rect2:
	return safe if safe.size.x > 10.0 else Rect2(Vector2.ZERO, size)


## A point given from the pedals' corner, in from the side and up from the bottom (pt).
func _pedal(in_pt: float, up_pt: float) -> Vector2:
	var a := _area()
	var x := float(UiKit.px(in_pt, pt))
	return Vector2(a.position.x + x if left_handed else a.end.x - x, a.end.y - float(UiKit.px(up_pt, pt)))


func gas_at() -> Vector2:
	return _pedal(66.0, 70.0)


func hand_at() -> Vector2:
	return _pedal(62.0, 172.0)


func brake_at() -> Vector2:
	return _pedal(160.0, 54.0)


func arrow_at(side: int) -> Vector2:
	var a := _area()
	var near := float(UiKit.px(60.0, pt))
	var step := float(UiKit.px(104.0, pt))
	var x := (a.end.x - near - step if side < 0 else a.end.x - near) if left_handed else (a.position.x + near if side < 0 else a.position.x + near + step)
	return Vector2(x, a.end.y - float(UiKit.px(62.0, pt)))


## For tools/play_as_player.gd: where a pedal is ("gas", "hand", "brake"), and where a steering thumb comes down.
func pedal_rect(what: String) -> Rect2:
	var at: Variant = {"gas": gas_at(), "hand": hand_at(), "brake": brake_at()}.get(what)
	return Rect2((at as Vector2) - Vector2.ONE, Vector2.ONE * 2.0) if at is Vector2 else Rect2()


func steer_home() -> Vector2:
	var a := _area()
	return Vector2(a.position.x + a.size.x * (0.78 if left_handed else 0.22), a.end.y - float(UiKit.px(110.0, pt)))


## What a finger put down here is.
func role(at: Vector2) -> String:
	var pedals := at.x < size.x * 0.45 if left_handed else at.x > size.x * 0.55
	if not pedals:
		if arrows:
			return "left" if at.distance_to(arrow_at(-1)) < at.distance_to(arrow_at(1)) else "right"
		return "steer"
	if at.distance_to(hand_at()) < UiKit.px(HAND_R + 12.0, pt):
		return "hand"
	if at.distance_to(brake_at()) < UiKit.px(BRAKE_R + 12.0, pt):
		return "brake"
	return "gas"


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_visible_in_tree():
		_tip_gone()
		leave_pressed.emit()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if not t.pressed:
			_fingers.erase(t.index)
			return
		if not on_pad(t.position) or result_up():
			return
		_tip_gone()
		var what := role(t.position)
		if what == "steer" and _holds("steer"):
			return
		if what == "steer":
			_mid = t.position.x
			_at = _mid
		_fingers[t.index] = what
	elif event is InputEventScreenDrag:
		var d := event as InputEventScreenDrag
		match str(_fingers.get(d.index, "")):
			"steer":
				_at = d.position.x
				var most := float(UiKit.px(THROW, pt))
				_mid = clampf(_mid, _at - most, _at + most)
			"gas", "both":  # the gas thumb slid up onto RĘCZNY holds both: nobody has a third thumb
				_fingers[d.index] = "both" if role(d.position) == "hand" else "gas"
			"left", "right":
				_fingers[d.index] = role(d.position) if role(d.position) in ["left", "right"] else _fingers[d.index]
	elif event is InputEventKey:
		var k := event as InputEventKey
		if k.pressed and not k.echo:
			_tip_gone()
			match k.physical_keycode:
				KEY_ESCAPE:
					leave_pressed.emit()
				KEY_R:
					retry_pressed.emit()
				KEY_ENTER, KEY_KP_ENTER:
					_first()
				KEY_LEFT, KEY_A, KEY_RIGHT, KEY_D:
					_choose(-1 if k.physical_keycode in [KEY_LEFT, KEY_A] else 1)
		get_viewport().set_input_as_handled()
	elif event is InputEventJoypadButton:
		var b := event as InputEventJoypadButton
		if b.pressed and Gamepad.closes(b):
			leave_pressed.emit()
		elif b.pressed and b.button_index == JOY_BUTTON_A:
			_first()
		elif b.pressed and b.button_index in [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT]:
			_choose(-1 if b.button_index == JOY_BUTTON_DPAD_LEFT else 1)
		get_viewport().set_input_as_handled()
	elif event is InputEventJoypadMotion or event is InputEventMagnifyGesture or event is InputEventPanGesture \
			or (event is InputEventMouseButton and (event as InputEventMouseButton).button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]):
		get_viewport().set_input_as_handled()


func _choose(way: int) -> void:
	if sheet != null and sheet.visible:
		sheet.move(way)


func _first() -> void:
	var ids := card_ids()
	if not ids.is_empty():
		press_card(ids[0])


func _process(dt: float) -> void:
	super(dt)
	if result_up():
		let_go()
	_shown_deg = lerpf(_shown_deg, deg, 1.0 - exp(-14.0 * dt))
	var live := not result_up()
	_put(_big, num(points + waiting), size.x * 0.5, _strip.position.y - UiKit.px(6.0, pt), live and scored and not bar_on)
	# White: banked. Gold: a slide is still open and a spin would lose it.
	_big.add_theme_color_override("font_color", UiKit.GOLD if waiting > 0 else UiKit.INK)
	var wait := "×%.1f" % mult if waiting > 0 else ""
	if bar_on and waiting > 0:
		wait = "+%s  %s" % [num(waiting), wait]
	if near_him:
		wait += ("  " if wait != "" else "") + w("close") + " ×%.1f" % Tandem.BOOST
	_wait.add_theme_color_override("font_color", UiKit.GO if near_him else UiKit.GOLD)
	var under := _bar.position.y + _bar.size.y if bar_on else _big.position.y + _big.size.y - UiKit.px(10.0, pt)
	_put(_wait, wait, size.x * 0.5, under, live and scored)
	var foot := _area().end.y
	_put(_angle, "%d°" % roundi(_shown_deg), size.x * 0.5, foot - UiKit.px(92.0, pt), live)
	_angle.add_theme_color_override("font_color", colour_of(_shown_deg))
	_put(_speed, "%d km/h" % roundi(kmh), size.x * 0.5, foot - UiKit.px(38.0, pt), live)
	if _flash.visible and live and _wait.visible:
		_flash.position.y = maxf(_flash.position.y, _wait.position.y + _wait.size.y + UiKit.px(6.0, pt))


## For tools/check_hud.gd: the rects of the numbers at the top.
func number_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for c: Label in [_big, _wait]:
		if c.visible:
			out.append(c.get_global_rect())
	return out


func _put(l: Label, text: String, mid: float, y: float, show_it: bool) -> void:
	l.visible = show_it and text != ""
	l.text = text
	l.reset_size()
	l.position = Vector2(mid - l.size.x * 0.5, y)


## The angle's colour: white while it is just driving, gold, green where it pays most, red near a spin.
static func colour_of(d: float) -> Color:
	if d < 12.0:
		return UiKit.INK
	if d < Points.FULL:
		return UiKit.GOLD
	return UiKit.GO if d <= Points.DEEP else UiKit.ALERT


func _draw() -> void:
	super()
	if result_up():
		return
	var nums := number_rects()
	if not nums.is_empty():
		var r := nums[0]
		for q in nums:
			r = r.merge(q)
		plate(r)
	if fuse > 0.0 and fuse < 1.0 and _wait.visible:
		var wide := float(UiKit.px(110.0, pt))
		var bar := Rect2(size.x * 0.5 - wide * 0.5, _wait.position.y + _wait.size.y, wide, UiKit.px(5.0, pt))
		draw_rect(bar.grow(UiKit.px(1.5, pt)), Color(UiKit.OUTLINE, 0.6))
		draw_rect(Rect2(bar.position, Vector2(wide * fuse, bar.size.y)), UiKit.GOLD if fuse > 0.4 else UiKit.ALERT)
	# The dial round the angle: how far the car hangs, 0 to 110 degrees.
	var c := Vector2(size.x * 0.5, _area().end.y - UiKit.px(44.0, pt))
	var r := float(UiKit.px(DIAL, pt))
	var from := PI + 0.25
	var way := PI - 0.5
	draw_arc(c, r, from, from + way, 40, Color(UiKit.OUTLINE, 0.55), UiKit.px(9.0, pt), true)
	draw_arc(c, r, from + way * Points.FULL / Points.SPIN, from + way * Points.DEEP / Points.SPIN, 24, Color(UiKit.GO, 0.4), UiKit.px(4.0, pt), true)
	var share := clampf(_shown_deg / 110.0, 0.0, 1.0)
	if share > 0.01:
		draw_arc(c, r, from, from + way * share, 40, colour_of(_shown_deg), UiKit.px(6.0, pt), true)
	if Gamepad.in_use() or driven:
		return
	_disc(gas_at(), GAS_R, w("gas"), _holds("gas") or _holds("both"), UiKit.GO)
	_disc(hand_at(), HAND_R, w("hand"), _holds("hand") or _holds("both"), UiKit.GOLD)
	_disc(brake_at(), BRAKE_R, w("brake"), _holds("brake"), UiKit.ALERT)
	if arrows:
		for side: int in [-1, 1]:
			var a := arrow_at(side)
			_plate(a, ARROW_R, _holds("left" if side < 0 else "right"), UiKit.NEON_CYAN)
			_tri(a, side, 15.0)
		return
	# The steering: a rail where the finger is, or where it can go.
	var held := _holds("steer")
	var y := _area().end.y - float(UiKit.px(56.0, pt))
	var most := float(UiKit.px(THROW, pt))
	var mid := _mid if held else (_area().end.x - most * 1.6 if left_handed else _area().position.x + most * 1.6)
	draw_line(Vector2(mid - most, y), Vector2(mid + most, y), Color(UiKit.OUTLINE, 0.5), UiKit.px(12.0, pt), true)
	draw_line(Vector2(mid - most, y), Vector2(mid + most, y), Color(1, 1, 1, 0.35), UiKit.px(2.0, pt), true)
	_tri(Vector2(mid - most - UiKit.px(14.0, pt), y), -1, 9.0)
	_tri(Vector2(mid + most + UiKit.px(14.0, pt), y), 1, 9.0)
	_plate(Vector2(clampf(_at, mid - most, mid + most) if held else mid, y), 24.0, held, UiKit.NEON_CYAN)


func _tri(c: Vector2, side: int, r_pt: float) -> void:
	var r := float(UiKit.px(r_pt, pt)) * side
	draw_colored_polygon(PackedVector2Array([c + Vector2(r, 0), c + Vector2(-r * 0.6, -r * 0.85), c + Vector2(-r * 0.6, r * 0.85)]), Color(1, 1, 1, 0.85))


func _plate(c: Vector2, r_pt: float, on: bool, colour: Color) -> void:
	var r := float(UiKit.px(r_pt, pt))
	draw_circle(c, r, Color(colour, 0.5) if on else UiKit.PEDAL)
	draw_arc(c, r, 0.0, TAU, 40, Color(1, 1, 1, 0.9) if on else UiKit.PEDAL_EDGE, UiKit.px(2.0, pt), true)


func _disc(c: Vector2, r_pt: float, text: String, on: bool, colour: Color) -> void:
	_plate(c, r_pt, on, colour)
	var f := _wait.get_theme_font("font")
	var fs := UiKit.px(UiKit.T_META if r_pt > 40.0 else UiKit.T_FINE, pt)
	var box := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
	draw_string(f, c + Vector2(-box.x * 0.5, fs * 0.35), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UiKit.INK)
