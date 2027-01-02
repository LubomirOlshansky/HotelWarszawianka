extends SceneTree
## The QUESTS screen's contents (quest_book.gd, F's ask 2026-11-17), made-up facts in, tabs out,
## plus the game's ride entry while the map is open. Checks that:
## - every word key the builder and the screen use is in dialogue.json's "quest_book" group in both
##   languages (a missing one would show its key), and every "%" line takes its arguments;
## - the tabs come in TABS' order (plan row 7, 2026-12-10: story, friends, jobs, races, collection,
##   First steps last; tests look tabs up by key); First steps only while some are left (with n/7);
##   questlines, side jobs and races always (an empty one says why); the collection only after a find;
##   ŁUBER's account sits on the side jobs' rides row, no tab of its own;
## - First steps: the ones left first, the nearest place first, done ones ticked at the bottom;
##   a step with a place offers SHOW ON MAP, which turns to STOP TRACKING when it is the pin;
## - questlines: a NEW one first, open ones by distance, one with no start only CALL; the NEW count
##   and the badge (`new_count`); the runs counted where the wallet counts them;
## - side jobs: one item per kind on offer (the nearest place), the count of jobs done, a request's
##   own START words; nothing but NOW while a quest runs;
## - races: the friends' race questlines first (a gated one, the drift, locked with how to open it),
##   the chair race, the six with their state, RACE only for one not locked, the final last;
## - a turned-down invite (`mark_invite`) marks only a questline of the list NEW, with the toast's
##   words naming it; an unknown id marks nothing and says nothing; `story_facts` opens each
##   questline by its hours and marks the NEW one;
## - the people (characters.json, `_people`): who each one is, their own face, the cast of every chapter;
## - `find` and `first_tab`; every item has an icon key in ICONS, and every icon's file loads;
## - the chair race's row (PR 3b, under RACES since plan row 7): only once its entry is offered (the invite), with its icon, NEW until
##   looked at (the QUESTS count), the league, races and wins, the records, the after-hours medals and the
##   chairs open from chair_race.gd's facts, SHOW ON MAP to the staff door.
## - the marks for how much happens in a mission (quest_appeal.gd, F 2026-12-25): a line for every mission, and
##   ZNAJOMI and ZLECENIA with the fuller ones first;
## - PLAY NOW (play_now.gd, F 2026-12-25): three different missions (the story's next chapter, then the ones where
##   more happens, a played one later), each with somewhere to start; none that is locked or no mission, none while something runs; every
##   kind the game has knows its minutes. Distance, variety and the lifetime of a showing.
##   godot --headless --path game --script res://tools/check_quest_book.gd

const QuestBook := preload("res://scripts/quest_book.gd")
const Rides := preload("res://scripts/rides.gd")
const Hud := preload("res://scripts/hud.gd")
const MapIcons := preload("res://scripts/map_icons.gd")
const StoryQuests := preload("res://scripts/story_quests.gd")
const Trend := preload("res://scripts/trend_job.gd")
const Rules := preload("res://scripts/ride_rules.gd")
const Lines := preload("res://scripts/quest_lines.gd")
const FirstSteps := preload("res://scripts/first_steps.gd")
const Ladder := preload("res://scripts/ladder.gd")
const ClosedRace := preload("res://scripts/closed_race.gd")
const Rally := preload("res://scripts/rally.gd")
const PlayNow := preload("res://scripts/play_now.gd")
const Appeal := preload("res://scripts/quest_appeal.gd")
const BoarRush := preload("res://scripts/boar_rush.gd")
const CowLift := preload("res://scripts/cow_lift.gd")
const StrikerLift := preload("res://scripts/striker_lift.gd")
const SpeakerLift := preload("res://scripts/speaker_lift.gd")
const First10 := preload("res://scripts/first10.gd")
const Wallet := preload("res://scripts/wallet.gd")
const Fakes := preload("res://tools/fakes.gd")
const Characters := preload("res://scripts/characters.gd")
const Portraits := preload("res://scripts/portraits.gd")
const Main := preload("res://scripts/main.gd")
const Rivals := preload("res://scripts/rivals.gd")

## The keys the code asks for besides the ones built from ids (tab_*, job_*, step_*_about ...).
const KEYS := ["quests", "new", "next", "tracked", "invite", "invite_later", "quit", "quit_sure", "quit_blocked", "empty", "busy",
		"b_map", "b_notebook", "b_untrack", "b_phone", "b_start", "b_race", "b_race_any", "b_night", "b_back", "b_route",
		"b_details", "pad_map", "v_zl",
		"steps_head", "stories_head", "friends_wait", "rivals_head", "final", "final_about", "rival_about",
		"r_step", "r_step3", "r_step7", "v_step_done", "v_any", "v_hours", "v_closed", "hello_later", "call_night", "v_open", "v_times",
		"v_not_yet", "v_no_start", "v_on_request", "v_found", "f_done", "f_reward", "f_where", "f_call_pickup", "f_with", "tajny_about",
		"f_when", "f_nearest", "f_stake", "f_skill", "f_turf", "f_found", "v_rival_won", "v_rival_open",
		"v_rival_locked", "col_districts", "col_districts_about", "col_syrenki", "col_syrenki_about",
		"col_tapes", "col_tapes_about", "col_places", "col_places_about",
		"story_head", "story_head_done", "rail_of", "v_arc_next", "v_arc_later", "v_arc_gold", "v_arc_silver", "f_arc_hour",
		"f_arc_result", "arc_again", "arc_prerequisite", "napkin_added", "arc_napkin", "f_league", "f_races", "f_records", "f_medals", "f_skins",
		"play_story", "play_pub", "play_best", "play_again", "play_untried", "play_pad", "play_land", "v_races", "v_records", "f_unlock", "unlock_bokiem", "unlock_meet", "unlock_boat"]

var _problems := 0


## The tab with key `key` from a tabs list ({} when it is not shown).
static func _tab(tabs: Array, key: String) -> Dictionary:
	for t: Dictionary in tabs:
		if str(t["key"]) == key:
			return t
	return {"key": "", "items": [], "head": ["", ""], "badge": "", "new": 0}


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_problems += 1
		print("  WRONG: %s" % what)


## The real map is already up when main collects the entries. A card behind it still blocks a ride.
func _ride_entry() -> void:
	var game := preload("res://scripts/main.gd").new()
	var hud := Hud.new()
	root.add_child(hud)
	game.hud = hud
	game.rides = Rides.new()
	game.car = game.Car.new()
	root.add_child(game.car)
	game.wallet = game.Wallet.new()
	game.wallet.persistent = false
	game.rides.car = game.car
	game.rides.hud = hud
	game.activities.add(game.rides, func() -> bool: return true)
	var full := preload("res://scripts/full_map.gd").new()
	hud.add_child(full)
	hud.full_map = full
	full.bounds = Rect2(-1000, -1000, 2000, 2000)
	full.data = {"areas": [], "roads": []}
	full.open(Vector2.ZERO, 0.0)
	game._fill_map_list(game._quest_entries())
	for id: String in ["job_ride", "step_ride"]:
		var row := QuestBook.find(full.tabs, id)
		var buttons: Array = _tab(full.tabs, row[0])["items"][row[1]]["buttons"] if row[1] >= 0 else []
		_expect(hud.full_map_open() and not buttons.is_empty() and buttons[0]["key"] == "start",
				"QUESTS lost the ride request on %s while the full map is open" % id)
	_expect(not game.rides.can_request(), "a request outside the directory must wait for the map to close")
	# Review 15 Dec A21-04: the phone (and so the ride) is locked until the first success; QUESTS offers no row then.
	hud.vehicle_shown = false
	_expect(not game._quest_entries().any(func(e: Dictionary) -> bool: return e.get("action") == "ride"),
			"QUESTS offered a ride while the phone is locked")
	hud.vehicle_shown = true
	hud.show_card("Other", "", PackedStringArray(["OK"]), Color.WHITE)
	_expect(not game._quest_entries().any(func(e: Dictionary) -> bool: return e.get("action") == "ride"),
			"QUESTS offered a ride over a card")
	# A phone shortcut builds the posters but immediately covers them with QUESTS.
	hud.hide_card()
	full.hud = hud
	game._wire_full_map()
	var facts := _facts()
	facts["play_now"] = true
	full.set_book(facts)
	full.open_screen()
	await process_frame
	full._play.fold(true)
	full.close_screen()
	await process_frame
	_expect(full.posters.turn == 0, "PLAY NOW: hidden posters counted")
	full._play.fold(false)
	await process_frame
	var picks := full._play.offers.duplicate()
	full.set_book(facts)
	full._play.fold(true)
	full._play.fold(false)
	await process_frame
	_expect(full.posters.turn == 1 and picks == full._play.offers, "PLAY NOW: one visible visit despite folds and refreshes")
	_expect(picks.all(func(o: Dictionary) -> bool: return o["at"] != Vector2.INF), "PLAY NOW: missing caller or driver")
	game.wallet.free()
	game.rides.free()
	game.car.free()
	hud.free()
	game.free()


## characters.json (F 2026-12-31): every person says who they are in both languages, short enough for a phone's
## detail, with a face that loads and is nobody else's; the name on the screen finds that face (Kasia of the office
## once had the ghost guide's); every chapter lists its friend first, and QUESTS shows the list for the open one only.
func _people() -> void:
	var owner := {}
	var people := Characters.people()
	for id: String in people:
		var p: Dictionary = people[id]
		for key: String in ["name", "role"]:
			var said: Array = p.get(key, [])
			_expect(said.size() == 2 and str(said[0]) != "" and str(said[1]) != "", "people: %s has no %s in both languages" % [id, key])
		for said: String in p.get("role", []):
			_expect(said.length() <= 36, "people: %s's role is over 36 letters: %s" % [id, said])
		var face := str(p.get("face", ""))
		if face == "":
			continue
		_expect(not owner.has(face), "people: %s and %s share the face %s" % [id, owner.get(face, ""), face])
		owner[face] = id
		for who: String in p["name"]:
			_expect(Portraits.file_key(who) == face and Portraits.face(who) != null, "people: '%s' shows %s, not %s" % [who, Portraits.file_key(who), face])
	for id: String in QuestBook.StoryArc.ids():
		var cast := Characters.cast(id)
		var friend: Array = QuestBook.StoryArc.chapter(id)["friend"]
		_expect(not cast.is_empty() and cast[0]["name"] == friend, "people: chapter %s does not start with its friend %s" % [id, friend])
	var g := _facts()
	g["arc"] = QuestBook.StoryArc.rows({}, {})
	var story: Array = _tab(QuestBook.tabs(g), "story")["items"]
	_expect(story[0].get("cast", []) == Characters.cast("tajny"), "people: chapter 1 does not show who is in it")
	_expect((story[1].get("cast", []) as Array).is_empty(), "people: a chapter that is still locked shows its people")


func _initialize() -> void:
	await process_frame
	await _ride_entry()
	_people()
	_words()
	var facts := {"street_records":{"title":["Rekord ulicy", "Street record"],
			"rows":[[["Tamka","Tamka"],["Rekord · 15,0 s","Best · 15.0 s"]]]}}
	var records := QuestBook._collection(facts)
	_expect(records.size() == 1 and records[0].id == "col_street_records" and records[0].facts == facts.street_records.rows
			and not records[0].has("progress"), "road records add Collection detail without a progression denominator")
	var f := _facts()
	_tabs(f)
	_steps(f)
	_stories(f)
	_palety()
	_jobs(f)
	_rivals(f)
	_final_at_dusk()
	_heli(f)
	_appeal(f)
	_play_now(f)
	_icons(f)
	_modes(f)
	_invites()
	_arc(f)
	_chairs(f)
	_menu(f)
	await _detail_scroll()
	if _problems == 0:
		print("check_quest_book: OK (%d tabs, %d words, %d icons named)" % [QuestBook.tabs(f).size(), KEYS.size(), QuestBook.ICONS.size()])
		quit(0)
	else:
		print("check_quest_book: %d problems" % _problems)
		quit(1)


## The mode marks (F 2026-12-23): every mode has a shape, every HELIKOPTER mission is marked as flown,
## and only the missions in MODES carry a mark.
func _modes(f: Dictionary) -> void:
	for mode: String in QuestBook.MODES.values():
		_expect(MapIcons.SHAPES.has("mode_" + mode), "no shape for the mode '%s'" % mode)
	# A STORY chapter row ("arc_") carries its questline's mark.
	for want: Array in [["arc_cow", "heli"], ["arc_striker", "heli"], ["arc_tesla", "heli"], ["arc_boat", "boat"],
			["arc_chairs", "game"], ["arc_padel", "game"], ["arc_palety", "game"], ["arc_tajny", ""]]:
		_expect(QuestBook.mode(want[0]) == want[1], "the row %s is marked '%s', not '%s'" % [want[0], QuestBook.mode(want[0]), want[1]])
	for id: String in QuestBook.HELI_LINES:
		_expect(QuestBook.mode("heli_" + id) == "heli", "the helicopter mission '%s' is not marked 'heli' in MODES" % id)
	for t: Dictionary in QuestBook.tabs(f):
		for it: Dictionary in t["items"]:
			var want := "" if str(t["key"]) in QuestBook.UNMARKED_TABS else QuestBook.mode(str(it["id"]))
			_expect(str(it["mode"]) == want, "row '%s' in %s: mode '%s'" % [it["id"], t["key"], it["mode"]])


## Layout B (F, 22 Dec): QUESTS opens on the game's next step, a row says its distance once, and an activity
## stands once in the menu.
func _menu(f: Dictionary) -> void:
	var g: Dictionary = f.duplicate(true)
	g["arc"] = QuestBook.StoryArc.rows({}, g["jobs"])
	var tabs := QuestBook.tabs(g)
	# The next step's row: the chapter, the job by road, the garage; none when the menu has no such row.
	for want: Array in [[{"kind": "story", "id": "tajny"}, "arc_tajny"], [{"kind": "garage", "id": "garage"}, "job_garage"],
			[{"kind": "trip", "id": "k_near", "entry": {"group": "kebab"}}, "job_kebab"], [{}, ""], [{"kind": "pin", "id": "x"}, ""]]:
		var at := QuestBook.next_row(tabs, want[0])
		var got := ""
		for t: Dictionary in tabs:
			if t["key"] == at[0]:
				got = str(t["items"][at[1]]["id"])
		_expect(got == want[1], "the next step %s is the row %s (got %s)" % [want[0], want[1], got])
	# A row says its distance once, at the right edge.
	var row := {"sub": ["320 m płn.-wsch. · Bartek", "320 m NE · Bartek"], "at": Vector2(1400, 0)}
	_expect(QuestBook.brief(row) == ["Bartek", "Bartek"], "a row's line drops its distance: %s" % [QuestBook.brief(row)])
	_expect(QuestBook.far(row, Vector2.ZERO) == ["1,4 km", "1.4 km"] and QuestBook.far(row, Vector2(1080, 0))[1] == "320 m"
			and QuestBook.far({}, Vector2.ZERO)[1] == "", "a row's distance: %s" % [QuestBook.far(row, Vector2.ZERO)])
	_expect(QuestBook.brief({"sub": ["Bartek · teraz", "Bartek · next"]}, true) == ["Bartek", "Bartek"], "the NEXT row says next once")
	# RACES starts with what can be raced: a locked row never stands above an open one.
	for t: Dictionary in tabs:
		if t["key"] == "rivals":
			var waits: Array = (t["items"] as Array).map(func(it: Dictionary) -> bool: return it["future"])
			_expect(waits.rfind(false) < waits.find(true) or not true in waits, "locked races stand last: %s" % [waits])
	# The list: no group for the collection, First steps first, nothing twice.
	var groups := QuestBook.groups(tabs)
	_expect(groups[0]["key"] == "steps" and groups.all(func(t: Dictionary) -> bool: return t["key"] != "collection"), "First steps lead the list, the collection has its own page")
	var seen := {}
	for t: Dictionary in groups:
		for i: int in QuestBook.shown(tabs, t):
			var id := QuestBook.twin(tabs, str(t["items"][i]["id"]))
			_expect(not seen.has(id), "%s stands in the list twice" % id)
			seen[id] = true
	# B23-Q1: an invite's NEW mark (a chapter's, a race's, any friend's) is counted on one row the menu shows, and
	# that row leads back to its questline, so looking at it can clear the mark.
	var ids: Array = QuestBook.RACE_LINES + (g["arc"] as Array).map(func(r: Dictionary) -> String: return str(r["id"])) + ["friend_x"]
	for id: String in ids:
		if id == QuestBook.StoryArc.TAJNY_KEY:
			continue  # chapter 1 is no questline of story_quests.gd: nothing marks it
		var h := g.duplicate(true)
		h["chairs"] = {}
		h["stories"] = [(f["stories"][0] as Dictionary).duplicate(true)]
		h["stories"][0].merge({"id": id, "new": true}, true)
		var marked := QuestBook.tabs(h)
		var rows: Array = []
		for t: Dictionary in QuestBook.groups(marked):
			for i: int in QuestBook.shown(marked, t):
				var it: Dictionary = t["items"][i]
				if bool(it["new"]) and int(t["new"]) == 1 and QuestBook.line_id(str(it["id"])) == id:
					rows.append(it["id"])
		var dots := 0
		for t: Dictionary in marked:
			dots += int(t["new"])
		_expect(rows.size() == 1 and dots == 1 and QuestBook.new_count(h) == 1, "the NEW mark of %s stands on one shown row (rows %s, groups' dots %d)" % [id, rows, dots])
	# A group whose every row stands in another one is not offered empty.
	var twins := g.duplicate(true)
	twins["stories"] = (f["stories"] as Array).filter(func(s: Dictionary) -> bool: return str(s["id"]) in QuestBook.RACE_LINES).duplicate(true)
	_expect(QuestBook.groups(QuestBook.tabs(twins)).all(func(t: Dictionary) -> bool: return str(t["key"]) != "stories"), "ZNAJOMI is offered with no row in it")


func _words() -> void:
	var keys: Array = KEYS.duplicate()
	for t: String in QuestBook.TABS:
		keys.append("tab_" + t)
	for g: String in QuestBook.JOB_KINDS:
		keys.append_array(["job_" + g, "job_%s_about" % g])
	for id: String in FirstSteps.IDS:
		keys.append("step_%s_about" % id)
	for k: String in keys:
		var w := QuestBook.words(k)
		_expect(str(w[0]) != k and str(w[1]) != k and str(w[0]) != "" and str(w[1]) != "", "words for %s in both languages: %s" % [k, w])
	# Lines with arguments take them (both languages the same count).
	for k: String in ["invite", "invite_later", "v_zl", "v_times", "b_phone", "b_race"]:
		var w := QuestBook.words(k)
		_expect(str(w[0]).count("%") == str(w[1]).count("%") and str(w[0]).count("%") >= 1, "%s takes its argument in both languages: %s" % [k, w])
	var inv := QuestBook.fmt("invite", [["Sekretny rave", "Secret rave"]])
	_expect(str(inv[1]).contains("Secret rave") and str(inv[0]).contains("Sekretny rave"), "the call card's invite line: %s" % [inv])


## Build the real map's race facts while the lamps are on and the race still needs night.
func _final_at_dusk() -> void:
	var game := Main.new()
	game.hud = Hud.new()
	game.car = Main.Car.new()
	game.tod = Main.TimeOfDay.new()
	game.rivals = Rivals.new()
	game.wallet = Wallet.new()
	game.wallet.persistent = false
	for n: Node in [game.hud, game.car]:
		root.add_child(n)
	var full := preload("res://scripts/full_map.gd").new()
	game.hud.add_child(full)
	game.hud.full_map = full
	game.rivals.wallet = game.wallet
	game.rivals.ladder = Ladder.new()
	game.rivals.ladder.wallet = game.wallet
	game.rivals.ladder.preset(6)
	game.rivals.night_now = func() -> void: pass
	game.rivals.tod = game.tod
	game.tod.mode = Main.TimeOfDay.LIVE
	game.tod.lights_on = 0.15
	game._fill_map_list([])
	var items: Array = _tab(game.hud.full_map.tabs, "rivals").get("items", [])
	var final: Dictionary = items.back() if not items.is_empty() else {}
	_expect(final.get("id") == "final" and game.tod.lit() and not game.rivals.night() and (final.get("buttons", []) as Array).any(
			func(b: Dictionary) -> bool: return b["entry"]["action"] == Lines.NIGHT),
			"LS04 the final's Night action is available at golden hour")
	for n: Node in [game.hud, game.car, game.tod, game.rivals, game.wallet, game]:
		n.free()


func _facts() -> Dictionary:
	var L := Lines
	var e: Array = [
		L.entry("ride", "ride", L.Line.CAR, "Łuber", "Ride", Vector2.INF, Color.CYAN, "ride"),
		L.entry("garage", "garage", L.Line.CAR, "Warsztat u Mirka", "Mirek's garage", Vector2(400, 0), Color.BLUE),
		L.entry("k_far", "kebab", L.Line.CAR, "Kebab daleko", "Kebab far", Vector2(3000, 0), Color.ORANGE),
		L.entry("k_near", "kebab", L.Line.CAR, "Kebab blisko", "Kebab near", Vector2(100, 0), Color.ORANGE),
		L.entry("c1", "cassette", L.Line.HELI, "Kaseta", "Cassette", Vector2(900, 0), Color.PINK),
	]
	var steps: Array = []
	for id: String in FirstSteps.IDS:
		var nm: Array = FirstSteps.name_of(id)
		var en: Dictionary = {"kebab": e[3], "ride": e[0], "garage": e[1]}.get(id, {})
		steps.append({"id": id, "pl": nm[0], "en": nm[1], "done": id == "heli", "entry": en})
	var chips: Array = []
	for i in Ladder.RUNGS.size():
		chips.append({"rung": i, "state": "won" if i == 0 else ("locked" if i == Ladder.RUNGS.size() - 1 else "open")})
	var story := func(id: String, at: Vector2, is_new: bool) -> Dictionary:
		return {"id": id, "pl": id.to_upper(), "en": id.capitalize(), "who": ["Mati", "Mati"], "blurb": ["b", "b"],
				"hello": ["h", "h"], "colour": Color.PURPLE, "at": at, "can_call": true, "open": true, "when": ["", ""], "new": is_new}
	return {"car": Vector2.ZERO, "entries": e, "jobs": {"kebab": 3, "boat_race": 2}, "now": {}, "friends": true,
			"steps": steps, "stories": [story.call("boat", Vector2(800, 0), false), story.call("rave", Vector2(2000, 0), true),
			story.call("tesla", Vector2.INF, false), story.call("kino", Vector2(300, 0), false)],
			"rivals": chips, "final": ["po sześciu", "locked"], "night": false, "districts": [], "total": 0}


## The STORY tab (story PR 4): only with the `arc` fact, first, before the friends (plan row 7); its
## rows in chapter order with their count, gold and silver, the next one marked, the questline's buttons.
func _arc(f: Dictionary) -> void:
	var intro := {"tajny": 3, "qdone_tesla": 1, "qgold_tesla": 1, "qdone_boat": 1}
	var g := f.duplicate(true)
	var defs: Array = []
	for id: String in ["tesla", "padel", "meet", "boat"]:
		var chapter := QuestBook.StoryArc.chapter(id)
		defs.append({"id": id, "pl": chapter.title[0], "en": chapter.title[1], "who": chapter.friend,
				"at": Vector2(100, 0), "call": func() -> bool: return true})
	g["stories"] = QuestBook.story_facts(defs, [12.0, 3], intro)
	g["arc"] = QuestBook.StoryArc.rows(intro, {})
	var tabs := QuestBook.tabs(g)
	var keys := tabs.map(func(t: Dictionary) -> String: return str(t["key"]))
	_expect(keys.slice(0, 2) == ["story", "stories"] and keys.back() == "steps", "STORY first, then the friends, First steps last: %s" % [keys])
	_expect(QuestBook.first_tab(tabs) == "story", "QUESTS opens on the story when it is on")
	var t: Dictionary = _tab(tabs, "story")
	var items: Array = t["items"]
	_expect(t["badge"] == "3/7" and items.size() == 7, "STORY: 3/7 and seven chapters (%s, %d)" % [t["badge"], items.size()])
	var total := str(QuestBook.StoryArc.ids().size())
	_expect(str(t["head"][0]).contains(total) and str(t["head"][1]).contains(total),
			"STORY's introduction names the chapter count in both languages: %s" % [t["head"]])
	if items.size() == 7:
		_expect(str(items[0]["id"]) == "arc_tajny" and str(items[0]["title"][0]).begins_with("1. "), "chapter 1 first, numbered: %s" % [items[0]["title"]])
		_expect(str(items[1]["sub"][1]).ends_with("✓ gold") and str(items[6]["sub"][1]).ends_with("✓ silver"), "gold and silver: %s / %s" % [items[1]["sub"], items[6]["sub"]])
		_expect(bool(items[2]["new"]) and str(items[2]["sub"][1]).ends_with("next") and not bool(items[3]["new"]), "the first not done is next: %s" % [items[2]["sub"]])
		_expect(not (items[6]["buttons"] as Array).is_empty(), "a chapter with a questline keeps its buttons")
		_expect(str(items[6]["about"][1]).contains("gold"), "silver asks for gold once more: %s" % [items[6]["about"]])
		var replay: Array = items[0]["buttons"]
		_expect(replay.size() == 1 and replay[0].entry.story == "tajny", "the completed opening has a replay action")
		_expect(str(items[0]["about"][1]).contains(str(QuestBook.words("arc_again")[1])), "the replay action explains how to try again for gold")
		var nap: Array = QuestBook.StoryArc.napkin("tesla")
		_expect(str(items[1]["about"][1]).begins_with("On the napkin: 2. " + str(nap[1])), "a done chapter shows its friend's napkin line: %s" % [items[1]["about"]])
		_expect(not str(items[2]["about"][0]).contains("Na serwetce"), "a chapter not done shows no napkin line: %s" % [items[2]["about"]])
	_check_chapter_buttons(tabs, "padel", true)
	_check_chapter_buttons(tabs, "meet", false)
	_check_chapter_buttons(tabs, "boat", true)
	intro["qskip_padel"] = 1
	g["arc"] = QuestBook.StoryArc.rows(intro, {})
	g["stories"] = QuestBook.story_facts(defs, [12.0, 3], intro)
	_check_chapter_buttons(QuestBook.tabs(g), "padel", true)
	# Astra critique #2/#12: chapter 1 not done (a save that missed Kebabulo's call): its row rings him.
	var open_intro := {"tajny_owed": 1, "tajny_no": 2}
	g["arc"] = QuestBook.StoryArc.rows(open_intro, {"syrenki": 1})
	var first: Dictionary = (_tab(QuestBook.tabs(g), "story")["items"] as Array)[0]
	_expect(first.id == "arc_tajny" and first.new, "refusals leave chapter one selectable")
	var b: Array = first["buttons"]
	_expect(b.size() == 1 and str(b[0]["key"]) == "start" and str(b[0]["entry"].get("story", "")) == "tajny"
			and str(b[0]["entry"].get("action", "")) == "story", "chapter 1 open: one phone button that rings Kebabulo (%s)" % [b])
	g["opening"] = {"available": false}
	var locked: Dictionary = _tab(QuestBook.tabs(g), "story").items[0]
	_expect(locked.future and locked.buttons.is_empty() and locked.about == QuestBook.words("unlock_tajny"),
			"chapter 1 explains the first delivery while its CALL is locked")
	g["arc"] = []
	_expect(not QuestBook.tabs(g).any(func(x: Dictionary) -> bool: return x["key"] == "story"), "no arc fact: no STORY tab")


func _check_chapter_buttons(tabs: Array, id: String, available: bool) -> void:
	for prefix: String in ["arc_", "story_"]:
		var found := QuestBook.find(tabs, prefix + id)
		if str(found[0]).is_empty():
			_expect(false, "missing " + prefix + id)
			continue
		var item: Dictionary = _tab(tabs, found[0]).items[int(found[1])]
		var keys: Array = item.buttons.map(func(button: Dictionary) -> String: return button.key)
		if available:
			_expect(keys == ["map", "start"], "%s%s offers a route and a call" % [prefix, id])
		else:
			_expect(keys.is_empty() and item.sub == QuestBook.words("arc_prerequisite"),
					"%s%s explains the prerequisite in place of route or call buttons" % [prefix, id])


func _tabs(f: Dictionary) -> void:
	var keys := QuestBook.tabs(f).map(func(t: Dictionary) -> String: return str(t["key"]))
	_expect(keys == ["stories", "jobs", "rivals", "steps"], "the tabs in order, First steps last, no collection before a find: %s" % [keys])
	_expect(QuestBook.first_tab(QuestBook.tabs(f)) == "stories", "QUESTS opens on the friends, not on First steps")
	var g := f.duplicate(true)
	for s: Dictionary in g["steps"]:
		s["done"] = true
	g["syrenki"] = [1, 10]
	g["tapes"] = [1, 2]
	var tapes: Array = QuestBook._collection(g).filter(func(it: Dictionary) -> bool: return it["id"] == "col_tapes")
	_expect(tapes.size() == 1 and not (tapes[0]["buttons"] as Array).any(
			func(b: Dictionary) -> bool: return b["entry"].get("target", "") == "tape"),
			"the rooftop mixtape count never links to the historical Tape notebook")
	keys = QuestBook.tabs(g).map(func(t: Dictionary) -> String: return str(t["key"]))
	_expect(keys == ["stories", "jobs", "rivals", "collection"], "all seven done: no First steps; a find: the collection: %s" % [keys])
	_expect(QuestBook.first_tab(QuestBook.tabs(g)) == "stories", "then QUESTS opens on the questlines")
	var empty := QuestBook.tabs({})
	keys = empty.map(func(t: Dictionary) -> String: return str(t["key"]))
	_expect(keys == QuestBook.ALWAYS, "with nothing known the three that always show: %s" % [keys])
	_expect(str(_tab(empty, "jobs")["head"][1]) != "", "an empty side jobs tab says why")
	# F 2026-11-20: the taxi app's account; plan row 7: on the side jobs' rides row, no tab of its own.
	var h := f.duplicate(true)
	var keep := {}
	Rules.record(keep, 80, 2)
	Rules.record(keep, 40, 0)
	h["taxi"] = Rules.account(keep, 2)
	var with_taxi := QuestBook.tabs(h)
	keys = with_taxi.map(func(t: Dictionary) -> String: return str(t["key"]))
	_expect(keys == ["stories", "jobs", "rivals", "steps"], "no taxi tab of its own: %s" % [keys])
	var at := QuestBook.find(with_taxi, "job_ride")
	_expect(str(at[0]) == "jobs" and QuestBook.find(with_taxi, "taxi_account")[0] == "", "the account rides on the side jobs' rides row: %s" % [at])
	if str(at[0]) == "jobs":
		var acc: Array = (_tab(with_taxi, "jobs")["items"][int(at[1])]["facts"] as Array).slice(-7)
		_expect(str(acc[0][1][0]) == "120 zł" and str(acc[1][1][0]) == "60 zł" and str(acc[2][1][1]).contains("4.87"),
				"the account: earned 120 zł, average 60 zł, the new driver's 4.87: %s" % [acc])
	# No rides row on offer (a quest running, the app closed): the account is a row of its own under side jobs.
	h["entries"] = (h["entries"] as Array).filter(func(e: Dictionary) -> bool: return str(e["group"]) != "ride")
	var alone := QuestBook.find(QuestBook.tabs(h), "taxi_account")
	_expect(str(alone[0]) == "jobs", "without a rides row the account is its own side jobs row: %s" % [alone])


func _steps(f: Dictionary) -> void:
	var t: Dictionary = _tab(QuestBook.tabs(f), "steps")
	var items: Array = t["items"]
	_expect(str(t["badge"]) == "1/7", "First steps n/7: %s" % t["badge"])
	_expect(items.size() == 7 and str(items[0]["id"]) == "step_kebab" and str(items[1]["id"]) == "step_garage",
			"the nearest place first: %s" % [items.map(func(x: Dictionary) -> String: return str(x["id"]))])
	_expect(str(items[6]["id"]) == "step_heli" and bool(items[6]["done"]) and (items[6]["buttons"] as Array).is_empty(), "the done step ticked at the bottom")
	_expect(str(items[0]["buttons"][0]["key"]) == "map", "a step with a place: SHOW ON MAP")
	var g := f.duplicate(true)
	for step: Dictionary in g.steps:
		step["locked"] = step.id == "garage"
	var locked: Dictionary = _tab(QuestBook.tabs(g), "steps").items[5]
	_expect(locked.id == "step_garage" and locked.at == Vector2.INF and locked.buttons.is_empty()
			and not locked.done and "300" in locked.title[1], "locked workshop still counts, no route")
	g["tracked"] = "k_near"
	var tracked: Array = _tab(QuestBook.tabs(g), "steps")["items"]
	_expect(str(tracked[0]["buttons"][0]["key"]) == "untrack", "the pin's step: STOP TRACKING")
	var ride := -1
	for i in items.size():
		if str(items[i]["id"]) == "step_ride":
			ride = i
	_expect(ride >= 0 and str(items[ride]["buttons"][0]["key"]) == "start", "a request's step: its own START")


func _stories(f: Dictionary) -> void:
	var t: Dictionary = _tab(QuestBook.tabs(f), "stories")
	var ids: Array = (t["items"] as Array).map(func(x: Dictionary) -> String: return str(x["id"]))
	_expect(ids == ["story_rave", "story_boat", "story_kino", "story_tesla"], "NEW first, then the fuller (quest_appeal.gd), then the nearest, no start last among equals: %s" % [ids])
	_expect(int(t["new"]) == 1 and QuestBook.new_count(f) == 1, "one NEW questline (tab %d, button %d)" % [int(t["new"]), QuestBook.new_count(f)])
	var tesla: Dictionary = t["items"][3]
	_expect((tesla["buttons"] as Array).size() == 1 and str(tesla["buttons"][0]["key"]) == "start", "no start spot: only CALL")
	var boat: Dictionary = t["items"][1]
	var counted := false
	for fact: Array in boat["facts"]:
		counted = counted or str(fact[1][1]).contains("2")
	_expect(counted, "the boat race's runs counted (wallet boat_race 2): %s" % [boat["facts"]])
	_expect(QuestBook.find(QuestBook.tabs(f), "story_boat") == ["stories", 1], "find: %s" % [QuestBook.find(QuestBook.tabs(f), "story_boat")])
	_expect(QuestBook.find(QuestBook.tabs(f), "nope") == ["", -1], "find: none")
	var g := f.duplicate(true)
	g["friends"] = false
	_expect(_tab(QuestBook.tabs(g), "stories")["head"] == QuestBook.words("friends_wait"), "before the friends open the questlines say the friends call later")


## The covered court is walk-in only. Its entrance still works as a quest pin.
func _palety() -> void:
	var trend := Trend.new()
	var stories := StoryQuests.new()
	stories.add(trend.palety_story())
	_expect(not stories.playable("palety"), "PALETY has no phone call")
	var facts := QuestBook.story_facts(stories.defs, [12.0, 3], {})
	var items: Array = _tab(QuestBook.tabs({"stories": facts}), "stories")["items"]
	_expect(items.size() == 1 and items[0]["id"] == "story_palety", "PALETY appears in Friends")
	if not items.is_empty():
		var buttons: Array = items[0]["buttons"]
		_expect(buttons.size() == 1 and buttons[0]["key"] == "map" and buttons[0]["entry"]["at"] == Trend.PALETY_GATE,
				"PALETY offers the route to its gate without CALL MAGDA")
	stories.free()
	trend.free()


func _jobs(f: Dictionary) -> void:
	var t: Dictionary = _tab(QuestBook.tabs(f), "jobs")
	var ids: Array = (t["items"] as Array).map(func(x: Dictionary) -> String: return str(x["id"]))
	_expect(ids == ["job_kebab", "job_ride", "job_cassette", "job_garage"], "one per kind, equals in JOB_KINDS' order: %s" % [ids])
	var kebab: Dictionary = t["items"][0]
	_expect(kebab["at"] == Vector2(100, 0), "the nearest kebab stand: %s" % kebab["at"])
	_expect(str(kebab["sub"][1]).contains("3"), "kebabs done: 3 (%s)" % [kebab["sub"]])
	# A legacy "trend" payout could be padel, so it cannot label another job as done.
	var trend_entries := [Lines.entry("drop", "drop", Lines.Line.CAR, "Drop", "Drop", Vector2.ZERO, Color.RED)]
	var drop: Dictionary = QuestBook._jobs(trend_entries, Vector2.ZERO, "", {"trend": 1})[0]
	_expect(not (drop["facts"] as Array).any(func(row: Array) -> bool: return row[0] == QuestBook.words("f_done"))
			and not str(drop["sub"][1]).contains("1×"), "A19 a shared padel payout appears as a completed drop")
	var ride: Dictionary = t["items"][1]
	_expect(str(ride["buttons"][0]["key"]) == "start" and ride["buttons"][0]["words"] == QuestBook.words("b_ride"), "a request: its own START words")
	var now := Lines.entry("now", "now", Lines.Line.CAR, "Teraz", "Now", Vector2(5, 5), Color.RED, Lines.NOW)
	var g := f.duplicate(true)
	g["entries"] = [now]
	g["now"] = now
	var busy: Dictionary = _tab(QuestBook.tabs(g), "jobs")
	_expect((busy["items"] as Array).is_empty() and busy["head"] == QuestBook.words("busy"), "while a quest runs: no jobs, it says why")


func _detail_scroll() -> void:
	var book := preload("res://scripts/quests_screen.gd").new()
	book.safe = Rect2(0, 0, 956, 419)
	root.add_child(book)
	var first := QuestBook._item("first", "jobs", ["Pierwsze", "First"], Color.ORANGE, "kebab")
	var second := QuestBook._item("second", "jobs", ["Drugie", "Second"], Color.ORANGE, "kebab")
	for it in [first, second]:
		it["about"] = ["Długa opowieść.\n".repeat(80), "A long story.\n".repeat(80)]
	var tabs := [{"key": "jobs", "title": ["Praca", "Jobs"], "badge": "", "new": 0, "items": [first, second]}]
	book.open(tabs, "jobs", "first")
	await process_frame
	await process_frame
	book._detail_scroll.scroll_vertical = 100
	book.show_book(tabs)
	_expect(book._detail_scroll.scroll_vertical > 0, "refreshing one quest keeps its detail scrolled")
	book.show_book(tabs, "jobs", "second")
	_expect(book._detail_scroll.scroll_vertical == 0, "a different quest starts at the top of its detail")
	book.free()


func _rivals(f: Dictionary) -> void:
	var t: Dictionary = _tab(QuestBook.tabs(f), "rivals")
	var all: Array = t["items"]
	_expect(all.size() == Ladder.RUNGS.size() + 2 and str(all[0]["id"]) == "race_boat" and str(all.back()["id"]) == "final",
			"the boat race first, the six, the final last: %s" % [all.map(func(x: Dictionary) -> String: return str(x["id"]))])
	_expect(not bool(all[0]["new"]) and str(all[0]["tab"]) == "rivals" and not (all[0]["buttons"] as Array).is_empty(),
			"the boat race's RACES row: its friend's buttons, NEW counted once on the friend's row")
	var items: Array = all.filter(func(x: Dictionary) -> bool: return str(x["id"]).begins_with("rival_") or str(x["id"]) == "final")
	_expect(str(t["badge"]) == "1/%d" % Ladder.RUNGS.size(), "rivals won: %s" % t["badge"])
	_expect(bool(items[0]["done"]) and str(items[0]["buttons"][0]["key"]) == "race", "a beaten rival can be raced again")
	_expect((items[Ladder.RUNGS.size() - 1]["buttons"] as Array).is_empty(), "a locked rival: no RACE")
	_expect(int(items[1]["buttons"][0]["entry"]["rung"]) == 1 and str(items[1]["buttons"][0]["entry"]["action"]) == Lines.RIVAL_CALL,
			"RACE calls that rung out")
	var finale := f.duplicate(true)
	finale["entries"].append(Lines.entry("final", "final", Lines.Line.CAR, "Finał", "Final", Vector2(100, 100), Color.BLUE))
	for tracked: String in ["", "final"]:
		finale["tracked"] = tracked
		var row: Dictionary = _tab(QuestBook.tabs(finale), "rivals")["items"].back()
		var key := "untrack" if tracked == "final" else "map"
		_expect((row["buttons"] as Array).any(func(b: Dictionary) -> bool: return b["key"] == key),
				"the final quest offers %s for its current tracking state" % key)
	# The drift questline before the first night meet: not under FRIENDS, a locked RACES row that says how it opens.
	var g := f.duplicate(true)
	var defs := [{"id": "bokiem", "pl": "BOKIEM", "en": "Sideways", "who": ["Darek", "Darek"], "shown": func() -> bool: return false}]
	var sf := QuestBook.story_facts(defs, [12.0, 3], {})
	_expect(sf.size() == 1 and bool(sf[0].get("locked", false)), "story_facts keeps a gated questline, marked locked: %s" % [sf])
	g["stories"] = (g["stories"] as Array) + sf
	var tabs := QuestBook.tabs(g)
	_expect(QuestBook.find(tabs, "story_bokiem")[0] == "", "a locked questline has no FRIENDS row")
	var at := QuestBook.find(tabs, "race_bokiem")
	_expect(str(at[0]) == "rivals", "the drift's locked RACES row: %s" % [at])
	if str(at[0]) == "rivals":
		var it: Dictionary = _tab(tabs, "rivals")["items"][int(at[1])]
		_expect((it["buttons"] as Array).is_empty() and it["sub"] == QuestBook.words("v_rival_locked")
				and it["about"] == QuestBook.fmt("unlock_bokiem", [QuestBook.StoryArc.number("meet")])
				and str(it["about"][1]).contains("night meet"),
				"locked: no button, says how it opens: %s" % [it["about"]])
	# Each locked chapter names its own number in the story (the boat said 6 after the chairs made it 7).
	for id: String in ["meet", "boat"]:
		var gated := QuestBook._race_lines([{"id": id, "pl": id, "en": id, "locked": true}], Vector2.ZERO, "", {})
		_expect(str(gated[0]["about"][1]).contains("chapter %d." % QuestBook.StoryArc.number(id)), "locked %s: %s" % [id, gated[0]["about"]])


## The real flight definitions keep their rows before flight and their calls after dark.
func _heli(f: Dictionary) -> void:
	_expect((_tab(QuestBook.tabs(f), "heli")["items"] as Array).is_empty(), "no HELIKOPTER when there are no helicopter missions installed")
	var g := f.duplicate(true)
	var w := Wallet.new()
	var hud := Fakes.Hud.new()
	var cow := CowLift.new()
	var striker := StrikerLift.new()
	var speakers := SpeakerLift.new()
	var defs := []
	w.intro = {QuestBook.StoryArc.OPENING_RULES: 1}
	for act in [cow, striker, speakers]:
		act.wallet = w
		act.hud = hud
		act.hours = act.HOURS
		act.opening_settled = func() -> bool: return QuestBook.StoryArc.is_cleared("tajny", w.intro, w.jobs)
		defs.append(act.story_def())
	for intro: Dictionary in [w.intro, w.intro.merged({First10.FIRST_WIN_KEY: Wallet.FIRST_WIN_PAID}),
			w.intro.merged({First10.FIRST_WIN_KEY: Wallet.FIRST_WIN_PAID, Wallet.LEGACY_FLIGHT: true})]:
		w.intro = intro
		g["stories"] = QuestBook.story_facts(defs, [12.0, 3], w.intro)
		var locked: Array = _tab(QuestBook.tabs(g), "heli").items
		_expect(locked.size() == 3 and locked.all(func(it: Dictionary) -> bool:
			return it.future and it.buttons.is_empty() and it.about == QuestBook.words("unlock_heli_after_opening")),
				"the three airlifts explain the lock in both languages for %s" % [intro])
		_expect(StoryQuests.map_marks(defs).is_empty(), "locked airlifts place no pickup pins")
	w.intro["tajny"] = QuestBook.StoryArc.TAJNY_DONE
	QuestBook.mark_invite(w.intro, defs, "cow")
	g["stories"] = (f["stories"] as Array) + QuestBook.story_facts(defs, [23.0, 3], w.intro)
	var tabs := QuestBook.tabs(g)
	var t := _tab(tabs, "heli")
	_expect(t.items.size() == 3 and int(t["new"]) == 1 and t.items.all(func(it: Dictionary) -> bool:
		return (not it.future and it.buttons.size() == 1 and it.buttons[0].key == "start"
				and it.at == Vector2.INF and it.facts[2][0] == QuestBook.words("f_call_pickup"))),
			"airlifts remain call-only after dark and a declined cow call marks its HELIKOPTER row NEW")
	for it: Dictionary in t.items:
		if it.id != "heli_speakers":
			_expect("clock skips" in it.sub[1], "%s explains the night-time clock jump" % it.id)
	var pickup_marks := StoryQuests.map_marks(defs)
	_expect(pickup_marks.map(func(m: Dictionary) -> Vector2: return m.at) == [CowLift.BEACH, StrikerLift.CLUB, SpeakerLift.HOME]
			and StoryQuests.place_entries(defs).is_empty(), "airlift pickup coordinates are map previews, with no walk-up or saved route entries")
	_expect(QuestBook.twin(tabs, "story_cow") == "heli_cow", "the mission stands under HELIKOPTER, not under ZNAJOMI too")
	_expect(int(_tab(tabs, "stories")["new"]) == int(_tab(QuestBook.tabs(f), "stories")["new"]), "NEW is not counted on ZNAJOMI as well")
	for n: Node in [cow, striker, speakers, hud, w]:
		n.free()


## Every mission of the game has its marks, and the lists put the fuller ones first.
func _appeal(f: Dictionary) -> void:
	var known := QuestBook.JOB_KINDS + QuestBook.RACE_LINES + QuestBook.HELI_LINES + Array(QuestBook.StoryArc.ids()) + QuestBook.STORY_COUNT.keys() + PlayNow.MINUTES.keys()
	for id: String in known:
		_expect("job_" + id in PlayNow.SKIP and id != "ride" or Appeal.missions().has(id), "no line for %s in quest_appeal.json" % id)
	for id: String in Appeal.missions():
		_expect(id in known, "quest_appeal.json names %s, no mission" % id)
		for k: String in Appeal.MARKS:
			_expect(float(Appeal.missions()[id].get(k, -1)) in [0.0, 1.0, 2.0], "quest_appeal.json: %s has no %s from 0 to 2" % [id, k])
	for id: String in QuestBook.StoryArc.ids():
		_expect(Appeal.stars(id) >= 2, "the story's %s is a plain drive by its marks" % id)
	var g := f.duplicate(true)
	g["entries"].append(Lines.entry("pub", "crawl", Lines.Line.CAR, "Pub", "Pub", Vector2(5000, 0), Color.RED))
	_expect(str(_tab(QuestBook.tabs(g), "jobs")["items"][0]["id"]) == "job_crawl", "ZLECENIA: the pub, however far, before a plain delivery")
	g["stories"] = [_line_at(f, "kino", 100.0), _line_at(f, "smola", 4000.0)]
	var rows: Array = (_tab(QuestBook.tabs(g), "stories")["items"] as Array).map(func(x: Dictionary) -> String: return str(x["id"]))
	_expect(rows == ["story_smola", "story_kino"], "ZNAJOMI: the club before the nearer cinema tour: %s" % [rows])


func _line_at(f: Dictionary, id: String, x: float) -> Dictionary:
	return (f["stories"][0] as Dictionary).merged({"id": id, "at": Vector2(x, 0.0), "new": false}, true)


func _play_now(f: Dictionary) -> void:
	var ids := func(list: Array) -> Array: return list.map(func(o: Dictionary) -> String: return str(o["id"]))
	var got := PlayNow.offers(QuestBook.tabs(f), Vector2.ZERO)
	var career := Wallet.new()
	career.intro = {QuestBook.StoryArc.OPENING_RULES: 1, QuestBook.StoryArc.TAJNY_OWED: 1}
	_expect(not BoarRush.public_available(career, true), "an enabled round-up waits for the first receipt")
	career.intro[First10.FIRST_WIN_KEY] = Wallet.FIRST_WIN_PAID
	for picked: String in ["", "boar_rush", "tajny"]:
		if picked == "boar_rush":
			career.jobs["boar_rush"] = 1
		elif picked == "tajny":
			career.intro["tajny"] = QuestBook.StoryArc.TAJNY_DONE
		_expect(BoarRush.public_available(career, true) and not BoarRush.public_available(career, false),
				"the round-up is eligible after the receipt in either order, subject to release")
		var boar := Lines.entry("boar_rush", "boar_rush", Lines.Line.CAR, "Dziki", "Boars", Vector2(10, 10), Color.GOLD)
		var menu := QuestBook.tabs({"arc": QuestBook.StoryArc.rows(career.intro, career.jobs), "entries": [boar], "jobs": career.jobs})
		var choices: Array = ids.call(PlayNow._pool(menu, Vector2.ZERO))
		_expect("arc_tajny" in choices and "job_boar_rush" in choices, "choosing %s must leave both eligible missions in the map pool" % picked)
		_expect(picked != "boar_rush" or QuestBook.StoryArc.next_id(career.intro, career.jobs) == "tajny", "the boar payout cannot clear Kebabulo's chapter")
	career.free()
	# The rave has the most in it though it is the farthest; then the ones with a twist, never the plain delivery at 100 m.
	_expect(got.size() == 3 and ids.call(got)[0] == "story_rave" and not "job_kebab" in ids.call(got), "PLAY NOW: the fullest first: %s" % [ids.call(got)])
	_expect(got[1]["kind"] != got[2]["kind"] and got[1]["kind"] != got[0]["kind"], "PLAY NOW: among equals another kind: %s" % [got.map(func(o: Dictionary) -> String: return o["kind"])])
	for i in range(1, got.size()):
		_expect(PlayNow.worth(got[i]) <= PlayNow.worth(got[i - 1]), "PLAY NOW: %s before a fuller one" % got[i - 1]["id"])
	# The rally keeps no count of jobs, only its best times: never driven it goes before a finished mission.
	var r0 := f.duplicate(true)
	r0["entries"].append((f["entries"][0] as Dictionary).merged({"id": "rally_karowa", "group": "rally"}, true))
	for driven: bool in [false, true]:
		r0["rally"] = {"driven": driven}
		var row: Array = PlayNow._pool(QuestBook.tabs(r0), Vector2.ZERO).filter(func(o: Dictionary) -> bool: return o["id"] == "job_rally")
		_expect(row.size() == 1 and float(row[0]["played"]) == float(driven), "PLAY NOW: a rally %s counts as %s" % ["driven" if driven else "never driven", row])
	# Finished ones step back, and with nothing else on offer the plain jobs still come.
	var h0 := f.duplicate(true)
	h0["jobs"]["rave"] = 1
	_expect(not "story_rave" in ids.call(PlayNow.offers(QuestBook.tabs(h0), Vector2.ZERO)), "PLAY NOW: the finished rave before new missions with a twist")
	h0["stories"] = []
	h0["rivals"] = []
	_expect("job_kebab" in ids.call(PlayNow.offers(QuestBook.tabs(h0), Vector2.ZERO)), "PLAY NOW: nothing at all when only plain jobs are on")
	for o in got:
		_expect(not (o["place"] as Dictionary).is_empty() or not (o["ask"] as Dictionary).is_empty(), "PLAY NOW: %s can't start" % o["id"])
		_expect(got.count(o) == 1 and str(o["title"][0]) != "" and str(o["title"][1]) != "", "PLAY NOW: %s twice or with no title" % o["id"])
		_expect(not str(o["title"][1]).contains("%"), "PLAY NOW: %s' title lost its name: %s" % [o["id"], o["title"]])
	_expect(PlayNow.offers(QuestBook.tabs(f), Vector2.ZERO, true).is_empty(), "PLAY NOW: offers while something runs")
	# Only actionable rows. The Six can be raced in any order, including rematches.
	var all := PlayNow._pool(QuestBook.tabs(f), Vector2.ZERO)
	for id: String in ids.call(all):
		_expect(not id in PlayNow.SKIP and not id.begins_with("step_") and not id.begins_with("col_") and id != "final", "PLAY NOW: %s is no offer" % id)
	for chip: Dictionary in f["rivals"]:
		var id := "rival_%d" % chip["rung"]
		_expect((id in ids.call(all)) == (chip["state"] != "locked"), "PLAY NOW: wrong gate for " + id)
	_expect(ids.call(all).count("race_boat") == 1 and not "story_boat" in ids.call(all), "PLAY NOW: the boat race once: %s" % [ids.call(all)])
	_expect(PlayNow.offers(QuestBook.tabs({}), Vector2.ZERO).is_empty(), "PLAY NOW: an offer out of nothing")
	# The story's next chapter is always one of the three: the panel covers the map's NEXT button.
	for intro: Dictionary in [{}, {QuestBook.StoryArc.TAJNY_KEY: 2, "qdone_tesla": 1}]:
		var h := f.duplicate(true)
		h["arc"] = QuestBook.StoryArc.rows(intro, {})
		var next := (h["arc"] as Array).filter(func(r: Dictionary) -> bool: return bool(r["next"])).map(func(r: Dictionary) -> String: return "arc_" + str(r["id"]))
		var three: Array = ids.call(PlayNow.offers(QuestBook.tabs(h), Vector2.ZERO))
		_expect(next.size() == 1 and next[0] == three[0], "PLAY NOW: the next chapter %s is not the poster of %s" % [next, three])
	# Kebabulo's poster promises what START gives: CONTINUE on a job left half done.
	var said := func(parts: Array) -> String: return " · ".join(parts.map(func(p: Array) -> String: return str(p[1])))
	for c: Array in [[{}, "Kebabulo · car · 5 min", "Car · 5 min", "TAKE THE JOB"],
			[{"stage": 1}, "Kemal's is waiting for your order", "Unfinished", "CONTINUE"],
			[{"stage": 2}, "Kebabulo is waiting for you", "Unfinished", "CONTINUE"]]:
		var h := f.duplicate(true)
		h["arc"] = QuestBook.StoryArc.rows({}, {})
		h["opening"] = c[0]
		var list := PlayNow.offers(QuestBook.tabs(h), Vector2.ZERO)
		var o: Dictionary = list[0]
		var is_said := [said.call(PlayNow.parts(o, Vector2.ZERO)), said.call(PlayNow.brief(o)), PlayNow.start_word(o)[1]]
		_expect(is_said == c.slice(1), "PLAY NOW: Kebabulo's poster with %s says %s" % [c[0], is_said])
		_expect(PlayNow.start_word(list[1])[1] != "CONTINUE", "PLAY NOW: another mission took his words")
	_first_races(f)
	_rotation(f)
	_returning(f)
	# The chair race has two rows, its chapter's and its own under RACES: one card.
	var c := f.duplicate(true)
	c["stories"].append((c["stories"][0] as Dictionary).merged({"id": "chairs", "at": Vector2(500, 0)}, true))
	c["entries"].append(Lines.entry("chairs", "chairs", Lines.Line.CAR, "Krzesła", "Chairs", Vector2(500, 0), Color.RED))
	c["arc"] = QuestBook.StoryArc.rows({QuestBook.StoryArc.TAJNY_KEY: 2, "qdone_tajny": 1, "qdone_tesla": 1, "qdone_padel": 1}, {})
	var lines: Array = PlayNow.offers(QuestBook.tabs(c), Vector2.ZERO).map(func(o: Dictionary) -> String: return PlayNow._line(str(o["id"])))
	_expect(lines.count("chairs") == 1 and lines.size() == 3, "PLAY NOW: the chair race once: %s" % [lines])
	# A place the map tracks is still an offer (its button is STOP TRACKING then).
	var g := f.duplicate(true)
	g["tracked"] = "start_kino"
	_expect("story_kino" in ids.call(PlayNow._pool(QuestBook.tabs(g), Vector2.ZERO)), "PLAY NOW: the tracked place went")
	for id: String in QuestBook.JOB_KINDS + QuestBook.RACE_LINES + QuestBook.HELI_LINES + Array(QuestBook.StoryArc.ids()) + QuestBook.STORY_COUNT.keys():
		_expect("job_" + id in PlayNow.SKIP or PlayNow.minutes(id) > 0, "PLAY NOW: %s has no minutes (play_now.gd MINUTES)" % id)
	# Every card has its picture: the place, and a face or at least an icon.
	for o: Dictionary in all:
		_expect(ResourceLoader.exists("res://art/mission_cards/place_%s.png" % o["scene"]), "PLAY NOW: no picture of %s" % o["scene"])
		_expect(ResourceLoader.exists("res://art/mission_cards/face_%s.png" % o["face"]) or QuestBook.icon(str(o["icon"])) != null, "PLAY NOW: %s has no face and no icon" % o["id"])
	for id: String in PlayNow.PLACES:
		_expect(PlayNow.MINUTES.has(id) and ResourceLoader.exists("res://art/mission_cards/place_%s.png" % PlayNow.PLACES[id]), "PLAY NOW: PLACES names %s wrong" % id)
	for id: String in PlayNow.JOB_FACES:
		_expect(id in QuestBook.JOB_KINDS and ResourceLoader.exists("res://art/mission_cards/face_%s.png" % PlayNow.JOB_FACES[id]), "PLAY NOW: no cut-out for %s" % id)
	for k: String in PlayNow.KINDS:
		for key: String in ["play_" + k, "play_short_" + k]:
			_expect(str(QuestBook.words(key)[0]) != key, "PLAY NOW: no word for %s" % key)


## Only open races without a finish reserve a small card. Check the two sources of played
## state through their quest rows, with stronger missions competing for the space.
func _first_races(f: Dictionary) -> void:
	var facts := f.duplicate(true)
	facts["arc"] = QuestBook.StoryArc.rows({}, {})
	var base: Array = facts["entries"].duplicate()
	var ids := func(picks: Array) -> Array: return picks.map(func(o: Dictionary) -> String: return str(o["id"]))
	var koszyki := ClosedRace.new()
	var wallet := Wallet.new()
	wallet.persistent = false
	koszyki.wallet = wallet
	koszyki.hud = Fakes.Hud.new()
	koszyki.settings = {"race_spots": false}
	koszyki._name_it()
	koszyki._public_spots.append({"id": ClosedRace.KOSZYKI, "name": ["Koszyki", "Koszyki"], "at": Vector2(-2500, 0)})
	var karowa := Lines.entry("rally_spot_karowa", "rally", Lines.Line.CAR, "Karowa", "Karowa", Vector2(4000, 0), Color.GOLD)
	var normal: Array = ids.call(PlayNow.offers(QuestBook.tabs(facts), Vector2.ZERO))
	_expect("job_closed_race" not in normal and "job_rally" not in normal, "PLAY NOW: a race appeared without its open row")
	for entry: Dictionary in [koszyki.quest_entries()[0], karowa]:
		facts["entries"] = base + [entry]
		var picks: Array = ids.call(PlayNow.offers(QuestBook.tabs(facts), Vector2.ZERO))
		_expect(picks.size() == 3 and picks[0] == "arc_tajny" and "job_" + str(entry["group"]) in picks.slice(1),
				"PLAY NOW: a lone undriven %s must get a small card: %s" % [entry["group"], picks])
	facts["entries"] = base + koszyki.quest_entries() + [karowa]
	var tabs := QuestBook.tabs(facts)
	var near_karowa: Array = ids.call(PlayNow.offers(tabs, Vector2(4000, 0)).slice(1))
	_expect("job_rally" in near_karowa and "job_closed_race" not in near_karowa, "PLAY NOW: Karowa gets the small card when it is nearer")
	var rotation := PlayNow.Rotation.new()
	rotation.open(0)
	var first := PlayNow.offers(tabs, Vector2.ZERO, false, rotation)
	var small: Array = ids.call(first.slice(1))
	_expect(first.size() == 3 and first[0]["id"] == "arc_tajny" and "job_closed_race" in small and "job_rally" not in small,
			"PLAY NOW: the nearer Koszyki is small and the next chapter stays big")
	rotation.shown(first)
	rotation.close(0)
	rotation.open(1000)
	_expect(PlayNow.offers(tabs, Vector2.ZERO, false, rotation) == first, "PLAY NOW: the race card moved on quick reopen")
	rotation.shown(first)
	rotation.close(1000)
	rotation.open(10000)
	small = ids.call(PlayNow.offers(tabs, Vector2.ZERO, false, rotation).slice(1))
	_expect("job_rally" in small and "job_closed_race" not in small, "PLAY NOW: give the other undriven race the next visit")
	var after_story := facts.duplicate(true)
	after_story.erase("arc")
	var picks: Array = ids.call(PlayNow.offers(QuestBook.tabs(after_story), Vector2.ZERO))
	_expect(picks.size() == 3 and "job_closed_race" in picks.slice(1), "PLAY NOW: the reserved race stays small without a next chapter")
	koszyki._course_id = ClosedRace.KOSZYKI
	koszyki.session = ClosedRace.Session.new()
	koszyki._over_line()
	facts["entries"] = base + koszyki.quest_entries() + [karowa]
	small = ids.call(PlayNow.offers(QuestBook.tabs(facts), Vector2.ZERO).slice(1))
	_expect("job_rally" in small and "job_closed_race" not in small, "PLAY NOW: Koszyki's finish leaves only Karowa reserved")
	var stage: Dictionary = Rally.RallyStage.stage_table()[0]
	wallet.keep["rally"] = {stage["id"]: {"v": stage["version"], "behind": 70.0}}
	facts["rally"] = QuestBook.rally_facts(wallet)
	picks = ids.call(PlayNow.offers(QuestBook.tabs(facts), Vector2.ZERO))
	_expect(picks == normal, "PLAY NOW: after both finishes, the stronger options get the normal picks: %s" % [picks])
	koszyki.hud.free()
	koszyki.free()
	wallet.free()


## Move the car, then leave it parked through a whole rotation. Mix calls, pins, a locked
## chapter and repeatable jobs. Include gated starts only by supplying their actual kind of row.
func _rotation(f: Dictionary) -> void:
	var pair := {"stories": [_line_at(f, "kino", 10), _line_at(f, "rave", 4000)]}
	var tabs := QuestBook.tabs(pair)
	_expect(PlayNow.offers(tabs, Vector2.ZERO)[0]["id"] == "story_kino", "PLAY NOW: a nearby two loses to a distant three")
	_expect(PlayNow.offers(tabs, Vector2(2005, 0))[0]["id"] == "story_rave", "PLAY NOW: no preference for quality at equal distance")
	pair["stories"][0] = _line_at(f, "wedding", 10)
	tabs = QuestBook.tabs(pair)
	for x: int in [0, 4000]:
		_expect(PlayNow.offers(tabs, Vector2(x, 0))[0]["d"] <= 10.0, "PLAY NOW: farther of two equal missions")
	var far := {"stories": [_line_at(f, "kino", 5000)], "entries": f["entries"]}
	_expect(PlayNow.offers(QuestBook.tabs(far), Vector2.ZERO)[0]["stars"] == 2, "PLAY NOW: nearby filler beat a distant unplayed two")
	var g := f.duplicate(true)
	g["arc"] = QuestBook.StoryArc.rows({}, {})
	g["jobs"] = {}
	g["rally"] = {"driven": true}  # Regular rotation after the first rally finish.
	for id: String in ["rally", "closed_race", "bus_tour", "boar_rush", "crawl", "chairs", "sloik"]:
		g["entries"].append(Lines.entry(id, id, Lines.Line.CAR, id, id, Vector2(20, 0), Color.RED))
	for id: String in QuestBook.HELI_LINES:
		g["stories"].append(_line_at(f, id, 0).merged({"at": Vector2.INF}, true))
	g["stories"].append(_line_at(f, "bokiem", 1500))
	g["stories"].append(_line_at(f, "padel", 50).merged({"future": true}))
	tabs = QuestBook.tabs(g)
	var pool := PlayNow._pool(tabs, Vector2.ZERO)
	var eligible := pool.map(func(o: Dictionary) -> String: return o["id"])
	for entry: Dictionary in g["entries"]:
		var job := "job_" + str(entry["group"])
		_expect(job in PlayNow.SKIP or job in eligible, "PLAY NOW: missing " + job)
	for id: String in QuestBook.HELI_LINES:
		_expect("heli_" + id in eligible, "PLAY NOW: missing flight " + id)
	_expect("race_bokiem" in eligible and not "arc_padel" in eligible and not "arc_tesla" in eligible, "PLAY NOW: drift or chapter gate")
	for o in PlayNow._pool(tabs, Vector2.ZERO, true):
		_expect(o["kind"] == "heli" or o["at"] != Vector2.INF, "PLAY NOW: asks to land before starting %s" % o["id"])
	var rotation := PlayNow.Rotation.new()
	var seen := {}
	var ignored := ""
	var returned := false
	for i in range(2 * pool.size()):
		var now := 10000 * i
		rotation.open(now)
		var picks := PlayNow.offers(tabs, Vector2.ZERO, false, rotation)
		_expect(picks.size() == 3 and picks[0]["id"] == "arc_tajny" and picks[1]["kind"] != picks[2]["kind"], "PLAY NOW: wrong story or duplicate kind on visit %d" % i)
		if i == 0:
			ignored = picks[1]["id"]
			_expect(picks[1]["stars"] >= 2 and picks[2]["stars"] >= 2, "PLAY NOW: first receipt needs two strong choices")
		if i == 1:
			_expect(picks.all(func(o: Dictionary) -> bool: return o["id"] != ignored), "PLAY NOW: ignored poster stayed")
		for o in picks.slice(1):
			_expect(o["slot"] in PlayNow.SLOTS and o["min"] > 0 and o["kind"] in PlayNow.KINDS, "PLAY NOW: invalid poster for %s" % o["id"])
			seen[o["id"]] = true
			returned = returned or (i > 1 and o["id"] == ignored)
		_expect(picks[1]["stars"] > 1, "PLAY NOW: filler above unplayed missions")
		_expect(picks.filter(func(o: Dictionary) -> bool: return str(o["id"]).begins_with("rival_")).size() <= 1, "PLAY NOW: two street challenges")
		if i == 7:
			_expect(seen.size() >= 5, "PLAY NOW: too few alternatives over eight visits")
		rotation.shown(picks)
		rotation.shown(picks)
		_expect(PlayNow.offers(tabs, Vector2.ZERO, false, rotation) == picks, "PLAY NOW: posters moved on refresh")
		rotation.close(now)
		rotation.open(now + 2000)
		_expect(PlayNow.offers(tabs, Vector2.ZERO, false, rotation) == picks, "PLAY NOW: flicker on quick reopen")
		rotation.shown(picks)
		rotation.close(now + 2000)
		_expect(rotation.turn == i + 1, "PLAY NOW: refresh or quick peek counted twice")
	for id: String in eligible:
		_expect(id == "arc_tajny" or seen.has(id), "PLAY NOW: never offered " + id)
	_expect(returned, "PLAY NOW: ignored poster never returned")
	# A mission just started must not be suggested again right after, however long the session.
	rotation.started(ignored)
	rotation.open(1_000_000_000)
	_expect(not ignored in PlayNow.offers(tabs, Vector2.ZERO, false, rotation).map(func(o: Dictionary) -> String: return o["id"]),
			"PLAY NOW: %s comes back right after its START" % ignored)


func _icons(f: Dictionary) -> void:
	var g := f.duplicate(true)
	g["syrenki"] = [1, 10]
	g["districts"] = [{"name_pl": "A", "name_en": "A", "found": true, "pct": 10}]
	for t: Dictionary in QuestBook.tabs(g):
		for it: Dictionary in t["items"]:
			_expect(QuestBook.ICONS.has(str(it["icon"])), "%s has an icon name (%s)" % [it["id"], it["icon"]])
	# Each named icon is a file in game/art/quest_icons (the Codex set, 2026-11-17) that loads.
	for k: String in QuestBook.ICONS:
		var tex := QuestBook.icon(k)
		_expect(tex != null and tex.get_width() >= 128, "the icon %s (%s.png) is missing or smaller than 128 px" % [k, QuestBook.ICONS[k]])


func _invites() -> void:
	var defs := [{"id": "boat", "pl": "Wyścig łodzi", "en": "Boat race"}, {"id": "rave", "pl": "Rave", "en": "Rave"}]
	var intro := {}
	_expect(QuestBook.mark_invite(intro, defs, "ghost").is_empty() and intro.is_empty(),
			"an invite id that is no questline marks nothing NEW and shows no toast")
	_expect(QuestBook.mark_invite(intro, defs, "").is_empty() and intro.is_empty(), "an empty invite id marks nothing")
	var w := QuestBook.mark_invite(intro, defs, "boat")
	_expect(intro.keys() == [QuestBook.NEW_KEY + "boat"], "a turned-down questline is marked NEW, only that one: %s" % [intro])
	_expect(w.size() == 2 and "Wyścig łodzi" in str(w[0]) and "Boat race" in str(w[1]),
			"the toast names the questline in both languages: %s" % [w])
	_expect(not QuestBook.mark_invite(intro, defs, "boat").is_empty() and intro.size() == 1,
			"turning the same questline down again keeps one NEW mark")
	# A questline played to its end (F 2026-11-25): remembered per id, drops its NEW mark, no other id.
	_expect(not QuestBook.is_done(intro, "boat"), "a questline is not done before it is played")
	QuestBook.mark_done(intro, "boat")
	_expect(QuestBook.is_done(intro, "boat") and not QuestBook.is_done(intro, "rave"), "mark_done closes only that questline: %s" % [intro])
	# Done means done: silver writes qdone_ once, gold writes qgold_ once (a replay's win too).
	var r := {"qnew_rave": 1}
	_expect(QuestBook.mark_result(r, "rave", false) and QuestBook.is_done(r, "rave") and not r.has("qnew_rave"), "mark_result silver: done, NEW off: %s" % [r])
	_expect(not QuestBook.mark_result(r, "rave", false), "mark_result silver again writes nothing")
	_expect(QuestBook.mark_result(r, "rave", true) and r.has("qgold_rave") and not QuestBook.mark_result(r, "rave", true), "mark_result gold once: %s" % [r])
	_expect(not intro.has(QuestBook.NEW_KEY + "boat"), "a finished questline is no longer NEW: %s" % [intro])
	var again := QuestBook.mark_invite(intro, defs, "boat")
	_expect(not again.is_empty() and not intro.has(QuestBook.NEW_KEY + "boat"),
			"a declined replay of a finished questline marked it NEW again (Astra #35): %s" % [intro])
	intro.erase(QuestBook.DONE_KEY + "boat")
	intro.erase(QuestBook.NEW_KEY + "boat")
	QuestBook.mark_invite(intro, defs, "boat")
	# The questlines' facts (`story_facts`): open by their hours at the clock, NEW by the mark.
	defs[1]["who"] = "Mati"
	defs[1]["hours"] = Vector2(22.0, 4.0)
	defs[0]["who"] = "Wiesiek"
	defs[0]["call"] = func() -> bool: return true
	intro["qdone_boat"] = 1  # A replayable chapter keeps CALL even on an out-of-order save.
	var sf := QuestBook.story_facts(defs, [12.0, 3], intro)
	_expect(bool(sf[0].get("can_call", false)), "a questline with a phone hook keeps its call action")
	_expect(sf.size() == 2 and bool(sf[0]["new"]) and not bool(sf[1]["new"]) and bool(sf[0]["open"]) and not bool(sf[1]["open"]),
			"story_facts: the boat NEW and open, the rave closed at noon: %s" % [sf])
	_expect(sf.size() == 2 and str(sf[1]["when"][1]) == "22:00-4:00" and sf[0]["at"] == Vector2.INF,
			"story_facts: the rave's hours, no start for a def without one: %s" % [sf])


## PR 3b: the chair race's row, under RACES since plan row 7 (chair_race.gd `quest_entries` and `facts_of`).
func _chairs(f: Dictionary) -> void:
	var g := f.duplicate(true)
	var ids := func(tabs: Array) -> Array:
		return (_tab(tabs, "rivals")["items"] as Array).map(func(x: Dictionary) -> String: return str(x["id"]))
	_expect(not "job_chairs" in ids.call(QuestBook.tabs(g)), "the chair race's row shows before its invite")
	var street := f.duplicate(true)
	street["entries"] = (street["entries"] as Array) + [Lines.entry("race_spot_koszyki_loop", "closed_race", Lines.Line.CAR, "Koszyki", "Koszyki", Vector2(-1000.2, 1246.8), Color.GOLD)]
	var street_at := QuestBook.find(QuestBook.tabs(street), "job_closed_race")
	_expect(str(street_at[0]) == "rivals" and QuestBook.icon("closed_race") != null and QuestBook.words("job_closed_race")[1] != "job_closed_race",
			"the street race's row, its words and icon under RACES: %s" % [street_at])
	var door := Lines.entry("chairs_door", "chairs", Lines.Line.CAR, "Wyścig krzeseł", "Chair race", Vector2(-2712.5, 237.6), Color.GOLD)
	g["entries"] = (g["entries"] as Array) + [door]
	g["chairs"] = {"league": "etat", "league_w": ["ETAT", "FULL-TIME"], "races": 7, "wins": 2, "lap": 20.31, "race": 62.05,
			"medals_w": ["STAŻ 3/3 · ETAT 1/3 · ZARZĄD 0/3 · 20,02 s", "INTERNSHIP 3/3 · FULL-TIME 1/3 · THE BOARD 0/3 · 20.02 s"],
			"skins": [3, 5], "new": true}
	var base := QuestBook.new_count(f)
	var tabs := QuestBook.tabs(g)
	var t: Dictionary = _tab(tabs, "rivals")
	var at := QuestBook.find(tabs, "job_chairs")
	_expect(str(at[0]) == "rivals", "the chair race's row under RACES once invited, not under side jobs: %s" % [at])
	if str(at[0]) != "rivals":
		return
	var it: Dictionary = t["items"][int(at[1])]
	_expect(bool(it["new"]) and int(t["new"]) >= 1 and QuestBook.new_count(g) == base + 1, "the invite's NEW mark: item %s, tab %d, count %d (base %d)" % [it["new"], int(t["new"]), QuestBook.new_count(g), base])
	_expect(QuestBook.icon("chairs") != null, "the chair race's icon (chair.png)")
	var labels: Array = (it["facts"] as Array).map(func(x: Array) -> String: return str(x[0][1]))
	for want: String in ["LEAGUE", "RACES", "RECORDS", "AFTER-HOURS MEDALS", "CHAIRS"]:
		_expect(want in labels, "the chair race's row has %s: %s" % [want, labels])
	var vals := str(it["facts"])
	_expect(vals.contains("FULL-TIME") and vals.contains("7 · won 2") and vals.contains("20.31") and vals.contains("3 of 5"),
			"the chair race's progress: %s" % vals)
	_expect(str(it["buttons"][0]["key"]) == "map" and it["buttons"][0]["entry"]["at"] == door["at"], "SHOW ON MAP to the staff door")
	g["chairs"]["new"] = false
	_expect(QuestBook.new_count(g) == base, "the row looked at: no NEW")


## A completed career has something new to find on the first map, until its records say it was played.
func _returning(f: Dictionary) -> void:
	var facts := f.duplicate(true)
	var intro := {QuestBook.StoryArc.TAJNY_KEY: 2}
	for id: String in QuestBook.StoryArc.ids():
		QuestBook.mark_done(intro, id)
	facts["arc"] = QuestBook.StoryArc.rows(intro, {})
	facts["stories"].append(_line_at(f, "speakers", 0.0).merged({"at": Vector2.INF, "can_call": true}, true))
	var practice := {"tally": ["4 tory · 5/12 gwiazd", "4 tracks · 5/12 stars"], "compact": ["★ 5/12", "★ 5/12"], "missing": true}
	facts["stories"].append(_line_at(f, "bokiem", 5000.0).merged({"played": true, "practice": practice}, true))
	var e := Lines.entry("rally_karowa", "rally", Lines.Line.CAR, "Karowa", "Karowa", Vector2(4000, 0), Color.GOLD)
	facts["entries"].append(e)
	var w := Node.new()
	w.set_script(load("res://scripts/wallet.gd"))
	w.persistent = false
	var stage: Dictionary = Rally.RallyStage.stage_table()[0]
	w.keep["rally"] = {stage["id"]: {"v": int(stage["version"]) - 1, "behind": 70.0}}
	facts["rally"] = Rally.book_facts(w)
	var rotation := PlayNow.Rotation.new()
	var found := {}
	var first := {}
	for i in 8:
		rotation.open(i * 10000)
		var picks := PlayNow.offers(QuestBook.tabs(facts), Vector2.ZERO, false, rotation)
		_expect(picks.size() == 3 and picks[1]["kind"] != picks[2]["kind"], "PLAY NOW: returning posters need different small cards")
		for o in picks:
			if i == 0:
				first[o["id"]] = true
			found[o["id"]] = o
		rotation.shown(picks)
		rotation.close(i * 10000)
	_expect(first.keys().filter(func(id: String) -> bool: return id in PlayNow.RETURN_PICKS).size() >= 2,
			"PLAY NOW: the first returning visit lost the unfinished goals")
	_expect(found.size() > first.size(), "PLAY NOW: the same three forever after the story")
	for id: String in PlayNow.RETURN_PICKS:
		_expect(found.has(id), "PLAY NOW: no return visit to " + id)
	if found.has_all(PlayNow.RETURN_PICKS):
		_expect(PlayNow.start_word(found.heli_speakers) == ["POGADAJ Z MATIM", "TALK TO MATI"]
				and PlayNow.start_word(found.job_rally) == ["TRASA NA RAJD", "ROUTE TO THE RALLY"]
				and PlayNow.start_word(found.race_bokiem) == ["TRASA DO DARKA", "ROUTE TO DAREK"],
				"PLAY NOW: Mati's request and the routes to Karowa and Darek say what START does")
		_expect(PlayNow.parts(found.race_bokiem, Vector2.ZERO) == [practice["tally"]] and PlayNow.brief(found.race_bokiem) == [practice["compact"]],
				"PLAY NOW: both sizes of stadium poster show the saved stars")
	var unfinished := facts.duplicate(true)
	unfinished["arc"] = QuestBook.StoryArc.rows({}, {})
	_expect(PlayNow.offers(QuestBook.tabs(unfinished), Vector2.ZERO)[0]["id"] == "arc_tajny", "PLAY NOW: returning picks cannot displace the story")
	facts["jobs"]["speaker_lift"] = 1
	var goals: Array = stage["medals"]
	w.keep["rally"][stage["id"]] = {"v": int(stage["version"]), "behind": float(goals[0][1]) + 1.2, "above": float(goals[1][0])}
	facts["rally"] = Rally.book_facts(w)
	practice["missing"] = false
	var tabs := QuestBook.tabs(facts)
	var race: Dictionary = _tab(tabs, "rivals")["items"].filter(func(it: Dictionary) -> bool: return it["id"] == "job_rally")[0]
	var records: Array = race["facts"]
	_expect("1.2 s to silver" in str(race["sub"][1]) and "1,2 s" in str(race["sub"][0]), "Karowa's best time names its next medal")
	_expect(records.any(func(row: Array) -> bool: return str(row[0][1]) == "Above" and "Best" in str(row[1][1]) and " to " not in str(row[1][1])),
			"Karowa keeps the other view's gold record separate")
	for o: Dictionary in PlayNow._pool(tabs, Vector2.ZERO):
		_expect(not bool(o["return_pick"]), "PLAY NOW: %s stayed featured after its record" % o["id"])
	var rival: Array = PlayNow._pool(tabs, Vector2.ZERO).filter(func(o: Dictionary) -> bool: return o["id"] == "rival_1")
	_expect(PlayNow.start_word(rival[0])[1] == "CALL OUT %s" % Ladder.RUNGS[1]["short"], "PLAY NOW: a later rival waits in a ring")
	facts["rivals"] = [{"rung": 0, "state": "open"}]
	var janusz: Array = PlayNow._pool(QuestBook.tabs(facts), Vector2.ZERO).filter(func(o: Dictionary) -> bool: return o["id"] == "rival_0")
	_expect(PlayNow.start_word(janusz[0]) == ["WYZWIJ JANUSZA", "CALL OUT JANUSZ"],
			"PLAY NOW: Janusz's poster calls him out")
	w.free()
