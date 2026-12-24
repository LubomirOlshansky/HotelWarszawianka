## Backlog
- found: Christmas trees and markets stand in summer too (Plac Zamkowy, Rynek); place.gd has `pour_summer` but no winter twin, so a summer reel there shows a Christmas tree

## Evidence
From screenshot to reel, looked over after the first twelve places: ten stopped after their first picture, Karowa was filmed from a branch that
never reached the game whole, and houses waited in the map queue with their ground. `tools/still_place.py` holds a place's state, bakes only the frame's
sectors (Plac Zamkowy: 3 of 120, 89 s), draws it in summer and winter, and refuses a film that is not on main.
