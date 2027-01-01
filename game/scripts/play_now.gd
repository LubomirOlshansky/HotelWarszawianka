extends RefCounted
## PLAY NOW · ZAGRAJ TERAZ (F's pick 2026-12-25, idea 1 of the similar-games research): the full map
## offers the next chapter and a changing pair of nearby missions where something
## happens (quest_appeal.gd; F 2026-12-25: "offer the fuller and more interesting ones more"). Each says who gives it, how it is played, how long it takes and how far it is.
##
## `offers` picks them from the rows QUESTS already has (quest_book.gd `tabs`), so an activity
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
## The public races keep one small card until their first finish.
const FIRST_RACES := ["job_closed_race", "job_rally"]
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
	"bus_tour": 6, "boar_rush": 2, "snow_clear": 3, "dekalog": 7, "kino": 4, "kawa": 3, "bokiem": 2, "palety": 3, "cow": 4, "speakers": 4, "striker": 4, "wedding": 8,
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
## Calls have no drive to measure. Keep them in the company of a mid-distance start.
const ASK_M := 1200.0
const QUICK_MS := 6000


## One map's session. Only a drawn, expanded panel counts. Keep the choice through refreshes and
## quick reopens, but always use current entries (a route or a chapter may have changed).
class Rotation:
	var turn := 0
	var last: Dictionary[String, int] = {}
	var can_ask: Callable
	var _rival_turn := -1
	var held: Array[String] = []
	var _closed := -QUICK_MS
	var _visible := false

	func open(now: int) -> void:
		if now - _closed >= QUICK_MS:
			held.clear()
		_visible = false

	func shown(list: Array[Dictionary]) -> void:
		if _visible or list.is_empty():
			return
		_visible = true
		var ids := list.map(func(o: Dictionary) -> String: return o["id"])
		if held == ids:
			return
		held.assign(ids)
		turn += 1
		for o in list:
			if not o["next"]:
				last[mission(o["id"])] = turn
				if str(o["id"]).begins_with("rival_"):
					_rival_turn = turn

	func close(now: int) -> void:
		if _visible:
			_closed = now

	## A start counts as a turn too. Forgotten, it would outrank everything shown since and come back first.
	func started(id: String) -> void:
		last[mission(id)] = turn
		if id.begins_with("rival_"):
			_rival_turn = turn
		held.clear()

	## Waiting another opening is worth three quarters of a star. Give the last two
	## showings extra rest. A different rival is still a street challenge.
	func penalty(id: String) -> float:
		var previous := int(last.get(mission(id), 0))
		var recent := maxi(previous, _rival_turn) if id.begins_with("rival_") else previous
		return 0.75 * previous + (1.5 * maxi(0, 2 - (turn - recent)) if recent > 0 else 0.0)

	## The player can also start in the street or on the phone. Activities with several
	## jobs share a tag but know which invitation or order is running.
	func running(a: Node) -> void:
		var id: String = a.invitation_id()
		if id == "":
			id = a.tag
			match id:
				"jobs": id = a.attempt_name()
				"trend job": id = str(a.order.get("kind", "trend"))
				"roundup": id = "lezak"
				"tapczan": id = "crawl"
				"rescue": id = "peacock" if a._mission.get("peacock", false) else "call"
				"rival race":
					id = "final" if a.final_on else "rival_%d" % QuestBook.Ladder.rung_of(a.RIVALS[a.rival]["name"])
		started(id)

	## Twins share the same history. Each of the Six has a different call.
	static func mission(id: String) -> String:
		return QuestBook.line_id(id).trim_prefix("job_")


## Keep the next chapter big. After the story, unfinished return goals get a head start in
## the same rotation. On ties the first QUESTS row wins.
static func offers(tabs: Array, car: Vector2, busy := false, rotation: Rotation = null, flying := false) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if busy:
		return out
	var pool := _pool(tabs, car, flying, rotation.can_ask if rotation != null else Callable())
	var story := tabs.filter(func(t: Dictionary) -> bool: return t["key"] == "story")
	var returning := not story.is_empty() and (story[0]["items"] as Array).all(func(it: Dictionary) -> bool: return not it["next"])
	for i in pool.size():
		if pool[i]["next"]:
			out.append(pool.pop_at(i))
			out[0]["slot"] = "story"
			break
	# Give every unplayed good mission a turn before using the last space for filler.
	var fresh := pool.any(func(o: Dictionary) -> bool:
		return o["stars"] >= 2 and o["played"] < 1.0 and (rotation == null or not rotation.last.has(Rotation.mission(o["id"]))))
	var race_index := _first_race(pool, rotation)
	var race: Dictionary = pool.pop_at(race_index) if race_index >= 0 else {}
	while out.size() < MOST and (not pool.is_empty() or not race.is_empty()):
		var o: Dictionary
		if not race.is_empty() and (not out.is_empty() or pool.is_empty()):
			o = race
			race = {}
		else:
			o = pool.pop_at(_pick(pool, out, returning, rotation, fresh))
		o["slot"] = "again" if o["played"] == 1.0 else ("best" if o["stars"] == 3 else "untried")
		out.append(o)
		if str(o["id"]).begins_with("rival_"):
			pool = pool.filter(func(x: Dictionary) -> bool: return not str(x["id"]).begins_with("rival_"))
	return out


## Hold the reserved card through a refresh or quick reopen. On a new visit, prefer the
## race that missed the last showing, then the nearer one if both have the same history.
static func _first_race(pool: Array[Dictionary], rotation: Rotation) -> int:
	var best := -1
	var best_shown_last := true
	for i in pool.size():
		var o := pool[i]
		var id := str(o["id"])
		if id not in FIRST_RACES or float(o["played"]) != 0.0:
			continue
		if rotation != null and rotation.held.size() > 1 and rotation.held[1] == id:
			return i
		var shown_last := rotation != null and int(rotation.last.get(Rotation.mission(id), -1)) == rotation.turn
		if best < 0 or (best_shown_last and not shown_last) or (best_shown_last == shown_last and float(o["d"]) < float(pool[best]["d"])):
			best = i
			best_shown_last = shown_last
	return best


## The little posters must differ where possible. A plain job can fill a gap only after
## the unplayed two- and three-star alternatives have had their turn.
static func _pick(pool: Array[Dictionary], out: Array[Dictionary], returning: bool, rotation: Rotation, fresh: bool) -> int:
	var seen := out.map(func(o: Dictionary) -> String: return o["kind"])
	var different := out.size() == 2 and pool.any(func(o: Dictionary) -> bool: return o["kind"] != seen[1])
	var good := (out.size() < 2 or fresh) and pool.any(func(o: Dictionary) -> bool:
		return o["stars"] >= 2 and o["played"] < 1.0 and (not different or o["kind"] != seen[1]))
	var best := -1
	var high := -INF
	for i in pool.size():
		var o := pool[i]
		if different and o["kind"] == seen[1]:
			continue
		if rotation != null and out.size() < rotation.held.size() and rotation.held[out.size()] == o["id"]:
			return i
		if good and o["stars"] == 1:
			continue
		var score := worth(o)
		if o["kind"] in seen:
			score -= 0.7
		if returning and o["return_pick"]:
			score += 3.0
		if rotation != null:
			score -= rotation.penalty(o["id"])
		if score > high:
			best = i
			high = score
	return best


## A kilometre halves the proximity bonus. A good start beside the car can beat a great
## one across town. Unknown counts retain half the usual completion discount.
static func worth(o: Dictionary) -> float:
	return float(o["stars"]) - PLAYED_STARS * float(o["played"]) + 2.0 / (1.0 + float(o["d"]) / 1000.0)


## Take the first actionable row per mission. The chapter owns a second chair or race row,
## but an invited chair race can be open independently. Each unlocked rival has a distinct call.
static func _pool(tabs: Array, car: Vector2, flying := false, can_ask := Callable()) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var listed := {}
	for t: Dictionary in tabs:
		if str(t["key"]) in SKIP_TABS:
			continue
		for i in QuestBook.shown(tabs, t):
			var it: Dictionary = t["items"][i]
			var id := str(it["id"])
			var line := Rotation.mission(id)
			if listed.has(line) or id in SKIP or bool(it.get("future", false)) or bool(it.get("locked", false)):
				continue
			var o := _offer(it, car)
			if o.is_empty():
				continue
			if (o["place"] as Dictionary).is_empty():
				if (flying and o["kind"] != "heli") or (can_ask.is_valid() and not can_ask.call(o["ask"])):
					continue
			listed[line] = true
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
	var return_pick := id in RETURN_PICKS and (bool(practice.get("missing", false)) if id == "race_bokiem" else played == 0.0)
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
	if str(it["tab"]) == "rivals" or _line(str(it["id"])) in QuestBook.RACE_LINES:
		return "race"
	return "job" if str(it["tab"]) == "jobs" else "car"


## The portrait on row `it`'s card.
static func _face(it: Dictionary) -> String:
	var who := Portraits.file_key(str(it["who"]))
	return who if who != "" else str(JOB_FACES.get(_line(str(it["id"])), ""))


## The questline id or job kind of row `id`, as MINUTES and PLACES name it.
static func _line(id: String) -> String:
	return "rival" if id.begins_with("rival_") else Rotation.mission(id)


## The minutes of row `id` (0: not known).
static func minutes(id: String) -> int:
	return int(MINUTES.get(_line(id), 0))


## The card's tag: the story's next chapter, else why it was picked.
static func tag(o: Dictionary) -> Array:
	return QuestBook.words("play_" + str(o["slot"]))


## START names the route for a fixed place, or the action for a request here.
static func start_word(o: Dictionary) -> Array:
	var route := not (o["place"] as Dictionary).is_empty()
	if not route and int(o.get("stage", 0)) > 0:
		return QuestBook.words("play_continue")
	var ask: Array = o.get("ask_words", [])
	if not route and not ask.is_empty():
		return ask
	var key := ("play_do_route_" if route else "play_do_") + _line(str(o["id"]))
	var words := QuestBook.words(key)
	return words if words[0] != key else QuestBook.words("play_do_route" if route else "play_do_offer")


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
