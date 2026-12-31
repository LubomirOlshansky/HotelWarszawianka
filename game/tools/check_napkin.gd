extends SceneTree
## The napkin, LISTA (napkin.gd, data/napkin.json; F 2026-11-26), headless, no map. Checks that:
## - there are 14 lines with unique ids, a title and a note in Polish and English (at most 70
##   characters each), a stop or pass trigger, and a point: every `places` id is a notebook place
##   (places.json), `latlon`/`xz` points are numbers; all 14 tick now (phase 2), three with a price;
## - the napkin is shut until story chapter 1 is done (story_arc.gd), then each line ticks at its
##   place at its hour (3 s stopped, or a slow pass), and not outside its hours, not too fast, not
##   without the Dusk look;
## - a line with a price asks first (KUP pays and ticks; NIE DZIŚ waits until the car leaves; too
##   poor, NA ZESZYT ticks for free); out of hours at the place one card offers the clock's jump
##   (PRZESKOCZ calls skip_to with the opening hour, NIE waits until the car leaves);
## - a tick saves the real date in wallet.gd `napkin`, pays the respect once and emits `ticked`.
##   godot --headless --path game --script res://tools/check_napkin.gd

const Napkin := preload("res://scripts/napkin.gd")
const Notebook := preload("res://scripts/notebook.gd")
const Wallet := preload("res://scripts/wallet.gd")
const StoryArc := preload("res://scripts/story_arc.gd")
const QuestBook := preload("res://scripts/quest_book.gd")
const Fakes := preload("res://tools/fakes.gd")
const MAX_LEN := 70
const ORIGIN := [52.234, 21.024]

var problems: Array[String] = []


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	var wallet: Wallet = Wallet.new()
	wallet.persistent = false
	root.add_child(wallet)
	var nap: Napkin = Napkin.new()
	nap.wallet = wallet
	root.add_child(nap)
	if not nap.load_lines():
		print("check_napkin: no data/napkin.json")
		quit(1)
		return
	var nb: Notebook = Notebook.new()
	nb.load_places()
	_check_data(nap, nb)
	nb.free()
	# Every place far from the others (and from the real lat/lon points near the origin).
	var places := {}
	var i := 1
	for line in nap.lines:
		for pid: Variant in line.get("places", []):
			places[str(pid)] = Vector2(i * 1000.0, 5000.0)
			i += 1
	nap.setup(places, ORIGIN)
	var ticks: Array[String] = []
	nap.ticked.connect(func(id: String) -> void: ticks.append(id))
	var ticked := _check_ticks(nap, wallet, ticks)
	_check_city(nap, wallet)
	_check_dawn(nap, wallet)
	_check_vinyl(nap, wallet)
	_check_failed_buys(nap)
	var total := nap.lines.size()
	nap.free()
	wallet.free()
	if problems.is_empty():
		print("check_napkin: OK (%d lines, %d tick now at their place and hour, not outside them)" % [total, ticked])
		quit(0)
	else:
		for p in problems:
			print("  PROBLEM " + p)
		print("check_napkin: %d problems" % problems.size())
		quit(1)


func _check_failed_buys(nap: Napkin) -> void:
	var previous: Node = nap.wallet
	var radio := preload("res://scripts/radio.gd").new()
	var unlocks: Array[int] = []
	var ticks: Array[String] = []
	var ticked := func(id: String) -> void: ticks.append(id)
	nap.ticked.connect(ticked)
	radio.track_unlocked.connect(func(n: int, _track: Dictionary, _why: String) -> void: unlocks.append(n))
	radio.stations = [{"id": radio.POLNOC, "free": 0, "tracks": [{"title": "Fixture"}]}]
	nap.radio = radio
	for id: String in ["matcha", "winyl", "pyzy"]:
		var price := int(nap.lines[nap.by_id[id]]["price"])
		var shop := Fakes.ShopWrite.new(id, price + 10, 7)
		nap.wallet = shop.wallet
		radio.wallet = shop.wallet
		var buy := func() -> void:
			nap.asking = id
			nap.ask_kind = "buy"
			nap.card_pressed(0)
		shop.block()
		buy.call()
		if not shop.failed() or shop.wallet.zl != price + 10 or nap.is_done(id) or shop.wallet.respect != 7 \
				or not shop.wallet.tracks.is_empty() or not unlocks.is_empty() or not ticks.is_empty():
			problems.append(id + ": failed napkin purchase keeps the money, line, respect and vinyl")
		shop.unblock()
		buy.call()
		if not shop.committed(10, -price) or ticks != [id] or not shop.receipt.has_section_key("napkin", id) \
				or shop.receipt.get_value("wallet", "respect", -1) != 7 + nap.respect:
			problems.append(id + ": retry saves the line, respect and price together")
		if id == "winyl" and (unlocks != [1] or not shop.receipt.has_section_key("polnoc", "track_1")):
			problems.append("vinyl: the retry saves and announces the radio track once")
		unlocks.clear()
		ticks.clear()
		shop.close()
	nap.ticked.disconnect(ticked)
	nap.wallet = previous
	nap.radio = null
	radio.free()


func _check_data(nap: Napkin, nb: Notebook) -> void:
	if nap.lines.size() != 14:
		problems.append("%d lines, want 14 (F's 13 places, the cinemas as one, Mazowiecka as one)" % nap.lines.size())
	if nap.live_count() != 14:
		problems.append("%d lines tick now, want all 14" % nap.live_count())
	var priced := nap.lines.filter(func(l: Dictionary) -> bool: return int(l.get("price", 0)) > 0).size()
	if priced != 3:
		problems.append("%d lines with a price, want 3 (matcha, winyl, pyzy)" % priced)
	for k: String in ["head", "buy", "buy_poor", "buy_yes", "buy_no", "tab", "tab_note", "closed", "jump_yes", "jump_no"]:
		var w: Array = nap.word(k, [31])
		if str(w[0]) == "" or str(w[1]) == "":
			problems.append("napkin.json cards: no '%s' in Polish and English" % k)
	var ids := {}
	for line in nap.lines:
		var id := str(line.get("id", ""))
		if ids.has(id):
			problems.append("%s: the id twice" % id)
		ids[id] = true
		for k: String in ["title", "note"]:
			var pair: Variant = line.get(k)
			if not pair is Array or (pair as Array).size() != 2 or str(pair[0]).strip_edges() == "" or str(pair[1]).strip_edges() == "":
				problems.append("%s: no %s in Polish and English" % [id, k])
				continue
			for s: Variant in pair:
				if str(s).length() > MAX_LEN:
					problems.append("%s: '%s' is %d characters (at most %d)" % [id, s, str(s).length(), MAX_LEN])
		var kind := str((line.get("trigger", {}) as Dictionary).get("kind", ""))
		if not kind in ["stop", "pass"]:
			problems.append("%s: trigger '%s' (stop or pass)" % [id, kind])
		var n := 0
		for pid: Variant in line.get("places", []):
			n += 1
			if not nb.by_id.has(str(pid)):
				problems.append("%s: place '%s' is not in places.json" % [id, pid])
		for pt: Variant in line.get("latlon", []) + line.get("xz", []):
			n += 1
			if not pt is Array or (pt as Array).size() != 2:
				problems.append("%s: a point %s is not two numbers" % [id, pt])
		if n == 0:
			problems.append("%s: no place and no point" % id)


## Out of hours at the place: one jump card; NIE waits until the car leaves; PRZESKOCZ asks the
## clock for the opening hour. Never a tick.
func _check_jump(nap: Napkin, id: String, at: Vector2, slow: float, out: float, look: String) -> void:
	var asked: Array[float] = []
	nap.skip_to = func(h: float) -> bool:
		asked.append(h)
		return true
	var s := _state(at, slow, out, look)
	_stay(nap, s, 4.0)
	if nap.asking != id or nap.ask_kind != "jump":
		problems.append("%s: no jump card at %.1f h (asking '%s' %s)" % [id, out, nap.asking, nap.ask_kind])
	nap.card_pressed(1)
	_stay(nap, s, 4.0)
	if nap.asking != "":
		problems.append("%s: a second card after NIE on the same visit" % id)
	_leave(nap)
	_stay(nap, s, 4.0)
	if nap.asking == id:
		nap.card_pressed(0)
	var want := Napkin.open_hour(nap.lines[nap.by_id[id]])
	if asked.size() != 1 or absf(asked[0] - want) > 0.001:
		problems.append("%s: PRZESKOCZ asked the clock for %s, want [%.2f]" % [id, asked, want])
	_leave(nap)
	nap.skip_to = Callable()
	if nap.is_done(id):
		problems.append("%s ticked out of hours through the jump card" % id)


## A line with a price: NIE DZIŚ ticks nothing (and asks again only after leaving); too poor,
## NA ZESZYT ticks it for free (the tick is checked by the caller); with money, KUP pays.
func _check_buy(nap: Napkin, wallet: Wallet, line: Dictionary, s: Dictionary) -> void:
	var id := str(line["id"])
	var price := int(line["price"])
	wallet.zl = price + 10
	_stay(nap, s, 4.0)
	if nap.asking != id or nap.ask_kind != "buy":
		problems.append("%s: no buy card (asking '%s' %s)" % [id, nap.asking, nap.ask_kind])
	if nap.is_done(id):
		problems.append("%s ticked before the buy card" % id)
	nap.card_pressed(1)
	_stay(nap, s, 4.0)
	if nap.asking != "" or nap.is_done(id):
		problems.append("%s: asked again or ticked after NIE DZIŚ on the same visit" % id)
	_leave(nap)
	if id == "pyzy":
		wallet.zl = 0  # one line on the tab
	_stay(nap, s, 4.0)
	nap.card_pressed(0)
	_leave(nap)
	var want := 0 if id == "pyzy" else 10
	if wallet.zl != want:
		problems.append("%s: %d zł left after KUP, want %d" % [id, wallet.zl, want])


## The hour in the middle of [a, b] (wrapping midnight), and one outside it.
static func hours_in_out(h: Array) -> Array[float]:
	var a := float(h[0])
	var b := float(h[1])
	var len := b - a if a <= b else b + 24.0 - a
	return [fmod(a + len * 0.5, 24.0), fmod(b + (24.0 - len) * 0.5, 24.0)]


## The city reacts (story PR 6): a friend is seen again at their napkin place only once their chapter
## is done, only slow, once a session; the passer-by once; every `seen` entry has its place and words.
func _check_city(nap: Napkin, wallet: Wallet) -> void:
	var heard := Fakes.Dialogue.new()
	heard.say_words = ["…", "…"]
	nap.dialogue = heard
	nap.fan_chance = 0.0
	var dlg: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	var tags := {}
	for l: Array in (dlg as Dictionary).get("story_seen", []):
		tags[str(l[2]["only"])] = true
		if str(l[0]).length() > MAX_LEN or str(l[1]).length() > MAX_LEN:
			problems.append("story_seen line over %d characters: %s" % [MAX_LEN, l[0]])
	for ch: String in nap.seen:
		if not nap.by_id.has(str(nap.seen[ch])) or StoryArc.number(ch) < 2:
			problems.append("seen %s -> %s: no such chapter or napkin line" % [ch, nap.seen[ch]])
		if not tags.has(ch):
			problems.append("seen %s: no story_seen line" % ch)
	if not tags.has("fan"):
		problems.append("story_seen: no passer-by (fan) line")
	var line: Dictionary = nap.lines[nap.by_id[str(nap.seen["padel"])]]
	var at: Vector2 = (line["spots"] as Array)[0]["at"]
	wallet.intro.erase("qdone_padel")
	nap.tick(_state(at, 5.0, 10.0), 0.5)
	if not heard.said.is_empty():
		problems.append("Kuba seen again before padel is done: %s" % [heard.said])
	wallet.intro["qdone_padel"] = 1
	nap.tick(_state(at, 60.0, 10.0), 0.5)
	if not heard.said.is_empty():
		problems.append("Kuba seen again from a fast car: %s" % [heard.said])
	nap.tick(_state(at, 5.0, 10.0), 0.5)
	nap.tick(_state(at, 5.0, 10.0), 0.5)
	if heard.said != ["story_seen:padel"] or heard.speakers != ["Kuba"]:
		problems.append("Kuba is seen again once, slow, at the coffee rave, after padel: %s %s" % [heard.said, heard.speakers])
	var fig: MeshInstance3D = nap.figure
	if fig == null or not fig.visible or Vector2(fig.position.x, fig.position.z).distance_to(at) > Napkin.FIGURE_STEP + 0.01:
		problems.append("Kuba's figure stands within %.0f m of the car, towards the coffee rave" % Napkin.FIGURE_STEP)
	if fig != null and fig.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
		problems.append("the friend's figure casts no sun shadow (draw calls)")
	for ch: String in nap.seen:
		if not nap.looks.has(ch) or (nap.looks[ch] as Array).size() != 2:
			problems.append("seen %s: no seen_look [shirt, trousers]" % ch)
	nap.tick(_state(at + Vector2(Napkin.FIGURE_GONE + 10.0, 0.0), 5.0, 10.0), 0.5)
	if fig != null and fig.visible:
		problems.append("Kuba's figure goes once the car has left")
	heard.forget()
	nap.fan_chance = 1.0
	var other: Dictionary = nap.lines[nap.by_id["karowa"]]
	var at2: Vector2 = (other["spots"] as Array)[0]["at"]
	for k in 3:
		nap.tick(_state(at2, 0.0, 10.0), 0.5)
	if heard.said != ["story_seen:fan"] or heard.speakers != [""]:
		problems.append("the passer-by speaks once a session at a napkin place: %s" % [heard.said])
	nap.dialogue = null
	heard.free()


## The dawn dedication (story PR 6 part 2): not before every chapter is done; then once, on the first
## free moment, as one card of ours with +150 respect; its button closes it; never again.
func _check_dawn(nap: Napkin, wallet: Wallet) -> void:
	var hud := Fakes.Hud.new()
	root.add_child(hud)
	nap.hud = hud
	var far := _state(Vector2(-90000, -90000), 0.0, 6.0)
	var ids := StoryArc.ids()
	for k in ids.size() - 1:
		wallet.intro["qdone_" + ids[k]] = 1
	wallet.intro.erase("qdone_" + ids[ids.size() - 1])
	wallet.intro[StoryArc.SKIP_KEY + ids[ids.size() - 1]] = 1
	nap.tick(far, 0.5)
	if hud.card != "" or wallet.intro.has(Napkin.DAWN_KEY):
		problems.append("the dawn card came with %d of %d chapters done" % [ids.size() - 1, ids.size()])
	QuestBook.mark_done(wallet.intro, ids[ids.size() - 1])
	hud.card = "someone else's"
	nap.tick(far, 0.5)
	if wallet.intro.has(Napkin.DAWN_KEY):
		problems.append("the dawn card came over another card")
	hud.card = ""
	var before := int(wallet.respect)
	nap.tick(far, 0.5)
	if not (nap.dawn_up and hud.card_is(nap) and hud.buttons == 1):
		problems.append("all chapters done: the dawn card of ours, one button (%s, %d)" % [hud.card, hud.buttons])
	var all_done := "%d/%d" % [ids.size(), ids.size()]
	if not hud.card.ends_with(all_done) or not hud.card_en.ends_with(all_done):
		problems.append("the dawn headings count all chapters in both languages: %s / %s" % [hud.card, hud.card_en])
	if int(wallet.respect) != before + Napkin.DAWN_RESPECT or not wallet.intro.has(Napkin.DAWN_KEY):
		problems.append("the dawn pays %d respect once and is saved (%d -> %d)" % [Napkin.DAWN_RESPECT, before, wallet.respect])
	if hud.body.contains("%") or hud.body_en.contains("%"):
		problems.append("the dawn's words keep a %% after formatting")
	for chapter: Dictionary in StoryArc.chapters():
		var friend: Array = chapter["friend"]
		if not hud.body.contains(str(friend[0])) or not hud.body_en.contains(str(friend[1])):
			problems.append("the dawn dedication is missing %s in one language" % [friend])
	hud.press(0)
	if nap.dawn_up or hud.card != "":
		problems.append("the dawn card's button closes it (%s)" % hud.card)
	nap.tick(far, 0.5)
	nap.tick(far, 0.5)
	if hud.card != "" or int(wallet.respect) != before + Napkin.DAWN_RESPECT:
		problems.append("the dawn dedication comes once")
	nap.hud = null
	hud.free()


## The vinyl line gives a PÓŁNOC FM track (the lowest locked), once; with every track open it still
## ticks, without the extra words; a line without `gives` opens nothing.
func _check_vinyl(nap: Napkin, wallet: Wallet) -> void:
	var r := preload("res://scripts/radio.gd").new()
	var unlocks: Array = []
	r.track_unlocked.connect(func(n: int, _track: Dictionary, why: String) -> void: unlocks.append([n, why]))
	r.stations = [{"id": r.POLNOC, "free": 2, "tracks": [{}, {}, {"title": "Fixture"}]}]
	r.wallet = wallet
	nap.radio = r
	var gives := PackedStringArray()
	for line in nap.lines:
		if str(line.get("gives", "")) != "":
			gives.append(str(line["id"]))
			if str(line["gives"]) != "track" or (line.get("gives_note", []) as Array).size() != 2:
				problems.append("%s gives \"%s\" with a two-language gives_note" % [line["id"], line["gives"]])
	if gives != PackedStringArray(["winyl"]):
		problems.append("only the vinyl line gives something (%s)" % ", ".join(gives))
	wallet.napkin.erase("winyl")
	wallet.napkin.erase("pyzy")
	nap.record("pyzy")
	if not unlocks.is_empty():
		problems.append("the pyzy line opened a track (%s)" % str(unlocks))
	var note: Array = nap.lines[nap.by_id["winyl"]].get("gives_note", ["", ""])
	if not (nap.record("winyl") and unlocks == [[3, "napkin winyl"]] and wallet.tracks.has(3)):
		problems.append("the vinyl opens the lowest locked track, 3 (%s)" % str(unlocks))
	if nap.record("winyl") or unlocks.size() != 1:
		problems.append("the vinyl gives its track once")
	wallet.napkin.erase("winyl")
	if not nap.record("winyl") or unlocks.size() != 1:
		problems.append("with every track open the vinyl still ticks and gives nothing (%s)" % str(unlocks))
	if str(note[0]) == "" or str(note[1]) == "":
		problems.append("the vinyl's gives_note has both languages")
	nap.radio = null
	r.free()


func _state(at: Vector2, kmh: float, hour: float, look := "Day") -> Dictionary:
	return {"pos": Vector3(at.x, 0.0, at.y), "kmh": kmh, "flying": false, "alt": 0.0, "hour": hour, "look": look,
			"sun": 30.0, "away": false, "weekday": 5, "live": false}


func _run_ticks(nap: Napkin, s: Dictionary, secs: float) -> void:
	_stay(nap, s, secs)
	_leave(nap)


func _stay(nap: Napkin, s: Dictionary, secs: float) -> void:
	var t := 0.0
	while t < secs:
		nap.tick(s, 0.5)
		t += 0.5


func _leave(nap: Napkin) -> void:
	nap.tick(_state(Vector2(-90000, -90000), 0.0, 14.0), 0.5)  # leave: a stop starts again


func _check_ticks(nap: Napkin, wallet: Wallet, ticks: Array[String]) -> int:
	var first: Dictionary = nap.lines[0]
	var at0: Vector2 = (first["spots"] as Array)[0]["at"]
	# Shut before chapter 1.
	if nap.is_open():
		problems.append("the napkin is open on a fresh save")
	wallet.intro["tajny"] = 3
	if not nap.is_open():
		problems.append("the napkin is shut after the Tajny klient (stage 3)")
	var ok := 0
	for line in nap.lines:
		var id := str(line["id"])
		var spots: Array = line["spots"]
		if spots.is_empty():
			problems.append("%s: no point on the map after setup" % id)
			continue
		var at: Vector2 = spots[spots.size() - 1]["at"]
		var t: Dictionary = line["trigger"]
		var slow := 0.0 if str(t["kind"]) == "stop" else float(t.get("max_kmh", 20.0)) * 0.5
		var hour := 14.0
		var out := -1.0
		if t.has("hours"):
			var io := hours_in_out(t["hours"])
			hour = io[0]
			out = io[1]
		var look := str(t.get("look", "Day"))
		# Not outside its hours, not without its look, not too fast for a pass, not after 1 s.
		if out >= 0.0:
			_run_ticks(nap, _state(at, slow, out, look), 6.0)
			if nap.is_done(id):
				problems.append("%s ticked at %.1f h, outside %s" % [id, out, t["hours"]])
		if t.has("look"):
			_run_ticks(nap, _state(at, slow, hour, "Day"), 6.0)
			if nap.is_done(id):
				problems.append("%s ticked without the %s look" % [id, t["look"]])
		if t.has("max_kmh"):
			_run_ticks(nap, _state(at, float(t["max_kmh"]) + 20.0, hour, look), 2.0)
			if nap.is_done(id):
				problems.append("%s ticked at %.0f km/h" % [id, float(t["max_kmh"]) + 20.0])
		if str(t["kind"]) == "stop":
			_run_ticks(nap, _state(at, 0.0, hour, look), 1.0)
			if nap.is_done(id):
				problems.append("%s ticked after 1 s stopped" % id)
		if out >= 0.0:
			_check_jump(nap, id, at, slow, out, look)
		var before := wallet.respect
		if int(line.get("price", 0)) > 0:
			_check_buy(nap, wallet, line, _state(at, slow, hour, look))
		else:
			_run_ticks(nap, _state(at, slow, hour, look), 4.0)
		if not nap.is_done(id):
			problems.append("%s did not tick at its place at %.1f h (%s)" % [id, hour, t])
			continue
		ok += 1
		if wallet.respect != before + nap.respect:
			problems.append("%s paid %d respect, want %d" % [id, wallet.respect - before, nap.respect])
		if int(wallet.napkin[id]) < 20260101:
			problems.append("%s saved %s, not a date" % [id, wallet.napkin[id]])
		if not id in ticks:
			problems.append("%s: no `ticked` signal" % id)
		# Once: again there pays nothing.
		before = wallet.respect
		if nap.record(id):
			problems.append("%s ticked twice" % id)
		_run_ticks(nap, _state(at, slow, hour, look), 4.0)
		if wallet.respect != before:
			problems.append("%s paid again" % id)
	if ticks.size() != ok:
		problems.append("%d signals for %d ticks" % [ticks.size(), ok])
	if nap.done_count() != ok:
		problems.append("done_count %d, want %d" % [nap.done_count(), ok])
	# A shut napkin ticks nothing through _process: checked by is_open above; the first line's
	# place is a real point.
	if at0 == Vector2.INF:
		problems.append("the first line has no point")
	return ok
