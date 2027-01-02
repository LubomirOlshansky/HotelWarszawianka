extends Node
## The activity kit's base class (tech-debt TD-1; TD-2 the target and TD-16 the card's owner are
## parts of it).
##
## An activity is one thing the player does from a call (or a meeting) to a result card: a tour,
## a job, a race. Before the kit each of the 15 had its own copy of the same parts; here they are
## once:
##   - the phases: IDLE, RING (the phone rings; the player is still free), OFFER (the offer card
##     is up), RUN (under way: the subclass's own stages);
##   - the call's clock (the first call, the wait between calls, the hours) and the card's life;
##   - the cards: a card this activity shows is its own, and the HUD sends its buttons here only
##     (`hud.own_card`), so nothing asks "was that my card?"; it takes down only its own card, and
##     puts a card of the run back if something else took it down;
##   - the target: `set_target` places the beacon, and the arrow, the metres, the minimap and the
##     stop assist read it through the director; ending clears it;
##   - the ✕, the autopilot's taps and the log;
##   - the end: `_end` takes down the status line, the card and the target, whatever the subclass
##     was doing, and starts the wait for the next call.
## The director (activities.gd) knows which activity is on and who may start.
##
## A subclass gives the words (`_call_card`, `_offer_card`, `_refused`) and the play (`_begin`,
## `_run_tick`, `_card_pressed`), and uses `set_target`, `show_card`, `status`, `finish` and
## `drop`. One with its own clock for the call gives `_idle_tick` too. The first one is tour.gd;
## bar_crawl.gd is the first with a call clock, a ring and a result card of its own; shisha.gd the
## first with a stage somewhere else (the lounge) and a second ring (`set_mark`); ev_tow.gd the
## first that is flown (`flown`) and that starts without a call too (a stranger's car: `start`);
## rave.gd the first whose cards can run out unanswered (`_card_expired`) and whose arrow has its
## own words (`target_label`); street_meet.gd the first with a race in it (the place as the status
## line's `badge`) and with stages that are not the kit's at all (a raid, a drag on a tree of lights);
## boat_race.gd the first the player leaves the car for (the rings lead on the water, no arrow:
## `target_arrow`), with a card in a colour of its own (`show_card`'s `tint`) and with a result
## card the autopilot leaves by its second button (`_auto_button`); roundup_job.gd the first side
## job (`is_job`), with no call at all (a pull-in starts it), its cards at the bottom of the
## screen (`cards_low`) and a target that is not the kit's ring (the nearest Leżak); trend_job.gd
## the first with several kinds of order in one script: a request card that leaves the player
## free (`offer_busy`), a caller with a face of their own (`_call_card`'s "face") and cards of the
## run beside the road (`show_side_card`); rides.gd the first whose cards the drive goes on under
## (`cards_hold` off: a passenger's question on the way, a result card that goes once the car
## drives off; the ✕ still drops the run under them), with a card taken down without a press
## (`close_card`: the door reached before the answer) and with the autopilot's car driven by the
## activity itself (`drive_player`: the app's route on a ghost driver); jobs.gd (the kebab and the
## słoiki) the first with small pictures on its status line (`status`'s `icons`: the kebab's heat,
## the jars) and the one the M and K keys' path was built for (`primary`, `secondary`: the director
## asks each activity in turn); rivals.gd (the street races) the first whose stages are states of its
## own on top of the kit's phases (the prompt behind a rival is idle; the challenge to the result is
## the run), whose challenge waits for another activity's request card beside the road
## (`request_up`), and whose target the camera does not turn to (`target_source`) and is the main
## line's at times of its own (`main_target`); missions.gd (the rescue line, the last to join) the first
## whose call rings on the HUD's context button and waits there (`pill_call`, `_show_ring`), whose
## stages are numbered for a script outside the kit (police.gd reads its State), and the one the
## other activities' runs hold or restart (`rescue_calls`, `calls_put_off`).
##
## The pacer's rules (TD-3, F 2026-11-15) ride on the call's clock: a call that comes due by its own
## clock rings through `_ring_turn` (the one that rang last lets another's waiting call go first: the
## director's `my_turn`) and marks itself waiting while the call gate (`_call_gate`) or `my_turn` holds it
## (`call_waits`); the message director's quiet time after a finish holds the gate, and the offers that
## do not ask the gate ask `_hushed`.

const Beacon := preload("res://scripts/beacon.gd")
const Access := preload("res://scripts/access.gd")
const Pacer := preload("res://scripts/pacer.gd")
const StopAssist := preload("res://scripts/stop_assist.gd")
const StartCircle := preload("res://scripts/start_circle.gd")
const GameCtx := preload("res://scripts/game_ctx.gd")
const GameTime := preload("res://scripts/game_time.gd")
const QuestBook := preload("res://scripts/quest_book.gd")
const PlayNow := preload("res://scripts/play_now.gd")
const InviteCard := preload("res://scripts/invite_card.gd")
const OfferSlot := preload("res://scripts/offer_slot.gd")
const MessagesScript := preload("res://scripts/messages.gd")
const Language := preload("res://scripts/lang.gd")

enum Phase { IDLE, RING, OFFER, RUN }
const CallOrigin := MessagesScript.CallOrigin
## The call card's two buttons for every caller of the kit (answer, not now).
const CALL_BUTTONS := ["ODBIERZ|ANSWER", "NIE TERAZ|NOT NOW"]

## The autopilot's taps: s after a call or an offer shows, and after a card of the run.
const AUTO_ANSWER := 1.5
const AUTO_CARD := 2.5
## A call that waits (`call_waits`) says so again at least this often (s): a mark older than this is gone
## (its caller stopped asking: out of its hours, in the air, held by a rule of its own).
const WAIT_FRESH := 1.0
## The one answer to every offer (the one offer model, F 2026-12-10): the same two words on every
## offer card, the same keys (M / K, the pad's A / X). An activity does not give its own.
const OFFER_BUTTONS := ["BIORĘ|TAKE", "NIE TERAZ|NOT NOW"]
## The story's handoff on a chapter's result card (build 20 plan T2, F's B20-37: after padel the next
## step was only Bartek's call some seconds later): the next chapter, its friend, how and when, and
## one GRAJ that starts it (story_quests.gd `play`) or PÓŹNIEJ (its friend phones later). The words
## are the quest book's in dialogue.json: handoff_line, handoff_play, handoff_later, how_<vehicle>.

## Handed in by main.gd, as to every activity before the kit.
var hud: CanvasLayer
var dialogue: Node
var wallet: Node
var map: Node3D
var car: Node3D
var log_on := false
var autopilot := false
## [position, speed km/h, flying, forward speed m/s].
var vehicle: Callable
var clock: Callable = func() -> float: return 12.0
## The hours its run belongs to (game_time.gd, F 2026-11-19: a night activity offered by day): a run
## that starts outside them jumps the game clock to their opening hour, and its call says so.
## Vector2(-1, -1): any time.
var run_hours := Vector2(-1.0, -1.0)
## The game clock's node (time_of_day.gd, `install`), for the jump; null in a check.
var clock_node: Node
## Nothing else is on (the director sets this when the activity joins it).
var free_now: Callable = func() -> bool: return true
## The director's blocker for a player request, empty when the player can start (PT-72).
var start_blocker: Callable = func() -> String: return "world gate"
## Another activity's request card that leaves the player free is up (`offer_busy` off: Łuber's,
## the trend job's). The director sets this too; a rival's challenge waits for it (rivals.gd, PT-15).
var request_up: Callable = func() -> bool: return false
## Another activity's run holds the rescue calls now (its `rescue_calls` is HOLD or RESTART): the director
## sets this too; the rescue line's countdown stands still while it is true (missions.gd).
var calls_held: Callable = func() -> bool: return false
## Another activity's call rings now (`pill_call`: the rescue line's, in the call card since the one
## offer slot):
## the director sets this too; the trend job's calls wait.
var call_waiting: Callable = func() -> bool: return false
## The rescue line (another activity with `pill_call`) has its card or run up: the director sets this
## too. The ride app, the deliveries and the trend job ask it where they asked missions.gd by name
## before it joined the director (M1); since TD-3 (F 2026-11-15) its card holds them as its run does,
## and every other activity through the director (`may_start`).
var rescue_busy: Callable = func() -> bool: return false
## This one may ring now by its own clock (TD-3's variety, F 2026-11-15): false while it rang last and
## another activity's call is due and waits (`call_waits`). The director sets this too (`my_turn`).
var my_turn: Callable = func() -> bool: return true
## A friend's fuller mission, not played yet, took this one's turn to ring (`come_forward`): only the rescue
## line asks. The director sets this (`better_first`).
var better_first: Callable = func() -> bool: return false
## Another activity waits for the player at its start (`awaits_player`): nothing else begins on the way there. The
## director sets this (`road_held`).
var road_held: Callable = func() -> bool: return false
## Takes the map's pin away (main.gd `quest_pin`). The director sets this.
var drop_pin: Callable = func() -> void: pass
## The director's opening admission also applies to callers with their own pacing.
var auto_admitted: Callable = func() -> bool: return true
## Flight-dependent offers also ask for the story milestone on manual starts.
var opening_settled: Callable = func() -> bool: return true
## Another activity's call of a kind that goes first (offer_slot.gd: story, friend, rescue, request,
## rival) is due and waits (`call_waits`): an offer that comes by itself from the road (a rival's
## challenge, the trend job's roadside fares) gives way to it (the director sets this: `outranked`).
## Called with the offer's kind (an OfferSlot.Kind; -1: the activity's own `offer_kind`).
var outranked: Callable = func(_kind: int) -> bool: return false
## The director's ears: this activity's run starts (`start`) and ends (`_end` from the run). It tells
## every other activity (`other_started`, `other_ended`), and the message director that a run ended
## (the quiet time). `on_ring`: its phone rang (`ring`), whoever asked: the director keeps who rang last.
var on_start: Callable
var on_end: Callable
var on_ring: Callable
## The call card's answer, with the choice: "taken", "declined" or "rang_out" (play_stats.gd `call`).
var on_call: Callable
## The player found the destination independently. Remove the missed call without logging an answer.
signal missed_call_cleared

## The director forwards facts. The stats listener alone assigns attempt numbers.
signal attempt(step: String, facts: Dictionary)
## The player has committed to a race, including its countdown.
signal race_committed
var intent := ""
## Depot jobs wait for GO. A directions-only call never commits.
var commit_on_start := true
var before_accept: Callable
var _offered_phase := ""
var _handoff_pending := ""
## F 2026-12-20 playtest ("and maybe an option: all quests"): the handoff card's third button, WSZYSTKIE
## ZADANIA, leaves the next chapter for later (like PÓŹNIEJ) and opens the quests list (`handoff_quests`,
## story_quests.gd wires the phone's). `_handoff_card`: the chapter on the card up now ("" none).
const HANDOFF_ALL := 2
var handoff_quests: Callable
var _handoff_card := ""
var _first_story_run := false
var replay_run := false
var run_serial := 0
var _expiring := false
var _restoring := false

## 2026-11-17 (F's QUESTS screen): the questlines this activity starts, id -> [pl, en] name
## (main.gd `_build_stories` fills it from the story defs). The call card says which one the friend
## invites to ("Invites you: ...", `_invite`); empty for a plain side job.
var invites := {}
## Called with the questline's id when its call or offer is turned down or rings out: main.gd marks
## it NEW in the QUESTS screen and toasts where it waits.
var declined: Callable
## Is this questline finished for good? (id -> bool; main.gd: wallet.intro `qdone_<id>`). A finished
## questline's friend never phones by the clock again (`_ring_turn`); the QUESTS screen's PHONE
## button and the start spot still start it, because the player chose it (F 2026-11-25).
var story_closed: Callable
## Called with the questline's id when its run ends done (`finish`) with a result (SILVER or GOLD):
## main.gd saves `qdone_<id>`.
var story_finished: Callable
## Called with the questline's id when its run ends GOLD (`finish`, after `story_finished`): main.gd
## saves `qgold_<id>` (story_arc.gd GOLD_KEY), on a replay too.
var story_gold: Callable
## How the run under way ends for its questline (fix-plan v2, "done means done", F 2026-11-27):
## NONE writes nothing (bounced at a door, out of a race, a free ride, the marina left: the friend
## rings again later), SILVER finishes it (a loss still counts), GOLD finishes it won. `start` sets it
## to `default_result`; a subclass sets `result` where the run's outcome is known.
enum Result { NONE, SILVER, GOLD }
var result := Result.SILVER
## What `start` resets `result` to: SILVER, so a lane that never sets it keeps the old behaviour (any
## finish counts); NONE for a run that counts only once it reaches its result (the boat race).
var default_result := Result.SILVER
## fix-plan v2, "Dokończymy?": the director's (id, on): a story chapter's run starts (true) or ends
## (false), and the save keeps a mark between (quest_book.gd RUN_KEY). `story_cut` (id) -> bool: that
## chapter's last run was cut short by a closed app; its friend then calls back RESUME_AT s into the
## session and the call says so, once: declined or rung out, the mark goes (`_declined`) and the
## friend's own clock is back (F: no repeated calls).
var story_mark: Callable
var story_cut: Callable
## (id, now: bool): the handoff card's answer: GRAJ starts that chapter at once (now), PÓŹNIEJ has its
## friend phone later (story_quests.gd `add` sets its `play`). Unset: no handoff.
var handoff_to: Callable
## (id, closing activity) -> bool, before putting PLAY on a result.
var handoff_ready: Callable
## The story owner handles eligibility and durable failure counts.
var story_failed: Callable
var story_stalled: Callable
var story_skip: Callable
var story_skip_choice: Callable
## Testing aid: `hand_off` calls `handoff_to` at once, not deferred (the checks run in one frame).
var handoff_sync := false
## `ring` shows nothing (story_quests.gd `play`: the call is answered in the same frame, `answer_now`).
var quiet_ring := false
var call_origin := CallOrigin.AUTO
## StoryQuests saves the exposure and any retry entitlement together.
var story_ring_shown: Callable
## (activity): an answered call had nothing to offer (no spot to meet found from here), so the run
## never began; story_quests.gd `add` sets it so a chapter's owed call stays owed (Astra hunt A19).
var offer_empty: Callable
const RESUME_AT := Vector2(25, 40)
## F 2026-12-03 (decision card: "Story chapters auto-resume"): a chapter cut short by a closed app
## starts again by itself, no call, RESUME_SETTLE s into the session's first free moment on the
## ground, when it is its turn (`my_turn`: the opening, an earlier chapter's resume first). Until then
## its pending resume counts as a waiting call (`call_waits`), so no other caller rings before it.
## At RESUME_GIVE_UP s a first run falls back to "Dokończymy?". Replays and explicitly accepted
## checkpoints keep waiting for a free moment. Side jobs and tours keep their clocks.
const RESUME_SETTLE := 2.0
const RESUME_GIVE_UP := 120.0
var resume_due := false
var _resume_free := 0.0
var _marked := ""
var _resume_seen := false
var _resume_keep_waiting := false
## Astra critique #5 (2026-12-04): the chapter this activity resumes ("" none), found once per session
## by `_resume_step`, and each chapter's own call by its id (main.gd wires the QUESTS row's `call`:
## trend_job.gd `padel_ring`, rave.gd `ring("smola")`...). An activity with several questlines
## (trend_job.gd, rave.gd) knows which one only once that call has set its state, so after a restart
## `_invite_id` is "" and its chapter never resumed; the ring by id puts the state back first.
var resume_rings := {}
var _resume_id := ""
## The last run's questline and result, kept after `finish` clears `run_story` (play_stats.gd's
## `chapter_done`, read in the director's `run_ended`).
var ended_story := ""
var ended_result := Result.NONE
## The questline the run under way belongs to ("" a plain job, or a run that does not count: a stranger's tow).
var run_story := ""
## Testing aid: calls at any hour.
var force_hours := false

## What the subclass sets before `setup`: its name in the log, its colours, the call's clock.
var tag := "activity"
var colour := Color.WHITE
var dark := Color.BLACK
## The call rings between these hours, after `first_call` s of play, then every `call_cool` s.
var hours := Vector2(0.0, 24.0)
var first_call: float = Pacer.num("activity", "first_call")
var call_cool: float = Pacer.num("activity", "call_cool")
## This friend's first call may come before `first_call`, in place of a plain 112 rescue (`come_forward`).
var early_call := false
## It rings in 112's turn (`come_forward`), so what does not hold 112 does not hold it either: the first
## hour guide's spacing of new friends (main.gd `_ev_free`). Until it has rung.
var came_forward := false
## A call or an offer nobody answers goes after this long (s).
var card_life := 12.0
## The opened offer's own time (s), for one with a story to read and a choice to make; 0: `card_life`, as the ring's.
var opened_life := 0.0
## The run gives up after this long (s) without finishing; 0 for no limit.
var play_limit := 0.0
## The target ring's radius (m): the stop assist's ring.
var arrive := StopAssist.RING
## The player is not in the car for this one (the EV tow is flown; the boat race sets it while the
## player is on the water): its arrow shows in the air too, and neither the stop assist nor the
## autopilot's car is sent to its target (main.gd).
var flown := false


## Its target shows in the air now (the director's `targeted`): `flown`, or a run that may be flown
## to by choice (trend_job.gd: the DESKA call, "drive or fly").
func flies_to_target() -> bool:
	return flown
## One of the side jobs (a kebab, a ride, the round-up): while the first minutes' guide runs its
## target is the main line's (the first job is the guide's goal: main.gd `_show_target`), and the
## other jobs are not told the player is away on a tour (main.gd's "touring").
var is_job := false
## The cards of the run sit at the bottom of the screen (hud.gd `show_card`'s `bottom`), as a
## job's cards do: the road ahead stays in view.
var cards_low := false
## The offer card holds the player, as a call's does once it is answered. False for a job whose
## request card (ACCEPT / SKIP as the player drives past) leaves them free: such a job is on only
## once it runs, so everything that asks "is a job on?" answers as before the card was taken.
var offer_busy := true
## The director's `automatic_offers_held` (a taken food order holds offers): a request card that
## leaves the player free (`offer_busy` off) goes when it turns true, so the order and a roadside
## request are never both takeable (phone review 2026-12-20, PH-01). A card that opened over an order
## the player already had stays (`_over_order`): Kuba's padel, picked in QUESTS, was gone a frame later.
var order_holds_offers: Callable = func() -> bool: return false
var _over_order := false
## A card of the run stops the run until it is pressed (or its life runs out). False for a job
## whose cards sit beside the road while the drive goes on: `_run_tick` keeps running under them
## and the ✕ still drops the run (a passenger's question, a result that goes once the car is off).
var cards_hold := true
## What the rescue line's countdown to its next call (missions.gd) does while this one's run is on:
## GO_ON counts on (a call that comes due waits for the message director: the tours, the boat race);
## HOLD stands still and goes on from where it stood after the run (the friends' nights, the tow);
## RESTART puts off a call that rings at the start, stands still, and counts from NEXT_CALL again at
## the end (the side jobs and the races; the director tells the line, `calls_put_off`). main.gd's own
## holds take the same values through the director (`hold_calls`: the phone bench HOLD, a boat ride
## RESTART; TD-3, F 2026-11-15).
enum RescueCalls { GO_ON, HOLD, RESTART }
var rescue_calls := RescueCalls.GO_ON
## The rescue line (its own call card and ticking, missions.gd). Since the one offer slot (F 2026-12-10)
## its call rings in the call card for `card_life` like every call; while it rings nothing else of the
## kit phones (the director's `_rings_in_slot`) and the trend job's calls wait (`call_waiting`).
var pill_call := false

var phase := Phase.IDLE
## Seconds in this phase, or since the run's last card went up.
var _t := 0.0
var _session := 0.0
var _run_t := 0.0
## How the last run ended, for the play stats (play_stats.gd): "done" (finish), "quit" (the ✕),
## "timeout" (the clock), "ended" (anything else that closed the run).
var end_how := "ended"
var _next_call := 0.0
## When (on `_session`) this one's call last waited: due by its own clock, held by the call gate or
## by another's turn (`call_waits`).
var _waited := -INF
var _beacon: Node3D
## A second ring beside the target (`set_mark`), made the first time one is asked for.
var _mark: Node3D
var _target := Vector3.INF
## A card of the run is up and waits for a press.
var _card_up := false
## That card as it was shown: [title, body, buttons, stacked, tint, roadside, modal] (`_put_card`).
var _card_args: Array = []
## That card closes by itself after this long (s) (`_card_expired`); 0: it waits for a press.
var _card_life := 0.0
var _status_up := false


func setup(world: Node3D) -> void:
	_next_call = first_call
	_beacon = Beacon.new()
	world.add_child(_beacon)
	_beacon.setup(colour, dark)
	_beacon.visible = false
	hud.abort_pressed.connect(abort)


# --- the wiring (TD-4 b, docs/design/wiring-out-of-main.md) ------------------------------------

## Wires the activity from the game's services before it is in the tree: main.gd's `_install` calls
## it where main.gd once set every field by hand. A subclass copies what it needs from `ctx`, reads
## its own test flags there (`ctx.flags`), calls this for the three fields every activity gets, and
## returns false when it is off for this run (then main.gd does not build it). It does not keep
## `ctx`, so it sees only what existed at its place in the build.
func install(ctx: GameCtx) -> bool:
	hud = ctx.hud
	wallet = ctx.wallet
	map = ctx.map
	clock_node = ctx.tod
	starts = ctx.starts
	_scene_up = ctx.scene_up
	return true


## Sets the activity up once it is in the tree (main.gd's `_install`, after `install`). The default
## is `setup(world)`; one whose setup takes more says so here.
func setup_in(ctx: GameCtx) -> void:
	setup(ctx.world)


## After the activity joined the director (main.gd's `_add`): the wiring that must follow `setup`,
## and the test starts made at the join (the same timers, at the same moment, as when main.gd made
## them). In a release build the flags keep their defaults, so the test starts do nothing.
func joined(_ctx: GameCtx) -> void:
	pass


## The player has taken it on (the offer card or anything after it; with `offer_busy` off only
## the run); a ringing phone is not busy.
func busy() -> bool:
	return phase == Phase.RUN or (phase == Phase.OFFER and offer_busy)


## A card of its own holds the player now: a scene, not a drive (activities.gd `hush_street`).
func scene_on() -> bool:
	return busy() and _card_up and cards_hold


## Not ringing, not on (a questline may start it now: story_quests.gd).
func idle() -> bool:
	return phase == Phase.IDLE


# --- the target (TD-2) -------------------------------------------------------------------------

## A run's target that moves further than this (m) is a new place: hud.gd `cue("ping")`.
const PING_MOVE := 5.0

## Where the player is sent now: the beacon stands there, and main.gd reads it (through the
## director) for the arrow, the metres, the minimap's dot and the stop assist. `person`: someone
## waits in the ring. `ring_at` and `radius`: the ring's own place and size when it is not on the
## spot the player is sent to (a group on the pavement beside the kerb the car stops at).
func set_target(at: Vector2, person := false, ring_at := Vector3.INF, radius := 0.0) -> void:
	# The run's next place (the kebab picked up: now the customer) pings; the same place set again
	# each frame, or the run's first, does not.
	if phase == Phase.RUN and _beacon != null and _beacon.visible and Vector2(_target.x, _target.z).distance_to(at) > PING_MOVE:
		hud.cue("ping")
	_target = Vector3(at.x, _ground(at), at.y)
	_beacon.visible = true
	_beacon.place(_target if ring_at == Vector3.INF else ring_at, radius if radius > 0.0 else arrive - 0.5, true, person)


## A second ring beside the target, in its own colour and with nobody in it: the door to walk to
## while the car stops at the kerb's ring. It goes when the target goes.
func set_mark(at: Vector3, radius: float, tint: Color) -> void:
	if _mark == null:
		_mark = Beacon.new()
		_beacon.get_parent().add_child(_mark)
		_mark.setup(tint, dark)
		_mark.waving = false
	_mark.recolour(tint)
	_mark.place(at, radius, true, false)


func clear_target() -> void:
	_target = Vector3.INF
	if _beacon != null:
		_beacon.visible = false
	if _mark != null:
		_mark.visible = false


## The [pl, en] name of the run for QUESTS' NOW row, for an activity main.gd's `_quest_now` has no line of
## its own for; [] = it has one, or nothing runs.
func quest_name() -> Array:
	return []


func has_target() -> bool:
	return _target != Vector3.INF


## The player's horn at `_at` (main.gd `_honk`), for the activity whose run or offer is on.
func honk(_at: Vector3) -> void:
	pass


## The pedals are this activity's while it wants them (a start line, a picture): called after the player's own
## input, every frame.
func hold_car(_car: Node) -> void:
	pass


func target_position() -> Vector3:
	return _target


func target_colour() -> Color:
	return colour


## The words on the arrow for a target `metres` away (main.gd `_show_target`). The rave's meeting
## point says "???": Mati knows only that much.
func target_label(metres: int) -> String:
	return "%d m" % metres


## The arrow shows for the target (main.gd `_show_target`). On the water the boat race's rings
## lead by themselves: the minimap keeps the dot, the arrow stays down.
func target_arrow() -> bool:
	return true


## Beyond this distance, the HUD can show the directional arrow for an activity's target.
func target_arrow_min_distance() -> int:
	return 12


## Whether the navigation guide should find a road to this destination.
func target_by_road() -> bool:
	return true


## What main.gd's camera calls a new target (`_new_target`): "race" gets no look at it (a race's
## finish: the race is on), anything else may get the camera's look while the car is slow.
func target_source() -> String:
	return "job"


## The tow truck asked for while this is on: true when it has put the player back its own way.
func recover_player() -> bool:
	return false


## The target is the main line's now (main.gd `_put_target`: the minimap's star in place of a pin):
## a side job's while the first minutes' guide runs (`guide`: the first job is the guide's goal).
## A race says its own (rivals.gd: any race while the guide runs, and the ladder's next rung).
func main_target(guide: bool) -> bool:
	return is_job and guide


## The stop assist's spot (main.gd `_stop_assist`): the ring the car glides into.
func stop_spot() -> Vector3:
	return _target


## The radius used by stop assist at stop_spot().
func stop_reach() -> float:
	return StopAssist.RING


func _ground(at: Vector2) -> float:
	return map.ground_height(at.x, at.y) if map != null else 0.0


## A player source belongs only to the next offer or entry. A synthetic
## checkpoint reply must never be mistaken for either a tap or a shown card.
func choice_source() -> String:
	if _restoring:
		return "restore"
	if autopilot:
		return "auto"
	return intent if intent != "" else "tap"


func offer_step(at: String, decision: String, source: String) -> void:
	if _restoring:
		return
	if decision == "shown":
		if at not in ["phone", "pin", "meet"] and (hud == null or not hud.card_is(self)):
			return
		_offered_phase = at
		# START on the map opens the offer with no ring before it: it counts as one, so left unanswered he still calls back.
		if (at == "ring" or (at == "offer" and source == "play_now")) and story_ring_shown.is_valid():
			story_ring_shown.call(self)
		elif at == "ring" or at == "offer":
			QuestBook.StoryArc.present(wallet, invitation_id())
	else:
		_offered_phase = ""
	attempt.emit("offer", {"phase": at, "decision": decision, "source": source})


func close_offer(decision: String, source: String) -> void:
	if _offered_phase != "":
		offer_step(_offered_phase, decision, source)


func attempt_name() -> String:
	return tag


func _attempt_chapter() -> String:
	return str(call("stats_chapter")) if has_method("stats_chapter") else run_story


func commit_run(source: String) -> void:
	close_offer("accepted", source)
	var chapter := _attempt_chapter()
	attempt.emit("commit", {"source": source, "chapter": chapter})
	intent = ""


func handoff_step(nid: String, action: String) -> void:
	if nid != "":
		var fields := {"chapter": nid, "action": action}
		if QuestBook.StoryArc.number(nid) > 0:
			fields["origin"] = "finish"
		attempt.emit("handoff", fields)


func _process(dt: float) -> void:
	var ring_visible: bool = phase == Phase.RING and hud.card_is(self) and hud.call_visible()
	if ring_visible and _offered_phase != "ring":
		ring_shown()
	if phase != Phase.RING or ring_visible:
		_t += dt
	_session += dt
	_tick(dt)
	match phase:
		Phase.IDLE:
			# The resume is the kit's, before the subclass's own idle tick: four chapters' activities
			# override `_idle_tick` without `super` and so never resumed (Astra critique #5).
			if not _resume_step(dt):
				_idle_tick(dt)
		Phase.RING, Phase.OFFER:
			if not hud.card_is(self):
				if phase == Phase.RING:
					set_aside()
				else:
					withdraw()
			elif phase == Phase.OFFER and _asked_at.is_finite() and _left_circle():
				withdraw()
			elif phase == Phase.OFFER and not offer_busy and not _over_order and bool(order_holds_offers.call()):
				withdraw()
			elif phase == Phase.RING and not ring_visible:
				return
			elif _t > life_now() and (phase != Phase.RING or call_origin != CallOrigin.PLAYER):
				close_offer("expired", "timer")
				_hide_own_card()
				if phase == Phase.RING:
					_call_said("rang_out")
				_refuse(true)
				_end(call_cool * 0.5)
			elif autopilot and _t > AUTO_ANSWER:
				card_pressed(0)
		Phase.RUN:
			# A card that holds stops the run for this frame, pressed in it or not.
			var held := _card_up and cards_hold
			if _card_up:
				if not hud.card_is(self):
					# Something else took the card down or put its own up. Ours goes back once
					# the card is free: the run waits for a press, and nobody else gets it.
					if not hud.card_showing():
						_put_card()
						_log("card put back")
				elif autopilot and _t > AUTO_CARD and _auto_button() >= 0:
					card_pressed(_auto_button())
				elif _card_life > 0.0 and _t > _card_life:
					_card_up = false
					_hide_own_card()
					_expiring = true
					_card_expired()
					_expiring = false
			if not held and phase == Phase.RUN:
				_run_t += dt
				if play_limit > 0.0 and _run_t > play_limit:
					drop(false)
				else:
					_run_tick(dt)


## Twice a second while idle: is it time to phone? The call that is due waits while the call gate
## holds it (`call_waits`), and lets another caller's waiting call go first when this one rang last (`_ring_turn`).
func _idle_tick(dt: float) -> void:
	if _session < _next_call or int(_session * 2.0) == int((_session - dt) * 2.0):
		return
	# A driver's call waits for the ground; a flown mission's (`flown`: the cow, the footballer) is best in the air.
	if vehicle.is_valid() and bool(vehicle.call()[2]) and not flown:
		return
	var h: float = clock.call()
	if not force_hours and (h < hours.x or h >= hours.y):
		return
	if not free_now.call():
		if not _call_gate():
			_waited = _session
		return
	if _ring_turn():
		ring()


## The kit's own part of the idle tick, which no subclass overrides (`_process`): once per session,
## is a chapter of this activity cut short (`_resume_find`)? While its resume is pending this tick is
## the resume's (true: the subclass's own idle tick waits). An activity with a resume of its own
## (tajny_klient.gd, no chapter here) is left alone: false.
func _resume_step(dt: float) -> bool:
	if not _resume_seen:
		_resume_seen = true
		_resume_id = _resume_find()
		if _resume_id != "":
			_resume_keep_waiting = _keep_resume_waiting(_resume_id)
			resume_due = true
			_log("chapter %s cut short last time: it resumes by itself" % _resume_id)
	if _resume_id == "" or not resume_due:
		return false
	_resume_tick(dt)
	return true


## The chapter of this activity whose run was cut short by a closed app ("" none): of the chapters it
## has a ring for (`resume_rings`), the first; without any, the one its call invites to now.
func _resume_find() -> String:
	if not story_cut.is_valid():
		return ""
	for id: String in resume_rings:
		if bool(story_cut.call(id)):
			return id
	var own := _invite_id()
	return own if own != "" and bool(story_cut.call(own)) else ""


## A replay of a completed chapter keeps waiting because its ordinary call clock is off.
func _keep_resume_waiting(id: String) -> bool:
	return id in QuestBook.HELI_LINES or (resume_rings.has(id) and story_closed_now(id))


## A pending resume (`resume_due`): free on the ground RESUME_SETTLE s and its turn, the run starts
## as if its call were taken (the call and the offer accepted in the same frame, never drawn); past
## RESUME_GIVE_UP s, ordinary first runs fall back to an early call.
func _resume_tick(dt: float) -> void:
	if not (story_cut.is_valid() and bool(story_cut.call(_resume_id))):  # finished or cleared meanwhile
		resume_due = false
		return
	# Phone review 2026-12-20 (B03): a chapter already presented never gets its automatic call
	# again (story_arc.gd `may_invite`), so giving up to that call would lose the resume: wait on.
	if _session > RESUME_GIVE_UP and not _resume_keep_waiting and QuestBook.StoryArc.may_invite(wallet, _resume_id):
		resume_due = false
		_next_call = minf(_next_call, _session)
		_log("the resume never found a free moment: the call back comes early")
		return
	var flying := vehicle.is_valid() and bool(vehicle.call()[2])
	if (flying and not flown) or not free_now.call() or not bool(my_turn.call()):  # the TESŁO tow starts from the air
		_resume_free = 0.0
		return
	_resume_free += dt
	if _resume_free < RESUME_SETTLE:
		return
	resume_due = false
	# The real accept path, the player's two taps: the call (the chapter's own ring by id, else
	# `ring`: a subclass's own setup and preconditions), "taken", the offer (`_offer`, `_offer_card`),
	# its first button (`start`). So a resume marks, pays and starts exactly as a taken call does, all
	# in this frame.
	var own: Callable = resume_rings.get(_resume_id, Callable())
	_restoring = true
	quiet_ring = true
	var rang := bool(own.call()) if own.is_valid() else ring()
	quiet_ring = false
	if not rang or phase != Phase.RING:  # not possible now (a subclass's precondition)
		_restoring = false
		if _resume_keep_waiting:
			resume_due = true
			_resume_free = 0.0
		else:
			_next_call = minf(_next_call, _session + RESUME_AT.x)
		return
	_log("resumed by itself")
	answer_now()
	_restoring = false
	if phase == Phase.RUN and hud != null:
		var back := QuestBook.words("resumed")
		hud.toast(str(back[0]), str(back[1]))


## The call's own clock says ring now: false while another caller's call goes first (TD-3's variety:
## this one rang last and another's call waits, the director's `my_turn`); this one then waits too.
func _ring_turn(story := "?") -> bool:
	# A questline played to its end stays quiet (F 2026-11-25: "a character must not call again about a
	# mission already done"). Not `_waited`: nobody else's turn is held for a call that will never ring.
	var id := invitation_id() if story == "?" else story
	if story_closed_now(id) or not automatic_story(id):
		_waited = -INF
		return false
	# The call gate (F 2026-11-19): `free_now` holds every offer for the spacing and the quiet time;
	# a call by its own clock waits the call gap as well (messages.gd `call_ok`).
	if _call_gate() and bool(my_turn.call()):
		return true
	_waited = _session
	return false


## Rings at the next free moment instead of at `first_call`, in place of a plainer call that is due
## (F 2026-12-26: "why offer some rescue when we have missions with cows"). Only its first call of the
## session comes forward: one turned down waits its `call_cool`. True: it is due now.
func come_forward() -> bool:
	if not early_call or phase != Phase.IDLE or _next_call != first_call or _session >= first_call:
		return false
	var h: float = clock.call()
	if not can_call() or story_closed_now(invitation_id()) or not automatic_story(invitation_id()) \
			or not (force_hours or (h >= hours.x and h < hours.y)):
		return false
	came_forward = true
	if not bool(free_now.call()):
		came_forward = false
		return false
	_next_call = _session
	_log("its first call comes early, in place of a rescue")
	return true


## This one's call has something to offer now (a helicopter mission: the helicopter is the player's).
func can_call() -> bool:
	return true


## The questline this call invites to was cut short last session (a closed app mid-run), or the
## chapter this activity resumes (`_resume_id`: known before its call has set the state `_invite` reads).
func cut_short() -> bool:
	var id := _invite_id()
	if id == "" and (_restoring or (phase == Phase.IDLE and resume_due)):
		id = _resume_id
	return id != "" and story_cut.is_valid() and bool(story_cut.call(id))


## The questline `id` is finished for good (false for "" and with no `story_closed` wired).
func story_closed_now(id: String) -> bool:
	return id != "" and story_closed.is_valid() and bool(story_closed.call(id))


## The opening (Tajny klient) is due and Kebabulo has not been answered yet: every other caller
## waits (the director's `my_turn`, fix-plan v2 PR 4: the opening could be lost to the first job's
## call). Only the opening's own activity says yes.
func holds_opening() -> bool:
	return false


## An offer of this one's waits on the road outside its run: no other activity starts or phones
## meanwhile (the director's `may_start`). Only rivals.gd says yes, while Janusz z Paszatem rolls up for the
## first race or stands behind the car for the choice card (nightly first10-run, 2026-11-30: the
## "Na czasie" call rang as the guide let the offers go, and she gave up 3 s into her roll-up, so the
## race came 8 minutes late). Not `busy`: everyone else reads that as a race on.
func holds_road() -> bool:
	return false


## The kind of this one's offer in the one offer slot (offer_slot.gd `Kind`: a story chapter's call, a
## friend's, the rescue line's, a side job's request, a rival's): when several calls are due at once the
## director lets the lower kind ring first (`my_turn`). An activity whose kind the kit can't tell (a rival)
## gives its own.
func offer_kind() -> OfferSlot.Kind:
	return OfferSlot.kind_of(self)


## This one's waiting call is held by the long gap after a no, so an offer from the road may come before it (the director's
## `outranked`). Not a cut mission's call back, which the player is owed.
func gap_holds() -> bool:
	return not resume_due and hud != null and hud.has_method("call_far") and bool(hud.call_far())


## This one's call is due and waits: held by the call gate or by another's turn, within the last
## WAIT_FRESH s (the director asks: whoever rang last lets it go first).
func call_waits() -> bool:
	return phase == Phase.IDLE and (resume_due or (_session - _waited < WAIT_FRESH
			and not story_closed_now(invitation_id()) and automatic_story(invitation_id())))


func automatic_story(id: String) -> bool:
	if QuestBook.StoryArc.chapter(id).is_empty():
		return true
	return (not vehicle.is_valid() or not bool(vehicle.call()[2])) and QuestBook.StoryArc.may_invite(wallet, id)


## An opening can own its checkpoint without using the kit's chapter result marks.
func invitation_id() -> String:
	return invite_id()


## The message director's call gate is open (hud.gd `call_ok`: free roam, settled, spaced from the last
## call, past the quiet time after a finish); true with a HUD that has none (a check's).
func _call_gate() -> bool:
	return hud == null or not hud.has_method("call_ok") or bool(hud.call_ok())


## How long the call or the opened offer that is up now waits for a press (s).
func life_now() -> float:
	return opened_life if phase == Phase.OFFER and opened_life > 0.0 else card_life


## The quiet time after a finish is on (hud.gd `offers_quiet`, TD-3): an offer that does not ask the
## call gate waits for it (the ride app's requests, Bartek's call). False with a HUD that has none.
func _hushed() -> bool:
	return hud != null and hud.has_method("offers_quiet") and bool(hud.offers_quiet())


# --- the call, the offer, the start --------------------------------------------------------------

## The phone rings. False unless idle. The director hears it (`on_ring`: who rang last).
func ring() -> bool:
	if phase != Phase.IDLE:
		return false
	phase = Phase.RING
	_t = 0.0
	_waited = -INF
	came_forward = false
	if quiet_ring:
		_log("call put through (no ring: the player chose it)")
		return true
	if on_ring.is_valid():
		on_ring.call()
	_show_ring()
	_log("call ringing")
	if hud.call_visible():
		ring_shown()
	return true


## The HUD calls this after placing the ring. Repeated layouts keep the same presentation.
func ring_shown() -> void:
	if phase == Phase.RING and _offered_phase != "ring":
		offer_step("ring", "shown", "rering" if call_origin == CallOrigin.RETRY else (intent if intent != "" else "call"))
		if call_origin == CallOrigin.PLAYER:
			missed_call_cleared.emit()


## A ringing call answered and its offer taken at once, with no card (the player already said yes:
## the handoff's GRAJ, story_quests.gd `play`; Astra hunt A13: GRAJ 2/6 rang the phone and asked
## twice more). False when it was not ringing or has nothing to offer (then it goes back to idle).
func open_offer_now() -> bool:
	if phase != Phase.RING:
		return false
	_offer()
	if phase == Phase.OFFER:
		missed_call_cleared.emit()
	return phase == Phase.OFFER


func answer_now(before_start := Callable()) -> bool:
	return _start_ringing(before_start)


## The ringing quest taken and started with no second card (`answer_now`, an invite's start button).
func _start_ringing(before_start := Callable()) -> bool:
	if phase != Phase.RING:
		return false
	_hide_own_card()
	_call_said("taken")
	var c := _offer_card()
	if c.is_empty():
		_empty_offer()
		return false
	phase = Phase.OFFER
	if before_start.is_valid():
		before_start.call()
	start()
	if phase == Phase.RUN and (before_start.is_valid() or not poster.is_empty()) and not replay_run:
		var opening := QuestBook.StoryArc.hook(invitation_id(), "opening", wallet.intro if wallet != null else {})
		if not opening.is_empty():
			hud.toast(opening[0], opening[1], MessagesScript.QUEST_LINE)
	return phase == Phase.RUN


## Keep the exact invitation ID before the subclass clears its offer state.
func _empty_offer() -> void:
	var id := invitation_id()
	offer_step("offer", "blocked", choice_source())
	_end(call_cool)
	_log("the call had nothing to offer from here")
	if offer_empty.is_valid():
		offer_empty.call(id)


## The chapter that follows the run's own on this save, for its result card's handoff ("" none: not a
## story chapter, the story's end, nobody wired `handoff_to`). Asked after `bank_result`.
func handoff_id() -> String:
	if not _first_story_run or run_story == "" or not handoff_to.is_valid() or wallet == null or not ("intro" in wallet):
		return ""
	var nid := QuestBook.StoryArc.next_id(wallet.intro, wallet.jobs)
	return "" if nid == run_story or QuestBook.StoryArc.number(nid) <= 0 else nid


## Keep the next chapter visible when it cannot start. OK only closes this result.
## A blocked handoff (the next chapter can't start from here: padel ends in the air by DESKA, and
## the chair race wants the car) presents nothing: the next friend's owed call (story_quests.gd
## `owed`) stays armed and rings once the player is free on the ground. F 2026-12-21 (build 21):
## after padel the card said "Wyścig krzeseł can't start now" and, by marking the chapter presented,
## cancelled Aga's call for good; only the map's star was left.
func handoff_offer(nid: String) -> Dictionary:
	if handoff_ready.is_valid() and not bool(handoff_ready.call(nid, self)):
		handoff_step(nid, "blocked")
		return {"id": "", "line": handoff_unavailable(nid, bool(vehicle.call()[2]) if vehicle.is_valid() else false), "buttons": PackedStringArray(["OK"])}
	QuestBook.StoryArc.present(wallet, nid)
	_handoff_pending = nid
	_handoff_card = nid
	var close: Array = []
	if QuestBook.StoryArc.number(nid) == QuestBook.StoryArc.number(run_story) + 1:
		close = QuestBook.StoryArc.hook(run_story, "closing")
	return {"id": nid, "line": QuestBook.StoryArc.prepend(close, handoff_line(nid)), "buttons": handoff_buttons(nid)}


## The blocked handoff's line: the next friend calls as soon as the player is free ("Aga z IT
## zadzwoni, jak wylądujesz..."), with the chapter's number, so the player knows what comes next.
## `flying`: nobody's phone rings in the air, so the line asks the player to land.
static func handoff_unavailable(nid: String, flying := false) -> Array:
	var c := QuestBook.StoryArc.chapter(nid)
	return QuestBook.fmt("handoff_land" if flying else "handoff_unavailable", [QuestBook.StoryArc.number(nid), QuestBook.StoryArc.ids().size(),
			c.get("title", ["", ""]), c.get("friend", ["", ""])])


## The handoff's line under the result: "Next 3/6: Bartek · by helicopter, 19:30" [pl, en].
static func handoff_line(nid: String) -> Array:
	var c := QuestBook.StoryArc.chapter(nid)
	var h := QuestBook.StoryArc.hour(nid)
	var at := "%d:%02d" % [int(h), roundi(fmod(h, 1.0) * 60.0)] if h >= 0.0 else ""
	return QuestBook.fmt("handoff_line", [QuestBook.StoryArc.number(nid), QuestBook.StoryArc.ids().size(), c.get("friend", ["", ""]),
			QuestBook.words("how_" + str(c.get("vehicle", ""))), at])


## The handoff's buttons: GRAJ n/7, PÓŹNIEJ and WSZYSTKIE ZADANIA (HANDOFF_ALL).
static func handoff_buttons(nid: String) -> PackedStringArray:
	var play := QuestBook.fmt("handoff_play", [QuestBook.StoryArc.number(nid), QuestBook.StoryArc.ids().size()])
	var later := QuestBook.words("handoff_later")
	var all := QuestBook.words("handoff_all")
	return PackedStringArray(["%s|%s" % play, "%s|%s" % later, "%s|%s" % all])


## The handoff card answered (`now`: GRAJ): the run ends done, then the next chapter starts or waits.
func hand_off(nid: String, now: bool) -> void:
	if phase != Phase.RUN:
		return
	handoff_step(nid, "expired" if _expiring else ("play" if now else "later"))
	finish("done")
	if nid == "":
		return
	_log("handoff: %s %s" % [nid, "now" if now else "later"])
	if handoff_sync:
		_send_handoff(nid, now)
	else:
		_send_handoff.call_deferred(nid, now)  # after the HUD is done with this card's press


func _send_handoff(nid: String, now: bool) -> void:
	var ok: Variant = handoff_to.call(nid, now)
	if ok is bool and not ok:
		handoff_step(nid, "blocked")


## The quest's invite now showing ({}: the plain ringing card), and what it is made of: the words by questline
## (invite_card.gd `of`), what it pays (`_reward`, so a card never promises another sum than the mission's own), how long it
## takes. A night run offered by day says when; one cut off last time says FINISH IT.
var poster: Dictionary = {}


func _poster() -> Dictionary:
	var id := invitation_id()
	var p := InviteCard.of(id)
	if p.is_empty() or not hud.has_method("show_invite") or _offer_card().is_empty():
		return {}
	var pay := _reward()
	var when := InviteCard.words("minutes")
	var how_long: Variant = PlayNow.minutes(id)
	if not _night_line().is_empty():
		when = InviteCard.words("tonight" if run_hours.x >= EVENING else "at")
		how_long = "%d:00" % int(run_hours.x)
	p["reward"] = ["%s · %s" % [pay[0], str(when[0]) % how_long], "%s · %s" % [pay[1], str(when[1]) % how_long]]
	p["tag"] = QuestBook.fmt("story_call", [QuestBook.StoryArc.number(id), QuestBook.StoryArc.chapters().size()]) \
			if QuestBook.StoryArc.number(id) > 0 else []
	if cut_short():
		p["go"] = [InviteCard.words("go_on")]
	p["life"] = 0.0 if call_origin == CallOrigin.PLAYER else card_life
	return p


## What the quest pays, [pl, en], for its invite.
func _reward() -> Array:
	return ["", ""]


## "up to N zł": the best the run can pay.
static func up_to(zl: int) -> Array:
	var w := InviteCard.words("up_to")
	return [str(w[0]) % zl, str(w[1]) % zl]


## How the call shows: the phone's call card from `_call_card` (its buttons come here: `own_card`),
## the news ticker out, a buzz. A subclass with `pill_call` shows its own (the rescue line's pill).
func _show_ring() -> void:
	poster = _poster()
	if not poster.is_empty():
		hud.show_invite(poster, call_origin)
		_own_card()
		hud.ticker_out()
		Access.buzz(60, 0.6)
		return
	var c := _call_card()
	var about: Array = c.get("about", ["", ""])
	var pl := str(about[0])
	var en := str(about[1])
	var night := _night_line()
	if not night.is_empty():  # a night run offered by day: when it starts (F 2026-11-19)
		pl = (pl + "\n" if pl != "" else "") + str(night[0])
		en = (en + "\n" if en != "" else "") + str(night[1])
	var quest := _invite()
	if not quest.is_empty():  # the questline it starts, under the caller (F 2026-11-17)
		var line := QuestBook.fmt("invite", [quest])
		pl = (pl + "\n" if pl != "" else "") + str(line[0])
		en = (en + "\n" if en != "" else "") + str(line[1])
	var chapter := invitation_id()
	if QuestBook.StoryArc.number(chapter) > 0:
		var head := QuestBook.fmt("story_call", [QuestBook.StoryArc.number(chapter), QuestBook.StoryArc.chapters().size()])
		var hook := _ring_hook(chapter)
		if not hook.is_empty():
			head = ["%s\n%s" % [head[0], hook[0]], "%s\n%s" % [head[1], hook[1]]]
		pl = str(head[0])
		en = str(head[1])
	if cut_short():  # "Dokończymy?": the last run of this chapter was cut off by a closed app
		var back := QuestBook.words("resume_call")
		pl = "%s\n%s" % [back[0], pl]
		en = "%s\n%s" % [back[1], en]
	hud.show_call(str(c.get("who", "")), pl, colour, en, str(c.get("face", "")),
			PackedStringArray(c.get("buttons", CALL_BUTTONS)), call_origin)
	_own_card()
	hud.ticker_out()
	Access.buzz(60, 0.6)


## The friend's words on a story chapter's call card, [pl, en] ([] none).
func _ring_hook(chapter: String) -> Array:
	var hook := QuestBook.StoryArc.hook(chapter, "opening", wallet.intro if wallet != null else {})
	return QuestBook.StoryArc.hook(chapter, "sms") if hook.is_empty() else hook


## Runs that open from this hour on are "tonight" on the call card.
const EVENING := 17.0


## The call card's line for a run with hours of its own, offered outside them ([] in them, or any-time runs).
func _night_line() -> Array:
	if run_hours.x < 0.0 or clock_node == null or not clock_node.has_method("local_clock") \
			or GameTime.in_hours(float(clock_node.local_clock()["hour"]), run_hours):
		return []
	return QuestBook.fmt("call_night" if run_hours.x >= EVENING else "hello_later", ["%d:00" % int(run_hours.x)])


func _offer() -> void:
	var c := _offer_card()
	if c.is_empty():
		_empty_offer()
		return
	phase = Phase.OFFER
	_t = 0.0
	_over_order = bool(order_holds_offers.call())
	var title: Array = c.get("title", ["", ""])
	var body: Array = c.get("body", ["", ""])
	hud.show_side_card(str(title[0]), str(body[0]), PackedStringArray(c.get("buttons", OFFER_BUTTONS)), colour,
			str(title[1]), str(body[1]), false, str(c.get("face", "")))
	hud.cue("offer")
	_own_card()
	offer_step("offer", "shown", intent if intent != "" else "world")


## A competing action interrupts the ring without creating a missed call.
func set_aside() -> void:
	if phase == Phase.RING:
		_interrupt_ring()
		_call_said("displaced")
		_end(call_cool * 0.5)


func _interrupt_ring() -> void:
	if not hud.card_is(self):
		return
	var director := hud.get("messages") as MessagesScript
	if director != null:
		director.call_interrupted()
	_hide_own_card()


## Another caller took the slot after this call was answered.
func withdraw() -> void:
	if phase == Phase.OFFER:
		_end(call_cool * 0.5)


# --- the start circle (start_circle.gd) ----------------------------------------------------------

## The street's start circles, shared by all.
var starts := StartCircle.new()
## The circle the offer came from: driving off or taking off puts the card down.
var _asked_at := Vector2.INF


## Quest focus hides roadside starts other than the one the player's route leads to.
func circle_hidden(at: Vector2) -> bool:
	var focus: Variant = hud.get("quest_on")
	return focus is Callable and (focus as Callable).is_valid() and bool(focus.call()) \
			and (not starts.chosen(at, tag) or str(start_blocker.call()) != "")


## An idle look at the start circle at `at` (Vector2.INF: none near): starts, asks (`_enter_circle`), or shows the
## small button `pill` with `words` to a car that stands in it.
func circle_tick(at: Vector2, pill: String, words: Array, may_ask := true, group := "") -> void:
	var how := StartCircle.Enter.NO
	if at.is_finite() and vehicle.is_valid():
		var v: Array = vehicle.call()
		var p := Vector2(v[0].x, v[0].z)
		if not starts.elsewhere(at, p, tag if group == "" else group):
			how = starts.enter(at, p, absf(float(v[1])), bool(v[2]), str(start_blocker.call()) == "",
					may_ask and not bool(order_holds_offers.call()))  # nobody asked for the card: an order on its way holds it
	if how == StartCircle.Enter.BUTTON and (hud.pill_shown(pill) or hud.pill_free_for(pill)):
		if not hud.pill_shown(pill):
			hud.show_pill(str(words[0]), str(words[1]), pill)
	elif hud.pill_shown(pill):
		hud.hide_pill()
	if how == StartCircle.Enter.GO or how == StartCircle.Enter.ASK:
		_log("the circle: %s" % ("chosen, it starts" if how == StartCircle.Enter.GO else "driven into, it asks"))
		enter_circle(at, how == StartCircle.Enter.GO)


## The car is in the start circle at `at`: it begins (`go`: the player chose this start) or the offer card comes.
func enter_circle(at: Vector2, go: bool) -> void:
	intent = "meet"
	if go:
		start()
		return
	_asked_at = at
	_offer()
	if phase == Phase.OFFER and hud.has_method("brief_card"):
		hud.brief_card()


func _left_circle() -> bool:
	var v: Array = vehicle.call()
	return bool(v[2]) or Vector2(v[0].x, v[0].z).distance_to(_asked_at) > StartCircle.GONE


## Met in person (the quest map's start, story_quests.gd): no call, it starts. False unless idle.
func meet() -> bool:
	if phase != Phase.IDLE:
		return false
	_log(_met_words())
	if intent == "":
		intent = "meet"
	start()
	return true


## It starts (the offer taken, a meeting, a test flag). The director hears it before `_begin`, so a
## call another activity puts off goes before this run shows anything (missions.gd `calls_put_off`).
func start() -> void:
	if before_accept.is_valid():
		before_accept.call()
		before_accept = Callable()
	if _restoring or _invite_id() == _resume_id:
		resume_due = false
	else:
		_resume_free = 0.0
	came_forward = false
	# A night run taken by day: the clock jumps to its hour first, so the run sees the night.
	if run_hours.x >= 0.0 and clock_node != null and clock_node.has_method("local_clock"):
		GameTime.jump_into(clock_node, hud, run_hours)
	phase = Phase.RUN
	run_serial += 1
	_t = 0.0
	_run_t = 0.0
	end_how = "ended"
	run_story = _invite_id()
	var invitation := invitation_id()
	replay_run = intent == "replay" or (_restoring and wallet != null and int(wallet.intro.get(QuestBook.RUN_KEY + _resume_id, 0)) == QuestBook.RUN_REPLAY)
	if story_skip.is_valid() and run_story != "" and not replay_run and not _restoring \
			and wallet != null and QuestBook.StoryArc.number(run_story) > 0 \
			and QuestBook.StoryArc.next_id(wallet.intro, wallet.jobs) != run_story:
		run_story = ""  # A local side activity can still run outside the itinerary.
		invitation = ""
	_first_story_run = QuestBook.StoryArc.number(run_story) > 0 and not replay_run and (
			wallet == null or QuestBook.StoryArc.next_id(wallet.intro, wallet.jobs) == run_story)
	var hold_story := wallet != null and wallet.has_method("hold_save") \
			and (QuestBook.StoryArc.number(invitation) > 0 or invitation in QuestBook.HELI_LINES)
	if hold_story:
		wallet.hold_save()
	if not replay_run:
		if hold_story and wallet.keep.has(QuestBook.StoryArc.RERING_KEY + invitation):
			wallet.keep_set(QuestBook.StoryArc.RERING_KEY + invitation, null)
		QuestBook.StoryArc.present(wallet, invitation, _first_story_run)
	if commit_on_start and not has_signal("race_over"):
		var source := choice_source() if intent != "" or _restoring or _offered_phase != "" else "world"
		commit_run("restore" if cut_short() else source)
	if run_story != "" and story_mark.is_valid():
		story_mark.call(run_story, true)
		_marked = run_story
	result = default_result
	ended_story = ""
	ended_result = Result.NONE
	_card_up = false
	if on_start.is_valid():
		on_start.call()
	var film := _intro_film()
	_begin()
	if hold_story:
		wallet.release_save()
	if film != "" and phase == Phase.RUN:
		play_scenes([film], func() -> void: pass)
		_intro_up = pixel_scenes


# --- the pixel scenes ----------------------------------------------------------------------------

## GameCtx.scene_up, and the scenes on the screen now.
var _scene_up: Callable
var pixel_scenes: PixelScene
## The film over this run's first moment (`_intro_film`): it goes with the run, or it would hold the game's pause after it.
var _intro_up: PixelScene


## Plays pixel-art scenes (pixel_scene.gd) full screen, the game still under them, then calls `then`; a tap
## skips them. `then` comes at once when there is nothing to show them to or on: the autopilot, a run
## played again, a check without a screen, a picture that is missing.
func play_scenes(ids: Array[String], then: Callable) -> void:
	var there := PixelScene.ready_of(ids)
	if there.is_empty() or autopilot or replay_run or not _scene_up.is_valid() or pixel_scenes != null:
		then.call()
		return
	_raise(PixelScene.new(there, dialogue), then)
	_log("scenes: %s" % ", ".join(there))


## The short film of what this quest is about (art/scenes/, pixel_scenes.json), "" for none: `start` asks before
## `_begin` and plays it over the run's first moment, so it covers the jump there and a closed app loses nothing.
## Only for a run that is new to the player: whoever plays it again knows.
func _intro_film() -> String:
	return ""


## Somebody talks to the player face to face (pixel_talk.gd): its `ask` and `answered` are the caller's, `then`
## comes once it is closed. It is play, not a film: a run played again has it too. False, with nothing shown and no
## `then`, where a card has to do: the autopilot, a check without a screen, a missing face.
func show_talk(talk: PixelTalk, then: Callable) -> bool:
	if autopilot or not _scene_up.is_valid() or pixel_scenes != null or not PixelTalk.there(talk.face):
		talk.free()
		return false
	_raise(talk, then)
	_log("talk: %s" % talk.face)
	return true


## `scene` over the stopped game, the HUD away; when it ends all is as it was and `then` comes. `stop`: what stops the
## game for it, when the city has to stay drawn under it (GameCtx.live_up).
func _raise(scene: PixelScene, then: Callable, stop := _scene_up) -> void:
	var hud_was: bool = hud.visible
	# The HUD hears no finger go up under the pause: a ▼ or GAS held into the scene stayed pressed after it.
	hud.release_all()
	hud.visible = false
	stop.call(true)
	pixel_scenes = scene
	pixel_scenes.finished.connect(func() -> void:
		pixel_scenes = null
		hud.visible = hud_was
		stop.call(false)
		then.call())
	# Beside the HUD, not under this activity: some live in the city's own viewport (rave.gd), which isn't drawn now.
	hud.add_sibling(pixel_scenes)


# --- the cards (TD-16) ---------------------------------------------------------------------------

## A card of the run, in the middle of the screen (at its bottom with `cards_low`): this
## activity's own, so its buttons come to `_card_pressed` and to nobody else. The run's clock
## stands while it is up (unless `cards_hold` is off). With `life` the card closes by itself after
## that many seconds (`_card_expired`: as if its first button were pressed, a result card nobody
## has to tap). `stacked`: its buttons one under the other. `tint`: the card's colour when it is
## not the activity's (the boat race's ODPADASZ! is red). `modal` gives its choices the D-pad.
func show_card(title: Array, body: Array, buttons: PackedStringArray, life := 0.0, stacked := false,
		tint := Color(0, 0, 0, 0), modal := false) -> void:
	_card_args = [title, body, buttons, stacked, tint, false, modal, card_ticket]
	card_ticket = {}
	_card_life = life
	_card_up = true
	_t = 0.0
	_put_card()


## A card of the run beside the road, where an offer sits (hud.gd `show_side_card`): what a job
## says when it is done, with the street still in view. Otherwise as `show_card`.
func show_side_card(title: Array, body: Array, buttons: PackedStringArray, life := 0.0, tint := Color(0, 0, 0, 0), stacked := false) -> void:
	_card_args = [title, body, buttons, stacked, tint, true, false, card_ticket]
	card_ticket = {}
	_card_life = life
	_card_up = true
	_t = 0.0
	_put_card()


## F 2026-11-16: who speaks on the next card ("" none): their portrait or initial and name show on it,
## the same as the dialogue panel's speaker. Cleared when a card is put with no speaker.
var card_face := ""


## Screens v3: the next card's ticket parts (hud.gd `set_card_ticket`), taken by the next
## show_card / show_side_card and kept with it (a card put again shows them again).
var card_ticket := {}


func _put_card() -> void:
	var title: Array = _card_args[0]
	var body: Array = _card_args[1]
	var tint: Color = _card_args[4]
	var accent := colour if tint.a == 0.0 else tint
	if bool(_card_args[5]):
		hud.show_side_card(str(title[0]), str(body[0]), _card_args[2], accent, str(title[1]), str(body[1]), _card_args[3])
	else:
		hud.show_card(str(title[0]), str(body[0]), _card_args[2], accent, cards_low, str(title[1]), str(body[1]), _card_args[3])
	if _card_args.size() > 7 and not (_card_args[7] as Dictionary).is_empty():
		hud.set_card_ticket(_card_args[7])  # screens v3: the order's or the receipt's parts
	_own_card(bool(_card_args[6]) or (phase == Phase.RUN and cards_hold and (_card_args[2] as PackedStringArray).size() >= 3))
	if _handoff_pending != "" and hud.card_is(self):
		QuestBook.StoryArc.present(wallet, _handoff_pending)
		handoff_step(_handoff_pending, "shown")
		_handoff_pending = ""
	if card_face != "":
		hud.set_card_face(card_face, accent)
		card_face = ""


func _own_card(modal := false) -> void:
	hud.own_card(self, modal)


## Takes the card down if it is still this activity's (never somebody else's).
func _hide_own_card() -> void:
	if hud.card_is(self):
		hud.hide_card()


## A card of the run comes down without a press: the run went on under it (`cards_hold` off) and
## got past what the card asked (the door reached before the passenger's question was answered).
func close_card() -> void:
	if _card_up:
		_card_up = false
		_hide_own_card()


## A button on a card this activity showed (the HUD calls this on the card's owner only).
func card_pressed(index: int) -> void:
	if phase == Phase.OFFER and index == 0 and _asked_at.is_finite() and _left_circle():
		withdraw()
		return
	if phase == Phase.RING and not poster.is_empty():
		var taken := index < (poster["go"] as Array).size()
		close_offer("accepted" if taken else "refused", choice_source())
		if taken:
			if intent == "":
				intent = choice_source()
			_start_ringing()
			return
		_hide_own_card()
		_call_said("declined")
		_refuse(false)
		_end(call_cool)
		return
	if phase == Phase.RING or phase == Phase.OFFER:
		close_offer("accepted" if index == 0 else "refused", choice_source())
		if index == 0 and intent == "":
			intent = choice_source()
	match phase:
		Phase.RING:
			_hide_own_card()
			_call_said("taken" if index == 0 else "declined")
			if index == 0:
				_offer()
			else:
				_refuse(false)
				_end(call_cool)
		Phase.OFFER:
			_hide_own_card()
			if index == 0:
				start()
			else:
				_refuse(false)
				_end(call_cool)
		Phase.RUN:
			if _card_up:
				_card_up = false
				_hide_own_card()
				var all := _handoff_card if index == HANDOFF_ALL else ""
				_handoff_card = ""
				_card_pressed(index)
				if all != "" and handoff_quests.is_valid():
					handoff_quests.call(all)


## The status line at the top while the run is on, in the activity's colour or in `tint`. `badge`:
## a short word beside the title. `icons`: the line's small pictures (hud.gd `show_status`).
## `chase` selects the HUD's race/chase message rules for an active race.
func status(title: String, count: String, distance: String, hint: Array, progress: float, tint := Color(0, 0, 0, 0), badge := "",
		icons := {}, chase := false, facts := {}) -> void:
	_status_up = true
	facts = facts.duplicate()
	facts["owner"] = get_instance_id()
	facts["action"] = hint
	var goal: Vector3 = facts.get("nav_goal", target_position() if has_target() and distance != "" else Vector3.INF)
	if goal.is_finite():
		facts["goal"] = Vector2(goal.x, goal.z)
		facts["nav_goal"] = goal
		if not facts.has("nav_source"):
			facts["nav_source"] = nav_source()
	var director := hud.get("messages") as MessagesScript
	if director != null and not facts.get("tip_row", false) and not facts.get("urgent", false) and not director.status_instruction_ok():
		hint = ["", ""]
	hud.show_status(title, count, distance, str(hint[0]), progress, colour if tint.a == 0.0 else tint, badge, icons, str(hint[1]), chase, facts)


## Flight actions stay in the mission panel, beside the mission's name and current state.
func flight_status(title: Array, state: String, distance: String, action: Array, progress := 0.0,
		tint := Color.TRANSPARENT) -> void:
	status(Language.pick(str(title[0]), str(title[1])), state, distance, action, progress, tint,
			"", {}, false, {"tip_row": true, "flight": true, "abortable": takes_abort()})


## The registry identifies an activity by instance, since several can use the same venue.
func nav_source() -> String:
	return str(get_instance_id())


## Publish the activity's own lane geometry for its destination.
func publish_route(points: PackedVector2Array, tint: Color, owner: String, ids: PackedInt32Array, goal: Vector3,
		replan := false) -> void:
	var source := nav_source()
	hud.set_minimap_route(points, tint, owner, ids, hud.markers.generation_for(goal, source), goal, source, replan)


func hide_status() -> void:
	if _status_up:
		_status_up = false
		hud.hide_status()


# --- the end -------------------------------------------------------------------------------------

## The ✕ on the status line. Only a run that is under way drops, and not under a card of its own
## that holds it (`cards_hold`). An activity that joined the director hears the ✕ through it, which
## passes it to one activity only (activities.gd `abort`); one that has not hears it itself (`setup`).
func abort() -> void:
	if takes_abort():
		drop(true)


## The ✕ would drop this run now (the director's question: the first activity that says yes gets it).
func takes_abort() -> bool:
	return phase == Phase.RUN and not (_card_up and cards_hold) and _can_abort()


## The run is given up: by the player (the ✕) or by the clock.
func drop(by_player: bool) -> void:
	end_how = "quit" if by_player else "timeout"
	_end(call_cool)
	if by_player:
		var w := _quit_words()
		if not w.is_empty():
			hud.toast(str(w[0]), str(w[1]))
	_log("quit")


## A terminal payment or verified unpaid result, never an advance or partial drop.
func pay_result(zl: int, respect: int, kind: String, outcome := "done", paid := true) -> void:
	var chapter := _attempt_chapter()
	var medal := result if chapter != "" else Result.NONE
	var receipt := _receipt.bind(zl if paid else 0, outcome, medal)
	if wallet.has_method("pay_run"):
		wallet.pay_run(zl, respect, kind, paid, receipt, chapter)
	elif paid:
		wallet.pay(zl, respect, kind)


func _receipt(bonus: int, zl: int, outcome: String, medal: int) -> void:
	attempt.emit("bank", {"zl": zl, "bonus": bonus, "outcome": outcome, "medal": medal})


## The run's result is in and paid: write it now (done, and gold) and drop the run mark, in the same
## frame as the payout's save. Called by an owner right after `wallet.pay` for the chapter's end,
## before its result card. Before, the mark and the result waited for the card to close (`finish`), so
## an app closed on the card resumed the chapter on the next launch and paid it a second time, and a
## won boat race or drag came back silver (Astra bug hunt 2026-12-07, S1-1, S2-1). `finish` writes
## the same marks again, which changes nothing.
## The run's payout and its chapter result in ONE save (Astra hunt A03): `wallet.pay` (when `pay_it`),
## then `bank_result` (when `bank`), the wallet's saves held between them.
func pay_and_bank(zl: int, respect: int, kind: String, pay_it := true, bank := true) -> void:
	var hold := wallet != null and wallet.has_method("hold_save")
	if hold:
		wallet.hold_save()
	if wallet != null:
		var competitive := kind in ["boat_race", "meet_drag", "chair_gp"] or run_story == "padel"
		var verified := kind in ["meet_drag", "boat_race", "chair_gp"] and result != Result.NONE
		if (bank and (pay_it or verified)) or (kind == "meet_drag" and verified):
			var outcome := ("won" if result == Result.GOLD else "lost") if competitive else "done"
			if kind == "rave" and result == Result.NONE:
				outcome = "lost"
			pay_result(zl, respect, kind, outcome, pay_it)
		elif pay_it:
			wallet.pay(zl, respect, kind)
	if bank:
		bank_result()
	if hold:
		wallet.release_save()


## Records the chapter result and clears the run mark even when there is no result to record.
func bank_result() -> void:
	if run_story != "" and result != Result.NONE:
		if story_finished.is_valid():
			story_finished.call(run_story)
		if result == Result.GOLD and story_gold.is_valid():
			story_gold.call(run_story)
	if _marked != "":
		if story_mark.is_valid():
			story_mark.call(_marked, false)
		_marked = ""


## The run is over and its last card closed.
## A questline's run writes its result here (`result`): NONE leaves the chapter open; SILVER
## `story_finished`; GOLD both `story_finished` and `story_gold`.
## `how` is the run's `end_how` for the director and the play stats: "done" for a run that got to its
## end, "failed" for one that failed by itself, "quit" for one the player left, "timeout" for a card
## nobody answered (Astra fix 1b, 2026-12-10: a run that failed or was left was logged as "done").
## Only a "done" run writes its result: anything else keeps the chapter open, whatever `result` says.
func finish(how := "done") -> void:
	end_how = how
	if how != "done":
		result = Result.NONE
	ended_story = run_story
	ended_result = result if run_story != "" else Result.NONE
	if run_story != "" and result != Result.NONE and story_finished.is_valid():
		story_finished.call(run_story)
	if run_story != "" and result == Result.GOLD and story_gold.is_valid():
		story_gold.call(run_story)
	run_story = ""
	_end(call_cool)


## The answer to a ringing call, for the director (play_stats.gd `call`).
func _call_said(choice: String) -> void:
	if on_call.is_valid():
		on_call.call(choice)


## Back to idle, the next call `cool` s away. Everything this activity put up comes down here,
## so a subclass can't leave a status line, a card or a beacon behind.
## A run that ends tells the director after `_ended` (a call or an offer turned down does not).
func _end(cool: float) -> void:
	if pixel_scenes != null and pixel_scenes == _intro_up:
		pixel_scenes.drop()
	_intro_up = null
	close_offer("displaced", "world")
	_asked_at = Vector2.INF
	before_accept = Callable()
	intent = ""
	_handoff_pending = ""
	var ran := phase == Phase.RUN
	if _marked != "":  # the run ended in the game, any way: no call back next session
		if story_mark.is_valid():
			story_mark.call(_marked, false)
		_marked = ""
	hide_status()
	_card_up = false
	_hide_own_card()
	clear_target()
	phase = Phase.IDLE
	_t = 0.0
	_next_call = _session + cool
	_ended()
	call_origin = CallOrigin.AUTO
	if ran and on_end.is_valid():
		on_end.call()


func _log(msg: String) -> void:
	if log_on:
		print("%s: %s" % [tag, msg])


# --- what a subclass gives -----------------------------------------------------------------------

## The call: {"who": the caller's name, "about": [Polish, English] what they are to the player,
## "face": whose portrait when it is not under the caller's name}.
func _call_card() -> Dictionary:
	return {}


## The offer: {"title": [pl, en], "body": [pl, en], "face": whose portrait, "buttons": optional}.
func _offer_card() -> Dictionary:
	return {}


## The questline this call starts, [pl, en] (from `invites`), or [] for none. One questline: that
## one; an activity with several says which by its own state (rave.gd, trend_job.gd).
func _invite() -> Array:
	return invites.values()[0] if invites.size() == 1 else []


## The phone's inbox calls this activity back for the chapter `story` its call rang for (the
## director's `take_from_inbox`; "" for a plain job). An activity with several questlines rings
## that one again (rave.gd: Mati's Smoła call comes back as Smoła). True: the phone rings.
func ring_again(_story: String) -> bool:
	return ring()


## Activities with several callers can attach their invitation details before the ring ends.
func inbox_details() -> Dictionary:
	return {}


func ring_from_inbox(entry: Dictionary) -> bool:
	return ring_again(str(entry.get("story", "")))


## Which missed calls can still be called back. Override with `ring_again` to select a saved chapter.
func rings_for(story: String) -> bool:
	var current := invite_id()
	return current == "" or current == story


## On joining the director, seconds since a saved missed call rang out, or -1 with none to restore.
func missed_call_age() -> float:
	return -1.0


## The questline's id `_invite` names, or "".
## The questline this activity's call or offer invites to now ("" for a plain job): for the stats.
func invite_id() -> String:
	return _invite_id()


func _invite_id() -> String:
	var quest := _invite()
	for id: String in invites:
		if invites[id] == quest:
			return id
	return ""


## A call or offer of a questline turned down or rung out: `declined` hears which (it stays NEW in
## QUESTS). Before `_refused`, which may change the state `_invite` reads.
func _declined() -> void:
	var id := _invite_id()
	if id != "" and cut_short() and story_mark.is_valid():
		story_mark.call(id, false)  # "Dokończymy?" rings once per mark: a no or a miss lets it go
	if id != "" and declined.is_valid():
		declined.call(id)


## Player-placed calls close without the automatic caller's refusal hooks.
func _refuse(timed_out: bool) -> void:
	if call_origin == CallOrigin.PLAYER:
		_player_refused(timed_out)
	else:
		_declined()
		_refused(timed_out)


func _player_refused(_timed_out: bool) -> void:
	pass


## The call or the offer was turned down, by a button or (`timed_out`) by nobody answering;
## `phase` still says which. A subclass says its own words here; the card is already down.
func _refused(_timed_out: bool) -> void:
	pass


## The log's line when the player meets them in person.
func _met_words() -> String:
	return "met in person"


## The run begins: the first stage, the first target.
func _begin() -> void:
	pass


## Every frame of the run while no card of its own is up (under one too, with `cards_hold` off).
func _run_tick(_dt: float) -> void:
	pass


## Every frame, whatever the phase (a subclass's own small clocks).
func _tick(_dt: float) -> void:
	pass


## A button on a card of the run (`show_card`); the card is already down.
func _card_pressed(_index: int) -> void:
	pass


## A card of the run closed by itself (`show_card`'s `life` ran out); the card is already down.
## As a press of its first button, unless the subclass says otherwise (the rave's door: nobody
## answered the bouncer, which is no answer at all).
func _card_expired() -> void:
	_card_pressed(0)


## The button the autopilot taps on a card of the run, AUTO_CARD s after it went up: the first,
## unless the subclass says otherwise (the boat race's result card: its second, WYJDŹ, or a test
## run would race for ever). -1: none; the card waits for its life or a press.
func _auto_button() -> int:
	return 0


## The ✕ may drop the run now.
func _can_abort() -> bool:
	return true


## What the player reads when they drop it with the ✕: [Polish, English], or [] for nothing.
func _quit_words() -> Array:
	return []


## Why the player may not take the helicopter while this is on: [Polish, English], or [] when
## they may.
func grounded() -> Array:
	return []


## Why the helicopter may not land now (a load hangs under it): [Polish, English], or [] when it may.
func load_words() -> Array:
	return []


## A run that waits for the helicopter while the player is on the ground (the HELI button's hint).
func needs_heli() -> bool:
	return false


## The M key (the pad's A): this activity takes it now (a card of its own is up: its first
## button, or what the subclass says the key does). False: not this one's, and the director asks
## the next (activities.gd `primary`; after the last, the rescue line's own card).
func primary() -> bool:
	return _press_own(0)


## K / X answers an offer or call, or asks the HUD for the visible run card's second button.
func secondary() -> bool:
	if phase == Phase.RUN and hud != null and hud.card_is(self) and hud.has_method("press_card_secondary"):
		return hud.press_card_secondary()
	return _press_own(1)


## The one answer (ADR-0037): M / K on this activity's own call or offer card press its BIORĘ / NIE TERAZ
## (ODBIERZ / the no on a call) as a tap would, for every activity of the kit (Codex review of PR 6).
## A card of the run stays the subclass's to key.
func _press_own(index: int) -> bool:
	return (phase == Phase.RING or phase == Phase.OFFER) and hud != null and hud.card_is(self) and hud.press_card(index)


## The activity drives the autopilot's car itself this frame (main.gd `_autopilot`, a test run):
## a ride follows the app's route on a ghost driver in traffic. False: main.gd slides the car
## straight to the target.
func drive_player() -> bool:
	return false


## A close shot of the follow camera this frame (main.gd `_update_camera` asks the director,
## `activities.close_shot`): xyz the point the view centres on in place of the car's `focus`, w
## its height as a share of the player's view (1.0: the usual view; the camera's own ease takes
## it there and back; the helicopter keeps its own height and takes only the point). The race back's grid by the Palm: both cars close, side by side.
func close_shot(focus: Vector3) -> Vector4:
	return Vector4(focus.x, focus.y, focus.z, 1.0)


## A tap on the city while this activity runs (main.gd `_on_tap`): the ray it is and the landmark it meets (`info`,
## map_builder.gd `landmark_info`; {} for none). True: it is the activity's own, and no landmark card comes up.
func tapped(_origin: Vector3, _dir: Vector3, _info: Dictionary) -> bool:
	return false


## What must not hide behind a house or a tree this frame: the vehicle at `pos`, or the people of a picture.
func shows(pos: Vector3) -> Vector3:
	return pos


## The follow camera's yaw this frame (degrees; `yaw` is the camera's own): a picture is taken from its own side.
## `from_above`: the player's view is the map's (north up, straight down).
func turn_view(yaw: float, _from_above := false) -> float:
	return yaw


## The camera's own tilt for a place that hides its ground at the player's angle (a stadium's pitch from the air):
## (degrees over the ground, share 0..1 of the way there, 1.0: at any angle of the player's). With z 0 it only ever
## looks further down than the player chose; with 1 it is this angle for everybody (a picture's own frame).
func tilt() -> Vector3:
	return Vector3.ZERO


## Back to idle: a subclass clears its own run here.
func _ended() -> void:
	pass


## Another activity's run has just started (`a`, the director's notice, before its `_begin`): the
## rescue line puts off its ringing call for a run that restarts the calls (`a.rescue_calls`).
func other_started(_a: Node) -> void:
	pass


## The player asked for this one and is on the way to its start (a rival who waits in the ring): no run yet, but
## taken all the same, so the city goes quiet as for a run and the ✕ lets it go (`let_go`).
func awaits_player() -> bool:
	return false


## The player gave up the start this one waits at, or began something else.
func let_go() -> void:
	pass


## The way to that start, while it waits (`awaits_player`): the QUESTS row of what is on, and the status line with the ✕
## (main.gd `_show_target` gives the metres, the route's source and the goal).
func out_pin() -> Dictionary:
	return {}


func out_status(_metres: int, _source: String, _goal: Vector3) -> void:
	pass


## The map's pin (main.gd `quest_pin`) went from `was` to `v` ({}: none).
func pin_changed(_was: Dictionary, _v: Dictionary) -> void:
	pass


## True when this run is what a taken GŁODNO order leads to (jobs.gd: the counter's own run), so the
## order is not cancelled as it starts (activities.gd `_started`).
func keeps_pickup() -> bool:
	return false


## Another activity's run has just ended (`a`, after its `_ended`).
func other_ended(_a: Node) -> void:
	pass


## The rescue calls are put off (the director: a run or a main.gd hold whose `rescue_calls` is RESTART
## starts or ends): the rescue line closes a ringing call and counts from NEXT_CALL again.
func calls_put_off() -> void:
	pass
