extends Node
## The napkin, LISTA "zanim powiesz, że jesteś stąd" (F 2026-11-26; docs/design/story-structure.md,
## "The napkin"): Kebabulo's list of 14 places where Warsaw lives (not tourist sights: a beer on
## Plac Zbawiciela, a coffee rave, matcha, vinyl, pyzy, the steps at sunset, Karowa's hairpin...).
## Lines in data/napkin.json; each is ticked once, by being there at its hour.
##
## Thin on purpose: no trigger code of its own. A line is one or more egg-shaped dicts
## ({trigger, at}) run through egg_book.gd's static `step` (stop, pass; its `conditions`: hours,
## look), so the napkin and the eggs agree on what "stopped at a place at night" means. Its
## conditions are looser than the eggs on the same places (e02, e06, e14, e26): not duplicates.
##
## Opens after story chapter 1 (story_arc.gd `is_done("tajny")`: Kebabulo hands it over). Every
## line ticks now (PHASE_NOW 2, story plan v3 section E): a line with a `price` is bought on one
## side card first (KUP · 31 zł / NIE DZIŚ; too poor, NA ZESZYT still ticks it), and at a line's
## place out of its hours one card offers the clock's jump (Zamknięte. Wrócić o 2:00? PRZESKOCZ /
## NIE; main.gd's `_story_skip_to`, the time owner's jump). One card per visit: after an answer the
## line waits until the car has left its place. The cards' words are napkin.json's `cards`.
## A tick: wallet.gd `napkin` (line id -> the real date, yyyymmdd), +5 respect, a "LISTA n/14" note,
## the blip, and `ticked(id)` (play_stats.gd "discover", kind "napkin"). Checked at 2 Hz over at
## most ~20 points; nothing per frame but the timer.
## The city reacts (story plan v3, "A living cast, cheaply"; story PR 6): a friend whose chapter is
## done is seen again at one napkin place (napkin.json `seen`: chapter -> line), with one line of
## dialogue.json `story_seen` (tag: the chapter) in a bubble by the slow car, once a session each;
## and once a session, rarely, a passer-by at a napkin place knows you ("To ten od kebsa!", tag `fan`).
## The dawn dedication (story PR 6 part 2): once every story chapter is done, the first free moment
## brings one card, KEBAB FM's dedication from the story's friends (dialogue.json `quest_book`), +150
## respect, saved as [intro] `qdawn` so it comes once; the host reads it on the ticker too.

signal ticked(id: String)

const EggBook := preload("res://scripts/egg_book.gd")
const StoryArc := preload("res://scripts/story_arc.gd")
const QuestBook := preload("res://scripts/quest_book.gd")
const Notebook := preload("res://scripts/notebook.gd")
const Lang := preload("res://scripts/lang.gd")
const Messages := preload("res://scripts/messages.gd")
const Access := preload("res://scripts/access.gd")
const Props := preload("res://scripts/props.gd")
const Models := preload("res://scripts/models.gd")
const PATH := "res://data/napkin.json"
const CHECK_EVERY := 0.5
## The lines with a phase up to this one tick now (2: all, since the buy and off-hours cards).
const PHASE_NOW := 2
## The car is away from a line's place past this many times its `within`: a card it left is taken
## down, and a line asked about may ask again.
const AWAY_K := 2.5
## Paper: the note's colour.
const COLOUR := Color("#f3e2b8")

## napkin.json's lines plus `n` (from 1) and `spots` (Array of egg-shaped dicts: {trigger, at}).
var lines: Array[Dictionary] = []
var by_id := {}
var respect := 5
var wallet: Node
var hud: CanvasLayer
## main.gd `_egg_state` (pos, kmh, flying, hour, look, sun, away...).
var probe: Callable
var blip: Callable
## (hour: float) -> bool: the clock's jump (main.gd `_story_skip_to`). Unset: no off-hours card.
var skip_to: Callable
## () -> bool: nothing else is on (main.gd `_world_free`). Unset: free.
var world_free: Callable
## napkin.json's `cards`: the buy and off-hours cards' words ([pl, en] each).
var words := {}
## The line whose card is up ("" none) and what the card asks ("buy" or "jump").
var asking := ""
var ask_kind := ""
## Lines answered on this visit (id -> true): no second card until the car leaves the place.
var _asked := {}
var spent_usec := 0
## dialogue.gd, for the city's words (`story_seen`); unset: none.
var dialogue: Node
## napkin.json's `seen`: a chapter's id -> the napkin line where its friend turns up.
var seen := {}
## Who has been seen this session (chapter id -> true; "fan" for the passer-by).
var _seen_now := {}
## The car is near a `seen` place within this many times the line's `within`, below SEEN_KMH.
const SEEN_K := 1.5
const SEEN_KMH := 25.0
## The passer-by's chance at each check the car stands at a napkin place (once a session).
var fan_chance := 0.05
var _rng := RandomNumberGenerator.new()
## The radio (radio.gd): the dialogue's own (main.gd sets `dialogue.radio`) unless a check sets it.
var radio: Object
## [intro]'s key for the dawn dedication (the date it was shown), and its respect.
const DAWN_KEY := "qdawn"
const DAWN_RESPECT := 150
## The dawn card is up (ours).
var dawn_up := false
## The friend seen again stands there (napkin.json `seen_look`: shirt and trousers per chapter): one
## MeshInstance3D made on first use, shown FIGURE_LIFE s or until the car is FIGURE_GONE m away, at
## FIGURE_STEP m from the car towards the place, facing the car. +1 draw call only while it shows.
const FIGURE_LIFE := 25.0
const FIGURE_GONE := 60.0
const FIGURE_STEP := 3.0
var looks := {}
var figure: MeshInstance3D
var _figure_t := 0.0
## A spot's memory between checks ("id#k" -> egg_book.gd's mem).
var _mem := {}
var _t := 0.0


## Reads napkin.json (no map). False if it is missing or broken.
func load_lines() -> bool:
	if not FileAccess.file_exists(PATH):
		return false
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if not d is Dictionary:
		push_error("napkin: %s does not parse" % PATH)
		return false
	respect = int(d.get("respect", 5))
	words = d.get("cards", {})
	seen = d.get("seen", {})
	looks = d.get("seen_look", {})
	_rng.randomize()
	lines.clear()
	by_id.clear()
	for l: Dictionary in d.get("lines", []):
		var line := l.duplicate(true)
		line["n"] = lines.size() + 1
		line["spots"] = []
		by_id[str(l["id"])] = lines.size()
		lines.append(line)
	return true


## Puts each line's points on the map: `places` (notebook.gd: id -> Vector2), `origin` (the map's
## [lat0, lon0]). A line with no point found never ticks (and says so).
func setup(places: Dictionary, origin: Array) -> void:
	if lines.is_empty() and not load_lines():
		return
	var none := PackedStringArray()
	for line in lines:
		var pts := points(line, places, origin)
		var spots: Array = []
		var any_hour: Array = []
		var loose: Dictionary = (line["trigger"] as Dictionary).duplicate()
		loose.erase("hours")
		for p in pts:
			spots.append({"trigger": line["trigger"], "at": p})
			any_hour.append({"trigger": loose, "at": p})
		line["spots"] = spots
		# The same spots at any hour: met there out of hours, the clock's jump is offered.
		line["any_hour"] = any_hour if (line["trigger"] as Dictionary).has("hours") else []
		if spots.is_empty():
			none.append(str(line["id"]))
	print("napkin: %d lines (%d now), %d with no place%s" % [lines.size(), live_count(), none.size(),
			(": " + ", ".join(none)) if not none.is_empty() else ""])


## A line's points: its notebook places, its [lat, lon] points and its map points.
static func points(line: Dictionary, places: Dictionary, origin: Array) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for id: Variant in line.get("places", []):
		var at: Variant = places.get(str(id), Vector2.INF)
		if at is Vector2 and at != Vector2.INF:
			out.append(at)
	for ll: Variant in line.get("latlon", []):
		out.append(Notebook.project(origin, float(ll[0]), float(ll[1])))
	for xz: Variant in line.get("xz", []):
		out.append(Vector2(float(xz[0]), float(xz[1])))
	return out


## Chapter 1 opens the experience list. Friend inscriptions still require a finish.
func is_open() -> bool:
	return wallet != null and StoryArc.is_cleared("tajny", wallet.intro, wallet.jobs)


static func is_live(line: Dictionary) -> bool:
	return int(line.get("phase", 1)) <= PHASE_NOW


func live_count() -> int:
	return lines.filter(func(l: Dictionary) -> bool: return is_live(l)).size()


func is_done(id: String) -> bool:
	return wallet != null and wallet.napkin.has(id)


func done_count() -> int:
	var n := 0
	for line in lines:
		n += int(is_done(str(line["id"])))
	return n


func _process(dt: float) -> void:
	if lines.is_empty() or not probe.is_valid():
		return
	_t += dt
	if _t < CHECK_EVERY:
		return
	var step_s := _t
	_t = 0.0
	if not is_open():
		return
	var t0 := Time.get_ticks_usec()
	tick(probe.call(), step_s)
	spent_usec += Time.get_ticks_usec() - t0


## One check on `s` (the probe's state), `dt` seconds after the last: ticks every line met, or
## asks first (a line with a price; a line's place out of its hours).
func tick(s: Dictionary, dt: float) -> void:
	if bool(s.get("away", false)):
		return
	if dawn_up:
		dawn_up = hud != null and hud.card_is(self)
		return
	if asking == "" and dawn_due() and _can_card():
		_show_dawn()
		return
	if asking != "" and (far(lines[by_id[asking]], s) or (hud != null and not hud.card_is(self))):
		_drop_card()
	for line in lines:
		var id := str(line["id"])
		if not is_live(line) or is_done(id):
			continue
		if _asked.has(id):
			if far(line, s):
				_asked.erase(id)
			continue
		if met(line, s, _mem, dt):
			if int(line.get("price", 0)) <= 0:
				record(id)
			elif asking == "" and _can_card():
				_ask(line, "buy")
		elif asking == "" and skip_to.is_valid() and _met_any_hour(line, s, dt) and _can_card():
			_ask(line, "jump")
	_figure_tick(s, dt)
	_city_words(s)


## The city's words (see the head): a friend seen again, the passer-by. Bubbles only, never a card.
func _city_words(s: Dictionary) -> void:
	if dialogue == null or wallet == null or float(s.get("kmh", 0.0)) > SEEN_KMH or bool(s.get("flying", false)):
		return
	var pos: Vector3 = s["pos"]
	for ch: String in seen:
		var id := str(seen[ch])
		if _seen_now.has(ch) or not by_id.has(id) or not StoryArc.is_done(ch, wallet.intro, wallet.jobs):
			continue
		if near(lines[by_id[id]], s, SEEN_K):
			var friend: Array = StoryArc.chapter(ch).get("friend", ["", ""])
			var at := _stand_at(lines[by_id[id]], pos)
			if _say(at, Lang.pick(friend[0], friend[1]), ch):
				_seen_now[ch] = true
				_show_figure(ch, at, pos)
				print("napkin: %s seen again at %s" % [ch, id])
			return
	if _seen_now.has("fan") or float(s.get("kmh", 0.0)) > 5.0 or _rng.randf() >= fan_chance:
		return
	for line in lines:
		if near(line, s, 1.0):
			if _say(pos + Vector3(1.8, 0.0, 0.0), "", "fan"):
				_seen_now["fan"] = true
				print("napkin: a passer-by knows you at %s" % line["id"])
			return


## Where the friend stands: FIGURE_STEP m from the car towards the line's nearest spot (on the car's
## ground; the car itself when the spot is right under it).
static func _stand_at(line: Dictionary, pos: Vector3) -> Vector3:
	var best := Vector2.INF
	for spot: Dictionary in line.get("spots", []):
		var p: Vector2 = spot["at"]
		if best == Vector2.INF or p.distance_to(Vector2(pos.x, pos.z)) < best.distance_to(Vector2(pos.x, pos.z)):
			best = p
	var d := best - Vector2(pos.x, pos.z) if best != Vector2.INF else Vector2.ZERO
	if d.length() < 0.5:
		d = Vector2(1.0, 0.0)
	d = d.normalized() * clampf(d.length(), 1.5, FIGURE_STEP)
	return pos + Vector3(d.x, 0.0, d.y)


## The friend's figure up at `at`, facing the car at `car`, in their colours.
func _show_figure(ch: String, at: Vector3, car: Vector3) -> void:
	var look: Array = looks.get(ch, ["#3a6ea5", "#2d3442"])
	if figure == null:
		figure = MeshInstance3D.new()
		figure.name = "SeenFriend"
		figure.material_override = Models.material()
		figure.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		figure.scale = Vector3.ONE * 1.35
		add_child(figure)
	figure.mesh = Props.person(Color(str(look[0])), Color(str(look[1])))
	figure.position = at
	var to_car := Vector2(car.x - at.x, car.z - at.z)
	figure.rotation.y = atan2(to_car.x, to_car.y)
	figure.visible = true
	_figure_t = FIGURE_LIFE


## The figure goes after its time, or once the car has left.
func _figure_tick(s: Dictionary, dt: float) -> void:
	if figure == null or not figure.visible:
		return
	_figure_t -= dt
	var pos: Vector3 = s["pos"]
	if _figure_t <= 0.0 or Vector2(pos.x, pos.z).distance_to(Vector2(figure.position.x, figure.position.z)) > FIGURE_GONE:
		figure.visible = false


## The radio the napkin talks to (null: none, as in most checks).
func _radio() -> Object:
	if radio != null:
		return radio
	var r: Variant = dialogue.get("radio") if dialogue != null else null
	return r if r is Object else null


## What a ticked line gives besides the respect (napkin.json `gives`): "track" opens PÓŁNOC FM's
## lowest locked track (radio.gd `unlock_track`, whose toast names it; story plan v3 section E,
## line 3: the record bought with no turntable plays on the radio instead). Returns the note's
## extra words [pl, en] (`gives_note`), or [] when nothing was given (every track open already).
func _give(line: Dictionary) -> Array:
	if str(line.get("gives", "")) != "track":
		return []
	var r := _radio()
	if r == null or not r.has_method("next_locked"):
		return []
	var n := int(r.call("next_locked"))
	if n <= 0 or not bool(r.call("unlock_track", n, "napkin %s" % line["id"])):
		return []
	print("napkin: %s opens the POLNOC FM track %d" % [line["id"], n])
	return line.get("gives_note", [])


## Every story chapter is done and the dawn dedication has not come yet.
func dawn_due() -> bool:
	return wallet != null and not wallet.intro.has(DAWN_KEY) \
			and StoryArc.done_count(wallet.intro, wallet.jobs) >= StoryArc.ids().size()


## The dawn dedication: saved first (it comes once), the respect paid, the card up (ours), and the
## host's line on the ticker when a station is on.
func _show_dawn() -> void:
	var d := Time.get_date_dict_from_system()
	wallet.intro[DAWN_KEY] = int(d["year"]) * 10000 + int(d["month"]) * 100 + int(d["day"])
	wallet.pay(0, DAWN_RESPECT)
	print("napkin: the dawn dedication, +%d respect" % DAWN_RESPECT)
	var on_air := _radio()
	if on_air != null and int(on_air.get("station")) >= 0:
		var r := QuestBook.words("dawn_radio")
		on_air.announce(str(r[0]), str(r[1]))
	if hud == null:
		return
	var head := StoryArc.header(wallet.intro, wallet.jobs)
	var friends_pl := PackedStringArray()
	var friends_en := PackedStringArray()
	for chapter: Dictionary in StoryArc.chapters():
		friends_pl.append(str(chapter["friend"][0]))
		friends_en.append(str(chapter["friend"][1]))
	var body := QuestBook.fmt("dawn_body", [[", ".join(friends_pl), ", ".join(friends_en)], DAWN_RESPECT])
	var ok := word("dawn_ok")
	hud.show_card(str(head[0]), str(body[0]), PackedStringArray(["%s|%s" % ok]), COLOUR, false, str(head[1]), str(body[1]))
	hud.own_card(self)
	dawn_up = true


## The car is within `k` times the line's `within` of one of its spots.
static func near(line: Dictionary, s: Dictionary, k: float) -> bool:
	var pos: Vector3 = s["pos"]
	var r := float((line["trigger"] as Dictionary).get("within", 30.0)) * k
	for spot: Dictionary in line.get("spots", []):
		if Vector2(pos.x, pos.z).distance_to(spot["at"]) <= r:
			return true
	return false


## One `story_seen` bubble over `at` (the friend's figure, or a step beside the car for the passer-by); false when the chatter budget said no.
func _say(at: Vector3, speaker: String, tag: String) -> bool:
	return not dialogue.say_ambient(func() -> Vector3: return at, speaker, "story_seen", tag, 4.5, COLOUR, 2.4, true).is_empty()


## The car is away from every one of the line's spots (AWAY_K times its `within`).
static func far(line: Dictionary, s: Dictionary) -> bool:
	var pos: Vector3 = s["pos"]
	var p := Vector2(pos.x, pos.z)
	var r := float((line["trigger"] as Dictionary).get("within", 30.0)) * AWAY_K
	for spot: Dictionary in line.get("spots", []):
		if p.distance_to(spot["at"]) <= r:
			return false
	return true


## The line's trigger without its hours fires: the player is there, the place is shut.
func _met_any_hour(line: Dictionary, s: Dictionary, dt: float) -> bool:
	var loose: Array = line.get("any_hour", [])
	return not loose.is_empty() and met({"id": "%s~" % line["id"], "spots": loose}, s, _mem, dt)


## A card may show: no other card up, nothing else on.
func _can_card() -> bool:
	return (hud == null or not hud.card_showing()) and (not world_free.is_valid() or bool(world_free.call()))


## The hour a line's place opens (a few minutes in, so the clock is inside its window).
static func open_hour(line: Dictionary) -> float:
	var h: Array = (line["trigger"] as Dictionary).get("hours", [-1, -1])
	return -1.0 if float(h[0]) < 0.0 else fmod(float(h[0]) + 0.05, 24.0)


## The card's words `key` from napkin.json, `args` formatted into both: [pl, en].
func word(key: String, args := []) -> Array:
	var w: Array = words.get(key, ["", ""])
	return [_fill(str(w[0]), args), _fill(str(w[1]), args)]


static func _fill(text: String, args: Array) -> String:
	return text % args if "%" in text and not args.is_empty() else text


## Puts up line `line`'s card: "buy" (KUP · price / NIE DZIŚ, NA ZESZYT when too poor) or "jump".
func _ask(line: Dictionary, kind: String) -> void:
	asking = str(line["id"])
	ask_kind = kind
	var title: Array = line["title"]
	var body: Array
	var buttons: PackedStringArray
	if kind == "buy":
		var price := int(line["price"])
		var poor: bool = wallet != null and wallet.zl < price
		body = word("buy_poor" if poor else "buy", [price])
		var yes: Array = word("tab" if poor else "buy_yes", [price])
		var no: Array = word("buy_no")
		buttons = PackedStringArray(["%s|%s" % yes, "%s|%s" % no])
	else:
		var at := "%d:00" % int(open_hour(line))
		body = word("closed", [at])
		var yes: Array = word("jump_yes")
		var no: Array = word("jump_no")
		buttons = PackedStringArray(["%s|%s" % yes, "%s|%s" % no])
	print("napkin: %s card for %s" % [kind, asking])
	if hud == null:
		return
	var head: Array = word("head")
	hud.show_side_card("%s · %s" % [head[0], title[0]], str(body[0]), buttons, COLOUR,
			"%s · %s" % [head[1], title[1]], str(body[1]))
	hud.own_card(self)


## The card's button `index` (hud.gd TD-16: the card is ours). Buy: 0 pays (or puts it on the tab)
## and ticks; jump: 0 moves the clock to the opening hour, and the line ticks as usual from there.
func card_pressed(index: int) -> void:
	if dawn_up:
		dawn_up = false
		if hud != null and hud.card_is(self):
			hud.hide_card()
		print("napkin: the dawn card closed: free roam")
		return
	if asking == "":
		return
	var id := asking
	var kind := ask_kind
	var line := lines[by_id[id]]
	_drop_card()
	if index != 0:
		_asked[id] = true
		print("napkin: %s card for %s: not now" % [kind, id])
		return
	if kind == "buy":
		var price := int(line["price"])
		var paid: bool = wallet != null and wallet.spend(price)
		print("napkin: %s %s" % [id, "bought, -%d zl" % price if paid else "on the tab"])
		record(id, 0, [] if paid else word("tab_note"))
	elif skip_to.is_valid():
		var ok := bool(skip_to.call(open_hour(line)))
		print("napkin: %s: the clock jumps to %.2f (%s)" % [id, open_hour(line), "ok" if ok else "refused"])
		if not ok:
			_asked[id] = true


## Takes our card down (a press, the car left, another card took its place).
func _drop_card() -> void:
	if hud != null and hud.card_is(self):
		hud.hide_card()
	asking = ""
	ask_kind = ""


## Line `line` met in state `s`: any of its spots fires egg_book.gd's `step` (`mem`: "id#k" ->
## that spot's memory).
static func met(line: Dictionary, s: Dictionary, mem: Dictionary, dt: float) -> bool:
	var spots: Array = line.get("spots", [])
	for k in spots.size():
		var key := "%s#%d" % [line["id"], k]
		if not mem.has(key):
			mem[key] = {}
		if EggBook.step(spots[k], s, mem[key], dt):
			return true
	return false


## Line `id` ticked for the first time: the save, the respect, the note (and `extra`, [pl, en]: the
## tab's line), the blip. False if it was ticked already (or isn't a line).
func record(id: String, date := 0, extra := []) -> bool:
	if wallet == null or not by_id.has(id) or is_done(id):
		return false
	var line := lines[by_id[id]]
	wallet.napkin[id] = date if date > 0 else EggBook.today()
	if respect > 0:
		wallet.pay(0, respect)  # pay() saves
	else:
		wallet.save()
	var title: Array = line["title"]
	var note: Array = (line.get("note", ["", ""]) as Array).duplicate()
	var gift := _give(line)
	if gift.size() == 2:
		note = ["%s %s" % [note[0], gift[0]], "%s %s" % [note[1], gift[1]]]
	if extra.size() == 2:
		note = ["%s %s" % [note[0], extra[0]], "%s %s" % [note[1], extra[1]]]
	print("napkin: ticked %s %s (%d/%d): +%d respect" % [id, title[0], done_count(), lines.size(), respect])
	if hud != null:
		hud.show_note(Lang.pick("LISTA %d/%d", "THE LIST %d/%d") % [done_count(), lines.size()],
				"%s\n%s · %s" % [Lang.pick(title[0], title[1]), Lang.pick(note[0], note[1]),
				Lang.pick("+%d szacunku", "+%d respect") % respect], COLOUR, Messages.INFO,
				Lang.pick("LISTA", "THE LIST"), Lang.pick(title[0], title[1]))
	if blip.is_valid():
		blip.call()
	Access.buzz(30, 0.4)
	ticked.emit(id)
	return true
