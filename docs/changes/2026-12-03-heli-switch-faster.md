## Player-visible
- The HELI / CAR switch is quicker both ways: the take-off reaches cruise height in about 2 s (was 3.2 s) and a landing from cruise height takes about 3.4 s (was 4.8 s), still ending with a soft touch.

## Backlog
- found: the slow part was the helicopter's own motion (proportional climb and sink with long exponential tails, and a gentle sideways brake while landing), not loading or streaming; the camera blend (about 0.4 s) was not the cause.
- fixed: `heli.gd` launch climb (`LAUNCH_CLIMB`), landing sink and flare (`LAND_*`), sharper landing brake; regression check `check_heli_switch.gd` (verify step `heliswitch`) holds the times and the touch speed.

## Roadmap
- none
