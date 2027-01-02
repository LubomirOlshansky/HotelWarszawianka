## In-game feedback (F 2026-11-21): Settings → the gold button at the top of the first tab opens this card; the player writes a
## message (and, if they like, an email to be answered at), and it is posted as JSON to the
## Formspree form "In-game feedback" of the Around Warsaw project, which mails it to the author.
## The payload carries the build, the device model, the language and where in the city the player
## was (`where`, from main.gd `_settings_state`), and nothing else: no name, no save, no ids.
## The form id is public by design (it only accepts posts); it lives here, the one place that
## knows it (the website's forms have their own, site/src/index.html).
## `payload` and `accepts` are pure (game/tools/check_feedback.gd); `send` needs the tree.
extends Control

const UiKit := preload("res://scripts/ui_kit.gd")
const Lang := preload("res://scripts/lang.gd")
const PlayStats := preload("res://scripts/play_stats.gd")
const Tiers := preload("res://scripts/tiers.gd")

signal closed

const WORDS := "res://data/feedback.json"
## Where the card posts: the site's own Worker (site/forms.js, D1 + email). The Formspree form
## "In-game feedback" (maeodgey) took the same JSON before the Worker was deployed (2026-11-21).
const OWN_URL := "https://aroundwarsaw.app/api/feedback"
const FORM_URL := OWN_URL
const MESSAGE_MIN := 3
const MESSAGE_MAX := 2000
const EMAIL_MAX := 200
## Seconds between two sends: a double tap or a loop of presses sends once.
const GAP := 20.0

## "where" (a district, the position and the vehicle), set by the settings panel before `open`.
var where := ""
var pt := 1.0
var safe := Rect2()
## check_feedback.gd stands a phone's keyboard in here (viewport units); 0 in the game.
var fake_keyboard := 0.0

var _http: HTTPRequest
var _text: TextEdit
var _email: LineEdit
var _status: Label
var _send: Button
var _card: PanelContainer
var _form_scroll: ScrollContainer
var _form: VBoxContainer
var _lead: Label
var _note: Label
var _last_send_ms := -1000000
var _built_lang := ""
var _sent_text := ""


## The JSON body Formspree gets. `email` stays out when it is empty (Formspree then has no reply-to).
## `look` (fix 3a, 2026-12-10): the quality level drawn, the frame rate and the GPU slug
## (`look()`), added as their own keys and at the end of `device`; {} adds nothing.
static func payload(message: String, email: String, where_: String, lang: String, build: String, device: String,
		look := {}) -> Dictionary:
	var d := {
		"message": message.strip_edges().left(MESSAGE_MAX),
		"_subject": "Around Warsaw: in-game feedback",
		"source": "in-game",
		"build": build,
		"device": device,
		"where": where_,
		"language": lang,
	}
	var said: PackedStringArray = []
	for k: String in ["quality", "fps", "gpu"]:
		if look.has(k):
			d[k] = look[k]
			said.append("%s %s" % [k, str(look[k])])
	# The site's Worker (site/forms.js) keeps only the fields it knows (build, device, where, ...):
	# the look rides in `device` too, so it reaches the author before the Worker learns the new keys.
	if not said.is_empty():
		d["device"] = "%s · %s" % [device, " · ".join(said)]
	var mail := email.strip_edges().left(EMAIL_MAX)
	if mail != "":
		d["email"] = mail
	return d


## Null when the message and email may be sent, else the reason as "short" (a key for `reason_words`).
static func accepts(message: String, email: String) -> String:
	if message.strip_edges().length() < MESSAGE_MIN:
		return "short"
	var mail := email.strip_edges()
	if mail != "" and (mail.length() > EMAIL_MAX or not _looks_like_email(mail)):
		return "email"
	return ""


static func _looks_like_email(s: String) -> bool:
	if s.contains(" "):
		return false
	var at := s.find("@")
	return at > 0 and s.rfind(".") > at + 1 and not s.ends_with(".")


## The card's words in the player's language (data/feedback.json: {key: {pl, en}}).
static func w(key: String) -> String:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(WORDS))
	var row: Variant = (d as Dictionary).get(key) if d is Dictionary else null
	if not row is Dictionary:
		push_warning("feedback.gd: no words for '%s'" % key)
		return ""
	return Lang.pick(str((row as Dictionary).get("pl", "")), str((row as Dictionary).get("en", "")))


static func reason_words(reason: String) -> String:
	match reason:
		"short":
			return w("short")
		"email":
			return w("email")
		"wait":
			return w("wait")
		"fail":
			return w("fail")
		"sending":
			return w("sending")
		"ok":
			return w("ok")
	return ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # the settings card pauses the tree; the post must go on


func _px(points: float) -> int:
	return UiKit.px(points, pt)


## Astra bug hunt 2026-12-07 C18: a reused card opens with the current language's labels.
func open() -> void:
	if _built_lang != Lang.code:
		for child: Node in get_children():
			remove_child(child)
			child.queue_free()
		_build()
	_text.text = ""
	_status.text = ""
	_send.disabled = false
	visible = true
	_form_scroll.scroll_vertical = 0
	_layout()
	_text.grab_focus()


func close() -> void:
	_hide_keyboard()
	if _http != null:
		_http.cancel_request()
	visible = false
	closed.emit()


## Puts the on-screen keyboard away (F 2026-11-22: it covered the card and there was no way out).
func _hide_keyboard() -> void:
	if _text != null:
		_text.release_focus()
	if _email != null:
		_email.release_focus()
	if DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):
		DisplayServer.virtual_keyboard_hide()


## The keyboard's height in viewport units (0 on desktop and when it is down).
func _keyboard_height() -> float:
	if fake_keyboard > 0.0:
		return fake_keyboard
	# Desktop and headless have no on-screen keyboard (and warn when asked about one).
	if not DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):
		return 0.0
	var kb := float(DisplayServer.virtual_keyboard_get_height())
	if kb <= 0.0:
		return 0.0
	var win := maxf(float(DisplayServer.window_get_size().y), 1.0)
	return kb * get_viewport().get_visible_rect().size.y / win


func _process(_delta: float) -> void:
	if visible and _built_lang != "":
		_layout()


## Above the keyboard, the form can scroll while the header keeps its full-size actions.
func _layout() -> void:
	var vp := get_viewport().get_visible_rect().size
	var area := safe if safe.has_area() else Rect2(Vector2.ZERO, vp)
	var kb := _keyboard_height()
	var compact := kb > 0.0
	if compact:
		var bottom := minf(area.end.y, vp.y - kb)
		area.size.y = maxf(bottom - area.position.y, 0.0)
	var focused := get_viewport().gui_get_focus_owner()
	var was_compact := not _lead.visible
	if compact != was_compact:
		_card.add_theme_stylebox_override("panel", _panel(6.0 if compact else 14.0))
	_lead.visible = not compact
	_note.visible = not compact
	_status.visible = _status.text != ""
	# With an answer up the message box gives its room away, so the note under it stays whole.
	_text.custom_minimum_size.y = (52.0 if compact else 80.0 if _status.visible else 100.0) * pt
	var header := _card.get_combined_minimum_size()  # the title row, the buttons and the answer
	var height := minf(header.y + _form.get_combined_minimum_size().y, area.size.y - 12.0 * pt)
	_card.size = Vector2(minf(440.0 * pt, area.size.x - 24.0 * pt), maxf(header.y, height))
	var pos := area.get_center() - _card.size * 0.5
	if compact:
		pos.y = area.position.y + clampf(area.size.y - _card.size.y, 0.0, 6.0 * pt)
	_card.position = pos
	if compact and not was_compact and (focused == _email or focused == _text):
		_form_scroll.ensure_control_visible.call_deferred(focused)


## The card, not see-through: the settings behind it showed through the message box.
func _panel(margin: float) -> StyleBoxFlat:
	var s := UiKit.card(pt, margin)
	s.bg_color.a = 1.0
	return s


## A writing field with room between its edge and the words.
func _field(edit: Control) -> void:
	var s := UiKit.row(pt, false, 8.0)
	edit.add_theme_stylebox_override("normal", s)


func _build() -> void:
	_built_lang = Lang.code
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var shade := ColorRect.new()
	shade.color = UiKit.SCRIM
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	# A tap beside the card puts the keyboard away first, and closes the card when it is already down.
	shade.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			if _keyboard_height() > 0.0 or _text.has_focus() or _email.has_focus():
				_hide_keyboard()
			else:
				close())
	add_child(shade)
	_card = PanelContainer.new()
	_card.add_theme_stylebox_override("panel", _panel(14.0))
	_card.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_card)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", _px(8))
	_card.add_child(col)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", _px(8))
	col.add_child(head)
	var title := _label(w("title"), 20.0, UiKit.GOLD)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(title)
	_send = Button.new()
	_send.name = "send"
	_send.text = w("send")
	_send.custom_minimum_size = Vector2.ONE * UiKit.HIT_MIN * pt
	UiKit.style_button(_send, UiKit.Kind.PRIMARY, pt, UiKit.T_META)
	_send.custom_minimum_size.x = _send.get_minimum_size().x + 24.0 * pt  # room beside the word
	_send.pressed.connect(send)
	head.add_child(_send)
	var back := Button.new()
	back.name = "close"
	back.text = "✕"
	back.custom_minimum_size = Vector2.ONE * UiKit.HIT_MIN * pt
	UiKit.style_button(back, UiKit.Kind.SECONDARY, pt, 18.0)
	back.pressed.connect(close)
	head.add_child(back)

	# The answer to SEND sits under the buttons, outside the scrolled form: as the form's last line
	# it was below the card's edge on a small screen and SEND seemed to do nothing (2027-01-01).
	_status = _label("", UiKit.T_META, UiKit.GOLD)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.visible = false
	col.add_child(_status)

	_form_scroll = ScrollContainer.new()
	_form_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_form_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_form_scroll.follow_focus = true
	col.add_child(_form_scroll)
	_form = VBoxContainer.new()
	_form.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_form.add_theme_constant_override("separation", _px(8.0))
	var gutter := MarginContainer.new()  # keeps the fields off the scroll bar
	gutter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gutter.add_theme_constant_override("margin_right", _px(8.0))
	gutter.add_theme_constant_override("margin_left", _px(3.0))  # the focused field's edge
	_form_scroll.add_child(gutter)
	gutter.add_child(_form)

	_lead = _label(w("lead"), UiKit.T_META, UiKit.SUB)
	_lead.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_form.add_child(_lead)

	_text = TextEdit.new()
	_text.placeholder_text = w("placeholder")
	_text.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_text.custom_minimum_size = Vector2(0.0, 100.0 * pt)
	_text.add_theme_font_size_override("font_size", _px(15.0))
	_text.text_changed.connect(func():
		if _text.text.length() > MESSAGE_MAX:
			_text.text = _text.text.left(MESSAGE_MAX))
	_field(_text)
	_form.add_child(_text)

	_email = LineEdit.new()
	_email.placeholder_text = w("email_placeholder")
	_email.max_length = EMAIL_MAX
	_email.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_EMAIL_ADDRESS
	_email.custom_minimum_size.y = UiKit.HIT_MIN * pt
	_email.add_theme_font_size_override("font_size", _px(15.0))
	_email.text_submitted.connect(func(_t: String): _hide_keyboard())  # the return key puts the keyboard away
	_field(_email)
	_form.add_child(_email)

	_note = _label(w("note"), UiKit.T_META, UiKit.FAINT)
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_form.add_child(_note)

	_http = HTTPRequest.new()
	_http.timeout = 15.0
	_http.process_mode = Node.PROCESS_MODE_ALWAYS
	_http.request_completed.connect(_on_done)
	add_child(_http)


func _label(s: String, points: float, colour: Color) -> Label:
	var l := Label.new()
	l.text = s
	l.add_theme_font_size_override("font_size", _px(points))
	l.add_theme_color_override("font_color", colour)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Checks, then posts. The status line says what happened.
func send() -> void:
	var reason := accepts(_text.text, _email.text)
	if reason == "" and Time.get_ticks_msec() - _last_send_ms < int(GAP * 1000.0):
		reason = "wait"
	if reason != "":
		_status.text = reason_words(reason)
		return
	var body := JSON.stringify(payload(_text.text, _email.text, where, Lang.code, _build_name(), _device(), look()))
	var err := _http.request(FORM_URL, PackedStringArray(["Content-Type: application/json", "Accept: application/json"]),
			HTTPClient.METHOD_POST, body)
	if err != OK:
		push_warning("feedback.gd: request failed to start (%d)" % err)
		_status.text = reason_words("fail")
		return
	_last_send_ms = Time.get_ticks_msec()
	_sent_text = _text.text
	_hide_keyboard()
	_send.disabled = true
	_status.text = reason_words("sending")


func _on_done(result: int, code: int, _headers: PackedStringArray, _body: PackedByteArray) -> void:
	_send.disabled = false
	if result == HTTPRequest.RESULT_SUCCESS and code >= 200 and code < 300:
		_status.text = reason_words("ok")
		# Astra bug hunt 2026-12-07 C19: keep any draft edited after the POST began.
		if _text.text == _sent_text:
			_text.clear()
	else:
		push_warning("feedback.gd: post failed (result %d, http %d)" % [result, code])
		_last_send_ms = -1000000  # a failed post may be tried again at once
		_status.text = reason_words("fail")


## The whole build name, "0.1 (20, 839dfd2)" (play_stats.gd build_name, the export's stamp); it
## was project.godot's version alone ("0.1") before fix 3a.
static func _build_name() -> String:
	return PlayStats.build_name()


## The level drawn (Tiers.level, set by main.gd _set_quality), the frames per second now and the GPU.
static func look() -> Dictionary:
	var lv := Tiers.level
	return {"quality": Tiers.name_of(lv) if lv >= 0 and lv < Tiers.NAMES.size() else str(lv),
			"fps": roundi(Engine.get_frames_per_second()),
			"gpu": PlayStats.gpu_slug(RenderingServer.get_video_adapter_name())}


static func _device() -> String:
	return "%s · %s %s" % [OS.get_model_name(), OS.get_name(), OS.get_version()]
