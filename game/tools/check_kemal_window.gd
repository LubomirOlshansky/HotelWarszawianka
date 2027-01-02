extends SceneTree
## SZYBA, the Tajny klient's payoff at Kemal's window (kemal_window.gd's rules, kemal_window_ui.gd's
## view):
##   - the beats in order for both endings: Kemal behind the glass, the sticker in the winner's hand,
##     the tap, the slap, the high five only when Kebabulo won, the queue, the tear, the boar and the
##     spire, PARAGON, done; a tap too soon does nothing, a later one moves on; the receipt holds
##     CARD_S before its tap; 6 to 11 s from the tap to the receipt when nobody taps;
##   - a held × skips to the receipt with the sticker counted as slapped;
##   - the words: every tag the view asks is in dialogue.json "kemal_window" in both languages; on a
##     wide and on a small phone each line stays in the bottom third, the button fits, and the
##     receipt fits the screen in the worst case (a long order, two badges, the leak);
##   - the view plays both endings by itself to `finished`.
##   godot --headless --path game --script res://tools/check_kemal_window.gd -- --nosave

const Win := preload("res://scripts/kemal_window.gd")
const WinUi := preload("res://scripts/kemal_window_ui.gd")
const Lang := preload("res://scripts/lang.gd")

## Every tag the rules and the view ask.
const TAGS := ["sign", "plask", "piona", "tap_slap", "tap_five", "skip", "name_kemal", "name_kebabulo", "r_place", "r_qty",
		"r_grade", "r_pay", "r_respect", "r_note", "r_zl", "btn_next", "later", "spire"]
## The lines tajny_klient.gd hands in.
const HANDED := ["race_won", "race_lost", "kemal_cry", "result_title", "leak", "badge_gold", "badge_cam", "badge_sold"]

var problems: Array[String] = []
var checks := 0
var _tk: Dictionary = {}
var _views: Array = []
var _got: Array = []
var _steps := 0
var _seen: Dictionary = {}


func _initialize() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	for l: Array in d.get("tajny_klient", []):
		if l.size() >= 3:
			_tk[str((l[2] as Dictionary).get("only", ""))] = [str(l[0]), str(l[1])]
	_words()
	_beats(true)
	_beats(false)
	_skip()
	_auto()
	for won: bool in [true, false]:
		var v := WinUi.new()
		v.auto_play = true
		root.add_child(v)
		v.finished.connect(func(r: Dictionary) -> void: _got.append(r))
		v.open(_spec(won, not won))
		_views.append(v)
	await process_frame
	_layout()
	_pad()
	_skip_interruptions()


func _process(_dt: float) -> bool:
	var live := false
	for v: WinUi in _views:
		if v.inside:
			live = true
			v._process(1.0 / 30.0)
			if v.inside and v.win != null:
				_seen["%s_%d" % ["won" if v.win.won else "lost", int(v.win.phase)]] = true
	_steps += 1
	if live and _steps < 1200:
		return false
	for won: bool in [true, false]:
		for ph in range(Win.Phase.IN, Win.Phase.DONE):
			if ph == Win.Phase.FIVE and won:
				continue
			_expect(_seen.has("%s_%d" % ["won" if won else "lost", ph]), "the view (%s) shows the beat %s" % ["won" if won else "lost", Win.Phase.keys()[ph]])
	_expect(not _seen.has("won_%d" % Win.Phase.FIVE), "no high five when the player won")
	_expect(_got.size() == 2, "both views end with `finished` (%d, after %d steps)" % [_got.size(), _steps])
	for r: Dictionary in _got:
		_expect(not bool(r["skipped"]) and bool(r["stuck"]), "the auto window is not skipped and the sticker is on: %s" % r)
	for v: WinUi in _views:
		_expect(not v.inside, "the view is closed after the receipt")
	for p in problems:
		print("  PROBLEM " + p)
	print("check_kemal_window: %s" % ("OK (%d checks, both endings by themselves in %.1f s)" % [checks, _steps / 30.0] if problems.is_empty() else "%d problems" % problems.size()))
	quit(0 if problems.is_empty() else 1)
	return true


## A advances the scene and acknowledges its receipt, while holding B takes the existing skip path.
func _pad() -> void:
	var view := WinUi.new()
	root.add_child(view)
	view.open(_spec(true))
	view._process(2.0)
	view.win.phase = Win.Phase.READY
	view.win.t = Win.TAP_S + 0.1
	var a := InputEventJoypadButton.new()
	a.button_index = JOY_BUTTON_A
	a.pressed = true
	view._input(a)
	_expect(view.win.phase == Win.Phase.SLAP, "C08: A did not advance the kemal window scene")
	var back := InputEventJoypadButton.new()
	back.button_index = JOY_BUTTON_B
	back.pressed = true
	view._input(back)
	for i in 60:
		view._process(1.0 / 30.0)
	_expect(view.win.skipped and view.win.phase == Win.Phase.PARAGON,
			"C08: holding B did not skip to the kemal window receipt")
	back.pressed = false
	view._input(back)
	view.win.t = Win.CARD_S + 0.1
	view._input(a)
	_expect(view.win.done(), "C08: A did not acknowledge the kemal window receipt")
	view.free()


## Losing focus releases every skip input; Android Back asks for a second press.
func _skip_interruptions() -> void:
	var view := WinUi.new()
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
		view.open(_spec(true))
		view._process(0.01)
		touch.position = view.strip._skip.get_global_rect().get_center()
		view._input(touch)
		view._input(key)
		view._input(pad)
		view._process(Win.SKIP_S * 0.5)
		_expect(view.win.skip_t > 0.0 and view._skip_held and view._key_skip and view._pad_skip,
				"touch, Esc and B hold Skip before notification %d" % lost)
		view.notification(lost)
		view._process(Win.SKIP_S)
		_expect(not view.win.skipped and view.win.skip_t == 0.0, "focus loss %d cancels every skip hold" % lost)
	view.open(_spec(true))
	view.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_expect(not view.win.skipped, "the first Android Back keeps the scene open")
	view._process(2.01)
	view.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_expect(not view.win.skipped, "Android Back after two seconds starts a new confirmation")
	view._process(0.1)
	view.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_expect(view.win.skipped and view.win.phase == Win.Phase.PARAGON, "a second Android Back within two seconds skips to the receipt")
	view.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_expect(view.win.phase == Win.Phase.PARAGON, "Android Back skipped the receipt's minimum display time")
	view._process(Win.CARD_S + 0.1)
	view.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_expect(view.win.done(), "Android Back did not acknowledge the Kemal window receipt")
	view.free()


func _expect(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		problems.append(what)


func _t(tag: String) -> Array:
	return _tk.get(tag, ["", ""])


func _spec(won: bool, worst := false) -> Dictionary:
	var badges: Array = [_t("badge_cam"), _t("badge_sold")] if worst else [_t("badge_gold")]
	return {
		"won": won,
		"line": _t("race_won" if won else "race_lost"),
		"cry": _t("kemal_cry"),
		"title": _t("result_title"),
		"order": ["NA CIENKIM · CZOSNKOWY", "THICK PITA · GARLIC"] if worst else ["XXL · CZOSNKOWY", "XXL · GARLIC"],
		"grade": "9,4 / 10",
		"pay": 120,
		"respect": 30,
		"badges": badges,
		"leak": _t("leak") if worst else [],
	}


func _run(s: Win, secs: float) -> void:
	for i in int(secs * 60.0):
		s.tick(1.0 / 60.0)


func _beats(won: bool) -> void:
	var tag := "won" if won else "lost"
	var s := Win.new(_spec(won))
	_expect(s.phase == Win.Phase.IN and not s.tap(), "%s: it opens on the wipe and a tap does nothing" % tag)
	_run(s, Win.IN_S + 0.05)
	_expect(s.phase == Win.Phase.READY and not s.stuck(), "%s: then the sticker in the hand" % tag)
	_expect(not s.tap(), "%s: a tap right away does nothing" % tag)
	_run(s, 3.0)
	_expect(s.phase == Win.Phase.READY, "%s: it waits for the tap" % tag)
	_expect(s.tap() and s.phase == Win.Phase.SLAP and s.stuck(), "%s: a tap slaps it" % tag)
	var t0 := s.total
	_run(s, Win.SLAP_S + 0.05)
	if won:
		_expect(s.phase == Win.Phase.QUEUE, "won: then the queue (no high five)")
	else:
		_expect(s.phase == Win.Phase.FIVE, "lost: then the high five")
		_run(s, Win.FIVE_S)
		_expect(s.phase == Win.Phase.QUEUE, "lost: then the queue")
	_run(s, Win.TAP_S + 0.05)
	_expect(not s.tap() and s.phase == Win.Phase.QUEUE, "%s: a tap as the queue comes does nothing" % tag)
	_run(s, Win.QUEUE_S)
	_expect(s.phase == Win.Phase.CRY, "%s: then Kemal's tear" % tag)
	_run(s, Win.TAP_S + 0.05)
	_expect(not s.tap(), "%s: his line lands before a tap cuts it" % tag)
	_run(s, Win.CRY_S)
	_expect(s.phase == Win.Phase.SPIRE, "%s: then the boar gets the spire" % tag)
	_run(s, Win.SPIRE_S)
	_expect(s.phase == Win.Phase.PARAGON, "%s: then PARAGON by itself" % tag)
	var secs := s.total - t0
	_expect(secs >= 6.0 and secs <= 11.0, "%s: 6 to 11 s from the tap to the receipt (%.1f s)" % [tag, secs])
	_run(s, Win.TAP_S + 0.05)
	_expect(not s.tap(), "%s: the receipt holds before its tap" % tag)
	_run(s, Win.CARD_S)
	_expect(s.tap() and s.done(), "%s: a tap and done" % tag)
	_expect(bool(s.result()["won"]) == won and bool(s.result()["stuck"]), "%s: the result: %s" % [tag, s.result()])
	# a tap after CRY_TAP_S goes on to the next beat
	var c := Win.new(_spec(won))
	c.auto_play = true
	var n := 0
	while c.phase != Win.Phase.QUEUE and n < 1200:
		c.tick(1.0 / 60.0)
		n += 1
	c.auto_play = false
	for next: int in [Win.Phase.CRY, Win.Phase.SPIRE, Win.Phase.PARAGON]:
		_run(c, Win.CRY_TAP_S + 0.05)
		_expect(c.tap() and c.phase == next, "%s: a tap after %.1f s goes on to %s" % [tag, Win.CRY_TAP_S, Win.Phase.keys()[next]])


func _skip() -> void:
	var s := Win.new(_spec(true))
	_run(s, Win.IN_S + 0.05)
	for i in int(Win.SKIP_S * 60.0) + 2:
		s.tick(1.0 / 60.0, true)
	_expect(s.phase == Win.Phase.PARAGON and s.skipped and s.stuck(), "a held × skips to the receipt, the sticker on")


func _auto() -> void:
	for won: bool in [true, false]:
		var s := Win.new(_spec(won))
		s.auto_play = true
		var n := 0
		while not s.done() and n < 60 * 30:
			s.tick(1.0 / 60.0)
			n += 1
		_expect(s.done() and n / 60.0 < 18.0, "the auto window (%s) ends in under 18 s (%.1f s)" % ["won" if won else "lost", n / 60.0])


func _words() -> void:
	for t: String in TAGS:
		var p := Win.say(t)
		_expect(Win.has_words(t) and str(p[0]) != "" and str(p[1]) != "", "dialogue.json \"%s\" has \"%s\" in both languages" % [Win.GROUP, t])
	for t: String in HANDED:
		_expect(_tk.has(t), "dialogue.json \"tajny_klient\" has no line \"%s\"" % t)


## Each beat with words on a wide and on a small phone, in both languages and for both endings.
func _layout() -> void:
	var was := root.size
	var view := WinUi.new()
	root.add_child(view)
	for screen: Vector2i in [Vector2i(2532, 1170), Vector2i(1334, 750)]:
		root.size = screen
		for code: String in ["pl", "en"]:
			Lang.set_code(code)
			for won: bool in [true, false]:
				view.open(_spec(won, true))
				view._wipe = 0.0
				var what := "%s, %s, %s" % [screen, code, "won" if won else "lost"]
				for ph: int in [Win.Phase.READY, Win.Phase.CRY, Win.Phase.SPIRE]:
					view.win.phase = ph as Win.Phase
					view._show()
					view.strip.lay_out()
					var r := view.strip.rects()
					var words: Rect2 = r["strip"]
					_expect(words.position.y >= screen.y * 0.66 and words.end.y <= screen.y and bool(r["fits"]), "%s: %s's words are in the bottom third (%s)" % [what, Win.Phase.keys()[ph], words])
				view.win.phase = Win.Phase.PARAGON
				view._write_receipt()
				var paper := view._receipt.get_combined_minimum_size()
				_expect(paper.y <= screen.y and paper.x <= WinUi.RECEIPT_W * view.strip.pt + 1.0, "%s: the receipt fits its paper and the screen (%s)" % [what, paper])
	Lang.set_code("pl")
	root.size = was
	view.free()
