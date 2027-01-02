- On Android, one short stop less in the first seconds of a drive.

## Backlog
- fixed: graphics memory for the first drive was asked for while the player drove, and the whole game waited for it

## Evidence
Every Nothing Phone drive stops once for 65 to 70 ms about 4 s in, and for about 150 ms on a new player's first drive, while map
sectors are read. In the cloud (drawn, Low, Marszałkowska, seed 17), each of four drives asked the graphics driver for one more
256 MB block in its first 3 s, and never again. With this change that block comes under the
loading bar, and a drive of 35 s asks for none; the game's memory afterwards is the same (6.2 GB of address space both ways).

That this block is the phone's stop is the likely cause, not yet shown there: compare a start with `--no-room`. The log line
`graphics memory: room for 64 MB in N ms` says how long the phone took to hand it out. Headless checks have no graphics driver, so
`check_tiers` only checks that the call and its kept piece are there.
