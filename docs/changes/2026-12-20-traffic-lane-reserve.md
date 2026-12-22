- Drivers signal before moving around a stopped car or across to a bus stop. They wait for the next lane to clear and keep their turn at the junction.

## Backlog

- fixed: a lane change called `_choose_next`, which ran `_choose_way` again and could pick a different road or roll red-light permission again; lane changes now rebuild the connector for the road the driver already chose

## Roadmap

- added: "Living street S5c1: preserve the route, share lane occupancy and signal existing civilian lane changes"

## Decisions

- ADR-0047

## Evidence

- Two cars aiming for the same gap now agree on one owner before either moves. The old lane still sees the tail after the car's centre crosses into the next lane.
- A civilian reservation uses the driver’s pace and pull to bound its sweep before a stop line, so a driver can use a gap it can clear before the line.

Traffic Manners resolves civilian requests from one snapshot. A committed move keeps its claim. New requests use reason, waiting time and driver generation to break ties. The road graph checks the destination lane, turn arrows and protected intervals across the full sweep. Traffic amortizes cold rule-table builds over nearby frames. A standing blockage can use a short signal while the car is still rolling. A siren yield can start signalling and moving together.

The primary lane registration changes at the centre crossing. Physical occupancy covers the source lane until the tail clears or a displaced car settles after a shove. Teleport, parking and removal clear the slot's claim. The player and parked scene vehicles use the same oriented sweep. The bike integration can register its pose, size and velocity with `add_near_occupant`, refresh the handle before traffic advances, and read `lateral_occupancy_clear` from its own lane policy. Traffic uses the existing actor indicator bits and adds zero draw calls.

`trafficbodies` checks contention from both sides and from following cars, a closing follower, a moving player, a narrow actor crossing between samples, protected intervals, slot reuse, parking, teleport, a shove and route preservation. `crashes` drives six civilian cars around two wrecks and checks that all six clear the scene without entering the wrecks' lane through the blocked stretch.

Five interleaved 90 s Linux headless stands measured 0.726 → 0.583 ms mean and 0.980 → 0.706 ms p95 per traffic step, including the body update. The largest corrected road-rule warmup frame spent 0.433 ms in warmup. The corrected stand averaged 26.98 → 26.99 drivers and 16.17 → 16.89 visible. The earlier runtime census at seed 17 recorded zero gap conflicts, stale reservations, route rerolls and accepted protected sweeps across Marszałkowska and Hoża. Both routes recorded zero lane commits. The fixture checks cover successful reservations and rejected conflicts.

Exit binding alone changed the spawn sequence and reduced crowded frames from 1,027 to 287, while the pace-bound follow-up cleared a false stop-line refusal and brought the full stand to 1,051 crowded frames.

Race guards (44 bench races, planner, 1,020 rivals checks) keep their outcomes. Six printed race times move because ambient crazy drivers no longer re-roll their exit on a lane change; the largest is Halina on Tamka in heavy traffic with a following player, 157.4 → 122.1 s, where a baseline trace showed four lane-triggered exit changes by crazy drivers blocking her. That is the root-cause fix showing, not a racer change.

Race-bench times that moved (quick matrix, S5m base → S5c1; same winner and finish in every case; the recorded pass marks in `game/data/race_bench.json` do not change, so no `--write`; the timing baseline moves on purpose with this root-cause fix):

| Race | Before (s) | After (s) | Winner |
| --- | ---: | ---: | --- |
| halina/ladder/tamka/clear/fast | 82.7 | 82.5 | player |
| halina/ladder/tamka/heavy/none | 129.5 | 133.2 | rival |
| halina/ladder/tamka/heavy/stopped | 163.7 | 163.8 | rival |
| halina/ladder/tamka/heavy/average | 111.8 | 113.6 | rival |
| halina/ladder/tamka/heavy/follower | 157.4 | 122.1 | rival |
| club0/pack/club/clear/none | 174.8 | 174.5 | rival |
