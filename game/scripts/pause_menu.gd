extends Control
## Screens v3 (F 14 Dec, mock 7-pauza): the pause screen. The HUD's pause key (and Escape, Android's
## Back, the pad's menu button) opens it instead of the settings card straight away. On the left
## the big PAUZA, the chapter line and five rows: WZNÓW (gold), MAPA, ZADANIA (how many are new),
## USTAWIENIA and JAK GRAĆ. On the right one ticket: TERAZ (what runs now, or free driving), the
## three numbers (money, stars, story lines done) and the next step with the friend's face.
## main.gd owns the pause (PauseReasons.MENU) and fills the model (`open`); this script only draws
## and says what was pressed. Words: dialogue.json quest_book "pause_*" (QuestBook.words).

signal resumed
signal map_pressed
## UP NEXT was pressed: the step it showed (phone.gd `take_next`).
signal next_pressed(step: Dictionary)
signal quests_pressed
signal settings_pressed
signal tow_pressed
## F 21 Dec: the beta's "write to the author" button, found at once (opens the feedback card, feedback.gd).
signal feedback_pressed

const UiKit := preload("res://scripts/ui_kit.gd")
const Lang := preload("res://scripts/lang.gd")
const Portraits := preload("res://scripts/portraits.gd")
const Gamepad := preload("res://scripts/gamepad.gd")
const QuestBook := preload("res://scripts/quest_book.gd")
const PhoneRules := preload("res://scripts/phone_rules.gd")
const Phone := preload("res://scripts/phone.gd")
const Activity := preload("res://scripts/activity.gd")
const Jobs := preload("res://scripts/jobs.gd")
const TargetRoute := preload("res://scripts/target_route.gd")
const Access := preload("res://scripts/access.gd")

## Mockup 08 palette, pending the shared Round 3 tokens.
const DIM := Color(5.0 / 255.0, 3.0 / 255.0, 13.0 / 255.0, 0.72) # TODO(ui_kit)
const RAISED := Color("#251d38") # TODO(ui_kit)
const SUB := Color("#d4cbe6") # TODO(ui_kit)
const FAINT := Color("#a198b6") # TODO(ui_kit)
const LINE := Color(1.0, 1.0, 1.0, 0.13) # TODO(ui_kit)
const LINE2 := Color(1.0, 1.0, 1.0, 0.24) # TODO(ui_kit)
const SOLID := Color("#171126") # TODO(ui_kit)
const TRACK := Color("#413854") # TODO(ui_kit)
const HEAT := Color("#ffb020") # TODO(ui_kit)
const RAIL_PINK := Color("#ff4fd8") # TODO(ui_kit)
const RAIL_PURPLE := Color("#b45cff") # TODO(ui_kit)
const RAIL_CYAN := Color("#5fd4ff") # TODO(ui_kit)
const MENU_W := 300.0
const CARD_W := 330.0
const INSET := 18.0
const TOP := 22.0
const ROW_H := 48.0

var pt := 1.0
var safe := Rect2()

var _model: Dictionary = {}
var _layout_area := Rect2()
var _layout_pt := 0.0
var _text_scale := 1.0
var _left: Control
var _card: Control
var _rows: VBoxContainer


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	set_anchors_preset(Control.PRESET_TOP_LEFT)


## Captures a model for this pause. Layout changes can reflow it without sampling the game again.
func open(m: Dictionary) -> void:
	_model = m.duplicate(true)
	visible = true
	_rebuild(_area())


## Read the same campaign and route state as Phone without saving, starting a job, or changing
## the suggestion Phone would revalidate after a tap.
static func model_of(m: Node) -> Dictionary:
	var out := {"zl": 0, "stars": 0, "lines": [0, 0], "quests_new": 0, "flying": m.get("flying") == true}
	var wallet: Variant = m.get("wallet")
	var stories: Variant = m.get("stories")
	var hud: CanvasLayer = m.get("hud")
	var phone := m.get("phone") as Phone
	var director: Variant = m.get("activities")
	var current: Activity = director.current() if director != null else null
	if wallet != null:
		out["zl"] = int(wallet.zl)
		out["stars"] = int(wallet.respect)
		var ids := QuestBook.StoryArc.ids()
		var done := 0
		for id: String in ids:
			if QuestBook.StoryArc.is_done(id, wallet.intro, wallet.jobs):
				done += 1
		out["lines"] = [done, ids.size()]
	if hud != null and hud.full_map != null:
		out["quests_new"] = QuestBook.new_count(hud.full_map.book)
	var facts := phone.facts(false) if phone != null else {}
	var guidance: Dictionary = phone.story_guidance() if phone != null else (stories.next_guidance() if stories != null else {})
	if not guidance.is_empty():
		out["chapter"] = QuestBook.fmt("star_chapter", [guidance.title, guidance.friend])
	elif stories != null:
		# No story to point at yet (the first kebab): the line the player is on, as before the polish.
		out["chapter"] = stories.star_facts(false).get("story_line", [])
	var pin: Dictionary = facts.get("pin", {})
	if facts.get("busy", false) and phone != null:
		pin = phone.current_pin()
	var now := _current_task(m, hud, current, pin, bool(facts.get("busy", false)))
	out["now"] = now
	if not now.is_empty() or bool(facts.get("busy", false)):
		var active := current.invitation_id() if current != null else ""
		if stories != null and stories.talking():
			active = str(stories.defs[stories.greeting].id)
		var target: Vector2 = now.get("at", Vector2.INF)
		if current != null and current.has_target() and not target.is_finite():
			target = _xz(current.target_position())
		out["next"] = _chapter_preview(guidance, active, pin, target)
	else:
		if not pin.is_empty():  # a chosen pin is what the player does now
			out["now"] = {"title": _pick([pin.pl, pin.en]), "sub": _pick(PhoneRules.words("next_pin_now")),
					"distance": _distance(m, pin.at, _direct_metres(m, pin.at)), "at": pin.at}
		out["next"] = _idle_preview(facts, phone != null and hud != null and hud._phone_button.visible)
	return out


## A busy chapter preview stays informational, even when the guidance action is blocked.
static func _chapter_preview(g: Dictionary, active: String, pin: Dictionary, target: Vector2) -> Dictionary:
	if g.is_empty() or g.id == active or g.id == str(pin.get("id", "")).trim_prefix("arc_"):
		return {}
	var at: Vector2 = g.at
	if at.is_finite() and (at.is_equal_approx(target) or at.is_equal_approx(pin.get("at", Vector2.INF))):
		return {}
	return {"kicker": QuestBook.fmt("pause_next_chapter", [g.n]),
			"title": QuestBook.words("pause_padel") if g.id == "padel" else QuestBook.fmt("star_chapter", [g.title, g.friend]),
			"sub": QuestBook.words("pause_where_story"), "face": str(g.friend[1])}


## The one next step (phone_rules.gd `next_step`), a button once the player has the phone.
static func _idle_preview(facts: Dictionary, pressable: bool) -> Dictionary:
	var step := PhoneRules.next_step(facts)
	if step.is_empty():
		return {}
	var out := {"title": step.title, "sub": step.sub, "face": step.get("face", "")}
	if step.kind == "garage":
		out["sub"] = QuestBook.words("pause_where_garage")
	if pressable and step.ready:
		out["step"] = step
	return out


## Jobs already hold the full address, customer and raw heat while the HUD is covered.
static func _current_task(m: Node, hud: CanvasLayer, current: Activity, pin: Dictionary, busy: bool) -> Dictionary:
	var jobs := m.get("jobs") as Jobs
	var air := bool(m.get("flying"))
	if jobs != null and jobs.stage == Jobs.Stage.DELIVER and (current == null or current == jobs):
		return _delivery(m, jobs, air)
	if not busy and pin.get("order", false):
		var at: Vector2 = pin.at
		var metres := _direct_metres(m, at)
		var cue := "pickup_air" if air else ("pickup_enter" if metres <= 40.0 else "pickup_drive")
		return {"kicker": _pick(QuestBook.words("pause_kebab")), "title": _pick(QuestBook.words("pause_pickup")),
				"sub": _pick([pin.pl, pin.en]), "distance": _distance(m, at, metres), "at": at,
				"condition": _pick(PhoneRules.words(cue))}
	if hud != null:
		var now: Dictionary = hud.status_now()
		if not now.is_empty():
			return now
		# A label-backed publisher can still describe the active task while its status is covered.
		# The activity's publication flag keeps stale labels out of the summary.
		if current != null and current._status_up and hud.get("_status_hint") is Label and hud._status_title != null:
			var details := PackedStringArray()
			for field: String in [hud._status_hint.text, hud._status_clock.text, hud._status_distance.text]:
				if not field.strip_edges().is_empty():
					details.append(field.strip_edges())
			return {"title": hud._status_title.text, "sub": " · ".join(details)}
	if current != null:
		var name := current.quest_name()
		if not name.is_empty():
			return {"title": _pick(name)}
	if busy:
		var refusal: Array = m.call("_teleport_refusal")
		if not refusal.is_empty():
			return {"title": _pick(refusal)}
	return {}


## Sample delivery stakes at the moment Pause takes ownership. Heat hint owns the timing.
static func _delivery(m: Node, jobs: Jobs, air: bool) -> Dictionary:
	var kebab := jobs.job == Jobs.Job.KEBAB
	var at := _xz(jobs.target_position())
	var metres := _direct_metres(m, at)
	var customer := str(jobs._order.get("customer", ""))
	var now := {"kicker": _pick(QuestBook.words("pause_kebab" if kebab else "pause_jars")),
			"title": _pick(QuestBook.fmt("pause_customer", [customer])) if customer != "" else _pick(QuestBook.words("pause_delivery")),
			"sub": str(jobs._order.get("name", "")), "distance": _distance(m, at, metres), "at": at}
	if air:
		now["condition"] = _pick(PhoneRules.words("pickup_air"))
	elif metres < Jobs.ARRIVE:
		now["condition"] = _pick(QuestBook.words("pause_stop_door"))
	elif metres <= 40.0:
		now["condition"] = _pick(PhoneRules.words("pickup_stop"))
	elif kebab and jobs.courier != null and jobs.courier.racing():
		now["condition"] = _pick(jobs.courier.hint())
	if kebab:
		var heat := clampf(jobs._heat, 0.0, 1.0)
		var band := "hot" if heat >= 0.7 else ("warm" if heat >= 0.4 else "cold")
		var time := ""
		if band != "cold":
			# Jobs currently exposes the heat window as a word pair. Keep its rounded seconds.
			for ch: String in str(jobs.heat_hint()[1]):
				if ch.is_valid_int():
					time += ch
		now["heat"] = heat
		now["metric"] = _pick(QuestBook.fmt("pause_" + band, [roundi(heat * 100.0)]))
		now["consequence"] = _pick(jobs.heat_hint()) if jobs.keeps_hot() else _pick(QuestBook.fmt("pause_" + band + "_tip", [time])) if time != "" else _pick(QuestBook.words("pause_no_tip"))
	else:
		now["metric"] = _pick(QuestBook.fmt("pause_intact", [jobs._jars, Jobs.JARS]))
	return now


## A measured route belongs to this destination only. Stop cues use the direct distance.
static func _distance(m: Node, at: Vector2, metres: float) -> String:
	for child: Node in m.get_children():
		if child is TargetRoute:
			var leg := (child as TargetRoute).leg()
			var left := float(leg.get("left", -1.0))
			if int(leg.get("id", 0)) != 0 and at.is_equal_approx(leg.goal) and is_finite(left) and left >= 0.0:
				metres = left
			break
	return _pick(PhoneRules.words("pickup_metres")) % roundi(metres) if is_finite(metres) else ""


static func _direct_metres(m: Node, goal: Vector2) -> float:
	return goal.distance_to(_xz(m.call("_vehicle_position")))


static func _xz(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


## Wires the rows to main.gd (`host`): each closes this screen and lets go of its pause
## (`release`, main.gd's PauseReasons.MENU), then opens what it names. The map, the quests and the
## settings hold their own pause (main.gd `_open_full_map`, `_open_settings`).
var _bound := false


func bind(host: Node, release: Callable) -> void:
	if _bound:
		return  # main.gd binds on each open (its _build_world band has no room): once is enough
	_bound = true
	var leave := func() -> void:
		close()
		release.call()
		print("pause screen: closed")
	resumed.connect(leave)
	map_pressed.connect(func() -> void: leave.call(); host.call("_open_full_map"))
	next_pressed.connect(func(step: Dictionary) -> void: leave.call(); host.get("phone").take_next(step))
	quests_pressed.connect(func() -> void:
		leave.call()
		host.call("_open_full_map")
		var hud: Variant = host.get("hud")
		if hud != null and hud.full_map_open():
			hud.full_map.open_screen())
	settings_pressed.connect(func() -> void: leave.call(); host.call("_open_settings"))
	feedback_pressed.connect(func() -> void:
		leave.call()
		var hud: Variant = host.get("hud")
		host.call("_open_settings")
		if hud != null and hud.settings_open():
			hud.settings_panel.open_feedback())
	# A stuck player looks here first (UX critique step 6; HOW TO PLAY is on Settings → OGÓLNE).
	tow_pressed.connect(func() -> void: leave.call(); host.call("_unstuck"))


func close() -> void:
	visible = false


func is_open() -> bool:
	return visible


func _process(_delta: float) -> void:
	if visible and (_area() != _layout_area or pt != _layout_pt or Access.text_scale != _text_scale
			or size != get_viewport_rect().size):
		_rebuild(_area())


func _area() -> Rect2:
	return safe if safe.size.x > 0.0 else get_viewport_rect()


## The regular stack ends at 366 pt. Short screens keep all five actions at a 44 pt hit height.
func _rebuild(area: Rect2) -> void:
	_layout_area = area
	_layout_pt = pt
	_text_scale = Access.text_scale
	position = Vector2.ZERO
	size = get_viewport_rect().size
	for child: Node in get_children():
		remove_child(child)
		child.queue_free()
	var scrim := ColorRect.new()
	scrim.name = "Scrim"
	scrim.color = DIM
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(scrim)
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var compact := area.size.y < 366.0 * pt
	var top := 8.0 if compact else TOP
	var left_w := minf(MENU_W, area.size.x / pt * 0.48)
	var right_w := minf(CARD_W, area.size.x / pt - left_w - UiKit.GAP)
	_build_left(_model, area.position + Vector2(0.0, top * pt), left_w, compact)
	_build_card(_model, Vector2(area.end.x - right_w * pt, area.position.y + top * pt), right_w, area.size.y / pt - top)
	if Gamepad.in_use():
		_focus_pad()


## Escape, Back and the pad's B resume the game.
func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	var key := event as InputEventKey
	if Gamepad.closes(event) or (key != null and key.pressed and not key.echo
			and (key.keycode == KEY_ESCAPE or key.physical_keycode == KEY_ESCAPE)):
		resumed.emit()
		get_viewport().set_input_as_handled()
	elif event is InputEventJoypadButton and event.is_pressed():
		Gamepad.note(event)
		var focused := get_viewport().gui_get_focus_owner()
		if focused == null or not _rows.is_ancestor_of(focused):
			_focus_pad()


func _focus_pad() -> void:
	Gamepad.focus_all(_rows, pt)
	var first := _rows.get_child(0) as Button
	if first != null:
		first.grab_focus()


## Position the title and chapter independently of the six-action stack.
func _build_left(m: Dictionary, at: Vector2, width: float, compact: bool) -> void:
	_left = Control.new()
	_left.name = "Menu"
	_left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_left)
	_left.position = at
	var title_h := 30.0 if compact else 36.0
	_label(_left, "title", _pick(QuestBook.words("pause_title")), Rect2(0, 0, width, title_h),
			24.0 if compact else 30.0, UiKit.INK, 400, 1.0, 23.0 if compact else 28.0, UiKit.title_font())
	var chapter := _label(_left, "chapter", _pick(m.get("chapter", [])), Rect2(0, title_h, width, 20), 14.0, SUB, 500, 0.0, 15.0)
	_rows = VBoxContainer.new()
	_rows.name = "Rows"
	_rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Six rows (the sixth is FEEDBACK, F 21 Dec) must fit the safe height at 44 pt each: when the
	# regular layout does not, the chapter line gives its place and the gaps shrink.
	var rows_y := 58.0 if compact else 72.0
	var gap := UiKit.GAP
	var top := 8.0 if compact else TOP
	var avail := _layout_area.size.y / pt
	if top + rows_y + 6.0 * (44.0 if compact else ROW_H) + 5.0 * gap > avail:
		rows_y = title_h + 2.0
		gap = 4.0
		compact = true
	_rows.add_theme_constant_override("separation", UiKit.px(gap, pt))
	_left.add_child(_rows)
	_rows.position.y = rows_y * pt
	chapter.visible = rows_y > title_h + 2.0
	var row_size := Vector2(width, 44.0 if compact else ROW_H)
	var n := int(m.get("quests_new", 0))
	var fresh := _pick(QuestBook.fmt("pause_new", [n])) if n > 0 else ""
	_row("resume", row_size, "", true).pressed.connect(func() -> void: resumed.emit())
	_row("map", row_size, "M").pressed.connect(func() -> void: map_pressed.emit())
	_row("quests", row_size, fresh).pressed.connect(func() -> void: quests_pressed.emit())
	_row("settings", row_size).pressed.connect(func() -> void: settings_pressed.emit())
	var tow := _row("tow", row_size)
	tow.pressed.connect(func() -> void: tow_pressed.emit())
	tow.disabled = bool(m.get("flying", false))  # it lifts the car onto the nearest road, not the helicopter
	tow.modulate.a = 0.5 if tow.disabled else 1.0
	_row("feedback", row_size).pressed.connect(func() -> void: feedback_pressed.emit())


## Each action has a full-width hit and passive, independently positioned art and text.
func _row(key: String, row_size: Vector2, note := "", primary := false) -> Button:
	var b := Button.new()
	b.name = key
	b.custom_minimum_size = row_size * pt
	var kind := UiKit.Kind.PRIMARY if primary else UiKit.Kind.SECONDARY
	UiKit.style_button(b, kind, pt, 15.0, 12.0)
	if not primary:
		for state: String in ["normal", "hover"]:
			b.add_theme_stylebox_override(state, UiKit.box(RAISED, LINE2, pt, 12.0, 1.0, 0.0))
	var words := _pick(QuestBook.words("pause_" + key))
	b.accessibility_name = words
	var x := 40.0 if primary else INSET
	var note_w := minf(78.0, row_size.x * 0.26) if note != "" else 0.0
	var word_w := row_size.x - x - INSET - note_w - (6.0 if note_w > 0.0 else 0.0)  # the whole row: a 180 pt cap cut WRITE TO THE AUTHOR
	_label(b, "caption", words, Rect2(x, 0, word_w, row_size.y), 15.0, UiKit.button_ink(kind), 600, 1.2, row_size.y * 0.5 + 5.0)
	if note != "":
		var tip := _label(b, "note", note, Rect2(row_size.x - INSET - note_w, 0, note_w, row_size.y), 12.0, FAINT, 600, 0.2, row_size.y * 0.5 + 4.0)
		tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	if primary:
		b.draw.connect(func() -> void:
			var origin := Vector2(INSET, (row_size.y - 18.0) * 0.5) * pt
			var triangle := PackedVector2Array()
			for v: Vector2 in [Vector2(5, 2), Vector2(21, 12), Vector2(5, 22)]:
				triangle.append(origin + v * 0.75 * pt)
			b.draw_colored_polygon(triangle, UiKit.ON_GOLD))
	_rows.add_child(b)
	return b


## Line boxes follow mockup 08. Wrapping moves the groups below a long line together.
func _build_card(m: Dictionary, at: Vector2, width: float, limit: float) -> void:
	_card = Control.new()
	_card.name = "Now"
	_card.position = at
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_card)
	var info := Control.new()
	info.name = "Summary"
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var body := width - 2.0 * INSET
	var now: Dictionary = m.get("now", {})
	var kicker := str(now.get("kicker", _pick(QuestBook.words("pause_now"))))
	var distance := str(now.get("distance", ""))
	var distance_w := minf(90.0, body * 0.32) if distance != "" else 0.0
	_label(info, "kicker", kicker, Rect2(INSET, 16, body - distance_w - (16.0 if distance_w > 0.0 else 0.0), 16), UiKit.T_LABEL, UiKit.GOLD, 600, 1.3, 12.0)
	if distance != "":
		var metres := _label(info, "distance", distance, Rect2(width - INSET - distance_w, 12, distance_w, 24), 18.0, UiKit.INK, 600, 0.0, 18.0)
		metres.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var title := _pick(QuestBook.words("pause_free")) if now.is_empty() else str(now.get("title", ""))
	var address := _pick(QuestBook.words("pause_free_sub")) if now.is_empty() else str(now.get("sub", ""))
	var y := _wrap(info, "now_title", title, Rect2(INSET, 37, body, 27), 20.0, UiKit.INK, 600, 21.0) + 1.0
	y = _wrap(info, "destination", address, Rect2(INSET, y, body, 21), 15.0, SUB, 500, 16.0) + 8.0
	if now.has("metric"):
		var heat := float(now.get("heat", -1.0))
		var heat_colour := Access.tint(HEAT)
		if heat >= 0.0:
			var heat_w := minf(body, maxf(88.0, _advance(str(now.metric), 14.0, 600) + 2.0))
			var metric_h := 20.0 * _text_scale
			_label(info, "metric", now.metric, Rect2(INSET, y, heat_w, metric_h), 14.0, heat_colour, 600, 0.0, 15.0 * _text_scale)
			var consequence := str(now.consequence)
			if body - heat_w - 2.0 >= _advance(consequence, 14.0, 500):
				var cue := _label(info, "consequence", consequence, Rect2(INSET + heat_w + 2.0, y, body - heat_w - 2.0, metric_h), 14.0, UiKit.INK, 500, 0.0, 15.0 * _text_scale)
				cue.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
				y += metric_h + 6.0
			else:
				y = _wrap(info, "consequence", consequence, Rect2(INSET, y + metric_h, body, 20), 14.0, UiKit.INK, 500, 15.0) + 6.0
			_paint_box(info, "track", Rect2(INSET, y, body, 3), TRACK, 1.5)
			if heat > 0.0:
				_paint_box(info, "heat_fill", Rect2(INSET, y, body * heat, 3), heat_colour, 1.5)
			y += 3.0
		else:
			y = _wrap(info, "metric", now.metric, Rect2(INSET, y, body, 20), 14.0, UiKit.INK, 600)
	var condition := str(now.get("condition", ""))
	if condition != "":
		y = _wrap(info, "condition", condition, Rect2(INSET, y + 4.0, body, 20), 14.0, SUB)
	y += 17.0
	var column := (body - 12.0) / 3.0
	var lines: Array = m.get("lines", [0, 0])
	_stat(info, "zl", str(m.get("zl", 0)), INSET, y, column, UiKit.GOLD)
	_stat(info, "stars", str(m.get("stars", 0)), INSET + column + 6.0, y, column, UiKit.INK)
	_stat(info, "lines", "%d/%d" % [int(lines[0]), int(lines[1])], INSET + 2.0 * (column + 6.0), y, column, UiKit.INK)
	y += 46.0
	var next: Dictionary = m.get("next", {})
	if not next.is_empty():
		_paint_box(info, "next_rule", Rect2(INSET, y + 14.0, body, 1), LINE, 0.0)
		y = _build_preview(info, next, body, y + 28.0)
	_mount_card(info, width, y + 18.0, limit)


## The next step: a button that starts it when it can start now, else read-only words that say why.
func _build_preview(info: Control, next: Dictionary, width: float, y: float) -> float:
	var x := INSET
	var top := y
	var press: Button = null
	if next.has("step"):
		press = Button.new()
		press.name = "next"
		UiKit.style_button(press, UiKit.Kind.SECONDARY, pt, 15.0, 12.0)
		for state: String in ["normal", "hover"]:
			press.add_theme_stylebox_override(state, UiKit.box(RAISED, LINE2, pt, 12.0, 1.0, 0.0))
		press.accessibility_name = _pick(next.title)
		press.pressed.connect(func() -> void: next_pressed.emit(next.step))
		info.add_child(press)
		y += 10.0
		x += 12.0
		width -= 44.0
		press.draw.connect(func() -> void:
			var tip := Vector2(press.size.x - 16.0 * pt, press.size.y * 0.5)
			press.draw_polyline(PackedVector2Array([tip + Vector2(-6, -7) * pt, tip, tip + Vector2(-6, 7) * pt]), UiKit.INK, 2.2 * pt, true))
	var portrait := Portraits.face(str(next.get("face", "")))
	if portrait != null:
		var face := Control.new()
		face.name = "face"
		face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info.add_child(face)
		_set_rect(face, Rect2(x, y + 9.0, 44, 44))
		face.draw.connect(_draw_portrait.bind(face, portrait))
		x += 56.0
		width -= 56.0
	_label(info, "next_kicker", _pick(next.get("kicker", QuestBook.words("pause_next"))), Rect2(x, y, width, 16), UiKit.T_LABEL, UiKit.GOLD, 600, 1.3, 12.0)
	var last := _wrap(info, "next_title", _pick(next.title), Rect2(x, y + 18.0, width, 22), 15.0, UiKit.INK, 600, 16.0)
	last = _wrap(info, "next_sub", _pick(next.get("sub", [])), Rect2(x, last + 1.0, width, 19), 14.0, SUB, 500, 14.0)
	last = maxf(last, y + 53.0) if portrait != null else last
	if press != null:
		last += 10.0
		_set_rect(press, Rect2(INSET, top, width + (56.0 if portrait != null else 0.0) + 44.0, last - top))
	return last


## Cover-fit the portrait at 50% x and 20% y, then paint the 2 pt inside rim.
func _draw_portrait(face: Control, portrait: Texture2D) -> void:
	var centre := face.size * 0.5
	var ratio := Vector2.ONE * minf(portrait.get_width(), portrait.get_height()) / portrait.get_size()
	var start := (Vector2.ONE - ratio) * Vector2(0.5, 0.2)
	var outline := PackedVector2Array()
	var uv := PackedVector2Array()
	for i in 96:
		var d := Vector2.from_angle(TAU * i / 96.0)
		outline.append(centre + centre.x * d)
		uv.append(start + (Vector2.ONE + d) * 0.5 * ratio)
	face.draw_colored_polygon(outline, Color.WHITE, uv, portrait)
	face.draw_arc(centre, centre.x - pt, 0.0, TAU, 96, UiKit.GOLD, 2.0 * pt, true)


## The ticket cuts one corner and clips its 2 pt stroke to a continuous 1 pt inner outline.
## Use the reference SVG geometry until the shared ticket painter can supply these tokens.
func _mount_card(info: Control, width: float, height: float, limit: float) -> void:
	var shown := minf(height, limit)
	_card.size = Vector2(width, shown) * pt
	var path := "M14 0H%sL%s 16V%sa14 14 0 0 1 -14 14H14A14 14 0 0 1 0 %sV14A14 14 0 0 1 14 0Z" % [width - 16.0, width, shown - 14.0, shown - 14.0]
	var svg := ('''<svg xmlns="http://www.w3.org/2000/svg" width="%s" height="%s" viewBox="0 0 %s %s">
		<defs><clipPath id="ticket"><path d="%s"/></clipPath><linearGradient id="rail">
		<stop stop-color="#%s"/><stop offset=".55" stop-color="#%s"/><stop offset="1" stop-color="#%s"/>
		</linearGradient></defs><g clip-path="url(#ticket)"><path d="%s" fill="#%s"/>
		<rect x="14" y="1" width="%s" height="2" rx="1" fill="url(#rail)"/>
		<path d="%s" fill="none" stroke="#ffffff" stroke-opacity="%s" stroke-width="2"/></g></svg>'''
			% [width, shown, width, shown, path, RAIL_PINK.to_html(false), RAIL_PURPLE.to_html(false),
			RAIL_CYAN.to_html(false), path, SOLID.to_html(false), width - 30.0, path, LINE2.a])
	var paper := TextureRect.new()
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	paper.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	var image := Image.new()
	if image.load_svg_from_string(svg, pt) == OK:
		paper.texture = ImageTexture.create_from_image(image)
	_card.add_child(paper)
	paper.size = _card.size
	if height <= shown:
		_card.add_child(info)
		return
	var scroll := ScrollContainer.new()
	scroll.name = "SummaryScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_card.add_child(scroll)
	_set_rect(scroll, Rect2(0, 4, width, shown - 8.0))
	info.custom_minimum_size = Vector2(width, height - 4.0) * pt
	scroll.add_child(info)


func _stat(info: Control, key: String, value: String, x: float, y: float, width: float, colour: Color) -> void:
	var number := _label(info, key, value, Rect2(x, y, width, 29), 22.0, colour, 600, 0.0, 23.0)
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var caption := _label(info, key + "_caption", _pick(QuestBook.words("pause_" + key)), Rect2(x, y + 29.0, width, 17), UiKit.T_LABEL, FAINT, 600, 0.8, 12.0)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func _paint_box(parent: Control, key: String, rect: Rect2, colour: Color, radius: float) -> void:
	var p := Panel.new()
	p.name = key
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", UiKit.box(colour, Color.TRANSPARENT, pt, radius, 0.0, 0.0))
	parent.add_child(p)
	_set_rect(p, rect)


## Measure wrapped text before placing the rest of the ticket, using the same breaks as Label.
func _wrap(parent: Control, key: String, value: String, rect: Rect2, size_pt: float, colour: Color,
		weight := 500, baseline := -1.0) -> float:
	if value == "":
		return rect.position.y
	var line_h := rect.size.y * _text_scale
	var paragraph := TextParagraph.new()
	paragraph.width = rect.size.x * pt
	paragraph.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	paragraph.add_string(value, UiKit.font_for(weight), UiKit.px(size_pt * _text_scale, pt))
	rect.size.y = line_h
	var label := _label(parent, key, value, rect, size_pt, colour, weight, 0.0, baseline * _text_scale)
	label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_constant_override("line_spacing", 0)
	label.size.y = line_h * paragraph.get_line_count() * pt
	return rect.position.y + line_h * paragraph.get_line_count()


func _advance(value: String, size_pt: float, weight: int) -> float:
	return UiKit.font_for(weight).get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1.0, UiKit.px(size_pt * _text_scale, pt)).x / pt


func _label(parent: Control, key: String, value: String, rect: Rect2, size_pt: float, colour: Color,
		weight := 500, tracking := 0.0, baseline := -1.0, base_font: Font = null) -> Label:
	var label := Label.new()
	label.name = key
	label.text = value
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var font_size := UiKit.px(size_pt * _text_scale, pt)
	var font := FontVariation.new()
	font.base_font = base_font if base_font != null else UiKit.font_for(weight)
	font.spacing_glyph = roundi(tracking * pt)
	if baseline > 0.0:
		font.spacing_top = roundi(baseline * pt - font.base_font.get_ascent(font_size))
		font.spacing_bottom = roundi(rect.size.y * pt) - roundi(baseline * pt) - roundi(font.base_font.get_descent(font_size))
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", colour)
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	parent.add_child(label)
	_set_rect(label, rect)
	return label


func _set_rect(control: Control, rect: Rect2) -> void:
	control.position = rect.position * pt
	control.size = rect.size * pt


static func _pick(pair: Array) -> String:
	return Lang.pick(str(pair[0]), str(pair[1])) if pair.size() >= 2 else ""
