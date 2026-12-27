## Backlog
- fixed: Mid2 (DEV trial collision preset), a car rammed square from behind did not swerve aside as it does in Medium, so the player pushed it down the road into the queue ahead and stalled (guided race seed 1: 1.1 s stalled, 1.7 s behind Medium)
- fixed: car.gd let go of its slide collision objects after each hit tick (audit note on #2147)
- found: the cloud hit-frame p99 target of 300 µs is noise on today's containers (Medium alone reads 293 to 394 µs); compare Mid2 with Medium in pinned pairs instead, and take the A56 number before the default switch

## Evidence

Medium's `_shove` swerve is now `_swerve_away`, which Medium and Mid2 both call. Mid2 calls it with no side term, because its `hit_slide` already carries the side push. A lorry and a car inside a junction stay as they were. Medium's code path and its race marks did not change.

Real-car guard (`--real-car --guard`), finishes in seconds:

| Draw | Medium | Mid2 before | Mid2 now |
| --- | ---: | ---: | ---: |
| guided/pro/on/1 | 40.90 | 42.60 | 41.32 |
| guided/pro/on/2 | 58.88 | 46.95 | 52.55 |
| guided/pro/off/1 | 40.90 | 42.60 | 41.32 |
| mike/novice/on/0 | 132.90 | 133.85 | 134.05 |

The Mid2 guard (each guided draw within 1 s of Medium) now passes.

Collision bench, five alternating pairs pinned to one core, medians:

| | car µs/tick | traffic bodies µs/tick | hit-frame p99 µs |
| --- | ---: | ---: | ---: |
| Medium | 40.73 | 55.06 | 306 |
| Mid2 | 41.35 | 57.17 | 359 |

Mid2's route has twice the pressure ticks and impacts of Medium's (28 vs 14, 13 vs 6), and it costs about 0.05 ms more on a frame with a hit. Whether that fits the phone's +0.25 ms rule is for the A56 to say before PR 5.

`check_traffic_bodies` has a new case: a square rear hit and a sustained rear push in Mid2 must slide the car aside. Without the fix it fails both.
