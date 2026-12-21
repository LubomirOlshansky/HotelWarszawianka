- The helicopter no longer sinks down onto a roof by itself when you stop or slow down over a tall building; it hovers above it until you press ▼.

## Backlog
- fixed: F's build 21 test (21 Dec), "if you linger in the helicopter it keeps wanting to land". Cause: the auto-lift (ADR-0026) carries the heli 8 m over a tower's roof; once you hover or go under 8 m/s it lets go after 1 s, and heli.gd then took the roof itself as the wanted height, so the heli sank the 8 m and sat on the roof (with the TESŁO on the sling the car went into the roof). Now a roof above the player's height under it is held LIFT_CLEAR over (plus the rope with a load); ▼ still sets it down on a roof and it stays there. Guarded in check_heli_handling (11: linger over the tower, with and without a load)

## Decisions
- ADR-0026

## Evidence
Before the fix the new check printed `lingering over the tower's roof (sling 0): sank to 0.0 m over the roof on its own (keep 6.5)` (sling 1: 0.0 m, keep 18.5); after it, 7.9 m and 19.9 m, and ▼ still sets it down (0.04 m, then 0.00 m after letting go).
