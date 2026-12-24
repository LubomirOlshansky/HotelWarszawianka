- More happens on an ordinary drive: on the big avenues there is something to see about every 40 seconds, and the long empty stretches are shorter.
- Ambulances and fire engines on a call now really come past you instead of turning off before you see them.

## Backlog
- fixed: a learner car waiting at a red light kept every other small street moment away for up to 70 seconds
- fixed: a street scene waiting ahead was cleared whenever the route was measured again
- found: on some avenue drives the longest quiet stretch is still up to 87 s, because no free stretch comes up 6-12 s ahead; a slow real delivery had two of about two minutes on the clock

## Roadmap
- added: "Street events, pack 1 step 7: all of them measured together and tuned"

## Evidence
30 drives a side, headless on the prebuilt city, Low traffic, High quality, `tools/street_sample.sh` flags with `tools/street_beat.py`'s count: Aleje and Marszałkowska 10 x 240 s, Hoża and Powiśle 5 x 120 s. Moments per moving minute, with the standard error:

| Route | Before step 6 (593c498) | Main (c3ce10e) | This change | Longest quiet, middle: main -> this |
| --- | --- | --- | --- | --- |
| Aleje Jerozolimskie | not run | 1.15 ± 0.07 | 1.58 ± 0.05 | 66 -> 61 s |
| Marszałkowska | 1.23 ± 0.04 | 1.18 ± 0.07 | 1.48 ± 0.07 | 83 -> 57 s |
| Hoża | 1.10 ± 0.10 | 1.00 | 1.40 ± 0.10 | 48 -> 44 s |
| Powiśle | not run | 1.00 | 1.00 | 51 -> 51 s |

No kind came twice within five minutes in any drive. Script time of the road's owners over the same drives, desktop CPU: mean 29 -> 31 µs, 95th percentile 134 -> 135 µs a frame. No new models, so no new draw calls. The A56 number is owed before the next store build's upload; the way back to the old pace is `pacing.json` (`street_moments` `major_gap` [80, 105], `small_gap` [32, 46]; `crash_scenes` `small_wait` [30, 45], `major_wait` [80, 110]) with `FIRST` (150, 300) and `GAP` (210, 400) in `road_life.gd`.
