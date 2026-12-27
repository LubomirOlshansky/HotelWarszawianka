## The pixel padel's cards: the start screen of a free visit (the cup's ladder, a single match against the
## pair you pick) and the result. Each draws itself and leaves its buttons in `buttons`, in canvas points;
## padel_match.gd asks `at` what a touch hit, or walks them with the keys and the pad.
extends RefCounted

const PixelKit := preload("res://scripts/pixel_kit.gd")
const Pairs := preload("res://scripts/padel_pairs.gd")
const Shapes := preload("res://scripts/padel_px/shapes.gd")
const Words := preload("res://scripts/padel_px/words.gd")
const Figures := preload("res://scripts/padel_px/figures.gd")
const Court := preload("res://scripts/padel_px/court.gd")
const Hud := preload("res://scripts/padel_px/hud.gd")

const INK := Hud.INK
const PLATE := Hud.PLATE
const PLATE_L := Hud.PLATE_L
const WHITE := Hud.WHITE
const MUTED := Hud.MUTED
const GOLD := Hud.GOLD
const US := Hud.US
const THEM := Hud.THEM
const GREEN := Color8(74, 176, 92)

## [what, rect] of the card on show, in the order the keys walk them.
var buttons: Array = []
var focus := 0
## The focus frame shows once the keys or the pad were used.
var keyed := false
var figures: Figures


func open(first := 0) -> void:
	focus = first
	buttons.clear()


## What lies under canvas point `p` ("" nothing), with a few points of grace round each button.
func at(p: Vector2) -> StringName:
	for b: Array in buttons:
		if (b[1] as Rect2).grow(3).has_point(p):
			return b[0]
	return &""


func walk(by: int) -> void:
	keyed = true
	if not buttons.is_empty():
		focus = posmod(focus + by, buttons.size())


func chosen() -> StringName:
	return buttons[focus][0] if focus < buttons.size() else &""


func _button(pen: PixelKit, what: StringName, r: Rect2, text: String, face: Color, ink := false) -> void:
	var on := keyed and buttons.size() == focus
	buttons.append([what, r])
	pen.card(r.position.x, r.position.y, r.size.x, r.size.y, INK, INK)
	pen.rect(r.position.x + 1, r.position.y + 1, r.size.x - 2, r.size.y - 4, face)
	pen.rect(r.position.x + 1, r.position.y + 1, r.size.x - 2, 1, face.lightened(0.4))
	pen.rect(r.position.x + 1, r.end.y - 3, r.size.x - 2, 2, face.darkened(0.3))
	if on:
		pen.frame(r.position.x - 2, r.position.y - 2, r.size.x + 4, r.size.y + 4, WHITE)
	var ty := r.position.y + roundf((r.size.y - 2) * 0.5) - 6
	if ink:
		pen.stamp(text, r.get_center().x, ty, INK, 1, true)
	else:
		Shapes.word(pen, text, r.get_center().x, ty, WHITE)


func _panel(pen: PixelKit, r: Rect2, title: String, col: Color) -> void:
	pen.card(r.position.x, r.position.y, r.size.x, r.size.y, INK, INK)
	pen.rect(r.position.x + 1, r.position.y + 1, r.size.x - 2, r.size.y - 2, PLATE)
	pen.rect(r.position.x + 1, r.position.y + 1, r.size.x - 2, 15, col)
	Shapes.word(pen, title, r.get_center().x, r.position.y + 2, WHITE)


## Two heads side by side, in a box of their own; `state` 1 beaten, 0 next, -1 still to come.
func _heads(pen: PixelKit, players: Array, x: float, y: float, state: int, t := 0.0) -> void:
	var tint := Color.WHITE if state >= 0 else Color(0.42, 0.44, 0.62)
	var bob := 1.0 if state == 0 and fmod(t, 0.7) < 0.35 else 0.0
	figures.head(pen, players[1], x + 13, y - bob, false, tint)
	figures.head(pen, players[0], x, y + bob - 1, false, tint)


## The start screen over a court where four bots play. `pair` is the single match's pick.
func start(pen: PixelKit, w: int, h: int, t: float, cup: Dictionary, pair: int, title: String) -> void:
	buttons.clear()
	Shapes.word(pen, title, w * 0.5, 6, GOLD, 3 if PixelKit.text_w(title, 3) < w - 70 else 2)
	var y := 38.0
	var tall := minf(h - y - 8.0, 162.0)
	y += roundf((h - y - 8.0 - tall) * 0.5)
	var cw := minf(208.0, roundf(w * 0.5) - 14.0)
	var left := Rect2(roundf(w * 0.5) - cw - 4, y, cw, tall)
	var right := Rect2(roundf(w * 0.5) + 4, y, cw, tall)
	var at_round := clampi(int(cup.get("round", 0)), 0, Pairs.FINAL)
	var titles := int(cup.get("titles", 0))
	# The cup: five pairs in a ladder, the beaten ones ticked, the next one lit.
	_panel(pen, left, Words.shared("cup"), Hud.US_D)
	var step := (cw - 12.0) / 5.0
	for i in 5:
		var x := left.position.x + 6 + roundf(i * step)
		var r := Rect2(x, y + 20, step - 2, 32)
		var now := i == at_round
		pen.rect(r.position.x, r.position.y, r.size.x, r.size.y, PLATE_L if now else INK)
		if now:
			pen.frame(r.position.x - 1, r.position.y - 1, r.size.x + 2, r.size.y + 2, GOLD)
		_heads(pen, Pairs.pair(i)["players"], roundf(r.get_center().x) - 21, r.position.y + 5, 1 if i < at_round else (0 if now else -1), t)
		if i < at_round:
			_tick(pen, r.end.x - 10, r.position.y + 1)
	var next := Pairs.pair(at_round)
	pen.stamp(Words.shared("cup_round", {"n": at_round + 1, "names": ""}).trim_suffix(" · "), left.get_center().x, y + 55, GOLD, 1, true)
	pen.stamp(_names(next), left.get_center().x, y + 66, WHITE, 1, true)
	_lines(pen, Words.pair(next["id"], "d"), left, y + 80, 3)
	if titles > 0:
		pen.stamp(Words.shared("cup_titles", {"n": titles}), left.get_center().x, left.end.y - 41, GOLD, 1, true)
	_button(pen, &"cup", Rect2(left.position.x + 8, left.end.y - 29, cw - 16, 24), Words.shared("start_match"), US)
	# One match: pick the pair.
	_panel(pen, right, Words.one("single"), Color8(24, 132, 172))
	var pick := Pairs.pair(pair)
	var mid := roundf(right.get_center().x)
	pen.rect(right.position.x + 38, y + 20, cw - 76, 52, Color8(45, 49, 53))
	pen.rect(right.position.x + 38, y + 62, cw - 76, 1, WHITE)
	for k in 2:
		var x := mid - 16 + k * 36
		Court.shadow(pen, Vector2(x, y + 67), 9)
		figures.draw(pen, pick["players"][k], int(t * 6.0 + k * 2) % 4, Vector2(x, y + 67), false)
	_button(pen, &"prev", Rect2(right.position.x + 8, y + 28, 26, 34), "←", PLATE_L)
	_button(pen, &"next", Rect2(right.end.x - 34, y + 28, 26, 34), "→", PLATE_L)
	pen.stamp(_names(pick), mid, y + 76, WHITE, 1, true)
	_lines(pen, Words.pair(pick["id"], "d"), right, y + 88, 3)
	var how := Words.shared("howto")
	var hw := maxf(62.0, PixelKit.text_w(how) + 10.0)
	_button(pen, &"howto", Rect2(right.position.x + 8, right.end.y - 29, hw, 24), how, PLATE_L)
	_button(pen, &"single", Rect2(right.position.x + 12 + hw, right.end.y - 29, cw - 20 - hw, 24), Words.shared("start_match"), THEM.darkened(0.12))


static func _names(pair: Dictionary) -> String:
	return "%s + %s" % pair["names"]


func _lines(pen: PixelKit, text: String, r: Rect2, y: float, most: int) -> void:
	var lines := PixelKit.wrap(text, int(r.size.x - 14))
	for i in mini(lines.size(), most):
		pen.stamp(lines[i], r.get_center().x, y + i * 11, MUTED, 1, true)


func _tick(pen: PixelKit, x: float, y: float) -> void:
	pen.rect(x, y, 9, 9, INK)
	for p: Vector2i in [Vector2i(1, 4), Vector2i(2, 5), Vector2i(3, 6), Vector2i(4, 5), Vector2i(5, 4), Vector2i(6, 3), Vector2i(7, 2)]:
		pen.rect(x + p.x, y + p.y, 1, 2, GREEN.lightened(0.3))


## The result. `r`: won, games [us, them], us / them (sheet names), quote, rows [[words, number]], pay (""
## none), next ("" none), cup ("" none), buttons [[what, words, main]].
func result(pen: PixelKit, w: int, h: int, t: float, r: Dictionary) -> void:
	buttons.clear()
	var won: bool = r["won"]
	var pw := minf(w - 40.0, 330.0)
	var x := roundf(w * 0.5 - pw * 0.5)
	var rows: Array = r["rows"]
	var foot: Array = []
	for line: Array in [[r["pay"], GOLD], [r["cup"], WHITE], [r["next"], MUTED]]:
		if line[0] != "":
			foot.append(line)
	var tall := 86.0 + 15.0 + foot.size() * 12.0 + 32.0
	var y := roundf(maxf(20.0, (h - tall) * 0.5 + 8.0))
	pen.card(x, y, pw, tall, INK, INK)
	pen.rect(x + 1, y + 1, pw - 2, tall - 2, PLATE)
	pen.rect(x + 1, y + 1, pw - 2, 12, US if won else THEM)
	var title := Words.one("win" if won else "lose")
	# The title stands half above the card, so a plate keeps the hall's own sign from showing through it.
	var plate := float(PixelKit.text_w(title, 3) + 16)
	pen.card(roundf((w - plate) * 0.5), y - 22, plate, 26, PLATE, INK)
	Shapes.word(pen, title, w * 0.5, y - 18, GOLD if won else WHITE, 3)
	# The two pairs with the games between them: the winners jump, the others look at their feet.
	var us: Array = r["us"]
	var them: Array = r["them"]
	for k in 2:
		for side in 2:
			var happy: bool = won == (side == 0)
			var pic := (29 + int(t * 9.0 + k * 2) % 4) if happy else 33 + (k + int(t * 1.5)) % 2
			var px := x + 26 + k * 26 if side == 0 else x + pw - 26 - k * 26
			figures.draw(pen, (us if side == 0 else them)[k], pic, Vector2(px, y + 62), side == 0)
	var games: Array = r["games"]
	Shapes.word(pen, "%d:%d" % games, w * 0.5, y + 14, WHITE, 3)
	var cell := (pw - 12.0) / maxf(rows.size(), 1.0)
	for i in rows.size():
		var cx := x + 6 + cell * (i + 0.5)
		pen.rect(x + 6 + cell * i + 1, y + 67, cell - 2, 25, INK)
		pen.stamp(str(rows[i][1]), cx, y + 67, WHITE, 1, true)
		pen.stamp(str(rows[i][0]), cx, y + 79, MUTED, 1, true)
	var fy := y + 95
	for line: Array in foot:
		pen.stamp(line[0], w * 0.5, fy, line[1], 1, true)
		fy += 12
	var quote := PixelKit.wrap(r["quote"], int(pw - 170))
	for i in mini(quote.size(), 2):
		pen.stamp(quote[i], w * 0.5, y + 45 + i * 10, MUTED, 1, true)
	var list: Array = r["buttons"]
	var bw := (pw - 12.0 - (list.size() - 1) * 4.0) / list.size()
	for i in list.size():
		var b: Array = list[i]
		_button(pen, b[0], Rect2(roundf(x + 6 + i * (bw + 4)), y + tall - 29, roundf(bw), 24), b[1], (US if won else THEM.darkened(0.12)) if b[2] else PLATE_L)
