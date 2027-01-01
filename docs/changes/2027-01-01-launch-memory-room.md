## Backlog
- fixed: loading the game's scripts stood at 773 of 800 MB, and at 799 with map batch 4

## Evidence
Every script that main.gd names in a `preload` is held in memory as text trees until the last one is compiled, about 5 KB a line.
Nine activities that almost nothing but main.gd names (the rescue line, Promo Mode, the street racers, Łuber, the padel and coffee
calls, the night meet, the boat race, the story starts and the road life; 20,080 lines) are now read beside the city's
build like the others (TD-55). `check_load_memory.gd`: 773 to 720 MB.

Nothing loads during play: the title stays until the build has them all. Headless in the cloud, three starts a side in turn:
scripts 8.2 to 8.4 s before, 7.1 to 7.4 s after; build 10.8 to 11.7 s before, 12.6 to 13.5 s after; together 19.5 and 20.3 s.
There the build has nothing to draw and catches up with the reading; on a phone it takes longer than the reading, but that is
not measured. Where it does catch up it now waits with the title's frames going on (`LoadYield.tick`'s second argument);
without that the title stood still for 1.7 s.

Measured and not used: reading the big scripts one after another before main.gd. It frees 31 MB for 10 % more reading time,
73 MB for over 50 %, because Godot reads a script's text again for each script that names it.

`check_tiers.gd` now fails when main.gd loads a script at the start that is not in the list read beside the build.
