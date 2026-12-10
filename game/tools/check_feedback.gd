extends SceneTree
## In-game feedback (feedback.gd, F 2026-11-21): the payload and the checks are pure.
##   - the payload carries the message, the subject, the source, build, device, place and language,
##     and the email only when there is one; a message is cut at MESSAGE_MAX;
##   - a message under MESSAGE_MIN characters and a bad email are refused, an empty email is fine;
##   - the form url is the Formspree "In-game feedback" form over https;
##   - every reason has words in both languages.
## Prints `check_feedback: OK` (exit 0) or the problems (exit 1). No map, no network.
##   godot --headless --path game --script res://tools/check_feedback.gd

const Feedback := preload("res://scripts/feedback.gd")
const Lang := preload("res://scripts/lang.gd")
const SettingsPanel := preload("res://scripts/settings_panel.gd")
const PlayStats := preload("res://scripts/play_stats.gd")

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
	_check_card()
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
	panel.close()
	if card.visible:
		problems.append("C20: closing Settings leaves its feedback card open")
	panel.free()
