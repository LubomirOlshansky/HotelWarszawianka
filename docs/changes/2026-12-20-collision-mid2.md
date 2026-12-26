- DEV: try the new collision feel

## Backlog
- fixed: C06, the traffic shove read a one-frame-old player velocity (under mid2)
- found: mid2 hit-frame p99 348 us vs 300 us target and +9 us/tick traffic bodies; must be cut before mid2 becomes the default

## Decisions
- ADR-0019

## Evidence
**Mid2** is a session-only choice under DEV → Driving and can also be selected with
`--collide=mid2`. Medium remains the saved default. The four saved collision choices keep their
existing indices.

The player keeps Medium's share of the inward closing speed on a moving car and keeps the
tangent on a side swipe. The first square hit into a stopped car includes Medium's existing
pushback. The wall table is the same as Medium's. The legacy presets keep their existing traffic
and racer inputs from PR 2.

Mid2 starts daze, slide and yaw once per contact episode using closing speed, the player's
pre-move velocity, and the contact point. Sustained rear contact transfers a mass-scaled share
of the closing speed forward, including below the 2 m/s impact threshold. The daze table caps
police at 1.0 s and racers at 0.9 s. The top tier reaches its 2.0 s cap at 26 m/s. Traffic
shares the impact pose between the collision body and the drawing. Clearance runs when that
pose would change, using one reusable motion probe with cached body exclusions. Buses, trams
and trains use the heavy response in Mid2.

Traffic-manners PRs #1746 and #1751 can read `Traffic.Driver.hit_flash`. It counts down in
physics seconds from the capped Mid2 daze and clears on parking, release or a preset change.
For the phone comparison, see [20mid2](../phone-check/20mid2.md).


- `check_collide_rules` compares 36 wall cases and tests the Mid2 table. A 20 m/s follow into
  19 m/s keeps 19.75 m/s. The first square hit at 20 m/s into a stopped vehicle keeps 13.80 m/s
  with either Medium or Mid2, including the 1.20 m/s first-contact pushback. The head-on case
  caps reversal at 2.00 m/s. The centred impact has zero spin.
- `check_handling` found identical first contact and final pose and velocity at the fixed wall.
  `check_stuck_offer` offered a tow at 8.0 s in both pens, with identical final motion and stall
  state.
- `check_traffic_bodies` exercised the Mid2 contact with a zero render velocity sample and a
  nonzero pre-hit sample. The car moved 1.37 m sideways, yawed 7.2°, and returned in 1.83 s at up to
  2.50 m/s. The body and draw buffer agreed on yaw. A 0.50 m/s rear contact transferred
  0.20 m/s without starting a reaction. The clearance probe stopped the pose at a fixed
  obstacle. The bus kept its speed and pose.
- `check_police` passed 155 cases, including both presets on the moving nudge, the patrol rear-end
  and the player-at-fault ram. `check_side_jobs` passed 221 play checks. `check_rides`
  passed 932 checks. `check_rivals` passed 1,020 checks. `check_road_life`, `check_settings`,
  `check_dev_flags`, and `check_trains` passed.
- `check_lane_drive --set=A --driver=sloppy` ran both presets on 66 routes over 91.3 km
  using the JSON sector split. The per-route results matched, including 141 contacts, 3 dead
  stops, 6 unsticks, 77 tows, 37 head-on kicks and 15 pivots for each preset.

### Real-car race guard

The first divergent tick in seed 1 was 469 (7.817 s). The one contact was a town racer on
edge 2717. Its cached inward speed was 11.48 m/s against the player's 25.69 m/s, for 14.20 m/s
closing. Medium kept 18.06 m/s inward and Mid2 kept 22.14. Medium shoved the racer to
17.15 m/s and the original Mid2 reached 15.85 m/s with 0.90 s of daze and 0.84 rad/s of spin.
On tick 470 the original Mid2 recorded two slide results at 6.53 m/s closing and the racer
slowed to 15.69 m/s. With sustained transfer the racer reached 17.69 m/s on that tick, while
daze counted down to 0.883 s in both runs. The original lateral shift stayed below 0.1 mm
during the first contacts, yaw reached 11.7°, and those samples showed no clearance retry.

Seed 2 first diverged on tick 263 (4.383 s), with two slide results against a car on edge 1906.
Closing was 7.67 m/s against a cached 11.73 m/s inward speed. The player kept 13.35 m/s in
Medium and 17.49 in Mid2. The original Mid2 shoved the car to 14.80 m/s, with 0.644 s of daze,
−0.69 rad/s of spin and zero lateral shift. Yaw reached −8.2° during the first contacts, with
no clearance retry in those samples. On the next tick the original car slowed to 14.73 m/s
and sustained transfer brought it to 15.86 m/s. The race rival continued driving at the first
divergence in both seeds.

The relative keep made the player catch back up each tick, but the episode gate also removed
the forward shove on subsequent contacts, a version of PR 2's lost refresh. In the original
Mid2, seed 1 recorded 576 slide results against traffic on edge 3877 over six seconds. One
sample closed at 0.69 m/s, so it would also miss a 2 m/s gate applied every tick. With the
original pose checks held constant, restoring the missing lateral swerve alone gave 59.37
and 56.05 s. Restoring only the measured forward transfer gave 39.05 and 46.53 s. The hit
timers, yaw formula and recovery caps were the same in the forward-transfer comparison.

Both real-car guards passed, including the Mid2 limit of 60 ticks behind Medium on each guided
draw. All finishes were finite with zero jumps or unsticks. Mike's phone event fired, and the
four default marks matched PR 2 to the tick.

| Draw | Medium player / rival (s) | Original Mid2 player / rival (s) | Follow-up Mid2 player / rival (s) |
| --- | ---: | ---: | ---: |
| Guided pro, catch on, seed 1 | 41.88 / 56.52 | 55.10 / 61.50 | 39.05 / 58.02 |
| Guided pro, catch on, seed 2 | 51.10 / 66.43 | 56.40 / 95.98 | 49.62 / 60.73 |
| Guided pro, catch off, seed 1 | 41.88 / 64.95 | 55.10 / 66.48 | 39.05 / 67.12 |
| Mike novice, catch on, seed 0 | 143.72 / 82.73 | 141.45 / 82.73 | 149.13 / 82.73 |

Re-measured on main of 26 Dec (after the racer, bike-rider and lorry changes), both presets on this branch:

| Draw | Medium player / rival (s) | Mid2 player / rival (s) |
| --- | ---: | ---: |
| Guided pro, catch on, seed 1 | 40.90 / 56.22 | 42.60 / 56.73 |
| Guided pro, catch on, seed 2 | 58.88 / 68.30 | 46.95 / 62.98 |
| Guided pro, catch off, seed 1 | 40.90 / 65.82 | 42.60 / 65.27 |
| Mike novice, catch on, seed 0 | 132.90 / 81.97 | 133.85 / 81.97 |

The guard's Medium marks are now 2454 / 3533 / 2454 ticks. Mid2 is 1.7 s behind Medium on guided seed 1, so the Mid2 guard (`--real-car --guard --collide=mid2`, not a CI step) fails on two draws. It's open before PR 5, together with the hit-frame p99. Mid2 stays DEV-only until then.

### Junction benchmark

`check_collision_bench` ran five sequential pairs on Godot 4.7.2 headless Linux, pinned to CPU 2,
alternating the order. Each preset drove the same fixed tape at Książęca and Kruczkowskiego for
five approaches, 600 warm-up ticks and 2,700 measured ticks at 60 Hz. Hit-frame p99 is the sum of
car physics and traffic body time on frames with slide contacts.

| Pair | Medium car µs/tick | Mid2 car µs/tick | Medium traffic µs/tick | Mid2 traffic µs/tick | Medium p99 µs | Mid2 p99 µs |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 58.37 | 44.92 | 51.43 | 50.13 | 402 | 348 |
| 2 | 45.37 | 41.43 | 44.50 | 48.47 | 285 | 343 |
| 3 | 37.68 | 41.79 | 37.48 | 46.87 | 232 | 294 |
| 4 | 44.72 | 55.96 | 42.62 | 56.41 | 266 | 608 |
| 5 | 39.16 | 59.08 | 38.43 | 59.28 | 248 | 390 |
| Median | 44.72 | 44.92 | 42.62 | 50.13 | 266 | 348 |

The original PR 3 medians were 38.39 / 49.98 µs per tick for the car, 47.53 / 66.95 µs per
tick for traffic bodies, and 270 / 354 µs hit-frame p99 (Medium / Mid2). The follow-up
median paired increases were 9.39 µs per traffic tick and 62 µs hit-frame p99. One Mid2 run
met 300 µs. The p99 and +5 µs traffic targets remain open.

In the original PR profile, 430 pose checks took 8.57 ms over the run, of which 4.42 ms
was spent in world checks. All 430 checked an endpoint, and none triggered a long sweep
or rejected a pose. The follow-up shares one inset motion probe, parameter object and result
object, with cached collider exclusions. It also bounds the body pool's distance sort to
12 entries and keeps the slot on the driver. A separate instrumented follow-up counted
429 checks over 2,700 ticks. At its p99 frame, car physics took 256 µs and traffic bodies
took 104 µs, including 54 µs stepping the aftermath. An isolated diagnostic that bypassed
clearance altogether still measured a 323 µs p99 with the same contact counts on that run.

Medium recorded 131 hit frames, 215 contacts and three junction passes per run, matching
the original PR 3 control tape. Mid2 recorded 104 hit frames, 152 contacts and five
junction passes. `tools/verify.sh --only=collisionbench` ran the Mid2 tape on the committed
lane graph and passed its contact and traversal checks. The timing targets are evaluated
with the paired runs.

### Hit-frame cost follow-up

Temporary step timers on HEAD measured 254 µs in the car and 126 µs in traffic at the
instrumented Mid2 p99. The car spent 78 µs on corner slip, 16 µs measuring and grouping
contacts, 58 µs dispatching them, and 2 µs on the final velocity response. Traffic spent
51 µs stepping hit aftermath, including 39 µs in clearance. The road and walker checks
took 11 µs, lane occupants took 6 µs, and the motion query and its setup took 19 µs.
Across all 2,700 ticks, aftermath averaged 4.4 µs per tick. Clearance ran on 429 ticks
and averaged 17.8 µs on those ticks. A second instrumented pass split contact grouping
and reads (7.5 µs per hit frame) from the closing-speed calculation (3.2 µs). The relative
mover calculation averaged 6.8 µs on the 94 hit frames that took that branch.

The car reuses each slide result across corner slip, contact grouping, and response.
It reads each measured normal once and omits the incidence angle when dispatch only
needs closing speed and own approach. The corner search reuses the pose and probe motion
across candidate steps. Traffic skips sustained transfer before classifying the vehicle
when it cannot move or the contact points away from forward transfer. It skips yaw
integration at zero yaw and spin, and skips route geometry when neither shift nor yaw can
change. Each body slot reuses a motion query with its exclusion already set. The body
pool reuses the basis when yaw is unchanged, refreshes heavy metadata when it changes,
and still refreshes collision layers and body poses in the original order.

Both presets matched HEAD byte for byte in a temporary 2,700-tick junction trace of player
motion, slide contacts, traffic driver and body poses, aftermath state, and feedback events.
The two real-car guards passed with identical result JSON, including player finishes at
2,343 / 2,977 / 2,343 / 8,948 ticks for Mid2 and 2,513 / 3,066 / 2,513 / 8,623 ticks for
Medium. The outcomes of `check_collide_rules`, `check_handling`, `check_stuck_offer`,
`check_police`, `check_traffic_bodies`, and `check_juice` matched HEAD. The temporary
trace and timers were removed.

The final `check_collision_bench` series ran five pairs for each revision on Godot 4.7.2
headless Linux, pinned to CPU 3, with the other Godot checks idle. The order of presets
and revisions alternated. HEAD was `1fb79d4f6966`. The traffic delta is Mid2 minus Medium
within each pair.

| Revision | Pair | Medium car µs/tick | Mid2 car µs/tick | Medium traffic µs/tick | Mid2 traffic µs/tick | Traffic Δ µs/tick | Medium p99 µs | Mid2 p99 µs |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| HEAD | 1 | 54.83 | 54.82 | 49.67 | 58.03 | 8.36 | 339 | 354 |
| HEAD | 2 | 51.76 | 54.90 | 49.97 | 59.90 | 9.93 | 309 | 378 |
| HEAD | 3 | 36.81 | 50.84 | 38.12 | 55.18 | 17.06 | 221 | 413 |
| HEAD | 4 | 55.88 | 66.25 | 52.65 | 69.80 | 17.15 | 263 | 509 |
| HEAD | 5 | 52.11 | 37.55 | 49.00 | 43.89 | −5.11 | 285 | 338 |
| HEAD median | | 52.11 | 54.82 | 49.67 | 58.03 | 9.93 | 285 | 378 |
| Tree | 1 | 58.39 | 46.24 | 51.31 | 50.62 | −0.69 | 315 | 444 |
| Tree | 2 | 52.61 | 37.96 | 49.33 | 44.02 | −5.31 | 287 | 309 |
| Tree | 3 | 49.70 | 47.30 | 48.78 | 50.07 | 1.29 | 307 | 334 |
| Tree | 4 | 50.42 | 57.07 | 45.92 | 60.97 | 15.05 | 281 | 385 |
| Tree | 5 | 46.29 | 47.16 | 44.14 | 49.58 | 5.44 | 259 | 300 |
| Tree median | | 50.42 | 47.16 | 48.78 | 50.07 | 1.29 | 287 | 334 |

Mid2's median p99 fell by 44 µs to 334 µs, leaving 34 µs above the gate. The median
paired traffic overhead fell from 9.93 to 1.29 µs/tick and met the +5 µs/tick gate.
One of five tree runs reached 300 µs. The earlier five-pair series on CPU 3, with
correctness checks on other cores, put Mid2 at 377 → 309 µs and the median paired
traffic overhead at 0.62 → 2.04 µs/tick. Timing varied across runs in both series.
The p99 gate remains open and Mid2 stays a DEV preset.
