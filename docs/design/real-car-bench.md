# Real-car race bench (C4a)

The race bench can now measure a physics-driven player car against the real race sessions. All three cohorts are bots and still need calibration against human play. They send stick input through Point mode in `DriveControls`, while the game defaults to Classic. The harness uses Low traffic, Normal rival difficulty, zero prior losses, flat ground and collision-enabled traffic at 60 Hz. The player car and traffic use the production default Mid collision preset. The camera follows the player at the bench's fixed yaw.

Pro plans with the full `RaceBench.pro_skill()` profile and can use proof-backed `RaceCuts.curve` links. It sets corner speeds from sampled curvature and the model's steering limit. The rival line's backward pass sets the braking distance from those speeds and the real car's braking rate. Average takes roads and uses lower limits, lower throttle on straights and seeded reaction delays and heading errors. Novice keeps the fixed bend targets from the careful lane controller with more lookahead, slower reactions and larger heading errors. Each draw starts in its own Godot process. Traffic, driver and rival seed indices are paired across catch ON and OFF. OFF sets only the race copy of each rival's `catch` stat to 1.0. C4b covers human-trace calibration, numeric gates and the 1,200-race run.

## Courses and builds

The six ladder courses use frozen map X/Z start coordinates and existing rival finishes. The start is snapped to the road and oriented toward the finish before release. Builds use garage stats, model handling, no nitro and the stock starter hatch for the two story races.

| Scenario | Frozen start X/Z or story grid | Finish X/Z | Class build |
|---|---|---|---|
| Janusz | (−911.6, 278.6) | Plac Trzech Krzyży (−116.1, 590.4) | D Hatch, tyres 1 |
| Słoik | (−1161.8, −456.9) | Złote Tarasy (−1514.0, 359.6) | D Hatch, tyres 1 |
| Bartek | (200, −400) | Plac Trzech Krzyży (−116.1, 590.4) | C Mjata, tyres 1 |
| Seba | (1000, −153) | Stadion Narodowy (1493.4, −379.5) | C Mjata, tyres 1 |
| Zbyszek | (−300, −415) | Centrum Nauki Kopernik (278.9, −821.4) | B Kadilak, engine 1, tyres 2 |
| Mike | (−2314, −60) | Rondo ONZ (−1733.6, 64.9) | A Mruczelago, tyres 2 |
| Guided | (−911.6, 278.6), `Rivals.grid_spot` | Palm, `FIRST_FINISH` (−227.2, 265.4) | D Hatch, stock |
| Trzy mosty | Rondo Daszyńskiego, `TrzyMosty.start_lane` | Stadion Narodowy (1543.5, −349.8), seven legs and three ordered checkpoints | A Mruczelago, tyres 2 |
| Kebabulo | Palm kerb, `_grid_to` | Kebab U Kemala (−1649.2, 747.6) via Plac Trzech Krzyży | D Hatch, stock |
| Street meet | Plac Defilad scatter grid, night one | Meet 2 (1326.0, −787.0), eight opponents | D Hatch, tyres 1 |

The legacy ghost matrices retain their recorded roll-up fixture. The real-car guided race starts level with Janusz on the Palm course. The final uses Seba's final profile and a 900 s timeout. Other races have 420 s. The ordinary and guided races check arrivals every frame and give the player ties. The final checks the player's ordered checkpoints and finish at 5 Hz. The meet checks the player every quarter second with the 22 m arrival radius and uses the session's 12 m rival approach rule. The final, Kebabulo and the meet advance rivals before checking the player. The pack uses the legacy bench's staggered road entry at or after the pin. The player coasts after crossing while the bench continues timing the opposition.

## Baseline

The run uses the committed lane graph with `NW_MAP_PACK=off`. Full-map runs are needed to measure buildings, fences, kerbs, water, stacked roads and shortcut clearance. A stall is time below 2 m/s from two seconds after launch until the player's finish or timeout. The JSON also gives the portion of stall time with an active traffic contact. Moving time and distance are measured by the curvature of the nearest point on the planned line, with roughly 40 m radius as the cutoff for corners. Reversals use the 8 m `LEAD_MARGIN` at 5 Hz until the first crossing. Pack visibility measures time with at least one unfinished opponent in view. The harness records production car unsticks and applies no tow.

```sh
NW_MAP_PACK=off zsh tools/race_bench.sh --real-car --runs=3 --jobs=4 --out=/tmp/c4a-round2-class
```

Each cell gives wins out of three draws, followed by the median signed finish gap and its IQR in seconds. Positive gaps mean the player finished first. For the meet, the gap uses the first opponent to arrive. The JSON includes each crossing time, race places, ordered checkpoint times, lead reversals, visibility and stall seconds. It also records the player's actual `Car.top_speed()`, measured peak, seconds with the brakes active, sampled route length and distance driven, plus each rival's cuts taken. The generated Markdown reports the race summaries.

### Class builds

The 180 draws took 15m 09s wall time on four workers, with some overlap from verification. Every player finished, and all draws stayed finite with zero jumps or unsticks. There were 18 paired finishes within two seconds. Four rivals timed out, on Słoik average seed 1 and Mike pro seed 2 in both catch modes. An opposing DNF can count as a win. Median gaps and IQR use paired finishes. The optional stock-hatch rerun was skipped.

[Raw JSON](/tmp/c4a-round2-class.json) · [Full Markdown summary](/tmp/c4a-round2-class.md)

| Scenario | Pro ON | Pro OFF | Avg ON | Avg OFF | Novice ON | Novice OFF |
|---|---:|---:|---:|---:|---:|---:|
| Janusz | 1/3, -9.9 (10.1) | 1/3, -1.3 (15.7) | 2/3, +1.1 (9.7) | 2/3, +10.5 (11.2) | 1/3, -7.3 (7.2) | 1/3, -7.3 (9.5) |
| Słoik | 3/3, +11.2 (6.7) | 3/3, +14.9 (3.8) | 3/3, +10.0 (8.0) | 3/3, +16.0 (1.6) | 0/3, -13.4 (3.7) | 0/3, -13.7 (3.7) |
| Bartek | 3/3, +3.1 (4.1) | 3/3, +10.8 (0.1) | 3/3, +10.3 (0.5) | 2/3, +5.2 (9.0) | 0/3, -33.5 (2.2) | 0/3, -33.5 (2.2) |
| Seba | 3/3, +1.5 (1.9) | 2/3, +3.5 (4.3) | 2/3, +7.7 (5.5) | 2/3, +8.9 (6.2) | 0/3, -31.1 (3.5) | 0/3, -31.1 (3.4) |
| Zbyszek | 3/3, +1.0 (2.5) | 3/3, +11.4 (3.2) | 0/3, -13.8 (6.3) | 0/3, -13.8 (6.8) | 0/3, -17.1 (4.0) | 0/3, -17.1 (4.0) |
| Mike | 3/3, +56.7 (0.5) | 3/3, +36.8 (21.1) | 0/3, -15.6 (4.9) | 0/3, -15.6 (4.9) | 0/3, -61.3 (3.9) | 0/3, -61.3 (3.9) |
| Guided | 3/3, +12.9 (16.3) | 3/3, +11.7 (4.8) | 3/3, +9.5 (5.6) | 3/3, +18.0 (4.6) | 2/3, +0.9 (14.8) | 2/3, +9.6 (19.4) |
| Trzy mosty | 0/3, -23.1 (11.1) | 2/3, +11.9 (16.2) | 0/3, -35.4 (10.3) | 1/3, -20.0 (16.8) | 0/3, -138.1 (20.4) | 0/3, -143.9 (29.9) |
| Kebabulo | 3/3, +7.5 (1.9) | 3/3, +13.9 (8.8) | 2/3, +0.8 (4.6) | 3/3, +10.2 (8.6) | 0/3, -18.1 (29.8) | 0/3, -18.1 (29.5) |
| Street meet | 0/3, -11.2 (5.8) | 0/3, -11.2 (6.5) | 0/3, -23.2 (8.1) | 0/3, -23.0 (9.8) | 0/3, -66.6 (6.5) | 0/3, -66.6 (6.5) |

Pro won 16 of 18 ladder draws with catch ON and 15 of 18 with catch OFF. The median lead across the 17 paired finishes per mode was 3.1 s ON and 10.9 s OFF. The earlier order-dependent run with the careful pro had a median deficit on every ladder course. In the rerun Janusz is the only ladder course with a median pro deficit, at 9.9 s ON and 1.3 s OFF. Pro also trails in the street meet by 11.2 s in both modes and in Trzy mosty by 23.1 s with catch ON. With catch OFF, pro leads the final by a median of 11.9 s.

- **Peak speed and catch-up.** Pro recorded the higher peak speed in all 18 ladder draws with catch OFF. With catch ON, the rival recorded the higher peak in 16 of 18. In the final, Seba's median peak was 42.1 m/s ON and 33.0 m/s OFF. The paired final results show that catch-up can change the outcome even when pro also runs faster in the ON draw.
- **Corners and routes.** On Seba's ladder course, pro averaged 15.9 m/s while moving in corners with catch ON and 20.3 m/s on straighter sections. Its median gap moved from 18.5 s behind in the earlier run to 1.5 s ahead. In the final, Seba took one cut per draw and pro took roads. Each street-meet opponent also used one cut per draw. These measurements describe the player line and rival cut counts. They leave the separate contributions of moving traffic, corner pace and route choice to the remaining finish gaps unresolved.
- **Traffic stalls.** Pro spent 5.6 s stalled with traffic contact in each of its two Janusz ON losses of about 10 s. With catch ON, the final and street meet had median contact stalls of 9.2 s and 4.8 s respectively, both shorter than their median finish deficits.

## Verification

The `realcarbench` guard runs guided pro with catch ON at seeds 1 and 2, guided pro with catch OFF at seed 1, and Mike novice with catch ON at seed 0. It checks finite finishes without jumps or unsticks, Mid collision presets, catch caps and Mike's phone event.

The guard also repeats the two guided ON draws in reverse submission order, moving from one worker to two. Every measurement matched, including the player and rival crossing times of 54.9833 s and 55.8333 s for seed 1, and 53.8333 s and 66.7333 s for seed 2. The four guard rows also matched the four-worker baseline. All 24 ON/OFF pairs that kept catch-up at 1.0 had identical crossing times.

| Check | Result | Wall time |
|---|---|---:|
| Standalone real-car guard | Pass | 93 s in the bench |
| `realcarbench` | Pass | 104 s |
| `racebench` | Pass, 44 legacy quick races | 92 s |
| `rivals` | Pass, 988 assertions | 33 s |
| `architecture` | Pass | 49 s |
| `decisions` | Pass, 39 records | 1 s |

The five verify steps ran with `NW_MAP_PACK=off`. The fixed-FPS audit and CI step registry check also passed. The earlier lane controller extraction was checked on a separate local split built with manifest-matched map assets. All 13 routes passed with both the original and extracted controller, with crossing times within 0.1 s. The current rerun used the committed graph.

## CI cost and map pack

The quick guard (`realcarbench`, quick tier) runs four draws, each in its own Godot process: guided pro ON, guided pro OFF, a replay of guided pro ON in reverse order on two workers, and Mike novice ON. It took 33-104 s wall locally (104 s with other work running). The draws read only the committed lane graph through `RaceBench.open()` with flat heights, so they do not depend on `NW_MAP_PACK` or the map pack; the replay compares crossing times to 4 decimals. If the quick shard grows by more than about 2 minutes on CI, the step moves to the slow tier.
