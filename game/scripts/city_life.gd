extends Node3D
## Loop MW-4 (docs/design/vision.md 3.4, 3.7, 4.7 and section 5's MW-4 row): everyday life and
## trends.
##  - **Dog walkers** (06:30-01:00, with quieter late mornings, afternoons and nights; twice as many round
##    Plac Zbawiciela and in Powiśle): a walker (a pedestrian guest) on a footway with a dog on the lead ahead, three
##    dogs (long and low, squat and flat-faced, big and fluffy); the dog stops at the trees by the
##    footway for 3-6 s while the walker waits. A horn within 15 m (the player has none yet: the AI
##    cars' horns, traffic.gd's held-up and bumped drivers) makes the dog bark (three sizes) and
##    the walker say a `dog_walkers` `horn` line, at most once a minute. The influencer dog at Plac
##    Zbawiciela with three photographers (E27), the ball on the Kopernik roof (E16).
##  - **Cyclists** on the cycle paths (06:00-22:00, more at the rush hours): commuters, Rowerilo's
##    cream bikes with a grey basket, cargo bikes with a child; a row of parked Rowerilo bikes at
##    the dock (`rowerilo_dock`). A car parked on a cycle path for 3 s gets a bell and a `cyclists`
##    `lane` line (once per 45 s). A Rowerilo rider followed 400 m: E28.
##  - **Runners**: singles on the boulevards and in the parks (06-08, fewer at 11-14, 18-21); KOLKA
##    on Wednesdays at 19:00 from Centrum Nauki Kopernik to Most Poniatowskiego and back (12-20 in pale yellow,
##    mint and white, a footway A* route); the Zając (the car beside the club, 9-14 km/h, 600 m:
##    the `runners` `zajac` cheer, E29's +40 respect once).
##  - **Hyrax** on Saturdays 09-17 on the stadium's forecourt: a cordon of barriers, a loop of
##    runners, a HYRAX banner, E30 (a lap); Łuber's `hurry` riders go there that morning.
##  - **The Wiralek trend cycle**: three slots (Plac Zbawiciela, Chmielna, Tamka), a trend each
##    for 7 days and a WKRÓTCE day (`slot_state`); the queue (crowds.gd's `trend` sites) by the day;
##    a fascia per slot in the pixel font; E18, E19. Fat Thursday at Lukrownia (Live or --date):
##    a queue of 60 from 06:00 to 18:00 (E20 is egg_book's `pass` with the `lukrownia` crowd).
## Drawing: the walkers, runners, Kolka, the Hyrax loop and the photographers are pedestrians.gd's
## guests (+0 draw calls); the dogs, the cordon's barriers and the ball one city MultiMesh of a
## four-shape family (+1 in view); the riders and the parked bikes one more (+1: there is no
## rider MultiMesh to share yet); loop MW-2's Pędzik couriers (parodies.md 4: 4 by day, 6 at
## night, on the cycle paths and the footways, magenta, the square backpack) one more of their own
## (+1 in view: not in the bike family's four); loop couriers (parodies.md 4.2): 3 more by day, 5 at
## night ride the roads' kerb edge (the lane graph's outer lane, KERB_IN in from the kerb), 1 or 2
## couriers wait by each kebab stand near the view at night (the rider mesh's standing shape, their
## bikes parked beside them; courier_race.gd's challenger is one of them), and within 4 m of the car's
## path a rider swerves onto the footway or, with no room, hops; all in the same MultiMesh (+0); the fascias and the banner a
## mesh each, near them. No sun shadow. The logic ticks at 2 Hz; the movers step at 15 Hz
## (walkers, runners and far riders at 7.5 Hz) only while something is near the view; far from
## all of it nothing but the tick runs. The rules are static functions (check_city_life.gd runs them on synthetic clocks and dates).

const TickTurns := preload("res://scripts/tick_turns.gd")
const Exposure := preload("res://scripts/street_exposure.gd")
const Rules := preload("res://scripts/road_rules.gd")
const Models := preload("res://scripts/models.gd")
const RiderModels := preload("res://scripts/rider_models.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")
const Crowds := preload("res://scripts/crowds.gd")
const EggBook := preload("res://scripts/egg_book.gd")
const RiderGlide := preload("res://scripts/rider_glide.gd")
const BikeRiders := preload("res://scripts/bike_riders.gd")
const FigureDetail := preload("res://scripts/figure_detail.gd")
const Pedestrians := preload("res://scripts/pedestrians.gd")
const WalkerIndex := preload("res://scripts/walker_index.gd")
const Traffic := preload("res://scripts/traffic.gd")
const BoulevardLife := preload("res://scripts/boulevard_life.gd")
const KladkaLife := preload("res://scripts/kladka_life.gd")
const JarmarkLife := preload("res://scripts/jarmark_life.gd")
const WiechaLife := preload("res://scripts/wiecha_life.gd")
const NorblinLife := preload("res://scripts/norblin_life.gd")
const Props := preload("res://scripts/props.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const ScooterZones := preload("res://scripts/scooter_zones.gd")
const DevFlags := preload("res://scripts/dev_flags.gd")
const Sfx := preload("res://scripts/sfx.gd")

## Seconds between two ticks of the logic, and between two moves of the movers.
const TICK := 0.5
const MOVE_TICK := 1.0 / 15.0
## Walkers and runners step at half the rate unless within FAR_CAR of the car (15 m: at 50 km/h
## the car is 8 steps away; the steps between keep clear of where it will be); riders in sight every time.
const FAR_CAR := 15.0
## A mover off screen at the last tick steps every OFF_EVERY-th step (3.75 Hz), the time saved
## up; within FAR_CAR of the car it steps every time.
const OFF_EVERY := 4
## Metres around the view's ground rectangle that still count as on screen (a mover walking in
## is at the full rate before it shows).
const VIS_MARGIN := 8.0
## The movers' kinds as ints for the step (`kd`; `kind` stays the word).
const DOG_K := 0
const RIDER_K := 1
const RUNNER_K := 2
## Loop MW-2: a Pędzik courier (a rider in its own MultiMesh).
const PEDZIK_K := 3
## F's scooter chaos (2026-11-19, docs/design/kukuryznik.md): a Kukuryźnik rider (the parody of the
## fat-tyre e-scooters of the "kukiriniarze" memes), in a MultiMesh of its own.
const SCOOT_K := 4
## The Kukuryźnik family's shapes: one rider (a speaker on the bar), two on one deck, the wipeout
## (the scooter on its side, the rider sitting by it, phone up) and the stop (standing beside it,
## phone at the ear: the call, the kebab-stand gang). A wheelie is the solo shape pitched up.
const SC_SOLO := 0
const SC_DUO := 1
const SC_GLEBA := 2
const SC_PHONE := 3
## Six three-part crashes, four two-rider crashes, and the stand cast share this buffer.
const KUK_CAP := 44
const CORN_NO_BIKE := RiderModels.Corn.NO_BIKE
const CORN_NO_RIDER := RiderModels.Corn.NO_RIDER
const CORN_CRASH := RiderModels.Corn.CRASH
const CORN_CAP := RiderModels.Corn.CAP
const CORN_SCOOTER := 16 << CORN_NO_RIDER
const CORN_PERSON := (16 << CORN_NO_BIKE) | (16 << CORN_NO_RIDER) | (16 << CORN_CRASH)
const CORN_STAR := 0
const CORN_SIT := 1
const CORN_RUN := 2
const CORN_FIST := 3
const GANG_HOURS := [[11.0, 24.0], [0.0, 2.0]]
const GANG_EVERY := 180.0
const GANG_TEST_EVERY := 25.0
const GANG_N := Vector2i(4, 6)
const GANG_ACC := 2.35
const GANG_TURN := 1.55
const GANG_SPACING := 2.55
const GANG_IN := 0.7
## Round a standing car: seen from so far (m), this clear of its side, at most this far over.
const GANG_LOOK := 15.0
## Room a rider takes in the lane, lying down too (length, width).
const GANG_BODY := Vector2(1.7, 0.9)
const GANG_CLEAR := 0.75
## Beside a town car: an elbow's room, so that they squeeze by along the kerb.
const GANG_TOWN_CLEAR := 0.5
const GANG_CARS_R := 60.0
## A closed lane: seen this far ahead, and the first rider stops this far before it (m).
const GANG_WORKS_LOOK := 26.0
const GANG_WORKS_ROOM := 5.0
## Past the clear depth of the picture: half the longest column and a little (m).
const GANG_BEYOND := 12.0
## A gang can start farther out than the other riders, so it is kept farther out too (m).
const GANG_KEEP := 320.0
const GANG_LEAN_OUT := 4.0
const GANG_CIRCLE_R := 1.16
const GANG_CIRCLE_T := 9.6
const CORN_GRAVITY := 12.0
const CORN_SLIDE := 0.37
const CORN_RISE := 0.44
const CORN_RUN_V := 5.0
const CORN_FIST_T := 0.48
const CORN_BOWL_DELAY := 0.26
const CORN_BOWL_R2 := 16.0
## On the ground they keep this far from the side of a car that stands or creeps (m), and step aside this fast (m/s).
const CORN_CLEAR := 0.5
## The gang's people and scooters come to rest this far from each other where the pavement lets them, and a scooter on its side
## reaches CORN_BAR m from its middle to its wheels and to its bar.
const CORN_ROOM := 1.6
const CORN_BAR := 0.78
const CORN_BAR_LESS := 0.4
const CORN_LEGS := 0.6
const CORN_TWIST := 0.8
## Turns of the flight (radians) and shares of its length tried until the place is free.
const CORN_TRIES := [Vector2(0.0, 1.0), Vector2(0.4, 1.0), Vector2(-0.4, 1.0), Vector2(0.0, 0.7), Vector2(0.5, 0.7), Vector2(-0.5, 0.7), Vector2(0.8, 1.0), Vector2(-0.8, 1.0),
		Vector2(0.0, 0.45), Vector2(0.7, 0.45), Vector2(-0.7, 0.45), Vector2(1.1, 0.8), Vector2(-1.1, 0.8), Vector2(1.1, 1.3), Vector2(-1.1, 1.3)]
const CORN_ASIDE_V := 6.0
## A circle needs this much empty lane behind it (m).
const GANG_CIRCLE_ROAD := 50.0
## Back on the deck, the gang can be hit again after this long (s).
const GANG_AGAIN := 0.8
## Riders near the view by the hour: [from, to, count], with more in the afternoon and evening.
const SCOOT_HOURS := [[0.0, 2.5, 2], [7.0, 14.0, 1], [14.0, 22.0, 4], [22.0, 24.0, 3]]
## 20-29 km/h on a path or a kerb, a little over a cyclist; an overtake goes up to SCOOT_TOP (50 km/h). F
## 2026-12-26: at the 36-54 and 100 km/h of the first version they "fly about too sharply".
const SCOOT_V := Vector2(5.5, 8.0)
const SCOOT_TOP := 14.0
## Where a new one rides: the kerb edge of a road, else a footway (the rest on the cycle paths).
const SCOOT_KERB := 0.35
const SCOOT_FOOT := 0.25
const SCOOT_DUO_SHARE := 0.25
const SCOOT_WHEELIE := 0.15
const WHEELIE_PITCH := 0.28
const HOODIES := ["#1d1f24", "#2b2c2f", "#4a4d52", "#6b6f3a", "#e8e4d8", "#c8282a", "#2f6fb5", "#b8f03a"]
const SCOOT_BUBBLE := Color("#ff8a1f")
## Walkers within LEAP_R m of the point LEAP_AHEAD m ahead of a rider on a footway leap aside
## (LEAP_R_EDGE beside a cycle path or a kerb: only the ones right at its edge); a shout at most
## every SHOUT_GAP s.
const LEAP_R := 3.5
const LEAP_R_EDGE := 1.6
const LEAP_AHEAD := 3.0
const SHOUT_GAP := 18.0
## The overtake: a kerb rider within OVERTAKE_R m behind the car going its way at OVERTAKE_KMH or
## more speeds up to the car's speed + OVERTAKE_PLUS m/s, passes, says his line; past OVERTAKE_DROP m
## (or the car slow) he is back to his own speed. A car too fast to pass at SCOOT_TOP he leaves alone,
## also one that speeds up while he is still behind: under half of OVERTAKE_PLUS left, he gives up.
const OVERTAKE_R := 16.0
const OVERTAKE_KMH := 20.0
const OVERTAKE_PLUS := 3.0
const OVERTAKE_DROP := 40.0
## The encounters (one at a time, every ENC_GAP s): a rider ENC_NEAR m from the view wipes out
## (GLEBA_T s on the ground) or stops for a call (MAMA_T s). They and the mob are small moments of
## the street's beat (road_rules.gd): it spaces them from the others' and rests a kind that was seen.
const ENC_GAP := Vector2(45.0, 100.0)
## A look for a rider that found none is repeated after ENC_RETRY s, an encounter nobody saw is made up
## for after ENC_MISSED s. From a moving car the rider is at least ENC_AHEAD m ahead, else it is gone
## before the player reads it.
const ENC_RETRY := 1.0
const ENC_MISSED := 8.0
const ENC_AHEAD := 5.0
const WIPEOUT := &"scooter_wipeout"
const PHONE_STOP := &"scooter_phone"
const MOB := &"scooter_mob"
const ENC_NEAR := Vector2(12.0, 80.0)
const GLEBA_SHARE := 0.55
const GLEBA_T := 7.0
const MAMA_T := 9.0
## The Kukuryźnik Mob: a column of MOB_N at night (MOB_HOURS), MOB_GAP_M m apart, at most every
## MOB_EVERY s, for MOB_LIFE s at most.
const MOB_HOURS := [[22.5, 24.0], [0.0, 2.0]]
const MOB_N := Vector2i(4, 5)
const MOB_GAP_M := 8.0  # from behind the car closer riders close up into one lump
const MOB_EVERY := 600.0
const MOB_LIFE := 120.0
const MOB_R := Vector2(40.0, 110.0)
## The gang at a kebab stand at night (one stand in three, by the day): GANG_SPOTS beside the kiosk,
## their scooters by them; a line when the car rolls by within GANG_TALK_R m under 25 km/h.
const GANG_SPOTS := [Vector2(5.4, -0.9), Vector2(-5.4, -0.9), Vector2(6.6, -1.4)]
const GANG_TALK_R := 9.0
const GANG_GAP := 60.0
## KEBAB FM's host on them, at most every SC_RADIO_GAP s, once one was seen near the car.
const SC_RADIO_GAP := 420.0
## Fun drives lane C (F 2026-12-10): the player's car driving at a Kukuryźnik or a Pędzik courier
## (BUMP_KMH or more, him within BUMP_LINE m of its line, ahead of its back) bumps him: he wobbles
## WOBBLE_T s, tips over softly in FALL_T s (BUMP_ROLL on his side; a Kukuryźnik lies in the wipeout
## shape), stays down DOWN_T s, gets up in UP_T s and shouts after the car, then rides on. The
## clearing keeps him off the car all along: nobody is ever hurt, and a bump pays nothing (the reaction
## is the joke, Astra's tone rule). Once per rider every BUMP_AGAIN s. +0 draw calls (their MultiMeshes).
const BUMP_KMH := 12.0
const BUMP_LINE := 1.5
const WOBBLE_T := 0.6
const FALL_T := 0.35
const DOWN_T := 1.6
const UP_T := 0.45
const BUMP_T := WOBBLE_T + FALL_T + DOWN_T + UP_T + 0.3
const BUMP_ROLL := 1.35
const BUMP_AGAIN := 8.0
## Bikes phase B (Astra's reactions plan 3, Opus-reviewed): the bump carries the rider on along his
## path, CARRY_SHARE of the car's speed (CARRY_MOST m/s at most) braking to a stop in CARRY_T s. A
## Kukuryźnik duo stays up: a DUO_HOP m hop and two shrinking balance corrections over DUO_T s, the
## line at DUO_SAY s. A Pędzik steps down off his bike and checks his bag (props.gd PEDZIK_DISMOUNT,
## PEDZIK_BAG), his line PEDZIK_SAY s into the bag check.
const CARRY_SHARE := 0.45
const CARRY_MOST := 6.0
const CARRY_T := 0.45
const DUO_T := 1.6
const DUO_HOP := 0.2
const DUO_HOP_T := 0.4
const DUO_ROLL := 0.22
const DUO_SAY := 1.0
const PEDZIK_SAY := 0.4
## The walkers' dives (pedestrians.gd `dive`): checked every MOVE_TICK, a line at most every DIVE_SAY_GAP s.
const DIVE_SAY_GAP := 15.0
## Movers live within NEAR_R m of the view's focus; they start SPAWN_R m from it.
const NEAR_R := 200.0
const SPAWN_R := Vector2(25.0, 150.0)
## The footway and cycle path grid, the trees' grid (m).
const CELL := 64.0
const TREE_CELL := 32.0
## The car: no mover within CLEAR m of its middle (pushed aside), its footprint for the soak.
const CLEAR := 3.0
const CAR_HALF := Vector2(0.9, 2.0)
## The player's own half size now (car.gd `refitted`: the sightseeing bus is longer than a car).
var _car_half := CAR_HALF
## Which way it points.
var _car_way := Vector2.UP
## clear_of_car's `reach` for the vehicle driven now, as it points now.
var _car_long := Vector2.ZERO
const BODY_R := 0.3

## Dogs (vision 3.7): the pool, the walkers by the view, twice in the zones.
const DOG_CAP := 24
const DOG_BASE := 9
const DOG_ZONE := 2.0
const ZONE_R := 450.0
## [from, to, weight]: the late-morning walk is quieter than the morning and lunchtime walks.
const DOG_WEAK_HOURS := [[6.5, 9.0, 1.0], [9.0, 12.5, 0.6], [12.5, 14.5, 1.0], [19.0, 22.5, 1.0]]
const DOG_HOURS := DOG_WEAK_HOURS + [[14.5, 19.0, 0.7], [22.5, 1.0, 0.4]]
const TREE_NEAR := 3.5
const TREE_WAIT := Vector2(3.0, 6.0)
const HORN_R := 15.0
## A walker's horn line at most once per LINE_GAP s; a dog barks at most every BARK_GAP s.
const LINE_GAP := 60.0
const BARK_GAP := 2.0
const LEAD := 1.6
## The walkers' dogs drawn a little bigger than life, to read at 80 m on the phone *guess*.
const DOG_SCALE := 1.35
const BARKS := ["bark_small", "bark_mid", "bark_big"]
## The last two paints select dark or cream markings using the actor material's two-tone paint.
const COATS := [Color("#2b2622"), Color("#f2efe8"), Color("#7a4a2a"), Color("#c77936"),
		Color(0.65, 4.64, 0.68), Color(0.86, 6.10, 0.10)]
const JUMPER := 5
## F's ask (2026-11-01, docs/design/packs.md): a share of the walkers are big guys (broader and
## taller, in a dark tracksuit) with a tiny dog (the fluffy shape at TINY_DOG of the walkers' dogs,
## pale coats); a slow car near one gets his `tiny` line, at most once per TINY_GAP s.
const BIG_SCALE := Vector3(1.32, 1.1, 1.25)
const TINY_DOG := 0.42
## The fluffy one's model is a big dog already: at the full scale he stood chest-high to people behind the car.
const FLUFFY_DOG := 0.75
const BIG_SHIRTS := ["#1c2230", "#2b2c2f", "#25272d", "#3a3b3f", "#1f2a44"]
const TINY_COATS := ["#f7f5ef", "#efe6cf", "#e8d3c0", "#f4e4ea"]
const TINY_NEAR := 12.0
const TINY_KMH := 15.0
const TINY_GAP := 40.0
## The family's shapes: three dogs, the cordon's barrier.
enum { LONG, SQUAT, FLUFFY, BARRIER }
enum { SOLO, TINY, PULL, PAIR, PACK }
const DOG_GROUP := [1, 1, 1, 2, 4]
const DOG_LINES := ["", "tiny", "pull", "pair", "pack"]

## Cyclists (vision 3.7).
const RIDERS_MAX := 12
## Loop MW-2 (parodies.md 4.2): Pędzik couriers round the view, by day and at night (× 1.5), the
## pool, their speed (m/s), the near miss (m) and its bubble's gap (s); half ride the footways.
const PEDZIK_DAY := 4
const PEDZIK_NIGHT := 6
const PEDZIK_CAP := 16
const PEDZIK_V := Vector2(5.0, 7.0)
const PEDZIK_MISS := 4.0
const PEDZIK_GAP := 30.0
const PEDZIK_FOOT := 0.5
## Loop couriers (parodies.md 4.2): the kerb riders, on top of the path riders above: 3 round the
## view by day, 5 at night (× 1.5, rounded), on the outer lane's kerb edge of the lane graph's roads.
const KERB_DAY := 3
const KERB_NIGHT := 5
## A kerb rider's middle this far in from the kerb (m; parodies.md says 0.6 m: at 0.45 his bike's
## inner edge is 0.7 m out, clear of a car on a 3 m lane), and the lanes he rides: at least KERB_LW
## wide, no living street (class 3), no tunnel.
const KERB_IN := 0.45
const KERB_LW := 2.9
## A road with a cycle path this close to its kerb line (m) is no kerb rider's road: the bikes use the path.
const CYCLE_BESIDE := 14.0
## The dodge (parodies.md 4.2): a Pędzik rider whose closest approach to the car over the next
## DODGE_T s is within PEDZIK_MISS swerves SWERVE_OUT m past the kerb onto the footway (SWERVE_RATE
## m/s sideways), or hops (HOP_T s, HOP_H m up: a bunny hop) where there is no room; back to his
## line CALM_T s after the car is clear. He looks far enough ahead to move over gently (F 2026-12-26).
const DODGE_T := 1.6
const SWERVE_OUT := 1.4
const SWERVE_RATE := 1.4
const CALM_T := 1.0
const HOP_T := 0.45
const HOP_H := 0.2
const DODGE_NONE := 0
const DODGE_SWERVE := 1
const DODGE_HOP := 2
## Loop couriers (parodies.md 4.2): 1 or 2 couriers waiting by each kebab stand at night (21-06),
## standing beside their parked bikes (props.gd PEDZIK_STANDING) at the first WAIT_MAX free spots
## of WAIT_SPOTS (the kiosk's own x along the road, z towards it; m).
const WAIT_MAX := 2
const WAIT_SPOTS := [Vector2(2.75, -0.35), Vector2(-2.75, -0.35), Vector2(3.9, -0.6), Vector2(-3.9, -0.6)]
const RIDER_BASE := 4
## F's ask (2026-11-01): the Vistula boulevards (Crowds.BULWARY) full of fast cyclists: with the view
## within Crowds.BULWARY_R of a spot there, twice the riders (at most BLVD_RIDERS_MAX), and
## BLVD_FAST of them ride the boulevard hard (BLVD_V m/s, 23-31 km/h; the others 4-6 as ever).
const BLVD_RIDERS_MAX := 16
const BLVD_FAST := 0.45
const BLVD_V := Vector2(6.5, 8.5)
## How every rider moves (F 2026-12-26: cyclists and scooters turned on the spot at full speed). He speeds up
## by RIDE_ACC and brakes by RIDE_BRAKE m/s2, looks RIDE_LOOK m ahead, and takes a corner of CORNER.x rad or
## more slower: from CORNER_V.x m/s down to CORNER_V.y at CORNER.y rad. A way on that bends back more than
## TURN_MOST rad is none: he turns round, at UTURN_V m/s on a half circle of UTURN_R m.
const RIDE_ACC := 2.0
const RIDE_BRAKE := 3.0
const RIDE_LOOK := 14.0
const CORNER := Vector2(0.35, 1.6)
const CORNER_V := Vector2(6.5, 2.6)
const TURN_MOST := 2.1
const UTURN_V := 2.2
const UTURN_R := 1.1
## The bike follows its point on the path like a trailer on a TRAIL m bar, so a kink in the path is a curve in
## the ride; it turns TRAIL_TURN rad/s at most and catches up at its speed + TRAIL_GAIN m/s after a shove.
const TRAIL := 1.0
const TRAIL_TURN := 3.6
const TRAIL_GAIN := 2.5
## The next way on at a path's end: not looked at yet, none.
const NEXT_UNSET := -2
const NEXT_NONE := -1
## A foot path this wide (m) on the Vistula boulevards (on_boulevard) is a shared promenade: build_index
## puts it in the riders' set too.
const BLVD_SHARED_W := 4.5
const RIDE_HOURS := [6.0, 22.0]
const RUSH := [[7.0, 9.5], [16.0, 19.0]]
## The bike family's shapes: a commuter, a Rowerilo bike, a cargo bike (each ridden), a parked
## Rowerilo bike.
enum { COMMUTER, ROWERILO, CARGO, PARKED }
const BELL_NEAR := 2.0
const BELL_HOLD := 3.0
const BELL_GAP := 45.0
const FOLLOW_M := 400.0
const FOLLOW_R := 25.0
const FOLLOW_KMH := 8.0
const DOCK_N := Vector2i(6, 10)
const SHIRTS := ["#d8432f", "#2f6fb5", "#e0b23a", "#3b8f5a", "#f2efe8", "#7a4fa8", "#e57aa0", "#2b2c2f", "#5aa9c9", "#9c2f3a"]

## Runners (vision 3.7).
const RUN_HOURS := [[6.0, 8.0, 1.0], [11.0, 14.0, 0.5], [18.0, 21.0, 1.0]]
const RUN_MAX := 6
const RUN_ZONE_R := 300.0
const KOLKA_DAY := 3
const KOLKA_GATHER := 18.75
const KOLKA_START := 19.0
const KOLKA_END := 19.75
const KOLKA_V := 3.0
const KOLKA_N := Vector2i(12, 20)
## Kolka's start: the route's last point this near the place (the A*'s detours cut off).
const KOLKA_REACH := 500.0
## Loop jobs-2 (vision 3.7, egg E34): the man carrying a 1960s armchair down Mokotowska, one day in
## three (`armchair_day`, by the cycle's day) in the shops' hours: a guest walking the footways
## between two points of the street ARMCHAIR_HALF m each way of the place, there and back, the chair
## upside down on his head (one small mesh, +1 draw call near him). The car within ARMCHAIR_EGG m: E34.
const ARMCHAIR_PLACE := "mokotowska"
const ARMCHAIR_STREET := "Mokotowska"
const ARMCHAIR_HALF := 200.0
const ARMCHAIR_V := 0.9
const ARMCHAIR_EGG := 8.0
const ARMCHAIR_EVERY := 3
## His bit in `_shown` (out and near the view), clear of the docks' bits from 5 up.
const ARM_BIT := 1 << 30
## Schodki nad Wisłą Phase B (boulevard_life.gd): the steps' life is up (the view within
## BoulevardLife.NEAR_R of the steps and the hours' say so): the patrol, the walkers, the scooters.
## Its bit in `_shown` (below ARM_BIT, above the docks' bits); the figures' count rides above it
## (BLVD_SIG_SHIFT) so a count that changed writes everything.
const BLVD_BIT := 1 << 29
const BLVD_SIG_SHIFT := 31
## Kładka Abakanowicz (kladka_life.gd, F 2026-11-20) rides the same bit and slots: its walkers and
## riders are up when the view is within KladkaLife.NEAR_R of the bridge's middle (the two places
## lie 600 m apart, so one of them is near at a time).
## The scooters' and rollerbladers' own MultiMesh: instances (the riders in boulevard_life.gd are 6,
## on the footbridge 7, the skaters at Pomnik Kościuszkowców SKATERS.size(): the footbridge's
## Praga end is 100 m from their plaza, so both can be up at once: 11; the Rynek's rink has 36).
const SCOOT_CAP := 56
## A scooter (0), a rollerblader (1), a cyclist (2, the footbridge's) or a skateboarder (3, Pomnik
## Kościuszkowców) as a family mesh shape (the family's four are all taken now).
enum { SCOOTER, BLADER, CYCLIST, SKATER }
## The skaters on the plaza of Pomnik Kościuszkowców (F 2026-11-20: "skaters round it"): the plaza's
## frame (the monument, its facing west to the river; praga.gd KOSC_AT, KOSC_A), the hours, how
## near the view must be. Each skater: [loop kind, u centre, v centre, u radius, v radius, m/s,
## phase, shirt]. "loop" circles the ledges, "ledge" rides along a ledge and ollies onto it.
const SKATE_C := Vector2(466.7, -1552.5)
const SKATE_A := Vector2(-0.974, 0.225)
const SKATE_HOURS := [[9.0, 22.5]]
const SKATE_R := 220.0
const SKATE_LEDGE := Vector2(6.3, 15.7)   # the ledge's u span at v -7.5 (praga.gd KOSC_LEDGES)
const SKATE_LEDGE_H := 0.45
const SKATERS := [
	["loop", 24.0, 0.0, 13.0, 7.0, 4.2, 0.0, "#e8e4da"],
	["loop", 24.0, 0.0, 13.0, 7.0, 3.6, 0.5, "#2b2b30"],
	["loop", 30.0, 2.0, 8.0, 5.0, -3.4, 0.2, "#d24b3c"],
	["ledge", 2.0, -7.5, 20.0, 0.0, 3.8, 0.0, "#7fa8d8"],
]
## The skaters on the Old Town's Christmas rink (old_town_xmas.gd rynek_swieta, F 2026-12-12: "people
## skating round it"): the ring of ice round the Syrenka (radii XM_ICE_IN 5.1 to XM_RINK_R 15 m
## round the fountain), the rollerbladers' shape (feet in skates, leaning forward, arms out), all
## anticlockwise as rinks go, the hours, how near the view must be. Each skater: [ring radius (m),
## m/s, phase, weave (m), winter coat]. On while the decorations are (always until seasons S0).
const RINK_C := Vector2(-806.5, -1745.5)
const RINK_HOURS := [[10.0, 24.0]]
const RINK_R := 220.0
## The ice's top over the square's highest paving (old_town_xmas.gd _xm_ground + the ice's 0.08).
const RINK_ICE := 0.14
const RINK_QUAD := [Vector2(-854.2, -1756.1), Vector2(-811.2, -1796.6), Vector2(-758.2, -1735.9), Vector2(-799.7, -1695.4)]
const RINK_SKATERS := [
	[13.1, 3.9, 0.01, 0.6, "#c8202a"], [12.9, 3.9, 0.14, 0.4, "#1f2a44"],
	[12.9, 3.9, 0.25, 0.3, "#f4f1ea"], [13.2, 3.9, 0.34, 0.3, "#2f6b4f"],
	[13.2, 3.9, 0.49, 0.3, "#d9a531"], [13.0, 3.9, 0.59, 0.7, "#e07aa0"],
	[13.2, 3.9, 0.69, 0.7, "#3a5f9e"], [12.9, 3.9, 0.83, 0.4, "#7a3b2e"],
	[13.0, 3.9, 0.90, 0.4, "#5a5a62"], [12.0, 3.2, 0.01, 0.5, "#8fc3e0"],
	[11.9, 3.2, 0.13, 0.5, "#b5462f"], [11.5, 3.2, 0.23, 0.4, "#f0d44a"],
	[11.9, 3.2, 0.36, 0.4, "#6a3f7a"], [11.9, 3.2, 0.47, 0.4, "#2b2c2f"],
	[12.0, 3.2, 0.60, 0.4, "#c8202a"], [11.8, 3.2, 0.70, 0.7, "#1f2a44"],
	[11.9, 3.2, 0.80, 0.7, "#f4f1ea"], [11.6, 3.2, 0.91, 0.6, "#2f6b4f"],
	[10.0, 2.6, 0.03, 0.3, "#d9a531"], [10.3, 2.6, 0.18, 0.5, "#e07aa0"],
	[10.4, 2.6, 0.27, 0.6, "#3a5f9e"], [10.3, 2.6, 0.41, 0.5, "#7a3b2e"],
	[10.4, 2.6, 0.56, 0.5, "#5a5a62"], [10.3, 2.6, 0.63, 0.6, "#8fc3e0"],
	[10.3, 2.6, 0.82, 0.6, "#b5462f"], [10.1, 2.6, 0.90, 0.6, "#f0d44a"],
	[8.3, 2.1, 0.04, 0.4, "#6a3f7a"], [8.4, 2.1, 0.17, 0.6, "#2b2c2f"],
	[8.4, 2.1, 0.36, 0.5, "#c8202a"], [8.8, 2.1, 0.51, 0.5, "#1f2a44"],
	[8.6, 2.1, 0.75, 0.6, "#f4f1ea"], [8.8, 2.1, 0.86, 0.5, "#2f6b4f"],
	[7.1, 1.6, 0.12, 0.7, "#d9a531"], [7.0, 1.6, 0.27, 0.4, "#e07aa0"],
	[7.0, 1.6, 0.57, 0.5, "#3a5f9e"], [7.1, 1.6, 0.75, 0.5, "#7a3b2e"],
]
const ARM_SHIRT := Color("#c96b2c")
## Pale yellow, mint, white (never the jobs' orange).
const KOLKA_TOPS := ["#fff3a6", "#b8f0d8", "#f7f7f2", "#fff8c9", "#c9f5e6", "#eef9b0"]
const ZAJAC_LAT := 25.0
const ZAJAC_KMH := Vector2(9.0, 14.0)
const ZAJAC_M := 600.0
const ZAJAC_GRACE := 2.0

## Hyrax (vision 3.7): Saturdays 09:00-17:00 *guess*.
const HYRAX_DAY := 6
const HYRAX_HOURS := [9.0, 17.0]
const CORDON_R := 26.0
const CORDON_N := 24
const HYRAX_RUNNERS := 14
const HYRAX_LOOP_R := 20.0
const HYRAX_V := 3.2
## Łuber's hurry riders go to the stadium that morning *guess*.
const HURRY_HOURS := [7.0, 10.0]

## The Wiralek slots (vision 3.4): places.json ids, each one's offset in days, the cycle (7 trend
## days and the WKRÓTCE day), every SYNC_EVERY-th cycle the three start together (E19's rare
## overlap: ~1 in 13 weeks), the queue by the trend's day, the shop's hours *guess*.
const SLOTS := ["wiralek_zbawiciela", "wiralek_chmielna", "wiralek_tamka"]
const SLOT_OFFSET := [0, 2, 4]
const CYCLE := 8
const SYNC_EVERY := 12
const QUEUE_BY_DAY := [30, 20, 20, 8, 8, 2, 2, 0]
const SHOP_HOURS := [8.0, 20.0]
## Day 0 of the cycle (a Monday).
const EPOCH := {"year": 2026, "month": 1, "day": 5, "hour": 12}
## Without Live a trend moves on every fourth session, seen on its days 1, 4, 6 and 8.
const SESSION_DAYS := [0, 3, 5, 7]
## The trends: the sign's word (generic product words only), the English gloss.
const TRENDS := [["KWADRATOWY ROGAL", "the square croissant"], ["CZEKOLADA Z PUSTYNI", "desert chocolate"],
		["TRUSKAWKI W KUBKU", "strawberries in a cup"], ["MATCHA WSZYSTKO", "matcha everything"],
		["PĄCZEK 2.0", "the doughnut 2.0"], ["HERBATA Z KULKAMI", "bubble tea"], ["CIASTKO XXL", "the giant cookie"],
		["RÓŻOWA ŚCIANA", "the pink wall"]]
const LUKROWNIA := "lukrownia"
const FAT_HOURS := [6.0, 18.0]
const FAT_QUEUE := 60
## A slot counts as seen (E18, E19) with the car within SEEN_R m.
const SEEN_R := 70.0
const FASCIA_R := 320.0
const FASCIA_PX := 0.05

## The influencer dog at Plac Zbawiciela and the dog under the Kopernik roof *guess*.
const INFLUENCER_HOURS := [7.0, 21.0]
const APORT_HOURS := [7.0, 21.0]
const BALL_GRAB := 4.0
const BALL_DROP := 8.0
const BUBBLE := Color("#ffd23f")
const MINUTE := 60.0

## Refs, set by main.gd before setup.
## A dog walker, rider or runner. A typed object rather than a Dictionary (loop MW-4's cost cut:
## its fields are read and written at 15 Hz); `m["p2"]` still reads a field where speed doesn't
## matter (the logs, the check).
## A private clock per rider, so a bunch never steers or passes in lockstep.
class GangRide:
	var phase := 0.0
	var rate := 0.0
	var amplitude := 0.0
	var clock := 0.0
	var lane := 0.0
	var velocity := Vector2.ZERO
	var lean := 0.0
	var brake := 0.0
	var bowl := 0.0
	var bowl_from := Vector2.ZERO
	var bowl_kmh := 0.0
	var circle_wait := INF
	var circle_angle := -1.0
	var circle_t := 0.0
	var circle_face := 0.0
	var circle_from := Vector2.ZERO
	var circle_side := 1.0
	var toward := false


## Local to a crash. Its two adults, if present, use the same clock with separate arcs.
class CornCrash:
	var e := 0.0
	var air := 0.0
	var up := 0.0
	var height := 0.0
	var turn := 0.0
	var face := 0.0
	var yaw := 0.0
	var side := Vector3.ZERO
	var front := Basis.IDENTITY
	var air_face := Basis.IDENTITY
	var air_cork := 0.0
	var deck := Basis.IDENTITY
	var fallen := Basis.IDENTITY
	## How far the scooter, the rider and the passenger have turned by the time they lie or sit.
	var twist := Vector3.ZERO
	## From the fallen scooter's middle to its wheels' end.
	var bar := Vector3.ZERO
	var fallen_shift := Vector3.ZERO
	var lift := 0.0
	var flight_share := 0.0
	var stand_at := 0.0
	var fist_at := 0.0
	var back_at := 0.0
	var home_checked := false
	var done_at := 0.0
	var sit := 0.0
	var from := Vector3.ZERO
	var bike := Vector3.ZERO
	var rider := Vector3.ZERO
	var pillion := Vector3.ZERO
	var slide := Vector3.ZERO
	var slide2 := Vector3.ZERO
	var rider_goal := Vector3.ZERO
	var passenger_goal := Vector3.ZERO
	var rider_via := 0.0
	var passenger_via := 0.0
	var home := Vector3.ZERO
	var come := 0.0
	var run := 0.0
	var shouted := false
	var say_at := 0.0
	var words := "fly_apart"
	var speaker := Vector3.ZERO
	var passenger_at := Vector3.ZERO
	## Where the passenger and the scooter start from: a second hit finds them apart.
	var from2 := Vector3.ZERO
	var bike_from := Vector3.ZERO
	var bike_at := Vector3.ZERO
	var bike_down := false
	## The corner each runs round on the way back to the scooter.
	var corner := Vector3.ZERO
	var corner2 := Vector3.ZERO
	## Scooter, rider, passenger: the place by the plan, the step aside from the car and its side.
	var spots := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
	var aside := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
	var sides := PackedFloat32Array([0.0, 0.0, 0.0])


class Mover:
	var kind := ""
	## DOG_K, RIDER_K or RUNNER_K (`kind` as an int).
	var kd := 0
	## Time saved up by the steps it skipped.
	var acc := 0.0
	## On screen at the last tick.
	var vis := true
	## "foot" or "cyc", and the path's index in it.
	var pset := "foot"
	var i := 0
	var s := 0.0
	var dir := 1.0
	var wait := 0.0
	var shove := Vector2.ZERO
	var dshove := Vector2.ZERO
	var p2 := Vector2.ZERO
	var p3 := Vector3.ZERO
	var d2 := Vector2.ZERO
	var d3 := Vector3.ZERO
	var yaw := 0.0
	var follow := 0.0
	var near := false
	var v := 1.0
	var off := 0.0
	var shape := 0
	var coat := Color.WHITE
	var shirt := Color.WHITE
	var tr := 0.0
	## The dog walker's cast, sizes and first slot in the Dogs buffer.
	var dog_cast := SOLO
	var dog_scale := Vector3.ONE
	var person_scale := Vector3.ONE
	var dog_slot := 0
	var stops := PackedFloat32Array()
	var bark_t := 0.0
	## The path's points, running lengths and heights (`cached` false: read again), and the
	## segment the last step was on.
	var cached := false
	var pts := PackedVector2Array()
	var cum := PackedFloat32Array()
	var h := PackedFloat32Array()
	var k := 0
	## The path's length (cum's last).
	var length := 0.0
	## The last placing's segment (cum from ca to cb), its way per metre (udir, dy), and whether
	## a step inside it may just slide along (its shoves unchanged, a dog not at a tree).
	var fast := false
	var ca := 0.0
	var cb := 0.0
	var udir := Vector2.ZERO
	var dy := 0.0
	## Loop couriers: a kerb rider's lane graph edge (-1: a path rider), his dodge (DODGE_*), the
	## hop's time left, the time the car has been clear, and the side offset he steers to.
	var ke := -1
	var dodge := 0
	var hop := 0.0
	var calm := 0.0
	var want_off := 0.0
	## F's scooter chaos: a Kukuryźnik's stop (s left: a wipeout or a call), his shape between
	## them, the wheelie, the speed before an overtake (0: none), his line said, in the mob.
	var stun := 0.0
	var base := 0
	var wheelie := false
	var boost := 0.0
	var said := false
	var mob := false
	var corn_look := 0
	var gang_ride: GangRide
	var corn_crash: CornCrash
	## Fun drives lane C: a bump's time left (BUMP_T), when the last began, the side he tips to, his
	## shout said.
	var bump := 0.0
	var bump_t := -INF
	## The bump's whole length (BUMP_T, a duo's DUO_T) and its carry speed at the start (m/s).
	var bump_all := 0.0
	var bump_v := 0.0
	var roll_side := 1.0
	var bump_said := false
	var stop_exposure := ""
	## A rider's speed now (`v` is what he likes; -1: not started), the most each corner of his path allows
	## (m/s), the way on he has picked at its end (NEXT_*, else a path code or an edge) and its speed.
	var go := -1.0
	var caps := PackedFloat32Array()
	var next := NEXT_UNSET
	var next_v := INF
	## Metres he can still ride before he has to look for a corner again (_pace).
	var clear_m := 0.0
	## Turning round: the radians left (0: riding), the half circle's middle and its first arm.
	var turn := 0.0
	var turn_at := Vector2.ZERO
	var turn_arm := Vector2.ZERO
	## Where the bike itself is drawn, following p2 (_trail); false until the first placing.
	var trailed := false
	var b2 := Vector2.ZERO
	var b3 := Vector3.ZERO
	var byaw := 0.0


	## A rider's speed now (m/s): before his first step the one he likes.
	func pace() -> float:
		return go if go >= 0.0 else v


var map: Node3D
var dialogue: Node
var sfx: Node
## pedestrians.gd (the guests).
var walkers: Node3D
var egg_book: Node
var wallet: Node
var hud: CanvasLayer
## The player's car (the --zajac and --life-soak rigs move it).
var car: Node3D
## traffic.gd (its view's ground rectangle: view_centre, view_right, view_ahead, view_half), for who
## is on screen; null without traffic.
var view: Node
var _walker_index: WalkerIndex
var _bike_slots := PackedInt32Array()
var _gang_slots := PackedInt32Array()
## Where on its path the gang stops for a closed lane (m); INF with an open road.
var _gang_stop := INF
## The view's focus, -> Vector3.
var focus: Callable
## The game clock, -> {hour, weekday}.
var clock: Callable
## crowds.gd's calendar, -> {live, month, date (yyyymmdd or 0), look, rain}.
var calendar: Callable
## The vehicle, -> [position, km/h, flying, yaw, height over the ground].
var vehicle: Callable
## traffic.gd on_screen (p, height) -> bool; unset: always.
var on_screen: Callable
## The eggs' state (main.gd _egg_state), for egg_book.fire.
var probe: Callable
## --life=: 0 none (this node isn't built), 1 normal, 2 double; the Low tier halves it.
var amount := 1.0
## Loop MW-2: the Pędzik couriers (main.gd's --no-parodies turns them off).
var pedzik_on := true
## Loop couriers: the traffic's lane graph (the kerb riders ride its outer lanes; null: none) and the
## kebab stands' kiosks (jobs.gd stand_frames: [at, yaw] each; the couriers waiting there at night).
var graph: LaneGraph
var stands: Array = []
## Loop couriers: --pedzik-log (`pedzik:` lines: the minute's riders, the dodges, the waiting couriers).
var pedzik_log := false
## Loop couriers: --pedzik-kerb (a testing aid for shots): the kerb riders start 8-35 m from the view.
var kerb_close := false
## Loop couriers: dodges so far (the check, the log).
var pedzik_swerves := 0
var pedzik_hops := 0
## --dogs-log, --trend-log, --life-log (the riders, runners, Kolka, Hyrax, the soak).
var dogs_log := false
var trend_log := false
var life_log := false
## --life-soak: the car driven at the dogs and riders; every frame counts overlaps.
var soak := false
## --zajac with --autopilot: the car paces Kolka.
var zajac_rig := false
## Loop jobs-2: --armchair: the armchair man out today, at any hour.
var armchair_flag := false
## The map's roads (the armchair man's street), set before setup.
var roads: Array = []
## Loop jobs-2: times the car passed the armchair man (the check, the log).
var met_armchair := 0
## --trend-day=N: the trend cycle's day number (days since EPOCH), instead of the date.
var trend_day_flag := -1
## Sessions played (the save's `life_sessions`), for the trend cycle without Live.
var session := 0
## Time spent in this script since the bench last read it (µs).
var spent_usec := 0
## The levels for the eggs (egg_book.gd `crowd`): influencer, hyrax, kolka, dogs, riders.
var levels := {}
## Counters (the logs, the check).
var barks := 0
var horn_lines := 0
## F's ask: the big guys' `tiny` lines said.
var tiny_lines := 0
var bells := 0
var zajac_cheers := 0
var zajac_paid := 0
var overlaps := 0
var closest := INF
var met_dogs := 0
var met_riders := 0
## Loop MW-2: Pędzik couriers met (within 10 m) and their near-miss bubbles.
var met_pedzik := 0
var pedzik_lines := 0
## F's scooter chaos: the Kukuryźniks' counts (the check and the log); KEBAB FM is the dialogue's
## radio unless a check sets its own here.
var radio: Node
var met_scoots := 0
var scoot_leaps := 0
var scoot_shouts := 0
var scoot_overtakes := 0
var scoot_glebas := 0
var scoot_mamas := 0
var scoot_mobs := 0
var scoot_lines := 0
var scoot_dodges := 0
var scoot_radio := 0
## The slots' state now: {day, trend, cycle, queue, word} each (slot_state).
var slots_now: Array[Dictionary] = []
## The slots' doors and their facade's outward side (from crowds.gd's sites), Vector2 each.
var slot_doors: Array[Vector2] = []
var slot_out: Array[Vector2] = []
var fat_thursday := false
var t := 0.0

var _rng := RandomNumberGenerator.new()
var _at := {}
var _tags := {}
var _index_task := -1
var _index_out: Array = []
var _ready := false
var _foot: Array[PackedVector2Array] = []
var _foot_dk := PackedInt32Array()
var _cyc: Array[PackedVector2Array] = []
var _cyc_dk := PackedInt32Array()
var _cyc_w := PackedFloat32Array()
var _foot_grid := {}
var _cyc_grid := {}
var _tree_grid := {}
## Path ends: Vector2i(round x, round z) -> PackedInt32Array of (path * 2 + end), per set.
var _foot_ends := {}
var _cyc_ends := {}
var _cum := {}
var _heights := {}
var _caps := {}
## Tree stops by path (key as _cum).
var _stops := {}
var _dogs: Array[Mover] = []
var _riders: Array[Mover] = []
## The boulevard spots the riders double near: Crowds.BULWARY and Crowds.PORT_PRASKI.
var _blvd_spots: Dictionary = Crowds.BULWARY.merged(Crowds.PORT_PRASKI)
## The view is on the Vistula boulevards (Crowds.BULWARY): more and faster riders.
var _on_blvd := false
## The view near the skaters' plaza at their hours (the scooters' MultiMesh then carries them).
var _skate_on := false
## The view near the Old Town's Christmas rink at its hours (its skaters ride the same MultiMesh).
var _rink_on := false
## The rink's ice height (map y), found once.
var _rink_y := NAN
## Schodki Phase B: the scooters' MultiMesh, the guest slot the steps' people start at (-1: none)
## and the police dog's slot in the dog buffer, the bubble's gap clock and the patrol's lines said.
var _scoot_mm: MultiMesh
var _scoot_mmi: MultiMeshInstance3D
var _scoot_buf := PackedFloat32Array()
var _blvd_slot := -1
var _blvd_dog := -1
var _blvd_line_t := 0.0
## Which of the two is up now (set by _blvd_near): the steps' life, the footbridge's.
var _blvd_on := false
var _kl_on := false
## Jarmark Warszawski (jarmark_life.gd, F 2026-11-20) rides the same bit and slots: its strollers are
## up when the view is within JarmarkLife.NEAR_R of the market and it is open (far from both others).
var _jm_on := false
## Pasaż Wiecha at Christmas (wiecha_life.gd, F 2026-11-22) the same way; the market and the pasaż are
## 150 m apart, so when both are near the nearer one's strollers walk.
var _wx_on := false
var _nb_on := false  # Fabryka Norblina's strollers (norblin_life.gd)
## The footbridge's passers-by's lines said (check_life reads it).
var kladka_lines := 0
var blvd_lines := 0
## The mandat captions said, and the patrol passing last fined (so a passing is told once).
var blvd_fines := 0
var _blvd_fined := -1
## --blvd-t=S: the steps' life starts S seconds into its loops (a screenshot aid: the patrol at the steps).
var blvd_t0 := 0.0
var _pedziks: Array[Mover] = []
## Loop couriers: the kerb riders (Pędzik too: their slots in the Pedzik MultiMesh follow _pedziks').
var _kerbers: Array[Mover] = []
## F's scooter chaos: the Kukuryźnik riders, the mob (its slots after theirs), its way at each
## junction (edge -> the next edge the first one took), its start; the gang ([at, yaw, shirt]).
var _scoots: Array[Mover] = []
var _gang_cars: Array[Traffic.Driver] = []
var _mob: Array[Mover] = []
var _mob_next := {}
var _mob_t := -MOB_EVERY
var _gangs_on := true
var _gang_now := ""
var _gang_test_at := 0.0
var _gang_drive := 0.0
var _gang_try_at := 0.0
var _gang_toward := false
var _corn_crashes := 0
var _gang: Array = []
var _gang_sig := 0
var _gang_spots := {}
var _gang_t := -GANG_GAP
var _shout_t := -SHOUT_GAP
## Fun drives lane C: riders bumped, walkers who dived, and the dives' lines (the check, the log).
var bumps := 0
var walker_dives := 0
var dive_lines := 0
## Full rewrites of every instance (_write_all): the check holds a crowd of bumps to a few.
var full_writes := 0
var _dive_t := 0.0
var _dive_say_t := -DIVE_SAY_GAP
var _enc_t := 30.0
## The street's beat: the other owners' `moment_status` (road_rules.gd `introduce`), true while nothing
## new may start (main.gd `_build_crash_scenes`), this owner's memory, and the staged moment the player has
## not seen yet: its kind and its riders ("" none).
var peers: Array[Callable] = []
var hushed: Callable
var _recency := Rules.Recency.new()
var _moment := &""
var _moment_riders: Array[Mover] = []
var _sc_radio_t := -SC_RADIO_GAP * 0.5
var _seen_sc := false
var _seen_mob := false
var _sc_zones := ScooterZones.new()
## Road edge -> a cycle path runs beside it (_cycle_path_beside).
var _beside_cache := {}
## Loop couriers: the couriers waiting at the stands near the view ([stand, at, yaw] each, after the
## riders in the Pedzik MultiMesh), its signature (a change writes everything), each stand's free
## spots (worked out once), and the couriers the race took from a stand (back when it leaves the band).
var _waiting: Array = []
var _wait_sig := 0
var _wait_spots := {}
var _taken := {}
## Loop couriers: the car's velocity on the ground and its speed (km/h), read once a step.
var _car_v := Vector2.ZERO
signal person_disturbed

var _car_kmh := 0.0
var _car_level := INF
var _runners: Array[Mover] = []
var _docks: Array[Dictionary] = []
var _zones: Array[Vector2] = []
var _run_zones: Array[Vector2] = []
var _kolka := {}
var _hyrax := {}
var _infl := {}
var _aport := {}
var _tick_t := 0.0
var _move_t := 0.0
var _log_t := 0.0
var _line_t := -LINE_GAP
var _bell_t := -BELL_GAP
var _bell_hold := 0.0
var _zajac_m := 0.0
var _zajac_off := 0.0
var _zajac_last := Vector3.INF
var _seen_e18 := {}
var _guests_used := 0
var _dog_mm: MultiMesh
var _dog_mmi: MultiMeshInstance3D
var _dog_buf := PackedFloat32Array()
var _bike_mm: MultiMesh
var _bike_mmi: MultiMeshInstance3D
## The riders' MultiMeshes drawn between the steps (rider_glide.gd), and the last step's length (s).
var _glides := {}
var _step_t := MOVE_TICK
var _ped_mm: MultiMesh
var _ped_mmi: MultiMeshInstance3D
var _ped_buf := PackedFloat32Array()
var _ped_box := AABB()
var _peds_moved := false
var _pedzik_t := -INF
var _sc_mm: MultiMesh
var _sc_mmi: MultiMeshInstance3D
var _sc_buf := PackedFloat32Array()
var _sc_box := AABB()
var _sc_moved := false
var _sc_vel := PackedVector2Array()
var _bike_buf := PackedFloat32Array()
var _fascias: Array[MeshInstance3D] = []
var _fascia_key: Array[String] = []
var _banner: MeshInstance3D
var _active := false
var _soak_t := 0.0
var _soak_target := Vector2.INF
var _soak_zone := 0
var _shutter_t := 0.0
var _hour := 12.0
var _weekday := 5
var _days := 0
var _dn := 0
var _dbox := AABB()
var _move_n := 0
## The club's current phase and the real-time tick at which its run started.
var _kolka_state := ""
var _kolka_started := -1.0
## How far Kolka's start is from the place (the A*'s detour cut off, m).
var _kolka_skip := 0.0
## Loop jobs-2: the armchair man's way {pts, h, cum, len} ({} until the index is built, or none),
## his guest slot in the step, the chair's mesh, whether he is out.
var _arm := {}
var _arm_ends: Array = []
var _arm_slot := -1
var _chair: MeshInstance3D
var _arm_on := false
## The date as the last tick read it (Kolka's members at 15 Hz without the calendar call).
var _date := 0
var _date_live := false
var _date_fat := false
## The day slots_now was made for.
var _slots_days := -999999
## The step's guest figures, packed (written to pedestrians.gd in one call).
var _g_pos := PackedVector3Array()
var _g_yaw := PackedFloat32Array()
var _g_shirt := PackedColorArray()
var _g_tr := PackedFloat32Array()
var _g_sc := PackedVector3Array()
var _tiny_t := -TINY_GAP
var _g_n := 0
## The docks in view (a bit each) whose parked bikes sit at the bike buffer's start; -1 unset.
var _dock_key := -1
var _dock_n := 0
var _dock_box := AABB()
var _bike_box := AABB()
## Between ticks a step writes only what moved (the stepped movers, Kolka's runners, the Hyrax
## loop, a carried ball); a tick, a change of what is shown, or more figures than GUESTS write
## everything (`_full`). The slots and the flags of the last full write:
var _full := true
var _shown := 0
## What the last tick saw shown (_shown_bits); _shown is what the last full write wrote.
var _shown_now := 0
## Instances the steps wrote since the last send.
var _dogs_moved := false
## The step's radius around the car (squared) inside which a mover is cleared of it.
var _reach2 := 0.0
var _bikes_moved := false
var _ball_slot := -1
var _bbox := AABB()
var _kolka_slot := -1
var _hyrax_slot := -1
## Kolka's members as last written (each at 7.5 Hz, as the runners: half of them a step).
## The guests' instances (pedestrians.gd's layout: a figure at scale 1, its shirt, its trousers in
## the custom slot), handed over whole when any changed (`_gdirty`).
var _gbuf := PackedFloat32Array()
var _gdirty := false
var _kf_pos := PackedVector3Array()
var _kf_yaw := PackedFloat32Array()
## Kolka's members packed (made with them) and its route's arrays.
var _km_back := PackedFloat32Array()
var _km_lat := PackedFloat32Array()
var _km_a := PackedFloat32Array()
var _km_ring := PackedFloat32Array()
var _km_shirt := PackedColorArray()
var _km_tr := PackedFloat32Array()
var _kp_pts := PackedVector2Array()
var _kp_cum := PackedFloat32Array()
var _kp_h := PackedFloat32Array()
var _kp_len := 0.0

## One lead segment per dog at most, plus the cordon, boulevard dog, influencer and Aport pair.
const DOG_BUFFER := DOG_CAP * 2 + CORDON_N + 4
const BIKE_CAP := 24


# --- the rules (static: check_city_life.gd) -------------------------------------------------

## Inside any window (hours, may wrap midnight)? The first two entries give [from, to).
static func in_hours(windows: Array, hour: float) -> bool:
	for w: Array in windows:
		if _in_window(w, hour):
			return true
	return false


## The first matching [from, to, weight] window's weight, or zero outside the windows.
static func hours_weight(windows: Array, hour: float) -> float:
	for w: Array in windows:
		if _in_window(w, hour):
			return float(w[2])
	return 0.0


static func _in_window(window: Array, hour: float) -> bool:
	var a := float(window[0])
	var b := float(window[1])
	return (hour >= a and hour < b) if a <= b else (hour >= a or hour < b)


## A dog walker's figure and dog scales, [walker, dog]: a big guy's broad frame and tiny dog, or
## the plain walker and the walkers' dog size.
static func dog_scales(big: bool) -> Array:
	if big:
		return [BIG_SCALE, Vector3.ONE * DOG_SCALE * TINY_DOG]
	return [Vector3.ONE, Vector3.ONE * DOG_SCALE]


## How many dog walkers by the view at `hour` (zone: the view in Powiśle or round Plac
## Zbawiciela), `k` the amount.
static func dog_count(hour: float, zone: bool, k := 1.0) -> int:
	var scale := (DOG_ZONE if zone else 1.0) * k
	if k < 1.0:
		return floori(1.3 * roundi(5.0 * scale * hours_weight(DOG_WEAK_HOURS, hour)))
	return mini(DOG_CAP, roundi(DOG_BASE * scale * hours_weight(DOG_HOURS, hour)))


## One draw over 120 equally likely slots gives 1/6, 1/8, 1/8 and 1/20.
static func dog_cast(roll: int, room: int, has_pack: bool) -> int:
	if roll < 20:
		return TINY
	if roll < 35:
		return PULL
	if roll < 50:
		return PAIR if room >= 2 else SOLO
	if roll < 56:
		return PACK if room >= 4 and not has_pack else SOLO
	return SOLO


## A horn at `now`: a bark if the dog last barked BARK_GAP s ago; the walker's line if the last
## line was LINE_GAP s ago. [bark, line].
static func horn_reaction(now: float, last_bark: float, last_line: float) -> Array:
	return [now - last_bark >= BARK_GAP, now - last_line >= LINE_GAP]


## A scripted take with its own cast (promo_powisle.gd: F 2026-12-11, no bikes through the frame)
## turns the everyday riders off.
static var no_riders := false


## Cyclists by the view at `hour`.
static func rider_count(hour: float, k := 1.0, boulevard := false) -> int:
	if no_riders or hour < float(RIDE_HOURS[0]) or hour >= float(RIDE_HOURS[1]):
		return 0
	var base := RIDER_BASE * (2 if in_hours(RUSH, hour) else 1) * (2 if boulevard else 1)
	return mini(roundi(base * k), roundi((BLVD_RIDERS_MAX if boulevard else RIDERS_MAX) * maxf(k, 1.0)))


## A rider's kind from a roll 0..1: 55 % commuters, 30 % Rowerilo, 15 % cargo *guess*.
static func rider_kind(roll: float) -> int:
	return COMMUTER if roll < 0.55 else (ROWERILO if roll < 0.85 else CARGO)


## Loop jobs-2: the armchair man's day (1 in ARMCHAIR_EVERY by the cycle's day number, seeded so the
## days don't come in a fixed beat).
static func armchair_day(day: int) -> bool:
	var rng := RandomNumberGenerator.new()
	rng.seed = day * 7919 + 34
	return rng.randi() % ARMCHAIR_EVERY == 0


## Loop jobs-2: the armchair man's point `t` s into the day's walk on a way `length` m long: there
## and back at ARMCHAIR_V (the distance along the way, and +1 / -1 for the way he faces).
static func armchair_at(t_s: float, length: float) -> Vector2:
	if length <= 0.0:
		return Vector2.ZERO
	var run := fposmod(t_s * ARMCHAIR_V, length * 2.0)
	return Vector2(run, 1.0) if run <= length else Vector2(length * 2.0 - run, -1.0)


## Loop MW-2: Pędzik couriers round the view at `hour` (parodies.md 4.2: × 1.5 at night, 21-06).
static func pedzik_count(hour: float, k := 1.0) -> int:
	var night := hour >= 21.0 or hour < 6.0
	return mini(roundi((PEDZIK_NIGHT if night else PEDZIK_DAY) * k), PEDZIK_CAP)


## Loop couriers: Pędzik's night (parodies.md 4.2: 21-06).
static func pedzik_night(hour: float) -> bool:
	return hour >= 21.0 or hour < 6.0


## Loop couriers: the kerb riders round the view at `hour` (3 by day, 5 at night, × `k`).
static func kerb_count(hour: float, k := 1.0) -> int:
	return mini(roundi((KERB_NIGHT if pedzik_night(hour) else KERB_DAY) * k), PEDZIK_CAP)


## Loop couriers: the couriers waiting by stand `stand` on day `day` at `hour`: 1 or 2 at night
## (seeded by the stand and the day: the same night always has the same), none by day.
static func waiting_count(stand: int, day: int, hour: float) -> int:
	if not pedzik_night(hour):
		return 0
	var rng := RandomNumberGenerator.new()
	# The small hours belong to the night that began the evening before.
	rng.seed = stand * 7741 + (day - int(hour < 12.0)) * 131 + 5
	return 1 + rng.randi() % WAIT_MAX


## Loop couriers: the closest two points moving from `p` at `vp` and from `c` at `vc` (m/s) come
## within the next `horizon` s.
static func closest_approach(p: Vector2, vp: Vector2, c: Vector2, vc: Vector2, horizon: float) -> float:
	var d := p - c
	var w := vp - vc
	var w2 := w.length_squared()
	var at := clampf(-d.dot(w) / w2, 0.0, horizon) if w2 > 0.0001 else 0.0
	return (d + w * at).length()


## Loop couriers: a Pędzik rider's dodge for a closest approach `gap` (m) to the car's path: none
## beyond PEDZIK_MISS, a swerve onto the footway where there is `room`, else a hop.
static func dodge(gap: float, room: bool) -> int:
	if gap > PEDZIK_MISS:
		return DODGE_NONE
	return DODGE_SWERVE if room else DODGE_HOP


## Loop couriers: a near miss says a `pedzik` line when the car does 10 km/h or more and the last
## line was PEDZIK_GAP s ago or more.
static func says_near_miss(now: float, last: float, kmh: float) -> bool:
	return kmh >= 10.0 and now - last >= PEDZIK_GAP


## Loop couriers: the hop's height with `left` s of it to go (a parabola, HOP_H at its top).
static func hop_height(left: float) -> float:
	if left <= 0.0:
		return 0.0
	var x := clampf(1.0 - left / HOP_T, 0.0, 1.0)
	return 4.0 * HOP_H * x * (1.0 - x)


## Loop couriers: a road a kerb rider takes: lanes KERB_LW wide or more, no living street, no tunnel,
## and long enough to ride.
static func kerb_road(lw: float, road_class: int, tunnel: int, length: float) -> bool:
	return lw >= KERB_LW and road_class <= 2 and tunnel < 0 and length > 6.0


static func runner_count(hour: float, near_zone: bool, k := 1.0) -> int:
	if not near_zone:
		return 0
	return roundi(RUN_MAX * k * hours_weight(RUN_HOURS, hour))


## Kolka's scheduled phase at `hour` on `weekday`: "" (none), "gather", or "run".
static func kolka_phase(hour: float, weekday: int) -> String:
	if weekday != KOLKA_DAY or hour < KOLKA_GATHER or hour >= KOLKA_END:
		return ""
	return "gather" if hour < KOLKA_START else "run"


## Kolka's size on a date (12-20, the same all evening).
static func kolka_size(date: int) -> int:
	return KOLKA_N.x + posmod(hash(date * 7919 + 13), KOLKA_N.y - KOLKA_N.x + 1)


## The Zając: one step of pacing, `dt` s, the car `moved` m, `lateral` m from the club at
## `kmh`. mem {m, grace}: true when the 600 m are done (mem starts again).
static func zajac_step(mem: Dictionary, lateral: float, kmh: float, moved: float, dt: float) -> bool:
	if lateral <= ZAJAC_LAT and kmh >= ZAJAC_KMH.x and kmh <= ZAJAC_KMH.y:
		mem["m"] = float(mem.get("m", 0.0)) + moved
		mem["grace"] = 0.0
	else:
		mem["grace"] = float(mem.get("grace", 0.0)) + dt
		if float(mem["grace"]) > ZAJAC_GRACE:
			mem["m"] = 0.0
	if float(mem.get("m", 0.0)) >= ZAJAC_M:
		mem["m"] = 0.0
		return true
	return false


static func hyrax_on(hour: float, weekday: int) -> bool:
	return weekday == HYRAX_DAY and hour >= float(HYRAX_HOURS[0]) and hour < float(HYRAX_HOURS[1])


## Łuber's hurry riders head to the stadium (Saturday morning).
static func hurry_to_stadium(hour: float, weekday: int) -> bool:
	return weekday == HYRAX_DAY and hour >= float(HURRY_HOURS[0]) and hour < float(HURRY_HOURS[1])


## Days since EPOCH of a date (yyyymmdd).
static func day_number(ymd: int) -> int:
	var t0 := Time.get_unix_time_from_datetime_dict(EPOCH)
	var t1 := Time.get_unix_time_from_datetime_dict({"year": ymd / 10000, "month": (ymd / 100) % 100, "day": ymd % 100, "hour": 12})
	return roundi((t1 - t0) / 86400.0)


## Without Live: the cycle's day number in session `n` (a trend lives four sessions).
static func session_days(n: int) -> int:
	return (n / 4) * CYCLE + int(SESSION_DAYS[n % 4])


## Slot `slot` (0-2) on day number `days`: {day 1..8 (8: WKRÓTCE), trend (index), cycle, queue,
## word (the fascia's), tag (the queue's line: new, queue, gone, "")}.
static func slot_state(days: int, slot: int) -> Dictionary:
	var c := floori(days / float(CYCLE))
	var off := 0 if posmod(c, SYNC_EVERY) == SYNC_EVERY - 1 else int(SLOT_OFFSET[slot])
	var k := days + off
	var day := posmod(k, CYCLE) + 1
	var cyc := floori(k / float(CYCLE))
	var trend := posmod(cyc * 3 + slot, TRENDS.size())
	var word := "WKRÓTCE NOWE MIEJSCE" if day == CYCLE else str(TRENDS[trend][0])
	var tag := "new" if day == 1 else ("queue" if day <= 5 else ("gone" if day < CYCLE else ""))
	return {"day": day, "trend": trend, "cycle": cyc, "queue": int(QUEUE_BY_DAY[day - 1]), "word": word, "tag": tag}


## The queue at a slot now (the shop's hours), `k` the amount.
static func slot_queue(state: Dictionary, hour: float, k := 1.0) -> int:
	if hour < float(SHOP_HOURS[0]) or hour >= float(SHOP_HOURS[1]):
		return 0
	return roundi(int(state["queue"]) * k)


## All three slots on day 1 (E19)?
static func all_new(days: int) -> bool:
	for i in SLOTS.size():
		if int(slot_state(days, i)["day"]) != 1:
			return false
	return true


## Fat Thursday's queue at Lukrownia: Live (or --date) on the day, 06:00-18:00.
static func fat_queue(live: bool, ymd: int, hour: float, k := 1.0) -> int:
	if not live or ymd <= 0 or ymd != EggBook.fat_thursday(ymd / 10000):
		return 0
	if hour < float(FAT_HOURS[0]) or hour >= float(FAT_HOURS[1]):
		return 0
	return roundi(FAT_QUEUE * k)


## E18: slot memory `mem` ({cycle, days}) after seeing the slot on `state`'s day: true when day 1,
## day 4 and the WKRÓTCE day of one trend have been seen.
static func e18_step(mem: Dictionary, state: Dictionary) -> bool:
	if int(mem.get("cycle", -999)) != int(state["cycle"]):
		mem["cycle"] = int(state["cycle"])
		mem["days"] = []
	var d := int(state["day"])
	if d in [1, 4, CYCLE] and not d in (mem["days"] as Array):
		(mem["days"] as Array).append(d)
	return 1 in (mem["days"] as Array) and 4 in (mem["days"] as Array) and CYCLE in (mem["days"] as Array)


## The ball (E16): mem {state: roof, carried, home}, the helicopter `heli` (or INF) and its
## height over the ground; true when the ball is dropped by the dog.
static func aport_step(mem: Dictionary, heli: Vector3, alt: float, ball: Vector3, dog: Vector3) -> bool:
	var st := str(mem.get("state", "roof"))
	if heli == Vector3.INF:
		return false
	if st == "roof" and heli.distance_to(ball) <= BALL_GRAB:
		mem["state"] = "carried"
	elif st == "carried" and Vector2(heli.x - dog.x, heli.z - dog.z).length() <= BALL_DROP and alt < 30.0:
		mem["state"] = "home"
		return true
	return false


## The player drives something else now (car.gd `refitted`).
func fit_car(half: Vector2) -> void:
	_car_half = half


## A point inside the car's footprint (`car` the middle, `yaw` its heading), grown by BODY_R?
static func overlaps_car(p: Vector2, car_at: Vector2, yaw: float, half := CAR_HALF) -> bool:
	var q := (p - car_at).rotated(yaw)
	return absf(q.x) < half.x + BODY_R and absf(q.y) < half.y + BODY_R


## Where a body at `p` goes to keep CLEAR of the car at `car_at` and of where it will be `ahead`
## of that before the next step (the movers step at 15 Hz, the car every frame): itself if clear.
## `reach` is the way from a long vehicle's middle to its nose less a car's (the bus): the same room all along it.
static func clear_of_car(p: Vector2, car_at: Vector2, ahead := Vector2.ZERO, reach := Vector2.ZERO) -> Vector2:
	var c := car_at
	if ahead != Vector2.ZERO or reach != Vector2.ZERO:
		c = Geometry2D.get_closest_point_to_segment(p, car_at - reach, car_at + ahead + reach)
	var d := p.distance_to(c)
	if d >= CLEAR:
		return p
	var away := (p - c) / d if d > 0.01 else Vector2.RIGHT
	return c + away * CLEAR


# --- setup -----------------------------------------------------------------------------------

## The places (notebook.gd's, each with `at`), the map data (paths, trees, pois). The footway,
## cycle path and tree grids and Kolka's route are made in a worker thread; nothing moves before.
func setup(places: Array, data: Dictionary, seed_value := 4404) -> void:
	if view != null and "walker_index" in view:
		_walker_index = view.get("walker_index") as WalkerIndex
		_walker_index.add_publisher(_publish_walkers)  # on the index's flip to wanted, too
	_rng.seed = seed_value
	for p: Dictionary in places:
		if p["at"] != Vector2.INF:
			_at[str(p["id"])] = p["at"]
			_tags[str(p["id"])] = p.get("tags", [])
	# Dog zones: Plac Zbawiciela and the Powiśle places.
	if _at.has("plac_zbawiciela"):
		_zones.append(_at["plac_zbawiciela"])
	for id: String in _at:
		if "powisle" in (_tags[id] as Array):
			_zones.append(_at[id])
		if "runners" in (_tags[id] as Array) or "promenade" in (_tags[id] as Array):
			_run_zones.append(_at[id])
	KladkaLife.setup(data.get("kladka", {}))
	# F's ask: dog walkers (twice as many) and fast riders on the Vistula boulevards.
	# Port Praski's basin boulevard counts as a boulevard too (F 2026-11-20: "cyclists, everyone").
	for id: String in _blvd_spots:
		_zones.append(_blvd_spots[id][0])
	for poi: Dictionary in data.get("pois", []):
		if str(poi.get("k", "")) == "park":
			_run_zones.append(Vector2(float(poi["x"]), float(poi["z"])))
	var start: Vector2 = _at.get("kolka_start", Vector2.INF)
	var end: Vector2 = _at.get("most_poniatowskiego", Vector2.INF)
	var paths: Array = (data.get("paths", []) as Array).duplicate()
	# Astra bug hunt 2026-12-07 D16: the worker reads the packed trees without an Array copy.
	var trees: PackedFloat32Array = data.get("trees3d", PackedFloat32Array())
	# Loop jobs-2: the armchair man's two ends on Mokotowska.
	_arm_ends = armchair_ends(EggBook.street_pieces(data.get("roads", roads), ARMCHAIR_STREET), _at.get(ARMCHAIR_PLACE, Vector2.INF))
	var walk := _arm_ends.duplicate()
	_index_out = [null]
	var out := _index_out
	_index_task = WorkerThreadPool.add_task(func() -> void: out[0] = build_index(paths, trees, start, end, walk), false, "city life index")
	await LoadYield.tick("life zones")
	_build_drawing()
	print("life: %d dog zones, %d runner zones, the index being built (%d paths, %d trees), amount %.2f" % [
			_zones.size(), _run_zones.size(), paths.size(), trees.size() / 6, amount])


## Loop jobs-2: the armchair man's two ends: the street's pieces within ARMCHAIR_HALF m of the place,
## the one farthest from it and the one farthest from that ([] without the street or the place).
static func armchair_ends(pieces: PackedVector2Array, place: Vector2) -> Array:
	if place == Vector2.INF or pieces.is_empty():
		return []
	var a := Vector2.INF
	var ad := -1.0
	for q in pieces:
		var d := q.distance_to(place)
		if d <= ARMCHAIR_HALF and d > ad:
			ad = d
			a = q
	if a == Vector2.INF:
		return []
	var b := a
	var bd := -1.0
	for q in pieces:
		if q.distance_to(place) <= ARMCHAIR_HALF and q.distance_to(a) > bd:
			bd = q.distance_to(a)
			b = q
	if bd < 60.0:
		return []
	return [a, b]


## True if any point of `pts` lies within Crowds.BULWARY_R plus its own radius of a boulevard spot
## (Crowds.BULWARY, Crowds.PORT_PRASKI): the promenade build_index shares with the riders.
static func on_boulevard(pts: PackedVector2Array) -> bool:
	var spots: Dictionary = Crowds.BULWARY.merged(Crowds.PORT_PRASKI)
	for q in pts:
		for id: String in spots:
			if q.distance_to(spots[id][0]) < Crowds.BULWARY_R + float(spots[id][2]):
				return true
	return false


## The index (pure: a worker thread runs it; check_city_life.gd too): footways (`foot`, on the
## ground) and cycle paths (`cycle`, any deck) with their 64 m grids and ends, the trees' 32 m grid,
## Kolka's route from `start` to `end` (A* over the footways in their box; [] without); loop jobs-2:
## the armchair man's way between `walk`'s two points (A* over the footways and crossings round them).
static func build_index(paths: Array, trees: PackedFloat32Array, start: Vector2, end: Vector2, walk: Array = []) -> Dictionary:
	var out := {"foot": [], "foot_dk": PackedInt32Array(), "cyc": [], "cyc_dk": PackedInt32Array(), "cyc_w": PackedFloat32Array(),
			"foot_grid": {}, "cyc_grid": {}, "tree_grid": {}, "foot_ends": {}, "cyc_ends": {}, "kolka": {}, "armchair": {}}
	var box := Rect2()
	var has_box := start != Vector2.INF and end != Vector2.INF
	if has_box:
		box = Rect2(start, Vector2.ZERO).expand(end).grow(300.0)
	var walk_box := Rect2()
	var has_walk := walk.size() == 2
	if has_walk:
		walk_box = Rect2(walk[0], Vector2.ZERO).expand(walk[1]).grow(80.0)
	var walk_paths: Array = []
	var kolka_paths: Array = []
	var foot_dk := PackedInt32Array()
	var cyc_dk := PackedInt32Array()
	var cyc_w := PackedFloat32Array()
	for p: Dictionary in paths:
		var k := str(p.get("k", ""))
		var dk := int(p.get("dk", -1))
		var flat: Array = p["p"]
		var n := flat.size() / 2
		if n < 2:
			continue
		var pts := PackedVector2Array()
		for i in n:
			pts.append(Vector2(float(flat[i * 2]), float(flat[i * 2 + 1])))
		var psets: Array[String] = []
		if k == "foot" and dk < 0:
			psets.append("foot")
			# The Vistula boulevards' wide promenade (OSM foot, BLVD_SHARED_W m and more, near a boulevard spot of
			# Crowds.BULWARY or PORT_PRASKI) is shared with bikes: the riders use it too, both ways (F, 2026-12-10:
			# cyclists on the lower boulevard by the Pawilon Tańca). Wide footways elsewhere stay walkers' only.
			if float(p.get("w", 2.0)) >= BLVD_SHARED_W and on_boulevard(pts):
				psets.append("cyc")
		elif k == "cycle":
			psets.append("cyc")
		# The boulevard is footway, crossings and cycle path in turn: Kolka runs on all of them.
		if has_box and k in ["foot", "zebra", "cycle", "cyclecross"] and (box.has_point(pts[0]) or box.has_point(pts[n - 1])):
			kolka_paths.append([pts, dk])
		if has_walk and dk < 0 and k in ["foot", "zebra"] and (walk_box.has_point(pts[0]) or walk_box.has_point(pts[n - 1])):
			walk_paths.append([pts, dk])
		for pset: String in psets:
			var list: Array = out[pset]
			var idx := list.size()
			list.append(pts)
			# Packed arrays are values: append to the locals, stored in `out` at the end.
			if pset == "cyc":
				cyc_dk.append(dk)
				cyc_w.append(float(p.get("w", 2.0)))
			else:
				foot_dk.append(dk)
			var grid: Dictionary = out[pset + "_grid"]
			for j in n - 1:
				var a := pts[j]
				var b := pts[j + 1]
				var steps := maxi(1, ceili(a.distance_to(b) / (CELL * 0.5)))
				for s in steps + 1:
					var q := a.lerp(b, float(s) / steps)
					var c := Vector2i(floori(q.x / CELL), floori(q.y / CELL))
					if not grid.has(c):
						grid[c] = PackedInt32Array()
					var cell: PackedInt32Array = grid[c]
					if cell.is_empty() or cell[cell.size() - 1] != idx:
						cell.append(idx)
						grid[c] = cell
			var ends: Dictionary = out[pset + "_ends"]
			for e in 2:
				var q := pts[0] if e == 0 else pts[n - 1]
				var key := Vector2i(roundi(q.x), roundi(q.y))
				if not ends.has(key):
					ends[key] = PackedInt32Array()
				var at_end: PackedInt32Array = ends[key]
				at_end.append(idx * 2 + e)
				ends[key] = at_end
	out["foot_dk"] = foot_dk
	out["cyc_dk"] = cyc_dk
	out["cyc_w"] = cyc_w
	var tg: Dictionary = out["tree_grid"]
	for i in range(0, trees.size() - 5, 6):
		var q := Vector2(float(trees[i]), float(trees[i + 1]))
		var c := Vector2i(floori(q.x / TREE_CELL), floori(q.y / TREE_CELL))
		if not tg.has(c):
			tg[c] = PackedVector2Array()
		var cell: PackedVector2Array = tg[c]
		cell.append(q)
		tg[c] = cell
	if has_box and not kolka_paths.is_empty():
		var routes := Crowds.build_routes(kolka_paths, [["kolka", start]], [["bridge", end]])
		if not routes.is_empty():
			out["kolka"] = routes[0]
	if has_walk and not walk_paths.is_empty():
		var wr := Crowds.build_routes(walk_paths, [["a", walk[0]]], [["b", walk[1]]])
		if not wr.is_empty():
			out["armchair"] = wr[0]
	return out


func _finish_index() -> void:
	var r: Variant = _index_out[0] if not _index_out.is_empty() else null
	if not r is Dictionary:
		return
	var d: Dictionary = r
	for p: PackedVector2Array in d["foot"]:
		_foot.append(p)
	_foot_dk = d["foot_dk"]
	for p: PackedVector2Array in d["cyc"]:
		_cyc.append(p)
	_cyc_dk = d["cyc_dk"]
	_cyc_w = d["cyc_w"]
	_foot_grid = d["foot_grid"]
	_cyc_grid = d["cyc_grid"]
	_tree_grid = d["tree_grid"]
	_foot_ends = d["foot_ends"]
	_cyc_ends = d["cyc_ends"]
	_ready = true
	var kr: Dictionary = d["kolka"]
	if not kr.is_empty():
		var pts: PackedVector2Array = kr["pts"]
		var dk: PackedInt32Array = kr["dk"]
		# The A* can leave the place by a detour (no crossing to the boulevard in the data, a loop
		# north and back): the club starts at the route's last point within KOLKA_REACH of the place.
		var first := 0
		for i in pts.size() - 1:
			if pts[i].distance_to(pts[0]) <= KOLKA_REACH:
				first = i
		pts = pts.slice(first)
		dk = dk.slice(first)
		_kolka_skip = kr["pts"][first].distance_to(kr["pts"][0])
		var h := PackedFloat32Array()
		var cum := PackedFloat32Array()
		var run := 0.0
		for i in pts.size():
			if i > 0:
				run += pts[i].distance_to(pts[i - 1])
			cum.append(run)
			h.append(map.deck_height(dk[i], pts[i].x, pts[i].y) if map != null else 0.0)
		_kolka = {"pts": pts, "h": h, "cum": cum, "len": run, "members": [], "date": -1, "beeped": false, "chat": 20.0}
	var ar: Dictionary = d.get("armchair", {})
	if not ar.is_empty():
		var apts: PackedVector2Array = ar["pts"]
		var acum := PackedFloat32Array()
		var ah := PackedFloat32Array()
		var arun := 0.0
		for i in apts.size():
			if i > 0:
				arun += apts[i].distance_to(apts[i - 1])
			acum.append(arun)
			ah.append(_ground(apts[i]))
		_arm = {"pts": apts, "cum": acum, "h": ah, "len": arun}
	_place_fixed()
	print("life: the armchair man's way on %s: %s" % [ARMCHAIR_STREET, "%.0f m" % float(_arm["len"]) if not _arm.is_empty() else "none"])
	print("life: %d footways, %d cycle paths, %d tree cells; Kolka's route %s; the dock %s; Hyrax %s; the influencer %s; the ball %s" % [
			_foot.size(), _cyc.size(), _tree_grid.size(), "%.0f m (from %.0f m off the place)" % [float(_kolka["len"]), _kolka_skip] if not _kolka.is_empty() else "none",
			"%d bikes" % int(_docks[0]["n"]) if not _docks.is_empty() else "none",
			"at %.0f, %.0f" % [_hyrax["at"].x, _hyrax["at"].y] if not _hyrax.is_empty() else "none",
			"at %.0f, %.0f" % [_infl["at"].x, _infl["at"].y] if not _infl.is_empty() else "none",
			"%.0f m up" % (float(_aport["ball"].y) - float(_aport["dog"].y)) if not _aport.is_empty() else "none"])


## The things that stand still: the dock's bikes, the Hyrax cordon, the influencer, the ball.
func _place_fixed() -> void:
	if _at.has("rowerilo_dock"):
		var hit := _nearest_on("foot", _at["rowerilo_dock"], 40.0)
		if hit.is_empty():
			hit = _nearest_on("cyc", _at["rowerilo_dock"], 40.0)
		if not hit.is_empty():
			var rng := RandomNumberGenerator.new()
			rng.seed = 2801
			var dir: Vector2 = hit[3]
			var side := Vector2(-dir.y, dir.x)
			_docks.append({"at": (hit[2] as Vector2) + side * 1.6, "dir": dir, "n": rng.randi_range(DOCK_N.x, DOCK_N.y)})
	if _at.has("hyrax_narodowy"):
		_place_hyrax(_at["hyrax_narodowy"])
	if _at.has("plac_zbawiciela"):
		var hit := _nearest_on("foot", _at["plac_zbawiciela"], 60.0)
		if not hit.is_empty():
			var at: Vector2 = hit[2]
			var dir: Vector2 = hit[3]
			_infl = {"at": at, "dir": dir, "line_t": 0.0}
			if egg_book != null:
				egg_book.move_egg("e27", at)
	if _at.has("centrum_nauki_kopernik") and map != null:
		var c: Vector2 = _at["centrum_nauki_kopernik"]
		var best := Vector3.INF
		for dx in range(-10, 11):
			for dz in range(-10, 11):
				var q := c + Vector2(dx, dz) * 6.0
				var top: float = map.roof_height(q.x, q.y)
				var up: float = top - map.ground_height(q.x, q.y)
				if up > 6.0 and (best == Vector3.INF or top > best.y):
					best = Vector3(q.x, top, q.y)
		if best != Vector3.INF:
			var hit := _nearest_open(Vector2(best.x, best.z), 120.0)
			if not hit.is_empty():
				var dog: Vector2 = hit[2]
				_aport = {"ball": best + Vector3(0, 0.15, 0), "dog": Vector3(dog.x, map.deck_height(-1, dog.x, dog.y), dog.y),
						"mem": {"state": "roof"}, "told": false}


## The Hyrax cordon: the open ground nearest the forecourt's point (no roof, no water, within
## 120 m), a ring of barriers, the banner on the side away from the stadium.
func _place_hyrax(p: Vector2) -> void:
	if map == null:
		return
	var best := Vector2.INF
	for r in range(0, 121, 8):
		for a in maxi(1, r / 4):
			var q := p + Vector2.from_angle(TAU * a / maxf(1.0, r / 4.0)) * r
			if _open_ring(q, CORDON_R + 4.0):
				best = q
				break
		if best != Vector2.INF:
			break
	if best == Vector2.INF:
		print("life: no open ground for the Hyrax cordon near %.0f, %.0f" % [p.x, p.y])
		return
	var stadium: Vector2 = _at.get("stadion_narodowy", p + Vector2.DOWN)
	var out := (best - stadium).normalized() if best.distance_to(stadium) > 1.0 else Vector2.UP
	var barriers: Array = []
	for i in CORDON_N:
		var a := TAU * i / CORDON_N
		var q := best + Vector2.from_angle(a) * CORDON_R
		# Each barrier along the ring: its boards (the mesh's x) along the tangent.
		barriers.append([Vector3(q.x, map.ground_height(q.x, q.y), q.y), atan2(-cos(a), -sin(a))])
	_hyrax = {"at": best, "out": out, "barriers": barriers, "chat": 15.0, "whistle": 30.0}
	_banner = _sign_mesh(["HYRAX"], 0.12, Color("#c9a46b"), Color("#1e2a36"), 2)
	var bp := best + out * (CORDON_R + 2.0)
	_banner.position = Vector3(bp.x, map.ground_height(bp.x, bp.y) + 2.6, bp.y)
	_banner.rotation.y = atan2(-out.x, -out.y)  # the words read from the -z side, facing `out`
	_banner.visible = false
	add_child(_banner)
	if egg_book != null:
		egg_book.move_egg("e30", best)


func _open_ring(q: Vector2, r: float) -> bool:
	for k in 12:
		var s := q + Vector2.from_angle(TAU * k / 12.0) * r
		if map.roof_height(s.x, s.y) - map.ground_height(s.x, s.y) > 1.0 or map.shore_distance(s.x, s.y) > 0.0:
			return false
	return map.roof_height(q.x, q.y) - map.ground_height(q.x, q.y) <= 1.0


## The nearest point on a set's paths within `reach`: [path, segment, point, direction], or [].
func _nearest_on(pset: String, p: Vector2, reach: float) -> Array:
	var grid: Dictionary = _foot_grid if pset == "foot" else _cyc_grid
	var list: Array[PackedVector2Array] = _foot if pset == "foot" else _cyc
	var best: Array = []
	var best_d := reach
	var c := Vector2i(floori(p.x / CELL), floori(p.y / CELL))
	var r := ceili(reach / CELL)
	for dx in range(-r, r + 1):
		for dz in range(-r, r + 1):
			for i: int in grid.get(c + Vector2i(dx, dz), PackedInt32Array()):
				var pts := list[i]
				for j in pts.size() - 1:
					var q := Geometry2D.get_closest_point_to_segment(p, pts[j], pts[j + 1])
					var d := q.distance_to(p)
					if d < best_d:
						best_d = d
						best = [i, j, q, (pts[j + 1] - pts[j]).normalized()]
	return best


## The nearest footway point under open sky within `reach`.
func _nearest_open(p: Vector2, reach: float) -> Array:
	var c := Vector2i(floori(p.x / CELL), floori(p.y / CELL))
	var r := ceili(reach / CELL)
	var best: Array = []
	var best_d := reach
	for dx in range(-r, r + 1):
		for dz in range(-r, r + 1):
			for i: int in _foot_grid.get(c + Vector2i(dx, dz), PackedInt32Array()):
				var pts := _foot[i]
				for j in pts.size() - 1:
					var q := Geometry2D.get_closest_point_to_segment(p, pts[j], pts[j + 1])
					var d := q.distance_to(p)
					if d < best_d and map.roof_height(q.x, q.y) - map.ground_height(q.x, q.y) < 1.0:
						best_d = d
						best = [i, j, q, (pts[j + 1] - pts[j]).normalized()]
	return best


# --- the meshes ------------------------------------------------------------------------------

## A box's 36 vertices (6 faces, 2 triangles each) and normals for a family: the winding comes
## from the unit box, so a box collapsed to nothing in one shape keeps its order.
static func _box_verts(centre: Vector3, size: Vector3) -> Array:
	var pos := PackedVector3Array()
	var nrm := PackedVector3Array()
	var h := size * 0.5
	for axis in 3:
		for sgn in [-1.0, 1.0]:
			var n := Vector3.ZERO
			n[axis] = sgn
			var u := Vector3.ZERO
			u[(axis + 1) % 3] = 1.0
			var v := Vector3.ZERO
			v[(axis + 2) % 3] = 1.0
			var q := [n - u - v, n + u - v, n + u + v, n - u + v]
			if ((q[1] as Vector3) - q[0]).cross((q[2] as Vector3) - q[0]).dot(n) > 0.0:
				q = [q[0], q[3], q[2], q[1]]
			for k in [0, 1, 2, 0, 2, 3]:
				pos.append(centre + (q[k] as Vector3) * h)
				nrm.append(n)
	return [pos, nrm]


## A unit normal as one float (models.gd's octahedral packing, which actor.gdshader unpacks).
static func _pack(n: Vector3) -> float:
	var s := absf(n.x) + absf(n.y) + absf(n.z)
	var e := Vector2(n.x, n.y) / s
	if n.z < 0.0:
		e = Vector2((1.0 - absf(e.y)) * (1.0 if e.x >= 0.0 else -1.0), (1.0 - absf(e.x)) * (1.0 if e.y >= 0.0 else -1.0))
	return float(roundi((e.x * 0.5 + 0.5) * 4095.0) * 4096 + roundi((e.y * 0.5 + 0.5) * 4095.0))


## A family mesh (actor.gdshader's morph: INSTANCE_CUSTOM.a picks the shape): `parts` [colour,
## part code], `shapes` up to four lists of [centre, size], one per part (size zero: not in that
## shape).
static func family_mesh(parts: Array, shapes: Array) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ch in 3:
		st.set_custom_format(ch, SurfaceTool.CUSTOM_RGBA_FLOAT)
	for b in parts.size():
		var per: Array = []
		for sh in 4:
			var box: Array = (shapes[mini(sh, shapes.size() - 1)] as Array)[b]
			per.append(_box_verts(box[0], box[1]))
		for k in 36:
			for ch in 3:
				var o: Array = per[ch + 1]
				st.set_custom(ch, Color(o[0][k].x, o[0][k].y, o[0][k].z, _pack(o[1][k])))
			st.set_color(parts[b][0])
			st.set_normal(per[0][1][k])
			var tag := float(parts[b][2]) if parts[b].size() > 2 else 0.0
			if parts[b].size() > 3 and (k < 3 or (k >= 9 and k < 12)):
				tag = float(parts[b][3])  # one contrasting flank patch on each side
			st.set_uv(Vector2(float(parts[b][1]) + Models.MORPH, tag))
			st.add_vertex(per[0][0][k])
	st.index()
	return st.commit()


## A bike's alpha: its shape, and its rider's look for the detailed mesh (the light one passes it by).
static func _bike_alpha(m: Mover) -> float:
	return RiderModels.city_alpha(m.shape, m.shirt.to_rgba32() + int(m.v * 1000.0), m.wait > 0.0)


## The big fluffy dog's boxes [centre, size], in dog_mesh's order of parts (stage_props.gd draws him too).
static func fluffy_dog() -> Array:
	return [[Vector3(0, 0.62, 0), Vector3(0.44, 0.42, 0.82)], [Vector3(0, 0.86, -0.5), Vector3(0.32, 0.3, 0.3)],
			[Vector3(0, 0.8, -0.69), Vector3(0.14, 0.12, 0.12)],
			[Vector3(-0.13, 0.21, -0.28), Vector3(0.12, 0.42, 0.12)], [Vector3(0.13, 0.21, -0.28), Vector3(0.12, 0.42, 0.12)],
			[Vector3(-0.13, 0.21, 0.28), Vector3(0.12, 0.42, 0.12)], [Vector3(0.13, 0.21, 0.28), Vector3(0.12, 0.42, 0.12)],
			[Vector3(0, 0.84, 0.5), Vector3(0.13, 0.13, 0.3)],
			[Vector3(-0.13, 1.02, -0.48), Vector3(0.08, 0.12, 0.06)], [Vector3(0.13, 1.02, -0.48), Vector3(0.08, 0.12, 0.06)]]


## The dogs (long and low, squat and flat-faced, big and fluffy; ≤ 120 triangles each) and the
## cordon's barrier, facing -z.
static func dog_mesh() -> ArrayMesh:
	# The actor material's two-tone boxes. Group 1 folds away on the lead instance, leaving one board.
	var body := [Color.WHITE, Models.PAINT, -16.0, -17.0]
	var coat := [Color.WHITE, Models.PAINT, -21.0]
	var nose := [Color("#241c18"), Models.FIXED, -20.0]
	var parts := [body, coat, nose, coat, coat, coat, coat, coat, coat, coat]
	var Z := Vector3.ZERO
	var long := [[Vector3(0, 0.2, 0), Vector3(0.18, 0.15, 0.62)], [Vector3(0, 0.3, -0.36), Vector3(0.14, 0.14, 0.18)],
			[Vector3(0, 0.27, -0.49), Vector3(0.08, 0.07, 0.1)],
			[Vector3(-0.06, 0.065, -0.22), Vector3(0.05, 0.13, 0.05)], [Vector3(0.06, 0.065, -0.22), Vector3(0.05, 0.13, 0.05)],
			[Vector3(-0.06, 0.065, 0.22), Vector3(0.05, 0.13, 0.05)], [Vector3(0.06, 0.065, 0.22), Vector3(0.05, 0.13, 0.05)],
			[Vector3(0, 0.27, 0.38), Vector3(0.03, 0.03, 0.16)],
			[Vector3(-0.08, 0.27, -0.33), Vector3(0.03, 0.11, 0.07)], [Vector3(0.08, 0.27, -0.33), Vector3(0.03, 0.11, 0.07)]]
	var squat := [[Vector3(0, 0.27, 0), Vector3(0.3, 0.24, 0.42)], [Vector3(0, 0.38, -0.27), Vector3(0.25, 0.22, 0.16)],
			[Vector3(0, 0.33, -0.36), Vector3(0.12, 0.07, 0.04)],
			[Vector3(-0.1, 0.08, -0.14), Vector3(0.08, 0.16, 0.08)], [Vector3(0.1, 0.08, -0.14), Vector3(0.08, 0.16, 0.08)],
			[Vector3(-0.1, 0.08, 0.14), Vector3(0.08, 0.16, 0.08)], [Vector3(0.1, 0.08, 0.14), Vector3(0.08, 0.16, 0.08)],
			[Vector3(0, 0.34, 0.23), Vector3(0.06, 0.06, 0.06)],
			[Vector3(-0.1, 0.5, -0.26), Vector3(0.06, 0.06, 0.03)], [Vector3(0.1, 0.5, -0.26), Vector3(0.06, 0.06, 0.03)]]
	var fluffy := fluffy_dog()
	# The barrier: two boards across x, two legs, the rest folded away.
	var barrier := [[Vector3(0, 0.85, 0), Vector3(1.9, 0.24, 0.04)], [Vector3(0, 0.45, 0), Vector3(1.9, 0.18, 0.04)],
			[Z, Z], [Vector3(-0.88, 0.47, 0), Vector3(0.05, 0.94, 0.05)], [Vector3(0.88, 0.47, 0), Vector3(0.05, 0.94, 0.05)],
			[Vector3(-0.88, 0.02, 0), Vector3(0.06, 0.04, 0.5)], [Vector3(0.88, 0.02, 0), Vector3(0.06, 0.04, 0.5)],
			[Z, Z], [Z, Z], [Z, Z]]
	return family_mesh(parts, [long, squat, fluffy, barrier])


## The bikes, facing -z: a commuter, a Rowerilo bike (cream, a grey basket), a cargo bike with a
## child in the box, each ridden (the rider's shirt is the instance colour), and a parked Rowerilo
## bike.
static func bike_mesh() -> ArrayMesh:
	var tyre := [Models.TYRE, Models.FIXED]
	var dark := [Color("#2d3442"), Models.FIXED]
	var cream := [Color("#efe6cf"), Models.FIXED]
	var grey := [Color("#8a8d91"), Models.FIXED]
	var wood := [Color("#3b6e5a"), Models.FIXED]
	var skin := [Color("#e2b48c"), Models.FIXED]
	var shirt := [Color.WHITE, Models.PAINT]
	var trousers := [Color("#2d3442"), Models.FIXED]
	var hair := [Color("#4a3426"), Models.FIXED]
	var black := [Color("#202024"), Models.FIXED]
	var parts := [dark, cream, grey, wood, skin, black, black, shirt, skin, hair, trousers, trousers, shirt]
	var Z := [Vector3.ZERO, Vector3.ZERO]
	var wf := Models.tyre_ring(Vector3(0, 0.33, -0.52), 0.64, 0.08)
	var wr := Models.tyre_ring(Vector3(0, 0.33, 0.52), 0.64, 0.08)
	var frame := [Vector3(0, 0.62, 0), Vector3(0.05, 0.06, 0.98)]
	var basket := [Vector3(0, 0.85, -0.62), Vector3(0.36, 0.24, 0.3)]
	var bar := [Vector3(0, 1.0, -0.46), Vector3(0.5, 0.04, 0.04)]
	var seat := [Vector3(0, 0.88, 0.25), Vector3(0.12, 0.05, 0.2)]
	var rider := [[Vector3(0, 1.22, 0.12), Vector3(0.42, 0.55, 0.26)], [Vector3(0, 1.62, 0.02), Vector3(0.24, 0.24, 0.24)],
			[Vector3(0, 1.76, 0.04), Vector3(0.26, 0.07, 0.27)], [Vector3(-0.1, 0.62, 0.0), Vector3(0.14, 0.56, 0.16)],
			[Vector3(0.1, 0.62, 0.0), Vector3(0.14, 0.56, 0.16)], [Vector3(0, 1.1, -0.2), Vector3(0.52, 0.1, 0.42)]]
	var tyres: Array = []
	tyres.resize(Models.TYRE_RING * 2)
	tyres.fill(tyre)
	parts = tyres + parts
	var commuter := wf + wr + [frame, Z, Z, Z, Z, bar, seat] + rider
	var rowerilo := wf + wr + [Z, frame, basket, Z, Z, bar, seat] + rider
	var cargo := Models.tyre_ring(Vector3(0, 0.25, -1.0), 0.5, 0.08) + wr + [[Vector3(0, 0.55, -0.25), Vector3(0.05, 0.06, 1.5)],
			Z, Z, [Vector3(0, 0.62, -0.62), Vector3(0.62, 0.42, 0.62)], [Vector3(0, 0.98, -0.62), Vector3(0.2, 0.2, 0.2)],
			bar, seat] + rider
	var parked := wf + wr + [Z, frame, basket, Z, Z, bar, seat, Z, Z, Z, Z, Z, Z]
	return Models.figure(family_mesh(parts, [commuter, rowerilo, cargo, parked]), "city")


## The boulevard's scooter riders (Schodki Phase B), facing -z, a family of three: an e-scooter (a thin
## deck on two small wheels, a stem and a bar, the rider upright on the deck) and a rollerblader (the
## same rider, feet in skates, leaning forward, arms out), and the footbridge's cyclist (kladka_life.gd). The rider's shirt is the instance colour.
## The bike family's four shapes are all taken, so this is its own small MultiMesh (+1 draw call).
static func scooter_mesh() -> ArrayMesh:
	var tyre := [Models.TYRE, Models.FIXED]
	var deck := [Color("#2d3442"), Models.FIXED]
	var steel := [Color("#8a8d91"), Models.FIXED]
	var black := [Color("#202024"), Models.FIXED]
	var skin := [Color("#e2b48c"), Models.FIXED]
	var shirt := [Color.WHITE, Models.PAINT]
	var trousers := [Color("#2d3442"), Models.FIXED]
	var hair := [Color("#4a3426"), Models.FIXED]
	var skate := [Color("#e8e4da"), Models.FIXED]
	# 0 front wheel, 1 rear wheel, 2 deck, 3 stem, 4 bar, 5-6 legs, 7 torso, 8 head, 9 hair, 10-11 skates,
	# 12-13 arms.
	var parts := [tyre, tyre, deck, steel, black, trousers, trousers, shirt, skin, hair, skate, skate, shirt, shirt]
	var Z := [Vector3.ZERO, Vector3.ZERO]
	var scooter := [[Vector3(0, 0.1, -0.5), Vector3(0.05, 0.2, 0.2)], [Vector3(0, 0.1, 0.5), Vector3(0.05, 0.2, 0.2)],
			[Vector3(0, 0.17, 0.0), Vector3(0.14, 0.04, 0.95)], [Vector3(0, 0.62, -0.46), Vector3(0.04, 0.92, 0.04)],
			[Vector3(0, 1.1, -0.46), Vector3(0.46, 0.04, 0.04)],
			[Vector3(-0.08, 0.6, 0.2), Vector3(0.14, 0.86, 0.16)], [Vector3(0.08, 0.6, 0.0), Vector3(0.14, 0.86, 0.16)],
			[Vector3(0, 1.3, 0.1), Vector3(0.42, 0.6, 0.26)], [Vector3(0, 1.75, 0.08), Vector3(0.24, 0.24, 0.24)],
			[Vector3(0, 1.89, 0.1), Vector3(0.26, 0.07, 0.27)], Z, Z,
			[Vector3(-0.28, 1.2, -0.2), Vector3(0.1, 0.1, 0.5)], [Vector3(0.28, 1.2, -0.2), Vector3(0.1, 0.1, 0.5)]]
	var blader := [Z, Z, Z, Z, Z,
			[Vector3(-0.11, 0.52, -0.2), Vector3(0.15, 0.78, 0.17)], [Vector3(0.11, 0.52, 0.22), Vector3(0.15, 0.78, 0.17)],
			[Vector3(0, 1.1, -0.1), Vector3(0.42, 0.6, 0.26)], [Vector3(0, 1.55, -0.2), Vector3(0.24, 0.24, 0.24)],
			[Vector3(0, 1.69, -0.18), Vector3(0.26, 0.07, 0.27)],
			[Vector3(-0.11, 0.07, -0.22), Vector3(0.12, 0.13, 0.4)], [Vector3(0.11, 0.07, 0.24), Vector3(0.12, 0.13, 0.4)],
			[Vector3(-0.34, 1.05, -0.05), Vector3(0.1, 0.1, 0.5)], [Vector3(0.34, 1.05, -0.2), Vector3(0.1, 0.1, 0.5)]]
	# The footbridge's cyclist (2026-11-20): the wheels big, the deck as the top tube, the stem as the
	# fork, the rider seated and leaning to the bar, the skates as the pedals.
	var cyclist := [[Vector3(0, 0.66, -0.02), Vector3(0.06, 0.06, 0.92)], [Vector3(0, 0.62, -0.5), Vector3(0.05, 0.6, 0.05)],
			[Vector3(0, 0.98, -0.46), Vector3(0.5, 0.04, 0.04)],
			[Vector3(-0.11, 0.62, 0.1), Vector3(0.13, 0.62, 0.15)], [Vector3(0.11, 0.52, -0.02), Vector3(0.13, 0.62, 0.15)],
			[Vector3(0, 1.2, 0.08), Vector3(0.4, 0.56, 0.26)], [Vector3(0, 1.6, -0.12), Vector3(0.24, 0.24, 0.24)],
			[Vector3(0, 1.74, -0.1), Vector3(0.26, 0.07, 0.27)],
			[Vector3(-0.12, 0.28, 0.02), Vector3(0.1, 0.05, 0.16)], [Vector3(0.12, 0.42, -0.06), Vector3(0.1, 0.05, 0.16)],
			[Vector3(-0.22, 1.12, -0.22), Vector3(0.09, 0.09, 0.48)], [Vector3(0.22, 1.12, -0.22), Vector3(0.09, 0.09, 0.48)]]
	# The skateboarder (Pomnik Kościuszkowców): the deck under him, the trucks as two short blocks,
	# the rider side-on to the way he rolls (shoulders along it), knees bent, arms out for balance.
	var skater := [[Vector3(0, 0.05, -0.3), Vector3(0.2, 0.07, 0.08)], [Vector3(0, 0.05, 0.3), Vector3(0.2, 0.07, 0.08)],
			[Vector3(0, 0.11, 0.0), Vector3(0.22, 0.03, 0.82)], Z, Z,
			[Vector3(0.0, 0.5, -0.2), Vector3(0.15, 0.76, 0.16)], [Vector3(0.0, 0.5, 0.22), Vector3(0.15, 0.76, 0.16)],
			[Vector3(0.04, 1.12, 0.0), Vector3(0.26, 0.58, 0.42)], [Vector3(0.06, 1.55, 0.0), Vector3(0.24, 0.24, 0.24)],
			[Vector3(0.06, 1.69, 0.0), Vector3(0.26, 0.07, 0.27)], Z, Z,
			[Vector3(0.0, 1.22, -0.48), Vector3(0.1, 0.1, 0.5)], [Vector3(0.0, 1.3, 0.48), Vector3(0.1, 0.1, 0.5)]]
	# The first two parts, the wheels, become a ring each for the cyclist; the other three shapes keep
	# their one box and fold the rest away.
	var tyres: Array = []
	tyres.resize(Models.TYRE_RING * 2)
	tyres.fill(tyre)
	var ringed: Array = []
	for shape: Array in [scooter, blader, skater]:
		var wheels: Array = []
		for i in 2:
			wheels.append(shape[i])
			for k in Models.TYRE_RING - 1:
				wheels.append(Z)
		ringed.append(wheels + shape.slice(2))
	var round_wheels := Models.tyre_ring(Vector3(0, 0.34, -0.55), 0.68, 0.08) + Models.tyre_ring(Vector3(0, 0.34, 0.5), 0.68, 0.08)
	return Models.figure(family_mesh(tyres + parts.slice(2), [ringed[0], ringed[1], round_wheels + cyclist, ringed[2]]), "roller")


## The skaters at Pomnik Kościuszkowców at clock `t` and `hour`, as the riders' instances
## [position (map x, z), yaw, shape, shirt, lift]: three loop the plaza, one rides along the west
## ledge and ollies up onto it (lift: how high the board is off the paving). None out of SKATE_HOURS.
static func skater_figures(t: float, hour: float) -> Array:
	var out: Array = []
	if not in_hours(SKATE_HOURS, hour):
		return out
	var side := Vector2(-SKATE_A.y, SKATE_A.x)
	for k: Array in SKATERS:
		var cu := float(k[1])
		var cv := float(k[2])
		var ru := float(k[3])
		var rv := float(k[4])
		var speed := float(k[5])
		var u := 0.0
		var v := cv
		var du := 0.0
		var dv := 0.0
		var lift := 0.0
		if str(k[0]) == "loop":
			# an ellipse at about `speed` m/s (its mean radius), the sign picks the way round
			var a := float(k[6]) * TAU + t * speed / (0.5 * (ru + rv))
			u = cu + ru * cos(a)
			v = cv + rv * sin(a)
			du = -ru * sin(a) * signf(speed)
			dv = rv * cos(a) * signf(speed)
			# an ollie every 4 s, half a second in the air
			var h := fposmod(t + float(k[6]) * 4.0, 4.0)
			lift = 0.35 * sin(PI * h / 0.5) if h < 0.5 else 0.0
		else:
			var f := float(k[6]) + t * speed / (2.0 * ru)
			var x := fposmod(f, 1.0)
			u = cu + (2.0 * x if x < 0.5 else 2.0 - 2.0 * x) * ru
			du = 1.0 if x < 0.5 else -1.0
			# on the ledge between its ends; the hop up and the drop off 0.6 m either side
			var on := u - SKATE_LEDGE.x
			var off := SKATE_LEDGE.y - u
			if on > 0.0 and off > 0.0:
				lift = SKATE_LEDGE_H
			elif on > -0.6 and off > -0.6:
				lift = SKATE_LEDGE_H + 0.25 * sin(PI * (1.0 + minf(on, off) / 0.6))
				lift = maxf(lift, 0.0)
		var dir := (SKATE_A * du + side * dv).normalized()
		# the board runs along the way he rolls: the mesh faces -z, so yaw as the riders'
		out.append([SKATE_C + SKATE_A * u + side * v, atan2(-dir.x, -dir.y), SKATER, Color(str(k[7])), lift])
	return out


## The skaters on the Christmas rink at clock `t` and `hour`, as the riders' instances [position
## (map x, z), yaw, shape, shirt, lift over the ground at that point (`ground`: the paving's height
## there -> lift = ice - paving)]: each circles the Syrenka anticlockwise, weaving in and out a
## little. None out of RINK_HOURS.
static func rink_figures(t: float, hour: float, ice_y: float, ground: Callable) -> Array:
	var out: Array = []
	if not in_hours(RINK_HOURS, hour):
		return out
	for k: Array in RINK_SKATERS:
		var r0 := float(k[0])
		var speed := float(k[1])
		var a := float(k[2]) * TAU + t * speed / r0
		var weave := float(k[3]) * sin(t * 0.7 + float(k[2]) * 11.0)
		var r := clampf(r0 + weave, 6.0, 14.2)
		var q := RINK_C + Vector2(cos(a), sin(a)) * r
		# anticlockwise on the map (x, z): the way round is the tangent (-sin, cos) turned by the weave
		var dir := Vector2(-sin(a), cos(a))
		var yaw := atan2(-dir.x, -dir.y)
		out.append([q, yaw, BLADER, Color(str(k[4])), ice_y - float(ground.call(q))])
	return out


## A sign: a dark board with lines of the pixel font (lit at night: actor.gdshader's LIT_SIGN)
## and two posts, facing +z (the reader). `px` the pixel's size (m).
func _sign_mesh(lines: Array, px: float, ink: Color, board: Color, posts := 0) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var w := 0
	for l: String in lines:
		w = maxi(w, PixelFont.width(l))
	var bw := (w + 6) * px
	var bh := (lines.size() * PixelFont.LINE + 3) * px
	Models.box(st, Vector3(0, 0, -0.03), Vector3(bw, bh, 0.06), board)
	for i in lines.size():
		var l: String = lines[i]
		var lw := PixelFont.width(l) * px
		PixelFont.add_quads(st, l, Vector3(-lw * 0.5, bh * 0.5 - 1.5 * px - i * PixelFont.LINE * px, 0.0), Vector3.RIGHT, Vector3.DOWN,
				px, ink, Models.LIT_SIGN)
	for k in posts:
		var x := (bw * 0.5 - 0.06) * (-1.0 if k == 0 else 1.0)
		Models.box(st, Vector3(x, -1.3, -0.03), Vector3(0.08, 2.6, 0.08), Color("#3a3b3f"))
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = Models.material()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


func _build_drawing() -> void:
	_dog_mm = _new_mm(dog_mesh(), DOG_BUFFER)
	_dog_buf.resize(DOG_BUFFER * 16)
	_dog_buf.fill(0.0)
	_dog_mmi = _new_mmi(_dog_mm, "Dogs")
	_bike_mm = _new_mm(bike_mesh(), BIKE_CAP)
	_bike_buf.resize(BIKE_CAP * 16)
	_bike_buf.fill(0.0)
	_bike_mmi = _new_mmi(_bike_mm, "Bikes")
	_ped_mm = _new_mm(Props.pedzik_rider(), PEDZIK_CAP)
	_ped_buf.resize(PEDZIK_CAP * 16)
	_ped_buf.fill(0.0)
	_ped_mmi = _new_mmi(_ped_mm, "Pedzik")
	_sc_mm = _new_mm(kukuryznik_mesh(), KUK_CAP)
	_sc_buf.resize(KUK_CAP * 16)
	_sc_buf.fill(0.0)
	_sc_mmi = _new_mmi(_sc_mm, "Kukuryznik")
	_scoot_mm = _new_mm(scooter_mesh(), SCOOT_CAP)
	_scoot_buf.resize(SCOOT_CAP * 16)
	_scoot_buf.fill(0.0)
	_scoot_mmi = _new_mmi(_scoot_mm, "Scooters")
	_gbuf.resize(Pedestrians.GUESTS * 16)
	_gbuf.fill(0.0)
	# Loop jobs-2: the armchair on the man's head (shown only near him).
	_chair = MeshInstance3D.new()
	_chair.name = "Armchair"
	_chair.mesh = Props.carried_armchair()
	_chair.material_override = Models.material()
	_chair.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_chair.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_chair.visible = false
	add_child(_chair)


func _new_mm(mesh: ArrayMesh, cap: int) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	InstanceBuffers.prepare(mm)
	mm.mesh = mesh
	mm.instance_count = cap
	mm.visible_instance_count = 0
	return mm


func _new_mmi(mm: MultiMesh, n: String) -> MultiMeshInstance3D:
	var mmi := MultiMeshInstance3D.new()
	mmi.name = n
	mmi.multimesh = mm
	mmi.material_override = Models.material()
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	mmi.visible = false
	add_child(mmi)
	return mmi


## One instance into `buf` at `i`: at `at` facing `yaw` (as crowds.gd's), `scale`, the paint and
## the family's shape.
static func put(buf: PackedFloat32Array, i: int, at: Vector3, yaw: float, scale: Vector3, paint: Color, shape: float) -> void:
	var b := i * 16
	var c := cos(yaw)
	var s := sin(yaw)
	buf[b] = c * scale.x
	buf[b + 1] = 0.0
	buf[b + 2] = s * scale.z
	buf[b + 3] = at.x
	buf[b + 4] = 0.0
	buf[b + 5] = scale.y
	buf[b + 6] = 0.0
	buf[b + 7] = at.y
	buf[b + 8] = -s * scale.x
	buf[b + 9] = 0.0
	buf[b + 10] = c * scale.z
	buf[b + 11] = at.z
	buf[b + 12] = paint.r
	buf[b + 13] = paint.g
	buf[b + 14] = paint.b
	buf[b + 15] = shape


# --- the trend cycle (vision 3.4) -------------------------------------------------------------

## The cycle's day number now: --trend-day, Live's date, or the session's.
func days_now() -> int:
	if trend_day_flag >= 0:
		return trend_day_flag
	var cal: Dictionary = calendar.call() if calendar.is_valid() else {}
	if bool(cal.get("live", false)) and int(cal.get("date", 0)) > 0:
		return day_number(int(cal["date"]))
	return session_days(session)


## Where Kolka gathers (its route's start), INF before the index is built or without a route.
func kolka_start_at() -> Vector2:
	if _kolka.is_empty():
		return Vector2.INF
	return (_kolka["pts"] as PackedVector2Array)[0]


## The game clock's hour at the last tick (trend_job.gd).
func hour_now() -> float:
	return _hour


## The game weekday at the last tick, 1 Monday .. 7 Sunday (trend_job.gd's drop).
func weekday_now() -> int:
	return _weekday


## crowds.gd's `trend`: a slot's (or Lukrownia's) queue now, without the amount (crowds.gd
## applies it), and its line's tag.
func trend_queue(id: String) -> Array:
	if id == LUKROWNIA:
		return [FAT_QUEUE if fat_thursday else 0, "queue"]
	var i := SLOTS.find(id)
	if i < 0 or i >= slots_now.size():
		return [0, ""]
	return [slot_queue(slots_now[i], _hour), str(slots_now[i]["tag"])]


func _trend_tick() -> void:
	var cal: Dictionary = calendar.call() if calendar.is_valid() else {}
	var date := int(cal.get("date", 0))
	var live := bool(cal.get("live", false))
	# The day number and Fat Thursday hang on the date: read again when it (or Live) changes.
	if date != _date or live != _date_live or trend_day_flag >= 0 or not live:
		_days = days_now()
		_date_fat = fat_queue(live, date, float(FAT_HOURS[0])) > 0
	_date = date
	_date_live = live
	fat_thursday = _date_fat and _hour >= float(FAT_HOURS[0]) and _hour < float(FAT_HOURS[1])
	if not trend_log and _days == _slots_days and slots_now.size() == SLOTS.size():
		return  # the slots' states hang on the day only (the queues are read when needed)
	_slots_days = _days
	var changed := slots_now.size() != SLOTS.size()
	var now: Array[Dictionary] = []
	for i in SLOTS.size():
		var st := slot_state(_days, i)
		now.append(st)
		if not changed and (int(st["day"]) != int(slots_now[i]["day"]) or int(st["trend"]) != int(slots_now[i]["trend"])):
			changed = true
	var hour_q := PackedInt32Array()
	for i in now.size():
		hour_q.append(slot_queue(now[i], _hour))
	var old_q := PackedInt32Array()
	for i in slots_now.size():
		old_q.append(slot_queue(slots_now[i], _hour - TICK / 3600.0))
	slots_now = now
	if trend_log and (changed or hour_q != old_q):
		for i in now.size():
			print("trend: slot %d day %d queue %d (%s, %s)" % [i + 1, int(now[i]["day"]), hour_q[i], now[i]["word"], SLOTS[i]])
		if fat_thursday:
			print("trend: Lukrownia's Fat Thursday queue %d" % FAT_QUEUE)


## The fascias near the view: built when the slot's word changes, hidden further than FASCIA_R.
func _fascia_tick(eye: Vector2) -> void:
	if slot_doors.is_empty() or slots_now.is_empty():
		return
	while _fascias.size() < slot_doors.size():
		_fascias.append(null)
		_fascia_key.append("")
	for i in slot_doors.size():
		var near := eye.distance_to(slot_doors[i]) <= FASCIA_R and slot_doors[i] != Vector2.INF
		var st: Dictionary = slots_now[i]
		var key := "%s|%d" % [st["word"], 1 if int(st["day"]) == 1 else 0] if near else ""
		if near and key != _fascia_key[i]:
			if _fascias[i] != null:
				_fascias[i].queue_free()
			var lines: Array = ["WIRALEK · NOWOŚĆ!" if int(st["day"]) == 1 else "WIRALEK"]
			for l in PixelFont.wrap_lines(str(st["word"]), 100):
				lines.append(l)
			var mi := _sign_mesh(lines, FASCIA_PX, Color("#ff7ac8") if int(st["day"]) < CYCLE else Color("#c9c2d8"), Color("#1c1f26"))
			var door := slot_doors[i]
			var out := slot_out[i]
			var at := door - out * 0.6
			mi.position = Vector3(at.x, (map.ground_height(at.x, at.y) if map != null else 0.0) + 3.1, at.y)
			# The sign's words read from its -z side: turned so they face the street (`out`).
			mi.rotation.y = atan2(-out.x, -out.y)
			add_child(mi)
			_fascias[i] = mi
			_fascia_key[i] = key
		if _fascias[i] != null:
			_fascias[i].visible = near


## E18 and E19, seen from the car: a slot's day 1, 4 and WKRÓTCE of one trend; all three on day 1.
func _trend_eggs(p: Vector2) -> void:
	if egg_book == null or slots_now.is_empty():
		return
	for i in slot_doors.size():
		if p.distance_to(slot_doors[i]) > SEEN_R:
			continue
		var key := "trend_seen_%d" % i
		var mem: Dictionary = (wallet.keep.get(key, {}) as Dictionary).duplicate(true) if wallet != null else _seen_e18.get(key, {})
		var before := str(mem)
		var done := e18_step(mem, slots_now[i])
		if str(mem) != before:
			if wallet != null:
				wallet.keep[key] = mem
				wallet.save()
			else:
				_seen_e18[key] = mem
			if trend_log:
				print("trend: slot %d seen on day %d (trend %d, seen days %s)" % [i + 1, int(slots_now[i]["day"]), int(mem["cycle"]), mem["days"]])
		if done:
			_fire("e18")
		if all_new(_days):
			_fire("e19")


## Loop jobs-2: the armchair man now: [position, yaw] (his way's point at the session's time).
func armchair_pose() -> Array:
	if _arm.is_empty():
		return [Vector3.INF, 0.0]
	var at := armchair_at(t, float(_arm["len"]))
	var pts: PackedVector2Array = _arm["pts"]
	var cum: PackedFloat32Array = _arm["cum"]
	var h: PackedFloat32Array = _arm["h"]
	var i := cum.bsearch(at.x) - 1
	i = clampi(i, 0, pts.size() - 2)
	var span := maxf(cum[i + 1] - cum[i], 0.001)
	var k := clampf((at.x - cum[i]) / span, 0.0, 1.0)
	var p := pts[i].lerp(pts[i + 1], k)
	var dir := (pts[i + 1] - pts[i]) * at.y
	return [Vector3(p.x, lerpf(h[i], h[i + 1], k), p.y), atan2(-dir.x, -dir.y)]


## Loop jobs-2: he is out (his day, the shops' hours, or --armchair) and his way is known.
func armchair_out() -> bool:
	return not _arm.is_empty() and (armchair_flag or (armchair_day(days_now()) and in_hours([SHOP_HOURS], _hour)))


func _fire(id: String) -> bool:
	if egg_book == null or egg_book.is_found(id):
		return false
	var s: Dictionary = probe.call() if probe.is_valid() else {}
	if s.is_empty():
		return false
	return egg_book.fire(id, s)


# --- the logic -------------------------------------------------------------------------------

## Teaser 4 (F, 2026-11-21: "the kukuryźniarze gang going on the pavement somewhere"):
## `--scoot-gang=X,Z[,T[,DIR]]` puts a pack of riders on the footway nearest (X, Z) T s after the
## start, riding the path's way (DIR 1) or against it (-1). Videos only.
var gang_at := Vector3(0.0, 0.0, -1.0)
var gang_dir := 1.0


## --scoot-gang=X,Z[,T[,DIR]] (videos): main.gd hands the flags over; the pack waits for gang_at.z s.
func use_flags(f: DevFlags) -> void:
	gang_at = f.scoot_gang
	gang_dir = f.scoot_gang_dir
	_gangs_on = f.gangs
	_gang_now = f.gang_now if f.gangs else ""
const GANG_TEASER_N := 5


## The teaser's pack (gang_at): GANG_TEASER_N riders on one footway near `at`, two abreast,
## 3.2 m apart, a little slower than on a cycle path. In the mob's list, so they stay MOB_LIFE s.
func force_gang(at: Vector2, n: int, dir: float) -> void:
	if not _mob.is_empty():
		return
	var hit := _nearest_on("foot", at, 40.0)
	if hit.is_empty():
		push_warning("--scoot-gang: no footway within 40 m of %s" % at)
		return
	var i: int = hit[0]
	var j: int = hit[1]
	var cum := _cum_of("foot", i)
	var s0: float = cum[j] + _foot[i][j].distance_to(hit[2])
	var v := _rng.randf_range(SCOOT_V.x, SCOOT_V.y) * 0.55
	_mob_t = t
	for k in n:
		var m := Mover.new()
		m.kind = "scoot"
		m.kd = SCOOT_K
		m.pset = "foot"
		m.i = i
		m.dir = signf(dir) if dir != 0.0 else 1.0
		m.s = clampf(s0 - m.dir * k * 3.2, 0.0, cum[cum.size() - 1])
		m.v = v
		m.off = -0.45 if k % 2 == 0 else 0.45
		m.want_off = m.off
		_dress_scoot(m)
		m.p2 = _foot[i][0]
		m.p3 = Vector3(m.p2.x, 0.0, m.p2.y)
		_place_mover(m)
		_mob.append(m)
	_full = true
	print("life: the teaser's Kukuryznik pack, %d riders at %.0f, %.0f" % [n, hit[2].x, hit[2].y])


func _process(dt: float) -> void:
	if dt <= 0.0 or not clock.is_valid():
		return
	var t0 := Time.get_ticks_usec()
	t += dt
	if _index_task >= 0 and WorkerThreadPool.is_task_completed(_index_task):
		WorkerThreadPool.wait_for_task_completion(_index_task)
		_index_task = -1
		_finish_index()
	if gang_at.z >= 0.0 and t >= gang_at.z and not _foot.is_empty():
		force_gang(Vector2(gang_at.x, gang_at.y), GANG_TEASER_N, gang_dir)
		gang_at.z = -1.0
	_tick_t += dt
	if _tick_t + 0.000001 >= TICK and TickTurns.mine(self, _tick_t - TICK):
		var step := _tick_t
		_tick_t = 0.0
		tick(step)
	if _active:
		_move_t += dt
		if _move_t >= MOVE_TICK:
			var mstep := _move_t
			_move_t = 0.0
			_move(mstep)
		else:
			for mm: MultiMesh in _glides:
				_glides[mm].frame(dt)
	if walkers != null:
		_dive_t += dt
		if _dive_t >= MOVE_TICK:
			_dive_t = 0.0
			_walker_dive()
	if soak:
		_soak_frame(dt)
	if zajac_rig:
		_zajac_rig_frame(dt)
	spent_usec += Time.get_ticks_usec() - t0


## One tick of the logic, `step` seconds after the last.
func tick(step: float) -> void:
	var now: Dictionary = clock.call()
	_hour = float(now["hour"])
	_weekday = int(now["weekday"])
	_trend_tick()
	var eye3: Vector3 = focus.call() if focus.is_valid() else Vector3.ZERO
	var eye := Vector2(eye3.x, eye3.z)
	_fascia_tick(eye)
	var veh: Array = vehicle.call() if vehicle.is_valid() else [Vector3.INF, 0.0, false, 0.0, 0.0]
	var vp: Vector3 = veh[0]
	var p2 := Vector2(vp.x, vp.z)
	if vp != Vector3.INF:
		_trend_eggs(p2)
	# Loop couriers: the couriers waiting at the stands near the view (no index needed).
	_wait_tick(eye)
	if not _ready:
		if not _waiting.is_empty():
			_active = true
		return
	_kolka_clock()
	var zone := false
	for z in _zones:
		if eye.distance_to(z) < ZONE_R:
			zone = true
			break
	var blvd := false
	for id: String in _blvd_spots:
		if eye.distance_to(_blvd_spots[id][0]) < Crowds.BULWARY_R + float(_blvd_spots[id][2]):
			blvd = true
			break
	_on_blvd = blvd
	var run_zone := false
	for z in _run_zones:
		if eye.distance_to(z) < RUN_ZONE_R:
			run_zone = true
			break
	# The movers: spawn up to the count near the view, drop the far ones.
	var car2 := p2 if vp != Vector3.INF and not bool(veh[2]) else Vector2.INF
	var dogs_changed := _keep(_dogs, dog_count(_hour, zone, amount), "dog", eye, car2, float(veh[3]))
	var riders_changed := _keep(_riders, rider_count(_hour, amount, blvd), "rider", eye, car2)
	var couriers_changed := _keep(_pedziks, pedzik_count(_hour, amount) if pedzik_on else 0, "pedzik", eye, car2)
	var kerb_changed := _keep(_kerbers, kerb_count(_hour, amount) if pedzik_on and graph != null else 0, "kerb", eye, car2)
	var runners_changed := _keep(_runners, runner_count(_hour, run_zone, amount), "runner", eye, car2)
	_keep(_scoots, scoot_count(_hour, amount) if pedzik_on else 0, "scoot", eye, car2)
	_keep_mob(eye)
	if dogs_changed or runners_changed:
		_publish_walkers()
	if riders_changed or couriers_changed or kerb_changed:
		_publish_riders()
	_shown_now = _shown_bits(eye)
	# Who is on screen, for the step's rate: inside the view's ground rectangle and VIS_MARGIN
	# (traffic.gd's, read once), else on_screen per mover (without either: all are).
	var test := on_screen.is_valid()
	var vc := Vector2.ZERO
	var vr := Vector2.RIGHT
	var va := Vector2.UP
	var vh := Vector2.ZERO
	if view != null:
		vc = view.view_centre
		vr = view.view_right
		va = view.view_ahead
		vh = (view.view_half as Vector2) + Vector2.ONE * VIS_MARGIN
	for list: Array[Mover] in [_dogs, _riders, _runners, _pedziks, _kerbers, _scoots, _mob]:
		for m in list:
			if view != null:
				var q := m.p2 - vc
				m.vis = absf(q.dot(vr)) <= vh.x and absf(q.dot(va)) <= vh.y
			else:
				m.vis = not test or bool(on_screen.call(m.p3, 1.8))
	var kphase := _kolka_state
	var hyrax := hyrax_on(_hour, _weekday) and not _hyrax.is_empty()
	var infl := in_hours([INFLUENCER_HOURS], _hour) and not _infl.is_empty()
	var aport := in_hours([APORT_HOURS], _hour) and not _aport.is_empty() and str(_aport["mem"]["state"]) != "home"
	levels = {"influencer": 1.0 if infl else 0.0, "hyrax": 1.0 if hyrax else 0.0, "kolka": 1.0 if kphase != "" else 0.0,
			"dogs": float(_dogs.size()), "riders": float(_riders.size())}
	var near_fixed := false
	if not _docks.is_empty() and eye.distance_to(_docks[0]["at"]) < NEAR_R:
		near_fixed = true
	if hyrax and eye.distance_to(_hyrax["at"]) < NEAR_R + 100.0:
		near_fixed = true
	if infl and eye.distance_to(_infl["at"]) < NEAR_R:
		near_fixed = true
	if aport and eye.distance_to(Vector2(_aport["dog"].x, _aport["dog"].z)) < NEAR_R + 100.0:
		near_fixed = true
	# Loop jobs-2: the armchair man (near the view: he walks; the car beside him: E34).
	_arm_on = armchair_out()
	if _arm_on:
		var pose := armchair_pose()
		var ap: Vector3 = pose[0]
		if eye.distance_to(Vector2(ap.x, ap.z)) < NEAR_R:
			near_fixed = true
		if not veh[2] and vp != Vector3.INF and p2.distance_to(Vector2(ap.x, ap.z)) <= ARMCHAIR_EGG:
			met_armchair += 1
			if _fire("e34") and life_log:
				print("life: passed the armchair man at %.0f, %.0f" % [ap.x, ap.z])
	if _chair != null and _chair.visible and _shown_now & ARM_BIT == 0:
		_chair.visible = false
	# Schodki Phase B: the steps' patrol, walkers and scooters (near the view: they walk; a view near
	# an officer gets his line now and then).
	if _blvd_near(eye):
		near_fixed = true
		_blvd_talk(eye, step)
	# The skaters at Pomnik Kościuszkowców: on the plaza by day and evening when the view is near.
	_skate_on = amount > 0.0 and in_hours(SKATE_HOURS, _hour) and eye.distance_to(SKATE_C) < SKATE_R
	near_fixed = near_fixed or _skate_on
	_rink_on = amount > 0.0 and _xmas() and in_hours(RINK_HOURS, _hour) and eye.distance_to(RINK_C) < RINK_R
	near_fixed = near_fixed or _rink_on
	var kolka_near := kphase != "" and not _kolka.is_empty() and eye.distance_to(_kolka_centre()) < NEAR_R + 200.0
	if _banner != null:
		_banner.visible = hyrax and eye.distance_to(_hyrax["at"]) < FASCIA_R
	var was := _active
	_active = not _dogs.is_empty() or not _riders.is_empty() or not _runners.is_empty() or not _pedziks.is_empty() or near_fixed or kolka_near \
			or not _kerbers.is_empty() or not _waiting.is_empty() or not _scoots.is_empty() or not _mob.is_empty() or not _gang.is_empty()
	if was and not _active:
		_publish_gang()
		_hide_all()
		if _walker_index != null:
			_walker_index.clear(WalkerIndex.Layer.CITY_LIFE)
	if pedzik_on:
		_scoot_tick(eye, veh, step)
	if not veh[2] and vp != Vector3.INF:
		_bell_tick(vp, float(veh[1]), step)
		_follow_tick(p2, float(veh[1]), step)
	if kphase == "run" and not _kolka.is_empty():
		_zajac_tick(vp, float(veh[1]), bool(veh[2]), step)
	if kphase != "" and kolka_near:
		_kolka_talk(eye, step)
	if hyrax and eye.distance_to(_hyrax["at"]) < NEAR_R:
		_hyrax_talk(step)
	if infl and vp != Vector3.INF:
		_infl_tick(p2, float(veh[1]), bool(veh[2]), step)
	if vp != Vector3.INF and not bool(veh[2]):
		_tiny_tick(p2, float(veh[1]))
	if aport:
		_aport_tick(veh)
	if dogs_log or life_log or soak or pedzik_log:
		_log_t -= step
		if _log_t <= 0.0:
			_log_t = MINUTE
			if dogs_log:
				print("dogs: %s" % dog_summary())
			if life_log:
				print("life: %s" % life_summary())
			if pedzik_log:
				print("pedzik: %s" % pedzik_summary())
			if soak:
				print("life: soak %.1f min · dogs %d near (%d met) · riders %d (%d met) · runners %d · overlaps %d · closest %s" % [
						t / 60.0, _dogs.size(), met_dogs, _riders.size(), met_riders, _runners.size(), overlaps,
						"%.2f m" % closest if closest < INF else "-"])


# --- loop couriers: the couriers waiting at the kebab stands -----------------------------------

## The couriers waiting at the stands within NEAR_R of `eye` at night (waiting_count, less the ones the
## race took): a change writes everything at the next step. The race's take comes back when its stand
## leaves the band (NEAR_R + 100 m) or the night ends.
func _wait_tick(eye: Vector2) -> void:
	var list: Array = []
	var sig := 0
	if pedzik_on and not stands.is_empty() and pedzik_night(_hour):
		var day := days_now()
		for i in stands.size():
			var at: Vector3 = stands[i][0]
			var d := eye.distance_to(Vector2(at.x, at.z))
			if d > NEAR_R:
				if d > NEAR_R + 100.0 and _taken.has(i):
					_taken.erase(i)
				continue
			var n := waiting_count(i, day, _hour) - int(_taken.get(i, 0))
			var spots := _spots_of(i)
			for k in mini(n, spots.size()):
				list.append([i, spots[k][0], spots[k][1]])
				sig = (sig * 31 + i * 4 + k + 1) % 1000000007
	elif not _taken.is_empty():
		_taken.clear()
	if sig != _wait_sig or list.size() != _waiting.size():
		_wait_sig = sig
		_waiting = list
		_full = true


## Stand i's free spots for its couriers (worked out once): WAIT_SPOTS beside the kiosk with no roof
## over them and no lane under them, the first WAIT_MAX; each [at, yaw] (the bike pointing at the road,
## as the counter faces).
func _spots_of(i: int) -> Array:
	if _wait_spots.has(i):
		return _wait_spots[i]
	var at: Vector3 = stands[i][0]
	var yaw: float = stands[i][1]
	var b := Basis(Vector3.UP, yaw)
	var out: Array = []
	for o: Vector2 in WAIT_SPOTS:
		if out.size() >= WAIT_MAX:
			break
		var p3 := at + b * Vector3(o.x, 0.0, o.y)
		if map != null:
			if map.roof_height(p3.x, p3.z) - map.ground_height(p3.x, p3.z) > 1.0:
				continue
			p3.y = map.ground_height(p3.x, p3.z)
		if graph != null and not graph.snap(Vector2(p3.x, p3.z), 1.8).is_empty():
			continue
		out.append([p3, yaw])
	_wait_spots[i] = out
	return out


## The couriers waiting at stand i now ([at, yaw] each; [] by day, or none there): courier_race.gd's
## challenger is one of them. By the rule, wherever the view is.
func waiting_at(i: int) -> Array:
	if not pedzik_on or i < 0 or i >= stands.size() or not clock.is_valid():
		return []
	var hour := float((clock.call() as Dictionary)["hour"])
	var n := waiting_count(i, days_now(), hour) - int(_taken.get(i, 0))
	var spots := _spots_of(i)
	var out: Array = []
	for k in mini(n, spots.size()):
		out.append(spots[k])
	return out


## The race took a courier from stand i (he gets on his bike: courier_race.gd draws him riding):
## one fewer waits there; his pose ([at, yaw], the last spot taken), [] when none was waiting.
func take_waiting(i: int) -> Array:
	var w := waiting_at(i)
	if w.is_empty():
		return []
	_taken[i] = int(_taken.get(i, 0)) + 1
	var eye3: Vector3 = focus.call() if focus.is_valid() else Vector3.ZERO
	_wait_tick(Vector2(eye3.x, eye3.z))
	if pedzik_log:
		print("pedzik: a courier waiting at stand %d gets on his bike for the race (%d left there)" % [i, w.size() - 1])
	return w[w.size() - 1]


## "07:30 day 6 · 10 walkers (zone) · 3 at trees · barks 2 · horn lines 1".
func dog_summary() -> String:
	var at_trees := 0
	for d in _dogs:
		at_trees += int(float(d["wait"]) > 0.0)
	var zone := false
	var eye3: Vector3 = focus.call() if focus.is_valid() else Vector3.ZERO
	for z in _zones:
		if Vector2(eye3.x, eye3.z).distance_to(z) < ZONE_R:
			zone = true
	var near := INF
	var near_at := Vector2.ZERO
	for d in _dogs:
		var dd := (d["d2"] as Vector2).distance_to(Vector2(eye3.x, eye3.z))
		if dd < near:
			near = dd
			near_at = d["d2"]
	return "%02d:%02d day %d · %d walkers%s · %d at trees · barks %d · horn lines %d · nearest %s" % [int(_hour), int(fmod(_hour, 1.0) * 60.0),
			_weekday, _dogs.size(), " (Powiśle / Plac Zbawiciela ×2)" if zone else "", at_trees, barks, horn_lines,
			"%.0f m (at %.0f, %.0f)" % [near, near_at.x, near_at.y] if near < INF else "-"]


func life_summary() -> String:
	return "%02d:%02d day %d · riders %d · runners %d · Kolka %s · Hyrax %s · bells %d · Zając %d (paid %d, pacing %.0f m)" % [int(_hour),
			int(fmod(_hour, 1.0) * 60.0), _weekday, _riders.size(), _runners.size(),
			_kolka_state if _kolka_state != "" else "off",
			"on" if hyrax_on(_hour, _weekday) else "off", bells, zajac_cheers, zajac_paid, _zajac_m]


## Loop couriers: "01:30 · 6 on the paths, 5 on the kerb · 3 waiting at 2 stands · swerves 4 · hops 1 · lines 1".
func pedzik_summary() -> String:
	var at := {}
	for w: Array in _waiting:
		at[w[0]] = true
	return "%02d:%02d · %d on the paths, %d on the kerb · %d waiting at %d stands · swerves %d · hops %d · lines %d" % [int(_hour),
			int(fmod(_hour, 1.0) * 60.0), _pedziks.size(), _kerbers.size(), _waiting.size(), at.size(), pedzik_swerves,
			pedzik_hops, pedzik_lines]


func _hide_all() -> void:
	if _chair != null:
		_chair.visible = false
	_dog_mm.visible_instance_count = 0
	_dog_mmi.visible = false
	_dn = 0
	_bike_mm.visible_instance_count = 0
	_bike_mmi.visible = false
	_ped_mm.visible_instance_count = 0
	_ped_mmi.visible = false
	_sc_mm.visible_instance_count = 0
	_sc_mmi.visible = false
	_scoot_mm.visible_instance_count = 0
	_scoot_mmi.visible = false
	_sc_mm.visible_instance_count = 0
	_sc_mmi.visible = false
	_gbuf.fill(0.0)
	if walkers != null:
		walkers.take_guests(_gbuf)
	_guests_used = 0
	_dock_key = -1
	_full = true


## Keeps `list` at `want` movers of `kind` near the view: the far ones go, new ones start on a
## path SPAWN_R from the view.
func _keep(list: Array[Mover], want: int, kind: String, eye: Vector2, car2 := Vector2.INF, yaw := 0.0) -> bool:
	var changed := false
	for i in range(list.size() - 1, -1, -1):
		var m: Mover = list[i]
		if m.corn_crash != null:
			continue
		if m.p2.distance_to(eye) > NEAR_R or ((list.size() > want or m.v <= 0.0) and not _seen(m)):
			list.remove_at(i)
			changed = true
			_full = true  # the slots move: the next step writes everything
	if list.size() >= want:
		return changed
	var room := DOG_CAP if amount >= 1.0 else want
	var has_pack := false
	var road: Array = []
	if kind == "dog":
		for dog in list:
			room -= int(DOG_GROUP[dog.dog_cast])
			has_pack = has_pack or dog.dog_cast == PACK
		if room <= 0:
			return changed
		if graph != null and car2 != Vector2.INF:
			road = graph.snap(car2, 12.0, Vector2(-sin(yaw), -cos(yaw)), false, false, true, true)
	var tries := 4
	while list.size() < want and tries > 0 and (kind != "dog" or room > 0):
		tries -= 1
		var m := _spawn(kind, eye, road) if not road.is_empty() else null
		if m == null:
			m = _spawn(kind, eye)
		if m != null:
			if kind == "dog":
				# Save room for one dog per walker up to the normal population.
				var reserved := maxi(0, mini(want, DOG_BASE * 2) - list.size() - 1)
				_dress_dog(m, room - reserved, has_pack)
				_place_mover(m)
			# A path's random point can be where the car is: out of its way from the start.
			if car2 != Vector2.INF:
				_reach2 = maxf(_reach2, 10.5 * 10.5)
				_clear_mover(m, m.kd, car2, Vector2.ZERO, false)
				_trail(m, 0.0, car2)
			# Nobody appears out of nothing in front of the driver, whatever he rides.
			if _seen(m) or (kind == "dog" and _dogs_seen(m)):
				continue
			if kind == "dog":
				room -= int(DOG_GROUP[m.dog_cast])
				has_pack = has_pack or m.dog_cast == PACK
			list.append(m)
			changed = true
			_full = true
	return changed


func _seen(m: Mover) -> bool:
	if not on_screen.is_valid():
		return false
	return on_screen.call(m.p3, 1.8)


## A new mover on a footway (a dog walker, a runner) or a cycle path (a rider) SPAWN_R from `eye`.
## F (2026-11-21, the palm teaser): no bikes, couriers, scooters, runners or dog walkers through
## the Party House's entrance, terrace and courtyard (Centrum Bankowo-Finansowe, Nowy Świat 6/12):
## people sit and chill there (they rode up the terrace's drums and steps). Its outline's four corners, grown QUIET_GROW m.
const QUIET_ZONES := [[Vector2(-88.7, 273.2), Vector2(-63.1, 360.2), Vector2(-135.2, 381.4), Vector2(-161.1, 294.6)]]
const QUIET_GROW := 20.0
var _quiet: Array[PackedVector2Array] = []


## True if a path has a point in a quiet zone (no wheels there).
func _crosses_quiet(pts: PackedVector2Array) -> bool:
	if _quiet.is_empty():
		for z: Array in QUIET_ZONES:
			var poly := PackedVector2Array(z)
			var grown := Geometry2D.offset_polygon(poly, QUIET_GROW, Geometry2D.JOIN_MITER)
			_quiet.append(grown[0] if not grown.is_empty() else poly)
	for q in pts:
		for z in _quiet:
			if Geometry2D.is_point_in_polygon(q, z):
				return true
	return false


func _spawn(kind: String, eye: Vector2, road: Array = []) -> Mover:
	if kind == "kerb":
		return _spawn_kerb(eye)
	var roll := _rng.randf()
	if kind == "scoot" and roll < SCOOT_KERB and graph != null:
		return _spawn_kerb(eye, "scoot")
	var pset := "cyc" if kind == "rider" or (kind == "pedzik" and _rng.randf() >= PEDZIK_FOOT) \
			or (kind == "scoot" and roll >= SCOOT_KERB + SCOOT_FOOT) else "foot"
	var grid: Dictionary = _foot_grid if pset == "foot" else _cyc_grid
	var list: Array[PackedVector2Array] = _foot if pset == "foot" else _cyc
	var a := _rng.randf() * TAU
	var r := _rng.randf_range(SPAWN_R.x, SPAWN_R.y)
	var at := eye + Vector2.from_angle(a) * r
	var e := -1 if road.is_empty() else int(road[0])
	var road_s := 0.0 if e < 0 else float(road[2])
	var road_end := 0.0 if e < 0 else minf(graph.e_s1[e], road_s + SPAWN_R.y)
	if e >= 0:
		at = graph.point_at(e, lerpf(road_s, road_end, _rng.randf()), _rng.randf_range(-22.0, 22.0))
	var c := Vector2i(floori(at.x / CELL), floori(at.y / CELL))
	var cands: PackedInt32Array = grid.get(c, PackedInt32Array())
	if cands.is_empty():
		return null
	var i := cands[_rng.randi() % cands.size()]
	var pts := list[i]
	if _crosses_quiet(pts):
		return null
	var cum := _cum_of(pset, i)
	var length := cum[cum.size() - 1]
	if length < 8.0:
		return null
	var m := Mover.new()
	m.kind = kind
	m.kd = DOG_K if kind == "dog" else (RIDER_K if kind == "rider" else (PEDZIK_K if kind == "pedzik" else (SCOOT_K if kind == "scoot" else RUNNER_K)))
	m.pset = pset
	m.i = i
	m.s = _rng.randf_range(0.0, length)
	m.dir = 1.0 if _rng.randf() < 0.5 else -1.0
	m.p2 = pts[0]
	m.p3 = Vector3(pts[0].x, 0.0, pts[0].y)
	match kind:
		"dog":
			m.v = _rng.randf_range(0.9, 1.2)
			m.off = _rng.randf_range(-0.4, 0.4)
			m.shirt = Color(SHIRTS[_rng.randi() % SHIRTS.size()])
			m.tr = _rng.randf() * 0.99
			m.stops = _stops_of(pset, i)
			m.bark_t = -BARK_GAP
		"rider":
			m.v = _rng.randf_range(4.0, 6.0)
			if _on_blvd and _rng.randf() < BLVD_FAST:
				m.v = _rng.randf_range(BLVD_V.x, BLVD_V.y)
			m.off = _rng.randf_range(-0.3, 0.3)
			m.want_off = m.off
			m.shape = rider_kind(_rng.randf())
			m.shirt = Color(SHIRTS[_rng.randi() % SHIRTS.size()])
		"pedzik":
			m.v = _rng.randf_range(PEDZIK_V.x, PEDZIK_V.y)
			m.off = _rng.randf_range(-0.3, 0.3)
			m.want_off = m.off
		"scoot":
			m.off = _rng.randf_range(-0.3, 0.3)
			m.want_off = m.off
			_dress_scoot(m)
		"runner":
			m.v = _rng.randf_range(2.7, 3.3)
			m.off = _rng.randf_range(-0.5, 0.5)
			m.shirt = Color(KOLKA_TOPS[_rng.randi() % KOLKA_TOPS.size()] if _rng.randf() < 0.3 else SHIRTS[_rng.randi() % SHIRTS.size()])
			m.tr = _rng.randf() * 0.99
	_place_mover(m)
	if kind == "dog":
		var dist := m.p2.distance_to(eye)
		if dist < SPAWN_R.x or dist > SPAWN_R.y or _seen(m):
			return null
		if e >= 0 and m.p2.distance_to(graph.point_at(e, clampf(graph.project(e, m.p2), road_s, road_end))) > 25.0:
			return null
	_trail(m, 0.0)
	return m


func _dress_dog(m: Mover, room: int, has_pack: bool) -> void:
	m.dog_cast = dog_cast(_rng.randi_range(0, 119), room, has_pack)
	var coat := _rng.randi_range(0, COATS.size() - 1)
	m.shape = LONG if coat == JUMPER else _rng.randi_range(LONG, FLUFFY)
	m.coat = COATS[coat]
	m.dog_scale = Vector3.ONE * DOG_SCALE * _rng.randf_range(0.82, 1.18)
	if m.shape == FLUFFY:
		m.dog_scale *= FLUFFY_DOG
	if m.dog_cast == TINY:
		var big := dog_scales(true)
		m.person_scale = big[0]
		m.dog_scale = big[1]
		m.shape = FLUFFY
		m.coat = Color(TINY_COATS[_rng.randi() % TINY_COATS.size()])
		m.shirt = Color(BIG_SHIRTS[_rng.randi() % BIG_SHIRTS.size()])
	elif m.dog_cast == PULL:
		m.person_scale = Vector3(0.88, 0.95, 0.88)  # a slight grown-up, never a child
		m.shape = FLUFFY
		m.dog_scale = Vector3(1.35, 1.2, 1.5)  # a big dog, not a cow: his back at the hip
		m.v *= 1.45
		if coat == JUMPER:
			m.coat = COATS[2]


func _dogs_seen(m: Mover) -> bool:
	if not on_screen.is_valid():
		return false
	if on_screen.call(m.d3, 1.8):
		return true
	var forward := Vector3(-sin(m.yaw), 0.0, -cos(m.yaw))
	for i in range(1, int(DOG_GROUP[m.dog_cast])):
		if on_screen.call(_extra_dog_at(m, i, forward), 1.8):
			return true
	return false


## Loop couriers: a kerb rider SPAWN_R from `eye`, on the kerb edge of a lane graph road there (null
## when the cell has none he takes).
func _spawn_kerb(eye: Vector2, kind := "kerb", reach := Vector2.ZERO) -> Mover:
	var r := _rng.randf_range(8.0, 35.0) if kerb_close else _rng.randf_range(SPAWN_R.x, SPAWN_R.y)
	if reach != Vector2.ZERO:
		r = _rng.randf_range(reach.x, reach.y)
	var at := eye + Vector2.from_angle(_rng.randf() * TAU) * r
	var cands: PackedInt32Array = graph.grid.get(LaneGraph.cell_key(at), PackedInt32Array())
	if cands.is_empty():
		return null
	var e := cands[_rng.randi() % cands.size()]
	if not _kerb_edge(e):
		return null
	var m := Mover.new()
	m.kind = kind
	m.kd = SCOOT_K if kind == "scoot" else PEDZIK_K
	m.pset = "kerb"
	m.v = _rng.randf_range(PEDZIK_V.x, PEDZIK_V.y)
	if kind == "scoot":
		_dress_scoot(m)
	_kerb_path(m, e, Vector2.INF, 0.0)
	m.s = _rng.randf_range(0.0, m.length)
	_place_mover(m)
	_trail(m, 0.0)
	return m


func _kerb_edge(e: int) -> bool:
	return kerb_road(graph.e_lw[e], graph.e_class[e], graph.e_tn[e], graph.e_s1[e] - graph.e_s0[e]) \
			and not _cycle_path_beside(e)


## F, 2026-11-05: a road with a cycle path running beside it (the red one on Marszałkowska) is not a
## kerb rider's: the bikes belong on the path. True when a cycle path within CYCLE_BESIDE m of the
## the kerb rider's line runs about parallel to it at its start, middle or end (cached per edge).
func _cycle_path_beside(e: int) -> bool:
	if _beside_cache.has(e):
		return _beside_cache[e]
	var g := graph
	var found := false
	var off := g.lane_offset(e, g.e_lanes[e] - 1) + g.e_lw[e] * 0.5 - KERB_IN
	var s0 := g.e_s0[e]
	var s1 := g.e_s1[e]
	for t in [0.1, 0.5, 0.9]:
		var s := lerpf(s0, s1, t)
		var at := g.point_at(e, s, off)
		var dir := g.direction(e, s)
		if cycle_path_near(_cyc, _cyc_grid, at, dir, CYCLE_BESIDE):
			found = true
			break
	_beside_cache[e] = found
	return found


## True when a cycle path passes within `reach` m of `at` heading about the same way as `dir`
## (within ~35 degrees, either sense): a path alongside, not one that only crosses.
static func cycle_path_near(cyc: Array, grid: Dictionary, at: Vector2, dir: Vector2, reach: float) -> bool:
	var c0 := Vector2i(floori((at.x - reach) / CELL), floori((at.y - reach) / CELL))
	var c1 := Vector2i(floori((at.x + reach) / CELL), floori((at.y + reach) / CELL))
	for cx in range(c0.x, c1.x + 1):
		for cy in range(c0.y, c1.y + 1):
			for i: int in grid.get(Vector2i(cx, cy), PackedInt32Array()):
				var pts: PackedVector2Array = cyc[i]
				for j in pts.size() - 1:
					var seg := pts[j + 1] - pts[j]
					if seg.length() < 0.5:
						continue
					var q := Geometry2D.get_closest_point_to_segment(at, pts[j], pts[j + 1])
					if q.distance_to(at) <= reach and absf(seg.normalized().dot(dir)) > 0.82:
						return true
	return false


## Loop couriers: mover `m` onto edge `e`'s kerb line (its outer lane's kerb, KERB_IN in), from s0 to
## s1; from `from` (height `from_h`) first when given: the way across the junction.
func _kerb_path(m: Mover, e: int, from: Vector2, from_h: float) -> void:
	var g := graph
	var off := g.lane_offset(e, g.e_lanes[e] - 1) + g.e_lw[e] * 0.5 - KERB_IN
	var s0 := g.e_s0[e]
	var s1 := g.e_s1[e]
	var pts := PackedVector2Array()
	var h := PackedFloat32Array()
	if from != Vector2.INF:
		pts.append(from)
		h.append(from_h)
	var i := g.seek(e, s0, g.e_first[e])
	pts.append(g.point(e, s0, off, i))
	h.append(_kerb_h(e, s0))
	var last := g.e_first[e] + g.e_count[e] - 1
	for k in range(i + 1, last):
		if g.cum[k] >= s1:
			break
		if g.cum[k] > s0:
			pts.append(g.pts[k] + g.nrm[k] * off)
			h.append(_kerb_h(e, g.cum[k]))
	pts.append(g.point(e, s1, off, g.seek(e, s1, i)))
	h.append(_kerb_h(e, s1))
	var cum := PackedFloat32Array()
	var run := 0.0
	for k in pts.size():
		if k > 0:
			run += pts[k].distance_to(pts[k - 1])
		cum.append(run)
	m.ke = e
	m.i = e
	m.pts = pts
	m.cum = cum
	m.h = h
	m.k = 0
	m.length = maxf(run, 0.01)
	m.cached = true
	m.dir = 1.0
	m.caps = corner_caps(pts)
	m.next = NEXT_UNSET
	m.clear_m = 0.0


func _kerb_h(e: int, s: float) -> float:
	return graph.height(e, s) if map != null else 0.0


## Loop couriers: the road a kerb rider takes from his edge's end node (straight on or right before a left
## turn, the U-turn last), or NEXT_NONE.
func _pick_kerb(m: Mover) -> int:
	var g := graph
	var e := m.ke
	var ahead := g.direction(e, g.e_s1[e])
	var best: Array[int] = []
	var rest: Array[int] = []
	for f in g.node_out[g.e_b[e]]:
		if not _kerb_edge(f):
			continue
		if f != g.e_reverse[e] and ahead.angle_to(g.direction(f, g.e_s0[f])) > -0.6:
			best.append(f)
		else:
			rest.append(f)
	var picks := best if not best.is_empty() else rest
	if picks.is_empty():
		return NEXT_NONE
	var f: int = picks[_rng.randi() % picks.size()]
	if m.mob:
		# The Kukuryźnik Mob keeps together: each takes the way the first one took here.
		f = int(_mob_next.get(e, f))
		_mob_next[e] = f
	return f


## Loop couriers: a kerb rider past his edge's end by `over` m, onto the road he picked; none: he stops (and
## _keep drops him once nobody sees it).
func _next_kerb(m: Mover, over: float) -> void:
	var f := m.next if m.next != NEXT_UNSET else _pick_kerb(m)
	if f == NEXT_NONE:
		m.v = 0.0
		m.s = m.length
		return
	_kerb_path(m, f, m.pts[m.pts.size() - 1], m.h[m.h.size() - 1])
	m.s = clampf(over, 0.0, m.length)


# --- how a rider rides (F 2026-12-26) ---------------------------------------------------------

## The speed (m/s) for a corner of `angle` rad: INF for a bend that needs no braking.
static func corner_speed(angle: float) -> float:
	if angle < CORNER.x:
		return INF
	return clampf(remap(angle, CORNER.x, CORNER.y, CORNER_V.x, CORNER_V.y), CORNER_V.y, CORNER_V.x)


## corner_speed at each point of a path (its two ends INF: what comes there is the next way's).
static func corner_caps(pts: PackedVector2Array) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(pts.size())
	out.fill(INF)
	for k in range(1, pts.size() - 1):
		out[k] = corner_speed(absf((pts[k] - pts[k - 1]).angle_to(pts[k + 1] - pts[k])))
	return out


func _caps_of(pset: String, i: int) -> PackedFloat32Array:
	var key := i * 2 + int(pset == "cyc")
	if not _caps.has(key):
		_caps[key] = corner_caps((_foot if pset == "foot" else _cyc)[i])
	return _caps[key]


## The way on from the end rider `m` is heading for, picked while there is still room to brake: any path
## joining there that doesn't bend back on his own (TURN_MOST), and the speed for its corner.
func _pick_next(m: Mover) -> void:
	var last := m.pts.size() - 1
	if m.ke >= 0:
		m.next = _pick_kerb(m)
		m.next_v = UTURN_V
		if m.next != NEXT_NONE:
			var g := graph
			var e := m.next
			var to := g.point_at(e, g.e_s0[e], g.lane_offset(e, g.e_lanes[e] - 1) + g.e_lw[e] * 0.5 - KERB_IN)
			var way := to - m.pts[last]
			if way.length() < 0.5:
				way = g.direction(e, g.e_s0[e])
			m.next_v = corner_speed(absf((m.pts[last] - m.pts[last - 1]).angle_to(way)))
		return
	var end := last if m.dir > 0.0 else 0
	var q := m.pts[end]
	var heading := q - m.pts[last - 1 if end == last else 1]
	var list: Array[PackedVector2Array] = _foot if m.pset == "foot" else _cyc
	var ends: Dictionary = _foot_ends if m.pset == "foot" else _cyc_ends
	var codes := PackedInt32Array()
	var turns := PackedFloat32Array()
	for code: int in ends.get(Vector2i(roundi(q.x), roundi(q.y)), PackedInt32Array()):
		if code / 2 == m.i:
			continue
		var o := list[code / 2]
		var way := o[1] - o[0] if code % 2 == 0 else o[o.size() - 2] - o[o.size() - 1]
		var angle := absf(heading.angle_to(way))
		if angle <= TURN_MOST:
			codes.append(code)
			turns.append(angle)
	m.next = NEXT_NONE
	m.next_v = UTURN_V
	if not codes.is_empty():
		var k := _rng.randi() % codes.size()
		m.next = codes[k]
		m.next_v = corner_speed(turns[k])


## Rider `m`'s speed after `dt` s: towards the one he likes, but slow enough to brake for every corner within
## RIDE_LOOK m and for his path's end.
func _pace(m: Mover, dt: float) -> void:
	if m.go < 0.0:
		m.go = m.v
	if m.v <= 0.0:
		m.go = 0.0
		return
	m.clear_m -= m.go * dt
	if m.clear_m > 0.0 and m.turn <= 0.0 and m.next == NEXT_UNSET:
		m.go = minf(m.go + RIDE_ACC * dt, m.v) if m.go < m.v else maxf(m.go - RIDE_BRAKE * 1.5 * dt, m.v)
		return
	if not m.cached:
		_place_mover(m)
	if m.caps.size() != m.pts.size():
		m.caps = _caps_of(m.pset, m.i)
	var most := m.v
	if m.turn > 0.0:
		most = minf(most, UTURN_V)
	else:
		var up := m.dir > 0.0
		var k := m.k + 1 if up else m.k
		var last := m.pts.size() - 1
		while true:
			var far := maxf((m.cum[k] - m.s) * m.dir, 0.0)
			if far > RIDE_LOOK:
				# Nothing to brake for in sight: he looks again when the next thing could matter.
				if most >= m.v:
					m.clear_m = far - m.v * m.v / (2.0 * RIDE_BRAKE) - 1.0
				break
			var cap := m.caps[k]
			var end := k == last if up else k == 0
			if end:
				if m.next == NEXT_UNSET:
					_pick_next(m)
				cap = m.next_v
			if cap < most:
				most = minf(most, sqrt(cap * cap + 2.0 * RIDE_BRAKE * far))
			if end:
				break
			k += 1 if up else -1
	# He brakes a little harder than planned when a step was long, never past what the corner needs.
	m.go = minf(m.go + RIDE_ACC * dt, most) if m.go < most else maxf(m.go - RIDE_BRAKE * 1.5 * dt, most)


## Rider `m` round his half circle at a path's end by `dist` m; round, he is on his way back beside the line
## he came on and drifts over to his own.
func _turn_step(m: Mover, dist: float) -> void:
	m.turn = maxf(m.turn - dist / UTURN_R, 0.0)
	m.p2 = m.turn_at + m.turn_arm.rotated(m.turn - PI)
	m.p3 = Vector3(m.p2.x, m.p3.y, m.p2.y)
	if m.turn <= 0.0:
		m.dir = -m.dir
		m.off = 2.0 * UTURN_R - m.off
		m.next = NEXT_UNSET
		m.clear_m = 0.0
		_place_mover(m)


## The bike after rider `m`'s point on the path: on its bar's end, its nose at the point (put there when
## it is new). Clear of the car at `car2` like the point is.
func _trail(m: Mover, dt: float, car2 := Vector2.INF, ahead := Vector2.ZERO) -> void:
	var to := m.p2 - m.b2
	var d := to.length()
	if not m.trailed or d > 8.0:
		var fwd := m.udir * m.dir
		m.trailed = true
		m.b2 = m.p2 - fwd * TRAIL
		m.byaw = atan2(-fwd.x, -fwd.y)
	else:
		if d > TRAIL:
			m.b2 += (to / d) * minf(d - TRAIL, (m.pace() + TRAIL_GAIN) * dt)
		if d > 0.3:
			m.byaw = rotate_toward(m.byaw, atan2(-to.x, -to.y), TRAIL_TURN * dt)
	if car2 != Vector2.INF:
		m.b2 = clear_of_car(m.b2, car2, ahead, _car_long)
	m.b3 = Vector3(m.b2.x, m.p3.y, m.b2.y)


## The path's running lengths (cached).
func _cum_of(pset: String, i: int) -> PackedFloat32Array:
	var key := i * 2 + int(pset == "cyc")
	if _cum.has(key):
		return _cum[key]
	var pts: PackedVector2Array = (_foot if pset == "foot" else _cyc)[i]
	var cum := PackedFloat32Array()
	var run := 0.0
	for k in pts.size():
		if k > 0:
			run += pts[k].distance_to(pts[k - 1])
		cum.append(run)
	_cum[key] = cum
	return cum


## The ground (or deck) under each corner of a path (cached).
func _heights_of(pset: String, i: int) -> PackedFloat32Array:
	var key := i * 2 + int(pset == "cyc")
	if _heights.has(key):
		return _heights[key]
	var pts: PackedVector2Array = (_foot if pset == "foot" else _cyc)[i]
	var dk := _foot_dk[i] if pset == "foot" else _cyc_dk[i]
	var h := PackedFloat32Array()
	for q in pts:
		var y: float = map.deck_height(dk, q.x, q.y) if map != null else 0.0
		h.append(y)
	_heights[key] = h
	return h


## A path's tree stops (cached, as _cum_of: a dog walker takes the same paths again).
func _stops_of(pset: String, i: int) -> PackedFloat32Array:
	var key := i * 2 + int(pset == "cyc")
	if _stops.has(key):
		return _stops[key]
	var st := _tree_stops((_foot if pset == "foot" else _cyc)[i], _cum_of(pset, i))
	_stops[key] = st
	return st


## The distances along a footway where a tree stands within TREE_NEAR m of it.
func _tree_stops(pts: PackedVector2Array, cum: PackedFloat32Array) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	var s := 1.0
	var length := cum[cum.size() - 1]
	var last := -10.0
	var k := 0
	while s < length - 1.0:
		# _point(pts, cum, s, 0.0), its segment search carried on from the last sample.
		while k < cum.size() - 2 and cum[k + 1] < s:
			k += 1
		var seg := maxf(cum[k + 1] - cum[k], 0.001)
		var q := pts[k].lerp(pts[k + 1], clampf((s - cum[k]) / seg, 0.0, 1.0))
		var c := Vector2i(floori(q.x / TREE_CELL), floori(q.y / TREE_CELL))
		for tr: Vector2 in _tree_grid.get(c, PackedVector2Array()):
			if tr.distance_to(q) < TREE_NEAR and s - last > 12.0:
				out.append(s)
				last = s
				break
		s += 2.0
	return out


static func _point(pts: PackedVector2Array, cum: PackedFloat32Array, s: float, off: float) -> Vector2:
	var k := 0
	while k < cum.size() - 2 and cum[k + 1] < s:
		k += 1
	var seg := maxf(cum[k + 1] - cum[k], 0.001)
	var f := clampf((s - cum[k]) / seg, 0.0, 1.0)
	var dir := (pts[k + 1] - pts[k]) / seg
	return pts[k].lerp(pts[k + 1], f) + Vector2(-dir.y, dir.x) * off


## Where mover `m` is: its point (p2, p3 with the height), its heading; a dog's dog (d2, d3).
func _place_mover(m: Mover) -> void:
	# The path's points, lengths and heights ride on the mover (read again when it changes path)
	# and the segment search starts from the last one: no lookups in the 15 Hz step.
	if not m.cached:
		m.pts = (_foot if m.pset == "foot" else _cyc)[m.i]
		m.cum = _cum_of(m.pset, m.i)
		m.h = _heights_of(m.pset, m.i)
		m.k = 0
		m.length = m.cum[m.cum.size() - 1]
		m.cached = true
	var pts := m.pts
	var cum := m.cum
	var h := m.h
	var s := m.s
	var last := cum.size() - 2
	var k := mini(m.k, last)
	while k > 0 and cum[k] > s:
		k -= 1
	while k < last and cum[k + 1] < s:
		k += 1
	m.k = k
	var seg := maxf(cum[k + 1] - cum[k], 0.001)
	var f := clampf((s - cum[k]) / seg, 0.0, 1.0)
	m.ca = cum[k]
	m.cb = cum[k + 1]
	m.udir = (pts[k + 1] - pts[k]) / seg
	m.dy = (h[k + 1] - h[k]) / seg
	m.fast = seg > 0.01 and s >= m.ca and s <= m.cb and (m.kd != DOG_K or m.wait <= 0.0)
	var dir := m.udir * m.dir
	var side := Vector2(-dir.y, dir.x)
	var p := pts[k].lerp(pts[k + 1], f) + side * m.off + m.shove
	var y := lerpf(h[k], h[k + 1], f)
	m.p2 = p
	m.p3 = Vector3(p.x, y, p.y)
	m.yaw = atan2(-dir.x, -dir.y)
	if m.kd == DOG_K:
		var lead := (2.45 if m.dog_cast == PULL else LEAD) if m.wait <= 0.0 else 1.0
		var dp := p + dir * lead + side * 0.35 + m.dshove
		m.d2 = dp
		m.d3 = Vector3(dp.x, y, dp.y)


## Moves `m` along its path `dt` s: a dog waits at its trees; at a path's end the mover takes a
## path that joins there (a rider, a runner, a walker), or turns back.
func _advance(m: Mover, dt: float) -> void:
	if m.kd == DOG_K:
		if m.wait > 0.0:
			m.wait -= dt
			return
		var s0 := m.s
		var s1 := s0 + m.v * dt * m.dir
		# A tree stop strictly between s0 and s1 (the stops ascend): a binary search.
		var lo := minf(s0, s1)
		var j := m.stops.bsearch(lo, false)
		if j < m.stops.size() and m.stops[j] > lo and m.stops[j] < maxf(s0, s1):
			m.wait = _rng.randf_range(TREE_WAIT.x, TREE_WAIT.y)
	var rides := m.kd == RIDER_K or m.kd == PEDZIK_K or m.kd == SCOOT_K
	var v := m.pace() if rides else m.v
	if m.ke >= 0:
		var ks := m.s + v * dt
		if ks > m.length:
			_next_kerb(m, ks - m.length)
		else:
			m.s = ks
		return
	var cum := m.cum if m.cached else _cum_of(m.pset, m.i)
	var length := cum[cum.size() - 1]
	var s := m.s + v * dt * m.dir
	if rides and (s < 0.0 or s > length):
		if m.next == NEXT_UNSET:
			_pick_next(m)
		if m.next == NEXT_NONE:
			# Round on the spot he has room for, to his left.
			s = clampf(s, 0.0, length)
			m.s = s
			_place_mover(m)
			var fwd := m.udir * m.dir
			m.turn = PI
			m.turn_arm = Vector2(-fwd.y, fwd.x) * UTURN_R
			m.turn_at = m.p2 - m.turn_arm
			return
		var over := maxf(-s, s - length)
		var code := m.next
		m.next = NEXT_UNSET
		m.clear_m = 0.0
		m.i = code / 2
		m.cached = false
		m.caps = _caps_of(m.pset, m.i)
		var c := _cum_of(m.pset, m.i)
		var end := c[c.size() - 1]
		m.dir = 1.0 if code % 2 == 0 else -1.0
		s = minf(over, end) if code % 2 == 0 else maxf(end - over, 0.0)
	elif s < 0.0 or s > length:
		var end := 0 if s < 0.0 else 1
		var pts: PackedVector2Array = (_foot if m.pset == "foot" else _cyc)[m.i]
		var q := pts[0] if end == 0 else pts[pts.size() - 1]
		var ends: Dictionary = _foot_ends if m.pset == "foot" else _cyc_ends
		var joins: Array = []
		for code: int in ends.get(Vector2i(roundi(q.x), roundi(q.y)), PackedInt32Array()):
			if code / 2 != m.i:
				joins.append(code)
		if joins.is_empty():
			m.dir = -m.dir
			s = clampf(s, 0.0, length)
		else:
			var code: int = joins[_rng.randi() % joins.size()]
			m.i = code / 2
			m.cached = false
			var c2 := _cum_of(m.pset, m.i)
			if code % 2 == 0:
				s = 0.0
				m.dir = 1.0
			else:
				s = c2[c2.size() - 1]
				m.dir = -1.0
			if m.kd == DOG_K:
				m.stops = _stops_of(m.pset, m.i)
	m.s = s



func _publish_walkers() -> void:
	if _walker_index != null:
		_walker_index.clear(WalkerIndex.Layer.CITY_LIFE)
		if _walker_index.wanted:
			_index_walkers(_dogs)
			_index_walkers(_runners)


func _index_walkers(people: Array[Mover]) -> void:
	for m in people:
		var move := m.udir * m.dir * m.v if m.wait <= 0.0 else Vector2.ZERO
		_walker_index.add(WalkerIndex.Layer.CITY_LIFE, m.p3, Vector3(move.x, 0.0, move.y))


## Cycle-path riders and kerb couriers supply their live pose to Traffic's body sweep.
func _publish_riders() -> void:
	if not is_instance_valid(view) or view is not Traffic:
		return
	var count := _riders.size() + _pedziks.size() + _kerbers.size()
	_bike_slots = _trim_slots(_bike_slots, count)
	var i := 0
	for riders: Array[Mover] in [_riders, _pedziks, _kerbers]:
		for m in riders:
			var move := m.udir * m.dir * m.pace() if m.wait <= 0.0 and m.stun <= 0.0 else Vector2.ZERO
			var velocity := Vector3(move.x, 0.0, move.y)
			# Allow room for the longer cargo bike and the rider's elbows.
			var size := Vector2(2.4, 0.8)
			if i == _bike_slots.size():
				_bike_slots.append(view.add_near_occupant(m.p3, velocity, m.yaw, size))
			else:
				view.update_near_occupant(_bike_slots[i], m.p3, velocity, m.yaw, size)
			i += 1


func _trim_slots(slots: PackedInt32Array, count: int) -> PackedInt32Array:
	if slots.size() <= count:
		return slots
	if is_instance_valid(view) and view is Traffic:
		for i in range(count, slots.size()):
			view.remove_near_occupant(slots[i])
	slots.resize(count)
	return slots


## The movers' step (15 Hz near the view): each mover along its path and out of the car's way,
## then the dogs', the bikes' and the guests' instances. Within FAR_CAR of the car a mover steps
## every time; else walkers and runners (1-3 m/s: 7-40 cm a step) and far riders every other
## step, and a mover off screen (as the last tick saw it) every OFF_EVERY-th, the time saved up.
func _move(dt: float) -> void:
	var veh: Array = vehicle.call() if vehicle.is_valid() else [Vector3.INF, 0.0, false, 0.0, 0.0]
	var vp: Vector3 = veh[0]
	var car2 := Vector2(vp.x, vp.z) if vp != Vector3.INF and not bool(veh[2]) else Vector2.INF
	# Where the car will be by the next step (and a little more): the movers keep clear of that too.
	var ahead := Vector2.ZERO
	_car_v = Vector2.ZERO
	if veh.size() > 5 and veh[5] is Vector3:
		var v: Vector3 = veh[5]
		ahead = Vector2(v.x, v.z) * MOVE_TICK * 2.0
		_car_v = Vector2(v.x, v.z)
	_car_kmh = float(veh[1]) if veh.size() > 1 else 0.0
	_car_level = (veh[0] as Vector3).y
	_car_long = Vector2.ZERO
	if veh.size() > 3:
		var car_yaw := float(veh[3])
		_car_way = Vector2(-sin(car_yaw), -cos(car_yaw))
		if _car_half.y > CAR_HALF.y:
			_car_long = _car_way * (_car_half.y - CAR_HALF.y)
	_step_t = dt
	var eye3: Vector3 = focus.call() if focus.is_valid() else Vector3.ZERO
	var eye := Vector2(eye3.x, eye3.z)
	_move_n += 1
	# Everything is written after the steps when the lists or what is shown changed (the tick
	# says); else each step writes its mover's instances into the slots it already has.
	var full := _full or _shown_now != _shown
	var corn_full := full or _corn_crashes > 0
	# Clearing matters within CLEAR of the car's way ahead (for a dog its lead and shove more);
	# the met counts within 10 m.
	var reach := maxf(2.0 * CLEAR + ahead.length() + LEAD + 1.0 + _car_long.length(), 10.5)
	_reach2 = reach * reach
	_step_dogs(dt, eye, car2, ahead, full)
	_step_list(_riders, RIDER_K, dt, eye, car2, ahead, full)
	_step_list(_runners, RUNNER_K, dt, eye, car2, ahead, full)
	_publish_walkers()
	_step_list(_pedziks, PEDZIK_K, dt, eye, car2, ahead, full)
	_step_list(_kerbers, PEDZIK_K, dt, eye, car2, ahead, full, _pedziks.size())
	_publish_riders()
	_step_list(_scoots, SCOOT_K, dt, eye, car2, ahead, corn_full)
	_find_gang_cars()
	_look_for_works()
	_step_list(_mob, SCOOT_K, dt, eye, car2, ahead, corn_full, _scoots.size())
	_publish_gang()
	# Loop jobs-2: the chair goes where the man is.
	if _shown_now & ARM_BIT and _arm_on and _chair != null:
		var pose := armchair_pose()
		_chair.global_position = pose[0]
		_chair.rotation.y = pose[1]
		_chair.visible = true
	if full:
		_write_all(eye, car2)
		return
	if corn_full or _corn_crashes > 0:
		_write_scoots()
	_write_moved(car2)


## The dog walkers' step: along the path (waits at the trees), out of the car's way, the dog's
## and the walker's instances into their slots.
func _step_dogs(dt: float, eye: Vector2, car2: Vector2, ahead: Vector2, full: bool) -> void:
	var moved := false
	var has_car := car2 != Vector2.INF
	var car_r2 := FAR_CAR * FAR_CAR
	for idx in _dogs.size():
		var m: Mover = _dogs[idx]
		# _due inline (walkers: every other step on screen).
		var p0 := m.p2
		if not (has_car and (p0.distance_squared_to(car2) <= car_r2 or m.d2.distance_squared_to(car2) <= car_r2)):
			if (_move_n + idx) % (2 if m.vis else OFF_EVERY) != 0:
				m.acc += dt
				continue
		var mdt := dt + m.acc
		m.acc = 0.0
		var s0 := m.s
		var dir0 := m.dir
		var wait0 := m.wait
		# Near the car (the walker or the dog) the shoves hold (the clearing below keeps them);
		# away from it they fade.
		var near := has_car and (p0.distance_squared_to(car2) < _reach2 or m.d2.distance_squared_to(car2) < _reach2)
		# Walking inside its path and past no tree stop: just along it (_advance for the rest).
		var s1 := s0 + m.v * mdt * dir0
		var stops := m.stops
		var j := stops.bsearch(minf(s0, s1), false)
		if wait0 <= 0.0 and m.cached and s1 >= 0.0 and s1 <= m.length and not (j < stops.size() and stops[j] > minf(s0, s1) and stops[j] < maxf(s0, s1)):
			m.s = s1
		else:
			_advance(m, mdt)
		var fade := not near and (m.shove != Vector2.ZERO or m.dshove != Vector2.ZERO)
		if wait0 > 0.0 and m.wait > 0.0 and not fade and not near:
			continue  # at its tree, nothing moved: its instances stand as written
		if fade:
			var decay := exp(-mdt * 0.8)
			m.shove *= decay
			m.dshove *= decay
			_place_mover(m)
		elif m.fast and m.cached and m.dir == dir0 and m.s >= m.ca and m.s <= m.cb and wait0 <= 0.0 and m.wait <= 0.0:
			# Still on the same segment: slide along it (what _place_mover would give).
			var ds := m.s - s0
			var dv := m.udir * ds
			var p := m.p2 + dv
			m.p2 = p
			var y := m.p3.y + m.dy * ds
			m.p3 = Vector3(p.x, y, p.y)
			var dp := m.d2 + dv
			m.d2 = dp
			m.d3 = Vector3(dp.x, y, dp.y)
		else:
			_place_mover(m)
		if near:
			_clear_mover(m, DOG_K, car2, ahead)
		if not full:
			_write_dog_group(m, car2, ahead)
			put(_gbuf, idx, m.p3, m.yaw, m.person_scale, m.shirt, m.tr)
			moved = true
	if moved:
		_dogs_moved = true
		_gdirty = true


## The riders' or the runners' step: along the path (the next path at its end), out of the car's
## way, the instance into its slot (a rider's bike, a runner's guest).
## Loop couriers: `base` is a Pędzik list's first slot in the Pedzik MultiMesh (the kerb riders' come
## after the path riders'); a Pędzik rider dodges the car's path (_dodge_step) and may be in a hop.
func _step_list(list: Array[Mover], kd: int, dt: float, eye: Vector2, car2: Vector2, ahead: Vector2, full: bool, base := 0) -> void:
	var scoot := kd == SCOOT_K
	var rider := kd == RIDER_K or kd == PEDZIK_K or scoot
	# A Pędzik and a Kukuryźnik dodge the car's path the same way.
	var ped := kd == PEDZIK_K or scoot
	var slot0 := base if ped else (_dock_n if rider else _dogs.size())
	var moved := false
	var has_car := car2 != Vector2.INF
	var car_r2 := FAR_CAR * FAR_CAR
	# Loop couriers: the car's path matters to a Pędzik within this (his and its way in DODGE_T s).
	var dodge_r := PEDZIK_MISS + (_car_v.length() + (SCOOT_TOP if scoot else PEDZIK_V.y)) * DODGE_T
	var dodge_r2 := dodge_r * dodge_r
	var stop_r2 := pow(6.0 + _car_long.length(), 2.0)
	for idx in list.size():
		var m: Mover = list[idx]
		if m.corn_crash != null:
			if _corn_hit(m.corn_crash, car2, has_car):
				_corn_launch(m, car2, _car_kmh, false)
			else:
				_corn_step(m, dt, car2, ahead)
			continue
		if m.gang_ride != null:
			if _scoot_hit(m, car2, has_car):
				_corn_launch(m, car2, _car_kmh, false)
			elif _gang_ride_step(m, dt, car2):
				_corn_launch(m, m.gang_ride.bowl_from, m.gang_ride.bowl_kmh, true)
			elif not full:
				_sc_box = _sc_box.expand(_put_rider(_sc_buf, slot0 + idx, m, true))
				moved = true
			continue
		# _due inline.
		var p0 := m.p2
		if not (has_car and p0.distance_squared_to(car2) <= car_r2):
			var every := OFF_EVERY
			if m.vis:
				# A rider in sight steps every time (rider_glide.gd draws him on in between).
				every = 1 if rider else 2
			if every > 1 and (_move_n + idx) % every != 0:
				m.acc += dt
				continue
		var mdt := dt + m.acc
		m.acc = 0.0
		if ped and m.bump <= 0.0 and m.stun <= 0.0 and has_car and t - m.bump_t > (GANG_AGAIN if scoot and _gangs_on else BUMP_AGAIN) \
				and p0.distance_squared_to(car2) < _reach2 and bumped(m.p2 - car2, _car_v, _car_kmh, _car_half):
			if not scoot or not _gangs_on:
				_bump(m, car2)
			elif absf(m.p3.y - _car_level) <= Pedestrians.DIVE_LEVEL:
				_corn_launch(m, car2, _car_kmh, false)
				continue
		if ped and m.bump > 0.0:
			_bump_step(m, mdt, kd, car2, ahead, has_car)
			if not full and slot0 + idx < (KUK_CAP if scoot else PEDZIK_CAP):
				_put_rider(_sc_buf if scoot else _ped_buf, slot0 + idx, m, scoot)
				if scoot:
					_sc_box = _sc_box.expand(m.b3)
				else:
					_ped_box = _ped_box.expand(m.b3)
				moved = true
			continue
		if scoot and m.stun > 0.0:
			# A Kukuryźnik on the ground or on the phone: still, until the time is up or the car
			# comes close (then he is up and off).
			_step_scoot_stop(m, mdt, has_car and p0.distance_squared_to(car2) < stop_r2)
			continue
		if rider:
			_pace(m, mdt)
		var s0 := m.s
		var s1 := s0 + (m.go if rider else m.v) * mdt * m.dir
		var near := has_car and p0.distance_squared_to(car2) < _reach2
		var fade := not near and m.shove != Vector2.ZERO
		# Loop couriers: a Pędzik's dodge (his side offset steering to its target, the hop's clock).
		var steer := false
		if ped:
			# A Kukuryźnik overtaking the car means to pass it close: no dodge (the clearing below
			# still keeps him off it).
			if has_car and p0.distance_squared_to(car2) < dodge_r2 and not (scoot and m.boost > 0.0):
				_dodge_step(m, car2)
			elif m.dodge != DODGE_NONE:
				m.dodge = DODGE_NONE
				if m.ke >= 0:
					m.want_off = 0.0
			if m.hop > 0.0:
				m.hop = maxf(0.0, m.hop - mdt)
		if rider and m.off != m.want_off and m.turn <= 0.0:
			m.off = move_toward(m.off, m.want_off, SWERVE_RATE * mdt)
			steer = true
		if m.turn > 0.0:
			_turn_step(m, m.go * mdt)
		elif m.fast and s1 >= m.ca and s1 <= m.cb and not fade and not steer:
			# Still on the same segment: slide along it (what _place_mover would give).
			m.s = s1
			var ds := s1 - s0
			var p := m.p2 + m.udir * ds
			m.p2 = p
			m.p3 = Vector3(p.x, m.p3.y + m.dy * ds, p.y)
		else:
			if m.cached and s1 >= 0.0 and s1 <= m.length:
				m.s = s1
			else:
				_advance(m, mdt)
			if fade:
				m.shove *= exp(-mdt * 0.8)
			_place_mover(m)
		if near:
			_clear_mover(m, kd, car2, ahead)
		if rider:
			_trail(m, mdt, car2 if near else Vector2.INF, ahead)
		if not full:
			if scoot:
				if slot0 + idx < KUK_CAP:
					_sc_box = _sc_box.expand(_put_rider(_sc_buf, slot0 + idx, m, true))
			elif ped:
				if slot0 + idx < PEDZIK_CAP:
					_ped_box = _ped_box.expand(_put_rider(_ped_buf, slot0 + idx, m, false))
			elif rider:
				put(_bike_buf, slot0 + idx, m.b3, m.byaw, Vector3.ONE, m.shirt, _bike_alpha(m))
				_bbox = _bbox.expand(m.b3)
			else:
				put(_gbuf, slot0 + idx, m.p3, m.yaw, Vector3.ONE, m.shirt, m.tr)
			moved = true
	if moved:
		if scoot:
			_sc_moved = true
		elif ped:
			_peds_moved = true
		elif rider:
			_bikes_moved = true
		else:
			_gdirty = true


## Loop couriers: a Pędzik rider near the car: his closest approach to it over DODGE_T s; within
## PEDZIK_MISS he swerves (a kerb rider SWERVE_OUT past the kerb onto the footway; a path rider is on
## it already and steps aside with the shove) or, with no room there, hops; a near miss may say a line.
## The car clear for CALM_T s: back to his line. _clear_mover stays the backstop (CLEAR of the car).
func _dodge_step(m: Mover, car2: Vector2) -> void:
	var gap := closest_approach(m.p2, m.udir * m.dir * m.pace(), car2, _car_v, DODGE_T)
	if gap > PEDZIK_MISS:
		if m.dodge != DODGE_NONE:
			m.calm += MOVE_TICK
			if m.calm >= CALM_T:
				m.dodge = DODGE_NONE
				if m.ke >= 0:
					m.want_off = 0.0
		return
	m.calm = 0.0
	if m.dodge != DODGE_NONE:
		return
	var d := dodge(gap, _room(m))
	m.dodge = d
	_note_person(m)
	var sc := m.kd == SCOOT_K
	if sc:
		scoot_dodges += 1
	if d == DODGE_SWERVE:
		if not sc:
			pedzik_swerves += 1
		if m.ke >= 0:
			m.want_off = KERB_IN + SWERVE_OUT
	else:
		if not sc:
			pedzik_hops += 1
		m.hop = HOP_T
	if pedzik_log:
		print("pedzik: a %s %s at %.0f, %.0f (the car's path %.1f m off, %.0f km/h)" % ["kerb rider" if m.ke >= 0 else "rider",
				"swerves" if d == DODGE_SWERVE else "hops", m.p2.x, m.p2.y, gap, _car_kmh])
	if sc:
		_scoot_exposure(m, &"scooter_dodge", CALM_T, true)
		if says_near_miss(t, _pedzik_t, _car_kmh):
			_pedzik_t = t
			_scoot_say(m, "near_miss", true)
		return
	_near_miss(m)


## Loop couriers: room for a kerb rider's swerve: the footway SWERVE_OUT past the kerb is open (no
## roof, no other road), and he is not on a bridge (its railing). A path rider always has it.
func _room(m: Mover) -> bool:
	if m.ke < 0 or graph == null:
		return true
	if graph.e_bridge[m.ke] == 1:
		return false
	var dir := m.udir * m.dir
	var q := m.p2 + Vector2(-dir.y, dir.x) * (KERB_IN + SWERVE_OUT - m.off)
	if map != null and map.roof_height(q.x, q.y) - map.ground_height(q.x, q.y) > 1.0:
		return false
	return graph.snap(q, 1.2).is_empty()


## Loop couriers: a near miss (a dodge with the car at 10 km/h or more) says a `pedzik` line, once
## per PEDZIK_GAP s.
func _near_miss(m: Mover) -> void:
	if not says_near_miss(t, _pedzik_t, _car_kmh):
		return
	_pedzik_t = t
	pedzik_lines += 1
	if dialogue != null:
		dialogue.say_reaction(func() -> Vector3: return m.p3 + Vector3(0, 2.2, 0), "Pędzik", "pedzik", "", 4.0, Color("#c23a7e"), 2.2, false, "near_miss")
	if life_log or pedzik_log:
		print("pedzik: a near miss at %.0f, %.0f: the line" % [m.p2.x, m.p2.y])


## Out of the car's way (only near it: CLEAR of its way ahead, for a dog its lead and shove more),
## and the met counts (within 10 m). A shove moves the walker and its dog by as much (what
## _place_mover gives: both carry it linearly), so no placing again.
func _clear_mover(m: Mover, kd: int, car2: Vector2, ahead: Vector2, count := true) -> void:
	var p := m.p2
	var pd2 := p.distance_squared_to(car2)
	var displaced := false
	if pd2 < _reach2 or (kd == DOG_K and m.d2.distance_squared_to(car2) < _reach2):
		# The walker's shove moves the dog too: twice round settles both.
		for k in 3:
			var q := m.p2
			var cleared := clear_of_car(q, car2, ahead, _car_long)
			var moved := cleared != q
			if moved:
				displaced = true
				var dq := cleared - q
				m.shove += dq
				m.p2 = cleared
				m.p3 += Vector3(dq.x, 0.0, dq.y)
				if kd == DOG_K:
					m.d2 += dq
					m.d3 += Vector3(dq.x, 0.0, dq.y)
			if kd == DOG_K:
				var dp := m.d2
				var dc := clear_of_car(dp, car2, ahead, _car_long)
				if dc != dp:
					var dd := dc - dp
					m.dshove += dd
					m.d2 = dc
					m.d3 += Vector3(dd.x, 0.0, dd.y)
					moved = true
			if not moved:
				break
	if displaced:
		_note_person(m)
	if count and not m.near and pd2 < 100.0:
		m.near = true
		if kd == DOG_K:
			met_dogs += 1
		elif kd == RIDER_K:
			met_riders += 1
		elif kd == PEDZIK_K:
			met_pedzik += 1
		elif kd == SCOOT_K:
			met_scoots += 1
			_seen_sc = true


## What is shown besides the movers (the tick's, as bits): the Hyrax cordon, the influencer, the
## ball (its hours, near), Kolka, the docks in view. A change writes everything.
func _shown_bits(eye: Vector2) -> int:
	var hyrax := hyrax_on(_hour, _weekday) and not _hyrax.is_empty() and eye.distance_to(_hyrax["at"]) < NEAR_R + 100.0
	var infl := in_hours([INFLUENCER_HOURS], _hour) and not _infl.is_empty() and eye.distance_to(_infl["at"]) < NEAR_R
	var aport := not _aport.is_empty() and in_hours([APORT_HOURS], _hour) and str(_aport["mem"]["state"]) != "home"
	var aport_near := aport and eye.distance_to(Vector2(_aport["dog"].x, _aport["dog"].z)) < NEAR_R + 100.0
	var docks_in := 0
	for di in _docks.size():
		if eye.distance_to(_docks[di]["at"]) <= NEAR_R:
			docks_in |= 1 << di
	var kolka_on := _kolka_state != ""
	# Loop jobs-2: the armchair man out and near.
	var arm := 0
	if _arm_on:
		var ap: Vector3 = armchair_pose()[0]
		arm = ARM_BIT if eye.distance_to(Vector2(ap.x, ap.z)) < NEAR_R else 0
	var blvd := 0
	if _blvd_near(eye):
		blvd = BLVD_BIT | _blvd_sig() << BLVD_SIG_SHIFT
	return int(hyrax) | int(infl) << 1 | int(aport) << 2 | int(aport_near) << 3 | int(kolka_on) << 4 | docks_in << 5 | arm | blvd


## After the steps that wrote their own slots: the sends, Kolka's half, the Hyrax loop, a carried
## ball, the guests handed over.
func _write_moved(car2: Vector2) -> void:
	if _ball_slot >= 0 and str(_aport["mem"]["state"]) == "carried":
		var veh: Array = vehicle.call() if vehicle.is_valid() else [Vector3.INF]
		if veh[0] != Vector3.INF:
			var ball := (veh[0] as Vector3) + Vector3(0, -1.2, 0)
			put(_dog_buf, _ball_slot, ball, 0.0, Vector3(0.6, 0.6, 0.45), Color("#e8f23a"), SQUAT)
			_dbox = _dbox.expand(ball)
			_dogs_moved = true
	if _dogs_moved:
		_dogs_moved = false
		InstanceBuffers.send(_dog_mm.get_rid(), _dog_buf)
		_dog_mm.custom_aabb = _dog_aabb()
	if _bikes_moved:
		_bikes_moved = false
		_glide(_bike_mm, _bike_buf)
		_bike_mm.custom_aabb = _bbox.grow(1.5).expand(_bbox.end + Vector3(0, 2.0, 0))
	if _peds_moved:
		_peds_moved = false
		_glide(_ped_mm, _ped_buf)
		_ped_mm.custom_aabb = _ped_box.grow(1.5).expand(_ped_box.end + Vector3(0, 2.2, 0))
	if _sc_moved:
		_sc_moved = false
		_glide(_sc_mm, _sc_buf)
		_sc_mm.custom_aabb = _sc_box.grow(1.5).expand(_sc_box.end + Vector3(0, 2.4, 0))
	if _kolka_slot >= 0:
		_kolka_step(car2)
	if _arm_slot >= 0:
		var pose := armchair_pose()
		put(_gbuf, _arm_slot, pose[0], pose[1], Vector3.ONE, ARM_SHIRT, 0.3)
		_gdirty = true
	if _hyrax_slot >= 0 and _shown & 1:
		_g_n = 0
		_hyrax_loop()
		for i in _g_n:
			put(_gbuf, _hyrax_slot + i, _g_pos[i], _g_yaw[i], Vector3.ONE, _g_shirt[i], _g_tr[i])
		_gdirty = true
	if _shown & BLVD_BIT:
		_blvd_step()
	elif _skate_on or _rink_on or _scoot_mmi.visible:
		_write_scooters()
	if _gdirty and walkers != null:
		walkers.take_guests(_gbuf)
	_gdirty = false


## Writes every instance: the dogs, the barriers and the ball; the dock's bikes and the riders;
## the guests; and where each sits, for the steps until the next change.
func _write_all(eye: Vector2, car2: Vector2) -> void:
	_full = false
	full_writes += 1
	_dogs_moved = false
	_bikes_moved = false
	_shown = _shown_now
	var hyrax := _shown & 1 != 0
	var infl := _shown & 2 != 0
	var aport_near := _shown & 8 != 0
	var docks_in := (_shown & (BLVD_BIT - 1)) >> 5
	_dn = 0
	_dbox = AABB()
	_ball_slot = -1
	_blvd_dog = -1
	for d in _dogs:
		d.dog_slot = _dn
		_dn = _write_dog_group(d, car2, Vector2.ZERO)
	if _shown & BLVD_BIT:
		var bd := _blvd_pose()["dog"] as Array
		if not bd.is_empty():
			var bp := bd[0] as Vector2
			if _dn < DOG_BUFFER:
				_blvd_dog = _dn
			_add_dog(Vector3(bp.x, _ground(bp), bp.y), float(bd[1]), Vector3.ONE * BoulevardLife.DOG_SCALE, BoulevardLife.DOG_COAT, LONG)
	if hyrax:
		for i in (_hyrax["barriers"] as Array).size():
			var b: Array = _hyrax["barriers"][i]
			_add_dog(b[0], b[1], Vector3.ONE, Color("#f4f1ea") if i % 2 == 0 else Color("#c8282a"), BARRIER)
	if infl:
		var idir: Vector2 = _infl["dir"]
		_add_dog(_infl_fixed(), atan2(idir.y, -idir.x), Vector3(1.0, 0.85, 1.0) * DOG_SCALE, Color("#f7f5ef"), FLUFFY)
	if aport_near:
		_add_dog(_aport["dog"], 0.6, Vector3.ONE, Color("#c9a46b"), FLUFFY)
		var ball: Vector3 = _aport["ball"]
		if str(_aport["mem"]["state"]) == "carried":
			var veh: Array = vehicle.call() if vehicle.is_valid() else [Vector3.INF]
			if veh[0] != Vector3.INF:
				ball = (veh[0] as Vector3) + Vector3(0, -1.2, 0)
		if _dn < DOG_BUFFER:
			_ball_slot = _dn
		_add_dog(ball, 0.0, Vector3(0.6, 0.6, 0.45), Color("#e8f23a"), SQUAT)
	_dog_mm.visible_instance_count = _dn
	if _dn > 0:
		InstanceBuffers.send(_dog_mm.get_rid(), _dog_buf)
		_dog_mm.custom_aabb = _dog_aabb()
	_dog_mmi.visible = _dn > 0
	# The bikes: the docks' in view (fixed, written when that set changes) first, then the riders.
	var dock_bikes := 0
	for di in _docks.size():
		if docks_in & (1 << di):
			dock_bikes += int(_docks[di]["n"])
	var n := 0
	var bbox := AABB()
	if dock_bikes + _riders.size() <= BIKE_CAP:
		if docks_in != _dock_key:
			_dock_key = docks_in
			_dock_n = _put_docks(0, docks_in)
			_dock_box = _bike_box
		n = _dock_n
		bbox = _dock_box
		for r in _riders:
			if not r.trailed:
				_trail(r, 0.0)
			put(_bike_buf, n, r.b3, r.byaw, Vector3.ONE, r.shirt, _bike_alpha(r))
			bbox = AABB(r.b3, Vector3.ZERO) if n == 0 else bbox.expand(r.b3)
			n += 1
	else:
		# Over the cap: the riders first, as many of the docks' bikes as fit; every step writes all.
		_dock_key = -1
		_full = true
		for r in _riders:
			if n >= BIKE_CAP:
				break
			if not r.trailed:
				_trail(r, 0.0)
			put(_bike_buf, n, r.b3, r.byaw, Vector3.ONE, r.shirt, _bike_alpha(r))
			bbox = AABB(r.b3, Vector3.ZERO) if n == 0 else bbox.expand(r.b3)
			n += 1
		var first := n
		n = _put_docks(n, docks_in)
		if n > first:
			bbox = _bike_box if first == 0 else bbox.merge(_bike_box)
	_bbox = bbox
	_bike_mm.visible_instance_count = n
	if n > 0:
		_glide(_bike_mm, _bike_buf)
		_bike_mm.custom_aabb = bbox.grow(1.5).expand(bbox.end + Vector3(0, 2.0, 0))
	_bike_mmi.visible = n > 0
	# Loop MW-2: the Pędzik couriers, their own MultiMesh; loop couriers: the kerb riders after the
	# path riders, then the couriers waiting at the stands (standing beside their bikes).
	var pn := 0
	var pbox := AABB()
	for list: Array[Mover] in [_pedziks, _kerbers]:
		for r in list:
			if pn >= PEDZIK_CAP:
				break
			var hp := _put_rider(_ped_buf, pn, r, false)
			pbox = AABB(hp, Vector3.ZERO) if pn == 0 else pbox.expand(hp)
			pn += 1
	for w: Array in _waiting:
		if pn >= PEDZIK_CAP:
			break
		put(_ped_buf, pn, w[1], float(w[2]), Vector3.ONE, Color.WHITE, Props.PEDZIK_STANDING)
		pbox = AABB(w[1], Vector3.ZERO) if pn == 0 else pbox.expand(w[1])
		pn += 1
	_ped_box = pbox
	_ped_mm.visible_instance_count = pn
	if pn > 0:
		_glide(_ped_mm, _ped_buf)
		_ped_mm.custom_aabb = pbox.grow(1.5).expand(pbox.end + Vector3(0, 2.2, 0))
	_ped_mmi.visible = pn > 0
	_write_scoots()
	_write_scooters()
	_write_guests(eye, car2, hyrax, infl, aport_near)


## The docks in `mask` (bit per dock) as parked bikes from instance `from`, up to BIKE_CAP: the
## instance after the last; their box in _bike_box.
func _put_docks(from: int, mask: int) -> int:
	var n := from
	_bike_box = AABB()
	for di in _docks.size():
		if mask & (1 << di) == 0:
			continue
		var dock: Dictionary = _docks[di]
		var dir: Vector2 = dock["dir"]
		for k in int(dock["n"]):
			if n >= BIKE_CAP:
				break
			var q: Vector2 = (dock["at"] as Vector2) + dir * (k - int(dock["n"]) * 0.5) * 0.75
			var at := Vector3(q.x, _ground(q), q.y)
			put(_bike_buf, n, at, atan2(dir.y, -dir.x), Vector3.ONE, Color.WHITE, RiderModels.city_alpha(PARKED, 0, true))
			_bike_box = AABB(at, Vector3.ZERO) if n == from else _bike_box.expand(at)
			n += 1
	return n


## The influencer's dog's place (its ground read once).
func _infl_fixed() -> Vector3:
	if not _infl.has("p3"):
		var ia: Vector2 = _infl["at"]
		_infl["p3"] = Vector3(ia.x, _ground(ia), ia.y)
	return _infl["p3"]


## The Dogs MultiMesh's box, grown by the figures' size.
func _dog_aabb() -> AABB:
	return _dbox.grow(1.5).expand(_dbox.end + Vector3(0, 1.5, 0))


func _add_dog(at: Vector3, yaw: float, sc: Vector3, paint: Color, shape: int) -> void:
	if _dn >= DOG_BUFFER:
		return
	put(_dog_buf, _dn, at, yaw, sc, paint, shape)
	_dbox = AABB(at, Vector3.ZERO) if _dn == 0 else _dbox.expand(at)
	_dn += 1


## A plain walker still writes one slot. A pulling dog or shared lead uses the same batch.
func _write_dog_group(m: Mover, car2: Vector2, ahead: Vector2) -> int:
	var slot := m.dog_slot
	put(_dog_buf, slot, m.d3, m.yaw, m.dog_scale, m.coat, m.shape)
	_dbox = AABB(m.d3, Vector3.ZERO) if slot == 0 and _dn == 0 else _dbox.expand(m.d3)
	if m.dog_cast < PULL:
		return slot + 1
	var forward := Vector3(-sin(m.yaw), 0.0, -cos(m.yaw))
	var side := Vector3(-forward.z, 0.0, forward.x)
	var hand := m.p3 + side * 0.24 + Vector3.UP * m.person_scale.y
	var collar := m.d3 + forward * 0.28 + Vector3.UP * (0.70 * m.dog_scale.y if m.shape == FLUFFY else 0.30 * m.dog_scale.y)
	var join := hand.lerp(collar, 0.62)
	if m.dog_cast == PULL:
		_dog_buf[slot * 16 + 1] = forward.x * 0.28
		_dog_buf[slot * 16 + 9] = forward.z * 0.28
	_put_lead(slot + 1, hand, collar)
	_dbox = _dbox.expand(hand)
	slot += 2
	for i in range(1, int(DOG_GROUP[m.dog_cast])):
		var at := _extra_dog_at(m, i, forward)
		var q := clear_of_car(Vector2(at.x, at.z), car2, ahead, _car_long) if car2 != Vector2.INF else Vector2(at.x, at.z)
		at = Vector3(q.x, at.y, q.y)
		put(_dog_buf, slot, at, m.yaw, Vector3.ONE * (1.02 + i * 0.13), COATS[i], SQUAT if i % 2 == 1 else LONG)
		_put_lead(slot + 1, join, at + forward * 0.2 + Vector3.UP * 0.36)
		_dbox = _dbox.expand(at)
		slot += 2
	return slot


static func _extra_dog_at(m: Mover, i: int, forward: Vector3) -> Vector3:
	var side := Vector3(-forward.z, 0.0, forward.x)
	return m.d3 + side * (0.9 if i == 1 else -0.9 if i == 2 else 0.0) - forward * (1.0 if i == 3 else 0.35)


## One barrier board, thinned and tilted between the endpoints. Paint group 2 hides the other boxes.
func _put_lead(slot: int, from: Vector3, to: Vector3) -> void:
	var d := to - from
	put(_dog_buf, slot, from.lerp(to, 0.5) - Vector3.UP * 0.10625, atan2(-d.z, d.x),
			Vector3(Vector2(d.x, d.z).length() / 1.9, 0.125, 0.75), Color(2.18, 0.12, 0.10), BARRIER)
	_dog_buf[slot * 16 + 4] = d.y / 1.9


## One guest figure into the step's packed lists.
func _fig(at: Vector3, yaw: float, shirt: Color, tr: float, sc := Vector3.ONE) -> void:
	if _g_n >= _g_pos.size():
		var cap := _g_pos.size() + 32
		_g_pos.resize(cap)
		_g_yaw.resize(cap)
		_g_shirt.resize(cap)
		_g_tr.resize(cap)
		_g_sc.resize(cap)
	_g_pos[_g_n] = at
	_g_yaw[_g_n] = yaw
	_g_shirt[_g_n] = shirt
	_g_tr[_g_n] = tr
	_g_sc[_g_n] = sc
	_g_n += 1


## The people as pedestrians.gd's guests: the walkers, runners, Kolka, the Hyrax loop and its
## marshals, the photographers, the ball's owner; the nearest GUESTS when there are more. Built
## in packed lists and written in one call.
func _write_guests(eye: Vector2, car2: Vector2, hyrax: bool, infl: bool, aport: bool) -> void:
	if walkers == null:
		return
	_g_n = 0
	_kolka_slot = -1
	_hyrax_slot = -1
	_arm_slot = -1
	_blvd_slot = -1
	# The incremental steps address dog walkers first, then runners.
	for d in _dogs:
		_fig(d.p3, d.yaw, d.shirt, d.tr, d.person_scale)
	for r in _runners:
		_fig(r.p3, r.yaw, r.shirt, r.tr)
	if _shown & ARM_BIT and _arm_on:
		var pose := armchair_pose()
		_arm_slot = _g_n
		_fig(pose[0], pose[1], ARM_SHIRT, 0.3)
	if _kolka_state != "":
		_kolka_slot = _g_n
		_kolka_figs(car2)
	if hyrax:
		var c: Vector2 = _hyrax["at"]
		_hyrax_slot = _g_n
		_hyrax_loop()
		if not _hyrax.has("marshals"):
			var ms: Array = []
			for k in 4:
				var q := c + Vector2.from_angle(TAU * k / 4.0 + 0.4) * (CORDON_R + 1.5)
				ms.append([Vector3(q.x, _ground(q), q.y), atan2(-(c - q).x, -(c - q).y)])
			_hyrax["marshals"] = ms
		for f: Array in _hyrax["marshals"]:
			_fig(f[0], f[1], Color("#e8f23a"), 0.1)
	if _shown & BLVD_BIT:
		_blvd_slot = _g_n
		_blvd_people()
	if infl:
		if not _infl.has("crew"):
			var ia: Vector2 = _infl["at"]
			var idir: Vector2 = _infl["dir"]
			var side := Vector2(-idir.y, idir.x)
			var crew: Array = []
			for k in 3:
				var q := ia + side * 1.8 + idir * (k - 1) * 1.1
				crew.append([Vector3(q.x, _ground(q), q.y), atan2(-(ia - q).x, -(ia - q).y)])
			_infl["crew"] = crew
		var crew: Array = _infl["crew"]
		for k in 3:
			_fig(crew[k][0], crew[k][1], Color(SHIRTS[(k * 3 + 1) % SHIRTS.size()]), 0.4)
	if aport and eye.distance_to(Vector2(_aport["dog"].x, _aport["dog"].z)) < NEAR_R + 100.0:
		var dg: Vector3 = _aport["dog"]
		_fig(dg + Vector3(1.0, 0.0, 0.6), 0.6, Color("#2f6fb5"), 0.3)
	var n := mini(_g_n, Pedestrians.GUESTS)
	if _g_n > Pedestrians.GUESTS:
		# More than fit: no fixed slots, so every step writes all.
		_full = true
		_kolka_slot = -1
		_hyrax_slot = -1
		_arm_slot = -1
		_blvd_slot = -1
		# The nearest GUESTS, in order of distance (stable as before: a sort of the indices).
		var order: Array[int] = []
		var dist := PackedFloat32Array()
		dist.resize(_g_n)
		for i in _g_n:
			order.append(i)
			dist[i] = Vector2(_g_pos[i].x, _g_pos[i].z).distance_squared_to(eye)
		order.sort_custom(func(a: int, b: int) -> bool: return dist[a] < dist[b])
		for i in n:
			var o := order[i]
			put(_gbuf, i, _g_pos[o], _g_yaw[o], _g_sc[o], _g_shirt[o], _g_tr[o])
	else:
		for i in n:
			put(_gbuf, i, _g_pos[i], _g_yaw[i], _g_sc[i], _g_shirt[i], _g_tr[i])
	for i in range(n, _guests_used):
		for k in 12:
			_gbuf[i * 16 + k] = 0.0
	walkers.take_guests(_gbuf)
	_gdirty = false
	_guests_used = n


## The Hyrax loop's runners into the step's guest lists.
func _hyrax_loop() -> void:
	var c: Vector2 = _hyrax["at"]
	var tt := t * HYRAX_V / HYRAX_LOOP_R
	for i in HYRAX_RUNNERS:
		var a := tt + TAU * i / HYRAX_RUNNERS
		var q := c + Vector2.from_angle(a) * (HYRAX_LOOP_R + (i % 2) * 1.2)
		var tangent := Vector2.from_angle(a + PI * 0.5)
		_fig(Vector3(q.x, _ground(q), q.y), atan2(-tangent.x, -tangent.y), Color(KOLKA_TOPS[i % KOLKA_TOPS.size()] if i % 3 else SHIRTS[i % SHIRTS.size()]), 0.2)


# --- Schodki nad Wisłą, Phase B (boulevard_life.gd) ---------------------------------------------

## The Christmas set stands (map_builder.gd `show_xmas`): the rink, the market and Wiecha's lights have people.
func _xmas() -> bool:
	return map == null or map.get(&"xmas_shown") != false


## The view is near the steps and the street life is up at this hour.
func _blvd_near(eye: Vector2) -> bool:
	_blvd_on = amount > 0.0 and BoulevardLife.active(_hour) and eye.distance_to(BoulevardLife.C) < BoulevardLife.NEAR_R
	_kl_on = amount > 0.0 and not _blvd_on and KladkaLife.near(eye, _hour)
	var xmas := _xmas()
	var wx_near := amount > 0.0 and xmas and not _blvd_on and not _kl_on and WiechaLife.near(eye, _hour)
	_jm_on = amount > 0.0 and xmas and not _blvd_on and not _kl_on and JarmarkLife.near(eye, _hour) \
			and not (wx_near and eye.distance_to(WiechaLife.centre()) < eye.distance_to(JarmarkLife.centre()))
	_wx_on = wx_near and not _jm_on
	_nb_on = amount > 0.0 and not (_blvd_on or _kl_on or _jm_on or _wx_on) and NorblinLife.near(eye, _hour)
	return _blvd_on or _kl_on or _jm_on or _wx_on or _nb_on


## The patrol's figures and dog now: BoulevardLife.patrol_figures for the hour's kind and pairs
## ({"figs": [], "dog": []} when nobody patrols).
func _blvd_pose() -> Dictionary:
	var kind := BoulevardLife.patrol_kind(_hour) if _blvd_on else ""
	if kind == "":
		return {"figs": [], "dog": []}
	return BoulevardLife.patrol_figures(t + blvd_t0, kind, BoulevardLife.patrol_pairs(_hour, _weekday), _blvd_target())


## Phase D: the mandat's target, a seated group on the steps (crowds.gd's `steps_fine`): {} when the steps' plan is not
## there (the old fixed walk), {"off": true} while that group is not yet sitting there (no fine, nobody to fine).
func _blvd_target() -> Dictionary:
	var tg: Dictionary = Crowds.steps_fine
	if tg.is_empty():
		return {}
	return tg if Crowds.steps_n >= int(tg["need"]) else {"off": true}


## How many figures of each sort the steps' life has now, packed (a change writes everything).
func _blvd_sig() -> int:
	var pose := _blvd_pose()
	return (pose["figs"] as Array).size() | (1 if not (pose["dog"] as Array).is_empty() else 0) << 4 \
			| (NorblinLife.walker_count(_hour) if _nb_on else _walkers_now(0.0).size()) << 5 | _riders_now(0.0).size() << 11 | int(_kl_on) << 17 | int(_jm_on) << 18 | int(_wx_on) << 19 \
			| int(_nb_on) << 20


## The walkers of the place that is up now (the steps' or the footbridge's), at clock `at_t`.
func _walkers_now(at_t: float) -> Array:
	if _kl_on:
		return KladkaLife.walker_figures(at_t, _hour)
	if _jm_on:
		return JarmarkLife.walker_figures(at_t, _hour)
	if _wx_on:
		return WiechaLife.walker_figures(at_t, _hour)
	if _nb_on:
		return NorblinLife.walker_figures(at_t, _hour)
	return BoulevardLife.walker_figures(at_t, _hour) if _blvd_on else []


## The riders of the place that is up now, at clock `at_t`.
func _riders_now(at_t: float) -> Array:
	if _kl_on:
		return KladkaLife.rider_figures(at_t, _hour)
	return BoulevardLife.rider_figures(at_t, _hour) if _blvd_on else []


## The patrol's and the walkers' people into the step's guest lists (`_fig`), at their poses now.
## Returns nothing; the dog and the scooters have their own writes.
func _blvd_people() -> void:
	var lists: Array = [(_blvd_pose()["figs"] as Array), _walkers_now(t + blvd_t0)]
	for list: Array in lists:
		for f: Array in list:
			var q := f[0] as Vector2
			_fig(Vector3(q.x, _life_y(q), q.y), float(f[1]), f[2] as Color, float(f[3]), f[4] as Vector3)


## A riders' MultiMesh written after a step: it slides there by the next one (rider_glide.gd).
func _glide(mm: MultiMesh, buf: PackedFloat32Array) -> void:
	if not _glides.has(mm):
		_glides[mm] = RiderGlide.new(mm)
	if mm == _sc_mm and not _mob.is_empty() and _mob[0].gang_ride != null:
		_sc_vel.resize(_mob.size())
		for k in _mob.size():
			var m := _mob[k]
			_sc_vel[k] = m.gang_ride.velocity if m.corn_crash == null else Vector2.INF
		_glides[mm].to(buf, mm.visible_instance_count, _step_t, _scoots.size(), _sc_vel)
	else:
		_glides[mm].to(buf, mm.visible_instance_count, _step_t)


## Between full writes: the steps' people, dog and scooters at their poses now (people and the dog
## at every other step, 7.5 Hz; the scooters at 15 Hz: they move 5-6 m/s).
func _blvd_step() -> void:
	_write_scooters()
	if _blvd_slot < 0 or _move_n % 2 != 0:
		return
	_g_n = 0
	_blvd_people()
	for i in _g_n:
		put(_gbuf, _blvd_slot + i, _g_pos[i], _g_yaw[i], _g_sc[i], _g_shirt[i], _g_tr[i])
	_gdirty = true
	if _blvd_dog >= 0:
		var bd := _blvd_pose()["dog"] as Array
		if not bd.is_empty():
			var bp := bd[0] as Vector2
			var at := Vector3(bp.x, _ground(bp), bp.y)
			put(_dog_buf, _blvd_dog, at, float(bd[1]), Vector3.ONE * BoulevardLife.DOG_SCALE, BoulevardLife.DOG_COAT, LONG)
			_dbox = _dbox.expand(at)
			_dogs_moved = true


## The scooters and rollerbladers into their MultiMesh at their poses now (none when the steps' life
## is not shown).
func _write_scooters() -> void:
	var list: Array = _riders_now(t + blvd_t0) if _shown & BLVD_BIT else []
	if _skate_on:
		list.append_array(skater_figures(t + blvd_t0, _hour))
	if _rink_on:
		if is_nan(_rink_y):
			_rink_y = -INF
			for c: Vector2 in RINK_QUAD:
				_rink_y = maxf(_rink_y, _ground(c))
			_rink_y += RINK_ICE
		list.append_array(rink_figures(t + blvd_t0, _hour, _rink_y, _ground))
	var n := mini(list.size(), SCOOT_CAP)
	var box := AABB()
	for i in n:
		var f: Array = list[i]
		var q := f[0] as Vector2
		# a skater carries his board's lift off the plaza's paving (never on the footbridge's deck)
		var at := Vector3(q.x, _ground(q) + float(f[4]) if f.size() > 4 else _life_y(q), q.y)
		put(_scoot_buf, i, at, float(f[1]), Vector3.ONE, f[3] as Color, RiderModels.roller_alpha(int(f[2]), (f[3] as Color).to_rgba32()))
		box = AABB(at, Vector3.ZERO) if i == 0 else box.expand(at)
	_scoot_mm.visible_instance_count = n
	if n > 0:
		_glide(_scoot_mm, _scoot_buf)
		_scoot_mm.custom_aabb = box.grow(1.5).expand(box.end + Vector3(0, 2.0, 0))
	_scoot_mmi.visible = n > 0


## The patrol's line: at most one in LINE_GAP s, when the view is within LINE_R of an officer, from
## the group `policja_bulwar` (the tag `steps` while they stand looking down, `straz` by day).
func _blvd_talk(eye: Vector2, step: float) -> void:
	_blvd_line_t -= step
	if dialogue == null:
		return
	if _kl_on:
		_kl_talk(eye)
		return
	if _jm_on or _wx_on or _nb_on:
		return
	var kind := BoulevardLife.patrol_kind(_hour)
	if kind == "":
		return
	var pairs := BoulevardLife.patrol_pairs(_hour, _weekday)
	var tg := _blvd_target()
	var pose := BoulevardLife.patrol_figures(t + blvd_t0, kind, pairs, tg)
	# The mandat: the first officer writing a ticket at the steps' top edge: his caption, once a passing,
	# whatever the gap since the last line (the writing lasts only FINE_WRITE s).
	var p0 := BoulevardLife.patrol_pose(t + blvd_t0, 0.0)
	var ft: float = p0["fine_t"]
	if kind == "policja" and not bool(tg.get("off", false)) and BoulevardLife.fine_writing(ft, float(tg.get("len", BoulevardLife.FINE_WALK))) and int(p0["passing"]) != _blvd_fined:
		var fq := (pose["figs"] as Array)[0][0] as Vector2
		if fq.distance_to(eye) <= BoulevardLife.LINE_R:
			var fspot := Vector3(fq.x, _ground(fq) + 2.4, fq.y)
			var said: Array = dialogue.say_ambient(func() -> Vector3: return fspot, "", "mandat_bulwar", "", 5.0, BUBBLE, 2.2)
			if not said.is_empty():
				_blvd_fined = int(p0["passing"])
				blvd_fines += 1
				_blvd_line_t = 8.0
			return
	if _blvd_line_t > 0.0:
		return
	var q := BoulevardLife.nearest(pose["figs"] as Array, eye)
	if q == Vector2.INF or q.distance_to(eye) > BoulevardLife.LINE_R:
		return
	_blvd_line_t = BoulevardLife.LINE_GAP * _rng.randf_range(0.8, 1.3)
	var paused: bool = BoulevardLife.patrol_pose(t + blvd_t0, 0.0)["paused"]
	var tag := "straz" if kind == "straz" else ("steps" if paused else "")
	var spot := Vector3(q.x, _ground(q) + 2.2, q.y)
	dialogue.say_ambient(func() -> Vector3: return spot, "", "policja_bulwar", tag, 4.0, BUBBLE, 2.2, tag != "")
	blvd_lines += 1


## The footbridge: a passer-by near the view says a line of `kladka` now and then (the bridge's lore:
## the bridge to nowhere, the meridian, the bins, the cyclists), over their head.
func _kl_talk(eye: Vector2) -> void:
	if _blvd_line_t > 0.0:
		return
	var figs := KladkaLife.walker_figures(t + blvd_t0, _hour)
	figs.append_array(KladkaLife.rider_figures(t + blvd_t0, _hour))
	var q := KladkaLife.nearest(figs, eye)
	if q == Vector2.INF or q.distance_to(eye) > KladkaLife.LINE_R:
		return
	_blvd_line_t = KladkaLife.LINE_GAP * _rng.randf_range(0.8, 1.3)
	var spot := Vector3(q.x, KladkaLife.walk_y(q) + 2.2, q.y)
	dialogue.say_ambient(func() -> Vector3: return spot, "", "kladka", "", 4.0, BUBBLE, 2.2)
	kladka_lines += 1


func _ground(p: Vector2) -> float:
	return map.deck_height(-1, p.x, p.y) if map != null else 0.0


## The height a steps' or footbridge figure stands at: the footbridge's walk when that life is up
## (the terrain under it is the river), else the ground.
func _life_y(p: Vector2) -> float:
	if _jm_on:
		return _ground(p) + JarmarkLife.lift(p)
	return KladkaLife.walk_y(p) if _kl_on else _ground(p)


# --- Kolka and the Zając -----------------------------------------------------------------------

## Astra bug hunt 2026-12-07 S2-10 (D01): the game clock schedules the start, then the club runs
## in real seconds. Let the group finish the route after 19:45 so the car has time to pace it.
func _kolka_clock() -> void:
	if _kolka.is_empty():
		return
	_kolka_state = kolka_phase(_hour, _weekday)
	if _kolka_started < 0.0:
		if _kolka_state == "run":
			_kolka_started = t
		return
	var length: float = _kolka["len"]
	if _kolka_lead(length) < 2.0 * length:
		_kolka_state = "run"
	elif _kolka_state != "run":
		_kolka_started = -1.0
		_zajac_m = 0.0
		_zajac_off = 0.0
		_zajac_last = Vector3.INF


## Metres along the out-and-back route, from the real time elapsed since the start.
func _kolka_lead(length: float) -> float:
	return minf((t - _kolka_started) * KOLKA_V, 2.0 * length) if _kolka_started >= 0.0 else 0.0


## Where along Kolka's route `s` (0..2L, out and back) is: [point, heading].
func _kolka_at(s: float) -> Array:
	var length: float = _kolka["len"]
	var back := s > length
	var u := 2.0 * length - s if back else s
	var pts: PackedVector2Array = _kolka["pts"]
	var cum: PackedFloat32Array = _kolka["cum"]
	# Binary search: the segment holding u (20 members a step on a 166-point route).
	var k := clampi(cum.bsearch(u, true) - 1, 0, cum.size() - 2)
	var seg := maxf(cum[k + 1] - cum[k], 0.001)
	var f := clampf((u - cum[k]) / seg, 0.0, 1.0)
	var dir := (pts[k + 1] - pts[k]) / seg * (-1.0 if back else 1.0)
	var h: PackedFloat32Array = _kolka["h"]
	var p := pts[k].lerp(pts[k + 1], f)
	return [Vector3(p.x, lerpf(h[k], h[k + 1], f), p.y), dir]


func _kolka_centre() -> Vector2:
	if _kolka.is_empty():
		return Vector2.INF
	var a: Array = _kolka_at(_kolka_lead(float(_kolka["len"])))
	return Vector2((a[0] as Vector3).x, (a[0] as Vector3).z)


## Kolka's members into the step's guest lists (the date as the
## last tick read it), each also kept in _kf_pos and _kf_yaw.
func _kolka_figs(car2: Vector2) -> void:
	_kolka_members(_date)
	var n := _km_back.size()
	_kf_pos.resize(n)
	_kf_yaw.resize(n)
	var lead := _kolka_lead(_kp_len)
	var still := _kolka_state == "gather" or lead >= 2.0 * _kp_len
	for j in n:
		_kolka_member(j, car2, lead, still)
		_fig(_kf_pos[j], _kf_yaw[j], _km_shirt[j], _km_tr[j])


## Between full writes: half the members a step (7.5 Hz each, as the runners), every one within
## FAR_CAR of the car; written straight to their guest slots.
func _kolka_step(car2: Vector2) -> void:
	var n := _km_back.size()
	if n != _kf_pos.size():
		_full = true
		return
	var has_car := car2 != Vector2.INF
	var car_r2 := FAR_CAR * FAR_CAR
	var lead := _kolka_lead(_kp_len)
	var still := _kolka_state == "gather" or lead >= 2.0 * _kp_len
	for j in range((_move_n + 1) % 2, n, 2):
		_kolka_member(j, car2, lead, still)
		put(_gbuf, _kolka_slot + j, _kf_pos[j], _kf_yaw[j], Vector3.ONE, _km_shirt[j], _km_tr[j])
	_gdirty = true
	if has_car:
		for j in range(_move_n % 2, n, 2):
			var at := _kf_pos[j]
			if Vector2(at.x, at.z).distance_squared_to(car2) <= car_r2:
				_kolka_member(j, car2, lead, still)
				put(_gbuf, _kolka_slot + j, _kf_pos[j], _kf_yaw[j], Vector3.ONE, _km_shirt[j], _km_tr[j])


## Member `j` now, into _kf_pos[j] and _kf_yaw[j]: gathered at the start, running in rows of
## three, back at the start; out of the car's way.
func _kolka_member(j: int, car2: Vector2, lead: float, still: bool) -> void:
	var pts := _kp_pts
	var h := _kp_h
	if still:
		var q0 := pts[0] + Vector2.from_angle(_km_a[j]) * _km_ring[j]
		if car2 != Vector2.INF:
			q0 = clear_of_car(q0, car2)
		_kf_pos[j] = Vector3(q0.x, h[0], q0.y)
		_kf_yaw[j] = _km_a[j] + PI
		return
	var cum := _kp_cum
	var length := _kp_len
	var s := clampf(lead - _km_back[j], 0.0, 2.0 * length)
	var back := s > length
	var u := 2.0 * length - s if back else s
	var k := clampi(cum.bsearch(u, true) - 1, 0, cum.size() - 2)
	var seg := maxf(cum[k + 1] - cum[k], 0.001)
	var f := clampf((u - cum[k]) / seg, 0.0, 1.0)
	var dir := (pts[k + 1] - pts[k]) / seg * (-1.0 if back else 1.0)
	var q := pts[k].lerp(pts[k + 1], f) + Vector2(-dir.y, dir.x) * _km_lat[j]
	if car2 != Vector2.INF:
		q = clear_of_car(q, car2)
	_kf_pos[j] = Vector3(q.x, lerpf(h[k], h[k + 1], f), q.y)
	_kf_yaw[j] = atan2(-dir.x, -dir.y)


## The club's members for `date` (made when the date changes).
func _kolka_members(date: int) -> void:
	if int(_kolka["date"]) != date or (_kolka["members"] as Array).is_empty():
		var rng := RandomNumberGenerator.new()
		rng.seed = date * 31 + 7
		var members: Array = []
		for k in roundi(kolka_size(date) * minf(amount, 1.5)):
			members.append({"row": k / 3, "lat": (k % 3 - 1) * 0.9 + rng.randf_range(-0.15, 0.15), "back": rng.randf_range(-0.3, 0.3),
					"shirt": Color(KOLKA_TOPS[rng.randi() % KOLKA_TOPS.size()]), "tr": rng.randf() * 0.99, "a": rng.randf() * TAU})
		_kolka["members"] = members
		_kolka["date"] = date
		# The same, packed for the 15 Hz step: each one's distance behind the lead, its side,
		# its place in the gathering, its colours; the route's arrays at hand.
		var n := members.size()
		_km_back.resize(n)
		_km_lat.resize(n)
		_km_a.resize(n)
		_km_ring.resize(n)
		_km_shirt.resize(n)
		_km_tr.resize(n)
		for j in n:
			var m: Dictionary = members[j]
			_km_back[j] = int(m["row"]) * 1.3 + float(m["back"])
			_km_lat[j] = m["lat"]
			_km_a[j] = m["a"]
			_km_ring[j] = 1.5 + int(m["row"]) * 0.5
			_km_shirt[j] = m["shirt"]
			_km_tr[j] = m["tr"]
		_kp_pts = _kolka["pts"]
		_kp_cum = _kolka["cum"]
		_kp_h = _kolka["h"]
		_kp_len = _kolka["len"]


## The Zając at 2 Hz: the car beside the club (lateral ≤ 25 m from its run), 9-14 km/h, 600 m.
func _zajac_tick(vp: Vector3, kmh: float, flying: bool, step: float) -> void:
	if vp == Vector3.INF or flying:
		_zajac_last = Vector3.INF
		return
	var length: float = _kolka["len"]
	var lead := _kolka_lead(length)
	if lead <= 0.0 or lead >= 2.0 * length:
		return
	var rows := ceili(kolka_size(int(_kolka["date"])) / 3.0)
	var front: Array = _kolka_at(lead)
	var back: Array = _kolka_at(maxf(lead - rows * 1.3, 0.0))
	var a := Vector2((front[0] as Vector3).x, (front[0] as Vector3).z)
	var b := Vector2((back[0] as Vector3).x, (back[0] as Vector3).z)
	var p := Vector2(vp.x, vp.z)
	var lateral := Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p)
	var moved := 0.0 if _zajac_last == Vector3.INF else Vector2(vp.x - _zajac_last.x, vp.z - _zajac_last.z).length()
	_zajac_last = vp
	var mem := {"m": _zajac_m, "grace": _zajac_off}
	var done := zajac_step(mem, lateral, kmh, moved, step)
	_zajac_m = float(mem["m"])
	_zajac_off = float(mem["grace"])
	if not done:
		return
	zajac_cheers += 1
	var anchor := func() -> Vector3: return (_kolka_at(_kolka_lead(length))[0] as Vector3) + Vector3(0, 2.0, 0)
	if dialogue != null:
		var line: Array = dialogue.say_ambient(anchor, "Kolka", "runners", "zajac", 4.0, BUBBLE, 2.2, true)
		if Exposure.active != null and not line.is_empty():
			Exposure.active.record_line(&"city_life", &"runners", zajac_cheers, dialogue, anchor, true, "zajac")
	if sfx != null and car != null:
		sfx.horn(car.global_position + car.global_transform.basis.z * 18.0, Sfx.HornReason.SCRIPTED)
	# This run's start window is checked by _kolka_clock; E29 can pay as long as the run is underway.
	var paid := _fire("e29")
	zajac_paid += int(paid)
	if life_log or zajac_rig:
		print("life: zajac %s after 600 m beside Kolka at %.0f km/h (%.0f m lateral)" % [
				"paid +40 respect (E29)" if paid else "cheered (E29 found already: no pay)", kmh, lateral])


## Kolka's line now and then and the running watch's beep as it passes the view.
func _kolka_talk(eye: Vector2, step: float) -> void:
	var c := _kolka_centre()
	if c == Vector2.INF:
		return
	var d := c.distance_to(eye)
	if d < 20.0 and not bool(_kolka["beeped"]) and _kolka_state == "run":
		_kolka["beeped"] = true
		if sfx != null:
			sfx.play_at("watch_beep", Vector3(c.x, _ground(c) + 1.2, c.y))
	elif d > 60.0:
		_kolka["beeped"] = false
	_kolka["chat"] = float(_kolka["chat"]) - step
	if float(_kolka["chat"]) <= 0.0 and d < 80.0:
		_kolka["chat"] = _rng.randf_range(40.0, 70.0)
		if dialogue != null:
			var anchor := func() -> Vector3:
				var q := _kolka_centre()
				return Vector3(q.x, _ground(q) + 2.0, q.y) if q != Vector2.INF else Vector3.INF
			var line: Array = dialogue.say_ambient(anchor, "Kolka", "runners", "", 4.0, BUBBLE, 2.2)
			if Exposure.active != null and not line.is_empty():
				Exposure.active.record_line(&"city_life", &"runners", "kolka", dialogue, anchor, false, "kolka")


## --zajac --autopilot: the car beside the club's front at its pace, 10 m to the side.
func _zajac_rig_frame(_dt: float) -> void:
	if car == null or _kolka_state != "run":
		return
	var length: float = _kolka["len"]
	var lead := _kolka_lead(length)
	if lead >= 2.0 * length:
		return
	var a: Array = _kolka_at(maxf(lead - 2.0, 0.0))
	var dir: Vector2 = a[1]
	var q := Vector2((a[0] as Vector3).x, (a[0] as Vector3).z) + Vector2(dir.y, -dir.x) * 10.0
	car.collision_mask = 0
	car.global_position = Vector3(q.x, map.ground_height(q.x, q.y) + 0.05, q.y)
	car.rotation.y = atan2(-dir.x, -dir.y)
	car.set("vel", Vector3(dir.x, 0.0, dir.y) * KOLKA_V)


# --- the dogs' horn, the influencer, the ball ---------------------------------------------------

## A horn sounded at `at` (an AI car held up or bumped: main.gd connects traffic.gd's signals):
## the dogs within 15 m bark, and one walker says a horn line at most once a minute.
func horn(at: Vector3) -> void:
	var a2 := Vector2(at.x, at.z)
	var said := false
	for d in _dogs:
		if (d["d2"] as Vector2).distance_to(a2) > HORN_R:
			continue
		var r := horn_reaction(t, float(d["bark_t"]), _line_t)
		if bool(r[0]):
			d["bark_t"] = t
			barks += 1
			if sfx != null:
				sfx.play_at(BARKS[int(d["shape"])], d["d3"])
			if dogs_log:
				print("dogs: a horn at %.0f, %.0f: a %s dog barks" % [at.x, at.z, ["long", "squat", "fluffy"][int(d["shape"])]])
		if bool(r[1]) and not said:
			var m := d
			if dialogue != null:
				var anchor := func() -> Vector3: return m.p3 + Vector3(0, 2.0, 0)
				var line: Array = dialogue.say_reaction(anchor, "", "dog_walkers", "horn", 4.0, BUBBLE, 2.2, true)
				if line.is_empty():
					continue
				if Exposure.active != null:
					Exposure.active.record_line(&"city_life", &"dog_horn", m.get_instance_id(), dialogue, anchor, true, "horn")
			said = true
			_line_t = t
			horn_lines += 1
			if dogs_log:
				print("dogs: the walker's horn line")


## F's ask: a big guy with a tiny dog says his `tiny` line to a slow car within TINY_NEAR, at most
## once per TINY_GAP s.
func _tiny_tick(p: Vector2, kmh: float) -> void:
	if kmh >= TINY_KMH or t - _tiny_t < TINY_GAP:
		return
	var tries := 0
	for d in _dogs:
		if d.dog_cast == SOLO or d.p2.distance_to(p) > TINY_NEAR:
			continue
		var m := d
		if dialogue != null:
			tries += 1
			var anchor := func() -> Vector3: return m.p3 + Vector3(0, 2.3, 0)
			var line: Array = dialogue.say_reaction(anchor, "", "dog_walkers", DOG_LINES[m.dog_cast], 4.0, BUBBLE, 2.2, true)
			if line.is_empty():
				if tries >= 2:
					return
				continue
			if Exposure.active != null:
				Exposure.active.record_line(&"city_life", &"dog_walker", m.get_instance_id(), dialogue, anchor, false, "tiny")
		_tiny_t = t
		tiny_lines += 1
		if dogs_log:
			print("dogs: a big guy's tiny-dog line")
		return


## The influencer dog: its photographers' shutter now and then, the walker's line to a slow car.
func _infl_tick(p: Vector2, kmh: float, flying: bool, step: float) -> void:
	var at: Vector2 = _infl["at"]
	var d := p.distance_to(at)
	_shutter_t -= step
	if d < 60.0 and _shutter_t <= 0.0 and sfx != null:
		_shutter_t = _rng.randf_range(5.0, 11.0)
		sfx.play_at("phone_shutter", Vector3(at.x, _ground(at) + 1.4, at.y))
	_infl["line_t"] = float(_infl["line_t"]) - step
	if not flying and d < 25.0 and kmh < 10.0 and float(_infl["line_t"]) <= 0.0:
		_infl["line_t"] = LINE_GAP
		if dialogue != null:
			var spot := Vector3(at.x, _ground(at) + 2.2, at.y)
			var line: Array = dialogue.say_ambient(spot, "", "dog_walkers", "influencer", 4.0, BUBBLE, 2.2, true)
			if Exposure.active != null and not line.is_empty():
				Exposure.active.record_line(&"city_life", &"dog_walker", "influencer", dialogue, spot, false, "influencer")


## The ball on the Kopernik roof (E16): a call when the helicopter comes near, picked up within
## 4 m, dropped within 8 m of the dog.
func _aport_tick(veh: Array) -> void:
	var dog: Vector3 = _aport["dog"]
	var vp: Vector3 = veh[0]
	if not bool(veh[2]) or vp == Vector3.INF:
		return
	if not bool(_aport["told"]) and Vector2(vp.x - dog.x, vp.z - dog.z).length() < 300.0:
		_aport["told"] = true
		if hud != null:
			hud.ambient_toast("Pies zgubił piłkę na dachu Kopernika", "A dog's ball is up on the Kopernik roof")
	var mem: Dictionary = _aport["mem"]
	var was := str(mem["state"])
	if aport_step(mem, vp, float(veh[4]), _aport["ball"], dog):
		if dialogue != null:
			var spot := dog + Vector3(1.0, 2.2, 0.6)
			var line: Array = dialogue.say_ambient(spot, "", "dog_walkers", "", 4.0, BUBBLE, 2.2)
			if Exposure.active != null and not line.is_empty():
				Exposure.active.record_line(&"city_life", &"dog_walker", "aport", dialogue, spot, true, "ball_returned")
		if sfx != null:
			sfx.play_at("bark_big", dog)
		_fire("e16")
		if life_log:
			print("life: the ball is back with the dog (E16)")
	elif was != str(mem["state"]) and life_log:
		print("life: the ball is in the helicopter")


# --- the riders: the bell, Rowerilo followed ---------------------------------------------------

## A car parked on a cycle path for 3 s: a bell and a `cyclists` `lane` line (once per 45 s).
func _bell_tick(at: Vector3, kmh: float, step: float) -> void:
	var p := Vector2(at.x, at.z)
	if kmh >= 1.0 or not _on_cycle_path(p, at.y):
		_bell_hold = 0.0
		return
	_bell_hold += step
	if _bell_hold < BELL_HOLD or t - _bell_t < BELL_GAP:
		return
	_bell_t = t
	bells += 1
	var from := at
	var best := 60.0
	for r in _riders:
		var d := (r["p2"] as Vector2).distance_to(p)
		var rider_at: Vector3 = r["p3"]
		if d < best and (map == null or absf(rider_at.y - at.y) <= LaneGraph.ROAD_LEVEL_GAP):
			best = d
			from = rider_at
	if sfx != null:
		sfx.play_at("bike_bell", from + Vector3(0, 1.0, 0))
	if dialogue != null:
		var mouth := from + Vector3(0, 2.2, 0)
		dialogue.say_reaction(func() -> Vector3: return mouth, "", "cyclists", "lane", 4.0, BUBBLE, 2.2, true)
	if life_log:
		print("life: the car parked on a cycle path at %.0f, %.0f for %.0f s: the bell" % [p.x, p.y, _bell_hold])


func _on_cycle_path(p: Vector2, car_y: float) -> bool:
	var c := Vector2i(floori(p.x / CELL), floori(p.y / CELL))
	for i: int in _cyc_grid.get(c, PackedInt32Array()):
		var pts := _cyc[i]
		for j in pts.size() - 1:
			var q := Geometry2D.get_closest_point_to_segment(p, pts[j], pts[j + 1])
			if q.distance_to(p) <= BELL_NEAR + _cyc_w[i] * 0.5 \
					and (map == null or absf(map.deck_height(_cyc_dk[i], q.x, q.y) - car_y) <= LaneGraph.ROAD_LEVEL_GAP):
				return true
	return false


## E28: a Rowerilo rider with the car behind it (within 25 m, at 8 km/h or more) for 400 m docks
## (its 19:59 line) and leaves.
func _follow_tick(p: Vector2, kmh: float, step: float) -> void:
	for i in range(_riders.size() - 1, -1, -1):
		var r: Mover = _riders[i]
		if int(r["shape"]) != ROWERILO:
			continue
		var q: Vector2 = r["p2"]
		var behind := (p - q).dot(Vector2.from_angle(-float(r["yaw"]) - PI * 0.5)) < 0.0
		if q.distance_to(p) <= FOLLOW_R and kmh >= FOLLOW_KMH and behind:
			r["follow"] = float(r["follow"]) + float(r["v"]) * step
		elif q.distance_to(p) > FOLLOW_R * 1.6:
			r["follow"] = 0.0
		if float(r["follow"]) >= FOLLOW_M:
			if dialogue != null:
				var at: Vector3 = r["p3"]
				dialogue.say_ambient(func() -> Vector3: return at + Vector3(0, 2.2, 0), "", "cyclists", "", 4.0, BUBBLE, 2.2)
			var paid := _fire("e28")
			if life_log:
				print("life: a Rowerilo rider followed 400 m docks%s" % (" (E28)" if paid else ""))
			_riders.remove_at(i)
			_publish_riders()


# --- Hyrax ---------------------------------------------------------------------------------

func _hyrax_talk(step: float) -> void:
	_hyrax["chat"] = float(_hyrax["chat"]) - step
	_hyrax["whistle"] = float(_hyrax["whistle"]) - step
	var c: Vector2 = _hyrax["at"]
	if float(_hyrax["chat"]) <= 0.0:
		_hyrax["chat"] = _rng.randf_range(40.0, 60.0)
		if dialogue != null:
			var q := c + Vector2.from_angle(t * HYRAX_V / HYRAX_LOOP_R) * HYRAX_LOOP_R
			var spot := Vector3(q.x, _ground(q) + 2.0, q.y)
			var line: Array = dialogue.say_ambient(spot, "", "runners", "hyrax", 4.0, BUBBLE, 2.2, true)
			if Exposure.active != null and not line.is_empty():
				Exposure.active.record_line(&"city_life", &"runners", "hyrax", dialogue, spot, false, "hyrax")
	if float(_hyrax["whistle"]) <= 0.0:
		_hyrax["whistle"] = _rng.randf_range(60.0, 90.0)
		if sfx != null:
			sfx.play_at("whistle", Vector3(c.x, _ground(c) + 1.5, c.y))


## Łuber's `hurry` destination now (rides.gd `hurry_to`): the Hyrax forecourt on a Saturday
## morning, else INF.
func hurry_target() -> Vector2:
	if _hyrax.is_empty() or not hurry_to_stadium(_hour, _weekday):
		return Vector2.INF
	return _hyrax["at"]


# --- the soak --------------------------------------------------------------------------------

## --life-soak: every frame, any dog, walker, rider or runner inside the car's footprint counts;
## every 15 s the car heads for the nearest dog or rider (or the next busy place) at 25 km/h,
## through whatever is in the way (as the autopilot does).
func _soak_frame(dt: float) -> void:
	if car == null:
		return
	var cp := Vector2(car.global_position.x, car.global_position.z)
	var yaw: float = car.rotation.y
	for list: Array[Mover] in [_dogs, _riders, _runners, _pedziks, _kerbers]:
		for m in list:
			for key in (["p2", "d2"] if m["kind"] == "dog" else ["p2"]):
				var q: Vector2 = m[key]
				closest = minf(closest, q.distance_to(cp))
				if overlaps_car(q, cp, yaw, _car_half):
					overlaps += 1
					if overlaps <= 5:
						print("life: OVERLAP %s at %.1f, %.1f, %.2f m from the car's middle" % [m["kind"], q.x, q.y, q.distance_to(cp)])
	_soak_t -= dt
	if _soak_t <= 0.0 or _soak_target == Vector2.INF or cp.distance_to(_soak_target) < 2.0:
		_soak_t = 15.0
		_soak_target = Vector2.INF
		var best := 120.0
		for list: Array[Mover] in [_dogs, _riders]:
			for m in list:
				var d := (m["p2"] as Vector2).distance_to(cp)
				if d < best and d > 4.0:
					best = d
					_soak_target = (m["d2"] if m["kind"] == "dog" else m["p2"])
		if _soak_target == Vector2.INF:
			var spots: Array[Vector2] = []
			for id in ["plac_zbawiciela", "wiralek_tamka", "rowerilo_dock", "merdak", "bulwary"]:
				if _at.has(id):
					spots.append(_at[id])
			if not spots.is_empty():
				_soak_zone = (_soak_zone + 1) % spots.size()
				_soak_target = spots[_soak_zone]
	if _soak_target == Vector2.INF:
		return
	var to := _soak_target - cp
	var d := to.length()
	car.collision_mask = 0
	# The rig is the car's only driver: with its own physics step on, car.gd also moved the car by
	# `vel` (twice the rig's 25 km/h) and turned that `vel` its own way, so the movers' look ahead
	# (the car's `vel`) pointed elsewhere than the car went and riders were cleared off the wrong
	# line (the 23 Dec nightly's overlaps, after the winter handling's slide).
	car.set_physics_process(false)
	car.set("vel", Vector3.ZERO)
	if d > 0.5:
		var stepm := minf(d, 7.0 * dt)
		var np := cp + to / d * stepm
		car.global_position = Vector3(np.x, map.ground_height(np.x, np.y) + 0.05, np.y)
		car.rotation.y = atan2(-to.x, -to.y)
		car.set("vel", Vector3(to.x / d, 0.0, to.y / d) * 7.0)


# --- F's scooter chaos: the Kukuryźniks (docs/design/kukuryznik.md) ------------------------------

## Kukuryźnik riders near the view at `hour` (SCOOT_HOURS), times `k` (the life amount).
static func scoot_count(hour: float, k := 1.0) -> int:
	for w: Array in SCOOT_HOURS:
		if hour >= float(w[0]) and hour < float(w[1]):
			return roundi(float(w[2]) * k)
	return 0


## A new rider's shape from a roll: two on one deck SCOOT_DUO_SHARE of the time, else alone.
static func scoot_shape(roll: float) -> int:
	return SC_DUO if roll < SCOOT_DUO_SHARE else SC_SOLO


## The gang hangs about kebab stand `stand` on day `day` at night: one stand in three, a new set
## every day.
static func gang_on(stand: int, day: int, hour: float) -> bool:
	return pedzik_night(hour) and posmod(stand + day, 3) == 0


## The Kukuryźnik Mob may start: its hours (MOB_HOURS) and MOB_EVERY s since the last one.
static func mob_due(now: float, last: float, hour: float, gangs := true) -> bool:
	return in_hours(GANG_HOURS if gangs else MOB_HOURS, hour) and now - last >= (GANG_EVERY if gangs else MOB_EVERY)


## A kerb rider goes for the overtake: the car at OVERTAKE_KMH or more but not too fast to pass, going his way (`along`, the
## dot of the two headings, over 0.85), him behind it (`behind`) within OVERTAKE_R m.
static func wants_overtake(kmh: float, along: float, behind: bool, dist: float) -> bool:
	return kmh >= OVERTAKE_KMH and kmh / 3.6 + OVERTAKE_PLUS <= SCOOT_TOP and along > 0.85 and behind and dist <= OVERTAKE_R


## A new rider's look and speed: the hoodie, alone or two of them, a wheelie now and then.
func _dress_scoot(m: Mover) -> void:
	m.v = _rng.randf_range(SCOOT_V.x, SCOOT_V.y)
	m.shirt = Color(HOODIES[_rng.randi() % HOODIES.size()])
	m.shape = scoot_shape(_rng.randf())
	m.base = m.shape
	m.corn_look = 16 << (CORN_CAP + posmod(m.shirt.to_rgba32(), 3))
	m.wheelie = m.shape == SC_SOLO and _rng.randf() < SCOOT_WHEELIE


## The mob goes when it is far from the view or has been out MOB_LIFE s (the ones in sight stay).
func _keep_mob(eye: Vector2) -> void:
	if _mob.is_empty():
		return
	var old := t - _mob_t > MOB_LIFE
	for i in range(_mob.size() - 1, -1, -1):
		var m: Mover = _mob[i]
		if m.corn_crash != null:
			continue
		var ended := m.gang_ride != null and (m.s >= m.length - 2.0 or (_gang_stop < INF and m.go < 0.1))
		if m.p2.distance_to(eye) > (GANG_KEEP if m.gang_ride != null else NEAR_R) or ((old or ended or m.v <= 0.0) and not _seen(m)):
			_mob.remove_at(i)
			_full = true
	if _mob.is_empty():
		_mob_next.clear()


## The Kukuryźnik Mob: MOB_N riders in a column on one road's kerb MOB_R m from the view, the
## first one's line; KEBAB FM hears of it. No road found: it tries again in 20 s.
func _start_mob(eye: Vector2) -> void:
	_mob_t = t - MOB_EVERY + 20.0
	if not _room_for(MOB):
		return
	var n := _rng.randi_range(MOB_N.x, MOB_N.y)
	var span := (n - 1) * MOB_GAP_M
	var lead: Mover = null
	for k in 6:
		lead = _spawn_kerb(eye, "scoot", MOB_R)
		if lead != null and lead.length >= span + 6.0:
			break
		lead = null
	if lead == null:
		return
	_mob_next.clear()
	lead.s = _rng.randf_range(span, lead.length)
	var v := _rng.randf_range(SCOOT_V.x, SCOOT_V.y)
	for k in n:
		var m := lead if k == 0 else Mover.new()
		if k > 0:
			m.kind = "scoot"
			m.kd = SCOOT_K
			m.pset = "kerb"
			_dress_scoot(m)
			_kerb_path(m, lead.ke, Vector2.INF, 0.0)
			m.s = lead.s - k * MOB_GAP_M
			m.off = 0.3 if k % 2 == 0 else -0.3  # left, right: each one shows past the one behind
			m.want_off = m.off
		m.v = v
		m.mob = true
		_place_mover(m)
		m.trailed = false
		_trail(m, 0.0)
		_mob.append(m)
		if _seen(m):
			_mob.clear()  # not in front of the driver: another road in 20 s
			return
	_announce_mob(lead)


## The focused test may stage a visible gang. The street's own birth always uses the view test.
func _gang_tick_road(vp: Vector3, car2: Vector2, cv: Vector2, yaw: float, kmh: float, dt: float) -> void:
	var forced := not _gang_now.is_empty()
	if forced:
		if t < _gang_test_at:
			return
		for m in _mob:
			if m.corn_crash != null:
				return
		_mob.clear()
		_full = true
	else:
		if kmh <= Rules.PACING_SPEED * 3.6:
			return
		_gang_drive += dt
		if not _mob.is_empty() or t < _gang_try_at or not mob_due(_gang_drive, 0.0, _hour) or not _room_for(MOB):
			return
		_gang_try_at = t + 5.0
	var fwd := Vector2(-sin(yaw), -cos(yaw))
	if cv.length_squared() > 4.0:
		fwd = cv.normalized()
	var toward := _gang_now == "toward" if forced else _gang_toward
	var n := _rng.randi_range(GANG_N.x, GANG_N.y)
	var speed := 4.9
	if not toward and (not forced or kmh > 14.0):
		speed = clampf(kmh / 3.6 - 1.3, 0.8, 6.0)
	var tries: Array[float] = [45.0]
	if not forced:
		tries = [68.0, 82.0, 96.0, 110.0, 124.0]
		# A straight street shows all of those: the last try is past what this graphics level draws clearly.
		if is_instance_valid(view) and view is Traffic:
			var town := view as Traffic
			var clear := (town.view_centre + town.view_ahead * town.birth_front - car2).dot(fwd) + GANG_BEYOND
			if clear > 124.0:
				tries.append(clear)
	for dist in tries:
		var hit := graph.snap(car2 + fwd * dist, 21.0, fwd, false, true, true, true, vp.y)
		var pace := speed
		if not toward and dist > 100.0:
			# Far ahead they ride slower, so the car is with them in about 25 s.
			pace = minf(speed, maxf(3.0, kmh / 3.6 - (dist - 40.0) / 25.0))
		if not hit.is_empty() and _birth_gang(int(hit[0]), float(hit[2]), n, pace, toward, forced):
			_gang_drive = 0.0
			_gang_toward = not toward
			_gang_test_at = t + GANG_TEST_EVERY
			return
	if forced:
		_gang_test_at = t + TICK


## Put the cast on a shared route and reject the whole birth if even its tail is visible.
func _birth_gang(edge: int, at_s: float, n: int, speed: float, toward: bool, forced: bool) -> bool:
	if not _mob.is_empty():
		return false
	var path := Mover.new()
	var offset := graph.lane_offset(edge, graph.e_lanes[edge] - 1) + graph.e_lw[edge] * 0.5 - KERB_IN
	var centre := graph.point_at(edge, at_s, offset)
	_gang_route(path, edge, toward)
	var start := 0.0
	var nearest := INF
	for k in path.pts.size() - 1:
		var q := Geometry2D.get_closest_point_to_segment(centre, path.pts[k], path.pts[k + 1])
		var gap := q.distance_squared_to(centre)
		if gap < nearest:
			nearest = gap
			start = path.cum[k] + q.distance_to(path.pts[k])
	var span := (n - 1) * GANG_SPACING * 0.5
	if path.length < 2.0 * span + 9.0:
		return false
	start = clampf(start, span + 1.0, path.length - span - 7.0)
	if _gang_works(path, start - span, start + span + GANG_WORKS_LOOK) < INF:
		return false
	var duos := _rng.randi_range(1, 2)
	for k in n:
		var m := Mover.new()
		_dress_scoot(m)
		m.kind = "scoot"
		m.kd = SCOOT_K
		m.pset = "kerb"
		m.ke = edge
		m.mob = true
		m.cached = true
		m.pts = path.pts
		m.cum = path.cum
		m.h = path.h
		m.length = path.length
		m.s = start + span - k * GANG_SPACING
		m.v = speed
		m.go = speed
		m.shape = SC_DUO if k > 0 and k <= duos else SC_SOLO
		m.base = m.shape
		m.wheelie = k == 0
		var r := GangRide.new()
		r.rate = TAU / _rng.randf_range(2.5, 4.5)
		r.amplitude = minf(0.9, 1.78 / (r.rate * r.rate))
		r.phase = _rng.randf_range(0.0, TAU)
		r.lane = GANG_IN * (1.0 if toward else -1.0)
		r.circle_side = 1.0 if toward else -1.0
		r.toward = toward
		r.circle_wait = _rng.randf_range(7.0, 13.0) if k == n - 1 else INF
		m.gang_ride = r
		m.off = _gang_offset(r)
		_place_mover(m)
		r.velocity = m.udir * speed + Vector2(-m.udir.y, m.udir.x) * _gang_side_speed(r)
		m.trailed = true
		m.b2 = m.p2
		m.b3 = m.p3
		m.byaw = atan2(-r.velocity.x, -r.velocity.y)
		if (not forced and _born_seen(m.p3)) or not _gang_space(m.p3) or _in_town_car(m.b3):
			_mob.clear()
			return false
		_mob.append(m)
	_announce_mob(_mob[0])
	return true


## Would a rider born here show? Up to the depth where this graphics level still draws clearly, as for cars.
func _born_seen(at: Vector3) -> bool:
	if is_instance_valid(view) and view is Traffic:
		return (view as Traffic).birth_visible(at, 1.8, 1.0)
	return on_screen.is_valid() and bool(on_screen.call(at, 1.8))


func _in_town_car(at: Vector3) -> bool:
	if not is_instance_valid(view) or view is not Traffic:
		return false
	for d in (view as Traffic).cars_out():
		if d.pos.distance_to(at) < d.length * 0.5 + 1.5:
			return true
	return false


## Keep the car's kerb in both directions. Where the street bends sharply or ends, brake before it.
func _gang_route(path: Mover, edge: int, toward: bool) -> void:
	var g := graph
	var part := Mover.new()
	var route := PackedInt32Array()
	var e := edge
	var run := 0.0
	while e >= 0 and run < 320.0 and route.size() < 16 and not route.has(e):
		route.append(e)
		_kerb_path(part, e, Vector2.INF, 0.0)
		for k in part.pts.size():
			var j := part.pts.size() - 1 - k if toward else k
			var q := part.pts[j]
			if not path.pts.is_empty():
				var dist := q.distance_to(path.pts[-1])
				if dist < 0.05:
					continue
				run += dist
			path.pts.append(q)
			path.h.append(part.h[j])
			path.cum.append(run)
		var node := g.e_a[e] if toward else g.e_b[e]
		var way := g.direction(e, g.e_s0[e] if toward else g.e_s1[e])
		var best := -1
		var best_dot := 0.96
		for f: int in g.node_in[node] if toward else g.node_out[node]:
			if g.e_tn[f] >= 0 or g.e_bridge[f] != 0 or g.e_access[f] != 0 or g.e_class[f] > 2:
				continue
			var end := g.e_s1[f] if toward else g.e_s0[f]
			var dot := g.direction(f, end).dot(way)
			var kerb := g.lane_offset(f, g.e_lanes[f] - 1) + g.e_lw[f] * 0.5 - KERB_IN
			var q := g.point_at(f, end, kerb)
			if dot > best_dot and q.distance_to(path.pts[-1]) < 9.0:
				var at := Vector3(q.x, g.height(f, end), q.y)
				var from := Vector3(path.pts[-1].x, path.h[-1], path.pts[-1].y)
				if Pedestrians.dive_clear(map, from, at, 0.8):
					best = f
					best_dot = dot
		e = best
	path.length = run


static func _gang_offset(r: GangRide) -> float:
	return r.lane + r.amplitude * sin(r.rate * r.clock + r.phase)


static func _gang_side_speed(r: GangRide) -> float:
	return r.amplitude * r.rate * cos(r.rate * r.clock + r.phase)


## Catch up and fall back by changing each rider's desired pace, not by snapping his spacing.
func _gang_ride_step(m: Mover, dt: float, car2 := Vector2.INF) -> bool:
	var r := m.gang_ride
	if r.bowl > 0.0:
		r.bowl = maxf(0.0, r.bowl - dt)
		if r.bowl <= 0.0:
			return true
	r.brake = maxf(0.0, r.brake - dt)
	r.clock += dt
	if r.circle_angle >= 0.0:
		_gang_circle(m, dt)
		return false
	var left := maxf(0.0, m.length - m.s - 1.3)
	if _gang_stop < INF and m.s < _gang_stop + GANG_WORKS_ROOM:
		left = minf(left, maxf(0.0, _gang_queue_end(m) - m.s))
	# Ease the pace toward the end of the checked kerb. Look through a joint before steering.
	var pulse := minf(1.18, m.v * 0.35) * sin(0.62 * r.clock + r.phase)
	var want := minf(m.v + pulse, sqrt(left * 2.8))
	if r.brake > 0.0:
		want = minf(want, 0.9)
	if r.circle_wait <= r.clock and _gang_circle_busy(m):
		r.circle_wait = r.clock + 2.0
	if r.circle_wait <= r.clock and left > 14.0:
		var tangent := atan2(-m.udir.x, -m.udir.y)
		if m.pace() < 0.1 and r.velocity.length() < 0.068 and absf(angle_difference(m.byaw, tangent)) < 0.04:
			if _gang_circle_clear(m):
				r.circle_angle = 0.0
				r.circle_t = 0.0
				r.circle_face = m.byaw
				m.b2 += r.velocity * (0.5 * dt)
				m.b3 = Vector3(m.b2.x, m.p3.y, m.b2.y)
				r.circle_from = m.b2
				r.velocity = Vector2.ZERO
				r.circle_wait = r.clock + GANG_CIRCLE_T + _rng.randf_range(11.0, 19.0)
				return false
			r.circle_wait = r.clock + 5.0
		else:
			want = 0.0
	var dir := m.udir
	m.go = move_toward(m.go, want, 1.55 * dt)
	m.s = minf(m.length, m.s + m.go * dt)
	var weave := clampf(want / 1.7, 0.0, 1.0)
	var old_off := m.off
	m.off = lerpf(r.lane, _gang_offset(r), weave)
	var side_v := _gang_side_speed(r) * weave
	var round_car := _gang_round_car(m, car2, old_off)
	if round_car != 0.0:
		m.off += round_car
		side_v = clampf((m.off - old_off) / dt, -2.0, 2.0)
	# Most steps are along the same road segment. Its cached origin keeps drift out of the weave.
	if m.fast and m.s <= m.cb:
		var dist := m.s - m.ca
		var p := m.pts[m.k] + m.udir * dist + Vector2(-m.udir.y, m.udir.x) * m.off
		m.p2 = p
		m.p3 = Vector3(p.x, m.h[m.k] + m.dy * dist, p.y)
	else:
		_place_mover(m)
	var side := Vector2(-m.udir.y, m.udir.x)
	var target := (dir + m.udir).normalized() * m.go + side * side_v
	# Apart, so that a rider who is far behind his place still keeps to his line.
	var miss := m.p2 - m.b2 - target * dt
	target += (m.udir * clampf(miss.dot(m.udir), -1.2, 1.2) + side * clampf(miss.dot(side), -1.2, 1.2)) * 1.5
	var next_velocity := r.velocity.move_toward(target, GANG_ACC * dt)
	m.b2 += (r.velocity + next_velocity) * (0.5 * dt)
	r.velocity = next_velocity
	var way := r.velocity
	if want <= 0.0 and m.go < 0.5:
		way = m.udir
	if way.length_squared() > 0.01:
		m.byaw = rotate_toward(m.byaw, atan2(-way.x, -way.y), GANG_TURN * dt)
	r.lean = move_toward(r.lean, clampf(side_v * deg_to_rad(9.0), -PI / 15.0, PI / 15.0), 0.9 * dt)
	m.b3 = Vector3(m.b2.x, m.p3.y, m.b2.y)
	return false


## How far to lean out towards the pavement (m) round the town's cars, and round the player's while it
## stands or crawls. One that drives is the rider's own bad luck: that is a hit.
func _gang_round_car(m: Mover, car2: Vector2, was_off: float) -> float:
	# The pavement is on the other side of the kerb from his lane.
	var out := -signf(m.gang_ride.lane)
	var lean := 0.0
	if car2 != Vector2.INF and _car_kmh < BUMP_KMH and absf(m.p3.y - _car_level) <= Pedestrians.DIVE_LEVEL:
		lean = _gang_lean(m, car2, _car_v, _car_half, GANG_CLEAR, was_off, out)
	for d in _gang_cars:
		if absf(m.p3.y - d.pos.y) <= Pedestrians.DIVE_LEVEL:
			var way := Vector2(-sin(d.yaw), -cos(d.yaw))
			lean = maxf(lean, _gang_lean(m, Vector2(d.pos.x, d.pos.z), way * d.v, Vector2(d.size.x, d.length) * 0.5,
					GANG_TOWN_CLEAR, was_off, out))
	return out * lean


## The lean for one car: it starts about two seconds before they meet and is whole before they do.
func _gang_lean(m: Mover, at: Vector2, velocity: Vector2, half: Vector2, clear: float, was_off: float, out: float) -> float:
	var along := (at - m.b2).dot(m.udir)
	var ahead := absf(along) - half.y
	var closing := maxf(0.0, (m.go - velocity.dot(m.udir)) * signf(along))
	var look := maxf(GANG_LOOK, closing * 2.4)
	if ahead > look:
		return 0.0
	var side := Vector2(-m.udir.y, m.udir.x)
	var need := (at - m.p2 + side * was_off).dot(side) * out + half.x + clear - m.off * out
	if need <= 0.0 or need > GANG_LEAN_OUT:
		return 0.0
	# He rides a little inside his line on a bend: that much more.
	need += clampf((m.p2 - m.b2).dot(side) * out, 0.0, 0.6)
	return need * smoothstep(look, 2.0 + closing * 0.7, ahead)


## The town's cars that can meet the gang in this step: those on its street, near it.
func _find_gang_cars() -> void:
	_gang_cars.clear()
	if _mob.is_empty() or _mob[0].gang_ride == null or not is_instance_valid(view) or view is not Traffic:
		return
	var town: Traffic = view
	for d in town.cars_out():
		if d.ghost:
			continue
		# Seen from each rider: on a bend the first one's straight ahead misses the cars beside the last.
		for m in _mob:
			var rel := Vector2(d.pos.x, d.pos.z) - m.b2
			if absf(rel.x) < GANG_CARS_R and absf(rel.y) < GANG_CARS_R and absf(rel.cross(m.udir)) < 8.0:
				_gang_cars.append(d)
				break


## Traffic brakes for a rider who is still in a car's way (one in his circle, one on the ground).
func _publish_gang() -> void:
	if not is_instance_valid(view) or view is not Traffic:
		return
	var town: Traffic = view
	town.street_riders.clear()
	town.street_rider_v.clear()
	for m in _mob:
		var c := m.corn_crash
		if m.gang_ride == null:
			continue
		if c == null:
			town.street_riders.append(m.b3)
			town.street_rider_v.append(m.gang_ride.velocity)
		elif c.e >= c.air:
			for part in (3 if m.base == SC_DUO else 2):
				if c.spots[part] != Vector2.ZERO:
					var spot := c.spots[part] + c.aside[part]
					town.street_riders.append(Vector3(spot.x, c.from.y, spot.y))
					town.street_rider_v.append(Vector2.ZERO)
	# The same places keep a car beside them from moving over: a lane change, a taxi that cuts in.
	_gang_slots = _trim_slots(_gang_slots, town.street_riders.size())
	for i in town.street_riders.size():
		var v := town.street_rider_v[i]
		var velocity := Vector3(v.x, 0.0, v.y)
		var yaw := atan2(-v.x, -v.y)
		if i == _gang_slots.size():
			_gang_slots.append(town.add_near_occupant(town.street_riders[i], velocity, yaw, GANG_BODY))
		else:
			town.update_near_occupant(_gang_slots[i], town.street_riders[i], velocity, yaw, GANG_BODY)


## The first metre of the gang's path between two stations that lies in a lane closed by works, or INF.
func _gang_works(path: Mover, from: float, to: float) -> float:
	if graph == null or not graph.any_works():
		return INF
	var k := 0
	var s := maxf(from, 0.0)
	while s <= minf(to, path.length):
		while k < path.pts.size() - 2 and path.cum[k + 1] < s:
			k += 1
		var at := path.pts[k].move_toward(path.pts[k + 1], s - path.cum[k])
		if graph.works_at(at, 0.5):
			return s
		s += 2.0
	return INF


## Works can come up after the gang is out: whoever is still before them stops there, one behind another.
func _look_for_works() -> void:
	_gang_stop = INF
	if _mob.is_empty() or _mob[0].gang_ride == null or not graph.any_works():
		return
	var back := INF
	var front := 0.0
	for m in _mob:
		back = minf(back, m.s)
		front = maxf(front, m.s)
	_gang_stop = _gang_works(_mob[0], back, front + GANG_WORKS_LOOK) - GANG_WORKS_ROOM


func _gang_queue_end(m: Mover) -> float:
	var ahead := 0
	for other in _mob:
		ahead += int(other.s > m.s and other.s < _gang_stop + GANG_WORKS_ROOM)
	return _gang_stop - ahead * GANG_SPACING * 0.7


## A town car stands where he would circle, or would come by before he is done.
func _gang_circle_busy(m: Mover) -> bool:
	var side := Vector2(-m.udir.y, m.udir.x)
	var middle := m.b2 + side * m.gang_ride.circle_side * GANG_CIRCLE_R
	for d in _gang_cars:
		if absf(m.p3.y - d.pos.y) > Pedestrians.DIVE_LEVEL:
			continue
		var way := Vector2(-sin(d.yaw), -cos(d.yaw))
		var rel := middle - Vector2(d.pos.x, d.pos.z)
		var along := rel.dot(way)
		if absf(rel.cross(way)) < d.size.x * 0.5 + GANG_CIRCLE_R + 0.9 and along > -d.length * 0.5 - 2.5 and along < GANG_CIRCLE_ROAD:
			return true
	return false


## Room inward from the kerb for the full circle, including the scooter's nose.
func _gang_circle_clear(m: Mover) -> bool:
	var dir := Vector2(-sin(m.byaw), -cos(m.byaw))
	var arm := Vector2(-dir.y, dir.x) * m.gang_ride.circle_side * GANG_CIRCLE_R
	var middle := m.b2 + arm
	var last := m.b3
	for j in range(1, 9):
		var p := middle - arm.rotated(TAU * j / 8.0)
		var at := Vector3(p.x, m.p3.y, p.y)
		if not _gang_space(at) or not _corn_route_clear(last, at, 0.43):
			return false
		last = at
	return true


func _gang_circle(m: Mover, dt: float) -> void:
	var r := m.gang_ride
	r.circle_t = minf(GANG_CIRCLE_T, r.circle_t + dt)
	var phase := TAU * r.circle_t / GANG_CIRCLE_T
	r.circle_angle = phase - sin(phase)
	var dir := Vector2(-sin(r.circle_face), -cos(r.circle_face))
	var turn := r.circle_side * r.circle_angle
	var arm := Vector2(-dir.y, dir.x) * r.circle_side * GANG_CIRCLE_R
	var speed := (1.0 - cos(phase)) * (TAU / GANG_CIRCLE_T * GANG_CIRCLE_R)
	r.velocity = dir.rotated(turn) * speed
	m.b2 = r.circle_from + arm - arm.rotated(turn)
	m.b3 = Vector3(m.b2.x, m.p3.y, m.b2.y)
	m.byaw = r.circle_face - r.circle_side * r.circle_angle
	r.lean = -r.circle_side * (0.5 - cos(phase) * 0.5) * deg_to_rad(9.0)
	if r.circle_angle >= TAU:
		r.circle_angle = -1.0


func _gang_space(at: Vector3) -> bool:
	if not Pedestrians.dive_clear(map, at, at, 0.8):
		return false
	var q := Vector2(at.x, at.z)
	var cell := Vector2i(floori(q.x / TREE_CELL), floori(q.y / TREE_CELL))
	for x in range(cell.x - 1, cell.x + 2):
		for z in range(cell.y - 1, cell.y + 2):
			var key := Vector2i(x, z)
			if _tree_grid.has(key):
				for tree: Vector2 in _tree_grid[key]:
					if q.distance_squared_to(tree) < 1.2:
						return false
	return true


func _announce_mob(lead: Mover) -> void:
	_mob_t = t
	_full = true
	scoot_mobs += 1
	_stage_moment(MOB, _mob)
	if Exposure.active != null:
		var riders := _mob.duplicate()
		Exposure.pulse(&"city_life", MOB, scoot_mobs, func() -> Array[Vector3]:
			var points: Array[Vector3] = []
			for rider: Mover in riders:
				if rider in _mob and rider.vis:
					points.append(rider.p3)
			return points, MOB_LIFE, false, 0.0, Exposure.Moment.SMALL)
	if lead.gang_ride == null:
		_scoot_say(lead, "mob", false)
	if life_log:
		print("life: the Kukuryznik Mob, %d riders at %.0f, %.0f" % [_mob.size(), lead.p2.x, lead.p2.y])


## The Kukuryźniks' 2 Hz part: the gang at the stands, the mob, the walkers leaping out of their
## way (and a shout), the overtakes, the encounters, KEBAB FM.
func _scoot_tick(eye: Vector2, veh: Array, step: float) -> void:
	var vp: Vector3 = veh[0]
	var ground := vp != Vector3.INF and not bool(veh[2])
	var car2 := Vector2(vp.x, vp.z) if ground else Vector2.INF
	var kmh := float(veh[1]) if ground else 0.0
	var cv := Vector2.ZERO
	if ground and veh.size() > 5 and veh[5] is Vector3:
		cv = Vector2((veh[5] as Vector3).x, (veh[5] as Vector3).z)
	_recency.advance(step, ground and kmh > Rules.PACING_SPEED * 3.6)
	_watch_moment(vp, step)
	_gang_tick(eye, car2, kmh)
	if not _mob.is_empty():
		var lead := _mob[0]
		if lead.gang_ride != null and lead.corn_crash == null and not lead.said \
				and lead.b2.distance_squared_to(car2) < 42.0 * 42.0 and _in_view(lead, vp.y):
			lead.said = true
			_scoot_say(lead, "wrong_way" if lead.gang_ride.toward else "mob", false)
	if _gangs_on and graph != null and ground:
		_gang_tick_road(vp, car2, cv, float(veh[3]), kmh, step)
	elif not _gangs_on and _mob.is_empty() and graph != null and mob_due(t, _mob_t, _hour, false):
		_start_mob(eye)
	for list: Array[Mover] in [_scoots, _mob]:
		for m in list:
			if m.stun > 0.0 or m.corn_crash != null:
				continue
			var dir := m.udir * m.dir
			if walkers != null and m.vis:
				var r := LEAP_R if m.pset == "foot" else LEAP_R_EDGE
				var related := ground and m.p2.distance_squared_to(car2) < 64.0 \
						and absf(m.p3.y - vp.y) <= Pedestrians.DIVE_LEVEL \
						and (m.dodge != DODGE_NONE or m.bump > 0.0 or m.boost > 0.0)
				var n := int(walkers.leap(m.p2 + dir * LEAP_AHEAD, dir, r, related, m.p3.y))
				if n > 0:
					scoot_leaps += n
					var encounter := ""
					if Exposure.active != null:
						var source := "mob-%d" % scoot_mobs if m.mob else str(m.get_instance_id())
						var at := m.p3 - Vector3(dir.x, 0.0, dir.y) * 1.5
						encounter = Exposure.active.record_pulse(&"city_life", &"scooter_walker", source,
								at, Pedestrians.JUMP_T, false, 1.5)
					_shout(m, encounter)
			if ground and m.ke >= 0 and m.gang_ride == null:
				_overtake(m, car2, cv, kmh)
	_enc_t -= step
	if _enc_t <= 0.0:
		_encounter(eye, car2, vp.y if ground else NAN, cv)
	_scoot_radio()


# The beat (road_rules.gd).

func _room_for(kind: StringName) -> bool:
	return _recency.rested(kind) and not (hushed.is_valid() and bool(hushed.call())) \
			and Rules.room_for(false, _recency, Rules.ask(peers))


func _stage_moment(kind: StringName, riders: Array[Mover]) -> void:
	_moment = kind
	_moment_riders = riders.duplicate()
	_recency.reset_action()


## In the player's view, by the traffic's camera test on the player's level when there is one.
func _in_view(m: Mover, player_y: float) -> bool:
	return m.vis and (view == null or is_nan(player_y) or view.moment_visible(m.p3, player_y))


## The staged moment is over for the memory once it was seen or its riders are gone.
func _watch_moment(player: Vector3, step: float) -> void:
	if _moment.is_empty():
		return
	var there := false
	var in_view := false
	var at := Vector2(player.x, player.z)
	for m in _moment_riders:
		if (m.stun > 0.0 and m in _scoots) or m in _mob:
			there = true
			in_view = in_view or _in_view(m, player.y)
	# The radio talks of a gang only once the driver had it in view.
	_seen_mob = _seen_mob or (in_view and _moment == MOB)
	_recency.observe(in_view, step, _moment, at, false)
	if not there or not _recency.needs_observation():
		if _recency.needs_observation():
			_enc_t = minf(_enc_t, ENC_MISSED)
		_moment = &""
		_moment_riders.clear()


func moment_status() -> Dictionary:
	return _recency.status(false, not _moment.is_empty())


## A walker who leapt shouts after the rider (once per SHOUT_GAP s), where he was.
func _shout(m: Mover, encounter: String) -> void:
	if t - _shout_t < SHOUT_GAP:
		return
	_shout_t = t
	scoot_shouts += 1
	if dialogue == null:
		return
	var at := m.p3 - Vector3(m.udir.x, 0.0, m.udir.y) * m.dir * 1.5 + Vector3(0, 2.0, 0)
	var tag := "zone" if _sc_zones.at(m.p2.x, m.p2.y) != "" else ""
	var line: Array = dialogue.say_ambient(at, "", "kukuryznik_walker", tag, 3.5, Color("#f2efe8"), 2.0, tag != "")
	if Exposure.active != null and not line.is_empty():
		Exposure.active.record_line(&"city_life", &"scooter_walker", null, dialogue, at, false, "shout", encounter)


## The overtake (the viral clip of a scooter passing a car at 100): a kerb rider behind the car
## going its way speeds past it and says his line; well past it, the car slow, or the car getting
## away from him before he is past, his own speed.
func _overtake(m: Mover, car2: Vector2, cv: Vector2, kmh: float) -> void:
	var rel := m.p2 - car2
	var d := rel.length()
	var dir := m.udir * m.dir
	var speed := cv.length()
	if m.boost > 0.0:
		var outrun := rel.dot(dir) < 0.0 and speed + OVERTAKE_PLUS * 0.5 > SCOOT_TOP
		if d > OVERTAKE_DROP or kmh < OVERTAKE_KMH * 0.6 or outrun:
			m.v = m.boost
			m.boost = 0.0
			return
		m.v = minf(SCOOT_TOP, speed + OVERTAKE_PLUS)
		if not m.said and rel.dot(dir) > 0.0 and d < 10.0:
			m.said = true
			_scoot_say(m, "overtake", true)
		return
	if speed < 0.5:
		return
	if wants_overtake(kmh, dir.dot(cv / speed), rel.dot(dir) < 0.0, d):
		m.boost = m.v
		m.v = minf(SCOOT_TOP, speed + OVERTAKE_PLUS)
		scoot_overtakes += 1
		_scoot_exposure(m, &"scooter_overtake", 0.0)
		_seen_sc = true
		if life_log:
			print("life: a Kukuryznik overtakes the car at %.0f km/h" % (m.v * 3.6))


## One encounter: a rider in sight ENC_NEAR m from the view (not by the car) wipes out or stops to
## take a call, with his line. None fits, or the street's beat has no room: another look soon.
func _encounter(eye: Vector2, car2: Vector2, player_y := NAN, cv := Vector2.ZERO) -> void:
	var gleba := _rng.randf() < GLEBA_SHARE
	if not _recency.rested(WIPEOUT if gleba else PHONE_STOP):
		gleba = not gleba
	var kind := WIPEOUT if gleba else PHONE_STOP
	if not _room_for(kind):
		_enc_t = ENC_RETRY
		return
	var pick: Mover = null
	var driving := cv.length() > Rules.PACING_SPEED
	var most := ENC_AHEAD if driving else -INF
	for m in _scoots:
		if m.corn_crash != null or m.stun > 0.0 or m.boost > 0.0 or not _in_view(m, player_y):
			continue
		var de := m.p2.distance_to(eye)
		if de < ENC_NEAR.x or de > ENC_NEAR.y:
			continue
		if car2.distance_to(m.p2) < 12.0:
			continue
		# The furthest ahead stays in view the longest; standing, the first one will do.
		var ahead := (m.p2 - car2).dot(cv.normalized()) if driving else 0.0
		if ahead > most:
			most = ahead
			pick = m
	if pick == null:
		_enc_t = ENC_RETRY
		return
	_enc_t = _rng.randf_range(ENC_GAP.x, ENC_GAP.y)
	_stage_moment(kind, [pick])
	pick.stun = GLEBA_T if gleba else MAMA_T
	pick.shape = SC_GLEBA if gleba else SC_PHONE
	pick.wheelie = false
	pick.hop = 0.0
	pick.go = 0.0
	_full = true
	if gleba:
		scoot_glebas += 1
	else:
		scoot_mamas += 1
	_seen_sc = true
	if Exposure.active != null:
		pick.stop_exposure = _scoot_exposure(pick, kind, INF)
	_scoot_say(pick, "gleba" if gleba else "mama", false)
	if life_log:
		print("life: a Kukuryznik %s at %.0f, %.0f" % ["wipes out" if gleba else "takes a call", pick.p2.x, pick.p2.y])


## The gang at the kebab stands near the view at night (gang_on): their spots, written when the
## set changes; the car rolling by slowly gets a line (once per GANG_GAP s).
func _gang_tick(eye: Vector2, car2: Vector2, kmh: float) -> void:
	var list: Array = []
	var sig := 0
	if not stands.is_empty() and pedzik_night(_hour):
		var day := days_now()
		for i in stands.size():
			if not gang_on(i, day, _hour):
				continue
			var at: Vector3 = stands[i][0]
			if eye.distance_to(Vector2(at.x, at.z)) > NEAR_R:
				continue
			for sp: Array in _gang_spots_of(i):
				list.append(sp)
				sig = (sig * 31 + i * 7 + list.size()) % 1000000007
	if sig != _gang_sig or list.size() != _gang.size():
		_gang_sig = sig
		_gang = list
		_full = true
	if car2 == Vector2.INF or kmh > 25.0 or t - _gang_t < GANG_GAP:
		return
	for g: Array in _gang:
		var gp: Vector3 = g[0]
		if Vector2(gp.x, gp.z).distance_to(car2) <= GANG_TALK_R:
			_gang_t = t
			scoot_lines += 1
			if dialogue != null:
				var anchor := gp + Vector3(0, 2.2, 0)
				var line: Array = dialogue.say_reaction(anchor, "", "kukuryznik", "gang", 4.0, SCOOT_BUBBLE, 2.2, true, "kukuryznik_gang")
				if Exposure.active != null and not line.is_empty():
					Exposure.active.record_line(&"city_life", &"gang_line", gp, dialogue, anchor, false, "gang")
			return


## Stand i's gang: GANG_SPOTS beside the kiosk with no roof over them and no lane under them, each
## [at, yaw, hoodie] (worked out once).
func _gang_spots_of(i: int) -> Array:
	if _gang_spots.has(i):
		return _gang_spots[i]
	var at: Vector3 = stands[i][0]
	var yaw: float = stands[i][1]
	var b := Basis(Vector3.UP, yaw)
	var out: Array = []
	for k in GANG_SPOTS.size():
		var o: Vector2 = GANG_SPOTS[k]
		var p3 := at + b * Vector3(o.x, 0.0, o.y)
		if map != null:
			if map.roof_height(p3.x, p3.z) - map.ground_height(p3.x, p3.z) > 1.0:
				continue
			p3.y = map.ground_height(p3.x, p3.z)
		if graph != null and not graph.snap(Vector2(p3.x, p3.z), 1.8).is_empty():
			continue
		out.append([p3, yaw + (0.5 if k % 2 == 0 else -0.5), Color(HOODIES[(i * 3 + k) % HOODIES.size()])])
	_gang_spots[i] = out
	return out


## The pose ends when its timer runs out or the car interrupts the stop.
func _step_scoot_stop(m: Mover, dt: float, interrupted: bool) -> void:
	m.stun = 0.0 if interrupted else maxf(0.0, m.stun - dt)
	if m.stun > 0.0:
		return
	if Exposure.active != null and m.stop_exposure != "":
		var family := WIPEOUT if m.shape == SC_GLEBA else PHONE_STOP
		Exposure.report(&"city_life", family, m.stop_exposure, Exposure.Stage.CLEARED)
		m.stop_exposure = ""
	m.shape = m.base
	_full = true


## A moving rider's action owns its line too. Zero uses the boost flag's real lifetime.
func _scoot_exposure(m: Mover, family: StringName, span: float, provoked := false) -> String:
	if Exposure.active == null:
		return ""
	var anchor := func() -> Variant:
		if (m not in _scoots and m not in _mob) or (span == 0.0 and m.boost <= 0.0):
			return null
		return m.p3 if m.vis else Vector3.INF
	return Exposure.active.record_pulse(&"city_life", family, m.get_instance_id(), anchor,
			span if span > 0.0 else INF, provoked, 0.0,
			Exposure.Moment.SMALL if family in [WIPEOUT, PHONE_STOP] else Exposure.Moment.BACKGROUND)


## A Kukuryźnik's line over his head (`reaction`: to the player, else ambient chatter).
func _scoot_say(m: Mover, tag: String, reaction: bool, passenger := false) -> bool:
	scoot_lines += 1
	if dialogue == null:
		return false
	var anchor := func() -> Vector3:
		var c := m.corn_crash
		var at := m.b3 if m.trailed else m.p3
		if c != null:
			at = c.passenger_at if passenger else c.speaker
		return at + Vector3.UP * 2.2
	if reaction:
		return _was_said(dialogue.say_reaction(anchor, "", "kukuryznik", tag, 3.5, SCOOT_BUBBLE, 2.2, true, "kukuryznik_" + tag))
	return _was_said(dialogue.say_ambient(anchor, "", "kukuryznik", tag, 4.0, SCOOT_BUBBLE, 2.2, true))


static func _was_said(line: Variant) -> bool:
	return line is Array and not (line as Array).is_empty()


## KEBAB FM's host on the Kukuryźniks (radio_host "kukuryznik", the mob's own "kukuryznik_mob"),
## once one was seen by the car, at most every SC_RADIO_GAP s, with the radio on.
func _scoot_radio() -> void:
	if dialogue == null or not (_seen_sc or _seen_mob):
		return
	var r: Node = radio if radio != null else dialogue.get("radio")
	if r == null or t - _sc_radio_t < SC_RADIO_GAP or int(r.get("station")) < 0:
		return
	var tag := "kukuryznik_mob" if _seen_mob else "kukuryznik"
	var l: Array = dialogue.line("radio_host", tag, true)
	if l.is_empty() or dialogue.notes(l).get("only", "") != tag:
		return
	_sc_radio_t = t
	_seen_sc = false
	_seen_mob = false
	scoot_radio += 1
	dialogue.broadcast(r, l)


## Every Kukuryźnik instance: the riders, the mob, then the gang (standing, phone in hand).
func _write_scoots() -> void:
	_sc_moved = false
	var n := 0
	var box := AABB()
	for j in _scoots.size() + _mob.size():
		var m := _scoots[j] if j < _scoots.size() else _mob[j - _scoots.size()]
		var sp := _corn_part(_sc_buf, n, m, 0) if m.corn_crash != null else _put_rider(_sc_buf, n, m, true)
		box = AABB(sp, Vector3.ZERO) if n == 0 else box.expand(sp)
		n += 1
	for g: Array in _gang:
		if n >= (KUK_CAP - _corn_crashes * 2 if _gangs_on else 14):
			break
		put_scoot(_sc_buf, n, g[0], float(g[1]), g[2], SC_PHONE + (16 << (CORN_CAP + n % 3)), false)
		box = AABB(g[0], Vector3.ZERO) if n == 0 else box.expand(g[0])
		n += 1
	if _corn_crashes > 0:
		for j in _scoots.size() + _mob.size():
			var m := _scoots[j] if j < _scoots.size() else _mob[j - _scoots.size()]
			if m.corn_crash == null:
				continue
			box = box.expand(_corn_part(_sc_buf, n, m, 1))
			n += 1
			if m.base == SC_DUO:
				box = box.expand(_corn_part(_sc_buf, n, m, 2))
				n += 1
	_sc_box = box
	_sc_mm.visible_instance_count = n
	if n > 0:
		_glide(_sc_mm, _sc_buf)
		_sc_mm.custom_aabb = box.grow(1.5).expand(box.end + Vector3(0, 2.4, 0))
	_sc_mmi.visible = n > 0


## The car's existing sweep starts the gag, on its own level only.
func _scoot_hit(m: Mover, car2: Vector2, has_car: bool) -> bool:
	var at := m.b3 if m.gang_ride != null else m.p3
	var rel := Vector2(at.x, at.z) - car2
	return has_car and t - m.bump_t > GANG_AGAIN and rel.length_squared() < _reach2 \
			and absf(at.y - _car_level) <= Pedestrians.DIVE_LEVEL and bumped(rel, _car_v, _car_kmh, _car_half)


## Down on the ground or on the way back to the scooter they can be hit again.
func _corn_hit(c: CornCrash, car2: Vector2, has_car: bool) -> bool:
	if not has_car or c.e < c.air + CORN_SLIDE or absf(c.from.y - _car_level) > Pedestrians.DIVE_LEVEL:
		return false
	return bumped(Vector2(c.speaker.x, c.speaker.z) - car2, _car_v, _car_kmh, _car_half) \
			or (c.passenger_at != Vector3.ZERO and bumped(Vector2(c.passenger_at.x, c.passenger_at.z) - car2, _car_v, _car_kmh, _car_half))


static func corn_height(kmh: float) -> float:
	return lerpf(0.8, 2.4, clampf(inverse_lerp(BUMP_KMH, 70.0, kmh), 0.0, 1.0))


static func corn_range(kmh: float) -> float:
	return lerpf(2.2, 9.0, clampf(inverse_lerp(BUMP_KMH, 70.0, kmh), 0.0, 1.0))


func _corn_ground(at: Vector3) -> Vector3:
	if map != null:
		# These are kerbs and footways, so the deck is already in the launch height.
		var launch_ground: float = map.ground_height(at.x, at.z)
		if absf(launch_ground - at.y) < 0.9:
			at.y = launch_ground
	return at


## Plan the landing and the slide together. Both the roof grid and the bike's wall sweep see the low route.
func _corn_end(from: Vector3, delta: Vector2, reach: float) -> Vector3:
	var at := from
	for k in 7:
		at = _corn_ground(from + Vector3(delta.x, 0.0, delta.y))
		if _corn_route_clear(from, at, reach) and _gang_space(at) \
				and (map == null or not map.has_method("in_water") or not map.in_water(at.x, at.z, at.y + 0.1)):
			return at
		delta *= 0.58
	return from


## Where the others of the gang lie, sit or will land (x, z), and the room less that it needs (y): a
## scooter's bar takes less than a body.
func _corn_taken(m: Mover) -> PackedVector3Array:
	var taken := PackedVector3Array()
	for other in _mob:
		var c := other.corn_crash
		if other == m or c == null:
			continue
		_corn_lies(taken, c.slide, _corn_legs(c, c.twist.y))
		_corn_lies(taken, c.bike, c.bar)
		if other.base == SC_DUO:
			_corn_lies(taken, c.slide2, _corn_legs(c, c.twist.z))
	return taken


## From a sitter's feet to his middle.
static func _corn_legs(c: CornCrash, twist: float) -> Vector3:
	return Vector3(sin(c.face + twist), 0.0, cos(c.face + twist)) * CORN_LEGS


static func _corn_lies(taken: PackedVector3Array, at: Vector3, bar: Vector3) -> void:
	taken.append(Vector3(at.x, 0.0, at.z))
	if bar != Vector3.ZERO:
		taken.append(Vector3(at.x - bar.x, CORN_BAR_LESS, at.z - bar.z))


## The end of a flight where nobody lies yet, else the roomiest one tried; it joins `taken`. A scooter
## (`bar`: from its middle to its wheels' end; for a sitter from his feet to his middle) also keeps its
## ends out of a wall or a fence beside it: the flight's own wall test looks only ahead.
func _corn_spot(from: Vector3, delta: Vector2, reach: float, taken: PackedVector3Array, bar: Vector3, walls := false) -> Vector3:
	var best := from
	var room := -1.0
	# The side of the car's lane they fly to: nobody comes to rest in the lane or right beside it.
	var at3: Vector3 = vehicle.call()[0] if vehicle.is_valid() and _car_v != Vector2.ZERO else Vector3.INF
	var car := Vector2(at3.x, at3.z) if at3 != Vector3.INF else Vector2.INF
	var side := Vector2(-_car_v.y, _car_v.x).normalized()
	if side.dot(delta) < 0.0:
		side = -side
	for how: Vector2 in CORN_TRIES:
		var at := _corn_end(from, delta.rotated(how.x) * how.y, reach)
		var stuck := false
		if walls and map != null and is_inside_tree():
			# The grips (at the front, across), the front wheel and the tail; a second look after the push.
			var front := Vector3.UP.cross(bar).normalized()
			for out: Vector3 in [bar * -1.1 + front * 0.6, bar * 0.7 + front * 0.7, bar * 0.7 - front * 0.7]:
				at -= out * _corn_into(at, out)
			for out: Vector3 in [bar * -1.1 + front * 0.6, bar * 0.7 + front * 0.7, bar * 0.7 - front * 0.7]:
				if _corn_into(at, out) > 0.02:
					stuck = true
		var near := INF if car == Vector2.INF else (Vector2(at.x, at.z) - car).dot(side) - _car_half.x + CORN_ROOM - CORN_BAR
		for other in taken:
			near = minf(near, Vector2(other.x - at.x, other.z - at.z).length() + other.y)
			if bar != Vector3.ZERO:
				near = minf(near, Vector2(other.x - at.x + bar.x, other.z - at.z + bar.z).length() + other.y + CORN_BAR_LESS)
		if stuck:
			near = 0.0
		if near > room:
			best = at
			room = near
		if near >= CORN_ROOM:
			break
	_corn_lies(taken, best, bar)
	return best


## The share of `out`, from a scooter's middle to one of its ends, that lies behind a wall or a fence.
func _corn_into(at: Vector3, out: Vector3) -> float:
	var hit := BikeRiders.wall_hit(get_world_3d().direct_space_state, at + Vector3.UP * 0.45, at + out + Vector3.UP * 0.45, 0.0)
	return 0.0 if hit.is_empty() else 1.0 - Vector2(hit.position.x - at.x, hit.position.z - at.z).length() / Vector2(out.x, out.z).length()


func _corn_route_clear(from: Vector3, to: Vector3, reach: float) -> bool:
	return Pedestrians.dive_clear(map, from, to, reach) \
			and (map == null or not is_inside_tree() or from.distance_squared_to(to) < 0.0001
				or BikeRiders.wall_hit(get_world_3d().direct_space_state, from + Vector3.UP * 0.45, to + Vector3.UP * 0.45, reach).is_empty())


## The two trajectories diverge on the same side of the car's path, so neither lands in the lane it sweeps.
func _corn_launch(m: Mover, source: Vector2, kmh: float, bowling: bool) -> void:
	var c := CornCrash.new()
	var before := m.corn_crash
	m.corn_crash = c
	if before == null:
		_corn_crashes += 1
	m.bump_t = t
	m.wheelie = false
	m.hop = 0.0
	if m.boost > 0.0:
		m.v = m.boost
		m.boost = 0.0
	if m.gang_ride != null:
		m.gang_ride.circle_angle = -1.0
		m.gang_ride.bowl = 0.0
	c.from = m.b3 if m.trailed else m.p3
	c.home = c.from
	if before != null:
		# Hit again: each flies from where he is now, and they still ride off from the same place.
		c.from = _corn_ground(Vector3(before.speaker.x, before.from.y, before.speaker.z))
		c.home = before.home
	c.bike_from = c.from if before == null else before.bike_at
	c.bike_down = before != null and before.e < before.fist_at
	c.words = "bowling" if bowling else "fly_apart"
	c.speaker = c.from
	c.corner = c.from
	var forward := _car_v.normalized() if _car_v.length_squared() > 0.1 else m.udir * m.dir
	var right := Vector2(-forward.y, forward.x)
	var beside := (Vector2(c.from.x, c.from.z) - source).dot(right)
	if beside < 0.0:
		right = -right
	# The pavement side, where no traffic drives through them, unless the car is between it and him.
	if m.gang_ride != null and (bowling or absf(beside) < _car_half.x + 0.2):
		var pavement := Vector2(-m.udir.y, m.udir.x) * -signf(m.gang_ride.lane)
		if pavement.dot(right) < 0.0:
			right = -right
	var dist := corn_range(kmh)
	c.height = corn_height(kmh)
	c.up = sqrt(2.0 * CORN_GRAVITY * c.height)
	c.air = BikeRiders.arc_time(c.up, CORN_GRAVITY)
	c.turn = -TAU if kmh < 43.0 else -2.0 * TAU
	c.sit = _rng.randf_range(1.0, 1.5)
	var way := (right + forward * 0.37).normalized()
	c.face = atan2(-way.x, -way.y)
	c.front = Basis(Vector3.UP, c.face)
	c.air_face = c.front
	c.yaw = m.byaw
	c.side = Vector3(cos(c.yaw), 0.0, -sin(c.yaw)) * 0.37
	c.deck = Basis(Vector3.UP, c.yaw)
	# No two lie or sit alike; the place itself decides, so no roll of the dice moves.
	c.twist = Vector3(sin(c.from.x * 7.3 + c.from.z * 4.1), sin(c.from.x * 3.7 - c.from.z * 5.9), sin(c.from.x * 5.1 + c.from.z * 6.7)) * CORN_TWIST
	c.bar = Vector3(cos(c.yaw + c.twist.x), 0.0, -sin(c.yaw + c.twist.x)) * CORN_BAR
	c.fallen = Basis(Vector3.UP, c.yaw + c.twist.x) * Basis(Vector3.BACK, 1.42)
	c.fallen_shift = _corn_deck_shift(c.fallen, 0.0)
	var taken := _corn_taken(m)
	c.slide = _corn_spot(c.from, way * dist, 0.64, taken, _corn_legs(c, c.twist.y))
	c.rider = c.from.lerp(c.slide, 0.91)
	var bike_way := (right - forward * 0.40).normalized()
	c.bike = _corn_spot(c.bike_from, bike_way * maxf(2.02, 0.92 * dist), 0.52, taken, c.bar, true)
	c.rider_goal = c.bike - c.side
	if not _corn_route_clear(c.bike, c.rider_goal, 0.28):
		c.rider_goal = c.bike
	var far := c.slide.distance_to(c.rider_goal)
	if not _corn_route_clear(c.slide, c.rider_goal, 0.38):
		var first := c.slide.distance_to(c.from)
		far = first + c.from.distance_to(c.rider_goal)
		c.rider_via = first / maxf(0.01, far)
	if m.base == SC_DUO:
		var other := c.from + Vector3(-c.side.z, 0.0, c.side.x) * (0.43 / 0.37)
		if before != null:
			other = _corn_ground(Vector3(before.passenger_at.x, before.from.y, before.passenger_at.z))
		c.from2 = other
		c.corner2 = other
		c.slide2 = _corn_spot(other, (right + forward * 0.73).normalized() * dist, 0.64, taken, _corn_legs(c, c.twist.z))
		c.pillion = other.lerp(c.slide2, 0.91)
		c.passenger_goal = c.bike + c.side
		if not _corn_route_clear(c.bike, c.passenger_goal, 0.28):
			c.passenger_goal = c.bike
		var length := c.slide2.distance_to(c.passenger_goal)
		if not _corn_route_clear(c.slide2, c.passenger_goal, 0.38):
			var first := c.slide2.distance_to(other)
			length = first + other.distance_to(c.passenger_goal)
			c.passenger_via = first / maxf(0.01, length)
		far = maxf(far, length)
	c.stand_at = _corn_stand(c)
	# While he still sits: once he runs back past the car his bubble would be behind the driver.
	c.say_at = c.air + CORN_SLIDE + 0.15
	c.come = c.bike.distance_to(c.home) / CORN_RUN_V
	# Around a wall they use the launch point as a waypoint and hurry on the longer return.
	c.run = clampf(far / CORN_RUN_V, 0.20, maxf(0.20, 7.6 - c.stand_at - CORN_FIST_T - c.come))
	_corn_times(c)
	m.go = 0.0
	if m.gang_ride != null:
		m.gang_ride.velocity = Vector2.ZERO
		_corn_bowl(m, kmh)
	if not bowling:
		bumps += 1
	_seen_sc = true
	_scoot_exposure(m, &"scooter_bump", c.done_at, not bowling)


## One queued fall per launch. The others brake while the next rider is catching up to the gag.
func _corn_bowl(m: Mover, kmh: float) -> void:
	var best: Mover = null
	var near := CORN_BOWL_R2
	for other in _mob:
		var r := other.gang_ride
		if other == m or r == null or other.corn_crash != null or t - other.bump_t <= BUMP_AGAIN:
			continue
		var d := m.b2.distance_squared_to(other.b2)
		if d <= CORN_BOWL_R2:
			r.brake = 0.72
			if d < near and r.bowl <= 0.0:
				best = other
				near = d
	if best != null:
		best.gang_ride.bowl = CORN_BOWL_DELAY
		best.gang_ride.bowl_from = m.b2
		best.gang_ride.bowl_kmh = kmh


static func _corn_times(c: CornCrash) -> void:
	c.fist_at = c.stand_at + c.run
	c.back_at = c.fist_at + CORN_FIST_T
	c.done_at = c.back_at + c.come


static func _corn_stand(c: CornCrash) -> float:
	return c.air + CORN_SLIDE + c.sit + CORN_RISE


func _corn_step(m: Mover, dt: float, car2: Vector2, ahead: Vector2) -> void:
	var c := m.corn_crash
	c.e += dt
	if c.e < c.air:
		c.flight_share = c.e / c.air
		c.lift = BikeRiders.arc_lift(c.e, c.up, CORN_GRAVITY)
		var u := minf(c.flight_share / BikeRiders.TURN_DONE, 1.0)
		c.air_face = c.front * Basis(Vector3.RIGHT, BikeRiders.flight_pitch(c.turn, u))
		c.air_cork = sin(PI * u)
	else:
		c.flight_share = 1.0
		c.lift = 0.0
	if c.e >= c.say_at and not c.shouted:
		# Another bubble may be up: he tries again until he rides off.
		c.say_at = c.e + 0.5
		c.shouted = _scoot_say(m, c.words, true, m.base == SC_DUO and c.e >= c.fist_at)
	if c.e >= c.stand_at and c.e - dt < c.stand_at:
		_corn_round_car(m, c, car2)
	if c.e >= c.air:
		_corn_aside(m, c, dt, car2)
	if c.e >= c.back_at and not c.home_checked:
		c.home_checked = true
		_corn_clear_home(m, c, car2)
	if c.e < c.done_at:
		return
	m.corn_crash = null
	_corn_crashes -= 1
	m.bump_t = t
	m.b2 = Vector2(c.home.x, c.home.z) + c.aside[0]
	m.b3 = Vector3(m.b2.x, c.home.y, m.b2.y)
	m.trailed = true
	if m.gang_ride == null and car2 != Vector2.INF and m.b2.distance_squared_to(car2) < _reach2:
		_clear_mover(m, SCOOT_K, car2, ahead)
		_trail(m, dt, car2, ahead)


## The car stopped between him and his scooter: he runs round its nearer end.
func _corn_round_car(m: Mover, c: CornCrash, car2: Vector2) -> void:
	if car2 == Vector2.INF or _car_kmh >= BUMP_KMH:
		return
	var longest := 0.0
	for passenger: bool in ([false, true] if m.base == SC_DUO else [false]):
		var from := c.slide2 if passenger else c.slide
		var goal := c.passenger_goal if passenger else c.rider_goal
		if (c.passenger_via if passenger else c.rider_via) > 0.0:
			continue
		var side := Vector2(-_car_way.y, _car_way.x)
		var a := Vector2(from.x, from.z) - car2
		var b := Vector2(goal.x, goal.z) - car2
		if a.dot(side) * b.dot(side) >= 0.0:
			continue
		var along := lerpf(a.dot(_car_way), b.dot(_car_way), absf(a.dot(side)) / (absf(a.dot(side)) + absf(b.dot(side))))
		if absf(along) > _car_half.y + CORN_CLEAR:
			continue
		var at := car2 + _car_way * (1.0 if along >= 0.0 else -1.0) * (_car_half.y + 1.2)
		var corner := Vector3(at.x, from.y, at.y)
		if not _corn_route_clear(from, corner, 0.38) or not _corn_route_clear(corner, goal, 0.38):
			continue
		var first := from.distance_to(corner)
		var far := first + corner.distance_to(goal)
		longest = maxf(longest, far)
		if passenger:
			c.corner2 = corner
			c.passenger_via = first / far
		else:
			c.corner = corner
			c.rider_via = first / far
	if longest > 0.0:
		c.run = maxf(c.run, longest / CORN_RUN_V)
		_corn_times(c)


## On the ground each of them keeps out of a car that stands or creeps: it pushes them aside.
func _corn_aside(m: Mover, c: CornCrash, dt: float, car2: Vector2) -> void:
	var side := Vector2(-_car_way.y, _car_way.x)
	var creeps := car2 != Vector2.INF and _car_kmh < BUMP_KMH and absf(c.from.y - _car_level) <= Pedestrians.DIVE_LEVEL
	for part in (3 if m.base == SC_DUO else 2):
		var want := Vector2.ZERO
		if part > 0 and c.e >= c.back_at:
			c.sides[part] = c.sides[0]  # together again on the deck
		if creeps and c.spots[part] != Vector2.ZERO:
			var rel := c.spots[part] - car2
			var beyond := absf(rel.dot(_car_way)) - _car_half.y
			var across := rel.dot(side)
			if beyond < 1.2:
				if c.sides[part] == 0.0:
					c.sides[part] = 1.0 if across >= 0.0 else -1.0
					var at := Vector3(c.spots[part].x, c.from.y, c.spots[part].y)
					var out := side * (c.sides[part] * (_car_half.x + CORN_CLEAR) - across)
					if not _corn_route_clear(at, at + Vector3(out.x, 0.0, out.y), 0.28):
						c.sides[part] = -c.sides[part]
				var need := (_car_half.x + CORN_CLEAR) * smoothstep(1.2, 0.0, beyond) - across * c.sides[part]
				want = side * c.sides[part] * maxf(0.0, need)
			else:
				c.sides[part] = 0.0
		c.aside[part] = c.aside[part].move_toward(want, CORN_ASIDE_V * dt)


## The car often stops where he was hit: he then sets off beside it, not through it.
func _corn_clear_home(m: Mover, c: CornCrash, car2: Vector2) -> void:
	if m.gang_ride == null or car2 == Vector2.INF or _car_kmh >= BUMP_KMH:
		return
	var rel := car2 - Vector2(c.home.x, c.home.z)
	if absf(rel.dot(m.udir)) > _car_half.y + 1.2:
		return
	var out := Vector2(-m.udir.y, m.udir.x) * -signf(m.gang_ride.lane)
	var need := rel.dot(out) + _car_half.x + GANG_CLEAR
	if need <= 0.0:
		return
	# Beside the car on the pavement, else past either end of it along the kerb.
	var ends := _car_half.y + 1.3
	for shift: Vector2 in [out * need, m.udir * (rel.dot(m.udir) + ends), m.udir * (rel.dot(m.udir) - ends)]:
		var home := c.home + Vector3(shift.x, 0.0, shift.y)
		if shift.length() <= GANG_LEAN_OUT + ends and _gang_space(home) and _corn_route_clear(c.home, home, 0.38) \
				and _corn_route_clear(c.bike, home, 0.38):
			c.home = home
			c.come = c.bike.distance_to(home) / CORN_RUN_V
			c.done_at = c.back_at + c.come
			return
	# Walled in by the car: he goes on shaking his fist and looks again.
	c.back_at += 0.5
	c.done_at += 0.5
	c.home_checked = false


## The scooter keeps its normal slot. The one or two people are appended to the same buffer while separated.
func _corn_part(buf: PackedFloat32Array, i: int, m: Mover, part: int) -> Vector3:
	var c := m.corn_crash
	var e := c.e
	var u := c.flight_share
	var pose := CORN_STAR
	var alpha := m.corn_look
	var face := c.face
	var at: Vector3
	var bas: Basis
	if part == 0:
		at = c.bike
		bas = c.fallen
		if e < c.air:
			at = c.bike_from.lerp(c.bike, u)
			var roll := -c.turn * u + 1.42 * (1.0 if c.bike_down else smoothstep(0.65, 1.0, u))
			bas = Basis(Vector3.UP, c.yaw + c.twist.x * u - sin(PI * u) * 1.4) * Basis(Vector3.BACK, roll)
			at += _corn_deck_shift(bas, c.lift)
		elif e >= c.back_at:
			at = c.bike.lerp(c.home, clampf((e - c.back_at) / maxf(0.01, c.come), 0.0, 1.0))
			bas = c.deck
		elif e >= c.fist_at:
			var share := BikeRiders.rise_share(e - c.fist_at, CORN_FIST_T)
			bas = Basis(Vector3.UP, c.yaw + c.twist.x * (1.0 - share)) * Basis(Vector3.BACK, 1.42 * (1.0 - share))
			at += _corn_deck_shift(bas, 0.0)
		else:
			at += c.fallen_shift
		if e >= c.air:
			c.spots[0] = Vector2(at.x, at.z)
			at += Vector3(c.aside[0].x, 0.0, c.aside[0].y)
		c.bike_at = Vector3(at.x, c.bike.y, at.z)
		alpha = CORN_SCOOTER
	else:
		var passenger := part == 2
		var land := c.pillion if passenger else c.rider
		var slide := c.slide2 if passenger else c.slide
		if e < c.air:
			var from := c.from2 if passenger else c.from
			at = from.lerp(land, u)
			bas = c.air_face * Basis(Vector3.BACK, c.air_cork * (0.30 if passenger else -0.27))
			var pivot := Vector3.UP * 0.92
			var lift := pivot - bas * pivot
			at += lift
			var reach := BikeRiders.box_reach(bas, Vector3.UP * 0.94, Vector3(0.79, 0.94, 0.34))
			at.y += maxf(0.0, reach - lift.y) + c.lift
		else:
			pose = CORN_SIT
			at = slide if e >= c.air + CORN_SLIDE else land.lerp(slide, BikeRiders.slide_share(e - c.air, CORN_SLIDE))
			bas = c.front * Basis(Vector3.UP, (c.twist.z if passenger else c.twist.y) * minf(1.0, (e - c.air) / CORN_SLIDE))
			var rise_at := c.stand_at - CORN_RISE
			if e >= rise_at and e < c.stand_at:
				var rise := BikeRiders.rise_share(e - rise_at, CORN_RISE)
				var scale := lerpf(0.62, 1.0, rise)
				pose = CORN_RUN
				bas = (bas * Basis(Vector3.RIGHT, -0.44 * (1.0 - rise))).scaled_local(Vector3(1, scale, 1))
				at.y += 0.11 * (1.0 - rise)
			elif e >= c.stand_at:
				var goal := c.passenger_goal if passenger else c.rider_goal
				var elapsed := e - c.stand_at
				if e >= c.back_at:
					pose = CORN_RUN
					var p := clampf((e - c.back_at) / maxf(0.01, c.come), 0.0, 1.0)
					at = goal.lerp(c.home, p)
					bas = c.deck
				else:
					var progress := clampf(elapsed / c.run, 0.0, 1.0)
					var origin := slide
					var via := c.passenger_via if passenger else c.rider_via
					if via > 0.0:
						var waypoint := c.corner2 if passenger else c.corner
						if progress < via:
							goal = waypoint
							progress /= via
						else:
							origin = waypoint
							progress = inverse_lerp(via, 1.0, progress)
					var to := goal - origin
					face = atan2(-to.x, -to.z)
					at = origin.lerp(goal, progress)
					pose = CORN_RUN if e < c.fist_at else CORN_FIST
					bas = Basis(Vector3.UP, face)
				if pose == CORN_RUN:
					at.y += BikeRiders.run_bob(elapsed)
					bas *= Basis(Vector3.BACK, 0.12 * sin(elapsed * TAU * 2.5))
				else:
					bas *= Basis(Vector3.BACK, 0.08 * sin((e - c.fist_at) * TAU * 4.0))
		if pose == CORN_RUN or pose == CORN_FIST:
			at.y += maxf(0.0, BikeRiders.box_reach(bas, Vector3.UP * 0.90, Vector3(0.36, 0.90, 0.58)))
		if e >= c.air:
			c.spots[part] = Vector2(at.x, at.z)
			at += Vector3(c.aside[part].x, 0.0, c.aside[part].y)
		alpha = (m.corn_look << 3) + CORN_PERSON + pose
		if passenger:
			c.passenger_at = at
			alpha = CORN_PERSON + (16 << RiderModels.Corn.CRASH_HAIR) + pose
		else:
			c.speaker = at
	# The corn meshes are lifted onto the drawn road (figure_detail.gd SURFACE) along their own up axis.
	BikeRiders.put(buf, i, bas, at + (Vector3.UP - bas.y) * FigureDetail.SURFACE, m.shirt, alpha)
	return at


## The flying deck turns about its middle and lands on its leading edge.
static func _corn_deck_shift(bas: Basis, arc: float) -> Vector3:
	var shift := Vector3.UP * 0.56 - bas.y * 0.56
	var reach := BikeRiders.box_reach(bas, Vector3.UP * 0.63, Vector3(0.32, 0.63, 0.75))
	shift.y = maxf(shift.y, reach) + arc
	return shift


static func _corn_basis(buf: PackedFloat32Array, i: int, bas: Basis) -> void:
	var b := i * 16
	for r in 3:
		buf[b + r * 4] = bas.x[r]
		buf[b + r * 4 + 1] = bas.y[r]
		buf[b + r * 4 + 2] = bas.z[r]


## Fun drives lane C: whether the car at `rel` from a rider (him minus it), moving `car_v` at `kmh`,
## is driving at him: ahead of its back, within BUMP_LINE of its line, a clearing step or two ahead.
static func bumped(rel: Vector2, car_v: Vector2, kmh: float, half := CAR_HALF) -> bool:
	var speed := car_v.length()
	if kmh < BUMP_KMH or speed < 0.1:
		return false
	var fwd := car_v / speed
	var along := rel.dot(fwd)
	return along >= -half.y and along <= half.y + CLEAR + speed * MOVE_TICK * 2.0 \
			and absf(rel.dot(Vector2(-fwd.y, fwd.x))) < BUMP_LINE


## Fun drives lane C: a bumped rider's roll `e` s into his bump (a wobble left and right, the soft
## fall onto his side, down, back up); `down` true while he lies there.
static func bump_roll(e: float) -> float:
	if e < 0.0:
		return 0.0
	if e < WOBBLE_T:
		return sin(e / WOBBLE_T * TAU * 2.0) * 0.25 * (1.0 - 0.5 * e / WOBBLE_T)
	var f := e - WOBBLE_T
	if f < FALL_T:
		return BUMP_ROLL * smoothstep(0.0, FALL_T, f)
	f -= FALL_T
	if f < DOWN_T:
		return BUMP_ROLL
	f -= DOWN_T
	if f < UP_T:
		return BUMP_ROLL * (1.0 - smoothstep(0.0, UP_T, f))
	return 0.0


static func bump_down(e: float) -> bool:
	return e >= WOBBLE_T + FALL_T and e < WOBBLE_T + FALL_T + DOWN_T


## Fun drives lane C: rider m bumped by the car at `car2`: he stops where he is (out of a dodge, a
## hop, a wheelie or an overtake) and tips away from the car's side.
func _note_person(m: Mover) -> void:
	if absf(m.p3.y - _car_level) <= Pedestrians.DIVE_LEVEL:
		person_disturbed.emit()


func _bump(m: Mover, car2: Vector2) -> void:
	m.bump_all = DUO_T if m.kd == SCOOT_K and m.shape == SC_DUO else BUMP_T
	m.bump = m.bump_all
	m.bump_v = minf(CARRY_SHARE * _car_kmh / 3.6, CARRY_MOST)
	m.bump_t = t
	m.bump_said = false
	m.roll_side = roll_away(m.p2, car2, m.udir * m.dir)
	m.hop = 0.0
	m.wheelie = false
	if m.boost > 0.0:
		m.v = m.boost
		m.boost = 0.0
	bumps += 1
	_note_person(m)
	if m.kd == SCOOT_K:
		_seen_sc = true
		_scoot_exposure(m, &"scooter_bump", m.bump_all, true)
	if life_log or pedzik_log:
		print("life: the car bumps a %s at %.0f, %.0f (%.0f km/h)" % ["Kukuryznik" if m.kd == SCOOT_K else "Pedzik courier",
				m.p2.x, m.p2.y, _car_kmh])


## Fun drives lane C: the sign of a bumped rider's roll (Basis(BACK, roll) under his yaw) that tips his
## head AWAY from the car at `car2`: rider at `p2` going `dir` (x, z). (2D (-dir.y, dir.x) is his
## right; a positive roll tips him to his left, so a car on his left needs -1: Astra 20 Dec F03.)
static func roll_away(p2: Vector2, car2: Vector2, dir: Vector2) -> float:
	return -1.0 if (p2 - car2).dot(Vector2(-dir.y, dir.x)) >= 0.0 else 1.0


## Fun drives lane C: a bumped rider's step: carried on a little (`carry`), kept clear of the car,
## down and up (a duo only wobbles); his shout, back on his way at the end.
func _bump_step(m: Mover, mdt: float, kd: int, car2: Vector2, ahead: Vector2, has_car: bool) -> void:
	m.bump = maxf(0.0, m.bump - mdt)
	var e := m.bump_all - m.bump
	var moved := carry(e, m.bump_v) - carry(e - mdt, m.bump_v)
	if moved > 0.0 and m.ke < 0 and m.turn <= 0.0:
		m.go = moved
		_advance(m, 1.0)
		_place_mover(m)
	# On his feet again he sets off from standing.
	m.go = 0.0
	if has_car and m.p2.distance_squared_to(car2) < _reach2:
		_clear_mover(m, kd, car2, ahead)
	_trail(m, mdt, car2 if has_car else Vector2.INF, ahead)
	if not m.bump_said and e >= bump_say_at(m.kd == SCOOT_K, m.shape == SC_DUO):
		m.bump_said = true
		_bump_say(m)
	if m.bump <= 0.0:
		m.shape = m.base
		_full = true


## Metres a bumped rider has been carried `e` s into his bump that began at `v0` m/s.
static func carry(e: float, v0: float) -> float:
	var f := clampf(e, 0.0, CARRY_T)
	return v0 * (f - f * f / (2.0 * CARRY_T))


## When in his bump a rider shouts: a Kukuryźnik as he gets up (a duo once steady), a Pędzik over his bag.
static func bump_say_at(scoot: bool, duo: bool) -> float:
	if scoot:
		return DUO_SAY if duo else WOBBLE_T + FALL_T + DOWN_T
	return WOBBLE_T + FALL_T + PEDZIK_SAY


## A bumped duo's roll and hop `e` s in: two balance corrections, each smaller, and a short hop.
static func duo_roll(e: float) -> float:
	if e <= 0.0 or e >= DUO_T:
		return 0.0
	var u := e / DUO_T
	return sin(u * TAU * 2.0) * DUO_ROLL * (1.0 - u)


static func duo_hop(e: float) -> float:
	if e <= 0.0 or e >= DUO_HOP_T:
		return 0.0
	return DUO_HOP * sin(PI * e / DUO_HOP_T)


## A bumped Pędzik's shape `e` s in (props.gd pedzik_rider): riding through the wobble, stepping down,
## checking his bag while down, stepping back on, riding.
static func pedzik_bump_pose(e: float) -> float:
	if e < WOBBLE_T or e >= WOBBLE_T + FALL_T + DOWN_T + UP_T:
		return 0.0
	if e < WOBBLE_T + FALL_T or e >= WOBBLE_T + FALL_T + DOWN_T:
		return Props.PEDZIK_DISMOUNT
	return Props.PEDZIK_BAG


func _bump_say(m: Mover) -> void:
	if m.kd == SCOOT_K:
		_scoot_say(m, "bump_duo" if m.shape == SC_DUO else "bump", true)
		return
	pedzik_lines += 1
	if dialogue != null:
		dialogue.say_reaction(func() -> Vector3: return m.p3 + Vector3(0, 2.2, 0), "Pędzik", "pedzik", "bump", 4.0,
				Color("#c23a7e"), 2.2, true)


## A Kukuryźnik (`scoot`) or a Pędzik rider m into `buf` at `i`: his hop, his wheelie, and in a bump
## his roll (a Kukuryźnik down lies in the wipeout shape, a duo only wobbles and hops, a Pędzik steps
## down and checks his bag in his own poses). Returns where he was put.
func _put_rider(buf: PackedFloat32Array, i: int, m: Mover, scoot: bool) -> Vector3:
	if not m.trailed:
		_trail(m, 0.0)
	if m.gang_ride != null:
		var riding := Basis(Vector3.UP, m.byaw) * Basis(Vector3.BACK, m.gang_ride.lean)
		var deck := m.b3
		if m.wheelie:
			riding *= Basis(Vector3.RIGHT, WHEELIE_PITCH)
			deck.y -= (riding * Vector3(0, 0, 0.6)).y
		BikeRiders.put(buf, i, riding, deck, m.shirt, m.shape + m.corn_look)
		return deck
	var at := m.b3 + Vector3(0.0, hop_height(m.hop), 0.0) if m.hop > 0.0 else m.b3
	var e := m.bump_all - m.bump if m.bump > 0.0 else -1.0
	var down := bump_down(e)
	var duo := scoot and m.shape == SC_DUO
	var roll := 0.0
	if duo:
		at.y += duo_hop(e)
		put_scoot(buf, i, at, m.byaw, m.shirt, SC_DUO + m.corn_look, m.wheelie)
		roll = duo_roll(e) * m.roll_side
	elif scoot:
		put_scoot(buf, i, at, m.byaw, m.shirt, (SC_GLEBA if down else m.shape) + m.corn_look, m.wheelie)
		roll = 0.0 if down else bump_roll(e) * m.roll_side
	else:
		var pose := pedzik_bump_pose(e) if e >= 0.0 else 0.0
		put(buf, i, at, m.byaw, Vector3.ONE, Color.WHITE, pose)
		roll = bump_roll(e) * m.roll_side if pose == 0.0 else 0.0
	if roll != 0.0:
		_corn_basis(buf, i, Basis(Vector3.UP, m.byaw) * Basis(Vector3.BACK, roll))
	return at


## Fun drives lane C: the walkers in the car's way dive clear (pedestrians.gd `dive`, every MOVE_TICK
## whether or not anyone else of city life is near); the first one's line, at most every DIVE_SAY_GAP s.
func _walker_dive() -> void:
	if not vehicle.is_valid() or not walkers.has_method("dive"):
		return
	var veh: Array = vehicle.call()
	if veh.size() < 6 or bool(veh[2]) or veh[0] == Vector3.INF or not veh[5] is Vector3:
		return
	var v: Vector3 = veh[5]
	var got: Array = walkers.dive(veh[0], Vector2(v.x, v.z), _car_half.x)
	if got.is_empty():
		return
	walker_dives += got.size()
	if life_log:
		print("life: %d walker(s) dive out of the car's way at %.0f km/h" % [got.size(), float(veh[1])])
	if t - _dive_say_t < DIVE_SAY_GAP:
		return
	_dive_say_t = t
	dive_lines += 1
	if dialogue != null:
		dialogue.say_reaction((got[0] as Vector3) + Vector3(0, 2.0, 0), "", "walker_dive", "", 3.5, Color("#f2efe8"), 2.0)


## One Kukuryźnik into `buf` at `i`: put's, and a wheelie pitched up WHEELIE_PITCH on the back
## wheel (lifted so that wheel stays on the ground).
static func put_scoot(buf: PackedFloat32Array, i: int, at: Vector3, yaw: float, paint: Color, shape: int, wheelie: bool) -> void:
	put(buf, i, at, yaw, Vector3.ONE, paint, shape)
	if not wheelie:
		return
	var bas := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, WHEELIE_PITCH)
	var b := i * 16
	for r in 3:
		buf[b + r * 4] = bas.x[r]
		buf[b + r * 4 + 1] = bas.y[r]
		buf[b + r * 4 + 2] = bas.z[r]
	buf[b + 7] = at.y + 0.6 * sin(WHEELIE_PITCH)


## "3 near · 1 mob · met 4 · leaps 6 (2 shouts) · overtakes 1 · wipeouts 1 · calls 0 · lines 3 · radio 0".
func scoot_summary() -> String:
	return "%d near · %d mob · %d gang · met %d · leaps %d (%d shouts) · overtakes %d · wipeouts %d · calls %d · dodges %d · lines %d · radio %d" % [
			_scoots.size(), _mob.size(), _gang.size(), met_scoots, scoot_leaps, scoot_shouts, scoot_overtakes, scoot_glebas,
			scoot_mamas, scoot_dodges, scoot_lines, scoot_radio]


## The four riding and four crash poses reuse the same four morph slots and one surface.
## The corn look selects the people, scooter and crash pieces in all detail tiers.
static func kukuryznik_mesh() -> ArrayMesh:
	var family := kukuryznik_family()
	return Models.figure(family_mesh(family[0], family[1]), "corn")


## Its boxes for `family_mesh`, [parts, the four shapes]: stage_props.gd draws a stopped one with them.
static func kukuryznik_family() -> Array:
	var deck := [Color("#2a2c30"), Models.FIXED]
	var tyre := [Models.TYRE, Models.FIXED]
	var metal := [Color("#3a3b3f"), Models.FIXED]
	var led := [Color("#3df0ff"), Models.LIT_SIGN]
	var lamp := [Color("#fff4d6"), Models.LIT_SIGN]
	var legs := [Color("#2b2c2f"), Models.FIXED]
	var hoodie := [Color.WHITE, Models.PAINT]
	var skin := [Color("#e2b48c"), Models.FIXED]
	var tee := [Color("#e8e4d8"), Models.FIXED]
	var speaker := [Color("#ff3df0"), Models.LIT_SIGN]
	var parts := [deck, tyre, tyre, metal, metal, led, lamp, legs, legs, hoodie, hoodie, skin, hoodie, legs, tee, skin, speaker]
	for i in parts.size():
		parts[i] = (parts[i] as Array).duplicate()
		parts[i].append(Models.NOT_LOOK + (CORN_NO_BIKE if i < 7 else CORN_NO_RIDER))
	var Z := [Vector3.ZERO, Vector3.ZERO]
	# The scooter upright: deck, fat wheels, stem, bar, the strip under the deck, the lamp.
	var up := [[Vector3(0, 0.24, 0.04), Vector3(0.26, 0.1, 0.95)], [Vector3(0, 0.19, -0.52), Vector3(0.16, 0.38, 0.38)],
			[Vector3(0, 0.19, 0.56), Vector3(0.16, 0.38, 0.38)], [Vector3(0, 0.72, -0.52), Vector3(0.06, 1.0, 0.06)],
			[Vector3(0, 1.2, -0.5), Vector3(0.62, 0.05, 0.05)], [Vector3(0, 0.17, 0.04), Vector3(0.29, 0.03, 0.88)],
			[Vector3(0, 1.02, -0.57), Vector3(0.12, 0.09, 0.04)]]
	# Standing height off the deck is 1.78 m. The extra head pieces are folded by the look.
	var rider := [[Vector3(-0.09, 0.73, -0.08), Vector3(0.17, 0.90, 0.18)], [Vector3(0.09, 0.73, 0.22), Vector3(0.17, 0.90, 0.18)],
			[Vector3(0, 1.45, 0.08), Vector3(0.49, 0.57, 0.30)], [Vector3(0, 1.38, -0.24), Vector3(0.54, 0.13, 0.50)],
			[Vector3(0, 1.93, 0.02), Vector3(0.25, 0.26, 0.25)], Z]
	var bar_speaker := [Vector3(0.2, 1.27, -0.5), Vector3(0.14, 0.1, 0.1)]
	var solo := up + rider + [Z, Z, Z, Z]
	var duo := up + rider + [[Vector3(0, 0.73, 0.46), Vector3(0.31, 0.90, 0.17)], [Vector3(0, 1.45, 0.46), Vector3(0.47, 0.57, 0.28)],
			[Vector3(0, 1.92, 0.46), Vector3(0.25, 0.26, 0.25)], [Vector3(0.28, 1.93, 0.42), Vector3(0.14, 0.12, 0.12)]]
	var down := [[Vector3(0.3, 0.13, 0.04), Vector3(0.1, 0.26, 0.95)], [Vector3(0.3, 0.08, -0.52), Vector3(0.38, 0.16, 0.38)],
			[Vector3(0.3, 0.08, 0.56), Vector3(0.38, 0.16, 0.38)], [Vector3(-0.2, 0.06, -0.52), Vector3(1.0, 0.06, 0.06)],
			[Vector3(-0.68, 0.06, -0.5), Vector3(0.05, 0.05, 0.62)], [Vector3(0.42, 0.13, 0.04), Vector3(0.03, 0.29, 0.88)],
			[Vector3(-0.5, 0.06, -0.57), Vector3(0.09, 0.12, 0.04)]]
	var sitting := [[Vector3(-0.55, 0.09, -0.15), Vector3(0.16, 0.16, 0.7)], [Vector3(-0.35, 0.09, -0.15), Vector3(0.16, 0.16, 0.7)],
			[Vector3(-0.45, 0.46, 0.26), Vector3(0.49, 0.56, 0.30)], [Vector3(-0.45, 0.62, 0.0), Vector3(0.54, 0.12, 0.4)],
			[Vector3(-0.45, 0.88, 0.24), Vector3(0.25, 0.26, 0.25)], Z]
	var gleba := down + sitting + [Z, Z, Z, [Vector3(-0.45, 0.82, -0.2), Vector3(0.1, 0.16, 0.03)]]
	var standing := [[Vector3(0.5, 0.47, 0.1), Vector3(0.17, 0.94, 0.18)], [Vector3(0.7, 0.47, 0.1), Vector3(0.17, 0.94, 0.18)],
			[Vector3(0.6, 1.23, 0.1), Vector3(0.49, 0.57, 0.30)], [Vector3(0.86, 1.45, 0.08), Vector3(0.12, 0.42, 0.12)],
			[Vector3(0.6, 1.66, 0.08), Vector3(0.25, 0.26, 0.25)], Z]
	var phone := up + standing + [Z, Z, Z, [Vector3(0.75, 1.64, 0.02), Vector3(0.04, 0.15, 0.08)]]
	var shapes := [solo, duo, gleba, phone]
	parts.append([speaker[0], speaker[1], Models.NOT_LOOK + CORN_NO_BIKE])
	for k in 4:
		shapes[k].append(bar_speaker if k == 0 else Z)
	_corn_box_looks(parts, shapes, false)
	for f: Array in [legs, legs, hoodie, hoodie, hoodie, skin]:
		parts.append([f[0], f[1], Models.LOOK + CORN_CRASH])
	var poses := [
		[[Vector3(-0.28, 0.48, 0.03), Vector3(0.28, 0.88, 0.22)], [Vector3(0.28, 0.48, 0.03), Vector3(0.28, 0.88, 0.22)],
			[Vector3(0, 1.15, 0), Vector3(0.49, 0.56, 0.29)], [Vector3(-0.50, 1.37, 0), Vector3(0.53, 0.15, 0.17)],
			[Vector3(0.50, 1.37, 0), Vector3(0.53, 0.15, 0.17)], [Vector3(0, 1.65, 0), Vector3(0.25, 0.27, 0.25)]],
		[[Vector3(-0.12, 0.12, -0.30), Vector3(0.18, 0.23, 0.68)], [Vector3(0.12, 0.12, -0.30), Vector3(0.18, 0.23, 0.68)],
			[Vector3(0, 0.43, 0), Vector3(0.49, 0.55, 0.29)], [Vector3(-0.27, 0.45, -0.14), Vector3(0.14, 0.14, 0.40)],
			[Vector3(0.27, 0.45, -0.14), Vector3(0.14, 0.14, 0.40)], [Vector3(0, 0.85, 0), Vector3(0.25, 0.27, 0.25)]],
		[[Vector3(-0.12, 0.46, -0.24), Vector3(0.17, 0.91, 0.28)], [Vector3(0.12, 0.47, 0.24), Vector3(0.17, 0.82, 0.28)],
			[Vector3(0, 1.17, -0.04), Vector3(0.49, 0.55, 0.30)], [Vector3(-0.27, 1.20, 0.15), Vector3(0.15, 0.42, 0.21)],
			[Vector3(0.27, 1.22, -0.20), Vector3(0.15, 0.20, 0.36)], [Vector3(0, 1.65, -0.10), Vector3(0.25, 0.27, 0.25)]],
		[[Vector3(-0.12, 0.46, 0), Vector3(0.17, 0.92, 0.18)], [Vector3(0.12, 0.46, 0.16), Vector3(0.17, 0.92, 0.18)],
			[Vector3(0, 1.17, 0), Vector3(0.49, 0.55, 0.30)], [Vector3(-0.28, 1.12, 0.10), Vector3(0.14, 0.45, 0.15)],
			[Vector3(0.32, 1.48, -0.23), Vector3(0.15, 0.50, 0.18)], [Vector3(0, 1.65, 0), Vector3(0.25, 0.27, 0.25)]],
	]
	for k in 4:
		shapes[k].append_array(poses[k])
	_corn_box_looks(parts, shapes, true)
	return [parts, shapes]


static func _corn_box_looks(parts: Array, shapes: Array, crash: bool) -> void:
	var first := RiderModels.Corn.CRASH_CAP if crash else CORN_CAP
	for k in 3:
		parts.append([Color("#413027") if k > 0 else Color("#596d55"), Models.FIXED, Models.LOOK + first + k])
	for k in 4:
		var sh: Array = shapes[k]
		var head: Vector3 = sh[sh.size() - 1][0] if crash else sh[11][0]
		sh.append([head + Vector3(0, 0.13, -0.05), Vector3(0.27, 0.07, 0.34)])
		sh.append([head + Vector3(0, -0.09, -0.09), Vector3(0.21, 0.10, 0.11)])
		sh.append([head + Vector3(0, 0.09, 0.035), Vector3(0.26, 0.10, 0.26)])


func _exit_tree() -> void:
	_bike_slots = _trim_slots(_bike_slots, 0)
	_gang_slots = _trim_slots(_gang_slots, 0)
	if _walker_index != null:
		_walker_index.clear(WalkerIndex.Layer.CITY_LIFE)
	if soak:
		print("life: soak done %.1f min · dogs met %d · riders met %d · overlaps %d · closest %s" % [t / 60.0, met_dogs, met_riders,
				overlaps, "%.2f m" % closest if closest < INF else "-"])
	if _index_task >= 0:
		WorkerThreadPool.wait_for_task_completion(_index_task)
		_index_task = -1
