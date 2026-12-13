extends RefCounted
## Loop 3h slice 3 (docs/DEMO.md 6.3 "Rival ladder", "Progression"): the rival ladder. Six rungs in
## order of stake, then the final race "Trzy mosty" (rivals.gd races them; this script only keeps
## the order, the gating and the record, so check_ladder.gd tests it without the map).
##
## - A rung is **open** when the rung before it is beaten AND the respect is at least its
##   threshold (`RUNGS[i].respect`; the first needs neither). A beaten rung stays open (beaten
##   rivals are re-raced as before, the stake paid again). The final (`FINAL`, index 6) needs the
##   sixth rung beaten and FINAL_RESPECT.
## - A rung's first race win gives +100 respect (WIN_GAIN; a rematch +20), so the thresholds (0, 100, 220, 340, 480, 640, 850; the main line
##   retune of 2026-10-31, docs/design/main-line.md: about 250 respect from side quests in all, the
##   final within the first hour; it was 0/100/250/400/600/850/1100, ~500) pull the
##   jobs, the districts and the Syrenki in between the rungs.
## - **Pace**: each rung's rival races at its own speed (`pace`: the traffic driver's
##   speed_factor, `accel`: its accel_factor), rising up the ladder from Janusz's 1.25 to Mike's
##   1.5 (the races were a flat 1.45 before loop 3h).
## - **Racing: difficulty from skill** (docs/design/race-ai.md 6, 2026-11-10; F 2026-11-09: "she
##   was still going very slow, and like the mob, not behave like real racer and competitive").
##   In a race the rival drives in traffic.gd's racer mode, not at `pace` × the speed limit. Every
##   rival has the player's own car (its top speed); what differs is how much of it the rival
##   uses, and that is fixed for the race: `share` of the road's racing speed on a straight
##   (traffic.gd RACE_CLASS_TOP under the car's top), `race_accel` m/s² off the line and out of a
##   corner, `brake` m/s² into one (a low number brakes early), `lat` m/s² sideways through it.
##   `lat` is the pull the racer's own line asks of the car (race_line.gd, step 4a, 2026-11-12:
##   the turn of every 8 m of the line it drives; the player's car holds 19 m/s², race_bench.gd
##   PLAYER_GRIP). Before the line a corner's speed came from the lane graph's own curve, the
##   same number was worth about twice the pull and nothing held a bend in the middle of a
##   street (77 m/s² measured on Książęca); the numbers were set again with the line so that
##   each rival keeps its time.
##   Janusz is steady and slow in the corners, Słoik quick on the straights and lost once a race
##   (his wrong turn is in his time), Mike uses nearly all of the car, and the six run from about
##   100 s to 72 s over the bench's 1.75 km (tools/race_bench.sh; its Skill ladder mark holds the
##   order of the times, not of any one number). Nothing here reads the player's speed or place:
##   the rubber band that did (`band`, `aim`: a rival's speed as a mix of its own and the
##   player's) made Janusz crawl at 0.3 of her pace in front of a waiting player, and is gone.
##   What is left of "closeness" is race_session.gd `effort_of`: a rival far in front eases to
##   EFFORT_EASE of its own pace, one behind pushes a little, by the time gap alone. `pace` stays
##   as the cruise-time liveliness and the old tests' order.
## - **Racing: the streets it takes** (docs/design/race-ai.md 5, 2026-11-10; the friend's point 5:
##   "Janusz z Paszatem could be surprisingly competitive because she knows the city extremely well").
##   A rival plans its way by the seconds each street costs it (race_planner.gd), and two numbers
##   say what it counts: `knows`, the share of the town's traffic it reckons with (Janusz and
##   Zbyszek the taxi driver all of it; Słoik none, he plans as if the roads were empty), and
##   `caution`, how much more a one-lane one-way street with no way past a slow car costs it in
##   traffic (Janusz goes round, Seba goes in). On clear roads neither changes anything.
## - **Janusz's gentle day** (FIRST_RACER, `gentle`): the guided first race, and every race
##   against her until the player has beaten her once. The easiest drive in the game, but a real
##   one: she holds her own pace whatever the player does (parked question 1 in docs/QUESTIONS.md:
##   a player who stops loses and races her again). On her rung's own numbers she drives only
##   once she has been beaten: the rematches.
## - **An easier rematch** (`ease_of`, parked question 2): a rival the player has just lost to
##   drives EASE_STEP slower for each loss in a row, EASE_MAX at most, and a win puts it back. It
##   changes between races, never during one (`lost_streak`, the save's [keep]).
## - **Human rivals** (F, 2026-11-05: "not competitive, very slow, only by roads, never cut me off"):
##   each has a personality: `cuts` the share of the city's shortcuts it knows (race_cuts.gd: Słoik
##   none, he follows his satnav; Zbyszek all of them), `yards` the share of the race links through
##   yards, car parks and alleys it knows and `narrow` the narrowest of them it dares (m; racer AI
##   step 5: Janusz knows every yard and takes the wide ones only, Słoik none, Seba and Mike the
##   narrow ones too), `hops` the share of the wrong-way hops along small one-way streets it
##   takes when they are empty (step 5b: Seba and Mike only), `mistake` the chance of running wide out
##   of a corner near the player (Janusz, Bartek; more when it pushes), `wrong` wrong turns a race
##   (Słoik), `block` the chance of moving across the player's line when chased (Seba most),
##   `phone` a one-second brake for a call (Mike).
## - **Told apart by how they drive** (racer AI step 6a, docs/design/race-ai.md 6.1): `dare`, how
##   much clear oncoming road a pass over the centre line needs (× traffic.gd PASS_MARGIN, and
##   over 1 the oncoming car's metres count that many times: Janusz takes wide gaps only, Seba
##   narrow ones, and nobody a pass that cannot be made); `indicate`, the seconds before a turn, a pass or a
##   yard its indicator comes on (race_signals.gd: Janusz early, Mike late with his hands full,
##   Seba never); `flash`, the seconds it sits behind a slower car before it flashes its
##   headlights (0: never; Seba at once); `home`, the districts (data/districts.json ids) where it
##   knows every shortcut and yard it dares, whatever its `cuts` and `yards` (Janusz's Powiśle and
##   Śródmieście, Bartek's riverside, Seba's Praga, Mike's office towers in Wola).
## - **The Six** (first hour step 5, F 2026-11-15; the spec "First hour for the beta", section 4):
##   with ANY_ORDER (`any_order`, on) the ladder's order and its respect gates are gone. All six
##   rivals are open from the first minute and beaten in any order; each shows its difficulty
##   (`pips`: Janusz 1 to Mike 6, RUNGS' order); the final opens once all six are beaten
##   (`beaten_count`), respect stays a score. `next_rung` is the easiest rival not beaten yet (the
##   main line's pointer). Each rival cruises a home area (`den`, `DEN_RADIUS`; rivals.gd brings it
##   back there unseen) so the player learns where to look. `any_order` off gives the old ladder
##   (check_ladder.gd still tests it).
## - **The record** is the wallet's `ladder` (rung id -> the day it was first beaten, yyyymmdd;
##   the save's [ladder] section, wallet.gd). The final's win is `ladder["trzy_mosty"]`
##   (`final_won`), for the end card of the next slice.

const Lang := preload("res://scripts/lang.gd")
const PullCurve := preload("res://scripts/pull_curve.gd")

## The rungs: id (the save's key), the rival's name as rivals.gd RIVALS has it, the short name for
## the locked prompt, the stake (zł, as RIVALS), the respect it needs, and the race pace.
const RUNGS := [
	{"id": "halina", "rival": "Janusz z Paszatem", "short": "JANUSZ", "stake": 60, "respect": 0, "pace": 1.25, "accel": 1.5,
		"share": 0.775, "race_accel": 9.8, "brake": 7.0, "lat": 11.8, "knows": 1.0, "caution": 0.8,
		"cuts": 0.3, "yards": 1.0, "narrow": 3.5, "hops": 0.0, "mistake": 0.2, "wrong": 0, "block": 0.0, "phone": false,
		"dare": 2.5, "indicate": 3.0, "flash": 0.0, "home": ["powisle", "srodmiescie", "trakt"],
		"den": Vector2(-950, 150), "den_pl": "Śródmieście", "den_en": "the City Centre"},
	{"id": "sloik", "rival": "Słoik z Radomia", "short": "SŁOIK", "stake": 90, "respect": 100, "pace": 1.3, "accel": 1.55,
		"share": 0.92, "race_accel": 11.2, "brake": 10.0, "lat": 13.5, "knows": 0.0, "caution": 0.5,
		"cuts": 0.0, "yards": 0.0, "narrow": 4.5, "hops": 0.0, "mistake": 0.12, "wrong": 1, "block": 0.0, "phone": false,
		"dare": 1.5, "indicate": 1.0, "flash": 0.0, "home": [],
		"den": Vector2(-1380, 560), "den_pl": "Dworzec Centralny", "den_en": "the Central Station"},
	{"id": "bartek", "rival": "Bulwar Bartek", "short": "BARTEK", "stake": 120, "respect": 220, "pace": 1.35, "accel": 1.6,
		"share": 0.86, "race_accel": 12.0, "brake": 12.0, "lat": 14.8, "knows": 0.5, "caution": 0.3,
		"cuts": 0.4, "yards": 0.3, "narrow": 3.0, "hops": 0.0, "mistake": 0.2, "wrong": 0, "block": 0.3, "phone": false,
		"dare": 1.0, "indicate": 1.6, "flash": 3.0, "home": ["powisle"],
		"den": Vector2(450, -650), "den_pl": "bulwary", "den_en": "the boulevards"},
	{"id": "seba", "rival": "Seba z Pragi", "short": "SEBA", "stake": 150, "respect": 340, "pace": 1.4, "accel": 1.65,
		"share": 0.89, "race_accel": 12.8, "brake": 13.0, "lat": 16.3, "knows": 0.7, "caution": 0.0,
		"cuts": 0.6, "yards": 0.6, "narrow": 2.8, "hops": 1.0, "mistake": 0.08, "wrong": 0, "block": 0.9, "phone": false,
		"dare": 0.5, "indicate": 0.0, "flash": 0.8, "home": ["praga"],
		"den": Vector2(1450, -1450), "den_pl": "Praga", "den_en": "Praga"},
	{"id": "zbyszek", "rival": "Taksiarz Zbyszek", "short": "ZBYSZEK", "stake": 200, "respect": 480, "pace": 1.45, "accel": 1.7,
		"share": 0.94, "race_accel": 13.0, "brake": 12.5, "lat": 16.3, "knows": 1.0, "caution": 0.2,
		"cuts": 1.0, "yards": 1.0, "narrow": 3.0, "hops": 0.0, "mistake": 0.03, "wrong": 0, "block": 0.4, "phone": false,
		"dare": 1.3, "indicate": 2.2, "flash": 2.5, "home": [],
		"den": Vector2(-650, -1650), "den_pl": "Stare Miasto", "den_en": "the Old Town"},
	{"id": "mike", "rival": "Mordor Mike", "short": "MIKE", "stake": 300, "respect": 640, "pace": 1.5, "accel": 1.75,
		"share": 1.0, "race_accel": 13.5, "brake": 13.0, "lat": 16.5, "knows": 0.4, "caution": 0.1,
		"cuts": 0.5, "yards": 0.5, "narrow": 2.8, "hops": 1.0, "mistake": 0.05, "wrong": 0, "block": 0.3, "phone": true,
		"dare": 0.7, "indicate": 0.7, "flash": 1.2, "home": ["wola"],
		"den": Vector2(-2550, 320), "den_pl": "Wola", "den_en": "Wola"},
]
## The final race: index RUNGS.size() (6) everywhere a rung index is asked for.
const FINAL := 6
const FINAL_ID := "trzy_mosty"
const FINAL_RESPECT := 850
## The final's pay: złoty and respect (the first win and every rematch alike).
const FINAL_ZL := 500
const FINAL_GAIN := 250
## Race respect (the designer pass, 2026-11-01, docs/design/pay-tables.md): a rung's first win
## gives WIN_GAIN, a rematch of a beaten rival (or a race the ladder doesn't count) REMATCH_GAIN, so
## re-racing Janusz (+100 in about four minutes) is no shortcut past the gates; the stake is paid
## every time. The final's rematches give REMATCH_GAIN too.
const WIN_GAIN := 100
const REMATCH_GAIN := 20
## Seba's pace in the final (a long race: the same as Zbyszek's, a bit under Mike's).
const FINAL_PACE := 1.45
const FINAL_ACCEL := 1.7
## Seba's racing in the final (`racer`): his own late brakes and grip with nearly Mike's
## straights, every shortcut, always blocking.
const FINAL_RACER := {"share": 0.98, "race_accel": 13.0, "brake": 12.5, "lat": 16.0, "knows": 1.0, "caution": 0.0,
		"cuts": 1.0, "yards": 1.0, "narrow": 2.8, "hops": 1.0, "mistake": 0.05, "wrong": 0, "block": 1.0, "phone": false,
		"dare": 0.5, "indicate": 0.0, "flash": 0.8, "home": []}
## Racing outside the ladder: a middling driver (between Bartek and Seba).
const DEFAULT_RACER := {"share": 0.82, "race_accel": 10.5, "brake": 9.0, "lat": 12.5, "knows": 0.6, "caution": 0.3,
		"cuts": 0.5, "yards": 0.5, "narrow": 3.0, "hops": 0.0, "mistake": 0.1, "wrong": 0, "block": 0.3, "phone": false,
		"dare": 1.0, "indicate": 1.5, "flash": 2.0, "home": []}
## Janusz on a gentle day: the guided first race (rivals.gd `call_first`) and every race against
## her until she has been beaten once (`gentle`). Since F's playtest of build 11 (2026-11-16: "too easy
## to beat") it is only a hair under her rung (share 0.76 against 0.78, about 91 s against 88 s on the
## bench course; it was 0.65 / 7.0 / 4.0 / 9.5, 108 s): a first race is a real race. The same day the
## whole ladder from Janusz to Zbyszek was retuned (docs/design/race-ai.md 6): Mike already uses the
## car's whole top speed, so the rest were brought up to him, each 3 to 6 % quicker than the one below.
## Its `catch` (race_session.gd CATCH_*, F 2026-11-19): the guided first race chases a player who
## pulls away. F's playtest of 2026-11-22 ("Janusz's race I did easily"): her gentle day now drives
## her rung's own numbers (share, off the line, brakes, grip) and the whole catch-up (CATCH_MAX,
## it was 1.55); what is still gentle is that she counts all of the town's traffic and goes round
## every narrow one-way (`caution` 1.0 against 0.8).
const FIRST_RACER := {"catch": 1.6, "share": 0.775, "race_accel": 9.8, "brake": 7.0, "lat": 11.8, "knows": 1.0, "caution": 1.0,
		"cuts": 0.3, "yards": 1.0, "narrow": 3.5, "hops": 0.0, "mistake": 0.2, "wrong": 0, "block": 0.0, "phone": false,
		"dare": 2.5, "indicate": 3.0, "flash": 0.0, "home": ["powisle", "srodmiescie", "trakt"]}
## Kebabulo in his Porsza, the race back from the Palm to Kemal's (tajny_klient.gd; F's playtest
## 2026-12-03: "too slow, waits at the roundabout for other cars, takes the turns properly; he
## should drive like a racer"). It was Janusz's gentle day without a single shortcut: 23 m/s on the
## straights, every queue at a red stood out to its end (18 s at Rondo Czterdziestolatka in Low
## traffic, 50 s at Rondo Dmowskiego in Busy). Now an influencer who races: Seba's straights,
## brakes and grip (`share` 0.89 of the race's class top), every shortcut and yard down to 3 m,
## he plans with all of the town's traffic and fears no narrow street (`caution` 0), bold over the
## centre line (`dare`), no indicators, flashes at once. His nerve (`knot`, `cross_wait`; traffic.gd
## `race_knot`, `race_cross_wait`: 30 s and 6 s for everyone else): stuck in a queue he slips
## through it after KEBABULO_KNOT s, and a car standing across his way he waits for
## KEBABULO_CROSS_WAIT s. No wrong-way hops (F allowed those for Seba and Mike only), no phone; he
## defends a little (`block`) and never rams. His catch-up is the guided race's (`catch`): a clean
## drive still wins (tools/race_bench.sh's Kebabulo races, game/tools/check_kebabulo_race.gd).
const KEBABULO_KNOT := 3.0
const KEBABULO_CROSS_WAIT := 1.5
const KEBABULO_RACER := {"catch": 1.6, "share": 0.89, "race_accel": 12.8, "brake": 13.0, "lat": 16.3, "knows": 1.0, "caution": 0.0,
		"cuts": 1.0, "yards": 1.0, "narrow": 3.0, "hops": 0.0, "mistake": 0.08, "wrong": 0, "block": 0.3, "phone": false,
		"dare": 0.6, "indicate": 0.0, "flash": 1.0, "home": ["srodmiescie"],
		"knot": KEBABULO_KNOT, "cross_wait": KEBABULO_CROSS_WAIT}
## His pace off the racing line (traffic.gd speed_factor, accel_factor): Seba's.
const KEBABULO_PACE := Vector2(1.4, 1.65)
## Racer AI step 6b (street_meet.gd, the race from Plac Defilad to meet 2): the night club's eight
## racers, in the order of street_meet.gd `_racers` (the six cars of the ring, then Darek „Bawarka",
## then Lena „Bokiem"), slowest first. Locals: every shortcut and yard down to 3 m (`cuts`, `yards`,
## `narrow`), most of the town's traffic counted, little caution; no wrong-way hops (F allowed them
## for Seba and Mike only), no wrong turns, no phone; they defend (`block`) and never ram. Skill is
## a spread: the ring about Seba's level (the brief asked from about Bartek's up; the fit's 10 to
## 14 % spread put the slowest there: at Bartek's numbers it is 21 % behind Lena), Darek near
## Zbyszek, Lena the best, near Mike. Nobody over the player's car (the racer's top is the player's own). Fitted on
## the race bench (tools/race_bench.sh, its `pack` races, step 6b part 1b): the median of the eight
## alone on clear roads within 3 % of the old pack's time over the course (top x1.03 of the car,
## full share, no plan), the field about 10 to 14 % from Lena to the slowest, each 1 to 4 % from
## the next; the Pack order mark holds the order. Alone from a standing start: 153.5, 151.2,
## 149.7, 147.6, 145.8, 143.7, 140.5 (Darek), 135.2 s (Lena); median 146.7 s, the old pack
## 145.1 s (+1.1 %), the spread 13.6 %.
const CLUB := [
	# The ring's six: a hatchback on a budget, the estate, the hot hatch, two coupes, the saloon.
	{"share": 0.86, "race_accel": 10.5, "brake": 9.0, "lat": 14.4, "knows": 0.8, "caution": 0.2,
		"cuts": 1.0, "yards": 1.0, "narrow": 3.0, "hops": 0.0, "mistake": 0.15, "wrong": 0, "block": 0.2, "phone": false,
		"dare": 1.6, "indicate": 2.0, "flash": 0.0, "home": []},
	{"share": 0.867, "race_accel": 11.0, "brake": 9.5, "lat": 14.5, "knows": 0.8, "caution": 0.2,
		"cuts": 1.0, "yards": 1.0, "narrow": 3.0, "hops": 0.0, "mistake": 0.12, "wrong": 0, "block": 0.3, "phone": false,
		"dare": 1.2, "indicate": 1.2, "flash": 2.0, "home": []},
	{"share": 0.875, "race_accel": 11.0, "brake": 10.0, "lat": 14.7, "knows": 0.8, "caution": 0.2,
		"cuts": 1.0, "yards": 1.0, "narrow": 3.0, "hops": 0.0, "mistake": 0.1, "wrong": 0, "block": 0.4, "phone": false,
		"dare": 0.8, "indicate": 0.0, "flash": 1.0, "home": []},
	{"share": 0.884, "race_accel": 11.5, "brake": 11.0, "lat": 14.9, "knows": 0.8, "caution": 0.2,
		"cuts": 1.0, "yards": 1.0, "narrow": 3.0, "hops": 0.0, "mistake": 0.1, "wrong": 0, "block": 0.25, "phone": false,
		"dare": 1.4, "indicate": 2.5, "flash": 0.0, "home": []},
	{"share": 0.893, "race_accel": 12.0, "brake": 12.0, "lat": 15.0, "knows": 0.8, "caution": 0.2,
		"cuts": 1.0, "yards": 1.0, "narrow": 3.0, "hops": 0.0, "mistake": 0.08, "wrong": 0, "block": 0.35, "phone": false,
		"dare": 1.0, "indicate": 1.0, "flash": 1.5, "home": []},
	{"share": 0.907, "race_accel": 12.0, "brake": 12.5, "lat": 15.2, "knows": 0.8, "caution": 0.2,
		"cuts": 1.0, "yards": 1.0, "narrow": 3.0, "hops": 0.0, "mistake": 0.08, "wrong": 0, "block": 0.3, "phone": false,
		"dare": 0.7, "indicate": 0.6, "flash": 0.8, "home": []},
	# Darek „Bawarka": the club's host, near Zbyszek's level, indicates like a gentleman.
	{"share": 0.93, "race_accel": 12.5, "brake": 12.0, "lat": 15.5, "knows": 0.8, "caution": 0.2,
		"cuts": 1.0, "yards": 1.0, "narrow": 3.0, "hops": 0.0, "mistake": 0.06, "wrong": 0, "block": 0.3, "phone": false,
		"dare": 1.1, "indicate": 1.8, "flash": 2.0, "home": []},
	# Lena „Bokiem": the best of them, near Mike; late on the brakes, never on the indicator.
	{"share": 0.98, "race_accel": 13.0, "brake": 12.5, "lat": 16.0, "knows": 0.8, "caution": 0.2,
		"cuts": 1.0, "yards": 1.0, "narrow": 3.0, "hops": 0.0, "mistake": 0.05, "wrong": 0, "block": 0.4, "phone": false,
		"dare": 0.6, "indicate": 0.0, "flash": 0.5, "home": []},
]
## Racer AI step 6b part 2 (police.gd, police/chase_route.gd): a police chaser on the racers'
## driver. `share` 1.0 of the chase's own top (police.gd `chase_top`, 0.8 of the player's car, held
## by the Driver's `v_cap`); a patrol car keeps to the roads (no cuts, yards or hops, no wrong
## turns), makes no mistakes, never blocks, has no phone; careful (`caution`, `dare`). `lat`,
## `race_accel` and `brake` are fitted on the race bench (its `chase` races, old against new) so
## that a chaser closes on the player and an escape takes as long as with the old chase driver
## (CHASE_RACE_ACCEL 6, CHASE_LAT 6.5, no plan, no line). The lights' keys are unused (a chaser
## has its light bar). Fitted (clear roads, three courses, 1 and 2 chasers): the average player's
## gap at 20 and 30 s within 2 m of the old driver's for the first chaser, the fast player's escape
## within 4 % (avenue 13.9 / 13.4 s, Powiśle 28.0 / 27.3 s, the yard 14.5 / 15.0 s); the line made
## it quicker through corners at the starting 10 / 9 / 12.5, so its pull and brakes came down. Its
## sideways pull is 10 to 15 m/s² where the old one's measured 27 to 42 (corners "as they are").
const POLICE := {"share": 1.0, "race_accel": 7.0, "brake": 6.0, "lat": 12.0, "knows": 0.6, "caution": 0.5,
		"cuts": 0.0, "yards": 0.0, "narrow": 4.5, "hops": 0.0, "mistake": 0.0, "wrong": 0, "block": 0.0, "phone": false,
		"dare": 1.5, "indicate": 0.0, "flash": 0.0, "home": []}
## Racer AI step 6b part 3 (crazy_drivers.gd, crazy_route.gd; docs/design/crazy-drivers.md): the
## crazy drivers on the racers' driver, by `crazy` - 1: the Szkoda Oktawia taxi, the Szprynter
## courier, the Pasatini. They know the town (`cuts`, `yards` rising to the Pasatini's all of them,
## `narrow` 3 m), the Pasatini dares a short wrong-way hop now and then (`hops`), the taxi has a
## fare on the phone; `mistake` and `block` are traffic.gd CRAZY_MISTAKE and CRAZY_BLOCK, little
## `caution`, bold over the centre line (`dare` under 1: a narrow gap will do). Their top is
## traffic.gd CRAZY_TOP and their cap over the road's limit CRAZY_OVER (the Driver's, after the
## plan's speed). The lights' keys are unused (no race lights: town cars to the eye). `share`,
## `race_accel`, `brake` and `lat` are fitted on the race bench (its `crazy` races, old against new)
## so that on clear roads a crazy driver gets about town as fast as the old one (no plan, corners
## as they are) and cuts in near the player as often. `own_pull`: they keep the old racer pull (town
## cars that never race the player; RaceSession.arm_racer puts every other racer on pull_curve.gd).
const CRAZY := [
	{"share": 1.0, "race_accel": 3.2, "brake": 5.6, "lat": 10.0, "knows": 0.8, "caution": 0.1,
		"cuts": 0.6, "yards": 0.5, "narrow": 3.0, "hops": 0.0, "mistake": 0.0, "wrong": 0, "block": 0.5, "phone": true,
		"dare": 0.6, "indicate": 0.0, "flash": 0.0, "home": [], "own_pull": true},
	{"share": 1.0, "race_accel": 3.0, "brake": 5.6, "lat": 9.0, "knows": 0.8, "caution": 0.1,
		"cuts": 0.8, "yards": 0.8, "narrow": 3.0, "hops": 0.0, "mistake": 0.0, "wrong": 0, "block": 0.5, "phone": false,
		"dare": 0.6, "indicate": 0.0, "flash": 0.0, "home": [], "own_pull": true},
	{"share": 1.0, "race_accel": 4.0, "brake": 5.6, "lat": 12.0, "knows": 0.8, "caution": 0.0,
		"cuts": 1.0, "yards": 1.0, "narrow": 3.0, "hops": 0.3, "mistake": 0.15, "wrong": 0, "block": 0.75, "phone": false,
		"dare": 0.5, "indicate": 0.0, "flash": 0.0, "home": [], "own_pull": true},
]
## The club's cruise pace before the race (traffic.gd speed_factor, accel_factor; as the pack
## always drove away from a raid) and in it (Ladder.pace's meaning; racer mode drives by `CLUB`).
const CLUB_PACE := Vector2(1.4, 1.6)
## An easier rematch: each race lost in a row to a rival makes it this much slower the next time
## (the straights and the corners), up to EASE_MAX; the streak's key in the save's [keep].
const EASE_STEP := 0.05
const EASE_MAX := 0.15
const LOST_KEY := "race_lost_"
## The player's choice of rivals (settings.gd `rivals`, Settings → GRA → Rywale; docs/design/
## race-difficulty.md): EASIER, NORMAL (the default), HARDER. Fixed for a race, read at its start.
## EASIER is an ease of its own on top of the rematch's (LEVEL_EASE, the sum at most EASE_TOP) and
## no catch-up (`at_level`: catch 1.0, so a slower rival does not sit on the player's tail).
## HARDER is the racer's clean day, not more speed: half the mistakes, HARD_LIFT more pull off the
## line and braking up to the ladder's best (HARD_ACCEL_TOP, HARD_BRAKE_TOP), so the order of the six
## and the car's limits hold (the share and the corner grip are never raised).
const EASIER := 0
const NORMAL := 1
const HARDER := 2
const LEVEL_EASE := [0.12, 0.0, 0.0]
const EASE_TOP := 0.2
const HARD_MISTAKE := 0.5
const HARD_LIFT := 1.1
const HARD_ACCEL_TOP := 13.5
const HARD_BRAKE_TOP := 13.0
## No racer, eased, holds less corner pull than this (m/s², town traffic's own, traffic.gd), unless
## its own is less.
const LAT_MIN := 7.0
## No racer, eased or not, holds less than this share of the road's racing speed on a straight:
## times the least effort (race_session.gd EFFORT_EASE) it stays over half the road's speed, the race
## bench's crawl line (race_bench.gd CRAWL_SHARE; check_ladder.gd holds the three together).
const SHARE_MIN := 0.58
## The pace of a race outside the ladder (no wallet, an unknown rival): the old flat one.
const DEFAULT_PACE := 1.45
const DEFAULT_ACCEL := 1.7

## The Six (F 2026-11-15): every rival open from the start, beaten in any order, the final after
## all six; false: the old ladder (each rung after the one before and its respect).
const ANY_ORDER := true
## A rival's home area: it is brought back there (unseen) once it cruises further than this from
## its `den` (m).
const DEN_RADIUS := 550.0

## wallet.gd (its `ladder` and `respect`); null: nothing is beaten, respect 0.
var wallet: Node
## ANY_ORDER for this ladder (a check turns it off to test the old gates).
var any_order := ANY_ORDER


## Rung `i`'s difficulty, 1 (Janusz z Paszatem) to 6 (Mordor Mike): RUNGS' order is the skill's.
static func pips(i: int) -> int:
	return clampi(i, 0, RUNGS.size() - 1) + 1


## The pips as text, one dot per step ("•••" for Bartek): the HUD font has • (not ● or ★).
static func pip_text(i: int) -> String:
	return "•".repeat(pips(i))


## Rung `i`'s home area: [map point (x, z), its name in Polish, in English].
static func den(i: int) -> Array:
	var r: Dictionary = RUNGS[clampi(i, 0, RUNGS.size() - 1)]
	return [r["den"], str(r["den_pl"]), str(r["den_en"])]


## The rung of rival `name` (RIVALS' name), or -1.
static func rung_of(name: String) -> int:
	for i in RUNGS.size():
		if RUNGS[i]["rival"] == name:
			return i
	return -1


## The respect rung `i` needs (FINAL: FINAL_RESPECT).
static func threshold(i: int) -> int:
	return FINAL_RESPECT if i == FINAL else int(RUNGS[i]["respect"])


## The respect a won race on rung `i` gives: WIN_GAIN (FINAL_GAIN for the final) when `first` (the
## rung's first win, or a race outside the ladder), REMATCH_GAIN for a rematch.
static func race_gain(i: int, first: bool) -> int:
	if not first:
		return REMATCH_GAIN
	return FINAL_GAIN if i == FINAL else WIN_GAIN


## The save's key of rung `i`.
static func id_of(i: int) -> String:
	return FINAL_ID if i == FINAL else str(RUNGS[i]["id"])


## The racer stats of rung `i` (FINAL: the final's; -1: the default): the skill (share,
## race_accel, brake, lat), the streets it takes (knows, caution) and the personality
## (2026-11-05): cuts, mistake, wrong, block, phone.
static func racer(i: int) -> Dictionary:
	if i == FINAL:
		return FINAL_RACER
	if i < 0 or i >= RUNGS.size():
		return DEFAULT_RACER
	var r: Dictionary = RUNGS[i]
	var out := {}
	for k in DEFAULT_RACER:
		out[k] = r[k]
	return out


## The racer stats of the club's racer `i` (CLUB; street_meet.gd's `_racers` order), with
## DEFAULT_RACER's keys as `racer` gives them.
static func club(i: int) -> Dictionary:
	var r: Dictionary = CLUB[clampi(i, 0, CLUB.size() - 1)]
	var out := {}
	for k in DEFAULT_RACER:
		out[k] = r[k]
	return out


## How much slower a rival drives after `losses` races lost to it in a row (0 .. EASE_MAX).
static func ease_of(losses: int) -> float:
	return minf(maxi(losses, 0) * EASE_STEP, EASE_MAX)


## Racer stats `stats` eased by `ease` (`ease_of`, `race_ease`): that much slower on the straights
## and through the corners (a corner's speed goes with the root of the grip), not under SHARE_MIN
## and LAT_MIN. The pull and the braking stay.
static func eased(stats: Dictionary, ease: float) -> Dictionary:
	if ease <= 0.0:
		return stats
	var out := stats.duplicate()
	out["share"] = maxf(float(stats["share"]) * (1.0 - ease), minf(float(stats["share"]), SHARE_MIN))
	out["lat"] = maxf(float(stats["lat"]) * (1.0 - ease) * (1.0 - ease), minf(float(stats["lat"]), LAT_MIN))
	return out


## The player's rivals level from settings.gd (null or a bad value: NORMAL).
static func level_of(settings: Variant) -> int:
	if settings == null:
		return NORMAL
	return clampi(int(settings.get("rivals")), EASIER, HARDER)


## A race's ease: the rematch's (`ease_of(losses)`) and the level's, at most EASE_TOP. In the
## guided first race (`first`) the level does not count (the tutorial is the same for everyone).
static func race_ease(level: int, losses: int, first := false) -> float:
	var own := 0.0 if first else float(LEVEL_EASE[clampi(level, EASIER, HARDER)])
	return minf(ease_of(losses) + own, EASE_TOP)


## Racer profile `profile` (before easing) at the player's level: EASIER without catch-up, HARDER its
## clean day (see EASIER above). `gentle` (Janusz's gentle day, ladder.gd FIRST_RACER) and `first`
## (the guided first race) never take HARDER; `first` takes no level at all.
static func at_level(profile: Dictionary, level: int, gentle := false, first := false) -> Dictionary:
	if first or level == NORMAL or (level == HARDER and gentle):
		return profile
	var out := profile.duplicate()
	if level == EASIER:
		out["catch"] = 1.0
		return out
	out["mistake"] = float(profile.get("mistake", 0.0)) * HARD_MISTAKE
	out["race_accel"] = maxf(float(profile["race_accel"]), minf(float(profile["race_accel"]) * HARD_LIFT, HARD_ACCEL_TOP))
	out["brake"] = maxf(float(profile["brake"]), minf(float(profile["brake"]) * HARD_LIFT, HARD_BRAKE_TOP))
	return out


## R1 race classes (F 2026-11-23: "if you buy a fast car racing mustn't get boring; some races you
## win with the starter car, some only once it is tuned"; docs/design/garage-and-cars.md 0a). A car's
## class (0 D .. 4 S) comes from one number, its Moc (`power`: the top speed and the pull over the
## starter car's, engine included); every race has its own class and its rivals race at that class's
## top (CLASS_TOP m/s, times their `share`), not at the player's. A car above the race's class meets
## rivals one class up (`rival_class`) and is paid less (`over_pay`); a car below it races as it is.
const CLASS_NAMES := ["D", "C", "B", "A", "S"]
const CLASS_EDGES := [1.05, 1.13, 1.22, 1.34]
const CLASS_TOP := [30.0, 32.5, 35.0, 37.5, 40.0]
## The rungs' classes (RUNGS order) and the final's: the first two are the starter car's races.
const RUNG_CLASS := [0, 0, 1, 1, 2, 3]
const FINAL_CLASS := 3
## The pack race at the meet climbs a class a night (the first night D), up to A.
const CLUB_CLASS_MAX := 3


## A car's Moc: its top speed and pull as multiples of the starter car's (car.gd top_mult and
## accel_mult: the model's and the engine's), the pull worth 0.15 of the top.
static func power(top_x: float, pull_x: float) -> float:
	return top_x + 0.15 * (pull_x - 1.0)


## The class (0 D .. 4 S) of a car with these multiples (see CLASS_EDGES).
static func car_class(top_x: float, pull_x: float) -> int:
	var p := power(top_x, pull_x)
	var c := 0
	for edge: float in CLASS_EDGES:
		if p >= edge - 0.0001:
			c += 1
	return c


## The class of rung `i`'s race (FINAL the final's); -1 for a race outside the ladder (its rivals
## race at the player's class).
static func race_class(i: int) -> int:
	if i == FINAL:
		return FINAL_CLASS
	if i < 0 or i >= RUNG_CLASS.size():
		return -1
	return int(RUNG_CLASS[i])


## The class the rivals bring: the race's, one up when the player's car is above it; the player's
## own in a race with no class (-1).
static func rival_class(race: int, player: int) -> int:
	if race < 0:
		return clampi(player, 0, CLASS_TOP.size() - 1)
	return clampi(player, race, mini(race + 1, CLASS_TOP.size() - 1))


## The rivals' top speed (m/s) in a race of class `race` against a car of class `player`.
static func class_top(race: int, player: int) -> float:
	# The classes' cars on the shared speed curve (pull_curve.gd: every top × TOP since 2026-12-13).
	return float(CLASS_TOP[rival_class(race, player)]) * PullCurve.TOP


## The pay's share for a car `player` above a race of class `race`: a third less a class over, down
## to a third (whole at or below the race's class or in a race with no class).
static func over_pay(race: int, player: int) -> float:
	if race < 0 or player <= race:
		return 1.0
	return maxf(1.0 / 3.0, 1.0 - float(player - race) / 3.0)


## The pack race's class on meet night `night` (1 the first).
static func club_class(night: int) -> int:
	return clampi(night - 1, 0, CLUB_CLASS_MAX)


## [speed_factor, accel_factor] for rung `i` (FINAL: the final's; -1: the default).
static func pace(i: int) -> Vector2:
	if i == FINAL:
		return Vector2(FINAL_PACE, FINAL_ACCEL)
	if i < 0 or i >= RUNGS.size():
		return Vector2(DEFAULT_PACE, DEFAULT_ACCEL)
	return Vector2(float(RUNGS[i]["pace"]), float(RUNGS[i]["accel"]))


func respect() -> int:
	return int(wallet.respect) if wallet != null else 0


func beaten(i: int) -> bool:
	return wallet != null and i >= 0 and i <= FINAL and wallet.ladder.has(id_of(i))


func final_won() -> bool:
	return beaten(FINAL)


## Rung `i`'s rival drives its gentle day (FIRST_RACER): Janusz z Paszatem, the first rung, until the
## player has beaten her once. So a new player who loses the guided first race meets the same
## gentle driver again (and an easier one, `ease_of`), never a faster one.
func gentle(i: int) -> bool:
	return i == 0 and not beaten(0)


## The races lost in a row to rung `i` (FINAL: the final), for the easier rematch (`ease_of`).
func lost_streak(i: int) -> int:
	if wallet == null or i < 0 or i > FINAL:
		return 0
	return int(wallet.keep.get(LOST_KEY + id_of(i), 0))


## A race against rung `i` was driven to its end: a loss adds to the streak, a win ends it.
func note_result(i: int, won: bool) -> void:
	if wallet == null or i < 0 or i > FINAL:
		return
	var key := LOST_KEY + id_of(i)
	if won:
		if not wallet.keep.has(key):
			return
		wallet.keep.erase(key)
	else:
		wallet.keep[key] = lost_streak(i) + 1
	wallet.save()


## How many of the six are beaten (the final not counted).
func beaten_count() -> int:
	var n := 0
	for i in RUNGS.size():
		if beaten(i):
			n += 1
	return n


## Rung `i` (0..FINAL) can be raced now. Any order: the six always, the final after all six.
func is_open(i: int) -> bool:
	if i < 0 or i > FINAL:
		return false
	if beaten(i):
		return true
	if any_order:
		return i < FINAL or beaten_count() == RUNGS.size()
	if i > 0 and not beaten(i - 1):
		return false
	return respect() >= threshold(i)


## What rung `i` is waiting for, [Polish, English] ("NAJPIERW JANUSZ" / "beat Janusz z Paszatem first",
## "SZACUNEK 220" / "respect 220"), or ["", ""] when it is open.
func missing(i: int) -> PackedStringArray:
	if is_open(i):
		return PackedStringArray(["", ""])
	if any_order:
		var n := beaten_count()
		return PackedStringArray(["POKONAJ WSZYSTKICH SZEŚCIU · %d/6" % n, "beat all six first · %d/6" % n])
	if i > 0 and not beaten(i - 1):
		return PackedStringArray(["NAJPIERW %s" % RUNGS[i - 1]["short"], "beat %s first" % RUNGS[i - 1]["rival"]])
	return PackedStringArray(["SZACUNEK %d" % threshold(i), "respect %d" % threshold(i)])


## The first rung not beaten yet (FINAL when only the final is left; FINAL + 1 when it is won).
## Any order: the easiest rival not beaten yet.
func next_rung() -> int:
	for i in FINAL + 1:
		if not beaten(i):
			return i
	return FINAL + 1


## How many rungs are open, the final included (it only grows: respect and wins never go away).
func open_count() -> int:
	var n := 0
	for i in FINAL + 1:
		if is_open(i):
			n += 1
	return n


## Marks rung `i` beaten on day `date` (yyyymmdd) and saves; true the first time. A locked rung
## (a race started by --race=N) is not counted: the ladder keeps its order.
func win(i: int, date := 1) -> bool:
	if wallet == null or i < 0 or i > FINAL or beaten(i) or not is_open(i):
		return false
	wallet.ladder[id_of(i)] = maxi(1, date)
	wallet.save()
	return true


## --ladder=N: the first N rungs beaten (N = 7: the final too), the respect raised to open the
## next one, in memory (use with --nosave).
func preset(n: int, date := 1) -> void:
	if wallet == null:
		return
	wallet.ladder.clear()
	for i in clampi(n, 0, FINAL + 1):
		wallet.ladder[id_of(i)] = maxi(1, date)
	var need := threshold(mini(n, FINAL))
	if wallet.respect < need:
		wallet.respect = need


## The card's title, [Polish, English]: "RYWALE 2/6" / "RIVALS 2/6" (any order), else the ladder's.
func title() -> Array:
	if any_order:
		var n := beaten_count()
		return ["RYWALE %d/6" % n, "RIVALS %d/6" % n]
	return ["DRABINKA", "RIVAL LADDER"]


## First hour step 4 (the map's one list): the six rivals as chips for the Rivals section, each
## {"rung", "short" (JANUSZ...), "state" ("won", "open", "locked"), "pips" ("•••")}, in the rungs'
## order. "open" can be called out (rivals.gd `call_out`); the old ladder's next rung reads "open"
## once its respect is there.
func chips() -> Array:
	var out: Array = []
	for i in RUNGS.size():
		var state := "won" if beaten(i) else ("open" if is_open(i) else "locked")
		out.append({"rung": i, "short": str(RUNGS[i]["short"]), "state": state, "pips": pip_text(i) if any_order else ""})
	return out


## The final waits for the night only: open, not won (the map's list offers the night then).
func final_waits_night() -> bool:
	return is_open(FINAL) and not final_won()


## The ladder as rows for the full map's card: [text, state] where state is "won", "next" or
## "locked" (`night`: it is night now, for the final's "w nocy · at night").
func rows(night: bool) -> Array:
	var out: Array = []
	var nxt := next_rung()
	for i in RUNGS.size():
		var r: Dictionary = RUNGS[i]
		var text := "%s · %d zł" % [r["rival"], r["stake"]]
		if beaten(i):
			out.append(["★ " + text, "won"])
		elif any_order:
			var d := den(i)
			out.append(["%s %s · %s · %s" % [pip_text(i), r["rival"], Lang.pick(d[1], d[2]), "%d zł" % r["stake"]], "open"])
		elif i == nxt:
			out.append(["→ %s · %s" % [text, Lang.pick("otwarty", "open") if is_open(i) else "%s %d" % [Lang.pick("szacunek", "respect"), threshold(i)]], "next"])
		else:
			out.append(["· " + text, "locked"])
	var fin := Lang.pick("Finał · Trzy mosty · %d zł", "Final · Three Bridges · %d zł") % FINAL_ZL
	if final_won():
		out.append(["★ " + fin, "won"])
	elif any_order and not is_open(FINAL):
		out.append(["· %s · %s" % [fin, Lang.pick("po sześciu wygranych", "after all six")], "locked"])
	elif nxt == FINAL:
		if not is_open(FINAL):
			out.append(["→ %s · %s %d" % [fin, Lang.pick("szacunek", "respect"), FINAL_RESPECT], "next"])
		elif night:
			out.append(["→ %s · Rondo Daszyńskiego" % fin, "next"])
		else:
			out.append(["→ %s · %s" % [fin, Lang.pick("w nocy", "at night")], "next"])
	else:
		out.append(["· " + fin + " · " + Lang.pick("w nocy", "at night"), "locked"])
	return out
