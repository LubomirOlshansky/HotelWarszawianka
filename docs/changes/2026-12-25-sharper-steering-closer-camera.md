- The car turns in quicker and tighter: it answers your thumb straight away instead of a moment later.
- The camera starts closer to your car, and you can zoom in one step further than before. Close up, it looks further down the road.

## Backlog
- fixed: F's "the steering is heavy, not agile or sensitive enough": Realnie, the default since build 23, had turned half as far as the arcade car 0.3 s into a turn (guard: check_handling `_turn_in`)
- fixed: the close zooms left most of the look-ahead unused; from 40 m down it grows (follow_camera.gd `lead_share`; guard: check_camera `_classic_sight`)
- found: a save still on the old 40 m start moves to the new 28 m once; a player who had picked 40 m on purpose can't be told apart and zooms out one or two steps
- found: Wznosząca at a 28 m zoom shows about 1.2 s of road at 108 km/h; it is not the default, so its own numbers were left alone

## Evidence
Realnie on the default slider, the striped hatch, the real car and controls at 60 steps a second:

| Measured | Before | After | Arcade car |
| --- | --- | --- | --- |
| Turned after 0.3 s, slider, 50 / 90 km/h | 7.1° / 3.8° | 11.9° / 6.8° | 14.5° / 8.5° |
| 90 % of the turn, slider, 50 / 90 km/h | 266 / 350 ms | 183 / 233 ms | 166 / 183 ms |
| 90 % of the turn, arrows, 50 km/h | 366 ms | 300 ms | 266 ms |
| 90° corner from 50 km/h, slider | 2.5 s, 30 m | 1.9 s, 21 m | 1.6 s, 17 m |
| Heading still turned after letting go, 50 km/h | 4.7° | 3.2° | 2.0° |

| Zoom | Road ahead at 108 km/h before | After |
| --- | --- | --- |
| 40 m (the old start) | 1.6 s | 1.6 s |
| 28 m (the new start) | 1.1 s | 1.3 s |
| 20 m | 0.8 s | 1.0 s |
| 15 m (new) | 0.6 s | 0.75 s |
