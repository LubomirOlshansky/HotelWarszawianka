## Backlog
- fixed: a car put far from the camera's focus while a venue off the map has the view (the stadium final's test run, `--drift=final:bot`) had its map sector loaded and dropped every frame: 767 loads in 18 s of play, 18 to 37 frames a second on the Samsung A56. The streamer keeps the sectors round the car, and says so in an error if one is loaded and dropped in a circle, so any CI run fails on it. A player who drives to the gate never met it: car and focus are together there.

## Evidence
`godot --headless --path game --fixed-fps 60 --quit-after 1300 -- --nosave --notitle --prebuilt --drift=final:bot`, the streamer's counters at frame 1200:

| | loads | unloads | forced |
|---|---|---|---|
| before | 886 | 867 | 867 |
| after | 20 | 0 | 1 |
| before, the focus on the car as when a player drives there | 21 | 12 | 1 |
