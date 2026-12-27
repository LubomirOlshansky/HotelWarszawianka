- Driving with the view from behind the car runs smoother by day on phones at High.

## Backlog
- fixed: at High the view from behind the car drew the sun's shadows on a map sized for the whole view from above
- found: a shorter shadow reach there saves nothing on the phone and lights up the far road, so it stays at 110 m

## Evidence

Galaxy A56, High, by day, standing, one run each: 18.17 ms a frame (55 fps) with the 2048 shadow map, 16.73 ms (60 fps) with 1024. By night there is no shadow pass, so nothing changes. Shadow edges are a little softer near the car. The view from above keeps its 2048 map. `check_game_time` guards the switch at every level.
