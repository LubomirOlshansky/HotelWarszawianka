- On Android, one short stop less in the first seconds of a drive.

## Backlog
- fixed: graphics memory for the first drive was asked for while the player drove, and the whole game waited for it

## Evidence
Every Nothing Phone drive stops once for 65 to 70 ms about 4 s in, and for about 150 ms on a new player's first drive, while map
sectors are read. In the cloud (drawn, Low, Marszałkowska, seed 17), each of four drives asked the graphics driver for one more
256 MB block in its first 3 s, and never again. With this change that block comes under the
loading bar, and a drive of 35 s asks for none; the game's memory afterwards is the same (6.2 GB of address space both ways).

Nothing Phone, Low, behind the car, one app, `--no-room` against with, in turn:

| | without | with |
| --- | --- | --- |
| longest frame in the first 10 s, four drives a side (ms) | 91.5, 86.2, 92.3, 64.1 | 62.3, 54.8, 55.7, 55.4 |
| the stop about 3.5 s in | in every drive | in none |
| p50 / p95 of the whole drive (ms) | 17.41 / 23.83 | 17.44 / 23.76 |
| cleared data: longest frame in the first 10 s (ms), icon to TAP TO DRIVE (s) | 75.4, 56.5 | 49.8, 56.7 |
| memory of the app (MB) | 1464 to 1467 | 1464 to 1474 |

The phone took 94 to 111 ms to hand the block out (`graphics memory: room for 64 MB in N ms`), and 1 ms in some later starts.
Headless checks have no graphics driver, so `check_tiers` only checks that the call and its kept piece are there.
