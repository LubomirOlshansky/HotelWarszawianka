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
signal quests_pressed
signal settings_pressed
signal howto_pressed

const UiKit := preload("res://scripts/ui_kit.gd")
const Lang := preload("res://scripts/lang.gd")
const Portraits := preload("res://scripts/portraits.gd")
const Gamepad := preload("res://scripts/gamepad.gd")
const QuestBook := preload("res://scripts/quest_book.gd")
const PhoneRules := preload("res://scripts/phone_rules.gd")

## The mock's sizes, in points.
const MENU_W := 300.0
const CARD_W := 330.0
const TOP := 22.0
const ROW_H := 48.0
## The dim over the city: the mock darkens it to about a third (no blur: a blur pass costs a
## full-screen copy on the phone).
const DIM := Color(UiKit.SCRIM, 0.72)

var pt := 1.0
var safe := Rect2()

var _left: VBoxContainer
var _card: PanelContainer
var _rows: VBoxContainer
var _info: VBoxContainer


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	set_anchors_preset(Control.PRESET_TOP_LEFT)


## Shows the pause screen for `m`: chapter ([pl, en] or empty), now ({title, sub} strings, or empty:
## free driving), zl, stars, lines ([done, all]), next ({title, sub: [pl, en], face}), quests_new.
func open(m: Dictionary) -> void:
	position = Vector2.ZERO
	size = get_viewport_rect().size
	for c in get_children():
		remove_child(c)
		c.queue_free()
	var scrim := ColorRect.new()
	scrim.name = "Scrim"
	scrim.color = DIM
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(scrim)
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_left(m)
	_build_card(m)
	visible = true
	_place()
	_place.call_deferred()  # again once the wrapped lines know their width: the ticket hugs them
	if Gamepad.in_use():
		_focus_pad()


## The model for `open` from main.gd's systems (read only, duck-typed as phone.gd reads `m`): the
## story's chapter line, the status ticket's run, the wallet, the story lines done, the phone's
## CO TERAZ? suggestion and the quests the map's book marks new.
static func model_of(m: Node) -> Dictionary:
	var out := {"zl": 0, "stars": 0, "lines": [0, 0], "quests_new": 0}
	var wallet: Variant = m.get("wallet")
	var stories: Variant = m.get("stories")
	var hud: Variant = m.get("hud")
	if wallet != null:
		out["zl"] = int(wallet.zl)
		out["stars"] = int(wallet.respect)
		var ids := QuestBook.StoryArc.ids()
		var done := 0
		for id: String in ids:
			if QuestBook.StoryArc.is_done(id, wallet.intro, wallet.jobs):
				done += 1
		out["lines"] = [done, ids.size()]
		if stories != null:
			out["chapter"] = stories.star_facts(false).get("story_line", [])
	if hud != null:
		out["now"] = hud.status_now()
		if hud.full_map != null:
			out["quests_new"] = QuestBook.new_count(hud.full_map.book)
	var phone: Variant = m.get("phone")
	if phone != null:
		out["next"] = PhoneRules.next_of(phone.facts())
	return out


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
	quests_pressed.connect(func() -> void:
		leave.call()
		host.call("_open_full_map")
		var hud: Variant = host.get("hud")
		if hud != null and hud.full_map_open():
			hud.full_map.open_screen(QuestBook.first_tab(hud.full_map.tabs)))
	settings_pressed.connect(func() -> void: leave.call(); host.call("_open_settings"))
	howto_pressed.connect(func() -> void:
		leave.call()
		var hud: Variant = host.get("hud")
		host.call("_open_settings")
		if hud != null and hud.settings_open() and hud.settings_panel.page() != "howto":
			hud.settings_panel.show_howto())


func close() -> void:
	visible = false


func is_open() -> bool:
	return visible


func _process(_delta: float) -> void:
	var vp := get_viewport_rect().size
	if visible and size != vp:
		size = vp
		_place()


func _place() -> void:
	var area := safe if safe.size.x > 0.0 else Rect2(Vector2.ZERO, get_viewport_rect().size)
	if _left != null:
		_left.position = area.position + Vector2(0.0, TOP * pt)
		_left.size = Vector2(MENU_W * pt, 0.0)
	if _card != null:
		var w := minf(CARD_W * pt, area.size.x - MENU_W * pt - 24.0 * pt)
		_card.size = Vector2(w, 0.0)
		_card.position = Vector2(area.end.x - w, area.position.y + TOP * pt)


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


# --- the left column ------------------------------------------------------------------------------

func _build_left(m: Dictionary) -> void:
	_left = VBoxContainer.new()
	_left.name = "Menu"
	_left.add_theme_constant_override("separation", 0)
	add_child(_left)
	var head := Label.new()
	head.name = "title"
	head.text = _pick(QuestBook.words("pause_title"))
	head.add_theme_font_override("font", UiKit.title_font())
	head.add_theme_font_size_override("font_size", UiKit.px(30.0, pt))
	head.add_theme_color_override("font_color", UiKit.INK)
	_left.add_child(head)
	var chapter: Array = m.get("chapter", [])
	if not chapter.is_empty() and _pick(chapter) != "":
		var ch := Label.new()
		ch.name = "chapter"
		ch.text = _pick(chapter)
		ch.add_theme_font_override("font", UiKit.font_for(500))
		ch.add_theme_font_size_override("font_size", UiKit.px(14.0, pt))
		ch.add_theme_color_override("font_color", UiKit.SUB)
		ch.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		ch.clip_text = true
		_left.add_child(ch)
	var gap := Control.new()
	gap.custom_minimum_size.y = 16.0 * pt
	_left.add_child(gap)
	_rows = VBoxContainer.new()
	_rows.name = "Rows"
	_rows.add_theme_constant_override("separation", UiKit.px(8.0, pt))
	_left.add_child(_rows)
	var n := int(m.get("quests_new", 0))
	_row("resume", QuestBook.words("pause_resume"), "", true).pressed.connect(func() -> void: resumed.emit())
	_row("map", QuestBook.words("pause_map"), "M").pressed.connect(func() -> void: map_pressed.emit())
	var fresh := QuestBook.fmt("pause_new", [n]) if n > 0 else ["", ""]
	_row("quests", QuestBook.words("pause_quests"), _pick(fresh)).pressed.connect(func() -> void: quests_pressed.emit())
	_row("settings", QuestBook.words("pause_settings"), "").pressed.connect(func() -> void: settings_pressed.emit())
	_row("howto", QuestBook.words("pause_howto"), "").pressed.connect(func() -> void: howto_pressed.emit())


## One menu row: the word in capitals on the left, a small note (a key, "3 nowe") on the right.
func _row(name_: String, words: Array, note: String, primary := false) -> Button:
	var b := Button.new()
	b.name = name_
	b.text = _pick(words)
	b.focus_mode = Control.FOCUS_ALL
	b.custom_minimum_size = Vector2(MENU_W * pt, ROW_H * pt)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	UiKit.style_button(b, UiKit.Kind.PRIMARY if primary else UiKit.Kind.SECONDARY, pt, 15.0)
	for st in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var box := b.get_theme_stylebox(st)
		if box != null:
			box = box.duplicate()
			box.content_margin_left = 18.0 * pt
			box.content_margin_right = 18.0 * pt
			b.add_theme_stylebox_override(st, box)
	b.add_theme_font_override("font", UiKit.caps_font(700, 1.2, pt))
	if note != "":
		var s := Label.new()
		s.name = "note"
		s.text = note
		s.mouse_filter = Control.MOUSE_FILTER_IGNORE
		s.add_theme_font_override("font", UiKit.font_for(600))
		s.add_theme_font_size_override("font_size", UiKit.px(12.0, pt))
		s.add_theme_color_override("font_color", Color(UiKit.ON_GOLD, 0.7) if primary else UiKit.FAINT)
		s.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		s.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		b.add_child(s)
		s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		s.offset_right = -18.0 * pt
	_rows.add_child(b)
	return b


# --- the ticket on the right ----------------------------------------------------------------------

func _build_card(m: Dictionary) -> void:
	_card = PanelContainer.new()
	_card.name = "Now"
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pad := StyleBoxEmpty.new()
	pad.content_margin_left = 18.0 * pt
	pad.content_margin_right = 18.0 * pt
	pad.content_margin_top = 16.0 * pt
	pad.content_margin_bottom = 16.0 * pt
	_card.add_theme_stylebox_override("panel", pad)
	_card.draw.connect(func() -> void: UiKit.draw_ticket_v3(_card, _card.size, pt, true))
	add_child(_card)
	_info = VBoxContainer.new()
	_info.add_theme_constant_override("separation", 0)
	_info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.add_child(_info)
	var k := _text(_pick(QuestBook.words("pause_now")), 11.0, UiKit.GOLD)
	k.add_theme_font_override("font", UiKit.caps_font(700, 1.3, pt))
	_info.add_child(k)
	var now: Dictionary = m.get("now", {})
	var title := str(now.get("title", "")) if not now.is_empty() else _pick(QuestBook.words("pause_free"))
	var sub := str(now.get("sub", "")) if not now.is_empty() else _pick(QuestBook.words("pause_free_sub"))
	var t := _text(title, 20.0, UiKit.INK, 700)
	t.name = "now_title"
	_info.add_child(_space(4.0))
	_info.add_child(t)
	if sub != "":
		var s := _text(sub, 14.0, UiKit.SUB)
		s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		s.max_lines_visible = 2
		_info.add_child(s)
	_info.add_child(_rule())
	var nums := HBoxContainer.new()
	nums.add_theme_constant_override("separation", UiKit.px(8.0, pt))
	nums.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_info.add_child(nums)
	var lines: Array = m.get("lines", [0, 0])
	_number(nums, "zl", str(int(m.get("zl", 0))), QuestBook.words("pause_zl"), UiKit.GOLD)
	_number(nums, "stars", str(int(m.get("stars", 0))), QuestBook.words("pause_stars"), UiKit.INK)
	_number(nums, "lines", "%d/%d" % [int(lines[0]), int(lines[1])], QuestBook.words("pause_lines"), UiKit.INK)
	var nx: Dictionary = m.get("next", {})
	if nx.is_empty():
		return
	_info.add_child(_rule())
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", UiKit.px(10.0, pt))
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_info.add_child(row)
	var who := str(nx.get("face", ""))
	if who != "":
		var face := Portraits.badge(36.0 * pt)
		Portraits.set_badge(face, who, nx.get("colour", UiKit.GOLD))
		face.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(face)
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", 0)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(words)
	var nt := _text(_pick(QuestBook.fmt("pause_next", [_pick(nx.get("title", ["", ""]))])), 14.0, UiKit.INK, 700)
	nt.name = "next_title"
	words.add_child(nt)
	var ns := _pick(nx.get("sub", ["", ""]))
	if ns != "":
		words.add_child(_text(ns, 12.5, UiKit.SUB))


## A number over its small capital word, in a third of the ticket.
func _number(parent: HBoxContainer, name_: String, value: String, words: Array, colour: Color) -> void:
	var col := VBoxContainer.new()
	col.name = name_
	col.add_theme_constant_override("separation", 0)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(col)
	var v := _text(value, 22.0, colour, 800)
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(v)
	var w := _text(_pick(words), 11.0, UiKit.FAINT)
	w.add_theme_font_override("font", UiKit.caps_font(600, 0.8, pt))
	w.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(w)


func _text(s: String, size_pt: float, colour: Color, weight := 500) -> Label:
	var l := Label.new()
	l.text = s
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("font", UiKit.font_for(weight))
	l.add_theme_font_size_override("font_size", UiKit.px(size_pt, pt))
	l.add_theme_color_override("font_color", colour)
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	return l


func _space(h: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size.y = h * pt
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


## The thin line between the ticket's three parts (14 pt above and below).
func _rule() -> Control:
	var c := Control.new()
	c.custom_minimum_size.y = 29.0 * pt
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func() -> void:
		var y := c.size.y * 0.5
		c.draw_line(Vector2(0, y), Vector2(c.size.x, y), UiKit.EDGE, maxf(1.0, pt * 0.5)))
	return c


func _pick(pair: Array) -> String:
	return Lang.pick(str(pair[0]), str(pair[1])) if pair.size() >= 2 else ""
