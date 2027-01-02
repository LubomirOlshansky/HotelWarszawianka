extends Control
## WARSZTAT U MIRKA and MOJE AUTO share the room and the bottom tray. Selection only
## changes the display car. The garage owns every rule, purchase, and write.

signal closed

const Lang := preload("res://scripts/lang.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const Gamepad := preload("res://scripts/gamepad.gd")
const CarStage := preload("res://scripts/car_stage.gd")
const Ladder := preload("res://scripts/ladder.gd")
const Upgrades := preload("res://scripts/upgrades.gd")
const RoofScreen := preload("res://scripts/garage_roof.gd")
const Pictures := preload("res://scripts/roof_pictures.gd")

const HUB := "hub"
const ROOF := "roof"
const SECTIONS := ["cars", "tune", "paint", "style"]
const WORDS := [["AUTA", "CARS"], ["TUNING", "TUNING"], ["LAKIER", "PAINT"], ["STYL", "STYLE"]]
const ANCHORS := [CarStage.Room.DOOR, CarStage.Room.TOOLS, CarStage.Room.PAINT, CarStage.Room.STAND]
const VISIBLE_CARDS := 4
const TILE_H := 92.0
const GAP := UiKit.GAP
const SIGN_UNDER := 24.0
const PIN := 16.0
const PIN_OUT := 4.0
const CLASS_COLOURS := [UiKit.SUB, UiKit.GO, UiKit.NEON_CYAN, UiKit.NEON_PINK, UiKit.GOLD]
const AFTER_ACTION_MS := 500

var garage: Node
var pt := 1.0
var safe := Rect2()
var stage: CarStage
var tab := HUB
var picked := ""
var picked_item := "hatch"

var _built := false
var _roof: RoofScreen
var _tray: PanelContainer
var _tray_row: HBoxContainer
var _tray_actions: VBoxContainer
var _scroll: ScrollContainer
var _tiles: HBoxContainer
var _swatches: Dictionary[String, Button] = {}
var _items: Dictionary[String, Button] = {}
var _signs: Dictionary[String, Button] = {}
var _tabs: Dictionary[String, Button] = {}
var _tab_bar: PanelContainer
var _tab_row: HBoxContainer
var _reveal := false
var _last_section := ""
var _summary: PanelContainer
var _summary_col: VBoxContainer
var _title: Label
var _car_name: Label
var _badge: Label
var _bars: StatBars
var _hello: PanelContainer
var _hello_line: Label
var _line: Label
var _purse: PanelContainer
var _money: Label
var _back: Button
var _drive: Button
var _action: Button
var _leave: Button
var _bared := ""
var _busy := false
var _last_action := 0
var _acted_on := ""
var _hosted := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false


func _hud() -> CanvasLayer:
	return garage.hud


func _build() -> void:
	_built = true
	stage = CarStage.new()
	stage.name = "car_stage"
	add_child(stage)
	_title = _hud()._label(UiKit.T_TITLE, UiKit.INK)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_title)
	var money := purse()
	_purse = money[0]
	_money = money[1]
	add_child(_purse)
	_summary = PanelContainer.new()
	_summary.name = "car_info"
	_summary.add_theme_stylebox_override("panel", UiKit.card(pt, 8.0))
	add_child(_summary)
	_summary_col = VBoxContainer.new()
	_summary_col.add_theme_constant_override("separation", UiKit.px(2.0, pt))
	_summary.add_child(_summary_col)
	_badge = _hud()._label(UiKit.T_LABEL, UiKit.GOLD)
	_summary_col.add_child(_badge)
	_car_name = _hud()._label(UiKit.T_NAME, UiKit.INK)
	_car_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_car_name.max_lines_visible = 2
	_summary_col.add_child(_car_name)
	_bars = StatBars.new()
	_bars.pt = pt
	_bars.names = [garage.line("bar_top"), garage.line("bar_pull"), garage.line("bar_turn"), garage.line("bar_nitro")]
	_bars.custom_minimum_size.y = 2.0 * StatBars.ROW * pt
	_summary_col.add_child(_bars)
	_bars.build()
	_line = _hud()._label(UiKit.T_META, UiKit.SUB)
	_line.name = "feedback"
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_line.max_lines_visible = 3
	_summary_col.add_child(_line)
	_hello = RoofScreen.say_card(_hud(), pt)
	add_child(_hello)
	_hello_line = _hello.find_child("line", true, false) as Label
	_tab_bar = PanelContainer.new()
	_tab_bar.add_theme_stylebox_override("panel", UiKit.box(UiKit.RAISED, UiKit.EDGE_STRONG, pt, UiKit.R_PILL, UiKit.EDGE_W, 0.0))
	add_child(_tab_bar)
	_tab_row = HBoxContainer.new()
	_tab_row.add_theme_constant_override("separation", 0)
	_tab_bar.add_child(_tab_row)
	for i in SECTIONS.size():
		var section: String = SECTIONS[i]
		var title := Lang.pick(WORDS[i][0], WORDS[i][1])
		var sign := _button(self, title, UiKit.Kind.SECONDARY, UiKit.T_BODY)
		sign.name = "sign_" + section
		var under: Label = _hud()._label(UiKit.T_SUB, UiKit.SUB)
		under.name = "under"
		under.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		under.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		under.offset_top = -SIGN_UNDER * pt
		sign.add_child(under)
		sign.pressed.connect(show_tab.bind(section))
		_signs[section] = sign
		var button := _button(_tab_row, title, UiKit.Kind.SECONDARY, UiKit.T_META)
		button.name = "tab_" + section
		button.pressed.connect(show_tab.bind(section))
		_tabs[section] = button
	_drive = _button(self, _words("drive_off"), UiKit.Kind.PRIMARY)
	_drive.custom_minimum_size = Vector2(146.0, UiKit.PRIMARY_H) * pt
	_drive.name = "hub_leave"
	_drive.pressed.connect(closed.emit)
	_build_tray()
	_back = _button(self, "‹", UiKit.Kind.SECONDARY, UiKit.T_CLOCK)
	UiKit.style_button(_back, UiKit.Kind.SECONDARY, pt, UiKit.T_CLOCK, UiKit.R_PILL)
	_back.name = "back"
	_back.tooltip_text = Lang.pick("Wróć", "Back")
	_back.pressed.connect(_go_back)
	get_viewport().size_changed.connect(_place)


func _button(parent: Node, text: String, kind: int, font := UiKit.T_TITLE) -> Button:
	var b := Button.new()
	b.text = text.to_upper()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(UiKit.HIT_MIN, UiKit.BUTTON_H) * pt
	UiKit.style_button(b, kind, pt, font)
	parent.add_child(b)
	return b


func _build_tray() -> void:
	_tray = RoofScreen.tray(pt)
	add_child(_tray)
	_tray_row = HBoxContainer.new()
	_tray_row.add_theme_constant_override("separation", UiKit.px(GAP, pt))
	_tray.add_child(_tray_row)
	_scroll = ScrollContainer.new()
	_scroll.name = "cards"
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	_scroll.mouse_filter = Control.MOUSE_FILTER_STOP
	_tray_row.add_child(_scroll)
	_tiles = HBoxContainer.new()
	_tiles.add_theme_constant_override("separation", UiKit.px(GAP, pt))
	_scroll.add_child(_tiles)
	_tray_actions = VBoxContainer.new()
	_tray_actions.alignment = BoxContainer.ALIGNMENT_CENTER
	_tray_actions.add_theme_constant_override("separation", UiKit.px(4.0, pt))
	_tray_row.add_child(_tray_actions)
	_action = _hud()._chip(_tray_actions, "", "")
	_action.name = "action"
	_action.pressed.connect(_on_action)
	_leave = _button(_tray_actions, _words("drive_off"), UiKit.Kind.SECONDARY, UiKit.T_META)
	_leave.name = "leave"
	_leave.pressed.connect(closed.emit)


func _build_roof() -> void:
	_roof = RoofScreen.new()
	_roof.card = self
	_roof.garage = garage
	_roof.pt = pt
	add_child(_roof)
	move_child(_back, -1)
	_roof.build()
	move_child(_roof.shutter(), -1)
	_roof.leave.connect(closed.emit)
	_roof.picked.connect(func(id: String) -> void:
		_roof.item = id
		_roof.say(id)
		_refresh())
	_roof.shop.connect(show_tab.bind(HUB))


## The coin and the balance in the workshop header.
func purse() -> Array:
	var pill := PanelContainer.new()
	pill.name = "purse"
	var box := UiKit.box(UiKit.RAISED, UiKit.EDGE_STRONG, pt, UiKit.R_PILL, UiKit.EDGE_W, 8.0)
	pill.add_theme_stylebox_override("panel", box)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", UiKit.px(8.0, pt))
	pill.add_child(row)
	var coin := Control.new()
	coin.custom_minimum_size = Vector2.ONE * 14.0 * pt
	coin.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	coin.draw.connect(func() -> void: coin.draw_circle(coin.size * 0.5, coin.size.x * 0.5, UiKit.GOLD))
	row.add_child(coin)
	var sum: Label = _hud()._label(UiKit.T_BODY, UiKit.INK)
	sum.add_theme_font_override("font", UiKit.font_for(600))
	row.add_child(sum)
	return [pill, sum]


## Measure the chip's actual font after relabelling it.
func fit_button(b: Button) -> void:
	var width := 0.0
	for l: Label in b.get_child(0).get_children():
		if l.visible and l.text != "":
			var fs := l.get_theme_font_size("font_size")
			width = maxf(width, l.get_theme_font("font").get_string_size(l.text.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
	b.custom_minimum_size = Vector2(width + 24.0 * pt, UiKit.BUTTON_H * pt)


func chip_kind(b: Button, kind: int) -> void:
	var boxes := UiKit.button_boxes(kind, pt)
	for state: String in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		b.add_theme_stylebox_override(state, boxes[state])
	for l: Label in b.get_child(0).get_children():
		l.add_theme_color_override("font_color", UiKit.button_ink(kind))
		l.add_theme_constant_override("outline_size", 0)


func back_button() -> Button:
	return _back


static func tab_of(id: String) -> String:
	for section: String in ["cars", "tune", "style"]:
		if id in Upgrades.TABS[section]:
			return section
	return "paint"


static func short_name(id: String) -> String:
	var row := Upgrades.find(id)
	var n: Array = row.get("short", row["name"])
	return Lang.pick(str(n[0]), str(n[1]))


static func paint_word(paint: Dictionary) -> String:
	return Lang.pick(paint["name"][0], paint["name"][1]).get_slice(" ", 0)


## Owned vehicles, paints and styles are the only things offered in MOJE AUTO.
static func mine_shows(kind: String, rule: String) -> bool:
	return (kind in ["car", "paint"] and rule in ["on", "switch"]) or (kind == "look" and rule == "owned") 			or (kind in ["roof", "dashboard"] and rule in ["switch", "worn"])


func _words(tag: String) -> String:
	var words: Array = garage.line(tag)
	return Lang.pick(str(words[0]), str(words[1]))


func _rule(id: String, section: String) -> String:
	return garage.rule_now(id) if section == "paint" else garage.item_rule_now(id)


func _allows(id: String, section: String, rule: String) -> bool:
	if section == "paint":
		var paint: Dictionary = garage.find(id)
		if paint.is_empty() or (paint.has("prize") and rule == "locked"):
			return false
	if rule == Upgrades.RETIRED:
		return false
	return _hosted or mine_shows("paint" if section == "paint" else Upgrades.kind(id), rule)


func _entries(section: String) -> Array[String]:
	var entries: Array[String] = []
	var ids: Array = garage.PAINTS.map(func(p: Dictionary) -> String: return str(p["id"])) if section == "paint" else Upgrades.TABS[section]
	for id: String in ids:
		if _allows(id, section, _rule(id, section)):
			entries.append(id)
	if not _hosted and section == "paint" and entries.size() < 2:
		entries.clear()  # one paint is nothing to choose from
	return entries


func _selected() -> String:
	return picked if tab == "paint" else picked_item


func open(start_tab := HUB, mode := "garage") -> void:
	var began := Time.get_ticks_usec()
	if not _built:
		_build()
	_hosted = mode != "mine"
	_title.text = Lang.pick(garage.NAME[0], garage.NAME[1]).to_upper() if _hosted else Lang.pick("MOJE AUTO", "MY CAR")
	stage.set_mode(mode)
	_last_section = ""
	_last_action = 0
	visible = true
	show_tab(start_tab)
	if garage.log_on:
		stage.log_from(began)
	_place.call_deferred()


func close() -> void:
	Gamepad.drop_focus(self)
	visible = false
	stage.hide()


func is_open() -> bool:
	return visible


## Follow the card's existing back path from an Android notification.
func back() -> void:
	_go_back()


func _go_back() -> void:
	if tab in SECTIONS:
		show_tab(HUB)
	else:
		closed.emit()


func show_tab(section: String) -> void:
	if section == ROOF:
		tab = ROOF
		if _roof == null:
			_build_roof()
		_roof.open()
		_refresh()
		_focus_for_tab()
		return
	if section == "parts":
		section = "tune" if _hosted else "cars"
	var entries: Array[String] = []
	if section in SECTIONS:
		entries = _entries(section)
	tab = section if not entries.is_empty() else HUB
	_bared = ""
	picked = garage.current()
	picked_item = str(garage.shop_state()["car"])
	if tab in SECTIONS:
		_last_section = tab
		if tab == "cars" and not entries.has(picked_item):
			picked_item = entries[0]
		elif tab != "paint" and tab != "cars":
			picked_item = entries[0]
			for id: String in entries:
				if garage.item_rule_now(id) in ["on", "worn", "owned"]:
					picked_item = id
					break
	_scroll.scroll_horizontal = 0
	_line.text = _words(picked_item) if tab == "style" and picked_item == Upgrades.BOAR else ""
	if tab == "style" and _keeps_own_wing(picked_item):
		_line.text = _words("wing_own")
	if tab == HUB:
		_hello_line.text = _words("hello")
	_refresh()
	_focus_for_tab()
	_ensure_selection()


func pick(id: String) -> void:
	if not _allows(id, "paint", garage.rule_now(id)):
		return
	if tab != "paint":
		show_tab("paint")
	picked = id
	_line.text = _words("locked") if garage.rule_now(id) == "locked" else ""
	_refresh()
	_ensure_selection()


func pick_item(id: String) -> void:
	var section := tab_of(id)
	if section == "paint" or not _allows(id, section, garage.item_rule_now(id)):
		return
	if section != tab:
		show_tab(section)
	picked_item = id
	_bared = ""
	if _keeps_own_wing(id):
		_line.text = _words("wing_own")
	elif not _hosted:
		_line.text = _words(id) if id == Upgrades.BOAR else ""
	elif Upgrades.kind(id) in ["look", "gear", "roof", "dashboard"]:
		_line.text = _words(id)
	else:
		var row := Upgrades.find(id)
		_line.text = _words(id + "_locked") if garage.item_rule_now(id) == "locked" else Lang.pick(row["blurb"][0], row["blurb"][1])
	_refresh()
	_ensure_selection()


## The GT wing can be bought for the other cars while this one keeps its factory wing.
func _keeps_own_wing(id: String) -> bool:
	return id == "wing" and str(garage.wallet.car) in Upgrades.OWN_WING


func _on_action() -> void:
	if tab not in SECTIONS or _busy or _action.disabled:
		return
	var id := _selected()
	if id == _acted_on and Time.get_ticks_msec() < _last_action:
		return
	var rule := _rule(id, tab)
	if not _allows(id, tab, rule):
		return
	_busy = true
	if rule == "short":
		_line.text = _words("save" if garage.save_for(id) == "on" else "unsave")
		_debounce(id)
	else:
		var first: bool = tab == "paint" and not garage.wallet.paints.has(id)
		var result: String = garage.choose(id) if tab == "paint" else garage.choose_item(id)
		if result == "failed":
			_line.text = _words("not_saved")
		else:
			_debounce(id)
			_action_result(id, result, first)
	_busy = false
	_refresh()


func _debounce(id: String) -> void:
	_acted_on = id
	_last_action = Time.get_ticks_msec() + AFTER_ACTION_MS


func _action_result(id: String, result: String, first: bool) -> void:
	if not _hosted:
		_bared = id if result == "worn" else ""
		_line.text = ""
		return
	if tab == "paint":
		if result == "buy":
			_line.text = _words(id if id in ["black", "green"] else "buy")
		elif result == "switch":
			_line.text = _words("gold" if id == "gold" and first else "switch")
		return
	match result:
		"worn":
			_bared = id
			_line.text = _words("boar_off" if id == Upgrades.BOAR else "bare")
		"switch", "buy", "gift":
			_bared = ""
			match Upgrades.kind(id):
				"dashboard":
					_line.text = _words("boar_on")
				"roof", "gear", "look":
					_line.text = _words("wing_own" if _keeps_own_wing(id) else id + "_buy")
				"part":
					_line.text = _words("max" if garage.item_rule_now(id) == "max" else "part")
				_:
					_line.text = _words(id if result == "buy" else "switch")


func wallet_changed(_zl: int, _respect: int, _gained: int) -> void:
	if visible and not _busy:
		_refresh()


func refresh() -> void:
	_refresh()


func _refresh() -> void:
	if not is_inside_tree():
		return
	if not _hosted and tab in SECTIONS and not _allows(_selected(), tab, _rule(_selected(), tab)):
		show_tab(tab)
		return
	var workshop := tab != ROOF
	var section := tab in SECTIONS
	_title.visible = tab == HUB and not _hosted  # Mirek's own neon names the workshop
	_tab_bar.visible = section
	_drive.visible = tab == HUB
	_summary.visible = workshop
	_purse.visible = workshop and _hosted
	_hello.visible = tab == HUB and _hosted
	_bars.visible = tab in ["cars", "tune"]
	_line.visible = section and not _line.text.is_empty()
	if _purse.visible:
		_money.text = garage.wallet.money(int(garage.wallet.zl))
	_tray.visible = section
	if _roof != null:
		_roof.visible = not workshop
	if not workshop:
		_roof.refresh()
	for id: String in SECTIONS:
		var offered := _hosted or not _entries(id).is_empty()
		_signs[id].visible = tab == HUB and offered
		_tabs[id].visible = section and offered
		_dress_sign(id)
		UiKit.style_button(_tabs[id], UiKit.Kind.PRIMARY if id == tab else UiKit.Kind.SECONDARY, pt, UiKit.T_META, UiKit.R_PILL, Gamepad.in_use())
		for state: String in ["normal", "hover", "pressed", "hover_pressed"]:
			var box := _tabs[id].get_theme_stylebox(state) as StyleBoxFlat
			box.content_margin_left = 14.0 * pt
			box.content_margin_right = 14.0 * pt
			if id != tab and state in ["normal", "hover"]:
				box.bg_color = Color.TRANSPARENT
				box.border_color = Color.TRANSPARENT
	if section:
		_refresh_tiles()
		_refresh_action()
		if Gamepad.in_use():
			_focus_section()
	_refresh_car()
	stage.show()
	_place()


## The word on a thing in the room, and under it what waits there.
func _dress_sign(id: String) -> void:
	var sign := _signs[id]
	UiKit.style_button(sign, UiKit.Kind.SECONDARY, pt, UiKit.T_BODY, UiKit.R_CARD, Gamepad.in_use())
	var under := sign.get_node("under") as Label
	under.text = _under(id)
	var font := sign.get_theme_font("font")
	var width := maxf(font.get_string_size(sign.text, HORIZONTAL_ALIGNMENT_LEFT, -1, sign.get_theme_font_size("font_size")).x,
			under.get_theme_font("font").get_string_size(under.text, HORIZONTAL_ALIGNMENT_LEFT, -1, under.get_theme_font_size("font_size")).x)
	sign.custom_minimum_size = Vector2(width + 24.0 * pt, UiKit.PRIMARY_H * pt)
	for state: String in ["normal", "hover", "pressed", "hover_pressed"]:
		(sign.get_theme_stylebox(state) as StyleBox).content_margin_bottom = (SIGN_UNDER - 4.0) * pt


func _under(section: String) -> String:
	if section == "tune":
		# What respect is for here: the next step of Mirek's discount, or the last one reached (upgrades.gd DISCOUNTS).
		var next := Upgrades.next_discount(garage.respect_now())
		if next.is_empty():
			return _words("respect_top").replace("{off}", str(Upgrades.discount(garage.respect_now())))
		return _words("respect_next").replace("{need}", str(next[0])).replace("{off}", str(next[1]))
	if section == "style" and _hosted:
		return Lang.pick("kebab na dach?", "roof kebab?")
	var entries := _entries(section)
	var own := entries.filter(func(id: String) -> bool: return _rule(id, section) in ["on", "switch", "owned", "worn"]).size()
	return Lang.pick("masz %d z %d", "%d of %d yours") % [own, entries.size()] if _hosted else Lang.pick("masz %d", "%d yours") % own


func _refresh_car() -> void:
	var st: Dictionary = garage.shop_state()
	var car_id := str(st["car"])
	var now := Upgrades.stats(car_id, st["tune"], bool(st["nitro"]))
	var after := now
	if tab == "cars" or (tab == "tune" and garage.item_rule_now(picked_item) in ["buy", "short"]):
		after = Upgrades.stats_after(picked_item, st)
	if tab == "cars":
		car_id = picked_item
	var coat: Dictionary = garage.find(picked if tab == "paint" else garage.current())
	var wing := Upgrades.has_look(st["tune"], "wing") or (tab == "style" and picked_item == "wing")
	var neon := Upgrades.has_look(st["tune"], "neon") or (tab == "style" and picked_item == "neon")
	var roof := str(st["roof"])
	if tab == "style" and Upgrades.kind(picked_item) == "roof" and picked_item != _bared:
		roof = picked_item
	elif tab == ROOF:
		roof = _roof.item
	stage.set_car(str(CarStage.Models.PLAYER_BODIES.get(car_id, "player")), coat["paint"], coat["stripe"], wing, neon, roof)
	stage.show_mirek(tab not in SECTIONS)
	var boar := tab == "style" and picked_item == Upgrades.BOAR and picked_item != _bared
	stage.show_boar(boar)
	var c0 := Ladder.car_class(float(now["top_mult"]), float(now["pull"]))
	var c1 := Ladder.car_class(float(after["top_mult"]), float(after["pull"]))
	_badge.text = Lang.pick("KLASA %s", "CLASS %s") % Ladder.CLASS_NAMES[c0]
	if c0 != c1:
		_badge.text += " → %s" % Ladder.CLASS_NAMES[c1]
	_badge.add_theme_color_override("font_color", CLASS_COLOURS[c1])
	var car_row := Upgrades.car(car_id)
	if car_row.is_empty():
		car_row = Upgrades.car(Upgrades.DEFAULT_CAR)
	_badge.visible = not boar
	_car_name.text = short_name(Upgrades.BOAR) if boar else Lang.pick(car_row["name"][0], car_row["name"][1])
	_bars.show_stats(now, after)


func _refresh_tiles() -> void:
	var ids := _entries(tab)
	var buttons := _swatches if tab == "paint" else _items
	for child: Button in _tiles.get_children():
		var id := str(child.name).trim_prefix("item_").trim_prefix("paint_")
		child.visible = buttons.has(id) and id in ids
	for id: String in ids:
		var button: Button = buttons.get(id)
		if button == null:
			button = _make_tile(id)
			buttons[id] = button
		button.show()
		var rule := _rule(id, tab)
		if tab == "paint":
			var locked := rule == "locked"
			if button.get_meta("paint_locked", not locked) != locked:
				var art := button.find_child("art", true, false) as TextureRect
				art.texture = _paint_picture(garage.find(id), locked)
				button.set_meta("paint_locked", locked)
		var state := button.find_child("price", true, false) as Label
		state.text = _tile_state(id, rule).to_lower()
		state.add_theme_color_override("font_color", UiKit.GO if rule in ["on", "worn", "switch", "owned", "gift", "max"] else UiKit.SUB)
		UiKit.style_button(button, UiKit.Kind.SELECTED if id == _selected() else UiKit.Kind.SECONDARY, pt, UiKit.T_SUB, UiKit.R_CARD, Gamepad.in_use())
		_pin_tile(button, _hosted and id == garage.goal())
		button.focus_mode = Control.FOCUS_ALL if Gamepad.in_use() else Control.FOCUS_NONE


func _make_tile(id: String) -> Button:
	var name_text := short_name(id) if tab != "paint" else Lang.pick(garage.find(id)["name"][0], garage.find(id)["name"][1])
	var tile := RoofScreen.picture_tile(("paint_" if tab == "paint" else "item_") + id, name_text, null, _hud(), pt)
	var art := tile.find_child("art", true, false) as TextureRect
	art.custom_minimum_size.y = 38.0 * pt
	var name_label := tile.find_child("name", true, false) as Label
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.max_lines_visible = 2
	name_label.clip_text = false
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	if tab == "paint":
		tile.pressed.connect(pick.bind(id))
	else:
		art.texture = Pictures.card(id)
		tile.pressed.connect(pick_item.bind(id))
	_tiles.add_child(tile)
	return tile


func _pin_tile(b: Button, on: bool) -> void:
	var pin := b.get_node_or_null("pin") as Control
	if pin == null:
		if not on:
			return
		pin = Control.new()
		pin.name = "pin"
		pin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pin.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		pin.offset_left = -(PIN_OUT + PIN) * pt
		pin.offset_right = -PIN_OUT * pt
		pin.offset_top = PIN_OUT * pt
		pin.offset_bottom = (PIN + PIN_OUT) * pt
		pin.draw.connect(func() -> void:
			pin.draw_circle(pin.size * 0.5, pin.size.x * 0.5, UiKit.GOLD, true, -1.0, true)
			var art := pin.size * 0.7
			pin.draw_texture_rect(UiKit.mark("pin", ceili(art.x)), Rect2((pin.size - art) * 0.5, art), false, UiKit.ON_GOLD))
		b.add_child(pin)
	pin.visible = on


func _paint_picture(coat: Dictionary, locked: bool) -> ImageTexture:
	var image := Image.create(80, 38, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	var base: Color = coat["paint"]
	var stripe: Color = coat["stripe"]
	for y in range(4, 34):
		var edge := maxi(0, 8 - mini(y, 37 - y))
		for x in range(10 + edge, 70 - edge):
			var stripe_x := x + y / 3
			var tint := stripe if stripe_x >= 34 and stripe_x < 39 else base
			var light := 0.25 - 0.36 * y / 38.0
			image.set_pixel(x, y, tint.lightened(light).lerp(UiKit.RAISED, 0.58 if locked else 0.0))
	return ImageTexture.create_from_image(image)


func _tile_state(id: String, rule: String) -> String:
	match rule:
		"on", "worn":
			return Lang.pick("jedziesz", "driving") if tab == "cars" else _words("on_car")
		"switch", "owned":
			return _words("yours")
		"gift":
			return _words("free")
		"max":
			return Lang.pick("POZIOM MAX", "MAX LEVEL")
		"locked":
			return _unlock(id, false)
	if Upgrades.kind(id) == "part":
		var level := Upgrades.level(garage.wallet.tune, id)
		return "%s · %s" % ["●".repeat(level) + "○".repeat(Upgrades.MAX_LEVEL - level), _price(id)]
	return _price(id)


func _price(id: String) -> String:
	return garage.wallet.money(garage.price_now(id))


func _unlock(id: String, long_form: bool) -> String:
	if tab == "paint":
		var paint: Dictionary = garage.find(id)
		if paint.has("syrenki"):
			return Lang.pick("%d SYRENEK", "%d MERMAIDS") % int(paint["syrenki"])
		return Lang.pick("%d SEKRETÓW", "%d SECRETS") % int(paint.get("eggs", 0))
	var need := int(Upgrades.car(id).get("respect", 0))
	if need > 0:
		return (Lang.pick("%d SZACUNKU", "%d RESPECT") if long_form else Lang.pick("%d SZAC.", "%d RESP.")) % need
	return Lang.pick("PRZEJEDŹ DRAG", "RUN THE DRAG")


func _refresh_action() -> void:
	var id := _selected()
	var rule := _rule(id, tab)
	var text := _tile_state(id, rule)
	var sub := ""
	var live := rule in ["buy", "short", "gift", "switch", "worn"]
	var off := Upgrades.discount(garage.respect_now())
	match rule:
		"buy":
			text = "%s %s" % [_words("buy_for"), _price(id)]
			sub = _words("respect_off").replace("{off}", str(off)) if tab != "cars" and off > 0 else ""
		"short":
			text = _words("save_off" if garage.goal() == id else "save_on")
			var amount: int = garage.price_now(id)
			sub = _words("save_short").replace("{zl}", garage.wallet.money(amount - int(garage.wallet.zl)))
		"gift":
			text = _words("take_free")
		"worn":
			text = _words("boar_remove" if id == Upgrades.BOAR else "take_off")
		"switch":
			match tab:
				"paint":
					text = Lang.pick("LAKIERUJ", "PAINT IT")
				"cars":
					text = Lang.pick("ZMIENIAM AUTO", "SWITCH CAR")
				_:
					text = _words("boar_place" if id == Upgrades.BOAR else "put_on")
		"locked":
			text = _unlock(id, true)
	_hud()._set_chip(_action, text, text)
	var low := _action.get_child(0).get_child(1) as Label
	low.text = sub
	low.visible = not sub.is_empty()
	_action.disabled = not live
	# Solid gold means that it happens now: saving up is only outlined, and with nothing to do the
	# way out is the main button.
	chip_kind(_action, UiKit.Kind.SELECTED if rule == "short" else UiKit.Kind.PRIMARY if live else UiKit.Kind.SECONDARY)
	_action.visible = rule not in ["on", "owned", "max"]
	UiKit.style_button(_leave, UiKit.Kind.SECONDARY if _action.visible else UiKit.Kind.PRIMARY, pt,
			UiKit.T_META if _action.visible else UiKit.T_TITLE, UiKit.R_CARD, Gamepad.in_use())
	fit_button(_action)
	_action.custom_minimum_size.y = UiKit.PRIMARY_H * pt


## Place the overlays first so the camera can frame the remaining view.
func _place() -> void:
	if not visible or not is_inside_tree():
		return
	var full := get_viewport_rect().size
	var area: Rect2 = _hud().menu_rect() if _hud() != null else safe
	if not area.has_area():
		area = Rect2(Vector2.ZERO, full)
	position = Vector2.ZERO
	size = full
	queue_redraw()
	stage.size = full
	_back.size = Vector2.ONE * UiKit.BUTTON_H * pt
	_back.position = area.position + Vector2(0, 6.0 * pt)
	if tab == ROOF:
		var share := _roof.place(area, _back.get_global_rect())
		stage.frame(0.0, full.y * (1.0 - share) - 4.0 * pt, _roof.speech_rect().end.x + 6.0 * pt)
		return
	var gap := GAP * pt
	_purse.reset_size()
	_purse.position = Vector2(area.end.x - _purse.size.x, _back.position.y)
	_title.reset_size()
	_title.position = Vector2(area.get_center().x - _title.size.x * 0.5, _back.get_rect().get_center().y - _title.size.y * 0.5)
	_summary_col.custom_minimum_size.x = clampf(area.size.x * 0.205, 182.0 * pt, 210.0 * pt)
	_summary.size.x = _summary_col.custom_minimum_size.x + _summary.get_theme_stylebox("panel").get_minimum_size().x
	UiKit.layout_now(_summary)
	_summary.reset_size()
	if tab == HUB:
		_drive.reset_size()
		_drive.position = area.end - _drive.size - Vector2(0, gap)
		if _hello.visible:
			_hello_line.custom_minimum_size.x = _summary.size.x - _hello.get_theme_stylebox("panel").get_minimum_size().x
			_hello.size.x = _summary.size.x
			UiKit.layout_now(_hello)
			_hello.reset_size()
		_summary.position = Vector2(area.position.x, _drive.get_rect().end.y - _summary.size.y)
		_hello.position = _summary.position - Vector2(0, _hello.size.y + 4.0 * pt)
		var signs_bottom := _back.get_rect().end.y
		for sign: Button in _signs.values():
			if sign.visible:
				signs_bottom = maxf(signs_bottom, _back.get_rect().end.y + sign.get_combined_minimum_size().y + 2.0 * gap)
		stage.frame(signs_bottom, area.end.y - gap, _summary.get_rect().end.x + gap, true)
		if stage.preview_rect().intersects(_drive.get_rect()):
			stage.frame(signs_bottom, _drive.position.y - gap, _summary.get_rect().end.x + gap, true)
		_place_signs(area)
		return

	_tab_bar.reset_size()
	_tab_bar.position = Vector2(area.get_center().x - _tab_bar.size.x * 0.5, _back.position.y)
	var width := maxf(_action.custom_minimum_size.x, 146.0 * pt)
	_tray_actions.custom_minimum_size.x = width
	var tray_box := _tray.get_theme_stylebox("panel")
	var gutter := float(_tiles.get_theme_constant("separation"))
	var track_width := area.size.x - tray_box.get_minimum_size().x - width - _tray_row.get_theme_constant("separation")
	var tile_width := floorf((track_width - gutter * (VISIBLE_CARDS - 1)) / VISIBLE_CARDS)
	var shown := 0
	for b: Button in _tiles.get_children():
		if b.visible:
			shown += 1
			b.custom_minimum_size = Vector2(tile_width, TILE_H * pt)
	var spare := maxi(0, VISIBLE_CARDS - shown) * (tile_width + gutter)
	_scroll.custom_minimum_size.y = TILE_H * pt + _scroll.get_h_scroll_bar().get_combined_minimum_size().y
	_tray.size = Vector2(area.size.x - spare, _tray.get_combined_minimum_size().y)
	UiKit.layout_now(_tray)
	_tray.position = Vector2(area.position.x + spare, area.end.y - _tray.size.y - 4.0 * pt)
	var top := _tab_bar.get_rect().end.y + gap
	if _line.visible and _summary.size.y > _tray.position.y - top - gap:
		_summary_col.custom_minimum_size.x = minf(area.size.x * 0.34, 230.0 * pt)
		_summary.size.x = _summary_col.custom_minimum_size.x + _summary.get_theme_stylebox("panel").get_minimum_size().x
		UiKit.layout_now(_summary)
		_summary.reset_size()
	_summary.position = Vector2(area.position.x, top)
	stage.frame(top, _tray.position.y - 6.0 * pt, _summary.get_rect().end.x + gap)


func _place_signs(area: Rect2) -> void:
	var remaining := 0.0
	var shown: Array[Button] = []
	var gap := 4.0 * pt
	for section: String in SECTIONS:
		var sign := _signs[section]
		if sign.visible:
			sign.reset_size()
			remaining += sign.size.x + gap
			shown.append(sign)
	var left := area.position.x
	var free_top := _back.get_rect().end.y + gap
	var car_top := stage.preview_rect().position.y
	for sign: Button in shown:
		var i := SECTIONS.find(str(sign.name).trim_prefix("sign_"))
		var at := stage.project(ANCHORS[i])
		sign.position = Vector2(clampf(at.x - sign.size.x * 0.5, left, maxf(left, area.end.x - remaining + gap)),
				clampf(at.y - sign.size.y * 0.5, free_top, maxf(free_top, car_top - sign.size.y - gap))).round()
		left = sign.get_rect().end.x + gap
		remaining -= sign.size.x + gap
	_link_row(shown)


func _focus_for_tab() -> void:
	if not Gamepad.in_use():
		Gamepad.focus_none(self)
		return
	Gamepad.focus_all(self, pt)
	if tab == ROOF:
		_roof.action_button().grab_focus()
	elif tab == HUB:
		_signs.get(_last_section, _signs["cars"]).grab_focus()
	else:
		_focus_section()
		_focus_tile.call_deferred(_selected(), tab)


func _focus_section() -> void:
	var tiles: Array[Button] = []
	var tabs: Array[Button] = []
	for button: Button in _tiles.get_children():
		if button.visible:
			tiles.append(button)
	for button: Button in _tabs.values():
		if button.visible:
			tabs.append(button)
	_link_row(tiles)
	_link_row(tabs)
	if not tiles.is_empty():
		var target := _leave if _action.disabled else _action
		tiles.back().focus_neighbor_right = tiles.back().get_path_to(target)
		_action.focus_neighbor_left = _action.get_path_to(tiles.back())
		_leave.focus_neighbor_left = _leave.get_path_to(tiles.back())


## Bring the chosen card into the tray's view, once the containers have laid the cards out.
func _ensure_selection() -> void:
	if _reveal:
		return
	_reveal = true
	await get_tree().process_frame
	await get_tree().process_frame
	_reveal = false
	if visible and tab in SECTIONS:
		_scroll.ensure_control_visible((_swatches if tab == "paint" else _items)[_selected()])


func _focus_tile(id: String, section: String) -> void:
	if visible and tab == section and Gamepad.in_use():
		var tiles := _swatches if tab == "paint" else _items
		if tiles.has(id):
			(tiles[id] as Button).grab_focus()


func _link_row(buttons: Array[Button]) -> void:
	for i in buttons.size():
		var b := buttons[i]
		b.focus_neighbor_left = b.get_path_to(buttons[maxi(0, i - 1)])
		b.focus_neighbor_right = b.get_path_to(buttons[mini(buttons.size() - 1, i + 1)])


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), UiKit.SCRIM)


## Actual hit rectangles, limited to the part of the rail that can receive presses.
func ui_rects() -> Dictionary:
	if tab == ROOF:
		return _roof.ui_rects().merged({"leave": _back.get_global_rect()})
	var out := {"back": _back.get_global_rect(), "info": _summary.get_global_rect()}
	if _purse.visible:
		out["purse"] = _purse.get_global_rect()
	if _hello.visible:
		out["mirek"] = _hello.get_global_rect()
	if tab == HUB:
		out["leave"] = _drive.get_global_rect()
		for id: String in _signs:
			if _signs[id].visible:
				out["sign_" + id] = _signs[id].get_global_rect()
		return out
	out.merge({"card": _tray.get_global_rect(), "leave": _leave.get_global_rect()})
	if _action.visible:
		out["action"] = _action.get_global_rect()
	for id: String in _tabs:
		if _tabs[id].visible:
			out["tab_" + id] = _tabs[id].get_global_rect()
	var track := _scroll.get_global_rect()
	for b: Button in _tiles.get_children():
		if b.visible and track.grow(0.5).encloses(b.get_global_rect()):
			out[str(b.name)] = b.get_global_rect()
	return out


func card_rect() -> Rect2:
	return ui_rects().get("card", _summary.get_global_rect())


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("ui_cancel") or Gamepad.closes(event)):
		get_viewport().set_input_as_handled()
		_go_back()
	elif visible and (event is InputEventJoypadButton or event is InputEventJoypadMotion):
		Gamepad.note(event)
		if Gamepad.in_use() and get_viewport().gui_get_focus_owner() == null:
			_focus_for_tab()


## Four bars. What the tried part or car adds is green, what it takes is red, and the name says so too.
class StatBars extends Control:
	const ROW := 28.0
	const BAR_H := 7.0
	const CHANGE_MIN := 4.0
	## The bars' names [pl, en] (dialogue.json "garage": bar_top, bar_pull, bar_turn, bar_nitro).
	var names: Array = [["", ""], ["", ""], ["", ""], ["", ""]]
	## What fills a bar: 175 km/h, pull ×2, the turning ×1.5 (grip alone hardly moves the circle), the nitro kit.
	const FULL := [175.0, 2.0, 1.5, 1.0]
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
		return (size.x - 10.0 * pt) * 0.5

	func _lay() -> void:
		for i in 4:
			var label := get_child(i) as Label
			label.position = Vector2((i % 2) * (_col_w() + 10.0 * pt), (i / 2) * ROW * pt)
			label.size = Vector2(_col_w(), (ROW - BAR_H - 2.0) * pt)
		queue_redraw()

	func show_stats(now: Dictionary, after: Dictionary) -> void:
		var keys := ["top_kmh", "pull", "turns", "nitro"]
		for i in 4:
			_now[i] = clampf(float(now[keys[i]]) / float(FULL[i]), 0.0, 1.0)
			_after[i] = clampf(float(after[keys[i]]) / float(FULL[i]), 0.0, 1.0)
			var change := signf(snappedf(_after[i] - _now[i], 0.001))
			var label := get_child(i) as Label
			label.text = Lang.pick(str(names[i][0]), str(names[i][1])) + ("" if change == 0.0 else " ▲" if change > 0.0 else " ▼")
			label.add_theme_color_override("font_color", _tint(change))
		queue_redraw()

	func _draw() -> void:
		var height := BAR_H * pt
		var width := _col_w()
		if width <= 0.0:
			return
		for i in 4:
			var x := (i % 2) * (width + 10.0 * pt)
			var y := ((i / 2 + 1) * ROW - BAR_H) * pt
			draw_rect(Rect2(x, y, width, height), UiKit.DIM)
			var change := signf(snappedf(_after[i] - _now[i], 0.001))
			var till := width * maxf(_now[i], _after[i])
			draw_rect(Rect2(x, y, till, height), UiKit.INK)
			if change != 0.0:
				var part := minf(width, maxf(width * absf(_after[i] - _now[i]), CHANGE_MIN * pt))
				draw_rect(Rect2(x + maxf(till, part) - part, y, part, height), _tint(change))

	func _tint(change: float) -> Color:
		return UiKit.SUB if change == 0.0 else UiKit.GO if change > 0.0 else UiKit.ALERT
