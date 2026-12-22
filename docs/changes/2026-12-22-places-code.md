- The game loads faster: the squares, stalls and street details are put in place in about half the time.

## Backlog
- fixed: the 30 places (places.gd) were loaded one script at a time while the city was built. Godot drops a parsed script when nothing that is loading holds it, so models.gd, props.gd and place.gd were parsed again for every place, at every launch. The table preloads the scripts now, and main.gd holds props.gd (it was parsed 38 times while the game's scripts loaded)
- found: the editor parses far more often than a phone (39 MB read for 12 MB of scripts, lang.gd 70 times); the release engine does not, so script loading is measured on a release build only
- found: loading the start's sectors while the scripts load gains nothing (they come in about 0.5 s after the scripts, as they do one after the other) and gives "Bug in ResourceLoader logic" errors: not worth trying again on 4.7

## Evidence
- Cloud, a release build of 4.7.2 (headless, warm), the build's step 4 (ms): before 4,553, 4,379, 3,855, 4,487; after 2,314, 1,756, 1,716, 2,192, 2,150. Scripts' step: 7.7, 6.8, 8.6, 6.5 s before and 7.2, 7.3, 6.9 s after, no difference beyond the noise.
- Parsed files in one launch: 620 before, 513 after.
- Not measured on a phone yet: the same step took 5.1 s on the Samsung A56.
- Guard: `check_place_scripts.gd` (a player's place is a preload; a script that 16 places or more preload is held by main.gd). It fails on both when either is taken out.
