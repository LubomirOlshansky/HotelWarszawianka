## Every menu screen of the 3D padel mode (title, choose venue, play match, difficulty, practice, settings,
## how to play, match introduction, pause, result, replay bar) as native Controls laid over the live
## 3D court that another script draws behind it. The look and the measurements follow F's reference
## game (BRIEF-menus.md, screens.json): logical px of an 844 x 390 phone (the "compact" layout) and of
## a 1440 x 810 window (the "big" layout, from 700 px of height). All text comes from
## dialogue.json group "padel3d" in the language `Lang` has chosen, one language at a time.
##
## How it works: widgets are small `W` controls drawn by one painter (`_paint`); they take no mouse
## events themselves. This node handles touch, mouse, wheel and drag in `_input` (so a real
## InputEventScreenTouch is enough), hit areas grow to 44 px (the drawing stays), keys and pad go
## through Godot's focus (focus ring, ui_accept, ui_cancel). A panel's body scrolls inside a clip;
## the header (title, close) stays. Nothing runs per frame while idle: panels open with a 0.18 s
## fade and rise (a Tween), the court behind is blurred by a screen-texture shader while a panel is
## open (a dark veil on Low and Medium).
extends Control

## A choice the player made. `what` is &"start" {mode, level, venue}, &"venue" {venue}, &"leave",
## &"camera", &"resume", &"quit_match", &"replay", &"highlight", &"last_point", &"rematch",
## &"to_title", &"skip_intro", &"replay_pause", &"replay_seek" {t}, &"replay_speed",
## &"replay_camera", &"replay_exit" or &"setting" {key, value}.
signal chosen(what: StringName, options: Dictionary)

const Icons := preload("res://scripts/padel3d/menu_icons.gd")
const Lang := preload("res://scripts/lang.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const WORDS_PATH: String = "res://data/dialogue.json"
const GROUP: String = "padel3d"
## The five pairs' own lines: how they play, and what they say after a match.
const PAIR_GROUP: String = "padel_pairs"
const Pairs := preload("res://scripts/padel_pairs.gd")
const READING_SIZE := 14

## The game's own kit (docs/design/ui-kit.md) in Costa's places and sizes: gold is the one main
## action and what is chosen, the cards are the game's dark violet, words on buttons in capitals.
const LIME: Color = UiKit.GOLD
const WHITE: Color = UiKit.INK
const INK: Color = UiKit.ON_GOLD
const MUTED: Color = UiKit.SUB
const SUB: Color = UiKit.SUB
const LABEL: Color = UiKit.SUB
const SEG_OFF: Color = UiKit.SUB
const CORAL: Color = UiKit.ALERT_TEXT
const PANEL: Color = Color(UiKit.CARD, 0.66)
const DARK_BTN: Color = Color(UiKit.RAISED, 0.86)
const DLG_BG: Color = UiKit.CARD
const CARD_BG: Color = Color(UiKit.RAISED, 0.62)
const SEL_BG: Color = UiKit.GOLD_TINT
const EDGE: Color = UiKit.EDGE
const RULE: Color = Color(1, 1, 1, 0.1)
const GHOST: Color = UiKit.DIM
const SELECT_BG: Color = UiKit.RAISED
const FADE_TIME: float = 0.18
## Dialog geometry in logical px (1 px = 1 pt for the kit's sizes): the header band, the side padding,
## the card width, the fixed foot for a card's actions, and the line heights of descriptions.
const HEAD_H: float = 56.0
const PAD_X: float = 20.0
const DLG_W: float = 560.0
const FOOT_H: float = 76.0
const CARD_LH: float = 18.0
const HELP_LH: float = 20.0
const CUP_H: float = 72.0
const MODAL: Array[StringName] = [&"venues", &"match", &"difficulty", &"practice", &"settings", &"help", &"pause", &"result"]
const DEFAULTS: Dictionary = {"move_assist": 1.0, "aim_assist": 1.0, "slow_start": false, "camera": &"follow",
	"guide": true, "sound": true, "voices": true, "haptics": true, "intro": true, "camera_fx": true}
const CAMERAS: Array[StringName] = [&"follow", &"broadcast", &"competitive"]
const VENUES: Array[StringName] = [&"deska", &"palety"]
const TITLE_LINES: Dictionary = {&"deska": ["WTS", "DESKA"], &"palety": ["PALETY", "PADEL"]}
const BLUR_SHADER: String = """shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float amount : hint_range(0.0, 1.0) = 1.0;
uniform float blur : hint_range(0.0, 6.0) = 2.6;
uniform vec4 tint : source_color = vec4(0.05, 0.035, 0.08, 0.5);
void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE * exp2(blur) * 0.6;
	vec3 c = textureLod(screen_tex, SCREEN_UV, blur).rgb * 0.36;
	c += textureLod(screen_tex, SCREEN_UV + vec2(px.x, 0.0), blur).rgb * 0.16;
	c += textureLod(screen_tex, SCREEN_UV - vec2(px.x, 0.0), blur).rgb * 0.16;
	c += textureLod(screen_tex, SCREEN_UV + vec2(0.0, px.y), blur).rgb * 0.16;
	c += textureLod(screen_tex, SCREEN_UV - vec2(0.0, px.y), blur).rgb * 0.16;
	COLOR = vec4(mix(c, tint.rgb, tint.a), amount);
}
"""

## Overrides the automatic UI scale when above 0 (the check uses 1.0).
## The player has tapped "Leave match" once on this pause.
var _sure := false
var ui_scale: float = 0.0
## True on a phone or tablet: the UI scale follows the height (390 logical px high).
var touch_ui: bool = DisplayServer.is_touchscreen_available()

# Parse the small padel group when the threaded match script loads the menu.
static var _words: Dictionary = _load_words()

var _info: Dictionary = {}
var _venue: StringName = &"deska"
var _fixed: bool = false
var _quality: int = 2
var _best_target: int = 0
var _streak: int = 0
var _cfg: Dictionary = DEFAULTS.duplicate()
var _match_mode: StringName = &"cup"
## Where the cup stands (padel_pairs.gd `after`): {"round", "titles"}.
var _cup: Dictionary = {}
var _prac_mode: StringName = &"practice"
var _level: int = 0
var _help_tab: int = 0
var _analysis_open: bool = false
var _screen: StringName = &"none"
var _data: Dictionary = {}
var _stack: Array[StringName] = []
var _safe: Rect2 = Rect2()
var _u: float = 1.0
var _view: Vector2 = Vector2(844.0, 390.0)
var _big: bool = false
var _s: float = 1.0
var _k: float = 1.0
var _kbd: bool = not DisplayServer.is_touchscreen_available()
var _fonts: Dictionary = {}
var _sb: StyleBoxFlat = StyleBoxFlat.new()
var _ui: Control
var _veil: ColorRect
var _veil_mat: ShaderMaterial
var _clip: Control
var _content: Control
var _wlist: Array[W] = []
var _named: Dictionary = {}
var _dlg: Rect2 = Rect2()
var _clip_l: Rect2 = Rect2()
var _body_off: float = 0.0
var _scroll: float = 0.0
var _scroll_max: float = 0.0
var _scrollbar: W
var _press: Dictionary = {}
var _tween: Tween
var _rep_t: float = 0.0
var _rep_sec: float = 0.0
var _rep_playing: bool = true
var _rep_speed: float = 1.0
var _rep_w: Dictionary = {}
var _valtxt: Dictionary = {}
var _quiet: bool = false
var _focus_id: StringName = &""
## Height of the open dialog's fixed foot (0 when it has none).
var _foot_h: float = 0.0


## One drawn control. It takes no mouse events (the menu does the hit testing); it only holds focus
## for keys and pad and says so with a ring.
class W extends Control:
	signal activated
	signal nudged(dir: int)
	var kind: StringName = &""
	var id: StringName = &""
	var text: String = ""
	var sub: String = ""
	var lines: PackedStringArray = PackedStringArray()
	var fs: float = 14.0
	var weight: int = 650
	var ls: float = 0.0
	var col: Color = Color.WHITE
	var align: int = 0
	var lh: float = 0.0
	var rad: float = 12.0
	var on: bool = false
	var down: bool = false
	var val: float = 0.0
	var icon: StringName = &""
	var tag: Variant = null
	var body: bool = false
	var enabled: bool = true
	var nudge: bool = false
	var painter: Callable = Callable()

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		focus_mode = Control.FOCUS_NONE

	func _draw() -> void:
		if painter.is_valid():
			painter.call(self)

	func _notification(what: int) -> void:
		if what == NOTIFICATION_FOCUS_ENTER or what == NOTIFICATION_FOCUS_EXIT:
			queue_redraw()

	func _gui_input(event: InputEvent) -> void:
		if event.is_action_pressed(&"ui_accept") and not event.is_echo():
			activated.emit()
			accept_event()
		elif nudge and event.is_action_pressed(&"ui_left", true):
			nudged.emit(-1)
			accept_event()
		elif nudge and event.is_action_pressed(&"ui_right", true):
			nudged.emit(1)
			accept_event()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	UiKit.warm_fonts(self, UiKit.FONT_FILES.keys())
	_sb.anti_aliasing = true
	_sb.anti_aliasing_size = 0.6
	_ui = Control.new()
	_ui.oversampling_with_scale = CanvasItem.OVERSAMPLING_WITH_SCALE_ENABLED
	_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_veil = ColorRect.new()
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_veil.visible = false
	add_child(_veil)
	add_child(_ui)
	set_process(false)
	visible = false
	resized.connect(_relayout)


# --- public API --------------------------------------------------------------------------------

## Hands in the venue and settings: venue, fixed_venue, settings (the keys of DEFAULTS), quality,
## best_target, streak, and the initial level selection when provided.
func setup(info: Dictionary) -> void:
	_info = info
	_venue = StringName(str(info.get("venue", _venue)))
	_fixed = bool(info.get("fixed_venue", _fixed))
	_quality = int(info.get("quality", _quality))
	_best_target = int(info.get("best_target", _best_target))
	_streak = int(info.get("streak", _streak))
	_level = int(info.get("preferred_level", _level))
	_cup = info.get("cup", _cup)
	var st: Variant = info.get("settings", null)
	if st is Dictionary:
		for key: Variant in (st as Dictionary):
			_cfg[key] = (st as Dictionary)[key]
	if _screen != &"none":
		_relayout()


## Shows a screen (&"title" &"venues" &"match" &"difficulty" &"practice" &"settings" &"help" &"intro" &"pause"
## &"result" &"replay" or &"none") and forgets where the player came from.
func show_screen(name: StringName, data: Dictionary = {}) -> void:
	_stack.clear()
	_goto(name, data)


## The screen on show.
func screen() -> StringName:
	return _screen


## The notch and home-bar free area in screen px; an empty rect means the whole control.
func set_safe_area(rect: Rect2) -> void:
	_safe = rect
	if _screen != &"none":
		_relayout()


## One level up (Esc, Android back, pad B). False when there is nothing to close.
func back() -> bool:
	match _screen:
		&"none", &"title":
			return false
		&"difficulty":
			chosen.emit(&"leave", {})
		&"pause":
			chosen.emit(&"resume", {})
		&"result":
			chosen.emit(&"to_title", {})
		&"intro":
			chosen.emit(&"skip_intro", {})
		&"replay":
			chosen.emit(&"replay_exit", {})
		_:
			if _stack.is_empty():
				_goto(&"none")
			else:
				_goto(_stack.pop_back(), _data, false)
	return true


## The replay bar's state: position 0..1, seconds shown, playing, speed.
func set_replay(t: float, seconds: float, playing: bool, speed: float) -> void:
	_rep_t = clampf(t, 0.0, 1.0)
	_rep_sec = seconds
	_rep_playing = playing
	_rep_speed = speed
	for w: Variant in _rep_w.values():
		if is_instance_valid(w):
			(w as W).queue_redraw()


## The drawn rect of every visible button in screen px (a body button may sit out of view until the
## panel scrolls), by name, for tests and for whoever lays things around the menus.
func layout() -> Dictionary:
	var out: Dictionary = {}
	for w: W in _wlist:
		if w.id != &"" and w.focus_mode == Control.FOCUS_ALL and w.is_visible_in_tree():
			var g: Transform2D = w.get_global_transform()
			out[w.id] = Rect2(g.origin, w.size * _u)
	return out


## The same buttons' touch areas (grown to 44 px), in screen px.
func hit_rects() -> Dictionary:
	var out: Dictionary = {}
	for w: W in _wlist:
		if w.id != &"" and w.focus_mode == Control.FOCUS_ALL and w.is_visible_in_tree():
			var r: Rect2 = _hit_l(w)
			var o: Vector2 = _ui.get_global_transform().origin
			out[w.id] = Rect2(o + r.position * _u, r.size * _u)
	return out


## The visible window of a scrolling panel in screen px (empty when the panel does not scroll).
func clip_rect() -> Rect2:
	if _clip == null or not _clip.is_inside_tree():
		return Rect2()
	var g: Transform2D = _clip.get_global_transform()
	return Rect2(g.origin, _clip.size * _u)


## How far the panel can scroll, in logical px.
func scroll_max() -> float:
	return _scroll_max


## Scrolls the panel to `y` logical px (clamped).
func scroll_to(y: float) -> void:
	_set_scroll(y)


## Scrolls so the named button is inside the panel's window.
func reveal(id: StringName) -> void:
	var w: Variant = _named.get(id, null)
	if w != null and is_instance_valid(w):
		_reveal(w as W)


## The words of a key in the language on show (also for the host's own captions).
func words(key: String, repl: Dictionary = {}) -> String:
	return _w(key, repl)


# --- words -------------------------------------------------------------------------------------

static func _load_words() -> Dictionary:
	var words := {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(WORDS_PATH))
	if d is Dictionary:
		for l: Variant in ((d as Dictionary).get(GROUP, []) as Array) + ((d as Dictionary).get(PAIR_GROUP, []) as Array):
			if l is Array and (l as Array).size() >= 3 and (l as Array)[2] is Dictionary:
				var k: String = str(((l as Array)[2] as Dictionary).get("only", ""))
				if not words.has(k):
					words[k] = []
				(words[k] as Array).append([str((l as Array)[0]), str((l as Array)[1])])
	return words


func _w(key: String, repl: Dictionary = {}, index: int = 0) -> String:
	var row: Array = _words.get(key, [])
	if row.is_empty():
		return key
	var pair: Array = row[mini(index, row.size() - 1)]
	var out: String = Lang.pick(str(pair[0]), str(pair[1]))
	for k: Variant in repl:
		out = out.replace("{%s}" % str(k), str(repl[k]))
	return out


## The two names of a pair (padel_pairs.gd), "Pani Halina / Pan Heniek".
static func pair_names(pair: Dictionary) -> String:
	return "%s / %s" % (pair["names"] as Array)


## "{n} uderzenie / uderzenia / uderzeń" (Polish plural rule) or "{n} shot(s)".
func _shots(n: int) -> String:
	var idx: int = 1
	if Lang.is_en():
		idx = 0 if n == 1 else 1
	elif n == 1:
		idx = 0
	elif n % 10 >= 2 and n % 10 <= 4 and not (n % 100 >= 12 and n % 100 <= 14):
		idx = 1
	else:
		idx = 2
	return _w("shots", {"n": n}, idx)


func _num(v: float, decimals: int = 1) -> String:
	var s: String = String.num(v, decimals)
	return s.replace(".", ",") if not Lang.is_en() else s


func _level_name() -> String:
	return _w("lvl%d" % clampi(_level, 0, 2))


func _venue_name(v: StringName) -> String:
	return _w("venue_%s" % String(v))


# --- fonts and text ----------------------------------------------------------------------------

func _font(weight: int, spacing: float, size: float = 14.0) -> Font:
	var key: int = weight * 100000 + roundi(spacing * 100.0) + 50000
	if _fonts.has(key):
		return _fonts[key]
	var fv := FontVariation.new()
	fv.base_font = UiKit.font_for(weight)
	fv.spacing_glyph = roundi(spacing)
	_fonts[key] = fv
	return fv


## Width of `text` at `size` px (letter spacing `ls` in em).
func _tw(text: String, size: float, weight: int, ls: float = 0.0) -> float:
	if text.is_empty():
		return 0.0
	return _font(weight, ls * size, size).get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(size)).x


func _fit_text_size(text: String, size: float, weight: int, ls: float, maxw: float) -> int:
	var fs := maxi(READING_SIZE, roundi(size))
	if maxw > 0.0:
		while fs > READING_SIZE and _tw(text, fs, weight, ls) > maxw:
			fs -= 1
	return fs


## Draws one line with its em box centred on `cy`. align 0 = `x` is the left edge, 1 = the centre,
## 2 = the right edge. Shrinks to `maxw` when given. Returns the width drawn.
func _put(ci: CanvasItem, text: String, x: float, cy: float, size: float, weight: int, col: Color,
		align: int = 0, ls: float = 0.0, maxw: float = -1.0) -> float:
	if text.is_empty():
		return 0.0
	var fs := _fit_text_size(text, size, weight, ls, maxw)
	var width := _tw(text, fs, weight, ls)
	var left: float = x
	if align == 1:
		left = x - width * 0.5
	elif align == 2:
		left = x - width
	var f: Font = _font(weight, ls * fs, fs)
	ci.draw_string(f, Vector2(left, cy + 0.3635 * fs), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
	return width


## Greedy word wrap of `text` into lines no wider than `maxw`.
func _wrap(text: String, size: float, weight: int, maxw: float, ls: float = 0.0) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var cur: String = ""
	for word: String in text.split(" ", false):
		var trial: String = word if cur.is_empty() else cur + " " + word
		if cur.is_empty() or _tw(trial, size, weight, ls) <= maxw:
			cur = trial
		else:
			out.append(cur)
			cur = word
	if not cur.is_empty():
		out.append(cur)
	return out


func _rr(ci: CanvasItem, r: Rect2, fill: Color, radius: float, border: Color = Color(0, 0, 0, 0), bw: int = 0) -> void:
	_sb.bg_color = fill
	_sb.draw_center = fill.a > 0.0
	_sb.border_color = border
	_sb.set_border_width_all(bw)
	_sb.set_corner_radius_all(roundi(radius))
	ci.draw_style_box(_sb, r)


func _ring(w: W, radius: float, pad: float = 3.0) -> void:
	if w.has_focus() and _kbd:
		_rr(w, Rect2(Vector2(-pad, -pad), w.size + Vector2(pad, pad) * 2.0), Color(0, 0, 0, 0), radius + pad,
				UiKit.GOLD, 2)


# --- layout ------------------------------------------------------------------------------------

func _auto_scale(px: Vector2) -> float:
	if ui_scale > 0.0:
		return ui_scale
	if touch_ui:
		return maxf(px.y / 390.0, 0.85)
	return maxf(px.y / 810.0, 1.0)


func _relayout() -> void:
	if _screen == &"none":
		return
	_remember_focus()
	_build(false)
	_restore_focus()


func _compute() -> void:
	var px: Vector2 = size if size.x > 1.0 else Vector2(844.0, 390.0)
	_u = _auto_scale(px)
	_view = px / _u
	_ui.scale = Vector2(_u, _u)
	_ui.size = _view
	_ui.position = Vector2.ZERO
	_big = _view.y >= 700.0
	_s = clampf(_view.y / 390.0, 0.9, 1.45)
	_k = clampf(minf(_view.y / 810.0, _view.x / 1440.0 * 1.3), 0.6, 2.0)
	_veil.size = px
	_veil.position = Vector2.ZERO


func _safe_l() -> Rect2:
	if _safe.size.x > 0.0:
		return Rect2(_safe.position / _u, _safe.size / _u)
	return Rect2(Vector2.ZERO, _view)


func _pd(c: float, r: float) -> float:
	return r if _big else c


func _vk(c: float, r: float) -> float:
	return r * _k if _big else c


# --- building ----------------------------------------------------------------------------------

func _clear() -> void:
	for ch: Node in _ui.get_children():
		_ui.remove_child(ch)
		ch.queue_free()
	_wlist.clear()
	_named.clear()
	_rep_w.clear()
	_valtxt.clear()
	_press.clear()
	_clip = null
	_content = null
	_scrollbar = null
	_scroll_max = 0.0


func _goto(name: StringName, data: Dictionary = {}, push: bool = false) -> void:
	if name == &"none":
		_stack.clear()
	var same: bool = name == _screen
	_screen = name
	_data = data
	if not same:
		_scroll = 0.0
	_build(true)
	_first_focus()


func _open(name: StringName) -> void:
	_stack.append(_screen)
	_screen = name
	_scroll = 0.0
	_build(true)
	_first_focus()


func _build(fade: bool) -> void:
	_clear()
	_compute()
	if _screen == &"none":
		visible = false
		_veil.visible = false
		return
	visible = true
	var modal: bool = MODAL.has(_screen)
	_veil.visible = modal
	if modal:
		_setup_veil()
	match _screen:
		&"title":
			_build_title()
		&"venues":
			_build_venues()
		&"match", &"practice":
			_build_play(_screen == &"practice")
		&"difficulty":
			_build_difficulty()
		&"settings":
			_build_settings()
		&"help":
			_build_help()
		&"pause":
			_build_pause()
		&"result":
			_build_result()
		&"intro":
			_build_intro()
		&"replay":
			_build_replay()
	if fade:
		_fade_in(modal)


func _setup_veil() -> void:
	if _quality <= 1:
		_veil.material = null
		_veil.color = Color(0.02, 0.05, 0.08, 0.64)
		return
	if _veil_mat == null:
		var sh := Shader.new()
		sh.code = BLUR_SHADER
		_veil_mat = ShaderMaterial.new()
		_veil_mat.shader = sh
	_veil.material = _veil_mat
	_veil.color = Color.WHITE


func _fade_in(modal: bool) -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	if not is_inside_tree():
		return
	_ui.modulate.a = 0.0
	_ui.position = Vector2(0.0, 9.0 * _u)
	_tween = create_tween()
	_tween.set_parallel(true)
	_tween.set_trans(Tween.TRANS_QUAD)
	_tween.set_ease(Tween.EASE_OUT)
	_tween.tween_property(_ui, "modulate:a", 1.0, FADE_TIME)
	_tween.tween_property(_ui, "position:y", 0.0, FADE_TIME)
	if modal:
		if _veil.material == _veil_mat and _veil_mat != null:
			_veil_mat.set_shader_parameter("amount", 0.0)
			_tween.tween_method(func(v: float) -> void: _veil_mat.set_shader_parameter("amount", v), 0.0, 1.0, FADE_TIME)
		else:
			_veil.modulate.a = 0.0
			_tween.tween_property(_veil, "modulate:a", 1.0, FADE_TIME)
	else:
		_veil.modulate.a = 1.0


## Makes a widget. `parent` null puts it on the screen layer, otherwise into the scrolling body.
func _mk(kind: StringName, id: StringName, rect: Rect2, body: bool = false, focus: bool = false) -> W:
	var w := W.new()
	w.kind = kind
	w.id = id
	w.body = body
	w.position = rect.position
	w.size = rect.size
	w.painter = _paint
	if focus:
		w.focus_mode = Control.FOCUS_ALL
		w.activated.connect(_act.bind(w))
		w.focus_entered.connect(_reveal.bind(w))
	(_content if body else _ui).add_child(w)
	_wlist.append(w)
	if id != &"":
		_named[id] = w
	return w


func _txt(parent_body: bool, text: String, x: float, cy: float, size: float, weight: int, col: Color,
		align: int = 0, ls: float = 0.0, maxw: float = -1.0, id: StringName = &"") -> W:
	var wd: float = maxw if maxw > 0.0 else _tw(text, size, weight, ls) + 2.0
	var left: float = x
	if align == 1:
		left = x - wd * 0.5
	elif align == 2:
		left = x - wd
	var w: W = _mk(&"text", id, Rect2(left, cy - size * 0.7, wd, size * 1.4), parent_body)
	w.text = text
	w.fs = size
	w.weight = weight
	w.col = col
	w.ls = ls
	w.align = 0
	return w


func _first_focus() -> void:
	var want: StringName = &""
	match _screen:
		&"title":
			want = &"match"
		&"venues":
			want = StringName(String(_venue))
		&"match", &"difficulty", &"practice":
			want = &"start"
		&"settings":
			want = &"move"
		&"help":
			want = StringName("tab%d" % _help_tab)
		&"pause":
			want = &"resume"
		&"result":
			want = &"to_title" if bool(_data.get("story", false)) else &"rematch"
		&"intro":
			want = &"skip"
		&"replay":
			want = &"freeze"
	var w: Variant = _named.get(want, null)
	if w != null and is_instance_valid(w) and is_inside_tree():
		_quiet = true
		(w as W).grab_focus()
		_quiet = false


func _remember_focus() -> void:
	_focus_id = &""
	var f: Control = get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	if f is W and _named.get((f as W).id, null) == f:
		_focus_id = (f as W).id


func _restore_focus() -> void:
	var w: Variant = _named.get(_focus_id, null)
	if w != null and is_instance_valid(w) and is_inside_tree():
		_quiet = true
		(w as W).grab_focus()
		_quiet = false


# --- dialog frame ------------------------------------------------------------------------------

## Opens the dialog frame: the kit's sheet (or, for a reward, its ticket), the title, the round close
## button and the clipped scrolling body. Returns the inner width. `content_h` is the height of the
## whole dialog from its top to its bottom edge when nothing scrolls, the fixed foot included.
## `foot_h` is a strip at the bottom that never scrolls (the actions of a card: Start, Done, the
## result's buttons); the body scrolls above it.
func _frame(title: String, dw: float, content_h: float, close_id: StringName = &"back", foot_h: float = 0.0,
		ticket: bool = false) -> float:
	var sf: Rect2 = _safe_l()
	var width: float = minf(dw, sf.size.x - 24.0)
	var avail: float = sf.size.y - 16.0
	var dh: float = content_h if content_h <= avail else avail
	var x: float = sf.position.x + (sf.size.x - width) * 0.5
	var y: float = maxf(sf.position.y + 8.0, sf.position.y + (sf.size.y - dh) * 0.5)
	_dlg = Rect2(x, y, width, dh)
	_foot_h = foot_h
	_body_off = HEAD_H
	var bg: W = _mk(&"dialog", &"", _dlg)
	bg.val = foot_h
	bg.on = ticket
	var clip_h: float = dh - _body_off - foot_h
	_clip = Control.new()
	_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clip.clip_contents = true
	_clip.position = Vector2(x, y + _body_off)
	_clip.size = Vector2(width, clip_h)
	_ui.add_child(_clip)
	_content = Control.new()
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.size = Vector2(width, content_h)
	_clip.add_child(_content)
	_scroll_max = maxf(0.0, content_h - dh)
	_scroll = clampf(_scroll, 0.0, _scroll_max)
	_content.position = Vector2(0.0, -_body_off - _scroll)
	_clip_l = Rect2(_clip.position, _clip.size)
	var tw: W = _mk(&"title", &"", Rect2(x + PAD_X, y + 6.0, width - PAD_X - 12.0 - 44.0 - 8.0, 44.0))
	tw.text = title
	tw.fs = UiKit.T_SCREEN
	var cb: W = _mk(&"circle", close_id, Rect2(x + width - 12.0 - 44.0, y + 6.0, 44.0, 44.0), false, true)
	cb.icon = &"close"
	cb.col = UiKit.FACE
	if _scroll_max > 0.0:
		_scrollbar = _mk(&"scrollbar", &"", Rect2(x + width - 6.0, y + _body_off + 4.0, 3.0, clip_h - 8.0))
	return width - PAD_X * 2.0


## A body widget at dialog-relative coordinates.
func _bw(kind: StringName, id: StringName, rect: Rect2, focus: bool = false) -> W:
	return _mk(kind, id, rect, true, focus)


## A button. A body button sits at dialog-relative coordinates; a `foot` button at x from the dialog's
## left edge and y from the top of the foot strip (it never scrolls).
func _btn(kind: StringName, id: StringName, text: String, rect: Rect2, icon: StringName = &"", foot: bool = false) -> W:
	var w: W
	if foot:
		w = _mk(kind, id, Rect2(_dlg.position.x + rect.position.x, _dlg.end.y - _foot_h + rect.position.y,
				rect.size.x, rect.size.y), false, true)
	else:
		w = _bw(kind, id, rect, true)
	# The kit writes what a button does in capitals.
	w.text = text.to_upper()
	w.icon = icon
	w.fs = UiKit.T_META
	w.rad = rect.size.y * 0.5
	return w


## Small caps over a group ("MIEJSCE", "POZIOM"): T_LABEL, tracked, SUB.
func _label(text: String, x: float, cy: float, maxw: float = -1.0) -> W:
	var wd: float = maxw if maxw > 0.0 else _cap_w(text, UiKit.T_LABEL, 700, UiKit.TRACKING) + 2.0
	var w: W = _mk(&"caps", &"", Rect2(x, cy - 10.0, wd, 20.0), true)
	w.text = text
	w.fs = UiKit.T_LABEL
	w.col = UiKit.SUB
	return w


## Width of `text` in capitals with the kit's tracking, at `size` px.
func _cap_w(text: String, size: float, weight: int, track: float) -> float:
	if text.is_empty():
		return 0.0
	return UiKit.caps_font(weight, track, 1.0).get_string_size(text.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(size)).x


## Draws `text` in capitals with the kit's tracking (`UiKit.caps_font`), em box centred on `cy`;
## shrinks to `maxw` when given. align 0 = `x` is the left edge, 1 = centre, 2 = right edge.
func _cap(ci: CanvasItem, text: String, x: float, cy: float, size: float, weight: int, col: Color,
		align: int = 0, track: float = UiKit.BUTTON_TRACKING, maxw: float = -1.0) -> float:
	if text.is_empty():
		return 0.0
	var up: String = text.to_upper()
	# T_LABEL is reserved for short uppercase metadata. Button actions keep T_META (14).
	var minimum := mini(READING_SIZE, roundi(size))
	var fs := roundi(size)
	var f := UiKit.caps_font(weight, track, 1.0)
	var width := _cap_w(up, fs, weight, track)
	if maxw > 0.0:
		while fs > minimum and width > maxw:
			fs -= 1
			width = _cap_w(up, fs, weight, track)
	var left: float = x
	if align == 1:
		left = x - width * 0.5
	elif align == 2:
		left = x - width
	ci.draw_string(f, Vector2(left, cy + 0.3635 * fs), up, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
	return width


## Width a pill button needs for `text` (capitals) with an icon at the left and `extra` px after the words.
func _pill_w(text: String, icon: bool, extra: float = 0.0) -> float:
	return 16.0 + (28.0 if icon else 0.0) + _cap_w(text, UiKit.T_META, 700, UiKit.BUTTON_TRACKING) + extra + 16.0


# --- title -------------------------------------------------------------------------------------

## The title's words stand on a shade from the left and from the bottom edge.
func _shade(from: Vector2, to: Vector2, alpha: float) -> void:
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(UiKit.CARD, alpha), Color(UiKit.CARD, 0.0)])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill_from = from
	t.fill_to = to
	t.width = 64
	t.height = 64
	var r := TextureRect.new()
	r.texture = t
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.size = _view
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(r)


func _build_title() -> void:
	_shade(Vector2(0.0, 0.0), Vector2(0.62, 0.0), 0.78)
	_shade(Vector2(0.0, 1.0), Vector2(0.0, 0.55), 0.6)
	_shade(Vector2(0.0, 0.0), Vector2(0.0, 0.3), 0.35)
	var sf: Rect2 = _safe_l()
	var mx0: float = 73.4 * _k if _big else 0.058 * _view.x
	var my0: float = 37.8 * _k if _big else 0.0495 * _view.y
	var mx: float = maxf(mx0, sf.position.x + 16.0)
	var redge: float = minf(_view.x - mx0, sf.end.x - 16.0)
	var my: float = maxf(my0, sf.position.y + 10.0)
	var s: float = _s
	var k: float = _k
	var big: bool = _big
	# Every chip is a kit pill at least HIT_MIN high; the compact layout lifts the logo and the buttons
	# to give the taller buttons their room.
	var btn: float = UiKit.HIT_MIN
	var gap: float = 8.0
	var up: float = 0.0 if big else 12.0 * s
	# Venue button with the round badge: city on top, club under it.
	var club: String = _w("club_%s" % String(_venue))
	var city: String = _w("city")
	var tx: float = 50.0
	var vw: float = tx + maxf(_tw(city, UiKit.T_NAME, 600), _cap_w(club, UiKit.T_LABEL, 700, UiKit.TRACKING)) + (16.0 if _fixed else 40.0)
	var v: W = _mk(&"venues", &"venues", Rect2(mx, my, vw, btn), false, not _fixed)
	v.enabled = not _fixed
	v.fs = UiKit.T_NAME
	v.text = city
	v.sub = club
	v.lh = tx
	v.on = _fixed
	# Sound and settings circles on the right (the third slot, full screen, stays empty).
	var ty: float = my
	var slot: float = redge - btn
	var set_b: W = _mk(&"circle", &"settings", Rect2(slot - gap - btn, ty, btn, btn), false, true)
	set_b.icon = &"gear"
	set_b.col = UiKit.NIGHT_CARD
	var snd: W = _mk(&"circle", &"sound", Rect2(slot - gap - btn - gap - btn, ty, btn, btn), false, true)
	snd.icon = &"sound_on" if bool(_cfg.get("sound", true)) else &"sound_off"
	snd.col = UiKit.NIGHT_CARD
	# The big slanted two-line name (the logo keeps its cut).
	var h1: W = _mk(&"h1", &"", Rect2(mx - _vk(1.6, 2.7), _vk(91.5 * s, 216.8) - up, _vk(253.9 * s, 476.3), _vk(112.3 * s, 210.6)))
	h1.tag = TITLE_LINES.get(_venue, TITLE_LINES[&"deska"])
	h1.fs = _vk(s, k)
	var pw: float = _vk(273.0 * s, 417.3)
	var ph: float = maxf(UiKit.PRIMARY_H, _vk(42.9 * s, 67.6))
	var py: float = _vk(219.4 * s, 470.4) - up
	var play: W = _mk(&"primary", &"match", Rect2(mx, py, pw, ph), false, true)
	play.text = (_w("play")).to_upper()
	play.icon = &"arrow"
	play.fs = _vk(16.0, 22.0)
	play.rad = ph * 0.5
	play.align = 0
	var bh: float = maxf(UiKit.HIT_MIN, _vk(37.0 * s, 55.5))
	var by: float = maxf(py + ph + gap, _vk(0.0, 549.0))
	var lt: String = _w("leave").to_upper()
	var pt: String = _w("practice").to_upper()
	var lw: float = maxf(_pill_w(lt, true), _vk(0.0, 203.1))
	var pw2: float = maxf(_pill_w(pt, true), _vk(0.0, 203.1))
	var lv: W = _mk(&"dark", &"leave", Rect2(mx, by, lw, bh), false, true)
	lv.text = lt
	lv.icon = &"pin"
	lv.fs = _vk(UiKit.T_META, 17.0)
	lv.rad = bh * 0.5
	var pr: W = _mk(&"dark", &"practice", Rect2(mx + lw + gap, by, pw2, bh), false, true)
	pr.text = pt
	pr.icon = &"target"
	pr.fs = lv.fs
	pr.rad = bh * 0.5
	# How to play bottom left, camera view bottom right.
	var ht: String = _w("howto").to_upper()
	var hh: float = maxf(UiKit.HIT_MIN, _vk(31.0, 45.0))
	var hw: float = maxf(_pill_w(ht, true), _vk(0.0, 111.9))
	var hy: float = _view.y - my - hh if not big else minf(727.8 * k, _view.y - my - hh)
	var hb: W = _mk(&"textbtn", &"help", Rect2(mx, hy, hw, hh), false, true)
	hb.text = ht
	hb.icon = &"gamepad"
	hb.fs = UiKit.T_META
	hb.rad = hh * 0.5
	var view_name: String = str(_data.get("view", ""))
	if view_name.is_empty():
		view_name = _w("view")
	view_name = view_name.to_upper()
	var aw: float = _pill_w(view_name, true, 22.0)
	var ah: float = maxf(UiKit.HIT_MIN, _vk(29.8, 41.2))
	var ay: float = _view.y - my - ah if not big else minf(729.7 * k, _view.y - my - ah)
	var an: W = _mk(&"pill", &"camera", Rect2(redge - aw, ay, aw, ah), false, true)
	an.text = view_name
	an.icon = &"camera"
	an.fs = UiKit.T_META
	an.rad = ah * 0.5


# --- venues ------------------------------------------------------------------------------------

func _build_venues() -> void:
	var vw: float = minf(740.0, _safe_l().size.x - 24.0)
	var iw: float = vw - PAD_X * 2.0
	var gap: float = 12.0
	var cw: float = (iw - gap) * 0.5
	var chh: float = 112.0
	_frame(_w("choose_venue"), vw, HEAD_H + chh + PAD_X)
	for i: int in VENUES.size():
		var v: StringName = VENUES[i]
		var c: W = _bw(&"vcard", v, Rect2(PAD_X + float(i) * (cw + gap), HEAD_H, cw, chh), not _fixed or v == _venue)
		c.on = v == _venue
		c.enabled = not _fixed
		c.tag = v


# --- play match and practice --------------------------------------------------------------------

## Kuba's first-to-two, using the same level controls and fixed action footer as a walk-in match.
func _build_difficulty() -> void:
	const WIDTH: float = 460.0
	var iw: float = minf(WIDTH, _safe_l().size.x - 24.0) - PAD_X * 2.0
	var desc: PackedStringArray = _wrap(_w("lvl%d_d" % _level), UiKit.T_META, 500, iw)
	_frame(_w("story_match"), WIDTH, 196.0 + CARD_LH * desc.size() + FOOT_H, &"back", FOOT_H)
	_txt(true, "%s · %s" % [_data.get("us", ""), _data.get("them", "")], PAD_X, 70.0,
		UiKit.T_NAME, 600, UiKit.INK, 0, 0.0, iw)
	_txt(true, _w("story_golden_rule"), PAD_X, 93.0, UiKit.T_META, 500, UiKit.SUB)
	_label(_w("difficulty").to_upper(), PAD_X, 119.0)
	_segments(PAD_X, 132.0, iw, [_w("lvl0"), _w("lvl1"), _w("lvl2")], _level, "lvl")
	for i: int in desc.size():
		_txt(true, desc[i], PAD_X, 198.0 + CARD_LH * i, UiKit.T_META, 500, UiKit.SUB)
	_btn(&"primary", &"start", _w("start_match"), Rect2(PAD_X, 12.0, iw, UiKit.PRIMARY_H), &"arrow", true).align = 1


func _build_play(practice: bool) -> void:
	var width: float = minf(DLG_W, _safe_l().size.x - 24.0)
	var iw: float = width - PAD_X * 2.0
	var keys: Array[StringName] = [&"quick", &"tiebreak", &"full"]
	if practice:
		keys = [&"practice", &"target", &"training"]
	var subs: Array[String] = []
	var titles: Array[String] = []
	if practice:
		titles = [_w("machine"), _w("target"), _w("training")]
		subs = [_w("machine_d"), _w("target_d", {"best": _best_target}), _w("training_d")]
	else:
		titles = [_w("quick"), _w("tiebreak"), _w("full")]
		subs = [_w("quick_d"), _w("tiebreak_d"), _w("full_d")]
	var cur: StringName = _prac_mode if practice else _match_mode
	# Three cards side by side; the tallest description sets their height.
	var gap: float = 8.0
	var cw: float = (iw - gap * 2.0) / 3.0
	var sub_lines: Array[PackedStringArray] = []
	var most: int = 1
	for i: int in 3:
		var lines: PackedStringArray = _wrap(subs[i], UiKit.T_META, 500, cw - 24.0)
		sub_lines.append(lines)
		most = maxi(most, lines.size())
	var card_h: float = 36.0 + CARD_LH * float(most) + 12.0
	var row_y: float = HEAD_H
	# The cup is the first thing on offer. A court you walked into can't be changed, so its row makes room.
	var venue_row: bool = practice or not _fixed
	var cup_y: float = row_y + (52.0 + 8.0 if venue_row else 0.0)
	var card_y: float = cup_y + (0.0 if practice else CUP_H + 8.0)
	var lab_y: float = card_y + card_h + 16.0
	var seg_y: float = lab_y + 12.0
	var body_end: float = seg_y + 52.0 + 8.0
	_frame(_w("practice" if practice else "play"), DLG_W, body_end + FOOT_H, &"back", FOOT_H)
	# Venue row.
	if venue_row:
		var vr: W = _bw(&"vrow", &"venue", Rect2(PAD_X, row_y, iw, 52.0), not _fixed)
		vr.tag = _venue
		vr.enabled = not _fixed
		vr.text = _venue_name(_venue)
		vr.sub = _w("venue")
	if not practice:
		var at: int = clampi(int(_cup.get("round", 0)), 0, Pairs.FINAL)
		var rivals: Dictionary = Pairs.pair(at)
		var cup: W = _bw(&"cupcard", &"cup", Rect2(PAD_X, cup_y, iw, CUP_H), true)
		cup.text = _w("cup")
		cup.sub = _w("cup_round", {"n": at + 1, "names": pair_names(rivals)})
		cup.lines = PackedStringArray([_w(str(rivals["id"]) + "_d")])
		cup.on = cur == &"cup"
		cup.tag = at
		cup.val = float(int(_cup.get("titles", 0)))
	# Mode cards.
	for i: int in 3:
		var c: W = _bw(&"card", keys[i], Rect2(PAD_X + float(i) * (cw + gap), card_y, cw, card_h), true)
		c.text = titles[i]
		c.lines = sub_lines[i]
		c.on = cur == keys[i]
		c.fs = UiKit.T_META
		c.lh = CARD_LH
	# Difficulty.
	_label(_w("difficulty").to_upper(), PAD_X, lab_y)
	_segments(PAD_X, seg_y, iw, [_w("lvl0"), _w("lvl1"), _w("lvl2")], _level, &"lvl")
	# Start and settings in the foot, which never scrolls.
	var sw: float = (iw - gap) * 0.54
	var st: W = _btn(&"primary", &"start", _w("start_practice" if practice else "start_match"),
			Rect2(PAD_X, 12.0, sw, UiKit.PRIMARY_H), &"arrow", true)
	st.align = 1
	_btn(&"secondary", &"settings", _w("practice_settings" if practice else "match_settings"),
			Rect2(PAD_X + sw + gap, 14.0, iw - sw - gap, UiKit.BUTTON_H), &"gear", true)


## The segmented control: a dark pill track with the chosen option lit (a gold tint under a gold edge).
func _segments(x: float, y: float, iw: float, labels: Array[String], chosen_i: int, prefix: String) -> void:
	var tr: W = _bw(&"track", &"", Rect2(x, y, iw, 52.0))
	tr.rad = 26.0
	var gap: float = 4.0
	var n: int = labels.size()
	var sw: float = (iw - 8.0 - gap * float(n - 1)) / float(n)
	for i: int in n:
		var id: StringName = StringName("%s%d" % [prefix, i])
		var sg: W = _bw(&"seg", id, Rect2(x + 4.0 + float(i) * (sw + gap), y + 4.0, sw, 44.0), true)
		sg.text = labels[i]
		sg.on = i == chosen_i
		sg.rad = 22.0
		sg.tag = i


# --- settings ----------------------------------------------------------------------------------

func _build_settings() -> void:
	var width: float = minf(DLG_W, _safe_l().size.x - 24.0)
	var iw: float = width - PAD_X * 2.0
	var half: float = (iw - 8.0) * 0.5
	var y: float = HEAD_H
	# Count the body first: the dialog needs its height before anything is placed.
	var body: float = 20.0 + 44.0 * 2.0 + 8.0 + 44.0 + 8.0 + 52.0 + 8.0 + 3.0 * (52.0 + 8.0) + 8.0
	_frame(_w("settings"), DLG_W, HEAD_H + body + FOOT_H, &"back", FOOT_H)
	_label(_w("assist").to_upper(), PAD_X, y + 8.0)
	y += 20.0
	# Sliders.
	for i: int in 2:
		var key: String = "move_assist" if i == 0 else "aim_assist"
		var id: StringName = &"move" if i == 0 else &"aim"
		var ry: float = y + float(i) * 44.0
		_bw(&"rule", &"", Rect2(PAD_X, ry + 43.0, iw, 1.0))
		_txt(true, _w(key), PAD_X, ry + 22.0, UiKit.T_META, 500, UiKit.INK)
		var slw: float = 200.0
		var sl: W = _bw(&"slider", id, Rect2(PAD_X + iw - slw, ry, slw, 44.0), true)
		sl.val = clampf(float(_cfg.get(key, 1.0)), 0.0, 1.0)
		sl.tag = key
		sl.nudge = true
		sl.nudged.connect(_nudge.bind(sl))
		sl.text = "%d%%" % roundi(sl.val * 100.0)
		var vt: W = _txt(true, sl.text, PAD_X + iw - slw - 10.0, ry + 22.0, UiKit.T_META, 600, UiKit.INK, 0, 0.0, 52.0)
		vt.position.x = PAD_X + iw - slw - 10.0 - 52.0
		vt.align = 2
		_valtxt[id] = vt
	y += 88.0 + 8.0
	# Camera select.
	_txt(true, _w("camera"), PAD_X, y + 22.0, UiKit.T_META, 500, UiKit.INK)
	var cam: StringName = StringName(str(_cfg.get("camera", &"follow")))
	var labels: Dictionary = {&"follow": _w("cam_follow"), &"broadcast": _w("cam_broadcast"), &"competitive": _w("cam_competitive")}
	var sel_w: float = 170.0
	for c: StringName in CAMERAS:
		sel_w = maxf(sel_w, _tw(String(labels[c]), UiKit.T_META, 500) + 56.0)
	var sel: W = _bw(&"select", &"camera", Rect2(PAD_X + iw - sel_w, y, sel_w, 44.0), true)
	sel.text = String(labels[cam])
	sel.rad = 22.0
	sel.fs = UiKit.T_META
	sel.nudge = true
	sel.nudged.connect(_nudge.bind(sel))
	y += 44.0 + 8.0
	# Slow start (a full row), then the six switches in two columns.
	_toggle_row(&"slow", "slow_start", _w("slow_start", {"level": _level_name()}), PAD_X, y, iw, 52.0)
	y += 52.0 + 8.0
	var tg: Array = [[&"guide", "guide"], [&"sound", "sound"], [&"voices", "voices"], [&"haptics", "haptics"],
			[&"intro", "intro"], [&"fx", "camera_fx"]]
	for i: int in tg.size():
		_toggle_row(tg[i][0], tg[i][1], _w(tg[i][1]), PAD_X + float(i % 2) * (half + 8.0), y + float(i / 2) * 60.0, half, 52.0)
	var dn: W = _btn(&"primary", &"done", _w("done"), Rect2(PAD_X, 12.0, iw, UiKit.PRIMARY_H), &"", true)
	dn.align = 1


func _toggle_row(id: StringName, key: String, label: String, x: float, y: float, w: float, h: float) -> void:
	var t: W = _bw(&"toggle", id, Rect2(x, y, w, h), true)
	t.text = label
	t.on = bool(_cfg.get(key, false))
	t.tag = key
	t.fs = UiKit.T_META
	t.lines = _wrap(label, UiKit.T_META, 500, w - 16.0 - 22.0 - 12.0 - 4.0)


# --- how to play -------------------------------------------------------------------------------

func _build_help() -> void:
	var width: float = minf(DLG_W, _safe_l().size.x - 24.0)
	var iw: float = width - PAD_X * 2.0
	var tabs: Array[String] = [_w("tab_touch"), _w("tab_keys"), _w("tab_pad")]
	var pre: String = ["touch", "keys", "pad"][_help_tab]
	var rows: Array[String] = ["h_move", "h_hit", "h_petarda", "h_lob", "h_special"]
	var rkeys: Array[String] = ["%s_move" % pre, "%s_hit" % pre, "%s_petarda" % pre, "%s_lob" % pre, "%s_special" % pre]
	var dx: float = iw * 0.36
	var dwid: float = iw - dx
	var dlh: float = HELP_LH
	var intro_lines: PackedStringArray = _wrap(_w("help_intro"), UiKit.T_META, 500, iw)
	var y: float = HEAD_H
	var intro_y: float = y
	y += dlh * float(intro_lines.size()) + 12.0
	var tab_y: float = y
	y += 52.0 + 8.0
	var row_ys: Array[float] = []
	var row_hs: Array[float] = []
	var descs: Array[PackedStringArray] = []
	for i: int in rows.size():
		var dl: PackedStringArray = _wrap(_w(rkeys[i]), UiKit.T_META, 500, dwid)
		descs.append(dl)
		var rh: float = maxf(44.0, dlh * float(dl.size()) + 16.0)
		row_ys.append(y)
		row_hs.append(rh)
		y += rh
	var cue: PackedStringArray = _wrap(_w("h_cue"), UiKit.T_META, 500, iw)
	var cue_y: float = y + 12.0
	var body_end: float = cue_y + dlh * float(cue.size()) + 8.0
	_frame(_w("howto"), DLG_W, body_end + FOOT_H, &"back", FOOT_H)
	var it: W = _bw(&"text", &"", Rect2(PAD_X, intro_y, iw, dlh * float(intro_lines.size())))
	it.lines = intro_lines
	it.fs = UiKit.T_META
	it.weight = 500
	it.col = UiKit.SUB
	it.lh = dlh
	_segments(PAD_X, tab_y, iw, tabs, _help_tab, &"tab")
	for i: int in rows.size():
		_bw(&"rule", &"", Rect2(PAD_X, row_ys[i] + row_hs[i] - 1.0, iw, 1.0))
		_txt(true, _w(rows[i]), PAD_X, row_ys[i] + row_hs[i] * 0.5, UiKit.T_NAME, 600, UiKit.INK, 0, 0.0, dx - 8.0)
		var dt: W = _bw(&"text", &"", Rect2(PAD_X + dx, row_ys[i] + (row_hs[i] - dlh * float(descs[i].size())) * 0.5, dwid, dlh * float(descs[i].size())))
		dt.lines = descs[i]
		dt.fs = UiKit.T_META
		dt.weight = 500
		dt.col = UiKit.SUB
		dt.lh = dlh
	var ct: W = _bw(&"text", &"", Rect2(PAD_X, cue_y, iw, dlh * float(cue.size())))
	ct.lines = cue
	ct.fs = UiKit.T_META
	ct.weight = 500
	ct.col = UiKit.SUB
	ct.lh = dlh
	# From the club's title the lesson can be played again; from a paused match it would end the match.
	var lesson: bool = not _stack.has(&"pause")
	var lw: float = (iw - 8.0) * 0.4 if lesson else 0.0
	if lesson:
		_btn(&"secondary", &"lesson", _w("lesson"), Rect2(PAD_X, 14.0, lw, UiKit.BUTTON_H), &"replay", true)
	var dn: W = _btn(&"primary", &"done", _w("done"), Rect2(PAD_X + (lw + 8.0 if lesson else 0.0), 12.0,
			iw - (lw + 8.0 if lesson else 0.0), UiKit.PRIMARY_H), &"", true)
	dn.align = 1


# --- pause -------------------------------------------------------------------------------------

## Pause is a menu of actions: one page, nothing behind a scroll, down to the 339 pt mini.
func _build_pause() -> void:
	_sure = false
	var width: float = minf(DLG_W, _safe_l().size.x - 24.0)
	var iw: float = width - PAD_X * 2.0
	var gap: float = 8.0
	var bh: float = UiKit.BUTTON_H
	var rec_y: float = HEAD_H
	var y0: float = rec_y + 28.0
	var ch: float = y0 + UiKit.PRIMARY_H + gap + bh * 3.0 + gap * 2.0 + 12.0
	_frame(_w("paused"), DLG_W, ch)
	_txt(true, _w("longest"), PAD_X, rec_y + 12.0, UiKit.T_META, 500, UiKit.SUB)
	_txt(true, _shots(int(_data.get("longest", 0))), PAD_X + iw, rec_y + 12.0, UiKit.T_META, 600, UiKit.INK, 2)
	var b0: W = _btn(&"primary", &"resume", _w("resume"), Rect2(PAD_X, y0, iw, UiKit.PRIMARY_H), &"arrow")
	b0.align = 1
	var y1: float = y0 + UiKit.PRIMARY_H + gap
	_btn(&"secondary", &"replay", _w("replay"), Rect2(PAD_X, y1, iw, bh), &"replay").align = 1
	var y2: float = y1 + bh + gap
	var hw: float = (iw - gap) * 0.5
	_btn(&"secondary", &"settings", _w("settings"), Rect2(PAD_X, y2, hw, bh), &"gear").align = 1
	_btn(&"secondary", &"help", _w("howto"), Rect2(PAD_X + hw + gap, y2, hw, bh), &"gamepad").align = 1
	var b4: W = _btn(&"quit", &"quit", _w("quit"), Rect2(PAD_X, y2 + bh + gap, iw, bh))
	b4.align = 1


# --- result ------------------------------------------------------------------------------------

func _build_result() -> void:
	var width: float = minf(DLG_W, _safe_l().size.x - 24.0)
	var iw: float = width - PAD_X * 2.0
	var won: bool = bool(_data.get("won", false))
	var story: bool = bool(_data.get("story", false))
	var lvl: int = int(_data.get("level", _level))
	var analysis: Array = _data.get("analysis", []) as Array
	var games: Variant = _data.get("games", [0, 0])
	var gu: int = 0
	var gt: int = 0
	if games is Array and (games as Array).size() >= 2:
		gu = int((games as Array)[0])
		gt = int((games as Array)[1])
	var win_pair: Variant = _data.get("winners", [0, 0])
	var fl_pair: Variant = _data.get("faults", [0, 0])
	var rows: Array = _data["rows"] if _data.has("rows") else [
		[_w("score"), "%d–%d" % [gu, gt]],
		[_w("longest"), _shots(int(_data.get("longest", 0)))],
		[_w("streak", {"level": _w("lvl%d" % clampi(lvl, 0, 2))}), str(int(_data.get("streak", _streak)))],
		[_w("winners"), _pair(win_pair)],
		[_w("faults"), _pair(fl_pair)],
	]
	# What the match was worth and who waits next come right under the score; the numbers a player may
	# want later are in the analysis below.
	if _data.has("reward"):
		var pay: Dictionary = _data["reward"]
		rows = [rows[0], [_w("pay"), _w("pay_friendly") if pay.is_empty() else _w("pay_sum", {"zl": pay["zl"], "respect": pay["respect"]})]]
		if _data.has("next"):
			rows.append([_w("next_up"), str(_data["next"])])
		if (_data.get("cup", {}) as Dictionary).is_empty():
			rows.append([_w("longest"), _shots(int(_data.get("longest", 0)))])
		if not analysis.is_empty():
			analysis = analysis + [["winners", win_pair[0], win_pair[1]], ["errors", fl_pair[0], fl_pair[1]]]
	var rpitch: float = 32.0
	var cup: Dictionary = _data.get("cup", {})
	if not cup.is_empty():
		var ahead: Dictionary = Pairs.pair(int(cup["round"]))
		rows.insert(1, [_w("cup"), "%d / %d" % [int(cup["passed"]), Pairs.PAIRS.size()] if int(cup["passed"]) < Pairs.PAIRS.size() \
				else _w("cup_titles", {"n": int(cup["titles"])})])
		rows.insert(2, [_w("cup_ahead") if won else _w("cup_stay"), pair_names(ahead)])
	# The score stands big beside the verdict, not in the table.
	var verdict: String = str(_data.get("title", _w("victory" if won else "defeat")))
	if not _data.has("rows"):
		verdict += "  %s" % rows.pop_front()[1]
	var quote: String = str(_data.get("quote", ""))
	var reason: String = str(_data.get("reason", ""))
	if not quote.is_empty():
		reason = quote
	elif not reason.is_empty():
		var rk: String = "r_" + reason.to_lower().replace(" ", "_")
		reason = _w(rk) if _words.has(rk) else reason
	# The actions: [id, words key, icon, kind]. The foot has up to two rows (the secondary actions, then
	# the main one beside Back); it never scrolls, the stats above it do.
	var btns: Array = [[&"highlight", "highlight", &"replay", &"secondary"], [&"last_point", "last_point", &"replay", &"secondary"]]
	if _data.has("rows"):
		btns.clear()
	var top: Array = btns.duplicate()
	var bottom: Array = []
	if not story:
		var again: String = "rematch" if cup.is_empty() or not won else ("cup_again" if int(cup["round"]) == 0 else "cup_next")
		bottom.append([&"rematch", again, &"arrow", &"primary"])
		if won and cup.is_empty() and lvl < 2 and not _data.has("rows"):
			bottom.append([&"harder", "harder", &"", &"secondary"])
	# The city is one tap away after any match; the club is behind the house in the corner.
	if story:
		bottom.append([&"to_title", "leave", &"", &"primary"])
	elif _data.has("reward"):
		bottom.append([&"leave", "leave", &"", &"secondary"])
	else:
		bottom.append([&"to_title", "to_title", &"", &"secondary"])
	var foot_h: float = 12.0 + (UiKit.BUTTON_H + 8.0 if not top.is_empty() else 0.0) + UiKit.PRIMARY_H + 12.0
	var y: float = HEAD_H
	var reason_y: float = y
	if not reason.is_empty():
		y += 28.0
	else:
		y += 4.0
	var r0: float = y
	y += rpitch * float(rows.size())
	var has_an: bool = not analysis.is_empty()
	var an_y: float = y + 8.0
	if has_an:
		y += 8.0 + 44.0
		if _analysis_open:
			y += 28.0 * float(analysis.size()) + 6.0
	y += 8.0
	_frame(verdict, DLG_W, y + foot_h, &"home", foot_h, true)
	_txt(true, reason, PAD_X, reason_y + 12.0, UiKit.T_META, 500, UiKit.SUB)
	for i: int in rows.size():
		var ry: float = r0 + rpitch * float(i)
		_txt(true, str(rows[i][0]), PAD_X, ry + rpitch * 0.5, UiKit.T_META, 500, UiKit.SUB)
		_txt(true, str(rows[i][1]), PAD_X + iw, ry + rpitch * 0.5, UiKit.T_META, 600, UiKit.INK, 2)
		_bw(&"rule", &"", Rect2(PAD_X, ry + rpitch - 1.0, iw, 1.0))
	if has_an:
		var dsc: W = _bw(&"disclose", &"analysis", Rect2(PAD_X, an_y, iw, 44.0), true)
		dsc.text = _w("analysis")
		dsc.on = _analysis_open
		if _analysis_open:
			for i: int in analysis.size():
				var row: Array = analysis[i] as Array
				var lab: String = str(row[0])
				var lk: String = "a_" + lab
				var yy: float = an_y + 44.0 + 28.0 * float(i) + 16.0
				_txt(true, _w(lk) if _words.has(lk) else lab, PAD_X + 12.0, yy, UiKit.T_META, 500, UiKit.SUB)
				_txt(true, "%s – %s" % [str(row[1]), str(row[2])], PAD_X + iw - 12.0, yy, UiKit.T_META, 600, UiKit.INK, 2)
	var fy: float = 12.0
	if not top.is_empty():
		var tw: float = (iw - 8.0 * float(top.size() - 1)) / float(top.size())
		for i: int in top.size():
			var b: Array = top[i]
			var t: W = _btn(b[3], b[0], _w(str(b[1])), Rect2(PAD_X + float(i) * (tw + 8.0), fy + 2.0, tw, UiKit.BUTTON_H), b[2], true)
			t.align = 1
		fy += UiKit.BUTTON_H + 8.0
	var room := iw - 8.0 * (bottom.size() - 1)
	var labels: PackedStringArray = []
	var minimums := PackedFloat32Array()
	var minimum_total := 0.0
	var flex := 0.0
	for b: Array in bottom:
		var label := _w(str(b[1]), {"level": _w("lvl%d" % clampi(lvl + 1, 0, 2))})
		labels.append(label)
		var minimum := _cap_w(label, UiKit.T_META, 700, UiKit.BUTTON_TRACKING) + 24.0
		minimums.append(minimum)
		minimum_total += minimum
		flex += 1.4 if b[3] == &"primary" else 1.1
	var bx: float = PAD_X
	for i: int in bottom.size():
		var b2: Array = bottom[i]
		var prim: bool = b2[3] == &"primary"
		var bw2 := minimums[i] + (room - minimum_total) * (1.4 if prim else 1.1) / flex
		var h: float = UiKit.PRIMARY_H if prim else UiKit.BUTTON_H
		var bt: W = _btn(b2[3], b2[0], labels[i], Rect2(bx, fy + (UiKit.PRIMARY_H - h) * 0.5, bw2, h),
				b2[2] if bottom.size() == 1 else &"", true)
		bt.align = 1
		bx += bw2 + 8.0


func _pair(v: Variant) -> String:
	if v is Array and (v as Array).size() >= 2:
		return "%s – %s" % [str((v as Array)[0]), str((v as Array)[1])]
	return str(v)


# --- intro card --------------------------------------------------------------------------------

func _build_intro() -> void:
	var sf: Rect2 = _safe_l()
	var mx: float = maxf(0.058 * _view.x if not _big else 73.4 * _k, sf.position.x + 16.0)
	var my: float = maxf(0.0495 * _view.y if not _big else 37.8 * _k, sf.position.y + 10.0)
	var redge: float = minf(_view.x - (0.058 * _view.x if not _big else 73.4 * _k), sf.end.x - 16.0)
	var s: float = _s
	var venue: StringName = StringName(str(_data.get("venue", _venue)))
	var mode: StringName = StringName(str(_data.get("mode", &"quick")))
	var round_key: String = "round_" + str(mode)
	var tag: String = "%s · %s" % [_w("tag_city"), _w(round_key)]
	if _data.has("round"):
		tag = "%s · %d / %d" % [_w(round_key), int(_data["round"]) + 1, Pairs.PAIRS.size()]
	var title: String = _venue_name(venue)
	var us: String = str(_data.get("us", ""))
	var them: String = str(_data.get("them", ""))
	var big: bool = _big
	var tf: float = 48.0 if big else 33.76 * s
	var rf: float = UiKit.T_LABEL
	var ffs: float = 19.44 if big else UiKit.T_NAME
	var fh: float = 48.0
	var pad_t: float = 20.6 if big else 17.0
	var rh: float = 19.2 if big else 14.8
	var tg: float = 3.1 if big else 3.0
	var th: float = tf * 1.1667 if big else tf * 1.185
	var pad_b: float = 18.2 if big else 17.8
	var tx: float = 26.0
	var sw: float = maxf(_cap_w(tag, rf, 700, UiKit.TRACKING), _tw(title, tf, 700, -0.05)) + tx * 2.0
	var vs: String = _w("vs")
	var fw: float = 24.0 * 2.0 + _tw(us, ffs, 600) + 16.0 + _tw(vs, UiKit.T_META, 600) + 16.0 + _tw(them, ffs, 600)
	var strip_h: float = pad_t + rh + tg + th + pad_b
	var fy: float = _view.y - 0.09 * _view.y - fh
	var sy: float = fy - strip_h
	var card: W = _mk(&"introcard", &"", Rect2(mx, sy, maxf(sw, fw), strip_h + fh))
	card.val = rf
	card.text = title
	card.sub = tag
	card.lines = PackedStringArray([us, vs, them])
	card.fs = tf
	card.lh = ffs
	card.tag = [pad_t, rh, tg, th, tx, strip_h, fh, sw, fw]
	var sk_text: String = _w("skip").to_upper()
	var skw: float = maxf(104.0, _pill_w(sk_text, false))
	var sk: W = _mk(&"pill", &"skip", Rect2(redge - skw, my, skw, UiKit.HIT_MIN), false, true)
	sk.text = sk_text
	sk.fs = UiKit.T_META
	sk.rad = UiKit.HIT_MIN * 0.5
	sk.icon = &""


# --- replay bar --------------------------------------------------------------------------------

func _build_replay() -> void:
	var sf: Rect2 = _safe_l()
	var bw: float = minf(640.0, sf.size.x - 24.0)
	var bh: float = 56.0
	var bx: float = sf.position.x + (sf.size.x - bw) * 0.5
	var by: float = _view.y - (0.0459 if _big else 0.047) * _view.y - bh
	var bar: W = _mk(&"repbar", &"", Rect2(bx, by, bw, bh))
	bar.rad = 16.0
	var ex_txt: String = _w("replay_exit").to_upper()
	var exw: float = _pill_w(ex_txt, false, 22.0)
	var fz: W = _mk(&"rbtn", &"freeze", Rect2(bx + 10.0, by + 6.0, 44.0, 44.0), false, true)
	fz.icon = &"pause"
	_rep_w[&"freeze"] = fz
	var scw: float = maxf(60.0, bw - (10.0 + 44.0 + 12.0 + 12.0 + 56.0 + 6.0 + 44.0 + 4.0 + 52.0 + 6.0 + exw + 10.0))
	var sc: W = _mk(&"scrub", &"scrub", Rect2(bx + 66.0, by + 15.0, scw, 26.0), false, true)
	sc.nudge = true
	sc.nudged.connect(_nudge.bind(sc))
	_rep_w[&"scrub"] = sc
	var cx: float = bx + 66.0 + scw + 12.0
	var clk: W = _mk(&"rclock", &"", Rect2(cx, by + 19.0, 56.0, 18.0))
	_rep_w[&"clock"] = clk
	var cam: W = _mk(&"rbtn", &"replay_cam", Rect2(cx + 62.0, by + 6.0, 44.0, 44.0), false, true)
	cam.icon = &"camera"
	var sp: W = _mk(&"rbtn", &"speed", Rect2(cx + 110.0, by + 6.0, 52.0, 44.0), false, true)
	sp.icon = &"speed"
	_rep_w[&"speed"] = sp
	var ex: W = _mk(&"rbtn", &"exit", Rect2(bx + bw - 10.0 - exw, by + 6.0, exw, 44.0), false, true)
	ex.text = ex_txt
	ex.icon = &"close"
	var tg: W = _mk(&"reptag", &"", Rect2(maxf(0.058 * _view.x if not _big else 73.4 * _k, sf.position.x + 16.0),
			maxf(0.0495 * _view.y if not _big else 37.8 * _k, sf.position.y + 10.0), 118.0, 36.0))
	tg.text = _w("replay_tag")
	tg.size.x = _cap_w(tg.text, UiKit.T_LABEL, 700, UiKit.TRACKING) + 48.0
	tg.rad = 18.0


# --- painting ----------------------------------------------------------------------------------

## The icon and words of a button, centred as one group: the icon is dropped when the words would not fit
## beside it. Returns nothing; `ink` colours both.
func _button_face(w: W, ink: Color, weight: int = 700) -> void:
	var r := Rect2(Vector2.ZERO, w.size)
	var cy: float = r.size.y * 0.5
	var isz: float = 20.0
	var tw: float = _cap_w(w.text, w.fs, weight, UiKit.BUTTON_TRACKING)
	var room: float = r.size.x - 24.0
	if w.icon == &"" or tw + isz + 10.0 > room:
		_cap(w, w.text, r.size.x * 0.5, cy, w.fs, weight, ink, 1, UiKit.BUTTON_TRACKING, room)
		return
	var gx: float = (r.size.x - tw - isz - 10.0) * 0.5
	var after: bool = w.icon == &"arrow"
	if not after:
		Icons.draw(w, w.icon, Vector2(gx + isz * 0.5, cy), isz, ink, 1.8)
		gx += isz + 10.0
	var drawn: float = _cap(w, w.text, gx, cy, w.fs, weight, ink, 0, UiKit.BUTTON_TRACKING, room - isz - 10.0)
	if after:
		Icons.draw(w, w.icon, Vector2(gx + drawn + 10.0 + isz * 0.5, cy), isz, ink, 2.0)


func _paint(w: W) -> void:
	var r := Rect2(Vector2.ZERO, w.size)
	var dn: bool = w.down
	match w.kind:
		&"dialog":
			# The kit's sheet; a reward (the result) is the ticket. A rule sets the fixed foot apart.
			if w.on:
				UiKit.draw_ticket_v3(w, r.size, 1.0, true)
			else:
				UiKit.draw_sheet(w, r.size, 1.0, true)
			if w.val > 0.0:
				w.draw_rect(Rect2(1.0, r.size.y - w.val, r.size.x - 2.0, 1.0), UiKit.LINE)
		&"title":
			_cap(w, w.text, 0.0, r.size.y * 0.5, w.fs, 700, UiKit.INK, 0, UiKit.TITLE_TRACKING, r.size.x)
		&"caps":
			_cap(w, w.text, 0.0, r.size.y * 0.5, w.fs, 700, w.col, 0, UiKit.TRACKING, r.size.x)
		&"text":
			_paint_text(w)
		&"rule":
			w.draw_rect(r, UiKit.LINE)
		&"scrollbar":
			if _scroll_max > 0.0:
				var th: float = maxf(24.0, r.size.y * (r.size.y / (r.size.y + _scroll_max)))
				var ty: float = (r.size.y - th) * (_scroll / _scroll_max)
				_rr(w, Rect2(0.0, ty, 3.0, th), UiKit.EDGE_STRONG, 1.5)
		&"circle":
			var c: Vector2 = r.get_center()
			var rad: float = r.size.x * 0.5 * (0.94 if dn else 1.0)
			w.draw_circle(c, rad, w.col.lightened(0.1) if dn else w.col, true, -1.0, true)
			w.draw_arc(c, rad - 0.5, 0.0, TAU, 40, UiKit.LINE2, 1.0, true)
			Icons.draw(w, w.icon, c, 20.0, UiKit.INK, 1.8)
			_ring(w, rad)
		&"primary":
			_rr(w, r, UiKit.GOLD_PRESS if dn else UiKit.GOLD, r.size.y * 0.5)
			if w.align == 0:
				# The title's button: words at the left, the arrow at the right.
				_cap(w, w.text, 24.0, r.size.y * 0.5, w.fs, 700, UiKit.ON_GOLD, 0, UiKit.BUTTON_TRACKING, r.size.x - 84.0)
				Icons.draw(w, w.icon, Vector2(r.size.x - 30.0, r.size.y * 0.5), 22.0, UiKit.ON_GOLD, 2.0)
			else:
				_button_face(w, UiKit.ON_GOLD)
			_ring(w, r.size.y * 0.5)
		&"secondary", &"dark", &"textbtn":
			var fill: Color = UiKit.FACE if w.kind == &"secondary" else UiKit.NIGHT_CARD
			if dn:
				fill = UiKit.FACE_HI
			_rr(w, r, fill, r.size.y * 0.5, UiKit.LINE2, 1)
			_button_face(w, UiKit.INK)
			_ring(w, r.size.y * 0.5)
		&"quit":
			_rr(w, r, UiKit.FACE_HI if dn else UiKit.FACE, r.size.y * 0.5, Color(UiKit.ALERT, 0.6), 1)
			_cap(w, w.text, r.size.x * 0.5, r.size.y * 0.5, w.fs, 700, UiKit.ALERT_TEXT, 1, UiKit.BUTTON_TRACKING, r.size.x - 24.0)
			_ring(w, r.size.y * 0.5)
		&"pill":
			_rr(w, r, UiKit.FACE_HI if dn else UiKit.NIGHT_CARD, r.size.y * 0.5, UiKit.LINE2, 1)
			var cy: float = r.size.y * 0.5
			if w.icon != &"":
				Icons.draw(w, w.icon, Vector2(26.0, cy), 20.0, UiKit.INK, 1.7)
				_cap(w, w.text, 44.0, cy, w.fs, 700, UiKit.INK, 0, UiKit.BUTTON_TRACKING, r.size.x - 44.0 - 38.0)
				Icons.draw(w, &"chevron_right", Vector2(r.size.x - 22.0, cy), 14.0, UiKit.SECONDARY_INK, 1.7)
			else:
				_cap(w, w.text, r.size.x * 0.5, cy, w.fs, 700, UiKit.INK, 1, UiKit.BUTTON_TRACKING, r.size.x - 24.0)
			_ring(w, r.size.y * 0.5)
		&"venues":
			var by: float = r.size.y
			_rr(w, r, UiKit.FACE_HI if dn else UiKit.NIGHT_CARD, by * 0.5, UiKit.LINE2, 1)
			Icons.badge(w, Vector2(by * 0.5, by * 0.5), by * 0.5 - 5.0, UiKit.GOLD, UiKit.ON_GOLD)
			_put(w, w.text, w.lh, by * 0.35, w.fs, 600, UiKit.INK, 0, 0.0, r.size.x - w.lh - (36.0 if w.enabled else 14.0))
			_cap(w, w.sub, w.lh, by * 0.76, UiKit.T_LABEL, 700, UiKit.SUB, 0, UiKit.TRACKING, r.size.x - w.lh - (36.0 if w.enabled else 14.0))
			if w.enabled:
				Icons.draw(w, &"chevron_down", Vector2(r.size.x - 22.0, by * 0.5), 14.0, UiKit.INK, 1.7)
		&"h1":
			_paint_h1(w)
		&"track":
			_rr(w, r, UiKit.WELL, r.size.y * 0.5, UiKit.LINE, 1)
		&"seg":
			if w.on:
				_rr(w, r, UiKit.GOLD_TINT, w.rad, UiKit.GOLD, 1)
			elif dn:
				_rr(w, r, UiKit.DIM, w.rad)
			_cap(w, w.text, r.size.x * 0.5, r.size.y * 0.5, UiKit.T_META, 700, UiKit.INK if w.on else UiKit.SECONDARY_INK, 1,
					UiKit.TAB_TRACKING, r.size.x - 12.0)
			_ring(w, w.rad)
		&"card":
			_paint_card(w)
		&"cupcard":
			_paint_cup(w)
		&"vrow":
			_paint_vrow(w)
		&"vcard":
			_paint_vcard(w)
		&"toggle":
			var on: bool = w.on
			_rr(w, r, UiKit.GOLD_TINT if on else (UiKit.RAISED_HI if dn else UiKit.RAISED), 12.0, UiKit.GOLD if on else UiKit.LINE, 1)
			var box := Rect2(r.size.x - 12.0 - 22.0, (r.size.y - 22.0) * 0.5, 22.0, 22.0)
			var col: Color = UiKit.INK if w.enabled else UiKit.MUTED
			if w.lines.size() > 1:
				for i: int in w.lines.size():
					_put(w, w.lines[i], 14.0, r.size.y * 0.5 + (float(i) - float(w.lines.size() - 1) * 0.5) * 17.0, w.fs, 500, col)
			else:
				_put(w, w.text, 14.0, r.size.y * 0.5, w.fs, 500, col, 0, 0.0, box.position.x - 14.0 - 6.0)
			if on:
				_rr(w, box, UiKit.GOLD, 6.0)
				Icons.draw(w, &"check", box.get_center(), 15.0, UiKit.ON_GOLD, 2.2)
			else:
				_rr(w, box, UiKit.WELL, 6.0, UiKit.LINE2, 1)
			_ring(w, 12.0, 1.0)
		&"slider":
			var cy2: float = r.size.y * 0.5
			var tx0: float = UiKit.SLIDER_THUMB
			var tx1: float = r.size.x - UiKit.SLIDER_THUMB
			var tcx: float = tx0 + (tx1 - tx0) * w.val
			_rr(w, Rect2(0.0, cy2 - UiKit.SLIDER_H * 0.5, r.size.x, UiKit.SLIDER_H), UiKit.TRACK, UiKit.SLIDER_H * 0.5)
			_rr(w, Rect2(0.0, cy2 - UiKit.SLIDER_H * 0.5, tcx, UiKit.SLIDER_H), UiKit.GOLD, UiKit.SLIDER_H * 0.5)
			w.draw_circle(Vector2(tcx, cy2), UiKit.SLIDER_THUMB, UiKit.GOLD, true, -1.0, true)
			w.draw_arc(Vector2(tcx, cy2), UiKit.SLIDER_THUMB - 0.5, 0.0, TAU, 24, UiKit.ON_GOLD, 1.0, true)
			_ring(w, 10.0, 0.0)
		&"select":
			_rr(w, r, UiKit.FACE_HI if dn else UiKit.FACE, r.size.y * 0.5, UiKit.LINE2, 1)
			_put(w, w.text, 18.0, r.size.y * 0.5, w.fs, 500, UiKit.INK, 0, 0.0, r.size.x - 18.0 - 38.0)
			Icons.draw(w, &"chevron_down", Vector2(r.size.x - 22.0, r.size.y * 0.5), 14.0, UiKit.INK, 1.8)
			_ring(w, r.size.y * 0.5)
		&"disclose":
			_rr(w, r, UiKit.GOLD_TINT if w.on else (UiKit.RAISED_HI if dn else UiKit.RAISED), 12.0, UiKit.GOLD if w.on else UiKit.LINE, 1)
			Icons.draw(w, &"chevron_down" if w.on else &"chevron_right", Vector2(24.0, r.size.y * 0.5), 14.0, UiKit.INK, 1.8)
			_put(w, w.text, 44.0, r.size.y * 0.5, UiKit.T_META, 600, UiKit.INK, 0, 0.0, r.size.x - 56.0)
			_ring(w, 12.0)
		&"introcard":
			_paint_intro(w)
		&"repbar":
			_rr(w, r, UiKit.NIGHT_CARD, w.rad, UiKit.LINE2, 1)
		&"reptag":
			_rr(w, r, UiKit.NIGHT_CARD, w.rad, UiKit.LINE2, 1)
			w.draw_circle(Vector2(20.0, r.size.y * 0.5), 5.0, UiKit.ALERT, true, -1.0, true)
			_cap(w, w.text, 34.0, r.size.y * 0.5, UiKit.T_LABEL, 700, UiKit.INK, 0, UiKit.TRACKING)
		&"rbtn":
			var cy3: float = r.size.y * 0.5
			var is_exit: bool = w.id == &"exit"
			if is_exit:
				_rr(w, r, UiKit.FACE_HI if dn else UiKit.FACE, r.size.y * 0.5, UiKit.LINE2, 1)
			elif dn:
				_rr(w, r, UiKit.DIM, r.size.y * 0.5)
			if w.id == &"freeze":
				Icons.draw(w, &"pause" if _rep_playing else &"play", Vector2(r.size.x * 0.5, cy3), 22.0, UiKit.INK, 1.9)
			elif w.id == &"speed":
				_put(w, _num(_rep_speed) + "×", r.size.x * 0.5, cy3, UiKit.T_META, 600, UiKit.INK, 1)
			elif is_exit:
				_cap(w, w.text, 16.0, cy3, UiKit.T_META, 700, UiKit.INK, 0, UiKit.BUTTON_TRACKING)
				Icons.draw(w, &"close", Vector2(r.size.x - 18.0, cy3), 16.0, UiKit.INK, 1.8)
			else:
				Icons.draw(w, w.icon, Vector2(r.size.x * 0.5, cy3), 22.0, UiKit.INK, 1.7)
			_ring(w, r.size.y * 0.5)
		&"scrub":
			var cy4: float = r.size.y * 0.5
			_rr(w, Rect2(0.0, cy4 - UiKit.SLIDER_H * 0.5, r.size.x, UiKit.SLIDER_H), UiKit.TRACK, UiKit.SLIDER_H * 0.5)
			_rr(w, Rect2(0.0, cy4 - UiKit.SLIDER_H * 0.5, r.size.x * _rep_t, UiKit.SLIDER_H), UiKit.GOLD, UiKit.SLIDER_H * 0.5)
			w.draw_circle(Vector2(clampf(r.size.x * _rep_t, 9.0, r.size.x - 9.0), cy4), UiKit.SLIDER_THUMB, UiKit.GOLD, true, -1.0, true)
			_ring(w, 10.0)
		&"rclock":
			_put(w, "%s s" % _num(_rep_sec), 0.0, r.size.y * 0.5, UiKit.T_META, 600, UiKit.INK)


func _paint_text(w: W) -> void:
	if w.lines.size() > 0 and w.lh > 0.0:
		for i: int in w.lines.size():
			var cy: float = w.lh * (float(i) + 0.5)
			var x: float = 0.0 if w.align == 0 else w.size.x
			_put(w, w.lines[i], x, cy, w.fs, w.weight, w.col, w.align, w.ls)
	else:
		_put(w, w.text, 0.0 if w.align == 0 else w.size.x, w.size.y * 0.5, w.fs, w.weight, w.col, w.align, w.ls, w.size.x)


func _paint_h1(w: W) -> void:
	var lines: Array = w.tag
	var wide: float = 1.0
	for l: Variant in lines:
		wide = maxf(wide, _tw(str(l), 100.0, 900, -0.045))
	var fs: float = minf(70.0 * w.fs, 236.0 * w.fs * 100.0 / wide)
	var x0: float = 6.0 * w.fs
	var base: Array[float] = [53.5 * w.fs, 108.5 * w.fs]
	for i: int in lines.size():
		var tr := Transform2D(Vector2(1.0, 0.0), Vector2(-0.2, 1.0), Vector2(x0, base[i]))
		w.draw_set_transform_matrix(tr)
		var f: Font = _font(900, -0.045 * fs, fs)
		w.draw_string(f, Vector2(2.0, 3.0), str(lines[i]), HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(fs), Color(0, 0, 0, 0.3))
		w.draw_string(f, Vector2.ZERO, str(lines[i]), HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(fs), UiKit.INK)
	w.draw_set_transform_matrix(Transform2D.IDENTITY)


## A mode card: RAISED with a thin edge; the chosen one a gold tint under a gold edge. Name at T_NAME,
## the description at T_META.
func _paint_card(w: W) -> void:
	var r := Rect2(Vector2.ZERO, w.size)
	if w.on:
		_rr(w, r, UiKit.GOLD_TINT, 12.0, UiKit.GOLD, 1)
	else:
		_rr(w, r, UiKit.RAISED_HI if w.down else UiKit.RAISED, 12.0, UiKit.LINE, 1)
	_put(w, w.text, 12.0, 21.0, UiKit.T_NAME, 600, UiKit.INK, 0, 0.0, w.size.x - 24.0)
	for i: int in w.lines.size():
		_put(w, w.lines[i], 12.0, 36.0 + w.lh * (float(i) + 0.5), w.fs, 500, UiKit.SUB, 0)
	_ring(w, 12.0)


## The cup: its name, who waits in this round and how they play, five balls for five rounds.
func _paint_cup(w: W) -> void:
	var r := Rect2(Vector2.ZERO, w.size)
	if w.on:
		_rr(w, r, UiKit.GOLD_TINT, 12.0, UiKit.GOLD, 1)
	else:
		_rr(w, r, UiKit.RAISED_HI if w.down else UiKit.RAISED, 12.0, UiKit.LINE, 1)
	Icons.draw(w, &"trophy", Vector2(30.0, r.size.y * 0.5), 30.0, UiKit.GOLD, 2.0)
	var x: float = 58.0
	var room: float = r.size.x - x - 12.0
	var dots: float = 5.0 * 16.0
	_put(w, w.text, x, 17.0, UiKit.T_NAME, 700, UiKit.INK, 0, 0.0, room - dots - 8.0)
	for i: int in Pairs.PAIRS.size():
		var c := Vector2(r.size.x - 12.0 - dots + 16.0 * float(i) + 8.0, 17.0)
		if i < int(w.tag):
			w.draw_circle(c, 5.0, UiKit.GOLD, true, -1.0, true)
		else:
			w.draw_arc(c, 4.5, 0.0, TAU, 20, UiKit.GOLD if i == int(w.tag) else UiKit.MUTED, 1.6, true)
	_put(w, w.sub, x, 36.0, UiKit.T_META, 600, UiKit.INK, 0, 0.0, room)
	_put(w, w.lines[0], x, 55.0, UiKit.T_META, 500, UiKit.SUB, 0, 0.0, room)
	_ring(w, 12.0)


func _paint_vrow(w: W) -> void:
	var r := Rect2(Vector2.ZERO, w.size)
	_rr(w, r, UiKit.RAISED_HI if w.down else UiKit.RAISED, 12.0, UiKit.LINE, 1)
	Icons.venue_art(w, Rect2(10.0, 6.0, 80.0, 40.0), StringName(w.tag))
	_cap(w, w.sub, 104.0, 15.0, UiKit.T_LABEL, 700, UiKit.SUB, 0, UiKit.TRACKING)
	_put(w, w.text, 104.0, 35.0, UiKit.T_NAME, 600, UiKit.INK, 0, 0.0, r.size.x - 104.0 - 44.0)
	if w.enabled:
		Icons.draw(w, &"chevron_down", Vector2(r.size.x - 24.0, r.size.y * 0.5), 14.0, UiKit.INK, 1.7)
	_ring(w, 12.0)


func _paint_vcard(w: W) -> void:
	var r := Rect2(Vector2.ZERO, w.size)
	var v: StringName = StringName(w.tag)
	if w.on:
		_rr(w, r, UiKit.GOLD_TINT, 12.0, UiKit.GOLD, 1)
	else:
		_rr(w, r, UiKit.RAISED_HI if w.down else UiKit.RAISED, 12.0, UiKit.LINE, 1)
	var th: float = 54.0
	Icons.venue_art(w, Rect2(12.0, (r.size.y - th) * 0.5, 108.0, th), v)
	var x: float = 136.0
	var maxw: float = r.size.x - x - 36.0
	_cap(w, _w("tag_city"), x, 20.0, UiKit.T_LABEL, 700, UiKit.GOLD if w.on else UiKit.SUB, 0, UiKit.TRACKING, maxw)
	_put(w, _venue_name(v), x, 42.0, UiKit.T_NAME, 600, UiKit.INK, 0, 0.0, maxw)
	var lines: PackedStringArray = _wrap(_w("sub_%s" % String(v)), UiKit.T_META, 500, maxw)
	for i: int in mini(lines.size(), 3):
		_put(w, lines[i], x, 66.0 + 18.0 * float(i), UiKit.T_META, 500, UiKit.SUB)
	if w.on:
		Icons.draw(w, &"check", Vector2(r.size.x - 18.0, 20.0), 16.0, UiKit.GOLD, 2.0)
	_ring(w, 12.0)


## The match introduction: a SOLID plate with a gold edge bar over a light strip with the two sides.
func _paint_intro(w: W) -> void:
	var t: Array = w.tag
	var pad_t: float = t[0]
	var rh: float = t[1]
	var tg: float = t[2]
	var th: float = t[3]
	var tx: float = t[4]
	var strip_h: float = t[5]
	var fh: float = t[6]
	w.draw_rect(Rect2(0.0, 0.0, float(t[7]), strip_h), UiKit.SOLID)
	w.draw_rect(Rect2(0.0, 0.0, 4.0, strip_h), UiKit.GOLD)
	_cap(w, w.sub, tx, pad_t + rh * 0.5, w.val, 700, UiKit.SUB, 0, UiKit.TRACKING)
	_put(w, w.text, tx, pad_t + rh + tg + th * 0.5, w.fs, 700, UiKit.INK, 0, -0.05)
	w.draw_rect(Rect2(0.0, strip_h, float(t[8]), fh), UiKit.INK)
	var cy: float = strip_h + fh * 0.5
	var x: float = 24.0
	x += _put(w, w.lines[0], x, cy, w.lh, 600, UiKit.ON_GOLD)
	x += 16.0
	x += _put(w, w.lines[1], x, cy, UiKit.T_META, 600, UiKit.FAINT)
	x += 16.0
	_put(w, w.lines[2], x, cy, w.lh, 600, UiKit.ON_GOLD)


# --- acting ------------------------------------------------------------------------------------

func _emit(what: StringName, options: Dictionary = {}) -> void:
	chosen.emit(what, options)


func _act(w: W) -> void:
	if not w.enabled:
		return
	match w.id:
		&"venues":
			if not _fixed:
				_open(&"venues")
		&"sound":
			if _screen == &"title":
				_cfg["sound"] = not bool(_cfg.get("sound", true))
				_emit(&"setting", {"key": "sound", "value": _cfg["sound"]})
				w.icon = &"sound_on" if _cfg["sound"] else &"sound_off"
				w.queue_redraw()
			else:
				_flip(w, "sound")
		&"settings":
			_open(&"settings")
		&"match":
			_open(&"match")
		&"leave":
			_emit(&"leave")
		&"practice":
			if _screen == &"title":
				_open(&"practice")
			else:
				_prac_mode = &"practice"
				_build(false)
		&"help":
			_open(&"help")
		&"camera":
			if _screen == &"title":
				_emit(&"camera")
			else:
				_cycle_camera(1)
		&"back":
			back()
		&"home":
			back()
		&"venue":
			if not _fixed:
				_open(&"venues")
		&"deska", &"palety":
			if not _fixed:
				_venue = w.id
				_emit(&"venue", {"venue": _venue})
				back()
		&"cup", &"quick", &"tiebreak", &"full":
			_match_mode = w.id
			_build(false)
			_restore_named(w.id)
		&"target", &"training":
			_prac_mode = w.id
			_build(false)
			_restore_named(w.id)
		&"start":
			var mode: StringName = _prac_mode if _screen == &"practice" else _match_mode
			if _screen == &"difficulty":
				mode = &"story"
			_emit(&"start", {"mode": mode, "level": _level, "venue": _venue})
		&"done":
			back()
		&"slow":
			_flip(w, "slow_start")
		&"guide":
			_flip(w, "guide")
		&"voices":
			_flip(w, "voices")
		&"haptics":
			_flip(w, "haptics")
		&"intro":
			if _screen == &"settings":
				_flip(w, "intro")
		&"fx":
			_flip(w, "camera_fx")
		&"resume":
			_emit(&"resume")
		&"replay":
			_emit(&"replay")
		&"quit":
			# Leaving gives the match up, so it takes a second tap.
			if _sure:
				_emit(&"quit_match")
			else:
				_sure = true
				for e: Dictionary in _press.values():
					if e["w"] == w:
						e["mode"] = &"cancel"
				w.text = _w("quit_sure").to_upper()
				w.queue_redraw()
		&"highlight":
			_emit(&"highlight")
		&"last_point":
			_emit(&"last_point")
		&"rematch":
			_emit(&"rematch")
		&"lesson":
			_emit(&"lesson")
		&"harder":
			_level = clampi(int(_data.get("level", _level)) + 1, 0, 2)
			_emit(&"start", {"mode": StringName(str(_data.get("mode", &"quick"))),
					"level": _level, "venue": _venue})
		&"to_title":
			_emit(&"to_title")
		&"analysis":
			_analysis_open = not _analysis_open
			_build(false)
			_restore_named(&"analysis")
		&"skip":
			_emit(&"skip_intro")
		&"freeze":
			_emit(&"replay_pause")
		&"replay_cam":
			_emit(&"replay_camera")
		&"speed":
			_emit(&"replay_speed")
		&"exit":
			_emit(&"replay_exit")
		_:
			var sid: String = String(w.id)
			if sid.begins_with("lvl"):
				_level = int(sid.substr(3))
				_build(false)
				_restore_named(w.id)
			elif sid.begins_with("tab"):
				_help_tab = int(sid.substr(3))
				_build(false)
				_restore_named(w.id)


func _restore_named(id: StringName) -> void:
	var w: Variant = _named.get(id, null)
	if w != null and is_instance_valid(w) and is_inside_tree():
		_quiet = true
		(w as W).grab_focus()
		_quiet = false


func _flip(w: W, key: String) -> void:
	var v: bool = not bool(_cfg.get(key, false))
	_cfg[key] = v
	w.on = v
	w.queue_redraw()
	_emit(&"setting", {"key": key, "value": v})


func _cycle_camera(dir: int) -> void:
	var cur: int = CAMERAS.find(StringName(str(_cfg.get("camera", &"follow"))))
	var nxt: StringName = CAMERAS[(maxi(cur, 0) + dir + CAMERAS.size()) % CAMERAS.size()]
	_cfg["camera"] = nxt
	var labels: Dictionary = {&"follow": _w("cam_follow"), &"broadcast": _w("cam_broadcast"), &"competitive": _w("cam_competitive")}
	var w: Variant = _named.get(&"camera", null)
	if w != null:
		(w as W).text = String(labels[nxt])
		(w as W).queue_redraw()
	_emit(&"setting", {"key": "camera", "value": nxt})


func _nudge(dir: int, w: W) -> void:
	if w.kind == &"select":
		_cycle_camera(dir)
	elif w.kind == &"slider":
		_slider_set(w, w.val + 0.1 * float(dir))
	elif w.kind == &"scrub":
		_scrub_set(w, _rep_t + 0.05 * float(dir))


func _slider_set(w: W, v: float) -> void:
	var nv: float = snappedf(clampf(v, 0.0, 1.0), 0.01)
	if is_equal_approx(nv, w.val):
		return
	w.val = nv
	var key: String = str(w.tag)
	_cfg[key] = nv
	w.text = "%d%%" % roundi(nv * 100.0)
	var vt: Variant = _valtxt.get(w.id, null)
	if vt != null and is_instance_valid(vt):
		(vt as W).text = w.text
		(vt as W).queue_redraw()
	w.queue_redraw()
	_emit(&"setting", {"key": key, "value": nv})


func _scrub_set(w: W, v: float) -> void:
	_rep_t = clampf(v, 0.0, 1.0)
	w.queue_redraw()
	_emit(&"replay_seek", {"t": _rep_t})


# --- input -------------------------------------------------------------------------------------

func _to_logical(p: Vector2) -> Vector2:
	return _ui.get_global_transform().affine_inverse() * p


func _lrect(w: W) -> Rect2:
	var t: Transform2D = _ui.get_global_transform().affine_inverse() * w.get_global_transform()
	return Rect2(t.origin, w.size)


## The touch area of a widget in logical px: its drawing grown to at least 44 in each direction
## (only what the clip shows for a body widget).
func _hit_l(w: W) -> Rect2:
	var r: Rect2 = _lrect(w)
	var grow: Vector2 = Vector2(maxf(0.0, 44.0 - r.size.x), maxf(0.0, 44.0 - r.size.y)) * 0.5
	return r.grow_individual(grow.x, grow.y, grow.x, grow.y)


func _pick(lp: Vector2) -> W:
	var best: W = null
	var best_d: float = INF
	for i: int in range(_wlist.size() - 1, -1, -1):
		var w: W = _wlist[i]
		if w.focus_mode != Control.FOCUS_ALL or not w.is_visible_in_tree() or not w.enabled:
			continue
		if w.body and not _clip_l.has_point(lp):
			continue
		if _lrect(w).has_point(lp):
			return w
	for i: int in range(_wlist.size() - 1, -1, -1):
		var w2: W = _wlist[i]
		if w2.focus_mode != Control.FOCUS_ALL or not w2.is_visible_in_tree() or not w2.enabled:
			continue
		if w2.body and not _clip_l.has_point(lp):
			continue
		if _hit_l(w2).has_point(lp):
			var d: float = _lrect(w2).get_center().distance_squared_to(lp)
			if d < best_d:
				best_d = d
				best = w2
	return best


func _input(event: InputEvent) -> void:
	if _screen == &"none" or not is_visible_in_tree():
		return
	if event is InputEventKey or event is InputEventJoypadButton:
		if event.is_pressed():
			if not _kbd:
				_kbd = true
				for w: W in _wlist:
					w.queue_redraw()
		if event.is_action_pressed(&"ui_cancel") and not event.is_echo():
			if back():
				get_viewport().set_input_as_handled()
			return
		if event is InputEventKey and event.is_pressed() and _scroll_max > 0.0:
			var kc: Key = (event as InputEventKey).keycode
			if kc == KEY_PAGEDOWN:
				_set_scroll(_scroll + _clip.size.y * 0.8)
			elif kc == KEY_PAGEUP:
				_set_scroll(_scroll - _clip.size.y * 0.8)
		return
	var index: int = -2
	var pos: Vector2 = Vector2.ZERO
	var down: bool = false
	var kind: int = 0
	if event is InputEventScreenTouch:
		index = (event as InputEventScreenTouch).index
		pos = (event as InputEventScreenTouch).position
		down = (event as InputEventScreenTouch).pressed
		kind = 1
	elif event is InputEventScreenDrag:
		index = (event as InputEventScreenDrag).index
		pos = (event as InputEventScreenDrag).position
		kind = 2
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.device == InputEvent.DEVICE_ID_EMULATION:
			return
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if mb.pressed and _scroll_max > 0.0:
				var step: float = 46.0 * (-1.0 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0)
				_set_scroll(_scroll + step)
				get_viewport().set_input_as_handled()
			return
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		index = -1
		pos = mb.position
		down = mb.pressed
		kind = 1
		if down and _kbd:
			_kbd = false
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if mm.device == InputEvent.DEVICE_ID_EMULATION or not (mm.button_mask & MOUSE_BUTTON_MASK_LEFT):
			return
		index = -1
		pos = mm.position
		kind = 2
	else:
		return
	if kind == 1 and down and _kbd and index >= 0:
		_kbd = false
	var lp: Vector2 = _to_logical(pos)
	if kind == 1 and down:
		_touch_down(index, lp)
	elif kind == 1:
		_touch_up(index, lp)
	elif kind == 2:
		_touch_move(index, lp)


func _touch_down(index: int, lp: Vector2) -> void:
	var w: W = _pick(lp)
	var absorb: bool = w != null or MODAL.has(_screen) or _screen == &"title"
	if _screen == &"replay" or _screen == &"intro":
		absorb = w != null
	if not absorb:
		return
	get_viewport().set_input_as_handled()
	var e: Dictionary = {"w": w, "start": lp, "last": lp, "mode": &"tap", "in_clip": _clip_l.has_point(lp) and _clip != null}
	if w != null and (w.kind == &"slider" or w.kind == &"scrub"):
		e["mode"] = &"slider"
		_slider_to(w, lp)
	elif w != null:
		w.down = true
		w.queue_redraw()
	_press[index] = e


func _touch_move(index: int, lp: Vector2) -> void:
	if not _press.has(index):
		return
	get_viewport().set_input_as_handled()
	var e: Dictionary = _press[index]
	var mode: StringName = e["mode"]
	if mode == &"slider":
		_slider_to(e["w"], lp)
		return
	if mode == &"tap" and (lp - (e["start"] as Vector2)).length() > 9.0 and bool(e["in_clip"]) and _scroll_max > 0.0:
		e["mode"] = &"scroll"
		if e["w"] != null:
			(e["w"] as W).down = false
			(e["w"] as W).queue_redraw()
		mode = &"scroll"
	elif mode == &"tap" and (lp - (e["start"] as Vector2)).length() > 9.0:
		e["mode"] = &"cancel"
		if e["w"] != null:
			(e["w"] as W).down = false
			(e["w"] as W).queue_redraw()
	if mode == &"scroll":
		_set_scroll(_scroll - (lp.y - (e["last"] as Vector2).y))
	e["last"] = lp


func _touch_up(index: int, lp: Vector2) -> void:
	if not _press.has(index):
		return
	get_viewport().set_input_as_handled()
	var e: Dictionary = _press[index]
	_press.erase(index)
	var w: Variant = e["w"]
	if w == null or not is_instance_valid(w):
		return
	(w as W).down = false
	(w as W).queue_redraw()
	if e["mode"] == &"tap" and _hit_l(w as W).has_point(lp) and (not (w as W).body or _clip_l.has_point(lp)):
		(w as W).activated.emit()


func _slider_to(w: W, lp: Vector2) -> void:
	var r: Rect2 = _lrect(w)
	if w.kind == &"slider":
		_slider_set(w, (lp.x - r.position.x - 8.0) / maxf(1.0, r.size.x - 16.0))
	else:
		_scrub_set(w, (lp.x - r.position.x) / maxf(1.0, r.size.x))


func _set_scroll(y: float) -> void:
	var nv: float = clampf(y, 0.0, _scroll_max)
	if is_equal_approx(nv, _scroll) or _content == null:
		return
	_scroll = nv
	_content.position.y = -_body_off - _scroll
	if _scrollbar != null:
		_scrollbar.queue_redraw()


func _reveal(w: W) -> void:
	if _quiet or not w.body or _scroll_max <= 0.0:
		return
	var top: float = w.position.y
	var bottom: float = w.position.y + w.size.y
	var win_top: float = _scroll + _body_off
	var win_bot: float = win_top + _clip.size.y
	if top < win_top + 6.0:
		_set_scroll(top - _body_off - 6.0)
	elif bottom > win_bot - 6.0:
		_set_scroll(bottom - _body_off - _clip.size.y + 6.0)
