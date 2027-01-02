extends Control
## The QUESTS screen (F's ask 2026-11-17: "make the map minimalistic and a separate quests screen
## with a big QUESTS button on the map, tabs like questlines and side jobs, where the player taps
## and sees a description, a little picture, what is done and how many deliveries"; the plan
## https://claude.ai/artifact/EdLnFk5DtfTakCMq2JeRzn). The map answers "where", this screen answers
## "what, and how far along"; the one bridge between them is SHOW ON MAP.
##
## A child of the full map (full_map.gd `open_screen`), over it while it is up; the game stays paused
## under both. It draws what quest_book.gd `tabs` builds (main.gd gathers the facts, the full map
## hands them over): the tabs along the top (‹ MAP first), the NOW line while something runs (its
## QUIT, tapped twice), the tab's list on the left (each row its icon, name, one line and NEW or ✓)
## and the picked item's detail on the right (its icon, the friend's face, the words, the facts,
## its buttons). A button hands its entry back (`acted`); the full map decides what it does.
##
## Fingers: a tap picks a row or a tab, a drag scrolls the list, the detail or the tabs (a drag is
## never a tap: `_dragged`). The full map routes its touches and the pad here while the screen is
## up (`touch`, `pad`). Pad: LB / RB the tabs, the D-pad's up / down the rows, A the detail's first
## button, X its second, B back to the map.

signal acted(key: String, entry: Dictionary)
signal back
signal quit_quest
## An item marked NEW was looked at (its id): main.gd forgets the mark.
signal seen(id: String)

const UiKit := preload("res://scripts/ui_kit.gd")  # the one look (docs/design/ui-kit.md)
const QuestBook := preload("res://scripts/quest_book.gd")
const MapIcons := preload("res://scripts/map_icons.gd")
const Lang := preload("res://scripts/lang.gd")
const Portraits := preload("res://scripts/portraits.gd")
const Access := preload("res://scripts/access.gd")
const Gamepad := preload("res://scripts/gamepad.gd")
const CollectionPage := preload("res://scripts/collection_page.gd")

## Sizes in points: a row, a tab, the list's share of the width (and its bounds), the icons.
const ROW_H := 54.0
const TAB_H := 44.0
const LIST_SHARE := 0.42
const LIST_MIN := 210.0
const LIST_MAX := 330.0
const ROW_ICON := 38.0
## The hub's menu in points: a row, its icon, the groups' width, the gap between the three parts, and the sheet
## width under which it drops the big picture (the row has it) and stacks its buttons.
const HUB_ROW_H := 48.0
const HUB_ICON := 30.0
const RAIL_W := [130.0, 138.0]
const HUB_GAP := 10.0
const SHEET_NARROW := 330.0
const BIG_ICON := 64.0
const FACE := 56.0
const CAST_FACE := 32.0  # each of the people of a story chapter (`_cast`)
const T_TITLE := 17.0
const T_SUB := 13.0
const T_BIG := 20.0
const GOLD := UiKit.GOLD
const INK := UiKit.ON_GOLD
const CREAM := UiKit.INK
const MUTED := UiKit.SUB
const NEW_RED := UiKit.ALERT
const QUIT_COLOUR := UiKit.ALERT  # one red (was #ff5a5a)
## A second tap on QUIT within this long quits.
const QUIT_ARM := 3.0
## A finger that moved further than this (pt) was a drag, not a tap.
const DRAG_PT := 8.0

var pt := 1.0
var safe := Rect2()
## Map hub v3 (F 14 Dec, mock-ups ui-redesign/hub-v3): above 0 the screen is a tab of the map's hub,
## under its header (the map owns MAPA / ZADANIA / KOLEKCJA and ✕), from this y (px) down: no ‹ MAP,
## no row of sub-tabs: the groups down the left, the open group's rows, the detail a sheet (F 2026-12-22, layout B); KOLEKCJA a notebook page (collection_page.gd).
var hub_top := 0.0
## What it shows: quest_book.gd `tabs`, the tab shown (its key) and the item picked in it (-1 none).
var tabs: Array = []
var tab := ""
var pick := -1
## The game's one next step (full_map.gd): ZADANIA opens on its row, marked NEXT. Where the car stands.
var next_step: Dictionary = {}
var car := Vector2.INF
## KOLEKCJA: the tile opened into its sheet (PT-83), -1 the tiles.
var coll_open := -1
## What runs now (quest_lines.gd entry, {} none) and its name for QUIT ([pl, en], [] nothing to quit).
var now_entry: Dictionary = {}
var quit_what: Array = []

var _built := false
var _quit_armed := 0.0
var _bg: ColorRect
var _back: Button
var _tab_scroll: ScrollContainer
var _tab_row: HBoxContainer
var _now: PanelContainer
var _list_scroll: ScrollContainer
## The tab the list was last filled with: a refill of it keeps its scroll, another tab starts at the top.
var _filled_tab := ""
var _list: VBoxContainer
var _detail: PanelContainer
var _detail_scroll: ScrollContainer
var _filled_item := ""
var _detail_box: VBoxContainer
var _buttons: BoxContainer
var _row_buttons: Array[Button] = []
var _tab_buttons: Array[Button] = []
var _detail_buttons: Array[Button] = []
## The drag under way: its touch index (-1 none), the scroll it moves, how far it went (px).
var _drag_idx := -1
var _grid: CollectionPage
## The groups down the left side of the hub's ZADANIA, and what scrolls them when a quest's NOW line leaves little room.
var _rail_scroll: ScrollContainer
var _rail: VBoxContainer
## The rows in the hub's list, in order, as indices into the group's items (the pad walks them).
var _shown: Array[int] = []
var _drag_scroll: ScrollContainer
var _drag_px := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false


func _px(points: float) -> int:
	return maxi(1, roundi(points * pt))


## Whether the screen is a tab of the map's hub (v3) rather than the old screen of its own.
func hub() -> bool:
	return hub_top > 0.0


## The tabs the hub's ZADANIA lists, grouped, in the book's order (KOLEKCJA is the hub's own tab).
func _quest_tabs() -> Array:
	return QuestBook.groups(tabs)


func _build() -> void:
	_built = true
	_bg = ColorRect.new()
	_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bg.color = Color(UiKit.CARD, 0.97)
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bg)
	var bw: Array = QuestBook.words("b_back")
	_back = _button(Lang.pick(str(bw[0]), str(bw[1])), false, MUTED)
	_back.name = "back"
	_back.pressed.connect(func() -> void:
		if not _dragged():
			back.emit())
	add_child(_back)
	_tab_scroll = ScrollContainer.new()
	_tab_scroll.name = "tab_scroll"
	_tab_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_tab_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	add_child(_tab_scroll)
	_tab_row = HBoxContainer.new()
	_tab_row.name = "tabs"
	_tab_row.add_theme_constant_override("separation", _px(6))
	_tab_scroll.add_child(_tab_row)
	_now = PanelContainer.new()
	_now.name = "now"
	_now.visible = false
	add_child(_now)
	_list_scroll = ScrollContainer.new()
	_list_scroll.name = "list_scroll"
	_list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_list_scroll)
	_list = VBoxContainer.new()
	_list.name = "list"
	_list.add_theme_constant_override("separation", _px(4))
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_scroll.add_child(_list)
	_detail = PanelContainer.new()
	_detail.name = "detail"
	_detail.add_theme_stylebox_override("panel", _panel(UiKit.RAISED, GOLD))
	add_child(_detail)
	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", _px(8))
	_detail.add_child(dv)
	_detail_scroll = ScrollContainer.new()
	_detail_scroll.name = "detail_scroll"
	_detail_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_detail_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_fade_scroll(_detail_scroll)
	dv.add_child(_detail_scroll)
	_detail_box = VBoxContainer.new()
	_detail_box.name = "detail_box"
	_detail_box.add_theme_constant_override("separation", _px(6))
	_detail_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail_scroll.add_child(_detail_box)
	_detail.draw.connect(func() -> void:
		if hub():
			UiKit.draw_sheet(_detail, _detail.size, pt))
	_grid = CollectionPage.new()
	_grid.name = "collection_grid"
	_grid.opened.connect(func(i: int) -> void:
		coll_open = i
		_fill())
	_grid.visible = false
	add_child(_grid)
	_rail_scroll = ScrollContainer.new()
	_rail_scroll.name = "rail_scroll"
	_rail_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_rail_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_rail_scroll.visible = false
	add_child(_rail_scroll)
	_rail = VBoxContainer.new()
	_rail.name = "rail"
	_rail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rail.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_rail.add_theme_constant_override("separation", _px(6))
	_rail_scroll.add_child(_rail)
	_buttons = BoxContainer.new()
	_buttons.name = "buttons"
	_buttons.add_theme_constant_override("separation", _px(8))
	dv.add_child(_buttons)
	get_viewport().size_changed.connect(_fit)


## Shows the screen with these tabs (quest_book.gd `tabs`) on tab `on` ("" the first) and the item
## `item_id` picked ("" the tab's first).
func open(tabs_list: Array, on := "", item_id := "") -> void:
	coll_open = -1  # KOLEKCJA opens on its tiles
	if not _built:
		_build()
	visible = true
	_quit_armed = 0.0
	_drag_idx = -1
	_drag_px = 0.0
	if hub() and on == "" and item_id == "" and (tab == "" or tab == "collection"):
		# A fresh visit: the group with the next step, on that step; without one, the first group.
		var step := QuestBook.next_row(tabs_list, next_step)
		tab = str(step[0])
		pick = int(step[1])
	show_book(tabs_list, on, item_id)


## New contents with the screen up (a pin set, a rebuild): the tab and the pick stay where they can.
func show_book(tabs_list: Array, on := "", item_id := "") -> void:
	tabs = tabs_list
	if item_id != "":
		# The list shows an activity once: a friend's questline that is a chapter or a race opens there.
		var f := QuestBook.find(tabs, QuestBook.twin(tabs, item_id) if hub() else item_id)
		if str(f[0]) != "":
			on = str(f[0])
			pick = int(f[1])
	if on != "":
		if on != tab and item_id == "":
			pick = -1
		tab = on
	if _tab_of(tab).is_empty():
		var groups := _quest_tabs()
		tab = str(groups[0]["key"]) if hub() and not groups.is_empty() else QuestBook.first_tab(tabs)
		pick = -1
	if not _built or not visible:
		return
	_fill()


func close() -> void:
	visible = false
	_drag_idx = -1
	_filled_tab = ""


## The tab with key `key` ({} none).
func _tab_of(key: String) -> Dictionary:
	for t: Dictionary in tabs:
		if str(t["key"]) == key:
			return t
	return {}


## The items of the tab shown.
## Leave a Collection detail without leaving QUESTS.
func close_tile() -> bool:
	if tab != "collection" or coll_open < 0:
		return false
	coll_open = -1
	_fill()
	return true


func items() -> Array:
	var t := _tab_of(tab)
	return t.get("items", []) if not t.is_empty() else []


## The item picked ({} none).
func picked() -> Dictionary:
	var it := items()
	return it[pick] if pick >= 0 and pick < it.size() else {}


func _fill() -> void:
	if hub():
		_fill_hub()
		return
	_back.visible = true
	_tab_scroll.visible = true
	_list_scroll.visible = true
	_detail.visible = true
	_grid.visible = false
	_rail_scroll.visible = false
	_bg.color = Color(UiKit.CARD, 0.97)
	_detail.add_theme_stylebox_override("panel", _panel(UiKit.RAISED, GOLD))
	var keep := _list_scroll.scroll_vertical if tab == _filled_tab else 0  # a new tab starts at its top
	_filled_tab = tab
	for c in _tab_row.get_children():
		_tab_row.remove_child(c)
		c.queue_free()
	_tab_buttons.clear()
	for t: Dictionary in tabs:
		var title := Lang.pick(str(t["title"][0]), str(t["title"][1]))
		if str(t["badge"]) != "":
			title += "  " + str(t["badge"])
		if int(t["new"]) > 0:
			title += "  •%d" % int(t["new"])
		var on := str(t["key"]) == tab
		var b := _button(title, on, NEW_RED if int(t["new"]) > 0 and not on else GOLD, true)
		b.name = "tab_" + str(t["key"])
		b.pressed.connect(_tab_tapped.bind(str(t["key"])))
		_tab_row.add_child(b)
		_tab_buttons.append(b)
	_fill_now()
	for c in _list.get_children():
		_list.remove_child(c)
		c.queue_free()
	_row_buttons.clear()
	var t := _tab_of(tab)
	var head: Array = t.get("head", ["", ""])
	if str(head[1]) != "":
		var hl := _label(Lang.pick(str(head[0]), str(head[1])), T_SUB, MUTED)
		hl.name = "head"
		hl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_list.add_child(hl)
	var list := items()
	if pick < 0 and not list.is_empty():
		pick = 0
	pick = mini(pick, list.size() - 1)
	for i in list.size():
		var r := _row(list[i], i == pick)
		r.name = "row_%d" % i
		r.pressed.connect(_row_tapped.bind(i))
		_list.add_child(r)
		_row_buttons.append(r)
	_fill_detail()
	_fit()
	_list_scroll.set_deferred("scroll_vertical", keep)
	if pick >= 0 and pick < _row_buttons.size():
		_show_later(_list_scroll, _row_buttons[pick])
	for b in _tab_buttons:
		if b.name == "tab_" + tab:
			_show_later(_tab_scroll, b)


## Map hub v3: ZADANIA is one list of every kind under its group's name (mock 4-zadania), the
## picked one's sheet on the right; KOLEKCJA a notebook page (collection_page.gd).
func _fill_hub() -> void:
	_detail_scroll.add_theme_color_override("scroll_hint_vertical_color", UiKit.SOLID)
	_back.visible = false
	_tab_scroll.visible = false
	_bg.color = Color(UiKit.CARD_SOLID, 0.9)  # the map stays faintly there under the hub
	for c in _tab_row.get_children():
		_tab_row.remove_child(c)
		c.queue_free()
	_tab_buttons.clear()
	for c in _list.get_children():
		_list.remove_child(c)
		c.queue_free()
	_row_buttons.clear()
	var coll := tab == "collection"
	var keep := _list_scroll.scroll_vertical if tab == _filled_tab else 0  # another group starts at its top
	_grid.visible = coll
	_list_scroll.visible = not coll
	_detail.visible = not coll
	_rail_scroll.visible = not coll
	_filled_tab = tab
	_shown.clear()
	if coll:
		_now.visible = false
		var list := items()
		if coll_open >= 0 and coll_open < list.size():
			# PT-83: a tile opened: its sheet across the screen (every line, each district's %),
			# with ‹ KOLEKCJA back to the tiles.
			_grid.visible = false
			_detail.visible = true
			pick = coll_open
			_fill_detail()
			var bw: Array = QuestBook.words("tab_collection")
			var back_b := _button("‹ " + Lang.pick(str(bw[0]), str(bw[1])), false, MUTED)
			back_b.name = "tile_back"
			back_b.pressed.connect(close_tile)
			_buttons.add_child(back_b)
			_detail_buttons.append(back_b)
			_buttons.visible = true
			_fit()
			return
		coll_open = -1
		_grid.lit = pick if Gamepad.in_use() else -1
		_grid.fill(list, pt)
		_fit()
		return
	_fill_now()
	_fill_rail()
	var list := items()
	var step := QuestBook.next_row(tabs, next_step)
	_shown = QuestBook.shown(tabs, _tab_of(tab)) if not list.is_empty() else ([] as Array[int])
	if pick < 0 or pick >= list.size():
		# The next step's row, else the first one still to do.
		var todo := _shown.filter(func(i: int) -> bool: return not bool(list[i].get("done", false)) and not bool(list[i].get("future", false)))
		pick = int(step[1]) if str(step[0]) == tab else (int((todo + _shown)[0]) if not _shown.is_empty() else -1)
	var lit: Button = null
	for i in _shown:
		var r := _hub_row(list[i], i == pick, str(step[0]) == tab and int(step[1]) == i)
		r.name = "row_%d" % i
		r.pressed.connect(_row_tapped.bind(i))
		_list.add_child(r)
		_row_buttons.append(r)
		if i == pick:
			lit = r
	_fill_detail()
	_fit()
	_list_scroll.set_deferred("scroll_vertical", keep)
	if lit != null:
		_show_later(_list_scroll, lit)


## The groups down the side: the name, how much of it is done (or how many there are), a red dot for NEW.
func _fill_rail() -> void:
	for c in _rail.get_children():
		_rail.remove_child(c)
		c.queue_free()
	var of: Array = QuestBook.words("rail_of")
	for t: Dictionary in _quest_tabs():
		var key := str(t["key"])
		var on := key == tab
		var b := Button.new()
		b.name = "tab_" + key
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size.y = TAB_H * pt
		b.size_flags_vertical = Control.SIZE_EXPAND_FILL
		for st in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(st, UiKit.row(pt, on or st == "pressed", 0.0))
		b.pressed.connect(_tab_tapped.bind(key))
		var v := VBoxContainer.new()
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		v.offset_left = 10.0 * pt
		v.offset_right = -6.0 * pt
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_theme_constant_override("separation", 0)
		b.add_child(v)
		var name_ := _label(Lang.pick(str(t["title"][0]), str(t["title"][1])).to_upper(), UiKit.T_LABEL, GOLD if on else CREAM)
		name_.name = "words"
		name_.add_theme_font_override("font", UiKit.font_for(600))
		name_.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART  # larger text: PIERWSZE KROKI takes two lines
		name_.add_theme_constant_override("line_spacing", 0)
		v.add_child(name_)
		var badge := str(t["badge"])
		var n := Lang.pick(str(of[0]), str(of[1])) % Array(badge.split("/")) if badge.count("/") == 1 else str(QuestBook.shown(tabs, t).size())
		v.add_child(_label(n, T_SUB, MUTED))
		if int(t["new"]) > 0:
			var dot := Panel.new()
			dot.name = "new"
			dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			dot.add_theme_stylebox_override("panel", UiKit.box(Access.tint(NEW_RED), NEW_RED, pt, UiKit.R_PILL, 0.0, 0.0))
			dot.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
			dot.offset_left = -15.0 * pt
			dot.offset_right = -7.0 * pt
			dot.offset_top = 7.0 * pt
			dot.offset_bottom = 15.0 * pt
			b.add_child(dot)
		_rail.add_child(b)


## A row of the hub's list: the picture, the name over one short line, and at the right edge the one thing
## that matters: NEXT, NEW, ✓ or how far. What is done or waits for an earlier chapter is dim.
func _hub_row(it: Dictionary, on: bool, next: bool) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size.y = HUB_ROW_H * pt
	b.clip_contents = true
	for st in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(st, UiKit.row(pt, on or st == "pressed", 0.0))
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 7.0 * pt
	h.offset_right = -9.0 * pt
	h.add_theme_constant_override("separation", _px(8))
	b.add_child(h)
	var done := bool(it.get("done", false))
	var dim := not on and (done or bool(it.get("future", false)))
	var ic := _icon(it, HUB_ICON)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if dim:
		ic.modulate.a = 0.5
	h.add_child(ic)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 0)
	h.add_child(v)
	var brief := QuestBook.brief(it, next)
	for line: Array in [[Lang.pick(str(it["title"][0]), str(it["title"][1])), T_SUB + 2.0, UiKit.FAINT if dim else CREAM],
			[Lang.pick(str(brief[0]), str(brief[1])), T_SUB, UiKit.FAINT if dim else MUTED]]:
		if str(line[0]) == "":
			continue
		var l := _label(str(line[0]), float(line[1]), line[2])
		l.clip_text = true
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		v.add_child(l)
	var tag: Label = null
	if next or bool(it.get("new", false)):
		var w: Array = QuestBook.words("next" if next else "new")
		var fill := GOLD if next else Access.tint(NEW_RED)
		tag = _label(Lang.pick(str(w[0]), str(w[1])), T_SUB, INK if next else UiKit.ON_ALERT)
		tag.name = "next" if next else "new"
		var pill := UiKit.box(fill, fill, pt, UiKit.R_PILL, 0.0, 0.0)
		pill.content_margin_left = 7.0 * pt
		pill.content_margin_right = 7.0 * pt
		tag.add_theme_stylebox_override("normal", pill)
	elif done:
		tag = _label("✓", T_TITLE, GOLD)
	else:
		var far := QuestBook.far(it, car) if not bool(it.get("future", false)) else ["", ""]
		if str(far[0]) != "":
			tag = _label(Lang.pick(str(far[0]), str(far[1])), T_SUB, MUTED)
			tag.name = "far"
	if tag != null:
		tag.add_theme_font_override("font", UiKit.font_for(600))
		tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(tag)
	return b


## Scrolls `sc` to show `c` once the layout has settled, if `c` is still in it then (a second fill,
## a pad press, frees the rows of the first). Two frames: a wrapped head line (First steps) is tall
## until the list has its width and pushes the rows down, so a scroll in the first frame went past
## them (the shots, 2026-11-17).
func _show_later(sc: ScrollContainer, c: Control) -> void:
	for i in 2:
		if not is_inside_tree():
			return
		await get_tree().process_frame
	if is_instance_valid(c) and not c.is_queued_for_deletion() and sc.is_ancestor_of(c):
		sc.ensure_control_visible(c)


## The NOW line: what runs, SHOW (the map looks at its target) and QUIT (tapped twice).
func _fill_now() -> void:
	for c in _now.get_children():
		_now.remove_child(c)
		c.queue_free()
	_now.visible = not now_entry.is_empty() and tab != "collection"  # K17-3: a late QUIT timer must not unhide it
	if not _now.visible:
		return
	var col := Access.tint(now_entry.get("colour", GOLD))
	var plate := _panel(UiKit.RAISED, col)
	if hub():
		plate.content_margin_top = 4.0 * pt  # low, so that all five groups stay in view under it
		plate.content_margin_bottom = 4.0 * pt
	_now.add_theme_stylebox_override("panel", plate)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", _px(8))
	_now.add_child(h)
	var name := _label(Lang.pick(str(now_entry["pl"]), str(now_entry["en"])), T_TITLE, CREAM)
	name.name = "now_name"
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name.clip_text = true
	name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(name)
	if now_entry.get("at", Vector2.INF) != Vector2.INF:
		var mw: Array = QuestBook.words("b_map")
		var show := _button(Lang.pick(str(mw[0]), str(mw[1])), false, col)
		show.name = "now_map"
		show.pressed.connect(func() -> void:
			if not _dragged():
				acted.emit("now", now_entry))
		h.add_child(show)
	if not quit_what.is_empty():
		var armed := _quit_armed > 0.0
		var w: Array = QuestBook.words("quit_sure") if armed else QuestBook.words("quit")
		var words := Lang.pick(str(w[0]), str(w[1]))
		if Gamepad.in_use():
			words = Gamepad.fmt("{y} " + words)
		var q := _button(words, armed, QUIT_COLOUR)
		q.name = "quit_quest"
		q.pressed.connect(_quit_tapped)
		h.add_child(q)


func _fill_detail() -> void:
	for c in _detail_box.get_children():
		_detail_box.remove_child(c)
		c.queue_free()
	for c in _buttons.get_children():
		_buttons.remove_child(c)
		c.queue_free()
	_detail_buttons.clear()
	var it := picked()
	var id := str(it.get("id", ""))
	if id != _filled_item:
		_filled_item = id
		_detail_scroll.scroll_vertical = 0
	if it.is_empty():
		var t := _tab_of(tab)
		var head: Array = t.get("head", QuestBook.words("empty")) if not t.is_empty() else QuestBook.words("empty")
		if str(head[1]) == "":
			head = QuestBook.words("empty")
		var none := _label(Lang.pick(str(head[0]), str(head[1])), T_TITLE, MUTED)
		none.name = "none"
		none.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_detail_box.add_child(none)
		return
	if bool(it.get("new", false)):
		seen.emit(str(it["id"]))
	var col := Access.tint(it["colour"])
	var head := HBoxContainer.new()
	head.name = "detail_head"
	head.add_theme_constant_override("separation", _px(10))
	_detail_box.add_child(head)
	var big := _icon(it, BIG_ICON)
	big.name = "big_icon"
	big.size_flags_vertical = Control.SIZE_SHRINK_BEGIN  # square beside a name of two lines
	head.add_child(big)
	var tv := VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.add_theme_constant_override("separation", _px(2))
	head.add_child(tv)
	if hub():
		# v3: the group's name in gold caps over the title (mock 4-zadania).
		var tt := _tab_of(tab)
		var kick := _label(Lang.pick(str(tt["title"][0]), str(tt["title"][1])).to_upper(), UiKit.T_LABEL, GOLD)
		kick.name = "kicker"
		kick.add_theme_font_override("font", UiKit.font_for(600))
		tv.add_child(kick)
	var title := _label(Lang.pick(str(it["title"][0]), str(it["title"][1])), 24.0 if hub() else T_BIG, CREAM)
	title.name = "title"
	if hub():
		title.add_theme_font_override("font", UiKit.font_for(600))
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tv.add_child(title)
	var sub := Lang.pick(str(it["sub"][0]), str(it["sub"][1]))
	if sub != "":
		# A distance never breaks between its number and its unit.
		var sl := _label(sub.replace(" m ", "\u00a0m\u00a0").replace(" km ", "\u00a0km\u00a0"), UiKit.T_META if hub() else T_SUB, MUTED if hub() else col.lightened(0.3))
		sl.name = "sub"
		sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tv.add_child(sl)
	var who := str(it.get("who", ""))
	# The people of a story chapter stand under its words, the caller first: their face is not said twice.
	if who != "" and it.get("cast", []).is_empty() and Portraits.has_face(who) and Portraits.face(who) != null:
		var face := Portraits.badge(FACE * pt)
		Portraits.set_badge(face, who, col)
		face.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		head.add_child(face)
	var about := Lang.pick(str(it["about"][0]), str(it["about"][1]))
	# What it is, who is in it, then the friend's own words: these are the longest and may wait under the fold.
	var people: Array = it.get("cast", [])
	var said := about.find("\n\n") if not people.is_empty() else -1
	_words("about", about.left(said) if said >= 0 else about)
	_cast(people, col)
	if said >= 0:
		_words("said", about.substr(said + 2))
	var facts: Array = it.get("facts", [])
	if not facts.is_empty() and hub() and not it.get("fact_rows", false):
		# v3: the facts as a row of chips (mock 4-zadania: "PALMA · 1,4 KM", "~6 MIN").
		var flow := HFlowContainer.new()
		flow.name = "facts"
		flow.add_theme_constant_override("h_separation", _px(8))
		flow.add_theme_constant_override("v_separation", _px(6))
		_detail_box.add_child(flow)
		for f: Array in facts:
			# What the line under the title already says is not said again.
			var v := " · ".join(Array(Lang.pick(str(f[1][0]), str(f[1][1])).split(" · ")).filter(
					func(part: String) -> bool: return not part in sub.split(" · ")))
			if v == "" or v == "?":
				continue
			var chip := _label(v.to_upper(), T_SUB, CREAM)
			chip.add_theme_font_override("font", UiKit.font_for(600))
			var cb := UiKit.box(Color.TRANSPARENT, UiKit.EDGE_STRONG, pt, UiKit.R_PILL, 1.0, 0.0)
			cb.content_margin_left = 12.0 * pt
			cb.content_margin_right = 12.0 * pt
			cb.content_margin_top = 6.0 * pt
			cb.content_margin_bottom = 6.0 * pt
			chip.add_theme_stylebox_override("normal", cb)
			flow.add_child(chip)
	elif not facts.is_empty():
		var grid := GridContainer.new()
		grid.name = "facts"
		grid.columns = 2
		grid.add_theme_constant_override("h_separation", _px(12))
		grid.add_theme_constant_override("v_separation", _px(3))
		_detail_box.add_child(grid)
		for f: Array in facts:
			grid.add_child(_label(Lang.pick(str(f[0][0]), str(f[0][1])), T_SUB, MUTED))
			var v := _label(Lang.pick(str(f[1][0]), str(f[1][1])), T_SUB, CREAM)
			v.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			grid.add_child(v)
	for b: Dictionary in it.get("buttons", []):
		var w: Array = b["words"]
		var btn := _button(Lang.pick(str(w[0]), str(w[1])), bool(b.get("gold", false)), col if not bool(b.get("gold", false)) else GOLD)
		btn.name = "b_" + str(b["key"])
		btn.pressed.connect(_act.bind(b))
		if hub():
			# v3: the buttons fill the sheet's foot, a full button tall, the gold one wider.
			btn.custom_minimum_size.y = UiKit.BUTTON_H * pt
			btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			btn.size_flags_stretch_ratio = 1.4 if bool(b.get("gold", false)) else 1.0
		_buttons.add_child(btn)
		_detail_buttons.append(btn)
	_buttons.visible = not _detail_buttons.is_empty()


## A paragraph of the detail (none for no words).
func _words(key: String, text: String) -> void:
	if text == "":
		return
	var l := _label(text, T_SUB + 1.0, CREAM)
	l.name = key
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_box.add_child(l)


## What goes on past the panel's edge fades into it, so a row cut in half reads as "there is more", not as a fault.
func _fade_scroll(sc: ScrollContainer) -> void:
	var ramp := Gradient.new()
	ramp.set_color(0, Color.WHITE)
	ramp.set_color(1, Color.TRANSPARENT)  # white at no alpha
	var fade := GradientTexture2D.new()
	fade.gradient = ramp
	fade.fill_to = Vector2(0, 1)
	fade.width = 4
	fade.height = _px(30)
	sc.scroll_hint_mode = ScrollContainer.SCROLL_HINT_MODE_ALL
	sc.add_theme_icon_override("scroll_hint_vertical", fade)
	sc.add_theme_color_override("scroll_hint_vertical_color", UiKit.RAISED)


## Who is in this story (`people`: characters.gd rows): each one's face, name and who they are to the player.
func _cast(people: Array, col: Color) -> void:
	for p: Dictionary in people:
		var row := HBoxContainer.new()
		row.name = "cast_" + str(p["face"])
		row.add_theme_constant_override("separation", _px(8))
		var who := Lang.pick(str(p["name"][0]), str(p["name"][1]))
		var face := Portraits.badge(CAST_FACE * pt)
		Portraits.set_badge(face, who, col)
		face.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(face)
		var texts := VBoxContainer.new()
		texts.add_theme_constant_override("separation", 0)
		texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		texts.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(texts)
		texts.add_child(_label(who, T_SUB, CREAM))
		var role := _label(Lang.pick(str(p["role"][0]), str(p["role"][1])), T_SUB, MUTED)
		role.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		texts.add_child(role)
		_detail_box.add_child(row)


## The screen's parts inside the safe area: the top row (‹ MAP and the tabs), the NOW line under it,
## then the list on the left and the detail on the right down to the safe area's bottom.
func _fit() -> void:
	if not _built or not visible:
		return
	var s := safe if safe.has_area() else Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size)
	var m := 8.0 * pt
	if hub():
		_fit_hub(s)
		return
	var top := s.position.y + m
	_back.size = Vector2(_back.get_combined_minimum_size().x, TAB_H * pt)
	_back.position = Vector2(s.position.x + m, top)
	var tabs_x := _back.position.x + _back.size.x + m
	_tab_scroll.position = Vector2(tabs_x, top)
	_tab_scroll.size = Vector2(maxf(0.0, s.end.x - m - tabs_x), TAB_H * pt + 2.0)
	var y := top + TAB_H * pt + m
	if _now.visible:
		_now.size = Vector2(s.size.x - 2.0 * m, 0.0)
		_now.reset_size()
		_now.size.x = s.size.x - 2.0 * m
		_now.position = Vector2(s.position.x + m, y)
		y += _now.size.y + m
	var lw := clampf(s.size.x * LIST_SHARE, LIST_MIN * pt, LIST_MAX * pt)
	var h := maxf(ROW_H * pt, s.end.y - m - y)
	_list_scroll.position = Vector2(s.position.x + m, y)
	_list_scroll.size = Vector2(lw, h)
	for c in _list.get_children():
		(c as Control).custom_minimum_size.x = lw - 2.0
	var dx := _list_scroll.position.x + lw + m
	_detail.position = Vector2(dx, y)
	_detail.size = Vector2(maxf(120.0 * pt, s.end.x - m - dx), h)
	var inner := _detail.size.x - 28.0 * pt
	for l: Label in [_detail_box.find_child("about", true, false), _detail_box.find_child("said", true, false), _detail_box.find_child("none", true, false)]:
		if l != null:
			l.custom_minimum_size.x = inner
	var title := _detail_box.find_child("title", true, false) as Label
	if title != null:
		title.custom_minimum_size.x = maxf(60.0 * pt, inner - (BIG_ICON + FACE + 24.0) * pt)
	var grid := _detail_box.find_child("facts", true, false) as GridContainer
	if grid != null:
		# The names' column as wide as its widest (wrapped at under half the detail), the values the rest.
		var kw := 0.0
		for i in range(0, grid.get_child_count(), 2):
			var k := grid.get_child(i) as Label
			k.autowrap_mode = TextServer.AUTOWRAP_OFF
			k.custom_minimum_size.x = 0.0
			kw = maxf(kw, k.get_combined_minimum_size().x)
		if kw > inner * 0.45:
			kw = inner * 0.45
			for i in range(0, grid.get_child_count(), 2):
				var k := grid.get_child(i) as Label
				k.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				k.custom_minimum_size.x = kw
		for i in range(1, grid.get_child_count(), 2):
			(grid.get_child(i) as Control).custom_minimum_size.x = maxf(60.0 * pt, inner - kw - 16.0 * pt)
	var hl := _list.find_child("head", false, false) as Label
	if hl != null:
		hl.custom_minimum_size.x = lw - 2.0


## Map hub v3: under the map's header, flush with the safe area: the grouped list left (mock 306 of
## 832 pt), the sheet right of it to the foot; or KOLEKCJA's page.
func _fit_hub(s: Rect2) -> void:
	var top := hub_top
	if tab == "collection" and not _grid.visible:
		# PT-83: an opened tile's sheet across the screen under the header.
		var face := StyleBoxEmpty.new()
		for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
			face.set_content_margin(side, 18.0 * pt)
		_detail.add_theme_stylebox_override("panel", face)
		var inner := s.size.x - 36.0 * pt - 12.0 * pt
		for l: Label in [_detail_box.find_child("about", true, false), _detail_box.find_child("said", true, false), _detail_box.find_child("none", true, false)]:
			if l != null:
				l.custom_minimum_size.x = inner
		var ttl := _detail_box.find_child("title", true, false) as Label
		if ttl != null:
			ttl.custom_minimum_size.x = maxf(60.0 * pt, inner - (BIG_ICON + FACE + 24.0) * pt)
		var fl := _detail_box.find_child("facts", true, false) as HFlowContainer
		if fl != null:
			fl.custom_minimum_size.x = inner
		_detail.position = Vector2(s.position.x, top + 6.0 * pt)
		_detail.size = Vector2(s.size.x, s.end.y - top - 6.0 * pt)
		_detail.queue_redraw()
		return
	if _grid.visible:
		_grid.fit(Rect2(s.position.x, top + 2.0 * pt, s.size.x, s.end.y - top - 2.0 * pt))
		return
	var y := top
	var small := s.size.x < 700.0 * pt
	var rw := float(RAIL_W[0 if small else 1]) * pt
	var lx := s.position.x + rw + HUB_GAP * pt
	var lw := clampf(s.size.x * (0.385 if small else 0.355), LIST_MIN * pt, 330.0 * pt)
	if _now.visible:
		# The NOW line over the list, its words clipped to the list's width (never into the sheet).
		var nn := _now.find_child("now_name", true, false) as Label
		if nn != null:
			nn.custom_minimum_size.x = 0.0
		# Across both columns (its SHOW and QUIT need the room), the list and the sheet under it.
		_now.size = Vector2(s.size.x, 0.0)
		_now.reset_size()
		_now.size.x = s.size.x
		_now.position = Vector2(s.position.x, y)
		y += _now.size.y + 6.0 * pt
	var top_y := y if _now.visible else top + 6.0 * pt
	_rail_scroll.position = Vector2(s.position.x, top_y)
	_rail_scroll.size = Vector2(rw, s.end.y - top_y)
	_rail.custom_minimum_size.x = rw
	_rail.add_theme_constant_override("separation", _px(3.0 if _now.visible else 6.0))
	_list_scroll.position = Vector2(lx, top_y)
	_list_scroll.size = Vector2(lw, s.end.y - top_y)
	for c in _list.get_children():
		(c as Control).custom_minimum_size.x = lw - 2.0
	var dx := lx + lw + HUB_GAP * pt
	var dw := s.end.x - dx
	var narrow := dw < SHEET_NARROW * pt
	# The words' widths and the margins first: a size under the old minimum is clamped up to it
	# (the first run had the sheet past the safe edge).
	var face := StyleBoxEmpty.new()
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		face.set_content_margin(side, 18.0 * pt)
	_detail.add_theme_stylebox_override("panel", face)
	var inner := dw - 36.0 * pt - 12.0 * pt  # the scroll bar's room too (it widened the sheet past the edge)
	for l: Label in [_detail_box.find_child("about", true, false), _detail_box.find_child("said", true, false), _detail_box.find_child("none", true, false)]:
		if l != null:
			l.custom_minimum_size.x = inner
	var title := _detail_box.find_child("title", true, false) as Label
	if title != null:
		title.custom_minimum_size.x = maxf(60.0 * pt, inner - ((0.0 if narrow else BIG_ICON) + FACE + 24.0) * pt)
	var big := _detail_box.find_child("big_icon", true, false) as Control
	if big != null:
		big.visible = not narrow
	if title != null:
		title.add_theme_font_size_override("font_size", _px(T_BIG if narrow else 24.0))
	# Two buttons side by side while their words fit, else one over the other.
	var need := 0.0
	var all := 0.0
	for b in _detail_buttons:
		b.clip_text = false
		need = maxf(need, b.get_minimum_size().x)
		all += b.get_minimum_size().x + 8.0 * pt
	var tight := need * 2.4 + 8.0 * pt > inner
	_buttons.vertical = _detail_buttons.size() > 1 and all > inner
	if tight and not _buttons.vertical:
		# Each as wide as its words ask, the row keeps the room for who is in this story over it.
		for b in _detail_buttons:
			b.size_flags_stretch_ratio = b.get_minimum_size().x
	var flow := _detail_box.find_child("facts", true, false) as HFlowContainer
	if flow != null:
		flow.custom_minimum_size.x = inner
		for chip: Label in flow.get_children():
			# A chip longer than the sheet ends in "…" instead of pushing the sheet past the edge.
			chip.custom_minimum_size.x = 0.0
			chip.clip_text = false
			chip.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING  # a trimmed label measures as nothing
			if chip.get_minimum_size().x > inner:
				chip.clip_text = true
				chip.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
				chip.custom_minimum_size.x = inner
	for b in _detail_buttons:
		b.clip_text = true
		b.custom_minimum_size.x = 0.0
	_detail.position = Vector2(dx, top_y)
	_detail.size = Vector2(dw, s.end.y - top_y)
	_detail.queue_redraw()


## For checks: the screen's parts in pixels.
func rects() -> Dictionary:
	if not _built or not visible:
		return {}
	var out := {"back": _back.get_global_rect(), "tabs": _tab_scroll.get_global_rect(), "list": _list_scroll.get_global_rect(),
			"detail": _detail.get_global_rect()}
	if hub():
		out.erase("back")
		out.erase("tabs")
		if _grid.visible:
			return {"grid": _grid.get_global_rect()}
		if tab == "collection":
			return {"detail": _detail.get_global_rect()}
		out["rail"] = _rail_scroll.get_global_rect()
	if _now.visible:
		out["now"] = _now.get_global_rect()
	for b in _detail_buttons:
		out[str(b.name)] = b.get_global_rect()
	return out


func _process(dt: float) -> void:
	if not visible or _quit_armed <= 0.0:
		return
	_quit_armed -= dt
	if _quit_armed <= 0.0:
		_fill_now()  # not tapped again: QUIT asks no more
		_fit()


# --- taps ----------------------------------------------------------------------------------------

func _tab_tapped(key: String) -> void:
	if _dragged() or key == tab:
		return
	_quit_armed = 0.0
	tab = key
	pick = -1
	print("quests: tab %s" % key)
	_fill()


func _row_tapped(i: int) -> void:
	if _dragged():
		return
	select(i)


## Picks item `i` of the tab shown (its detail on the right).
func select(i: int) -> void:
	var list := items()
	if list.is_empty():
		return
	pick = clampi(i, 0, list.size() - 1)
	print("quests: %s" % str(list[pick]["id"]))
	_fill()


func _act(b: Dictionary) -> void:
	if _dragged():
		return
	print("quests: %s on %s" % [str(b["key"]), str(picked().get("id", ""))])
	acted.emit(str(b["key"]), b["entry"])


func _quit_tapped() -> void:
	if _dragged():
		return
	if _quit_armed > 0.0:
		_quit_armed = 0.0
		print("quests: quit %s" % str(quit_what[1]))
		quit_quest.emit()
		return
	_quit_armed = QUIT_ARM
	_fill_now()
	_fit()


func _dragged() -> bool:
	return _drag_px > DRAG_PT * pt


## A touch from the full map while the screen is up: a drag on the list, the detail or the tabs
## scrolls it (the buttons under the finger get the tap themselves, unless it was a drag).
func touch(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if t.pressed:
			_drag_px = 0.0
			_drag_idx = -1
			for sc: ScrollContainer in [_list_scroll, _detail_scroll, _tab_scroll, _rail_scroll]:
				if sc.is_visible_in_tree() and sc.get_global_rect().has_point(t.position):
					_drag_idx = t.index
					_drag_scroll = sc
					break
		elif t.index == _drag_idx:
			_drag_idx = -1
	elif event is InputEventScreenDrag:
		var d := event as InputEventScreenDrag
		if d.index != _drag_idx or _drag_scroll == null:
			return
		if _drag_scroll == _tab_scroll:
			_drag_px += absf(d.relative.x)
			_drag_scroll.scroll_horizontal -= int(d.relative.x)
		else:
			_drag_px += absf(d.relative.y)
			_drag_scroll.scroll_vertical -= int(d.relative.y)


## A pad button while the screen is up; true when it was used.
func pad(button: int) -> bool:
	match button:
		JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER:
			# The hub's groups as they stand down the side, then KOLEKCJA.
			var list := _quest_tabs() + tabs.filter(func(t: Dictionary) -> bool: return str(t["key"]) == "collection") if hub() else tabs
			var i := 0
			for k in list.size():
				if str(list[k]["key"]) == tab:
					i = k
			i = wrapi(i + (1 if button == JOY_BUTTON_RIGHT_SHOULDER else -1), 0, maxi(1, list.size()))
			if not list.is_empty():
				tab = str(list[i]["key"])
				pick = -1
				coll_open = -1
				_quit_armed = 0.0  # a new tab asks nothing more of the QUIT before it
				_fill()
		JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_UP:
			if tab == "collection" and coll_open >= 0 and not items().is_empty():
				coll_open = wrapi(coll_open + (1 if button == JOY_BUTTON_DPAD_DOWN else -1), 0, items().size())
				_fill()
			elif hub() and not _shown.is_empty():
				var at := maxi(0, _shown.find(pick))
				select(_shown[wrapi(at + (1 if button == JOY_BUTTON_DPAD_DOWN else -1), 0, _shown.size())])
			elif not items().is_empty():
				select(wrapi(pick + (1 if button == JOY_BUTTON_DPAD_DOWN else -1), 0, items().size()))
		JOY_BUTTON_Y:
			if not _now.visible or quit_what.is_empty():
				return false
			_drag_px = 0.0
			_quit_tapped()
		JOY_BUTTON_A, JOY_BUTTON_X:
			if tab == "collection" and coll_open < 0 and button == JOY_BUTTON_A:
				# K17-2: the grid's tiles take a tap, not a button list: A opens the selected tile like the tap does.
				if pick >= 0 and pick < items().size():
					coll_open = pick
					_fill()
				return true
			var n := 0 if button == JOY_BUTTON_A else 1
			var bs: Array = picked().get("buttons", [])
			if n < bs.size():
				_drag_px = 0.0
				_act(bs[n])
		_:
			return false
	return true


# --- the parts -----------------------------------------------------------------------------------

func _panel(bg: Color, rim: Color) -> StyleBoxFlat:
	# The kit (docs/design/ui-kit.md): a plain panel with the thin edge; `rim` no longer paints a
	# rail (the icon's frame carries the kind's colour).
	return UiKit.box(bg, UiKit.EDGE if rim.a > 0.0 else rim, pt, UiKit.R_CARD, UiKit.EDGE_W, 12.0)


func _label(text: String, size: float, colour: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", _px(size))
	l.add_theme_color_override("font_color", colour)
	return l


## A button TAB_H tall: gold and filled (`strong`; a chosen `tab` is SELECTED), or dark with `rim` round it.
func _button(text: String, strong: bool, rim: Color, tab := false) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(TAB_H, TAB_H) * pt
	b.add_theme_font_size_override("font_size", _px(T_SUB + 1.0))
	# The kit's buttons: `strong` is the gold PRIMARY (a chosen tab, the main action), the quit
	# button DANGER, the rest SECONDARY; a tab with NEW in it keeps a red edge.
	# UI-F16: the quit button is DANGER armed or not; an armed quit never turns into the gold "press me".
	var kind := UiKit.Kind.DANGER if rim == QUIT_COLOUR else ((UiKit.Kind.SELECTED if tab else UiKit.Kind.PRIMARY) if strong else UiKit.Kind.SECONDARY)
	UiKit.style_button(b, kind, pt, T_SUB + 1.0)
	for st in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var sb := (b.get_theme_stylebox(st) as StyleBoxFlat).duplicate() as StyleBoxFlat
		sb.content_margin_left = 12.0 * pt
		sb.content_margin_right = 12.0 * pt
		if kind == UiKit.Kind.SECONDARY and rim == NEW_RED and st != "pressed" and st != "hover_pressed":
			sb.border_color = Access.tint(NEW_RED)
			sb.set_border_width_all(maxi(1, _px(1.0)))
		b.add_theme_stylebox_override(st, sb)
	return b


## One row: the icon, the name over its line, NEW or ✓ on the right; the picked one lit.
func _row(it: Dictionary, on: bool) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(LIST_MIN, ROW_H) * pt
	b.clip_contents = true
	# The kit's row (docs/design/ui-kit.md): raised, the picked one gold on every tab (was the
	# kind's colour, crimson on QUESTLINES and gold on FIRST STEPS).
	for st in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(st, UiKit.row(pt, on or st == "pressed", 0.0))
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 10.0 * pt
	h.offset_right = -8.0 * pt
	h.add_theme_constant_override("separation", _px(8))
	b.add_child(h)
	var ic := _icon(it, ROW_ICON)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(ic)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 0)
	h.add_child(v)
	var done := bool(it.get("done", false))
	var name := _label(Lang.pick(str(it["title"][0]), str(it["title"][1])), T_SUB + 2.0, MUTED if done else CREAM)
	name.clip_text = true
	name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS  # a long line ends in "…", not half a letter
	v.add_child(name)
	var sub := Lang.pick(str(it["sub"][0]), str(it["sub"][1]))
	if sub != "":
		var sl := _label(sub, T_SUB, MUTED)
		sl.clip_text = true
		sl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		v.add_child(sl)
	if bool(it.get("new", false)):
		var nw: Array = QuestBook.words("new")
		var tag := _label(Lang.pick(str(nw[0]), str(nw[1])), T_SUB, NEW_RED)
		tag.name = "new"
		if hub_top > 0.0:
			# v3: a red pill (mock 4-zadania), dark words on it (5.6:1, review 25).
			tag.add_theme_color_override("font_color", UiKit.ON_ALERT)
			tag.add_theme_font_override("font", UiKit.font_for(600))
			var pill := UiKit.box(NEW_RED, NEW_RED, pt, UiKit.R_PILL, 0.0, 0.0)
			pill.content_margin_left = 8.0 * pt
			pill.content_margin_right = 8.0 * pt
			pill.content_margin_top = 1.0 * pt
			pill.content_margin_bottom = 1.0 * pt
			tag.add_theme_stylebox_override("normal", pill)
		tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(tag)
	elif done:
		var tick := _label("✓", T_TITLE, GOLD)
		tick.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(tick)
	if done or bool(it.get("locked", false)):
		b.modulate = Color(1, 1, 1, 0.75)
	return b


## The mode mark on an icon tile: its radius as a part of the tile's side.
const MODE_MARK := 0.27


## An item's icon `size` pt square: its picture (quest_book.gd `icon`) in a rounded frame of its
## colour, or, without one, a disc of its colour with the name's first letter.
func _icon(it: Dictionary, size: float) -> Control:
	return icon_tile(str(it.get("icon", "")), it["colour"], Lang.pick(str(it["title"][0]), str(it["title"][1])), size * pt,
			str(it.get("mode", "")))


## An item's icon as the screen draws it, `px` pixels square: a rounded light frame in `colour`
## with the picture (QuestBook `icon`), or the colour's disc with `name`'s first letter when the
## picture is missing. Static: the beta card's tiles use the same look (first10.gd).
static func icon_tile(key: String, colour: Color, name: String, px: float, mode := "") -> Control:
	var c := Control.new()
	c.name = "icon"
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.custom_minimum_size = Vector2.ONE * px
	c.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var tex := QuestBook.icon(key)
	var col := Access.tint(colour)
	var letter := Portraits.initial(name)
	c.draw.connect(func() -> void:
		var r := Rect2(Vector2.ZERO, c.size)
		var sb := StyleBoxFlat.new()
		sb.bg_color = INK
		sb.set_corner_radius_all(roundi(c.size.x * 0.22))
		sb.border_color = col
		sb.set_border_width_all(maxi(1, roundi(c.size.x / 22.0)))
		c.draw_style_box(sb, r)
		if tex != null:
			var inset := c.size.x * 0.08
			c.draw_texture_rect(tex, r.grow(-inset), false)
		else:
			Portraits.paint(c, c.size * 0.5, c.size.x * 0.34, null, letter, col, 1.0)
		var br := c.size.x * MODE_MARK
		MapIcons.paint_mode(MapIcons.CanvasTris.new(c), mode, c.size - Vector2.ONE * br * 0.92, br))
	return c
