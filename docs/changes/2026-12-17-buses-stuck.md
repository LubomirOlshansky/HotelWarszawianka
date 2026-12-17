- Buses and cars no longer stay stuck for good in a jammed junction while you watch: a car that has stood 50 s with no red light ahead pushes on and the jam clears. A bus no longer stops at a bus stop from an inner lane of a wide street, blocking it: if it cannot get to the kerb lane, it drives on.

## Backlog
- fixed: F 17 Dec, "buses sometimes stop in the middle of the road and stay stuck" (also the open 25 Nov item "buses turn sideways and get stuck", for the part the sim could show). Two causes found with a headless traffic sim on the real lane graph (Busy traffic, extra buses): (1) a gridlock of about 25 cars and a 12 m bus in one junction, all standing 150 s+, never cleared because a car in view is never released (traffic.gd `_manage`), and the racer-only squeeze never ran for town cars; (2) a bus sent to a stop whose lane change to the kerb lane was refused still halted in its inner lane (about 3 stops in 150). Fix: town cars in view stand KNOT_STILL 50 s with no red ahead, then go through what is in the way for 6 s (`knots_broken`); a bus gives up a stop it is not in the kerb lane for 12 m before the line. Guard: check_buses `_check_stuck` (both fail without their fix).
- found: the sim never showed a bus turn crosswise on its own; the 25 Nov "sideways" report may be the same gridlock (a bus left with its tail in the box) or a long-vehicle swept-path problem in a junction curve: still open, watch for it.
- found: a gridlock forms in about 1 of 60 minutes-of-Busy-traffic runs; no box-blocking rule exists (a car enters the junction when the next lane has any room), which is the cause, left as is (the breaker only resolves it).

## Roadmap
- ticked: "Traffic: nothing stands stuck for good"
