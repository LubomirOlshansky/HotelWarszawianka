## Backlog
- fixed: main's landmark check was red since #1825 (21 Dec): the new "hover the lift's clearance over a roof" step in heli.gd also ran with the auto-lift off, so in check_landmarks a roof edge just above the wanted height threw the heli 8 m up and over Warszawa Wschodnia and Polna Corner instead of being stopped. The step now belongs to the lift only; in the game (lift on) nothing changes. Guarded in check_heli_handling (9: lift off over a roof above its height)
- fixed: #1825's own run was green because heli.gd counted as `code`, which leaves the landmark check out. heli.gd and rescue_places.gd now ask for the `landmarks` tier, and ci_tier's selftest fails when a script the landmark check loads by path would not run it

## Evidence
`check_landmarks.gd` on the runtime city: main `2 FAILED` (Warszawa Wschodnia, Polna Corner: NOT blocked), this branch `landmark check: OK`. The new handling case on the old heli.gd: `it climbed 10.4 m over a roof above its height`; now 0.0 m.
