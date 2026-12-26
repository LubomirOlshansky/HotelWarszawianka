extends SceneTree
## The morning news of the first launch (morning_news.gd over title.gd, data/morning_news.json), at four phone sizes with the
## real title. It checks that:
## - every item has its picture, one cut-out for each layer, both languages and both recordings (the last line too), and
##   every recording is long enough for its words and short enough for a loading screen;
## - the news starts only when boot.gd says it is due, after the title itself was seen;
## - the words stay on screen and clear of the language buttons, the loading bar and SKIP, in both languages;
## - a tap on the picture brings the next item and starts nothing; the bar still queues the start; a language button starts the
##   sentence again; the news waits for its next picture and never cuts a sentence that is still being read;
## - SKIP and Esc bring the title back as it always was, with its logo and tips; after the last item the tips come back too;
## - a tap meant for the picture does not start the game in the moment the bar turns into the button;
## - the report says what happened to each item, and each row passes the statistics' white list.
##   godot --headless --path game --script res://tools/check_news.gd

const Title := preload("res://scripts/title.gd")
const News := preload("res://scripts/morning_news.gd")
const OpeningAudio := preload("res://scripts/opening_audio.gd")
const PlayStats := preload("res://scripts/play_stats.gd")
const Lang := preload("res://scripts/lang.gd")
const SCREENS: Array[Vector2i] = [Vector2i(2868, 1320), Vector2i(2340, 1080), Vector2i(1792, 828), Vector2i(1280, 720)]

var _problems := 0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var was := Lang.code
	_data()
	for screen in SCREENS:
		await _watched(screen)
	await _tapped()
	await _skipped()
	await _early()
	Lang.code = was
	print("news: OK" if _problems == 0 else "news: %d problem(s)" % _problems)
	quit(0 if _problems == 0 else 1)


func _data() -> void:
	var items := (News.read_file().get("items", []) as Array)
	_expect(items.size() >= 3, "only %d items" % items.size())
	var ids := {}
	for item: Dictionary in items:
		var id: String = item["id"]
		_expect(not ids.has(id), "two items are called %s" % id)
		ids[id] = true
		_expect(item["side"] in ["left", "right"], "%s: no side for its words" % id)
		for path in News.pictures(item):
			_expect(ResourceLoader.exists(path), "%s: %s is missing" % [id, path])
		for key: String in ["place", "words"]:
			_expect((item[key] as Array).size() == 2 and item[key][0] != "" and item[key][1] != "", "%s: %s is not in two languages" % [id, key])
		_voices(id)
	_expect(ResourceLoader.exists(News.BED), "the music under the news is missing: %s" % News.BED)
	var last := OpeningAudio.landing()
	_expect(ids.has(last.get("after")), "the last line answers no item")
	_voices(str(last["id"]))
	_voices(str(last["alone"]))


func _voices(id: String) -> void:
	for code: String in ["pl", "en"]:
		var path := News.VOICE % [id, code]
		if not ResourceLoader.exists(path):
			_expect(false, "%s is missing" % path)
			continue
		var s := (load(path) as AudioStream).get_length()
		_expect(s > 1.0 and s < 9.0, "%s is %.1f s long" % [path, s])


## A title on a phone's screen, the news due or not.
func _title(screen: Vector2i, due := true) -> CanvasLayer:
	var vp := SubViewport.new()
	vp.size = screen
	vp.disable_3d = true
	root.add_child(vp)
	var t: CanvasLayer = Title.new()
	if due:
		t.expect_news()
	vp.add_child(t)
	await process_frame
	t._process(0.2)
	_expect(t.news == null, "the news covers the title before it was seen")
	t._process(Title.NEWS_AT)
	return t


## The item up now has had its time; the title and the news go on by a frame until the next one is up (its pictures load).
func _time_up(t: CanvasLayer) -> void:
	var n: Control = t.news
	var i: int = n.index
	for frame in 4:
		n._process(0.016)
	n._t0 -= int(News.ITEM_S * 1000.0) + 100
	n._voice_end = 0
	for frame in 600:
		n._process(0.016)
		if n.index != i or not n.playing:
			return
		await process_frame
	_expect(false, "item %d never ends" % (i + 1))


func _watched(screen: Vector2i) -> void:
	var tag := "%dx%d" % [screen.x, screen.y]
	var t := await _title(screen)
	var n: Control = t.news
	_expect(n != null and t.reading(), "%s: the news did not start" % tag)
	if n == null:
		return
	_expect(not t._logo.visible and not t._card.visible and t._skip_btn.visible, "%s: the logo or a tip lies over the news, or SKIP is missing" % tag)
	var view := Rect2(Vector2.ZERO, Vector2(screen))
	_expect(n.get_global_rect().is_equal_approx(view), "%s: the picture covers %s" % [tag, n.get_global_rect()])
	for i in n.items.size():
		_expect(n.index == i and n._shown["bg"] != null and n._shown["layers"].size() == n.items[i]["layers"].size(), "%s: item %d has no picture" % [tag, i + 1])
		for code: String in ["pl", "en"]:
			t.choose_language(code)
			await process_frame
			n.layout()
			var words := (n._panel as Control).get_global_rect()
			_expect(view.encloses(words), "%s: item %d (%s): the words %s leave the screen" % [tag, i + 1, code, words])
			for other: Control in [t._go, t._skip_btn] + t._lang_btns:
				_expect(not words.intersects(other.get_global_rect()), "%s: item %d (%s): the words lie on %s" % [tag, i + 1, code, other.name])
		_expect(not (t._skip_btn as Control).get_global_rect().intersects(t._go.get_global_rect()), "%s: SKIP lies on the bar" % tag)
		if i == 0:
			n._speak_in = -1
			n._t0 -= 60000
			n._voice_end = Time.get_ticks_msec() + 5000
			n._process(0.016)
			_expect(n.index == 0, "%s: a sentence that is still read is cut" % tag)
			t.choose_language("pl")
			_expect(n._speak_in >= 0 and Time.get_ticks_msec() - n._t0 < 1000, "%s: a new language does not start the sentence again" % tag)
		await _time_up(t)
	_expect(not t.reading() and t.news != null and t._card.visible and not t._skip_btn.visible, "%s: after the last item the tips are not back over its picture" % tag)
	_expect(_hows(t) == "watched watched watched watched", "%s: the report says %s" % [tag, _hows(t)])
	for row: Dictionary in t.news_report:
		_expect(PlayStats.clean("news", row).get("props", {}) == row, "%s: the statistics drop a part of %s" % [tag, row])
	t.get_viewport().queue_free()
	await process_frame


func _tapped() -> void:
	var t := await _title(SCREENS[1])
	var n: Control = t.news
	var picture := Vector2(SCREENS[1]) * Vector2(0.5, 0.4)
	_expect(t._aside.text == t._word("news"), "while she reads, the bar promises \"%s\" for a tap" % t._aside.text)
	while not n._in(1):
		await process_frame
	t._input(_tap(picture))
	_expect(n.index == 1 and not t.queued, "a tap on the picture is not only the next item")
	t._input(_tap((t._go as Control).get_global_rect().get_center()))
	_expect(t.queued and n.index == 1, "the bar does not keep the start while the news plays")
	t._input(_tap((t._go as Control).get_global_rect().get_center()))
	_expect(not t.queued, "a second tap on the bar does not take the start back")
	t.set_ready()
	t._input(_tap(picture))
	_expect(not t._gone, "a tap meant for the picture starts the game as the bar becomes the button")
	t._process(Title.NEWS_GUARD + 0.1)
	t._input(_tap(picture))
	_expect(t._gone, "a tap does not start the game while the news still plays")
	_expect(_hows(t) == "tapped start", "the report says %s" % _hows(t))
	t.get_viewport().queue_free()
	await process_frame


func _skipped() -> void:
	for by_key: bool in [false, true]:
		var t := await _title(SCREENS[2])
		if by_key:
			var esc := InputEventKey.new()
			esc.keycode = KEY_ESCAPE
			esc.pressed = true
			t._input(esc)
		else:
			t._input(_tap((t._skip_btn as Control).get_global_rect().get_center()))
		_expect(t.news == null and t._logo.visible and t._card.visible and not t._skip_btn.visible and not t.queued, "SKIP does not bring the title back as it was")
		_expect(_hows(t) == "skipped", "the report says %s" % _hows(t))
		t._process(Title.NEWS_AT + 1.0)
		_expect(t.news == null, "the news comes back after SKIP")
		t.get_viewport().queue_free()
		await process_frame


## No news: a later launch, a start kept before it began, a city that is in at once.
func _early() -> void:
	var t := await _title(SCREENS[1], false)
	_expect(t.news == null and t._logo.visible and t._card.visible, "a later launch gets the news")
	t.get_viewport().queue_free()
	for ready: bool in [false, true]:
		var vp := SubViewport.new()
		vp.size = SCREENS[1]
		root.add_child(vp)
		t = Title.new()
		t.expect_news()
		vp.add_child(t)
		await process_frame
		if ready:
			t.set_ready()
		else:
			t.queued = true
		t._process(Title.NEWS_AT + 0.1)
		_expect(t.news == null, "the news starts for a player who already goes")
		vp.queue_free()
		await process_frame


func _hows(t: CanvasLayer) -> String:
	return " ".join(PackedStringArray((t.news_report as Array).map(func(r: Dictionary) -> String: return r["how"])))


func _tap(at: Vector2) -> InputEventScreenTouch:
	var e := InputEventScreenTouch.new()
	e.pressed = true
	e.position = at
	return e


func _expect(ok: bool, why: String) -> void:
	if not ok:
		_problems += 1
		print("news: " + why)
