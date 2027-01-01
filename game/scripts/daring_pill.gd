extends Control
## The streak's one sign (daring.gd): a small pill in the middle of the top row with its name and the count, the last
## thing done under it and a line that runs out. Labels, not text in `_draw`: that came out as white blocks on the
## Samsung A56 (check_ui_kit). Hidden and idle while there is no streak.

const UiKit := preload("res://scripts/ui_kit.gd")
const Access := preload("res://scripts/access.gd")
const HEIGHT := 46.0
const PAD := 18.0
const SPACE := 8.0
## The end stays this long: a banked one is gone before the "+5 zł" over the car has risen to it (money_pop.gd).
const LOST_S := 1.7
const BANKED_S := 0.6
const POP_S := 0.18

var left := 1.0
## 0: it runs, 1: banked, -1: lost.
var state := 0
var _t := 0.0
var _pt := 0.0
var _top := 0.0
var _box: Panel
var _title: Label
var _count: Label
var _word: Label
var _line: ColorRect


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_PAUSABLE  # its end waits with the game, or the pause screen gives back a dead one
	_box = Panel.new()
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_box)
	_title = _label(700)
	_count = _label(700)
	_word = _label(600)
	_line = ColorRect.new()
	_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_line.color = UiKit.GOLD
	_box.add_child(_line)
	away()


func _label(weight: int) -> Label:
	var l := Label.new()
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("font", UiKit.font_for(weight))
	_box.add_child(l)
	return l


func show_streak(name_: String, n: int, what: String) -> void:
	_show(name_, n, what, 0)


func show_end(name_: String, n: int, good: bool) -> void:
	_show(name_, n, "", 1 if good else -1)


func _show(name_: String, n: int, what: String, how: int) -> void:
	state = how
	_t = 0.0
	_title.text = name_
	_count.text = "×%d" % n
	_word.text = what
	var ink: Color = UiKit.GO if how > 0 else (UiKit.ALERT if how < 0 else UiKit.INK)
	_title.add_theme_color_override("font_color", ink)
	_count.add_theme_color_override("font_color", UiKit.GOLD if how == 0 else ink)
	_word.add_theme_color_override("font_color", UiKit.SUB)
	_line.visible = how == 0
	_place()
	visible = true
	set_process(true)


## Sizes from the words, by the HUD's point; the middle of the safe area's top row.
func _place() -> void:
	var pt: float = get_parent().pt
	if pt != _pt:
		_pt = pt
		for l: Label in [_title, _count]:
			l.add_theme_font_size_override("font_size", UiKit.px(UiKit.T_TITLE, pt))
		_word.add_theme_font_size_override("font_size", UiKit.px(UiKit.T_FINE, pt))
		_box.add_theme_stylebox_override("panel", UiKit.box(UiKit.CARD, UiKit.EDGE, pt, HEIGHT * 0.5, 1.0, 0.0))
	for l: Label in [_title, _count, _word]:
		l.size = Vector2.ZERO
		l.size = l.get_minimum_size()
	var top := _title.size.x + SPACE * pt + _count.size.x
	var size_ := Vector2(maxf(top, _word.size.x) + PAD * 2.0 * pt, HEIGHT * pt)
	var safe: Rect2 = get_parent().safe_rect()
	_box.size = size_
	_box.position.x = safe.get_center().x - size_.x * 0.5
	_row(safe.position.y + 7.0 * pt)
	_box.pivot_offset = size_ * 0.5
	var rows := _title.size.y * 0.5 if _word.text == "" else (_title.size.y + _word.size.y) * 0.5 + pt
	_title.position = Vector2((size_.x - top) * 0.5, size_.y * 0.5 - rows - (0.0 if _word.text == "" else pt))
	_count.position = Vector2(_title.position.x + _title.size.x + SPACE * pt, _title.position.y)
	_word.position = Vector2((size_.x - _word.size.x) * 0.5, _title.position.y + _title.size.y - 3.0 * pt)
	_run()


## The top row, or under the context button (KASETA) while that is up in the same place.
func _row(top: float) -> void:
	_top = top
	_box.position.y = top
	var button: Control = get_parent().get("_pill")
	if button != null and button.visible and button.get_global_rect().grow(4.0 * _pt).intersects(Rect2(_box.global_position, _box.size)):
		_box.position.y = button.get_global_rect().end.y - global_position.y + 6.0 * _pt


func _run() -> void:
	var w := (_box.size.x - _box.size.y) * left
	_line.size = Vector2(w, 2.0 * _pt)
	_line.position = Vector2((_box.size.x - w) * 0.5, _box.size.y - 4.0 * _pt)


func away() -> void:
	visible = false
	set_process(false)


func _process(dt: float) -> void:
	_t += dt
	var stay := BANKED_S if state > 0 else LOST_S
	if state != 0 and _t > stay:
		away()
		return
	_row(_top)
	_run()
	_box.modulate.a = clampf((stay - _t) / 0.35, 0.0, 1.0) if state != 0 else 1.0
	_box.scale = Vector2.ONE * (1.0 if Access.calm else 1.0 + 0.14 * maxf(0.0, 1.0 - _t / POP_S))
