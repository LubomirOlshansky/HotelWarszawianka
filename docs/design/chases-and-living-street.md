# Fun chases and a living street: the build plan

F, 2026-12-12: "make chasing the police, rivals and quest cars really fun (tie the chaser to our
car, don't get stuck in jams, cut corners, no U-turns, balance it) and make something happen on
the road every 20-30 seconds, people scattering, streets that feel alive; document it properly
and fit it into our architecture."

This page is the plan that the code follows. It comes from two read-only gpt-6.3-astra analyses
of main 42a1674 (raw reports: `/mnt/project-files/astra-chases-city-2026-12-12/`; F's summary
doc: https://claude.ai/artifact/Ad1KFJ4iaVh1w7XA5SMrVE), rewritten by Opus into owners, PRs and
checks. The global decision it adds is [ADR-0039](../architecture/decisions/0039-one-chase-stack.md);
the street half applies [ADR-0021](../architecture/decisions/0021-living-city-no-director.md).

## 1. What is wrong today (measured or read in code)

**Chases** (all on the shared racer stack: RaceSession, RacePlanner, RaceLine, traffic.gd's racer
driver, ladder.gd profiles; city-ai.md section 3):

- The chasers forget. `police/chase_route.gd` retargets the chase's session when the player's
  street end moves; `RaceSession.retarget` (race_session.gd:466-488) drops every racer's plan and
  distance table, and `traffic.gd` (1872-1890) its planned edge, future path and turn-back
  memory. A good decision is lost each time the player crosses a junction: the main cause of the
  silly U-turns.
- They read the player's live position until SEARCH starts (police.gd:613-636), so they "know"
  turns they never saw, and every unit aims at the same point (a conga line, no interception).
- Rubber band: races have a strong one (catch-up from 0.5 s behind to x1.6 at 2.5 s, up to
  42 m/s, with extra accel and brakes: race_session.gd:41-81, traffic.gd:3186-3216; F's
  2026-11-19 "hardcore for all"). Police have none: a cap of 0.8 of the player's permanent top (0.7
  after 30 s), so on an avenue a clean player opens ~6 m/s and the chase is lost in ~17 s.
- Jams: a car yielding to a siren slows to 5 m/s for 3 s even on a one-lane street (a moving
  roadblock); queues have no cost in the planner (two streets with very different queues look
  equal); the racer knot rule lets a stuck racer pass through cars on screen.
- The race bench's "pro" player is a ghost that skips the racing line; the recorded marks
  already fail `honest_car`, `passes_traffic`, `no_ghosting`, `recovers`. Nothing measures the
  real player car against a rival, which is why handling PR 3 (the slower hatch) is parked.

**The street** (two-minute daytime drive, fresh save):

- About **0.2-0.8 noticeable events per moving minute** against a target of 2-3.
- Walkers: High gives 39 (Low 16) over an area much bigger than the 87 x 62 m view; spawns pick a
  path near the car, not the pavement ahead (about one walker in the 30 m ahead on Marszałkowska).
- The clock opens Friday ~11:00 (time_of_day.gd:41), the quietest hour: no dog walkers or
  runners, 1 Kukuryźnik instead of 4, no lunch rush, no wedding before 12:00. Docs said 14:00.
- `crash_scenes.gd` has one scene slot for taxi check, tow, van and crash: first at 80-150 s,
  lives 150-240 s, next 180-330 s later (about one scene per 5-7 minutes). It picks a road by a
  heading ±46° and a 64 m grid cell: 29 % land on the player's street ahead on the avenues, 0 %
  on Hoża or Wilcza. Only 401 of 5,259 road edges (7.6 %) can host a scene (class 0-1, 2+ lanes,
  81 m).
- Group reactions are missing: the walker dive is a good last-second dodge for roaming walkers,
  but queues, café crowds, bus stops and gatherings never notice the car.
- Three reactions never show (bug F01: a raw Vector3 bubble anchor), speech is muted above
  40 km/h, the touch horn is gone, and the radio's city line comes every 240-300 s.

## 2. What we build (the target)

**A chase** feels like "I almost lost them at that junction, but they saw where I went", and now
and then "how did he know that courtyard?". The player can explain every loss.

| Target | Heat 1 | Heat 2 | Heat 3 |
| --- | --- | --- | --- |
| Pursuing cars | 1 | 1-2 | 2-3 |
| Median escape (good player) | 18-30 s | 28-45 s | 40-65 s |
| Pull-over share | 10-20 % | 20-35 % | 35-50 % |
| Interception | none | sometimes | deliberate |
| Stuck seconds, unjustified U-turns, visible ghosting | < 2 %, 0, 0 | same | same |

Race first-try win targets: guided first race 75-85 %, early ladder 60-75 %, middle 45-60 %,
upper 30-45 %, final 25-40 %, Kebabulo 55-70 %. These are tuned on the bot bench (PR C4), then
checked against PostHog.

**A street** has three layers: ordinary life all the time; a small readable moment every 20-30
moving seconds; a bigger encounter every 60-100 s. Gates (bot drive, PR S2): median 2-3 distinct
events per moving daytime minute, first readable action <= 20 s (p90 35 s), longest quiet gap
<= 35 s (p90 50 s), at least half of the events independent of the player misbehaving,
>= 80 % of committed route encounters actually seen, >= 3 people in the
forward area on central avenues where the ground allows, 0 unavoidable new obstructions, 0
rewards for scaring or hitting people, phone floors pass.

## 3. How it fits the architecture

### 3.1 Chases: one chase stack (ADR-0039)

```
Activity / police.gd / rivals.gd / street_meet.gd / tajny_klient.gd    rules, words, cards, pay
        │  a chase objective: RACE | FOLLOW | LEAD | INTERCEPT | SEARCH | FLEE
chase_policy.gd   pure: role, wanted gap, assist share, commitment, recovery step   (new)
chase_target.gd   the target's road trail: 8 s ring at 5 Hz, stable snap, last seen,
                  2-3 predicted exits with confidence                                (new)
race_session.gd   per-racer moving objective (not one goal for all), commit prefix,
                  blocked-road memory, recovery callbacks
race_planner.gd   + queue cost, + geometric U-turn test, keeps its 3 s switch rule
race_line.gd / race_cuts.gd   lines and proved shortcuts, by driver knowledge
traffic.gd        executes: brake envelope, passes, clearance, yielding, local manoeuvres
game/data/chase_profiles.json   pace, police heat, recovery numbers (read via chase_profiles in
                                chase_policy.gd; Ladder stays the public lookup for rivals)
game/data/chase_courses.json    races as data: start, via gates, finish, drivers, cuts, police,
                                loss outcome; validated and turned into a bench case
```

Rules (also in ADR-0039):

1. Every road-graph car that competes with or pursues the player (police, rivals, street races,
   quest chases) drives through RaceSession and the shared policy. Town traffic, buses, trams and
   scenery cars are not chasers. No private pursuit code in an activity, no second planner, no
   per-quest driver. Planning runs through one graph-scoped service with one per-frame budget;
   starting a chase and updating its objective are separate operations, and an update keeps the
   committed route prefix (objective identity decides when distance tables can be reused).
   Observations (`chase_target`) belong to one pursuit, never to a global "last seen".
2. A chaser routes from what it has seen (`chase_target`), never from the live player position
   while it has no sight.
3. Assistance is bounded and read from `chase_profiles.json`: races by the gap in seconds (no
   help inside 2-3 s, max +8 % at 7 s, fades before the last 15 % of a course, never extra grip
   or brakes, never stacked with nitro or slipstream); police by a wanted gap
   (9 m + 0.65 s x player speed) between a normal and a closing share of the player's permanent
   top. Today's hardcore race band stays as the profile `race_legacy` until F picks.
4. No on-screen teleport of a competing car, no competitive progress from a reposition. A new
   police car may enter from a side street ahead after a radio line. Off screen, a chaser pays
   real queue time (the existing `AWAY_*` debt).
5. Shortcuts only through proved links (`race_cuts`, `tools/race_links.py` proofs), per driver;
   never pavements with people, lawns or park paths.
6. A new race is a `chase_courses.json` record plus anchors, words and pay in its activity: no
   driving code. Its bench case is generated.

### 3.2 The street: owners only (ADR-0021 applies)

No director, no event bus, no global queue. Each owner keeps its countdown (times in
`pacing.json`), places its own things and asks a shared **pure** geometry helper:

| Owner | Does in this plan |
| --- | --- |
| `route_ahead.gd` (new, pure, RefCounted) | Samples 6-12 driving seconds ahead from the active `RouteTrack` (incl. a reroute track), or a short road walk in free drive (the walk in road_life.gd:776-827 moves here); returns candidate edges/pavement spans with level, side and arrival time. Owns no clock, state or choice |
| `target_route.gd`, `route_track.gd` | Export the current guided path and a leg generation id (fixes the coordinate identity, F05) |
| `pedestrians.gd` | Forward-biased walker placement; `notice` / `react` / `scatter` for any slot kind, level-checked, recovery 2-4 s |
| `crowds.gd`, `fans.gd`, `packs.gd` | A small near-player reacting subset of their groups (never rewrite a whole cell per frame) |
| `city_life.gd` | Daytime baseline, pavement performances (dog vs courier, cartons), reaction lines |
| `crash_scenes.gd` | Lane scenes placed on the route ahead; a pavement-only variant for narrow streets; lifecycle eligible / prepared / placed / exposed / responded / cleared; a promise is spent only when seen |
| `road_life.gd`, `road_rules.gd` | Taxis picking up, flagger roadworks without closure, clean-pass and yield recognition |
| `soft_things.gd` | Light things the car scatters (crates, cones, cartons) |
| `city_now.gd`, `dialogue.gd` | The radio points at a reachable nearby happening |
| `play_stats.gd`, `dev_harness.gd` | Exposure counters and the bot-drive report |

Tone: people notice, cheer, film, run a few steps, scatter and get up. Nothing pays for scaring
or hitting people; good driving earns the cheers.

### 3.3 Traffic manners: cars that react like drivers (F, 2026-12-12)

F's reference is Mafia's traffic: cars brake hard, wait, honk, drive round you, each a little
differently. Today (traffic.gd:3139-3156) a town car behind the player's standing car waits,
honks every 10 s (`blocked_by_player`) and after 2.5 s changes lane only if the next lane is
free; on a one-lane street it waits for good. There is no hard brake, no going round through the
oncoming lane, no backing off, and every driver behaves the same.

`traffic.gd` gets no new behaviour before T2 (city-ai.md section 8), so PR C1 (the seam and the
T0 census, 1-2 d) comes first in both lanes. Then PR S5 (street lane) adds, inside ~60 m of the
player and level-checked:

- **A temperament per driver** (rolled at spawn, 2 bits in the Driver): patient, normal,
  impatient, nervous; taxis and vans lean impatient, Elka nervous, buses patient.
- **Hard brake** on a cut-in or a car shooting out (swept corridor, time to collision): a quick
  nose dip and brake lights in the instance data, a skid sound for the hardest. Hard braking already
  exists (-10 m/s² emergency); the new part is predicting it: time to collision 1.2-2 s brakes
  at -5 m/s², under 1.2 s at -8. No half-lane swerve (at most 0.4-0.6 m inside the lane).
- **Blocked by the player**: wait (patient longer), a short then a long horn by temperament,
  then go round: next lane, or the oncoming lane (at least 15 m from a junction, clear for the
  whole move by one shared swept-clearance test and a manoeuvre reservation, not the racers'
  `_pass_plan`), or one back-up of at most 4 m at 1-1.5 m/s round a car standing askew. Never through a junction box with
  crossing traffic, never onto a pavement.
- **Tailgated or overtaken fast**: some move aside, some flash at night (an emissive flag, no
  light), an impatient one honks.
- **Wrong way**: brake, flash, edge towards the kerb.
- **After a bump**: the dazed car (exists) adds hazards and a shout; a nervous driver stops for
  2-3 s.
- Horns and shouts through the chatter budget with an 8-15 s per-car cooldown; no universal right
  of way for the player.

Waits by temperament (seconds; Astra critique 2.3):

| Temperament | Share | Horn | Same-direction pass | Oncoming pass | Repeat |
| --- | --- | --- | --- | --- | --- |
| Patient | 25 % | 4.5 | 4.0 | 7 | 15 |
| Normal | 50 % | 2.5 | 2.5 | 5 | 12 |
| Impatient | 15 % | 1.2 | 1.8 | 3.5 | 8 |
| Nervous | 10 % | 3.5 | 4.5 | never | 14 |

The waiting clock belongs to one obstruction (N03: today `blocked` adds up across different
ones) and resets when it clears.

PR C16 later adds the chase side: cars clearing a corridor for sirens without becoming a moving
roadblock (with C7).

## 4. How each PR is built (F, 2026-12-12)

| Step | Who | Output |
| --- | --- | --- |
| Plan | Opus | the PR's brief: goal, owners, acceptance, checks to extend, bench numbers wanted |
| Plan critique | gpt-6.3-astra, read-only | findings on the brief; Opus revises |
| Build | Codex Sol (high), in a worktree | the diff, the checks, the change note |
| Code critique + bug hunt | gpt-6.3-astra, read-only, on the diff and what it touches | findings with file:line and S1-S4 |
| Accept | Opus | verifies every finding, fixes or sends back to Sol, runs `tools/verify.sh` steps touched, bench before/after for per-frame code, PR, audit GO where CLAUDE.md asks, merge on green `gate` |

This replaces, for this workstream only, the "no per-PR Codex review" rule (F asked for it here);
the daily batch still covers the merges. Briefs and Astra outputs live in
`/mnt/project-files/chases-street/<pr>/`.

## 5. The phases, from quick wins to the big pieces (F, 2026-12-12)

F asked to split the work into phases from quick wins up, and build. Each phase ends with
something F can feel in a drive; the next phase starts when the previous one's gate passes. Agent
days include the build loop in section 4, not waiting for F or the phone. "Checks" names the
existing check each PR extends first. Required splits come from the Astra plan critique (raw:
`/mnt/project-files/astra-chases-city-2026-12-12/out-critique.md`, section 7.2). Two lanes can
run at once, but never two simultaneous changes to `traffic.gd`'s movement loop.

### Phase 1: quick wins (about 5-8 d)

Bugs that hide what already exists, the icon F dislikes, and life moved to where the camera looks.

| # | PR | Owners | Checks | Days |
| --- | --- | --- | --- | --- |
| 0a | F01 reaction bubbles with a Vector3 anchor; F02 long-leg van (scheduled at leg start, short delay from pacing.json); CH-02/CH-10 racer and pooled-driver state cleared; CH-03/CH-12 no chase or escape reward without an eligible engaged unit; CH-04/CH-11 roadblock opening measured, one blocker on a narrow road, V all-or-nothing; CH-05 pull-over needs sight; CH-08 one escalation per hold; CH-18 log; **off-screen ambulance / fire engine icon removed** (siren, the 70 m "behind you" toast and the radio line stay) | city_life, bubbles, crash_scenes, police, traffic, road_life, hud | check_chatter, check_crash_scenes, check_police, check_traffic_bodies | 1.5-2 |
| 0b | N01 an empty `--crash` flag forces a scene at startup; F03 ambulance obstruction penalty only for continuous movement on a multilane road; CH-01 tram gap kept through racer crossing maths; CH-06 one level check for player braking/avoidance; CH-09 arrest hold reset on lost sight; CH-07 map-edge racer fixture | dev_flags, crash_scenes, road_life, road_rules, traffic, police | check_crash_scenes, check_road_life, check_traffic_bodies, check_police | 2-3 |
| S2a | Count events properly: placed / exposed / responded per owner, people in view and ahead, longest quiet gap; the effective config printed (the test-run trap: production flags `--crash=on --ambulance=on --wedding=on --elka=0.025`) | dev_harness, play_stats (asked of the engagement thread) | check_stats | 0.5-1 |
| S3 | Daytime baseline at the real 11:00 opening (dog walkers, runners, lunch rush), docs say 11:00 | city_life, crowds, packs | check_city_life, check_crowds | 0.5 |
| S4 | Walkers where the camera goes: part of the slots on the pavements 2-5 s ahead, groups of 2-5, no pop-in | pedestrians, city_life | check_city_life | 1 |

Gate: F drives two minutes; the S2a counter shows the before/after.

### Phase 2: the street reacts (about 12-17 d)

F's Mafia list first, then people and the first encounters. C1 (the seam) lands before any
`traffic.gd` behaviour.

| # | PR | Owners | Checks | Days |
| --- | --- | --- | --- | --- |
| C1 | T2 traffic seam written into city-ai.md, T0 census at 6 junctions and 2 streets with acceptance numbers | city-ai.md, systems.md, dev_harness | check_architecture | 1-2 |
| S5a | Temperament per driver (patient 25 % / normal 50 % / impatient 15 % / nervous 10 %; taxis, vans impatient, Elka nervous, buses patient) and horn episodes from section 3.3's table | traffic, traffic_sounds | check_traffic_bodies, check_traffic_sounds | 1 |
| S5b | Predictive hard brake (time to collision 1.2-2 s at -5 m/s², under 1.2 s at -8), nose dip 2-3°, brake lights, a skid sound for the hardest | traffic | check_traffic_bodies | 1-1.5 |
| S5c | Going round: one shared swept-clearance test and a manoeuvre reservation, next lane first | traffic | new fixture cases in check_traffic_bodies | 1.5-2 |
| S5d | Oncoming-lane pass (>= 15 m from a junction, clear for the whole move) and a single back-up of at most 4 m at 1-1.5 m/s; move aside / flash at night when tailgated; wrong-way reaction | traffic | check_traffic_bodies (fixtures Hoża, Wilcza, Lipowa, Aleje) | 1.5-2 |
| S6 | Notice / react / scatter for queues, cafés, stops and groups; level-checked; recovery 2-4 s; no reward | pedestrians, crowds, fans, city_life | check_crowds, check_kukuryznik | 1.5-2 |
| E1 | First encounters from the catalogue that need no new geometry service: N1 second till, K1 dog vs courier, R1 Elka stalls, E2 "To mój Łuber!", L1 umbrella group, B1 sofa won't fit | city_life, crowds, road_life, traffic | their owners' checks | 3-4 |
| S16a | Motorbikes and moped couriers: a RIDER kind in traffic before NODE, one pooled MultiMesh (+1 draw call), couriers stop at restaurants | traffic, road_life | check_traffic_bodies | 2-3 |

Gate: S2a shows at least half the events without the player misbehaving; F drives Hoża with the
radio off.

### Phase 3: chases that think (about 15-22 d)

| # | PR | Owners | Checks | Days |
| --- | --- | --- | --- | --- |
| C2a | Objective / profile / knowledge contracts: `chase_target` per pursuit, `chase_policy` pure, `chase_profiles.json` with legacy profiles that reproduce today | new scripts, race_session | check_race_planner, check_police, check_rivals | 2 |
| C2b | One graph-scoped planning service, one per-frame budget; start vs objective update keeps the route prefix | race_session, race_planner | check_race_planner | 1.5-2 |
| C3 | Fast bench traces: gap, stuck reasons, U-turns, plan churn, recoveries, one-instant samples | race_bench | check_race_bench | 2-3 |
| C6a/b | Junction commitment across retargets; geometric U-turn test, blocked-road memory 10-20 s | race_planner, race_session, traffic, chase_route | check_race_planner, bench | 3-5 |
| C7a/b | Queue cost in the planner, recovery ladder, junction deadlock priority | traffic, race_planner | check_traffic_bodies, bench | 3-4 |
| C9 | Police route from last seen and predictions, fair search | police, police_unit, chase_route | check_police | 3-4 |
| C16 | Sirens clear a corridor without a moving roadblock; police use S5's going round (with C7c) | traffic, road_life | check_traffic_bodies, check_road_life | 2-3 |

Gate: bench shows 0 unjustified U-turns and < 2 % stuck seconds; F plays a police chase.

### Phase 4: placement on the route and more variety (about 10-14 d)

| # | PR | Owners | Checks | Days |
| --- | --- | --- | --- | --- |
| S7a | Authoritative route snapshot (owner, leg generation, geometry revision, closure revision; fixes N02) | target_route, route_track | check_target_route | 1 |
| S7b | `route_ahead.gd` (pure) + placement with lifecycle; a promise spent only when seen | route_ahead (new), crash_scenes | check_crash_scenes | 1.5 |
| S8 | Delivery chaos (A1 parcel avalanche, A2 Frogs restock) with a pavement form for narrow streets; S10 loose things (cartons, crates, cones, trolley) | crash_scenes, soft_things, city_life | check_crash_scenes | 2-3 |
| S16b | Lane splitting (3.25 m lanes and up), a few fast weavers, the knock-over: bike slides, rider rolls and gets up shouting, nothing paid | traffic, soft_things | check_traffic_bodies | 2-3 |
| E2 | Next encounters: F2 bus pull-out "Wpuszczasz?", H1 flagger, M2 film set, Q1 umbrellas in rain, C1 bin lorry, C17 taxis picking up | owners per row | their checks | 3-4 |
| S9 | Pacing pass to the section 2 gates on the S2 bot drive, phone bench | owners, pacing.json | check_pacing, check_road_life | 1 |

### Phase 5: race and police depth (about 20-30 d)

C4a/b real player-car bot harness and cohorts; C5a/b shared acceleration (handling PR 3 + rival
launch curves together); C8a/b racing lines and per-driver proved shortcuts; C10a/b police roles
and reinforcement from a side street; C11 police heat tuning; C12a/b bounded race assist and
symmetric slipstream (F picks vs `race_legacy`); C15 crazy drivers and drift share it.

**Skill before speed (F, 13 Dec).** Rivals should stay close because of how they drive, not because
the rubber band pulls them: cleaner lines through corners (C8a), per-driver proved shortcuts and
side streets they know (C8b), and the planner choosing the best route around jams and closures
(C2/C3, route_ahead). So the order inside this phase is C4 (measure the real car) -> C8a/b (lines and
shortcuts) -> C12 last: the catch-up is shrunk only as far as the smarter driving keeps the bench's
gaps. Until then today's catch-up (up to x1.6) stays; with the 6 s curve the bounded +8 % cap let a
good player win by 14-20 s, so F parked it (13 Dec). Done in C5: the shared pull curve (#1563).

### Phase 6: content at scale and closures (about 20-28 d)

C13a-c races as data (`chase_courses.json`: schema, ladder migration, gated and pack races; one
new race from data only); C14a-c quest chases (Kebabulo, follow/lead, flee/alongside); C18
cyclists and rush-hour density; S11-S13 café audience, radio pointing at happenings, two street
challenges; **S15a-d random road closures** (one closure contract every router honours: shut
edges in `lane_graph`, traffic turning away, the arrow rerouting, racers' planners, activity
targets never inside; shoulder works first, then real detours); then shop fronts (living-city
phase 2) and C19 final acceptance with phone runs.

Totals: phase 1-2 about 17-25 d, the chase core (phase 3) 15-22 d, everything about 80-120 d.

## 6. Phone budget

Street sprint: at most +6 visible world draw calls in the driving view (most features +0-1:
people stay in the person MultiMesh), +0.25 ms average / 0.75 ms p95 script on the iPhone 11.
Chases: +0.6-1.3 ms average script in a busy chase, under 2 ms p95, 0-4 draw calls, one shared
planning budget per frame across police, races and quests. Caps by tier: reacting people 4 / 8 /
12, loose objects 3 / 6 / 10, one consequential road situation at a time. Floors in
`tools/phone_bench.json` stay; a heavy-junction case is added.

## 7. F's calls (defaults used until F says otherwise)

| Call | Default |
| --- | --- |
| Order | The phases in section 5; the street and chase lanes in parallel inside a phase |
| Shop fronts and lockers | Phase 6 |
| Race rubber band | Today's catch-up stays (F, 13 Dec: the +8 % cap is parked); rivals earn pace through lines, shortcuts and route choice first (C8), then C12 shrinks the catch-up as far as the C4 bench allows |
| Police ramming | No |
| Police readability (F, 13 Dec) | Target marker and police on the minimap first (P1-P2), then five stars, fines capped at 25 % of the wallet, half if you pull over (P3-P5, P7); the police helicopter later. Proposal: https://claude.ai/artifact/TcQ78b2WVeUsS4ctgAhjd1 |
| Police car appearing ahead | Yes, a new reinforcement from a side street after a radio line |
| AI off the road | Only proved links, never where people walk |
| Wrong way | Seba and Mike as today; police briefly on a clear two-way oncoming lane |
| Losing a story race | Silver result and optional rematch |
| Slower hatch | Only together with rival launch curves, after C4 |
| Traffic default | Fresh-save Low kept; move people and events first, then measure |
| Touch horn | An optional gesture to test; reactions to clean passes come anyway |
| Styl money | Cheers and records first, money later |
