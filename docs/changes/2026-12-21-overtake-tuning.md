- Town drivers now change lanes on Aleje Jerozolimskie.

## Backlog

- fixed: use the enforced crossing speed through the whole overtaking forecast and let town cars use a free lane serving their chosen exit.
- found: the Busy census recorded three ordinary changes in view on Aleje, but both streets missed the pass and ordinary-change rate targets.

## Roadmap

- added: "Living street S5c3t: visible town overtakes and ordinary lane changes"

## Decisions

- ADR-0047

## Evidence

Passing drivers use their reserved speed cap in each slice of the sweep. The player
keeps the full physical footprint and an aligned following player gets a bumper
gap at least as large as both of the driver's time-gap requirements. The committed
step checks that gap until the driver changes lanes. Impatient drivers require a
1.25 m/s speed advantage, 0.65 s of observation and 0.18 m/s² of incentive.
Normal and impatient drivers revisit a rejected pass sooner. The physical sweep
and follower braking limits continue to gate the move.

On through roads, drivers can move right into a clear lane. Approaching a turn,
they can prepare in a lane on the turn side that serves the road already chosen.
When their lane cannot serve the exit, drivers can prepare in either adjacent
lane that can. A rolling queue can also balance to either side if the next lane
offers at least 8 m more room.
These requests use the existing reservations and road restrictions, including the
checks for aligned continuations and protected junctions. Drivers hold close to
their current pace during these changes and use the existing indicator buffers
with zero additional draw calls.

### Busy census

```sh
NW_STREET_SAMPLE_LIMIT=3600 tools/street_sample.sh --headless --runtime --traffic-census --traffic=busy --routes=marszalkowska,aleje --seeds=17,43,71 --seconds=300
```

Both policies use the available runtime sector index, which the freshness check
reports as stale. The completed ordinary count excludes the outward pass and
its return. The in-view columns require the completion to be on screen and
within 60 m of the player.

In S5c3's reviewed six-run replay, 76 requests served their exit, 32 had
useful travel, and six met comfort and incentive. All six failed the sweep.
The player was the blocker in six of nine traced vetoes in a separate replay.
The instrumented S5c3 matrix reruns the original policy with blocker names and
clearance margins recorded at the failed safety checks.

| Route | Policy | Eligible looks | Moving lead | Observed | Advantage | Permitted | Serves exit | Useful travel | Comfort and incentive | Sweep passed | Committed |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Marszałkowska | S5c3 | 3,998 | 908 | 273 | 178 | 11 | 11 | 1 | 0 | 0 | 0 |
| Marszałkowska | S5c3t | 3,640 | 947 | 255 | 166 | 12 | 11 | 9 | 0 | 0 | 0 |
| Aleje Jerozolimskie | S5c3 | 3,331 | 1,258 | 505 | 425 | 58 | 55 | 25 | 2 | 0 | 0 |
| Aleje Jerozolimskie | S5c3t | 4,456 | 1,389 | 465 | 403 | 48 | 47 | 29 | 2 | 1 | 1 |

| Baseline blocker | Marszałkowska terms | Missed clearance min/median/max (m) | Aleje terms | Missed clearance min/median/max (m) |
| --- | ---: | --- | ---: | --- |
| Protected interval | 42 | 0.37 / 5.41 / 36.28 | 23 | 0.35 / 2.73 / 13.89 |
| Lane car | 0 | — | 2 | 3.79 / 4.01 / 4.23 |
| Player, near occupant or bus | 0 | — | 0 | — |

The fresh baseline completed all six runs with zero passes and zero ordinary
changes over 17.97 eligible car-minutes on Marszałkowska and 14.39 on Aleje.
Both body vetoes came from lane cars on Aleje. A blocked lane can report
several overlapping road rules.
The S5c3 geometry survey found 29 of 60 directed edges under 40 m on
Marszałkowska and 11 boundaries that could carry an aligned lateral
reservation. Aleje had 7 of 30 edges under 40 m.

The targets are 0.08–0.25 passes and
0.30–0.85 ordinary changes per eligible car-minute on Aleje, and at least
0.05 passes and 0.20 ordinary changes on Marszałkowska.

The first tuning pass completed one out-of-view change and zero passes in
15.39 eligible car-minutes on Marszałkowska. Of 37 exit-serving requests,
19 had useful travel and one met comfort and incentive. That signal was
cancelled before commitment.

A partial Marszałkowska graph-only replay found that front-gap failures accounted
for 89 recorded comfort rejections, compared with 27 rear-gap and 3 incentive
rejections. These are repeated decision checks, including checks during a
signal. The revised pass policy uses three seconds of expected acceleration
from the capped crossing speed for the useful-travel look. It accounts for
distance gained by a moving target leader before the crossing ends. The
first Aleje check also found repeated rear-sweep vetoes during signalling.
The lane-car forecast now credits the mover's measured roll while it is
still in its source lane. Commitment still requires the full emergency
braking sweep, and the player forecast retains the physical and headway
checks.

### Revised Busy matrix

All six final runs completed 300 moving seconds. The two route invocations
used the same seeds, duration and runtime settings.

| Route | Seed | Eligible car-min | Opportunities | Passes | Passes/car-min | Passes in view | Ordinary changes | Changes/car-min | Changes in view |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Aleje Jerozolimskie | 17 | 6.68 | 24 | 0 | 0.000 | 0 | 1 | 0.150 | 1 |
| Aleje Jerozolimskie | 43 | 8.58 | 24 | 0 | 0.000 | 0 | 3 | 0.350 | 2 |
| Aleje Jerozolimskie | 71 | 4.78 | 18 | 0 | 0.000 | 0 | 0 | 0.000 | 0 |
| **Aleje Jerozolimskie total** | **3 seeds** | **20.05** | **66** | **0** | **0.000** | **0** | **4** | **0.200** | **3** |
| Marszałkowska | 17 | 9.57 | 21 | 0 | 0.000 | 0 | 1 | 0.105 | 0 |
| Marszałkowska | 43 | 3.42 | 6 | 0 | 0.000 | 0 | 0 | 0.000 | 0 |
| Marszałkowska | 71 | 3.57 | 7 | 0 | 0.000 | 0 | 0 | 0.000 | 0 |
| **Marszałkowska total** | **3 seeds** | **16.55** | **34** | **0** | **0.000** | **0** | **1** | **0.060** | **0** |

Both streets missed both rate targets. The Aleje commitment began crossing
and never settled. All nine useful-travel requests on Marszałkowska failed
comfort and incentive. The surveyed short edges and protected intervals
help explain the limited opportunities on Marszałkowska.

| S5c3t blocker | Marszałkowska terms | Missed clearance min/median/max (m) | Aleje terms | Missed clearance min/median/max (m) |
| --- | ---: | --- | ---: | --- |
| Protected interval | 455 | 0.05 / 8.90 / 61.68 | 406 | 0.03 / 8.45 / 64.12 |
| Lane car | 11 | 1.86 / 12.17 / 32.52 | 17 | 0.43 / 13.61 / 28.58 |
| Player | 2 | 0.01 / 0.04 / 0.07 | 13 | 0.01 / 0.21 / 0.53 |
| Near occupant or bus | 0 | — | 0 | — |

The final veto table includes passes and ordinary changes. Every seed
recorded **0** reversals within 2 s, follower brakes below −4 m/s²,
conflicting owners, stale reservations, route rerolls, accepted protected
sweeps, player footprint contacts and junction-box lateral steps. The legacy
centreline counter, which also flags the first 6 m after the trimmed edge
start, marked one commit each on Marszałkowska seed 17 and Aleje seed 43.
Those windows recorded zero protected sweeps or junction-box lateral steps.

### Guards and 90 s stand

The traffic-body guard completed 8 of 8 clear passes and 4 of 4 available
returns. The extending player gap took a pass that the uncapped forecast
vetoed. The closing player gap stopped the move during its signal. The wreck
guard cleared all six profiled cars in 57.6 s with zero incursions. All 44
racebench outcomes and simulated times matched S5c3, as did the rivals and
real-car guards. Exact-policy verification reported the pre-existing
architecture ratchet warning and 12 passes.

Five headless Godot 4.7.2 pairs alternated run order on the same CPU. Both
policies averaged 26.99 drivers. S5c3 averaged 15.01 visible drivers and
S5c3t averaged 16.14.

| Pair | S5c3 mean (ms) | S5c3t mean (ms) | S5c3 p95 (ms) | S5c3t p95 (ms) |
| --- | ---: | ---: | ---: | ---: |
| 1 | 0.616 | 0.642 | 0.750 | 0.810 |
| 2 | 0.623 | 0.634 | 0.763 | 0.792 |
| 3 | 0.623 | 0.622 | 0.759 | 0.792 |
| 4 | 0.611 | 0.635 | 0.739 | 0.801 |
| 5 | 0.624 | 0.632 | 0.752 | 0.786 |
| Median | 0.623 | 0.634 | 0.752 | 0.792 |

The median paired deltas were **+0.011 ms mean** and **+0.034 ms p95** against
limits of +0.025 and +0.080 ms.
