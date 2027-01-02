extends Node
## The test version of the tasting at the Palm (F 2026-12-26; Astra's critique, DEV → "Degustacja 2.0"):
## pixel art (art/tasting2, raw sheets and how in tools/pixel_scenes/art/kebabulo) and a part for the player. He weighs the kebab while his helicopter key
## swings over the scale (tap when it is up), picks what Zbyszek shows (the portion or the delivery),
## says „Wjeżdżam w to” before the bite, and gets the grade and the race call. Nothing here can be
## failed and the grade is the run's own (tajny_klient.gd).
## Stands where palm_tasting_ui.gd stands (same `open`, `finished`, `inside`, `hide_now`), loaded only
## by default. Words: dialogue.json group "palm_tasting2".

signal finished(result: Dictionary)

const UiKit := preload("res://scripts/ui_kit.gd")
const Gamepad := preload("res://scripts/gamepad.gd")
const Lang := preload("res://scripts/lang.gd")
const ScreenPoints := preload("res://scripts/screen_points.gd")
const Access := preload("res://scripts/access.gd")
const Tasting := preload("res://scripts/palm_tasting.gd")
const ART := "res://art/tasting2/%s.png"
const GROUP := "palm_tasting2"

## The backdrop, the rows of it on screen, and how far down the view tilts from the palm to the man.
const BACK := Vector2(480, 320)
const ROWS := 222.0
const TILT := 98.0
## His feet, and the sheets' cells (body: 4 poses, bust: 3 x 2 faces).
const FEET := Vector2(190, 282)
const BODY_CELL := Vector2(86, 190)
const BODY_FOOT := 161.0
## Where his pointing hand is in its cell: the key's chain starts there.
const HAND := Vector2(73, 102)
const BUST_CELL := Vector2(88, 88)
enum Pose {WAIT, BAG, HOLD, POINT}
enum Face {EVAL, SHADES, BITE, CHEW_A, CHEW_B, NOD}
## The scale's plate (its middle, art px) and how high the key swings over it.
const PLATE := Vector2(252, 244)
const SWING := 2.4
## A tap with the key this high (art px) is a clean reading.
const CLEAR := 3.0
## Grams by dish (authored for the joke, never scored), what the camera adds and what the key weighs.
const GRAMS := {"bun": 380, "wrap": 420, "box": 510, "xxl": 690}
const CAM_GRAMS := 100
const KEY_GRAMS := 42
const TAP_S := 0.35
const AUTO_S := 1.8
const SKIP_S := 0.6
const CHEW_S := 2.6

enum Beat {ARRIVE, SCALE, WEIGH, WEIGHED, CHOOSE, SHOWN, DECLARE, BITE, CHEW, NOD, VERDICT, LAST, END, DONE}

var inside := false
var auto_play := false
var log_on := false
## (name) -> void: a UI sound (hud.cue).
var cue := Callable()

var beat := Beat.ARRIVE
var t := 0.0
var total := 0.0
var _spec: Dictionary = {}
var _clean := true
var _show_portion := true
var _skipped := false
var _skip_t := 0.0
var _skip_held := false
var _back_skip_until := -INF
var _layer: CanvasLayer
var _root: Control
## Screen px a point, from the last layout.
var z_pt := 1.0
var _stage: Control
var _body: TextureRect
var _shadow: Control
var _props: Control
var _dim: ColorRect
var _bust: TextureRect
var _rec: Label
var _skip: Label
var _weights: Label
var _score_card: PanelContainer
var _score_label: Label
var _score: Label
var _stamp: Label
var _strip: PanelContainer
var _who: Label
var _line: Label
var _buttons: Array[PanelContainer] = []
var _choice_ring: Panel
## The actions on screen now, one per button.
var _actions: Array[Callable] = []
var _picked := 0
var _nav_actions := false


func open(spec: Dictionary) -> void:
	if _layer == null:
		_build()
	_spec = spec
	inside = true
	_layer.visible = true
	total = 0.0
	_clean = true
	_show_portion = true
	_skipped = false
	_skip_t = 0.0
	_skip_held = false
	_back_skip_until = -INF
	_nav_actions = Gamepad.in_use()
	_go(Beat.ARRIVE)
	_lay_out()
	set_process(true)


func hide_now() -> void:
	inside = false
	set_process(false)
	if _layer != null:
		_layer.visible = false


func _ready() -> void:
	set_process(false)


func _words(tag: String) -> String:
	for l: Variant in _lines():
		if str((l[2] as Dictionary).get("only", "")) == tag:
			return Lang.pick(str(l[0]), str(l[1]))
	return tag


static var _group: Array = []


static func _lines() -> Array:
	if _group.is_empty():
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(Tasting.WORDS_PATH))
		if d is Dictionary:
			_group = (d as Dictionary).get(GROUP, [])
	return _group


func _pick(pair: Variant) -> String:
	if pair is Array and (pair as Array).size() >= 2:
		return Lang.pick(str(pair[0]), str(pair[1]))
	return ""


# --- building -------------------------------------------------------------------------------------

func _build() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 30
	add_child(_layer)
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(_root)
	_stage = Control.new()
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_root.add_child(_stage)
	_sprite(_stage, "place").size = BACK
	_shadow = Control.new()
	_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shadow.size = BACK  # a Control of no size draws nothing
	_shadow.draw.connect(func() -> void:
		for r: Rect2 in [Rect2(FEET.x - 20, FEET.y - 2, 42, 5), Rect2(FEET.x - 15, FEET.y - 3, 32, 7)]:
			_shadow.draw_rect(r, Color(0.09, 0.07, 0.15, 0.3)))
	_stage.add_child(_shadow)
	_body = _sprite(_stage, "body")
	_props = Control.new()
	_props.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_props.size = BACK
	_props.draw.connect(_draw_props)
	_stage.add_child(_props)
	_dim = ColorRect.new()
	_dim.color = Color(0.08, 0.06, 0.12, 0.62)
	_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(_dim)
	_bust = _sprite(_root, "bust")
	_bust.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_rec = _label(_root, 600)
	_skip = _label(_root, 500)
	_weights = _label(_root, 700)
	_score_card = PanelContainer.new()
	_score_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_score_card)
	var score_rows := VBoxContainer.new()
	score_rows.add_theme_constant_override("separation", 0)
	_score_card.add_child(score_rows)
	_score_label = _label(score_rows, 600)
	_score = _label(score_rows, 800)
	_stamp = _label(_root, 800)
	_strip = PanelContainer.new()
	_strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_strip)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 0)
	_strip.add_child(rows)
	_who = _label(rows, 700)
	_line = _label(rows, 600)
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for i in 2:
		var b := PanelContainer.new()
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(b)
		var l := _label(b, 800)
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.add_theme_color_override("font_color", UiKit.ON_GOLD)
		_buttons.append(b)
	_choice_ring = Panel.new()
	_choice_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_choice_ring)
	get_viewport().size_changed.connect(_lay_out)


func _sprite(parent: Node, name_: String) -> TextureRect:
	var r := TextureRect.new()
	var sheet := load(ART % name_) as Texture2D
	if name_ == "place":
		r.texture = sheet
	else:
		var a := AtlasTexture.new()
		a.atlas = sheet
		r.texture = a
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(r)
	return r


func _label(parent: Node, weight: int) -> Label:
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", UiKit.font_for(weight))
	l.add_theme_color_override("font_color", UiKit.INK)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func _cell(r: TextureRect, cell: Vector2, i: int, cols: int) -> void:
	(r.texture as AtlasTexture).region = Rect2(Vector2(i % cols, i / cols) * cell, cell)
	r.size = cell


# --- the beats ------------------------------------------------------------------------------------

func _go(b: Beat) -> void:
	beat = b
	t = 0.0
	match b:
		Beat.ARRIVE:
			_say("zbyszek", _words("control"))
		Beat.SCALE:
			_say("kebabulo", _words("same_price"))
		Beat.WEIGH:
			_say("zbyszek", _words("weigh_hint"))
		Beat.WEIGHED:
			_say("kebabulo" if _clean else "zbyszek", _words("to_the_gram" if _clean else "key_weighs"))
			_sound("tick")
		Beat.CHOOSE:
			_say("zbyszek", _words("what_show"))
		Beat.SHOWN:
			_say("kebabulo", _portion_line() if _show_portion else _delivery_line())
		Beat.DECLARE:
			_say("zbyszek", _words("rolling"))
		Beat.BITE:
			_say("kebabulo", _words("going_in"))
			_sound("voice_kebabulo")
		Beat.CHEW:
			_say("zbyszek", _words("silence"))
		Beat.NOD:
			_say("kebabulo", _words("gem"))
		Beat.VERDICT:
			_say("kebabulo", _pick(_spec.get("roast", [])))
			_sound("mlask")
			Access.buzz(160, 1.0)
			if float(_spec.get("grade", 8.0)) >= 11.0:
				_sound("win")
		Beat.LAST:
			var extra := _pick(_spec.get("bribe_line", []))
			if extra != "":
				_say("kebabulo", extra)
			else:
				_say("zbyszek", _words("queue"))
		Beat.END:
			_say("kebabulo", _words("keys") if bool(_spec.get("keys", false)) else _pick(_spec.get("go", [])))
		Beat.DONE:
			hide_now()
			finished.emit({"skipped": _skipped, "t": snappedf(total, 0.1)})
			return
	_set_actions()
	if log_on:
		print("tasting2: %s" % Beat.keys()[b])


func _set_actions() -> void:
	var names: Array[String] = []
	_actions = []
	_picked = 0
	match beat:
		Beat.WEIGH:
			names = [_words("btn_weigh")]
			_actions = [_weigh]
		Beat.CHOOSE:
			names = [_words("btn_portion"), _words("btn_delivery")]
			_actions = [_choose.bind(true), _choose.bind(false)]
		Beat.DECLARE:
			names = [_words("btn_declare")]
			_actions = [_next]
		Beat.END:
			var go := _pick(_spec.get("go_btn", []))
			names = [go if go != "" else _words("btn_next")]
			_actions = [_next]
		Beat.CHEW, Beat.DONE:
			pass
		_:
			names = [_words("btn_next")]
			_actions = [_next]
	for i in _buttons.size():
		_buttons[i].visible = i < names.size()
		if i < names.size():
			(_buttons[i].get_child(0) as Label).text = names[i]
	_lay_out()


func _next() -> void:
	_go(beat + 1 as Beat)


func _weigh() -> void:
	_clean = _lift() >= CLEAR
	_go(Beat.WEIGHED)


func _choose(portion: bool) -> void:
	_show_portion = portion
	_go(Beat.SHOWN)


func _portion_line() -> String:
	return _words("camera_adds" if bool(_spec.get("cam", false)) else "same_weight")


func _delivery_line() -> String:
	if int(_spec.get("bumps", 0)) >= 2:
		return _words("d_bumps")
	if float(_spec.get("cool", 0.0)) > 0.6:
		return _words("d_cold")
	if str(_spec.get("pour", "good")) != "good":
		return _words("d_sauce")
	return _words("d_good")


func _say(who: String, line: String) -> void:
	_strip.visible = line != ""
	_who.text = _words("name_" + who) if who != "" else ""
	_who.add_theme_color_override("font_color", UiKit.GOLD if who == "kebabulo" else Color("#7ad7ff"))
	_line.text = line


func _sound(n: String) -> void:
	if cue.is_valid():
		cue.call(n)


## How high the key is over the plate now (art px; 0: it lies on it).
func _lift() -> float:
	return clampf(sin(t * SWING) * 18.0 + 8.0, 0.0, 20.0)


# --- the frame ------------------------------------------------------------------------------------

func _process(dt: float) -> void:
	if not inside:
		return
	t += dt
	total += dt
	if _skip_held:
		_skip_t += dt
		if _skip_t >= SKIP_S:
			_skip_scene()
			return
	else:
		_skip_t = 0.0
	if beat == Beat.CHEW and t >= CHEW_S:
		_next()
	elif auto_play and t >= AUTO_S and not _actions.is_empty():
		_actions[0].call()
	if inside:
		_frame()


## Both the hold and Android Back finish through the same skip path.
func _skip_scene() -> void:
	_skipped = true
	_go(Beat.DONE)


func _frame() -> void:
	var screen := _root.get_viewport_rect().size
	var k := maxf(screen.x / BACK.x, screen.y / ROWS)
	var tilt := TILT * (smoothstep(0.2, 1.6, t) if beat == Beat.ARRIVE else 1.0)
	_stage.scale = Vector2(k, k)
	_stage.position = Vector2((screen.x - BACK.x * k) * 0.5, -tilt * k).round()
	var close := beat == Beat.DECLARE or beat == Beat.BITE or beat == Beat.CHEW or beat == Beat.NOD
	var weighing := beat >= Beat.SCALE and beat <= Beat.SHOWN
	var pose := Pose.BAG if beat == Beat.ARRIVE else (Pose.POINT if weighing else (Pose.HOLD if beat == Beat.DECLARE else Pose.WAIT))
	_cell(_body, BODY_CELL, pose, 4)
	# he breathes: one row, now and then
	var breath := 1.0 if fmod(total, 2.4) > 1.8 else 0.0
	_body.position = Vector2(FEET.x - BODY_CELL.x * 0.5, FEET.y - BODY_FOOT + breath)
	_body.visible = not close
	_shadow.visible = not close
	_props.visible = weighing
	_props.queue_redraw()
	_dim.visible = close
	_bust.visible = close
	if close:
		var face := Face.SHADES if beat == Beat.DECLARE and t < 0.7 else Face.EVAL
		if beat == Beat.BITE:
			face = Face.BITE
		elif beat == Beat.CHEW:
			face = Face.CHEW_A if fmod(t, 0.8) < 0.45 else Face.CHEW_B
		elif beat == Beat.NOD:
			face = Face.NOD
		_cell(_bust, BUST_CELL, face, 3)
		var floor_y := _strip.position.y + 6.0 * z_pt
		var z := maxf(1.0, floorf(floor_y / 72.0))
		_bust.size = BUST_CELL * z
		var nod := 2.0 * z if beat == Beat.NOD and t > 0.3 and t < 0.6 else 0.0
		# the figure ends at row 73 of its cell: two rows of it stand behind the strip
		_bust.position = Vector2((screen.x - _bust.size.x) * 0.5, floor_y - 71.0 * z + nod).round()
	_weights.visible = beat >= Beat.WEIGH and beat <= Beat.SHOWN
	if _weights.visible:
		var grams: int = GRAMS.get(str(_spec.get("dish", "bun")), 400)
		var yours := grams + (CAM_GRAMS if bool(_spec.get("cam", false)) else 0)
		if beat == Beat.WEIGH and _lift() < CLEAR:
			yours += KEY_GRAMS
		_weights.text = "%s %d g   ·   %s %d g" % [_words("yours"), yours, _words("control_word"), grams]
		_weights.add_theme_color_override("font_color", Color("#8dff9a") if beat == Beat.WEIGH and _lift() >= CLEAR else UiKit.INK)
		_weights.reset_size()
		var at := _stage.position + Vector2(PLATE.x + 70.0, PLATE.y - 46.0) * k
		_weights.position = Vector2(clampf(at.x - _weights.size.x * 0.5, 8.0, screen.x - _weights.size.x - 8.0), at.y).round()
	var verdict := beat >= Beat.VERDICT
	_score_card.visible = verdict
	_stamp.visible = beat == Beat.VERDICT
	if verdict:
		var g := float(_spec.get("grade", 8.0))
		var rolling := beat == Beat.VERDICT and t < 0.9
		_score.text = ("%d,%d" % [5 + int(t * 14.0) * 7 % 5, int(t * 14.0) * 3 % 10]) if rolling \
				else str(_spec.get("grade_label", "%.1f" % g))
	if _stamp.visible:
		_stamp.pivot_offset = _stamp.size * 0.5
		var s := 1.0 + 0.6 * clampf(1.0 - t / 0.18, 0.0, 1.0)
		_stamp.scale = Vector2(s, s)
	var flashing := _skip_t > 0.0 or total < _back_skip_until
	_skip.modulate.a = 0.5 + 0.5 * sin(t * 20.0) if flashing else 1.0


## The table, the kebab on the scale and the helicopter key on its chain, drawn in art pixels.
func _draw_props() -> void:
	var ink := Color8(22, 24, 40)
	var at := PLATE
	_box(Rect2(at.x - 26, at.y + 10, 52, 5), Color("#8a5a3b"), ink)
	_box(Rect2(at.x - 22, at.y + 15, 4, FEET.y - at.y - 15), Color("#5f3d2b"), ink)
	_box(Rect2(at.x + 18, at.y + 15, 4, FEET.y - at.y - 15), Color("#5f3d2b"), ink)
	_box(Rect2(at.x - 16, at.y + 2, 32, 8), Color("#c9c2d8"), ink)
	_props.draw_rect(Rect2(at.x - 8, at.y + 4, 16, 4), Color("#1c2b22"))
	for i in 4:
		_props.draw_rect(Rect2(at.x - 6 + i * 4, at.y + 5, 2, 2), Color("#8dff9a"))
	_box(Rect2(at.x - 19, at.y - 1, 38, 3), Color("#e8e4f2"), ink)
	# the kebab in its paper, lying on the plate
	_box(Rect2(at.x - 17, at.y - 12, 24, 10), Color("#f4ead6"), ink)
	_box(Rect2(at.x + 7, at.y - 14, 10, 12), Color("#a85a32"), ink)
	_props.draw_rect(Rect2(at.x + 8, at.y - 14, 5, 3), Color("#6fae4a"))
	_props.draw_rect(Rect2(at.x + 13, at.y - 9, 3, 3), Color("#d8433c"))
	_props.draw_rect(Rect2(at.x - 11, at.y - 11, 3, 8), Color("#d8433c"))
	if beat != Beat.WEIGH and not (beat == Beat.WEIGHED and not _clean and t < 0.8):
		return
	var lift := _lift() if beat == Beat.WEIGH else 0.0
	var key := Vector2(at.x, at.y - 22 - lift).round()
	var hand := FEET - Vector2(BODY_CELL.x * 0.5, BODY_FOOT) + HAND
	_props.draw_line(hand, key + Vector2(-6, 0), ink, 1.0)
	_box(Rect2(key.x - 8, key.y - 4, 10, 10), Color("#ffd23f"), ink)
	_props.draw_rect(Rect2(key.x - 5, key.y - 1, 4, 4), ink)
	_box(Rect2(key.x + 2, key.y - 1, 16, 4), Color("#ffd23f"), ink)
	_box(Rect2(key.x + 12, key.y + 3, 3, 4), Color("#ffd23f"), ink)
	# the tag: a tiny helicopter
	_props.draw_rect(Rect2(key.x - 14, key.y + 8, 20, 2), ink)
	_props.draw_rect(Rect2(key.x - 5, key.y + 10, 2, 2), ink)
	_box(Rect2(key.x - 10, key.y + 12, 11, 7), Color("#3f7fd0"), ink)
	_props.draw_rect(Rect2(key.x - 8, key.y + 13, 4, 3), Color("#cfe6ff"))
	_box(Rect2(key.x + 1, key.y + 14, 7, 2), Color("#3f7fd0"), ink)


func _box(r: Rect2, fill: Color, ink: Color) -> void:
	_props.draw_rect(r.grow(1.0), ink)
	_props.draw_rect(r, fill)


## The words and the buttons, in points inside the safe area.
func _lay_out() -> void:
	if _layer == null or not inside:
		return
	var screen := _root.get_viewport_rect().size
	var at := ScreenPoints.measure(screen)
	var pt: float = at["pt"]
	z_pt = pt
	var safe: Rect2 = at["safe"]
	var gap := 10.0 * pt
	for pair: Array in [[_rec, 14.0], [_skip, UiKit.T_SUB], [_weights, 16.0], [_score_label, UiKit.T_SUB],
			[_score, 40.0], [_stamp, 56.0], [_who, UiKit.T_SUB], [_line, 18.0]]:
		var l := pair[0] as Label
		l.add_theme_font_size_override("font_size", roundi(float(pair[1]) * pt))
	for l: Label in [_rec, _skip, _weights, _stamp]:
		l.add_theme_color_override("font_outline_color", Color8(22, 24, 40))
		l.add_theme_constant_override("outline_size", roundi(4.0 * pt))
	_weights.add_theme_stylebox_override("normal", UiKit.card(pt, 6.0))
	_rec.text = "● " + _words("rec")
	_rec.add_theme_color_override("font_color", UiKit.GOLD)
	_rec.reset_size()
	_rec.position = safe.position + Vector2(gap, gap)
	_skip.text = _words("skip")
	_skip.reset_size()
	_skip.position = Vector2(safe.end.x - _skip.size.x - gap, safe.position.y + gap)
	_stamp.text = "MLASK!"
	_stamp.add_theme_color_override("font_color", UiKit.GOLD)
	_stamp.rotation = -0.12
	_stamp.reset_size()
	_stamp.position = Vector2(safe.position.x + safe.size.x * 0.2 - _stamp.size.x * 0.5, safe.position.y + safe.size.y * 0.3)
	var card := UiKit.card(pt, 8.0)
	_score_card.add_theme_stylebox_override("panel", card)
	_score_label.text = _words("your_delivery")
	_score.add_theme_color_override("font_color", UiKit.GOLD)
	_score.text = str(_spec.get("grade_label", ""))
	_score_card.reset_size()
	_score_card.position = Vector2(safe.end.x - _score_card.size.x - gap, safe.position.y + 44.0 * pt)
	var button := Vector2(190.0, 56.0) * pt
	for i in _buttons.size():
		var b := _buttons[i]
		var box := UiKit.card(pt, 6.0)
		box.bg_color = UiKit.GOLD
		b.add_theme_stylebox_override("panel", box)
		(b.get_child(0) as Label).add_theme_font_size_override("font_size", roundi(17.0 * pt))
		b.size = button
		var below := _buttons.size() - 1 - i if _actions.size() > 1 else 0
		b.position = Vector2(safe.end.x - button.x - gap, safe.end.y - gap - button.y - below * (button.y + gap))
	_choice_ring.add_theme_stylebox_override("panel", Gamepad.ring(pt))
	_show_pick()
	var strip := UiKit.card(pt, 8.0)
	strip.content_margin_left = 16.0 * pt
	strip.content_margin_right = 16.0 * pt
	_strip.add_theme_stylebox_override("panel", strip)
	var width := safe.size.x - button.x - gap * 3.0
	_line.custom_minimum_size.x = width - 32.0 * pt
	_strip.size = Vector2(width, 0.0)
	_strip.reset_size()
	_strip.position = Vector2(safe.position.x + gap, safe.end.y - gap - _strip.get_combined_minimum_size().y)


## Mark the selected action when the player navigates the choice with keys or a pad.
func _show_pick() -> void:
	_choice_ring.visible = _nav_actions and _actions.size() > 1
	if _choice_ring.visible:
		_choice_ring.position = _buttons[_picked].position
		_choice_ring.size = _buttons[_picked].size


# --- touch ----------------------------------------------------------------------------------------

## A finger or a click at `at` (screen px): a button, the held skip, or on a plain line the next one.
func _press(at: Vector2) -> void:
	if _skip.get_global_rect().grow(16.0 * z_pt).has_point(at):
		_skip_held = true
		return
	if t < TAP_S:
		return
	for i in _actions.size():
		if _buttons[i].get_global_rect().has_point(at):
			_sound("tick")
			_actions[i].call()
			return
	if _actions.size() == 1 and _actions[0] == _next and beat != Beat.DECLARE and beat != Beat.END:
		_next()


func _notification(what: int) -> void:
	if not inside:
		return
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		_skip_held = false
		_skip_t = 0.0
		_back_skip_until = -INF
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if total < _back_skip_until:
			_back_skip_until = -INF
			_skip_scene()
		else:
			_back_skip_until = total + 2.0


func _input(event: InputEvent) -> void:
	if not inside:
		return
	var vp := get_viewport()
	if event is InputEventScreenTouch:
		var e := event as InputEventScreenTouch
		if e.index == 0:
			if e.pressed:
				_nav_actions = false
				_show_pick()
				_press(e.position)
			else:
				_skip_held = false
		vp.set_input_as_handled()
	elif event is InputEventScreenDrag:
		vp.set_input_as_handled()
	elif event is InputEventKey or event is InputEventJoypadButton:
		if event.is_echo():
			return
		if event.is_pressed():
			_nav_actions = true
			if _actions.size() > 1:
				if event.is_action_pressed("ui_up") or event.is_action_pressed("ui_left"):
					_picked = maxi(0, _picked - 1)
				elif event.is_action_pressed("ui_down") or event.is_action_pressed("ui_right"):
					_picked = mini(_actions.size() - 1, _picked + 1)
			_show_pick()
		var key := event as InputEventKey
		var pad := event as InputEventJoypadButton
		if (key != null and key.keycode == KEY_ESCAPE) or (pad != null and pad.button_index == JOY_BUTTON_B):
			_skip_held = event.is_pressed()
		elif event.is_pressed() and t >= TAP_S and not _actions.is_empty() and ((key != null and key.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER])
				or (pad != null and pad.button_index == JOY_BUTTON_A)):
			_actions[_picked].call()
		vp.set_input_as_handled()
