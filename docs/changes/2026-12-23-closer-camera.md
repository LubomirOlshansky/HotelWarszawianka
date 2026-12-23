- The Classic camera no longer pulls away from your car when you speed up. The Rising camera still does: Settings → Picture → Camera.
- You can bring the camera much closer: two new steps on the + button (or a pinch), with the car up to twice as big as before.

## Backlog
- fixed: a tester's "the car is so small and the camera sometimes flies even further away": the fixed view widened by 25 % at top speed
- found: without the wider view the start zoom shows less road at top speed (about 1.6 s ahead at 108 km/h, was 2.0 s; 1.1 s and 0.8 s at the two new steps)
- found: a save from builds 20 or 21 still has the Rising camera, their default, which widens by up to 60 % at speed; moving those players to Classic waits for F
- fixed: the play stats never said which zoom players drive at. `session_end` now has the seconds driven at each step, the changes and the wishes for closer at the closest step; `settings_now` has the launch's zoom (docs/STATS.md, the privacy page says it)
- found: a 15 m step was played and left out: it shows about 0.6 s of road at 108 km/h (calculated), too little to steer round a van
- found: once the build with this has been out about a week, read who stays at 20 m; F then decides on new steps or a second permanent view
