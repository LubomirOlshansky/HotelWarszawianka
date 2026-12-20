- Town drivers signal and steer smoothly around stopped cars, across to bus stops and out of lanes that end.

## Roadmap

- added: "Living street S5c2: signal and smooth existing civilian lane moves, parked-car bypasses and lane-ending merges"

## Decisions

- ADR-0047

## Evidence

- `_change_lane_to` no longer has its own 18 m early-out on the reserved path: the request enforces the same room through `LaneMoves._legal`/`in_junction` (whole body span against the box margins plus S5m `next_restriction` JUNCTION_APPROACH and `lateral_move_allowed`). Guarded by `check_traffic_bodies` `_check_smooth_move` (a car near the end of the fixture edge, s=209, asking to move must stay in FOLLOW with the indicator off). The legacy non-reserved path keeps the 18 m test.
- A rolling driver can signal before reaching a stopped car and leave room to steer around it. A car at a standstill waits for forward room before moving sideways.
- A driver drops its signal when the gap closes before it commits. During the crossing it checks each step and can steer back when its original lane is clear.
- Drivers reserve room for the whole manoeuvre outside the junction. The old lane remains occupied until the tail clears, and the driver keeps its chosen exit.

Traffic Manners uses the existing S5c1 reservation and connector binding for every adjacent move.
Kind, temperament and lane width set the crossing duration. Bypasses use forward distance at low
speed. S5m supplies lane eligibility, protected spans and the landing for verified lane reductions.
Indicators use the existing actor-buffer bits and add zero draw calls.

The traffic-body guard observes signal lead and lateral speed each step, holds a committed car at
zero longitudinal speed, imposes a protected junction boundary during a crossing, puts the player
in the target corridor and checks old-lane following and an actual S5m merge. The crash guard keeps
the original six-car regression and exercises six profiled town cars and six NODE drivers on the
two-wreck Testowa fixture. All six profiled cars cleared in 57.6 s with zero incursions.
All signalled before moving, with a median lead of 1.317 s. The six NODE drivers cleared
in 39.8 s with zero incursions.

Five interleaved 90 s headless stands measured 0.672 → 0.674 ms mean and 0.740 → 0.743 ms
p95 per traffic and body step. The 44-race matrix, four real-car scenarios, planner
and rivals guard matched S5c1 on simulated times and outcomes.
The seed-17 runtime census recorded zero commits on Marszałkowska and Hoża before and
after. Both S5c2 routes recorded zero junction-box moves and stationary slides. Testowa
provides the observed signal share and lead time.
