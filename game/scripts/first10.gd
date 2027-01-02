extends Node
## Loop 3h slice 4 (docs/DEMO.md 6.2 "The first 10 minutes", 6.3 "The end of the demo"): the guide
## for a fresh save, the First steps list, and the end card.
##
## **The guide is a director, not rails.** On a fresh save (`guide_due`: no jobs done, no złoty,
## no ladder rung, the guide not finished before) it ticks five times a second (TICK; no per-frame
## work, no scans) on the seconds of play since the title, and makes each beat happen if it hasn't
## by itself (`decide`, a pure function of the facts so check_first10.gd tests it without the map).
## A beat the player reaches alone is "met"; one the director pushes is "fired". Every beat waits
## while a job, a race, a rescue, a police stop or a card is on (`free`).
##
## **First hour, step 3** (the spec "First hour for the beta", F 2026-11-15): after the first
## minute the guide no longer fires beats by the clock. It shows ONE choice card (RACE, RIDES, FLY,
## or JUST DRIVE, the card's ✕; the guide's neutral voice, no call), then, whenever the player has been free
## NEXT_GAP s (and NEXT_GAP s after the last intro), it introduces the next thing on the First
## steps list (first_steps.gd) the player has not done yet, once each, in the order of INTROS. A
## player who skipped the kebab still gets the race and the rescue; one who already flew is not
## told about the helicopter (the intro is "met" by the step's tick).
##
## | beat | when | what the director does |
## | --- | --- | --- |
## | finger | 0:05 | the ghost finger (hud.gd) after FINGER_IDLE s with no touch or key; it goes at the first one |
## | stand | 0:10 | the edge arrow to the first kebab stand on Marszałkowska (jobs.gd FIRST_STAND), straight ahead of the start (START), until an order starts or LURE_LATEST (then one toast: the kebab will wait, step 1) |
## | order | 0:15 | that stand's guided order (~375 m, left at Świętokrzyska, jobs.gd `pin_first`) |
## | choice | ~1:30 | CHOICE_AFTER s after the first delivery (or the kebab let go), CHOICE_LATEST at the latest, when calls may ring (hud.gd `call_ok`): Janusz z Paszatem rolls up and stops behind the car (rivals.gd `call_first`, no prompt), then the side ticket (START RACE gold, and RIDES and FLY in the full guide). START RACE starts the race at once; any other answer sends her off (no cooldown) and its pick is introduced; JUST DRIVE (or no answer in CHOICE_LIFE s) is never asked again |
## | race | intro | START RACE on the side ticket starts the staged race. The other answers release the rival. |
## | trap | intro | the police's scripted first contact (police.gd), armed by the race; without one the director arms it |
## | rescue | intro | the existing helicopter rescue is available from QUESTS; the replay stages its call with RESCUE_RING |
## | heli | intro | the helicopter's toast; at once when a rescue is done or a call needs the helicopter |
## | ride | intro | the first Łuber request (rides.gd `offer_now`) |
## | powisle | intro | the arrow to Powiśle, unless districts.gd discovered it |
## | garage | intro | Mirek's garage (garage.gd `held`), once the wallet pays for a car there (300 zł since first minute v3 #1617) and no story chapter waits (garage.gd `can_buy`): its toast and an arrow; due only from then (DUE_ON), so a run that never gets there has no garage beat |
## | kebab | intro | the arrow to the stand again, for a player who never delivered one |
##
## The guide ends when every intro was made or met (or at GUIDE_END s): every hold is let go and
## `done` is saved. Its progress is the save's [intro] section (wallet.gd `intro`: beat id -> the
## day); an old save with progress never sees it, so it never locks anything for a returning player.
##
## **It remembers** (the first-15-minutes review, 2026-11-22: PostHog showed the finger and the
## kebab arrow two and three times to the same player): a beat saved in [intro] is not made again
## in a later session (`restored`), the opening flyover and the Palace start come on the first
## launch only (`first_launch`, OPENED_KEY), and a guide once started (GUIDE_KEY) carries on in
## later sessions until `done`, even with złoty in the wallet (a First steps tick pays 50 zł, which
## used to switch the guide off for good, so Janusz, Mirek and the first call never came).
##
## **First steps** (first_steps.gd, any save): the seven steps tick here from the facts, each with
## its reward; the third opens the friends' calls early (`friends_wait`: until FRIENDS_STEPS steps or
## FRIENDS_AFTER s of just driving, saved as FRIENDS_KEY for later sessions, then at most one new
## friend every NEW_FRIEND_GAP s while the guide runs; main.gd `_free_block`), all seven bring the "First steps done" card. With steps left, WHAT_NEXT s of free
## driving bring the gold arrow to the nearest one that has a place, for WHAT_NEXT_SHOW s, at most
## WHAT_NEXT_MAX times a step and never again once driven up to (`what_next_ids`).
##
## **The end card** (any save): once `Ladder.final_won()` (the "Trzy mosty" win, `trzy_mosty` in
## [ladder]) and END_JOBS jobs done (wallet.gd `jobs_done`), shown once when nothing else is on:
## "Dzięki za grę! / Thanks for playing!", the demo's end, the credits line, the repo's name and
## "Jedź dalej · Free roam" (everything stays unlocked); `end_seen` saved in [intro].
##
## --first10 scripts the beats' triggers for a headless replay with --autopilot (the car taken to
## the stand, RACE on the choice card, the call answered, the cards
## closed), prints a `first10:` line per beat and `first10: OK` when each came by its window's end
## (WINDOWS), and quits. --end-card shows the end card at once, --first-race has Janusz roll up a
## second in (screenshots).

const TickTurns := preload("res://scripts/tick_turns.gd")
const Ladder := preload("res://scripts/ladder.gd")
const DeliveryChoice := preload("res://scripts/delivery_choice.gd")
const FirstSteps := preload("res://scripts/first_steps.gd")
const Lang := preload("res://scripts/lang.gd")
const Pacer := preload("res://scripts/pacer.gd")
const Messages := preload("res://scripts/messages.gd")
const Rules := preload("res://scripts/ride_rules.gd")
const Access := preload("res://scripts/access.gd")
const Wallet := preload("res://scripts/wallet.gd")
const StoryArc := preload("res://scripts/story_arc.gd")
const Activities := preload("res://scripts/activities.gd")
const GameCtx := preload("res://scripts/game_ctx.gd")
const Hints := preload("res://scripts/hints.gd")
const Jobs := preload("res://scripts/jobs.gd")
const Gamepad := preload("res://scripts/gamepad.gd")
const DriveControls := preload("res://scripts/drive_controls.gd")
const Car := preload("res://scripts/car.gd")
const LessonSteps := preload("res://scripts/lesson_steps.gd")

## Five looks a second.
const TICK := 0.2
## The intros after the choice card, in the order the guide brings them (the garage right after the
## race: the race pays, and Mirek is where the money goes).
const INTROS := ["race", "garage", "trap", "rescue", "heli", "ride", "powisle", "kebab"]
## The intro a First steps tick makes "met" (the step done by the player: no intro for it).
const INTRO_STEP := {"race": "race", "trap": "police", "rescue": "rescue", "heli": "heli", "ride": "ride",
		"garage": "garage", "kebab": "kebab"}
## The beats a --first10 replay must see, and the window (seconds of play) each one's trigger must
## fall in for the replay and check_first10.gd: a beat met by the player before its window is fine
## (an early order is good); a beat the director fires is fired inside it. Since step 3 the intros'
## windows are wide: they follow the player, not the clock ("kebab" is met by the first delivery,
## so the replay does not ask for it).
const BEATS := ["finger", "stand", "order", "choice", "race", "trap", "rescue", "heli", "ride", "powisle", "garage"]
const WINDOWS := {
	"finger": Vector2(4.0, 8.0), "stand": Vector2(10.0, 25.0), "order": Vector2(15.0, 60.0),
	"choice": Vector2(60.0, 260.0), "race": Vector2(60.0, 330.0), "trap": Vector2(60.0, 480.0),
	"rescue": Vector2(100.0, 560.0), "heli": Vector2(100.0, 640.0),
	"ride": Vector2(100.0, 740.0), "powisle": Vector2(100.0, 740.0), "garage": Vector2(100.0, 760.0),
}
## Beats that wait on the player's own progress, not the clock: beat -> what makes it due. Such a
## beat is judged from the second it became due (`due`), not from its window alone: missing is fine
## while it never became due, a problem once it was due DUE_GRACE s; it may come up to DUE_GRACE s
## after becoming due even past its window. Nightlies of 18-20 Dec 2026: since #1617 ("Mirek waits
## until you have at least 300 zł") the replay ends its ten minutes on 280-291 zł, so the garage was
## never due and "garage never triggered" was the judge's mistake, not the guide's. The garage also
## yields to a waiting story chapter (garage.gd `story_due`, #1617 "story first"), so it is due only
## while `can_buy` holds (proof run of 20 Dec: 302 zł at the verdict, a chapter waiting).
const DUE_ON := {"garage": "Mirek's sells the wallet a car and no story chapter waits (garage.gd can_buy)"}
## Seconds a due beat may wait for the guide's pacing (a job since the last intro, NEXT_GAP s free).
const DUE_GRACE := 120.0
## Where a guided run starts (main.gd `_guide_start`): the southbound carriageway of Marszałkowska between Królewska
## and Świętokrzyska, the first stand (jobs.gd FIRST_STAND) ~35 m ahead on the right-hand pavement and the Museum of
## Modern Art straight on, 370 m away (F 2027-01-01, the new first two minutes: one straight road, no turn before the
## first pay). Until then it was northbound by Sienkiewicza, and the kebab went round the corner to a made-up pavilion.
## check_first10 and check_delivery hold this spot.
const START := Vector2(-1135.4, -319.6)
## Compass degrees (main.gd `start_heading`): along the carriageway, south-south-east.
const START_HEADING := 160.2
const FINGER_IDLE := 4.0
## Onboarding phase 2 (13 Dec): on the first-win path the finger comes sooner (the car already faces
## the stand; a new player who does nothing for 2 s needs the controls, not the skyline).
const FIRST_FINGER_IDLE := 3.0
## First minute v3 (F 2026-12-14: "one thing at a time"; doc "First minute v3"): the first-win path
## runs in phases. "controls": the car stands under one card (the controls in a line, JEDŹMY! or ZNAM
## GRĘ); "drive": the stand objective, its ring and stop assist are live without the pickup text;
## "pickup": adds one line after DRIVE_FREE_S s of driving or when closing on the stand;
## "deliver": the guided order, no ticket (jobs.gd
## `_first_handover`); "" once the first win ended. A restart on a fresh save starts again at "controls".
const DRIVE_FREE_S := 8.0
const MOVING := 2.0
## Leave the first stand behind at this distance from its ring, or after LURE_LATEST seconds
## driven without the controls lesson active. Either ends the first win before pickup.
const LURE_AWAY := 400.0
## Astra review 14 Dec (F01): the stand is ~36 m ahead of the start, so DRIVE_FREE_S s of driving would
## take most cars past it. The pickup text can come sooner once the car closes within STAND_SOON m
## of the ring, with room to lift off and brake.
const STAND_SOON := 26.0
## The brake cue: this near the stand's ring and still over the catch speed, lifting off is too late.
const BRAKE_NEAR := 22.0
## The door (jobs.gd ARRIVE_SPEED 6 m/s in a 13 m ring): lifting off from over DOOR_LIFT_OVER coasts
## in; over DOOR_BRAKE_OVER inside BRAKE_NEAR it takes the brake.
const DOOR_LIFT_OVER := 9.0
const DOOR_BRAKE_OVER := 8.0
## Onboarding phase 2 (13 Dec, plan P4): back after WELCOME_AWAY_S (wallet.gd `away_seconds`), a car
## left standing WELCOME_IDLE s with no drive input gets one cue on the throttle and a toast that
## says where help is; a player who drives off at once sees nothing. Once a launch.
const WELCOME_AWAY_S := 72 * 3600
const WELCOME_IDLE := 4.0
## [intro] key: the player tapped SKIP TIPS on a cue (hud.gd `skip_tips`): no cue, hint or finger since.
const TIPS_OFF_KEY := "tips_off"
const LESSON_KEY := LessonSteps.DONE_KEY
const LESSON_STEPS := ["lesson_gas", "lesson_brake", "lesson_steer"]
const LESSON_TARGETS := ["gas", "brake", "steer"]
## How long each step's success stays up before the next (F 2026-12-19: GAS and STEER felt slow, BRAKE
## vanished at once on build 21): short for the first taps, longer for the stop.
const LESSON_DONE_HOLDS := [0.5, 0.9, 0.7]
## Classic's STEER is done after this long of steering, either way: a turn, not a brush of the thumb.
const LESSON_STEER_HOLD := 0.3
## Taught on the road (F 2026-12-22; build 21: the lesson hid while the order ran, so 0 of 7 new players
## did STEER, BRAKE or REVERSE): on the first delivery BRAKE is the stand's own cue (`_slow_tick`) and
## STEER comes up STEER_LEAD_S seconds before the order's next turn, STEER_NEAR to STEER_FAR m from it.
## The distance runs to the middle of the crossing: on Marszałkowska that is 20 m past its edge, so at 3 s and
## 40 m the cue came up as the car was already in the crossing.
const STEER_LEAD_S := 5.0
const STEER_NEAR := 75.0
const STEER_FAR := 120.0
## A wheel held this far over for LESSON_STEER_HOLD s while rolling: this player steers already.
const STEER_KNOWN := 0.35
signal lesson_hint(id: String, how: String)
var _lesson_step := -1
var _lesson_replaces_finger := false
var _lesson_seen := false
var _lesson_hold := 0.0
var _lesson_done_left := 0.0
var _lesson_steer_side := 0
var _lesson_first_aim := Vector3.ZERO
## The side STEER teaches at a turn now (-1 left, 1 right, 0 none), and how long the wheel has been over.
var _road_side := 0
var _steered_for := 0.0
var _pickup_toast_id: String = ""
const STAND_AT := 10.0
## First hour, step 1: the kebab is a lure, not a duty. With no order started by LURE_LATEST s the
## stand's arrow goes with one toast ("lure", not a beat of 6.2: no window), and the free minute
## before the choice card starts then, as after a delivery (or after the first order went back
## quietly, jobs.gd `first_gone`).
const LURE_LATEST := 90.0
## Build 20 plan v3 T1 (B20-6, F 2026-12-08: "if the player ignores the kebab, cancel it and go
## straight to Kebabulo's call"): a car that came within PASS_NEAR m of the first stand's ring and is
## now PASS_FAR m from it with no order on has driven past it: the lure is made at once (the first win
## ends "skipped" and his call comes, tajny_klient.gd AFTER_WIN), not at LURE_LATEST.
const PASS_NEAR := 30.0
const PASS_FAR := 70.0
## Engagement plan item 1 (2026-12-12): the guided stand takes the car only under jobs.gd
## FIRST_PULL_IN_SPEED (12 m/s), so a new driver who arrives fast just drives through it. Within
## SLOW_NEAR m of the ring, closing on it, and over SLOW_SPEED m/s, one line says to lift off
## (`stand_slow`), at most SLOW_TELLS times a launch and again only after the car has been PASS_FAR m
## away. SLOW_SPEED sits under the catch speed (onboarding plan 13 Dec: at 13 m/s a car at 12-13 m/s was
## refused with no word, and the line also spoke while driving away).
const SLOW_NEAR := 45.0
const SLOW_SPEED := 11.5
const SLOW_TELLS := 2
## After LATER to Kebabulo's call (`later_choice`), Janusz z Paszatem starts rolling up for the card with two
## things to do this many seconds later, once no card is up. It used to wait for the call gate (hud.gd `call_ok`), whose
## gap after a turned-down call is 300 s (pacing.json calls.decline_gap): the offer made to keep a
## player who said no came after most of them had quit (A3; bug hunt 10 Dec A07).
static var LATER_DELAY: float = Pacer.num("first_steps", "later_delay")
## The next launch's second try with Janusz (RETRY_KEY) waits longer: the player has only just sat down.
static var RETRY_DELAY: float = Pacer.num("first_steps", "retry_delay")
const RETRY_KEY := "janusz_retry"
## [intro] keys: the guide began on this save (it then carries on in later sessions until `done`),
## and the opening (the flyover, the Palace start) was seen.
const GUIDE_KEY := "guide"
const OPENED_KEY := "opened"
## The first win (F 2026-12-07, "First 10 minutes" plan): on the Tajny klient path the first kebab
## comes before Kebabulo's call. Saved in [intro] as "paid" (a delivery paid: HELI and the phone
## open) or "skipped" (the stand let go at LURE_LATEST: the call comes anyway, HELI waits for the
## first success). Once saved, a later session never holds the call again.
const FIRST_WIN_KEY := Wallet.FIRST_WIN_KEY
## A beat restored from the save counts as made this many seconds into the session (`restored`):
## after the kebab let go (`lure`) the choice card comes CHOICE_AFTER s after it, not in the first seconds.
const RESTORED_AT := 15.0
## --first10: the car is taken to the stand at ORDER_AT s.
const ORDER_AT := 15.0
## The six-tile beta card ("That was just a kebab", 2026-11-17) is retired (first 10 minutes plan
## row 4, F's go 2026-12-10): the QUESTS screen is the one overview, and the choice card is the one
## "what next?".
## First hour, step 3: the choice card's free minute after the first delivery (or the kebab let
## go), its latest second without either, and how long it stays up unanswered (then: just drive).
static var CHOICE_AFTER: float = Pacer.num("first_steps", "choice_after")
static var CHOICE_LATEST: float = Pacer.num("first_steps", "choice_latest")
const CHOICE_LIFE := 30.0
## The choice card waits for Janusz z Paszatem to stop behind the car (rivals.gd `call_first` with no
## prompt) at most this long, then shows anyway.
const CHOICE_HALINA_WAIT := 12.0
## Seconds of free driving, and since the last intro, before the next intro.
static var NEXT_GAP: float = Pacer.num("first_steps", "next_gap")
## The friends' calls (main.gd `_free_block`) wait for FRIENDS_STEPS ticked steps or FRIENDS_AFTER s
## of play, then at most one new friend every NEW_FRIEND_GAP s while the guide runs. F 2026-11-22: a
## player who skips the First steps and just drives must get the calls too (they are how the
## questlines are found), so FRIENDS_AFTER is a few minutes (was 12), and once open they stay open
## in later sessions (FRIENDS_KEY saved in [intro]).
static var FRIENDS_STEPS: float = Pacer.num("first_steps", "friends_steps")
static var FRIENDS_AFTER: float = Pacer.num("first_steps", "friends_after")
static var NEW_FRIEND_GAP: float = Pacer.num("first_steps", "new_friend_gap")
const FRIENDS_KEY := "friends_open"
## A friend's call yields to the guide's next intro once the player has been free this long (the
## intro itself comes at NEXT_GAP s).
const FRIENDS_YIELD := 20.0
## "What next?": the gold arrow to the nearest step left after this much free driving, for so long.
const WHAT_NEXT := 90.0
const WHAT_NEXT_SHOW := 25.0
## Help, not command (F 2026-12-10, "always randomly an arrow to Mirek's garage"): a step gets the
## "what next?" arrow at most WHAT_NEXT_MAX times in the save (wallet.intro WHAT_NEXT_KEY + id),
## and none again once the player has driven up to its place (seen it, chose not to go in). Before,
## it came back every WHAT_NEXT s of free driving for good, and the garage, which ticks only when its
## card opens at Mirek's, was most often the one step left with a place.
const WHAT_NEXT_MAX := 2
const WHAT_NEXT_KEY := "wn_"
## An intro that cannot be made now (Janusz has no lane near, no ride request fits) is tried again
## after this many seconds, and given up after FIRE_TRIES tries (so the guide never stalls on it).
const FIRE_RETRY := 2.0
const FIRE_TRIES := 15
const RESCUE_RING := 12.0
const TAPE_ID := "t_bulwary_2018"
## The guide's cassette (cassettes.json): on the BUW roof by the boulevards.
const CASSETTE_ID := "c01_buw"
const GUIDE_END := 1200.0
## The replay judges by here at the latest (after the last window, before verify.sh's 48000 frames).
const REPLAY_DEADLINE := 770.0
## An arrow stays at most this long (s), unless its beat is met first.
const HINT_S := 150.0
const GARAGE_HINT_S := 90.0
const HINT_COLOUR := Color("#ffd23f")
## The choice card (step 3, F's playtest 2026-11-16: a hook, not three equal buttons): Janusz z Paszatem
## flashes behind the car, her face on the left (`Portraits.badge`, her colour), the title, one taunt
## line with the route and the reward, and below three buttons one under the other: START RACE gold
## and taller (hud.gd `set_card_lead`), RIDES and FLY plain. The words are dialogue.json's
## first_steps group (`choice_words` fills in the numbers).
## What each button introduces, in order. JUST DRIVE is the card's ✕ (hud.gd `set_card_close`, the
## critique's point 1): the press CHOICE_CLOSE, past the three buttons, with no pick.
const CHOICE_CLOSE := 3
const CHOICE_PICKS := [["race"], ["ride"], ["heli"], []]
const CHOICE_COLOUR := Color("#ffd23f")
## Portraits looks up the rival by name.
const CHOICE_WHO := "Janusz z Paszatem"
## The end card: the jobs it needs, its words ([Polish, English]), its button ("POLISH|ENGLISH",
## hud.gd) and the repo's name (README's; as text, no link).
const END_JOBS := 10
const REPO := "aroundwarsaw.app"
const END_TITLE := ["DZIĘKI ZA GRĘ!", "Thanks for playing!"]
const END_BODY := [
	"To już koniec dema. Trzy mosty twoje, kebaby dowiezione, a Palma… dalej sztuczna.",
	"That's the end of the demo. Three bridges won, kebabs delivered, and the Palm… still fake.",
]
const END_FREE := ["Miasto zostaje otwarte: jedź, dokąd chcesz. Syrenki i kasety czekają.",
	"The city stays open: drive wherever you like. Syrenki and tapes still wait."]
## One line for both languages (the card has room for one): the data, the licence, the code.
const END_CREDITS := "© OpenStreetMap (ODbL), GUGiK"
const END_BUTTON := "JEDŹ DALEJ|FREE ROAM"
const END_COLOUR := Color("#ffd23f")
## The director's words, [Polish, English] (each at most 70 characters).
const LINES := {
	"stand": ["Kebab przed tobą: zwolnij w kółku.", "Kebab stand ahead: slow down in the ring."],
	"lure": ["Kebab poczeka na stoisku. Wpadnij, kiedy chcesz.", "The kebab will wait at the stand. Come by anytime."],
	"heli": ["Pogotowie lotnicze pożycza ci stary śmigłowiec: HELI", "The air ambulance lends you its old helicopter: HELI"],
	"flight_rescue": ["Wezwij akcję ratunkową w ZADANIACH.", "Request a helicopter rescue in QUESTS."],
	"powisle": ["Pod skarpą jest Powiśle. Zjedź w dół, do Wisły.", "Powiśle is below the escarpment: head down to the river."],
}

signal beat(id: String, how: String, at: float)
signal stand_approach(facts: Dictionary)
signal race_choice(owner: Object, decision: String, source: String)

var _approach_from := Vector2.ZERO
var _closest := INF
var _closest_speed := 0.0
var _cue_seen := false
var _entered := false
var _choice_source := "guide"
## A First steps tick (first_steps.gd): the step, how many are done now, and whether it was quiet
## (an old save's progress at the start: no reward).
signal step_ticked(id: String, n: int, quiet: bool)

## Set by main.gd.
var wallet: Node
var hud: CanvasLayer
var map: Node3D
var car: CharacterBody3D
var jobs: Node
## () -> bool: one of the side jobs is on (main.gd: the director's `job_on`: a kebab, the słoiki,
## a ride, the round-up, a trend job). jobs.gd answered for all of them before it joined the kit.
var job_on: Callable = func() -> bool: return false
var rivals: Node
var missions: Node
var police: Node
var tape: Node
var radio: Node
var districts: Node
var garage: Node
## cassettes.gd: the guide's cassette (null or not placed: KASETA's then card instead).
var cassettes: Node
## main.gd: the vehicle is the helicopter now.
var flying: Callable
## --first10: the replay's scripted triggers (with --autopilot), its lines, the check and the quit.
var scripted := false
## The replay's longest ride (m by road): one of 4.4 km made Powiśle 30 s late, with this bound it has about 100 s to spare.
const REPLAY_RIDE_M := 2500.0
## The guide runs on this save (`guide_due` at `begin`).
var guide := false
## This launch is the guide's first (`first_launch`): the opening flyover and the Palace start.
var opening := false
## The first-win path is on (Tajny klient's save, F 2026-12-07): the finger, the stand's arrow and
## its pinned short order, the lure; nothing else of the guide. `first_win_waits` holds the call.
var first_win := false
## First minute v3: the phase (see DRIVE_FREE_S), its start, the seconds driven in "drive" and since the
## arrow, the seconds standing still, the controls card up.
var phase := ""
var _phase_t := 0.0
var _driven := 0.0
var _arrow_driven := 0.0
var _idle := 0.0
var _controls_up := false
var _controls_line := ""
var _stand_last := INF
## The "what next?" card is owed (`later_choice`): Janusz's choice card once, when calls may ring.
var _later_due := false
var _later_at := 0.0
var _retry_due := false
## The choice card is the racer's offer alone (after Kebabulo's "not now", B20-7): START RACE or ✕.
var _race_only := false
## The card after LATER to Kebabulo's call: what its buttons do, in order ("race", "order"; [] on the
## other cards), and the stand the order starts at (jobs.gd `short_offer`).
var _later_picks: Array[String] = []
var _later_order: Dictionary = {}
## Chapter 1's opening (tajny_klient.gd, `link_tajny`): while Kebabulo is not answered yet the
## roadside offers wait too (`_hold_offers`).
var _tajny: Node
## The car came within PASS_NEAR m of the first stand (the first win's "passed").
var _stand_near := false
## The lift-off line (SLOW_NEAR): told this launch, and armed again once the car is PASS_FAR m away.
var _slow_told := 0
var _slow_armed := true
var _slow_last_d := INF  # the last tick's distance to the stand's ring: closing or leaving
## The guided door's cue: the last tick's distance, and told once this delivery.
var _door_last_d := INF
var _door_told := false
var _door_still := 0.0  # s without moving on the way to the door
## Back after a long gap (`welcome_due`): armed at `begin`, spent on the cue or on the first drive.
var _welcome := false
## --first-race: Janusz rolls up this many seconds into the run, whatever the guide (screenshots,
## the race's feel); -1: off.
var race_at := -1.0
## --end-card: the second the end card shows (the start's own cards and toasts are done by then).
var end_at := -1.0
## Seconds of play since `begin` (the title dismissed).
var t := 0.0
## Beat id -> the second it triggered, and how ("fired": the director; "met": the player).
var fired := {}
var how := {}
## DUE_ON beat -> the second it became due in this session (`judge`).
var due_at := {}
## The arrow: the point (INF: none), its word and when it goes.
var hint_at := Vector3.INF
var hint_word := ""
var hint_until := 0.0
## The bench's "first10" line.
var spent_usec := 0
var _running := false
var _tick_t := 0.0
var _delivered_t := -1.0
var _stand := -1
var _end_up := false
var _song := false
var _card_t := 0.0
var _call_t := 0.0
## The replay: the car's last finite position (for the NaN report).
var _last_pos := Vector3.ZERO
var _done_t := -1.0
var _input_base := 0
## An intro is close and waits for a free moment: new offers are held (`due`).
var offers_held := false
## Seconds the player has been free without a break (`facts`' free_for).
var _free_for := 0.0
## The choice card is up (since `_choice_t`); the intros its pick asks for first (`want`).
var _choice_up := false
var _choice_t := 0.0
## The choice beat asked Janusz to roll up and the card waits for her to stop (since `_choice_wait_t`);
var _choice_pending := false
var _choice_wait_t := 0.0
var _want: Array[String] = []
## The map's QUESTS screen (main.gd): Kebabulo's CO DALEJ and GRAJ n/6 open it (`link_tajny`).
var open_quests: Callable
## An intro that could not be made: not before this second again, and its tries.
var _retry_t := 0.0
var _tries := {}
## Jobs done (wallet.gd `jobs_done`) when the last intro came (`due`: one job between two intros).
var _jobs_at_intro := 0
## The First steps facts the signals latch (the race run, the call answered, the helicopter flown,
## the police met, the garage opened).
var _raced := false
var _answered := false
## The rescue call the guide let through has rung at least once (`rescue_owed`).
var _rescue_rang := false
var _flown := false
var _police_met := false
var _garage_opened := false
## The "First steps done" card is due (shown when free) or up.
var _all_due := false
var _all_up := false
## The friends' calls: the friends heard this session, and when the last new one rang (-1: none).
var _friends := {}
var _friend_t := -1.0
## An intro waits and the player has been free FRIENDS_YIELD s: it goes before a friend's call.
var _intro_next := false
## "What next?": free seconds counted, and the arrow is the one it showed.
var _next_free := 0.0
## The step the "what next?" arrow is up for ("" for none).
var _what_next_id := ""
var _what_next_seen := false
var _hint_orders := 0


# --- the rules (static: check_first10.gd tests them without the map) ---------------------------

## The guide runs on a fresh save (no jobs done, no złoty, no rung beaten), and on a save where it
## began (GUIDE_KEY) and has not finished yet, whatever was earned since.
static func guide_due(w: Node) -> bool:
	if w == null or w.intro.has("done"):
		return false
	if w.intro.has(GUIDE_KEY):
		return true
	return w.jobs_done() == 0 and int(w.zl) == 0 and w.ladder.is_empty()


## The first launch of the guide: the opening flyover, the song from its first bar and the start at
## the Palace (main.gd). Once seen (OPENED_KEY), a later session starts where the last one left off.
static func first_launch(w: Node) -> bool:
	return guide_due(w) and not w.intro.has(OPENED_KEY) and (not governed(w) or first_win_due(w))


## The beats an earlier session made, from the save's [intro] (beat id -> RESTORED_AT): the guide
## does not make them again. The kebab arrow shown (`stand`) with no order taken counts as let go
## (`lure`): the next session does not point at the stand again, and the free minute before the
## choice card starts at once (the "kebab" intro still brings the stand back later).
static func restored(intro: Dictionary) -> Dictionary:
	var out := {}
	for id: String in BEATS + ["lure", "kebab"]:
		if intro.has(id):
			out[id] = RESTORED_AT
	if out.has("stand") and not out.has("order") and not out.has("lure"):
		out["lure"] = RESTORED_AT
	if out.has("choice") and not out.has("race"):
		out["race"] = RESTORED_AT  # a side ticket that already appeared is consumed
	return out


## The end card is due: the final won, END_JOBS jobs done, not seen yet.
static func end_due(w: Node) -> bool:
	if w == null:
		return false
	return w.ladder.has(Ladder.FINAL_ID) and w.jobs_done() >= END_JOBS and not w.intro.has("end_seen")


## The beats the facts say happened by themselves (the player's doing).
## Facts: input, ordered, offered, raced, trap, rang, powisle, garage (bools), and `steps` (the
## First steps ticked: an intro whose step is done is met).
static func met(f: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if f.get("input", false):
		out.append("finger")
	if engaged(f):
		out.append_array(["stand", "order"])
	if f.get("raced", false):
		out.append("race")
	if f.get("trap", false):
		out.append("trap")
	if f.get("rang", false):
		out.append("rescue")
	if f.get("powisle", false):
		out.append("powisle")
	if f.get("garage", false):
		out.append("garage")
	var steps: Array = f.get("steps", [])
	for id: String in INTROS:
		if INTRO_STEP.has(id) and str(INTRO_STEP[id]) in steps and not id in out:
			out.append(id)
	return out


## The player has been at a stand (fix 2, 2026-12-10): the guided order is on (`ordered`) or any
## order was ever offered (`offered`, jobs.gd `orders_started`). The guide's `met` and `decide` read
## this, as before; the first win reads `ordered` alone (`first_win_decide`).
static func engaged(f: Dictionary) -> bool:
	return bool(f.get("ordered", false)) or bool(f.get("offered", false))


## The beats the director fires now, at second `now`, from the facts `f` (met's, plus: free,
## free_for (seconds free without a break), delivered_t (-1: no delivery yet), calling (a rival is
## rolling up), rescued, earned, roof_call (a helicopter-only call is up), want (the intros the
## choice card's pick asks for first), retry_t (no intro before this second), ways (beat -> "fired"
## or "met", as `how`), scripted) and the beats already triggered (`done`: beat -> second). "done"
## too, when the guide is over.
static func decide(now: float, f: Dictionary, done: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var free: bool = f.get("free", false)
	var is_done := func(id: String) -> bool: return done.has(id)
	if not is_done.call("finger") and not f.get("input", false) and now >= FINGER_IDLE:
		out.append("finger")
	if not is_done.call("stand") and not engaged(f) and now >= STAND_AT and free:
		out.append("stand")
	if not is_done.call("order") and f.get("scripted", false) and not engaged(f) and now >= ORDER_AT and free:
		out.append("order")
	if not is_done.call("lure") and is_done.call("stand") and not engaged(f) and now >= LURE_LATEST and free:
		out.append("lure")
	var delivered: float = f.get("delivered_t", -1.0)
	if delivered < 0.0 and is_done.call("lure"):
		delivered = float(done["lure"])
	# The choice card: CHOICE_AFTER s after the delivery (or the kebab let go), CHOICE_LATEST at the latest.
	if not is_done.call("choice") and free \
			and ((delivered >= 0.0 and now >= delivered + CHOICE_AFTER) or now >= CHOICE_LATEST):
		out.append("choice")
	# The helicopter's toast never waits once a rescue is done or a call needs it.
	if not is_done.call("heli") and (f.get("rescued", false) or f.get("roof_call", false)):
		out.append("heli")
	if is_done.call("choice"):
		var nxt := next_intro(now, f, done)
		if nxt != "":
			out.append(nxt)
	if not is_done.call("done") and (now >= GUIDE_END or (is_done.call("choice") and _all_intros(done, out))):
		out.append("done")
	return out


## The intro the director makes now ("" for none): the choice card's pick first (`want`), at once
## when free; else the first in INTROS not done yet whose turn it can be (`_intro_ready`), once the player
## has been free NEXT_GAP s and the last intro (or the choice) is NEXT_GAP s back.
static func next_intro(now: float, f: Dictionary, done: Dictionary) -> String:
	if not f.get("free", false) or now < float(f.get("retry_t", 0.0)):
		return ""
	for id: String in f.get("want", []):
		if not done.has(id) and _intro_ready(id, f, done):
			return id
	if float(f.get("free_for", 0.0)) < NEXT_GAP or now - last_intro(done, f.get("ways", {})) < NEXT_GAP:
		return ""
	return waiting_intro(f, done)


## The first intro in INTROS not done yet that may come now, free or not ("" for none).
static func waiting_intro(f: Dictionary, done: Dictionary) -> String:
	for id: String in INTROS:
		if not done.has(id) and _intro_ready(id, f, done):
			return id
	return ""


## The second of the last intro the director made, or of the choice card (-INF: none yet). `ways`
## (beat -> "fired" or "met"): a step the player did alone does not count.
static func last_intro(done: Dictionary, ways := {}) -> float:
	var last := -INF
	for id: String in INTROS + ["choice"]:
		if done.has(id) and str(ways.get(id, "fired")) == "fired":
			last = maxf(last, float(done[id]))
	return last


## An intro's own condition: Janusz is not rolling up already; the
## garage after the first earnings.
static func _intro_ready(id: String, f: Dictionary, _done: Dictionary) -> bool:
	match id:
		"race":
			return not f.get("calling", false)
		"garage":
			return bool(f.get("garage_ready", false)) and not "garage" in f.get("steps", [])
	return true


static func _all_intros(done: Dictionary, now_out: Array) -> bool:
	for id: String in INTROS:
		if not done.has(id) and not id in now_out:
			return false
	return true


## What the guide holds new offers for now (empty: nothing): the choice card before it has come
## (the first Łuber request comes after it), then the intro waiting once a job was done since the
## last intro (`jobs_since`): one job between two intros, so a player who takes every ride still
## meets each intro (run 12, 2026-11-03: the call came 83 s late behind a ride), and a rider gets
## rides between them; and the rescue call the guide let through until it rings (`rescue_owed`).
static func due(_now: float, f: Dictionary, done: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if done.has("done"):
		return out
	if not done.has("choice"):
		out.append("choice")
		return out
	if f.get("rescue_owed", false):
		out.append("rescue")
	if f.get("jobs_since", false) or not f.get("want", []).is_empty():
		var w := waiting_intro(f, done)
		if w != "":
			out.append(w)
	return out


## [problems] for a run's triggers against WINDOWS: a beat missing, late, or fired before its window.
## `due_s` (beat -> second): when a DUE_ON beat became due; the run was judged at `done["done"]`.
static func judge(done: Dictionary, ways: Dictionary, due_s := {}) -> Array[String]:
	var out: Array[String] = []
	var judged := float(done.get("done", INF))
	for id: String in BEATS:
		var w: Vector2 = WINDOWS[id]
		var until := w.y
		if DUE_ON.has(id) and due_s.has(id):
			until = maxf(w.y, float(due_s[id]) + DUE_GRACE)
		if not done.has(id):
			if not DUE_ON.has(id):
				out.append("%s never triggered (window %.0f-%.0f s)" % [id, w.x, w.y])
			elif due_s.has(id) and judged >= float(due_s[id]) + DUE_GRACE:
				out.append("%s never triggered (due at %.1f s: %s)" % [id, float(due_s[id]), DUE_ON[id]])
			continue
		var at := float(done[id])
		if at > until + 0.5:
			out.append("%s late: %.1f s (window %.0f-%.0f s)" % [id, at, w.x, w.y])
		elif str(ways.get(id, "")) == "fired" and at < w.x - 0.5:
			out.append("%s fired early: %.1f s (window %.0f-%.0f s)" % [id, at, w.x, w.y])
	return out


## The friends' calls wait (`friends_wait`): `steps` ticked, `now` s of play, the last new friend's
## call at `friend_t` (-1: none yet); `intro_next`: one of the guide's intros waits and the player has
## been free FRIENDS_YIELD s, so it goes first (one thing at a time: the replay of 2026-11-15 took
## Szymek's boat race between two intros and Mirek's garage never came in its window).
## `opened`: an earlier session already opened them (FRIENDS_KEY in [intro]), so a player who only
## drives in short sessions is not held again each time (F 2026-11-22).
static func friends_held(steps: int, now: float, friend_t: float, intro_next := false, opened := false) -> bool:
	if not opened and steps < int(FRIENDS_STEPS) and now < FRIENDS_AFTER:
		return true
	if intro_next:
		return true
	return friend_t >= 0.0 and now - friend_t < NEW_FRIEND_GAP


## The end card's words: [title, body, title_en, body_en].
static func end_words() -> PackedStringArray:
	return PackedStringArray([END_TITLE[0],
			"%s %s\n%s · %s" % [END_BODY[0], END_FREE[0], END_CREDITS, REPO],
			END_TITLE[1],
			"%s %s\n%s · %s" % [END_BODY[1], END_FREE[1], END_CREDITS, REPO]])  # UI-F12: the credits in both


static func _today() -> int:
	var d := Time.get_date_dict_from_system()
	return int(d["year"]) * 10000 + int(d["month"]) * 100 + int(d["day"])


# --- the node ----------------------------------------------------------------------------------

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE


## Install the guide after its activities are joined, with the same world services they use.
func install(ctx: GameCtx, director: Activities, opening_story: Node) -> void:
	wallet = ctx.wallet
	hud = ctx.hud
	map = ctx.map
	car = ctx.car
	jobs = ctx.jobs
	rivals = ctx.rivals
	missions = ctx.missions
	police = ctx.police
	radio = ctx.radio
	job_on = director.job_on
	automatic_offers_held = director.automatic_offers_held
	_foreground_tick = director.foreground_tick
	scripted = ctx.flags.first10_flag and ctx.flags.autopilot
	if scripted and jobs != null and jobs.get("rides") != null:
		jobs.rides.road_max = REPLAY_RIDE_M
	_held_cue = int(Hints.STEER_CUES.get(ctx.flags.hint_flag, 0))
	var story_on: bool = (opening_story != null and opening_story.active) or governed(wallet)
	var want_opening: bool = ctx.flags.show_title or ctx.flags.opening_drive
	var want_start: bool = ctx.flags.first10_flag or want_opening
	for a in director.list:
		if a.tag == "boar_rush":
			_boars = a
			_boars.opening_banked = _boars_banked
			director.run_ended.connect(_delivery_run_ended)
			break
	_choice_auto = ctx.flags.autopilot
	delivery_pause = ctx.delivery_choice_up
	setup(want_start and not story_on, want_opening, want_start and story_on)
	var lesson_enabled: bool = not ctx.flags.autopilot and not ctx.flags.no_hints
	_lesson_replaces_finger = lesson_enabled and (guide or first_win)
	var saved_step := int(wallet.intro.get(LessonSteps.STEP_KEY, -1))
	if lesson_enabled and not wallet.intro.has(LESSON_KEY):
		if saved_step >= LessonSteps.LessonStep.GAS and saved_step < LessonSteps.LessonStep.COUNT:
			_lesson_step = saved_step
		elif guide or first_win:
			_lesson_step = LessonSteps.LessonStep.GAS
	director.race_committed.connect(_on_lesson_race_committed)
	if opening_story != null:
		link_tajny(opening_story)
	if ctx.flags.end_card_flag:
		end_at = 1.0
	if ctx.flags.first_race_flag:
		race_at = 1.0


var _foreground_tick: Callable
var _foreground := true


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT]:
		_foreground = false
	elif what in [NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN]:
		_foreground = true


## Hooks up the cards, the tape and the First steps' signals, and holds what the guide holds (on a
## fresh save). Called once the city is built (before the title is dismissed). `want_opening`: the
## opening flyover on a first launch even when the guide is not run (PT-80, F 2026-12-03: Tajny
## klient takes the guide's place on a fresh save, and the flyover had gone with it).
##
## `want_first_win` (F 2026-12-07): Tajny klient's fresh save gets the first win before the call
## (`first_win_due`): the stand pinned, its arrow and line, the finger, the lure (`first_win_decide`).
func setup(want_guide: bool, want_opening := false, want_first_win := false) -> void:
	guide = want_guide and guide_due(wallet)
	opening = (guide or want_opening) and first_launch(wallet)
	first_win = not guide and want_first_win and first_win_due(wallet)
	if hud != null and hud.get("messages") is Messages:
		var messages := hud.get("messages") as Messages
		var opening_career := governed(wallet)
		messages.opening_active = opening_career and not StoryArc.is_cleared(StoryArc.TAJNY_KEY, wallet.intro, wallet.jobs)
		if opening_career:
			var seconds := Activities.saved_foreground(wallet)
			if seconds < Messages.OPENING_CONTROL_S:
				messages.arm_opening(seconds)
		elif first_win:
			messages.arm_opening()
	if wallet != null and int(wallet.intro.get(RETRY_KEY, 0)) > 0 and not wallet.intro.has("choice_pick"):
		_retry_due = true
		_later_at = RETRY_DELAY
	if first_win:
		# First minute v3: a fresh save starts at the controls card again; beats an earlier launch
		# saved are not restored (a saved "stand" restored a lure, so a restart ended the first win).
		_to_phase("controls")
		if jobs != null and "first_guided" in jobs:
			jobs.first_guided = true
		if jobs != null:
			_stand = jobs.first_stand()
			if _stand >= 0:
				jobs.pin_first(_stand)
				var ring: Vector3 = jobs.stand_ring(_stand)
				print("first10: the first win's stand %d, its ring %.0f m from the start (%.0f, %.0f)" % [_stand,
						Vector2(ring.x, ring.z).distance_to(START), ring.x, ring.z])
	elif (not guide and jobs != null and wallet != null and not governed(wallet)
			and int(wallet.intro.get(FIRST_WIN_KEY, 0)) == Wallet.FIRST_WIN_SKIPPED and not Wallet.first_success(wallet)):
		# The ungoverned opening keeps its short-order ticket after a skip.
		jobs.pin_first(jobs.first_stand())
	if guide:
		fired = restored(wallet.intro)
		for id: String in fired:
			how[id] = "saved"
		if not wallet.intro.has(GUIDE_KEY):
			wallet.intro[GUIDE_KEY] = _today()
			wallet.save()
	if hud != null:
		hud.card_pressed.connect(_on_card)
		if "tips_off" in hud:  # a check's toy HUD has no cues
			hud.tips_off = wallet != null and int(wallet.intro.get(TIPS_OFF_KEY, 0)) == 1
			hud.lesson_must = first_win
			hud.tips_skipped.connect(_on_tips_skipped)
			hud.lesson_tapped.connect(_on_lesson_tap)
			hud.steer_picked.connect(_on_steer_picked)
			if hud.get("settings_panel") != null:  # Pause → JAK GRAĆ?: tips on/off and replay
				hud.settings_panel.tips_on = func() -> bool: return not hud.tips_off
				hud.settings_panel.changed.connect(_on_panel)
	if tape != null and tape.has_signal("played"):
		tape.played.connect(_on_tape)
	if missions != null and missions.has_signal("accepted"):
		missions.accepted.connect(func() -> void: _answered = true)
	if police != null and police.has_signal("chase_ended"):
		police.chase_ended.connect(_on_police_end)
	if garage != null and garage.has_signal("opened"):
		# G2: MOJE AUTO opens the same card from the map, his invitation the roof screen in the street; only a visit at Mirek's ticks the step.
		garage.opened.connect(func() -> void:
			if not str(garage.get("mode")) in ["mine", "remote"]:
				_garage_opened = true
				# Astra bug hunt 2026-12-07 C14: opening the garage can pause the guide immediately.
				_tick_step("garage", false))
	if guide:
		# What an earlier session's intros let go stays let go.
		if missions != null:
			missions.held = not fired.has("rescue")
		if garage != null:
			garage.held = not fired.has("garage")
		# 2026-11-01 (F, beta): the helicopter and the map teleport are open from the first second;
		# the "heli" intro stays as a hint.
		# Kuba's padel call (the story's next chapter) waits for the guide's end (trend_job.gd `padel_held`).
		_hold_padel(true)
		if jobs != null:
			_stand = jobs.first_stand()
			if _stand >= 0:
				jobs.pin_first(_stand)
	if _stand >= 0 and jobs.has_signal("first_entered") and not jobs.first_entered.is_connected(sample_stand):
		jobs.first_entered.connect(sample_stand)
	# First steps: what an existing save already shows ticks quietly, with no reward.
	if wallet != null:
		var bought := FirstSteps.bought(wallet.cars, wallet.tune, wallet.nitro)
		for id in FirstSteps.from_wallet(wallet.jobs, wallet.ladder, bought):
			_tick_step(id, true)
		if wallet.has_signal("job_paid"):
			wallet.job_paid.connect(_on_job_paid)
	if jobs != null and jobs.has_signal("first_dropped") and not jobs.first_dropped.is_connected(_on_first_dropped):
		jobs.first_dropped.connect(_on_first_dropped)
	if jobs != null and jobs.has_signal("first_delivery_started"):
		jobs.first_delivery_started.connect(_on_first_delivery_started)
	if jobs != null and jobs.has_signal("first_helped"):
		jobs.first_helped.connect(func(what: String) -> void: beat.emit("first_lost", what, t))
	if jobs != null and jobs.has_signal("first_receipt_changed"):
		jobs.first_receipt_changed.connect(_on_first_receipt)
	_refresh_access()
	print("first10: guide %s%s%s%s; first steps %d/%d" % ["on" if guide else ("first win" if first_win else "off"), " (scripted)" if scripted else "",
			", first stand %d" % _stand if guide else "",
			", resumed: %s" % ", ".join(PackedStringArray(fired.keys())) if guide and not fired.is_empty() else "",
			steps_done(), FirstSteps.IDS.size()])


## The clock starts (the title is gone, or there was none).
func begin() -> void:
	_running = true
	if hud != null and hud.get("messages") is Messages:
		hud.messages.start_control()
	# The tap that closed the title is not "the first touch" of the drive.
	_input_base = int(hud.input_ms) if hud != null else 0
	if opening and wallet != null and not wallet.intro.has(OPENED_KEY):
		_keep(OPENED_KEY, _today())
	_welcome = wallet != null and wallet.has_method("away_seconds") and int(wallet.away_seconds()) >= WELCOME_AWAY_S \
			and not first_win and not guide
	if _welcome:
		beat.emit("welcome_back", "armed", float(wallet.away_seconds()) / 86400.0)  # at: days away
	if wallet != null and wallet.has_method("played"):
		wallet.played()  # from now on saves stamp seen_at (a title-only launch keeps the old one)
	if phase == "controls":
		_show_controls()


func _process(dt: float) -> void:
	if _held_cue != 0:
		hold_steer_cue(_held_cue)
	if not _running:
		return
	_lesson_frame(dt)
	if _foreground and _foreground_tick.is_valid() and (first_win or governed(wallet)) and not holds_car():
		_foreground_tick.call(dt)
		hud.messages.control_tick(dt)
	var t0 := Time.get_ticks_usec()
	t += dt
	_tick_t += dt
	if _tick_t >= TICK and TickTurns.mine(self, _tick_t - TICK):
		_tick_t = minf(_tick_t - TICK, TICK)  # keep the remainder: the driving clocks count in TICK steps (Astra review v3 F22)
		tick()
	spent_usec += Time.get_ticks_usec() - t0


# --- the first win (F 2026-12-07, the "First 10 minutes" plan) -------------------------------------

## A save that gets the first win: no delivery paid yet and none of it saved (the plan: control, a first
## win by ~90 s, then the story's call). An older save, or one with a job done, goes straight on.
static func first_win_due(w: Node) -> bool:
	return w != null and not w.intro.has(FIRST_WIN_KEY) and w.jobs_done() == 0 \
			and int(w.intro.get(StoryArc.TAJNY_KEY, 0)) == 0 and not w.intro.has(StoryArc.TAJNY_NO) \
			and not StoryArc.is_cleared(StoryArc.TAJNY_KEY, w.intro, w.jobs)


## Establish the production opening before any worker can credit its first payment.
static func prepare_career(w: Node) -> void:
	if w == null or governed(w) or StoryArc.is_cleared(StoryArc.TAJNY_KEY, w.intro, w.jobs):
		return
	if w is Wallet and w.loaded_version == 0:
		w.intro[Wallet.DELIVERY_CHOICE_KEY] = DeliveryPick.WAITING
	w.intro[StoryArc.OPENING_RULES] = 1
	w.intro[StoryArc.TAJNY_OWED] = 1
	w.save()


static func governed(w: Node) -> bool:
	return w != null and w.intro.has(StoryArc.OPENING_RULES)


## An opening result ends the guided hold. A checkpoint or historic access can also open the phone.
static func phone_available(w: Node) -> bool:
	return not governed(w) or int(w.intro.get(FIRST_WIN_KEY, 0)) in [Wallet.FIRST_WIN_PAID, Wallet.FIRST_WIN_SKIPPED] \
			or int(w.intro.get(StoryArc.TAJNY_KEY, 0)) > 0 or heli_available(w)


## Migration preserves flight that was earned under the former first-payment rule.
static func heli_available(w: Node, fixture_access := true) -> bool:
	if not governed(w):
		return fixture_access
	return w.intro.has(Wallet.LEGACY_FLIGHT) or StoryArc.is_cleared(StoryArc.TAJNY_KEY, w.intro, w.jobs)


## Keep flight tied to the same save decision as take-off, including historic access.
func _refresh_access() -> void:
	if governed(wallet) and hud != null:
		if "flight_access" in hud:
			hud.flight_access = heli_available.bind(wallet)
		hud.set_vehicle_shown(phone_available(wallet))


## Kebabulo's call waits (tajny_klient.gd `wait_first`): the first-win path runs and has not ended.
func first_win_waits() -> bool:
	return first_win and wallet != null and not wallet.intro.has(FIRST_WIN_KEY)


## The first-win path's beats (pure, for check_first10.gd): the finger at FINGER_IDLE with no touch,
## the stand objective from GO, the lure at LURE_AWAY or LURE_LATEST with no order. Then
## the outcome (`first_win_result`): "paid" once a delivery was paid, "skipped" once the lure was made
## or the guided order was let go.
## Fix 2 (2026-12-10): `ordered` is the guided order on now (jobs.gd `first_on`), not "any offer was
## ever made": an offer at another stand or a station, declined, held the lure (and so the result and
## Kebabulo's call) for the whole session. Neither the arrow nor the lure comes once a delivery has
## ended (`delivered_t`): a paid job of any kind is the win, in the same tick.
static func first_win_decide(now: float, f: Dictionary, done: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var free: bool = f.get("free", false)
	var open: bool = not f.get("ordered", false) and float(f.get("delivered_t", -1.0)) < 0.0
	var ph := str(f.get("phase", "pickup"))
	# First minute v3: the finger once, for a car that has not moved FIRST_FINGER_IDLE s after the card.
	if not done.has("finger") and ph in ["drive", "pickup"] and not f.get("moved", false) and float(f.get("idle", now)) >= FIRST_FINGER_IDLE:
		out.append("finger")
	if not done.has("stand") and open and ph in ["drive", "pickup"] and free:
		out.append("stand")
	var gone_off: bool = float(f.get("arrow_driven", 0.0)) >= LURE_LATEST or float(f.get("stand_d", 0.0)) >= LURE_AWAY
	if not done.has("lure") and open and ph in ["drive", "pickup"] and gone_off and free:
		out.append("lure")
	return out


## First minute v3: the phase after `phase` from the facts (pure, for check_first10.gd). "controls"
## ends only on the card (`card_pressed`); "drive" goes to "pickup" after DRIVE_FREE_S s driven, or
## sooner once the car closes on the stand within STAND_SOON m (`stand_soon`);
## a guided order on is "deliver" from "drive" or "pickup"; an ended delivery or a let-go order ends it.
static func phase_next(ph: String, f: Dictionary) -> String:
	if ph in ["", "controls"]:
		return ph
	if float(f.get("delivered_t", -1.0)) >= 0.0:
		return ""
	if f.get("ordered", false):
		return "deliver"
	if ph == "drive" and (float(f.get("driven", 0.0)) >= DRIVE_FREE_S or f.get("stand_soon", false)):
		return "pickup"
	return ph


## How the first win ended ("" while it runs): a paid delivery wins over a lure made the same tick.
static func first_win_result(f: Dictionary, done: Dictionary) -> String:
	if float(f.get("delivered_t", -1.0)) >= 0.0:
		return "paid" if f.get("paid", false) else "skipped"  # a guided order let go: no win, the call comes
	if done.has("lure") and not f.get("ordered", false):
		return "skipped"
	return ""


func _first_win_tick(f: Dictionary) -> void:
	if _tajny != null and _tajny.has_method("idle") and not bool(_tajny.idle()):
		_first_win_end("skipped")  # Astra round 2 R02: the player called Kebabulo from QUESTS: the lesson gives way
		return
	if phase == "controls":
		if hud != null and not _controls_up:
			_show_controls()
		elif hud != null and not hud.card_is(self):
			_controls_up = false  # taken down by something else: shown again next look
		elif hud != null and controls_line() != _controls_line:
			_controls_up = false  # the scheme, the keys or the pad changed under it (Astra review F17)
			hud.hide_card()
			_show_controls()
		return
	var speed := _speed()
	var moving: bool = speed > MOVING and bool(f.get("free", false)) and not bool(f.get("flying", false))
	_idle = 0.0 if moving else _idle + TICK
	if moving:
		_driven += TICK
		if phase in ["drive", "pickup"] and _lesson_step != LessonSteps.LessonStep.GAS:
			_arrow_driven += TICK
		if not fired.has("finger"):
			_trigger("finger", "met")  # driving: the finger is not needed
	f["phase"] = phase
	f["moved"] = _driven > 0.0
	f["idle"] = _idle
	f["driven"] = _driven
	f["arrow_driven"] = _arrow_driven
	var sd := _stand_d()
	f["stand_d"] = sd
	f["stand_soon"] = sd > 0.0 and sd < STAND_SOON and sd < _stand_last
	_stand_last = sd
	var next := phase_next(phase, f)
	var entered_pickup := phase != "pickup" and next == "pickup"
	_to_phase(next)
	f["phase"] = phase
	if phase in ["pickup", "deliver"]:
		_slow_tick(f)
		_door_tick()
	# Only the guided order itself counts as met (Astra review F03: an order offered at another stand made
	# `engaged` true and the arrow never came).
	if f.get("ordered", false) and not fired.has("order"):
		_trigger("order", "met")
	for id in first_win_decide(t, f, fired):
		_fire(id)
	if hint_shown() and hint_word == "KEBAB" and f.get("ordered", false):
		hint_at = Vector3.INF  # the order is on: the job's own route takes over
	var result := first_win_result(f, fired)
	if result != "":
		_first_win_end(result)
		if result == "skipped" and fired.has("lure") and hud != null and not governed(wallet):
			var words := FirstSteps.words("fm_wait")
			hud.toast(str(words[0]), str(words[1]), Messages.QUEST_LINE)
	elif entered_pickup and hud != null and hint_shown():
		var words := FirstSteps.words("fm_pickup")
		_pickup_toast_id = "toast:%s\n%s" % [words[0], words[1]]
		hud.toast(str(words[0]), str(words[1]), Messages.QUEST_LINE, "first_pickup", true)


## The car's speed now (0 with no car).
func _speed() -> float:
	if car == null:
		return 0.0
	return (car.vel as Vector3).length() if "vel" in car else car.velocity.length()


## Metres from the car to the first stand's ring (0 when either is unknown).
func _stand_d() -> float:
	if car == null or jobs == null or _stand < 0:
		return 0.0
	var ring: Vector3 = jobs.stand_ring(_stand)
	if ring == Vector3.INF:
		return 0.0
	var at := _car_at()
	return Vector2(at.x - ring.x, at.z - ring.z).length()


## Where the car is (its own position when a check's stand-in car is not in a tree).
func _car_at() -> Vector3:
	return car.global_position if car.is_inside_tree() else car.position


## First minute v3: into phase `p`. The controls card holds the stands; the whole first
## minute keeps the optional voices quiet (messages.gd `guided`: the host, the city's chatter,
## flavour toasts) and main.gd's hints wait (`guided`).
func _to_phase(p: String) -> void:
	if p == phase:
		return
	phase = p
	_phase_t = t
	_idle = 0.0
	if jobs != null and "first_hold" in jobs:
		jobs.first_hold = p == "controls"
		jobs.first_only = p in ["drive", "pickup"]
	var m: Variant = hud.get("messages") if hud != null else null
	if p != "pickup" and _pickup_toast_id != "":
		if m is Object and m.has_method("withdraw"):
			m.withdraw(_pickup_toast_id)
		_pickup_toast_id = ""
	if m is Messages:
		m.set_opening_phase(p)
	if missions != null and "lesson_hold" in missions:
		missions.lesson_hold = p != ""
	print("first10: first minute %s at %.1f s" % [p if p != "" else "over", t])
	beat.emit("fm_" + (p if p != "" else "over"), "met", t)
	if p == "drive":
		_fire("stand")


## The first minute runs a guided step: main.gd holds the optional hints (hints.gd) meanwhile.
func guided() -> bool:
	return first_win and phase != "" and first_win_waits()


## Step 1: the car stands still under the controls card (main.gd `_read_input`, as under the title).
func holds_car() -> bool:
	return _running and phase == "controls" and first_win_waits()


## The stop assist brakes into the first stand's ring from GO to pickup (main.gd `_stop_assist`).
func assist_at() -> Vector3:
	if phase not in ["drive", "pickup"] or jobs == null or _stand < 0:
		return Vector3.INF
	return jobs.stand_ring(_stand)


## Step 1, the controls card (F 2026-12-14: minimal text): the welcome, one tag line, the controls in
## one short line for the scheme and input now (`controls_line`), JEDŹMY!
func _show_controls() -> void:
	if hud == null or hud.cards_up():
		return
	var tag: Array = FirstSteps.words("fm_tag")
	var lines := controls_words()
	var go: Array = FirstSteps.words("fm_go")
	hud.show_card(str(tag[0]), str(lines[0]),
			PackedStringArray(["%s|%s" % [go[0], go[1]]]), CHOICE_COLOUR, false,
			str(tag[1]), str(lines[1]))
	if hud.has_method("compact_welcome"):
		hud.compact_welcome()
	hud.own_card(self, true)
	_controls_up = true
	_controls_line = controls_line()
	beat.emit("fm_card", "fired", t)


## The controls card's line id for the scheme and input now (dialogue.json fm_ctl_*): Classic touch with
## the strip or the arrows, Point/Fixed touch, keys, pad.
func controls_line() -> String:
	if hud == null or not ("scheme" in hud):
		return "fm_ctl_gas"
	var id := input_id("fm_ctl", int(hud.scheme), hud.get("pad_mode") == true, hud.get("touch_off") == true)
	if id == "fm_ctl_gas" and hud.has_method("_arrows_on") and bool(hud.call("_arrows_on")):
		id = "fm_ctl_arrows"
	return id


## The controls line [pl, en], the pad's trigger names filled in.
func controls_words() -> Array:
	var w: Array = FirstSteps.words(controls_line())
	return [Gamepad.fmt(str(w[0])), Gamepad.fmt(str(w[1]))]


## The controls card answered: JEDŹMY! starts the free drive with the controls lesson. There is no way past the
## lesson (F 2026-12-26: "let everybody go through it"; it had ZNAM GRĘ): it is done by driving, and a player who
## already steers never sees that step.
func _controls_pick() -> void:
	_controls_up = false
	if hud != null and hud.card_is(self):
		hud.hide_card()
	_input_base = int(hud.input_ms) if hud != null and "input_ms" in hud else 0
	_driven = 0.0
	_to_phase("drive")


## Called only from the guide branch that actually presents the arrow.
func hint_presented() -> void:
	if hint_word == "KEBAB":
		_cue_seen = true
	if _what_next_id.is_empty() or _what_next_seen:
		return
	_what_next_seen = true
	if _what_next_id == "kebab":
		_hint_orders = jobs.orders_started()
	var key := WHAT_NEXT_KEY + _what_next_id
	_keep(key, int(wallet.intro.get(key, 0)) + 1)
	if hud != null:
		var words := FirstSteps.words("what_next")
		var left := FirstSteps.left(wallet.intro).size()
		hud.toast(words[0] % left, words[1] % left)


## Sample on the guide clock. Leaving on the approach side is a turn back.
## The car has to leave the outer radius before another entry can count.
func sample_stand(offset: Vector2, speed: float, entered: bool) -> void:
	var d := offset.length()
	if _entered:
		if not entered and d > PASS_FAR:
			_entered = false
			_cue_seen = false
		return
	if d < PASS_NEAR or entered:
		if _closest == INF:
			_approach_from = offset
		if d < _closest:
			_closest = d
			_closest_speed = speed
	if _closest == INF or (not entered and d <= PASS_FAR):
		return
	var outcome := "turned" if _approach_from.dot(offset) > 0.0 else "passed"
	stand_approach.emit({
		"distance_band": "under_7" if _closest < 7 else ("7_11" if _closest < 11 else "11_30"),
		"speed_band": "under_8" if _closest_speed < 8 else ("8_12" if _closest_speed < 12 else "12_plus"),
		"seen": _cue_seen, "outcome": "entered" if entered else outcome})
	_entered = entered
	_closest = INF
	_cue_seen = false


## The lift-off cue on a fast approach to the guided stand (SLOW_NEAR). Pure rules in `slow_due` and
## `stand_cue`. Onboarding phase 2 (13 Dec): no toast; a teaching cue on the REAL control (hud.gd
## `coach`): "let go" on GAS (or over the car where the throttle is a finger, a key or a trigger), then
## BRAKE once lifting is too late, gone the moment the car is slow enough, takes the order or leaves.
func _slow_tick(f: Dictionary) -> void:
	if _stand < 0 or jobs == null or car == null or hud == null or not ("vel" in car) or not hud.has_method("coach"):
		return
	var ring: Vector3 = jobs.stand_ring(_stand)
	if ring == Vector3.INF:
		return
	var d := Vector2(car.global_position.x - ring.x, car.global_position.z - ring.z).length()
	if d > PASS_FAR:
		_slow_armed = true
	var speed: float = (car.vel as Vector3).length()
	var closing := d < _slow_last_d
	_slow_last_d = d
	var ordered := bool(f.get("ordered", false))
	var delivered := float(f.get("delivered_t", -1.0)) >= 0.0
	var up: String = hud.coach_up()
	var cue := stand_cue(d, speed, closing, ordered, delivered, up in ["lift", "brake_stand"])
	if cue == "":
		if up in ["lift", "brake_stand"]:
			hud.coach_off(up)
		return
	if up == "" and not slow_due(d, speed, _slow_armed, _slow_told, ordered, delivered):
		return  # a new approach: only SLOW_TELLS times a launch, re-armed past PASS_FAR
	var shown: bool = hud.coach(cue, lift_words(cue), "brake" if cue == "brake_stand" else hud.gas_target(), 4.0)
	if shown and up == "":
		_slow_told += 1
		_slow_armed = false
		beat.emit("stand_slow", "fired", t)


## The cue the stand's approach wants now (pure, for check_first10.gd): "brake_stand" within BRAKE_NEAR
## m still over the catch speed, "lift" closing over SLOW_SPEED inside SLOW_NEAR, "" otherwise (slow
## enough, leaving, the order on or a delivery ended). `up`: a stand cue is already showing, which
## keeps it while the car is still too fast even if this tick's distance did not shrink.
static func stand_cue(d: float, speed: float, closing: bool, ordered: bool, delivered: bool, up: bool) -> String:
	if ordered or delivered or d >= SLOW_NEAR or speed <= SLOW_SPEED or not (closing or up):
		return ""
	return "brake_stand" if d < BRAKE_NEAR and speed > Jobs.FIRST_PULL_IN_SPEED else "lift"


## The words of a stand cue for the input in use now (tips.json `hints`): the throttle is GAS on
## Classic touch, the finger on Point, W on keys, the trigger on a pad.
func lift_words(cue: String) -> String:
	if cue == "brake_stand":
		return Hints.words_of("brake_stand")
	return Gamepad.fmt(Hints.words_of(input_id("lift", int(hud.scheme), bool(hud.pad_mode), bool(hud.touch_off))))


## The cue's words id for the controls in use (pure): `prefix` + _gas (Classic touch), _point (Point or
## Fixed touch), _key / _pad (Classic), _key_point / _pad_point (Point or Fixed: the keys and the stick aim).
static func input_id(prefix: String, scheme: int, pad: bool, keys: bool, arrows := false) -> String:
	var point := scheme != DriveControls.CLASSIC
	if pad:
		return prefix + ("_pad_point" if point else "_pad")
	if keys:
		return prefix + ("_key_point" if point else "_key")
	if prefix == "lesson_steer" and not point and arrows:
		return "lesson_steer_arrows"
	return prefix + ("_point" if point else "_gas")


## The words of lesson step `id` for the controls and language in use, rebuilt only when one of them
## changes (not every frame): [words, title], keyed by `_lesson_words_key`. At a turn (`side`) they say
## which way.
var _lesson_words_key := ""
var _lesson_words_cache: Array = ["", ""]
## The side --hint=steer_left / steer_right holds the STEER cue up for, 0 none (`hold_steer_cue`).
var _held_cue := 0


func _lesson_words(id: String, arrows: bool, side := 0) -> String:
	var key := "%s|%d|%s|%s|%s|%s|%d" % [id, int(hud.scheme), str(hud.pad_mode), str(hud.touch_off), str(arrows), str(Lang.code), side]
	if key != _lesson_words_key:
		_lesson_words_key = key
		var words_id := input_id(id, int(hud.scheme), bool(hud.pad_mode), bool(hud.touch_off), arrows)
		if side != 0:
			words_id = words_id.replace("lesson_steer", "lesson_left" if side < 0 else "lesson_right")
		_lesson_words_cache = [Gamepad.fmt(Hints.words_of(words_id)),
				Hints.words_of(id + "_title")]
	return _lesson_words_cache[0]


## The lesson samples the controls after the ordinary drive path applies them to the car.
func _lesson_frame(dt: float) -> void:
	if _lesson_step < 0 or hud == null or car == null:
		return
	if hud.tips_off:
		_end_lesson("skipped")
		return
	_road_side = _road_lesson(dt) if first_win_waits() and not holds_car() else 0
	if _lesson_step < 0:
		return
	var road := first_win_waits() and _lesson_step > LessonSteps.LessonStep.GAS
	# The pickup line may still be queued behind a stand cue.
	var pickup_reading: bool = false
	if _pickup_toast_id != "":
		pickup_reading = hud.messages.has_request(_pickup_toast_id)
		if not pickup_reading:
			_pickup_toast_id = ""
	if pickup_reading or holds_car() or car.parked or not hud.lesson_allowed() \
			or (_road_side == 0 if road else bool(side_busy.call())) \
			or (police != null and int(police.phase) != 0) or (rivals != null and rivals.busy()) \
			or (missions != null and not missions.idle()):
		if hud.has_method("coach_off"):
			hud.coach_off("drive_lesson")
		_lesson_hold = 0.0
		return
	var id: String = LESSON_STEPS[_lesson_step]
	var target: String = LESSON_TARGETS[_lesson_step]
	var arrows: bool = target == "steer" and hud.spotlight_target_rect("steer_arrows").has_area()
	var words: String = _lesson_words(id, arrows, _road_side)
	var title: String = _lesson_words_cache[1]
	if arrows:
		target = "steer_arrows"
	elif target != "steer" and (int(hud.scheme) != DriveControls.CLASSIC or not hud.spotlight_target_rect(target).has_area()):
		target = "car"
	var already_up: bool = hud.lesson_step() == _lesson_step
	var confirming := _lesson_done_left > 0.0
	var was_confirming: bool = confirming and hud.lesson_success_visible(_lesson_step)
	var shown: bool = hud.lesson_coach(_lesson_step, target, title, words, confirming, _road_side)
	if not already_up or not shown:
		_lesson_hold = 0.0
	if not shown:
		return
	if not _lesson_seen:
		_lesson_seen = true
		lesson_hint.emit(id, "shown")
	# An interrupted confirmation resumes at full visibility before spending more time.
	if confirming:
		if was_confirming:
			_lesson_done_left -= dt
			if _lesson_done_left <= 0.0:
				_advance_lesson("done")
				_lesson_frame(0.0)
		return
	if not already_up:
		return
	var done := false
	match _lesson_step:
		LessonSteps.LessonStep.GAS:
			done = car.throttle > 0.0 and not car.braking
		LessonSteps.LessonStep.STEER:
			# The wheel input alone counts: a player who has not pressed GAS yet can still learn to steer.
			done = _lesson_steer_changed(dt)
		LessonSteps.LessonStep.BRAKE:
			done = car.braking
	if done:
		_lesson_done_left = float(LESSON_DONE_HOLDS[_lesson_step])
		hud.lesson_coach(_lesson_step, target, title, words, true, _road_side)


## --hint=steer_left / steer_right (hints.gd STEER_CUES): the cue as `_lesson_frame` shows it, held up.
func hold_steer_cue(side: int) -> void:
	var arrows: bool = hud.spotlight_target_rect("steer_arrows").has_area()
	var words: String = _lesson_words(LESSON_STEPS[LessonSteps.LessonStep.STEER], arrows, side)
	hud.lesson_coach(LessonSteps.LessonStep.STEER, "steer_arrows" if arrows else "steer", _lesson_words_cache[1], words, false, side)


## The lesson on the first delivery: what the road asks for, when it asks. Returns the side STEER
## teaches now (0: nothing to show). BRAKE never has a ticket here: the stand's cue shows it to a car that
## comes in too fast, and braking or taking the order ends the step. STEER skips a player who steers already.
func _road_lesson(dt: float) -> int:
	if _lesson_step > LessonSteps.LessonStep.GAS and _lesson_done_left > 0.0:
		if hud.lesson_success_visible(_lesson_step):
			return _road_side
		_advance_lesson("done")  # done on the road, then covered: nothing to come back for
		return 0
	var rolling: bool = car.forward_speed > MOVING
	var ordered: bool = jobs != null and jobs.has_method("first_on") and bool(jobs.first_on())
	_steered_for = _steered_for + dt if rolling and _steers() else 0.0
	if _lesson_step == LessonSteps.LessonStep.GAS:
		# Driving without the ticket (another caption had its place): GAS must not hold up the rest.
		if ordered or (rolling and car.throttle > 0.0 and hud.lesson_step() != _lesson_step):
			_advance_lesson("known")
		return 0
	if _lesson_step == LessonSteps.LessonStep.BRAKE:
		if rolling and car.braking:
			_advance_lesson("done")
		elif ordered:
			_advance_lesson("unneeded")
		return 0
	if hud.lesson_step() != _lesson_step and _steered_for >= LESSON_STEER_HOLD:
		_advance_lesson("known")
		return 0
	if not ordered or int(jobs.stage) != Jobs.Stage.DELIVER:
		return 0
	var door: Vector3 = jobs.target_position()
	var door_m := Vector2(car.global_position.x - door.x, car.global_position.z - door.z).length() if door.is_finite() else INF
	return steer_due(jobs.first_turn(), car.forward_speed, door_m)


## The side of the turn STEER teaches now, 0 none (pure, for check_first10.gd): `turn` is the route's
## next one (target_route.gd `next_turn`). The last SLOW_NEAR m before the door belong to its own cue.
static func steer_due(turn: Dictionary, speed: float, door_m: float) -> int:
	if door_m < SLOW_NEAR or float(turn.get("dist_m", INF)) > clampf(speed * STEER_LEAD_S, STEER_NEAR, STEER_FAR):
		return 0
	return int(turn.get("side", 0))


## The player holds a real turn. Classic's own input only (`steer_now` also holds the wall's help).
func _steers() -> bool:
	if int(hud.scheme) == DriveControls.CLASSIC:
		return absf(car.steer) >= STEER_KNOWN
	return car.target_dir != Vector3.ZERO and absf(car.steer_now) >= STEER_KNOWN


## Classic needs one real turn, left or right (UI critique 2026-12-21: both ways kept players in the step). Point and Fixed need two distinct requested headings.
func _lesson_steer_changed(dt: float) -> bool:
	if int(hud.scheme) == DriveControls.CLASSIC:
		## car.steer is positive to the left; a new direction starts a new hold.
		var side := -int(signf(car.steer)) if absf(car.steer) > DriveControls.STEER_DEAD else 0
		if side != _lesson_steer_side or side == 0 or (_road_side != 0 and side != _road_side):
			_lesson_hold = 0.0
		_lesson_steer_side = side
		if side == 0 or (_road_side != 0 and side != _road_side):
			return false
		_lesson_hold += dt
		if _lesson_hold < LESSON_STEER_HOLD:
			return false
		hud.set_lesson_sides(side < 0, side > 0)
		return true
	var aim: Vector3 = car.target_dir
	if aim == Vector3.ZERO:
		return false
	if _lesson_first_aim == Vector3.ZERO:
		_lesson_first_aim = aim
	return _lesson_first_aim.angle_to(aim) >= deg_to_rad(DriveControls.REAIM)


func _on_lesson_tap(step: int) -> void:
	if step == _lesson_step and hud.lesson_step() == step and _road_side == 0:
		_advance_lesson("tap")


## ARROWS or SLIDER picked on the controls card or the STEER step (main.gd saves it). The step starts
## over on the new control; the card's own line follows it at the next tick.
func _on_steer_picked(_key: String, value: Variant) -> void:
	lesson_hint.emit(LESSON_STEPS[LessonSteps.LessonStep.STEER], "slider" if int(value) == 1 else "arrows")
	if _lesson_step == LessonSteps.LessonStep.STEER:
		var seen := _lesson_seen
		_reset_lesson_step()
		_lesson_seen = seen


func _advance_lesson(how_: String) -> void:
	lesson_hint.emit(LESSON_STEPS[_lesson_step], how_)
	_lesson_step += 1
	if _lesson_step == LessonSteps.LessonStep.COUNT:
		_end_lesson("")
	else:
		_reset_lesson_step()
		wallet.save_lesson_step(_lesson_step)


func _reset_lesson_step() -> void:
	_lesson_seen = false
	_lesson_hold = 0.0
	_lesson_done_left = 0.0
	_lesson_steer_side = 0
	_lesson_first_aim = Vector3.ZERO
	_road_side = 0


func _end_lesson(outcome: String) -> void:
	if _lesson_step < 0:
		return
	if outcome != "" and _lesson_seen:
		lesson_hint.emit(LESSON_STEPS[_lesson_step], outcome)
	_lesson_step = -1
	_reset_lesson_step()
	if hud != null and hud.has_method("coach_off"):
		hud.coach_off("drive_lesson")
	wallet.save_lesson_step(_lesson_step)


## A committed race ends the opening tour through the same transaction as a first-win exit.
func _on_lesson_race_committed() -> void:
	if _lesson_step < 0:
		return
	if first_win_waits():
		_first_win_end("skipped")
	else:
		_end_lesson("skipped")


## The guided order's door (onboarding phase 2): the same cue as the stand's, with the door's own
## numbers (jobs.gd ARRIVE m ring, ARRIVE_SPEED): "slow down" on the throttle while closing fast,
## BRAKE inside BRAKE_NEAR still over DOOR_BRAKE_OVER. Once per delivery; gone once slow or arrived.
func _door_tick() -> void:
	if jobs == null or car == null or hud == null or not ("vel" in car) or not hud.has_method("coach"):
		return
	var up: String = hud.coach_up()
	var on: bool = jobs.first_on() and int(jobs.stage) == Jobs.Stage.DELIVER
	var at: Vector3 = jobs.target_position() if on else Vector3.INF
	if at == Vector3.INF:
		_door_still = 0.0
		if up in ["door_lift", "door_brake", "door_go"]:
			hud.coach_off(up)
		_door_last_d = INF
		_door_told = false  # told once per delivery, as the comment says (14 Dec review)
		return
	var d := Vector2(car.global_position.x - at.x, car.global_position.z - at.z).length()
	var closing := d < _door_last_d
	_door_last_d = d
	var speed := (car.vel as Vector3).length()
	# Let go for the pickup's film and not pressed again since: GAS once more, for a car standing far from the door.
	_door_still = _door_still + TICK if speed < MOVING else 0.0
	if _door_still >= FIRST_FINGER_IDLE and d >= SLOW_NEAR:
		hud.coach("door_go", _lesson_words(LESSON_STEPS[LessonSteps.LessonStep.GAS], false, 0), hud.gas_target(), 4.0)
		return
	if up == "door_go":
		hud.coach_off(up)
		return
	var cue := door_cue(d, speed, closing, up in ["door_lift", "door_brake"])
	if cue == "":
		if up in ["door_lift", "door_brake"]:
			hud.coach_off(up)
		return
	if up == "" and _door_told:
		return
	if hud.coach(cue, Hints.words_of(cue), "brake" if cue == "door_brake" else hud.gas_target(), 4.0) and up == "":
		_door_told = true
		beat.emit("door_slow", "fired", t)


## The door's cue (pure, for check_first10.gd): "door_brake" within BRAKE_NEAR m over DOOR_BRAKE_OVER,
## "door_lift" closing inside SLOW_NEAR over DOOR_LIFT_OVER, "" otherwise. `up` keeps a cue while still fast.
static func door_cue(d: float, speed: float, closing: bool, up: bool) -> String:
	if d >= SLOW_NEAR or not (closing or up):
		return ""
	if d < BRAKE_NEAR and speed > DOOR_BRAKE_OVER:
		return "door_brake"
	return "door_lift" if speed > DOOR_LIFT_OVER else ""


## Pause → JAK GRAĆ? (settings_panel.gd): "tips" 0 off / 1 on (as SKIP TIPS, or back on), "tips_replay"
## (on, and hints.gd shows its hints again at their next fitting moment: hud.tips_replay).
func _on_panel(key: String, value: Variant) -> void:
	if key not in ["tips", "tips_replay"] or wallet == null:
		return
	var on := key == "tips_replay" or int(value) == 1
	hud.tips_off = not on
	if not on:
		wallet.hold_save()
		_end_lesson("skipped")
		hud.spotlight_off()  # as SKIP TIPS: what teaches now goes at once
		hud.ghost_finger(false)
	_keep(TIPS_OFF_KEY, 0 if on else 1, key != "tips_replay")
	if not on:
		wallet.release_save()
	if key == "tips_replay":
		hud.tips_replay = true
		hud.ghost_finger(false)
		_lesson_step = LessonSteps.LessonStep.GAS
		wallet.save_lesson_step(_lesson_step)
		_reset_lesson_step()
		if hud.has_method("clear_lesson_fit"):
			hud.clear_lesson_fit()
		if hud.has_method("coach_off"):
			hud.coach_off("drive_lesson")
	beat.emit("tips_" + ("replay" if key == "tips_replay" else ("on" if on else "off")), "met", t)


## Back after a long gap: the cue once the car has stood WELCOME_IDLE s untouched, or nothing once it drives.
func _welcome_tick(f: Dictionary) -> void:
	if hud == null or car == null or not hud.has_method("coach"):
		return
	var moved := bool(f.get("input", false)) or (car.vel as Vector3).length() > 1.0
	match welcome_step(t, moved, bool(f.get("free", false)) and not bool(f.get("flying", false)), bool(hud.tips_off)):
		"drop":
			_welcome = false
		"show":
			var id := input_id("welcome", int(hud.scheme), bool(hud.pad_mode), bool(hud.touch_off))
			if hud.coach("welcome", Gamepad.fmt(Hints.words_of(id)), hud.gas_target(), 6.0):
				_welcome = false
				var help := _hint_pair("welcome_help")
				hud.toast(str(help[0]), str(help[1]))
				beat.emit("welcome_back", "fired", t)


## What the welcome does this look (pure, for check_first10.gd): "drop" once the player drives or tips
## are off, "show" after WELCOME_IDLE s standing free, "" while it waits.
static func welcome_step(now: float, moved: bool, free: bool, tips_off: bool) -> String:
	if moved or tips_off:
		return "drop"
	return "show" if now >= WELCOME_IDLE and free else ""


## A tips.json hint as [pl, en] (a toast shows one language itself).
static func _hint_pair(id: String) -> Array:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(Hints.FILE))
	var w: Dictionary = ((d as Dictionary).get("hints", {}) as Dictionary).get(id, {}) if d is Dictionary else {}
	return [str(w.get("pl", "")), str(w.get("en", ""))]


## SKIP TIPS was tapped (hud.gd): kept in the save, said to the stats.
func _on_tips_skipped() -> void:
	if wallet != null:
		wallet.hold_save()
		_end_lesson("skipped")
		if int(wallet.intro.get(TIPS_OFF_KEY, 0)) != 1:
			_keep(TIPS_OFF_KEY, 1)
		wallet.release_save()
	beat.emit("tips_off", "met", t)


## True when the lift-off line is due: near the guided stand, too fast to be taken, armed, not told
## SLOW_TELLS times yet, no order on and no delivery ended (pure, for check_first10.gd).
static func slow_due(d: float, speed: float, armed: bool, told: int, ordered: bool, delivered: bool) -> bool:
	return armed and told < SLOW_TELLS and not ordered and not delivered and d < SLOW_NEAR and speed > SLOW_SPEED


## Which opening this launch plays, for the stats (play_stats.gd super property `opening`):
## "first_win" (a fresh save with Tajny klient: the kebab before the story), "guide" (the old guide),
## "none" (an ordinary launch: the opening is behind the player).
func opening_path() -> String:
	if guide:
		return "guide"
	return "first_win" if first_win_waits() else "none"


## One of the guide's marks in the save's `intro`, written and saved at once.
func _keep(key: String, value: Variant, persist := true) -> void:
	wallet.intro[key] = value
	if persist:
		wallet.save()


## Chapter starts belong to StoryQuests. The guide owns the opening's timing and race choice.
func link_tajny(tajny: Node) -> void:
	tajny.open_quests = open_quests
	tajny.wait_first = first_win_waits
	if jobs != null and "call_first" in jobs and tajny.has_method("win_call_pending"):
		jobs.call_first = tajny.win_call_pending  # no ordinary order before Kebabulo's opening call
	if jobs != null and "opening_offer" in jobs and tajny.has_method("receipt_offer"):
		jobs.opening_offer = _receipt_offer
		if "choice_receipt_due" in jobs:
			jobs.choice_receipt_due = _will_offer_delivery
		jobs.opening_answer = tajny.receipt_answer
	if tajny.has_signal("opening_skipped") and not tajny.opening_skipped.is_connected(_on_opening_skipped):
		tajny.opening_skipped.connect(_on_opening_skipped)
	if tajny.has_signal("put_off") and not tajny.put_off.is_connected(later_choice):
		tajny.put_off.connect(later_choice)
	_tajny = tajny
	if "boars_offer" in tajny:
		tajny.first_choice_pending = _delivery_holds_call
		tajny.boars_offer = _boars_offer
		tajny.boars_reply = _boars_reply


func _on_opening_skipped() -> void:
	if first_win_waits():
		_first_win_end("skipped")
	else:
		_end_lesson("skipped")
	_opening_cleared()


func _opening_cleared() -> void:
	_refresh_access()
	if hud != null and hud.get("messages") is Messages:
		hud.messages.opening_active = false


## Pay and skip both release the phone. The chapter's settlement releases flight.
func _first_win_end(result: String) -> void:
	wallet.hold_save()
	_end_lesson("skipped")
	_to_phase("")
	if hint_word == "KEBAB":
		hint_at = Vector3.INF
	if hud != null and hud.has_method("coach_off"):
		hud.coach_off()
		hud.lesson_must = false
	if jobs != null and "first_hold" in jobs:
		jobs.first_hold = false
		jobs.first_only = false
		if governed(wallet) or result == "paid":
			jobs.retire_first()
		elif not bool(jobs.first_on()):
			jobs.first_guided = false
	_keep(FIRST_WIN_KEY, Wallet.FIRST_WIN_PAID if result == "paid" else Wallet.FIRST_WIN_SKIPPED)
	if _tajny != null:
		_tajny.queue_win_call(_first_receipt)
	wallet.release_save()
	_refresh_access()
	if hud != null:
		hud.ghost_finger(false)
		if result == "paid" and not governed(wallet):
			hud.set_vehicle_shown(true)
			# The guided receipt says it (jobs.gd `_unlock_line`), also when this runs inside its payment (round 2 R16).
			if jobs == null or not (bool(jobs.get("unlock_told")) or (jobs.has_method("first_on") and bool(jobs.first_on()))):
				hud.toast(LINES["heli"][0], LINES["heli"][1])
	print("first10: first win %s at %.1f s" % [result, t])
	beat.emit("first_win", result, t)


var _first_receipt := false


## Retire the pickup directions before Jobs publishes the delivery destination.
func _on_first_delivery_started() -> void:
	if first_win_waits():
		if hint_word == "KEBAB":
			hint_at = Vector3.INF
		_to_phase("deliver")


## The job owns receipt lifetime, including automatic dismissal and cancellation.
func _on_first_receipt(open: bool) -> void:
	_first_receipt = open
	if hud != null and hud.get("messages") is Messages:
		hud.messages.set_opening_receipt(open)
	if not open and _tajny != null:
		_tajny.first_receipt_closed()
		if _delivery_pick() == DeliveryPick.PENDING:
			_delivery_tick.call_deferred()


# --- what comes after the first kebab ---------------------------------------------------------

enum DeliveryPick { WAITING, PENDING, DRIVE, STORY, BOARS, BOARS_BANKED, DONE }

var delivery_pause: Callable
var _boars: Node
var _delivery_screen: DeliveryChoice
var _choice_auto := false


func _delivery_pick() -> int:
	return int(wallet.intro.get(Wallet.DELIVERY_CHOICE_KEY, -1)) if wallet != null else -1


func _will_offer_delivery() -> bool:
	return _delivery_pick() == DeliveryPick.WAITING and _boars != null and _tajny != null \
			and _tajny.choice_ready() and int(wallet.jobs.get("kebab", 0)) == 0


func _delivery_pending() -> bool:
	return _delivery_pick() == DeliveryPick.PENDING


## The normal call waits for the choice and for the boars-first handoff, including after a quit.
func _delivery_holds_call() -> bool:
	return _delivery_pick() in [DeliveryPick.PENDING, DeliveryPick.BOARS, DeliveryPick.BOARS_BANKED]


func _receipt_offer(closing: Object) -> Dictionary:
	return {} if _delivery_pending() else _tajny.receipt_offer(closing)


## After the receipt's owner has finished, or when that receipt was already paid before a quit.
func _delivery_tick() -> bool:
	if not _running or wallet == null:
		return false
	var state := _delivery_pick()
	if state == DeliveryPick.PENDING:
		if _first_receipt:
			return false
		if _boars == null or _tajny == null or not _tajny.choice_ready():
			_keep(Wallet.DELIVERY_CHOICE_KEY, DeliveryPick.DRIVE)
			return false
		if _delivery_screen != null:
			return true
		if not delivery_pause.is_valid() or not hud.visible or str(_boars.start_blocker.call()) != "" or hud.modal_open():
			return false
		_show_delivery_choice()
		return true
	if state == DeliveryPick.BOARS:
		if _boars != null:
			_boars.start_from_choice()
		else:
			_keep(Wallet.DELIVERY_CHOICE_KEY, DeliveryPick.DRIVE)
	elif state == DeliveryPick.BOARS_BANKED and _tajny != null and _tajny.choice_ready():
		wallet.hold_save()
		if _tajny.invite_after_boars():
			_keep(Wallet.DELIVERY_CHOICE_KEY, DeliveryPick.DONE)
		wallet.release_save()
	elif state == DeliveryPick.STORY and _boars != null \
			and StoryArc.is_done(StoryArc.TAJNY_KEY, wallet.intro, wallet.jobs):
		_boars.offer_after_story(_boars_offer_answered.bind(DeliveryPick.BOARS),
				_boars_offer_answered.bind(DeliveryPick.DONE))
	return false


func _show_delivery_choice() -> void:
	_delivery_screen = DeliveryChoice.new()
	_delivery_screen.name = "DeliveryChoice"
	_delivery_screen.safe_area = hud.menu_rect
	_delivery_screen.picked.connect(_pick_delivery)
	hud.release_all()
	hud.add_child(_delivery_screen)
	_delivery_screen.open(_boars.opening_pay())
	hud.stand_alone(_delivery_screen)
	delivery_pause.call(true)
	beat.emit("delivery_choice", "shown", t)
	if _choice_auto:
		_pick_delivery.call_deferred(DeliveryChoice.DISMISS)


## The delivery choice owns Back even while it is waiting for the pedals to go quiet.
func back() -> bool:
	if _delivery_screen == null:
		return false
	_delivery_screen.back()
	return true


func _pick_delivery(index: int) -> void:
	if _delivery_screen == null:
		return
	# Forgotten before it hides: hiding lets go of a button under a resting finger (the thumb on the slider), and that
	# press came back in here as a pick of its own and won.
	var screen := _delivery_screen
	_delivery_screen = null
	screen.hide()
	screen.queue_free()
	delivery_pause.call(false)
	wallet.hold_save()
	var pick := DeliveryPick.DRIVE
	if index == 0 and _tajny.start_from_choice():
		pick = DeliveryPick.STORY
	elif index == 1 and _boars.start_from_choice():
		pick = DeliveryPick.BOARS
	else:
		_tajny.drive_picked()
	_keep(Wallet.DELIVERY_CHOICE_KEY, pick)
	wallet.release_save()
	var how := "story" if pick == DeliveryPick.STORY else ("boars" if pick == DeliveryPick.BOARS else "drive")
	beat.emit("delivery_choice_pick", how, t)


func _boars_banked() -> void:
	if _delivery_pick() == DeliveryPick.BOARS:
		var after_story := StoryArc.is_done(StoryArc.TAJNY_KEY, wallet.intro, wallet.jobs)
		_keep(Wallet.DELIVERY_CHOICE_KEY, DeliveryPick.DONE if after_story else DeliveryPick.BOARS_BANKED, false)


## An explicit in-game quit ends the hunt. Closing the app leaves the saved pick to resume it.
func _delivery_run_ended(a: Node, _how: String, _seconds: float) -> void:
	if a == _boars and _delivery_pick() == DeliveryPick.BOARS:
		var after_story := StoryArc.is_done(StoryArc.TAJNY_KEY, wallet.intro, wallet.jobs)
		_keep(Wallet.DELIVERY_CHOICE_KEY, DeliveryPick.DONE if after_story else DeliveryPick.DRIVE)


func _boars_offer() -> Dictionary:
	if _delivery_pick() != DeliveryPick.STORY or _boars == null:
		return {}
	return {"button": DeliveryChoice.words("boars_next"), "body": DeliveryChoice.words("boars_next_line")}


func _boars_reply(taken: bool) -> void:
	wallet.hold_save()
	if not taken:
		_boars_offer_answered(DeliveryPick.DONE)
	elif _boars.start_from_choice():
		_boars_offer_answered(DeliveryPick.BOARS)
	wallet.release_save()


func _boars_offer_answered(pick: DeliveryPick) -> void:
	_keep(Wallet.DELIVERY_CHOICE_KEY, pick)


## LATER to Kebabulo's call leads somewhere: once per save, two things to do close by (`_show_later`).
func later_choice() -> void:
	if guide or _retry_due or fired.has("choice") or (wallet != null and (wallet.intro.has("choice_pick") or wallet.intro.has("choice"))):
		return
	_later_due = true
	_later_at = t + LATER_DELAY


## Kebabulo's invitation, or what LATER to it leads to, is still open: the map's hint waits (hints.gd).
func invites() -> bool:
	return _first_receipt or _delivery_pick() == DeliveryPick.PENDING or _later_due or _choice_pending or _choice_up \
			or (_tajny != null and _tajny.has_method("win_call_pending") and bool(_tajny.win_call_pending()))


## The player rang Kebabulo back meanwhile: there is no gap to fill, now or after the chapter.
func _story_taken() -> bool:
	return _tajny != null and int(_tajny.saved) != 0


## The guide is running now (a fresh save, not finished yet): everything it points at is the main
## line's first chapter (main_line.gd).
func guide_on() -> bool:
	return guide and _running and not fired.has("done")


## An arrow is up.
func hint_shown() -> bool:
	return hint_at != Vector3.INF


## First steps ticked in this save (first_steps.gd).
func steps_done() -> int:
	return FirstSteps.count(wallet.intro) if wallet != null else 0


## The friends' calls wait now (main.gd `_free_block`, `_ev_free`): while the guide runs, until
## FRIENDS_STEPS steps or FRIENDS_AFTER s, then while an intro waits for its turn (`_intro_next`) and
## NEW_FRIEND_GAP s after each new friend's first call.
## Before step 3 the whole guide held them (it ran about ten minutes).
func friends_wait() -> bool:
	if first_win_waits():
		return true  # Astra round 2 R12: no friend or rescue call into the unfinished first minute, however long
	return guide_on() and friends_held(steps_done(), t, _friend_t, _intro_next, _friends_saved())


## The friends may call at all (the QUESTLINES tab's head, main.gd `_fill_map_list`): no guide, or
## FRIENDS_STEPS steps, FRIENDS_AFTER s of play, or an earlier session opened them. The one-at-a-time
## spacing after that is `friends_wait`'s.
func friends_open() -> bool:
	return not guide_on() or _friends_saved() or steps_done() >= int(FRIENDS_STEPS) or t >= FRIENDS_AFTER


func _friends_saved() -> bool:
	return wallet != null and wallet.intro.has(FRIENDS_KEY)


## The friends opened in this session (steps or time): saved, so the next session doesn't hold them.
func _friends_save() -> void:
	if wallet == null or not guide_on() or _friends_saved():
		return
	if steps_done() < int(FRIENDS_STEPS) and t < FRIENDS_AFTER:
		return
	_keep(FRIENDS_KEY, _today())
	print("first10: the friends may call (%d steps, %.1f s)" % [steps_done(), t])


## An activity of the kit's phone rang (main.gd, the director's `rang`): `tag` names it. A friend
## heard for the first time this session starts the NEW_FRIEND_GAP s wait for the next new one.
func friend_rang(tag: String) -> void:
	if _friends.has(tag):
		return
	_friends[tag] = t
	if guide_on():
		_friend_t = t
		print("first10: a new friend rang (%s) at %.1f s" % [tag, t])


## One look: the facts, the First steps, the beats met and fired, the arrow, the cards.
func tick() -> void:
	if _delivery_tick():
		return
	var f := facts()
	_free_for = _free_for + TICK if f["free"] else 0.0
	f["free_for"] = _free_for
	_steps_tick(f)
	_friends_save()
	f["steps"] = FirstSteps.done(wallet.intro) if wallet != null else []
	if guide and not fired.has("done"):
		for id in met(f):
			if not fired.has(id):
				_trigger(id, "met")
		for id in decide(t, f, fired):
			# "done" comes with the last intros in one tick; an intro that waited instead (the ride's
			# request over a card's quiet time: hud.gd `offer_ok`) is not made, so the guide is not over
			# yet (the nightly first10 replay of 2026-11-30 ended with the ride never made).
			if id == "done" and t < GUIDE_END and not _all_intros(fired, []):
				continue
			_fire(id)
		_follow_up(f)
	if first_win_waits():
		_first_win_tick(f)
	elif jobs != null and jobs.has_method("first_on") and bool(jobs.first_on()):
		_door_tick()  # a guided order re-offered after its ticket ran out (the first win ended skipped)
	if _welcome:
		_welcome_tick(f)
	var order_held := (_retry_due or _later_due or _choice_pending or _choice_up) and bool(automatic_offers_held.call())
	if _retry_due and not order_held and f["free"] and not f["flying"] and t >= _later_at \
			and hud != null and not hud.cards_up() and not first_win_waits() and not opening_unanswered():
		_retry_due = false
		_stage_choice(true, "retry")
	if _later_due and _story_taken():
		_later_due = false
	if _later_due and not order_held and not guide and f["free"] and not f["flying"] and t >= _later_at:
		if fired.has("choice") or (wallet != null and wallet.intro.has("choice_pick")) or (_tajny != null and _tajny.declines > 1):
			_later_due = false
		else:
			_fire("choice")
			_later_due = not fired.has("choice")
	# A rival's RACE prompt during LATER_DELAY takes Janusz's slot: call_first refuses a PROMPT.
	# Keep competing offers held until Janusz's race-only invitation is resolved.
	_hold_offers((guide and not due(t, f, fired).is_empty()) or first_win_waits() or opening_unanswered()
			or _retry_due or (not guide and (_later_due or _choice_pending or _choice_up))
			or (jobs != null and jobs.has_method("short_on") and bool(jobs.short_on())))
	_intro_next = guide and fired.has("choice") and not fired.has("done") and _free_for >= FRIENDS_YIELD \
			and waiting_intro(f, fired) != ""
	if _choice_pending:
		if rivals == null or not rivals.first_waiting() or t - _choice_wait_t > CHOICE_HALINA_WAIT:
			_miss_choice()
		elif not order_held and not f["flying"] and rivals.first_stopped() and not hud.cards_up() and not bool(side_busy.call()):
			_choice_pending = false
			_show_choice()
	if _choice_up:
		if not hud.card_is(self) or order_held or f["flying"] or bool(side_busy.call()):
			_pick(CHOICE_CLOSE, "displaced")
		elif t - _choice_t >= CHOICE_LIFE:
			_pick(CHOICE_CLOSE, "unanswered")
	if hint_shown():
		var met_hint := _hint_met(f)
		if t > hint_until or met_hint:
			if met_hint and _what_next_seen:
				_keep(WHAT_NEXT_KEY + _what_next_id, WHAT_NEXT_MAX)
			hint_at = Vector3.INF
		elif _what_next_id == "race":
			hint_at = _step_at("race")
	if f["flying"] and f["free"]:
		_flight_tip()
	_what_next_tick(f)
	if _all_due and not _all_up and f["free"] and not f["rang"]:
		_show_all_card()
	if not _end_up and f["free"] and not f["rang"] and end_due(wallet):
		show_end_card()
	if end_at >= 0.0 and t >= end_at:
		end_at = -1.0
		show_end_card()
	if race_at >= 0.0 and t >= race_at and rivals != null:
		if rivals.call_first():
			race_at = -1.0
	if scripted:
		_script(f)


## Kebabulo's call holds the automatic roadside offers while his opening invitation has priority.
## B20-8 (F 2026-12-08): right after the first delivery Janusz z Paszatem's RACE prompt came up by itself,
## before his call; the first win's hold had let go of the offers at the payout.
func opening_unanswered() -> bool:
	return _tajny != null and is_instance_valid(_tajny) and bool(_tajny.holds_opening())


## Holds (or lets go of) what comes by itself: Łuber's requests, the "Na czasie" offers and the
## rivals' RACE prompts.
## A ride already under way runs on; only new ones wait (the phone's ŁUBER app still finds one).
func _hold_offers(on: bool) -> void:
	if on == offers_held:
		return
	offers_held = on
	if rivals != null and "guide_hold" in rivals:
		rivals.guide_hold = on
	if jobs == null:
		return
	for n: Variant in [jobs.get("rides"), jobs.get("trend")]:
		if n is Node and "guide_hold" in n:
			n.guide_hold = on
	if scripted:
		print("first10: offers %s at %.1f s" % ["held" if on else "free", t])


## Other quests that make the moment not free (main.gd: out on the water in the boat race or a free
## ride, not on the way to the pontoon; Autopilot 2026-11-09: the
## guide's kebab-stand note came up mid-race on a fresh save).
var side_busy: Callable = func() -> bool: return false
var automatic_offers_held: Callable = func() -> bool: return false


## What the director knows now (see `decide`).
func facts() -> Dictionary:
	var air: bool = flying.is_valid() and bool(flying.call())
	# PT-15: a ride request's card up counts (Janusz won't roll up over it).
	# Everything that makes the moment not free, a job of the player's aside.
	var other: bool = (jobs != null and jobs.ride_offered()) or (rivals != null and (rivals.busy() or rivals.first_waiting())) \
			or (missions != null and missions.busy()) \
			or (police != null and int(police.phase) != 0) or (garage != null and garage.is_open()) or _end_up \
			or _choice_up or _choice_pending or _all_up or bool(side_busy.call())
	var busy: bool = other or (jobs != null and bool(job_on.call()))
	var orders: int = jobs.orders_started() if jobs != null else 0
	var first_on: bool = jobs != null and jobs.has_method("first_on") and bool(jobs.first_on())
	var gone: bool = jobs != null and jobs.get("first_gone") == true
	if _delivered_t < 0.0 and (Wallet.first_success(wallet) or gone) and not busy:
		_delivered_t = t
	_flown = _flown or (air and not (hud != null and hud.get("guided") == true))  # the borrowed flight is not it
	var passed := false
	if _stand >= 0 and jobs != null and car != null and (first_win or guide or _closest != INF):
		var ring: Vector3 = jobs.stand_ring(_stand)
		if ring != Vector3.INF:
			var at := _car_at()
			var offset := Vector2(at.x - ring.x, at.z - ring.z)
			if not air and not first_on and (_delivered_t < 0.0 or _closest != INF):
				sample_stand(offset, (car.vel as Vector3).length() if "vel" in car else car.velocity.length(), false)
			if first_win and not first_on:
				var d := offset.length()
				_stand_near = _stand_near or d < PASS_NEAR
				passed = _stand_near and d > PASS_FAR
	if rivals != null and (str(rivals.first_result) in ["won", "lost"] or rivals.raced()):
		_raced = true
	return {
		"input": hud != null and int(hud.input_ms) > _input_base,
		"free": not busy,
		"ordered": first_on,
		"passed": passed,
		"offered": orders > 0,
		"delivered_t": _delivered_t,
		"raced": _raced,
		"calling": rivals != null and rivals.first_waiting(),
		"trap": police != null and police.first_armed(),
		"rang": missions != null and not missions.idle(),
		"rescued": wallet != null and int(wallet.jobs.get("rescue", 0)) > 0,
		"roof_call": missions != null and missions.has_method("call_needs_heli") and missions.call_needs_heli(),
		"powisle": districts != null and districts.is_discovered("powisle"),
		"garage": garage != null and garage.is_shown(),
		"earned": wallet != null and (wallet.jobs_done() > 0 or int(wallet.zl) > 0),
		"paid": Wallet.first_success(wallet),
		"scripted": scripted,
		"flying": air,
		"want": _want,
		"retry_t": _retry_t,
		"ways": how,
		"jobs_since": wallet != null and wallet.jobs_done() > _jobs_at_intro,
		"rescue_owed": _rescue_owed(missions != null and not missions.idle()),
	}


## The guide let the rescue call through and it has not rung yet: the offers wait for it (`due`), so
## a side-of-road offer taken in the RESCUE_RING s before it rings does not push it minutes late (the
## nightly first10 replay of 2026-11-30: the call rang 280 s after the intro, behind three trend jobs).
func _rescue_owed(rang: bool) -> bool:
	if rang and fired.has("rescue"):
		_rescue_rang = true
	return scripted and fired.has("rescue") and how.get("rescue") == "fired" and not _rescue_rang and not _answered


## The First steps the facts show now (first_steps.gd `from_facts`), ticked once each.
func _steps_tick(f: Dictionary) -> void:
	if wallet == null:
		return
	var sf := {
		"kebab": int(wallet.jobs.get("kebab", 0)) > 0,
		"ride": int(wallet.jobs.get("podwozka", 0)) > 0,
		"race": _raced or int(wallet.jobs.get("race", 0)) > 0,
		"rescue": _answered or bool(f["rescued"]),
		"heli": _flown,
		"police": _police_met,
		"garage": _garage_opened,
	}
	for id in FirstSteps.from_facts(sf):
		if not wallet.intro.has(FirstSteps.KEY + id):
			_tick_step(id, false)


## Astra bug hunt 2026-12-07 A10, C02: add payout-backed steps before the wallet writes the job.
## Fix 2 (2026-12-10): a paid job (any kind wallet.gd `jobs_done` counts) opens HELI and the phone,
## which Tajny klient hides on a save with none (tajny_klient.gd `setup`); after a skipped first win
## nothing else opened them for the rest of the session.
## Astra review v3 F06: a paid first win ends here, inside the payment's own write (wallet.gd `pay` saves
## after this signal), so the job, `first_win` and Kebabulo's pending call are saved together; a quit
## on the receipt no longer restarts the lesson on a save that has a job and no call.
func _on_job_paid(kind: String) -> void:
	if hud != null and not governed(wallet) and Wallet.is_success_kind(kind):
		hud.set_vehicle_shown(true)
	if kind == StoryArc.TAJNY_KEY:
		_opening_cleared()
	match kind:
		"kebab", "race":
			_tick_step(kind, false, true)
		"podwozka":
			_tick_step("ride", false, true)
	if kind == "kebab" and _first_receipt and int(wallet.jobs.get("kebab", 0)) == 1 \
			and _delivery_pick() == DeliveryPick.WAITING \
			and _boars != null and _tajny != null and _tajny.choice_ready():
		_keep(Wallet.DELIVERY_CHOICE_KEY, DeliveryPick.PENDING, false)
		_tajny.queue_win_call(true)
	if first_win_waits() and Wallet.is_success_kind(kind):
		_first_win_end("paid")


## Astra round 2 R06: a dropped guided order ends the first win at once and saves it (a quit during a
## chase used to restart the lesson). Jobs emits after finishing the abandoned order.
func _on_first_dropped(_why: String) -> void:
	if first_win_waits():
		_first_win_end("skipped")


## Ticks step `id` in the save; `quiet` (an old save's progress at the start) brings no reward.
## Else the step's reward (first_steps.gd `reward`): złoty, a paint at the third and the seventh
## (owned in Mirek's garage, not put on), the toast, and at the seventh the card when free.
## `with_job` adds to the payment already in progress, which will save and emit the total.
func _tick_step(id: String, quiet: bool, with_job := false) -> void:
	if wallet == null or wallet.intro.has(FirstSteps.KEY + id):
		return
	wallet.intro[FirstSteps.KEY + id] = maxi(1, roundi(t))
	var n := steps_done()
	print("first10: first step %s ticked%s at %.1f s (%d/%d)" % [id, " quietly" if quiet else "", t, n, FirstSteps.IDS.size()])
	if quiet:
		wallet.save()
		step_ticked.emit(id, n, true)
		return
	var r := FirstSteps.reward(n)
	var paint := str(r["paint"])
	if paint != "" and not wallet.paints.has(paint):
		wallet.paints[paint] = _today()
	if with_job:
		wallet.add_job_bonus(int(r["zl"]), int(r["respect"]))
	else:
		wallet.pay(int(r["zl"]), int(r["respect"]), "")
	if hud != null and not first_win_waits():  # first minute v3: the first receipt alone (Astra review F11)
		var w := FirstSteps.tick_words(id, n)
		hud.toast(w[0], w[1])
		if bool(r["noticed"]):
			var noticed: Array = FirstSteps.words("noticed")
			hud.toast(noticed[0], noticed[1])
	if bool(r["card"]):
		_all_due = true
	step_ticked.emit(id, n, false)


func _on_police_end(how_: String) -> void:
	# Stopped (a pull-over), got away, the end of a shift, or off in the helicopter: met. A guard's
	# talk is not the police's; a meet given up is not the player's chase.
	if how_ != "guard" and how_ != "quit":
		_police_met = true


func _save_beat(id: String) -> void:
	if wallet != null:
		wallet.intro[id] = _today()
		wallet.save()


func _trigger(id: String, way: String) -> void:
	if fired.has(id):
		return
	fired[id] = snappedf(t, 0.1)
	how[id] = way
	_want.erase(id)
	if way == "fired" and (id in INTROS or id == "choice") and wallet != null:
		_jobs_at_intro = wallet.jobs_done()
	# Code review 13 Dec: while Janusz is still rolling up the offer has not been shown; `_show_choice` saves the
	# beat when the card is up, so a restart in between brings the offer back (link_tajny).
	if id in BEATS + ["done", "lure", "kebab"] and not (id == "choice" and _choice_pending):
		_save_beat(id)
	var w: Vector2 = WINDOWS.get(id, Vector2(-1, -1))
	print("first10: %s %s at %.1f s%s" % [id, way, t, " (window %.0f-%.0f s)" % [w.x, w.y] if w.x >= 0.0 else ""])
	beat.emit(id, way, t)


## The director pushes beat `id`; an intro that cannot be made now is tried again FIRE_RETRY s later
## (and counted as made after FIRE_TRIES tries).
func _fire(id: String) -> void:
	var ok := true
	match id:
		"finger":
			if hud != null and hud.get("tips_off") != true and not _lesson_replaces_finger and _lesson_step < 0:
				hud.ghost_finger(true)
		"stand":
			if jobs != null and _stand >= 0:
				_hint(jobs.stand_ring(_stand), "KEBAB", INF if first_win else HINT_S)
				if not first_win and hud != null:
					hud.toast(LINES["stand"][0], LINES["stand"][1])
		"lure":
			if hint_word == "KEBAB":
				hint_at = Vector3.INF
			if hud != null and not first_win:
				hud.toast(LINES["lure"][0], LINES["lure"][1])
		"order":
			# --first10 only: the car at the stand, the guided order.
			if jobs == null or _stand < 0 or not jobs.start_first(_stand):
				return
		"choice":
			# The guide's offer waits for the call gate. A race-only invitation needs a clear card slot.
			if _retry_due or hud == null or (guide and not hud.call_ok()) or (not guide and hud.cards_up()):
				return
			_stage_choice(not guide, "guide" if guide else "later")
			return
		"race":
			# Janusz's flash is an offer: it waits like one (hud.gd `offer_ok`, F 2026-11-19).
			if hud != null and not hud.offer_ok():
				return
			ok = rivals != null and rivals.call_first()
		"trap":
			if police != null:
				police.arm_first_contact()
		"rescue":
			if missions != null:
				missions.held = false
				if scripted:
					missions.ring_in(RESCUE_RING)
		"heli":
			if hud != null:
				hud.set_vehicle_shown(true)
				hud.toast(LINES["heli"][0], LINES["heli"][1])
		"ride":
			if hud != null and not hud.offer_ok():
				return  # the request is a card: it waits like any offer (F 2026-11-19)
			var ride: Variant = jobs.get("rides") if jobs != null else null
			ok = ride is Node and ride.has_method("offer_now") and bool(ride.call("offer_now"))
			if ok and hud != null:
				var ride_words: Array = FirstSteps.words("intro_ride")
				hud.toast(ride_words[0], ride_words[1])
		"powisle":
			var at := powisle_at()
			if at != Vector3.INF:
				_hint(at, "POWIŚLE", HINT_S)
				hud.toast(LINES["powisle"][0], LINES["powisle"][1])
		"garage":
			if garage == null:
				return
			garage.held = false
			_hint(garage.at, "MIREK", GARAGE_HINT_S)
		"kebab":
			if jobs != null and _stand >= 0:
				_hint(jobs.stand_ring(_stand), "KEBAB", HINT_S)
				var kebab_words: Array = FirstSteps.words("intro_kebab")
				hud.toast(kebab_words[0], kebab_words[1])
		"done":
			_end_guide()
	if not ok:
		_tries[id] = int(_tries.get(id, 0)) + 1
		if int(_tries[id]) < FIRE_TRIES:
			_retry_t = t + FIRE_RETRY
			return
		print("first10: %s could not be made in %d tries: given up" % [id, FIRE_TRIES])
		if id == "race":
			_trigger(id, "failed")
			return
	_trigger(id, "fired")


## What runs between the beats: the call kept coming once let through.
func _follow_up(f: Dictionary) -> void:
	if scripted and fired.has("rescue") and how.get("rescue") == "fired" and not f["rang"] and f["free"] and missions != null \
			and missions.idle() and missions.call_in() > RESCUE_RING + 1.0:
		missions.ring_in(RESCUE_RING)


## The guide is over: every hold let go.
func _end_guide() -> void:
	if missions != null:
		missions.held = false
	_hold_padel(false)
	if garage != null:
		garage.held = false
	if hud != null:
		hud.set_vehicle_shown(true)
		hud.ghost_finger(false)
	if not fired.has("heli"):
		fired["heli"] = snappedf(t, 0.1)
		how["heli"] = "fired"
	_done_t = t


# --- first hour, step 3: the choice card, the First steps card, "what next?" ---------------------

## Only a staged rival can offer a standing start.
func _stage_choice(race_only: bool, source := "guide") -> void:
	_race_only = race_only
	_choice_source = source
	if rivals != null and rivals.call_first(CHOICE_WHO, false, source == "later"):
		_choice_pending = true
		_choice_wait_t = t
		_trigger("choice", "fired")
	elif source == "later" and _show_later(false):
		_trigger("choice", "fired")
	else:
		_miss_choice()


## A single side ticket follows the existing staged challenge and releases it on dismissal.
func _show_choice() -> void:
	if _choice_source == "later" and _show_later(true):
		return
	_choice_up = true
	if wallet != null and not wallet.intro.has("choice"):
		_save_beat("choice")
	_choice_t = t
	var m := float(rivals.first_route_m())
	var w := choice_words(snappedf(m / 1000.0, 0.1) if m >= 0.0 else -1.0, _race_only)
	hud.show_side_card(w["title"][0], w["body"][0], w["buttons"], CHOICE_COLOUR, w["title"][1], w["body"][1],
			true, CHOICE_WHO, true)
	hud.own_card(self)
	hud.set_card_lead(0)
	hud.set_card_close(choice_close(_race_only))
	if hud.card_is(self):
		race_choice.emit(rivals, "shown", _choice_source)


## The card after LATER: a short race with Janusz (`race`: he stands behind the car), a short kebab order from
## the nearest stand, or both. False when there is no order to offer: the race then keeps its own card.
func _show_later(race: bool) -> bool:
	_later_order = jobs.short_offer() if jobs != null and jobs.has_method("short_offer") else {}
	if _later_order.is_empty() or hud.cards_up() or _story_taken() \
			or bool(automatic_offers_held.call()) or bool(side_busy.call()):
		return false
	_later_picks.assign(["race", "order"] if race else ["order"])
	_choice_up = true
	_choice_t = t
	if wallet != null and not wallet.intro.has("choice"):
		_save_beat("choice")
	var w := later_words(float(rivals.first_route_m()) if race else -1.0, float(_later_order["road"]))
	# The buttons stand side by side: stacked, the card found no room beside the car and never showed.
	hud.show_side_card(w["title"][0], w["body"][0], w["buttons"], CHOICE_COLOUR, w["title"][1], w["body"][1],
			false, CHOICE_WHO if race else "", true)
	hud.own_card(self)
	hud.set_card_lead(0)
	hud.set_card_close(_later_picks.size())
	if race and hud.card_is(self):
		race_choice.emit(rivals, "shown", _choice_source)
	beat.emit("later", "shown", t)
	return true


## A press on that card, or its end. Only a pressed button starts something; the ✕ is just driving.
func _pick_later(index: int, why: String) -> void:
	var offered_race := "race" in _later_picks
	var id: String = _later_picks[index] if why == "pressed" and index >= 0 and index < _later_picks.size() else ""
	_later_picks.clear()
	_choice_up = false
	if hud != null and hud.card_is(self):
		hud.hide_card()
	var clear := not bool(automatic_offers_held.call()) and not bool(side_busy.call())
	var started := false
	if id == "race" and clear and rivals.first_stopped():
		started = bool(rivals.first_start())
	if rivals != null and rivals.first_waiting():
		rivals.first_decline(true, true)
	if id == "order" and clear:
		started = jobs.take_short(_later_order)
	_later_order = {}
	var outcome := why if why != "pressed" else ((id if started else "failed") if id != "" else "exit")
	if outcome == "unanswered":
		outcome = "expired"
	beat.emit("later", outcome, t)
	if offered_race:
		var decision := "accepted" if id == "race" and started else ("blocked" if id == "race" else ("refused" if why == "pressed" else outcome))
		race_choice.emit(rivals, decision, "tap" if why == "pressed" else ("timer" if why == "unanswered" else "world"))
	_trigger("race", "fired" if id == "race" and started else "skipped")
	if why == "pressed" and wallet != null:
		_keep("choice_pick", 1 if id == "race" else CHOICE_PICKS.size())


## The player starts something by name (START on the map, CALL in QUESTS): Janusz, still driving up or waiting for
## this card's answer, leaves without a word. Else he holds the road and their own pick is refused.
## With something to do, they don't need the card after LATER either: it would come up over what they started.
func yield_road() -> void:
	_later_due = false
	if rivals != null and rivals.first_waiting():
		rivals.first_decline(true, true)
	if _choice_pending or _choice_up:
		if _choice_pending:
			_save_beat("choice")
		_choice_pending = false
		_pick(CHOICE_CLOSE, "displaced")


## That card's words, as `choice_words`: the race's and the stand's road in metres (`race_m` below 0: no race).
static func later_words(race_m: float, stand_m: float) -> Dictionary:
	var buttons := PackedStringArray()
	if race_m >= 0.0:
		buttons.append("%s|%s" % FirstSteps.words("later_race"))
	buttons.append("%s|%s" % FirstSteps.words("later_order"))
	var km := "%.1f" % (race_m / 1000.0)
	var near := roundi(stand_m / 10.0) * 10
	var body: Array = FirstSteps.words("later_both" if race_m >= 0.0 else "later_one")
	body = [str(body[0]) % [km.replace(".", ","), near], str(body[1]) % [km, near]] if race_m >= 0.0 \
			else [str(body[0]) % near, str(body[1]) % near]
	# The same far mark as every other offer (job_places.gd), before KEBAB is tapped.
	var far := Jobs.JobPlaces.distance_label(stand_m, Jobs.JobPlaces.Leg.PICKUP, true)
	if not far.is_empty():
		body = [str(body[0]).trim_suffix(".") + " · " + far,
				str(body[1]).trim_suffix(".") + " · " + Jobs.JobPlaces.distance_label(stand_m, Jobs.JobPlaces.Leg.PICKUP, false)]
	return {"title": FirstSteps.words("later_title"), "body": body, "buttons": buttons}


func _miss_choice() -> void:
	_choice_pending = false
	if rivals != null and rivals.first_waiting():
		rivals.first_decline(true)
	if _choice_source == "later" and _show_later(false):
		return
	if wallet != null:
		# Commit the retry and the consumed choice beat together. A second miss closes the retry.
		_keep(RETRY_KEY, 0 if int(wallet.intro.get(RETRY_KEY, 0)) > 0 else 1, false)
	if wallet != null and wallet.intro.has("choice"):
		wallet.save()
	elif fired.has("choice"):
		_save_beat("choice")
	else:
		_trigger("choice", "failed")
	_trigger("race", "failed")
	beat.emit("janusz", "failed", t)


## First flight directs players to the same manual dispatcher used by QUESTS.
func _flight_tip() -> void:
	if wallet == null or wallet.intro.has("flight_rescue_tip") or int(wallet.jobs.get("rescue", 0)) > 0:
		return
	if missions != null and hud != null and hud.has_method("coach") and missions.can_request():
		var tip: Array = LINES["flight_rescue"]
		if hud.coach("flight_rescue", Lang.pick(tip[0], tip[1]), "car"):
			_keep("flight_rescue_tip", _today())


## The choice card's words with the game's own numbers in them: {"title": [pl, en], "body": [pl, en],
## "buttons": PackedStringArray ("POLISH|ENGLISH" each)}. `km` is the road to the finish in km (rivals.gd
## `first_route_m`, rounded to 0.1; below 0: unknown, "?"); the reward is the ladder's first stake and
## WIN_GAIN, the ride chip's "from" Łuber's base fare (ride_rules.gd BASE). A pure function: check_first10.gd.
static func choice_words(km: float, race_only := false) -> Dictionary:
	var stake: int = int(Ladder.RUNGS[0]["stake"])
	var title: Array = FirstSteps.words("choice_title")
	var body: Array = FirstSteps.words("choice_stopped" if race_only else "choice_body")
	var race: Array = FirstSteps.words("choice_race")
	var km_en := "%.1f" % km if km >= 0.0 else "?"
	var km_pl := km_en.replace(".", ",")
	body = [str(body[0]) % [km_pl, stake, Ladder.WIN_GAIN], str(body[1]) % [km_en, stake, Ladder.WIN_GAIN]]
	var buttons := PackedStringArray(["%s|%s" % [str(race[0]) % stake, str(race[1]) % stake]])
	if not race_only:
		var ride: Array = FirstSteps.words("choice_ride")
		var fly: Array = FirstSteps.words("choice_fly")
		buttons.append("%s|%s" % [str(ride[0]) % int(Rules.BASE), str(ride[1]) % int(Rules.BASE)])
		buttons.append("%s|%s" % fly)
	return {"title": title, "body": body, "buttons": buttons}


## The choice card's ✕ (its index after the buttons): CHOICE_CLOSE, or 1 on the racer's offer alone
## (B20-7: after Kebabulo's "not now" one offer, Janusz z Paszatem's race, not a menu of four).
static func choice_close(race_only: bool) -> int:
	return 1 if race_only else CHOICE_CLOSE


## A press on the choice card as CHOICE_PICKS' index: on the racer's offer alone anything but START
## RACE is the ✕ (JUST DRIVE).
static func choice_index(index: int, race_only: bool) -> int:
	if race_only and index != 0:
		return CHOICE_PICKS.size() - 1
	return index


## One explicit action can start the staged race or choose an existing activity.
## Displacement and expiry release the rival and consume the invitation.
func _pick(index: int, why := "pressed") -> void:
	if not _later_picks.is_empty():
		_pick_later(index, why)
		return
	index = choice_index(index, _race_only)
	_race_only = false
	_choice_up = false
	if hud != null and hud.card_is(self):
		hud.hide_card()
	var raced := false
	if rivals != null and rivals.first_waiting():
		if why == "pressed" and index == 0 and rivals.first_stopped() \
				and not bool(automatic_offers_held.call()) and not bool(side_busy.call()):
			raced = bool(rivals.first_start())
		if not raced:
			rivals.first_decline(true)
	if why != "pressed":
		if wallet != null and int(wallet.intro.get(RETRY_KEY, 0)) > 0:
			_keep(RETRY_KEY, 0)
		var outcome := "expired" if why == "unanswered" else why
		beat.emit("janusz", outcome, t)
		race_choice.emit(rivals, outcome, "timer" if why == "unanswered" else "world")
		_trigger("race", "skipped")
		return
	var decision := "accepted" if raced else ("blocked" if index == 0 else "refused")
	var source := "retry" if _choice_source == "retry" else "tap"
	race_choice.emit(rivals, decision, "auto" if scripted else source)
	beat.emit("janusz", "started" if raced else ("failed" if index == 0 else "exit"), t)
	_trigger("race", "fired" if raced else "skipped")
	for id: String in CHOICE_PICKS[clampi(index, 0, CHOICE_PICKS.size() - 1)]:
		if id != "race" and not fired.has(id) and not id in _want:
			_want.append(id)
	if wallet != null:
		wallet.intro.merge({RETRY_KEY: 0, "choice_pick": clampi(index, 0, CHOICE_PICKS.size() - 1) + 1}, true)
		wallet.save()
	if index == 2 and missions != null:
		missions.request_call(true)


## Kuba's padel call held (`on`) or let go for the guide (trend_job.gd `hold_padel`).
func _hold_padel(on: bool) -> void:
	var trend: Variant = jobs.get("trend") if jobs != null else null
	if trend is Node and trend.has_method("hold_padel"):
		trend.call("hold_padel", on)


## A button of a card the guide owns (hud.gd `own_card`): the choice card's, or the First steps
## card's.
func card_pressed(index: int) -> void:
	if _controls_up:
		_controls_pick()
	elif _choice_up:
		_pick(index)
	elif _all_up:
		_all_up = false
		if hud != null and hud.card_is(self):
			hud.hide_card()
		print("first10: the First steps card closed")


func _show_all_card() -> void:
	if hud == null or hud.cards_up():
		return
	_all_due = false
	_all_up = true
	var title: Array = FirstSteps.words("all_title")
	var body: Array = FirstSteps.words("all_body")
	hud.show_card(title[0], body[0], PackedStringArray([FirstSteps.ALL_BUTTON]),
			CHOICE_COLOUR, false, title[1], body[1])
	hud.own_card(self)
	print("first10: the First steps card (7/7)")


## "What next?": WHAT_NEXT s of free driving with steps left and no other arrow up, the gold arrow
## to the nearest step left that has a place (a kebab stand, Janusz z Paszatem, Mirek's garage), for
## WHAT_NEXT_SHOW s. Not while the guide still has intros to make (they come sooner).
func _what_next_tick(f: Dictionary) -> void:
	if garage != null and garage.has_method("story_due") and garage.story_due():
		_next_free = 0.0
		return
	# Only this optional hint pass can inspect the live shop. Keep the guide's pacing gates.
	if guide_on() and fired.has("choice") and not fired.has("garage") and garage != null:
		f["garage_ready"] = not garage.recommendation().is_empty()
		if f["garage_ready"] and not due_at.has("garage") and not "garage" in f.get("steps", []):
			due_at["garage"] = snappedf(t, 0.1)
		if next_intro(t, f, fired) == "garage":
			_fire("garage")
	_next_free = _next_free + TICK if f["free"] and not f.get("flying", false) and not hint_shown() and not guided() else 0.0  # Astra review F04
	if _next_free < WHAT_NEXT or wallet == null or car == null:
		return
	_next_free = 0.0
	if guide_on() and waiting_intro(f, fired) != "":
		return
	var left := FirstSteps.left(wallet.intro)
	if left.is_empty():
		return
	var best := Vector3.INF
	var best_id := ""
	var here := car.global_position
	for id in what_next_ids(left, wallet.intro, garage != null and not garage.recommendation().is_empty()):
		var at := _step_at(id)
		if at != Vector3.INF and (best == Vector3.INF or here.distance_to(at) < here.distance_to(best)):
			best = at
			best_id = id
	if best == Vector3.INF:
		return
	var word: String = {"kebab": "KEBAB", "race": "JANUSZ", "garage": "MIREK"}[best_id]
	_hint(best, word, WHAT_NEXT_SHOW)
	_what_next_id = best_id


## The steps of `left` the "what next?" arrow may still point at: it has a place (kebab, race,
## garage) and was shown fewer than WHAT_NEXT_MAX times in the save (`intro`, wallet.gd). Pure:
## check_first10.gd tests it.
static func what_next_ids(left: Array[String], intro: Dictionary, garage_ready := false) -> Array[String]:
	var out: Array[String] = []
	for id in left:
		if id == "kebab" and intro.has(StoryArc.OPENING_RULES) and intro.get(FIRST_WIN_KEY) == Wallet.FIRST_WIN_SKIPPED:
			continue
		if id == "garage" and not garage_ready:
			continue
		if id in ["kebab", "race", "garage"] and int(intro.get(WHAT_NEXT_KEY + id, 0)) < WHAT_NEXT_MAX:
			out.append(id)
	return out


## Where step `id` can be done, for "what next?" (INF: nowhere to point at).
func _step_at(id: String) -> Vector3:
	match id:
		"kebab":
			if jobs != null:
				var i: int = jobs.first_stand()
				if i >= 0:
					return jobs.stand_ring(i)
		"race":
			if rivals != null:
				var p: Vector2 = rivals.rival_at(CHOICE_WHO)
				if p != Vector2.INF:
					return Vector3(p.x, map.ground_height(p.x, p.y) if map != null else 0.0, p.y)
		"garage":
			if garage != null and garage.is_shown() and garage.at != Vector3.INF:
				return garage.at
	return Vector3.INF


func _hint(at: Vector3, word: String, seconds: float) -> void:
	if at == Vector3.INF:
		return
	hint_at = at
	hint_word = word
	hint_until = t + seconds
	_what_next_id = ""
	_what_next_seen = false


## Where the Powiśle arrow points: the district's label (districts.gd), or INF with no districts.
## PT-30: `by_id` holds the district's index, not the district; reading "at" off it failed every
## frame from the beat's time, so the beat never fired and the guide stalled there.
func powisle_at() -> Vector3:
	if districts == null or not districts.by_id.has("powisle"):
		return Vector3.INF
	var p: Vector2 = districts.districts[int(districts.by_id["powisle"])]["at"]
	return Vector3(p.x, map.ground_height(p.x, p.y) if map != null else 0.0, p.y)


## The beat the arrow is for has been met.
func _hint_met(f: Dictionary) -> bool:
	match hint_word:
		"KEBAB":
			if _what_next_id == "kebab":
				return _what_next_seen and jobs.orders_started() > _hint_orders \
						and jobs.order_stand() == Vector2(hint_at.x, hint_at.z)
			return bool(f.get("ordered", false)) if first_win_waits() else engaged(f)
		"POWIŚLE":
			return f["powisle"]
		"JANUSZ":
			return f["raced"]
		"MIREK":
			return garage != null and car != null and Vector2(car.global_position.x - garage.at.x, car.global_position.z - garage.at.z).length() < 30.0
	return false


## The guide's cassette's index in cassettes.gd, -1 if it isn't placed (then KASETA stands in).
func _cassette() -> int:
	if cassettes == null:
		return -1
	var i: int = cassettes.index_of(CASSETTE_ID)
	return i if i >= 0 and cassettes.at(i) != Vector3.INF else -1


## KASETA played: the boulevard's, during the guide and only with no cassette to find (the cassette
## brings its own song), opens the next PÓŁNOC FM track once.
func _on_tape(card_id: String) -> void:
	if not guide or _song or card_id != TAPE_ID or radio == null or _cassette() >= 0:
		return
	_song = true
	var n: int = radio.next_locked()
	if n > 0:
		radio.unlock_track(n, "tape")
	print("first10: the boulevard tape opened PÓŁNOC FM track %d" % n)


# --- the end card ----------------------------------------------------------------------------

func show_end_card() -> void:
	if hud == null:
		return
	_end_up = true
	var w := end_words()
	hud.show_card(w[0], w[1], PackedStringArray([END_BUTTON]), END_COLOUR, false, w[2], w[3])
	if wallet != null and not wallet.intro.has("end_seen"):
		wallet.intro["end_seen"] = _today()
		wallet.save()
	print("first10: the end card (final won %s, %d jobs)" % [wallet != null and wallet.ladder.has(Ladder.FINAL_ID),
			wallet.jobs_done() if wallet != null else 0])


func end_card_shown() -> bool:
	return _end_up


func _on_card(_index: int) -> void:
	if not _end_up:
		return
	_end_up = false
	hud.hide_card()
	print("first10: the end card closed: free roam")


# --- the --first10 replay ----------------------------------------------------------------------

## The replay's player: closes each result card after a moment, starts Janusz's race from the choice card, answers
## the first call (later ones ring on), then judges the run and quits.
func _script(f: Dictionary) -> void:
	# A car that left the numbers (NaN) fails the replay at once with what was going on, not
	# a hang till the time limit.
	if car != null and not car.global_position.is_finite():
		push_error("first10: the car's position is not a number at %.1f s (last seen at %s; missions %d, police chasing %s, rivals %d, jobs %d, beats %s)"
				% [t, _last_pos, int(missions.state) if missions != null else -1,
				police.chasing() if police != null else false, int(rivals.state) if rivals != null else -1,
				int(jobs.stage) if jobs != null else -1, fired.keys()])
		get_tree().quit(1)
		return
	if car != null:
		_last_pos = car.global_position
	if hud != null and hud.finger_shown() and t > FINGER_IDLE + 3.0 \
			and not (rivals != null and rivals.has_method("first_nudging") and rivals.first_nudging()):
		hud.ghost_finger(false)
	var card: bool = (jobs != null and int(jobs.stage) == 3) or (rivals != null and int(rivals.state) == 5) \
			or (missions != null and missions.result_up())
	_card_t = _card_t + TICK if card else 0.0
	if _card_t > 3.0:
		_card_t = 0.0
		hud.card_pressed.emit(1)  # OK on a card of no one's own
		# The rescue's result card is its own (M1): its FREE ROAM (index 1), as the press above did
		# when missions.gd listened to every card.
		if missions != null and missions.result_up():
			missions.card_pressed(1)
		# A job's result card is its own (the activity kit): its second button (NASTĘPNE) where it
		# has one, else its first, as index 1 did when jobs.gd listened to every card.
		if jobs != null and int(jobs.stage) == 3 and not jobs.secondary():
			jobs.primary()
		# The race's result card is its own too: its OK, as the press above did when rivals.gd
		# listened to every card.
		if rivals != null and int(rivals.state) == 5 and rivals.has_method("card_pressed"):
			# OK: not the NEXT rival's call-out, nor the lose card's REMATCH (the replay raced Janusz
			# again and every later intro slid two minutes, nightly of 2026-11-30).
			var offered: bool = rivals.next_offered() or (rivals.has_method("rematch_offered") and rivals.rematch_offered())
			rivals.card_pressed(1 if offered else 0)
	# First hour, step 3: RACE on the choice card after a moment (the race, then the police's first
	# contact, as before the card); the First steps card's button the same way.
	if _controls_up:
		card_pressed(0)  # first minute v3: JEDŹMY!
	if _choice_up and t - _choice_t > 2.0:
		card_pressed(0)
	if _all_up:
		card_pressed(0)
	if rivals != null and rivals.first_waiting() and int(rivals.state) == 1:
		rivals.flash()
	if missions != null and missions.ringing() and not f["rescued"]:
		_call_t += TICK
		if _call_t > 2.0:
			_call_t = 0.0
			missions.answer()
	# The replay's own deadline: past every window with no verdict yet, judge now (missing beats
	# fail) rather than run into --quit-after with no line and exit 0.
	if not fired.has("done") and t > REPLAY_DEADLINE:
		fired["done"] = t
		_done_t = t - 2.0
	if fired.has("done") and _done_t >= 0.0 and t > _done_t + 1.0:
		_done_t = -1.0
		var bad := judge(fired, how, due_at)
		# The judge trusts `due_at`: if the workshop invites now (a car to sell, no chapter waiting) yet
		# the guide never saw it due, the recording broke (a silent pass otherwise).
		if garage != null and not fired.has("garage") and not due_at.has("garage") \
				and not "garage" in f.get("steps", []) and garage.can_buy():
			bad.append("garage sells a car at the verdict (%d PLN) but the guide never made it due" % int(wallet.zl))
		for b in bad:
			push_error("first10: %s" % b)
		var parts := PackedStringArray()
		for id: String in BEATS:
			parts.append("%s %s %.0f" % [id, how.get(id, "-"), float(fired.get(id, -1.0))])
		for id: String in DUE_ON:
			parts.append("%s due %.0f%s" % [id, float(due_at.get(id, -1.0)), "" if wallet == null else " (%d PLN)" % int(wallet.zl)])
		if bad.is_empty():
			print("first10: OK (%s)" % ", ".join(parts))
		else:
			print("first10: %d problem(s) (%s)" % [bad.size(), ", ".join(parts)])
		get_tree().quit(0 if bad.is_empty() else 1)
