extends Node3D
## AI traffic on the lane graph: cars, taxis, vans and city buses drawn with one
## MultiMesh per kind, plus the rivals' cars (their own nodes) and an invisible
## "ghost" driver the autopilot uses. Cars follow their lane at the road's speed,
## pick a random way on at junctions, keep their distance (a simple intelligent
## driver model), stop for red lights and for the player's car.
##
## Cars only exist in a band around the view: they appear and vanish where the
## camera can't see them, so the count stays near a target set by how much road
## is in view. Near the player a small pool of kinematic bodies gives the closest
## cars collision; a car the player hits stops for a moment.
##
## The driving-feel loop (2026-10-30): a car the player hits is shoved, not stopped dead in
## front of it (`_shove`): rear-ended it rolls on with part of the player's speed, hit from the
## side it slides off its line, and while dazed it coasts to a stop and stays where it was
## pushed, then drifts back into its lane.
##
## Loop 2c (car models): each kind's MultiMesh draws a family of shapes (models.gd TRAFFIC and
## traffic_mesh(): cars are hatches, saloons, estates and SUVs; taxis the city taxi and
## Łuber, the app taxi; vans panel and box vans), the shape picked per car and written in
## the instance's custom alpha, with its own size and paints. Each MultiMesh draws only up to
## its highest slot in use (visible_instance_count), not its whole pool.
##
## Loop 3g-1 (police, part one; docs/design/police.md sections 2, 4, 9, 12): a fifth kind,
## POLICE (eight shared slots and one stadium slot, its own MultiMesh in the main and shadow passes, no headlight pools: the
## light bar's halos light the road instead, police.gd): the patrol estate and the guards' car
## from models.gd police_mesh(). Patrol cars spawn in the band like the rest (`police_target`:
## 0 / 1 / 2 / 3 by the Traffic level, main and secondary roads only, a pause between one
## leaving and the next); police.gd turns them into chasers, blockers and roadblocks, parks the
## speed traps' cars on the shoulder, and switches their light bars (SIREN, actor.gdshader).
## Traffic gives way to a car with its lights on.

## Loop 2b: time spent in this script's per-frame work since the bench last read it (µs).
var spent_usec := 0

const LaneGraph := preload("res://scripts/lane_graph.gd")
const Trams := preload("res://scripts/trams.gd")
const RaceCuts := preload("res://scripts/race_cuts.gd")
const RaceCommit := preload("res://scripts/race_commit.gd")
const Recovery := preload("res://scripts/race_recovery.gd")
const RaceLine := preload("res://scripts/race_line.gd")
const WalkerIndex := preload("res://scripts/walker_index.gd")
const PullCurve := preload("res://scripts/pull_curve.gd")
const FleetLooks := preload("res://scripts/fleet_looks.gd")
const Models := preload("res://scripts/models.gd")
const Tiers := preload("res://scripts/tiers.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
const BikeRiders := preload("res://scripts/bike_riders.gd")
const CollideRules := preload("res://scripts/collide_rules.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const Manners := preload("res://scripts/traffic_manners.gd")
const LaneMove := preload("res://scripts/lane_move.gd")
const MotoModels := preload("res://scripts/moto_models.gd")
const SirenWay := preload("res://scripts/siren_way.gd")
const Lorries := preload("res://scripts/lorries.gd")
const NearCars := preload("res://scripts/near_cars.gd")
const LensFleet := preload("res://scripts/lens_fleet.gd")

enum Kind { CAR, TAXI, VAN, BUS, POLICE, BIKE, NODE }
## Direction from the driver's seat. Hazards request both sides on the same local beat.
enum Indicator { OFF, LEFT, RIGHT, HAZARDS }
const INDICATOR_PERIOD := 1.0 / 1.5
const BRAKE_BIT := 32
const INDICATOR_SHIFT := 6
const INDICATOR_MASK := 3 << INDICATOR_SHIFT
const FLASH_BIT := 256
## Eight shared police slots and one reserved for the stadium raid's parked car.
## Loop 3g-1: POLICE's pool is 8 (patrols, the traps' cars, the blocker and the roadblock), + the scene's.
## BIKE (F 2026-12-20, bike_riders.gd): the mopeds and motorbikes, made out of car spawns. It comes
## before NODE: every drawn kind is under NODE (`kind < Kind.NODE`) and indexes POOL and models TRAFFIC.
const POLICE_SCENE_SLOT := 8
## The buses' eight, and Lorries.MOST more slots for the long-haul lorries that share their MultiMesh.
const POOL := [112, 16, 16, 8 + Lorries.MOST, POLICE_SCENE_SLOT + 1, 16]
## The kinds the band fills by its density (POLICE is spawned by its own count) and that throw
## headlight pools at night.
const TRAFFIC_KINDS := 4
## Each kind's longest shape (m), for the headlight pools. The shapes, their sizes and paints
## are models.gd TRAFFIC (loop 2c; red stays the player's, orange the jobs': the look loop).
const LENGTH := [4.65, 4.6, 5.4, 18.0, 4.7, 2.45]
## Cars per lane-metre in view, by road class (main, tertiary, residential, living street).
const DENSITY := [1.0 / 20.0, 1.0 / 34.0, 1.0 / 90.0, 1.0 / 180.0]
const MAX_CARS := 140
## Spawn band beyond the view edge, in metres, and the spacing of spawn slots in it.
const MARGIN := 45.0
const SLOT := 8.0
## The edge roadworks: room kept between a spawned car and a barrier line (m).
const SHUT_ROOM := 10.0
## Intelligent driver model: comfortable acceleration and braking, time gap, standstill gap.
const ACCEL := 2.2
const DECEL := 3.5
const HEADWAY := 1.1
const MIN_GAP := 2.2
const POSE_TURN_BLEND := 0.35
## Lateral speed of an ordinary committed lane change, in metres per second.
const TOWN_LANE_SPEED := 2.5
## The traffic loop (2026-10-30): in a junction a car looks for the others' bodies and the next
## PATH_LOOK s of their way in its corridor (half widths + PATH_MARGIN m) up to PATH_AHEAD m
## ahead; a car within PATH_EXIT m of the start of the lane it came out on is still in the box.
const PATH_LOOK := 0.8
const PATH_MARGIN := 0.2
const PATH_AHEAD := 14.0
const PATH_EXIT := 6.0
## Seconds of a tram nose's motion a driver looks ahead when yielding.
const TRAM_LOOK := 1.5
## Kinematic bodies for the cars nearest the player.
const BODIES := 12
const BODY_RANGE := 40.0
## Bodies and driving responses share this level limit so traffic on another deck ignores the player.
const BODY_LEVEL_GAP := LaneGraph.ROAD_LEVEL_GAP
## The driving-feel loop: a hit car takes SHOVE_ALONG of the player's speed beyond its own along
## its lane and slides sideways at SHOVE_SIDE of the player's speed across it (at most
## SHOVE_SLIDE m/s, slowing at SLIDE_DECEL m/s², at most SHOVE_ACROSS m off its line), and is
## dazed for DAZE s (DAZE_POLICE for a police car): no gas, braking at DAZE_DECEL m/s² (it was a
## dead stop at once), not steering back to its lane.
const SHOVE_ALONG := 0.4
const SHOVE_SIDE := 0.4
## ... and, rammed from behind, swerves away from the player at SHOVE_SWERVE of the closing speed.
const SHOVE_SWERVE := 0.35
const SHOVE_SLIDE := 4.0
const SLIDE_DECEL := 6.0
const SHOVE_ACROSS := 2.0
const DAZE := 2.5
const DAZE_POLICE := 1.5
const DAZE_DECEL := 4.0
## The traffic loop (2026-10-30): a brush is not a crash. A hit at BRUSH_HIT m/s response speed or
## less (the car's own bump threshold is 2) dazes the car for DAZE_BRUSH s; a hit at FULL_HIT m/s
## or more for the whole DAZE (it stopped dead for 2.5 s whatever the knock).
const DAZE_BRUSH := 0.4
const BRUSH_HIT := 3.0
const FULL_HIT := 8.0
## Loop 3g-1: a car giving way to a police car with its lights on slows to this (m/s), and a
## chaser crosses a red (or a roundabout) no faster than SIREN_SLOW (30 km/h).
const YIELD_SPEED := 5.0
const SIREN_SLOW := 8.3
## Cars this far ahead of a police car with its lights on (same way) give way, for this long.
const YIELD_REACH := 30.0
const YIELD_TIME := 3.0
## A chaser that turns round (`turn_round`) brakes for the place at TURN_BRAKE m/s².
const TURN_BRAKE := 8.0
## The pace follows its limit this much late (s): the braking begins that much earlier.
const TURN_LEAD := 0.4
## The crash scenes: a car stopped within PARKED_LOOK m behind a parked car in its lane changes
## lane after PARKED_WAIT s (the queue drives round the scene, one by one).
const PARKED_LOOK := 12.0
const PARKED_WAIT := 1.6
## City-life satire #1 (loud_cars.gd, docs/design/city-life-satire.md 1): a few of the cars the
## band spawns on main and secondary roads are loud supercars instead, at most `loud_target` at
## once (main.gd --loud=N; 0: none), drawn in the taxis' MultiMesh (no draw call of their own).
## Their own seeded generator, so the rest of the traffic's sequence is the same as before.
const LOUD_CHANCE := 0.12
const LOUD_SPEED := Vector2(1.12, 1.25)
## Road life stage 2 (docs/design/road-life.md): this share of the vans the band spawns (not the
## crazy couriers) are a laweta, half of them with a car on the platform (models.gd VAN_TOW,
## VAN_TOW_LOADED: the VAN MultiMesh, no draw call of its own). Their own seeded generator, so
## the rest of the traffic's sequence (the shapes' _looks too) is as before.
const TOW_CHANCE := 0.12
## F 2026-12-20 (bike_riders.gd): the share of town-car spawns that are mopeds and motorbikes.
const BIKE_SHARE := 0.12
## A bike has no body (the player's car would stop dead on it): traffic tests the two boxes itself
## within BIKE_NEAR m, and a meeting at BIKE_HIT m/s or more throws the rider (slower, the bike
## just keeps clear). Bikes lean into a turn by their turn rate times their speed, LEAN_K of the
## real lean (a toy's lean reads at 40 m), at most LEAN_MOST.
const BIKE_NEAR := 4.5
const BIKE_HIT := 2.5
## The player's car's own collider (car.gd `_ready`: 1.8 x 1.2 x 4.0 m, its middle 0.8 m up), for
## the hit (not the AI's wider avoidance box, PLAYER_LONG x PLAYER_WIDE).
const CAR_BOX := Vector3(1.8, 1.2, 4.0)
const CAR_BOX_Y := 0.8
## The hit is swept between the last physics step's poses and this one's in steps of at most this
## many metres of relative travel (a crossing bike at 30 fps passes a corner between two frames);
## a jump longer than BIKE_JUMP is a relocation, not a drive, and is not swept.
const BIKE_SWEEP := 0.1
const BIKE_JUMP := 12.0
const LEAN_K := 0.6
const LEAN_MOST := 0.45
## Road life (2026-11-26, docs/design/road-life.md): a CAR's dressing (Driver.dress, models.gd
## _dress, actor.gdshader DRESS: in the CAR MultiMesh, no draw call of its own). This share of the
## cars the band spawns are a driving school's Elka (L box on the roof), slow and careful (ELKA_PACE,
## ELKA_ACCEL), on their own seeded generator, so the rest of the traffic's sequence is as before.
## A wedding car is road_life.gd's (the convoy).
const DRESS_NONE := 0
const DRESS_ELKA := 1
const DRESS_WEDDING := 2
const DRESS_LIMO := 3
const DRESS_ESCORT := 4
const DRESS_LIMO_PARKED := 5
const ELKA_CHANCE := 0.025
const ELKA_PACE := 0.62
const ELKA_ACCEL := 0.55
const LOUD_ACCEL := 1.7
## Crazy drivers (F 2026-11-05, docs/design/crazy-drivers.md): a few of the taxis and vans the band
## spawns drive in racer mode with no route (racing_mode): the Szkoda Oktawia taxis (crazy 1, the
## taxi shapes), the Szprynter couriers (2, the panel van) and one Pasatini 1.9 TDJ at most (3,
## the taxis' fourth shape, models.gd TAXI_PASAT, from a car's spawn), at most `crazy_target` at
## once (main.gd --crazy=N; 0: none). Indexed by `crazy` (0 unused): top speed (m/s, also capped
## by RACE_CLASS_TOP), at most this times the road's limit, pull (m/s²), corner grip (m/s²), the
## chance of a block / tight cut-in per roll (race_block, BLOCK_*), of running a fresh red, and of
## running wide out of a corner near the player (race_mistake). Their own seeded generator, so the
## rest of the traffic's sequence is the same as before.
const CRAZY_CHANCE := 0.35
const CRAZY_PASAT_SHARE := 0.3
const CRAZY_TOP := [0.0, 20.0, 18.0, 25.0]
const CRAZY_OVER := [1.0, 1.35, 1.3, 1.6]
const CRAZY_ACCEL := [0.0, 3.2, 3.0, 4.0]
const CRAZY_LAT := [7.0, 6.0, 5.0, 7.0]
const CRAZY_BLOCK := [0.0, 0.5, 0.5, 0.75]
const CRAZY_RED := [0.0, 0.1, 0.2, 0.35]
const CRAZY_MISTAKE := [0.0, 0.0, 0.0, 0.15]
## The Pasatini's Janusz paints (black, graphite, bottle green, dark slate, silver-grey: never the
## player's red and orange or the police's blue).
const PASAT_PAINT := ["#1d1e21", "#3a3d42", "#2f3d33", "#2a3340", "#8c9096"]
## Racer mode (docs/design/street-races.md R1, 2026-11-04): a driver with a race route and a
## `race_top` (rivals.gd) or a `race_accel` (police chasers) drives like a racer, not like a town
## car: its car's top speed `race_top`, capped by road class (RACE_CLASS_TOP: e_class 0 main,
## 1 tertiary, 2 residential, 3 living street): the road's racing speed, of which it holds its
## skill's share `race_share` × its effort `race_effort` on a straight (docs/design/race-ai.md 6:
## never a function of the player's speed), pulling `race_accel` m/s², braking for a corner at
## `race_brake` m/s² (0: RACE_DECEL × 0.7), corners at `race_lat` m/s² sideways (v = sqrt(lat ×
## radius) of the junction curve, at least RACE_TURN_MIN; a racer with a plan by its racing line
## instead, LINE_* below), a shorter headway, through every red
## (a little slower in the box, RACE_RED_SLOW of its speed within RACE_RED_LOOK m of the line),
## the cars that cross its way at a junction by where they will be (`_race_cross`), and round
## slower traffic and the player's car: a free lane, or out over the centre line for a pass
## planned from both cars' speeds (`_pass_start`, PASS_* below).
## (F 2026-11-05, "they go very slowly": 30/25/19/12 held them to 68 km/h on the centre's side
## streets, where the player does 90.)
const RACE_CLASS_TOP := [33.0, 29.0, 25.0, 16.0]
## Racer mode: once a second while a racer stands still, what holds it (main.gd --race-debug).
var race_debug := false
## `_merge_gap`'s other answer: the speed of the car it found (m/s).
var _merge_v := 0.0
const RACE_DECEL := 8.0
const RACE_HEADWAY := 0.6
const RACE_TURN_MIN := RaceLine.SPEED_LEAST
## A racer's car turns no tighter than this (m: a small car's turning circle is about 10 m
## across). The lane graph's curve for a tight turn is shorter than the arc a car drives: where
## two carriageways meet at the tip of a median it is 2 m long for a turn of 165°, and a rail car
## was round it in a third of a second, which made a U-turn there the quickest way to anywhere
## (the race bench: every rival's plan began with one). A racer drives such a curve as the arc
## (`race_turn_length`), at that arc's speed and for that arc's time: `conn_pace` holds the car
## back along the short curve meanwhile. (On a racing line too: race_line.gd keeps a U-turn and
## a hairpin as the lane graph has them, with the same arc's metres and speed.)
const RACE_TURN_RADIUS := RaceLine.TURN_RADIUS
## ... and a turn sharper than this (rad) is a U-turn whatever road it ends on (round the tip of
## a median, onto the other carriageway): driven at UTURN_SPEED like the U-turn onto its own
## road's other side, with no corner speed to overcook.
const RACE_HAIRPIN := RaceLine.HAIRPIN
const UTURN_SPEED := RaceLine.UTURN_SPEED
## RT-2: a town car's liking for an exit its lane's turn:lanes arrows do not allow (a little, so a
## street whose only exit is off the arrows is still driven, not turned back on).
const LANE_ARROW_OFF := 0.02
const RACE_RED_SLOW := 0.75
const RACE_RED_LOOK := 30.0
const RACE_LOOK := 30.0
## Racer mode: a pass over the centre line minds the oncoming lanes whose line lies within this
## many metres of the line it drives itself (a car's width and a margin): the lane it is driven
## in. On a street with two lanes each way the far oncoming lane is a lane's width clear of the
## pass; counted too, it kept Janusz z Paszatem 15 s behind a row of cars on Książęca while the lane
## she would have used was empty (race bench, step 4a: with honest corners she came to that
## street in another gap of the town's cars).
const RACE_PASS_BESIDE := 2.5
## Racer mode: ... and an oncoming car in such a lane must be further off than the two cars
## close in the time the pass takes and this long (s) to come back into its lane.
## A fixed 70 m alone are 2.3 s away when a racer at 70 km/h meets a town car at 40, and a
## pass takes up to 4 s: it ended inside the oncoming car (race bench, step 4a).
const RACE_PASS_BACK := 0.7
## Racer mode: a racer that has moved to another lane stays in it this long (s) before it looks
## for a lane or a pass again (the friend's "brief commitment to an overtaking side", F
## 2026-11-09). The player's car is in no lane's list, so behind it the lane just left always
## looked free: a racer changed lane and back every frame, never moved over, and followed a slow
## player down a two-lane road for 35 s (race bench, the first race from Leszczyńska).
const RACE_LANE_HOLD := 2.0
## The town's traffic in a racer's way (docs/design/race-ai.md 5, step 3 of the racer AI rebuild;
## the friend's "route score = driving time + traffic delay + risk penalty"): the seconds a
## racer expects to lose on a street (`race_delay`). It drives a share of the street behind
## someone, at RACE_STUCK_SPEED m/s instead of its own speed: RACE_STUCK[0] of a one-lane one-way
## street (no way past), [1] of a one-lane street with an oncoming road to pass on, [2] of a
## street with several lanes; and it loses RACE_STUCK_END s at the street's end and
## RACE_STUCK_LIGHTS s at each of its lights. All at `density` 1 (Busy), in proportion below it.
## Fitted by least squares on 252 bench races (tools/race_traffic.sh: three rivals over ten
## courses at Low, Normal and Busy, each street's seconds against the same street on clear
## roads). The numbers are the driver's: fitted again for step 4b's, which stands in a queue
## where step 4a's drove through it (the light's share was 1.5 s and the street's end 0.25 s,
## the oncoming road's 0.24; the old numbers gave this driver's races 16.5 % too short). They
## give a race's time in traffic to 15 %, of which 11 to 12 % is the town's draw of cars.
## (The fit's shares for the oncoming road and for several lanes are 0.47 and 0.43, the same
## within its noise; kept in the order the planner's check holds: lanes cost more.)
const RACE_STUCK := [0.77, 0.44, 0.46]
const RACE_STUCK_SPEED := 10.0
const RACE_STUCK_END := 0.7
const RACE_STUCK_LIGHTS := 7.4
## Out of the band of town cars round the view (MARGIN, and AWAY_ROOM m beyond it) a racer had
## empty streets: in Busy traffic a rival that left the player at the line came home up to 38 %
## sooner than alone among the town's cars (the race bench: Janusz in 107 s against 131 s,
## Zbyszek in 83 s against 135 s). Out there it owes each street's expected delay instead
## (`away_debt`, s) and pays by covering less ground a second: `away_pace` of its speed,
## 1 / (1 + debt / AWAY_TAU), moved AWAY_EASE a second at most so its speed over the ground has
## no steps. Back among real cars the debt is dropped.
const AWAY_ROOM := 15.0
const AWAY_TAU := 3.0
const AWAY_EASE := 0.3
## Turning back (docs/design/race-ai.md 5, step 3 of the racer AI rebuild: "nobody reacts to a
## blocked road"; before, a racer stood 1.5 s at a wall and drove through it). A racer with
## a plan (race_planner.gd) that finds its street blocked tells the plan, which shuts the street
## to it for the race and finds another way, and turns round. Blocked is: a wall, a parked car
## within WALL_SPAN m along every lane of the road and of the oncoming road, seen from WALL_SEE
## m; or the player's car standing in its way for BOX_WAIT s with no lane to pass in. It stops
## BACK_GAP m short (backing up to make that room when it is nearer) and makes a U-turn in the
## street at BACK_TURN m/s; on a one-way street it backs to the junction behind and out onto the
## road it came by, at BACK_SPEED m/s at most (the player's car's own reverse, car.gd
## `reverse_speed`), keeping BACK_CLEAR m from a car behind it. Boxed in behind as well for
## BACK_GIVE_UP s it does what a racer without a plan does (RACE_KNOT_LAST). A street it has turned
## back in already it drives on through (a wall: the knot rule), or, boxed by the player's car
## again, turns back in BACK_TRIES times at most a race. `back` says where it is in this:
## stopping for the block, backing up for room (and waiting for the oncoming lane), backing out
## to the junction, backwards through the junction's curve, making a U-turn or retreating from
## one. Its plan searches for the new way meanwhile, PLAN_SLICE states a frame (0.6 ms on a desktop, 1.5 ms at worst;
## the whole search in one frame is 12 to 55 ms by the length of the race).
const WALL_SEE := 40.0
const WALL_SPAN := 8.0
const BOX_WAIT := 3.0
## ... but not when the player's car only waits itself (step 4b; a rival made a U-turn behind a
## player who stood 4 s in the traffic on Książęca, 171 m before the finish, and came home 3 km
## and four minutes later): with a car within QUEUE_GAP m in front of the player's car along
## the racer's way, or a red or amber light there, the racer waits behind it as in any queue.
## And on a street with an oncoming road it waits BOX_WAIT_PASS s before it turns back: a gap
## to pass in comes sooner than the way round.
const QUEUE_GAP := 12.0
const BOX_WAIT_PASS := 8.0
## ... and where there is no way back either (a one-way street with cars behind it, a street
## its plan has no other way from), it goes round the player's car at walking pace
## (SHOULDER_SPEED m/s forward, SHOULDER_SIDE m/s sideways even as it stands), over the kerb if it
## must, SIDE_CLEAR m from the car's side, and back to its lane once past it; given up after
## SHOULDER_MOST s or when the player's car moves off. The last resort: the first race did not
## finish behind a player who parked on Tamka (race bench, Finishes).
const PLAYER_IN := 1.0
const SHOULDER_SPEED := 3.0
const SHOULDER_SIDE := 0.8
const SHOULDER_MOST := 20.0
const BACK_GAP := 5.0
const BACK_TURN := 3.5
const BACK_SPEED := 7.0
const BACK_CLEAR := 3.0
const BACK_GIVE_UP := 6.0
const BACK_TRIES := 3
const PLAN_SLICE := 150
## Two drivers with plans in one street: the one behind a car that backs out towards it, within
## BACK_FOLLOW m, takes the street for blocked too and backs out first; one about to turn into a
## street a car is backing out of (seen from BACK_SEE m before the junction) shuts that street in
## its plan and takes another way.
const BACK_FOLLOW := 25.0
const BACK_SEE := 40.0
## A car backing up looks this far behind its tail for a car in any lane (m).
const BACK_NEAR := 12.0
## Out of the street first, with another car still to come out after it (one backing out of that
## street, or the player's car slow within YIELD_SEE m in front of its nose): it backs YIELD_ROOM m
## on along the road it came out on and holds there, YIELD_WAIT s at most, so the other can come
## out and go first (two cars that back out of one street through one mouth stood nose to tail
## for good: the first wanted on through the mouth, the second out through it).
const YIELD_ROOM := 12.0
const YIELD_SEE := 22.0
const YIELD_WAIT := 8.0
const BACK_NONE := 0
const BACK_STOP := 1
const BACK_ROOM := 2
const BACK_OUT := 3
const BACK_CURVE := 4
const BACK_UTURN := 5
const BACK_YIELD := 6
const BACK_UTURN_REVERSE := 7
## Human rivals (F 2026-11-05: "never the skróty, never cut me off", docs/design/street-races.md
## section 9). Shortcuts (race_cuts.gd): a racer takes a cut it knows from the junction ahead when
## the cut and the road on from its far end beat the road route by RaceCuts.GAIN m, at most
## CUT_TOP m/s across the plaza (slower when it turns sharply in).
const CUT_TOP := RaceLine.CUT_TOP
## Mistakes: a racer that rolls its `race_mistake` at a corner takes it MISTAKE_FAST too fast and
## runs wide out of it: a slide of MISTAKE_SLIDE m/s outwards and MISTAKE_DAZE s of lifting off.
## A rival in a race rolls its own dice (`race_rng`) at every corner, seen or not: its mistakes
## are part of its skill and its time is its own. A driver without them (a crazy driver) rolls
## only within MISTAKE_NEAR m of the player, so it is seen.
const MISTAKE_NEAR := 110.0
const MISTAKE_FAST := 1.3
const MISTAKE_SLIDE := 4.5
const MISTAKE_DAZE := 0.8
## Snow (`snow`, weather.gd; F 2026-12-11: "cars should randomly slide on the road"): the town's cars
## (not racers, chasers, crazy drivers, buses or police) drive SNOW_SLOW slower and keep SNOW_HEADWAY
## more headway, and one coming to a corner (turn > 0.6) within MISTAKE_NEAR m of the player, seen,
## fishtails at SNOW_SLIP x snow of them: the racers' mistake (out wide, a moment off the gas).
const SNOW_SLOW := 0.15
const SNOW_HEADWAY := 0.4
const SNOW_SLIP := 0.12
## Wrong turns (Słoik's satnav): at a junction with a choice, more than WRONG_FAR m from the
## finish, a WRONG_CHANCE roll takes the second-best way (the route's distances bring him back).
## A racer with a plan (race_planner.gd) rolls only where a road out costs it real seconds
## (Plan.WRONG_LEAST to WRONG_MOST), and takes that one: its plan brings it back from anywhere.
## Such junctions are few (four or five in a race across the centre), so its roll is WRONG_SURE:
## about one race in sixteen goes by without the wrong turn.
const WRONG_FAR := 300.0
const WRONG_CHANCE := 0.2
const WRONG_SURE := 0.5
## Step 6a: the wrong turn is a moment the player sees (BACKLOG, "Słoik's wrong turn"): on the
## street he should not have taken he lifts off for WRONG_DAZE s (the satnav thinks again) with
## his hazard lights on for WRONG_SHOW s (race_signals.gd).
const WRONG_DAZE := 0.9
## Where no wrong road leads anywhere but into a U-turn (race_planner.gd `_turns_back`; F's playtest
## of 2026-11-22: Słoik up Krucza, round at its end and back down it, read as a broken car), the
## satnav's doubt instead: at a crossroads he brakes for WRONG_DOUBT s with his hazards on, about
## the seconds a wrong turn cost him, and drives on his way.
const WRONG_DOUBT := 10.0
const WRONG_SHOW := 2.4
## Step 6a, what a racer's headlight flash is read from (`held_up`): the seconds it has been
## within HELD_GAP m of a car going HELD_SLOWER m/s or more under the speed it wants, not in a
## pass. (A look only: it changes nothing in how it drives.)
const HELD_GAP := 14.0
const HELD_SLOWER := 3.0
## Blocking (Game AI Pro's "one lateral move"): a racer with the player BLOCK_BACK m or less behind
## it, catching up, rolls its `race_block` once in BLOCK_EVERY s; on a hit it moves across onto the
## player's line, once, and holds it for BLOCK_HOLD s (the player can still go round the other side).
const BLOCK_BACK := 22.0
const BLOCK_EVERY := 2.5
const BLOCK_HOLD := 2.2
## Cutting in: a racer passing the player with `race_block` from BLOCK_TIGHT pulls back in this many
## metres sooner (in front of the player's bumper, not a polite car's length ahead).
const BLOCK_TIGHT := 0.5
## The racing line (race_line.gd; docs/design/race-ai.md 5.2, step 4a of the racer AI rebuild). A
## racer with a plan drives its way as one line with a speed for every metre of it, where the
## town's cars (and the racers without a plan, until step 6b) keep to the lane's line, the
## junction's curve and one speed a junction: no stretch of the line asks for more sideways pull
## than the racer's grip, and it brakes for each bend in time. For that it knows its streets
## LINE_AHEAD m ahead at least (`way`: its plan's choices beyond the junction ahead, held as it
## comes to them; LINE_MORE m more are decided each time, WAY_MOST streets at most), and of the
## stretches of line built LINE_KEPT are kept at most.
## Its place moves over to a new line (a lane changed, its plan changed its mind) over LINE_BLEND
## m, driving the old line less and the new one more with every metre, so its heading has no
## step; where it cannot (in a junction's curve, the line dropped to turn round) the difference
## eases out by LINE_EASE m a metre driven.
## Beside its line (a pass, a lane change under way: `line_dyn`) it drives the line's own shape
## that far over: inside a bend its metres are fewer than the line's and its speed lower for the
## tighter turn (never taken as less than LINE_INSIDE of the line's metres), outside it they are
## more. It leaves its lane (a lane change, a pass over the centre line) only where the line
## pulls it sideways with less than LINE_BUSY of its grip: not into a bend, in it or out of it,
## where the two would add up to more than the car holds.
## Its effort (rivals.gd `effort_of`: behind, it pushes) works on the grip it takes a corner
## with, between GRIP_EFFORT_LEAST and GRIP_EFFORT_MOST of its own (`race_corner`: the effort
## itself, not cut to the road's racing speed as on a straight).
## At a corner it misjudges (MISTAKE_FAST) it is too fast from LINE_FAST m before the junction's
## curve to LINE_FAST m past it, though never faster than a car of RACE_GRIP_MOST m/s² holds the
## bend (the player's own car's grip: the race bench's honest car).
const LINE_AHEAD := 100.0
const LINE_MORE := 40.0
const WAY_MOST := 12
const LINE_KEPT := 400
const LINE_EASE := 0.12
const LINE_BLEND := 12.0
const LINE_INSIDE := 0.4
const LINE_BUSY := 0.5
const GRIP_EFFORT_LEAST := 0.85
const GRIP_EFFORT_MOST := 1.15
const LINE_FAST := 15.0
const RACE_GRIP_MOST := 19.0
## Race craft: behind a car that moves a racer brakes to CRAFT_LET m/s under its speed and no further, by CRAFT_BRAKE m/s2 at most.
const CRAFT_LET := 2.0
const CRAFT_BRAKE := 25.0
## Its nose this far (m) past a town car's tail: no use to brake for that one any more.
const CRAFT_INTO := 1.0
## ... it drives on as behind a car this far off (m) at this speed (m/s).
const CRAFT_OUT := Vector2(8.0, 4.0)
## The most its nose turns in a metre driven (rad): a car's tightest circle, not a turn on the spot.
const CRAFT_TURN := 0.25
## Overtake, contact, recover (docs/design/race-ai.md 8, step 4b of the racer AI rebuild). Until
## now a racer that passed over the centre line or slipped out of a knot stopped seeing cars
## (`squeeze`) for a time worked out when it set off, and slid sideways at 4 m/s from one frame
## to the next: the race bench counted 473 cars driven through in 196 races in traffic, 382 dead
## stops and a sideways pull of 23.6 m/s² in the worst sideways move.
## Now a racer on a street sees the cars by where they are (`_race_gap`): a car is in its way when
## the two bodies overlap across the road (BESIDE_GAP m to spare), whatever lane either is in, and
## the oncoming cars count as soon as its own side is over the centre line. So out for a pass it
## no longer sees the cars of its own lane, and does see the one that comes at it.
## It moves sideways as a car does (`_side_step`): its sideways speed builds up and falls off at
## SIDE_ACCEL m/s² (the pull the move asks of the car, on top of the line's), SIDE_SPEED m/s at
## most and never more than SIDE_SLOPE of its speed forward (a standing car does not move
## sideways), and never into a car that is alongside (`_side_room`: SIDE_CLEAR m kept).
## Behind a car it means to go round it stands RACE_GAP m short (room to steer out), and closes up
## to RACE_GAP_OUT m while it steers out.
const SIDE_ACCEL := 5.0
const SIDE_SPEED := 4.0
const SIDE_SLOPE := 0.4
## A racer slower than this (m/s) that edges round a stopped car (a swerve) turns its nose no
## further from its road than SIDE_SLOPE allows (`_place`).
const CRAWL_TURN_V := 3.0
## The most a crawling racer's nose turns from its road (rad): the angle of SIDE_SLOPE.
const CRAWL_TURN_MOST := atan(SIDE_SLOPE)
const SIDE_CLEAR := 0.45
const BESIDE_GAP := 0.2
## (A car alongside whose side is within SIDE_RUB m of its own is beside it, not in front: it
## moves away from it sideways as it drives on.)
const SIDE_RUB := 0.3
const RACE_GAP := 4.0
const RACE_GAP_OUT := 0.8
## The pass over the centre line (`_pass_start`, `_pass_drive`). Before it goes out it works out
## how long the pass takes and how far it goes (`_pass_plan`): from its own speed and pull, the
## speed of the cars ahead, and the whole row of them up to the first gap it can come back into
## (PASS_SLOT m and half the speed it has over the car beyond); PASS_MOST s at most, ending
## PASS_END m before the junction, with no bend of its line in it that takes more than LINE_BUSY
## of its grip. The oncoming lane it drives in must be clear for that far, for as far as an
## oncoming car comes meanwhile, and PASS_MARGIN m. It comes back PASS_IN m in front of the car
## it passed (PASS_IN_TIGHT cutting in on the player, BLOCK_TIGHT).
## Every frame of the pass it looks again: with room in its own lane before the next car it comes
## back; with the next car close it holds its side and goes on, if the plan from here still
## holds (PASS_KEEP m of margin: a pass is not given up for a metre); if not, it gives the pass
## up: behind the car it is beside it falls back (PASS_FALL m/s slower than that car) and comes
## in behind it; with its tail past that car's middle it finishes past that one car. After a pass
## given up it waits PASS_WAIT s before it tries again.
## A standing queue up to a junction it passes to the junction itself (the junction's curve
## brings it back to its lane), when it runs the lights, does not turn right there across the
## queue's front, and the oncoming road is clear all the way.
## The town's cars see a racer that is out of its lane by where it is (`_racers_out`, within
## OUT_SEE m in front of them): the oncoming car brakes for it too.
## No car is put down (`_try_spawn`) on a racer's own street within SPAWN_CLEAR m in front of it
## and its braking distance (at SPAWN_BRAKE m/s²), nor, while it is out of its lane, on the
## oncoming road within the metres the two close in SPAWN_PASS_T s (a car is put down at about
## SPAWN_V m/s): what a racer meets it must have been able to see coming.
const SPAWN_CLEAR := 25.0
## A clear start (F 2026-12-14, build 21: "when I launched the game a car was already stuck right
## behind me, waiting"): the first fill puts cars anywhere around the view, so one could start a
## few car lengths behind the player's car in its lane, drive up and queue behind it before the
## player had touched anything. No car is put down on a road going the player's way within
## BEHIND_CLEAR m behind a standing player's car (slower than STANDING_V m/s) and BEHIND_SIDE m
## across its line (its carriageway, not the oncoming one or a parallel street), at its level
## (BEHIND_LEVEL m). Any start spot: it reads only where the player's car stands. Cars that come
## up from further back later go round it as before (`blocked`, a free next lane).
const BEHIND_CLEAR := 70.0
const BEHIND_SIDE := 7.0
const BEHIND_LEVEL := 4.0
const STANDING_V := 1.5
## Racer AI step 5b (docs/design/race-ai.md 5.5): a wrong-way hop, one block of a small one-way
## street driven against its way (a race link of kind "wrong", race_cuts.gd `hop`), by a rival
## that dares (ladder.gd `hops`). The racer looks first and takes it only when the street is
## empty (`_hop_clear`): it decides HOP_DECIDE m before the place it could still stop from, so
## whichever way it goes on it has the room to brake for. No car on the street or on a curve into
## it, none standing by its kerb, nobody else hopping it, the player's car not in the way, and
## every car that means to turn into it far enough from its stop line to wait there (its braking
## distance and HOP_STOP m). From then until the racer is off the street the street is held
## (`_hop_held`): a car that would turn into it waits at its stop line as at a red light, and
## none is put down on it. A street not empty is refused for the race (RacePlanner.Plan
## `refuse`: its plan is searched again without the hop) and the racer takes its best other way.
const HOP_DECIDE := 12.0
## Sample the driven curve in metres. Allow the crossing window to move with a lane offset
## and with the Bézier's bend away from the chord used by the offline classifier.
const CUT_WALK_STEP := 2.0
const CUT_SPAN_PAD := 4.0
const CUT_WALK_MARGIN := 0.5
const CUT_LOOK_HZ := 10.0
const CUT_BLOCK_WAIT := 1.0
## Seconds a retreat may make no reverse progress before it looks forward again (_resume_cut).
const CUT_BACK_STALL := 1.5
const HOP_STOP := 6.0
## Look for the player's footprint along the whole hop at roughly this spacing (m).
const HOP_SAMPLE := 2.0
## Wait for the view or landing to clear before trying the ordinary turn-back manoeuvre.
const EDGE_TURN_WAIT := 5.0
const EDGE_RETRY := 1.0
const EDGE_GIVE_UP := 30.0
const SPAWN_BRAKE := 8.0
const SPAWN_PASS_T := 4.0
const SPAWN_V := 9.0
const PASS_SLOT := 10.0
const PASS_MOST := 7.0
const PASS_END := 6.0
const PASS_MARGIN := 10.0
const PASS_KEEP := 4.0
const PASS_IN := 2.0
const PASS_IN_TIGHT := 0.6
const PASS_FALL := 3.0
const PASS_WAIT := 1.5
const PASS_STEP := 0.2
const PASS_QUEUE := 6.0
const PASS_LEAST := 4.0
const OUT_SEE := 35.0
const OUT_OFF := 0.7
const OUT_BESIDE := 0.5
const OUT_NEAR := 22.0
const OUT_WAY := 6
## ... and a racer whose own side is over the centre line brakes for an oncoming car it would
## meet within OUT_MEET s (further off, its pass's plan answers for it). The player's car, to a
## racer that moves over beside it or passes it: PLAYER_LONG by PLAYER_WIDE m.
const OUT_MEET := 1.2
const PLAYER_LONG := 4.5
const PLAYER_WIDE := 1.9
## The same for what the player drives now (car.gd `refitted`: the sightseeing bus is longer), and its hit box.
var player_long := PLAYER_LONG
var player_wide := PLAYER_WIDE
var car_box := CAR_BOX
## What the player tows reaches so far behind its car (m; toilet_run.gd): who follows keeps behind that.
var player_tow := 0.0


func _init() -> void:
	_lane_moves = Manners.LaneMoves.new()
	scene_hint = Manners.SceneHint.new()


func fit_player(half: Vector2) -> void:
	car_box = Vector3(half.x * 2.0, CAR_BOX.y, half.y * 2.0)
	player_long = PLAYER_LONG - CAR_BOX.z + car_box.z
	player_wide = PLAYER_WIDE - CAR_BOX.x + car_box.x
## ... and the knot rule is the last resort only: a racer stands in a queue like any car, and
## slips through the car ahead only after RACE_KNOT_LAST s without moving (a ring of cars that
## wait for each other; the town's own cars give up on one after 8 s). A driver's own `race_knot`
## (ladder.gd `knot`: Kebabulo's few seconds) stands for it.
const RACE_KNOT_LAST := 30.0
## A town car in a junction's curve waits this long for a racer standing across its way before it
## goes on (the racer that ran a red is the one in the wrong; the 8 s for other crossing cars stays).
const KNOT_BOX_WAIT := 2.0
## A town car in view that has stood KNOT_STILL s (a red light lasts 30 s at most) with no red ahead is in
## a gridlock: it goes through what is in its way for KNOT_SQUEEZE s, and again every KNOT_AGAIN s.
const KNOT_STILL := 50.0
const KNOT_SQUEEZE := 6.0
const KNOT_AGAIN := 3.0
## A bus sent to a stop that is still not in its street's kerb lane this far (m) before the line gives the stop up.
const BUS_LANE_LAST := 12.0
## Cars across a junction (`_race_cross`). A racer took a crossing car for a car in its way only
## within 7 m, and after 1.5 s of waiting for one no longer: at speed that was a dead
## stop or a drive through (the race bench: most of the 382 dead stops). Now, coming to a
## junction, in it and just out of it, it looks along its own way (`_way_at`: its line, or its
## lane and the junction's curve) CROSS_SEE m and CROSS_TIME s of its speed ahead, CROSS_FAR m at
## most, a place every CROSS_STEP m, and along the way of each car round that junction that is
## not a car of its own lanes: a place both come to within CROSS_SLACK s of each other (and the
## time the two bodies take to clear it) is taken; it brakes to stop CROSS_KEEP m before it, with
## its own brakes, and goes when the other is through or would come later. A car that stands in
## its way it waits for RACE_CROSS_WAIT s (then the knot rule; a driver's own `race_cross_wait`,
## ladder.gd `cross_wait`, stands for it).
const CROSS_SEE := 10.0
const CROSS_TIME := 2.0
const CROSS_FAR := 40.0
const CROSS_STEP := 2.5
const CROSS_SLACK := 0.6
const CROSS_KEEP := 2.5
const RACE_CROSS_WAIT := 6.0
## ... and a car that stands with only its side in the racer's way (a queue at the mouth of the
## next street, where two lanes lie closer than two cars are wide: its middle SWERVE_LEAST m or
## more beside the racer's way) the racer steers round: up to SWERVE_MOST m aside, within its
## road (SWERVE_OVER m over the edge of the outer lanes at most) and not into a car alongside,
## held SWERVE_HOLD s after the last such car. Where that is not enough the car is in its way.
const SWERVE_CURVE := 1.5
const SWERVE_OVER := 0.4
const SWERVE_HOLD := 1.0
## Pole lamps: red, amber, green.
const LAMP_ON := [Color("#ff3b2f"), Color("#ffb21e"), Color("#43ff6e")]
const LAMP_OFF := Color("#2a2c2e")
## Their halos at night (linear colour, alpha = brightness).
const HALO := [Color(1.0, 0.08, 0.04, 0.9), Color(1.0, 0.45, 0.02, 0.85), Color(0.1, 1.0, 0.3, 0.8)]


class Driver extends NearCars.Row:
	## Rivals: their own car model, never despawned.
	var node: Node3D
	var persistent := false
	## The autopilot: not drawn, not in any lane (others see the player's car
	## instead), ignores lights and crossing cars but follows the car ahead.
	var ghost := false
	var body_slot := -1
	var length := 4.2
	var size := Vector3(1.8, 1.5, 4.2)
	var width_scale := 1.0  ## Compact parked skit cars share the body and lamp meshes.
	var upload_paint := Color.WHITE
	## The pose it was last drawn with, kept only while it is in `carriers`.
	var drawn := Transform3D.IDENTITY
	var paint := Color.WHITE:
		set(value):
			paint = value
			upload_paint = value
	## Loop 2c: which of its kind's shapes it is (models.gd TRAFFIC; the instance's custom alpha).
	var shape := 0
	## A long-haul lorry (lorries.gd): where its hitch and its trailer's axles are, and the headings of
	## the tractor and the trailer.
	var lorry := false
	var hitch := Vector2.INF
	var axles := Vector2.ZERO
	var cab_yaw := 0.0
	var trail_yaw := 0.0
	var edge := -1
	var lane := 0
	var s := 0.0
	var seg := 0
	var off := 0.0
	var off_target := 0.0
	var next_edge := -1
	var next_lane := 0
	var next_reg := -1
	var reg := -1
	## Primary registration changes at the centreline. The reservation owns the sweep;
	## the physical interval stays live while any part of the body overlaps a second lane.
	var move_state := LaneMove.Move.FOLLOW
	var move_reason := LaneMove.MoveReason.BLOCKED
	var move_from_lane := -1
	var move_to_lane := -1
	var move_edge := -1
	var move_next_edge := -1
	var move_from_off := 0.0
	var move_to_off := 0.0
	var move_started_at := 0.0
	var move_duration := 0.0
	var move_speed_limit := INF
	var move_span := Vector2.ZERO
	## Neighboring slices of the reserved two-lane corridor, as (edge, source, target).
	var move_before := Vector3i(-1, -1, -1)
	var move_after := Vector3i(-1, -1, -1)
	var move_before_length := 0.0
	var move_edge_length := 0.0
	var move_side := Vector2.ZERO
	var move_source_held := false
	var move_reservation := -1
	var move_generation := -1
	var move_retry := 0.0
	var move_wait_since := -1.0
	var move_requested_at := -INF
	var move_request := -1
	var move_request_lane := -1
	var move_request_room := 0.0
	var move_signalled_at := 0.0
	var move_progress := 0.0
	var move_curve_from := 0.0
	var move_distance := 0.0
	var move_obstacle_at := INF
	## Check this lane's S5m landing only while its selected connector can reduce lanes.
	var move_merge_possible := false
	var near_occupant := -1
	## Position in the registered lane; negative of the lane start on the way in.
	var ls := 0.0
	var in_conn := false
	var cu := 0.0
	var conn := PackedVector2Array()
	var conn_len := 1.0
	## The control hull's bounds for a wrong-way hop, cached when its curve is chosen.
	var hop_bounds := Rect2()
	## Racer mode: the share of its speed it moves along the curve at (1: all; less on a curve
	## tighter than a car turns, RACE_TURN_RADIUS).
	var conn_pace := 1.0
	var conn_y0 := 0.0
	var conn_y1 := 0.0
	var v_turn := 10.0
	var v := 0.0
	var speed_factor := 1.0
	var accel_factor := 1.0
	var manner_profile := false
	var temperament: int = 1
	var manner_headway := 1.1
	var manner_base_speed := 1.0
	var manner_base_accel := 1.0
	var politeness := 0.35
	var decision_phase := 0.0
	var manner_stop_reason := 0
	## Ordinary passing intent. Leader identity survives pooled slots and straight connectors.
	var slow_leader_generation := -1
	var slow_leader_since := 0.0
	var ovt_check_at := 0.0
	var balance_check_at := 0.0
	var ovt_opportunity_seen := false
	var ovt_leader_id := 0
	var ovt_leader_generation := -1
	var ovt_home_lane := -1
	var ovt_previous_home_lane := -1
	var ovt_deadline := 0.0
	var ovt_return_ready_at := INF
	var ovt_completed := false
	var ovt_return_offered := false
	var ovt_service := false
	var hazard_ttc := INF
	var hazard_generation := -1
	var hazard_until := 0.0
	var brake_lamp_hold := 0.0
	var town_brake_lamp := false
	var brake_pitch := 0.0
	## How it lies on the slope of its road (`road_lie`): nose down (x) and right side up (y) in radians, and how
	## far its middle stands over `pos` (z); then the same it is moving to.
	var lie := Vector3.ZERO
	var lie_to := Vector3.ZERO
	var hard_brake_active := false
	var skid_ready_at := 0.0
	var hazard_lamp_until := 0.0
	var nervous_stop_until := 0.0
	## Held still for this long (gps_moments.gd's app taxi).
	var stun := 0.0
	## The driving-feel loop: seconds left of the daze after the player hit it (coasting, shoved).
	var daze := 0.0
	## The driving-feel loop: sliding sideways off its line after a hit (m/s, + towards + off).
	var slide := 0.0
	## Seconds left from the Mid2 impact. Horn/lamps can read this timer for the hit accent.
	var hit_flash := 0.0
	var hit_yaw := 0.0
	var hit_spin := 0.0
	var hit_slide := 0.0
	var hit_offset := 0.0
	var hit_room := 0.0
	var hit_retry := 0.0
	var hit_velocity := Vector3.ZERO
	var held := false
	var still := 0.0
	## Seconds stopped in the current obstruction episode.
	var blocked := 0.0
	var obstruction_reason := 0
	var obstruction_generation := -1
	var obstruction_edge := -1
	var obstruction_lane := -1
	var obstruction_horn_state := 0
	var horn_ready_at := 0.0
	var attempt_ready_at := 0.0
	var reverse_used := false
	## A race_recovery.gd and a race_commit.gd. Not typed so: those scripts name this one's types, and two
	## scripts that name each other in their fields are both held in memory (tools/check_load_memory.gd).
	var recovery: RefCounted
	var squeeze := 0.0
	var yaw := 0.0
	var clip := 1.0
	var visible := false
	## Time not yet driven (cars out of sight update every other frame).
	var pending := 0.0
	## Racing: distances to the finish for every node (empty = wander).
	var route := PackedFloat32Array()
	var finish := -1
	## The session's finish checks: centre x and z, circle radius, and road-distance threshold.
	var finish_zone := Vector4.ZERO
	## A racer's plan (race_planner.gd Plan; null: none): the way on at each junction by the
	## seconds to the finish for this racer, where `route` goes by the metres. `plan_edge` is the
	## edge the plan last chose a way on for (it holds that way: Plan.choose's `held`), and
	## `wrong_edge` the edge it took a wrong turn from (kept until the turn is made).
	var plan = null
	var plan_edge := -1
	var wrong_edge := -1
	## ... and where its street enters the finish's circle (the s along it, from the plan's `ends`;
	## INF: nowhere ahead of it): from there on it is home, as at the end of a street into the
	## finish's junction.
	var end_from := INF
	## Turning back at a blocked street (BACK_* above): where it is in it, the s it backs up to
	## for room, its speed backwards (m/s; `v` is 0 meanwhile: to the cars round it a car that
	## backs is a car that stands), the seconds it has waited (boxed by the player's car, or with
	## no room behind), and how often it has turned back this race.
	var back := 0
	var back_to := 0.0
	var back_v := 0.0
	var back_wait := 0.0
	var turns_back := 0
	## ... and the road it comes out on, at whose end it takes the new way (-1: none): the
	## oncoming road after a U-turn, the road into the junction behind after backing out (its lane).
	var back_edge := -1
	var back_lane := 0
	## The edge and lane it came by (-1: unknown), to back out of a one-way street the way it came.
	var prev_edge := -1
	var prev_lane := 0
	## Where on `next_edge` the curve under way ends (< 0: at its start): a U-turn in the street
	## ends across the road, not at a junction.
	var conn_end := -1.0
	var arrived := false
	var run_red := false
	## Boundary hold, retry times within it, and a stall signal for diagnostics and test drivers.
	var edge_wait := -1.0
	var edge_land_at := 0.0
	var edge_turn_at := EDGE_TURN_WAIT
	var edge_failed := false
	## A jump may only use a departure/landing pair once per objective.
	var edge_visits: Dictionary[Vector2i, bool] = {}
	## Failed departure roads. A chase's plan expires these with its other blocked roads.
	var edge_exits: Dictionary[int, bool] = {}
	## Racer mode (RACE_CLASS_TOP above): the car's top speed (m/s; 0: none, the road's limit ×
	## speed_factor), acceleration (m/s²; 0: the town car's IDM), corner grip (m/s²), the braking it
	## plans a corner with (m/s²; 0: RACE_DECEL × 0.7), the share of the road's racing speed its
	## skill holds on a straight and its effort on top of that (rivals.gd `effort_of`: 1 its own
	## pace; never past the road's racing speed), its effort in a corner (the same effort without
	## that cut: a racer at the car's top has nothing more on a straight and still pushes through
	## the bends), and a pass over the centre line under way (s left, its offset).
	var race_top := 0.0
	var race_accel := 0.0
	## The shared speed curve's exponent (pull_curve.gd, set by race_session.gd `arm_racer`): the
	## racer pulls race_accel × (1 - (v / its car's top)^race_p) like the player's car; 0 the old
	## racer pull (crazy drivers, the fire engine, test ghosts): × (1 - (v / v0)^4) towards its target.
	var race_p := 0.0
	var race_lat := 7.0
	var race_brake := 0.0
	var race_share := 1.0
	var race_effort := 1.0
	var race_corner := 1.0
	## Catch-up (race_session.gd CATCH_*): over 1 a rival far behind the player drives this many
	## times its straight's speed, past the road's racing speed and the car's top (RACE_BOOST_TOP),
	## pulling and braking this many times harder.
	var race_boost := 1.0
	## Seconds of following room used by the racer braking model.
	var race_headway := RACE_HEADWAY
	## Race craft (race_craft.gd, a closed race): it says where beside the racing line this racer drives
	## (`craft_beside`, m to the right, within `craft_span`), the other racer or the player's car it brakes for
	## (`craft_gap`, `craft_v`) and its straight-line speed now (`craft_pace`). Two racers with it leave each
	## other to it; the town's cars and the junctions stay this script's.
	var craft := false
	var craft_beside := 0.0
	var craft_span := Vector2.ZERO
	var craft_gap := INF
	var craft_v := 0.0
	## That car moves and nothing stands behind it: a touch is a rub, no reason to stop.
	var craft_rub := false
	var craft_pace := 1.0
	var pass_t := 0.0
	var pass_off := 0.0
	## Racer mode: the seconds it still holds the lane it has just moved to (RACE_LANE_HOLD).
	var lane_hold := 0.0
	## Step 4b (SIDE_* and PASS_* above): its sideways speed (m/s, + to the right); in a pass,
	## whether it cuts in, the speed it is held to while it gives the pass up (INF: none), and the
	## seconds before it tries a pass again.
	var off_v := 0.0
	## ... and steering round a car that stands with its side in its way (SWERVE_* above): how far
	## aside it means to be (m, + to the right), how far it is, and the seconds it still holds it.
	var swerve := 0.0
	var swerve_now := 0.0
	var swerve_t := 0.0
	## Step 4b: going round the player's stopped car (SHOULDER_* above): the side (-1 left, 1
	## right; 0 not), and the seconds left for it.
	var shoulder := 0.0
	var shoulder_t := 0.0
	## Step 4b: what `_race_cross` saw at its last look (`look_tick`, the traffic's `_tick`).
	var look_gap := INF
	var look_seen := false
	var look_tick := -2
	var look_distance := INF
	var look_obstacle := 0
	var pass_tight := false
	## ... whether it has come up beside a car yet (until then the car in front is the one it
	## set out to pass, however much room there is behind it), and whether it is falling back.
	var pass_by := false
	var pass_back := false
	var pass_cap := INF
	var pass_wait := 0.0
	## Racer mode, out of the town's cars (AWAY_* above): the seconds of expected traffic delay it
	## still owes, and the share of its speed it covers ground at meanwhile.
	var away_debt := 0.0
	var away_pace := 1.0
	## Racer stats for the race log: seconds stopped (under 1 m/s) and the passes made.
	var race_still := 0.0
	var race_passes := 0
	## Human rivals (RACE_* / CUT_* above): the shortcuts it knows ({node: [to, metres, ...]},
	## race_cuts.gd), its chance of a mistake per corner, wrong turns left, its chance of blocking;
	## on a cut now, a mistake under way (+1/-1: the side it runs wide to), a block (s left, its
	## offset, s to the next roll); and the counts for the race log and rivals.gd's lines.
	var cuts := {}
	var race_mistake := 0.0
	var race_wrong := 0
	var race_block := 0.0
	## Racer AI step 6a (docs/design/race-ai.md 6.1): how much clear oncoming road it wants for a
	## pass over the centre line (× PASS_MARGIN and PASS_KEEP: ladder.gd `dare`), and what its
	## lights are read from (race_signals.gd): its pull this frame (m/s², under 0 braking), the
	## seconds it has sat behind a slower car with no way past, and the seconds left of its
	## satnav's moment after a wrong turn (WRONG_SHOW: it lifts off, hazards on).
	var race_dare := 1.0
	## Kebabulo's nerve (ladder.gd `knot`, `cross_wait`; F 2026-12-03: "waits at the roundabout for
	## other cars"): the seconds it stands in a queue before it slips through (the knot rule,
	## RACE_KNOT_LAST for everyone else) and waits for a car standing across its way (RACE_CROSS_WAIT).
	var race_knot := RACE_KNOT_LAST
	var race_cross_wait := RACE_CROSS_WAIT
	var accel_now := 0.0
	var held_up := 0.0
	var wrong_t := 0.0
	## A rival's own dice for its wrong turns and mistakes (rivals.gd `arm_racer`; null: none). The
	## traffic's dice are shared with every car on the road, so a rival that rolled them made its
	## human moments where the player's car happened to shift the sequence: on the race bench
	## Słoik took no wrong turn alone and one with a player, 34 % slower.
	var race_rng: RandomNumberGenerator
	var on_cut := false
	var mistake_side := 0.0
	## Its `mistake_side` is a snow fishtail (traffic SNOW_SLIP), played only if seen as it comes out.
	var snow_slip := false
	var block_t := 0.0
	var block_off := 0.0
	var block_wait := 0.0
	var cuts_taken := 0
	var cuts_refused := 0
	## Directed cut refusals live for the race, including when its next leg is planned.
	var no_cut: Dictionary[Vector2i, bool] = {}
	var cut_refused: Callable
	var cut_pending := false
	var cut_roads := PackedFloat32Array()
	var cut_road_edge := -1
	var cut_check_slot := -1
	var cut_check_phase := 0.0
	var cut_checked := Vector3i(-1, -1, -1)
	var cut_checked_line: RaceLine.Path
	var cut_wait := 0.0
	var cut_reversing := false
	var trace: Callable
	## Of those, the race links (yards, car parks, alleys: race_cuts.gd), for the race bench.
	var links_taken := 0
	## Step 5b: a wrong-way hop it has looked down and is taking (the street is held for it until
	## it is on the next one), the hops taken and those refused (the street was not empty).
	var hop_go := false
	var hops_taken := 0
	var hops_refused := 0
	var mistakes := 0
	var wrong_turns := 0
	## The satnav's doubt is due on this street (WRONG_DOUBT; set where its way on is chosen).
	var doubt := false
	var blocks := 0
	## The racing line (LINE_* above; null: none, it drives the lanes and the curves). `line_q` is
	## its street's place among the line's streets and `line_i` the point of the line it is at;
	## `line_cuts` the shortcuts' curves among the line's junctions (race_line.gd `path`);
	## `line_dyn` how far beside the line it is (m to the right: a pass, a lane change under way, a
	## slide) and `line_carry` what is left of its step over to a new line (m on the ground);
	## `line_was` the line it drove before this one while it moves over from it (its street's
	## place among that line's and a point of it, like `line_q` and `line_i`), `line_blend` the
	## metres driven since;
	## `line_grip` the grip its speeds were worked out for, `line_fast` whether with a mistake;
	## `line_full`: the line reaches its finish; `line_wait`: s before it asks for more of it again.
	var line: RaceLine.Path
	var line_q := 0
	var line_i := 0
	var line_cuts: Array = []
	var line_dyn := 0.0
	var line_carry := Vector2.ZERO
	var line_was: RaceLine.Path
	var line_was_q := 0
	var line_was_i := 0
	var line_blend := 0.0
	var line_grip := 0.0
	var line_fast := false
	var line_full := false
	var line_wait := 0.0
	## The streets it has decided on beyond `next_edge`, in order; of each, whether the junction
	## into it is a shortcut and whether it is a wrong turn (rolled when it was decided); and
	## `way_rolled`: the way on from its street has had its roll for a wrong turn.
	var way := PackedInt32Array()
	var way_cut := PackedByteArray()
	var way_wrong := PackedByteArray()
	var way_rolled := false
	## The physical junction movement and its preview for a competitive driver.
	var commit: RefCounted
	## The street from whose end a shortcut was last counted (`cuts_taken`: once a street, though
	## its way on is chosen again and again, and a way decided ahead comes as a shortcut already).
	var cut_edge := -1
	## Stay inside the strongly connected core (rivals), so they never leave the map.
	var core_only := false
	## A car crossing our path in a junction box: gap to it and its speed.
	var cross_gap := INF
	var cross_lead: Driver
	var cross_v := 0.0
	## Waiting on crossing cars for long (a knot of cars yielding in a ring) makes
	## a car ignore them for a moment.
	var cross_wait := 0.0
	var cross_ignore := 0.0
	var cross_traffic := 0
	## Trams have right of way, so their clearance is independent of the road-car look and its cache.
	var tram_gap := INF
	## Loop 3g-1, police cars: the light bar flashing (SIREN), a roaming patrol (spawned by the
	## band), parked off the lane (a speed trap's car, a blocker, a roadblock: not driven, not
	## in any lane, `off` metres right of the centreline, `park_yaw` its heading), chasing (its
	## own top speed `v_cap`, slows to SIREN_SLOW at reds and runs them, never arrives),
	## `keep_gap` metres it keeps behind the player's car, and `goal`: where it heads at a
	## junction its route doesn't reach (distances_to's max_cost).
	var lights := false
	## The light mode in the submitted body. Police behaviours run after traffic writes it.
	var lights_drawn := false
	var patrol := false
	var parked := false
	var park_yaw := 0.0
	var chase := false
	var v_cap := 0.0
	var keep_gap := 2.4
	var goal := Vector2.INF
	## Any car: giving way to a police car with its lights on (seconds left: the kerb lane, slow).
	var yield_t := 0.0
	## ... and how far it has pulled over for it, m right of its lane (siren_way.gd `aside`).
	var aside := 0.0
	## Runs from a siren behind it (street_pursuit.gd): never gives way to one.
	var flees := false
	## A police car with its lights on: seconds its way between the cars ahead still holds
	## (siren_way.gd `steer`; the way itself is `swerve`).
	var way_t := 0.0
	## ... and it went off on such a way: until it is back in its lane it minds the cars beside it.
	var way_back := false
	## A police chaser about to turn round (police/turn_round.gd): the speed it turns at (0: it does
	## not) and where on its street.
	var turn_v := 0.0
	var turn_s := 0.0
	## The night-buses loop (buses.gd): a bus sent to a stop drives there (its route) and stops
	## with its front at `halt_s` on edge `halt_e` (-1: none), moves `halt_pull` m towards the
	## kerb, stands `halt_wait` s (`halting` while it does; INF: until buses.gd lets it go) and
	## drives on as any bus. `tag` is buses.gd's: what the bus is doing for it ("" = nothing).
	var halt_e := -1
	var halt_s := 0.0
	var halt_pull := 0.0
	var halt_wait := 0.0
	var halting := false
	var tag := ""
	## City-life satire #1 (loud_cars.gd): a loud supercar (kind TAXI, shape TAXI_SUPERCAR): it
	## drives quicker and pulls away harder; loud_cars.gd revs it when it passes the view.
	var loud := false
	## Road life (2026-11-26, actor.gdshader DRESS): a CAR's dressing (DRESS_*: the driving school's
	## Elka, a wedding car), and a VAN standing on its hazard lights (the dostawczak, crash_scenes.gd).
	var dress := 0
	var hazard := false
	## A wedding car that slips through reds with the racers' caution: the quest's convoy
	## (wedding_convoy.gd), which stood for minutes in busy traffic. The street's own weddings wait.
	var slips_lights := false
	## The car going onto a laweta keeps its lenses but switches off its road lights.
	var road_lights_off := false
	## Rendering requests only. The indicator starts lit each time its direction changes.
	## Town manners remember an occurrence across temporary relocations.
	var scene_glance := 0
	var scene_glance_until := 0.0
	var scene_home := -1
	var scene_bypass := 0
	var scene_departure_at := -INF
	var indicator := Indicator.OFF:
		set(value):
			if value != indicator:
				indicator = value
				_indicator_age = 0.0
				_lamp_bits = (_lamp_bits & ~INDICATOR_MASK) | (int(value) << INDICATOR_SHIFT)
	var brake_lamp := false:
		set(value):
			brake_lamp = value
			_lamp_bits = (_lamp_bits | BRAKE_BIT) if value else (_lamp_bits & ~BRAKE_BIT)
	var flash := false:
		set(value):
			flash = value
			_lamp_bits = (_lamp_bits | FLASH_BIT) if value else (_lamp_bits & ~FLASH_BIT)
	var _lamp_bits := 0
	## A bike's rider: his helmet and jacket (moto_models.gd rider_bits); 0 on every other kind.
	var rider_bits := 0
	var _indicator_age := 0.0
	## Crazy drivers (CRAZY_* above): 0 a town car, 1 a Szkoda Oktawia taxi, 2 a Szprynter
	## courier, 3 the Pasatini.
	var crazy := 0
	## A bike (Kind.BIKE, bike_riders.gd): its top speed (m/s; 0: the road's), its lean into a
	## turn (rad) and the yaw it last leaned by.
	var bike_top := 0.0
	var lean := 0.0
	var lean_yaw := 0.0

	## Bind the identity as well as the height so recycling the driver releases
	## its old caption, even when the next car gets the same slot and kind.
	## Its share of the town's speed, for a street scene that borrows it: x with the town's manners on, y with them off
	## (`_drive` reads only one of the two). A scene sets both and hands back what it found.
	func pace() -> Vector2:
		return Vector2(speed_factor, manner_base_speed)

	func set_pace(share: Vector2) -> void:
		speed_factor = share.x
		manner_base_speed = share.y

	func speech_anchor(height: float) -> Callable:
		return _speech_mouth.bind(generation, slot, kind, height)

	func _speech_mouth(birth: int, row_slot: int, vehicle_kind: int, height: float) -> Vector3:
		return pos + Vector3.UP * height if active and generation == birth and slot == row_slot and kind == vehicle_kind else Vector3.INF

	## The next glance is shorter when this voice is moving towards the player.
	func street_velocity() -> Vector3:
		var basis := Basis(Vector3.UP, yaw)
		return -basis.z * (v - back_v) + basis.x * off_v


signal bumped_driver(d: Driver)
## F 2026-12-20: the player's car threw a bike's rider at `at`, meeting it at `closing` m/s; `keep`
## and `nudge` are the car's answer (collide_rules.gd `bike_keep`: main.gd hands them to car.gd
## `apply_soft_cost`).
signal bike_hit(at: Vector3, closing: float, keep: float, nudge: Vector3)
## A pooled collider has lost its driver, before it can be assigned to another one.
signal body_released(body: AnimatableBody3D)
## A hard braking episode near the player requests one positional skid.
signal hard_braked(at: Vector3)
## A racer found its street blocked and turns back (BACK_* above): its plan has shut the street;
## the race's owner gives it the metres left without that street (`reroute`).
signal turned_back(d: Driver)
## Step 5b: a racer found the one-way street of a wrong-way hop not empty and takes another way:
## its plan has dropped the hop (`plan.no_hop`); the race's owner gives it the metres left without
## it (`reroute`).
signal hop_refused(d: Driver)

## Filled by the owners of the walkers, using their existing movement updates.
var walker_index := WalkerIndex.new()
## The boar crossing's directed edges and crossing metres. Empty while the road is free.
var crossing_lines: Dictionary[int, float] = {}
var _cut_refresh: Array[Callable] = []
var _committed_cuts: Dictionary[Driver, bool] = {}
var _cut_phase_seed := 0
## A car has been held up behind the player's stopped car for a while (it may shout).
signal blocked_by_player(d: Driver)
## A town driver requests a horn at a parked or stalled leader.
signal obstruction_horn(d: Driver)
## A patrol or other emergency vehicle was hit. Read last_bump_own for offences.
signal bumped_police(d: Driver, speed: float)
signal bumped_siren(d: Driver, speed: float)
## The player's approach share in m/s, set for synchronous traffic bump listeners.
var last_bump_own := 0.0
## Loop 3g-1: a police car came into the band (a patrol) or left it (any police car).
signal police_spawned(d: Driver)
signal police_released(d: Driver)
## Racer AI step 6b part 3: a crazy driver came into the band (or the race bench made one,
## `add_crazy`) or left it (crazy_drivers.gd's fares, crazy_route.gd, join and leave).
signal crazy_spawned(d: Driver)
signal crazy_released(d: Driver)
## The night-buses loop: a bus sent to a stop (send_to_stop) stands there now, pulled in; and
## one let go (its stand over) drives on.
signal bus_halted(d: Driver)
signal bus_left(d: Driver)

var graph: LaneGraph
var map: Node3D
var cam: Camera3D
## PT-66: setup yields during loading, so wait for all pools and lamps before using them.
## This also keeps spawning out of partially built pools (PT-58).
var _ready_done: bool = false
## Quality (v0.9) × the Traffic setting (loop 2a): scales how many cars fill the view
## (1 = High, Busy). A change applies at once: the view's car count is worked out again.
var density := 1.0:
	set(value):
		density = value
		_target_at = Vector2.INF
## Spawning cars; rivals and the ghost drive even when this is off.
var spawning := true
## Bench A/B switch for competitive recovery.
var active_recovery := true
## Bench A/B switch for the C6a junction, choice and recovery policy.
var commit_preview := true

## Set by the game every frame.
var player_pos := Vector3.ZERO
var player_vel := Vector3.ZERO
var player_yaw := 0.0
## A car that crosses a pavement asks for the people index (parking_moves.gd).
var people_wanted := false
## The cars that stand or roll across a pavement: walkers wait beside them (pedestrians.gd).
var across: Array[Driver] = []
var brake_look_cursor := 0
var brake_lane_movers: Array[Driver] = []
var player_on_road := true
## The city objects plan, step 6: the player car's collision preset (collide_rules.gd; main.gd sets
## it with the car's from `--collide=`). With a v2 preset a hit car slides off its line by the hit's
## angle (`_shove`, collide_rules.gd shove_side) and a bus's body says it is heavy (meta `heavy`:
## the car answers it as a wall).
var collide := CollideRules.V1:
	set(preset):
		if preset != collide and collide == CollideRules.MID2:
			while not _hit_drivers.is_empty():
				_clear_hit(_hit_drivers.back())
		collide = preset
## How long the last update took, for --bench.
var last_usec := 0
var visible_count := 0
## Loop 3g-1: roaming patrol cars to keep in the band (police.gd sets it from the Traffic level;
## 0 = none), how far from the player a new one may appear (the chase cooldown: 200 m), and the
## seconds before the next may come (police.gd sets it when one leaves the band).
var police_target := 0
## Promo shots (main.gd --promo-at, F 2026-11-21): buses keep their lane (a lane change mid-shot
## read as a bus jumping sideways).
var steady_buses := false
var police_min_dist := 0.0
var patrol_wait := 20.0
## Patrol cars spawned so far (every third is the van).
var _patrol_spawns := 0
## The night-buses loop (vision.md 3.5): the buses show an N route sign (buses.gd sets it from
## the clock, 22:30-05:00). The BUS MultiMesh swaps its mesh for the bus with the sign (the
## same surface, material and instances: +0 draw calls, no shader change).
var night_sign := false:
	set(value):
		if value == night_sign:
			return
		night_sign = value
		if _ready_done:
			_apply_bus_sign()
static var _bus_night: Dictionary[bool, ArrayMesh] = {}
## Police cars with their lights on this frame (traffic ahead gives way to them).
var _sirens: Array[Driver] = []

var _active: Array[Driver] = []
var _free: Array[Driver] = []
var _lane_cars: Array = []
## Manners.LaneMoves and Manners.SceneHint, made in _init and not typed so: see Driver.recovery.
var _lane_moves: RefCounted
var scene_hint: RefCounted
var _mm: Array[MultiMesh] = []
var _rich_bodies := false
var _want_rich_bodies := false
var _fixed_body_builders: Dictionary[int, Callable] = {}
var body_upgrade_pending := false
## Headlight pools for each kind, drawn from the same instance buffer (night only).
var _beam_mm: Array[MultiMesh] = []
var _beam_mmi: Array[MultiMeshInstance3D] = []
var _buf: Array[PackedFloat32Array] = []
var _near_cars := NearCars.new()
## The nearest of the other kinds wear its bodies (the street lens; the level's `lens_fleet`).
var _near_fleet := LensFleet.new()
var _far_nodes: Array[MultiMeshInstance3D] = []
var _brake_visuals: Array[Driver] = []
var _free_slots: Array[PackedInt32Array] = []
var _scene_police_driver: Driver
var _counts := PackedInt32Array([0, 0, 0, 0, 0, 0])
## Loop 2c: instances each MultiMesh draws (its highest slot in use + 1), and this frame's.
var _drawn := PackedInt32Array([0, 0, 0, 0, 0, 0])
var _top := PackedInt32Array([0, 0, 0, 0, 0, 0])
## A collider keeps its slot and shape as the pool lends it to different drivers.
class PooledBody extends CollideRules.ContactBody:
	var slot := 0
	var box := BoxShape3D.new()
	var heavy_meta := -1
	var pose_yaw := 0.0
	var pose_basis := Basis.IDENTITY

var _bodies: Array[PooledBody] = []
var _body_driver: Array = []
var _hit_drivers: Array[Driver] = []
var _hit_box := BoxShape3D.new()
var _hit_probe := RID()
## Slot 0 is for a driver outside the body pool. Each pooled slot has its own exclusion.
var _hit_queries: Array[PhysicsTestMotionParameters3D] = []
var _hit_result := PhysicsTestMotionResult3D.new()
## PT-55 (2026-11-16): the cars within BODY_RANGE of the player this physics frame and their
## squared distances, kept between frames so the pick allocates nothing.
var _body_near: Array[Driver] = []
var _body_d2 := PackedFloat32Array()
var _rng := RandomNumberGenerator.new()
## The racing lines of this map (race_line.gd: the stretches built, shared by every racer).
var _line: RaceLine
## City-life satire #1: the loud supercars out now, the most at once, their generator.
var loud_count := 0
var loud_target := 3
var _loud_rng := RandomNumberGenerator.new()
var _manner_rng := RandomNumberGenerator.new()
var _horn_rng := RandomNumberGenerator.new()
var _race_traffic_owner: WeakRef
## The living town (ADR-0047: tempers, braking for cut-ins, signalled lane changes, overtaking).
## Off in the shipped game: on the Samsung A56 it costs 0.3 ms of the traffic step. Off means that
## town cars drive as they do round a street race. --town-manners turns it on.
const TOWN_MANNERS := false
var town_manners := TOWN_MANNERS
## The off switch of "smarter police" item 1 (2026-12-22): false, or --police-old-way, and town cars
## give way to a siren as before (the kerb lane, 18 km/h), nobody drives between them and no chaser
## turns round (siren_way.gd, police/turn_round.gd).
const SIREN_WAY := true
var siren_way := SIREN_WAY
## Crazy drivers: out now, the most at once, the Pasatinis out (one at most), their generator.
var crazy_count := 0
var crazy_target := 3
var pasat_count := 0
var _crazy_rng := RandomNumberGenerator.new()
## 0..1, how snowy the roads are (main.gd from weather.gd `snow`; see SNOW_*).
var snow := 0.0
var _snow_rng := RandomNumberGenerator.new()
## Road life stage 2: the lawetas' generator.
var _tow_rng := RandomNumberGenerator.new()
## F 2026-12-20: the share of town-car spawns that are bikes (main.gd: BIKE_SHARE in a normal
## launch, none in a test run, --bikes=X), their generator, and the crashes (bike_riders.gd: the
## thrown riders; made in setup).
var bike_share := 0.0
var _bike_rng := RandomNumberGenerator.new()
var bikes: BikeRiders
var lorries := Lorries.new()
## Whether the player's car's collider is on (main.gd `_feed_life`; false: a bench ghost or the
## autopilot riding a route: it throws no bike rider). Its heading is `player_yaw` above.
var player_hits := true
## The last physics step's player pose for the swept hit (INF: none yet).
var _hit_prev_pos := Vector3.INF
var _hit_prev_yaw := 0.0
## The last frame's length: the bikes move once a frame, so a bike's step between two hit tests is
## a frame's (at 30 fps two physics steps), not a physics step's.
var _frame_dt := 1.0 / 60.0
## Road life (2026-11-26): the Elkas' share (main.gd --elka=X; 0: none), the Elkas out now, their
## generator.
var elka_share := 0.0
## More taxis among the newly born town cars, while the street looks for a wild one (kamikaze_taxi.gd).
var taxi_wish := 0.0
## Cars with something on their roof (roof_cargo.gd): their drawn pose is kept each frame.
var carriers: Array[Driver] = []
var elka_count := 0
var _elka_rng := RandomNumberGenerator.new()
## Loop 2c: picks the shapes, apart from _rng so where and what kind of car spawns is as before.
var _looks := RandomNumberGenerator.new()
var _tick := 0
## Cars in or near a junction box this frame (see _junction_conflicts); the
## trams read it too.
var junction_cars: Array[Driver] = []
## Testing aid (--traffic-overlaps): count the frames where two traffic cars' boxes overlap, and
## print a summary when the game quits. Frames counted, car-pair frames overlapping (in a
## junction curve / on lanes), the worst spot.
var count_overlaps := false
var _ov_frames := 0
var _ov_pairs := 0
var _ov_in_junction := 0
var _ov_spots := {}
## ... and how often a car gave up waiting on crossing cars (a knot: 8 s, then it ignores them).
var _ov_knots := 0
## Testing aid: tram car and traffic car pairs overlapping, frames (and how many with the car on
## a junction curve or about to enter one, and how many with the tram moving).
var _ov_tram := 0
var _ov_tram_moving := 0
var _ov_tram_spots := {}
var _ov_tram_still := 0
## Optional debug observer of successful lane changes. The second argument marks a siren yield.
var census_lane_change: Callable
var census_reservation: Callable
var census_move_start: Callable
var census_move_step: Callable
var census_move_completed: Callable
var census_scene_release: Callable
var census_scene_glance: Callable
var census_overtake: Callable
var census_overtake_look: Callable
var census_overtake_admission: Callable
var census_overtake_road: Callable
var census_overtake_sweep: Callable
var census_overtake_brake: Callable:
	set(observer):
		census_overtake_brake = observer
		_census_overtake_brakes = observer.is_valid()
var _census_overtake_brakes := false
var route_rerolls_from_lane_change := 0
var census_brake: Callable:
	set(observer):
		census_brake = observer
		_census_brakes = observer.is_valid()
var _census_brakes := false
## Gridlocks broken (KNOT_STILL), for the checks.
var knots_broken := 0
## The trams (trams.gd), set by the game: cars give way to them.
var trams: Trams
## Spawn slots around the view: edge, position, running total of their weight.
var _slot_e := PackedInt32Array()
var _slot_s := PackedFloat32Array()
var _slot_sum := PackedFloat32Array()
var _local_slots := 0
## ... and that total: the cars the band holds at density 1 (`race_density`).
var _slot_weight := 0.0
var _target := 40
var _target_at := Vector2.INF
var _target_size := 0.0
var _filled := false
var _view := Rect2()
## The traffic-cost item (2026-10-30): the orthographic camera's origin, right and up axes and
## pixels per metre, kept by _update_view(), so on_screen() projects with three dot products
## instead of two Camera3D.unproject_position calls (the same answer: no h/v offset, KEEP_HEIGHT).
var _cam_o := Vector3.ZERO
var _cam_x := Vector3.RIGHT
var _cam_y := Vector3.UP
var _cam_k := 1.0
var _view_mid := Vector2.ZERO
## Only the moving bench collects sub-times (microseconds) and actual uploads.
var profile := false
var costs := {"manage": 0, "target": 0, "recounts": 0, "junction": 0, "lanes": 0, "drive": 0,
		"write": 0, "upload": 0, "bytes": 0, "submitted": 0, "beams": 0, "active": 0, "allocated": 0}
## A perspective camera uses a fixed band, independent of the zoom from above.
var _lens := false
var _target_lens := false
var _target_ahead := Vector2.ZERO
var _target_front := 0.0
var _cam_forward := Vector3.FORWARD
var _tan_y := 0.0
var _tan_x := 0.0
var _aspect := 1.0
var _plane_x := 1.0
var _plane_y := 1.0
var _far := 0.0
## The clear street depth used for pool changes. Driving detail keeps its shorter sight band.
var _lens_birth := LENS_SEEN
## The far edge projected onto the player's level, ahead of the spawn band centre.
var birth_front := 0.0
var street_view := false
## For the short camera move keep the entire local pool, including both
## endpoints and everything swept between them. Drawing still uses the lens.
var view_switch := false
var _compact := false
var _packed_last := false
const LENS_AHEAD := 70.0
const LENS_HALF := Vector2(70.0, 110.0)
const LENS_SEEN := 120.0
const LENS_NEAR := 4.0
## Room for weighted lane slots past the clear lens, even on a one-way approach.
const LENS_SPAWN_ROOM := 32.0
## Through a street-level lens a person this far (m) is some 30 pixels tall on a phone: farther than that nobody
## has "seen" a moment, though it stands in the picture.
const LENS_READS := 70.0
## ... and the junction cars' ground positions, so the pair test rejects far pairs on a packed
## array instead of reading two drivers' properties.
var _jc_at := PackedVector2Array()
## Step 4b: the racers out of their lane this frame (OUT_* above); what `_race_gap` found (the
## gap, that car's speed along the racer's way, whether it is parked); the cars of the lane a
## pass goes by, in order (`_pass_cars`: each one's tail and nose along the lane, and its speed);
## and what `_pass_plan` worked out (the metres and seconds the pass takes).
var _racers_out: Array[Driver] = []
## Every racer on the road (as of the frame before): `_try_spawn` puts no car down in their way.
var _racers: Array[Driver] = []
## Step 5b: the one-way streets a racer is hopping the wrong way now, {edge: the racer}.
var _hop_held := {}
var _rg_gap := INF
var _rg_v := 0.0
var _rg_parked := false
var _rg_lead: Driver
var _sr_lo := 0.0
var _sr_hi := 0.0
var _pl_rear := PackedFloat32Array()
var _pl_front := PackedFloat32Array()
var _pl_v := PackedFloat32Array()
var _pp_x := 0.0
var _pp_t := 0.0
## ... and for `_race_cross`: the cars near, and the places and times of one car's way.
var _rc_near: Array[Driver] = []
var _rc_at := PackedVector2Array()
var _rc_mid := PackedVector2Array()
var _rc_dir := PackedVector2Array()
## The ground in view, kept by _update_view(): centre, right and ahead axes, half size (m).
var view_centre := Vector2.ZERO
## A zone the traffic keeps out of (event_day.gd's cordon): (Vector2 game-plane point) -> bool.
## Cars inside it are released and none spawn there. Invalid: no zone.
var keep_out: Callable
var view_right := Vector2.RIGHT
var view_ahead := Vector2.UP
var view_half := Vector2.ONE
## The junction signals' lamps, a MultiMesh per LAMP_CELL m square with signals in it (2026-12-22:
## one for the whole map drew 3,700 boxes, 45,000 triangles, in every frame anywhere).
var _lamps: Array[MultiMesh] = []
## Soft halos round the lit signal lamps (night only): the same cells and instances.
var _halos: Array[MultiMesh] = []
const LAMP_CELL := 512.0
var _lamp_state := PackedInt32Array()
## Controller*2+group -> its poles, two numbers each: the cell in `_lamps`, the first of the
## pole's three instances in it.
var _lamp_slots := {}
## The performance lane (2026-10-30): `_lamp_slots`' keys, checked LAMP_STRIDE frames apart in
## turn. Loop 3d-1's bigger map has every signal of 18.6 km² in here, and asking each one's
## light every frame grew with the map; a lamp now changes at most LAMP_STRIDE frames (0.1 s
## at 60 fps) after its controller does. The cars read `graph.light` themselves, unaffected.
var _lamp_keys := PackedInt32Array()
var _lamp_turn := 0
const LAMP_STRIDE := 6


## The box every traffic MultiMesh (and police.gd's halos) is culled by: the lane graph's extent
## plus a margin, so a car on any lane, a deck or a ramp is inside it. Set in setup.
var cars_box := AABB(Vector3(-2500, -200, -1500), Vector3(5000, 600, 3000))


## The lane graph's nodes and lane points as a box, grown by 60 m sideways (a car's length, a
## parked car off the lane, a tow) and spanning -200..400 m in height (tunnels to the decks and
## the helicopter's view). An empty graph keeps the old centre box.
static func lanes_box(g: LaneGraph) -> AABB:
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for q: Vector2 in g.node_pos:
		lo = lo.min(q)
		hi = hi.max(q)
	for q: Vector2 in g.pts:
		lo = lo.min(q)
		hi = hi.max(q)
	if lo.x > hi.x:
		return AABB(Vector3(-2500, -200, -1500), Vector3(5000, 600, 3000))
	lo -= Vector2(60.0, 60.0)
	hi += Vector2(60.0, 60.0)
	return AABB(Vector3(lo.x, -200.0, lo.y), Vector3(hi.x - lo.x, 600.0, hi.y - lo.y))


func setup(lane_graph: LaneGraph, map_node: Node3D, camera: Camera3D, data: Dictionary) -> void:
	graph = lane_graph
	_lane_moves.setup(graph)
	lorries.setup(graph)
	map = map_node
	cam = camera
	_line = RaceLine.new(graph)
	_rng.seed = 2026
	_looks.seed = 2027
	_loud_rng.seed = 2028
	_crazy_rng.seed = 2030
	_snow_rng.seed = 2031
	_tow_rng.seed = 2031
	_elka_rng.seed = 2032
	_bike_rng.seed = 2033
	_manner_rng.seed = Manners.SEED
	_horn_rng.seed = Manners.HORN_SEED
	_lane_cars.resize(graph.lane_count)
	for i in graph.lane_count:
		_lane_cars[i] = []
	for i in MAX_CARS + 8:
		_free.append(Driver.new())
	cars_box = lanes_box(graph)
	_rich_bodies = Models.rich_road
	_want_rich_bodies = _rich_bodies
	for k in POOL.size():
		await LoadYield.tick("traffic kind %d" % k)  # the loading bar: a frame between the kinds' meshes
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		InstanceBuffers.prepare(mm)
		# Prewarm the lean fallback during rich loading, so an Auto drop can swap at once.
		mm.mesh = _pilot_mesh(k, false)
		if k == Kind.BUS:
			await LoadYield.tick("traffic lean night bus")
			night_bus_mesh(false)
		if _rich_bodies:
			await LoadYield.tick("traffic rich body %d" % k)
			mm.mesh = _pilot_mesh(k, true)
			if k == Kind.BUS:
				await LoadYield.tick("traffic rich night bus")
				night_bus_mesh(true)
		mm.instance_count = POOL[k]
		mm.visible_instance_count = 0
		# Instances move all over the map; never cull the whole set. The box is the lane graph's
		# own extent (F, 2026-11-28: a fixed ±2500 x ±1500 m box ended at x -2500 / z -1500, so at
		# Rondo Radosława, x -2850, z -2295, the whole set was culled: cars there, none drawn).
		mm.custom_aabb = cars_box
		var buf := PackedFloat32Array()
		buf.resize(POOL[k] * 16)
		buf.fill(0.0)
		InstanceBuffers.send(mm.get_rid(), buf)
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.material_override = Models.material()
		mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(mmi)
		_mm.append(mm)
		_buf.append(buf)
		_far_nodes.append(mmi)
		if k == Kind.CAR:
			await _near_cars.setup(self, mmi, cars_box)
			_near_cars.bind_parking(get_node_or_null(^"../SoftThings") as NearCars.SoftThings)
		var slots := PackedInt32Array()
		var shared: int = POLICE_SCENE_SLOT if k == Kind.POLICE else POOL[k]
		for i in range(shared - 1, -1, -1):
			slots.append(i)
		_free_slots.append(slots)
		if k == Kind.POLICE or k == Kind.BIKE:
			# Loop 3g-1 (police.md section 12): a small caster (no shadow on Medium), and no
			# headlight pools of its own: the light bar's halos light the road at night. A bike is
			# small too, and its lamp is its own glowing part (no pool: +0 draw calls at night).
			mmi.add_to_group(MapBuilder.SMALL_CASTERS, true)
			continue
		var beam := MultiMesh.new()
		beam.transform_format = MultiMesh.TRANSFORM_3D
		beam.use_custom_data = true
		InstanceBuffers.prepare(beam)
		beam.mesh = Models.headlight_pools(LENGTH[k] * 0.5, 0.85 if k == Kind.BUS else 0.6, 15.0 if k == Kind.BUS else 13.0, true, 0.42, null, true)
		beam.instance_count = POOL[k]
		beam.visible_instance_count = 0
		beam.custom_aabb = mm.custom_aabb
		InstanceBuffers.send(beam.get_rid(), buf)
		var bmi := MultiMeshInstance3D.new()
		bmi.multimesh = beam
		bmi.material_override = Models.glow_material()
		# Traffic's fans get the two near lobes and the wet smoothing too (F, 2026-12-08: "all cars").
		bmi.set_instance_shader_parameter(&"soft_fan", true)
		bmi.set_instance_shader_parameter(&"fleet_half", beam_half_lengths(k))
		bmi.set_instance_shader_parameter(&"fleet_template_half", LENGTH[k] * 0.5)
		bmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		bmi.visible = false
		bmi.add_to_group("night_lights")
		add_child(bmi)
		_beam_mm.append(beam)
		_beam_mmi.append(bmi)
	var unbodied_query := PhysicsTestMotionParameters3D.new()
	unbodied_query.recovery_as_collision = true
	_hit_queries.append(unbodied_query)
	for i in BODIES:
		var body := PooledBody.new()
		body.slot = i
		body.sync_to_physics = false
		body.collision_layer = 0
		body.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		var shape := CollisionShape3D.new()
		shape.shape = body.box
		body.add_child(shape)
		# A lorry's cab (its trailer has the first box); off for every other car.
		var cab := CollisionShape3D.new()
		cab.shape = BoxShape3D.new()
		cab.disabled = true
		body.add_child(cab)
		add_child(body)
		_bodies.append(body)
		_body_driver.append(null)
		var query := PhysicsTestMotionParameters3D.new()
		query.recovery_as_collision = true
		query.exclude_bodies = [body.get_rid()]
		_hit_queries.append(query)
	_body_near.resize(BODIES)
	_body_d2.resize(BODIES)
	bikes = BikeRiders.new()
	bikes.cam = cam
	bikes.map = map
	bikes.bike_down.connect(_on_bike_down)
	bikes.way_clear = bike_way_clear
	bikes.bike_cleared.connect(_on_bike_cleared)
	add_child(bikes)
	for k: int in LensFleet.MAKERS:
		await LoadYield.tick("street fleet %d" % k)
		_near_fleet.add(self, k, _far_nodes[k], cars_box)
		if k == Kind.BUS:
			await LoadYield.tick("street fleet night bus")
			LensFleet.mesh(k, true)
	await LoadYield.tick("traffic bodies")
	_build_lamps(data.get("signals", []))
	if night_sign:
		_apply_bus_sign()
	_ready_done = true
	refresh_body_detail(true)


## What a kind wears, except for the nearest ones through the street lens (`_near_cars`, `_near_fleet`).
func _body_mesh(kind: int) -> ArrayMesh:
	if kind == Kind.BUS and night_sign:
		return night_bus_mesh(_rich_bodies)
	return _pilot_mesh(kind, _rich_bodies)


static func _pilot_mesh(kind: int, rich: bool) -> ArrayMesh:
	match kind:
		Kind.POLICE: return Models.police_mesh(rich)
		Kind.BIKE: return BikeRiders.bike_mesh()
	return Models.traffic_mesh(kind, rich)


static func beam_half_lengths(kind: int) -> Vector4:
	var lengths := Vector4.ONE * (float(LENGTH[kind]) * 0.5)
	for shape in Models.TRAFFIC[kind].size():
		var size: Vector3 = Models.TRAFFIC[kind][shape]["size"]
		lengths[shape] = size.z * 0.5
	if kind == Kind.BUS:
		lengths[Models.BUS_LORRY] = Lorries.FRONT  # its origin is the hitch (glow.gdshader)
	return lengths


## Prewarm the fallback and attach a fixed-colour body to the moving pools' swap.
func bind_body_detail(body: MeshInstance3D, build: Callable) -> void:
	var lean: ArrayMesh = build.call(false)
	body.mesh = build.call(true) if _rich_bodies else lean
	_fixed_body_builders[body.get_instance_id()] = build


func request_body_detail(rich: bool) -> void:
	_want_rich_bodies = rich
	body_upgrade_pending = rich and not _rich_bodies
	refresh_body_detail(false)


## Drops use the prewarmed fallback. Coalesce upgrades until stopped, preserving each MultiMesh
## and its live buffer, bounds, visibility and render settings.
func refresh_body_detail(stopped: bool) -> void:
	if not _ready_done or _want_rich_bodies == _rich_bodies or (_want_rich_bodies and not stopped):
		return
	_rich_bodies = _want_rich_bodies
	for k in POOL.size():
		if k == Kind.BUS:
			# Warm both signs on a stopped upgrade, even if the clock currently wants day.
			night_bus_mesh(_rich_bodies)
			_apply_bus_sign()
		elif k != Kind.BIKE:
			# FigureDetail owns the bike mesh, including when a richer car body waits for a stop.
			_mm[k].mesh = _body_mesh(k)
	for id: int in _fixed_body_builders.keys():
		var body := instance_from_id(id) as MeshInstance3D
		if body == null:
			_fixed_body_builders.erase(id)
		else:
			body.mesh = _fixed_body_builders[id].call(_want_rich_bodies)
	body_upgrade_pending = false


# --- the frame ------------------------------------------------------------------

func _process(dt: float) -> void:
	if not _ready_done or dt <= 0.0:
		return
	var t0 := Time.get_ticks_usec()
	if _race_traffic_owner != null and _race_traffic_owner.get_ref() == null:
		use_race_traffic(null, false)
	graph.clock += dt
	if not _cut_refresh.is_empty():
		var work: Callable = _cut_refresh.pop_front()
		if work.is_valid() and not work.call():
			_cut_refresh.append(work)
	_update_lamps()
	_update_view()
	var mark := 0
	if profile:
		for key: String in costs:
			costs[key] = 0
		mark = Time.get_ticks_usec()
	if spawning and not view_switch:
		_manage()
		# Loop 3g-1: patrol cars, by their own count.
		patrol_wait -= dt
		if police_target > 0:
			_manage_police()
	if profile: costs.manage = Time.get_ticks_usec() - mark
	if town_manners and _race_traffic_owner == null and player_on_road:
		Manners.look_crossings(self)
	if profile: mark = Time.get_ticks_usec()
	_junction_conflicts()
	if profile: costs.junction = Time.get_ticks_usec() - mark
	if not _sirens.is_empty():
		_give_way_to_sirens()
	_racers_out.clear()
	_racers.clear()
	_hop_held.clear()
	for d in _active:
		if d.race_accel <= 0.0 or d.parked:
			# (A police car that searches is no racer, but its siren takes it out of its lane too.)
			if d.lights and not d.parked and not d.in_conn and absf(d.off - graph.lane_offset(d.edge, d.lane)) > OUT_OFF:
				_racers_out.append(d)
			continue
		_racers.append(d)
		if d.hop_go:
			var hop := RaceCuts.hop(graph.e_b[d.edge], graph.e_a[d.next_edge]) if d.on_cut and d.next_edge >= 0 else -1
			if hop >= 0:
				_hop_held[hop] = d
			else:
				d.hop_go = false
		if not d.ghost and (d.v < 1.0 or (not d.in_conn \
				and (d.pass_t > 0.0 or absf(d.off - graph.lane_offset(d.edge, d.lane)) > OUT_OFF))):
			_racers_out.append(d)
	# The people index is read only by drivers that take shortcuts (the cut look, backing out of
	# a refused one). The crazy town drivers do (crazy_route gives them a cut table), so outside
	# races it is on while one is out (Mac bench #1573 r5: people +0.05 ms, the walker check's cost).
	# A committed cut keeps it on whoever drives it: a race cancelled mid-cut turns its rival back
	# into a cruiser (race_accel 0) that still finishes or backs out of the cut (review R20-G2).
	var want := people_wanted or not _committed_cuts.is_empty() or not _hit_drivers.is_empty()
	if not want:
		for d in _racers:
			if not d.cuts.is_empty() or d.on_cut or d.cut_reversing or Recovery.enabled(self, d):
				want = true
				break
	walker_index.set_wanted(want)
	if profile: mark = Time.get_ticks_usec()
	_lane_moves.step(self)
	if profile:
		costs.lanes = Time.get_ticks_usec() - mark
		mark = Time.get_ticks_usec()
	var i := 0
	visible_count = 0
	_tick += 1
	while i < _active.size():
		var d := _active[i]
		d.pending += dt
		# Out of sight, half the updates are plenty (and halve the cost there).
		if not d.visible and d.node == null and not d.ghost and (i + _tick) % 2 == 0:
			i += 1
			continue
		_drive(d, d.pending)
		d.pending = 0.0
		if not d.active:
			continue  # released; the last driver took its place
		if d.visible:
			visible_count += 1
		i += 1
	if profile: costs.drive = Time.get_ticks_usec() - mark
	_frame_dt = dt
	if not _wrecks.is_empty():
		_wrecks_give_way()
	if profile: mark = Time.get_ticks_usec()
	_write(dt)
	if profile: costs.write = Time.get_ticks_usec() - mark
	if count_overlaps:
		_count_overlaps()
	last_usec = Time.get_ticks_usec() - t0


func _physics_process(_dt: float) -> void:
	if not _ready_done:
		return
	var t0 := Time.get_ticks_usec()
	_bodies_step(_dt)
	_bike_hits()
	spent_usec += Time.get_ticks_usec() - t0


## F 2026-12-20: the player's car meeting a bike: the car's own collider box overlapping the bike's
## (and their heights), swept from the last physics step's poses to this one's, with the car
## approaching it at BIKE_HIT m/s or more. The bike leaves the lanes and its rider is thrown
## (bike_riders.gd `throw`); `bike_hit` carries the car's light answer, the speed cost only for the
## first bike of a step (four at once still read light). A slow touch, a separating overlap, a bike
## deep in a tunnel (not drawn) or the car's collider off throws nobody.
func _bike_hits() -> void:
	var prev := _hit_prev_pos
	var prev_yaw := _hit_prev_yaw
	_hit_prev_pos = player_pos
	_hit_prev_yaw = player_yaw
	if not player_on_road or not player_hits or _counts[Kind.BIKE] == 0:
		return
	if prev == Vector3.INF or prev.distance_to(player_pos) > BIKE_JUMP:
		prev = player_pos
		prev_yaw = player_yaw
	var flat := Vector3(player_vel.x, 0.0, player_vel.z)
	var costed := false
	var i := 0
	while i < _active.size():
		var d := _active[i]
		i += 1
		if d.kind != Kind.BIKE or d.persistent or d.clip <= 0.0 or not _player_on_level(d):
			continue
		var p := Vector2(player_pos.x, player_pos.z)
		if (Vector2(d.pos.x, d.pos.z) - p).length_squared() > BIKE_NEAR * BIKE_NEAR:
			continue
		# The heights: the car's box against the bike's.
		var car_mid := player_pos.y + CAR_BOX_Y
		if absf(d.pos.y + d.size.y * 0.5 - car_mid) > (car_box.y + d.size.y) * 0.5:
			continue
		var bf := Vector2(-sin(d.yaw), -cos(d.yaw))
		var bike_v := Vector3(bf.x, 0.0, bf.y) * d.v
		var rel_v := flat - bike_v
		var met := _bike_swept(d, bf, prev, prev_yaw)
		if met == Vector3.INF:
			continue
		# They touched this step (clear at its start: a meeting, from any side), or they were
		# already touching and the car is driving into it, not pulling away after a graze.
		var to_bike := Vector3(met.x, 0.0, met.y)
		var closing := rel_v.length()
		if closing < BIKE_HIT:
			continue
		if met.z <= 0.0 and to_bike.length() > 0.05 and rel_v.dot(to_bike.normalized()) < BIKE_HIT * 0.5:
			continue
		var at := d.pos
		if bikes != null:
			bikes.throw(d.shape, d.paint, at, d.yaw, bike_v, flat, player_pos, closing, d.rider_bits)
		var away := Vector3(player_pos.x - at.x, 0.0, player_pos.z - at.z).normalized()
		_release(d)
		i -= 1
		var keep := 1.0 if costed else CollideRules.bike_keep(closing)
		costed = true
		bike_hit.emit(at, closing, keep, away * CollideRules.bike_nudge(closing))


## Where the car's box first met bike d's on the way from the last step's pose (`prev`, `prev_yaw`)
## to this one's (the bike back along its line by the frame's travel): the bike's place from the
## car's centre then (x, z) and the share of the step it was (0: touching already), or INF.
func _bike_swept(d: Driver, bf: Vector2, prev: Vector3, prev_yaw: float) -> Vector3:
	var dt := maxf(1.0 / maxf(Engine.physics_ticks_per_second, 1), _frame_dt)
	var bike_step := Vector2(bf.x, bf.y) * d.v * dt
	var car_step := Vector2(player_pos.x - prev.x, player_pos.z - prev.z)
	var travel := (car_step - bike_step).length()
	var n := clampi(ceili(travel / BIKE_SWEEP), 1, 16)
	for k in range(0, n + 1):
		var t := float(k) / float(n)
		var cp := Vector2(lerpf(prev.x, player_pos.x, t), lerpf(prev.z, player_pos.z, t))
		var cy := lerp_angle(prev_yaw, player_yaw, t)
		var bp := Vector2(d.pos.x, d.pos.z) - bike_step * (1.0 - t)
		if _sat(Vector2(-sin(cy), -cos(cy)), car_box.z, car_box.x, bf, d.size.z, d.size.x, bp - cp, 0.0):
			return Vector3(bp.x - cp.x, bp.y - cp.y, t)
	return Vector3.INF


## The BODIES cars nearest the player get a body each, so the player's car bumps them. PT-55
## (Aura, 2026-11-16, Książęca x Kruczkowskiego): the first BODIES cars of `_active` in range got
## them, not the nearest; at a busy junction 17 cars stand within BODY_RANGE, so one beside the
## player could have none (a car 3.9 m off for 3.6 s of a 2 min stand, check_traffic_bodies). The
## player's car drove into that one, and when the list's order gave it a body again the body was
## put down inside the player's car: the van drawn over it, the car pinned.
func _bodies_step(_dt: float) -> void:
	if not _hit_drivers.is_empty() and _dt > 0.0:
		_step_hits(_dt)
	var p := Vector2(player_pos.x, player_pos.z)
	var near_count := 0
	if player_on_road:
		for d in _active:
			# Astra bug hunt 2026-12-07 D05: another deck must not use up the collision pool.
			# A bike has no body (`_bike_hits`).
			var at := d.pos
			if d.ghost or d.kind == Kind.BIKE or not _player_on_level(d):
				continue
			var d2 := Vector2(at.x, at.z).distance_squared_to(p)
			if d2 > BODY_RANGE * BODY_RANGE:
				continue
			# Keep the nearest BODIES, in distance order with stable ties.
			var i := near_count
			if near_count == BODIES:
				i -= 1
				if d2 >= _body_d2[i]:
					continue
			else:
				near_count += 1
			while i > 0 and _body_d2[i - 1] > d2:
				_body_near[i] = _body_near[i - 1]
				_body_d2[i] = _body_d2[i - 1]
				i -= 1
			_body_near[i] = d
			_body_d2[i] = d2
	for i in range(near_count, BODIES):
		_body_near[i] = null
	# A car keeps the body it had while it stays among the nearest; a newcomer takes a free one.
	# (A body handed to another car each frame as two swap places in the order jumps metres in a
	# step, and the physics reads that jump as the body's speed against the player's car.)
	for k in BODIES:
		var had: Driver = _body_driver[k]
		if had != null and not _body_near.has(had):
			_release_body(k)
	var v2 := CollideRules.is_v2(collide)
	for i in near_count:
		var d := _body_near[i]
		var k := d.body_slot
		if k < 0:
			k = _body_driver.find(null)
			_body_driver[k] = d
			d.body_slot = k
			_bodies[k].feedback_mass = CollideRules.FeedbackMass.HEAVY if d.kind == Kind.BUS else CollideRules.FeedbackMass.STANDARD
		var body := _bodies[k]
		var box := body.box
		var cab: CollisionShape3D = body.get_child(1)
		if cab.disabled == d.lorry:
			cab.disabled = not d.lorry
		# Refresh the layer before posing, even when the same driver keeps the body.
		# Skipping the refresh changes overlapping contacts in the Mike novice draw.
		body.collision_layer = 1
		if v2:
			var heavy := d.kind == Kind.BUS
			if body.heavy_meta != int(heavy):
				body.set_meta(&"heavy", heavy)
				body.heavy_meta = int(heavy)
		var yaw := d.yaw + d.hit_yaw
		if yaw != body.pose_yaw:
			body.pose_yaw = yaw
			body.pose_basis = Basis(Vector3.UP, yaw)
		var heading := body.pose_basis
		# A parked car's own speed (zero at its bay; a car pulling out of a driveway is steered
		# while still parked, so it must not read as standing still: hunt 26 Dec H04).
		var speed := d.v if d.parked else (-d.back_v if d.back_v > 0.0 else d.v)
		var travel := heading.z if d.hit_yaw == 0.0 else Basis(Vector3.UP, d.yaw).z
		body.contact_velocity = -travel * speed + d.hit_velocity
		if d.lorry:
			var boxes := Lorries.boxes(d)
			body.global_transform = boxes[0]
			box.size = boxes[1]
			cab.transform = boxes[2]
			(cab.shape as BoxShape3D).size = boxes[3]
			continue
		if box.size != d.size:
			box.size = d.size
		body.global_transform = Transform3D(heading, d.pos + d.hit_shift + Vector3(0, d.size.y * 0.5 + 0.1, 0))
	for k in BODIES:
		if _body_driver[k] == null and _bodies[k].collision_layer != 0:
			_bodies[k].collision_layer = 0
			_bodies[k].global_position = Vector3(0, -500 - k * 10, 0)


## Also called before a Driver object can be recycled by the driver's pool.
func _release_body(k: int) -> void:
	_body_driver[k].body_slot = -1
	_body_driver[k] = null
	_bodies[k].contact_velocity = Vector3.ZERO
	body_released.emit(_bodies[k])


## Tests the live traffic boxes independently of their pooled colliders, for car placement.
func overlaps_car_box(pose: Transform3D, size: Vector3) -> bool:
	var fwd := Vector2(pose.basis.z.x, pose.basis.z.z)
	var radius := Vector2(size.x, size.z).length() * 0.5
	for d in _active:
		var centre_y := d.pos.y + d.size.y * 0.5 + 0.1
		if d.ghost or absf(centre_y - pose.origin.y) > (size.y + d.size.y) * 0.5:
			continue
		var at := d.pos + d.hit_shift
		var yaw := d.yaw + d.hit_yaw
		var rel := Vector2(at.x - pose.origin.x, at.z - pose.origin.z)
		var reach := radius + Vector2(d.size.x, d.size.z).length() * 0.5
		if rel.length_squared() <= reach * reach and _sat(fwd, size.z, size.x,
				Vector2(-sin(yaw), -cos(yaw)), d.size.z, d.size.x, rel, 0.0):
			return true
	return false


## Wire the contact signals for the playable car and the real-car checks.
func bind_player_contacts(car: CharacterBody3D) -> void:
	car.bumped.connect(func(collider: Object, speed: float) -> void:
		on_player_bump(collider, speed, car.last_hit_own))
	car.traffic_contact.connect(_on_player_contact)
	car.mover_contact.connect(_on_mover_contact)
	body_released.connect(car.release_traffic_body)


## Which live driver owns the pooled collider.
func _bumped_driver(collider: Object) -> Driver:
	if not _ready_done or not collider is PooledBody:
		return null
	var slot: int = collider.slot
	return _body_driver[slot] if slot < _bodies.size() and _bodies[slot] == collider else null


## The original driving response for the four saved presets.
func _on_player_contact(collider: Object, speed: float) -> void:
	var d := _bumped_driver(collider)
	if d == null:
		return
	_shove(d)
	if d.kind == Kind.POLICE:
		if not d.parked:
			d.daze = DAZE_POLICE
	elif d.craft:
		d.hit_flash = maxf(d.hit_flash, DAZE_BRUSH)
		if not _hit_drivers.has(d):
			_hit_drivers.append(d)
	else:
		d.daze = maxf(d.daze, lerpf(DAZE_BRUSH, DAZE, clampf((speed - BRUSH_HIT) / (FULL_HIT - BRUSH_HIT), 0.0, 1.0)))


## A sustained rear contact still transfers forward speed. Daze and deflection begin once
## per episode, using the pose and the player's velocity from before move_and_slide.
func _on_mover_contact(collider: Object, closing: float, incoming: Vector3, normal: Vector3, point: Vector3, began := true) -> void:
	var d := _bumped_driver(collider)
	if d == null or d.parked or d.ghost or d.kind == Kind.BUS:
		return
	var can_move := not d.held and not d.arrived and d.back == BACK_NONE and d.halt_e < 0
	if not began and not can_move:
		return
	var pose: Transform3D = (collider as PooledBody).global_transform
	var rear := normal.dot(pose.basis.z)
	var along := rear if not began else 0.0
	if not began and not along > 0.0:
		return
	var vehicle := CollideRules.Vehicle.CAR
	if d.kind == Kind.POLICE:
		vehicle = CollideRules.Vehicle.POLICE
	elif racing_mode(d):
		vehicle = CollideRules.Vehicle.RACER
	elif d.kind == Kind.VAN:
		vehicle = CollideRules.Vehicle.VAN
	# Mid2 rear contact (hunt 26 Dec, guided race seed 1 stalled 1.1 s): a square rear hit has no
	# side slide of its own, so without Medium's swerve the player pushed the car down the road
	# into the queue ahead. A lorry doesn't budge; a car in a junction keeps its curve.
	if not d.lorry and rear > 0.0:
		_lane_moves.interrupt(self, d, true)
		_swerve_away(d, Vector2(player_vel.x, player_vel.z), closing, 0.0)
	if not began:
		d.v += CollideRules.hit_forward(closing, along, vehicle)
		return
	var hit := CollideRules.traffic_hit(closing, vehicle, incoming, normal, point - pose.origin, pose.basis, d.size)
	if hit.w <= 0.0:
		return
	if not _hit_drivers.has(d):
		_hit_drivers.append(d)
	d.hit_flash = maxf(d.hit_flash, hit.w)
	if can_move:
		d.v = maxf(0.0, d.v + hit.x)
	if _hit_can_deflect(d):
		d.hit_room = maxf(d.hit_room, CollideRules.hit_offset_cap(closing, vehicle))
		d.hit_slide = hit.y
		d.hit_spin = hit.z
		d.hit_retry = 0.0


## On constrained paths the struck driver can brake without leaving its route.
func _hit_can_deflect(d: Driver) -> bool:
	return not (d.in_conn or d.on_cut or d.cut_reversing or d.back != BACK_NONE or d.held
		or d.arrived or d.halt_e >= 0 or graph.e_bridge[d.edge] != 0)


## The transient pose is shared by the drawer and the body pool. AI still owns the route pose.
func _step_hits(dt: float) -> void:
	var count := _hit_drivers.size()
	for i in count:
		var d := _hit_drivers[count - 1 - i]
		d.hit_flash = maxf(0.0, d.hit_flash - dt)
		var dazed := d.hit_flash > 0.0
		var yaw_before := d.hit_yaw
		var spin := d.hit_spin
		var slide := d.hit_slide
		var was := d.hit_shift
		if spin == 0.0 and yaw_before == 0.0 and slide == 0.0 and was == Vector3.ZERO:
			d.hit_velocity = Vector3.ZERO
			if not dazed:
				_clear_hit(d)
			continue
		var yaw := Vector2.ZERO
		if yaw_before != 0.0 or spin != 0.0:
			yaw = CollideRules.hit_yaw_step(yaw_before, spin, dt, dazed)
		d.hit_spin = yaw.y
		d.hit_retry -= dt
		if d.hit_retry > 0.0:
			d.hit_velocity = Vector3.ZERO
			continue
		var offset := d.hit_offset
		var sliding := dazed and _hit_can_deflect(d)
		if sliding:
			offset = clampf(offset + slide * dt, -d.hit_room, d.hit_room)
			d.hit_slide = move_toward(slide, 0.0, CollideRules.HIT_SLIDE_DECEL * dt)
		else:
			slide = CollideRules.hit_return_speed(offset, slide, dt)
			d.hit_slide = slide
			# Recovery can pause in an occupied lane and must never overshoot the line.
			offset = clampf(offset + slide * dt, minf(offset, 0.0), maxf(offset, 0.0))
		if not dazed and absf(offset) < CollideRules.HIT_SETTLED:
			offset = 0.0
		if not dazed and absf(yaw.x) < CollideRules.HIT_SETTLED and absf(yaw.y) < CollideRules.HIT_SETTLED:
			yaw.x = 0.0
		var lateral_motion := offset != 0.0 or was != Vector3.ZERO
		if lateral_motion or yaw.x != 0.0 or yaw_before != 0.0:
			if not lateral_motion and yaw.x == yaw_before:
				d.hit_velocity = Vector3.ZERO
				continue
			var seg := -1
			var forward: Vector2
			if d.in_conn:
				forward = Vector2(-sin(d.yaw), -cos(d.yaw))
			else:
				seg = graph.seek(d.edge, d.s, d.seg)
				forward = (graph.pts[seg + 1] - graph.pts[seg]).normalized()
			var across := RaceLine.right(forward)
			var side := Vector3(across.x, 0.0, across.y)
			var cap := CollideRules.HIT_SLIDE_SPEED if sliding else CollideRules.HIT_RETURN_SPEED
			var shift := was.move_toward(side * offset, cap * dt)
			offset = shift.dot(side)
			if shift == was and yaw.x == yaw_before:
				d.hit_velocity = Vector3.ZERO
				continue
			var heading := Basis(Vector3.UP, d.yaw + yaw.x)
			if _hit_pose_clear(d, heading, shift, offset, across, seg):
				d.hit_shift = shift
				d.hit_offset = offset
				d.hit_yaw = yaw.x
			else:
				d.hit_slide = 0.0
				d.hit_retry = CollideRules.HIT_ROOM_RETRY
		d.hit_velocity = (d.hit_shift - was) / dt
		if not dazed and d.hit_shift == Vector3.ZERO and d.hit_yaw == 0.0 and absf(yaw.y) < CollideRules.HIT_SETTLED:
			_clear_hit(d)


## Check the road width, nearby lane occupants and the short move through the physics world.
func _hit_pose_clear(d: Driver, heading: Basis, shift: Vector3, offset: float, across: Vector2, seg: int) -> bool:
	var e := d.edge
	var at := d.pos + shift
	var right := Vector3(across.x, 0.0, across.y)
	var half_w := d.size.x * 0.5
	var lanes := graph.e_lanes[e]
	if not d.in_conn and absf(offset) >= absf(d.hit_offset):
		var half_road := graph.e_lw[e] * 0.5
		var lat := (Vector2(d.pos.x, d.pos.z) - graph.point(e, d.s, 0.0, seg)).dot(across)
		var extent := (absf(heading.x.dot(right)) * d.size.x + absf(heading.z.dot(right)) * d.size.z) * 0.5
		var lo := minf(graph.e_off0[e] - half_road, lat - half_w)
		var hi := maxf(graph.lane_offset(e, lanes - 1) + half_road, lat + half_w)
		if lat + offset - extent < lo or lat + offset + extent > hi:
			return false
	var a := d.pos + d.hit_shift
	var to := Vector2(at.x, at.z)
	if not walker_index.is_empty() and walker_index.first_hit(Vector2(a.x, a.z), to, a.y, at.y,
			Vector2(half_w, d.size.z * 0.5).length()) < INF:
		return false
	var axis := Vector2(heading.z.x, heading.z.z)
	var lane0 := graph.e_lane0[e]
	for k in lanes:
		for o: Driver in _lane_cars[lane0 + k]:
			var route_pos := o.pos
			if o == d or o.ghost or absf(route_pos.y - at.y) > BODY_LEVEL_GAP:
				continue
			var q := route_pos + o.hit_shift
			var rel := Vector2(q.x, q.z) - to
			var reach := d.length + o.length
			if not rel.length_squared() < reach * reach:
				continue
			var yaw := o.yaw + o.hit_yaw
			if _sat(axis, d.size.z, d.size.x,
					Vector2(sin(yaw), cos(yaw)), o.size.z, o.size.x, rel, 0.0):
				return false
	if not _hit_probe.is_valid():
		_hit_probe = PhysicsServer3D.body_create()
		PhysicsServer3D.body_set_mode(_hit_probe, PhysicsServer3D.BODY_MODE_KINEMATIC)
		PhysicsServer3D.body_set_collision_layer(_hit_probe, 0)
		PhysicsServer3D.body_set_collision_mask(_hit_probe, 1)
		PhysicsServer3D.body_set_space(_hit_probe, get_world_3d().space)
		PhysicsServer3D.body_add_shape(_hit_probe, _hit_box.get_rid())
	var query := _hit_queries[d.body_slot + 1]
	var centre := Vector3.UP * (d.size.y * 0.5 + 0.1)
	var size := d.size - CollideRules.HIT_BOX_INSET
	if _hit_box.size != size:
		_hit_box.size = size
	# The inset gives the contact a small tolerance. Exclude the driver's own pooled collider.
	# Most physics ticks only need the endpoint. Recovery travel can reveal a shallow overlap.
	var motion := shift - d.hit_shift
	if motion.length_squared() >= CollideRules.HIT_SWEEP_STEP * CollideRules.HIT_SWEEP_STEP:
		query.from = Transform3D(heading, a + centre)
	else:
		query.from = Transform3D(heading, at + centre)
		motion = Vector3.ZERO
	query.motion = motion
	if PhysicsServer3D.body_test_motion(_hit_probe, query, _hit_result):
		return false
	return _hit_result.get_travel().is_equal_approx(motion)


func _clear_hit(d: Driver) -> void:
	_hit_drivers.erase(d)
	d.hit_flash = 0.0
	d.hit_yaw = 0.0
	d.hit_spin = 0.0
	d.hit_slide = 0.0
	d.hit_offset = 0.0
	d.hit_room = 0.0
	d.hit_retry = 0.0
	d.hit_shift = Vector3.ZERO
	d.hit_velocity = Vector3.ZERO


## Notify listeners once per hit. Police decides between a warning and a ram.
func on_player_bump(collider: Object, speed: float, own: float) -> void:
	var d := _bumped_driver(collider)
	if d == null:
		return
	last_bump_own = own
	if d.kind == Kind.POLICE:
		bumped_police.emit(d, speed)
	else:
		if d.lights:
			bumped_siren.emit(d, speed)
		if d.manner_profile and d.race_accel <= 0.0 and town_manners and _race_traffic_owner == null \
				and not d.parked and Manners.in_brake_view(self, d):
			Manners.bump(self, d, speed)
		bumped_driver.emit(d)


## The driving-feel loop: the player's car (going `player_vel`, the last traffic sample) pushes
## the car it hit: along its lane up to SHOVE_ALONG of the speed it lacks, across it off its
## line (not on a junction's curve, which has no line to leave). A parked police car stays put.
func _shove(d: Driver) -> void:
	if d.parked or d.ghost:
		return
	_lane_moves.interrupt(self, d, true)
	if Recovery.enabled(self, d) and d.recovery != null:
		d.recovery.record_contact(graph.clock)
	var pv := Vector2(player_vel.x, player_vel.z)
	var along := pv.dot(Vector2(-sin(d.yaw), -cos(d.yaw)))
	var closing := maxf(along - d.v, 0.0)
	if d.lorry:
		return  # forty tonnes: it brakes, and doesn't budge
	if along > d.v:
		d.v += closing * SHOVE_ALONG
	# Step 6, v2: the side slide grows with the closing angle (a T-boned car is knocked out of its lane).
	var side_k := SHOVE_SIDE
	if CollideRules.is_v2(collide):
		side_k = CollideRules.shove_side(collide, CollideRules.cross_angle(player_vel, Vector3(-sin(d.yaw), 0.0, -cos(d.yaw))))
	_swerve_away(d, pv, closing, side_k)


## The lane slide of a car the player runs into: `side_k` of the player's speed across the lane
## and, rammed from behind, a swerve away from the player's side at SHOVE_SWERVE of the closing
## speed (a square hit: to the right), so the player gets past instead of pushing it down the
## road. Medium's `_shove` and Mid2's `_on_mover_contact` (side_k 0: its own `hit_slide` takes the
## side push) both use it.
func _swerve_away(d: Driver, pv: Vector2, closing: float, side_k: float) -> void:
	if d.in_conn:
		return
	var e := d.edge
	var s := minf(d.s, graph.e_len[e])
	var seg := graph.seek(e, s, d.seg)
	var across := graph.point(e, s, 1.0, seg) - graph.point(e, s, 0.0, seg)
	var lat := Vector2(player_pos.x - d.pos.x, player_pos.z - d.pos.z).dot(across)
	var away := -1.0 if lat > 0.0 else 1.0
	var push := clampf(pv.dot(across) * side_k + away * closing * SHOVE_SWERVE, -SHOVE_SLIDE, SHOVE_SLIDE)
	if absf(push) > absf(d.slide):
		d.slide = push
		Manners.note_lane_mover(self, d)


# --- spawning ---------------------------------------------------------------------

## The ground under the view: its centre, the camera's right and ahead axes on the
## ground, and half its size; the viewport rectangle for the on-screen test.
func _update_view() -> void:
	var b := cam.global_transform.basis
	var o := cam.global_position
	var f := -b.z
	_lens = cam.projection == Camera3D.PROJECTION_PERSPECTIVE
	birth_front = 0.0
	var t := (player_pos.y - o.y) / minf(f.y, -0.05)
	var c := o + f * t
	if _lens:
		# A street-level view (eye_view.gd) sees along the road: the band of cars reaches further ahead.
		c = player_pos + Vector3(f.x, 0.0, f.z).normalized() * LENS_AHEAD
	view_centre = Vector2(c.x, c.z)
	view_right = Vector2(b.x.x, b.x.z).normalized()
	view_ahead = Vector2(f.x, f.z).normalized()
	var vp := cam.get_viewport().get_visible_rect().size
	view_half = Vector2(cam.size * vp.x / maxf(vp.y, 1.0) * 0.5, cam.size * 0.5 / maxf(-f.y, 0.2))
	if _lens:
		view_half = LENS_HALF
		_cam_forward = f
		_aspect = vp.x / maxf(vp.y, 1.0)
		_tan_y = tan(deg_to_rad(cam.fov) * 0.5)
		_tan_x = _tan_y * _aspect
		_plane_x = sqrt(1.0 + _tan_x * _tan_x)
		_plane_y = sqrt(1.0 + _tan_y * _tan_y)
		_far = cam.far
		_lens_birth = float(Tiers.value(Tiers.level, "lens_birth", LENS_SEEN)) if street_view else LENS_SEEN
		if _lens_birth > LENS_SEEN:
			birth_front = (_lens_birth - (c - o).dot(f)) / maxf(Vector2(f.x, f.z).length(), 0.5)
	# A caster outside the picture can still shade it. Keep those pools whole.
	_compact = street_view and _lens and Tiers.level == Tiers.LOW and not bool(Tiers.value(Tiers.level, "shadows")) \
			and bool(Tiers.value(Tiers.level, "lens_pack", true)) and cam.keep_aspect == Camera3D.KEEP_HEIGHT \
			and cam.h_offset == 0.0 and cam.v_offset == 0.0
	_view = Rect2(Vector2.ZERO, vp).grow(vp.y * 0.06)
	_cam_o = o
	_cam_x = b.x
	_cam_y = b.y
	_cam_k = vp.y / maxf(cam.size, 0.001)
	_view_mid = vp * 0.5


## A street-level lens (behind the car, inside it) is on the camera.
func through_lens() -> bool:
	return _lens


## The clear road depth used when placing or removing vehicles and scenes.
func lens_birth() -> float:
	return _lens_birth if street_view else LENS_SEEN


## Leave room beyond the clear road for several placement samples, even with the camera behind the car.
func scene_reach(above: float) -> float:
	return maxf(above, lens_birth() + 40.0) if through_lens() else above


## Past the clear stretch of road, a scene may appear in the haze.
func beyond_sight(p: Vector3) -> bool:
	return _lens and (p - _cam_o).dot(_cam_forward) > lens_birth()


func on_screen(p: Vector3, height: float) -> bool:
	var r := p - _cam_o
	if _lens:
		return _in_lens(r, height)
	var at := Vector2(_view_mid.x + r.dot(_cam_x) * _cam_k, _view_mid.y - r.dot(_cam_y) * _cam_k)
	var up := height * _cam_k
	return _view.has_point(at) or _view.has_point(at + Vector2(_cam_x.y * up, -_cam_y.y * up))


## Pool changes use the clear road depth without making cars in haze run at full update rate.
func birth_visible(p: Vector3, height: float, half_length := 0.0) -> bool:
	if not (_lens and street_view):
		return on_screen(p, height)
	return _in_lens(p - _cam_o, maxf(height, half_length), _lens_birth + half_length)


## Through a street-level lens: `r` (from the camera) within reach and the picture, or so close
## that part of a car may stand in it.
func _in_lens(r: Vector3, room: float, reach := LENS_SEEN) -> bool:
	var deep := r.dot(_cam_forward)
	if deep < -LENS_NEAR or deep > reach:
		return false
	var tall := _tan_y * maxf(deep, 0.0) + room + LENS_NEAR
	return absf(r.dot(_cam_y)) < tall and absf(r.dot(_cam_x)) < tall * _aspect


## Readable action anchors use the actual viewport. The pool guard pads it for the object's footprint.
func moment_visible(at: Vector3, player_y: float) -> bool:
	return cam != null and projected_moment(at, cam, cam.get_viewport().get_visible_rect(), player_y)


static func projected_moment(at: Vector3, camera: Camera3D, rect: Rect2, player_y: float) -> bool:
	if not at.is_finite() or absf(at.y - player_y) > BODY_LEVEL_GAP:
		return false
	var focus := at + Vector3.UP
	if camera.projection == Camera3D.PROJECTION_PERSPECTIVE and camera.global_position.distance_to(focus) > LENS_READS:
		return false
	return camera.is_position_in_frustum(focus) and rect.has_point(camera.unproject_position(focus))


## View coordinates of a ground point: metres right of and ahead of the view centre.
func _local(p: Vector2) -> Vector2:
	var q := p - view_centre
	return Vector2(q.dot(view_right), q.dot(view_ahead))


func _manage() -> void:
	# Zoom under a lens doesn't resize the band. A turn can move its far
	# corners even if the centre stays still. Always recount on projection change.
	var changed := _target_ahead.distance_squared_to(view_ahead) * LENS_HALF.length_squared() > 256.0 if _lens else absf(_target_size - cam.size) > 4.0
	var front := maxf(view_half.y + MARGIN, birth_front + LENS_SPAWN_ROOM)
	if _target_lens != _lens or _target_at.distance_squared_to(view_centre) > 256.0 or changed or (_lens and absf(front - _target_front) > 16.0):
		_target_lens = _lens
		_target_ahead = view_ahead
		_target_front = front
		_target_at = view_centre
		_target_size = cam.size
		var mark := Time.get_ticks_usec() if profile else 0
		_target = _count_target()
		if profile:
			costs.target = Time.get_ticks_usec() - mark
			costs.recounts = 1
	var far := view_half + Vector2.ONE * (MARGIN + 30.0)
	var far_front := maxf(far.y, birth_front + LENS_SPAWN_ROOM + 30.0)
	var total := _counts_total()
	var i := 0
	while i < _active.size():
		var d := _active[i]
		i += 1
		if d.persistent or d.ghost or d.visible:
			continue
		var at := Vector2(d.pos.x, d.pos.z)
		if keep_out.is_valid() and keep_out.call(at):
			if not street_pool_protected(d):
				_release(d)
				total = _counts_total()
				i -= 1
			continue
		var l := _local(at)
		var gone := absf(l.x) > far.x or l.y < -far.y or l.y > far_front
		# Too many (zoomed in, or the frame governor's CPU step lowered the density): thin out the
		# cars just outside the view first. Loop 3g-1: never a police car (they have their own
		# count; a chaser, a trap's car, a blocker are persistent anyway).
		if not gone and total > _target + 6 and d.kind != Kind.POLICE:
			gone = absf(l.x) > view_half.x + 12.0 or absf(l.y) > view_half.y + 12.0
		# Stuck out of sight for a long time (a jam that will never clear).
		if ((gone and not Manners.LaneMoves.finishing_overtake(self, d)) or d.still > 45.0) and not street_pool_protected(d):
			_release(d)
			total = _counts_total()
			i -= 1
	var tries := 600 if not _filled else 30
	var made := 0
	for k in tries:
		if total >= _target or made >= (200 if not _filled else 4):
			break
		if _try_spawn(not _filled):
			made += 1
			total += 1
	_filled = true


## The most `density` main.gd may set (INF: whatever the level says): a closed course keeps it low
## while the governor and the settings go on asking for theirs.
var density_most := INF


## How many of the town's special cars this launch wants (dev_flags.gd): the loud ones, the long-haul
## lorries and the driving schools' Elkas (those in a normal launch, or with --elka=X).
func set_specials(flags: Object) -> void:
	loud_target = flags.loud_flag
	lorries.ask(flags.lorries_flag)
	elka_share = flags.elka_flag if flags.elka_flag >= 0.0 else (ELKA_CHANCE if flags._crash_auto else 0.0)


## The town's cars taken away and put down anew by the streets as they are now: a closed course has
## just shut or opened some (closed_race.gd, behind its fade). Whoever is somebody's (`persistent`,
## ghosts, the police) stays. The next `_manage` fills the view at once, also in sight.
func refill() -> void:
	for i in range(_active.size() - 1, -1, -1):
		var d := _active[i]
		if not d.persistent and not d.ghost and (d.kind != Kind.POLICE or (d.patrol and police_target == 0)):
			_release(d)
		elif d.finish >= 0 and not d.route.is_empty():
			# A bus, a chase or an escort on its way somewhere: by the streets that are open now.
			reroute(d, graph.distances_to(d.finish, INF, not d.ghost), true)
		elif not d.in_conn and d.next_edge < 0 and d.route.is_empty():
			_choose_next(d)  # its street was shut when it last looked for a way on
	_target_at = Vector2.INF
	_filled = false


## A clear start (BEHIND_* above): whether a car put down at q (s along edge e, height y) would stand
## in the lane behind the player's standing car, facing it.
func _behind_standing_player(e: int, s: float, q: Vector2, y: float) -> bool:
	if not player_on_road or Vector2(player_vel.x, player_vel.z).length() > STANDING_V \
			or absf(player_pos.y - y) > BEHIND_LEVEL:
		return false
	var rel := Vector2(player_pos.x, player_pos.z) - q
	if rel.length_squared() > BEHIND_CLEAR * BEHIND_CLEAR:
		return false
	var way := graph.point_at(e, minf(s + 2.0, graph.e_s1[e])) - graph.point_at(e, maxf(s - 2.0, graph.e_s0[e]))
	if way.length_squared() < 0.01:
		return false
	way = way.normalized()
	return rel.dot(way) > 0.0 and absf(rel.cross(way)) < BEHIND_SIDE


## The traffic kinds' cars (loop 3g-1: not the police, which have their own count).
func _counts_total() -> int:
	return _counts[0] + _counts[1] + _counts[2] + _counts[3] + _counts[Kind.BIKE]


## Spawn slots every 8 m along the lanes inside the band around the view, each
## weighted by how much traffic its road should carry; their total weight is how
## many cars the view should hold.
func _count_target() -> int:
	var reach := view_half + Vector2.ONE * MARGIN
	var front := maxf(reach.y, birth_front + LENS_SPAWN_ROOM)
	var corner := (view_right * reach.x).abs() + (view_ahead * reach.y).abs()
	var extra := view_ahead * (front - reach.y)
	var lo := view_centre - corner + extra.min(Vector2.ZERO)
	var hi := view_centre + corner + extra.max(Vector2.ZERO)
	var cell := LaneGraph.CELL
	var seen := {}
	_slot_e.clear()
	_slot_s.clear()
	_slot_sum.clear()
	var far_edges := PackedInt32Array()
	var far_metres := PackedFloat32Array()
	var far_weights := PackedFloat32Array()
	var total := 0.0
	var z := lo.y
	while z <= hi.y + cell:
		var x := lo.x
		while x <= hi.x + cell:
			for e in graph.grid.get(LaneGraph.cell_key(Vector2(x, z)), PackedInt32Array()):
				if seen.has(e):
					continue
				seen[e] = true
				# PT-63: no town car starts on the stadium or port access lanes, nor on a street it
				# could only vanish from.
				if graph.e_access[e] or graph.e_stub[e]:
					continue
				var w: float = graph.e_lanes[e] * DENSITY[graph.e_class[e]] * SLOT
				var at := graph.e_s0[e] + 4.0
				while at < graph.e_s1[e] - 6.0:
					var point := graph.point_at(e, at)
					var l := _local(point)
					# The edge roadworks: no car between a barrier line and the map's edge.
					if absf(l.x) <= reach.x and l.y >= -reach.y and l.y <= front and not graph.closed_at(e, at + SHUT_ROOM) \
							and not graph.closed_at(e, at - SHUT_ROOM) and not graph.in_works_band(point):
						if l.y <= reach.y:
							total += w
							_slot_e.append(e)
							_slot_s.append(at)
							_slot_sum.append(total)
						else:
							far_edges.append(e)
							far_metres.append(at)
							far_weights.append(w)
					at += SLOT
			x += cell
		z += cell
	_slot_weight = total
	## The outer strip supplies replacements. Only the original band sets the density and fills the loading view.
	_local_slots = _slot_e.size()
	_slot_e.append_array(far_edges)
	_slot_s.append_array(far_metres)
	var weight := total
	for w in far_weights:
		weight += w
		_slot_sum.append(weight)
	# (At least 6 at any level; none only at density 0, main.gd's --traffic=none.)
	return clampi(int(total * density), 6 if density > 0.0 else 0, MAX_CARS)


func _try_spawn(anywhere: bool) -> bool:
	if _slot_e.is_empty():
		return false
	# A slot near the view, more likely the more traffic its road should carry.
	var last := _local_slots - 1 if anywhere and _local_slots > 0 else _slot_e.size() - 1
	var k := mini(_slot_sum.bsearch(_rng.randf() * _slot_sum[last]), last)
	var e := _slot_e[k]
	var cls := graph.e_class[e]
	var lane := _rng.randi() % graph.e_lanes[e]
	var s := clampf(_slot_s[k] + _rng.randf_range(-SLOT, SLOT) * 0.5, graph.e_s0[e] + 4.0, graph.e_s1[e] - 6.0)
	if graph.closed_at(e, s + SHUT_ROOM) or graph.closed_at(e, s - SHUT_ROOM) \
			or graph.lane_closed(e, lane, s - SHUT_ROOM, graph.e_s1[e]) \
			or (not crossing_lines.is_empty() and absf(s - crossing_lines.get(e, INF)) < 12.0):
		return false
	var q := graph.point_at(e, s, graph.lane_offset(e, lane))
	if keep_out.is_valid() and keep_out.call(q):
		return false
	var kind := Kind.CAR
	var r := _rng.randf()
	if cls == 0 and lane == graph.e_lanes[e] - 1 and r < 0.07:
		kind = Kind.BUS
	elif r < 0.17:
		kind = Kind.VAN
	elif r < 0.27 + taxi_wish and cls <= 1:
		kind = Kind.TAXI
	if _free_slots[kind].is_empty():
		kind = Kind.CAR
		if _free_slots[kind].is_empty():
			return false
	var y := graph.height(e, s)
	var shapes: Array = Models.TRAFFIC[kind]
	var shape := FleetLooks.body_shape(shapes, _looks.randf())
	# City-life satire #1: now and then a car is a loud supercar (a taxi's slot, its shape).
	var loud := false
	if kind == Kind.CAR and cls <= 1 and loud_count < loud_target and not _free_slots[Kind.TAXI].is_empty() \
			and _loud_rng.randf() < LOUD_CHANCE:
		kind = Kind.TAXI
		shapes = Models.TRAFFIC[kind]
		shape = Models.TAXI_SUPERCAR
		loud = true
	# Crazy drivers: now and then a taxi, a van, or (once at a time) a car's spawn drives wild.
	var crazy := 0
	# Not on a street outside the town's one connected net (`node_scc` 0: a cul-de-sac like Widok or
	# Kubusia Puchatka): no fare is in reach from there, and a crazy driver lives on its fares
	# (crazy_route.gd); the draw is made first, so the dice stay the same for every other spawn.
	if not loud and crazy_count < crazy_target and cls <= 2 and kind != Kind.BUS and _crazy_rng.randf() < CRAZY_CHANCE \
			and graph.node_scc[graph.e_b[e]] != 0:
		if pasat_count == 0 and cls <= 1 and _crazy_rng.randf() < CRAZY_PASAT_SHARE \
				and not _free_slots[Kind.TAXI].is_empty() and pasat_on_street() == null:
			kind = Kind.TAXI
			shapes = Models.TRAFFIC[kind]
			shape = Models.TAXI_PASAT
			crazy = 3
		elif kind == Kind.TAXI:
			crazy = 1
		elif kind == Kind.VAN:
			shape = 0
			crazy = 2
	if kind == Kind.VAN and crazy == 0 and _tow_rng.randf() < TOW_CHANCE:
		shape = Models.VAN_TOW if _tow_rng.randf() < 0.5 else Models.VAN_TOW_LOADED
	# F 2026-12-20: now and then a town car's spawn is a moped or a motorbike (BIKE_*; its own
	# generator, so every other draw stays the same; not on a living street).
	if kind == Kind.CAR and not loud and crazy == 0 and cls <= 2 and _bike_rng.randf() < bike_share \
			and not _free_slots[Kind.BIKE].is_empty():
		kind = Kind.BIKE
		shapes = Models.TRAFFIC[kind]
		shape = 0
		var roll := _bike_rng.randf()
		while shape < shapes.size() - 1 and roll >= float(shapes[shape]["share"]):
			roll -= float(shapes[shape]["share"])
			shape += 1
	# F 2026-12-23: now and then a lorry on a road fit for one (lorries.gd; its own dice).
	var lorry := kind == Kind.CAR and not loud and crazy == 0 and lorries.wants(e, s) and not _free_slots[Kind.BUS].is_empty()
	if lorry:
		kind = Kind.BUS
		shapes = Models.TRAFFIC[kind]
		shape = Models.BUS_LORRY
	var look: Dictionary = shapes[shape]
	var size: Vector3 = look["size"]
	if not anywhere and birth_visible(Vector3(q.x, y, q.y), size.y, size.z * 0.5):
		return false
	if lorry and not _room_for_lorry(e, lane, s, size, anywhere):
		return false
	var lane_id: int = graph.e_lane0[e] + lane
	for o in _lane_cars[lane_id]:
		if absf((o as Driver).ls - s) < size.z + 12.0:
			return false
	if _lane_moves.owner_count > 0 and not _lane_moves.claims_clear(e, lane, lane, Vector2(s - size.z, s + size.z)):
		return false
	if Vector2(player_pos.x, player_pos.z).distance_to(q) < 14.0:
		return false
	# A clear start (F 2026-12-14, build 21): nor in the lane behind a standing player's car.
	if _behind_standing_player(e, s, q, y):
		return false
	# Step 5b: nor on a one-way street a racer is hopping the wrong way.
	if _hop_held.has(e):
		return false
	# Step 4b: nor in a racer's way: no driver answers for a car that was not there when it
	# chose its speed or began a pass (SPAWN_CLEAR).
	for racer in _racers:
		if racer.in_conn:
			continue
		if racer.edge == e:
			var ahead := s - racer.s
			if ahead > -6.0 and ahead < SPAWN_CLEAR + racer.v * racer.v / (2.0 * SPAWN_BRAKE):
				return false
		elif graph.e_reverse[racer.edge] == e and (racer.pass_t > 0.0 or racer in _racers_out):
			var ahead := graph.e_len[e] - s - racer.s
			if ahead > -6.0 and ahead < SPAWN_CLEAR + (racer.v + SPAWN_V) * SPAWN_PASS_T:
				return false
	# Lanes of different roads meet at junctions: keep clear of every car, not just this lane's.
	for o in _active:
		if Vector2(o.pos.x, o.pos.z).distance_squared_to(q) < 100.0 + o.length * o.length:
			return false
	# Check the candidate against the current tram positions before committing the spawn.
	if _free.is_empty() or (trams != null and _tram_at_spawn(q, y)):
		return false
	var d: Driver = _free.pop_back()
	_clear_racer(d)
	d.kind = kind
	d.slot = _free_slots[kind][_free_slots[kind].size() - 1]
	_free_slots[kind].resize(_free_slots[kind].size() - 1)
	_counts[kind] += 1
	d.size = size
	d.length = size.z
	d.shape = shape
	var paints: Array = look["paint"]
	var paint_roll := _rng.randi()
	var livery := 0
	if kind == Kind.VAN and shape < Models.VAN_TOW:
		livery = FleetLooks.livery(paint_roll / FleetLooks.TABLE_SIZE)
	if livery > 0:
		paint_courier(d, livery)
	elif kind == Kind.CAR or (kind == Kind.VAN and crazy == 0 and shape < Models.VAN_TOW):
		var appearance := FleetLooks.sample(shape, paint_roll, kind == Kind.VAN)
		d.paint = FleetLooks.SWATCHES[appearance & 31]
		if kind == Kind.CAR:
			d.upload_paint = FleetLooks.pack(d.paint, appearance >> 7, (appearance >> 5) & 3)
	else:
		d.paint = Color(paints[paint_roll % paints.size()])
	d.lorry = lorry
	if lorry:
		lorries.out += 1
		lorries.dress(d)
	d.speed_factor = _rng.randf_range(0.85, 1.08) * (0.85 if kind == Kind.BUS else 1.0)
	d.accel_factor = 0.7 if kind == Kind.BUS else _rng.randf_range(0.85, 1.15)
	d.loud = loud
	if loud:
		loud_count += 1
		d.paint = Color(paints[_loud_rng.randi() % paints.size()])
		d.speed_factor = _loud_rng.randf_range(LOUD_SPEED.x, LOUD_SPEED.y)
		d.accel_factor = LOUD_ACCEL
	d.persistent = false
	d.ghost = false
	d.node = null
	d.core_only = false
	d.crazy = crazy
	if crazy > 0:
		crazy_count += 1
		d.accel_factor = 1.3
		if crazy == 3:
			pasat_count += 1
			d.paint = Color(PASAT_PAINT[_crazy_rng.randi() % PASAT_PAINT.size()])
	_start(d, e, lane, s)
	if kind == Kind.BIKE:
		_bike_stats(d, look)
	if kind == Kind.CAR and crazy == 0 and _elka_rng.randf() < elka_share:
		d.dress = DRESS_ELKA
		d.speed_factor = ELKA_PACE
		d.accel_factor = ELKA_ACCEL
		d.paint = Color("#f2f2ee")
		elka_count += 1
	if crazy > 0:
		_crazy_stats(d)
	Manners.assign(d, _manner_rng)
	d.v = graph.e_speed[e] * 0.6
	if d.bike_top > 0.0:
		d.v = minf(d.v, d.bike_top)
	if crazy > 0:
		crazy_spawned.emit(d)
	return true


## Whether a lorry fits in lane (e, lane) with its middle at s: nose and tail out of sight and clear
## of every car (the spawn's own tests look at the middle and at a car's length).
func _room_for_lorry(e: int, lane: int, s: float, size: Vector3, anywhere: bool) -> bool:
	for along: float in [-0.5, 0.5]:
		var p := graph.point_at(e, s + along * size.z, graph.lane_offset(e, lane))
		if not anywhere and birth_visible(Vector3(p.x, graph.height(e, s), p.y), size.y):
			return false
		if player_on_road and p.distance_squared_to(Vector2(player_pos.x, player_pos.z)) < 400.0:
			return false
		for o in _active:
			if p.distance_squared_to(Vector2(o.pos.x, o.pos.z)) < 50.0 + o.length * o.length * 0.5:
				return false
	return true


## A bike's character (models.gd TRAFFIC[Kind.BIKE]: its top speed, pace and pull), after _start.
func _bike_stats(d: Driver, look: Dictionary) -> void:
	var pace: Vector2 = look["pace"]
	d.speed_factor = _bike_rng.randf_range(pace.x, pace.y)
	d.accel_factor = float(look["pull"])
	d.bike_top = float(look["top"]) / 3.6
	d.lean_yaw = d.yaw
	d.rider_bits = MotoModels.rider_bits(hash(d.speed_factor))


## A crazy driver's racer mode with no route (CRAZY_* above), after _start (which clears a pooled
## car's racer stats). Step 6b part 3: crazy_route.gd arms it with its ladder.gd CRAZY profile at its
## first fare (RaceSession `start`).
func _crazy_stats(d: Driver) -> void:
	d.race_top = CRAZY_TOP[d.crazy]
	d.race_accel = CRAZY_ACCEL[d.crazy]
	d.race_lat = CRAZY_LAT[d.crazy]
	d.race_block = CRAZY_BLOCK[d.crazy]
	d.race_mistake = CRAZY_MISTAKE[d.crazy]
	d.race_effort = 1.0
	d.race_corner = 1.0
	d.race_boost = 1.0


## Racer AI step 6b part 3, for the race bench (`crazy` races): a crazy driver of kind `crazy`
## (CRAZY_*: 1 a taxi, 2 a courier's van, 3 the Pasatini) on lane (e, lane) at s, standing, out of
## the pool as the band makes one (the city taxi's shape, the panel van, TAXI_PASAT), never drawn by
## the band's own generators; null if the pool has no car of its kind. Not persistent: the caller
## decides.
func add_crazy(e: int, lane: int, s: float, crazy: int) -> Driver:
	var kind := Kind.VAN if crazy == 2 else Kind.TAXI
	if not _ready_done or crazy < 1 or crazy > 3 or _free.is_empty() or _free_slots[kind].is_empty():
		return null
	var d: Driver = _free.pop_back()
	_clear_racer(d)
	d.kind = kind
	d.slot = _free_slots[kind][_free_slots[kind].size() - 1]
	_free_slots[kind].resize(_free_slots[kind].size() - 1)
	_counts[kind] += 1
	var shape := Models.TAXI_PASAT if crazy == 3 else 0
	var look: Dictionary = Models.TRAFFIC[kind][shape]
	d.size = look["size"]
	d.length = d.size.z
	d.shape = shape
	d.paint = Color(PASAT_PAINT[0] if crazy == 3 else look["paint"][0])
	d.speed_factor = 1.0
	d.accel_factor = 1.3
	d.loud = false
	d.persistent = false
	d.ghost = false
	d.node = null
	d.core_only = false
	d.crazy = crazy
	if crazy == 2:
		paint_courier(d, 1 + d.slot % (FleetLooks.LIVERIES.size() - 1))
	crazy_count += 1
	if crazy == 3:
		pasat_count += 1
	_start(d, e, lane, s)
	_crazy_stats(d)
	d.v = 0.0
	crazy_spawned.emit(d)
	return d


## Puts a van in courier livery `id` (fleet_looks.gd LIVERIES): `paint` is its body colour, the
## upload carries the livery too.
func paint_courier(d: Driver, id: int) -> void:
	d.paint = FleetLooks.LIVERIES[id]["body"]
	d.upload_paint = FleetLooks.pack_livery(id)


## Road life (2026-11-26, road_life.gd's wedding convoy): a CAR of `shape` in `paint` dressed
## `dress` (DRESS_*) on lane (e, lane) at s, standing, out of the pool; persistent (the caller lets
## it go); null if the pool has no car. Its pace is the town's (speed_factor 1: the caller sets it).
## `kind` TAXI: that pool's shape instead (the Pasatini of street_pursuit.gd).
func add_car(e: int, lane: int, s: float, shape: int, paint: Color, dress := DRESS_NONE, kind := Kind.CAR) -> Driver:
	if not _ready_done or _free.is_empty() or _free_slots[kind].is_empty():
		return null
	var d: Driver = _free.pop_back()
	_clear_racer(d)
	d.kind = kind
	d.slot = _free_slots[kind][_free_slots[kind].size() - 1]
	_free_slots[kind].resize(_free_slots[kind].size() - 1)
	_counts[kind] += 1
	var look: Dictionary = Models.TRAFFIC[kind][shape]
	d.size = look["size"]
	d.length = d.size.z
	d.shape = shape
	d.paint = paint
	d.speed_factor = 1.0
	d.accel_factor = 1.0
	d.loud = false
	d.persistent = true
	d.ghost = false
	d.node = null
	d.core_only = false
	d.crazy = 0
	_start(d, e, lane, s)
	d.dress = dress
	d.v = 0.0
	return d


var _spawn_generation := 0


## Puts a driver on a lane and clears transient state so a pooled driver starts fresh.
func _start(d: Driver, e: int, lane: int, s: float, keep_cut_memory := false, relocating := false) -> void:
	if d.active and d.kind == Kind.CAR:
		_near_cars.drop(d)
	elif d.active:
		_near_fleet.drop(d)
	d.width_scale = 1.0
	_clear_hit(d)
	_lane_moves.detach(d)
	_committed_cuts.erase(d)
	d.cut_reversing = false
	d.trace = Callable()
	d.cut_wait = 0.0
	d.cut_checked = Vector3i(-1, -1, -1)
	d.cut_checked_line = null
	d.cut_check_phase = posmod(_cut_phase_seed * 7, 16) / 16.0
	_cut_phase_seed += 1
	_spawn_generation += 1
	d.generation = _spawn_generation
	d.active = true
	d.reg = -1
	d.next_reg = -1
	d.stun = 0.0
	d.daze = 0.0
	d.slide = 0.0
	d.held = false
	d.still = 0.0
	Manners.reset(d, relocating)
	d.recovery = null
	d.squeeze = 0.0
	d.clip = 1.0
	d.pending = 0.0
	d.arrived = false
	d.bike_top = 0.0
	d.rider_bits = 0
	d.lean = 0.0
	d.lean_yaw = d.yaw
	d.route = PackedFloat32Array()
	d.finish = -1
	d.finish_zone = Vector4.ZERO
	d.hitch = Vector2.INF
	d.plan = null
	d.commit = null
	d.plan_edge = -1
	d.wrong_edge = -1
	d.end_from = INF
	d.back = BACK_NONE
	d.back_v = 0.0
	d.back_wait = 0.0
	d.back_edge = -1
	d.conn_end = -1.0
	d.run_red = false
	d.edge_wait = -1.0
	d.edge_failed = false
	d.edge_visits.clear()
	d.edge_exits.clear()
	d.yield_t = 0.0
	d.aside = 0.0
	d.flees = false
	d.way_t = 0.0
	d.way_back = false
	d.turn_v = 0.0
	d.cross_ignore = 0.0
	d.cross_wait = 0.0
	d.tram_gap = INF
	d.pass_t = 0.0
	d.pass_cap = INF
	d.pass_wait = 0.0
	d.off_v = 0.0
	d.swerve = 0.0
	d.swerve_now = 0.0
	d.swerve_t = 0.0
	d.shoulder = 0.0
	d.shoulder_t = 0.0
	d.look_tick = -2
	d.lane_hold = 0.0
	d.away_debt = 0.0
	d.away_pace = 1.0
	d.race_headway = RACE_HEADWAY
	d.craft = false
	if not d.persistent:
		_clear_racer(d)
		d.race_boost = 1.0
		d.cuts = {}
		d.race_mistake = 0.0
		d.race_wrong = 0
		d.race_block = 0.0
		d.race_dare = 1.0
		d.race_knot = RACE_KNOT_LAST
		d.race_cross_wait = RACE_CROSS_WAIT
		d.race_rng = null
	d.on_cut = false
	if not keep_cut_memory:
		_reset_cut_refusals(d)
	d.doubt = false
	d.hop_go = false
	d.mistake_side = 0.0
	d.snow_slip = false
	d.block_t = 0.0
	d.held_up = 0.0
	d.wrong_t = 0.0
	# The night-buses loop: a pooled driver forgets its last stop (and a ring bus's parking).
	d.halt_e = -1
	d.halting = false
	d.tag = ""
	if not relocating or not d.manner_profile:
		d.dress = DRESS_NONE
	d.slips_lights = false
	d.hazard = false
	d.road_lights_off = false
	d.parked = false
	d.line = null
	d.line_was = null
	d.line_cuts = []
	d.line_carry = Vector2.ZERO
	d.line_dyn = 0.0
	d.way.clear()
	d.way_cut.clear()
	d.way_wrong.clear()
	_enter_edge(d, e, lane, s)
	d.prev_edge = -1
	var p := graph.point_at(e, s, d.off)
	d.pos = Vector3(p.x, graph.height(e, s), p.y)
	var dir := graph.direction(e, s)
	d.yaw = atan2(-dir.x, -dir.y)
	d.visible = d.ghost == false and on_screen(d.pos, d.size.y)
	_active.append(d)
	if d.lorry:
		Lorries.pose(d, self, p)


func _release(d: Driver) -> void:
	_clear_hit(d)
	var body_slot := d.body_slot
	if body_slot >= 0:
		_release_body(body_slot)
	_lane_moves.detach(d)
	_committed_cuts.erase(d)
	d.trace = Callable()
	_reset_cut_refusals(d)
	if d.manner_profile:
		Manners.reset(d, false)
	if d.reg >= 0:
		_lane_cars[d.reg].erase(d)
	d.reg = -1
	d.active = false
	if d.kind == Kind.CAR:
		_near_cars.drop(d)
	else:
		_near_fleet.drop(d)
	if d.loud:
		d.loud = false
		loud_count -= 1
	if d.lorry:
		d.lorry = false
		lorries.out -= 1
	if d.dress == DRESS_ELKA:
		elka_count -= 1
	d.dress = DRESS_NONE
	d.hazard = false
	d.road_lights_off = false
	d.indicator = Indicator.OFF
	d.brake_lamp = false
	d.flash = false
	if d.crazy > 0:
		crazy_released.emit(d)
		crazy_count -= 1
		if d.crazy == 3:
			pasat_count -= 1
		d.crazy = 0
	if d.kind < Kind.NODE and d.slot >= 0:
		d.row = -1
		if not _packed_last:
			var base := d.slot * 16
			for k in 12:
				_buf[d.kind][base + k] = 0.0
		d.upload_paint = d.paint
		if d != _scene_police_driver:
			_free_slots[d.kind].append(d.slot)
		_counts[d.kind] -= 1
		d.slot = -1
		if d.kind == Kind.POLICE:
			# Loop 3g-1: police.gd sets the pause before the next patrol (patrol_wait).
			police_released.emit(d)
			_police_reset(d)
		elif d.lights:
			# Road life stage 3: the fire engine's lights go off with it.
			d.lights = false
			_sirens.erase(d)
	var at := _active.find(d)
	if at >= 0:
		_active[at] = _active[_active.size() - 1]
		_active.resize(_active.size() - 1)
	if not d.persistent and not d.ghost and d != _scene_police_driver:
		_free.append(d)


# --- rivals and the autopilot ------------------------------------------------------

## A persistent driver that draws itself with `node` (a rival's car).
func add_node_driver(node: Node3D, size: Vector3, e: int, lane: int, s: float, kind := Kind.NODE) -> Driver:
	var d := Driver.new()
	d.kind = kind
	d.node = node
	d.persistent = true
	d.core_only = true
	d.size = size
	d.length = size.z
	d.speed_factor = 1.08
	d.accel_factor = 1.3
	node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_start(d, e, lane, s)
	return d


## The autopilot's invisible driver; the game puts the player's car where it is.
func add_ghost(e: int, lane: int, s: float) -> Driver:
	var d := Driver.new()
	d.kind = Kind.NODE
	d.ghost = true
	d.persistent = true
	d.core_only = true
	d.size = Vector3(1.8, 1.5, 4.0)
	d.length = 4.0
	_start(d, e, lane, s)
	return d


## The one Pasatini shared by roaming traffic, the pursuit and its caught scene.
func pasat_on_street() -> Driver:
	for d in _active:
		if d.active and d.kind == Kind.TAXI and d.shape == Models.TAXI_PASAT:
			return d
	return null


## Scripted scenes can replace a roaming Pasatini once it is out of the picture.
func make_room_for_pasat() -> bool:
	var d := pasat_on_street()
	if d == null:
		return true
	if d.persistent or birth_visible(d.pos, d.size.y, d.length * 0.5):
		return false
	remove(d)
	return true


func remove(d: Driver) -> void:
	if d.active:
		_release(d)


## Moves a driver to a lane position at once (and its node, if any).
func teleport(d: Driver, e: int, lane: int, s: float) -> void:
	var keep_cut_memory := racing_mode(d) and not d.route.is_empty()
	if d.active and d.kind < Kind.NODE:
		# Loop 3g-1: a pooled car (a chasing police car off the map's edge) keeps its slot.
		if d.reg >= 0:
			_lane_cars[d.reg].erase(d)
		_active.erase(d)
	elif d.active:
		_release(d)
	_start(d, e, lane, s, keep_cut_memory, true)
	d.v = 0.0
	_place(d)


## Starts racing to graph node `finish`: the driver follows the shortest path by the metres of
## `dist`, or with `plan` (a race_planner.gd Plan to the same node) the quickest way for this
## racer where the plan knows one (`dist` still gives the metres left, `remaining`). It is home
## (`arrived`) at the end of a street into that node, and with a plan made for a finish's circle
## on any street through the circle, where the street enters it (the plan's `ends`).
## A resend in the same police chase carries on paying delay and finishing a turn-back.
func race_to(d: Driver, finish: int, dist: PackedFloat32Array, plan = null, same_chase := false,
		finish_zone := Vector4.ZERO, same_leg := false) -> void:
	RaceCommit.retarget(self, d, plan != null, same_chase or same_leg)
	RaceCommit.interrupt_lane_move(self, d)
	if not same_chase or d.finish != finish:
		d.edge_visits.clear()
	if not same_chase:
		d.edge_exits.clear()
		d.edge_wait = -1.0
		d.edge_failed = false
	d.route = dist
	d.finish = finish
	d.finish_zone = finish_zone
	d.plan = plan
	if Recovery.enabled(self, d):
		Recovery.entered_race(d, not same_chase)
	if not same_chase:
		d.turns_back = 0
		d.away_debt = 0.0
		if d.back != BACK_NONE and not d.in_conn:
			# A fresh race looks at the street itself.
			d.back = BACK_NONE
			d.back_v = 0.0
	d.arrived = false
	d.end_from = INF
	if not d.in_conn and (not same_chase or d.back == BACK_NONE):
		_choose_next(d)


## A racing driver's metres to its finish, counted anew (`dist`: without the streets its plan
## has shut, after `turned_back`): what `remaining` reads. Its way on is its plan's as before.
func reroute(d: Driver, dist: PackedFloat32Array, reconsider := false) -> void:
	if not d.route.is_empty():
		d.route = dist
		if reconsider and d.back == BACK_NONE and not d.in_conn:
			RaceCommit.interrupt_lane_move(self, d)
			_choose_next(d)


## A driver that raced on a call (a police chase going past, a fire engine) is town traffic from here:
## no route, and none of the racer's pull, which would keep it out of the town's manners.
func to_town(d: Driver) -> void:
	stop_racing(d)
	_clear_racer(d)


func _clear_racer(d: Driver) -> void:
	d.race_top = 0.0
	d.race_accel = 0.0
	d.race_p = 0.0
	d.race_brake = 0.0
	d.race_share = 1.0
	d.race_effort = 1.0
	d.race_corner = 1.0


## Returns a racer to traffic and drops its avoidance state so normal yielding resumes.
func stop_racing(d: Driver) -> void:
	d.trace = Callable()
	if d.move_reservation >= 0 or d.move_request >= 0:
		_lane_moves.interrupt(self, d)
	d.route = PackedFloat32Array()
	d.finish = -1
	d.finish_zone = Vector4.ZERO
	d.away_debt = 0.0
	if d.recovery != null:
		d.recovery.pause(d)
		d.recovery = null
	d.race_headway = RACE_HEADWAY
	d.craft = false
	d.squeeze = 0.0
	_pass_end(d, 0.0)
	d.cross_ignore = 0.0
	d.cross_wait = 0.0
	d.block_t = 0.0
	d.block_off = 0.0
	d.block_wait = 0.0
	d.plan = null
	d.commit = null
	_reset_cut_refusals(d)
	d.edge_visits.clear()
	d.edge_exits.clear()
	d.plan_edge = -1
	d.wrong_edge = -1
	d.end_from = INF
	if d.back != BACK_NONE and not d.in_conn:
		d.back = BACK_NONE
		d.back_v = 0.0
	d.arrived = false
	d.run_red = false
	if not d.in_conn:
		_choose_next(d)


# --- loop 2d-1: Łuber's GPS moments (gps_moments.gd) -----------------------------------------

## Sends driver d onto edge f at the junction ahead (a GPS U-turn: f is the way back); false if
## it is already in the junction or f is not one of the junction's ways out.
func turn_next(d: Driver, f: int) -> bool:
	if not d.active or d.in_conn or f < 0 or not f in graph.node_out[graph.e_b[d.edge]]:
		return false
	if d.move_reservation >= 0 or d.move_request >= 0:
		_lane_moves.interrupt(self, d)
	var e := d.edge
	d.next_edge = f
	d.move_merge_possible = graph.e_lanes[f] < graph.e_lanes[e]
	d.next_lane = graph.next_lane(e, d.lane, f)
	d.conn = graph.connector(e, d.lane, f, d.next_lane)
	d.conn_len = LaneGraph.bezier_length(d.conn)
	d.conn_y0 = graph.height(e, graph.e_s1[e])
	d.conn_y1 = graph.height(f, graph.e_s0[f])
	d.v_turn = 3.5
	d.next_reg = graph.e_lane0[f] + d.next_lane
	return true


## Driving distance left to the race finish (with a plan: to where its street enters the
## finish's circle, when it is on one that does).
func remaining(d: Driver) -> float:
	if d.route.is_empty():
		return INF
	if d.in_conn:
		var onto := d.conn_end if d.conn_end >= 0.0 else graph.e_s0[d.next_edge]
		return (d.conn_len - d.cu) + (d.plan.metres(d.route, d.next_edge, onto) if d.plan != null else graph.remaining(d.route, d.next_edge, onto))
	return d.plan.metres(d.route, d.edge, d.s) if d.plan != null else graph.remaining(d.route, d.edge, d.s)


func drivers() -> Array[Driver]:
	return _active


## A street race retains the original town pace while its race session is active.
func use_race_traffic(session: RefCounted, on: bool) -> void:
	Manners.race_traffic(self, session, on)


# --- loop 3g-1: the police ----------------------------------------------------------------

## Patrol cars come and go with the band like the rest, but by their own count: below
## `police_target` and once the pause after the last one is over, one appears out of sight on a
## main or secondary road (never within `police_min_dist` of the player).
func _manage_police() -> void:
	if patrol_wait > 0.0 or _free_slots[Kind.POLICE].is_empty():
		return
	var roaming := 0
	for d in _active:
		if d.kind == Kind.POLICE and d.patrol:
			roaming += 1
	if roaming >= police_target:
		return
	for attempt in 6:
		var d := _try_spawn_police()
		if d != null:
			police_spawned.emit(d)
			return


func _try_spawn_police() -> Driver:
	if _slot_e.is_empty() or _free.is_empty():
		return null
	var k := mini(_slot_sum.bsearch(_rng.randf() * _slot_sum[_slot_sum.size() - 1]), _slot_e.size() - 1)
	var e := _slot_e[k]
	if graph.e_class[e] > 1:
		return null  # main and secondary roads only (police.md section 2)
	var lane := _rng.randi() % graph.e_lanes[e]
	var s := clampf(_slot_s[k], graph.e_s0[e] + 4.0, graph.e_s1[e] - 6.0)
	if graph.lane_closed(e, lane, s - SHUT_ROOM, graph.e_s1[e]):
		return null
	var q := graph.point_at(e, s, graph.lane_offset(e, lane))
	if birth_visible(Vector3(q.x, graph.height(e, s), q.y), 1.6, 3.0):
		return null
	var me := Vector2(player_pos.x, player_pos.z)
	if me.distance_to(q) < maxf(police_min_dist, 14.0):
		return null
	# Ahead of a moving player (one behind would leave the band before it is met).
	var going := Vector2(player_vel.x, player_vel.z)
	if going.length() > 3.0 and (q - me).dot(going) < 0.0:
		return null
	if not _lane_clear(e, lane, s, 16.0, q):
		return null
	# Every third patrol car is the van (the silver Crafter), picked by a counter, not _rng.
	_patrol_spawns += 1
	var d := _take_police(3 if _patrol_spawns % 3 == 0 else 0)
	d.patrol = true
	d.persistent = false
	_start(d, e, lane, s)
	d.v = graph.e_speed[e] * 0.6
	return d


## True if lane (e, lane) has nobody within `room` metres of s, and nobody stands near q.
func _lane_clear(e: int, lane: int, s: float, room: float, q: Vector2) -> bool:
	if graph.lane_closed(e, lane, s - room, s + room):
		return false
	for o in _lane_cars[graph.e_lane0[e] + lane]:
		if absf((o as Driver).ls - s) < room:
			return false
	for o in _active:
		if Vector2(o.pos.x, o.pos.z).distance_squared_to(q) < 49.0 + o.length * o.length:
			return false
	return true


## A police driver from the pool (shape 0 the patrol estate, 1 the guards' car, 2 the ambulance,
## 3 the patrol van), not yet placed.
func _take_police(shape: int, reserved_scene := false) -> Driver:
	var d: Driver
	if reserved_scene:
		if _scene_police_driver == null:
			_scene_police_driver = Driver.new()
		d = _scene_police_driver
		d.slot = POLICE_SCENE_SLOT
	else:
		d = _free.pop_back()
		d.slot = _free_slots[Kind.POLICE][_free_slots[Kind.POLICE].size() - 1]
		_free_slots[Kind.POLICE].resize(_free_slots[Kind.POLICE].size() - 1)
	d.kind = Kind.POLICE
	_counts[Kind.POLICE] += 1
	# The crash scenes: shape 2 the ambulance (the panel van; models.gd police_mesh()); shape 3 the
	# patrol van (the same body, silver with the police livery).
	d.size = [Vector3(1.85, 1.62, 4.7), Vector3(1.63, 1.43, 4.14), Vector3(1.98, 2.56, 5.2),
			Vector3(1.98, 2.56, 5.2)][clampi(shape, 0, 3)]
	d.length = d.size.z
	d.shape = shape
	d.paint = police_paint(shape)
	d.speed_factor = 0.95
	d.accel_factor = 1.0
	d.ghost = false
	d.node = null
	d.core_only = true
	_police_reset(d)
	return d


static func police_paint(shape: int) -> Color:
	return [Models.POLICE_SILVER, Models.GUARD_MUSTARD, Models.AMBULANCE_YELLOW,
			Models.POLICE_SILVER][clampi(shape, 0, 3)]


## Clears a police car's state (on taking it and on releasing it).
func _police_reset(d: Driver) -> void:
	d.lights = false
	d.lights_drawn = false
	d.patrol = false
	d.parked = false
	d.chase = false
	d.v_cap = 0.0
	d.keep_gap = 2.4
	d.goal = Vector2.INF
	d.persistent = false
	_sirens.erase(d)


## Loop 3g-1, for police.gd: a police car on lane (e, lane) at s (a blocker, the roadblock, a
## test's chaser), kept until remove(); null if the pool is empty.
func add_police(e: int, lane: int, s: float, shape := 0, reserved_scene := false) -> Driver:
	if not _ready_done:
		return null
	if reserved_scene:
		if _scene_police_driver != null and _scene_police_driver.active:
			return null
	elif _free_slots[Kind.POLICE].is_empty() or _free.is_empty():
		return null
	var d := _take_police(shape, reserved_scene)
	d.persistent = true
	_start(d, e, lane, s)
	d.v = 0.0
	return d


## Loop 3g-1: parks a police car at `at`, heading `yaw` (a speed trap's car on the kerb facing
## the traffic, a blocker across a lane), by s along edge e (where it pulls out from). It is
## never driven and keeps its body near the player (it is solid). It leaves every lane, or with
## `block_lane` (a lane of e) stands in that one at s, so the traffic there stops behind it.
func park(d: Driver, e: int, s: float, at: Vector3, yaw: float, block_lane := -1) -> void:
	if graph.works_at(Vector2(at.x, at.z), d.length * 0.5):
		return
	_lane_moves.detach(d)
	if d.obstruction_reason != Manners.Obstruction.NONE:
		Manners.clear_obstruction(d)
	if d.manner_profile:
		Manners.clear_brake(d)
		d.hazard_lamp_until = 0.0
		d.nervous_stop_until = 0.0
	_clear_hit(d)
	_committed_cuts.erase(d)
	d.cut_reversing = false
	d.cut_pending = false
	if d.reg >= 0:
		_lane_cars[d.reg].erase(d)
	d.reg = -1
	d.next_reg = -1
	if block_lane >= 0:
		_register(d, graph.e_lane0[e] + block_lane)
		d.lane = block_lane
	d.ls = s
	d.parked = true
	d.edge = e
	d.s = s
	d.in_conn = false
	d.v = 0.0
	d.route = PackedFloat32Array()
	d.pos = at
	d.yaw = yaw
	d.park_yaw = yaw
	d.clip = 1.0
	d.visible = on_screen(d.pos, d.size.y)
	d.near_occupant = _lane_moves.add_near(d)
	update_near_occupant(d.near_occupant, at, Vector3.ZERO, yaw, Vector2(d.length, d.size.x))


## The crash scenes (crash_scenes.gd): a traffic car of shape `shape` (models.gd TRAFFIC[kind],
## a car unless `kind` says TAXI: the road life's taxi check) in `paint`, parked at `at` heading
## `yaw` and standing in lane `block_lane` of edge e at s (as park()): a wreck, a stopped taxi.
## Kept until drop_parked(); null if the pool is out.
func add_parked_car(e: int, s: float, at: Vector3, yaw: float, block_lane: int, shape: int, paint: Color, kind := Kind.CAR) -> Driver:
	if graph.works_at(Vector2(at.x, at.z), 3.0):
		return null
	if not _ready_done or _free_slots[kind].is_empty() or _free.is_empty():
		return null
	var d: Driver = _free.pop_back()
	_clear_racer(d)
	d.kind = kind
	d.slot = _free_slots[kind][_free_slots[kind].size() - 1]
	_free_slots[kind].resize(_free_slots[kind].size() - 1)
	_counts[kind] += 1
	var shapes: Array = Models.TRAFFIC[kind]
	d.shape = clampi(shape, 0, shapes.size() - 1)
	d.size = shapes[d.shape]["size"]
	d.length = d.size.z
	d.paint = paint
	d.speed_factor = 1.0
	d.accel_factor = 1.0
	d.persistent = true
	d.ghost = false
	d.node = null
	d.core_only = false
	_start(d, e, block_lane, s)
	park(d, e, s, at, yaw, block_lane)
	return d


## Phase B of the reactions plan (Opus review, 20 Dec): a thrown rider's bike at rest on the road
## stands in its lane as a parked BIKE driver with no slot (never drawn: the crash pool draws the
## bike; no body: bikes have none) until its crash is over, so the cars behind stop or go round it
## like any parked wreck instead of driving through it. Off the road (no lane within WRECK_SNAP m on
## its level) it blocks nothing.
const WRECK_SNAP := 1.6
const WRECK_SIZE := Vector3(0.9, 0.7, 2.0)
## Crash id (bike_riders.gd crashes index) -> its blocking driver. Only `_on_bike_cleared` ever
## drops one (persistent: the band's remove() and the bike-hit sweep leave it alone), so the map
## never holds a driver the pool has handed to another car.
var _wrecks := {}


func _on_bike_down(id: int, at: Vector3, yaw: float) -> void:
	_on_bike_cleared(id)
	if not _ready_done or _free.is_empty() or graph == null:
		return
	var hit := graph.snap(Vector2(at.x, at.z), WRECK_SNAP, Vector2.ZERO, false, false, false, false, at.y)
	if hit.is_empty():
		return
	var d: Driver = _free.pop_back()
	_clear_racer(d)
	d.kind = Kind.BIKE
	d.slot = -1
	d.shape = 0
	d.size = WRECK_SIZE
	d.length = WRECK_SIZE.z
	d.speed_factor = 1.0
	d.accel_factor = 1.0
	d.persistent = true
	d.ghost = false
	d.node = null
	d.core_only = false
	_start(d, hit[0], hit[1], hit[2])
	park(d, hit[0], hit[2], at, yaw, hit[1])
	_wrecks[id] = d


func _on_bike_cleared(id: int) -> void:
	var d: Driver = _wrecks.get(id)
	if d != null:
		_wrecks.erase(id)
		drop_parked(d)


## A thrown rider's run back to his bike (bike_riders.gd `_run_step`, Opus review: never through
## traffic): no moving car and not the player within WAY_ROOM m (plus its half length) of the line
## `from`-`to` now or over the next WAY_AHEAD s, sampled at WAY_STEPS points.
const WAY_ROOM := 1.2
const WAY_AHEAD := 1.5
const WAY_STEPS := 4
func bike_way_clear(from: Vector3, to: Vector3) -> bool:
	var a := Vector2(from.x, from.z)
	var b := Vector2(to.x, to.z)
	for k in WAY_STEPS:
		var t := WAY_AHEAD * k / float(WAY_STEPS - 1)
		var p := Vector2(player_pos.x + player_vel.x * t, player_pos.z + player_vel.z * t)
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)) < WAY_ROOM + 2.3:
			return false
	for d in _active:
		if d.parked or d.v < 0.5 or absf(d.pos.y - from.y) > 3.0:
			continue
		var f := Vector2(-sin(d.yaw), -cos(d.yaw)) * d.v
		for k in WAY_STEPS:
			var t := WAY_AHEAD * k / float(WAY_STEPS - 1)
			var p := Vector2(d.pos.x, d.pos.z) + f * t
			if p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)) < WAY_ROOM + d.length * 0.5:
				return false
	return true


## A lying bike stops the town's cars, not a race or a chase (audit 22 Dec: a rival or a police car
## queued behind it for the crash's 14 s changed how a race played): once a racer or a chaser is
## within WRECK_GIVE m behind it in its lane, the wreck leaves the lane (it stays drawn; they squeeze
## past it) until its crash ends.
const WRECK_GIVE := 40.0
func _wrecks_give_way() -> void:
	for w: Driver in _wrecks.values():
		if w.reg < 0:
			continue
		for o: Driver in _lane_cars[w.reg]:
			if o != w and o.ls < w.ls and w.ls - o.ls < WRECK_GIVE and (o.chase or racing_mode(o)):
				_lane_cars[w.reg].erase(w)
				w.reg = -1
				break


## Wrecks lying in lanes now (the checks).
func wreck_count() -> int:
	return _wrecks.size()


## A persistent pool car (a wreck from add_parked_car(), the fire engine, a wedding car) leaves, its
## driver back to the pool. remove() keeps a persistent driver out of it.
func drop_parked(d: Driver) -> void:
	if d == null or (not d.active and (not d.persistent or d.node != null or d.kind >= Kind.NODE)):
		return
	d.persistent = false
	d.parked = false
	d.ghost = false  # an unseen one (ev_tow.gd's held lane) goes back to the pool too
	if d.active:
		_release(d)
	else:
		# _release already returned the rendered slot but kept the persistent driver with its owner.
		_free.append(d)


## The crash scenes: true if lane (e, lane) has nobody from s0 to s1 (with `room` m either side).
func lane_free(e: int, lane: int, s0: float, s1: float, room: float) -> bool:
	if graph.lane_closed(e, lane, s0 - room, s1 + room):
		return false
	for o in _lane_cars[graph.e_lane0[e] + lane]:
		var ls: float = (o as Driver).ls
		if ls > s0 - room and ls < s1 + room:
			return false
	return _lane_moves.claims_clear(e, lane, lane, Vector2(s0 - room, s1 + room))


## The closest driver waiting on one of the crossing's approaches. Speech picks the one
## nearest the player, while horns can alternate between the fronts of the queues.
func crossing_waiter(except: Driver = null, near := Vector3.INF) -> Driver:
	var best := INF
	var driver: Driver
	var by_player := near.is_finite()
	for e: int in crossing_lines:
		for lane in graph.e_lanes[e]:
			for d: Driver in _lane_cars[graph.e_lane0[e] + lane]:
				var gap := crossing_lines[e] - d.ls
				if d == except or d.in_conn or d.v >= 1.0 or gap <= 0.0 or gap >= 32.0:
					continue
				var score := near.distance_squared_to(d.pos) if by_player else gap
				if score < best:
					best = score
					driver = d
	return driver


## Whether `d` stands in the queue for a street crossing on its own road.
func crossing_ahead(d: Driver) -> bool:
	if crossing_lines.is_empty() or d.in_conn:
		return false
	var gap: float = crossing_lines.get(d.edge, -INF) - d.ls
	return gap > 0.0 and gap < 60.0


## Clearance from the crossing plane to traffic bodies. Admission leaves braking room, and a
## displaced car entering the strip while the family is out makes the scene clear immediately.
func crossing_clear(lines: Dictionary[int, float], approach: bool) -> bool:
	for e: int in lines:
		for lane in graph.e_lanes[e]:
			if approach and not lane_free(e, lane, lines[e] - 7.0, lines[e] + 7.0, 0.0):
				return false
			for d: Driver in _lane_cars[graph.e_lane0[e] + lane]:
				var at := graph.project(e, Vector2(d.pos.x, d.pos.z)) if d.hit_shift != Vector3.ZERO else d.ls
				var gap := lines[e] - at
				var brake := d.v * d.v / 14.0 + d.v * 0.25 if approach else 0.0
				if gap > -d.length * 0.5 - 2.0 and gap < d.length * 0.5 + 2.0 + brake:
					return false
	return true


## A nearby driver reacting to the column's lights. It speaks before pulling back into traffic.
func yielding_near(e: int, s: float, at: Vector3) -> Driver:
	var best := 48.0 * 48.0
	var driver: Driver
	for lane in graph.e_lanes[e]:
		for d: Driver in _lane_cars[graph.e_lane0[e] + lane]:
			if absf(d.ls - s) > 70.0 or d.yield_t <= 0.0 or not gives_way(d):
				continue
			var dist := d.pos.distance_squared_to(at)
			if dist < best:
				best = dist
				driver = d
	return driver


## An off-rail actor owns a handle for its lifetime and supplies its live footprint
## before the traffic step. Dimensions are longitudinal length and lateral width.
func add_near_occupant(at: Vector3, velocity: Vector3, yaw: float, size: Vector2) -> int:
	var slot: int = _lane_moves.add_near()
	update_near_occupant(slot, at, velocity, yaw, size)
	return slot


func update_near_occupant(slot: int, at: Vector3, velocity: Vector3, yaw: float, size: Vector2) -> void:
	_lane_moves.update_near(slot, at, velocity, yaw, size)


func remove_near_occupant(slot: int) -> void:
	_lane_moves.drop_near(slot)


## A read-only look for other driving policies. The caller supplies its prospective
## offset and travel time. It keeps ownership of its lane filtering and movement.
func lateral_occupancy_clear(d: Driver, lane: int, to: float, horizon: float, include_player := true) -> bool:
	var half := d.length * 0.5 + Manners.LaneMoves.BODY
	var span := Vector2(d.s - half, d.s + d.v * horizon + half)
	return not graph.lane_closed(d.edge, lane, span.x, graph.e_s1[d.edge]) \
			and _lane_moves.claims_clear(d.edge, d.lane, lane, span, d) \
			and _lane_moves.non_lane_clear(self, d, to, 0.0, horizon, horizon, include_player)


## Scene vehicles are already registered in their travel lane. Traffic checks the
## forward release, including claims and the live player, before restoring the cursor.
func scene_vehicle_clear(d: Driver) -> bool:
	return d.active and d.parked and d.reg >= 0 and _lane_moves.parked_release_clear(self, d)


func unpark_scene_vehicle(d: Driver) -> void:
	unpark(d, d.edge, d.lane, d.s, true)
	d.indicator = Indicator.OFF
	d.persistent = false
	Manners.assign(d, _manner_rng)


## Loop 3g-1: a parked police car pulls out onto lane (e, lane) at s, the traffic's way.
func unpark(d: Driver, e: int, lane: int, s: float, keep_offset := false) -> void:
	_clear_hit(d)
	var offset := _lat_at(e, s, Vector2(d.pos.x, d.pos.z)) if keep_offset else 0.0
	d.parked = false
	_enter_edge(d, e, lane, s)
	d.v = 0.0
	if keep_offset:
		d.off = offset
	_place(d)


# --- a car on a path of its own (parking_moves.gd) ----------------------------------------------
#
# A pool car that comes out of a yard is `parked` for everything here (never driven, never culled)
# while its owner moves it by hand; then it is handed over to the lane still rolling.

## A town car standing in a yard at `at`, in no lane; null if the pool is out. Kept (persistent)
## until `hand_over` or `drop_parked`.
func add_yard_car(e: int, lane: int, s: float, at: Vector3, yaw: float, rng: RandomNumberGenerator) -> Driver:
	var shape := FleetLooks.body_shape(Models.TRAFFIC[Kind.CAR], rng.randf())
	var look := FleetLooks.sample(shape, rng.randi(), false)
	var d := add_parked_car(e, s, at, yaw, lane, shape, FleetLooks.SWATCHES[look & 31])
	if d != null:
		d.upload_paint = FleetLooks.pack(d.paint, look >> 7, (look >> 5) & 3)
		park(d, e, s, at, yaw)
	return d


## Its place and speed now. The cars that move sideways look at its live body (`near_occupant`).
func steer_parked(d: Driver, at: Vector3, yaw: float, v: float) -> void:
	var fwd := Vector3(-sin(yaw), 0.0, -cos(yaw))
	d.pos = at
	d.yaw = yaw
	d.park_yaw = yaw
	d.v = v
	update_near_occupant(d.near_occupant, at, fwd * v, yaw, Vector2(d.length, d.size.x))


## It takes lane (e, lane): the cars behind follow it as one centred on metre `ls`.
func hold_lane(d: Driver, e: int, lane: int, ls: float) -> void:
	if d.reg != graph.e_lane0[e] + lane:
		_register(d, graph.e_lane0[e] + lane)
		d.lane = lane
	d.ls = ls


## Ordinary traffic from here on: its speed, heading and place stay, the band may let it go.
func hand_over(d: Driver, e: int, lane: int, s: float) -> void:
	var v := d.v
	d.parked = false
	d.persistent = false
	_enter_edge(d, e, lane, s)
	d.v = v
	d.indicator = Indicator.OFF
	Manners.assign(d, _manner_rng)
	_place(d)


## Its hazard lamps blink a few times: thank you.
func thank(d: Driver) -> void:
	d.hazard_lamp_until = graph.clock + Manners.BUMP_HAZARDS
	if not _brake_visuals.has(d):
		_brake_visuals.append(d)


## Whether a car may come out onto lane (e, lane) from the side now, its body on metres s0 to s1:
## nobody stands there or just past it, and everyone who comes can slow for it at `brake` m/s².
## Racers, sirens and the lane beside (a waiting car may change into this one) keep it back too.
func pull_out_clear(d: Driver, e: int, lane: int, s0: float, s1: float, brake: float) -> bool:
	for k in range(maxi(lane - 1, 0), mini(lane + 2, graph.e_lanes[e])):
		for o: Driver in _lane_cars[graph.e_lane0[e] + k]:
			if o == d:
				continue
			var nose := o.ls + o.length * 0.5
			if o.ls - o.length * 0.5 > s1:
				if k == lane and o.ls - o.length * 0.5 < s1 + 4.0 and o.v < 3.0:
					return false
			elif nose > s0 - _pull_room(o, brake):
				return false
	# Those still on the streets before this one.
	for o in _active:
		if o.next_edge == e and not o.in_conn and not o.parked and o.edge != e \
				and graph.e_s1[o.edge] - o.s + o.conn_len + s0 - graph.e_s0[e] - o.length * 0.5 < _pull_room(o, brake):
			return false
	var p := graph.point_at(e, s1, graph.lane_offset(e, lane))
	return lane_free(e, lane, s0, s1, 0.0) and not (trams != null and _tram_at_spawn(p, graph.height(e, s1)))


static func _pull_room(o: Driver, brake: float) -> float:
	if o.race_accel > 0.0 or o.lights:
		return 90.0
	return o.v * o.v / (2.0 * brake) + 5.0


## Any drawn car but `d` whose body meets a box of `size` standing at `at`, heading `yaw`.
func body_in(d: Driver, at: Vector3, yaw: float, size: Vector3) -> bool:
	var fwd := Vector2(-sin(yaw), -cos(yaw))
	for o in _active:
		var at_o := o.pos + o.hit_shift
		var rel := Vector2(at_o.x - at.x, at_o.z - at.z)
		if o == d or o.ghost or rel.length_squared() > 100.0 or absf(at_o.y - at.y) > 2.5:
			continue
		var yaw_o := o.yaw + o.hit_yaw
		if _sat(fwd, size.z, size.x, Vector2(-sin(yaw_o), -cos(yaw_o)), o.length, o.size.x, rel, 0.0):
			return true
	return false


## Loop 3g-1: a police car's light bar on or off (SIREN in actor.gdshader; traffic gives way).
func set_lights(d: Driver, on: bool) -> void:
	d.lights = on
	if on and not d in _sirens:
		_sirens.append(d)
	elif not on:
		_sirens.erase(d)
		# Its way between the cars ends with the siren: back to its lane, past whoever is beside it.
		d.way_back = d.way_back or d.way_t > 0.0
		d.way_t = 0.0
		d.swerve = 0.0
		d.turn_v = 0.0


## Loop 3g-1: the police cars out now (patrols, traps, chasers).
func police() -> Array[Driver]:
	var out: Array[Driver] = []
	for d in _active:
		if d.kind == Kind.POLICE:
			out.append(d)
	return out


## The cars ahead of a police car with its lights on make way: slower, over to the side
## (siren_way.gd; police.md 4). One siren asks every few ticks: what it asked holds YIELD_TIME s.
func _give_way_to_sirens() -> void:
	for i in _sirens.size():
		var p := _sirens[i]
		if (_tick + i) % SirenWay.PERIOD == 0 and p.active and not p.parked and p.reg >= 0:
			if siren_way:
				SirenWay.ask(self, p)
			else:
				SirenWay.ask_lane(self, p)


## A town vehicle that gives way to a siren: every kind of the band and the bikes, not the police
## (A07, 20 Dec: BIKE comes after POLICE, so `kind < POLICE` left the bikes out), nor the car it chases.
static func gives_way(o: Driver) -> bool:
	return (o.kind < Kind.POLICE or o.kind == Kind.BIKE) and not o.flees and o.dress < DRESS_LIMO


## Loop 3g-1: moves to lane `k` of its road if it is free alongside (giving way).
func _change_lane_to(d: Driver, k: int, reason := LaneMove.MoveReason.SIREN) -> void:
	if steady_buses and d.kind == Kind.BUS and not d.lights:
		return
	var e := d.edge
	if k == d.lane or d.in_conn or _line_busy(d):
		return
	if Manners.LaneMoves.uses_lane_reservation(self, d):
		_lane_moves.request(self, d, reason, k, 0.0)
		return
	if graph.e_s1[e] - d.s < 18.0 or not Manners.known_kind(d.kind) or d.move_state != Manners.Move.FOLLOW:
		return
	for o in _lane_cars[graph.e_lane0[e] + k]:
		if o != d and absf(o.ls - d.ls) < (o.length + d.length) * 0.5 + 3.0:
			return
	var target := graph.lane_offset(e, k)
	if lateral_occupancy_clear(d, k, target, absf(d.off - target) / TOWN_LANE_SPEED):
		d.off_target = target
		_commit_lane(d, k, reason == Manners.MoveReason.SIREN)


## Loop 3g-1: gap to the first stop line ahead showing red or amber, whatever the driver runs.
func _red_gap(d: Driver) -> float:
	var stops := graph.e_stops[d.edge]
	var front := d.s + d.length * 0.5
	for k in range(0, stops.size(), 3):
		if stops[k] < front - 0.2:
			continue
		if graph.light(int(stops[k + 1]), int(stops[k + 2])) == LaneGraph.GREEN:
			return INF
		return stops[k] - front
	return INF


# --- driving ------------------------------------------------------------------------

## Lanes keep cars apart along a lane, but junction curves from different
## approaches cross each other. Cars in a junction box (or about to enter one)
## check each other: a car straight ahead in our path is a leader. When two cars
## are each in the other's path, the one already further in goes first, so they
## never wait for each other.
func _junction_conflicts() -> void:
	junction_cars.clear()
	for d in _active:
		d.cross_gap = INF
		d.cross_lead = null
		d.cross_traffic = 0
		d.tram_gap = INF
		# (Also just out of a junction curve: its first metres still lie in the junction box.)
		if not d.ghost and not d.parked and (d.in_conn or graph.e_s1[d.edge] - d.s < 14.0
				or d.s - graph.e_s0[d.edge] < PATH_EXIT):
			junction_cars.append(d)
		elif d.lorry and (graph.e_s1[d.edge] - d.s < 20.0 or d.s - graph.e_s0[d.edge] < PATH_EXIT + d.length * 0.5):
			junction_cars.append(d)  # its nose is there already, or its trailer still
	if trams != null:
		_give_way_to_trams()
	var n := junction_cars.size()
	_jc_at.resize(n)
	for a in n:
		_jc_at[a] = Vector2(junction_cars[a].pos.x, junction_cars[a].pos.z)
	for a in n:
		var at := _jc_at[a]
		var p: Driver = null
		var pf := Vector2.ZERO
		for b in range(a + 1, n):
			var rel := _jc_at[b] - at
			if rel.length_squared() > 196.0 and (lorries.out == 0 or rel.length_squared() > 484.0 \
					or not (junction_cars[a].lorry or junction_cars[b].lorry)):
				continue
			if p == null:
				p = junction_cars[a]
				pf = Vector2(-sin(p.yaw), -cos(p.yaw))
			var q := junction_cars[b]
			# Followers in one lane keep their gap by the lane; two curves merging into one lane
			# (two turn lanes into one) are both registered there, side by side: checked here.
			if q.reg == p.reg and not (p.in_conn and q.in_conn and p.lane != q.lane) or (p.craft and q.craft):
				continue
			var qf := Vector2(-sin(q.yaw), -cos(q.yaw))
			# The traffic loop (2026-10-30): the other car's body and where it goes in the next
			# PATH_LOOK s, not just its centre, against our corridor (cars crossing at an angle
			# were seen too late, both drove into the box and one went through the other).
			var p_gap := _path_gap(p, pf, q, qf, rel)
			var q_gap := _path_gap(q, qf, p, pf, -rel)
			var p_sees := p_gap < INF
			var q_sees := q_gap < INF
			if p_sees and q_sees:
				# A held car cannot yield. Otherwise the one deeper into the junction goes.
				if (p.held and not q.held) or (p.held == q.held and p.in_conn \
						and (not q.in_conn or p.cu / p.conn_len > q.cu / q.conn_len)):
					p_sees = false
				else:
					q_sees = false
			if p_sees:
				if p_gap < p.cross_gap:
					p.cross_gap = p_gap
					p.cross_traffic = q.get_instance_id()
					p.cross_lead = q if not racing_mode(p) and Recovery.bypass_protected(self, q) else null
					p.cross_v = maxf(0.0, qf.dot(pf) * q.v)
			elif q_sees:
				if q_gap < q.cross_gap:
					q.cross_gap = q_gap
					q.cross_traffic = p.get_instance_id()
					q.cross_lead = p if not racing_mode(q) and Recovery.bypass_protected(self, p) else null
					q.cross_v = maxf(0.0, pf.dot(qf) * p.v)


## The traffic loop: the gap (m) from p's front to the nearest part of q that is in p's way: q's
## body from its tail to its nose and on PATH_LOOK s of its own way, in discs of q's half width,
## against p's corridor (both half widths and PATH_MARGIN), from beside p's front half to
## PATH_AHEAD m ahead; INF if none is.
func _path_gap(p: Driver, pf: Vector2, q: Driver, qf: Vector2, rel: Vector2) -> float:
	var reach := p.size.x * 0.5 + q.size.x * 0.5 + PATH_MARGIN
	var k := -q.length * 0.5
	var last := q.length * 0.5 + q.v * PATH_LOOK
	# The endpoint projections bound every sample on this straight sweep. Allow
	# room for vector rounding, then keep the existing metre samples in range.
	var tail := rel + qf * k
	var nose := rel + qf * last
	var tail_side := tail.cross(pf)
	var nose_side := nose.cross(pf)
	if minf(tail_side, nose_side) > reach + 0.0001 or maxf(tail_side, nose_side) < -reach - 0.0001:
		return INF
	var tail_along := tail.dot(pf)
	var nose_along := nose.dot(pf)
	var front := p.length * 0.5
	if maxf(tail_along, nose_along) < -0.0001 or minf(tail_along, nose_along) > front + PATH_AHEAD + 0.0001:
		return INF
	var entry := 0.0
	if tail_along < -0.0001 and nose_along > tail_along:
		entry = (-0.0001 - tail_along) / (nose_along - tail_along)
	elif tail_along > front + PATH_AHEAD + 0.0001 and nose_along < tail_along:
		entry = (tail_along - front - PATH_AHEAD - 0.0001) / (tail_along - nose_along)
	if tail_side < -reach - 0.0001 and nose_side > tail_side:
		entry = maxf(entry, (-reach - 0.0001 - tail_side) / (nose_side - tail_side))
	elif tail_side > reach + 0.0001 and nose_side < tail_side:
		entry = maxf(entry, (tail_side - reach - 0.0001) / (tail_side - nose_side))
	var first := k + entry * (last - k)
	while k + 1.0 < first:
		k += 1.0
	var along_increases := qf.dot(pf) > 0.01
	var best := INF
	while true:
		var c := rel + qf * minf(k, last)
		var along := c.dot(pf) - front
		if along > -front and along < PATH_AHEAD and absf(c.cross(pf)) < reach:
			best = minf(best, along - q.size.x * 0.5)
			# Later full-metre samples are farther ahead. Keep testing when
			# the shortened final step could be within vector rounding.
			if along_increases and last - k > 1.0:
				return best
		if k >= last:
			break
		k += 1.0
	return best


## Testing aid: every pair of drawn traffic cars (not ghosts, not parked) whose boxes overlap
## by more than 0.15 m this frame (2D separating axes on their footprints).
func _count_overlaps() -> void:
	_ov_frames += 1
	var n := _active.size()
	for a in n:
		var p := _active[a]
		if p.ghost or p.parked or p.clip < 1.0:
			continue
		for b in range(a + 1, n):
			var q := _active[b]
			if q.ghost or q.parked or q.clip < 1.0:
				continue
			var rel := Vector2(q.pos.x - p.pos.x, q.pos.z - p.pos.z)
			var reach := (p.length + q.length) * 0.5 + 1.0
			if rel.length_squared() > reach * reach or absf(q.pos.y - p.pos.y) > 2.0:
				continue
			if _boxes_overlap(p, q, rel):
				_ov_pairs += 1
				if p.in_conn or q.in_conn:
					_ov_in_junction += 1
				var key := Vector2i(roundi(p.pos.x / 10.0) * 10, roundi(p.pos.z / 10.0) * 10)
				_ov_spots[key] = int(_ov_spots.get(key, 0)) + 1
	if trams == null:
		return
	for tram in trams.trams:
		if tram.v < 0.3:
			_ov_tram_still += 1
		var nose := Vector2(tram.pos.x, tram.pos.z)
		var reach := Trams.length_of(tram) + 8.0
		for d in _active:
			var body := Vector2(d.pos.x, d.pos.z)
			if body.distance_squared_to(nose) > reach * reach or d.ghost or d.parked or d.clip < 1.0:
				continue
			trams.crossing_footprint(tram)
			for k in tram.n_cars:
				var at := tram.crossing_at[k]
				var half := tram.crossing_half[k]
				if half <= 0.0 or absf(d.pos.y - at.y) > BODY_LEVEL_GAP:
					continue
				var axis := tram.crossing_axis[k]
				var rel := body - Vector2(at.x, at.z)
				if rel.length_squared() > 64.0:
					continue
				if _sat(axis, half * 2.0, Trams.HALF_WIDTH * 2.0, Vector2(-sin(d.yaw), -cos(d.yaw)), d.length, d.size.x, rel):
					_ov_tram += 1
					if tram.v > 0.3:
						_ov_tram_moving += 1
					var spot := Vector2i(roundi(d.pos.x / 10.0) * 10, roundi(d.pos.z / 10.0) * 10)
					_ov_tram_spots[spot] = int(_ov_tram_spots.get(spot, 0)) + 1


## Two boxes (forward axis, length, width) overlap beyond the margin, the second at rel.
static func _sat(pf: Vector2, pl: float, pw: float, qf: Vector2, ql: float, qw: float, rel: Vector2, margin := 0.15) -> bool:
	var pr := Vector2(-pf.y, pf.x)
	var qr := Vector2(-qf.y, qf.x)
	var axes_x := Vector4(pf.x, pr.x, qf.x, qr.x)
	var axes_y := Vector4(pf.y, pr.y, qf.y, qr.y)
	for i in 4:
		var ax := Vector2(axes_x[i], axes_y[i])
		var rp := absf(pf.dot(ax)) * pl * 0.5 + absf(pr.dot(ax)) * pw * 0.5
		var rq := absf(qf.dot(ax)) * ql * 0.5 + absf(qr.dot(ax)) * qw * 0.5
		if absf(rel.dot(ax)) > rp + rq - margin:
			return false
	return true


static func _boxes_overlap(p: Driver, q: Driver, rel: Vector2) -> bool:
	var axes := [Vector2(-sin(p.yaw), -cos(p.yaw)), Vector2(cos(p.yaw), -sin(p.yaw)),
			Vector2(-sin(q.yaw), -cos(q.yaw)), Vector2(cos(q.yaw), -sin(q.yaw))]
	var pf: Vector2 = axes[0]
	var pr: Vector2 = axes[1]
	var qf: Vector2 = axes[2]
	var qr: Vector2 = axes[3]
	for ax: Vector2 in axes:
		var rp := absf(pf.dot(ax)) * p.length * 0.5 + absf(pr.dot(ax)) * p.size.x * 0.5
		var rq := absf(qf.dot(ax)) * q.length * 0.5 + absf(qr.dot(ax)) * q.size.x * 0.5
		if absf(rel.dot(ax)) > rp + rq - 0.15:
			return false
	return true


func _exit_tree() -> void:
	_near_cars.bind_parking(null)
	if _hit_probe.is_valid():
		PhysicsServer3D.free_rid(_hit_probe)
		_hit_probe = RID()
	if not count_overlaps:
		return
	var worst := Vector2i.ZERO
	var most := 0
	for k: Vector2i in _ov_spots:
		if int(_ov_spots[k]) > most:
			most = int(_ov_spots[k])
			worst = k
	print("traffic overlaps: %d car-pair frames in %d frames (%d with a car on a junction curve), %d spots; worst %d frames at %d, %d; %d knots given up" % [
			_ov_pairs, _ov_frames, _ov_in_junction, _ov_spots.size(), most, worst.x, worst.y, _ov_knots])
	worst = Vector2i.ZERO
	most = 0
	for k: Vector2i in _ov_tram_spots:
		if int(_ov_tram_spots[k]) > most:
			most = int(_ov_tram_spots[k])
			worst = k
	print("traffic tram overlaps: %d tram-car frames (%d with the tram moving), %d spots; worst %d frames at %d, %d; trams standing %d tram frames" % [
			_ov_tram, _ov_tram_moving, _ov_tram_spots.size(), most, worst.x, worst.y, _ov_tram_still])
	if OS.is_stdout_verbose():
		for k: Vector2i in _ov_tram_spots:
			print("  tram overlap spot %d, %d: %d" % [k.x, k.y, int(_ov_tram_spots[k])])


func _enter_edge(d: Driver, e: int, lane: int, s: float, replacing := false, keep_move := false) -> void:
	RaceCommit.entered(self, d, e, s, replacing)
	if not keep_move and lane >= 0:
		var usable := graph.open_lane(e, lane, s - d.length * 0.5, graph.e_s1[e], Manners.LaneMoves.vehicle_class(d))
		if usable >= 0:
			lane = usable
	if not keep_move and (d.move_request >= 0 or d.move_reservation >= 0 or d.near_occupant >= 0):
		_lane_moves.detach(d)
	if not keep_move and d.ovt_leader_id != 0:
		Manners.LaneMoves.continue_overtake(graph, d, e, lane)
	d.slow_leader_generation = -1
	if d.obstruction_reason != Manners.Obstruction.NONE:
		Manners.clear_obstruction(d)
	var boundary_back := d.edge_wait >= 0.0 and (d.back == BACK_CURVE or d.back == BACK_UTURN)
	_committed_cuts.erase(d)
	d.cut_wait = 0.0
	d.cut_reversing = false
	d.cut_checked = Vector3i(-1, -1, -1)
	d.cut_checked_line = null
	if d.edge != e:
		d.cut_road_edge = -1
	# Its racing line goes on along the street it enters, or is dropped here (while its place is
	# still the end of the curve it came by).
	_line_settle(d)
	# Step 6a: onto the street of a wrong turn (the one chosen at `wrong_edge`'s end, not a way
	# back onto its own street): the satnav's moment.
	var took_wrong := d.wrong_edge >= 0 and d.wrong_edge == d.edge and e != d.edge and d.race_rng != null
	var doubt := false
	var on_line := d.line != null and d.conn_end < 0.0 and d.line_q + 1 < d.line.edges.size() \
			and d.line.edges[d.line_q + 1] == e and d.line.lanes[d.line_q + 1] == lane
	if not on_line:
		_line_drop(d)
	d.prev_edge = d.edge
	d.prev_lane = d.lane
	d.edge_wait = -1.0
	d.edge_failed = false
	d.back = BACK_NONE
	d.back_v = 0.0
	d.back_wait = 0.0
	d.conn_end = -1.0
	d.edge = e
	d.lane = lane
	d.s = s
	d.seg = graph.e_first[e]
	d.in_conn = false
	d.aside = 0.0
	if not keep_move:
		d.off = graph.lane_offset(e, lane)
		d.off_target = d.off
	if on_line:
		# (Beside its line it stays where it was, and comes back to its lane as on any street.)
		d.line_q += 1
		d.off += d.line_dyn
	_register(d, graph.e_lane0[e] + lane)
	d.ls = s
	d.on_cut = false
	d.hop_go = false
	d.cut_edge = -1
	d.block_t = 0.0
	# A new street: no way on chosen for it yet, and the wrong turn it took is behind it. (Kept, a
	# rival whose wrong turn led it round the block came onto the same street again and took its
	# stale way on, the street itself: it drove that one street round and round to the time limit.)
	d.plan_edge = -1
	d.wrong_edge = -1
	d.way_rolled = replacing
	if not d.way.is_empty():
		if on_line:
			# The way on it decided for this street when it was still ahead: held (Plan.choose's
			# `held`), and a wrong turn rolled then is taken.
			d.next_edge = d.way[0]
			d.on_cut = d.way_cut[0] == 1
			d.plan_edge = e
			d.way_rolled = true
			if d.way_wrong[0] == 1:
				d.wrong_edge = e
				d.wrong_turns += 1
			elif d.way_wrong[0] == 2:
				d.wrong_turns += 1
				doubt = true
			d.way.remove_at(0)
			d.way_cut.remove_at(0)
			d.way_wrong.remove_at(0)
		else:
			_way_clear(d)
	if not replacing and d.race_top > 0.0 and not d.route.is_empty() and d.crazy == 0 and not d.chase and not d.ghost and _away(d):
		# A racer out of the town's cars owes this street's expected delay (AWAY_* above).
		d.away_debt += race_delay(graph, e, minf(d.race_top, RACE_CLASS_TOP[graph.e_class[e]]) * d.race_share, race_density())
	if d.snow_slip:
		# A snow fishtail: only while it still snows (none once a race stages) and seen, near.
		d.snow_slip = false
		if snow <= 0.0 or Vector2(player_pos.x - d.pos.x, player_pos.z - d.pos.z).length() >= MISTAKE_NEAR \
				or not on_screen(d.pos, d.size.y):
			d.mistake_side = 0.0
	if d.mistake_side != 0.0:
		# Human rivals: in too fast, out wide: it slides off its line and lifts off a moment.
		d.daze = MISTAKE_DAZE
		d.slide = MISTAKE_SLIDE * d.mistake_side
		d.mistake_side = 0.0
		d.mistakes += 1
	if took_wrong:
		d.daze = maxf(d.daze, WRONG_DAZE)
		d.wrong_t = WRONG_SHOW
	_choose_next(d)
	if keep_move:
		d.move_next_edge = d.next_edge
	if boundary_back and d.next_edge < 0 and not d.route.is_empty() and remaining(d) == INF:
		# The junction behind the barrier can be a dead end too. Continue backing from it.
		d.edge_wait = EDGE_TURN_WAIT
		d.edge_land_at = EDGE_TURN_WAIT
		d.edge_turn_at = EDGE_TURN_WAIT
	if doubt or d.doubt:
		# The satnav's doubt (F's playtest of 2026-11-22): brakes, hazards on, then on its way.
		d.doubt = false
		d.daze = maxf(d.daze, WRONG_DOUBT)
		d.wrong_t = WRONG_SHOW


func _register(d: Driver, lane_id: int) -> void:
	if d.ghost:
		return
	if d.reg >= 0:
		_lane_cars[d.reg].erase(d)
	d.reg = lane_id
	_lane_cars[lane_id].append(d)


## Picks the edge after this one (`_choose_way`), and brings a racer's line up to date with it.
## A car of the town's own traffic (snow slows it and it may slide): not a racer, a chaser, a
## crazy driver, the autopilot, a bus, police or a car with its own top speed.
func _town_car(d: Driver, racer: bool) -> bool:
	return not racer and d.crazy == 0 and not d.chase and not d.ghost and d.v_cap <= 0.0 \
			and d.kind != Kind.BUS and d.kind != Kind.POLICE and d.route.is_empty()


func _choose_next(d: Driver, road_only := false) -> void:
	if RaceCommit.keep(self, d, road_only):
		return
	_choose_way(d, road_only)
	RaceCommit.observe_choice(self, d)
	_line_sync(d)


## Picks the edge after this one: by the race route, or at random with a liking
## for bigger roads and going straight; a U-turn only at a dead end.
func _choose_way(d: Driver, road_only := false) -> void:
	var e := d.edge
	road_only = road_only or d.cut_pending or d.cut_road_edge == e
	d.end_from = INF
	if d.plan != null:
		# A racer on a street through its finish's circle, not past it: home where the street
		# enters it. (From there on, not only inside: a street can clip the circle for a metre,
		# less than a fast car, or one out of sight, moves in a step.)
		var end: Vector2 = d.plan.end_of(e)
		if d.s <= end.y:
			d.end_from = end.x
	if graph.e_shut[e] < INF:
		# The edge roadworks: this road is closed at the map's edge; no U-turn past the barriers
		# (the car stops at them, _drive).
		d.next_edge = -1
		d.next_reg = -1
		d.move_merge_possible = false
		return
	var outs := graph.node_out[graph.e_b[e]]
	var rev := graph.e_reverse[e]
	var here := graph.direction(e, graph.e_s1[e])
	var best := -1
	if not road_only and d.plan != null and not d.route.is_empty() \
			and (not (d.chase or d.crazy > 0 or not d.no_cut.is_empty()) or d.plan.step(e, 0)):
		# A racer with a plan: the quickest way on for it (docs/design/race-ai.md 5). It holds the
		# way it chose for this street unless another saves Plan.SWITCH_GAIN s, and a wrong turn
		# once taken is taken. (Step 6b part 2: a police chaser's plan is made anew whenever the
		# player's street moves on and searched a slice a frame. Step 6b part 3: a crazy driver's
		# for each fare the same way.)
		if d.wrong_edge == e and d.next_edge >= 0 and not d.on_cut:
			best = d.next_edge
		else:
			var held := RaceCommit.held(self, d)
			var held_cut := d.on_cut
			best = RaceCommit.planned_choice(d, held, held_cut)
			RaceCommit.note_reversal(d, best, d.plan.chosen_reversal)
			d.plan_edge = e
			if best != held or d.plan.chosen_cut != held_cut:
				_way_clear(d)  # another way on: what it had decided beyond the old one is void
			if best >= 0 and d.plan.chosen_cut and not d.edge_exits.has(best):
				_cut_to(d, e, best)
				return
			d.on_cut = false
			var other: int = d.plan.wrong
			if best >= 0 and d.race_wrong > 0 and (other >= 0 or outs.size() >= 3) and not d.way_rolled and d.route[graph.e_b[e]] > WRONG_FAR:
				# Słoik's satnav: a road that costs him seconds (Plan.WRONG_LEAST to WRONG_MOST; the
				# plan knows the way back from anywhere), or at a crossroads with none, his doubt
				# (WRONG_DOUBT). One roll a street.
				d.way_rolled = true
				if RaceCommit.wrong_roll(self, d, e) < WRONG_SURE:
					d.race_wrong -= 1
					d.wrong_turns += 1
					if other >= 0:
						best = other
						d.wrong_edge = e
						_way_clear(d)
					else:
						d.doubt = true
	if d.edge_exits.has(best):
		best = -1
	if best >= 0:
		pass
	elif RaceCommit.uses_fallback(d):
		best = RaceCommit.metre_choice(self, d, road_only)
		if d.on_cut:
			return
	elif d.plan != null and d.plan.private_distances_pending:
		# The shared metres can lead through a blocked road beyond this junction. Keep the
		# current legal turn, or take the straightest open road if there is no turn to keep.
		var least := INF
		for f in outs:
			if d.edge_exits.has(f) or d.plan.shut.has(f):
				continue
			var turn := -1.0 if f == d.next_edge and not d.on_cut else absf(here.angle_to(graph.direction(f, graph.e_s0[f])))
			if turn < least:
				least = turn
				best = f
		d.on_cut = false
	elif not d.route.is_empty():
		var dist := d.cut_roads if road_only and not d.cut_roads.is_empty() and (d.cut_pending or d.cut_road_edge == e) else d.route
		var best_d := INF
		var second := -1
		var second_d := INF
		for f in outs:
			if d.edge_exits.has(f) or graph.closed.has(f) or (d.plan != null and d.plan.shut.has(f)) or (road_only and graph.e_shut[f] < INF):
				continue
			var cost: float = graph.e_len[f] + dist[graph.e_b[f]] + (60.0 if f == rev else 0.0)
			if cost < best_d:
				second = best
				second_d = best_d
				best_d = cost
				best = f
			elif cost < second_d:
				second = f
				second_d = cost
		if racing_mode(d):
			var from := graph.e_b[e]
			if not road_only and d.cuts.has(from) and best_d < INF:
				var g := best_cut(graph, d.cuts[from], d.route, best_d, d.no_cut, from)
				if g >= 0 and not d.edge_exits.has(g) and (d.plan == null or not d.plan.shut.has(g)):
					_cut_to(d, e, g)
					return
			d.on_cut = false
			if not road_only and d.race_wrong > 0 and second >= 0 and second != rev and second_d < INF and d.route[graph.e_b[e]] > WRONG_FAR \
					and _race_roll(d) < WRONG_CHANCE:
				# Słoik's satnav: the second-best way (the route's distances bring him back).
				best = second
				d.race_wrong -= 1
				d.wrong_turns += 1
		if best < 0 and (road_only or d.goal != Vector2.INF):
			# Loop 3g-1: beyond the route's reach (distances_to's max_cost): the way whose end
			# lies nearest the goal; back the way it came only at a dead end.
			var goal := d.goal if d.goal != Vector2.INF else graph.node_pos[d.finish]
			for f in outs:
				if d.edge_exits.has(f) or graph.closed.has(f) or (d.plan != null and d.plan.shut.has(f)) or (road_only and graph.e_shut[f] < INF):
					continue
				var cost: float = graph.node_pos[graph.e_b[f]].distance_to(goal) + (1000.0 if f == rev else 0.0)
				if cost < best_d:
					best_d = cost
					best = f
	else:
		var total := 0.0
		var weights := PackedFloat32Array()
		for f in outs:
			var w := 0.0
			if f != rev and not d.edge_exits.has(f) and not graph.closed.has(f) and not graph.e_stub[f] and not (d.core_only and graph.node_scc[graph.e_b[f]] == 0):
				w = [3.0, 2.0, 1.0, 0.35][graph.e_class[f]]
				# PT-63: a wandering town car keeps off the access lanes unless nothing else is open.
				if graph.e_access[f]:
					w *= 0.001
				# The edge roadworks: a road closed at the map's edge only when nothing else is open.
				if graph.e_shut[f] < INF:
					w *= 0.02
				if d.lorry:
					w *= lorries.liking(e, f)
				elif d.kind == Kind.BUS and graph.e_class[f] >= 2:
					w *= 0.05
				if absf(here.angle_to(graph.direction(f, graph.e_s0[f]))) < 0.5:
					w *= 1.6
				# RT-2: a lane's turn:lanes arrows (lane_graph.gd lane_allows): a car in a left-turn
				# lane turns left, unless nothing else is open.
				if not graph.lane_allows(e, d.lane, f):
					w *= LANE_ARROW_OFF
			weights.append(w)
			total += w
		if total > 0.0:
			var r := _rng.randf() * total
			for k in outs.size():
				r -= weights[k]
				if r <= 0.0 and weights[k] > 0.0:
					best = outs[k]
					break
		elif rev >= 0 and not d.edge_exits.has(rev) and not graph.closed.has(rev):
			best = rev
	_bind_next_lane(d, best)
	if best < 0:
		return
	var turn := absf(here.angle_to(graph.direction(best, graph.e_s0[best])))
	var hairpin := best != rev and turn > RACE_HAIRPIN and d.race_accel > 0.0 \
			and not d.route.is_empty() and (not (d.chase or d.crazy > 0) or d.plan != null)
	if not hairpin and d.race_accel > 0.0 and best != rev and not d.route.is_empty() and d.crazy == 0:
		if d.race_mistake > 0.0 and turn > 0.6 \
				and (d.race_rng != null or Vector2(player_pos.x - d.pos.x, player_pos.z - d.pos.z).length() < MISTAKE_NEAR) \
				and RaceCommit.corner_mistake(self, d):
			# Human rivals: too fast into this one; out wide on the far side (_enter_edge).
			d.v_turn *= MISTAKE_FAST
			d.mistake_side = _outside(e, best)
	if d.crazy > 0 and best != rev and not hairpin:
		if d.race_mistake > 0.0 and turn > 0.6 and Vector2(player_pos.x - d.pos.x, player_pos.z - d.pos.z).length() < MISTAKE_NEAR \
				and _crazy_rng.randf() < d.race_mistake:
			d.v_turn *= MISTAKE_FAST
			d.mistake_side = _outside(e, best)
	if snow > 0.0 and best != rev and turn > 0.6 and d.mistake_side == 0.0 and _town_car(d, racing_mode(d)) \
			and _snow_rng.randf() < SNOW_SLIP * snow:
		d.mistake_side = _outside(e, best)
		d.snow_slip = true
	# Scripted routes may risk a red. Buses and the street's own wedding cars keep to the lights.
	d.run_red = not d.route.is_empty() and (d.kind != Kind.BUS or d.lights) and (d.dress != DRESS_WEDDING or d.slips_lights) \
			and (d.race_top > 0.0 or _rng.randf() < 0.6)
	if d.crazy > 0:
		d.run_red = _crazy_rng.randf() < CRAZY_RED[d.crazy]


## Rebuild the lane and connector for an already chosen road. A lateral move uses
## this without rolling the route, corner errors or red-light permission again.
func _bind_next_lane(d: Driver, best: int) -> void:
	d.move_merge_possible = best >= 0 and not d.on_cut and graph.e_lanes[best] < graph.e_lanes[d.edge]
	if best < 0:
		d.next_edge = -1
		d.next_reg = -1
		return
	var e := d.edge
	var rev := graph.e_reverse[e]
	if d.on_cut:
		_bind_cut_lane(d, e, best)
		return
	d.next_edge = best
	# (A racer on a line goes straight on into the lane ahead of its own: race_line.gd `lane_on`.)
	d.next_lane = _line.lane_on(e, d.lane, best) if lined(d) else graph.next_lane(e, d.lane, best)
	d.conn = graph.connector(e, d.lane, best, d.next_lane)
	d.conn_len = LaneGraph.bezier_length(d.conn)
	d.conn_y0 = graph.height(e, graph.e_s1[e])
	d.conn_y1 = graph.height(best, graph.e_s0[best])
	var turn := absf(graph.direction(e, graph.e_s1[e]).angle_to(graph.direction(best, graph.e_s0[best])))
	d.v_turn = UTURN_SPEED if best == rev else lerpf(16.0, 5.5, clampf(turn / 1.6, 0.0, 1.0))
	if d.lorry:
		d.v_turn *= Lorries.TURN_PACE
	d.conn_pace = 1.0
	var arc := d.conn_len
	var hairpin := false
	if d.race_accel > 0.0 and not d.route.is_empty() and (not (d.chase or d.crazy > 0) or d.plan != null):
		# A racer drives a tight curve as the arc a car can turn (RACE_TURN_RADIUS), and a hairpin
		# as a U-turn; so does a police chaser on the racers' driver (step 6b part 2: one with a
		# plan). One without a plan (the search, the escort) takes the curve as it is; so does a
		# crazy driver without a plan (step 6b part 3: one with a plan, on its fare, drives the arc).
		arc = race_turn_length(d.conn_len, turn)
		d.conn_pace = d.conn_len / arc
		hairpin = best != rev and turn > RACE_HAIRPIN
	if hairpin:
		d.v_turn = UTURN_SPEED
	elif d.race_accel > 0.0 and best != rev and not d.route.is_empty() and d.crazy == 0:
		# Effort works on grip too: behind, it takes the corners harder (F: "catch up by driving
		# better, not by a speed boost").
		d.v_turn = race_turn_speed(arc, turn, d.race_lat * clampf(d.race_corner, GRIP_EFFORT_LEAST, GRIP_EFFORT_MOST))
	if d.crazy > 0 and best != rev and not hairpin:
		# Crazy drivers: racer corners, and the Pasatini now and then too fast into one (seen). (The
		# curve as it is without a plan, `arc` is its length; with one, the arc a car can turn.)
		d.v_turn = race_turn_speed(arc, turn, d.race_lat)
	d.next_reg = graph.e_lane0[best] + d.next_lane


## Racer mode: the speed (m/s) a racer takes a junction curve of `length` m turning `turn` rad at
## `lat` m/s² sideways (the curve's radius ~ length / turn).
static func race_turn_speed(length: float, turn: float, lat: float) -> float:
	var r := length / maxf(turn, 0.05)
	return clampf(sqrt(lat * r), RACE_TURN_MIN, 40.0)


## Racer mode: the metres a racer drives through a junction curve of `length` m turning `turn` rad:
## the curve's own, or the arc of RACE_TURN_RADIUS where the curve is tighter than a car turns.
static func race_turn_length(length: float, turn: float) -> float:
	return maxf(length, RACE_TURN_RADIUS * turn)


## Human rivals: takes the shortcut from the junction ahead (the end of edge e) that joins edge g
## (chosen by its plan, or by `best_cut` on the metres). Sets up the curve like _choose_next.
func _cut_to(d: Driver, e: int, g: int) -> void:
	_bind_cut_lane(d, e, g)
	d.run_red = true
	d.on_cut = true
	if d.cut_edge != e:
		d.cut_edge = e
		d.cuts_taken += 1
		if RaceCuts.is_link(d.conn):
			d.links_taken += 1


## The shortcut selected by the racer can also be rebound without a new route decision.
func _bind_cut_lane(d: Driver, e: int, g: int) -> void:
	d.next_edge = g
	d.next_lane = mini(d.lane, graph.e_lanes[g] - 1)
	d.conn = cut_curve(e, d.lane, g)
	d.conn_len = LaneGraph.bezier_length(d.conn)
	d.conn_pace = 1.0
	d.conn_y0 = graph.height(e, graph.e_s1[e])
	d.conn_y1 = graph.height(g, graph.e_s0[g])
	if RaceCuts.is_link(d.conn):
		# A race link (racer AI step 5): at its tightest bend's speed.
		d.v_turn = RaceCuts.bend_speed(d.conn, d.race_lat, RaceCuts.LINK_TOP)
		if RaceCuts.hop(graph.e_b[e], graph.e_a[g]) >= 0:
			# Each cubic lies within its control points, including the bends between knots.
			d.hop_bounds = Rect2(d.conn[0], Vector2.ZERO)
			for q in d.conn:
				d.hop_bounds = d.hop_bounds.expand(q)
	else:
		var chord := (d.conn[3] - d.conn[0]).normalized()
		var turn := maxf(absf(graph.direction(e, graph.e_s1[e]).angle_to(chord)), absf(chord.angle_to(graph.direction(g, graph.e_s0[g]))))
		d.v_turn = minf(CUT_TOP, race_turn_speed(d.conn_len, turn * 2.0, d.race_lat))
	d.next_reg = graph.e_lane0[g] + d.next_lane


## Step 5b: racer d, with a wrong-way hop ahead (`on_cut`, a link that drives against a one-way
## street), looks down it once it is HOP_DECIDE m from where it could still stop: empty, it takes
## it and the street is held for it (`hop_go`); not empty, the hop is refused for the race and it
## chooses its way on again. True for a racer with no plan (no other way on to choose) while the
## street is not empty: it waits at the stop line.
func _hop_look(d: Driver) -> bool:
	var e := d.edge
	var hop := RaceCuts.hop(graph.e_b[e], graph.e_a[d.next_edge])
	if hop < 0:
		return false
	if d.ghost:
		d.hop_go = true  # (the bench's ghost drives alone: nothing to look for, nothing held)
		d.hops_taken += 1
		return false
	var brake := d.race_brake if d.race_brake > 0.0 else RACE_DECEL * 0.7
	if graph.e_s1[e] - d.s > d.v * d.v / (2.0 * brake) + HOP_DECIDE:
		return false
	if _hop_clear(d, hop):
		d.hop_go = true
		d.hops_taken += 1
		_hop_held[hop] = d
		return false
	if d.plan == null or RaceCommit.wait_for_hop(self, d, hop):
		return true
	d.hops_refused += 1
	d.plan.refuse(e, d.next_edge)
	# (It was counted as a shortcut when it was chosen, `_cut_to`.)
	d.cuts_taken -= 1
	d.links_taken -= 1
	d.cut_edge = -1
	hop_refused.emit(d)
	_choose_next(d)
	return false


## Release an abandoned hop before later drivers look at the street this frame.
func _release_hop(d: Driver) -> void:
	if not d.hop_go:
		return
	var hop := RaceCuts.hop(graph.e_b[d.edge], graph.e_a[d.next_edge])
	if _hop_held.get(hop) == d:
		_hop_held.erase(hop)
	d.hop_go = false


## Step 5b: whether one-way street `hop` is empty for racer d to drive the wrong way (HOP_* above).
func _hop_clear(d: Driver, hop: int) -> bool:
	if _hop_held.has(hop) and _hop_held[hop] != d:
		return false
	for k in graph.e_lanes[hop]:
		# (Its lanes' lists hold the cars on it and those on a junction's curve into it.)
		if not _lane_cars[graph.e_lane0[hop] + k].is_empty():
			return false
	for o in _active:
		if o == d or o.ghost:
			continue
		if o.parked:
			if o.edge == hop:
				return false
		elif o.next_edge == hop and not o.in_conn \
				and graph.e_s1[o.edge] - o.s - o.length * 0.5 < o.v * o.v / (2.0 * DECEL) + HOP_STOP:
			return false
	return not _player_in_hop(d)


## Tests the player's footprint at both ends and along the full chained hop, on its level.
func _player_in_hop(d: Driver) -> bool:
	if not player_on_road or d.ghost:
		return false
	var pp := Vector2(player_pos.x, player_pos.z)
	var half := Vector2(d.length, d.size.x) * 0.5
	if not d.hop_bounds.grow(half.length() + 2.4).has_point(pp):
		return false
	if player_pos.y < minf(d.conn_y0, d.conn_y1) - BODY_LEVEL_GAP or player_pos.y > maxf(d.conn_y0, d.conn_y1) + BODY_LEVEL_GAP:
		return false
	var count := ceili(d.conn_len / HOP_SAMPLE)
	var q := d.conn[0]
	var fwd := Vector2.ZERO
	for k in count + 1:
		var next := LaneGraph.bezier(d.conn, float(k + 1) / count) if k < count else q
		if k < count:
			fwd = (next - q).normalized()
		if absf(player_pos.y - lerpf(d.conn_y0, d.conn_y1, float(k) / count)) <= BODY_LEVEL_GAP:
			var rel := pp - q
			var dx := maxf(absf(rel.dot(fwd)) - half.x, 0.0)
			var dy := maxf(absf(rel.cross(fwd)) - half.y, 0.0)
			if dx * dx + dy * dy < 2.4 * 2.4:
				return true
		q = next
	return false


func _reset_cut_refusals(d: Driver) -> void:
	d.no_cut.clear()
	d.cut_refused = Callable()
	d.cuts_refused = 0
	d.cut_pending = false
	d.cut_roads = PackedFloat32Array()
	d.cut_road_edge = -1


## One shared queue for all race owners, even when several packs refuse on the same frame.
func queue_cut_refresh(work: Callable) -> void:
	if not _cut_refresh.has(work):
		_cut_refresh.append(work)


## Stagger approach looks; a new trajectory and the actual entry both require a fresh look.
func _cut_look(d: Driver, commit := false) -> bool:
	var slot := floori(graph.clock * CUT_LOOK_HZ + d.cut_check_phase)
	var trajectory := Vector3i(d.edge, d.lane, d.next_edge)
	if not commit and slot == d.cut_check_slot and trajectory == d.cut_checked and d.line == d.cut_checked_line:
		return true
	d.cut_check_slot = slot
	d.cut_checked = trajectory
	d.cut_checked_line = d.line
	var cut := Vector2i(graph.e_b[d.edge], graph.e_a[d.next_edge])
	if _cut_clear(d, cut, commit) and (d.recovery == null or not d.recovery.short_waits \
			or not Recovery.blocked_cut(self, d)):
		return true
	_refuse_cut(d)
	_release_hop(d)
	d.on_cut = false
	_way_clear(d)
	_choose_next(d, true)
	return false


func _refuse_cut(d: Driver) -> void:
	RaceCommit.invalidate(d)
	var cut := Vector2i(graph.e_b[d.edge], graph.e_a[d.next_edge])
	d.no_cut[cut] = true
	d.cut_road_edge = d.edge
	d.cuts_refused += 1
	if d.cut_edge == d.edge:
		d.cuts_taken -= 1
		if RaceCuts.is_link(d.conn):
			d.links_taken -= 1
			d.hops_taken -= int(d.hop_go)
		d.cut_edge = -1
	if d.cut_refused.is_valid():
		if d.plan != null:
			d.plan.refuse_cut(cut)
		d.cut_refused.call(d)
	elif d.plan != null:
		d.plan = null


## Check mapped crossings on approach to a one-piece cut and the whole line for links and entry.
func _cut_clear(d: Driver, cut: Vector2i, commit := false) -> bool:
	if walker_index.is_empty():
		return true
	if commit or RaceCuts.is_link(d.conn):
		return _cut_gap(d, PackedFloat32Array(), cut) == INF
	var spans := RaceCuts.footways(cut)
	return spans.is_empty() or _cut_gap(d, spans, cut) == INF


## Clearance in metres to a walker or their next second of movement. Empty spans check the
## whole line within lookahead. Once in the cut, look far enough to brake for a late entrant,
## including a walker who has left the pavement.
func _cut_gap(d: Driver, spans: PackedFloat32Array, cut: Vector2i) -> float:
	var base := -d.cu if d.in_conn else graph.e_s1[d.edge] - d.s
	var start := d.cu if d.in_conn else 0.0
	var nose := d.length * 0.5 + CUT_WALK_MARGIN
	var end := minf(d.conn_len + nose, start + _cut_braking_distance(d) + HOP_DECIDE + nose) if d.in_conn else d.conn_len + nose
	var origin := graph.node_pos[cut.x]
	var direction := origin.direction_to(graph.node_pos[cut.y])
	var radius := d.size.x * 0.5 + CUT_WALK_MARGIN
	var travelled := 0.0
	var s := start
	var a := _cut_point(d, base, s)
	while s < end:
		var t := minf(s + CUT_WALK_STEP, end)
		var b := _cut_point(d, base, t)
		var metres := a.distance_to(b)
		if spans.is_empty() or _cut_span_near(spans, (a - origin).dot(direction), (b - origin).dot(direction)):
			var y0 := lerpf(d.conn_y0, d.conn_y1, minf(s / d.conn_len, 1.0))
			var y1 := lerpf(d.conn_y0, d.conn_y1, minf(t / d.conn_len, 1.0))
			var hit := walker_index.first_hit(a, b, y0, y1, radius)
			if hit < INF:
				if not d.in_conn:
					return 0.0
				return _cut_logical_room(d, start, t, maxf(travelled + metres * hit - nose, 0.0))
		travelled += metres
		a = b
		s = t
	return INF


## The body extends a fixed distance on the ground. Convert that clearance back to the curve's
## logical metres before clamping the frame's movement.
func _cut_logical_room(d: Driver, start: float, end: float, room: float) -> float:
	if room <= 0.0:
		return 0.0
	var s := start
	var a := _cut_point(d, -d.cu, s)
	while s < end:
		var t := minf(s + CUT_WALK_STEP, end)
		var b := _cut_point(d, -d.cu, t)
		var metres := a.distance_to(b)
		if metres >= room:
			return lerpf(s, t, room / metres) - start
		room -= metres
		a = b
		s = t
	return end - start


func _cut_point(d: Driver, base: float, s: float) -> Vector2:
	if s < 0.0 and d.in_conn and d.line == null:
		return graph.point_at(d.edge, maxf(graph.e_s0[d.edge], graph.e_s1[d.edge] + s), d.off) + d.line_carry
	var ahead := base + s
	return _way_at(d, ahead + 0.001) + d.line_carry.move_toward(Vector2.ZERO, LINE_EASE * maxf(ahead, 0.0))


## Stationary crowd placement can run between traffic frames. Committed cuts remain reserved
## until the racer reaches the road at either end, including while it backs out.
func cut_corridor_occupied(at: Vector3) -> bool:
	var point := Vector2(at.x, at.z)
	for d: Driver in _committed_cuts:
		var radius := d.size.x * 0.5 + CUT_WALK_MARGIN
		var nose := d.length * 0.5 + CUT_WALK_MARGIN
		var box := Rect2(d.conn[0], Vector2.ZERO)
		for p in d.conn:
			box = box.expand(p)
		if not box.grow(radius + nose + absf(d.line_dyn) + d.line_carry.length()).has_point(point):
			continue
		var first := -nose
		var a := _cut_point(d, -d.cu, first)
		while first < d.conn_len + nose:
			var s := minf(first + CUT_WALK_STEP, d.conn_len + nose)
			var b := _cut_point(d, -d.cu, s)
			var near := Geometry2D.get_closest_point_to_segment(point, a, b)
			var t := clampf(a.distance_to(near) / maxf(a.distance_to(b), 0.001), 0.0, 1.0)
			var y := lerpf(d.conn_y0, d.conn_y1, clampf(lerpf(first, s, t) / d.conn_len, 0.0, 1.0))
			if near.distance_squared_to(point) <= radius * radius and absf(y - at.y) <= WalkerIndex.LEVEL_GAP:
				return true
			a = b
			first = s
	return false


## Clamp reverse motion using the same people index as the forward sweep.
func _walker_reverse_room(d: Driver, room: float) -> float:
	if room <= 0.0 or walker_index.is_empty() or d.ghost:
		return room
	var tail := d.length * 0.5 + CUT_WALK_MARGIN
	var radius := d.size.x * 0.5 + CUT_WALK_MARGIN
	var a := _reverse_point(d, 0.0)
	# Logical connector metres need not match ground metres on the racing line.
	var first := _reverse_point(d, room)
	var pace := Vector2(a.x - first.x, a.z - first.z).length() / room
	var limit := room + tail / maxf(pace, 0.2)
	var travelled := 0.0
	var s := 0.0
	while s < limit:
		var end := minf(s + CUT_WALK_STEP, limit)
		var b := _reverse_point(d, end)
		var from := Vector2(a.x, a.z)
		var to := Vector2(b.x, b.z)
		var length := from.distance_to(to)
		var hit := walker_index.first_hit(from, to, a.y, b.y, radius)
		if hit < INF:
			return clampf((travelled + hit * length - tail) / maxf(pace, 0.001), 0.0, room)
		travelled += length
		a = b
		s = end
	return room


func _reverse_point(d: Driver, behind: float) -> Vector3:
	var e := d.edge
	var s := d.s - behind
	if d.in_conn:
		var cu := d.cu - behind
		if cu >= 0.0:
			var t := cu / d.conn_len
			var p := _cut_point(d, -d.cu, cu)
			return Vector3(p.x, lerpf(d.conn_y0, d.conn_y1, t), p.y)
		e = d.back_edge if not d.cut_reversing and d.back_edge >= 0 else d.edge
		s = graph.e_s1[e] + cu
	var lane := d.back_lane if d.in_conn and not d.cut_reversing and d.back_edge >= 0 else d.lane
	var off := graph.lane_offset(e, lane) if d.in_conn else d.off
	var q := graph.point_at(e, maxf(s, graph.e_s0[e]), off) + d.line_carry
	return Vector3(q.x, graph.height(e, maxf(s, graph.e_s0[e])), q.y)


func _retreat_from_cut(d: Driver, dt: float) -> void:
	_refuse_cut(d)
	d.cut_reversing = true
	d.back_v = 0.0
	d.cut_wait = 0.0
	_drive_cut_back(d, dt)


## Backing out of a refused cut. `cut_wait` counts the seconds with no reverse progress: a car,
## the player or a walker behind can hold it for good, so after CUT_BACK_STALL it looks forward
## again and drives on through the cut once the way is clear (review R20-G3).
func _drive_cut_back(d: Driver, dt: float) -> void:
	d.v = 0.0
	var room := _room_behind(d).x
	var speed := minf(d.back_v + ACCEL * dt, BACK_TURN)
	var step := _walker_reverse_room(d, minf(speed * dt, room))
	d.back_v = maxf(step, 0.0) / dt
	d.cut_wait = 0.0 if step > 0.0 else d.cut_wait + dt
	if d.cut_wait >= CUT_BACK_STALL and _resume_cut(d):
		_place(d)
		return
	d.cu -= maxf(step, 0.0)
	if d.cu <= 0.0 and step > 0.0:
		d.cu = 0.0
		_place(d)
		_release_hop(d)
		_enter_edge(d, d.edge, d.lane, maxf(graph.e_s0[d.edge], graph.e_s1[d.edge] - 0.1))
	else:
		d.ls = graph.e_s0[d.next_edge] - (d.conn_len - d.cu)
	_place(d)


## A stalled retreat drives on through the cut when its forward sweep is clear. The cut counts
## as taken again (the refusal had uncounted it); the race keeps its road-only route from the far
## end, which the refusal already queued.
func _resume_cut(d: Driver) -> bool:
	if not d.in_conn or not d.on_cut or d.next_edge < 0:
		return false
	var cut := Vector2i(graph.e_b[d.edge], graph.e_a[d.next_edge])
	if not walker_index.is_empty() and _cut_gap(d, PackedFloat32Array(), cut) < INF:
		d.cut_wait = 0.0  # still occupied: look again after another stall
		return false
	d.cut_reversing = false
	d.back_v = 0.0
	d.cut_wait = 0.0
	if d.recovery != null:
		d.recovery.refused_turn_back()
	if d.cut_edge != d.edge:
		d.cut_edge = d.edge
		d.cuts_taken += 1
		if RaceCuts.is_link(d.conn):
			d.links_taken += 1
			d.hops_taken += int(d.hop_go)
	d.ls = graph.e_s0[d.next_edge] - (d.conn_len - d.cu)
	return true


static func _cut_span_near(spans: PackedFloat32Array, a: float, b: float) -> bool:
	var lo := minf(a, b) - CUT_SPAN_PAD
	var hi := maxf(a, b) + CUT_SPAN_PAD
	for k in range(0, spans.size() - 1, 2):
		if spans[k] > hi:
			break
		if spans[k + 1] >= lo:
			return true
	return false


static func _cut_braking_distance(d: Driver) -> float:
	var brake := d.race_brake if d.race_brake > 0.0 else RACE_DECEL * 0.7
	return d.v * d.v / (2.0 * minf(brake, 10.0))


## Human rivals: the curve of the shortcut (or race link) from the end of edge e, lane `lane`, onto
## edge g (into the lane of the same number, or g's last): race_cuts.gd `curve`.
func cut_curve(e: int, lane: int, g: int) -> PackedVector2Array:
	return RaceCuts.curve(graph, e, lane, g)


## Human rivals: the edge a racer takes on after the best of `cuts` ([edge on, metres, ...] from
## the junction ahead, race_cuts.gd), or -1 when none beats `road` (the best road route's metres
## from that junction, by `route`). The routing counts a cut exactly so (RaceCuts.cost, with the
## CUT_GAIN it must save), so a racer never circles a cut it won't take. Static for check_race_cuts.gd.
static func best_cut(graph: LaneGraph, cuts: PackedFloat32Array, route: PackedFloat32Array, road: float, no_cut := {}, from := -1) -> int:
	var best_g := -1
	var best_cost := road
	for k in range(0, cuts.size(), 2):
		var g := int(cuts[k])
		if not no_cut.is_empty() and no_cut.has(Vector2i(from, graph.e_a[g])):
			continue
		var cost: float = RaceCuts.cost(cuts[k + 1], graph.e_len[g]) + route[graph.e_b[g]]
		if cost < best_cost:
			best_cost = cost
			best_g = g
	return best_g


## Human rivals: the side (+1/-1 of the lane offset) a car runs wide to out of the turn from e to f.
func _outside(e: int, f: int) -> float:
	var d_in := graph.direction(e, graph.e_s1[e])
	var d_out := graph.direction(f, graph.e_s0[f])
	var seg := graph.seek(f, graph.e_s0[f], graph.e_first[f])
	var across := graph.point(f, graph.e_s0[f], 1.0, seg) - graph.point(f, graph.e_s0[f], 0.0, seg)
	# The turn's inside lies towards d_out - d_in; the car runs out the other way.
	return -1.0 if across.dot(d_out - d_in) > 0.0 else 1.0


## Human rivals: one lateral move onto the chasing player's line (see BLOCK_* above).
func _race_block(d: Driver, dt: float) -> void:
	d.block_t -= dt
	d.block_wait -= dt
	if d.block_t > 0.0 or d.block_wait > 0.0 or d.in_conn or d.pass_t > 0.0 or not _player_on_level(d):
		return
	var rel := Vector2(player_pos.x - d.pos.x, player_pos.z - d.pos.z)
	var fwd := Vector2(-sin(d.yaw), -cos(d.yaw))
	var along := rel.dot(fwd)
	if along > -3.0 or along < -BLOCK_BACK:
		return
	if Vector2(player_vel.x, player_vel.z).dot(fwd) < d.v - 1.0:
		return  # dropping back: nothing to defend
	d.block_wait = BLOCK_EVERY
	if _rng.randf() >= d.race_block:
		return
	var e := d.edge
	var s := minf(d.s, graph.e_len[e])
	var seg := graph.seek(e, s, d.seg)
	var across := graph.point(e, s, 1.0, seg) - graph.point(e, s, 0.0, seg)
	var lw := graph.e_lw[e]
	var lo := graph.lane_offset(e, 0) - lw * (0.75 if graph.e_reverse[e] >= 0 else 0.3)
	var hi := graph.lane_offset(e, graph.e_lanes[e] - 1) + lw * 0.3
	var want := clampf(d.off + rel.dot(across), lo, hi)
	if absf(want - d.off) < 0.6:
		return  # already on the player's line
	d.block_off = want
	d.block_t = BLOCK_HOLD
	d.blocks += 1


## Racer mode: whether driver d drives as a racer now (a route, and racer stats; or a crazy
## driver, CRAZY_* above, who wanders).
static func racing_mode(d) -> bool:
	return d.race_accel > 0.0 and (not d.route.is_empty() or d.crazy > 0)


## Treat the player's car as traffic only on the driver's road level, including under bridges.
func _player_on_level(d: Driver) -> bool:
	return player_on_road and not d.ghost and absf(d.pos.y - player_pos.y) <= BODY_LEVEL_GAP


## Forward look-ahead compares the player to the road at their position, including on ramps.
func _player_level_ahead(d: Driver, along: float) -> bool:
	var e := d.edge
	if d.in_conn:
		var t := (d.cu + along) / maxf(d.conn_len, 0.01)
		if t <= 1.0:
			return absf(player_pos.y - lerpf(d.conn_y0, d.conn_y1, maxf(t, 0.0))) <= BODY_LEVEL_GAP
		e = d.next_edge
	var pp := Vector2(player_pos.x, player_pos.z)
	return absf(player_pos.y - graph.height(e, graph.project(e, pp))) <= BODY_LEVEL_GAP


## Reports a traffic bypass to the driver's optional race trace.
func _trace(d: Driver, kind: StringName) -> void:
	if d.trace.is_valid():
		d.trace.call(kind, d)


## traffic_manners.gd reaches the racer recovery only through these, so it never preloads race_recovery.gd.
func recovery_on(d: Driver) -> bool:
	return Recovery.enabled(self, d)


func recovery_people_clear(d: Driver, to: float) -> bool:
	return Recovery.lateral_people_clear(self, d, to)


## A recovering racer joins the lane reservations once its retry step is due, or while it holds one.
func recovery_wants_lane(d: Driver) -> bool:
	return Recovery.enabled(self, d) and d.recovery != null \
			and (d.recovery.wants_lane(d) or d.move_reservation >= 0)


## A quick recovery attempt can pick a clear lane anywhere in the race view.
func recovery_lane_in_view(d: Driver) -> bool:
	return recovery_wants_lane(d) and d.recovery.short_waits and d.visible and d.clip > 0.0


## Break a stationary gridlock for a short window using the usual road-car bypass.
func _release_gridlock(d: Driver) -> void:
	d.squeeze = KNOT_SQUEEZE
	d.still = KNOT_STILL - KNOT_AGAIN
	knots_broken += 1
	_trace(d, &"squeeze")


func _drive(d: Driver, dt: float) -> void:
	const SWERVE_CREEP_GAP := 0.05
	if d.commit != null:
		RaceCommit.tick(self, d)
	# (Asked of racers only: the call alone cost every ordinary car a microsecond a frame.)
	var ladder := d.race_accel > 0.0 and Recovery.enabled(self, d)
	var can_release := ladder and not d.chase
	var check_stalled_back := false
	if ladder:
		Recovery.entered_race(d, false)
		d.recovery.waiting_for_control = false
		if d.recovery.releasing:
			d.squeeze = maxf(d.squeeze - dt, 0.0)
			if d.squeeze <= 0.0:
				d.recovery.gridlock_release_done()
		else:
			d.recovery.check_bypass(self, d)
	elif d.recovery != null:
		d.recovery.pause(d)
		d.recovery = null
	if d.cut_reversing:
		if ladder:
			d.recovery.pause(d)
		if not d.held and d.daze <= 0.0 and d.hit_flash <= 0.0 and d.stun <= 0.0:
			_drive_cut_back(d, dt)
		else:
			d.daze -= dt
			d.stun -= dt
		return
	if not ladder and (d.squeeze > 0.0 or d.cross_ignore > 0.0) \
			and (Recovery.bypass_protected(self, d.cross_lead) or Recovery.rival_in_sweep(self, d)):
		d.squeeze = 0.0
		d.cross_ignore = 0.0
	if d.parked:
		# Loop 3g-1: a police car parked off the lane (a trap, a blocker, a roadblock).
		d.visible = on_screen(d.pos, d.size.y)
		return
	if ladder and d.edge_wait >= EDGE_TURN_WAIT:
		d.recovery.resume_turn_back(self, d)
	if d.back == BACK_UTURN_REVERSE:
		var cursor := d.cu
		_reverse_uturn(d, dt)
		check_stalled_back = can_release and d.recovery.stalled_turn_back(dt, d.cu != cursor)
		if not check_stalled_back:
			return
	if d.edge_wait >= 0.0 and d.back == BACK_NONE:
		# The boundary hold owns its own retry. A scripted hold still prevents any movement.
		if d.persistent and d.next_edge < 0:
			_wait_at_edge(d, dt)
			return
		d.edge_wait = -1.0
		d.edge_failed = false
	if not check_stalled_back and d.back != BACK_NONE:
		# Turning back: the plan looks for the new way meanwhile; backing up is its own drive.
		if d.plan != null and d.back_edge >= 0 and not d.cut_pending:
			d.plan.step(d.back_edge, PLAN_SLICE)
		if d.back != BACK_STOP and d.back != BACK_UTURN:
			var before := Vector2(d.s, d.cu)
			var before_edge := d.edge
			var before_pos := d.pos
			_drive_back(d, dt)
			if ladder:
				d.recovery.pause(d)
				d.recovery.travel(d, -before_pos.distance_to(d.pos))
			if d.edge_wait >= 0.0 and not d.held:
				# A long one-way back-out gets time to travel. Only stalled recovery times out.
				if Vector2(d.s, d.cu) != before:
					d.edge_wait = minf(d.edge_wait, EDGE_TURN_WAIT)
				else:
					d.edge_wait += dt
					d.edge_failed = d.edge_wait >= EDGE_GIVE_UP
			if not can_release or not d.recovery.stalled_turn_back(dt, d.edge != before_edge or Vector2(d.s, d.cu) != before):
				return
			# A refused back-out can still have a blocked forward path. Look at
			# that path before considering the release, without driving it yet.
			check_stalled_back = true
	var e := d.edge
	var racer := racing_mode(d)
	var manners := d.manner_profile and d.race_accel <= 0.0
	var pace := d.speed_factor
	var pull := d.accel_factor
	if manners and (not town_manners or _race_traffic_owner != null):
		manners = false
		pace = d.manner_base_speed
		pull = d.manner_base_accel
	var recovering := d.nervous_stop_until > 0.0 and manners and d.nervous_stop_until > graph.clock \
			and Manners.in_brake_view(self, d)
	var watch_lead := manners and (d.v < Manners.STOPPED_V or d.obstruction_reason != Manners.Obstruction.NONE)
	var hop_stop := false
	var walker_gap := INF
	if d.in_conn and d.on_cut and not d.ghost and d.next_edge >= 0:
		if not walker_index.is_empty():
			walker_gap = _cut_gap(d, PackedFloat32Array(), Vector2i(graph.e_b[e], graph.e_a[d.next_edge]))
		if not check_stalled_back:
			d.cut_wait = d.cut_wait + dt if walker_gap < 0.3 and d.v < 0.3 and not d.held else 0.0
			if d.cut_wait >= CUT_BLOCK_WAIT:
				_retreat_from_cut(d, dt)
				return
	if racer and d.on_cut and not d.in_conn and not d.hop_go and d.next_edge >= 0 and RaceCuts.is_link(d.conn):
		hop_stop = _hop_look(d)
	var v0 := graph.e_speed[e] * pace
	if manners and d.temperament == Manners.Temperament.IMPATIENT and graph.e_class[e] >= 2:
		v0 = graph.e_speed[e] * Manners.speed_factor(d, graph.e_class[e])
	if d.bike_top > 0.0:
		v0 = minf(v0, d.bike_top)
	var town := snow > 0.0 and _town_car(d, racer)
	if town:
		v0 *= 1.0 - SNOW_SLOW * snow
	if racer and d.race_top > 0.0:
		v0 = boosted(d, minf(d.race_top, RACE_CLASS_TOP[graph.e_class[e]]) * d.race_share * d.race_effort)
		if d.craft:
			v0 *= d.craft_pace
		if d.crazy > 0:
			v0 = minf(v0, graph.e_speed[e] * CRAZY_OVER[d.crazy])
	if d.v_cap > 0.0:
		v0 = d.v_cap  # loop 3g-1: a chaser's own top speed
	if d.turn_v > 0.0 and not d.in_conn:
		v0 = minf(v0, sqrt(d.turn_v * d.turn_v + 2.0 * TURN_BRAKE * maxf(d.turn_s - d.s - d.v * TURN_LEAD, 0.0)))
	if d.yield_t > 0.0:
		# Loop 3g-1: giving way to a police car with its lights on.
		d.yield_t -= dt
		v0 = minf(v0, YIELD_SPEED if not siren_way or d.in_conn or absf(d.aside - SirenWay.aside(self, d)) > SirenWay.ASIDE_DONE else SirenWay.ASIDE_SPEED)
	if d.shoulder != 0.0:
		v0 = minf(v0, SHOULDER_SPEED)
	if d.pass_t > 0.0:
		v0 = minf(v0, d.pass_cap)  # step 4b: a pass given up: falling back behind the car beside it
	var line_v := INF
	if d.line != null:
		line_v = _line_ahead(d, dt)
	if d.line != null:
		v0 = minf(v0, line_v)  # on its racing line: the speed for the metre it comes to
	elif d.in_conn:
		v0 = minf(v0, d.v_turn)
	elif d.next_edge >= 0:
		var brake := (d.race_brake if d.race_brake > 0.0 else RACE_DECEL * 0.7) if racer else DECEL * 0.6
		v0 = minf(v0, sqrt(d.v_turn * d.v_turn + 2.0 * brake * maxf(graph.e_s1[e] - d.s, 0.0)))
	if racer and not d.in_conn and (d.run_red or d.chase) and _red_gap(d) < RACE_RED_LOOK:
		v0 = minf(v0, maxf(SIREN_SLOW * 1.4, v0 * RACE_RED_SLOW))  # racer mode: through a red, a little careful
	elif d.chase and not d.in_conn and _red_gap(d) < 30.0:
		v0 = minf(v0, SIREN_SLOW)  # loop 3g-1: through a red, slowly, with the siren
	var gap := INF
	var lead_v := 0.0
	var lead: Driver
	var binding_lead: Driver
	var binding_next := false
	var red := INF
	var cut_yield := false
	var recovery_cross := false
	var recovery_departure := false
	var recovery_obstacle := 0
	var crossing_lead: Driver
	var crawl_room := INF
	var releasing: bool = ladder and d.recovery.releasing
	var physical_lead: Driver
	var physical_gap := INF
	var controlled := false
	# The crash scenes: the car ahead is parked in the lane (a wreck, the scene's police car).
	var lead_parked := false
	# The lane it is in (or curving into); the ghost reads lanes without being in them.
	var lane_id: int = d.next_reg if d.in_conn else graph.e_lane0[e] + d.lane
	var can_turn_back := not check_stalled_back and not releasing and d.back == BACK_NONE and d.halt_e < 0
	if can_turn_back and d.in_conn and d.conn_end < 0.0 and (d.plan != null or d.on_cut):
		# Leave room for the driver ahead to retreat. On a shortcut, back out on the same
		# trajectory and remember the directed refusal.
		for o: Driver in _lane_cars[lane_id]:
			if o == d or o.ls <= d.ls or o.ls - d.ls >= BACK_FOLLOW:
				continue
			if o.cut_reversing and not d.ghost and d.on_cut and o.edge == e:
				_retreat_from_cut(d, dt)
				return
			if d.plan != null and (o.back == BACK_OUT or o.back == BACK_CURVE):
				if _curve_back(d):
					_drive_back(d, dt)
					return
				break
	elif can_turn_back and d.plan != null and not d.in_conn:
		# Turning back: a wall within WALL_SEE m (seen past the cars between, and from out over the
		# centre line, where a racer ignores the cars of its own lane).
		var wall_gap := WALL_SEE
		var wall_s := -1.0
		var backing := false
		for o: Driver in _lane_cars[lane_id]:
			if o.ls > d.ls:
				if o.parked:
					if o.ls - d.ls - (o.length + d.length) * 0.5 < wall_gap:
						wall_gap = o.ls - d.ls - (o.length + d.length) * 0.5
						wall_s = o.ls
				elif o.back == BACK_OUT and o.ls - d.ls < BACK_FOLLOW:
					backing = true
		# The active ladder waits for a viable landing before a parked wall can start a detour.
		if not ladder and wall_s >= 0.0 and _walled(e, wall_s) and _turn_back(d, true):
			gap = wall_gap
			lead_parked = true
		elif backing:
			_turn_back(d, false)  # the car ahead backs out of the street: so does this one
		elif d.next_reg >= 0 and graph.e_s1[e] - d.s < BACK_SEE:
			for o: Driver in _lane_cars[d.next_reg]:
				if o.back == BACK_OUT or o.back == BACK_CURVE:
					# A car backs out of the street it was about to take: another way.
					if RaceCommit.failed_movement(d):
						d.plan_edge = -1
						d.wrong_edge = -1
						turned_back.emit(d)
						_choose_next(d)
					break
	# Step 4b: a racer on a street sees the cars by where they are across the road (`_race_gap`),
	# from where it is to where it is moving over to.
	# So does any car with its lights on: a police car that searches and an ambulance drive between
	# the cars that make way too (siren_way.gd).
	if d.way_back and (d.in_conn or absf(d.off - d.off_target) < 0.05):
		d.way_back = false
	var by_place := (racer or (d.lights and siren_way) or d.way_back) and not d.in_conn
	var out_gap := -INF
	var lat := 0.0
	var side_to := d.off_target
	if racer or d.lights:
		d.swerve_t -= dt
		if d.swerve_t <= 0.0 or d.pass_t > 0.0:
			d.swerve = 0.0
	if by_place:
		lat = _lat_at(e, d.s, Vector2(d.pos.x, d.pos.z))
		if d.lights:
			d.way_t -= dt
			if siren_way and (_tick + d.slot) % SirenWay.LOOK_EVERY == 0 and d.pass_t <= 0.0 and d.shoulder == 0.0 and d.move_state == Manners.Move.FOLLOW:
				SirenWay.steer(self, d, lat)
		if d.pass_t > 0.0:
			# (A pass given up, falling back: as near its lane as the car beside it lets it.)
			if not d.pass_back:
				side_to = d.pass_off
		elif d.block_t > 0.0:
			side_to = d.block_off
		elif d.shoulder != 0.0:
			# Round the player's stopped car: beside it, SIDE_CLEAR m from its side; until past it.
			var way := graph.direction(e, clampf(d.s, 0.0, graph.e_len[e]))
			var rel := Vector2(player_pos.x - d.pos.x, player_pos.z - d.pos.z)
			d.shoulder_t -= dt
			if d.shoulder_t <= 0.0 or not _player_on_level(d) or rel.dot(way) < -(player_long + d.length) * 0.5 - 1.0 \
					or Vector2(player_vel.x, player_vel.z).length_squared() > 4.0:
				d.shoulder = 0.0
			else:
				side_to = d.off + rel.dot(RaceLine.right(way)) + d.shoulder * ((d.size.x + player_wide) * 0.5 + SIDE_CLEAR + 0.1)
		elif d.craft and d.swerve == 0.0:
			side_to += d.craft_beside
		elif d.move_state < Manners.Move.SIGNAL_AND_CHECK and (d.swerve != 0.0 or d.swerve_now != 0.0):
			if d.way_t > 0.0:
				# Between the cars that make way for its siren (siren_way.gd kept it on the road).
				side_to += d.swerve
			else:
				# Steering round a car that stands with its side in the way: within its road.
				var room := (graph.e_lw[e] - d.size.x) * 0.5 + SWERVE_OVER
				side_to = clampf(side_to + d.swerve, minf(side_to, graph.lane_offset(e, 0) - room), maxf(side_to, graph.lane_offset(e, graph.e_lanes[e] - 1) + room))
	if d.squeeze > 0.0 and Manners.scene_queue(scene_hint, d):
		d.squeeze = 0.0
	if d.squeeze <= 0.0:
		if by_place:
			_race_gap(d, lat, lat + side_to - d.off)
			gap = _rg_gap
			lead_v = _rg_v
			lead_parked = _rg_parked
			binding_lead = _rg_lead
			if d.shoulder != 0.0:
				# Off its road it sees every car by its place: one of another road stands there.
				var way := graph.direction(e, clampf(d.s, 0.0, graph.e_len[e]))
				var right := RaceLine.right(way)
				var here := Vector2(d.pos.x, d.pos.z)
				for o in _active:
					if o == d or o.ghost or o.edge == e or absf(o.pos.y - d.pos.y) > 2.5:
						continue
					var rel := Vector2(o.pos.x, o.pos.z) - here
					if rel.length_squared() > 225.0:
						continue
					var g := rel.dot(way) - (o.length + d.length) * 0.5
					var across := rel.dot(right)
					if g > -1.0 and g < gap and across > minf(0.0, side_to - d.off) - (o.length + d.size.x) * 0.5 \
							and across < maxf(0.0, side_to - d.off) + (o.length + d.size.x) * 0.5:
						gap = maxf(g, 0.0)
						lead_v = 0.0
						lead_parked = false
		else:
			for o: Driver in _lane_cars[lane_id]:
				if o != d and o.ls > d.ls and not (d.craft and o.craft):
					var g: float = o.ls - d.ls - (o.length + d.length) * 0.5
					if g < gap:
						gap = g
						lead_v = o.v
						binding_lead = o
						lead_parked = o.parked
						if watch_lead:
							lead = o
						if manners or _census_overtake_brakes:
							physical_lead = o
							physical_gap = g
			if _lane_moves.owner_count > 0:
				var mover: Driver = _lane_moves.physical_lead(self, d, lane_id, gap)
				if mover != null:
					gap = _lane_moves.mover_station(mover, graph, lane_id) - d.ls - (mover.length + d.length) * 0.5
					lead_v = mover.v
					binding_lead = mover
					lead_parked = false
					if watch_lead:
						lead = mover
					if manners or _census_overtake_brakes:
						physical_lead = mover
						physical_gap = gap
			if d.move_reservation >= 0 and d.move_source_held and d.lane == d.move_to_lane:
				# There is still car in the source lane, so its lead also sets the speed.
				for o: Driver in _lane_cars[graph.e_lane0[e] + d.move_from_lane]:
					var room := o.ls - d.ls - (o.length + d.length) * 0.5
					if o.ls > d.ls and room < gap:
						gap = room
						lead_v = o.v
						lead_parked = o.parked
						lead = o
						binding_lead = o
						physical_lead = o
						physical_gap = room
		if not d.ghost and d.cross_ignore <= 0.0:
			# ... and any car sees a racer that is out of its lane, or stands, by where it is
			# (and waits for it no longer than for a crossing car: `cross_wait`).
			for r in _racers_out:
				if r == d or r.reg == lane_id or (d.craft and r.craft) or (by_place and r.edge == e and not r.in_conn) or (racer and r.v < 1.0):
					continue
				var r_rel := Vector2(r.pos.x - d.pos.x, r.pos.z - d.pos.z)
				if r_rel.length_squared() > OUT_SEE * OUT_SEE or absf(r.pos.y - d.pos.y) > 2.5:
					continue
				var g := INF
				var r_fwd := Vector2(-sin(r.yaw), -cos(r.yaw))
				if r.v < 1.0:
					# One that stands: in the way only where this car's own way goes through it.
					if r_rel.length_squared() < OUT_NEAR * OUT_NEAR:
						g = _way_gap(d, r, r_fwd)
						if g < gap and Recovery.box_priority(self, d, r):
							crawl_room = Recovery.crawl_room(self, d, dt)
							g = crawl_room + MIN_GAP
				else:
					var d_fwd := Vector2(-sin(d.yaw), -cos(d.yaw))
					var r_along := r_rel.dot(d_fwd)
					if r_along > 0.0 and absf(r_rel.cross(d_fwd)) < (r.size.x + d.size.x) * 0.5 + OUT_BESIDE:
						g = r_along - (r.length + d.length) * 0.5
				if g < gap:
					gap = g
					out_gap = g
					binding_lead = r
					lead_v = r_fwd.dot(Vector2(-sin(d.yaw), -cos(d.yaw))) * r.v
					lead_parked = false
					controlled = true
		if not d.in_conn and d.next_reg >= 0:
			var base: float = graph.e_s1[e] - d.s + d.conn_len - graph.e_s0[d.next_edge]
			for o: Driver in _lane_cars[d.next_reg]:
				if o != d:
					var g: float = base + o.ls - (o.length + d.length) * 0.5
					# (Step 4b: a car on another street's curve into that lane is not in front of a
					# racer by the lane's metres: it is where it is, `_race_cross` looks at it.)
					if by_place and d.crazy == 0 and o.in_conn and o.edge != e:
						continue
					if d.craft and o.craft:
						continue
					if g < gap:
						gap = g
						lead_v = o.v
						lead_parked = false
						if watch_lead:
							lead = o
						binding_lead = o
						binding_next = true
						controlled = false
					if (manners or _census_overtake_brakes) and g < physical_gap:
						physical_lead = o
						physical_gap = g
	var leader_gap := gap
	if d.back == BACK_STOP and lead_parked:
		gap -= BACK_GAP - MIN_GAP  # it stops BACK_GAP m short of the wall: room to turn round
	var player_gap := INF
	var swerve_gap := INF
	if not d.ghost:
		# (Step 4b: a racer looks along its way for the cars that cross it, `_race_cross`.)
		var looked := racer and d.crazy == 0 and d.squeeze <= 0.0 and d.cross_ignore <= 0.0 and _race_cross(d)
		# (On a street only: in a connector the sideways step is not tracked, `swerve_now` stays,
		# and the hold never ends. Kebabulo stood 10 s in one on Marszałkowska.)
		# (Not while the recovery ladder is at work on a jam: its own swept crawl holds the car then,
		# and braking on top of it kept Mike's detour standing for good.)
		if racer and d.crazy == 0 and d.swerve != 0.0 and not d.in_conn and d.squeeze <= 0.0 and d.cross_ignore <= 0.0 \
				and not (ladder and d.recovery.age > 0.0):
			var shift := d.swerve - d.swerve_now
			if d.look_tick == _tick and d.swerve_t == SWERVE_HOLD and absf(shift) > PATH_MARGIN:
				# The look cleared the shifted path. Keep braking for any body still in the
				# current path within the distance the racer needs to finish steering aside.
				# Forecast the distance at a crawl when the racer is standing.
				var crawl := maxf(d.v, 0.5)
				var side_speed := minf(SIDE_SPEED, crawl * SIDE_SLOPE)
				var ramp := maxf(side_speed - d.off_v * signf(shift), 0.0) / SIDE_ACCEL
				var clear_in := (absf(shift) - PATH_MARGIN) / side_speed + ramp * 0.5
				var end := mini(_rc_mid.size(), int(crawl * clear_in / CROSS_STEP) + 1)
				var first := end
				var keep := INF
				for q in _rc_near:
					if q.v > 0.5:
						continue
					var qf := Vector2(-sin(q.yaw), -cos(q.yaw))
					var at := Vector2(q.pos.x, q.pos.z)
					for k in mini(first + 1, end):
						var dir := _rc_dir[k]
						var rel := at - _rc_mid[k]
						if rel.length_squared() > 196.0 or (k == 0 and rel.dot(dir) < -CROSS_STEP * 0.5):
							continue
						if _sat(dir, d.length + CROSS_STEP, d.size.x, qf, q.length, q.size.x, rel, -PATH_MARGIN):
							first = k
							var half := (absf(qf.dot(dir)) * q.length + absf(qf.cross(dir)) * q.size.x) * 0.5
							var room := (k + 0.5) * CROSS_STEP + rel.dot(dir) - d.length * 0.5 - half - PATH_MARGIN
							keep = minf(keep, maxf(room, 0.0))
							break
				if keep < d.cross_gap:
					# Cache the gap for the frame between looks. `look_seen` stays false so this
					# temporary brake does not count as waiting for crossing traffic.
					d.look_gap = keep
					d.cross_gap = keep
					d.look_seen = false
					looked = false
			if not looked and d.cross_gap < gap:
				swerve_gap = d.cross_gap
				gap = swerve_gap
				lead_v = 0.0
		var cross := d.cross_gap < gap and d.squeeze <= 0.0 and d.cross_ignore <= 0.0 and (not racer or d.crazy > 0 or looked)
		if cross:
			gap = d.cross_gap
			binding_lead = null if looked else d.cross_lead
			if Recovery.box_priority(self, d, binding_lead):
				crawl_room = Recovery.crawl_room(self, d, dt)
				gap = minf(leader_gap, crawl_room + MIN_GAP)
			binding_next = false
			lead_v = d.cross_v
			controlled = true
		if racer and d.plan != null and d.on_cut and not d.in_conn and d.next_edge >= 0:
			# Step 6b part 1b: two of a pack side by side into one shortcut: the one behind
			# lets the other in (`_merge_gap`).
			var merge := _merge_gap(d)
			if merge < gap:
				gap = merge
				cut_yield = true
				lead_v = _merge_v
		if not d.in_conn:
			red = _red_gap(d) - 0.5 if releasing and d.run_red else _red_ahead(d)
			var stop := red
			if hop_stop or (d.next_edge >= 0 and not _hop_held.is_empty() and _hop_held.get(d.next_edge) != null and _hop_held[d.next_edge] != d):
				# Step 5b: a racer is hopping the street it turns into the wrong way (or a racer
				# with no other way waits for its hop's street to empty): at the stop line.
				cut_yield = true
				stop = minf(stop, maxf(graph.e_s1[e] - d.s - d.length * 0.5, 0.0))
			if d.lorry:
				stop = minf(stop, lorries.box_gap(d, self))
			if stop < gap:
				gap = stop
				lead_v = 0.0
				controlled = true
			# The edge roadworks: the barrier line across a road that leaves the map.
			if d.next_edge < 0 and graph.e_shut[e] < INF and not d.persistent:
				var shut := graph.e_shut[e] - d.s - d.length * 0.5
				if shut < gap:
					gap = shut
					lead_v = 0.0
					controlled = true
		if d.halt_e >= 0:
			# The night-buses loop: a bus on its way to a stop (buses.gd).
			var hg := _halt_gap(d, dt)
			if hg < gap:
				gap = hg
				lead_v = 0.0
				controlled = true
		if d.craft:
			if gap < -CRAFT_INTO and gap == leader_gap:
				# Into a town car that stands: it waits for the racer, so the racer creeps on out of it. (Each waited for
				# the other for good, and the field piled up behind them.)
				gap = CRAFT_OUT.x
				lead_v = CRAFT_OUT.y
			if d.craft_gap < gap:
				gap = d.craft_gap
				lead_v = d.craft_v
				binding_lead = null
				binding_next = false
				controlled = false
		elif player_on_road and not d.ghost and not releasing:
			var rel := Vector2(player_pos.x - d.pos.x, player_pos.z - d.pos.z)
			if rel.length_squared() < (1600.0 if d.chase else 900.0):
				var fwd := Vector2(-sin(d.yaw), -cos(d.yaw))
				var along := rel.dot(fwd)
				var g := INF
				var curve_look := racer and not d.chase and d.next_edge >= 0 and (d.in_conn or along > graph.e_s1[e] - d.s)
				if curve_look:
					# A racer looks along its own way: from the end of its street on, the corridor
					# bends with the junction's curve. The player's car at the mouth of the street
					# opposite is not in the way of a turn; one that turned the corner ahead still is.
					g = _player_gap_in_curve(d)
				elif by_place and not d.chase:
					# Step 4b: on its street the player's car is in a racer's way as any car is
					# (`_race_gap`): by the street's direction and where the two are across it, not
					# by its own nose (askew in a move sideways, it took a car beside it for one in
					# front and the two stood for good). Alongside and clear of it: not in its way;
					# nor with the two bodies PLAYER_IN m into each other after a touch: standing
					# does not part them (each took the other for the car in front, for good), moving
					# on and apart does (`_side_room`).
					var way := graph.direction(e, clampf(d.s, 0.0, graph.e_len[e]))
					var al := rel.dot(way)
					var pl := lat + rel.dot(RaceLine.right(way))
					var half := d.size.x * 0.5 + BESIDE_GAP + player_wide * 0.5
					var lat_to := lat if d.shoulder != 0.0 else lat + side_to - d.off
					if al > 0.0 and pl > minf(lat, lat_to) - half and pl < maxf(lat, lat_to) + half \
							and (al >= (player_long + d.length) * 0.5 or (absf(pl - lat) < (d.size.x + player_wide) * 0.5 - SIDE_RUB \
							and al >= (player_long + d.length) * 0.5 - PLAYER_IN)):
						g = maxf(al - player_tow, 0.0) - d.length * 0.5 - d.keep_gap
				# Loop 3g-1: a chaser looks wider and keeps `keep_gap` behind (it never rams); step 6b
				# part 2: one on its racing line, whose line may pick another lane than the player's,
				# sees the player anywhere across its own carriageway (it never draws alongside to pass).
				elif along > 0.0 and (absf(rel.cross(fwd)) < (4.0 if d.chase else 2.3) or (d.chase and d.line != null and _on_carriageway(d, rel))):
					g = maxf(along - player_tow, 0.0) - d.length * 0.5 - d.keep_gap
				if g < INF and (curve_look or _player_level_ahead(d, along)):
					player_gap = g
					if g < gap:
						gap = g
						binding_lead = null
						binding_next = false
						lead_v = maxf(0.0, Vector2(player_vel.x, player_vel.z).dot(fwd))
						controlled = false
		recovery_cross = (cross and gap == d.cross_gap) or (out_gap > -INF and gap == out_gap)
		if ladder:
			var race_look := looked and cross and gap == d.cross_gap
			var crossing_distance := d.look_distance if race_look else out_gap + 1.0 + CROSS_STEP * 0.5
			recovery_departure = binding_next or (recovery_cross and (d.in_conn or crossing_distance >= graph.e_s1[e] - d.s))
			recovery_obstacle = d.look_obstacle if race_look else (binding_lead.get_instance_id() if binding_lead != null else 0)
			if race_look and recovery_obstacle != 0 and d.recovery.short_waits:
				crossing_lead = instance_from_id(recovery_obstacle) as Driver
		# (The call comes last: few cars stand at a crossing car, and every car passes here.)
		if recovery_cross and not ladder and d.v < 0.3 and d.tram_gap == INF and walker_gap == INF \
				and not Recovery.bypass_protected(self, binding_lead):
			d.cross_wait += dt
			# A town car stopped in a junction's curve for a racer standing across its way (a rival that
			# chanced a red into the box: each waits for the other) goes after KNOT_BOX_WAIT, not 8 s
			# (the first race's Low-traffic run stood 10.5 s at Emilii Plater x Świętokrzyska, 4 Dec 2026).
			var give_up := d.race_cross_wait if racer else (KNOT_BOX_WAIT if d.in_conn and gap == out_gap else 8.0)
			if d.cross_wait > give_up and not racer and lorries.out > 0 and d.cross_wait < Lorries.PATIENCE and lorries.between(d):
				pass  # nobody drives through a lorry, or a lorry through a car: the light will change (a racer has its own rule)
			elif d.cross_wait > give_up:
				d.cross_ignore = 3.0
				_trace(d, &"cross_ignore")
				d.cross_wait = 0.0
				_ov_knots += 1
		else:
			d.cross_wait = 0.0
		d.cross_ignore -= dt
	# The whole family uses a single stop plane across each carriageway. Like a tram or
	# walker, it binds through the ordinary controlled yield and wins over recovery crawling.
	var crossing_gap := INF
	if not crossing_lines.is_empty() and not d.ghost:
		var crossing_edge := d.next_edge if d.in_conn else e
		var crossing := crossing_lines.get(crossing_edge, -INF) as float
		if d.ls <= crossing:
			crossing_gap = maxf(0.0, crossing - d.ls - d.length * 0.5 - 2.5)
	var yield_gap := minf(minf(d.tram_gap, walker_gap), crossing_gap)
	var cut_wait := ladder and (cut_yield or (d.on_cut and not d.in_conn and d.cut_wait > 0.0))
	var merging := not racer and binding_lead != null and binding_lead.in_conn and binding_lead.edge != e \
			and (d.in_conn or (binding_next and graph.e_s1[e] - d.s <= PATH_AHEAD))
	if not racer and (merging or (recovery_cross and gap == d.cross_gap)) \
			and gap <= MIN_GAP + 0.5 and player_gap != gap and minf(red, yield_gap) > MIN_GAP + 0.5 \
			and Recovery.clearing_box(self, d, merging):
		crawl_room = Recovery.crawl_room(self, d, dt, merging, true)
		gap = minf(crawl_room + MIN_GAP, red if merging else minf(leader_gap, red))
		lead_v = 0.0
		d.cross_ignore = 0.0
		d.cross_wait = 0.0
	if ladder and d.recovery.short_waits:
		var queued := gap <= RACE_GAP + 0.5 and Recovery.controlled_queue(self, binding_lead if crossing_lead == null else crossing_lead)
		var control_gap := minf(red, yield_gap)
		d.recovery.waiting_for_control = queued or (control_gap < INF and control_gap <= maxf(gap, MIN_GAP + 0.5))
	# (Held by another racer or the player's car on the move: race craft finds the way past. One that stands is an obstacle.)
	var crafted := d.craft and gap == d.craft_gap and (d.v > 0.5 or d.craft_v > 1.0)
	if can_release and not d.recovery.short_waits and not releasing and d.squeeze <= 0.0 and not crafted:
		var blocker := binding_lead
		if blocker == null and recovery_obstacle != 0:
			blocker = instance_from_id(recovery_obstacle) as Driver
		if d.recovery.gridlocked(self, d, dt, gap, lead_v, blocker, player_gap, red, yield_gap, cut_wait,
				binding_lead == null and blocker != null):
			# An unstarted U-turn can be abandoned in place once the forward
			# route is available again. A car already on the arc must finish it.
			if d.in_conn and d.conn_end >= 0.0 and d.cu <= 0.0001 and _forward_route_ready(d):
				_leave_uturn(d)
			d.back = BACK_NONE
			d.back_v = 0.0
			d.back_wait = 0.0
			d.edge_wait = -1.0
			d.edge_failed = false
			# Free any S5c1 claim through the usual release so no reservation goes stale.
			_lane_moves.interrupt(self, d, true)
			_release_gridlock(d)
			d.recovery.releasing = true
			d.recovery.failed = true
			return
	if check_stalled_back:
		return
	if ladder and not releasing and d.recovery.can_crawl(d, recovery_cross) and red > MIN_GAP + 0.5 and not cut_yield and gap <= RACE_GAP + 0.5:
		var finish_crawl := player_gap == gap and Recovery.crawl_to_finish(self, d)
		var close_queue: bool = d.recovery.short_waits and binding_lead != null and not binding_lead.parked \
				and binding_lead.v < Recovery.CRAWL_SPEED
		if finish_crawl or (player_gap != gap and (recovery_cross or close_queue or Recovery.queued_at_box(self, d, binding_lead))):
			_line_settle(d)
			crawl_room = Recovery.crawl_room(self, d, dt, recovery_cross, d.recovery.short_waits)
			if crawl_room > 0.0:
				gap = minf(crawl_room + MIN_GAP, red)
				if not finish_crawl:
					gap = minf(gap, player_gap)
	if crawl_room < INF:
		v0 = minf(v0, d.recovery.crawl_speed() if ladder else Recovery.CRAWL_SPEED)
		if crawl_room == 0.0:
			gap = minf(gap, MIN_GAP)
			lead_v = 0.0
	var connector_room := INF
	if ladder and crawl_room == INF and not releasing and d.recovery.short_waits \
			and (d.in_conn or graph.e_s1[e] - d.s <= PATH_EXIT or d.s - graph.e_s0[e] <= PATH_EXIT):
		connector_room = Recovery.crawl_room(self, d, dt, false, true)
	# A fresh or cached road-car look, squeezing through traffic, and giving up waiting
	# can all change the road-car gap. Clearance for trams and walkers still applies.
	if yield_gap < INF and yield_gap <= gap:
		gap = yield_gap
		lead_v = 0.0
		controlled = true
	if ladder and not releasing and not crafted and d.back == BACK_NONE and d.recovery.tick(self, d, dt, v0, gap, lead_v, binding_lead if crossing_lead == null else crossing_lead,
			player_gap, red, yield_gap, cut_wait,
			recovery_departure, recovery_obstacle, crawl_room < INF and crawl_room > 0.0):
		return
	if manners:
		var slow := d.v < Manners.STOPPED_V
		if slow:
			d.manner_stop_reason = Manners.Stop.CONTROL if controlled or d.held or d.halting \
					else Manners.Stop.TRAFFIC if gap <= MIN_GAP + 1.0 else Manners.Stop.FREE
		var overtake_phase := (_tick + d.generation) % Manners.OVT_LOOK_PHASES == 0
		if overtake_phase and census_overtake_look.is_valid():
			census_overtake_look.call(d, physical_lead, physical_gap, v0, not controlled and not recovering and physical_gap == gap)
		if d.ovt_service or (overtake_phase \
				and (d.ovt_leader_id != 0 or d.slow_leader_generation >= 0 or (physical_lead != null and d.visible))):
			gap = _lane_moves.consider_overtake(self, d, physical_lead, gap, v0,
					not controlled and not recovering and physical_gap == gap)
		if overtake_phase and d.visible and not controlled and not recovering and physical_gap == gap:
			_lane_moves.consider_balance(self, d, physical_lead, physical_gap, v0)
		# Only run the town decision when a physical obstruction can bind, or an open
		# episode may need clearing. Ordinary queue followers take the IDM path below.
		var lead_waiting := lead_parked or (slow and lead != null and lead.v < Manners.STOPPED_V \
				and lead.manner_stop_reason == Manners.Stop.FREE)
		if d.obstruction_reason != Manners.Obstruction.NONE \
				or (not controlled and gap < 30.0 and (player_gap == gap or lead_waiting)):
			gap = Manners.observe(self, d, physical_lead if lead_parked else lead, gap, leader_gap, player_gap, controlled or recovering, dt)
	if d.back != BACK_NONE:
		pass  # turning back: no pass, no lane change, no block
	elif racer and d.halt_e < 0:
		if d.dress < DRESS_LIMO:
			# A patrol keeps behind the car it chases. The column also keeps its formation.
			var chased := d.lights and binding_lead != null and binding_lead.flees
			_race_overtake(d, INF if chased else leader_gap, player_gap, dt)
			if d.race_block > 0.0 and not d.craft:
				_race_block(d, dt)
	elif not d.route.is_empty() and d.halt_e < 0 and Manners.known_kind(d.kind):
		_overtake(d, leader_gap, dt)
	elif not manners:
		var approach := -INF
		if gap < 30.0 and (lead_parked or player_gap == gap):
			approach = Manners.plain_bypass(self, d, lead_parked, leader_gap, player_gap, gap, controlled, dt)
		if approach != -INF:
			gap = approach
		elif crossing_ahead(d):
			d.blocked = 0.0
		elif not d.ghost and d.v >= 0.5 and player_gap < 30.0 and player_gap <= gap + 0.01 \
				and Vector2(player_vel.x, player_vel.z).length_squared() < STANDING_V * STANDING_V:
			# A clear start (F 2026-12-14): rolling up to the player's standing car, it moves over
			# while it still rolls, as a driver does on seeing a parked car, not after a stop behind it.
			_change_lane(d, 14.0)
		elif not d.ghost and player_gap < 10.0 and player_gap <= gap + 0.01 and d.v < 0.5:
			# The player's car stands in the lane: go round it when the next lane is free.
			var was := d.blocked
			d.blocked += dt
			# Held up for 2 s, and every 10 s after that: the driver loses patience.
			if floori((d.blocked + 8.0) / 10.0) != floori((was + 8.0) / 10.0) and d.kind != Kind.POLICE:
				blocked_by_player.emit(d)
			if d.blocked > 2.5:  # less choosy after a while
				_change_lane(d, 14.0 if d.blocked < 6.0 else 9.0)
		elif not d.ghost and lead_parked and leader_gap < PARKED_LOOK and leader_gap <= gap + 0.01 and d.v < 0.5:
			# The crash scenes: a wreck or the scene's car stands in the lane: queue, then go round it
			# when the next lane has room (every waiting car in turn, PARKED_WAIT s after it stopped).
			d.blocked += dt
			if d.blocked > PARKED_WAIT:
				_change_lane(d, 12.0)
	if d.move_merge_possible:
		_lane_moves.offer_merge(self, d)
	if not siren_way and d.yield_t > 0.0 and d.route.is_empty() and not d.in_conn and not recovering and d.lane < graph.e_lanes[e] - 1:
		_change_lane_to(d, graph.e_lanes[e] - 1)
	var dazed := d.daze > 0.0 or d.hit_flash > 0.0
	var swerve_creep := swerve_gap < INF and gap == swerve_gap and yield_gap > gap \
			and not dazed and not d.held and d.stun <= 0.0 and not d.arrived
	if dazed:
		# Shoved off its line: it slides on a little and stays there until it comes round.
		d.daze -= dt
		if d.slide != 0.0 and not d.in_conn:
			# (The band limits the slide. An offset outside it already is left there: a racer that
			# changed lane in the daze of a mistake was put 2.6 m sideways in one frame, race bench.)
			d.off = clampf(d.off + d.slide * dt, minf(d.off, d.off_target - SHOVE_ACROSS), maxf(d.off, d.off_target + SHOVE_ACROSS))
			if d.craft:
				d.off = clampf(d.off, d.off_target + d.craft_span.x, d.off_target + d.craft_span.y)
		d.slide = move_toward(d.slide, 0.0, SLIDE_DECEL * dt)
		d.off_v = 0.0
	else:
		d.slide = 0.0
		var to := d.off_target
		if d.pass_t > 0.0 and not d.pass_back:
			to = d.pass_off
		elif d.block_t > 0.0:
			to = d.block_off
		if crawl_room < INF:
			# Keep the offset used by the body sweep until this step is placed.
			d.off_v = 0.0
			swerve_creep = false
		elif by_place:
			var side_limit := _side_room(d, lat, side_to)
			swerve_creep = swerve_creep and (side_limit - d.off) * d.swerve > 0.0
			# (A reserved lane move steers in `LaneMoves.advance`, with the metres driven.)
			if d.move_state < Manners.Move.SIGNAL_AND_CHECK or d.move_state == Manners.Move.DISPLACED:
				d.off = _side_step(d, d.off, side_limit, dt)
			d.swerve_now = d.off - to if d.pass_t <= 0.0 and d.block_t <= 0.0 and (d.swerve != 0.0 or d.swerve_now != 0.0) else 0.0
		else:
			if d.move_state < Manners.Move.SIGNAL_AND_CHECK or d.move_state == Manners.Move.DISPLACED:
				if siren_way and (d.yield_t > 0.0 or d.aside != 0.0):
					SirenWay.pull_over(self, d, dt)
					to += d.aside
				d.off = move_toward(d.off, to, (4.0 if racer else TOWN_LANE_SPEED) * dt)
			if d.line == null:
				d.off_v = 0.0  # (on its line through a junction it moves over by `line_dyn`)
	if d.held or d.stun > 0.0 or d.arrived:
		gap = minf(gap, 0.0)
		lead_v = 0.0
		d.stun -= dt
	if swerve_creep:
		# Approach at a speed that can stop within the room left while steering.
		v0 = minf(v0, sqrt(2.0 * RACE_DECEL * gap))

	var ratio := minf(d.v / maxf(v0, 0.1), 2.0)
	var amax := d.race_accel * d.race_boost if racer else ACCEL * pull
	var a := amax * (1.0 - ratio * ratio * ratio * ratio)
	if racer and d.race_p > 0.0 and d.race_top > 0.0 and ratio < 1.0:
		# The player's own curve (pull_curve.gd) up to the speed it wants: the pull fades with the
		# car's top (a catch-up boost lifts that top too), not with this road's speed.
		a = PullCurve.pull(amax, d.race_p, d.v, d.race_top * d.race_boost)
	if gap < INF:
		var head := d.race_headway if racer else (d.manner_headway if manners else HEADWAY) * (1.0 + SNOW_HEADWAY * snow if town else 1.0)
		var comfy := sqrt(amax * RACE_DECEL) if racer else sqrt(ACCEL * DECEL)
		# (Step 4b: a racer on a street stands RACE_GAP m short, room to steer out; steering out,
		# it closes up.)
		var least := Manners.bypass_minimum(d, gap) if d.move_reservation >= 0 else MIN_GAP
		if by_place and not d.ghost and gap == _rg_gap:
			least = RACE_GAP_OUT if absf(side_to - d.off) > 0.3 else RACE_GAP
			if least == RACE_GAP and ladder and d.recovery.short_waits \
					and lead_v < Recovery.CRAWL_SPEED and d.v <= RACE_STUCK_SPEED:
				least = MIN_GAP
		if swerve_creep:
			least = SWERVE_CREEP_GAP
			head = minf(head, 0.25)
		var star := least + maxf(0.0, d.v * head + d.v * (d.v - lead_v) / (2.0 * comfy))
		var q := star / maxf(gap, 0.05)
		a -= (amax if racer else ACCEL) * q * q
	if manners and e == scene_hint.edge:
		a = minf(a, Manners.scene_accel(self, d, physical_lead, physical_gap, gap, v0,
				controlled or recovering, dt))
	if (dazed and not (d.craft and d.daze <= 0.0)) or recovering:
		# (A racer of a closed race that the player runs into is knocked aside and stays on the gas. Coasting, it dragged
		# the player's car down to walking pace with it: every push began the daze anew.)
		a = minf(a, -DAZE_DECEL)
	if d.back == BACK_STOP:
		# Turning back: on the brakes from where it saw the block, and round where it stops.
		a = minf(a, -(d.race_brake if d.race_brake > 0.0 else RACE_DECEL * 0.7) * d.race_boost)
	var v_was := d.v
	if manners and (d.hazard_until > 0.0 or (physical_lead != null and d.visible \
			and physical_gap <= (d.v - physical_lead.v) * Manners.BRAKE_HORIZON)):
		a = minf(a, Manners.brake_limit(self, d, physical_lead, physical_gap))
	d.v = maxf(0.0, d.v + maxf(a, -10.0) * dt)
	# A touch at speed is a rub: a little slower than the car ahead lets the two part. (Halved every frame, a
	# rival that had brushed another stood still on an empty road.)
	var rub := -1.0
	if crafted and d.craft_v > CRAFT_LET and d.daze <= 0.0:
		rub = maxf(minf(v_was, d.craft_v - CRAFT_LET), v_was - CRAFT_BRAKE * dt)
		if d.craft_rub:
			d.v = maxf(d.v, rub)
	var arrive_at := INF
	if not d.in_conn and not d.route.is_empty() and not d.chase:
		arrive_at = d.end_from
		if graph.e_b[e] == d.finish:
			arrive_at = minf(arrive_at, graph.e_s1[e] - 3.0)
	var boundary := INF
	if d.persistent and not d.in_conn and d.next_edge < 0:
		boundary = maxf(graph.e_s0[e], minf(graph.e_len[e], graph.e_shut[e] - 1.0) - d.length * 0.5)
	# A works taper is a lane end even while the edge and its junction are open.
	var works_room := INF
	if not d.in_conn and graph.has_lane_works(e):
		var half := d.length * 0.5
		var end := graph.lane_end(e, d.lane, d.s - half)
		if end < INF:
			works_room = maxf(end - d.s - half - Manners.LaneMoves.works_gap(d), 0.0)
			_lane_moves.offer_works_merge(self, d, end)
			d.v = minf(d.v, sqrt(2.0 * DECEL * works_room))
	# Open roads can end at an ordinary finish or a ghost's leg handoff.
	if boundary < INF and (arrive_at > boundary or graph.e_shut[e] < INF):
		var brake := d.race_brake if d.race_brake > 0.0 else DECEL
		d.v = minf(d.v, sqrt(2.0 * brake * maxf(boundary - d.s, 0.0)))
	if racer:
		# Step 6a, for its lights (race_signals.gd): held up behind a slower car, not passing it.
		d.held_up = d.held_up + dt if gap < HELD_GAP and lead_v < v0 - HELD_SLOWER and d.pass_t <= 0.0 and not dazed else 0.0
		d.wrong_t = maxf(d.wrong_t - dt, 0.0)
	if d.line != null and line_v < INF:
		# (The line's speeds fall as fast as the racer brakes; the pull towards a speed lags a
		# falling one, and it would come into the bend too fast.)
		d.v = minf(d.v, maxf(line_v, v_was - maxf(10.0, d.race_brake * d.race_boost) * dt))
	if gap < 0.2 and not (swerve_creep and gap > SWERVE_CREEP_GAP):
		d.v = minf(d.v, rub if rub >= 0.0 else maxf(lead_v, 0.0) * 0.5)
	var applied_accel := (d.v - v_was) / maxf(dt, 0.001)
	d.accel_now = applied_accel
	if manners or d.town_brake_lamp or d.brake_pitch > 0.0 or (street_view and _lens and d.kind == Kind.CAR and not Tiers.blocks):
		_road_brake_visuals(d, manners, v_was, dazed or recovering or gap <= MIN_GAP + 1.0, dt)
	if _census_brakes and manners:
		census_brake.call(d, v_was)
	if _census_overtake_brakes and applied_accel < -4.0 and physical_lead != null and gap == physical_gap:
		census_overtake_brake.call(d, physical_lead)
	if d.back == BACK_STOP and d.v < 0.3 and not d.in_conn:
		d.v = 0.0
		_back_begin(d, gap if ladder else minf(leader_gap, player_gap))
	if d.route.is_empty() and not d.held:
		d.still = d.still + dt if d.v < 0.3 else 0.0
		if not racer:
			d.squeeze -= dt  # (a racer's own squeeze runs down in `_race_overtake`)
		if not racer and d.still > KNOT_STILL and d.squeeze <= 0.0 and d.visible and d.halt_e < 0 and not d.parked and not d.persistent \
				and not d.ghost and not Recovery.bypass_protected(self, binding_lead) and not Manners.scene_queue(scene_hint, d) \
				and (d.in_conn or _red_ahead(d) == INF):
			_release_gridlock(d)
	if racer and not d.held and d.v < 1.0:
		d.race_still += dt
		if race_debug and fmod(d.race_still, 1.0) < dt:
			print("race debug: still %.0f s at (%.0f, %.0f) e%d s%.0f/%.0f lanes %d rev %d: leader %.1f player %.1f cross %.1f ign %.1f red %.1f gap %.1f pass %.1f sq %.1f conn %s chase %s" % [d.race_still, d.pos.x, d.pos.z, e, d.s, graph.e_s1[e], graph.e_lanes[e], graph.e_reverse[e], leader_gap, player_gap, d.cross_gap, d.cross_ignore, _red_ahead(d) if not d.in_conn else -1.0, gap, d.pass_t, d.squeeze, d.in_conn, d.chase])

	var step := d.v * dt
	if connector_room < step:
		step = connector_room
		d.v = step / dt
	if d.away_debt > 0.0 or d.away_pace < 1.0:
		step *= _away_pace(d, dt)
	if yield_gap < INF:
		step = minf(step, maxf(yield_gap, 0.0))
	# The lane graph's metres the step makes: on a racing line by the line's own way.
	var along := step
	if d.line != null:
		var x := _line_x(d)
		d.line_i = d.line.seek(x, d.line_i)
		# (Beside its line the car's own metres are the step: the line's are more inside a bend.)
		along = d.line.advance(x, d.line_i, step / _line_share(d, d.line_i))
		# (In a junction's curve it comes back to its line, or steers round a car that stands with
		# its side in the way, SWERVE_*.)
		if d.in_conn and crawl_room == INF:
			d.line_dyn = _side_step(d, d.line_dyn, d.craft_beside if d.craft and d.swerve == 0.0 else d.swerve, dt)
			d.swerve_now = d.line_dyn if d.swerve != 0.0 else 0.0
		elif not d.in_conn:
			d.line_dyn = d.off - graph.lane_offset(e, d.lane)
	elif d.in_conn:
		along = step * d.conn_pace
	# Walker clearance uses the curve's logical metres, including on a racing line.
	along = minf(minf(along, crossing_gap), minf(walker_gap, crawl_room))
	if d.line_carry != Vector2.ZERO and crawl_room == INF:
		d.line_carry = d.line_carry.move_toward(Vector2.ZERO, LINE_EASE * step)
	if d.line_was != null:
		d.line_blend += step
		if d.line_blend >= LINE_BLEND or d.line_was.xs[d.line_was_q] + d.s >= d.line_was.xl[d.line_was.xl.size() - 1]:
			_line_settle(d)
	if d.in_conn:
		if d.back == BACK_UTURN:
			# Check again after entry: the player can pull onto the remaining sweep.
			if _uturn_player_in(d, d.cu, d.conn_len):
				along = 0.0
				d.v = 0.0
			if not d.held:
				d.back_wait = d.back_wait + dt if along <= 0.05 * dt else 0.0
				if d.back_wait >= BACK_GIVE_UP:
					d.back = BACK_UTURN_REVERSE
					d.back_wait = 0.0
					d.v = 0.0
					if ladder:
						d.recovery.refused_turn_back()
					return
		d.cu += along
		# (A U-turn in the street ends across the road at `conn_end`, not at the next road's start.)
		var end_s: float = d.conn_end if d.conn_end >= 0.0 else graph.e_s0[d.next_edge]
		if d.cu >= d.conn_len:
			_enter_edge(d, d.next_edge, d.next_lane, end_s + d.cu - d.conn_len)
			e = d.edge
		else:
			d.ls = end_s - (d.conn_len - d.cu)
	else:
		# Evaluate the final trajectory after lane changes, once per frame even at commitment.
		if d.on_cut and not d.ghost and d.next_edge >= 0:
			var left := maxf(graph.e_s1[e] - d.s, 0.0)
			var commit := along >= left
			if commit:
				_line_settle(d)
			if (commit or left <= _cut_braking_distance(d) + HOP_DECIDE) and not _cut_look(d, commit):
				along = minf(along, left)
		along = minf(minf(along, works_room), maxf(boundary - d.s, 0.0))
		if d.move_state >= Manners.Move.SIGNAL_AND_CHECK and d.move_state < Manners.Move.DISPLACED:
			along = _lane_moves.advance(self, d, along, dt)
			d.v = minf(d.v, along / dt)
		d.s += along
		# Checked before the junction curve: a fast car can cross the last metres in a frame.
		if d.s >= arrive_at:
			d.arrived = true
		if boundary < INF and d.s >= boundary:
			var was_seen := _edge_on_screen(d, d.pos)
			d.ls = d.s
			_place(d)
			d.edge_wait = 0.0
			d.edge_land_at = 0.0
			d.edge_turn_at = EDGE_TURN_WAIT
			_wait_at_edge(d, 0.0, was_seen)
			return
		if d.next_edge < 0 and d.s + d.length * 0.5 >= graph.e_shut[e] - 1.0:
			# Town cars despawn out of sight when stopped at the barriers.
			if not view_switch and not d.visible and d.v < 0.5 and not street_pool_protected(d):
				_release(d)
				return
		if d.s >= graph.e_s1[e]:
			if d.move_reservation >= 0 and d.move_state < Manners.Move.DISPLACED \
					and d.move_after.x >= 0 and d.move_after.x == d.next_edge:
				if d.s >= graph.e_len[e]:
					var trail := d.s - graph.e_len[e]
					var landing: int = _lane_moves.cross_seam(graph, d)
					_enter_edge(d, d.next_edge, landing, trail, false, true)
				else:
					d.ls = d.s
			elif d.next_edge >= 0:
				RaceCommit.enter_connector(self, d)
				if d.ovt_leader_id != 0 and Manners.LaneMoves.overtake_landing(graph, d, d.next_edge, d.next_lane) < 0:
					Manners.LaneMoves.clear_overtake(d)
				_line_settle(d)
				if d.aside != 0.0:
					# Pulled over for a siren at the junction: from there back onto its way through it.
					d.line_carry += RaceLine.right(graph.direction(e, graph.e_s1[e])) * d.aside
					d.aside = 0.0
				d.in_conn = true
				if d.on_cut and not d.ghost:
					_committed_cuts[d] = true
				d.cu = d.s - graph.e_s1[e]
				_register(d, d.next_reg)
				d.ls = graph.e_s0[d.next_edge] - (d.conn_len - d.cu)
			elif d.s >= graph.e_len[e] + d.length * 0.5:
				if view_switch or street_pool_protected(d):
					d.s = graph.e_len[e]
					d.v = 0.0
					return
				_release(d)
				return
		else:
			d.ls = d.s
	_place(d)
	if ladder and d.recovery != null:
		d.recovery.travel(d, along)
	if d.move_state >= Manners.Move.CROSS:
		_lane_moves.placed(self, d)


## Ordinary cars through the street lens use the same brake-lamp hold as town manners.
func _road_brake_visuals(d: Driver, manners: bool, v_was: float, waiting: bool, dt: float) -> void:
	var active := d.town_brake_lamp or d.brake_pitch > 0.0
	var braking := d.accel_now <= Manners.BRAKE_THRESHOLD
	var stopped := d.v <= Manners.BRAKE_STOPPED and waiting
	if d.visible and (braking or active or stopped):
		if manners:
			Manners.visible_brake(self, d, v_was, waiting, dt)
			return
		if street_view and _lens and d.kind == Kind.CAR and not Tiers.blocks:
			Manners.brake_lights(d, graph.clock, braking, stopped)
			return
	if active:
		Manners.clear_brake_visuals(d)


## Retry off-screen landings at a bounded rate and turn back physically if the hold persists.
## A stall is reported to test drivers. Recovery keeps looking for a safe exit.
func _wait_at_edge(d: Driver, dt: float, was_seen := false) -> void:
	d.v = 0.0
	d.accel_now = 0.0
	if d.manner_profile and (d.town_brake_lamp or d.brake_pitch > 0.0 or d.hazard_ttc < INF):
		Manners.clear_brake(d)
	var seen := _edge_on_screen(d, d.pos)
	d.visible = not d.ghost and (_in_lens(d.pos - _cam_o, d.length) if _lens and street_view and not view_switch else seen)
	if d.arrived or d.held or d.stun > 0.0:
		d.stun -= dt
		return
	if _in_finish_circle(d, Vector2(d.pos.x, d.pos.z)) or (d.finish_zone.w > 0.0 and remaining(d) < d.finish_zone.w):
		return  # the session can now record a genuine arrival from the last driving step
	d.edge_wait += dt
	d.edge_failed = d.edge_wait >= EDGE_GIVE_UP
	if not seen and not was_seen and d.edge_wait >= d.edge_land_at:
		d.edge_land_at = d.edge_wait + EDGE_RETRY
		if _through_portal(d):
			return
		var e := d.edge
		if graph.e_portals[e].is_empty():
			if d.edge_visits.has(Vector2i(e, e)):
				_avoid_edge_exit(d)
			else:
				var s := _edge_landing(d, e)
				if s < INF:
					_replace_driver(d, e, d.lane, s)
					return
	if racing_mode(d):
		d.race_still += dt
	if d.edge_wait >= d.edge_turn_at:
		d.edge_turn_at = d.edge_wait + EDGE_RETRY
		if _turn_back(d, false, true):
			_back_begin(d, INF)


## Tries the off-map links in order of cost to the race finish among safe landings.
func _through_portal(d: Driver) -> bool:
	var from := d.edge
	var best := -1
	var landing := INF
	var cost_best := INF
	var repeat := false
	for i in graph.e_portals[from]:
		var to := graph.portal_to[i]
		if d.edge_visits.has(Vector2i(from, to)):
			repeat = true
			continue
		var cost := graph.portal_cost[i] + (graph.e_len[to] + d.route[graph.e_b[to]] if not d.route.is_empty() else _rng.randf() * 100.0)
		if cost < cost_best:
			var s := _edge_landing(d, to)
			if s < INF:
				cost_best = cost
				best = to
				landing = s
	if repeat and not d.edge_exits.has(from):
		_avoid_edge_exit(d)
		return false
	if best < 0:
		return false
	_replace_driver(d, best, mini(d.lane, graph.e_lanes[best] - 1), landing)
	return true


## The way out of this road failed. Replan without that exit, keeping shared metres untouched.
## A followed ghost needs a route over physical roads from wherever it turns back.
func _avoid_edge_exit(d: Driver) -> void:
	if d.edge_exits.has(d.edge):
		return
	if d.plan != null:
		d.plan.block(PackedInt32Array([d.edge]))
	d.edge_exits[d.edge] = true
	if d.plan != null:
		turned_back.emit(d)
	elif not d.route.is_empty():
		reroute(d, graph.distances_to(d.finish, INF, not d.ghost, {}, d.edge_exits))


## At a jump, include the car's footprint beyond the screen projection of its centre.
func _edge_on_screen(d: Driver, p: Vector3) -> bool:
	if view_switch:
		return true
	var rel := p - _cam_o
	if _lens:
		return _in_lens(rel, d.length, _lens_birth + (d.length * 0.5 if street_view else 0.0))
	var at := Vector2(_view_mid.x + rel.dot(_cam_x) * _cam_k, _view_mid.y - rel.dot(_cam_y) * _cam_k)
	var margin := Vector2(d.size.x, d.length).length() * 0.5 * _cam_k
	var view := _view.grow(margin)
	return view.has_point(at) or view.has_point(at + Vector2(_cam_x.y, -_cam_y.y) * d.size.y * _cam_k)


## Recheck the current lens before a destructive pool change, even if the last drive step was cheap.
func street_pool_protected(d: Driver) -> bool:
	return _lens and street_view and birth_visible(d.pos, d.size.y, d.length * 0.5)


## A landing clears the barriers, the view and nearby bodies. Its metres left must
## be at least what the driver had at the boundary and it cannot award an arrival.
func _edge_landing(d: Driver, e: int) -> float:
	var half := d.length * 0.5
	var s := maxf(graph.e_s0[e], graph.e_open[e] + half)
	if s > graph.e_s1[e] or s + half >= minf(graph.e_shut[e], graph.e_len[e]) \
			or graph.lane_closed(e, mini(d.lane, graph.e_lanes[e] - 1), s - half, graph.e_s1[e]):
		return INF
	if e == d.edge and s >= d.s - d.length:
		return INF
	if not d.route.is_empty():
		var left := graph.remaining(d.route, e, s)
		if d.plan != null:
			if d.plan.shut.has(e):
				return INF
			left = d.plan.metres(d.route, e, s)
			var end: Vector2 = d.plan.end_of(e)
			if s >= end.x and s <= end.y:
				return INF
		if left < remaining(d) or (graph.e_b[e] == d.finish and s >= graph.e_s1[e] - 3.0):
			return INF
	var q := graph.point_at(e, s, graph.lane_offset(e, mini(d.lane, graph.e_lanes[e] - 1)))
	var y := graph.height(e, s)
	if _edge_on_screen(d, Vector3(q.x, y, q.y)):
		return INF
	if _in_finish_circle(d, q):
		return INF
	var reach := Vector2(d.size.x, d.length).length() * 0.5 + 0.5
	if player_on_road and absf(player_pos.y - y) <= BODY_LEVEL_GAP \
			and q.distance_to(Vector2(player_pos.x, player_pos.z)) < reach + Vector2(player_wide, player_long).length() * 0.5:
		return INF
	for o in _active:
		if o != d and not o.ghost and absf(o.pos.y - y) <= BODY_LEVEL_GAP \
				and q.distance_to(Vector2(o.pos.x, o.pos.z)) < reach + Vector2(o.size.x, o.length).length() * 0.5:
			return INF
	if trams != null and _tram_at_spawn(q, y):
		return INF
	return s


## The same ground circle the session tests, including on racers without a time plan.
func _in_finish_circle(d: Driver, p: Vector2) -> bool:
	var zone := d.finish_zone
	return zone.z > 0.0 and p.distance_squared_to(Vector2(zone.x, zone.y)) < zone.z * zone.z


## Enters a checked landing without restarting the driver or changing the active list.
func _replace_driver(d: Driver, e: int, lane: int, s: float) -> void:
	var run_red := d.run_red
	d.edge_visits[Vector2i(d.edge, e)] = true
	_way_clear(d)
	_line_drop(d)
	d.line_carry = Vector2.ZERO
	d.pass_t = 0.0
	d.off_v = 0.0
	d.swerve = 0.0
	d.swerve_now = 0.0
	d.shoulder = 0.0
	d.mistake_side = 0.0
	d.snow_slip = false
	d.doubt = false
	d.wrong_edge = -1
	_enter_edge(d, e, lane, s, true)
	d.prev_edge = -1
	d.run_red = run_red
	var dir := graph.direction(e, s)
	d.yaw = atan2(-dir.x, -dir.y)
	var p := graph.point_at(e, s, graph.lane_offset(e, lane))
	d.pos = Vector3(p.x, graph.height(e, s), p.y)
	_place(d)


## A racer stuck behind slower traffic moves to a freer lane of the same road. If
## there is none it waits, and after a while slips through, but only out of sight.
func _overtake(d: Driver, leader_gap: float, dt: float) -> void:
	d.squeeze -= dt
	if leader_gap > 14.0 or d.in_conn or graph.e_s1[d.edge] - d.s < 18.0:
		d.still = 0.0
		return
	if _change_lane(d, leader_gap + 10.0):
		return
	if d.v < 1.0:
		d.still += dt
		if d.still > 6.0 and not view_switch and not d.visible:
			d.squeeze = 2.5
			d.still = 0.0


## Racer mode: the gap (m) to the player's car along d's own way from the end of its street on:
## the junction curve it takes next (or is in), then RACE_LOOK m along the road it joins; INF when
## the car is not within 2.3 m of that way (the corridor a car on a road looks down, bent along
## the curve). Step 3 of the racer AI rebuild: looking straight ahead, a rival turning right stood
## for the player's car that waited at the mouth of the street opposite, and backed out of a free
## turn; and one behind the player's car lost it at the corner, sped up, and was stopped dead by
## the game on finding it again a metre ahead in the curve.
func _player_gap_in_curve(d: Driver) -> float:
	var pp := Vector2(player_pos.x, player_pos.z)
	var back := d.length * 0.5 + d.keep_gap
	# The metres to the curve's start (still on its street), and how far along the curve it is.
	var before := 0.0 if d.in_conn else maxf(graph.e_s1[d.edge] - d.s, 0.0)
	var t0 := d.cu / d.conn_len if d.in_conn else 0.0
	var rest := d.conn_len * (1.0 - t0)
	# The curve's point nearest the car, of one every 2 m or so (in the curve: from the next on,
	# a car beside or behind is not ahead). A race link's long curve: its next RACE_LOOK m only.
	var span := minf(rest, RACE_LOOK) if RaceCuts.is_link(d.conn) else rest
	var t1 := 1.0 if span >= rest else t0 + span / d.conn_len
	var n := clampi(ceili(span / 2.0), 2, 12)
	var near := 5.29
	var near_t := -1.0
	for k in range(1 if d.in_conn else 0, n + 1):
		var t := lerpf(t0, t1, float(k) / n)
		var dd := LaneGraph.bezier(d.conn, t).distance_squared_to(pp)
		if dd < near:
			near = dd
			near_t = t
	if near_t >= 0.0:
		if absf(player_pos.y - lerpf(d.conn_y0, d.conn_y1, near_t)) <= BODY_LEVEL_GAP:
			return before + (near_t - t0) * d.conn_len - back
		return INF
	if span < rest:
		return INF
	var last := d.conn.size() - 1
	var on := (d.conn[last] - d.conn[last - 1]).normalized()
	var rel := pp - d.conn[last]
	var along := rel.dot(on)
	if along > 0.0 and along < RACE_LOOK and absf(rel.cross(on)) < 2.3:
		var next := d.next_edge
		if absf(player_pos.y - graph.height(next, graph.project(next, pp))) <= BODY_LEVEL_GAP:
			return before + rest + along - back
	return INF


## Racer mode: a roll of the racer's own dice (`race_rng`; the traffic's for a driver without).
func _race_roll(d: Driver) -> float:
	return d.race_rng.randf() if d.race_rng != null else _rng.randf()


## The seconds a racer that holds `v` m/s along edge e expects to lose there to the town's
## traffic at `at_density` (RACE_STUCK above). With `caution` a street with no way past counts
## that much more again: the risk a careful racer sees in it (race_planner.gd).
static func race_delay(g: LaneGraph, e: int, v: float, at_density: float, caution := 0.0) -> float:
	if at_density <= 0.0:
		return 0.0
	var share: float = RACE_STUCK[2]
	if g.e_lanes[e] == 1:
		share = RACE_STUCK[1] if g.e_reverse[e] >= 0 else RACE_STUCK[0] * (1.0 + caution)
	var slower := maxf(1.0 / RACE_STUCK_SPEED - 1.0 / maxf(v, 1.0), 0.0)
	return at_density * (share * (g.e_s1[e] - g.e_s0[e]) * slower + RACE_STUCK_END + RACE_STUCK_LIGHTS * (g.e_stops[e].size() / 3))


## The town's traffic as a racer meets it in the band round the view: `density`, less where the
## view holds more road than MAX_CARS cars fill; 0 while no cars are spawning.
func race_density() -> float:
	if not spawning:
		return 0.0
	return minf(density, MAX_CARS / maxf(_slot_weight, 1.0))


## Racer mode: d is out of the band of town cars round the view (AWAY_* above).
func _away(d: Driver) -> bool:
	var l := _local(Vector2(d.pos.x, d.pos.z))
	return absf(l.x) > view_half.x + MARGIN + AWAY_ROOM or absf(l.y) > view_half.y + MARGIN + AWAY_ROOM


## Racer mode, out of the town's cars: the share of its speed d covers ground at this frame, and
## the debt it pays with the rest (none while it stands: a car that is not moving loses nothing
## by covering less ground).
func _away_pace(d: Driver, dt: float) -> float:
	if d.away_debt > 0.0 and not _away(d):
		d.away_debt = 0.0
	d.away_pace = move_toward(d.away_pace, AWAY_TAU / (AWAY_TAU + d.away_debt), AWAY_EASE * dt)
	if d.v > 2.0:
		d.away_debt = maxf(d.away_debt - (1.0 - d.away_pace) * dt, 0.0)
	return d.away_pace


## Racer mode: past slower traffic and the player's car. Start looking RACE_LOOK m back; a free
## lane of the same road first (as _overtake); else, from the lane by the centre line of a road
## with an oncoming one, out over it for a pass (`_pass_start`, driven by `_pass_drive`). Stuck
## still behind someone with no way past for RACE_KNOT_LAST s (a knot of cars in a junction
## box): it slips through.
func _race_overtake(d: Driver, leader_gap: float, player_gap: float, dt: float) -> void:
	if d.recovery != null and d.recovery.releasing:
		return
	d.squeeze -= dt
	d.lane_hold -= dt
	d.pass_wait -= dt
	if d.pass_t > 0.0:
		_pass_drive(d, dt)
		if d.pass_t > 0.0 or d.squeeze > 0.0:
			return
	# A chaser keeps its gap behind the player (it never passes or rams); a rival goes round.
	var ahead := leader_gap if d.chase else minf(leader_gap, player_gap)
	if ahead > RACE_LOOK:
		d.still = 0.0
		d.back_wait = 0.0
		return
	if Recovery.enabled(self, d) and d.recovery != null and d.recovery.age > 0.0:
		if d.v < 0.5 and d.recovery.allow_squeeze(self, d, ahead):
			d.squeeze = 2.0
			_trace(d, &"squeeze")
			return
		if not d.recovery.short_waits:
			return
	# Any free lane, even close to the junction (a racer slips out of a queue at the lights); in
	# the junction curve itself only the knot rule below (Zbyszek stood 22 s in one).
	if not d.in_conn:
		if d.lane_hold > 0.0 and d.v >= 1.0:
			return  # committed to the lane it has just moved to (stood still in it: look again)
		if _change_lane(d, ahead + 6.0, 4.0 if d.v < 3.0 else 12.0):
			d.lane_hold = RACE_LANE_HOLD
			return
		if _pass_start(d, d.race_block >= BLOCK_TIGHT and player_gap <= leader_gap):
			return
	if d.v < 1.0:
		d.still += dt
		if not d.chase and player_gap < 10.0 and player_gap <= leader_gap and Vector2(player_vel.x, player_vel.z).length_squared() < 1.0:
			# Boxed in behind the player's stopped car (no lane to pass in: both were tried above;
			# the race bench's two races that never finished). The player's car is no knot of cars
			# to slip through; a racer with a plan turns back after BOX_WAIT s of it (in a
			# junction's curve: backwards out of the curve).
			d.still = 0.0
			if d.plan != null and not d.held and d.stun <= 0.0 and not d.arrived:
				if _player_queues(d, player_gap):
					d.back_wait = 0.0  # the player's car waits in a queue: so does the racer
					return
				d.back_wait += dt
				if not Recovery.enabled(self, d) and d.back_wait > (BOX_WAIT if d.in_conn or graph.e_reverse[d.edge] < 0 else BOX_WAIT_PASS):
					d.back_wait = 0.0
					if _curve_back(d) if d.in_conn else _turn_back(d, false):
						return
					if not d.in_conn and d.shoulder == 0.0 and d.pass_t <= 0.0:
						# No way back: round the player's car, on the kerb's side unless it stands there.
						var way := graph.direction(d.edge, clampf(d.s, 0.0, graph.e_len[d.edge]))
						var side := Vector2(player_pos.x - d.pos.x, player_pos.z - d.pos.z).dot(RaceLine.right(way))
						d.shoulder = 1.0 if side <= 0.3 else -1.0
						d.shoulder_t = SHOULDER_MOST
						_trace(d, &"shoulder")
		else:
			d.back_wait = 0.0
		# A knot of cars in a junction box (headless runs: Janusz stood 20 s at the start behind
		# a town car that stood too): a racer slips through after RACE_KNOT_LAST s, seen or not.
		# A crazy driver (town traffic, no race to win) never slips through a queue.
		if d.still > d.race_knot and d.crazy == 0 and not Recovery.enabled(self, d):
			d.squeeze = 2.0
			_trace(d, &"squeeze")
			d.cross_ignore = 2.0
			_trace(d, &"cross_ignore")
			d.still = 0.0


## Racer mode: whether the player's car, standing `player_gap` m in front of racer d, only
## waits itself (QUEUE_GAP above): a car in front of it along d's way, or a light against it.
func _player_queues(d: Driver, player_gap: float) -> bool:
	# (The player's car from d's front: its tail at the gap and d's `keep_gap`, about 4.5 m long.)
	var nose := player_gap + d.keep_gap + 4.5
	if not d.in_conn:
		var red := _red_gap(d)
		if red > nose - 3.0 and red < nose + QUEUE_GAP:
			return true
	var fwd := Vector2(-sin(d.yaw), -cos(d.yaw))
	for o in _active:
		if o == d or o.ghost or o.parked or o.clip < 1.0 or absf(o.pos.y - player_pos.y) > 2.5:
			continue
		var rel := Vector2(o.pos.x - player_pos.x, o.pos.z - player_pos.z)
		var along := rel.dot(fwd)
		# (A car going its way, in its lane: not the oncoming one that stands beside it.)
		if along > 1.0 and along < QUEUE_GAP + (o.length + 4.5) * 0.5 and absf(rel.cross(fwd)) < 2.0 \
				and fwd.dot(Vector2(-sin(o.yaw), -cos(o.yaw))) > 0.5:
			return true
	return false


## Step 4b: the place on the ground `ahead` m further along driver d's way: its racing line, or
## its lane's line, the junction's curve and the lane it comes out in.
func _way_at(d: Driver, ahead: float) -> Vector2:
	if d.line != null:
		var x := minf(_line_x(d) + ahead, d.line.xl[d.line.xl.size() - 1])
		var i := d.line.seek(x, d.line_i)
		var p := d.line.point(x, i)
		return p + d.line.side(x, i) * d.line_dyn if d.line_dyn != 0.0 else p
	var e := d.edge
	if not d.in_conn:
		var left := graph.e_s1[e] - d.s
		if ahead <= left or d.next_edge < 0:
			return graph.point_at(e, minf(d.s + ahead, graph.e_len[e]), d.off)
		ahead -= left
	else:
		ahead += d.cu
	if ahead < d.conn_len:
		return LaneGraph.bezier(d.conn, ahead / d.conn_len)
	var f := d.next_edge
	var from: float = d.conn_end if d.conn_end >= 0.0 else graph.e_s0[f]
	return graph.point_at(f, minf(from + ahead - d.conn_len, graph.e_len[f]), graph.lane_offset(f, d.next_lane))


## Step 4b: the metres driver d has before racer r, who stands (heading `r_fwd`), is in its way:
## along d's own way, OUT_WAY stretches of CROSS_STEP m; INF when its way does not go through r.
func _way_gap(d: Driver, r: Driver, r_fwd: Vector2) -> float:
	var was := Vector2(d.pos.x, d.pos.z)
	var at := Vector2(r.pos.x, r.pos.z)
	for k in OUT_WAY:
		var p := _way_at(d, (k + 1) * CROSS_STEP)
		var mid := (was + p) * 0.5
		var dir := (p - was).normalized()
		was = p
		if k == 0 and (at - mid).dot(dir) < -CROSS_STEP * 0.5:
			continue
		if _sat(dir, d.length + CROSS_STEP, d.size.x + 0.6, r_fwd, r.length, r.size.x, at - mid):
			return maxf(k * CROSS_STEP - 1.0, 0.0)
	return INF


## Racer AI step 6b part 1b, the night club's pack: the metres racer d, about to leave its street
## by a shortcut, has to the tail of another racer with a plan that is ahead of it in another
## lane of the street and takes the same shortcut (INF: none), with `_merge_v` that car's speed.
## A shortcut is one car wide and is entered from any lane, and a racer does not see the cars of
## the lanes beside it as in its way (`_race_cross_look`): two of the club level in two lanes
## turned into the cut together and drove through each other, 8 to 10 times at the start of the
## bench's pack race on clear roads. Now the one behind (level: the higher slot) follows the
## other in. One racer with a plan alone meets none, so a race of one is as before.
func _merge_gap(d: Driver) -> float:
	var e := d.edge
	var best := INF
	for l in graph.e_lanes[e]:
		if l == d.lane:
			continue
		for q: Driver in _lane_cars[graph.e_lane0[e] + l]:
			if q.plan == null or q.in_conn or not q.on_cut or q.next_edge != d.next_edge or q.edge != e:
				continue
			if q.s < d.s or (q.s == d.s and q.slot > d.slot):
				continue
			var g := q.s - d.s - (q.length + d.length) * 0.5
			if g < best:
				best = g
				_merge_v = q.v
	return maxf(best, 0.3)


## Step 4b: racer d looks for a car that will be in its way at a junction (CROSS_* above): true
## when there is one, with `cross_gap` the metres it has to stop in. A car that stands in its way
## it steers round instead where it can (`swerve`, SWERVE_* above).
func _race_cross(d: Driver) -> bool:
	# (Every other frame: what it saw the frame before stands for one more, a third of a metre
	# at speed. The look is the dearest part of a racer's frame among the town's cars.)
	if (_tick + d.slot) & 1 == 1 and d.look_tick == _tick - 1:
		d.cross_gap = d.look_gap
		if d.look_seen:
			d.cross_v = 0.0
		return d.look_seen
	d.look_seen = _race_cross_look(d)
	d.look_gap = d.cross_gap
	d.look_tick = _tick
	return d.look_seen


## Step 4b: `_race_cross`'s look itself.
func _race_cross_look(d: Driver) -> bool:
	var e := d.edge
	var reach := minf(CROSS_SEE + d.v * CROSS_TIME, CROSS_FAR)
	d.cross_gap = INF
	if not d.in_conn and graph.e_s1[e] - d.s > reach and d.s - graph.e_s0[e] > PATH_EXIT:
		return false
	var here := Vector2(d.pos.x, d.pos.z)
	_rc_near.clear()
	for q in junction_cars:
		if q == d or absf(q.pos.y - d.pos.y) > 2.5 or (d.craft and q.craft):
			continue
		# Racer AI step 6b part 1b, the night club's pack (several racers with plans in one race;
		# never the test player's car, so a race of one is as before): another of them behind it
		# is not a car in its way, nor one still on the street it is turning out of, nor one less
		# far along the same junction's curve (each of those waits for it: who is first goes); one
		# ahead on a shortcut's curve is in its way, also from its own lane (the lane's metres do
		# not reach along a long curve). Before, two of the club onto one shortcut each stood for
		# the other, 0.3 m apart, until the knot rule let them through each other, and the next
		# drove into the one on the curve: 8 to 20 cars driven through at the start of the bench's
		# pack race.
		var mate: bool = d.plan != null and q.plan != null and not q.ghost
		if mate and ((q.pos.x - d.pos.x) * -sin(d.yaw) + (q.pos.z - d.pos.z) * -cos(d.yaw) < 0.0
				or (d.in_conn and not q.in_conn and q.edge == d.edge)
				or (d.in_conn and q.in_conn and d.cu / maxf(d.conn_len, 0.1) > q.cu / maxf(q.conn_len, 0.1))):
			continue
		var curve_ahead: bool = mate and q.on_cut and q.in_conn
		# The cars of its own lanes it follows by the lane (and those beside it on its street it
		# sees by their place); two curves into one lane are side by side until they meet.
		if q.reg == d.reg and not (d.in_conn and q.in_conn and d.lane != q.lane) and not curve_ahead:
			continue
		if not d.in_conn and ((q.reg == d.next_reg and not (q.in_conn and q.edge != e)) or (q.edge == e and not q.in_conn)) and not curve_ahead:
			continue
		var far := reach + q.v * CROSS_TIME + 8.0
		if Vector2(q.pos.x, q.pos.z).distance_squared_to(here) < far * far:
			_rc_near.append(q)
	if _rc_near.is_empty():
		return false
	# Its own way: the middle of each CROSS_STEP m of it, and its heading there.
	_rc_mid.clear()
	_rc_dir.clear()
	var was := here
	var along := CROSS_STEP
	while along <= reach:
		var p := _way_at(d, along)
		_rc_mid.append((was + p) * 0.5)
		_rc_dir.append((p - was).normalized())
		was = p
		along += CROSS_STEP
	var n := _rc_mid.size()
	var pace := maxf(d.v, 4.0)
	var slack := CROSS_SLACK
	if d.recovery != null and d.recovery.short_waits:
		slack *= clampf(d.race_cross_wait / RACE_CROSS_WAIT, 0.5, 1.0)
	# The first stretch of its way a car is in (n: none).
	var first := n
	var obstacle := 0
	# How far it has steered aside already (the stretches of its way have moved over with it), how
	# far it may (on a street: within its road; on its line through a junction: SWERVE_CURVE m;
	# not in a pass, not on a junction's curve without a line), and what it has to (m, + to the
	# right) for the cars that stand in its way, from which stretch on.
	var aside := d.swerve_now
	var room_r := 0.0
	var room_l := 0.0
	if d.pass_t <= 0.0:
		if d.in_conn:
			if d.line != null:
				# (On its line through a junction: within the street it comes out in.)
				var f := d.next_edge
				var over := (graph.e_lw[f] - d.size.x) * 0.5 + SWERVE_OVER
				room_r = maxf(graph.lane_offset(f, graph.e_lanes[f] - 1) + over - graph.lane_offset(f, d.next_lane), SWERVE_CURVE)
				room_l = maxf(graph.lane_offset(f, d.next_lane) - graph.lane_offset(f, 0) + over, SWERVE_CURVE)
		else:
			var edge := (graph.e_lw[e] - d.size.x) * 0.5 + SWERVE_OVER
			room_r = maxf(graph.lane_offset(e, graph.e_lanes[e] - 1) + edge - d.off_target, 0.0)
			room_l = maxf(d.off_target - graph.lane_offset(e, 0) + edge, 0.0)
	var swerve := 0.0
	var swerve_from := n
	var swerve_obstacle := 0
	# Its own body on a stretch: the stretch longer, a margin wider (and the 0.15 m `_sat` lets
	# two bodies overlap).
	var p_long := d.length + CROSS_STEP
	var p_wide := d.size.x + 2.0 * PATH_MARGIN + 0.3
	for q in _rc_near:
		var qf := Vector2(-sin(q.yaw), -cos(q.yaw))
		var qp := Vector2(q.pos.x, q.pos.z)
		var stands := q.v <= 0.5
		# The other car's way, a place every CROSS_STEP m (standing: where it is), and its body
		# there: longer by the metres it makes in CROSS_SLACK s either way.
		_rc_at.clear()
		_rc_at.append(qp)
		if not stands:
			var span := q.v * (reach / pace + slack) + CROSS_STEP
			var at := CROSS_STEP
			while at < span + CROSS_STEP:
				_rc_at.append(_way_at(q, at))
				at += CROSS_STEP
		var q_long := q.length + 2.0 * q.v * slack
		for k in mini(first, n):
			var dir := _rc_dir[k]
			var q_at := qp
			var q_dir := qf
			if not stands:
				# Where the other car is when d's middle is on this stretch.
				var gone := q.v * (k + 0.5) * CROSS_STEP / pace / CROSS_STEP
				var j := mini(int(gone), _rc_at.size() - 2)
				q_at = _rc_at[j].lerp(_rc_at[j + 1], clampf(gone - j, 0.0, 1.0))
				if _rc_at[j + 1].distance_squared_to(_rc_at[j]) > 0.01:
					q_dir = (_rc_at[j + 1] - _rc_at[j]).normalized()
			var rel := q_at - _rc_mid[k]
			# (Not a car whose middle it has passed already.)
			if rel.length_squared() > 196.0 or (k == 0 and rel.dot(dir) < -CROSS_STEP * 0.5):
				continue
			var in_way := _sat(dir, p_long, p_wide, q_dir, q_long, q.size.x, rel)
			if stands and (room_r > 0.0 or room_l > 0.0):
				# A car that stands: round it, on the side its middle is not (all across d's way
				# as it would be had it not steered aside yet: it holds the way round until it is
				# past), or where there is more room.
				var right := RaceLine.right(dir)
				if not in_way and (aside == 0.0 or not _sat(dir, p_long, p_wide, q_dir, q_long, q.size.x, rel + right * aside)):
					continue
				var across := -rel.cross(dir) + aside
				var away := -signf(across) if absf(across) > 0.3 else (1.0 if room_r >= room_l else -1.0)
				if swerve != 0.0:
					away = signf(swerve)
				var most := room_r if away > 0.0 else room_l
				var need := 0.0
				var step := maxf(absf(swerve), 0.3)
				while step <= most + 0.01:
					if not _sat(dir, p_long, p_wide, q_dir, q_long, q.size.x, rel - right * (away * step - aside)):
						need = away * step
						break
					step += 0.3
				if need != 0.0:
					swerve = need
					if k < swerve_from:
						swerve_from = k
						swerve_obstacle = q.get_instance_id()
					continue
			if in_way:
				first = k
				obstacle = q.get_instance_id()
				break
	if swerve != 0.0:
		# The way round must be free of every car that stands there too, as far as it sees.
		var ok := true
		for q in _rc_near:
			if q.v > 0.5:
				continue
			var qf := Vector2(-sin(q.yaw), -cos(q.yaw))
			var qp := Vector2(q.pos.x, q.pos.z)
			for k in mini(first, n):
				var rel := qp - _rc_mid[k]
				if rel.length_squared() < 196.0 and _sat(_rc_dir[k], p_long, p_wide, qf, q.length, q.size.x, rel - RaceLine.right(_rc_dir[k]) * (swerve - aside)):
					ok = false
					break
			if not ok:
				break
		if ok:
			d.swerve = swerve
			d.swerve_t = SWERVE_HOLD
		elif swerve_from < first:
			first = swerve_from  # no way round: that car is in its way
			obstacle = swerve_obstacle
	if first >= n:
		return false
	# (Never nearer than a car's brakes can answer: no dead stop for a car seen late.)
	d.cross_gap = maxf(first * CROSS_STEP - d.length * 0.5 - CROSS_KEEP, 0.3)
	d.cross_v = 0.0
	d.look_distance = (first + 0.5) * CROSS_STEP
	d.look_obstacle = obstacle
	return true


## Step 4b: how far right of edge e's centreline the ground point p lies, taken at station s.
func _lat_at(e: int, s: float, p: Vector2) -> float:
	var at := clampf(s, 0.0, graph.e_len[e])
	var i := graph.seek(e, at, graph.e_first[e])
	return (p - graph.point(e, at, 0.0, i)).dot(RaceLine.right((graph.pts[i + 1] - graph.pts[i]).normalized()))


## Step 4b: where car o of edge e's lanes is across that road (m right of its centreline): a car
## on the lane's rail by its offset, a racer on its line by where it is on the ground.
func _lat_of(o: Driver, e: int) -> float:
	if o.line == null and not o.in_conn and o.edge == e:
		return o.off
	return _lat_at(e, o.ls, Vector2(o.pos.x, o.pos.z))


## Step 4b: the car in racer d's way on its street (`_rg_gap`, `_rg_v`, `_rg_parked`): the nearest
## one ahead in any lane of the road whose body overlaps d's across the road, anywhere from where
## d is (`lat`, m right of the centreline) to where it is moving over to (`lat_to`); and, as soon
## as that reaches over the centre line, the oncoming car it would meet within OUT_MEET s (further
## off, a pass under way has its plan and is not braked for it).
func _race_gap(d: Driver, lat: float, lat_to: float) -> void:
	_rg_gap = INF
	_rg_v = 0.0
	_rg_parked = false
	_rg_lead = null
	var e := d.edge
	var half := d.size.x * 0.5 + BESIDE_GAP
	var lo := minf(lat, lat_to) - half
	var hi := maxf(lat, lat_to) + half
	var lane0 := graph.e_lane0[e]
	for k in graph.e_lanes[e]:
		for o: Driver in _lane_cars[lane0 + k]:
			if o == d or o.ls <= d.ls or (d.craft and o.craft):
				continue
			var g: float = o.ls - d.ls - (o.length + d.length) * 0.5
			if g >= _rg_gap:
				continue
			if o.parked and k == d.lane and d.pass_t <= 0.0:
				pass  # (a wreck that shuts its lane, wherever its body lies)
			else:
				var ol := _lat_of(o, e)
				if ol + o.size.x * 0.5 <= lo or ol - o.size.x * 0.5 >= hi:
					continue
				# (A car alongside, where d is moving over to: not in its way, it cannot move
				# over yet, `_side_room`. Counted, the two stood beside each other for good.)
				if g < 0.0 and absf(ol - lat) >= (d.size.x + o.size.x) * 0.5 - SIDE_RUB:
					continue
			_rg_gap = g
			_rg_v = o.v
			_rg_lead = o
			_rg_parked = o.parked
	var rev := graph.e_reverse[e]
	if rev < 0 or lo >= graph.lane_offset(e, 0) - graph.e_lw[e] * 0.5:
		return
	var at := graph.e_len[e] - d.s
	# (Out there with no pass under way, or falling back from one: it brakes in time to stand.)
	var far := 4.0 if d.pass_t > 0.0 and not d.pass_back else 4.0 + d.v * d.v / (2.0 * SPAWN_BRAKE)
	for k in graph.e_lanes[rev]:
		for o: Driver in _lane_cars[graph.e_lane0[rev] + k]:
			var dd: float = at - o.ls
			if dd <= 0.0:
				continue
			var g: float = dd - (o.length + d.length) * 0.5
			if g >= _rg_gap or g > (d.v + o.v) * OUT_MEET + far:
				continue
			var ol := _lat_at(e, graph.e_len[e] - o.ls, Vector2(o.pos.x, o.pos.z))
			if ol + o.size.x * 0.5 <= lo or ol - o.size.x * 0.5 >= hi:
				continue
			_rg_gap = g
			_rg_v = -o.v
			_rg_lead = o
			_rg_parked = false


## Step 4b: how far racer d may move over towards offset `to` this frame: not into a car that is
## alongside (within a metre of overlapping it along the road; SIDE_CLEAR m kept between the
## bodies, and away from one that is nearer than that): the cars of its road's lanes, the
## oncoming cars it is about to meet, the player's car. Between two such cars: the middle.
func _side_room(d: Driver, lat: float, to: float) -> float:
	var e := d.edge
	# (Its offset counts from its lane's line; its racing line lies `dev` m beside that.)
	var dev := lat - d.off
	_sr_lo = -INF
	_sr_hi = INF
	var lane0 := graph.e_lane0[e]
	for k in graph.e_lanes[e]:
		for o: Driver in _lane_cars[lane0 + k]:
			if o != d and absf(o.ls - d.ls) < (o.length + d.length) * 0.5 + 1.0 and not (d.craft and o.craft):
				_side_limit(d, _lat_of(o, e) - dev, o.size.x)
	var rev := graph.e_reverse[e]
	if rev >= 0 and minf(to, d.off) + dev - d.size.x * 0.5 < graph.lane_offset(e, 0) - graph.e_lw[e] * 0.5:
		var at := graph.e_len[e] - d.s
		for k in graph.e_lanes[rev]:
			for o: Driver in _lane_cars[graph.e_lane0[rev] + k]:
				var dd: float = at - o.ls
				if dd > -(o.length + d.length) * 0.5 - 1.0 and dd < (o.length + d.length) * 0.5 + 1.0 + (d.v + o.v) * 0.4:
					_side_limit(d, _lat_at(e, graph.e_len[e] - o.ls, Vector2(o.pos.x, o.pos.z)) - dev, o.size.x)
	if _player_on_level(d) and not d.craft:
		var rel := Vector2(player_pos.x - d.pos.x, player_pos.z - d.pos.z)
		if rel.length_squared() < 100.0:
			var way := graph.direction(e, minf(d.s, graph.e_len[e]))
			if absf(rel.dot(way)) < (player_long + d.length) * 0.5 + 1.0:
				_side_limit(d, d.off + rel.dot(RaceLine.right(way)), player_wide)
	if _sr_lo > _sr_hi:
		return (_sr_lo + _sr_hi) * 0.5
	return clampf(to, _sr_lo, _sr_hi)


## Step 4b: a car `wide` m wide alongside racer d at offset `at` bounds how far d may be to that
## side (`_sr_lo`, `_sr_hi`): SIDE_CLEAR m between the bodies.
func _side_limit(d: Driver, at: float, wide: float) -> void:
	var room := (d.size.x + wide) * 0.5 + SIDE_CLEAR
	if at >= d.off:
		_sr_hi = minf(_sr_hi, at - room)
	else:
		_sr_lo = maxf(_sr_lo, at + room)


## Step 4b: racer d moves over from `at` towards `to` (m across its way) as a car does (SIDE_*
## above): its sideways speed builds up at SIDE_ACCEL m/s² and falls off again in time to end at
## `to`. Returns where it is after this frame.
func _side_step(d: Driver, at: float, to: float, dt: float) -> float:
	var err := to - at
	if absf(err) < 0.005 and absf(d.off_v) < SIDE_ACCEL * dt * 2.0:
		d.off_v = 0.0
		return to
	var most := minf(SIDE_SPEED, SIDE_SLOPE * d.v)
	if d.shoulder != 0.0:
		most = maxf(most, SHOULDER_SIDE)
	# (The speed it can still stop from at `to`, with a little in hand for the frame's step.)
	var want := signf(err) * minf(most, sqrt(1.6 * SIDE_ACCEL * absf(err)))
	d.off_v = move_toward(d.off_v, want, SIDE_ACCEL * dt)
	var step := d.off_v * dt
	if step * err > 0.0 and absf(step) >= absf(err):
		d.off_v = 0.0
		return to
	return at + step


## Step 6b part 2: the player's car, at `rel` from driver d on its street, is on d's own
## carriageway ahead of it (between the outer edges of its lanes, a little margin either side).
func _on_carriageway(d: Driver, rel: Vector2) -> bool:
	if d.in_conn:
		return false
	var e := d.edge
	var way := graph.direction(e, clampf(d.s, 0.0, graph.e_len[e]))
	var al := rel.dot(way)
	if al <= 0.0:
		return false
	var lat := _lat_at(e, d.s + al, Vector2(player_pos.x, player_pos.z))
	var a := graph.lane_offset(e, 0)
	var b := graph.lane_offset(e, graph.e_lanes[e] - 1)
	var half := graph.e_lw[e] * 0.5 + 0.5
	return lat > minf(a, b) - half and lat < maxf(a, b) + half


## Catch-up (race_session.gd CATCH_*): the most a boosted racer drives (m/s; 151 km/h).
const RACE_BOOST_TOP := 42.0


## Catch-up (race_session.gd CATCH_*): racer d's straight speed `v` (m/s) times its boost, up to
## RACE_BOOST_TOP (never down: a road that is already faster keeps its speed).
static func boosted(d, v: float) -> float:
	if d.race_boost <= 1.0:
		return v
	return minf(v * d.race_boost, maxf(v, RACE_BOOST_TOP))


## Step 4b: the speed racer d would drive its street at with nobody in its way (m/s).
func _race_top(d: Driver) -> float:
	var e := d.edge
	if d.v_cap > 0.0:
		return d.v_cap
	if d.race_top <= 0.0:
		return graph.e_speed[e] * d.speed_factor
	var top := boosted(d, minf(d.race_top, RACE_CLASS_TOP[graph.e_class[e]]) * d.race_share * d.race_effort)
	if d.crazy > 0:
		top = minf(top, graph.e_speed[e] * CRAZY_OVER[d.crazy])
	return top


## Step 4b: the cars a pass by racer d has to do with (`_pl_rear`, `_pl_front`, `_pl_v`, in order
## along the lane): those of its street's lane by the centre line whose nose is beyond station
## `from` of that lane, and the player's car when it is in that lane (a chaser's quarry is not a
## car to pass).
func _pass_cars(d: Driver, from: float) -> void:
	_pl_rear.clear()
	_pl_front.clear()
	_pl_v.clear()
	var e := d.edge
	for o: Driver in _lane_cars[graph.e_lane0[e]]:
		if o != d and o.ls + o.length * 0.5 > from:
			_pass_add(o.ls - o.length * 0.5, o.ls + o.length * 0.5, o.v)
	if player_on_road and not d.ghost and not d.chase:
		var rel := Vector2(player_pos.x - d.pos.x, player_pos.z - d.pos.z)
		if rel.length_squared() < 3600.0:
			var way := graph.direction(e, minf(d.s, graph.e_len[e]))
			var along := rel.dot(way)
			var at := d.ls + along
			if at + player_long * 0.5 > from \
					and absf(_lat_at(e, d.s + along, Vector2(player_pos.x, player_pos.z)) - graph.lane_offset(e, 0)) < graph.e_lw[e] * 0.5 + 0.5 \
					and _player_level_ahead(d, along):
				_pass_add(at - player_long * 0.5, at + player_long * 0.5, maxf(0.0, Vector2(player_vel.x, player_vel.z).dot(way)))


func _pass_add(rear: float, front: float, v: float) -> void:
	var i := _pl_rear.size()
	_pl_rear.append(rear)
	_pl_front.append(front)
	_pl_v.append(v)
	while i > 0 and _pl_rear[i - 1] > rear:
		_pl_rear[i] = _pl_rear[i - 1]
		_pl_front[i] = _pl_front[i - 1]
		_pl_v[i] = _pl_v[i - 1]
		i -= 1
	_pl_rear[i] = rear
	_pl_front[i] = front
	_pl_v[i] = v


## Step 4b: whether racer d's way on turns right at the end of its street (across the front of
## the cars it would have passed on their left).
func _turns_right(d: Driver) -> bool:
	if d.next_edge < 0:
		return false
	var a := graph.direction(d.edge, graph.e_s1[d.edge])
	var b := graph.direction(d.next_edge, graph.e_s0[d.next_edge])
	return b.dot(RaceLine.right(a)) > 0.3


## Step 4b: whether racer d may pass a row of cars (the fastest at `slowest` m/s) all the way to
## the junction: a standing queue, by a racer on a line that runs the lights and does not turn
## right there across the queue's front.
func _pass_to_end(d: Driver, slowest: float) -> bool:
	return d.line != null and d.run_red and slowest <= PASS_QUEUE and d.next_edge >= 0 and not _turns_right(d)


## Step 4b: the pass racer d would make from here by the cars of `_pass_cars` (PASS_* above): the
## metres (`_pp_x`) and seconds (`_pp_t`) until its tail is PASS_IN m (cutting in: PASS_IN_TIGHT)
## past the nose of the last car of the row in front of it, the row ending at the first gap long
## enough to come back into. It speeds up by its own pull to the street's speed and no faster
## than its line allows on the way. False when there is no such pass: longer than PASS_MOST s, a
## bend of its line in it, or the junction first; but a standing queue up to the junction is
## passed to the junction (the whole street left), by a racer on a line that runs the lights and
## does not turn right there.
func _pass_plan(d: Driver, tight: bool) -> bool:
	var n := _pl_rear.size()
	if n == 0:
		return false
	var e := d.edge
	var i := 0
	var slowest := _pl_v[0]
	while i + 1 < n and _pl_rear[i + 1] - _pl_front[i] < PASS_SLOT + 0.5 * maxf(d.v - _pl_v[i + 1], 0.0):
		i += 1
		slowest = maxf(slowest, _pl_v[i])
	var u := _pl_v[i]
	var need := _pl_front[i] + (PASS_IN_TIGHT if tight else PASS_IN) - (d.ls - d.length * 0.5)
	var left := graph.e_s1[e] - d.s
	var top := _race_top(d)
	var v := d.v
	var rel := 0.0
	var x := 0.0
	var t := 0.0
	var li := d.line_i
	var lx := _line_x(d) if d.line != null else 0.0
	var to_end := false
	var bend := false
	while true:
		if not to_end and rel >= need:
			if not bend:
				break
			# (Past the row inside the junction's own bend: on to the junction, if it may.)
			if not _pass_to_end(d, slowest):
				return false
			to_end = true
		if to_end and x >= left:
			break
		if t >= PASS_MOST:
			return false
		# (The racer's own pull: on the shared curve, pull_curve.gd, when armed on it.)
		var pull := PullCurve.pull(d.race_accel, d.race_p, v, d.race_top * d.race_boost) if d.race_p > 0.0 and d.race_top > 0.0 \
				else d.race_accel * (1.0 - pow(minf(v / maxf(top, 0.1), 1.0), 4.0))
		v = minf(v + pull * PASS_STEP, top)
		if d.line != null and lx + x < d.line.xl[d.line.xl.size() - 1]:
			li = d.line.seek(lx + x, li)
			v = minf(v, maxf(d.line.speed(lx + x, li), 1.0))
			# (A bend of its line on the way: no pass, but for a queue passed to the junction,
			# where the bend is the junction's own and the line's speed there is kept.)
			if x < left and v * v * maxf(d.line.turn[li], d.line.turn[li + 1]) / RaceLine.RUN > LINE_BUSY * d.line_grip:
				bend = true
		rel += (v - u) * PASS_STEP
		x += v * PASS_STEP
		t += PASS_STEP
		if not to_end and x > left - PASS_END:
			if not _pass_to_end(d, slowest):
				return false
			to_end = true
	_pp_x = minf(x, left) if to_end else x
	_pp_t = t
	return true


## Step 4b: whether the oncoming lanes a pass by racer d is driven in are clear for the x m and
## t s it takes: no oncoming car nearer than those metres, the metres it comes itself meanwhile
## and while d moves back over (RACE_PASS_BACK s), and `margin` m. A careful racer (`race_dare`
## over 1) counts the oncoming car's metres that many times over, so it waits for a longer gap;
## a daring one gets no discount on them, because the gap it needs is physics, not nerve.
func _oncoming_clear(d: Driver, x: float, t: float, margin: float) -> bool:
	var care := maxf(d.race_dare, 1.0)
	var e := d.edge
	var rev := graph.e_reverse[e]
	var at := graph.e_len[e] - d.s
	var mind := _pass_lanes(e, rev, d.s, graph.lane_offset(e, 0) - graph.e_lw[e] * 0.9)
	for k in graph.e_lanes[rev]:
		if mind[k] == 0:
			continue
		for o: Driver in _lane_cars[graph.e_lane0[rev] + k]:
			var dd: float = at - o.ls
			if dd > -8.0 and dd - (o.length + d.length) * 0.5 < x + o.v * (t + RACE_PASS_BACK) * care + margin:
				return false
	return true


## Step 4b: racer d goes out over the centre line for a pass, if it is behind a slower car in the
## lane by the centre line, near enough that it is out as it gets there, the pass can be made
## (`_pass_plan`) and the oncoming lane is clear for it (`_oncoming_clear`).
func _pass_start(d: Driver, tight: bool) -> bool:
	var e := d.edge
	if d.lane != 0 or d.pass_wait > 0.0 or graph.e_reverse[e] < 0 or graph.e_s1[e] - d.s < PASS_LEAST or _line_busy(d):
		return false
	var front := d.ls + d.length * 0.5
	_pass_cars(d, front - 0.5)
	if _pl_rear.is_empty() or _pl_v[0] > _race_top(d) - 2.0:
		return false
	if _pl_rear[0] - front > maxf(d.v + 10.0, (d.v - _pl_v[0]) * 2.5 + 6.0):
		return false
	if not _pass_plan(d, tight) or not _oncoming_clear(d, _pp_x, _pp_t, PASS_MARGIN * d.race_dare):
		return false
	var pass_off := graph.lane_offset(e, 0) - graph.e_lw[e] * 0.9
	if _lane_moves.owner_count > 0:
		var rev := graph.e_reverse[e]
		var end := graph.e_len[e] - d.s
		var margin := d.length * 0.5 + PASS_MARGIN
		if not _lane_moves.claims_clear(e, 0, 0, Vector2(d.s - margin, d.s + _pp_x + margin), d) \
				or not _lane_moves.claims_clear(rev, 0, 0, Vector2(end - _pp_x - margin, end + margin), d):
			return false
	if _lane_moves.has_near_occupants() and not _lane_moves.non_lane_clear(self, d, pass_off,
			0.0, absf(d.off - pass_off) / SIDE_SPEED, _pp_t + RACE_PASS_BACK, false):
		return false
	d.pass_t = _pp_t
	d.pass_off = pass_off
	d.pass_tight = tight
	d.pass_by = false
	d.pass_back = false
	d.pass_cap = INF
	d.race_passes += 1
	return true


## Step 4b: a frame of racer d's pass (PASS_* above): back into its lane when there is room before
## the next car; on past the next car too while the plan from here holds; given up when it does
## not.
func _pass_drive(d: Driver, dt: float) -> void:
	if d.in_conn:
		_pass_end(d, 0.0)  # (the junction's curve brings it back to its lane)
		return
	if d.v < 1.0:
		# Standing out there (it gave the pass up beside a queue that stands): the last resort.
		d.still += dt
		if Recovery.enabled(self, d) and d.recovery != null and d.recovery.can_end_pass(self, d):
			_pass_end(d, PASS_WAIT)
			return
		if Recovery.enabled(self, d) and d.recovery != null and d.recovery.allow_squeeze(self, d, _rg_gap):
			_pass_end(d, 0.0)
			d.squeeze = 2.0
			_trace(d, &"squeeze")
			return
		if d.still > d.race_knot and d.crazy == 0 and not Recovery.enabled(self, d):
			_pass_end(d, 0.0)
			d.squeeze = 2.0
			_trace(d, &"squeeze")
			d.cross_ignore = 2.0
			_trace(d, &"cross_ignore")
			d.still = 0.0
			return
	else:
		d.still = 0.0
	var e := d.edge
	var rear := d.ls - d.length * 0.5
	var front := d.ls + d.length * 0.5
	_pass_cars(d, rear - (PASS_IN_TIGHT if d.pass_tight else PASS_IN))
	if _pl_rear.is_empty():
		_pass_end(d, 0.0)
		return
	var room := _pl_rear[0] - front
	if room < 1.0:
		d.pass_by = true
	elif d.pass_by and room > clampf((d.v - _pl_v[0]) * 1.2, 4.0, 30.0):
		_pass_end(d, 0.0)  # past a car, and room before the next one: back in
		return
	# A racer without a line has no way through the junction beside its lane: back in before it.
	if (d.line != null or graph.e_s1[e] - d.s > 12.0) and _pass_plan(d, d.pass_tight) and _oncoming_clear(d, _pp_x, _pp_t, PASS_KEEP * d.race_dare):
		d.pass_t = maxf(_pp_t, 0.05)
		d.pass_cap = INF
		d.pass_back = false
		return
	# Given up.
	d.pass_t = 0.05
	if room >= 1.0:
		_pass_end(d, PASS_WAIT)  # behind that car: back in behind it
	elif rear > (_pl_rear[0] + _pl_front[0]) * 0.5 - 1.0:
		# Its tail is past that car's middle: on past this one car, no faster than the next.
		d.pass_cap = maxf(_pl_v[1], _pl_v[0] + 2.0) if _pl_rear.size() > 1 and _pl_rear[1] - front < 12.0 else INF
	else:
		d.pass_cap = maxf(_pl_v[0] - PASS_FALL, 0.0)
		d.pass_back = true


func _pass_end(d: Driver, wait: float) -> void:
	d.pass_t = 0.0
	d.pass_back = false
	d.pass_cap = INF
	d.pass_wait = wait


## Racer mode: the lanes of the oncoming road `rev` that a pass over the centre line of edge e
## minds at station s (1 each), driven `out` m beside e's line: those whose own line lies within
## RACE_PASS_BESIDE m of the pass's. Every lane where none does: the oncoming road is no
## neighbour there (another carriageway between the same two junctions), and the rule is as it
## was.
func _pass_lanes(e: int, rev: int, s: float, out: float) -> PackedByteArray:
	var n := graph.e_lanes[rev]
	var mind := PackedByteArray()
	mind.resize(n)
	if n > 1:
		var here := graph.point_at(e, s, out)
		var across := RaceLine.right(graph.direction(e, s))
		var at := graph.e_len[e] - s
		var any := false
		for k in n:
			if absf((graph.point_at(rev, at, graph.lane_offset(rev, k)) - here).dot(across)) < RACE_PASS_BESIDE:
				mind[k] = 1
				any = true
		if any:
			return mind
	mind.fill(1)
	return mind


## Moves to the neighbouring lane with the most room ahead (more than `room`
## metres, nobody alongside), if the road has one. The car slides across.
func _change_lane(d: Driver, room_needed: float, near := 18.0) -> bool:
	if steady_buses and d.kind == Kind.BUS and not d.lights:
		return false
	var e := d.edge
	if d.in_conn or _line_busy(d):
		return false
	if Manners.LaneMoves.uses_lane_reservation(self, d):
		return _lane_moves.request(self, d, Manners.MoveReason.BLOCKED, -1, room_needed)
	if graph.e_s1[e] - d.s < near or not Manners.known_kind(d.kind) or d.move_state != Manners.Move.FOLLOW:
		return false
	var best := -1
	var best_room := room_needed
	for k in range(maxi(d.lane - 1, 0), mini(d.lane + 1, graph.e_lanes[e] - 1) + 1):
		if k == d.lane:
			continue
		var room := 60.0
		for o in _lane_cars[graph.e_lane0[e] + k]:
			if o != d and o.ls > d.ls - (o.length + d.length) * 0.5 - 4.0:
				room = minf(room, o.ls - d.ls - (o.length + d.length) * 0.5)
		if player_on_road and absf(player_pos.y - d.pos.y) <= BODY_LEVEL_GAP:
			# A clear start (F 2026-12-14): the player's car in lane k is a car there too (a crazy
			# van moved over into the lane of the standing player's car and stood half across both).
			var at := clampf(d.s, graph.e_s0[e], graph.e_s1[e])
			var way := graph.direction(e, at)
			var rel := Vector2(player_pos.x, player_pos.z) - graph.point_at(e, at, graph.lane_offset(e, k))
			if absf(rel.cross(way)) < graph.e_lw[e] * 0.5 + player_wide * 0.5:
				var al := rel.dot(way)
				# One coming up from behind is there by the end of the slide: look back as far as
				# it closes in that time.
				var closing := maxf(Vector2(player_vel.x, player_vel.z).dot(way) - d.v, 0.0) \
						* graph.e_lw[e] / TOWN_LANE_SPEED
				if al > -(player_long + d.length) * 0.5 - 4.0 - closing:
					room = minf(room, al - player_tow - (player_long + d.length) * 0.5)
					if Vector2(player_vel.x, player_vel.z).length_squared() < STANDING_V * STANDING_V and al < BEHIND_CLEAR:
						room = 0.0  # nor into the lane of a standing car not far ahead
		var off := graph.lane_offset(e, k)
		if room > best_room and lateral_occupancy_clear(d, k, off, absf(d.off - off) / TOWN_LANE_SPEED, false):
			best_room = room
			best = k
	if best < 0:
		return false
	d.off_target = graph.lane_offset(e, best)
	_commit_lane(d, best, false)
	return true


## Both policies keep the chosen road. The reservation calls this at centre crossing.
func _commit_lane(d: Driver, lane: int, siren: bool) -> void:
	var chosen_exit := d.next_edge
	var chosen_turn_speed := d.v_turn
	if d.obstruction_reason != Manners.Obstruction.NONE:
		Manners.clear_obstruction(d)
	else:
		d.blocked = 0.0
	d.lane = lane
	_register(d, graph.e_lane0[d.edge] + lane)
	if d.move_reservation < 0:
		Manners.note_lane_mover(self, d)
	_bind_next_lane(d, chosen_exit)
	if racing_mode(d) and not d.on_cut:
		d.v_turn = chosen_turn_speed
	if lined(d) and not d.cut_pending:
		_line_build(d)
	if d.next_edge != chosen_exit:
		route_rerolls_from_lane_change += 1
	if census_lane_change.is_valid():
		census_lane_change.call(d, siren)


# --- turning back at a blocked street (BACK_* above) ---------------------------------------------

## Turning back: a parked car stands within WALL_SPAN m of s in lane `lane_id`.
func _parked_at(lane_id: int, s: float) -> bool:
	for o in _lane_cars[lane_id]:
		if o.parked and absf(o.ls - s) < WALL_SPAN:
			return true
	return false


## Turning back: whether the road is walled at s on edge e: a parked car there in every lane of
## e and of the oncoming road (a wreck that leaves a lane or the oncoming side free is passed).
func _walled(e: int, s: float) -> bool:
	for k in graph.e_lanes[e]:
		if not _parked_at(graph.e_lane0[e] + k, s):
			return false
	var rev := graph.e_reverse[e]
	if rev >= 0:
		for k in graph.e_lanes[rev]:
			if not _parked_at(graph.e_lane0[rev] + k, graph.e_len[e] - s):
				return false
	return true


## Turning back: racer d has found its street blocked (`both`: the oncoming road as well, a
## wall): its plan shuts the street and searches again, and it stops to turn round. False when
## it has turned back here before (a wall: the knot rule takes it through; boxed by the player's
## car: after BACK_TRIES turns in the race).
func _turn_back(d: Driver, both: bool, boundary := false) -> bool:
	var e := d.edge
	var rev := graph.e_reverse[e]
	var news := false
	if boundary:
		_avoid_edge_exit(d)
		if rev >= 0 and (graph.e_open[rev] + d.length >= minf(graph.e_shut[rev], graph.e_s1[rev])
				or graph.e_len[e] - d.s > graph.e_shut[rev] - d.length * 0.5
				or d.edge_exits.has(rev) or (d.plan != null and d.plan.shut.has(rev))):
			rev = -1
	else:
		var shut := PackedInt32Array([e])
		if both and rev >= 0:
			shut.append(rev)
		news = d.plan.block(shut)
		if not news and (both or d.turns_back >= BACK_TRIES):
			return false
	var landing := _back_road(d, rev, boundary)
	if boundary and landing.x < 0:
		return false
	_begin_turn_back(d, landing)
	if news:
		turned_back.emit(d)
	return true


func _back_road(d: Driver, rev: int, boundary: bool) -> Vector2i:
	# Where it comes out: the oncoming road, the road it came by, or the best-aligned road
	# into the junction behind. A closure can make the oncoming side unavailable.
	var e := d.edge
	var landing := Vector2i(rev, 0)
	if rev < 0:
		var prev := d.prev_edge
		if prev >= 0 and prev != e and graph.e_b[prev] == graph.e_a[e] \
				and (not boundary or _boundary_back_road(d, prev)):
			landing = Vector2i(prev, clampi(d.prev_lane, 0, graph.e_lanes[prev] - 1))
		if landing.x < 0:
			var best_fit := -INF
			var here := graph.direction(e, graph.e_s0[e])
			for f in graph.node_in[graph.e_a[e]]:
				if f == e or (boundary and not _boundary_back_road(d, f)):
					continue
				var fit := here.dot(graph.direction(f, graph.e_s1[f]))
				# Prefer a street whose upstream junction offers a reachable way on.
				if boundary and not d.route.is_empty() and d.route[graph.e_a[f]] < INF:
					fit += 3.0
				if fit > best_fit:
					best_fit = fit
					landing = Vector2i(f, mini(d.lane, graph.e_lanes[f] - 1))
	return landing


func _begin_turn_back(d: Driver, landing: Vector2i) -> void:
	RaceCommit.back_out(d, landing.x)
	d.back_edge = landing.x
	d.back_lane = landing.y
	d.back = BACK_STOP
	d.back_wait = 0.0
	d.back_v = 0.0
	d.squeeze = 0.0
	d.pass_t = 0.0
	d.block_t = 0.0
	d.plan_edge = -1
	d.wrong_edge = -1
	_way_clear(d)
	_line_drop(d)
	d.turns_back += 1


## Recovery backs along usable roads and cannot circle through a failed departure again.
func _boundary_back_road(d: Driver, e: int) -> bool:
	return graph.e_shut[e] == INF and not d.edge_exits.has(e) and (d.plan == null or not d.plan.shut.has(e))


## Turning back in a junction's curve: racer d, boxed in there behind the player's car, backs
## out of the curve onto the road it came by, and its plan shuts the street it was turning into.
## False after BACK_TRIES turns in the race.
func _curve_back(d: Driver, retry := false) -> bool:
	if d.next_edge < 0 or d.conn_end >= 0.0:
		return false
	var news := RaceCommit.failed_movement(d)
	if not news and not retry and d.turns_back >= BACK_TRIES:
		return false
	d.back = BACK_CURVE
	d.back_edge = d.edge
	d.back_lane = d.lane
	d.back_wait = 0.0
	d.back_v = 0.0
	d.squeeze = 0.0
	d.pass_t = 0.0
	d.mistake_side = 0.0
	d.snow_slip = false
	d.plan_edge = -1
	d.wrong_edge = -1
	_way_clear(d)
	_line_drop(d)
	d.turns_back += 1
	if news:
		turned_back.emit(d)
	return true


## Turning back: stopped for the block, `room` m short of it. On a street with an oncoming road
## it turns round where it stands (backing up first when it stands nearer than BACK_GAP m); on a
## one-way street it backs out to the junction behind.
func _back_begin(d: Driver, room: float) -> void:
	d.back_wait = 0.0
	d.back_v = 0.0
	var rev := graph.e_reverse[d.edge]
	if rev < 0 or d.back_edge != rev:
		d.back = BACK_OUT
		return
	d.back = BACK_ROOM
	d.back_to = d.s
	if room < BACK_GAP - 0.5:
		d.back_to = maxf(d.s - (BACK_GAP - room), minf(d.s, graph.e_s0[d.edge] + 1.0))
	if d.edge_wait >= 0.0:
		d.back_to = minf(d.back_to, maxf(graph.e_s0[d.edge], graph.e_len[d.edge] - graph.e_open[rev] - d.length * 0.5 - 0.2))


## Turning back: gives the manoeuvre up (no room behind, the oncoming lane never free): it
## stands where it is and the old rule takes over (RACE_KNOT_LAST).
func _back_give_up(d: Driver) -> void:
	if d.recovery != null:
		d.recovery.refused_turn_back()
	if d.edge_wait >= 0.0:
		d.edge_turn_at = d.edge_wait + EDGE_RETRY
		if d.back == BACK_CURVE:
			# Stay in the curve and retry backing out after a pause.
			d.back_wait = -EDGE_RETRY
			return
	d.back = BACK_NONE
	d.back_v = 0.0
	d.back_wait = 0.0
	d.still = 0.0


## Turning back: the room behind d to back into ([m, who]: up to BACK_CLEAR m from the nearest
## car behind it (who 1) or from the player's car behind it (who 2)). A car behind it is one in
## its lane (in a junction's curve: also at the end of the road it backs onto), or any car that
## stands or drives within BACK_NEAR m in the way of its tail, whatever lane that one is in (a
## car crossing the junction, the rival behind the bench's test player).
func _room_behind(d: Driver) -> Vector2:
	var behind := INF
	var who := 1.0
	var lane_id: int = d.next_reg if d.in_conn else graph.e_lane0[d.edge] + d.lane
	for o in _lane_cars[lane_id]:
		if o != d and o.ls <= d.ls:
			behind = minf(behind, d.ls - o.ls - (o.length + d.length) * 0.5)
	if d.in_conn and (d.back_edge >= 0 or d.cut_reversing):
		var f := d.edge if d.cut_reversing else d.back_edge
		var lane := d.lane if d.cut_reversing else d.back_lane
		for o in _lane_cars[graph.e_lane0[f] + lane]:
			if o != d:
				behind = minf(behind, d.cu + graph.e_s1[f] - o.ls - (o.length + d.length) * 0.5)
	var here := Vector2(d.pos.x, d.pos.z)
	var fwd := Vector2(-sin(d.yaw), -cos(d.yaw))
	for o in _active:
		if o == d or o.ghost or o.clip < 1.0:
			continue
		var rel := Vector2(o.pos.x - here.x, o.pos.z - here.y)
		if rel.length_squared() > BACK_NEAR * BACK_NEAR or absf(o.pos.y - d.pos.y) > 2.5:
			continue
		var along := -rel.dot(fwd)
		if along > 0.0 and absf(rel.cross(fwd)) < (o.size.x + d.size.x) * 0.5 + 0.5:
			behind = minf(behind, along - (o.length + d.length) * 0.5)
	if _player_on_level(d):
		var rel := Vector2(player_pos.x - here.x, player_pos.z - here.y)
		var along := -rel.dot(fwd)
		if along > 0.0 and absf(rel.cross(fwd)) < 2.3 and along - d.length * 0.5 - d.keep_gap < behind:
			behind = along - d.length * 0.5 - d.keep_gap
			who = 2.0
	return Vector2(behind - BACK_CLEAR, who)


## Turning back: whether a car still has to come out of the street `left` that d has just backed
## out of (it stands at the end of the road behind, its nose to the junction): a car backing out
## of that street, or the player's car slow (or backing) within YIELD_SEE m in front of its nose.
func _coming_out(d: Driver, left: int) -> bool:
	if left >= 0:
		for k in graph.e_lanes[left]:
			for o in _lane_cars[graph.e_lane0[left] + k]:
				if o != d and (o.back == BACK_OUT or o.back == BACK_CURVE):
					return true
	if _player_on_level(d):
		var rel := Vector2(player_pos.x - d.pos.x, player_pos.z - d.pos.z)
		var fwd := Vector2(-sin(d.yaw), -cos(d.yaw))
		var along := rel.dot(fwd)
		return along > 0.0 and along < YIELD_SEE + d.length * 0.5 and absf(rel.cross(fwd)) < 4.0 \
				and Vector2(player_vel.x, player_vel.z).dot(fwd) < 2.0
	return false


## Turning back: whether d's body anywhere along `curve` meets a car that is there now (any
## car: one crossing the junction, one standing at the end of the road behind) or the player's car.
func _curve_free(d: Driver, curve: PackedVector2Array) -> bool:
	if _player_in(d, curve):
		return false
	var mid := LaneGraph.bezier(curve, 0.5)
	var reach := curve[0].distance_to(curve[3]) * 0.5 + BACK_NEAR
	for o in _active:
		if o == d or o.ghost or o.clip < 1.0 or absf(o.pos.y - d.pos.y) > 2.5:
			continue
		var at := Vector2(o.pos.x, o.pos.z)
		if at.distance_squared_to(mid) > reach * reach:
			continue
		var near := (o.length + d.length) * 0.5 + 1.0
		for k in 9:
			if at.distance_squared_to(LaneGraph.bezier(curve, k / 8.0)) < near * near:
				return false
	return true


## Turning back: one frame of backing up along its lane towards `to` (its s there), ending at
## `v_end` m/s. 0: backing; 1: a car stands close behind it; 2: the player's car does (it waits
## for that one as long as it takes: it gives up for a queue, never to drive through a wall in
## front of the player who boxed it in).
func _back_along(d: Driver, dt: float, to: float, v_end: float, recovery_room := INF) -> int:
	var free := _room_behind(d)
	var room := minf(free.x, d.s - to)
	if room <= 0.0:
		d.back_v = 0.0
		return int(free.y) if free.x <= 0.0 else 1
	var brake := d.race_brake if d.race_brake > 0.0 else RACE_DECEL * 0.7
	# (The player's car backs up at 0.6 of its pull, car.gd.)
	d.back_v = minf(minf(d.back_v + maxf(d.race_accel, ACCEL) * 0.6 * dt, BACK_SPEED), sqrt(v_end * v_end + 2.0 * brake * room))
	var step := minf(d.back_v * dt, room)
	if recovery_room < INF:
		step = Recovery.limit_reverse(self, d, dt, step, recovery_room)
	step = _walker_reverse_room(d, step)
	if step <= 0.0:
		d.back_v = 0.0
		return 2
	d.s -= step
	d.ls = d.s
	return 0


## Turning back: whether the player's car (a disc of its half diagonal) lies in the way of d's
## body anywhere along `curve`.
func _player_in(d: Driver, curve: PackedVector2Array) -> bool:
	if not _player_on_level(d):
		return false
	var pp := Vector2(player_pos.x, player_pos.z)
	if pp.distance_squared_to(curve[0]) > 900.0:
		return false
	var prev := curve[0]
	for k in range(1, 9):
		var q := LaneGraph.bezier(curve, k / 8.0)
		var fwd := (q - prev).normalized()
		var rel := pp - q
		var dx := maxf(absf(rel.dot(fwd)) - d.length * 0.5, 0.0)
		var dy := maxf(absf(rel.cross(fwd)) - d.size.x * 0.5, 0.0)
		if dx * dx + dy * dy < 2.4 * 2.4:
			return true
		prev = q
	return false


func _uturn_landing(d: Driver) -> float:
	var rev := graph.e_reverse[d.edge]
	return clampf(graph.e_len[d.edge] - d.s, graph.e_s0[rev] + 0.5, maxf(graph.e_s1[rev] - 1.0, graph.e_s0[rev] + 0.5))


## Turning back: starts the U-turn in the street, from where it stands across to the oncoming
## road's nearest lane. False while a car is in that lane there (or coming: 2 s of its speed),
## beside it in a lane it has to cross, or the player's car is in the way.
func _u_turn(d: Driver) -> bool:
	var rev := graph.e_reverse[d.edge]
	var to_s := _uturn_landing(d)
	if d.edge_wait >= 0.0 and (to_s < graph.e_open[rev] + d.length * 0.5 or to_s + d.length * 0.5 >= graph.e_shut[rev]):
		return false
	var curve := _turn_curve(d, rev, to_s)
	if not _turn_free(d, rev, to_s, curve):
		return false
	_turn_over(d, rev, to_s, curve, BACK_TURN)
	return true


## A police chaser turns round (police/turn_round.gd): from where it drives now over to the inmost
## lane of `f` at `to_s` (the road the other way, or the other carriageway across the strip), at
## `speed` m/s. False while a car, a tram or the player's car is in the way.
func turn_round(d: Driver, f: int, to_s: float, speed: float) -> bool:
	if d.in_conn or d.back != BACK_NONE or absf(graph.height(d.edge, d.s) - graph.height(f, to_s)) > BODY_LEVEL_GAP:
		return false
	var curve := _turn_curve(d, f, to_s)
	if not _turn_free(d, f, to_s, curve):
		return false
	if trams != null:
		for t: float in [0.25, 0.5, 0.75]:
			if _tram_at_spawn(LaneGraph.bezier(curve, t), graph.height(d.edge, d.s)):
				return false
	_begin_turn_back(d, Vector2i(f, 0))
	d.turns_back -= 1  # (no street found blocked)
	_turn_over(d, f, to_s, curve, speed)
	return true


func _turn_curve(d: Driver, rev: int, to_s: float) -> PackedVector2Array:
	var p0 := graph.point_at(d.edge, d.s, d.off)
	var d0 := graph.direction(d.edge, d.s)
	var p3 := graph.point_at(rev, to_s, graph.lane_offset(rev, 0))
	var reach := maxf(absf((p3 - p0).cross(d0)) * 0.6, 3.0)
	return PackedVector2Array([p0, p0 + d0 * reach, p3 - graph.direction(rev, to_s) * reach, p3])


## No car in the lane it comes out in, nor beside it in a lane it crosses, nor the player's car.
func _turn_free(d: Driver, rev: int, to_s: float, curve: PackedVector2Array) -> bool:
	for o in _lane_cars[graph.e_lane0[rev]]:
		var rel: float = o.ls - to_s
		var room: float = (o.length + d.length) * 0.5
		if rel < room + 2.0 and rel > -(room + 1.0 + o.v * 2.0):
			return false
	for k in d.lane:
		for o in _lane_cars[graph.e_lane0[d.edge] + k]:
			if absf(o.ls - d.s) < (o.length + d.length) * 0.5 + 3.0:
				return false
	return not _player_in(d, curve)


func _turn_over(d: Driver, rev: int, to_s: float, curve: PackedVector2Array, speed: float) -> void:
	var e := d.edge
	RaceCommit.enter_back_connector(self, d)
	d.conn = curve
	d.conn_len = LaneGraph.bezier_length(curve)
	d.conn_pace = 1.0
	d.conn_y0 = graph.height(e, d.s)
	d.conn_y1 = graph.height(rev, to_s)
	d.conn_end = to_s
	d.next_edge = rev
	d.next_lane = 0
	d.next_reg = graph.e_lane0[rev]
	d.v_turn = speed
	d.in_conn = true
	d.cu = 0.0
	_register(d, d.next_reg)
	d.ls = to_s - d.conn_len
	d.back = BACK_UTURN
	d.back_v = 0.0
	d.back_wait = 0.0
	d.on_cut = false
	d.mistake_side = 0.0
	d.snow_slip = false


## Check only the arc the car still has to travel, with the same footprint as the entry check.
func _uturn_player_in(d: Driver, from: float, to: float) -> bool:
	if not player_on_road or d.ghost:
		return false
	var pp := Vector2(player_pos.x, player_pos.z)
	if pp.distance_squared_to(d.conn[0]) > 900.0:
		return false
	if player_pos.y < minf(d.conn_y0, d.conn_y1) - BODY_LEVEL_GAP or player_pos.y > maxf(d.conn_y0, d.conn_y1) + BODY_LEVEL_GAP:
		return false
	var samples := maxi(ceili(absf(to - from) / 0.5), 1)
	for i in range(1, samples + 1):
		var t := lerpf(from, to, float(i) / samples) / d.conn_len
		if absf(player_pos.y - lerpf(d.conn_y0, d.conn_y1, t)) > BODY_LEVEL_GAP:
			continue
		var p := LaneGraph.bezier(d.conn, t)
		var u := 1.0 - t
		var tangent := (d.conn[1] - d.conn[0]) * u * u + (d.conn[2] - d.conn[1]) * 2.0 * u * t \
				+ (d.conn[3] - d.conn[2]) * t * t
		var fwd := tangent.normalized()
		var rel := pp - p
		var dx := maxf(absf(rel.dot(fwd)) - d.length * 0.5, 0.0)
		var dy := maxf(absf(rel.cross(fwd)) - d.size.x * 0.5, 0.0)
		if dx * dx + dy * dy < 2.4 * 2.4:
			return true
	return false


## Retreat along the same curve if forward progress stopped. Retry after a pause at the entry.
func _reverse_uturn(d: Driver, dt: float) -> void:
	if d.held or d.stun > 0.0:
		d.stun -= dt
		d.back_v = 0.0
		return
	if d.cu > 0.0:
		var free := _room_behind(d)
		var step := minf(d.cu, minf(BACK_TURN * dt, maxf(free.x, 0.0)))
		if step <= 0.0 or _uturn_player_in(d, d.cu, d.cu - step):
			d.back_v = 0.0
			d.back_wait += dt
			if d.back_wait >= BACK_GIVE_UP:
				# The way back is boxed in too. Check the forward way again.
				d.back = BACK_UTURN
				d.back_wait = 0.0
				if d.recovery != null:
					d.recovery.refused_turn_back()
			return
		d.back_v = step / maxf(dt, 0.001)
		d.back_wait = 0.0
		d.cu -= step
		d.ls = d.conn_end - (d.conn_len - d.cu)
		_place(d)
	if d.cu <= 0.0:
		# A remembered obstruction can expire while we are boxed into
		# the turn. Rejoin the forward route before trying that arc again.
		# (Nor does a chaser that turned round of its own accord: police/turn_round.gd asks again.)
		d.back = BACK_NONE if (d.recovery != null and not d.chase and _forward_route_ready(d)) or d.next_edge != graph.e_reverse[d.edge] else BACK_ROOM
		d.back_v = 0.0
		d.back_wait = -EDGE_RETRY if d.back == BACK_ROOM else 0.0
		_leave_uturn(d)


func _forward_route_ready(d: Driver) -> bool:
	return d.plan != null and d.plan.step(d.edge, PLAN_SLICE) and d.plan.has_way_from(d.edge, d.s)


func _leave_uturn(d: Driver) -> void:
	d.in_conn = false
	d.conn_end = -1.0
	d.ls = d.s
	_register(d, graph.e_lane0[d.edge] + d.lane)
	_choose_next(d)


## Turning back: the frames in which racer d backs up for room and waits for the oncoming lane
## (BACK_ROOM), backs out of a one-way street (BACK_OUT) and goes backwards through the
## junction's curve onto the road behind (BACK_CURVE). `v` stays 0 throughout: to the cars round
## it a car that backs is a car that stands; `back_v` is its speed backwards.
func _drive_back(d: Driver, dt: float) -> void:
	d.v = 0.0
	if d.back_wait < 0.0:
		d.back_wait = minf(d.back_wait + dt, 0.0)
		return
	var e := d.edge
	if d.line != null:
		# (Backwards it drives the lane graph's way: a racing line knows only the way on. One
		# was begun where it came out of the curve backwards, before it made room: BACK_YIELD.)
		_way_clear(d)
		_line_drop(d)
	if not d.in_conn:
		d.off = move_toward(d.off, d.off_target, 2.5 * dt)
	if d.held or d.arrived or d.daze > 0.0 or d.hit_flash > 0.0 or d.stun > 0.0:
		d.daze -= dt
		d.stun -= dt
		d.back_v = 0.0
	elif d.back == BACK_ROOM:
		if d.s > d.back_to + 0.05:
			if _back_along(d, dt, d.back_to, 0.0) == 0:
				d.back_wait = 0.0
			else:
				# Somebody close behind: it turns in the room it has.
				d.back_wait += dt
				if d.back_wait > 1.0:
					d.back_to = d.s
					d.back_wait = 0.0
		else:
			d.back_v = 0.0
			if not _u_turn(d):
				d.back_wait += dt
				if d.back_wait > BACK_GIVE_UP:
					_back_give_up(d)
	elif d.back == BACK_OUT:
		if d.s > graph.e_s0[e] + 0.05:
			var stuck := _back_along(d, dt, graph.e_s0[e], BACK_TURN)
			d.back_wait = d.back_wait + dt if stuck == 1 or (stuck == 2 and d.edge_wait >= 0.0) else 0.0
			if d.back_wait > BACK_GIVE_UP:
				_back_give_up(d)
		else:
			# At the junction's mouth: backwards through the curve onto the road behind, when that
			# road's end is free.
			var f := d.back_edge
			var free := f >= 0
			var curve := PackedVector2Array()
			if free:
				for o in _lane_cars[graph.e_lane0[f] + d.back_lane]:
					if o.ls > graph.e_s1[f] - (o.length + d.length) * 0.5 - BACK_CLEAR - o.v * 2.0:
						free = false
						break
			if free:
				curve = graph.connector(f, d.back_lane, e, d.lane)
				free = _curve_free(d, curve)
			if free:
				RaceCommit.enter_back_connector(self, d)
				d.conn = curve
				d.conn_len = LaneGraph.bezier_length(d.conn)
				d.conn_pace = 1.0
				d.conn_y0 = graph.height(f, graph.e_s1[f])
				d.conn_y1 = graph.height(e, graph.e_s0[e])
				d.next_edge = e
				d.next_lane = d.lane
				d.next_reg = graph.e_lane0[e] + d.lane
				d.in_conn = true
				d.cu = d.conn_len
				d.back = BACK_CURVE
				d.back_wait = 0.0
			else:
				d.back_v = 0.0
				d.back_wait += dt
				if d.back_wait > BACK_GIVE_UP:
					_back_give_up(d)
	elif d.back == BACK_CURVE:
		var free := _room_behind(d)
		if free.x <= 0.0:
			# Somebody at the end of the road behind, or the player's car: it waits in the curve;
			# for a queue not for ever (it drives on in again, and the old rule is left).
			d.back_v = 0.0
			d.back_wait = d.back_wait + dt if free.y < 2.0 or d.edge_wait >= 0.0 else 0.0
			if d.back_wait > BACK_GIVE_UP:
				_back_give_up(d)
		else:
			d.back_wait = 0.0
			d.back_v = minf(minf(d.back_v + maxf(d.race_accel, ACCEL) * 0.6 * dt, BACK_TURN), sqrt(2.0 * RACE_DECEL * free.x) + 0.3)
			var step := _walker_reverse_room(d, minf(d.back_v * dt, free.x))
			if step <= 0.0:
				d.back_v = 0.0
			d.cu -= step
			if d.cu <= 0.0:
				# Out on the road behind, at its end: the new way on from there; first room for a
				# car that still has to come out after it.
				d.cu = 0.0
				_place(d)
				var left := d.next_edge
				d.in_conn = false
				_enter_edge(d, d.back_edge, d.back_lane, graph.e_s1[d.back_edge] - 0.1)
				_place(d)
				if _coming_out(d, left):
					d.back = BACK_YIELD
					d.back_edge = left
					d.back_to = maxf(d.s - YIELD_ROOM, minf(d.s, graph.e_s0[d.edge] + 1.0))
				return
			d.ls = graph.e_s0[d.next_edge] - (d.conn_len - d.cu)
	elif d.back == BACK_YIELD:
		if d.s > d.back_to + 0.05 and d.back_wait < 1.0:
			# (Somebody close behind: it holds in the room it has.)
			d.back_wait = d.back_wait + dt if _back_along(d, dt, d.back_to, 0.0) != 0 else 0.0
		else:
			d.back_v = 0.0
			d.back_wait += dt
			if d.back_wait > YIELD_WAIT or not _coming_out(d, d.back_edge):
				d.back = BACK_NONE
				d.back_wait = 0.0
				_line_sync(d)
	_place(d)
	if d.move_state == Manners.Move.RECOVER:
		_lane_moves.placed(self, d)


## The nose bounds the distance to every car, including through tight bends.
func _tram_at_spawn(q: Vector2, y: float) -> bool:
	for tram in trams.trams:
		var ahead := tram.v * TRAM_LOOK
		var reach := Trams.length_of(tram) + ahead + 14.0
		if q.distance_squared_to(Vector2(tram.pos.x, tram.pos.z)) > reach * reach:
			continue
		trams.crossing_footprint(tram)
		for k in tram.n_cars:
			var at := tram.crossing_at[k]
			var half := tram.crossing_half[k]
			if half <= 0.0 or absf(y - at.y) > BODY_LEVEL_GAP:
				continue
			var rel := q - Vector2(at.x, at.z)
			var axis := tram.crossing_axis[k]
			var along := rel.dot(axis)
			if along > -half - 6.0 and along < half + (ahead if k == 0 else 0.0) + 12.0 \
					and absf(rel.cross(axis)) < Trams.HALF_WIDTH + 4.0:
				return true
	return false


## The road car already in the sweep clears it first. Other road cars stop short
## of the simulated tram bodies and the nose's next metres, including on approach.
func _give_way_to_trams() -> void:
	for tram in trams.trams:
		var nose := Vector2(tram.pos.x, tram.pos.z)
		var reach := Trams.length_of(tram) + 30.0
		var ahead := tram.v * TRAM_LOOK
		for d in _active:
			var at := Vector2(d.pos.x, d.pos.z)
			if at.distance_squared_to(nose) > reach * reach or d.ghost or d.parked:
				continue
			trams.crossing_footprint(tram)
			var f := Vector2(-sin(d.yaw), -cos(d.yaw))
			var gap := INF
			for k in tram.n_cars:
				var centre := tram.crossing_at[k]
				var half := tram.crossing_half[k]
				if half <= 0.0 or absf(d.pos.y - centre.y) > BODY_LEVEL_GAP:
					continue
				var rel := Vector2(centre.x, centre.z) - at
				if rel.length_squared() > 900.0:
					continue
				var axis := tram.crossing_axis[k]
				var fa := absf(f.dot(axis))
				if fa > 0.9:
					continue  # running alongside the track
				var n := Vector2(-axis.y, axis.x)
				var side := rel.dot(n)
				var fn := f.dot(n)
				if side * fn <= 0.0:
					continue  # past the line, driving away from it
				fn = absf(fn)
				var to_line := absf(side) / fn
				if to_line > 22.0:
					continue
				var t := (f * to_line - rel).dot(axis)
				var ext_n := fn * d.length * 0.5 + fa * d.size.x * 0.5
				var ext_a := fa * d.length * 0.5 + fn * d.size.x * 0.5
				var clearance := Trams.crossing_clearance(fa)
				var look := ahead if k == 0 else 0.0
				if t < -half - ext_a - clearance or t > half + look + ext_a + clearance:
					continue
				gap = minf(gap, (absf(side) - ext_n - clearance - 0.05) / fn)
			if gap < d.tram_gap and (at.distance_squared_to(nose) > Trams.SWEEP_REACH_SQ \
					or trams.sweep_gap(tram, d.pos, f, d.size.x, d.length) == INF):
				d.tram_gap = gap


## Gap to the first stop line ahead that shows red (or amber the car can stop for).
func _red_ahead(d: Driver) -> float:
	var stops := graph.e_stops[d.edge]
	var front := d.s + d.length * 0.5
	for k in range(0, stops.size(), 3):
		var at := stops[k]
		if at < front - 0.2:
			continue
		var state := graph.light(int(stops[k + 1]), int(stops[k + 2]))
		# Loop 3g-1: a chaser goes through (slowly: SIREN_SLOW, in _drive).
		if state == LaneGraph.GREEN or d.run_red or d.chase:
			return INF
		var g := at - front - 0.5
		if state == LaneGraph.AMBER and g < d.v * d.v / (2.0 * DECEL):
			return INF  # too close to stop: go through on amber
		return g
	return INF


## World position and heading from the lane (or the junction curve); the heading
## follows the motion, so cars swing smoothly through bends.
func _place(d: Driver) -> void:
	var p: Vector2
	var y: float
	var e := d.edge
	d.clip = 1.0
	if d.in_conn:
		var t := d.cu / d.conn_len
		p = _line_at(d) if d.line != null else LaneGraph.bezier(d.conn, t)
		y = lerpf(d.conn_y0, d.conn_y1, t)
	else:
		var length := graph.e_len[e]
		var s := minf(d.s, length)
		if d.line != null:
			p = _line_at(d)
		else:
			d.seg = graph.seek(e, s, d.seg)
			p = graph.point(e, s, d.off, d.seg)
		y = graph.height(e, s)
		if d.s > length - d.length * 0.5 and d.next_edge < 0:
			# Leaving the map: slide out under the edge of the diorama.
			var dir := graph.direction(e, length)
			p += dir * (d.s - length)
			d.clip = clampf((length - d.s + d.length * 0.5) / d.length, 0.0, 1.0)
		if graph.e_tn[e] >= 0 and graph.tunnel_depth(e, s) > LaneGraph.TUNNEL_HIDE:
			d.clip = 0.0  # loop 3b: deep in a tunnel (simulated, not drawn)
	p += d.line_carry
	if not d.in_conn and graph.has_lane_works(e):
		var axis := graph.direction(e, d.s)
		var across := Vector2(-axis.y, axis.x)
		var off := (p - graph.point_at(e, d.s)).dot(across)
		var half := d.length * 0.5
		var safe := graph.works_offset(e, d.lane, Vector2(d.s - half, d.s + half), off, d.size.x * 0.5 + 0.08)
		p += across * (safe - off)
	var moved := Vector2(p.x - d.pos.x, p.y - d.pos.z)
	if d.back_v > 0.0:
		moved = -moved  # backing up: the nose points against the motion
	# (Round the player's car at a standstill it edges sideways: its nose stays where it points.)
	if moved.length_squared() > 0.000001 and not (d.shoulder != 0.0 and d.v < 1.0):
		var heading := atan2(-moved.x, -moved.y)
		if not d.in_conn and d.back_v <= 0.0 and d.v < CRAWL_TURN_V and (d.swerve != 0.0 or d.swerve_now != 0.0) \
				and racing_mode(d):
			# (A racer edging aside at a crawl steers as a car does, SIDE_SLOPE m across a metre
			# on: following its sideways step alone it stood across the lane beside it.)
			var way := graph.direction(e, minf(d.s, graph.e_len[e]))
			var road := atan2(-way.x, -way.y)
			var most := SirenWay.WAY_YAW if d.way_t > 0.0 else CRAWL_TURN_MOST
			heading = road + clampf(angle_difference(road, heading), -most, most)
		elif d.aside != 0.0:
			var way := graph.direction(e, minf(d.s, graph.e_len[e]))
			var road := atan2(-way.x, -way.y)
			heading = road + clampf(angle_difference(road, heading), -SirenWay.ASIDE_YAW, SirenWay.ASIDE_YAW)
		var turn := angle_difference(d.yaw, heading) * POSE_TURN_BLEND
		if d.craft:
			turn = clampf(turn, -CRAFT_TURN * moved.length(), CRAFT_TURN * moved.length())
		d.yaw += turn
	if d.move_state >= Manners.Move.CROSS:
		var fwd := graph.direction(e, d.s)
		var road_yaw := atan2(-fwd.x, -fwd.y)
		if d.off == d.off_target:
			d.yaw = lerp_angle(d.yaw, road_yaw, 0.35)
		d.yaw = road_yaw + clampf(angle_difference(road_yaw, d.yaw), -Manners.LaneMoves.YAW, Manners.LaneMoves.YAW)
	d.pos = Vector3(p.x, y, p.y)
	if d.lorry:
		Lorries.pose(d, self, p)
	if not d.ghost:
		d.visible = on_screen(d.pos, d.size.y)
		if d.lorry and not d.visible:
			# Its middle is out of the picture; its nose or its tail may still be in it.
			var half := Vector3(sin(d.yaw), 0.0, cos(d.yaw)) * d.length * 0.5
			d.visible = on_screen(d.pos - half, d.size.y) or on_screen(d.pos + half, d.size.y)
	if d.node != null:
		if ((d.generation + _tilt_turn) & LIE_EVERY) == 0:
			d.lie_to = road_lie(d)
		d.lie = d.lie.lerp(d.lie_to, minf(1.0, get_process_delta_time() * ROAD_TILT_RATE))
		d.node.global_transform = Transform3D(Basis(Vector3.UP, d.yaw + d.hit_yaw) * Basis(Vector3.RIGHT, -d.lie.x) * Basis(Vector3.BACK, d.lie.y),
				d.pos + d.hit_shift + Vector3.UP * d.lie.z)


## Every vehicle used to stand level at the height of its middle, so on a slope the wheels at one end went under the
## road: 8 cm of a car and 30 cm of a bus on a 6 % street (2027-01-01). Now both axles stand on the road. The road is read
## for an eighth of the vehicles each frame, and they move to it smoothly, or a new edge's slope would show as a knock.
const ROAD_TILT_MOST := 0.16
const ROAD_TILT_RATE := 8.0
const LIE_EVERY := 7
const AXLE_REACH := 0.32


## What puts driver d's wheels on its road: the nose-down angle, the right-side-up angle, the rise over its `pos`.
func road_lie(d: Driver) -> Vector3:
	if d.in_conn:
		return Vector3(clampf((d.conn_y0 - d.conn_y1) / maxf(d.conn_len, 1.0), -ROAD_TILT_MOST, ROAD_TILT_MOST), 0.0, 0.0)
	if d.edge < 0 or d.parked:
		return Vector3.ZERO  # (Parked, it stands beside the lane at the height of its own place.)
	var s := minf(d.s, graph.e_len[d.edge])
	var front := minf(s + d.length * AXLE_REACH, graph.e_len[d.edge])
	var rear := maxf(s - d.length * AXLE_REACH, 0.0)
	if front - rear < 0.5:
		return d.lie_to
	var yf := graph.height(d.edge, front)
	var yr := graph.height(d.edge, rear)
	var slope := (yf - yr) / (front - rear)
	# The graph's heights lie under the middle of the road: a lane beside it is higher or lower by the road's own fall.
	var bank := clampf(graph.bank(d.edge, s), -ROAD_TILT_MOST, ROAD_TILT_MOST)
	var rise := yr + slope * (s - rear) - graph.height(d.edge, s)
	if absf(bank) > 0.005:
		var i := graph.seek(d.edge, s, d.seg if d.line == null else graph.e_first[d.edge])
		rise += bank * (Vector2(d.pos.x, d.pos.z) - graph.point(d.edge, s, 0.0, i)).dot(graph.nrm[i])
	return Vector3(clampf(-slope, -ROAD_TILT_MOST, ROAD_TILT_MOST), bank, clampf(rise, -0.5, 0.5))


# --- the racing line (LINE_* above) ----------------------------------------------------------------

## Whether driver d drives a racing line: a racer with a plan in a race, a police chaser with
## one too (step 6b part 2), a crazy driver on a fare (step 6b part 3; not the autopilot's).
static func lined(d) -> bool:
	return d.plan != null and d.race_accel > 0.0 and d.race_lat > 0.0 and not d.route.is_empty() \
			and not d.ghost


## The lane graph's metres of driver d's place along its line.
func _line_x(d: Driver) -> float:
	return d.line.xc[d.line_q] + d.cu if d.in_conn else d.line.xs[d.line_q] + d.s


## Driver d's place on the ground by its line (without `line_carry`): `line_dyn` m to the right
## of the line (a pass, a lane change under way); while it moves over from the line it drove
## before (`line_was`), between the places the two give it.
func _line_at(d: Driver) -> Vector2:
	var p := _line_own(d)
	if d.line_was == null:
		return p
	var x := d.line_was.xs[d.line_was_q] + d.s
	d.line_was_i = d.line_was.seek(x, d.line_was_i)
	var was := d.line_was.point(x, d.line_was_i)
	var dyn := d.off - graph.lane_offset(d.edge, d.line_was.lanes[d.line_was_q])
	if dyn != 0.0:
		was += d.line_was.side(x, d.line_was_i) * dyn
	return was.lerp(p, smoothstep(0.0, LINE_BLEND, d.line_blend))


## Whether driver d's racing line pulls it sideways too hard here for it to leave its lane as
## well (LINE_BUSY of its grip, by the turn within the line's window before and after it).
func _line_busy(d: Driver) -> bool:
	if d.line == null:
		return false
	var i := mini(d.line_i, d.line.turn.size() - 2)
	return d.v * d.v * maxf(d.line.turn[i], d.line.turn[i + 1]) / RaceLine.RUN > LINE_BUSY * d.line_grip


## Driver d's place by the line it drives alone.
func _line_own(d: Driver) -> Vector2:
	var x := _line_x(d)
	d.line_i = d.line.seek(x, d.line_i)
	var p := d.line.point(x, d.line_i)
	if d.line_dyn != 0.0:
		p += d.line.side(x, d.line_i) * d.line_dyn
	return p


## Ends driver d's moving over from the line it drove before (it leaves the street it began on,
## that line ends): what is left of the difference is carried (`line_carry`).
func _line_settle(d: Driver) -> void:
	if d.line_was == null:
		return
	var p := _line_at(d)
	d.line_was = null
	if d.line != null:
		d.line_carry += p - _line_own(d)


## The metres driver d makes for each metre of piece i of its line: 1 on the line, fewer beside
## it inside a bend (LINE_INSIDE at least), more outside one.
func _line_share(d: Driver, i: int) -> float:
	return 1.0 if d.line_dyn == 0.0 else clampf(d.line.beside(i, d.line_dyn), LINE_INSIDE, 1.0 / LINE_INSIDE)


## Driver d's place on the ground by the lane graph: its lane's line, the junction's curve.
func _rail_at(d: Driver) -> Vector2:
	if d.in_conn:
		return LaneGraph.bezier(d.conn, d.cu / d.conn_len)
	var s := minf(d.s, graph.e_len[d.edge])
	d.seg = graph.seek(d.edge, s, d.seg)
	return graph.point(d.edge, s, d.off, d.seg)


## Forgets the streets driver d had decided on beyond the one ahead (a wrong turn among them is
## not made: its roll is given back).
func _way_clear(d: Driver) -> void:
	for wrong in d.way_wrong:
		d.race_wrong += mini(wrong, 1)
	d.way.clear()
	d.way_cut.clear()
	d.way_wrong.clear()


## Driver d leaves its racing line for the lane graph's way; its place eases over (`line_carry`).
func _line_drop(d: Driver) -> void:
	if d.line == null:
		return
	var was := _line_at(d)
	d.line = null
	d.line_was = null
	d.line_cuts = []
	d.line_carry += was - _rail_at(d)


## Driver d's racing line, brought up to date with its way on: more of the way decided where
## little is left, and the line built along it (with `more_only`, only when more was decided:
## nothing else has changed). Dropped when d is no racer on a line (any more), has no way on, or
## is turning round.
func _line_sync(d: Driver, more_only := false) -> void:
	if RaceCommit.preserve_line(d, more_only):
		return
	if not lined(d) or d.cut_pending or d.next_edge < 0 or d.back != BACK_NONE or d.conn_end >= 0.0:
		_way_clear(d)
		_line_drop(d)
		return
	if d.in_conn and (d.line == null or d.line.lanes[d.line_q] != d.lane):
		_line_drop(d)
		return  # (in a junction's curve no line begins: from the next street on)
	if _way_extend(d) or not more_only or d.line == null:
		_line_build(d)


## Decides more of driver d's way (`way`) until it reaches LINE_AHEAD + LINE_MORE m ahead of it and
## ends on a street long enough to end a stretch of line on, or at its finish: each street by its
## plan, as it will choose there (and a wrong turn by its roll, here, a junction or more early:
## the line through a big junction is one line). True when it decided more.
func _way_extend(d: Driver) -> bool:
	var g := graph
	var more := false
	d.line_full = false
	if d.arrived or (not d.in_conn and d.plan.ends_on(d.edge, d.s)):
		d.line_full = true
		return false
	var ahead := d.conn_len - d.cu if d.in_conn else maxf(g.e_s1[d.edge] - d.s, 0.0) + d.conn_len
	ahead += g.e_s1[d.next_edge] - g.e_s0[d.next_edge]
	for f in d.way:
		ahead += g.e_s1[f] - g.e_s0[f]
	var last := d.way[d.way.size() - 1] if not d.way.is_empty() else d.next_edge
	while true:
		if d.plan.ends_on(last, g.e_s0[last]):
			d.line_full = true
			return more
		# (The line ends where its last street's is cut.)
		if _line.is_long(last) and ahead - (g.e_s1[last] - _line.split(last)) >= LINE_AHEAD + LINE_MORE:
			return more
		if d.way.size() >= WAY_MOST or g.e_shut[last] < INF or not d.plan.step(last, 0):
			return more  # (its plan has not searched that far yet: asked again in a moment)
		var f: int = d.plan.choose(last, g.e_s0[last], d.plan.speed(last), -1, false, RaceCommit.preview_prior(self, d))
		if f < 0:
			return more
		var cut: bool = d.plan.chosen_cut
		var wrong := 0
		var other: int = d.plan.wrong
		if d.race_wrong > 0 and d.route[g.e_b[last]] > WRONG_FAR and (other >= 0 or g.node_out[g.e_b[last]].size() >= 3) \
				and RaceCommit.wrong_roll(self, d, last) < WRONG_SURE:
			# A wrong road (1), or at a crossroads with none that does not end in a U-turn, the
			# satnav's doubt (2: WRONG_DOUBT, on the street after it).
			if other >= 0:
				f = other
				cut = false
				wrong = 1
			else:
				wrong = 2
			d.race_wrong -= 1
		if f == d.edge or f == d.next_edge or f in d.way:
			# Round in a ring (the way back from a wrong turn): decided when it gets there.
			d.race_wrong += mini(wrong, 1)
			return more
		d.way.append(f)
		d.way_cut.append(1 if cut else 0)
		d.way_wrong.append(wrong)
		ahead += g.e_s1[f] - g.e_s0[f]
		last = f
		more = true
	return more


## Builds driver d's racing line along its way: from the start of the stretch of line it is on
## (so the line under it stays where it is), or from where it is when it has none or has changed
## lane; through the street ahead and those of its `way`, to the middle of the last or to its
## finish. Its place does not jump: on a street it moves over from the line it had (`line_was`,
## LINE_BLEND), elsewhere the difference is carried (`line_carry`) and eased out.
func _line_build(d: Driver) -> void:
	var g := graph
	var e := d.edge
	var before := _line_at(d) if d.line != null else _rail_at(d)
	var old := d.line
	var old_q := d.line_q
	var old_i := d.line_i
	var old_own := _line_own(d) if old != null else before
	var edges := PackedInt32Array()
	var lanes := PackedInt32Array()
	var cuts: Array = []
	var from := 0.0
	if d.line != null and d.line.lanes[d.line_q] == d.lane:
		var k := d.line.part(_line_x(d))
		var q0 := d.line.part_q[k]
		from = d.line.part_from[k]
		edges = d.line.edges.slice(q0, d.line_q + 1)
		lanes = d.line.lanes.slice(q0, d.line_q + 1)
		cuts = d.line_cuts.slice(q0, d.line_q)
	else:
		edges.append(e)
		lanes.append(d.lane)
		from = clampf(d.s, 0.0, maxf(g.e_s1[e] - 0.1, 0.0))
	var q := edges.size() - 1
	edges.append(d.next_edge)
	lanes.append(d.next_lane)
	cuts.append(d.conn if d.on_cut else null)
	for k in d.way.size():
		var f := d.way[k]
		var at := edges[edges.size() - 1]
		var lane := lanes[lanes.size() - 1]
		if d.way_cut[k] == 1:
			cuts.append(cut_curve(at, lane, f))
			lanes.append(mini(lane, g.e_lanes[f] - 1))
		else:
			cuts.append(null)
			lanes.append(_line.lane_on(at, lane, f))
		edges.append(f)
	var last := edges[edges.size() - 1]
	var to := g.e_s1[last]
	if d.plan.ends_on(last, g.e_s0[last]):
		# Its finish is on the last street: at its end, or where it enters the finish's circle.
		var end: Vector2 = d.plan.end_of(last)
		to = clampf(end.x, g.e_s0[last] + 0.5, g.e_s1[last])
	elif _line.is_long(last):
		to = _line.split(last)
	if _line.kept() > LINE_KEPT:
		_line.clear()
	d.line = _line.path(edges, lanes, from, to, cuts)
	d.line_cuts = cuts
	d.line_q = q
	d.line_i = 0
	if not d.in_conn:
		d.line_dyn = d.off - g.lane_offset(e, d.lane)
	_line_speeds(d)
	var own := _line_own(d)
	if old != null and own.distance_squared_to(old_own) < 0.0001:
		return  # (the same line under it: nothing moves, and it goes on moving over as it was)
	if old == null or d.in_conn:
		d.line_was = null
		d.line_carry += before - own
		return
	# (Moving over already: what was left of that is carried, and it moves over from the last line.)
	d.line_carry += before - old_own
	d.line_was = old
	d.line_was_q = old_q
	d.line_was_i = old_i
	d.line_blend = 0.0


## The speed for every metre of driver d's line, for its grip now (its effort works on it:
## behind, it takes the corners harder) and its braking; with a mistake rolled for the junction
## ahead (`mistake_side`), too fast round that one.
func _line_speeds(d: Driver) -> void:
	var brake := (d.race_brake if d.race_brake > 0.0 else RACE_DECEL * 0.7) * d.race_boost
	d.line_grip = d.race_lat * clampf(d.race_corner, GRIP_EFFORT_LEAST, GRIP_EFFORT_MOST)
	d.line_fast = d.mistake_side != 0.0
	if d.line_fast:
		var at := d.line.xc[d.line_q]
		_line.speeds(d.line, d.line_grip, brake, at - LINE_FAST, at + d.conn_len + LINE_FAST, MISTAKE_FAST, RACE_GRIP_MOST)
	else:
		_line.speeds(d.line, d.line_grip, brake)
	if (d.chase or d.crazy > 0) and d.line_full:
		# Step 6b part 2: a police chaser's line ends at its goal, the end of the player's street,
		# which is no finish: it comes to that junction at the speed of its tightest way on (the
		# player's next turn is not known yet), not flat out into a turn it then cannot brake for.
		# Step 6b part 3: so does a crazy driver's at its fare (its way on is the next fare's).
		_line.end_speed(d.line, _chase_end_speed(d), brake)


## Step 6b part 2: the speed a police chaser on its line takes the junction at its line's end with,
## the slowest of the ways on from there at its grip (not back the way it came, nor a hairpin).
func _chase_end_speed(d: Driver) -> float:
	var last: int = d.line.edges[d.line.edges.size() - 1]
	var outs := graph.node_out[graph.e_b[last]]
	var y0: int = d.plan.planner.first[last]
	var least := INF
	for k in outs.size():
		var curve: Vector2 = d.plan.planner.curve(y0 + k)
		if outs[k] == graph.e_reverse[last] or curve.y > RACE_HAIRPIN:
			continue
		least = minf(least, race_turn_speed(curve.x, curve.y, d.line_grip))
	return least


## Driver d's racing line kept up for this frame (dropped where it ends or d is no racer on a
## line any more, its speeds worked out again when its grip has changed, more of the way decided
## when less than LINE_AHEAD m are left), and the speed (m/s) it gives for the metre the car comes
## to this frame; INF with the line dropped.
func _line_ahead(d: Driver, dt: float) -> float:
	d.line_wait -= dt
	var x := _line_x(d)
	var last := d.line.xl.size() - 1
	if not lined(d) or x >= d.line.xl[last] - 0.01:
		_way_clear(d)
		_line_drop(d)
		return INF
	if not d.line_full and d.line_wait <= 0.0 and d.line.xl[last] - x < LINE_AHEAD:
		d.line_wait = 0.5
		_line_sync(d, true)
		if d.line == null:
			return INF
		x = _line_x(d)
	elif absf(d.race_lat * clampf(d.race_corner, GRIP_EFFORT_LEAST, GRIP_EFFORT_MOST) - d.line_grip) > 0.01 * d.line_grip or (d.mistake_side != 0.0) != d.line_fast:
		_line_speeds(d)
	d.line_i = d.line.seek(x, d.line_i)
	var to := x + d.line.advance(x, d.line_i, d.v * dt / _line_share(d, d.line_i))
	var i := d.line.seek(to, d.line_i)
	# (Beside the line inside a bend the turn is tighter by the share: the same pull at less speed.)
	return d.line.speed(to, i) * sqrt(minf(_line_share(d, i), 1.0))


## Conservative sphere against the actual lens, independent of the shorter
## simulation visibility band. Allow for height, pitch, turning and the entire
## night fan (15 m plus its width). Articulated lorries pivot at the hitch and
## have a separate trailer pose, so always keep those few rows.
func _submit(d: Driver) -> bool:
	if d.lorry:
		return true
	var r := d.pos + d.hit_shift - _cam_o
	var radius := d.length * 0.5 + 5.0
	if d.kind < TRAFFIC_KINDS and _beam_mmi[d.kind].visible:
		radius += 18.0
	var z := r.dot(_cam_forward)
	return z >= -radius and z <= _far + radius \
			and absf(r.dot(_cam_x)) <= z * _tan_x + radius * _plane_x \
			and absf(r.dot(_cam_y)) <= z * _tan_y + radius * _plane_y


var _tilt_turn := 0
func _write(dt := 0.0) -> void:
	_tilt_turn += 1
	var lie_step := minf(1.0, dt * ROAD_TILT_RATE)
	# Re-entering the stable layout must clear holes left by the packed rows.
	if _packed_last and not _compact:
		for buf in _buf:
			buf.fill(0.0)
	_packed_last = _compact
	for d in _active:
		if d.kind >= Kind.NODE or d.slot < 0:
			continue
		if profile: costs.active += 1
		var fresh := d.row < 0
		d.row = d.slot
		if _compact:
			if not _submit(d):
				d.row = -1
				if d.kind == Kind.POLICE:
					d.lights_drawn = false  # police.gd reads this for the separate halos
				if d._lamp_bits & INDICATOR_MASK:
					d._indicator_age = fposmod(d._indicator_age + dt, INDICATOR_PERIOD)
				if d.kind == Kind.BIKE:
					_lean(d, _buf[d.kind], -1, dt)
				continue
			d.row = _top[d.kind]
		var buf := _buf[d.kind]
		var b := d.row * 16
		var yaw := d.yaw + d.hit_yaw
		var c := cos(yaw)
		var s := sin(yaw)
		var z := d.clip
		var o := d.pos + d.hit_shift
		if z < 1.0:
			# Keep the rear where it is while the front disappears.
			o -= Vector3(-s, 0.0, -c) * (1.0 - z) * d.length * 0.5
		buf[b] = c * d.width_scale
		buf[b + 1] = 0.0
		buf[b + 2] = s * z
		buf[b + 3] = o.x
		buf[b + 4] = 0.0
		buf[b + 5] = 1.0
		buf[b + 6] = 0.0
		buf[b + 7] = o.y
		buf[b + 8] = -s * d.width_scale
		buf[b + 9] = 0.0
		buf[b + 10] = c * z
		buf[b + 11] = o.z
		buf[b + 12] = d.upload_paint.r
		buf[b + 13] = d.upload_paint.g
		buf[b + 14] = d.upload_paint.b
		# Keep the live submission inline. body_alpha() packs the same modes for DEV fixtures.
		var bar := d.kind == Kind.POLICE or (d.kind == Kind.BUS and d.shape == Models.BUS_FIRE)
		# Road life (2026-11-26): a dressed car's mode shows its dressing (+ 12 the Elka, + 16 the
		# wedding), a van's + 8 flashes its hazard lamps.
		var mode := 0
		if bar:
			d.lights_drawn = d.lights
			mode = 8 if d.lights_drawn else 4
		elif d.kind == Kind.CAR and d.dress != DRESS_NONE:
			mode = (d.dress + 2) << 2
		elif d.kind == Kind.VAN and d.hazard:
			mode = 8
		# Shape and mode occupy bits 0–4. The lens requests occupy 5–8, with bit 9 reserved;
		# a bike rider's helmet and jacket 10–12 (moto_models.gd rider_bits).
		var packed := d.shape | mode | d._lamp_bits | d.rider_bits
		if packed & INDICATOR_MASK:
			if d._indicator_age >= INDICATOR_PERIOD * 0.5:
				packed &= ~INDICATOR_MASK
			d._indicator_age = fposmod(d._indicator_age + dt, INDICATOR_PERIOD)
		buf[b + 15] = -1.0 - float(packed) if d.road_lights_off else float(packed)
		if d.kind == Kind.BIKE:
			_lean(d, buf, b, dt)
		elif d.lorry:
			Lorries.write(d, buf, b)
		if fresh:
			d.lie_to = road_lie(d)
			d.lie = d.lie_to
		else:
			if ((d.generation + _tilt_turn) & LIE_EVERY) == 0:
				d.lie_to = road_lie(d)
			d.lie = d.lie.lerp(d.lie_to, lie_step)
		buf[b + 7] += d.lie.z
		if absf(d.lie.x) > 0.003:
			# So small an angle is its own sine. A lorry's row stands at its hitch, off the middle.
			var tilt := d.lie.x
			var ahead := (buf[b + 3] - o.x) * buf[b + 8] - (buf[b + 11] - o.z) * buf[b] if d.lorry else 0.0
			buf[b + 1] += buf[b + 8] * tilt
			buf[b + 6] = tilt * z
			buf[b + 7] -= ahead * tilt
			buf[b + 9] -= buf[b] * tilt
		if absf(d.lie.y) > 0.003:
			buf[b + 1] -= buf[b] * d.lie.y
			buf[b + 4] += d.lie.y
			buf[b + 9] -= buf[b + 8] * d.lie.y
		_top[d.kind] = maxi(_top[d.kind], d.row + 1)
	if bikes != null:
		bikes.cam = cam
	var pitched := false
	if not _brake_visuals.is_empty():
		var now := graph.clock
		for i in range(_brake_visuals.size() - 1, -1, -1):
			var d := _brake_visuals[i]
			if not d.active or d.slot < 0 or (d.brake_pitch == 0.0 and now >= d.hazard_lamp_until):
				_brake_visuals.remove_at(i)
				continue
			if d.row < 0:
				continue
			pitched = pitched or d.brake_pitch > 0.0
			if now < d.hazard_lamp_until and Manners.in_brake_view(self, d):
				var b := d.row * 16 + 15
				var alpha := _buf[d.kind][b]
				if alpha < 0.0:
					continue
				var packed := int(alpha) & ~INDICATOR_MASK
				var elapsed := maxf(0.0, now - d.hazard_lamp_until + Manners.BUMP_HAZARDS)
				if fposmod(elapsed, INDICATOR_PERIOD) < INDICATOR_PERIOD * 0.5:
					packed |= INDICATOR_MASK
				_buf[d.kind][b] = float(packed)
	for k in POOL.size():
		# One visible prefix for each family and its beam copy.
		if _top[k] != _drawn[k]:
			_drawn[k] = _top[k]
			_mm[k].visible_instance_count = _top[k]
			if k < TRAFFIC_KINDS:
				_beam_mm[k].visible_instance_count = _top[k]
		_top[k] = 0
		if profile:
			costs.allocated += POOL[k]
			costs.submitted += _drawn[k]
			if k < TRAFFIC_KINDS and _beam_mmi[k].visible:
				costs.beams += _drawn[k]
		if _drawn[k] == 0:
			continue
		if k < TRAFFIC_KINDS and _beam_mmi[k].visible:
			# The pool material reads the flat transform, shape and lifted-car flag.
			_send(_beam_mm[k], k)
	if not pitched:
		_send_bodies()
		return
	for d in _brake_visuals:
		if d.row < 0 or d.brake_pitch == 0.0 or d.lorry:
			continue
		var buf := _buf[d.kind]
		var b := d.row * 16
		var angle := d.brake_pitch + d.lie.x
		var sine := sin(angle)
		var cosine := cos(angle)
		var right_x := buf[b]
		var back_x := -buf[b + 8]
		# Rotate around the front ground contact. The shared collision body and the
		# lane pose keep their yaw-only transforms.
		var pivot := d.length * d.clip * 0.5
		buf[b + 1] = -back_x * sine - right_x * d.lie.y
		buf[b + 2] *= cosine
		buf[b + 3] += back_x * (cosine - 1.0) * pivot
		buf[b + 5] = cosine
		buf[b + 6] = sine * d.clip
		buf[b + 7] += (sine - d.lie.x) * pivot
		buf[b + 9] = -right_x * sine + back_x * d.lie.y
		buf[b + 10] *= cosine
		buf[b + 11] += right_x * (cosine - 1.0) * pivot
	_send_bodies()


## The beam pools have already received the real rows. Only the far bodies can be folded now.
func _send_bodies() -> void:
	for d in carriers:
		if d.row >= 0:
			_keep_pose(d)
	var detailed := int(Tiers.value(Tiers.level, "lens_cars", NearCars.LIMIT)) if street_view and _lens and not Tiers.blocks else 0
	var parked := int(Tiers.value(Tiers.level, "lens_parked_near", NearCars.PARKED_LIMIT)) if detailed > 0 else 0
	_near_cars.upload(detailed, _active, cam, _buf[Kind.CAR], parked)
	_near_fleet.upload(int(Tiers.value(Tiers.level, "lens_fleet", LensFleet.LIMIT)) if detailed > 0 and not NearCars.off else 0, _active, cam, _buf)
	for k in POOL.size():
		if _drawn[k] > 0:
			_send(_mm[k], k)


## The pose a car is drawn with this frame, kept for what rides on it: braking and slopes are in the
## finished row, and a near body folds that row away right after.
func _keep_pose(d: Driver) -> void:
	var buf := _buf[d.kind]
	var b := d.row * 16
	d.drawn = Transform3D(Vector3(buf[b], buf[b + 4], buf[b + 8]),
			Vector3(buf[b + 1], buf[b + 5], buf[b + 9]), Vector3(buf[b + 2], buf[b + 6], buf[b + 10]),
			Vector3(buf[b + 3], buf[b + 7], buf[b + 11]))


## Where a car's roof starts, metres up. Its cabin is in the paint (fleet_looks.gd), and the detailed
## body of the street view has its own height.
func roof_height(d: Driver) -> float:
	var cabin := clampi(int(d.upload_paint.r * 0.5), 0, NearCars.CABINS - 1)
	if d.kind != Kind.CAR:
		return d.size.y
	if through_lens():
		return NearCars.roof(d.shape, cabin)
	return d.size.y - 0.03 if cabin == 0 else float(Models.ROAD_CABINS[d.shape][cabin - 1][3])


## A pickup's roof ends before the middle of the car: nothing stands on it.
func short_roof(d: Driver) -> bool:
	return d.kind == Kind.CAR and Vector2i(d.shape, int(d.upload_paint.r * 0.5)) == NearCars.PICKUP


## Both the body and the flat beam send the full family allocation.
func _send(mm: MultiMesh, k: int) -> void:
	var mark := Time.get_ticks_usec() if profile else 0
	InstanceBuffers.send(mm.get_rid(), _buf[k])
	if profile:
		costs.upload += Time.get_ticks_usec() - mark
		costs.bytes += POOL[k] * (80 if InstanceBuffers.widen else 64)


## A bike leans into its turn (its turn rate times its speed, LEAN_K of a real bike's lean), eased.
func _lean(d: Driver, buf: PackedFloat32Array, b: int, dt: float) -> void:
	if d.clip <= 0.0:
		return
	var rate := wrapf(d.yaw - d.lean_yaw, -PI, PI) / maxf(dt, 0.001)
	d.lean_yaw = d.yaw
	var want := clampf(atan(rate * d.v / 9.8) * LEAN_K, -LEAN_MOST, LEAN_MOST)
	d.lean = lerpf(d.lean, want, minf(1.0, dt * 6.0))
	if b < 0 or absf(d.lean) < 0.005:
		return
	var bas := Basis(Vector3.UP, d.yaw) * Basis(Vector3.BACK, d.lean)
	bas.z *= d.clip  # the map edge's clip along its length, as `_write` gives every car
	for r in 3:
		buf[b + r * 4] = bas.x[r]
		buf[b + r * 4 + 1] = bas.y[r]
		buf[b + r * 4 + 2] = bas.z[r]


## actor.gdshader reads shape and mode from the same float. The DEV lineup uses this packing too.
static func body_alpha(kind: int, shape: int, lights := false, dress := DRESS_NONE, hazard := false) -> float:
	if kind == Kind.POLICE or (kind == Kind.BUS and shape == Models.BUS_FIRE):
		return float(shape) + (8.0 if lights else 4.0)
	if kind == Kind.CAR and dress != DRESS_NONE:
		return float(shape + 4 * (dress + 2))
	if kind == Kind.VAN and hazard:
		return float(shape + 8)
	return float(shape)


# --- the night-buses loop: the N sign, stops, extra buses ------------------------------------

## Apply the requested sign once the bus mesh exists, including requests made during setup.
func _apply_bus_sign() -> void:
	_mm[Kind.BUS].mesh = _body_mesh(Kind.BUS)
	_near_fleet.set_night(night_sign)


## The four-by-five N, with contiguous pixels merged into two vertical bars.
const N_GLYPH := [Rect2i(0, 0, 1, 5), Rect2i(3, 0, 1, 5), Rect2i(1, 1, 1, 1), Rect2i(2, 2, 1, 1)]


## The bus with its night route sign: models.gd's bus plus a dark display with an amber N
## (LIT_SIGN: it glows with the city's lights) on both sides by the front door, the back and
## over the windscreen, merged into the bus's one surface (one mesh, made once).
static func night_bus_mesh(rich: bool = Models.rich_road) -> ArrayMesh:
	if _bus_night.has(rich):
		return _bus_night[rich]
	_bus_night[rich] = Models.family([_night_bus_shape(Models.BUS_ARTIC, rich),
			_night_bus_shape(Models.BUS_SOLO, rich), _night_bus_shape(Models.BUS_FIRE, rich),
			_night_bus_shape(Models.BUS_LORRY, rich)])
	return _bus_night[rich]


static func _night_bus_shape(which: int, rich: bool) -> Models.Shape:
	var s := Models.bus_shape(which, rich)
	if which == Models.BUS_FIRE or which == Models.BUS_LORRY:
		s.xform = Models.gone(Vector3(0.0, 1.5, 0.0))
	var plate := Models.fin(Color("#16171b"))
	var lit := Models.fin(Color("#ffb21e"), Models.LIT_SIGN)
	var back := 6.0 if which == Models.BUS_SOLO else 9.0
	var front := -back
	# A side's right as seen from outside it: -z on the +x side, +z on the -x side.
	for sgn: float in [-1.0, 1.0]:
		_n_sign(s, Vector3(sgn * 1.262, 2.12, front + 2.45), Vector3(0, 0, -sgn), Vector3(sgn, 0, 0),
				Vector2(1.2, 1.0), 0.19, plate, lit)
	_n_sign(s, Vector3(0.0, 2.44, back + 0.016), Vector3.RIGHT, Vector3.BACK, Vector2(1.0, 0.8), 0.15, plate, lit)
	_n_sign(s, Vector3(0.0, 2.56, front + 0.1), Vector3.LEFT, Vector3.FORWARD, Vector2(0.9, 0.72), 0.13, plate, lit)
	return s


## A dark plate `size` (w, h) at `centre` facing `out`, with N_GLYPH on it in `px` m pixels.
static func _n_sign(s: Models.Shape, centre: Vector3, right: Vector3, out: Vector3, size: Vector2, px: float,
		plate: Array, lit: Array) -> void:
	var up := Vector3.UP
	var hw := right * size.x * 0.5
	var hh := up * size.y * 0.5
	s.quad(centre - hw - hh, centre + hw - hh, centre + hw + hh, centre - hw + hh, plate, out)
	var o := centre - right * px * 2.0 + up * px * 2.5 + out * 0.006
	for rect: Rect2i in N_GLYPH:
		var a := o + right * px * rect.position.x - up * px * rect.position.y
		var width := right * px * rect.size.x
		var height := up * px * rect.size.y
		s.quad(a, a + width, a + width - height, a - height, lit, out)


## The buses out now (traffic and buses.gd's).
func buses() -> Array[Driver]:
	var out: Array[Driver] = []
	for d in _active:
		if d.kind == Kind.BUS and not d.lorry:
			out.append(d)
	return out


## A bus from the pool on lane (e, lane) at s, standing (buses.gd: a ring bus, the one that
## comes for the player's horn); null if the pool is empty. Not persistent: the caller decides.
func add_bus(e: int, lane: int, s: float) -> Driver:
	if not _ready_done or _free_slots[Kind.BUS].is_empty() or _free.is_empty():
		return null
	var look: Dictionary = Models.TRAFFIC[Kind.BUS][0]
	var d: Driver = _free.pop_back()
	_clear_racer(d)
	d.kind = Kind.BUS
	d.slot = _free_slots[Kind.BUS][_free_slots[Kind.BUS].size() - 1]
	_free_slots[Kind.BUS].resize(_free_slots[Kind.BUS].size() - 1)
	_counts[Kind.BUS] += 1
	d.size = look["size"]
	d.length = d.size.z
	d.shape = 0
	d.paint = Color(look["paint"][0])
	d.speed_factor = 0.85
	d.accel_factor = 0.7
	d.persistent = false
	d.ghost = false
	d.node = null
	d.core_only = false
	d.parked = false
	_start(d, e, lane, s)
	Manners.assign(d, _manner_rng)
	d.v = 0.0
	return d


## Road life stage 3 (road_life.gd): the fire engine (the BUS pool's models.gd BUS_FIRE) on lane
## (e, lane) at s, tagged "fire" so buses.gd never takes it for a stop; persistent until remove();
## null if the pool is empty.
func add_fire_engine(e: int, lane: int, s: float) -> Driver:
	if not _ready_done or _free_slots[Kind.BUS].is_empty() or _free.is_empty():
		return null
	var look: Dictionary = Models.TRAFFIC[Kind.BUS][Models.BUS_FIRE]
	var d: Driver = _free.pop_back()
	_clear_racer(d)
	d.kind = Kind.BUS
	d.slot = _free_slots[Kind.BUS][_free_slots[Kind.BUS].size() - 1]
	_free_slots[Kind.BUS].resize(_free_slots[Kind.BUS].size() - 1)
	_counts[Kind.BUS] += 1
	d.size = look["size"]
	d.length = d.size.z
	d.shape = Models.BUS_FIRE
	d.paint = Color(look["paint"][0])
	d.speed_factor = 1.0
	d.accel_factor = 1.0
	d.persistent = true
	d.ghost = false
	d.node = null
	d.core_only = false
	d.parked = false
	_start(d, e, lane, s)
	d.tag = "fire"
	d.v = 0.0
	return d


## A lorry of haulier `company` (fleet_looks.gd LORRY_LIVERIES) on lane (e, lane) with its middle at s,
## standing, for tests and staged pictures; `roll` picks its cab and trailer; null if none is free.
func add_lorry(e: int, lane: int, s: float, company: int, roll: int) -> Driver:
	var d := add_bus(e, lane, s)
	if d == null:
		return null
	d.shape = Models.BUS_LORRY
	d.size = Models.TRAFFIC[Kind.BUS][Models.BUS_LORRY]["size"]
	d.length = d.size.z
	d.lorry = true
	lorries.out += 1
	Lorries.paint(d, company, roll)
	_choose_next(d)
	_place(d)
	return d


## Sends bus `d` to stop with its front at s on edge e (its route `dist`: graph.distances_to the
## edge's end), pulled `pull` m towards the kerb, for `wait` s (INF: until let_go). It keeps out
## of the band's thinning while on its way (persistent) and runs no reds.
func send_to_stop(d: Driver, e: int, s: float, dist: PackedFloat32Array, wait: float, pull: float) -> void:
	if d.move_reservation >= 0 or d.move_request >= 0:
		_lane_moves.interrupt(self, d)
	d.halt_e = e
	d.halt_s = s
	d.halt_wait = wait
	d.halt_pull = pull
	d.halting = false
	d.persistent = true
	d.route = dist
	d.finish = graph.e_b[e]
	d.arrived = false
	if not d.in_conn and not d.parked:
		_choose_next(d)
	d.run_red = false


## Ends a bus's stop (or its way there): it drives on as any bus, out of the kerb's pull.
func let_go(d: Driver) -> void:
	var was := d.halting
	d.halt_e = -1
	d.halting = false
	d.persistent = false
	d.tag = ""
	if d.reg >= 0 and not d.in_conn and d.move_state < Manners.Move.COMMIT:
		d.off_target = graph.lane_offset(d.edge, d.lane)
	stop_racing(d)
	if was:
		bus_left.emit(d)


## True if the driver is still the same pooled car (kind and slot unchanged since `slot`).
static func same(d: Driver, kind: int, slot: int) -> bool:
	return d != null and d.active and d.kind == kind and d.slot == slot


## A bus's way to its stop, each frame it drives on the stop's edge (_drive): the gap to the
## stop's line (INF: not there yet); standing, it pulls in and counts its wait down.
func _halt_gap(d: Driver, dt: float) -> float:
	if d.halting:
		var off := graph.lane_offset(d.edge, d.lane) + d.halt_pull
		d.off_target = off
		if d.halt_wait < INF:
			d.halt_wait -= dt
			if d.halt_wait <= 0.0:
				let_go(d)
				return INF
		return 0.0
	if d.arrived:
		let_go(d)
		return INF
	var e := d.edge
	var g := INF
	if not d.in_conn and e == d.halt_e:
		if d.lane < graph.e_lanes[e] - 1:
			_change_lane_to(d, graph.e_lanes[e] - 1, Manners.MoveReason.BUS_STOP)
		g = d.halt_s - (d.s + d.length * 0.5)
	elif d.next_edge == d.halt_e and d.next_edge >= 0:
		# The stop is just past the junction ahead (a short edge): look through it.
		var rest := d.conn_len - d.cu if d.in_conn else graph.e_s1[e] - d.s + d.conn_len
		g = rest + d.halt_s - graph.e_s0[d.halt_e] - d.length * 0.5
	else:
		return INF
	if g < -3.0:
		# Driven past it (pushed, or put down beyond it): no stop this time.
		let_go(d)
		return INF
	if not d.in_conn and e == d.halt_e and d.lane < graph.e_lanes[e] - 1 and g < BUS_LANE_LAST:
		if d.move_request >= 0 or d.move_reservation >= 0:
			return maxf(g + MIN_GAP, 0.0)
		# F 2026-12-17 (buses "stand in the middle of the road"): the kerb lane was never free
		# alongside, and a bus does not stand in an inner lane of a street, blocking it: it drives on.
		let_go(d)
		return INF
	if g < 1.2 and d.v < 0.4 and d.move_reservation < 0:
		d.halting = true
		d.v = 0.0
		bus_halted.emit(d)
		return 0.0
	# The driver model keeps MIN_GAP to a stop line: the stop's line is that much further on.
	return maxf(g + MIN_GAP, 0.0)


# --- traffic-light lamps --------------------------------------------------------------

## A lamp box through each signal head's red, amber and green lights, coloured by
## its junction's controller. It shows on both faces of the head, so the light
## reads from wherever the camera looks.
## A count or stride mismatch invalidates the whole positional join (no heads at all, as a
## test map without signals has, is not a mismatch: there is nothing to bind).
func _build_lamps(signals: Array) -> void:
	var poles: PackedInt32Array = graph.poles
	if signals.is_empty():
		return
	if signals.size() % 3 != 0 or poles.size() % 2 != 0 or signals.size() / 3 != poles.size() / 2:
		push_error("Traffic signal binding count mismatch (%d signal values, %d binding values)" % [signals.size(), poles.size()])
		return
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.28, 0.28, 0.36)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	var cells: Dictionary[Vector2i, int] = {}
	var spots: Array[Array] = []  # per cell, its lamps' transforms
	for i: int in range(signals.size() / 3):
		var c := poles[i * 2]
		if c < 0:
			continue
		var x := float(signals[i * 3])
		var z := float(signals[i * 3 + 1])
		var t := Transform3D(Basis(Vector3.UP, float(signals[i * 3 + 2])), Vector3(x, map.terrain_height(x, z), z))
		var key := c * 2 + poles[i * 2 + 1]
		if not _lamp_slots.has(key):
			_lamp_slots[key] = PackedInt32Array()
		var cell := Vector2i(floori(x / LAMP_CELL), floori(z / LAMP_CELL))
		if not cells.has(cell):
			cells[cell] = spots.size()
			spots.append([])
		var here: Array = spots[cells[cell]]
		_lamp_slots[key].append_array(PackedInt32Array([cells[cell], here.size()]))
		for y in [3.65, 3.35, 3.05]:
			here.append(t * Transform3D(Basis(), Vector3(0, y, 0.2)))
	# Halos: the same spots, a billboard each, coloured like the lamp (black when off).
	var glow := ShaderMaterial.new()
	glow.shader = load("res://shaders/glow.gdshader")
	glow.set_shader_parameter("billboard", true)
	glow.set_shader_parameter("radial", true)
	glow.set_shader_parameter("lift", 0.6)
	glow.render_priority = 1
	var quad := MapBuilder.halo_quad(1.5)
	for here: Array in spots:
		var lamps := _lamp_batch(mesh, mat, here, LAMP_OFF)
		_lamps.append(lamps.multimesh)
		var halos := _lamp_batch(quad, glow, here, Color.BLACK)
		halos.visible = false
		halos.add_to_group("night_lights")
		_halos.append(halos.multimesh)
	_lamp_state.resize(graph.ctrl_pos.size() * 2)
	_lamp_state.fill(-1)
	_lamp_keys = PackedInt32Array(_lamp_slots.keys())


func _lamp_batch(mesh: Mesh, material: Material, spots: Array, colour: Color) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = spots.size()
	var box := AABB((spots[0] as Transform3D).origin, Vector3.ZERO)
	for k in spots.size():
		var at: Transform3D = spots[k]
		mm.set_instance_transform(k, at)
		mm.set_instance_color(k, colour)
		box = box.expand(at.origin)
	mm.custom_aabb = box.grow(2.0)
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = material
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)
	return mmi


func _update_lamps() -> void:
	_lamp_turn = (_lamp_turn + 1) % LAMP_STRIDE
	for n in range(_lamp_turn, _lamp_keys.size(), LAMP_STRIDE):
		var key := _lamp_keys[n]
		var state := graph.light(key / 2, key % 2)
		if state == _lamp_state[key]:
			continue
		_lamp_state[key] = state
		var red := state == LaneGraph.RED or state == LaneGraph.RED_AMBER
		var amber := state == LaneGraph.AMBER or state == LaneGraph.RED_AMBER
		var green := state == LaneGraph.GREEN
		var poles: PackedInt32Array = _lamp_slots[key]
		for i in range(0, poles.size(), 2):
			var lamps := _lamps[poles[i]]
			var halos := _halos[poles[i]]
			var first := poles[i + 1]
			lamps.set_instance_color(first, LAMP_ON[0] if red else LAMP_OFF)
			lamps.set_instance_color(first + 1, LAMP_ON[1] if amber else LAMP_OFF)
			lamps.set_instance_color(first + 2, LAMP_ON[2] if green else LAMP_OFF)
			halos.set_instance_color(first, HALO[0] if red else Color.BLACK)
			halos.set_instance_color(first + 1, HALO[1] if amber else Color.BLACK)
			halos.set_instance_color(first + 2, HALO[2] if green else Color.BLACK)
