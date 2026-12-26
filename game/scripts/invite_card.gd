extends Control
## A quest's invite (F 2026-12-26: "with a picture, so that you want to pick it up"): the trailer card beside the car.
## On the left the mission's small film (art/scenes/invite_<id>.res, tools/pixel_scenes/invites.py) with a comment
## popping in over it, on the right what you will do in two short lines, what for, how long, and one gold button that starts
## it at once: no call to answer, no second card. The HUD owns and places it (hud.gd `show_invite`); the activity
## gives the words and the pay (activity.gd `_poster`), so no sum is typed here. Words: dialogue.json "invites", by
## questline id; a questline without words or film keeps the ringing card.
## Cost: one texture of 128 x 176 sent again twelve times a second, only while the card is up.

signal pressed(index: int)

const UiKit := preload("res://scripts/ui_kit.gd")
const Lang := preload("res://scripts/lang.gd")
const FILM := "res://art/scenes/invite_%s.res"
const DIALOGUE_PATH := "res://data/dialogue.json"
const GROUP := "invites"
## The card's most width and least height, in points (a phone 440 pt tall), and the film's share of the width.
const WIDTH := 360.0
const HEIGHT := 226.0
const LOW := 200.0
const FILM_SHARE := 0.42
const PAD := 14.0
const RADIUS := 16.0
const HEAD := 21.5
const HEAD_LEAST := 13.0
const BAR := 4.0
## The least width of a start button, and the room between two buttons.
const START_LEAST := 48.0
const APART := 6.0
## The pitch of the lines, of the font's own height.
const LINE := 0.94
## The first comment comes after this long, and each stays this long.
const SAY_AFTER := 1.1
const SAY_EVERY := 3.0

static var _words: Dictionary = {}

## What the card says (activity.gd `_poster`): "id", "head", "line", "reward", "tag" [pl, en], "go" and "say" rows of
## [pl, en], "life" (s until it goes, 0: it stays).
var row: Dictionary = {}
var buttons: HBoxContainer
var age := 0.0
## Without its second sentence: the small phone's last form.
var compact := false
var _pt := 1.0
var _film: PixelReel.Player
var _fps := 12.0
var _texture: ImageTexture
var _labels: Dictionary = {}
var _film_w := 0.0
var _boxes: Array[Rect2] = []


## [pl, en] of `tag`, [] when there is none.
static func words(tag: String) -> Array:
	if _words.is_empty():
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(DIALOGUE_PATH))
		for l: Array in (d as Dictionary).get(GROUP, []) if d is Dictionary else []:
			_words[str((l[2] as Dictionary)["only"])] = [str(l[0]), str(l[1])]
	return _words.get(tag, [])


## The words of questline `id`'s invite, {} when it has none (or no film).
static func of(id: String) -> Dictionary:
	if id == "" or words(id + "_head").is_empty() or not ResourceLoader.exists(FILM % id):
		return {}
	var say: Array = []
	while not words("%s_say%d" % [id, say.size() + 1]).is_empty():
		say.append(words("%s_say%d" % [id, say.size() + 1]))
	return {"id": id, "head": words(id + "_head"), "line": words(id + "_line"), "go": [words(id + "_go")], "say": say}


func _init() -> void:
	name = "invite"
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	visible = false
	for part: String in ["head", "gold", "line", "reward"]:
		_labels[part] = _label(self, UiKit.INK if part == "head" else (UiKit.SUB if part == "line" else UiKit.GOLD), 400 if part == "line" else 600)
	buttons = HBoxContainer.new()
	add_child(buttons)
	var over := Control.new()  # over the film: the edge, the comment, the time left
	over.name = "over"
	over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	over.draw.connect(_draw_over.bind(over))
	add_child(over)
	_labels["over"] = over
	for part: String in ["tag", "who", "says"]:
		_labels[part] = _label(over, UiKit.INK if part == "says" else UiKit.GOLD, 600)


func _label(parent: Node, colour: Color, weight: int) -> Label:
	var l := Label.new()
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_override("font", UiKit.font_for(weight))
	l.add_theme_color_override("font_color", colour)
	l.add_theme_constant_override("line_spacing", 0)
	parent.add_child(l)
	return l


## A new invite on the card.
func fill(what: Dictionary, pt: float) -> void:
	row = what
	_pt = pt
	age = 0.0
	compact = false
	var reel := load(FILM % row["id"]) as PixelReel
	_film = reel.player()
	_fps = reel.fps
	_texture = ImageTexture.create_from_image(_film.image)
	for b in buttons.get_children():
		buttons.remove_child(b)
		b.queue_free()
	buttons.add_theme_constant_override("separation", roundi(APART * pt))
	for i in starts() + 1:
		var no := i == starts()
		var b := Button.new()
		b.name = "button%d" % i
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(UiKit.TOUCH, UiKit.BUTTON_H) * pt
		if not no:
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		UiKit.style_button(b, UiKit.Kind.PRIMARY if i == 0 else UiKit.Kind.SECONDARY, pt, UiKit.T_BODY)
		b.add_theme_font_override("font", UiKit.font_for(600))
		b.clip_text = not no
		b.pressed.connect(func() -> void: pressed.emit(i))
		buttons.add_child(b)
	relabel()


## How many of its buttons start the quest; the one after them turns it down.
func starts() -> int:
	return (row.get("go", []) as Array).size()


func relabel() -> void:
	var head := _pick(row["head"]).to_upper().split("\n")
	(_labels["head"] as Label).text = "\n".join(head.slice(0, -1))
	(_labels["gold"] as Label).text = head[-1]
	(_labels["line"] as Label).text = _pick(row["line"])
	(_labels["reward"] as Label).text = _pick(row["reward"])
	for i in starts():
		var b := buttons.get_child(i) as Button
		b.text = _pick(row["go"][i])
		b.tooltip_text = b.text
		b.accessibility_name = b.text
	var no := buttons.get_child(starts()) as Button
	no.text = "×"
	no.accessibility_name = _pick(words("no"))
	no.tooltip_text = no.accessibility_name
	_chips()


func _pick(w: Array) -> String:
	return Lang.pick(str(w[0]), str(w[1])) if w.size() >= 2 else ""


## The card `w` points wide with its text `k` times the size; `short`: a phone under 400 pt tall. Sets its own size.
func lay(w: float, k: float, short: bool, without_line := false) -> void:
	compact = without_line
	# Two start buttons on a narrow card take their room from the film.
	_film_w = roundf(minf(w * FILM_SHARE, w - 2.0 * PAD - UiKit.TOUCH - starts() * (START_LEAST + APART)))
	var x := _film_w + PAD
	var room := w - x - PAD
	var y := 10.0 if short else PAD
	var head := HEAD * k * minf(1.0, w / 340.0)
	while head > HEAD_LEAST and (_lines("head", head, 600, room) + _lines("gold", head, 600, room) > 3
			or _widest("head", head) > room or _widest("gold", head) > room):
		head -= 0.5
	y = _put("head", x, y, room, head, 600)
	y = _put("gold", x, y, room, head, 600) + 5.0
	var line := _labels["line"] as Label
	line.visible = not compact
	if not compact:
		y = _put("line", x, y, room, minf(14.0 * k, 12.5 * k if short else INF), 400) + 5.0
	var small := 14.0 * k
	while small > 10.0 and _lines("reward", small, 600, room) > 1:
		small -= 0.5
	var reward_h := _height("reward", small, 600, room)
	var tail := reward_h + 6.0 + UiKit.BUTTON_H + (8.0 if short else PAD - 2.0) + BAR
	var h := maxf(y + tail, 0.0 if compact else (LOW if short else HEIGHT))
	_put("reward", x, h - tail, room, small, 600)
	buttons.position = Vector2(x, h - tail + reward_h + 6.0) * _pt
	buttons.size = Vector2(room, UiKit.BUTTON_H) * _pt
	for b: Button in buttons.get_children():
		_fit_button(b, room)
	custom_minimum_size = Vector2(w, h) * _pt
	size = custom_minimum_size
	(_labels["over"] as Control).size = size
	queue_redraw()
	_chips()


## The start words in one line inside their button.
func _fit_button(b: Button, room: float) -> void:
	var n := starts()
	var wide := (room - UiKit.TOUCH - APART * n) / n - 6.0
	var fs := 24.0 if b.text == "×" else (17.0 if n == 1 else 14.0)
	while fs > 9.0 and UiKit.measure_text(b.text, fs, _pt, UiKit.font_for(600)).x > wide * _pt and b.text != "×":
		fs -= 0.5
	b.add_theme_font_size_override("font_size", UiKit.px(fs, _pt))
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var box := b.get_theme_stylebox(state).duplicate() as StyleBox
		box.content_margin_left = 2.0 * _pt
		box.content_margin_right = 2.0 * _pt
		b.add_theme_stylebox_override(state, box)


func _height(part: String, fs: float, weight: int, room: float) -> float:
	var text := (_labels[part] as Label).text
	return 0.0 if text == "" else UiKit.font_for(weight).get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, room * _pt, UiKit.px(fs, _pt)).y / _pt


func _lines(part: String, fs: float, weight: int, room: float) -> int:
	return roundi(_height(part, fs, weight, room) * _pt / UiKit.font_for(weight).get_height(UiKit.px(fs, _pt)))


## The widest single word: it can't be broken.
func _widest(part: String, fs: float) -> float:
	var out := 0.0
	for word in (_labels[part] as Label).text.replace("\n", " ").split(" "):
		out = maxf(out, UiKit.measure_text(word, fs, _pt, UiKit.font_for(600)).x / _pt)
	return out


func _put(part: String, x: float, y: float, room: float, fs: float, weight: int) -> float:
	var l := _labels[part] as Label
	l.add_theme_font_size_override("font_size", UiKit.px(fs, _pt))
	# Lines closer than the font's own: the headline reads as one block.
	var pitch := UiKit.font_for(weight).get_height(UiKit.px(fs, _pt)) * LINE
	l.add_theme_constant_override("line_spacing", roundi(pitch - l.get_line_height()))
	l.position = Vector2(x, y) * _pt
	l.size = Vector2(room * _pt, 0.0)
	return y + _lines(part, fs, weight, room) * pitch / _pt


## The film and the clock, `dt` s while the card can be seen (hud.gd `_frame`).
func tick(dt: float) -> void:
	var said := _said()
	age += dt
	if _film.show(int(age * _fps) % _film.count()):
		_texture.update(_film.image)
		queue_redraw()
	if said != _said():
		_chips()
	elif float(row.get("life", 0.0)) > 0.0:
		(_labels["over"] as Control).queue_redraw()


## Which comment is up (-1: none yet).
func _said() -> int:
	var n := (row.get("say", []) as Array).size()
	return -1 if age < SAY_AFTER or n == 0 else int((age - SAY_AFTER) / SAY_EVERY) % n


func _draw() -> void:
	draw_style_box(UiKit.box(UiKit.CARD_SOLID, Color.TRANSPARENT, _pt, RADIUS, 0.0, 0.0), Rect2(Vector2.ZERO, size))
	# The film fills its side of the card, cut evenly, with the card's own round corners.
	var to := Vector2(_film_w * _pt, size.y)
	var art := Vector2(_film.image.get_size())
	var scale_up := maxf(to.x / art.x, to.y / art.y)
	var from := (art - to / scale_up) * 0.5 / art
	var share := to / scale_up / art
	var r := RADIUS * _pt
	var points := PackedVector2Array([Vector2(to.x, 0.0), to])
	for i in 9:
		points.append(Vector2(r, to.y - r) + Vector2.DOWN.rotated(PI * 0.5 * i / 8.0) * r)
	for i in 9:
		points.append(Vector2(r, r) + Vector2.LEFT.rotated(PI * 0.5 * i / 8.0) * r)
	var uvs := PackedVector2Array()
	for p in points:
		uvs.append(from + p / to * share)
	draw_colored_polygon(points, Color.WHITE, uvs, _texture)


func _draw_over(over: Control) -> void:
	for box: Rect2 in _boxes:
		over.draw_style_box(UiKit.box(UiKit.CARD, Color.TRANSPARENT, _pt, 8.0, 0.0, 0.0), box)
	var edge := UiKit.box(Color.TRANSPARENT, UiKit.GOLD, _pt, RADIUS, 2.5, 0.0)
	var life := float(row.get("life", 0.0))
	if life > 0.0:
		var left := clampf(1.0 - age / life, 0.0, 1.0)
		var x := (_film_w + PAD) * _pt
		over.draw_rect(Rect2(x, size.y - (BAR + 3.0) * _pt, (size.x - x - PAD * _pt) * left, BAR * 0.75 * _pt), UiKit.GOLD)
	over.draw_style_box(edge, Rect2(Vector2.ZERO, size))


## The words over the film, on dark chips: the tag at the top, a comment (who in gold, what they say) at the foot. Labels,
## because the v2 font drawn by hand came out as white blocks on the A56 (tools/check_ui_kit.py).
func _chips() -> void:
	if _film_w <= 0.0:
		return  # not laid out yet
	var tag := _pick(row.get("tag", []))
	if UiKit.measure_text(tag, 10.0, _pt, UiKit.font_for(600)).x > (_film_w - 26.0) * _pt:
		tag = "%s %s" % [tag.left(1), tag.get_slice("· ", 1)]  # "★ 1/6" on a narrow card
	_boxes.clear()
	if tag != "":
		_boxes.append(_chip("tag", "", 8.0, tag, ""))
	var n := _said()
	var both := _pick(row["say"][n]) if n >= 0 else ""
	var cut := both.find(": ")
	if both != "":
		_boxes.append(_chip("who", "says", -1.0, both.substr(0, cut + 1), both.substr(cut + 2)))
	(_labels["tag"] as Label).visible = tag != ""
	(_labels["who"] as Label).visible = both != ""
	(_labels["says"] as Label).visible = both != ""
	(_labels["over"] as Control).queue_redraw()


## One chip, `top` points down or (-1) at the film's foot; gives its box.
func _chip(first: String, second: String, top: float, who: String, text: String) -> Rect2:
	var font := UiKit.font_for(600)
	var pts := 12.0
	var room := (_film_w - 26.0) * _pt
	while pts > 9.0 and UiKit.measure_text(who, pts, _pt, font).x > room:
		pts -= 0.5
	var fs := UiKit.px(pts, _pt)
	var a := font.get_string_size(who, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
	var b := font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, room, fs) if text != "" else Vector2.ZERO
	var box := Vector2(minf(maxf(a.x, b.x), room), a.y + b.y) + Vector2(14.0, 6.0) * _pt
	var at := Vector2(8.0 * _pt, top * _pt if top >= 0.0 else size.y - box.y - 10.0 * _pt)
	var pen := at + Vector2(7.0, 3.0) * _pt
	for part: Array in [[first, who, 0.0], [second, text, a.y]]:
		if part[0] == "":
			continue
		var l := _labels[part[0]] as Label
		l.add_theme_font_size_override("font_size", fs)
		l.text = part[1]
		l.position = pen + Vector2(0.0, part[2])
		l.size = Vector2(room + 1.0, 0.0)
	return Rect2(at, box)
