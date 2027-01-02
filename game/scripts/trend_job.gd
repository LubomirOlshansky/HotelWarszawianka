extends "res://scripts/activity.gd"
## Loop MW-4 (docs/design/vision.md 3.4): "Na czasie" · On trend, the trend courier's side job.
## Passing an open Wiralek slot (within 60 m, its shop open, the trend on days 1-7) with nothing
## else on brings a request card like Łuber's: an office worker at Rondo Daszyńskiego wants
## today's trend before it's over. Accept, stop 2 s by the queue ("odbiór na aplikację": the
## queue lets the courier through), then deliver to a real address door within 300 m of the
## roundabout in 6 minutes. Pay 25 zł + 8 zł a km by road, +15 respect, a 10 zł tip *guess*; on
## the trend's day 6 or 7 the customer says "to już niemodne" and tips nothing (the joke). Late:
## half the pay, no tip, no respect *guess*. One activity at a time, like every job (jobs.gd,
## rides.gd and this script see each other's `busy`).
##
## Trend follow-up: **"Limitka" · the limited drop** (docs/design/trends-2025-26.md). On Fridays
## 16:00-18:30 PISTACJA DO KOŃCA sells a limited run (crowds.gd `pistacja_drop`). A car within 60 m
## of its door gets the request: a friend wants a box, 5 minutes before it melts. Stand in the
## queue's ring 5 s ("stoisz w kolejce"); if the drop ends first it is "wyprzedane" and the job
## drops. Deliver to a door 500-1800 m away in 5 minutes. Pay 40 zł + 10 zł a km, +12 respect, a
## 15 zł tip *guess*; late: half, no tip, no respect.##
## **"Mlask" · Kebabulo's review** (docs/design/gaulle-and-food-hype.md G5): Kebabulo, the food
## reviewer on wheels (a parody type, never the real man), parks his cream van at one of four
## spots by the weekday (ML_SPOTS), 11:00-21:00. Stop by it: he wants a bite of a new place (the
## nearest open Wiralek slot on its days 1-3, else KUKŁA's nearest door). Stop 2 s there ("na
## wynos dla Kebabula"), bring it back while it's warm (5 min), get his review on a card in his
## grade, the MLASK, then take his sticker to the place in 4 min: 40 zł + 10 zł a km (both legs),
## +15 respect, a 15 zł tip *guess*, and the "Kebabulo effect": that place's queue stands at its
## longest for the rest of the game day (crowds.gd `mrozulo`). A cold delivery: three MLASKI,
## half the pay, no tip, no respect, the queue grows anyway (any review is a review).
##
## **"Dżemini" · Kebabulo's call** (F, 2026-11-06; docs/design/gaulle-and-food-hype.md G5b): once
## per save, after DZ_FIRST s of play in his van's hours, Kebabulo phones: a new kebab, DŻEMINI
## KEBAB on Świętokrzyska, whose meat an AI agent carves (a parody of the AI assistant). Stop 2 s by
## its queue, bring the kebab to his van while it's warm (5 min). He bites: "Wjeżdżam w to." Then a
## COTAM (the messenger parody) message from him, and for good: the MLASK sticker on DŻEMINI's wall
## and the city's longest line at its door (crowds.gd `dzemini_mlask`, the `viral` "dzemini" jokes),
## kept in the save (`keep` DZ_KEEP). Skipped, he rings again DZ_COOL s later. 60 zł + 10 zł a km,
## +25 respect, a 20 zł tip *guess*; cold: half, no tip, no respect, the sticker all the same.
##
## It is an activity of the kit (activity.gd) and a side job (`is_job`): the kit has its call, its
## request card, the cards of the run, the ✕, the ring's end and "busy"; a request card leaves the
## player free (`offer_busy` off), so the job is on only once it runs; the director (activities.gd)
## counts it among the activities and the side jobs (`job_on`, which jobs.gd answered by name
## before it joined the kit); `order["stage"]` names the step inside the kit's RUN.

const Models := preload("res://scripts/models.gd")
const CityLife := preload("res://scripts/city_life.gd")
const Crowds := preload("res://scripts/crowds.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const CoffeeRun := preload("res://scripts/coffee_run.gd")
const StoryArc := preload("res://scripts/story_arc.gd")
const KebabStand := preload("res://scripts/kebab_stand.gd")
const KebabStandUi := preload("res://scripts/kebab_stand_ui.gd")
const Lines := preload("res://scripts/quest_lines.gd")
## Story PR 2 (fix-plan v2 "the next chapter rings early and first"): while padel is the story's next
## chapter, Kuba's call comes this many seconds of play into a session, or after the run that
## finished the chapter before it (the opening), instead of DESKI_FIRST.
const NEXT_AT := Vector2(25.0, 40.0)
## Kuba's chapter call refused for now (the player by the deck, not free) tries again this soon while
## padel is the story's next chapter; before, the refusal burned the whole DESKI_COOL (20 minutes
## without Kuba; Fable's critique of the handoff plan, 2026-12-03).
const DESKI_RETRY := 20.0

## Wiralek's pink (not the kebab's orange, not the passengers' teal).
const COLOUR := Color("#ff7ac8")
const FAIL_COLOUR := Color("#e2574c")
const OFFER_R := 60.0
const OFFER_LIFE := 10.0
## A slot offers again after this long (s).
static var SLOT_COOL: float = Pacer.num("trend", "slot_cool")
const PICKUP := StopAssist.RING
const PICKUP_SPEED := StopAssist.STOP_SPEED
const PICKUP_HOLD := 1.5
const ARRIVE := StopAssist.RING
const ARRIVE_SPEED := StopAssist.STOP_SPEED
const LIMIT := 360.0
const BASE := 25
const PER_KM := 8
const TIP := 10
const RESPECT := 15
const DROP_BASE := 40
const DROP_PER_KM := 10
const DROP_TIP := 15
const DROP_RESPECT := 12
const DROP_HOLD := 5.0
const DROP_LIMIT := 300.0
const DROP_FROM := 500.0
const DROP_TO := 1800.0
const DROP_COLOUR := Color("#8fc46a")
const DROP_FRIENDS := ["Zuzia", "Bartek", "Magda", "Kuba", "Iga", "Olek"]
const DROP_SOLD_OUT := ["Wyprzedane! Drop się skończył.", "Sold out! The drop is over."]
## "Czwarty" (docs/design/padel.md): PADELNIA's fourth player. Fetch a player from a door 400-1500 m
## away and bring them to the court's door in 7 minutes. 45 zł + 8 zł a km (there and back), +14
## respect, a 15 zł tip *guess*; late: half, no tip, no respect.
const CZ_BASE := 45
const CZ_PER_KM := 8
const CZ_TIP := 15
const CZ_RESPECT := 14
const CZ_LIMIT := 420.0
const CZ_FROM := 400.0
const CZ_TO := 1500.0
const CZ_MIN_QUEUE := 10
const CZ_COLOUR := Color("#2fd0e0")
## "Czwarty" at WTS DESKA (landmarks.gd DESKI, docs/design/padel.md): a friend phones from the court
## by the Vistula: the fourth player broke a leg at pole dance, come at once (drive or fly) and play.
## Once the player has driven a while (after the first-10 guide's last window, 660 s: at 150 s the
## call rang in the middle of the guide and the replay's three-point match pushed the rescue, the
## cassette and the garage 4-5 minutes late), 8:00-22:00, then every DESKI_COOL s of play. No
## pickup: the beacon is the club's gate; a helicopter within DESKI_FLY_R m of it counts.
const DESKI_GATE := Vector2(1628.0, 1328.0)
static var DESKI_HOURS: Array = Pacer.pair("trend", "deski_hours")
static var DESKI_FIRST: float = Pacer.num("trend", "deski_first")
static var DESKI_COOL: float = Pacer.num("trend", "deski_cool")
const DESKI_LIMIT := 480.0
const DESKI_FLY_R := 28.0
## A helicopter counts at the gate only this low over the ground (m) and this slow (km/h): a fast
## fly-over high above the court started the match with no landing (Astra hunt A16).
const DESKI_FLY_H := 15.0
const DESKI_FLY_KMH := 40.0
## After a DESKA call of the story's chapter that ended with no match played (declined, rung out,
## the court left with the ✕), Kuba rings again this many seconds of play later (build 20 plan T2,
## Astra hunt A23: "Kuba will call again" meant DESKI_COOL, twenty minutes).
const DESKI_AGAIN := Vector2(60.0, 90.0)
## No call within this many metres of the gate.
const DESKI_NEAR := 250.0
## PALETY PADEL, the covered courts on the Błonia by the stadium (landmarks/praga.gd `padel_blonia`,
## F 2026-12-11): a walk-in ring by the clubhouse, no call. Met there, a friend short of a fourth
## takes the player straight onto a court: the same arcade match, on its indoor look.
const PALETY_GATE := Vector2(1656.0, -883.0)
const PALETY_HOURS := Vector2(7.0, 24.0)
const DESKI_CALLERS := ["Kuba", "Zuzia", "Bartek", "Iga", "Olek", "Magda"]
const DESKI_INJURED := ["Marta", "Ola", "Michał od Excela", "Prezes z Mokotowa"]
## The DESKA call's opening (as Szymek's boat race and Mati's rave): the phone rings first, with
## who it is, ODBIERZ / ODRZUĆ, and only an answered call says what it wants. A short bio per caller.
const DESKI_BIOS := {
	"Kuba": ["Kumpel z liceum. Trzy rakiety, zero meczów.", "School mate. Three rackets, zero matches."],
	"Zuzia": ["Z pracy. Bluza klubowa przed pierwszym meczem.", "From work. Club hoodie before her first match."],
	"Bartek": ["Z osiedla. Rezerwuje korty na 6:00 rano.", "From the estate. Books courts for 6 a.m."],
	"Iga": ["Z salsy. Teraz mówi tylko „bandeja”.", "From salsa class. Now only says \"bandeja\"."],
	"Olek": ["Kuzyn. Grał w tenisa, więc myśli, że umie.", "Cousin. Played tennis, so he thinks he can."],
	"Magda": ["Sąsiadka. Prowadzi grupę „Padel Powiśle”.", "Neighbour. Runs the \"Padel Powiśle\" group."],
}
## The match at DESKA (an answered call that arrived on time): DESKI_POINTS points, one card each,
## three shots (LOB, ZE ŚCIANY, SMECZ). Each rally: [situation pl, en], the best shot's index, the
## line when it wins [pl, en], when it loses [pl, en]. Every point won: MATCH_ZL zł, MATCH_RESPECT.
const DESKI_POINTS := 3
const MATCH_ZL := 6
const MATCH_RESPECT := 2
const SHOTS := [["LOB", "Lob"], ["ZE ŚCIANY", "OFF THE GLASS"], ["SMECZ", "SMASH"]]
const RALLIES := [
	[["Piłka odbija się od tylnej szyby i wraca wysoko na środek kortu.", "The ball comes off the back glass and floats high over the middle."], 2,
		["Smecz! Piłka wylatuje za kort. Kibice z kawiarni klaszczą.", "Smash! The ball flies off the court. The café crowd claps."],
		["Lob z takiej piłki? Rywale dziękują i kończą punkt.", "A lob off that ball? The other pair says thanks and finishes it."]],
	[["Rywale stoją przy siatce. Prezes z Mokotowa macha rakietą jak packą na muchy.", "The other pair is up at the net. Prezes z Mokotowa swats like it's a fly."], 0,
		["Lob nad Prezesem! Odwraca się, piłka już leży za nim.", "A lob over Prezes! By the time he turns, it's down behind him."],
		["Prosto w Prezesa. Odbija, nawet nie wiedząc jak.", "Straight at Prezes. He gets it back without knowing how."]],
	[["Szybka piłka w róg, prosto w szybę za tobą.", "A fast ball into the corner, straight at the glass behind you."], 1,
		["Czekasz, piłka wraca od szyby, kontra po linii. Ściana jest częścią gry!", "You wait, it comes off the glass, a counter down the line. The wall is part of the game!"],
		["Bierzesz ją z powietrza i trafiasz w siatkę. Ściana by ci pomogła.", "You take it on the volley and hit the net. The wall would have helped."]],
	[["Krótka, niska piłka tuż za siatką. Trener Dominik krzyczy: „Nie biegaj, ustaw się!”", "A short, low ball just over the net. Trener Dominik shouts: \"Don't run, get in place!\""], 0,
		["Podbijasz lobem wysoko. Rywale cofają się do szyby i gubią rytm.", "You lift it high. The other pair backs off to the glass and loses the rhythm."],
		["Smecz z kolan? Piłka ląduje w siatce, Dominik łapie się za głowę.", "A smash from your knees? Into the net, and Dominik holds his head."]],
	[["Lob rywali leci nad tobą i spada za linią, przy samej szybie.", "Their lob sails over you and drops behind the line, right by the glass."], 1,
		["Odwracasz się, piłka odbija od szyby, odgrywasz spokojnie. Pani Basia z recepcji kiwa głową.", "You turn, it comes off the glass, you play it back calmly. Pani Basia from reception nods."],
		["Gonisz piłkę jak w tenisie i wpadasz na szybę. To nie tenis.", "You chase it like tennis and run into the glass. It isn't tennis."]],
]
## The score line per points won (0..3): [pl, en].
const MATCH_SCORES := [["2:6, 1:6", "2-6, 1-6"], ["4:6, 6:7", "4-6, 6-7"], ["6:4, 4:6, 10:8 w tie-breaku", "6-4, 4-6, 10-8 in the tie-break"], ["6:2, 6:3", "6-2, 6-3"]]
## The arcade match's rivals (padel_match.gd, F 2026-11-08): Prezes z Mokotowa and his partner.
const ARCADE_RIVALS := ["Prezes", "Zbyszek"]
## Landing the helicopter by the court counts (DESKI_FLY_R) and earns the reception's remark and
## FLY_RESPECT more.
const FLY_RESPECT := 5
## A point not played within this long (s) is lost (the ball went by).
const POINT_LIFE := 25.0
const CZ_PLAYERS := ["Prezes z Mokotowa", "Pani Basia", "Trener Dominik", "kuzyn Kuby", "Ola z recepcji", "Michał od Excela"]
## "Mlask" (G5): the van's spots (places.json ids) by weekday, its hours, the offer's reach, the
## legs' limits, the pay *guess*.
const ML_SPOTS := ["plac_zbawiciela", "hala_koszyki", "kebab_palma", "plac_trzech_krzyzy"]
static var ML_HOURS: Array = Pacer.pair("trend", "ml_hours")
const ML_OFFER_R := 30.0
static var ML_COOL: float = Pacer.num("trend", "ml_cool")
const ML_WARM := 300.0
const ML_STICKER := 240.0
const ML_BASE := 40
const ML_PER_KM := 10
const ML_TIP := 15
const ML_RESPECT := 15
const ML_COLOUR := Color("#ffbf5f")
const ML_GRADES := [7.5, 8.0, 8.5, 9.0, 9.5]
const ML_COLD_GRADE := 3.0
## The kebab MLASK (docs/design/kebab-minigame.md): once Tajny klient is done (the save's `keep`
## TAJNY_KEEP), every ML_KEBAB_EVERY-th request of his is a kebab from KEBAB U KEMALA, made at the 2D
## stand (kebab_stand_ui.gd, the stand ML_STAND) to his wish. Its grade is `ml_grade`, not a roll,
## and the tip comes only from ML_TIP_FROM up. --mlask-kebab makes every request a kebab one.
const ML_KEBAB_EVERY := 2
const TAJNY_KEEP := "kemal_mlask"
const ML_STAND := "kemal"
const ML_KEMAL := "KEBAB U KEMALA"
## The heat's par time: ML_PAR_PAD s plus the road at ML_PAR_MPS (a brisk city drive); full heat
## up to it, none at ML_WARM.
const ML_PAR_MPS := 9.0
const ML_PAR_PAD := 20.0
const ML_TIP_FROM := 8.5
const ML_POUR := {"good": 0.0, "dry": -0.6, "jacket": -0.3}
## "Dżemini" (G5b): the shop (crowds.gd / storefronts.gd id), the save key, the first call after this
## much play (s), again this long after a skip, the pay *guess*, the COTAM card's green, the sticker.
const DZ_SITE := "dzemini_kebab"
const DZ_KEEP := "dzemini_mlask"
const KAWA_OWED := "kawa_paid"
const Dialogue := preload("res://scripts/dialogue.gd")
static var DZ_FIRST: float = Pacer.num("trend", "dz_first")
static var DZ_COOL: float = Pacer.num("trend", "dz_cool")
const DZ_BASE := 60
const DZ_PER_KM := 10
const DZ_TIP := 20
const DZ_RESPECT := 25
const COTAM_COLOUR := Color("#2fd36b")
const STICKER_YELLOW := Color("#ffd23f")
const STICKER_PX := 0.04
const PixelFont := preload("res://scripts/pixel_font.gd")
const VAN_CREAM := Color("#efe6cf")
const VAN_PINK := Color("#d9467f")
const VAN_DARK := Color("#26262b")
## The fans by the van (while it is out): their shirts, a bubble every FAN_GAP seconds when the
## car is within FAN_TALK_R m (the `viral` "mrozulo" lines).
const FAN_SHIRTS := ["#e57aa0", "#2f6fb5", "#e0b23a", "#f2efe8", "#7a4fa8"]
const FAN_GAP := [14.0, 26.0]
const FAN_TALK_R := 22.0
## The egg "In Kebabulo's shot" (eggs.json easter_mlask): the car stopped (under 1 m/s) within
## EGG_R m of the van for EGG_SECS seconds while he is out and filming.
const EGG_ID := "easter_mlask"
const EGG_R := 9.0
const EGG_SECS := 3.0
const DEST_ID := "rondo_daszynskiego"
const DEST_R := 300.0
const RESULT_LIFE := 10.0
## The padel result with the story's handoff waits longer: it asks what to do next.
const HANDOFF_LIFE := 30.0
## Seconds after a card closes before the next offer may open (the OK tap must not hit it).
static var CARD_REST: float = Pacer.num("trend", "card_rest")
## Seconds after a mission ends before a friend's phone call may ring (F 2026-11-08: Kebabulo rang
## in the middle of a mission). The call waits, it is not dropped: `_look` asks again.
static var CALL_REST: float = Pacer.num("trend", "call_rest")
const CUSTOMERS := ["Ania z HR", "Tomek z IT", "Kasia z marketingu", "Paweł z finansów", "Ola z działu prawnego", "Michał ze sprzedaży"]

## The run's stage (the kit's `phase` is RUN then); `order["stage"]` still names the step inside it.
enum Stage { NONE, PICKUP, DELIVER, RESULT, COUNTER }

## The director clears the offer slot before Zuzia's direct offer takes it.
signal direct_offer

var rivals: Node
var jobs: Node
var rides: Node
var graph: LaneGraph
## city_life.gd: the slots' state and doors.
var life: Node3D
## crowds.gd (the PISTACJA site and its drop); may be null.
var crowds: Node
var stage := Stage.NONE
## The places' points by id (the notebook's, `install` hands them in before `setup`).
var places := {}
## Set by the game each frame (no offers from the helicopter, the title screen or the bench).
var flying := false
var away := false
## Spacer: no request comes by itself.
var quiet := false
## The first-10 guide (first10.gd `_hold_offers`): a beat is due, no offer until it has fired.
var guide_hold := false
## The first-10 guide runs (first10.gd sets it for the guide's whole run, `hold_padel`): Kuba's padel
## call waits until it is over, and the story's early call (NEXT_AT) is not pulled in meanwhile. The
## replay answers the call and the three-point match pushes the guide's rescue, helicopter, cassette
## and ride minutes late (2026-11-09, again in the nightly of 2026-11-30 once NEXT_AT came in).
var padel_held := false
## A mission of another script is on (main.gd `_quest_running`: a rescue, a race, a job, a
## questline): no offer and no call. When it ends, calls wait CALL_REST s more (`_call_rest`).
var mission_on := false:
	set(v):
		if mission_on and not v:
			_call_rest = _played + CALL_REST
		mission_on = v
## Onto the arcade court (main.gd `_enter_padel`, padel_match.gd) with {partner, rivals, hour, flew,
## seed}; its end comes back through `arcade_done`. Unset (the checks): the card match.
var enter_padel: Callable
## The game clock's hour for the arcade's light (the ctx's `hour`, from `install`).
var hour_now: Callable
## --trend-job=4: the drop never ends (the test run).
var force_drop := false
var _keep_games := false
var last_usec := 0
var _fare_pin := {}
## The order: {slot, word, day, kerb, ring (pickup), door ring, road, customer, name}.
var order := {}
## The jobs done (the check, the log).
var done := 0

var _dest := Vector2.INF
var _cool := {}
## Session time before which no new offer opens (set when a card closes: CARD_REST).
var _card_rest := 0.0
## Session time before which no phone call rings (set when a mission ends: CALL_REST).
var _call_rest := 0.0
var _clock := 0.0
var _hold := 0.0
var _rng := RandomNumberGenerator.new()
## Seconds of play: the clock of every cool-down and rest here. It stands while the player is away
## in a ride (`away`), which the kit's own session clock does not.
var _played := 0.0
## The request's card as `_offer_card` gives it ({title, body, buttons, face}), written by the
## offer that made the order.
var _asked := {}
## The call's card as `_call_card` gives it ({who, about, face}).
var _caller := {}
## The order was taken (the run began): `_ended` then does what the old `_release` did. An offer
## nobody took ends without it (the old `_withdraw`), and `order` stays as it was.
var _ran := false
## `padel_meet`: the run starts at the match (no drive).
var _met := false
## An offer was withdrawn this frame: no look in the same frame.
var _withdrawn := false
var _world: Node3D
## Set by the game each frame: where the player is (the car, or the helicopter in the air).
var player_pos := Vector3.ZERO
## When the DESKA call may ring next (_played seconds).
var _deski_at := DESKI_FIRST
## The coffee run (coffee_run.gd, order kind "kawa"): when Zuzia calls next (s of play), the car
## left at the ROWERILO dock while the player rides, the world it stands in, the joke's clock.
var _kawa_at := CoffeeRun.FIRST
## Session time before which Zuzia doesn't walk up again (set when a run ends: no fresh offer the
## moment you hand the bike back at the dock).
var _kawa_rest := 0.0
var _kawa_refund: Array[String] = []
var _parked: Node3D
var _line_t := 0.0
## The coffee run: the last café's joke [pl, en] and how long it still holds the status line (s).
## F 2026-11-08: inside the stamp toast the jokes went by too fast to read.
var _kawa_joke: Array = []
var _kawa_joke_t := 0.0
## The coffee run: the warm glow over the café the player rides to (its front's glazing, from
## storefronts.gd's wall), the stop it is on, and its pulse clock. F 2026-11-08: "the café's front
## must light up, it's the quest".
var _kawa_glow: MeshInstance3D
var _kawa_glow_i := -1
var _kawa_glow_t := 0.0
## The call comes only within this many metres of the dock (a coffee run, not a road trip).
const KAWA_CALL_R := 1800.0
## "Mlask": the van {spot, at: Vector3, ring: Vector3, yaw} or {}, its node.
var van := {}
## --mlask-kebab: every MLASK request is the kebab one (test runs).
var mlask_kebab := false
## (bool) -> void: the city's 3D drawn or not, while the stand is up (GameCtx.city_drawn).
var city_drawn: Callable
var _ml_n := 0
var _stand_ui: KebabStandUi
var _van_node: MeshInstance3D
var _van_day := -1
## The fans' node (a child of the van), their bubble timer, the egg's stop timer and its callback
## (main.gd: egg_book.fire).
var _fans: MeshInstance3D
var _fan_t := 8.0
var _egg_t := 0.0
var egg: Callable
## "Dżemini": storefronts.gd (the shop's wall, for the sticker; may be null), whether the job is done
## (the save), when the call may ring next (_played s), the sticker's node once placed.
var storefronts: Node
var dz_done := false
## The Tajny klient opening is on (tajny_klient.gd, main.gd): DŻEMINI is in its story, so this call
## does not ring.
var dz_off := false
var _dz_at := DZ_FIRST
var _sticker: MeshInstance3D


## The pay for a delivery `road_m` metres by road on the trend's day `day`: {zl, base, tip,
## respect, out (day 6-7: "niemodne")}.
static func pay(road_m: float, day: int, on_time: bool) -> Dictionary:
	var base := BASE + roundi(PER_KM * road_m / 1000.0)
	var out := day >= 6
	var tip := TIP if on_time and not out else 0
	var zl := (base if on_time else roundi(base * 0.5)) + tip
	return {"zl": zl, "base": base, "tip": tip, "respect": RESPECT if on_time else 0, "out": out}


## The limited drop's pay for a delivery `road_m` metres by road: {zl, base, tip, respect}.
static func drop_pay(road_m: float, on_time: bool) -> Dictionary:
	var base := DROP_BASE + roundi(DROP_PER_KM * road_m / 1000.0)
	var tip := DROP_TIP if on_time else 0
	return {"zl": (base if on_time else roundi(base * 0.5)) + tip, "base": base, "tip": tip, "respect": DROP_RESPECT if on_time else 0}


## The "Czwarty" pay for `road_m` metres by road (one way): {zl, base, tip, respect}.
static func cz_pay(road_m: float, on_time: bool) -> Dictionary:
	var base := CZ_BASE + roundi(CZ_PER_KM * 2.0 * road_m / 1000.0)
	var tip := CZ_TIP if on_time else 0
	return {"zl": (base if on_time else roundi(base * 0.5)) + tip, "base": base, "tip": tip, "respect": CZ_RESPECT if on_time else 0}


## An open slot offers the job: its shop open, the trend on days 1-7 (state: slot_state's).
static func offers(st: Dictionary, hour: float) -> bool:
	return int(st.get("day", 8)) < CityLife.CYCLE and hour >= float(CityLife.SHOP_HOURS[0]) and hour < float(CityLife.SHOP_HOURS[1])


## Wires the trend job from the game (activity.gd `install`; main.gd's `_build_city_life` until
## TD-4 b9). None without the side jobs (no lane graph). --autopilot drives its runs, --trend-log
## logs them. `enter_padel`, `egg` and `quiet` are main.gd's hooks, set after the join (the padel
## court, the easter eggs and Spacer are main.gd's).
func install(ctx: GameCtx) -> bool:
	if ctx.jobs == null:
		return false
	super(ctx)
	name = "TrendJob"
	autopilot = ctx.flags.autopilot
	log_on = ctx.flags.trend_log
	mlask_kebab = ctx.flags.mlask_kebab
	city_drawn = ctx.city_drawn
	dialogue = ctx.dialogue
	rivals = ctx.rivals
	jobs = ctx.jobs
	rides = ctx.rides
	graph = ctx.graph as LaneGraph
	car = ctx.car
	vehicle = ctx.vehicle  # the helicopter's speed over the DESKA gate (`_low_and_slow`)
	life = ctx.life
	crowds = ctx.crowds
	for p: Dictionary in ctx.notes.places:
		places[str(p["id"])] = p["at"]
	hour_now = ctx.hour
	return true


## After the join (main.gd's `_build_city_life` until TD-4 b9): the deliveries learn of it, so the
## two never run at once (jobs.gd `trend`).
func joined(ctx: GameCtx) -> void:
	ctx.jobs.trend = self
	_padel_soon()


## Another activity's run ended: when it finished the chapter before padel, Kuba rings soon.
func other_ended(_a: Node) -> void:
	_padel_soon()


## Padel is the story's next chapter on this save.
func _padel_next() -> bool:
	return wallet != null and "intro" in wallet and StoryArc.next_id(wallet.intro, wallet.jobs) == "padel"


## Bring forward the first unseen invitation when padel becomes the next chapter.
func _padel_soon() -> void:
	if padel_held or not _padel_next() or StoryArc.presented(wallet.intro, "padel"):
		return
	_deski_at = minf(_deski_at, _played + randf_range(NEXT_AT.x, NEXT_AT.y))


## The first-10 guide starts (`on`) or ends: Kuba's padel call waits for its end (`padel_held`). At the
## start a call the story already pulled in (`joined`'s `_padel_soon`) goes back to DESKI_FIRST at least.
func hold_padel(on: bool) -> void:
	padel_held = on
	if on:
		_deski_at = maxf(_deski_at, DESKI_FIRST)


## Kuba's chapter is still ahead on this save (not done, silver or gold): its call is Kuba's. After
## it (or with no save to read) the random callers ring.
## The roadside fares (and the Mlask van's offer) give way now: a call of a kind before a request
## waits its turn (the director's `outranked`, asked for the fares' own kind, not the DESKA call's).
func fares_outranked() -> bool:
	return bool(outranked.call(int(OfferSlot.Kind.REQUEST)))


## The player is far enough from the court for Kuba's call to ring (`offer_deski_call` refuses nearer).
func _deski_far() -> bool:
	return Vector2(player_pos.x, player_pos.z).distance_to(DESKI_GATE) >= DESKI_NEAR


## Kuba's DESKA call is due now (its hours, its clock, not held, the chapter not closed).
func _deski_due(hour: float) -> bool:
	return not padel_held and not story_closed_now("padel") and hour >= DESKI_HOURS[0] and hour < DESKI_HOURS[1] \
			and _played >= _deski_at and (not _padel_story() or automatic_story("padel"))


## The slot's kind (offer_slot.gd): idle with the padel chapter's DESKA call due, a story chapter's
## call (it goes before a friend's); else the kit's (a ringing chapter call is STORY by its invite,
## the fares are requests).
func offer_kind() -> OfferSlot.Kind:
	if _deski_waits():
		return OfferSlot.Kind.STORY
	return super()


## While idle with the padel chapter's call due and able to ring, its chapter is the one it invites to,
## so the director orders it among the chapters before it rings. A dismissed order has no invite.
func invite_id() -> String:
	if phase == Phase.IDLE:
		return "padel" if _deski_waits() else ""
	return super()


func _deski_waits() -> bool:
	return phase == Phase.IDLE and _padel_story() and life != null and _deski_due(float(life.hour_now())) and _deski_far()


func _padel_story() -> bool:
	return wallet != null and "intro" in wallet and not StoryArc.is_done("padel", wallet.intro, wallet.jobs)


## The chapter match includes a replay or a restored run, even after the chapter was banked.
func _for_kuba() -> bool:
	return _padel_story() or intent == "replay" or (phase == Phase.RUN and replay_run) or (_restoring and _resume_id == "padel")


## `install` hands in the nodes (hud, dialogue, wallet, rivals, jobs, rides, graph, map, car, life,
## crowds), the places and the clock's hour before this.
func setup(world: Node3D) -> void:
	tag = "trend job"
	colour = COLOUR
	rescue_calls = RescueCalls.RESTART  # an order puts off a rescue call and counts it again from its end (the director)
	dark = Color("#2f6fb5")
	is_job = true
	offer_busy = false
	card_life = OFFER_LIFE
	super.setup(world)
	if wallet != null:
		var refund := int(wallet.keep.get(KAWA_OWED, 0))
		if refund > 0:
			wallet.keep_unset(KAWA_OWED)
			wallet.pay(refund)
			var line := Dialogue.words("coffee_run", "refund")
			_kawa_refund = [str(line[0]) % refund, str(line[1]) % refund]
	dz_done = wallet != null and bool(wallet.keep.get(DZ_KEEP, false))
	if dz_done and crowds != null and crowds.has_method("dzemini_mlask"):
		crowds.dzemini_mlask()
	_world = world
	_rng.randomize()
	_dest = places.get(DEST_ID, Vector2.INF)
	_van_node = MeshInstance3D.new()
	_van_node.mesh = van_mesh()
	_van_node.material_override = Models.material()
	_van_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_van_node.visible = false
	world.add_child(_van_node)
	_fans = MeshInstance3D.new()
	_fans.mesh = fans_mesh()
	_fans.material_override = Models.material()
	_fans.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_van_node.add_child(_fans)


## A card is up, or one closed a moment ago: new offers wait (see `_free`).
func offers_held() -> bool:
	return hold_offers(_played, _card_rest, hud != null and hud.cards_up())


## The rule itself: a card is up, or one closed less than CARD_REST s ago.
static func hold_offers(session: float, rest_until: float, card_up: bool) -> bool:
	return card_up or session < rest_until


## No friend's call (Kebabulo's Dżemini, Zuzia's coffee run, the DESKA call) rings during a mission,
## for CALL_REST s after one, or while a rescue call is already ringing (F 2026-11-08).
static func hold_calls(on_mission: bool, session: float, rest_until: float, rescue_ringing: bool) -> bool:
	return on_mission or rescue_ringing or session < rest_until


func has_target() -> bool:
	return phase == Phase.RUN and (stage == Stage.PICKUP or stage == Stage.DELIVER)


func target_position() -> Vector3:
	return order["ring"] if stage == Stage.PICKUP else order["door_ring"]


## Where the car should stop now (stop_assist.gd): the queue, then the door.
func stop_spot() -> Vector3:
	return target_position() if has_target() else Vector3.INF


func target_colour() -> Color:
	if _is_kawa():
		return CoffeeRun.COLOUR
	return CZ_COLOUR if _is_cz() else COLOUR  # the DESKA call's beacon is teal, so is its arrow (Astra hunt A15)


## The accepted DESKA call says "drive or fly": its arrow and map target stay on in the air too
## (Astra hunt A15: taking off took the only bearing to a small club across the city away).
func flies_to_target() -> bool:
	return flown or (phase == Phase.RUN and stage == Stage.DELIVER and _is_cz() and bool(order.get("call", false)))


func primary() -> bool:
	if phase == Phase.RUN and stage == Stage.RESULT and hud.card_is(self):
		return hud.press_card(0)
	return super()


## No offer or call opens while any card is on screen (a result or win card included), nor for
## CARD_REST s after one closed: the OK tap on a result card must never land on the next offer
## (Autopilot, padel at DESKA, 2026-11-08). The offer is only queued: `_look` asks again.
func _free() -> bool:
	if flying or away or quiet or guide_hold or mission_on or car.in_water or bool(rescue_busy.call()):
		return false
	if offers_held():
		return false
	if jobs != null and jobs.own_busy():
		return false
	if rides != null and not rides.idle():
		return false
	return (rivals == null or not rivals.busy()) and bool(free_now.call())


func _process(dt: float) -> void:
	if life == null or graph == null:
		return
	var t0 := Time.get_ticks_usec()
	super._process(dt)
	last_usec = Time.get_ticks_usec() - t0


## Every frame, before the phase's own part: the play clock, the sticker's beat, and a call or a
## request withdrawn (the old OFFER state's first test).
func _tick(dt: float) -> void:
	if not _kawa_refund.is_empty() and hud != null and hud.visible:
		hud.toast(_kawa_refund[0], _kawa_refund[1])
		_kawa_refund.clear()
	if not away:
		_played += dt
	if dz_done and _sticker == null and int(_t * 2.0) != int((_t - dt) * 2.0):
		_place_sticker()
	if (phase == Phase.RING or phase == Phase.OFFER) and (flying or away or mission_on or (jobs != null and jobs.own_busy())
			or (rides != null and rides.busy())):
		_withdrawn = true
		_end(0.0)


## Twice a second of play while idle (the kit's call clock is not used).
func _idle_tick(dt: float) -> void:
	if _withdrawn:
		_withdrawn = false
		return
	if int(_played * 2.0) != int((_played - dt) * 2.0):
		_look()


func _run_tick(dt: float) -> void:
	match stage:
		Stage.PICKUP:
			_pickup_tick(dt)
		Stage.DELIVER:
			_deliver_tick(dt)


## Twice a second: an open slot within 60 m offers the job.
func _look() -> void:
	var p := Vector2(car.global_position.x, car.global_position.z)
	if not _fare_pin.is_empty() and p.distance_to(_fare_pin["at"]) <= Lines.PIN_REACH:
		_arrive_at_fare()
		return
	if not _free() or life.slots_now.is_empty() or _dest == Vector2.INF:
		return
	var hour: float = life.hour_now()
	_van_tick(hour, life.weekday_now())
	var fares_wait := fares_outranked()
	if not fares_wait and not van.is_empty() and _van_node.visible and p.distance_to(Vector2(van["ring"].x, van["ring"].z)) <= ML_OFFER_R \
			and _played >= float(_cool.get(-3, 0.0)):
		_cool[-3] = _played + ML_COOL
		if offer_mlask():
			return
	# The message director's call spacing and quiet time, and TD-3's variety (the director's `my_turn`).
	var calls_ok: bool = not hold_calls(mission_on, _played, _call_rest, bool(call_waiting.call())) \
			and _call_gate() and bool(my_turn.call())
	# The one offer slot (Codex review 2026-12-10): Kuba's DESKA call that is due and held says so
	# (`call_waits`, so a lower kind gives way to it), and the roadside fares give way to any call of a
	# kind before a request's that waits (`outranked`).
	if not calls_ok and _deski_due(hour) and _deski_far():
		_waited = _session
	if fares_wait:
		return
	if calls_ok and not dz_done and not dz_off and van_out(hour) and _played >= _dz_at:
		_dz_at = _played + DZ_COOL
		if offer_dzemini():
			return
	if crowds != null and Crowds.pistacja_drop(hour, life.weekday_now()) and crowds.by_id.has(Crowds.PISTACJA_ID):
		var site: Dictionary = crowds.sites[crowds.by_id[Crowds.PISTACJA_ID]]
		if p.distance_to(site["door"]) <= OFFER_R and _played >= float(_cool.get(-1, 0.0)):
			_cool[-1] = _played + SLOT_COOL
			if offer_drop():
				return
	if calls_ok and not story_closed_now("kawa") and hour >= CoffeeRun.HOURS[0] and hour < CoffeeRun.HOURS[1] and _played >= _kawa_at \
			and p.distance_to(CoffeeRun.DOCK) <= KAWA_CALL_R:
		_kawa_at = _played + CoffeeRun.COOL
		if offer_kawa_call():
			return
	if calls_ok and _deski_due(hour):
		_deski_at = _played + (DESKI_RETRY if _padel_story() and _padel_next() else DESKI_COOL)  # a call that rings sets DESKI_COOL itself
		if offer_deski_call():
			return
	if crowds != null and crowds.by_id.has(Crowds.PADEL_ID) and int(Crowds.padel_queue(hour, life.weekday_now())[0]) >= CZ_MIN_QUEUE:
		var psite: Dictionary = crowds.sites[crowds.by_id[Crowds.PADEL_ID]]
		if p.distance_to(psite["door"]) <= OFFER_R and _played >= float(_cool.get(-2, 0.0)):
			_cool[-2] = _played + SLOT_COOL
			if offer_czwarty():
				return
	for i in life.slot_doors.size():
		var door: Vector2 = life.slot_doors[i]
		if door == Vector2.INF or p.distance_to(door) > OFFER_R or _played < float(_cool.get(i, 0.0)):
			continue
		if offers(life.slots_now[i], hour):
			_cool[i] = _played + SLOT_COOL
			offer(i)
			return


func pin_changed(_was: Dictionary, pin: Dictionary) -> void:
	_fare_pin = pin if str(pin.get("group", "")) in Lines.FARE_STARTS else {}


## Show the request for this door when the player arrives. A fare taken with START uses the player's own gate,
## since the quiet time on arrival holds the automatic requests.
func _arrive_at_fare() -> void:
	var taken := bool(_fare_pin.get("taken", false))
	if flying or (str(start_blocker.call()) != "" if taken else not _free()):
		return
	var hour: float = life.hour_now()
	var shown := false
	match str(_fare_pin["group"]):
		"mlask":
			_van_tick(hour, life.weekday_now())
			if van_out(hour) and not van.is_empty():
				var ring: Vector3 = van["ring"]
				if Vector2(ring.x, ring.z) == _fare_pin["at"]:
					shown = offer_mlask()
					_cool[-3] = _played + ML_COOL
		"drop":
			if Crowds.pistacja_drop(hour, life.weekday_now()):
				shown = offer_drop()
				_cool[-1] = _played + SLOT_COOL
		"trend":
			var slot: int = life.slot_doors.find(_fare_pin["at"])
			if slot >= 0 and slot < life.slots_now.size() and _fare_pin.get("trend_cycle") == life.slots_now[slot]["cycle"] \
					and offers(life.slots_now[slot], hour):
				shown = offer(slot)
				_cool[slot] = _played + SLOT_COOL
	drop_pin.call()
	if not shown:
		hud.toast("To zlecenie nie jest już dostępne", "This job is no longer available")


## G12c: the places for the full map's ZADANIA list while nothing is on: the open Wiralek
## slots ("Na czasie", only those not cooling down, so driving there brings the request), Kebabulo's
## van while it is out (Mlask) and PISTACJA's door during its Friday drop (Limitka). Each:
## {group, at (map x, z), colour, name [pl, en]}, as jobs.gd `offer_places`. A trend pin also
## names its cycle so a new trend at the same door cannot take over, including after a restore.
func offer_places() -> Array:
	var out: Array = []
	if not idle() or life == null or _dest == Vector2.INF:
		return out
	var hour: float = life.hour_now()
	for i in life.slot_doors.size():
		var door: Vector2 = life.slot_doors[i]
		if door == Vector2.INF or i >= life.slots_now.size() or _played < float(_cool.get(i, 0.0)):
			continue
		var st: Dictionary = life.slots_now[i]
		if offers(st, hour):
			out.append({"group": "trend", "at": door, "colour": COLOUR, "trend_cycle": int(st["cycle"]),
					"name": ["Na czasie · %s" % st["word"], "On trend · %s" % st["word"]]})
	if not van.is_empty() and van_out(hour) and _played >= float(_cool.get(-3, 0.0)):
		out.append({"group": "mlask", "at": Vector2(van["ring"].x, van["ring"].z), "colour": ML_COLOUR,
				"name": ["Mlask · van Kebabula", "Smack · Kebabulo's van"]})
	if crowds != null and Crowds.pistacja_drop(hour, life.weekday_now()) and crowds.by_id.has(Crowds.PISTACJA_ID) \
			and _played >= float(_cool.get(-1, 0.0)):
		var site: Dictionary = crowds.sites[crowds.by_id[Crowds.PISTACJA_ID]]
		out.append({"group": "drop", "at": site["door"], "colour": DROP_COLOUR,
				"name": ["Limitka · PISTACJA DO KOŃCA", "Limited drop · PISTACJA DO KOŃCA"]})
	return out


## The request at slot `i` (--trend-job too). False if no door fits. As every `offer_…` here: never
## during a run; one called while a call or a request of this job is still up takes its place, as
## before the kit (a test flag asks 1.5 s into the game, when the job may have asked by itself).
func offer(i: int) -> bool:
	if phase == Phase.RUN:
		return false
	var door: Vector2 = life.slot_doors[i]
	var st: Dictionary = life.slots_now[i]
	var k: Dictionary = jobs._kerb(door, door - life.slot_out[i] * 4.0, 3.5, [1.4, 2.2, 3.0])
	if k.is_empty():
		return false
	var kerb: Vector2 = (k["centre"] as Vector2) + (k["side"] as Vector2) * 2.0
	var rng := RandomNumberGenerator.new()
	rng.seed = done * 7919 + i * 31 + int(st["cycle"]) * 3
	var dest := _dest
	var to: Dictionary = jobs._pick_address(k["edge"], k["s"], kerb, 0.0, 9000.0, rng,
			func(a: Dictionary) -> bool: return (a["door"] as Vector2).distance_to(dest) <= DEST_R)
	if to.is_empty():
		if log_on:
			print("trend job: no door by Rondo Daszyńskiego reached from slot %d" % (i + 1))
		return false
	order = {"slot": i, "word": str(st["word"]), "day": int(st["day"]), "ring": Vector3(kerb.x, graph.surface(k["edge"], kerb), kerb.y),
			"door_ring": to["ring"], "road": float(to["road"]), "name": str(to["name"]),
			"customer": CUSTOMERS[rng.randi() % CUSTOMERS.size()]}
	colour = COLOUR
	_asked = {"title": ["NA CZASIE · %s" % order["word"], "On trend · %s" % st["word"]],
			"body": ["Biuro z Ronda Daszyńskiego chce trend, zanim minie. Dowóz w 6 min.",
			"Rondo Daszyńskiego wants it before it's over. 6 min to deliver."]}
	_offer()
	hud.ticker_out()
	if log_on:
		print("trend job: offer at slot %d (day %d, %s) for %s, %s, %.0f m by road" % [i + 1, order["day"], order["word"],
				order["customer"], order["name"], order["road"]])
	return true


## The limited drop's request at PISTACJA (--trend-job=4 too). False if no kerb or door fits.
func offer_drop() -> bool:
	if phase == Phase.RUN:
		return false
	if crowds == null or not crowds.by_id.has(Crowds.PISTACJA_ID):
		return false
	var site: Dictionary = crowds.sites[crowds.by_id[Crowds.PISTACJA_ID]]
	var door: Vector2 = site["door"]
	var out: Vector2 = site["out"]
	var k: Dictionary = jobs._kerb(door, door - out * 4.0, 3.5, [1.4, 2.2, 3.0])
	if k.is_empty():
		return false
	var kerb: Vector2 = (k["centre"] as Vector2) + (k["side"] as Vector2) * 2.0
	var rng := RandomNumberGenerator.new()
	rng.seed = done * 6007 + 17
	var to: Dictionary = jobs._pick_address(k["edge"], k["s"], kerb, DROP_FROM, DROP_TO, rng, func(_a: Dictionary) -> bool: return true)
	if to.is_empty():
		if log_on:
			print("trend job: no door %.0f-%.0f m from PISTACJA" % [DROP_FROM, DROP_TO])
		return false
	order = {"kind": "drop", "slot": -1, "word": "PISTACJA", "day": 0, "ring": Vector3(kerb.x, graph.surface(k["edge"], kerb), kerb.y),
			"door_ring": to["ring"], "road": float(to["road"]), "name": str(to["name"]),
			"customer": DROP_FRIENDS[rng.randi() % DROP_FRIENDS.size()]}
	colour = DROP_COLOUR
	_asked = {"title": ["LIMITKA · PISTACJA", "Limited drop · PISTACJA"],
			"body": ["Dropu jest tylko do 18:30. Znajomy chce pudełko, zanim się roztopi. Dowóz w 5 min.",
			"A friend wants a box before it melts. The drop ends at 18:30. 5 min to deliver."]}
	_offer()
	hud.ticker_out()
	if log_on:
		print("trend job: drop offer at PISTACJA for %s, %s, %.0f m by road" % [order["customer"], order["name"], order["road"]])
	return true


## The "Czwarty" request at PADELNIA (--trend-job=5 too): the pickup is the player's door, the
## delivery the court's kerb. False if no kerb or door fits.
func offer_czwarty() -> bool:
	if phase == Phase.RUN:
		return false
	if crowds == null or not crowds.by_id.has(Crowds.PADEL_ID):
		return false
	var site: Dictionary = crowds.sites[crowds.by_id[Crowds.PADEL_ID]]
	var door: Vector2 = site["door"]
	var out: Vector2 = site["out"]
	var venue := "PADELNIA"
	var k: Dictionary = jobs._kerb(door, door - out * 4.0, 3.5, [1.4, 2.2, 3.0])
	if k.is_empty():
		return false
	var kerb: Vector2 = (k["centre"] as Vector2) + (k["side"] as Vector2) * 2.0
	var rng := RandomNumberGenerator.new()
	rng.seed = done * 4001 + 29
	var from: Dictionary = jobs._pick_address(k["edge"], k["s"], kerb, CZ_FROM, CZ_TO, rng, func(_a: Dictionary) -> bool: return true)
	if from.is_empty():
		if log_on:
			print("trend job: no door %.0f-%.0f m from %s" % [CZ_FROM, CZ_TO, venue])
		return false
	order = {"kind": "czwarty", "slot": -1, "word": "PADEL", "day": 0, "ring": from["ring"],
			"door_ring": Vector3(kerb.x, graph.surface(k["edge"], kerb), kerb.y),
			"road": float(from["road"]), "name": venue, "customer": CZ_PLAYERS[rng.randi() % CZ_PLAYERS.size()], "from": str(from["name"])}
	colour = CZ_COLOUR
	_asked = {"title": ["CZWARTY · " + venue.to_upper(), "Fourth player · " + venue],
			"body": ["Grają we trzech. Zabierz %s spod %s i dowieź na kort w 7 min." % [order["customer"], order["from"]],
			"Three players are waiting. Fetch %s from %s and bring them to the court in 7 min." % [order["customer"], order["from"]]]}
	_offer()
	hud.ticker_out()
	if log_on:
		print("trend job: czwarty offer at %s: %s from %s, %.0f m by road" % [venue, order["customer"], order["from"], order["road"]])
	return true


## The DESKA call (--trend-job=7 too): a friend phones, the club is short of a fourth. It rings
## first (the caller and a bio, ODBIERZ / ODRZUĆ, as Szymek's boat race and Mati's rave); an
## answered call says what it wants (_deski_offer). Accepting sets the gate as the target at once
## (no pickup). Automatic calls use the usual ground and idle gates.
func offer_deski_call(force := false) -> bool:
	if phase == Phase.RUN:
		return false
	if not force and (not _free() or (_padel_story() and not _ring_turn("padel"))):
		return false
	var rng := RandomNumberGenerator.new()
	rng.seed = done * 7001 + 53 + roundi(_played)
	var who: String = DESKI_CALLERS[rng.randi() % DESKI_CALLERS.size()]
	if _for_kuba():
		who = "Kuba"
	var hurt: String = DESKI_INJURED[rng.randi() % DESKI_INJURED.size()]
	var gy: float = map.terrain_height(DESKI_GATE.x, DESKI_GATE.y)
	var dist := Vector2(player_pos.x, player_pos.z).distance_to(DESKI_GATE)
	# Skip the automatic ring near the court. The scheduler still owes the unseen invitation.
	if not force and dist < DESKI_NEAR:
		return false
	_deski_order(who, hurt, gy, dist, rng.randi())
	if phase != Phase.IDLE:
		# Over a request of this job that nobody answered yet: the call takes its place (the kit rings
		# from idle only).
		_end(0.0)
	ring()
	if log_on:
		print("trend job: DESKA call ringing from %s, %.0f m away" % [who, dist])
	return true


## A padel match at either gate. Only DESKA belongs to Kuba's call.
func _deski_order(who: String, hurt: String, gy: float, dist: float, seed: int, gate := DESKI_GATE, venue := "deski") -> void:
	if venue == "deski":
		_deski_at = maxf(_deski_at, _played + DESKI_COOL)
	order = {"kind": "czwarty", "call": venue == "deski", "stage": "ring", "slot": -1, "word": "PADEL", "day": 0, "ring": Vector3(gate.x, gy, gate.y),
			"door_ring": Vector3(gate.x, gy, gate.y), "road": dist * 1.3, "venue": venue,
			"name": "PALETY PADEL" if venue == "palety" else "WTS DESKA", "customer": who, "from": "", "hurt": hurt, "seed": seed}
	colour = CZ_COLOUR
	var bio: Array = DESKI_BIOS.get(who, ["Znajomy z padla.", "A friend from padel."])
	_caller = {"who": who, "about": bio, "face": _deski_face(who)}


## A DESKA friend's face: their padel portrait ("bartek_padel") where there is one, so the other
## Bartek (the TESŁO one, ev_tow.gd) never borrows it.
static func _deski_face(who: String) -> String:
	var padel := who.to_lower() + "_padel"
	return padel if Portraits.face(padel) != null else who


## The coffee run and padel are questlines; the trend calls are a side job (no invite line). The
## order's kind says which (F 2026-11-17).
func _invite() -> Array:
	match str(order.get("kind", "")):
		"kawa":
			return invites.get("kawa", [])
		"czwarty":
			if _at_palety():
				return invites.get("palety", [])
			# Only the DESKA call is Kuba's padel chapter; the roadside "Czwarty" fare by PADELNIA is a
			# plain job (Astra critique #6: it finished the chapter without a match).
			return invites.get("padel", []) if bool(order.get("call", false)) else []
	return []


func _call_card() -> Dictionary:
	return _caller


## Rebuild the missed call's order, since another job may have used the same activity since it rang.
func rings_for(story: String) -> bool:
	return story in ["", "padel", "kawa"]


func ring_again(story: String) -> bool:
	match story:
		"", "padel":
			return padel_ring()
		"kawa":
			return kawa_ring()
	return false


## The request's card; for an answered DESKA call, what the friend wants (the old `_deski_offer`).
func _offer_card() -> Dictionary:
	if str(order.get("stage", "")) == "ring":
		return _deski_offer()
	return _asked


## The answered DESKA call: what the friend wants, as the offer's card.
func _deski_offer() -> Dictionary:
	order["stage"] = "offer"
	var who: String = order["customer"]
	var hurt: String = order["hurt"]
	if log_on:
		print("trend job: DESKA call answered: %s broke a leg" % hurt)
	var body := ["„Halo? Gramy na Desce w padla, a %s ma nogę w gipsie po pole dance i wypadło z gry! Dojedź albo doleć na kort przy Zaruskiego, 8 minut. Kort opłacony do pełnej godziny!”" % hurt,
			"\"Hello? We're playing padel at DESKA, but %s has a leg in plaster after pole dance and dropped out! Drive or fly to the court on Zaruskiego, 8 minutes. The court is paid till the hour!\"" % hurt]
	if who == "Kuba" and _invite_id() == "padel":
		body = StoryArc.prepend(StoryArc.hook("padel", "opening"), [
				"%s ma nogę w gipsie po pole dance. Dojedź albo doleć na kort przy Zaruskiego, 8 minut. Kort opłacony do pełnej godziny!" % hurt,
				"%s has a leg in plaster after pole dance. Drive or fly to the court on Zaruskiego, 8 minutes. The court is paid till the hour!" % hurt])
	return {"title": ["%s: „BRAKUJE CZWARTEGO!”" % who.to_upper(), "%s: \"We need a fourth!\"" % who],
			"body": body, "face": _deski_face(who)}


# --- "Mlask": Kebabulo's review (G5) ----------------------------------------------------------

## The van's mesh: a cream box van, a pink band, dark windows, the big lens on the roof, in the
## models' one material (~150 plus the lettering). Local frame: +Z forward, origin on the ground.
static func van_mesh() -> ArrayMesh:
	var st := Models._begin()
	Models.box(st, Vector3(0, 1.25, 0), Vector3(2.0, 1.9, 5.2), VAN_CREAM)
	Models.box(st, Vector3(0, 0.95, 0), Vector3(2.04, 0.28, 5.24), VAN_PINK)
	Models.box(st, Vector3(0, 1.75, 2.35), Vector3(1.86, 0.6, 0.56), VAN_DARK)
	Models.box(st, Vector3(1.01, 1.7, 0.6), Vector3(0.04, 0.55, 1.6), VAN_DARK)
	Models.box(st, Vector3(-1.01, 1.7, 0.6), Vector3(0.04, 0.55, 1.6), VAN_DARK)
	for z: float in [-1.7, 1.7]:
		for x: float in [-0.95, 0.95]:
			Models.box(st, Vector3(x, 0.32, z), Vector3(0.3, 0.64, 0.64), VAN_DARK)
	Models.box(st, Vector3(0, 2.3, -0.4), Vector3(0.5, 0.2, 0.5), VAN_DARK)
	Models.box(st, Vector3(0, 2.62, -0.4), Vector3(0.62, 0.44, 0.9), VAN_DARK)
	Models.box(st, Vector3(0, 2.62, 0.12), Vector3(0.5, 0.36, 0.16), VAN_PINK)
	var mesh := st.commit()
	var tx := _van_lettering("KEBABULO TV", -0.2, 0.58)
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tx.surface_get_arrays(0))
	return mesh


## `text` in the pixel font (5 cm pixels, flat dark quads, a row's lit run is one quad) on both
## flanks of the van, centred at (zc, yc), below the pink band: a second surface of the van mesh.
static func _van_lettering(text: String, zc: float, yc: float) -> ArrayMesh:
	var s := Models.Shape.new()
	var f := Models.fin(VAN_DARK)
	var px := 0.05
	var wide := PixelFont.width(text) * px
	var runs := {}  # row -> sorted columns
	PixelFont.each_pixel(text, 0, func(col: int, row: int) -> void:
		if not runs.has(row):
			runs[row] = []
		runs[row].append(col))
	for sgn: float in [-1.0, 1.0]:
		# Seen from +x the text runs towards -z, from -x towards +z.
		var x := sgn * 1.03
		var first := zc + sgn * wide * 0.5
		var top := yc + 3.5 * px + PixelFont.BODY * px
		for row: int in runs:
			var cols: Array = runs[row]
			cols.sort()
			var i := 0
			while i < cols.size():
				var j := i
				while j + 1 < cols.size() and int(cols[j + 1]) == int(cols[j]) + 1:
					j += 1
				var za := first - sgn * int(cols[i]) * px
				var zb := first - sgn * (int(cols[j]) + 1) * px
				var yt := top - row * px
				s.side_rect(x, sgn, yt - px, yt, minf(za, zb), maxf(za, zb), f)
				i = j + 1
	return s.mesh()


## Five fans standing behind the van along the kerb, one holding a phone up: a single mesh in the
## van's local frame (a child of it, so it parks and hides with it).
static func fans_mesh() -> ArrayMesh:
	var st := Models._begin()
	var spots := [Vector3(-0.7, 0, -3.4), Vector3(0.5, 0, -3.7), Vector3(-0.1, 0, -4.5), Vector3(1.0, 0, -4.6), Vector3(-1.1, 0, -4.9)]
	for i in spots.size():
		var o: Vector3 = spots[i]
		var shirt := Color(FAN_SHIRTS[i % FAN_SHIRTS.size()])
		for side in [-1.0, 1.0]:
			Models.box(st, o + Vector3(0.11 * side, 0.43, 0), Vector3(0.17, 0.86, 0.22), VAN_DARK)
		Models.box(st, o + Vector3(0, 1.15, 0), Vector3(0.46, 0.62, 0.28), shirt)
		for side in [-1.0, 1.0]:
			Models.box(st, o + Vector3(0.29 * side, 1.12, 0), Vector3(0.12, 0.56, 0.16), shirt)
		Models.box(st, o + Vector3(0, 1.58, 0), Vector3(0.26, 0.26, 0.26), Color("#e2b48c"))
		Models.box(st, o + Vector3(0, 1.72, 0.02), Vector3(0.28, 0.08, 0.3), Color("#4a3426"))
	# The phone, raised towards the van: the third fan's arm up, a dark slab with a lit face.
	Models.box(st, spots[2] + Vector3(0.2, 1.62, 0.28), Vector3(0.1, 0.18, 0.04), VAN_DARK)
	return st.commit()


## Is the van out at `hour`? Its spot on `weekday` (1 Monday .. 7 Sunday).
static func van_out(hour: float) -> bool:
	return hour >= float(ML_HOURS[0]) and hour < float(ML_HOURS[1])


static func van_spot(weekday: int) -> String:
	return ML_SPOTS[posmod(weekday, ML_SPOTS.size())]


## The grade's words: [Polish, English] ("7,5 MLASKA", "8 MLASKÓW", "3 MLASKI"; "7.5 SMACKS").
static func grade_words(g: float) -> Array:
	var whole := is_equal_approx(g, roundf(g))
	var num_pl := ("%d" % int(g)) if whole else ("%d,%d" % [int(g), int(roundf(g * 10.0)) % 10])
	var num_en := ("%d" % int(g)) if whole else ("%.1f" % g)
	var word := "MLASKA"
	if whole:
		var n := int(g)
		word = "MLASK" if n == 1 else ("MLASKI" if n % 10 >= 2 and n % 10 <= 4 and (n % 100 < 12 or n % 100 > 14) else "MLASKÓW")
	return ["%s %s" % [num_pl, word], "%s SMACK%s" % [num_en, "" if num_en == "1" else "S"]]


## The pay for `road_m` metres by road (the bring leg; the sticker goes back the same way). The
## kebab MLASK passes its `grade`: the tip only from ML_TIP_FROM up (the stand's stake).
static func ml_pay(road_m: float, warm: bool, on_time: bool, grade := -1.0) -> Dictionary:
	var base := ML_BASE + roundi(ML_PER_KM * 2.0 * road_m / 1000.0)
	var good := warm and on_time
	var tip := ML_TIP if good and (grade < 0.0 or grade >= ML_TIP_FROM) else 0
	return {"zl": (base if good else roundi(base * 0.5)) + tip, "base": base, "tip": tip, "respect": ML_RESPECT if good else 0}


## The kebab MLASK's par time for `road_m` metres by road (full heat up to it).
static func ml_par(road_m: float) -> float:
	return minf(ML_PAR_PAD + road_m / ML_PAR_MPS, ML_WARM * 0.8)


## The heat, 1 at `par_s` or sooner, 0 at ML_WARM, linear between (pure).
static func ml_heat(bring_s: float, par_s: float) -> float:
	return clampf((ML_WARM - bring_s) / maxf(ML_WARM - par_s, 1.0), 0.0, 1.0)


## The kebab MLASK's grade (pure): 7, +1 his dish, +0.5 his sauce, + up to 1 for the heat, the pour
## (ML_POUR), to 0.1 in 6-9.5; 10 for his dish and sauce, a good pour and in par time; over ML_WARM
## cold, ML_COLD_GRADE.
static func ml_grade(dish_ok: bool, sauce_ok: bool, bring_s: float, par_s: float, pour: String) -> float:
	if bring_s > ML_WARM:
		return ML_COLD_GRADE
	if dish_ok and sauce_ok and pour == "good" and bring_s <= par_s:
		return 10.0
	var g := 7.0 + (1.0 if dish_ok else 0.0) + (0.5 if sauce_ok else 0.0) + ml_heat(bring_s, par_s) + float(ML_POUR.get(pour, 0.0))
	return clampf(roundf(g * 10.0) / 10.0, 6.0, 9.5)


## What the review's roast is about (pure): the mrozulo_review tag of what cost most ("wrong_dish",
## "wrong_sauce", "cooling", "dry", "jacket"), "perfect" for a 10, "cold" over ML_WARM, else
## "kebab_good".
static func ml_roast(dish_ok: bool, sauce_ok: bool, bring_s: float, par_s: float, pour: String) -> String:
	if bring_s > ML_WARM:
		return "cold"
	if ml_grade(dish_ok, sauce_ok, bring_s, par_s, pour) >= 10.0:
		return "perfect"
	var costs := {"wrong_dish": 0.0 if dish_ok else 1.0, "wrong_sauce": 0.0 if sauce_ok else 0.5,
			"cooling": 1.0 - ml_heat(bring_s, par_s), pour: -float(ML_POUR.get(pour, 0.0))}
	var worst := "kebab_good"
	var most := 0.25
	for k: String in costs:
		if float(costs[k]) > most:
			most = float(costs[k])
			worst = k
	return worst


## The wish's words [Polish, English] ("BOX · CZOSNKOWY"), from the stand's menu words.
static func wish_words(wish: Vector2i) -> Array:
	var d := KebabStand.say("dish_%d" % wish.x)
	var c := KebabStand.say("sauce_%d" % wish.y)
	if d.is_empty() or c.is_empty():
		return ["?", "?"]
	return ["%s · %s" % [d[0], c[0]], "%s · %s" % [d[1], c[1]]]


## Puts the van at today's spot while it is out (twice a second, from _look).
func _van_tick(hour: float, weekday: int) -> void:
	var out := van_out(hour)
	if weekday != _van_day:
		_van_day = weekday
		van = _park_van(van_spot(weekday))
	var show := (out or (_is_dz() and busy())) and not van.is_empty()
	if _van_node != null and _van_node.visible != show:
		_van_node.visible = show
	if show:
		_fans_tick(hour)
	else:
		_egg_t = 0.0


## Twice a second while the van is out: the fans' chatter when the car is near, and the egg (the
## car parked by the van while he films). `hour` is the game hour.
func _fans_tick(_hour: float) -> void:
	var at: Vector3 = van["at"]
	var d := Vector2(car.global_position.x - at.x, car.global_position.z - at.z).length()
	if d <= FAN_TALK_R and dialogue != null:
		_fan_t -= 0.5
		if _fan_t <= 0.0:
			_fan_t = _rng.randf_range(FAN_GAP[0], FAN_GAP[1])
			var back := Vector3(at.x, at.y, at.z) + (_van_node.global_transform.basis * Vector3(0, 0, -4.0))
			dialogue.say_ambient(func() -> Vector3: return back, "", "viral", "mrozulo", 4.0, ML_COLOUR, 2.2, true)
	if d <= EGG_R and not flying and car.velocity.length() < 1.0:
		_egg_t += 0.5
		if _egg_t >= EGG_SECS and egg.is_valid():
			_egg_t = -1000.0
			egg.call(EGG_ID)
	elif _egg_t > 0.0:
		_egg_t = 0.0


## The van by the kerb nearest the place `spot` (or at the point `near`): {spot, at, ring, yaw}.
func _park_van(spot: String, near := Vector2.INF) -> Dictionary:
	var p: Vector2 = near if near != Vector2.INF else places.get(spot, Vector2.INF)
	if p == Vector2.INF:
		if log_on:
			print("trend job: Kebabulo's van: no place %s" % spot)
		return {}
	var hit: Array = graph.snap(p, 80.0)
	if hit.is_empty():
		if log_on:
			print("trend job: Kebabulo's van: no road within 80 m of %s" % spot)
		return {}
	var road: Vector2 = graph.point_at(hit[0], hit[2])
	var toward := road if road.distance_to(p) > 1.0 else p + Vector2(4.0, 0.0)
	var k: Dictionary = jobs._kerb(road + (p - road).normalized() * 0.5 if road.distance_to(p) > 1.0 else p, toward, 3.5, [1.4, 2.2, 3.0])
	if k.is_empty():
		if log_on:
			print("trend job: Kebabulo's van: no kerb by %s" % spot)
		return {}
	var side: Vector2 = k["side"]
	var c: Vector2 = k["centre"]
	var ring2 := c + side * 2.0
	var at2 := c + side * 4.4
	var y: float = graph.surface(k["edge"], ring2)
	var yaw := atan2(side.y, -side.x)
	var v := {"spot": spot, "ring": Vector3(ring2.x, y, ring2.y), "at": Vector3(at2.x, map.ground_height(at2.x, at2.y), at2.y), "yaw": yaw}
	if _van_node != null:
		_van_node.global_transform = Transform3D(Basis(Vector3.UP, yaw), v["at"])
	if log_on:
		print("trend job: Kebabulo's van at %s (%.0f, %.0f)" % [spot, at2.x, at2.y])
	return v


## The new place he wants: the nearest open Wiralek slot on its days 1-3, else KUKŁA's nearest
## door: {name, ring: Vector3, edge, s, slot (index or -1), site (crowds id or "")} or {}.
func _new_place(from: Vector2, hour: float) -> Dictionary:
	var best := {}
	var bd := INF
	for i in life.slot_doors.size():
		var door: Vector2 = life.slot_doors[i]
		var st: Dictionary = life.slots_now[i]
		if door == Vector2.INF or int(st.get("day", 8)) > 3 or not offers(st, hour):
			continue
		var d := door.distance_to(from)
		if d < bd:
			var k: Dictionary = jobs._kerb(door, door - life.slot_out[i] * 4.0, 3.5, [1.4, 2.2, 3.0])
			if not k.is_empty():
				bd = d
				var kerb: Vector2 = (k["centre"] as Vector2) + (k["side"] as Vector2) * 2.0
				best = {"name": str(st["word"]), "ring": Vector3(kerb.x, graph.surface(k["edge"], kerb), kerb.y), "edge": k["edge"],
						"s": k["s"], "slot": i, "site": CityLife.SLOTS[i]}
	if not best.is_empty() or crowds == null:
		return best
	for id: String in Crowds.KUKLA:
		if not crowds.by_id.has(id):
			continue
		var site: Dictionary = crowds.sites[crowds.by_id[id]]
		if not site.has("door"):
			continue
		var door: Vector2 = site["door"]
		var d := door.distance_to(from)
		if d < bd:
			var k: Dictionary = jobs._kerb(door, door - (site["out"] as Vector2) * 4.0, 3.5, [1.4, 2.2, 3.0])
			if not k.is_empty():
				bd = d
				var kerb: Vector2 = (k["centre"] as Vector2) + (k["side"] as Vector2) * 2.0
				best = {"name": "KUKŁA", "ring": Vector3(kerb.x, graph.surface(k["edge"], kerb), kerb.y), "edge": k["edge"],
						"s": k["s"], "slot": -1, "site": id}
	return best


## Kebabulo's request by his van (--trend-job=6 too, which first parks the van by the car).
func offer_mlask(force_here := false) -> bool:
	if phase == Phase.RUN:
		return false
	if force_here:
		var p := Vector2(car.global_position.x, car.global_position.z)
		van = _park_van("here", p + Vector2(0.0, -12.0))
		_van_day = life.weekday_now() if life != null else -1
		if _van_node != null:
			_van_node.visible = not van.is_empty()
	if van.is_empty():
		return false
	var vr: Vector3 = van["ring"]
	var kebab := _kebab_turn()
	var place := _kemal_place() if kebab else {}
	if place.is_empty():
		kebab = false
		place = _new_place(Vector2(vr.x, vr.z), life.hour_now())
	if place.is_empty():
		if log_on:
			print("trend job: Kebabulo found no new place open")
		return false
	var road := _road_m(Vector2(vr.x, vr.z), Vector2(place["ring"].x, place["ring"].z))
	order = {"kind": "mlask", "stage": "fetch", "slot": int(place["slot"]), "word": str(place["name"]), "day": 0,
			"ring": place["ring"], "door_ring": vr, "road": road, "name": "Kebabulo", "customer": "Kebabulo",
			"site": str(place["site"]), "place_ring": place["ring"], "warm": true}
	colour = ML_COLOUR
	_asked = {"title": ["MLASK · KEBABULO", "Smack · Kebabulo"],
			"body": ["Siema, tu Kebabulo! %s, nowe miejsce. Weź mi coś, tylko ma być ciepłe." % order["word"],
			"Hi, Kebabulo here! %s, a new place. Grab me something, and keep it warm." % order["word"]]}
	if kebab:
		var menu: Dictionary = KebabStand.stand_of(ML_STAND)
		var wish := Vector2i(_rng.randi() % maxi(1, (menu.get("dishes", []) as Array).size()),
				_rng.randi() % maxi(1, (menu.get("sauces", []) as Array).size()))
		var ww := wish_words(wish)
		order["kebab"] = true
		order["wish"] = wish
		order["wish_words"] = ww
		order["par"] = ml_par(road)
		_asked["body"] = ["Siema, tu Kebabulo! %s. Weź mi kebaba: %s. I ma być ciepłe!" % [ML_KEMAL, ww[0]],
				"Hi, Kebabulo here! %s. Get me a kebab: %s. And keep it warm!" % [ML_KEMAL, ww[1]]]
	_ml_n += 1
	_offer()
	hud.ticker_out()
	if log_on:
		print("trend job: Kebabulo's offer: %s, %.0f m%s" % [order["word"], road,
				(", the wish %s (par %.0f s)" % [order["wish_words"][1], order["par"]]) if kebab else ""])
	return true


## This request is the kebab one: --mlask-kebab, or every ML_KEBAB_EVERY-th once Tajny klient is done.
func _kebab_turn() -> bool:
	if mlask_kebab:
		return true
	return wallet != null and bool(wallet.keep.get(TAJNY_KEEP, false)) and _ml_n % ML_KEBAB_EVERY == ML_KEBAB_EVERY - 1


## KEBAB U KEMALA's kerb as a new place (`_new_place`'s shape), or {}.
func _kemal_place() -> Dictionary:
	if crowds == null or not crowds.by_id.has(Crowds.KEMAL_ID):
		return {}
	var site: Dictionary = crowds.sites[crowds.by_id[Crowds.KEMAL_ID]]
	if not site.has("door") or not site.has("out"):
		return {}
	var door: Vector2 = site["door"]
	var k: Dictionary = jobs._kerb(door, door - (site["out"] as Vector2) * 4.0, 3.5, [1.4, 2.2, 3.0])
	if k.is_empty():
		return {}
	var kerb: Vector2 = (k["centre"] as Vector2) + (k["side"] as Vector2) * 2.0
	return {"name": ML_KEMAL, "ring": Vector3(kerb.x, graph.surface(k["edge"], kerb), kerb.y), "edge": k["edge"],
			"s": k["s"], "slot": -1, "site": Crowds.KEMAL_ID}


func _is_ml_kebab() -> bool:
	return _is_ml() and bool(order.get("kebab", false))


## The queue let him in: Kemal's 2D stand to Kebabulo's wish (his ticket, his tab), the world held
## (kebab_stand_ui.gd `hold_world`, the one copy Tajny's run uses too). WYJDŹ: `_counter_done`.
func _open_counter() -> void:
	stage = Stage.COUNTER
	order["stage"] = "counter"
	_hold = 0.0
	hide_status()
	_beacon.waving = false
	if _stand_ui == null:
		_stand_ui = KebabStandUi.new()
		_stand_ui.name = "KebabStand"
		var host: Node = hud.get_parent() if hud != null and hud.get_parent() != null else self
		host.add_child(_stand_ui)
		_stand_ui.finished.connect(_counter_done)
	_stand_ui.wire(hud, wallet, autopilot, log_on)
	_stand_ui.hold(car, hud, city_drawn)
	_stand_ui.open(ML_STAND, false, order["wish"])
	if log_on:
		print("trend job: the MLASK counter at %s, the wish %s" % [ML_KEMAL, order["wish_words"][1]])


## WYJDŹ: the kebab made (kebab_stand.gd `result`, on Kebabulo's tab); to the van, the clock from now.
func _counter_done(r: Dictionary) -> void:
	_stand_ui.release()
	if phase != Phase.RUN or stage != Stage.COUNTER:
		return
	order["made"] = r
	order["stage"] = "fetch"
	stage = Stage.DELIVER
	_clock = 0.0
	_t = 0.0
	_beacon.waving = true
	_beacon.place(order["door_ring"], ARRIVE - 0.5)
	hud.toast("Kebab dla Kebabula! Wieź, póki ciepły", "Kebabulo's kebab! Bring it while it's hot")
	if log_on:
		var w: Vector2i = order["wish"]
		print("trend job: the MLASK kebab made: dish %d (wish %d), sauce %d (wish %d), pour %s, tipped %s" % [
				int(r.get("dish", -1)), w.x, int(r.get("sauce", -1)), w.y, str(r.get("pour", "good")), str(r.get("tipped", false))])


## The stand taken down with the run, any way it ends (the one exit, `_ended`).
func _close_counter() -> void:
	if _stand_ui != null and _stand_ui.inside:
		_stand_ui.hide_now()


## At the van with the kebab: the graded review, the pay, the end (no sticker leg: Kemal has his).
func _arrive_ml_kebab() -> void:
	var made: Dictionary = order.get("made", {})
	var w: Vector2i = order["wish"]
	var dish_ok := int(made.get("dish", -1)) == w.x
	var sauce_ok := int(made.get("sauce", -1)) == w.y
	var pour := str(made.get("pour", "good"))
	var par := float(order["par"])
	var warm := _clock <= ML_WARM
	var g := ml_grade(dish_ok, sauce_ok, _clock, par, pour)
	var roast := ml_roast(dish_ok, sauce_ok, _clock, par, pour)
	order["warm"] = warm
	order["grade"] = g
	var got := wish_words(Vector2i(int(made.get("dish", 0)), int(made.get("sauce", 0))))
	var want_d := KebabStand.say("dish_%d" % w.x)
	var want_s := KebabStand.say("sauce_%d" % w.y)
	var got_d := KebabStand.say("dish_%d" % int(made.get("dish", 0)))
	var l: Array = dialogue.line("mrozulo_review", roast, true) if dialogue != null else []
	var line := [str(l[0]), str(l[1])] if not l.is_empty() else ["Je się. Mlaska się.", "One eats. One smacks."]
	for i in 2:
		var want: String = str((want_s if roast == "wrong_sauce" else want_d)[i]) if not want_d.is_empty() and not want_s.is_empty() else "?"
		line[i] = line[i].replace("{want}", want).replace("{got}", str(got_d[i]) if not got_d.is_empty() else "?")
	var r := ml_pay(float(order["road"]), warm, true, g)
	pay_result(int(r["zl"]), int(r["respect"]), "trend")
	done += 1
	var gw := grade_words(g)
	order["stage"] = "done"
	stage = Stage.RESULT
	_t = 0.0
	hide_status()
	_beacon.waving = false
	show_side_card(["RECENZJA · %s" % gw[0], "Review · %s" % gw[1]],
			["„%s”\nChciał: %s · dostał: %s\n+%d zł (napiwek %d zł), +%d szacunku" % [line[0], order["wish_words"][0], got[0], int(r["zl"]), int(r["tip"]), int(r["respect"])],
			"\"%s\"\nWanted: %s · got: %s\n+%d zł (tip %d zł), +%d respect" % [line[1], order["wish_words"][1], got[1], int(r["zl"]), int(r["tip"]), int(r["respect"])]],
			PackedStringArray(["OK"]), RESULT_LIFE)
	print("trend job: Kebabulo graded the kebab after %.0f s (par %.0f s, %s): %s, %s; +%d zł (base %d, tip %d), +%d respect" % [
			_clock, par, roast, gw[1], "dish ok" if dish_ok else "wrong dish", int(r["zl"]), int(r["base"]), int(r["tip"]), int(r["respect"])])


func _is_ml() -> bool:
	return str(order.get("kind", "")) == "mlask"


## At the van: the review card; the sticker leg starts when it is closed.
func _arrive_ml_review() -> void:
	var warm := _clock <= ML_WARM
	order["warm"] = warm
	order["bring_s"] = _clock
	var g: float = ML_GRADES[_rng.randi() % ML_GRADES.size()] if warm else ML_COLD_GRADE
	order["grade"] = g
	var gw := grade_words(g)
	var l: Array = dialogue.line("mrozulo_review", "warm" if warm else "cold", true) if dialogue != null else []
	var line := [str(l[0]), str(l[1])] if not l.is_empty() else ["Je się. Mlaska się.", "One eats. One smacks."]
	order["stage"] = "review"
	stage = Stage.RESULT
	_t = 0.0
	hide_status()
	_beacon.waving = false
	show_side_card(["RECENZJA · %s" % gw[0], "Review · %s" % gw[1]],
			["„%s”\nZawieź naklejkę do %s w 4 min." % [line[0], order["word"]], "\"%s\"\nTake the sticker to %s in 4 min." % [line[1], order["word"]]],
			PackedStringArray(["NAKLEJKA"]))
	print("trend job: Kebabulo reviewed %s after %.0f s (%s): %s" % [order["word"], _clock, "warm" if warm else "cold", gw[0]])


## The sticker leg: back to the place.
func _start_sticker() -> void:
	order["stage"] = "sticker"
	order["door_ring"] = order["place_ring"]
	stage = Stage.DELIVER
	_clock = 0.0
	_t = 0.0
	_beacon.waving = true
	_beacon.place(order["door_ring"], ARRIVE - 0.5)
	hud.toast("Naklejka MLASK: do %s" % order["word"], "The MLASK sticker: to %s" % order["word"])


func _arrive_ml_sticker() -> void:
	var on_time := _clock <= ML_STICKER
	var r := ml_pay(float(order["road"]), bool(order["warm"]), on_time)
	pay_result(int(r["zl"]), int(r["respect"]), "trend")
	done += 1
	if crowds != null and crowds.has_method("mrozulo_boost") and str(order["site"]) != "":
		crowds.mrozulo_boost(str(order["site"]))
	var l: Array = dialogue.line("mrozulo_owner", "", false) if dialogue != null else []
	var line := [str(l[0]), str(l[1])] if not l.is_empty() else ["Kebabulo nas polecił? Otwieram drugą kasę.", "Kebabulo recommends us? Opening a second till."]
	var gw := grade_words(float(order["grade"]))
	var head := "MLASK · +%d zł" % int(r["zl"])
	var body := "„%s” · %s\n%s · +%d zł (napiwek %d zł), +%d szacunku" % [line[0], order["word"], gw[0], int(r["zl"]), int(r["tip"]), int(r["respect"])]
	var body_en := "\"%s\"\n%s · +%d zł (tip %d zł), +%d respect" % [line[1], gw[1], int(r["zl"]), int(r["tip"]), int(r["respect"])]
	order["stage"] = "done"
	stage = Stage.RESULT
	_t = 0.0
	hide_status()
	_beacon.waving = false
	_beacon.place(order["door_ring"], ARRIVE - 0.5, false, true)
	show_side_card([head, "Smack · +%d zł" % int(r["zl"])], [body, body_en], PackedStringArray(["OK"]), RESULT_LIFE)
	print("trend job: the MLASK sticker at %s in %.0f s (%s, %s): +%d zł (base %d, tip %d), +%d respect, the queue grows" % [
			order["word"], _clock, "warm" if bool(order["warm"]) else "cold", "on time" if on_time else "late", int(r["zl"]),
			int(r["base"]), int(r["tip"]), int(r["respect"])])


# --- "Dżemini": Kebabulo's call (G5b) ----------------------------------------------------------

func _is_dz() -> bool:
	return str(order.get("kind", "")) == "dzemini"


## Metres by road from `a` to `b` on the lane graph, as a player drives it (one-ways, no off-map
## links; jobs.gd `_pick_address`'s way), for the pay (PT-77, Autopilot 2026-12-01: Dżemini's
## straight × 1.3 said 1019 m where the road was 1650-2600 m). Straight × 1.3 when either end has
## no lane within 30 m or no way joins them.
func _road_m(a: Vector2, b: Vector2) -> float:
	var straight := a.distance_to(b) * 1.3
	if graph == null:
		return straight
	var ha := graph.snap(a, 30.0, Vector2.ZERO, true, true)
	var hb := graph.snap(b, 30.0, Vector2.ZERO, true, true)
	if ha.is_empty() or hb.is_empty() or int(ha[0]) >= graph.e_b.size() or int(hb[0]) >= graph.e_b.size():
		return straight
	var road := graph.trip(graph.distances_from(graph.e_b[ha[0]], false), ha[0], ha[2], hb[0], hb[2])
	return road if road < INF else straight


## The "Dżemini" pay for `road_m` metres by road (the shop to the van): {zl, base, tip, respect}.
static func dz_pay(road_m: float, warm: bool) -> Dictionary:
	var base := DZ_BASE + roundi(DZ_PER_KM * road_m / 1000.0)
	var tip := DZ_TIP if warm else 0
	return {"zl": (base if warm else roundi(base * 0.5)) + tip, "base": base, "tip": tip, "respect": DZ_RESPECT if warm else 0}


## Kebabulo's call (--trend-job=8 too, with `force`): pickup by DŻEMINI's queue, delivery to his van
## at today's spot. False with a job on (unless forced), or no shop, kerb or van spot.
func offer_dzemini(force := false) -> bool:
	if phase == Phase.RUN:
		return false
	if not force and not _free():
		return false
	if crowds == null or not crowds.by_id.has(DZ_SITE):
		return false
	var site: Dictionary = crowds.sites[crowds.by_id[DZ_SITE]]
	if not site.has("door") or not site.has("out"):
		return false
	var door: Vector2 = site["door"]
	var k: Dictionary = jobs._kerb(door, door - (site["out"] as Vector2) * 4.0, 3.5, [1.4, 2.2, 3.0])
	if k.is_empty():
		return false
	var kerb: Vector2 = (k["centre"] as Vector2) + (k["side"] as Vector2) * 2.0
	if van.is_empty() and life != null:
		# Today's spot, else the next of his spots that has a kerb.
		_van_day = life.weekday_now()
		for k2 in ML_SPOTS.size():
			van = _park_van(van_spot(_van_day + k2))
			if not van.is_empty():
				break
	if van.is_empty():
		if log_on:
			print("trend job: Dżemini: no van spot")
		return false
	if _van_node != null:
		_van_node.visible = true
	var vr: Vector3 = van["ring"]
	var road := _road_m(kerb, Vector2(vr.x, vr.z))
	order = {"kind": "dzemini", "stage": "fetch", "slot": -1, "word": "DŻEMINI", "day": 0,
			"ring": Vector3(kerb.x, graph.surface(k["edge"], kerb), kerb.y), "door_ring": vr, "road": road,
			"name": "Kebabulo", "customer": "Kebabulo", "site": DZ_SITE}
	colour = ML_COLOUR
	_asked = {"title": ["📞 KEBABULO DZWONI", "Kebabulo is calling"],
			"body": ["„Siema, tu Kebabulo! Na Świętokrzyskiej otworzyli DŻEMINI KEBAB, mięso kroi agent AI. Kup mi jednego i przywieź do vana, póki ciepły!”",
			"\"Hi, Kebabulo here! DŻEMINI KEBAB just opened on Świętokrzyska, an AI agent carves the meat. Get me one and bring it to my van while it's warm!\""],
			"face": "Kebabulo"}
	_offer()
	hud.ticker_out()
	if log_on:
		print("trend job: Dżemini call from Kebabulo: the van at %s, %.0f m by road" % [van["spot"], road])
	return true


## At the van: he bites ("Wjeżdżam w to."), the pay, and for good the MLASK on DŻEMINI (the save,
## the queue, the sticker). The COTAM message follows when the card closes.
func _arrive_dz() -> void:
	var warm := _clock <= ML_WARM
	var r := dz_pay(float(order["road"]), warm)
	dz_done = true
	wallet.keep[DZ_KEEP] = true
	pay_result(int(r["zl"]), int(r["respect"]), "trend")
	done += 1
	if crowds != null and crowds.has_method("dzemini_mlask"):
		crowds.dzemini_mlask()
	_place_sticker()
	var line := ["*mlask* … Wjeżdżam w to.", "*smack* … I'm going in."] if warm \
			else ["Letni, ale… *mlask* … wjeżdżam w to.", "Lukewarm, but… *smack* … I'm going in."]
	order["stage"] = "review"
	order["warm"] = warm
	stage = Stage.RESULT
	_t = 0.0
	hide_status()
	_beacon.waving = false
	_beacon.place(order["door_ring"], ARRIVE - 0.5, false, true)
	show_side_card(["KEBABULO · +%d zł" % int(r["zl"]), "Kebabulo · +%d zł" % int(r["zl"])],
			["„%s”\n+%d zł (napiwek %d zł), +%d szacunku" % [line[0], int(r["zl"]), int(r["tip"]), int(r["respect"])],
			"\"%s\"\n+%d zł (tip %d zł), +%d respect" % [line[1], int(r["zl"]), int(r["tip"]), int(r["respect"])]],
			PackedStringArray(["OK"]), RESULT_LIFE)
	print("trend job: Dżemini kebab to Kebabulo in %.0f s (%s): +%d zł (base %d, tip %d), +%d respect, MLASK on DŻEMINI for good" % [
			_clock, "warm" if warm else "cold", int(r["zl"]), int(r["base"]), int(r["tip"]), int(r["respect"])])


## The COTAM message from Kebabulo (the messenger parody's green card), then the job ends.
func _dz_tygram() -> void:
	order["stage"] = "tygram"
	_t = 0.0
	show_side_card(["COTAM · KEBABULO", "COTAM · Kebabulo"],
			["„DŻEMINI: MLASK! Naklejka już wisi na szybie. Jutro kolejka do Marszałkowskiej. Dzięki, kierowco!”",
			"\"DŻEMINI: SMACK! The sticker's on the window. Tomorrow the queue reaches Marszałkowska. Thanks, driver!\""],
			PackedStringArray(["OK"]), RESULT_LIFE, COTAM_COLOUR)
	print("trend job: COTAM from Kebabulo: DŻEMINI gets the MLASK")


## The MLASK sticker on DŻEMINI's wall beside its sign, once the shop's sector has placed it.
func _place_sticker() -> void:
	if _sticker != null or _world == null or storefronts == null or not storefronts.has_method("venue_wall"):
		return
	var w: Dictionary = storefronts.venue_wall(DZ_SITE)
	if w.is_empty():
		return
	var n: Vector3 = w["n"]
	var t: Vector3 = w["t"]
	_sticker = MeshInstance3D.new()
	_sticker.name = "DzeminiSticker"
	_sticker.mesh = sticker_mesh()
	_sticker.material_override = Models.material()
	_sticker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_sticker.visibility_range_end = 260.0
	_world.add_child(_sticker)
	var at: Vector3 = (w["p"] as Vector3) + Vector3.UP * maxf(float(w["up"]) - 0.9, 1.5) + t * 1.8 + n * 0.16
	_sticker.global_transform = Transform3D(Basis(t, Vector3.UP, n), at)
	if log_on:
		print("trend job: the MLASK sticker on DŻEMINI at %.1f, %.1f" % [at.x, at.z])


## The sticker: a yellow decal with a pink edge and "MLASK" in dark pixel letters (~200 triangles).
## Local frame: x along the wall, y up, +z out of it.
static func sticker_mesh() -> ArrayMesh:
	var st := Models._begin()
	var tw := PixelFont.width("MLASK") * STICKER_PX
	var w := tw + 0.24
	var h := PixelFont.ROWS * STICKER_PX + 0.12
	Models.box(st, Vector3(0, 0, 0.005), Vector3(w + 0.08, h + 0.08, 0.01), VAN_PINK)
	Models.box(st, Vector3(0, 0, 0.012), Vector3(w, h, 0.014), STICKER_YELLOW)
	PixelFont.add_quads(st, "MLASK", Vector3(-tw * 0.5, PixelFont.ROWS * STICKER_PX * 0.5, 0.02), Vector3.RIGHT, Vector3.DOWN,
			STICKER_PX, VAN_DARK, Models.FIXED)
	return st.commit()


func _is_cz() -> bool:
	return str(order.get("kind", "")) == "czwarty"


func _is_drop() -> bool:
	return str(order.get("kind", "")) == "drop"


func _drop_closed() -> bool:
	return not force_drop and life != null and not Crowds.pistacja_drop(life.hour_now(), life.weekday_now())


## The city clock can pass the cutoff with the offer still on screen.
func card_pressed(index: int) -> void:
	if phase == Phase.OFFER and index == 0 and _is_drop() and _drop_closed():
		close_offer("expired", "timer")
		withdraw()
		hud.toast(DROP_SOLD_OUT[0], DROP_SOLD_OUT[1])
		return
	super.card_pressed(index)


## A call or a request turned down (the old `_on_card`'s `else` branch): the kit takes the card down
## and ends; only the log line is kept here.
func _refused(timed_out: bool) -> void:
	if not timed_out and log_on and bool(order.get("call", false)):
		print("trend job: DESKA call declined (%s)" % order.get("stage", ""))


## A button on a card of the run (the old `_on_card` in RESULT).
func _card_pressed(index: int) -> void:
	var sub := str(order.get("stage", ""))
	if sub == "match":
		_match_answer(index)
	elif _is_ml() and sub == "review":
		_start_sticker()
	elif _is_dz() and sub == "review":
		_dz_tygram()
	elif sub == "done" and str(order.get("next", "")) != "":
		hand_off(str(order["next"]), index == 0)
	else:
		finish("failed" if bool(order.get("missed", false)) else "done")


## A card nobody pressed: a padel point is lost, the handoff is PÓŹNIEJ (never a chapter started by
## itself), anything else as its first button.
func _card_expired() -> void:
	var sub := str(order.get("stage", ""))
	if sub == "match":
		_match_answer(-1)
	elif sub == "done" and str(order.get("next", "")) != "":
		_card_pressed(1)
	else:
		_card_pressed(0)


## The autopilot's tap: the best shot on a padel point, the button of a review; a plain result and
## the COTAM wait out their life, as before the kit.
func _auto_button() -> int:
	var sub := str(order.get("stage", ""))
	if sub == "match":
		return int(RALLIES[int(order["rallies"][int(order["point"])])][1])
	if sub == "review":
		return 0
	return -1


## The request was taken (the old `_accept`); the kit has already set `_t` and taken the card down.
func _begin() -> void:
	_ran = true
	if _met:
		_met = false
		# Met in person at the gate (`padel_meet`): no drive, straight to the match.
		_clock = 0.0
		order["stage"] = "offer"
		order["flew"] = flying
		if log_on:
			print("trend job: DESKA met in person at the gate")
		_start_match()
		return
	if _is_kawa():
		_accept_kawa()
		return
	if bool(order.get("call", false)):
		_accept_call()
		return
	stage = Stage.PICKUP
	_hold = 0.0
	hud.hide_pill()
	hud.hide_challenge()
	_beacon.recolour(ML_COLOUR if _is_ml() or _is_dz() else (DROP_COLOUR if _is_drop() else (CZ_COLOUR if _is_cz() else COLOUR)))
	_beacon.waving = false
	_beacon.place(order["ring"], PICKUP - 0.5, true, false)
	if _is_ml_kebab():
		hud.toast("Mlask: kebab dla Kebabula u Kemala", "Smack: a kebab for Kebabulo at Kemal's")
	elif _is_ml():
		hud.toast("Mlask: na wynos dla Kebabula", "Smack: a takeaway for Kebabulo")
	elif _is_dz():
		hud.toast("Kebab dla Kebabula, Świętokrzyska", "A kebab for Kebabulo, Świętokrzyska")
	elif _is_drop():
		hud.toast("Limitka: stań w kolejce po pudełko", "Limited drop: join the queue for a box")
	elif _is_cz():
		hud.toast("Czwarty: jedź po gracza", "Fourth player: go and fetch them")
	else:
		hud.toast("Na czasie: odbiór przy kolejce", "On trend: pick up by the queue")
	if log_on:
		print("trend job: accepted")


func _accept_call() -> void:
	stage = Stage.DELIVER
	_clock = 0.0
	_t = 0.0
	hud.hide_pill()
	hud.hide_challenge()
	_beacon.recolour(CZ_COLOUR)
	_beacon.waving = true
	_beacon.place(order["door_ring"], ARRIVE - 0.5)
	hud.toast("Czwarty: na kort Deski, jedź albo leć", "Fourth player: to the DESKA court, drive or fly")
	if log_on:
		print("trend job: DESKA call accepted")


func _pickup_tick(dt: float) -> void:
	var d := _flat(car.global_position, order["ring"])
	var is_drop := _is_drop()
	if is_drop and _drop_closed():
		_fail(DROP_SOLD_OUT)
		return
	var hold_for := DROP_HOLD if is_drop else PICKUP_HOLD
	if d < PICKUP and car.vel.length() < PICKUP_SPEED and not flying:
		_hold += dt
		if _hold >= hold_for and _is_ml_kebab():
			_open_counter()
			return
		if _hold >= hold_for:
			stage = Stage.DELIVER
			_clock = 0.0
			_t = 0.0
			_beacon.waving = true
			_beacon.place(order["door_ring"], ARRIVE - 0.5)
			if _is_ml():
				hud.toast("Dla Kebabula! Wieź, póki ciepłe", "For Kebabulo! Bring it warm")
			elif _is_dz():
				hud.toast("Agent: „Kebab? Mogę napisać o nim wiersz.”", "Agent: \"A kebab? I can write it a poem.\"")
			elif _is_cz():
				hud.toast("Jest! Na kort, grają bez ciebie", "Got them! To the court, they've started")
			elif is_drop:
				hud.toast("Ostatnie pudełko! Zanim się roztopi", "The last box! Before it melts")
			else:
				hud.toast("Kolejka przepuszcza kuriera", "The queue lets the courier through")
			if log_on:
				print("trend job: picked up at slot %d, %.0f m by road to go" % [int(order["slot"]) + 1, order["road"]])
			return
	else:
		_hold = 0.0
	if is_drop:
		status("LIMITKA · KOLEJKA", "", "%d m" % roundi(d), ["Stań w kolejce", "Wait in the queue"], _hold / hold_for, DROP_COLOUR)
		return
	if _is_dz():
		status("DŻEMINI · ODBIÓR", "", "%d m" % roundi(d), ["Stań przy kolejce", "Stop by the queue"], _hold / PICKUP_HOLD, ML_COLOUR)
		return
	if _is_ml():
		var hint := ["Kebabulo: %s" % order["wish_words"][0], "Kebabulo: %s" % order["wish_words"][1]] if _is_ml_kebab() and d > 40.0 \
				else ["Stań przy kolejce", "Stop by the queue"]
		status("MLASK · %s" % order["word"], "", "%d m" % roundi(d), hint, _hold / PICKUP_HOLD, ML_COLOUR)
		return
	if _is_cz():
		status("CZWARTY · ODBIÓR", "", "%d m" % roundi(d), ["Stań pod drzwiami gracza", "Stop at the player's door"], _hold / PICKUP_HOLD, CZ_COLOUR)
		return
	status("NA CZASIE · ODBIÓR", "", "%d m" % roundi(d), ["Stań przy kolejce", "Stop by the queue"], _hold / PICKUP_HOLD, COLOUR)


func _deliver_tick(dt: float) -> void:
	if _is_kawa():
		_kawa_tick(dt)
		return
	_clock += dt
	var is_call := bool(order.get("call", false))
	var d := _flat(player_pos if is_call else car.global_position, order["door_ring"])
	if is_call and flying and d < DESKI_FLY_R and _low_and_slow():
		_arrive()
		return
	if d < ARRIVE and car.vel.length() < ARRIVE_SPEED and not flying:
		_arrive()
		return
	if _is_ml() or _is_dz():
		_ml_status(d)
		return
	var is_drop := _is_drop()
	var cz := _is_cz()
	var limit := DROP_LIMIT if is_drop else ((DESKI_LIMIT if is_call else CZ_LIMIT) if cz else LIMIT)
	var tint := DROP_COLOUR if is_drop else (CZ_COLOUR if cz else COLOUR)
	var left := limit - _clock
	var clk := ("%d:%02d" % [int(left) / 60, int(left) % 60]) if left > 0.0 else "+%d:%02d" % [int(-left) / 60, int(-left) % 60]
	if is_call and flying:
		var key := "flight_deska_go" if d >= DESKI_FLY_R else ("flight_deska_down" if _above_court() > DESKI_FLY_H else "flight_deska_stop")
		flight_status(QuestBook.words("flight_deska"), clk, "%d m" % roundi(d), QuestBook.words(key),
				clampf(_clock / limit, 0.0, 1.0), tint if left > 0.0 else FAIL_COLOUR)
		return
	var hint := (["Jedź lub leć do turkusowego światła", "Drive or fly to the teal beacon"] if is_call else ["Jedź do turkusowego światła", "Head for the teal beacon"] if cz else ["Jedź do zielonego światła", "Head for the green beacon"] if is_drop else ["Jedź do różowego światła", "Head for the pink beacon"]) if d > 40.0 else ["Stań pod drzwiami", "Stop at the door"]
	if left <= 0.0:
		hint = ["Spóźnione, ale dowieź", "Late, but deliver it"]
	status(("CZWARTY → %s" if cz else "LIMITKA → %s" if is_drop else "NA CZASIE → %s") % order["name"], clk, "%d m" % roundi(d), hint,
			clampf(_clock / limit, 0.0, 1.0), tint if left > 0.0 else FAIL_COLOUR)


## The helicopter is low over the DESKA gate and slow (a landing approach, not a fly-over).
func _low_and_slow() -> bool:
	var kmh := 0.0
	if vehicle.is_valid():
		var v: Array = vehicle.call()
		kmh = float(v[1])
	return _above_court() <= DESKI_FLY_H and kmh <= DESKI_FLY_KMH


func _above_court() -> float:
	var ground: float = map.terrain_height(player_pos.x, player_pos.z) if map != null else 0.0
	return player_pos.y - ground


func _ml_status(d: float) -> void:
	var sticker := str(order.get("stage", "")) == "sticker"
	var limit := ML_STICKER if sticker else ML_WARM
	var left := limit - _clock
	var clk := ("%d:%02d" % [int(left) / 60, int(left) % 60]) if left > 0.0 else "+%d:%02d" % [int(-left) / 60, int(-left) % 60]
	var hint := ["Stań przy drzwiach", "Stop at the door"] if sticker else ["Do vana Kebabula, póki ciepłe", "To Kebabulo's van while it's warm"]
	if left <= 0.0:
		hint = ["Spóźnione, ale dowieź", "Late, but deliver it"] if sticker else ["Stygnie… jedź dalej", "It's going cold… keep going"]
	status(("MLASK → %s" % order["word"]) if sticker else ("DŻEMINI → KEBABULO" if _is_dz() else "MLASK → KEBABULO"), clk, "%d m" % roundi(d), hint,
			clampf(_clock / limit, 0.0, 1.0), ML_COLOUR if left > 0.0 else FAIL_COLOUR)


func _arrive() -> void:
	if _is_dz():
		_arrive_dz()
		return
	if _is_ml():
		if str(order.get("stage", "")) == "sticker":
			_arrive_ml_sticker()
		elif _is_ml_kebab():
			_arrive_ml_kebab()
		else:
			_arrive_ml_review()
		return
	stage = Stage.RESULT
	_t = 0.0
	hide_status()
	_beacon.waving = false
	_beacon.place(order["door_ring"], ARRIVE - 0.5, false, true)
	if _is_drop():
		_arrive_drop()
		return
	if _is_cz():
		_arrive_cz()
		return
	var on_time := _clock <= LIMIT
	var r := pay(float(order["road"]), int(order["day"]), on_time)
	pay_result(int(r["zl"]), int(r["respect"]), "trend")
	done += 1
	var line := ["", ""]
	if bool(r["out"]):
		var l: Array = dialogue.line("viral", "late", true) if dialogue != null else []
		if not l.is_empty():
			line = [str(l[0]), str(l[1])]
	elif not on_time:
		line = ["Spóźnione. Trend poszedł dalej beze mnie.", "Late. The trend moved on without me."]
	else:
		line = ["Jeszcze ciepłe i jeszcze modne. Dziękuję!", "Still warm and still trendy. Thank you!"]
	var head := "NA CZASIE · +%d zł" % int(r["zl"])
	var body := "„%s” · %s\n+%d zł (napiwek %d zł), +%d szacunku" % [line[0], order["customer"], int(r["zl"]), int(r["tip"]), int(r["respect"])]
	var body_en := "\"%s\"\n+%d zł (tip %d zł), +%d respect" % [line[1], int(r["zl"]), int(r["tip"]), int(r["respect"])]
	show_side_card([head, "On trend · +%d zł" % int(r["zl"])], [body, body_en], PackedStringArray(["OK"]), RESULT_LIFE)
	print("trend job: delivered %s to %s in %.0f s (%s, trend day %d): +%d zł (base %d, tip %d), +%d respect%s" % [order["word"],
			order["name"], _clock, "on time" if on_time else "late", int(order["day"]), int(r["zl"]), int(r["base"]), int(r["tip"]),
			int(r["respect"]), ", \"to już niemodne\"" if bool(r["out"]) else ""])


func _arrive_cz() -> void:
	var call := bool(order.get("call", false))
	var on_time := _clock <= (DESKI_LIMIT if call else CZ_LIMIT)
	if call:
		# Late or not, the friends wait and the match is played (build 20 plan T2: a late arrival
		# got no match and Kuba went quiet for twenty minutes); late only costs the call's tip.
		order["flew"] = flying
		order["late"] = not on_time
		_start_match()
		return
	var r := cz_pay(float(order["road"]), on_time)
	pay_result(int(r["zl"]), int(r["respect"]), "trend")
	done += 1
	var line := ["Jesteśmy w czterech! Ściana nas nie zje.", "Four of us! The wall won't eat us."]
	if not on_time:
		line = ["Zagraliśmy w trzech. Piłka i tak wróciła.", "We played three-a-side. The ball came back anyway."]
		if call:
			line = ["Zagraliśmy w trzech, ale piłka i tak wróciła. Dzięki, że dojechałeś.", "We played three-a-side, the ball came back anyway. Thanks for coming."]
	var head := "CZWARTY · +%d zł" % int(r["zl"])
	var body := "„%s” · %s\n+%d zł (napiwek %d zł), +%d szacunku" % [line[0], order["customer"], int(r["zl"]), int(r["tip"]), int(r["respect"])]
	var body_en := "\"%s\"\n+%d zł (tip %d zł), +%d respect" % [line[1], int(r["zl"]), int(r["tip"]), int(r["respect"])]
	stage = Stage.RESULT
	_t = 0.0
	show_side_card([head, "Fourth player · +%d zł" % int(r["zl"])], [body, body_en], PackedStringArray(["OK"]), RESULT_LIFE)
	print("trend job: delivered %s (Czwarty) to %s in %.0f s (%s): +%d zł (base %d, tip %d), +%d respect" % [order["customer"], order["name"], _clock,
			"on time" if on_time else "late", int(r["zl"]), int(r["base"]), int(r["tip"]), int(r["respect"])])


## The DESKA call's rallies for `seed`: DESKI_POINTS distinct indices into RALLIES.
static func match_rallies(seed: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pool: Array = range(RALLIES.size())
	var out: Array = []
	while out.size() < DESKI_POINTS:
		out.append(pool.pop_at(rng.randi() % pool.size()))
	return out


## The match's pay on top of the call's (cz_pay on time): {zl, respect} for `won` points, landing
## by helicopter (`flew`) adds FLY_RESPECT.
static func match_pay(won: int, flew: bool) -> Dictionary:
	return {"zl": MATCH_ZL * won, "respect": MATCH_RESPECT * won + (FLY_RESPECT if flew else 0)}


## On time at DESKA: the match, one card per point, the three shots in a row on the centred card
## (the car stands still). Beside the car the card never showed on a 16:9 screen: three shots in a
## row were wider than the room there, stacked they were taller than the screen (Mac Autopilot,
## 2026-11-07).
func _start_match() -> void:
	stage = Stage.RESULT
	if enter_padel.is_valid():
		# The arcade match (F 2026-11-08): the court, two games, the crowd; `arcade_done` pays.
		order["stage"] = "arcade"
		_t = 0.0
		_hide_own_card()
		var kept: Variant = wallet.keep.get(_games_key()) if wallet != null else null
		var games: Array[int] = []
		if kept is Array and (kept as Array).size() >= 3:
			# Restore the match and the visit it already quoted, including when only its pay is owed.
			games = [int(kept[0]), int(kept[1])]
			order["seed"] = int(kept[2])
			if kept.size() >= 4 and kept[3] is Dictionary:
				var terms: Dictionary = kept[3]
				order["road"] = float(terms.get("road", order["road"]))
				order["late"] = bool(terms.get("late", order.get("late", false)))
				order["flew"] = bool(terms.get("flew", order.get("flew", false)))
			if log_on:
				print("trend job: DESKA arcade match resumes at games %d:%d" % games)
			if maxi(games[0], games[1]) >= 2:
				arcade_done(games[0], games[1], {})
				return
		var info := {"partner": str(order["customer"]), "rivals": ARCADE_RIVALS, "flew": bool(order.get("flew", false)),
				"seed": int(order.get("seed", done)), "hour": float(hour_now.call()) if hour_now.is_valid() else 12.0,
				"on_game": _padel_game, "indoor": _at_palety(), "story": not _at_palety() and _for_kuba()}
		# The result screen says what the match is worth, by the same sum `_end_match` banks.
		info["reward"] = func(us: int, them: int) -> Dictionary: return visit_pay(arcade_tier(us, them))
		var nid := handoff_id() if run_story == "padel" else ""
		if nid != "":
			info["next"] = QuestBook.StoryArc.chapter(nid).get("friend", ["", ""])
		if not games.is_empty():
			info["games"] = games
		enter_padel.call(info)
		if log_on:
			print("trend job: DESKA arcade match starts (%s)" % ("landed by helicopter" if bool(order["flew"]) else "by car"))
		return
	order["stage"] = "match"
	order["rallies"] = match_rallies(int(order.get("seed", done)))
	order["point"] = 0
	order["won"] = 0
	order["said"] = ""
	_ask_point()
	if log_on:
		print("trend job: DESKA match starts (%s)" % ("landed by helicopter" if bool(order["flew"]) else "by car"))


## The arcade match's end (padel_match.gd): games won by the pair and by the rivals. The pay's
## tier as the card match's points: 2:0 is 3, 2:1 is 2, 1:2 is 1, 0:2 (or given up) is 0.
static func arcade_tier(g_us: int, g_them: int) -> int:
	if g_us > g_them:
		return 3 if g_them == 0 else 2
	return 1 if g_us > 0 else 0


## Store the games, seed and visit terms after each game. Older saves have the first three values.
const PADEL_GAMES_KEY := "padel_games"


static func retire_padel_checkpoint(_intro: Dictionary, keep: Dictionary) -> void:
	keep.erase(PADEL_GAMES_KEY)


func _games_key() -> String:
	return "palety_games" if _at_palety() else PADEL_GAMES_KEY


## A decided match is an unpaid result, even if the journey back is cancelled.
func _decided_kept() -> bool:
	var kept: Variant = wallet.keep.get(_games_key()) if wallet != null else null
	return kept is Array and kept.size() >= 3 and maxi(int(kept[0]), int(kept[1])) >= 2


func _padel_game(g: Array) -> void:
	if wallet != null and phase == Phase.RUN and str(order.get("stage", "")) == "arcade":
		var terms := {"road": float(order["road"]), "late": bool(order.get("late", false)), "flew": bool(order.get("flew", false))}
		wallet.keep_set(_games_key(), [int(g[0]), int(g[1]), int(order.get("seed", done)), terms])


func _forget_games(save_now: bool) -> void:
	var key := _games_key()
	if wallet == null or not wallet.keep.has(key):
		return
	if save_now:
		wallet.keep_set(key, null)
	else:
		wallet.keep_unset(key)  # the settlement's own write takes it


func arcade_done(g_us: int, g_them: int, stats: Dictionary) -> void:
	if phase != Phase.RUN or stage != Stage.RESULT or str(order.get("stage", "")) != "arcade":
		return
	if bool(stats.get("cancelled", false)):
		# Back from the choice of court (or from practice) with no match begun: nothing is lost, the
		# games of an open match included.
		_keep_games = true
		_fail(_padel_words("broken" if bool(stats.get("broken", false)) else "back"), "quit")
		_keep_games = false
		return
	_forget_games(bool(stats.get("quit", false)))
	if bool(stats.get("quit", false)):
		# ✕ off the court before the end is never a loss (GDD §7, Astra critique #7): no pay, no
		# result, the chapter stays open for a manual callback.
		if log_on:
			print("trend job: DESKA arcade match left at games %d:%d, nothing paid" % [g_us, g_them])
		# Only Kuba's chapter waits in STORY; any other match is simply there next time.
		_fail(PADEL_LEFT if run_story == "padel" or dialogue == null else _padel_words("back"), "quit")
		return
	var tier := arcade_tier(g_us, g_them)
	order["won"] = tier
	# The 3D court may play to three games or to sets: it says the score it really had.
	order["score"] = stats.get("played", ["gemy %d:%d" % [g_us, g_them], "games %d-%d" % [g_us, g_them]])
	var sm := int(stats.get("smashes", 0))
	order["said"] = "Twoje uderzenia: %d, najdłuższa wymiana: %d." % [int(stats.get("your_hits", 0)), int(stats.get("longest", 0))]
	order["said_en"] = "Your hits: %d, longest rally: %d." % [int(stats.get("your_hits", 0)), int(stats.get("longest", 0))]
	if sm > 0:
		order["said"] += " Smecze: %d." % sm
		order["said_en"] += " Smashes: %d." % sm
	if log_on:
		print("trend job: DESKA arcade match over: games %d:%d, tier %d, %s" % [g_us, g_them, tier, stats])
	_end_match()


func _ask_point() -> void:
	_t = 0.0
	var i: int = order["point"]
	var rally: Array = RALLIES[int(order["rallies"][i])]
	var buttons := PackedStringArray()
	for shot: Array in SHOTS:
		buttons.append("%s|%s" % [shot[0], shot[1]])
	var said: String = order["said"]
	var said_en: String = order.get("said_en", "")
	var lead := ""
	var lead_en := ""
	if i == 0:
		lead = "Pani Basia z recepcji: „Parking dla helikopterów jest od strony Wisły.” " if bool(order["flew"]) else "%s podaje ci rakietę. " % order["customer"]
		lead_en = "Pani Basia from reception: \"The helicopter parking is on the river side.\" " if bool(order["flew"]) else "%s hands you a racket. " % order["customer"]
	elif said != "":
		lead = said + " "
		lead_en = said_en + " "
	show_card(["PADEL · PUNKT %d/%d · %d:%d" % [i + 1, DESKI_POINTS, int(order["won"]), i - int(order["won"])],
			"Padel · point %d/%d · %d-%d" % [i + 1, DESKI_POINTS, int(order["won"]), i - int(order["won"])]],
			[lead + str(rally[0][0]), lead_en + str(rally[0][1])], buttons, POINT_LIFE)


func _match_answer(index: int) -> void:
	var rally: Array = RALLIES[int(order["rallies"][int(order["point"])])]
	var won := index == int(rally[1])
	if won:
		order["won"] = int(order["won"]) + 1
	order["said"] = str(rally[2][0] if won else rally[3][0])
	order["said_en"] = str(rally[2][1] if won else rally[3][1])
	if index < 0:
		order["said"] = "Piłka przeleciała obok. Rywale nawet nie czekali."
		order["said_en"] = "The ball went by. The other pair didn't wait."
	if log_on:
		print("trend job: DESKA point %d: %s, %s" % [int(order["point"]) + 1, SHOTS[index][1] if index >= 0 else "none", "won" if won else "lost"])
	order["point"] = int(order["point"]) + 1
	if int(order["point"]) < DESKI_POINTS:
		_ask_point()
		return
	_end_match()


## What the whole visit pays for a match of this tier: the call's pay (on time) and the match's. The court's own
## result card shows this sum, the same one that is banked.
func visit_pay(won: int) -> Dictionary:
	var r := cz_pay(float(order["road"]), true)
	if bool(order.get("late", false)):
		r["zl"] = int(r["zl"]) - int(r["tip"])  # late: the friends waited, the tip is gone
		r["tip"] = 0
	var m := match_pay(won, bool(order["flew"]))
	r["points"] = int(m["zl"])
	r["zl"] = int(r["zl"]) + int(m["zl"])
	r["respect"] = int(r["respect"]) + int(m["respect"])
	return r


## The match's end: the visit's pay, the score on a card.
func _end_match() -> void:
	order["stage"] = "done"
	var won: int = order["won"]
	var flew := bool(order["flew"])
	result = Result.GOLD if won >= 2 else Result.SILVER  # Kuba's chapter: a won match is gold, a lost one silver
	var r := visit_pay(won)
	var zl := int(r["zl"])
	var respect := int(r["respect"])
	pay_and_bank(zl, respect, "trend")  # paid: the chapter's result now, one write (S1-1, A03)
	done += 1
	var score: Array = order.get("score", MATCH_SCORES[won])
	var line: Array = [["Przegraliśmy, ale zdjęcie na story wyszło świetnie.", "We lost, but the story photo came out great."],
			["Przegraliśmy po walce. %s z gipsem mówi, że to przez kort." % order["hurt"], "We lost after a fight. %s in plaster says it was the court." % order["hurt"]],
			["Wygrane w tie-breaku! %s stuka gipsem w ławkę." % order["hurt"], "Won in the tie-break! %s bangs the cast on the bench." % order["hurt"]],
			["Wygrane! Bluza klubowa twoja. Od poniedziałku grasz z nami na stałe.", "We won! The club hoodie is yours. From Monday you're our regular fourth."]][won]
	_t = 0.0
	var body := ["%s\n„%s” · %s\n+%d zł (napiwek %d zł, punkty %d zł), +%d szacunku" % [order["said"], line[0], order["customer"], zl, int(r["tip"]), int(r["points"]), respect],
			"%s\n\"%s\"\n+%d zł (tip %d zł, points %d zł), +%d respect" % [order["said_en"], line[1], zl, int(r["tip"]), int(r["points"]), respect]]
	# The story's handoff (build 20 plan T2, F's B20-37): won or lost, the chapter counts, and the card
	# says what comes next with one GRAJ that starts it (since 2026-12-10 Aga's chair race at 18:00).
	var nid := handoff_id() if run_story == "padel" else ""
	order["next"] = nid
	var buttons := PackedStringArray(["OK"])
	if nid != "":
		var offer := handoff_offer(nid)
		order["next"] = offer["id"]
		var nl: Array = offer["line"]
		body = ["%s\n%s" % [body[0], nl[0]], "%s\n%s" % [body[1], nl[1]]]
		buttons = offer["buttons"]
	show_card(["PADEL · %s · +%d zł" % [score[0], zl], "Padel · %s · +%d zł" % [score[1], zl]], body, buttons,
			HANDOFF_LIFE if nid != "" else RESULT_LIFE)
	print("trend job: DESKA match %d/%d (%s), %s: +%d zł (base %d, tip %d, points %d), +%d respect" % [won, DESKI_POINTS, score[1],
			"landed by helicopter" if flew else "by car", zl, int(r["base"]), int(r["tip"]), int(r["points"]), respect])


func _arrive_drop() -> void:
	var on_time := _clock <= DROP_LIMIT
	var r := drop_pay(float(order["road"]), on_time)
	pay_result(int(r["zl"]), int(r["respect"]), "trend")
	done += 1
	var line := ["Jeszcze zimne i jeszcze pistacjowe. Zdjęcie zrobione, dziękuję!", "Still cold and still pistachio. Photo taken, thank you!"]
	if not on_time:
		line = ["Roztopiło się. Wrzucę jako „vibe”.", "It melted. I'll post it as a \"vibe\"."]
	var head := "LIMITKA · +%d zł" % int(r["zl"])
	var body := "„%s” · %s\n+%d zł (napiwek %d zł), +%d szacunku" % [line[0], order["customer"], int(r["zl"]), int(r["tip"]), int(r["respect"])]
	var body_en := "\"%s\"\n+%d zł (tip %d zł), +%d respect" % [line[1], int(r["zl"]), int(r["tip"]), int(r["respect"])]
	stage = Stage.RESULT
	_t = 0.0
	hide_status()
	_beacon.waving = false
	_beacon.place(order["door_ring"], ARRIVE - 0.5, false, true)
	show_side_card([head, "Limited drop · +%d zł" % int(r["zl"])], [body, body_en], PackedStringArray(["OK"]), RESULT_LIFE)
	print("trend job: delivered the PISTACJA drop to %s in %.0f s (%s): +%d zł (base %d, tip %d), +%d respect" % [order["name"], _clock,
			"on time" if on_time else "late", int(r["zl"]), int(r["base"]), int(r["tip"]), int(r["respect"])])


## The ✕ drops a run on its way (not a card).
func _can_abort() -> bool:
	return stage == Stage.PICKUP or stage == Stage.DELIVER


func _quit_words() -> Array:
	return ["Anulowane", "Cancelled"]


## The run fails by itself (the drop sold out, the bike in the air) or the player left it (`how`
## "quit": the padel court left with the ✕): the words, then the end. The run ends as `how`, not
## "done" (Astra fix 1b): no chapter_done, no napkin line, the questline stays open.
## The toast for a padel visit that ended with no match begun (dialogue.json "padel_door").
func _padel_words(tag: String) -> Array:
	var l: Array = dialogue.line("padel_door", tag, true) if dialogue != null else []
	return [str(l[0]), str(l[1])] if not l.is_empty() else ["", ""]


func _fail(words: Array, how := "failed") -> void:
	result = Result.NONE  # The questline stays open for a manual callback.
	hud.toast(str(words[0]), str(words[1]))
	if log_on:
		print("trend job: %s (%s)" % [words[1], how])
	finish(how)


## Back to idle. After a run: the old `_release`. After a call or a request nobody took: nothing
## more (the old `_withdraw`), and `order` stays as it was.
func _ended() -> void:
	_close_counter()
	if _ran and not _keep_games and _is_cz() and (bool(order.get("call", false)) or _at_palety()) and not _decided_kept():
		_forget_games(true)
	stage = Stage.NONE
	_met = false
	if _is_cz() and bool(order.get("call", false)) and not _at_palety() and _padel_story() \
			and not StoryArc.presented(wallet.intro, "padel"):
		# A standalone DESKA offer keeps its original clock. A shown story invite stays manual.
		_deski_at = _played + randf_range(DESKI_AGAIN.x, DESKI_AGAIN.y)
		if log_on:
			print("trend job: DESKA call ended with padel still open, Kuba rings again in %.0f s" % (_deski_at - _played))
	if not _ran:
		return
	_ran = false
	_kawa_car_back()
	if _is_kawa() and wallet.keep.has(KAWA_OWED):
		wallet.keep_set(KAWA_OWED, null)
	_card_rest = _played + CARD_REST
	order = {}


# --- "Kawowy rajd": the coffee run on a ROWERILO bike (coffee_run.gd) ---------------------------

func _is_kawa() -> bool:
	return str(order.get("kind", "")) == "kawa"


## Zuzia calls: the coffee run's card (stage "dock": first to the ROWERILO dock by car).
func offer_kawa_call(force := false) -> bool:
	if phase == Phase.RUN:
		return false
	if not force and not _free():
		return false
	for i in CoffeeRun.STOPS.size():
		if CoffeeRun.stop_at(i, places) == Vector2.INF:
			if log_on:
				print("trend job: coffee run: stop %d has no position" % i)
			return false
	direct_offer.emit()
	var dock := _ring_at(CoffeeRun.DOCK)
	order = {"kind": "kawa", "call": true, "slot": -1, "word": "KAWA", "day": 0, "stage": "dock", "i": 0,
			"ring": dock, "door_ring": dock, "name": "ROWERILO", "customer": CoffeeRun.CALLER, "paid": 0, "road": 0.0,
			"prev": "hatch"}
	colour = CoffeeRun.COLOUR
	var txt := CoffeeRun.call_text()
	_asked = {"title": [str(txt[0]), "%s is calling" % CoffeeRun.CALLER], "body": [str(txt[1]), str(txt[2])],
			"face": CoffeeRun.CALLER}
	_offer()
	hud.ticker_out()
	if log_on:
		print("trend job: coffee run call from %s, dock %.0f m away" % [CoffeeRun.CALLER,
				Vector2(player_pos.x, player_pos.z).distance_to(CoffeeRun.DOCK)])
	return true


## The quest map's hooks (main.gd `_build_stories`, story_quests.gd). Zuzia phones from the list:
## never over another job.
func kawa_ring() -> bool:
	return not flying and idle() and offer_kawa_call(true)


## Zuzia met in person at the ROWERILO dock (she walks up, the player said WCHODZĘ): no call card,
## straight to the run (the car is already at the dock, so the bike comes next). False unless idle.
func kawa_meet() -> bool:
	if not idle() or not offer_kawa_call(true):
		return false
	card_pressed(0)
	return true


## True while the coffee run runs (quest focus).
func kawa_busy() -> bool:
	return _is_kawa() and busy()


## Idle: no job, no call, and not just after a run (the coffee run may start now).
func kawa_idle() -> bool:
	return idle() and _played >= _kawa_rest


# --- Padel at DESKA on the quest map (story_quests.gd, docs/design/quest-map.md) ---------------

## The questline's start spot: the club's gate on Zaruskiego.
const PADEL_NAME := ["Czwarty do padla", "Fourth for padel"]
const PADEL_HELLO := ["„Jesteś! Jedno z nas ma nogę w gipsie po pole dance, a kort opłacony do pełnej. Bierz rakietę, gramy do dwóch gemów?”",
		"\"You're here! One of us has a leg in plaster after pole dance and the court is paid till the hour. Grab a racket, first to two games?\""]
## The questline's colour on the maps: the padel ball's yellow-green (the call's teal is too near
## the boat race's blue there).
const PADEL_COLOUR := Color("#c6e83a")
const PADEL_CLOSED := ["„Korty już zamknięte. Pani Basia z recepcji poszła do domu. Wpadnij od ósmej”",
		"\"The courts are closed. Pani Basia from reception has gone home. Come by from eight\""]


## The court left with the ✕ before the match's end (`arcade_done`).
const PADEL_LEFT := ["Mecz przerwany. Kuba czeka pod HISTORIĄ.", "Match abandoned. Call Kuba from STORY."]
## Back from the court before any match (padel_door.gd's choice, or only practice), and a 3D court that
## did not load.


## DESKA calls wait for the ground.
func padel_ring() -> bool:
	return not flying and padel_play()


## Explicit PLAY has passed the story's world gate and can send the player straight to DESKA in flight.
func padel_play() -> bool:
	return idle() and offer_deski_call(true)


## Met in person at the gate (the friend walks up, the player said yes): no call, no drive,
## straight to the match. False unless idle. No phone either: it used to ring and hang up a call
## (Astra hunt A22: a buzz, and the caller director logged a call nobody answered).
func padel_meet() -> bool:
	if not idle():
		return false
	var gy: float = map.terrain_height(DESKI_GATE.x, DESKI_GATE.y)
	var dist := Vector2(player_pos.x, player_pos.z).distance_to(DESKI_GATE)
	var rng := RandomNumberGenerator.new()
	rng.seed = done * 7001 + 53 + roundi(_played)
	_deski_order("Kuba" if _for_kuba() else str(DESKI_CALLERS[rng.randi() % DESKI_CALLERS.size()]),
			str(DESKI_INJURED[rng.randi() % DESKI_INJURED.size()]), gy, dist, rng.randi())
	_met = true
	start()
	return true


## True while the DESKA call runs (quest focus): the drive or the match.
func padel_busy() -> bool:
	return busy() and _is_cz() and bool(order.get("call", false)) and not _at_palety()


# --- PALETY PADEL on the Błonia: the walk-in court (F 2026-12-11) ------------------------------

const PALETY_NAME := ["Padel pod plandeką", "Padel under canvas"]
const PALETY_HELLO := ["„Cześć! Mamy kort na Błoniach, a czwarty utknął na Wisłostradzie. Wchodzisz?”",
		"\"Hi! We've got a court on the Błonia and our fourth is stuck on the Wisłostrada. You in?\""]
const PALETY_CLOSED := ["„Hala zamknięta, lampy zgaszone. Gramy od siódmej rano do północy”",
		"\"The hall is shut, the lamps are off. We play from seven in the morning till midnight\""]


## The order is PALETY's (the covered court on the Błonia), not DESKA's.
func _at_palety() -> bool:
	return str(order.get("venue", "")) == "palety"


## PALETY PADEL's story for the stories owner (main.gd _build_stories adds it): a ring by the
## clubhouse on the Błonia (F 2026-12-11), walk in and play the same match on the covered court; no call.
func palety_story() -> Dictionary:
	return {"id": "palety", "pl": PALETY_NAME[0], "en": PALETY_NAME[1], "who": ["Magda", "Magda"],
			"blurb": ["Padel pod plandeką na Błoniach.", "Covered padel on the Błonia."],
			"hello": PALETY_HELLO, "closed": PALETY_CLOSED, "at": PALETY_GATE, "colour": PADEL_COLOUR,
			"hours": PALETY_HOURS, "days": [], "meet": palety_meet,
			"busy": palety_busy, "idle": padel_idle}


## Met in person at PALETY's ring: straight onto the covered court. False unless idle.
func palety_meet() -> bool:
	if not idle():
		return false
	var gy: float = map.terrain_height(PALETY_GATE.x, PALETY_GATE.y)
	var dist := Vector2(player_pos.x, player_pos.z).distance_to(PALETY_GATE)
	var rng := RandomNumberGenerator.new()
	rng.seed = done * 7001 + 97 + roundi(_played)
	_deski_order(str(DESKI_CALLERS[rng.randi() % DESKI_CALLERS.size()]), str(DESKI_INJURED[rng.randi() % DESKI_INJURED.size()]),
			gy, dist, rng.randi(), PALETY_GATE, "palety")
	_met = true
	start()
	return true


## True while a PALETY match runs.
func palety_busy() -> bool:
	return busy() and _is_cz() and _at_palety()


## Idle: no job and no call (the padel questline may start now).
func padel_idle() -> bool:
	return idle()


func _ring_at(at: Vector2) -> Vector3:
	return Vector3(at.x, map.terrain_height(at.x, at.y), at.y)


func _accept_kawa() -> void:
	stage = Stage.DELIVER
	_clock = 0.0
	_t = 0.0
	_hold = 0.0
	hud.hide_pill()
	hud.hide_challenge()
	_beacon.recolour(CoffeeRun.COLOUR)
	_beacon.waving = true
	_beacon.place(order["door_ring"], ARRIVE - 0.5)
	hud.toast("Po rower: ROWERILO, Elektrownia", "Get a bike: ROWERILO, Elektrownia")
	if log_on:
		print("trend job: coffee run accepted")


## The run: the dock (by car, no clock), the four cafés (on the bike, the clock on), the dock again.
func _kawa_tick(dt: float) -> void:
	var sub := str(order.get("stage", ""))
	var biking := sub == "stop" or sub == "return"
	if biking and flying:
		_fail(["Rower nie lata. Rajd przerwany.", "Bikes don't fly. The run is off."])
		return
	_kawa_glow_tick(dt)
	if sub == "stop":
		_clock += dt
		_line_t += dt
	_kawa_joke_t = maxf(0.0, _kawa_joke_t - dt)
	var d := _flat(car.global_position, order["door_ring"])
	var still: bool = d < ARRIVE and car.vel.length() < ARRIVE_SPEED and not flying
	if not still:
		_hold = 0.0
	elif _hold >= 0.0:
		_hold += dt
	var need := CoffeeRun.STAMP_HOLD if sub == "stop" else 0.5
	if still and _hold >= need:
		_hold = 0.0
		match sub:
			"dock":
				_kawa_take_bike()
			"stop":
				_kawa_stamp()
			"return":
				_kawa_finish()
		return
	_kawa_status(d)


func _kawa_status(d: float) -> void:
	var sub := str(order.get("stage", ""))
	if sub == "dock":
		var hint := ["Jedź do brązowego światła: stacja ROWERILO", "Head for the brown beacon: the ROWERILO dock"] if d > 40.0 \
				else ["Stań przy stacji, weź rower", "Stop by the dock, take a bike"]
		status("KAWOWY RAJD → ROWERILO", "", "%d m" % roundi(d), [hint[0], hint[1]], 0.0, CoffeeRun.COLOUR)
		return
	if sub == "return":
		var back: Array = _kawa_joke if _kawa_joke_t > 0.0 and not _kawa_joke.is_empty() \
				else ["Odstaw rower, auto czeka", "Return the bike, the car's waiting"]
		status("KAWOWY RAJD → ROWERILO", "", "%d m" % roundi(d), [str(back[0]), str(back[1])], 0.0, CoffeeRun.COLOUR)
		return
	var i := int(order["i"])
	var left := CoffeeRun.COFFEE_LIMIT - _clock
	var clk := ("%d:%02d" % [int(left) / 60, int(left) % 60]) if left > 0.0 else "+%d:%02d" % [int(-left) / 60, int(-left) % 60]
	var line: Array = CoffeeRun.RIDE_LINES[int(_line_t / CoffeeRun.LINE_EVERY) % CoffeeRun.RIDE_LINES.size()]
	if _kawa_joke_t > 0.0 and not _kawa_joke.is_empty():
		line = _kawa_joke
	elif d <= 40.0:
		line = ["Stań przy drzwiach po pieczątkę", "Stop at the door for the stamp"]
	elif left <= 0.0:
		line = ["Zuzia: „Moja kawa stygnie!”", "Zuzia: \"My coffee's going cold!\""]
	status("KAWA %s → %s" % [CoffeeRun.stamps(i), CoffeeRun.STOPS[i]["name"]], clk, "%d m" % roundi(d), [str(line[0]), str(line[1])],
			clampf(_clock / CoffeeRun.COFFEE_LIMIT, 0.0, 1.0), CoffeeRun.COLOUR if left > 0.0 else FAIL_COLOUR)


## At the dock: the car stays (a still copy), the player rides on (car.gd model "bike").
func _kawa_take_bike() -> void:
	order["prev"] = car.model
	if _parked != null:
		_parked.queue_free()
	_parked = car.parked_copy()
	_world.add_child(_parked)
	_parked.global_transform = car.global_transform
	car.set_model("bike")
	car.reset_motion()
	_kawa_next(0)
	_clock = 0.0
	_line_t = 0.0
	_kawa_joke_t = 0.0
	hud.toast("Rower z ROWERILO! Zuzia czeka w KROPCE.", "Got a bike! Zuzia's waiting at KROPKA.")
	if log_on:
		print("trend job: coffee run: on the bike at the dock")


func _kawa_next(i: int) -> void:
	order["stage"] = "stop"
	order["i"] = i
	order["name"] = CoffeeRun.STOPS[i]["name"]
	order["door_ring"] = _ring_at(CoffeeRun.stop_at(i, places))
	_beacon.waving = true
	_beacon.place(order["door_ring"], ARRIVE - 0.5)


## A stamp: pay the coffee (or Zuzia does), then the next café or, after the fourth, back to the dock.
func _kawa_stamp() -> void:
	var i := int(order["i"])
	var st: Dictionary = CoffeeRun.STOPS[i]
	var price := int(st["price"])
	var paid := int(order["paid"]) + price
	var refusal: String = wallet.commit_shop(price, func() -> void: wallet.keep_progress(KAWA_OWED, paid))
	if refusal == "failed":
		_hold = -1.0  # retry on a fresh stop, without writing continuously while parked
		return
	var own := refusal == ""
	if own:
		order["paid"] = paid
	var line: Array = st["line"]
	# The stamp and the bill in the toast; the café's joke on the status line after it, for
	# CoffeeRun.JOKE_HOLD s, where it stays put while the player rides on (F 2026-11-08).
	hud.toast("%d/%d %s · %s" % [i + 1, CoffeeRun.STOPS.size(), st["name"],
			("-%d zł" % price) if own else "na koszt Zuzi"],
			"%d/%d %s · %s" % [i + 1, CoffeeRun.STOPS.size(), st["name"],
			("-%d zł" % price) if own else "Zuzia's treat"])
	_kawa_joke = line
	_kawa_joke_t = CoffeeRun.JOKE_HOLD
	if log_on:
		print("trend job: coffee run: stamp %d at %s after %.0f s (%s)" % [i + 1, st["name"], _clock, "paid %d zł" % price if own else "Zuzia paid"])
	if i + 1 < CoffeeRun.STOPS.size():
		_kawa_next(i + 1)
		return
	order["on_time"] = _clock <= CoffeeRun.COFFEE_LIMIT
	order["time"] = _clock
	order["stage"] = "return"
	order["name"] = "ROWERILO"
	order["door_ring"] = _ring_at(CoffeeRun.DOCK)
	_beacon.place(order["door_ring"], ARRIVE - 0.5)


## Back at the dock: the car again, Zuzia's BLIK and the card.
func _kawa_finish() -> void:
	_kawa_car_back()
	var on_time := bool(order.get("on_time", false))
	var r := CoffeeRun.pay(int(order["paid"]), on_time)
	wallet.keep_unset(KAWA_OWED)
	pay_result(int(r["zl"]), int(r["respect"]), "trend")
	done += 1
	stage = Stage.RESULT
	_t = 0.0
	hide_status()
	_beacon.waving = false
	_beacon.place(order["door_ring"], ARRIVE - 0.5, false, true)
	var line := ["Pełny paszport! Dziesiąta kawa gratis… w dni robocze 6:00-6:05.", "Full passport! Tenth coffee free… weekdays 6:00-6:05."]
	if not on_time:
		line = ["Twoja kawa wystygła, to ją wypiłam. Oddaję połowę.", "Your coffee went cold, so I drank it. Here's half back."]
	var head := "KAWOWY RAJD · +%d zł" % int(r["zl"])
	var body := "„%s” · %s\nPASZPORT KAWOWY %s w %d:%02d\n+%d zł BLIKiem (zwrot %d zł), +%d szacunku" % [line[0], CoffeeRun.CALLER,
			CoffeeRun.stamps(CoffeeRun.STOPS.size()), int(order["time"]) / 60, int(order["time"]) % 60, int(r["zl"]), int(r["back"]), int(r["respect"])]
	var body_en := "\"%s\"\nCOFFEE PASSPORT in %d:%02d\n+%d zł by BLIK (%d zł back), +%d respect" % [line[1], int(order["time"]) / 60,
			int(order["time"]) % 60, int(r["zl"]), int(r["back"]), int(r["respect"])]
	show_side_card([head, "Coffee run · +%d zł" % int(r["zl"])], [body, body_en], PackedStringArray(["OK"]), RESULT_LIFE)
	print("trend job: coffee run done in %.0f s (%s): paid %d zł for coffee, +%d zł back, +%d respect" % [float(order["time"]),
			"on time" if on_time else "late", int(order["paid"]), int(r["zl"]), int(r["respect"])])


## Off the bike and into the car (the run ended, failed or was cancelled); the still copy goes.
func _kawa_car_back() -> void:
	if _is_kawa():
		_kawa_rest = _played + CoffeeRun.REST
	if car != null and car.model == "bike":
		car.set_model(str(order.get("prev", "hatch")))
	if _parked != null:
		_parked.queue_free()
		_parked = null
	if _kawa_glow != null:
		_kawa_glow.queue_free()
		_kawa_glow = null
	_kawa_glow_i = -1


## The storefronts.gd venue id of coffee stop `i` (Glon is the notebook place's own sign).
static func kawa_venue(i: int) -> String:
	var st: Dictionary = CoffeeRun.STOPS[i]
	return str(st["place"]) if str(st["place"]) != "" else "kawa_" + str(st["id"])


## The café the player rides to glows: a warm additive panel over its glazing, pulsing, once its
## sector has put the front on the wall (+1 draw call while the run is on). None on the way back.
func _kawa_glow_tick(dt: float) -> void:
	var sub := str(order.get("stage", ""))
	var i := int(order.get("i", -1)) if sub == "stop" else -1
	if i != _kawa_glow_i:
		if _kawa_glow != null:
			_kawa_glow.queue_free()
			_kawa_glow = null
		_kawa_glow_i = -1
		if i < 0 or _world == null or storefronts == null or not storefronts.has_method("venue_wall"):
			return
		var w: Dictionary = storefronts.venue_wall(kawa_venue(i))
		if w.is_empty():
			return  # not placed yet (its sector loads as the bike comes near): try again next frame
		_kawa_glow_i = i
		_kawa_glow = MeshInstance3D.new()
		_kawa_glow.name = "KawaGlow"
		var q := QuadMesh.new()
		q.size = Vector2(5.4, 2.5)
		_kawa_glow.mesh = q
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.albedo_color = Color(CoffeeRun.COLOUR.lightened(0.35), 0.5)
		_kawa_glow.material_override = m
		_kawa_glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_world.add_child(_kawa_glow)
		var n: Vector3 = w["n"]
		var t: Vector3 = w["t"]
		_kawa_glow.global_transform = Transform3D(Basis(t, Vector3.UP, n), (w["p"] as Vector3) + Vector3.UP * 1.45 + n * 0.16)
		if log_on:
			print("trend job: coffee run: %s glows (front %s)" % [kawa_venue(i), "yes" if bool(w.get("front", false)) else "no"])
	if _kawa_glow != null:
		_kawa_glow_t += dt
		var m: StandardMaterial3D = _kawa_glow.material_override
		m.albedo_color.a = 0.35 + 0.3 * (0.5 + 0.5 * sin(_kawa_glow_t * 4.0))


# --- helpers ----------------------------------------------------------------------------------

static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
