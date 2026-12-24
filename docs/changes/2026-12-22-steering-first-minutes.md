- Steering with the slider is steadier: its middle stays where your thumb came down, so moving back to where you started always drives straight, however far you swiped.
- The car straightens up quicker when you let go of the steering.
- The first delivery now shows each control when the road needs it: GAS at the start, BRAKE when you come to the kebab stand too fast, and which way to steer just before the first turn. If you already steer well, the hint stays away.

## Backlog
- fixed: the slider's centre followed the thumb past its end, so after a 60 to 80 pt swipe "straight" steered 27 to 85 % the wrong way (hud.gd `_strip_to`; guard: check_hud `_check_strip_centre`)
- fixed: the driving lesson hid while the first order ran and the first win retired it, so 0 of 7 new players on build 21 finished STEER, BRAKE or REVERSE (first10.gd `_road_lesson`; guard: check_first10)
- fixed: an older save's lesson step (GAS, STEER, BRAKE, REVERSE) moves to the new order on load, so no control it still owed is skipped (lesson_steps.gd `migrate`; guard: check_save `_old_lesson_steps`)
- found: whether the slider or the arrows should be the default needs 50 or more new players on this build (`session_end.steer`, `first_turn_s`, `crashes`, `tows`)

## Roadmap
- added: Steering and first minutes: read the steering before the physics step, a quicker Realnie turn-in, and the default control (steps 4 to 6, waiting for F)

## Evidence
Realnie (the default feel), the real car and controls at 60 steps a second, before and after:

| Measured | Before | After |
| --- | --- | --- |
| Wrong-way steering after a 50 / 60 / 80 pt swipe and back | 7 / 27 / 85 % | 0 / 0 / 0 % |
| Heading lost in 1.5 s after the 80 pt swipe, 50 km/h | 73° | 0° |
| Heading still turned after letting go, 50 / 90 km/h | 6.4° / 4.4° | 4.8° / 3.4° |
| Turn-in to 90 % at 50 km/h, slider / arrows | 300 / 383 ms | 300 / 383 ms |
| 90° corner at 50 km/h, slider | 1.7 s, 19 m | 1.7 s, 19 m |
