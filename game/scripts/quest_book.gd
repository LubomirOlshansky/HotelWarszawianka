extends RefCounted
## The QUESTS screen's contents (F's ask 2026-11-17: "make the map minimalistic and a separate
## quests screen with a big QUESTS button on the map, tabs like questlines, side jobs and so on,
## where the player taps and sees a description, and what is done, how many deliveries"). The plan:
## https://claude.ai/artifact/EdLnFk5DtfTakCMq2JeRzn; the research behind it (Fable, 2026-11-17):
## the map answers "where", the journal answers "what and how far along", and the bridge between
## them is one action, SHOW ON MAP (Chinatown Wars' PDA, Zelda's Adventure Log, Genshin's quest menu).
##
## Pure (no nodes): main.gd `_fill_map_list` gathers the facts, full_map.gd hands them to `tabs`,
## quests_screen.gd draws what comes back, and game/tools/check_quest_book.gd drives it with made-up
## facts. The words are dialogue.json's group "quest_book" (TD-19), one line per key: `words(key)`.
##
## The tabs, in order (a tab with nothing in it is left out, but QUESTLINES, SIDE JOBS and RIVALS
## always show so the player learns where things live):
##   steps       FIRST STEPS, until all seven are done (first_steps.gd): each step,
##               done ones ticked at the bottom, with the place or request that does it;
##   story       HISTORIA · STORY (plan v3, story PR 4): "Doba w Warszawie", the seven chapters in
##               order (story_arc.gd `rows`), each with its friend, its hour, ✓ gold or ✓ silver
##               once done, the next one marked; its buttons are the questline's own (SHOW ON
##               MAP, PHONE), so a chapter starts here as it does from QUESTLINES. Only when
##               main.gd hands over the `arc` fact;
##   stories     QUESTLINES: every friend's questline (story_quests.gd), open ones first, the ones where
##               more happens first (quest_appeal.gd), then nearest; "new" ones (invited, not opened here yet) on top;
##   jobs        SIDE JOBS: one entry per kind of job on offer now (the nearest place of
##               that kind), the fuller ones first (quest_appeal.gd), with how many the player has done (wallet.gd `jobs`);
##   taxi        ŁUBER: the taxi app's driver account (F 2026-11-20): earned ever, the average fare,
##               the rating, rides, best ride and streaks (ride_rules.gd `account`); only when main.gd
##               hands over the `taxi` fact;
##   heli        HELIKOPTER: the missions flown with a load (HELI_LINES), with prerequisites while locked;
##   rivals      RIVALS: the Six (ladder.gd) and the final;
##   collection  COLLECTION: districts, Syrenki, tapes, places found.
##
## One item: {"id", "tab", "title": [pl, en], "sub": [pl, en] (the list row's second line),
## "colour", "who" (the face: a name portraits.gd knows, "" for none), "about": [pl, en],
## "facts": [[label [pl, en], value [pl, en]], ...], "done": bool, "new": bool, "at" (map point or
## INF), "icon": a key of ICONS ("" none), "buttons": [{"key", "words": [pl, en], "entry": the quest_lines entry it hands back,
## "gold": bool}], "played" (1.0 finished before, 0.0 not, 0.5 not counted; jobs and questlines)}. A button's key: "map" (SHOW ON MAP: the entry becomes the quest pin and the map
## looks at it), "untrack" (the pin goes), "start" (a request: a ride, a rescue call, a friend's call,
## the night for the final: main.gd `_on_quest_picked`), "race" (a rival called out: `rung`).

const Lines := preload("res://scripts/quest_lines.gd")
const FirstSteps := preload("res://scripts/first_steps.gd")
const Ladder := preload("res://scripts/ladder.gd")
const Rules := preload("res://scripts/ride_rules.gd")
const StoryArc := preload("res://scripts/story_arc.gd")
const Appeal := preload("res://scripts/quest_appeal.gd")
const Characters := preload("res://scripts/characters.gd")

const DIALOGUE_PATH := "res://data/dialogue.json"
const GROUP := "quest_book"
## The tabs, in the order the screen shows them.
## First 10 minutes plan row 7 (F's go 2026-12-10): one directory in the order a new player meets
## things: the story, friends, jobs (ŁUBER's account on the rides row, no tab of its own), races
## (the Six, plus the boat, chair and drift races), the collection, and the First steps last.
const TABS := ["story", "stories", "jobs", "heli", "rivals", "collection", "steps"]
## The friends' questlines that are races: their rows show under RACES too (`_race_lines`), a gated
## one (the drift questline before the first night meet) as a locked row that says how to open it.
const RACE_LINES := ["meet", "boat", "bokiem"]
## The friends' questlines flown with something on the rope: their rows stand under HELIKOPTER, not ZNAJOMI
## (`_heli_lines`), so the tab comes with the first of them open. A new one joins with its id here (F 2026-12-23:
## every new mission has its category and its place in the menu).
const HELI_LINES := ["speakers", "striker", "cow"]
## The tabs that show even when empty.
const ALWAYS := ["stories", "jobs", "rivals"]
## The side jobs' kinds, in the tab's order among equals (quest_appeal.gd stars go first), and the wallet.gd `jobs` key that counts each ("" none).
const JOB_KINDS := ["kebab", "ride", "call", "sloik", "lezak", "trend", "mlask", "drop", "peacock", "cassette", "garage", "crawl", "chairs", "closed_race", "rally", "bus_tour", "boar_rush", "snow_clear"]
## The side jobs' rows that stand under RACES instead.
const RACE_ROWS := ["job_chairs", "job_closed_race", "job_rally"]
const JOB_COUNT := {"kebab": "kebab", "ride": "podwozka", "call": "rescue", "sloik": "sloik", "lezak": "roundup",
		# Astra bug hunt 2026-12-07 A19: saved trend payouts do not identify the job played.
		"trend": "", "mlask": "", "drop": "", "peacock": "", "cassette": "", "garage": "", "crawl": "crawl", "chairs": "", "closed_race": "", "rally": "", "bus_tour": "bus_tour", "boar_rush": "boar_rush", "snow_clear": "snow_clear"}
## A questline's wallet.gd `jobs` key, where its runs are counted on their own ("" none: the coffee
## run and padel are paid as "trend", with the other trend jobs).
const STORY_COUNT := {"boat": "boat_race", "rave": "rave", "dekalog": "dekalog_tour", "kino": "kino_tour", "meet": "meet_race",
		"tesla": "ev_tow", "bokiem": "bokiem", "cow": "cow_lift", "speakers": "speaker_lift", "striker": "striker_lift", "wedding": "wedding"}
## Each item's icon (game/art/quest_icons/<name>.png, made with Codex on 2026-11-17 for F's ask "an
## icon for each quest"): by questline id, job group, First step id or tab. A missing file draws the
## item's colour dot instead (`icon`).
const ICON_DIR := "res://art/quest_icons/"
## The wallet intro key prefix that marks a questline NEW in QUESTS (a turned-down invite, `mark_invite`).
const NEW_KEY := StoryArc.NEW_KEY
## The wallet intro key prefix of a questline played to its end (F 2026-11-25: its friend never phones
## again; the QUESTS screen and the start spot still start it on purpose).
const DONE_KEY := "qdone_"
## A questline won, not only finished (story_arc.gd's GOLD_KEY, the same key).
const GOLD_KEY := StoryArc.GOLD_KEY
## A story chapter's run under way (fix-plan v2, "Dokończymy?"): set when it starts and cleared when
## it ends in the game, any way. Still there next session: the app closed mid-run, and the friend
## calls back early to finish it.
const RUN_KEY := StoryArc.RUN_KEY
## The run mark's value for a replay of a chapter already done (`mark_run`; a first run writes 1).
const RUN_REPLAY := 2
## The side questlines that save their stage (wedding.gd): a run cut short by a closed app goes on from there.
const RESUMING := ["wedding"]
const ICONS := {"kebab": "kebab", "ride": "ride", "call": "rescue", "rescue": "rescue", "sloik": "jars", "lezak": "scooter",
		"trend": "trend", "mlask": "foodvan", "drop": "drop", "peacock": "peacock", "cassette": "cassette", "garage": "garage", "crawl": "club", "chairs": "chair", "closed_race": "rivals", "rally": "rivals", "bus_tour": "bus", "boar_rush": "boar", "snow_clear": "garage",
		"boat": "boat", "rave": "rave", "smola": "club", "tajny": "kebab", "dekalog": "film_tour", "wedding": "wedding", "kawa": "coffee", "padel": "padel", "palety": "padel",
		"meet": "meet", "bokiem": "meet", "kino": "cinema", "tesla": "ev_tow", "cow": "cow", "speakers": "rave", "striker": "striker", "race": "rivals", "rivals": "rivals", "final": "rivals",
		"heli": "heli", "police": "police", "districts": "collection", "syrenki": "collection", "tapes": "cassette",
		"places": "collection", "collection": "collection"}
const GOLD := Color("#ffd23f")
## How a mission is played (F 2026-12-23: "mark whether it is a helicopter or a car mission, and the
## mini-games"): the small mark on its QUESTS icon and on its pin on the full map (MapIcons MODE_*).
## By questline id or job row id. Driven ones carry no mark (F's pick 2026-12-23), so anything not
## here has none. A new helicopter mission, boat or mini-game adds its id here.
const MODES := {"cow": "heli", "speakers": "heli", "striker": "heli", "tesla": "heli", "job_call": "heli", "job_peacock": "heli",
		"job_cassette": "heli", "boat": "boat", "chairs": "game", "job_chairs": "game", "padel": "game", "palety": "game"}
## Tabs whose rows are not missions, so they carry no mark.
const UNMARKED_TABS := ["collection", "steps"]


## The mode of the row or questline `id` ("story_", "arc_", "heli_" and "race_" rows are their questline's).
static func mode(id: String) -> String:
	for prefix: String in ["story_", "arc_", "heli_", "race_"]:
		id = id.trim_prefix(prefix)
	return str(MODES.get(id, ""))
const RIVAL_COLOUR := Color("#ff4f6d")
const COLLECTION_COLOUR := Color("#ffd23f")

## dialogue.json's "quest_book" lines by key, read once; the icons loaded so far (null: no file).
static var _words: Dictionary = {}
static var _icons: Dictionary = {}


## The icon for `key` (ICONS), null when there is none (the list draws the colour dot).
static func icon(key: String) -> Texture2D:
	var name := str(ICONS.get(key, ""))
	if name == "":
		return null
	if not _icons.has(name):
		var path := ICON_DIR + name + ".png"
		_icons[name] = load(path) as Texture2D if ResourceLoader.exists(path) else null
	return _icons[name]


## [Polish, English] for one key of dialogue.json's "quest_book" group ([key, key] when missing).
static func words(key: String) -> Array:
	if _words.is_empty():
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(DIALOGUE_PATH)) if FileAccess.file_exists(DIALOGUE_PATH) else null
		var lines: Variant = d.get(GROUP, []) if d is Dictionary else []
		for l: Variant in lines:
			if l is Array and l.size() >= 3 and l[2] is Dictionary and l[2].has("only"):
				_words[str(l[2]["only"])] = [str(l[0]), str(l[1])]
	return _words.get(key, [key, key])


## The words of `key` with `args` put in (both languages; each arg a value, or [pl, en]).
static func fmt(key: String, args: Array) -> Array:
	var w := words(key)
	var pl: Array = []
	var en: Array = []
	for a: Variant in args:
		pl.append(a[0] if a is Array else a)
		en.append(a[1] if a is Array else a)
	return [str(w[0]) % pl, str(w[1]) % en]


## The airborne arrow for a map selection leads to a place the player chose, before any activity starts there.
static func flight_pin(pin: Dictionary) -> Array:
	if pin.has("short"):
		return pin["short"]
	if pin.get("group") == "cassette":
		return words("flight_pin_tape")
	return words("flight_pin_land" if int(pin.get("line", Lines.Line.CAR)) != Lines.Line.HELI else "flight_pin")


## The `stories` facts for `tabs`: one per questline of `defs` (story_quests.gd, with main.gd's
## blurbs), open or closed at `clock` ([hour, weekday]), NEW while `intro` (wallet.gd) marks it.
static func story_facts(defs: Array, clock: Array, intro: Dictionary, jobs := {}) -> Array:
	# StoryQuests preloads Activity, which preloads this script. Resolve it when building rows.
	var story_quests: GDScript = load("res://scripts/story_quests.gd")
	var out: Array = []
	for d: Dictionary in defs:
		if not story_quests.shown(d):
			# The mission's own group can still show a locked row with its prerequisite.
			var unlock: Callable = d.get("unlock", Callable())
			out.append({"id": d["id"], "pl": d["pl"], "en": d["en"], "who": d["who"], "locked": true,
					"colour": d.get("colour", Lines.STORY_COLOUR), "unlock": unlock.call() if unlock.is_valid() else []})
			continue
		var id := str(d["id"])
		var available := StoryArc.admits(id, intro, jobs) or StoryArc.admits(id, intro, jobs, true)
		var progress: Callable = d.get("practice_progress", Callable())
		out.append({"id": d["id"], "pl": d["pl"], "en": d["en"], "who": d["who"], "blurb": d.get("blurb", ["", ""]),
				"hello": d.get("hello", ["", ""]), "practice": progress.call() if progress.is_valid() else {}, "colour": d.get("colour", Lines.STORY_COLOUR), "at": d.get("at", Vector2.INF),
				"map_at": d.get("map_at", Vector2.INF),
				"future": not available, "played": is_done(intro, id), "can_call": available and (d.get("call", Callable()) as Callable).is_valid(),
				"open": story_quests.open_at(d, float(clock[0]), int(clock[1])), "new": intro.has(NEW_KEY + id),
				"when": [story_quests.when_text(d, true), story_quests.when_text(d, false)]})
	return out


## A fixed story start can be pinned and restored even though CALL is a separate entry.
static func story_place(story: Dictionary) -> Dictionary:
	var at: Vector2 = story.get("at", Vector2.INF)
	if at == Vector2.INF:
		return {}
	return Lines.entry("start_" + str(story["id"]), "story", Lines.Line.STORY, str(story["pl"]), str(story["en"]),
			at, story.get("colour", Lines.STORY_COLOUR))


## Sets or clears questline `id`'s run mark (RUN_KEY) in `intro`; true when it changed. The opening
## keeps its own saved stage (tajny_klient.gd). A questline already done
## is a replay the player chose from QUESTS: its mark says so (RUN_REPLAY), so a replay cut short by
## a closed app resumes too (Astra #17, rule 3), while an older stray mark on a done chapter does not.
static func mark_run(intro: Dictionary, id: String, on: bool) -> bool:
	if not resumable(id) or intro.has(RUN_KEY + id) == on:
		return false
	if on:
		intro[RUN_KEY + id] = RUN_REPLAY if is_done(intro, id) or StoryArc.is_skipped(id, intro) else 1
	else:
		intro.erase(RUN_KEY + id)
	return true


## Chapter `id`'s last run was cut short by a closed app: its mark survived, and it is not done or
## the run was a replay of a done chapter (Astra #17: a chosen replay resumes as a first run does).
static func cut_short(intro: Dictionary, id: String) -> bool:
	if not resumable(id) or not intro.has(RUN_KEY + id):
		return false
	return int(intro[RUN_KEY + id]) == RUN_REPLAY or (not is_done(intro, id) and not StoryArc.is_skipped(id, intro))


## Taken up again after a closed app: later story chapters, the named helicopter flights at their
## pickup, and side questlines with their own saved stages.
static func resumable(id: String) -> bool:
	return StoryArc.number(id) >= 2 or id in HELI_LINES or id in RESUMING


## Is questline `id` finished for good (`intro` is wallet.gd's)?
static func is_done(intro: Dictionary, id: String) -> bool:
	return intro.has(DONE_KEY + id)


## Questline `id` was played to its end: remember it, and drop its NEW mark.
static func mark_done(intro: Dictionary, id: String) -> void:
	intro[DONE_KEY + id] = 1
	intro.erase(NEW_KEY + id)
	intro.erase(StoryArc.SKIP_KEY + id)
	StoryArc.clear_attempts(id, intro)


## A questline's run ended with a result (activity.gd `finish`, fix-plan v2 "done means done"): done
## (`qdone_<id>`, silver or gold), or with `gold` won (`qgold_<id>`, story_arc.gd GOLD_KEY; a replay's
## win too). True when it wrote a new mark (the caller saves).
static func mark_result(intro: Dictionary, id: String, gold: bool) -> bool:
	if gold:
		return StoryArc.mark_gold(id, intro)
	if is_done(intro, id):
		return false
	mark_done(intro, id)
	return true


## A questline's call was turned down or rang out (activity.gd `declined`): mark it NEW in QUESTS in
## `intro` (wallet.gd) and return the toast's words, or [] and mark nothing for an id that is no
## questline of `defs` (story_quests.gd). It can't be one under way: `declined` fires only from that
## activity's ringing or offer card. A finished questline never phones again (`mark_done`), but a played one can be started again from QUESTS.
static func mark_invite(intro: Dictionary, defs: Array, id: String) -> Array:
	for d: Dictionary in defs:
		if str(d.get("id", "")) == id:
			if not is_done(intro, id):  # a declined replay of a finished one is not new (Astra #35)
				intro[NEW_KEY + id] = 1
			return fmt("invite_later", [[str(d.get("pl", id)), str(d.get("en", id))]])
	return []


## The tabs for these facts: [{"key", "title": [pl, en], "badge": String ("2/7", "" none), "head":
## [pl, en] (a line over the list, ["", ""] none), "new": how many of its items are new, "items":
## [item, ...]}]. Facts (all optional):
##   car: Vector2; tracked: the quest pin's id ("" none); now: the entry under way ({} none);
##   entries: main.gd `_quest_entries` (places and requests; empty while something runs);
##   steps: [{"id", "pl", "en", "done", "entry"}] all seven in order (first_steps.gd), [] once done;
##   friends: the friends call now (the third First step);
##   arc: story_arc.gd `rows` ([{id, n, title, friend, hour, done, gold, next, cleared, ...}]), [] or missing: no STORY tab;
##   stories: [{"id", "pl", "en", "who", "blurb", "hello", "colour", "at", "future", "can_call", "open", "when", "new"}];
##   chairs: chair_race.gd `facts_of` (the chair race's row: league, races and wins, records, medals, chairs,
##     "new" while the invite's row was not looked at; {} before the invite);
##   jobs: wallet.gd `jobs`; taxi: ride_rules.gd `account` ({} none); rivals: ladder.gd `chips`; final: [text, state] (ladder `rows`' last);
##   night: the final's night button shows; districts: [{"name_pl", "name_en", "found", "pct"}];
##   total: the districts' per cent; syrenki, tapes, places: [found, of]; syrenki_marks, tapes_marks,
##   places_marks: one int a thing to find (-1 not yet, else its chapter).
static func tabs(f: Dictionary) -> Array[Dictionary]:
	var car: Vector2 = f.get("car", Vector2.ZERO)
	var out: Array[Dictionary] = []
	for key: String in TABS:
		var t := {"key": key, "title": words("tab_" + key), "badge": "", "head": ["", ""], "items": [], "new": 0}
		match key:
			"steps":
				var steps: Array = f.get("steps", [])
				if steps.is_empty():
					continue
				var n := 0
				for s: Dictionary in steps:
					n += 1 if bool(s.get("done", false)) else 0
				if n >= steps.size():
					continue
				t["badge"] = "%d/%d" % [n, steps.size()]
				t["head"] = fmt("steps_head", [FirstSteps.STEP_ZL, FirstSteps.RESPECT_ALL])
				t["items"] = _steps(steps, n, car, str(f.get("tracked", "")))
			"story":
				var arc: Array = f.get("arc", [])
				if arc.is_empty():
					continue
				var stories_items := _stories(f.get("stories", []), car, str(f.get("tracked", "")), f.get("jobs", {}))
				t["items"] = _story(arc, stories_items, f.get("opening", {}))
				var n := 0
				for r: Dictionary in arc:
					n += 1 if bool(r.get("done", false)) else 0
				t["badge"] = "%d/%d" % [n, arc.size()]
				t["head"] = fmt("story_head", [arc.size()]) if n < arc.size() else words("story_head_done")
			"stories":
				t["items"] = _stories(f.get("stories", []), car, str(f.get("tracked", "")), f.get("jobs", {}))
				t["head"] = words("stories_head") if bool(f.get("friends", true)) else words("friends_wait")
				for it: Dictionary in t["items"]:
					t["new"] = int(t["new"]) + (1 if bool(it["new"]) else 0)
			"jobs":
				t["items"] = _jobs(f.get("entries", []), car, str(f.get("tracked", "")), f.get("jobs", {}), f.get("chairs", {}), f.get("rally", {}))
				t["items"] = (t["items"] as Array).filter(func(it: Dictionary) -> bool: return not str(it["id"]) in RACE_ROWS)
				_taxi_into(t["items"], f.get("taxi", {}))
				for it: Dictionary in t["items"]:
					t["new"] = int(t["new"]) + (1 if bool(it["new"]) else 0)
				if (t["items"] as Array).is_empty():
					t["head"] = words("busy") if not (f.get("now", {}) as Dictionary).is_empty() else words("empty")
			"heli":
				t["items"] = _heli_lines(f.get("stories", []), car, str(f.get("tracked", "")), f.get("jobs", {}))
				t["head"] = words("heli_head")
			"rivals":
				t["items"] = _rivals(f.get("rivals", []), f.get("final", []), bool(f.get("night", false)), f.get("entries", []), car)
				var tracked := str(f.get("tracked", ""))
				var side: Array = _jobs(f.get("entries", []), car, tracked, f.get("jobs", {}), f.get("chairs", {}), f.get("rally", {})).filter(
						func(it: Dictionary) -> bool: return str(it["id"]) in RACE_ROWS)
				for it: Dictionary in side:
					it["tab"] = "rivals"
				# What can be raced first; what an earlier chapter still locks after it.
				var races: Array = _race_lines(f.get("stories", []), car, tracked, f.get("jobs", {})) + side + t["items"]
				var waits := func(it: Dictionary) -> bool: return bool(it["future"])
				t["items"] = races.filter(func(it: Dictionary) -> bool: return not waits.call(it)) + races.filter(waits)
				for it: Dictionary in side:
					t["new"] = int(t["new"]) + (1 if bool(it["new"]) else 0)
				var won := 0
				for c: Dictionary in f.get("rivals", []):
					won += 1 if str(c.get("state", "")) == "won" else 0
				t["badge"] = "%d/%d" % [won, Ladder.RUNGS.size()]
				t["head"] = words("rivals_head")
			"collection":
				t["items"] = _collection(f)
				if (t["items"] as Array).is_empty():
					continue
				t["badge"] = "%d%%" % int(f.get("total", 0))
		if (t["items"] as Array).is_empty() and not key in ALWAYS:
			continue
		out.append(t)
	_new_to_twins(out)
	return out


## An invite's NEW mark stands on the row the menu shows (`twin`): a friend's questline that is a chapter or
## a race has no row of its own under ZNAJOMI, so a mark left there could never be looked at and cleared.
static func _new_to_twins(tabs_list: Array) -> void:
	for t: Dictionary in tabs_list:
		if str(t["key"]) != "stories":
			continue
		for it: Dictionary in t["items"]:
			var other := twin(tabs_list, str(it["id"]))
			if not bool(it["new"]) or other == str(it["id"]):
				continue
			it["new"] = false
			t["new"] = int(t["new"]) - 1
			var at := find(tabs_list, other)
			for home: Dictionary in tabs_list:
				if str(home["key"]) == str(at[0]):
					home["items"][int(at[1])]["new"] = true
					home["new"] = int(home["new"]) + 1


## The questline (story_quests.gd id) behind the row `id`, whichever of its rows it is; any other row is itself.
static func line_id(id: String) -> String:
	for prefix: String in ["story_", "arc_", "race_", "heli_"]:
		if id.begins_with(prefix):
			return id.trim_prefix(prefix)
	return id


## How many things the QUESTS button counts as new (questlines invited and not opened here yet).
static func new_count(f: Dictionary) -> int:
	var n := 0
	for s: Dictionary in f.get("stories", []):
		n += 1 if bool(s.get("new", false)) else 0
	n += 1 if bool((f.get("chairs", {}) as Dictionary).get("new", false)) else 0
	return n


## The tab the screen opens on: the first one (the story when it is on, else the friends).
static func first_tab(tabs_list: Array) -> String:
	return str(tabs_list[0]["key"]) if not tabs_list.is_empty() else "stories"


## The tab and the index of the item with `id` ("" / -1 none), to open the screen on it.
static func find(tabs_list: Array, id: String) -> Array:
	for t: Dictionary in tabs_list:
		var items: Array = t["items"]
		for i in items.size():
			if str(items[i]["id"]) == id:
				return [str(t["key"]), i]
	return ["", -1]


# --- the menu: groups and rows --------------------------------------------------------------------

## The groups in the order the hub's menu shows them down its left side: First steps on
## top while they last (UX critique step 4, F's go 2026-12-22), then TABS' order. KOLEKCJA has its own tab.
static func groups(tabs_list: Array) -> Array:
	var out: Array = []
	for t: Dictionary in tabs_list:
		if str(t["key"]) == "collection" or shown(tabs_list, t).is_empty():
			continue
		if str(t["key"]) == "steps":
			out.push_front(t)
		else:
			out.append(t)
	return out


## The rows the hub's list shows of tab `t`, as indices into its items: an activity stands in one group
## only (a friend's questline that is a chapter, a race or a helicopter mission is shown there, not under ZNAJOMI too).
static func shown(tabs_list: Array, t: Dictionary) -> Array[int]:
	var out: Array[int] = []
	var items: Array = t["items"]
	for i in items.size():
		var it: Dictionary = items[i]
		if str(t["key"]) == "stories" and twin(tabs_list, str(it["id"])) != str(it["id"]):
			continue
		out.append(i)
	return out


## The one row that stands for item `id`: a friend's questline ("story_<id>") that is also a chapter,
## a race or a helicopter mission is that row, everything else is itself.
static func twin(tabs_list: Array, id: String) -> String:
	if not id.begins_with("story_"):
		return id
	for prefix: String in ["arc_", "race_", "heli_"]:
		var other := prefix + id.trim_prefix("story_")
		if str(find(tabs_list, other)[0]) != "":
			return other
	return id


## The row that is the game's one next step (phone_rules.gd `next_step`, {} none), so QUESTS opens on what
## Pause, the map and the driving screen name: [group key, index], ["", -1] when the menu has no such row.
static func next_row(tabs_list: Array, step: Dictionary) -> Array:
	var id := str(step.get("id", ""))
	match str(step.get("kind", "")):
		"story":
			id = "arc_" + id
		"garage":
			id = "job_garage"
		"trip":
			id = "job_" + str((step.get("entry", {}) as Dictionary).get("group", ""))
		_:
			return ["", -1]
	return find(tabs_list, id)


## How far item `it` is from `car`, for the row's right edge ([pl, en], ["", ""] when it has no place).
static func far(it: Dictionary, car: Vector2) -> Array:
	var at: Vector2 = it.get("at", Vector2.INF)
	if at == Vector2.INF or car == Vector2.INF:
		return ["", ""]
	var d := car.distance_to(at)
	if d < 995.0:
		return ["%d m" % (roundi(d / 10.0) * 10), "%d m" % (roundi(d / 10.0) * 10)]
	var km := "%.1f km" % (d / 1000.0)
	return [km.replace(".", ","), km]


## Item `it`'s second line without what stands at the row's right edge: its distance, and "next" on the row
## marked NEXT (`next`).
static func brief(it: Dictionary, next := false) -> Array:
	var said: Array = words("v_arc_next") if next else []
	var out: Array = []
	for text: String in it["sub"]:
		var kept := PackedStringArray()
		for part in text.split(" · "):
			var bits := part.split(" ")
			if not part in said and not (bits.size() >= 2 and bits[1] in ["m", "km"] and bits[0].replace(",", ".").is_valid_float()):
				kept.append(part)
		out.append(" · ".join(kept))
	return out


## What the collections hold and what is found of each, into `f` (main.gd's facts): `<key>` [found, of]
## and `<key>_marks`, one int a thing: -1 not found, else the ink of its stamp (the notebook's chapter).
static func finds(f: Dictionary, syrenki: Node, cassettes: Node, notes: Node) -> void:
	var put := func(key: String, all: Array, ink: Callable) -> void:
		var marks := all.map(ink)
		f[key] = [marks.size() - marks.count(-1), marks.size()]
		f[key + "_marks"] = marks
	if syrenki != null:
		put.call("syrenki", syrenki.entries, func(x: Dictionary) -> int: return 0 if syrenki.is_found(str(x["id"])) else -1)
	if cassettes != null and cassettes.ready_ok:
		put.call("tapes", cassettes.entries, func(x: Dictionary) -> int: return 0 if cassettes.is_taken(str(x["id"])) else -1)
	if notes != null:
		put.call("places", notes.places, func(x: Dictionary) -> int: return int(x["chapter_i"]) if notes.is_found(str(x["id"])) else -1)


# --- the tabs ------------------------------------------------------------------------------------

static func _item(id: String, tab: String, title: Array, colour: Color, icon_key := "") -> Dictionary:
	return {"id": id, "tab": tab, "title": title, "sub": ["", ""], "colour": colour, "who": "", "about": ["", ""],
			"facts": [], "done": false, "new": false, "at": Vector2.INF, "buttons": [], "icon": icon_key,
			"future": false,
			"mode": "" if tab in UNMARKED_TABS else mode(id)}


## SHOW ON MAP for a place (STOP TRACKING when it is the pin already), a request's own button, or none.
static func _place_buttons(e: Dictionary, tracked: String, start_words: Array = []) -> Array:
	if e.is_empty():
		return []
	var action := str(e.get("action", ""))
	if action == "" and e.get("at", Vector2.INF) != Vector2.INF:
		if str(e["id"]) == tracked and tracked != "":
			return [{"key": "untrack", "words": words("b_untrack"), "entry": e, "gold": false}]
		return [{"key": "map", "words": words("b_map"), "entry": e, "gold": true}]
	if action == Lines.RIVAL_CALL:
		return [{"key": "race", "words": start_words if not start_words.is_empty() else words("b_race_any"), "entry": e, "gold": true}]
	if action != "" and action != Lines.NOW:
		return [{"key": "start", "words": start_words if not start_words.is_empty() else words("b_start"), "entry": e, "gold": true}]
	return []


static func _far(car: Vector2, at: Vector2) -> Array:
	if at == Vector2.INF:
		return ["", ""]
	return [Lines.far_text(car, at, true), Lines.far_text(car, at, false)]


## The seven First steps: the ones left first (the nearest place first, then requests, then the
## ones a button does), the done ones ticked at the bottom. The reward each step left pays is the
## one the next tick pays (the third: a paint and the friends; the seventh: a paint and respect).
static func _steps(steps: Array, n: int, car: Vector2, tracked: String) -> Array:
	var left: Array = []
	var done: Array = []
	var reward := fmt("r_step", [FirstSteps.STEP_ZL])
	if n + 1 == FirstSteps.NOTICED_AT:
		reward = fmt("r_step3", [FirstSteps.STEP_ZL])
	elif n + 1 == FirstSteps.IDS.size():
		reward = fmt("r_step7", [FirstSteps.STEP_ZL, FirstSteps.RESPECT_ALL])
	for s: Dictionary in steps:
		var id := str(s["id"])
		var it := _item("step_" + id, "steps", [str(s["pl"]), str(s["en"])], GOLD, id)
		it["about"] = words("step_%s_about" % id)
		var e: Dictionary = s.get("entry", {})
		if bool(s.get("done", false)):
			it["done"] = true
			it["sub"] = words("v_step_done")
			it["facts"] = [[words("f_done"), words("v_step_done")]]
			done.append(it)
			continue
		if bool(s.get("locked", false)):
			it["locked"] = true
			it["title"] = words("step_workshop")
			it["sub"] = reward
			it["d"] = INF
			left.append(it)
			continue
		it["at"] = e.get("at", Vector2.INF) if not e.is_empty() else Vector2.INF
		it["sub"] = _far(car, it["at"]) if it["at"] != Vector2.INF else reward
		it["facts"] = [[words("f_reward"), reward]]
		if it["at"] != Vector2.INF:
			it["facts"].append([words("f_where"), _far(car, it["at"])])
		it["buttons"] = _place_buttons(e, tracked)
		it["d"] = car.distance_to(it["at"]) if it["at"] != Vector2.INF else (1e8 if not e.is_empty() else 1e9)
		left.append(it)
	left.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["d"]) < float(b["d"]))
	return left + done


## Every questline: new ones first, then open ones nearest first, then closed ones, then those with
## no start spot. The row's second line is when and how far; the detail is the friend's own words.
static func _stories(stories: Array, car: Vector2, tracked: String, jobs: Dictionary) -> Array:
	var out: Array = []
	for s: Dictionary in stories:
		if bool(s.get("locked", false)):
			continue  # shown only under RACES (`_race_lines`)
		var id := str(s["id"])
		var colour: Color = s.get("colour", Lines.STORY_COLOUR)
		var name := [str(s["pl"]), str(s["en"])]
		var it := _item("story_" + id, "stories", name, colour, id)
		var who: Array = s.get("who", ["", ""])
		it["who"] = str(who[1])
		it["new"] = bool(s.get("new", false))
		it["open"] = bool(s.get("open", true))
		var at: Vector2 = s.get("at", Vector2.INF)
		it["at"] = at
		var blurb: Array = s.get("blurb", ["", ""])
		var hello: Array = s.get("hello", ["", ""])
		it["about"] = blurb
		if str(hello[1]) != "":
			it["about"] = [("%s\n\n%s" % [blurb[0], hello[0]]).strip_edges(), ("%s\n\n%s" % [blurb[1], hello[1]]).strip_edges()]
		var open := bool(s.get("open", true))
		var when: Array = s.get("when", ["", ""])
		var when_v: Array = words("v_any") if str(when[1]) == "" else (fmt("v_hours", [when]) if open else fmt("v_closed", [when]))
		if open and str(when[1]) != "":
			when_v = words("v_open")
		var count_key := str(STORY_COUNT.get(id, ""))
		var done_v: Array = []
		it["played"] = 1.0 if bool(s.get("played", false)) else 0.0  # finished before (play_now.gd)
		if count_key != "":
			var n := int(jobs.get(count_key, 0))
			it["played"] = 1.0 if n > 0 else it["played"]
			done_v = fmt("v_times", [n]) if n > 0 else words("v_not_yet")
		var far := _far(car, at)
		it["sub"] = [("%s · %s" % [when_v[0], far[0]]) if far[0] != "" else str(when_v[0]),
				("%s · %s" % [when_v[1], far[1]]) if far[1] != "" else str(when_v[1])]
		it["facts"] = [[words("f_with"), [str(who[0]), str(who[1])]], [words("f_when"), when_v],
				[words("f_where"), far if far[1] != "" else words("v_no_start")]]
		var practice: Dictionary = s.get("practice", {})
		if not practice.is_empty():
			it["practice"] = practice
			it["sub"] = practice.get("next", practice["tally"])
			it["facts"].append([words("f_drift_stars"), practice["tally"]])
			if practice.has("next"):
				it["facts"].append([words("f_drift_next"), practice["next"]])
		var pickup := _far(car, s.get("map_at", Vector2.INF))
		if pickup[1] != "":
			it["facts"][2] = [words("f_call_pickup"), pickup]
		if not done_v.is_empty():
			it["facts"].append([words("f_done"), done_v])
		var future := bool(s.get("future", false))
		it["future"] = future
		if future:
			it["sub"] = words("arc_prerequisite")
		var buttons: Array = [] if future else _place_buttons(story_place(s), tracked)
		if bool(s.get("can_call", false)):
			var call := Lines.entry("story_" + id, "story", Lines.Line.STORY, str(name[0]), str(name[1]), Vector2.INF, colour, "story")
			call["story"] = id
			buttons.append({"key": "start", "words": fmt("b_phone", [[str(who[0]).to_upper(), str(who[1]).to_upper()]]),
					"entry": call, "gold": at == Vector2.INF})
		it["buttons"] = buttons
		it["d"] = (0.0 if it["new"] else 1e7) + 2e6 * (3 - Appeal.stars(id)) + (car.distance_to(at) if at != Vector2.INF else 1e6) + (0.0 if open else 1e8)
		out.append(it)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["d"]) < float(b["d"]))
	return out


## The story's chapters in order (`arc`: story_arc.gd `rows`): the title with its number, the friend
## and the hour, the result once done (gold or silver), "next" on the first one not done. A chapter
## takes its questline's face, words and buttons from QUESTLINES' item (`stories_items`); one with
## no questline here (the opening, before it is on) has none. `opening`: what chapter 1 is to its poster
## (play_now.gd), {"stage": how far a run left in the middle got}.
static func _story(arc: Array, stories_items: Array, opening := {}) -> Array:
	var by_id := {}
	for it: Dictionary in stories_items:
		by_id[str(it["id"]).trim_prefix("story_")] = it
	var out: Array = []
	for r: Dictionary in arc:
		var id := str(r["id"])
		var title: Array = r.get("title", ["", ""])
		var friend: Array = r.get("friend", ["", ""])
		var it := _item("arc_" + id, "story", ["%d. %s" % [int(r["n"]), title[0]], "%d. %s" % [int(r["n"]), title[1]]], GOLD, id)
		var hour := float(r.get("hour", -1.0))
		var at_hour: Array = ["%d:%02d" % [int(hour), int(round(fmod(hour, 1.0) * 60.0))]] if hour >= 0.0 else ["–"]
		var state: Array = words("v_arc_next") if bool(r.get("next", false)) else words("v_arc_later")
		if bool(r.get("done", false)):
			state = words("v_arc_gold") if bool(r.get("gold", false)) else words("v_arc_silver")
		elif bool(r.get("skipped", false)):
			state = words("v_arc_skipped")
		it["done"] = bool(r.get("done", false))
		it["next"] = bool(r.get("next", false))
		it["new"] = it["next"]
		it["sub"] = ["%s · %s" % [friend[0], state[0]], "%s · %s" % [friend[1], state[1]]]
		var future: bool = not (bool(it["new"]) or bool(r.get("cleared", false)))
		it["future"] = future
		it["cast"] = [] if future else Characters.cast(id)  # who the player meets in it; a later chapter's people stay a surprise
		if future:
			it["sub"] = words("arc_prerequisite")
		it["facts"] = [[words("f_with"), [str(friend[0]), str(friend[1])]], [words("f_arc_hour"), [at_hour[0], at_hour[0]]],
				[words("f_arc_result"), state]]
		var own: Dictionary = by_id.get(id, {})
		if not own.is_empty():
			it["who"] = own["who"]
			it["about"] = own["about"]
			it["at"] = own["at"]
			it["played"] = 1.0 if it["done"] else own["played"]
			if not future:
				it["buttons"] = own["buttons"]
		elif id == StoryArc.TAJNY_KEY:
			var call := Lines.entry("story_" + id, "story", Lines.Line.STORY, str(title[0]), str(title[1]), Vector2.INF, GOLD, "story")
			call["story"] = id
			it["who"] = str(friend[1])
			it["about"] = words("tajny_about")
			it["opening"] = opening
			if bool(opening.get("available", true)):
				it["buttons"] = [{"key": "start", "words": fmt("b_phone", [[str(friend[0]).to_upper(), str(friend[1]).to_upper()]]),
						"entry": call, "gold": true}]
			else:
				_lock(it, words("unlock_tajny"))
		var nap: Array = r.get("napkin", ["", ""])
		if it["done"] and str(nap[0]) != "":
			var line := fmt("arc_napkin", [int(r["n"]), nap])
			it["about"] = [("%s\n\n%s" % [line[0], it["about"][0]]).strip_edges(), ("%s\n\n%s" % [line[1], it["about"][1]]).strip_edges()]
		if it["done"] and not bool(r.get("gold", false)) and not (it["buttons"] as Array).is_empty():  # "call whenever you like" needs a button
			it["about"] = [("%s\n\n%s" % [it["about"][0], words("arc_again")[0]]).strip_edges(),
					("%s\n\n%s" % [it["about"][1], words("arc_again")[1]]).strip_edges()]
		out.append(it)
	return out


## The rally owns how its stage versions and medal thresholds read a saved time.
static func rally_facts(w: Node) -> Dictionary:
	if w == null or not w.keep.has("rally"):
		return {}
	var rally: GDScript = load("res://scripts/rally.gd")
	return rally.book_facts(w)


## One entry per kind of side job on offer now: its nearest place (or its request), its count.
static func _jobs(entries: Array, car: Vector2, tracked: String, jobs: Dictionary, chairs: Dictionary = {}, rally: Dictionary = {}) -> Array:
	var best := {}
	for e: Dictionary in entries:
		var g := str(e["group"])
		if not g in JOB_KINDS or str(e.get("action", "")) == Lines.NOW:
			continue
		var at: Vector2 = e.get("at", Vector2.INF)
		var d := car.distance_to(at) if at != Vector2.INF else -1.0
		if not best.has(g) or (at != Vector2.INF and d < float(best[g]["d"])):
			best[g] = {"e": e, "d": d}
	var out: Array = []
	var kinds: Array = []
	for stars: int in [3, 2, 1]:  # F 2026-12-25: the fuller ones first
		kinds += JOB_KINDS.filter(func(g: String) -> bool: return Appeal.stars(g) == stars)
	for g: String in kinds:
		if not best.has(g):
			continue
		var e: Dictionary = best[g]["e"]
		var it := _item("job_" + g, "jobs", words("job_" + g), e.get("colour", GOLD), g)
		it["about"] = words("job_%s_about" % g)
		it["at"] = e.get("at", Vector2.INF)
		it["d"] = float(best[g]["d"]) if it["at"] != Vector2.INF else INF
		var far := _far(car, it["at"])
		var key := str(JOB_COUNT.get(g, ""))
		var n := int(jobs.get(key, 0)) if key != "" else -1
		it["played"] = 1.0 if n > 0 else (0.0 if n == 0 else 0.5)  # 0.5: no count of its own, so it can't be told (play_now.gd)
		if g == "chairs":
			it["played"] = 1.0 if int(chairs.get("races", 0)) > 0 else 0.0
		elif g == "closed_race" and e.has("played"):
			it["played"] = float(e["played"])
		elif g == "rally":
			it["played"] = 1.0 if bool(rally.get("driven", false)) else 0.0
		var place := [str(e["pl"]), str(e["en"])]
		it["sub"] = far if far[1] != "" else words("v_on_request")
		if n > 0:
			var done := fmt("v_times", [n])
			it["sub"] = [("%s · %s" % [it["sub"][0], done[0]]), ("%s · %s" % [it["sub"][1], done[1]])]
		it["facts"] = []
		if far[1] != "":
			it["facts"].append([words("f_nearest"), [("%s · %s" % [place[0], far[0]]), ("%s · %s" % [place[1], far[1]])]])
		if n >= 0:
			it["facts"].append([words("f_done"), fmt("v_times", [n]) if n > 0 else words("v_not_yet")])
		var start_words: Array = words("b_" + g) if str(e.get("action", "")) != "" else []
		it["buttons"] = _place_buttons(e, tracked, start_words)
		if g == "chairs":
			_chairs(it, chairs)
		elif g == "rally":
			_rally(it, rally.get("records", []))
		out.append(it)
	return out


## Best times and medal gaps from the rally owner, one fact per recorded view.
static func _rally(it: Dictionary, records: Array) -> void:
	for r: Dictionary in records:
		var value := fmt("v_rally_best", [r["time"]])
		var next: Array = r["next"]
		for i in next.size():
			value[i] = "%s · %s" % [value[i], next[i]]
		it["facts"].append([r["view"], value])
		if r == records[0]:
			it["sub"] = value


## PR 3b: the chair race's row's progress (chair_race.gd `facts_of`): the league open, races and wins, the
## records under the tune's rev, the after-hours medals by league, the chairs open; NEW after the invite.
static func _chairs(it: Dictionary, c: Dictionary) -> void:
	if c.is_empty():
		return
	it["new"] = bool(c.get("new", false))
	it["facts"].append([words("f_league"), c.get("league_w", ["", ""])])
	it["facts"].append([words("f_races"), fmt("v_races", [int(c.get("races", 0)), int(c.get("wins", 0))])])
	var lap := float(c.get("lap", -1.0))
	var race := float(c.get("race", -1.0))
	if lap > 0.0 or race > 0.0:
		var a := ["%.2f" % lap if lap > 0.0 else "-", "%.2f" % race if race > 0.0 else "-"]
		it["facts"].append([words("f_records"), fmt("v_records", [[a[0].replace(".", ","), a[0]], [a[1].replace(".", ","), a[1]]])])
	var mw: Array = c.get("medals_w", [])
	if mw.size() == 2:
		it["facts"].append([words("f_medals"), mw])
	var sk: Array = c.get("skins", [1, 1])
	it["facts"].append([words("f_skins"), fmt("v_found", [int(sk[0]), int(sk[1])])])


## The friends' races (RACE_LINES) as RACES rows: the questline's own row (ids "race_<id>", so
## `find` still lands on the friend's row), or a locked row saying how it opens.
static func _race_lines(stories: Array, car: Vector2, tracked: String, jobs: Dictionary) -> Array:
	var open: Array = []
	var locked: Array = []
	for s: Dictionary in stories:
		var id := str(s["id"])
		if not id in RACE_LINES:
			continue
		if bool(s.get("locked", false)):
			var it := _item("race_" + id, "rivals", [str(s["pl"]), str(s["en"])], s.get("colour", Lines.STORY_COLOUR), id)
			var key := "unlock_" + id
			_lock(it, fmt(key, [StoryArc.number("meet" if id == "bokiem" else id)]))
			locked.append(it)
			continue
		for it: Dictionary in _stories([s], car, tracked, jobs):
			it["id"] = "race_" + id
			it["tab"] = "rivals"
			it["new"] = false  # NEW is counted once: `_new_to_twins` brings it here from the friend's row
			open.append(it)
	return open + locked


static func _lock(item: Dictionary, unlock: Array) -> void:
	item["sub"] = words("v_rival_locked")
	item["future"] = true
	item["about"] = unlock
	item["facts"] = [[words("f_unlock"), unlock]]


## The helicopter missions (HELI_LINES order) as HELIKOPTER rows: the questline's own row (ids "heli_<id>").
static func _heli_lines(stories: Array, car: Vector2, tracked: String, jobs: Dictionary) -> Array:
	var out: Array = []
	for id: String in HELI_LINES:
		for s: Dictionary in stories:
			if str(s["id"]) != id:
				continue
			if bool(s.get("locked", false)):
				var unlock: Array = s.get("unlock", [])
				if not unlock.is_empty():
					var it := _item("heli_" + id, "heli", [str(s["pl"]), str(s["en"])], s["colour"], id)
					_lock(it, unlock)
					out.append(it)
				continue
			for it: Dictionary in _stories([s], car, tracked, jobs):
				it["id"] = "heli_" + id
				it["tab"] = "heli"
				it["new"] = false  # `_new_to_twins` brings it here from the friend's row
				out.append(it)
	return out


## ŁUBER's driver account on the rides row (plan row 7: no tab of its own); its own row when the
## jobs list has no rides row now.
static func _taxi_into(items: Array, a: Dictionary) -> void:
	if a.is_empty():
		return
	var acc: Dictionary = _taxi(a)[0]
	for it: Dictionary in items:
		if str(it["id"]) == "job_ride":
			it["facts"].append_array(acc["facts"])
			it["about"] = [("%s\n\n%s" % [it["about"][0], acc["about"][0]]).strip_edges(),
					("%s\n\n%s" % [it["about"][1], acc["about"][1]]).strip_edges()]
			return
	acc["tab"] = "jobs"
	items.append(acc)


## The taxi app's driver account: one entry, the numbers of ride_rules.gd `account` (also what a later
## online leaderboard reads).
static func _taxi(a: Dictionary) -> Array:
	var it := _item("taxi_account", "jobs", words("taxi_title"), Color("#4fd8c4"), "ride")
	it["about"] = words("taxi_about")
	var stars := Rules.stars_text(float(a["rating"])).split(" ")[0] + " " + Rules.num(float(a["rating"]), 2)
	var stars_en := Rules.stars_text(float(a["rating"])).split(" ")[0] + " " + Rules.num(float(a["rating"]), 2, false)
	var earned := fmt("v_zl", [int(a["earned"])])
	it["sub"] = ["%s · %s" % [earned[0], stars], "%s · %s" % [earned[1], stars_en]]
	it["facts"] = [[words("f_earned"), earned],
			[words("f_avg_fare"), fmt("v_zl", [int(a["average"])])],
			[words("f_rating"), [stars, stars_en]],
			[words("f_rides"), fmt("v_times", [int(a["rides"])])],
			[words("f_best_ride"), fmt("v_zl", [int(a["best"])])],
			[words("f_streak"), fmt("v_times", [int(a["streak"])])],
			[words("f_best_streak"), fmt("v_times", [int(a["best_streak"])])]]
	return [it]


## The Six as ladder.gd's chips say (won, open, locked) and the final's line.
static func _rivals(chips: Array, final: Array, night: bool, entries: Array, car: Vector2) -> Array:
	var out: Array = []
	for c: Dictionary in chips:
		var i := int(c["rung"])
		if i < 0 or i >= Ladder.RUNGS.size():
			continue
		var r: Dictionary = Ladder.RUNGS[i]
		var who := str(r["rival"])
		var state := str(c.get("state", "locked"))
		var it := _item("rival_%d" % i, "rivals", [who, who], RIVAL_COLOUR, "rivals")
		it["who"] = who
		var den := Ladder.den(i)
		it["about"] = fmt("rival_about", [who, [str(den[1]), str(den[2])]])
		var st: Array = words("v_rival_" + state)
		it["done"] = state == "won"
		it["future"] = state == "locked"
		var zl := fmt("v_zl", [int(r["stake"])])
		it["sub"] = ["%s · %s · %s" % [st[0], Ladder.pip_text(i), zl[0]], "%s · %s · %s" % [st[1], Ladder.pip_text(i), zl[1]]]
		it["facts"] = [[words("f_stake"), zl], [words("f_skill"), [Ladder.pip_text(i), Ladder.pip_text(i)]],
				[words("f_turf"), [str(den[1]), str(den[2])]], [words("f_done"), st]]
		if state != "locked":
			var e := Lines.entry("rival_%d" % i, "rival", Lines.Line.CAR, who, who, Vector2.INF, RIVAL_COLOUR, Lines.RIVAL_CALL)
			e["rung"] = i
			it["ask_words"] = words("play_do_janusz") if i == 0 else fmt("play_do_rival", [str(r["short"])])
			it["buttons"] = [{"key": "race", "words": fmt("b_race", [[str(r["short"]), str(r["short"])]]), "entry": e, "gold": state != "won"}]
		out.append(it)
	if final.size() == 2:
		var it := _item("final", "rivals", words("final"), Color("#8fa8ff"), "final")
		it["who"] = "Seba"
		it["about"] = words("final_about")
		it["sub"] = [str(final[0]), str(final[0])]
		it["done"] = str(final[1]) == "won"
		it["future"] = str(final[1]) == "locked"
		it["facts"] = [[words("f_stake"), fmt("v_zl", [Ladder.FINAL_ZL])]]
		for e: Dictionary in entries:
			if str(e["group"]) == "final" and e.get("at", Vector2.INF) != Vector2.INF:
				it["at"] = e["at"]
				it["facts"].append([words("f_where"), _far(car, e["at"])])
				it["buttons"].append({"key": "map", "words": words("b_map"), "entry": e, "gold": true})
		if night:
			var n := Lines.entry("night", "night", Lines.Line.CAR, "", "", Vector2.INF, Color("#8fa8ff"), Lines.NIGHT)
			it["buttons"].append({"key": "start", "words": words("b_night"), "entry": n, "gold": it["buttons"].is_empty()})
		out.append(it)
	return out


## Districts, Syrenki, tapes and places found: one entry each (the districts' one lists them all).
static func _collection(f: Dictionary) -> Array:
	var out: Array = []
	var road: Dictionary = f.get("street_records", {})
	if not road.is_empty():
		var it := _item("col_street_records", "collection", road.title, COLLECTION_COLOUR, "collection")
		it["facts"] = road.rows
		it["fact_rows"] = true
		out.append(it)
	var ds: Array = f.get("districts", [])
	if not ds.is_empty():
		var it := _item("col_districts", "collection", words("col_districts"), COLLECTION_COLOUR, "districts")
		it["about"] = words("col_districts_about")
		it["sub"] = ["%d%%" % int(f.get("total", 0)), "%d%%" % int(f.get("total", 0))]
		it["progress"] = float(f.get("total", 0)) / 100.0  # the hub's KOLEKCJA tile bar
		it["fact_rows"] = true
		for d: Dictionary in ds:
			var v := ["%d%%" % int(d["pct"]), "%d%%" % int(d["pct"])] if bool(d["found"]) else ["?", "?"]
			it["facts"].append([[str(d["name_pl"]), str(d["name_en"])], v])
		out.append(it)
	for key: String in ["syrenki", "tapes", "places"]:
		var n: Array = f.get(key, [])
		if n.size() != 2 or int(n[1]) <= 0:
			continue
		var it := _item("col_" + key, "collection", words("col_" + key), COLLECTION_COLOUR, key)
		it["about"] = words("col_%s_about" % key)
		var v := fmt("v_found", [int(n[0]), int(n[1])])
		it["sub"] = v
		it["done"] = int(n[0]) >= int(n[1])
		it["progress"] = float(n[0]) / float(n[1])
		it["marks"] = f.get(key + "_marks", [])  # one a thing to find: -1 not yet, else its chapter (collection_page.gd)
		it["facts"] = [[words("f_found"), v]]
		# Astra bug hunt 2026-12-07 A18: the notebook's Tape chapter covers Warsaw history.
		if key == "places":
			it["buttons"].append({"key": "notebook", "words": words("b_notebook"), "gold": true,
					"entry": {"id": "col_places", "target": ""}})
		out.append(it)
	return out
