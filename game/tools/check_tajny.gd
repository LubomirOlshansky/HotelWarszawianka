extends SceneTree
## The Tajny klient opening's rules without the map (tajny_klient.gd, F 2026-11-26):
##   - Kebabulo's grade: 6.0-9.8 from the dish, the heat, the bumps and the stand's pour; 11 only for
##     the perfect run (the XXL, hot, no bump, for himself, the sauce just right); the camera's VIP
##     kebab and a dry or spilt pour cost tenths; the roast names what cost the most;
##   - the grade's text ("9,4 / 10", "11 / 10");
##   - when it is due: a fresh save and one where it was taken, never once done, never on a save
##     with a job in it; due exactly while STORY shows chapter 1 open (money alone is not play);
##   - KEBAB U KEMALA's line: nobody before the MLASK, the long line after it, short in the small hours;
##   - every line the mission asks for is in dialogue.json's "tajny_klient" group, both languages,
##     and F's three phrases are there; the shop is in the storefronts' tables;
##   - the times are in pacing.json "tajny";
##   - the 2D stand gives the city back on every way out: WYJDŹ (`_stand_done`, in a run or not) and
##     the run's end (`_ended`: the ✕, a drop, the clock); held, the city is off and the car stopped;
##   - the livestream's verdict and the MLASK's caption say F's three phrases;
##   - SZYBA (kemal_window_ui.gd, the payoff): what it is handed (who won, the lines, the receipt's
##     rows, the badges, the leak only for a taken bribe), and every way out gives the city back
##     (its end, out of a run, the run's end);
##   - the race back's start: the countdown's close shot (CLOSE_VIEW of the view, centred between the
##     two cars), its ease back out after START, the usual view outside the race; the grid holds the
##     car parked (a held brake at a standstill reverses); Kebabulo's race lines and the chat's are
##     in dialogue.json.
##   - PT-73: the live driving objective leads QUESTS and NEXT, and the Palm toast can be retired.
##   - F 2026-12-03 (closed the app mid-mission: no mission, no phone, Wiktor's cinema call first): a
##     save left mid-chapter resumes by itself at the first free moment of the next launch, parked or
##     not, no call; until then it holds every other caller; the 50 zł advance is paid once per save.
##   - Astra critique 2026-12-04 (#2, #3, #4, #13): a save owes the opening from its first launch, so
##     money earned before Kebabulo is answered never loses it (and STORY never counts it done); the
##     payoff's pay and DONE are one save before CO DALEJ waits (a close there neither replays nor pays
##     twice); a tasted or raced run resumes at its checkpoint, not at the Palm; the bribe's choice is
##     saved with its money.
##   - P08 (2026-12-12, shorter stops): the stop at Kemal's opens the stand once with no card first;
##     the tasting's RECENZJA card carries the race call and TASTED is saved before the grid (a skipped
##     tasting gets Kebabulo's briefing card); a restore from BOUGHT, TASTED or RACED never spends or
##     pays the advance again; the bribe changes the verdict and the receipt; the race names the church
##     then Kemal, a missed church points back, behind says silver still sticks, only the player's own
##     finish gives the result; CO DALEJ names Bartek only when his chapter is next; the words a player
##     reads from yes to PARAGON stay under the count before P08 (READ_BEFORE, both languages).
##   godot --headless --path game --script res://tools/check_tajny.gd -- --nosave

const Activity := preload("res://scripts/activity.gd")
const Tajny := preload("res://scripts/tajny_klient.gd")
const CrashScenes := preload("res://scripts/crash_scenes.gd")
const Wallet := preload("res://scripts/wallet.gd")
const First10 := preload("res://scripts/first10.gd")
const Crowds := preload("res://scripts/crowds.gd")
const Storefronts := preload("res://scripts/storefronts.gd")
const StandUi := preload("res://scripts/kebab_stand_ui.gd")
const WindowUi := preload("res://scripts/kemal_window_ui.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
const Main := preload("res://scripts/main.gd")
const FullMap := preload("res://scripts/full_map.gd")
const Stories := preload("res://scripts/story_quests.gd")
const RETRY_KEY := "qrering_tajny"
const StoryArc := preload("res://scripts/story_arc.gd")
const Activities := preload("res://scripts/activities.gd")
const Traffic := preload("res://scripts/traffic.gd")
const PlayStats := preload("res://scripts/play_stats.gd")
const Fakes := preload("res://tools/fakes.gd")
const Hud := preload("res://scripts/hud.gd")
const Lang := preload("res://scripts/lang.gd")
const Car := preload("res://scripts/car.gd")
const Jobs := preload("res://scripts/jobs.gd")
const BoarRush := preload("res://scripts/boar_rush.gd")
const MapTrack := preload("res://scripts/map_track.gd")
const Messages := preload("res://scripts/messages.gd")

## The words on the opening's plain path before P08 (2026-12-12, counted by `_reading`'s rule over its
## list then: the WEJDŹ card, the race-call card after the livestream, the longer greeting and race
## lines). The path now must read fewer in each language.
const READ_BEFORE := {"pl": 400, "en": 497}
## The text on the original path from I'M IN to PARAGON (the bribe screenshotted, home by air).
## Optional voice-panel asides are checked for fit in _travel_lines.
const READ_PATH := [
	["tajny_klient", "offer_title"], ["tajny_klient", "offer_body_heli"], ["tajny_klient", "btn_in"], ["tajny_klient", "advance"],
	["tajny_klient", "st_shop"], ["tajny_klient", "way_quiet"], ["tajny_klient", "way_sauce"],
	["kebab_stand", "street"], ["kebab_stand", "kemal_hello"], ["kebab_stand", "hello_note"], ["kebab_stand", "kemal_menu"], ["kebab_stand", "dish_0"],
	["kebab_stand", "dish_1"], ["kebab_stand", "dish_2"], ["kebab_stand", "dish_3"],
	["kebab_stand", "kemal_sauce"], ["kebab_stand", "sauce_0"], ["kebab_stand", "sauce_1"], ["kebab_stand", "sauce_2"],
	["kebab_stand", "kemal_who"], ["kebab_stand", "who_0"], ["kebab_stand", "who_1"], ["kebab_stand", "kemal_build"],
	["kebab_stand", "kemal_pour"], ["kebab_stand", "btn_pour"],
	["kebab_stand", "pour_hint"], ["kebab_stand", "kemal_pour_good"], ["kebab_stand", "kemal_pay"], ["kebab_stand", "kemal_paid"],
	["kebab_stand", "btn_leave"],
	["tajny_klient", "to_palm"], ["tajny_klient", "st_palm"], ["tajny_klient", "bribe_title"], ["tajny_klient", "bribe_body"],
	["tajny_klient", "btn_take"], ["tajny_klient", "btn_show"], ["tajny_klient", "bribe_shown"],
	["tajny_klient", "palm_hello"], ["tajny_klient", "mlask_caption"], ["tajny_klient", "bun"], ["tajny_klient", "berlin"],
	["tajny_klient", "dzemini_roast"], ["palm_tasting", "drumroll"], ["tajny_klient", "roast_fine"], ["palm_tasting", "fan_ask"],
	["palm_tasting", "fan_sub"], ["palm_tasting", "fan_reply"], ["palm_tasting", "card_title"], ["palm_tasting", "place"],
	["palm_tasting", "card_order"], ["palm_tasting", "card_grade"], ["tajny_klient", "fly_card"], ["tajny_klient", "btn_home"],
	["tajny_klient", "fly_steer"], ["tajny_klient", "st_fly"], ["tajny_klient", "fly_park"], ["tajny_klient", "fly_towers"],
	["tajny_klient", "fly_down"], ["tajny_klient", "fly_home"], ["tajny_klient", "home_won"], ["tajny_klient", "kemal_cry"], ["tajny_klient", "result_title"], ["tajny_klient", "badge_gold"],
	["tajny_klient", "radio"], ["tajny_klient", "next_title"], ["tajny_klient", "next_body"], ["tajny_klient", "btn_play"],
	["tajny_klient", "heli_next_body"], ["tajny_klient", "heli_next_free"],
	["tajny_klient", "btn_drive"],
]

var problems: Array[String] = []
var checks := 0


## The opening with its run's start counted instead of played (no map, no HUD).
class ResumeProbe extends "res://scripts/tajny_klient.gd":
	var started := 0

	func start() -> void:
		started += 1
		phase = Phase.RUN


## P08: the stand's opening, the run's legs and the race start counted instead of played.
class StopProbe extends "res://scripts/tajny_klient.gd":
	var stands := 0
	var legs: Array[String] = []
	var cp_at_grid := -1
	var palm_kerb := {}
	var travel_say := Callable()

	func _travel_say(key: String, anchor: Node3D, must := false) -> bool:
		return bool(travel_say.call(key)) if travel_say.is_valid() else super(key, anchor, must)

	func _open_stand() -> void:
		stands += 1
		step = "stand"

	func _to_shop() -> void:
		legs.append("shop")

	func _to_palm(resumed: bool) -> void:
		legs.append("palm_resumed" if resumed else "palm")
		if not palm_kerb.is_empty():
			super._to_palm(resumed)

	func _find_palm_kerb() -> Dictionary:
		return palm_kerb

	func _taste() -> void:
		legs.append("taste")

	func _payoff(player_first: bool) -> void:
		legs.append("payoff_%s" % player_first)

	func _start_race() -> void:
		cp_at_grid = int(wallet.intro.get(CP_KEY, -1)) if wallet != null else -1
		legs.append("grid")


class FakeWallet extends Node:
	var intro := {}
	var zl := 0
	var ladder := {}
	var jobs := {}

	func jobs_done() -> int:
		return jobs.size()


## Capture each write at the real wallet's save boundary.
class SaveWallet extends Wallet:
	var saved: Array = []
	var written_config := ""

	func _write_config(cfg: ConfigFile) -> void:
		written_config = cfg.encode_to_text()
		saved.append({"intro": intro.duplicate(), "zl": zl, "keep": keep.duplicate()})


func _initialize() -> void:
	_grades()
	_due()
	_owed()
	_resume()
	_settlement()
	_queue()
	_words()
	_tables()
	_check_failed_order()
	_stand_exits()
	_window_exits()
	await process_frame  # The pixel tasting needs its viewport before opening.
	_replay_offer()
	_palm_exits()
	await _first_call()
	_checkpoint_callback()
	_invitation_restart()
	_retry_restart()
	await _helicopter_promise()
	_way_home()
	_receipt_job()
	_overlapping_choice_input()
	_delivery_choice()
	_next_expires()
	_restored_boar_offer()
	_drive_treat_reload()
	_palm_heat()
	_quit_palm_treat()
	_travel_lines()
	_dare()
	await _dare_contacts()
	_malformed_invitation()
	_race_start()
	_quest_text()
	_stops()
	_race_words()
	_reading()
	for problem: String in problems:
		print("FAIL: " + problem)
	print("check_tajny: %s" % ("OK (%d checks)" % checks if problems.is_empty() else "%d problems" % problems.size()))
	quit(0 if problems.is_empty() else 1)


## A repeat customer brings the same job, with no promise of a second advance.
func _replay_offer() -> void:
	var w := SaveWallet.new()
	First10.prepare_career(w)
	var hud := Fakes.Hud.new()
	var dlg := Dialogue.new()
	root.add_child(hud)
	root.add_child(dlg)
	var t := _opening_install(w, hud, dlg, StopProbe.new())
	for line: String in t._offer_card()["body"]:
		_expect("50" in line and "BLIP" in line, "M15-04 the first offer shows the advance in both languages")
	Tajny.settle(w.intro, true)
	t.intent = "replay"
	t.replay_run = true
	for line: String in t._offer_card()["body"]:
		_expect("50" not in line and "BLIP" not in line, "M15-04 the replay offer does not promise another advance")
	var before := w.zl
	t.start()
	_expect(t.phase == Tajny.Phase.RUN and w.zl == before, "M15-04 accepting a replay keeps the wallet balance")
	t.free()
	dlg.free()
	hud.free()
	w.free()


func _expect(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		problems.append(what)


func _grades() -> void:
	var perfect := Tajny.grade_of(3, 0.1, 0, false)
	_expect(perfect == 11.0, "the perfect run (XXL, hot, no bump, for himself) is 11, got %.1f" % perfect)
	_expect(Tajny.grade_of(3, 0.1, 0, true) < 11.0, "the VIP kebab for the camera is never 11")
	_expect(Tajny.grade_of(3, 0.1, 1, false) < 11.0, "one bump spoils the 11")
	_expect(Tajny.grade_of(2, 0.1, 0, false) < 11.0, "only the XXL can be 11")
	_expect(Tajny.grade_of(3, 0.1, 0, false, "dry") < 11.0, "a dry pour spoils the 11")
	_expect(Tajny.grade_of(3, 0.1, 0, false, "jacket") < 11.0, "sauce on the jacket spoils the 11")
	for d in 4:
		for cool: float in [0.0, 0.3, 0.6, 1.0, 2.0]:
			for b in [0, 1, 3, 9]:
				for c: bool in [false, true]:
					for po: String in Tajny.POURS:
						var g := Tajny.grade_of(d, cool, b, c, po)
						if g >= 11.0:
							continue
						_expect(g >= 6.0 and g <= 9.8, "grade %.1f out of 6.0-9.8 (dish %d, cool %.1f, bumps %d, cam %s, pour %s)" % [g, d, cool, b, c, po])
	_expect(Tajny.grade_of(1, 0.2, 0, false) > Tajny.grade_of(1, 0.2, 0, false, "dry"), "a dry pour costs tenths")
	_expect(Tajny.grade_of(1, 0.2, 0, false) > Tajny.grade_of(1, 0.2, 0, false, "jacket"), "sauce on the jacket costs tenths")
	_expect(Tajny.roast_of(0.2, 0, false, 8.5, "dry") == "dry", "a dry pour is roasted")
	_expect(Tajny.roast_of(0.2, 0, false, 8.5, "jacket") == "jacket", "the jacket is roasted")
	_expect(Tajny.grade_of(0, 0.0, 0, false) > Tajny.grade_of(0, 1.0, 0, false), "a warm kebab grades higher than a cold one")
	_expect(Tajny.grade_of(1, 0.2, 0, false) > Tajny.grade_of(1, 0.2, 3, false), "bumps cost tenths")
	_expect(Tajny.grade_of(1, 0.2, 0, false) > Tajny.grade_of(1, 0.2, 0, true), "the camera's VIP kebab costs tenths")
	_expect(Tajny.roast_of(0.1, 0, false, 11.0) == "perfect", "11 is the perfect roast")
	_expect(Tajny.roast_of(0.1, 3, false, 8.5) == "bumps", "bumps are roasted first")
	_expect(Tajny.roast_of(0.9, 0, false, 8.5) == "cold", "a cold kebab is roasted")
	_expect(Tajny.roast_of(0.2, 0, true, 8.5) == "cam", "the VIP kebab is roasted")
	_expect(Tajny.roast_of(0.2, 0, false, 9.1) == "fine", "a good run gets the fine roast")
	_expect(Tajny.grade_text(9.4) == "9,4 / 10", "9.4 reads \"9,4 / 10\", got \"%s\"" % Tajny.grade_text(9.4))
	_expect(Tajny.grade_text(11.0) == "11 / 10", "11 reads \"11 / 10\"")
	# CO DALEJ names the story's next chapter (F 2026-12-03: it listed three side quests, chapter 2 is Bartek's since 2026-12-10).
	var body := ["R %d/%d %s %s", "C %d/%d %s %s"]
	var nb := Tajny.next_body(body, ["F", "F"], {"tajny": 3}, {})
	_expect(nb[0] == "R 2/7 Stanęło TESŁO Bartek" and nb[1] == "C 2/7 The dead TESŁO Bartek", "CO DALEJ names chapter 2 and Bartek (F 2026-12-10: the heli before padel), got %s" % [nb])
	nb = Tajny.next_body(body, ["F", "F"], {"tajny": 3, "qdone_tesla": 1}, {})
	_expect(nb[0].begins_with("R 3/7 Padel na Desce Kuba"), "TESŁO done on an old save: CO DALEJ names chapter 3, got %s" % [nb])
	var all := {"tajny": 3}
	for id in ["padel", "tesla", "chairs", "meet", "smola", "boat"]:
		all["qdone_" + id] = 1
	_expect(Tajny.next_body(body, ["F", "F"], all, {})[0] == "F", "every chapter done: the free words")
	# First 10 minutes row 6: CO DALEJ's first button plays chapter 2 in one tap; QUESTS with none next.
	var nbt := Tajny.next_button(StoryArc.next_id({"tajny": 3}, {}), ["GRAJ %d/%d", "PLAY %d/%d"], "Q|Q")
	_expect(nbt == "GRAJ 2/7|PLAY 2/7", "CO DALEJ's button plays chapter 2, got %s" % nbt)
	_expect(Tajny.next_button("", ["GRAJ %d/%d", "PLAY %d/%d"], "Q|Q") == "Q|Q", "no chapter next: the QUESTS button")


func _due() -> void:
	var w := FakeWallet.new()
	_expect(Tajny.is_due(w), "a fresh save gets the opening")
	w.zl = 40
	w.ladder["halina"] = 1
	_expect(Tajny.is_due(w), "a save with money or a rival raced but no job still gets it (S1-4)")
	_expect(Tajny.is_due(w) == not StoryArc.is_done("tajny", w.intro, w.jobs), "due exactly while STORY shows chapter 1 open")
	w.jobs["kebab"] = 1
	_expect(not Tajny.is_due(w) and StoryArc.is_done("tajny", w.intro, w.jobs), "a save with a job and nothing taken does not, and STORY counts it done")
	w.jobs.clear()
	w.intro[Tajny.STAGE_KEY] = Tajny.Saved.BOUGHT
	_expect(Tajny.is_due(w), "a save where it was taken goes on with it")
	w.intro[Tajny.STAGE_KEY] = Tajny.Saved.DONE
	_expect(not Tajny.is_due(w), "never again once done")
	var w2 := FakeWallet.new()
	w2.intro["done"] = 1
	_expect(not Tajny.is_due(w2), "a save whose guide is done does not get it")
	_expect(not Tajny.is_due(null), "no wallet, no opening")
	# Story PR 2: the other callers wait until Kebabulo is answered once.
	var w3 := FakeWallet.new()
	_expect(not Tajny.answered_once(w3), "a fresh save: not answered yet, the others wait")
	# Build 20 plan v3 T1 (F's call 2): one "not now" is an answer; the others call (2 in 3 who said no quit in 5 min).
	w3.intro[Tajny.NO_KEY] = 1
	_expect(Tajny.answered_once(w3), "one \"not now\" frees the others")
	_expect(Tajny.NO_FREE == 1, "NO_FREE is one answer: %d" % Tajny.NO_FREE)
	w3.intro.erase(Tajny.NO_KEY)
	w3.intro[Tajny.STAGE_KEY] = Tajny.Saved.TAKEN
	_expect(Tajny.answered_once(w3), "taken: answered")
	_expect(Tajny.answered_once(w2) and Tajny.answered_once(null), "an older save (not due) or no wallet holds nobody")
	_expect(Tajny.holding(false, 30.0) and not Tajny.holding(true, 30.0), "the hold holds until answered")
	_expect(not Tajny.holding(false, Tajny.HOLD_MAX + 1.0), "and never past HOLD_MAX s of play (never rang: always flying, racing)")
	w3.free()
	w.free()
	w2.free()


func _resume() -> void:
	_expect(not Tajny.resumes(Tajny.Saved.NONE) and not Tajny.resumes(Tajny.Saved.DONE), "nothing to resume before the yes or after the end")
	_expect(Tajny.resumes(Tajny.Saved.TAKEN) and Tajny.resumes(Tajny.Saved.BOUGHT), "taken or bought: the next launch resumes it")
	_expect(Tajny.pays_advance(Tajny.Saved.NONE), "the first yes pays the advance")
	_expect(not Tajny.pays_advance(Tajny.Saved.TAKEN) and not Tajny.pays_advance(Tajny.Saved.BOUGHT), "a resume or a yes after the ✕ pays nothing again")
	# The launch after a closed app: taken last session (answered), the mission due, nothing on yet.
	var w := FakeWallet.new()
	w.intro[Tajny.STAGE_KEY] = Tajny.Saved.TAKEN
	var t := ResumeProbe.new()
	t.wallet = w
	t.on = true
	t.saved = Tajny.Saved.TAKEN
	t.active = t.on and Tajny.is_due(w)
	t.resume_due = t.active and Tajny.resumes(t.saved)
	_expect(Tajny.answered_once(w) and t.holds_opening(), "a mission left mid-way holds every other caller until it resumes (Wiktor's cinema call rang first)")
	var free := [false]
	t.free_now = func() -> bool: return free[0]
	t.vehicle = func() -> Array: return [Vector3.ZERO, 0.0, false]  # parked: no driving needed
	for i in 20:
		t._played += 0.5
		t._idle_tick(0.5)
	_expect(t.started == 0 and t.resume_due, "not while the player is not free (the title, the loading, a card)")
	free[0] = true
	for i in 3:
		t._played += 0.5
		t._idle_tick(0.5)
	_expect(t.started == 0, "the city settles first (RESUME_SETTLE)")
	for i in 3:
		t._played += 0.5
		t._idle_tick(0.5)
	_expect(t.started == 1 and not t.resume_due and t.phase == Tajny.Phase.RUN, "then it resumes by itself, parked, with no call (started %d)" % t.started)
	_expect(not t.holds_opening(), "resumed: the hold lets go")
	t.free()
	w.free()


func _queue() -> void:
	for h: float in [0.0, 9.0, 14.0, 20.0, 23.5]:
		_expect(int(Crowds.kemal_queue(h, false)[0]) == 0, "nobody at Kemal's before the MLASK (%.1f h)" % h)
	_expect(int(Crowds.kemal_queue(13.0, true)[0]) == Crowds.KEMAL_MAX, "the long line by day after the MLASK")
	_expect(int(Crowds.kemal_queue(4.0, true)[0]) == Crowds.KEMAL_NIGHT, "a short line in the small hours")
	_expect(str(Crowds.kemal_queue(13.0, true)[1]) == "kemal", "the line's tag is \"kemal\"")


func _words() -> void:
	var f := FileAccess.open("res://data/dialogue.json", FileAccess.READ)
	var data: Dictionary = JSON.parse_string(f.get_as_text())
	var group: Array = data.get(Tajny.WORDS, [])
	var tags := {}
	var all := ""
	for l: Array in group:
		_expect(l.size() >= 3 and str(l[0]) != "" and str(l[1]) != "", "a line in both languages: %s" % str(l))
		if l.size() >= 3:
			tags[str((l[2] as Dictionary).get("only", ""))] = true
		all += str(l[0]) + "\n"
	for t: String in ["race_say_go", "race_ahead", "race_passed", "race_near", "race_bump", "race_home", "race_chat"]:
		_expect(tags.has(t), "dialogue.json \"%s\" has no race line \"%s\" (said by name)" % [Tajny.WORDS, t])
	# The tags the script asks for by name.
	var src := FileAccess.get_file_as_string("res://scripts/tajny_klient.gd")
	var re := RegEx.new()
	re.compile("(?:\\bw|_b|_chapter_words)\\(\"([a-z_0-9]+)\"\\)")
	var asked := 0
	for m in re.search_all(src):
		asked += 1
		_expect(tags.has(m.get_string(1)), "dialogue.json \"%s\" has no line \"%s\"" % [Tajny.WORDS, m.get_string(1)])
	for t: String in ["way_dare", "dare_knock", "dare_won", "dare_count"]:
		_expect(tags.has(t), "dialogue.json \"%s\" has no line \"%s\" (his dare)" % [Tajny.WORDS, t])
	for t: String in ["roast_perfect", "roast_bumps", "roast_cold", "roast_dry", "roast_jacket", "roast_cam", "roast_fine"]:
		_expect(tags.has(t), "dialogue.json \"%s\" has no line \"%s\" (built by name)" % [Tajny.WORDS, t])
	_expect(asked >= 25, "the script's lines were found (%d)" % asked)
	# 13 Dec: the way-to-Kemal objective says the action the ring wants (stop in it), not banter
	for l: Array in group:
		if l.size() >= 3 and str((l[2] as Dictionary).get("only", "")) == "st_shop":
			_expect(str(l[0]).contains("kręgu") and str(l[1]).contains("ring"), "st_shop says to stop in Kemal's ring: %s" % str(l))
	for phrase: String in ["Ale dobry", "nie za sucha", "z Berlina"]:
		_expect(all.contains(phrase), "F's phrase \"%s\" is in the mission" % phrase)
	_expect(not all.to_upper().contains("MUALA"), "never the trademark word")
	var kemal := 0
	for l: Array in data.get("viral", []):
		if l.size() >= 3 and str((l[2] as Dictionary).get("only", "")) == "kemal":
			kemal += 1
	_expect(kemal >= 3, "the queue at Kemal's has its own lines (viral \"kemal\": %d)" % kemal)


func _tables() -> void:
	_expect(Storefronts.HYPE.has(Crowds.KEMAL_ID), "KEBAB U KEMALA has its place (Storefronts.HYPE)")
	_expect(Storefronts.VENUES.has(Crowds.KEMAL_ID), "KEBAB U KEMALA has its sign (Storefronts.VENUES)")
	var pacing: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/pacing.json"))
	var p: Dictionary = pacing.get("tajny", {})
	for k: String in ["call_at", "after_win", "ring_life", "warm", "bribe_at", "bribe_life", "banner"]:
		_expect(p.has(k), "pacing.json \"tajny\" has %s" % k)
	var story: Dictionary = pacing.get("story", {})
	_expect(story.get("rering") == 90 and story.get("rering_max") == 2 and story.get("rering_chapters") == ["tajny"],
			"story pacing gives Kebabulo two re-rings at 90 eligible seconds")
	_expect(float(p.get("bribe_at", 0)) < float(p.get("warm", 0)), "the bribe comes while the kebab is warm")


## Every way out of the stand gives the city back (GameCtx.city_drawn), as the pub's pong does.
func _check_failed_order() -> void:
	var shop := Fakes.ShopWrite.new("kemal", 50)
	var t := StopProbe.new()
	var view := StandUi.new()
	root.add_child(view)
	view.wire(null, shop.wallet, false, false)
	view.pay_order = t._commit_stand_order
	view.finished.connect(t._stand_done)
	view.open("kemal", true)
	view.stand.dish = 2
	view.stand.pour = "good"
	var price: int = view.stand.price()
	t.wallet = shop.wallet
	t.phase = Tajny.Phase.RUN
	t.stage = Tajny.Stage.COUNTER
	t.saved = Tajny.Saved.TAKEN
	shop.wallet.intro[Tajny.STAGE_KEY] = Tajny.Saved.TAKEN
	shop.block()
	view.stand._go(view.Stand.Phase.PAY)
	view._react()
	view._process(2.0)
	_expect(shop.failed() and shop.wallet.zl == 50 and t.saved == Tajny.Saved.TAKEN and t.legs.is_empty()
			and view.inside and view.stand.phase == view.Stand.Phase.PAY and view._payment_pending()
			and shop.wallet.intro == {Tajny.STAGE_KEY: Tajny.Saved.TAKEN},
			"failed Kemal order keeps the advance and checkpoint at the counter")
	shop.unblock()
	view._choose(0)
	view._process(2.0)
	_expect(t.saved == Tajny.Saved.BOUGHT and t.cp == Tajny.Cp.BOUGHT, "a paid order is BOUGHT before WYJDŹ: a drop keeps it")
	view._leave()
	view._process(2.0)
	_expect(shop.committed(50 - price, -price) and t.legs == ["palm"] and not view.inside
			and shop.receipt.get_value("intro", Tajny.STAGE_KEY, 0) == Tajny.Saved.BOUGHT
			and shop.receipt.get_value("intro", Tajny.DISH_KEY, 0) == 2, "Kemal retry saves one order with its price")
	view.free()
	t.free()
	shop.close()


func _stand_exits() -> void:
	var drawn: Array[bool] = []
	var car := Node3D.new()
	root.add_child(car)
	for way: String in ["leave", "leave_out_of_run", "ended"]:
		var t := Tajny.new()
		root.add_child(t)
		t._city_drawn = func(on: bool) -> void: drawn.append(on)
		t.car = car
		t._stand_ui = StandUi.new()
		root.add_child(t._stand_ui)
		t._stand_ui.open("kemal", true)
		t._hold_world(true)
		_expect(drawn.back() == false and car.process_mode == Node.PROCESS_MODE_DISABLED, "%s: the stand holds the city off and the car still" % way)
		match way:
			"leave":
				# WYJDŹ in a run (the order's own way on, to the Palm, is the play-through's: tajny-run)
				t.phase = t.Phase.RUN
				t.stage = Tajny.Stage.TASTE
				t._stand_done({"dish": 0, "sauce": 0, "cam": false, "pour": "good", "price": 0})
			"leave_out_of_run":
				t._stand_done({})
			"ended":
				t._ended()
		_expect(drawn.back() == true, "%s: the city is drawn again" % way)
		_expect(car.process_mode == Node.PROCESS_MODE_INHERIT, "%s: the car moves again" % way)
		if way == "ended":
			_expect(not t._stand_ui.inside, "ended: the stand is taken down")
		t._stand_ui.queue_free()
		t.queue_free()
	car.queue_free()


## The livestream at the Palm: what it is handed, and every way out brings the city and the car back.
func _palm_exits() -> void:
	var dlg := Dialogue.new()
	root.add_child(dlg)
	if dlg.lines.is_empty():
		dlg._ready()  # _initialize runs before the tree's ready
	var t0 := Tajny.new()
	t0.dialogue_node = dlg
	t0.dish = 3
	t0.cam = false
	t0.bribe = 2
	t0.grade = Tajny.grade_of(3, 0.1, 0, false, "good")
	var spec := t0.tasting_spec()
	var v: Array = spec["verdict"]
	_expect(v.size() == 3, "the verdict: the bun, Berlin and DŻEMINI (%d lines; the bite is the MLASK's caption)" % v.size())
	var said := str((spec.get("caption", ["", ""]) as Array)[0]) + " "
	_expect(said.to_lower().contains("ale dobry"), "the MLASK's caption is F's \"…ale dobry\": %s" % said)
	for l: Array in v:
		said += str(l[0]) + " "
	said = said.replace("ALE DOBRY", "Ale dobry")
	for phrase: String in ["Ale dobry", "nie za sucha", "z Berlina"]:
		_expect(said.contains(phrase), "the livestream says F's \"%s\"" % phrase)
	_expect(str(spec["grade_label"]) == "11 / 10" and str((spec["roast"] as Array)[0]).contains("Jedenaście"), "a perfect run is 11/10 with its roast: %s" % spec["grade_label"])
	t0.free()
	var drawn: Array[bool] = []
	var car := Node3D.new()
	root.add_child(car)
	for way: String in ["done_out_of_run", "ended"]:
		var t := Tajny.new()
		root.add_child(t)
		t.dialogue_node = dlg
		t._city_drawn = func(on: bool) -> void: drawn.append(on)
		t.car = car
		if way == "ended":
			t.tasting2 = func() -> bool: return false
		t._open_palm(t.tasting_spec())
		_expect(t._palm_ui.get_script().resource_path == (Tajny.PALM_UI if way == "ended" else Tajny.PALM_UI2),
				"the mission uses Palm 2.0 unless DEV switches it off")
		_expect(drawn.back() == false and car.process_mode == Node.PROCESS_MODE_DISABLED, "palm %s: the city off and the car still" % way)
		match way:
			"done_out_of_run":
				t._palm_done({})
			"ended":
				t._ended()
		_expect(drawn.back() == true, "palm %s: the city is drawn again" % way)
		_expect(car.process_mode == Node.PROCESS_MODE_INHERIT, "palm %s: the car moves again" % way)
		if way == "ended":
			_expect(not t._palm_ui.inside, "palm ended: the livestream is taken down")
		t._palm_ui.queue_free()
		t.queue_free()
	car.queue_free()
	dlg.queue_free()


## SZYBA, the payoff at Kemal's window: what it is handed, and every way out brings the city back.
func _window_exits() -> void:
	var dlg := Dialogue.new()
	root.add_child(dlg)
	if dlg.lines.is_empty():
		dlg._ready()
	var t0 := Tajny.new()
	t0.dialogue_node = dlg
	t0.dish = 3
	t0.sauce = 0
	t0.grade = 9.4
	t0.won = true
	t0._came = "race"
	t0.bribe = 2
	var spec := t0.window_spec()
	_expect(bool(spec["won"]) and str((spec["line"] as Array)[0]).contains("Porsza"), "SZYBA: the player won, Kebabulo's race line: %s" % str(spec["line"]))
	_expect(str((spec["title"] as Array)[0]) == "PARAGON", "SZYBA: the receipt is PARAGON")
	_expect(str(spec["grade"]) == "9,4 / 10" and int(spec["pay"]) == Tajny.PAY and int(spec["respect"]) == Tajny.RESPECT, "SZYBA: the receipt's grade, pay and respect")
	_expect((spec["leak"] as Array).is_empty(), "SZYBA: no leak line without the bribe taken")
	_expect((spec["badges"] as Array).size() == 1, "SZYBA: the gold badge for a won, clean run (%d)" % (spec["badges"] as Array).size())
	_expect(not str((spec["cry"] as Array)[0]).contains("Kolejka"), "SZYBA: Kemal's line is only his words (the queue is drawn)")
	t0.won = false
	t0.bribe = 1
	t0.cam = true
	spec = t0.window_spec()
	_expect(not bool(spec["won"]) and (spec["leak"] as Array).size() == 2, "SZYBA: Kebabulo won; the taken bribe's leak line")
	_expect((spec["badges"] as Array).size() == 2, "SZYBA: the camera's and the sellout's badges (%d)" % (spec["badges"] as Array).size())
	var replay_wallet := Wallet.new()
	replay_wallet.persistent = false
	t0.wallet = replay_wallet
	t0.replay_run = true
	replay_wallet.intro[StoryArc.SKIP_KEY + StoryArc.TAJNY_KEY] = 1
	_expect(t0.window_spec().pay == Tajny.PAY, "a skipped opening still has its first earned payout")
	Tajny.settle(replay_wallet.intro, true)
	spec = t0.window_spec()
	_expect(spec.pay == 0 and spec.respect == 0, "an earned replay advertises no first-time payout")
	t0.wallet = null
	replay_wallet.free()
	t0.free()
	var drawn: Array[bool] = []
	var car := Node3D.new()
	root.add_child(car)
	for way: String in ["done_out_of_run", "ended"]:
		var t := Tajny.new()
		root.add_child(t)
		t.dialogue_node = dlg
		t._city_drawn = func(on: bool) -> void: drawn.append(on)
		t.car = car
		t._window_ui = WindowUi.new()
		root.add_child(t._window_ui)
		t._window_ui.open(t.window_spec())
		t._hold_world(true)
		_expect(drawn.back() == false and car.process_mode == Node.PROCESS_MODE_DISABLED, "szyba %s: the city off and the car still" % way)
		match way:
			"done_out_of_run":
				t._window_done({})
			"ended":
				t._ended()
		_expect(drawn.back() == true, "szyba %s: the city is drawn again" % way)
		_expect(car.process_mode == Node.PROCESS_MODE_INHERIT, "szyba %s: the car moves again" % way)
		if way == "ended":
			_expect(not t._window_ui.inside, "szyba ended: the window is taken down")
		t._window_ui.queue_free()
		t.queue_free()
	car.queue_free()
	dlg.queue_free()


class HeldCar extends Node3D:
	var vel := Vector3.ZERO
	var target_dir := Vector3.ONE
	var steer := 1.0
	var throttle := 1.0
	var nitro_on := true
	var braking := false
	var parked := false


func _race_start() -> void:
	var t := Tajny.new()
	var porsza := Node3D.new()
	porsza.position = Vector3(10.0, 0.0, 0.0)
	root.add_child(porsza)
	t._porsza = porsza
	var car := Vector3(0.0, 2.0, 4.0)
	var usual := t.close_shot(car)
	_expect(usual == Vector4(0.0, 2.0, 4.0, 1.0), "outside the race the camera keeps the usual view, got %s" % usual)
	t.stage = Tajny.Stage.RACE
	t._race = Tajny.RaceSession.new()
	t._count = 2.0
	var close := t.close_shot(car)
	_expect(is_equal_approx(close.w, Tajny.CLOSE_VIEW), "the countdown's view is CLOSE_VIEW, got %.2f" % close.w)
	_expect(Vector3(close.x, close.y, close.z).is_equal_approx(Vector3(5.0, 2.0, 2.0)), "the countdown centres between the cars, got %s" % close)
	t._count = 0.0
	t._race_t = Tajny.CLOSE_EASE * 0.5
	var mid := t.close_shot(car)
	_expect(mid.w > Tajny.CLOSE_VIEW and mid.w < 1.0, "half a second after START the view is easing out, got %.2f" % mid.w)
	t._race_t = Tajny.CLOSE_EASE
	_expect(t.close_shot(car).w == 1.0, "CLOSE_EASE s after START the usual view")
	t._count = 2.0
	t.phase = Tajny.Phase.RUN
	var c := HeldCar.new()
	t.hold_car(c)
	_expect(c.parked and c.braking and c.throttle == 0.0 and c.target_dir == Vector3.ZERO and not c.nitro_on,
			"the grid holds the car parked, no gas, no nitro")
	_expect(t.drive_player(), "a test run's autopilot leaves the car on the grid in the countdown")
	var hud := Fakes.Hud.new()
	var dlg := Fakes.Dialogue.new()
	t.hud = hud
	t.dialogue_node = dlg
	t._beacon = Node3D.new()
	t.add_child(t._beacon)
	var traffic := Traffic.new()
	t.traffic = traffic
	var driver := Traffic.Driver.new()
	driver.active = true
	driver.persistent = true
	driver.kind = Traffic.Kind.NODE
	driver.node = porsza
	traffic._active.append(driver)
	t._porsza_d = driver
	t._count = 0.0
	t.abort()
	_expect(t.idle() and not driver.active and not porsza.visible, "AS07: quitting after GO removes the driver and hides the Porsza")
	traffic.free()
	dlg.free()
	hud.free()
	c.free()
	porsza.free()
	t.free()


## PT-73: the map follows the opening from the Palm to Kemal with First Steps still unfinished.
func _quest_text() -> void:
	var m := Main.new()
	var tajny := Tajny.new()
	var dlg := Dialogue.new()
	var fm := FullMap.new()
	var hud := Fakes.Hud.new()
	root.add_child(dlg)
	tajny.dialogue_node = dlg
	tajny.hud = hud
	tajny._beacon = Node3D.new()
	tajny.add_child(tajny._beacon)
	m.tajny = tajny
	m.hud = hud
	m.activities.add(tajny)
	hud.abort_pressed.connect(tajny.abort)
	var facts := {"steps": [{"id": "kebab", "pl": "Dowieź kebab", "en": "Deliver a kebab", "done": false}]}
	facts["arc"] = Main.QuestBook.StoryArc.rows({"tajny_owed": 1}, {"kebab": 1})
	fm.set_next(Main.QuestBook.fmt("star_chapter", [facts.arc[0].title, facts.arc[0].friend]), Vector2.INF, "tajny")
	tajny.phase = Tajny.Phase.RUN
	for sample: Array in [[Tajny.Stage.TO_PALM, Vector2(120.0, 300.0), "To the Palm while it's warm. Don't shake the bag."],
			[Tajny.Stage.RACE, Vector2(200.0, 400.0), "RACE TO KEMAL'S"]]:
		var at: Vector2 = sample[1]
		var objective: String = sample[2]
		tajny.stage = sample[0]
		tajny._target = Vector3(at.x, 0.0, at.y)
		var row := m._quest_now()
		facts["now"] = row
		fm.set_book(facts)
		_expect(row.get("en", "") == "Now · " + objective, "QUESTS shows the current Tajny step")
		_expect(m._quest_quit_name() == [tajny.quest_objective()[0], objective], "QUIT is available on the Tajny driving leg")
		var words: Array = fm.next_info["words"]
		_expect(str(words[1]).ends_with(objective) and fm.next_info["at"] == at, "NEXT points at the current Tajny step")
	var tracked := Vector2(500.0, 500.0)
	fm.set_book(facts, {"id": "place", "pl": "Park", "en": "Park", "at": tracked})
	_expect(fm.next_info["at"] != tracked, "live Tajny wins over the saved track")
	m._quit_quest()
	_expect(tajny.idle() and not tajny.has_target() and m._quest_quit_name().is_empty(),
			"the map's QUIT aborts the chapter and clears the objective")
	facts["now"] = m._quest_now()
	fm.set_book(facts, {"id": "place", "pl": "Park", "en": "Park", "at": tracked})
	_expect(fm.next_info.get("tracked", false), "chosen route wins while free")
	fm.set_book(facts)
	_expect(facts["now"].is_empty() and fm.next_info["id"] == "arc_tajny", "chapter still owed after quit")
	_palm_toast(tajny.w("to_palm"))
	fm.free()
	dlg.free()
	tajny.free()
	m.free()
	hud.free()


## A retired toast can neither stay up nor come back from the queue during the race.
func _palm_toast(words: Array) -> void:
	var hud := Hud.new()
	root.add_child(hud)
	hud.toast(words[0], words[1])
	hud.toast("Inny komunikat", "Another message")
	hud.dismiss_toast(words[0], words[1])
	_expect(hud._toast_left == 0.0 and not hud._toast_box.visible, "the active Palm toast is gone")
	hud._messages_tick(0.0)
	var next := hud._toast.text
	hud.toast(words[0], words[1])
	_expect(hud.messages.queued("toast") == 1, "the Palm toast can queue behind another message")
	hud.dismiss_toast(words[0], words[1])
	_expect(next != "" and hud._toast.text == next and hud._toast_left > 0.0 and hud.messages.queued("toast") == 0,
			"retiring the queued Palm toast keeps the unrelated message up")
	hud.free()


## Astra critique #2: the opening owed from the first launch. 50 zł from First Steps (kind "") or the
## mermaids before Kebabulo was answered made `is_due` false for good while STORY showed chapter 1 open.
func _owed() -> void:
	var fresh := Wallet.new()
	fresh.persistent = false
	_expect(Tajny.mark_owed(fresh) and not fresh.has_progress(), "marking Tajny owed on first launch still offers TAP TO DRIVE")
	fresh.intro["opened"] = 20261207
	_expect(not fresh.has_progress(), "the opening flyover and owed marks alone are still a fresh save")
	fresh.intro[Tajny.CP_KEY] = 1
	_expect(fresh.has_progress(), "a Tajny checkpoint is progress")
	fresh.free()
	var w := SaveWallet.new()
	_expect(Tajny.mark_owed(w) and w.intro.has(Tajny.OWED_KEY) and w.saved.size() == 1, "a fresh save's first launch writes that it owes the opening, saved at once")
	_expect(not Tajny.mark_owed(w), "written once")
	w.pay(50)  # a First Steps tick, kind ""
	w.pay(150, 0, "syrenki")
	_expect(Tajny.is_due(w), "money and a job earned before Kebabulo is answered never lose the opening")
	_expect(not StoryArc.is_done("tajny", w.intro, w.jobs), "and STORY does not count chapter 1 done")
	# Astra bug hunt 2026-12-07 S1-4: a save from before the owed mark with money and no job (First
	# Steps, the mermaids): STORY shows chapter 1 open, so the opening is due and the launch marks it.
	var stranded := SaveWallet.new()
	stranded.zl = 200
	stranded.jobs["syrenki"] = 0
	stranded.jobs.erase("syrenki")
	_expect(not StoryArc.is_done("tajny", stranded.intro, stranded.jobs) and Tajny.is_due(stranded)
			and Tajny.mark_owed(stranded) and stranded.intro.has(Tajny.OWED_KEY), "a pre-mark save with money and no job is due and marked owed")
	stranded.free()
	var rang := SaveWallet.new()
	rang.zl = 200
	rang.intro[Tajny.NO_KEY] = 1  # a save from before the mark: he rang and was put off, then money came
	_expect(Tajny.is_due(rang) and not StoryArc.is_done("tajny", rang.intro, rang.jobs), "a save where Kebabulo already rang still owes it")
	var old := SaveWallet.new()
	old.zl = 300
	old.jobs["kebab"] = 2
	_expect(not Tajny.mark_owed(old) and not Tajny.is_due(old), "an older save that never saw it (play in it, never rang) does not get it")
	_expect(StoryArc.is_done("tajny", old.intro, old.jobs), "and counts chapter 1 done, as before")
	w.intro[Tajny.STAGE_KEY] = Tajny.Saved.DONE
	_expect(not Tajny.is_due(w) and StoryArc.is_done("tajny", w.intro, w.jobs), "done: not due, counted done")
	# Older saves load unchanged (the audit, #1335): done by its qdone mark or by its stage, no owed key.
	var by_mark := SaveWallet.new()
	by_mark.intro[StoryArc.DONE_KEY + "tajny"] = 1
	by_mark.zl = 80
	_expect(not by_mark.intro.has(Tajny.OWED_KEY) and StoryArc.is_done("tajny", by_mark.intro, by_mark.jobs) and not Tajny.mark_owed(by_mark),
			"an old save done by qdone_tajny stays done and is never marked owed")
	var by_stage := SaveWallet.new()
	by_stage.intro[Tajny.STAGE_KEY] = Tajny.Saved.DONE
	_expect(StoryArc.is_done("tajny", by_stage.intro, by_stage.jobs) and not Tajny.mark_owed(by_stage) and by_stage.saved.is_empty(),
			"an old save at stage DONE stays done, nothing written")
	var mid := SaveWallet.new()
	mid.intro[Tajny.STAGE_KEY] = Tajny.Saved.BOUGHT
	mid.zl = 30
	_expect(Tajny.is_due(mid) and not Tajny.mark_owed(mid) and not StoryArc.is_done("tajny", mid.intro, mid.jobs), "an old save mid-chapter goes on with it, nothing written")
	by_mark.free()
	by_stage.free()
	mid.free()
	Tajny.settle(w.intro, false)
	_expect(not Tajny.is_due(w) and StoryArc.is_done("tajny", w.intro, w.jobs) and not w.intro.has(Tajny.OWED_KEY)
			and not w.intro.has(Tajny.CP_KEY), "settled: done, not owed, no checkpoint")
	# QUESTS' chapter 1 row rings Kebabulo (main.gd -> `call_now`), only while the opening is on.
	var t := Tajny.new()
	_expect(not t.call_now(), "call_now: nothing when the opening is not on")
	t.free()
	w.free()
	rang.free()
	old.free()


## The initial invitation waits for the receipt and never retries after exposure.
func _first_call() -> void:
	var hud := Fakes.Hud.new()
	var dlg := Dialogue.new()
	root.add_child(hud)
	root.add_child(dlg)
	if dlg.lines.is_empty():
		dlg._ready()
	var w := SaveWallet.new()
	First10.prepare_career(w)
	var t := _opening_install(w, hud, dlg)
	var world_held := [false]
	var director := Activities.new()
	director.wallet = w
	director.opening_caller = t
	director.player_world_block = func(_closing: Activity, _air_ok: bool) -> String: return "card" if world_held[0] else ""
	director.add(t)
	var guide := First10.new()
	guide.wallet = w
	guide.setup(false, true, true)
	guide.automatic_offers_held = director.automatic_offers_held
	guide.link_tajny(t)
	t.free_now = func() -> bool: return false  # The first-win call has its own gate during ordinary offer quiet.
	var story := _retry_story(t, director)
	var stats := PlayStats.new()
	var state_path := stats.state_path
	var had_state := FileAccess.file_exists(state_path)
	var before := FileAccess.get_file_as_bytes(state_path) if had_state else PackedByteArray()
	stats.state_path = ""
	stats.mode = PlayStats.Mode.LOG
	stats.watch({"tajny": t})
	_expect(stats._launch.ordinal == 1 and int(stats._memory_state.get("launch", 0)) == 1
			and FileAccess.file_exists(state_path) == had_state
			and (not had_state or FileAccess.get_file_as_bytes(state_path) == before),
			"the synthetic first-call launch advances only the in-memory analytics counter")
	var chapter := "%d/%d" % [StoryArc.number(StoryArc.TAJNY_KEY), StoryArc.ids().size()]
	for pair: Array in [t._call_card()["about"], t._offer_card()["title"]]:
		_expect(chapter in pair[0] and chapter in pair[1], "opening cards count the chapters in both languages")
	_tick_tajny(t, 30.0)
	_expect(t.idle() and not t.win_call_pending(), "no call while the first win runs, and no hold on ordinary orders")
	guide._on_first_receipt(true)
	w.pay(20, 0, "kebab")
	_tick_tajny(t, 601.0)
	_expect(t.idle() and t.holds_opening() and director.inbox().is_empty(), "a long-open receipt holds the initial invitation")
	var receipt := _opening_reload(w)
	_expect(receipt.zl == w.zl and receipt.zl >= 20 and int(receipt.intro.get(First10.FIRST_WIN_KEY, 0)) == Wallet.FIRST_WIN_PAID
			and receipt.keep.has(Tajny.WIN_CALL_KEY) and not First10.heli_available(receipt),
			"the receipt saves the pay, first win and pending call together and keeps flight locked")
	receipt.free()
	guide._on_first_receipt(false)
	# F 21 Dec: no ordinary order (a long pick-a-job delivery) before Kebabulo's opening call.
	_expect(t.win_call_pending(), "after the receipt the owed call holds ordinary orders (jobs.gd call_first)")
	world_held[0] = true
	_tick_tajny(t, Tajny.AFTER_WIN + 1.0)
	_expect(t.idle(), "a different card holds the initial call")
	world_held[0] = false
	var free_road := t.road_held
	t.road_held = func() -> bool: return true
	_tick_tajny(t, Tajny.AFTER_WIN + 1.0)
	_expect(t.idle(), "the way to a mission the player took holds the initial call (F 2026-12-27)")
	t.road_held = free_road
	_tick_tajny(t, Tajny.AFTER_WIN - 0.5)
	_expect(t.idle(), "the call waits the eligible delay")
	_tick_tajny(t, 0.5)
	_expect(t.phase == Tajny.Phase.RING and not w.keep.has(Tajny.WIN_CALL_KEY) and not director.grounded().is_empty(),
			"the parked first-win call consumes its pending flag and blocks takeoff")
	_expect(not t.win_call_pending(), "the ring releases ordinary orders")
	_expect(Tajny.AFTER_WIN >= 9.5 and Tajny.AFTER_WIN <= 12.0, "the first-win call is scheduled about ten seconds after the payout")
	_expect(chapter in hud.body and chapter in hud.body_en, "the initial ring shows the chapter count in both languages")
	hud.press(1)
	_expect(t.idle() and t.declines == 1 and not t.holds_opening() and director.inbox().is_empty(),
			"decline frees the slot without adding a miss")
	_expect(guide._later_due and StoryArc.presented(w.intro, StoryArc.TAJNY_KEY), "LATER leads somewhere: two things to do close by are on the way (first10.gd `later_choice`)")
	var row := story.phone_story([], director.inbox())
	_expect(row.action == "callback" and row.text == StoryArc.hook(StoryArc.TAJNY_KEY, "sms") and not row.missed,
			"STORY keeps Kebabulo's CALL BACK SMS after a refusal")
	_tick_story(story, 89.75)
	_expect(t.idle(), "the first re-ring does not arrive early after a decline")
	_tick_story(story, 0.25)
	_expect(t.phase == Tajny.Phase.RING, "declining makes Kebabulo re-ring at 90 eligible seconds")
	hud.press(1)
	_tick_story(story, 90.0)
	_expect(t.phase == Tajny.Phase.RING, "declining again makes Kebabulo re-ring a second time")
	_expect(t.open_offer_now() and t.phase == Tajny.Phase.OFFER and not director.grounded().is_empty(), "the retry's offer (START on the map) is a grounded one")
	t._process(t.life_now() + 0.1)
	_tick_story(story, 180.0)
	var outcomes: Array = []
	var calls: Array = []
	for event: Dictionary in stats.tracked:
		if event.event != "guide_beat":
			continue
		if event.props.beat == "tk_declined":
			outcomes.append([event.props.how, event.props.get("origin", "")])
		elif event.props.beat == "tk_call":
			calls.append(event.props.how)
	_expect(t.idle() and director.inbox().is_empty() and t.declines == 1 and not w.keep.has(RETRY_KEY),
			"after two re-rings an expired offer leaves SMS only")
	_expect(calls == ["after_win", "retry", "retry"] and outcomes == [["button", "auto"], ["button", "retry"], ["expired", "retry"]],
			"first and later calls and refusals carry their origins in analytics")
	stats.free()
	story.free()
	guide.free()
	t.free()
	w.free()
	hud.free()
	dlg.free()
	await _first_call_with_unfinished_lesson()
	_win_call_hold_cap()
	await _first_call_over_order()


## A tour let go (driven past, 400 m, 90 s) queues the call at once and holds ordinary orders only
## until it rings, and never past WIN_HOLD_MAX s of play (a call kept out by a chase or a race).
func _win_call_hold_cap() -> void:
	var hud := Fakes.Hud.new()
	var dlg := Dialogue.new()
	root.add_child(hud)
	root.add_child(dlg)
	var w := SaveWallet.new()
	First10.prepare_career(w)
	var t := _opening_install(w, hud, dlg)
	var guide := First10.new()
	guide.wallet = w
	guide.setup(false, true, true)
	guide.link_tajny(t)
	guide._on_first_dropped("drive_off")
	_expect(int(w.intro.get(First10.FIRST_WIN_KEY, 0)) == Wallet.FIRST_WIN_SKIPPED and t.win_call_pending(),
			"a let-go first order queues Kebabulo's call and holds ordinary orders")
	t.free_now = func() -> bool: return false
	t.start_blocker = func() -> String: return "chase"
	_tick_tajny(t, Tajny.WIN_HOLD_MAX - 1.0)
	_expect(t.idle() and t.win_call_pending(), "a call kept out still holds orders inside the cap")
	_tick_tajny(t, 1.5)
	_expect(t.idle() and not t.win_call_pending(), "past WIN_HOLD_MAX the stands take orders again")
	guide.free()
	t.free()
	w.free()
	hud.free()
	dlg.free()


## Review 2026-12-21, OP21-B2: the stands wait for Kebabulo's call, so a GŁODNO order taken before it
## must not hold it back (the player stood at a silent stand for up to WIN_HOLD_MAX s). On the real HUD,
## where a taken order is a quest (main.gd `quest_on`) and the pickup has its status card; a real run
## still keeps the call out.
func _first_call_over_order() -> void:
	for how: String in ["free", "order", "run"]:
		var vp := SubViewport.new()
		vp.size = Vector2i(1266, 585)
		root.add_child(vp)
		var hud := Hud.new()
		vp.add_child(hud)
		var dlg := Dialogue.new()
		root.add_child(dlg)
		var w := SaveWallet.new()
		First10.prepare_career(w)
		var t := _opening_install(w, hud, dlg)
		var pin := {} if how == "free" else {"order": true, "at": Vector2(100, 100)}
		var tracking := MapTrack.new()
		tracking.pin(pin)
		var director := Activities.new(func() -> bool: return tracking.order_on(pin))
		director.wallet = w
		director.opening_caller = t
		director.player_world_block = func(_closing: Activity, _air_ok: bool) -> String: return "a run" if how == "run" else ""
		director.add(t)
		hud.quest_on = func() -> bool: return director.focus(tracking.order_on(pin), null)
		var jobs := Jobs.new()
		jobs.hud = hud
		if how != "free":
			jobs.pickup_status(120, false)
		w.intro[First10.FIRST_WIN_KEY] = Wallet.FIRST_WIN_PAID
		hud.messages.arm_opening()
		hud.messages.start_control()
		hud.messages.control_tick(60.0)
		t.queue_win_call(false)
		var rang := INF
		for k in 60:
			hud._frame(0.5)
			_tick_tajny(t, 0.5)
			if t.phase == Tajny.Phase.RING:
				rang = (k + 1) * 0.5
				break
		await process_frame  # the card's layout
		hud._frame(0.5)
		if how == "order":
			_expect(hud.messages.context == Messages.QUEST and not hud.ring_ok(), "a taken order is a quest to every other caller")
		if how == "run":
			_expect(rang == INF, "a real run still keeps Kebabulo's call out")
		else:
			_expect(rang <= Tajny.AFTER_WIN + 1.0 and hud.call_visible(), "Kebabulo rings about ten seconds after the win (%s: %.1f s)" % [how, rang])
		jobs.free()
		t.free()
		w.free()
		dlg.free()
		vp.free()
		await process_frame


func _first_call_with_unfinished_lesson() -> void:
	for paid: bool in [true, false]:
		var vp := SubViewport.new()
		vp.size = Vector2i(1266, 585)
		root.add_child(vp)
		var hud := Hud.new()
		vp.add_child(hud)
		var dlg := Dialogue.new()
		root.add_child(dlg)
		var w := SaveWallet.new()
		First10.prepare_career(w)
		var t := _opening_install(w, hud, dlg)
		var director := Activities.new()
		director.wallet = w
		director.opening_caller = t
		director.add(t)
		var guide := First10.new()
		var ctx := First10.GameCtx.new()
		ctx.flags = {"first10_flag": false, "opening_drive": false, "autopilot": false, "show_title": true,
				"end_card_flag": false, "first_race_flag": false, "no_hints": false, "hint_flag": ""}
		var car := Car.new()
		var jobs := Jobs.new()
		jobs.wallet = w
		jobs.hud = hud
		ctx.wallet = w
		ctx.hud = hud
		ctx.car = car
		ctx.jobs = jobs
		guide.install(ctx, director, t)
		guide.begin()
		guide._controls_pick()
		guide._lesson_frame(0.1)
		var exit := "payout" if paid else "cancellation"
		_expect(hud.lesson_step() == 0 and not hud.ring_ok(), "the real opening gate holds during the lesson before " + exit)
		if paid:
			# A normal delivery takes longer than the opening control grace.
			hud.messages.control_tick(hud.messages.OPENING_CONTROL_S)
		var writes := w.saved.size()
		if paid:
			jobs.first_receipt_changed.emit(true)
			jobs.pay_result(20, 0, "kebab")
		else:
			jobs._beacon = Node3D.new()
			jobs.add_child(jobs._beacon)
			jobs.courier = Jobs.CourierRace.new()
			jobs.add_child(jobs.courier)
			jobs._route = Jobs.RouteLine.new(null)
			jobs.job = Jobs.Job.KEBAB
			jobs.stage = Jobs.Stage.DELIVER
			jobs.phase = Activity.Phase.RUN
			jobs._order = {"first": true}
			jobs.drop(true)
			hud._relayout()
			# F 18 Dec: the production opening drops the first order for good, so no "the kebab waits"
			# toast; Kebabulo's call is the next thing the player hears.
			_expect(not (hud._toast_box.is_visible_in_tree() and hud._toast.text == Lang.pick(Jobs.QUIET_WORDS[0], Jobs.QUIET_WORDS[1])),
					"a governed cancellation retires the order without the wait toast")
		guide._lesson_frame(0.1)
		var saved := _opening_reload(w)
		var outcome := Wallet.FIRST_WIN_PAID if paid else Wallet.FIRST_WIN_SKIPPED
		_expect(w.saved.size() == writes + 1 and saved.intro.get(First10.LESSON_KEY) == 1
				and saved.intro.get(First10.FIRST_WIN_KEY) == outcome and saved.keep.has(Tajny.WIN_CALL_KEY),
				"one write saves the lesson, opening outcome and pending call after " + exit)
		saved.free()
		if paid:
			_tick_tajny(t, Tajny.AFTER_WIN + 1.0)
			_expect(t.idle(), "the real HUD still waits for the receipt")
			jobs.first_receipt_changed.emit(false)
		else:
			hud.messages.control_tick(hud.messages.OPENING_CONTROL_S)
			# Let the short cancellation toast finish its normal reading time.
			for frame in 60:
				hud._frame(0.25)
			_expect(not hud._toast_box.is_visible_in_tree(), "the cancellation toast expires")
		_expect(hud.coach_up() == "" and hud.ring_ok(), "free control allows the ring after " + exit)
		if paid:
			_check_driving_ring(t, hud, w)
		else:
			_tick_tajny(t, Tajny.AFTER_WIN)
			_expect(t.phase == Tajny.Phase.RING and hud.call_showing(), "Kebabulo rings through the real HUD after " + exit)
		if paid:
			hud._press_card(1)
			_expect(t.phase == Tajny.Phase.RING, "a tap in the instant the invite comes up takes nothing")
			hud._frame(Hud.INVITE_GRACE + 0.05)
			hud._press_card(1)
			hud.set_speed(0)
			hud._relayout()
			_expect(hud._toast_box.is_visible_in_tree(), "LATER says where Kebabulo stays")
			for frame in 60:  # that line's reading time
				hud._frame(0.25)
			hud._frame(hud.messages.STOP_TIME)
			guide._on_panel("tips_replay", 1)
			guide._lesson_frame(0.1)
			_expect(hud.lesson_step() == 0, "HOW TO PLAY can replay the lesson after settlement")
			t.chapter_skipped()
			guide._lesson_frame(0.1)
			_expect(hud.coach_up() == "" and guide._lesson_step == -1, "a chapter skip ends the replay")
		guide.free()
		t.free()
		jobs.free()
		car.free()
		dlg.free()
		vp.free()
		w.free()


## The receipt is closed. Sample road speed through the real HUD with a tip submitted every ten seconds.
func _check_driving_ring(t: Tajny, hud: Hud, w: SaveWallet) -> void:
	hud.set_speed(50)
	t.vehicle = func() -> Array: return [Vector3.ZERO, 50.0, false]
	for half_second in 24:
		if half_second % 20 == 0:
			hud.spotlight("minimap", Lang.pick("Dotknij mapy", "Tap the map"), 11.0)
		hud._frame(0.5)
		if half_second == 0:
			_expect(hud.spotlight_target() == "minimap", "the driving tip reached the real HUD at 50 km/h")
		_tick_tajny(t, 0.5)
		hud._relayout()
		if t.phase == Tajny.Phase.RING and hud.card_is(t) and hud.call_visible():
			break
	var saved := _opening_reload(w)
	_expect(t.phase == Tajny.Phase.RING and hud.card_is(t) and hud.call_visible()
			and StoryArc.presented(saved.intro, StoryArc.TAJNY_KEY) and not saved.keep.has(Tajny.WIN_CALL_KEY),
			"paid first win rings visibly within 12 seconds at 50 km/h with tips and saves the presentation")
	saved.free()


## Keep the acceptance and quit paths real without requiring a city kerb in this fixture.
class CallbackProbe extends StopProbe:
	func _to_shop() -> void:
		super._to_shop()
		stage = Stage.TO_SHOP


## The way home counted: by air or the race.
class HeliProbe extends CallbackProbe:
	var kerb := true

	func _to_fly() -> bool:
		if kerb:
			cp_at_grid = int(wallet.intro.get(CP_KEY, -1))
			legs.append("air")
			stage = Stage.FLIGHT
		return kerb


## A chapter 1 at checkpoint `at` whose Kebabulo has a helicopter.
func _heli_probe(at: int, hud: CanvasLayer, dlg: Node) -> HeliProbe:
	var w := SaveWallet.new()
	First10.prepare_career(w)
	w.intro[First10.FIRST_WIN_KEY] = Wallet.FIRST_WIN_SKIPPED
	if at > 0:
		w.intro[Tajny.STAGE_KEY] = at
	var t := _opening_install(w, hud, dlg, HeliProbe.new()) as HeliProbe
	t.heli = Tajny.FirstFlight.Heli.new()
	t.take_off = func() -> void: pass
	return t


func _heli_done(t: HeliProbe) -> void:
	t._hide_own_card()
	t.heli.free()
	t.wallet.free()
	t.free()


class ChoiceBoars extends "res://scripts/boar_rush.gd":
	func _begin() -> void:
		stage = Stage.READY

	func _ended() -> void:
		stage = Stage.NONE


## An unrelated press after the grace period cannot validate a mouse press that began inside it.
func _overlapping_choice_input() -> void:
	var screen := First10.DeliveryChoice.new()
	root.add_child(screen)
	screen.open(50)
	var picked: Array[int] = []
	screen.picked.connect(func(index: int) -> void: picked.append(index))
	var mouse := InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.position = screen.buttons[1].get_global_rect().get_center()
	mouse.pressed = true
	root.push_input(mouse, true)
	for frame in 12:
		screen._process(0.1)
	var shift := InputEventKey.new()
	shift.keycode = KEY_SHIFT
	shift.pressed = true
	root.push_input(shift, true)
	var up := mouse.duplicate() as InputEventMouseButton
	up.pressed = false
	root.push_input(up, true)
	_expect(picked.is_empty(), "the real choice button ignores an early release even after another device presses")
	picked.clear()
	root.push_input(mouse, true)
	root.push_input(up, true)
	_expect(picked == [1], "a fresh press and release selects the choice")
	picked.clear()
	screen._wait()
	var first := InputEventScreenTouch.new()
	first.position = mouse.position
	first.pressed = true
	Input.parse_input_event(first)
	Input.flush_buffered_events()
	for frame in 12:
		screen._process(0.1)
	var second := first.duplicate() as InputEventScreenTouch
	second.index = 1
	Input.parse_input_event(second)
	var first_up := first.duplicate() as InputEventScreenTouch
	first_up.pressed = false
	Input.parse_input_event(first_up)
	Input.flush_buffered_events()
	_expect(picked.is_empty(), "a second finger cannot validate the first finger's early press")
	var second_up := second.duplicate() as InputEventScreenTouch
	second_up.pressed = false
	Input.parse_input_event(second_up)
	Input.flush_buffered_events()
	_expect(picked == [1], "the secondary touch selects only on its own eligible release")
	picked.clear()
	Input.parse_input_event(first.duplicate() as InputEventScreenTouch)
	Input.parse_input_event(first_up.duplicate() as InputEventScreenTouch)
	Input.flush_buffered_events()
	_expect(picked == [1], "a fresh primary touch still selects the choice")
	screen.free()


func _delivery_choice() -> void:
	var game := DareGame.new()
	game._started = true
	root.add_child(game)
	var hud := Hud.new()
	var dlg := Dialogue.new()
	game.hud = hud
	game.add_child(hud)
	root.add_child(dlg)
	var ui := First10.DeliveryChoice
	var pick := First10.DeliveryPick
	var language := Lang.code
	for code: String in Lang.CODES:
		Lang.set_code(code)
		var labels := First10.DeliveryChoice.new()
		root.add_child(labels)
		labels.open(60)
		var story_label := labels.buttons[0].text.strip_edges().to_lower()
		var boar_label := labels.buttons[1].text.get_slice("   ·   ", 0).strip_edges().to_lower()
		_expect(not story_label.is_empty() and not boar_label.is_empty() and story_label != boar_label,
				"the two opening choice buttons have distinct action labels in %s" % code)
		labels.free()
	Lang.set_code(language)
	for i in 3:
		var t := _heli_probe(0, hud, dlg)
		var w := t.wallet as SaveWallet
		var boars := ChoiceBoars.new()
		boars.wallet = w
		boars.hud = hud
		boars._place = JSON.parse_string(FileAccess.get_file_as_string(boars.PLACE))
		root.add_child(boars)
		boars.set_process(false)
		var a := Activities.new()
		a.world_free = func() -> bool: return true
		a.wallet = w
		a.add(boars)
		a.add(t)
		var guide := First10.new()
		guide.wallet = w
		guide.hud = hud
		guide._running = true
		guide._boars = boars
		a.run_ended.connect(guide._delivery_run_ended)
		var held := [false]
		var pauses: Array[bool] = []
		guide.delivery_pause = func(on: bool) -> void:
			held[0] = on
			pauses.append(on)
			paused = on
		guide.link_tajny(t)
		var beats: Array[String] = []
		guide.beat.connect(func(id: String, how: String, _at: float) -> void: beats.append(id + ":" + how))
		w.job_paid.connect(guide._on_job_paid)
		_expect(guide._will_offer_delivery(), "a new career is eligible before its first kebab")
		w.intro.erase(Wallet.DELIVERY_CHOICE_KEY)
		_expect(not guide._will_offer_delivery(), "an earlier career without the rollout key keeps its original receipt")
		w.intro[Wallet.DELIVERY_CHOICE_KEY] = pick.WAITING
		guide._on_first_receipt(true)
		w.pay(40, 0, "kebab")
		_expect(w.saved.back().intro.get(Wallet.DELIVERY_CHOICE_KEY) == pick.PENDING,
				"the paid kebab and pending screen share a save")
		_expect(not guide._delivery_tick() and guide._delivery_screen == null and guide._receipt_offer(null).is_empty(),
				"the receipt and its pixel scene finish before the screen, with no map button")
		guide._on_first_receipt(false)
		var reloaded := _opening_reload(w)
		w.intro = reloaded.intro
		reloaded.free()
		hud.hide()
		_expect(not guide._delivery_tick() and guide._delivery_screen == null and pauses.is_empty()
				and guide._delivery_pick() == pick.PENDING and guide._delivery_holds_call(),
				"an expired receipt in PHOTO leaves the choice pending without pausing the tree")
		hud.show()
		_expect(guide._delivery_tick() and held[0] and hud.alone_now() and pauses == [true],
				"the saved pending choice opens full screen once the HUD returns")
		var screen := guide._delivery_screen
		_expect(screen != null and screen.buttons.size() == 3 and screen.buttons[1].text.contains(str(boars.opening_pay())),
				"the screen has one action per path and the hunt's own pay")
		if screen == null:
			continue
		_choice_fits(screen)
		_choice_waits(guide, screen, i, game)
		t.story_ring_shown = func(_act: Node) -> void:  # story_quests.gd `_ring_shown`
			StoryArc.present(w, StoryArc.TAJNY_KEY)
			w.keep_set(RETRY_KEY, {"left": 90.0, "n": 0})
		# A finger resting on another button: the screen lets go of it as it hides, which is a press too.
		screen.hidden.connect(func() -> void: screen.buttons[1 if i == 0 else 0].pressed.emit())
		if i == ui.DISMISS:
			_expect(guide.back() and guide._delivery_screen == null and not paused and game.pause_requests == 0,
					"Back after the grace period dismisses the choice without opening Pause")
		else:
			screen.buttons[i].pressed.emit()
		screen.buttons[i].pressed.emit()
		_expect(not held[0] and not hud.alone_now() and guide._delivery_screen == null and beats.size() == 2,
				"one shown event and one pick, even on a double press")
		match i:
			0:
				_expect(guide._delivery_pick() == pick.STORY and t.stage == Tajny.Stage.TO_SHOP
						and not t.win_call_pending() and not hud.card_showing(), "LECĘ starts Kemal's leg without a ring or offer")
				t.stage = Tajny.Stage.PAYOFF
				t.crowds = null
				t._window_done({})
				_expect(t._boars_button >= 0 and not StoryArc.presented(w.intro, "tesla"),
						"the story's result offers boars and leaves TESŁO available to call")
				_expect(is_equal_approx(t._card_life, Tajny.NEXT_LIFE), "the story's result leaves the street by itself")
				t.card_pressed(t._boars_button)
				_expect(boars.stage == BoarRush.Stage.READY and guide._delivery_pick() == pick.BOARS,
						"the result's boar button starts the hunt and saves the pending run")
				boars.phase = Activity.Phase.IDLE
				guide._delivery_tick()
				_expect(boars.run_serial == 2 and boars.phase == Activity.Phase.RUN, "a story-first hunt resumes after closing the app")
				guide._boars_banked()
				boars.finish()
				_expect(guide._delivery_pick() == pick.DONE, "banking the story-first hunt ends the handoff")
			1:
				_expect(guide._delivery_pick() == pick.BOARS and boars.stage == BoarRush.Stage.READY and t.idle(),
						"JADĘ starts the hunt without a second offer")
				boars.phase = Activity.Phase.IDLE  # restart before the hunt banked a result
				guide._delivery_tick()
				_expect(boars.run_serial == 2, "a saved hunt choice restarts the hunt without another screen")
				guide._boars_banked()
				boars.finish()
				hud.hide_banner()
				hud.messages.clear()
				hud.messages.start_control()
				hud.messages.control_tick(Messages.OPENING_CONTROL_S)
				guide._delivery_tick()
				_expect(guide._delivery_pick() == pick.DONE and t.phase == Tajny.Phase.RING and hud.card_is(t),
						"the banked hunt invites Kebabulo at the first free moment")
				t.card_pressed(0)
				_expect(t.stage == Tajny.Stage.TO_SHOP and not hud.card_showing(),
						"the follow-up invite starts Kemal's leg with no second card")
			2:
				_expect(i == ui.DISMISS and guide._delivery_pick() == pick.DRIVE and not t.win_call_pending() and not t.holds_opening() and boars.idle(),
						"just drive: orders and rides wait for nobody")
				_expect(w.keep.get(RETRY_KEY, {}) == {"left": 90.0, "n": 1},
						"just drive: one call from him, a while later (%s)" % [w.keep.get(RETRY_KEY)])
				_tick_tajny(t, 60.0)
				_expect(t.idle(), "just drive: no call ten seconds after the choice")
		guide._delivery_tick()
		_expect(guide._delivery_screen == null, "the saved answer never opens the choice again")
		guide.free()
		boars.free()
		_heli_done(t)
	game.free()
	dlg.free()


## Every line of the two cards has room in both languages (the boars' Polish one lost its end on a small iPhone).
func _choice_fits(screen: First10.DeliveryChoice) -> void:
	for id: String in ["story_title", "story_line", "boars_title", "boars_line"]:
		var words := First10.DeliveryChoice.words(id)
		for l: Label in screen.find_children("*", "Label", true, false):
			if l.text != words[0] and l.text != words[1]:
				continue
			for text: String in [words[0], words[1]]:
				var w := l.get_theme_font("font").get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x
				_expect(w <= l.size.x * 0.97, "the choice's %s fits its card: %.0f of %.0f (%s)" % [id, w, l.size.x, text])


## The choice opens over the driving with a button where GAS was: a thumb that goes on tapping the pedal, or lets go of
## it late, picks nothing; a press after a moment's rest does.
func _choice_waits(guide: First10, screen: First10.DeliveryChoice, i: int, game: DareGame) -> void:
	_expect(guide.back(), "the choice owns Back")
	_expect(guide._delivery_screen == screen and paused and game.pause_requests == 0,
			"Android Back has no effect inside the choice's grace period")
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.position = screen.buttons[i].get_global_rect().get_center()
	down.pressed = true
	var up := down.duplicate() as InputEventMouseButton
	up.pressed = false
	for n in 8:  # the pedal tapped every 0.6 s
		root.push_input(down, true)
		if n < 7:
			root.push_input(up, true)
		for f in 6:
			screen._process(0.1)
	_expect(guide._delivery_screen == screen and guide._delivery_pick() == First10.DeliveryPick.PENDING,
			"tapping the pedal on as the choice opens picks nothing (button %d)" % i)
	for f in 12:
		screen._process(0.1)
	root.push_input(up, true)
	_expect(guide._delivery_screen == screen, "the last of those presses, let go late, picks nothing (button %d)" % i)


## CO DALEJ that nobody touches goes as JEŻDŻĘ would: no flight, no hunt, no chapter.
func _next_expires() -> void:
	for boars: bool in [true, false]:
		var t := Tajny.new()
		var hud := Fakes.Hud.new()
		t.hud = hud
		root.add_child(t)
		var said: Array[String] = []
		t.boars_reply = func(taken: bool) -> void: said.append("boars:%s" % taken)
		t.fly_now = func() -> void: said.append("fly")
		t.open_quests = func() -> void: said.append("quests")
		t.step = "next"
		t._next_flies = true
		t._boars_button = 1 if boars else -1
		t._card_expired()
		var want: Array[String] = []
		if boars:
			want.append("boars:false")
		_expect(said == want and not t.active, "an untouched CO DALEJ chose something: %s" % [said])
		t.free()
		hud.free()


## Closing the app on the restored offer keeps it pending until there is an answer or a timeout.
func _restored_boar_offer() -> void:
	var hud := Fakes.Hud.new()
	var pick := First10.DeliveryPick
	var key := Wallet.DELIVERY_CHOICE_KEY
	for answer: String in ["accept", "decline", "expire"]:
		var w := SaveWallet.new()
		w.intro[key] = pick.STORY
		w.intro[StoryArc.TAJNY_KEY] = StoryArc.TAJNY_DONE
		w.save()
		for launch in 4:
			var back := _opening_reload(w)
			w.free()
			w = back
			var boars := ChoiceBoars.new()
			boars.wallet = w
			boars.hud = hud
			boars.start_blocker = func() -> String: return ""
			var guide := First10.new()
			guide.wallet = w
			guide.hud = hud
			guide._running = true
			guide._boars = boars
			guide._delivery_tick()
			if launch < 3:
				_expect(boars.phase == Activity.Phase.OFFER and hud.card_is(boars)
						and w.intro[key] == pick.STORY, "%s launch %d: an unanswered offer stays pending" % [answer, launch])
			if launch == 1 and boars.phase == Activity.Phase.OFFER:
				boars.withdraw()
				_expect(w.intro[key] == pick.STORY, "a displaced boar offer stays pending")
			elif launch == 2 and boars.phase == Activity.Phase.OFFER:
				match answer:
					"accept": boars.card_pressed(0)
					"decline": boars.card_pressed(1)
					"expire": boars._process(boars.life_now() + 0.1)
				var want: int = pick.BOARS if answer == "accept" else pick.DONE
				_expect(w.intro[key] == want and w.saved.size() == 1,
						"%s: resolving the offer saves the handoff exactly once" % answer)
				_expect((boars.phase == Activity.Phase.RUN) == (answer == "accept"),
						"%s: only accepting starts the hunt" % answer)
			elif launch == 3 and answer == "accept":
				_expect(w.intro[key] == pick.BOARS and boars.phase == Activity.Phase.RUN and not hud.card_showing(),
						"the accepted restored offer resumes the hunt directly")
				boars.drop(true)
				guide._delivery_run_ended(boars, "quit", 0.0)
				_expect(w.intro[key] == pick.DONE, "explicitly quitting the story-first hunt ends the handoff")
			elif launch == 3:
				_expect(w.intro[key] == pick.DONE and boars.idle() and not hud.card_showing(),
						"%s: the resolved handoff does not return after another launch" % answer)
			boars._hide_own_card()
			guide.free()
			boars.free()
		w.free()
	hud.free()


func _travel_lines() -> void:
	var hud := Hud.new()
	var dlg := Dialogue.new()
	root.add_child(hud)
	root.add_child(dlg)
	var t := _heli_probe(0, hud, dlg)
	var bubbles := preload("res://scripts/bubbles.gd").new()
	bubbles.messages = hud.messages
	hud.add_child(bubbles)
	t.bubbles = bubbles
	t.car = Node3D.new()
	t.add_child(t.car)
	hud.messages.opening_active = true
	hud.messages.set_nav_turn_busy(true)
	t._shop_from = 1800.0
	t._shop_lines(700.0)
	_expect(t._shop_said == 0 and not bubbles.panel_busy(), "driving banter waits for a turn cue")
	hud.messages.set_nav_turn_busy(false)
	t._shop_lines(700.0)
	_expect(t._shop_said == 1 and bubbles.panel_busy() and bubbles._cur.get("tex") is Texture2D,
			"the line to Kemal's uses Kebabulo's real portrait")
	t._shop_lines(100.0)
	_expect(t._shop_said == 1 and hud.messages.pending_dialogue() == 0,
			"the next line waits for the occupied reading slot")
	t._clear_travel_lines()
	_expect(not bubbles.panel_busy() and hud.messages.pending_dialogue() == 0,
			"leaving a leg removes Kebabulo's spoken and queued lines")
	t._hello_due = true  # taken from the choice card, where nobody rang: he says who he is before the banter
	t._shop_said = 0
	hud.messages.opening_active = false
	hud.messages.context = Messages.QUEST
	hud.messages.attention = Messages.QUEST_DRIVE
	hud.messages.spent = 99  # a player who stood still and read has used up the minute's words
	t._dare_reset()
	t._dare_m = Tajny.DARE_AFTER
	t._dare_lines(1790.0)
	_expect(not t._hello_due and t._shop_said == 0 and bubbles.panel_busy(), "without a call Kebabulo first says who he is")
	_expect(t._dare_due, "his dare waits until he has said who he is")
	t._clear_travel_lines()
	t._dare_lines(700.0)
	_expect(t._dare and not t._dare_due and t._shop_said == 0,
			"his dare comes though the minute's reading is used up, and the asides wait")
	t._clear_travel_lines()
	hud.messages.attention = Messages.QUIET
	t._dare_reset()
	t._dare_m = Tajny.DARE_AFTER
	t._dare_lines(700.0)
	_expect(t._dare_due and not bubbles.panel_busy(), "his dare still waits for a calm moment")
	var tags := Tajny.SHOP_LINES + Tajny.PALM_LINES + ["fly_down", "way_hello"]
	for cue: Array in Tajny.FLY_LINES:
		tags.append(cue[1])
	for key: String in tags:
		var line := t.w(key)
		_expect(str(line[0]) != key and str(line[1]) != key and str(line[0]).length() <= 70 and str(line[1]).length() <= 70,
				"the travel line %s is short and bilingual" % key)
	_heli_done(t)
	hud.free()
	dlg.free()


class DareCar extends Node3D:
	var last_hit_own := 0.0


## Stands for crash_scenes.gd: what a mission asked of the street.
class Street extends Node:
	var asked := []
	var seen := Callable()

	func promise(kinds: Array, on_seen := Callable(), _owner: StringName = &"", _fallback: Array = []) -> void:
		asked.append(kinds)
		seen = on_seen

	func cancel_promise(_owner: StringName) -> void:
		pass


class DareGame extends Main:
	var pause_requests := 0

	func _ready() -> void:
		pass

	func _open_settings(_menu := false) -> void:
		pause_requests += 1


## Real collision reports and soft sweeps reach the quest through the game's usual signal wiring.
func _dare_contacts() -> void:
	var game := DareGame.new()
	root.add_child(game)
	var world := Node3D.new()
	game.add_child(world)
	var hud := Fakes.Hud.new()
	game.add_child(hud)
	var w := SaveWallet.new()
	var t := _probe(w, hud, null)
	t.reparent(game)
	t.on = false
	t.car = Main.Car.new()
	game.add_child(t.car)
	t.car.set_physics_process(false)
	t.setup(world)
	t.stage = Tajny.Stage.TO_SHOP
	t._dare = true
	t._dare_m = 100.0
	for x: float in [-4.0, 4.0]:
		var wall := StaticBody3D.new()
		wall.position.x = x
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(1, 4, 4)
		shape.shape = box
		wall.add_child(shape)
		world.add_child(wall)
	await physics_frame
	var car := t.car as Main.Car
	var light := car.move_and_collide(Vector3.LEFT * 5.0, true)
	var hard := car.move_and_collide(Vector3.RIGHT * 5.0, true)
	_expect(light != null and hard != null, "clean-drive contacts: two real walls face the car")
	if light != null and hard != null:
		car._slide_hits.assign([light])
		car._report_contacts(1, Vector3.LEFT * 3.0, 3.0, false, 1.0 / 60.0)
		_expect(t._dare_m == 100.0 and car._impact_cooldown > 0.0, "a light hit starts only the car's impact cooldown")
		car._slide_hits.assign([hard])
		car._report_contacts(1, Vector3.RIGHT * 8.0, 8.0, false, 1.0 / 60.0)
		_expect(t._dare_m == 0.0 and t._dare_knocks == 1, "a hard contact during the light hit cooldown resets the streak")

	game.flags.m = game
	game.flags.parse_with(PackedStringArray(["--soft"]))
	game._build_soft_things(world)
	game.soft_things.set_physics_process(false)
	game.soft_things.car = car
	var ctx := Main.GameCtx.new()
	ctx.soft_things = game.soft_things
	var traffic := Main.Traffic.new()
	game.add_child(traffic)
	traffic.set_physics_process(false)
	t.traffic = traffic
	ctx.traffic = traffic
	t.joined(ctx)
	t._session += 1.0
	t._dare_m = 100.0
	var before := t._dare_knocks
	traffic.player_pos = car.global_position
	var bike := traffic.player_pos + Vector3(4, 0, 0)
	traffic.bike_hit.emit(bike, 10.0, 0.5, Vector3.ZERO)
	_expect(t._dare_m == 100.0 and t._dare_knocks == before, "a bike hitting a stationary player leaves the dare alone")
	traffic.player_vel = Vector3(10, 0, 0)
	car.vel = Vector3.ZERO
	traffic.bike_hit.emit(bike, 10.0, 0.5, Vector3.ZERO)
	_expect(t._dare_m == 0.0 and t._dare_knocks == before + 1, "driving into a bike resets the clean distance once")
	var sector := Node3D.new()
	sector.name = "s_0_0"
	sector.set_meta(&"soft", {"ids": PackedStringArray(["fence"]), "kinds": PackedStringArray(["fence"]),
			"mats": PackedStringArray(["metal"]), "panels": PackedInt32Array([10]),
			"segs": PackedFloat64Array([0, -10, 0, 10, 0, 0, 0, 0.05, 1.6, 0, 1])})
	game.soft_things.add_sector(sector)
	sector.free()
	car.position = Vector3(0.1, 0, 5)
	car.vel = Vector3.FORWARD * 15.0
	t._dare_m = 100.0
	t._session += 1.0
	before = t._dare_knocks
	game.soft_things.step(1.0 / 60.0)
	for i in 50:
		car.position += car.vel / 60.0
		game.soft_things.step(1.0 / 60.0)
	_expect(game.soft_things.panels_broken > 1 and t._dare_m == 0.0 and t._dare_knocks == before + 1,
			"a multi-panel fence smash restarts the clean distance once")
	game.free()
	w.free()


## Kebabulo's dare on the way to Kemal's: the metres count from his line, the player's own knock starts them
## again, 300 m win a word and nothing else, and the mission goes on the same whatever comes of it.
func _dare() -> void:
	var dlg := Dialogue.new()
	root.add_child(dlg)
	if dlg.lines.is_empty():
		dlg._ready()
	var hud := Fakes.Hud.new()
	root.add_child(hud)
	var w := SaveWallet.new()
	var t := _probe(w, hud, dlg)
	var said: Array[String] = []
	t.travel_say = func(key: String) -> bool:
		said.append(key)
		return true
	var car := DareCar.new()
	t.add_child(car)
	t.car = car
	var v := [Vector3(1500, 0, 0), 60.0, false]
	t.vehicle = func() -> Array: return v
	t.stage = Tajny.Stage.TO_SHOP
	t._target = Vector3.ZERO
	t._shop_from = 1500.0
	var hit := func(closing: float, own: float) -> void:
		car.last_hit_own = own
		t._on_bump_pressure(null, closing)
	var street := Street.new()
	root.add_child(street)
	street.add_to_group("street_scenes")
	t._dare_reset()
	t._run_tick(1.0)
	hit.call(9.0, 9.0)
	_expect(said.is_empty() and not t._dare and t._dare_knocks == 0 and hud.count == "", "no dare, no metres and no knocks before he has said it")
	for i in 4:
		t._run_tick(1.0)
	_expect(said == ["way_dare"] and t._dare and t._dare_m == 0.0, "his dare is the first line on the way: %s" % [said])
	for i in 6:
		t._run_tick(1.0)
	_expect(is_equal_approx(t._dare_m, 100.0) and hud.count.contains(" 100 m") and is_equal_approx(hud.progress, 1.0 / 3.0),
			"six seconds at 60 km/h are 100 m in the mission line (%s)" % hud.count)
	hit.call(4.9, 4.9)
	hit.call(12.0, 1.0)
	_expect(is_equal_approx(t._dare_m, 100.0), "a touch, or a car that runs into him, takes no metres")
	v[2] = true
	t._run_tick(1.0)
	v[2] = false
	_expect(is_equal_approx(t._dare_m, 100.0), "metres in the air don't count")
	hit.call(5.0, 5.0)
	_expect(t._dare and t._dare_m == 0.0, "a knock at 5 m/s starts them again at once")
	t._run_tick(0.1)
	hit.call(9.0, 9.0)
	t._run_tick(0.1)
	_expect(said.count("dare_knock") == 1, "he remarks on the first knock only")
	_expect(street.asked.is_empty(), "the street is asked for its scene only after the dare")
	for i in 20:
		t._run_tick(1.0)
	_expect(street.asked == [Tajny.TREAT], "the dare won, the street is asked once for a sure scene: %s" % [street.asked])
	_expect(not t._dare and said.count("dare_won") == 1 and hud.count.contains(" 300 m"),
			"300 m clean: his word once and the full count (%s, %s)" % [said, hud.count])
	hit.call(9.0, 9.0)
	_expect(t._dare_m == Tajny.DARE_GOAL, "a knock after it takes nothing back")
	for i in 6:
		t._run_tick(1.0)
	_expect(hud.count == "" and is_zero_approx(hud.progress), "the count leaves the mission line")
	_expect(w.saved.is_empty() and w.zl == 0 and t.bumps == 0 and t.stage == Tajny.Stage.TO_SHOP and hud.hint_en.contains("ring"),
			"the dare saves nothing, pays nothing, leaves the grade and the way to Kemal's alone")
	for key: String in ["way_dare", "dare_knock", "dare_won"]:
		_expect(str(t.w(key)[0]).length() <= 70 and str(t.w(key)[1]).length() <= 70, "the line %s is short" % key)
	street.seen.call()
	t._run_tick(0.1)
	_expect(said.back() == "way_roof" and said.count("way_roof") == 1, "he remarks on the scene once the player has seen it")
	# Never clean: the scene comes all the same.
	street.asked.clear()
	t._dare_reset()
	for i in 60:
		t._run_tick(1.0)
		hit.call(9.0, 9.0)
	_expect(t._dare and street.asked == [Tajny.TREAT], "a dare never won holds the scene back no longer than %d m: %s" % [Tajny.TREAT_AFTER, street.asked])
	t._clear_travel_lines()
	_expect(street.asked.back() == [], "the way over, the scene it asked for and did not get waits for no other drive")
	street.queue_free()
	# Unfinished at the door: the stop counts as always. Too short a way: no dare.
	t._dare_reset()
	t._dare_due = false
	t._dare = true
	v[0] = Vector3.ZERO
	v[1] = 0.0
	t._run_tick(Tajny.HOLD)
	_expect(t.stands == 1 and t.stage == Tajny.Stage.COUNTER, "an unfinished dare never holds the stop at Kemal's")
	hit.call(9.0, 9.0)
	_expect(t._dare_knocks == 0, "a knock past the door is nobody's business")
	said.clear()
	t._dare_reset()
	t._dare_m = Tajny.DARE_AFTER
	t._dare_lines(300.0)
	_expect(not t._dare and not "way_dare" in said, "no dare where the way left has no room for it")
	t.queue_free()
	w.free()
	hud.queue_free()
	dlg.queue_free()


## F 2026-12-26: to Kemal's by car, to the Palm by car, home with Kebabulo by air. One button takes the job and
## the player drives; after the tasting the helicopter goes, TASTED saved first; a replay races home.
func _way_home() -> void:
	var hud := Fakes.Hud.new()
	var dlg := Dialogue.new()
	root.add_child(hud)
	root.add_child(dlg)
	var t := _heli_probe(0, hud, dlg)
	t.ring()
	t.open_offer_now()
	for k in roundi((t.card_life * 2.0) / 0.5):
		t._process(0.5)
	_expect(t.phase == Tajny.Phase.OFFER, "way home: the opened job outlives the ring's time, so it can be read (phase %d)" % t.phase)
	for k in roundi((t.life_now() - t.card_life * 2.0 + 2.0) / 0.5):
		t._process(0.5)
	_expect(t.phase != Tajny.Phase.RUN and t.phase != Tajny.Phase.OFFER and t.legs.is_empty() and t.wallet.zl == 0,
			"way home: silence takes nothing (phase %d)" % t.phase)
	_heli_done(t)
	t = _heli_probe(0, hud, dlg)
	t.ring()
	_expect(hud.button_words_en == PackedStringArray(["I'M IN!", "×"]), "way home: his invite has one yes: %s" % [hud.button_words_en])
	_expect(hud.body_en.contains("helicopter + "), "way home: the invite says what it pays: %s" % hud.body_en)
	hud.press(0)
	_expect(t.phase == Tajny.Phase.RUN and t.legs == ["shop"] and t.wallet.zl == Tajny.ADVANCE, "way home: to Kemal's by car, the advance paid once: %s" % [t.legs])
	_expect(t._earns_flight(), "way home: the helicopter is still to be earned")
	var spec := t.tasting_spec()
	_expect(spec["go"][1].contains("helicopter") and spec["go_btn"][1] == "LET'S FLY!" and not spec["keys"], "way home: the tasting's card says so: %s %s" % [spec["go"], spec["go_btn"]])
	t.legs.clear()
	t.stage = Tajny.Stage.TASTE
	t._save(Tajny.Saved.BOUGHT)
	t._palm_done({})
	_expect(t.legs == ["air"] and t.cp_at_grid == Tajny.Cp.TASTED and not hud.card_showing(), "way home: after the tasting he flies, TASTED saved first: %s" % [t.legs])
	t.won = true
	for came: Array in [["air", "fly_home"], ["race", "race_won"], ["", "home_won"]]:
		t._came = came[0]
		_expect(t.window_spec()["line"] == t.w(came[1]), "way home: his line at the window after '%s' is %s" % came)
	_heli_done(t)
	# The tasting skipped: one card says what comes.
	t = _heli_probe(0, hud, dlg)
	t.phase = Tajny.Phase.RUN
	t.stage = Tajny.Stage.TASTE
	t._palm_done({"skipped": true})
	_expect(t.legs.is_empty() and hud.card_showing() and hud.body_en.contains("helicopter") and hud.button_words_en == PackedStringArray(["LET'S FLY!"]),
			"way home: a skipped tasting briefs the flight: %s" % hud.body_en)
	hud.press(0)
	_expect(t.legs == ["air"], "way home: its button flies")
	_heli_done(t)
	# The game closed after the tasting, in the air or (an older build) in the race: he flies from where the player is.
	t = _heli_probe(Tajny.Saved.BOUGHT, hud, dlg)
	t.wallet.intro[Tajny.CP_KEY] = Tajny.Cp.TASTED
	t._load_run()
	t.resume_due = true
	t._free_t = Tajny.RESUME_SETTLE
	t._opening_resume()
	_expect(t.phase == Tajny.Phase.RUN and t.legs.is_empty() and t.stage == Tajny.Stage.TASTE and hud.button_words_en == PackedStringArray(["LET'S FLY!"]),
			"way home: a reopened game goes on with the flight, no drive back to the Palm: %s" % [t.legs])
	hud.press(0)
	_expect(t.legs == ["air"] and t.wallet.zl == 0, "way home: and flies, nothing paid again")
	_heli_done(t)
	# No place to land, and a replay: the race.
	t = _heli_probe(0, hud, dlg)
	t.kerb = false
	t._go_home()
	_expect(t.legs == ["grid"], "way home: no place to land, they race: %s" % [t.legs])
	t.legs.clear()
	t.kerb = true
	t.replay_run = true
	t._go_home()
	_expect(t.legs == ["grid"] and t.tasting_spec()["go"] == t.w("race_card"), "way home: a replay races")
	_heli_done(t)
	hud.free()
	dlg.free()


## The real first receipt pays and records the next step before it closes.
## The fresh choice and the earlier map handoff each use the receipt's own lifecycle.
func _receipt_job() -> void:
	var hud := Fakes.Hud.new()
	var dlg := Dialogue.new()
	root.add_child(hud)
	root.add_child(dlg)
	if dlg.lines.is_empty():
		dlg._ready()
	_poster_start(hud, dlg)
	for how: String in ["choice", "start", "unanswered", "closed", "stood", "drove", "no_map", "chase", "reload"]:
		var t := _heli_probe(0, hud, dlg)
		var w := t.wallet as SaveWallet
		w.intro.erase(First10.FIRST_WIN_KEY)
		var maps: Array[int] = []
		t.choose_on_map = func() -> bool:
			maps.append(1)
			return how != "no_map"
		var chase := [how == "chase"]
		var director := Activities.new()
		director.wallet = w
		director.player_world_block = func(_closing: Activity, _air_ok: bool) -> String: return "chase" if chase[0] else ""
		director.add(t)
		var jobs := Jobs.new()
		jobs.wallet = w
		jobs.hud = hud
		jobs._beacon = Node3D.new()
		jobs.add_child(jobs._beacon)
		jobs.courier = Jobs.CourierRace.new()
		jobs.add_child(jobs.courier)
		jobs._route = Jobs.RouteLine.new(null)
		director.add(jobs)
		var story := _retry_story(t, director)
		var guide := First10.new()
		guide.wallet = w
		guide.jobs = jobs
		if how == "choice":
			guide._boars = ChoiceBoars.new()
			guide.add_child(guide._boars)
		guide.setup(false, true, true)
		guide.link_tajny(t)
		var beats: Array[String] = []
		t.beat.connect(func(id: String, h: String, _at: float) -> void: beats.append(id + ":" + h))
		jobs.first_guided = true
		jobs.job = Jobs.Job.KEBAB
		jobs.phase = Activity.Phase.RUN
		jobs.end_how = "done"
		jobs._heat = 0.9
		jobs._order = {"first": true, "stand": 0, "name": "Saska Kępa", "customer": "Ania", "road": 1800.0}
		if how == "start":
			var map := Main.MapBuilder.new()
			t.add_child(map)
			t.map = map
			t.jobs = jobs
			jobs.stage = Jobs.Stage.DELIVER
			t._tick(0.25)
			_expect(not t._world.find_children("*", "", true, false).any(func(n: Node) -> bool: return n is Tajny.FirstFlight.Heli),
					"the first delivery adds no helicopter to the world")
		jobs.stage = Jobs.Stage.RESULT
		jobs._kebab_result()
		if how == "start":
			t._tick(0.25)
			_expect(not t._world.find_children("*", "", true, false).any(func(n: Node) -> bool: return n is Tajny.FirstFlight.Heli),
					"the first receipt adds no helicopter to the world")
		var at := "receipt (%s): " % how
		var paid := w.zl
		var saved := _opening_reload(w)
		_expect(paid > 0 and saved.zl == paid and saved.keep.has(Tajny.WIN_CALL_KEY) and not StoryArc.presented(saved.intro, StoryArc.TAJNY_KEY),
				at + "the pay and the owed call are saved while it is up, so a closed app gets his call")
		_expect(w.jobs.get("kebab", 0) == 1 and saved.jobs.get("kebab", 0) == 1,
				at + "exactly one kebab was paid and saved before the receipt closed")
		if how == "choice":
			_expect(jobs._opening.is_empty() and guide._first_receipt and guide._delivery_pending()
					and saved.intro.get(Wallet.DELIVERY_CHOICE_KEY) == First10.DeliveryPick.PENDING,
					at + "the paid receipt has a saved choice and no map action")
			_expect(hud.body_en.contains("PHONE UNLOCKED") == jobs.unlock_told and not hud.body_en.contains("The city is yours")
					and not hud.body_en.contains("wallet"), at + "short, as WHAT NEXT? follows: %s" % hud.body_en)
		elif how == "chase":
			_expect(hud.buttons == 1 and hud.body_en.contains("The city is yours") and not hud.body_en.contains("secret customer") and beats.is_empty(),
					at + "a chapter that can't start is not offered: %s" % hud.body_en)
		else:
			_expect(hud.button_words_en == PackedStringArray(["CHOOSE A MISSION"]) and hud.body_en.contains(str(t.w("receipt_map")[1]))
					and not hud.body_en.contains("The city is yours") and beats == ["tk_receipt:shown"], at + "it leads to the map: %s %s" % [hud.button_words_en, hud.body_en])
		_expect(guide.invites(), at + "the map hint waits")
		match how:
			"choice":
				hud.press(0)
				_expect(jobs.idle() and not guide._first_receipt and guide._delivery_pending() and maps.is_empty(),
						at + "receipt closes before any choice begins, with no map opened")
			"start", "unanswered":
				hud.press(0)
				_expect(jobs.idle() and maps.size() == 1 and t.idle() and w.keep.has(Tajny.WIN_CALL_KEY), at + "its button opens the map and uses nothing up")
				_expect(story.play_now(StoryArc.TAJNY_KEY), at + "START on his poster")
				t.map_closed()
				_expect(t.phase == Tajny.Phase.OFFER and hud.button_words_en[0] == "I'M IN" and not w.keep.has(Tajny.WIN_CALL_KEY)
						and not "tk_receipt:later" in beats and w.zl == paid, at + "opens his offer at once (phase %d, %s)" % [t.phase, beats])
				if how == "unanswered":
					for k in roundi((t.life_now() + 1.0) / 0.5):
						t._process(0.5)
					_expect(t.idle() and w.keep.get(RETRY_KEY, {}) == {"left": 90.0, "n": 0}, at + "an offer nobody answers keeps his call back")
				else:
					hud.press(0)
					_expect(t.phase == Tajny.Phase.RUN and w.zl == paid + Tajny.ADVANCE and not w.keep.has(RETRY_KEY), at + "the job runs, the advance paid once")
					_tick_tajny(t, 5.0)
					t.finish("quit")
					_tick_tajny(t, 120.0)
					_tick_story(story, 120.0)
					_expect(t.idle() and not beats.any(func(b: String) -> bool: return b.begins_with("tk_call")), at + "his call never rings after it: %s" % [beats])
			"closed", "stood":
				if how == "closed":
					hud.press(0)
				else:
					jobs._close_result()
				_expect(maps.size() == 1, at + "the map opens, also for a player who just stands there")
				t.map_closed()
				_expect(t.idle() and jobs.idle() and not w.keep.has(Tajny.WIN_CALL_KEY) and not guide._later_due and not guide.invites()
						and w.keep.get(RETRY_KEY, {}) == {"left": 90.0, "n": 0}, at + "another mission or none: he calls back, no second choice card")
				_expect(beats.slice(1) == ["tk_receipt:map", "tk_receipt:later"], at + "its beats: %s" % [beats])
				_tick_tajny(t, 60.0)
				_expect(t.idle(), at + "no call ten seconds after it")
				_tick_story(story, 90.0)
				_expect(t.phase == Tajny.Phase.RING and not t.w("ring_again")[1] in hud.body_en, at + "his first call is no \"me again\": %s" % hud.body_en)
			"drove", "no_map", "chase":
				if how == "no_map":
					hud.press(0)
				else:
					if how == "drove":
						t.car = HeldCar.new()
						t.car.vel = Vector3(9.0, 0.0, 0.0)
					jobs._close_result()
				chase[0] = false
				_expect(jobs.idle() and t.idle() and maps.size() == int(how == "no_map") and w.keep.has(Tajny.WIN_CALL_KEY), at + "no map: his call stays owed")
				if t.car != null:
					t.car.free()
					t.car = null
				_tick_tajny(t, Tajny.AFTER_WIN)
				_expect(t.phase == Tajny.Phase.RING and "tk_call:after_win" in beats, at + "he rings ten seconds later: %s" % [beats])
			"reload":
				hud.hide_card()
				var back := _opening_install(saved, hud, dlg)
				var again := Activities.new()
				again.wallet = saved
				again.opening_caller = back
				again.add(back)
				_tick_tajny(back, Tajny.AFTER_WIN + 1.0)
				_expect(back.phase == Tajny.Phase.RING and saved.zl == paid, at + "the game closed on the receipt: the money is there and he rings (phase %d, %s, %s)" % [back.phase, saved.keep, saved.intro])
				back._hide_own_card()
				back.free()
		hud.hide_card()
		saved.free()
		guide.free()
		story.free()
		jobs.free()
		_heli_done(t)
	hud.free()
	dlg.free()


## F 2026-12-26: START on his poster (story_quests.gd `play_now`) opens his offer with no ring; left unanswered he
## calls back once more. CONTINUE goes on from the saved stage and never pays the advance again.
func _poster_start(hud: CanvasLayer, dlg: Node) -> void:
	for how: String in ["go", "unanswered", "quit", "bought", "chase"]:
		var t := _heli_probe(0, hud, dlg)
		var w := t.wallet as SaveWallet
		var chase := [how == "chase"]
		var director := Activities.new()
		director.wallet = w
		director.player_world_block = func(_closing: Activity, _air_ok: bool) -> String: return "chase" if chase[0] else ""
		director.add(t)
		var story := _retry_story(t, director)
		var beats: Array[String] = []
		t.beat.connect(func(id: String, h: String, _at: float) -> void: beats.append(id + ":" + h))
		var at := "poster (%s): " % how
		var ok := story.play_now(StoryArc.TAJNY_KEY)
		if how == "chase":
			_expect(not ok and t.idle() and not StoryArc.presented(w.intro, StoryArc.TAJNY_KEY), at + "a refused START uses nothing up")
		else:
			_expect(ok and t.phase == Tajny.Phase.OFFER and hud.button_words_en[0] == "I'M IN"
					and not beats.any(func(b: String) -> bool: return b.begins_with("tk_call")), at + "START opens the offer, no ring: %s %s" % [hud.button_words_en, beats])
			_expect(not story.play_now(StoryArc.TAJNY_KEY) and t.phase == Tajny.Phase.OFFER, at + "a second START changes nothing")
		match how:
			"unanswered":
				for k in roundi((t.life_now() + 1.0) / 0.5):
					t._process(0.5)
				_expect(t.idle() and w.keep.get(RETRY_KEY, {}) == {"left": 90.0, "n": 0}, at + "nobody answers: his call back is kept: %s" % [w.keep])
				_tick_story(story, 90.0)
				_expect(t.phase == Tajny.Phase.RING, at + "he calls back after 90 s")
			"go", "quit", "bought":
				hud.press(0)
				_expect(t.phase == Tajny.Phase.RUN and w.zl == Tajny.ADVANCE and t.legs == ["shop"], at + "I'M IN drives, the advance paid: %d zł, %s" % [w.zl, t.legs])
				if how == "bought":
					t._save(Tajny.Saved.BOUGHT)
				t.finish("quit")
				_expect(t.idle() and int(w.intro.get(StoryArc.TAJNY_KEY, 0)) > 0, at + "QUIT keeps the stage the poster reads: %s" % [w.intro])
				if how != "go":
					_expect(story.play_now(StoryArc.TAJNY_KEY, true), at + "CONTINUE goes on")
					_expect(t.phase == Tajny.Phase.RUN and w.zl == Tajny.ADVANCE and int(w.intro.get(StoryArc.TAJNY_KEY, 0)) == (2 if how == "bought" else 1),
							at + "it runs from its stage, the advance paid once: %d zł" % w.zl)
		t._hide_own_card()
		story.free()
		_heli_done(t)


func _checkpoint_callback() -> void:
	var hud := Fakes.Hud.new()
	var dlg := Dialogue.new()
	root.add_child(hud)
	root.add_child(dlg)
	var w := SaveWallet.new()
	First10.prepare_career(w)
	w.intro[First10.FIRST_WIN_KEY] = Wallet.FIRST_WIN_SKIPPED
	var t := _opening_install(w, hud, dlg, CallbackProbe.new())
	var director := Activities.new()
	director.wallet = w
	director.add(t)
	_expect(t.call_now(), "Kebabulo can offer his chapter")
	var chapter := "%d/%d" % [StoryArc.number(StoryArc.TAJNY_KEY), StoryArc.ids().size()]
	_expect(chapter in hud.body and chapter in hud.body_en, "the call shows the chapter count in both languages")
	hud.press(0)
	_expect(t.phase == Tajny.Phase.RUN and t.saved == Tajny.Saved.TAKEN and w.zl == Tajny.ADVANCE,
			"one press starts the chapter, saves its checkpoint and pays the advance")
	_expect(director.abort(), "the player can quit at the checkpoint")
	t.vehicle = func() -> Array: return [Vector3.ZERO, 30.0, false]
	_tick_tajny(t, 600.0)
	_expect(t.idle() and director.inbox().is_empty() and t.rings_for(StoryArc.TAJNY_KEY),
			"a quit checkpoint stays available for a manual callback without an automatic redial")
	var story := preload("res://scripts/story_quests.gd").new()
	story.wallet = w
	story.bind_opening(t.call_now)
	_expect(story.phone_story([], []).action == "resume" and story.callback(StoryArc.TAJNY_KEY) and t.phase == Tajny.Phase.OFFER,
			"STORY resumes the unfinished checkpoint through its offer")
	_expect(hud.body == t.w("offer_taken")[0] and hud.body_en == t.w("offer_taken")[1],
			"the resumed offer acknowledges the advance in both languages")
	hud.press(0)
	_expect(t.phase == Tajny.Phase.RUN and t.saved == Tajny.Saved.TAKEN and w.zl == Tajny.ADVANCE,
			"accepting the callback resumes without another advance")
	story.free()
	t.free()
	w.free()
	dlg.free()
	hud.free()


## Round-trip a visible ring, an answered offer, and a partially spent retry clock.
func _retry_restart() -> void:
	var hud := Fakes.Hud.new()
	var dlg := Dialogue.new()
	root.add_child(hud)
	root.add_child(dlg)
	for state: String in ["ring", "retry_ring", "offer", "callback", "refused", "expired", "displaced", "missed"]:
		var w := SaveWallet.new()
		First10.prepare_career(w)
		w.intro[First10.FIRST_WIN_KEY] = Wallet.FIRST_WIN_SKIPPED
		var t := _opening_install(w, hud, dlg)
		var director := Activities.new()
		director.wallet = w
		director.add(t)
		var story := _retry_story(t, director)
		if state == "callback":
			t.queue_win_call()
			_expect(story.callback("tajny") and t.phase == Tajny.Phase.RING and not w.keep.has(Tajny.WIN_CALL_KEY),
					"manual CALL rings and consumes the pending first-win call")
			hud.press(1)
			_expect(t.declines == 0 and not w.keep.has(RETRY_KEY), "declining the first manual callback spends no refusal and creates no retry")
		else:
			var writes := w.saved.size()
			_expect(t.call_now(), "the initial ring was shown")
			var ring_save := _opening_reload(w)
			_expect(w.saved.size() == writes + 1 and StoryArc.presented(ring_save.intro, "tajny")
					and ring_save.keep.get(RETRY_KEY, {}) == {"left": 90.0, "n": 0},
					"the first visible AUTO ring saves exposure and retry entitlement in one write")
			ring_save.free()
		match state:
			"retry_ring":
				hud.press(1)
				_tick_story(story, 90.0)
				_expect(t.phase == Tajny.Phase.RING and w.keep.get(RETRY_KEY, {}).get("n") == 1,
						"the first visible re-ring is recorded before an answer")
				_expect(t.w("ring_again")[1] in hud.body_en and "helicopter" in hud.body_en,
						"the re-ring has new words and still promises the helicopter: %s" % hud.body_en)
			"offer", "expired":
				t.open_offer_now()
				if state == "expired":
					t._process(t.life_now() + 0.1)
			"refused":
				hud.press(1)
				_tick_story(story, 35.0)
				w.save()
			"displaced":
				t.set_aside()
			"missed":
				t._process(t.life_now() + 0.1)
		var back := _opening_reload(w)
		hud.hide_card()
		story.free()
		t.free()
		w.free()
		t = _opening_install(back, hud, dlg)
		director = Activities.new()
		director.wallet = back
		director.add(t)
		director.restore_story_miss()
		story = _retry_story(t, director)
		_expect(StoryArc.presented(back.intro, "tajny") and t.declines == (1 if state in ["refused", "retry_ring"] else 0),
				"%s restart preserves exposure and refusal history" % state)
		if state == "callback":
			_tick_story(story, 180.0)
			_expect(t.idle() and not back.keep.has(RETRY_KEY), "an exposed manual call stays SMS only on restart")
		else:
			var left := 55.0 if state == "refused" else 90.0
			_expect(back.keep.get(RETRY_KEY, {}).get("left") == left, "%s restart preserves the remaining retry delay" % state)
			_tick_story(story, left - 0.25)
			_expect(t.idle(), "%s restart does not ring before the remaining eligible time" % state)
			_tick_story(story, 0.25)
			_expect(t.phase == Tajny.Phase.RING, "%s restarts to a re-ring on schedule" % state)
			if state == "retry_ring":
				_expect(t.phase == Tajny.Phase.RING and not back.keep.has(RETRY_KEY),
						"restarting during the first re-ring preserves its spent attempt")
				_expect(t.w("ring_last")[1] in hud.body_en, "the second re-ring has its own words: %s" % hud.body_en)
			if state == "missed":
				t._process(t.life_now() + 0.1)
				_expect(director.inbox().size() == 1, "a missed re-ring replaces the restored badge")
				_tick_story(story, 90.0)
				_expect(t.phase == Tajny.Phase.RING, "a missed re-ring allows the second re-ring")
				t._process(t.life_now() + 0.1)
				_tick_story(story, 180.0)
				_expect(t.idle() and director.inbox().size() == 1 and not back.keep.has(RETRY_KEY),
						"three misses leave one badge and SMS only")
		story.free()
		t.free()
		back.free()
		hud.hide_card()
	dlg.free()
	hud.free()


func _retry_story(t: Tajny, director: Activities) -> Stories:
	director.opening_caller = t
	var story := Stories.new()
	story.wallet = t.wallet
	story.hud = t.hud
	story.vehicle = t.vehicle
	story.bind_opening(t.call_now)
	story.bind_director(director, null, null)
	return story


func _tick_story(story: Stories, seconds: float) -> void:
	for tick in roundi(seconds / 0.25):
		story._process(0.25)


## A genuine missed call retains its original age through Wallet round trips.
func _invitation_restart() -> void:
	var hud := Fakes.Hud.new()
	var dlg := Dialogue.new()
	root.add_child(hud)
	root.add_child(dlg)
	if dlg.lines.is_empty():
		dlg._ready()
	var w := SaveWallet.new()
	First10.prepare_career(w)
	w.intro[First10.FIRST_WIN_KEY] = Wallet.FIRST_WIN_PAID
	var t := _opening_install(w, hud, dlg)
	var director := Activities.new()
	director.wallet = w
	director.wall_now = func() -> float: return 1000.0
	director.add(t)
	t.call_now()
	t._process(t.life_now() + 0.1)
	_expect(director.inbox().size() == 1 and t.declines == 0, "only a genuine unanswered ring creates a miss")
	t.vehicle = func() -> Array: return [Vector3.ZERO, 30.0, true]
	_expect(not director.take_from_inbox(t.tag, StoryArc.TAJNY_KEY) and t.idle() and director.inbox().size() == 1,
			"a callback in flight leaves the missed call available")
	var back := _opening_reload(w)
	t.free()
	w.free()
	var age := [Activities.OfferSlot.INBOX_LIFE - 1.0]
	director = Activities.new()
	director.wallet = back
	director.wall_now = func() -> float: return 1000.0 + age[0]
	director.now = func() -> float: return age[0]
	director.restore_story_miss()
	_expect(director.inbox().size() == 1, "the restored miss is still live at 299 seconds")
	age[0] += 1.0
	_expect(director.inbox().is_empty() and StoryArc.presented(back.intro, "tajny"), "expiry clears the badge and keeps the SMS")
	var again := _opening_reload(back)
	director.wallet = again
	director.restore_story_miss()
	_expect(director.inbox().is_empty(), "an expired miss cannot return on another restart")
	again.free()
	back.free()
	dlg.free()
	hud.free()


## Corrupt invitation data falls back to the ordinary eligible driving timer.
func _malformed_invitation() -> void:
	var hud := Fakes.Hud.new()
	var dlg := Dialogue.new()
	root.add_child(hud)
	root.add_child(dlg)
	var fractional_negative := {"remaining": -0.5, "spent": false, "released": false, "unresolved": false, "missed_at": 0.0}
	for invalid: Variant in [12, {"remaining": []}, {"spent": true}, fractional_negative]:
		var w := SaveWallet.new()
		First10.prepare_career(w)
		w.keep_set(Tajny.INVITATION_KEY, invalid)
		var back := _opening_reload(w)
		w.free()
		var t := _opening_install(back, hud, dlg)
		var director := Activities.new()
		director.add(t)
		_expect(not back.keep.has(Tajny.INVITATION_KEY) and is_finite(t._due), "a malformed invitation is discarded on load")
		t.vehicle = func() -> Array: return [Vector3.ZERO, 30.0, false]
		_tick_tajny(t, Tajny.CALL_AT.y + 1.0)
		_expect(t.phase == Tajny.Phase.RING and t.declines == 0, "eligible driving still reaches Kebabulo's automatic call")
		hud.hide_card()
		t.free()
		back.free()
	dlg.free()
	hud.free()


func _opening_install(w: Wallet, hud: CanvasLayer, dlg: Node, activity: Tajny = null) -> Tajny:
	var t: Tajny = activity if activity != null else Tajny.new()
	var ctx := Main.GameCtx.new()
	var world := Node3D.new()
	ctx.world = world
	ctx.flags = {"tajny_flag": "", "autopilot": false}
	ctx.settings = Main.Settings.new()
	ctx.settings.tajny = false
	ctx.wallet = w
	ctx.hud = hud
	ctx.dialogue = dlg
	ctx.graph = Main.LaneGraph.new({"nodes": [], "scc": [], "edges": [], "ctrl": []}, null)
	ctx.traffic = Node3D.new()
	ctx.crowds = Node.new()
	ctx.vehicle = func() -> Array: return [Vector3.ZERO, 0.0, false]
	root.add_child(t)
	_expect(t.install(ctx) and t.on, "a retained DEV preference cannot disable the production opening")
	t.add_child(world)
	t.add_child(ctx.traffic)
	t.add_child(ctx.crowds)
	t.setup(world)
	_expect(is_instance_valid(ctx.settings) and t.active, "opening fixture reaches setup with its reference-counted settings")
	t.set_process(false)
	return t


func _opening_reload(w: SaveWallet) -> SaveWallet:
	var data := ConfigFile.new()
	_expect(data.parse(w.written_config) == OK, "the last committed invitation snapshot round-trips")
	var back := SaveWallet.new()
	back.written_config = w.written_config
	back.zl = int(data.get_value("wallet", "zl"))
	for key: String in (data.get_section_keys("intro") if data.has_section("intro") else PackedStringArray()):
		back.intro[key] = data.get_value("intro", key)
	for key: String in (data.get_section_keys("keep") if data.has_section("keep") else PackedStringArray()):
		back.keep[key] = data.get_value("keep", key)
	for key: String in (data.get_section_keys("jobs") if data.has_section("jobs") else PackedStringArray()):
		back.jobs[key] = data.get_value("jobs", key)
	return back


## Just drive leaves a street scene pending until it is seen or the scheduler drops it.
func _drive_treat_reload() -> void:
	for seen: bool in [true, false]:
		var w := SaveWallet.new()
		var t := Tajny.new()
		root.add_child(t)
		t.set_process(false)
		t.wallet = w
		t._win_ring_at = 0.0
		t.drive_picked()
		t.free()
		var back := _opening_reload(w)
		w.free()
		var street := CrashScenes.new()
		street.wallet = back
		street.setup(13)
		var request := street._active_promise()
		if request == null:
			_expect(false, "Just drive asks again for its street scene on reload")
			street.free()
			back.free()
			continue
		var pending := request.kinds
		_expect(pending.size() == Tajny.TREAT.size() and pending.all(func(kind: String) -> bool: return kind in Tajny.TREAT),
				"Just drive asks again for its street scene on reload")
		if seen:
			street.scene = {"kind": Tajny.TREAT[0], "mid": Vector2.ZERO, "street_promise": request}
			street._recency.reset_action()
			street._observe(true, 2.0)
		else:
			# No pavement in this fixture, so the scheduler drops unavailable skits.
			street._due_kind(false)
		_expect(not bool(street.moment_status()["small_owed"]), "the resolved street scene leaves the live queue")
		street.free()
		var resolved := _opening_reload(back)
		back.free()
		var again := CrashScenes.new()
		again.wallet = resolved
		again.setup(13)
		_expect(not bool(again.moment_status()["small_owed"]), "a %s promise stays cleared on reload" % ("seen" if seen else "dropped"))
		again.free()
		resolved.free()


## A pull-over freezes the Palm leg's warmth and its one-time street scene crossing.
func _palm_heat() -> void:
	var w := SaveWallet.new()
	var hud := Fakes.Hud.new()
	var dlg := Dialogue.new()
	root.add_child(dlg)
	var t := _probe(w, hud, dlg)
	var street := Street.new()
	root.add_child(street)
	street.add_to_group("street_scenes")
	var jobs := Jobs.new()
	t.jobs = jobs
	t.stage = Tajny.Stage.TO_PALM
	t._palm_kerb = {"ring": Vector3.ZERO}
	t.bribe = 1
	t.vehicle = func() -> Array: return [Vector3(1500, 0, 0), 60.0, false]
	t._bag_t = Tajny.PALM_TREAT_AT - 0.25
	jobs.heat_frozen = true
	t._run_tick(0.5)
	_expect(t._bag_t < Tajny.PALM_TREAT_AT and street.asked.is_empty(), "a pull-over freezes the bag and holds its street scene")
	jobs.heat_frozen = false
	t._run_tick(0.25)
	_expect(t._bag_t == Tajny.PALM_TREAT_AT and street.asked == [Tajny.PALM_TREAT], "the resumed clock requests the scene at the crossing")
	jobs.heat_frozen = true
	t._run_tick(1.0)
	jobs.heat_frozen = false
	t._run_tick(0.5)
	_expect(t._bag_t == Tajny.PALM_TREAT_AT + 0.5 and street.asked == [Tajny.PALM_TREAT], "the threshold never repeats across a second hold")
	street.free()
	t.free()
	jobs.free()
	dlg.free()
	hud.free()
	w.free()


func _quit_palm_treat() -> void:
	for just_drive: bool in [false, true]:
		var w := SaveWallet.new()
		var hud := Fakes.Hud.new()
		var dlg := Dialogue.new()
		root.add_child(dlg)
		var t := _probe(w, hud, dlg)
		var street := CrashScenes.new()
		root.add_child(street)
		street.set_process(false)
		street.add_to_group("street_scenes")
		street.wallet = w
		if just_drive:
			w.keep[Tajny.DRIVE_TREAT_KEY] = true
		street.setup(13)
		t.stage = Tajny.Stage.TO_PALM
		t._palm_kerb = {"ring": Vector3.ZERO}
		t.bribe = 1
		t.vehicle = func() -> Array: return [Vector3(1500, 0, 0), 60.0, false]
		t._bag_t = Tajny.PALM_TREAT_AT - 0.25
		t._run_tick(0.25)
		_expect(bool(street.moment_status()["small_owed"]), "the Palm drive has promised a scene")
		t.abort()
		var request := street._active_promise()
		_expect(bool(street.moment_status()["small_owed"]) == just_drive
				and (request == null or request.owner == Tajny.DRIVE_TREAT_OWNER)
				and bool(w.keep.get(Tajny.DRIVE_TREAT_KEY, false)) == just_drive,
				"quitting the Palm drive should withdraw only its own scene (Just drive %s)" % just_drive)
		street.free()
		t.free()
		dlg.free()
		hud.free()
		w.free()


## The locked chip explains the reward, QUESTS can call for the job, and the first clear's card flies.
func _helicopter_promise() -> void:
	var live_hud := Hud.new()
	var dlg := Dialogue.new()
	root.add_child(live_hud)
	root.add_child(dlg)
	var w := SaveWallet.new()
	First10.prepare_career(w)
	w.intro[First10.FIRST_WIN_KEY] = Wallet.FIRST_WIN_SKIPPED
	var t := _opening_install(w, live_hud, dlg, CallbackProbe.new())
	var director := Activities.new()
	director.wallet = w
	director.add(t)
	var story := _retry_story(t, director)
	story.opening_available = First10.phone_available.bind(w)
	live_hud.flight_access = First10.heli_available.bind(w)
	live_hud.set_vehicle_shown(First10.phone_available(w))
	_expect(t.fly_now.is_valid() and story.playable(StoryArc.TAJNY_KEY), "after the first delivery the job can be taken while HELI is locked")
	live_hud._vehicle_button.pressed.emit()
	_expect(t.idle() and not live_hud.card_showing() and not live_hud.call_showing(), "locked HELI never rings an available Kebabulo")
	_expect(live_hud.toast_is(str(live_hud._toast_item.get("text_pl", ""))) and "from the map" in str(live_hud._toast_item.get("text_en", "")),
			"locked HELI points to Kebabulo's job on the map")
	live_hud.clear_all()
	if t.idle():
		_expect(story.start(StoryArc.TAJNY_KEY) and t.phase == Tajny.Phase.RING, "QUESTS still rings Kebabulo")
	_expect("helicopter" in str(t._ring_hook(StoryArc.TAJNY_KEY)[1]) and "śmigłowiec" in str(t._ring_hook(StoryArc.TAJNY_KEY)[0]),
			"Kebabulo's call promises the helicopter in both languages")
	_expect(t.answer_now(), "Kebabulo's job can still be taken")
	w.intro[Wallet.LEGACY_FLIGHT] = 1
	_expect(not str(t._ring_hook(StoryArc.TAJNY_KEY)[1]).contains("helicopter") and not str(t._offer_card()["body"][1]).contains("helicopter"),
			"a save that already flies gets no promise")
	story.free()
	t.free()
	w.free()
	live_hud.free()
	# The card's four answers: LECĘ, GRAJ 2/7, WSZYSTKIE ZADANIA and the ✕ (JEŻDŻĘ).
	var hud := Fakes.Hud.new()
	root.add_child(hud)
	for answer: int in [0, 1, 2, 3]:
		w = SaveWallet.new()
		w.intro[Tajny.STAGE_KEY] = Tajny.Saved.BOUGHT
		w.intro[Tajny.CP_KEY] = Tajny.Cp.RACED
		w.intro[Tajny.WON_KEY] = 1
		t = _tajny(w, hud, dlg)
		var done: Array[String] = []
		t.fly_now = func() -> void: done.append("fly" if t.idle() else "fly in the run")
		t.handoff_ready = func(_id: String, _a: Activity) -> bool: return true
		t.handoff_to = func(id: String, now: bool) -> bool:
			done.append("%s %s" % [id, "now" if now else "later"])
			return true
		t.handoff_quests = func(_id: String) -> void: done.append("quests")
		t._load_run()
		t.phase = Tajny.Phase.IDLE
		t._free_t = Tajny.RESUME_SETTLE
		t._opening_resume()
		t._window_ui._close()
		_expect(hud.button_words == PackedStringArray(["LECĘ!|FLY NOW", "GRAJ 2/7|PLAY 2/7", "WSZYSTKIE ZADANIA|ALL QUESTS"])
				and bool(hud.card_ticket.get("gold", false)) and hud.card_close() == 3,
				"the card that opens the helicopter flies first: %s, ✕ %d" % [hud.button_words, hud.card_close()])
		_expect(hud.body_en.contains("Free flight") and hud.body.contains("wolny lot"),
				"the card that opens the helicopter says it is free flight: %s" % hud.body_en)
		if answer == 3:
			hud.press_card_close()
		else:
			hud.press(answer)
		await process_frame
		done.sort()
		var want: Array = [["fly", "tesla later"], ["tesla now"], ["quests", "tesla later"], ["tesla later"]][answer]
		_expect(done == want and t.idle(), "answer %d on the helicopter card: %s, wanted %s" % [answer, done, want])
		t.queue_free()
		w.free()
	dlg.free()
	hud.free()


## The opening's idle clock for `seconds`, half a second a look (`_idle_tick` counts its own halves).
func _tick_tajny(t: Tajny, seconds: float) -> void:
	var n := roundi(seconds / 0.5)
	for k in n:
		t._played += 0.5
		t._idle_tick(0.5)


## Astra critique #3, #4, #13: the payoff settles in one save; the checkpoints; the bribe's choice.
func _settlement() -> void:
	var dlg := Dialogue.new()
	root.add_child(dlg)
	if dlg.lines.is_empty():
		dlg._ready()
	var hud := Fakes.Hud.new()
	root.add_child(hud)
	# Resume from the race, take the receipt and dismiss CO DALEJ through the real Activity kit.
	var receipt_paths: Array[String] = []
	for race_won: bool in [false, true]:
		var w := Wallet.new()
		w.path = "user://check_tajny_receipt_%d_%d.cfg" % [OS.get_process_id(), int(race_won)]
		receipt_paths.append(w.path)
		w.set_run_origin("tajny", 3, 5)
		w.intro[Tajny.STAGE_KEY] = Tajny.Saved.BOUGHT
		w.intro[Tajny.CP_KEY] = Tajny.Cp.RACED
		w.intro[Tajny.WON_KEY] = int(race_won)
		w.intro[Tajny.GRADE_KEY] = 94
		var t := _tajny(w, hud, dlg)
		var director := Activities.new()
		director.wallet = w
		director.add(t)
		var stats := PlayStats.new()
		stats.state_path = ""
		stats._launch.ordinal = 4
		stats.mode = PlayStats.Mode.LOG
		stats.watch({"activities": director, "wallet": w})
		var payouts: Array[String] = []
		w.job_paid.connect(func(kind: String) -> void: payouts.append(kind))
		t._load_run()
		_expect(t.cp == Tajny.Cp.RACED and t.won == race_won and is_equal_approx(t.grade, 9.4),
				"the race checkpoint restores the winner and grade")
		t.phase = Tajny.Phase.IDLE
		t._free_t = Tajny.RESUME_SETTLE
		t._opening_resume()
		var commits := stats.tracked.filter(func(e: Dictionary) -> bool: return e.event == "run_commit")
		_expect(commits.size() == 1 and commits[0].props.source == "restore" and commits[0].props.origin_run == 5
				and commits[0].props.origin_launch == 3 and not commits[0].props.deliberate, "one restored opening")
		_expect(t.stage == Tajny.Stage.PAYOFF and t.step == "slap", "raced, then closed: resume at SZYBA")
		_expect(t.window_spec()["line"] == t.w("home_won" if race_won else "race_lost"), "closed at SZYBA: his line fits a drive and a flight")
		_expect(not StoryArc.is_gold(StoryArc.TAJNY_KEY, w.intro) and w.zl == 0, "the receipt has yet to settle the race")
		var prior_writes := w.write_count()
		t._window_ui._close()
		var reloaded := preload("res://scripts/wallet.gd").new()
		reloaded.path = w.path
		reloaded.load_save()
		var saved_intro := reloaded.intro
		var medal := "gold" if race_won else "silver"
		_expect(w.write_count() == prior_writes + 1 and reloaded.zl == Tajny.PAY
				and int(saved_intro.get(Tajny.STAGE_KEY, 0)) == Tajny.Saved.DONE
				and reloaded.loaded_version == Wallet.VERSION and saved_intro.has(StoryArc.DONE_KEY + StoryArc.TAJNY_KEY)
				and saved_intro.has(Tajny.ADVANCE_USED) and not StoryArc.is_skipped(StoryArc.TAJNY_KEY, saved_intro)
				and StoryArc.is_gold(StoryArc.TAJNY_KEY, saved_intro) == race_won,
				"one receipt write carries pay, DONE and %s: %s" % [medal, saved_intro])
		var banks := stats.tracked.filter(func(e: Dictionary) -> bool: return e.event == "run_bank")
		_expect(banks.size() == 1 and banks[0].props.medal == medal and banks[0].props.zl == Tajny.PAY
				and banks[0].props.origin_run == 5 and not reloaded.keep.has("run_origin"), "opening bank on receipt")
		_expect(t.step == "next" and hud.card_showing(), "CO DALEJ waits for a tap")
		_expect(hud.card == "HELI ODBLOKOWANY", "the first clear's card is headed by the helicopter: %s" % hud.card)
		_expect(StoryArc.presented(reloaded.intro, "tesla") and not StoryArc.may_invite(reloaded, "tesla"),
				"restarting at JUST DRIVE preserves Bartek's SMS and suppresses his own clock")
		_expect(not Tajny.is_due(reloaded) and not Tajny.resumes(int(saved_intro.get(Tajny.STAGE_KEY, 0)))
				and not saved_intro.has(Tajny.CP_KEY), "closing at the receipt keeps the result settled")
		reloaded.free()
		t._window_done({})
		hud.press(1)
		hud.press(1)
		_expect(StoryArc.presented(w.intro, "tesla") and not StoryArc.may_invite(w, "tesla"),
				"JUST DRIVE leaves the current successor manual-only")
		_expect(w.zl == Tajny.PAY and payouts == ["tajny"] and w.write_count() == prior_writes + 1
				and stats.tracked.filter(func(e: Dictionary) -> bool: return e.event == "run_bank") == banks,
				"one payout and progression signal even if the receipt or dismissal repeats")
		var chapters := stats.tracked.filter(func(e: Dictionary) -> bool: return str(e["event"]).begins_with("chapter_"))
		_expect(chapters.size() == 2 and chapters[0]["event"] == "chapter_start"
				and chapters[1]["event"] == "chapter_done" and chapters[0]["props"]["id"] == "tajny"
				and chapters[1]["props"]["id"] == "tajny" and chapters[1]["props"]["result"] == medal,
				"one Tajny chapter start and one %s end: %s" % [medal, chapters])
		t._window_ui.queue_free()
		t.queue_free()
		stats.free()
		w.free()
	# Both fixtures have written. A second receipt must leave the first readable.
	for i: int in receipt_paths.size():
		var receipt := Wallet.new()
		receipt.path = receipt_paths[i]
		receipt.load_save()
		_expect(receipt.zl == Tajny.PAY and StoryArc.is_gold(StoryArc.TAJNY_KEY, receipt.intro) == (i == 1),
				"receipt fixture %d keeps its own medal after both writes" % i)
		for scratch: String in [receipt.path, receipt.path + ".tmp"]:
			if FileAccess.file_exists(scratch):
				_expect(DirAccess.remove_absolute(ProjectSettings.globalize_path(scratch)) == OK,
						"remove receipt fixture %d at teardown" % i)
		receipt.free()
	# SaveWallet.pay saves at once; the real wallet.gd `pay` must too, or the one-save settle above
	# proves nothing for the game.
	var wsrc := FileAccess.get_file_as_string("res://scripts/wallet.gd")
	var at := wsrc.find("\nfunc pay(")
	var body := wsrc.substr(at, wsrc.find("\nfunc ", at + 1) - at) if at >= 0 else ""
	_expect(body.contains("\tsave()"), "wallet.gd pay() saves in the same call (the settle-then-pay write relies on it)")
	# A skipped tasting records the checkpoint and grade before Kebabulo's briefing.
	var g := SaveWallet.new()
	var t3 := _tajny(g, hud, dlg)
	t3.stage = Tajny.Stage.TASTE
	t3.grade = 8.7
	t3._palm_done({"skipped": true})
	_expect(int(g.intro.get(Tajny.CP_KEY, -1)) == Tajny.Cp.TASTED and int(g.intro.get(Tajny.GRADE_KEY, 0)) == 87,
			"the tasting's end saves its checkpoint and grade: %s" % [g.intro])
	_expect(t3.step == "race_call" and hud.card_showing(), "P08: a skipped tasting gets Kebabulo's race briefing card (step %s)" % t3.step)
	t3._hide_own_card()
	t3.queue_free()
	# The bribe: the choice in the save that carries the money.
	var b := SaveWallet.new()
	var t4 := _tajny(b, hud, dlg)
	t4._bribe_answer(0)
	var with_money: Dictionary = b.saved.back() if not b.saved.is_empty() else {}
	_expect(int(with_money.get("zl", 0)) == Tajny.BRIBE and int((with_money.get("intro", {}) as Dictionary).get(Tajny.BRIBE_KEY, 0)) == 1,
			"the bribe's 100 zł and the choice are one save (it could be offered and paid again): %s" % [with_money])
	t4._bribe_answer(1)
	_expect(int(b.intro.get(Tajny.BRIBE_KEY, 0)) == 2 and int((b.saved.back()["intro"] as Dictionary).get(Tajny.BRIBE_KEY, 0)) == 2, "showing it to the camera is saved too")
	t4.queue_free()
	for sw: Node in [g, b]:
		sw.free()
	hud.queue_free()
	dlg.queue_free()


## The opening in a run with a save, a HUD and the words; no map.
func _tajny(w: Node, hud: CanvasLayer, dlg: Node) -> Tajny:
	var t := Tajny.new()
	root.add_child(t)
	t.set_process(false)
	t.wallet = w
	t.hud = hud
	t.dialogue_node = dlg
	t.saved = int(w.intro.get(Tajny.STAGE_KEY, 0)) as Tajny.Saved
	t.phase = Tajny.Phase.RUN
	t.active = true
	t._porsza = Node3D.new()
	t.add_child(t._porsza)
	t._beacon = Tajny.Beacon.new()
	t.add_child(t._beacon)
	t._beacon.setup(Tajny.COLOUR, Tajny.DARK)
	return t


## P08 (2026-12-12): one entry per stop, the race call on the tasting's card, restores that never spend
## again, the bribe's mark on the payoff.
func _stops() -> void:
	var dlg := Dialogue.new()
	root.add_child(dlg)
	if dlg.lines.is_empty():
		dlg._ready()
	var hud := Fakes.Hud.new()
	root.add_child(hud)
	# Ground-only stops, including the Palm's landmark radius. Kemal opens directly at the stop.
	var w0 := SaveWallet.new()
	var t := _probe(w0, hud, dlg)
	var vehicle := [Vector3(0, 30, 0), 0.0, true]
	t.vehicle = func() -> Array: return vehicle
	t.phase = Tajny.Phase.IDLE
	_expect(not t.call_now() and t.idle() and not hud.card_showing(), "QUESTS can't call Kebabulo from a helicopter")
	t.phase = Tajny.Phase.RUN
	var first_offer: Array = t._offer_card()["body"]
	t._begin()
	_expect(w0.saved.size() == 1 and w0.saved[0]["zl"] == Tajny.ADVANCE
			and w0.saved[0]["intro"].get(Tajny.STAGE_KEY) == Tajny.Saved.TAKEN
			and w0.saved[0]["intro"].has(Tajny.ADVANCE_USED),
			"accepting the chapter saves TAKEN with the advance in one write")
	var repeat_offer: Array = t._offer_card()["body"]
	_expect(repeat_offer != first_offer and str(repeat_offer[0]).contains("już") and str(repeat_offer[1]).contains("already sent"),
			"AS06: TAKEN acknowledges the previous BLIP advance in both languages")
	_expect(str(first_offer[0]).contains("50 zł") and str(first_offer[1]).contains("50 zł"),
			"AS06: a fresh offer still promises the advance")
	t._begin()
	_expect(w0.saved.size() == 1 and w0.zl == Tajny.ADVANCE, "resuming TAKEN does not pay the advance again")
	t.stage = Tajny.Stage.TO_SHOP
	t._shop_kerb = {"ring": Vector3.ZERO}
	t._target = Vector3.ZERO
	t._shop_other = Vector2(0, 20)
	t._run_tick(Tajny.HOLD)
	_expect(t.stands == 0 and t.stage == Tajny.Stage.TO_SHOP, "hovering over Kemal does not count as a stop")
	vehicle.assign([Vector3(0, 0, 40), 0.0, false])
	t._run_tick(Tajny.HOLD)
	_expect(t.stands == 0, "a stop 20 m from Kemal's other side is no arrival")
	vehicle.assign([Vector3(0, 0, 30), 0.0, false])  # level with him, across the street
	t._run_tick(Tajny.HOLD)
	t._counter()
	_expect(t.stands == 1 and t.stage == Tajny.Stage.COUNTER and not hud.card_showing(),
			"the stop at Kemal's opens the stand once with no card first (stands %d, card %s)" % [t.stands, hud.card_showing()])
	var order := {"dish": 2, "price": 20}
	t._commit_stand_order(order)
	t._stand_done(order)
	_expect(w0.saved.size() == 2 and w0.saved.back()["zl"] == Tajny.ADVANCE - 20
			and w0.saved.back()["intro"].get(Tajny.STAGE_KEY) == Tajny.Saved.BOUGHT
			and w0.saved.back()["intro"].get(Tajny.DISH_KEY) == 2,
			"buying at Kemal's saves the debit, checkpoint and order in one write")
	t.stage = Tajny.Stage.TO_PALM
	t._palm_kerb = {"ring": Vector3.ZERO}
	vehicle.assign([Vector3(Tajny.PALM.x, 30, Tajny.PALM.y), 0.0, true])
	t._run_tick(Tajny.HOLD)
	_expect(not "taste" in t.legs, "hovering above the Palm does not start the tasting")
	vehicle[2] = false
	t._run_tick(Tajny.HOLD)
	_expect(t.legs.back() == "taste", "a ground stop near the Palm counts as arrival")
	t.queue_free()
	# The livestream's card carries the race call; its button goes to the grid with TASTED saved first.
	var t1 := Tajny.new()
	t1.dialogue_node = dlg
	var spec := t1.tasting_spec()
	_expect((spec.get("go", []) as Array).size() == 2 and str(spec["go"][0]).contains("Kemal") and (spec.get("go_btn", []) as Array).size() == 2,
			"the RECENZJA card is handed the race call and its button: %s" % [spec.get("go")])
	t1.free()
	var w1 := SaveWallet.new()
	var t2 := _probe(w1, hud, dlg)
	t2.stage = Tajny.Stage.TASTE
	t2._palm_done({})
	_expect(t2.legs == ["grid"] and t2.cp_at_grid == Tajny.Cp.TASTED and not hud.card_showing(),
			"after the card the grid, TASTED saved before the countdown, no second card (legs %s, cp %d)" % [t2.legs, t2.cp_at_grid])
	t2.queue_free()
	# A restore from each checkpoint goes on from there and never spends or pays the advance again.
	for at: int in [Tajny.Cp.BOUGHT, Tajny.Cp.TASTED, Tajny.Cp.RACED]:
		var w := SaveWallet.new()
		w.zl = 70
		w.intro = {Tajny.STAGE_KEY: Tajny.Saved.BOUGHT, Tajny.CP_KEY: at, Tajny.DISH_KEY: 1, Tajny.GRADE_KEY: 88}
		var r := _probe(w, hud, dlg)
		r.palm_kerb = {"ring": Vector3.ZERO, "heading": Vector2.UP}
		r._porsza = Node3D.new()
		r.add_child(r._porsza)
		r._beacon = Tajny.Beacon.new()
		r.add_child(r._beacon)
		r._beacon.setup(Tajny.COLOUR, Tajny.DARK)
		r._load_run()
		r._begin()
		var want := "payoff_false" if at == Tajny.Cp.RACED else "palm_resumed"
		_expect(w.zl == 70 and r.stands == 0 and r.legs == [want],
				"a restore at checkpoint %d spends nothing and goes on (zl %d, legs %s)" % [at, w.zl, r.legs])
		if at != Tajny.Cp.RACED:
			r.vehicle = func() -> Array: return [Vector3(200, 0, 200), 0.0, false]
			r._run_tick(0.1)
		if at == Tajny.Cp.BOUGHT:
			_expect(hud.icons.has("heat") and hud.hint_en.contains("warm"), "AS09: an untasted order still has a heat gauge")
		elif at == Tajny.Cp.TASTED:
			var objective: Array = r.quest_objective()
			_expect(objective == ["Wróć pod Palmę na start wyścigu.", "Return to the Palm for the race start."]
					and hud.status == objective[0] and hud.hint_en == objective[1] and hud.toasts_en.back() == objective[1]
					and hud.icons.is_empty() and is_zero_approx(hud.progress) and is_zero_approx(r._bag_t),
					"AS09: the saved tasting leads to the race with a matching HUD and map objective and no heat")
			r.vehicle = func() -> Array: return [Vector3.ZERO, 0.0, false]
			r._run_tick(Tajny.HOLD)
			_expect(r.step == "race_call" and r._palm_ui == null and is_equal_approx(r.grade, 8.8) and w.saved.is_empty(),
					"AS09: arriving at the Palm briefs the race and keeps the saved grade")
			r._hide_own_card()
		r.queue_free()
		w.free()
	# The bribe changes the payoff: the verdict's last line and the receipt's leak.
	var t5 := Tajny.new()
	t5.dialogue_node = dlg
	var ends := {}
	for b in [1, 2, 3]:
		t5.bribe = b
		var v := t5._verdict()
		ends[str(v.back()[0])] = true
		_expect((t5.window_spec()["leak"] as Array).is_empty() == (b != 1), "the receipt's leak line only for a taken bribe (%d)" % b)
	_expect(ends.size() == 3, "taken, shown and ignored bribes end the verdict three ways (%d)" % ends.size())
	t5.free()
	# Onboarding pass 19 Dec: CO DALEJ says HELI ODBLOKOWANY only on the clear that opens it.
	_expect(Tajny.flight_opens(false, {}, {}) and not Tajny.flight_opens(true, {}, {})
			and not Tajny.flight_opens(false, {Wallet.LEGACY_FLIGHT: 1}, {})
			and not Tajny.flight_opens(false, {StoryArc.DONE_KEY + StoryArc.TAJNY_KEY: 1, Tajny.STAGE_KEY: Tajny.Saved.DONE}, {}),
			"the helicopter line: a first clear only, never a replay or an older save's flight")
	# CO DALEJ previews Bartek only while his chapter is the next one.
	var body := ["%d/%d %s %s", "%d/%d %s %s"]
	_expect(Tajny.next_body(body, ["F", "F"], {"tajny": 3}, {})[0].contains("Bartek"), "Bartek is named when TESŁO is next")
	_expect(not Tajny.next_body(body, ["F", "F"], {"tajny": 3, "qdone_tesla": 1}, {})[0].contains("Bartek"), "Bartek is not named once TESŁO is done")
	for sw: Node in [w0, w1]:
		sw.free()
	hud.queue_free()
	dlg.queue_free()


func _probe(w: Node, hud: CanvasLayer, dlg: Node) -> StopProbe:
	var t := StopProbe.new()
	root.add_child(t)
	t.set_process(false)
	t.wallet = w
	t.hud = hud
	t.dialogue_node = dlg
	t.saved = int(w.intro.get(Tajny.STAGE_KEY, 0)) as Tajny.Saved
	t.phase = Tajny.Phase.RUN
	t.active = true
	return t


## P08: the race's hints name the church then Kemal, a missed church points back, behind says silver
## still sticks, and only the player's own finish after the church gives the result.
func _race_words() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	var lines := {}
	for l: Array in data.get(Tajny.WORDS, []):
		if l.size() >= 3:
			lines[str((l[2] as Dictionary).get("only", ""))] = l
	var via := Tajny.race_hint(false, false, 1, 20.0)
	_expect(via == "st_via" and lines.has(via) and str(lines[via][1]).to_lower().contains("church"),
			"before the church the mission line names the church: %s" % str(lines.get(via)))
	var brief := Tajny.race_note(false, false, 1, 0.0)
	var en_brief := str(lines[brief][1]) if lines.has(brief) else ""
	_expect(brief == "via_brief" and en_brief.find("church") >= 0 and en_brief.find("church") < en_brief.find("Kemal"),
			"at START the toast names the church, then Kemal: %s" % str(lines.get(brief)))
	var missed := Tajny.race_hint(false, true, 1, 20.0)
	_expect(missed == "st_missed" and lines.has(missed) and str(lines[missed][1]).to_lower().contains("church")
			and Tajny.race_note(false, true, 1, 20.0) == "race_missed" and str(lines.get("race_missed", ["", ""])[1]).to_lower().contains("church"),
			"at Kemal's without the church the line and the toast point back to it")
	_expect(Tajny.race_hint(true, false, 2, Tajny.AHEAD_AT + 1.0) == "st_race" and Tajny.race_note(true, false, 2, Tajny.AHEAD_AT + 1.0) == "race_silver"
			and str(lines.get("race_silver", ["", ""])[1]).to_lower().contains("silver"),
			"behind the Porsza the line stays on Kemal's and a toast says silver still sticks")
	_expect(Tajny.race_hint(true, false, 1, Tajny.RACE_CHAT_AT + 1.0) == "st_race" and Tajny.race_note(true, false, 1, Tajny.RACE_CHAT_AT + 1.0) == "race_chat"
			and Tajny.race_note(true, false, 1, 1.0) == "",
			"ahead: the chat is a toast, never the mission line")
	_expect(lines.has("race_chat") and lines.has("st_race"), "the race's hint lines are in dialogue.json")
	# Onboarding pass 19 Dec: the mission line showed "2/2  The church on…" on a phone. That the short
	# lines fit whole next to the badge at every screen and text size is check_hud's (`_race_lines`).
	_expect(Tajny.result_due(true, true) and not Tajny.result_due(false, true) and not Tajny.result_due(true, false),
			"only the player's own arrival after the church gives the result")
	_expect(lines.has("race_card") and lines.has("race_call"), "the race call: on the RECENZJA card and Kebabulo's briefing")


## P08: the words between I'M IN and PARAGON on the plain path, both languages, below the count
## before the cut (READ_BEFORE). A word is a whitespace-split token with a letter or a digit in it.
func _reading() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	var groups := {}
	for g: String in ["tajny_klient", "kebab_stand", "palm_tasting"]:
		var by := {}
		for l: Variant in data.get(g, []):
			if l is Array and (l as Array).size() >= 3 and l[2] is Dictionary:
				var k := str((l[2] as Dictionary).get("only", ""))
				if not by.has(k):
					by[k] = l
		groups[g] = by
	var pl := 0
	var en := 0
	for pair: Array in READ_PATH:
		var by: Dictionary = groups[pair[0]]
		_expect(by.has(pair[1]), "the reading path's line %s/%s is in dialogue.json" % pair)
		if by.has(pair[1]):
			pl += words_in(str(by[pair[1]][0]))
			en += words_in(str(by[pair[1]][1]))
	print("  reading path: %d words Polish, %d English (before P08: %d, %d)" % [pl, en, READ_BEFORE["pl"], READ_BEFORE["en"]])
	_expect(pl < int(READ_BEFORE["pl"]) and en < int(READ_BEFORE["en"]),
			"the plain path reads fewer words than before P08: PL %d of %d, EN %d of %d" % [pl, READ_BEFORE["pl"], en, READ_BEFORE["en"]])


static func words_in(text: String) -> int:
	var n := 0
	for tok in text.split(" ", false):
		for part in tok.split("\n", false):
			for c in part:
				if c.to_lower() != c.to_upper() or (c >= "0" and c <= "9") or c == "_":
					n += 1
					break
	return n
