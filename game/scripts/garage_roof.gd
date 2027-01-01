extends Control
## Mirek's roof screen (docs/plans/2026-12-26-mirek-garage-invitation-and-room.md, part 1): the car big on the
## lit stage and the roof loads as picture tiles along the bottom, any of them tried on with a tap. While
## his gift waits one of the two starters is free, whatever the money; taken, the big button drives off.
## garage_card.gd owns it as its tab ROOF and shows it instead of the right-hand panel: from the street
## (garage.gd mode "remote": the invitation, MOJE AUTO while the gift waits) and at the workshop while the
## gift waits, where a button leads on to the shop.

signal leave
signal shop
signal picked(id: String)

const Lang := preload("res://scripts/lang.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const Upgrades := preload("res://scripts/upgrades.gd")
const RoofPictures := preload("res://scripts/roof_pictures.gd")
const Sfx := preload("res://scripts/sfx.gd")

const PICTURE := Vector2(78.0, 46.0)
const TILE_W := Vector2(84.0, 104.0)
const SIDE_MIN := 208.0
const SAY_W := 236.0
## The shutter comes down over the street, then goes up over the car (s); no press before it is up.
const SHUTTER_DOWN := 0.2
const SHUTTER_UP := 0.4
## A press right after the gift is taken is the same tap again, not DRIVE OFF.
const AFTER_TAKE := 0.7

## garage_card.gd, its garage.gd and the HUD's points.
var card: Control
var garage: Node
var pt := 1.0
var item := ""

var _tray: PanelContainer
var _tiles := {}
var _count: Label
var _trick: Label
var _action: Button
var _say_box: PanelContainer
var _say_line: Label
var _shop: Button
var _purse: PanelContainer
var _money: Label
var _shutter: Control
var _shutter_t := INF
var _wait := 0.0


func build() -> void:
	name = "roof"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hud: CanvasLayer = garage.hud
	var purse: Array = card.purse()
	_purse = purse[0]
	_money = purse[1]
	add_child(_purse)
	_shop = Button.new()
	_shop.name = "shop"
	UiKit.style_button(_shop, UiKit.Kind.SECONDARY, pt, UiKit.T_SUB, UiKit.R_PILL)
	_shop.text = _words("whole_shop")
	_shop.custom_minimum_size = Vector2(0.0, UiKit.TOUCH * pt)
	_shop.pressed.connect(shop.emit)
	add_child(_shop)
	_build_say(hud)
	_tray = tray(pt)
	add_child(_tray)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", roundi(UiKit.GAP * pt))
	_tray.add_child(row)
	for r: Dictionary in Upgrades.ROOFS:
		var id := str(r["id"])
		_tiles[id] = _tile(id, RoofPictures.card(id), hud)
		row.add_child(_tiles[id])
	var side := VBoxContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.alignment = BoxContainer.ALIGNMENT_END
	side.add_theme_constant_override("separation", roundi(6.0 * pt))
	row.add_child(side)
	_count = hud._label(UiKit.T_LABEL, UiKit.SUB)
	_count.name = "count"
	_count.add_theme_font_override("font", UiKit.caps_font(600, 1.2, pt))
	_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	side.add_child(_count)
	_trick = hud._label(UiKit.T_SUB, UiKit.GOLD)
	_trick.name = "trick"
	_trick.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_trick.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_trick.max_lines_visible = 2
	side.add_child(_trick)
	_action = hud._chip(side, "", "")
	_action.name = "action"
	_action.pressed.connect(_on_action)
	_shutter = Control.new()
	_shutter.name = "shutter"
	_shutter.draw.connect(_draw_shutter)
	_shutter.visible = false
	card.add_child(_shutter)  # over everything, the back button too


## Mirek's words: a box over the tray's left end, his name on it and the brand's pink rail.
func _build_say(hud: CanvasLayer) -> void:
	_say_box = say_card(hud, pt)
	add_child(_say_box)
	_say_line = _say_box.find_child("line", true, false) as Label
	hud._wrap(_say_line, SAY_W - 20.0)


## A card with Mirek's name over an empty line: here and in the workshop's hub.
static func say_card(hud: CanvasLayer, pt: float) -> PanelContainer:
	var card := PanelContainer.new()
	card.name = "mirek"
	var box := UiKit.box(UiKit.CARD, UiKit.NEON_PINK, pt, UiKit.R_CARD, 0.0, 10.0)
	box.border_width_left = UiKit.px(3.0, pt)
	card.add_theme_stylebox_override("panel", box)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 0)
	card.add_child(col)
	var who: Label = hud._label(UiKit.T_FINE, UiKit.NEON_PINK)
	who.text = "MIREK"
	who.add_theme_font_override("font", UiKit.caps_font(700, 1.3, pt))
	col.add_child(who)
	var line: Label = hud._label(UiKit.T_META, UiKit.INK)
	line.name = "line"
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(line)
	return card


## The bottom tray, shared by the gift and the room's sections.
static func tray(scale: float) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.name = "tray"
	panel.add_theme_stylebox_override("panel", UiKit.box(UiKit.CARD, UiKit.EDGE, scale, UiKit.R_SHEET, UiKit.EDGE_W, UiKit.GAP))
	return panel


func _tile(id: String, picture: Texture2D, hud: CanvasLayer) -> Button:
	var b := picture_tile("item_" + id, card.short_name(id), picture, hud, pt)
	b.pressed.connect(func() -> void: picked.emit(id))
	return b


## The picture, name and state slots are also used in the four-card scroll tray.
static func picture_tile(id: String, words: String, picture: Texture2D, hud: CanvasLayer, pt: float) -> Button:
	var b := Button.new()
	b.name = id
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var col := VBoxContainer.new()
	col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", roundi(1.0 * pt))
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(col)
	var art := TextureRect.new()
	art.name = "art"
	art.texture = picture
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.custom_minimum_size.y = PICTURE.y * pt
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(art)
	var name_l: Label = hud._label(UiKit.T_SUB, UiKit.INK)
	name_l.name = "name"
	name_l.text = words
	name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_l.clip_text = true
	col.add_child(name_l)
	var price: Label = hud._label(UiKit.T_FINE, UiKit.SUB)
	price.name = "price"
	price.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(price)
	return b


func _words(tag: String) -> String:
	var l: Array = garage.line(tag)
	return Lang.pick(str(l[0]), str(l[1]))


## Shown on the load on the roof, or while the gift waits on the first starter not owned yet.
func open() -> void:
	item = str(garage.shop_state()["roof"])
	if garage.gift_waiting():
		for id: String in Upgrades.STARTERS:
			if garage.item_rule_now(id) == "gift":
				item = id
				break
	if item == "":
		item = Upgrades.STARTERS[0]
	_wait = 0.0
	say("gift" if garage.gift_waiting() else item)
	visible = true
	_shutter_t = 0.0 if garage.mode == "remote" else INF
	_shutter.visible = _shutter_t < INF
	_action.disabled = _shutter.visible
	_fade(_shutter.visible)
	if _shutter.visible:
		Sfx.ui("ratchet")


func say(tag: String) -> void:
	_say_line.text = _words(tag)


## What stands behind the shutter while it comes down: nothing of the screen yet.
func _fade(hidden: bool) -> void:
	for c: Control in [_tray, _say_box, _purse, _shop, card.stage, card.back_button()]:
		c.modulate.a = 0.0 if hidden else 1.0


func _process(dt: float) -> void:
	_wait = maxf(0.0, _wait - dt)
	if _shutter_t == INF:
		return
	_shutter_t += dt
	if _shutter_t >= SHUTTER_DOWN and card.stage.modulate.a == 0.0:
		_fade(false)
	if _shutter_t >= SHUTTER_DOWN + SHUTTER_UP:
		_shutter_t = INF
		_shutter.visible = false
		_action.disabled = false
	_shutter.queue_redraw()


func _draw_shutter() -> void:
	var down := smoothstep(0.0, SHUTTER_DOWN, _shutter_t) if _shutter_t < SHUTTER_DOWN \
			else 1.0 - smoothstep(0.0, SHUTTER_UP, _shutter_t - SHUTTER_DOWN)
	var s := _shutter.size
	var foot := s.y * down
	_shutter.draw_rect(Rect2(0.0, 0.0, s.x, foot), Color("#3a3548"))
	var rib := 18.0 * pt
	var y := foot
	while y > 0.0:
		_shutter.draw_rect(Rect2(0.0, y - 3.0 * pt, s.x, 3.0 * pt), Color("#211d2c"))
		_shutter.draw_rect(Rect2(0.0, y - 5.0 * pt, s.x, 2.0 * pt), Color("#575066"))
		y -= rib
	# The hazard edge at its foot.
	var edge := 10.0 * pt
	var x := 0.0
	while x < s.x:
		var gold := int(x / (2.0 * edge)) % 2 == 0
		_shutter.draw_rect(Rect2(x, foot - edge, 2.0 * edge, edge), UiKit.GOLD if gold else UiKit.ON_GOLD)
		x += 2.0 * edge


func refresh() -> void:
	var w: Node = garage.wallet
	_money.text = w.money(int(w.zl))
	_shop.visible = garage.mode != "remote"
	var n: Vector2i = garage.roof_count()
	_count.text = "%s %d/%d" % [_words("roof_shelf"), n.x, n.y]
	for id: String in _tiles:
		var b: Button = _tiles[id]
		var r: String = garage.item_rule_now(id)
		var price := b.find_child("price", true, false) as Label
		match r:
			"gift":
				price.text = _words("free")
			"worn":
				price.text = _words("on_car")
			"switch":
				price.text = _words("yours")
			_:
				price.text = w.money(Upgrades.price(id, {}))
		price.add_theme_color_override("font_color", UiKit.GO if r in ["gift", "worn", "switch"] else UiKit.SUB)
		var boxes := UiKit.button_boxes(UiKit.Kind.SELECTED if id == item else UiKit.Kind.SECONDARY, pt, UiKit.R_CARD)
		for st in ["normal", "hover", "pressed", "hover_pressed"]:
			b.add_theme_stylebox_override(st, boxes[st])
	# The trick the load does in the city, once its line is in the game's words (roof_tricks.gd).
	var trick := _words("trick_" + item)
	_trick.text = trick
	_trick.visible = trick != ""
	var miss := Upgrades.price(item, {}) - int(w.zl)
	match garage.item_rule_now(item):
		"gift":
			_set_action("take_free", "", true)
		"worn":
			_set_action("drive_off", "", true)
		"switch":
			_set_action("put_on", "", true)
		"buy":
			_set_action("buy_for", w.money(Upgrades.price(item, {})), true)
		_:
			_set_action("save_off" if garage.goal() == item else "save_on", _words("save_short").replace("{zl}", w.money(miss)), false)


## The big button: its word, `more` after it (a price) or under it (what is missing); gold when it gives
## the player something now.
func _set_action(tag: String, more: String, gold: bool) -> void:
	var l: Array = garage.line(tag)
	var under := not gold and more != ""
	garage.hud._set_chip(_action, str(l[0]) + ("" if under or more == "" else " " + more), str(l[1]) + ("" if under or more == "" else " " + more))
	var low := _action.get_child(0).get_child(1) as Label
	if under:
		low.text = more
		low.visible = true
	card.chip_kind(_action, UiKit.Kind.PRIMARY if gold else UiKit.Kind.SECONDARY)
	if _action.disabled:
		# The action keeps its usual appearance as the shutter reveals the card.
		_action.add_theme_stylebox_override("disabled", _action.get_theme_stylebox("normal"))
	for label: Label in _action.get_child(0).get_children():
		label.add_theme_font_override("font", UiKit.caps_font(700, 1.2, pt))
	card.fit_button(_action)
	_action.custom_minimum_size.y = UiKit.PRIMARY_H * pt


func _on_action() -> void:
	if _wait > 0.0 or _shutter_t < INF:
		return
	match garage.item_rule_now(item):
		"worn":
			leave.emit()
			return
		"short":
			say("save" if garage.save_for(item) == "on" else "unsave")
		_:
			match garage.choose_item(item):
				"gift", "buy", "switch":
					_wait = AFTER_TAKE
					say(item + "_buy")
				"failed":
					say("not_saved")
	card.refresh()


## Lays the screen out in `safe` (pixels). Returns the share of the screen's height the tray covers.
func place(safe: Rect2, back: Rect2) -> float:
	var screen := get_viewport_rect().size
	position = Vector2.ZERO
	size = screen
	_shutter.position = Vector2.ZERO
	_shutter.size = screen
	var m := UiKit.GAP * pt
	var room := safe.size.x / pt - 7.0 * UiKit.GAP
	var tile_w := clampf((room - SIDE_MIN) / _tiles.size(), TILE_W.x, TILE_W.y)
	for b: Button in _tiles.values():
		b.custom_minimum_size = Vector2(tile_w * pt, (b.get_child(0) as Control).get_combined_minimum_size().y + 8.0 * pt)
	_trick.custom_minimum_size.x = 0.0
	_tray.custom_minimum_size.x = safe.size.x
	_tray.reset_size()
	_tray.position = Vector2(safe.position.x, safe.end.y - _tray.size.y - 6.0 * pt).round()
	_say_box.reset_size()
	_say_box.position = Vector2(safe.position.x, _tray.position.y - _say_box.size.y - m).round()
	_purse.reset_size()
	_purse.position = Vector2(safe.end.x - _purse.size.x, back.get_center().y - _purse.size.y * 0.5).round()
	_shop.reset_size()
	_shop.position = Vector2(back.end.x + m, back.get_center().y - _shop.size.y * 0.5).round()
	return clampf((screen.y - _tray.position.y) / maxf(screen.y, 1.0), 0.0, 0.7)


func speech_rect() -> Rect2:
	return _say_box.get_global_rect()


func shutter() -> Control:
	return _shutter


func action_button() -> Button:
	return _action


## For check_hud: what is on the screen, in pixels.
func ui_rects() -> Dictionary:
	var out := {"card": _tray.get_global_rect(), "action": _action.get_global_rect(), "mirek": _say_box.get_global_rect(),
			"purse": _purse.get_global_rect()}
	if _shop.visible:
		out["shop"] = _shop.get_global_rect()
	for id: String in _tiles:
		out["item_" + id] = (_tiles[id] as Button).get_global_rect()
	return out
