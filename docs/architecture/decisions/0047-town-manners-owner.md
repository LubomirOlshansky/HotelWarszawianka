# ADR-0047: Town drivers' manners live in traffic_manners.gd, with a temperament per driver

- Status: proposed (lands with #1744)
- Date: 2026-12-20
- PRs: #1732, #1744, #1759, #1769
- Area: city
- Owner: game/scripts/traffic_manners.gd (decisions, temperament tables), game/scripts/traffic.gd (hooks and Driver fields only), docs/architecture/city-ai.md section 2a (the seam)
- Guards: verify step `trafficbodies` (temperament shares and eligibility, teleport keeps the profile, one clock per obstruction, the race-traffic restore); `racebench`, `raceplanner`, `rivals` (street races unchanged)

## Context
F (2026-12-12, 2026-12-20) wants town traffic to feel like a real city: drivers who differ, honk at
each other, signal, overtake and go round. traffic.gd is 6,235 lines with two drivers in one file (the
town lane cursor and the line/race car). C1 (#1732) wrote the seam down; the T0 census measured 0 lane
changes and 0 overtakes today. Without one owner, each manner would add its own branch in `_drive`.

## Decision
- Every town-car manner (temperament, obstruction episodes, horns at other cars, signals, predictive
  braking, lane-change and overtaking decisions, flashes) is decided in `traffic_manners.gd`: static
  functions or a RefCounted helper, no Node. traffic.gd gains only hook calls and Driver fields and
  keeps committing lane changes through its own clearance.
- A town CAR, TAXI, VAN or BUS rolls one temperament at spawn from its own RNG stream (seed 2033), so
  existing streams keep their draws: patient 25 / normal 50 / impatient 15 / nervous 10 % (taxis and
  vans lean impatient, tow trucks and buses patient, the Elka learner nervous). It scales desired speed,
  pull and headway and sets horn, pass and cooldown waits (design doc section 3.3 table).
- Racers, police, ghosts, NODE, loud and crazy drivers, wedding cars, fire engines and any kind not
  listed (the two-wheelers) get no profile. A street race keeps the plain town pace from lead-in to
  finish (`use_race_traffic`), so race tuning does not move with town manners.
- Manners run only for cars on screen, within about 60 m of the player, on the player's level.
- Where a lane change or pass is ALLOWED is road data, owned by `lane_graph.gd` (S5m, #1759): bus
  lane mask `bm`, per-edge move exclusions (crossings, junction approaches, solid lines, stop lines),
  merge links and opposing-pass intervals, built lazily per edge, read through pure queries
  (`lateral_move_allowed`, `lane_available_for`, `next_restriction`, `merge_target`,
  `opposing_interval`). traffic_manners.gd decides WHETHER a driver wants a move; it never keeps its
  own copy of road rules.
- A lane change never changes the driver's chosen road (#1769): it rebinds the connector to the exit
  already chosen (`_bind_next_lane`), keeping destination, red-light permission, turn preference and
  race plan; it never calls `_choose_way`. Lane moves share one occupancy/reservation model
  (`lateral_occupancy_clear`, `add_near_occupant`) that racers and two-wheelers read instead of
  keeping their own. Census counter `route rerolls from lane change` must stay 0.

## Consequences
- Median town speed is about 1.8 % lower and a six-car queue clears 5-7 % slower (by design).
- Per-frame budget: the phase-2 allocation (+0.25 ms mean on iPhone 11 for all town manners); S5a1
  measured +8.5 µs mean in a Linux A/B.
- A later change that wants town cars to behave differently goes through this file; one that makes
  races feel town manners must drop `use_race_traffic` on purpose and re-run the race bench.

## Revisit when
- F wants races to feel town manners too (then retune the race bench with them on).
- The phone bench shows town manners over their share of the phase-2 budget.
- traffic.gd is split (T2 follow-up): the hooks move with the town driver.

## History
- 2026-12-20: proposed with #1744.
- 2026-12-20: lane-graph rule tables added (#1759).
- 2026-12-20: lane change keeps its exit; shared occupancy (#1769).
- 2026-12-22: ships switched off (`TOWN_MANNERS`), because it costs about 0.3 ms of the A56 traffic step; `--town-manners` turns it on.
