extends Node
## Everybody's lines: the original Polish lines with English subtitles from
## data/dialogue.json, by group (radio_host, kebab_vendor, passenger, traffic...).
## line() picks one without repeating a group's lines until they have all been
## used; a line can carry notes that limit it to a situation ({"only": "roof"}).
## say() speaks one through the speech bubbles (bubbles.gd).
##
## It also runs the city's chatter: an AI driver the player hits, or holds up for a
## while, sometimes shouts a "traffic" line from its car; and the radio host reads
## a "radio_host" line on the radio's ticker every minute or two on a station.
## Loop MW-5: on PÓŁNOC FM the host is Kuba, reading `radio_polnoc` (the station's ident first
## after a tune), on air only: the radio's host_group() says which group, or "" for silence
## (the daytime reruns). Never sooner than 60 s after his last line.

## The city reacts (story PR 6): after story chapter 1, KEBAB FM's host sometimes greets the driver
## who drove Kebabulo (radio_host lines `mlask`). main.gd's: () -> bool, chapter 1 done. Unset: never.
var story_heard: Callable
const MLASK_CHANCE := 0.25
## One offer slot PR 6 (F 2026-12-10, "how to tell players about Mirek's garage"): the host
## sometimes reads Mirek's ad (radio_host lines `garage`) while an upgrade is affordable there.
## garage.gd's setup sets it: () -> bool. Unset: never.
var garage_ad: Callable
const GARAGE_AD_CHANCE := 0.2
## Wawa-life step 1 (docs/design/wawa-life.md section 5): what is on in the city now. In a KEBAB FM
## or MORDOR FM slot the host names one fact of city_now.gd `facts`, with CITY_CHANCE, from
## data/dialogue.json `radio_city` (the line made for its tag, `{what}` filled), not one of the last
## CITY_MEMORY he named. main.gd's: the game clock (-> {hour, weekday}; unset: he only jokes), the
## city life node (Fat Thursday) and the 11 listopada node, each may be null. `city_now`, when set
## (checks), gives the facts instead.
## The message director's context now (hud.gd context_now; unset: always free). The host holds a
## due line while it is a chase or a scripted moment, and says it when that ends, instead of the
## ticker dropping it unheard (build 20 plan v3).
var host_context: Callable
var city_clock: Callable
var city_life: Node
var event_day: Node
var city_now: Callable
const CITY_CHANCE := 0.45
const CITY_MEMORY := 4
## The ids of the facts he named, the latest last (at most CITY_MEMORY), and how many (--radio-log, checks).
var city_said: Array = []
var city_lines := 0

## Loop 2b: time spent in this script's per-frame work since the bench last read it (µs).
var spent_usec := 0

const Chatter := preload("res://scripts/chatter.gd")
const Messages := preload("res://scripts/messages.gd")
const Lang := preload("res://scripts/lang.gd")
const CityNow := preload("res://scripts/city_now.gd")
const PATH := "res://data/dialogue.json"
const SHOUT_GAP := 9.0          # seconds between two drivers' shouts
const HOST_GAP := Vector2(60.0, 120.0)
## Beta radio (F, 2026-11-02): the lines between songs on KEBAB FM and MORDOR FM are rarer, a
## surprise every 4 to 5 minutes (PÓŁNOC FM's host Kuba keeps HOST_GAP).
const CITY_GAP := Vector2(240.0, 300.0)
## Loop radio-playlists: the chance the host speaks between two songs, and how long after the
## new title's caption (it holds 4.5 s) he does.
const HOST_BETWEEN := 0.5
const HOST_AFTER_TITLE := 5.0
## By traffic.gd Kind (CAR, TAXI, VAN, BUS, POLICE, BIKE).
const DRIVERS := ["Kierowca", "Taksówkarz", "Dostawca", "Kierowca autobusu", "Policjant", "Motocyklista"]
const LORRY_DRIVER := "Tirowiec"
const STREET_CUT_GROUPS := ["bus_stop", "traffic", "taxi_rank", "kladka", "dog_walkers", "cyclists", "runners", "office"]

var lines := {}
var bubbles: Control
## Loop radio-playlists: a setter, so the host hears the radio's track changes without main.gd
## having to wire them (the radio check's fake radios have no such signal).
var radio: Node:
	set(value):
		radio = value
		if radio != null and radio.has_signal("track_changed") and not radio.track_changed.is_connected(on_track_changed):
			radio.track_changed.connect(on_track_changed)
		if radio != null and radio.has_signal("host_wanted") and not radio.host_wanted.is_connected(speak_now):
			radio.host_wanted.connect(speak_now)
## The radio host waits while this is false (the title screen).
var host_on := true
## Loop 2d-1: a Łuber card is up: the host's next line waits until it goes (then comes at once).
var host_hold := false
## Seconds to the first host line on a station (--host-in=, for screenshots).
var host_first := -1.0

var _bags := {}
var _last := {}
var _rng := RandomNumberGenerator.new()
var _shout_wait := 0.0
var _host_t := 0.0
var _host_next := 90.0
## Loop MW-5: the next PÓŁNOC FM line is the station's ident (after a tune).
var _ident := true


func _ready() -> void:
	_rng.randomize()
	var text := FileAccess.get_file_as_string(PATH)
	var parsed = JSON.parse_string(text)
	if parsed is Dictionary:
		for key in parsed:
			if not String(key).begins_with("_"):
				lines[key] = parsed[key]
	_host_next = host_first if host_first >= 0.0 else _rng.randf_range(_gap().x, _gap().y)


## The fixed words of a UI group (TD-19: words out of code): the [Polish, English] pair whose
## {"only": key} note is `key`, read once per group without a Dialogue node; [key, key] if missing.
static var _fixed := {}
static func words(group: String, key: String) -> Array:
	if not _fixed.has(group):
		var g := {}
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH)) if FileAccess.file_exists(PATH) else null
		for l: Variant in (d.get(group, []) if d is Dictionary else []):
			if l is Array and (l as Array).size() >= 3 and l[2] is Dictionary and (l[2] as Dictionary).has("only"):
				g[str(l[2]["only"])] = [str(l[0]), str(l[1])]
		_fixed[group] = g
	return (_fixed[group] as Dictionary).get(key, [key, key])


## Every line of `group` whose {"only": key} note is `key`, whole ([Polish, English, notes]), for a script that keeps
## its own turn of them; [[key, key, {}]] if there is none.
static var _sets := {}
static func all_words(group: String, key: String) -> Array:
	if not _sets.has(group):
		var g := {}
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH)) if FileAccess.file_exists(PATH) else null
		for l: Variant in (d.get(group, []) if d is Dictionary else []):
			if l is Array and (l as Array).size() >= 3 and l[2] is Dictionary and (l[2] as Dictionary).has("only"):
				(g.get_or_add(str(l[2]["only"]), []) as Array).append(l)
		_sets[group] = g
	return (_sets[group] as Dictionary).get(key, [[key, key, {}]])


## A line of `group` as [Polish, English] (plus its notes, if any), or [] if the
## group has none. Lines with {"only": ...} notes are left out unless `tag` is one
## of them; with `prefer`, a line made for `tag` is picked when there is one.
func line(group: String, tag := "", prefer := false) -> Array:
	return _pick_line(group, tag, prefer)


## Street lines use the same shuffled bags. A screened-out attempt leaves
## every entry in the bag, including when the speaker could become visible later.
func _pick_line(group: String, tag: String, prefer: bool, passing := false, show := Callable()) -> Array:
	var all: Array = lines.get(group, [])
	var fits: Array[int] = []
	var made_for: Array[int] = []
	for i in all.size():
		if passing and not _pass_text_fits(all[i]):
			continue
		var only = notes(all[i]).get("only", null)
		if only == null:
			fits.append(i)
		elif (only is String and only == tag) or (only is Array and tag in only):
			fits.append(i)
			made_for.append(i)
	if prefer and not made_for.is_empty():
		fits = made_for
	if fits.is_empty():
		return []
	# A shuffled bag per group and situation: every line once before any repeats,
	# and never the same line twice in a row.
	var key := "%s|%s|%s" % [group, tag, prefer]
	if passing:
		key += "|" + Lang.code
	var bag: Array = _bags.get(key, [])
	bag = bag.filter(func(i: int) -> bool: return i in fits)
	if bag.is_empty():
		bag = fits.duplicate()
		for k in range(bag.size() - 1, 0, -1):
			var j := _rng.randi() % (k + 1)
			var t = bag[k]
			bag[k] = bag[j]
			bag[j] = t
		if bag.size() > 1 and bag[bag.size() - 1] == _last.get(group, -1):
			bag.reverse()
	var pick: int = bag.back()
	if show.is_valid() and not show.call(all[pick]):
		## Let a different width try next time without spending this joke.
		bag.push_front(bag.pop_back())
		_bags[key] = bag
		return []
	bag.pop_back()
	_bags[key] = bag
	_last[group] = pick
	return all[pick]


func notes(l: Array) -> Dictionary:
	return l[2] if l.size() > 2 and l[2] is Dictionary else {}


func _pass_text_fits(l: Array) -> bool:
	var short := caption(l, true)
	return Lang.pick(l[0], l[1]).length() <= Chatter.PASS_CHARS \
			or Lang.pick(short[0], short[1]).length() <= Chatter.PASS_CHARS


## Keep the catalogue entry intact for voice lookup and history. A replacement can
## itself be a line (the café street), so both cuts use the same place or password.
static func caption(l: Array, moving: bool, fields := {}) -> Array:
	var pair := l
	if moving and l.size() > 2 and l[2] is Dictionary:
		var short: Variant = l[2].get("short")
		if short is Array and short.size() == 2 and short[0] is String and short[1] is String:
			pair = short
	var out := [pair[0], pair[1]]
	for token: String in fields:
		var value := caption(fields[token], moving)
		for k in 2:
			out[k] = String(out[k]).replace(token, value[k])
	return out


## All host sources submit both cuts. The director can release a waiting line
## on the other side of a stop, so the radio must not pick one at source.
func broadcast(station: Node, l: Array, fields := {}, priority := Messages.RADIO,
		on_shown := Callable(), host := false) -> void:
	var full := caption(l, false, fields)
	station.announce(full[0], full[1], priority, on_shown, host, caption(l, true, fields))


## Speaks a line of `group` over `anchor` (a Node3D or a Callable giving a world
## position); returns the line, or [] if there was none. Phase 0.2: `kind` is the line's class in
## the chatter budget (chatter.gd, QUEST by default); a line the budget drops is not used up and
## gives [].
func say(anchor: Variant, speaker: String, group: String, tag := "", seconds := 4.0,
		accent := Color("#ffd23f"), height := 2.6, prefer := false, kind := Chatter.QUEST, key := "", small := false) -> Array:
	if speaker in DRIVERS or speaker == LORRY_DRIVER:
		speaker = ""
	if bubbles != null:
		var street := kind >= Chatter.REACTION and street_speech()
		if kind == Chatter.AMBIENT and not street and bubbles.muted():
			return []  # G16
		if not bubbles.allows(kind, key) and not bubbles.is_talking(anchor):
			return []
		if street:
			var show := func(l: Array) -> bool:
				var short := caption(l, true) if notes(l).has("short") else []
				return bubbles.say(anchor, speaker, l[0], l[1], seconds, accent, height, kind, key, small, "", short)
			return _pick_line(group, tag, prefer, bubbles.chatter.passing(), show)
	var l := line(group, tag, prefer)
	if l.is_empty() or bubbles == null:
		return l
	var old_cut: Array = notes(l).get("legacy_short", []) if group in STREET_CUT_GROUPS else caption(l, true)
	if not bubbles.say(anchor, speaker, l[0], l[1], seconds, accent, height, kind, key, small, "", old_cut):
		return []
	return l


## Existing city ticks use this before considering their nearby speakers.
func passing_street() -> bool:
	return bubbles != null and bubbles.has_method("passing_street") and bubbles.passing_street()


## A passer-by could be heard now: no caption (the radio's news, a quest's line) holds the one speaking place.
func street_free() -> bool:
	return not street_speech() or bubbles.messages.street_slot_open()


func street_speech() -> bool:
	return bubbles != null and bubbles.has_method("street_view") and bubbles.street_view()


## `say` for ambient chatter: nothing (and no line used up) while the player drives fast (G16),
## while the car struggles, while a card is up or inside the budget's gap (chatter.gd).
func say_ambient(anchor: Variant, speaker: String, group: String, tag := "", seconds := 4.0,
		accent := Color("#ffd23f"), height := 2.6, prefer := false) -> Array:
	return say(anchor, speaker, group, tag, seconds, accent, height, prefer, Chatter.AMBIENT)


## `say` for someone reacting to the player (a shout, a near miss, a horn): chatter.gd REACTION.
func say_reaction(anchor: Variant, speaker: String, group: String, tag := "", seconds := 4.0,
		accent := Color("#ffd23f"), height := 2.6, prefer := false, key := "") -> Array:
	return say(anchor, speaker, group, tag, seconds, accent, height, prefer, Chatter.REACTION, key)


## The check attaches only to a floating line the bubble owner actually accepted.
func exposure_line(anchor: Variant, clock: Callable) -> Dictionary:
	return bubbles.exposure_line(anchor, clock) if bubbles != null else {}


# --- drivers' shouts ------------------------------------------------------------------

## The player's car hit an AI car (traffic.bumped_driver).
func on_driver_bumped(d) -> void:
	if d.node == null and not d.ghost and _rng.randf() < 0.7:
		_shout(d, "bump")


## An AI car has been held up behind the stopped player (traffic.blocked_by_player).
func on_driver_blocked(d) -> void:
	if _rng.randf() < 0.6:
		_shout(d)


## Phase 0.2: a reaction (chatter.gd): one in its window, a bump's only for a hard enough hit,
## none while the car struggles.
func _shout(d, key := "") -> void:
	if _shout_wait > 0.0 or bubbles == null or not bubbles.allows(Chatter.REACTION, key):
		return
	var anchor: Callable = d.speech_anchor(d.size.y + 0.4)
	var street := street_speech()
	var said := say_reaction(anchor, "", "traffic", "", 3.0, Color("#e2574c"), 2.6, false, key)
	if not street or not said.is_empty():
		_shout_wait = SHOUT_GAP


# --- the radio host -------------------------------------------------------------------

func on_station_changed(_index: int, _station: Dictionary) -> void:
	_host_t = 0.0
	_ident = true
	if host_first < 0.0:
		_host_next = _rng.randf_range(_gap().x, _gap().y)


## Loop radio-playlists: between two songs (one ran out on its own: `natural`) the host
## sometimes speaks, a few seconds after the new title's caption, through the same timer, so
## host_hold (a Łuber card) and the title screen still keep him quiet.
func on_track_changed(_info: Dictionary, _track: Dictionary, natural: bool) -> void:
	# Loop MW-5: not sooner than HOST_GAP.x after his last line.
	if natural and host_first < 0.0 and _rng.randf() < HOST_BETWEEN and _host_t >= _gap().x - HOST_AFTER_TITLE:
		_host_t = maxf(_host_t, _host_next - HOST_AFTER_TITLE)


func _process(dt: float) -> void:
	var t0 := Time.get_ticks_usec()
	_frame(dt)
	spent_usec += Time.get_ticks_usec() - t0


func _frame(dt: float) -> void:
	_shout_wait = maxf(0.0, _shout_wait - dt)
	if radio == null or radio.station < 0 or not host_on:
		return
	var group := _host_group()
	if group == "":
		_host_t = 0.0  # loop MW-5: the reruns: silent, and a full gap once he is back on air
		return
	_host_t += dt
	if _host_t >= _host_next:
		if host_hold:
			return  # loop 2d-1
		if host_context.is_valid() and int(host_context.call()) >= 2:
			return  # a race, a chase, a scripted moment: stays due
		_speak(group)


## The gap between two host lines on the tuned station: CITY_GAP for the radio_host jokes,
## HOST_GAP for PÓŁNOC FM's Kuba.
func _gap() -> Vector2:
	if radio == null or radio.station < 0 or _host_group() == "radio_host":
		return CITY_GAP
	return HOST_GAP


## Loop MW-5: the group the host reads now ("" = silent): the radio's host_group(), or
## "radio_host" for a radio without one (the checks' fakes).
func _host_group() -> String:
	return String(radio.host_group()) if radio.has_method("host_group") else "radio_host"


func _speak(group: String) -> void:
	_host_t = 0.0
	host_first = -1.0
	_host_next = _rng.randf_range(_gap().x, _gap().y)
	var l: Array = []
	var city := false
	if group == "radio_polnoc" and _ident:
		l = ident()
	_ident = false
	if l.is_empty() and group == "radio_host" and story_heard.is_valid() and _rng.randf() < MLASK_CHANCE and bool(story_heard.call()):
		l = line(group, "mlask", true)
	if l.is_empty() and group == "radio_host" and _on_kebab_fm() and garage_ad.is_valid() and _rng.randf() < GARAGE_AD_CHANCE and bool(garage_ad.call()):
		l = line(group, "garage", true)
	if l.is_empty() and group == "radio_host" and (city_now.is_valid() or city_clock.is_valid()) and _rng.randf() < CITY_CHANCE:
		l = city_line(city_facts(), _rng.randf())
		city = not l.is_empty()
	if l.is_empty():
		l = line(group)
	if not l.is_empty():
		broadcast(radio, l, {}, Messages.INFO if city else Messages.RADIO, Callable(), true)


## KEBAB FM (`nocna_fm`) is on: Mirek's ad runs there only, not on RONDO FM or MORDOR FM, which read
## the same radio_host lines (Codex review of the one offer PR 6).
func _on_kebab_fm() -> bool:
	return radio != null and radio.has_method("station_index") and int(radio.station) == int(radio.station_index("nocna_fm"))


## Wawa-life step 1: what is on in the city now (city_now.gd), from the game clock and the two nodes.
func city_facts() -> Array[Dictionary]:
	if city_now.is_valid():
		return city_now.call()
	if not city_clock.is_valid():
		return []
	var c: Dictionary = city_clock.call()
	var extra := {
		"fat_thursday": city_life != null and bool(city_life.get("fat_thursday")),
		"independence": event_day != null and event_day.has_method("active") and bool(event_day.call("active")),
	}
	return CityNow.facts(float(c.get("hour", 12.0)), int(c.get("weekday", 1)), extra)


## Wawa-life step 1: the host's line about one of `facts` (city_now.gd) he has not named lately, as
## a line with both the full and short versions filled, or [] if none is available.
func city_line(facts: Array[Dictionary], roll: float) -> Array:
	var f := CityNow.pick(facts, city_said, roll)
	if f.is_empty():
		return []
	var l := line("radio_city", String(f["tag"]), true)
	if l.size() < 2:
		return []
	city_said.append(f["id"])
	while city_said.size() > CITY_MEMORY:
		city_said.pop_front()
	city_lines += 1
	var what := [String(f["pl"]), String(f["en"])]
	if f.has("where"):
		var w := line("radio_city_where", String(f["where"]), true)
		if w.size() >= 2:
			what = w
	var fields := {"{what}": what}
	var full := caption(l, false, fields)
	full.append({"short": caption(l, true, fields)})
	return full


## Beta radio (2026-11-02): Warsaw's typical afternoon high by month (°C, Jan..Dec); the
## greeting's temperature is this, 6 lower at night, give or take 2 by the date.
const WARSAW_HIGH := [1, 3, 8, 15, 20, 23, 25, 25, 19, 13, 7, 2]


## The greeting's choices for the hour, the weather and the date: `part` (morning, day, evening,
## night), `sky` (rain, warm, mild, cold) and the temperature `t`. The text and the voice clips
## (greeting_clips.gd) both use it, so what she says matches the ticker.
func greeting_parts(hour: float, rain: bool, month: int, day: int) -> Dictionary:
	var part := "night"
	if hour >= 5.0 and hour < 11.0:
		part = "morning"
	elif hour >= 11.0 and hour < 18.0:
		part = "day"
	elif hour >= 18.0 and hour < 22.0:
		part = "evening"
	var t := int(WARSAW_HIGH[clampi(month, 1, 12) - 1])
	if hour < 7.0 or hour >= 21.0:
		t -= 6
	t += posmod(day * 7 + month * 3, 5) - 2
	var sky := "rain" if rain else ("warm" if t >= 18 else ("mild" if t >= 8 else "cold"))
	return {"part": part, "sky": sky, "t": t}


## Beta radio: the host's hello when the game starts: a hello for the hour, the weather with a
## temperature for the month and the hour, and a sign-off (radio_hello_*, radio_weather_*,
## radio_bye in dialogue.json). [Polish, English].
func greeting(hour: float, rain: bool, month: int, day: int) -> Array:
	var p := greeting_parts(hour, rain, month, day)
	var part: String = p["part"]
	var sky: String = p["sky"]
	var t: int = p["t"]
	var hello := line("radio_hello_" + part)
	var weather := line("radio_weather_" + sky)
	var bye := line("radio_bye", part)
	var out := ["", ""]
	for l: Array in [hello, weather, bye]:
		for k in 2:
			if l.size() > k:
				out[k] = (String(out[k]) + " " + String(l[k]).replace("{t}", stopnie(t) if k == 0 else degrees(t))).strip_edges()
	return out


## "20 stopni", "22 stopnie", "1 stopień", "minus 3 stopnie".
static func stopnie(t: int) -> String:
	var n := absi(t)
	var word := "stopni"
	if n == 1:
		word = "stopień"
	elif n % 10 >= 2 and n % 10 <= 4 and (n % 100 < 12 or n % 100 > 14):
		word = "stopnie"
	return ("minus %d %s" % [n, word]) if t < 0 else ("%d %s" % [n, word])


static func degrees(t: int) -> String:
	return ("minus %d degree%s" % [absi(t), "" if absi(t) == 1 else "s"]) if t < 0 else ("%d degree%s" % [t, "" if t == 1 else "s"])


## Beta radio: the host says the greeting now, and his next line waits a full gap after it.
func greet(hour: float, rain: bool, month: int, day: int) -> void:
	if radio == null or radio.station < 0 or _host_group() != "radio_host":
		return
	var l := greeting(hour, rain, month, day)
	if String(l[0]) == "":
		return
	_host_t = 0.0
	_host_next = _rng.randf_range(_gap().x, _gap().y)
	radio.announce(l[0], l[1], Messages.RADIO, Callable(), true)


## Loop MW-5: PÓŁNOC FM's ident, the `radio_polnoc` line that names the station ("86,0").
func ident() -> Array:
	for l: Array in lines.get("radio_polnoc", []):
		if String(l[0]).contains("86,0"):
			return l
	return []


## Loop MW-5: the host speaks at once (the 02:00 beat on Plac Trzech Krzyży), if he is on air.
func speak_now() -> void:
	if radio == null or not host_on:
		return
	var group := _host_group()
	if group != "":
		_speak(group)
