extends SceneTree
## The questlines (story_quests.gd, F's ask 2026-11-07): the hours wrap past midnight and a night
## after midnight belongs to the day before; the start nearest the car within reach; the friend
## walks up only close, slow and on the ground; the map's badges go in quest focus; the WĄTKI tab
## lists every questline, open ones first, nearest first, with a start action; a def joins with
## defaults; the in-person card starts the quest (meet) on WCHODZĘ and does nothing on NIE TERAZ,
## and a closed questline only says when to come back. Prints `check_story_quests: OK`, exits 1 on
## a problem.
##   godot --headless --path game --script res://tools/check_story_quests.gd

const Story := preload("res://scripts/story_quests.gd")
const Activities := preload("res://scripts/activities.gd")
const Trend := preload("res://scripts/trend_job.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
const Main := preload("res://scripts/main.gd")
const Hud := preload("res://scripts/hud.gd")
const Lines := preload("res://scripts/quest_lines.gd")
const Activity := preload("res://scripts/activity.gd")
const ChairRace := preload("res://scripts/chair_race.gd")
const Fakes := preload("res://tools/fakes.gd")
const Wallet := preload("res://scripts/wallet.gd")
const QuestBook := preload("res://scripts/quest_book.gd")


## A questline's run as story_quests sees it: busy, and how its last run ended.
class FakeRun extends RefCounted:
	var on := false
	var end_how := "done"
	func busy() -> bool:
		return on


## A chapter's activity for `play`: rings, offers (or has nothing to offer), starts.
class FakeAct extends "res://scripts/activity.gd":
	var offer := true
	var begun := 0
	func _offer_card() -> Dictionary:
		return {"title": ["T", "T"], "body": ["B", "B"]} if offer else {}
	func _begin() -> void:
		begun += 1

## A chapter that starts with a call and says where its gold spot stands.
class SpotAct extends FakeAct:
	func gold_spot() -> Vector2:
		return Vector2(500, 0)


## Exercise the opening's real checkpoint, advance and call. Only the kerb needs the city.
class Opening extends "res://scripts/tajny_klient.gd":
	var visits := 0

	func _to_shop() -> void:
		visits += 1
		stage = Stage.TO_SHOP


## Keep Mati's real bound ring and kind selection. The city supplies his pickup in a full run.
class Smola extends "res://scripts/rave.gd":
	var began_kind := ""

	func _offer_card() -> Dictionary:
		return {"title": ["Mati", "Mati"], "body": ["", ""]}

	func _begin() -> void:
		began_kind = kind


var _problems := 0


func _expect(what: String, ok: bool) -> void:
	if not ok:
		_problems += 1
		print("FAIL: " + what)


func _initialize() -> void:
	_expect("CH-09 the boat chapter describes rings and no laps",
			"rings" in Main.STORY_BLURBS["boat"][1] and "lap" not in Main.STORY_BLURBS["boat"][1])
	_expect("any time is open", Story.hours_ok(Vector2(-1, -1), 3.0))
	_expect("7-22 open at noon", Story.hours_ok(Vector2(7, 22), 12.0))
	_expect("7-22 closed at 23", not Story.hours_ok(Vector2(7, 22), 23.0))
	_expect("19-4 open at 1:00", Story.hours_ok(Vector2(19, 4), 1.0))
	_expect("19-4 closed at noon", not Story.hours_ok(Vector2(19, 4), 12.0))
	var rave := {"hours": Vector2(19, 4), "days": [4, 5, 6]}
	_expect("Saturday 1:00 is Friday's night (open)", Story.open_at(rave, 1.0, 6))
	_expect("Sunday 1:00 is Saturday's night (open)", Story.open_at(rave, 1.0, 7))
	_expect("Monday 1:00 is Sunday's night (closed)", not Story.open_at(rave, 1.0, 1))
	_expect("Wednesday 21:00 closed", not Story.open_at(rave, 21.0, 3))
	_expect("Thursday 21:00 open", Story.open_at(rave, 21.0, 4))
	_expect("when text", Story.when_text(rave, true) == "czw.-sob. 19:00-4:00" and Story.when_text({"hours": Vector2(7, 22)}, false) == "7:00-22:00")
	var list := [{"id": "a", "at": Vector2(0, 0)}, {"id": "b", "at": Vector2(100, 0)}, {"id": "c", "at": Vector2.INF}]
	_expect("nearest within reach", Story.nearest(list, Vector2(90, 0), 50.0) == 1)
	_expect("nothing within reach", Story.nearest(list, Vector2(50, 300), 50.0) == -1)
	_expect("nearest skips the greeted", Story.nearest(list, Vector2(90, 0), 200.0, {"b": true}) == 0)
	_expect("greet: close and slow", Story.greet_ready(Vector2(10, 0), Vector2.ZERO, 15.0, false))
	_expect("greet: not too fast", not Story.greet_ready(Vector2(10, 0), Vector2.ZERO, 50.0, false))
	_expect("greet: at any speed where the circle is quick", Story.greet_ready(Vector2(10, 0), Vector2.ZERO, 90.0, false, Story.CIRCLE_R)
			and not Story.greet_ready(Vector2(Story.CIRCLE_R + 2.0, 0), Vector2.ZERO, 90.0, false, Story.CIRCLE_R))
	_expect("greet: not too far", not Story.greet_ready(Vector2(Story.GREET_R + 5.0, 0), Vector2.ZERO, 5.0, false))
	_expect("greet: not flying", not Story.greet_ready(Vector2(10, 0), Vector2.ZERO, 5.0, true))
	var m: Array = Story.marks(list, false)
	_expect("two badges (one has no start)", (m[0] as PackedVector2Array).size() == 2)
	_expect("no badges in quest focus", (Story.marks(list, true)[0] as PackedVector2Array).is_empty())
	# The WĄTKI tab.
	var defs := [
		{"id": "far", "pl": "Daleki", "en": "Far", "who": ["Ala", "Ala"], "at": Vector2(900, 0)},
		{"id": "near", "pl": "Bliski", "en": "Near", "who": ["Ola", "Ola"], "at": Vector2(100, 0)},
		{"id": "night", "pl": "Nocny", "en": "Night", "who": ["Mati", "Mati"], "at": Vector2(10, 0), "hours": Vector2(22, 4)},
		{"id": "none", "pl": "Bez startu", "en": "No start", "who": ["", ""], "at": Vector2.INF},
	]
	var e := Story.entries(defs, 12.0, 3)
	_expect("one entry each", e.size() == 4 and e.all(func(x: Dictionary) -> bool: return int(x["line"]) == Lines.Line.STORY and str(x["action"]) == "story"))
	var rows := Lines.rows(e, Lines.Line.STORY, Vector2.ZERO)
	var ids := rows.map(func(r: Dictionary) -> String: return str(r["story"]))
	_expect("open first, nearest first, closed last: %s" % [ids], ids == ["near", "far", "none", "night"])
	_expect("a start's row has its distance", str(rows[0]["far"][1]) == "100 m E")
	_expect("the car tab has no questlines", Lines.rows(e, Lines.Line.CAR, Vector2.ZERO).is_empty())
	var twelve: Array = []
	for i in 14:
		twelve.append(Lines.entry("s%d" % i, "story", Lines.Line.STORY, "x", "x", Vector2(i, 0), Color.WHITE, "story"))
	_expect("the tab lists up to STORY_ROWS", Lines.rows(twelve, Lines.Line.STORY, Vector2.ZERO).size() == Lines.STORY_ROWS)
	# The friend in person.
	var hud := Fakes.Hud.new()
	root.add_child(hud)
	var s := Story.new()
	s.hud = hud
	var world := Node3D.new()
	root.add_child(world)
	world.add_child(s)
	await process_frame  # the start beacon is placed by its global position: in the tree first
	s.setup(world)
	var met := [0]
	var called := [0]
	var car := [Vector3(500, 0, 0), 0.0, false]
	var hour := [12.0]
	s.vehicle = func() -> Array: return car
	s.clock = func() -> Array: return [hour[0], 3]
	var i := s.add({"id": "boat", "pl": "Łódki", "en": "Boats", "who": ["Szymek", "Szymek"], "hello": ["Siema", "Hi"],
			"closed": ["Za dnia", "By day"], "at": Vector2.ZERO, "hours": Vector2(7, 22),
			"meet": func() -> bool:
				met[0] += 1
				return true,
			"call": func() -> bool:
				called[0] += 1
				return true})
	_expect("a def gets defaults", i == 0 and s.defs[0]["days"] == [] and s.defs[0]["colour"] == Story.COLOUR)
	# A chapter's air permission applies to PLAY; the ordinary CALL still waits for the ground.
	car[2] = true
	var flies := s.playable("boat")
	s.defs[0]["air_ok"] = true
	var flies_ok := s.playable("boat") and not s.start("boat")
	s.defs[0].erase("air_ok")
	# A mission that is flown (the late striker, the cow) is called from QUESTS in the air as well.
	var plain: Callable = s.defs[0]["call"]
	var flown := Activity.new()
	s.defs[0]["call"] = flown.idle
	var grounded := s.start("boat")
	flown.flown = true
	var in_air := s.start("boat")
	s.defs[0]["call"] = plain
	flown.free()
	car[2] = false
	_expect("airborne: only PLAY for an air_ok chapter resolves (%s, %s)" % [flies, flies_ok], not flies and flies_ok)
	_expect("airborne: QUESTS calls for a flown mission and for no other (%s, %s)" % [grounded, in_air], not grounded and in_air)
	s.step()
	_expect("no greeting far away", not s.talking())
	car[0] = Vector3(12, 0, 0)
	car[1] = 60.0
	s.step()
	_expect("no greeting at speed", not s.talking())
	car[1] = 10.0
	s.step()
	_expect("the friend walks up, in person (no phone): %s" % hud.card, s.talking() and hud.card.begins_with("👋") and hud.button_words.size() == 2)
	# Code review 13 Dec: taking off with the greeting up withdraws it, and a tap that still lands answers nothing.
	car[2] = true
	s._on_card(0)
	_expect("airborne: a greeting accepted after takeoff starts nothing", met[0] == 0 and not s.talking())
	car[2] = false
	car[0] = Vector3(300, 0, 0)
	s.step()
	car[0] = Vector3(12, 0, 0)
	s.step()
	_expect("greets again once back on the ground", s.talking())
	var owner_act := Activity.new()
	_expect("a greeting wrapped by main.gd still finds its activity (meet_owner, review 13 Dec)",
			s._meet_owner({"meet": func() -> bool: return true, "meet_owner": owner_act}) == owner_act)
	owner_act.free()
	hud.card_pressed.emit(1)
	_expect("NIE TERAZ starts nothing", met[0] == 0 and not s.talking())
	s.step()
	_expect("no second greeting before driving off", not s.talking())
	car[0] = Vector3(300, 0, 0)
	s.step()
	car[0] = Vector3(12, 0, 0)
	s.step()
	_expect("greets again after driving off", s.talking())
	# Code review 13 Dec: a map teleport away before the next tick, then a tap on the owned card: nothing starts.
	car[0] = Vector3(300, 0, 0)
	s._on_card(0)
	_expect("teleported away: the card's tap starts nothing", met[0] == 0 and not s.talking())
	s.step()
	car[0] = Vector3(12, 0, 0)
	s.step()
	_expect("greets again after the teleport and the way back", s.talking())
	hud.card_pressed.emit(0)
	_expect("WCHODZĘ starts it in person", met[0] == 1 and called[0] == 0)
	car[0] = Vector3(300, 0, 0)
	s.step()
	hour[0] = 23.0
	car[0] = Vector3(12, 0, 0)
	s.step()
	_expect("closed: says when, one OK button (no clock to jump)", s.talking() and hud.button_words.size() == 1)
	hud.card_pressed.emit(0)
	_expect("closed: OK starts nothing", met[0] == 1)
	# F, 2026-11-08: stopped in the night meet's ring by day, nothing could start it. A closed
	# questline now offers to wait for its opening hour: the clock jumps, the quest starts.
	var jumped := [-1.0]
	s.defs[0]["jump"] = false  # the opt-out keeps the CZEKAM card (F 2026-11-22: jumping is the default)
	s.skip_to = func(h: float) -> bool:
		jumped[0] = h
		hour[0] = h
		return true
	car[0] = Vector3(300, 0, 0)
	s.step()
	car[0] = Vector3(12, 0, 0)
	s.step()
	_expect("closed: CZEKAM DO 7:00 / NIE TERAZ: %s" % [hud.button_words], s.talking() and hud.button_words.size() == 2 and hud.button_words[0].begins_with("CZEKAM DO 7:00"))
	hud.card_pressed.emit(1)
	_expect("closed: NIE TERAZ neither waits nor starts", met[0] == 1 and jumped[0] < 0.0)
	car[0] = Vector3(300, 0, 0)
	s.step()
	hour[0] = 23.0
	car[0] = Vector3(12, 0, 0)
	s.step()
	hud.card_pressed.emit(0)
	_expect("closed: CZEKAM jumps to the opening hour and starts it (%.2f)" % jumped[0], met[0] == 2 and absf(jumped[0] - 7.05) < 0.001)
	_expect("the opening hour is inside the window", Story.open_at(s.defs[0], Story.open_hour(s.defs[0]), 3))
	_expect("a night meet's hour opens it (21-4)", Story.open_at({"hours": Vector2(21, 4)}, Story.open_hour({"hours": Vector2(21, 4)}), 5))
	_expect("any-time questlines have no opening hour", Story.open_hour({"hours": Vector2(-1, -1)}) < 0.0)
	_expect("looks: 21:00 Night, 14:00 Day, 19:00 Dusk, 6:00 Dawn",
			Story.look_for(21.05) == "Night" and Story.look_for(14.05) == "Day" and Story.look_for(19.05) == "Dusk" and Story.look_for(6.05) == "Dawn")
	# Every questline with hours (jump, the default since F 2026-11-22; the night meet's since
	# 2026-11-08): outside its hours the friend says hello with WCHODZĘ and when it starts; the tap
	# jumps the clock and starts it, no CZEKAM card.
	s.defs[0].erase("jump")
	car[0] = Vector3(300, 0, 0)
	s.step()
	hour[0] = 23.0
	jumped[0] = -1.0
	car[0] = Vector3(12, 0, 0)
	s.step()
	_expect("jump: closed, still BIORĘ: %s" % [hud.button_words], s.talking() and hud.button_words.size() == 2 and hud.button_words[0] == Activity.OFFER_BUTTONS[0])
	_expect("jump: the hello says the hour and the skip", Story._later_words(s.defs[0])[1] == "At 7:00? Say yes and the clock skips ahead.")
	hud.card_pressed.emit(0)
	_expect("jump: WCHODZĘ jumps the clock and starts it", met[0] == 3 and absf(jumped[0] - 7.05) < 0.001)
	s.defs[0]["jump"] = false
	s.skip_to = Callable()
	# A card nobody answered (the car passed by, the card ran out): stopping in the ring after a
	# short drive out of the greeting circle brings the friend back (was: 80 m away first).
	car[0] = Vector3(300, 0, 0)
	s.step()
	hour[0] = 12.0
	car[0] = Vector3(12, 0, 0)
	s.step()
	_expect("greets on the way past", s.talking())
	s._process(Story.CARD_LIFE + 0.1)
	_expect("the card runs out", not s.talking())
	car[0] = Vector3(Story.GREET_R + 5.0, 0, 0)
	s.step()
	car[0] = Vector3(2, 0, 0)
	car[1] = 0.0
	s.step()
	_expect("stopped in the ring after a lapsed card: the friend comes back", s.talking())
	hud.card_pressed.emit(1)
	_expect("the list's start phones (any hour)", s.start("boat") and called[0] == 1)
	_expect("an unknown id starts nothing", not s.start("nope"))
	# Astra critique #8 (2026-12-04): the list's start asks the player's mission gate (main.gd
	# `_mission_block`) before the friend's own phase, so it never rings over a running chapter.
	s.start_block = func() -> String: return "Not now: finish what's on first"
	_expect("the list's start waits while another mission is on", not s.start("boat") and called[0] == 1)
	var main := Main.new()
	await process_frame
	main.stories = s
	main.hud = Hud.new()
	root.add_child(main.hud)
	main.wallet = Main.Wallet.new()
	main.wallet.persistent = false
	main.quest_pin = {"id": "food", "at": Vector2(30, 40)}
	var tracked := main.wallet.intro.duplicate()
	main._on_quest_picked({"id": "boat", "action": "story", "story": "boat"})
	_expect("C04: a refused story CALL erased the tracked pin or its saved value",
			main.quest_pin.get("id") == "food" and main.wallet.intro == tracked)
	main.wallet.free()
	main.hud.free()
	main.free()
	s.start_block = func() -> String: return ""
	s.focus = true
	car[0] = Vector3(300, 0, 0)
	s.step()
	car[0] = Vector3(12, 0, 0)
	s.step()
	_expect("no greeting while a quest runs", not s.talking())
	# The story star's facts (main_line.gd `story`): the next chapter after the opening, its start.
	s.add({"id": "padel", "pl": "Padel", "en": "Padel", "who": ["Kuba", "Kuba"], "hello": ["Siema", "Hi"],
			"closed": ["Zamknięte", "Closed"], "at": Vector2(40, 60), "hours": Vector2(8, 22)})
	s.wallet = Wallet.new()
	s.wallet.persistent = false
	root.add_child(s.wallet)
	s.add({"id": "tesla"})
	s.wallet.intro = {"tajny": 3}
	var f: Dictionary = s.star_facts(true)
	_expect("star: the TESŁO next (chapter 2) has no start here, and busy passes: %s" % [f], f["story_next"] == "tesla" and f["story_at"] == Vector2.INF \
			and f["story_n"] == 2 and bool(f["busy"]) and str(f["story_line"][1]).contains("Bartek"))
	s.wallet.intro["qdone_tesla"] = 1
	f = s.star_facts(false)
	_expect("star: then padel (chapter 3) at its start: %s" % [f], f["story_next"] == "padel" and f["story_at"] == Vector2(40, 60) \
			and f["story_n"] == 3 and str(f["story_line"][0]).contains("Kuba") and str(f["story_line"][1]).contains("Kuba"))
	await _rearm_after_run(world, hud)
	_gold_spot_rings(world, hud)
	_owed()
	_owed_pacing()
	_retry_admission()
	_owed_greeting(world)
	_restored_chairs(world, hud)
	_play_now()
	_skip_and_replay()
	_retry_validation()
	_smola_play(world, hud)
	await _padel_first()
	await _stale_greeting(world, hud)
	if _problems == 0:
		print("check_story_quests: OK")
	quit(1 if _problems > 0 else 0)


## Astra fix 1a (2026-12-10): a chapter that ends at its own start (padel at the DESKA gate, the boat
## race at CAR_SPOT, the coffee run's dock) left the car parked in the greeting ring, and a tick later
## the friend walked up with the pre-chapter invitation: one tap replayed the chapter. Now a run's start
## or end re-arms the greeting: no walk-up at the start spot right after the run, for several ticks;
## the friend comes back after the car has been REARM_R away and back (a replay by the player's choice).
func _rearm_after_run(world: Node3D, hud: Node) -> void:
	var s := Story.new()
	s.hud = hud
	world.add_child(s)
	await process_frame
	s.setup(world)
	var car := [Vector3(5, 0, 0), 0.0, false]
	var busy := [false]
	var met := [0]
	s.vehicle = func() -> Array: return car
	s.clock = func() -> Array: return [12.0, 3]
	s.add({"id": "padel", "pl": "Padel", "en": "Padel", "who": ["Kuba", "Kuba"], "hello": ["Siema", "Hi"],
			"at": Vector2.ZERO, "busy": func() -> bool: return busy[0],
			"meet": func() -> bool:
				met[0] += 1
				busy[0] = true
				return true})
	s.step()
	_expect("rearm: the friend walks up at the gate before the chapter", s.talking())
	hud.card_pressed.emit(0)
	_expect("rearm: WCHODZĘ starts the chapter", met[0] == 1)
	# The chapter's drive and match: the car may leave the gate for a while (the court, a lap), which
	# alone erased the old re-arm, and comes back to it before the result card.
	car[0] = Vector3(Story.REARM_R + 40.0, 0, 0)
	for k in 4:
		s.step()
	car[0] = Vector3(5, 0, 0)
	s.step()
	busy[0] = false  # the result card's OK: the run ends with the car still parked at the gate
	var greeted := false
	for k in 12:
		s.step()
		greeted = greeted or s.talking()
	_expect("rearm: no greeting at the start spot right after that chapter's run ends", not greeted and met[0] == 1)
	car[0] = Vector3(Story.GREET_R + 10.0, 0, 0)  # out of the ring but inside REARM_R: still quiet
	s.step()
	car[0] = Vector3(5, 0, 0)
	s.step()
	_expect("rearm: a short hop out of the ring does not re-arm it", not s.talking())
	car[0] = Vector3(Story.REARM_R + 10.0, 0, 0)
	s.step()
	car[0] = Vector3(5, 0, 0)
	s.step()
	_expect("rearm: the greeting returns after driving past the re-arm distance and back", s.talking())
	hud.card_pressed.emit(1)
	# A run started some other way (the list's call) while parked at the start, driven away from and
	# ended back at the start (the boat race's CAR_SPOT): no walk-up either.
	car[0] = Vector3(Story.REARM_R + 10.0, 0, 0)
	s.step()
	car[0] = Vector3(5, 0, 0)
	busy[0] = true
	s.step()
	_expect("rearm: no greeting while the run is on", not s.talking())
	car[0] = Vector3(600, 0, 0)
	s.step()
	car[0] = Vector3(5, 0, 0)
	s.step()
	busy[0] = false
	greeted = false
	for k in 12:
		s.step()
		greeted = greeted or s.talking()
	_expect("rearm: a run that comes back to its start and ends there brings no walk-up", not greeted)
	s.queue_free()


## F 2026-12-21 (build 21: "I left Smolna and nothing triggered at all"; after padel only the star):
## the next friend's owed call is the story's handoff, so the friends' pacing (`call_ok`: quiet 45 s
## after a run, settle, card spacing, the call gap) never holds it, only the ringing card's own
## gate (`ring_ok`); and a handoff card that says the next chapter can't start from here presents
## nothing, so that call stays armed.
func _owed_pacing() -> void:
	var s := Story.new()
	var hud := Fakes.Hud.new()
	s.hud = hud
	root.add_child(hud)
	root.add_child(s)
	var world := Node3D.new()
	root.add_child(world)
	s.setup(world)
	s.set_process(false)
	s.free_now = func() -> bool: return true
	var w := Wallet.new()
	w.persistent = false
	root.add_child(w)
	s.wallet = w
	var darek := FakeAct.new()
	darek.hud = hud
	darek.wallet = w
	darek.invites = {"meet": ["Nocny spot", "Night meet"]}
	root.add_child(darek)
	s.add({"id": "smola", "call": func() -> bool: return false})
	s.add({"id": "meet", "call": darek.ring, "idle": darek.idle})
	for id: String in ["tajny", "tesla", "padel", "chairs"]:
		w.intro["qdone_" + id] = 1
	s.owed_tick(0.25, false, false)
	hud.calls_ok = false
	s.mark_result("smola", false)
	_expect("pacing: Smoła done, Darek is owed", s.owes() and s.owed == "meet")
	# Review 2026-12-21, OP21-B1: he can't ring in the air, so he does not keep the rescue calls away there.
	s.owed_tick(0.25, false, true)
	_expect("pacing: in the air the owed friend holds nobody back, and stays owed", not s.owes() and s.owed == "meet")
	s.owed_tick(0.0, false, false)
	_expect("pacing: back on the ground his call goes first again", s.owes() and darek.idle())
	hud.rings_ok = false
	s.owed_tick(Story.OWED_CALL + 0.1, false, false)
	_expect("pacing: no ring while a ringing card may not come up", darek.phase == Activity.Phase.IDLE and s.owed == "meet")
	hud.rings_ok = true
	s.owed_tick(Story.OWED_RETRY + 0.1, false, false)
	_expect("pacing: the friends' call pacing (call_ok false) does not hold the owed call: Darek rings",
			darek.phase == Activity.Phase.RING and not s.owes())
	darek.set_aside()
	s.owed = ""
	_expect("pacing: an ordinary automatic chapter call still asks call_ok", not s._dispatch("meet", false, "call") and darek.idle())
	# The blocked handoff (padel ends in the air; the chairs want the car).
	w.intro.erase(Story.StoryArc.PRESENTED_KEY + "meet")
	var ready := [false]
	darek.handoff_ready = func(_id: String, _a: Activity) -> bool: return ready[0]
	var card := darek.handoff_offer("meet")
	_expect("blocked handoff: OK only, the next friend named, nothing presented: %s" % [card],
			str(card.id) == "" and str(card.line[0]).contains("6/7") and str(card.line[1]).contains("call")
			and not Story.StoryArc.presented(w.intro, "meet"))
	darek.vehicle = func() -> Array: return [Vector3.ZERO, 0.0, true, 0.0]
	card = darek.handoff_offer("meet")
	_expect("blocked handoff in the air: the card asks to land: %s" % [card],
			str(card.line[0]).contains("Wyląduj") and str(card.line[1]).contains("Land"))
	darek.vehicle = Callable()
	ready[0] = true
	card = darek.handoff_offer("meet")
	_expect("handoff that can start: GRAJ, presented", str(card.id) == "meet" and Story.StoryArc.presented(w.intro, "meet"))
	darek.free()
	s.free()
	hud.free()
	w.free()
	world.free()


## F 2026-12-03 ("after the kebab quest Wiktor is calling, the calling should be with the next main
## quests"): after a chapter's first finish the next chapter's friend phones first (the list's call),
## OWED_CALL s of free ground time later, and until then `owes` holds every other caller; for every
## chapter, at any hour, while free and grounded. A call that has never reached the player may wait
## for the slot until its cap. A presented invitation remains manual across restarts.
## Review 2026-12-22: a chapter that starts with a call has a gold spot too, and it answers: the friend
## rings when the player stops there, once per arrival, never in the air or during a run.
func _gold_spot_rings(world: Node3D, hud: Node) -> void:
	var s := Story.new()
	world.add_child(s)
	s.set_process(false)
	var w := Wallet.new()
	w.persistent = false
	w.intro = {"tajny": 3}
	root.add_child(w)
	s.wallet = w
	s.hud = hud
	var now := [Vector3(500, 0, 0), 0.0, false]
	s.vehicle = func() -> Array: return now
	var act := SpotAct.new()
	act.hud = hud
	act.wallet = w
	world.add_child(act)
	act.set_process(false)
	s.add({"id": "tesla", "call": act.ring, "busy": act.busy, "idle": act.idle})
	_expect("gold spot: a call chapter shows its friend's place", s.star_facts(false).story_at == Vector2(500, 0) and s.next_guidance().at == Vector2.INF)
	s.step()
	_expect("gold spot: no call to a player who was already there", act.idle())
	now[0] = Vector3(0, 0, 0)
	s.step()
	now[0] = Vector3(495, 0, 0)
	now[2] = true
	s.step()
	_expect("gold spot: no call in the air", act.idle())
	now[2] = false
	now[1] = 60.0
	s.step()
	_expect("gold spot: no call to a car passing by", act.idle())
	now[1] = 0.0
	s.focus = true
	s.step()
	_expect("gold spot: no call during a run", act.idle())
	s.focus = false
	s.step()
	_expect("gold spot: the friend rings when the player stops there", act.phase == act.Phase.RING and act.call_origin == act.CallOrigin.PLAYER)
	hud.press(1)
	s.step()
	_expect("gold spot: once per arrival", act.idle())
	s.queue_free()
	act.queue_free()
	w.free()


func _owed() -> void:
	var s := Story.new()
	var hud := Fakes.Hud.new()
	s.hud = hud
	root.add_child(hud)
	root.add_child(s)
	var world := Node3D.new()
	root.add_child(world)
	s.setup(world)
	s.set_process(false)
	var free := [true]
	s.free_now = func() -> bool: return free[0]
	var w := Wallet.new()
	w.persistent = false
	root.add_child(w)
	s.wallet = w
	var rang: Array[String] = []
	var ok := [true]
	for id: String in ["padel", "tesla", "chairs", "meet", "smola", "boat", "kino"]:
		s.add({"id": id, "pl": id, "en": id, "who": ["X", "X"], "hello": ["", ""], "closed": ["", ""], "at": Vector2.INF,
				"call": func() -> bool:
					if ok[0]:
						rang.append(id)
					return ok[0]})
	var opening := Opening.new()
	opening.wallet = w
	opening.hud = hud
	opening.dialogue_node = Dialogue.new()
	world.add_child(opening.dialogue_node)
	opening._beacon = Node3D.new()
	world.add_child(opening._beacon)
	opening.vehicle = func() -> Array: return [Vector3.ZERO, 30.0, false]
	opening.active = true
	s.bind_opening(opening.call_now)
	w.intro = {Story.StoryArc.OPENING_RULES: 1, "tajny_owed": 1}
	s.owed_tick(0.0, false, false)
	w.pay(20, 0, "kebab")
	s.owed_tick(Story.OWED_CALL + 1.0, false, false)
	_expect("ordinary payment cannot queue Bartek", not s.owes() and rang.is_empty())
	w.keep[Opening.WIN_CALL_KEY] = true
	_expect("call available while the automatic invite is pending", s.next_guidance().action == "call" and s.star_facts(false).story_next == "tajny")
	w.keep.clear()
	_expect("missed vs expired", s.next_guidance(null, false, true).action == "callback" and s.next_guidance().action == "call")
	opening.call_now()
	hud.press(1)
	_expect("first refusal keeps a manual call available", s.next_guidance().action == "call")
	_expect("ordinary invitations still reject exposed chapters", not Story.StoryArc.may_invite(w, "tajny"))
	_expect("manual CALL shows the ring card", s.start("tajny") and opening.phase == Activity.Phase.RING)
	hud.press(1)
	_expect("manual refusal keeps Kebabulo", s.next_guidance().id == "tajny" and s.next_guidance().action == "call")
	w.jobs["boar_rush"] = 1
	opening._win_ring_at = 10.0
	opening.map_closed()  # another mission was picked from the receipt's map
	_expect("after taking the other mission and banking its pay, Kebabulo is still the next call",
			s.phone_story([], []).id == "tajny" and s.phone_story([], []).action == "callback")
	w.jobs.erase("boar_rush")
	w.intro["qdone_tesla"] = 1
	_expect("manual opening after tow", s.next_guidance().action == "call")
	for id in Story.StoryArc.ids():
		w.intro["qdone_" + id] = 1
	_expect("finished day", s.next_guidance().is_empty() and rang.is_empty())
	w.intro.clear()
	w.jobs.clear()
	opening.free()
	s.owed_tick(0.25, false, false)
	_expect("owed: nothing owed at a session's start", not s.owes())
	# Nightly first10-run, 22 Dec 2026: on a save without the opening the first paid kebab makes chapter 1
	# count as done, and Bartek's owed call rang 9 s later, over the guide's choice card.
	w.jobs["kebab"] = 1
	s.owed_tick(0.25, false, false)
	s.owed_tick(Story.OWED_CALL + 1.0, false, false)
	_expect("owed: a side job on a save without the opening finishes no chapter: nobody is owed or rings: %s" % [rang],
			Story.StoryArc.next_id(w.intro, w.jobs) == "tesla" and not s.owes() and s.owed == "" and rang.is_empty())
	w.jobs.clear()
	s.owed_tick(0.25, false, false)
	w.intro["tajny"] = 3  # chapter 1 just finished
	s.owed_tick(0.25, false, false)
	_expect("owed: after Tajny klient, chapter 2's friend phones first", s.owes() and s.owed == "tesla")
	s.owed_tick(Story.OWED_CALL - 1.0, false, false)
	_expect("owed: not before OWED_CALL s", rang.is_empty() and s.owes())
	s.owed_tick(5.0, true, false)
	s.owed_tick(5.0, false, true)
	_airborne_calls(s, w)
	free[0] = false
	s.owed_tick(5.0, false, false)
	free[0] = true
	_expect("owed: busy, in the air or not free: the clock waits", rang.is_empty() and s.owes())
	s.owed_tick(1.5, false, false)
	_expect("owed: then Bartek's call rings and the others are free: %s" % [rang], rang == ["tesla"] and not s.owes())
	# Finish chapter 2, close before Kuba can call, then load the same saved facts.
	w.intro["qdone_tesla"] = 1
	s.owed_tick(0.25, false, false)
	s._seen = -1
	s.owed = ""
	s.owed_tick(0.25, false, false)
	_expect("Continue after chapter 2 still gives Kuba the first call", s.owed == "padel")
	w.intro.erase("qdone_tesla")
	s.owed_tick(0.25, false, false)
	# Every later chapter gets the same priority while the slot is unavailable.
	for pair: Array in [["tesla", "padel"], ["padel", "chairs"], ["chairs", "smola"], ["smola", "meet"], ["meet", "boat"]]:
		rang.clear()
		w.intro["qdone_" + str(pair[0])] = 1
		ok[0] = false
		s.owed_tick(Story.OWED_CALL + 0.1, false, false)
		_expect("owed: %s done, %s's call could not ring: still owed" % pair, rang.is_empty() and s.owed == str(pair[1]))
		ok[0] = true
		s.owed_tick(Story.OWED_RETRY + 0.1, false, false)
		_expect("owed: %s's friend phones first after %s: %s" % [pair[1], pair[0], rang], rang == [str(pair[1])] and not s.owes())
	# A chapter played before its call (met in person) is no longer owed; the cap frees the others.
	rang.clear()
	w.intro["qdone_boat"] = 1
	s.owed_tick(0.25, false, false)
	_expect("owed: all seven done, nobody owed", not s.owes())
	w.intro.erase("qdone_boat")
	w.intro.erase("qdone_smola")
	s._seen = 4
	s.owed_tick(0.25, false, false)
	_expect("owed: smola next is owed", s.owed == "smola")
	w.intro["qdone_smola"] = 1
	s.owed_tick(0.25, false, false)
	_expect("owed: smola played before its call: the next one is owed, nobody rang", s.owed == "boat" and rang.is_empty())
	ok[0] = false
	s.owed_tick(Story.OWED_MAX + 1.0, false, false)
	_expect("owed: after OWED_MAX s the others ring again", not s.owes())
	ok[0] = true
	s._seen = -1
	s.owed_tick(0.25, false, false)
	_expect("owed: a replay (no new chapter done) owes nothing", not s.owes())
	# Exercise the actual result wiring without giving the story an idle tick before reloading.
	const PATH := "user://check_story_quests_owed.cfg"
	var bank := Wallet.new()
	bank.path = PATH
	bank.intro["tajny"] = 3
	s.wallet = bank
	s.mark_result("tesla", false)
	var loaded := Wallet.new()
	loaded.path = PATH
	loaded.load_save()
	s.wallet = loaded
	s._seen = -1
	s.owed = ""
	s.owed_tick(0.25, false, false)
	_expect("chapter 2 writes Kuba's priority in the same save as its result",
			loaded.intro.has("qdone_tesla") and s.owed == "padel")
	s.owed_tick(Story.OWED_CALL, false, false)
	loaded.free()
	loaded = Wallet.new()
	loaded.path = PATH
	loaded.load_save()
	_expect("the call clears its saved priority when it rings",
			not loaded.keep.has(Wallet.OWED_CHAPTER_ID_KEY))
	bank.free()
	loaded.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	s.free()
	hud.free()
	world.free()
	w.free()


## The due retry keeps the slot, world and order holds and competes as the opening chapter.
func _retry_admission() -> void:
	var key := "qrering_tajny"
	var w := Wallet.new()
	w.persistent = false
	w.intro = {"opening_rules": 1, "first_win": Wallet.FIRST_WIN_SKIPPED}
	var hud := Fakes.Hud.new()
	var s := Story.new()
	s.wallet = w
	s.hud = hud
	s.vehicle = func() -> Array: return [Vector3.ZERO, 50.0, false]
	var order := [false]
	var d := Activities.new(func() -> bool: return order[0])
	d.wallet = w
	d.world_free = func() -> bool: return false  # Ordinary offers are still paced.
	s.bind_director(d, null, null)
	var opening := Opening.new()
	opening.wallet = w
	opening.hud = hud
	opening.active = true
	opening.dialogue_node = Dialogue.new()
	root.add_child(opening.dialogue_node)
	opening._beacon = Node3D.new()
	opening.add_child(opening._beacon)
	d.opening_caller = opening
	d.add(opening)
	s.bind_opening(opening.call_now)
	var friend := FakeAct.new()
	friend.hud = hud
	d.add(friend)
	var rival := FakeAct.new()
	d.add(rival)
	opening.call_now()
	hud.press(1)
	s._process(0.25)
	var left: Variant = w.keep.get(key, {}).get("left")
	friend.phase = Activity.Phase.RUN
	s._process(100.0)
	_expect("a run holds the retry clock", left == 89.75 and w.keep.get(key, {}).get("left") == left and opening.idle())
	friend.phase = Activity.Phase.IDLE
	order[0] = true
	s._process(100.0)
	_expect("an order holds the retry clock", left == 89.75 and w.keep.get(key, {}).get("left") == left and opening.idle())
	order[0] = false
	s.notification(NOTIFICATION_APPLICATION_PAUSED)
	s._process(100.0)
	s.notification(NOTIFICATION_APPLICATION_RESUMED)
	s._process(100.0)
	_expect("background time never catches up on the retry clock", left == 89.75 and w.keep.get(key, {}).get("left") == left)
	w.keep_progress(key, {"left": 0.0, "n": 0})
	friend._waited = friend._session
	rival._waited = rival._session
	_expect("a due Kebabulo retry outranks a waiting friend and a rival",
			friend.call_waits() and not d.my_turn(friend) and d.outranked(rival, Activities.OfferSlot.Kind.RIVAL))
	s._process(0.25)
	_expect("Kebabulo re-rings after ringing last with a waiting friend and rival", opening.phase == Activity.Phase.RING
			and w.keep.get(key, {}).get("n") == 1)
	hud.press(0)
	var saved := w._save_config()
	_expect("accepting clears the retry in Kebabulo's checkpoint", opening.phase == Activity.Phase.RUN
			and not saved.has_section_key("keep", key) and saved.get_value("intro", Opening.STAGE_KEY, 0) == Opening.Saved.TAKEN)
	opening.dialogue_node.free()
	opening.free()
	friend.free()
	rival.free()
	s.free()
	hud.free()
	w.free()


## Only pending records for the exposed, unstarted current chapter survive a load.
func _retry_validation() -> void:
	const KEY := "qrering_tajny"
	var w := Wallet.new()
	w.persistent = false
	var s := Story.new()
	s.wallet = w
	s.vehicle = func() -> Array: return [Vector3.ZERO, 0.0, false]
	var pending := {"left": 90.0, "n": 0}
	for row: Array in [
		[{"qinvite_tajny": 1}, INF],
		[{"qinvite_tajny": 1}, {"left": NAN, "n": 0}],
		[{"qinvite_tajny": 1}, {"left": 0.0, "n": -1}],
		[{"qinvite_tajny": 1}, {"left": 0.0, "n": 2}],
		[{"qinvite_tajny": 1, "tajny": 1}, pending],
		[{"qinvite_tajny": 1, "qdone_tajny": 1}, pending],
		[{}, pending],
	]:
		var intro: Dictionary = row[0]
		w.intro = intro.merged({"opening_rules": 1, "first_win": Wallet.FIRST_WIN_SKIPPED})
		w.keep_set(KEY, row[1])
		var restored := Story.new()
		restored.wallet = w
		restored.vehicle = s.vehicle
		restored.step()
		_expect("load discards unusable retry state %s" % [row], not w.keep.has(KEY))
		restored.free()
	w.intro = {"opening_rules": 1, "first_win": Wallet.FIRST_WIN_SKIPPED, "qinvite_tajny": 1}
	w.keep_set(KEY, pending)
	s.tester_skip = func() -> bool: return true
	_expect("confirmed skip clears retry state with the skip", s.skip_current("tajny", 0) and not w.keep.has(KEY))
	s.free()
	w.free()


## The greeting consumes the owed call as soon as it owns the card, before either kind of dismissal.
func _owed_greeting(world: Node3D) -> void:
	for expires: bool in [false, true]:
		var wallet := Wallet.new()
		wallet.persistent = false
		for id: String in Story.StoryArc.ids():
			if id == "meet":
				break
			wallet.intro[Story.StoryArc.DONE_KEY + id] = 1
		var hud := Fakes.Hud.new()
		var act := FakeAct.new()
		act.hud = hud
		act.wallet = wallet
		act.invites = {"padel": ["Kuba", "Kuba"]}  # An activity's call selection can differ from the greeting.
		var rang := [0]
		var closed: Array[String] = []
		act.attempt.connect(func(kind: String, fields: Dictionary) -> void:
			if kind == "offer" and fields.phase == "meet" and fields.decision != "shown":
				closed.append(str(fields.decision)))
		var s := Story.new()
		s.hud = hud
		s.wallet = wallet
		var vehicle_state: Array = [Vector3.ZERO, 0.0, false]
		var vehicle := func() -> Array: return vehicle_state
		s.vehicle = vehicle
		s.free_now = func() -> bool: return not hud.card_showing()
		var call := func() -> bool:
			rang[0] += 1
			return act.ring()
		var boat: Dictionary = {"id": "boat", "pl": "Łódź", "en": "Boat", "who": ["Szymek", "Szymek"],
				"at": Vector2.ZERO, "call": call, "meet_owner": act}
		s.add(boat)
		s.setup(world)
		s.mark_result("meet", false)
		_expect("Szymek is owed before the walk-up", s.owes() and s.owed == "boat")
		s.step()
		_expect("owning the greeting presents its chapter and retires the debt",
				hud.card_is(s) and Story.StoryArc.presented(wallet.intro, "boat") and not s.owes()
				and not Story.StoryArc.presented(wallet.intro, "padel") and not wallet.keep.has(Wallet.OWED_CHAPTER_ID_KEY))
		if expires:
			s._process(Story.CARD_LIFE + 0.1)
		else:
			hud.press(1)
		_expect("greeting closed before any ring", not hud.card_showing() and closed == ["expired" if expires else "refused"] and rang[0] == 0)
		var cfg := ConfigFile.new()
		_expect("dismissed greeting serializes", cfg.parse(wallet._save_config().encode_to_text()) == OK)
		var reopened := Wallet.new()
		reopened.persistent = false
		for key: String in cfg.get_section_keys("intro"):
			reopened.intro[key] = cfg.get_value("intro", key)
		for key: String in (cfg.get_section_keys("keep") if cfg.has_section("keep") else PackedStringArray()):
			reopened.keep[key] = cfg.get_value("keep", key)
		s._beacon.free()
		s.free()
		s = Story.new()
		s.hud = hud
		s.wallet = reopened
		s.vehicle = vehicle
		s.free_now = func() -> bool: return not hud.card_showing()
		act.wallet = reopened
		s.add(boat)
		s.setup(world)
		s.owed_tick(0.0, true, false)  # Main restores call priority before the first world tick.
		s.step()
		s.owed_tick(Story.OWED_CALL + 1.0, false, false)
		_expect("the dismissed greeting stays quiet after Continue inside the ring",
				not hud.card_showing() and rang[0] == 0 and not s.owes()
				and Story.StoryArc.presented(reopened.intro, "boat"))
		_expect("the suppressed walk-up leaves manual CALL available", s.callback("boat") and rang[0] == 1 and hud.card_is(act))
		hud.press(1)
		vehicle_state[0] = Vector3.RIGHT * (Story.REARM_R - 1.0)
		s.step()
		vehicle_state[0] = Vector3.ZERO
		s.step()
		_expect("returning without driving the full rearm distance keeps the walk-up quiet", not hud.card_showing())
		vehicle_state[0] = Vector3.RIGHT * (Story.REARM_R + 1.0)
		s.step()
		vehicle_state[0] = Vector3.ZERO
		s.step()
		_expect("the friend walks up after leaving the rearm radius and returning", hud.card_is(s))
		s._beacon.free()
		s.free()
		act.free()
		hud.free()
		wallet.free()
		reopened.free()


## Load a six-chapter handoff and ring Aga through the same chair activity used by the game.
func _restored_chairs(world: Node3D, hud: CanvasLayer) -> void:
	const PATH := "user://check_story_quests_chairs.cfg"
	var cfg := ConfigFile.new()
	cfg.set_value("save", "version", Wallet.VERSION)
	cfg.set_value("wallet", "zl", 300)
	for id: String in ["tajny", "tesla", "padel", "smola"]:
		cfg.set_value("intro", "qdone_" + id, 1)
	cfg.set_value("intro", Wallet.OWED_CHAPTER_KEY, 5)
	cfg.save(PATH)
	var w := Wallet.new()
	w.path = PATH
	w.load_save()
	var chairs := ChairRace.new()
	chairs.wallet = w
	chairs.hud = hud
	chairs.invites["chairs"] = ["Wyścig krzeseł", "Chair race"]
	world.add_child(chairs)
	var s := Story.new()
	s.wallet = w
	s.add_own([chairs])
	s.owed_tick(0.0, false, false)
	_expect("the restored six-chapter handoff owes Aga's call", s.owed == "chairs")
	chairs._idle_tick(Story.OWED_CALL)
	_expect("the chairs' own idle tick leaves the owed ring to the story director", chairs.idle())
	s.owed_tick(Story.OWED_CALL + 0.1, false, false)
	_expect("Aga rings on the restored handoff", chairs.phase == Activity.Phase.RING and hud.card_is(chairs) and not s.owes())
	if hud.card_is(chairs):
		hud.hide_card()
	s.free()
	chairs.free()
	w.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))


## PLAY accepts once, CALL previews without moving the chapter clock, and LATER survives restart.
func _play_now() -> void:
	var s := Story.new()
	var hud := Fakes.Hud.new()
	s.hud = hud
	root.add_child(hud)
	root.add_child(s)
	var world := Node3D.new()
	root.add_child(world)
	s.setup(world)
	s.set_process(false)
	var w := Wallet.new()
	w.persistent = false
	root.add_child(w)
	s.wallet = w
	var act := FakeAct.new()
	act.hud = hud
	act.wallet = w
	act.invites = {"tesla": ["TESŁO", "TESŁO"]}
	root.add_child(act)
	act.setup(world)
	act.set_process(false)
	var jumps: Array = []
	s.skip_to = func(h: float) -> bool:
		jumps.append(h)
		return true
	s.add({"id": "tesla", "pl": "TESŁO", "en": "TESŁO", "who": ["Bartek", "Bartek"], "hello": ["", ""], "closed": ["", ""],
			"at": Vector2.INF, "call": act.ring, "busy": act.busy, "idle": act.idle})
	w.intro["tajny"] = 3
	s.chapter_finished()
	s.vehicle = func() -> Array: return [Vector3.ZERO, 0, true]
	_expect("flying blocks play, keeps chapter", s.next_guidance().id == "tesla" and s.next_guidance().action == "blocked")
	s.vehicle = Callable()
	_expect("play: Bartek is owed right after Tajny klient", s.owed == "tesla")
	hud.card = ""
	_expect("play: GRAJ starts the chapter", s.play("tesla"))
	_expect("play: no phone card, the run is on, begun once (%s, %d, %d)" % [hud.card, act.phase, act.begun],
			not hud.card.contains("DZWONI") and act.phase == FakeAct.Phase.RUN and act.begun == 1)
	_expect("play: at the chapter's hour (%s)" % [jumps], jumps == [14.0])
	_expect("play: no longer owed", not s.owes())
	act._end(0.0)
	act.offer = false
	w.intro.erase(Story.StoryArc.PRESENTED_KEY + "tesla")
	s.chapter_finished()
	w.intro.erase(Story.StoryArc.STARTED_KEY + "tesla")
	_expect("visible manual ring releases the unseen call's priority", s.callback("tesla") and not s.owes()
			and act.phase == Activity.Phase.RING and jumps == [14.0])
	hud.press(0)
	_expect("an answered but empty offer closes without changing the clock", act.idle() and jumps == [14.0])
	_expect("the empty offer keeps the SMS", Story.StoryArc.presented(w.intro, "tesla"))
	w.intro.erase(Story.StoryArc.PRESENTED_KEY + "tesla")
	s.chapter_finished()
	s.later("tesla")
	var cfg := ConfigFile.new()
	_expect("PÓŹNIEJ round-trips", cfg.parse(w._save_config().encode_to_text()) == OK)
	w.intro.clear()
	w.keep.clear()
	for key: String in cfg.get_section_keys("intro"):
		w.intro[key] = cfg.get_value("intro", key)
	for key: String in (cfg.get_section_keys("keep") if cfg.has_section("keep") else PackedStringArray()):
		w.keep[key] = cfg.get_value("keep", key)
	s._seen = -1
	s.owed_tick(600.0, false, false)
	_expect("PÓŹNIEJ restores manual access only", not s.owes() and act.idle() and Story.StoryArc.presented(w.intro, "tesla"))
	act.offer = true
	_expect("CALL after PÓŹNIEJ rings at the current hour",
			s.callback("tesla") and act.phase == Activity.Phase.RING and jumps == [14.0])
	hud.press(0)
	_expect("ANSWER opens the offer without changing the clock", act.phase == Activity.Phase.OFFER and jumps == [14.0])
	hud.press(0)
	_expect("accepting the offer alone moves the clock", act.phase == Activity.Phase.RUN and jumps == [14.0, 14.0])
	# PR 2 review S2: a RETRY or RESUME CALL keeps its quiet offer and its own refusal hooks (a declined
	# "Dokończymy?" lets the run mark go); only the plain CALL is the player-placed ring.
	act._end(0.0)
	w.intro[Story.StoryArc.STARTED_KEY + "tesla"] = 1
	_expect("CALL on a started chapter opens the quiet offer as an ordinary origin",
			s.callback("tesla") and act.phase == Activity.Phase.OFFER and act.call_origin == Activity.CallOrigin.AUTO)
	act.free()
	s.free()
	hud.free()
	world.free()
	w.free()


## B20-31 (F 2026-12-08: drop a mission, take another, drop it: the dialogues hang and the mission
## can't be picked up again) and Astra hunt A17: the friend's card goes when the car leaves the ring
## or another card covers it, and then nothing of it can start the questline; a run the player dropped
## re-arms on a fresh entry into the ring (a finished one still needs REARM_R: no replay by accident).
func _stale_greeting(world: Node3D, hud: Node) -> void:
	var s := Story.new()
	s.hud = hud
	world.add_child(s)
	await process_frame
	s.setup(world)
	s.set_process(false)
	var car := [Vector3(5, 0, 0), 0.0, false]
	var met := [0]
	var run := FakeRun.new()
	s.vehicle = func() -> Array: return car
	s.clock = func() -> Array: return [12.0, 3]
	s.add({"id": "rave", "pl": "Rave", "en": "Rave", "who": ["Mati", "Mati"], "hello": ["Siema", "Hi"],
			"at": Vector2.ZERO, "busy": run.busy,
			"meet": func() -> bool:
				met[0] += 1
				run.on = true
				return true})
	s.step()
	_expect("stale: Mati walks up", s.talking() and hud.card_is(s))
	car[0] = Vector3(Story.GREET_R + Story.LEAVE_M + 5.0, 0, 0)
	s.step()
	_expect("stale: driving out of the ring takes the card down", not s.talking() and hud.card == "")
	hud.card_pressed.emit(0)
	_expect("stale: a tap after leaving starts nothing", met[0] == 0)
	car[0] = Vector3(5, 0, 0)
	s.step()
	_expect("stale: back into the ring, Mati walks up again", s.talking())
	hud.show_side_card("📞 KTOŚ DZWONI", "x", PackedStringArray(["A", "B"]), Color.WHITE)  # another card over it, nobody's
	s._process(0.1)
	_expect("stale: a card over the greeting withdraws it", not s.talking())
	hud.card_pressed.emit(0)
	_expect("stale: the other card's button does not start the questline", met[0] == 0)
	hud.hide_card()
	car[0] = Vector3(Story.GREET_R + 10.0, 0, 0)
	s.step()
	car[0] = Vector3(5, 0, 0)
	s.step()
	_expect("stale: a fresh entry greets again", s.talking())
	hud.card_pressed.emit(0)
	_expect("stale: WCHODZĘ starts the run", met[0] == 1 and run.on)
	s.step()
	run.end_how = "quit"  # dropped with the ✕ while still by the start
	run.on = false
	s.step()
	_expect("stale: no walk-up right after the drop, inside the ring", not s.talking())
	car[0] = Vector3(Story.GREET_R + 10.0, 0, 0)
	s.step()
	car[0] = Vector3(5, 0, 0)
	s.step()
	_expect("stale: dropped, a fresh entry into the ring offers it again (not 80 m away)", s.talking())
	hud.card_pressed.emit(1)
	s.queue_free()

## Exercise the game's registration for chapter 5 through the story resolver.
func _smola_play(world: Node3D, hud: Fakes.Hud) -> void:
	var m := Main.new()
	var w := Wallet.new()
	w.persistent = false
	m.wallet = w
	m.hud = hud
	m.rave = Smola.new()
	m.add_child(m.rave)
	m.rave.hud = hud
	m.rave.graph = Main.LaneGraph.new({"nodes": [], "scc": [], "edges": [], "ctrl": []}, null)
	m.rave.smola = {"door": {}}
	m.flags.m = m
	m.flags.parse_with(PackedStringArray())
	m._build_stories(world)
	m.stories.start_block = func() -> String: return ""
	var shown := hud.shown
	_expect("a later chapter is blocked through every story action",
			not m.stories.play("smola") and not m.stories.callback("smola") and not m.stories.replay("smola"))
	for id: String in ["tajny", "tesla", "padel", "chairs"]:
		QuestBook.mark_done(w.intro, id)
	_expect("PLAY 5/7 starts Mati's chapter in one tap",
			m.stories.play("smola") and m.rave.began_kind == "smola" and m.rave.busy() and hud.shown == shown)
	m.free()
	w.free()


func _skip_and_replay() -> void:
	var w := Wallet.new()
	w.persistent = false
	w.intro = {"opening_rules": 1, "first_win": Wallet.FIRST_WIN_SKIPPED}
	var s := Story.new()
	s.wallet = w
	var director := Activities.new()
	director.wallet = w
	var world_gates: Array[Array] = []
	director.player_world_block = func(closing: Activity, air_ok: bool) -> String:
		world_gates.append([closing, air_ok])
		return ""
	s.bind_director(director, null, null)
	s.tester_skip = func() -> bool: return true
	var hud := Fakes.Hud.new()
	var act := FakeAct.new()
	act.hud = hud
	act.wallet = w
	act.invites = {"tesla": ["TESŁO", "TESŁO"]}
	s.add({"id": "tesla", "call": act.ring})
	s.add({"id": "padel", "call": func() -> bool: return true})
	act.story_finished = func(id: String) -> void: QuestBook.mark_done(w.intro, id)
	s.hud = hud
	_expect("stale chapter cannot skip", not s.skip_current("tesla", 0))
	_expect("tester can clear a missing opening without an advance",
			s.skip_current("tajny", 0) and not w.intro.has(Opening.ADVANCE_USED) and s.owed == "tesla" and w.zl == 0)
	_expect("an idle skip uses the grounded player gate", world_gates == [[null, false]])
	_expect("a future chapter with a valid CALL remains locked", not s.admitted("padel") and not s.admitted("padel", true) and not s.start("padel"))
	_expect("QUESTS rings the current chapter's call", s.admitted("tesla") and not s.admitted("tesla", true) and s.start("tesla")
			and act.phase == Activity.Phase.RING and s.skip_attempt("tesla") == -1)
	act.set_aside()
	_expect("second skip qualifies on its own",
			s.skip_current("tesla", 0) and s.owed == "padel" and Story.StoryArc.done_count(w.intro, w.jobs) == 0)
	s.later("padel")
	w.keep[Story.StoryArc.MISSED_KEY] = {"id": "padel", "at": 42.0}
	var saved_invite := w.keep.duplicate(true)
	_expect("QUESTS can call a skipped chapter for a replay", not s.admitted("tesla") and s.admitted("tesla", true)
			and s.start("tesla") and act.phase == Activity.Phase.OFFER)
	act.withdraw()
	_expect("explicit replay starts a skipped chapter", s.replay("tesla") and act.replay_run and act.run_story == "tesla")
	act.result = Activity.Result.SILVER
	act.bank_result()
	_expect("the real silver finish upgrades the skip and preserves the successor",
			act.handoff_id().is_empty() and Story.StoryArc.is_done("tesla", w.intro, w.jobs)
			and not Story.StoryArc.is_skipped("tesla", w.intro) and w.keep == saved_invite
			and Story.StoryArc.next_id(w.intro, w.jobs) == "padel")
	act.finish()
	w.keep[Trend.PADEL_GAMES_KEY] = [1, 0, 7]
	w.keep["palety_games"] = [0, 1, 8]
	_expect("only the matching padel checkpoint is retired",
			s.skip_current("padel", 0) and not w.keep.has(Trend.PADEL_GAMES_KEY) and w.keep.has("palety_games"))
	QuestBook.mark_done(w.intro, "chairs")
	QuestBook.mark_done(w.intro, "smola")
	QuestBook.mark_run(w.intro, "meet", true)
	w.set_meet_night(3, 2, 150)
	w.set_meet_rematch(150, false)
	_expect("skipping the interrupted meet retires its checkpoints with its run mark",
			s.skip_current("meet", 0) and w.meet_night().is_empty() and w.meet_rematch().is_empty()
			and not QuestBook.cut_short(w.intro, "meet"))
	act.free()
	s.free()
	hud.free()
	w.free()


## Out of order, the real padel result points back to the opening. PLAY consumes a single
## press even if a checkpoint resumes without entering RING. CALL still uses the phone.
func _padel_first() -> void:
	var world := Node3D.new()
	root.add_child(world)
	var hud := Fakes.Hud.new()
	world.add_child(hud)
	var dlg := Dialogue.new()
	world.add_child(dlg)
	var w := Wallet.new()
	w.persistent = false
	w.intro = {"tajny_no": 2, "tajny_owed": 1}
	var s := Story.new()
	s.wallet = w
	s.hud = hud
	var director := Activities.new()
	director.wallet = w
	s.play_block = director.start_blocker
	s.start_block = func() -> String: return director.busy_tag()
	var car := [Vector3.ZERO, 0.0, false]
	s.vehicle = func() -> Array: return car
	var t := Opening.new()
	world.add_child(t)
	t.wallet = w
	t.hud = hud
	t.on = true
	t.dialogue_node = dlg
	t.setup(world)
	t.set_process(false)
	director.add(t)
	s.bind_opening(t.call_now)
	var padel := Trend.new()
	world.add_child(padel)
	padel.wallet = w
	padel.hud = hud
	padel.setup(world)
	padel.set_process(false)
	director.add(padel)
	s.add({"id": "padel", "call": padel.padel_ring})
	var result := func() -> void:
		padel.phase = Activity.Phase.RUN
		padel.run_story = "padel"
		padel._first_story_run = true
		padel.order = {"kind": "czwarty", "won": 2, "flew": false, "road": 500, "said": "", "said_en": "", "customer": "Kuba", "hurt": "Jan"}
		padel._end_match()
	car[2] = true
	result.call()
	_expect("airborne: the result names the next friend's call", hud.buttons == 1 and "will call" in hud.body_en and not s.start("tajny"))
	hud.press(0)
	car[2] = false
	result.call()
	_expect("only the closing result may be ignored", not s.start("tajny") and not s.play("tajny") and t.idle())
	_expect("padel before the opening offers PLAY 1/7", hud.buttons == 3 and "PLAY 1/7" in hud.button_words[0] and "ALL QUESTS" in hud.button_words[2])
	hud.press(0)
	car[2] = true
	await process_frame
	_expect("a blocked deferred tap explains QUESTS", t.idle() and not hud.toasts_en.is_empty() and "QUESTS" in hud.toasts_en.back())
	car[2] = false
	result.call()
	var before := w.zl
	var shown := hud.shown
	hud.press(0)
	hud.press(0)
	await process_frame
	# F 2026-12-20 playtest: PLAY no longer drops straight into the chapter; the friend's call card comes
	# first (one card, the chapter's words), and its TAKE starts the run once.
	_expect("PLAY opens the friend's call card once, nothing started yet",
			t.phase == Activity.Phase.OFFER and t.visits == 0 and hud.shown == shown + 1)
	hud.press(0)
	hud.press(0)
	await process_frame
	shown = hud.shown
	_expect("the call's TAKE starts Tajny once without a second card or advance",
			t.visits == 1 and t.busy() and w.zl == before + Opening.ADVANCE and hud.shown == shown and not s.play("tajny"))
	t.drop(false)
	t.resume_due = true
	_expect("a saved checkpoint resumes exactly once with no new advance",
			s.play("tajny") and t.visits == 2 and not t.resume_due and w.zl == before + Opening.ADVANCE and hud.shown == shown)
	t.drop(false)
	var main := Main.new()
	main.stories = s
	main.wallet = w
	main.quest_pin = {"id": "test", "at": Vector2(40, 20)}
	main._on_quest_picked({"id": "tajny", "story": "tajny", "action": "story"})
	_expect("QUESTS opens the abandoned checkpoint offer once and clears the pin",
			main.quest_pin.is_empty() and t.phase == Activity.Phase.OFFER and not s.start("tajny") and hud.shown == shown + 1)
	main.free()
	hud.press(1)
	_expect("a missing chapter has a visible fallback", "will call" in padel.handoff_offer("boat")["line"][1])
	s.tester_skip = func() -> bool: return true
	var after_advance := w.zl
	_expect("skip retires the paid opening checkpoint", s.skip_current("tajny", 0) and w.zl == after_advance
			and not w.intro.has(Opening.STAGE_KEY) and not w.keep.has(Opening.KEEP))
	_expect("replay starts a fresh order without another advance", s.replay("tajny") and t.saved == Opening.Saved.TAKEN
			and w.zl == after_advance and not w.intro.has(Opening.STAGE_KEY))
	t.stage = Opening.Stage.PAYOFF
	t.result = Activity.Result.GOLD
	t.won = true
	t._window_done({})
	_expect("an earned Tajny replay pays and unlocks the sticker once",
			w.zl == after_advance + Opening.PAY and w.keep.has(Opening.KEEP) and t.idle()
			and not Story.StoryArc.is_skipped("tajny", w.intro) and Story.StoryArc.is_gold("tajny", w.intro))
	_expect("an earned Tajny replay can improve its medal without another advance", s.replay("tajny"))
	t.stage = Opening.Stage.PAYOFF
	t.result = Activity.Result.SILVER
	t._window_done({})
	_expect("a repeat Tajny replay retains gold and pays no first-time reward",
			w.zl == after_advance + Opening.PAY and Story.StoryArc.is_gold("tajny", w.intro))
	world.free()
	w.free()
	s.free()


func _airborne_calls(s: Story, w: Wallet) -> void:
	var flying := [true]
	s.vehicle = func() -> Array: return [Vector3.ZERO, 0.0, flying[0]]
	var director := Activities.new()
	director.wallet = w
	director.story_owed = s.owes
	director.caller_admitted = s.caller_admitted
	var friend := Activity.new()
	friend.flown = true
	friend.early_call = true
	friend._waited = friend._session
	var rescue := Activity.new()
	rescue.pill_call = true
	rescue.flown = true
	director.add(friend)
	director.add(rescue)
	_expect("owed in the air: the flown friend waits and 112 can still take its turn",
			not s.owes() and s.tesla_waits() and not director.automatic_admitted(friend) and director.my_turn(rescue))
	flying[0] = false
	_expect("on the ground the flown friend passes the air gate", director.automatic_admitted(friend))
	flying[0] = true
	w.intro[Story.StoryArc.PRESENTED_KEY + "tesla"] = 1
	_expect("an exposed TESŁO is still unstarted", not director.automatic_admitted(friend))
	w.intro[Story.StoryArc.STARTED_KEY + "tesla"] = 1
	_expect("an attempted TESŁO releases the friends", director.automatic_admitted(friend))
	w.intro.erase(Story.StoryArc.PRESENTED_KEY + "tesla")
	w.intro.erase(Story.StoryArc.STARTED_KEY + "tesla")
	s.vehicle = Callable()
	friend.free()
	rescue.free()
