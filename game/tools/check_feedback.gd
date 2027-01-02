extends SceneTree
## In-game feedback (feedback.gd, F 2026-11-21): the payload and the checks are pure.
##   - the payload carries the message, the subject, the source, build, device, place and language,
##     and the email only when there is one; a message is cut at MESSAGE_MAX;
##   - a message under MESSAGE_MIN characters and a bad email are refused, an empty email is fine;
##   - the form url is the Formspree "In-game feedback" form over https;
##   - every reason has words in both languages;
##   - every answer to SEND is on the screen, whole, on the small screens, with the keyboard
##     down and up (2027-01-01: it was the form's last line, below the card's edge).
## Prints `check_feedback: OK` (exit 0) or the problems (exit 1). No map, no network.
##   godot --headless --path game --script res://tools/check_feedback.gd

const Feedback := preload("res://scripts/feedback.gd")
const Lang := preload("res://scripts/lang.gd")
const SettingsPanel := preload("res://scripts/settings_panel.gd")
const PlayStats := preload("res://scripts/play_stats.gd")
const ScreenPoints := preload("res://scripts/screen_points.gd")
## The SE (the fewest points), the two windows the fault was seen in, a small Android.
const SCREENS := [Vector2i(1334, 750), Vector2i(1000, 563), Vector2i(1266, 585), Vector2i(1170, 540)]
const KEYBOARD_PT := 200.0  # a phone's keyboard in landscape, about

var problems: Array[String] = []


func _initialize() -> void:
	await process_frame
	var p := Feedback.payload("  It crashes at Rondo  ", "", "Śródmieście · car at 1, 2", "English", "v1", "iPhone")
	for k in ["message", "_subject", "source", "build", "device", "where", "language"]:
		if not p.has(k):
			problems.append("payload lacks %s" % k)
	# Fix 3a (2026-12-10): the level drawn, the fps and the GPU go along when given; the build is the stamp's whole name.
	var lp := Feedback.payload("hello", "", "", "", "0.1 (20, abc1234)", "", {"quality": "Low", "fps": 30, "gpu": "adreno_610", "x": 1})
	if lp.get("quality") != "Low" or int(lp.get("fps", 0)) != 30 or lp.get("gpu") != "adreno_610" or lp.has("x") \
			or not str(lp.get("device")).ends_with("quality Low · fps 30 · gpu adreno_610"):
		problems.append("the payload's quality, fps and gpu: %s" % lp)
	if p.has("quality") or p.has("fps") or p.has("gpu"):
		problems.append("a payload with no look carries quality/fps/gpu")
	var look := Feedback.look()
	if not (look.has("quality") and look.has("fps") and look.has("gpu")):
		problems.append("Feedback.look() lacks quality, fps or gpu: %s" % look)
	if Feedback._build_name() != PlayStats.build_name():
		problems.append("the card's build is not play_stats.gd build_name: %s" % Feedback._build_name())
	if p.get("message") != "It crashes at Rondo":
		problems.append("the message is not trimmed")
	if p.has("email"):
		problems.append("an empty email is sent")
	if not Feedback.payload("hello", " a@b.pl ", "", "", "", "").has("email"):
		problems.append("a given email is lost")
	if Feedback.payload("x".repeat(Feedback.MESSAGE_MAX + 50), "", "", "", "", "")["message"].length() != Feedback.MESSAGE_MAX:
		problems.append("a long message is not cut")
	if Feedback.accepts("hi", "") != "short":
		problems.append("a two-letter message is accepted")
	if Feedback.accepts("works fine", "") != "":
		problems.append("a good message with no email is refused")
	for bad in ["abc", "a@b", "a b@c.pl", "@c.pl", "a@c."]:
		if Feedback.accepts("works fine", bad) != "email":
			problems.append("email '%s' is accepted" % bad)
	if Feedback.accepts("works fine", "me@example.com") != "":
		problems.append("a good email is refused")
	if not (Feedback.FORM_URL in [Feedback.OWN_URL] or Feedback.FORM_URL.begins_with("https://formspree.io/f/")):
		problems.append("the form url is neither the Formspree form nor our own https endpoint")
	if not Feedback.OWN_URL.begins_with("https://aroundwarsaw.app/api/"):
		problems.append("OWN_URL is not on aroundwarsaw.app/api")
	for r in ["short", "email", "wait", "fail", "sending", "ok"]:
		for code in [Lang.PL, Lang.EN]:
			Lang.code = code
			if Feedback.reason_words(r) == "":
				problems.append("no words for %s in %s" % [r, code])
	await _check_card()
	await _check_answers()
	if problems.is_empty():
		print("check_feedback: OK")
		quit(0)
	else:
		for q in problems:
			print("  " + q)
		print("check_feedback: %d problem(s)" % problems.size())
		quit(1)


## Reopen the same card in another language, then finish a slow send and back out with the pad.
func _check_card() -> void:
	var panel := SettingsPanel.new()
	panel.safe = Rect2(Vector2.ZERO, root.get_visible_rect().size)
	root.add_child(panel)
	panel.open({})
	Lang.set_code(Lang.PL)
	panel._open_feedback()
	var card: Control = panel._feedback
	card.close()
	Lang.set_code(Lang.EN)
	panel._open_feedback()
	if card._text.placeholder_text != Feedback.w("placeholder") or card._send.text != Feedback.w("send"):
		problems.append("C18: reopening the feedback card keeps its Polish form labels")
	# The loopback proxy keeps this test from posting a live report.
	card._http.set_https_proxy("127.0.0.1", 1)
	card._text.text = "Message already sent"
	card.send()
	if not card._send.disabled:
		problems.append("C19 setup: the request did not start")
	var edited: bool = card._text.editable
	if edited:
		card._text.text += " with a newer edit"
	card._http.cancel_request()
	card._on_done(HTTPRequest.RESULT_SUCCESS, 200, PackedStringArray(), PackedByteArray())
	if not card._text.editable:
		problems.append("C19: the form should be editable after a successful POST")
	var want := "Message already sent with a newer edit" if edited else ""
	if card._text.text != want:
		problems.append("C19: a successful POST erases text typed after Send")
	var back := InputEventJoypadButton.new()
	back.button_index = JOY_BUTTON_START
	back.pressed = true
	root.push_input(back)
	if not panel.visible or card.visible:
		problems.append("C20: pad Start closes Settings underneath the open feedback card")
	back.button_index = JOY_BUTTON_B
	root.push_input(back)
	if panel.visible:
		problems.append("C20: pad B should close Settings once feedback is dismissed")
	panel.open({})
	panel._open_feedback()
	card._text.text = "A draft reply"
	card._text.grab_focus()
	var shade := card.get_child(0) as ColorRect
	var press := InputEventMouseButton.new()
	press.pressed = true
	for button: MouseButton in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		press.button_index = button
		shade.gui_input.emit(press)
	if not card.visible or card._text.text != "A draft reply":
		problems.append("MENU-05: scrolling beside Feedback closes the card or loses the draft")
	card.open()
	card._text.grab_focus()
	press.button_index = MOUSE_BUTTON_LEFT
	shade.gui_input.emit(press)
	if not card.visible:
		problems.append("MENU-05: the first click beside a focused draft should release focus")
	shade.gui_input.emit(press)
	if card.visible:
		problems.append("MENU-05: the second click beside Feedback should close it")
	card.open()
	panel.close()
	if card.visible:
		problems.append("C20: closing Settings leaves its feedback card open")
	panel.free()
	await _check_settings_feedback_bounds()


## Open cards track changes to the Settings safe area, including on reuse.
func _check_settings_feedback_bounds() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(1280, 720)
	vp.disable_3d = true
	root.add_child(vp)
	var panel := SettingsPanel.new()
	panel.safe = Rect2(0.0, 0.0, 1280.0, 720.0)
	vp.add_child(panel)
	panel.open({})
	panel.open_feedback()
	var card := panel._feedback
	var safe := Rect2(0.0, 0.0, 640.0, 360.0)
	panel.safe = safe
	for reopening: bool in [false, true]:
		if reopening:
			card.close()
			panel.open_feedback()
		await _frames(2)
		var close := card.find_child("close", true, false) as Control
		for item: Control in [card._card, card._send, close]:
			if not safe.grow(0.5).encloses(item.get_global_rect()):
				problems.append("MENU-06: resized Feedback leaves %s outside the safe area (reopening %s)" % [item.name, reopening])
		if not safe.grow(0.5).encloses(panel.card_rect()):
			problems.append("MENU-06: resized Settings is outside the safe area (reopening %s)" % reopening)
	vp.free()


## Sends (never to the network) and reads where the answer landed.
func _check_answers() -> void:
	for screen: Vector2i in SCREENS:
		var vp := SubViewport.new()
		vp.size = screen
		vp.disable_3d = true
		root.add_child(vp)
		var m := ScreenPoints.measure(Vector2(screen))
		var card: Control = Feedback.new()
		card.pt = m["pt"]
		card.safe = m["safe"]
		vp.add_child(card)
		for code in [Lang.PL, Lang.EN]:
			Lang.set_code(code)
			for keyboard: float in [0.0, KEYBOARD_PT * float(m["pt"])]:
				for answer: String in ["short", "email", "wait", "sending", "fail", "ok"]:
					card.open()
					card._http.set_https_proxy("127.0.0.1", 1)  # a loopback proxy: nothing is posted
					card._last_send_ms = Time.get_ticks_msec() if answer == "wait" else -1000000
					card._email.text = "abc" if answer == "email" else ""
					card._text.text = "" if answer == "short" else "It does not turn"
					card.fake_keyboard = keyboard
					await _frames(3)
					card.send()
					card._http.cancel_request()  # before the dead proxy answers
					if answer == "ok":
						card._on_done(HTTPRequest.RESULT_SUCCESS, 200, PackedStringArray(), PackedByteArray())
					elif answer == "fail":
						card._status.text = Feedback.reason_words("fail")  # _on_done would warn, which fails verify.sh
					card.fake_keyboard = keyboard  # a good send puts the keyboard away; the player may tap back in
					await _frames(4)
					_check_answer(card, Feedback.reason_words(answer), Vector2(screen), keyboard,
							"%s on %dx%d, %s, keyboard %s" % [answer, screen.x, screen.y, code, "up" if keyboard > 0.0 else "down"])
		vp.free()


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _check_answer(card: Control, words: String, screen: Vector2, keyboard: float, tag: String) -> void:
	var status: Label = card._status
	if status.text != words or not status.is_visible_in_tree():
		problems.append("%s: the answer is not shown ('%s')" % [tag, status.text])
		return
	var r := status.get_global_rect()
	var room: Rect2 = Rect2(Vector2.ZERO, Vector2(screen.x, screen.y - keyboard)).intersection(card._card.get_global_rect())
	var p := status.get_parent() as Control
	while p != card:
		if p.clip_contents:
			room = room.intersection(p.get_global_rect())
		p = p.get_parent() as Control
	if not room.grow(0.5).encloses(r) or status.get_visible_line_count() < status.get_line_count():
		problems.append("%s: the answer %s is outside what is seen %s" % [tag, r, room])
