extends Node
## Wątki: the big interactive questlines and where they start (F's ask 2026-11-07,
## docs/design/quest-map.md). The game has three tiers of things to do, and the map shows them
## three ways (the research behind it: Witcher 3, GTA V, RDR2, Cyberpunk 2077, Ghost of Tsushima):
##   1. the main line (main_line.gd): the gold star in a glowing halo, always on;
##   2. the questlines here (the boat race, the secret rave, later the coffee run, the night meet,
##      padel, the cinema tour...): a round badge with a white "!" in the questline's own colour, on
##      the minimap and the full map, with a lit column and the friend waving at the start spot;
##   3. the light street jobs (kebab, słoiki, Leżak...): their small icons, one per stand.
## While anything runs (a race, a job, a ride, a rescue, a questline) the map goes quiet: the
## street jobs, the garage, the "?" places and the other questlines' badges hide, and only what
## the player is doing (and, dimmed, the main star) stays (main.gd `_story_tick` -> hud.quest_focus).
##
## A questline starts three ways:
##   - its friend phones, as before (each quest's own timer; unchanged);
##   - the player drives to the start spot and slows down: the friend walks up and talks in person
##     (a card with the friend's name and no phone: "Siema! Ścigamy się?"), WCHODZĘ / NIE TERAZ;
##     outside the quest's hours the friend says when it opens and offers to wait for it
##     (CZEKAMY DO 21:00 / NIE TERAZ: the clock jumps to the opening hour through `skip_to` and the
##     quest starts). Before (F, 2026-11-08) the closed card had one OK button, and with the game's
##     default Day look (a 14:00 clock that never reaches 21:00) the night meet's ring could never
##     start from the car at all;
##   - the beta list: the full map's WĄTKI tab lists every questline; a tap starts it now
##     (the friend phones at once, any hour).
##
## A questline joins with `add` (additive: a new quest thread adds one call in main.gd, nothing
## else here changes). Its def:
##   id: String, pl / en: its name, who: [pl, en] the friend, hello: [pl, en] the friend's words in
##   person, closed: [pl, en] the words outside its hours, at: Vector2 the start spot (map x, z;
##   INF: no fixed start, menu and calls only), colour: Color, hours: Vector2 (from, to; may wrap
##   past midnight; Vector2(-1, -1): any time), days: Array of weekdays (1 Monday .. 7 Sunday;
##   [] any day; a night past midnight counts as the day before, as rave.gd's night_day),
##   call: Callable() -> bool (phone now), meet: Callable() -> bool (start in person, here),
##   play: optional Callable() -> bool (put through a PLAY call with its own start requirements),
##   ready: optional Callable() -> bool (check required places and equipment before calling),
##   busy: Callable() -> bool (under way), idle: Callable() -> bool (can start now: not ringing,
##   not cooling down after a card), jump: bool (default true: outside its hours the friend still
##   says hello with WCHODZĘ, and the clock jumps to the opening hour on the tap: the night meet,
##   F 2026-11-08, then every questline with hours, F 2026-11-22; false: the CZEKAM card), shown:
##   Callable() -> bool (optional, 2026-11-27: the drift side quest, drift_event.gd: false while its
##   gate is closed, so no badge, no start, no QUESTS row and no call from the list until it opens).
##
## Cost: a 0.25 s timer; one shared start beacon (circle, waving friend: about 8 draw calls)
## shown only within BEACON_R of the nearest start, never during a quest.

const StartCircle := preload("res://scripts/start_circle.gd")
const Activity := preload("res://scripts/activity.gd")
const Beacon := preload("res://scripts/beacon.gd")
const Lines := preload("res://scripts/quest_lines.gd")
const MapMarkers := preload("res://scripts/map_markers.gd")
const Lang := preload("res://scripts/lang.gd")
const GameTime := preload("res://scripts/game_time.gd")
const StoryArc := preload("res://scripts/story_arc.gd")
const MainLine := preload("res://scripts/main_line.gd")
const Wallet := preload("res://scripts/wallet.gd")
const PhoneRules := preload("res://scripts/phone_rules.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const Pacer := preload("res://scripts/pacer.gd")

## Within this many metres of a start (and slower than GREET_KMH) the friend walks up.
const GREET_R := 30.0
const GREET_KMH := 22.0
## The circle drawn round a start (m).
const CIRCLE_R := GREET_R * 0.5
## The friend greets again only after the car has been this far away (after an answer).
const REARM_R := 80.0
## After the card ran out unanswered, a drive out of the greeting circle is enough: the player who
## missed the card and stopped in the ring later still gets the friend (F, 2026-11-08).
const LAPSED_R := GREET_R
## The friend's card is withdrawn once the car is this far past the greeting ring (m).
const LEAVE_M := 15.0
## The start beacon stands within this many metres of the nearest start.
const BEACON_R := 320.0
## The in-person card's life (s), then it goes as if NIE TERAZ (F 2026-11-09: 15 s was gone before a driver looked up).
const CARD_LIFE := 45.0
const TICK := 0.25
## The default accent (the full map's WĄTKI tab, quest_lines.gd).
const COLOUR := Lines.STORY_COLOUR
## An unseen successor gets the first available story call. The short probe interval is for a
## blocked slot before any invitation has reached the player.
const OWED_CALL := 6.0
const OWED_RETRY := 5.0
const OWED_MAX := 300.0
## Chapters whose PLAY can start from the helicopter (DESKA: the tow card hands off to it in flight).
const AIR_OK := ["padel"]
const GROUND_ONLY_BLOCK := "in the air or in water"
static var BOAT_FAILURES := int(Pacer.num("story_skip", "boat_failures"))
static var BOAT_STALL_MS := int(Pacer.num("story_skip", "boat_stall") * 1000.0)
static var RERING: float = Pacer.num("story", "rering")
static var RERING_MAX := int(Pacer.num("story", "rering_max"))
static var RERING_CHAPTERS: Array = Pacer.ids("story", "rering_chapters")

var hud: CanvasLayer
## () -> [position: Vector3, km/h, flying: bool]
var vehicle: Callable
## The street's start circles (start_circle.gd): a friend the player chose, or drives in to, needs no braking.
var starts: StartCircle
## () -> bool: nothing else on and no card up (wired in main.gd).
var free_now: Callable = func() -> bool: return true
## () -> String: the friend requested by the current START pin ("" none).
var start_wish: Callable
## Why the friend may not walk up now ("" when free): logged with --stories-log, once per reason.
var why_blocked: Callable
## () -> String: why the player may not start a questline from the list now ("" when free). main.gd
## `_mission_block` (Astra critique #8, 2026-12-04): before, `start` asked only the friend's own
## phase, so QUESTS rang a second friend over a running chapter.
var start_block: Callable = func() -> String: return ""
## Director's player gate for PLAY, including a preview while the previous result is closing.
var play_block: Callable
var automatic_call: Callable
var opening_available: Callable
var tester_skip: Callable
var skip_block: Callable
var stall_allowed: Callable
var clear_skip_miss: Callable
var track: Callable
## The opening owns its checkpoint and call clock. Keep it out of defs and the owed-call queue.
var _opening: Callable
var _last_why := ""
## () -> [hour: float, weekday: int]
var clock: Callable = func() -> Array: return [12.0, 3]
## (x, z) -> float: the ground's height (map.gd ground_height).
var ground: Callable
var log_on := false
## --story-meet: WCHODZĘ is pressed a second after the friend walks up (test runs, autopilot).
var auto_yes := false
## (hour: float) -> bool: set the game's clock to `hour` (main.gd picks the look) and say whether
## the questline is open now. Unset: a closed questline only says when to come back.
var skip_to: Callable
## Opens the quests list at chapter `id` (main.gd wires phone.gd `_open_quests`); the handoff's WSZYSTKIE.
var open_quests: Callable

var defs: Array[Dictionary] = []
## The def whose friend is talking now (in person), -1 none; the card's age.
var greeting := -1
var _greet_t := 0.0
var _greeting_replay := false
## Per def id: the distance (m) the car must get from the start before the friend greets again
## (REARM_R after an answer, LAPSED_R after a card nobody answered).
var _greeted := {}
var _restore_greeting := true
## Per def id: its `busy` at the last look (Astra fix 1a, 2026-12-10). A run that starts or ends flips
## it, and the flip re-arms that questline's greeting (`_greeted` REARM_R) wherever it happened: a
## chapter that ends at its own start (padel at the DESKA gate, the boat race at CAR_SPOT, the coffee
## run's dock) left the car parked inside GREET_R at 0 km/h, and a tick later the friend walked up with
## the pre-chapter invitation, so one tap replayed the chapter. A replay stays the player's choice
## (MISSIONS RULE): choose START to meet the friend again, or use the WĄTKI list.
var _was_busy := {}
var _tick := 0.0
var _beacon: Node3D
var _beacon_at := -1
## Set by main.gd: a quest is under way (focus: the starts hide).
var focus := false
## The save (wallet.gd `intro`, `jobs`: story_arc.gd's facts); null: no owed call.
var wallet: Node
## The chapter whose friend phones first now ("" none), the free seconds until its call, the cap left,
## and the chapters done at the last look (-1 before the first).
var owed := ""
var _owed_in := 0.0
var _owed_left := 0.0
var _seen := -1
var _skip_successor := ""
var _foreground := true
var _retry_dt := 0.0
var _retry_resumed := false
var _restore_retries := true
var _retry_admitted: Callable
var _retry_turn: Callable


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT]:
		_foreground = false
		_retry_dt = 0.0
	elif what in [NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN]:
		if not _foreground:
			_retry_resumed = true
		_foreground = true


func setup(world: Node3D) -> void:
	_beacon = Beacon.new()
	_beacon.name = "StoryStart"
	world.add_child(_beacon)
	_beacon.setup(COLOUR, Color("#26232c"))
	_beacon.visible = false
	if hud != null:
		hud.card_pressed.connect(_on_card)


## Joins a questline (see the header for the def's keys). Returns its index.
func add(def: Dictionary) -> int:
	var d := {"at": Vector2.INF, "hours": Vector2(-1, -1), "days": [], "closed": ["", ""],
			"hello": ["", ""], "who": ["", ""], "colour": COLOUR}
	d.merge(def, true)
	var meet: Callable = d.get("meet", Callable())
	if meet.is_valid() and not d.has("meet_owner"):
		d["meet_owner"] = meet.get_object()  # main.gd wraps `meet` later (the wrapper is Main's): keep the activity
	d["air_ok"] = bool(d.get("air_ok", false)) or str(d.get("id", "")) in AIR_OK
	defs.append(d)
	# Its activity's result card can hand off to the next chapter (activity.gd `hand_off`): GRAJ / PÓŹNIEJ.
	var call: Callable = d.get("call", Callable())
	_wire_handoff(call)
	return defs.size() - 1


func bind_opening(call: Callable) -> void:
	_opening = call
	_wire_handoff(call)
	var opening := call.get_object() if call.is_valid() else null
	if opening != null and "chapter_advanced" in opening:
		opening.chapter_advanced = chapter_finished
	# The chapter's first clear offers the same free-flight control as the HELI chip.
	if opening != null and "fly_now" in opening and hud != null:
		opening.fly_now = hud.vehicle_pressed.emit


func bind_director(director: RefCounted, settings: Object, police: Node) -> void:
	play_block = director.start_blocker
	_retry_admitted = director.may_start
	_retry_turn = director.my_turn
	director.story_retry = retry_chapter
	director.story_owed = owes
	director.caller_admitted = caller_admitted
	clear_skip_miss = director.clear_story_miss
	tester_skip = func() -> bool: return settings != null and settings.test_device
	stall_allowed = func() -> bool: return police == null or not police.chasing()
	skip_block = func(closing: Activity) -> bool:
		if director.slot_blocker(closing) != null:
			return false
		var check: Callable = director.player_world_block
		var block := str(check.call(closing, closing != null)) if check.is_valid() else ""
		return block == "" or (closing != null and block == GROUND_ONLY_BLOCK)


func _wire_handoff(call: Callable) -> void:
	var act := call.get_object() as Activity if call.is_valid() else null
	if act != null:
		act.story_ring_shown = _ring_shown
		act.handoff_to = _handoff
		act.handoff_quests = open_quests
		act.handoff_ready = playable
		act.offer_empty = _offer_empty
		act.story_closed = func(id: String) -> bool:
			return wallet != null and (Activity.QuestBook.is_done(wallet.intro, id) or StoryArc.is_skipped(id, wallet.intro))
		act.story_finished = mark_result.bind(false)
		act.story_gold = mark_result.bind(true)
		act.story_failed = attempt_failed
		act.story_stalled = stall_progress
		act.story_skip = skip_current
		act.story_skip_choice = skip_decision


## The slot may have changed between drawing the button and dispatching the deferred press.
## F 2026-12-20 playtest ("PLAY on the next chapter just starts it abruptly, with no explanation; it should be
## a phone call"): GRAJ opens the next friend's call card (their portrait, the chapter's words, TAKE / NOT
## NOW) instead of answering it unseen straight into the run. A chapter whose call can't ring where the
## player is (DESKA reached from the air: only its `play` starts there) still starts as before.
func _handoff(id: String, now: bool) -> bool:
	var ok := false
	if not now:
		ok = play(id, false)
	else:
		ok = _dispatch(id, false, "handoff", true) or _dispatch(id, true, "handoff")
	if not ok and hud != null:
		var words := Activity.QuestBook.fmt("handoff_blocked", [StoryArc.chapter(id).get("title", ["", ""])])
		hud.toast(words[0], words[1])
	return ok


## Joins the questline of every activity in `acts` that describes its own (`story_def`: drift_event.gd,
## vipkac_shop.gd, vipkac_drop.gd), in their join order, after the defs added so far. One that keeps its
## def (drift_event.gd's `story`) gets it back; asked with `in`, so a missing field is never set blind.
func add_own(acts: Array) -> void:
	for a: Object in acts:
		if not a.has_method("story_def"):
			continue
		var i := add(a.call("story_def"))
		if "story" in a:
			a.set("story", defs[i])


func find(id: String) -> int:
	for i in defs.size():
		if str(defs[i]["id"]) == id:
			return i
	return -1


# --- the rules (static: check_story_quests.gd runs them) ---------------------------------------

## The questline is on the map and the lists now (its `shown`; true without one).
static func shown(def: Dictionary) -> bool:
	var c: Callable = def.get("shown", Callable())
	return not c.is_valid() or bool(c.call())


## Within hours (from, to) that may wrap past midnight; Vector2(-1, -1) is any time.
static func hours_ok(hours: Vector2, hour: float) -> bool:
	if hours.x < 0.0:
		return true
	if hours.x < hours.y:
		return hour >= hours.x and hour < hours.y
	return hour >= hours.x or hour < hours.y


## Open at this hour and weekday (1 Monday .. 7 Sunday): the hours, and the day the night belongs
## to (before noon a wrapped window counts as the day before).
static func open_at(def: Dictionary, hour: float, weekday: int) -> bool:
	var h: Vector2 = def.get("hours", Vector2(-1, -1))
	if not hours_ok(h, hour):
		return false
	var days: Array = def.get("days", [])
	if days.is_empty():
		return true
	var day := weekday
	if h.x > h.y and hour < 12.0:
		day = (weekday + 5) % 7 + 1
	return day in days


## "7:00-22:00" / "czw.-sob. 22:00-6:00": when a questline is open, for its row and closed card.
static func when_text(def: Dictionary, polish: bool) -> String:
	var h: Vector2 = def.get("hours", Vector2(-1, -1))
	if h.x < 0.0:
		return ""
	var t := "%d:00-%d:00" % [int(h.x), int(h.y)]
	var days: Array = def.get("days", [])
	if days.is_empty():
		return t
	var pl := ["pon.", "wt.", "śr.", "czw.", "pt.", "sob.", "niedz."]
	var en := ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
	var names: Array = pl if polish else en
	return "%s-%s %s" % [names[int(days[0]) - 1], names[int(days[-1]) - 1], t]


## The index of the start nearest `at` within `reach` metres (-1 none), skipping `skip` ids.
static func nearest(list: Array, at: Vector2, reach: float, skip := {}) -> int:
	var best := -1
	var best_d := reach
	for i in list.size():
		var p: Vector2 = list[i].get("at", Vector2.INF)
		if p == Vector2.INF or skip.has(str(list[i]["id"])) or not shown(list[i]):
			continue
		var d := at.distance_to(p)
		if d <= best_d:
			best = i
			best_d = d
	return best


## The friend walks up: close enough, slow enough, on the ground.
## Within `quick` m of the start the speed doesn't matter.
static func greet_ready(at: Vector2, start: Vector2, kmh: float, flying: bool, quick := 0.0) -> bool:
	return not flying and start != Vector2.INF and at.distance_to(start) <= GREET_R and (kmh <= GREET_KMH or at.distance_to(start) <= quick)


## How near a start (m) a car at any speed is met: all of GREET_R when the player chose it, else its circle as drawn,
## unless the friend was driven past lately.
func _quick(start: Vector2) -> float:
	if starts == null:
		return 0.0
	return GREET_R if starts.chosen(start) else (CIRCLE_R if starts.fresh(start) else 0.0)


## The map's badges now: [points, colours] of the starts; none in focus (a quest under way).
static func marks(list: Array, in_focus: bool) -> Array:
	var pts := PackedVector2Array()
	var cols := PackedColorArray()
	if not in_focus:
		for d: Dictionary in list:
			var p: Vector2 = d.get("at", Vector2.INF)
			if p != Vector2.INF and shown(d):
				pts.append(p)
				cols.append(d.get("colour", COLOUR))
	return [pts, cols]


## The starts as the map marker registry's STORY marks (map_markers.gd `put_all`, owner "stories";
## TD-13): each in its colour, group "story", with its name and one-line description in the
## language shown, its id (the full map's DETAILS and ROUTE) and "small" for a smaller "!". All of
## them: the rule table hides them on the minimap in quest focus and in the air.
## `map_at` previews a call-only pickup. Only `at` participates in street starts and routing.
static func map_marks(list: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for d: Dictionary in list:
		var p: Vector2 = d.get("map_at", d.get("at", Vector2.INF))
		if p == Vector2.INF or not shown(d):
			continue
		var b: Array = d.get("blurb", ["", ""])
		out.append({"layer": MapMarkers.Layer.STORY, "at": p, "colour": d.get("colour", COLOUR), "group": "story",
				"key": str(d["id"]), "extra": {"id": str(d["id"]), "name": Lang.pick(str(d["pl"]), str(d["en"])),
				"blurb": Lang.pick(str(b[0]), str(b[1])), "small": bool(d.get("small", false))}})
	return out


## The WĄTKI tab's entries (quest_lines.gd): one per questline, action "story", its name (the row
## adds the distance; "open": false dims a questline closed at this hour).
static func entries(list: Array, hour: float, weekday: int) -> Array:
	var out: Array = []
	for d: Dictionary in list:
		if not shown(d):
			continue
		var e := Lines.entry("story_" + str(d["id"]), "story", Lines.Line.STORY, "▶ " + str(d["pl"]), "▶ " + str(d["en"]),
				d.get("at", Vector2.INF), d.get("colour", COLOUR), "story")
		e["story"] = str(d["id"])
		e["open"] = open_at(d, hour, weekday)
		out.append(e)
	return out


## Fixed destinations use the same entry as SHOW ON MAP, including pins from earlier saves.
static func place_entries(list: Array) -> Array:
	var out: Array = []
	for d: Dictionary in list:
		if shown(d):
			var place := Activity.QuestBook.story_place(d)
			if not place.is_empty():
				out.append(place)
	return out


# --- the game -----------------------------------------------------------------------------------

func _now() -> Array:
	return clock.call() if clock.is_valid() else [12.0, 3]


func _process(dt: float) -> void:
	_tick += dt
	if _foreground and not _retry_resumed:
		_retry_dt += dt
	_retry_resumed = false
	if _skip_successor != "" and not hud.card_is(self):
		_skip_handoff_step(_skip_successor, "interrupted", "displaced")
		_skip_successor = ""
	if greeting >= 0:
		_greet_t += dt
		if _greet_t > CARD_LIFE:
			_withdraw("the friend walked off")
		elif hud.has_method("card_is") and not hud.card_is(self):
			_withdraw("the card was taken down or covered")
	if _tick < TICK:
		return
	_tick = 0.0
	var elapsed := _retry_dt
	_retry_dt = 0.0
	step(elapsed)


## The friend's card goes (it ran out, the car left the ring, another card took its place: Astra hunt
## A17, B20-31: the stale greeting blocked every other friend and its yes started the questline where
## the car was by then). The friend greets again after a drive out of the ring and back (LAPSED_R).
func _withdraw(why: String) -> void:
	if greeting < 0:
		return
	var act := _meet_owner(defs[greeting])
	if act != null:
		act.close_offer("expired" if _greet_t >= CARD_LIFE else "displaced", "world")
	_log("%s: %s" % [defs[greeting]["id"], why])
	_greeted[str(defs[greeting]["id"])] = LAPSED_R
	if not hud.has_method("card_is") or hud.card_is(self):
		hud.hide_card()
	greeting = -1


## A friend standing at the car goes when a police chase starts, as a ringing call does (activities.gd
## `chase_started`): a yes would start a chapter under the chase.
func withdraw_friend(why: String) -> void:
	_withdraw(why)


## In the air at the last `owed_tick`: the owed friend can't ring there.
var _owed_in_air := false


## A chapter ended and its next chapter's friend has not phoned yet: every other caller waits. Not in
## the air, where only the flown callers (the rescue line) ring and the friend can't: waiting for him
## there kept the rescue calls away for the whole flight (review 2026-12-21, OP21-B1).
func owes() -> bool:
	return owed != "" and not _owed_in_air and not StoryArc.presented(wallet.intro, owed)


## Airborne side-job friends wait for Bartek even if his offer was already presented.
func tesla_waits() -> bool:
	return wallet != null and StoryArc.next_id(wallet.intro, wallet.jobs) == "tesla" \
			and not wallet.intro.has(StoryArc.STARTED_KEY + "tesla")


## Airborne friends who can replace a rescue wait without reserving its offer slot.
func caller_admitted(a: Activity) -> bool:
	return a == null or not a.early_call or not a.flown or not vehicle.is_valid() \
			or not bool(vehicle.call()[2]) or not tesla_waits()


## Queue the next friend so the caller can save its priority with this chapter's first finish.
func chapter_finished() -> void:
	_seen = StoryArc.recorded_count(wallet.intro, wallet.jobs)
	_refresh_successor()


func mark_result(id: String, gold: bool) -> void:
	if wallet == null:
		return
	var advances := not gold and StoryArc.next_id(wallet.intro, wallet.jobs) == id
	if Activity.QuestBook.mark_result(wallet.intro, id, gold):
		wallet.keep_unset(StoryArc.RERING_KEY + id)
		if not gold:
			StoryArc.defer_napkin(wallet.intro, id)
		if advances:
			chapter_finished()
		wallet.save()


func _refresh_successor() -> void:
	var next := StoryArc.next_id(wallet.intro, wallet.jobs)
	if next == owed:
		return
	if not _queue_owed(next):
		_clear_owed()


## Arm the next friend's call and remember who it is. The caller saves this with the result.
func _queue_owed(id: String) -> bool:
	var i := find(id)
	if i < 0 or not shown(defs[i]) or StoryArc.presented(wallet.intro, id):
		return false
	owed = id
	_owed_in = OWED_CALL
	_owed_left = OWED_MAX
	wallet.set_owed_chapter(id)
	_log("%s: chapter %d's friend phones first" % [id, StoryArc.number(id)])
	return true


## A stale or empty offer still leaves the chapter available by hand.
func _offer_empty(id: String) -> void:
	later(id)


## Release the call priority after the friend rings, starts in person, or runs out of free time.
func _clear_owed() -> void:
	owed = ""
	if wallet != null and wallet.clear_owed_chapter():
		wallet.save()


## The next chapter's call after a chapter's first finish (OWED_CALL), `dt` s after the last look.
## `busy`: a questline or anything else is on; `flying`: in the air (nobody's phone rings there).
func owed_tick(dt: float, busy: bool, flying: bool) -> void:
	_owed_in_air = flying
	if wallet == null or not ("intro" in wallet):
		return
	var n := StoryArc.recorded_count(wallet.intro, wallet.jobs)
	var nxt := StoryArc.next_id(wallet.intro, wallet.jobs)
	if _seen < 0 and wallet.keep.has(Wallet.OWED_CHAPTER_ID_KEY):
		var saved_id: Variant = wallet.keep[Wallet.OWED_CHAPTER_ID_KEY]
		if saved_id is String and nxt != "" and String(saved_id) == nxt and wallet.keep.has(Wallet.OWED_LATER_KEY):
			later(nxt)
		elif saved_id is String and nxt != "" and String(saved_id) == nxt:
			var remaining: Variant = wallet.keep.get(Wallet.OWED_TIME_KEY)
			if _queue_owed(nxt) and remaining is Vector2 and is_finite(remaining.x) and is_finite(remaining.y):
				_owed_in = clampf(remaining.x, 0.0, OWED_CALL)
				_owed_left = clampf(remaining.y, 0.0, OWED_MAX)
				wallet.keep_progress(Wallet.OWED_TIME_KEY, Vector2(_owed_in, _owed_left))
		if owed == "":
			_clear_owed()
	elif _seen >= 0 and n > _seen:  # a chapter played or skipped now, never one a side job implies
		# The opening writes its own completion.
		_refresh_successor()
		wallet.save()
	_seen = n
	if owed == "":
		return
	if nxt != owed or StoryArc.presented(wallet.intro, owed):
		_log("%s: no longer owed" % owed)
		_clear_owed()
		return
	if busy or flying or not bool(free_now.call()):
		return
	_owed_left -= dt
	if _owed_left <= 0.0:
		_log("%s: its call never rang, the others may ring" % owed)
		later(owed)
		return
	_owed_in -= dt
	if _owed_in <= 0.0 and not _dispatch(owed, false, "call"):
		_owed_in = OWED_RETRY
	if owed != "":
		wallet.keep_progress(Wallet.OWED_TIME_KEY, Vector2(maxf(0.0, _owed_in), _owed_left))


## The gate for an automatic chapter call. The owed call (the next friend after a chapter's first
## finish, F 2026-12-03 "after a chapter the next friend calls first") is the story's handoff, not
## an ambient friend's call: it rings by the ringing card's own rule (`ring_ok`, as the re-rings and
## Kebabulo's invites do), on ground and free play (`owed_tick`), never by the friends' pacing
## (`call_ok`: CALL_QUIET 45 s after any run ended, CALL_SETTLE 15 s, OFFER_SPACING 25 s after the
## last card, CALL_GAP 150 s after the last call). F 2026-12-21 (build 21): out of Smoła's room the
## pacing kept Darek's call back past half a minute, and he quit thinking nothing comes next.
func _call_admitted(id: String, act: Activity) -> bool:
	if id == owed:
		return hud == null or not hud.has_method("ring_ok") or bool(hud.ring_ok())
	return act._call_gate()


## Save exposure and retry state at the visible ring, once per presentation.
func _ring_shown(act: Activity) -> void:
	var id := act.invitation_id()
	if wallet == null:
		StoryArc.present(act.wallet, id)
		return
	if StoryArc.number(id) == 0:
		return
	wallet.hold_save()
	var key := StoryArc.RERING_KEY + id
	if act.call_origin == Activity.CallOrigin.AUTO and id in RERING_CHAPTERS \
			and not StoryArc.presented(wallet.intro, id) and _can_retry(id):
		wallet.keep_set(key, {"left": RERING, "n": 0})
	elif act.call_origin == Activity.CallOrigin.RETRY:
		var state := _retry_state(id)
		if not state.is_empty():
			var n := int(state.n) + 1
			wallet.keep_set(key, {"left": RERING, "n": n} if n < RERING_MAX else null)
	StoryArc.present(wallet, id)
	if id == owed:
		_clear_owed()
	wallet.release_save()


func _can_retry(id: String) -> bool:
	return StoryArc.next_id(wallet.intro, wallet.jobs) == id and not wallet.intro.has(StoryArc.STARTED_KEY + id) \
			and int(wallet.intro.get(StoryArc.RUN_KEY + id, 0)) == 0 \
			and (id != StoryArc.TAJNY_KEY or int(wallet.intro.get(id, 0)) == 0)


func _retry_state(id: String) -> Dictionary:
	var state: Variant = wallet.keep.get(StoryArc.RERING_KEY + id)
	if state is Dictionary:
		var left: Variant = state.get("left")
		var n: Variant = state.get("n")
		if (left is int or left is float) and is_finite(float(left)) and float(left) >= 0.0 and float(left) <= RERING \
				and n is int and n >= 0 and n < RERING_MAX:
			return state
	return {}


## Before competing for the slot, discard stale or malformed saved entitlements.
func _load_retries() -> void:
	_restore_retries = false
	wallet.hold_save()
	for key: String in wallet.keep.keys():
		if not key.begins_with(StoryArc.RERING_KEY):
			continue
		var id := key.trim_prefix(StoryArc.RERING_KEY)
		if id not in RERING_CHAPTERS or _retry_state(id).is_empty() or not _can_retry(id) \
				or not StoryArc.presented(wallet.intro, id):
			wallet.keep_set(key, null)
	wallet.release_save()


## The director sees due retries in the same slot and priority order as waiting callers.
func retry_chapter(act: Activity) -> String:
	if wallet == null or not _foreground or not act.idle():
		return ""
	for id: String in RERING_CHAPTERS:
		var state := _retry_state(id)
		if state.is_empty() or float(state.left) > 0.0 or act != _chapter_activity(id):
			continue
		if _can_retry(id) and StoryArc.presented(wallet.intro, id) and _retry_gate(act) and _resolve(id, false).is_valid():
			return id
	return ""


func _retry_gate(act: Activity) -> bool:
	return hud != null and (not hud.has_method("ring_ok") or hud.ring_ok()) \
			and _retry_admitted.is_valid() and bool(_retry_admitted.call(act, true))


## Only eligible foreground time moves the retry clock. Normal wallet writes carry its progress.
func retry_tick(dt: float, busy: bool, flying: bool) -> void:
	if wallet == null:
		return
	if _restore_retries:
		_load_retries()
	if dt <= 0.0 or not _foreground or busy or flying:
		return
	for id: String in RERING_CHAPTERS:
		var state := _retry_state(id)
		if state.is_empty() or not _can_retry(id):
			continue
		var act := _chapter_activity(id)
		if act == null or not act.idle() or not _retry_gate(act):
			continue
		var left := maxf(0.0, float(state.left) - dt)
		if left != float(state.left):
			wallet.keep_progress(StoryArc.RERING_KEY + id, {"left": left, "n": state.n})
		if left > 0.0 or not _retry_turn.is_valid() or not bool(_retry_turn.call(act, id)):
			continue
		var call := _resolve(id, false)
		if call.is_valid():
			act.call_origin = Activity.CallOrigin.RETRY
			if not bool(call.call()):
				act.call_origin = Activity.CallOrigin.AUTO


## The slow part: invitation clocks, the beacon at the nearest start, the friend walking up.
func step(elapsed := TICK) -> void:
	if not vehicle.is_valid():
		return
	var v: Array = vehicle.call()
	var p: Vector3 = v[0]
	var at := Vector2(p.x, p.z)
	var flying := bool(v[2])
	if _restore_greeting and wallet != null:
		_restore_greeting = false
		# A presented chapter leaves the next move to the player when they resume near its start.
		var id := StoryArc.next_id(wallet.intro, wallet.jobs)
		var i := find(id)
		if i >= 0 and StoryArc.presented(wallet.intro, id) and at.distance_to(defs[i]["at"]) <= REARM_R:
			_greeted[id] = REARM_R
	if greeting >= 0 and (flying or at.distance_to(defs[greeting]["at"]) > GREET_R + LEAVE_M):
		_withdraw("took off" if flying else "the car left the ring")  # code review 13 Dec: no walk-up offer in the air
	for id: String in _greeted.keys():
		var k := find(id)
		if k < 0 or at.distance_to(defs[k]["at"]) > float(_greeted[id]):
			_greeted.erase(id)
	var running := false
	for d: Dictionary in defs:
		var b: Callable = d.get("busy", Callable())
		var on := b.is_valid() and bool(b.call())
		if on:
			running = true
		var id := str(d["id"])
		if on != bool(_was_busy.get(id, false)):
			_was_busy[id] = on
			# A run the player dropped (or that failed) re-arms on a fresh entry into the ring (B20-31:
			# "sometimes the mission cannot be picked up again" meant 80 m away and back); a finished
			# one keeps REARM_R, so a replay stays a choice and never a tap at the finish line.
			var r := REARM_R if on or _ended_done(d) else LAPSED_R
			_greeted[id] = r
			_log("%s: its run %s, the friend greets again past %.0f m" % [id, "started" if on else "ended", r])
	var any_busy := focus or running
	retry_tick(elapsed, any_busy, flying)
	_spot_tick(at, float(v[1]), flying, any_busy)
	if defs.is_empty():
		return
	owed_tick(TICK, any_busy, flying)
	var locked := {}
	if wallet != null:
		var current := StoryArc.next_id(wallet.intro, wallet.jobs)
		for id: String in StoryArc.ids():
			if id != current:
				locked[id] = true
	var wish := str(start_wish.call()) if start_wish.is_valid() else ""
	var requested := wish != ""
	var near := -1
	if not running and not flying:
		if requested and (admitted(wish) or admitted(wish, true)):
			var picked := find(wish)
			if picked >= 0 and shown(defs[picked]):
				near = picked
		elif not requested and not focus:
			near = nearest(defs, at, BEACON_R, locked)
	var beacon := near if near >= 0 and at.distance_to(defs[near]["at"]) <= BEACON_R else -1
	if beacon != _beacon_at:
		_beacon_at = beacon
		if beacon >= 0:
			var s: Vector2 = defs[beacon]["at"]
			var y: float = ground.call(s.x, s.y) if ground.is_valid() else p.y
			# The main mission's start stands out: gold like its spot on both maps, and a higher wall.
			var main_start: bool = str(defs[beacon]["id"]) in StoryArc.ids()
			_beacon.recolour(MainLine.COLOUR if main_start else defs[beacon]["colour"])
			_beacon.tall = main_start
			_beacon.place(Vector3(s.x, y, s.y), CIRCLE_R)
		else:
			_beacon.visible = false
	if greeting >= 0 or near < 0 or (starts != null and starts.elsewhere(defs[near]["at"], at, "story")):
		return
	if not requested and _greeted.has(str(defs[near]["id"])):
		_note_wait(str(defs[near]["id"]), "greeted already, drive %.0f m away to re-arm" % float(_greeted[str(defs[near]["id"])]), at, defs[near]["at"])
		return
	if not greet_ready(at, defs[near]["at"], float(v[1]), flying, _quick(defs[near]["at"])):
		return
	if automatic_call.is_valid() and not bool(automatic_call.call(_meet_owner(defs[near]))):
		return
	var use_player_gate := requested and play_block.is_valid()
	var block := str(play_block.call(_meet_owner(defs[near]))) if use_player_gate else ""
	if block != "" or (not use_player_gate and not bool(free_now.call())):
		if log_on and (use_player_gate or why_blocked.is_valid()):
			var why := block if use_player_gate else str(why_blocked.call())
			if why != _last_why:
				_last_why = why
				print("stories: %s: the friend waits, blocked by: %s" % [defs[near]["id"], why])
		return
	var idle: Callable = defs[near].get("idle", Callable())
	if idle.is_valid() and not bool(idle.call()):
		_note_wait(str(defs[near]["id"]), "the questline's own state is not idle", at, defs[near]["at"])
		return
	_greet(near, requested and admitted(wish, true))


## The questline's activity ended its last run done (not dropped, failed or timed out); true when
## it can't tell (no activity behind the def).
static func _ended_done(d: Dictionary) -> bool:
	var b: Callable = d.get("busy", Callable())
	var act: Object = b.get_object() if b.is_valid() else null
	if act == null or not ("end_how" in act):
		return true
	return str(act.end_how) == "done"


## --stories-log: the friend waits near their start because of `why` (printed when the reason changes).
func _note_wait(id: String, why: String, at: Vector2, start: Vector2) -> void:
	if not log_on or not greet_ready(at, start, 0.0, false) or why == _last_why:
		return
	_last_why = why
	print("stories: %s: the friend waits, blocked by: %s" % [id, why])


## The activity that owns a questline's greeting. main.gd wraps `meet` in its own lambda (the rescue call put
## off first), whose object is Main, so the wiring stores the owner as `meet_owner` (code review 13 Dec: the
## greeting's shown / accepted / refused events were lost to the wrapper).
func _meet_owner(d: Dictionary) -> Activity:
	var kept := d.get("meet_owner") as Activity
	if kept != null:
		return kept
	var meet: Callable = d.get("meet", Callable())
	return meet.get_object() as Activity if meet.is_valid() else null


## The friend walks up and talks (no phone): the questline's offer, or when to come back.
func _greet(i: int, replaying := false) -> void:
	var d := defs[i]
	_greeted[str(d["id"])] = REARM_R
	if starts != null:
		starts.rest(d["at"])
	greeting = i
	_greet_t = 0.0
	_greeting_replay = replaying
	var c := _now()
	var who: Array = d["who"]
	var title_pl := "👋 %s" % str(who[0]).to_upper()
	var title_en := "%s, in person" % who[1]
	var open := open_at(d, float(c[0]), int(c[1]))
	var actionable := open or jumps(d, skip_to.is_valid())
	if actionable:
		var hello: Array = d["hello"]
		var pl := str(hello[0])
		var en := str(hello[1])
		if not open:  # F 2026-11-22: taken by day, the clock skips to its hour on the tap
			var later: Array = _later_words(d)
			pl = "%s\n%s" % [pl, later[0]]
			en = "%s\n%s" % [en, later[1]]
		hud.show_side_card(title_pl, pl, PackedStringArray(Activity.OFFER_BUTTONS),
				d["colour"], title_en, en, false, str(who[1]))
		_own()
		_log("%s: %s walks up (%s)" % [d["id"], who[1], "open" if open else "closed, the clock jumps on yes"])
	else:
		var closed: Array = d["closed"]
		var pl := "%s (%s)" % [closed[0], when_text(d, true)]
		var en := "%s (%s)" % [closed[1], when_text(d, false)]
		hud.show_side_card(title_pl, pl, closed_buttons(d, skip_to.is_valid()), d["colour"], title_en, en, false, str(who[1]))
		_own()
		_log("%s: %s walks up (closed now)" % [d["id"], who[1]])
	if hud.has_method("card_is") and hud.card_is(self):
		if actionable:
			later(str(d["id"]))
		var act := _meet_owner(d)
		if act != null:
			act.offer_step("meet", "shown", "world")
	if auto_yes:
		get_tree().create_timer(1.0).timeout.connect(func() -> void:
			if greeting == i:
				hud.card_pressed.emit(0))


## Outside its hours the friend still says hello with WCHODZĘ and the tap skips the clock to the
## opening hour (F 2026-11-22: "if I drive up by day I can still take it, the time changes", for
## every questline with hours, not only the night meet). A def may opt out with "jump": false;
## without a clock to skip (`can_skip` false) it only says when to come back.
static func jumps(def: Dictionary, can_skip: bool) -> bool:
	return bool(def.get("jump", true)) and can_skip and open_hour(def) >= 0.0


## The hello's extra line outside the hours: "O 21:00? Powiedz tak, a zegar przeskoczy." [pl, en]
## (the quest book's `hello_later`; a night friend's call by day says `call_night`).
static func _later_words(def: Dictionary) -> Array:
	return Activity.QuestBook.fmt("hello_later", ["%d:00" % int(open_hour(def))])


## The hour a closed questline opens (a few minutes past its first hour, so the clock is inside the
## window), -1 for one open any time.
static func open_hour(def: Dictionary) -> float:
	var h: Vector2 = def.get("hours", Vector2(-1, -1))
	return -1.0 if h.x < 0.0 else fmod(h.x + 0.05, 24.0)


## The fixed look (time_of_day.gd NAMES) whose light fits `hour`: the jump to a night quest's
## opening hour turns the city dark too.
static func look_for(hour: float) -> String:
	return GameTime.look_for(hour)  # the time owner's (F 2026-11-19)


## The closed card's buttons: wait for the opening hour (when the clock can jump) or just OK.
static func closed_buttons(def: Dictionary, can_skip: bool) -> PackedStringArray:
	if not can_skip or open_hour(def) < 0.0:
		return PackedStringArray(["OK|OK"])
	var at := "%d:00" % int(open_hour(def))
	return PackedStringArray(["CZEKAM DO %s|WAIT TILL %s" % [at, at], "NIE TERAZ|NOT NOW"])


## The greeting's card is ours: its buttons come to `card_pressed` only, never another card's (Astra
## hunt, B20-31: a card that replaced the greeting started the questline with its own button).
func _own() -> void:
	if hud.has_method("own_card"):
		hud.own_card(self)


## The HUD's call for the card we own (hud.gd `_press_card`).
func card_pressed(index: int) -> void:
	if _skip_successor != "" and hud.card_is(self):
		var next := _skip_successor
		_skip_successor = ""
		hud.hide_card()
		_skip_handoff_step(next, "play" if index == 0 else "later", "accepted" if index == 0 else "refused")
		if index == 0:
			_handoff.call_deferred(next, true)
		return
	_on_card(index)


func _on_card(index: int) -> void:
	if greeting < 0 or (hud.has_method("card_is") and not hud.card_is(self)):
		return
	if vehicle.is_valid():  # took off, or was moved off (a map teleport), between the card and the tap
		var now: Array = vehicle.call()
		var from := Vector2(now[0].x, now[0].z)
		if bool(now[2]) or from.distance_to(defs[greeting]["at"]) > GREET_R + LEAVE_M:
			_withdraw("took off" if bool(now[2]) else "the car left the ring")
			return
	var d := defs[greeting]
	if not admitted(str(d.id), _greeting_replay):
		_withdraw("chapter changed")
		return
	var c := _now()
	var open := open_at(d, float(c[0]), int(c[1]))
	greeting = -1
	hud.hide_card()
	if not open and index == 0 and skip_to.is_valid() and open_hour(d) >= 0.0:
		# CZEKAM DO ...: the clock jumps to the opening hour, then the quest starts as WCHODZĘ.
		open = bool(skip_to.call(open_hour(d)))
		_log("%s: waited till %.2f (%s)" % [d["id"], open_hour(d), "open" if open else "still closed"])
	var act := _meet_owner(d)
	if act != null:
		if open and index == 0:
			act.intent = "replay" if _greeting_replay else ("auto" if auto_yes else "meet")
		else:
			act.close_offer("refused" if index != 0 else "blocked", "tap")
	if open and index == 0:
		var meet: Callable = d.get("meet", Callable())
		var ok := meet.is_valid() and bool(meet.call())
		if act != null and not ok:
			act.close_offer("blocked", act.intent)
			act.intent = ""
		_log("%s: started in person (%s)" % [d["id"], "ok" if ok else "refused"])
		if ok and d["id"] == owed:
			_clear_owed()
	else:
		_log("%s: not now" % d["id"])


## One lookup for QUESTS, the phone and every chapter card. Preview is side-effect free.
## CALL may put an unanswered ring aside. PLAY needs the slot free after the closing result.
func _resolve(id: String, playing: bool, closing: Activity = null, offer := false, replaying := false) -> Callable:
	if not admitted(id, replaying):
		return Callable()
	var call := Callable()
	var air_ok := false  # a chapter that may start from the air (DESKA: the helicopter lands by the court)
	if id == StoryArc.TAJNY_KEY:
		if not _opening.is_valid() or (opening_available.is_valid() and not opening_available.call()):
			return Callable()
		var opening := _opening.get_object()
		if replaying:
			call = Callable(opening, "replay_call")
		elif opening.active:
			call = _opening
		else:
			return Callable()
	else:
		var i := find(id)
		if i < 0 or not shown(defs[i]):
			return Callable()
		var def := defs[i]
		call = def.get("call", Callable())
		if playing:
			call = def.get("play", call)
			air_ok = bool(def.get("air_ok", false))
		var idle: Callable = defs[i].get("idle", Callable())
		if idle.is_valid() and not bool(idle.call()):
			return Callable()
		var ready: Callable = defs[i].get("ready", Callable())
		if ready.is_valid() and not bool(ready.call()):
			return Callable()
	var flying := vehicle.is_valid() and bool(vehicle.call()[2])
	var act := call.get_object() as Activity if call.is_valid() else null
	air_ok = air_ok or (act != null and act.flown)  # a mission that is flown is asked for from the air too
	if not call.is_valid() or talking() or (not air_ok and flying):
		return Callable()
	if act != null and not act.idle():
		return Callable()
	if (closing == null or not play_block.is_valid()) and str(start_block.call()) != "":
		return Callable()
	if (playing or offer) and play_block.is_valid() and str(play_block.call(act, closing, true, air_ok)) != "":
		return Callable()
	return call


func playable(id: String, closing: Activity = null) -> bool:
	return _resolve(id, true, closing).is_valid()


func admitted(id: String, replaying := false) -> bool:
	if wallet == null:
		return not replaying
	return StoryArc.admits(id, wallet.intro, wallet.jobs, replaying)


func replay(id: String) -> bool:
	return _dispatch(id, true, "replay")


## QUESTS calls the friend. The opening may already have a saved run to resume.
func start(id: String) -> bool:
	if admitted(id, true):
		return _dispatch(id, false, "replay", true)
	return callback(id, "quests") if StoryArc.number(id) > 0 else _dispatch(id, false)


## PLAY NOW's START on a friend with no place to meet (play_start.gd): their offer card at once, no ringing phone
## (Kebabulo's: FLY or DRIVE). `resume`: a chapter left in the middle goes on where it stopped (`go_on`).
func play_now(id: String, resume := false) -> bool:
	if admitted(id, true):
		return start(id)
	var act := _chapter_activity(id)
	if resume and act != null and act.has_method("go_on"):
		return _resolve(id, true).is_valid() and bool(act.call("go_on"))
	return _dispatch(id, false, "play_now", true)


## CALL shows the shared ring card. RETRY and RESUME retain their direct-offer path.
func callback(id: String, source := "phone") -> bool:
	var resume: bool = wallet != null and (wallet.intro.has(StoryArc.STARTED_KEY + id) \
			or Activity.QuestBook.cut_short(wallet.intro, id) or (id == StoryArc.TAJNY_KEY and int(wallet.intro.get(id, 0)) > 0))
	return _dispatch(id, false, source, true, not resume)


func _chapter_time(id: String) -> void:
	var hour := StoryArc.hour(id)
	if hour >= 0.0 and StoryArc.number(id) > 1 and skip_to.is_valid():
		skip_to.call(hour)


func play(id: String, now := true) -> bool:
	if not now:
		later(id)
		return true
	return _dispatch(id, true, "phone")


## PLAY is one tap. A checkpoint that went straight to RUN has already consumed the tap.
func _dispatch(id: String, playing: bool, source := "quests", offer := false, player_ring := false) -> bool:
	var call := _resolve(id, playing, null, offer, source == "replay")
	if not call.is_valid():
		return false
	var act := call.get_object() as Activity
	if source == "call" and (not StoryArc.may_invite(wallet, id) or (act != null and not _call_admitted(id, act))
			or (automatic_call.is_valid() and not bool(automatic_call.call(act)))):
		return false
	if act != null:
		act.intent = "" if source == "call" else source
		act.call_origin = Activity.CallOrigin.PLAYER if player_ring else Activity.CallOrigin.AUTO  # RESUME, RETRY and replay keep their own refusal hooks
		act.quiet_ring = playing or (offer and not player_ring)
	var ok := bool(call.call())
	if act != null:
		act.quiet_ring = false
		if ok and act.phase == Activity.Phase.RING:
			if playing:
				ok = act.answer_now(_chapter_time.bind(id))
			elif offer:
				if not player_ring:
					ok = act.open_offer_now()
				if ok:
					act.before_accept = _chapter_time.bind(id)
		if not ok:
			act.intent = ""
			if act.idle():
				act.call_origin = Activity.CallOrigin.AUTO
	if ok and id == owed and (act == null or act.phase != Activity.Phase.RING):
		_clear_owed()
	# OFFER: a chapter that has a choice to make shows its card (tajny_klient.gd: fly or drive to Kemal's)
	return ok and (not playing or act == null or act.phase in [Activity.Phase.RUN, Activity.Phase.OFFER])


## A visible handoff or an expired delivery window leaves persistent manual access.
func later(id: String) -> void:
	if wallet == null or id == "" or StoryArc.next_id(wallet.intro, wallet.jobs) != id:
		return
	wallet.hold_save()
	StoryArc.present(wallet, id)
	if owed == id or str(wallet.keep.get(Wallet.OWED_CHAPTER_ID_KEY, "")) == id:
		_clear_owed()
	wallet.release_save()


func _chapter_activity(id: String) -> Activity:
	var i := find(id)
	var call: Callable = _opening if id == StoryArc.TAJNY_KEY else (defs[i].get("call", Callable()) if i >= 0 else Callable())
	return call.get_object() as Activity if call.is_valid() else null


func _event(name_: String, fields: Dictionary) -> void:
	if track.is_valid():
		track.call(name_, fields)


func skip_decision(id: String, decision: String, surface: String) -> void:
	_event("chapter_skip_decision", {"id": id, "decision": decision, "surface": surface})


func _offer_skip(id: String, reason: String) -> void:
	wallet.mark_intro(StoryArc.ELIGIBLE_KEY + id)
	_event("chapter_skip_offered", {"id": id, "reason": reason, "failures": int(wallet.intro.get(StoryArc.FAILURES_KEY + id, 0)),
			"stalled_s": int(int(wallet.intro.get(StoryArc.STALLED_KEY + id, 0)) / 1000.0)})


## The boat owns round boundaries. AGAIN can start a new round inside one activity run.
func attempt_failed(act: Activity, reason: String, seconds: float) -> bool:
	var id := act.run_story
	if id != "boat" or wallet == null or not admitted(id) or act.result != Activity.Result.NONE:
		return false
	var count: int = wallet.count_chapter_failure(id)
	_event("chapter_attempt_failed", {"id": id, "phase": "race", "reason": reason,
			"failures": count, "active_s": int(seconds)})
	if count >= BOAT_FAILURES and not wallet.intro.has(StoryArc.ELIGIBLE_KEY + id):
		_offer_skip(id, "failures")
		return true
	wallet.save()
	return false


## Called only during controllable boat gameplay. Normal wallet flushes carry elapsed progress.
func stall_progress(act: Activity, delta_ms: int, checkpoint: bool) -> void:
	var id := act.run_story
	if id != "boat" or wallet == null or not admitted(id) or wallet.intro.has(StoryArc.ELIGIBLE_KEY + id):
		return
	if not checkpoint and (not _foreground or (stall_allowed.is_valid() and not stall_allowed.call())):
		return
	var ms: int = wallet.chapter_stall_progress(id, delta_ms, checkpoint)
	if ms >= BOAT_STALL_MS:
		_offer_skip(id, "stalled")


## The displayed ticket captures the exact run, or 0 for a chapter with no live run.
func skip_attempt(id: String, surface := "phone") -> int:
	if wallet == null or StoryArc.number(id) == 0 or not admitted(id) or talking():
		return -1
	if opening_available.is_valid() and not opening_available.call():
		return -1
	var act := _chapter_activity(id)
	var running := act != null and act.phase == Activity.Phase.RUN
	var eligible: bool = wallet.intro.has(StoryArc.ELIGIBLE_KEY + id)
	if not eligible and (not tester_skip.is_valid() or not tester_skip.call()):
		return -1
	if act != null and not running and not act.idle():
		return -1
	if running and (act.replay_run or (act.invitation_id() if id == StoryArc.TAJNY_KEY else act.run_story) != id):
		return -1
	if surface == "result" and (id != "boat" or not running):
		return -1
	if hud != null and (hud.card_showing() or (hud.has_method("call_showing") and hud.call_showing())):
		return -1
	if skip_block.is_valid() and not skip_block.call(act if running else null):
		return -1
	return act.run_serial if running else 0


func skip_current(id: String, attempt: int, surface := "phone") -> bool:
	if attempt < 0 or skip_attempt(id, surface) != attempt:
		skip_decision(id, "blocked", surface)
		return false
	var retire := Callable()
	match id:
		StoryArc.TAJNY_KEY:
			var opening: GDScript = load("res://scripts/tajny_klient.gd")
			retire = func(intro: Dictionary, keep: Dictionary) -> void: opening.retire_checkpoint(intro, keep)
		"padel":
			var padel: GDScript = load("res://scripts/trend_job.gd")
			retire = func(intro: Dictionary, keep: Dictionary) -> void: padel.retire_padel_checkpoint(intro, keep)
		"meet":
			retire = func(_intro: Dictionary, _keep: Dictionary) -> void:
				wallet.clear_meet_night()
				wallet.clear_meet_rematch()
	if not wallet.commit_chapter_skip(id, retire):
		skip_decision(id, "blocked", surface)
		if hud != null:  # A held save refuses the write: say so, the player can tap again.
			var refused := PhoneRules.words("story_skip_blocked")
			hud.toast(refused[0], refused[1])
		return false
	_seen = StoryArc.recorded_count(wallet.intro, wallet.jobs)
	owed = ""
	var next := StoryArc.next_id(wallet.intro, wallet.jobs)
	if wallet.keep.get(Wallet.OWED_CHAPTER_ID_KEY) == next:
		_queue_owed(next)
	var act := _chapter_activity(id)
	if id == StoryArc.TAJNY_KEY and act != null and act.has_method("chapter_skipped"):
		act.call("chapter_skipped")
	elif attempt > 0:
		act.finish("skipped")
	if clear_skip_miss.is_valid():
		clear_skip_miss.call(id)
	skip_decision(id, "confirm", surface)
	_event("chapter_skipped", {"id": id, "successor": next if next != "" else "none", "cleared": StoryArc.cleared_count(wallet.intro, wallet.jobs)})
	_skip_handoff.call_deferred(next)
	return true


func _skip_handoff(next: String) -> void:
	if hud == null or hud.card_showing() or next != StoryArc.next_id(wallet.intro, wallet.jobs):
		return
	if next == "":
		var ended := PhoneRules.words("story_ended")
		var counts := [StoryArc.done_count(wallet.intro, wallet.jobs), StoryArc.ids().size()]
		hud.toast(ended[0] % counts, ended[1] % counts)
		return
	if not playable(next):
		return
	var friend: Array = StoryArc.chapter(next).friend
	var words := PhoneRules.words("story_skip_next")
	var buttons := PackedStringArray([PhoneRules.button("story_continue"), PhoneRules.button("story_defer")])
	hud.show_card(PhoneRules.words("story_skipped")[0], words[0] % friend[0], buttons, UiKit.GOLD, false,
			PhoneRules.words("story_skipped")[1], words[1] % friend[1])
	hud.own_card(self)
	if hud.card_is(self):
		_skip_successor = next
		later(next)
		_skip_handoff_step(next, "shown", "shown")


func _skip_handoff_step(id: String, action: String, decision: String) -> void:
	_event("handoff", {"chapter": id, "action": action, "origin": "skip"})
	_event("offer_decision", {"chapter": id, "phase": "handoff", "decision": decision,
			"source": "handoff", "origin": "skip", "deliberate": decision in ["accepted", "refused"]})


func replay_rows() -> Array[Dictionary]:
	var rows := StoryArc.rows(wallet.intro, wallet.jobs)
	for row: Dictionary in rows:
		row["playable"] = row.cleared and _resolve(row.id, true, null, false, true).is_valid()
	return rows


## The phone keeps its own first row through another job, destination or a temporary gate.
func phone_story(reason: Array, missed: Array) -> Dictionary:
	var id := StoryArc.next_id(wallet.intro, wallet.jobs)
	var total := StoryArc.ids().size()
	if id == "":
		return {"id": "", "n": total, "of": total, "action": "complete", "earned": StoryArc.done_count(wallet.intro, wallet.jobs)}
	var chapter := StoryArc.chapter(id)
	var act := _chapter_activity(id)
	var action := "call"
	var text := StoryArc.hook(id, "sms" if StoryArc.presented(wallet.intro, id) else "opening", wallet.intro)
	if text.is_empty():
		text = StoryArc.hook(id, "sms")
	var blocked := reason
	var reason_key := ""
	var flying := vehicle.is_valid() and bool(vehicle.call()[2])
	if act != null and act.phase == Activity.Phase.RUN and act.invitation_id() == id:
		action = "route"
		text = []
	elif not reason.is_empty():
		action = "blocked"
	elif flying and (act == null or not act.flown):
		action = "blocked"
		reason_key = "story_land"
	elif not _resolve(id, false, null, true).is_valid():
		action = "blocked"
		# Say what is in the way when it is something the player can finish.
		reason_key = "story_busy" if talking() or (act != null and not act.idle()) else "chapter_blocked"
	elif id == StoryArc.TAJNY_KEY and int(wallet.intro.get(id, 0)) > 0:
		action = "resume"
	elif Activity.QuestBook.cut_short(wallet.intro, id):
		action = "resume"
	elif wallet.intro.has(StoryArc.STARTED_KEY + id):
		action = "retry"
	elif StoryArc.presented(wallet.intro, id):
		action = "callback"
	return {"id": id, "n": StoryArc.number(id), "of": total, "title": chapter.title, "friend": chapter.friend,
			"text": text, "reason": blocked, "reason_key": reason_key, "action": action,
			"resumes": act != null and act.resume_due,
			"skip_attempt": skip_attempt(id),
			"missed": missed.any(func(e: Dictionary) -> bool: return e.get("story", "") == id)}


## Cheap visibility gate for optional prompts. Start restrictions never hide a chapter.
func has_guidance() -> bool:
	if wallet == null:
		return false
	var id := StoryArc.next_id(wallet.intro, wallet.jobs)
	if id == StoryArc.TAJNY_KEY:
		return _opening.is_valid() and bool(_opening.get_object().active)
	var i := find(id)
	return i >= 0 and shown(defs[i])


## One preview for the map, phone and receipts. An absent chapter has no recommendation.
## A temporary start gate changes the action while keeping the chapter on screen.
func next_guidance(closing: Activity = null, held := false, missed := false) -> Dictionary:
	if wallet == null:
		return {}
	var id := StoryArc.next_id(wallet.intro, wallet.jobs)
	var i := find(id)
	var at := Vector2.INF
	if id == StoryArc.TAJNY_KEY:
		if not _opening.is_valid() or not _opening.get_object().active:
			return {}
	elif i < 0 or not shown(defs[i]):
		return {}
	else:
		at = defs[i].get("at", Vector2.INF)
	var action := "play"
	if held or not playable(id, closing):
		action = "blocked"
	elif id == StoryArc.TAJNY_KEY and int(wallet.intro.get(id, 0)) == 0:
		action = "call"
		if missed:
			action = "callback"
	var c := StoryArc.chapter(id)
	return {"id": id, "n": StoryArc.number(id), "of": StoryArc.ids().size(), "title": c.title,
			"friend": c.friend, "at": at, "action": action}


## Redraws query the same chapter four times a second. Only its action may have changed.
var _line_id := ""
var _chapter_line: Array = []


func _line_for(g: Dictionary) -> Array:
	if g.id != _line_id:
		_line_id = g.id
		_chapter_line = Activity.QuestBook.fmt("star_chapter", [g.title, g.friend])
	return _chapter_line


## An ordinary receipt names the next chapter without accepting a new job.
func receipt_line(closing: Activity) -> Array:
	var g := next_guidance(closing)
	if g.is_empty():
		return []
	return _line_for(g)


## The map can show a chapter without inventing a destination or promising a call.
func star_facts(busy: bool, held := false) -> Dictionary:
	var g := next_guidance(null, held)
	if g.is_empty():
		return {}
	return {"story_next": g.id, "story_n": g.n, "story_line": _line_for(g), "story_at": _gold_at(g), "busy": busy}


## Where a chapter that starts with a call has its gold spot: its friend's activity says (`gold_spot`:
## Kemal's kerb, the dead TESŁO's lane). The def keeps no `at`, so nobody walks up there; the friend rings
## when the player stops on it (`_spot_tick`).
func _gold_at(g: Dictionary) -> Vector2:
	if g.at != Vector2.INF:
		return g.at
	var act := _chapter_activity(g.id)
	return act.gold_spot() if act != null and act.has_method("gold_spot") else Vector2.INF


## A gold spot must answer: the player who stops on a call chapter's spot gets that friend's call, as
## CALL BACK in the phone does. Once per arrival (LEAVE again past REARM_R).
var _spot_armed := ""

func _spot_tick(at: Vector2, kmh: float, flying: bool, busy: bool) -> void:
	var g := next_guidance()
	if g.is_empty() or g.at != Vector2.INF:
		_spot_armed = ""
		return
	var spot := _gold_at(g)
	if spot == Vector2.INF:
		return
	if at.distance_to(spot) > REARM_R:
		_spot_armed = g.id
	elif _spot_armed == g.id and not busy and greet_ready(at, spot, kmh, flying) and bool(free_now.call()) \
			and callback(g.id, "spot"):
		_spot_armed = ""


## True while the friend talks in person (the card is ours).
func talking() -> bool:
	return greeting >= 0


func _log(s: String) -> void:
	if log_on:
		print("stories: " + s)
