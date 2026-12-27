## Backlog
- found: owed on the Galaxy A56 before the store build that carries house batch 2: by the Palace, Aleje behind Centralna, Krakowskie by the University, Nowy Świat with the city's load time, Arkadka, Plac Teatralny and the boulevards, each once zoomed out too
- found: owed on the Galaxy A56 for house batch 1 too, missing from its own note: Saska Kępa, Powiśle (330,-560) and the Old Town (-830,-1560), each with `--size=220`; over 0.25 ms their small parts stop casting shadows
- fixed: a car drifting off Emilii Plater's middle strip by the Congress Hall caught the end of a 5 m hedge and had to be turned out (PT-47); the hedge is gone from the map and from `tools/marszalkowska_ground.py` (guard: `check_stuck_spots.gd`)

## Evidence
Seven finished house pull requests in one join, one merge commit each: #2194, #2216, #2217, #2219, #2221, #2224, #2222. Their own notes carry what a player sees. New here: five more activities (the packs, the fans, the wellness circles, the club, the drift event) load as they join, so launch memory with all fifteen places is 781 MB of 800 on Godot 4.8 (797 without it); Aleje 2 to 6, the Chemistry building and the ITC in a script of their own, four houses that two branches had both built kept once (two on Niecała, Widok 14, the corner of Senatorska), and the recorded numbers.
