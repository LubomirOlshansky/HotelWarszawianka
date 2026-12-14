- After the opening flight, the shadows are already where they belong when you get the car; they no longer swing round after landing.

## Backlog
- fixed: the opening's morning ended on the fixed Day look and then blended to the game clock's sun over 1.5 s after the hand-over (time_of_day.gd `_frame`); a skip blended for 1 s while the camera reaches the car in 0.3 s. The morning now ends on the clock's own look and a skip blends in SKIP_TIME (check_game_time: no blend after the landing, sun still at the landing, skip inside SKIP_TIME)

## Decisions
- none: a fix inside time_of_day.gd (the only owner of the sun), no new pattern
