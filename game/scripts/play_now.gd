extends RefCounted
## PLAY NOW · ZAGRAJ TERAZ (F's pick 2026-12-25, idea 1 of the similar-games research): the full map
## offers up to three missions worth playing: the story's next chapter, then the ones where the most
## happens (quest_appeal.gd; F 2026-12-25: "offer the fuller and more interesting ones more"). Each says who gives it, how it is played, how long it takes and how far it is.
##
## Pure: `offers` picks them from the rows QUESTS already has (quest_book.gd `tabs`), so an activity
## with a QUESTS row joins by itself; its length goes into MINUTES. play_now_panel.gd draws them,
## full_map.gd holds the panel, play_start.gd takes the choice. Check: check_quest_book.gd.
##
## An offer: {"id" (its QUESTS row), "slot" (SLOTS: why it was picked), "title": [pl, en], "who": [pl, en], "face" (its portrait's file, "" none), "icon" (a key
## of quest_book.gd ICONS), "scene" (PLACES),
## "kind" (KINDS), "min" (0: not known), "at" (map point or INF), "colour", "place": the entry START
## takes ({}: nowhere to drive), "ask": the entry START hands on when there is no
## place, "key": that button's key (full_map.gd `_on_acted`), "next": the
## story's next chapter, "stars": how much happens in it (quest_appeal.gd), "stage": how far a job left in the middle got (0: not begun), so START says CONTINUE}.

const QuestBook := preload("res://scripts/quest_book.gd")
const Lines := preload("res://scripts/quest_lines.gd")
const Portraits := preload("res://scripts/portraits.gd")
const Appeal := preload("res://scripts/quest_appeal.gd")

const MOST := 3
const SLOTS := ["story", "best", "untried", "again"]
## The return visits that have a specific piece of progress to discover.
const RETURN_PICKS := ["heli_speakers", "job_rally", "race_bokiem"]
## How it is played, the word the card shows (dialogue.json "quest_book", play_<kind>).
const KINDS := ["car", "job", "race", "heli", "boat", "game"]
## About how many minutes one takes, by questline id or job kind: the median time players took from its
## start to its end (PostHog `activity_end`, 30 days to 2026-12-25), rounded up; the ones few have
## finished (cow, wedding, lezak, sloik, peacock, palety, the pub's beer pong under crawl) from their own length. A row without a
## number here shows no minutes, and check_quest_book.gd asks for one for every kind the game has.
const MINUTES := {
	"kebab": 1, "call": 2, "peacock": 2, "sloik": 2, "lezak": 3, "trend": 3, "mlask": 3, "drop": 3, "crawl": 3,
	"chairs": 1, "closed_race": 2, "rally": 2, "rival": 1, "final": 3,
	"tajny": 5, "tesla": 3, "padel": 3, "smola": 3, "rave": 4, "meet": 6, "boat": 3,
	"bus_tour": 6, "boar_rush": 2, "dekalog": 7, "kino": 4, "kawa": 3, "bokiem": 2, "palety": 3, "cow": 4, "speakers": 4, "striker": 4, "wedding": 8,
	"vipkac_shop": 3, "vipkac_drop": 3,
}
## Rows that are no mission to start from here: a shop, a tape to find, and the Łuber ride (its START
## opens the phone's app, and the fares find the player by themselves).
const SKIP := ["job_garage", "job_cassette", "job_ride", "taxi_account"]
const SKIP_TABS := ["steps", "collection"]
## What a card's picture shows behind the face (game/art/mission_cards/place_<name>.png, a real place;
## tools/mission_art.py), by questline id or job kind; PLACE_ANY for one not named.
const PLACES := {
	"tajny": "palm", "kebab": "palm", "padel": "stadium", "palety": "stadium", "striker": "stadium", "tesla": "centralna", "chairs": "centralna",
	"sloik": "centralna", "bokiem": "centralna", "meet": "square", "closed_race": "square", "rally": "powisle", "rival": "square", "wedding": "square", "drop": "square",
	"cow": "river", "speakers": "river_night", "call": "river", "peacock": "river", "boat": "river_day", "rave": "river_night", "smola": "river_night", "lezak": "river",
	"kawa": "powisle", "mlask": "powisle", "crawl": "powisle", "vipkac_drop": "square", "vipkac_shop": "square",
}
const PLACE_ANY := "palace"
## A job has no giver of its own: the portrait its card shows (none: its icon, large).
const JOB_FACES := {"kebab": "michal", "call": "kamil", "sloik": "ola", "trend": "nikola", "mlask": "pan_hubert", "drop": "fabian",
	"peacock": "pani_krysia", "crawl": "barman_kuba", "closed_race": "tadek", "rally": "tadek", "bus_tour": "pani_lucyna"}
## What a finished mission loses of its stars (`worth`).
const PLAYED_STARS := 1.5
## A star, and a kind not shown yet, in metres: more than the city is wide, so the way only decides among equals.
const KIND_M := 1e5
const STAR_M := 1e6
## A request has no place: it counts as this far (m) beside the ones that have.
const ASK_M := 1200.0


## The three for the rows `tabs` (quest_book.gd) with the car at `car`: [] while something runs (`busy`).
## The story's next chapter is always one of them and the big poster (the panel covers the map's NEXT button). The
## finished story makes room for the return picks first. The rest go by `worth`, preferring another kind and then
## the nearest among missions of the same worth.
static func offers(tabs: Array, car: Vector2, busy := false) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if busy:
		return out
	var pool := _pool(tabs, car)
	for i in pool.size():
		if bool(pool[i]["next"]):
			out.append(pool.pop_at(i))
			out[0]["slot"] = "story"
			break
	var story := tabs.filter(func(t: Dictionary) -> bool: return str(t["key"]) == "story")
	if not story.is_empty() and (story[0]["items"] as Array).all(func(it: Dictionary) -> bool: return not bool(it["next"])):
		for id: String in RETURN_PICKS:
			var i := pool.find_custom(func(o: Dictionary) -> bool: return o["id"] == id and bool(o["return_pick"]))
			if i >= 0 and out.size() < MOST:
				var o: Dictionary = pool.pop_at(i)
				o["slot"] = "untried" if float(o["played"]) == 0.0 else "again"
				out.append(o)
	while out.size() < MOST and not pool.is_empty():
		var seen := out.map(func(o: Dictionary) -> String: return str(o["kind"]))
		var best := 0
		var best_c := INF
		for i in pool.size():
			var c := float(pool[i]["d"]) + (KIND_M if str(pool[i]["kind"]) in seen else 0.0) - STAR_M * worth(pool[i])
			if c < best_c:
				best = i
				best_c = c
		var o: Dictionary = pool.pop_at(best)
		if out.any(func(x: Dictionary) -> bool: return _line(str(x["id"])) == _line(str(o["id"]))):
			continue  # one mission, two rows: the chair race's chapter and its row under RACES
		o["slot"] = "again" if float(o["played"]) == 1.0 else ("best" if int(o["stars"]) == 3 else "untried")
		out.append(o)
	return out


## What offer `o` is worth now: its stars, less once it was finished, so a new one with a twist (2) goes before a
## great one played (1.5), and that one still before a plain drive (1).
static func worth(o: Dictionary) -> float:
	return float(o["stars"]) - PLAYED_STARS * float(o["played"])


## Everything that can start now, one offer a mission.
static func _pool(tabs: Array, car: Vector2) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for t: Dictionary in tabs:
		if str(t["key"]) in SKIP_TABS:
			continue
		var rival := false
		for i in QuestBook.shown(tabs, t):
			var it: Dictionary = t["items"][i]
			var id := str(it["id"])
			if id in SKIP or bool(it.get("future", false)) or bool(it.get("locked", false)):
				continue
			if id.begins_with("rival_"):
				if rival or bool(it["done"]):
					continue  # the next one of the Six only
				rival = true
			var o := _offer(it, car)
			if not o.is_empty():
				out.append(o)
	return out


## The offer of QUESTS row `it` ({}: nothing in it starts now).
static func _offer(it: Dictionary, car: Vector2) -> Dictionary:
	var id := str(it["id"])
	var place := {}
	var ask := {}
	var key := ""
	for b: Dictionary in it["buttons"]:
		var e: Dictionary = b["entry"]
		if str(b["key"]) in ["map", "untrack"] and e.get("at", Vector2.INF) != Vector2.INF:
			place = e
		elif str(b["key"]) in ["start", "race"] and ask.is_empty() and str(e.get("action", "")) != Lines.NIGHT:
			ask = e
			key = str(b["key"])
	if place.is_empty() and ask.is_empty():
		return {}
	var at: Vector2 = place.get("at", Vector2.INF)
	var title: Array = it["title"]
	if id.begins_with("arc_"):  # "3. Padel": the number is the STORY tab's
		title = [str(title[0]).get_slice(". ", 1), str(title[1]).get_slice(". ", 1)] if ". " in str(title[0]) else title
	var played := float(it.get("played", 1.0 if bool(it["done"]) else 0.0))
	if id == "job_crawl":  # the pub: its beer pong is there at any hour, the crawl itself only rings at night
		title = QuestBook.words("play_pub")
	var who := _who(it)
	var opening: Dictionary = it.get("opening", {})
	var practice: Dictionary = it.get("practice", {})
	var return_pick := (id in ["heli_speakers", "job_rally"] and played == 0.0) or bool(practice.get("missing", false))
	return {"id": id, "slot": "", "title": title, "who": ["", ""] if who == title else who, "face": _face(it), "icon": str(it["icon"]),
			"scene": str(PLACES.get(_line(id), PLACE_ANY)), "kind": kind(it), "min": minutes(id), "at": at,
			"colour": it["colour"], "place": place, "ask": ask, "key": key, "played": played, "stars": Appeal.stars(_line(id)),
			"next": bool(it.get("next", false)),
			"stage": int(opening.get("stage", 0)), "return_pick": return_pick, "practice": practice,
			"ask_words": it.get("ask_words", []),
			"d": car.distance_to(at) if at != Vector2.INF else ASK_M}


## The one who gives it, as QUESTS names them ("with"); a job's stand by its own name; ["", ""] nobody.
static func _who(it: Dictionary) -> Array:
	var with: Array = QuestBook.words("f_with")
	for f: Array in it["facts"]:
		if f[0] == with:
			return f[1]
	return ["", ""]


## How row `it` is played (KINDS): its mode, else a race, a job or a friend's drive.
static func kind(it: Dictionary) -> String:
	if str(it["id"]) == "job_crawl":
		return "game"
	var m := str(it.get("mode", ""))
	if m != "":
		return m
	if str(it["tab"]) == "rivals":
		return "race"
	return "job" if str(it["tab"]) == "jobs" else "car"


## The portrait on row `it`'s card.
static func _face(it: Dictionary) -> String:
	var who := Portraits.file_key(str(it["who"]))
	return who if who != "" else str(JOB_FACES.get(_line(str(it["id"])), ""))


## The questline id or job kind of row `id`, as MINUTES and PLACES name it.
static func _line(id: String) -> String:
	return "rival" if id.begins_with("rival_") else QuestBook.line_id(id).trim_prefix("job_")


## The minutes of row `id` (0: not known).
static func minutes(id: String) -> int:
	return int(MINUTES.get(_line(id), 0))


## The card's tag: the story's next chapter, else why it was picked.
static func tag(o: Dictionary) -> Array:
	return QuestBook.words("play_" + str(o["slot"]))


## The poster's START names the next action, including an offer before the mission itself.
static func start_word(o: Dictionary) -> Array:
	if int(o.get("stage", 0)) > 0:
		return QuestBook.words("play_continue")
	var line := _line(str(o["id"]))
	var words := QuestBook.words("play_do_" + line)
	if words[0] != "play_do_" + line:
		return words
	if not (o["place"] as Dictionary).is_empty():
		if str(o["place"]["group"]) == "story":
			return QuestBook.words("play_do_meet")
		return QuestBook.words("play_do_offer" if has_drive(o) else "play_drive")
	var ask: Array = o.get("ask_words", [])
	return ask if not ask.is_empty() else QuestBook.words("play_do_offer")


static func has_drive(o: Dictionary) -> bool:
	return str(o["place"].get("ring_offer", "")) != ""


## The big card's small line, "who · how · 3 min · 580 m", in parts ([pl, en] each, the empty ones left out).
## It promises what START gives (Astra, 2026-12-26): on a
## job left in the middle who waits, for the minutes are the whole job's.
static func parts(o: Dictionary, car: Vector2) -> Array:
	var out: Array = []
	if int(o["stage"]) > 0:
		return [QuestBook.words("play_waits_%d" % mini(int(o["stage"]), 2))]
	var practice: Dictionary = o.get("practice", {})
	if not practice.is_empty():
		return [practice["tally"]]
	if str(o["who"][1]) != "":
		out.append(o["who"])
	out.append(QuestBook.words("play_" + str(o["kind"])))
	if int(o["min"]) > 0:
		out.append(_min_words(o))
	var far := QuestBook.far(o, car)
	if str(far[1]) != "":
		out.append(far)
	return out


## A small card's line, "Race · 1 min": how it is played, in the short word that leaves the minutes their room. The
## metres stay on the big one, and the face on the map shows the place.
static func brief(o: Dictionary) -> Array:
	if int(o["stage"]) > 0:
		return [QuestBook.words("play_short_continue")]
	var practice: Dictionary = o.get("practice", {})
	if not practice.is_empty():
		return [practice["compact"]]
	var out: Array = [QuestBook.words("play_short_" + str(o["kind"]))]
	if int(o["min"]) > 0:
		out.append(_min_words(o))
	return out


static func _min_words(o: Dictionary) -> Array:
	return ["%d min" % int(o["min"]), "%d min" % int(o["min"])]
