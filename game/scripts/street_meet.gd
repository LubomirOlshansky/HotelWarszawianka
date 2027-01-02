extends "res://scripts/activity.gd"
## Nocny spot (F's ask 2026-11-06, docs/design/night-meet.md): the WARSAW NIGHT RACING CLUB.
##
## **The call.** At night (NIGHT_HOURS, the game clock) with nothing else on, Darek „Bawarka"
## (his car: the Bawarka 3.2, a parody of a Bavarian saloon) rings: the club meets tonight on Plac
## Teatralny. ODBIERZ / ODRZUĆ, then JADĘ! / NIE DZIŚ.
##
## **Meet 1, Plac Teatralny** (MEETS[0], the square in front of Teatr Wielki; the whole night moved to
## the left bank in build 23, F 2026-12-21). Six tuned cars parked in a
## ring with neon under them, Darek's Bawarka, a ring of people with their phones out, and in the
## middle Lena „Bokiem" spinning donuts in her Porszę 912 (a parody of a Stuttgart coupe): tyre
## smoke and a circle of black marks. The club talks as you drive in. Stop in the gap to cue the raid.
##
## **Raid 1.** Sirens: police.gd `raid` sends RAID_CARS patrol cars in from the roads round the
## plaza with a chase at koguty 2 on the player. The crowd runs, every car scatters (a glide off the
## plaza to the road, then racer mode away). Escape it (or let it end: the end of the shift, a
## caution: the night goes on either way). A car that stands through the raid is not pulled over
## (police.gd RAID_LEFT): the race starts with its pedals free.
##
## **The pin and the race.** A COTAM message: the next meet, by Śródmieście station
## (MEETS[1]). The way goes through a gate on Plac Bankowy (GATE), down Marszałkowska to Aleje
## (FINISH). Every racer heads there too, from wherever it fled: first there gets the most
## (PLACE_PAY by place). The status shows the place live. The racers who get there park in the
## new ring.
##
## **Meet 2 and raid 2.** The club talks on the way from the finish to the second ring. The next pin leads to
## the Chałubińskiego flyover past Centralna (STRIP: 440 m of straight deck, two lanes, no junction).
##
## **The drag.** On night one an exhibition pair launches as you approach. Drive slowly onto the
## start marker or use START DRAG (the context button) to stage next to Tadek's tinted Nisan
## Skajlajner (a parody of a Japanese GT). The tree (TREE_*) counts three ambers to green. Moving
## before green is FALSTART. Four shifts through five gears, with a burst for PERFECT, plain pull
## for GOOD and reduced pull for early or late shifts. The box rescues a missed shift after
## AUTO_SHIFT s. From night two the strip loans one single-use bottle. Tadek uses the same car
## with the timing in TADEK for the current night. On the line and in the run the car holds the strip's line and any gas is full gas
## (hold_car): a drag is the launch and the shifts, not the steering (PT-33: the point-to-steer
## stick's aim and a part push lost 1.4 s against the sums). 402 m. A win: RESPECT, the club card (wallet.keep `wnrc_member`), the best time; a loss:
## REWANŻ.
##
## **F's pass, 2026-11-08** ("the car mission is lame"): the second meet moved to clear paving
## north-east of the stadium (the old one had two fences through the ring) and Lena and Darek
## drift a tandem there; the first meet talks 9 s, not 15; a raid drives CORDON patrol cars in
## across the plaza to box you in (the road chasers still come); the racers show on the minimap
## and race at about your own pace with every shortcut; the drag has a start gate over the line
## (stop on it to stage), a big 3-2-1-START! count, and a rev counter (DragTacho) you shift on
## yourself. Then, as in the CSR-style drag games: on the line the gas only revs the engine (keep the
## needle in the blue launch zone at green: a perfect launch; over it wheelspin, under it a bog;
## no false start by gas any more). During the drag the radio ticker,
## info notes and flavour toasts wait (hud.set_hush) and the bubbles are cleared.
##
## **On the activity kit** (activity.gd, tech-debt TD-1): the kit holds the ringing phone, the offer
## card and its life, the result card (with its life), the status line, the arrow's target (one
## `_beacon`, moved from ring to ring), the ✕, "am I busy" and the end. This script keeps the
## meets, the raids, the race, the drag, Darek's own call clock (`call_in`, counted in `_tick`; the
## kit's phase is IDLE meanwhile) and the run's stages (Stage: TO_MEET, MEET, RAID, RACE, MEET2,
## RAID2, TO_DRAG, WATCH, LINE, DRAG, RESULT; `phase` is the kit's, RUN for all of them). The first
## activity with a race in it (the place as the status line's `badge`) and with stages that are not
## the kit's at all.
##
## **A4 (night meet B23, 2026-12-23).** The racers carry roster names by glow slot (dialogue.json
## night_meet `rival_k`: Bąbel, Kombi, Żaba, Iskra, Kosa, Szefowa, Darek, Lena; their internal
## `name` strings stay). The race's status hint names the nearest rival ahead and behind with the
## metres (GapTrack, from the 0.2 s rank snapshot). The rival passed for first place answers with
## one double horn, and the stadium crowd cheers or groans once on the way to meet 2 (sfx).
##
## Nothing here per frame when idle (a TICK s look). During the quest: the meet's few draw calls
## (marks, smoke, glow, the crowd, three own cars and their lights, the start gate at the drag), the
## parked racers and the cordon are the traffic's pool cars (no new draw calls). From the first raid
## to meet 2 the race session (race_session.gd: a slice of one racer's plan a frame, the effort and
## the order at 5 Hz) and the lamps of the racers in view (race_signals.gd: a draw call for each
## lamp lit).
##
## Flags (main.gd): --meet-call (Darek rings now), --meet=on (night rules at any hour), --meet=0,
## --meet-at=raid|race|meet2|drag|stage (jump to that beat), --meet-log.

const Characters := preload("res://scripts/characters.gd")
const FirstSteps := preload("res://scripts/first_steps.gd")
const DialogueTable := preload("res://scripts/dialogue.gd")
const Models := preload("res://scripts/models.gd")
const Traffic := preload("res://scripts/traffic.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Notebook := preload("res://scripts/notebook.gd")
const Messages := preload("res://scripts/messages.gd")
const Upgrades := preload("res://scripts/upgrades.gd")  # the night meet's prize, the Bawarka
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
const Rave := preload("res://scripts/rave.gd")
const Lang := preload("res://scripts/lang.gd")
const RaceCuts := preload("res://scripts/race_cuts.gd")
const RacePlanner := preload("res://scripts/race_planner.gd")
const RaceSession := preload("res://scripts/race_session.gd")
const RaceSignals := preload("res://scripts/race_signals.gd")
const Ladder := preload("res://scripts/ladder.gd")
const Settings := preload("res://scripts/settings.gd")
const Sfx := preload("res://scripts/sfx.gd")  # A4: the effects' mute (Sfx.ui_effects_muted)
const UiKit := preload("res://scripts/ui_kit.gd")
const ScreenPoints := preload("res://scripts/screen_points.gd")
## A4: the toast's wrap width (points) the race's hint line must fit in one line (hud.gd TOAST_W).
const HINT_W: float = UiKit.TOAST_W

const CLUB := "WARSAW NIGHT RACING CLUB"
const FRIEND := "Darek „Bawarka”"
const DRIFTER := "Lena „Bokiem”"
const BOSS := "Tadek"
const COLOUR := Color("#ff3d6e")        ## the club's colour: hot neon red
const PIN_COLOUR := Color("#38f6ff")    ## the race pin and beacon
const COTAM_COLOUR := Color("#2fd36b")  ## COTAM's own green (the messenger parody): its pin notes
const BUBBLE := Color("#ff8aa8")
const MOTTO := ["Ćwiartka nie kłamie.", "The quarter mile doesn't lie."]

## The meets: `ll` [lat, lon] of the ring's middle. Since build 23 (F 2026-12-21: "through the best
## modelled places, not Praga") the night stays on the left bank: the square in front of Teatr Wielki,
## then the paving north of Aleje by Śródmieście station. check_street_meet.gd keeps both rings clear
## of fences, walls, buildings and the Christmas market.
## `door`: a point by the kerb of the road the club leaves by, where the nearest road is the wrong one
## (at the theatre the near side of Senatorska leads the pack over Plac Piłsudskiego; the far side
## leads it to Plac Bankowy). `exits`: the searchlight's two stops on Aleje at the second meet.
const MEETS := [
	{"id": "teatralny", "name": ["Plac Teatralny", "Plac Teatralny"], "ll": [52.243767, 21.008980],
			"door": [52.244091, 21.008935]},
	{"id": "srodmiescie", "name": ["Pod Śródmieściem", "The lawn by Aleje"], "ll": [52.229080, 21.006325],
			"exits": [Vector2(-1210.6, 572.8), Vector2(-1177.3, 561.9)]},
]
## The race's course: the junction every car drives through first, and the one it ends at. The gate
## keeps the pack off Plac Piłsudskiego, which the shortest way crosses past the Tomb.
## `short`: the status title's word, where the full name would be cut off by "· WYŚCIG".
const GATE := {"name": ["Plac Bankowy", "Plac Bankowy"], "short": "BANKOWY", "ll": [52.242313, 21.003389]}
const FINISH := {"name": ["Aleje Jerozolimskie", "Aleje Jerozolimskie"], "short": "ALEJE", "ll": [52.228945, 21.007179]}
## The gate's and the finish's junction stands within this of its point.
const COURSE_SNAP := 12.0
## Where Darek waits in person (the questline's start pin, story_quests.gd): the kerb of Parkingowa
## by Rondo Dmowskiego (F 2026-11-11: "not so close to the game's start, not so far, it should not be
## visible from the starting scene"), about 380 m south of the spawn, past story_quests.gd's
## BEACON_R, so the start's column and Darek are out of the first view. The meet itself is on
## Plac Teatralny: after WCHODZĘ! the beacon sends you up Marszałkowska to the square.
const START := {"street": "Parkingowa", "ll": [52.2287, 21.0137]}
## The drag strip: the northbound flyover of Chałubińskiego past Centralna, from `a` to `b`; the line
## START_AT m from `a`, the finish QUARTER m on. Dead straight, two lanes between guard rails, no
## junction, so no lights and no cross traffic, 800 m from the second meet. It is a deck: heights come
## from the strip's own samples (`strip_at`), never from the ground under it.
const STRIP := {"id": "chalubinskiego", "name": ["Wiadukt Chałubińskiego", "The Centralna flyover"], "short": "WIADUKT",
		"a": [52.225402, 21.003569], "b": [52.230115, 21.000564]}
## The strip's road heights are sampled this far apart (m).
const STRIP_STEP := 5.0
## The start gate over the line stands just outside the flyover's guard rails.
const STRIP_GATE_W := 7.6
## A car this far above or below the strip is on another road (the roundabout under the flyover).
const STRIP_LEVEL := 2.5
## The strip stays clear of traffic this far past the finish, m: a car over the line at full speed
## coasts to a stop in about 110 m.
const RUN_OUT := 160.0
const START_AT := 80.0
const QUARTER := 402.0
## Enable local staging as the player approaches the start line.
const DRAG_APPROACH_R := 60.0

## Night: 21:00 to 04:00.
static var NIGHT_HOURS: Vector2 = Pacer.span("meet", "hours")
## Free-play seconds before the first call of a night and between calls.
static var FIRST_CALL: Vector2 = Pacer.span("meet", "first_call")
static var NEXT_CALL: Vector2 = Pacer.span("meet", "next_call")
## A call that could not ring tries again this long after (s).
static var RETRY: float = Pacer.num("meet", "retry")
const RING_LIFE := 25.0
## The ring of parked cars and the people at a meet.
const RING_CARS := 6
const RING_R := 13.0
const STADIUM_RETIRE_M := 150.0
const CROWD := 16
const CROWD_R := 9.5
## The donut: radius (m), turn rate (rad/s), the tail out (rad).
const DONUT_R := 5.6
const DONUT_W := 1.15
const DONUT_SLIP := 0.62
## The tandem at meet 2 (F 2026-11-08: "on the second car park they stand among barriers and don't
## drift"): Darek's Bawarka chases Lena round the same circle, TANDEM_LAG rad behind, TANDEM_OUT m
## wider.
const TANDEM_LAG := 0.8
const TANDEM_OUT := 0.9
const SMOKE := 22
const SMOKE_LIFE := 1.7
## Stopping in the ring's gap: within MEET_R m, under STOP_KMH, for HOLD s.
const MEET_R := 9.0
const STOP_KMH := 9.0
const HOLD := 0.8
const MEET_APPROACH_R := 60.0
const MEET_LINE_S := 2.5
const MEET_WARNING_IN := 0.75
## The raid: patrol cars sent in and the chase's koguty.
const RAID_CARS := 3
const RAID_LEVEL := 2
## The cordon (F 2026-11-08: "you don't see the cops coming in from every side and boxing you in,
## only icons"): CORDON patrol cars drive in across the plaza from CORDON_FROM m out, CORDON_STAGGER
## s apart, each over CORDON_T s, and stop CORDON_R m round the player, noses in, lights on (police.gd
## `scene_car`: parked, solid, never a chaser), with the gaps between them the way out. They leave
## out of sight once the player is CORDON_GONE m away.
const CORDON := 4
const CORDON_R := 9.5
const CORDON_FROM := 34.0
const CORDON_T := 2.4
const CORDON_STAGGER := 0.5
const CORDON_GONE := 90.0
## Playtest 2026-11-16: a player who stayed near the plaza (or whose car was boxed in by the ring of
## cars) never got 90 m away, and the on-screen cordon never left (200 s stuck). The cordon goes
## this long after the pin whatever the distance, on screen or not.
const CORDON_HOLD := 25.0
## Two of the cordon's cars turn chasers CHASER_AT s after NALOT! (critique-night-quest 3.3); the raid's chase
## then has no 15 s floor (police.raid `hold`).
const CHASERS := 2
## Raid 2 is a searchlight, no cordon (critique-night-quest 3.4): a light on the road above sweeps the square;
## SEARCH_T s to be SEARCH_LEAVE m from the meet's middle before it finds you. It sits on the short way to
## the strip (exit A) for SEARCH_LIT s, then crosses to the long way (exit B) by SEARCH_T. Inside its pool
## (SEARCH_R m) you are found: koguty 2 and the pot's MANDAT. The exits are on the lanes SEARCH_EXIT m out.
const SEARCH_T := 8.0
const SEARCH_LIT := 4.0
const SEARCH_R := 7.0
const SEARCH_EXIT := 30.0
const SEARCH_LEAVE := 50.0
const SEARCH_OBJECTIVE := "meet_searchlight"
const CHASER_AT := 3.2
## The pin (the next destination) comes this long after the sirens start, once the cordon has
## closed in, whether or not the chase is still on.
const PIN_AFTER := 4.5
## The scatter: each car glides off the plaza to the road at GLIDE_V m/s, STAGGER s apart, to its
## spot on the kerb lane by the door, GRID m from the next (`grid_s`).
const GLIDE_V := 9.0
const STAGGER := 0.35
const GRID := 7.0
## A racer farther than this (m) from the meet's middle when the scatter begins glides from the
## middle (`_scatter`).
const SCATTER_FROM := 80.0
## A racer still in view after the finish drives into its slot from this near (m), in RING_GLIDE_T s at most.
const RING_GLIDE_M := 70.0
const RING_GLIDE_T := 6.0
const ARRIVE_R := RaceSession.FINISH_RADIUS
## [złoty, respect] by place (1st, 2nd, 3rd, the rest).
const PLACE_PAY := [[200, 40], [120, 25], [60, 12], [20, 5]]
## The drag win and the loss.
const DRAG_PAY := [0, 80]
const DRAG_LOSE := [0, 10]
## The drag car: top speed × DRAG_TOP (Darek's map on the ECU), four gears as shares of it.
const DRAG_TOP := 1.87
## Five gears that fill the run (critique-drag-race.md 3.1): a taller gear pulls less (GEAR_PULL, a share of
## the car's pull), so the shifts spread over the strip and the car is still gaining at the line.
## The drag's pull fades by this share of the gear's cap (sim_run, and car.gd `drag_fade` on the
## live run: one curve for both, PR 2 of the driving feel rethink).
const DRAG_FADE := 0.6
const GEARS := [0.26, 0.44, 0.62, 0.81, 1.0]
const GEAR_PULL := [1.0, 0.60, 0.40, 0.29, 0.22]
## The BIEG! button: shown from SHIFT_SHOW of the gear's top, "TERAZ" from SHIFT_AT; pressed within
## PERFECT s of that, a perfect shift (accel × SHIFT_BOOST for BOOST_S s); before SHIFT_AT, early
## (reduced pull for SHORT_S s); nothing for AUTO_SHIFT s, the box shifts itself.
const SHIFT_SHOW := 0.82
const SHIFT_AT := 0.96
const PERFECT := 0.12
const SHIFT_BOOST := 1.7
const BOOST_S := 1.1
## An early shift loses pull for SHORT_S s: SHORT_MIN before yellow, easing to full pull at green.
## A bogged launch gets LAUNCH_BOG for BOG_S s. Late shifts get LATE_MULT for LATE_S s.
const LAUNCH_BOG := 0.6
const BOG_S := 0.6
const SHORT_MIN := 0.40
const SHORT_S := 1.0
const LATE_MULT := 0.8
const LATE_S := 0.5
## F 2026-11-08 ("a gearbox you shift yourself, with a rev counter and its zones"): the box never
## shifts for you on time; only after AUTO_SHIFT s bouncing on the limiter it saves a sleeping run
## (a late, slow shift). The tacho (DragTacho) shows the zones: yellow from SHIFT_SHOW, green from
## SHIFT_AT, red the limiter.
const AUTO_SHIFT := 2.5
## After PERFECT expires, the shift stays GOOD until this many seconds past green.
const GOOD_LATE := 0.35
## A finish within five milliseconds either way goes to the player.
const FINISH_TIE_S := 0.005
## The launch (the same games): on the line the car is held and the gas only revs the engine; the
## needle climbs REV_UP a second with the gas, falls REV_DOWN without. At green the needle in the
## launch zone LAUNCH (shares of the dial's 0-1 rev range) is a perfect start (a burst); over
## it the tyres spin (accel × SPIN for SPIN_S s); under it a bog.
const REV_UP := 1.3
const REV_DOWN := 1.4
## The blue zone by night (it narrows: critique 3.3), the first night's as it was.
const LAUNCHES := [Vector2(0.55, 0.78), Vector2(0.58, 0.77), Vector2(0.61, 0.76), Vector2(0.64, 0.75)]
const LAUNCH := Vector2(0.55, 0.78)
const SPIN := 0.55
const SPIN_S := 0.9
## The tree: the pre-stage, the three ambers TREE_STEP apart, then green after up to TREE_JITTER s
## more; moving FALSE_M m before green is a false start.
## F 2026-11-08 ("no 3, 2, 1 before the drag"): each amber is a big 3, 2, 1 on screen, a second's
## beat apart, and green is START! on the beat (an arcade count, no random hold).
const TREE_PRE := 1.0
const TREE_STEP := 0.8
const TREE_JITTER := 0.0
const FALSE_M := 1.2
## The start gate over the line (F 2026-11-08: "the START DRAG icon at the top is hard to see"):
## seen from the watch spot and from the road in; stopping in its lane on the line (within
## LINE_R m) stages the run. GATE_H m tall.
const GATE_H := 7.0
const LINE_R := 6.0
const STAGE_KMH := 18.0
## Off the strip sideways by this much: out of the race.
const STRIP_HALF := 9.0
## Tadek: his reaction, and how far between the "ok" run and a perfect one his time sits.
const RIVAL_REACT := 0.28
## Tadek by night (critique 3.5): his reaction, launch ("perfect" or plain), each shift's delay after the
## green, and the gear whose shift fires his bottle (-1: none; 2 is "into third").
const TADEK := [
	{"react": 0.28, "launch": false, "delays": [0.22, 0.22, 0.22, 0.22], "bottle": -1},
	{"react": 0.24, "launch": false, "delays": [0.15, 0.15, 0.15, 0.15], "bottle": 2},
	{"react": 0.2, "launch": true, "delays": [0.1, 0.2, 0.1, 0.2], "bottle": 3},
	{"react": 0.2, "launch": true, "delays": [0.1, 0.1, 0.1, 0.2], "bottle": 2},
]
## The bottle in the drag (critique 3.4): one, NITRO_S s of pull x NITRO_PULL and top x NITRO_CAP (the
## city's x2.2 and x1.3 stay); STRZAL_S s when fired within SHOT_WINDOW s after an IDEALNIE; in first or
## second gear the tyres can't take it. The first night has none.
const NITRO_S := 2.5
const STRZAL_S := 3.2
const NITRO_PULL := 1.6
const NITRO_CAP := 1.15
const SHOT_WINDOW := 0.4
## The clean run Tadek is measured against: a human reaction and shifts on time (not a robot's).
const CLEAN_REACT := 0.35
const CLEAN_DELAY := 0.1
## A nitro bottle on loan (with no garage nitro): one full tank.
const RESULT_LIFE := 30.0
const TICK := 0.25
## Traffic is swept off the strip from this far ahead of the car, every frame of the run (a car closer than this
## is a surprise whatever we do; farther it just goes).
const CLEAR_AHEAD := 6.0

## Approach speakers and their bilingual keys in dialogue.json. Keep the welcome and the drag challenge.
const MEET_LINES := [
	[FRIEND, "theatre_arrival"],
	[DRIFTER, "theatre_laps"],
]
const MEET2_LINES := [
	[FRIEND, "station_race"],
	[BOSS, "station_tadek"],
]
## The night's pot ("pula", critique 2026-11-25 3.1): the whole night feeds one number and nothing is paid
## until the drag. Arriving at meet 1 within POT_PUNCTUAL s of the yes +40; escaping during the
## warning is CZYSTO +60; the race pays its place; a caution in the night halves the pot (MANDAT);
## the drag wins it doubled (and pays it) or loses it halved. The respect is paid as it is earned.
const POT_PUNCTUAL := 60.0
## The limit grows with the way: PUNCT_PER_M s per straight metre from where the yes was said (PT-59: 140 m in a
## straight line was a route of 800 to 1,300 m, and 60 s was never enough).
const PUNCT_PER_M := 0.85
const POT_ON_TIME := 40
const POT_CLEAN := 60
## Leave the cordon radius plus clearance around the gap after the warning, before NALOT.
const RAID_TELL := 2.0
const CLEAN_M := CORDON_R + 6.5
## The night bar's five beats (3.2), shown in the status line: SPOT · NALOT · WYŚCIG · SPOT 2 · DRAG.
const PIPS := 5
const RAID_LINES := [
	["Widz", "PSY! Zwijamy się!", "COPS! We're out!"],
	[FRIEND, "Rozjazd! Pin wrzucę na COTAMA!", "Split up! I'll drop a pin on COTAM!"],
	[DRIFTER, "Znowu? Przecież nikt jeszcze nie przegrał!", "Again? Nobody's even lost yet!"],
]
const RACE_LINES := [
	[FRIEND, "Kto pierwszy na miejscu, ten stawia. Znaczy: nie stawia.", "First one there buys. I mean: doesn't buy."],
	[DRIFTER, "Bokiem przez Bankowy, a potem prosto Marszałkowską!", "Sideways through Bankowy, then straight on south!"],
]
const DRAG_LINES := {
	"watch": [FRIEND, "Patrz na start. Zielone i noga w podłogę. Biegi na czas!", "Watch the line. Green, then floor it. Shift on time!"],
	"boss": [BOSS, "Ćwiartka nie kłamie. Ty też nie kłam, że się nie boisz.", "The quarter mile doesn't lie. Don't lie that you're not scared."],
	"win": [BOSS, "Dobra. Respekt. Następnym razem przywiozę dwa turbo.", "Fine. Respect. Next time I'm bringing two turbos."],
	"lose": [BOSS, "Wróć, jak nauczysz się zmieniać biegi.", "Come back when you've learned to shift."],
	"false": [BOSS, "Za szybko! Światło jest zielone, nie żółte.", "Too soon! The light's green, not yellow."],
}
## The cars at a meet: paints of the six parked cars (traffic's pool shapes).
const RING_PAINTS := [Color("#ff4fd8"), Color("#3ad8ff"), Color("#7cff3a"), Color("#ffb03a"), Color("#f2f2f2"), Color("#7b2fbf")]
## Each racer's own neon and map dot: no two alike, so "AHEAD Darek" is one dot (three were cyan once).
const GLOWS := [Color("#ff4fd8"), Color("#38f6ff"), Color("#7cff3a"), Color("#ffb03a"), Color("#b44cff"), Color("#2f5bff"),
		Color("#fff04a"), Color("#ff3d6e")]

## A4 (night meet B23): the gap line goes to the HUD at most this often (s, race time); a name
## that leaves (finished, inactive) goes at once.
const GAP_PUBLISH := 0.5
## A4: the overtaken rival answers the player's lead with a double horn only from this near (m).
const HORN_NEAR := 60.0
## A4: the smallest screen the gap line must fit on in one line (else only the nearer side shows).
const GAP_FIT_SCREEN := Vector2(640, 360)
## A4: the one-shots the race's moments play (sfx.gd SHOTS; check_sfx asserts each is a file with a level and a rule).
const MOMENT_SFX := {"lead": "horn_double", "win": "crowd_cheer", "lost": "crowd_eee"}

## The run's own stages (the kit's `phase` is RUN for all of them): LINE is on the line under the
## tree, DRAG the quarter mile.
enum Stage { NONE, TO_MEET, MEET, RAID, RACE, MEET2, RAID2, TO_DRAG, WATCH, LINE, DRAG, RESULT }
const STAGES := ["none", "to_meet", "meet", "raid", "race", "meet2", "raid2", "to_drag", "watch", "line", "drag", "result"]

var graph: LaneGraph
var traffic: Node3D
var police: Node
## A4: the game's sounds (ctx.sfx; null in a check without them): the lead horn, the crowd.
var sfx: Node = null
## settings.gd (its `rivals`, Ladder.level_of); null in a check: NORMAL.
var settings: Variant = null
var flat_mat: Material
## {hour, weekday} (time_of_day.gd local_clock). The kit's `clock` is a float hour, not this.
var calendar: Callable
## Puts the car at (position, yaw) at once (main.gd `_place_car`: the camera cut too).
var place_car: Callable
var auto := true
## --meet=on: night rules at any hour.
var force := false
var origin := [52.234, 21.024]

var stage := Stage.NONE
var call_in := 0.0
## The meets found: MEETS' keys plus at: Vector3 (the middle), door: kerb (Rave.kerb_near), gap:
## Vector3 (the player's place in the ring, towards the door), slots: Array[Vector3] (the ring).
var meets: Array[Dictionary] = []
## The strip: {a: Vector2, dir: Vector2, side: Vector2 (right of dir), start: Vector2 (the line,
## the player's lane), lane_gap: float (the rival's lane to the left), watch: Vector3, ok: bool}.
var strip := {}
## The start's kerb (Rave.kerb_near on START's street), {} without a road there (main.gd then
## uses the first meet's door).
var start_kerb := {}
var meet_i := 0
var place := 0
var last_pay := []
var drag_time := 0.0
var drag_won := false
var _drag_valid := false
## A real drag was lost this night: its halved pot is owed when the card closes (a later false start keeps it owed).
var _pot_halved := false
## The night's pot in zł (unpaid until the drag), its sums for the result card, seconds since the yes,
## the siren tell's clock (-1: none), the cautions seen so far.
var pot := 0
var pot_parts: Array = []
var _night_t := 0.0
## The seconds NA CZAS allows this night (POT_PUNCTUAL, more for a long way).
var _punctual := POT_PUNCTUAL
var _tell_t := -1.0
var _escape_inside := false
var _escape_crossed := false
var _cautions_seen := Vector2i.ZERO
## Detection pays raid 2's fine up front. Its pursuit owns any caution through the pull-over.
var _raid2_pursuit := false
var raid_clean := false

var _rng := RandomNumberGenerator.new()
## The quarter-second step (`_tick`): the time gathered, the time it covered when it ran this
## frame (0 otherwise), and the car read on it.
var _step_t := 0.0
var _due := 0.0
var _at := Vector3.ZERO
var _kmh := 0.0
var _airborne := false
## Seconds in the raid and in the race (the kit's `_t` is not this one).
var _stage_t := 0.0
var _hold_t := 0.0
var _talk_i := 0
var _talk_t := 0.0
var _chase_seen := false

## The racers: {d: traffic Driver, node: Node3D or null, name, glide: {} (from, to, yaw, t, then)}.
var _racers: Array[Dictionary] = []
## Pool cars still waiting for room after the meet has handed its racers back to traffic.
var _parked_to_release: Array = []
## The race (racer AI step 6b part 1b, race_session.gd): one session from the first raid (its
## distances and plans searched a slice a frame while the police come in) to meet 2 or the end;
## the racers' entries hold their session racer as "r" and their lamps as "lamps"
## (race_signals.gd, shown while the car is in view). Its clock, the 5 Hz step of the effort and
## the order, and the most one frame of its work took (µs, for the log).
var _race: PackRace
var _race_t := 0.0
var _rank_t := 0.0
var race_most_usec := 0
## A4: the race's nearest rival on each side and the settled place (GapTrack), from the 0.2 s
## rank snapshot; the gap line [pl, en] as last published ([] none: the plain hint shows); the
## race time it went out; the place of that same snapshot (0 before the first).
var _gaps: GapTrack
var gap_words: Array = []
var _gap_pub_t := -INF
var _race_place := 0
## A4: the lead events of this night's races (one at most a race) and the crowd's answers on
## the way to meet 2; the place the crowd answers on the second approach (0: none due).
var lead_events := 0
var crowd_reactions := 0
var _crowd_due := 0
## A4: the most one 0.2 s rank branch of `_race_frame` took (the rank, the place and the gaps), µs.
var rank_most_usec := 0
## A4: what the gap snapshot alone (`_gap_sample`) took: its most in one sample, its sum and
## samples (µs; the check reports them).
var gap_most_usec := 0
var gap_spent_usec := 0
var gap_samples := 0

## The scene's own nodes.
var _scene: Node3D
var _marks: MeshInstance3D
var _smoke: MultiMeshInstance3D
var _glow: MultiMeshInstance3D
var _crowd: MultiMeshInstance3D
var _bawarka: Node3D
var _porsze: Node3D
var _skajlajner: Node3D
var _show_cars: Array[Node3D] = []
var _crowd_at: Array[Vector3] = []
var _crowd_run := 0.0
var _smoke_t: Array[float] = []
var _smoke_at: Array[Vector3] = []
var _smoke_next := 0
var _drift_a := 0.0
var _drifting := false
## Meet 2's tandem: Darek's Bawarka on Lena's bumper.
var _tandem := false
## We still own the parked stadium cast, possibly after the drag pin.
var _stadium_cast := false
## OP21-A1: racers in view at the race finish, still on their way to a ring slot: {r, slot, yaw}.
var _ring_late: Array[Dictionary] = []
## The lit patrol at search exit B belongs to the scene, never to the chasers.
var _stadium_patrol: Variant
## The raid's cordon: {d: police Driver, from, to: Vector3, yaw, t, dur, e, s}; leaving once the
## player is away (out of sight, one a tick).
var _cordon: Array[Dictionary] = []
var _cordon_leaving := false
## The cordon's chasers have gone after the player this raid.
var _chasers_sent := false
## The searchlight (raid 2): seconds since NALOT! (-1 off), the two exits, the pool's disc, the verdict.
var _search_t := -1.0
var _search_sample_t := 0.0
var _search_sample_at := Vector2.ZERO
var _exit_a := Vector3.ZERO
var _exit_b := Vector3.ZERO
var _pool: MultiMeshInstance3D
var search_found := false
var search_clear := false
## Seconds since the cordon came in (`_tick`): CORDON_HOLD past the pin it goes whatever the distance.
var _cordon_t := 0.0
## Red and blue light pools on the ground under the cordon's cars (one draw call, raids only), so
## the box-in reads at night and from the far camera.
var _flash: MultiMeshInstance3D
var _flash_t := 0.0
## The city's shortcuts (race_cuts.gd) and the route planner (race_planner.gd), made once for the
## club's race (rivals.gd keeps its own pair).
var _cuts: RaceCuts
var _planner: RacePlanner

## The first night's optional exhibition.
var _show_profile := PackedFloat32Array()
var _show_t := 0.0
var _rival_profile := PackedFloat32Array()
var _tree: DragTree
## Delayed feedback belongs to the drag attempt that armed it.
var _drag_attempt := 0
var _banner_serial := -1
var _tacho: DragTacho
var _gate: MeshInstance3D
var _tree_t := 0.0
var _green_at := 0.0
## The drag's clock from green (the kit's `_run_t` is not this one).
var _drag_t := 0.0
var _launch_grade := ""
var _gear := 0
var _shift_w := -1.0
var _boost_t := 0.0
var _bog_t := 0.0
## A shift's penalty: its pull factor and the seconds it lasts; seconds since an IDEALNIE (STRZAŁ).
var _pen_m := 1.0
var _pen_t := 0.0
var _since_perfect := 99.0
## The launch: the revs on the line (0-1 of the gear's range) and the gas held now.
var _revs := 0.0
var _spin_t := 0.0
var _rev_gas := false
var _top_was := 1.0
var _accel_was := 1.0
## True from the line until `_restore_car`: the car wears the drag tune, so a second `_stage` (a
## rematch that skipped the restore) must not take that tune for the car's own.
var _tuned := false
var _high_was := 1.0
var _fade_was := -1.0
## The difficulty of both races, frozen when the night is accepted.
var _night := 1
var _gentle_was := false
var _rival_s := 0.0
var _player_s := 0.0
var _rival_done := -1.0
var spent_usec := 0


func _init() -> void:
	tag = "meet"
	default_result = Result.NONE
	colour = COLOUR
	rescue_calls = RescueCalls.HOLD  # the rescue calls wait for the night and go on after it (the director)
	dark = Color("#1a1a1e")
	card_life = RING_LIFE


## Wires the club from the game (activity.gd `install`; main.gd's `_build_meet` until TD-4 b3). None
## with --no-traffic or --meet=0. `autopilot` stays off: a test run does not answer Darek or the
## result card (it never did). `place_car` is main.gd's hook (it cuts the camera).
func install(ctx: GameCtx) -> bool:
	if ctx.traffic == null or ctx.graph == null or ctx.flags.meet_flag == "0":
		return false
	super(ctx)
	run_hours = NIGHT_HOURS
	name = "StreetMeet"
	dialogue = ctx.dialogue
	graph = ctx.graph as LaneGraph
	traffic = ctx.traffic
	police = ctx.police
	sfx = ctx.sfx
	car = ctx.car
	place_car = ctx.place_car
	settings = ctx.settings
	flat_mat = ctx.ground_mat
	origin = ctx.data.get("origin", [52.234, 21.024])
	log_on = ctx.flags.meet_log
	auto = ctx.flags._meet_auto
	force = ctx.flags.meet_flag == "on"
	vehicle = ctx.vehicle
	calendar = ctx.tod.local_clock
	return true


## The test starts, a second into the drive (main.gd's `_build_meet` until TD-4 b3): --meet-call
## (Darek rings) and --meet-at=BEAT (`jump`).
func joined(ctx: GameCtx) -> void:
	if ctx.flags.meet_flag == "call":
		get_tree().create_timer(1.0).timeout.connect(func() -> void: ring())
	var beat: String = ctx.flags.meet_at
	if beat != "":
		get_tree().create_timer(1.0).timeout.connect(func() -> void: jump(beat))


func setup(world: Node3D, seed_value := -1) -> void:
	if seed_value >= 0:
		_rng.seed = seed_value
	else:
		_rng.randomize()
	call_in = _rng.randf_range(FIRST_CALL.x, FIRST_CALL.y)
	if graph != null:
		meets = find_meets(graph, map, origin)
		strip = find_strip(graph, map, origin)
		start_kerb = find_start(graph, origin)
	_scene = Node3D.new()
	_scene.name = "NightMeet"
	_scene.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_scene.visible = false
	world.add_child(_scene)
	_build_scene()
	super.setup(world)
	_beacon.waving = false
	hud.context_pressed.connect(_on_context)
	if police != null and police.has_signal("chase_ended"):
		police.chase_ended.connect(_on_chase_ended)
	var names := PackedStringArray()
	for m in meets:
		names.append("%s %d,%d" % [m["id"], roundi(m["at"].x), roundi(m["at"].z)])
	_log("%d meets (%s), strip %s; Darek in %.0f s" % [meets.size(), ", ".join(names),
			"%d,%d" % [roundi(strip["start"].x), roundi(strip["start"].y)] if bool(strip.get("ok", false)) else "none", call_in])


# --- the rules (static: check_street_meet.gd runs them) --------------------------------------

## The full map's "✕ Quit" and the status ✕ give up in every beat under way (PT-52, Autopilot
## 2026-11-09: before, only TO_MEET, RACE, TO_DRAG and WATCH did, so a quit during the meet or the
## raid closed the map and left the quest running). Not while Darek's call or offer is up, nor on
## the drag's result card (its own buttons end it).
static func can_quit(s: int) -> bool:
	return s != Stage.NONE and s != Stage.RESULT


## Within hours [from, to) that may wrap past midnight.
static func night_on(hour: float) -> bool:
	return Rave.in_hours(hour, NIGHT_HOURS)


## [złoty, respect] for finishing the race to meet 2 in place `p` (1 the first).
static func place_pay(p: int) -> Array:
	return PLACE_PAY[clampi(p - 1, 0, PLACE_PAY.size() - 1)]


## The dial and shift input share this grade for `k` of the gear cap and `w` seconds since green.
## A negative `w` means green has yet to open for this gear.
static func shift_grade_at(k: float, w: float) -> String:
	if w < 0.0:
		return "short" if k >= SHIFT_SHOW else "early"
	if w <= PERFECT:
		return "perfect"
	return "good" if w <= GOOD_LATE else "late"


## Interpolate the time of a forward crossing between the two distance samples of a frame.
static func crossing_time(before: float, after: float, frame_end: float, dt: float) -> float:
	return frame_end - dt * (after - QUARTER) / (after - before)


## The pull a "short" shift (a tap in the yellow) leaves: SHORT_MIN at the yellow's start, 1 at the green.
static func short_mult(k: float) -> float:
	return SHORT_MIN + (1.0 - SHORT_MIN) * clampf((k - SHIFT_SHOW) / (SHIFT_AT - SHIFT_SHOW), 0.0, 1.0)


## The launch zone for night `night` (1 the first).
static func launch_zone(night: int) -> Vector2:
	return LAUNCHES[clampi(night - 1, 0, LAUNCHES.size() - 1)]


## The launch's grade from the revs at green: "perfect", "spin" or "bog".
static func launch_grade(revs: float, night := 1) -> String:
	var z := launch_zone(night)
	if revs > z.y:
		return "spin"
	return "perfect" if revs >= z.x else "bog"


## One 402 m run of a car with `accel` (m/s²) and `top` (m/s, the drag top), the car.gd equation,
## at 120 Hz: `react` s at the line, then each gear's cap (and GEAR_PULL) until a shift `delay` s after
## reaching it (`delays`, one per shift, when given). A shift within PERFECT s gives the burst when `boost`;
## later than GOOD_LATE s it costs (LATE_MULT). `perfect_launch` starts with the burst. The bottle: `nitro`
## s of it from `nitro_at` s after the start, or (`bottle_gear` >= 0) from the shift into that gear (0 is
## first), the drag's strength (pull x NITRO_PULL, top x NITRO_CAP; 3.2 s as a STRZAŁ after a perfect shift).
## Returns [time (s), the distance at each 1/30 s as a PackedFloat32Array].
static func sim_run(accel: float, top: float, react: float, delay: float, boost: bool, nitro := 0.0,
		nitro_at := 2.0, nitro_top := NITRO_CAP, nitro_accel := NITRO_PULL, delays := [],
		perfect_launch := false, bottle_gear := -1) -> Array:
	var dt := 1.0 / 120.0
	var t := 0.0
	var s := 0.0
	var v := 0.0
	var gear := 0
	var at_cap := -1.0
	var boost_t := BOOST_S if perfect_launch else 0.0
	var late_t := 0.0
	var bottle_t := 0.0
	var last_perfect := false
	var shifts := 0
	var samples := PackedFloat32Array([0.0])
	var next_sample := 1.0 / 30.0
	while s < QUARTER and t < 60.0:
		t += dt
		if t > react:
			var n := (nitro > 0.0 and t - react >= nitro_at and t - react < nitro_at + nitro) or bottle_t > 0.0
			var cap: float = top * float(GEARS[gear]) * (nitro_top if n else 1.0)
			var a := accel * float(GEAR_PULL[gear]) * (nitro_accel if n else 1.0) * (SHIFT_BOOST if boost_t > 0.0 else 1.0) \
					* (LATE_MULT if late_t > 0.0 else 1.0)
			if v < cap:
				v = minf(cap, v + a * dt * (1.0 - DRAG_FADE * clampf(v / cap, 0.0, 1.0)))
			else:
				v = move_toward(v, cap, 4.0 * dt)
			boost_t = maxf(0.0, boost_t - dt)
			late_t = maxf(0.0, late_t - dt)
			bottle_t = maxf(0.0, bottle_t - dt)
			if gear < GEARS.size() - 1 and v >= top * float(GEARS[gear]) * SHIFT_AT:
				if at_cap < 0.0:
					at_cap = t
				var d: float = float(delays[shifts]) if shifts < delays.size() else delay
				if t - at_cap >= minf(d, AUTO_SHIFT):
					gear += 1
					shifts += 1
					at_cap = -1.0
					var grade := shift_grade_at(SHIFT_AT, d)
					last_perfect = boost and grade == "perfect"
					if last_perfect:
						boost_t = BOOST_S
					elif grade == "late":
						late_t = LATE_S
					if gear == bottle_gear:
						bottle_t = STRZAL_S if last_perfect else NITRO_S
		s += v * dt
		if t >= next_sample:
			samples.append(s)
			next_sample += 1.0 / 30.0
	return [t, samples]


## Tadek's run on night `night` (1 to 4): the same car by the same rules (critique 3.5), his launch,
## shifts and bottle from TADEK's row. With `seed` >= 0 he may fluff one shift 0.9 s late (nights 1 to 3).
## [profile, 1.0 (a profile as it is), his time, the time with no bottle and shifts 0.6 s late, a clean run's].
static func rival_run(accel: float, top: float, night := 1, seed := -1) -> Array:
	var row: Dictionary = TADEK[clampi(night - 1, 0, TADEK.size() - 1)]
	var delays: Array = (row["delays"] as Array).duplicate()
	if seed >= 0 and night <= 3:
		var rng := RandomNumberGenerator.new()
		rng.seed = seed
		if rng.randf() < 0.25:
			delays[rng.randi_range(0, delays.size() - 1)] = 0.9
	var run: Array = sim_run(accel, top, float(row["react"]), 0.2, true, 0.0, 0.0, NITRO_CAP, NITRO_PULL,
			delays, bool(row["launch"]), int(row["bottle"]))
	var ok: Array = sim_run(accel, top, RIVAL_REACT, 0.6, false)
	var best: Array = sim_run(accel, top, CLEAN_REACT, CLEAN_DELAY, true)
	return [run[1], 1.0, float(run[0]), float(ok[0]), float(best[0])]


## Distance along a 30 Hz profile at time `t` (past its end: the last speed carried on).
static func profile_at(profile: PackedFloat32Array, t: float) -> float:
	var f := t * 30.0
	var i := int(f)
	if i >= profile.size() - 1:
		var n := profile.size()
		var v := (profile[n - 1] - profile[n - 2]) * 30.0 if n >= 2 else 0.0
		return profile[n - 1] + v * (t - (n - 1) / 30.0)
	return lerpf(profile[i], profile[i + 1], f - i)


## The meets on this map: MEETS projected, each with its door (a ground road within 160 m), the
## player's gap in the ring (towards the door) and RING_CARS slots round the rest of it.
static func find_meets(g: LaneGraph, m: Node3D, org: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for row: Dictionary in MEETS:
		var ll: Array = row["ll"]
		var at := Notebook.project(org, float(ll[0]), float(ll[1]))
		var by: Array = row.get("door", ll)
		var door := Rave.kerb_near(g, Notebook.project(org, float(by[0]), float(by[1])), 160.0)
		if door.is_empty():
			continue
		var y: float = m.terrain_height(at.x, at.y) if m != null and m.has_method("terrain_height") else 0.0
		var d3: Vector3 = door["at"]
		var to_door := (Vector2(d3.x, d3.z) - at).normalized()
		var found := row.duplicate(true)
		found["at"] = Vector3(at.x, y, at.y)
		found["door"] = door
		var gp := at + to_door * RING_R
		found["gap"] = Vector3(gp.x, y, gp.y)
		var slots: Array[Vector3] = []
		var a0 := atan2(to_door.y, to_door.x)
		for k in RING_CARS + 2:
			var a := a0 + TAU * float(k + 1) / float(RING_CARS + 3)
			var p := at + Vector2(cos(a), sin(a)) * RING_R
			slots.append(Vector3(p.x, y, p.y))
		found["slots"] = slots
		out.append(found)
	if out.size() == MEETS.size():
		out[1]["finish"] = _course_ends(g, m, org, out[0]["door"]["e"])
		if (out[1]["finish"] as Dictionary).is_empty():
			# The meet is offered only with a finish (`ready_to_offer`): say why it never rings.
			push_warning("street_meet: no way from the first meet by the gate to the finish; the night meet is off")
	return out


## The race's finish {node, at, approach, exit} with its gate's {gate, gate_at}; {} when the map
## has no road from the first meet's door through the gate to the finish.
static func _course_ends(g: LaneGraph, m: Node3D, org: Array, start_edge: int) -> Dictionary:
	var gate := _course_node(g, m, org, GATE["ll"], g.distances_from(g.e_b[start_edge], false))
	if gate.is_empty():
		return {}
	var finish := _course_node(g, m, org, FINISH["ll"], g.distances_from(gate["node"], false))
	if not finish.is_empty():
		finish["gate"] = gate["node"]
		finish["gate_at"] = gate["at"]
	return finish


## The junction nearest `ll` with a ground road in (reached by the metres `from`) and one out.
static func _course_node(g: LaneGraph, m: Node3D, org: Array, ll: Array, from: PackedFloat32Array) -> Dictionary:
	var p := Notebook.project(org, float(ll[0]), float(ll[1]))
	var best := COURSE_SNAP
	var out := {}
	for node in g.node_pos.size():
		var at := g.node_pos[node]
		if at.distance_to(p) >= best or not g.in_play(at):
			continue
		var level: float = m.terrain_height(at.x, at.y) if m != null and m.has_method("terrain_height") else NAN
		for approach in g.node_in[node]:
			var h := g.height(approach, g.e_s1[approach])
			if is_nan(level):
				level = h
			if not _finish_lane(g, approach) or from[g.e_a[approach]] == INF or absf(h - level) >= RacePlanner.END_LEVEL:
				continue
			for exit in g.node_out[node]:
				if _finish_lane(g, exit) and absf(g.height(exit, g.e_s0[exit]) - level) < RacePlanner.END_LEVEL:
					best = at.distance_to(p)
					out = {"node": node, "at": Vector3(at.x, level, at.y), "approach": approach, "exit": exit}
	return out


static func _finish_lane(g: LaneGraph, e: int) -> bool:
	return g.node_scc[g.e_a[e]] != 0 and g.node_scc[g.e_b[e]] != 0 and g.e_shut[e] == INF \
			and g.e_cf[e] == 0 and g.e_dk[e] < 0 and g.e_tn[e] < 0 and g.e_bridge[e] == 0 \
			and g.e_s1[e] - g.e_s0[e] >= ARRIVE_R and g.in_play(g.point_at(e, g.e_s0[e])) \
			and g.in_play(g.point_at(e, g.e_s1[e]))


## The pack shares its local shortcut knowledge. Keep that field for placing all cars while
## individual drivers replan around obstructions.
class PackRace extends RaceSession:
	## Lead in seconds at which easing starts and reaches its floor, then the effort floor.
	const PACK_LEAD_EASE: Array[float] = [1.0, 6.0, 0.68]
	## Lag in seconds at which boost starts and peaks. Leave room for a clean player win.
	const BOOST_GAP := Vector2(2.5, 6.5)
	## Lag in seconds at which the pack starts getting traffic help and gets all of it.
	const TRAFFIC_HELP_FROM := 3.0
	const TRAFFIC_HELP_FULL := 9.0
	## Extra following time in seconds at Low and Busy traffic, with interpolation between them.
	const LOW_HEADWAY := 0.12
	const BUSY_HEADWAY := 0.22
	const LOW_DENSITY: float = Settings.TRAFFIC[1]
	const BUSY_DENSITY: float = Settings.TRAFFIC[-1]
	## Nearby club racers leave a wider margin when passing on the opposite side of the road.
	const NEAR_PASS_MARGIN := 1.35
	## Seconds of simulated traffic delay a racer far behind can carry outside the active streets.
	const AWAY_DEBT_LIMIT := 0.5

	## The gate every car drives through before the finish counts: this far from its junction.
	const GATE_R := 18.0

	var goal: Vector3
	## The metres to the finish, and with a gate the metres to the gate and the course after it.
	var rank_dist := PackedFloat32Array()
	var gate_dist := PackedFloat32Array()
	var gate_after := 0.0
	## The gate's junction (-1: none) and whether the player is through it (`player_gate`).
	var gate := -1
	var gate_passed := true

	## The race to `finish` at junction `node`, through junction `through` first when it is given.
	func stadium_course(node: int, finish: Vector3, through := -1) -> void:
		goal = finish
		gate = through
		gate_passed = gate < 0
		round_robin = true
		course(PackedInt32Array([node] if gate < 0 else [gate, node]), Vector2(goal.x, goal.z), FINISH_RADIUS)

	func prepare() -> void:
		super.prepare()
		rank_dist = distances(racers[0], legs.size() - 1)
		if gate >= 0:
			gate_dist = distances(racers[0], 0)
			gate_after = rank_dist[gate]

	## The player at `p`: true once through the gate (always without one).
	func player_gate(p: Vector3) -> bool:
		if not gate_passed and Vector2(p.x, p.z).distance_to(graph.node_pos[gate]) < GATE_R:
			gate_passed = true
		return gate_passed

	## Both drivers use the same physical circle and its ground level.
	func at_finish(p: Vector3) -> bool:
		var xz := Vector2(p.x, p.z)
		if absf(p.y - goal.y) >= RacePlanner.END_LEVEL or xz.distance_squared_to(at) >= radius * radius or not graph.in_play(xz):
			return false
		var hit := graph.snap(xz, HOME_SNAP, Vector2.ZERO, true, true, true, false, p.y)
		if hit.is_empty():
			return false
		var e: int = hit[0]
		return graph.e_dk[e] < 0 and graph.e_shut[e] == INF and (e in ends or graph.e_a[e] == legs[-1] or graph.e_b[e] == legs[-1])

	func arrived(r: RaceSession.Racer) -> bool:
		return at_finish(r.d.pos) if r.leg == legs.size() - 1 else bool(r.d.arrived)

	func advance(now: float) -> void:
		super.advance(now)
		for r in racers:
			if not r.started or r.home or r.leg < legs.size() - 1 or not r.d is RaceSession.Traffic.Driver:
				continue
			var d: RaceSession.Traffic.Driver = r.d
			if d.arrived and d.edge in ends:
				# The plan uses the earliest entry across all lanes. Keep rolling if this
				# car's lane enters later, until it crosses the same circle as the player.
				d.end_from = INF
				d.arrived = false

	## The player's metres of course left.
	func left_at(p: Vector3) -> float:
		return left_from(p, gate_passed)

	func metres_left(r: RaceSession.Racer) -> float:
		return left_from(r.d.pos, r.leg == legs.size() - 1)

	## The metres left from `p`, before the gate or `past` it. One field for all, so a gap compares.
	func left_from(p: Vector3, past: bool) -> float:
		var xz := Vector2(p.x, p.z)
		if past:
			return RaceSession.remaining_from(graph, rank_dist, xz, goal, ends)
		var at_gate := graph.node_pos[gate]
		return RaceSession.remaining_from(graph, gate_dist, xz, Vector3(at_gate.x, p.y, at_gate.y)) + gate_after

	## A4: true when `left` is `remaining_from`'s fallback for `p` (no lane within its snap: the
	## straight line × 1.3, a finite number that is no gap). Read off the number, not a second
	## snap (130 µs); check_street_meet's B23_neighbours holds the formula to race_session.gd's.
	func fell_back(p: Vector3, left: float) -> bool:
		var xz := Vector2(p.x, p.z)
		if not gate_passed:
			return is_equal_approx(left, xz.distance_to(graph.node_pos[gate]) * 1.3 + gate_after)
		return is_equal_approx(left, xz.distance_to(Vector2(goal.x, goal.z)) * 1.3)

	func pace_racer(r: RaceSession.Racer, player_left: float) -> void:
		var d = r.d
		var catch_most := catch_of(r.stats, r.ease)
		pace_tick(r.effort, d, float(r.stats.get("mistake", 0.0)), r.left, player_left,
				catch_most, PACK_LEAD_EASE, BOOST_GAP)
		if not d is RaceSession.Traffic.Driver:
			return
		var with_player := is_finite(player_left)
		# Pulling across to block the player can close the same lane another club racer is taking.
		d.race_block = 0.0 if with_player else float(r.stats.get("block", 0.0))
		var help := 0.0
		if catch_most > 1.0 and is_finite(r.left) and is_finite(player_left):
			var lag := (r.left - player_left) / own_pace(r.top, d.race_share)
			help = smoothstep(TRAFFIC_HELP_FROM, TRAFFIC_HELP_FULL, lag)
		var density: float = traffic.density if traffic is RaceSession.Traffic else LOW_DENSITY
		var crowd := clampf(inverse_lerp(LOW_DENSITY, BUSY_DENSITY, density), 0.0, 1.0)
		var extra := lerpf(LOW_HEADWAY, BUSY_HEADWAY, crowd) if with_player else 0.0
		d.race_headway = RaceSession.Traffic.RACE_HEADWAY + extra
		# Outside the live traffic, trim the estimated delay. In a live queue, use the normal
		# passing clearance without the extra margin that cautious drivers usually ask for.
		d.away_debt = lerpf(d.away_debt, minf(d.away_debt, AWAY_DEBT_LIMIT), help)
		var dare := float(r.stats.get("dare", 1.0))
		d.race_dare = lerpf(maxf(dare, NEAR_PASS_MARGIN), 1.0, help) if with_player else dare


## A4 (night meet B23): the race HUD's nearest rival ahead and behind, from one rank snapshot
## every 0.2 s (`_race_frame`). A slot is a racer's stable glow index (0..7, the roster's
## `rival_k` names). A side is -1 ahead, +1 behind, 0 none: within TIE m it is a tie (shown on
## neither side), and a new side needs CONFIRM samples in a row (no jitter). A slot with no rival
## in the race this sample (missing, inactive, gliding, unstarted, finished) is dropped at once; a
## number that jumped more than JUMP m in a sample (a snap onto another street, a hop, a finite
## fallback of `remaining_from` where the snap failed) or is not finite is not trusted: the slot
## keeps its last number, and after STALE such samples it is dropped. The same holds for the
## player's own metres (then every slot waits). Pure state: check_street_meet's B23_neighbours
## drives it alone. The HUD never settles the race (`place_of` at the finish does).
class GapTrack extends RefCounted:
	const SLOTS := 8
	const TIE := 2.0
	const CONFIRM := 2
	const JUMP := 30.0
	const STALE := 3

	## Per slot: the side shown, the side last sampled and how many samples in a row, the
	## metres left last sample, the last trusted gap (rival − player, m), the untrusted samples.
	var side := PackedInt32Array()
	var want := PackedInt32Array()
	var seen := PackedInt32Array()
	var left := PackedFloat32Array()
	var delta := PackedFloat32Array()
	var unsure := PackedInt32Array()
	var player_left := INF
	var player_unsure := 0
	## The slots shown: nearest ahead and nearest behind (-1 none).
	var ahead := -1
	var behind := -1
	## The player's place settled over CONFIRM samples (0 before), and the one lead event: armed
	## once the player was settled behind someone, fired when the rival last shown ahead is settled
	## behind while the player is settled first.
	var place := 0
	var lead_done := false
	var _place_want := 0
	var _place_seen := 0
	var _armed := false
	var _last_ahead := -1

	func _init() -> void:
		side.resize(SLOTS)
		want.resize(SLOTS)
		seen.resize(SLOTS)
		unsure.resize(SLOTS)
		left.resize(SLOTS)
		delta.resize(SLOTS)
		for k in SLOTS:
			_reset(k)

	func _reset(k: int) -> void:
		side[k] = 0
		want[k] = 0
		seen[k] = 0
		unsure[k] = 0
		left[k] = INF
		delta[k] = INF
		if k == _last_ahead:
			_last_ahead = -1

	## One snapshot: the player's metres left (`sure` false when its snap failed), each slot's
	## metres left and whether it has a rival in the race now. True when a shown name went away.
	func sample(p_left: float, sure: bool, lefts: PackedFloat32Array, here: PackedByteArray) -> bool:
		var was := Vector2i(ahead, behind)
		var dropped := false
		for k in SLOTS:
			if k >= here.size() or here[k] == 0:
				dropped = dropped or k == ahead or k == behind
				_reset(k)
		var jumped := is_finite(player_left) and is_finite(p_left) and absf(p_left - player_left) > JUMP
		if not sure or not is_finite(p_left) or jumped:
			if is_finite(p_left):
				player_left = p_left
			player_unsure += 1
			if player_unsure >= STALE:
				for k in SLOTS:
					dropped = dropped or k == ahead or k == behind
					_reset(k)
			_pick()
			return dropped and Vector2i(ahead, behind) != was
		player_unsure = 0
		player_left = p_left
		for k in SLOTS:
			if here[k] == 0:
				continue
			var l := lefts[k] if k < lefts.size() else INF
			if not is_finite(l) or (is_finite(left[k]) and absf(l - left[k]) > JUMP):
				if is_finite(l):
					left[k] = l
				unsure[k] += 1
				if unsure[k] >= STALE:
					dropped = dropped or k == ahead or k == behind
					_reset(k)
				continue
			unsure[k] = 0
			left[k] = l
			var d := l - p_left
			delta[k] = d
			var raw := -1 if d < -TIE else (1 if d > TIE else 0)
			if raw == want[k]:
				seen[k] += 1
			else:
				want[k] = raw
				seen[k] = 1
			if seen[k] >= CONFIRM:
				side[k] = raw
		_pick()
		return dropped and Vector2i(ahead, behind) != was

	func _pick() -> void:
		ahead = _nearest(-1, ahead)
		behind = _nearest(1, behind)

	## The nearest slot on side `s`; the one shown now stays unless another is nearer by over TIE.
	func _nearest(s: int, now: int) -> int:
		var best := -1
		for k in SLOTS:
			if side[k] == s and is_finite(delta[k]) and (best < 0 or absf(delta[k]) < absf(delta[best])):
				best = k
		if now >= 0 and best >= 0 and side[now] == s and is_finite(delta[now]) and absf(delta[now]) <= absf(delta[best]) + TIE:
			return now
		return best

	## The shown slot's whole metres to the player (-1 when none).
	func metres(k: int) -> int:
		return roundi(absf(delta[k])) if k >= 0 and is_finite(delta[k]) else -1

	## The place of the same snapshot; the slot of the rival that answers the lead, -1 none.
	func settle_place(p: int) -> int:
		if p == _place_want:
			_place_seen += 1
		else:
			_place_want = p
			_place_seen = 1
		if _place_seen >= CONFIRM:
			place = p
		if place > 1:
			_armed = true
			if ahead >= 0:
				_last_ahead = ahead
		if lead_done or not _armed or place != 1 or _last_ahead < 0 or side[_last_ahead] != 1:
			return -1
		lead_done = true
		return _last_ahead


## A4: rival `k`'s name on the HUD [pl, en] (dialogue.json night_meet `rival_k`); the racers'
## own `name` strings, seeds and order stay as they were.
static func rival_name(k: int) -> Array:
	return DialogueTable.words("night_meet", "rival_%d" % k)


## A4: the gap line [pl, en] for the rival ahead and behind (a name [pl, en] or [] for none, the
## whole metres): "Z PRZODU Lena 18 m · Z TYŁU Darek 9 m". When both do not fit one line of the
## toast on a GAP_FIT_SCREEN screen in either language, only the nearer side (ahead on a tie).
## [] when neither side has a rival.
static func gap_line(front: Array, front_m: int, back: Array, back_m: int) -> Array:
	var f := DialogueTable.words("night_meet", "gap_front")
	var b := DialogueTable.words("night_meet", "gap_back")
	var out: Array = []
	for i in 2:
		var parts := PackedStringArray()
		if not front.is_empty():
			parts.append(str(f[i]) % [front[i], front_m])
		if not back.is_empty():
			parts.append(str(b[i]) % [back[i], back_m])
		out.append(" · ".join(parts))
	if front.is_empty() and back.is_empty():
		return []
	if front.is_empty() or back.is_empty() or (gap_fits(out[0]) and gap_fits(out[1])):
		return out
	return gap_line(front, front_m, [], 0) if front_m <= back_m else gap_line([], 0, back, back_m)


## A4: true when `text` stands in one line of the HUD's toast (hud.gd `_toast_now`: the title
## size, TOAST_W points) on the smallest screen, GAP_FIT_SCREEN.
static func gap_fits(text: String) -> bool:
	var pt: float = ScreenPoints.measure(GAP_FIT_SCREEN)["pt"]
	var size := maxi(1, roundi(UiKit.T_TITLE * pt))
	return ThemeDB.fallback_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x <= HINT_W * pt


## The questline's start on this map: a kerb on START's street near its point (searched in rings,
## as shisha.gd's kerb_named), {} when the map has no ground road there.
static func find_start(g: LaneGraph, org: Array) -> Dictionary:
	var q := Notebook.project(org, float(START["ll"][0]), float(START["ll"][1]))
	for r: float in [0.0, 15.0, 30.0, 45.0, 60.0]:
		for k in (1 if r == 0.0 else 12):
			var kerb := Rave.kerb_near(g, q + Vector2(r, 0).rotated(TAU * k / 12.0), 40.0)
			if not kerb.is_empty() and String(START["street"]) in String(kerb["street"]):
				return kerb
	return {}


## The drag strip on this map: the line START_AT m from `a` in the kerb lane, and the road's height
## every STRIP_STEP m along it (`heights`, from `from` m); {ok: false} without a road there.
static func find_strip(g: LaneGraph, _m: Node3D, org: Array) -> Dictionary:
	var a := Notebook.project(org, float(STRIP["a"][0]), float(STRIP["a"][1]))
	var b := Notebook.project(org, float(STRIP["b"][0]), float(STRIP["b"][1]))
	var dir := (b - a).normalized()
	var at := a + dir * START_AT
	var hit: Array = g.snap(at, 25.0, dir, false, false, true)
	if hit.is_empty() or graph_dir_ok(g, hit, dir) == false:
		return {"ok": false, "start": at}
	var e: int = hit[0]
	var s: float = hit[2]
	var lanes: int = g.e_lanes[e]
	var kerb := g.lane_offset(e, lanes - 1)
	var inner := g.lane_offset(e, lanes - 2) if lanes >= 2 else kerb - 3.4
	var line := g.point_at(e, s, kerb)
	var right := Vector2(-dir.y, dir.x)
	if (g.point_at(e, s, kerb + 1.0) - line).dot(right) < 0.0:
		right = -right
	var heights := PackedFloat32Array()
	var y := g.height(e, s)
	var along := -START_AT
	while along <= QUARTER + START_AT:
		var p := line + dir * along
		var under: Array = g.snap(p, 8.0, dir, false, false, true)
		if not under.is_empty():
			y = g.surface(int(under[0]), p)
		heights.append(y)
		along += STRIP_STEP
	return {"ok": (b - a).length() >= START_AT + QUARTER + 60.0, "a": a, "dir": dir, "right": right, "start": line,
			"lane_gap": absf(kerb - inner), "e": e, "length": (b - a).length(), "heights": heights, "from": -START_AT}


static func graph_dir_ok(g: LaneGraph, hit: Array, dir: Vector2) -> bool:
	return g.direction(int(hit[0]), float(hit[2])).dot(dir) > 0.9


## A point on the strip: `s` m past the line, `lat` m to the right of the player's lane.
func strip_at(s: float, lat := 0.0) -> Vector3:
	var p: Vector2 = strip["start"] + strip["dir"] * s + strip["right"] * lat
	return Vector3(p.x, _strip_height(s, p), p.y)


## The road's height `s` m past the line (the deck's, held past the samples' ends).
func _strip_height(s: float, p: Vector2) -> float:
	var heights: PackedFloat32Array = strip.get("heights", PackedFloat32Array())
	if heights.is_empty():
		return _terrain(p.x, p.y)
	var k := clampf((s - float(strip["from"])) / STRIP_STEP, 0.0, heights.size() - 1.0)
	var i := mini(int(k), heights.size() - 2)
	return lerpf(heights[i], heights[i + 1], k - i)


func strip_yaw() -> float:
	var d: Vector2 = strip["dir"]
	return atan2(-d.x, -d.y)


## The start gate over both lanes at the line (built the first time).
func _show_gate(on: bool) -> void:
	if _gate == null or not bool(strip.get("ok", false)):
		return
	if on and _gate.mesh == null:
		_gate.mesh = gate_mesh(STRIP_GATE_W)
	if on:
		_gate.global_transform = Transform3D(Basis(Vector3.UP, strip_yaw()), strip_at(0.0, -float(strip["lane_gap"]) * 0.5))
	_gate.visible = on


# --- the meshes -------------------------------------------------------------------------------

const SHOW_MODELS := ["bawarka", "porsze", "skajlajner", "show_a", "show_b"]
const BAWARKA_SIZE := Vector3(1.8, 1.45, 4.6)
const PORSZE_SIZE := Vector3(1.85, 1.3, 4.4)
const PORSZE_EYE_UV := Vector2(0.85, 0.55)
const PORSZE_EYE_LIFT := 0.036
const PORSZE_DUCKTAIL_TIP := Vector2(2.14, 1.05)  # z, y
static var _car_meshes: Dictionary[String, ArrayMesh] = {}


static func car_profile(kind: String) -> Dictionary:
	var p: Dictionary
	match kind:
		"bawarka":
			p = Models.spec("saloon")
			p.merge({"W": 0.894, "gw0": 0.81, "gw1": 0.75, "roof_z0": -0.32, "roof_z1": 0.76,
					"cowl_z": -0.86, "nose_in": 0.075, "front_inset": 0.024, "rear_inset": 0.045,
					"split_grille": true}, true)
		"porsze":
			p = Models.spec("coupe")
			p.merge({"W": 0.919, "front_inset": 0.23, "rear_inset": 0.14, "nose_in": 0.32,
					"nose": 0.76, "roof_z0": -0.02, "roof_z1": 0.84, "belt_z": 1.84,
					"tail_y": 0.9, "gw1": 0.61}, true)
		"skajlajner":
			p = Models.spec("coupe")
			p.merge({"L": 4.6, "roof_y": 1.27, "belt_z": 1.58, "roof_z1": 0.72,
					"nose_in": 0.08, "tail_in": 0.06, "bump_r": 0.53}, true)
		"show_a":
			p = Models.spec("hatch")
			p.merge({"roof_z1": 1.32, "belt_z": 1.56, "front_inset": 0.10, "rear_inset": 0.06}, true)
		_:
			p = Models.spec("saloon")
	return p


static func car_signal_anchors(kind: String) -> Dictionary:
	if kind != "bawarka" and kind != "porsze":
		return {}
	var p := car_profile(kind)
	var anchors := Models.sport_signal_anchors(p)
	if kind == "porsze":
		var lower := Models._lower(p)
		var nose := Models.Shape.new().edge_face(lower, Models.sport_widths(lower, p), 1)
		anchors["head"] = Models.Shape.face_point(nose, PORSZE_EYE_UV, PORSZE_EYE_LIFT)
		anchors["high"] = Vector3(0, PORSZE_DUCKTAIL_TIP.y - 0.04, PORSZE_DUCKTAIL_TIP.x + 0.012)
	return anchors


static func car_mesh(kind: String, rich: bool = Models.rich_road) -> ArrayMesh:
	if kind not in SHOW_MODELS:
		kind = "show_b"
	var key := kind + ("_rich" if rich else "_lean")
	if not _car_meshes.has(key):
		_car_meshes[key] = _build_car(kind, rich)
	return _car_meshes[key]


static func _build_car(kind: String, rich: bool) -> ArrayMesh:
	var s := Models.Shape.new()
	var p := car_profile(kind)
	var lower := Models._lower(p)
	var widths := Models.sport_widths(lower, p)
	var roof := s.edge_face(Models.sport_house(p), Models.sport_house_widths(p), 1)
	var dark := Models.fin(Color("#22232d"))
	match kind:
		"bawarka":
			Models.sport_body(s, p, Models.fin(Color("#273b61")), Models.fin(Color("#151e36")),
					Models.fin(Color("#101624")), rich)
			var nose := s.edge_face(lower, widths, 1)
			var surround := Models.fin(Color("#a3abb9"))
			for u: Vector2 in [Vector2(0.31, 0.474), Vector2(0.526, 0.69)]:
				s.pane(nose, u.x, u.y, 0.30, 0.79, dark, 0.009)
				s.pane(nose, u.x, u.y, 0.30, 0.36, surround, 0.021)
				s.pane(nose, u.x, u.y, 0.72, 0.79, surround, 0.021)
				s.pane(nose, u.x, u.x + 0.016, 0.36, 0.72, surround, 0.021)
				s.pane(nose, u.y - 0.016, u.y, 0.36, 0.72, surround, 0.021)
			s.loft(PackedVector2Array([Vector2(-2.22, 0.26), Vector2(-2.295, 0.35),
					Vector2(-2.27, 0.42), Vector2(-2.17, 0.34)]),
					PackedFloat32Array([0.72, 0.77, 0.79, 0.75]),
					[dark, dark, Models.fin(Color("#455572")), null], dark)
			for side: float in [-1, 1]:
				var x := widths[2] * side
				s.quad(Vector3(x - side * 0.003, 0.74, -1.3), Vector3(x - side * 0.003, 0.74, 1.06),
						Vector3(x + side * 0.01, 0.91, 1.06), Vector3(x + side * 0.01, 0.91, -1.04),
						Models.fin(Color("#3a537d")), Vector3.RIGHT * side)
			var bonnet := s.edge_face(lower, widths, 2)
			var stripes := [Color("#39a6e7"), Color("#525eef"), Color("#f45b70")]
			for i in 3:
				var u := 0.09 + i * 0.126
				var v := 0.05 + i * 0.14
				var stripe := Models.fin(stripes[i])
				s.pane_quad(bonnet, Vector2(u, v), Vector2(u + 0.106, v),
						Vector2(u + 0.17, 0.94), Vector2(u + 0.064, 0.94), stripe)
				s.pane(roof, u + 0.035, u + 0.15, 0.04, 0.95 - i * 0.14, stripe, 0.006)
		"porsze":
			var silver := Models.fin(Color("#d1d8df"))
			Models.sport_body(s, p, silver, silver, Models.fin(Color("#293944")), rich, true)
			s.loft(PackedVector2Array([Vector2(1.93, 0.90), Vector2(2.06, 1.05), PORSZE_DUCKTAIL_TIP,
					Vector2(PORSZE_DUCKTAIL_TIP.x, 0.90)]), PackedFloat32Array([0.64, 0.78, 0.78, 0.75]),
					[silver, silver, silver, dark], silver)
			var nose := s.edge_face(lower, widths, 1)
			var out := Models.Shape.face_normal(nose)
			for u: float in [1.0 - PORSZE_EYE_UV.x, PORSZE_EYE_UV.x]:
				var eye := Models.Shape.face_point(nose, Vector2(u, PORSZE_EYE_UV.y), PORSZE_EYE_LIFT)
				Models.sport_disc(s, eye, out, 0.202, 0.018, Models.fin(Color("#909ca9")),
						Models.fin(Color("#fff6d8"), Models.HEAD_LAMP), 0.76, 0.041)
		"skajlajner":
			var steel := Models.fin(Color("#383145"))
			var violet := Models.fin(Color("#a76bfa"))
			Models.sport_body(s, p, steel, dark, Models.fin(Color("#161322")), rich, false, true)
			for side: float in [-1, 1]:
				s.side_rect(side * (widths[2] + 0.004), side, 0.27, 0.50, -1.11, 1.10, violet)
				var u := Vector2(0.03, 0.20) if side < 0 else Vector2(0.80, 0.97)
				s.pane(s.edge_face(lower, widths, 4), u.x, u.y, 0.02, 0.94, violet, 0.006)
			var back := s.edge_face(lower, widths, 5)
			s.pane(back, 0.02, 0.98, 0.09, 0.95, dark, 0.006)
			for u: float in [0.10, 0.28, 0.72, 0.90]:
				var tail := Models.Shape.face_point(back, Vector2(u, 0.53), 0.012)
				Models.sport_disc(s, tail, Models.Shape.face_normal(back), 0.14, 0.0,
						[], Models.fin(Color("#ff5f64"), Models.TAIL_LAMP))
			Models.sport_wing(s, 2.03, 0.9, 1.37, 1.88, dark)
			Models.sport_endplates(s, 2.03, 1.37, 1.88, violet)
		"show_a":
			var lime := Models.fin(Color("#c5fa3f"))
			Models.sport_body(s, p, lime, dark, Models.fin(Color("#283727")), rich)
			s.loft(PackedVector2Array([Vector2(1.15, 1.475), Vector2(1.36, 1.60), Vector2(1.68, 1.60),
					Vector2(1.57, 1.48)]), PackedFloat32Array([0.68, 0.77, 0.83, 0.78]),
					[dark, lime, dark, dark], dark)
			var bonnet := s.edge_face(lower, widths, 2)
			for u: Vector2 in [Vector2(0.19, 0.37), Vector2(0.63, 0.81)]:
				s.pane(bonnet, u.x, u.y, 0.28, 0.72, dark, 0.008)
		_:
			var orange := Models.fin(Color("#ff8a22"))
			Models.sport_body(s, p, orange, orange, Models.fin(Color("#332b31")), rich)
			var z := float(p["L"]) * 0.5 - 0.32
			Models.sport_wing(s, z, p["tail_y"], 1.29, 1.76, dark)
			Models.sport_endplates(s, z, 1.29, 1.76, dark)
			s.pane([Vector3(-0.88, 1.345, z - 0.20), Vector3(0.88, 1.345, z - 0.20),
					Vector3(0.88, 1.345, z + 0.20), Vector3(-0.88, 1.345, z + 0.20), Vector3.UP],
					0.16, 0.84, 0.03, 0.97, orange, 0.002)
			for side: float in [-1, 1]:
				s.side_rect(side * (widths[2] + 0.004), side, 0.31, 0.44, -1.08, 1.03, dark)
	return s.mesh(true)


## The drag's start gate (F 2026-11-08), `width` m across the two lanes, the line at z 0, the cars
## coming from +z: a chequered line on the road, two posts, a lit club-red banner with a chequered
## band each side, and a small tree of lights between the lanes. One surface.
static func gate_mesh(width: float) -> ArrayMesh:
	var s := Models.Shape.new()
	var white := Models.fin(Color("#f2f2f2"))
	var black := Models.fin(Color("#151517"))
	var n := maxi(4, int(width / 0.5))
	var sq := width / float(n)
	for i in n:
		for row in 2:
			var col := white if (i + row) % 2 == 0 else black
			s.box(Vector3(-width * 0.5 + sq * (i + 0.5), 0.03, (row - 0.5) * sq), Vector3(sq, 0.03, sq), col)
	var post := Models.fin(Color("#2a2a30"))
	for sg: float in [-1.0, 1.0]:
		s.box(Vector3(sg * (width * 0.5 + 0.45), GATE_H * 0.5, 0.0), Vector3(0.4, GATE_H, 0.4), post)
	s.box(Vector3(0.0, GATE_H - 0.8, 0.0), Vector3(width + 1.4, 1.6, 0.34), Models.fin(COLOUR, Models.LIT_SIGN))
	var m := maxi(6, int((width + 1.2) / 0.7))
	var bs := (width + 1.2) / float(m)
	for i in m:
		for row in 2:
			var col := white if (i + row) % 2 == 0 else black
			for face: float in [-1.0, 1.0]:
				s.box(Vector3(-(width + 1.2) * 0.5 + bs * (i + 0.5), GATE_H - 0.35 - row * bs * 0.9, face * 0.18),
						Vector3(bs, bs * 0.9, 0.02), col)
	s.box(Vector3(0.0, 0.8, 0.6), Vector3(0.22, 1.6, 0.22), post)
	for k in 3:
		s.box(Vector3(0.0, 1.75 + k * 0.3, 0.6), Vector3(0.34, 0.22, 0.3), Models.fin(Color("#ffb21e"), Models.LIT_SIGN))
	s.box(Vector3(0.0, 2.65, 0.6), Vector3(0.34, 0.22, 0.3), Models.fin(Color("#3cff6a"), Models.LIT_SIGN))
	return s.mesh()


## The donut marks: two rings of tyre marks (the rear wheels' tracks) and a few loose loops, flat
## on the ground (the skids' colour and depth bias: one surface).
static func marks_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var loops := [[DONUT_R - 0.8, Vector2.ZERO], [DONUT_R + 0.8, Vector2.ZERO], [DONUT_R - 0.5, Vector2(0.7, -0.4)],
			[DONUT_R + 0.4, Vector2(-0.6, 0.5)], [DONUT_R + 1.1, Vector2(0.3, 0.8)]]
	var n := 40
	for l: Array in loops:
		var r: float = l[0]
		var c: Vector2 = l[1]
		for i in n:
			var a0 := TAU * i / n
			var a1 := TAU * (i + 1) / n
			var q := [Vector3(c.x + cos(a0) * (r - 0.13), 0, c.y + sin(a0) * (r - 0.13)), Vector3(c.x + cos(a1) * (r - 0.13), 0, c.y + sin(a1) * (r - 0.13)),
					Vector3(c.x + cos(a1) * (r + 0.13), 0, c.y + sin(a1) * (r + 0.13)), Vector3(c.x + cos(a0) * (r + 0.13), 0, c.y + sin(a0) * (r + 0.13))]
			for k in [0, 2, 1, 0, 3, 2]:
				st.set_color(Color("#2f3135"))
				st.set_normal(Vector3.UP)
				st.set_uv(Vector2(0.45, 7.0))
				st.add_vertex(q[k])
	return st.commit()


func _car_node(kind: String) -> Node3D:
	var node := Node3D.new()
	node.name = kind
	var mi := MeshInstance3D.new()
	if traffic is Traffic:
		traffic.bind_body_detail(mi, func(rich: bool) -> ArrayMesh: return car_mesh(kind, rich))
	else:
		mi.mesh = car_mesh(kind)
	mi.material_override = Models.material()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_child(mi)
	var beams := MeshInstance3D.new()
	beams.mesh = Models.headlight_pools(float(car_profile(kind)["L"]) * 0.5, 0.6, 13.0, true, 0.42, null, true)
	beams.material_override = Models.glow_material()
	beams.set_instance_shader_parameter(&"soft_fan", true)
	beams.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_child(beams)
	node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	node.visible = false
	return node


func _build_scene() -> void:
	_marks = MeshInstance3D.new()
	_marks.name = "Marks"
	_marks.mesh = marks_mesh()
	if flat_mat != null:
		_marks.material_override = flat_mat
	_marks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_marks.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_scene.add_child(_marks)
	# Smoke: grey puffs, alpha per instance.
	var smat := StandardMaterial3D.new()
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.vertex_color_use_as_albedo = true
	smat.albedo_color = Color(0.85, 0.85, 0.88, 1.0)
	var puff := SphereMesh.new()
	puff.radius = 0.9
	puff.height = 1.4
	puff.radial_segments = 8
	puff.rings = 4
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = puff
	mm.instance_count = SMOKE
	_smoke = MultiMeshInstance3D.new()
	_smoke.name = "Smoke"
	_smoke.multimesh = mm
	_smoke.material_override = smat
	_smoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_smoke.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_scene.add_child(_smoke)
	_smoke_t.resize(SMOKE)
	_smoke_t.fill(99.0)
	_smoke_at.resize(SMOKE)
	for i in SMOKE:
		mm.set_instance_color(i, Color(1, 1, 1, 0))
	# Neon under the cars: one glow slab per car (ring cars, Darek, Lena).
	var slab := BoxMesh.new()
	slab.size = Vector3(2.4, 0.04, 4.8)
	var gm := MultiMesh.new()
	gm.transform_format = MultiMesh.TRANSFORM_3D
	gm.use_colors = true
	gm.mesh = slab
	gm.instance_count = GLOWS.size()
	_glow = MultiMeshInstance3D.new()
	_glow.name = "Underglow"
	_glow.multimesh = gm
	_glow.material_override = Models.glow_material()
	_glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_glow.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_scene.add_child(_glow)
	# The crowd.
	var cmat := Models.material().duplicate() as ShaderMaterial
	cmat.set_shader_parameter("walk", 0.0)
	var cm := MultiMesh.new()
	cm.transform_format = MultiMesh.TRANSFORM_3D
	cm.use_custom_data = true
	InstanceBuffers.prepare(cm)
	cm.mesh = Models.person_mesh()
	cm.instance_count = CROWD
	InstanceBuffers.whiten(cm)
	var crng := RandomNumberGenerator.new()
	crng.seed = 4021
	var clothes := [Color("#1a1a1e"), Color("#2b2b33"), Color("#3a3a46"), Color("#ff3d6e"), Color("#38f6ff"), Color("#f2f2f2"), Color("#141416")]
	for i in CROWD:
		var c: Color = clothes[crng.randi() % clothes.size()]
		cm.set_instance_custom_data(i, Color(c.r, c.g, c.b, float(crng.randi() % 4) / 4.0))
	_crowd = MultiMeshInstance3D.new()
	_crowd.name = "Crowd"
	_crowd.multimesh = cm
	_crowd.material_override = cmat
	_crowd.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_crowd.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_scene.add_child(_crowd)
	var world := _scene.get_parent()
	_bawarka = _car_node("bawarka")
	_porsze = _car_node("porsze")
	_skajlajner = _car_node("skajlajner")
	for k: String in ["show_a", "show_b"]:
		var n := _car_node(k)
		_show_cars.append(n)
	for n: Node3D in [_bawarka, _porsze, _skajlajner] + _show_cars:
		world.add_child(n)
	_tree = DragTree.new()
	_tree.name = "DragTree"
	_tree.visible = false
	_tacho = DragTacho.new()
	_tacho.name = "DragTacho"
	_tacho.visible = false
	_tacho.shift.connect(func() -> void:
		if stage == Stage.DRAG:
			_shift_pressed())
	if hud != null:
		hud.add_child(_tree)
		hud.add_child(_tacho)
	var disc := CylinderMesh.new()
	disc.top_radius = 3.6
	disc.bottom_radius = 3.6
	disc.height = 0.03
	disc.radial_segments = 16
	disc.rings = 1
	var fm := MultiMesh.new()
	fm.transform_format = MultiMesh.TRANSFORM_3D
	fm.use_colors = true
	fm.mesh = disc
	fm.instance_count = CORDON
	_flash = MultiMeshInstance3D.new()
	_flash.name = "CordonFlash"
	_flash.multimesh = fm
	_flash.material_override = Models.glow_material()
	_flash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_flash.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_flash.visible = false
	world.add_child(_flash)
	var pm := MultiMesh.new()
	pm.transform_format = MultiMesh.TRANSFORM_3D
	pm.use_colors = true
	pm.mesh = disc
	pm.instance_count = 1
	_pool = MultiMeshInstance3D.new()
	_pool.name = "SearchPool"
	_pool.multimesh = pm
	_pool.material_override = Models.glow_material()
	_pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_pool.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_pool.visible = false
	world.add_child(_pool)
	_gate = MeshInstance3D.new()
	_gate.name = "DragGate"
	_gate.material_override = Models.material()
	_gate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_gate.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_gate.visible = false
	world.add_child(_gate)


## The tree of lights over the screen's top middle: three ambers, a green, and red for FALSTART;
## beside it the count as a big number (3, 2, 1, START!) in the middle of the screen.
class DragTree extends Control:
	## How many ambers are lit (0-3), green, red.
	var ambers := 0
	var green := false
	var red := false
	## Seconds since green (START! shows for a moment).
	var since_green := 0.0
	## The launch's word shown in START!'s place (street_meet `_launch`), and its colour.
	var word := ""
	var word_colour := Color("#3cff6a")

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		# The offsets too (F 2026-11-08: with the anchors alone the control stayed 0 × 0 under the
		# HUD's CanvasLayer and the tree drew as a sliver in the top-left corner).
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	## The big word now: "3", "2", "1", "START!", "FALSTART" or "".
	func count_text() -> String:
		if red:
			return "FALSTART"
		if green:
			return ("START!" if word == "" else word) if since_green < 1.3 else ""
		return ["", "3", "2", "1"][clampi(ambers, 0, 3)]

	func _draw() -> void:
		if size.y < 50.0:
			return
		var r := clampf(size.y * 0.03, 10.0, 40.0)
		var cx := size.x * 0.5
		var y0 := size.y * 0.12
		var x0 := cx - size.y * 0.32
		draw_rect(Rect2(x0 - r * 1.6, y0 - r * 1.6, r * 3.2, r * 11.6), Color(0.05, 0.05, 0.06, 0.82))
		for k in 3:
			var on := ambers > k
			draw_circle(Vector2(x0, y0 + k * r * 2.6), r, Color("#ffb21e") if on else Color("#3a2c12"))
		draw_circle(Vector2(x0, y0 + 3 * r * 2.6), r, Color("#3cff6a") if green else (Color("#ff2a2a") if red else Color("#123a1c")))
		var word := count_text()
		if word == "":
			return
		var font := get_theme_default_font()
		var fs := int(size.y * (0.2 if word.length() <= 1 else 0.11))
		var col := (word_colour if word != "" else Color("#3cff6a")) if green else (Color("#ff2a2a") if red else Color("#ffb21e"))
		var w := font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var at := Vector2(cx - w * 0.5, size.y * 0.42 + fs * 0.35)
		draw_string_outline(font, at, word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, maxi(4, fs / 9), Color(0.03, 0.03, 0.04, 0.9))
		draw_string(font, at, word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)


## The drag's manual gearbox (F 2026-11-08): a rev counter with the current shift grade, needle,
## gear and speed. A tap off the HUD buttons shifts up (a second finger, the gas held);
## the context button (keyboard, pad A) still does too.
class DragTacho extends Control:
	signal shift
	## The needle: the speed over the gear's cap (0-1), the gear (0-based), gears in all, km/h.
	var k := 0.0
	var gear := 0
	var gears := 4
	var kmh := 0.0
	## Show / green from the street_meet constants (shares of the gear's cap).
	var show_at := 0.82
	var green_at := 0.96
	## Grade a tap receives at the displayed sample.
	var grade := "early"
	## On the line: the launch zone (shares of the rev range) shown instead of the shift zones.
	var staging := false
	var launch := Vector2(0.55, 0.78)
	var _t := 0.0
	var _touch_hint: Label

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		# The offsets too (F 2026-11-08: with the anchors alone the control stayed 0 × 0 under the
		# HUD's CanvasLayer and the tree drew as a sliver in the top-left corner).
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_touch_hint = Label.new()
		_touch_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_touch_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_touch_hint.add_theme_color_override("font_outline_color", Color(0.03, 0.03, 0.04, 0.9))
		_touch_hint.add_theme_constant_override("outline_size", 4)
		_touch_hint.hide()
		add_child(_touch_hint)
		resized.connect(_layout_touch_hint)
		_layout_touch_hint()

	## An independent label keeps the instruction in place through the dial's grade changes.
	func show_touch_hint(on: bool) -> void:
		if on:
			var words := DialogueTable.words("night_meet", "drag_touch_shift")
			_touch_hint.text = Lang.pick(words[0], words[1])
		_touch_hint.visible = on

	func _layout_touch_hint() -> void:
		var r := radius()
		_touch_hint.add_theme_font_size_override("font_size", roundi(r * 0.18))
		_touch_hint.position = Vector2(0.0, centre().y - r * 1.55)
		_touch_hint.size.x = size.x

	func radius() -> float:
		return clampf(size.y * 0.15, 64.0, 200.0)

	func centre() -> Vector2:
		return Vector2(size.x * 0.5, size.y - radius() * 1.12)

	## The needle's share of the dial for a share `x` of the gear's cap (1000 rpm at rest, 8000 at
	## the cap, the dial to 9000).
	static func dial(x: float) -> float:
		return (1000.0 + 7000.0 * clampf(x, 0.0, 1.1)) / 9000.0

	## Needle bounce on the limiter is disabled in Calm.
	func limiter_offset() -> float:
		return 0.012 * sin(_t * 70.0) + 0.015 if k >= 0.995 and not Access.calm else 0.0

	func _process(dt: float) -> void:
		if visible:
			_t += dt
			queue_redraw()

	func _input(event: InputEvent) -> void:
		if not is_visible_in_tree() or staging or gear >= gears - 1:
			return
		if event is InputEventScreenTouch and event.pressed:
			var controls := get_parent()
			if controls.has_method("allows_drag_shift_touch") and controls.allows_drag_shift_touch(event.position):
				get_viewport().set_input_as_handled()
				shift.emit()

	func _arc(c: Vector2, r: float, f0: float, f1: float, w: float, col: Color) -> void:
		var a0 := deg_to_rad(135.0) + deg_to_rad(270.0) * f0
		var a1 := deg_to_rad(135.0) + deg_to_rad(270.0) * f1
		draw_arc(c, r, a0, a1, maxi(4, int(48.0 * (f1 - f0))), col, w, true)

	func _draw() -> void:
		if size.y < 50.0:
			return
		var r := radius()
		var c := centre()
		var top := gear >= gears - 1
		var phase := grade
		var in_green := not top and not staging and phase == "perfect"
		var late := not top and not staging and phase == "late"
		var limiter_red := late and (Access.calm or fmod(_t, 0.2) < 0.1)
		var shift_colour := Color(1, 1, 1, 0.75)
		if in_green:
			shift_colour = Color("#3cff6a")
		elif limiter_red:
			shift_colour = Color("#ff2a2a")
		draw_circle(c, r * 1.08, Color(0.04, 0.04, 0.05, 0.86))
		var w := r * 0.13
		_arc(c, r * 0.9, 0.0, 1.0, w, Color(1, 1, 1, 0.14))
		if staging:
			var in_l := k >= launch.x and k <= launch.y
			_arc(c, r * 0.9, dial(launch.x), dial(launch.y), w * (1.35 if in_l else 1.0), Color("#38f6ff"))
		elif not top:
			_arc(c, r * 0.9, dial(show_at), dial(green_at), w, Color("#ffb21e"))
			_arc(c, r * 0.9, dial(green_at), dial(1.0), w * (1.35 if in_green else 1.0), shift_colour)
		_arc(c, r * 0.9, dial(1.0), 1.0, w, Color("#ff2a2a"))
		var font := get_theme_default_font()
		for n in 10:
			var a := deg_to_rad(135.0) + deg_to_rad(270.0) * n / 9.0
			var dir := Vector2(cos(a), sin(a))
			draw_line(c + dir * r * 0.72, c + dir * r * 0.8, Color(1, 1, 1, 0.7), maxf(2.0, r * 0.02))
			var fs := int(r * 0.13)
			var tw := font.get_string_size(str(n), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			draw_string(font, c + dir * r * 0.6 + Vector2(-tw * 0.5, fs * 0.35), str(n), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1, 1, 1, 0.6))
		var f := dial(k) + (0.0 if staging else limiter_offset())
		var a := deg_to_rad(135.0) + deg_to_rad(270.0) * f
		var nd := Vector2(cos(a), sin(a))
		draw_line(c - nd * r * 0.12, c + nd * r * 0.86, Color("#ff3d6e"), maxf(3.0, r * 0.045), true)
		draw_circle(c, r * 0.24, Color(0.1, 0.1, 0.12))
		var g := str(gear + 1)
		var gs := int(r * 0.42)
		var gw := font.get_string_size(g, HORIZONTAL_ALIGNMENT_LEFT, -1, gs).x
		draw_string(font, c + Vector2(-gw * 0.5, gs * 0.36), g, HORIZONTAL_ALIGNMENT_LEFT, -1, gs, Color("#3cff6a") if in_green else Color.WHITE)
		var sp := "%d km/h" % roundi(kmh)
		var ss := int(r * 0.13)
		var sw := font.get_string_size(sp, HORIZONTAL_ALIGNMENT_LEFT, -1, ss).x
		draw_string(font, c + Vector2(-sw * 0.5, r * 0.5), sp, HORIZONTAL_ALIGNMENT_LEFT, -1, ss, Color(1, 1, 1, 0.8))
		# PT-50: the shift word only from the yellow.
		if (top or phase == "early") and not staging:
			return
		var word := Lang.pick("BIEG ⬆", "SHIFT ⬆")
		if staging:
			word = Lang.pick("GAZ: OBROTY W NIEBIESKIM", "GAS: REVS IN THE BLUE")
		elif in_green:
			word = Lang.pick("BIEG ⬆ TERAZ!", "SHIFT ⬆ NOW!")
		elif phase == "good":
			word = Lang.pick("BIEG ⬆ DOBRZE", "SHIFT ⬆ GOOD")
		elif late:
			word = Lang.pick("BIEG ⬆ ZA PÓŹNO", "SHIFT ⬆ LATE")
		var ws := int(r * 0.2)
		var ww := font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, ws).x
		draw_string_outline(font, c + Vector2(-ww * 0.5, -r * 1.16), word, HORIZONTAL_ALIGNMENT_LEFT, -1, ws, maxi(3, ws / 6), Color(0.03, 0.03, 0.04, 0.9))
		draw_string(font, c + Vector2(-ww * 0.5, -r * 1.16), word, HORIZONTAL_ALIGNMENT_LEFT, -1, ws, shift_colour)


# --- the frame ------------------------------------------------------------------------------

func _process(dt: float) -> void:
	if dt <= 0.0:
		return
	var t0 := Time.get_ticks_usec()
	if _scene.visible and (_drifting or _crowd_run > 0.0):
		_scene_frame(dt)
	if not _racers.is_empty() and (not _stadium_cast or _tandem or not _ring_late.is_empty()):
		_glides(dt)
		_racer_dots()
	if _race != null:
		var race_t0 := Time.get_ticks_usec()
		var finish_place := _race_frame(dt)
		race_most_usec = maxi(race_most_usec, Time.get_ticks_usec() - race_t0)
		if finish_place > 0:
			_race_done(finish_place)
	if not _cordon.is_empty():
		_cordon_frame(dt)
	if _search_t >= 0.0:
		_search_frame(dt)
	if not _show_profile.is_empty():
		_show_frame(dt)
	if stage == Stage.LINE or stage == Stage.DRAG:
		_drag_frame(dt)
	super._process(dt)
	if stage == Stage.MEET or stage == Stage.MEET2:
		_meet_frame(dt)
	spent_usec += Time.get_ticks_usec() - t0


## Every frame, in every phase: the quarter-second step. On it the car is read, the cordon is
## let go once the player is away, and while idle Darek's own call clock counts (the kit's call
## clock is not his).
func _tick(dt: float) -> void:
	_due = 0.0
	_step_t += dt
	if _step_t < TICK:
		return
	_due = _step_t
	_step_t = 0.0
	if not _parked_to_release.is_empty():
		_release_parked()
	var v: Array = vehicle.call() if vehicle.is_valid() else [Vector3.ZERO, 0.0, false]
	_at = v[0]
	_kmh = v[1]
	_airborne = v[2]
	if stage != Stage.NONE:
		_night_t += _due
		_mandat_poll()
	if _search_t >= 0.0:
		_search_check()
	if not _ring_late.is_empty():
		var c2: Vector3 = meets[1]["at"]
		_ring_late_step(Vector2(_at.x - c2.x, _at.z - c2.z).length() < MEET_R)
	if _stadium_cast and not _tandem:
		_stadium_leave()
	if stage == Stage.DRAG:
		_drag_touch_hint()
	if not _cordon.is_empty():
		var c0: Vector3 = (_cordon[0]["to"] as Vector3)
		var raiding := stage == Stage.RAID or stage == Stage.RAID2
		_cordon_t += _due
		if _cordon_t > PIN_AFTER + CORDON_HOLD:
			_cordon_leave(true)
		elif _cordon_leaving or Vector2(_at.x, _at.z).distance_to(Vector2(c0.x, c0.z)) > CORDON_GONE or not raiding:
			_cordon_leaving = true
			_cordon_leave()
	# By day too (game_time.gd `by_day`, F 2026-11-19): a yes jumps the clock (`run_hours`).
	if phase == Phase.IDLE and auto and _free() and (force or GameTime.may_call(NIGHT_HOURS, _hour())):
		call_in -= _due
		# Not again straight after its own call while another's waits (TD-3's variety): retry.
		if call_in <= 0.0 and not (_ring_turn() and ring()):
			call_in = RETRY


## The kit's session clock is not Darek's: see `_tick`.
func _idle_tick(_dt: float) -> void:
	pass


## The run's slow part, every TICK s while no card of its own is up.
func _run_tick(_dt: float) -> void:
	if _due <= 0.0:
		return
	match stage:
		Stage.TO_MEET:
			var m: Dictionary = meets[meet_i]
			if not _airborne and (meet_i == 1 or _gap_distance(_at) <= MEET_APPROACH_R):
				_approach_talk()
			if _crowd_due > 0 and meet_i == 1 and not _airborne and _gap_distance(_at) <= MEET_APPROACH_R:
				_crowd_react()
			var name_words: Array = m["name"]
			var name_title := Lang.pick(str(name_words[0]), str(name_words[1])).to_upper()
			_status("%s · SPOT" % name_title, "Stań w luce między autami", "Park in the gap between the cars",
					_at, m["gap"], COLOUR)
			if _arrived(_due, _at, _kmh, m["gap"], MEET_R):
				if meet_i == 0 and _night_t <= _punctual:
					_pot_add(POT_ON_TIME, "NA CZAS", "ON TIME")
				_start_meet(meet_i)
		Stage.RAID, Stage.RAID2:
			_t_raid(_due)
		Stage.RACE:
			_race_status()
		Stage.TO_DRAG, Stage.WATCH:
			var line_at := strip_at(0.0)
			var distance := Vector2(_at.x, _at.z).distance_to(Vector2(line_at.x, line_at.z))
			if absf(_at.y - line_at.y) > STRIP_LEVEL * 2.0:
				distance = INF  # on the road under the flyover
			if stage == Stage.TO_DRAG and not _airborne and distance <= DRAG_APPROACH_R:
				_watch()
			if stage == Stage.WATCH:
				if _button_needed() and not hud.pill_shown("drag"):
					hud.show_pill("START DRAG", "START DRAG", "drag")
				elif not _button_needed() and hud.pill_shown("drag"):
					hud.hide_pill()
			# Keep the stage's automatic status toast from taking the search objective's slot.
			var hint := "" if _search_t >= 0.0 else "Wjedź powoli na linię pod bramą"
			var hint_en := "" if _search_t >= 0.0 else "Drive slowly onto the line under the gate"
			_status("%s · DRAG" % STRIP["short"], hint, hint_en,
					_at, line_at, COLOUR)
			if stage == Stage.WATCH and not _airborne and distance <= LINE_R and _kmh <= STAGE_KMH:
				_stage()


func _hour() -> float:
	var c: Dictionary = calendar.call() if calendar.is_valid() else {"hour": 23.0}
	return float(c.get("hour", 23.0))


func _free() -> bool:
	return free_now.is_valid() and bool(free_now.call()) and _course_ready()


func _course_ready() -> bool:
	return meets.size() >= 2 and not meets[1]["finish"].is_empty() and bool(strip.get("ok", false))


## Keep the driver in the car through the meets, raids and races. An airborne pilot can land.
func grounded() -> Array:
	if stage not in [Stage.MEET, Stage.RAID, Stage.RACE, Stage.MEET2, Stage.RAID2,
			Stage.TO_DRAG, Stage.WATCH, Stage.LINE, Stage.DRAG] and not (stage == Stage.TO_MEET and meet_i == 1):
		return []
	if vehicle.is_valid() and bool(vehicle.call()[2]):
		return []
	return ["Wyścig jest dla aut", "This race is for cars"]


## The club's night is under way: JADĘ! said or met in person, until its last card closes.
func under_way() -> bool:
	return phase == Phase.RUN


## The arrow leads to the spot itself (its own height).
func target_position() -> Vector3:
	match stage:
		Stage.TO_MEET:
			return meets[meet_i]["gap"]
		Stage.RACE:
			return _race_goal()
		Stage.TO_DRAG, Stage.WATCH:
			return strip_at(0.0)
	return _target


## Where the race leads now: the gate until the player is through it, then the finish.
func _race_goal() -> Vector3:
	var finish: Dictionary = meets[1]["finish"]
	return finish["gate_at"] if _race != null and not _race.gate_passed else finish["at"]


func target_colour() -> Color:
	return PIN_COLOUR if stage == Stage.RACE else COLOUR


## No stop assist at the club's rings (there was none before the kit).
func stop_spot() -> Vector3:
	return Vector3.INF


func _status(title: String, hint: String, hint_en: String, at: Vector3, to: Vector3, tint: Color, badge := "", chase := false) -> void:
	var m := roundi(Vector2(at.x, at.z).distance_to(Vector2(to.x, to.z)))
	status(title, night_bar(), "%d m" % m, [hint, hint_en], _hold_t / HOLD, tint, badge, {}, chase)


## Which of the night's five beats (PIPS) a stage is.
static func beat_of(st: int) -> int:
	match st:
		Stage.TO_MEET, Stage.MEET:
			return 0
		Stage.RAID:
			return 1
		Stage.RACE:
			return 2
		Stage.MEET2, Stage.RAID2:
			return 3
		Stage.TO_DRAG, Stage.WATCH, Stage.LINE, Stage.DRAG, Stage.RESULT:
			return 4
	return 0


## The night bar (3.2): five pips, the beat under way lit, and the pot: "●●○○○ · 140 zł".
func night_bar() -> String:
	var b := beat_of(Stage.MEET2 if stage == Stage.TO_MEET and meet_i == 1 else stage)
	var bar := ""
	for i in PIPS:
		bar += "●" if i <= b else "○"
	return (_w("pot_bar")[0] as String) % [bar, pot]


## The night's words by key (dialogue.json "first_steps" group, keys pot_*): [Polish, English].
func _w(key: String) -> Array:
	return FirstSteps.words(key)


## Into the pot, with the word it shows in (a toast; the card sums it up).
func _pot_add(zl: int, pl: String, en: String) -> void:
	if zl <= 0:
		return
	pot += zl
	pot_parts.append([zl, pl, en])
	var w := _w("pot_add")
	# PT-64: a quest line (INFO), not an ambient toast, which the sirens toast and the chase dropped.
	hud.toast(str(w[0]) % [pl, zl], str(w[1]) % [en, zl], Messages.INFO)
	_log("pot +%d (%s) = %d" % [zl, en, pot])


## The joke notebook's last date and its count on that date.
func _cautions_now() -> Vector2i:
	if wallet != null and "cautions_day" in wallet:
		return Vector2i(wallet.cautions_day, wallet.cautions_today)
	return Vector2i.ZERO


## A caution written in the night halves the pot (MANDAT), once per caution; never to nothing by itself.
func _mandat_poll() -> void:
	if stage == Stage.NONE or stage == Stage.RESULT:
		return
	var c := _cautions_now()
	var is_new := c.y > 0 and (c.x != _cautions_seen.x or c.y > _cautions_seen.y)
	_cautions_seen = c
	if is_new and not _raid2_pursuit:
		_fine_pot()


## MANDAT: the pot halves (never to nothing by itself), with its toast.
func _fine_pot(raid_resolved := false) -> void:
	var was := pot
	if pot > 0:
		pot = maxi(pot / 2, 1)
		var w := _w("pot_fine")
		hud.toast(str(w[0]) % [was, pot], str(w[1]) % [was, pot])
		pot_parts.append([pot - was, "MANDAT", "FINE"])
		_log("mandat: pot %d -> %d" % [was, pot])
	if pot != was or raid_resolved:
		_save_stake(raid_resolved)


## Keep the stake and resume point together in the existing race or rematch checkpoint.
func _save_stake(raid_resolved: bool) -> void:
	if wallet == null:
		return
	if not wallet.meet_rematch().is_empty():
		wallet.set_meet_rematch(pot, _pot_halved)
	elif place > 0 and run_story == "meet" and cut_short():
		var after_raid: bool = raid_resolved or bool(wallet.meet_night().get("raid_resolved", false))
		wallet.set_meet_night(_night, place, pot, after_raid)
	else:
		return
	wallet.save()


func _arrived(dt: float, at: Vector3, kmh: float, to: Vector3, r: float) -> bool:
	if not _airborne and Vector2(at.x, at.z).distance_to(Vector2(to.x, to.z)) <= r and kmh < STOP_KMH:
		_hold_t += dt
	else:
		_hold_t = 0.0
	if _hold_t >= HOLD:
		_hold_t = 0.0
		return true
	return false


func _terrain(x: float, z: float) -> float:
	return map.terrain_height(x, z) if map != null and map.has_method("terrain_height") else 0.0


func _line(l: Array, seconds := 4.5) -> void:
	if dialogue == null or dialogue.bubbles == null:
		return
	var who := String(l[0])
	var anchor: Variant = car
	match who:
		FRIEND:
			anchor = _bawarka if _bawarka.visible else car
		DRIFTER:
			anchor = _porsze if _porsze.visible else car
		BOSS:
			anchor = _skajlajner if _skajlajner.visible else car
		_:
			if _crowd.visible and not _crowd_at.is_empty():
				anchor = _crowd_at[_rng.randi() % _crowd_at.size()] + _scene.position
	dialogue.bubbles.say(anchor, who, String(l[1]), String(l[2]), seconds, BUBBLE)


## A banner's timer belongs to this run, this drag attempt and this exact HUD show.
func _show_meet_banner(message: String, colour: Color, seconds := 0.0) -> void:
	hud.show_banner(message, colour)
	_banner_serial = int(hud.banner_serial)
	if seconds <= 0.0:
		return
	var run := run_serial
	var attempt := _drag_attempt
	var banner := _banner_serial
	get_tree().create_timer(seconds).timeout.connect(func() -> void:
		if phase == Phase.RUN and run == run_serial and attempt == _drag_attempt and banner == _banner_serial:
			_hide_meet_banner())


## Release the meet's banner without hiding a newer message from another HUD caller.
func _hide_meet_banner() -> void:
	if hud != null and _banner_serial == int(hud.banner_serial):
		hud.hide_banner()
	_banner_serial = -1


# --- the call ---------------------------------------------------------------------------------

## The phone rings (--meet-call too). False with no meets or unless idle.
func ring() -> bool:
	if not _course_ready() or phase != Phase.IDLE:
		return false
	_hold_t = 0.0
	return super.ring()


func _call_card() -> Dictionary:
	return {"who": "Darek „Bawarka”|Darek \"Bawarka\"",
			"about": Characters.about("darek")}


func _offer_card() -> Dictionary:
	return {"title": ["📞 DAREK", FRIEND], "face": "Darek",
			"body": ["„Siema! Dziś spot %s na placu Teatralnym. Lena kręci bączki, Tadek przywiózł Skajlajnera. Wpadasz? Tylko cicho, bo psy też czytają internet.”" % CLUB,
					"\"Hey! The %s meets tonight on Plac Teatralny. Lena's doing donuts, Tadek brought the Skajlajner. You in? Keep it quiet, the cops read the internet too.\"" % CLUB]}


## Declining a cut-short run clears its checkpoints with the kit's saved run mark.
func _declined() -> void:
	if wallet != null and story_mark.is_valid() and cut_short():
		wallet.clear_meet_rematch()
		wallet.clear_meet_night()
	super._declined()


func _refused(timed_out: bool) -> void:
	if QuestBook.StoryArc.number(invitation_id()) > 0:
		return
	if timed_out:
		if phase == Phase.RING:
			hud.toast("Nieodebrane: %s" % FRIEND, "Missed call: %s" % FRIEND)
		return
	if phase == Phase.RING:
		hud.toast("Odrzucono. Darek pojedzie sam. Bokiem.", "Declined. Darek goes alone. Sideways.")
	else:
		hud.toast("„Dobra. Lena zrobi sto kółek bez ciebie.”", "\"Fine. Lena does her laps without you.\"")


## F 2026-12-03 ("in drag it's not useful to have something there"): on touch the top row's context
## button stays empty through the drag, since stopping on the line stages the car and a tap on free
## screen space shifts. Keys (M) and the pad (A) press the context button, so START DRAG and ⬆ BIEG show
## for them only.
func _button_needed() -> bool:
	return hud.get("pad_mode") == true or hud.get("keys_mode") == true


func _on_context(owner: String) -> void:
	if owner == "drag" and stage == Stage.WATCH and _button_needed():
		_stage()
	elif owner == "drag_shift" and stage == Stage.DRAG:
		_shift_pressed()


## Darek in person at the start spot (story_quests.gd's WCHODZĘ!): the same as JADĘ! on the call.
func meet_in_person() -> bool:
	if not _course_ready() or phase != Phase.IDLE:
		return false
	start()
	return true


## A paid race or accepted rematch waits for a free moment to resume.
func _keep_resume_waiting(id: String) -> bool:
	if id == "meet" and wallet != null:
		if not wallet.meet_rematch().is_empty() or int(wallet.meet_night().get("place", 0)) > 0:
			return true
	return super._keep_resume_waiting(id)


## The approach toast names the meet the player needs to reach.
func _meet_directions() -> Array:
	var meet_name: Array = meets[meet_i]["name"]
	return ["Jedź na spot: %s" % meet_name[0], "Drive to the meet: %s" % meet_name[1]]


## Reopen at the last checkpoint, or start a new night at the first meet.
func _begin() -> void:
	pot = 0
	place = 0
	last_pay = []
	_pot_halved = false
	pot_parts.clear()
	_night_t = 0.0
	_tell_t = -1.0
	raid_clean = false
	_raid2_pursuit = false
	_cautions_seen = _cautions_now()
	var resumable := wallet != null and run_story == "meet" and cut_short()
	var saved: Dictionary = wallet.meet_night() if resumable else {}
	_night = int(saved.get("tier", _saved_night()))
	if resumable and saved.is_empty():
		wallet.set_meet_night(_night)
		wallet.save()
	var rematch: Dictionary = wallet.meet_rematch() if resumable else {}
	if not rematch.is_empty():
		pot = rematch["stake"]
		_pot_halved = rematch["earned"]
		result = Result.SILVER if _pot_halved else Result.NONE
		meet_i = 1
		# If a stop holds the car, keep its stake and let it stage from the line when free.
		stage = Stage.WATCH
		_hold_t = 0.0
		_show_gate(true)
		_target_drag_line()
		_stage()
		return
	var g0: Vector3 = meets[0]["gap"]
	_punctual = maxf(POT_PUNCTUAL, Vector2(_at.x, _at.z).distance_to(Vector2(g0.x, g0.z)) * PUNCT_PER_M)
	place = int(saved.get("place", 0))
	if place > 0:
		last_pay = place_pay(place)
		pot = int(saved["stake"])
		if bool(saved.get("raid_resolved", false)):
			meet_i = 1
			_approach_drag()
			return
		_show_second_meet()
	else:
		_show_meet(0)
	_approach_meet()
	_log("accepted: to %s" % meets[meet_i]["id"])


# --- the meets --------------------------------------------------------------------------------

func _approach_meet() -> void:
	var gap: Vector3 = meets[meet_i]["gap"]
	set_target(Vector2(gap.x, gap.z), false, gap, MEET_R * 0.7)
	stage = Stage.TO_MEET
	_hold_t = 0.0
	_talk_i = 0
	_talk_t = 0.0
	var directions := _meet_directions()
	hud.toast(directions[0], directions[1])


## The scene at meet `i`: the marks and the drift in the middle (meet 0 only), the crowd, the ring
## of parked racers (traffic's pool cars, or the racers who got here), Darek's car.
func _show_meet(i: int) -> void:
	_retire_stadium_cast()
	meet_i = i
	var m: Dictionary = meets[i]
	var c: Vector3 = m["at"]
	_scene.position = c
	_scene.visible = true
	_marks.visible = true
	_marks.position = Vector3(0, 0.02, 0)
	_smoke.visible = true
	_drifting = true
	_tandem = i == 1
	_porsze.visible = true
	if _tandem:
		_bawarka.visible = true
	_crowd_run = 0.0
	_crowd_at.clear()
	var cm := _crowd.multimesh
	var a0 := _rng.randf() * TAU
	for k in CROWD:
		var a := a0 + TAU * k / CROWD + _rng.randf_range(-0.12, 0.12)
		var r := CROWD_R + _rng.randf_range(-0.8, 0.8)
		var p := Vector3(cos(a) * r, 0.0, sin(a) * r)
		_crowd_at.append(p)
		cm.set_instance_transform(k, Transform3D(Basis(Vector3.UP, atan2(p.x, p.z)), p))
	_crowd.visible = true
	var slots: Array = m["slots"]
	if i == 0 or _racers.is_empty():
		_racers.clear()
		var e: int = m["door"]["e"]
		var s: float = m["door"]["s"]
		for k in RING_CARS:
			var at: Vector3 = slots[k]
			var yaw := atan2(at.x - c.x, at.z - c.z)  # nose to the middle
			var d = traffic.add_parked_car(e, s, at, yaw, 0, _rng.randi() % 4, RING_PAINTS[k])
			if d == null:
				continue
			traffic.park(d, e, s, at, yaw, -1)
			_racers.append({"d": d, "node": null, "name": "racer %d" % k, "glide": {}, "glow": k})
		_put_node(_bawarka, slots[RING_CARS], atan2(slots[RING_CARS].x - c.x, slots[RING_CARS].z - c.z))
		_racers.append({"d": null, "node": _bawarka, "name": FRIEND, "glide": {}, "glow": 6, "size": BAWARKA_SIZE})
		_racers.append({"d": null, "node": _porsze, "name": DRIFTER, "glide": {}, "glow": 7, "size": PORSZE_SIZE})
	_glow_frame()
	_log("meet %s up: %d racers" % [m["id"], _racers.size()])


func _put_node(n: Node3D, at: Vector3, yaw: float) -> void:
	n.global_transform = Transform3D(Basis(Vector3.UP, yaw), at)
	n.visible = true


func _gap_distance(at: Vector3) -> float:
	var gap: Vector3 = meets[meet_i]["gap"]
	return Vector2(at.x, at.z).distance_to(Vector2(gap.x, gap.z))


func _approach_talk() -> void:
	var lines: Array = MEET_LINES if meet_i == 0 else MEET2_LINES
	if _talk_i >= lines.size() or _run_t < _talk_t:
		return
	var line: Array = lines[_talk_i]
	_line([line[0]] + DialogueTable.words("night_meet", line[1]), MEET_LINE_S)
	_talk_i += 1
	_talk_t = _run_t + MEET_LINE_S


## Stopped in the ring: start the warning clock regardless of the conversation.
func _start_meet(i: int) -> void:
	_crowd_due = 0
	hide_status()
	clear_target()
	stage = Stage.MEET if i == 0 else Stage.MEET2
	_stage_t = 0.0
	if i == 1:
		_ring_late_step(true)  # OP21-A1: whoever is still on the road drives in now
	_log("at meet %s" % meets[i]["id"])


## Sample both sides of the cordon at frame rate so even a quick exit is measured against the cue.
func _meet_frame(dt: float) -> void:
	var v: Array = vehicle.call() if vehicle.is_valid() else [_at, _kmh, _airborne]
	var side := _gap_distance(v[0]) - CLEAN_M
	var grounded_now := not bool(v[2])
	var inside := grounded_now and side < 0.0
	if _tell_t < 0.0:
		_stage_t += dt
		if _stage_t >= MEET_WARNING_IN or side >= 0.0:
			_escape_inside = inside
			_escape_crossed = false
			_tell()
		elif grounded_now:
			_approach_talk()
		return
	if _escape_inside and grounded_now and side >= 0.0:
		_escape_crossed = true
	_escape_inside = inside
	_tell_t -= dt
	if _tell_t <= 0.0:
		_raid(_escape_crossed and grounded_now and side >= 0.0)


## The tell (critique 3.3): the sirens are heard RAID_TELL s before NALOT, from the side the cordon will
## come from, with a line from Darek. A player who reads it and rolls is out of the ring when it lands.
func _tell() -> void:
	_tell_t = RAID_TELL
	var w := _w("pot_tell")
	# Lena's meet subtitle goes when the sirens are heard (PT-64).
	if dialogue != null and dialogue.bubbles != null:
		dialogue.bubbles.clear()
	hud.toast(str(w[0]), str(w[1]))
	_line(RAID_LINES[0], 2.5)
	if police != null and "sfx" in police and police.sfx != null:
		var m: Dictionary = meets[meet_i]
		var c: Vector3 = m["at"]
		police.sfx.meet_warning_siren(c + Vector3(60.0, 0.0, 0.0))
	Access.buzz(30, 0.4)
	_log("siren tell")


## The warning belongs to the meet. The police retain their chase siren.
func _stop_tell() -> void:
	_tell_t = -1.0
	if police != null and "sfx" in police and police.sfx != null:
		police.sfx.meet_warning_siren(Vector3.INF)


## The sirens scatter the opening pack. At the stadium the crowd runs and the search starts.
func _raid(clean_exit := false) -> void:
	var m: Dictionary = meets[meet_i]
	_stop_tell()
	raid_clean = clean_exit
	if raid_clean:
		_pot_add(POT_CLEAN, "CZYSTO!", "CLEAN!")
		hud.cue("checkpoint")
	stage = Stage.RAID if meet_i == 0 else Stage.RAID2
	_stage_t = 0.0
	_chase_seen = false
	_chasers_sent = false
	_line(RAID_LINES[0], 3.0)
	var run := run_serial
	var raid_stage := stage
	var reply: Array = RAID_LINES[1 + (meet_i % 2)]
	get_tree().create_timer(1.2).timeout.connect(func() -> void:
		if run == run_serial and stage == raid_stage:
			_line(reply, 3.5))
	_show_meet_banner("NALOT!", COLOUR, 1.6)
	var sent := 0
	if meet_i == 1:
		_search_begin()
	elif police != null and police.has_method("raid"):
		sent = int(police.raid(m["at"], RAID_CARS, RAID_LEVEL, 0.0))
	_crowd_run = 0.01
	_drifting = false
	_tandem = false
	if meet_i == 0:
		_scatter()
		_race_prepare()
	else:
		_glow_frame()
		_racer_dots()
	var boxed := 0 if (raid_clean or meet_i == 1) else _cordon_in()
	_log("raid at %s: %d patrol cars, %d in the cordon" % [m["id"], sent, boxed])


func _t_raid(dt: float) -> void:
	_stage_t += dt
	var chasing: bool = police != null and police.has_method("chasing") and police.chasing()
	if chasing:
		_chase_seen = true
		# The police pill says it all while they chase (PT-34).
		hide_status()
	if chasing and not _chasers_sent and _stage_t >= CHASER_AT:
		_chasers_sent = true
		_cordon_chasers()
	# F 2026-11-10: the next destination comes as soon as the police are in (the cordon has
	# closed), not once the player has driven away or the chase has ended.
	if _stage_t > PIN_AFTER:
		hide_status()
		_pin()


func _on_chase_ended(how: String) -> void:
	if _raid2_pursuit:
		# The police may write the caution and end the pursuit between two meet ticks.
		_mandat_poll()
		_raid2_pursuit = false
	if stage == Stage.RAID or stage == Stage.RAID2:
		_log("chase ended: %s" % how)
		_chase_seen = true


# --- the searchlight (raid 2) ----------------------------------------------------------------------

## A lane point `d` m from the meet's middle in direction `ang`, off the graph's reach: the raw point.
func _exit_point(c: Vector3, ang: float) -> Vector3:
	var q := Vector2(c.x, c.z) + Vector2.from_angle(ang) * SEARCH_EXIT
	if graph != null:
		var hit: Array = graph.snap(q, 25.0, Vector2.ZERO, true, true)
		if not hit.is_empty():
			var e: int = hit[0]
			var s := clampf(float(hit[2]), graph.e_s0[e] + 1.0, graph.e_s1[e] - 1.0)
			var p2 := graph.point_at(e, s)
			return Vector3(p2.x, _terrain(p2.x, p2.y), p2.y)
	return Vector3(q.x, _terrain(q.x, q.y), q.y)


## The light comes on: exit A is the short way to the strip (lit first), exit B the long way round.
func _search_begin() -> void:
	var c: Vector3 = meets[1]["at"]
	var to := strip_at(0.0)
	var ang := atan2(to.z - c.z, to.x - c.x) if bool(strip.get("ok", false)) else 0.0
	var exits: Array = meets[1].get("exits", [])
	if exits.size() == 2:
		_exit_a = Vector3(exits[0].x, _terrain(exits[0].x, exits[0].y), exits[0].y)
		_exit_b = Vector3(exits[1].x, _terrain(exits[1].x, exits[1].y), exits[1].y)
	else:
		_exit_a = _exit_point(c, ang)
		_exit_b = _exit_point(c, ang + PI * 0.8)
	if police != null and police.has_method("scene_car"):
		var door: Dictionary = meets[1]["door"]
		var out := _exit_b - c
		_stadium_patrol = police.scene_car(int(door["e"]), 0, float(door["s"]), _exit_b,
				atan2(out.x, out.z), 0, true)
	_search_t = 0.0
	_search_sample_t = 0.0
	var at: Vector3 = vehicle.call()[0] if vehicle.is_valid() else _at
	_search_sample_at = Vector2(at.x, at.z)
	search_found = false
	search_clear = false
	_search_frame(0.0)
	_pool.visible = true
	var words := DialogueTable.words("night_meet", "searchlight_objective")
	hud.toast(words[0], words[1], Messages.QUEST_LINE, SEARCH_OBJECTIVE)
	_log("searchlight: exits %s and %s" % [str(_exit_a), str(_exit_b)])


## Where the light's pool is `t` s after NALOT!: exit A for SEARCH_LIT s, then across to exit B by SEARCH_T.
func search_pos(t: float) -> Vector3:
	if t <= SEARCH_LIT:
		return _exit_a
	return _exit_a.lerp(_exit_b, clampf((t - SEARCH_LIT) / (SEARCH_T - SEARCH_LIT), 0.0, 1.0))


## Keep the visible pool moving smoothly. The quarter-second tick sweeps its collision.
func _search_frame(dt: float) -> void:
	_search_t += dt
	var pool := search_pos(_search_t)
	var sc := SEARCH_R / 3.6
	_pool.multimesh.set_instance_transform(0, Transform3D(Basis().scaled(Vector3(sc, 1.0, sc)), pool + Vector3(0, 0.07, 0)))
	_pool.multimesh.set_instance_color(0, _search_colour(_search_t, Access.calm))


## Calm holds one tint at the same opacity as the ordinary pool.
static func _search_colour(t: float, calm: bool) -> Color:
	var cool := not calm and fmod(t * 4.0, 1.0) < 0.5
	return Color(0.85, 0.9, 1.0, 0.55) if cool else Color(1.0, 0.95, 0.75, 0.55)


## Sweep in the pool's frame of reference. Split the sample when the stationary pool starts moving.
func _search_check() -> void:
	var c: Vector3 = meets[1]["at"]
	var centre := Vector2(c.x, c.z)
	var from := _search_sample_at
	var start := _search_sample_t
	var end := minf(_search_t, SEARCH_T)
	var at := Vector2(_at.x, _at.z)
	if _search_t > end:
		at = from.lerp(at, (end - start) / (_search_t - start))
	var escaped_at_start := from.distance_squared_to(centre) >= SEARCH_LEAVE * SEARCH_LEAVE
	if not escaped_at_start:
		if start < SEARCH_LIT and end > SEARCH_LIT:
			var mid := from.lerp(at, (SEARCH_LIT - start) / (end - start))
			if _search_crossed(from, mid, start, SEARCH_LIT):
				_search_found()
				return
			from = mid
			start = SEARCH_LIT
		if _search_crossed(from, at, start, end):
			_search_found()
			return
	if escaped_at_start or at.distance_squared_to(centre) >= SEARCH_LEAVE * SEARCH_LEAVE:
		_search_end()
		search_clear = true
		_save_stake(true)
		_log("searchlight: clear at %.1f s" % end)
	elif end >= SEARCH_T:
		_search_found()
	else:
		_search_sample_at = at
		_search_sample_t = end


## Intersect the segment between simultaneous car-minus-pool samples with the pool's disc.
func _search_crossed(from: Vector2, to: Vector2, start: float, end: float) -> bool:
	var a := search_pos(start)
	var b := search_pos(end)
	var closest := Geometry2D.get_closest_point_to_segment(Vector2.ZERO,
			from - Vector2(a.x, a.z), to - Vector2(b.x, b.z))
	return closest.length_squared() <= SEARCH_R * SEARCH_R


func _search_found() -> void:
	if _search_t < 0.0:
		return
	search_found = true
	_search_end()
	_show_meet_banner(Lang.pick("ZNALEZIONY!", "FOUND!"), Color("#ff2a3a"), 1.6)
	var sent := 0
	if police != null and police.has_method("raid"):
		sent = int(police.raid(meets[1]["at"], RAID_CARS, RAID_LEVEL, 0.0, false))
	_raid2_pursuit = sent > 0
	_fine_pot(true)
	_log("searchlight: found, %d patrol cars" % sent)


func _search_end() -> void:
	if _search_t >= 0.0 and is_instance_valid(hud):
		hud.withdraw(SEARCH_OBJECTIVE)
	_search_t = -1.0
	if is_instance_valid(_pool):
		_pool.visible = false


# --- the cordon -------------------------------------------------------------------------------

## The raid's cordon: CORDON patrol cars (police.gd `scene_car`, lights on) placed CORDON_FROM m out
## round the player, the gaps facing the meet's door, and driven in over the plaza to CORDON_R m
## (`_cordon_frame`). Returns how many came (the police pool may be short; none in Spacer).
func _cordon_in() -> int:
	_cordon_leave(true)
	_cordon_leaving = false
	_cordon_t = 0.0
	if police == null or not police.has_method("scene_car") or graph == null or ("gentle" in police and bool(police.gentle)):
		return 0
	var v: Array = vehicle.call() if vehicle.is_valid() else [car.global_position, 0.0, false]
	if bool(v[2]):
		return 0
	var c: Vector3 = v[0]
	var door: Dictionary = meets[meet_i]["door"]
	var e: int = door["e"]
	var s: float = door["s"]
	var lane: int = graph.e_lanes[e] - 1
	var d3: Vector3 = door["at"]
	var a0 := atan2(d3.z - c.z, d3.x - c.x) + PI / float(CORDON)
	for k in CORDON:
		var a := a0 + TAU * float(k) / float(CORDON)
		var out := Vector3(cos(a), 0.0, sin(a))
		var reach := _cordon_reach(c, out)
		if reach <= 0.0:
			continue  # a building stands there: that side is closed already
		var from := c + out * reach
		var to := c + out * CORDON_R
		from.y = _terrain(from.x, from.z)
		to.y = _terrain(to.x, to.z)
		# Nose in, a little across (they swerve in to block, not park in a neat star).
		var yaw := atan2(out.x, out.z) + (0.35 if k % 2 == 0 else -0.35)
		var d = police.scene_car(e, lane, s, from, yaw, 0)
		if d == null:
			break
		traffic.park(d, e, s, from, yaw, -1)
		_cordon.append({"d": d, "from": from, "to": to, "yaw": yaw, "t": -k * CORDON_STAGGER, "dur": CORDON_T, "e": e, "s": s})
	return _cordon.size()


## How far out along `out` a cordon car can start and drive in without crossing anything solid:
## CORDON_FROM, or nearer when a wall stands in the way; 0 when even the nearest start is blocked.
func _cordon_reach(c: Vector3, out: Vector3) -> float:
	if not car is CollisionObject3D:
		return CORDON_FROM  # no city to stand in the way (the checks)
	var world: World3D = (car as CollisionObject3D).get_world_3d()
	var ray := PhysicsRayQueryParameters3D.new()
	ray.collision_mask = car.collision_mask
	ray.exclude = [car.get_rid()]
	for reach: float in [CORDON_FROM, CORDON_FROM * 0.75, CORDON_FROM * 0.55]:
		var clear := true
		for along in range(floori(CORDON_R), ceili(reach) + 1, 4):
			var p := c + out * float(along)
			if graph.works_at(Vector2(p.x, p.z), 3.0):
				clear = false
				break
		if not clear:
			continue
		for side: float in [-1.2, 1.2]:
			var across := Vector3(-out.z, 0.0, out.x) * side
			ray.from = c + out * (reach + 2.5) + across
			ray.to = c + out * CORDON_R + across
			ray.from.y = _terrain(ray.from.x, ray.from.z) + 0.9
			ray.to.y = _terrain(ray.to.x, ray.to.z) + 0.9
			clear = clear and world.direct_space_state.intersect_ray(ray).is_empty()
		if clear:
			return reach
	return 0.0


## CHASERS of the cordon's cars nearest the player stop being a wall and join the chase (police.gd
## `scene_to_chaser`); the rest stay boxed in and leave as before.
func _cordon_chasers() -> void:
	if _cordon.is_empty() or police == null or not police.has_method("scene_to_chaser"):
		return
	var by_dist: Array[Dictionary] = _cordon.duplicate()
	by_dist.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return (a["d"].pos as Vector3).distance_to(_at) < (b["d"].pos as Vector3).distance_to(_at))
	var sent := 0
	for cd in by_dist:
		if sent >= CHASERS:
			break
		var d = cd["d"]
		if d != null and d.active and police.scene_to_chaser(d):
			_cordon.erase(cd)
			sent += 1
	_log("%d cordon cars join the chase" % sent)


## Per frame: the cordon's cars coming in (fast, braking hard at the end), their light pools.
func _cordon_frame(dt: float) -> void:
	_flash_t += dt
	var fm := _flash.multimesh
	for i in CORDON:
		fm.set_instance_color(i, Color(0, 0, 0, 0))
	for i in _cordon.size():
		var d0 = _cordon[i]["d"]
		if d0 == null or not d0.active or i >= CORDON:
			continue
		var red := fmod(_flash_t * 3.0 + i * 0.5, 1.0) < 0.5
		var on := 0.0 if Access.calm else 1.0
		fm.set_instance_transform(i, Transform3D(Basis(), d0.pos + Vector3(0, 0.06, 0)))
		fm.set_instance_color(i, (Color("#ff2a3a") if red else Color("#2a6bff")) * Color(1, 1, 1, 0.75 * on))
	_flash.visible = true
	for cd in _cordon:
		var d = cd["d"]
		if d == null or not d.active:
			continue
		var t: float = float(cd["t"]) + dt
		cd["t"] = t
		if t < 0.0 or t > float(cd["dur"]) + dt:
			continue
		var k := clampf(t / float(cd["dur"]), 0.0, 1.0)
		k = 1.0 - pow(1.0 - k, 3.0)
		var p: Vector3 = (cd["from"] as Vector3).lerp(cd["to"], k)
		p.y = _terrain(p.x, p.z)
		traffic.park(d, int(cd["e"]), float(cd["s"]), p, float(cd["yaw"]), -1)


## The cordon goes: each car out of sight leaves (all of them with `now`).
func _cordon_leave(now := false) -> void:
	var kept: Array[Dictionary] = []
	for cd in _cordon:
		var d = cd["d"]
		if d == null or not d.active:
			continue
		if now or not traffic.on_screen(d.pos, 2.0):
			police.scene_leave(d)
		else:
			kept.append(cd)
	_cordon = kept
	if _cordon.is_empty():
		_cordon_leaving = false
		if _flash != null:
			_flash.visible = false


## The club on the minimap (F 2026-11-08: "you can't see the other racers on the map"): every racer
## while they scatter and race, in its neon.
func _racer_dots() -> void:
	if hud == null or not hud.has_method("set_quest_dots"):
		return
	var pts := PackedVector2Array()
	var cols := PackedColorArray()
	if stage in [Stage.RAID, Stage.RACE]:
		for r in _racers:
			var d = r["d"]
			if r.get("there", false) or (not d.active if d != null else r["node"] == null):
				continue
			var p := _racer_pos(r)
			pts.append(Vector2(p.x, p.z))
			cols.append(GLOWS[clampi(int(r.get("glow", 0)), 0, GLOWS.size() - 1)])
	hud.set_quest_dots(pts, cols)


## The COTAM pin after a raid: meet 2 (and the race to it), or the drag.
func _pin() -> void:
	if meet_i == 0:
		_scene.visible = false
		var m: Dictionary = meets[1]
		hud.show_note("COTAM · WNRC", Lang.pick("📍 %s. Kto pierwszy, ten lepszy. Psy szukają nas tutaj, nie tam." % m["name"][0],
				"📍 %s. First there wins. The cops are looking for us here, not there." % m["name"][1]), COTAM_COLOUR,
				Messages.QUEST_LINE)  # the quest's own message: shows in the chase (messages.gd)
		_start_race()
	else:
		hud.show_note("COTAM · WNRC", Lang.pick("📍 Wiadukt na Chałubińskiego, za Centralnym. Drag. %s" % MOTTO[0],
				"📍 The big flyover, past Centralna. Drag. %s" % MOTTO[1]), COTAM_COLOUR, Messages.QUEST_LINE)
		_approach_drag()
	Access.buzz(40, 0.4)
	_log("pin: %s" % ("race to %s" % meets[1]["id"] if meet_i == 0 else "the drag"))


## The route from the stadium raid to the exhibition at the drag strip.
func _approach_drag() -> void:
	_show_gate(true)
	stage = Stage.TO_DRAG
	_target_drag_line()


# --- the racers -------------------------------------------------------------------------------


## Every racer glides off the plaza to the road (STAGGER s apart), then drives away fast.
func _scatter() -> void:
	var m: Dictionary = meets[meet_i]
	var door: Dictionary = m["door"]
	var froms: Array[Vector3] = []
	var c: Vector3 = m["at"]
	for r in _racers:
		# (A car not on the plaza yet, Lena before her drift's first frame on --meet-at=raid, at
		# the world's origin, glides from the middle: the scatter waits for the longest glide,
		# and one of 107 s held the whole pack at the line, step 6b part 1b.)
		var p := _racer_pos(r)
		froms.append(p if Vector2(p.x, p.z).distance_to(Vector2(c.x, c.z)) < SCATTER_FROM else c)
	var plan := scatter_plan(graph, door, froms)
	var k := 0
	for r in _racers:
		var e: int = door["e"]
		var s: float = plan[0][k]
		var to2 := graph.point_at(e, s, graph.lane_offset(e, graph.e_lanes[e] - 1))
		var to := Vector3(to2.x, graph.height(e, s), to2.y)
		r["glide"] = {"from": froms[k], "to": to, "t": -float(plan[1][k]), "dur": float(plan[2][k]), "e": e, "s": s, "then": "drive"}
		k += 1


## Where on the door's road racer `k` of `n` lands in the scatter (the race bench's `pack` grid
## too): GRID m apart round the door along the road, the whole line moved inside the road's ends
## (step 6b part 1b: at Plac Defilad the door is 6 m from its road's start, and four of the eight
## landed on one spot, one car in another).
static func grid_s(g: LaneGraph, door: Dictionary, k: int, n: int) -> float:
	var e: int = door["e"]
	var lo := g.e_s0[e] + 3.0
	var hi := maxf(lo, g.e_s1[e] - 3.0 - (n - 1) * GRID)
	return minf(clampf(float(door["s"]) - n * 0.5 * GRID, lo, hi) + k * GRID, g.e_s1[e] - 3.0)


## The scatter of racers gliding from `froms` (`_racers` order: ladder.gd CLUB's, slowest
## first) to the door's road: [each one's spot on it (`grid_s`), the seconds it waits before it
## glides off, the seconds its glide takes (at GLIDE_V)]. They come onto the road the best first,
## STAGGER s apart, each on the spot in front of the next one's (step 6b part 1b: so the pack
## sets off in the order of its pace, as a club would, and no car comes onto the road on top of
## one already driving off: before, the first away took the back spot and the next appeared on
## its way, and the race bench's pack drove through 8 to 20 cars at the start).
static func scatter_plan(g: LaneGraph, door: Dictionary, froms: Array[Vector3]) -> Array:
	var n := froms.size()
	var spots := PackedFloat32Array()
	var durs := PackedFloat32Array()
	var most := 0.0
	for k in n:
		var s := grid_s(g, door, k, n)
		var e: int = door["e"]
		var to := g.point_at(e, s, g.lane_offset(e, g.e_lanes[e] - 1))
		spots.append(s)
		durs.append(maxf(1.2, Vector2(froms[k].x, froms[k].z).distance_to(to) / GLIDE_V))
		most = maxf(most, durs[k])
	var waits := PackedFloat32Array()
	for k in n:
		waits.append((n - 1 - k) * STAGGER + most - durs[k])
	return [spots, waits, durs]


func _racer_pos(r: Dictionary) -> Vector3:
	if r["d"] != null:
		return r["d"].pos
	return (r["node"] as Node3D).global_position


## Per frame: the gliding racers (and the drift, crowd and smoke in `_scene_frame`).
func _glides(dt: float) -> void:
	for r in _racers:
		var g: Dictionary = r["glide"]
		if g.is_empty():
			continue
		var t := float(g["t"]) + dt
		if t < 0.0:
			g["t"] = t
			continue
		var k := clampf(t / float(g["dur"]), 0.0, 1.0)
		var from: Vector3 = g["from"]
		var to: Vector3 = g["to"]
		var into_ring := String(g["then"]) == "ring"
		# Into the ring the car comes in at speed and brakes; off the plaza it pulls away from a stop.
		var p := from.lerp(to, 1.0 - (1.0 - k) * (1.0 - k) if into_ring else k * k * (3.0 - 2.0 * k))
		if graph.works_at(Vector2(p.x, p.z), 3.0):
			continue
		g["t"] = t
		var dir := to - from
		var yaw := atan2(-dir.x, -dir.z)
		if into_ring:
			yaw = lerp_angle(yaw, float(g["yaw"]), smoothstep(0.75, 1.0, k))
		if r["d"] != null:
			traffic.park(r["d"], int(g["e"]), float(g["s"]), p, yaw, -1)
		else:
			(r["node"] as Node3D).global_transform = Transform3D(Basis(Vector3.UP, yaw), p)
		if k >= 1.0:
			r["glide"] = {}
			_hand_over(r, String(g["then"]), int(g["e"]), float(g["s"]))
	if _scene.visible:
		_glow_frame()


## A racer at the road: into traffic (a pool car unparks, Darek's and Lena's cars become node
## drivers) and away, fast; or parked in the new ring ("park").
func _hand_over(r: Dictionary, then: String, e: int, s: float) -> void:
	if then != "drive":
		return
	var lane: int = graph.e_lanes[e] - 1
	if r["d"] == null:
		var size: Vector3 = r.get("size", Vector3(1.8, 1.4, 4.4))
		r["d"] = traffic.add_node_driver(r["node"], size, e, lane, s)
	else:
		traffic.unpark(r["d"], e, lane, s)
	var d = r["d"]
	if d == null:
		return
	d.persistent = true
	# The cruise away from the raid, as the club always drove it (racer mode takes over at the pin).
	d.speed_factor = Ladder.CLUB_PACE.x
	d.accel_factor = Ladder.CLUB_PACE.y
	if r.has("r"):
		(r["r"] as RaceSession.Racer).d = d
	if stage == Stage.RACE and _race != null:
		_race_off(r)


## A racer off to meet 2 (the session's `start`: armed with its CLUB profile, its plan, every
## shortcut and yard it knows), its lamps on a holder that follows the car (Darek's and Lena's on
## their own cars).
func _race_off(r: Dictionary) -> void:
	var rr: RaceSession.Racer = r.get("r")
	if rr == null or rr.started or rr.d == null:
		return
	_race.start(rr)
	if not r.has("lamps"):
		var kind := String(r["node"].name) if r["node"] != null else ""
		var lamps := RaceSignals.build(rr.d.size if "size" in rr.d else Vector3(1.8, 1.4, 4.4),
				car_signal_anchors(kind))
		if r["node"] != null:
			(r["node"] as Node3D).add_child(lamps)
		else:
			lamps.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
			_scene.get_parent().add_child(lamps)
		lamps.visible = false
		r["lamps"] = lamps


## R1 race classes: the pack race climbs a class a night (ladder.gd club_class) and its racers come
## one class up against a faster car (class_top), instead of racing at the player's own top.
func _pack_top() -> float:
	var pc := 0
	if car != null and "top_mult" in car and "accel_mult" in car:
		pc = Ladder.car_class(float(car.top_mult), float(car.accel_mult))
	return Ladder.class_top(Ladder.club_class(_night), pc)


func _player_top() -> float:
	if car != null and car.has_method("cruise_top"):
		return float(car.cruise_top())
	if car != null and "max_speed" in car and "top_mult" in car:
		return float(car.max_speed) * float(car.top_mult)
	return 30.0


## Prepare the club's shared distances at the first raid and search one slice of a driver's plan
## per frame until the pin. Darek and Lena get their traffic drivers when they reach the road.
func _race_prepare() -> void:
	_race_end()
	var finish: Dictionary = meets[1]["finish"]
	if _cuts == null:
		_cuts = RaceCuts.new()
		_cuts.load_cuts(graph)
	if _planner == null:
		_planner = RacePlanner.new(graph)
	_race = PackRace.new()
	_race.setup(graph, traffic, _planner, _cuts)
	_race.stadium_course(finish["node"], finish["at"], finish["gate"])
	var level := Ladder.level_of(settings)
	var lost: int = wallet.meet_races_lost() if wallet != null else 0
	for r in _racers:
		var k := int(r.get("glow", 0))
		# The player's rivals level (settings.gd `rivals`; docs/design/race-difficulty.md), fixed for the race.
		r["r"] = _race.add(r["d"], String(r["name"]), Ladder.at_level(Ladder.club(k), level), Ladder.CLUB_PACE,
				{"top": _pack_top(), "dice": hash("%s/%d" % [r["name"], run_serial]), "from": int(meets[0]["door"]["e"]),
				"ease": Ladder.race_ease(level, lost), "cuts_of": Ladder.club(k)})
	_race.prepare()
	_race_t = 0.0
	_rank_t = 0.0
	race_most_usec = 0
	rank_most_usec = 0
	_gaps = GapTrack.new()
	gap_words = []
	rival_name(0)  # the roster's words read here, not on the race's first gap (a JSON read)
	_gap_pub_t = -INF
	_race_place = 0


## The race to meet 2: every racer (those still gliding join when they reach the road).
func _start_race() -> void:
	var m: Dictionary = meets[1]
	if _race == null:
		_race_prepare()
	if not traffic.turned_back.is_connected(_on_turned_back):
		traffic.turned_back.connect(_on_turned_back)
		traffic.hop_refused.connect(_on_hop_refused)
	for r in _racers:
		var d = r["d"]
		if d != null and r["glide"].is_empty() and not d.parked:
			_race_off(r)
	stage = Stage.RACE
	race_committed.emit()
	_line(RACE_LINES[_rng.randi() % RACE_LINES.size()], 3.5)
	_beacon.recolour(PIN_COLOUR)
	_target_race()
	_log("race to %s: %d m from the meet" % [m["id"], roundi(_race.left_at(meets[0]["door"]["at"]))])


## The beacon and the arrow on the race's next point.
func _target_race() -> void:
	var goal := _race_goal()
	set_target(Vector2(goal.x, goal.z), false, goal, _race.radius if _race.gate_passed else PackRace.GATE_R)


func _player_left() -> float:
	return _race.left_at(car.global_position)


## Every frame from the first raid while the session is on: a slice of one racer's plan; in the
## race the racers that are there (home: out of racer mode, they drive on), five times a second
## the effort by the time gap and the order, and the lights of the racers in view. Returns the
## player's place on arrival so the caller can record this frame's timing before settling.
func _race_frame(dt: float) -> int:
	_race.plan_tick(false)
	if stage == Stage.RACE:
		_race_t += dt
		# Rivals are sampled first. Ties among rivals keep the session's entry order.
		_race.advance(_race_t)
		for r in _racers:
			var rr: RaceSession.Racer = r.get("r")
			if rr != null and rr.home and not r.get("there", false):
				r["there"] = true
				traffic.stop_racing(rr.d)
				_log("%s there (%d.) at %.1f s (the session's work so far %.2f ms at most in a frame)" % [r["name"], rr.place, _race_t, race_most_usec / 1000.0])
		var v: Array = vehicle.call() if vehicle.is_valid() else [car.global_position, 0.0, false]
		if not bool(v[2]):
			var before_gate := not _race.gate_passed
			if _race.player_gate(v[0]):
				if before_gate:
					_target_race()
					hud.cue("checkpoint")
				if _race.at_finish(v[0]):
					return _race.place_of(0.0)
		_rank_t -= dt
		if _rank_t <= 0.0:
			var rank_t0 := Time.get_ticks_usec()
			_rank_t = 0.2
			# A4: one snapshot: the player's metres once, the rank, the place and the gaps from it.
			var player_left := _player_left()
			_race.rank(player_left)
			_race_place = _race.place_of(player_left)
			var gap_t0 := Time.get_ticks_usec()
			_gap_sample(player_left)
			var gap_usec := Time.get_ticks_usec() - gap_t0
			gap_most_usec = maxi(gap_most_usec, gap_usec)
			gap_spent_usec += gap_usec
			gap_samples += 1
			rank_most_usec = maxi(rank_most_usec, Time.get_ticks_usec() - rank_t0)
		_race.signals(dt, true)
		for r in _racers:
			if not r.has("lamps"):
				continue
			var rr: RaceSession.Racer = r.get("r")
			var lamps: Node3D = r["lamps"]
			var lit: bool = rr != null and rr.started and not rr.home and rr.d.visible
			lamps.visible = lit
			if not lit:
				continue
			if r["node"] == null:
				lamps.global_transform = Transform3D(Basis(Vector3.UP, rr.d.yaw), rr.d.pos)
			RaceSignals.show(lamps, rr.sig)
	return 0


## The race is over (or the night is): every racer out of racer mode, the reroutes let go, the
## lamps freed.
func _race_end() -> void:
	if _race == null:
		return
	_race.end()
	_race = null
	_gaps = null
	gap_words = []
	_race_place = 0
	if traffic.turned_back.is_connected(_on_turned_back):
		traffic.turned_back.disconnect(_on_turned_back)
		traffic.hop_refused.disconnect(_on_hop_refused)
	for r in _racers:
		if r.has("lamps"):
			(r["lamps"] as Node3D).free()
		r.erase("lamps")
		r.erase("r")
		r.erase("there")
	_log("race session over: its work took %.2f ms at most in a frame" % (race_most_usec / 1000.0))


## A club racer found its street blocked, or a wrong-way hop's street not empty (traffic.gd): its
## metres left without that way (race_session.gd).
func _on_turned_back(d) -> void:
	if _race != null:
		_race.turned_back(d)


func _on_hop_refused(d) -> void:
	if _race != null:
		_race.hop_refused(d)


func _race_status() -> void:
	var goal := target_position()
	var p := 1
	if _race != null:
		p = _race_place if _race_place > 0 else _race.place_of(_player_left())
	var n := _racers.size() + 1
	var hint: Array = gap_words if gap_words.size() == 2 else ["Bądź pierwszy na miejscu", "Be first there"]
	var leg: Dictionary = GATE if _race != null and not _race.gate_passed else FINISH
	_status("%s · WYŚCIG" % leg["short"], str(hint[0]), str(hint[1]),
			_at, goal, PIN_COLOUR, Lang.place_badge(p, n), true)


## A4: the gaps from this rank snapshot (`_race_frame`'s 0.2 s branch): each racer by its glow
## slot, skipped when it is not racing now; the line out at most every GAP_PUBLISH s, at once when
## a shown name left; the lead horn when the player takes first by passing.
func _gap_sample(player_left: float) -> void:
	if _gaps == null:
		return
	var lefts := PackedFloat32Array()
	lefts.resize(GapTrack.SLOTS)
	lefts.fill(INF)
	var here := PackedByteArray()
	here.resize(GapTrack.SLOTS)
	for r in _racers:
		var k := int(r.get("glow", -1))
		var rr: RaceSession.Racer = r.get("r")
		if k < 0 or k >= GapTrack.SLOTS or rr == null or rr.d == null or not rr.d.active or not rr.started or rr.home \
				or r.get("there", false) or not (r["glide"] as Dictionary).is_empty():
			continue
		lefts[k] = rr.left
		here[k] = 1
	var dropped := _gaps.sample(player_left, not _race.fell_back(car.global_position, player_left), lefts, here)
	var lead := _gaps.settle_place(_race_place)
	if lead >= 0:
		_lead_horn(lead)
	if dropped or _race_t - _gap_pub_t >= GAP_PUBLISH:
		_gap_pub_t = _race_t
		var a := _gaps.ahead
		var b := _gaps.behind
		gap_words = gap_line(rival_name(a) if a >= 0 else [], _gaps.metres(a), rival_name(b) if b >= 0 else [], _gaps.metres(b))


## A4: sirens on (the raid's warning, or a chase): the horn keeps quiet under them.
func _sirens() -> bool:
	return _tell_t >= 0.0 or (police != null and police.has_method("chasing") and police.chasing())


## A4: the player took first by passing rival slot `k`: that rival answers with one double horn,
## if it is in view and near, no siren is on and the effects are not muted (the event is spent
## either way: one a race).
func _lead_horn(k: int) -> void:
	lead_events += 1
	_log("lead: passed %s" % str(rival_name(k)[1]))
	if sfx == null or Sfx.ui_effects_muted() or _sirens():
		return
	for r in _racers:
		var rr: RaceSession.Racer = r.get("r")
		if int(r.get("glow", -1)) != k or rr == null or rr.d == null:
			continue
		var at: Vector3 = rr.d.pos
		if rr.d.visible and at.distance_to(car.global_position) <= HORN_NEAR:
			sfx.play_at(MOMENT_SFX["lead"], at)
		return


## A4: on the way to meet 2 after a raced finish, once, near the ring: the spectators on the gap's
## side turn to the gap and the crowd cheers a win (`crowd_cheer`) or groans at another place
## (`crowd_eee`). No new nodes, lights or timers; the ring's middle (the tandem) is left alone.
func _crowd_react() -> void:
	var p := _crowd_due
	_crowd_due = 0
	crowd_reactions += 1
	var gap: Vector3 = meets[1]["gap"]
	if _crowd.visible and _crowd_run <= 0.0:
		var g := gap - _scene.position
		var cm := _crowd.multimesh
		for k in mini(CROWD, _crowd_at.size()):
			var at: Vector3 = _crowd_at[k]
			if by_gap(at, g):
				cm.set_instance_transform(k, facing(at, g))
	if sfx != null and not Sfx.ui_effects_muted():
		sfx.play_at(MOMENT_SFX["win"] if p == 1 else MOMENT_SFX["lost"], meets[1]["at"])


## A spectator at `at` stands on the gap's side of the ring (`g`, both from the ring's middle).
static func by_gap(at: Vector3, g: Vector3) -> bool:
	return Vector2(at.x, at.z).distance_to(Vector2(g.x, g.z)) <= Vector2(g.x, g.z).length()


## A spectator at `at`, turned to `g`.
static func facing(at: Vector3, g: Vector3) -> Transform3D:
	var dir := g - at
	return Transform3D(Basis(Vector3.UP, atan2(-dir.x, -dir.z)), at)


## Crossed the finish in place `p`: settle the race and guide the player to the plaza ring.
func _race_done(p: int) -> void:
	if place > 0:
		return
	place = p
	_race_end()
	_crowd_due = p
	last_pay = place_pay(p)
	var title := "PIERWSZY!" if p == 1 else "%d. MIEJSCE" % p
	var title_en := "FIRST!" if p == 1 else "PLACE %d" % p
	_pot_add(int(last_pay[0]), title, title_en)
	if wallet != null:
		if run_story == "meet" and cut_short():
			wallet.set_meet_night(_night, place, pot)
		wallet.count_meet_race(place)
		wallet.pay(0, int(last_pay[1]), "meet_race")
	var w := _w("pot_place")
	hud.toast(str(w[0]) % [title, last_pay[1], pot], str(w[1]) % [title_en, last_pay[1], pot])
	_log("race done: place %d of %d, +%d zł +%d" % [p, _racers.size() + 1, last_pay[0], last_pay[1]])
	_show_second_meet(true)
	_approach_meet()


## Set up the stadium ring after the race or when restoring a paid race. After a raced finish
## (`after_race`) a racer still on screen is not parked into the ring at once (Opus 5.6 review
## OP21-A1: the pack beside the player vanished at the line, 190 m from the ring): it keeps its
## own road and goes to its slot from `_ring_late` once out of view; Darek and Lena's drift waits
## for theirs.
func _show_second_meet(after_race := false) -> void:
	_show_meet(1)
	_stadium_cast = true
	_ring_late.clear()
	var slots: Array = meets[1]["slots"]
	var c: Vector3 = meets[1]["at"]
	var door: Dictionary = meets[1]["door"]
	for i in _racers.size():
		var r: Dictionary = _racers[i]
		var d = r["d"]
		var slot: Vector3 = slots[i % slots.size()]
		var yaw := atan2(slot.x - c.x, slot.z - c.z)
		if after_race and d != null and d.active and not d.parked and traffic.on_screen(d.pos, 2.0):
			r["glide"] = {}
			_ring_late.append({"r": r, "slot": slot, "yaw": yaw})
			continue
		if r["node"] == _porsze or r["node"] == _bawarka:
			# The tandem in the middle (_scene_frame drives both).
			r["glide"] = {}
			if d != null:
				traffic.remove(d)
				r["d"] = null
			continue
		if d == null:
			if r["node"] != null:
				_put_node(r["node"], slot, yaw)
			continue
		r["glide"] = {}
		if graph.works_at(Vector2(slot.x, slot.z), 3.0):
			_ring_late.append({"r": r, "slot": slot, "yaw": yaw})
			continue
		traffic.park(d, int(door["e"]), float(door["s"]), slot, yaw, -1)
		if r["node"] != null:
			_put_node(r["node"], slot, yaw)
	_drifting = not _tandem_late()
	_glow_frame()
	_skajlajner.visible = true
	var last: Vector3 = slots[slots.size() - 1]
	_put_node(_skajlajner, c + (last - c) * 0.6, atan2(-(c.x - last.x), -(c.z - last.z)))


## OP21-A1: true while Darek's or Lena's racer still drives in view (their drift waits).
func _tandem_late() -> bool:
	for late: Dictionary in _ring_late:
		var node = (late["r"] as Dictionary)["node"]
		if node == _porsze or node == _bawarka:
			return true
	return false


## OP21-A1, on the quarter-second tick: a racer that was in view at the finish drives into its slot
## once it is within RING_GLIDE_M of it (`now`: from where it is, the player is at the ring), or is
## put there once out of view. The finish is 54 m from the ring: in view nothing jumps.
func _ring_late_step(now := false) -> void:
	if _ring_late.is_empty():
		return
	var door: Dictionary = meets[1]["door"]
	var kept: Array[Dictionary] = []
	var moved := false
	for late: Dictionary in _ring_late:
		var r: Dictionary = late["r"]
		var d = r["d"]
		if not (r["glide"] as Dictionary).is_empty():
			kept.append(late)
			continue
		var slot: Vector3 = late["slot"]
		var yaw: float = late["yaw"]
		if graph.works_at(Vector2(slot.x, slot.z), 3.0):
			kept.append(late)
			continue
		if d != null and d.active and not late.get("in", false) and traffic.on_screen(d.pos, 2.0):
			var way := Vector2(d.pos.x - slot.x, d.pos.z - slot.z).length()
			if now or way <= RING_GLIDE_M:
				late["in"] = true
				r["glide"] = {"from": d.pos, "to": slot, "t": 0.0, "dur": clampf(way / GLIDE_V, 1.2, RING_GLIDE_T), "yaw": yaw,
						"e": int(door["e"]), "s": float(door["s"]), "then": "ring"}
			kept.append(late)
			continue
		moved = true
		if r["node"] == _porsze or r["node"] == _bawarka:
			if d != null:
				traffic.remove(d)
				r["d"] = null
			continue
		if d != null and d.active:
			traffic.park(d, int(door["e"]), float(door["s"]), slot, yaw, -1)
		if r["node"] != null:
			_put_node(r["node"], slot, yaw)
	_ring_late = kept
	if not _drifting and not _tandem_late() and _stadium_cast and stage in [Stage.TO_MEET, Stage.MEET2]:
		_drifting = true
	if moved:
		_glow_frame()  # the slabs follow only a racer that took its slot (audit, 21 Dec)


## The pin can go ahead while the cars stay. Retire the cast together once none remains in view.
func _stadium_leave() -> void:
	var c: Vector3 = meets[1]["at"]
	if Vector2(_at.x - c.x, _at.z - c.z).length_squared() <= STADIUM_RETIRE_M * STADIUM_RETIRE_M:
		return
	for r in _racers:
		var d = r["d"]
		if (d != null and d.active or r["node"] != null) and traffic.on_screen(_racer_pos(r), 2.0):
			return
	if _stadium_patrol != null and _stadium_patrol.active and traffic.on_screen(_stadium_patrol.pos, 2.0):
		return
	_retire_stadium_cast()


## Stadium cars stay parked for their whole visit, so they go straight back to the pool.
func _retire_stadium_cast() -> void:
	if _stadium_patrol != null:
		if is_instance_valid(police):
			police.scene_leave(_stadium_patrol)
		_stadium_patrol = null
	if not _stadium_cast:
		return
	_stadium_cast = false
	_ring_late.clear()
	for r in _racers:
		r["glide"] = {}
		var d = r["d"]
		if d != null and d.active and is_instance_valid(traffic):
			if d.parked:
				traffic.drop_parked(d)
			elif r["node"] != null:
				traffic.remove(d)
			else:
				# OP21-A1: a racer still on its way to the ring goes back to plain traffic.
				d.persistent = false
				traffic.stop_racing(d)
	_racers.clear()
	for n: Node3D in [_bawarka, _porsze, _scene]:
		if is_instance_valid(n):
			n.visible = false


## Moving pool cars return to traffic. Parked cars wait for room to merge, and node drivers leave.
func _release_racers() -> void:
	_race_end()
	_retire_stadium_cast()
	for r in _racers:
		var d = r["d"]
		if d != null and d.active:
			if r["node"] != null:
				traffic.remove(d)
			elif d.parked:
				_parked_to_release.append(d)
			else:
				d.persistent = false
				traffic.stop_racing(d)
		if r["node"] != null:
			(r["node"] as Node3D).visible = false
	_racers.clear()
	_release_parked()
	_scene.visible = false
	if hud != null and hud.has_method("set_quest_dots"):
		hud.set_quest_dots(PackedVector2Array(), PackedColorArray())


func _release_parked() -> void:
	var waiting: Array = []
	var reserved := PackedVector3Array()
	for d in _parked_to_release:
		if not d.active or not d.parked:
			continue
		if not traffic.on_screen(d.pos, 2.0):
			# Ring cars are persistent pool cars: remove() would keep them out of the pool for
			# good, drop_parked() clears the flag and returns the driver (daily review 21 Dec).
			traffic.drop_parked(d)
		elif not _merge_parked(d, reserved):
			waiting.append(d)
	_parked_to_release = waiting


func _merge_parked(d, reserved: PackedVector3Array) -> bool:
	var e: int = d.edge
	var lane: int = graph.e_lanes[e] - 1
	var offset := graph.lane_offset(e, lane)
	var player := car.global_position
	var stop := minf(graph.e_s1[e], graph.e_shut[e]) - 3.0
	for k in maxi(0, floori((stop - graph.e_s0[e] - 3.0) / (GRID + 1.0)) + 1):
		var s := stop - k * (GRID + 1.0)
		if not traffic.lane_free(e, lane, s, s, GRID):
			continue
		var p := graph.point_at(e, s, offset)
		var at := Vector3(p.x, graph.height(e, s), p.y)
		if player.distance_to(at) < GRID:
			continue
		var clear := true
		for other in reserved:
			if other.distance_to(at) < GRID:
				clear = false
				break
		if clear:
			reserved.append(at)
			# A parked ex-racer may still carry an offset from leaving its racing line.
			if d is RaceSession.Traffic.Driver:
				d.line_carry = Vector2.ZERO
			traffic.unpark(d, e, lane, s)
			d.persistent = false
			return true
	return false


# --- the meet's frame -------------------------------------------------------------------------

func _scene_frame(dt: float) -> void:
	if _drifting:
		_drift_a += DONUT_W * dt
		var p := Vector3(cos(_drift_a) * DONUT_R, 0.0, sin(_drift_a) * DONUT_R)
		var tangent := Vector3(-sin(_drift_a), 0.0, cos(_drift_a))
		var yaw := atan2(-tangent.x, -tangent.z) + DONUT_SLIP
		var c: Vector3 = _scene.position
		_porsze.global_transform = Transform3D(Basis(Vector3.UP, yaw), c + p)
		_porsze.visible = true
		var back := Basis(Vector3.UP, yaw) * Vector3(0, 0, 1.6)
		_puff(c + p + back + Vector3(0, 0.5, 0))
		if _tandem:
			var a2 := _drift_a - TANDEM_LAG
			var r2 := DONUT_R + TANDEM_OUT
			var p2 := Vector3(cos(a2) * r2, 0.0, sin(a2) * r2)
			var t2 := Vector3(-sin(a2), 0.0, cos(a2))
			var yaw2 := atan2(-t2.x, -t2.z) + DONUT_SLIP + 0.08
			_bawarka.global_transform = Transform3D(Basis(Vector3.UP, yaw2), c + p2)
			_puff(c + p2 + Basis(Vector3.UP, yaw2) * Vector3(0, 0, 1.7) + Vector3(0, 0.5, 0))
	if _smoke.visible:
		var mm := _smoke.multimesh
		for i in SMOKE:
			if _smoke_t[i] >= SMOKE_LIFE:
				continue
			_smoke_t[i] += dt
			var k := _smoke_t[i] / SMOKE_LIFE
			var sc := 0.6 + 1.8 * k
			var at: Vector3 = _smoke_at[i] + Vector3(0, 1.2 * k, 0) - _scene.position
			mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(sc, sc, sc)), at))
			mm.set_instance_color(i, Color(1, 1, 1, 0.42 * (1.0 - k) * (0.0 if Access.calm else 1.0)))
	if _crowd_run > 0.0:
		_crowd_run += dt
		var cm := _crowd.multimesh
		for k in CROWD:
			var p: Vector3 = _crowd_at[k] * (1.0 + _crowd_run * 0.6)
			cm.set_instance_transform(k, Transform3D(Basis(Vector3.UP, atan2(-p.x, -p.z)), p))
		if _crowd_run > 4.0:
			if not _stadium_cast:
				_crowd.visible = false
			_crowd_run = 0.0


func _puff(at: Vector3) -> void:
	if _smoke_t[_smoke_next] < SMOKE_LIFE * 0.35:
		return
	_smoke_t[_smoke_next] = 0.0
	_smoke_at[_smoke_next] = at
	_smoke_next = (_smoke_next + 1) % SMOKE


## The neon slabs under the cars of the ring (where they are now).
func _glow_frame() -> void:
	var mm := _glow.multimesh
	var n := 0
	for r in _racers:
		var k: int = int(r.get("glow", n))
		if k >= mm.instance_count:
			continue
		var p := _racer_pos(r)
		var yaw: float = r["d"].yaw if r["d"] != null else (r["node"] as Node3D).global_rotation.y
		var on: bool = r["d"] == null or r["d"].parked
		mm.set_instance_transform(k, Transform3D(Basis(Vector3.UP, yaw), p - _scene.position + Vector3(0, 0.08, 0)))
		mm.set_instance_color(k, GLOWS[k] if on else Color(0, 0, 0, 0))
		n += 1
	for k in range(n, mm.instance_count):
		if k >= _racers.size():
			mm.set_instance_color(k, Color(0, 0, 0, 0))


# --- the drag ---------------------------------------------------------------------------------

func _target_drag_line() -> void:
	var line_at := strip_at(0.0)
	set_target(Vector2(line_at.x, line_at.z), false, line_at, LINE_R * 0.6)


## On the first night's approach, exhibit one pair while the start line is already available.
func _watch() -> void:
	stage = Stage.WATCH
	_put_node(_skajlajner, strip_at(-12.0, -float(strip["lane_gap"])), strip_yaw())
	if _night != 1:
		return
	_line(DRAG_LINES["watch"], 4.0)
	var prof: Array = sim_run(float(car.accel) * float(car.accel_mult), _player_top() * DRAG_TOP, 0.3, 0.5, false)
	_show_profile = prof[1]
	_show_t = -2.5
	for j in _show_cars.size():
		_put_node(_show_cars[j], strip_at(0.0, -float(strip["lane_gap"]) * j), strip_yaw())
	var run := run_serial
	get_tree().create_timer(5.0).timeout.connect(func() -> void:
		if run == run_serial and stage == Stage.WATCH:
			_line(DRAG_LINES["boss"], 4.0))


func _show_frame(dt: float) -> void:
	var previous := _show_t
	_show_t += dt
	if previous < -1.4 and _show_t >= -1.4 and dialogue != null and dialogue.bubbles != null:
		dialogue.bubbles.say(_show_cars[0], "Start", "3… 2… 1…", "", 1.4, BUBBLE)
	if _show_t < 0.0:
		return
	var leader := profile_at(_show_profile, _show_t)
	var follower := profile_at(_show_profile, _show_t * 0.97)
	_show_cars[0].global_transform = Transform3D(Basis(Vector3.UP, strip_yaw()), strip_at(leader))
	_show_cars[1].global_transform = Transform3D(Basis(Vector3.UP, strip_yaw()), strip_at(follower, -float(strip["lane_gap"])))
	if leader > QUARTER + 140.0:
		_stop_show()


func _stop_show() -> void:
	for c in _show_cars:
		c.visible = false
	_show_profile.clear()


## START DRAG (and REWANŻ): the car on the line next to Tadek, the tree, drag tune, nitro on loan.
func _stage() -> bool:
	if vehicle.is_valid() and bool(vehicle.call()[2]):
		hud.toast("Najpierw wyląduj", "Land first")
		return false
	if police != null and not police.can_stage_drag():
		return false
	hud.hide_pill()
	_hide_meet_banner()
	_drag_attempt += 1
	_stop_show()
	stage = Stage.LINE
	race_committed.emit()
	hide_status()
	clear_target()
	_show_gate(true)
	_tree_t = 0.0
	_green_at = TREE_PRE + 3.0 * TREE_STEP + _rng.randf_range(0.0, TREE_JITTER)
	_launch_grade = ""
	_gear = 0
	_shift_w = -1.0
	_boost_t = 0.0
	_bog_t = 0.0
	_pen_t = 0.0
	_since_perfect = 99.0
	_spin_t = 0.0
	_player_s = 0.0
	_rival_s = 0.0
	_rival_done = -1.0
	drag_time = 0.0
	_restore_car()
	_tuned = true
	_top_was = float(car.top_mult)
	_accel_was = float(car.accel_mult)
	_high_was = float(car.high_mult)
	_fade_was = float(car.drag_fade)
	car.begin_event_nitro(_night >= 2, NITRO_PULL, NITRO_CAP, NITRO_S)
	if place_car.is_valid():
		place_car.call(strip_at(0.0), strip_yaw())
	_put_node(_skajlajner, strip_at(0.0, -float(strip["lane_gap"])), strip_yaw())
	car.high_mult = 1.0  # car balance (PR 4): the drag keeps its own gearing, no top-end share
	car.drag_fade = DRAG_FADE
	if not car.nitro_started.is_connected(_on_nitro):
		car.nitro_started.connect(_on_nitro)
	car.top_mult = _top_was * DRAG_TOP * float(GEARS[0])
	var rr := rival_run(float(car.accel) * _accel_was, float(car.max_speed) * _top_was * DRAG_TOP, _night, randi())
	_rival_profile = rr[0]
	if police != null and "gentle" in police:
		_gentle_was = bool(police.gentle)
		police.gentle = true
		police.drag_active = true
	_clear_strip(true)
	_tree.visible = true
	_tree.ambers = 0
	_tree.green = false
	_tree.red = false
	_tree.since_green = 0.0
	_tree.word = ""
	_tree.queue_redraw()
	_revs = 0.0
	_rev_gas = false
	_tacho.launch = launch_zone(_night)
	_tacho.staging = true
	_tacho.show_touch_hint(false)
	_quiet(true)
	hide_status()
	if dialogue != null and dialogue.bubbles != null:
		dialogue.bubbles.clear()
	_tacho.show_at = SHIFT_SHOW
	_tacho.green_at = SHIFT_AT
	_tacho.gears = GEARS.size()
	_tacho.gear = 0
	_tacho.k = 0.0
	_tacho.kmh = 0.0
	_tacho.grade = "early"
	_tacho.visible = true
	_log("stage: Tadek's run %.2f s (ok %.2f, perfect %.2f), car accel %.2f top %.2f" % [rr[2], rr[3], rr[4],
			float(car.accel) * _accel_was, float(car.max_speed) * _top_was])
	return true


## Called by main.gd after the controls set the car's inputs: on the line and in the run the car
## points down the strip (back to its line if it drifted) and any gas is full gas. On the line the
## gas only revs the engine.
func hold_car(c: Node) -> void:
	if c == null or not (stage == Stage.LINE or stage == Stage.DRAG) or not bool(strip.get("ok", false)):
		return
	hold_inputs(c, strip)
	if stage == Stage.LINE:
		# The launch: the gas revs the engine, the car stays on the line (no false start by gas).
		# N1: a nitro tap on the line waits for the green (car.gd `nitro_wait`), never a false start.
		_rev_gas = float(c.throttle) > 0.05 or bool(c.nitro_on)
		c.throttle = 0.0
		c.nitro_on = false


## hold_car's inputs for a car on a strip ({start, dir, right} as Vector2s), static for the check.
static func hold_inputs(c: Node, on: Dictionary) -> void:
	var p := Vector2(c.global_position.x, c.global_position.z)
	var rel: Vector2 = p - (on["start"] as Vector2)
	var lat := rel.dot(on["right"])
	var d: Vector2 = (on["dir"] as Vector2) - (on["right"] as Vector2) * clampf(lat * 0.04, -0.15, 0.15)
	c.target_dir = Vector3(d.x, 0.0, d.y).normalized()
	c.steer = 0.0
	if float(c.throttle) > 0.05 or bool(c.nitro_on):
		c.throttle = 1.0


## Per frame on the line and in the run.
func _drag_frame(dt: float) -> void:
	var p := Vector2(car.global_position.x, car.global_position.z)
	var rel: Vector2 = p - (strip["start"] as Vector2)
	var player_before := _player_s
	_player_s = rel.dot(strip["dir"])
	var lat := rel.dot(strip["right"])
	if stage == Stage.LINE:
		_tree_t += dt
		var a := clampi(int((_tree_t - TREE_PRE) / TREE_STEP) + 1, 0, 3) if _tree_t >= TREE_PRE else 0
		if a != _tree.ambers:
			_tree.ambers = a
			_tree.queue_redraw()
			if a > 0:
				Access.buzz(30, 0.4)
				hud.cue("count")
		if _player_s > FALSE_M or absf(lat) > 3.0:
			_tree.red = true
			_tree.queue_redraw()
			_line(DRAG_LINES["false"], 3.0)
			_drag_end(false, "false")
			return
		_revs = clampf(_revs + (REV_UP if _rev_gas else -REV_DOWN) * dt, 0.0, 1.0)
		_tacho.k = _revs
		_tacho.kmh = 0.0
		if _tree_t >= _green_at:
			_tree.green = true
			_tree.queue_redraw()
			stage = Stage.DRAG
			car.nitro_wait = false  # A tap kept on the line fires with the green.
			_drag_t = 0.0
			_tacho.staging = false
			_drag_touch_hint()
			_launch(launch_grade(_revs, _night))
			Access.buzz(80, 0.8)
			hud.cue("go")
		return
	_drag_t += dt
	# PT-63: every frame, not every TICK (at 160 km/h a car pulling onto the strip was in the player's lane
	# before the next sweep: night 2's bottle runs hit a dark car about 330 m down).
	_clear_strip()
	var rival_before := _rival_s
	_rival_s = profile_at(_rival_profile, _drag_t)
	_skajlajner.global_transform = Transform3D(Basis(Vector3.UP, strip_yaw()), strip_at(_rival_s, -float(strip["lane_gap"])))
	if _rival_done < 0.0 and _rival_s >= QUARTER:
		_rival_done = crossing_time(rival_before, _rival_s, _drag_t, dt)
	if drag_time <= 0.0:
		if absf(lat) > STRIP_HALF or _player_s < -10.0:
			_drag_end(false, "off")
			return
		if _player_s >= QUARTER:
			drag_time = crossing_time(player_before, _player_s, _drag_t, dt)
	if drag_time > 0.0:
		# Allow a rival crossing in the next sample to count as a tie too.
		if _rival_done >= 0.0 or _drag_t - drag_time >= FINISH_TIE_S:
			var close := _rival_done >= 0.0 and absf(drag_time - _rival_done) < FINISH_TIE_S
			_drag_end(_rival_done < 0.0 or drag_time < _rival_done or close, "line", close)
		return
	if _rival_done > 0.0 and _drag_t > _rival_done + 6.0:
		_drag_end(false, "slow")
		return
	# The gears: yours to shift (the tacho, or the context button); the box only saves a run
	# left on the limiter AUTO_SHIFT s.
	_boost_t = maxf(0.0, _boost_t - dt)
	_bog_t = maxf(0.0, _bog_t - dt)
	_spin_t = maxf(0.0, _spin_t - dt)
	_pen_t = maxf(0.0, _pen_t - dt)
	_since_perfect += dt
	car.accel_mult = _accel_was * float(GEAR_PULL[_gear]) * (SHIFT_BOOST if _boost_t > 0.0 else 1.0) \
			* (LAUNCH_BOG if _bog_t > 0.0 else 1.0) * (_pen_m if _pen_t > 0.0 else 1.0) * (SPIN if _spin_t > 0.0 else 1.0)
	car.top_mult = _top_was * DRAG_TOP * float(GEARS[_gear])
	var cap := float(car.max_speed) * float(car.top_mult)
	var v: float = car.vel.length()
	if _gear < GEARS.size() - 1:
		if v >= cap * SHIFT_AT:
			_shift_w = 0.0 if _shift_w < 0.0 else _shift_w + dt
			if _shift_w >= AUTO_SHIFT:
				_shift("auto")
	_update_tacho(v)
	# PT-50: the button only comes up once there is a shift window.
	if _gear < GEARS.size() - 1 and _tacho.grade != "early" and _button_needed():
		if not hud.pill_shown("drag_shift"):
			hud.show_pill("⬆ BIEG", "⬆ SHIFT", "drag_shift")
	elif hud.pill_shown("drag_shift"):
		hud.hide_pill()
	_tree.since_green += dt
	if _tree.visible and _drag_t > 1.5:
		_tree.visible = false
	elif _tree.visible:
		_tree.queue_redraw()


## Sample the current gear for both the drawing and any tap before the next frame.
func _update_tacho(speed: float) -> void:
	var cap := float(car.max_speed) * _top_was * DRAG_TOP * float(GEARS[_gear])
	_tacho.k = speed / maxf(cap, 0.1)
	_tacho.gear = _gear
	_tacho.kmh = speed * 3.6
	_tacho.grade = shift_grade_at(_tacho.k, _shift_w)


## Teach the screen tap on touch. The pad and keys keep the context button's instruction.
func _drag_touch_hint() -> void:
	_tacho.show_touch_hint(_gear < GEARS.size() - 1 and not _button_needed())


## The drag's quiet screen on or off: the HUD's ticker, notes and toasts, and every bubble.
func _quiet(on: bool) -> void:
	if hud != null and hud.has_method("set_hush"):
		hud.set_hush(on)
	if dialogue != null and dialogue.bubbles != null and "quiet_all" in dialogue.bubbles:
		dialogue.bubbles.quiet_all = on


## Green: the launch's effect, and its word in the count's place (PT-48: a banner under the green
## START! was lost in it; now the launch's word replaces START!, in its own colour).
func _launch(grade: String) -> void:
	_launch_grade = grade
	match grade:
		"perfect":
			_boost_t = BOOST_S
			_tree.word = Lang.pick("IDEALNY START!", "PERFECT LAUNCH!")
			_tree.word_colour = Color("#38f6ff")
		"spin":
			_spin_t = SPIN_S
			_tree.word = Lang.pick("BUKSOWANIE!", "WHEELSPIN!")
			_tree.word_colour = Color("#ffb21e")
		_:
			_bog_t = BOG_S
			_tree.word = Lang.pick("ZA MAŁO OBROTÓW", "BOGGED DOWN")
			_tree.word_colour = Color("#ffb21e")
	_tree.queue_redraw()
	_log("launch: %s (revs %.2f)" % [grade, _revs])


## The active night's tier for Tadek and the pack.
func drag_night() -> int:
	return _night


## Saved club wins plus one, with tier 2 for a legacy club card without wins.
func _saved_night() -> int:
	if wallet == null:
		return 1
	var wins := int(wallet.keep.get("wnrc_wins", 0))
	if wins == 0 and bool(wallet.keep.get("wnrc_member", false)):
		return 2
	return clampi(wins + 1, 1, 4)


## The bottle's burn started in the run: in first or second gear the tyres give up (BUKSOWANIE, the bottle
## gone); within SHOT_WINDOW s after an IDEALNIE it is a STRZAŁ (the burn lasts STRZAL_S).
func _on_nitro() -> void:
	if stage != Stage.DRAG:
		return
	if _gear <= 1:
		car.nitro_cancel()
		_spin_t = SPIN_S
		_show_meet_banner(Lang.pick("BUKSOWANIE!", "WHEELSPIN!"), Color("#ffb21e"))
		_log("bottle: wheelspin in gear %d" % (_gear + 1))
	elif _since_perfect <= SHOT_WINDOW:
		car.nitro_extend(STRZAL_S)
		_show_meet_banner(Lang.pick("STRZAŁ!", "SHOT!"), Color("#38f6ff"))
		_log("bottle: STRZAŁ in gear %d" % (_gear + 1))
	else:
		_log("bottle: plain in gear %d" % (_gear + 1))


func _shift_pressed() -> void:
	if _gear >= GEARS.size() - 1 or drag_time > 0.0:
		return
	_shift(_tacho.grade, _tacho.k)


## A shift: "perfect" (a burst), "good" (just the gear), "short" (the yellow: a bog by how near the
## green), "late" (a slow shift), "early" (a bog), "auto" (the box did it).
func _shift(how: String, k := 1.0) -> void:
	_gear += 1
	_drag_touch_hint()
	_shift_w = -1.0
	_update_tacho(car.vel.length())
	hud.hide_pill()
	match how:
		"perfect":
			_boost_t = BOOST_S
			_since_perfect = 0.0
			_show_meet_banner(Lang.pick("IDEALNIE!", "PERFECT!"), Color("#3cff6a"), 0.7)
			Access.buzz(40, 0.6)
		"early":
			_pen_m = SHORT_MIN
			_pen_t = SHORT_S
			_show_meet_banner(Lang.pick("ZA WCZEŚNIE", "TOO EARLY"), Color("#ffb21e"), 0.7)
		"short":
			_pen_m = short_mult(k)
			_pen_t = SHORT_S
			_show_meet_banner(Lang.pick("KRÓTKO", "SHORT"), Color("#ffe34a"), 0.7)
		"good":
			_show_meet_banner(Lang.pick("DOBRZE", "GOOD"), Color("#f2f2f2"), 0.7)
		"late":
			_pen_m = LATE_MULT
			_pen_t = LATE_S
			_show_meet_banner(Lang.pick("ZA PÓŹNO", "LATE"), Color("#ffb21e"), 0.7)
		"auto":
			_pen_m = LATE_MULT
			_pen_t = LATE_S
			_show_meet_banner(Lang.pick("SPÓŹNIONY BIEG", "MISSED SHIFT"), Color("#ffb21e"), 0.7)
		_:
			_show_meet_banner("BIEG %d" % (_gear + 1), Color("#f2f2f2"), 0.7)
	_log("shift to %d: %s" % [_gear + 1, how])


## The card can show Tadek's finish even when the player crosses first. His 30 Hz profile stops
## at the finish, with its last segment carried forward by profile_at when the last sample falls short.
func _rival_finish_time() -> float:
	if _rival_done >= 0.0:
		return _rival_done
	var last := _rival_profile.size() - 1
	return crossing_time(_rival_profile[last - 1], _rival_profile[last], last / 30.0, 1.0 / 30.0)


## The run is over: the card. `how`: "line" (crossed it), "false", "off", "slow".
func _drag_end(won: bool, how: String, close := false) -> void:
	stage = Stage.RESULT
	drag_won = won
	# Astra bug hunt 2026-12-07 S2-4 (E07, A09): a void run leaves the chapter's last real result alone.
	_drag_valid = how not in ["false", "off"]
	if _drag_valid:
		result = Result.GOLD if won else Result.SILVER
	_restore_car()
	hud.hide_pill()
	_hide_meet_banner()
	_tacho.visible = false
	_quiet(false)
	_tree.visible = how == "false"
	if _tree.visible:
		# Astra bug hunt 2026-12-07 E21: this timeout must leave a rematch's lights alone.
		var run := run_serial
		var attempt := _drag_attempt
		get_tree().create_timer(2.0).timeout.connect(func() -> void:
			if run == run_serial and attempt == _drag_attempt and stage == Stage.RESULT:
				_tree.visible = false)
	hud.cue("win" if won else "fail")
	var pay: Array = DRAG_PAY if won else DRAG_LOSE
	# The night's pot (critique 3.1): a win doubles it and pays it all; a loss halves it, and it is
	# paid when the card is closed (a rematch risks it again).
	var pot_was := pot
	var cashed := 0
	var respect_gain := 0 if not won and _pot_halved else int(pay[1])
	if _drag_valid:
		if won:
			cashed = pot * 2
			pot = 0
		else:
			pot = pot / 2
			_pot_halved = true
	pay = [cashed, respect_gain]
	# A jump start or a run off the strip is no run: nothing paid, nothing counted (before, the
	# loser's respect and a job tick for a tap of the gas on the line, again with every REWANŻ).
	if wallet != null and _drag_valid:
		# The pot, result and prize must survive together, even when there is no new record.
		var prize: String = wallet.settle(func() -> String:
			# Astra bug hunt 2026-12-07 A08, E06: save the unclaimed pot with the loss that earned it.
			wallet.clear_meet_rematch()
			wallet.clear_meet_night()
			wallet.set_pending_meet_pot(pot)
			# A first loss also settles the chapter so REMATCH can save a replay mark.
			pay_and_bank(int(pay[0]), int(pay[1]), "meet_drag")
			if won:
				wallet.keep["wnrc_member"] = true
				wallet.keep["wnrc_wins"] = int(wallet.keep.get("wnrc_wins", 0)) + 1
				wallet.record("drag_402", drag_time)
			return Upgrades.meet_prize(wallet.cars, wallet.keep, won, int(Time.get_date_string_from_system().replace("-", "")))
		)
		if prize != "":
			var said := _w("bawarka_" + prize)
			hud.toast(str(said[0]), str(said[1]))
	elif wallet != null and _pot_halved:
		# A void rematch returns an earned stake to the payout card.
		wallet.settle(func() -> void:
			wallet.clear_meet_rematch()
			wallet.clear_meet_night()
			wallet.set_pending_meet_pot(pot)
			# Clear the run mark through the kit without issuing a receipt for a void drag.
			pay_and_bank(0, 0, "", false)
			wallet.save()
		)
	var launch_words: Array[String] = ["—", "—"]
	match _launch_grade:
		"perfect": launch_words = ["idealny", "perfect"]
		"spin": launch_words = ["buksowanie", "wheelspin"]
		"bog": launch_words = ["za mało obrotów", "bogged down"]
	var tad := "%.2f s" % _rival_finish_time()
	var body := ""
	var body_en := ""
	var title := ""
	var title_en := ""
	match how:
		"false":
			title = "FALSTART"
			title_en = "FALSE START"
			body = "Ruszyłeś przed zielonym. %s" % MOTTO[0]
			body_en = "You went before the green. %s" % MOTTO[1]
		"off":
			title = "POZA PASEM"
			title_en = "OFF THE STRIP"
			body = "Drag jedzie się prosto. Prawie jak życie."
			body_en = "A drag goes straight. Almost like life."
		_:
			title = "RESPEKT!" if won else "TADEK WYGRAŁ"
			title_en = "RESPECT!" if won else "TADEK WON"
			body = "Ty %s · start %s · Tadek %s. %s" % ["%.2f s" % drag_time if drag_time > 0.0 else "—", launch_words[0], tad,
					"Karta klubu %s jest twoja." % CLUB if won else MOTTO[0]]
			body_en = "You %s · launch %s · Tadek %s. %s" % ["%.2f s" % drag_time if drag_time > 0.0 else "—", launch_words[1], tad,
					"The %s card is yours." % CLUB if won else MOTTO[1]]
			if close:
				body = "Finisz o włos! " + body
				body_en = "Close finish! " + body_en
	if not _drag_valid:
		var w := _w("pot_wait")
		body += str(w[0]) % pot
		body_en += str(w[1]) % pot
	elif won:
		var w := _w("pot_win")
		body += str(w[0]) % [pot_was, cashed, pay[1]]
		body_en += str(w[1]) % [pot_was, cashed, pay[1]]
	else:
		var w := _w("pot_lose")
		body += str(w[0]) % [pot_was, pot, pay[1]]
		body_en += str(w[1]) % [pot_was, pot, pay[1]]
	var buttons := PackedStringArray(["OK|OK"]) if won else PackedStringArray(["REWANŻ|REMATCH", "KONIEC|DONE"])
	show_card([title, title_en], [body, body_en], buttons, RESULT_LIFE)
	_line(DRAG_LINES["win" if won else ("false" if how == "false" else "lose")], 4.0)
	_log("drag %s (%s): you %.3f s, launch %s, Tadek %s" % ["won" if won else "lost", how, drag_time, _launch_grade, tad])


## The car carries the drag's borrowed tuning while staged or running.
func tuned() -> bool:
	return _tuned


## Give the road car back its own tuning and bottle before leaving the strip.
func _restore_car() -> void:
	if not _tuned or not is_instance_valid(car):
		return
	_tuned = false
	car.top_mult = _top_was
	car.accel_mult = _accel_was
	car.high_mult = _high_was
	car.drag_fade = _fade_was
	if car.nitro_started.is_connected(_on_nitro):
		car.nitro_started.disconnect(_on_nitro)
	car.end_event_nitro()
	if is_instance_valid(police) and "gentle" in police:
		police.gentle = _gentle_was
		police.drag_active = false


func _exit_tree() -> void:
	# The whole game quitting takes the police and the traffic out first: nothing to give back then.
	if is_instance_valid(police) and police.is_inside_tree():
		_retire_stadium_cast()
	_search_end()
	_restore_car()


## Ordinary traffic off the strip (out of the cars' way): all of it at the line, then any car that
## wanders in ahead.
func _clear_strip(all := false) -> void:
	if traffic == null or not bool(strip.get("ok", false)):
		return
	for d in traffic.drivers().duplicate():
		if d.persistent or d.parked or d.ghost:
			continue
		var rel := Vector2(d.pos.x, d.pos.z) - (strip["start"] as Vector2)
		var along := rel.dot(strip["dir"])
		var side := rel.dot(strip["right"])
		if along > (-40.0 if all else _player_s + CLEAR_AHEAD) and along < QUARTER + RUN_OUT and absf(side + float(strip["lane_gap"]) * 0.5) < 9.0 \
				and absf(d.pos.y - strip_at(along).y) < STRIP_LEVEL:
			traffic.remove(d)


# --- the end ----------------------------------------------------------------------------------

## The result card's buttons: REWANŻ (after a loss) puts the car back on the line; OK and
## KONIEC end the night.
func _card_pressed(i: int) -> void:
	if i == 0 and not drag_won:
		if not _stage():
			_card_up = true
			_put_card()
		else:
			attempt.emit("rebank", {})  # code review 13 Dec: the rematch's result banks too, not only the first loss
			if wallet != null:
				_restake_pot()
	else:
		_pay_pot()
		finish()


## REWANŻ exchanges the pending payout for a countdown checkpoint in the same save as its run mark.
func _restake_pot() -> void:
	wallet.settle(func() -> void:
		var pending: bool = wallet.clear_pending_meet_pot()
		if run_story != "" and story_mark.is_valid():
			wallet.set_meet_rematch(pot, _pot_halved)
			wallet.set_meet_night(_night)
			if _marked == "":
				_marked = run_story
				story_mark.call(_marked, true)
			wallet.save()
		elif pending:
			wallet.save()
	)


## Nobody pressed the result card for RESULT_LIFE s: the night ends (no rematch by itself).
func _card_expired() -> void:
	_pay_pot()
	finish()


## A completed loss pays the halved pot when the card closes. Wins are paid at the line.
func _pay_pot() -> void:
	if not _pot_halved:
		return
	if pot > 0 and wallet != null:
		wallet.clear_pending_meet_pot()
		wallet.pay(pot, 0, "")
		var w := _w("pot_paid")
		hud.toast(str(w[0]) % pot, str(w[1]) % pot)
	_log("pot paid: %d" % pot)
	pot = 0


## The full map's "✕ Quit" and the status ✕ (the kit's `abort`) give up in every beat under way.
func _can_abort() -> bool:
	return can_quit(stage)


## The ✕: the meet's crowd and parked cars go too (only the pin hid them before), and the
## raid's chase is called off.
func drop(by_player: bool) -> void:
	_scene.visible = false
	_crowd_run = 0.0
	_drifting = false
	_tandem = false
	if police != null and police.has_method("stand_down"):
		police.stand_down()
	_log("gave up in %s" % STAGES[stage])
	if phase == Phase.RUN and wallet != null:
		wallet.clear_meet_rematch()
		wallet.clear_meet_night()  # the kit clears and saves the associated run mark
	super.drop(by_player)


## Closing a void result also retires the night's checkpoint with its run mark.
func finish(how := "done") -> void:
	if wallet != null and run_story == "meet":
		wallet.clear_meet_rematch()
		wallet.clear_meet_night()
	super.finish(how)


func _quit_words() -> Array:
	return ["„Spoko, następnym razem.” Darek odjeżdża bokiem.", "\"No worries, next time.\" Darek leaves sideways."]


## Back to free play (the kit calls this at every end: a call or an offer turned down or not
## answered, the ✕, the result card closed). After a night: the car's own tune back, the racers
## back to traffic, everything of the drag down (the rescue calls go on by themselves: `rescue_calls`).
func _ended() -> void:
	var was_on := stage != Stage.NONE
	if was_on:
		_stop_tell()
		_hide_meet_banner()
		if stage == Stage.LINE or stage == Stage.DRAG:
			_restore_car()
		hud.hide_pill()
		_release_racers()
		_tree.visible = false
		_tacho.visible = false
		_quiet(false)
		_show_gate(false)
		for n: Node3D in [_bawarka, _porsze, _skajlajner]:
			n.visible = false
		_stop_show()
		if dialogue != null and dialogue.bubbles != null:
			for speaker in [FRIEND, DRIFTER, BOSS, "Widz", "Start"]:
				dialogue.bubbles.forget(speaker)
		_cordon_leave(true)
		_search_end()
	stage = Stage.NONE
	_hold_t = 0.0
	_crowd_due = 0
	# The dice as they always rolled: once when the call came by the clock (`call_in` ran out),
	# and once more after a night.
	if call_in <= 0.0:
		call_in = _rng.randf_range(NEXT_CALL.x, NEXT_CALL.y)
	if was_on:
		call_in = _rng.randf_range(NEXT_CALL.x, NEXT_CALL.y)


## --meet-at=raid|race|meet2|drag|stage: jump to that beat (tests and screenshots).
func jump(beat: String) -> void:
	if not _course_ready():
		return
	if phase == Phase.IDLE:
		start()
	if _tell_t >= 0.0:
		_stop_tell()
	match beat:
		"meet":
			if place_car.is_valid():
				place_car.call(meets[0]["gap"], 0.0)
			_start_meet(0)
		"raid":
			_start_meet(0)
			_raid()
		"race":
			_start_meet(0)
			_scatter()
			_pin()
		"meet2":
			_start_meet(0)
			_scatter()
			meet_i = 0
			_start_race()
			if place_car.is_valid():
				place_car.call(meets[1]["gap"], 0.0)
			_race_done(1)
			var directions := _meet_directions()
			hud.dismiss_toast(directions[0], directions[1])
			_start_meet(1)
		"drag", "stage":
			# PT-73: the jump skips the drive and can leave its approach toast on the drag screen.
			var directions := _meet_directions()
			hud.dismiss_toast(directions[0], directions[1])
			_search_end()
			_release_racers()
			_scene.visible = false
			meet_i = 1
			_target_drag_line()
			if place_car.is_valid():
				place_car.call(strip_at(-30.0), strip_yaw())
			_show_gate(true)
			_watch()
			if beat == "stage":
				_stage()
	_log("jump to %s" % beat)
