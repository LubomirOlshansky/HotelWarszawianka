- Switching between the car and the helicopter is quicker both ways: take-off and landing take about a second and a half less.

## Backlog
- found: the slow part was the helicopter's own motion (proportional climb and sink with long exponential tails, and a gentle sideways brake while landing), not loading or streaming; the camera blend (about 0.4 s) was not the cause.
- fixed: `heli.gd` launch climb (`LAUNCH_CLIMB`), landing sink and flare (`LAND_*`), sharper landing brake; regression check `check_heli_switch.gd` (verify step `heliswitch`) holds the times and the touch speed.


