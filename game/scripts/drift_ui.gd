extends Control
## The drift stadium's own screen without the controls (Bokiem na Narodowym; drift_pad.gd adds the thumbs and the big
## numbers), on a CanvasLayer of the root viewport while the city's HUD is hidden. In the UI kit's tokens (ui_kit.gd),
## words from drift_tracks.json "words" (Polish or English).
##   - The top strip (TOP_SHARE of the height): the stage's word (ROZGRZEWKA, KWALIFIKACJE, FINAŁ), the run's time and
##     the best on the left, PONÓW (not in the final) and ✕ on the right.
##   - A flash for what happened (ZAKSIĘGOWANE +640 in green, BĄCZEK! in red, ZONA!, PRZEKŁADKA!).
##   - A tip or a line said by someone (`say`: Lena, Hrabia, Darek). It stays its time, under a card too: a thumb put
##     down doesn't take a person's words away.
##   - The card with the stage's own buttons (`show_card`: PONÓW, WYJDŹ, any other comes out of `card_button`).
##   - In the final the live bar: TY 2 240 · HRABIA 1 900 over a bar whose two sides fill as each scores.

const UiKit := preload("res://scripts/ui_kit.gd")
const Lang := preload("res://scripts/lang.gd")
const DriftLine := preload("res://scripts/drift_line.gd")

signal retry_pressed
signal leave_pressed
## A button of `show_card` other than PONÓW and WYJDŹ, by its id.
signal card_button(id: String)

## The top strip's share of the screen's height (0b.3: the pad is everything under it).
const TOP_SHARE := 0.18
const FLASH_S := 1.3
const PLATE_A := 0.62

var pt := 1.0
var best := 0
var clock := 0.0
## The stage's word on the top strip ("" none), and whether points count (not in the warm-up: no numbers then).
var stage := ""
var scored := true
## PONÓW in the strip; drift_event.gd hides it in the final and on the podium.
var retry_on := true
## The final's live bar: on, your total, Hrabia's.
var bar_on := false
var bar_you := 0
var bar_him := 0

## A bigger card over the whole screen (drift_picker.gd): with `ids()` and `pressed`; null on a plain screen.
var sheet: Control
## The goal that counts live, under the time ("" none).
var goal := ""

var _left: Label
var _flash: Label
var _tip: Label
var _card: PanelContainer
var _card_head: Label
var _card_text: Label
var _flash_t := 0.0
var _tip_t := 0.0
## A person says the tip: only its time takes it away.
var _spoken := false
var _row: HBoxContainer
var _bar: Label
var _retry_b: Button
var _strip: HBoxContainer


static func w(id: String) -> String:
	return pick(DriftLine.word(id))


## A [pl, en] in the game's language.
static func pick(pair: Array) -> String:
	return Lang.pick(str(pair[0]), str(pair[1]))


## Thousands with a thin gap, as the city's money: 12 340.
static func num(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = " " + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if n < 0 else "") + s + out


func build(points: float) -> void:
	pt = points
	set_anchors_preset(Control.PRESET_TOP_LEFT)  # under a CanvasLayer: `_process` gives it the screen's size
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var strip := HBoxContainer.new()
	strip.name = "TopStrip"
	strip.set_anchors_preset(Control.PRESET_TOP_WIDE)
	strip.offset_left = UiKit.px(UiKit.PAD + 40.0, pt)
	strip.offset_right = -UiKit.px(UiKit.PAD + 40.0, pt)
	strip.offset_top = UiKit.px(UiKit.GAP, pt)
	strip.add_theme_constant_override("separation", UiKit.px(UiKit.GAP, pt))
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(strip)
	_strip = strip
	_left = _label(strip, "body", UiKit.T_BODY)
	_left.add_theme_color_override("font_outline_color", UiKit.OUTLINE)
	_left.add_theme_constant_override("outline_size", UiKit.px(3.0, pt))
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.add_child(gap)
	_retry_b = _button(strip, w("retry"), UiKit.Kind.SECONDARY)
	_retry_b.pressed.connect(func() -> void: retry_pressed.emit())
	_button(strip, "✕", UiKit.Kind.DANGER).pressed.connect(func() -> void: leave_pressed.emit())
	_flash = _label(self, "title", UiKit.T_BANNER * 0.7)
	_flash.add_theme_color_override("font_outline_color", UiKit.OUTLINE)
	_flash.add_theme_constant_override("outline_size", UiKit.px(4.0, pt))
	_flash.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tip = _label(self, "body", UiKit.T_BODY)
	_tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tip.clip_text = true  # `_process` gives it the height of its lines
	var box := UiKit.glass(pt)
	box.bg_color.a = 0.9  # read over the crowd
	_tip.add_theme_stylebox_override("normal", box)
	_card = PanelContainer.new()
	_card.add_theme_stylebox_override("panel", UiKit.card(pt))
	_card.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_card)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", UiKit.px(UiKit.GAP, pt))
	_card.add_child(col)
	_card_head = _label(col, "title", UiKit.T_BANNER * 0.7)
	_card_head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_card_head.add_theme_color_override("font_color", UiKit.GOLD)
	_card_text = _label(col, "body", UiKit.T_BODY)
	_card_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_row = HBoxContainer.new()
	_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_row.add_theme_constant_override("separation", UiKit.px(UiKit.GAP, pt))
	col.add_child(_row)
	_card.visible = false
	_bar = _label(self, "body", UiKit.T_BODY)
	_bar.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_bar.add_theme_color_override("font_outline_color", UiKit.OUTLINE)
	_bar.add_theme_constant_override("outline_size", UiKit.px(3.0, pt))
	_bar.visible = false
	# The flashes over the run's card (BANKED +640 came under it).
	move_child(_flash, -1)


func _label(parent: Control, role: String, size_pt: float) -> Label:
	var l := Label.new()
	UiKit.style_label(l, role, pt, size_pt)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func _button(parent: Control, text: String, kind: int) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	UiKit.style_button(b, kind, pt)
	b.custom_minimum_size = Vector2(UiKit.px(UiKit.TOUCH, pt), UiKit.px(UiKit.TOUCH, pt))
	parent.add_child(b)
	return b


## A screen point is on the pad (not the top strip, not a button or the card).
func on_pad(at: Vector2) -> bool:
	if at.y < size.y * TOP_SHARE:
		return false
	if sheet != null and sheet.visible:
		return false
	return not (_card.visible and _card.get_global_rect().has_point(at))


## A word flashes for FLASH_S s: `id` of the words, `extra` after it, in `colour`.
func flash(id: String, extra := "", colour := UiKit.GOLD) -> void:
	_flash.text = w(id) + ("" if extra == "" else " " + extra)
	_flash.add_theme_color_override("font_color", colour)
	_flash_t = FLASH_S


## A thumb put down fades a tip nobody says.
func _tip_gone() -> void:
	if not _spoken:
		_tip_t = minf(_tip_t, 0.25)


## `who` says `text` in the tip box for `seconds` ("" nobody: a tip).
func say(who: String, text: String, seconds := 5.0) -> void:
	_tip.text = (who + ": " if who != "" else "") + text
	_tip_t = seconds
	_spoken = who != ""


## Nothing said, nothing flashing (leaving: the next visit began with the last one's words).
func quiet() -> void:
	_flash_t = 0.0
	_tip_t = 0.0


## The tip box is up (drift_event.gd waits for one line before the next).
func saying() -> bool:
	return _tip_t > 0.0


## The card with `text` and its buttons, [id, word key] each, the first the primary: "retry" and
## "leave" press PONÓW and WYJDŹ, any other id comes out of `card_button`. `head`: big and gold over the text.
func show_card(text: String, buttons: Array, head := "") -> void:
	_card_head.text = head
	_card_head.visible = head != ""
	_card_text.text = text
	for c in _row.get_children():
		_row.remove_child(c)  # or the next button can't have its name until the frame ends
		c.queue_free()
	for i in buttons.size():
		var id := str(buttons[i][0])
		var b := _button(_row, w(str(buttons[i][1])), UiKit.Kind.PRIMARY if i == 0 else UiKit.Kind.SECONDARY)
		b.name = "Card_" + id
		b.pressed.connect(func() -> void: press_card(id))
	_card.visible = true


## A card's button by its id (the buttons, and drift_event.gd's bot on its test runs).
func press_card(id: String) -> void:
	if sheet != null and sheet.visible:
		sheet.pressed.emit(id)
		return
	if not _card.visible:
		return
	match id:
		"retry":
			retry_pressed.emit()
		"leave":
			leave_pressed.emit()
		_:
			card_button.emit(id)


## The ids of the card's buttons now, in order (none when the card is down).
func card_ids() -> PackedStringArray:
	var out := PackedStringArray()
	if sheet != null and sheet.visible:
		return sheet.ids()
	if _card.visible:
		for c in _row.get_children():
			if not c.is_queued_for_deletion():
				out.append(str(c.name).trim_prefix("Card_"))
	return out


func card_text() -> String:
	return (_card_head.text + "\n" if _card_head.visible else "") + _card_text.text if _card.visible else ""


func hide_result() -> void:
	_card.visible = false
	if sheet != null:
		sheet.visible = false


## A card is up: nobody drives.
func result_up() -> bool:
	return _card.visible or sheet != null and sheet.visible


func _process(dt: float) -> void:
	if size != get_viewport_rect().size:
		size = get_viewport_rect().size  # a Control under a CanvasLayer: its rect is the screen's
	var up := result_up()  # nobody drives: the last run's clock says nothing, and the card has its own PONÓW
	var lines := PackedStringArray([stage] if stage != "" else [])
	if not up:
		lines.append("%s %.0f" % [w("time"), clock] + ("   %s %s" % [w("best"), num(best)] if best > 0 and scored and not bar_on else ""))
		if goal != "":
			lines.append(goal)
	_left.text = "\n".join(lines)
	_retry_b.visible = retry_on and not up
	_bar.visible = bar_on
	if bar_on:
		_bar.text = "%s %s  ·  %s %s" % [w("you"), num(bar_you), w("hrabia"), num(bar_him)]
		_bar.reset_size()
		_bar.position = Vector2(size.x * 0.5 - _bar.size.x * 0.5, bar_rect().end.y + UiKit.px(3.0, pt))
	_tip_t -= dt
	_tip.visible = _tip_t > 0.0
	if _tip.visible:
		_tip.modulate.a = clampf(_tip_t / 0.4, 0.0, 1.0)
		# At the side, off the road and Hrabia's car in the middle; about a card it is wide, under the card.
		var wide := minf(size.x * 0.6, UiKit.px(520.0, pt)) if _card.visible else size.x * 0.3
		_tip.custom_minimum_size.x = wide
		_tip.size = Vector2(wide, _tip_height(wide))
		_tip.position = Vector2(size.x * 0.5 - wide * 0.5 if _card.visible else _strip.position.x, size.y * 0.2)
	if _card.visible:
		_card.reset_size()
		_card.position = (size - _card.size) * 0.5
		if _tip.visible:  # what is said about it stands under it
			_tip.position.y = size.y - _tip.size.y - UiKit.px(8.0, pt)
			_card.position.y = maxf(UiKit.px(8.0, pt), minf(_card.position.y, _tip.position.y - _card.size.y - UiKit.px(8.0, pt)))
	_flash_t -= dt
	_flash.visible = _flash_t > 0.0
	if _flash.visible:
		_flash.modulate.a = clampf(_flash_t / 0.3, 0.0, 1.0)
		_flash.reset_size()
		var fy := size.y * 0.24
		if _bar.visible:  # under the final's numbers, not on them
			fy = maxf(fy, _bar.position.y + _bar.size.y + UiKit.px(6.0, pt))
		if _card.visible:  # over the run's card, not on it
			fy = minf(fy, _card.position.y - _flash.size.y - UiKit.px(8.0, pt))
			_flash.visible = fy > 0.0
		_flash.position = Vector2(size.x * 0.5 - _flash.size.x * 0.5, fy)
	queue_redraw()


## The tip's height at this width by its font: the label's own is a frame late, and its first frame filled the screen.
func _tip_height(wide: float) -> float:
	var box := _tip.get_theme_stylebox("normal")
	var text := _tip.get_theme_font("font").get_multiline_string_size(_tip.text, HORIZONTAL_ALIGNMENT_CENTER,
			wide - box.get_minimum_size().x, _tip.get_theme_font_size("font_size"))
	var lines := roundi(text.y / _tip.get_theme_font("font").get_height(_tip.get_theme_font_size("font_size")))
	return text.y + box.get_minimum_size().y + maxi(0, lines - 1) * _tip.get_theme_constant("line_spacing")  # without it the last line was cut


## For tools/check_hud.gd: the rects the numbers must keep off.
func layout_rects() -> Dictionary:
	var out := {}
	for c in _strip.get_children():
		if c is Control and (c as Control).visible and not (c as Control).size_flags_horizontal & Control.SIZE_EXPAND:
			out[String(c.name)] = (c as Control).get_global_rect()
	if _bar.visible:
		out["bar"] = _bar.get_global_rect()
		out["bar_line"] = Rect2(get_global_rect().position + bar_rect().position, bar_rect().size)
	return out


## The final's bar: in the middle of the top, between the strip's words and its buttons.
func bar_rect() -> Rect2:
	var wide := minf(size.x * 0.34, float(UiKit.px(300.0, pt)))
	return Rect2(Vector2(size.x * 0.5 - wide * 0.5, UiKit.px(12.0, pt)), Vector2(wide, UiKit.px(10.0, pt)))


## A dark plate behind words that would stand on the adverts and the crowd.
func plate(r: Rect2) -> void:
	var box := UiKit.glass(pt)
	box.bg_color.a = PLATE_A
	r.position -= global_position
	draw_style_box(box, r.grow_individual(UiKit.px(8.0, pt), UiKit.px(4.0, pt), UiKit.px(8.0, pt), UiKit.px(2.0, pt)))


## The live bar: your side gold from the left, Hrabia's red from the right, each its share of the two totals so far
## (half and half before anyone scores).
func _draw() -> void:
	if _left.text != "" and not result_up():
		plate(_left.get_global_rect())
	if not bar_on:
		return
	var r := bar_rect()
	var all := float(bar_you + bar_him)
	var share := 0.5 if all <= 0.0 else float(bar_you) / all
	draw_rect(r.grow(float(UiKit.px(2.0, pt))), UiKit.GLASS)
	draw_rect(Rect2(r.position, Vector2(r.size.x * share, r.size.y)), UiKit.GOLD)
	draw_rect(Rect2(r.position + Vector2(r.size.x * share, 0.0), Vector2(r.size.x * (1.0 - share), r.size.y)), UiKit.ALERT)
	var mid := r.get_center().x
	draw_line(Vector2(mid, r.position.y - r.size.y * 0.4), Vector2(mid, r.end.y + r.size.y * 0.4), UiKit.INK, float(UiKit.px(2.0, pt)))
