# City AI: cars, police, trams, trains and people

How the city moves by itself. Everything here is built to be cheap: cars ride on the lane graph
instead of physics, people are instances in one MultiMesh, and decisions run a few times a second.

## 1. The layers

```
lane_graph.gd   the road network baked from OSM: directed edges, lanes, junction curves, lights
     │
traffic.gd      every AI car: one Driver per car on the graph, drawn as one MultiMesh per kind
     ├─ rivals.gd        named racers: wander as traffic, race with race_to / stop_racing
     │    ├─ race_session.gd  one race's mechanics: the course, the racers, their plans, effort and order
     │    ├─ race_planner.gd  a racer's plan: seconds to the finish from every street, by its own skill
     │    ├─ race_line.gd     a racer's line: its place on the ground and a speed for every metre of its way
     │    ├─ race_signals.gd  a racing rival's lights: brake lights, indicators, hazards, headlight flash, wobble
     │    └─ race_report.gd   a race's two ways and what decided it, for the result card and its picture
     ├─ police.gd        patrol cars (POLICE kind) + perception + the chase state machine
     │    └─ police/     beehave trees that only move a unit's car (5 Hz, ticked by hand)
     ├─ buses.gd         buses on traffic's BUS pool, sent to stops (send_to_stop / let_go)
     ├─ bike_riders.gd   mopeds and motorbikes (traffic's BIKE kind): their meshes, and the thrown
     │                   rider and sliding bike when the player's car hits one (a pool of 4 crashes)
     ├─ crazy_drivers.gd voices for traffic's crazy racer-mode cars
     │    └─ crazy_route.gd  their fares: a RaceSession each, the racers' driver to a junction 0.6-1.5 km off
     ├─ crash_scenes.gd  two parked cars and a police car on a main road ahead, a taxi check, or a
     │                   laweta loading a car off the pavement (VAN pool shapes 2-3); a taxi
     │                   check's passenger hails the player (rides.gd offer_stranded), a courier's
     │                   van on its hazards, or a night sobriety check (road_rules.gd sober_*)
     ├─ road_life.gd     the ambulance on a call behind the player (police pool shape 2, racer driver
     │    │              to a hospital) or the fire engine (BUS pool shape 2, to a fire), the honk
     │    │              at a green, the Elka's lines, the wedding convoy (traffic.gd add_car,
     │    │              DRESS_*: CAR pool) (docs/design/road-life.md)
     │    └─ road_rules.gd  its pure rules: respect for giving way, blocking, a hit at fault
     └─ loud_cars.gd     a supercar meet parked by the road
trams.gd, tram_fleet.gd, old_tram.gd   trams on the baked rails, same lights as cars
trains.gd                               trains on the baked railway tracks
campus_cart.gd                          the University guards' cart on a fixed campus ring
pedestrians.gd  walkers on footways in one MultiMesh, plus fixed "slots" other systems rent
     ├─ crowds.gd        queues, roof crowds, river people (still figures, same mesh); kind `bar` seats the boulevard bars (Landmarks.bulwar_bar_plans), the steps site also owns their props MultiMesh (steps_props.gdshader) and the mandat target (`steps_fine`)
     ├─ city_life.gd     dog walkers, cyclists, runners, Hyrax, the Wiralek trend cycle,
     │                   the Kukuryźnik e-scooter riders (docs/design/kukuryznik.md)
     │   ├─ boulevard_life.gd  the Vistula steps' life: police/Straż patrol with a dog, walkers, queues, scooters (closed-form poses)
     │   └─ kladka_life.gd     the footbridge's walkers, cyclists, scooters (closed-form poses on the bridge's line)
     ├─ packs.gd         running clubs and coffee crowds
     ├─ fans.gd          football fans on match evenings
     └─ wellness.gd      sound healing, yoga and other park circles
plac_zamkowy_life.gd   tourists and a pigeon flock on Plac Zamkowy (own MultiMeshes, sleeps beyond 190 m, same flush rule as eggs.gd); also the Christmas tree's light-up ramp (shader global tree_light)
  └─ zamkowy_christmas.gd  its Christmas evening: the tree-lighting crowd (phones up, a cheer at the star), Santas by the stage, Santa's sleigh with the flying boars (santa_sleigh.gd, boar.gd) circling over the castle; shown only after dusk
```

| Street measurement | Owner and interface |
| --- | --- |
| `street_exposure.gd` | Debug registry owned by `dev_harness.gd`. Crash scenes, road life, city life, pedestrians, crowds, packs and police report their own lifecycle transitions. The report polls physical actions at up to 5 Hz against the HUD-inset camera view and road level. Dialogue exposure follows the bubble owner’s displayed layout. See [the street plan](../design/chases-and-living-street.md). |

## 2. Traffic (`traffic.gd`, `lane_graph.gd`)

- **A Driver is a cursor on a lane**: edge `e`, lane, distance `s`, speed. It follows the lane at
  the road's speed, picks a random way at junctions (`next_lane`), keeps its gap with a simple
  intelligent-driver model (`ACCEL`, `DECEL`, `HEADWAY`, `MIN_GAP`), stops at red lights
  (`light`) and for the player's car.
- **Bikes are a traffic kind** (`Kind.BIKE`, F 2026-12-20): a share of town-car spawns (`BIKE_SHARE`,
  own generator) become a moped or motorbike of models.gd TRAFFIC[BIKE], each with its top speed,
  pace and pull; they lean into turns and give way to sirens like the band (`gives_way`). They get
  no physics body: `_bike_hits` sweeps the car's own box against theirs each physics step and hands
  a hit to `bike_riders.gd` (the fly-off) and `bike_hit` (the car's light answer, collide_rules.gd
  `bike_keep`, through car.gd `apply_soft_cost` in main.gd). Check: `check_bike_riders`.
- **It exists only near the view.** Cars appear and vanish out of sight, so the count stays near a
  target from how much road is on screen (`MAX_CARS` 140 pool). The governor and the Traffic
  setting scale that share. Cars out of sight update every other frame.
- **Collision only close by.** A small pool of kinematic bodies (`BODIES` 12 within
  `BODY_RANGE` 40 m) gives the nearest cars a collider. A hit car is shoved and dazed
  (`on_player_bump`, `_shove`), then drifts back into its lane.
- **Kinds**: CAR, TAXI, VAN, BUS, POLICE, NODE (a car drawn by its own node, like a rival). Each
  kind's MultiMesh draws a family of shapes picked in the instance's custom data.
- **The API other systems use** (never move a Driver's fields by hand): `add_node_driver`,
  `add_ghost`, `remove`, `teleport`, `race_to(d, finish, dist, plan)`, `stop_racing`, `reroute`,
  `turn_next`, `remaining`, `add_police`, `park` / `unpark`, `add_parked_car`, `lane_free`,
  `set_lights`, `add_bus`, `send_to_stop`, `let_go`; for a race also `race_density()` (the
  town's traffic as it is now), `race_delay` (what it costs a racer on a street) and the signal
  `turned_back` (a racer found its street blocked).
- **Routes** come from the lane graph: `distances_to(node)` once per target gives the cost from
  every node, then every car just takes the cheapest next edge. `snap(p, reach, heading,
  ground_only=...)` puts a point on a lane; pass `ground_only` for anything on the street level
  (tunnels and decks share x/z with the street).

## 3. Racers (`rivals.gd`, design in docs/design/race-ai.md, tuning in docs/design/race-ai-tuning.md)

Rivals are traffic Drivers with a personality. The race AI rebuild is four layers plus a profile
and a race object: RaceNav (where a car can go, with race links), RacePlanner (seconds to the
finish per racer), RacePath (racing line and speed per metre), RaceDriver (overtakes, collisions,
recovery), RacerProfile and RaceSession. Difficulty comes from each rival's skill plus a gap
catch-up in `race_session.gd` (F 2026-11-19: up to x1.6 at 2.5 s behind; since 2026-12-13 every racer pulls on the
player's own speed curve, `pull_curve.gd`); ADR-0039 and
docs/design/chases-and-living-street.md move all chase and race help to bounded profiles in
`game/data/chase_profiles.json`. All eight steps are built (race-ai.md section 8, 2026-11-14):

- **The profile** is a rung's racer stats in `ladder.gd` (how much of the car it uses, its
  mistakes, what it knows of the town's traffic and how it weighs a street with no way past);
  `RaceSession.arm_racer` puts them on the Driver, and the rival rolls its own dice (`race_rng`).
- **The race session** (`race_session.gd`, step 6b part 1a: a `RefCounted` a race, no HUD, no
  words, no pay): the course (the junctions in order, the last the finish and its circle), its
  racers (a Driver each, the profile, the shortcuts, per leg the distances and the plan), the
  start (`arm_racer`, `race_to`), the legs, the effort (`pace_tick`, 5 Hz `rank`), the order, the
  reroutes after `turned_back` / `hop_refused`, the lights' tick and the end. `rivals.gd` (the
  ladder, the guided first race, Trzy mosty) and the race bench (`race_bench.gd` `race`) both race
  on it; the words, cards, ghost, the player's checkpoints and the pay stay theirs.
- **The plan** (`race_planner.gd`, one `RacePlanner` for the map, one `Plan` a race or a leg): a
  search back from the finish gives this racer's seconds to go from every street, with the
  shortcuts it knows and the delay it expects from the town's traffic (`Traffic.race_delay`,
  fitted on the bench by `tools/race_traffic.sh`). `race_to` takes the plan; at every junction
  the Driver asks it (`choose`), so it takes the quickest way and not the shortest. `rivals.gd`
  searches the plan a slice a frame from the challenge on (`_plan_tick`), never in one frame.
- **The line** (`race_line.gd`, one `RaceLine` in `traffic.gd` for the map): a racer with a plan
  drives its way as one line inside its lane and its junctions' room, with a speed for every
  metre from its grip and its brakes, so it brakes before a bend and holds it like the player's
  car. A stretch of line between two long streets is built once and shared by every racer. The
  Driver's rail stays (`s`, `cu`, lanes, gaps, lights): only its place on the ground (`_place`,
  `_line_at`) and its top speed for the frame (`_line_ahead`) are read from the line, and it asks
  its plan for its streets 100 m ahead (`way`). A racer beside its line (a pass, a lane change)
  is `line_dyn` m off it, and `_line_busy` says where no sideways move may start (in a corner).
  `check_race_line` builds every stretch of the map and holds the line to its room.
- **A blocked street**: the Driver shuts it in its plan (`block`), turns round in a two-way
  street or backs out of a one-way one, and `turned_back` tells `rivals.gd` to count the metres
  left without it (`reroute`).
- **The finish** is one line for both cars. A street race's finish is a circle
  (`FINISH_RADIUS`), and where another road runs through it (`RacePlanner.ends`: 8 of the 11
  finishes, and Trzy mosty's) the line runs across that road where it enters the circle, in
  whichever lane. The plan, the metres left (`Plan.metres`, `RacePlanner.links`), the rival's
  `arrived`, the player's `Rivals.home_at` and the minimap's route (`route_line.gd`) all end
  there. A new finish needs nothing: its roads are found from the map.
- **Out of the town's cars** (traffic exists only round the view) a racer pays the delay its
  streets would have cost, as ground not covered (`AWAY_*`), so a race out of sight is not a race
  on empty streets.
- **Told apart** (step 6a). A rival's own numbers in `ladder.gd` beyond its pace: `dare` (the
  clear oncoming road a pass needs), `indicate` and `flash` (how early it indicates, how soon it
  flashes its headlights at a slower car), `home` (districts whose every shortcut and yard it
  knows: `RaceCuts.links`' `home`). **The lights** (`race_signals.gd`) are read from the Driver
  every frame of a race by `rivals.gd` (`_signal_tick`) and never change how it drives: `tick`
  is pure (a `State`, the Driver, the graph), `build` makes four lamp meshes on the rival's
  `body` node, shown only while lit. A new thing a rival should be seen to do is a field on the
  Driver that `tick` reads, not a second copy of the decision. **The report** (`race_report.gd`)
  keeps both cars' ways through a race and at its end names what decided it (the route, the
  standing, the pace); `rivals.gd` adds its lines to the result card and its picture
  (`RaceReport.Sketch`) through `hud.set_card_art`.
- **On the activity kit** (2026-11-14, tech-debt TD-1): `rivals.gd` extends `activity.gd`. Its six
  states stay (`state`: cruise, the prompt behind a rival, the challenge, the countdown, the race,
  the result); the first two are the kit's idle phase, the rest its run (`start()` where a race
  begins). The kit holds the result card (the race's own: only its OK ends the race, and it comes
  back if another card covers it), the status line, the race's flag (the kit's beacon, placed by
  the race at the finish's and the bridges' own heights), the ✕ (`drop`: a race given up gets its
  lose card) and the end (`_ended`: back to cruise). A challenge, Halina's roll-up and the Trzy
  mosty start marker come only while the director says so (`free_now`: no other activity of the
  kit is on; `request_up`: no other's request card is up beside the road). The camera does not
  turn to look at the finish (`target_source` "race") and the race is the main line's target while the
  guide runs or when it is the final or the next rung's race (`main_target`, `main_race`). The script keeps the rivals, the challenge, the words, the pay, the talk,
  the ghost and the player's checkpoints. It wires itself (TD-4 b11): `install` takes its fields from the
  game's ctx, `setup_in` gives `setup` the map data (the finishes, the Trzy mosty route), and `joined`
  makes `--ladder` and `--trzy-mosty`'s preset.
- The night club's pack race (`street_meet.gd`, `ladder.gd` `CLUB`) races on the session too
  (step 6b part 1b): a plan, a racing line, shortcuts and lights each, and no report. The
  autopilot's ghost and Halina's roll-up behind the car before the first race (`call_first`)
  still go by metres (no plan), and only the ladder races and the final have a report. The
  police chasers drive it too, on a session of their own (step 6b part 2, section 4), and so do
  the crazy drivers, a session each to their fares (step 6b part 3, `crazy_route.gd`).

The rebuild is done: passing, contact and recovery (step 4b), race links and wrong-way hops
(steps 5 and 5b) are in. A new race mode uses RaceSession instead of its own ranking. What is
left open is in docs/design/tech-plans-review.md section 4 (two drivers in `traffic.gd`, switched
by `lined(d)`; the police's search, escort and roadblocks on the old one; the marks that run only
locally). Every race change reports `tools/race_bench.sh` before and after (`check_race_bench`,
`check_race_planner`, `check_race_line`).

| Tool | Responsibility |
| --- | --- |
| `lane_driver.gd` | Shares sampled lane and connector routes and Point steering between `check_lane_drive.gd` and the real-car bench. The faster bots use `race_line.gd` for curvature and braking speeds based on the player car's limits. |
| `real_car_bench.gd` | Graph-only race scenarios for `check_race_bench.gd`. Each process runs one fixed 60 Hz draw with a real `Car`, collision-enabled `Traffic` and the production race sessions. |

## 4. Police (`police.gd`, `police/`)

The gentle police: warnings and jokes, never a fine. Read docs/design/police.md before a change.

- **Perception** once every 0.2 s for every unit: distance, a 180° cone, sight through the roof
  grid, the player's lane and limit. Offences: speeding past a patrol, red light, wrong way, a bump.
- **One state machine in police.gd**: CALM, LIZAK, CHASE 1-3, SEARCH, PULLOVER, then a cooldown.
  Every chase ends by itself.
- **Beehave trees only move cars** (`police_unit.gd`, `police/bt/*`), ticked by hand at 5 Hz.
- **The chasers' way** (`police/chase_route.gd`, racer AI step 6b-2): the replan rule (one chaser a
  frame, once a second, to the end of the player's street) and the chase's `RaceSession`: the
  chasers drive the racers' driver (ladder.gd `POLICE`: a plan, the racing line, honest corners),
  their goal remade only when it moves (`retarget`), their top the chase's own (`v_cap`). The race
  bench's `chase` races drive the same object, old driver against new. The search, the escort, the
  blockers and the roadblocks still drive the old way (no plan).
- **City guards** on foot (`police/guards.gd`, `guard_unit.gd`) are fixed pedestrians with a tree.
- **The pull-over talk** is Dialogue Manager (`game/dialogue/police.dialogue`,
  `police_balloon.gd`, `police_talk.gd`); words in `data/dialogue.json`.
- **Rule from CLAUDE.md**: new behaviour that chooses between several actions decides on Beehave
  first (docs/ADDONS.md). Default: not used outside the police and authored scenes.

## 5. Rail (`trams.gd`, `tram_fleet.gd`, `old_tram.gd`, `trains.gd`)

Trams follow OSM track pieces, stop at platforms, obey the car lights and brake for anything in
their swept width (`AHEAD_REACH` along the curve). The fleet has four looks. Trains run on the
railway tracks and come in and out at the map edge.

`campus_cart.gd` is not rail but keeps the same pattern: one code-built vehicle on a fixed ring
round the University lawn (an AnimatableBody3D), stopping for a car GAP m ahead in its lane and at
the guards' kiosk once a lap; it hides and drops its collider far from the view. It is not a
traffic Driver because the campus paths are not in the lane graph.

## 6. People (`pedestrians.gd` and its renters)

- **One MultiMesh, about 60 walkers** (`MAX`, scaled by quality), legs swung in `actor.gdshader`.
- **Fixed slots in the same MultiMesh** are rented by other systems for +0 draw calls:
  `set_fixed` (trap officers, guards), `set_guest` (city life), `set_stop` (bus stops),
  `set_scene` (crash scenes). The slot ranges are agreed by hand today (tech-debt TD-6).
- **Crowds, packs, fans, wellness** draw still or looping figures in the same person mesh and
  material. They switch on by the game clock and place (`hours`, weekdays).
- Traffic owns `walker_index.gd` for the live shortcut check. Pavement walkers, active crowds
  and city-life dog walkers and runners publish their positions on their existing updates.
  Reusable eight-metre buckets and sweep storage hold one second of predicted movement. Owners
  update membership as figures appear or leave. Traffic checks each driver's approach at
  staggered 10 Hz, on a new trajectory and at entry. Forward and reverse motion in a cut check
  the index every update. Crowds defer stationary figures whose slots overlap a committed cut.
- **The leap** (`leap`, F's scooter chaos): walkers ahead of a Kukuryźnik hop to the far side of their
  footway; the shout is city_life.gd's, through the chatter budget.
- **Schodki nad Wisłą life** (`boulevard_life.gd`, 2026-11-19): pure closed-form poses (a function
  of the clock, no state) for a Policja or Straż Miejska patrol (with a dog at night), evening and
  day walkers, the food queues and scooter/rollerblade riders along the Vistula steps by Kopernik.
  `city_life.gd` writes them into guest slots (`BLVD_BIT` in `_shown`, 7.5 Hz), the dog MultiMesh and
  one small `Scooters` MultiMesh (the bike family's four shapes were taken: +1 draw call). Not
  Beehave: one fixed loop per figure. Lines: `policja_bulwar` (`say_ambient`).
- **Kładka Abakanowicz life** (`kladka_life.gd`, 2026-11-20): the same pattern on the footbridge's
  line (the map's `kladka` stamp): walkers, joggers, families, cyclists (the `Scooters` family's
  third shape, +0 draw calls), scooters and a rollerblader. `city_life.gd` runs it on the steps'
  bit and slots when the view is near the bridge instead (the two lie 620 m apart). The sitters on
  the seating bays and the railing's standers are crowds.gd kind `kladka` (two sites, the steps'
  evening curve). Lines: `kladka` (`say_ambient`). Not Beehave, not Dialogue Manager.
- **The dive and the bump** (fun drives lane C, 2026-12-10): `dive` makes walkers in the player's
  car's way dive clear (a pitched pose in the same MultiMesh, down, up, back onto the footway);
  city_life.gd calls it at 15 Hz and says one `walker_dive` line. A Kukuryźnik or Pędzik the car
  drives at is bumped (`bumped`, `_bump_step`: wobble, soft fall, get up, a `bump` line) while the
  clearing keeps him off the car. Nobody is hurt and neither pays anything (tone rule). +0 draw calls.
- **Reactions** go through bubbles and the chatter budget (`say_reaction`, `say_ambient`), never a
  private cooldown.

## 7. Adding city behaviour: the checklist

1. A new kind of car: a traffic kind or shape in `models.gd` + `traffic.gd`, not a new node per car.
2. A car that must do something special: a `Driver` from traffic's API (`add_node_driver`,
   `race_to`, `park`), so it still keeps gaps and stops at lights.
3. A new group of people: rent slots from `pedestrians.gd` or draw in the person mesh; no new
   material, no sun shadow.
4. Timing: run decisions at 5-10 Hz or on a timer, not every frame. Report the script time from
   `--bench` before and after.
5. Words: `data/dialogue.json` group and `bubbles.say_*` with the right chatter class.
6. Add a check in `game/tools/check_*.gd` (the existing ones: `check_police`, `check_crowds`,
   `check_city_life`, `check_kukuryznik`, `check_buses`, `check_trains`, `check_crash_scenes`, `check_race_bench`,
   `check_race_planner`, `check_race_line`).

## 8. The town: planned, not built

Town traffic, walkers, trams and buses have no plan of their own yet; the racers' rebuild is
complete. A first outline is in docs/design/tech-plans-review-2.md section 7 (2026-11-15): T0 a
town census (a number for "alive"), T1 lane links from `turn:lanes` (RT-2, parked by F), T2 the
seam between the rail car and the line car in `traffic.gd` written into this page, T3 walkers
that answer the car, T4 one population budget (TD-7), T5 trams and buses on a timetable. T0 and
T2 need no answer from F. No new behaviour goes into `traffic.gd` before T2.

Wawa-life (docs/design/wawa-life.md, F 2026-12-05) is how the town feels alive without a city
director or off-screen agents: each owner of a happening (packs.gd, fans.gd, rave.gd, crowds.gd,
city_life.gd, event_day.gd) keeps its own hours on the game clock, and `city_now.gd` only asks them
what is on now, for KEBAB FM's host (step 1). Gatherings, the "what's new" radio, rush hour (after
T2), closures and road works follow in that page's order.
