- The office-chair race gets its new look: a finer, sharper picture in a three-quarter view, bigger riders that turn and push off in eight directions, tall windows over the Warsaw skyline and the Palace of Culture, a lift core with its WORK HARD, DRIFT HARDER plate, the gold Goldmen Snacks sign, cheering colleagues in the cubicles, a glass meeting room, a coffee bar, and a new race HUD with your place, the lap, your item and a minimap. A second pass brings the camera closer: riders twice the size with faces, white shirts and ties, white spray from the casters when they drift, coworkers who jump up and cheer, an office of cubicles round the lift core, a big coffee spill, and the HUD in a band of its own so nothing covers anything.

## Backlog
- fixed: the chair race's result card left the office hazards out of "what cost most"
- fixed: the chair race HUD box covered the wall sign; the slip's ✕ sat over the card's corner
- fixed: the player's chair was always drawn last, over riders in front of it (now drawn by foot depth)
- fixed: chair race tags, rival words and crowd bubbles overlapped each other and the wall sign (placed against each other; the HUD in a top band)
- fixed: pixel_kit.gd `sprite` drew a mirrored sprite one width to the right
- fixed: the chair race camera kept the bank sign under the HUD band and the place numeral (tour 19 % of ticks, now about 3 %)
- found: chair race look after pass 2: on the oval the bank sign sits behind the HUD clock about half the race; textures about 23 MiB (pass 1 11), the phone bench owed
- found: test runs' `--time=` takes a look name (day, dusk, night), not a clock; `--time=22:30` silently gave day (use `--time=night` or `--clock=`)
- found: chair race look, left from the critique: Reply All's travelling envelope and its sent / incoming / hit states, the tow's two-stage cue, fans turning to the apex, the lap-three fog as a dithered mask, the panorama and meeting room from a painted master (chair-race.md 13.10)

## Roadmap
- added: "Open Space Grand Prix: the look upgrade checked on the phone (PHONE-CHECK 15zzchairsup)"
