extends Control
## The phone (F 2026-11-26, "the phone with jobs"; F 2026-11-27: "it should look like the phone, compact
## like the call, with minimum information, four buttons in a landscape view; QUESTS opens the big
## screen; ŁUBER and the food app open inside it, looking for…, and you take or not; ŁUBER with the
## passenger's photo and rating"; then "like the incoming call, compact on the right, all inside the phone"). A portrait handset on the right, like the call card's frame, over a dimmed city, the game paused under it
## (phone.gd holds PauseReasons.PHONE).
##
## Home: the four apps (phone_rules.gd `model`) as a 2x2 grid of icons. An app that offers (ŁUBER, GŁODNO) goes to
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
## CO TERAZ?'s suggestion (phone_rules.gd `next_of`: "story" or "garage", its id) and a missed call (its tag).
signal next_pressed(kind: String, id: String)
signal missed_pressed(tag: String)

const Gamepad := preload("res://scripts/gamepad.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const Rules := preload("res://scripts/phone_rules.gd")
const Lang := preload("res://scripts/lang.gd")
const Portraits := preload("res://scripts/portraits.gd")

const PHONE_W := 214.0
const PHONE_H := 372.0
const TILE_H := 96.0
## The tiles' height when CO TERAZ? rows stand above them (the phone keeps its height).
const TILE_H_ROWS := 64.0
const ROW_H := 44.0
const EDGE_GAP := 20.0
## The generated app icons, one per app key (a missing file falls back to the drawn glyph).
const ICON_DIR := "res://art/phone_icons/%s.png"

var pt := 1.0
var safe := Rect2()
## The game's clock for the status line (main.gd: {"hour": float}); the device's when unset.
var local_clock: Callable
## The phone owner closes an overlay first and returns true if it used Back.
var close_overlay: Callable

var _frame: PanelContainer
var _body: VBoxContainer
var _head: HBoxContainer
## The app on screen ("" home): the search timer only answers while it is still the one asked.
## Opened at least once this run (hud.gd `phone_was_opened`).
var opened := false
var _app := ""
var _search_id := 0
## The tiles' height now (TILE_H, or TILE_H_ROWS under CO TERAZ?'s rows).
var _tile_h := TILE_H


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	set_anchors_preset(Control.PRESET_TOP_LEFT)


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


func _process(_delta: float) -> void:
	# A Control under a CanvasLayer has no parent to anchor to: keep it the viewport's size.
	var vp := get_viewport_rect().size
	if visible and size != vp:
		size = vp
		_place()


func close() -> void:
	if not visible:
		return
	visible = false
	_app = ""
	_search_id += 1
	closed.emit()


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
func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	var key := event as InputEventKey
	if Gamepad.closes(event) or (key != null and key.pressed and not key.echo
			and (key.keycode == KEY_ESCAPE or key.physical_keycode == KEY_ESCAPE)):
		if close_overlay.is_valid() and bool(close_overlay.call()):
			if Gamepad.in_use():
				_focus_pad()
		elif _app == "":
			close()
		else:
			home_pressed.emit()
		get_viewport().set_input_as_handled()
	elif event is InputEventJoypadButton and event.is_pressed():
		Gamepad.note(event)
		var focused := get_viewport().gui_get_focus_owner()
		if focused == null or not _body.is_ancestor_of(focused):
			_focus_pad()


# --- the screens ---------------------------------------------------------------------------------

func show_home(model: Dictionary) -> void:
	_app = ""
	_search_id += 1
	_clear()
	_status_strip()
	# CO TERAZ? (the one offer model): the title, one suggestion, the missed calls, then the apps.
	var head := _label(model.get("title", ["", ""]), "title")
	head.name = "title"
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body.add_child(head)
	var nx: Dictionary = model.get("next", {})
	var rows := 0
	if not nx.is_empty():
		var b := _row("next", nx["title"], nx["sub"], nx["colour"])
		b.pressed.connect(func() -> void: next_pressed.emit(str(nx["kind"]), str(nx["id"])))
		rows += 1
	for e: Dictionary in model.get("missed", []):
		var tag := str(e["tag"])
		var b := _row("missed_" + tag, e["title"], e["sub"], UiKit.ALERT)
		b.pressed.connect(func() -> void: missed_pressed.emit(tag))
		rows += 1
	_tile_h = TILE_H_ROWS if rows > 0 else TILE_H
	var tiles := GridContainer.new()
	tiles.name = "tiles"
	tiles.columns = 2
	tiles.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tiles.add_theme_constant_override("h_separation", UiKit.px(UiKit.GAP, pt))
	tiles.add_theme_constant_override("v_separation", UiKit.px(UiKit.GAP, pt))
	for a: Dictionary in model.get("apps", []):
		tiles.add_child(_tile(a))
	_body.add_child(tiles)
	_home_bar()
	_fit_tiles(tiles, model.get("apps", []))


## The handset taller than its frame (CO TERAZ?'s rows on a short safe area, the iPhone mini's 339 pt):
## the app tiles are made again lower, never under 44 pt (Codex review of the one offer PR 5).
func _fit_tiles(tiles: GridContainer, apps: Array) -> void:
	var over := _frame.get_combined_minimum_size().y - _frame_size().y
	var lines := ceili(apps.size() / 2.0)
	if over <= 0.0 or lines == 0:
		return
	_tile_h = maxf(44.0, _tile_h - over / pt / lines)
	for c in tiles.get_children():
		tiles.remove_child(c)
		c.queue_free()
	for a: Dictionary in apps:
		tiles.add_child(_tile(a))
	_place()
	if Gamepad.in_use():
		_focus_pad()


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
	_status_strip()
	_header(title, colour)
	var col := VBoxContainer.new()
	col.name = "offer"
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", UiKit.px(UiKit.GAP, pt))
	var who := str(offer.get("who", ""))
	var face := Portraits.badge(72.0 * pt)
	face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	Portraits.set_badge(face, who, colour)
	col.add_child(face)
	var t := _label(offer["title"], "label")
	t.add_theme_color_override("font_color", colour)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(t)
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
	var bezel := UiKit.box(UiKit.CARD_SOLID, UiKit.EDGE_STRONG, pt, 22.0, 1.5, 12.0)
	_frame.add_theme_stylebox_override("panel", bezel)
	add_child(_frame)
	_body = VBoxContainer.new()
	_body.add_theme_constant_override("separation", UiKit.px(UiKit.GAP, pt))
	_frame.add_child(_body)
	_place()


func _place() -> void:
	if _frame == null:
		return
	var area := safe if safe.size.x > 0.0 else Rect2(Vector2.ZERO, get_viewport_rect().size)
	_frame.size = _frame_size()
	_frame.position = Vector2(area.end.x - _frame.size.x - EDGE_GAP * pt, area.position.y + (area.size.y - _frame.size.y) * 0.5)


## The handset's size in the safe area: PHONE_W x PHONE_H, less where the screen is smaller.
func _frame_size() -> Vector2:
	var area := safe if safe.size.x > 0.0 else Rect2(Vector2.ZERO, get_viewport_rect().size)
	return Vector2(minf(PHONE_W * pt, area.size.x - 24.0 * pt), minf(PHONE_H * pt, area.size.y - 16.0 * pt))


func _clear() -> void:
	_place()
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
func _header(title: Array, colour: Color) -> void:
	_head = HBoxContainer.new()
	_head.name = "head"
	_head.add_theme_constant_override("separation", UiKit.px(UiKit.GAP, pt))
	var bk := _button("back", Rules.words("b_back"), UiKit.Kind.SECONDARY, 0.0)
	bk.pressed.connect(func() -> void: home_pressed.emit())
	_head.add_child(bk)
	var t := _label(title, "title")
	t.add_theme_color_override("font_color", colour)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_head.add_child(t)
	_body.add_child(_head)


## The home bar along the bottom (a 44 pt button, drawn as the phone's grey bar): puts the phone away.
func _home_bar() -> void:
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
	if Gamepad.in_use():
		_focus_pad()


## Start on the first enabled control on every screen so the D-pad has a focus target.
func _focus_pad() -> void:
	Gamepad.focus_all(_body, pt)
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
	b.custom_minimum_size = Vector2(min_w * pt, UiKit.TOUCH * pt)
	UiKit.style_button(b, kind, pt)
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
	b.add_child(words)
	_body.add_child(b)
	return b


func _tile(a: Dictionary) -> Button:
	var b := Button.new()
	b.name = "app_" + str(a["key"])
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.size_flags_vertical = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, _tile_h * pt)
	UiKit.style_button(b, UiKit.Kind.SECONDARY, pt)
	var col: Color = a["colour"]
	var on := bool(a["enabled"])
	var words := VBoxContainer.new()
	words.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.add_theme_constant_override("separation", UiKit.px(2.0, pt))
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.offset_left = 3.0 * pt
	words.offset_right = -3.0 * pt
	var bezel := _frame.get_theme_stylebox("panel").get_minimum_size().x
	var width := floorf((_frame_size().x - bezel - UiKit.px(UiKit.GAP, pt)) * 0.5) - 6.0 * pt
	# The app's icon: a drawn glyph in the app's colour on a round disc.
	var icon := Control.new()
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var key := str(a["key"])
	var art := ICON_DIR % key
	var has_art := ResourceLoader.exists(art)
	if has_art:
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
	var t := _label(a["title"], "body")
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_color_override("font_color", col if on else UiKit.FAINT)
	t.uppercase = true
	_fit_tile_word(t, width, true)
	words.add_child(t)
	var text_h := t.get_minimum_size().y + UiKit.px(2.0, pt)
	if not on:
		# A greyed tile says why in a short word (busy / soon).
		var s := _label(a["sub"], "faint")
		s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_fit_tile_word(s, width, false)
		words.add_child(s)
		text_h += s.get_minimum_size().y + UiKit.px(2.0, pt)
	# Size the icon from what is left after both lines and their gaps have been measured.
	var art_room := _tile_h * pt - text_h - 4.0 * pt
	icon.custom_minimum_size = Vector2.ONE * clampf(art_room, 0.0, (64.0 if has_art else 48.0) * pt)
	holder.visible = art_room >= 8.0 * pt
	b.add_child(words)
	b.disabled = not on
	b.pressed.connect(func() -> void: app_pressed.emit(key))
	return b


## Fit the label's actual glyphs within the grid column, including uppercase app names.
func _fit_tile_word(label: Label, width: float, caps: bool) -> void:
	var font := label.get_theme_font("font")
	var fs := label.get_theme_font_size("font_size")
	var word := label.text.to_upper() if caps else label.text
	while fs > UiKit.px(UiKit.T_LABEL, pt) and font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > width:
		fs -= 1
	label.add_theme_font_size_override("font_size", fs)


## The four app icons, drawn: ŁUBER a car, GŁODNO a kebab on its spit, ZADANIA a flag, COTAM an envelope.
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
		"quests":
			c.draw_line(m + Vector2(-r * 0.3, -r * 0.55), m + Vector2(-r * 0.3, r * 0.55), ink, maxf(2.0, r * 0.1))
			c.draw_colored_polygon(PackedVector2Array([m + Vector2(-r * 0.3, -r * 0.5), m + Vector2(r * 0.5, -r * 0.25), m + Vector2(-r * 0.3, r * 0.05)]), ink)
		_:
			var e := Rect2(m + Vector2(-r * 0.55, -r * 0.35), Vector2(r * 1.1, r * 0.7))
			c.draw_rect(e, ink, false, maxf(2.0, r * 0.09))
			c.draw_polyline(PackedVector2Array([e.position, m + Vector2(0, r * 0.05), Vector2(e.end.x, e.position.y)]), ink, maxf(2.0, r * 0.09))


func _label(pair: Array, role: String) -> Label:
	var l := Label.new()
	l.text = _pick(pair)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiKit.style_label(l, role, pt)
	return l


func _pick(pair: Array) -> String:
	return Lang.pick(str(pair[0]), str(pair[1]))


func _clock_text() -> String:
	if not local_clock.is_valid():
		return Time.get_time_string_from_system().substr(0, 5)
	var m := posmod(floori(float(local_clock.call()["hour"]) * 60.0), 24 * 60)
	return "%02d:%02d" % [m / 60, m % 60]
