extends SceneTree
## The tasting at the Palm as Zbyszek's livestream (palm_tasting.gd's rules, palm_tasting_ui.gd's
## view; plan doc "First 10 minutes: Tajny klient", "The river scene and the viral moment"):
##   - the beats in order: the viewfinder, the hello, the chew, the MLASK, his
##     verdict line by line, the drumroll, the grade, the fan's photo, the RECENZJA card, done; a tap too soon after
##     a line does nothing; the card holds CARD_S before its tap;
##   - the MLASK is held MLASK_S by itself (the autopilot does not cut it), a tap before MLASK_TAP_S does
##     nothing and one after cuts it short (Fable's critique 2026-11-26, section 2 row 1); its caption
##     (F's "…ALE DOBRY.", dialogue.json "tajny_klient" `mlask_caption`) fits the narrowest screen;
##   - a held × skips to the card; a perfect run's board reads 11;
##   - no fake stream (F 2026-12-03): the view draws no LIVE badge, viewer count, REC clock or chat, and
##     the fan asks "do you subscribe to my channel?" (three lines: ask, Kebabulo's question, the answer);
##     the board and the card say what the number is (DELIVERY SCORE);
##   - every line the rules and the view ask is in dialogue.json "palm_tasting" in both languages,
##     all drawable by the kit's 5x7 pixel font (pixel_font.gd), and on
##     the narrowest screen (MIN_W) every spoken line wraps
##     into the bubble below the chips, the card's words fit;
##   - the shot sizes (Fable's critique 2026-11-26, section 2 row 3): WIDE for the viewfinder, the
##     drumroll, the fan, the selfie and the card, MEDIUM (MEDIUM_ZOOM, the crop inside the canvas,
##     Kebabulo and the player in it) for the hello, the verdict and the grade, the panels for the
##     chew and the MLASK; Zbyszek cut by the right edge in WIDE;
##   - the hour's light: the sun's height picks day, golden, blue or night, every beat is drawn in
##     each inside the budget, and after sunset the street is tinted while the sky and lamps are lit;
##   - the bubble (row 4) above the speaker's head in every frame that has a line, at both phone
##     widths: inside the screen, below the chips, never over the speaker's head or legs, at most
##     three lines, clear of the grade's board; every line the tasting speaks (dialogue.json
##     "tajny_klient" and "palm_tasting") fits three lines on the narrowest screen;
##   - P08 (2026-12-12): Tajny's race call on the RECENZJA card (`go`, `go_btn` from "tajny_klient"
##     `race_card`, `btn_race`) wraps to two lines at most and its button label fits, both languages;
##   - the scene plays itself (auto) to the end in under 30 s, and the view to `finished`, passing
##     every beat (FAN, SELFIE and CARD among them) and drawing each (a dry frame: no errors, the
##     rects within RECTS_MAX).
##   godot --headless --path game --script res://tools/check_palm_tasting.gd -- --nosave

const Tasting := preload("res://scripts/palm_tasting.gd")
const TastingUi := preload("res://scripts/palm_tasting_ui.gd")
const Tasting2 := preload("res://scripts/palm_tasting2_ui.gd")
const TimeOfDay := preload("res://scripts/time_of_day.gd")
const Kit := preload("res://scripts/pixel_kit.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")
const Lang := preload("res://scripts/lang.gd")

## The most rects one frame of the view may draw (the back's included).
const RECTS_MAX := 9000

## The lines of dialogue.json "tajny_klient" the tasting speaks (tajny_klient.gd tasting_spec()).
const SPOKEN_TK := ["palm_hello", "bite_cam", "bun", "berlin", "dzemini_roast", "quiet", "roast_perfect", "roast_bumps",
		"roast_cold", "roast_cam", "roast_dry", "roast_jacket", "roast_fine"]
## The phones' widths in units the bubble is checked at (the narrowest screen and a 19.5:9 iPhone).
const WIDTHS := [384, 467]

## Every tag the rules and the view ask (the chat bags and "name_" + the speaker built by name).
const TAGS := ["channel", "skip", "tap", "drumroll", "mlask", "card_title", "card_order",
		"card_grade", "board_label", "card_badge", "card_game", "card_shot", "cracked", "btn_next", "name_kebabulo", "name_zbyszek",
		"place", "name_fan", "fan_ask", "fan_sub", "fan_reply", "snap", "print_caption"]

var problems: Array[String] = []
var checks := 0
var _view: TastingUi
var _got: Array = []
var _steps := 0
var _seen: Dictionary = {}
var _most := 0
var _bubbles := 0
var _tested := false


func _initialize() -> void:
	_words()
	_beats()
	_mlask_hold()
	_skip_and_perfect()
	_auto()
	_shots()
	_lights()
	for w: int in WIDTHS:
		_bubble_probe(w)
	_view = TastingUi.new()
	_view.auto_play = true
	root.add_child(_view)
	_view.finished.connect(func(r: Dictionary) -> void: _got.append(r))
	_view.open(_spec(8.6))
	await process_frame
	_pad()
	_skip_interruptions()
	await _test_version()


func _process(_dt: float) -> bool:
	if not _tested:
		return false
	if _got.is_empty() and _steps < 3000:
		_view._process(1.0 / 30.0)
		_steps += 1
		if _view.inside and _view.tasting != null:
			var ph := int(_view.tasting.phase)
			if not _seen.has(ph) or _steps % 5 == 0:
				_most = maxi(_most, _view.dry_frame())
				_bubble_ok(_view, "auto W %d" % _view.W)
			_seen[ph] = true
		return false
	for ph in range(Tasting.Phase.IN, Tasting.Phase.DONE):
		_expect(_seen.has(ph), "the view shows the beat %s" % Tasting.Phase.keys()[ph])
	_expect(_most > 0 and _most <= RECTS_MAX, "a frame of the view draws %d rects (at most %d)" % [_most, RECTS_MAX])
	_expect(_got.size() == 1, "the view's livestream ends with `finished` (after %d steps)" % _steps)
	if _got.size() == 1:
		_expect(not bool((_got[0] as Dictionary)["skipped"]), "the auto livestream is not skipped: %s" % _got[0])
	_expect(not _view.inside, "the view is closed after the card")
	_expect(_bubbles > 10, "the bubble was checked in the auto livestream's frames (%d)" % _bubbles)
	for p in problems:
		print("  PROBLEM " + p)
	print("check_palm_tasting: %s" % ("OK (%d checks, the auto livestream in %.1f s, at most %d rects a frame)" % [checks, _steps / 30.0, _most] if problems.is_empty() else "%d problems" % problems.size()))
	quit(0 if problems.is_empty() else 1)
	return true


## The test version (palm_tasting2_ui.gd, DEV → "Degustacja 2.0"): it stands where the game's view
## stands, so it must open, run through on its own, take a tap on its buttons and a held skip, end with
## `finished` once, and have every line in both languages.
func _test_version() -> void:
	var tags: Array = []
	for l: Variant in Tasting2._lines():
		tags.append(str((l[2] as Dictionary)["only"]))
		_expect(str(l[0]) != "" and str(l[1]) != "", "tasting2 line '%s' has both languages" % tags.back())
	var src := FileAccess.get_file_as_string("res://scripts/palm_tasting2_ui.gd")
	for m in RegEx.create_from_string("_words\\(\"([a-z_0-9]+)\"\\)").search_all(src):
		_expect(m.get_string(1) in tags, "tasting2 asks for '%s', which dialogue.json has" % m.get_string(1))
	var spec := {"grade": 8.6, "grade_label": "8,6 / 10", "roast": ["a", "b"], "dish": "wrap", "go": ["a", "b"],
			"go_btn": ["c", "d"], "bumps": 2, "cool": 0.1, "pour": "good", "cam": true, "keys": true}
	var view := Tasting2.new()
	root.add_child(view)
	var got: Array = []
	view.finished.connect(func(r: Dictionary) -> void: got.append(r))
	view.auto_play = true
	view.open(spec)
	var beats := {}
	for i in 3000:
		if not view.inside:
			break
		view._process(1.0 / 30.0)
		beats[view.beat] = true
	for b in range(Tasting2.Beat.DONE):
		_expect(beats.has(b), "tasting2 passes the beat %s" % Tasting2.Beat.keys()[b])
	_expect(got.size() == 1 and not bool(got[0]["skipped"]), "tasting2 runs through and ends once: %s" % [got])
	view.auto_play = false
	got.clear()
	view.open(spec)
	view._go(Tasting2.Beat.CHOOSE)
	await process_frame
	view._process(0.5)
	var tap := InputEventScreenTouch.new()
	tap.pressed = true
	tap.position = view._buttons[1].get_global_rect().get_center()
	view._input(tap)
	_expect(view.beat == Tasting2.Beat.SHOWN and not view._show_portion, "tasting2: the second button shows the delivery")
	var down := InputEventJoypadButton.new()
	down.button_index = JOY_BUTTON_DPAD_DOWN
	down.pressed = true
	var confirm := InputEventJoypadButton.new()
	confirm.button_index = JOY_BUTTON_A
	confirm.pressed = true
	for choose_delivery: bool in [true, false]:
		view._go(Tasting2.Beat.CHOOSE)
		view._process(0.5)
		if choose_delivery:
			view._input(down)
		view._input(confirm)
		_expect(view.beat == Tasting2.Beat.SHOWN and view._show_portion != choose_delivery,
				"tasting2: D-pad down then A shows delivery, A alone shows portion (down %s)" % choose_delivery)
	tap.position = view._skip.get_global_rect().get_center()
	view._input(tap)
	for i in 30:
		view._process(1.0 / 30.0)
	_expect(got.size() == 1 and bool(got[0]["skipped"]) and not view.inside, "tasting2: a held skip ends it, marked skipped: %s" % [got])
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.pressed = true
	var back := InputEventJoypadButton.new()
	back.button_index = JOY_BUTTON_B
	back.pressed = true
	for lost: int in [Node.NOTIFICATION_APPLICATION_FOCUS_OUT, Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT,
			Node.NOTIFICATION_APPLICATION_PAUSED]:
		for input: InputEvent in [tap, esc, back]:
			view.open(spec)
			tap.position = view._skip.get_global_rect().get_center()
			view._input(input)
			view._process(Tasting2.SKIP_S * 0.5)
			_expect(view._skip_t > 0.0, "tasting2: the input started a skip hold")
			view.notification(lost)
			view._process(Tasting2.SKIP_S)
			_expect(view.inside and view._skip_t == 0.0, "tasting2: focus loss %d cancels the skip hold" % lost)
	got.clear()
	view.open(spec)
	view.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_expect(view.inside, "tasting2: the first Android Back keeps the scene open")
	view._process(2.01)
	view.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_expect(view.inside, "tasting2: Android Back after two seconds starts a new confirmation")
	view._process(0.1)
	view.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_expect(not view.inside and got.size() == 1 and bool(got[0]["skipped"]),
			"tasting2: the second Android Back within two seconds skips")
	view.free()
	_tested = true


## A advances the scene and acknowledges its receipt, while holding B takes the existing skip path.
func _pad() -> void:
	var view := TastingUi.new()
	root.add_child(view)
	view.open(_spec(8.6))
	view._process(2.0)
	view.tasting.phase = Tasting.Phase.HELLO
	view.tasting.t = Tasting.TAP_S + 0.1
	var a := InputEventJoypadButton.new()
	a.button_index = JOY_BUTTON_A
	a.pressed = true
	view._input(a)
	_expect(view.tasting.phase == Tasting.Phase.CHEW, "C08: A did not advance the palm tasting scene")
	var back := InputEventJoypadButton.new()
	back.button_index = JOY_BUTTON_B
	back.pressed = true
	view._input(back)
	for i in 60:
		view._process(1.0 / 30.0)
	_expect(view.tasting.skipped and view.tasting.phase == Tasting.Phase.CARD,
			"C08: holding B did not skip to the palm tasting receipt")
	back.pressed = false
	view._input(back)
	view.tasting.t = Tasting.CARD_S + 0.1
	view._input(a)
	_expect(view.tasting.done(), "C08: A did not acknowledge the palm tasting receipt")
	view.free()


## Losing focus releases every skip input; Android Back asks for a second press.
func _skip_interruptions() -> void:
	var view := TastingUi.new()
	root.add_child(view)
	var key := InputEventKey.new()
	key.keycode = KEY_ESCAPE
	key.pressed = true
	var pad := InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_B
	pad.pressed = true
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	for lost: int in [Node.NOTIFICATION_APPLICATION_FOCUS_OUT, Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT,
			Node.NOTIFICATION_APPLICATION_PAUSED]:
		view.open(_spec(8.6))
		view._process(0.01)
		view.dry_frame()
		touch.position = view._origin() + view._skip_rect.get_center() * view._scale()
		view._input(touch)
		view._input(key)
		view._input(pad)
		view._process(Tasting.SKIP_S * 0.5)
		_expect(view.tasting.skip_t > 0.0 and view._skip_held and view._key_skip and view._pad_skip,
				"touch, Esc and B hold Skip before notification %d" % lost)
		view.notification(lost)
		view._process(Tasting.SKIP_S)
		_expect(not view.tasting.skipped and view.tasting.skip_t == 0.0, "focus loss %d cancels every skip hold" % lost)
	view.open(_spec(8.6))
	view.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_expect(not view.tasting.skipped, "the first Android Back keeps the scene open")
	view._process(2.01)
	view.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_expect(not view.tasting.skipped, "Android Back after two seconds starts a new confirmation")
	view._process(0.1)
	view.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_expect(view.tasting.skipped and view.tasting.phase == Tasting.Phase.CARD, "a second Android Back within two seconds skips to the receipt")
	view.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_expect(view.tasting.phase == Tasting.Phase.CARD, "Android Back skipped the receipt's minimum display time")
	view._process(Tasting.CARD_S + 0.1)
	view.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_expect(view.tasting.done(), "Android Back did not acknowledge the Palm tasting receipt")
	view.free()


func _expect(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		problems.append(what)


func _spec(g: float) -> Dictionary:
	return {
		"hello": ["„Nie mów nic. Gryzę.”", "\"Don't say a thing. I'm biting.\""],
		"verdict": [["Ale dobry.", "So good."], ["Buła nie za sucha.", "The bun's not too dry."], ["Jak z Berlina.", "Like Berlin."]],
		"roast": ["Uczciwie.", "Fair."],
		"caption": ["…ALE DOBRY.", "…SO GOOD."],
		"grade": g,
		"grade_label": "11 / 10" if g >= 11.0 else "%.1f / 10" % g,
		"order": ["XXL · CZOSNKOWY", "XXL · GARLIC"],
		"badge": ["ZŁOTY MLASK", "GOLDEN SMACK"],
		"go": _tajny_line("race_card"),
		"go_btn": _tajny_line("btn_race"),
	}


## A line of dialogue.json "tajny_klient" ([pl, en]; ["", ""] when missing).
func _tajny_line(tag: String) -> Array:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	for l: Variant in d.get("tajny_klient", []):
		if l is Array and (l as Array).size() >= 3 and l[2] is Dictionary and str((l[2] as Dictionary).get("only", "")) == tag:
			return [str(l[0]), str(l[1])]
	return ["", ""]


func _run(s: Tasting, secs: float) -> void:
	var n := int(secs * 60.0)
	for i in n:
		s.tick(1.0 / 60.0)


func _beats() -> void:
	var s := Tasting.new(_spec(8.6))
	_expect(s.phase == Tasting.Phase.IN, "it opens on the viewfinder")
	_expect(not s.tap(), "a tap in the viewfinder does nothing")
	_run(s, Tasting.IN_S + 0.05)
	_expect(s.phase == Tasting.Phase.HELLO and s.who == "kebabulo", "then his hello")
	_expect(not s.tap(), "a tap right after a line does nothing")
	_run(s, Tasting.TAP_S)
	_expect(s.tap() and s.phase == Tasting.Phase.CHEW, "a tap: the bite")
	_run(s, Tasting.CHEW_S + 0.05)
	_expect(s.phase == Tasting.Phase.MLASK, "then the MLASK")
	_run(s, Tasting.MLASK_TAP_S - 0.1)
	_expect(not s.tap() and s.phase == Tasting.Phase.MLASK, "a tap before %.1f s does not cut the MLASK" % Tasting.MLASK_TAP_S)
	_run(s, Tasting.MLASK_S - Tasting.MLASK_TAP_S + 0.15)
	_expect(s.phase == Tasting.Phase.VERDICT and s.line_i == 0, "then his verdict")
	for i in 2:
		_run(s, Tasting.TAP_S + 0.05)
		s.tap()
	_expect(s.phase == Tasting.Phase.VERDICT and s.line_i == 2 and str(s.line[0]).contains("Berlina"), "line by line, a tap each")
	_run(s, Tasting.TAP_S + 0.05)
	s.tap()
	_expect(s.phase == Tasting.Phase.DRUM and s.who == "zbyszek", "then Zbyszek's drumroll")
	_run(s, Tasting.DRUM_S + 0.05)
	_expect(s.phase == Tasting.Phase.GRADE and s.board_text() == "8,6", "then the grade: %s" % s.board_text())
	_run(s, Tasting.TAP_S + 0.05)
	s.tap()
	_expect(s.phase == Tasting.Phase.FAN and s.who == "fan", "then a fan asks for a photo")
	_run(s, Tasting.TAP_S + 0.05)
	_expect(not s.tap(), "a tap while the fan walks up does nothing")
	_run(s, Tasting.FAN_WALK_S)
	_expect(s.tap() and s.phase == Tasting.Phase.FAN and s.who == "kebabulo", "a tap: his subscribe question")
	_run(s, Tasting.TAP_S + 0.05)
	_expect(s.tap() and s.phase == Tasting.Phase.FAN and s.who == "fan", "a tap: the fan's answer")
	_run(s, Tasting.TAP_S + 0.05)
	_expect(s.tap() and s.phase == Tasting.Phase.SELFIE, "a tap: the selfie")
	_run(s, Tasting.SELFIE_S + 0.05)
	_expect(s.phase == Tasting.Phase.CARD, "then the RECENZJA card")
	_run(s, Tasting.TAP_S + 0.05)
	_expect(not s.tap(), "the card holds before its tap")
	_run(s, Tasting.CARD_S)
	_expect(s.tap() and s.done(), "then done")


## The MLASK's hold: a tap after MLASK_TAP_S cuts it short; it lasts at least 2 s untouched and the
## staging lands in order.
func _mlask_hold() -> void:
	_expect(Tasting.MLASK_S >= 2.0, "the MLASK is held %.1f s (at least 2)" % Tasting.MLASK_S)
	_expect(Tasting.MLASK_FACE_AT < Tasting.MLASK_INSET_AT
			and Tasting.MLASK_INSET_AT < Tasting.MLASK_CAPTION_AT and Tasting.MLASK_CAPTION_AT < Tasting.MLASK_S,
			"the MLASK's staging in order: the face, Zbyszek, the caption")
	var s := Tasting.new(_spec(8.6))
	_run(s, Tasting.IN_S + 0.05)
	_run(s, Tasting.TAP_S)
	s.tap()
	_run(s, Tasting.CHEW_S + 0.05)
	_run(s, Tasting.MLASK_TAP_S + 0.05)
	_expect(s.tap() and s.phase == Tasting.Phase.VERDICT, "a tap after %.1f s cuts the MLASK short" % Tasting.MLASK_TAP_S)
	var words: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	var cap: Array = []
	for l: Array in words.get("tajny_klient", []):
		if l.size() >= 3 and str((l[2] as Dictionary).get("only", "")) == "mlask_caption":
			cap = l
	_expect(cap.size() >= 2 and str(cap[0]).to_lower().contains("ale dobry"), "dialogue.json \"tajny_klient\" has F's caption \"…ale dobry\" (mlask_caption)")
	if cap.size() >= 2:
		_font("mlask_caption", cap)
		for lang in 2:
			var t := TastingUi.shown(str(cap[lang]))
			var sc := TastingUi.caption_scale(t, TastingUi.MIN_W)
			var w := Kit.text_w(t, sc) + 8 * sc
			_expect(w <= TastingUi.MIN_W - 16, "the MLASK caption \"%s\" fits the narrowest screen (%d of %d)" % [t, w, TastingUi.MIN_W - 16])


func _skip_and_perfect() -> void:
	var s := Tasting.new(_spec(9.0))
	_run(s, Tasting.IN_S + 0.05)
	for i in int(Tasting.SKIP_S * 60.0) + 2:
		s.tick(1.0 / 60.0, true)
	_expect(s.phase == Tasting.Phase.CARD and s.skipped, "a held × skips to the card")
	s = Tasting.new(_spec(11.0))
	_expect(s.perfect and s.board_text() == "11", "a perfect run reads 11 on the board")


func _auto() -> void:
	var s := Tasting.new(_spec(8.6))
	s.auto_play = true
	var n := 0
	var held := 0
	while not s.done() and n < 60 * 60:
		s.tick(1.0 / 60.0)
		if s.phase == Tasting.Phase.MLASK:
			held += 1
		n += 1
	_expect(held / 60.0 >= Tasting.MLASK_S - 0.05, "the autopilot lets the MLASK run its %.1f s (%.2f s)" % [Tasting.MLASK_S, held / 60.0])
	_expect(s.done() and n / 60.0 < 30.0, "the auto livestream ends in under 30 s (%.1f s)" % (n / 60.0))


func _words() -> void:
	for t: String in TAGS:
		_expect(Tasting.has_words(t), "dialogue.json \"%s\" has no line \"%s\"" % [Tasting.GROUP, t])
		_font(t, Tasting.say(t))
	_fits()


## The spoken lines wrap into the bubble without climbing into the chips; the card's words fit.
func _fits() -> void:
	var probe := TastingUi.new()
	probe.W = TastingUi.MIN_W
	var w0 := probe.line_w()
	probe.free()
	var room := minf(TastingUi.MIN_W - 12.0, TastingUi.BUBBLE_MAX)
	for l: Array in _spoken():
		for lang in 2:
			var text := TastingUi.shown(str(l[lang]))
			var fit: Array = TastingUi.bubble_fit(text, room, w0)
			var lines: PackedStringArray = fit[1]
			_expect(lines.size() <= TastingUi.BUBBLE_LINES and " ".join(lines).length() >= text.strip_edges().length() - 1,
					"\"%s\" fits the bubble in %d lines on the narrowest screen (%d)" % [text, TastingUi.BUBBLE_LINES, lines.size()])
			for line in lines:
				_expect(Kit.text_w(line) <= float(fit[0]) - 10.0, "the bubble's line \"%s\" fits (%d of %d)" % [line, Kit.text_w(line), float(fit[0]) - 10.0])
	for tag: String in ["card_title", "place", "card_shot", "card_game", "card_order"]:
		for lang in 2:
			var w := Kit.text_w(TastingUi.shown(str(Tasting.say(tag)[lang]))) * (2 if tag == "card_title" else 1)
			_expect(w <= 184 - 12, "the card's \"%s\" fits (%d of 172)" % [Tasting.say(tag)[lang], w])
	var go := _tajny_line("race_card")
	var go_btn := _tajny_line("btn_race")
	for lang in 2:
		var text := TastingUi.shown(str(go[lang]))
		var gl: Array = TastingUi.go_lines(text, 184.0)
		_expect(text != "" and gl.size() <= 2 and " ".join(gl).length() >= text.strip_edges().length() - 1,
				"the race call \"%s\" fits the card in two lines (%d)" % [text, gl.size()])
		_expect(Kit.text_w(str(go_btn[lang])) <= 96 - 8, "the race button \"%s\" fits" % go_btn[lang])
	var skip_w := 0
	for lang in 2:
		skip_w = maxi(skip_w, Kit.text_w(str(Tasting.say("skip")[lang])))
	var chan_w := 0
	for lang in 2:
		chan_w = maxi(chan_w, Kit.text_w(str(Tasting.say("channel")[lang])))
	_expect(10 + chan_w + skip_w + 18 <= TastingUi.MIN_W, "the channel chip and skip fit side by side")
	# no fake stream: the view must not draw the LIVE badge, viewers, REC clock or chat (F 2026-12-03)
	var src := FileAccess.get_file_as_string("res://scripts/palm_tasting_ui.gd")
	for banned: String in ["_w(\"live\")", "_w(\"viewers\")", "_w(\"rec\")", "_chat(", "_chat_panel("]:
		_expect(not src.contains(banned), "the view draws no fake-stream chrome (%s)" % banned)
	_expect(str(Tasting.say("fan_sub")[1]).to_lower().contains("subscribe"), "Kebabulo asks the fan if they subscribe")
	_expect(Tasting.say("board_label")[1] != "board_label", "the scoreboard says what the number is")


func _font(tag: String, p: Array) -> void:
	for s: String in [str(p[0]), str(p[1])]:
		_expect(s != "", "\"%s\" in both languages" % tag)
		var up := TastingUi.shown(s).to_upper().replace("\"", "\u201d").replace("{N}", "")
		for ch in up:
			if ch != " " and ch != "\n" and PixelFont.char_width(ch) == 0:
				problems.append("\"%s\": the kit's 5x7 font has no '%s': %s" % [tag, ch, s])
				break


## Every line the tasting speaks: its own (dialogue.json "palm_tasting") and the run's (its
## "tajny_klient"), and the check's spec.
func _spoken() -> Array:
	var out: Array = [Tasting.say("drumroll"), Tasting.say("fan_ask"), Tasting.say("fan_sub"), Tasting.say("fan_reply")]
	var words: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	var found := {}
	for l: Array in words.get("tajny_klient", []):
		if l.size() >= 3 and l[2] is Dictionary and SPOKEN_TK.has(str((l[2] as Dictionary).get("only", ""))):
			out.append(l)
			found[str((l[2] as Dictionary)["only"])] = true
	for tag: String in SPOKEN_TK:
		_expect(found.has(tag), "dialogue.json \"tajny_klient\" has the tasting's line \"%s\"" % tag)
	var spec := _spec(8.6)
	out.append(spec["hello"])
	out.append_array(spec["verdict"])
	out.append(spec["roast"])
	return out


## The shot size of every beat, MEDIUM's crop, and Zbyszek cut by the right edge in WIDE.
func _shots() -> void:
	var want := {Tasting.Phase.IN: TastingUi.Shot.WIDE, Tasting.Phase.HELLO: TastingUi.Shot.MEDIUM,
			Tasting.Phase.CHEW: TastingUi.Shot.PANEL, Tasting.Phase.MLASK: TastingUi.Shot.PANEL,
			Tasting.Phase.VERDICT: TastingUi.Shot.MEDIUM, Tasting.Phase.DRUM: TastingUi.Shot.WIDE,
			Tasting.Phase.GRADE: TastingUi.Shot.MEDIUM, Tasting.Phase.FAN: TastingUi.Shot.WIDE,
			Tasting.Phase.SELFIE: TastingUi.Shot.WIDE, Tasting.Phase.CARD: TastingUi.Shot.WIDE}
	for ph: int in want:
		_expect(TastingUi.shot_of(ph) == want[ph], "the beat %s is shot %s (%s)" % [Tasting.Phase.keys()[ph],
				TastingUi.Shot.keys()[want[ph]], TastingUi.Shot.keys()[TastingUi.shot_of(ph)]])
	for w: int in WIDTHS:
		var v := TastingUi.new()
		v.W = w
		v.tasting = Tasting.new(_spec(8.6))
		var wide := v.cam_rect()
		_expect(wide == Rect2(0, 0, w, TastingUi.H), "WIDE shows the whole canvas at W %d" % w)
		var zb := v.speaker("zbyszek")
		_expect(float(zb["x"]) + (14.0 + 6.0) * TastingUi.ZB_S / TastingUi.PX > w and float(zb["x"]) < w,
				"Zbyszek stands in the foreground cut by the right edge at W %d (x %.1f)" % [w, zb["x"]])
		v.tasting._go(Tasting.Phase.HELLO)
		var r := v.cam_rect()
		_expect(is_equal_approx(w / r.size.x, TastingUi.MEDIUM_ZOOM) and r.position.x >= 0.0 and r.end.x <= w + 0.01
				and r.position.y >= 0.0 and r.end.y <= TastingUi.H, "MEDIUM is a %.1fx crop inside the canvas at W %d (%s)" % [TastingUi.MEDIUM_ZOOM, w, r])
		var kb := v.speaker("kebabulo")
		for x: float in [float(kb["x"]), v._you_x()]:
			_expect(x - 10.0 > r.position.x and x + 10.0 < r.end.x, "MEDIUM has Kebabulo and the player in frame at W %d" % w)
		_expect(float(kb["top"]) > r.position.y + 30.0, "MEDIUM leaves room over his cap at W %d" % w)
		_expect(r.end.y < TastingUi.FEET - 10.0 and r.end.y > float(kb["hips"]), "MEDIUM cuts at the knees at W %d (foot %.0f)" % [w, r.end.y])
		v.free()


## The hour's light (F 2026-11-26 23:18, the 2D scenes follow the game clock): the sun's height
## picks it, the clock node gives it (a fixed look without the game clock), every light draws every
## beat inside the budget, and at night the street is tinted while the sky, the lamps and the lit
## windows give light; by day and in the golden hour nothing is tinted.
func _lights() -> void:
	for c: Array in [[40.0, "day"], [12.5, "day"], [8.0, "golden"], [-1.0, "golden"], [-4.0, "blue"], [-8.5, "blue"], [-12.0, "night"], [-60.0, "night"]]:
		_expect(TastingUi.light_for(float(c[0])) == c[1], "the sun at %.1f degrees is the %s light (%s)" % [c[0], c[1], TastingUi.light_for(float(c[0]))])
	_expect(TastingUi.light_of(null) == "golden", "no clock: the golden light")
	var tod := TimeOfDay.new()
	tod.game_clock = true
	tod.sun_elevation = 30.0
	_expect(TastingUi.light_of(tod) == "day", "the game clock with a high sun: day")
	tod.sun_elevation = -15.0
	_expect(TastingUi.light_of(tod) == "night", "the game clock with the sun far down: night")
	tod.game_clock = false
	for m: Array in [[TimeOfDay.DAY, "day"], [TimeOfDay.DUSK, "golden"], [TimeOfDay.DAWN, "golden"], [TimeOfDay.NIGHT, "night"]]:
		tod.mode = int(m[0])
		_expect(TastingUi.light_of(tod) == m[1], "the fixed look %s: the %s light" % [TimeOfDay.NAMES[int(m[0])], m[1]])
	tod.free()
	for light: String in TastingUi.LIGHTS:
		var v := TastingUi.new()
		v.auto_play = true
		root.add_child(v)
		var sp := _spec(8.6)
		sp["light"] = light
		v.open(sp)
		_expect(v.light == light, "the spec's light %s reaches the view (%s)" % [light, v.light])
		var most := 0
		var seen := {}
		var tinted := 0
		var emitted := 0
		for i in 1500:
			if not v.inside or v.tasting == null:
				break
			v._process(1.0 / 30.0)
			if v.inside and v.tasting != null and not seen.has(int(v.tasting.phase)):
				seen[int(v.tasting.phase)] = true
				most = maxi(most, v.dry_frame())
				tinted = maxi(tinted, v.tinted)
				emitted = maxi(emitted, v.emitted)
		_expect(seen.size() >= Tasting.Phase.DONE - Tasting.Phase.IN, "every beat drawn in the %s light (%d)" % [light, seen.size()])
		_expect(most > 0 and most <= RECTS_MAX, "the %s light's frames draw at most %d rects (%d)" % [light, RECTS_MAX, most])
		_expect(tinted > 1000 and emitted > 40, "the %s light: the street under it (%d rects) and the sky and lights as they are (%d)" % [light, tinted, emitted])
		var white: bool = TastingUi.TINT[light] == Color(1, 1, 1)
		_expect(white == (light == "day" or light == "golden"), "the %s light tints the street only after sunset" % light)
		v.free()
	var bad := TastingUi.new()
	root.add_child(bad)
	var bs := _spec(8.6)
	bs["light"] = "teatime"
	bad.open(bs)
	_expect(bad.light == "golden", "an unknown light falls back to golden")
	bad.free()


## Each speaking beat at width `w` with the longest lines: the bubble's rules.
func _bubble_probe(w: int) -> void:
	var longest: Array = ["", ""]
	for l: Array in _spoken():
		if str(l[1]).length() > str(longest[1]).length():
			longest = l
	var spec := _spec(8.6)
	spec["hello"] = longest
	spec["verdict"] = [longest, longest]
	spec["roast"] = longest
	for lang in ["pl", "en"]:
		Lang.set_code(lang)
		var v := TastingUi.new()
		v.W = w
		v.tasting = Tasting.new(spec)
		for ph: int in [Tasting.Phase.HELLO, Tasting.Phase.VERDICT, Tasting.Phase.DRUM, Tasting.Phase.GRADE, Tasting.Phase.FAN]:
			v.tasting._go(ph)
			_expect(not v.bubble_layout(6.0, w - 6.0).is_empty(), "a bubble in %s at W %d" % [Tasting.Phase.keys()[ph], w])
			_bubble_ok(v, "%s W %d %s" % [Tasting.Phase.keys()[ph], w, lang])
			if ph == Tasting.Phase.FAN:
				v.tasting.fan_i = 1
				v.tasting._set_line(Tasting.say("fan_sub"), "kebabulo")
				_bubble_ok(v, "FAN (his question) W %d %s" % [w, lang])
				v.tasting.fan_i = 2
				v.tasting._set_line(Tasting.say("fan_reply"), "fan")
				_bubble_ok(v, "FAN (her answer) W %d %s" % [w, lang])
		v.free()
	Lang.set_code("en")


## The bubble now, if any: inside the screen below the chips, above the speaker's head (so never on
## his legs), three lines at most, clear of the grade's board.
func _bubble_ok(v: TastingUi, where: String) -> void:
	var b := v.bubble_layout(6.0, v.W - 6.0)
	if b.is_empty():
		return
	_bubbles += 1
	var r: Rect2 = b["rect"]
	var tip: Vector2 = b["tip"]
	_expect(r.position.x >= 0.0 and r.end.x <= v.W and r.position.y - 6.0 >= TastingUi.CHIPS_Y and r.end.y <= TastingUi.H,
			"%s: the bubble %s is inside the screen below the chips" % [where, r])
	_expect(r.end.y + 4.0 <= float(b["head_top"]) and r.end.y < float(b["hips"]),
			"%s: the bubble (foot %.0f) is above the speaker's head (%.0f), not on the legs (%.0f)" % [where, r.end.y, b["head_top"], b["hips"]])
	_expect(tip.y > r.end.y and tip.x >= 0.0 and tip.x <= v.W, "%s: the tail points down from the bubble" % where)
	_expect((b["lines"] as PackedStringArray).size() <= TastingUi.BUBBLE_LINES, "%s: at most %d lines" % [where, TastingUi.BUBBLE_LINES])
	if v.tasting.phase == Tasting.Phase.GRADE:
		var board := v.scoreboard_rect(b, 6.0)
		_expect(not board.intersects(r), "%s: the board and the bubble do not meet" % where)
		var parts := v.board_parts(board)
		var label: Rect2 = parts["label"]
		var digits: Rect2 = parts["digits"]
		_expect(board.encloses(label) and board.encloses(digits) and not label.intersects(digits),
				"%s: the board's label %s and digits %s sit apart on it %s" % [where, label, digits, board])
