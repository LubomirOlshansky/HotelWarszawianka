extends Control
## The phone (F 2026-11-26, "the phone with jobs"; F 2026-11-27: "it should look like the phone, compact
## like the call, with minimum information, four buttons in a landscape view; QUESTS opens the big
## screen; ŁUBER and the food app open inside it, looking for…, and you take or not; ŁUBER with the
## passenger's photo and rating"; then "like the incoming call, compact on the right, all inside the phone"). A portrait handset on the right, like the call card's frame, over a dimmed city, the game paused under it
## (phone.gd holds PauseReasons.PHONE).
##
## Home: the STORY ticket, other destinations, and four v3 app tiles in one row. An app that offers (ŁUBER, GŁODNO) goes to
## a searching screen for SEARCH_S seconds, then phone.gd answers with an offer (`show_offer`: the
## face, the words, TAKE / SKIP) or nothing (`show_none`). This script only draws and hands presses
## back: `app_pressed(key)`, `home_pressed`, `searched(key)`, `offer_taken(key)`, `offer_skipped(key)`, `closed`.
## Sized in points like the rest of the HUD (`pt`), every control at least 44 pt. The look is
## ui_kit.gd's (docs/design/ui-kit.md); the faces are portraits.gd's.

signal app_pressed(key: String)
signal searched(key: String)
signal home_pressed
signal offer_taken(key: String)
signal offer_skipped(key: String)
signal closed
signal home_layout_changed
signal home_tick
## A ticket's action and the exact activity and chapter for a missed call.
signal next_pressed(kind: String, id: String)
signal missed_pressed(tag: String, chapter: String)
## The row of lines nobody could read while driving (hud.gd `_open_history`).
signal messages_pressed

const Feedback := preload("res://scripts/feedback.gd")
const Gamepad := preload("res://scripts/gamepad.gd")
const Access := preload("res://scripts/access.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const Rules := preload("res://scripts/phone_rules.gd")
const Lang := preload("res://scripts/lang.gd")
const Portraits := preload("res://scripts/portraits.gd")

## Screens v3 (F 14 Dec, mock 3-telefon): a bigger handset in the middle of the screen.
const PHONE_W := 316.0  # five apps in a row with ZADANIA whole (check_phone_hub.gd)
const PHONE_LARGE_W := 344.0
const PHONE_H := 404.0
const TILE_H := 64.0
## The tiles' height when CO TERAZ? rows stand above them (the phone keeps its height).
const TILE_H_ROWS := 64.0
const ROW_H := 44.0
## A handset this much shorter than PHONE_H uses closer rows and a compact offer header.
const SHORT_BY := 30.0
## The story SMS on the home: at most this many lines, so the whole phone fits one screen.
const SMS_LINES := 3
## The generated app icons, one per app key (a missing file falls back to the drawn glyph).
const ICON_DIR := "res://art/phone_icons/%s.png"

var pt := 1.0
var safe := Rect2()
## The game's clock for the status line (main.gd: {"hour": float}); the device's when unset.
var local_clock: Callable
## How many such lines there are, and a panel over the phone that Back closes first (true: it did).
var unread: Callable
var over: Callable

var _frame: PanelContainer
var _body: VBoxContainer
var _scroll: ScrollContainer
var _head: HBoxContainer
## The app on screen ("" home): the search timer only answers while it is still the one asked.
## Opened at least once this run (hud.gd `phone_was_opened`).
var opened := false
var _app := ""
var _search_id := 0
var _home_model := {}
var _home_tick_left := 0.0
var _feedback: Feedback
## The tiles' height now (TILE_H, or TILE_H_ROWS under CO TERAZ?'s rows).
var _tile_h := TILE_H


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	set_anchors_preset(Control.PRESET_TOP_LEFT)


func _ready() -> void:
	get_viewport().gui_focus_changed.connect(_keep_feedback_focus)


## Shows the phone, on its home, for `model` (phone_rules.gd `model`).
func open(model: Dictionary) -> void:
	opened = true
	position = Vector2.ZERO
	size = get_viewport_rect().size
	if get_node_or_null("Scrim") == null:
		var scrim := ColorRect.new()
		scrim.name = "Scrim"
		scrim.color = UiKit.SCRIM
		scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(scrim)
		scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ensure_frame()
	visible = true
	show_home(model)


func _process(delta: float) -> void:
	if not visible:
		return
	# A Control under a CanvasLayer has no parent to anchor to.
	var vp := get_viewport_rect().size
	if size != vp:
		size = vp
		if _app == "":
			show_home(_home_model)
		else:
			_place()
	if _app == "":
		_home_tick_left -= delta
		if _home_tick_left <= 0.0:
			_home_tick_left = 0.25
			home_tick.emit()


func resize_safe(area: Rect2) -> void:
	if safe == area:
		return
	safe = area
	if _feedback != null:
		_feedback.safe = safe
	if not visible:
		return
	size = get_viewport_rect().size
	if _app == "":
		show_home(_home_model)
	else:
		_place()


## The home again with the same facts (its count of unread lines changed).
func refresh_home() -> void:
	if visible and _app == "":
		show_home(_home_model)


func close() -> void:
	if not visible:
		return
	visible = false
	if _feedback_open():
		_feedback.close()
	_app = ""
	_search_id += 1
	closed.emit()


func back() -> void:
	if not visible:
		return
	if _feedback_open():
		_feedback.close()
	elif over.is_valid() and bool(over.call()):
		pass
	elif _app == "":
		close()
	else:
		home_pressed.emit()


func _feedback_open() -> bool:
	return _feedback != null and _feedback.visible


func open_feedback(where: String) -> void:
	if _feedback == null:
		_feedback = Feedback.new()
		_feedback.name = "FeedbackCard"
		_feedback.visible = false
		add_child(_feedback)
		_feedback.closed.connect(_feedback_closed)
	_frame.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
	Gamepad.drop_focus(_frame)
	_feedback.pt = pt
	_feedback.safe = safe
	_feedback.where = where
	_feedback.open()


func _keep_feedback_focus(focused: Control) -> void:
	if _feedback_open() and (focused == null or not _feedback.is_ancestor_of(focused)):
		var close_button := _feedback.find_child("close", true, false) as Button
		close_button.grab_focus()


func _feedback_closed() -> void:
	_frame.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_INHERITED
	if visible and _app == "":
		_focus_pad("app_cotam")
		home_layout_changed.emit()


func shows_trip() -> bool:
	return visible and _app == "" and not _feedback_open() and _home_model.get("next", {}).get("kind") == "trip" \
			and _body.has_node("next_ticket")


func is_open() -> bool:
	return visible


## The app on screen ("" for the home).
func app() -> String:
	return _app


func _gui_input(event: InputEvent) -> void:
	# The handset and its buttons take their own presses, so a press that reaches this root is on the
	# dim outside it: it closes the phone.
	var tap := event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed
	var click := event is InputEventMouseButton and (event as InputEventMouseButton).pressed \
			and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT
	if tap or click:
		close()
		accept_event()


## Astra bug hunt 2026-12-07 C09: the phone owns Back while the driving tree is paused.
func _input(event: InputEvent) -> void:
	if not visible:
		return
	var key := event as InputEventKey
	if Gamepad.closes(event) or event.is_action_pressed("ui_cancel") or (key != null
			and key.pressed and not key.echo and (key.keycode == KEY_ESCAPE or key.physical_keycode == KEY_ESCAPE)):
		Gamepad.note(event)
		get_viewport().set_input_as_handled()
		back()
	elif _feedback_open() and event is InputEventJoypadButton and event.is_pressed():
		Gamepad.note(event)
		_keep_feedback_focus(get_viewport().gui_get_focus_owner())


func _unhandled_input(event: InputEvent) -> void:
	if not visible or not (event is InputEventJoypadButton and event.is_pressed()):
		return
	if _feedback_open():
		get_viewport().set_input_as_handled()
		return
	Gamepad.note(event)
	var focused := get_viewport().gui_get_focus_owner()
	if focused == null or not _body.is_ancestor_of(focused):
		_focus_pad()


# --- the screens ---------------------------------------------------------------------------------

func show_home(model: Dictionary) -> void:
	var focused := get_viewport().gui_get_focus_owner()
	var focus_name := str(focused.name) if focused != null and _body.is_ancestor_of(focused) else ""
	_home_model = model
	_app = ""
	_search_id += 1
	_clear()
	# Keep the same wrapping width while trying each one-page layout.
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_status_strip()
	var short := _frame_size().y < (PHONE_H - SHORT_BY) * pt
	_body.add_theme_constant_override("separation", UiKit.px(5.0 if short else 7.0, pt))
	# STORY stays above active work, the route ticket and the remaining v3 home controls. F 18 Dec (one
	# page, no scroll): the title sits in the status row, between the clock and the signal.
	var head := _label(model.get("title", ["", ""]), "title")
	head.name = "title"
	head.add_theme_font_override("font", UiKit.title_font())
	head.add_theme_color_override("font_color", UiKit.INK)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var strip := _body.get_node("status")
	strip.add_child(head)
	strip.move_child(head, 1)
	var story: Dictionary = model.get("story", {})
	var nx: Dictionary = model.get("next", {})
	var rows := 0
	if not story.is_empty():
		_story_ticket(story)
		rows += 1
	var active: Array = model.get("active", [])
	if not active.is_empty():
		var work := VBoxContainer.new()
		work.add_theme_constant_override("separation", UiKit.px(4.0, pt))
		var route := _button("active_route", Rules.words("story_route"), UiKit.Kind.SECONDARY, 0.0)
		route.pressed.connect(func() -> void: next_pressed.emit("active", ""))
		work.add_child(_wrap(active, "body"))
		work.add_child(route)
		_body.add_child(work)
		rows += 1
	if not nx.is_empty():
		_next_ticket(nx, short)
		rows += 1
	var misses: Array = model.get("missed", [])
	for e: Dictionary in misses:
		var tag := str(e["tag"])
		var b := _missed_row("missed_" + tag, e)
		b.pressed.connect(func() -> void: missed_pressed.emit(tag, str(e.get("story", ""))))
		rows += 1
	var lines := int(unread.call()) if unread.is_valid() else 0
	if lines > 0:
		var words := Rules.words("messages_missed")
		var b := _button("unread", ["%s · %d" % [words[0], lines], "%s · %d" % [words[1], lines]], UiKit.Kind.SECONDARY)
		b.pressed.connect(func() -> void: messages_pressed.emit())
		_body.add_child(b)
		rows += 1
	_tile_h = TILE_H_ROWS if rows > 0 else TILE_H
	var tiles := GridContainer.new()
	tiles.name = "tiles"
	tiles.columns = maxi((model.get("apps", []) as Array).size(), 1)  # screens v3: the apps in one row
	tiles.add_theme_constant_override("h_separation", UiKit.px(4.0, pt))
	tiles.add_theme_constant_override("v_separation", UiKit.px(7.0, pt))
	for a: Dictionary in model.get("apps", []):
		tiles.add_child(_tile(a))
	_body.add_child(tiles)
	_home_bar(false)
	_fit_home(tiles, model.get("apps", []), misses)
	_tile_neighbours(tiles)
	if not _feedback_open() and (Gamepad.in_use() or focus_name != ""):
		_focus_pad(focus_name)  # after the fit: it makes the tiles again
	home_layout_changed.emit()


## The D-pad walks the app tiles along their row (C09): left and right are the tile beside, never
## the wide home bar under the row, which the nearest-edge search can pick on a compact home.
func _tile_neighbours(tiles: GridContainer) -> void:
	var row := tiles.get_children()
	for i in row.size():
		var t := row[i] as Control
		var col := i % tiles.columns
		if col > 0:
			t.focus_neighbor_left = t.get_path_to(row[i - 1])
		if col + 1 < tiles.columns and i + 1 < row.size():
			t.focus_neighbor_right = t.get_path_to(row[i + 1])


## How far the home's content is taller than the handset's inside (> 0: it would need a scroll).
func _over() -> float:
	UiKit.layout_now(_frame)  # wrapped lines (story SMS) measure at their real width, not a stale one
	var bezel := _frame.get_theme_stylebox("panel").get_minimum_size().y
	return _body.get_combined_minimum_size().y + bezel - _frame_size().y


## F 18 Dec: the home is one page, never a scroll. When the rows (story, trip, missed calls) leave no
## room, in this order: the app tiles get lower (never under 44 pt; Codex review of the one offer PR 5),
## the story SMS keeps two lines, the home bar goes (a tap outside, the phone button or Back puts
## the phone away as well), another friend's missed call folds into a named callback in the status
## row (in the title's place), the SMS keeps one line, the unread messages fold into the title's place
## if it is still free, and last the next suggestion goes (ZADANIA
## stays on its tile; work under way never gives way). Recheck the SMS and bar before growing tiles
## into the room freed by a later step.
func _fit_home(tiles: GridContainer, apps: Array, misses: Array) -> void:
	var lines := ceili(apps.size() / float(tiles.columns))
	if lines == 0:
		return
	var top := _tile_h
	_tile_rows(tiles, apps, minf(top, _tile_h - _over() / pt / lines))
	var sms := _body.find_child("story_sms", true, false) as Label
	if _over() > 0.0 and sms != null:
		sms.max_lines_visible = 2
	var bar: Node
	if _over() > 0.0:
		bar = _body.get_node("close")
		_body.remove_child(bar)
	var missed := _body.find_children("missed_*", "Button", false, false)
	if _over() > 0.0 and not missed.is_empty():
		_missed_chip(missed[0] as Button, misses[0])
	if _over() > 0.0 and sms != null:
		sms.max_lines_visible = 1
	var unread_row := _body.get_node_or_null("unread") as Button
	if _over() > 0.0 and unread_row != null and _body.get_node("status").has_node("title"):
		unread_row = _unread_chip(unread_row)
	var nx := _body.get_node_or_null("next_ticket")
	if _over() > 0.0 and nx != null:
		_body.remove_child(nx)
		nx.queue_free()
	if _over() > 0.0 and unread_row != null:
		unread_row.get_parent().remove_child(unread_row)
		unread_row.queue_free()
	_restore_sms_lines(sms, 2)
	if bar != null:
		_body.add_child(bar)
		if _over() > 0.0:
			_body.remove_child(bar)
			bar.queue_free()
	_restore_sms_lines(sms, SMS_LINES)
	_tile_rows(tiles, apps, minf(top, _tile_h - _over() / pt / lines))


func _restore_sms_lines(sms: Label, lines: int) -> void:
	if sms == null or sms.max_lines_visible >= lines:
		return
	var previous := sms.max_lines_visible
	sms.max_lines_visible = lines
	if _over() > 0.0:
		sms.max_lines_visible = previous


## Makes the app tiles again at `h` points tall, never under 44 pt (no-op if unchanged).
func _tile_rows(tiles: GridContainer, apps: Array, h: float) -> void:
	h = maxf(floorf(h), 44.0)
	if is_equal_approx(h, _tile_h):
		return
	_tile_h = h
	for c in tiles.get_children():
		tiles.remove_child(c)
		c.queue_free()
	for a: Dictionary in apps:
		tiles.add_child(_tile(a))
	_place()


## The searching screen of app `key`: "looking for…" with moving dots, then `searched(key)`.
func show_search(key: String, title: Array, colour: Color) -> void:
	_app = key
	_search_id += 1
	var mine := _search_id
	_clear()
	_status_strip()
	_header(title, colour)
	var l := _label(Rules.words("searching"), "title")
	l.name = "searching"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.size_flags_vertical = Control.SIZE_EXPAND_FILL
	l.add_theme_color_override("font_color", colour)
	_body.add_child(l)
	_home_bar()
	await get_tree().create_timer(Rules.SEARCH_S, true, false, true).timeout
	if mine == _search_id and visible:
		searched.emit(key)


## An offer on app `key`'s screen: offer {"who" (the face, "" none), "title", "body" ([pl, en]),
## "stars" (their rating, -1 none)}.
func show_offer(key: String, title: Array, offer: Dictionary, colour: Color) -> void:
	_app = key
	_search_id += 1
	_clear()
	var compact := _frame_size().y < (PHONE_H - SHORT_BY) * pt
	if not compact:
		_status_strip()
	_header(title, colour)
	var col := VBoxContainer.new()
	col.name = "offer"
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", UiKit.px(UiKit.GAP, pt))
	var summary: BoxContainer = col
	if compact:
		summary = HBoxContainer.new()
		summary.alignment = BoxContainer.ALIGNMENT_CENTER
		summary.add_theme_constant_override("separation", UiKit.px(UiKit.GAP, pt))
		col.add_child(summary)
	var who := str(offer.get("who", ""))
	if who != "":
		var face := Portraits.badge((48.0 if compact else 72.0) * pt)
		face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		face.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		Portraits.set_badge(face, who, colour)
		summary.add_child(face)
	var heading: Array = offer["title"]
	var t := _label([str(heading[0]).trim_prefix(str(title[0]) + " · "),
			str(heading[1]).trim_prefix(str(title[1]) + " · ")], "body", UiKit.T_META)
	t.name = "offer_title"
	t.add_theme_color_override("font_color", colour)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if compact and who != "" else HORIZONTAL_ALIGNMENT_CENTER
	t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary.add_child(t)
	var b := _label(offer["body"], "body")
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.custom_minimum_size.x = 150.0 * pt
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# A long line scrolls inside its own box, so the buttons and the bar never leave the frame.
	var sc := ScrollContainer.new()
	sc.name = "offer_body"
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.custom_minimum_size.y = 40.0 * pt
	sc.add_child(b)
	col.add_child(sc)
	_body.add_child(col)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", UiKit.px(UiKit.GAP, pt))
	var skip := _button("skip", Rules.words("b_skip"), UiKit.Kind.SECONDARY, 60.0)
	skip.pressed.connect(func() -> void: offer_skipped.emit(key))
	var take := _button("take", Rules.words("b_take"), UiKit.Kind.PRIMARY, 60.0)
	take.pressed.connect(func() -> void: offer_taken.emit(key))
	buttons.add_child(skip)
	buttons.add_child(take)
	_body.add_child(buttons)
	_home_bar()


## Nothing on offer on app `key`'s screen.
func show_none(key: String, title: Array, colour: Color) -> void:
	_app = key
	_search_id += 1
	_clear()
	_status_strip()
	_header(title, colour)
	var l := _label(Rules.words("none_" + key), "body")
	l.name = "none"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body.add_child(l)
	_home_bar()


# --- the parts -----------------------------------------------------------------------------------

func _ensure_frame() -> void:
	if _frame != null:
		return
	_frame = PanelContainer.new()
	_frame.name = "Handset"
	var bezel := UiKit.box(UiKit.CARD_SOLID, UiKit.EDGE_STRONG, pt, 30.0, 2.0, 12.0)
	bezel.shadow_color = Color.BLACK
	bezel.shadow_size = roundi(5.0 * pt)
	bezel.content_margin_top = 12.0 * pt
	bezel.content_margin_bottom = 8.0 * pt
	_frame.add_theme_stylebox_override("panel", bezel)
	add_child(_frame)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	_frame.add_child(_scroll)
	_body = VBoxContainer.new()
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", UiKit.px(8.0, pt))
	_scroll.add_child(_body)
	_place()


func _place() -> void:
	if _frame == null:
		return
	var area := safe if safe.size.x > 0.0 else Rect2(Vector2.ZERO, get_viewport_rect().size)
	_frame.size = _frame_size()
	_frame.position = Vector2(area.position.x + (area.size.x - _frame.size.x) * 0.5, area.position.y + (area.size.y - _frame.size.y) * 0.5)


## The handset gets more width for large text and stays inside the safe area.
func _frame_size() -> Vector2:
	var area := safe if safe.size.x > 0.0 else Rect2(Vector2.ZERO, get_viewport_rect().size)
	var width := PHONE_LARGE_W if Access.text_scale > 1.0 else PHONE_W
	return Vector2(minf(width * pt, area.size.x - 24.0 * pt), minf(PHONE_H * pt, area.size.y - 16.0 * pt))


func _clear() -> void:
	_place()
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_scroll.scroll_vertical = 0
	_body.add_theme_constant_override("separation", UiKit.px(8.0, pt))
	for c in _body.get_children():
		_body.remove_child(c)
		c.queue_free()


## The phone's status line: the clock on the left, "5G" and a battery on the right (a look, no buttons).
func _status_strip() -> void:
	var row := HBoxContainer.new()
	row.name = "status"
	var clock := _label([_clock_text(), _clock_text()], "sub")
	clock.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(clock)
	var net := _label(["5G", "5G"], "sub")
	row.add_child(net)
	var bat := Control.new()
	bat.custom_minimum_size = Vector2(22.0, 12.0) * pt
	bat.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bat.draw.connect(func() -> void:
		var r := Rect2(Vector2.ZERO, bat.size - Vector2(3.0 * pt, 0.0))
		bat.draw_rect(r, UiKit.FAINT, false, 1.5 * pt)
		bat.draw_rect(r.grow(-3.0 * pt), UiKit.FAINT)
		bat.draw_rect(Rect2(r.end.x, bat.size.y * 0.3, 3.0 * pt, bat.size.y * 0.4), UiKit.FAINT))
	row.add_child(bat)
	_body.add_child(row)


## An app's header: BACK to the home and the app's name in its colour.
func _header(title: Array, colour: Color, back_words := []) -> void:
	_head = HBoxContainer.new()
	_head.name = "head"
	_head.add_theme_constant_override("separation", UiKit.px(UiKit.GAP, pt))
	var bk := _button("back", Rules.words("b_back") if back_words.is_empty() else back_words, UiKit.Kind.SECONDARY, 0.0)
	bk.pressed.connect(func() -> void: home_pressed.emit())
	_head.add_child(bk)
	var t := _label(title, "title")
	t.add_theme_color_override("font_color", colour)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_head.add_child(t)
	_body.add_child(_head)


## The home bar along the bottom (a 44 pt button, drawn as the phone's grey bar): puts the phone away.
func _home_bar(focus := true) -> void:
	var x := Button.new()
	x.name = "close"
	x.focus_mode = Control.FOCUS_NONE
	x.custom_minimum_size = Vector2(0.0, UiKit.TOUCH * pt)
	UiKit.style_button(x, UiKit.Kind.SECONDARY, pt)
	x.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	x.pressed.connect(close)
	x.draw.connect(func() -> void:
		var w := x.size.x * 0.4
		x.draw_rect(Rect2((x.size.x - w) * 0.5, x.size.y * 0.5 - 2.0 * pt, w, 4.0 * pt), UiKit.FAINT))
	_body.add_child(x)
	if focus and Gamepad.in_use():
		_focus_pad()


## Start on the first enabled control on every screen so the D-pad has a focus target.
func _focus_pad(preferred := "") -> void:
	if _feedback_open():
		return
	Gamepad.focus_all(_body, pt)
	if preferred != "":
		var button := _body.find_child(preferred, true, false) as Button
		if button != null and not button.disabled:
			button.grab_focus()
			return
	for child: Node in _body.find_children("*", "Button", true, false):
		var button := child as Button
		if not button.disabled:
			button.grab_focus()
			break


func _button(name_: String, words: Array, kind: int, min_w := 120.0) -> Button:
	var b := Button.new()
	b.name = name_
	b.text = _pick(words)
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL if min_w > 0.0 else Control.SIZE_SHRINK_BEGIN
	b.custom_minimum_size = Vector2(maxf(min_w, UiKit.HIT_MIN) * pt, UiKit.HIT_MIN * pt)
	UiKit.style_button(b, kind, pt, UiKit.T_META * Access.text_scale)
	return b


## One CO TERAZ? row: a 44 pt button with its title in `colour` and a faint line under it.
func _row(name_: String, title: Array, sub: Array, colour: Color) -> Button:
	var b := Button.new()
	b.name = name_
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, ROW_H * pt)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UiKit.style_button(b, UiKit.Kind.SECONDARY, pt)
	var words := VBoxContainer.new()
	words.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.add_theme_constant_override("separation", 0)
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t := _label(title, "body")
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_color_override("font_color", colour)
	t.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	words.add_child(t)
	var s := _label(sub, "faint")
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	words.add_child(s)
	b.custom_minimum_size.y = maxf(b.custom_minimum_size.y, t.get_line_height() + s.get_line_height())
	b.add_child(words)
	_body.add_child(b)
	return b


func _story_panel(name_: String, vertical_pad := 8.0) -> VBoxContainer:
	var ticket := PanelContainer.new()
	ticket.name = name_
	var pad := StyleBoxEmpty.new()
	pad.content_margin_left = 12.0 * pt
	pad.content_margin_right = 12.0 * pt
	pad.content_margin_top = vertical_pad * pt
	pad.content_margin_bottom = vertical_pad * pt
	ticket.add_theme_stylebox_override("panel", pad)
	ticket.draw.connect(func() -> void: UiKit.draw_ticket_v3(ticket, ticket.size, pt, true, UiKit.RAISED))
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", UiKit.px(4.0, pt))
	ticket.add_child(stack)
	_body.add_child(ticket)
	return stack


## The story's ticket on one screen with the rest of the phone (F 18 Dec: no scroll): the face beside
## the kicker and the chapter's name on one line each, the SMS in at most three lines, and CALL beside
## CHAPTERS in one row. The blocker reason replaces CALL.
func _story_ticket(story: Dictionary) -> void:
	var stack := _story_panel("story_ticket", 6.0)
	var byline := HBoxContainer.new()
	byline.add_theme_constant_override("separation", UiKit.px(8.0, pt))
	byline.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_child(byline)
	var who := str(story.get("face", ""))
	if who != "" and Portraits.face(who) != null:
		var face := Portraits.badge(32.0 * pt)
		Portraits.set_badge(face, who, UiKit.GOLD)
		face.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		byline.add_child(face)
	var names := VBoxContainer.new()
	names.add_theme_constant_override("separation", 0)
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.mouse_filter = Control.MOUSE_FILTER_IGNORE
	byline.add_child(names)
	var kicker := HBoxContainer.new()
	kicker.add_theme_constant_override("separation", UiKit.px(UiKit.GAP, pt))
	kicker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	names.add_child(kicker)
	var heading := _line(story.head, "label")
	heading.add_theme_color_override("font_color", UiKit.GOLD)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kicker.add_child(heading)
	# Kebabulo plan E: the chapter's own missed call is a mark on the kicker, not a line of its own.
	if story.get("missed", false):
		var miss := _line(Rules.words("story_missed"), "label")
		miss.name = "story_missed"
		miss.add_theme_color_override("font_color", UiKit.ALERT)
		miss.size_flags_horizontal = Control.SIZE_SHRINK_END
		miss.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
		miss.clip_text = false  # _line clips to a zero minimum width; the mark keeps its words
		kicker.add_child(miss)
	names.add_child(_line(story.title, "body"))
	var body: Array = story.get("text", [])
	if not body.is_empty():
		var sms := _wrap(body, "body")
		sms.name = "story_sms"
		sms.max_lines_visible = SMS_LINES
		sms.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		stack.add_child(sms)
	var action := str(story.action)
	if action == "blocked":
		stack.add_child(_wrap(story.reason, "body"))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", UiKit.px(UiKit.GAP, pt))
	stack.add_child(row)
	if action != "blocked" and action != "complete":
		var go := _button("story_action", Rules.words("story_" + action), UiKit.Kind.PRIMARY, 0.0)
		go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		go.size_flags_stretch_ratio = 1.3
		go.pressed.connect(func() -> void: next_pressed.emit("story", str(story.id)))
		row.add_child(go)
	var chapters := _button("story_chapters", Rules.words("story_look" if action == "complete" else "story_chapters"),
			UiKit.Kind.PRIMARY if action == "complete" else UiKit.Kind.SECONDARY, 0.0)
	chapters.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chapters.pressed.connect(func() -> void: next_pressed.emit("chapters", ""))
	row.add_child(chapters)
	if int(story.get("skip_attempt", -1)) >= 0:
		var skip := _button("story_skip", Rules.words("story_skip_trouble"), UiKit.Kind.SECONDARY, 0.0)
		skip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		skip.pressed.connect(func() -> void: next_pressed.emit("skip_open", str(story.id)))
		stack.add_child(skip)


## One line, cut with "…" when it is longer than the ticket.
func _line(words: Array, role: String) -> Label:
	var l := _label(words, role)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.clip_text = true
	return l


func show_chapters(rows: Array[Dictionary]) -> void:
	_app = "chapters"
	_clear()
	_status_strip()
	_header(Rules.words("story_chapters"), UiKit.GOLD, Rules.words("story_back"))
	var current: Array = []
	for row: Dictionary in rows:
		var id := str(row.id)
		var label := ["%s · %s" % [row.friend[0], row.title[0]], "%s · %s" % [row.friend[1], row.title[1]]]
		var state := Rules.words("story_current")
		if row.next:
			current = row.friend
		elif not row.cleared and not current.is_empty():
			var prerequisite := Rules.words("story_prerequisite")
			state = [prerequisite[0] % current[0], prerequisite[1] % current[1]]
		if row.skipped:
			state = Rules.words("story_skipped_replay")
		elif row.done:
			var medal := Rules.words("story_gold" if row.gold else "story_silver")
			var replay := Rules.words("story_medal_replay")
			state = [replay[0] % medal[0], replay[1] % medal[1]]
		var b := _row("replay_" + id, label, state, UiKit.GOLD if row.next else UiKit.INK)
		b.disabled = not row.playable
		b.pressed.connect(func() -> void: next_pressed.emit("replay", id))
	_home_bar()


func show_skip_confirmation(id: String, is_opening: bool, blocked := false) -> void:
	_app = "skip"
	_clear()
	_status_strip()
	_header(Rules.words("story_chapters"), UiKit.GOLD)
	var stack := _story_panel("skip_confirmation")
	stack.add_child(_wrap(Rules.words("story_skip_confirm"), "body"))
	if is_opening:
		stack.add_child(_wrap(Rules.words("story_skip_unlock"), "body"))
	if blocked:
		stack.add_child(_wrap(Rules.words("story_skip_blocked"), "body"))
	var back := _button("skip_back", Rules.words("story_skip_back"), UiKit.Kind.SECONDARY, 0.0)
	back.pressed.connect(func() -> void: home_pressed.emit())
	stack.add_child(back)
	var confirm := _button("skip_commit", Rules.words("story_skip_commit"), UiKit.Kind.PRIMARY, 0.0)
	confirm.pressed.connect(func() -> void: next_pressed.emit("skip_confirm", id))
	stack.add_child(confirm)
	_home_bar()
	if Gamepad.in_use():
		back.grab_focus()


func _wrap(words: Array, role: String) -> Label:
	var label := _label(words, role, UiKit.T_META)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return label


## The destination or item uses the full ticket width. The context and action share a footer.
func _next_ticket(nx: Dictionary, short := false) -> void:
	var t := PanelContainer.new()
	t.name = "next_ticket"
	var pad := StyleBoxEmpty.new()
	var p := 4.0 if short else 8.0
	pad.content_margin_left = 12.0 * pt
	pad.content_margin_right = 10.0 * pt
	pad.content_margin_top = p * pt
	pad.content_margin_bottom = p * pt
	t.add_theme_stylebox_override("panel", pad)
	t.draw.connect(func() -> void: UiKit.draw_ticket_v3(t, t.size, pt, true, UiKit.RAISED))
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 0)
	t.add_child(stack)
	var ti := _label(nx["title"], "body")
	ti.name = "route_name"
	ti.add_theme_font_override("font", UiKit.font_for(600))
	ti.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(ti)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", UiKit.px(8.0, pt))
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_child(row)
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", 0)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(words)
	var k := _line(Rules.words("k_" + str(nx["kind"])), "label")
	k.add_theme_font_override("font", UiKit.caps_font(600, 1.3, pt))
	k.add_theme_color_override("font_color", UiKit.GOLD)
	words.add_child(k)
	var sub := _label(nx.get("distance", nx["sub"]), "sub")
	sub.name = "route_detail"
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.add_child(sub)
	var go := _button("next", ["", ""], UiKit.Kind.PRIMARY, 0.0)
	var verb := _label(Rules.words(nx["verb"]), "label", UiKit.T_META)
	verb.name = "verb"
	var verb_font := UiKit.caps_font(600, 0.8, pt)
	verb.add_theme_font_override("font", verb_font)
	var verb_size := verb.get_theme_font_size("font_size")
	verb.add_theme_color_override("font_color", UiKit.ON_GOLD)
	verb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	verb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	go.accessibility_name = verb.text
	go.custom_minimum_size = Vector2(verb_font.get_string_size(verb.text, HORIZONTAL_ALIGNMENT_LEFT, -1, verb_size).x + 24.0 * pt, UiKit.TOUCH * pt)
	go.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	go.add_child(verb)
	verb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	go.pressed.connect(func() -> void: next_pressed.emit(str(nx["kind"]), str(nx["id"])))
	row.add_child(go)
	_body.add_child(t)


## The crowded home puts the callback in the status strip. Only the caller name can ellipsise.
func _missed_chip(row: Button, entry: Dictionary) -> void:
	var strip := _body.get_node("status") as HBoxContainer
	var head := strip.get_node("title")
	var clock := strip.get_child(0) as Control
	clock.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var chip := _button(str(row.name), ["", ""], UiKit.Kind.SECONDARY, 0.0)
	chip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chip.accessibility_name = _pick(entry["title"]) + " · " + _pick(Rules.words("b_callback"))
	var words := HBoxContainer.new()
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.add_child(words)
	words.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	words.offset_left = 6.0 * pt
	words.offset_right = -6.0 * pt
	var icon := _label(["☎", "☎"], "body", UiKit.T_META)
	icon.add_theme_color_override("font_color", UiKit.ALERT)
	words.add_child(icon)
	var caller := _line(entry["caller"], "body")
	caller.name = "missed_caller"
	caller.add_theme_color_override("font_color", UiKit.ALERT)
	words.add_child(caller)
	var count := str(entry["more"])
	if count != "":
		var more := _label([count, count], "body", UiKit.T_META)
		more.name = "missed_count"
		more.add_theme_color_override("font_color", UiKit.ALERT)
		words.add_child(more)
	for c in row.pressed.get_connections():
		chip.pressed.connect(c["callable"])
	strip.add_child(chip)
	strip.move_child(chip, 1)
	strip.remove_child(head)
	head.queue_free()
	_body.remove_child(row)
	row.queue_free()


## The crowded home puts the unread messages in the status strip, so a missed radio joke never pushes
## the next suggestion out of the phone.
func _unread_chip(row: Button) -> Button:
	var strip := _body.get_node("status") as HBoxContainer
	var head := strip.get_node("title")
	(strip.get_child(0) as Control).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_body.remove_child(row)
	row.add_theme_font_size_override("font_size", UiKit.px(UiKit.T_META * Access.text_scale, pt))
	row.clip_text = true
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	strip.add_child(row)
	strip.move_child(row, head.get_index())
	strip.remove_child(head)
	head.queue_free()
	return row


## Screens v3: a missed call: the caller's face, "Nieodebrane: Mati" in red, ODDZWOŃ › on the right.
func _missed_row(name_: String, e: Dictionary) -> Button:
	var b := Button.new()
	b.name = name_
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(UiKit.HIT_MIN, ROW_H) * pt
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UiKit.style_button(b, UiKit.Kind.SECONDARY, pt, UiKit.T_META * Access.text_scale)
	for st in ["normal", "hover"]:
		var box := (b.get_theme_stylebox(st) as StyleBoxFlat).duplicate() as StyleBoxFlat
		box.border_color = Color(UiKit.ALERT, 0.55)
		b.add_theme_stylebox_override(st, box)
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 10.0 * pt
	row.offset_right = -10.0 * pt
	row.add_theme_constant_override("separation", UiKit.px(10.0, pt))
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var who := str(e.get("who", ""))
	if who != "":
		var face := Portraits.badge(30.0 * pt)
		Portraits.set_badge(face, who, UiKit.ALERT)
		face.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(face)
	var t := _label(e["title"], "body")
	t.add_theme_font_override("font", UiKit.font_for(600))
	t.add_theme_color_override("font_color", UiKit.ALERT)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# A long name wraps to a second line (mock 3) rather than losing the caller's name.
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.max_lines_visible = 2
	t.custom_minimum_size = Vector2(80.0, 40.0) * pt  # an autowrapped label has no size of its own
	var line_spacing := roundi(-3.0 * pt)
	t.add_theme_constant_override("line_spacing", line_spacing)
	b.custom_minimum_size.y = maxf(b.custom_minimum_size.y, 2.0 * t.get_line_height() + line_spacing)
	t.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	row.add_child(t)
	var cb := _label(Rules.words("b_callback"), "label")
	cb.add_theme_font_override("font", UiKit.caps_font(600, 0.8, pt))
	cb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(cb)
	b.add_child(row)
	_body.add_child(b)
	return b


func _tile(a: Dictionary) -> Button:
	var b := Button.new()
	b.name = "app_" + str(a["key"])
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.size_flags_vertical = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(UiKit.HIT_MIN, _tile_h) * pt
	UiKit.style_button(b, UiKit.Kind.SECONDARY, pt, UiKit.T_META * Access.text_scale, 14.0)
	var col: Color = a["colour"]
	var on := bool(a["enabled"])
	var words := VBoxContainer.new()
	words.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.add_theme_constant_override("separation", UiKit.px(2.0, pt))
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# The app's icon: a drawn glyph in the app's colour on a round disc.
	var icon := Control.new()
	# A lower tile (`_fit_tiles`) loses from the icon what it lost in height, past the name's line
	# (PT-94: at 44 pt the icon touched the tile's top edge).
	icon.custom_minimum_size = Vector2.ONE * 34.0 * pt * clampf((_tile_h - 20.0) / (TILE_H - 20.0), 0.5, 1.0)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var key := str(a["key"])
	var art := ICON_DIR % key
	if ResourceLoader.exists(art):
		# Generated art (Codex, art/phone_icons/<key>.png) when the file is in; the drawn glyph otherwise.
		var tex := TextureRect.new()
		tex.texture = load(art)
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tex.modulate = Color.WHITE if on else Color(1, 1, 1, 0.4)
		# Rounded like an app icon: the Panel clips the square art to its corners.
		var round_box := Panel.new()
		round_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		round_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		round_box.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
		round_box.add_theme_stylebox_override("panel", UiKit.box(Color("#15121f"), Color(0, 0, 0, 0), pt, 14.0, 0.0, 0.0))
		icon.add_child(round_box)
		round_box.add_child(tex)
	else:
		icon.draw.connect(func() -> void: _draw_glyph(icon, key, col if on else UiKit.DIM, UiKit.ON_GOLD if on else UiKit.FAINT))
	var holder := CenterContainer.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(icon)
	words.add_child(holder)
	var t := _label(a["title"], "label", UiKit.T_FINE)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_color_override("font_color", UiKit.INK if on else UiKit.FAINT)
	t.add_theme_font_override("font", UiKit.caps_font(600, 0.8, pt))
	# PT-94 (Autopilot 14 Dec, 1266x585): ZADANIA ran edge to edge of its tile; a name wider than
	# its tile less 2 pt a side drops the caps' tracking.
	t.resized.connect(func() -> void:
		var f := t.get_theme_font("font")
		var w := f.get_string_size(t.text.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, t.get_theme_font_size("font_size")).x
		if w > t.size.x - 4.0 * pt and not t.has_meta("tight"):
			t.set_meta("tight", true)
			t.add_theme_font_override("font", UiKit.caps_font(600, 0.0, pt)))
	words.add_child(t)
	b.add_child(words)
	# PT-94 (Autopilot 14 Dec): a greyed tile had no room for why (the tile's sub-line needed a
	# taller tile than any phone gave it, so "Brak kierowców" / "Nie teraz" never showed). The tile
	# stays greyed but takes a tap, and the tap says why on the phone's screen (mock 3 keeps no
	# sub-line on the tiles).
	b.pressed.connect(func() -> void:
		if on:
			app_pressed.emit(key)
		else:
			_show_why(key, a["title"], a["sub"], col))
	return b


## A greyed app's screen: its name and why it is off now (phone_rules.gd `_sub`), Back to the home.
func _show_why(key: String, title: Array, why: Array, colour: Color) -> void:
	_app = key
	_search_id += 1
	_clear()
	_status_strip()
	_header(title, colour)
	var l := _label(why, "body")
	l.name = "why"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body.add_child(l)
	_home_bar()


## The app icons, drawn: ŁUBER a car, GŁODNO a kebab on its spit, OGÓREK a round bus, ZADANIA a flag, COTAM an envelope.
func _draw_glyph(c: Control, key: String, disc: Color, ink: Color) -> void:
	var r := c.size.x * 0.5
	var m := c.size * 0.5
	c.draw_circle(m, r, disc)
	match key:
		"luber":
			c.draw_rect(Rect2(m + Vector2(-r * 0.55, -r * 0.05), Vector2(r * 1.1, r * 0.4)), ink)
			c.draw_rect(Rect2(m + Vector2(-r * 0.32, -r * 0.38), Vector2(r * 0.64, r * 0.36)), ink)
			c.draw_circle(m + Vector2(-r * 0.3, r * 0.38), r * 0.14, disc)
			c.draw_circle(m + Vector2(r * 0.3, r * 0.38), r * 0.14, disc)
		"glodno":
			c.draw_line(m + Vector2(0, -r * 0.6), m + Vector2(0, r * 0.6), ink, maxf(2.0, r * 0.1))
			for i in 3:
				var w := r * (0.5 + 0.12 * (1 - absf(i - 1)))
				c.draw_rect(Rect2(m + Vector2(-w * 0.5, -r * 0.42 + i * r * 0.3), Vector2(w, r * 0.24)), ink)
		"ogorek":
			c.draw_rect(Rect2(m + Vector2(-r * 0.6, -r * 0.36), Vector2(r * 1.2, r * 0.66)), ink)
			for i in 3:
				c.draw_rect(Rect2(m + Vector2(-r * 0.5 + i * r * 0.36, -r * 0.24), Vector2(r * 0.28, r * 0.22)), disc)
			for s: float in [-0.32, 0.32]:
				c.draw_circle(m + Vector2(r * s, r * 0.32), r * 0.17, ink)
				c.draw_circle(m + Vector2(r * s, r * 0.32), r * 0.08, disc)
		"quests":
			c.draw_line(m + Vector2(-r * 0.3, -r * 0.55), m + Vector2(-r * 0.3, r * 0.55), ink, maxf(2.0, r * 0.1))
			c.draw_colored_polygon(PackedVector2Array([m + Vector2(-r * 0.3, -r * 0.5), m + Vector2(r * 0.5, -r * 0.25), m + Vector2(-r * 0.3, r * 0.05)]), ink)
		_:
			var e := Rect2(m + Vector2(-r * 0.55, -r * 0.35), Vector2(r * 1.1, r * 0.7))
			c.draw_rect(e, ink, false, maxf(2.0, r * 0.09))
			c.draw_polyline(PackedVector2Array([e.position, m + Vector2(0, r * 0.05), Vector2(e.end.x, e.position.y)]), ink, maxf(2.0, r * 0.09))


func _label(pair: Array, role: String, points := -1.0) -> Label:
	var l := Label.new()
	l.text = _pick(pair)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if points < 0.0:
		points = UiKit.T_LABEL if role == "label" else maxf(UiKit.T_META, UiKit.role_size(role))
	UiKit.style_label(l, role, pt, points * Access.text_scale)
	return l


func _pick(pair: Array) -> String:
	return Lang.pick(str(pair[0]), str(pair[1]))


func _clock_text() -> String:
	if not local_clock.is_valid():
		return Time.get_time_string_from_system().substr(0, 5)
	var m := posmod(floori(float(local_clock.call()["hour"]) * 60.0), 24 * 60)
	return "%02d:%02d" % [m / 60, m % 60]
