## Checks the padel 3D menus (menus.gd) at 844x390, 932x430 with 59 px side cutouts, 1440x810 and
## 720x450, in Polish and English: every button is inside the safe area or reachable by scrolling,
## no text runs wider than its box or overlaps another, every signal fires from a real
## InputEventScreenTouch and from keyboard focus + ui_accept, and back() walks up from every screen.
## Run: HOME=... godot --headless --path game --script res://tools/check_padel3d_menus.gd -- --nosave
extends SceneTree

const Menus := preload("res://scripts/padel3d/menus.gd")
const Hud := preload("res://scripts/padel3d/match_hud.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const Lang := preload("res://scripts/lang.gd")

const SIZES: Array = [[Vector2(844, 390), Rect2()], [Vector2(932, 430), Rect2(59, 0, 814, 430)],
	[Vector2(1440, 810), Rect2()], [Vector2(720, 450), Rect2()]]
const SCREENS: Array[StringName] = [&"title", &"venues", &"match", &"difficulty", &"practice", &"settings", &"help",
	&"intro", &"pause", &"result", &"replay"]
## Buttons that only select something already selected by default or change the page in place.
const SELECTS: Array[StringName] = [&"quick", &"practice", &"lvl0", &"tab0"]

var problems: int = 0
var m: Control
var log: Array = []


func _initialize() -> void:
	_run.call_deferred()


func _settle() -> void:
	var tw: Variant = m.get("_tween")
	if tw != null and (tw as Tween).is_valid():
		(tw as Tween).kill()
	var ui: Control = m.get("_ui")
	ui.position = Vector2.ZERO
	ui.modulate.a = 1.0


func _run() -> void:
	await process_frame
	m = Menus.new()
	m.ui_scale = 1.0
	root.add_child(m)
	m.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	m.chosen.connect(func(what: StringName, opt: Dictionary) -> void: log.append([what, opt]))
	for lang: String in ["pl", "en"]:
		Lang.code = lang
		for entry: Array in SIZES:
			var sz: Vector2 = entry[0]
			var safe: Rect2 = entry[1]
			m.size = sz
			m.set_safe_area(safe)
			m.setup({"venue": "deska", "fixed_venue": false, "quality": 2, "best_target": 3, "streak": 2})
			var tag: String = "%s %dx%d" % [lang, int(sz.x), int(sz.y)]
			var sf: Rect2 = safe if safe.size.x > 0.0 else Rect2(Vector2.ZERO, sz)
			for sc: StringName in SCREENS:
				_check_screen(sc, sf, tag)
	_check_story_and_fixed()
	_check_back()
	_double_quit()
	m.setup({"quality": 1})
	_open(&"pause")
	var veil := m.get("_veil") as ColorRect
	if not veil.visible or veil.material != null:
		_bad("Medium pause should use the tint veil")
	m.setup({"quality": 2})
	_check_reading_size()
	await _check_scaled_text()
	if problems == 0:
		print("padel3d menus: OK")
		quit(0)
	else:
		print("padel3d menus: %d problem(s)" % problems)
		quit(1)


func _bad(msg: String) -> void:
	problems += 1
	print("PROBLEM: ", msg)


## Exercise the scaled title and difficulty widgets and the HUD's actual draw callback at phone size.
func _check_scaled_text() -> void:
	root.oversampling_override = 1.25
	m.ui_scale = 3.0
	m.size = Vector2(2532, 1170)
	m.set_safe_area(Rect2())
	var ui: Control = m.get("_ui")
	var drawn: Array[StringName] = []
	_open(&"title")
	_watch_text(&"h1", drawn)
	await process_frame
	_open(&"difficulty")
	_watch_text(&"caps", drawn)
	_watch_text(&"text", drawn)
	await process_frame
	if ui.scale != Vector2(3, 3) or ui.oversampling_with_scale != CanvasItem.OVERSAMPLING_WITH_SCALE_ENABLED:
		_bad("menu root does not enable text oversampling at scale 3")
	for kind: StringName in [&"h1", &"caps", &"text"]:
		if not drawn.has(kind):
			_bad("scale 3 did not draw menu text through %s" % kind)
	var hud: Hud = Hud.new()
	hud.ui_scale = 3.0
	hud.touch_ui = true
	root.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	hud.size = m.size
	hud.relayout()
	hud.set_names("You / Kuba", "Prezes / Zbyszek")
	hud.set_lesson("Swing as the marker enters the timing zone.", 2, 6, {}, "Skip")
	var draws: Array[float] = []
	hud.draw.connect(func() -> void:
		var factor: Variant = hud.get("_text_oversampling")
		draws.append(float(factor) if factor != null else 0.0))
	await process_frame
	await process_frame
	if draws.is_empty() or draws.back() <= 1.0 or not is_equal_approx(draws.back(), 3.0 * root.get_oversampling()):
		_bad("HUD draw does not use scale × viewport text oversampling at scale 3")
	if not hud.has_method("_score_name") or hud.call("_score_name", "Prezes / Zbyszek") != "Prezes / Zbyszek":
		_bad("story rivals do not fit the score at the readable name size")
	hud.queue_free()


## The sheared title draws the shadow and face, while the other widgets cover caps and plain text.
func _watch_text(kind: StringName, drawn: Array[StringName]) -> void:
	for widget: Menus.W in m.get("_wlist"):
		if widget.kind == kind:
			widget.draw.connect(func() -> void: drawn.append(kind), CONNECT_ONE_SHOT)
			return


func _data(sc: StringName) -> Dictionary:
	match sc:
		&"pause":
			return {"longest": 10}
		&"result":
			return {"won": true, "reason": "Double bounce", "games": [3, 2], "longest": 15, "streak": 1,
				"winners": [11, 8], "faults": [0, 0], "level": 0, "mode": "quick", "story": false,
				"analysis": [["aces", 3, 1], ["errors", 4, 9]]}
		&"intro":
			return {"venue": "palety", "mode": "tiebreak", "us": "Ola / Basia", "them": "Seba / Marek"}
		&"difficulty":
			return {"us": Lang.pick("Ty / Kuba", "You / Kuba"), "them": "Prezes / Zbyszek"}
	return {}


func _state() -> String:
	return "%s|%s|%s|%s|%s|%s|%s" % [m.screen(), m.get("_cfg"), m.get("_match_mode"), m.get("_prac_mode"),
		m.get("_level"), m.get("_help_tab"), m.get("_analysis_open")]


func _open(sc: StringName) -> void:
	m.show_screen(sc, _data(sc))
	_settle()
	log.clear()


func _inside(r: Rect2, outer: Rect2) -> bool:
	return r.position.x >= outer.position.x - 0.5 and r.position.y >= outer.position.y - 0.5 \
		and r.end.x <= outer.end.x + 0.5 and r.end.y <= outer.end.y + 0.5


func _check_screen(sc: StringName, sf: Rect2, tag: String) -> void:
	_open(sc)
	var ids: Array = m.layout().keys()
	if ids.is_empty():
		_bad("%s %s: no buttons" % [tag, sc])
		return
	var hits: Dictionary = m.hit_rects()
	for id: StringName in ids:
		m.reveal(id)
		var r: Rect2 = m.layout()[id]
		var hr: Rect2 = m.hit_rects()[id]
		if not _inside(r, sf):
			_bad("%s %s: %s outside the safe area %s %s" % [tag, sc, id, r, sf])
		var clip: Rect2 = m.clip_rect()
		var w: Variant = m.get("_named")[id]
		if w.body and clip.size.x > 0.0 and not _inside(r, clip):
			_bad("%s %s: %s not reachable by scrolling (%s, clip %s)" % [tag, sc, id, r, clip])
		if hr.size.y < 43.5 or hr.size.x < 43.5:
			_bad("%s %s: %s touch area %s under 44 px" % [tag, sc, id, hr.size])
	_check_text(sc, tag)
	if sc == &"pause" and m.scroll_max() > 0.0:
		_bad("%s Pause scrolls" % tag)
	# Touch on every button.
	for id: StringName in ids:
		_open(sc)
		m.reveal(id)
		var c: Vector2 = (m.layout()[id] as Rect2).get_center()
		var before: String = _state()
		var w2: Variant = m.get("_named")[id]
		var was_on: bool = w2.on
		_tap(c)
		if id == &"quit" and sc == &"pause":
			if not log.is_empty():
				_bad("%s %s: one tap left the match without asking" % [tag, sc])
			_tap(c)
		var fired: bool = not log.is_empty() or before != _state()
		if not fired and not (was_on or SELECTS.has(id)):
			_bad("%s %s: touch on %s did nothing" % [tag, sc, id])
	# Keyboard focus + accept (sliders and the scrubber take left/right).
	for id: StringName in ids:
		_open(sc)
		m.reveal(id)
		var w3: Variant = m.get("_named")[id]
		w3.grab_focus()
		var before2: String = _state()
		var was_on2: bool = w3.on
		if w3.nudge and w3.kind != &"select":
			_key(KEY_LEFT)
		else:
			_key(KEY_ENTER)
			if id == &"quit" and sc == &"pause":
				_key(KEY_ENTER)
		var fired2: bool = not log.is_empty() or before2 != _state()
		if not fired2 and not (was_on2 or SELECTS.has(id)):
			_bad("%s %s: keyboard accept on %s did nothing" % [tag, sc, id])


func _check_text(sc: StringName, tag: String) -> void:
	var texts: Array = []
	var clip: Rect2 = m.clip_rect()
	for w: Variant in m.get("_wlist"):
		if w.kind == &"text" and w.lines.is_empty() and not w.text.is_empty():
			var fs := roundi(w.fs)
			if m.has_method("_fit_text_size"):
				fs = m._fit_text_size(w.text, w.fs, w.weight, w.ls, w.size.x)
			var need: float = m._tw(w.text, fs, w.weight, w.ls)
			if need > w.size.x + 1.0:
				_bad("%s %s: text '%s' needs %.1f px, box %.1f" % [tag, sc, w.text, need, w.size.x])
			var ox: float = w.get_global_transform().origin.x
			if w.align == 2:
				ox += w.size.x - need
			elif w.align == 1:
				ox += (w.size.x - need) * 0.5
			var g := Rect2(Vector2(ox, w.get_global_transform().origin.y), Vector2(need, w.size.y))
			if w.body and clip.size.x > 0.0:
				g = g.intersection(clip)
			if g.size.x > 0.0 and g.size.y > 0.0:
				texts.append([w.text, g])
		elif w.kind in [&"primary", &"secondary", &"dark", &"textbtn", &"seg", &"quit", &"pill"] and not w.text.is_empty():
			var track := UiKit.TAB_TRACKING if w.kind == &"seg" else UiKit.BUTTON_TRACKING
			var pad := 12.0 if w.kind == &"seg" else 24.0
			if w.kind == &"primary" and w.align == 0:
				pad = 84.0
			elif w.kind == &"pill" and w.icon != &"":
				pad = 82.0
			var tw: float = m._cap_w(w.text.to_upper(), w.fs, 700, track)
			var available: float = w.size.x - pad
			if tw > available + 0.5:
				_bad("%s %s: uppercase '%s' (%.1f) does not fit %.1f" % [tag, sc, w.text.to_upper(), tw, available])
	for i: int in texts.size():
		for j: int in range(i + 1, texts.size()):
			var a: Rect2 = texts[i][1]
			var b: Rect2 = texts[j][1]
			if a.intersection(b).get_area() > 4.0:
				_bad("%s %s: text '%s' overlaps '%s'" % [tag, sc, texts[i][0], texts[j][0]])


func _check_reading_size() -> void:
	var hud := Hud.new()
	root.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	hud.size = Vector2(720, 450)
	hud.ui_scale = 450.0 / 390.0
	for lang: String in ["pl", "en"]:
		Lang.code = lang
		var sentence: String = m.words("lesson_aim_pad")
		hud.set_lesson(sentence, 3, 6, {}, m.words("w_skip"))
		var lines: PackedStringArray = hud.get("_lesson_lines") if "_lesson_lines" in hud else PackedStringArray()
		var rects: Dictionary = hud.get("_rects")
		var card: Rect2 = rects.lesson
		var expected_lines := 3 if lang == "pl" else 2
		if " ".join(lines) != sentence or lines.size() != expected_lines or (expected_lines == 3 and card.size.y < 89.0):
			_bad("%s tutorial did not fit its complete instruction at reading size: %s" % [lang, lines])
		for line in lines:
			if hud._text_w(line, 15.0, 600) > card.size.x - 32.0:
				_bad("%s tutorial instruction overflows its card: %s" % [lang, line])
		var skip: Rect2 = rects.lesson_skip
		if skip.size.y < 44.0 or not card.encloses(skip):
			_bad("%s Skip is clipped or smaller than 44 units" % lang)
	if hud._text_w("100%", Hud.READING_SIZE, 800) > Hud.COUNT_WIDTH - 4.0:
		_bad("the practice counter's box is too narrow for 100%")
	if not hud.has_method("_fit_text_size") or hud.call("_fit_text_size", "Reading text", 18.0, 600, 20.0, 14) != 14:
		_bad("HUD fitting can shrink reading text below 14 units")
	if not m.has_method("_fit_text_size") or m.call("_fit_text_size", "Reading text", 12.0, 600, 20.0, 80.0) != 14:
		_bad("menu fitting can shrink reading text below 14 units")
	hud.queue_free()


func _tap(p: Vector2) -> void:
	for down: bool in [true, false]:
		var ev := InputEventScreenTouch.new()
		ev.index = 0
		ev.position = p
		ev.pressed = down
		root.push_input(ev)


func _key(code: Key) -> void:
	for down: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = down
		root.push_input(ev)


func _check_story_and_fixed() -> void:
	Lang.code = "en"
	m.size = Vector2(844, 390)
	m.set_safe_area(Rect2())
	var d: Dictionary = _data(&"result")
	d["story"] = true
	m.show_screen(&"result", d)
	if m.layout().has(&"rematch"):
		_bad("story result still shows rematch")
	# The result says what the match paid, who waits next and that the button leads to the city.
	d["reward"] = {"zl": 12, "respect": 4}
	d["next"] = "Aga"
	m.show_screen(&"result", d)
	var said: String = _said()
	for want: String in ["+12 zł · +4 respect", "Aga", "Back to city"]:
		if not said.contains(want.to_upper()):
			_bad("story result does not say %s: %s" % [want, said])
	if said.contains("BACK TO CLUB"):
		_bad("story result says it goes back to the club")
	d["story"] = false
	d["reward"] = {}
	d.erase("next")
	m.show_screen(&"result", d)
	if not _said().contains("FRIENDLY, NO REWARD") or not m.layout().has(&"leave") or not m.layout().has(&"rematch"):
		_bad("a rematch's result hides that it pays nothing, or how to leave: %s" % _said())
	m.setup({"venue": "palety", "fixed_venue": true})
	m.show_screen(&"match")
	if m.layout().has(&"venue"):
		_bad("fixed venue row is openable")
	log.clear()
	m.show_screen(&"title")
	if m.layout().has(&"venues"):
		_bad("fixed venue button is openable on the title")
	m.setup({"venue": "deska", "fixed_venue": false})


func _check_back() -> void:
	m.size = Vector2(844, 390)
	var cases: Array = [
		[&"title", [], false, &"title"], [&"match", [&"title"], true, &"title"],
		[&"practice", [&"title"], true, &"title"],
	]
	m.show_screen(&"title")
	if m.back():
		_bad("back() on the title returned true")
	for target: StringName in [&"match", &"practice", &"settings", &"help"]:
		m.show_screen(&"title")
		_tap_id(&"match" if target == &"match" else (&"practice" if target == &"practice" else (&"settings" if target == &"settings" else &"help")))
		if m.screen() != target:
			_bad("title did not open %s (%s)" % [target, m.screen()])
		if not m.back() or m.screen() != &"title":
			_bad("back() from %s did not return to the title (%s)" % [target, m.screen()])
	# Match -> settings -> match -> title; match -> venues -> match.
	m.show_screen(&"title")
	_tap_id(&"match")
	_tap_id(&"settings")
	if m.screen() != &"settings" or not m.back() or m.screen() != &"match":
		_bad("match settings did not walk back to the match")
	_tap_id(&"venue")
	if m.screen() != &"venues" or not m.back() or m.screen() != &"match":
		_bad("venues did not walk back to the match")
	if not m.back() or m.screen() != &"title":
		_bad("match did not walk back to the title")
	# Pause -> help -> pause.
	m.show_screen(&"pause", {"longest": 3})
	_tap_id(&"help")
	if m.screen() != &"help" or not m.back() or m.screen() != &"pause":
		_bad("help did not walk back to the pause")
	log.clear()
	if not m.back() or log.is_empty() or log[0][0] != &"resume":
		_bad("back() from the pause did not resume")
	for pair: Array in [[&"result", &"to_title"], [&"intro", &"skip_intro"], [&"replay", &"replay_exit"], [&"difficulty", &"leave"]]:
		m.show_screen(pair[0], _data(pair[0]))
		log.clear()
		if not m.back() or log.is_empty() or log[0][0] != pair[1]:
			_bad("back() from %s did not emit %s" % [pair[0], pair[1]])
	m.show_screen(&"none")
	if m.back():
		_bad("back() on none returned true")
	if cases.is_empty():
		return


## Two fingers down on Quit cannot confirm the question opened by the first release.
func _double_quit() -> void:
	_open(&"pause")
	m.reveal(&"quit")
	var at: Vector2 = m.layout()[&"quit"].get_center()
	log.clear()
	for down: bool in [true, false]:
		for i in 2:
			var ev := InputEventScreenTouch.new()
			ev.index = i
			ev.position = at
			ev.pressed = down
			root.push_input(ev)
	if not m._sure or not log.is_empty():
		_bad("IN-07 two fingers on Quit must only open the question")
	log.clear()
	_tap(at)
	if log.size() != 1 or log[0][0] != &"quit_match":
		_bad("IN-07 a fresh press confirms the quit once")


func _tap_id(id: StringName) -> void:
	m.reveal(id)
	var r: Variant = m.layout().get(id, null)
	if r == null:
		_bad("no button %s on %s" % [id, m.screen()])
		return
	_tap((r as Rect2).get_center())


## Every text on the screen now, in capitals.
func _said() -> String:
	var out: PackedStringArray = []
	for node: Node in m.find_children("*", "", true, false):
		if "text" in node and node.is_visible_in_tree():
			out.append(str(node.text).to_upper())
	return " | ".join(out)
