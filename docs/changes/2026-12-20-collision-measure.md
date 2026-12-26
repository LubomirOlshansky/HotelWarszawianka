- A light nudge in moving traffic feels like a nudge. A patrol car hitting you while you are stopped no longer counts as your offence.

## Backlog

- fixed: C01, collision feedback measures how fast the vehicles close on each other
- fixed: C05, a single physics tick can report hits on several vehicles
- fixed: H04 (bug hunt 26 Dec), a car still parked but pulling out of a driveway published no velocity, so a light rear touch read as a crash; guarded in check_traffic_bodies

## Evidence

### Collision listeners

| Listener | Input |
| --- | --- |
| Police bump strikes and ram escalation, ambulance and fire engine fault | Player's own approach, capped at closing speed |
| Race blame in street rival and Tajny dialogue | Player's own approach, capped at closing speed |
| Jobs and jars, rides, tours, bar crawl, VIPKAC, Tajny delivery and chatter | Closing speed |
| Traffic driver dialogue and horns | Closing-speed events |
| Impact SFX, crash FX and haptics | Strongest closing speed in the tick |
| Traffic and racer daze | Legacy first-slide speed and 2 m/s gate |
| Traffic shove | Same first-slide gate, with traffic's existing `player_vel` sample |

The car measures pre-move closing speed in m/s at every slide point, with the existing attenuation for corner slips. The strongest point per collider drives `bumped` and `bump_pressure`. The strongest point in the tick drives impact and haptics. Synchronous listeners read `car.last_hit_own` or `traffic.last_bump_own` for fault. The separate traffic response uses the original gate, daze input and shove velocity until PR 3, which also takes C06.

The car reuses its contact records and expiry buffers. Traffic caches each pooled body's velocity with its collision pose, clears it on release and uses the body's pool slot for event dispatch.

### Race regression trace

Guided pro, catch on, seed 1. These diagnostics used the same route, seed and car response. Each variant changed the inputs to the traffic pressure listener.

| Pressure inputs | Player (s) | Rival (s) |
| --- | ---: | ---: |
| Initial PR 2 | 75.00 | 64.77 |
| First collider only, closing gate and daze | 75.00 | 64.77 |
| Closing gate and daze, old shove velocity | 75.47 | 59.02 |
| Closing gate, old daze speed on the first collider | 45.68 | 59.38 |
| First-slide legacy gate, closing speed for daze | 43.50 | 55.47 |
| First-slide legacy gate and daze on just the missed 7.833 s tick | 39.68 | 56.98 |
| First-slide legacy gate and daze, pre-hit shove velocity | 42.80 | 55.47 |
| First-slide legacy gate and daze, old shove velocity | 41.88 | 56.52 |

At 7.817 s the racer on edge 2717 took a 14.20 m/s closing hit. Both daze inputs reached the 2.50 s cap. At 7.833 s two slide results belonged to the same racer. Closing was 1.23 m/s, while the legacy input was 18.17 m/s. The closing gate skipped the traffic response. The legacy branch on that tick shoved the racer from 17.00 to 17.37 m/s and refreshed daze from 2.48 to 2.50 s. Reinstating just that response changed how the player reached the next queue.

At 17.383 s an ordinary car on edge 235 had four slide results, all for the same collider. The closing gate skipped the 1.29 m/s follow-up. The legacy 19.69 m/s input would have shoved it from 18.45 to 18.93 m/s and refreshed its daze to 2.50 s. At 18.267 s closing of 4.32 m/s let through the same shove in both daze variants, from 14.83 to 15.93 m/s. Closing left 1.60 s of daze, while the old 18.45 m/s input refreshed it to 2.50 s. Daze applies a brake of at least 4 m/s² and lets lateral shove carry the car across its lane before it steers back.

At 24.017 s the initial PR 2 player was doing 6.82 m/s at route sample 135, with the racer 186 m away. With the legacy gate and daze and the pre-hit shove, the player was doing 20.47 m/s at sample 172. Both had the brake off there. Total player braking was 0.58 s in the slow run and 1.23 s in the 42.80 s run. The early missed shove and the later traffic daze changes caused the delay behind ordinary traffic.

### Junction benchmark

```sh
godot --headless --path game --fixed-fps 60 --quit-after 4200 \
  --script res://tools/check_collision_bench.gd -- --nosave
```

Książęca at Kruczkowskiego on the committed lane graph. Five fixed-tape approaches per run, seed 2026, Mid collisions, 600 warm-up ticks and 2,700 measured ticks. Hit-frame p99 sums car physics and traffic body-pool time on every tick with at least one slide contact. The headless fixture uses flat ground and live traffic.

Godot 4.7.2, five sequential before/after pairs on the same headless Linux machine. Timings are medians across runs. Counts were identical within each build.

| Metric | Base 251d54d1aca6 | Initial PR 2 | Follow-up |
| --- | ---: | ---: | ---: |
| Car physics (µs/tick) | 43.89 | 53.11 | 52.48 |
| Traffic bodies (µs/tick) | 51.45 | 67.81 | 56.15 |
| Hit-frame p99 (µs) | 282 | 386 | 349 |
| Hit frames / raw contact points | 131 / 215 | 167 / 273 | 131 / 215 |
| Pressure events / bumps / impacts | 30 / 12 / 18 | 26 / 11 / 19 | 27 / 12 / 19 |
| Junction crossings | 3 of 5 | 3 of 5 | 3 of 5 |

The base and follow-up columns come from the same five pairs. Base → follow-up p99 in µs was 275 → 359, 362 → 365, 307 → 288, 243 → 349 and 282 → 247. The median paired change was +3 µs. Two follow-up runs met the 300 µs review target. The initial PR 2 column is from the earlier session, whose base p99 was 289 µs and whose median paired increase was 97 µs.

Five further pairs used `taskset -c 2` and alternated which build ran first. Car physics fell from 45.99 to 38.13 µs/tick and traffic bodies from 53.77 to 45.34 µs/tick. Both builds had a median p99 of 253 µs. The five base → follow-up p99 pairs were 277 → 284, 253 → 233, 251 → 253, 258 → 253 and 241 → 237 µs. The median paired change was −4 µs, and all five follow-up runs met 300 µs. Hit and event counts matched the unpinned runs.

### Race guard

`check_race_bench --real-car --guard` gave four finite finishes with zero jumps or unsticks. The follow-up matches the original marks to the tick.

| Guard draw | Player base → initial PR 2 → follow-up (s) | Rival base → initial PR 2 → follow-up (s) |
| --- | ---: | ---: |
| Guided pro, catch on, seed 1 | 41.88 → 75.00 → 41.88 | 56.52 → 64.77 → 56.52 |
| Guided pro, catch on, seed 2 | 51.10 → 74.97 → 51.10 | 66.43 → 66.18 → 66.43 |
| Guided pro, catch off, seed 1 | 41.88 → 87.75 → 41.88 | 64.95 → 66.83 → 64.95 |
| Mike novice, catch on, seed 0 | 143.72 → 144.78 → 143.72 | 82.73 → 82.73 → 82.73 |

With the first-slide gate and daze restored, feeding shove the pre-hit velocity still moved the player marks to 42.80, 50.03, 47.07 and 156.97 s in table order. Keeping the existing shove velocity restores the marks across the matrix.

A body-pool optimisation that skipped reapplying the collision layer to retained bodies split the Mike trace at 34.433 s. HEAD reported one slide and a shove at that tick. Skipping the layer write moved the contact to the next tick and the finish to 152.58 s. Restoring the write reproduced the complete HEAD car-motion and traffic-response trace for that draw.

### Focused checks

- `check_collide_rules` passed all 24 wall cases. Its two-mover fixture reported 5.92 and 9.13 m/s closing in the same tick and used the stronger one for impact.
- `check_police` passed 152 cases. The moving patrol nudge gave zero bumps and zero strikes while retaining its legacy shove and daze. A patrol rear-ending the stopped player measured 12.0 m/s closing and 0.0 m/s player approach, with zero strikes.
- `check_side_jobs` passed 221 play checks. The moving nudge kept all six jars and produced zero clinks.
- `check_handling`, `check_stuck_offer`, `check_traffic_bodies`, `check_rivals` and `check_road_life` passed.
