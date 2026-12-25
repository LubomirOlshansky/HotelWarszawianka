extends Control
## The full map's PLAY NOW panel (play_now.gd picks what is on it): a dark sheet along the map's foot with
## up to three mission cards. The chosen card is the big one, with its title, who gives it, how it is played,
## minutes and metres, and START and DRIVE THERE; the others are small and a tap makes one the big one.
## The arrow in its corner folds it to a gold pill, and the map's own bottom row comes back. It waits on
## the map and never comes up by itself. full_map.gd places it (`fit`) and does what its buttons say.

signal started(offer: Dictionary)
signal driven(offer: Dictionary)
## Another card became the big one.
signal chosen(offer: Dictionary)
signal folded_changed

const UiKit := preload("res://scripts/ui_kit.gd")
const Lang := preload("res://scripts/lang.gd")
const QuestBook := preload("res://scripts/quest_book.gd")
const PlayNow := preload("res://scripts/play_now.gd")

const PAD := 12.0
const HEAD_H := 44.0  # the heading's row, as tall as the fold arrow's touch
const CARD_H := 118.0
const FOOT := 10.0
const GAP := 8.0
## The big card's share of the width, and the widest one card gets (pt).
const BIG := 0.42
const BIG_MAX := 380.0

var pt := 1.0
## Folded to the pill; kept from one opening of the map to the next.
var folded := false
var offers: Array[Dictionary] = []
var pick := 0
var car := Vector2.ZERO
var flying := false
var _sheet: Panel
var _head: Label
var _fold: Button
var _pill: Button
var _start: Button
var _drive: Button
var _cards: Array[Button] = []


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_sheet = Panel.new()  # opaque: the map's names would read between the cards
	_sheet.add_theme_stylebox_override("panel", UiKit.box(Color(UiKit.NIGHT_CARD, 1.0), UiKit.LINE2, pt, UiKit.R_SHEET, 1.0))
	add_child(_sheet)
	var w := QuestBook.words("play_now")
	_head = Label.new()
	_head.text = Lang.pick(str(w[0]), str(w[1]))
	_head.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_head.mouse_filter = MOUSE_FILTER_IGNORE
	UiKit.style_label(_head, "label", pt, UiKit.T_META)
	_head.add_theme_font_override("font", UiKit.font_for(600))
	add_child(_head)
	for i in PlayNow.MOST:
		var c := Button.new()
		c.name = "play_card_%d" % i
		c.focus_mode = FOCUS_NONE
		c.pressed.connect(choose.bind(i))
		for line in 3:  # the title and one or two small lines
			var l := Label.new()
			l.mouse_filter = MOUSE_FILTER_IGNORE
			l.clip_text = true
			l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			l.add_theme_font_override("font", UiKit.font_for(600 if line == 0 else 500))
			l.add_theme_font_size_override("font_size", UiKit.px(UiKit.T_NAME if line == 0 else UiKit.T_SUB, pt))
			l.add_theme_color_override("font_color", UiKit.INK if line == 0 else UiKit.SUB)
			c.add_child(l)
		add_child(c)
		_cards.append(c)
	_start = _button("b_start", UiKit.Kind.PRIMARY, "play_start")
	_start.pressed.connect(func() -> void: started.emit(offers[pick]))
	_drive = _button("play_drive", UiKit.Kind.SECONDARY, "play_drive")
	_drive.pressed.connect(func() -> void: driven.emit(offers[pick]))
	_fold = Button.new()
	_fold.name = "play_fold"
	_fold.flat = true
	_fold.focus_mode = FOCUS_NONE
	_fold.draw.connect(func() -> void:  # a chevron down
		var c := _fold.size * 0.5
		_fold.draw_polyline(PackedVector2Array([c + Vector2(-7, -3.5) * pt, c + Vector2(0, 3.5) * pt, c + Vector2(7, -3.5) * pt]), UiKit.INK, 2.5 * pt, true))
	_fold.pressed.connect(fold.bind(true))
	add_child(_fold)
	_pill = _button("play_now", UiKit.Kind.PRIMARY, "play_open", UiKit.R_PILL)
	_pill.pressed.connect(fold.bind(false))


func _button(key: String, kind: int, name_: String, radius := UiKit.R_CARD) -> Button:
	var w := QuestBook.words(key)
	var b := Button.new()
	b.name = name_
	b.focus_mode = FOCUS_NONE
	b.text = Lang.pick(str(w[0]), str(w[1]))
	UiKit.style_button(b, kind, pt, UiKit.T_META, radius)
	b.add_theme_font_override("font", UiKit.font_for(600))
	add_child(b)
	return b


## Shows `list` (play_now.gd `offers`); the first card is the big one unless the one chosen is still there.
func set_offers(list: Array[Dictionary], car_at: Vector2, in_air: bool) -> void:
	var was := str(offers[pick]["id"]) if pick < offers.size() else ""
	offers = list
	car = car_at
	flying = in_air
	pick = 0
	for i in offers.size():
		if str(offers[i]["id"]) == was:
			pick = i


func open_up() -> bool:
	return visible and not folded and not offers.is_empty()


func chosen_offer() -> Dictionary:
	return offers[pick] if pick < offers.size() else {}


func choose(i: int) -> void:
	if i < 0 or i >= offers.size() or i == pick:
		return
	pick = i
	chosen.emit(offers[i])


func fold(on: bool) -> void:
	folded = on
	folded_changed.emit()


## The panel's own controls, for the map's touches and the checks: name -> rect on the screen.
func rects() -> Dictionary:
	var out := {}
	if not visible:
		return out
	for c: Control in [_sheet, _pill, _fold, _start, _drive] + _cards:
		if c.visible:
			out["play_sheet" if c == _sheet else str(c.name)] = c.get_global_rect()
	return out


func owns(at: Vector2) -> bool:
	return rects().values().any(func(r: Rect2) -> bool: return r.has_point(at))


## Lays it out in the safe area `s` (px): the sheet along its foot, or the pill with its bottom right
## corner at `pill_end`. Returns the top of what it takes.
func fit(s: Rect2, pill_end: Vector2) -> float:
	var up := open_up()
	for c: Control in [_sheet, _head, _fold, _start]:
		c.visible = up
	_pill.visible = visible and folded and not offers.is_empty()
	for i in _cards.size():
		_cards[i].visible = up and i < offers.size()
	_drive.visible = up and not (chosen_offer()["place"] as Dictionary).is_empty()
	if _pill.visible:
		_pill.size = Vector2(_pill.get_combined_minimum_size().x + 24.0 * pt, UiKit.TOUCH * pt)
		_pill.position = pill_end - _pill.size
		return _pill.position.y
	if not up:
		return s.end.y
	var n := offers.size()
	var gaps := GAP * pt * (n - 1)
	var room := minf(s.size.x - 2.0 * PAD * pt - gaps, BIG_MAX * pt / BIG if n > 1 else BIG_MAX * pt)
	var big := room if n == 1 else room * (BIG if n > 2 else 0.6)
	var small := (room - big) / maxf(n - 1, 1)
	var h := (HEAD_H + CARD_H + FOOT) * pt
	var w := room + gaps + 2.0 * PAD * pt
	_sheet.size = Vector2(w, h).floor()
	_sheet.position = Vector2(s.position.x + (s.size.x - w) * 0.5, s.end.y - 6.0 * pt - h).floor()
	var at := _sheet.position
	_head.position = at + Vector2(PAD * pt, 0.0)
	_head.size = Vector2(w - (2.0 * PAD + UiKit.TOUCH) * pt, HEAD_H * pt)
	_fold.size = Vector2.ONE * UiKit.TOUCH * pt
	_fold.position = at + Vector2(w - _fold.size.x - 4.0 * pt, 0.0)
	var x := at.x + PAD * pt
	for i in n:
		var c := _cards[i]
		c.position = Vector2(x, at.y + HEAD_H * pt)
		c.size = Vector2(big if i == pick else small, CARD_H * pt)
		_card(c, offers[i], i == pick)
		x += c.size.x + GAP * pt
	var bx := _cards[pick].position + Vector2(PAD, CARD_H - 10.0 - UiKit.TOUCH) * pt
	var bw := big - 2.0 * PAD * pt
	var pair := bw if not _drive.visible else (bw - GAP * pt) * 0.5
	_start.position = bx
	_start.size = Vector2(pair, UiKit.TOUCH * pt)
	var dw := QuestBook.words("play_fly" if flying else "play_drive")
	_drive.text = Lang.pick(str(dw[0]), str(dw[1]))
	_drive.position = bx + Vector2(pair + GAP * pt, 0.0)
	_drive.size = _start.size
	for b: Button in [_start, _drive]:
		move_child(b, -1)
	return _sheet.position.y


## One card's words and look: the big one's small line whole; a small one's in two lines, and its title in two when it is long.
func _card(c: Button, o: Dictionary, big: bool) -> void:
	for st in ["normal", "hover", "pressed", "hover_pressed"]:
		c.add_theme_stylebox_override(st, UiKit.box(UiKit.CARD_SOLID.blend(UiKit.GOLD_TINT) if big else UiKit.FACE if st != "pressed" else UiKit.FACE_HI,
				UiKit.GOLD if big else UiKit.LINE, pt, UiKit.R_CARD, 2.0 if big else 1.0))
	var texts: Array[String] = []
	for p: Array in PlayNow.parts(o, car):
		texts.append(Lang.pick(str(p[0]), str(p[1])))
	# How long and how far go to the second small line (they start with a number).
	var cut := texts.size()
	for i in texts.size():
		if i > 0 and texts[i].left(1).is_valid_int():
			cut = i
			break
	var lines: Array[String] = [Lang.pick(str(o["title"][0]), str(o["title"][1]))]
	if big:
		lines.append_array([" · ".join(texts), ""])
	else:
		lines.append_array([" · ".join(texts.slice(0, cut)), " · ".join(texts.slice(cut))])
	(c.get_child(0) as Label).add_theme_color_override("font_color", UiKit.GOLD if bool(o["next"]) else UiKit.INK)
	var y := 9.0 * pt
	for i in 3:
		var l := c.get_child(i) as Label
		l.text = lines[i]
		l.position = Vector2(PAD * pt, y)
		var w := c.size.x - 2.0 * PAD * pt
		var font := l.get_theme_font("font")
		var px := l.get_theme_font_size("font_size")
		var two := i == 0 and not big and font.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > w
		if two:  # "Chair race · Spire" breaks at its dot
			l.text = l.text.replace(" · ", "\n")
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if two else TextServer.AUTOWRAP_OFF
		l.max_lines_visible = 2 if two else -1
		l.size = Vector2(w, ceilf(font.get_height(px)) * (2.0 if two else 1.0) + (l.get_theme_constant("line_spacing") + 2.0 if two else 0.0))
		y += l.size.y + (2.0 * pt if i == 0 else 0.0)
