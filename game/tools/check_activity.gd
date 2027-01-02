extends SceneTree
## The activity kit (tech-debt TD-1, with TD-2 the target and TD-16 the card's owner): the base
## class activity.gd, the director activities.gd, the HUD's card owner, and every tour's data file.
## Checks that:
## - the phases: a call (not busy yet), the offer, the run; a call or an offer nobody answers goes
##   and the next comes after half the wait; NOT TODAY waits the whole of it;
## - the call's clock: only after the first wait, inside the hours, on the ground, when free;
## - a card the activity shows is its own: its press comes to it and to nobody else, the run's
##   clock stands while it is up, a press on somebody else's card never reaches it, it never takes
##   down somebody else's card, and a card of the run that something took down comes back;
## - the target: the beacon stands there at the ground's height, and the end clears it;
## - the end takes down the status line, the card and the target whatever the subclass left up;
## - what the second activity (bar_crawl.gd) needed: a call or an offer turned down tells the
##   subclass how (`_refused`), an activity with nothing to offer after all goes back to idle, a
##   card with a life closes by itself as its first button would, the status line takes its own
##   colour (and, since street_meet.gd, a badge beside its title: a race's place), and the
##   target's ring can stand beside the spot with its own radius;
## - what the third (shisha.gd) needed: a second ring that is not the target (`set_mark`: a door
##   to see from down the street), gone with the target; and a card with its buttons stacked;
## - the ✕ drops a run (not a call, an offer or a run with its card up), with the quit words; the
##   play limit drops it without them;
## - the autopilot answers the call, takes the offer and presses the run's cards;
## - what a ride (rides.gd) needed: cards the drive goes on under (`cards_hold` off: the run ticks
##   in every frame, the press and the life still work, the ✕ drops the run under them), a holding
##   card that still stops the run in the frame it closes, a card taken down without a press
##   (`close_card`, never somebody else's), a side card with its buttons stacked, and the
##   activity that drives the autopilot's car itself (`drive_player`);
## - what the deliveries (jobs.gd) needed: the status line's small pictures (`status`'s `icons`:
##   the kebab's heat, the jars);
## - the director: at most one activity of the kit on at a time, `world_free` holds all of them
##   (but one that joined with its own test for the world, as the EV tow does: that one is asked
##   instead), and it names the one that is on, the one with a target and why the helicopter is
##   refused; `job_on` is true while a side job (`is_job`) is on and only then; the M and K keys
##   go to the first activity that takes them, in the order they joined, and to nobody after it;
## - the pacer's rules (TD-3, F 2026-11-15): the one whose phone rang last lets another's waiting call
##   go first (`my_turn`, `call_waits`), a cut-off chapter's call back before any other, an earlier story chapter's waiting call before a later one's
##   (PT-68), a call the player asks for does not wait, a stale wait holds
##   nobody; the rescue line's card holds every other activity as its run does; main.gd's own holds of
##   the rescue calls (`hold_calls`: HOLD stands, RESTART puts off at both ends, by name) and a RESTART
##   run's start and end put the calls off; a run's end, and not a call turned down, starts the quiet
##   time (`finished`);
## - the one offer slot (offer_slot.gd, F 2026-12-10): each activity's kind (story, friend, rescue,
##   request), the lower kind rings first when several are due (also when it rang last); a call ringing
##   in the slot holds every other activity, its own test for the world or not, the rescue line's call too; a call that rang out goes to the phone's inbox, one per invitation, for
##   INBOX_LIFE s, and leaves it when taken from there, answered or started; the arrow follows the run
##   that is on, not the first activity with a target;
## - the real HUD (hud.gd): a real button's press goes to the card's owner only, and an unowned
##   card's press to every listener, as before the kit;
## - every data/*_tour.json: all the keys tour.gd reads, both languages, known shot kinds, only the
##   {keys} tour.gd fills in, its line group in data/dialogue.json with the tags the tour says; and
##   the tour runs from the call to the pay by itself.
##   godot --headless --path game --script res://tools/check_activity.gd

const Activity := preload("res://scripts/activity.gd")
const QuestBook := preload("res://scripts/quest_book.gd")
const Activities := preload("res://scripts/activities.gd")
const PlayStats := preload("res://scripts/play_stats.gd")
const Wallet := preload("res://scripts/wallet.gd")
const Stories := preload("res://scripts/story_quests.gd")
const StoryArc := preload("res://scripts/story_arc.gd")
const StoryQuests := preload("res://scripts/story_quests.gd")
const Tour := preload("res://scripts/tour.gd")
const SCRATCH_BANK := "user://check_activity_settlement.cfg"
const Pacer := preload("res://scripts/pacer.gd")
const OfferSlot := preload("res://scripts/offer_slot.gd")
const TrendJob := preload("res://scripts/trend_job.gd")
const Tajny := preload("res://scripts/tajny_klient.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
const Rides := preload("res://scripts/rides.gd")
const CoffeeRun := preload("res://scripts/coffee_run.gd")
const Hud := preload("res://scripts/hud.gd")
const Fakes := preload("res://tools/fakes.gd")

const STEP := 0.1
## The {keys} tour.gd fills into each of a tour's words.
const WORD_KEYS := {
	"status_leg": ["name", "episode", "tape"],
	"status_shot": ["name", "episode", "tape", "shot"],
	"status_got": ["name", "episode", "tape"],
	"got": ["pay"],
	"bump": ["left", "max", "cost"],
	"bump_last": [],
	"end": ["body", "reply", "mark", "pay", "respect", "shots", "of"],
	"mark_clean": [],
	"mark_bumped": [],
	"quit": [],
	"no_fly": [],
	"busy": [],
}
const WORDS_NEEDED := ["status_shot", "status_got", "got", "bump", "end", "quit", "no_fly"]


## The smallest activity: it counts what the kit calls.
class Probe extends Activity:
	var begun := 0
	var ticks := 0
	var pressed: Array[int] = []
	var ended := 0
	var may_abort := true
	## Each refusal: [the phase it came in, by the clock].
	var refused: Array = []
	var no_offer := false
	## A card whose life runs out is counted here and not pressed (`_card_expired` of its own).
	var own_expiry := false
	var expired := 0
	## Its own words on the arrow ("" for the kit's metres).
	var label := ""
	## The button the autopilot taps on a card of the run (the kit's own: the first).
	var auto_btn := 0
	## The caller's portrait when it is not under their name ("" for the kit's own: the name).
	var call_face := ""
	## It drives the autopilot's car itself (the kit's own: main.gd slides it).
	var drives := false
	## A press of a card of the run ends the run (a result card that goes by itself).
	var ends_on_press := false
	## It takes the M and K keys while a card of its run is up (the kit's own: it takes neither),
	## and each key it took: 0 for M, 1 for K.
	var keys := false
	var keyed: Array[int] = []
	## It holds the opening (tajny_klient.gd's `holds_opening`): nobody else rings by their clock.
	var opening := false

	func holds_opening() -> bool:
		return opening

	func _call_card() -> Dictionary:
		var c := {"who": "Próba", "about": ["Ktoś od prób.", "Somebody who tests."]}
		if call_face != "":
			c["face"] = call_face
		return c

	func _offer_card() -> Dictionary:
		if no_offer:
			return {}
		return {"title": ["PRÓBA: „JEDZIESZ?”", "PROBE: \"COMING?\""], "body": ["Jedź.", "Drive."], "face": "Próba"}

	func _refused(timed_out: bool) -> void:
		refused.append([int(phase), timed_out])

	func _begin() -> void:
		begun += 1
		set_target(Vector2(100.0, 50.0), true)
		status("Próba", "1/1", "0 m", ["jedź", "drive"], 0.0)

	func _run_tick(_dt: float) -> void:
		ticks += 1

	func _card_pressed(index: int) -> void:
		pressed.append(index)
		if ends_on_press:
			finish()

	func _card_expired() -> void:
		if own_expiry:
			expired += 1
		else:
			super._card_expired()

	func target_label(metres: int) -> String:
		return label if label != "" else super.target_label(metres)

	func _auto_button() -> int:
		return auto_btn

	func _can_abort() -> bool:
		return may_abort

	func _quit_words() -> Array:
		return ["Koniec próby", "The probe is over"]

	func grounded() -> Array:
		return ["Próba nie lata", "The probe doesn't fly"] if busy() else []

	func drive_player() -> bool:
		return drives if drives else super.drive_player()

	func primary() -> bool:
		if keys and _card_up:
			keyed.append(0)
			card_pressed(0)
			return true
		return super.primary()

	func secondary() -> bool:
		if keys and _card_up:
			keyed.append(1)
			card_pressed(1)
			return true
		return super.secondary()

	func _ended() -> void:
		ended += 1


## Astra critique #5 (2026-12-04): an activity like trend_job.gd or rave.gd: its own idle tick with no
## `super`, and two questlines whose call says which only once it rang (`kind`, "" while idle).
class TwoLines extends Probe:
	var kind := ""
	var own_ticks := 0

	func _idle_tick(_dt: float) -> void:
		own_ticks += 1

	func _invite() -> Array:
		return invites.get(kind, [])

	func ring_padel() -> bool:
		kind = "padel"
		return ring()

	func ring_again(story: String) -> bool:
		kind = story
		return ring()


class SlopeMap extends Fakes.FlatMap:
	func ground_height(x: float, _z: float) -> float:
		return 2.0 + x * 0.01


var _fails: Array[String] = []
var _pos := Vector3.ZERO
var _kmh := 0.0
var _fly := false
var _hour := 12.0
var _world: Node3D
var _map: SlopeMap


func _initialize() -> void:
	_go.call_deferred()


## After the first frame, so the beacons are in the tree.
func _go() -> void:
	_world = Node3D.new()
	root.add_child(_world)
	_map = SlopeMap.new()
	_world.add_child(_map)
	_phases()
	_attempt_log()
	_restart_log()
	_clock()
	_closed_story()
	_story_results()
	await _resume()
	_resume_kinds()
	_resume_plain_job()
	_cards()
	_run_card_modal()
	_target_and_end()
	_refusals_and_looks()
	_abort_and_limit()
	_autopilot()
	_job_cards()
	_ride_cards()
	_director()
	_focus_wiring()
	_napkin_lines()
	_napkin_reload()
	_napkin_deferred_reload()
	_pacer_rules()
	_offer_slot()
	_opening_admission()
	_displaced_offer()
	_direct_offer_slot()
	_phone_review_gates()
	_story_miss_dedupe()
	_real_hud()
	_tour_data()
	if FileAccess.file_exists(SCRATCH_BANK):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SCRATCH_BANK))
	if _fails.is_empty():
		print("check_activity: OK")
		quit(0)
	else:
		for f in _fails:
			print("FAIL: " + f)
		print("check_activity: %d problems" % _fails.size())
		quit(1)


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_fails.append(what)


func _hud() -> Fakes.Hud:
	var hud := Fakes.Hud.new()
	root.add_child(hud)
	return hud


func _probe(hud: CanvasLayer, tag := "probe") -> Probe:
	var a := Probe.new()
	a.tag = tag
	a.hud = hud
	a.map = _map
	a.first_call = 10.0
	a.call_cool = 100.0
	a.hours = Vector2(8.0, 20.0)
	a.vehicle = func() -> Array: return [_pos, _kmh, _fly, 0.0]
	a.clock = func() -> float: return _hour
	root.add_child(a)
	a.setup(_world)
	a.set_process(false)
	return a


func _run(a: Node, seconds: float) -> void:
	var t := 0.0
	while t < seconds:
		a._process(STEP)
		t += STEP


## PT-79's wiring: main.gd's quest focus is the director's (`hud.quest_on` calls `activities.focus`)
## and the map's focus reads it (`_story_tick`), so a mission the old `_quest_running` alone missed
## (Tajny klient, Łuber, the trend jobs) can't leave the other quests' marks up again.
## A source check, so it names lines. If the wiring moves on purpose, update the two expected
## lines below to the new code, keeping both reads on the director's focus().
func _focus_wiring() -> void:
	const MOVED := " (moved on purpose? update the expected line in check_activity.gd _focus_wiring)"
	var src := FileAccess.get_file_as_string("res://scripts/main.gd")
	_expect(src.contains("hud.quest_on = func() -> bool: return activities.focus(_quest_running() or tracking.order_on(quest_pin) or activities.awaited() != null, missions)"),
			"main.gd: hud.quest_on is the director's focus (PT-79)" + MOVED)
	# R17-G3: a roadside kebab asks the director's blockers AND Tajny klient's run (not in stories.defs).
	_expect(src.contains("jobs.others_busy = _jobs_blocked") and src.contains("return _quest_running() or (tajny != null and tajny.busy())"),
			"main.gd: jobs.others_busy includes Tajny klient's run (R17-G3)" + MOVED)
	var at := src.find("func _story_tick()")
	var body := src.substr(at, 600) if at >= 0 else ""
	_expect(body.contains("var focus: bool = hud.quest_on.is_valid() and bool(hud.quest_on.call())"),
			"main.gd: _story_tick's focus reads hud.quest_on, not _quest_running alone (PT-79)" + MOVED)


# --- the base class --------------------------------------------------------------------------------

func _rows(stats: PlayStats, event: String) -> Array:
	return stats.tracked.filter(func(e: Dictionary) -> bool: return e.event == event).map(func(e: Dictionary) -> Dictionary: return e.props)


func _attempt_log() -> void:
	var hud := _hud()
	var d := Activities.new()
	var w := Wallet.new()
	w.persistent = false
	d.wallet = w
	var stats := PlayStats.new()
	stats.state_path = ""
	stats.mode = PlayStats.Mode.LOG
	stats.watch({"activities": d, "wallet": w})
	var a := _probe(hud)
	a.invites = {"padel": ["Padel", "Padel"]}
	a.wallet = w
	d.add(a)
	a.ring()
	hud.press(0)
	_expect(_rows(stats, "run_commit").is_empty(), "picking up the ring is not a commitment")
	hud.press(0)
	var offers := _rows(stats, "offer_decision")
	var commits := _rows(stats, "run_commit")
	_expect(offers.size() == 4 and offers[0].decision == "shown" and offers[3].decision == "accepted"
			and commits.size() == 1 and commits[0].run == offers[0].run and commits[0].deliberate, "ring through accepted offer")
	a.drop(true)
	_expect(_rows(stats, "run_bank").is_empty() and w.run_origin("padel").is_empty(), "quit clears the checkpoint without banking")
	a.ring()
	a.set_aside()
	_expect(_rows(stats, "offer_decision").back().decision == "displaced", "set aside differs from timeout")
	a.ring()
	_run(a, a.card_life + 0.5)
	_expect(_rows(stats, "offer_decision").back().decision == "expired", "unanswered call expires")
	var stories := Stories.new()
	stories.add({"id": "padel", "call": a.ring})
	var b := _probe(hud, "second")
	b.invites = {"chairs": ["Chairs", "Chairs"]}
	b.wallet = w
	d.add(b)
	stories.add({"id": "chairs", "call": b.ring})
	var count := _rows(stats, "offer_decision").size()
	_expect(stories.play("padel"), "phone PLAY")
	commits = _rows(stats, "run_commit")
	_expect(commits.size() == 2 and commits.back().source == "phone" and commits.back().deliberate
			and _rows(stats, "offer_decision").size() == count, "phone PLAY consumes one choice without phantom cards")
	a.pay_and_bank(8, 1, "trend")
	for done_id in ["tajny", "tesla", "padel"]:  # chairs is the next chapter, so its run counts as the story
		QuestBook.mark_done(w.intro, done_id)
	a.handoff_sync = true
	var offer := a.handoff_offer("chairs")
	a.show_card(["Test", "Test"], ["", ""], offer.buttons)
	a.hand_off("chairs", true)
	# F 2026-12-20: PLAY opens the next friend's call card first; its TAKE starts the run.
	_expect(b.phase == Activity.Phase.OFFER, "handoff PLAY opens the next friend's call card")
	hud.press(0)
	var steps := _rows(stats, "handoff")
	_expect(steps.size() == 3 and steps[0].action == "shown" and steps[1].action == "play" and steps[2].action == "started"
			and steps[2].next_run == _rows(stats, "run_commit").back().run, "handoff links the old and new run")
	b.drop(true)
	a.start()
	_expect(_rows(stats, "run_commit").back().source == "world" and not _rows(stats, "run_commit").back().deliberate,
			"the next world trigger cannot inherit a phone tap")
	# F 2026-12-20: the handoff's third button, WSZYSTKIE ZADANIA, opens the quests list at the next chapter.
	var listed: Array[String] = []
	a.handoff_quests = func(id: String) -> void: listed.append(id)
	var all_offer := a.handoff_offer("chairs")
	a.show_card(["Test", "Test"], ["", ""], all_offer.buttons)
	hud.press(Activity.HANDOFF_ALL)
	_expect(all_offer.buttons.size() == 3 and "ALL QUESTS" in str(all_offer.buttons[2]) and listed == ["chairs"],
			"ALL QUESTS on the handoff opens the quests list at the next chapter (%s, %s)" % [all_offer.buttons, listed])
	a.drop(true)
	stories.free()
	b.free()
	stats.free()
	w.free()
	a.free()
	hud.free()


## Two fresh owners read the same on-disk chapter. The restore takes both
## synthetic presses in one frame and therefore shows neither card.
func _restart_log() -> void:
	var hud := _hud()
	for launch in [7, 8]:
		var w := Wallet.new()
		w.path = "user://check_activity_attempt.cfg"
		var d := Activities.new()
		d.wallet = w
		var a := _probe(hud)
		a.wallet = w
		a.invites = {"padel": ["Padel", "Padel"]}
		d.add(a)
		var stats := PlayStats.new()
		stats.mode = PlayStats.Mode.LOG
		stats.state_path = ""
		stats._launch.ordinal = launch
		stats.watch({"activities": d, "wallet": w})
		if launch == 7:
			w.reset()
			a.meet()
			_expect(w.run_origin("padel") == {"origin_launch": 7, "origin_run": 1}, "origin joins the first checkpoint")
		else:
			w.load_save()
			_run(a, Activity.RESUME_SETTLE + 1.5)
			var commits := _rows(stats, "run_commit")
			_expect(_rows(stats, "offer_decision").is_empty() and commits.size() == 1 and commits[0].source == "restore"
					and not commits[0].deliberate and commits[0].origin_launch == 7 and commits[0].origin_run == 1,
					"restart retains the old origin and logs only a restore")
			a.result = Activity.Result.GOLD
			a.pay_and_bank(50, 5, "trend")
			var banks := _rows(stats, "run_bank")
			_expect(banks.size() == 1 and banks[0].launch == 8 and banks[0].origin_launch == 7 and banks[0].origin_run == 1
					and banks[0].medal == "gold", "restored result joins both attempts")
			var readback := Wallet.new()
			readback.path = w.path
			readback.load_save()
			_expect(not readback.keep.has("run_origin") and not QuestBook.cut_short(readback.intro, "padel"),
					"closing the app on the receipt cannot restore a settled run")
			readback.free()
			a.finish()
			_expect(_rows(stats, "run_bank") == banks, "closing the restored receipt adds nothing")
		a.free()
		stats.free()
		w.free()
	hud.free()


func _phases() -> void:
	var hud := _hud()
	var a := _probe(hud)
	_expect(a.idle() and not a.busy(), "a new activity is idle")
	_expect(a.ring() and a.phase == Activity.Phase.RING, "ring(): the phone rings")
	_expect(not a.busy() and not a.idle(), "a ringing phone is not busy, and not idle")
	_expect(hud.card.contains("PRÓBA") and hud.card_is(a), "the call is up and is the activity's own (%s)" % hud.card)
	_expect(not a.ring() and not a.meet(), "ring() and meet() say no while it rings")
	# Nobody answers: the call goes, the next after half the wait.
	_run(a, a.card_life + 0.3)
	_expect(a.idle() and hud.card == "", "a call nobody answers goes")
	var left: float = a._next_call - a._session
	_expect(left <= a.call_cool * 0.5 and left > a.call_cool * 0.5 - 1.0, "then half the wait (%.1f s)" % left)
	# Declined: the whole wait.
	a.ring()
	hud.press(1)
	_expect(a.idle() and hud.card == "" and is_equal_approx(a._next_call - a._session, a.call_cool), "ODRZUĆ: idle, the whole wait")
	# Answered: the offer; NOT TODAY.
	a.ring()
	hud.press(0)
	_expect(a.phase == Activity.Phase.OFFER and a.busy(), "ODBIERZ: the offer, and now it is busy")
	_expect(hud.card.contains("JEDZIESZ") and hud.buttons == 2 and hud.card_is(a), "the offer card is up and its own (%s)" % hud.card)
	hud.press(1)
	_expect(a.idle() and a.begun == 0, "NIE DZIŚ: idle, nothing begun")
	# Taken.
	a.ring()
	hud.press(0)
	hud.press(0)
	_expect(a.phase == Activity.Phase.RUN and a.begun == 1 and hud.card == "", "JADĘ: the run begins")
	_run(a, 1.0)
	_expect(a.ticks >= 9, "the run ticks (%d)" % a.ticks)
	a.finish()
	_expect(a.idle() and a.ended >= 1, "finish(): idle")
	# Met in person: no call.
	_expect(a.meet() and a.phase == Activity.Phase.RUN and a.begun == 2, "meet(): it starts with no call")
	a.finish()
	_expect(hud.broadcast == 0, "no press of the activity's cards went to every listener (%d)" % hud.broadcast)


## A questline played to its end never phones by the clock again (F 2026-11-25), the run that ends
## done reports its questline once, and starting it by hand (the QUESTS screen) still works.
func _closed_story() -> void:
	var hud := _hud()
	var a := _probe(hud)
	a.invites["boat"] = ["Łódź", "Boat"]
	var closed := [true]
	a.story_closed = func(id: String) -> bool: return closed[0] and id == "boat"
	var finished: Array = []
	a.story_finished = func(id: String) -> void: finished.append(id)
	_hour = 12.0
	_fly = false
	_run(a, a.first_call + a.call_cool + 30.0)
	_expect(a.idle(), "a finished questline's friend does not phone by the clock")
	a._waited = a._session
	_expect(not a.call_waits(), "a fresh wait from before the questline closed holds nobody")
	a.resume_due = true
	_expect(a.call_waits(), "a closed questline's pending resume still counts as a waiting call")
	a.resume_due = false
	_expect(a.ring() and a.phase == Activity.Phase.RING, "ring() (the QUESTS screen's PHONE) still rings it")
	hud.press(1)
	a.start()
	a.finish()
	_expect(finished == ["boat"], "a run that finishes reports its questline once: %s" % [finished])
	closed[0] = false
	a.invites.clear()
	a.start()
	a.finish()
	_expect(finished == ["boat"], "a plain job (no questline) reports nothing: %s" % [finished])


## Done means done (fix-plan v2): a run's `result` decides what its questline writes. NONE nothing (the
## friend rings again), SILVER `story_finished` only, GOLD both; `start` resets it to `default_result`.
func _story_results() -> void:
	var hud := _hud()
	var a := _probe(hud)
	a.invites["boat"] = ["Łódź", "Boat"]
	var finished: Array = []
	var gold: Array = []
	a.story_finished = func(id: String) -> void: finished.append(id)
	a.story_gold = func(id: String) -> void: gold.append(id)
	a.start()
	_expect(a.result == Activity.Result.SILVER and a.run_story == "boat", "start(): the result is the default, silver")
	a.finish()
	_expect(finished == ["boat"] and gold.is_empty(), "silver: finished, not gold (%s, %s)" % [finished, gold])
	_expect(a.ended_story == "boat" and a.ended_result == Activity.Result.SILVER, "the ended run keeps its questline and result")
	a.start()
	a.result = Activity.Result.GOLD
	a.finish()
	_expect(finished == ["boat", "boat"] and gold == ["boat"], "gold: finished and gold (%s, %s)" % [finished, gold])
	a.start()
	a.result = Activity.Result.NONE
	a.finish()
	_expect(finished.size() == 2 and gold.size() == 1 and a.ended_result == Activity.Result.NONE, "none: nothing written")
	a.default_result = Activity.Result.NONE
	a.start()
	_expect(a.result == Activity.Result.NONE, "start() takes default_result")
	a.finish()
	_expect(finished.size() == 2, "a run with a NONE default that never set a result writes nothing")
	a.start()
	a.drop(true)
	_expect(finished.size() == 2 and a.ended_story == "", "a dropped run writes nothing and keeps no ended questline")
	# The call's answers for the stats.
	var said: Array = []
	a.on_call = func(choice: String) -> void: said.append(choice)
	a.ring()
	hud.press(1)
	a.ring()
	_run(a, a.card_life + 0.3)
	a.ring()
	hud.press(0)
	_expect(said == ["declined", "rang_out", "taken"], "the call's answers: %s" % [said])
	hud.press(1)
	_expect(a.invite_id() == "boat", "invite_id(): the questline the call invites to")


## "Dokończymy?" (fix-plan v2): a chapter's run marks the save while it runs (any end in the game
## clears it); a mark left by a closed app brings the friend's call back RESUME_AT s into the next
## session, and the call says so. The opening (tajny) and plain jobs never mark.
func _resume() -> void:
	var intro := {}
	var hud := _hud()
	var a := _probe(hud)
	a.invites["padel"] = ["Padel", "Padel"]
	a.story_mark = func(id: String, on: bool) -> void: QuestBook.mark_run(intro, id, on)
	a.story_cut = func(id: String) -> bool: return QuestBook.cut_short(intro, id)
	a.start()
	_expect(intro.has(QuestBook.RUN_KEY + "padel"), "a chapter's run marks the save: %s" % [intro])
	a.finish()
	_expect(intro.is_empty(), "a finished run clears its mark: %s" % [intro])
	a.start()
	a.drop(true)
	_expect(intro.is_empty(), "a dropped run clears its mark too: %s" % [intro])
	_expect(not QuestBook.mark_run(intro, "tajny", true) and intro.is_empty(), "the opening never marks")
	for id: String in QuestBook.HELI_LINES:
		_expect(QuestBook.mark_run(intro, id, true) and QuestBook.cut_short(intro, id),
				"closing during %s leaves its pickup due" % id)
		_expect(QuestBook.mark_run(intro, id, false) and not QuestBook.cut_short(intro, id),
				"quitting %s clears its pickup" % id)
	# Astra bug hunt 2026-12-07 S1-1, S2-1: the chapter's payout banks its result and drops the run mark
	# at once, so an app closed on the result card neither resumes the chapter nor pays it again, and
	# a gold stays gold. `finish` after it changes nothing.
	a.story_finished = func(id: String) -> void: QuestBook.mark_result(intro, id, false)
	a.story_gold = func(id: String) -> void: QuestBook.mark_result(intro, id, true)
	a.start()
	a.result = Activity.Result.GOLD
	a.bank_result()
	var banked := intro.duplicate()
	_expect(QuestBook.is_done(intro, "padel") and intro.has(QuestBook.GOLD_KEY + "padel") and not QuestBook.cut_short(intro, "padel")
			and not intro.has(QuestBook.RUN_KEY + "padel"), "a paid chapter is done and gold with no run mark before its card closes: %s" % [intro])
	a.finish()
	_expect(intro == banked, "finish after the bank writes nothing new: %s" % [intro])
	for f: String in ["trend_job.gd", "ev_tow.gd", "rave.gd", "boat_race.gd", "street_meet.gd"]:
		var src := FileAccess.get_file_as_string("res://scripts/" + f)
		_expect(src.contains("pay_and_bank(") and not src.contains("bank_result()"), "%s pays and banks its chapter result in one call" % f)
	# Astra hunt A03 (build 20): the pay, the medal, the run mark and the next friend's priority are
	# ONE write. Before, `wallet.pay` saved, then each chapter write saved again: a crash between them
	# loaded a paid wallet with the chapter still open (and resumable, so paid twice).
	var w := Wallet.new()
	var mark_was: Callable = a.story_mark
	w.path = SCRATCH_BANK
	a.wallet = w
	a.story_finished = func(id: String) -> void:
		QuestBook.mark_result(w.intro, id, false)
		w.save()
	a.story_mark = func(id: String, on: bool) -> void:
		QuestBook.mark_run(w.intro, id, on)
		w.save()
	a.start()
	a.result = Activity.Result.SILVER
	var before: int = w.write_count()
	var zl: int = w.zl
	a.pay_and_bank(120, 3, "trend")
	_expect(w.write_count() == before + 1 and w.zl == zl + 120 and QuestBook.is_done(w.intro, "padel") and not w.intro.has(QuestBook.RUN_KEY + "padel"),
			"pay and chapter in one write (%d writes, %d zł, %s)" % [w.write_count() - before, w.zl - zl, w.intro])
	w.hold_save()
	w.hold_save()
	w.save()
	w.release_save()
	_expect(w.write_count() == before + 1, "a nested hold writes only at the last release")
	w.release_save()
	_expect(w.write_count() == before + 2, "and then once")
	# A settlement that errors between hold and release (no finally in GDScript) must not keep every
	# later save silent: the hold is dropped at the end of its frame and the waiting write lands.
	w.hold_save()
	w.save()
	_expect(w.write_count() == before + 2, "a skipped release: nothing written in its frame")
	await process_frame
	_expect(w.write_count() == before + 3, "a skipped release: the hold is dropped and the write lands next frame")
	w.save()
	_expect(w.write_count() == before + 4, "and saves write again at once")
	a.finish()
	w.intro.clear()
	a.start()
	_expect(QuestBook.cut_short(w.intro, "padel"), "a fresh run can resume before it is settled")
	a.result = Activity.Result.NONE
	before = w.write_count()
	zl = w.zl
	a.pay_and_bank(60, 0, "trend")
	var back := Wallet.new()
	back.path = SCRATCH_BANK
	back.load_save()
	_expect(w.write_count() == before + 1 and back.zl == zl + 60
			and not back.intro.has(QuestBook.RUN_KEY + "padel") and not QuestBook.is_done(back.intro, "padel"),
			"settling a NONE result saves the pay, drops the run mark and leaves the quest open")
	back.free()
	a.finish()
	a.wallet = null
	a.story_mark = mark_was
	w.free()
	intro.clear()
	a.story_finished = Callable()
	a.story_gold = Callable()
	# The app closed mid-run: the mark stays, and the next session's chapter starts again by itself
	# (F 2026-12-03, decision card "Story chapters auto-resume"): no call, RESUME_SETTLE s into the
	# first free moment on the ground, parked or not.
	QuestBook.mark_run(intro, "padel", true)
	_hour = 12.0
	_fly = false
	var b := _probe(hud, "resume")
	b._next_call = 600.0  # its own first call far off
	b.invites["padel"] = ["Padel", "Padel"]
	b.story_mark = a.story_mark
	b.story_cut = a.story_cut
	var free := [false]
	b.free_now = func() -> bool: return free[0]
	_run(b, 5.0)
	_expect(b.idle() and b.resume_due and b.call_waits(), "not free yet: the resume waits, and counts as a waiting call")
	var other := _probe(hud, "other")
	var d := Activities.new()
	d.add(b)
	d.add(other)
	b.story_cut = a.story_cut  # the director wires its own (from the wallet); the made-up save's here
	b.story_mark = a.story_mark
	b.free_now = func() -> bool: return free[0]
	var said: Array = []
	b.on_call = func(choice: String) -> void: said.append(choice)
	_expect(not d.my_turn(other), "while a chapter waits to resume, no other caller rings (Wiktor's cinema call)")
	free[0] = true
	var t := 0.0
	while b.phase != Activity.Phase.RUN and t < Activity.RESUME_SETTLE + 1.0:
		b._process(STEP)
		t += STEP
	_expect(b.phase == Activity.Phase.RUN and b.begun > 0, "a chapter cut short starts again by itself (%.1f s after free)" % t)
	_expect(t >= Activity.RESUME_SETTLE - 0.1, "after the settle (%.1f s)" % t)
	_expect(not hud.card_showing(), "no call card left up by the resume ('%s')" % hud.card)
	_expect(said == ["taken"], "the resume took the real accept path: the call taken, then the offer (%s)" % [said])
	_expect(not b.resume_due, "resumed: nothing pending")
	b.drop(true)
	_expect(not QuestBook.cut_short(intro, "padel"), "the resumed run dropped with the ✕ clears the mark: no resume next time (%s)" % [intro])
	var n := _probe(hud, "next")
	n._next_call = 600.0
	n.invites["padel"] = ["Padel", "Padel"]
	n.story_cut = a.story_cut
	_run(n, Activity.RESUME_AT.y + 2.0)
	_expect(n.idle() and not n.resume_due, "the next session after the ✕: nothing resumes, the friend's own clock")
	# Never on the ground and free (always flying): past RESUME_GIVE_UP the old "Dokończymy?" call back.
	QuestBook.mark_run(intro, "padel", true)
	_fly = true
	var f := _probe(hud, "flyer")
	f._next_call = 600.0
	f.invites["padel"] = ["Padel", "Padel"]
	f.story_mark = a.story_mark
	f.story_cut = a.story_cut
	_run(f, Activity.RESUME_GIVE_UP + 1.0)
	_expect(f.idle() and not f.resume_due, "in the air the whole time: no resume, it gives up after %.0f s" % Activity.RESUME_GIVE_UP)
	_fly = false
	_run(f, 2.0)
	_expect(f.phase == Activity.Phase.RING, "then the call back rings")
	_expect(hud.body.begins_with(str(QuestBook.words("resume_call")[0])), "the call back says Dokończymy?: '%s'" % hud.body)
	hud.press(1)
	_expect(not QuestBook.cut_short(intro, "padel"), "a declined call back clears the mark: it rings once (%s)" % [intro])
	# Phone review 2026-12-20 (B03): a chapter whose invitation was already presented never gets its
	# automatic call again, so the resume must not give up to that call: it keeps waiting.
	QuestBook.mark_run(intro, "padel", true)
	var pw := Wallet.new()
	pw.persistent = false
	root.add_child(pw)
	pw.intro[StoryArc.PRESENTED_KEY + "padel"] = 1
	var g := _probe(hud, "presented")
	g._next_call = 600.0
	g.invites["padel"] = ["Padel", "Padel"]
	g.story_mark = a.story_mark
	g.story_cut = a.story_cut
	g.wallet = pw
	_fly = true
	_run(g, Activity.RESUME_GIVE_UP + 1.0)
	_expect(g.resume_due, "a presented chapter's resume keeps waiting past %.0f s: its call can't come back (B03)" % Activity.RESUME_GIVE_UP)
	_fly = false
	QuestBook.mark_run(intro, "padel", false)
	g.free()
	pw.free()
	intro[QuestBook.DONE_KEY + "padel"] = 1
	_expect(not QuestBook.cut_short(intro, "padel"), "a chapter done with no run mark is not cut short")
	# Astra #17: a replay of a done chapter, chosen from QUESTS and cut short by a closed app, resumes
	# as a first run does (rule 3); a stray old mark (value 1) on a done chapter still does not.
	intro[QuestBook.RUN_KEY + "padel"] = 1
	_expect(not QuestBook.cut_short(intro, "padel"), "an old stray mark on a done chapter resumes it")
	intro.erase(QuestBook.RUN_KEY + "padel")
	var r := _probe(hud, "replay")
	r.invites["padel"] = ["Padel", "Padel"]
	r.story_mark = a.story_mark
	r.story_cut = a.story_cut
	r.start()
	_expect(int(intro.get(QuestBook.RUN_KEY + "padel", 0)) == QuestBook.RUN_REPLAY, "a replay's run marks the save as a replay: %s" % [intro])
	_expect(QuestBook.cut_short(intro, "padel"), "a replay cut short by a closed app is forgotten (Astra #17)")
	r.finish()
	_expect(not intro.has(QuestBook.RUN_KEY + "padel") and not QuestBook.cut_short(intro, "padel"), "a finished replay clears its mark: %s" % [intro])
	var c := _probe(hud, "fresh")
	c._next_call = 600.0
	c.invites["padel"] = ["Padel", "Padel"]
	c.story_cut = a.story_cut
	_run(c, Activity.RESUME_AT.y + 2.0)
	_expect(c.idle(), "without a mark the first call keeps its own clock")


## Astra critique #5: four chapters never resumed by themselves, because their activities override
## `_idle_tick` without `super` (the resume lived there) and, with two questlines, could not tell
## which one was cut short until their call had rung. The resume is now the kit's (`_resume_step`, in
## `_process`) and rings the chapter's own call by id (`resume_rings`, main.gd wires the QUESTS
## row's call), so it starts as that chapter.
func _resume_kinds() -> void:
	var intro := {}
	QuestBook.mark_run(intro, "padel", true)
	var hud := _hud()
	_hour = 12.0
	_fly = false
	var a := TwoLines.new()
	a.tag = "two lines"
	a.hud = hud
	a.map = _map
	a.first_call = 600.0
	a.call_cool = 100.0
	a.hours = Vector2(8.0, 20.0)
	a.vehicle = func() -> Array: return [_pos, _kmh, _fly, 0.0]
	a.clock = func() -> float: return _hour
	root.add_child(a)
	a.setup(_world)
	a.set_process(false)
	a.invites["padel"] = ["Padel", "Padel"]
	a.invites["kawa"] = ["Kawa", "Kawa"]
	a.resume_rings["kawa"] = func() -> bool: return false
	var director := Activities.new()
	var card_up := [false]
	director.player_world_block = func(_closing: Activity, air_ok: bool) -> String:
		return "card" if card_up[0] else ("air" if _fly and not air_ok else "")
	# The ordinary gate stays closed because the player just dismissed another offer.
	director.add(a, func() -> bool: return false)
	a.story_mark = func(id: String, on: bool) -> void: QuestBook.mark_run(intro, id, on)
	a.story_cut = func(id: String) -> bool: return QuestBook.cut_short(intro, id)
	a.resume_rings["padel"] = func() -> bool: return bool(a.free_now.call()) and a.ring_padel()
	# In the air: an activity that is not flown waits; a flown one (the TESŁO tow) may start from the air.
	_fly = true
	var t := 0.0
	while t < Activity.RESUME_SETTLE + 2.0:
		a._process(STEP)
		t += STEP
	_expect(a.idle() and a.begun == 0, "not flown: the resume waits while the player flies (phase %d)" % a.phase)
	a.flown = true
	card_up[0] = true
	for i in ceili(Activity.RESUME_SETTLE / STEP) + 1:
		a._process(STEP)
	_expect(a.idle() and a.begun == 0, "the resume waits while the other offer is on screen")
	card_up[0] = false
	t = 0.0
	while a.phase != Activity.Phase.RUN and t < Activity.RESUME_SETTLE + 1.0:
		a._process(STEP)
		t += STEP
	_expect(a.phase == Activity.Phase.RUN and a.begun > 0, "a chapter whose activity overrides _idle_tick resumes by itself, a flown one from the air (%.1f s)" % t)
	_fly = false
	_expect(a.run_story == "padel", "it resumes as the chapter that was cut short, through that chapter's own call (run_story '%s')" % a.run_story)
	_expect(a.own_ticks == 0, "its own idle tick waits while the resume is pending (%d ticks)" % a.own_ticks)
	_expect(a.cut_short(), "while it runs it is the chapter that was cut short")
	a.finish()
	_expect(not QuestBook.cut_short(intro, "padel") and QuestBook.is_done(intro, "padel") == false, "finished: the mark goes (the director writes the result)")
	# Every story chapter's QUESTS call is wired as its resume (main.gd).
	var main_src := FileAccess.get_file_as_string("res://scripts/main.gd")
	_expect(main_src.contains("act.resume_rings[str(d[\"id\"])] = d[\"call\"]"), "main.gd wires each chapter's call as its resume ring")
	a.queue_free()


func _resume_plain_job() -> void:
	var intro := {}
	QuestBook.mark_run(intro, "padel", true)
	var hud := _hud()
	var a := _probe(hud, "chapter and plain job")
	a.is_job = true
	a.resume_rings["padel"] = a.ring
	a.story_cut = func(id: String) -> bool: return QuestBook.cut_short(intro, id)
	var marked: Array[String] = []
	a.story_mark = func(id: String, on: bool) -> void:
		marked.append(id)
		QuestBook.mark_run(intro, id, on)
	_run(a, STEP)
	_expect(a.resume_due and a.cut_short() and a._resume_free > 0.0, "the cut chapter is settling while idle")
	var plain := a.ring() and not a.cut_short()
	hud.press(1)
	_expect(plain and marked.is_empty() and QuestBook.cut_short(intro, "padel"),
			"a plain call is not a resume, and refusing it leaves the chapter's mark alone")
	_expect(a.meet() and a.resume_due and a._resume_free == 0.0,
			"starting a plain job leaves the chapter pending with a fresh settle timer")
	a.finish()
	a.queue_free()


func _clock() -> void:
	var hud := _hud()
	var a := _probe(hud)
	var free := [true]
	a.free_now = func() -> bool: return free[0]
	_hour = 12.0
	_fly = false
	_run(a, 9.0)
	_expect(a.idle(), "no call before the first wait")
	_hour = 3.0
	_run(a, 3.0)
	_expect(a.idle(), "no call outside its hours")
	_hour = 12.0
	free[0] = false
	_run(a, 2.0)
	_expect(a.idle(), "no call while something else is on")
	free[0] = true
	_fly = true
	_run(a, 2.0)
	_expect(a.idle(), "no call in the air")
	_fly = false
	_run(a, 1.0)
	_expect(a.phase == Activity.Phase.RING, "then the phone rings by itself")
	hud.press(1)
	_hour = 3.0
	a.force_hours = true
	_run(a, a.call_cool + 1.0)
	_expect(a.phase == Activity.Phase.RING, "force_hours: at any hour, after the wait")
	hud.press(1)
	_hour = 12.0


func _cards() -> void:
	var hud := _hud()
	var a := _probe(hud)
	a.meet()
	_run(a, 0.5)
	var before := a.ticks
	a.show_card(["KARTA", "CARD"], ["tekst", "text"], PackedStringArray(["TAK|YES", "NIE|NO"]))
	_expect(hud.card == "KARTA" and hud.card_is(a), "a card of the run is up and its own")
	_run(a, 1.0)
	_expect(a.ticks == before and is_zero_approx(a._run_t - 0.5), "the run stands while its card is up (%d ticks more)" % (a.ticks - before))
	hud.press(1)
	_expect(a.pressed == [1] and hud.card == "", "its press comes to it, and the card goes")
	_run(a, 0.5)
	_expect(a.ticks > before, "then the run goes on")
	# Somebody else's card (nobody owns it): the activity never hears its press, never hides it.
	var heard: Array[int] = []
	hud.card_pressed.connect(func(i: int) -> void: heard.append(i))
	hud.show_card("CUDZA", "x", PackedStringArray(["OK"]), Color.WHITE)
	hud.press(0)
	_expect(a.pressed == [1] and heard == [0], "a press on somebody else's card is not the activity's (%s / %s)" % [a.pressed, heard])
	a.finish()
	_expect(hud.card == "CUDZA", "the end leaves somebody else's card up")
	hud.hide_card()
	# A call, then somebody else's card over it: the call's time runs out, their card stays.
	a.ring()
	hud.show_card("CUDZA 2", "x", PackedStringArray(["OK"]), Color.WHITE)
	_run(a, a.card_life + 0.3)
	_expect(a.idle() and hud.card == "CUDZA 2", "a call that timed out under somebody else's card leaves theirs up")
	hud.hide_card()
	# A card of the run taken down by something else comes back; under another card it waits.
	a.meet()
	a.show_card(["KARTA 2", "CARD 2"], ["tekst", "text"], PackedStringArray(["OK|OK"]))
	hud.hide_card()
	_run(a, 0.2)
	_expect(hud.card == "KARTA 2" and hud.card_is(a), "a card of the run that something took down comes back")
	hud.show_card("CUDZA 3", "x", PackedStringArray(["OK"]), Color.WHITE)
	_run(a, 0.5)
	_expect(hud.card == "CUDZA 3", "it waits under somebody else's card")
	hud.press(0)
	hud.hide_card()
	_run(a, 0.2)
	_expect(hud.card == "KARTA 2" and a.pressed == [1], "and is back when theirs goes, their press not taken as its own")
	hud.press(0)
	_expect(a.pressed == [1, 0], "then its own press")
	a.finish()


## Only cards that stop a run take the D-pad automatically, and only when they need a third choice.
func _run_card_modal() -> void:
	var hud := _hud()
	var a := _probe(hud)
	a.meet()
	for holds: bool in [true, false]:
		a.cards_hold = holds
		for size: int in [2, 3]:
			var buttons := PackedStringArray(["ONE", "TWO", "THREE"])
			buttons.resize(size)
			for side: bool in [false, true]:
				if side:
					a.show_side_card(["KARTA", "CARD"], ["", ""], buttons)
				else:
					a.show_card(["KARTA", "CARD"], ["", ""], buttons)
				_expect(hud.card_modal == (holds and size == 3),
						"CH-02 the D-pad follows the run card's hold and choice count (side %s, holds %s, %d choices)" % [side, holds, size])
	a.finish()


func _target_and_end() -> void:
	var hud := _hud()
	var a := _probe(hud)
	_expect(not a.has_target() and not a._beacon.visible, "no target while idle")
	a.meet()
	var want := Vector3(100.0, _map.ground_height(100.0, 50.0), 50.0)
	_expect(a.has_target() and a.target_position().is_equal_approx(want) and a.stop_spot().is_equal_approx(want),
			"set_target: the point at the ground's height (%s)" % a.target_position())
	_expect(a._beacon.visible and a._beacon.position.is_equal_approx(want), "the beacon stands on the target")
	_expect(a.target_colour() == a.colour, "the target has the activity's colour")
	_expect(hud.status == "jedź", "the status line is up")
	# The subclass leaves everything up; the end takes it all down.
	a.show_card(["KARTA", "CARD"], ["tekst", "text"], PackedStringArray(["OK|OK"]))
	a.finish()
	_expect(a.idle() and not a.has_target() and not a._beacon.visible and hud.status == "" and hud.card == "",
			"the end takes down the target, the beacon, the status line and the card")
	_expect(a.ended == 1, "and tells the subclass once")
	a.meet()
	a.clear_target()
	_expect(not a.has_target() and not a._beacon.visible, "clear_target: no target, no beacon")
	a.finish()


## What the second activity needed of the kit (bar_crawl.gd).
func _refusals_and_looks() -> void:
	var hud := _hud()
	var a := _probe(hud)
	# A call or an offer turned down: the subclass hears how, with the phase still set.
	a.ring()
	_run(a, a.card_life + 0.3)
	a.ring()
	hud.press(1)
	a.ring()
	hud.press(0)
	hud.press(1)
	a.ring()
	hud.press(0)
	_run(a, a.card_life + 0.3)
	_expect(a.refused == [[Activity.Phase.RING, true], [Activity.Phase.RING, false], [Activity.Phase.OFFER, false], [Activity.Phase.OFFER, true]],
			"_refused: a call missed, a call declined, an offer declined, an offer missed (%s)" % [a.refused])
	a.ring()
	hud.press(0)
	hud.press(0)
	_expect(a.refused.size() == 4 and a.busy(), "an offer taken is not a refusal")
	a.finish()
	# Nothing to offer after all: back to idle, the whole wait until the next call.
	a.no_offer = true
	var ended := a.ended
	a.ring()
	hud.press(0)
	_expect(a.idle() and hud.card == "" and a.ended == ended + 1 and a.begun == 1, "no offer to make: idle again, no card, nothing begun")
	_expect(is_equal_approx(a._next_call - a._session, a.call_cool), "and the next call the whole wait away")
	a.no_offer = false
	# A card with a life closes by itself, as its first button would; one without waits.
	a.meet()
	a.pressed.clear()
	a.show_card(["WYNIK", "RESULT"], ["tekst", "text"], PackedStringArray(["OK|OK", "INNE|OTHER"]), 2.0)
	_run(a, 1.8)
	_expect(hud.card == "WYNIK" and a.pressed.is_empty(), "a card with a life is up until its life is over")
	_run(a, 0.4)
	_expect(hud.card == "" and a.pressed == [0], "then it closes as its first button would (%s)" % [a.pressed])
	a.show_card(["PYTANIE", "QUESTION"], ["tekst", "text"], PackedStringArray(["OK|OK"]))
	_run(a, 30.0)
	_expect(hud.card == "PYTANIE" and a.pressed == [0], "a card without a life waits for its press")
	hud.press(0)
	# A subclass with its own `_card_expired` (the rave's door): the card goes down, no button is
	# pressed, the subclass hears it once, and the run goes on.
	a.own_expiry = true
	a.pressed.clear()
	a.show_card(["BRAMKA", "DOOR"], ["tekst", "text"], PackedStringArray(["TAK|YES", "NIE|NO"]), 2.0)
	_run(a, 1.8)
	_expect(hud.card == "BRAMKA" and a.expired == 0, "a card with a life and its own expiry is up until its life is over")
	var ticks := a.ticks
	_run(a, 0.4)
	_expect(hud.card == "" and a.pressed.is_empty() and a.expired == 1 and not a._card_up,
			"then it goes down with no press, and the subclass hears it once (pressed %s, expired %d)" % [a.pressed, a.expired])
	_expect(a.busy() and a.ticks > ticks, "and the run goes on")
	_run(a, 5.0)
	_expect(a.expired == 1, "once only")
	# A press before the life is over is a press, not an expiry.
	a.show_card(["BRAMKA", "DOOR"], ["tekst", "text"], PackedStringArray(["TAK|YES", "NIE|NO"]), 2.0)
	_run(a, 1.0)
	hud.press(1)
	_run(a, 3.0)
	_expect(a.pressed == [1] and a.expired == 1, "a press before the life is over is a press (pressed %s, expired %d)" % [a.pressed, a.expired])
	# The autopilot's tap comes first: it presses the first button, whatever the expiry would do.
	a.autopilot = true
	a.pressed.clear()
	a.show_card(["BRAMKA", "DOOR"], ["tekst", "text"], PackedStringArray(["TAK|YES", "NIE|NO"]), 60.0)
	_run(a, Activity.AUTO_CARD + 0.3)
	_expect(a.pressed == [0] and a.expired == 1, "the autopilot presses the first button of a card with a life (pressed %s)" % [a.pressed])
	# Or the button the subclass names (the boat race's result card: its second, WYJDŹ).
	a.auto_btn = 1
	a.pressed.clear()
	a.show_card(["BRAMKA", "DOOR"], ["tekst", "text"], PackedStringArray(["TAK|YES", "NIE|NO"]), 60.0)
	_run(a, Activity.AUTO_CARD + 0.3)
	_expect(a.pressed == [1] and a.expired == 1 and hud.card == "", "the autopilot presses the button the subclass names (pressed %s)" % [a.pressed])
	# Or none: the card waits for its life.
	a.auto_btn = -1
	a.pressed.clear()
	a.show_card(["BRAMKA", "DOOR"], ["tekst", "text"], PackedStringArray(["TAK|YES", "NIE|NO"]), Activity.AUTO_CARD + 1.0)
	_run(a, Activity.AUTO_CARD + 0.5)
	_expect(a.pressed.is_empty() and a.expired == 1 and hud.card == "BRAMKA", "with no button named the autopilot leaves the card up (pressed %s)" % [a.pressed])
	_run(a, 1.0)
	_expect(a.pressed.is_empty() and a.expired == 2 and hud.card == "", "until its life is over (expired %d)" % a.expired)
	a.auto_btn = 0
	a.autopilot = false
	a.own_expiry = false
	# A card's colour: the activity's, or its own; a card put back keeps it.
	a.show_card(["BRAMKA", "DOOR"], ["tekst", "text"], PackedStringArray(["TAK|YES", "NIE|NO"]))
	_expect(hud.accent == a.colour, "a card of the run has the activity's colour")
	hud.press(0)
	a.show_card(["BRAMKA", "DOOR"], ["tekst", "text"], PackedStringArray(["TAK|YES", "NIE|NO"]), 0.0, false, Color.RED)
	_expect(hud.accent == Color.RED, "or the colour it is given")
	hud.hide_card()
	hud.accent = Color.WHITE
	_run(a, 0.1)
	_expect(hud.card == "BRAMKA" and hud.accent == Color.RED, "and a card put back keeps that colour")
	hud.press(0)
	a.pressed.clear()
	# The arrow shows unless the subclass says otherwise (the boat race's rings lead on the water).
	_expect(a.target_arrow(), "target_arrow: the arrow shows by default")
	# The arrow's words: the metres, or the subclass's own.
	_expect(a.target_label(37) == "37 m", "target_label: the metres (%s)" % a.target_label(37))
	a.label = "???"
	_expect(a.target_label(37) == "???", "target_label: the subclass's own words")
	a.label = ""
	# The status line: the activity's colour, or its own.
	a.status("Próba", "1/1", "5 m", ["jedź", "drive"], 0.5)
	_expect(hud.tint == a.colour, "the status line has the activity's colour")
	a.status("Próba", "1/1", "5 m", ["jedź", "drive"], 0.5, Color.RED)
	_expect(hud.tint == Color.RED, "or the colour it is given")
	# The badge beside the title (a race's place): none unless asked for.
	_expect(hud.badge == "", "the status line has no badge unless it is given one")
	a.status("Próba", "1/1", "5 m", ["jedź", "drive"], 0.5, Color(0, 0, 0, 0), "2/9")
	_expect(hud.badge == "2/9" and hud.tint == a.colour, "the status line's badge reaches the HUD, in the activity's colour still")
	a.status("Próba", "1/1", "5 m", ["jedź", "drive"], 0.5)
	_expect(hud.badge == "", "and the next line without one has none")
	# The line's small pictures (the kebab's heat, the jars): none unless asked for.
	_expect(hud.icons.is_empty(), "the status line has no pictures unless it is given some: %s" % [hud.icons])
	a.status("Próba", "1/1", "5 m", ["jedź", "drive"], 0.5, Color.RED, "1/1", {"heat": 0.75})
	_expect(hud.icons == {"heat": 0.75} and hud.badge == "1/1" and hud.tint == Color.RED and hud.status == "jedź" and hud.hint_en == "drive",
			"the status line's pictures reach the HUD, with its badge, its colour and both hints: %s" % [hud.icons])
	a.status("Próba", "1/1", "5 m", ["jedź", "drive"], 0.5, Color(0, 0, 0, 0), "", {"jars": [5, 6], "shake": 0.25})
	_expect(hud.icons == {"jars": [5, 6], "shake": 0.25} and hud.tint == a.colour, "the jars' picture too, in the activity's colour: %s" % [hud.icons])
	a.status("Próba", "1/1", "5 m", ["jedź", "drive"], 0.5)
	_expect(hud.icons.is_empty(), "and the next line without pictures has none")
	# The ring beside the spot, with its own radius.
	a.set_target(Vector2(10.0, 20.0))
	_expect(is_equal_approx(a._beacon._ring_radius, a.arrive - 0.5), "the ring's radius is the stop ring's by default")
	a.set_target(Vector2(10.0, 20.0), false, Vector3(12.0, 5.0, 22.0), 9.0)
	_expect(a.target_position().is_equal_approx(Vector3(10.0, _map.ground_height(10.0, 20.0), 20.0)), "set_target with a ring of its own: the target is still the spot")
	_expect(a._beacon.position.is_equal_approx(Vector3(12.0, 5.0, 22.0)) and is_equal_approx(a._beacon._ring_radius, 9.0),
			"and the ring stands where it is told, as wide as told (%s, %.1f)" % [a._beacon.position, a._beacon._ring_radius])
	# A mark: a second ring that is not the target (nobody waves there), gone with the target.
	_expect(a._mark == null, "no mark until one is asked for")
	a.set_mark(Vector3(40.0, 2.0, 60.0), 3.0, Color.GOLD)
	_expect(a._mark != null and a._mark.visible and a._mark.position.is_equal_approx(Vector3(40.0, 2.0, 60.0))
			and is_equal_approx(a._mark._ring_radius, 3.0) and not a._mark.waving, "set_mark: a ring where it is told, as wide as told, nobody waving")
	_expect(a._mark._colour == Color.GOLD and a._mark != a._beacon, "in its own colour, and not the target's beacon")
	_expect(a.target_position().is_equal_approx(Vector3(10.0, _map.ground_height(10.0, 20.0), 20.0)) and a._beacon.visible,
			"the mark moves no target")
	var first_mark: Node3D = a._mark
	a.set_mark(Vector3(41.0, 2.0, 61.0), 3.0, Color.RED)
	_expect(a._mark == first_mark and a._mark._colour == Color.RED and a._mark.position.is_equal_approx(Vector3(41.0, 2.0, 61.0)),
			"a second mark is the same ring, moved and recoloured")
	a.clear_target()
	_expect(not a._mark.visible and not a._beacon.visible, "clear_target takes the mark down too")
	a.set_mark(Vector3(40.0, 2.0, 60.0), 3.0, Color.GOLD)
	# A card with its buttons one under the other.
	a.show_card(["WYNIK", "RESULT"], ["tekst", "text"], PackedStringArray(["OK|OK"]))
	_expect(hud.card == "WYNIK" and not hud.stacked, "a run's card has its buttons side by side by default")
	hud.press(0)
	a.show_card(["WYNIK", "RESULT"], ["tekst", "text"], PackedStringArray(["OK|OK"]), 0.0, true)
	_expect(hud.card == "WYNIK" and hud.stacked, "or one under the other when asked")
	hud.hide_card()
	_run(a, 0.1)
	_expect(hud.card == "WYNIK" and hud.stacked, "and a stacked card put back is still stacked")
	hud.press(0)
	# A job's cards sit at the bottom of the screen (the round-up's); the others in the middle.
	_expect(not a.cards_low and not a.is_job and not hud.low, "a run's card is in the middle of the screen by default, and an activity is no job unless it says so")
	a.cards_low = true
	a.show_card(["NISKO", "LOW"], ["tekst", "text"], PackedStringArray(["OK|OK"]))
	_expect(hud.card == "NISKO" and hud.low, "cards_low: the card sits at the bottom")
	hud.hide_card()
	_run(a, 0.1)
	_expect(hud.card == "NISKO" and hud.low, "and a low card put back is still low")
	hud.press(0)
	a.cards_low = false
	a.show_card(["WYNIK", "RESULT"], ["tekst", "text"], PackedStringArray(["OK|OK"]))
	_expect(hud.card == "WYNIK" and not hud.low, "the next card without it is in the middle again")
	hud.press(0)
	a.finish()
	_expect(not a._mark.visible, "the end takes the mark down")


func _abort_and_limit() -> void:
	var hud := _hud()
	var a := _probe(hud)
	a.ring()
	hud.abort_pressed.emit()
	_expect(a.phase == Activity.Phase.RING, "the ✕ does nothing to a call")
	hud.press(0)
	hud.abort_pressed.emit()
	_expect(a.phase == Activity.Phase.OFFER, "nor to an offer")
	hud.press(0)
	a.show_card(["KARTA", "CARD"], ["tekst", "text"], PackedStringArray(["OK|OK"]))
	hud.abort_pressed.emit()
	_expect(a.phase == Activity.Phase.RUN, "nor to a run with its card up")
	hud.press(0)
	a.may_abort = false
	hud.abort_pressed.emit()
	_expect(a.phase == Activity.Phase.RUN, "nor when the subclass says not now")
	a.may_abort = true
	hud.toasts.clear()
	hud.abort_pressed.emit()
	_expect(a.idle() and hud.toasts == ["Koniec próby"], "the ✕ drops the run, with the quit words (%s)" % [hud.toasts])
	_expect(is_equal_approx(a._next_call - a._session, a.call_cool), "then the whole wait")
	var director := Activities.new()
	var fallback := [0]
	director.abort_fallback = func() -> bool:
		fallback[0] += 1
		return true
	director.add(a)
	a.start()
	a.may_abort = false
	_expect(not director.abort() and fallback[0] == 0, "a protected run blocks the fallback")
	a.may_abort = true
	_expect(director.abort() and a.idle() and fallback[0] == 0, "one abort goes to the run alone")
	_expect(director.abort() and fallback[0] == 1, "the idle fallback gets one confirmation")
	# The play limit: dropped without the words.
	a.play_limit = 5.0
	a.meet()
	hud.toasts.clear()
	_run(a, 4.5)
	_expect(a.phase == Activity.Phase.RUN, "inside the play limit: still on")
	_run(a, 1.0)
	_expect(a.idle() and hud.toasts.is_empty(), "past the play limit: dropped, no words")


func _autopilot() -> void:
	var hud := _hud()
	var a := _probe(hud)
	a.autopilot = true
	a.ring()
	_run(a, Activity.AUTO_ANSWER - 0.3)
	_expect(a.phase == Activity.Phase.RING, "the autopilot waits a moment")
	_run(a, 0.5)
	_expect(a.phase == Activity.Phase.OFFER, "then answers")
	_run(a, Activity.AUTO_ANSWER + 0.2)
	_expect(a.phase == Activity.Phase.RUN, "and takes the offer")
	a.show_card(["KARTA", "CARD"], ["tekst", "text"], PackedStringArray(["OK|OK", "NIE|NO"]))
	_run(a, Activity.AUTO_CARD + 0.2)
	_expect(a.pressed == [0] and hud.card == "", "and presses a card of the run")
	a.finish()


## What a job with several kinds of order needed of the kit (trend_job.gd): a request card that
## leaves the player free, a caller with a face of their own, cards of the run beside the road.
func _job_cards() -> void:
	var hud := _hud()
	var a := _probe(hud)
	# The caller's face.
	a.ring()
	_expect(hud.side and hud.face == "" and hud.body_en == "Somebody who tests.", "a call names no face by default (the HUD takes the caller's name): \"%s\"" % hud.face)
	hud.press(1)
	a.call_face = "Zenek"
	a.ring()
	_expect(hud.face == "Zenek" and hud.card.contains("PRÓBA"), "_call_card's \"face\": the call shows that portrait, under the caller's name still (%s, %s)" % [hud.face, hud.card])
	a.call_face = ""
	# The offer: busy by default; with `offer_busy` off only the run is.
	hud.press(0)
	_expect(a.phase == Activity.Phase.OFFER and a.busy() and a.offer_busy, "an offer holds the player by default")
	_expect(hud.side and hud.face == "Próba" and hud.card_en == "PROBE: \"COMING?\"" and hud.body_en == "Drive.", "the offer sits beside the road, with its face and both languages (%s)" % hud.face)
	hud.press(1)
	a.offer_busy = false
	a.ring()
	_expect(not a.busy() and not a.idle(), "offer_busy off: a ringing phone is as before, not busy and not idle")
	hud.press(0)
	_expect(a.phase == Activity.Phase.OFFER and not a.busy() and not a.idle(), "offer_busy off: the offer card is up and the player is still free")
	hud.abort_pressed.emit()
	_expect(a.phase == Activity.Phase.OFFER, "the ✕ still does nothing to it")
	_run(a, a.card_life + 0.3)
	_expect(a.idle() and hud.card == "" and a.refused.back() == [int(Activity.Phase.OFFER), true], "and it still goes when nobody takes it (%s)" % [a.refused])
	a.ring()
	hud.press(0)
	hud.press(0)
	_expect(a.phase == Activity.Phase.RUN and a.busy(), "taken: the run is busy, as always")
	# A card of the run beside the road.
	a.show_side_card(["BOK", "SIDE"], ["tekst", "text"], PackedStringArray(["OK|OK", "NIE|NO"]))
	_expect(hud.card == "BOK" and hud.side and hud.card_is(a) and hud.accent == a.colour and not hud.low and not hud.stacked and hud.face == "",
			"show_side_card: the run's card beside the road, its own, in the activity's colour, no face")
	_expect(hud.card_en == "SIDE" and hud.body == "tekst" and hud.body_en == "text" and hud.buttons == 2, "with both languages and its buttons")
	var ticks := a.ticks
	_run(a, 1.0)
	_expect(a.ticks == ticks, "the run stands while it is up")
	hud.hide_card()
	_run(a, 0.1)
	_expect(hud.card == "BOK" and hud.side and hud.card_is(a), "a side card that something took down comes back beside the road")
	a.pressed.clear()
	hud.press(1)
	_expect(a.pressed == [1] and hud.card == "", "its press comes to the activity")
	a.show_side_card(["BOK 2", "SIDE 2"], ["tekst", "text"], PackedStringArray(["OK|OK"]), 3.0, Color.CRIMSON)
	_expect(hud.side and hud.accent == Color.CRIMSON, "with a tint: in that colour")
	_run(a, 2.5)
	_expect(hud.card == "BOK 2" and a.pressed == [1], "with a life: up until it runs out")
	_run(a, 1.0)
	_expect(hud.card == "" and a.pressed == [1, 0], "then closed as its first button (%s)" % [a.pressed])
	a.autopilot = true
	a.show_side_card(["BOK 3", "SIDE 3"], ["tekst", "text"], PackedStringArray(["OK|OK"]))
	_run(a, Activity.AUTO_CARD + 0.2)
	_expect(hud.card == "" and a.pressed == [1, 0, 0], "the autopilot taps a side card as any card of the run")
	a.autopilot = false
	a.show_card(["ŚRODEK", "MIDDLE"], ["tekst", "text"], PackedStringArray(["OK|OK"]))
	_expect(hud.card == "ŚRODEK" and not hud.side, "the next show_card is in the middle again")
	hud.hide_card()
	_run(a, 0.1)
	_expect(hud.card == "ŚRODEK" and not hud.side, "and comes back in the middle")
	a.finish()
	_expect(a.idle() and hud.card == "", "the end takes a card down wherever it sat")
	a.show_side_card(["BOK 4", "SIDE 4"], ["tekst", "text"], PackedStringArray(["OK|OK"]))
	a.finish()
	_expect(hud.card == "", "a side card too")


## What a ride needed of the kit (rides.gd): cards the drive goes on under, the ✕ under them, a
## card taken down without a press, a side card with its buttons stacked, and the autopilot's car
## driven by the activity itself.
func _ride_cards() -> void:
	var hud := _hud()
	var a := _probe(hud)
	var frames := func(n: int) -> void:
		for i in n:
			a._process(STEP)
	_expect(a.cards_hold, "a card of the run holds the run by default")
	# A holding card stops the run in the frame it closes too (its life: 0.25 s, the third frame).
	a.meet()
	a.show_card(["KRÓTKA", "SHORT"], ["tekst", "text"], PackedStringArray(["OK|OK"]), 0.25)
	var ticks := a.ticks
	frames.call(3)
	_expect(hud.card == "" and a.pressed == [0] and a.ticks == ticks, "a holding card whose life ran out: no run tick in that frame (%d)" % (a.ticks - ticks))
	frames.call(1)
	_expect(a.ticks == ticks + 1, "the run goes on the frame after")
	a.finish()
	# Cards the drive goes on under.
	a.cards_hold = false
	a.pressed.clear()
	a.meet()
	a.show_side_card(["PYTA", "ASKS"], ["tekst", "text"], PackedStringArray(["TAK|YES", "NIE|NO"]), 0.0, Color(0, 0, 0, 0), true)
	_expect(hud.card == "PYTA" and hud.side and hud.stacked and hud.card_is(a) and hud.accent == a.colour,
			"show_side_card's `stacked`: beside the road, its buttons one under the other, in the activity's colour")
	ticks = a.ticks
	var run_t := a._run_t
	frames.call(10)
	_expect(a.ticks == ticks + 10 and hud.card == "PYTA", "cards_hold off: the run goes on under its card, every frame (%d of 10)" % (a.ticks - ticks))
	_expect(is_equal_approx(a._run_t - run_t, 10 * STEP), "and the run's clock with it")
	hud.hide_card()
	frames.call(1)
	_expect(hud.card == "PYTA" and hud.stacked and hud.card_is(a), "a card something took down still comes back, stacked as it was")
	hud.press(1)
	_expect(a.pressed == [1] and hud.card == "" and a.phase == Activity.Phase.RUN, "its press still comes to the activity")
	a.show_side_card(["WYNIK", "RESULT"], ["tekst", "text"], PackedStringArray(), 0.25)
	_expect(hud.card == "WYNIK" and not hud.stacked and hud.buttons == 0, "the next side card: not stacked, no buttons")
	ticks = a.ticks
	frames.call(3)
	_expect(hud.card == "" and a.pressed == [1, 0], "its life still closes it as its first button (%s)" % [a.pressed])
	_expect(a.ticks == ticks + 3, "and the run ticked in the frame it closed too (%d of 3)" % (a.ticks - ticks))
	# The autopilot's tap.
	a.autopilot = true
	a.show_side_card(["PYTA 2", "ASKS 2"], ["tekst", "text"], PackedStringArray(["TAK|YES", "NIE|NO"]))
	a.auto_btn = 1
	_run(a, Activity.AUTO_CARD + 0.2)
	_expect(hud.card == "" and a.pressed == [1, 0, 1], "the autopilot taps such a card as any other (%s)" % [a.pressed])
	a.auto_btn = 0
	a.autopilot = false
	# The ✕: under a card that does not hold, the run drops and the card goes.
	a.show_side_card(["PYTA 3", "ASKS 3"], ["tekst", "text"], PackedStringArray(["TAK|YES", "NIE|NO"]))
	a.may_abort = false
	hud.abort_pressed.emit()
	_expect(a.phase == Activity.Phase.RUN and hud.card == "PYTA 3", "cards_hold off: the ✕ still asks the subclass")
	a.may_abort = true
	hud.toasts.clear()
	hud.abort_pressed.emit()
	_expect(a.idle() and hud.card == "" and hud.toasts == ["Koniec próby"], "cards_hold off: the ✕ drops the run under its card, and the card goes (%s)" % [hud.toasts])
	# A card taken down without a press.
	a.meet()
	a.pressed.clear()
	a.close_card()
	_expect(a.phase == Activity.Phase.RUN and a.pressed.is_empty(), "close_card with no card up: nothing")
	a.show_side_card(["PYTA 4", "ASKS 4"], ["tekst", "text"], PackedStringArray(["TAK|YES", "NIE|NO"]), 0.25)
	a.close_card()
	_expect(hud.card == "" and a.pressed.is_empty() and a.phase == Activity.Phase.RUN, "close_card: the card is down, nothing was pressed, the run is on")
	frames.call(4)
	_expect(hud.card == "" and a.pressed.is_empty(), "and it neither comes back nor runs out afterwards")
	a.show_side_card(["PYTA 5", "ASKS 5"], ["tekst", "text"], PackedStringArray(["TAK|YES", "NIE|NO"]))
	hud.show_card("CUDZA", "x", PackedStringArray(["OK"]), Color.WHITE)
	a.close_card()
	_expect(hud.card == "CUDZA", "close_card never takes down somebody else's card")
	hud.hide_card()
	frames.call(2)
	_expect(hud.card == "", "and the closed card does not come back once theirs is gone")
	a.finish()
	# A card whose press ends the run (the ride's result card, which goes by itself): the run does
	# not tick once more after its own end.
	a.meet()
	a.pressed.clear()
	a.ends_on_press = true
	a.show_side_card(["KONIEC", "THE END"], ["tekst", "text"], PackedStringArray(), 0.25)
	ticks = a.ticks
	var ends := a.ended
	frames.call(3)
	_expect(a.idle() and a.ended == ends + 1 and a.pressed == [0] and hud.card == "", "cards_hold off: a card whose life ends the run ends it (%s)" % [a.pressed])
	_expect(a.ticks == ticks + 2, "and the run does not tick in the frame of its own end (%d of 2)" % (a.ticks - ticks))
	frames.call(2)
	_expect(a.ticks == ticks + 2, "nor in the frames after it")
	a.ends_on_press = false
	# A holding activity is as before: the ✕ does nothing under its card (`_abort_and_limit`).
	# The autopilot's car.
	_expect(not a.drive_player(), "drive_player: false by default (main.gd slides the autopilot's car to the target)")
	a.drives = true
	_expect(a.drive_player(), "a subclass that drives the car itself says so")


# --- the director ----------------------------------------------------------------------------------

func _director() -> void:
	var hud := _hud()
	var d := Activities.new()
	var a := _probe(hud, "first")
	var b := _probe(hud, "second")
	d.add(a)
	d.add(b)
	_expect(not d.busy() and d.current() == null and d.busy_tag() == "" and d.targeted() == null and d.grounded().is_empty(),
			"nothing on: no current activity, no tag, no target, the helicopter free")
	_expect(d.may_start(a) and d.may_start(b), "both may start")
	# `world_free` is main.gd's test for everything outside the kit: here, no card up.
	d.world_free = func() -> bool: return not hud.card_showing()
	a.ring()
	_expect(not d.busy() and not d.may_start(b), "the first rings: not busy yet, but its call holds the second (world_free)")
	hud.press(0)
	_expect(d.busy() and d.current() == a and d.busy_tag() == "first", "the first on its offer: it is the current one")
	hud.press(0)
	_expect(d.targeted() == a and d.grounded() == ["Próba nie lata", "The probe doesn't fly"], "the first runs: its target, its word on the helicopter")
	_expect(not d.may_start(b) and d.may_start(a), "the second may not start while the first is on")
	_expect(d.start_blocker(b, a, true) == "" and d.start_blocker(b, null, true) == a.tag,
			"PLAY preview ignores just the closing owner, dispatch waits for it to finish")
	var other := _probe(hud, "third")
	d.add(other)
	other.phase = Activity.Phase.RUN
	_expect(d.start_blocker(b, a, true) == other.tag, "the closing activity cannot mask a second busy owner")
	other.phase = Activity.Phase.RING
	_expect(d.start_blocker(b, a, true) == other.tag, "preview cannot take a competing ring")
	d.list.erase(other)
	other.free()
	_hour = 12.0
	_fly = false
	_run(b, 30.0)
	_expect(b.idle(), "so the second does not ring by its clock")
	a.finish()
	b.finish()
	_expect(not d.busy(), "both idle again")
	# Story PR 2: while one holds the opening, the other's turn never comes; it rings again once let go.
	a.opening = true
	_expect(not d.my_turn(b) and d.my_turn(a), "the opening holds every other caller's turn, not its own")
	a.opening = false
	_expect(d.my_turn(b), "and lets them ring once Kebabulo is answered")
	_run(b, 101.0)
	_expect(b.phase == Activity.Phase.RING, "now the second rings")
	hud.press(1)
	d.world_free = func() -> bool: return false
	_expect(not d.may_start(a) and not d.may_start(b), "world_free false: nobody may start")
	_run(a, 300.0)
	_expect(a.idle(), "and nobody rings")
	# An activity that brings its own test for the world (the EV tow may start from the air,
	# which `world_free` refuses): the director asks that one in place of `world_free`, and the
	# kit's own rule (one at a time) still holds.
	var own := [true]
	var c := _probe(hud, "third")
	d.add(c, func() -> bool: return own[0])
	_expect(d.may_start(c) and not d.may_start(a), "an activity joined with its own world test is asked that, not world_free")
	own[0] = false
	_expect(not d.may_start(c), "its own test says no: it may not start")
	own[0] = true
	d.world_free = func() -> bool: return true
	a.ring()
	hud.press(0)
	_expect(d.current() == a and not d.may_start(c), "another activity of the kit is on: it may not start, whatever its own test says")
	# PT-79: quest focus counts any activity of the kit that is on (the map shows only its target),
	# but not the one whose cards alone are no quest (the rescue line), and main's own `running`.
	_expect(d.focus(false) and d.focus(false, b), "focus: an activity of the kit on is a quest (PT-79)")
	_expect(not d.focus(false, a), "focus: not the cards-only one (the rescue line's cards)")
	a.finish()
	_expect(not d.focus(false) and d.focus(true), "focus: nothing on is no quest; main's running still counts")
	_expect(d.may_start(c) and not c.flown, "free again; an activity is not flown unless it says so")
	# A job whose request card leaves the player free (`offer_busy` off): the director counts it
	# as on only once it runs, so its card holds nobody by itself.
	a.offer_busy = false
	a.ring()
	hud.press(0)
	_expect(a.phase == Activity.Phase.OFFER and not d.busy() and d.current() == null and d.busy_tag() == "" and d.grounded().is_empty(),
			"offer_busy off: with the offer card up the director has nobody on, and the helicopter is free")
	_expect(d.may_start(c), "and another activity may start")
	hud.press(0)
	_expect(d.current() == a and d.busy_tag() == "first" and not d.may_start(c), "taken: now it is the current one")
	a.finish()
	# `offering`, each joined activity's `request_up`: a request card that leaves the player free
	# is up, someone else's (a rival's challenge waits for it, rivals.gd). An offer that holds the
	# player is no such card (it is on: `free_now` answers for it).
	_expect(not d.offering() and not a.request_up.call() and not b.request_up.call(), "no request card up: nobody is offering")
	a.ring()
	_expect(not d.offering(), "a ringing phone is no request card")
	hud.press(0)
	_expect(d.offering() and d.offering(b) and not d.offering(a) and b.request_up.call() and c.request_up.call() and not a.request_up.call(),
			"offer_busy off, its request card up: the others see it, the one offering does not")
	hud.press(0)
	_expect(not d.offering() and not b.request_up.call(), "taken: it runs, no request card is up")
	a.finish()
	a.offer_busy = true
	a.ring()
	hud.press(0)
	_expect(a.phase == Activity.Phase.OFFER and not d.offering() and not b.request_up.call(), "an offer that holds the player is no request card")
	a.finish()
	var lone := _probe(hud, "lone")
	_expect(not lone.request_up.call(), "an activity that never joined the director sees no request card")
	lone.free()
	# The target's two words for main.gd: what the camera calls it and whether it is the main line's.
	_expect(a.target_source() == "job" and not a.main_target(false) and not a.main_target(true), "the kit's target: a job's for the camera, not the main line's")
	a.is_job = true
	_expect(a.main_target(true) and not a.main_target(false), "a side job's target is the main line's while the guide runs, and only then")
	a.is_job = false
	# The side jobs (`is_job`): `job_on` is what the game asked jobs.gd by name ("is a kebab, a
	# ride, the round-up or a trend job on?"). True while one of them is on, and only then.
	_expect(not d.job_on(), "nothing on: no job on")
	a.ring()
	hud.press(0)
	hud.press(0)
	_expect(d.busy() and d.current() == a and not d.job_on(), "an activity that is not a job runs: the director is busy, no job is on")
	a.finish()
	b.is_job = true
	b.offer_busy = false
	b.ring()
	hud.press(0)
	_expect(b.phase == Activity.Phase.OFFER and not d.job_on(), "a job's request card that leaves the player free: no job on yet")
	hud.press(0)
	_expect(d.job_on() and d.current() == b, "the request taken: a job is on")
	a.is_job = true
	_expect(d.job_on(), "a job is on whichever of the jobs it is (the first is one now, and idle)")
	b.finish()
	_expect(not d.job_on(), "the job over: none on")
	a.is_job = false
	b.is_job = false
	b.offer_busy = true
	# The M and K keys (the pad's A and X): the director asks each activity in the order they
	# joined; the first that takes the key gets it and nobody after it is asked. The kit's own
	# answer is "not mine".
	_expect(not d.primary() and not d.secondary(), "no activity takes a key unless it says so")
	a.keys = true
	b.keys = true
	c.keys = true
	_expect(not d.primary() and not d.secondary() and a.keyed.is_empty() and b.keyed.is_empty() and c.keyed.is_empty(),
			"nobody has a card of the run up: the keys are nobody's")
	b.start()
	b.show_card(["KARTA", "CARD"], ["Tekst", "Text"], PackedStringArray(["OK", "NIE"]))
	var b_pressed := b.pressed.size()
	_expect(d.secondary() and b.keyed == [1] and b.pressed.size() == b_pressed + 1 and b.pressed[-1] == 1
			and a.keyed.is_empty() and c.keyed.is_empty() and not hud.card_showing(),
			"K goes to the one whose card is up, as its second button (%s, %s)" % [b.keyed, b.pressed])
	_expect(not d.primary() and b.keyed == [1], "its card is down now: M is nobody's")
	# Two with a card up at once (the game never has that): the one that joined first takes the
	# key, alone.
	a.start()
	a.show_card(["PIERWSZA", "FIRST"], ["Tekst", "Text"], PackedStringArray(["OK"]))
	b.show_card(["DRUGA", "SECOND"], ["Tekst", "Text"], PackedStringArray(["OK"]))
	_expect(d.primary() and a.keyed == [0] and b.keyed == [1] and c.keyed.is_empty() and hud.card == "DRUGA",
			"M with two cards up: the first in the list takes it and the second is not asked (%s, %s)" % [a.keyed, b.keyed])
	_expect(d.primary() and a.keyed == [0] and b.keyed == [1, 0] and not hud.card_showing(), "M again: now it is the second's (%s)" % [b.keyed])
	a.finish()
	b.finish()
	a.keys = false
	b.keys = false
	c.keys = false
	# The one answer (Codex review of PR 6): M and K answer any kit call or offer card of its own.
	a.ring()
	_expect(a.phase == Activity.Phase.RING and d.primary() and a.phase != Activity.Phase.RING, "M answers a kit activity's call (%s)" % a.phase)
	_expect(a.phase == Activity.Phase.OFFER and hud.button_words == PackedStringArray(Activity.OFFER_BUTTONS),
			"the kit's offer card shows the one answer: %s" % [hud.button_words])
	if a.phase == Activity.Phase.OFFER:
		_expect(d.secondary() and a.idle(), "K says NIE TERAZ on a kit activity's offer")
	if not a.idle():
		a.finish()
	# The ✕ (hud.abort_pressed) goes through the director to one activity (2026-11-15): with two runs
	# up at once (a run started past the director: a meeting, a test flag), one press drops one, the
	# first in the list that takes it; one under its own card that holds it is passed over; with one
	# run up it is that one's ✕ as before; an activity that never joined still hears it itself.
	a.meet()
	b.meet()
	hud.abort_pressed.emit()
	_expect(a.idle() and b.phase == Activity.Phase.RUN, "one ✕ with two runs up drops one, the first in the list (%d, %d)" % [a.phase, b.phase])
	hud.abort_pressed.emit()
	_expect(b.idle(), "the next ✕ drops the other")
	a.meet()
	b.meet()
	a.show_card(["KARTA", "CARD"], ["Tekst", "Text"], PackedStringArray(["OK"]))
	hud.abort_pressed.emit()
	_expect(a.phase == Activity.Phase.RUN and b.idle(), "the first under its own card that holds it: the ✕ is the second's (%d, %d)" % [a.phase, b.phase])
	hud.press(0)
	a.finish()
	var alone := _probe(hud, "alone")
	alone.meet()
	hud.abort_pressed.emit()
	_expect(alone.idle(), "an activity that never joined the director hears the ✕ itself")
	alone.free()


# --- the real HUD (TD-16) --------------------------------------------------------------------------

## A save made on the result card restores exactly one note after the HUD is free.
func _napkin_reload() -> void:
	var save := Fakes.Wallet.new()
	var reboot := Fakes.Wallet.new()
	var story := StoryQuests.new()
	story.wallet = save
	story.mark_result("padel", false)
	reboot.intro = save.intro.duplicate(true)
	_expect(StoryArc.napkin_due(reboot.intro) == "padel" and reboot.intro.get(StoryArc.NAPKIN_PENDING + "padel") is int,
			"CH-08 a banked result saves the pending napkin note")
	var hud := _hud()
	var d := Activities.new()
	d.wallet = reboot
	hud.show_card("WYNIK", "", PackedStringArray(["OK"]), Color.WHITE)
	var restore := Callable(d, "restore_napkin")
	if restore.is_valid():
		restore.call(hud)
	_expect(hud.notes.is_empty(), "CH-08 the note waits while a card is up")
	hud.hide_card()
	if restore.is_valid():
		restore.call(hud)
		restore.call(hud)
	_expect(hud.notes.size() == 1 and StoryArc.napkin_due(reboot.intro) == "", "CH-08 the saved note is shown once when the HUD is free")
	var next := Activities.new()
	save.intro = reboot.intro.duplicate(true)
	next.wallet = save
	var again := Callable(next, "restore_napkin")
	if again.is_valid():
		again.call(hud)
	_expect(hud.notes.size() == 1, "CH-08 the next launch does not repeat the note")
	story.free()
	save.free()
	reboot.free()


## Moving defers the real HUD's long note. Admission on the next launch still is not display.
func _napkin_deferred_reload() -> void:
	var save := Fakes.Wallet.new()
	StoryArc.defer_napkin(save.intro, "padel")
	var director := Activities.new()
	director.wallet = save
	var hud := Hud.new()
	root.add_child(hud)
	hud.set_process(false)
	hud._kmh = 60.0
	director.restore_napkin(hud)
	_expect(hud._note_item.is_empty() and hud.messages.queued("note") > 0 and StoryArc.napkin_due(save.intro) == "padel",
			"CH-08 moving defers the note and keeps the saved debt")
	hud.free()
	var reboot := Fakes.Wallet.new()
	reboot.intro = save.intro.duplicate(true)
	director = Activities.new()
	director.wallet = reboot
	hud = Hud.new()
	root.add_child(hud)
	hud.set_process(false)
	hud._messages_tick(2.1)
	director.restore_napkin(hud)
	director.restore_napkin(hud)
	_expect(not hud._note_item.is_empty() and StoryArc.napkin_due(reboot.intro) == "padel",
			"CH-08 a reloaded note stays owed until the HUD reports display")
	hud._layout()
	hud._process(0.1)
	_expect(StoryArc.napkin_due(reboot.intro) == "" and reboot.saves == 1,
			"CH-08 displaying the reloaded note acknowledges it once")
	hud.messages.complete(hud._note_item)
	director.restore_napkin(hud)
	_expect(hud._note_item.is_empty(), "CH-08 an acknowledged note is never shown again")
	hud.free()
	reboot.free()
	save.free()


## The friends' napkin lines (story plan v3): a chapter's first finish (silver or gold) brings one note in
## its friend's hand and a `qnap_` mark; a replay, a gold after a silver, a run with no result, a drop,
## a plain job and the opening bring none.
func _napkin_lines() -> void:
	var hud := _hud()
	var d := Activities.new()
	var save := Fakes.Wallet.new()
	d.wallet = save
	var a := _probe(hud, "napkin")
	d.add(a)
	a.invites["padel"] = ["Padel", "Padel"]
	var before := hud.notes.size()
	a.start()
	a.drop(true)
	_expect(hud.notes.size() == before and save.intro.is_empty(), "a dropped chapter writes no napkin line")
	a.start()
	a.result = Activity.Result.NONE
	a.finish()
	_expect(hud.notes.size() == before, "a chapter run with no result writes no napkin line")
	a.start()
	a.finish()
	var line: Array = StoryArc.napkin("padel")
	_expect(hud.notes.size() == before + 1 and save.intro.has(StoryArc.NAPKIN_KEY + "padel") and save.saves > 0,
			"padel's first finish: one napkin note, marked and saved (%s)" % [hud.notes.slice(before)])
	_expect(hud.notes.size() > before and hud.notes[-1].begins_with("Kuba") and hud.notes[-1].ends_with("3. " + str(line[0])),
			"the note is in Kuba's hand, line 3 of the napkin (padel is chapter 3 since 2026-12-10): '%s'" % [hud.notes[-1] if hud.notes.size() > before else ""])
	a.start()
	a.result = Activity.Result.GOLD
	a.finish()
	_expect(hud.notes.size() == before + 1, "a gold replay: no second line")
	a.invites.clear()
	a.invites["tajny"] = ["Tajny", "Tajny"]
	a.start()
	a.finish()
	_expect(hud.notes.size() == before + 1 and not save.intro.has(StoryArc.NAPKIN_KEY + "tajny"),
			"the opening: Kebabulo writes his own line at the hand-over, no note here")
	a.invites.clear()
	a.start()
	a.finish()
	_expect(hud.notes.size() == before + 1 and d.inbox().is_empty() and not save.keep.has(StoryArc.MISSED_KEY),
			"a plain job writes no napkin line, inbox entry or saved story miss")
	for id: String in StoryArc.ids():
		_expect((StoryArc.napkin(id) as Array).size() == 2 and str(StoryArc.napkin(id)[1]) != "", "%s has its napkin line in both languages" % id)
	save.free()


## TD-3's rules on a real director (F 2026-11-15: variety on, a quiet time after a finish, the rescue
## call's card holds the other offers, the bench and a boat ride hold the calls by the same rule).
func _pacer_rules() -> void:
	var hud := _hud()
	var d := Activities.new()
	# main.gd's `world_free` holds every activity while the message director's call gate is shut or a
	# card is up (`_free_block`).
	d.world_free = func() -> bool: return hud.call_ok() and not hud.card_showing()
	var ends := [0]
	d.finished = func() -> void: ends[0] += 1
	var a := _probe(hud, "first")
	var b := _probe(hud, "second")
	a.first_call = 10.0
	b.first_call = 1000.0
	a._next_call = 10.0
	b._next_call = 1000.0
	d.add(a)
	d.add(b)
	_hour = 12.0
	_fly = false
	_both(a, b, 11.0)
	_expect(a.phase == Activity.Phase.RING and b.idle(), "variety: the first rings by its clock")
	a.call_cool = 5.0
	hud.press(1)
	_expect(a.idle() and ends[0] == 0, "a call turned down is no finish: no quiet time")
	# The second's call comes due while the gate is shut: it waits; the first's comes due too.
	b._next_call = b._session
	hud.calls_ok = false
	_both(a, b, 6.0)
	_expect(a.idle() and b.idle() and b.call_waits() and a.call_waits(), "variety: both calls due, the gate shut: both wait")
	_expect(not d.my_turn(a) and d.my_turn(b), "variety: the one that rang last lets the other go first")
	hud.calls_ok = true
	_both(a, b, 1.0)
	_expect(b.phase == Activity.Phase.RING and a.idle(), "variety: the gate opens, the other rings first, not the one that rang last")
	hud.press(1)
	_both(a, b, 1.0)
	_expect(a.phase == Activity.Phase.RING, "variety: then the first rings again")
	hud.press(1)
	# PT-68: two story chapters' calls both wait: the earlier chapter rings first, whoever rang last.
	a.invites = {"boat": ["Szprotka", "Szprotka"]}
	b.invites = {"padel": ["Padel", "Padel"]}
	a._waited = a._session
	b._waited = b._session
	_expect(a.call_waits() and b.call_waits(), "chapters: both calls wait")
	_expect(not d.my_turn(a) and d.my_turn(b), "chapters: chapter 2 (padel) before chapter 6 (boat)")
	var last_was: Activity = d._last
	d._last = b
	_expect(d.my_turn(b) and not d.my_turn(a), "chapters: the earlier chapter goes first even when its phone rang last")
	d._last = last_was
	# F 2026-12-03: a chapter cut short by a closed app ("Dokończymy?") rings before a call that is not
	# one, even a call of an earlier chapter, and even when its phone rang last.
	a.story_cut = func(id: String) -> bool: return id == "boat"
	_expect(a.cut_short() and not b.cut_short(), "cut short: only the boat chapter's run was cut off")
	_expect(d.my_turn(a) and not d.my_turn(b), "cut short: the call back to a cut-off chapter goes before the others")
	d._last = a
	_expect(d.my_turn(a) and not d.my_turn(b), "cut short: first even when its phone rang last")
	d._last = last_was
	a.story_cut = Callable()
	# F 2026-12-03: a story chapter just ended and its next chapter's friend has not called yet
	# (story_quests.gd `owes`): nobody rings by their own clock, chapter or not.
	var owed := [true]
	d.story_owed = func() -> bool: return owed[0]
	_expect(not d.my_turn(a) and not d.my_turn(b), "owed: the next chapter's friend first, nobody else rings by their own clock")
	owed[0] = false
	_expect(d.my_turn(b), "owed: once that friend has called, the order is as before")
	# and the hold lets a "Dokończymy?" call back through.
	owed[0] = true
	a.story_cut = func(id: String) -> bool: return id == "boat"
	_expect(d.my_turn(a) and not d.my_turn(b), "owed: a cut-short chapter's call back still rings, the others wait")
	a.story_cut = Callable()
	owed[0] = false
	d.story_owed = Callable()
	a.invites = {}
	b.invites = {}
	a._waited = -INF
	b._waited = -INF
	# A call the player asks for (a list, a test flag) does not wait for another's turn.
	b._next_call = b._session
	hud.calls_ok = false
	_both(a, b, 1.0)
	_expect(b.call_waits() and not d.my_turn(a), "the second waits again behind the shut gate")
	_expect(a.ring(), "a call asked for rings at once, whoever waits")
	hud.press(1)
	# A wait nobody refreshes (out of its hours, in the air) holds nobody after WAIT_FRESH.
	b.hours = Vector2(0.0, 1.0)
	hud.calls_ok = true
	_both(a, b, Activity.WAIT_FRESH + 0.5)
	_expect(not b.call_waits() and d.my_turn(a), "a stale wait holds nobody")
	b.hours = Vector2(8.0, 20.0)
	# The rescue line's card (Fakes.Calls: `pill_call`) holds every other activity as its run does.
	var calls := Fakes.Calls.new()
	calls.hud = hud
	root.add_child(calls)
	d.add(calls)
	calls.put(Activity.Phase.RING)
	_expect(not d.may_start(a) and not d.may_start(b), "the rescue call ringing in the call card holds every other activity (one offer slot)")
	calls.put(Activity.Phase.OFFER)
	_expect(not d.may_start(a) and not d.may_start(b), "the rescue call's card is up: no other activity may start")
	calls.put(Activity.Phase.RUN)
	_expect(not d.may_start(a), "its result card (a run with no target): the same")
	calls.put(Activity.Phase.IDLE)
	_expect(d.may_start(a), "the line idle: the others may start")
	# main.gd's own holds, by name, with an activity's values.
	var closed: int = calls.closed
	d.hold_calls("bench", Activity.RescueCalls.HOLD)
	_expect(calls._held() and calls.closed == closed, "the bench holds the rescue calls and puts nothing off (HOLD)")
	d.hold_calls("boat", Activity.RescueCalls.RESTART)
	_expect(calls._held() and calls.closed == closed + 1, "a boat ride puts the call off as it begins (RESTART)")
	d.hold_calls("boat", Activity.RescueCalls.RESTART)
	_expect(calls.closed == closed + 1, "a hold already on stays as it is")
	d.release_calls("bench")
	_expect(calls._held(), "the bench over, the boat still holds the calls")
	d.release_calls("boat")
	_expect(not calls._held() and calls.closed == closed + 2, "the boat ride over: the calls free, counted from NEXT_CALL again (RESTART)")
	d.release_calls("boat")
	_expect(calls.closed == closed + 2, "a hold that is not on ends nothing")
	# A run's start and end: a RESTART run puts the calls off at both, a HOLD run never; its end starts
	# the quiet time.
	a.rescue_calls = Activity.RescueCalls.RESTART
	a.start()
	_expect(calls._held() and calls.closed == closed + 3, "a RESTART run puts the call off as it starts")
	a.finish()
	_expect(not calls._held() and calls.closed == closed + 4 and ends[0] == 1, "...and as it ends, and its end starts the quiet time")
	b.rescue_calls = Activity.RescueCalls.HOLD
	b.start()
	b.drop(true)
	_expect(calls.closed == closed + 4 and ends[0] == 2, "a HOLD run puts nothing off; dropped, it is a finish too")
	calls.free()


## The one offer slot (F 2026-12-10, "reduce all these mechanics to one").
class OpeningProbe extends Activity:
	var pending := true

	func holds_opening() -> bool:
		return pending


## All unsolicited sources share opening admission, including roadside work and Dispatch 112.
func _opening_admission() -> void:
	var d := Activities.new()
	var w := Wallet.new()
	w.persistent = false
	w.intro[StoryArc.OPENING_RULES] = 1
	d.wallet = w
	var k := OpeningProbe.new()
	var side := Activity.new()
	var rescue := Activity.new()
	rescue.pill_call = true
	d.opening_caller = k
	for a: Activity in [side, rescue, k]:
		d.add(a)
	_expect(d.my_turn(k) and not d.my_turn(side) and d.outranked(side) and not d.my_turn(rescue),
			"simultaneous automatic sources give Kebabulo the slot")
	_expect(d.may_start(side), "a deliberate side activity still uses the ordinary start gate")
	d.foreground_tick(Activities.RESCUE_FOREGROUND)
	_expect(not d.automatic_admitted(rescue) and not d.opening_settled(), "ten minutes cannot substitute for chapter settlement")
	k.pending = false
	w.intro[StoryArc.TAJNY_KEY] = StoryArc.TAJNY_DONE
	_expect(d.opening_settled() and d.automatic_admitted(rescue), "settlement with ten foreground minutes releases the rescue clock")
	var reloaded := Activities.new()
	reloaded.wallet = w
	w.keep_progress(Activities.FOREGROUND_KEY, int(Activities.RESCUE_FOREGROUND) - 1)
	_expect(reloaded.opening_settled() and not reloaded.automatic_admitted(rescue), "voluntary dispatch opens before the automatic clock")
	reloaded.foreground_tick(1.0)
	_expect(reloaded.automatic_admitted(rescue), "a restarted clock counts from its saved remaining foreground time")
	k.free()
	side.free()
	rescue.free()
	w.free()


## F 2026-12-26 ("why offer some rescue when we have missions with cows"): 112's turn goes to a friend's
## fuller mission not played yet (`better_first`), which rings in the air too when it is flown.
func _better_first(d: Activities, a: Activity, r: Activity) -> void:
	var was := [a.invites, a.flown, a.early_call, a.first_call, a._next_call, a._session, a._waited, a.story_closed, _fly]
	a.invites = {"cow": ["Krowa", "The cow"]}
	a.flown = true
	a.early_call = true
	a.first_call = 500.0
	a._next_call = 500.0
	a._session = 60.0
	a._waited = -INF
	a.story_closed = func(_id: String) -> bool: return true
	_expect(not r.better_first.call() and a._next_call == 500.0, "better first: a mission already played leaves 112 its turn")
	a.story_closed = func(_id: String) -> bool: return false
	_hour = 3.0
	a.hours = Vector2(8.0, 18.0)
	_expect(not r.better_first.call(), "better first: one closed at this hour leaves 112 its turn")
	_hour = 12.0
	a.hours = Vector2(0.0, 24.0)
	a.invites = {"kebab": ["Kebab", "Kebab"]}
	_expect(not r.better_first.call(), "better first: a plainer mission leaves 112 its turn")
	a.invites = {"cow": ["Krowa", "The cow"]}
	var free := a.free_now
	a.free_now = func() -> bool: return false
	_expect(not r.better_first.call() and not a.came_forward, "better first: a busy moment leaves 112 its turn")
	a.free_now = func() -> bool: return a.came_forward and bool(free.call())  # main.gd `_ev_free` under the guide
	_expect(r.better_first.call() and not r.better_first.call(), "better first: the cow takes 112's turn, once, also while the guide spaces new friends")
	_fly = true
	a.flown = false
	_run(a, 1.1)
	_expect(a.idle(), "in the air a driver's call waits for the ground")
	a.flown = true
	_run(a, 1.1)
	_expect(a.phase == Activity.Phase.RING and not a.came_forward, "in the air a flown mission's friend rings")
	a.free_now = free
	_fly = false
	a.hud.press(1)
	_expect(a.idle() and not r.better_first.call(), "better first: turned down, she waits her own time and 112 may ring")
	# A second great mission, ready to come early, does not take 112's turn right after the first one's.
	var mine := a.came_forward
	a.came_forward = true
	d._last = null
	_expect(not r.better_first.call(), "better first: one friend already waits to ring, no other comes forward")
	a.came_forward = mine
	a._next_call = a.first_call
	d._last = a
	_expect(not r.better_first.call() and a._next_call == a.first_call, "better first: a great mission rang last, so 112 is not put off again")
	d._last = null
	_expect(bool(r.better_first.call()) and a.meet() and not a.came_forward,
			"better first: starting the mission in person clears its early call")
	a.finish()
	d._last = r
	a.invites = was[0]
	a.flown = was[1]
	a.early_call = was[2]
	a.first_call = was[3]
	a._next_call = was[4]
	a._session = was[5]
	a._waited = was[6]
	a.story_closed = was[7]
	_fly = was[8]
	d._last = null


func _offer_slot() -> void:
	var hud := _hud()
	var d := Activities.new()
	var clock := [1000.0]
	d.now = func() -> float: return clock[0]
	var a := _probe(hud, "friend")
	var b := _probe(hud, "job")
	b.is_job = true
	var c := TwoLines.new()
	c.tag = "story"
	c.hud = hud
	c.map = _map
	c.vehicle = func() -> Array: return [_pos, _kmh, _fly, 0.0]
	c.clock = func() -> float: return _hour
	root.add_child(c)
	c.setup(_world)
	c.set_process(false)
	c.invites = {"padel": ["Padel", "Padel"], "deski": ["Deski", "Deski"]}
	var r := Fakes.Calls.new()
	r.hud = hud
	root.add_child(r)
	var free_world := [true]
	d.add(a)
	d.add(b, func() -> bool: return free_world[0])  # its own test for the world, as the EV tow's
	var ride := Rides.new()
	ride.hud = hud
	ride.offer_busy = false
	ride._beacon = Node3D.new()
	_world.add_child(ride._beacon)
	d.add(ride)
	d.add(c)
	d.add(r)
	# Kinds.
	_expect(a.offer_kind() == OfferSlot.Kind.FRIEND, "slot: a friend's call is FRIEND")
	_expect(b.offer_kind() == OfferSlot.Kind.REQUEST, "slot: a side job's is REQUEST")
	_expect(r.offer_kind() == OfferSlot.Kind.RESCUE, "slot: the rescue line's is RESCUE")
	_expect(c.offer_kind() == OfferSlot.Kind.FRIEND, "slot: a call that does not say its chapter yet is FRIEND")
	c.kind = "padel"
	_expect(c.offer_kind() == OfferSlot.Kind.STORY, "slot: a call that invites to a chapter is STORY")
	# The order when several are due: story, friend, rescue, request; the lower kind waits.
	a._waited = a._session
	b._waited = b._session
	_expect(d.my_turn(a) and not d.my_turn(b), "slot: a friend's call before a side job's request")
	d._last = a
	_expect(d.my_turn(a) and not d.my_turn(b), "slot: ...even when the friend's phone rang last")
	c._waited = c._session
	d._last = c
	_expect(d.my_turn(c) and not d.my_turn(a), "slot: a story chapter's call before a friend's, even when it rang last")
	# A roadside offer (a rival's challenge, a trend fare) gives way to a waiting call of a kind before its own.
	_expect(d.outranked(b) and not d.outranked(c), "slot: a waiting friend's or chapter's call outranks a request from the road, not a chapter's call")
	_expect(b.outranked.call(-1), "slot: the director wires `outranked` into every activity")
	hud.far = true
	_expect(not d.outranked(b), "slot: a call held for minutes by the gap after a no keeps the rides away too")
	a.resume_due = true
	_expect(d.outranked(b), "slot: a cut mission's call back gives way to a ride")
	a.resume_due = false
	hud.far = false
	a._waited = -INF
	b._waited = -INF
	c._waited = -INF
	c.kind = ""
	d._last = null
	_expect(not d.outranked(b), "slot: nothing waits, nothing outranks the road")
	_better_first(d, a, r)
	# One offer in the slot: a call ringing holds every other activity, its own world test or not.
	_expect(d.may_start(b) and d.passive_admitted(), "slot: nothing up, the job and passive scoring may start")
	b.offer_busy = false
	b.phase = Activity.Phase.OFFER
	_expect(not d.passive_admitted(), "a roadside request suppresses passive scoring")
	b.phase = Activity.Phase.IDLE
	b.offer_busy = true
	a.ring()
	_expect(not d.may_start(b) and not d.may_start(c), "slot: a call rings: nobody else starts or phones")
	_expect(d.may_start(a), "slot: the call that rings is not held by itself")
	hud.press(1)
	_expect(a.idle() and d.may_start(b), "slot: the call turned down, the slot is free")
	r.put(Activity.Phase.RING)
	_expect(not d.may_start(b) and not d.may_start(a), "slot: the rescue line's call rings in the slot too: it holds the others")
	r.put(Activity.Phase.IDLE)
	# The inbox: a call that rang out stays there INBOX_LIFE s; one turned down does not.
	_expect(d.inbox().is_empty(), "inbox: empty at first (the turned-down call is not in it)")
	var counts: Array = []
	d.inbox_changed.connect(func(n: int) -> void: counts.append(n))
	a.ring()
	_run(a, a.card_life + 1.0)
	_expect(a.idle() and d.inbox().size() == 1 and str(d.inbox()[0]["tag"]) == "friend", "inbox: the call that rang out is in it")
	_expect(str(d.inbox()[0]["who"]) == "Próba", "inbox: with the caller's name")
	clock[0] += OfferSlot.INBOX_LIFE - 1.0
	_expect(d.inbox().size() == 1, "inbox: still there just before INBOX_LIFE")
	_expect(counts == [1], "inbox: CO TERAZ?'s badge hears the count when it grows: %s" % [counts])
	_expect(d.take_from_inbox("friend") and a.phase == Activity.Phase.RING and d.inbox().is_empty(),
			"inbox: taken from the inbox, the call rings at once and leaves it")
	_run(a, a.card_life + 1.0)
	_expect(d.inbox().size() == 1, "inbox: rang out again, back in it once")
	clock[0] += OfferSlot.INBOX_LIFE + 1.0
	_expect(d.callback_from_inbox("friend") == Activities.Callback.EXPIRED and d.inbox().is_empty(),
			"inbox: the expired callback is distinct from a temporarily blocked one")
	_expect(counts.back() == 0, "inbox: the badge hears it go when it expires: %s" % [counts])
	_expect(FileAccess.get_file_as_string("res://scripts/main.gd").contains("activities.inbox()  # an expired missed call"),
			"inbox: main.gd no longer reads the inbox on its 4 Hz tick (an expired call's badge stays up)")
	b.ring()
	_run(b, b.card_life + 1.0)
	_expect(d.inbox().size() == 1, "inbox: the job's call that rang out")
	b.start()
	_expect(d.inbox().is_empty(), "inbox: the job started, its entry goes")
	b.finish()
	var box: Array = []
	for i in OfferSlot.INBOX_MAX + 2:
		box = OfferSlot.inbox_add(box, {"tag": "t%d" % i}, 0.0)
	box = OfferSlot.inbox_add(box, {"tag": "t%d" % (OfferSlot.INBOX_MAX + 1)}, 1.0)
	_expect(box.size() == OfferSlot.INBOX_MAX and str(box[-1]["tag"]) == "t%d" % (OfferSlot.INBOX_MAX + 1) and float(box[-1]["at"]) == 1.0,
			"inbox: at most INBOX_MAX, duplicate invitations replaced, the newest last")
	# Codex review 2026-12-10: a call the player rings over another (QUESTS' CALL) sets the ringing one
	# aside without a miss; a ringing call holds every other's turn, the rescue line's too (it flies, so
	# it does not ask `free_now`); an inbox entry rings again only for the chapter it rang for.
	clock[0] += OfferSlot.INBOX_LIFE + 1.0
	a.ring()
	_expect(not d.my_turn(r) and not d.my_turn(b), "slot: a ringing call holds the others' turn, the rescue line's too")
	c.ring()
	_expect(a.idle() and c.phase == Activity.Phase.RING, "slot: a call rung over a ringing one sets that one aside")
	_expect(d.inbox().is_empty(), "inbox: a displaced call cannot become a miss")
	hud.press(1)
	clock[0] += OfferSlot.INBOX_LIFE + 1.0
	c.kind = "padel"
	c.ring()
	_run(c, c.card_life + 1.0)
	_expect(d.inbox().size() == 1 and str(d.inbox()[0]["story"]) == "padel", "inbox: keeps the chapter the call rang for")
	c.kind = "deski"
	_expect(not d.take_from_inbox("story") and c.idle() and d.inbox().is_empty(),
			"inbox: the activity now invites to another chapter: no ring, the stale entry goes")
	# Codex review of PR 5: an activity that clears its chapter when the ring ends (rave.gd's `kind`)
	# is called back for the chapter it rang for, not dropped.
	c.kind = "padel"
	c.ring()
	_run(c, c.card_life + 1.0)
	c.kind = ""
	_expect(d.take_from_inbox("story") and c.phase == Activity.Phase.RING and c.kind == "padel" and d.inbox().is_empty(),
			"inbox: called back for the chapter it rang for (kind %s)" % c.kind)
	hud.press(1)
	# The activity clears its selection on timeout. A callback uses the missed invitation.
	var crawl := preload("res://scripts/bar_crawl.gd").new()
	crawl.hud = hud
	crawl.groups = [{"id": "ola", "name": ["Ola", "Ola"]}, {"id": "michal", "name": ["Michał", "Michał"]}]
	crawl.routes = [{"id": "west"}, {"id": "east"}]
	d.add(crawl)
	crawl.force_group = "ola"
	crawl.force_route = "west"
	crawl.ring()
	_run(crawl, crawl.card_life + 1.0)
	crawl.force_group = "michal"
	crawl.force_route = "east"
	free_world[0] = false
	d.world_free = func() -> bool: return free_world[0]
	_expect(d.callback_from_inbox("crawl") == Activities.Callback.BLOCKED and d.inbox().size() == 1,
			"PH-08: a blocked callback keeps its live inbox entry")
	free_world[0] = true
	_expect(crawl.idle() and d.take_from_inbox("crawl"), "B04: a missed crawl can be called back")
	_expect(crawl.group == 0 and crawl.route == 0 and crawl._call_card().who == "Ola|Ola",
			"B04: callback keeps the original group and route when the next call would pick differently")
	hud.press(1)

	# Łuber joins before the story caller. Its roadside offer can give way to a quest call.
	var buttons := PackedStringArray(Activity.OFFER_BUTTONS)
	hud.show_side_card("ŁUBER", "Ride request", buttons, Color.WHITE)
	hud.own_card(ride)
	ride.phase = Activity.Phase.OFFER
	c.kind = "padel"
	c.ring()
	_expect(ride.idle() and not d.offering(c) and hud.card_is(c), "slot: a story ring withdraws the displaced Łuber offer")
	_expect(d.primary() and c.phase == Activity.Phase.OFFER and ride.idle(), "slot: pad A answers the story, even with Łuber asked first")
	hud.press(1)
	# One answer to every offer (the one offer model, F 2026-12-10): no activity of the kit gives its own
	# offer buttons; Kebabulo's opening card is the guide's (tajny_klient.gd, the first-minutes thread's).
	# Every script whose base chain reaches the kit counts (drift_event.gd extends another activity;
	# Codex review of PR 6), and no offer names buttons at all (the kit's `_offer` gives the one answer).
	# Mirek's invitation (mirek_call.gd) is no job to take: SHOW ME opens a screen, LATER leaves it.
	var kit_n := 0
	for f: String in DirAccess.get_files_at("res://scripts"):
		if not f.ends_with(".gd") or f in ["tajny_klient.gd", "mirek_call.gd"]:
			continue
		var scr: Script = load("res://scripts/" + f)
		var base := scr
		while base != null and base.resource_path != "res://scripts/activity.gd":
			base = base.get_base_script()
		if base == null or scr == base:
			continue
		kit_n += 1
		for line: String in FileAccess.get_file_as_string("res://scripts/" + f).split("\n"):
			_expect(not line.contains("\"buttons\":"), "one answer: %s gives its own offer buttons (%s)" % [f, line.strip_edges().left(80)])
	_expect(kit_n >= 19, "one answer: the scan found %d activities of the kit" % kit_n)
	# The arrow follows the run that is on (F 2026-12-10: the job said 68 m, the arrow led 1066 m away).
	a.set_target(Vector2(-500.0, 900.0))
	b.start()
	_expect(d.targeted() == b, "arrow: the run that is on leads, not the first activity with a target")
	b.finish()
	a.clear_target()
	for n: Node in [a, b, c, r, ride, crawl]:
		n.free()


## Steps two activities in turn, `seconds` long.
func _both(a: Node, b: Node, seconds: float) -> void:
	var t := 0.0
	while t < seconds:
		a._process(STEP)
		b._process(STEP)
		t += STEP


func _tap(hud: CanvasLayer, index: int) -> bool:
	var holder: Node = hud._call_buttons if hud.call_showing() else hud._card_buttons
	var b := holder.find_child("button%d" % index, true, false) as Button
	if b == null:
		return false
	b.pressed.emit()
	return true


## Kebabulo's chapter in a fixture without streets: the drive to Kemal's needs no kerb there.
class TajnyNoCity extends "res://scripts/tajny_klient.gd":
	func _to_shop() -> void:
		stage = Stage.TO_SHOP


## A competing ring closes Kebabulo's offer and leaves his chapter available in STORY.
func _displaced_offer() -> void:
	var hud := _hud()
	var d := Activities.new()
	var other := _probe(hud, "other")
	var tajny := TajnyNoCity.new()
	tajny.hud = hud
	tajny.dialogue_node = Dialogue.new()
	root.add_child(tajny.dialogue_node)
	tajny.wallet = Wallet.new()
	tajny.wallet.persistent = false
	tajny.add_child(tajny.wallet)
	d.wallet = tajny.wallet
	tajny._beacon = Node3D.new()
	tajny.add_child(tajny._beacon)
	tajny.active = true
	var decisions: Array[String] = []
	tajny.attempt.connect(func(event: String, data: Dictionary) -> void:
		if event == "offer":
			decisions.append(data["decision"]))
	d.add(tajny)
	d.add(other)
	tajny.ring()
	tajny.open_offer_now()
	_expect(tajny.phase == Activity.Phase.OFFER and hud.card_is(tajny), "slot: Kebabulo's offer is up")
	other.ring()
	_expect(tajny.idle() and hud.card_is(other), "slot: the new ring takes over Kebabulo's offer")
	_expect(tajny.declines == 0 and hud.toasts.is_empty(), "slot: Kebabulo's displaced offer spends no decline and shows no toast")
	_expect(not decisions.is_empty() and decisions.back() == "displaced" and not decisions.has("refused"),
			"slot: the offer decision records displacement")
	_expect(Tajny.calls_stopped(tajny.wallet.intro), "slot: Kebabulo's ordinary unseen call cannot repeat after displacement")
	hud.press(1)
	var stories := Stories.new()
	stories.wallet = tajny.wallet
	stories.bind_opening(tajny.call_now)
	var row := stories.phone_story([], d.inbox())
	_expect(row.action == "callback" and row.text == StoryArc.hook(StoryArc.TAJNY_KEY, "sms") and not row.missed,
			"slot: the displaced offer leaves Kebabulo's callable SMS in STORY")
	var ringing := stories.callback(StoryArc.TAJNY_KEY) and tajny.phase == Activity.Phase.RING and hud.card_is(tajny)
	_expect(ringing, "slot: calling from STORY shows Kebabulo's ring card")
	if ringing:
		hud.press(0)
	_expect(ringing and tajny.phase == Activity.Phase.RUN and tajny.wallet.zl == Tajny.ADVANCE and not hud.card_is(tajny), "slot: one press on his invite takes the chapter, no second card")
	stories.free()
	tajny.dialogue_node.free()
	tajny.free()
	other.free()
	hud.free()


## The live and restored versions of one miss share a badge without evicting an unrelated friend.
func _story_miss_dedupe() -> void:
	var w := Wallet.new()
	w.persistent = false
	w.keep_set(StoryArc.MISSED_KEY, {"id": "tajny", "at": 1000.0})
	var d := Activities.new()
	d.wallet = w
	d.now = func() -> float: return 10.0
	d.wall_now = func() -> float: return 1010.0
	d.restore_story_miss()
	var a := Activity.new()
	var tajny := Tajny.new()
	tajny.tag = "tajny klient"
	tajny.dialogue_node = Dialogue.new()
	root.add_child(tajny.dialogue_node)
	for n in 4:
		a.tag = "friend %d" % n
		d._answered(a, "rang_out", 20.0 if n == 0 else 0.0)
	d._answered(tajny, "rang_out")
	var inbox := d.inbox()
	var friends := inbox.filter(func(e: Dictionary) -> bool: return str(e.tag).begins_with("friend"))
	var misses := inbox.filter(func(e: Dictionary) -> bool: return e.story == "tajny")
	_expect(inbox.size() == 5 and friends.size() == 4 and misses.size() == 1 and misses[0].tag == tajny.tag,
			"inbox: live Kebabulo miss replaces the restored badge before eviction")
	tajny.dialogue_node.free()
	tajny.free()
	a.free()
	w.free()


class ChapterProbe extends Probe:
	func _invite_id() -> String:
		return "tesla"


## Review 2026-12-21, OP21-C1: a shown ring is a chapter's only automatic call, so a chase that cuts
## the next chapter's ring leaves a missed call to ring back. An answered call, or one the player
## placed, is no miss (review 2026-12-22).
func _chase_keeps_chapter_call() -> void:
	for how: String in ["ring", "answered", "placed"]:
		var answered := how == "answered"
		var hud := _hud()
		var w := Wallet.new()
		w.persistent = false
		root.add_child(w)
		w.intro[StoryArc.OPENING_RULES] = 1
		w.intro["qdone_tajny"] = 1
		var d := Activities.new()
		d.wallet = w
		var a := ChapterProbe.new()
		a.tag = "chapter"
		a.hud = hud
		a.map = _map
		a.wallet = w
		a.vehicle = func() -> Array: return [Vector3.ZERO, 0.0, false, 0.0]
		a.clock = func() -> float: return 12.0
		root.add_child(a)
		a.setup(_world)
		a.set_process(false)
		d.add(a)
		if how == "placed":
			a.call_origin = Activity.CallOrigin.PLAYER
		a.ring()
		if answered:
			hud.press(0)
		_expect(a.phase == (Activity.Phase.OFFER if answered else Activity.Phase.RING), "chase: the chapter's friend is on")
		d.chase_started()
		var missed := d.inbox().map(func(entry: Dictionary) -> String: return str(entry.story))
		_expect(a.idle() and missed == (["tesla"] if how == "ring" else []),
				"chase: only the next chapter's unanswered automatic ring stays as a missed call (%s: %s)" % [how, missed])
		a.free()
		w.free()
		hud.free()


## Phone review 2026-12-20: what the phone offers, the director lets start. A taken order withdraws
## a free-leaving roadside request (PH-01); a chase start clears a ring and an offer without a missed
## call (B02, R21-1629-1), except the next chapter's (`_chase_keeps_chapter_call`); an inbox callback from the air works for a flown caller only (PH-03).
func _phone_review_gates() -> void:
	var hud := _hud()
	var order_on := [false]
	var d := Activities.new(func() -> bool: return order_on[0])
	var req := _probe(hud, "request")
	req.offer_busy = false
	d.add(req)
	req.ring()
	hud.press(0)
	_expect(req.phase == Activity.Phase.OFFER and hud.card_is(req), "gates: the roadside request is up")
	order_on[0] = true
	_run(req, STEP * 2.0)
	_expect(req.idle() and not hud.card_is(req), "gates: a taken food order withdraws a roadside request (PH-01)")
	req.ring()
	hud.press(0)
	_run(req, STEP * 2.0)
	_expect(req.phase == Activity.Phase.OFFER and hud.card_is(req),
			"gates: a card the player asked for over an order they already have stays up")
	req.card_pressed(1)
	order_on[0] = false
	var caller := _probe(hud, "caller")
	d.add(caller)
	caller.ring()
	_expect(caller.phase == Activity.Phase.RING, "gates: a call rings")
	d.chase_started()
	_expect(caller.idle() and not hud.card_is(caller) and d.inbox().is_empty(), "gates: a chase sets the ring aside, no missed call (B02)")
	caller._next_call = 0.0
	caller.ring()
	hud.press(0)
	_expect(caller.phase == Activity.Phase.OFFER, "gates: an answered call's offer is up")
	d.chase_started()
	_expect(caller.idle() and not hud.card_is(caller), "gates: a chase withdraws an offer card, nothing starts under it (B02)")
	_chase_keeps_chapter_call()
	var air := _probe(hud, "flown")
	air.flown = true
	d.add(air)
	d.player_world_block = func(_closing: Activity, air_ok: bool) -> String: return "" if air_ok else "in the air"
	# A run cut short by a closed app waits for no pause between offers, only until the player is free (2027-01-01).
	d.world_free = func() -> bool: return false
	caller.resume_due = true
	_expect(not d.may_start(caller), "gates: a cut run doesn't start while the player isn't free")
	d.player_world_block = func(_closing: Activity, _air_ok: bool) -> String: return ""
	_expect(d.may_start(caller), "gates: a cut run goes on inside the pause between offers")
	caller.resume_due = false
	_expect(not d.may_start(caller), "gates: an offer still waits for the pause between offers")
	d.world_free = func() -> bool: return true
	d.player_world_block = func(_closing: Activity, air_ok: bool) -> String: return "" if air_ok else "in the air"
	d._answered(air, "rang_out")
	d._answered(caller, "rang_out")
	_expect(d.air_callback("flown") and not d.air_callback("caller"), "gates: the inbox knows which caller flies")
	_expect(not d.take_from_inbox("caller"), "gates: a ground caller is not called back from the air (PH-03)")
	_expect(d.take_from_inbox("flown") and air.phase == Activity.Phase.RING, "gates: a flown caller is called back from the air (PH-03)")
	if air.phase == Activity.Phase.RING:
		hud.press(1)
	air.free()
	caller.free()
	req.free()
	hud.free()


## Zuzia's direct offer clears the slot without recording a missed call for dispatch.
func _direct_offer_slot() -> void:
	var hud := _hud()
	var d := Activities.new()
	var rescue := Fakes.Calls.new()
	rescue.hud = hud
	root.add_child(rescue)
	rescue.setup(_world)
	d.add(rescue)
	var trend := TrendJob.new()
	trend.hud = hud
	trend.map = _map
	root.add_child(trend)
	trend.set_process(false)
	trend.setup(_world)
	d.add(trend)
	rescue.ring()
	for stop: Dictionary in CoffeeRun.STOPS:
		if stop["door"] == Vector2.INF:
			trend.places[str(stop["place"])] = Vector2.ZERO
	_expect(trend.kawa_ring() and rescue.idle() and hud.card_is(trend) and trend.phase == Activity.Phase.OFFER,
			"slot: the direct Coffee Run offer sets aside a ringing dispatch call")
	_expect(d.inbox().is_empty(), "inbox: setting dispatch aside leaves the missed-call inbox empty")
	trend.direct_offer.emit()
	_expect(hud.card_is(trend) and trend.phase == Activity.Phase.OFFER, "slot: a direct offer keeps its own card")
	hud.press(1)
	trend.free()
	rescue.free()


func _real_hud() -> void:
	var hud: CanvasLayer = Hud.new()
	root.add_child(hud)
	var a := _probe(hud, "real")
	var heard: Array[int] = []
	hud.card_pressed.connect(func(i: int) -> void: heard.append(i))
	# An unowned card, as every activity outside the kit shows them.
	hud.show_card("CUDZA", "x", PackedStringArray(["OK|OK", "NIE|NO"]), Color.WHITE)
	_expect(hud.card_showing() and not hud.card_is(a), "hud.gd: an unowned card is up and not the activity's")
	_expect(_tap(hud, 1) and heard == [1], "hud.gd: an unowned card's press goes to every listener (%s)" % [heard])
	hud.hide_card()
	_expect(not hud.card_showing(), "hud.gd: hide_card takes the card down")
	# The activity's call, offer and card: to it alone.
	a.ring()
	_expect(hud.call_showing() and hud.card_is(a), "hud.gd: the activity's call is its own")
	_expect(_tap(hud, 0) and a.phase == Activity.Phase.OFFER, "hud.gd: the green button answers the activity's call")
	_expect(hud.card_is(a) and not hud.call_showing(), "hud.gd: the offer is its own")
	_expect(_tap(hud, 0) and a.phase == Activity.Phase.RUN and not hud.card_showing(), "hud.gd: JADĘ starts it")
	a.show_card(["KARTA", "CARD"], ["tekst", "text"], PackedStringArray(["TAK|YES", "NIE|NO"]))
	_expect(_tap(hud, 1) and a.pressed == [1], "hud.gd: the run's card press comes to the activity (%s)" % [a.pressed])
	_expect(heard == [1], "hud.gd: and to nobody else (%s)" % [heard])
	# Somebody else's card over the activity's: the press is theirs; the activity's comes back.
	a.show_card(["KARTA 2", "CARD 2"], ["tekst", "text"], PackedStringArray(["OK|OK"]))
	hud.show_card("CUDZA 2", "x", PackedStringArray(["OK|OK"]), Color.WHITE)
	_expect(not hud.card_is(a), "hud.gd: a new card is nobody's until its maker owns it")
	_expect(_tap(hud, 0) and heard == [1, 0] and a.pressed == [1], "hud.gd: its press is not the activity's")
	hud.hide_card()
	_run(a, 0.2)
	_expect(hud.card_is(a), "hud.gd: the activity's card is back when theirs is gone")
	_expect(_tap(hud, 0) and a.pressed == [1, 0], "hud.gd: and takes its press")
	# A card of the run beside the road, and a call with a face that is not the caller's name.
	a.show_side_card(["BOK", "SIDE"], ["tekst", "text"], PackedStringArray(["TAK|YES", "NIE|NO"]))
	_expect(hud.card_is(a) and hud._card_side and not hud.call_showing(), "hud.gd: show_side_card puts the run's card beside the road, its own")
	_expect(_tap(hud, 1) and a.pressed == [1, 0, 1] and not hud.card_showing(), "hud.gd: and its press comes to the activity (%s)" % [a.pressed])
	a.show_card(["ŚRODEK", "MIDDLE"], ["tekst", "text"], PackedStringArray(["OK|OK"]))
	_expect(hud.card_is(a) and not hud._card_side, "hud.gd: the next show_card is in the middle again")
	a.finish()
	_expect(not hud.card_showing(), "hud.gd: nothing left up")
	a.ring()
	_expect(hud.call_showing() and hud._card_face_letter == "P", "hud.gd: a call's face is the caller's by default (%s)" % hud._card_face_letter)
	_tap(hud, 1)
	a.call_face = "Zenek"
	a.ring()
	_expect(hud.call_showing() and hud.card_is(a) and hud._card_face_letter == "Z", "hud.gd: _call_card's \"face\" is the portrait the call shows (%s)" % hud._card_face_letter)
	_tap(hud, 1)
	_expect(a.idle() and not hud.card_showing(), "hud.gd: declined, nothing left up")


# --- the tours' data -------------------------------------------------------------------------------

func _pair(v: Variant) -> bool:
	return v is Array and v.size() == 2 and v[0] is String and v[1] is String and v[0] != "" and v[1] != ""


func _keys_in(text: String) -> Array[String]:
	var out: Array[String] = []
	var re := RegEx.create_from_string("\\{([a-z_]+)\\}")
	for m in re.search_all(text):
		out.append(m.get_string(1))
	return out


func _tour_data() -> void:
	var ids: Array[String] = []
	for f in DirAccess.get_files_at("res://data"):
		if f.ends_with("_tour.json"):
			ids.append(f.trim_suffix("_tour.json"))
	_expect(ids.has("kino") and ids.has("dekalog"), "data/: the kino and dekalog tours are there (%s)" % [ids])
	var lines: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	for id in ids:
		var d := Tour.load_data(id)
		if d.is_empty():
			_expect(false, "%s_tour.json does not load" % id)
			continue
		var before := _fails.size()
		_tour_shape(id, d, lines)
		if _fails.size() == before:
			_tour_plays(id, d)


## The keys tour.gd reads, in both languages, and nothing it would print as "{key}".
func _tour_shape(id: String, d: Dictionary, lines: Dictionary) -> void:
	var w := "%s_tour.json: " % id
	_expect(str(d.get("id", "")) == id, w + "`id` is the file's name")
	for k: String in ["pay_kind", "speaker", "lines"]:
		_expect(str(d.get(k, "")) != "", w + "`%s` is missing" % k)
	_expect(_pair(d.get("name")), w + "`name` needs Polish and English")
	for k: String in ["colour", "dark"]:
		_expect(Color.html_is_valid(str(d.get(k, ""))), w + "`%s` is not a colour" % k)
	# When it calls lives in the pacing file, under the tour's id (TD-3).
	var pace: Dictionary = Pacer.data().get(id, {})
	var pw := "pacing.json %s: " % id
	var h: Array = pace.get("hours", [])
	_expect(h.size() == 2 and float(h[0]) >= 0.0 and float(h[0]) < float(h[1]) and float(h[1]) <= 24.0, pw + "`hours` are not [from, to] in a day")
	for k: String in ["first_call", "call_cool"]:
		_expect(float(pace.get(k, 0.0)) > 0.0, pw + "`%s` must be more than 0" % k)
	_expect(float(d.get("play_limit", 0.0)) > 0.0, w + "`play_limit` must be more than 0")
	var b: Array = d.get("banter", [])
	_expect(b.size() == 2 and float(b[0]) > 0.0 and float(b[0]) <= float(b[1]), w + "`banter` is not [min, max] seconds")
	_expect(int(d.get("bump_max", 0)) >= 1, w + "`bump_max` must be 1 or more")
	_expect(str(d.get("shots_of", "stops")) in ["stops", "shots"], w + "`shots_of` is \"stops\" or \"shots\"")
	var pay: Dictionary = d.get("pay", {})
	for k: String in ["base", "bump", "shot", "respect", "respect_bump"]:
		_expect(pay.has(k) and int(pay[k]) >= 0, w + "`pay.%s` is missing" % k)
	var c: Dictionary = d.get("call", {})
	_expect(str(c.get("who", "")) != "" and _pair(c.get("about")), w + "`call` needs who and about in two languages")
	var o: Dictionary = d.get("offer", {})
	_expect(_pair(o.get("title")) and _pair(o.get("body")) and str(o.get("face", "")) != "", w + "`offer` needs title, body and face")
	var p: Dictionary = d.get("pickup", {})
	_expect(p.get("at") is Array and p["at"].size() == 2 and str(p.get("name", "")) != "", w + "`pickup` needs at [x, z] and a name")
	for k: String in ["toast", "in", "status"]:
		_expect(_pair(p.get(k)), w + "`pickup.%s` needs Polish and English" % k)
	# Shots.
	var shots: Dictionary = d.get("shots", {})
	for sid: String in shots:
		var s: Dictionary = shots[sid]
		_expect(str(s.get("kind", "")) in Tour.KINDS, w + "shot %s: unknown kind `%s`" % [sid, s.get("kind", "")])
		_expect(float(s.get("need", 0.0)) > 0.0 and _pair(s.get("hint")), w + "shot %s needs `need` and a hint in two languages" % sid)
		if str(s.get("kind", "")) == "tunnel":
			var t: Dictionary = d.get("tunnel", {})
			_expect(t.get("line") is Array and t["line"].size() == 2 and float(t.get("width", 0.0)) > 0.0 and t.has("deep"),
					w + "a tunnel shot needs `tunnel` {line, width, deep}")
	for k: String in Tour.FILLING:
		_expect(k in Tour.KINDS, "tour.gd: FILLING's %s is not in KINDS" % k)
	# Stops.
	var stops: Array = d.get("stops", [])
	_expect(stops.size() >= 2, w + "a tour needs two stops or more")
	var seen := {}
	var bare_leg := false
	var own_lines: Array[String] = []
	for s: Dictionary in stops:
		var sid := str(s.get("id", ""))
		_expect(sid != "" and not seen.has(sid), w + "stop `%s`: the id is missing or used twice" % sid)
		seen[sid] = true
		_expect(s.get("at") is Array and s["at"].size() == 2 and str(s.get("name", "")) != "", w + "stop %s needs at [x, z] and a name" % sid)
		var task := str(s.get("task", ""))
		_expect(task != "" or (_pair(s.get("title")) and _pair(s.get("body"))), w + "stop %s needs a title and a body in two languages" % sid)
		var shot := str(s.get("shot", task))
		if task != "":
			_expect(shots.has(task) and str(shots[task]["kind"]) in Tour.AT_PLACE and s != stops[-1], w + "stop %s: `task` is a shot done at the place, never the last stop's" % sid)
			_expect(_pair(shots.get(task, {}).get("do")), w + "shot %s needs `do`, the few words of the panel" % task)
			for k: String in {"slow": ["out"], "laps": ["round", "ring"]}.get(str(shots.get(task, {}).get("kind", "")), []):
				_expect(s.has(k), w + "stop %s: its task needs `%s`" % [sid, k])
			own_lines.append(str(s.get("near", "hello")))
		for l: Dictionary in s.get("says", []):
			own_lines.append(str(l["tag"]))
		for l: Array in s.get("talk", []):
			if str(l[1]) != "":
				own_lines.append(str(l[1]))
		_expect(shot == "" or shots.has(shot), w + "stop %s: unknown shot `%s`" % [sid, shot])
		bare_leg = bare_leg or shot == ""
	# The question at the last stop.
	if d.has("answers"):
		var answers: Array = d["answers"]
		_expect(answers.size() >= 2 and answers.size() <= 3, w + "`answers`: two or three")
		for a: Dictionary in answers:
			_expect(str(a.get("button", "")).contains("|") and _pair(a.get("reply")), w + "an answer needs a \"PL|EN\" button and a reply in two languages")
	# Words.
	var words: Dictionary = d.get("words", {})
	var needed: Array = WORDS_NEEDED.duplicate()
	if bare_leg:
		needed.append("status_leg")
	for k: String in needed:
		_expect(_pair(words.get(k)), w + "`words.%s` needs Polish and English" % k)
	for k: String in ["drive_on", "end_button"]:
		_expect(str(words.get(k, "")).contains("|"), w + "`words.%s` is a \"PL|EN\" button" % k)
	_expect(words.has("bump_last") == words.has("bump_last_tag"), w + "`words.bump_last` and `bump_last_tag` come together")
	for k: String in words:
		if not WORD_KEYS.has(k) or not words[k] is Array:
			continue
		for text: String in words[k]:
			for key in _keys_in(text):
				_expect(key in WORD_KEYS[k], w + "`words.%s` has {%s}, which the tour does not fill in" % [k, key])
	for key in _keys_in(str(p.get("status", ["", ""])[0]) + str(p.get("status", ["", ""])[1])):
		_expect(key == "name", w + "`pickup.status` has {%s}, which the tour does not fill in" % key)
	if words.has("end") and words["end"] is Array:
		var end := str(words["end"][0]) + str(words["end"][1])
		_expect(not end.contains("{reply}") or d.has("answers"), w + "`words.end` has {reply} but the tour asks no question")
		_expect(not end.contains("{mark}") or (words.has("mark_clean") and words.has("mark_bumped")), w + "`words.end` has {mark} but no mark_clean / mark_bumped")
	# The lines the guest says.
	var group := str(d.get("lines", ""))
	var general := 0
	var tags := {}
	for l: Array in lines.get(group, []):
		if l.size() > 2 and l[2] is Dictionary:
			tags[str(l[2].get("only", ""))] = true
		else:
			general += 1
	_expect(general >= 1, w + "no general lines in dialogue.json `%s` (the banter)" % group)
	var want: Array[String] = ["hello", "bump"]
	want.append_array(own_lines)
	for t: String in d.get("again", []):
		want.append(t + "_again")
	_expect(not d.has("again") or int(pay.get("again", 0)) > 0, w + "`again` needs `pay.again`")
	if words.has("missed_tag"):
		want.append(str(words["missed_tag"]))
	if words.has("bump_last_tag"):
		want.append(str(words["bump_last_tag"]))
	for sid: String in shots:
		want.append("shot_" + sid)
	for t in want:
		_expect(tags.has(t), w + "dialogue.json `%s` has no line for `%s`" % [group, t])


## From the call to the pay with nobody at the wheel: the autopilot presses, the car is put on
## each target. A new tour's data file gets this run without a check of its own.
func _tour_plays(id: String, d: Dictionary) -> void:
	var w := "%s_tour.json: " % id
	var hud := _hud()
	var dlg := Fakes.Dialogue.new()
	var wal := Wallet.new()
	wal.path = SCRATCH_BANK
	var car := Fakes.Car.new()
	for n: Node in [dlg, car]:
		root.add_child(n)
	var t := Tour.new()
	t.configure(d)
	t.hud = hud
	t.dialogue = dlg
	t.wallet = wal
	t.car = car
	t.map = _map
	t.invites[id] = d["name"]
	t.story_finished = func(story: String) -> void:
		if QuestBook.mark_result(wal.intro, story, false):
			wal.save()
	t.autopilot = true
	t.vehicle = func() -> Array: return [_pos, _kmh, false, 0.0]
	root.add_child(t)
	t.setup(_world)
	t.set_process(false)
	_expect(t.tag == id and t.title() == d["name"], w + "the tour takes its tag and name from the data")
	_expect(t.ring() and hud.card.contains(str(d["call"]["who"]).to_upper()), w + "the guest phones (%s)" % hud.card)
	var first := hud.shown
	var not_own := 0
	var steps := 0
	var checked_receipt := false
	while steps < 6000 and not (t.idle() and not t.last_result().is_empty()):
		if t.has_target():
			_pos = t.target_position()
			_kmh = 0.0
		if hud.card != "" and not hud.card_is(t):
			not_own += 1
		t._process(STEP)
		steps += 1
		if not checked_receipt and not t.last_result().is_empty():
			checked_receipt = true
			var back := Wallet.new()
			back.path = SCRATCH_BANK
			back.load_save()
			_expect(t.phase == Activity.Phase.RUN and hud.card_is(t)
					and back.zl == wal.zl and back.respect == wal.respect and QuestBook.is_done(back.intro, id),
					w + "the pay and done mark reload before the receipt closes")
			back.free()
	var cards := hud.shown - first + 1
	_expect(not_own == 0, w + "a card on the way was not the tour's own")
	var stops: Array = d["stops"]
	_expect(t.idle() and not t.last_result().is_empty(), w + "the tour does not reach its end by itself (stage %d, stop %d)" % [t.stage, t.stop])
	if t.last_result().is_empty():
		wal.free()
		return
	# The call, the offer, a card at each stop, and the end card after a question.
	var want_cards := 2 + stops.filter(func(s: Dictionary) -> bool: return not s.has("task")).size() + (1 if d.has("answers") else 0)
	_expect(cards == want_cards, w + "%d cards on the way (want %d)" % [cards, want_cards])
	_expect(wal.jobs == {str(d["pay_kind"]): 1} and wal.write_count() == 1,
			w + "paid and banked together as `%s` (%s)" % [d["pay_kind"], wal.jobs])
	var res: Dictionary = t.last_result()
	var pay: Dictionary = d["pay"]
	_expect(int(res["bumps"]) == 0 and wal.zl == int(pay["base"]) + int(pay["shot"]) * int(res["shots"]),
			w + "a tour with no hit pays the base and each shot (%d zł, %d shots)" % [wal.zl, res["shots"]])
	_expect(wal.respect == int(pay["respect"]), w + "and the whole respect (%d)" % wal.respect)
	_expect(dlg.said.has("%s:hello" % d["lines"]), w + "the guest says hello getting in")
	_expect(not t.has_target() and hud.status == "" and hud.card == "", w + "nothing left up at the end")
	_expect(hud.broadcast == 0, w + "no press went to every listener")
	wal.free()
