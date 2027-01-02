extends RefCounted
## The activity director (tech-debt TD-1): the one place that knows which activity is on.
##
## Before the kit main.gd named every activity in every question: "is the player busy?" had
## three lists and eight variants, and the arrow, the stop assist and the helicopter's refusal
## each walked the activities by name. An activity of the kit (activity.gd) joins here once with
## `add`, and main.gd asks the director:
##   - `busy()`, `current()`, `busy_tag()`: is one on, and which;
##   - `may_start(a)`: nothing of the kit is on, and `world_free` (main.gd's test for everything
##     that is not in the kit yet: a race, a job, a card, the air) agrees, or the activity's own
##     test given to `add` (the EV tow's: it may start from the air). It is each joined
##     activity's `free_now`;
##   - `targeted()`: the one that sends the player somewhere now (the arrow, the stop assist);
##   - `grounded()`: why the helicopter is refused;
##   - `job_on()`: one of the side jobs is on (`is_job`: a kebab, the słoiki, a ride, the round-up,
##     a trend job), which the rest of the game asked jobs.gd by name before it joined;
##   - `primary()`, `secondary()`: the M and K keys (the pad's A and X) go to the activity whose
##     card takes them;
##   - `abort()`: the ✕ (hud.abort_pressed) goes to one activity, the first that takes it
##     (`takes_abort`), where every joined activity heard it and dropped its run before (TD-16's rule
##     for the cards, for the ✕; 2026-11-15: one ✕ ended a tour's run and a rescue at once);
##   - `offering()`: a request card that leaves the player free is up (Łuber's, the trend
##     job's), each joined activity's `request_up`;
##   - `holds_calls(a)`: another activity's run holds the rescue calls (its `rescue_calls`), or one of
##     main.gd's own holds does (`hold_calls`, `release_calls`: the phone bench, a boat ride, with the
##     same values), each joined activity's `calls_held`; `call_on_pill(a)`: the rescue line's call
##     rings (in the call card since the one offer slot), each joined activity's
##     `call_waiting`; `rescue_busy(a)`: the rescue line's card or run is up (the ride app, the
##     deliveries and the trend job ask it, as they asked missions.gd by name before);
##   - `my_turn(a)`: TD-3's variety (F 2026-11-15): the activity whose phone rang last (`on_ring`) does
##     not ring again by its own clock while another's call is due and waits (`call_waits`), each joined
##     activity's `my_turn`;
##   - and it passes on each run's start and end (`on_start`, `on_end`) to every other activity
##     (`other_started`, `other_ended`): the rescue line puts off its call for a job or a race
##     (`calls_put_off`), as each of them did by name before the rescue line joined (TD-1's last
##     activity); a run's end starts the message director's quiet time (`finished`, TD-3).
## At most one activity of the kit is on at a time: the rescue line's card counts as its run does
## (TD-3, F 2026-11-15).
## The one offer slot (offer_slot.gd, F 2026-12-10): a call ringing holds every other activity
## (`_rings_in_slot`), the lower kind of call rings first (`my_turn`), a call that rang out waits in the
## phone's inbox (`inbox`, `take_from_inbox`), and the run that is on leads the arrow (`targeted`).
##
## Not here yet (they come as more activities join, see tech-debt TD-1): a priority table for
## who may interrupt whom, and the context `messages.gd` asks for.

const Activity := preload("res://scripts/activity.gd")
const OfferSlot := preload("res://scripts/offer_slot.gd")
const QuestBook := preload("res://scripts/quest_book.gd")
const StoryArc := preload("res://scripts/story_arc.gd")
const Lang := preload("res://scripts/lang.gd")
const Messages := preload("res://scripts/messages.gd")
const Pacer := preload("res://scripts/pacer.gd")
const Appeal := preload("res://scripts/quest_appeal.gd")

enum Callback { EXPIRED, BLOCKED, RINGING }

const FOREGROUND_KEY := "opening_foreground_s"
static var RESCUE_FOREGROUND: float = Pacer.num("rescue", "opening_foreground")
## The napkin's paper (napkin.gd COLOUR): a friend's line looks like the list it joins.
const NAPKIN_PAPER := Color("#f3e2b8")

## A run of the kit started (play_stats.gd counts it).
signal run_started(a: Activity)
signal race_committed
signal attempt(step: String, facts: Dictionary, a: Activity)
## A run of the kit ended: `how` is the activity's `end_how`, `seconds` its time in the run.
signal run_ended(a: Activity, how: String, seconds: float)
## A ringing call was answered: `choice` "taken", "declined" or "rang_out" (play_stats.gd `call`).
signal call_answered(a: Activity, choice: String)
## The phone's inbox count changed (CO TERAZ?'s badge, phone.gd).
signal inbox_changed(count: int)

## main.gd's test for everything outside the kit; true when nothing there holds the player.
var world_free: Callable = func() -> bool: return true
## A hold shared by automatic offers, including activities with their own world tests.
var _automatic_hold: Callable
var _road_taken: Callable
var _drop_pin: Callable
## A reservation can own the status only when no activity owns the run.
var abort_fallback: Callable
## (closing: Activity, air_ok: bool) -> String. Skips automatic-offer pacing for a player request.
var player_world_block: Callable
## main.gd's: a run of an activity has ended (the message director's `finished`: the quiet time after a
## finish, TD-3).
var finished: Callable
## main.gd's: an activity's phone rang (`on_ring`), with the activity (the first hour's guide counts
## the new friends, first10.gd `friend_rang`).
var rang: Callable
## () -> bool, story_quests.gd `owes`: a story chapter just ended and its next chapter's friend has
## not called yet, so no activity rings by its own clock (`my_turn`; F 2026-12-03).
var story_owed: Callable
## Optional world gate for an automatic caller to participate in the offer slot.
var caller_admitted: Callable
## (Activity) -> String: the due, exposed chapter this activity can re-ring for.
var story_retry: Callable
## The opening receives the first automatic invitation. Manual side work still uses the start gate.
var opening_caller: Activity
var _foreground := -1.0
var list: Array[Activity] = []
## The save (wallet.gd), for the chapters' run marks ("Dokończymy?"); null in checks without one.
var wallet: Node
var _napkin_checked := false
var _napkin_queued := ""
## The clock the inbox counts by, in seconds (real time; a check passes its own).
var now: Callable = func() -> float: return Time.get_ticks_msec() / 1000.0
var wall_now: Callable = func() -> float: return Time.get_unix_time_from_system()
## The phone's inbox (offer_slot.gd): the offers that rang out unanswered, for INBOX_LIFE s.
var _inbox: Array = []:
	set(v):
		var was := _inbox.size()
		if wallet != null and wallet.keep.has(StoryArc.MISSED_KEY):
			var record: Variant = wallet.keep[StoryArc.MISSED_KEY]
			if record is Dictionary:
				var id: String = str(record.get("id", ""))
				if _has_miss(_inbox, id) and not _has_miss(v, id):
					wallet.keep_set(StoryArc.MISSED_KEY, null)
		_inbox = v
		if v.size() != was:
			inbox_changed.emit(v.size())
## An activity's own test in place of `world_free` (`add`'s second argument), by the activity.
var _own_world := {}
## The activity whose phone rang last (`on_ring`), or null (`my_turn`).
var _last: Activity = null
## main.gd's own holds of the rescue calls, by name ("bench": the phone bench's minute; "boat": a ride on
## the water): what each does to them, an `Activity.RescueCalls` as an activity's run has.
var _holds := {}


## `road_taken`: told as any run but the order's own starts (main.gd drops the GŁODNO pickup). `drop_pin`: main.gd's pin goes.
func _init(automatic_hold := Callable(), fallback := Callable(), road_taken := Callable(), drop_pin := Callable()) -> void:
	_automatic_hold = automatic_hold
	abort_fallback = fallback
	_road_taken = road_taken
	_drop_pin = drop_pin


## The player is on the way to something they took: a food order until its tracked route is reached or expires, or an
## activity other than `a` that waits at its start (`awaited`).
func automatic_offers_held(a: Activity = null) -> bool:
	return awaited(a) != null or (_automatic_hold.is_valid() and bool(_automatic_hold.call()))


## The activity (other than `a`) that waits for the player at its start, or null. F 2026-12-27: on the way to Janusz's
## ring the kebab stands still glowed and took the car, because only a run counted as "something is on".
func awaited(a: Activity = null) -> Activity:
	for o in list:
		if o != a and o.awaits_player():
			return o
	return null


func road_held(a: Activity) -> bool:
	return awaited(a) != null


## The map's pin went from `was` to `v`: whoever waits at a pinned start hears it.
func pin_changed(was: Dictionary, v: Dictionary) -> void:
	for a in list:
		a.pin_changed(was, v)


## An activity joins: from now on it asks the director whether it may phone. `world`: its own
## test for everything outside the kit, when `world_free` does not fit it (the EV tow starts from
## the air, which `world_free` refuses).
func add(a: Activity, world := Callable()) -> void:
	list.append(a)
	if world.is_valid():
		_own_world[a] = world
	a.free_now = may_start.bind(a)
	a.start_blocker = start_blocker.bind(a)
	a.request_up = offering.bind(a)
	a.order_holds_offers = automatic_offers_held.bind(a)
	a.road_held = road_held.bind(a)
	if _drop_pin.is_valid():
		a.drop_pin = _drop_pin
	a.calls_held = holds_calls.bind(a)
	a.call_waiting = call_on_pill.bind(a)
	a.rescue_busy = rescue_busy.bind(a)
	a.my_turn = my_turn.bind(a)
	a.better_first = better_first.bind(a)
	a.auto_admitted = automatic_admitted.bind(a)
	a.opening_settled = opening_settled
	a.outranked = _outranked_as.bind(a)
	a.on_start = _started.bind(a)
	a.attempt.connect(attempt.emit.bind(a))
	a.race_committed.connect(race_committed.emit)
	a.on_end = _ended.bind(a)
	a.on_ring = _rang.bind(a)
	if a.has_signal(&"direct_offer"):
		a.connect(&"direct_offer", _take_offer_slot.bind(a))
	a.on_call = func(choice: String) -> void:
		_answered(a, choice)
		call_answered.emit(a, choice)
	a.missed_call_cleared.connect(clear_miss.bind(a))
	a.story_mark = _story_mark
	a.story_cut = func(id: String) -> bool: return wallet != null and QuestBook.cut_short(wallet.intro, id)
	_hear_abort(a)
	var missed_age := a.missed_call_age()
	if missed_age >= 0.0:
		_answered(a, "rang_out", missed_age)


## A chapter's run starts (`on`) or ends: its mark in the save (quest_book.gd RUN_KEY), so a run
## cut short by a closed app is called back next session ("Dokończymy?", fix-plan v2).
func _story_mark(id: String, on: bool) -> void:
	if not on and wallet != null and wallet.has_method("clear_run_origin"):
		wallet.clear_run_origin(id)
	if wallet != null and QuestBook.mark_run(wallet.intro, id, on):
		wallet.save()


## A chapter finished for the first time: its friend adds their line to Kebabulo's napkin (story plan
## v3), one note ("Kuba dopisał na serwetce" and the line), saved so it is never written twice. The
## note waits behind the run's own cards (hud.gd `show_note`, the message director).
func _napkin_line(a: Activity) -> void:
	var id := a.ended_story
	if a.end_how != "done" or a.ended_result == Activity.Result.NONE or wallet == null or StoryArc.number(id) < 2:
		return
	if StoryArc.defer_napkin(wallet.intro, id):
		wallet.save()
	_napkin_checked = false
	if a.hud != null:
		restore_napkin(a.hud)


## On launch, deliver a note saved on the previous session's result card once the HUD is free.
func restore_napkin(hud: CanvasLayer) -> void:
	if _napkin_checked or _napkin_queued != "" or wallet == null or current() != null or not hud.visible or hud.cards_up():
		return
	_napkin_checked = true
	var id := StoryArc.napkin_due(wallet.intro)
	if id != "":
		_show_napkin(id, hud)


func _show_napkin(id: String, hud: CanvasLayer) -> void:
	var shown := _napkin_caption.bind(true)
	if not hud.messages.caption_displayed.is_connected(shown):
		hud.messages.caption_displayed.connect(shown)
		hud.messages.caption_discarded.connect(_napkin_caption.bind(false))
	_napkin_queued = id
	var c := StoryArc.chapter(id)
	var head := QuestBook.fmt("napkin_added", [c.get("friend", ["", ""])])
	var line: Array = StoryArc.napkin(id)
	hud.show_note(Lang.pick(head[0], head[1]), "%d. %s" % [StoryArc.number(id), Lang.pick(line[0], line[1])],
			NAPKIN_PAPER, Messages.INFO, "", "", StoryArc.NAPKIN_PENDING + id)


## The message director acknowledges the first visible frame, including after a queue delay.
func _napkin_caption(item: Dictionary, displayed: bool) -> void:
	if _napkin_queued == "" or item.get("objective_id", "") != StoryArc.NAPKIN_PENDING + _napkin_queued:
		return
	var id := _napkin_queued
	_napkin_queued = ""
	_napkin_checked = false
	if displayed and StoryArc.write_napkin(wallet.intro, id):
		wallet.save()
		print("activities: napkin line for %s" % id)


## A race, or a story scene (a card that holds the player), is on: the street stages nothing (main.gd
## `_build_crash_scenes`, road_rules.gd).
func hush_street() -> bool:
	var on := current()
	return on != null and (on.target_source() == "race" or on.scene_on())


## The activity that is on, or null.
func current() -> Activity:
	for a in list:
		if a.busy():
			return a
	return null


## The activity that is on names its own run in QUESTS (a closed race, the boar round-up), so it has a QUIT there.
func names_run() -> bool:
	var on := current()
	return on != null and not on.quest_name().is_empty()


func busy() -> bool:
	return current() != null


## Quest focus (PT-79, F 2026-12-03): something the player took is on, so the map shows only its
## target (main.gd's `hud.quest_on`, read by `_story_tick` and the message director): `running`
## (main.gd `_quest_running`: the rescue line by its target, the questlines' own busy), or any
## activity of the kit (Tajny klient, Łuber, the trend jobs, the races...) but `cards_only` (the
## rescue line, whose call cards alone are not a quest). Before, the map's focus read `running`
## only and missed the kit's activities.
func focus(running: bool, cards_only: Activity = null) -> bool:
	if running:
		return true
	for a in list:
		if a != cards_only and a.busy():
			return true
	return false


## The player's own shortcuts (main.gd `_teleport_refusal`: the full map's teleport and a questline
## started from QUESTS, story_quests.gd `start_block`) wait while anything the player took is on,
## as `focus` counts it: [] when free, else [pl, en]. Astra critique #8 and #16 (2026-12-04): the
## teleport's list knew only races, jobs, rescues and the police, so a hold jumped out of Tajny
## klient's or any chapter's run, and QUESTS rang a second friend over a running chapter.
func player_block(running: bool, cards_only: Activity = null) -> Array:
	return ["Nie teraz: najpierw skończ to, co trwa", "Not now: finish what's on first"] if focus(running, cards_only) else []


## The log name of the one that is on ("" when none): main.gd's `_free_block` reason.
func busy_tag() -> String:
	var a := current()
	return "" if a == null else a.tag


## `a` may phone or start now: no activity of the kit is on, and nothing outside it either. The rescue
## line's card counts as its run does (TD-3, F 2026-11-15: a call's card on screen holds the other
## offers; before, only a rescue that sent the player somewhere counted here, and its cards held the
## others through their own tests). Nor while another one's offer waits on the road (`holds_road`:
## Janusz z Paszatem rolling up for the first race).
func may_start(a: Activity, retry := false) -> bool:
	if automatic_offers_held(a) or slot_blocker(a) != null:
		return false
	if retry:
		return automatic_admitted(a) and (not player_world_block.is_valid() or str(player_world_block.call(null, false)) == "")
	# A run cut short by a closed app is the player's own, not an offer: the pause between offers held it for 15-40 s
	# while the screen said to call the friend (2027-01-01).
	if (a.resume_due or a._restoring) and player_world_block.is_valid():
		return str(player_world_block.call(null, a.flown)) == ""
	var world: Callable = _own_world.get(a, world_free)
	return bool(world.call())


## Passive challenges share offer protection without reserving the slot.
func passive_admitted() -> bool:
	return opening_settled() and not automatic_offers_held() and slot_blocker() == null \
			and not offering() and bool(world_free.call())


## PT-72: the player-start gate returns the blocker for queue feedback, or "" when free.
## It shares the kit gate with `may_start` and uses the player world gate for manual starts.
## A chapter preview ignores only the activity whose result is closing. A chapter the player
## chose uses the player gate even for the tow (its automatic clock also waits for quiet).
## Airborne PLAY passes the chapter's permission through to the world gate.
func start_blocker(a: Activity, closing: Activity = null, chapter := false, air_ok := false) -> String:
	var blocker := slot_blocker(closing if chapter else a)
	if blocker != null:
		return blocker.tag
	if player_world_block.is_valid():
		var reason := str(player_world_block.call(closing, air_ok))
		if chapter or reason != "" or not _own_world.has(a):
			return reason
	var world: Callable = _own_world.get(a, world_free)
	return "" if world.call() else "world gate"


## The run or offer that holds other starts. A manual QUESTS call may set an unanswered ring aside.
func slot_blocker(a: Activity = null, ringing_ok := false) -> Activity:
	for o in list:
		if o != a and (o.busy() or o.holds_road() or (not ringing_ok and _rings_in_slot(o))):
			return o
	return null


## `o`'s call rings in the one offer slot (offer_slot.gd, F 2026-12-10): nobody else starts or phones
## while it does, whatever their own test for the world says (the EV tow's skips the card test).
## The rescue line's call rings there too (PR 2: no longer on the context button).
func _rings_in_slot(o: Activity) -> bool:
	return o.phase == Activity.Phase.RING


## `a` may ring now by its own clock (TD-3's variety, F 2026-11-15): never while another activity holds
## the opening (`holds_opening`: Tajny klient due and not answered yet); and not its phone rang last and
## another activity's call is due and waits (`call_waits`: held by the call gate or by this rule), which
## then goes first. A call the player asks for does not ask.
## PT-68 (Autopilot 2026-12-01): of two story chapters' calls that both wait, the earlier chapter's
## goes first (story_arc.json's order: after a long Tajny opening chapter 6's Szymek rang before
## chapter 2's Kuba). A call with no chapter keeps the variety rule only.
## F 2026-12-03 (the app closed mid-mission, the next launch rang Wiktor's cinema call first): a
## waiting "Dokończymy?" call (`cut_short`: its chapter was cut off by a closed app) goes before
## every call that is not one.
## F 2026-12-03: after a story chapter ends, nobody rings by their own clock until the next chapter's
## friend has called (`story_owed`: story_quests.gd `owes`, whose call is the list's, asked for);
## a mission's own "Dokończymy?" call back still rings.
func my_turn(a: Activity, retry_id := "") -> bool:
	if not automatic_admitted(a):
		return false
	for o in list:  # the opening first: nobody else rings before Kebabulo is answered once
		if o != a and o.holds_opening():
			return false
		# One offer slot: another's ringing call or roadside offer holds this one, also for a caller
		# that does not ask `free_now` (the rescue line flies; Codex review 2026-12-10).
		if o != a and (_rings_in_slot(o) or o.holds_road()):
			return false
	var mine_cut := a.cut_short()
	var mine_id := a.invite_id() if retry_id == "" else retry_id
	var mine_kind := a.offer_kind() if retry_id == "" else OfferSlot.Kind.STORY
	if not mine_cut and story_owed.is_valid() and bool(story_owed.call()):  # the next chapter's friend rings first (F 2026-12-03)
		return false
	for o in list:
		if o == a or not automatic_admitted(o):
			continue
		var pending := _retry_id(o)
		if pending == "" and not o.call_waits():
			continue
		var their_id := o.invite_id() if pending == "" else pending
		var their_kind := o.offer_kind() if pending == "" else OfferSlot.Kind.STORY
		var o_cut := o.cut_short()
		if o_cut and not mine_cut:
			return false
		if o_cut == mine_cut:
			if _chapter_before(their_id, mine_id) or OfferSlot.before(their_kind, mine_kind):
				return false
			if a == _last and not _chapter_before(mine_id, their_id) and not OfferSlot.before(mine_kind, their_kind):
				return false
	return true


## The rescue line `a` is due: a friend's mission where more happens (quest_appeal.gd), not played yet and
## open now, rings in its place (F 2026-12-26). The kinds' order alone could not do it: 112's clock is a
## minute, the cow's seven to eleven, so the cow was never due when 112 was, and no player ever heard her call.
## One friend's turn at a time: none while one already waits to ring so, nor right after one rang. Otherwise
## each great mission took 112's turn after the other, a whole call gap each, and in 15 minutes of unanswered
## calls the dispatcher never rang (nightly calls soak, 2026-12-28).
func better_first(a: Activity) -> bool:
	if (_last != null and _last.early_call) or list.any(func(o: Activity) -> bool: return o.came_forward):
		return false
	var due: Array[Activity] = []
	for o in list:
		if o != a and o.early_call and Appeal.stars(o.invite_id()) > Appeal.stars("call") and automatic_admitted(o):
			due.append(o)
	due.sort_custom(func(x: Activity, y: Activity) -> bool: return Appeal.stars(x.invite_id()) > Appeal.stars(y.invite_id()))
	for o in due:
		if o.come_forward():
			return true
	return false


## Another activity's call of a kind before `a`'s (offer_slot.gd's order) is due and waits: a roadside
## offer of `a` (a rival's challenge, a trend fare) gives way to it (Codex review 2026-12-10: those
## offers came by their own moment, outside the slot's order).
## A call that the gap after a no holds for minutes (`gap_holds`) keeps nobody waiting.
## `kind` (an OfferSlot.Kind; -1: `a`'s own) names the offer asked about when one activity makes offers
## of two kinds (the trend job: Kuba's chapter call and the roadside fares).
func outranked(a: Activity, kind := -1) -> bool:
	if not automatic_admitted(a):
		return true
	var mine: int = int(a.offer_kind()) if kind < 0 else kind
	for o in list:
		if o == a or not automatic_admitted(o):
			continue
		if (_retry_id(o) != "" and OfferSlot.before(OfferSlot.Kind.STORY, mine)) \
				or (o.call_waits() and not o.gap_holds() and OfferSlot.before(o.offer_kind(), mine)):
			return true
	return false


## Time under player control is capped and travels with regular Wallet writes.
func foreground_tick(dt: float) -> void:
	if not _opening_career():
		return
	var elapsed := _foreground_seconds()
	if elapsed >= RESCUE_FOREGROUND:
		return
	_foreground = minf(elapsed + dt, RESCUE_FOREGROUND)
	if int(_foreground) != int(elapsed):
		wallet.keep_progress(FOREGROUND_KEY, int(_foreground))


## The saved clock also seeds the remaining radio grace on launch.
static func saved_foreground(w: Node) -> float:
	var value: Variant = w.keep.get(FOREGROUND_KEY, 0)
	if not (value is int or value is float) or not is_finite(float(value)):
		return 0.0
	return clampf(float(value), 0.0, RESCUE_FOREGROUND)


func _foreground_seconds() -> float:
	if _foreground < 0.0:
		_foreground = saved_foreground(wallet)
		var stored: Variant = wallet.keep.get(FOREGROUND_KEY, 0)
		if not (stored is int) or stored != int(_foreground):
			wallet.keep_progress(FOREGROUND_KEY, int(_foreground))
	return _foreground


func _opening_career() -> bool:
	return wallet != null and "intro" in wallet and wallet.intro.has(StoryArc.OPENING_RULES)


## Dispatch 112 and Bartek become eligible at the story milestone.
func opening_settled() -> bool:
	return not _opening_career() or StoryArc.is_cleared(StoryArc.TAJNY_KEY, wallet.intro, wallet.jobs)


## This applies to timed calls, owed-story dispatch and unsolicited roadside invitations.
## A story chapter's first run is under way (the main mission itself, not a replay or a side job):
## the main line's gold spot then rides on its target (main_line.gd `story`, main.gd `_main_line_tick`).
func chapter_run() -> bool:
	for a: Activity in list:
		if a.phase == Activity.Phase.RUN and a._first_story_run and a.run_story != "":
			return true
	return false


func automatic_admitted(a: Activity) -> bool:
	if caller_admitted.is_valid() and not bool(caller_admitted.call(a)):
		return false
	if not _opening_career() or (a != null and a == opening_caller):
		return true
	var settled := opening_settled()
	if a != null and a.pill_call:
		return settled and _foreground_seconds() >= RESCUE_FOREGROUND
	return settled or (opening_caller != null and not opening_caller.holds_opening())


## The kit's `outranked` callable: the offer's kind first (a bound call puts `a` last).
func _outranked_as(kind: int, a: Activity) -> bool:
	return outranked(a, kind)


## `a`'s call invites to a story chapter that comes before `b`'s (both chapters; StoryArc's order).
static func _chapter_before(a: String, b: String) -> bool:
	var na := StoryArc.number(a)
	var nb := StoryArc.number(b)
	return na > 0 and nb > 0 and na < nb


func _retry_id(a: Activity) -> String:
	return str(story_retry.call(a)) if story_retry.is_valid() else ""


## The activity that sends the player somewhere now, or null. `flying`: only one whose target shows
## in the air (`flown`: the EV tow, the rescue line; `flies_to_target`: the DESKA call), as main.gd's arrow asks.
func targeted(flying := false) -> Activity:
	# The run that is on leads, whoever joined first (F 2026-12-10: the job card said 68 m while the arrow
	# led 1066 m to another activity's target).
	var on := current()
	if on != null and on.has_target() and (not flying or on.flies_to_target()):
		return on
	for a in list:
		if a.has_target() and (not flying or a.flies_to_target()):
			return a
	return null


## The follow camera's close shot now (activity.gd `close_shot`): the first activity that asks for
## one (another height, or another point), else the vehicle's own `focus` at the usual view.
func close_shot(focus: Vector3) -> Vector4:
	for a in list:
		var shot := a.close_shot(focus)
		if shot != Vector4(focus.x, focus.y, focus.z, 1.0):
			return shot
	return Vector4(focus.x, focus.y, focus.z, 1.0)


## The follow camera's `yaw` (degrees) with what an activity asks for (activity.gd `turn_view`).
func turned(yaw: float, from_above := false) -> float:
	for a in list:
		yaw = a.turn_view(yaw, from_above)
	return yaw


## Whether an activity takes this tap on the city for its own (activity.gd `tapped`).
func tapped(origin: Vector3, dir: Vector3, info: Dictionary) -> bool:
	return list.any(func(a: Node) -> bool: return a.tapped(origin, dir, info))


## What the see-through window opens on: the vehicle at `pos`, or what an activity shows (activity.gd `shows`).
func shown(pos: Vector3) -> Vector3:
	for a in list:
		pos = a.shows(pos)
	return pos


## The camera's `pitch` (main.gd's sign: minus degrees over the ground) with what a mission asks for (activity.gd
## `tilt`: a stadium is looked down into, a picture has its own angle).
func tilted(pitch: float) -> float:
	for a in list:
		var down := a.tilt()
		if down.y > 0.0:
			var to := lerpf(pitch, -down.x, down.y)
			return to if down.z > 0.0 else minf(pitch, to)
	return pitch


## Why the helicopter is refused now: [Polish, English] from the activity that is on or ringing.
func grounded() -> Array:
	var a := current()
	if a != null:
		var words := a.grounded()
		if not words.is_empty():
			return words
	for caller in list:
		if caller.phase == Activity.Phase.RING:
			var words := caller.grounded()
			if not words.is_empty():
				return words
	return []


## The pause menu's tow truck: true when the run that is on has put the player back its own way.
func recover_player() -> bool:
	var a := current()
	return a != null and a.recover_player()


## Why the helicopter may not land: [Polish, English] from the run whose load hangs under it, [] with none.
func load_words() -> Array:
	var a := current()
	return a.load_words() if a != null else []


## A load hangs under the helicopter: says so on `hud` and keeps it in the air.
func load_held(hud: CanvasLayer) -> bool:
	var words := load_words()
	if not words.is_empty():
		hud.toast(str(words[0]), str(words[1]), Messages.ALERT)
	return not words.is_empty()


## The run on now waits for the player to take the helicopter.
func needs_heli() -> bool:
	var a := current()
	return a != null and a.needs_heli()


## One of the side jobs is on (an activity with `is_job`: from its order or request taken to the
## close of its result card). A job's request card that leaves the player free is not "on".
func job_on() -> bool:
	for a in list:
		if a.is_job and a.busy():
			return true
	return false


## A request card that leaves the player free is up: an activity of the kit other than `a` is in
## its offer with `offer_busy` off (Łuber's, the trend job's request beside the road). Each
## joined activity's `request_up`: a rival's challenge waits for it (rivals.gd, PT-15), which
## asked Łuber by name before it joined.
func offering(a: Activity = null) -> bool:
	for o in list:
		if o != a and not o.offer_busy and o.phase == Activity.Phase.OFFER:
			return true
	return false


## The M key (the pad's A): the first activity, in the order they joined, that takes it (a card
## of its own is up). False when none does (main.gd goes on to the rescue line's card).
func primary() -> bool:
	for a in list:
		if a.primary():
			return true
	return false


## The K key (the pad's X), as `primary`.
func secondary() -> bool:
	for a in list:
		if a.secondary():
			return true
	return false


## The ✕ (hud.abort_pressed): to the first activity, in the order they joined, that takes it now
## (`takes_abort`: a run under way, not under a card that holds it), and to nobody after it. False when
## none does. With one thing up this is that one's ✕, as before.
func abort() -> bool:
	for a in list:
		if a.takes_abort():
			a.abort()
			return true
	if busy():
		return false
	var waits := awaited()
	if waits != null:
		waits.let_go()
		return true
	return abort_fallback.is_valid() and bool(abort_fallback.call())


## `a` hears the ✕ through the director from now on: its own line to the signal (activity.gd `setup`,
## missions.gd `setup`) goes, and the director's is made once per HUD.
func _hear_abort(a: Activity) -> void:
	if a.hud == null:
		return
	var sig: Signal = a.hud.abort_pressed
	if sig.is_connected(a.abort):
		sig.disconnect(a.abort)
	if not sig.is_connected(abort):
		sig.connect(abort)


## The rescue calls wait for a run (`a` aside): an activity whose `rescue_calls` holds or restarts them is
## in its run, or one of main.gd's own holds is on (`hold_calls`).
func holds_calls(a: Activity = null) -> bool:
	if not _holds.is_empty():
		return true
	for o in list:
		if o != a and o.rescue_calls != Activity.RescueCalls.GO_ON and o.phase == Activity.Phase.RUN:
			return true
	return false


## One of main.gd's own holds of the rescue calls begins (`key`: "bench", "boat"), with what it does to
## them (`how`: HOLD stands still; RESTART puts off a ringing call now and counts from NEXT_CALL again at
## its end), as an activity's run with that `rescue_calls` does (TD-3, F 2026-11-15: where main.gd wrote
## missions.gd's `paused` and called its `close` before). A hold already on stays as it is.
func hold_calls(key: String, how: Activity.RescueCalls) -> void:
	if _holds.has(key):
		return
	_holds[key] = how
	if how == Activity.RescueCalls.RESTART:
		_put_off()


## ...and ends.
func release_calls(key: String) -> void:
	if not _holds.has(key):
		return
	var how: Activity.RescueCalls = _holds[key]
	_holds.erase(key)
	if how == Activity.RescueCalls.RESTART:
		_put_off()


## A call waits on the context button (`a` aside): an activity with `pill_call` rings.
func call_on_pill(a: Activity = null) -> bool:
	for o in list:
		if o != a and o.pill_call and o.phase == Activity.Phase.RING:
			return true
	return false


## A call has come to the context button and the player has had PILL_HOLDS s to take it or not: for that
## long it keeps the other friends' phones quiet (main.gd `_free_block`), no longer. F 2026-11-24: it
## waits until it is pressed, so one nobody pressed kept every friend from calling for the whole drive
## ("10 minutes and no calls"). The friend who rings then puts it off (`rang`, main.gd).
const PILL_HOLDS := 45.0

func call_fresh() -> bool:
	for o in list:
		if o.pill_call and o.phase == Activity.Phase.RING and o._t < PILL_HOLDS:
			return true
	return false


## The rescue line's card or run is up (`a` aside): an activity with `pill_call` is busy.
func rescue_busy(a: Activity = null) -> bool:
	for o in list:
		if o != a and o.pill_call and o.busy():
			return true
	return false


## `a`'s phone rang (a call that came by itself or one the player asked for): it rang last.
func _rang(a: Activity) -> void:
	_last = a
	_take_offer_slot(a)
	if not a.pill_call:
		print("friend call: %s rings" % a.tag)  # the hands-off soak counts them (tools/verify.sh `calls-soak`)
	if rang.is_valid():
		rang.call(a)


## The inbox's entry of `tag` can be called back from the air: its activity is flown (the rescue
## line, the tow). The phone hides the others' rows while flying (phone review 2026-12-20, PH-03).
func air_callback(tag: String) -> bool:
	for a in list:
		if a.tag == tag:
			return a.flown
	return false


## A police chase has started (police.gd `chase_started`): a ringing call is set aside (no missed
## call) and an offer card is withdrawn, so nothing accepted mid-chase starts a run under it
## (phone review 2026-12-20 B02, with R21-1629-1). The next story chapter's friend is the exception:
## a shown ring is that chapter's only automatic call (story_arc.gd `may_invite`), so it stays in the
## phone as a missed call to ring back, as one that rang out does (review 2026-12-21, OP21-C1). An
## answered call or one the player placed is no miss: its STORY row keeps CALL BACK.
func chase_started() -> void:
	for o in list:
		var story := o.invitation_id()
		if o.phase == Activity.Phase.RING and o.call_origin != Activity.CallOrigin.PLAYER and wallet != null \
				and StoryArc.number(story) > 0 and StoryArc.next_id(wallet.intro, wallet.jobs) == story:
			_answered(o, "rang_out")
	_take_offer_slot(null)


## A ring or direct offer interrupts any invitation in the slot.
## A ring is already in Phase.RING when it calls this, so keep that one.
func _take_offer_slot(keep: Activity) -> void:
	for o in list:
		if o == keep:
			continue
		match o.phase:
			Activity.Phase.RING:
				o.set_aside()
			Activity.Phase.OFFER:
				o.withdraw()


## `a`'s run has started: every other activity hears it, and a run that restarts the rescue calls puts
## them off.
func _started(a: Activity) -> void:
	_take_offer_slot(a)
	# A GŁODNO pickup's card only borrows the idle status line, so a run that took the road made it
	# vanish without a word (build 22 play-test): let the order go out loud instead.
	if _road_taken.is_valid() and not a.keeps_pickup():
		_road_taken.call()
	var waits := awaited(a)
	if waits != null:
		waits.let_go()
	run_started.emit(a)
	clear_miss(a)
	for o in list:
		if o != a:
			o.other_started(a)
			if a.rescue_calls == Activity.RescueCalls.RESTART:
				o.calls_put_off()


## `a`'s run has ended: every other activity hears it (and the rescue calls count from NEXT_CALL again
## after a run that restarts them), and the quiet time after a finish starts (`finished`).
func _ended(a: Activity) -> void:
	run_ended.emit(a, a.end_how, a._run_t)
	_napkin_line(a)
	for o in list:
		if o != a:
			o.other_ended(a)
			if a.rescue_calls == Activity.RescueCalls.RESTART:
				o.calls_put_off()
	if finished.is_valid():
		finished.call()


## A main.gd hold that restarts the rescue calls begins or ends: every activity hears it (`calls_put_off`).
func _put_off() -> void:
	for o in list:
		o.calls_put_off()


## Only a genuinely unanswered ring enters the inbox.
func _answered(a: Activity, choice: String, missed_age := 0.0) -> void:
	var story := a.invitation_id()
	if choice == "rang_out":
		var c := a._call_card()
		_inbox = OfferSlot.inbox_add(_inbox, {"tag": a.tag, "who": str(c.get("who", "")), "about": c.get("about", ["", ""]),
				"kind": int(a.offer_kind()), "story": story}.merged(a.inbox_details()), float(now.call()), missed_age)
		if wallet != null and StoryArc.next_id(wallet.intro, wallet.jobs) == story and story != "":
			wallet.keep_set(StoryArc.MISSED_KEY, {"id": story, "at": float(wall_now.call()) - missed_age})
	elif choice == "taken" or choice == "declined":
		clear_miss(a)


func clear_miss(a: Activity) -> void:
	var id := a.invitation_id()
	if StoryArc.number(id) > 0:
		clear_story_miss(id)
	else:
		_inbox = OfferSlot.inbox_drop(_inbox, a.tag, id)


func clear_story_miss(id: String) -> void:
	_inbox = _inbox.filter(func(entry: Dictionary) -> bool: return entry.get("story") != id)
	if wallet != null:
		var saved: Variant = wallet.keep.get(StoryArc.MISSED_KEY)
		if saved is Dictionary and saved.get("id") == id:
			wallet.keep_set(StoryArc.MISSED_KEY, null)


static func _has_miss(box: Array, id: String) -> bool:
	return box.any(func(entry: Dictionary) -> bool: return entry.get("story") == id)


## The saved timestamp ages across restarts. Invalid or evicted misses cannot renew.
func restore_story_miss() -> void:
	if wallet == null or not wallet.keep.has(StoryArc.MISSED_KEY):
		return
	var record: Variant = wallet.keep[StoryArc.MISSED_KEY]
	if record is Dictionary:
		var id := str(record.get("id", ""))
		var at: Variant = record.get("at")
		if (at is float or at is int) and id != "" and id == StoryArc.next_id(wallet.intro, wallet.jobs):
			var age := _miss_age(at)
			if age >= 0.0:
				var chapter := StoryArc.chapter(id)
				_inbox = OfferSlot.inbox_add(_inbox, {"tag": "story_" + id, "story": id,
						"who": "%s|%s" % chapter.friend, "kind": OfferSlot.Kind.STORY}, float(now.call()), age)
				return
	wallet.keep_set(StoryArc.MISSED_KEY, null)


func _miss_age(at: Variant) -> float:
	if not (at is float or at is int) or float(at) < 0.0:
		return -1.0
	var age := float(wall_now.call()) - float(at)
	return age if is_finite(age) and age >= 0.0 and age < OfferSlot.INBOX_LIFE else -1.0


## The phone's inbox now: the offers that rang out in the last INBOX_LIFE s, oldest first.
func inbox() -> Array:
	_inbox = OfferSlot.inbox_live(_inbox, float(now.call()))
	if wallet != null:
		var record: Variant = wallet.keep.get(StoryArc.MISSED_KEY)
		if record is Dictionary and _miss_age(record.get("at")) < 0.0:
			_inbox = _inbox.filter(func(e: Dictionary) -> bool: return e.get("story") != record.get("id"))
	return _inbox.duplicate()


## The inbox's offer rang again and its entry went away.
func take_from_inbox(tag: String, chapter := "?") -> bool:
	return callback_from_inbox(tag, chapter) == Callback.RINGING


## `a`'s missed call can be called back now; a flown caller's from the air too.
func callback_open(a: Activity) -> bool:
	return start_blocker(a, null, false, a.flown) == ""


## The tags whose missed call cannot be called back now: the phone hides their rows (`missed_off`).
## One shown while a passenger's request card was up only answered "busy".
func callbacks_off() -> Array:
	var out := []
	for a in list:
		if not callback_open(a):
			out.append(a.tag)
	return out


## A live entry can still be blocked by the player's start gate or a changed chapter.
func callback_from_inbox(tag: String, chapter := "?") -> Callback:
	var result := Callback.EXPIRED
	for e: Dictionary in inbox():
		if str(e.get("tag", "")) != tag or (chapter != "?" and str(e.get("story", "")) != chapter):
			continue
		result = Callback.BLOCKED
		for a in list:
			if a.tag != tag:
				continue
			var story := str(e.get("story", ""))
			if not a.rings_for(story):
				_inbox = OfferSlot.inbox_drop(_inbox, tag, story)
				return Callback.BLOCKED
			if callback_open(a):
				a.intent = "inbox"
				if StoryArc.number(story) > 0:
					a.call_origin = Activity.CallOrigin.PLAYER  # a callback from the inbox is placed by the player
				if a.ring_from_inbox(e):
					_inbox = OfferSlot.inbox_drop(_inbox, tag, story)
					return Callback.RINGING
				a.intent = ""
				a.call_origin = Activity.CallOrigin.AUTO
			a.offer_step("inbox", "blocked", "inbox")
	return result
