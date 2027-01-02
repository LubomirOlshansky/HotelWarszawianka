extends Control
## The phone (F 2026-11-26, "the phone with jobs"; F 2026-12-26: "too much of everything, unclear what is
## what", his pick is design A, one message and three apps). A portrait handset in the middle, over a dimmed
## city, the game paused under it (phone.gd holds PauseReasons.PHONE).
##
## Home: the clock over a Warsaw wallpaper, ONE card (phone_rules.gd `card_of`: who waits for you or what
## is on, with one gold button) and three apps. WORK shows the three jobs with what each pays, a tap takes
## one. PEOPLE has the friend with the next chapter, the missed calls and the finished chapters to play
## again. "cotam" is the message to the author. This script only draws and hands presses back:
## `app_pressed(key)`, `home_pressed`, `offer_taken(key)`, `next_pressed(kind, id)`, `missed_pressed`, `closed`.
## Sized in points like the rest of the HUD (`pt`), every control at least 44 pt. The look is
## ui_kit.gd's (docs/design/ui-kit.md); the faces are portraits.gd's.

signal app_pressed(key: String)
signal home_pressed
signal offer_taken(key: String)
signal closed
signal home_layout_changed
signal home_tick
## A card's action and the exact activity and chapter for a missed call.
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

const PHONE_W := 316.0
const PHONE_LARGE_W := 344.0
const PHONE_H := 404.0
const BEZEL := 6.0
const RADIUS := 34.0
const ROW_H := 56.0
## How the home gives way on a short screen, from the roomiest: [lines of the friend's message, the apps'
## icons, the clock's size] in points. The first that fits is drawn, so nothing scrolls and no room is left.
const FITS := [[3, 56.0, 40.0], [3, 48.0, 32.0], [2, 48.0, 32.0], [2, 44.0, 24.0], [1, 44.0, 24.0], [0, 44.0, 24.0]]
## WORK's cards share the screen's height between these.
const JOB_H := Vector2(66.0, 110.0)
const JOB_ART_W := 92.0
const DETAIL_TIGHT := 3.0
## The pictures (Codex, 2026-12-26): an app's icon, a job's picture, the wallpaper.
const ICON_DIR := "res://art/phone_icons/%s.png"
const JOB_DIR := "res://art/phone/job_%s.png"
const WALL := "res://art/phone/wall_night.png"
## Passengers whose own face stays off WORK's card (F 2026-12-26: no grandmothers and grandfathers in the
## pictures): the ŁUBER picture stands in. They still ride.
const NO_COVER := ["halina", "henio", "pani_bozena", "pani_ewa", "pani_gienia", "pani_krysia", "pani_wiesia", "pan_gienek",
		"pan_zbyszek", "pan_zdzisiek", "pan_jozef", "pan_mietek", "pan_zenon", "taksiarz_zbyszek", "dr_bernard", "pan_jerzy"]

var pt := 1.0
var safe := Rect2()
## The game's clock for the status line (main.gd: {"hour": float}); the device's when unset.
var local_clock: Callable
## How many such lines there are, and a panel over the phone that Back closes first (true: it did).
var unread: Callable
var over: Callable

var _frame: PanelContainer
var _locked := false
var _body: VBoxContainer
var _scroll: ScrollContainer
## The wallpaper under the handset's glass, on the home only.
var _wall: Panel
## Opened at least once this run (hud.gd `phone_was_opened`).
var opened := false
## The app on screen ("" the home).
var _app := ""
var _home_model := {}
var _home_tick_left := 0.0
var _feedback: Feedback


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
	if _app in ["", "people"]:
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


## The home or PEOPLE again, with the same facts (the count of unread lines changed) or new ones.
func refresh_home(model := _home_model) -> void:
	if not visible:
		return
	_home_model = model
	if _app == "":
		show_home(_home_model)
	elif _app == "people":
		# A missed call that ran out must not throw the reader back to the top, nor take the pad's focus.
		var at := _scroll.scroll_vertical
		var focused := get_viewport().gui_get_focus_owner()
		var focus_name := str(focused.name) if focused != null and _body.is_ancestor_of(focused) else ""
		show_people()
		UiKit.layout_now(_frame)
		if focus_name != "":
			_focus_pad(focus_name)
		_scroll.scroll_vertical = at


func close() -> void:
	if not visible:
		return
	visible = false
	if _feedback_open():
		_feedback.close()
	_app = ""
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


## A screen above the handset takes the GUI focus while its buttons are visible.
func lock_focus(on: bool) -> void:
	_locked = on
	_frame.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED if on or _feedback_open() else Control.FOCUS_BEHAVIOR_INHERITED
	if on:
		Gamepad.drop_focus(_frame)
	elif visible and Gamepad.in_use():
		_focus_pad("unread")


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
	_frame.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED if _locked else Control.FOCUS_BEHAVIOR_INHERITED
	if visible and _app == "":
		_focus_pad("app_cotam")
		home_layout_changed.emit()


func shows_trip() -> bool:
	return visible and _app == "" and not _feedback_open() and _home_model.get("next", {}).get("kind") == "trip" \
			and _body.find_child("next_ticket", true, false) != null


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
	if _locked or not visible or not (event is InputEventJoypadButton and event.is_pressed()):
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
	for fit: Array in FITS:
		_draw_home(model, fit)
		if _over() <= 0.0:
			break
	if not _feedback_open() and (Gamepad.in_use() or focus_name != ""):
		_focus_pad(focus_name)
	home_layout_changed.emit()


## One try at the home with a row of FITS.
func _draw_home(model: Dictionary, fit: Array) -> void:
	_clear()
	_body.add_theme_constant_override("separation", UiKit.px(8.0, pt))
	var top := HBoxContainer.new()
	top.name = "status"
	var left := Control.new()
	left.custom_minimum_size.x = UiKit.TOUCH * pt  # keeps the clock in the middle, across from the cross
	top.add_child(left)
	var clock := _label([_clock_text(), _clock_text()], "body", fit[2])
	clock.name = "clock"
	clock.add_theme_font_override("font", UiKit.font_for(600))
	clock.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	clock.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	top.add_child(clock)
	top.add_child(_cross())
	_body.add_child(top)
	var middle := VBoxContainer.new()
	middle.name = "card"
	middle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	middle.alignment = BoxContainer.ALIGNMENT_CENTER
	_body.add_child(middle)
	match str(model.get("card", "")):
		Rules.CARD_STORY:
			_story_card(middle, model.story, fit[0])
		Rules.CARD_ACTIVE:
			_active_card(middle, model.active)
		Rules.CARD_NEXT:
			_next_card(middle, model.next)
	var dock := HBoxContainer.new()
	dock.name = "dock"
	for a: Dictionary in model.get("apps", []):
		dock.add_child(_app_icon(a, fit[1], _waiting(model) if a.key == "people" else 0))
	_body.add_child(dock)
	var row := dock.get_children()
	for i in row.size() - 1:  # the D-pad walks the apps along their row (C09)
		(row[i] as Control).focus_neighbor_right = row[i].get_path_to(row[i + 1])
		(row[i + 1] as Control).focus_neighbor_left = row[i + 1].get_path_to(row[i])


## What waits in PEOPLE: the missed calls and the lines nobody could read while driving.
func _waiting(model: Dictionary) -> int:
	return int(model.get("badge", 0)) + _unread()


func _unread() -> int:
	return int(unread.call()) if unread.is_valid() else 0


## How far the content is taller than the handset's inside (> 0: it would need a scroll).
func _over() -> float:
	UiKit.layout_now(_frame)  # wrapped lines measure at their real width, not a stale one
	return _body.get_combined_minimum_size().y + _frame.get_theme_stylebox("panel").get_minimum_size().y - _frame_size().y


## WORK: the jobs (phone_rules.gd `job_card`), the whole card is the button.
func show_work(jobs: Array) -> void:
	_app = "work"
	_clear()
	_header(Rules.words("app_work"))
	var room := _frame_size().y - _frame.get_theme_stylebox("panel").get_minimum_size().y - (UiKit.TOUCH + 8.0 * jobs.size()) * pt
	var h := clampf(room / pt / maxi(jobs.size(), 1), JOB_H.x, JOB_H.y)
	for j: Dictionary in jobs:
		_body.add_child(_job_card(j, h))
	if Gamepad.in_use():
		_focus_pad()


## PEOPLE: the friend with the next chapter, the missed calls, the unread lines, the finished chapters.
func show_people() -> void:
	_app = "people"
	_clear()
	_header(Rules.words("app_people"))
	var story: Dictionary = _home_model.get("story", {})
	if story.get("action", "complete") != "complete":
		var can: bool = story.action not in ["blocked", "route"]
		var sub: Array = Rules.words("people_waits")
		if story.action == "blocked":
			sub = story.reason
		elif story.action == "route":
			sub = Rules.words("story_underway")
		var b := _person("people_story", str(story.face), story.who, sub, UiKit.GOLD if can else UiKit.SUB, _call_mark(true) if can else null)
		b.disabled = not can
		b.pressed.connect(func() -> void: next_pressed.emit("story", str(story.id)))
	for e: Dictionary in _home_model.get("missed", []):
		var b := _person("missed_" + str(e.tag), str(e.who), e.caller, Rules.words("missed"), UiKit.ALERT_TEXT, _call_mark(false))
		b.pressed.connect(func() -> void: missed_pressed.emit(str(e.tag), str(e.story)))
	if bool(_home_model.get("heli_quests", false)):
		var missions := _button("heli_quests", Rules.words("b_heli_quests"), UiKit.Kind.SECONDARY)
		missions.pressed.connect(func() -> void: next_pressed.emit("heli_quests", ""))
		_body.add_child(missions)
	if _unread() > 0:
		var words := Rules.words("messages_missed")
		var b := _button("unread", ["%s · %d" % [words[0], _unread()], "%s · %d" % [words[1], _unread()]], UiKit.Kind.SECONDARY)
		b.pressed.connect(func() -> void: messages_pressed.emit())
		_body.add_child(b)
	for row: Dictionary in _home_model.get("friends", []):
		var again: Label = _line(Rules.words("people_again"), "body") if row.playable else null
		if again != null:
			again.add_theme_font_override("font", UiKit.font_for(600))
			again.clip_text = false
			again.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
			again.size_flags_horizontal = Control.SIZE_SHRINK_END
		var b := _person("replay_" + str(row.id), str(row.friend[0]), row.friend, row.title, UiKit.SUB, again)
		b.disabled = not row.playable
		b.pressed.connect(func() -> void: next_pressed.emit("replay", str(row.id)))
	if _body.get_child_count() == 1:
		var none := _wrap(Rules.words("people_empty"), "body")
		none.name = "none"
		none.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		none.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		none.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_body.add_child(none)
	if Gamepad.in_use():
		_focus_pad()


func show_skip_confirmation(id: String, is_opening: bool, blocked := false) -> void:
	_app = "skip"
	_clear()
	_header(Rules.words("story_skip"))
	var stack := _card(_body, "skip_confirmation")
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
	if Gamepad.in_use():
		_focus_pad("skip_back")


# --- the parts -----------------------------------------------------------------------------------

func _ensure_frame() -> void:
	if _frame != null:
		return
	_wall = Panel.new()
	_wall.name = "Wallpaper"
	_wall.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var glass := UiKit.box(UiKit.WELL, Color.TRANSPARENT, pt, RADIUS, 0.0, 0.0)
	glass.shadow_color = Color.BLACK
	glass.shadow_size = roundi(5.0 * pt)
	_wall.add_theme_stylebox_override("panel", glass)
	add_child(_wall)
	var picture := _picture(WALL, RADIUS)
	picture.name = "picture"
	_wall.add_child(picture)
	picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_frame = PanelContainer.new()
	_frame.name = "Handset"
	add_child(_frame)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER  # PEOPLE's cut last row says there is more
	_scroll.follow_focus = true
	_frame.add_child(_scroll)
	_body = VBoxContainer.new()
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_body)
	_place()


func _place() -> void:
	if _frame == null:
		return
	var area := safe if safe.size.x > 0.0 else Rect2(Vector2.ZERO, get_viewport_rect().size)
	_frame.size = _frame_size()
	_frame.position = Vector2(area.position.x + (area.size.x - _frame.size.x) * 0.5, area.position.y + (area.size.y - _frame.size.y) * 0.5)
	_wall.position = _frame.position
	_wall.size = _frame.size


## The handset gets more width for large text and stays inside the safe area.
func _frame_size() -> Vector2:
	var area := safe if safe.size.x > 0.0 else Rect2(Vector2.ZERO, get_viewport_rect().size)
	var width := PHONE_LARGE_W if Access.text_scale > 1.0 else PHONE_W
	return Vector2(minf(width * pt, area.size.x - 24.0 * pt), minf(PHONE_H * pt, area.size.y - 16.0 * pt))


func _clear() -> void:
	# The handset's own edge; its glass is clear over the home's wallpaper and dark in an app.
	var home := _app == ""
	var bezel := UiKit.box(Color.TRANSPARENT if home else UiKit.CARD_SOLID, UiKit.WELL, pt, RADIUS, BEZEL, BEZEL + 10.0)
	bezel.content_margin_top = (BEZEL + 6.0) * pt
	bezel.content_margin_bottom = (BEZEL + 8.0) * pt
	_frame.add_theme_stylebox_override("panel", bezel)
	(_wall.get_node("picture") as Control).visible = home
	_place()
	_scroll.scroll_vertical = 0
	_body.add_theme_constant_override("separation", UiKit.px(8.0, pt))
	for c in _body.get_children():
		_body.remove_child(c)
		c.queue_free()


## A picture that fills its box, its corners rounded by `radius` points.
func _picture(path: String, radius: float) -> Panel:
	var round_box := Panel.new()
	round_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	round_box.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	round_box.add_theme_stylebox_override("panel", UiKit.box(UiKit.FACE, Color.TRANSPARENT, pt, radius, 0.0, 0.0))
	var tex := TextureRect.new()
	tex.texture = load(path) if ResourceLoader.exists(path) else null
	tex.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	round_box.add_child(tex)
	tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return round_box


## The cross in the corner puts the phone away (so does a tap outside it).
func _cross() -> Button:
	var x := UiKit.icon_button("close", pt, UiKit.SMALL_ICON)
	x.name = "close"
	x.focus_mode = Control.FOCUS_NONE
	x.custom_minimum_size = Vector2.ONE * UiKit.TOUCH * pt
	x.accessibility_name = _pick(Rules.words("b_close"))
	x.pressed.connect(close)
	return x


## An app's header: back to the home, the app's name, the cross.
func _header(title: Array) -> void:
	var head := HBoxContainer.new()
	head.name = "head"
	head.add_theme_constant_override("separation", UiKit.px(UiKit.GAP, pt))
	var bk := UiKit.icon_button("back", pt, UiKit.SMALL_ICON)
	bk.name = "back"
	bk.focus_mode = Control.FOCUS_NONE
	bk.custom_minimum_size = Vector2.ONE * UiKit.TOUCH * pt
	bk.accessibility_name = _pick(Rules.words("b_back"))
	bk.pressed.connect(func() -> void: home_pressed.emit())
	head.add_child(bk)
	var t := _label(title, "body", UiKit.T_SCREEN)
	t.name = "title"
	t.add_theme_font_override("font", UiKit.title_font())
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	head.add_child(t)
	head.add_child(_cross())
	_body.add_child(head)


## Start on the screen's own first button, so the D-pad has a focus target that is not the cross.
func _focus_pad(preferred := "") -> void:
	if _locked or _feedback_open():
		return
	Gamepad.focus_all(_body, pt)
	var last: Button
	for child: Node in _body.find_children("*", "Button", true, false):
		var button := child as Button
		if button.disabled:
			continue
		if str(button.name) == preferred:
			button.grab_focus()
			return
		if last == null or str(last.name) in ["close", "back"]:
			last = button
	if last != null:
		last.grab_focus()


func _button(name_: String, words: Array, kind: int, min_w := 120.0) -> Button:
	var b := Button.new()
	b.name = name_
	b.text = _pick(words)
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL if min_w > 0.0 else Control.SIZE_SHRINK_BEGIN
	b.custom_minimum_size = Vector2(maxf(min_w, UiKit.HIT_MIN) * pt, UiKit.HIT_MIN * pt)
	UiKit.style_button(b, kind, pt, UiKit.T_META * Access.text_scale)
	return b


## The home's one card.
func _card(into: Control, name_: String) -> VBoxContainer:
	var card := PanelContainer.new()
	card.name = name_
	card.add_theme_stylebox_override("panel", UiKit.card(pt, UiKit.PAD, 18.0))
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", UiKit.px(UiKit.GAP, pt))
	card.add_child(stack)
	into.add_child(card)
	return stack


## A name over a quieter line.
func _names(title: Array, sub: Array, ink := UiKit.SUB) -> VBoxContainer:
	var names := VBoxContainer.new()
	names.add_theme_constant_override("separation", 0)
	names.alignment = BoxContainer.ALIGNMENT_CENTER
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t := _line(title, "body")
	t.name = "name"
	t.add_theme_font_override("font", UiKit.font_for(600))
	t.add_theme_font_size_override("font_size", UiKit.px(UiKit.T_NAME * Access.text_scale, pt))
	names.add_child(t)
	var s := _line(sub, "sub")
	s.name = "sub"
	s.add_theme_color_override("font_color", ink)
	names.add_child(s)
	return names


## The friend with the next chapter: the face, the name, the chapter, the message and CALL. A chapter that
## cannot be called now says why in the message's place.
func _story_card(into: Control, story: Dictionary, lines: int) -> void:
	var stack := _card(into, "story_ticket")
	var action := str(story.action)
	if action == "complete":
		stack.add_child(_wrap(story.title, "body"))
		var look := _button("story_chapters", Rules.words("story_look"), UiKit.Kind.PRIMARY)
		look.pressed.connect(show_people)
		stack.add_child(look)
		return
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", UiKit.px(UiKit.PAD, pt))
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var face := Portraits.badge((60.0 if lines > 1 else 44.0) * pt)
	Portraits.set_badge(face, str(story.face), UiKit.GOLD)
	top.add_child(face)
	top.add_child(_names(story.who, story.name))
	stack.add_child(top)
	var said: Array = story.reason if action == "blocked" else story.get("text", [])
	if not said.is_empty() and (lines > 0 or action == "blocked"):
		var sms := _wrap(said, "body")
		sms.name = "story_sms"
		sms.max_lines_visible = maxi(lines, 1)
		sms.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		stack.add_child(sms)
	var tight := lines == 0  # the smallest phones: both buttons in one row
	var buttons := BoxContainer.new()
	buttons.vertical = not tight
	buttons.add_theme_constant_override("separation", UiKit.px(8.0, pt))
	stack.add_child(buttons)
	if action != "blocked":
		var go := _button("story_action", Rules.words("story_" + action), UiKit.Kind.PRIMARY)
		if action != "route":
			go.draw.connect(func() -> void:
				var word := go.get_theme_font("font").get_string_size(go.text, HORIZONTAL_ALIGNMENT_LEFT, -1, go.get_theme_font_size("font_size")).x
				var side := 18.0 * pt
				go.draw_texture_rect(UiKit.mark("call", roundi(side)), Rect2((go.size.x - word) * 0.5 - side - 7.0 * pt, (go.size.y - side) * 0.5, side, side),
						false, UiKit.ON_GOLD))
		go.pressed.connect(func() -> void: next_pressed.emit("story", str(story.id)))
		buttons.add_child(go)
	if int(story.get("skip_attempt", -1)) >= 0:
		var skip := _button("story_skip", Rules.words("story_skip" if tight else "story_skip_trouble"), UiKit.Kind.SECONDARY, 0.0)
		skip.pressed.connect(func() -> void: next_pressed.emit("skip_open", str(story.id)))
		if not tight:
			skip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		buttons.add_child(skip)


## What is on now, and the way back to it.
func _active_card(into: Control, active: Array) -> void:
	var stack := _card(into, "active_ticket")
	var kicker := _line(Rules.words("k_now"), "label")
	kicker.name = "kicker"
	stack.add_child(kicker)
	stack.add_child(_wrap(active, "body"))
	var route := _button("active_route", Rules.words("story_route"), UiKit.Kind.PRIMARY)
	route.pressed.connect(func() -> void: next_pressed.emit("active", ""))
	stack.add_child(route)


## The route that is on, the garage or the nearest job, when no friend waits.
func _next_card(into: Control, nx: Dictionary) -> void:
	var stack := _card(into, "next_ticket")
	var kicker := _line(Rules.words("k_" + str(nx["kind"])), "label")
	kicker.name = "kicker"
	stack.add_child(kicker)
	var name_ := _wrap(nx["title"], "body")
	name_.name = "route_name"
	name_.add_theme_font_override("font", UiKit.font_for(600))
	stack.add_child(name_)
	var far := _wrap(nx.get("distance", nx["sub"]), "sub")
	far.name = "route_detail"
	stack.add_child(far)
	var ends: bool = nx["kind"] == "pin"  # ending a route is a quiet button, never the gold one
	var go := _button("next", Rules.words(nx["verb"]), UiKit.Kind.SECONDARY if ends else UiKit.Kind.PRIMARY)
	go.pressed.connect(func() -> void: next_pressed.emit(str(nx["kind"]), str(nx["id"])))
	stack.add_child(go)


## A round receiver: gold for the friend who waits, quiet for a missed call.
func _call_mark(gold: bool) -> Control:
	var c := Control.new()
	c.name = "call"
	c.custom_minimum_size = Vector2.ONE * 40.0 * pt
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func() -> void:
		c.draw_circle(c.size * 0.5, c.size.x * 0.5, UiKit.GOLD if gold else UiKit.FACE_HI)
		var side := 22.0 * pt
		c.draw_texture_rect(UiKit.mark("call", roundi(side)), Rect2((c.size - Vector2.ONE * side) * 0.5, Vector2.ONE * side), false,
				UiKit.ON_GOLD if gold else UiKit.INK))
	return c


## One person of PEOPLE: the face, the name over a line in `ink`, and what a tap does (`mark`, null nothing).
func _person(name_: String, who: String, title: Array, sub: Array, ink: Color, mark: Control) -> Button:
	var b := Button.new()
	b.name = name_
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(UiKit.HIT_MIN, ROW_H * Access.text_scale) * pt
	UiKit.style_button(b, UiKit.Kind.SECONDARY, pt)
	b.accessibility_name = "%s · %s" % [_pick(title), _pick(sub)]
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", UiKit.px(10.0, pt))
	b.add_child(row)
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 8.0 * pt
	row.offset_right = -10.0 * pt
	var face := Portraits.badge(42.0 * pt)
	face.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	Portraits.set_badge(face, who, UiKit.GOLD if ink == UiKit.GOLD else UiKit.TRACK)
	row.add_child(face)
	row.add_child(_names(title, sub, ink))
	if mark != null:
		row.add_child(mark)
	_body.add_child(b)
	return b


## One job of WORK, `h` points high: the picture, what to do, who and how far, what it pays and TAKE. A job
## that cannot be had now is dim and says why.
func _job_card(j: Dictionary, h: float) -> Button:
	var on: bool = j.ready
	# Two lines of detail where they fit; on a short screen only the second stays: how far it is.
	var lines := func(n: int) -> float: return _type_height(UiKit.T_BODY) + n * (_type_height(UiKit.T_META) - DETAIL_TIGHT * pt) + (_type_height(UiKit.T_NAME) if on else 0.0)
	var tall: bool = lines.call(2) + (9.0 + DETAIL_TIGHT) * pt <= h * pt
	var roomy: bool = lines.call(2) + (16.0 + DETAIL_TIGHT) * pt <= h * pt
	var b := Button.new()
	b.name = "take_" + str(j.key)
	b.disabled = not on
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UiKit.style_button(b, UiKit.Kind.SECONDARY, pt, UiKit.T_META, 16.0)
	b.accessibility_name = "%s · %s" % [_pick(j.title), _pick(j.sub)]
	b.pressed.connect(func() -> void: offer_taken.emit(str(j.key)))
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", UiKit.px(10.0, pt))
	b.add_child(row)
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var picture := _picture(_job_art(j), 15.0)
	picture.name = "picture"
	picture.custom_minimum_size.x = JOB_ART_W * pt
	picture.modulate.a = 1.0 if on else UiKit.DISABLED_ART
	row.add_child(picture)
	var pad := MarginContainer.new()
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_top", UiKit.px(7.0 if roomy else 2.0, pt))
	pad.add_theme_constant_override("margin_bottom", UiKit.px(8.0 if roomy else 3.0, pt))
	pad.add_theme_constant_override("margin_right", UiKit.px(9.0, pt))
	row.add_child(pad)
	var words := VBoxContainer.new()
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.add_theme_constant_override("separation", 0)
	pad.add_child(words)
	var t := _line(j.title, "body")
	t.name = "job"
	t.add_theme_font_override("font", UiKit.font_for(600))
	t.add_theme_color_override("font_color", UiKit.INK if on else UiKit.SUB)
	words.add_child(t)
	var said: Array = j.sub if tall else (j.sub as Array).map(func(w: String) -> String: return w.get_slice("\n", w.get_slice_count("\n") - 1))
	var s := _wrap(said, "sub")
	s.name = "detail"
	s.add_theme_constant_override("line_spacing", UiKit.px(-DETAIL_TIGHT, pt))
	s.max_lines_visible = 2 if tall or not on else 1
	s.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	words.add_child(s)
	if on:
		var foot := HBoxContainer.new()
		foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		words.add_child(foot)
		var pay := _line(j.pay, "body")
		pay.name = "pay"
		pay.add_theme_font_override("font", UiKit.font_for(600))
		pay.add_theme_font_size_override("font_size", UiKit.px(UiKit.T_NAME * Access.text_scale, pt))
		foot.add_child(pay)
		var take := _label(Rules.words("b_take"), "body", UiKit.T_META)
		take.name = "take"
		take.add_theme_font_override("font", UiKit.font_for(600))
		take.add_theme_color_override("font_color", UiKit.ON_GOLD)
		var gold := UiKit.box(UiKit.GOLD, Color.TRANSPARENT, pt, 9.0, 0.0, 3.0)
		gold.content_margin_left = 12.0 * pt
		gold.content_margin_right = 12.0 * pt
		take.add_theme_stylebox_override("normal", gold)
		foot.add_child(take)
	# Large text needs more than a share of the screen; WORK scrolls then.
	var need: float = lines.call(s.max_lines_visible) + (9.0 + DETAIL_TIGHT) * pt
	b.custom_minimum_size = Vector2(UiKit.HIT_MIN * pt, maxf(h * pt, need))
	return b


## A line of kit type, `points` big, in pixels (a Label outside the tree does not know its own yet).
func _type_height(points: float) -> float:
	return UiKit.font_for(600).get_height(UiKit.px(points * Access.text_scale, pt))


## A passenger's own face, else the job's picture.
func _job_art(j: Dictionary) -> String:
	var face := Portraits.face(str(j.who)) if str(j.who) != "" else null
	if face != null and not face.resource_path.get_file().get_basename() in NO_COVER:
		return face.resource_path
	return JOB_DIR % j.key


## One app of the home: its icon, its name under it, a red count of what waits.
func _app_icon(a: Dictionary, side: float, count: int) -> Button:
	var b := Button.new()
	b.name = "app_" + str(a["key"])
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UiKit.style_button(b, UiKit.Kind.SECONDARY, pt)
	for state: String in ["normal", "hover"]:
		b.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	var key := str(a["key"])
	b.accessibility_name = _pick(a["title"])
	b.pressed.connect(func() -> void:
		app_pressed.emit(key)
		if key == "people":
			show_people())
	var words := VBoxContainer.new()
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.add_theme_constant_override("separation", UiKit.px(2.0, pt))
	b.add_child(words)
	words.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var icon := _picture(ICON_DIR % key, side * 0.26)
	icon.name = "icon"
	icon.custom_minimum_size = Vector2.ONE * side * pt
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	words.add_child(icon)
	var t := _label(a["title"], "body", UiKit.T_META)
	t.name = "name"
	t.add_theme_font_override("font", UiKit.font_for(600))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.add_child(t)
	if count > 0:
		var d := UiKit.BADGE_D * Access.text_scale * pt
		var badge := _label([str(count), str(count)], "body", UiKit.T_LABEL)
		badge.name = "badge"
		badge.add_theme_font_override("font", UiKit.font_for(600))
		badge.add_theme_color_override("font_color", UiKit.ON_ALERT)
		badge.add_theme_stylebox_override("normal", UiKit.box(UiKit.BADGE_FILL, Color.TRANSPARENT, pt, UiKit.R_PILL, 0.0, 0.0))
		badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		b.add_child(badge)
		badge.set_anchors_preset(Control.PRESET_CENTER_TOP)
		var wide := maxf(d, badge.get_combined_minimum_size().x + 8.0 * pt)
		badge.offset_left = side * 0.5 * pt - wide * 0.65
		badge.offset_right = badge.offset_left + wide
		badge.offset_top = -3.0 * pt
		badge.offset_bottom = badge.offset_top + d
	b.custom_minimum_size = Vector2(maxf(UiKit.HIT_MIN, side) * pt, side * pt + _type_height(UiKit.T_META) + 3.0 * pt)
	return b


func _wrap(words: Array, role: String) -> Label:
	var label := _label(words, role, UiKit.T_META)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return label


## One line, cut with "…" when it is longer than the ticket.
func _line(words: Array, role: String) -> Label:
	var l := _label(words, role)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.clip_text = true
	return l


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
