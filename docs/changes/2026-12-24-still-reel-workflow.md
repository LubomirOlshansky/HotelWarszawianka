- The pink KEBAB FM board on the roof by Hotel Warszawa shows its name at night.

## Backlog
- fixed: a landmark sign whose word is missing from the neon atlas passed `check_mesh_quality` in two of its three CI parts; every part now checks its own signs
- found: Christmas trees and markets stand in summer too (Plac Zamkowy, Rynek); place.gd has `pour_summer` but no winter twin, so a summer reel there shows a Christmas tree
- found: `still_place.py take` has not yet filmed at full quality on the Mac; the first place to film should compare its take with a Movie Maker one

## Evidence
From screenshot to reel, looked over after the first twelve places: ten stopped after their first picture, Karowa was filmed from a branch that
never reached the game whole, and houses waited in the map queue with their ground. `tools/still_place.py` holds a place's state, bakes only the frame's
sectors (Plac Zamkowy: 3 of 120, 89 s), draws it in summer and winter, and refuses a film that is not on main.

`tools/still_place.py take` films every reel place with one command: Max, drawn at double size, a lossless master and one encode. It refuses a place that is
not on main, a layout fault, a parking bay that isn't free, a wrong size and repeated pictures; `--rough` makes the cloud draft. The still-reel skill
also has what Karowa's winter version really took. Checked in the cloud: the self-test and a 48-frame rough winter take. Not checked: a full-quality take on the Mac.
