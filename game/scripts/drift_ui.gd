extends Control
## The drift stadium's own screen (Bokiem na Narodowym, the grey box: critique-drift.md section 4;
## docs/design/drift-narodowy.md 0b.3), on a CanvasLayer of the root viewport while the city's HUD is
## hidden. In the UI kit's tokens (ui_kit.gd), words from drift_tracks.json "words" (Polish or English).
##   - The top strip (TOP_SHARE of the height): WYNIK (the banked total) and the best, the run's
##     clock, and WIDOK Z GÓRY, PONÓW and ✕.
##   - The unbanked pile in gold above the car (`pile_at`, the stadium projects the car) with the
##     chain's chip (×3); a flash for what happened (ZAKSIĘGOWANE +2 340 in green, PRZEPADŁO in red,
##     ZONA!, KLIP!, PRZEKŁADKA!, IDEALNIE!, ZŁA STRONA, ZA WOLNO, BĄCZEK!).
##   - The tips at the start; the run's card at its end (the total, LINIA, KĄT, STYL; PONÓW, WYJDŹ).
##   - PR 3 (drift_event.gd, the side quest): the stage's word on the top strip (ROZGRZEWKA,
##     KWALIFIKACJE, FINAŁ), the total hidden in the unscored warm-up, a line said by someone (Lena's
##     tips, Hrabia, Darek: `say`), a card with the stage's own buttons (`show_card`: `card_button`),
##     and in the final the live bar (critique-drift.md change 8c): TY 6 240 · HRABIA 5 900 over a bar
##     whose two sides fill as each scores.
##   - Change 4: the angle's arc only in WIDOK Z GÓRY (a 2D copy of the floor's wedge; in the iso view
##     the wedge under the car is the gauge).
## Everything under the top strip is the thumb's pad: `_input` hands its touches to the stadium
## (`thumb`); the top strip and the card keep theirs for their buttons.

const UiKit := preload("res://scripts/ui_kit.gd")
const Lang := preload("res://scripts/lang.gd")
const DriftLine := preload("res://scripts/drift_line.gd")

signal top_pressed
signal retry_pressed
signal leave_pressed
## The thumb on the pad (or Space on a keyboard): down or up, the touch's index.
signal thumb(down: bool, index: int)
## PR 3: a button of `show_card` other than PONÓW and WYJDŹ, by its id.
signal card_button(id: String)

## The top strip's share of the screen's height (0b.3: the pad is everything under it).
const TOP_SHARE := 0.18
const FLASH_S := 1.3

var pt := 1.0
## The pile's screen point (set each frame by the stadium; off screen hides it).
var pile_at := Vector2(-1000, -1000)
var pile := 0
var chain := 1
var total := 0
var best := 0
var clock := 0.0
## The arc (WIDOK Z GÓRY only): the slip (°) and the bend's side (+1 left, -1 right, 0 none).
var arc_on := false
var arc_beta := 0.0
var arc_side := 0
## The flick cue (the Autopilot's runs: no flick was seen): the car's screen point and the seconds to
## the next sign change (INF: none near). A ring closes on the car as the moment comes, green while
## the window is open (gold within the full-credit 0.15 s), with TERAZ! / NOW! over it.
var car_at := Vector2(-1000, -1000)
var cue_dt := INF
var cue_before := 0.35
var cue_after := 0.5
var cue_perfect := 0.15
## PR 3: the stage's word on the top strip ("" none), whether the total shows (not in the warm-up), the
## final's live bar (on, your total, Hrabia's).
var stage := ""
var scored := true
## The battle's running total is shown by its own bar, including when the stage card is open.
var show_total := true
## PR 3 (Fable's review): PONÓW in the strip; drift_event.gd hides it in the final and on the podium.
var retry_on := true
var bar_on := false
var bar_you := 0
var bar_him := 0

var _total: Label
var _clock: Label
var _pile: Label
var _chip: Label
var _flash: Label
var _now: Label
var _tip: Label
var _top: Button
var _card: PanelContainer
var _card_text: Label
var _flash_t := 0.0
var _tip_t := 0.0
var _row: HBoxContainer
var _bar: Label
var _retry_b: Button
var _strip: HBoxContainer


static func w(id: String) -> String:
	var p := DriftLine.word(id)
	return Lang.pick(str(p[0]), str(p[1]))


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
	set_anchors_preset(Control.PRESET_FULL_RECT)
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
	_total = _label(strip, "title", UiKit.T_TITLE)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.add_child(gap)
	_clock = _label(strip, "body", UiKit.T_TITLE)
	var gap2 := Control.new()
	gap2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gap2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.add_child(gap2)
	_top = _button(strip, w("top"), UiKit.Kind.SECONDARY)
	_top.pressed.connect(func() -> void: top_pressed.emit())
	_retry_b = _button(strip, w("retry"), UiKit.Kind.SECONDARY)
	_retry_b.pressed.connect(func() -> void: retry_pressed.emit())
	_button(strip, "✕", UiKit.Kind.DANGER).pressed.connect(func() -> void: leave_pressed.emit())
	_pile = _label(self, "title", UiKit.T_BANNER * 0.8)
	_pile.add_theme_color_override("font_outline_color", UiKit.OUTLINE)
	_pile.add_theme_constant_override("outline_size", UiKit.px(4.0, pt))
	_chip = _label(self, "body", UiKit.T_TITLE)
	_chip.add_theme_color_override("font_color", UiKit.ON_GOLD)
	var chip_box := UiKit.box(UiKit.GOLD, UiKit.GOLD_PRESS, pt, UiKit.R_PILL, UiKit.EDGE_W, 6.0)
	_chip.add_theme_stylebox_override("normal", chip_box)
	_flash = _label(self, "title", UiKit.T_BANNER * 0.7)
	_flash.add_theme_color_override("font_outline_color", UiKit.OUTLINE)
	_flash.add_theme_constant_override("outline_size", UiKit.px(4.0, pt))
	_flash.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tip = _label(self, "body", UiKit.T_BODY)
	_tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tip.add_theme_stylebox_override("normal", UiKit.glass(pt))
	_card = PanelContainer.new()
	_card.add_theme_stylebox_override("panel", UiKit.card(pt))
	_card.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_card)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", UiKit.px(UiKit.GAP, pt))
	_card.add_child(col)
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
	_now = _label(self, "title", UiKit.T_TITLE)
	_now.add_theme_color_override("font_outline_color", UiKit.OUTLINE)
	_now.add_theme_constant_override("outline_size", UiKit.px(4.0, pt))
	_now.text = w("now")
	_now.visible = false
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
	return not (_card.visible and _card.get_global_rect().has_point(at))


## The pad: a touch that starts under the top strip (not on the card) is the thumb; its release counts
## wherever it is. The project emulates touch from the mouse, so a Mac's click is a touch too.
func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if t.pressed and not on_pad(t.position):
			return
		if t.pressed:
			_tip_gone()
		thumb.emit(t.pressed, t.index)
	elif event is InputEventKey:
		# The keys are the stadium's while it is on (the PR review): Space is the thumb, Esc the ✕ (the
		# settings panel lives in the hidden HUD), and the city's keys (camera, M, K, H, ...) do nothing.
		var k := event as InputEventKey
		if not k.echo and k.physical_keycode == KEY_SPACE:
			if k.pressed:
				_tip_gone()
			thumb.emit(k.pressed, 99)
		elif k.pressed and not k.echo and k.physical_keycode == KEY_ESCAPE:
			leave_pressed.emit()
		get_viewport().set_input_as_handled()
	elif event is InputEventJoypadButton or event is InputEventJoypadMotion or event is InputEventMagnifyGesture \
			or event is InputEventPanGesture or (event is InputEventMouseButton and (event as InputEventMouseButton).button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]):
		get_viewport().set_input_as_handled()  # no city zoom, view flick or pad command under the stadium


## A word flashes for FLASH_S s: `id` of the words, `extra` after it, in `colour`.
func flash(id: String, extra := "", colour := UiKit.GOLD) -> void:
	_flash.text = w(id) + ("" if extra == "" else " " + extra)
	_flash.add_theme_color_override("font_color", colour)
	_flash_t = FLASH_S


## The first thumb press fades the tips out (PR 2 review: the card covered the lower track).
func _tip_gone() -> void:
	_tip_t = minf(_tip_t, 0.25)


func show_tips() -> void:
	_tip.text = w("tip") + "\n" + w("tip_wedge")
	_tip_t = 7.0


## PR 3: `who` says `text` in the tip box for `seconds` (Lena's tips in the warm-up, Hrabia before the final).
func say(who: String, text: String, seconds := 5.0) -> void:
	_tip.text = (who + ": " if who != "" else "") + text
	_tip_t = seconds


## The tip box is up (drift_event.gd waits for one line before the next).
func saying() -> bool:
	return _tip_t > 0.0


func set_top(on: bool) -> void:
	_top.text = w("iso") if on else w("top")
	arc_on = on


## The run's card: the total and the three cards (LINIA, KĄT, STYL), the best so far.
func show_result(run_total: int, cards: Dictionary, best_total: int) -> void:
	show_card(result_text(run_total, cards, best_total), [["retry", "retry"], ["leave", "leave"]])


## The run's lines: the total, LINIA, KĄT, STYL and the best.
static func result_text(run_total: int, cards: Dictionary, best_total: int) -> String:
	return "%s · %s\n\n%s  %s\n%s  %s\n%s  %s\n\n%s  %s" % [w("run"), num(run_total),
			w("linia"), num(roundi(float(cards.get("linia", 0.0)))), w("kat"), num(roundi(float(cards.get("kat", 0.0)))),
			w("styl"), num(roundi(float(cards.get("styl", 0.0)))), w("best"), num(best_total)]


## PR 3: the card with `text` and its buttons, [id, word key] each, the first the primary: "retry" and
## "leave" press PONÓW and WYJDŹ, any other id comes out of `card_button`.
func show_card(text: String, buttons: Array) -> void:
	_card_text.text = text
	for c in _row.get_children():
		c.queue_free()
	for i in buttons.size():
		var id := str(buttons[i][0])
		var b := _button(_row, w(str(buttons[i][1])), UiKit.Kind.PRIMARY if i == 0 else UiKit.Kind.SECONDARY)
		b.name = "Card_" + id
		b.pressed.connect(func() -> void: press_card(id))
	_card.visible = true


## A card's button by its id (the buttons, and drift_event.gd's bot on its test runs).
func press_card(id: String) -> void:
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
	if _card.visible:
		for c in _row.get_children():
			if not c.is_queued_for_deletion():
				out.append(str(c.name).trim_prefix("Card_"))
	return out


func card_text() -> String:
	return _card_text.text if _card.visible else ""


func hide_result() -> void:
	_card.visible = false


func result_up() -> bool:
	return _card.visible


func _process(dt: float) -> void:
	size = get_viewport_rect().size  # a Control under a CanvasLayer: its rect is the screen's
	_total.text = ("%s   " % stage if stage != "" else "") + ("%s %s" % [w("score"), num(total)] + ("" if best <= 0 else "   %s %s" % [w("best"), num(best)]) if scored and show_total else "")
	_clock.text = "%s %.1f" % [w("time"), clock]
	_retry_b.visible = retry_on
	var show_pile := pile > 0 and pile_at.x > -500.0 and scored  # the unscored warm-up shows no number
	_pile.visible = show_pile
	_chip.visible = show_pile and chain > 1
	_bar.visible = bar_on
	if bar_on:
		_bar.text = "%s %s  ·  %s %s" % [w("you"), num(bar_you), w("hrabia"), num(bar_him)]
		_bar.reset_size()
		# Under the bar (which sits just below the top strip): the strip's TIME has the line above.
		_bar.position = Vector2(size.x * 0.5 - _bar.size.x * 0.5, size.y * TOP_SHARE + UiKit.px(18.0, pt))
	if show_pile:
		_pile.text = num(pile)
		_pile.reset_size()
		_pile.position = pile_at - Vector2(_pile.size.x * 0.5, _pile.size.y + UiKit.px(24.0, pt))
		# PT-104 (Autopilot 14 Dec, 1266x585): a car near the screen's top put its pile over the top
		# strip (TIME, WIDOK Z GÓRY) and the final's YOU · HRABIA line; it stays under them.
		_pile.position.y = maxf(_pile.position.y, pile_floor())
		_chip.text = "×%d" % chain
		_chip.reset_size()
		_chip.position = _pile.position + Vector2(_pile.size.x + UiKit.px(6.0, pt), _pile.size.y * 0.5 - _chip.size.y * 0.5)
	if _card.visible:
		_card.reset_size()
		_card.position = (size - _card.size) * 0.5
	_flash_t -= dt
	_flash.visible = _flash_t > 0.0
	if _flash.visible:
		_flash.modulate.a = clampf(_flash_t / 0.3, 0.0, 1.0)
		_flash.reset_size()
		var fy := size.y * 0.24
		if _bar.visible:  # PR 3: under the tandem bar's numbers, not on them
			fy = maxf(fy, _bar.position.y + _bar.size.y + UiKit.px(6.0, pt))
		if _card.visible:  # over the run's card, not on it
			fy = minf(fy, _card.position.y - _flash.size.y - UiKit.px(8.0, pt))
		_flash.position = Vector2(size.x * 0.5 - _flash.size.x * 0.5, fy)
	_tip_t -= dt
	_tip.visible = _tip_t > 0.0 and not _card.visible
	if _tip.visible:
		_tip.modulate.a = clampf(_tip_t, 0.0, 1.0)
		_tip.size = Vector2(minf(size.x * 0.6, UiKit.px(520.0, pt)), 0.0)
		_tip.reset_size()
		_tip.size.x = minf(size.x * 0.6, UiKit.px(520.0, pt))
		_tip.position = Vector2(size.x * 0.5 - _tip.size.x * 0.5, size.y - _tip.size.y - UiKit.px(28.0, pt))
	_now.visible = cue_open() and car_at.x > -500.0
	if _now.visible:
		_now.add_theme_color_override("font_color", UiKit.GOLD if absf(cue_dt) <= cue_perfect else UiKit.GO)
		_now.reset_size()
		_now.position = car_at + Vector2(-_now.size.x * 0.5, _ring_r() + UiKit.px(4.0, pt))  # under the ring: the pile is over the car
	queue_redraw()


## The highest the floating score may stand: under the top strip, and under the tandem bar and its
## numbers when they are up.
func pile_floor() -> float:
	var y := _strip.position.y + _strip.size.y + UiKit.px(6.0, pt)
	if bar_on:
		y = maxf(y, _bar.position.y + _bar.size.y + UiKit.px(6.0, pt))
	return y


## For tools/check_hud.gd: the rects the floating score must keep off, and the score's own.
func layout_rects() -> Dictionary:
	var out := {}
	for c in _strip.get_children():
		if c is Control and (c as Control).visible and not (c as Control).size_flags_horizontal & Control.SIZE_EXPAND:
			out[String(c.name)] = (c as Control).get_global_rect()
	if _bar.visible:
		out["bar"] = _bar.get_global_rect()
		out["bar_line"] = Rect2(get_global_rect().position + Vector2(size.x * 0.25, size.y * TOP_SHARE), Vector2(size.x * 0.5, UiKit.px(14.0, pt)))
	return out


func pile_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for c: Control in [_pile, _chip]:
		if c.visible:
			out.append(c.get_global_rect())
	return out


## The flick window is open now.
func cue_open() -> bool:
	return cue_dt >= -cue_before and cue_dt <= cue_after


## The ring's radius: three times its size 1 s before the moment, closing to its size on it.
func _ring_r() -> float:
	var r := float(UiKit.px(46.0, pt))
	return r * (1.0 + 2.0 * clampf(-cue_dt / 1.0, 0.0, 1.0))


func _draw_cue() -> void:
	if cue_dt == INF or cue_dt < -1.0 or cue_dt > cue_after or car_at.x < -500.0:
		return
	var r := float(UiKit.px(46.0, pt))
	var w_ := float(UiKit.px(3.0, pt))
	# The target: the ring's size at the moment.
	draw_arc(car_at, r, 0.0, TAU, 40, Color(UiKit.INK, 0.35), w_)
	var open := cue_open()
	var col: Color = UiKit.GOLD if absf(cue_dt) <= cue_perfect else (UiKit.GO if open else Color(UiKit.INK, 0.7))
	draw_arc(car_at, _ring_r(), 0.0, TAU, 48, col, w_ * (2.5 if open else 1.2))


## PR 3, change 8c: the live bar just below the top strip (its numbers under it), your side gold from the left, Hrabia's red from
## the right, each its share of the two totals so far (half and half before anyone scores).
func _draw_bar() -> void:
	if not bar_on:
		return
	var wide := minf(size.x * 0.5, float(UiKit.px(420.0, pt)))
	var h := float(UiKit.px(10.0, pt))
	var r := Rect2(Vector2(size.x * 0.5 - wide * 0.5, size.y * TOP_SHARE + UiKit.px(4.0, pt)), Vector2(wide, h))
	var all := float(bar_you + bar_him)
	var share := 0.5 if all <= 0.0 else float(bar_you) / all
	draw_rect(r.grow(float(UiKit.px(2.0, pt))), UiKit.GLASS)
	draw_rect(Rect2(r.position, Vector2(wide * share, h)), UiKit.GOLD)
	draw_rect(Rect2(r.position + Vector2(wide * share, 0.0), Vector2(wide * (1.0 - share), h)), UiKit.ALERT)
	draw_line(Vector2(r.position.x + wide * 0.5, r.position.y - h * 0.4), Vector2(r.position.x + wide * 0.5, r.end.y + h * 0.4), UiKit.INK, float(UiKit.px(2.0, pt)))


## Change 4's 2D copy of the wedge, only in WIDOK Z GÓRY: a 120° arc at the bottom centre, the green
## band 25-50°, the bright rim 45-55°, red past 65°, the needle on the slip.
func _draw() -> void:
	_draw_cue()
	_draw_bar()
	if not arc_on or arc_side == 0:
		return
	var r := float(UiKit.px(70.0, pt))
	var c := Vector2(size.x * 0.5, size.y - UiKit.px(18.0, pt))
	var wid := float(UiKit.px(9.0, pt))
	# 0° points up; the bend's side is to the right of the dial for a right bend.
	var to_rad := func(deg: float) -> float: return -PI * 0.5 + deg_to_rad(deg) * -float(arc_side)
	draw_arc(c, r, to_rad.call(-20.0), to_rad.call(85.0), 32, UiKit.GLASS, wid * 1.8)
	draw_arc(c, r, to_rad.call(25.0), to_rad.call(50.0), 12, UiKit.GO, wid)
	draw_arc(c, r + wid * 0.5, to_rad.call(45.0), to_rad.call(55.0), 6, UiKit.GOLD, wid * 0.6)
	draw_arc(c, r, to_rad.call(65.0), to_rad.call(80.0), 8, UiKit.ALERT, wid)
	var a: float = to_rad.call(clampf(arc_beta * float(arc_side), -20.0, 85.0))
	draw_line(c, c + Vector2(cos(a), sin(a)) * (r + wid), UiKit.INK, float(UiKit.px(3.0, pt)))
