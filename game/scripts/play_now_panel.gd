extends Control
## The full map's PLAY NOW cards (play_now.gd picks what is on them; F's ask of 2026-12-25 for pictures):
## down the map's right side, one big poster and the other missions small under it. A poster is the
## character who gives the mission in front of a real place in two colours (game/art/mission_cards, made by
## tools/mission_art.py), with its tag, title, how it is played, minutes and metres, START and DRIVE THERE; a tap
## on a small one makes it the big one. The same faces stand on the map at the missions' places
## (`paint_faces`, `face_at`). The arrow in its top right corner rolls it up to one low bar there: the big one's face
## and title and the other faces (F, 2026-12-26: folded, they seemed gone). The same arrow, in the same place and
## turned round, rolls it down again; a face in the bar or on the map opens it on that mission. Nothing else moves
## with it: not the map, not the map's other buttons (F, 2026-12-27: "why does folding change the whole layout").
## It waits on the map and never comes up by itself. full_map.gd places it (`fit`) and does what its buttons say.

signal started(offer: Dictionary)
signal driven(offer: Dictionary)
## Another card became the big one.
signal chosen(offer: Dictionary)
signal folded_changed

const UiKit := preload("res://scripts/ui_kit.gd")
const Lang := preload("res://scripts/lang.gd")
const QuestBook := preload("res://scripts/quest_book.gd")
const PlayNow := preload("res://scripts/play_now.gd")
const Portraits := preload("res://scripts/portraits.gd")

const ART := "res://art/mission_cards/"
const PAD := 12.0
const GAP := 8.0
## The posters' width (pt) and its most of the safe area's; the big one's most height, the small ones' height.
const WIDE := 300.0
const WIDE_MAX := 0.46
const TALL := 256.0
const SMALL_H := 52.0
## The folded bar's height and its most of the safe area's width; the arrow stands this far (pt) into the corner,
## so that it is in one place in both.
const BAR_H := 52.0
const BAR_WIDE_MAX := 0.5
const ARROW_IN := (BAR_H - UiKit.TOUCH) * 0.5
## The faces on the map: the big card's and the others' radius (pt).
const FACE_R := 23.0
const FACE_R_SMALL := 18.0
## They stand this far (pt) over their place, on a point, so the car and the marks there stay in sight.
const STEM := 10.0
const NIGHT := Color("#140f22")
## How dark the ground under a poster's words is, and the car's mark (pt) that a face keeps clear of.
const SHADE := 0.86
const CAR_R := 20.0

var pt := 1.0
## Folded to the bar; kept from one opening of the map to the next.
var folded := false
var offers: Array[Dictionary] = []
var pick := 0
var car := Vector2.ZERO
var flying := false
## The main mission's spot on the map: where the story's next chapter stands when it has no place of its own.
var main_at := Vector2.INF
## What the map's own controls leave of the screen (px): a mission outside it has its face at the edge.
var free := Rect2()
## The posters' own ground: it takes the touches between them.
var _sheet: Control
var _fold: Button
var _start: Button
var _drive: Button
var _cards: Array[Button] = []
## The pictures of the offers now, by file name (null: no such file).
var _art := {}


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_sheet = Control.new()
	add_child(_sheet)
	for i in PlayNow.MOST:
		var c := Button.new()
		c.name = "play_card_%d" % i
		c.focus_mode = FOCUS_NONE
		c.texture_filter = TEXTURE_FILTER_NEAREST  # pixel art
		for st in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
			c.add_theme_stylebox_override(st, StyleBoxEmpty.new())
		c.draw.connect(_paint.bind(i))
		c.pressed.connect(tap.bind(i))
		for line in 3:  # the title, the small line, the tag
			var l := Label.new()
			l.mouse_filter = MOUSE_FILTER_IGNORE
			l.clip_text = true
			l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM if line == 0 else VERTICAL_ALIGNMENT_CENTER
			l.add_theme_font_override("font", UiKit.font_for(500 if line == 1 else 600))
			l.add_theme_constant_override("line_spacing", 0)
			c.add_child(l)
		add_child(c)
		_cards.append(c)
	_start = _button("b_start", UiKit.Kind.PRIMARY, "play_start")
	_start.pressed.connect(func() -> void: started.emit(offers[pick]))
	_drive = _button("play_drive", UiKit.Kind.SECONDARY, "play_drive")
	_drive.pressed.connect(func() -> void: driven.emit(offers[pick]))
	_fold = _arrow("play_fold")
	_fold.pressed.connect(func() -> void: fold(not folded))


## The round button in the top right corner: its arrow points up, where the posters go, or down, where they come from.
func _arrow(name_: String) -> Button:
	var b := Button.new()
	b.name = name_
	b.focus_mode = FOCUS_NONE
	b.size = Vector2.ONE * UiKit.TOUCH * pt
	for st in ["normal", "hover", "pressed", "hover_pressed"]:
		b.add_theme_stylebox_override(st, UiKit.box(UiKit.NIGHT_CARD, UiKit.LINE2, pt, UiKit.R_PILL, 1.0))
	b.draw.connect(func() -> void:
		var c := b.size * 0.5
		var way := 1.0 if folded else -1.0
		b.draw_polyline(PackedVector2Array([c + Vector2(-7, -3.5 * way) * pt, c + Vector2(0, 3.5 * way) * pt, c + Vector2(7, -3.5 * way) * pt]), UiKit.INK, 2.5 * pt, true))
	add_child(b)
	return b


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


## Whether the missions are on the map at all, as posters or as the bar.
func shown() -> bool:
	return visible and not offers.is_empty()


func chosen_offer() -> Dictionary:
	return offers[pick] if pick < offers.size() else {}


func choose(i: int) -> void:
	if i < 0 or i >= offers.size() or i == pick:
		return
	pick = i
	chosen.emit(offers[i])


## A tap on a card, or on its face on the map: the big one from now on; folded, it opens the posters on it.
func tap(i: int) -> void:
	if folded:
		fold(false)
	choose(i)


## Only a real change is told (full_map.gd lays the panel out again; the map stays where it is).
func fold(on: bool) -> void:
	if on == folded:
		return
	folded = on
	folded_changed.emit()


## The panel's own controls, for the map's touches and the checks: name -> rect on the screen.
func rects() -> Dictionary:
	var out := {}
	if not visible:
		return out
	for c: Control in [_sheet, _fold, _start, _drive] + _cards:
		if c.visible:
			out[("play_bar" if folded else "play_sheet") if c == _sheet else str(c.name)] = c.get_global_rect()
	return out


## What the posters, or the folded bar, cover of the map (px); empty when neither is up.
func ground() -> Rect2:
	return _sheet.get_global_rect() if shown() else Rect2()


## The panel's left end (px).
func left_end() -> float:
	return _sheet.global_position.x


func owns(at: Vector2) -> bool:
	return rects().values().any(func(r: Rect2) -> bool: return r.has_point(at))


## Lays it out in the safe area `s` (px): its posters from `top` down the right side to `end` at most, or folded, the
## bar at `top`. Returns where the open posters' left end is, folded too: what keeps clear of them then stays put.
func fit(s: Rect2, top: float, end: float) -> float:
	var up := open_up()
	_sheet.visible = shown()
	_fold.visible = shown()
	_start.visible = up
	for i in _cards.size():
		_cards[i].visible = shown() and i < offers.size()
	_drive.visible = up and not (chosen_offer()["place"] as Dictionary).is_empty()
	if not shown():
		return s.end.x
	var gap := GAP * pt
	var w := floorf(minf(WIDE * pt, s.size.x * WIDE_MAX))
	_fold.size = Vector2.ONE * UiKit.TOUCH * pt
	_fold.position = (Vector2(s.end.x, top) + Vector2(-ARROW_IN - UiKit.TOUCH, ARROW_IN) * pt).floor()
	_fold.queue_redraw()
	var left := floorf(s.end.x - w)
	if not up:
		_fit_folded(s, top)
		return left
	var others := offers.size() - 1
	var low := (SMALL_H * pt + gap) if others > 0 else 0.0
	var h := floorf(minf(TALL * pt, end - top - low))
	_sheet.size = Vector2(w, h + low)
	_sheet.position = Vector2(left, floorf(top))
	var at := _sheet.position
	var sw := floorf((w - gap * (others - 1)) / maxf(others, 1))
	var x := at.x
	for i in offers.size():
		var c := _cards[i]
		if i == pick:
			c.position = at
			c.size = Vector2(w, h)
			_big(c, offers[i])
		else:
			c.position = Vector2(x, at.y + h + gap)
			c.size = Vector2(sw, SMALL_H * pt)
			_small(c, offers[i], 1)
			x += sw + gap
		c.queue_redraw()
	var bx := at + Vector2(PAD * pt, h - (PAD + UiKit.TOUCH) * pt)
	var bw := w - 2.0 * PAD * pt
	_start.position = bx
	_start.size = Vector2(bw if not _drive.visible else (bw - gap) * 0.5, UiKit.TOUCH * pt)
	var go := PlayNow.start_word(chosen_offer())
	_start.text = Lang.pick(str(go[0]), str(go[1]))
	var dw := QuestBook.words("play_fly" if flying else "play_drive")
	_drive.text = Lang.pick(str(dw[0]), str(dw[1]))
	_drive.position = bx + Vector2(_start.size.x + gap, 0.0)
	_drive.size = _start.size
	for b: Button in [_start, _drive, _fold]:
		move_child(b, -1)
	return left


## Folded: one bar, from the right the arrow, the other missions' faces and the big one's face and words.
func _fit_folded(s: Rect2, top: float) -> void:
	var gap := GAP * 0.5 * pt
	var h := BAR_H * pt
	var rest := (offers.size() - 1) * (h + gap) + h
	var words := UiKit.font_for(600).get_string_size(_short(chosen_offer()), HORIZONTAL_ALIGNMENT_LEFT, -1, UiKit.px(UiKit.T_SUB, pt)).x
	var first := floorf(minf(h + words + 6.0 * pt, s.size.x * BAR_WIDE_MAX - rest))
	_sheet.size = Vector2(first + rest, h).floor()
	_sheet.position = Vector2(s.end.x - _sheet.size.x, top).floor()
	var x := _sheet.position.x + first + gap
	for i in offers.size():
		var c := _cards[i]
		c.position = _sheet.position
		c.size = Vector2(first, h)
		if i != pick:
			c.position.x = x
			c.size.x = h
			x += h + gap
		_small(c, offers[i], 1)
		for l: Label in c.get_children():
			l.visible = l.visible and i == pick
		c.queue_redraw()
	move_child(_fold, -1)


## The big poster's words: the tag top left; the title (two lines when it is long) and the small line over the buttons.
func _big(c: Button, o: Dictionary) -> void:
	var w := c.size.x - 2.0 * PAD * pt
	var y := c.size.y - (PAD + UiKit.TOUCH + 8.0) * pt
	var sub := _label(c, 1, _line(PlayNow.parts(o, car)), UiKit.T_META, UiKit.INK, Vector2(PAD * pt, y), w, 2)
	var title := Lang.pick(str(o["title"][0]), str(o["title"][1]))
	var font := (c.get_child(0) as Label).get_theme_font("font")
	var size_pt := 22.0
	if font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, UiKit.px(size_pt, pt)).x > w:
		size_pt = UiKit.T_NAME  # one smaller line covers less of the face than two big ones
	_label(c, 0, title, size_pt, UiKit.GOLD if bool(o["next"]) else UiKit.INK, Vector2(PAD * pt, sub.position.y), w, 2)
	var tag := PlayNow.tag(o)
	var l := _label(c, 2, Lang.pick(str(tag[0]), str(tag[1])), UiKit.T_FINE, UiKit.ON_GOLD, Vector2.ZERO, w, 1)
	l.size = Vector2(l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x + 2.0, 22.0 * pt)
	l.position = Vector2(PAD + 9.0, PAD) * pt


## A card's small line from its parts, its first letter large whatever it opens with.
static func _line(parts: Array) -> String:
	var texts := PackedStringArray()
	for p: Array in parts:
		texts.append(Lang.pick(str(p[0]), str(p[1])))
	var s := " · ".join(texts)
	return s.left(1).to_upper() + s.substr(1)


## A small card's or the bar's title: "Beer pong" of "Beer pong · THE TAPCZAN".
static func _short(o: Dictionary) -> String:
	return Lang.pick(str(o["title"][0]), str(o["title"][1])).get_slice(" · ", 0)


## A small one's words, right of its face: the title in up to `most` lines, then how it is played and how long.
func _small(c: Button, o: Dictionary, most := 2) -> void:
	var x := c.size.y - 4.0 * pt
	var w := c.size.x - x - 6.0 * pt
	var sub := _label(c, 1, _line(PlayNow.brief(o)), UiKit.T_FINE, UiKit.SECONDARY_INK, Vector2(x, c.size.y - 6.0 * pt), w, 1)
	_label(c, 0, _short(o), UiKit.T_SUB, UiKit.GOLD if bool(o["next"]) else UiKit.INK, Vector2(x, sub.position.y), w, most)
	(c.get_child(2) as Label).visible = false


## Label `line` of `c`: `text` standing on `foot` (its bottom left), `most` lines high at most.
func _label(c: Button, line: int, text: String, size_pt: float, ink: Color, foot: Vector2, w: float, most: int) -> Label:
	var l := c.get_child(line) as Label
	var px := UiKit.px(size_pt, pt)
	l.visible = true
	var font := l.get_theme_font("font")
	l.text = text
	l.add_theme_font_size_override("font_size", px)
	l.add_theme_color_override("font_color", ink)
	var lines := most if font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > w else 1
	if lines > 1 and line == 0:  # "Chair race · Spire" breaks at its dot
		l.text = text.replace(" · ", "\n")
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if lines > 1 else TextServer.AUTOWRAP_OFF
	l.max_lines_visible = lines if lines > 1 else -1
	l.size = Vector2(w, ceilf(font.get_height(px)) * lines)
	l.position = foot - Vector2(0.0, l.size.y)
	return l


## A picture of game/art/mission_cards, null when there is none.
func _picture(name_: String) -> Texture2D:
	if not _art.has(name_):
		var path := ART + name_ + ".png"
		_art[name_] = load(path) as Texture2D if ResourceLoader.exists(path) else null
	return _art[name_]


## Card `i`: the place, the character before it, the dark the words stand on, the rim.
func _paint(i: int) -> void:
	if i >= offers.size():
		return
	var c := _cards[i]
	var o := offers[i]
	var big := i == pick and not folded
	var r := Rect2(Vector2.ZERO, c.size)
	var shape := _rounded(r, UiKit.R_CARD * pt)
	c.draw_colored_polygon(shape, NIGHT)
	var place := _picture("place_" + str(o["scene"]))
	if place != null:
		var k := maxf(r.size.x / place.get_width(), r.size.y / place.get_height())
		var ps := place.get_size() * k
		_fill(c, shape, Rect2((r.size - ps) * Vector2(0.5, 0.0), ps), place)
	var face := str(o["face"])
	var tex := _picture("face_" + face)
	# The chin stands at about two thirds of a portrait: that much of it clears the title.
	var title_y := (c.get_child(0) as Label).position.y
	var fh := clampf((title_y - 4.0 * pt) / 0.66, r.size.y * 0.62, r.size.y * 0.8) if big else r.size.y * 1.06
	if tex == null:
		var icon := str(QuestBook.ICONS.get(str(o["icon"]), ""))
		tex = _picture("icon_" + icon)
		if tex == null:
			tex = QuestBook.icon(str(o["icon"]))
		fh = r.size.y * (0.62 if big else 0.9)
	if tex != null:
		_fill(c, shape, Rect2((r.size.x - fh) * 0.72 if big else r.size.y - 4.0 * pt - fh, 4.0 * pt if big else 0.0, fh, fh), tex)
	if folded and i != pick:
		pass  # a face alone, no words to stand on
	elif big:
		_shade(c, shape, Vector2(0.0, title_y - 30.0 * pt), Vector2(0.0, title_y + 12.0 * pt), r)
	else:
		_shade(c, shape, Vector2(r.size.y - 22.0 * pt, 0.0), Vector2(r.size.y - 2.0 * pt, 0.0), r)
	var rim := shape.duplicate()
	rim.append(shape[0])
	c.draw_polyline(rim, UiKit.GOLD if big else UiKit.LINE2, (2.5 if big else 1.5) * pt, true)
	if big:
		var l := c.get_child(2) as Label
		var pill := Rect2(l.position - Vector2(9.0 * pt, 0.0), l.size + Vector2(18.0 * pt, 0.0))
		c.draw_colored_polygon(_rounded(pill, pill.size.y * 0.5), UiKit.GOLD)


## The part of `tex`, laid on `at`, that is inside `shape`.
static func _fill(ci: CanvasItem, shape: PackedVector2Array, at: Rect2, tex: Texture2D) -> void:
	var box := PackedVector2Array([at.position, Vector2(at.end.x, at.position.y), at.end, Vector2(at.position.x, at.end.y)])
	for part: PackedVector2Array in Geometry2D.intersect_polygons(shape, box):
		var uvs := PackedVector2Array()
		for p in part:
			uvs.append((p - at.position) / at.size)
		ci.draw_colored_polygon(part, Color.WHITE, uvs, tex)


## Night over `shape`: clear at `from`, nearly solid from `to` on (one of the two axes).
static func _shade(ci: CanvasItem, shape: PackedVector2Array, from: Vector2, to: Vector2, r: Rect2) -> void:
	var along := (to - from).normalized()
	var side := Vector2(along.y, along.x) * r.size
	for band: Array in [[from, to], [to, along * r.size]]:
		var a: Vector2 = band[0]
		var b: Vector2 = band[1]
		for part: PackedVector2Array in Geometry2D.intersect_polygons(shape, PackedVector2Array([a, a + side, b + side, b])):
			var cols := PackedColorArray()
			for p in part:
				cols.append(Color(NIGHT, SHADE * clampf((p - from).dot(along) / from.distance_to(to), 0.0, 1.0)))
			ci.draw_polygon(part, cols)


static func _rounded(r: Rect2, radius: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var q := minf(radius, minf(r.size.x, r.size.y) * 0.5)
	for k in 4:
		var c: Vector2 = [Vector2(r.end.x - q, r.position.y + q), r.end - Vector2(q, q), Vector2(r.position.x + q, r.end.y - q), r.position + Vector2(q, q)][k]
		for i in 9:
			out.append(c + Vector2.from_angle(-PI * 0.5 + PI * 0.5 * (k + i / 8.0)) * q)
	return out


## Where offer `i` is on the map (INF: nowhere).
func place_of(i: int) -> Vector2:
	var at: Vector2 = offers[i]["at"]
	return main_at if at == Vector2.INF and bool(offers[i]["next"]) else at


## The offers' faces on the map, drawn on `ci`: `to_screen` turns a map point into px there. The big card's
## comes last, over the others.
func paint_faces(ci: CanvasItem, to_screen: Callable) -> void:
	if not shown():
		return
	for i: int in _order():
		var o := offers[i]
		var box := _face_box(i, to_screen)
		var r := box.size.x * 0.5
		var at := box.get_center()
		var way: Vector2 = to_screen.call(place_of(i)) - at
		var tip := at + way.limit_length(r + 2.0 * STEM * pt)
		var side := way.normalized().orthogonal() * r * 0.5
		if way.length() > r:
			ci.draw_colored_polygon(PackedVector2Array([at + side + way.normalized() * r * 0.8, at - side + way.normalized() * r * 0.8, tip]), UiKit.ON_GOLD)
		var tex := Portraits.face(str(o["face"]))
		ci.draw_circle(at, r + 3.5 * pt, UiKit.ON_GOLD, true, -1.0, true)
		if tex != null:
			Portraits.paint(ci, at, r, tex, "", UiKit.GOLD if i == pick else Color.WHITE, 2.5 * pt)
			continue
		ci.draw_circle(at, r, UiKit.FACE_HI, true, -1.0, true)
		var icon := _picture("icon_" + str(QuestBook.ICONS.get(str(o["icon"]), "")))
		if icon == null:
			icon = QuestBook.icon(str(o["icon"]))
		if icon != null:
			ci.draw_texture_rect(icon, Rect2(at - Vector2.ONE * r * 0.75, Vector2.ONE * r * 1.5), false)
		ci.draw_arc(at, r, 0.0, TAU, 48, UiKit.GOLD if i == pick else Color.WHITE, 2.5 * pt, true)


## The offer whose face is under `at` (px), -1 none.
func face_at(at: Vector2, to_screen: Callable) -> int:
	var order := _order() if shown() else []
	order.reverse()
	for i: int in order:
		if _face_box(i, to_screen).get_center().distance_to(at) < UiKit.TOUCH * 0.5 * pt:
			return i
	return -1


## Where the faces stand (px): no name is written there.
func face_rects(to_screen: Callable) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for i: int in _order():
		out.append(_face_box(i, to_screen).grow(4.0 * pt))
	return out


## Face `i`: over its place on a point; under it, or higher, where it would stand on the car; at the
## edge of `free`, on the way to it, when it is further off.
func _face_box(i: int, to_screen: Callable) -> Rect2:
	var r := (FACE_R if i == pick else FACE_R_SMALL) * pt
	var foot: Vector2 = to_screen.call(place_of(i))
	var me: Vector2 = to_screen.call(car)
	var mid := foot
	for off: float in [-r - STEM * pt, r + STEM * pt, -r - 2.4 * STEM * pt]:
		mid = foot + Vector2(0.0, off)
		if mid.distance_to(me) > r + CAR_R * pt:
			break
	if free.has_area():
		mid = mid.clamp(free.position + Vector2(r, r), free.end - Vector2(r, r))
	return Rect2(mid - Vector2(r, r), Vector2(r, r) * 2.0)


## The offers with a place, the big card's last.
func _order() -> Array:
	var out := range(offers.size()).filter(func(i: int) -> bool: return i != pick and place_of(i) != Vector2.INF)
	if pick < offers.size() and place_of(pick) != Vector2.INF:
		out.append(pick)
	return out
