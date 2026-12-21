- Town drivers now change lanes on Marszałkowska and Aleje Jerozolimskie.

## Backlog

- fixed: use the enforced crossing speed through the whole overtaking forecast and let town cars use a free lane serving their chosen exit.
- fixed: use painted or speed-scaled junction approaches for discretionary town moves and give drivers a bounded window to settle a committed pass before a camera cull.
- found: completed passes remain at zero on both streets. Few lane requests cleared the useful-travel and gap checks, and the five commitments yielded zero completed passes.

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

### Round 2

The lane graph keeps the raw junction trim and the authored restrictions.
On an approach with solid paint reaching the junction, the painted boundary
sets the limit. Otherwise the setback from the raw edge end is the larger
of 12 m and 1.6 seconds of travel at signalled junctions, 6 m and 0.65
seconds at other road junctions, and 3 m and 0.35 seconds at simpler nodes.
The trim still applies when it starts farther back. Established lateral
seams still need compatible rails.

When the target leader is rolling and longitudinal closing speed is under
3 m/s, normal and impatient drivers use 1.0 s and 0.8 s of front headway
respectively. Returns, service bypasses, and the emergency commitment sweep
keep their original checks.

Busy Aleje seed 71 logged the only Round 1 overtake commitment, one lateral
start in that window, and zero settles. Seed 43 had zero commitments. An
instrumented seed-71 replay completed 300 s without reproducing the
commitment. A separate Testowa fixture
forced the camera's population cull during a crossing. Committed passes now
have a bounded window to settle before off-screen retirement. This fixes
that reproducible interruption path. The original log has no per-driver
trace that establishes the cause of its unfinished crossing.

The Round 2 sampler prints permitted-lane rejection terms per route and
seed. A candidate can match more than one rule. The earlier funnel's
advantage column counts driver looks and its permitted column counts
requests. The subtraction is therefore not a count of rejected lanes.

The traffic-body guard passed 9/9 clear passes and 6/6 available returns.
The wreck fixture cleared all six profiled cars in 57.6 s with zero
incursions. Racebench, rivals and the four real-car scenarios matched the
S5c3 simulated outcomes and times. The full requested verify set returned
11 passes and the existing architecture ratchet warning.

| Round 2 stand pair | S5c3 mean (ms) | Round 2 mean (ms) | S5c3 p95 (ms) | Round 2 p95 (ms) |
| --- | ---: | ---: | ---: | ---: |
| 1 | 0.630 | 0.646 | 0.769 | 0.812 |
| 2 | 0.632 | 0.647 | 0.770 | 0.818 |
| 3 | 0.628 | 0.642 | 0.767 | 0.804 |
| Median | 0.630 | 0.646 | 0.769 | 0.812 |

The three interleaved 90 s pairs had median paired deltas of +0.015 ms mean
and +0.043 ms p95, within the +0.025 ms and +0.080 ms limits.

#### Round 2 census

The plan's Normal and Busy bands are 0.08–0.25 completed passes and 0.30–0.85
ordinary changes per eligible multilane car-minute. The earlier Busy
Marszałkowska floor was 0.05 and 0.20. The Low reference bands are 0.05–0.16
and 0.20–0.55.

Round 2 kept the route, seed and runtime settings above. The Normal matrix
used `--traffic=normal`.

12 of 12 Round 2 runs completed 300 moving seconds.

| Density | Route | Seed | Eligible car-min | Opportunities | Passes total / in view | Passes/car-min | Changes total / in view | Changes/car-min |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Normal | Aleje Jerozolimskie | 17 | 8.50 | 9 | 0 / 0 | 0.000 | 6 / 1 | 0.706 |
| Normal | Aleje Jerozolimskie | 43 | 8.22 | 8 | 0 / 0 | 0.000 | 10 / 3 | 1.217 |
| Normal | Aleje Jerozolimskie | 71 | 6.13 | 10 | 0 / 0 | 0.000 | 7 / 4 | 1.141 |
| Normal | Aleje Jerozolimskie | **3/3 seeds** | 22.85 | 27 | 0 / 0 | 0.000 | 23 / 8 | 1.007 |
| Normal | Marszałkowska | 17 | 3.91 | 2 | 0 / 0 | 0.000 | 1 / 0 | 0.256 |
| Normal | Marszałkowska | 43 | 5.90 | 8 | 0 / 0 | 0.000 | 1 / 0 | 0.169 |
| Normal | Marszałkowska | 71 | 2.89 | 1 | 0 / 0 | 0.000 | 1 / 1 | 0.346 |
| Normal | Marszałkowska | **3/3 seeds** | 12.70 | 11 | 0 / 0 | 0.000 | 3 / 1 | 0.236 |
| Busy | Aleje Jerozolimskie | 17 | 5.25 | 25 | 0 / 0 | 0.000 | 1 / 1 | 0.190 |
| Busy | Aleje Jerozolimskie | 43 | 5.82 | 12 | 0 / 0 | 0.000 | 1 / 1 | 0.172 |
| Busy | Aleje Jerozolimskie | 71 | 6.04 | 29 | 0 / 0 | 0.000 | 0 / 0 | 0.000 |
| Busy | Aleje Jerozolimskie | **3/3 seeds** | 17.11 | 66 | 0 / 0 | 0.000 | 2 / 2 | 0.117 |
| Busy | Marszałkowska | 17 | 6.82 | 14 | 0 / 0 | 0.000 | 1 / 0 | 0.147 |
| Busy | Marszałkowska | 43 | 2.77 | 12 | 0 / 0 | 0.000 | 0 / 0 | 0.000 |
| Busy | Marszałkowska | 71 | 9.69 | 22 | 0 / 0 | 0.000 | 1 / 0 | 0.103 |
| Busy | Marszałkowska | **3/3 seeds** | 19.28 | 48 | 0 / 0 | 0.000 | 2 / 0 | 0.104 |

The five printed permitted-lane terms are shown by seed. The request-stage
counters can overlap. “No adjacent” includes cases where the only neighbour
lies on a disallowed passing side.

| Density | Route | Seed | Protected approach | Turn-only | Bus lane | Edge too short | No adjacent |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Normal | Aleje Jerozolimskie | 17 | 3 | 4 | 0 | 0 | 12 |
| Normal | Aleje Jerozolimskie | 43 | 4 | 4 | 0 | 0 | 1 |
| Normal | Aleje Jerozolimskie | 71 | 6 | 1 | 0 | 0 | 12 |
| Normal | Marszałkowska | 17 | 3 | 0 | 0 | 0 | 0 |
| Normal | Marszałkowska | 43 | 5 | 6 | 0 | 1 | 25 |
| Normal | Marszałkowska | 71 | 0 | 0 | 0 | 0 | 0 |
| Busy | Aleje Jerozolimskie | 17 | 2 | 1 | 0 | 0 | 20 |
| Busy | Aleje Jerozolimskie | 43 | 4 | 9 | 0 | 0 | 5 |
| Busy | Aleje Jerozolimskie | 71 | 8 | 0 | 0 | 0 | 25 |
| Busy | Marszałkowska | 17 | 11 | 0 | 0 | 2 | 9 |
| Busy | Marszałkowska | 43 | 1 | 0 | 0 | 0 | 8 |
| Busy | Marszałkowska | 71 | 5 | 6 | 0 | 0 | 18 |

| Density | Route | Advantage looks | Permitted | Serves exit | Useful travel | Comfort and incentive | Sweep passed | Committed |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Normal | Aleje Jerozolimskie | 193 | 19 | 18 | 9 | 4 | 4 | 2 |
| Normal | Marszałkowska | 155 | 6 | 4 | 2 | 0 | 0 | 0 |
| Busy | Aleje Jerozolimskie | 396 | 59 | 56 | 34 | 9 | 3 | 3 |
| Busy | Marszałkowska | 267 | 21 | 16 | 8 | 2 | 0 | 0 |

Across 71.94 eligible car-minutes and 152 opportunities, no pass completed.
Of 105 permitted requests, 53 offered useful travel, 15 met comfort and
incentive, and seven passed the sweep. Five committed. In Busy traffic,
Aleje logged three commitments and Marszałkowska logged zero. The Busy
passing target was missed on both routes.

The Normal ordinary-change rate exceeded the band on Aleje at 1.007 per
eligible car-minute and fell below it on Marszałkowska at 0.236. Busy also
missed its targets, at 0.117 on Aleje and 0.104 on Marszałkowska. The
matrices recorded 30 ordinary changes, 11 in view.

The counters below sum the completed seeds in the rate table.

| Safety counter | Normal Aleje | Normal Marszałkowska | Busy Aleje | Busy Marszałkowska |
| --- | ---: | ---: | ---: | ---: |
| Reversals within 2 s | 0 | 0 | 0 | 0 |
| Follower brakes below −4 m/s² | 0 | 0 | 0 | 0 |
| Conflicting owners | 0 | 0 | 0 | 0 |
| Stale reservations | 0 | 0 | 0 | 0 |
| Route rerolls | 0 | 0 | 0 | 0 |
| Accepted protected sweeps | 0 | 0 | 0 | 0 |
| Player footprint contacts | 0 | 0 | 0 | 0 |
| Junction-box lateral moves | 0 | 0 | 0 | 0 |
| Legacy centreline proximity flags | 2 | 1 | 1 | 1 |

The legacy flag measures centreline proximity. The lateral-step counter
checks the trimmed junction box for the speed-scaled policy and also
counts movement in junction connectors.

Legacy flags by seed were Normal Aleje Jerozolimskie seed 43 (1), Normal Aleje Jerozolimskie seed 71 (1), Normal Marszałkowska seed 17 (1), Busy Aleje Jerozolimskie seed 71 (1), Busy Marszałkowska seed 17 (1).

Normal Aleje seeds 17 and 43 each recorded a settled outward move. No
pass was completed in either run. An outward lane change earns no pass
credit until the car clears the original leader.

Busy Aleje seed 71 recorded three commitments, one settled lateral move and
zero completed passes. The minute counters do not identify which drivers
failed to settle or why.
