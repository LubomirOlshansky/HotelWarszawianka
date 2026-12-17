## Every menu screen of the 3D padel mode (title, choose venue, play match, practice, settings,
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
## open (a dark veil at quality 0).
extends Control

## A choice the player made. `what` is &"start" {mode, level, venue}, &"venue" {venue}, &"leave",
## &"camera", &"resume", &"quit_match", &"replay", &"highlight", &"last_point", &"rematch",
## &"to_title", &"skip_intro", &"replay_pause", &"replay_seek" {t}, &"replay_speed",
## &"replay_camera", &"replay_exit" or &"setting" {key, value}.
signal chosen(what: StringName, options: Dictionary)

const Icons := preload("res://scripts/padel3d/menu_icons.gd")
const Lang := preload("res://scripts/lang.gd")
const FONT_PATH: String = "res://fonts/padel3d/InterVariable.ttf"
const WORDS_PATH: String = "res://data/dialogue.json"
const GROUP: String = "padel3d"

const LIME: Color = Color("deff55")
const WHITE: Color = Color("fcfcf4")
const INK: Color = Color("11222a")
const MUTED: Color = Color("acbfc2")
const SUB: Color = Color("b4c5c6")
const LABEL: Color = Color("c1d0d2")
const SEG_OFF: Color = Color("c8d6d7")
const CORAL: Color = Color("f6c6b6")
const PANEL: Color = Color(9.0 / 255.0, 24.0 / 255.0, 32.0 / 255.0, 0.61)
const DARK_BTN: Color = Color(11.0 / 255.0, 28.0 / 255.0, 40.0 / 255.0, 0.66)
const DLG_BG: Color = Color(17.0 / 255.0, 35.0 / 255.0, 46.0 / 255.0, 0.97)
const CARD_BG: Color = Color(8.0 / 255.0, 29.0 / 255.0, 37.0 / 255.0, 0.55)
const SEL_BG: Color = Color(223.0 / 255.0, 1.0, 84.0 / 255.0, 0.118)
const EDGE: Color = Color(1, 1, 1, 0.14)
const RULE: Color = Color(1, 1, 1, 0.1)
const GHOST: Color = Color(1, 1, 1, 0.05)
const SELECT_BG: Color = Color("0a1f26")
const FADE_TIME: float = 0.18
const MODAL: Array[StringName] = [&"venues", &"match", &"practice", &"settings", &"help", &"pause", &"result"]
const DEFAULTS: Dictionary = {"move_assist": 1.0, "aim_assist": 1.0, "slow_start": false, "camera": &"follow",
	"guide": true, "sound": true, "voices": true, "haptics": true, "intro": true, "camera_fx": true}
const CAMERAS: Array[StringName] = [&"follow", &"broadcast", &"competitive"]
const VENUES: Array[StringName] = [&"deska", &"palety"]
const TITLE_LINES: Dictionary = {&"deska": ["WTS", "DESKA"], &"palety": ["PALETY", "PADEL"]}
const BLUR_SHADER: String = """shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float amount : hint_range(0.0, 1.0) = 1.0;
uniform float blur : hint_range(0.0, 6.0) = 2.6;
uniform vec4 tint : source_color = vec4(0.03, 0.07, 0.1, 0.42);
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

static var _words: Dictionary = {}

var _info: Dictionary = {}
var _venue: StringName = &"deska"
var _fixed: bool = false
var _quality: int = 2
var _best_target: int = 0
var _streak: int = 0
var _cfg: Dictionary = DEFAULTS.duplicate()
var _match_mode: StringName = &"quick"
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
var _wght_tag: int = 0
var _opsz_tag: int = 0
var _quiet: bool = false
var _focus_id: StringName = &""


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
	_sb.anti_aliasing = true
	_sb.anti_aliasing_size = 0.6
	_ui = Control.new()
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
## best_target, streak.
func setup(info: Dictionary) -> void:
	_info = info
	_venue = StringName(str(info.get("venue", _venue)))
	_fixed = bool(info.get("fixed_venue", _fixed))
	_quality = int(info.get("quality", _quality))
	_best_target = int(info.get("best_target", _best_target))
	_streak = int(info.get("streak", _streak))
	var st: Variant = info.get("settings", null)
	if st is Dictionary:
		for key: Variant in (st as Dictionary):
			_cfg[key] = (st as Dictionary)[key]
	if _screen != &"none":
		_relayout()


## Shows a screen (&"title" &"venues" &"match" &"practice" &"settings" &"help" &"intro" &"pause"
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

static func _load_words() -> void:
	if not _words.is_empty():
		return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(WORDS_PATH))
	if d is Dictionary:
		for l: Variant in (d as Dictionary).get(GROUP, []):
			if l is Array and (l as Array).size() >= 3 and (l as Array)[2] is Dictionary:
				var k: String = str(((l as Array)[2] as Dictionary).get("only", ""))
				if not _words.has(k):
					_words[k] = []
				(_words[k] as Array).append([str((l as Array)[0]), str((l as Array)[1])])


func _w(key: String, repl: Dictionary = {}, index: int = 0) -> String:
	_load_words()
	var row: Array = _words.get(key, [])
	if row.is_empty():
		return key
	var pair: Array = row[mini(index, row.size() - 1)]
	var out: String = Lang.pick(str(pair[0]), str(pair[1]))
	for k: Variant in repl:
		out = out.replace("{%s}" % str(k), str(repl[k]))
	return out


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
	var opsz: int = clampi(roundi(size), 14, 32)
	var key: int = (weight * 100000 + roundi(spacing * 100.0) + 50000) * 64 + opsz
	if _fonts.has(key):
		return _fonts[key]
	var base: Font = null
	if ResourceLoader.exists(FONT_PATH):
		base = load(FONT_PATH) as Font
	if base == null and FileAccess.file_exists(FONT_PATH):
		var ff := FontFile.new()
		if ff.load_dynamic_font(FONT_PATH) == OK:
			base = ff
	if base == null:
		base = ThemeDB.fallback_font
	if _wght_tag == 0:
		_wght_tag = TextServerManager.get_primary_interface().name_to_tag("wght")
	if _opsz_tag == 0:
		_opsz_tag = TextServerManager.get_primary_interface().name_to_tag("opsz")
	var fv := FontVariation.new()
	fv.base_font = base
	fv.variation_opentype = {_wght_tag: weight, _opsz_tag: opsz}
	fv.spacing_glyph = spacing
	_fonts[key] = fv
	return fv


## Width of `text` at `size` px (letter spacing `ls` in em).
func _tw(text: String, size: float, weight: int, ls: float = 0.0) -> float:
	if text.is_empty():
		return 0.0
	return _font(weight, ls * size, size).get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(size)).x


## Draws one line with its em box centred on `cy`. align 0 = `x` is the left edge, 1 = the centre,
## 2 = the right edge. Shrinks to `maxw` when given. Returns the width drawn.
func _put(ci: CanvasItem, text: String, x: float, cy: float, size: float, weight: int, col: Color,
		align: int = 0, ls: float = 0.0, maxw: float = -1.0) -> float:
	if text.is_empty():
		return 0.0
	var fs: float = size
	var width: float = _tw(text, fs, weight, ls)
	if maxw > 0.0 and width > maxw:
		fs = size * maxw / width
		width = maxw
	var left: float = x
	if align == 1:
		left = x - width * 0.5
	elif align == 2:
		left = x - width
	var f: Font = _font(weight, ls * fs, fs)
	ci.draw_string(f, Vector2(left, cy + 0.3635 * fs), text, HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(fs), col)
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
				Color(1, 1, 1, 0.95), 2)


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
	if _quality <= 0:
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
		&"match", &"practice":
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

## Opens the dialog frame: background, title, close button and the clipped scrolling body. Returns
## the inner width. `content_h` is the height of the whole dialog from its top to its bottom edge.
func _frame(title: String, dw: float, content_h: float, close_id: StringName = &"back") -> float:
	var sf: Rect2 = _safe_l()
	var width: float = minf(dw, sf.size.x - 24.0)
	var avail: float = sf.size.y - 30.0
	var dh: float = content_h if content_h <= avail + 22.0 else avail
	var x: float = sf.position.x + (sf.size.x - width) * 0.5
	var y: float = maxf(sf.position.y + 15.0, sf.position.y + (sf.size.y - dh) * 0.5)
	_dlg = Rect2(x, y, width, dh)
	var pad: float = _pd(21.0, 30.0)
	_body_off = _pd(54.0, 68.0)
	var bg: W = _mk(&"dialog", &"", _dlg)
	bg.rad = 18.0
	var clip_h: float = dh - _body_off - 5.0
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
	var tcy: float = _pd(33.95, 48.05)
	var tw: W = _txt(false, title, x + pad, y + tcy, _pd(23.0, 29.0), 700, WHITE, 0, -0.058, width - pad * 2.0 - 48.0)
	tw.position.y = y + tcy - tw.size.y * 0.5
	var cb: W = _mk(&"circle", close_id, Rect2(x + width - pad - 36.0, y + _pd(16.0, 30.0), 36.0, 36.0), false, true)
	cb.icon = &"close"
	cb.fs = 14.0
	cb.col = GHOST
	if _scroll_max > 0.0:
		_scrollbar = _mk(&"scrollbar", &"", Rect2(x + width - 7.0, y + _body_off, 3.0, clip_h))
	return width - pad * 2.0


## A body widget at dialog-relative coordinates.
func _bw(kind: StringName, id: StringName, rect: Rect2, focus: bool = false) -> W:
	return _mk(kind, id, rect, true, focus)


func _btn(kind: StringName, id: StringName, text: String, rect: Rect2, icon: StringName = &"") -> W:
	var w: W = _bw(kind, id, rect, true)
	w.text = text
	w.icon = icon
	w.fs = 16.0
	w.rad = 12.0
	return w


# --- title -------------------------------------------------------------------------------------

## The title's words stand on a shade from the left and from the bottom edge.
func _shade(from: Vector2, to: Vector2, alpha: float) -> void:
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(0.02, 0.08, 0.13, alpha), Color(0.02, 0.08, 0.13, 0.0)])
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
	var btn: float = 44.0 * k if big else 36.0
	var gap: float = 10.0 * k if big else 6.0
	# Venue button with the round badge: city on top, club under it.
	var club: String = _w("club_%s" % String(_venue))
	var city: String = _w("city")
	var nsz: float = _vk(16.0, 21.0)
	var csz: float = _vk(7.0, 9.0)
	var tx: float = _vk(46.0, 55.0)
	var vw: float = tx + maxf(_tw(city, nsz, 750, -0.06), _tw(club, csz, 700, 0.21)) + (14.0 if _fixed else 40.0)
	var vh: float = _vk(34.0, 43.0)
	var v: W = _mk(&"venues", &"venues", Rect2(mx, my, maxf(vw, _vk(149.4, 178.3)), vh), false, not _fixed)
	v.enabled = not _fixed
	v.fs = nsz
	v.text = city
	v.sub = club
	v.lh = tx
	v.rad = 8.0
	v.on = _fixed
	v.tag = csz
	# Sound and settings circles on the right (the third slot, full screen, stays empty).
	var ty: float = my - (0.5 * k if big else 1.0)
	var slot: float = redge - btn
	var set_b: W = _mk(&"circle", &"settings", Rect2(slot - gap - btn, ty, btn, btn), false, true)
	set_b.icon = &"gear"
	set_b.col = PANEL
	set_b.fs = btn
	var snd: W = _mk(&"circle", &"sound", Rect2(slot - gap - btn - gap - btn, ty, btn, btn), false, true)
	snd.icon = &"sound_on" if bool(_cfg.get("sound", true)) else &"sound_off"
	snd.col = PANEL
	snd.fs = btn
	# The big slanted two-line name.
	var h1: W = _mk(&"h1", &"", Rect2(mx - _vk(1.6, 2.7), _vk(91.5 * s, 216.8), _vk(253.9 * s, 476.3), _vk(112.3 * s, 210.6)))
	h1.tag = TITLE_LINES.get(_venue, TITLE_LINES[&"deska"])
	h1.fs = _vk(s, k)
	var pw: float = _vk(273.0 * s, 417.3)
	var ph: float = _vk(42.9 * s, 67.6)
	var py: float = _vk(219.4 * s, 470.4)
	var play: W = _mk(&"primary", &"match", Rect2(mx, py, pw, ph), false, true)
	play.text = _w("play")
	play.icon = &"arrow"
	play.fs = _vk(17.0, 22.752)
	play.rad = 8.0
	play.align = 0
	var by: float = _vk(269.3 * s, 549.0)
	var bw: float = _vk(133.0 * s, 203.1)
	var bh: float = _vk(37.0 * s, 55.5)
	var bx2: float = _vk(140.0 * s, 214.2)
	var lv: W = _mk(&"dark", &"leave", Rect2(mx, by, bw, bh), false, true)
	lv.text = _w("leave")
	lv.icon = &"pin"
	lv.fs = _vk(13.0, 16.848)
	lv.rad = 8.0
	var pr: W = _mk(&"dark", &"practice", Rect2(mx + bx2, by, bw, bh), false, true)
	pr.text = _w("practice")
	pr.icon = &"target"
	pr.fs = _vk(13.0, 16.848)
	pr.rad = 8.0
	# How to play bottom left, camera view bottom right.
	var hf: float = _vk(12.0, 14.0)
	var hh: float = _vk(31.0, 45.0)
	var hw: float = maxf(_vk(96.3, 111.9), _vk(30.0, 36.0) + _tw(_w("howto"), hf, 650, -0.02))
	var hy: float = _view.y - (my - 1.0) - hh if not big else minf(727.8 * k, _view.y - my - hh)
	var hb: W = _mk(&"textbtn", &"help", Rect2(mx, hy, hw, hh), false, true)
	hb.text = _w("howto")
	hb.icon = &"gamepad"
	hb.fs = hf
	var vf: float = _vk(12.0, 13.0)
	var view_name: String = str(_data.get("view", ""))
	if view_name.is_empty():
		view_name = _w("view")
	var aw: float = maxf(_vk(155.9, 163.1), 52.0 + _tw(view_name, vf, 650, -0.02) + 26.0)
	var ah: float = _vk(29.8, 41.2)
	var ay: float = _view.y - my + 0.4 - ah if not big else minf(729.7 * k, _view.y - my - ah)
	var an: W = _mk(&"pill", &"camera", Rect2(redge - aw, ay, aw, ah), false, true)
	an.text = view_name
	an.icon = &"camera"
	an.fs = vf
	an.rad = 26.0


# --- venues ------------------------------------------------------------------------------------

func _build_venues() -> void:
	var vw: float = 476.0 if _big else minf(740.0, _safe_l().size.x - 24.0)
	var cw: float = 416.0 if _big else (vw - 42.0 - 15.0) * 0.5
	var chh: float = 105.0 if _big else 93.4
	var ch: float = (74.0 + chh * 2.0 + 22.2) if _big else (59.0 + chh + 14.4)
	_frame(_w("choose_venue"), vw, ch)
	var pad: float = _pd(21.0, 30.0)
	for i: int in VENUES.size():
		var v: StringName = VENUES[i]
		var x: float = pad if _big else pad + float(i) * (cw + 15.0)
		var y: float = 74.0 + float(i) * chh if _big else 59.0
		var c: W = _bw(&"vcard", v, Rect2(x, y, cw, chh), not _fixed or v == _venue)
		c.on = v == _venue
		c.enabled = not _fixed
		c.tag = v
		c.fs = 20.0 if _big else 17.0


# --- play match and practice --------------------------------------------------------------------

func _build_play(practice: bool) -> void:
	var pad: float = _pd(21.0, 30.0)
	var iw: float = _pd(478.0, 380.0)
	var width: float = minf(_pd(520.0, 440.0), _safe_l().size.x - 24.0)
	iw = width - pad * 2.0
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
	# Card sizes first, so the dialog knows its height.
	var cw: float = (iw - 9.6) * 0.5 if not _big else iw
	var heights: Array[float] = []
	var sub_lines: Array[PackedStringArray] = []
	var inner: float = (cw - 30.0) if not _big else (cw - 75.0)
	var sfs: float = _pd(11.0, 13.0)
	var slh: float = _pd(16.3, 19.2)
	for i: int in 3:
		var lines: PackedStringArray = _wrap(subs[i], sfs, 500, inner)
		sub_lines.append(lines)
		var h: float = maxf(_pd(60.0, 61.2), _pd(31.5, 31.0) + slh * float(lines.size()) + _pd(10.5, 11.0))
		heights.append(h)
	var ys: Array[float] = []
	var xs: Array[float] = []
	var cy0: float = _pd(118.0, 143.0)
	var bottom: float = cy0
	if _big:
		var yy: float = cy0
		for i: int in 3:
			ys.append(yy)
			xs.append(pad)
			yy += heights[i] + 8.1
		bottom = yy - 8.1
	else:
		ys = [cy0, cy0, cy0 + maxf(heights[0], heights[1]) + 8.0]
		xs = [pad, pad + cw + 9.6, pad]
		bottom = ys[2] + heights[2]
	var lab_y: float = bottom + _pd(11.0, 23.7)
	var seg_y: float = lab_y + _pd(23.0, 27.0)
	var start_y: float = lab_y + _pd(68.6, 90.0)
	var bh: float = _pd(38.0, 49.0)
	var set_y: float = start_y + (_pd(-2.6, 61.0))
	var end_y: float = start_y + bh if not _big else set_y + bh
	var ch: float = end_y + _pd(16.0, 30.0)
	_frame(_w("practice" if practice else "play"), _pd(520.0, 440.0), ch)
	# Venue row.
	var vr: W = _bw(&"vrow", &"venue", Rect2(pad, _pd(56.0, 70.0), iw, _pd(54.0, 65.0)), not _fixed)
	vr.tag = _venue
	vr.enabled = not _fixed
	vr.text = _venue_name(_venue)
	vr.sub = _w("venue")
	# Mode cards.
	for i: int in 3:
		var c: W = _bw(&"card", keys[i], Rect2(xs[i], ys[i], cw, heights[i]), true)
		c.text = titles[i]
		c.lines = sub_lines[i]
		c.on = cur == keys[i]
		if _big:
			c.icon = [&"racket", &"target", &"trophy"][i]
		c.fs = sfs
		c.lh = slh
	# Difficulty.
	_txt(true, _w("difficulty").to_upper(), pad, lab_y + 6.5, 11.0, 750, LABEL, 0, 0.13)
	_segments(pad, seg_y - 4.0, iw, [_w("lvl0"), _w("lvl1"), _w("lvl2")], _level, &"lvl")
	# Start and settings.
	if _big:
		var st: W = _btn(&"primary", &"start", _w("start_practice" if practice else "start_match"), Rect2(pad, start_y, iw, bh), &"arrow")
		st.align = 1
		var se: W = _btn(&"secondary", &"settings", _w("practice_settings" if practice else "match_settings"), Rect2(pad, set_y, iw, bh), &"gear")
		se.fs = 16.0
	else:
		var sw: float = 277.2 * (iw / 478.0)
		var st2: W = _btn(&"primary", &"start", _w("start_practice" if practice else "start_match"), Rect2(pad, start_y, sw, bh), &"arrow")
		st2.align = 1
		var se2: W = _btn(&"secondary", &"settings", _w("practice_settings" if practice else "match_settings"),
				Rect2(pad + sw + 9.6, start_y - 2.6, iw - sw - 9.6, bh), &"gear")
		se2.fs = 13.0


## The segmented control: a dark track with the chosen option lit. Options are `bw` wide.
func _segments(x: float, y: float, iw: float, labels: Array[String], chosen_i: int, prefix: String) -> void:
	var th: float = _pd(38.0, 45.0)
	var tr: W = _bw(&"track", &"", Rect2(x, y, iw, th))
	tr.rad = 12.0
	var gap: float = 3.0
	var n: int = labels.size()
	var sw: float = (iw - 8.0 - gap * float(n - 1)) / float(n)
	var sh: float = _pd(30.0, 37.0)
	for i: int in n:
		var id: StringName = StringName("%s%d" % [prefix, i])
		var sg: W = _bw(&"seg", id, Rect2(x + 4.0 + float(i) * (sw + gap), y + 4.0, sw, sh), true)
		sg.text = labels[i]
		sg.on = i == chosen_i
		sg.rad = 9.0
		sg.fs = 13.0
		sg.tag = i


# --- settings ----------------------------------------------------------------------------------

func _build_settings() -> void:
	var big: bool = _big
	var pad: float = _pd(21.0, 30.0)
	var width: float = minf(_pd(520.0, 440.0), _safe_l().size.x - 24.0)
	var iw: float = width - pad * 2.0
	var half: float = 234.2 * (iw / 478.0)
	var rows_y: float = 0.0
	var done_y: float = 0.0
	if big:
		done_y = 681.0
	else:
		done_y = 327.0
	var ch: float = done_y + _pd(38.0, 49.0) + _pd(16.0, 30.0)
	_frame(_w("settings"), _pd(520.0, 440.0), ch)
	_txt(true, _w("assist").to_upper(), pad, _pd(69.5, 95.5), 11.0, 750, LABEL, 0, 0.13)
	var fs: float = 14.0
	# Sliders.
	var sy: float = _pd(82.0, 112.0)
	var rh: float = _pd(29.0, 49.0)
	for i: int in 2:
		var key: String = "move_assist" if i == 0 else "aim_assist"
		var id: StringName = &"move" if i == 0 else &"aim"
		var y: float = sy + float(i) * rh
		_bw(&"rule", &"", Rect2(pad, y + rh - 1.0, iw, 1.0))
		_txt(true, _w(key), pad, y + rh * 0.5, fs, 500, WHITE)
		var slw: float = 171.0 if big else 215.1 * (iw / 478.0)
		var sl: W = _bw(&"slider", id, Rect2(pad + iw - slw, y + (rh - 16.0) * 0.5, slw, 16.0), true)
		sl.val = clampf(float(_cfg.get(key, 1.0)), 0.0, 1.0)
		sl.tag = key
		sl.nudge = true
		sl.nudged.connect(_nudge.bind(sl))
		sl.text = "%d%%" % roundi(sl.val * 100.0)
		_valtxt[id] = _txt(true, sl.text, pad + _pd(145.0, 118.0), y + rh * 0.5, fs, 500, WHITE)
	rows_y = sy + rh * 2.0
	# Slow start (half row on compact, full row on big).
	var sw: float = half if not big else iw
	var rh2: float = _pd(34.0, 54.0)
	_toggle_row(&"slow", "slow_start", _w("slow_start", {"level": _level_name()}), pad, rows_y, sw, rh2)
	rows_y += rh2
	# Camera select.
	var rh3: float = _pd(39.0, 73.0)
	_bw(&"rule", &"", Rect2(pad, rows_y + rh3 - 1.0, iw, 1.0), false)
	_txt(true, _w("camera"), pad, rows_y + rh3 * 0.5, fs, 500, WHITE)
	var cam: StringName = StringName(str(_cfg.get("camera", &"follow")))
	var labels: Dictionary = {&"follow": _w("cam_follow"), &"broadcast": _w("cam_broadcast"), &"competitive": _w("cam_competitive")}
	var sel_w: float = maxf(_pd(128.0, 128.0), _tw(String(labels[cam]), fs, 500) + 44.0)
	for c: StringName in CAMERAS:
		sel_w = maxf(sel_w, _tw(String(labels[c]), fs, 500) + 44.0)
	var sel_h: float = _pd(30.0, 44.0)
	var sel: W = _bw(&"select", &"camera", Rect2(pad + iw - sel_w, rows_y + (rh3 - sel_h) * 0.5, sel_w, sel_h), true)
	sel.text = String(labels[cam])
	sel.rad = 12.0
	sel.fs = fs
	sel.nudge = true
	sel.nudged.connect(_nudge.bind(sel))
	rows_y += rh3
	# The six switches.
	var tg: Array = [[&"guide", "guide"], [&"sound", "sound"], [&"voices", "voices"], [&"haptics", "haptics"],
			[&"intro", "intro"], [&"fx", "camera_fx"]]
	for i: int in tg.size():
		var id2: StringName = tg[i][0]
		var key2: String = tg[i][1]
		if big:
			_toggle_row(id2, key2, _w(key2 if id2 != &"fx" else "camera_fx"), pad, rows_y + float(i) * 54.0, iw, 54.0)
		else:
			_toggle_row(id2, key2, _w(key2), pad + float(i % 2) * half, rows_y + float(i / 2) * 34.0, half, 34.0)
	var dn: W = _btn(&"primary", &"done", _w("done"), Rect2(pad, done_y, iw, _pd(38.0, 49.0)))
	dn.align = 1


func _toggle_row(id: StringName, key: String, label: String, x: float, y: float, w: float, h: float) -> void:
	var t: W = _bw(&"toggle", id, Rect2(x, y, w, h), true)
	t.text = label
	t.on = bool(_cfg.get(key, false))
	t.tag = key
	t.fs = 14.0 if (_big or w > 300.0) else 12.0
	t.val = 9.0 if not _big else 3.0


# --- how to play -------------------------------------------------------------------------------

func _build_help() -> void:
	var pad: float = _pd(21.0, 30.0)
	var width: float = minf(_pd(520.0, 440.0), _safe_l().size.x - 24.0)
	var iw: float = width - pad * 2.0
	var tabs: Array[String] = [_w("tab_touch"), _w("tab_keys"), _w("tab_pad")]
	var pre: String = ["touch", "keys", "pad"][_help_tab]
	var rows: Array[String] = ["h_move", "h_hit", "h_lob", "h_special"]
	var rkeys: Array[String] = ["%s_move" % pre, "%s_hit" % pre, "%s_lob" % pre, "%s_special" % pre]
	var dwid: float = iw * 0.59 if not _big else iw * 0.6
	var dfs: float = 13.0
	var dlh: float = 19.2
	var intro_lines: PackedStringArray = _wrap(_w("help_intro"), 14.0, 500, iw)
	var y: float = _pd(69.0, 92.0) + 19.6 * float(intro_lines.size() - 1) * 0.0
	var tab_y: float = _pd(106.5, 100.0) + (19.6 * float(maxi(0, intro_lines.size() - 2)))
	var row_ys: Array[float] = []
	var row_hs: Array[float] = []
	var descs: Array[PackedStringArray] = []
	var ry: float = tab_y + _pd(38.0, 45.0) + _pd(0.0, 4.0)
	for i: int in 4:
		var dl: PackedStringArray = _wrap(_w(rkeys[i]), dfs, 500, dwid)
		descs.append(dl)
		var rh: float = dlh * float(dl.size()) + 15.0
		row_ys.append(ry)
		row_hs.append(rh)
		ry += rh
	var cue: PackedStringArray = _wrap(_w("h_cue"), dfs, 500, iw)
	var cue_y: float = ry + 12.0
	var done_y: float = cue_y + dlh * float(cue.size()) + 14.0
	var ch: float = done_y + _pd(38.0, 49.0) + _pd(16.0, 30.0)
	_frame(_w("howto"), _pd(520.0, 440.0), ch)
	var it: W = _bw(&"text", &"", Rect2(pad, y - 10.0, iw, 19.6 * float(intro_lines.size())))
	it.lines = intro_lines
	it.fs = 14.0
	it.weight = 500
	it.col = Color("a9bcc0")
	it.lh = 19.6
	_segments(pad, tab_y, iw, tabs, _help_tab, &"tab")
	for i: int in 4:
		_bw(&"rule", &"", Rect2(pad, row_ys[i] + row_hs[i] - 1.0, iw, 1.0))
		_txt(true, _w(rows[i]), pad, row_ys[i] + row_hs[i] * 0.5, 15.0, 650, WHITE, 0, -0.02)
		var dt: W = _bw(&"text", &"", Rect2(pad + iw - dwid, row_ys[i] + 7.4, dwid, dlh * float(descs[i].size())))
		dt.lines = descs[i]
		dt.fs = dfs
		dt.weight = 500
		dt.col = MUTED
		dt.lh = dlh
		dt.align = 2
	var ct: W = _bw(&"text", &"", Rect2(pad, cue_y, iw, dlh * float(cue.size())))
	ct.lines = cue
	ct.fs = dfs
	ct.weight = 500
	ct.col = MUTED
	ct.lh = dlh
	var dn: W = _btn(&"primary", &"done", _w("done"), Rect2(pad, done_y, iw, _pd(38.0, 49.0)))
	dn.align = 1


# --- pause -------------------------------------------------------------------------------------

func _build_pause() -> void:
	_sure = false
	var pad: float = _pd(21.0, 30.0)
	var width: float = minf(_pd(520.0, 440.0), _safe_l().size.x - 24.0)
	var iw: float = width - pad * 2.0
	var bh: float = _pd(38.0, 49.0)
	var step: float = _pd(47.0, 61.0)
	var y0: float = _pd(99.2, 140.2)
	var ch: float = y0 + step * 4.0 + bh + _pd(16.0, 30.0)
	_frame(_w("paused"), _pd(520.0, 440.0), ch)
	var rcy: float = _pd(72.6, 93.6)
	_txt(true, _w("longest"), pad, rcy, 15.0, 500, WHITE, 0, -0.02)
	_txt(true, _shots(int(_data.get("longest", 0))), pad + iw, rcy, 13.0, 500, MUTED, 2)
	_bw(&"rule", &"", Rect2(pad, y0 - _pd(9.1, 12.0), iw, 1.0))
	var b0: W = _btn(&"primary", &"resume", _w("resume"), Rect2(pad, y0, iw, bh), &"arrow")
	b0.align = 1
	var b1: W = _btn(&"secondary", &"replay", _w("replay"), Rect2(pad, y0 + step, iw, bh), &"replay")
	b1.fs = 16.0
	var b2: W = _btn(&"secondary", &"settings", _w("settings"), Rect2(pad, y0 + step * 2.0, iw, bh), &"gear")
	b2.fs = 16.0
	var b3: W = _btn(&"secondary", &"help", _w("howto"), Rect2(pad, y0 + step * 3.0, iw, bh), &"gamepad")
	b3.fs = 16.0
	var b4: W = _btn(&"quit", &"quit", _w("quit"), Rect2(pad, y0 + step * 4.0, iw, bh))
	b4.align = 1


# --- result ------------------------------------------------------------------------------------

func _build_result() -> void:
	var pad: float = _pd(21.0, 30.0)
	var width: float = minf(_pd(520.0, 440.0), _safe_l().size.x - 24.0)
	var iw: float = width - pad * 2.0
	var won: bool = bool(_data.get("won", false))
	var story: bool = bool(_data.get("story", false))
	var lvl: int = int(_data.get("level", _level))
	var mode: StringName = StringName(str(_data.get("mode", &"quick")))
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
	var bh: float = _pd(38.0, 49.0)
	var gap: float = _pd(9.0, 12.0)
	var rpitch: float = _pd(34.2, 40.0)
	var r0: float = _pd(86.7, 108.0)
	var reason: String = str(_data.get("reason", ""))
	if not reason.is_empty():
		var rk: String = "r_" + reason.to_lower().replace(" ", "_")
		reason = _w(rk) if _words.has(rk) else reason
	var y: float = r0 + rpitch * float(rows.size())
	var has_an: bool = not analysis.is_empty()
	var an_y: float = y
	if has_an:
		y += _pd(30.0, 36.0)
		if _analysis_open:
			y += 26.0 * float(analysis.size()) + 6.0
	else:
		y += 4.0
	var btns: Array = [[&"highlight", "highlight", &"replay", &"secondary"], [&"last_point", "last_point", &"replay", &"secondary"]]
	if _data.has("rows"):
		btns.clear()
	if not story:
		btns.append([&"rematch", "rematch", &"arrow", &"primary"])
		if won and lvl < 2 and not _data.has("rows"):
			btns.append([&"harder", "harder", &"", &"secondary"])
	btns.append([&"to_title", "to_title", &"", &"secondary"])
	var by0: float = y + _pd(0.0, 2.0)
	var ch: float = by0 + (bh + gap) * float(btns.size()) - gap + _pd(16.0, 30.0)
	_frame(str(_data.get("title", _w("victory" if won else "defeat"))), _pd(520.0, 440.0), ch, &"home")
	_txt(true, reason, pad, _pd(69.0, 92.0), 14.0, 500, Color("a9bcc0"))
	for i: int in rows.size():
		var ry: float = r0 + rpitch * float(i)
		_txt(true, str(rows[i][0]), pad, ry + rpitch * 0.5 - 0.5, 15.0, 500, WHITE, 0, -0.02)
		_txt(true, str(rows[i][1]), pad + iw, ry + rpitch * 0.5 - 0.5, 13.0, 500, MUTED, 2)
		_bw(&"rule", &"", Rect2(pad, ry + rpitch - 1.0, iw, 1.0))
	if has_an:
		var dsc: W = _bw(&"disclose", &"analysis", Rect2(pad, an_y, iw, _pd(30.0, 36.0)), true)
		dsc.text = _w("analysis")
		dsc.on = _analysis_open
		if _analysis_open:
			for i: int in analysis.size():
				var row: Array = analysis[i] as Array
				var lab: String = str(row[0])
				var lk: String = "a_" + lab
				var yy: float = an_y + _pd(30.0, 36.0) + 26.0 * float(i) + 13.0
				_txt(true, _w(lk) if _words.has(lk) else lab, pad + 18.0, yy, 13.0, 500, WHITE)
				_txt(true, "%s – %s" % [str(row[1]), str(row[2])], pad + iw, yy, 13.0, 500, MUTED, 2)
	for i: int in btns.size():
		var b: Array = btns[i]
		var txt: String = _w(str(b[1]), {"level": _w("lvl%d" % clampi(lvl + 1, 0, 2))})
		var bt: W = _btn(b[3], b[0], txt, Rect2(pad, by0 + (bh + gap) * float(i), iw, bh), b[2])
		bt.align = 1 if b[3] == &"primary" else 0
		bt.fs = 16.0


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
	var title: String = _venue_name(venue)
	var us: String = str(_data.get("us", ""))
	var them: String = str(_data.get("them", ""))
	var big: bool = _big
	var tf: float = 48.0 if big else 33.76 * s
	var rf: float = 13.0 if big else 10.0
	var ffs: float = 19.44 if big else 15.0
	var fh: float = 42.3 if big else 37.3
	var pad_t: float = 20.6 if big else 17.0
	var rh: float = 19.2 if big else 14.8
	var tg: float = 3.1 if big else 3.0
	var th: float = tf * 1.1667 if big else tf * 1.185
	var pad_b: float = 18.2 if big else 17.8
	var tx: float = 26.0
	var sw: float = maxf(_tw(tag, rf, 700, 0.13), _tw(title, tf, 700, -0.05)) + tx * 2.0
	var vs: String = _w("vs")
	var fw: float = 24.0 * 2.0 + _tw(us, ffs, 750, -0.04) + 16.0 + _tw(vs, 11.0, 750, 0.03) + 16.0 + _tw(them, ffs, 750, -0.04)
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
	var skw: float = 88.1
	var sk: W = _mk(&"pill", &"skip", Rect2(redge - maxf(skw, _tw(_w("skip"), 12.0, 650, -0.02) + 62.0), my - 1.0 if not big else 37.3 * _k, maxf(skw, _tw(_w("skip"), 12.0, 650, -0.02) + 62.0), 39.0), false, true)
	sk.text = _w("skip")
	sk.fs = 12.0
	sk.rad = 26.0
	sk.icon = &""


# --- replay bar --------------------------------------------------------------------------------

func _build_replay() -> void:
	var sf: Rect2 = _safe_l()
	var bw: float = minf(610.0, sf.size.x - 24.0)
	var bh: float = 50.0
	var bx: float = sf.position.x + (sf.size.x - bw) * 0.5
	var by: float = _view.y - (0.0459 if _big else 0.047) * _view.y - bh
	var bar: W = _mk(&"repbar", &"", Rect2(bx, by, bw, bh))
	bar.rad = 7.0
	var fz: W = _mk(&"rbtn", &"freeze", Rect2(bx + 18.0, by + 8.0, 30.0, 34.0), false, true)
	fz.icon = &"pause"
	_rep_w[&"freeze"] = fz
	var scw: float = maxf(80.0, bw - 350.0)
	var sc: W = _mk(&"scrub", &"scrub", Rect2(bx + 65.0, by + 12.5, scw, 25.0), false, true)
	sc.nudge = true
	sc.nudged.connect(_nudge.bind(sc))
	_rep_w[&"scrub"] = sc
	var cx: float = bx + 65.0 + scw + 17.0
	var clk: W = _mk(&"rclock", &"", Rect2(cx, by + 17.0, 52.0, 15.0))
	_rep_w[&"clock"] = clk
	var cam: W = _mk(&"rbtn", &"replay_cam", Rect2(cx + 63.0, by + 8.0, 30.0, 34.0), false, true)
	cam.icon = &"camera"
	var sp: W = _mk(&"rbtn", &"speed", Rect2(cx + 108.0, by + 8.0, 36.0, 34.0), false, true)
	sp.icon = &"speed"
	_rep_w[&"speed"] = sp
	var ex_txt: String = _w("replay_exit")
	var exw: float = _tw(ex_txt, 14.0, 650, -0.02) + 28.0
	var ex: W = _mk(&"rbtn", &"exit", Rect2(bx + bw - 18.0 - exw, by + 8.0, exw, 34.0), false, true)
	ex.text = ex_txt
	ex.icon = &"close"
	var tg: W = _mk(&"reptag", &"", Rect2(maxf(0.058 * _view.x if not _big else 73.4 * _k, sf.position.x + 16.0),
			maxf(0.0495 * _view.y if not _big else 37.8 * _k, sf.position.y + 10.0) - 0.8, 118.0, 42.0))
	tg.text = _w("replay_tag")
	tg.size.x = maxf(118.0, _tw(tg.text, 12.0, 750, 0.2) + 64.0)
	tg.rad = 10.0


# --- painting ----------------------------------------------------------------------------------

func _paint(w: W) -> void:
	var r := Rect2(Vector2.ZERO, w.size)
	var dn: bool = w.down
	match w.kind:
		&"dialog":
			for i: int in 4:
				_rr(w, r.grow(float(i) * 3.0 + 1.0), Color(0, 0, 0, 0.07), 18.0 + float(i) * 3.0)
			_rr(w, r, DLG_BG, 18.0, Color(1, 1, 1, 0.13), 1)
		&"text":
			_paint_text(w)
		&"rule":
			w.draw_rect(r, RULE)
		&"scrollbar":
			if _scroll_max > 0.0:
				var th: float = maxf(24.0, r.size.y * (r.size.y / (r.size.y + _scroll_max)))
				var ty: float = (r.size.y - th) * (_scroll / _scroll_max)
				_rr(w, Rect2(0.0, ty, 3.0, th), Color(1, 1, 1, 0.22), 1.5)
		&"circle":
			var c: Vector2 = r.get_center()
			var rad: float = r.size.x * 0.5 * (0.92 if dn else 1.0)
			var bg: Color = w.col
			w.draw_circle(c, rad, bg, true, -1.0, true)
			w.draw_arc(c, rad - 0.5, 0.0, TAU, 40, Color(1, 1, 1, 0.22 if bg == GHOST else 0.12), 1.0, true)
			Icons.draw(w, w.icon, c, 18.5 if r.size.x <= 40.0 else r.size.x * 0.46, WHITE, 1.6)
			_ring(w, rad)
		&"primary":
			_rr(w, r, LIME.darkened(0.08) if dn else LIME, w.rad)
			var tw: float = _tw(w.text, w.fs, 750, -0.02)
			var isz: float = w.fs * 1.3 if w.align == 0 else w.fs * 1.15
			if w.align == 0:
				_put(w, w.text, w.fs * 1.15, r.size.y * 0.5, w.fs, 750, INK, 0, -0.02)
				Icons.draw(w, w.icon, Vector2(r.size.x - w.fs * 1.9, r.size.y * 0.5), isz, INK, 2.0)
			else:
				var gw: float = tw + (isz + 10.0 if w.icon != &"" else 0.0)
				var gx: float = (r.size.x - gw) * 0.5
				_put(w, w.text, gx, r.size.y * 0.5, w.fs, 750, INK, 0, -0.02)
				if w.icon != &"":
					Icons.draw(w, w.icon, Vector2(gx + tw + 10.0 + isz * 0.5, r.size.y * 0.5), isz, INK, 2.0)
			_ring(w, w.rad)
		&"secondary", &"dark":
			var fill: Color = GHOST if w.kind == &"secondary" else DARK_BTN
			if dn:
				fill = fill.lightened(0.12)
			_rr(w, r, fill, w.rad, Color(1, 1, 1, 0.16 if w.kind == &"secondary" else 0.2), 1)
			var isz2: float = w.fs * 1.25
			var tw2: float = _tw(w.text, w.fs, 650, -0.02)
			var maxw: float = r.size.x - 20.0 - (isz2 + 10.0 if w.icon != &"" else 0.0)
			var shown: float = minf(tw2, maxw)
			var gw2: float = shown + (isz2 + 10.0 if w.icon != &"" else 0.0)
			var gx2: float = (r.size.x - gw2) * 0.5
			if w.icon != &"":
				Icons.draw(w, w.icon, Vector2(gx2 + isz2 * 0.5, r.size.y * 0.5), isz2, WHITE, 1.6)
				gx2 += isz2 + 10.0
			_put(w, w.text, gx2, r.size.y * 0.5, w.fs, 650, WHITE, 0, -0.02, maxw)
			_ring(w, w.rad)
		&"quit":
			_put(w, w.text, r.size.x * 0.5, r.size.y * 0.5, w.fs, 650, CORAL, 1, -0.02, r.size.x - 10.0)
			if dn:
				_rr(w, r, Color(1, 1, 1, 0.05), w.rad)
			_ring(w, w.rad)
		&"textbtn":
			var isz3: float = w.fs * 1.5
			Icons.draw(w, w.icon, Vector2(isz3 * 0.5, r.size.y * 0.5), isz3, WHITE, 1.6)
			_put(w, w.text, isz3 + w.fs * 0.9, r.size.y * 0.5, w.fs, 650, WHITE, 0, -0.02)
			_ring(w, 8.0)
		&"pill":
			_rr(w, r, Color(PANEL.r, PANEL.g, PANEL.b, 0.85 if dn else PANEL.a), w.rad, Color(1, 1, 1, 0.12), 1)
			var cy: float = r.size.y * 0.5
			if w.icon != &"":
				Icons.draw(w, w.icon, Vector2(26.8, cy), 17.0, WHITE, 1.5)
				_put(w, w.text, 46.8, cy, w.fs, 650, WHITE, 0, -0.02)
				Icons.draw(w, &"chevron_right", Vector2(r.size.x - 25.0, cy), 12.0, WHITE, 1.5)
			else:
				_put(w, w.text, 19.0, cy, w.fs, 650, WHITE, 0, -0.02)
				Icons.draw(w, &"chevron_right", Vector2(r.size.x - 25.0, cy), 12.0, WHITE, 1.5)
			_ring(w, w.rad)
		&"venues":
			var by: float = r.size.y
			Icons.badge(w, Vector2(17.0 * (w.lh / 46.0 if w.lh > 0.0 else 1.0), by * 0.49), by * 0.49, LIME, INK)
			_put(w, w.text, w.lh, by * 0.315, w.fs, 750, WHITE, 0, -0.06)
			_put(w, w.sub, w.lh, by * 0.81, float(w.tag), 700, WHITE, 0, 0.21)
			if w.enabled:
				Icons.draw(w, &"chevron_down", Vector2(r.size.x - 14.0, by * 0.52), 15.0, WHITE, 1.6)
			_ring(w, 10.0)
		&"h1":
			_paint_h1(w)
		&"track":
			_rr(w, r, Color(0.0, 0.03, 0.05, 0.3), w.rad)
		&"seg":
			if w.on:
				_rr(w, r, SEL_BG, w.rad, Color(LIME.r, LIME.g, LIME.b, 0.85), 1)
			elif dn:
				_rr(w, r, Color(1, 1, 1, 0.06), w.rad)
			_put(w, w.text, r.size.x * 0.5, r.size.y * 0.5, w.fs, 650, LIME if w.on else SEG_OFF, 1, -0.02, r.size.x - 10.0)
			_ring(w, w.rad)
		&"card":
			_paint_card(w)
		&"vrow":
			_paint_vrow(w)
		&"vcard":
			_paint_vcard(w)
		&"toggle":
			var bx: float = r.size.x - w.val - 19.0
			_put(w, w.text, 0.0, r.size.y * 0.5, w.fs, 500, WHITE if w.enabled else MUTED, 0, 0.0, bx - 10.0)
			w.draw_rect(Rect2(0.0, r.size.y - 1.0, r.size.x, 1.0), RULE)
			var box := Rect2(bx, (r.size.y - 19.0) * 0.5, 19.0, 19.0)
			if w.on:
				_rr(w, box, LIME, 4.0)
				Icons.draw(w, &"check", box.get_center(), 13.0, INK, 2.2)
			else:
				_rr(w, box, Color("3b3b3b"), 4.0, Color(1, 1, 1, 0.3), 1)
			_ring(w, 6.0, 0.0)
		&"slider":
			var cy2: float = r.size.y * 0.5
			var tx0: float = 8.0
			var tx1: float = r.size.x - 8.0
			var tcx: float = tx0 + (tx1 - tx0) * w.val
			_rr(w, Rect2(0.0, cy2 - 2.5, r.size.x, 5.0), Color(1, 1, 1, 0.2), 2.5)
			_rr(w, Rect2(0.0, cy2 - 2.5, tcx, 5.0), LIME, 2.5)
			w.draw_circle(Vector2(tcx, cy2), 8.0, LIME, true, -1.0, true)
			_ring(w, 8.0)
		&"select":
			_rr(w, r, SELECT_BG, w.rad, Color(1, 1, 1, 0.18), 1)
			_put(w, w.text, 18.0, r.size.y * 0.5, w.fs, 500, Color.WHITE, 0, 0.0, r.size.x - 44.0)
			Icons.draw(w, &"chevron_down", Vector2(r.size.x - 16.0, r.size.y * 0.5), 10.0, Color.WHITE, 2.0)
			_ring(w, w.rad)
		&"disclose":
			var ang: Vector2 = Vector2(8.0, r.size.y * 0.5)
			if w.on:
				w.draw_colored_polygon(PackedVector2Array([ang + Vector2(-4.5, -2.5), ang + Vector2(4.5, -2.5), ang + Vector2(0.0, 4.0)]), MUTED)
			else:
				w.draw_colored_polygon(PackedVector2Array([ang + Vector2(-2.5, -4.5), ang + Vector2(4.0, 0.0), ang + Vector2(-2.5, 4.5)]), MUTED)
			_put(w, w.text, 27.0, r.size.y * 0.5, 15.0, 500, MUTED)
			_ring(w, 6.0)
		&"introcard":
			_paint_intro(w)
		&"repbar":
			_rr(w, r, Color(6.0 / 255.0, 26.0 / 255.0, 40.0 / 255.0, 0.863), 7.0)
		&"reptag":
			_rr(w, r, Color(6.0 / 255.0, 26.0 / 255.0, 40.0 / 255.0, 0.88), w.rad)
			w.draw_circle(Vector2(24.0, r.size.y * 0.5), 4.5, LIME, true, -1.0, true)
			_put(w, w.text, 40.0, r.size.y * 0.5, 13.0, 700, WHITE, 0, 0.2)
		&"rbtn":
			if dn:
				_rr(w, r, Color(1, 1, 1, 0.08), 8.0)
			var cy3: float = r.size.y * 0.5
			if w.id == &"freeze":
				Icons.draw(w, &"pause" if _rep_playing else &"play", Vector2(r.size.x * 0.5, cy3), 20.0, WHITE, 1.8)
			elif w.id == &"speed":
				_put(w, _num(_rep_speed) + "×", r.size.x * 0.5, cy3, 14.0, 650, WHITE, 1, -0.02)
			elif w.id == &"exit":
				_put(w, w.text, 0.0, cy3, 14.0, 650, WHITE, 0, -0.02)
				Icons.draw(w, &"close", Vector2(r.size.x - 13.0, cy3), 18.0, WHITE, 1.6)
			else:
				Icons.draw(w, w.icon, Vector2(r.size.x * 0.5, cy3), 20.0, WHITE, 1.6)
			_ring(w, 8.0)
		&"scrub":
			var cy4: float = r.size.y * 0.5
			_rr(w, Rect2(0.0, cy4 - 3.0, r.size.x, 6.0), Color(1, 1, 1, 0.28), 3.0)
			_rr(w, Rect2(0.0, cy4 - 3.0, r.size.x * _rep_t, 6.0), LIME, 3.0)
			w.draw_circle(Vector2(clampf(r.size.x * _rep_t, 7.0, r.size.x - 7.0), cy4), 7.5, LIME, true, -1.0, true)
			_ring(w, 8.0)
		&"rclock":
			_put(w, "%s s" % _num(_rep_sec), 0.0, r.size.y * 0.5, 12.0, 700, WHITE, 0, 0.02)


func _paint_text(w: W) -> void:
	if w.lines.size() > 0 and w.lh > 0.0:
		for i: int in w.lines.size():
			var cy: float = w.lh * (float(i) + 0.5)
			var x: float = 0.0 if w.align == 0 else w.size.x
			_put(w, w.lines[i], x, cy, w.fs, w.weight, w.col, w.align, w.ls)
	else:
		_put(w, w.text, 0.0, w.size.y * 0.5, w.fs, w.weight, w.col, 0, w.ls, w.size.x)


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
		w.draw_string(f, Vector2.ZERO, str(lines[i]), HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(fs), WHITE)
	w.draw_set_transform_matrix(Transform2D.IDENTITY)


func _paint_card(w: W) -> void:
	var r := Rect2(Vector2.ZERO, w.size)
	if w.on:
		_rr(w, r, SEL_BG, 12.0, Color(LIME.r, LIME.g, LIME.b, 0.8), 1)
		_rr(w, r.grow(-1.0), Color(0, 0, 0, 0), 11.0, Color(LIME.r, LIME.g, LIME.b, 0.4), 1)
	else:
		_rr(w, r, Color(CARD_BG.r, CARD_BG.g, CARD_BG.b, 0.7 if w.down else CARD_BG.a), 12.0, Color(1, 1, 1, 0.14), 1)
	var tx: float = 15.0
	if w.icon != &"":
		tx = 60.0
		Icons.draw(w, w.icon, Vector2(30.0, w.size.y * 0.5), 26.0, LIME if w.on else WHITE, 1.7)
	var tc: Color = LIME if w.on else WHITE
	_put(w, w.text, tx, _pd(21.0, 19.9), 16.0, 650, tc, 0, -0.02, w.size.x - tx - 10.0)
	for i: int in w.lines.size():
		_put(w, w.lines[i], tx, _pd(31.5, 31.0) + w.lh * (float(i) + 0.5), w.fs, 500, SUB, 0)
	_ring(w, 12.0)


func _paint_vrow(w: W) -> void:
	var r := Rect2(Vector2.ZERO, w.size)
	var big: bool = _big
	if w.down:
		_rr(w, r, Color(1, 1, 1, 0.04), 8.0)
	Icons.venue_art(w, Rect2(0.0, 12.0 if big else 8.0, 78.0, 40.0 if big else 35.0), StringName(w.tag))
	_put(w, w.sub.to_upper(), 92.0, 20.0 if big else 13.4, 10.0, 700, MUTED, 0, 0.13)
	_put(w, w.text, 92.0, 39.0 if big else 32.4, 15.0, 650, WHITE, 0, -0.02, r.size.x - 130.0)
	if w.enabled:
		Icons.draw(w, &"chevron_down", Vector2(r.size.x - 14.0, 32.5 if big else 24.5), 15.0, WHITE, 1.6)
	w.draw_rect(Rect2(0.0, r.size.y - 1.0, r.size.x, 1.0), RULE)
	_ring(w, 8.0)


func _paint_vcard(w: W) -> void:
	var r := Rect2(Vector2.ZERO, w.size)
	var big: bool = _big
	var v: StringName = StringName(w.tag)
	if w.down:
		_rr(w, r, Color(1, 1, 1, 0.04), 12.0)
	var tw: float = 133.0 if big else 109.0
	var th: float = 66.5 if big else 54.5
	var ty: float = (r.size.y - th) * 0.5
	Icons.venue_art(w, Rect2(0.0, ty, tw, th), v)
	if w.on:
		_rr(w, Rect2(-2.5, ty - 2.5, tw + 5.0, th + 5.0), Color(0, 0, 0, 0), 8.0, LIME, 2)
	var x: float = 151.0 if big else 119.1
	_put(w, _w("tag_city").replace(" / ", "   /   "), x, 27.4 if big else 24.4, 10.0, 700, LIME if w.on else MUTED, 0, 0.13)
	_put(w, _venue_name(v), x, 50.3 if big else 44.9, w.fs, 900, WHITE, 0, -0.04, r.size.x - x - 40.0)
	_put(w, _w("sub_%s" % String(v)), x, 78.3 if big else 70.7, 12.0 if big else 11.0, 500, SUB, 0, 0.0, r.size.x - x - 30.0)
	if w.on:
		Icons.draw(w, &"check", Vector2(r.size.x - 10.0, r.size.y * 0.5), 15.0, LIME, 1.6)
	elif w.enabled:
		Icons.draw(w, &"chevron_right", Vector2(r.size.x - 9.0, r.size.y * 0.5), 14.0, MUTED, 1.6)
	if big and w.id != VENUES[VENUES.size() - 1]:
		w.draw_rect(Rect2(0.0, r.size.y - 0.5, r.size.x, 1.0), RULE)
	_ring(w, 12.0)


func _paint_intro(w: W) -> void:
	var t: Array = w.tag
	var pad_t: float = t[0]
	var rh: float = t[1]
	var tg: float = t[2]
	var th: float = t[3]
	var tx: float = t[4]
	var strip_h: float = t[5]
	var fh: float = t[6]
	w.draw_rect(Rect2(0.0, 0.0, float(t[7]), strip_h), Color(7.0 / 255.0, 27.0 / 255.0, 39.0 / 255.0, 0.93))
	w.draw_rect(Rect2(0.0, 0.0, 4.0, strip_h), LIME)
	_put(w, w.sub, tx, pad_t + rh * 0.5, w.val, 700, Color("ddff59"), 0, 0.13)
	_put(w, w.text, tx, pad_t + rh + tg + th * 0.5, w.fs, 700, WHITE, 0, -0.05)
	w.draw_rect(Rect2(0.0, strip_h, float(t[8]), fh), Color("fcfcf5"))
	var cy: float = strip_h + fh * 0.5
	var x: float = 24.0
	var ink: Color = Color("092332")
	x += _put(w, w.lines[0], x, cy, w.lh, 750, ink, 0, -0.04)
	x += 16.0
	x += _put(w, w.lines[1], x, cy, 11.0, 750, Color("597179"), 0, 0.03)
	x += 16.0
	_put(w, w.lines[2], x, cy, w.lh, 750, ink, 0, -0.04)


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
		&"quick", &"tiebreak", &"full":
			_match_mode = w.id
			_build(false)
			_restore_named(w.id)
		&"target", &"training":
			_prac_mode = w.id
			_build(false)
			_restore_named(w.id)
		&"start":
			var mode: StringName = _prac_mode if _screen == &"practice" else _match_mode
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
				w.text = _w("quit_sure")
				w.queue_redraw()
		&"highlight":
			_emit(&"highlight")
		&"last_point":
			_emit(&"last_point")
		&"rematch":
			_emit(&"rematch")
		&"harder":
			_emit(&"start", {"mode": StringName(str(_data.get("mode", &"quick"))),
					"level": clampi(int(_data.get("level", _level)) + 1, 0, 2), "venue": _venue})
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
