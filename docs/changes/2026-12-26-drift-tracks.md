- The National Stadium has four drift tracks now: Patelnia (one long slide round a fried egg), the figure eight, Agrafka (five handbrake hairpins) and Wisła (upstream from bridge to bridge, swing after swing). Three stars to earn on each, with money for every star.
- The figure eight is tighter, so the tail can really be swung from one side to the other, also behind Hrabia. The gas thumb can slide up onto the handbrake and hold both.

## Backlog
- fixed: no run on the stadium's track could link two slides: the ways between its bends were too long (Astra's critique)
- fixed: a run the clock ended could be the best run and pass the qualifying
- fixed: at the crossing, Hrabia counted as close behind or ahead when he was half a lap away
- fixed: the angle dial was green from 28 degrees though it pays in full from 42
- fixed: the last line of a tip in the stadium was cut off
- fixed: a car far off the stadium's track could be put on a road it had driven long ago
- fixed: at the stadium, knocked cones flew along over the car's roof in a row
- fixed: the points and the time in the stadium were hard to read over the adverts (a dark plate behind them now)
- fixed: the track wall could stand on a floor advert
- found: the stadium's frame note in a tools/playtest.py run gives an old frame's draw calls and logs an error (the tool stops drawing between moves); a normal run draws 15 of 20
- found: Lena's warm-up can still end before the player has learned the swing under pressure (Astra's third finding); wait for players' first runs

## Evidence
Plan `docs/plans/2026-12-26-drift-tracks.md`, research `docs/research/2026-12-26-drift-tracks.md`. Test driver, 10 seeds a kind, points as median (kind: good 42 degrees and 0.10 s late, late 0.24 s):

| Track | Good: finished, points | Late | Swings (good) |
|---|---|---|---|
| Patelnia | 10/10, 4,900 | 10/10, 5,000 | 0, one slide up to 219 m |
| Osemka (before: 0 swings in every run) | 9/10, 5,600 | 10/10, 5,000 | 1 to 2 |
| Agrafka with the handbrake | 10/10, 5,750 | 10/10, 5,600 | 4 |
| Agrafka without it | 6/10 | 9/10, 2,400 | |
| Wisla | 10/10, 3,900 | 8/10, 2,500 | 3 to 4 |
