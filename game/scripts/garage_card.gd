extends Control
## The garage loop (2026-10-31): the paint card at Warsztat u Mirka (garage.gd). The game pauses
## under it (main.gd, like the settings card), so it runs with PROCESS_MODE_ALWAYS. In the HUD's
## card recipe (hud.gd `_panel_box`, `_chip`, the type scale): the title and the wallet, Mirek's
## line, the paints as swatches in two rows of five (each 44 pt or more: the colour, its Polish
## name, the price or "masz" / "na aucie"), then the action for the swatch picked (buy, switch,
## or why not) and WYJAZD · Drive off. Polish over English throughout. Built at the first open.
## G1 (F 2026-11-23, docs/design/garage-and-cars.md 0b, the night-garage look): the card is the
## right-hand panel of the car screen; the left is the car itself on a turntable in a night box
## (car_stage.gd), wearing the paint or the car picked. The head shows the car's class (ladder.gd
## car_class: a neon letter, "C → B" when the item picked would lift it) and four stat bars
## (top speed, pull, grip, nitro: now in white, what a buy adds in cyan).
## G13: two tabs in the header, LAKIER (the paints) and CZĘŚCI I AUTA (the Ołdi TT, the nitro, tyres
## and engine: upgrades.gd, six cells in two columns), with a stat card (top speed, pull, grip now
## -> after buying the item picked) in place of the paints; the same action button buys it.
## F 2026-11-24: MOJE AUTO (mode "mine", from the full map) is the player's own garage: only what is
## owned shows (the cars bought and the paints owned, `mine_shows`), and nothing is sold there; the
## parts, the nitro and the cars not yet bought are at Mirek's on Emilii Plater.
## F 2026-11-24 ("redo the workshop's interface by our design system, stylish, everything reads
## well and it is clear what to press"): four tabs, AUTA (the cars), TUNING (engine, tyres, nitro),
## LAKIER (the paints) and STYL (the GT wing and the underglow: upgrades.gd LOOKS), the chosen tab
## SELECTED; every item a kit tile (RAISED, the one picked SELECTED, the one on the car a green
## edge) with its short name whole, the part's level as pips and its state (the price, MASZ, NA
## AUCIE) on its own line; Mirek's line in a box with the brand's pink rail; the action the card's
## one gold PRIMARY while it can be pressed (a plain grey one when it can't: on the car, short of
## money), WYJAZD a SECONDARY. MOJE AUTO shows AUTA, LAKIER and STYL (what you own).

const Lang := preload("res://scripts/lang.gd")
const UiKit := preload("res://scripts/ui_kit.gd")  # the one look (docs/design/ui-kit.md)

signal closed

const Gamepad := preload("res://scripts/gamepad.gd")  # the gamepad follow-ups
const CarStage := preload("res://scripts/car_stage.gd")  # G1: the car in the night box
const Ladder := preload("res://scripts/ladder.gd")  # R1: the car's class
const Upgrades := preload("res://scripts/upgrades.gd")  # the shop's rows and rules

## G1: the panel's share of the safe area's width, its least and most width (pt), and the gap to the stage.
const SWATCH_G1_H := 48.0
const PANEL_SHARE := 0.48  # screens v3 (mock 9): a 400 pt ticket on the big phone
const PANEL_MIN := 330.0 + 2.0 * UiKit.GAP
const PANEL_MAX := 470.0
const STAGE_GAP := 10.0
## G1: the class letters' colours (D .. S) on the badge.
const CLASS_COLOURS := [UiKit.SUB, UiKit.GO, UiKit.NEON_CYAN, UiKit.NEON_PINK, UiKit.GOLD]
const GAP := UiKit.GAP
## The tab that is a screen of its own (garage_roof.gd): the roof loads under the big car, no panel.
const RoofScreen := preload("res://scripts/garage_roof.gd")
const ROOF := "roof"
## Screens v3: the ticket's sides.
const PAD := 16.0
## The tabs: id, words [pl, en], the shop ids on it (the paints on "paint"), tiles across.
const TABS := [
	{"id": "cars", "words": ["AUTA", "CARS"], "across": 5, "tile_h": 50.0},
	{"id": "tune", "words": ["TUNING", "TUNING"], "across": 3, "tile_h": 50.0},
	{"id": "paint", "words": ["LAKIER", "PAINT"], "across": 5},
	{"id": "style", "words": ["STYL", "STYLE"], "across": 4, "tile_h": 50.0},
]
## A tile's height (pt) and the pips of a part's level.
const TILE_H := 58.0
## The saving pin's size on a tile (pt).
const PIN := 16.0
const PIN_OUT := 6.0
const PIP_ON := "●"
const PIP_OFF := "○"
## Swatches per row (loop 3h slice 2: ten paints in two rows of five).
const COLUMNS := 5

## garage.gd (the rules, the paints, Mirek's lines).
var garage: Node
## Pixels per point and the safe area (hud.gd's).
var pt := 1.0
var safe := Rect2()
## The swatch picked (a paint id).
var picked := ""
## The tab shown (TABS id) and the shop item picked on the other tabs (upgrades.gd id).
var tab := "paint"
var picked_item := "hatch"
## The roof load just taken off: still picked, but not tried on again, so the car on the stage is bare.
var _bared := ""

var _built := false
## G1: the car in the night box, the class badge and the stat bars; the panel's inner width (pt).
var stage: SubViewportContainer
var _badge: Label
var _bars: Control
var _inner := 520.0
## Screens v3: a paint tile's height (pt): the mock's 62 where the safe area is tall, less on short phones.
var _swatch_h := SWATCH_G1_H
## The dim over the HUD and the city behind the card (drawn by this Control, `_draw`).
const DIM := UiKit.SCRIM
var _card: PanelContainer
## The roof screen, built at its first open.
var _roof: RoofScreen
var _title: Label
var _title_en: Label
## Screens v3: the car's name under the kicker, and the back key.
var _car_name: Label
var _back: Button
var _money: Label
var _line: Label
var _line_en: Label
var _grid: GridContainer
var _swatches := {}
var _items := {}
## Each tab's button and its page (the grid of its tiles), by TABS id.
var _tab_buttons := {}
var _pages := {}
var _action: Button
var _leave: Button
## True while the action can be pressed (it is then the gold PRIMARY).
var _action_live := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false


func _hud() -> CanvasLayer:
	return garage.hud


func _build() -> void:
	_built = true
	var hud := _hud()
	var vw := (safe.size.x if safe.has_area() else get_viewport_rect().size.x) / pt
	_inner = clampf(vw * PANEL_SHARE, PANEL_MIN, PANEL_MAX) - 2.0 * PAD
	stage = CarStage.new()
	stage.name = "stage"
	add_child(stage)
	_card = PanelContainer.new()
	_card.name = "card"
	# Screens v3 (mock 9): the panel is one v3 ticket, the full safe height on the right.
	var pad := StyleBoxEmpty.new()
	pad.content_margin_left = PAD * pt
	pad.content_margin_right = PAD * pt
	pad.content_margin_top = UiKit.GAP * pt
	pad.content_margin_bottom = 12.0 * pt
	_card.add_theme_stylebox_override("panel", pad)
	_card.draw.connect(func() -> void: UiKit.draw_ticket_v3(_card, _card.size, pt, true))
	_card.custom_minimum_size.x = (_inner + 2.0 * PAD) * pt
	add_child(_card)
	# ‹ at the safe area's top left: back to the street (as WYJAZD).
	_back = UiKit.icon_button("back", pt)
	_back.name = "back"
	_back.pressed.connect(func() -> void: closed.emit())
	add_child(_back)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", ceili(GAP * pt))
	_card.add_child(col)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", roundi(10.0 * pt))
	col.add_child(head)
	var names := VBoxContainer.new()
	names.add_theme_constant_override("separation", 0)
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(names)
	_title = hud._label(UiKit.T_FINE, UiKit.GOLD)  # the kicker: the place and the class, gold capitals
	_title.add_theme_font_override("font", UiKit.caps_font(700, 1.3, pt))
	_title.uppercase = true
	_title.text = Lang.pick(str(garage.NAME[0]), str(garage.NAME[1]))
	names.add_child(_title)
	_car_name = hud._label(20.0, UiKit.INK)
	_car_name.name = "car_name"
	_car_name.add_theme_font_override("font", UiKit.font_for(700))
	UiKit.shrinks(_car_name, UiKit.T_BODY, pt)
	names.add_child(_car_name)
	_title_en = hud._label(UiKit.T_FINE, hud.SUB)
	_title_en.text = garage.STREET
	names.add_child(_title_en)
	_title_en.visible = false  # G1: the stage's back wall says where; the panel keeps its height
	_badge = hud._label(hud.T_TITLE, CLASS_COLOURS[0])
	_badge.name = "class"
	_badge.visible = false  # screens v3: the class is in the kicker (`_refresh_look`)
	head.add_child(_badge)
	var money := purse()
	_money = money[1]
	head.add_child(money[0])
	_bars = StatBars.new()
	_bars.name = "bars"
	_bars.pt = pt
	_bars.names = [garage.line("bar_top"), garage.line("bar_pull"), garage.line("bar_grip"), garage.line("bar_nitro")]
	_bars.custom_minimum_size = Vector2(_inner, StatBars.ROW * 2.0) * pt
	col.add_child(_bars)
	_bars.build()
	# The tabs: kit buttons, the one shown SELECTED.
	# Screens v3: the tabs in a pill, the one shown gold (UiKit.pill).
	var tab_pill := UiKit.pill_bar(pt)
	tab_pill.name = "tabs"
	col.add_child(tab_pill)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 0)
	tab_pill.add_child(tabs)
	for t: Dictionary in TABS:
		var id := str(t["id"])
		var b := UiKit.pill_button(Lang.pick(str(t["words"][0]), str(t["words"][1])), pt, UiKit.T_SUB, 1.2, 8.0)
		b.name = "tab_" + id
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void: show_tab(id))
		tabs.add_child(b)
		_tab_buttons[id] = b
	# Mirek's line: a raised box with the brand's pink rail on its left.
	# Screens v3: Mirek's line is plain words under the tiles, in the room above the buttons.
	var say := PanelContainer.new()
	say.name = "mirek"
	say.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	col.add_child(say)
	var width := _inner
	var say_col := VBoxContainer.new()
	say_col.add_theme_constant_override("separation", 0)
	say.add_child(say_col)
	_line = hud._label(hud.T_SUB, UiKit.SUB)
	hud._wrap(_line, width - 16.0)
	_line.max_lines_visible = 2  # the panel is narrow; Mirek keeps it to two lines
	_line.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	say_col.add_child(_line)
	_line_en = hud._label(UiKit.T_FINE, hud.SUB)
	hud._wrap(_line_en, width - 16.0)
	say_col.add_child(_line_en)
	# The pages: one grid of tiles a tab.
	for t: Dictionary in TABS:
		var g := GridContainer.new()
		g.name = "page_" + str(t["id"])
		g.columns = int(t["across"])
		g.add_theme_constant_override("h_separation", ceili(GAP * pt))
		g.add_theme_constant_override("v_separation", ceili(GAP * pt))
		col.add_child(g)
		_pages[str(t["id"])] = g
	_grid = _pages["paint"]
	var tall := (safe.size.y if safe.has_area() else get_viewport_rect().size.y) / pt
	_swatch_h = clampf((tall - 300.0) * 0.5, UiKit.TOUCH, 62.0)
	if tall < 400.0:
		_line.max_lines_visible = 1  # a short phone: Mirek says one line, the card stays in the safe area
	for p: Dictionary in garage.PAINTS:
		_swatches[str(p["id"])] = _swatch(p)
	for id: String in Upgrades.ORDER:
		_items[id] = _item(id, width)
	var room := Control.new()  # the room between the tiles and the buttons (Mirek's line in it)
	room.size_flags_vertical = Control.SIZE_EXPAND_FILL
	room.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(room)
	col.move_child(say, -1)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", roundi(8.0 * pt))
	col.add_child(row)
	_action = hud._chip(row, "", "")
	_action.name = "action"
	_action.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_action.pressed.connect(_on_action)
	_leave = hud._chip(row, "WYJAZD ›", "Drive off ›")
	_leave.name = "leave"
	_leave.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_leave.pressed.connect(func() -> void: closed.emit())
	# Mock 9: WYJAZD is the gold one; the action (KUP · 60 ZŁ) a dark button beside it.
	chip_kind(_leave, UiKit.Kind.PRIMARY)
	for b: Button in [_action, _leave]:
		for l in b.get_child(0).get_children():
			(l as Label).add_theme_font_override("font", UiKit.caps_font(700, 1.2, pt))
		fit_button(b)


## The money: a coin and the sum in a raised pill (mock 9), as [pill, its label].
func purse() -> Array:
	var pill := PanelContainer.new()
	pill.name = "purse"
	var pb := UiKit.box(UiKit.RAISED, UiKit.EDGE_STRONG, pt, 20.0, 1.0, 0.0)
	pb.content_margin_left = 12.0 * pt
	pb.content_margin_right = 14.0 * pt
	pb.content_margin_top = 6.0 * pt
	pb.content_margin_bottom = 6.0 * pt
	pill.add_theme_stylebox_override("panel", pb)
	pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var purse_row := HBoxContainer.new()
	purse_row.add_theme_constant_override("separation", roundi(8.0 * pt))
	pill.add_child(purse_row)
	var coin := Control.new()
	coin.custom_minimum_size = Vector2.ONE * 14.0 * pt
	coin.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	coin.draw.connect(func() -> void: coin.draw_circle(coin.size * 0.5, coin.size.x * 0.5, UiKit.GOLD))
	purse_row.add_child(coin)
	var sum: Label = _hud()._label(15.0, UiKit.INK)
	sum.add_theme_font_override("font", UiKit.font_for(600))
	sum.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	purse_row.add_child(sum)
	return [pill, sum]


## Mock 9's two halves: a button is at least its spaced capitals wide (hud._set_chip measures the
## plain font) and the kit's 48 pt tall; a long action takes room from WYJAZD.
func fit_button(b: Button) -> void:
	var w := 0.0
	for l in b.get_child(0).get_children():
		var lb := l as Label
		if lb.visible and lb.text != "":
			var fs := lb.get_theme_font_size("font_size")
			w = maxf(w, lb.get_theme_font("font").get_string_size(lb.text.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
	b.custom_minimum_size = Vector2(w + 28.0 * pt, UiKit.BUTTON_H * pt)


## A tile's look: picked (SELECTED), on the car (a green edge), or plain (RAISED). The focus box is
## left alone (the gamepad's ring).
func _tile_style(b: Button, chosen: bool, _worn: bool) -> void:
	var boxes := UiKit.button_boxes(UiKit.Kind.SELECTED if chosen else UiKit.Kind.SECONDARY, pt, UiKit.R_CARD)
	if chosen:
		for st in ["normal", "hover", "pressed", "hover_pressed"]:
			var cb := (boxes[st] as StyleBoxFlat).duplicate() as StyleBoxFlat
			cb.set_border_width_all(UiKit.px(2.0, pt))
			boxes[st] = cb
	for st in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		b.add_theme_stylebox_override(st, boxes[st])


## A two-line chip (hud.gd `_chip`) dressed as a kit button of `kind`: its boxes and its words' colour.
func chip_kind(b: Button, kind: int) -> void:
	var boxes := UiKit.button_boxes(kind, pt)
	for st in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		b.add_theme_stylebox_override(st, boxes[st])
	var ink := UiKit.button_ink(kind)
	for l in b.get_child(0).get_children():
		(l as Label).add_theme_color_override("font_color", ink)
		(l as Label).add_theme_constant_override("outline_size", 0)


## PT-90 (Autopilot 14 Dec): a tile's words fit it whole on every phone, never under the kit's
## 11 pt. A short tile (a 390 pt phone: 44 pt) keeps a thin colour bar and one line under the name.
## A tile too narrow for its name at 11 pt (six across, a 667 pt phone, large text) shows its colour
## alone, taller, and the line under it; the paint worn says ✓, a lock its count.
func _fit_tile(b: Button, locked: bool) -> void:
	var short := _swatch_h < 56.0
	var room := b.custom_minimum_size.x - 14.0 * pt
	var name_l := b.find_child("name", true, false) as Label
	var price := b.find_child("price", true, false) as Label
	var box := b.get_child(0) as Control
	box.offset_top = (4.0 if short else 6.0) * pt
	box.offset_bottom = -(2.0 if short else 4.0) * pt
	var fs := name_l.get_theme_font_size("font_size")
	# One rule for the whole grid: names on every tile or on none (the widest name decides).
	var narrow := false
	for other: Button in _swatches.values():
		var ol := other.find_child("name", true, false) as Label
		if ol.get_theme_font("font").get_string_size(ol.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > room:
			narrow = true
			break
	name_l.visible = not narrow
	var chip := b.find_child("chip", true, false) as Control
	chip.custom_minimum_size.y = (16.0 if narrow else (4.0 if short else 10.0)) * pt
	var pf := price.get_theme_font("font")
	var pfs := price.get_theme_font_size("font_size")
	var w := func(t: String) -> float: return pf.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, pfs).x
	var lines := 1 if short else 2
	if locked:
		var words := price.text.trim_prefix("\u2003")
		var count := words.get_slice(" ", 0)
		var rest := words.substr(count.length()).strip_edges()
		# One line: the padlock and the count; two: its words under it, if they fit the tile.
		if lines == 1 or w.call(rest) > room or 11.0 * pt + w.call(count) > room:
			price.text = "\u2003" + count
	elif w.call(price.text) > room or (lines == 1 and price.autowrap_mode != TextServer.AUTOWRAP_OFF and w.call(price.text) > room):
		price.text = "✓" if price.uppercase else price.text  # the paint worn, on a tile too narrow for NA AUCIE
	if price.uppercase and w.call(price.text.to_upper()) > room:
		price.text = "✓"
	price.max_lines_visible = lines
	# One whole line at least: the font's real line height (a clipped label shows no line at all
	# when its box is a pixel shorter than the line, PT-89 at 1266x585).
	price.custom_minimum_size.y = ceilf(pf.get_height(pfs))


## What a locked paint still needs: "5 sekretów" before the first one, "2/5 sekretów" after.
static func _need(have: int, need: int, what: String) -> String:
	return ("%d %s" % [need, what]) if have <= 0 else ("%d/%d %s" % [have, need, what])


## GridContainer places children at whole pixels. Round down before the next cell starts.
func _tile_width(width: float, columns: int) -> float:
	var room := width * pt - ceili(GAP * pt) * (columns - 1)
	return maxf(ceili(UiKit.TOUCH * pt), floorf(room / columns))


## One paint's tile: its colour (with the stripe), the name, the price or the state.
func _swatch(p: Dictionary) -> Button:
	var hud := _hud()
	var b := Button.new()
	b.name = "paint_%s" % p["id"]
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(_tile_width(_inner, COLUMNS), ceili(_swatch_h * pt))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	# Screens v3 (mock 9): a rounded colour bar on top, the paint's first word and its price under
	# it, both left.
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 7.0 * pt
	box.offset_right = -7.0 * pt
	box.offset_top = 6.0 * pt
	box.offset_bottom = -4.0 * pt
	box.add_theme_constant_override("separation", roundi(1.0 * pt))
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(box)
	var chip := Control.new()
	chip.name = "chip"
	chip.custom_minimum_size = Vector2(0.0, 10.0 * pt)
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var paint: Color = p["paint"]
	chip.draw.connect(func() -> void:
		# A dark paint (Czarny) gets a faint rim, or its bar vanishes into the dark tile.
		var dark := paint.get_luminance() < 0.12
		var sb := UiKit.box(paint, UiKit.FAINT if dark else paint, pt, 5.0, 1.0 if dark else 0.0, 0.0)
		chip.draw_style_box(sb, Rect2(Vector2.ZERO, chip.size)))
	box.add_child(chip)
	var name_l: Label = hud._label(UiKit.T_FINE, hud.INK)
	name_l.name = "name"
	name_l.text = paint_word(p)
	name_l.add_theme_font_override("font", UiKit.font_for(600))
	name_l.clip_text = true
	name_l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	box.add_child(name_l)
	# The price, or a drawn padlock and what opens the paint (mock 9: "🔒 5 sekretów"): the lock
	# sits on the first line's start, a wide space keeps its room, the second line runs under it.
	var price: Label = hud._label(UiKit.T_FINE, UiKit.FAINT)
	price.name = "price"
	price.add_theme_font_override("font", UiKit.font_for(600))
	price.custom_minimum_size = Vector2(1.0, UiKit.T_FINE * 1.25) * pt
	price.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	price.max_lines_visible = 2
	price.clip_text = true  # the tile's rest holds two lines; a short phone's tile one
	price.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(price)
	var lock := Control.new()
	lock.name = "lock"
	lock.position = Vector2(0.0, 1.5) * pt
	lock.size = Vector2(8.0, 11.0) * pt
	lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lock.draw.connect(func() -> void:
		var u := pt
		lock.draw_arc(Vector2(4.0, 4.6) * u, 2.4 * u, PI, TAU, 10, UiKit.GOLD, 1.4 * u, true)
		lock.draw_rect(Rect2(Vector2(0.8, 4.6) * u, Vector2(6.4, 5.4) * u), UiKit.GOLD))
	price.add_child(lock)
	b.pressed.connect(func() -> void: pick(str(p["id"])))
	_grid.add_child(b)
	return b


func _build_roof() -> void:
	_roof = RoofScreen.new()
	_roof.card = self
	_roof.garage = garage
	_roof.pt = pt
	add_child(_roof)
	move_child(_back, -1)
	_roof.build()
	move_child(_roof.shutter(), -1)
	_roof.leave.connect(func() -> void: closed.emit())
	_roof.picked.connect(func(id: String) -> void:
		_roof.item = id
		_roof.say(id)
		_refresh())
	_roof.shop.connect(func() -> void: show_tab("cars"))


func refresh() -> void:
	_refresh()


func back_button() -> Button:
	return _back


## The TABS id that holds shop item `id`.
static func tab_of(id: String) -> String:
	for t: String in ["cars", "tune", "style"]:
		if id in (Upgrades.TABS[t] as Array):
			return t
	return "paint"


## One shop tile (a car, the nitro, a part or a look): its short name whole, the part's level as
## pips, its state or price.
func _item(id: String, width: float) -> Button:
	var hud := _hud()
	var t := tab_of(id)
	var across := 2
	var tile_h := TILE_H
	for td: Dictionary in TABS:
		if str(td["id"]) == t:
			across = int(td["across"])
			# AUTA holds seven cars in two rows of four (C1a), a little lower than one row of two.
			tile_h = float(td.get("tile_h", TILE_H))
	var b := Button.new()
	b.name = "item_%s" % id
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(_tile_width(width, across), ceili(tile_h * pt))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", roundi(1.0 * pt))
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(box)
	var name_l: Label = hud._label(hud.T_SUB, hud.INK)
	name_l.name = "name"
	name_l.text = short_name(id)
	name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(name_l)
	var pips: Label = hud._label(UiKit.T_FINE, UiKit.NEON_CYAN)
	pips.name = "pips"
	pips.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pips.visible = Upgrades.kind(id) == "part"
	# The level and the price share a line: three lines touch the edge of TUNING's low tile.
	var under := HBoxContainer.new()
	under.alignment = BoxContainer.ALIGNMENT_CENTER
	under.add_theme_constant_override("separation", roundi(6.0 * pt))
	under.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(under)
	under.add_child(pips)
	var state: Label = hud._label(UiKit.T_FINE, hud.SUB)
	state.name = "price"
	state.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	under.add_child(state)
	b.pressed.connect(func() -> void: pick_item(id))
	(_pages[t] as GridContainer).add_child(b)
	return b


## A tile's name in the game's language: the short one when the row has it (upgrades.gd "short").
static func short_name(id: String) -> String:
	var row: Dictionary = Upgrades.find(id)
	var n: Array = row.get("short", row["name"])
	return Lang.pick(str(n[0]), str(n[1]))


## A paint's name on its tile: the first word.
static func paint_word(p: Dictionary) -> String:
	return Lang.pick(str(p["name"][0]), str(p["name"][1])).get_slice(" ", 0)


## The pin on the tile of the thing saved for (garage.gd `goal`), over its top right corner: it hangs into
## the gap between the tiles, off the name.
func _pin_tile(b: Button, on: bool) -> void:
	var pin := b.get_node_or_null("pin") as Control
	if pin == null:
		if not on:
			return
		pin = Control.new()
		pin.name = "pin"
		pin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pin.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		pin.offset_left = (PIN_OUT - PIN) * pt
		pin.offset_right = PIN_OUT * pt
		pin.offset_top = -PIN_OUT * pt
		pin.offset_bottom = (PIN - PIN_OUT) * pt
		pin.draw.connect(func() -> void:
			pin.draw_circle(pin.size * 0.5, pin.size.x * 0.5, UiKit.GOLD, true, -1.0, true)
			var art := pin.size * 0.7
			pin.draw_texture_rect(UiKit.mark("pin", ceili(art.x)), Rect2((pin.size - art) * 0.5, art), false, UiKit.ON_GOLD))
		b.add_child(pin)
	pin.visible = on


## The action for a thing `miss` zł short: pin it as the goal, or take its pin off. What is missing is the
## chip's second line: on one line a dear car's button pushed the panel wider on a small phone.
func _set_save_action(id: String, miss: int) -> void:
	var l: Array = garage.line("save_off" if garage.goal() == id else "save_on")
	_set_action(str(l[0]), str(l[1]), true)
	var short: Array = garage.line("save_short")
	var low := _action.get_child(0).get_child(1) as Label
	low.text = Lang.pick(str(short[0]).replace("{zl}", garage.wallet.money(miss)), str(short[1]).replace("{zl}", _money_en(miss)))
	low.visible = true
	fit_button(_action)


## The action pressed on a thing short of money: the pin goes on or comes off, and Mirek says so.
func _on_save(id: String) -> void:
	match garage.save_for(id):
		"on":
			_say("save")
		"off":
			_say("unsave")
	_refresh()


## The tab shown (a TABS id; the old "parts" is TUNING, or AUTA in MOJE AUTO).
func show_tab(t: String) -> void:
	if t == ROOF:
		tab = ROOF
		if _roof == null:
			_build_roof()
		_roof.open()
		_refresh()
		return
	if t == "parts":
		t = "cars" if garage.mode == "mine" else "tune"
	if not _pages.has(t):
		t = "paint"
	if garage.mode == "mine" and t == "tune":
		t = "cars"
	tab = t
	_bared = ""
	if t != "paint" and tab_of(picked_item) != t:
		picked_item = _first_on(t)
	if t == "style" and picked_item == Upgrades.BOAR:
		_say(Upgrades.BOAR)
	else:
		_say({"paint": "hello", "cars": "cars", "tune": "parts", "style": "style"}[t] if garage.mode != "mine" else "mine")
	_refresh()


## The first tile shown on tab `t` (the car on the road on AUTA).
func _first_on(t: String) -> String:
	if t == "cars":
		return str(garage.shop_state()["car"])
	for id: String in (Upgrades.TABS[t] as Array):
		if garage.mode != "mine" or mine_shows(Upgrades.kind(id), garage.item_rule_now(id)):
			return id
	return (Upgrades.TABS[t] as Array)[0]


## A shop tile tapped: its tab shows, it is picked, and Mirek says what it is (its blurb) or why not.
func pick_item(id: String) -> void:
	picked_item = id
	_bared = ""
	tab = tab_of(id)
	if stage != null:
		stage.focus("engine" if id == "engine" else ("tyres" if id == "tyres" else ("nitro" if id == "nitro" else "")))
	if Upgrades.kind(id) in ["look", "gear", "roof", "dashboard"]:
		_say(id)
	elif garage.item_rule_now(id) == "locked":
		_say(id + "_locked")
	else:
		var row: Dictionary = Upgrades.find(id)
		_line.text = Lang.pick(str((row["blurb"] as Array)[0]), str((row["blurb"] as Array)[1]))
	_refresh()


## Opens on `start_tab` ("paint", "parts" or a TABS id), on the paint the car wears, with Mirek's hello.
func open(start_tab := "paint", mode := "garage") -> void:
	if not _built:
		_build()
	stage.set_mode(mode)
	(_tab_buttons["tune"] as Button).visible = mode != "mine"
	_title.text = Lang.pick("MOJE AUTO", "MY CAR") if mode == "mine" else Lang.pick(str(garage.NAME[0]), str(garage.NAME[1])).to_upper()
	picked = garage.current()
	if mode == "mine" and not mine_shows(Upgrades.kind(picked_item), garage.item_rule_now(picked_item)):
		picked_item = str(garage.shop_state()["car"])
	show_tab(start_tab)
	visible = true
	_place.call_deferred()
	_place()
	if Gamepad.in_use():
		# The gamepad follow-ups: the tiles, tabs and chips take focus, on the paint worn.
		Gamepad.focus_all(_card if tab != ROOF else _roof, pt)
		if tab == ROOF:
			_roof.action_button().grab_focus()
		elif tab == "paint":
			(_swatches.get(picked, _leave) as Button).grab_focus()
		else:
			_leave.grab_focus()
	else:
		Gamepad.focus_none(_card)


func close() -> void:
	Gamepad.drop_focus(self)
	visible = false
	if stage != null:
		stage.visible = false


func is_open() -> bool:
	return visible


## A swatch tapped: LAKIER shows, it is picked; a paint you can't have yet gets Mirek's reason.
func pick(id: String) -> void:
	picked = id
	tab = "paint"
	match garage.rule_now(id):
		"short":
			_say("short")
		"locked":
			_say("locked")
	_refresh()


## The action button: buy or switch to the paint or the item picked.
func _on_action() -> void:
	var id := picked if tab == "paint" else picked_item
	if garage.any_rule_now(id) == "short":
		_on_save(id)
		return
	if tab != "paint":
		var r: String = garage.choose_item(picked_item)
		if r in ["gift", "failed"]:
			_say(picked_item + "_buy" if r == "gift" else "not_saved")
		elif picked_item == Upgrades.BOAR:
			_bared = picked_item if r == "worn" else ""
			_say("boar_off" if r == "worn" else "boar_on")
		elif r == "buy":
			var maxed: bool = Upgrades.kind(picked_item) == "part" \
					and Upgrades.level(garage.wallet.tune, picked_item) >= Upgrades.MAX_LEVEL
			if Upgrades.kind(picked_item) in ["look", "gear", "roof"]:
				_say(picked_item + "_buy")
			else:
				_say(picked_item if picked_item == "nitro" or Upgrades.kind(picked_item) == "car" else ("max" if maxed else "part"))
		elif r == "worn":
			_bared = picked_item
			_say("bare")
		elif r == "switch":
			_bared = ""
			_say(picked_item + "_buy" if Upgrades.kind(picked_item) == "roof" else "switch")
		_refresh()
		return
	var first: bool = not garage.wallet.paints.has(picked)
	var r: String = garage.choose(picked)
	if r == "buy":
		_say(picked if picked in ["black", "green"] else "buy")
	elif r == "switch":
		# The gold paint, opened by the eggs, the first time: its own line.
		_say("gold" if picked == "gold" and first else "switch")
	_refresh()


func _say(tag: String) -> void:
	var l: Array = garage.line(tag)
	if str(l[0]) == "" and tag in ["black", "green"]:
		l = garage.line("buy")
	_line.text = Lang.pick(str(l[0]), str(l[1]))
	_line_en.text = ""
	_line_en.visible = false


## The action's words and whether it can be pressed: live, it is the card's gold PRIMARY; not, a
## grey SECONDARY (the words still say why).
func _set_action(pl: String, en: String, live: bool) -> void:
	_hud()._set_chip(_action, pl, en)
	_action.disabled = not live
	_action_live = live
	chip_kind(_action, UiKit.Kind.SECONDARY)  # screens v3 (mock 9): WYJAZD is the gold one
	_action.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fit_button(_action)
	(_action.get_parent() as Container).queue_sort()  # the row lays the new width out at once


## PT-91: the wallet moved while the card is open (a reward paid on `garage.opened`): redraw the
## money and what it can buy, so the header never shows the wallet from before the payment.
func wallet_changed(_zl: int, _respect: int, _gained: int) -> void:
	if visible and _built:
		_refresh()


func _refresh() -> void:
	var w: Node = garage.wallet
	_money.text = w.money(int(w.zl)) if w != null else ""
	for id: String in _pages:
		(_pages[id] as Control).visible = id == tab
	_card.visible = tab != ROOF
	if _roof != null:
		_roof.visible = tab == ROOF
	if tab == ROOF:
		_roof.refresh()
		_refresh_look()
		_place()
		return
	for id: String in _tab_buttons:
		var tb: Button = _tab_buttons[id]
		tb.set_pressed_no_signal(id == tab)
		UiKit.pill_ink(tb)
	_refresh_look()
	if tab != "paint":
		_refresh_parts()
		_place()
		return
	var cur: String = garage.current()
	var goal: String = garage.goal()
	# PR 3 of the drift quest: a prize paint (garage.gd "prize") shows only once won, and the rows
	# stay two (six across with it) so the card keeps inside the safe area (check_hud).
	var shown := 0
	for id: String in _swatches:
		shown += 1 if _swatch_shows(id, garage.rule_now(id)) else 0
	var across := mini(maxi(COLUMNS, ceili(shown / 2.0)), floori((_inner + GAP) / (UiKit.TOUCH + GAP)))
	_grid.columns = across
	for id: String in _swatches:
		(_swatches[id] as Button).custom_minimum_size.x = _tile_width(_inner, across)
	for id: String in _swatches:
		var b: Button = _swatches[id]
		var r: String = garage.rule_now(id)
		var p: Dictionary = garage.find(id)
		var price := b.find_child("price", true, false) as Label
		var ink: Color = UiKit.SUB
		match r:
			"on":
				price.text = Lang.pick("na aucie", "on the car")
				ink = UiKit.GOLD  # screens v3: the paint on the car says so in gold capitals
			"switch":
				price.text = Lang.pick("masz", "yours") if not (p.has("eggs") or p.has("syrenki")) or w.paints.has(id) else Lang.pick("gratis", "free")
				ink = UiKit.GO
			"locked":
				if p.has("prize"):
					price.text = Lang.pick("nagroda", "a prize")
				elif p.has("syrenki"):
					price.text = "\u2003" + _need(garage.syrenki_now(), int(p["syrenki"]), Lang.pick("syrenek", "mermaids"))
				else:
					price.text = "\u2003" + _need(garage.eggs_now(), int(p["eggs"]), Lang.pick("sekretów", "secrets"))
				ink = UiKit.FAINT
			"short":
				price.text = w.money(int(p["price"]))
				ink = UiKit.FAINT
			_:
				price.text = w.money(int(p["price"]))
		price.add_theme_color_override("font_color", ink)
		price.uppercase = r == "on"
		# Mock 9: a locked paint shows the padlock in place of its colour bar.
		(b.find_child("lock", true, false) as Control).visible = r == "locked"
		(b.find_child("chip", true, false) as Control).visible = r != "locked"
		_fit_tile(b, r == "locked")
		b.modulate.a = 0.6 if r == "locked" else 1.0
		b.visible = _swatch_shows(id, r)
		_tile_style(b, id == picked, id == cur)
		_pin_tile(b, id == goal)
	var p2: Dictionary = garage.find(picked)
	var name_pl := str(p2["name"][0]) if not p2.is_empty() else ""
	var name_en := str(p2["name"][1]) if not p2.is_empty() else ""
	match garage.rule_now(picked):
		"on":
			_set_action("NA AUCIE", "On the car", false)
		"switch":
			_set_action("LAKIERUJ", "Paint it", true)
		"buy":
			_set_action("KUP · %s" % w.money(int(p2["price"])).to_upper(), "Buy %s" % name_en.to_lower(), true)
		"short":
			var miss := int(p2["price"]) - int(w.zl)
			_set_save_action(picked, miss)
		"locked":
			if p2.has("prize"):
				_set_action("ZA PUCHAR BOKIEM", "Win the Puchar Bokiem", false)
			elif p2.has("syrenki"):
				_set_action("ZA %d SYRENEK" % int(p2["syrenki"]), "Find %d Mermaids" % int(p2["syrenki"]), false)
			else:
				_set_action("ZA %d SEKRETÓW" % int(p2["eggs"]), "Find %d easter eggs" % int(p2["eggs"]), false)
	_mine_gate(garage.rule_now(picked))
	_place()


## A paint's swatch shows: MOJE AUTO keeps the paints you have; a quest's prize waits for its win.
func _swatch_shows(id: String, rule: String) -> bool:
	if garage.find(id).has("prize") and rule == "locked":
		return false
	return garage.mode != "mine" or mine_shows("paint", rule)


## F 2026-11-24: what MOJE AUTO shows: a car bought, a paint owned (on the car now, or one to
## switch to for free) a look or a roof load owned; `kind` is upgrades.gd's ("car", "nitro", "part", "look", "roof")
## or "paint".
static func mine_shows(kind: String, rule: String) -> bool:
	return (kind in ["car", "paint"] and rule in ["on", "switch"]) or (kind == "look" and rule == "owned") \
			or (kind in ["roof", "dashboard"] and rule in ["switch", "worn"])


## G2: from the full map (MOJE AUTO) the shop's buys wait for the workshop: the action says where
## (only reached by a paint picked before the card filtered them, kept as the guard).
func _mine_gate(rule: String) -> void:
	if garage.mode == "mine" and rule in ["buy", "short"]:
		_set_action("KUP U MIRKA · EMILII PLATER", "Buy it at Mirek's on Emilii Plater", false)


## G1: the stage wears the paint picked (or the car picked on AUTA) and the looks owned (and the
## look or roof load picked on STYL, tried on), and the badge and bars show the car's numbers now and after the
## item picked.
func _refresh_look() -> void:
	var st: Dictionary = garage.shop_state()
	var now: Dictionary = Upgrades.stats(str(st["car"]), st["tune"], bool(st["nitro"]))
	var after := now
	var car_id := str(st["car"])
	if tab in ["cars", "tune", "style"] and garage.item_rule_now(picked_item) in ["buy", "short", "switch"]:
		after = Upgrades.stats_after(picked_item, st)
		if Upgrades.kind(picked_item) == "car":
			car_id = picked_item
	var p: Dictionary = garage.find(picked if tab == "paint" else garage.current())
	if p.is_empty():
		p = garage.find(garage.current())
	var tune: Dictionary = st["tune"]
	var wing: bool = Upgrades.has_look(tune, "wing") or (tab == "style" and picked_item == "wing")
	var neon: bool = Upgrades.has_look(tune, "neon") or (tab == "style" and picked_item == "neon")
	if stage != null and not p.is_empty():
		var roof: String = st.get("roof", "")
		if tab == "style" and Upgrades.kind(picked_item) == "roof" and picked_item != _bared:
			roof = picked_item
		if tab == ROOF:
			roof = _roof.item
		stage.set_car(str(CarStage.Models.PLAYER_BODIES.get(car_id, "player")), p["paint"], p["stripe"], wing, neon, roof)
		stage.visible = visible
	var c0 := Ladder.car_class(float(now["top_mult"]), float(now["pull"]))
	var c1 := Ladder.car_class(float(after["top_mult"]), float(after["pull"]))
	_badge.text = (Lang.pick("KLASA %s", "CLASS %s") % Ladder.CLASS_NAMES[c0]) + ("" if c1 == c0 else " → %s" % Ladder.CLASS_NAMES[c1])
	var place := Lang.pick("MOJE AUTO", "MY CAR") if garage.mode == "mine" else Lang.pick(str(garage.NAME[0]), str(garage.NAME[1]))
	_title.text = "%s · %s" % [place, _badge.text]
	var car_row: Dictionary = Upgrades.find(str(st["car"]))
	_car_name.text = Lang.pick(str(car_row["name"][0]), str(car_row["name"][1])) if not car_row.is_empty() else ""
	_badge.add_theme_color_override("font_color", CLASS_COLOURS[c1])
	(_bars as StatBars).show_stats(now, after)


## The shop tabs (AUTA, TUNING, STYL): each tile's state, the action for the tile picked.
func _refresh_parts() -> void:
	var w: Node = garage.wallet
	var st: Dictionary = garage.shop_state()
	var goal: String = garage.goal()
	for id: String in _items:
		var b: Button = _items[id]
		var r: String = garage.item_rule_now(id)
		var price := b.find_child("price", true, false) as Label
		var pips := b.find_child("pips", true, false) as Label
		var ink: Color = UiKit.INK
		match r:
			"gift":
				price.text = Lang.pick("gratis", "free")
				ink = UiKit.GO
			"on", "worn":
				price.text = Lang.pick("na aucie", "on the car")
				ink = UiKit.GO
			"switch":
				price.text = Lang.pick("gratis", "free")  # 2026-12-10: "masz · gratis" overflowed a 58 pt tile on a tablet
				ink = UiKit.GO
			"owned":
				price.text = Lang.pick("masz", "yours")
				ink = UiKit.GO
			"max":
				price.text = Lang.pick("max", "maxed")
				ink = UiKit.GO
			"short":
				price.text = w.money(Upgrades.price(id, st["tune"]))
				ink = UiKit.FAINT
			"locked":
				var need := int(Upgrades.car(id).get("respect", 0))
				if need > 0:
					price.text = Lang.pick("%d szac.", "%d resp.") % need
				else:
					price.text = Lang.pick("za drag", "win the drag")
				ink = UiKit.FAINT
			_:
				price.text = w.money(Upgrades.price(id, st["tune"]))
		price.add_theme_color_override("font_color", ink)
		if Upgrades.kind(id) == "part":
			var lv := Upgrades.level(st["tune"], id)
			pips.text = PIP_ON.repeat(lv) + PIP_OFF.repeat(Upgrades.MAX_LEVEL - lv)
		b.visible = r != Upgrades.RETIRED and (garage.mode != "mine" or mine_shows(Upgrades.kind(id), r))
		_tile_style(b, id == picked_item, r in ["on", "worn", "owned", "max"])
		_pin_tile(b, id == goal)
	var rule: String = garage.item_rule_now(picked_item)
	var row2: Dictionary = Upgrades.find(picked_item)
	var name_pl := short_name(picked_item) if Lang.code != Lang.EN else str(row2["name"][0])
	var name_en := str(row2["name"][1])
	if picked_item == Upgrades.BOAR:
		var words: Array = garage.line("boar_remove" if rule == "worn" else "boar_place")
		_set_action(str(words[0]), str(words[1]), true)
		return
	match rule:
		"on":
			_set_action("NA AUCIE", "%s is on the road" % name_en, false)
		"owned":
			if Upgrades.kind(picked_item) == "look":
				_set_action("NA AUCIE", "%s is on the car" % name_en, false)
			elif Upgrades.kind(picked_item) == "gear":
				_set_action("MASZ: %s" % name_pl.to_upper(), "Owned: %s" % name_en, false)
			else:
				_set_action("MASZ: NITRO", "Owned: the NITRO disc is by the pedals", false)
		"max":
			_set_action("POZIOM MAX", "%s is maxed" % name_en.to_lower(), false)
		"gift":
			var free: Array = garage.line("take_free")
			_set_action(str(free[0]), str(free[1]), true)
		"worn":
			var off: Array = garage.line("take_off")
			_set_action(str(off[0]), str(off[1]), true)
		"switch" when Upgrades.kind(picked_item) == "roof":
			var on: Array = garage.line("put_on")
			_set_action(str(on[0]), str(on[1]), true)
		"switch":
			_set_action("JEDŹ: %s" % name_pl.to_upper(), "Drive the %s, free" % name_en, true)
		"buy":
			var lv := Upgrades.level(st["tune"], picked_item)
			var what := (" · POZ. %d" % (lv + 1)) if Upgrades.kind(picked_item) == "part" else ""
			_set_action("KUP ZA %s%s" % [w.money(Upgrades.price(picked_item, st["tune"])).to_upper(), what], "Buy: %s" % name_en, true)
		"locked":
			var need := int(Upgrades.car(picked_item).get("respect", 0))
			if need > 0:
				# The top cars (F 2026-11-27: "they unlock with respect, not at once").
				_set_action("ZA %d SZACUNKU" % need, "Earn %d respect" % need, false)
			else:
				# The Bawarka before the night meet's drag: gold gives it, a loss opens it here.
				_set_action("WYGRAJ DRAG · NOCNY SPOT", "Race the drag at the night meet", false)
		Upgrades.RETIRED:
			# Off sale (the seven-car line-up, F 2026-12-10); its tile is hidden, this is the guard.
			_set_action("WYCOFANY Z OFERTY", "No longer for sale", false)
		_:
			var miss: int = Upgrades.price(picked_item, st["tune"]) - int(w.zl)
			_set_save_action(picked_item, miss)
	_mine_gate(rule)


static func _money_en(amount: int) -> String:
	var s := str(amount)
	if amount >= 1000:
		s = "%d,%03d" % [amount / 1000, amount % 1000]
	return s + " zł"


## The card in the middle of the safe area at its natural size.
func _place() -> void:
	# A card replaced after a language switch (garage.gd A24) can still hear a refresh before it is freed.
	if _card == null or not is_inside_tree():
		return
	# This Control covers the screen (sized by hand: top-left anchors), dims it in `_draw` and
	# takes the touches that would reach the HUD under it.
	position = Vector2.ZERO
	size = get_viewport_rect().size
	queue_redraw()
	_card.reset_size()
	var s := _card.get_combined_minimum_size()
	var r := safe if safe.has_area() else get_viewport_rect()
	# Screens v3 (mock 9): the panel on the right from 10 pt under the safe top to 8 pt over its foot
	# (taller than that only if its rows need it); the car on the left in the rest.
	s.y = maxf(s.y, r.size.y - 18.0 * pt)
	_card.size = s
	_card.position = Vector2(r.end.x - s.x, r.position.y + maxf(0.0, minf(10.0 * pt, (r.size.y - s.y) * 0.5))).round()
	if _back != null:
		_back.position = Vector2(r.position.x, r.position.y + 10.0 * pt)
	if stage != null:
		# The stage fills the screen behind the panel; its camera slides the car into the rest.
		var full := get_viewport_rect().size
		stage.position = Vector2.ZERO
		stage.size = full
		stage.panel_share = clampf((full.x - _card.position.x + STAGE_GAP * pt) / maxf(full.x, 1.0), 0.0, 0.7)
		stage.tray_share = 0.0
		stage.lead_share = 0.0
		stage.show_boar(tab == "style" and picked_item == Upgrades.BOAR and picked_item != _bared)
		stage.visible = visible
		if tab == ROOF:
			stage.panel_share = 0.0
			stage.tray_share = _roof.place(r, _back.get_global_rect())
			stage.lead_share = _roof.lead()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), DIM)


## For check_hud: the card and its buttons shown, in pixels.
func ui_rects() -> Dictionary:
	if tab == ROOF:
		return _roof.ui_rects().merged({"leave": _back.get_global_rect()})
	var out := {"card": _card.get_global_rect(), "action": _action.get_global_rect(), "leave": _leave.get_global_rect()}
	for id: String in _tab_buttons:
		if (_tab_buttons[id] as Button).visible:
			out["tab_" + id] = (_tab_buttons[id] as Button).get_global_rect()
	var tiles: Dictionary = _swatches if tab == "paint" else _items
	for id: String in tiles:
		var b := tiles[id] as Button
		if b.visible and b.is_visible_in_tree():
			out[("paint_" if tab == "paint" else "item_") + id] = b.get_global_rect()
	return out


func card_rect() -> Rect2:
	return _card.get_global_rect() if tab != ROOF else _roof.ui_rects()["card"]


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("ui_cancel") or Gamepad.closes(event)):
		get_viewport().set_input_as_handled()
		closed.emit()


## G1: four stat bars (top speed, pull, grip, nitro): the car now in white, what
## the item picked adds in gold, what a switch loses in pink. Screens v3 (mock 9): two columns, each
## name in small capitals (a Label: an imported font drawn with draw_string shows blocks) with its
## thin bar beside it.
class StatBars extends Control:
	const ROW := 20.0
	## The names' column and the bar's height (pt).
	const NAME_W := 72.0
	const BAR_H := 5.0
	## The bars' names [pl, en] (dialogue.json "garage": bar_top, bar_pull, bar_grip, bar_nitro).
	var names: Array = [["", ""], ["", ""], ["", ""], ["", ""]]
	## What fills a bar: 160 km/h, pull ×2, grip ×1.5, the nitro kit.
	const FULL := [160.0, 2.0, 1.5, 1.0]
	var pt := 1.0
	var _now: Array[float] = [0.0, 0.0, 0.0, 0.0]
	var _after: Array[float] = [0.0, 0.0, 0.0, 0.0]

	func build() -> void:
		for i in 4:
			var l := Label.new()
			l.name = "bar_name_%d" % i
			l.text = Lang.pick(str(names[i][0]), str(names[i][1]))
			l.uppercase = true
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			l.add_theme_font_override("font", UiKit.caps_font(700, 0.8, pt))
			l.add_theme_font_size_override("font_size", UiKit.px(UiKit.T_FINE, pt))
			l.add_theme_color_override("font_color", UiKit.SUB)
			add_child(l)
		resized.connect(_lay)
		_lay()

	func _col_w() -> float:
		return (size.x - 16.0 * pt) * 0.5

	## Each column's names take the width of its longest name (mock 9's auto grid column).
	func _name_w(col: int) -> float:
		var w := 0.0
		for i in [col, col + 2]:
			w = maxf(w, (get_child(i) as Label).get_minimum_size().x)
		return minf(w, NAME_W * pt)

	func _lay() -> void:
		for i in 4:
			var l := get_child(i) as Label
			l.position = Vector2((i % 2) * (_col_w() + 16.0 * pt), (i / 2) * ROW * pt)
			l.size = Vector2(_name_w(i % 2), ROW * pt)
		queue_redraw()

	func show_stats(now: Dictionary, after: Dictionary) -> void:
		var keys := ["top_kmh", "pull", "grip", "nitro"]
		for i in 4:
			_now[i] = clampf(float(now[keys[i]]) / float(FULL[i]), 0.0, 1.0)
			_after[i] = clampf(float(after[keys[i]]) / float(FULL[i]), 0.0, 1.0)
		queue_redraw()

	func _draw() -> void:
		var h := BAR_H * pt
		for i in 4:
			var bw := _col_w() - _name_w(i % 2) - 10.0 * pt
			var x0 := (i % 2) * (_col_w() + 16.0 * pt) + _name_w(i % 2) + 10.0 * pt
			var y0 := (i / 2) * ROW * pt + (ROW * pt - h) * 0.5
			var bar := Rect2(x0, y0, bw, h)
			draw_rect(bar, UiKit.DIM)
			var a := _now[i]
			var b := _after[i]
			draw_rect(Rect2(bar.position.x, bar.position.y, bw * minf(a, b), h), UiKit.INK)
			if b > a + 0.001:
				draw_rect(Rect2(bar.position.x + bw * a, bar.position.y, bw * (b - a), h), UiKit.GOLD)
			elif a > b + 0.001:
				draw_rect(Rect2(bar.position.x + bw * b, bar.position.y, bw * (a - b), h), UiKit.NEON_PINK)
