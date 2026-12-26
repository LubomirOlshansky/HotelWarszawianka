extends Control
## The words over a pixel scene, in the interface's own type: who speaks and what, along the bottom,
## with up to four gold buttons beside it; a chip at the top left and one in the middle; "hold × to
## skip" at the top right. For Kemal's counter (kebab_stand_ui.gd) and his window
## (kemal_window_ui.gd). It only shows: the owner reads its own touches and asks `button_at`.
##
## Labels, never drawn text: the type came out as white blocks on one Android phone when drawn by
## hand (tools/check_ui_kit.py).

const UiKit := preload("res://scripts/ui_kit.gd")
const ScreenPoints := preload("res://scripts/screen_points.gd")

const BUTTONS := 4
const GAP := 8.0
## The strip's lowest height and the buttons' widest, by how many there are (points).
const TALL := 58.0
const WIDE := [0.0, 170.0, 150.0, 120.0, 98.0]
## The least room for the words; with less, the buttons get narrower.
const WORDS_MIN := 210.0
const TEXT_PT := 16.0

var pt := 1.0
var safe := Rect2()
var _strip: Panel
var _face: TextureRect
var _who: Label
var _line: Label
var _corner: PanelContainer
var _middle: PanelContainer
var _aside: PanelContainer
var _skip: Label
var _buttons: Array[Panel] = []
var _shown := 0
var _picked := -1
var _fits := true


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_strip = _panel()
	_face = TextureRect.new()
	_face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_face.visible = false
	_strip.add_child(_face)
	_who = _label(_strip, 700)
	_line = _label(_strip, 600)
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_corner = _chip()
	_middle = _chip()
	_aside = _chip()
	_skip = _label(self, 600)
	for i in BUTTONS:
		var b := _panel()
		var l := _label(b, 800)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_color_override("font_color", UiKit.ON_GOLD)
		b.visible = false
		_buttons.append(b)
	for c: Control in [_strip, _corner, _middle, _aside, _skip]:
		c.visible = false


func _panel() -> Panel:
	var p := Panel.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(p)
	return p


func _chip() -> PanelContainer:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(p)
	_label(p, 600)
	return p


func _label(parent: Node, weight: int) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", UiKit.font_for(weight))
	l.add_theme_color_override("font_color", UiKit.INK)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


# --- what it says ---------------------------------------------------------------------------------

## The line and who says it ("" hides the strip); `face` a picture of the speaker beside it.
func say(who: String, text: String, colour := UiKit.GOLD, face: Texture2D = null) -> void:
	if _strip.visible == (text != "") and _line.text == text and _who.text == who and _face.texture == face:
		return
	_strip.visible = text != ""
	_who.text = who
	_who.add_theme_color_override("font_color", colour)
	_line.text = text
	_face.texture = face
	_face.visible = face != null
	lay_out()


func buttons(names: Array) -> void:
	var same := names.size() == _shown
	for i in names.size():
		same = same and _words_of(_buttons[i]).text == str(names[i])
	if same:
		return
	_shown = names.size()
	for i in BUTTONS:
		_buttons[i].visible = i < _shown
		if i < _shown:
			_words_of(_buttons[i]).text = str(names[i])
	lay_out()


## Marks button `i` for a pad's cross keys (-1: none).
func pick(i: int) -> void:
	if i != _picked:
		_picked = i
		lay_out()


## The chips: the top left corner's, the middle's, the one over the buttons; "" hides one.
func chips(corner: String, middle := "", aside := "") -> void:
	var changed := false
	for pair: Array in [[_corner, corner], [_middle, middle], [_aside, aside]]:
		var c := pair[0] as Control
		changed = changed or _words_of(c).text != str(pair[1])
		_words_of(c).text = str(pair[1])
		c.visible = str(pair[1]) != ""
	if changed:
		lay_out()


func skip(text: String) -> void:
	if _skip.text != text or _skip.visible != (text != ""):
		_skip.text = text
		_skip.visible = text != ""
		lay_out()


func _words_of(p: Control) -> Label:
	return p.get_child(0) as Label


# --- where it is touched --------------------------------------------------------------------------

func button_at(at: Vector2) -> int:
	for i in _shown:
		if _buttons[i].get_global_rect().grow(GAP * 0.5 * pt).has_point(at):
			return i
	return -1


func skip_at(at: Vector2) -> bool:
	return _skip.visible and _skip.get_global_rect().grow(16.0 * pt).has_point(at)


# --- the layout -----------------------------------------------------------------------------------

func lay_out() -> void:
	if not is_inside_tree():
		return
	var screen := get_viewport_rect().size
	size = screen
	var m := ScreenPoints.measure(screen)
	pt = float(m["pt"])
	safe = m["safe"]
	var gap := GAP * pt
	for pair: Array in [[_who, 12.0], [_line, TEXT_PT], [_skip, UiKit.T_SUB]]:
		(pair[0] as Label).add_theme_font_size_override("font_size", roundi(float(pair[1]) * pt))
	# its own dark plate: it can lie on a bright sign
	_skip.add_theme_stylebox_override("normal", UiKit.card(pt, 6.0))
	_skip.reset_size()
	_skip.position = Vector2(safe.end.x - _skip.size.x - gap, safe.position.y + gap)
	# the buttons share what the words leave
	var room := safe.size.x - gap * 2.0
	var n := _shown
	var bw := minf(WIDE[n] * pt, (room - WORDS_MIN * pt - gap * n) / maxf(n, 1.0))
	var width := room - (bw + gap) * n
	var pad := 14.0 * pt
	var left := pad + (64.0 * pt if _face.visible else 0.0)
	var lines := _wrap(_line, width - left - pad)
	_who.reset_size()
	var words := _who.size.y + lines
	var tall := maxf(TALL * pt, words + 10.0 * pt) if _strip.visible else TALL * pt
	_strip.add_theme_stylebox_override("panel", UiKit.card(pt, 0.0))
	_strip.size = Vector2(width, tall)
	_strip.position = Vector2(safe.position.x + gap, safe.end.y - gap - tall)
	_who.position = Vector2(left, (tall - words) * 0.5)
	_line.position = Vector2(left, _who.position.y + _who.size.y)
	_face.size = Vector2(62.0 * pt, tall + 16.0 * pt)
	_face.position = Vector2(6.0 * pt, tall - _face.size.y)
	_fits = true
	for i in n:
		var b := _buttons[i]
		var box := UiKit.card(pt, 0.0)
		box.bg_color = UiKit.GOLD
		if i == _picked:
			box.border_color = UiKit.INK
			box.set_border_width_all(roundi(3.0 * pt))
		b.add_theme_stylebox_override("panel", box)
		b.size = Vector2(bw, tall)
		b.position = Vector2(safe.end.x - gap - (bw + gap) * (n - i) + gap, safe.end.y - gap - tall)
		var l := _words_of(b)
		l.add_theme_font_size_override("font_size", roundi((16.0 if n < 3 else 14.0) * pt))
		var high := _wrap(l, bw - 8.0 * pt)
		l.position = Vector2(4.0 * pt, (tall - high) * 0.5)
		_fits = _fits and high <= tall - 8.0 * pt
	for c: PanelContainer in [_corner, _middle, _aside]:
		c.add_theme_stylebox_override("panel", UiKit.card(pt, 6.0))
		_words_of(c).add_theme_font_size_override("font_size", roundi(UiKit.T_SUB * pt))
		c.reset_size()
	_corner.position = safe.position + Vector2(gap, gap)
	_middle.position = Vector2(safe.get_center().x - _middle.size.x * 0.5, safe.position.y + gap)
	if _corner.visible:
		_middle.position.x = maxf(_middle.position.x, _corner.position.x + _corner.size.x + gap)
	_aside.position = Vector2(safe.end.x - gap - _aside.size.x, safe.end.y - gap * 2.0 - tall - _aside.size.y)


## Gives a label its width and returns how tall its words then are (counted by lines: a Label's own
## height is still the last text's until the next frame).
func _wrap(l: Label, width: float) -> float:
	l.size = Vector2(width, 0.0)
	return float(l.get_line_count() * l.get_line_height())


## What the check reads: the strip's and the shown buttons' rects, and whether each button's words
## fit in it.
func rects() -> Dictionary:
	var out := {"strip": _strip.get_global_rect(), "buttons": [], "fits": _fits}
	for i in _shown:
		(out["buttons"] as Array).append(_buttons[i].get_global_rect())
	return out
