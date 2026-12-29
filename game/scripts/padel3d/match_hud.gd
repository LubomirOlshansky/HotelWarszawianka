## Draws the 3D padel match HUD (score, timing bar, hint, call-outs, point card, on-screen
## controls) with plain Control drawing and lays itself out for any screen size, so controls.gd
## gets the touch rects it needs from `layout()`. Sizes are logical px of an 844 x 390 screen
## (measured against the reference, BRIEF-hud.md); all text comes in through `words`.
## Data arrives by setters only; the HUD never reads the simulation. Redraws only on change.
extends Control

signal pause_pressed
signal camera_pressed
## The lesson card's Skip was tapped.
signal lesson_skip
## The flame was tapped: the next hard hit is to be a PETARDA (or not after all).
signal power_pressed

const READING_SIZE := 14.0
const LESSON_SIZE := 15.0
const LESSON_LEADING := 18.0
const UiKit := preload("res://scripts/ui_kit.gd")
## The game's own kit (docs/design/ui-kit.md): gold is what you press and your own side, green a
## good shot or a won point, red the other side and a lost one. The places and sizes are Costa's.
const LIME: Color = UiKit.GOLD
const WHITE: Color = UiKit.INK
const INK: Color = UiKit.ON_GOLD
const MUTED: Color = UiKit.SUB
const CORAL: Color = UiKit.ALERT
const AMBER: Color = UiKit.HEAT
const GOOD: Color = UiKit.GO
const PANEL: Color = Color(UiKit.CARD, 0.80)
const PANEL_DARK: Color = UiKit.CARD
## Controls over the court cover what lies behind them, so signs on the wall never read through an icon.
const TOOL_BG: Color = Color(UiKit.CARD, 0.84)
const BUTTON_BG: Color = Color(UiKit.CARD, 0.80)
const SWING_BG: Color = Color(UiKit.GOLD, 0.92)
const SWING_INK: Color = UiKit.ON_GOLD
const DEFAULT_WORDS: Dictionary = {"hit": "Hit", "serve": "Serve", "smash": "Smash", "lob": "Lob",
	"slice": "Slice", "bandeja": "Bandeja", "petarda": "PETARDA"}
## Seconds a call-out and the point card stay up (the last 0.25 s fade).
const CALL_TIME: float = 0.9
const CARD_TIME: float = 1.9
const SHOT_TIME: float = 0.725
const FADE_TIME: float = 0.25
## The swipe's trail stays this long after the finger is up. Its ring sits clear of a fingertip.
const TRAIL_TIME: float = 0.35
const TRAIL_RING: float = 30.0
const NO_SETS := Vector2i(-1, -1)
const STICK_PAD: float = 24.0
const COUNT_WIDTH: float = 48.0
const SCORE_NAME_SIZE: int = 14
const Power := preload("res://scripts/padel_power.gd")
const HOT: Color = Color("#ff7a2e")
const POWER_FLASH: float = 0.7
## A flame with a notch on its left, on a unit box.
const FLAME: PackedVector2Array = [Vector2(0.08, -1.0), Vector2(0.24, -0.5), Vector2(0.62, -0.12), Vector2(0.7, 0.36),
	Vector2(0.42, 0.82), Vector2(0.0, 0.96), Vector2(-0.42, 0.82), Vector2(-0.7, 0.38), Vector2(-0.6, -0.08),
	Vector2(-0.36, -0.36), Vector2(-0.24, 0.02), Vector2(-0.06, -0.4)]
const SCORE_NAME_WIDTH: float = 112.0
const SCORE_SET_WIDTH: float = 28.0

## The words shown on buttons, so the caller can hand in Polish. Missing keys fall back to English.
var words: Dictionary = DEFAULT_WORDS.duplicate()
## Overrides the automatic scale when above 0 (the checks use 1.0).
var ui_scale: float = 0.0
## True shows the stick and shot buttons; false (desktop) hides them.
var touch_ui: bool = DisplayServer.is_touchscreen_available()

var _safe: Rect2 = Rect2()
var _scale: float = 1.0
## The viewport's font scale and the additional scale applied by the HUD's draw transform.
var _text_oversampling: float = 1.0
var _view: Vector2 = Vector2(844.0, 390.0)
var _rects: Dictionary = {}
var _layout: Dictionary = {}
var _fonts: Dictionary = {}
var _sb: StyleBoxFlat = StyleBoxFlat.new()

var _name_us: String = "You"
var _name_them: String = "Them"
var _pts_us: String = "0"
var _pts_them: String = "0"
var _games_us: int = 0
var _games_them: int = 0
var _sets: Vector2i = NO_SETS
var _serving_us: bool = true
var _counts: Array = []
var _timing_on: bool = false
var _timing_title: String = ""
var _timing_t: float = 0.0
var _zone_from: float = 0.0
var _zone_to: float = 0.0
var _hint: String = ""
## The verdict on the last shot ("Perfect · 72 km/h"), in the timing bar's place once the ball is away.
var _shot: String = ""
var _shot_colour: Color = WHITE
var _shot_left: float = 0.0
var _call: String = ""
var _call_colour: Color = LIME
var _call_left: float = 0.0
var _card_title: String = ""
var _card_detail: String = ""
var _card_tip: String = ""
var _card_left: float = 0.0
var _card_ours: bool = true
var _serve_mode: bool = true
var _high: bool = false
var _charge: float = 0.0
## The finger's trail in HUD units while it swipes, and what is left of it after it let go.
var _trail := PackedVector2Array()
var _trail_power: float = 0.0
var _trail_left: float = 0.0
var _stick_on: bool = false
var _stick_origin: Vector2 = Vector2.ZERO
var _stick_offset: Vector2 = Vector2.ZERO
var _held: Dictionary = {}
## The power bar (padel_power.gd): shown at all, how full ours and theirs are, and whether the next
## hit is asked to be a PETARDA. A bar that has just filled flashes once.
var _power_on: bool = false
var _power: float = 0.0
var _power_them: float = 0.0
var _armed: bool = false
var _power_flash: float = 0.0
var _tool_down: StringName = &""
var _tool_index: int = -2
## The lesson card: its words, step (from 1) of total, the finger's gesture (lesson.gd), the Skip word.
var _lesson_text: String = ""
var _lesson_lines := PackedStringArray()
var _lesson_step: int = 0
var _lesson_total: int = 0
var _lesson_skip: String = ""
var _lesson_gesture: Dictionary = {}
var _lesson_flash: float = 0.0
var _ghost_t: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiKit.warm_fonts(self, UiKit.FONT_FILES.keys())
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sb.anti_aliasing = true
	_sb.anti_aliasing_size = 0.6
	set_process(false)
	resized.connect(relayout)
	relayout()


## The two team names on the scoreboard rows (us first).
func set_names(us: String, them: String) -> void:
	_name_us = us
	_name_them = them
	queue_redraw()


## Points as the strings to show ("0", "15", "Ad"), games, who serves, and sets in Full Match.
func set_score(points_us: String, points_them: String, games_us: int, games_them: int, serving_us: bool,
		sets: Vector2i = NO_SETS) -> void:
	if points_us == _pts_us and points_them == _pts_them and games_us == _games_us \
			and games_them == _games_them and serving_us == _serving_us and sets == _sets:
		return
	var columns_changed: bool = (_sets == NO_SETS) != (sets == NO_SETS)
	_pts_us = points_us
	_pts_them = points_them
	_games_us = games_us
	_games_them = games_them
	_sets = sets
	_serving_us = serving_us
	if columns_changed:
		relayout()
	else:
		queue_redraw()


## Practice shows counts where a match shows points: [label, count, boxed] for both rows, or [] for
## a match again.
func set_counts(rows: Array) -> void:
	if rows == _counts:
		return
	var layout_changed: bool = rows.is_empty() != _counts.is_empty()
	_counts = rows
	if layout_changed:
		relayout()
	else:
		queue_redraw()


## The timing bar: `t` is the marker 0..1, the lime zone runs zone_from..zone_to, coral after it.
func set_timing(shown: bool, title: String, t: float, zone_from: float, zone_to: float) -> void:
	if not shown and not _timing_on:
		return
	if shown == _timing_on and title == _timing_title and is_equal_approx(t, _timing_t) \
			and is_equal_approx(zone_from, _zone_from) and is_equal_approx(zone_to, _zone_to):
		return
	_timing_on = shown
	_timing_title = title
	_timing_t = clampf(t, 0.0, 1.0)
	_zone_from = zone_from
	_zone_to = zone_to
	queue_redraw()


## The last shot's timing and speed, lime when it was clean. A new timing bar replaces it.
func show_shot(text: String, clean: bool) -> void:
	_shot = text
	_shot_colour = GOOD if clean else WHITE
	_shot_left = SHOT_TIME
	set_process(true)
	queue_redraw()


## The pill above the bottom edge; empty hides it.
func set_hint(text: String) -> void:
	if text == _hint:
		return
	_hint = text
	queue_redraw()


## A short pill under the timing bar that fades after 0.9 s.
func call_out(text: String, colour: Color) -> void:
	_call = text
	_call_colour = colour
	_call_left = CALL_TIME
	set_process(true)
	queue_redraw()


## The centred point card (title over detail) for 1.4 s.
func show_point(title: String, detail: String, ours := true, tip := "") -> void:
	_card_tip = tip
	_card_ours = ours
	_shot_left = 0.0
	_call_left = 0.0
	_card_title = title
	_card_detail = detail
	_card_left = CARD_TIME
	set_process(true)
	queue_redraw()


## Takes the point card down: the next ball is in play, or the player asked for it.
func clear_point() -> void:
	_card_left = minf(_card_left, FADE_TIME)


## Hit button reads Serve (serve) or Smash (high ball) or Hit; Slice reads Bandeja on a high ball.
func set_mode(serve: bool, high: bool) -> void:
	if serve == _serve_mode and high == _high:
		return
	_serve_mode = serve
	_high = high
	queue_redraw()


## Power ring around the Hit button, 0 hides it; amber above 0.9.
func set_charge(p: float) -> void:
	if is_equal_approx(p, _charge):
		return
	_charge = p
	queue_redraw()


## The swipe under way: its last points on the screen (px) and the power it has. Empty when no finger
## swipes; the last trail then fades by itself.
func set_trail(points: PackedVector2Array, power: float) -> void:
	if points.is_empty():
		return
	_trail.resize(points.size())
	for i: int in points.size():
		_trail[i] = points[i] / _scale
	_trail_power = power
	_trail_left = TRAIL_TIME
	set_process(true)
	queue_redraw()


## The stick as controls.gd reports it (screen px): where the base is and how far the knob moved.
func set_stick(active: bool, origin: Vector2, offset: Vector2) -> void:
	if active == _stick_on and origin == _stick_origin and offset == _stick_offset:
		return
	_stick_on = active
	_stick_origin = origin
	_stick_offset = offset
	queue_redraw()


## The two pairs' power bars, 0..1, and whether our PETARDA is armed. `shown` false hides them all.
func set_power(shown: bool, ours: float, theirs: float, armed: bool) -> void:
	if shown == _power_on and armed == _armed and is_equal_approx(ours, _power) and is_equal_approx(theirs, _power_them):
		return
	if Power.ready(ours) and not Power.ready(_power):
		_power_flash = POWER_FLASH
		set_process(true)
	var layout_changed: bool = shown != _power_on
	_power_on = shown
	_power = ours
	_power_them = theirs
	_armed = armed
	if layout_changed:
		relayout()
	else:
		queue_redraw()


## Which on-screen buttons are held (controls.pressed), for the pressed look.
func set_pressed(buttons: Dictionary) -> void:
	if buttons.size() == _held.size():
		var same: bool = true
		for k: Variant in buttons:
			if not _held.has(k):
				same = false
				break
		if same:
			return
	_held.clear()
	for k: Variant in buttons:
		_held[k] = true
	queue_redraw()


## Merges button words over the English defaults (Polish from the caller).
func set_words(w: Dictionary) -> void:
	words = DEFAULT_WORDS.duplicate()
	words.merge(w, true)
	queue_redraw()


## The notch and home-bar free area in screen px; an empty rect means the whole control.
func set_safe_area(rect: Rect2) -> void:
	_safe = rect
	relayout()


## Rects in screen px for controls.gd: scale, buttons (bool), stick_zone, stick, swing, lob,
## special, camera, pause, camera_hit, pause_hit. The same Dictionary is returned every time.
func layout() -> Dictionary:
	return _layout


## Handles HUD button touches and clicks. Returns true when it used the event, so the caller
## feeds controls.gd only with the rest.
func handle_event(event: InputEvent) -> bool:
	var index: int = -2
	var pos: Vector2 = Vector2.ZERO
	var down: bool = false
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.canceled:
			if st.index != _tool_index:
				return false
			let_go()
			return true
		index = st.index
		pos = st.position
		down = st.pressed
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.device == InputEvent.DEVICE_ID_EMULATION or mb.button_index != MOUSE_BUTTON_LEFT:
			return false
		index = -1
		pos = mb.position
		down = mb.pressed
	else:
		return false
	if down and not _lesson_text.is_empty() and (_layout.get("lesson_skip_hit", Rect2()) as Rect2).has_point(pos):
		_tool_down = &"lesson_skip"
		_tool_index = index
		return true
	if _tool_down == &"lesson_skip" and index == _tool_index:
		_tool_down = &""
		_tool_index = -2
		if (_layout.get("lesson_skip_hit", Rect2()) as Rect2).has_point(pos):
			lesson_skip.emit()
		return true
	if down and (_layout.get("power_hit", Rect2()) as Rect2).has_point(pos):
		# It acts on the way down: the ball is already in the air. An empty flame still takes the touch,
		# so a finger that lands on it never swings by accident.
		_tool_down = &"power"
		_tool_index = index
		queue_redraw()
		if Power.ready(_power):
			power_pressed.emit()
		return true
	if down:
		for name: StringName in [&"camera", &"pause"]:
			var hit: Rect2 = _layout.get(String(name) + "_hit", Rect2())
			if hit.has_point(pos):
				_tool_down = name
				_tool_index = index
				queue_redraw()
				return true
		return false
	if _tool_down != &"" and index == _tool_index:
		var name: StringName = _tool_down
		var hit2: Rect2 = _layout.get(String(name) + "_hit", Rect2())
		_tool_down = &""
		_tool_index = -2
		queue_redraw()
		if hit2.has_point(pos):
			if name == &"camera":
				camera_pressed.emit()
			elif name == &"pause":
				pause_pressed.emit()
		return true
	return false


## Shows the lesson card (empty `text` hides it). A new step flashes the card green.
func set_lesson(text: String, step: int, total: int, gesture: Dictionary, skip_word: String) -> void:
	if step != _lesson_step and _lesson_step > 0:
		_lesson_flash = 0.6
	_lesson_text = text
	_lesson_step = step
	_lesson_total = total
	_lesson_gesture = gesture
	_lesson_skip = skip_word
	_ghost_t = 0.0
	relayout()
	set_process(true)


## Clears a held HUD button when its touch is canceled or play is interrupted.
func let_go() -> void:
	_tool_down = &""
	_tool_index = -2
	queue_redraw()


func _process(delta: float) -> void:
	_call_left = maxf(0.0, _call_left - delta)
	_card_left = maxf(0.0, _card_left - delta)
	_shot_left = maxf(0.0, _shot_left - delta)
	_trail_left = maxf(0.0, _trail_left - delta)
	_lesson_flash = maxf(0.0, _lesson_flash - delta)
	_power_flash = maxf(0.0, _power_flash - delta)
	if not _lesson_text.is_empty():
		_ghost_t += delta
		queue_redraw()
		return
	if _call_left <= 0.0 and _card_left <= 0.0 and _shot_left <= 0.0 and _trail_left <= 0.0 \
			and _power_flash <= 0.0:
		set_process(false)
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and is_visible_in_tree():
		relayout()


func _scale_for(size_px: Vector2) -> float:
	if ui_scale > 0.0:
		return ui_scale
	if touch_ui:
		return clampf(size_px.y / 390.0, 0.85, 1.35)
	return clampf(size_px.y / 405.0, 0.85, 2.0)


## Recomputes every rect (also after changing ui_scale or touch_ui) from the control size, scale and safe area, in logical px first.
func relayout() -> void:
	var px: Vector2 = size if size.x > 1.0 else Vector2(844.0, 390.0)
	_scale = _scale_for(px)
	var viewport: Viewport = get_viewport()
	_text_oversampling = _scale * (viewport.get_oversampling() if viewport != null else 1.0)
	_view = px / _scale
	var s: Rect2 = Rect2(_safe.position / _scale, _safe.size / _scale) if _safe.size.x > 0.0 else Rect2(Vector2.ZERO, _view)
	var mx: float = 0.05 * _view.x
	var my: float = 0.04 * _view.y
	var box := Rect2(s.end.x - mx - 98.0, s.end.y - my - 98.0, 98.0, 98.0)
	var score_size := Vector2(208.0, 56.0)
	if not _counts.is_empty():
		score_size = Vector2(176.0, 52.0)
	elif _sets != NO_SETS:
		score_size += Vector2(SCORE_SET_WIDTH, 14.0)
	var score := Rect2(s.position + Vector2(20.0, 10.0), score_size)
	_rects.score = score
	_rects.pause = Rect2(s.end.x - 56.0, s.position.y + 10.0, 36.0, 36.0)
	_rects.camera = Rect2(s.end.x - 98.0, s.position.y + 10.0, 36.0, 36.0)
	var timing := Rect2(s.get_center().x - 80.0, s.position.y + 12.0, 160.0, 41.0)
	if timing.position.x < score.end.x + 12.0:
		timing.position.y = score.end.y + 12.0
	_rects.timing = timing
	_rects.stick = Rect2(s.position.x + mx, box.position.y, 98.0, 98.0)
	_rects.swing = Rect2(box.position + Vector2(21.6, 21.6), Vector2(76.4, 76.4))
	_rects.lob = Rect2(box.position + Vector2(43.2, -42.1), Vector2(52.9, 52.9))
	_rects.special = Rect2(box.position + Vector2(-40.1, 13.7), Vector2(52.9, 52.9))
	# The flame sits on the arc between Lob and Slice. Without touch buttons it stands alone in the corner.
	_rects.power = Rect2(box.position + (Vector2(-11.2, -33.8) if touch_ui else Vector2(50.0, 50.0)), Vector2(48.0, 48.0))
	_rects.call_top = maxf(s.position.y + 66.3, timing.end.y + 13.3)
	# The lesson card sits low between the stick and the shot buttons, clear of the timing bar.
	var left: float = _rects.stick.end.x + 12.0
	var right: float = _rects.special.position.x - 12.0
	var bottom: float = s.end.y - my
	if right - left < 220.0:
		left = s.position.x + 16.0
		right = s.end.x - 16.0
		bottom = minf(_rects.lob.position.y, _rects.stick.position.y) - 8.0
	var lw := minf(430.0, right - left)
	var lx := clampf(s.get_center().x - lw * 0.5, left, right - lw)
	_lesson_lines = _wrap(_lesson_text, LESSON_SIZE, 600, lw - 32.0)
	var height := maxf(70.0, 54.0 + LESSON_LEADING * (_lesson_lines.size() - 1))
	_rects.lesson = Rect2(lx, bottom - height, lw, height)
	_rects.lesson_skip = Rect2(_rects.lesson.end.x - 68.0, _rects.lesson.position.y, 68.0, 44.0)
	_rects.centre_x = s.get_center().x
	_layout.scale = _scale
	_layout.buttons = touch_ui
	# The stick as drawn and a thumb's width around it, out to the corner. It used to be an invisible
	# 40 % x 50 % of the screen, which swallowed swipes made on the left half of the court.
	var stick: Rect2 = _rects.stick
	var zone_at: Vector2 = (stick.position - Vector2.ONE * STICK_PAD) * _scale
	_layout.stick_zone = Rect2(0.0, zone_at.y, (stick.end.x + STICK_PAD) * _scale, px.y - zone_at.y)
	for key: String in ["stick", "swing", "lob", "special", "camera", "pause"]:
		var r: Rect2 = _rects[key]
		_layout[key] = Rect2(r.position * _scale, r.size * _scale)
	var sk: Rect2 = _rects.lesson_skip
	_layout["lesson_skip_hit"] = Rect2(sk.position * _scale, sk.size * _scale) if not _lesson_text.is_empty() else Rect2()
	var flame: Rect2 = _rects.power
	_layout["power_hit"] = Rect2(flame.position * _scale, flame.size * _scale) if _power_on else Rect2()
	for key: String in ["camera", "pause"]:
		var c: Vector2 = (_rects[key] as Rect2).get_center() * _scale
		var half: float = 44.0 * _scale * 0.5
		_layout[key + "_hit"] = Rect2(c - Vector2(half, half), Vector2(half, half) * 2.0)
	queue_redraw()


func _font(weight: int) -> Font:
	if not _fonts.has(weight):
		_fonts[weight] = UiKit.font_for(weight)
	return _fonts[weight]


## Fit at the final integer size and keep reading copy at least 14 logical units.
func _fit_text_size(text: String, size_px: float, weight: int, max_w: float, minimum: int) -> int:
	var fs := maxi(minimum, roundi(size_px))
	if max_w > 0.0:
		while fs > minimum and _text_w(text, fs, weight) > max_w:
			fs -= 1
	return fs


## Centred text with its capitals centred on centre.y; short uppercase metadata may use 11.
func _text(text: String, centre: Vector2, size_px: float, weight: int, col: Color, max_w: float,
		left: bool = false, metadata: bool = false) -> float:
	if text.is_empty():
		return 0.0
	var f := _font(weight)
	var fs := _fit_text_size(text, size_px, weight, max_w, 11 if metadata else int(READING_SIZE))
	var w := _text_w(text, fs, weight)
	var x: float = centre.x if left else centre.x - w * 0.5
	draw_string(f, Vector2(x, centre.y + 0.3635 * fs), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col,
		TextServer.JUSTIFICATION_KASHIDA | TextServer.JUSTIFICATION_WORD_BOUND,
		TextServer.DIRECTION_AUTO, TextServer.ORIENTATION_HORIZONTAL, _text_oversampling)
	return w


func _text_w(text: String, size_px: float, weight: int) -> float:
	return _font(weight).get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(size_px)).x


func _rr(r: Rect2, col: Color, radius: float, tl: float = -1.0, tr: float = -1.0, br: float = -1.0, bl: float = -1.0) -> void:
	_sb.bg_color = col
	_sb.draw_center = true
	_sb.set_border_width_all(0)
	_sb.corner_radius_top_left = int(radius if tl < 0.0 else tl)
	_sb.corner_radius_top_right = int(radius if tr < 0.0 else tr)
	_sb.corner_radius_bottom_right = int(radius if br < 0.0 else br)
	_sb.corner_radius_bottom_left = int(radius if bl < 0.0 else bl)
	draw_style_box(_sb, r)


func _outline(r: Rect2, col: Color, radius: float, width: float) -> void:
	_sb.draw_center = false
	_sb.border_color = col
	_sb.set_border_width_all(int(ceilf(width)))
	_sb.set_corner_radius_all(int(radius))
	draw_style_box(_sb, r)
	_sb.draw_center = true


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(_scale, _scale))
	_draw_score()
	_draw_timing()
	_draw_tools()
	if touch_ui:
		_draw_stick()
		_draw_shot_buttons()
		_draw_trail()
	if _power_on:
		_draw_power()
	_draw_hint()
	_draw_call()
	_draw_card()
	_draw_lesson()


## Preserve the name size. Abbreviate a partner's name or trim at the column edge if needed.
func _score_name(team: String) -> String:
	if _text_w(team, SCORE_NAME_SIZE, 600) <= SCORE_NAME_WIDTH:
		return team
	var names: PackedStringArray = team.split(" / ", false, 1)
	var label: String = "%s / %s." % [names[0], names[1].left(1)] if names.size() == 2 else team
	for n in range(names[1].length() - 1 if names.size() == 2 else 0, 0, -1):
		var longer: String = "%s / %s." % [names[0], names[1].left(n)]
		if _text_w(longer, SCORE_NAME_SIZE, 600) <= SCORE_NAME_WIDTH:
			return longer
	while not label.is_empty() and _text_w(label + "…", SCORE_NAME_SIZE, 600) > SCORE_NAME_WIDTH:
		label = label.left(-1)
	return label + "…"


func _draw_score() -> void:
	var r: Rect2 = _rects.score
	var show_sets: bool = _sets != NO_SETS and _counts.is_empty()
	var header: float = 14.0 if show_sets else 0.0
	var middle: float = r.position.y + header + (r.size.y - header) * 0.5
	# "100%" and "/ 20" are wider than a game's points.
	var box_w: float = 32.0 if _counts.is_empty() else COUNT_WIDTH
	var points_x: float = r.end.x - box_w
	_rr(r, PANEL_DARK, 5.0)
	_rr(Rect2(points_x, r.position.y, box_w, middle - r.position.y), LIME, 0.0, 0.0, 5.0, 0.0, 0.0)
	_rr(Rect2(points_x, middle, box_w, r.end.y - middle), Color(1, 1, 1, 0.13), 0.0, 0.0, 0.0, 5.0, 0.0)
	_rr(Rect2(r.position.x, r.position.y, 3.0, middle - r.position.y), LIME, 0.0, 5.0, 0.0, 0.0, 0.0)
	_rr(Rect2(r.position.x, middle, 3.0, r.end.y - middle), CORAL, 0.0, 0.0, 0.0, 0.0, 5.0)
	draw_line(Vector2(r.position.x + 3.0, middle), Vector2(points_x, middle), Color(1, 1, 1, 0.09), 1.0, true)
	var y1: float = (r.position.y + header + middle) * 0.5
	var y2: float = (middle + r.end.y) * 0.5
	if not _counts.is_empty():
		for i: int in 2:
			var row: Array = _counts[i]
			var y: float = y1 if i == 0 else y2
			_text(str(row[0]), Vector2(r.position.x + 12.0, y), READING_SIZE, 700, WHITE, 88.0, true)
			_text(str(row[1]), Vector2(r.position.x + 109.0, y), 14.5, 600, Color("ecf0ea"), 28.0)
			_text(str(row[2]), Vector2(points_x + box_w * 0.5, y), READING_SIZE, 800, INK if i == 0 else WHITE, COUNT_WIDTH - 4.0)
		return
	_text(_score_name(_name_us), Vector2(r.position.x + 12.0, y1), SCORE_NAME_SIZE, 600, WHITE, SCORE_NAME_WIDTH, true)
	_text(_score_name(_name_them), Vector2(r.position.x + 12.0, y2), SCORE_NAME_SIZE, 600, WHITE, SCORE_NAME_WIDTH, true)
	var dot_y: float = y1 if _serving_us else y2
	draw_circle(Vector2(r.position.x + 134.0, dot_y), 3.0, LIME, true, -1.0, true)
	var games_x: float = points_x - 16.0
	if show_sets:
		var sets_x: float = games_x - SCORE_SET_WIDTH
		_text(str(words.get("score_sets", "Sets")).to_upper(), Vector2(sets_x, r.position.y + 10.0), 11.0, 600, MUTED, SCORE_SET_WIDTH, false, true)
		_text(str(_sets.x), Vector2(sets_x, y1), 14.0, 600, WHITE, SCORE_SET_WIDTH)
		_text(str(_sets.y), Vector2(sets_x, y2), 14.0, 600, WHITE, SCORE_SET_WIDTH)
	_text(str(_games_us), Vector2(games_x, y1), 14.0, 600, WHITE, 20.0)
	_text(str(_games_them), Vector2(games_x, y2), 14.0, 600, WHITE, 20.0)
	_text(_pts_us, Vector2(points_x + 16.0, y1), 16.0, 800, INK, 28.0)
	if _power_on:
		# Both flames as a thin line under each pair: a full one across the net is a warning.
		for i: int in 2:
			var full: float = _power if i == 0 else _power_them
			var line := Rect2(r.position.x + 3.0, (middle if i == 0 else r.end.y - 1.0) - 3.0, points_x - r.position.x - 3.0, 3.0)
			draw_rect(Rect2(line.position, Vector2(line.size.x * full, 3.0)), HOT if Power.ready(full) else Color(AMBER, 0.75))
	_text(_pts_them, Vector2(points_x + 16.0, y2), 16.0, 800, WHITE, 28.0)


func _draw_timing() -> void:
	if not _timing_on:
		if _shot_left > 0.0:
			var tw: float = _text_w(_shot, READING_SIZE, 700)
			var pill := Rect2(_rects.centre_x - tw * 0.5 - 14.0, _rects.timing.position.y, tw + 28.0, 29.0)
			_rr(pill, Color(PANEL_DARK, 0.78), 8.0)
			_text(_shot, pill.get_center(), READING_SIZE, 700, _shot_colour, tw)
		return
	var r: Rect2 = _rects.timing
	var wide := _text_w(_timing_title, READING_SIZE, 700) + 20.0
	if wide > r.size.x:
		r.position.x -= (wide - r.size.x) * 0.5
		r.size.x = wide
	_rr(r, Color(PANEL_DARK, 0.78), 8.0)
	_text(_timing_title, Vector2(r.get_center().x, r.position.y + 15.5), READING_SIZE, 700, WHITE, r.size.x - 20.0)
	var bar: Rect2 = _rects.timing
	var x0 := bar.position.x + 18.0
	var w := bar.size.x - 36.0
	var by: float = r.position.y + 29.0
	_rr(Rect2(x0, by, w, 4.0), Color(1, 1, 1, 0.28), 2.0)
	var za: float = x0 + w * clampf(_zone_from, 0.0, 1.0)
	var zb: float = x0 + w * clampf(_zone_to, 0.0, 1.0)
	_rr(Rect2(zb, by, x0 + w - zb, 4.0), CORAL, 0.0, 0.0, 2.0, 2.0, 0.0)
	_rr(Rect2(za, by, zb - za, 4.0), GOOD, 0.0)
	_rr(Rect2(x0 + w * _timing_t - 2.0, by - 5.0, 4.0, 14.0), Color.WHITE, 2.0)


func _draw_tool_button(r: Rect2, name: StringName) -> void:
	var down: bool = _tool_down == name
	var c: Vector2 = r.get_center()
	var rad: float = r.size.x * 0.5 * (0.92 if down else 1.0)
	draw_circle(c, rad, Color(TOOL_BG, 0.95 if down else TOOL_BG.a), true, -1.0, true)
	draw_arc(c, rad - 0.5, 0.0, TAU, 32, Color(1, 1, 1, 0.16), 1.0, true)
	if name == &"pause":
		_outline(Rect2(c.x - 4.9, c.y - 5.9, 3.5, 11.8), WHITE, 1.0, 1.2)
		_outline(Rect2(c.x + 1.4, c.y - 5.9, 3.5, 11.8), WHITE, 1.0, 1.2)
	else:
		var body := PackedVector2Array([Vector2(-6.7, -4.0), Vector2(-4.5, -4.0), Vector2(-2.8, -6.5), Vector2(2.8, -6.5),
			Vector2(4.5, -4.0), Vector2(6.7, -4.0), Vector2(8.1, -2.6), Vector2(8.1, 5.6), Vector2(6.7, 7.0), Vector2(-6.7, 7.0), Vector2(-8.1, 5.6), Vector2(-8.1, -2.6), Vector2(-6.7, -4.0)])
		for i in body.size():
			body[i] += c
		draw_polyline(body, WHITE, 1.35, true)
		draw_arc(c + Vector2(0.0, 1.1), 3.1, 0.0, TAU, 20, WHITE, 1.35, true)


func _draw_tools() -> void:
	_draw_tool_button(_rects.camera, &"camera")
	_draw_tool_button(_rects.pause, &"pause")


func _draw_stick() -> void:
	var rest: Rect2 = _rects.stick
	var c: Vector2 = rest.get_center()
	var k: Vector2 = Vector2.ZERO
	if _stick_on:
		c = _stick_origin / _scale
		k = _stick_offset / _scale
	draw_circle(c, 49.0, Color(1, 1, 1, 0.07), true, -1.0, true)
	draw_arc(c, 48.2, 0.0, TAU, 48, Color(1, 1, 1, 0.3), 1.5, true)
	draw_circle(c + k, 22.1, Color(247.0 / 255.0, 1.0, 1.0, 0.72), true, -1.0, true)


## A ball's high arch with an arrow where it comes down.
func _lob_icon(c: Vector2) -> void:
	var line := PackedVector2Array()
	for i in 17:
		var u := i / 16.0
		line.append(c + Vector2(-9.2, -2.4).bezier_interpolate(Vector2(-6.4, -21.0), Vector2(2.0, -21.0), Vector2(8.0, -4.4), u))
	draw_polyline(line, WHITE, 1.5, true)
	draw_polyline(PackedVector2Array([c + Vector2(8.7, -11.0), c + Vector2(8.0, -4.4), c + Vector2(1.8, -5.8)]), WHITE, 1.5, true)


## Two arrows chasing each other: spin.
func _spin_icon(c: Vector2) -> void:
	for turn: float in [1.0, -1.0]:
		var line := PackedVector2Array()
		for i in 13:
			line.append(c + Vector2.from_angle(deg_to_rad(lerpf(194.0, 344.0, i / 12.0))) * 7.3 * turn)
		draw_polyline(line, WHITE, 1.4, true)
		draw_polyline(PackedVector2Array([c + Vector2(7.4, -7.2) * turn, c + Vector2(7.4, -1.6) * turn, c + Vector2(1.8, -1.6) * turn]), WHITE, 1.4, true)


func _small_button(r: Rect2, name: StringName, label: String, icon: int) -> void:
	var down: bool = _held.has(name)
	var c: Vector2 = r.get_center()
	var rad: float = r.size.x * 0.5 * (0.93 if down else 1.0)
	draw_circle(c, rad, Color(BUTTON_BG.r, BUTTON_BG.g, BUTTON_BG.b, 0.88 if down else BUTTON_BG.a), true, -1.0, true)
	draw_arc(c, rad - 0.5, 0.0, TAU, 40, Color(1, 1, 1, 0.22), 1.0, true)
	if icon == 0:
		_lob_icon(c)
	else:
		_spin_icon(c + Vector2(0.0, -8.8))
	_text(label, c + Vector2(0.0, 12.0), READING_SIZE, 700, WHITE, r.size.x - 4.0)


## The swipe under the finger: a tail that widens towards it, and round the fingertip the power ring
## (an arc that fills, amber when it is nearly full).
func _draw_trail() -> void:
	if _trail_left <= 0.0 or _trail.is_empty():
		return
	var a: float = clampf(_trail_left / TRAIL_TIME, 0.0, 1.0)
	var col: Color = AMBER if _trail_power > 0.9 else LIME
	for i: int in range(1, _trail.size()):
		var k: float = float(i) / _trail.size()
		draw_line(_trail[i - 1], _trail[i], Color(col, 0.75 * k * a), 2.0 + 8.0 * k, true)
	var at: Vector2 = _trail[_trail.size() - 1]
	draw_arc(at, TRAIL_RING, 0.0, TAU, 40, Color(0.0, 0.0, 0.0, 0.35 * a), 6.0, true)
	draw_arc(at, TRAIL_RING, -PI * 0.5, -PI * 0.5 + TAU * clampf(_trail_power, 0.0, 1.0), 40, Color(col, a), 4.0, true)


## The flame: its ring fills with clean hits; full it burns, armed it glows and the Hit button with it.
func _draw_power() -> void:
	var r: Rect2 = _rects.power
	var c: Vector2 = r.get_center()
	var full: bool = Power.ready(_power)
	var rad: float = r.size.x * 0.5 * (0.93 if _tool_down == &"power" else 1.0)
	draw_circle(c, rad, HOT if _armed else Color(BUTTON_BG, 0.88), true, -1.0, true)
	draw_arc(c, rad - 2.0, 0.0, TAU, 40, Color(1, 1, 1, 0.2), 3.0, true)
	if _power > 0.0:
		draw_arc(c, rad - 2.0, -PI * 0.5, -PI * 0.5 + TAU * _power, 40, LIME if full else AMBER, 3.0, true)
	if _power_flash > 0.0:
		var k: float = _power_flash / POWER_FLASH
		draw_arc(c, rad + 14.0 * (1.0 - k), 0.0, TAU, 40, Color(LIME, k), 3.0, true)
	var ink: Color = SWING_INK if _armed else (LIME if full else Color(WHITE, 0.45))
	var flame := PackedVector2Array()
	for p: Vector2 in FLAME:
		flame.append(c + p * 11.0)
	draw_colored_polygon(flame, ink)
	flame.append(flame[0])
	draw_polyline(flame, ink, 1.0, true)


func _draw_shot_buttons() -> void:
	_small_button(_rects.lob, &"lob", words.get("lob", "Lob"), 0)
	_small_button(_rects.special, &"special", words.get("bandeja", "Bandeja") if _high else words.get("slice", "Slice"), 1)
	var r: Rect2 = _rects.swing
	var c: Vector2 = r.get_center()
	var down: bool = _held.has(&"swing")
	var rad: float = r.size.x * 0.5 * (0.94 if down else 1.0)
	var hot: bool = _armed and not _serve_mode
	var face: Color = HOT if hot else SWING_BG
	draw_circle(c, rad, Color(face, 1.0 if down else SWING_BG.a), true, -1.0, true)
	if _charge > 0.0:
		var col: Color = AMBER if _charge > 0.9 else WHITE
		draw_arc(c, rad + 4.0, -PI * 0.5, -PI * 0.5 + TAU * clampf(_charge, 0.0, 1.0), 48, col, 3.5, true)
	draw_arc(c, rad - 0.5, 0.0, TAU, 48, Color(1, 1, 1, 0.35), 1.0, true)
	# Racket: a drop-shaped head with holes, handle to the lower left.
	var hc: Vector2 = c + Vector2(3.6, -12.8)
	var down_left := Vector2(-0.76, 0.65)
	var head := PackedVector2Array()
	for i in 33:
		var way := Vector2.from_angle(TAU * i / 32.0)
		head.append(hc + way * (8.9 + 3.4 * pow(maxf(way.dot(down_left), 0.0), 5.0)))
	draw_polyline(head, SWING_INK, 1.9, true)
	for dp: Vector2 in [Vector2(-3.6, -2.2), Vector2(0.4, -4.4), Vector2(4.2, -2.6), Vector2(0.4, -0.2), Vector2(-3.4, 2.2), Vector2(4.0, 2.0), Vector2(0.2, 4.0)]:
		draw_circle(hc + dp, 0.85, SWING_INK, true, -1.0, true)
	draw_line(hc + down_left * 12.2, hc + down_left * 20.0, SWING_INK, 2.2, true)
	var key: String = "serve" if _serve_mode else ("petarda" if hot else ("smash" if _high else "hit"))
	_text(words.get(key, key.capitalize()), c + Vector2(0.0, 15.5), 15.0, 700, SWING_INK, r.size.x - 6.0)


func _draw_hint() -> void:
	if _hint.is_empty():
		return
	var lines := _wrap(_hint, READING_SIZE, 700, _view.x * 0.6)
	var tw := 0.0
	for line in lines:
		tw = maxf(tw, _text_w(line, READING_SIZE, 700))
	var w := tw + 26.0
	var height := 29.0 + (lines.size() - 1) * 17.0
	var r := Rect2(_rects.centre_x - w * 0.5, _rects.call_top + (33.0 if _call_left > 0.0 else 0.0), w, height)
	_rr(r, Color(PANEL_DARK, 0.9), 8.0)
	_outline(r, Color(1, 1, 1, 0.1), 8.0, 1.0)
	for i in lines.size():
		_text(lines[i], Vector2(r.get_center().x, r.position.y + 14.5 + i * 17.0), READING_SIZE, 700, WHITE, tw)


func _fade(left: float) -> float:
	return clampf(left / FADE_TIME, 0.0, 1.0)


func _draw_call() -> void:
	if _call_left <= 0.0 or _call.is_empty():
		return
	var a: float = _fade(_call_left)
	var tw: float = minf(_text_w(_call, READING_SIZE, 750), _view.x * 0.5)
	var w: float = tw + 28.0
	var r := Rect2(_rects.centre_x - w * 0.5, _rects.call_top, w, 27.0)
	_rr(r, Color(PANEL_DARK, 0.9 * a), 13.5)
	_text(_call, r.get_center(), READING_SIZE, 750, Color(_call_colour.r, _call_colour.g, _call_colour.b, a), tw)


func _draw_card() -> void:
	if _card_left <= 0.0:
		return
	var a: float = _fade(_card_left)
	var tw: float = minf(maxf(_text_w(_card_title, 22.0, 750), _text_w(_card_detail, READING_SIZE, 650)), _view.x * 0.6)
	if not _card_tip.is_empty():
		tw = minf(maxf(tw, _text_w(_card_tip, READING_SIZE, 600)), _view.x * 0.6)
	var w: float = maxf(tw + 44.0, 150.0)
	var tips := _wrap(_card_tip, READING_SIZE, 600, w - 20.0)
	var r := Rect2(_rects.centre_x - w * 0.5, _rects.timing.position.y, w, 58.0 + tips.size() * 19.0)
	# The pair's colour shows as a lip on the left, the same colours as on the scoreboard.
	_rr(Rect2(r.position - Vector2(3.0, 0.0), r.size + Vector2(3.0, 0.0)), Color(GOOD if _card_ours else CORAL, a), 12.0)
	_rr(r, Color(PANEL_DARK, a), 11.0)
	for i in tips.size():
		_text(tips[i], r.position + Vector2(w * 0.5, 62.0 + i * 19.0), READING_SIZE, 600, Color(WHITE, 0.9 * a), w - 20.0)
	_text(_card_title, r.position + Vector2(w * 0.5, 29.0 if _card_detail.is_empty() else 22.0), 22.0, 750, Color(GOOD if _card_ours else WHITE, a), w - 24.0)
	_text(_card_detail, r.position + Vector2(w * 0.5, 44.0), READING_SIZE, 650, Color(MUTED.r, MUTED.g, MUTED.b, a), w - 24.0)


## The lesson card: the step's words, a dot for each step, Skip; and on a touch screen a finger
## showing the gesture, over and over.
func _draw_lesson() -> void:
	if _lesson_text.is_empty():
		return
	var r: Rect2 = _rects.lesson
	_rr(r, PANEL_DARK, 12.0)
	_outline(r, Color(GOOD, _lesson_flash / 0.6) if _lesson_flash > 0.0 else Color(1, 1, 1, 0.16), 12.0, 1.5 if _lesson_flash > 0.0 else 1.0)
	var dots := r.position + Vector2(16.0, 15.0)
	for i in _lesson_total:
		var c: Color = GOOD if i < _lesson_step - 1 else (LIME if i == _lesson_step - 1 else Color(1, 1, 1, 0.25))
		draw_circle(dots + Vector2(12.0 * i, 0.0), 3.5 if i == _lesson_step - 1 else 3.0, c, true, -1.0, true)
	_text(_lesson_skip.to_upper(), (_rects.lesson_skip as Rect2).get_center() - Vector2(0.0, 1.0), READING_SIZE, 700, MUTED, 60.0)
	for i in _lesson_lines.size():
		_text(_lesson_lines[i], r.position + Vector2(16.0, 40.0 + LESSON_LEADING * i),
			LESSON_SIZE, 600, WHITE, r.size.x - 32.0, true)
	if touch_ui:
		_draw_ghost()


## Greedy word wrap at the size used to draw the lines.
func _wrap(text: String, size_px: float, weight: int, width: float) -> PackedStringArray:
	var out := PackedStringArray()
	var line := ""
	for word in text.split(" ", false):
		var next := word if line.is_empty() else line + " " + word
		if not line.is_empty() and _text_w(next, size_px, weight) > width:
			out.append(line)
			line = word
		else:
			line = next
	if not line.is_empty():
		out.append(line)
	return out


## A fingertip that goes down, follows the gesture and lifts, with a fading trail.
func _draw_ghost() -> void:
	var g := _lesson_gesture
	if g.is_empty():
		return
	var from: Vector2
	if g["from"] is StringName:
		from = (_rects[String(g["from"])] as Rect2).get_center()
	else:
		from = _view * (g["from"] as Vector2)
	var by: Vector2 = g["by"]
	var quick: bool = g.get("quick", false)
	var go: float = 0.28 if quick else 0.8
	var cycle: float = go + 1.1
	var t: float = fmod(_ghost_t, cycle * (2.0 if g.get("both", false) else 1.0))
	if t >= cycle:
		t -= cycle
		by = Vector2(-by.x, by.y)
	var press: float = clampf(t / 0.18, 0.0, 1.0)
	var move: float = smoothstep(0.0, 1.0, clampf((t - 0.25) / go, 0.0, 1.0))
	var lift: float = clampf((t - 0.25 - go - 0.15) / 0.3, 0.0, 1.0)
	var a: float = press * (1.0 - lift)
	if a <= 0.0:
		return
	var at: Vector2 = from + by * move
	if by != Vector2.ZERO and move > 0.0:
		draw_line(from, at, Color(1, 1, 1, 0.35 * a), 6.0, true)
	draw_circle(at, 16.0 - 3.0 * press, Color(1, 1, 1, 0.38 * a), true, -1.0, true)
	draw_arc(at, 16.0 - 3.0 * press, 0.0, TAU, 32, Color(1, 1, 1, 0.8 * a), 2.0, true)
