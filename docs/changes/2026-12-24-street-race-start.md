- A street race you can drive up to: look for the chequered flag KOSZYKI on the map, stop in the lime circle on Koszykowa and press RACE. One lap between barriers against three rivals, seen from behind your car. It's a test, so no money yet.
- After the finish you can take the same lap again from above and see which one you like more.

## Backlog
- fixed: the closed-city race could only be started from the DEV page
- fixed: the race from behind the car had lost its camera on main (#2018: a one-line lambda in `_build_ctx` took the rest of its line); `check_offer_pairs.gd` now fails on a missing entry in the context
- fixed: the closed race's chequered line was hidden under the road; BACK ON TRACK came on the grid; the tow truck took the car off the course; HELI said "land first" on the ground
- found: the enter buttons of the pub and of the chair race's door wait for `free_now`, the phone's pause between calls, so they can stay away for up to 45 s after a run
- found: a police or ambulance car of a street scene that is already on the course when it is shut stays inside the barriers

## Roadmap
- added: "Closed street races: the start in the street (test, Koszyki)"
